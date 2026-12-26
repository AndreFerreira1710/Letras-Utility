unit uMediaNetCache;

{==============================================================================
  Letras Utility - Cache Local Inteligente para Midias de Rede (UNC / NAS / SMB)
  Elimina travamentos e gargalos de I/O de rede no modulo vMix Studio ao copiar
  imagens e videos de compartilhamentos SMB (ex.: \\NAS-IGREJA-01\...) para um
  cache local em SSD de forma transparente, sequencial (buffer 1 MB), atomica
  (arquivo .tmp -> rename) e com validacao automatica por Tamanho + Timestamp.

  Recursos:
    - Deteccao automatica de caminhos UNC (\\servidor\...) e unidades mapeadas
      de rede (DRIVE_REMOTE) com cache de GetDriveType por letra.
    - Duas filas dedicadas em background (sem tempestade SMB):
        Lane 0 (Alta Prioridade): item selecionado no Preview, Play, Fade/Cut,
                                  T-Bar, Overlays e imagens pequenas.
        Lane 1 (Prefetch):        pre-carregamento sequencial da fila/playlist.
    - Reaproveitamento automatico entre reinicios (hash64 + tamanho + mtime no
      nome do arquivo em cache) e limpeza LRU automatica por limite em MB.
    - Validacao rapida via GetFileAttributesExW (1 unica chamada SMB vs FindFirstFile).
    - Resiliencia ao vivo: se o NAS oscilar durante o culto e a copia local ja
      estiver pronta, o arquivo local continua sendo servido normalmente.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, IniFiles;

type
  TNetCacheState = (ncsNone, ncsQueued, ncsCopying, ncsReady, ncsFailed);

  TNetCacheProgressProc = procedure(APct: Integer; ABytesCopied, ATotalBytes: Int64) of object;

  TNetCacheListener = record
    Hwnd: HWND;
    Msg: UINT;
  end;

  PNetCacheEntry = ^TNetCacheEntry;
  TNetCacheEntry = record
    Key: string;
    OriginalPath: string;
    LocalPath: string;
    RemoteSize: Int64;
    RemoteMTime: TFileTime;
    RemoteAttrs: DWORD;
    HasRemoteMeta: Boolean;
    MetaCheckedTick: Cardinal;
    State: TNetCacheState;
    HighPriority: Boolean;
    IsImageHint: Boolean;
    BytesCopied: Int64;
    TotalBytes: Int64;
    LastUsedTick: Cardinal;
    LastFailTick: Cardinal;
    LastError: string;
    RemotoInacessivel: Boolean;
    ReadyEvent: THandle;
    Listeners: array of TNetCacheListener;
  end;

  TNetMediaCache = class
  private
    FCritSec: TRTLCriticalSection;
    FDriveLock: TRTLCriticalSection;
    FWakeHighEvent: THandle;
    FWakeLowEvent: THandle;
    FShuttingDown: Boolean;
    FEnabled: Boolean;
    FCacheDir: string;
    FMaxCacheMB: Integer;
    FMaxFileMB: Integer;
    FEntries: TList;
    FKeyIndex: TStringList;
    FWorkerHigh: TThread;
    FWorkerLow: TThread;
    FCopiedSincePruneBytes: Int64;
    FDriveCacheType: array['A'..'Z'] of UINT;
    FDriveCacheTick: array['A'..'Z'] of Cardinal;

    procedure CarregarConfiguracoes;
    procedure GarantirDiretorioCache;
    procedure LimparArquivosTemporariosAntigos;
    procedure LimparCacheLRUSeNecessario;
    function BuscarOuCriarEntryLocked(const ACaminho: string; ACriar: Boolean): PNetCacheEntry;
    procedure AdicionarListenerLocked(AEntry: PNetCacheEntry; AHwnd: HWND; AMsg: UINT);
    procedure NotificarListeners(const AListeners: array of TNetCacheListener;
      ASucesso: Boolean);
    function MontarCaminhoLocalCache(const ACaminho: string; ASize: Int64;
      const AMTime: TFileTime): string;
    function PegarProximoJob(AHighLane: Boolean; out AKey, AOrigPath: string): Boolean;
    procedure ExecutarCopiaJob(const AKey, AOrigPath: string);
    procedure WorkerLoop(AThread: TThread; AHighLane: Boolean);
    function EhUnidadeMapeadaRede(ALetra: Char): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function EhCaminhoRede(const ACaminho: string): Boolean;
    function EhFonteAoVivo(const ACaminho: string): Boolean;

    function ObterInfoArquivoFast(const ACaminho: string; out AAttrs: DWORD;
      out ASize: Int64; out AMTime: TFileTime): Boolean;
    function ArquivoExisteFast(const ACaminho: string): Boolean;
    function ValidarArquivoMidiaFast(const ACaminho: string; out MsgErro: string;
      AConsultarRede: Boolean = False): Boolean;
    function RemotoInacessivel(const ACaminho: string): Boolean;
    function AguardandoCopiaRede(const ACaminho: string; out APct: Integer): Boolean;

    function TentarObterLocalPronto(const ACaminho: string; out ALocalPath: string): Boolean;
    function ResolverCaminhoEfetivoRapido(const ACaminho: string): string;
    procedure SolicitarPrefetch(const ACaminho: string; APrioridadeAlta: Boolean = False;
      ANotifyHwnd: HWND = 0; ANotifyMsg: UINT = 0; AIsImage: Boolean = False);
    function ObterProgresso(const ACaminho: string; out AEstado: TNetCacheState;
      out APct: Integer): Boolean;
    function ObterUltimoErro(const ACaminho: string): string;
    function GarantirLocalParaUso(const ACaminho: string; ATimeoutMs: Cardinal;
      out ALocalPath: string; AOnProgress: TNetCacheProgressProc = nil): Boolean;

    property Enabled: Boolean read FEnabled;
    property CacheDir: string read FCacheDir;
    property MaxCacheMB: Integer read FMaxCacheMB;
    property MaxFileMB: Integer read FMaxFileMB;
  end;

function NetMediaCache: TNetMediaCache;
function NetMediaCacheAtivo: Boolean;
function EhCaminhoRede(const ACaminho: string): Boolean;
function ArquivoExisteFast(const ACaminho: string): Boolean;
function NormalizarUrlArquivoParaMediaEngine(const ACaminho: string): WideString;

implementation

uses
  Math;

const
  CSIDL_LOCAL_APPDATA       = $001C;
  SHGFP_TYPE_CURRENT        = 0;
  NET_COPY_CHUNK_BYTES      = 1048576; // 1 MB sequencial (alta vazao em SMB2/SMB3)
  NET_META_TTL_MS           = 12000;   // 12s de cache de metadados SMB por caminho
  NET_DRIVE_TTL_MS          = 30000;   // 30s de cache de GetDriveType
  NET_FAIL_RETRY_MS         = 3000;    // cooldown antes de re-tentar erro de rede
  ATTR_CLOUD_ONLY_MASK      = $00401000; // FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS | FILE_ATTRIBUTE_OFFLINE
  PRUNE_TRIGGER_BYTES       = 67108864;  // 64 MB copiados dispara checagem LRU
  PM_QS_SENDMESSAGE_WIN32   = QS_SENDMESSAGE shl 16;
  FILE_WRITE_ATTRIBUTES_W32 = $00000100;

type
  TSHGetFolderPathAProc = function(hwndOwner: HWND; nFolder: Integer; hToken: THandle;
    dwFlags: DWORD; pszPath: PAnsiChar): HResult; stdcall;

  TUrlCreateFromPathWProc = function(pszPath: PWideChar; pszUrl: PWideChar;
    var pcchUrl: DWORD; dwFlags: DWORD): HResult; stdcall;

  TNetCacheWorkerThread = class(TThread)
  private
    FOwner: TNetMediaCache;
    FHighLane: Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TNetMediaCache; AHighLane: Boolean);
  end;

  TCacheDiskFile = record
    FullPath: string;
    Size: Int64;
    SortStamp: Int64;
  end;

