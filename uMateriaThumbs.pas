unit uMateriaThumbs;

{==============================================================================
  Letras Utility - Materias Separadas: miniaturas e duracao das entradas
  Fila de jobs com ate MAX_THUMB_WORKERS threads em segundo plano. Cada job gera a
  miniatura (GDI+, Shell Thumbnail ou quadro via ffmpeg) e a duracao (ffprobe ou
  propriedade do Shell) e devolve o resultado com PostMessage(WM_MATERIA_THUMB_DONE)
  para a janela dona, que assume o TMateriaThumbPayload.
  Extraido de uFormMaterias.pas sem mudanca de comportamento.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, ActiveX;

const
  WM_MATERIA_THUMB_DONE = WM_APP + 248;

const
  CLSID_ShellItem: TGUID = '{9AC9FBE1-E0A2-4AD6-B4EE-E212013EA917}';
  IID_IShellItemImageFactory: TGUID = '{BCC18B79-BA16-442F-80C4-8A59C30C463B}';
  IID_IPropertyStore: TGUID = '{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}';
  FMTID_MediaDuration: TGUID = '{64440490-4C8B-11D1-8B70-080036B11A03}';
  SIIGBF_RESIZETOFIT = $00000000;
  SIIGBF_THUMBNAILONLY = $00000008;
  GP_PIXELFORMAT_32BPPARGB = $0026200A;

type
  IShellItemImageFactory = interface(IUnknown)
    ['{BCC18B79-BA16-442F-80C4-8A59C30C463B}']
    function GetImage(size: TSize; flags: Integer; out phbm: HBITMAP): HResult; stdcall;
  end;

  TThumbPropKey = packed record
    fmtid: TGUID;
    pid: DWORD;
  end;
  PThumbPropKey = ^TThumbPropKey;

  TThumbPropVar = packed record
    vt: Word;
    wReserved1: Word;
    wReserved2: Word;
    wReserved3: Word;
    hVal: Int64;
  end;

  IPropertyStore = interface(IUnknown)
    ['{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}']
    function GetCount(out cProps: DWORD): HResult; stdcall;
    function GetAt(iProp: DWORD; out pkey: TThumbPropKey): HResult; stdcall;
    function GetValue(const key: TThumbPropKey; out pv: TThumbPropVar): HResult; stdcall;
    function SetValue(const key: TThumbPropKey; const propvar: TThumbPropVar): HResult; stdcall;
    function Commit: HResult; stdcall;
  end;

  TSHCreateItemFromParsingName = function(pszPath: PWideChar; const pbc: IBindCtx;
    const riid: TIID; out ppv): HResult; stdcall;
  TSHGetPropertyStoreFromParsingName = function(pszPath: PWideChar; const pbc: IBindCtx;
    flags: DWORD; const riid: TIID; out ppv): HResult; stdcall;

  TMateriaThumbPayload = class
  public
    IdMateria: Integer;
    Chave: string;
    Caminho: string;
    Tipo: string;
    HBmp: HBITMAP;
    DurSeg: Integer;
  end;

  TThumbJob = class
  public
    OwnerWnd: HWND;
    Gen: Integer;
    IdMateria: Integer;
    Chave: string;
    Caminho: string;
    Tipo: string;
    NeedsDur: Boolean;
    ProbeExe: string;
    FFmpegExe: string;
  end;

procedure EnfileirarThumbJob(AJob: TThumbJob);
procedure CancelarJobsThumbsDaJanela(AOwnerWnd: HWND);
procedure LimparFilaThumbsPendente;

implementation

uses
  Math, ShellAPI, uWebIcons, uMediaNetCache;

type
  TMateriaThumbThread = class(TThread)
  protected
    procedure ProcessarJob(AJob: TThumbJob);
    procedure Execute; override;
  public
    constructor Create;
  end;

const
  MAX_THUMB_WORKERS = 2;

var
  G_ThumbGdipCS: TRTLCriticalSection;
  G_ThumbQueueCS: TRTLCriticalSection;
  G_ThumbQueue: TList = nil;
  G_ThumbCSAlive: Boolean = False;
  G_ThumbShuttingDown: Boolean = False;
  G_ThumbWorkersAtivos: Integer = 0;
  G_ThumbGdipInitTried: Boolean = False;
  G_ThumbGdipReady: Boolean = False;
  G_ThumbCreateBmpFile: function(filename: PWideChar; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbCreateBmpStream: function(stream: IStream; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbGetImgWidth: function(image: Pointer; out width: Cardinal): Integer; stdcall = nil;
  G_ThumbGetImgHeight: function(image: Pointer; out height: Cardinal): Integer; stdcall = nil;
  G_ThumbCreateScan0: function(width, height, stride, format: Integer; scan0: Pointer; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbGetImgGfx: function(image: Pointer; out graphics: Pointer): Integer; stdcall = nil;
  G_ThumbGfxClear: function(graphics: Pointer; color: Cardinal): Integer; stdcall = nil;
  G_ThumbSetInterp: function(graphics: Pointer; mode: Integer): Integer; stdcall = nil;
  G_ThumbDrawImgRectI: function(graphics, image: Pointer; x, y, width, height: Integer): Integer; stdcall = nil;
  G_ThumbCreateHBmp: function(bitmap: Pointer; out hbmReturn: HBITMAP; background: Cardinal): Integer; stdcall = nil;
  G_ThumbDelGfx: function(graphics: Pointer): Integer; stdcall = nil;
  G_ThumbDisposeImg: function(image: Pointer): Integer; stdcall = nil;

function GarantirGdiPlusThumbApi: Boolean;
var
  HMod: HMODULE;
begin
  if G_ThumbShuttingDown then
  begin
    Result := False;
    Exit;
  end;
  if not G_ThumbGdipInitTried then
  begin
    G_ThumbGdipInitTried := True;
    if InitGdiPlus then
    begin
      HMod := GetModuleHandle('gdiplus.dll');
      if HMod = 0 then
        HMod := LoadLibrary('gdiplus.dll');
      if HMod <> 0 then
      begin
        @G_ThumbCreateBmpFile := GetProcAddress(HMod, 'GdipCreateBitmapFromFile');
        @G_ThumbCreateBmpStream := GetProcAddress(HMod, 'GdipCreateBitmapFromStream');
        @G_ThumbGetImgWidth := GetProcAddress(HMod, 'GdipGetImageWidth');
        @G_ThumbGetImgHeight := GetProcAddress(HMod, 'GdipGetImageHeight');
        @G_ThumbCreateScan0 := GetProcAddress(HMod, 'GdipCreateBitmapFromScan0');
        @G_ThumbGetImgGfx := GetProcAddress(HMod, 'GdipGetImageGraphicsContext');
        @G_ThumbGfxClear := GetProcAddress(HMod, 'GdipGraphicsClear');
        @G_ThumbSetInterp := GetProcAddress(HMod, 'GdipSetInterpolationMode');
        @G_ThumbDrawImgRectI := GetProcAddress(HMod, 'GdipDrawImageRectI');
        @G_ThumbCreateHBmp := GetProcAddress(HMod, 'GdipCreateHBITMAPFromBitmap');
        @G_ThumbDelGfx := GetProcAddress(HMod, 'GdipDeleteGraphics');
        @G_ThumbDisposeImg := GetProcAddress(HMod, 'GdipDisposeImage');
        G_ThumbGdipReady := Assigned(G_ThumbCreateBmpFile) and Assigned(G_ThumbGetImgWidth) and
          Assigned(G_ThumbGetImgHeight) and Assigned(G_ThumbCreateScan0) and
          Assigned(G_ThumbGetImgGfx) and Assigned(G_ThumbGfxClear) and
          Assigned(G_ThumbDrawImgRectI) and Assigned(G_ThumbCreateHBmp) and
          Assigned(G_ThumbDelGfx) and Assigned(G_ThumbDisposeImg);
      end;
    end;
  end;
  Result := G_ThumbGdipReady;
end;

function CarregarArquivoParaStreamMemoria(const ACaminho: string; out AStm: IStream): Boolean;
const
  MAX_STREAM_IMG = 64 * 1024 * 1024;
  CHUNK_SZ       = 512 * 1024;
var
  hFile: THandle;
  SizeLo, SizeHi, Rem, ToRead, Got: DWORD;
  HMem: HGLOBAL;
  P: PByte;
  OkRead: Boolean;
begin
  Result := False;
  AStm := nil;
  if Trim(ACaminho) = '' then Exit;

  hFile := CreateFileW(PWideChar(WideString(ACaminho)), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
    OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, 0);
  if hFile = INVALID_HANDLE_VALUE then Exit;

  try
    SizeHi := 0;
    SizeLo := GetFileSize(hFile, @SizeHi);
    if (SizeLo = INVALID_FILE_SIZE) or (SizeHi <> 0) or (SizeLo = 0) or (SizeLo > MAX_STREAM_IMG) then
      Exit;

    HMem := GlobalAlloc(GMEM_MOVEABLE, SizeLo);
    if HMem = 0 then Exit;

    OkRead := False;
    P := GlobalLock(HMem);
    if P <> nil then
    try
      Rem := SizeLo;
      OkRead := True;
      while Rem > 0 do
      begin
        if Rem > CHUNK_SZ then ToRead := CHUNK_SZ else ToRead := Rem;
        Got := 0;
        if (not ReadFile(hFile, P^, ToRead, Got, nil)) or (Got = 0) then
        begin
          OkRead := False;
          Break;
        end;
        Inc(P, Got);
        Dec(Rem, Got);
      end;
    finally
      GlobalUnlock(HMem);
    end;

    if OkRead and Succeeded(CreateStreamOnHGlobal(HMem, True, AStm)) and (AStm <> nil) then
      Result := True
    else
      GlobalFree(HMem);
  finally
    CloseHandle(hFile);
  end;
end;

function ExtrairThumbImagemGdipHBmp(const ACaminho: string; MaxW, MaxH: Integer): HBITMAP;
var
  WPath: WideString;
  SrcImg, DstImg, Gfx: Pointer;
  OrigW, OrigH: Cardinal;
  TW, TH: Integer;
  Scale: Double;
  HBmp: HBITMAP;
  MemStm: IStream;
  HasMemStm: Boolean;
begin
  Result := 0;
  if G_ThumbShuttingDown or (not G_ThumbCSAlive) then Exit;
  if Trim(ACaminho) = '' then Exit;
  if (MaxW <= 0) or (MaxH <= 0) then Exit;

  { Le os bytes do arquivo FORA da secao critica GDI+ para nunca travar outras threads em I/O SMB }
  MemStm := nil;
  HasMemStm := CarregarArquivoParaStreamMemoria(ACaminho, MemStm);
  if (not HasMemStm) and (not ArquivoExisteFast(ACaminho)) then Exit;

  EnterCriticalSection(G_ThumbGdipCS);
  try
    if not GarantirGdiPlusThumbApi then Exit;

    WPath := ACaminho;
    SrcImg := nil;
    DstImg := nil;
    Gfx := nil;
    try
      if HasMemStm and Assigned(G_ThumbCreateBmpStream) then
      begin
        if G_ThumbCreateBmpStream(MemStm, SrcImg) <> 0 then
          SrcImg := nil;
      end;
      if SrcImg = nil then
      begin
        if (G_ThumbCreateBmpFile(PWideChar(WPath), SrcImg) <> 0) or (SrcImg = nil) then Exit;
      end;

      OrigW := 0;
      OrigH := 0;
      G_ThumbGetImgWidth(SrcImg, OrigW);
      G_ThumbGetImgHeight(SrcImg, OrigH);
      if (OrigW = 0) or (OrigH = 0) then Exit;

      Scale := Min(MaxW / OrigW, MaxH / OrigH);
      if Scale > 1.0 then Scale := 1.0;
      TW := Max(1, Round(OrigW * Scale));
      TH := Max(1, Round(OrigH * Scale));

      if (G_ThumbCreateScan0(TW, TH, 0, GP_PIXELFORMAT_32BPPARGB, nil, DstImg) <> 0) or (DstImg = nil) then
        Exit;

      if (G_ThumbGetImgGfx(DstImg, Gfx) <> 0) or (Gfx = nil) then
        Exit;

      G_ThumbGfxClear(Gfx, $FF0A0F1C);
      if Assigned(G_ThumbSetInterp) then
        G_ThumbSetInterp(Gfx, 7);
      G_ThumbDrawImgRectI(Gfx, SrcImg, 0, 0, TW, TH);

      HBmp := 0;
      if (G_ThumbCreateHBmp(DstImg, HBmp, $FF0A0F1C) = 0) and (HBmp <> 0) then
        Result := HBmp;
    finally
      if Gfx <> nil then G_ThumbDelGfx(Gfx);
      if DstImg <> nil then G_ThumbDisposeImg(DstImg);
      if SrcImg <> nil then G_ThumbDisposeImg(SrcImg);
      MemStm := nil;
    end;
  finally
    LeaveCriticalSection(G_ThumbGdipCS);
  end;
end;

function ProbeDuracaoShellProperty(const ACaminho: string): Double;
var
  Shell32Handle: HMODULE;
  SHGetPropStore: TSHGetPropertyStoreFromParsingName;
  Store: IPropertyStore;
  WPath: WideString;
  PK: TThumbPropKey;
  PV: TThumbPropVar;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not FileExists(ACaminho)) then Exit;

  Shell32Handle := GetModuleHandle('shell32.dll');
  if Shell32Handle = 0 then
    Shell32Handle := LoadLibrary('shell32.dll');
  if Shell32Handle = 0 then Exit;

  @SHGetPropStore := GetProcAddress(Shell32Handle, 'SHGetPropertyStoreFromParsingName');
  if not Assigned(SHGetPropStore) then Exit;

  WPath := ACaminho;
  if Succeeded(SHGetPropStore(PWideChar(WPath), nil, 0, IID_IPropertyStore, Store)) and (Store <> nil) then
  try
    PK.fmtid := FMTID_MediaDuration;
    PK.pid := 3;
    FillChar(PV, SizeOf(PV), 0);
    if Succeeded(Store.GetValue(PK, PV)) then
    begin
      if ((PV.vt = 20) or (PV.vt = 21)) and (PV.hVal > 0) then
        Result := PV.hVal / 10000000.0;
    end;
  finally
    Store := nil;
  end;
end;

function ProbeDuracaoFFprobeExe(const AProbeExe, ACaminho: string): Double;
var
  Cmd, OutStr, S: string;
  SA: TSecurityAttributes;
  hRead, hWrite: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buf: array[0..511] of Char;
  BytesRead: DWORD;
  WaitRes: DWORD;
  MS: TMemoryStream;
  Lines: TStringList;
  I: Integer;
  ValD: Double;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not ArquivoExisteFast(ACaminho)) then Exit;
  if Trim(AProbeExe) = '' then Exit;
  if (ExtractFilePath(AProbeExe) <> '') and (not ArquivoExisteFast(AProbeExe)) then Exit;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;
  if not CreatePipe(hRead, hWrite, @SA, 0) then Exit;

  try
    SetHandleInformation(hRead, HANDLE_FLAG_INHERIT, 0);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
    SI.wShowWindow := SW_HIDE;
    SI.hStdOutput := hWrite;
    SI.hStdError := hWrite;

    Cmd := '"' + AProbeExe + '" -v quiet -probesize 1000000 -analyzeduration 1000000 -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "' + ACaminho + '"';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;

      WaitRes := WaitForSingleObject(PI.hProcess, 3000);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);

      MS := TMemoryStream.Create;
      try
        while ReadFile(hRead, Buf, SizeOf(Buf), BytesRead, nil) and (BytesRead > 0) do
          MS.WriteBuffer(Buf[0], BytesRead);
        if MS.Size > 0 then
        begin
          SetLength(OutStr, MS.Size);
          MS.Position := 0;
          MS.ReadBuffer(OutStr[1], MS.Size);
        end
        else
          OutStr := '';
      finally
        MS.Free;
      end;

      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);

      Lines := TStringList.Create;
      try
        Lines.Text := OutStr;
        for I := 0 to Lines.Count - 1 do
        begin
          S := Trim(Lines[I]);
          if S = '' then Continue;
          S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
          S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
          ValD := StrToFloatDef(S, 0.0);
          if ValD > 0 then
          begin
            Result := ValD;
            Break;
          end;
        end;
      finally
        Lines.Free;
      end;
    end;
  finally
    if hWrite <> 0 then CloseHandle(hWrite);
    if hRead <> 0 then CloseHandle(hRead);
  end;
end;

function ExtrairFrameVideoFFmpegHBmp(const AFFmpegExe, ACaminho: string; ADurSeg: Double): HBITMAP;
var
  TempDir: array[0..MAX_PATH] of Char;
  TmpBmp, SeekStr, Cmd: string;
  SeekSec: Double;

  function ExecutarCapturaFFmpeg(const ASeekOpt: string): Boolean;
  var
    SI: TStartupInfo;
    PI: TProcessInformation;
    WaitRes: DWORD;
    SR: TSearchRec;
  begin
    Result := False;
    if FileExists(TmpBmp) then
      DeleteFile(TmpBmp);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    if ASeekOpt <> '' then
      Cmd := '"' + AFFmpegExe + '" -y -hide_banner -loglevel quiet -ss ' + ASeekOpt +
             ' -i "' + ACaminho + '" -vframes 1 -vf "scale=320:180:force_original_aspect_ratio=decrease" -f image2 "' + TmpBmp + '"'
    else
      Cmd := '"' + AFFmpegExe + '" -y -hide_banner -loglevel quiet -i "' + ACaminho +
             '" -vframes 1 -vf "scale=320:180:force_original_aspect_ratio=decrease" -f image2 "' + TmpBmp + '"';

    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      WaitRes := WaitForSingleObject(PI.hProcess, 5000);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);
      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);
    end;

    if FileExists(TmpBmp) then
    begin
      if FindFirst(TmpBmp, faAnyFile, SR) = 0 then
      begin
        Result := SR.Size > 0;
        FindClose(SR);
      end;
    end;
  end;