var
  G_NetMediaCache: TNetMediaCache = nil;
  G_NetMediaCacheFinalized: Boolean = False;
  G_UrlCreateTried: Boolean = False;
  G_ShlwapiLib: HMODULE = 0;
  G_UrlCreateFromPathW: TUrlCreateFromPathWProc = nil;

function NetMediaCacheAtivo: Boolean;
begin
  Result := (G_NetMediaCache <> nil) and (not G_NetMediaCacheFinalized);
end;

function NetMediaCache: TNetMediaCache;
begin
  if (G_NetMediaCache = nil) and (not G_NetMediaCacheFinalized) then
    G_NetMediaCache := TNetMediaCache.Create;
  Result := G_NetMediaCache;
end;

function EhCaminhoRede(const ACaminho: string): Boolean;
var
  S: string;
begin
  if not G_NetMediaCacheFinalized then
  begin
    Result := NetMediaCache.EhCaminhoRede(ACaminho);
    Exit;
  end;
  S := Trim(ACaminho);
  Result := (Length(S) >= 3) and (S[1] = '\') and (S[2] = '\') and
            (S[3] <> '.') and ((S[3] <> '?') or SameText(Copy(S, 1, 8), '\\?\UNC\'));
end;

function ArquivoExisteFast(const ACaminho: string): Boolean;
var
  Attrs: DWORD;
begin
  if Trim(ACaminho) = '' then
  begin
    Result := False;
    Exit;
  end;
  if NetMediaCacheAtivo then
    Result := G_NetMediaCache.ArquivoExisteFast(ACaminho)
  else
  begin
    Attrs := GetFileAttributesW(PWideChar(WideString(ACaminho)));
    Result := (Attrs <> DWORD(-1)) and ((Attrs and FILE_ATTRIBUTE_DIRECTORY) = 0);
  end;
end;

function NormalizarUrlArquivoParaMediaEngine(const ACaminho: string): WideString;
var
  S: string;
  WIn: WideString;
  Buf: array[0..2047] of WideChar;
  Len: DWORD;
  HR: HResult;
begin
  S := Trim(ACaminho);
  WIn := WideString(S);
  Result := WIn;
  if S = '' then Exit;

  { Somente caminhos UNC (\\servidor\...) precisam de conversao RFC file:// para IMFMediaEngine.SetSource;
    caminhos locais (C:\...) ja sao aceitos diretamente sem alteracao. }
  if (Length(S) < 3) or (S[1] <> '\') or (S[2] <> '\') then
    Exit;

  if not G_UrlCreateTried then
  begin
    G_UrlCreateTried := True;
    G_ShlwapiLib := GetModuleHandle('shlwapi.dll');
    if G_ShlwapiLib = 0 then
      G_ShlwapiLib := LoadLibrary('shlwapi.dll');
    if G_ShlwapiLib <> 0 then
      @G_UrlCreateFromPathW := GetProcAddress(G_ShlwapiLib, 'UrlCreateFromPathW');
  end;

  if Assigned(G_UrlCreateFromPathW) then
  begin
    Len := Length(Buf);
    FillChar(Buf, SizeOf(Buf), 0);
    HR := G_UrlCreateFromPathW(PWideChar(WIn), @Buf[0], Len, 0);
    if Succeeded(HR) and (Len > 0) then
      Result := WideString(PWideChar(@Buf[0]));
  end;
end;

function ArquivoLocalExisteSimples(const ACaminho: string; out ASize: Int64): Boolean;
var
  FAD: TWin32FileAttributeData;
begin
  Result := False;
  ASize := 0;
  if ACaminho = '' then Exit;
  if GetFileAttributesExW(PWideChar(WideString(ACaminho)), GetFileExInfoStandard, @FAD) then
  begin
    if (FAD.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0 then
    begin
      ASize := (Int64(FAD.nFileSizeHigh) shl 32) or Int64(FAD.nFileSizeLow);
      Result := True;
    end;
  end;
end;

function EhErroRedeTransitorio(AErr: DWORD): Boolean;
begin
  case AErr of
    ERROR_FILE_NOT_FOUND,
    ERROR_PATH_NOT_FOUND,
    ERROR_INVALID_NAME,
    ERROR_ACCESS_DENIED:
      Result := False;
  else
    Result := True;
  end;
end;

function CalcularHashHex64(const AText: string): string;
var
  I: Integer;
  H1, H2, C: Cardinal;
begin
  {$IFOPT Q+}{$DEFINE NETCACHE_RESTORE_Q}{$Q-}{$ENDIF}
  {$IFOPT R+}{$DEFINE NETCACHE_RESTORE_R}{$R-}{$ENDIF}
  H1 := $811C9DC5; // FNV-1a 32-bit
  H2 := $15051505; // DJB2/SDBM mix 32-bit
  for I := 1 to Length(AText) do
  begin
    C := Ord(AText[I]);
    H1 := (H1 xor C) * $01000193;
    H2 := ((H2 shl 5) + H2) xor (C + Cardinal(I) * $9E3779B9);
  end;
  {$IFDEF NETCACHE_RESTORE_R}{$R+}{$UNDEF NETCACHE_RESTORE_R}{$ENDIF}
  {$IFDEF NETCACHE_RESTORE_Q}{$Q+}{$UNDEF NETCACHE_RESTORE_Q}{$ENDIF}
  Result := LowerCase(IntToHex(Int64(H1), 8) + IntToHex(Int64(H2), 8));
end;

function SanitizarExtensao(const ACaminho: string): string;
var
  Ext: string;
  I: Integer;
begin
  Ext := LowerCase(ExtractFileExt(Trim(ACaminho)));
  if (Length(Ext) < 2) or (Length(Ext) > 10) then
  begin
    Result := '.bin';
    Exit;
  end;
  Result := '.';
  for I := 2 to Length(Ext) do
  begin
    if Ext[I] in ['a'..'z', '0'..'9', '_', '-'] then
      Result := Result + Ext[I];
  end;
  if Length(Result) < 2 then
    Result := '.bin';
end;

function ObterPastaLocalAppData: string;
var
  HMod: HMODULE;
  SHGetFolder: TSHGetFolderPathAProc;
  Buf: array[0..MAX_PATH] of Char;
begin
  Result := '';
  HMod := GetModuleHandle('shell32.dll');
  if HMod = 0 then
    HMod := LoadLibrary('shell32.dll');
  if HMod <> 0 then
  begin
    @SHGetFolder := GetProcAddress(HMod, 'SHGetFolderPathA');
    if Assigned(SHGetFolder) then
    begin
      FillChar(Buf, SizeOf(Buf), 0);
      if Succeeded(SHGetFolder(0, CSIDL_LOCAL_APPDATA, 0, SHGFP_TYPE_CURRENT, @Buf[0])) then
        Result := Trim(string(Buf));
    end;
  end;

  if Result = '' then
  begin
    FillChar(Buf, SizeOf(Buf), 0);
    if GetTempPath(MAX_PATH, @Buf[0]) > 0 then
      Result := Trim(string(Buf));
  end;
end;

function EhImagemPorExtensao(const ACaminho: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(Trim(ACaminho)));
  Result := (Ext = '.png') or (Ext = '.jpg') or (Ext = '.jpeg') or
            (Ext = '.bmp') or (Ext = '.gif') or (Ext = '.tif') or
            (Ext = '.tiff') or (Ext = '.webp') or (Ext = '.ico');
end;

{ TNetCacheWorkerThread }

constructor TNetCacheWorkerThread.Create(AOwner: TNetMediaCache; AHighLane: Boolean);
begin
  FOwner := AOwner;
  FHighLane := AHighLane;
  FreeOnTerminate := False;
  inherited Create(True);
  if AHighLane then
    Priority := tpNormal
  else
    Priority := tpLower;
  Resume;
end;

procedure TNetCacheWorkerThread.Execute;
begin
  if FOwner <> nil then
    FOwner.WorkerLoop(Self, FHighLane);
end;

{ TNetMediaCache }

constructor TNetMediaCache.Create;
var
  Ch: Char;
begin
  inherited Create;
  InitializeCriticalSection(FCritSec);
  InitializeCriticalSection(FDriveLock);
  FWakeHighEvent := CreateEvent(nil, False, False, nil);
  FWakeLowEvent := CreateEvent(nil, False, False, nil);
  FShuttingDown := False;
  FEnabled := True;
  FMaxCacheMB := 4096;
  FMaxFileMB := 1536;
  FCopiedSincePruneBytes := 0;
  for Ch := 'A' to 'Z' do
  begin
    FDriveCacheType[Ch] := DRIVE_UNKNOWN;
    FDriveCacheTick[Ch] := 0;
  end;

  FEntries := TList.Create;
  FKeyIndex := TStringList.Create;
  FKeyIndex.CaseSensitive := False;

  CarregarConfiguracoes;
  if FEnabled then
  begin
    GarantirDiretorioCache;
    LimparArquivosTemporariosAntigos;
    FWorkerHigh := TNetCacheWorkerThread.Create(Self, True);
    FWorkerLow := TNetCacheWorkerThread.Create(Self, False);
  end;
end;

destructor TNetMediaCache.Destroy;
var
  I: Integer;
  E: PNetCacheEntry;
begin
  FShuttingDown := True;
  if FWakeHighEvent <> 0 then SetEvent(FWakeHighEvent);
  if FWakeLowEvent <> 0 then SetEvent(FWakeLowEvent);

  EnterCriticalSection(FCritSec);
  try
    for I := 0 to FEntries.Count - 1 do
    begin
      E := PNetCacheEntry(FEntries[I]);
      if (E <> nil) and (E^.ReadyEvent <> 0) then
        SetEvent(E^.ReadyEvent);
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if FWorkerHigh <> nil then
  begin
    FWorkerHigh.Terminate;
    SetEvent(FWakeHighEvent);
    WaitForSingleObject(FWorkerHigh.Handle, 2500);
    FreeAndNil(FWorkerHigh);
  end;
  if FWorkerLow <> nil then
  begin
    FWorkerLow.Terminate;
    SetEvent(FWakeLowEvent);
    WaitForSingleObject(FWorkerLow.Handle, 2500);
    FreeAndNil(FWorkerLow);
  end;

  EnterCriticalSection(FCritSec);
  try
    for I := 0 to FEntries.Count - 1 do
    begin
      E := PNetCacheEntry(FEntries[I]);
      if E <> nil then
      begin
        if E^.ReadyEvent <> 0 then
        begin
          CloseHandle(E^.ReadyEvent);
          E^.ReadyEvent := 0;
        end;
        Finalize(E^);
        Dispose(E);
      end;
    end;
    FEntries.Clear;
    FreeAndNil(FEntries);
    FreeAndNil(FKeyIndex);
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if FWakeHighEvent <> 0 then CloseHandle(FWakeHighEvent);
  if FWakeLowEvent <> 0 then CloseHandle(FWakeLowEvent);
  DeleteCriticalSection(FDriveLock);
  DeleteCriticalSection(FCritSec);
  inherited Destroy;
end;

procedure TNetMediaCache.CarregarConfiguracoes;
var
  IniPath, CustomDir, BaseApp: string;
  Ini: TIniFile;
begin
  FEnabled := True;
  FMaxCacheMB := 4096;
  FMaxFileMB := 1536;
  CustomDir := '';

  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  if GetFileAttributes(PChar(IniPath)) <> DWORD(-1) then
  begin
    Ini := TIniFile.Create(IniPath);
    try
      FEnabled := Ini.ReadBool('MEDIA_ENGINE', 'NetCacheEnabled', True);
      FMaxCacheMB := EnsureRange(Ini.ReadInteger('MEDIA_ENGINE', 'NetCacheMaxMB', 4096), 256, 65536);
      FMaxFileMB := EnsureRange(Ini.ReadInteger('MEDIA_ENGINE', 'NetCacheMaxFileMB', 1536), 32, 8192);
      CustomDir := Trim(Ini.ReadString('MEDIA_ENGINE', 'NetCacheDir', ''));
    finally
      Ini.Free;
    end;
  end;

  if CustomDir <> '' then
    FCacheDir := IncludeTrailingPathDelimiter(CustomDir)
  else
  begin
    BaseApp := ObterPastaLocalAppData;
    if BaseApp <> '' then
      FCacheDir := IncludeTrailingPathDelimiter(BaseApp) + 'LetrasUtility\NetMediaCache\'
    else
      FCacheDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'CACHE_MIDIA_REDE\';
  end;
end;

procedure TNetMediaCache.GarantirDiretorioCache;
begin
  if FCacheDir = '' then Exit;
  if not DirectoryExists(FCacheDir) then
    ForceDirectories(FCacheDir);
end;

procedure TNetMediaCache.LimparArquivosTemporariosAntigos;
var
  SR: TSearchRec;
begin
  if (FCacheDir = '') or (not DirectoryExists(FCacheDir)) then Exit;
  if FindFirst(FCacheDir + '*.tmp', faAnyFile, SR) = 0 then
  try
    repeat
      if (SR.Attr and faDirectory) = 0 then
        DeleteFileW(PWideChar(WideString(FCacheDir + SR.Name)));
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

procedure TNetMediaCache.LimparCacheLRUSeNecessario;
var
  SR: TSearchRec;
  Files: array of TCacheDiskFile;
  N, I, J: Integer;
  TotalBytes, MaxBytes, TargetBytes: Int64;
  Tmp: TCacheDiskFile;
  FAD: TWin32FileAttributeData;
  FullP: string;
begin
  if (FCacheDir = '') or (not DirectoryExists(FCacheDir)) then Exit;

  MaxBytes := Int64(FMaxCacheMB) * 1024 * 1024;
  TargetBytes := Round(MaxBytes * 0.80);
  TotalBytes := 0;
  N := 0;

  if FindFirst(FCacheDir + '*.*', faAnyFile, SR) = 0 then
  try
    repeat
      if (SR.Attr and faDirectory) <> 0 then Continue;
      if SameText(ExtractFileExt(SR.Name), '.tmp') then Continue;
      FullP := FCacheDir + SR.Name;
      if GetFileAttributesExW(PWideChar(WideString(FullP)), GetFileExInfoStandard, @FAD) then
      begin
        SetLength(Files, N + 1);
        Files[N].FullPath := FullP;
        Files[N].Size := (Int64(FAD.nFileSizeHigh) shl 32) or Int64(FAD.nFileSizeLow);
        Files[N].SortStamp := (Int64(FAD.ftLastWriteTime.dwHighDateTime) shl 32) or
                              Int64(FAD.ftLastWriteTime.dwLowDateTime);
        TotalBytes := TotalBytes + Files[N].Size;
        Inc(N);
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;

  if (TotalBytes <= MaxBytes) or (N <= 1) then Exit;

  { Insertion sort simples por timestamp crescente (mais antigos primeiro) }
  for I := 1 to N - 1 do
  begin
    Tmp := Files[I];
    J := I - 1;
    while (J >= 0) and (Files[J].SortStamp > Tmp.SortStamp) do
    begin
      Files[J + 1] := Files[J];
      Dec(J);
    end;
    Files[J + 1] := Tmp;
  end;

  for I := 0 to N - 1 do
  begin
    if TotalBytes <= TargetBytes then Break;
    if DeleteFileW(PWideChar(WideString(Files[I].FullPath))) then
      TotalBytes := TotalBytes - Files[I].Size;
  end;
end;

function TNetMediaCache.EhFonteAoVivo(const ACaminho: string): Boolean;
var
  U: string;
begin
  U := UpperCase(Trim(ACaminho));
  Result := (Pos('CAMERA://', U) = 1) or
            (Pos('TELA://', U) = 1) or
            (Pos('JANELA://', U) = 1) or
            (Pos('NDI://', U) = 1) or
            (Pos('OMT://', U) = 1) or
            (Pos('GT://', U) = 1) or
            (Pos('WEB://', U) = 1) or
            (Pos('BROWSER://', U) = 1) or
            (Pos('HTTP://', U) = 1) or
            (Pos('HTTPS://', U) = 1);
end;

function TNetMediaCache.EhUnidadeMapeadaRede(ALetra: Char): Boolean;
var
  Up: Char;
  NowT: Cardinal;
  DType: UINT;
  Root: array[0..3] of Char;
begin
  Result := False;
  Up := UpCase(ALetra);
  if not (Up in ['A'..'Z']) then Exit;

  NowT := GetTickCount;
  EnterCriticalSection(FDriveLock);
  try
    if (FDriveCacheTick[Up] <> 0) and (DWORD(NowT - FDriveCacheTick[Up]) < NET_DRIVE_TTL_MS) then
    begin
      Result := (FDriveCacheType[Up] = DRIVE_REMOTE);
      Exit;
    end;
  finally
    LeaveCriticalSection(FDriveLock);
  end;

  Root[0] := Up;
  Root[1] := ':';
  Root[2] := '\';
  Root[3] := #0;
  DType := GetDriveType(@Root[0]);

  EnterCriticalSection(FDriveLock);
  try
    FDriveCacheType[Up] := DType;
    FDriveCacheTick[Up] := NowT;
  finally
    LeaveCriticalSection(FDriveLock);
  end;

  Result := (DType = DRIVE_REMOTE);
end;

function TNetMediaCache.EhCaminhoRede(const ACaminho: string): Boolean;
var
  S: string;
begin
  Result := False;
  S := Trim(ACaminho);
  if (Length(S) < 3) or EhFonteAoVivo(S) then Exit;

  if (S[1] = '\') and (S[2] = '\') then
  begin
    if S[3] = '.' then
      Result := False // \\.\pipe\... ou dispositivo local
    else if S[3] = '?' then
      Result := SameText(Copy(S, 1, 8), '\\?\UNC\')
    else
      Result := True; // \\SERVIDOR\compartilhamento\...
    Exit;
  end;

  if (Length(S) >= 2) and (S[2] = ':') and (UpCase(S[1]) in ['A'..'Z']) then
    Result := EhUnidadeMapeadaRede(S[1]);
end;

function TNetMediaCache.ObterInfoArquivoFast(const ACaminho: string; out AAttrs: DWORD;
  out ASize: Int64; out AMTime: TFileTime): Boolean;
var
  FAD: TWin32FileAttributeData;
begin
  Result := False;
  AAttrs := DWORD(-1);
  ASize := 0;
  AMTime.dwLowDateTime := 0;
  AMTime.dwHighDateTime := 0;
  if Trim(ACaminho) = '' then Exit;

  if GetFileAttributesExW(PWideChar(WideString(ACaminho)), GetFileExInfoStandard, @FAD) then
  begin
    AAttrs := FAD.dwFileAttributes;
    ASize := (Int64(FAD.nFileSizeHigh) shl 32) or Int64(FAD.nFileSizeLow);
    AMTime := FAD.ftLastWriteTime;
    Result := True;
  end;
end;

function TNetMediaCache.BuscarOuCriarEntryLocked(const ACaminho: string;
  ACriar: Boolean): PNetCacheEntry;
var
  Key: string;
  Idx: Integer;
begin
  Result := nil;
  Key := UpperCase(Trim(ACaminho));
  if Key = '' then Exit;

  Idx := FKeyIndex.IndexOf(Key);
  if Idx >= 0 then
  begin
    Result := PNetCacheEntry(FKeyIndex.Objects[Idx]);
    Exit;
  end;

  if not ACriar then Exit;

  New(Result);
  FillChar(Result^, SizeOf(TNetCacheEntry), 0);
  Result^.Key := Key;
  Result^.OriginalPath := Trim(ACaminho);
  Result^.State := ncsNone;
  Result^.IsImageHint := EhImagemPorExtensao(ACaminho);
  Result^.ReadyEvent := CreateEvent(nil, True, False, nil);
  FEntries.Add(Result);
  FKeyIndex.AddObject(Key, TObject(Result));
end;

procedure TNetMediaCache.AdicionarListenerLocked(AEntry: PNetCacheEntry;
  AHwnd: HWND; AMsg: UINT);
var
  I, N: Integer;
begin
  if (AEntry = nil) or (AHwnd = 0) or (AMsg = 0) then Exit;
  for I := 0 to High(AEntry^.Listeners) do
    if (AEntry^.Listeners[I].Hwnd = AHwnd) and (AEntry^.Listeners[I].Msg = AMsg) then
      Exit;
  N := Length(AEntry^.Listeners);
  SetLength(AEntry^.Listeners, N + 1);
  AEntry^.Listeners[N].Hwnd := AHwnd;
  AEntry^.Listeners[N].Msg := AMsg;
end;

procedure TNetMediaCache.NotificarListeners(const AListeners: array of TNetCacheListener;
  ASucesso: Boolean);
var
  I: Integer;
  WParamVal: WPARAM;
begin
  if ASucesso then WParamVal := 1 else WParamVal := 0;
  for I := 0 to High(AListeners) do
  begin
    if (AListeners[I].Hwnd <> 0) and (AListeners[I].Msg <> 0) and
       IsWindow(AListeners[I].Hwnd) then
      PostMessage(AListeners[I].Hwnd, AListeners[I].Msg, WParamVal, 0);
  end;
end;

function TNetMediaCache.MontarCaminhoLocalCache(const ACaminho: string; ASize: Int64;
  const AMTime: TFileTime): string;
var
  H, Ext, SzHex, MtHex: string;
begin
  H := CalcularHashHex64(UpperCase(Trim(ACaminho)));
  SzHex := LowerCase(IntToHex(ASize, 10));
  MtHex := LowerCase(IntToHex(Int64(AMTime.dwHighDateTime), 8) + IntToHex(Int64(AMTime.dwLowDateTime), 8));
  Ext := SanitizarExtensao(ACaminho);
  Result := FCacheDir + H + '_' + SzHex + '_' + MtHex + Ext;
end;

function TNetMediaCache.ArquivoExisteFast(const ACaminho: string): Boolean;
var
  MsgDummy: string;
begin
  Result := ValidarArquivoMidiaFast(ACaminho, MsgDummy);
end;

function TNetMediaCache.RemotoInacessivel(const ACaminho: string): Boolean;
var
  E: PNetCacheEntry;
begin
  { True quando a ultima tentativa em background nao conseguiu sequer consultar o arquivo
    (NAS desligado, sem permissao, arquivo apagado). Nunca acessa a rede. }
  Result := False;
  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(ACaminho, False);
    if E <> nil then
      Result := (E^.State = ncsFailed) and E^.RemotoInacessivel;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TNetMediaCache.AguardandoCopiaRede(const ACaminho: string; out APct: Integer): Boolean;
var
  LocalP: string;
  St: TNetCacheState;
begin
  { True enquanto a midia de rede ainda nao tem copia local e a copia nao falhou: nesse
    intervalo ela nao deve ser aberta direto do SMB na thread da interface. }
  APct := 0;
  Result := False;
  if (not FEnabled) or (not EhCaminhoRede(ACaminho)) then Exit;
  if TentarObterLocalPronto(ACaminho, LocalP) then Exit;
  St := ncsNone;
  ObterProgresso(ACaminho, St, APct);
  Result := (St <> ncsFailed);
end;

function TNetMediaCache.ValidarArquivoMidiaFast(const ACaminho: string;
  out MsgErro: string; AConsultarRede: Boolean): Boolean;
var
  S, LocalP: string;
  Attrs, LastErr: DWORD;
  Size, LocalSz: Int64;
  MTime: TFileTime;
  NowT: Cardinal;
  E: PNetCacheEntry;
  IsNet, HasLocalReady, MetaChanged: Boolean;
begin
  Result := False;
  MsgErro := '';
  S := Trim(ACaminho);
  if S = '' then
  begin
    MsgErro := 'Caminho do arquivo vazio.';
    Exit;
  end;

  if EhFonteAoVivo(S) then
  begin
    Result := True;
    Exit;
  end;

  IsNet := EhCaminhoRede(S);
  NowT := GetTickCount;
  HasLocalReady := False;
  LocalP := '';

  if IsNet then
  begin
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(S, False);
      if E <> nil then
      begin
        if (E^.State = ncsReady) and (E^.LocalPath <> '') then
        begin
          LocalP := E^.LocalPath;
          HasLocalReady := True;
        end;
        if E^.HasRemoteMeta and (DWORD(NowT - E^.MetaCheckedTick) < NET_META_TTL_MS) then
        begin
          if (E^.RemoteAttrs and ATTR_CLOUD_ONLY_MASK) <> 0 then
          begin
            MsgErro := 'O arquivo est'#225' apenas na nuvem (OneDrive/Google Drive sob demanda) e precisa ser baixado localmente: ' + S;
            Exit;
          end;
          Result := True;
          Exit;
        end;
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;
  end;

  { Na thread da interface NUNCA consulta o servidor SMB: um NAS lento, dormindo ou desligado
    segurava o programa por varios segundos POR ITEM da lista. Quem consulta a rede sao as
    threads de copia; aqui so se responde com o que elas ja descobriram (sem informacao =
    assume que existe; a copia em background confirma ou marca como inacessivel). }
  if IsNet and FEnabled and (not AConsultarRede) and (GetCurrentThreadId = MainThreadID) then
  begin
    if HasLocalReady and ArquivoLocalExisteSimples(LocalP, LocalSz) then
      Result := True
    else
      Result := not RemotoInacessivel(S);
    if not Result then
      MsgErro := 'Arquivo n'#227'o encontrado ou rede inacess'#237'vel: ' + S;
    Exit;
  end;

  if ObterInfoArquivoFast(S, Attrs, Size, MTime) then
  begin
    if (Attrs and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
    begin
      MsgErro := 'Arquivo n'#227'o encontrado no disco: ' + S;
      Exit;
    end;
    if (Attrs and ATTR_CLOUD_ONLY_MASK) <> 0 then
    begin
      MsgErro := 'O arquivo est'#225' apenas na nuvem (OneDrive/Google Drive sob demanda) e precisa ser baixado localmente: ' + S;
      Exit;
    end;

    if IsNet then
    begin
      EnterCriticalSection(FCritSec);
      try
        E := BuscarOuCriarEntryLocked(S, True);
        MetaChanged := E^.HasRemoteMeta and
          ((E^.RemoteSize <> Size) or
           (E^.RemoteMTime.dwLowDateTime <> MTime.dwLowDateTime) or
           (E^.RemoteMTime.dwHighDateTime <> MTime.dwHighDateTime));
        E^.RemoteAttrs := Attrs;
        E^.RemoteSize := Size;
        E^.RemoteMTime := MTime;
        E^.HasRemoteMeta := True;
        E^.RemotoInacessivel := False;
        E^.MetaCheckedTick := NowT;
        if MetaChanged and (E^.State = ncsReady) then
        begin
          { Arquivo no NAS foi alterado: invalida entrada em memoria para re-staging }
          E^.State := ncsNone;
          E^.LocalPath := '';
          ResetEvent(E^.ReadyEvent);
        end;
      finally
        LeaveCriticalSection(FCritSec);
      end;
    end;

    Result := True;
    Exit;
  end;

  LastErr := GetLastError;
  if IsNet and HasLocalReady and EhErroRedeTransitorio(LastErr) and
     ArquivoLocalExisteSimples(LocalP, LocalSz) then
  begin
    { NAS oscilou momentaneamente, mas ja temos copia local integra pronta para o culto }
    Result := True;
    Exit;
  end;

  MsgErro := 'Arquivo n'#227'o encontrado no disco: ' + S;
end;

function TNetMediaCache.TentarObterLocalPronto(const ACaminho: string;
  out ALocalPath: string): Boolean;
var
  S, Cand: string;
  E: PNetCacheEntry;
  LocalSz: Int64;
begin
  Result := False;
  ALocalPath := '';
  S := Trim(ACaminho);
  if S = '' then Exit;

  if (not FEnabled) or (not EhCaminhoRede(S)) then
  begin
    ALocalPath := S;
    Result := True;
    Exit;
  end;

  Cand := '';
  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(S, False);
    if (E <> nil) and (E^.State = ncsReady) and (E^.LocalPath <> '') then
    begin
      Cand := E^.LocalPath;
      E^.LastUsedTick := GetTickCount;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if (Cand <> '') and ArquivoLocalExisteSimples(Cand, LocalSz) then
  begin
    ALocalPath := Cand;
    Result := True;
  end
  else if Cand <> '' then
  begin
    { Arquivo foi removido do cache em disco externamente: reseta para re-copia automatica }
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(S, False);
      if (E <> nil) and (E^.State = ncsReady) and (E^.LocalPath = Cand) then
      begin
        E^.State := ncsNone;
        E^.LocalPath := '';
        ResetEvent(E^.ReadyEvent);
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;
  end;
end;

function TNetMediaCache.ResolverCaminhoEfetivoRapido(const ACaminho: string): string;
var
  LocalP: string;
begin
  if TentarObterLocalPronto(ACaminho, LocalP) and (LocalP <> '') then
    Result := LocalP
  else
    Result := Trim(ACaminho);
end;

procedure TNetMediaCache.SolicitarPrefetch(const ACaminho: string;
  APrioridadeAlta: Boolean; ANotifyHwnd: HWND; ANotifyMsg: UINT; AIsImage: Boolean);
var
  S, ReadyLocal: string;
  E: PNetCacheEntry;
  WakeHigh, WakeLow, AlreadyReady: Boolean;
  NowT: Cardinal;
  LocalSz: Int64;
begin
  S := Trim(ACaminho);
  if (not FEnabled) or FShuttingDown or (S = '') or (not EhCaminhoRede(S)) then Exit;

  WakeHigh := False;
  WakeLow := False;
  AlreadyReady := False;
  ReadyLocal := '';
  NowT := GetTickCount;

  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(S, True);
    if AIsImage then E^.IsImageHint := True;
    E^.LastUsedTick := NowT;

    if (E^.State = ncsReady) and (E^.LocalPath <> '') then
      ReadyLocal := E^.LocalPath;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if (ReadyLocal <> '') and ArquivoLocalExisteSimples(ReadyLocal, LocalSz) then
    AlreadyReady := True
  else
  begin
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(S, True);
      if (E^.State = ncsReady) and (E^.LocalPath = ReadyLocal) then
      begin
        E^.State := ncsNone;
        E^.LocalPath := '';
        ResetEvent(E^.ReadyEvent);
      end;

      if (ANotifyHwnd <> 0) and (ANotifyMsg <> 0) then
        AdicionarListenerLocked(E, ANotifyHwnd, ANotifyMsg);

      if E^.State = ncsCopying then
      begin
        if APrioridadeAlta then
          E^.HighPriority := True;
      end
      else if (E^.State = ncsNone) or
              ((E^.State = ncsFailed) and (APrioridadeAlta or (DWORD(NowT - E^.LastFailTick) >= NET_FAIL_RETRY_MS))) then
      begin
        E^.State := ncsQueued;
        E^.HighPriority := APrioridadeAlta;
        E^.BytesCopied := 0;
        E^.LastError := '';
        ResetEvent(E^.ReadyEvent);
        if E^.HighPriority then WakeHigh := True else WakeLow := True;
      end
      else if (E^.State = ncsQueued) and APrioridadeAlta and (not E^.HighPriority) then
      begin
        E^.HighPriority := True;
        WakeHigh := True;
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;
  end;

  if AlreadyReady and (ANotifyHwnd <> 0) and (ANotifyMsg <> 0) and IsWindow(ANotifyHwnd) then
    PostMessage(ANotifyHwnd, ANotifyMsg, 1, 0);

  if WakeHigh and (FWakeHighEvent <> 0) then SetEvent(FWakeHighEvent);
  if WakeLow and (FWakeLowEvent <> 0) then SetEvent(FWakeLowEvent);
end;

function TNetMediaCache.ObterProgresso(const ACaminho: string;
  out AEstado: TNetCacheState; out APct: Integer): Boolean;
var
  S: string;
  E: PNetCacheEntry;
begin
  Result := False;
  AEstado := ncsNone;
  APct := 0;
  S := Trim(ACaminho);
  if (S = '') or (not EhCaminhoRede(S)) then Exit;

  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(S, False);
    if E <> nil then
    begin
      Result := True;
      AEstado := E^.State;
      if E^.State = ncsReady then
        APct := 100
      else if (E^.TotalBytes > 0) and (E^.BytesCopied > 0) then
        APct := EnsureRange(Round((E^.BytesCopied * 100.0) / E^.TotalBytes), 0, 99)
      else
        APct := 0;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TNetMediaCache.ObterUltimoErro(const ACaminho: string): string;
var
  S: string;
  E: PNetCacheEntry;
begin
  Result := '';
  S := Trim(ACaminho);
  if S = '' then Exit;
  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(S, False);
    if E <> nil then
      Result := E^.LastError;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TNetMediaCache.GarantirLocalParaUso(const ACaminho: string;
  ATimeoutMs: Cardinal; out ALocalPath: string;
  AOnProgress: TNetCacheProgressProc): Boolean;
var
  S, LocalCand: string;
  E: PNetCacheEntry;
  Ev: THandle;
  StartT, Elapsed, SliceMs: Cardinal;
  WaitRes: DWORD;
  Msg: TMsg;
  IsMainThread: Boolean;
  St: TNetCacheState;
  Copied, Total, LocalSz: Int64;
  Pct, LastPct: Integer;
begin
  S := Trim(ACaminho);
  ALocalPath := S;
  Result := False;
  if S = '' then Exit;

  if (not FEnabled) or (not EhCaminhoRede(S)) then
  begin
    Result := True;
    Exit;
  end;

  { 1. Valida frescor de metadados (0ms se dentro do TTL de 12s; invalida cache se arquivo mudou no NAS) }
  ValidarArquivoMidiaFast(S, LocalCand);

  { 2. Caminho rapido: ja esta em cache local pronto }
  if TentarObterLocalPronto(S, LocalCand) then
  begin
    ALocalPath := LocalCand;
    Result := True;
    Exit;
  end;

  { 2. Enfileira com prioridade maxima na Lane 0 }
  SolicitarPrefetch(S, True, 0, 0, EhImagemPorExtensao(S));

  Ev := 0;
  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(S, False);
    if E <> nil then
      Ev := E^.ReadyEvent;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if Ev = 0 then Exit;

  IsMainThread := (GetCurrentThreadId = MainThreadID);
  StartT := GetTickCount;
  LastPct := -1;

  if IsMainThread then
    GetAsyncKeyState(VK_ESCAPE); { Limpa estado anterior da tecla ESC }

  while not FShuttingDown do
  begin
    St := ncsNone;
    Copied := 0;
    Total := 0;
    LocalCand := '';

    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(S, False);
      if E <> nil then
      begin
        St := E^.State;
        Copied := E^.BytesCopied;
        Total := E^.TotalBytes;
        LocalCand := E^.LocalPath;
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;

    if (St = ncsReady) and (LocalCand <> '') and ArquivoLocalExisteSimples(LocalCand, LocalSz) then
    begin
      if Assigned(AOnProgress) then
        AOnProgress(100, LocalSz, LocalSz);
      ALocalPath := LocalCand;
      Result := True;
      Exit;
    end;

    if St = ncsFailed then
      Exit;

    if Assigned(AOnProgress) then
    begin
      if (Total > 0) and (Copied > 0) then
        Pct := EnsureRange(Round((Copied * 100.0) / Total), 0, 99)
      else
        Pct := 0;
      if Pct <> LastPct then
      begin
        LastPct := Pct;
        AOnProgress(Pct, Copied, Total);
      end;
    end;

    Elapsed := DWORD(GetTickCount - StartT);
    if (ATimeoutMs > 0) and (Elapsed >= ATimeoutMs) then
      Exit;

    if ATimeoutMs > 0 then
      SliceMs := Min(Cardinal(60), ATimeoutMs - Elapsed)
    else
      SliceMs := 60;

    if IsMainThread then
    begin
      WaitRes := MsgWaitForMultipleObjects(1, Ev, False, SliceMs, QS_PAINT or QS_SENDMESSAGE);
      { Permite entrega segura de SendMessage (COM STA / DWM) sem despachar cliques reentrantes }
      PeekMessage(Msg, 0, 0, 0, PM_NOREMOVE or PM_QS_SENDMESSAGE_WIN32);
      while PeekMessage(Msg, 0, WM_PAINT, WM_PAINT, PM_REMOVE) do
        DispatchMessage(Msg);

      if (GetAsyncKeyState(VK_ESCAPE) and 1) <> 0 then
        Exit;

      if WaitRes = WAIT_OBJECT_0 then
        Continue;
    end
    else
    begin
      WaitRes := WaitForSingleObject(Ev, SliceMs);
      if WaitRes = WAIT_OBJECT_0 then
        Continue;
    end;
  end;
end;

function TNetMediaCache.PegarProximoJob(AHighLane: Boolean;
  out AKey, AOrigPath: string): Boolean;
var
  I, BestIdx: Integer;
  E: PNetCacheEntry;
begin
  Result := False;
  AKey := '';
  AOrigPath := '';
  BestIdx := -1;

  EnterCriticalSection(FCritSec);
  try
    for I := 0 to FEntries.Count - 1 do
    begin
      E := PNetCacheEntry(FEntries[I]);
      if (E = nil) or (E^.State <> ncsQueued) then Continue;

      if AHighLane then
      begin
        if not E^.HighPriority then Continue;
        { Prioriza itens mais recentes / imagens pequenas primeiro }
        if BestIdx < 0 then
          BestIdx := I
        else
        begin
          if E^.IsImageHint and (not PNetCacheEntry(FEntries[BestIdx])^.IsImageHint) then
            BestIdx := I
          else if (E^.IsImageHint = PNetCacheEntry(FEntries[BestIdx])^.IsImageHint) and
                  (E^.LastUsedTick > PNetCacheEntry(FEntries[BestIdx])^.LastUsedTick) then
            BestIdx := I;
        end;
      end
      else
      begin
        { Lane de prefetch: prefere imagens primeiro para deixar toda a grade instantanea }
        if BestIdx < 0 then
          BestIdx := I
        else if E^.HighPriority and (not PNetCacheEntry(FEntries[BestIdx])^.HighPriority) then
          BestIdx := I
        else if (E^.HighPriority = PNetCacheEntry(FEntries[BestIdx])^.HighPriority) and
                E^.IsImageHint and (not PNetCacheEntry(FEntries[BestIdx])^.IsImageHint) then
          BestIdx := I;
      end;
    end;

    if BestIdx >= 0 then
    begin
      E := PNetCacheEntry(FEntries[BestIdx]);
      E^.State := ncsCopying;
      E^.BytesCopied := 0;
      AKey := E^.Key;
      AOrigPath := E^.OriginalPath;
      Result := True;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TNetMediaCache.ExecutarCopiaJob(const AKey, AOrigPath: string);
var
  Attrs, LastErr, BytesRead, BytesWritten: DWORD;
  Size, LocalSz, Copied: Int64;
  MTime, NowFT: TFileTime;
  SysTime: TSystemTime;
  FinalPath, TmpPath, ErrMsg, PrevLocal: string;
  hSrc, hDst, hTouch: THandle;
  Buf: Pointer;
  OkCopy, DoPrune: Boolean;
  E: PNetCacheEntry;
  ListenersCopy: array of TNetCacheListener;

  procedure FinalizarEntry(ASucesso: Boolean; const AFinalLocal, AErr: string);
  var
    K: Integer;
  begin
    SetLength(ListenersCopy, 0);
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(AOrigPath, False);
      if E <> nil then
      begin
        if ASucesso then
        begin
          E^.LocalPath := AFinalLocal;
          E^.State := ncsReady;
          E^.BytesCopied := Size;
          E^.TotalBytes := Size;
          E^.LastError := '';
          E^.LastUsedTick := GetTickCount;
        end
        else
        begin
          E^.State := ncsFailed;
          E^.LastError := AErr;
          E^.LastFailTick := GetTickCount;
        end;
        SetLength(ListenersCopy, Length(E^.Listeners));
        for K := 0 to High(E^.Listeners) do
          ListenersCopy[K] := E^.Listeners[K];
        SetLength(E^.Listeners, 0);
        if E^.ReadyEvent <> 0 then
          SetEvent(E^.ReadyEvent);
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;
    NotificarListeners(ListenersCopy, ASucesso);
  end;

begin
  if FShuttingDown then Exit;

  { 1. Consulta metadados remotos em uma unica chamada SMB }
  if not ObterInfoArquivoFast(AOrigPath, Attrs, Size, MTime) then
  begin
    LastErr := GetLastError;
    PrevLocal := '';
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(AOrigPath, False);
      if E <> nil then PrevLocal := E^.LocalPath;
    finally
      LeaveCriticalSection(FCritSec);
    end;
    EnterCriticalSection(FCritSec);
    try
      E := BuscarOuCriarEntryLocked(AOrigPath, False);
      if E <> nil then
      begin
        E^.RemotoInacessivel := True;
        E^.HasRemoteMeta := False;
      end;
    finally
      LeaveCriticalSection(FCritSec);
    end;
    if (PrevLocal <> '') and EhErroRedeTransitorio(LastErr) and
       ArquivoLocalExisteSimples(PrevLocal, LocalSz) then
    begin
      Size := LocalSz;
      FinalizarEntry(True, PrevLocal, '');
    end
    else
      FinalizarEntry(False, '', 'Arquivo inacessivel na rede (erro ' + IntToStr(LastErr) + ')');
    Exit;
  end;

  if ((Attrs and FILE_ATTRIBUTE_DIRECTORY) <> 0) or ((Attrs and ATTR_CLOUD_ONLY_MASK) <> 0) then
  begin
    FinalizarEntry(False, '', 'Arquivo invalido ou somente nuvem');
    Exit;
  end;

  EnterCriticalSection(FCritSec);
  try
    E := BuscarOuCriarEntryLocked(AOrigPath, False);
    if E <> nil then
    begin
      E^.RemoteAttrs := Attrs;
      E^.RemoteSize := Size;
      E^.RemoteMTime := MTime;
      E^.HasRemoteMeta := True;
      E^.RemotoInacessivel := False;
      E^.MetaCheckedTick := GetTickCount;
      E^.TotalBytes := Size;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if Size > (Int64(FMaxFileMB) * 1024 * 1024) then
  begin
    FinalizarEntry(False, '', 'Arquivo maior que o limite configurado para cache local');
    Exit;
  end;

  GarantirDiretorioCache;
  FinalPath := MontarCaminhoLocalCache(AOrigPath, Size, MTime);

  { 2. Cache hit em disco (sobrevive a reinicios do programa) }
  if ArquivoLocalExisteSimples(FinalPath, LocalSz) and (LocalSz = Size) then
  begin
    hTouch := CreateFileW(PWideChar(WideString(FinalPath)), FILE_WRITE_ATTRIBUTES_W32,
      FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil, OPEN_EXISTING, 0, 0);
    if hTouch <> INVALID_HANDLE_VALUE then
    begin
      GetSystemTime(SysTime);
      SystemTimeToFileTime(SysTime, NowFT);
      SetFileTime(hTouch, nil, nil, @NowFT);
      CloseHandle(hTouch);
    end;
    FinalizarEntry(True, FinalPath, '');
    Exit;
  end;

  { 3. Copia sequencial de alta velocidade (buffer 1 MB) para arquivo .tmp + rename atomico }
  TmpPath := FinalPath + Format('.%d.%d.tmp', [Integer(GetCurrentProcessId), Integer(GetCurrentThreadId)]);
  hSrc := CreateFileW(PWideChar(WideString(AOrigPath)), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
    OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, 0);
  if hSrc = INVALID_HANDLE_VALUE then
  begin
    FinalizarEntry(False, '', 'Falha ao abrir origem na rede');
    Exit;
  end;

  hDst := CreateFileW(PWideChar(WideString(TmpPath)), GENERIC_WRITE, 0, nil,
    CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
  if hDst = INVALID_HANDLE_VALUE then
  begin
    CloseHandle(hSrc);
    FinalizarEntry(False, '', 'Falha ao criar arquivo temporario no cache local');
    Exit;
  end;

  OkCopy := False;
  ErrMsg := '';
  Copied := 0;
  GetMem(Buf, NET_COPY_CHUNK_BYTES);
  try
    while not FShuttingDown do
    begin
      BytesRead := 0;
      if not ReadFile(hSrc, Buf^, NET_COPY_CHUNK_BYTES, BytesRead, nil) then
      begin
        ErrMsg := 'Erro de leitura SMB (' + IntToStr(GetLastError) + ')';
        Break;
      end;
      if BytesRead = 0 then
      begin
        OkCopy := True;
        Break;
      end;

      BytesWritten := 0;
      if (not WriteFile(hDst, Buf^, BytesRead, BytesWritten, nil)) or (BytesWritten <> BytesRead) then
      begin
        ErrMsg := 'Erro de gravacao local (' + IntToStr(GetLastError) + ')';
        Break;
      end;

      Copied := Copied + BytesWritten;
      EnterCriticalSection(FCritSec);
      try
        E := BuscarOuCriarEntryLocked(AOrigPath, False);
        if E <> nil then
          E^.BytesCopied := Copied;
      finally
        LeaveCriticalSection(FCritSec);
      end;
    end;
  finally
    FreeMem(Buf);
    CloseHandle(hDst);
    CloseHandle(hSrc);
  end;

  if FShuttingDown or (not OkCopy) or (Copied <> Size) then
  begin
    DeleteFileW(PWideChar(WideString(TmpPath)));
    if ErrMsg = '' then
      ErrMsg := 'Copia interrompida ou incompleta';
    FinalizarEntry(False, '', ErrMsg);
    Exit;
  end;

  if not MoveFileExW(PWideChar(WideString(TmpPath)), PWideChar(WideString(FinalPath)),
    MOVEFILE_REPLACE_EXISTING) then
  begin
    { Se outra lane finalizou exatamente o mesmo arquivo em paralelo, aceita se integro }
    DeleteFileW(PWideChar(WideString(TmpPath)));
    if not (ArquivoLocalExisteSimples(FinalPath, LocalSz) and (LocalSz = Size)) then
    begin
      FinalizarEntry(False, '', 'Falha ao promover arquivo no cache local');
      Exit;
    end;
  end;

  FinalizarEntry(True, FinalPath, '');

  DoPrune := False;
  EnterCriticalSection(FCritSec);
  try
    FCopiedSincePruneBytes := FCopiedSincePruneBytes + Size;
    if FCopiedSincePruneBytes >= PRUNE_TRIGGER_BYTES then
    begin
      FCopiedSincePruneBytes := 0;
      DoPrune := True;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if DoPrune and (not FShuttingDown) then
    LimparCacheLRUSeNecessario;
end;

procedure TNetMediaCache.WorkerLoop(AThread: TThread; AHighLane: Boolean);
var
  WakeEv: THandle;
  JobKey, JobPath: string;
  E: PNetCacheEntry;
begin
  if AHighLane then
    WakeEv := FWakeHighEvent
  else
    WakeEv := FWakeLowEvent;

  while (not FShuttingDown) and (AThread <> nil) do
  begin
    if PegarProximoJob(AHighLane, JobKey, JobPath) then
    begin
      try
        ExecutarCopiaJob(JobKey, JobPath);
      except
        on Ex: Exception do
        begin
          EnterCriticalSection(FCritSec);
          try
            E := BuscarOuCriarEntryLocked(JobPath, False);
            if (E <> nil) and (E^.State = ncsCopying) then
            begin
              E^.State := ncsFailed;
              E^.LastError := Ex.ClassName + ': ' + Ex.Message;
              E^.LastFailTick := GetTickCount;
              if E^.ReadyEvent <> 0 then
                SetEvent(E^.ReadyEvent);
            end;
          finally
            LeaveCriticalSection(FCritSec);
          end;
        end;
      end;
    end
    else
      WaitForSingleObject(WakeEv, 500);
  end;
end;

initialization

finalization
  G_NetMediaCacheFinalized := True;
  FreeAndNil(G_NetMediaCache);
  if G_ShlwapiLib <> 0 then
  begin
    FreeLibrary(G_ShlwapiLib);
    G_ShlwapiLib := 0;
  end;

end.