begin
  Result := 0;
  if (Trim(ACaminho) = '') or (not ArquivoExisteFast(ACaminho)) then Exit;
  if Trim(AFFmpegExe) = '' then Exit;
  if (ExtractFilePath(AFFmpegExe) <> '') and (not ArquivoExisteFast(AFFmpegExe)) then Exit;

  if GetTempPath(SizeOf(TempDir), TempDir) = 0 then Exit;
  TmpBmp := IncludeTrailingPathDelimiter(string(TempDir)) +
            Format('lu_th_%d_%d_%d.bmp', [GetCurrentProcessId, GetCurrentThreadId, GetTickCount]);

  try
    if ADurSeg > 0 then
    begin
      SeekSec := ADurSeg * 0.12;
      if SeekSec > 1.5 then SeekSec := 1.5;
      if SeekSec < 0.2 then SeekSec := 0;
    end
    else
      SeekSec := 1.0;

    if SeekSec > 0.05 then
      SeekStr := StringReplace(Format('%.2f', [SeekSec]), ',', '.', [rfReplaceAll])
    else
      SeekStr := '';

    if (SeekStr <> '') and ExecutarCapturaFFmpeg(SeekStr) then
      Result := LoadImage(0, PChar(TmpBmp), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE or LR_CREATEDIBSECTION)
    else if ExecutarCapturaFFmpeg('') then
      Result := LoadImage(0, PChar(TmpBmp), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE or LR_CREATEDIBSECTION);
  finally
    if FileExists(TmpBmp) then
      DeleteFile(TmpBmp);
  end;
end;

procedure EnfileirarThumbJob(AJob: TThumbJob);
var
  SpawnWorker: Boolean;
begin
  if AJob = nil then Exit;
  if G_ThumbShuttingDown or (not G_ThumbCSAlive) then
  begin
    AJob.Free;
    Exit;
  end;

  SpawnWorker := False;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue = nil then
      G_ThumbQueue := TList.Create;
    G_ThumbQueue.Add(AJob);
    if G_ThumbWorkersAtivos < MAX_THUMB_WORKERS then
    begin
      Inc(G_ThumbWorkersAtivos);
      SpawnWorker := True;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;

  if SpawnWorker then
  begin
    try
      TMateriaThumbThread.Create;
    except
      EnterCriticalSection(G_ThumbQueueCS);
      try
        if G_ThumbWorkersAtivos > 0 then
          Dec(G_ThumbWorkersAtivos);
      finally
        LeaveCriticalSection(G_ThumbQueueCS);
      end;
    end;
  end;
end;

function PegarProximoThumbJobOuSair: TThumbJob;
begin
  Result := nil;
  if not G_ThumbCSAlive then Exit;

  EnterCriticalSection(G_ThumbQueueCS);
  try
    if (not G_ThumbShuttingDown) and (G_ThumbQueue <> nil) and (G_ThumbQueue.Count > 0) then
    begin
      Result := TThumbJob(G_ThumbQueue[0]);
      G_ThumbQueue.Delete(0);
    end
    else
    begin
      { Decrementa atomicamente dentro do mesmo lock para nunca deixar job orfao na fila }
      if G_ThumbWorkersAtivos > 0 then
        Dec(G_ThumbWorkersAtivos);
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

constructor TMateriaThumbThread.Create;
begin
  inherited Create(True);
  FreeOnTerminate := True;
  Priority := tpLower;
  Resume;
end;

procedure TMateriaThumbThread.ProcessarJob(AJob: TThumbJob);
var
  Payload: TMateriaThumbPayload;
  Shell32Handle: HMODULE;
  SHCreateItem: TSHCreateItemFromParsingName;
  Factory: IShellItemImageFactory;
  WPath: WideString;
  Sz: TSize;
  HBmp: HBITMAP;
  DurD: Double;
  WorkPath: string;
  IsRemoteDirect: Boolean;
begin
  if (AJob = nil) or Terminated or G_ThumbShuttingDown or (not IsWindow(AJob.OwnerWnd)) then Exit;

  Payload := TMateriaThumbPayload.Create;
  Payload.IdMateria := AJob.IdMateria;
  Payload.Chave := AJob.Chave;
  Payload.Caminho := AJob.Caminho;
  Payload.Tipo := AJob.Tipo;
  Payload.HBmp := 0;
  Payload.DurSeg := 0;
  DurD := 0.0;
  try
    try
      WorkPath := AJob.Caminho;
      if EhCaminhoRede(AJob.Caminho) then
      begin
        if not NetMediaCache.TentarObterLocalPronto(AJob.Caminho, WorkPath) then
        begin
          if SameText(AJob.Tipo, 'IMAGEM') then
          begin
            { Imagens de rede sao copiadas 1 unica vez para SSD local e servidas de la }
            if not NetMediaCache.GarantirLocalParaUso(AJob.Caminho, 15000, WorkPath) then
              WorkPath := AJob.Caminho;
          end
          else
            WorkPath := AJob.Caminho;
        end;
      end;

      IsRemoteDirect := EhCaminhoRede(WorkPath);

      if (not Terminated) and (not G_ThumbShuttingDown) and ArquivoExisteFast(WorkPath) then
      begin
        if AJob.NeedsDur and (not Terminated) and (not G_ThumbShuttingDown) and IsWindow(AJob.OwnerWnd) then
        begin
          DurD := ProbeDuracaoFFprobeExe(AJob.ProbeExe, WorkPath);
          if (DurD <= 0) and (not IsRemoteDirect) then
            DurD := ProbeDuracaoShellProperty(WorkPath);
          if DurD > 0 then
            Payload.DurSeg := Max(1, Round(DurD));
        end;

        if (not Terminated) and (not G_ThumbShuttingDown) and SameText(AJob.Tipo, 'IMAGEM') then
          Payload.HBmp := ExtrairThumbImagemGdipHBmp(WorkPath, 320, 180);

        { NUNCA invocar Shell Thumbnail (IShellItemImageFactory) diretamente sobre UNC/SMB:
          em NAS Windows Shell pode travar 5..30s e prender handles remotos }
        if (not Terminated) and (not G_ThumbShuttingDown) and (Payload.HBmp = 0) and (not IsRemoteDirect) then
        begin
          Shell32Handle := GetModuleHandle('shell32.dll');
          if Shell32Handle = 0 then
            Shell32Handle := LoadLibrary('shell32.dll');
          if Shell32Handle <> 0 then
          begin
            @SHCreateItem := GetProcAddress(Shell32Handle, 'SHCreateItemFromParsingName');
            if Assigned(SHCreateItem) then
            begin
              WPath := WorkPath;
              if Succeeded(SHCreateItem(PWideChar(WPath), nil, IID_IShellItemImageFactory, Factory)) and
                 (Factory <> nil) then
              begin
                Sz.cx := 320;
                Sz.cy := 180;
                HBmp := 0;
                if SameText(AJob.Tipo, 'IMAGEM') then
                begin
                  if Succeeded(Factory.GetImage(Sz, SIIGBF_RESIZETOFIT, HBmp)) and (HBmp <> 0) then
                    Payload.HBmp := HBmp;
                end
                else
                begin
                  if Succeeded(Factory.GetImage(Sz, SIIGBF_THUMBNAILONLY, HBmp)) and (HBmp <> 0) then
                    Payload.HBmp := HBmp;
                end;
                Factory := nil;
              end;
            end;
          end;
        end;

        if (not Terminated) and (Payload.HBmp = 0) and SameText(AJob.Tipo, 'VIDEO') then
          Payload.HBmp := ExtrairFrameVideoFFmpegHBmp(AJob.FFmpegExe, WorkPath, DurD);
      end;

      if G_ThumbShuttingDown or (not IsWindow(AJob.OwnerWnd)) or
         (not PostMessage(AJob.OwnerWnd, WM_MATERIA_THUMB_DONE, WPARAM(AJob.Gen), LPARAM(Payload))) then
      begin
        if Payload.HBmp <> 0 then
          DeleteObject(Payload.HBmp);
        Payload.Free;
      end;
    except
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
  finally
  end;
end;

procedure TMateriaThumbThread.Execute;
var
  InitHr: HResult;
  Job: TThumbJob;
  Decrementado: Boolean;
begin
  InitHr := CoInitialize(nil);
  Decrementado := False;
  try
    while not Terminated do
    begin
      Job := PegarProximoThumbJobOuSair;
      if Job = nil then
      begin
        Decrementado := True;
        Break;
      end;
      try
        ProcessarJob(Job);
      finally
        Job.Free;
      end;
    end;
  finally
    if Succeeded(InitHr) then
      CoUninitialize;
    if (not Decrementado) and G_ThumbCSAlive then
    begin
      EnterCriticalSection(G_ThumbQueueCS);
      try
        if G_ThumbWorkersAtivos > 0 then
          Dec(G_ThumbWorkersAtivos);
      finally
        LeaveCriticalSection(G_ThumbQueueCS);
      end;
    end;
  end;
end;

procedure CancelarJobsThumbsDaJanela(AOwnerWnd: HWND);
var
  I: Integer;
  J: TThumbJob;
begin
  if (AOwnerWnd = 0) or (not G_ThumbCSAlive) then Exit;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue <> nil then
    begin
      for I := G_ThumbQueue.Count - 1 downto 0 do
      begin
        J := TThumbJob(G_ThumbQueue[I]);
        if (J <> nil) and (J.OwnerWnd = AOwnerWnd) then
        begin
          J.Free;
          G_ThumbQueue.Delete(I);
        end;
      end;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

procedure LimparFilaThumbsPendente;
var
  I: Integer;
begin
  if not G_ThumbCSAlive then Exit;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue <> nil then
    begin
      for I := 0 to G_ThumbQueue.Count - 1 do
        TObject(G_ThumbQueue[I]).Free;
      G_ThumbQueue.Clear;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

var
  G_ThumbWaitStart: Cardinal;

initialization
  InitializeCriticalSection(G_ThumbGdipCS);
  InitializeCriticalSection(G_ThumbQueueCS);
  G_ThumbQueue := TList.Create;
  G_ThumbCSAlive := True;

finalization
  G_ThumbShuttingDown := True;
  G_ThumbGdipReady := False;
  if G_ThumbCSAlive then
  begin
    LimparFilaThumbsPendente;
    G_ThumbWaitStart := GetTickCount;
    while (G_ThumbWorkersAtivos > 0) and ((GetTickCount - G_ThumbWaitStart) < 2000) do
      Sleep(10);
    { Se ainda ha worker preso (ex.: ffprobe/ffmpeg em arquivo de rede lento), NAO destroi
      os locks que ele ainda vai usar: o processo esta encerrando, o vazamento e inofensivo
      e evita Access Violation ao fechar o programa. }
    if G_ThumbWorkersAtivos <= 0 then
    begin
      G_ThumbCSAlive := False;
      FreeAndNil(G_ThumbQueue);
      DeleteCriticalSection(G_ThumbQueueCS);
      DeleteCriticalSection(G_ThumbGdipCS);
    end;
  end;

end.
