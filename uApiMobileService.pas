unit uApiMobileService;

{==============================================================================
  Letras Utility - Gerenciador da API Mobile LAN (Node.js em Segundo Plano)
  - Inicia/Para/Reinicia `mobile\server\dist\index.js` via CreateProcess com
    CREATE_NO_WINDOW (invisivel, sem janela CMD) e log em arquivo.
  - Sondagem assincrona (thread dedicada com TIdHTTP) em /api/diagnostics
    para alimentar em tempo real a KPI da Tela Principal e o Monitor Estilo 1.
  - Encerramento limpo do processo filho ao fechar o LetrasUtility.exe.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs, ShellAPI, IdHTTP;

const
  WM_API_MOBILE_STATUS = WM_APP + 413;

type
  TApiMobileEstado = (amsOffline, amsIniciando, amsOnline, amsErro);

  TApiMobileLogEntry = record
    Timestamp: string;
    Act: string;
    Param: string;
    Ok: Boolean;
    LatencyMs: Integer;
    ErrorMsg: string;
  end;

  TApiMobileLanIp = record
    Iface: string;
    Ip: string;
  end;

  TApiMobileDiagSnapshot = record
    Estado: TApiMobileEstado;
    IniciadoPeloDesktop: Boolean;
    Pid: Integer;
    NodeVersion: string;
    UptimeSec: Integer;
    RssMB: string;
    HeapUsedMB: string;
    ServerPort: Integer;
    PrimaryLanIp: string;
    LanIps: array of TApiMobileLanIp;
    WsClients: Integer;
    WsMobileClients: Integer;
    WsWebClients: Integer;
    WebRunning: Boolean;
    WebPort: Integer;
    WebDistReady: Boolean;
    WebRequestsServed: Integer;
    WebLastError: string;
    FirebirdOnline: Boolean;
    FirebirdLatencyMs: Integer;
    FirebirdTarget: string;
    FirebirdError: string;
    DesktopBridgeOnline: Boolean;
    TelaoVisivel: Boolean;
    ProgramOwner: string;
    ProgramTitle: string;
    PreviewTitle: string;
    HinoAtivo: Boolean;
    HinoTitulo: string;
    TotalDispatched: Integer;
    TotalFailed: Integer;
    RecentLogs: array of TApiMobileLogEntry;
    UltimoErro: string;
    AtualizadoEm: TDateTime;
  end;

  TApiMobileService = class
  private
    FLock: TCriticalSection;
    FSnapshot: TApiMobileDiagSnapshot;
    FProcHandle: THandle;
    FProcId: DWORD;
    FPort: Integer;
    FWebPort: Integer;
    FIniciadoTick: Cardinal;
    FSondando: Boolean;
    FActiveProbes: Integer;
    FShuttingDown: Boolean;
    FLogFilePath: string;
    FInternalSecret: string;
    function LocalizarNodeExe: string;
    function LocalizarServerDir: string;
    function LocalizarWebDistIndex: string;
    function ObterSegredoInterno: string;
    function ProcessoFilhoVivo: Boolean;
    procedure FecharHandleProcesso;
    procedure TentarShutdownHttpLocal;
    procedure AplicarDiagnosticoJson(const AJson: string);
    procedure MarcarOfflineOuIniciando(const AErro: string);
  public
    constructor Create;
    destructor Destroy; override;

    function ApiProntaParaIniciar(out ADetalhe: string): Boolean;
    function WebProntoParaIniciar(out ADetalhe: string): Boolean;
    function VerificarOnlineRapido(ATimeoutMs: Integer = 700): Boolean;
    function IniciarServidor(out AErro: string; AIniciarWeb: Boolean = False): Boolean;
    function IniciarServidorWeb(out AErro: string): Boolean;
    function PararServidorWeb(out AErro: string): Boolean;
    procedure PararServidor;
    function ReiniciarServidor(out AErro: string): Boolean;
    procedure SolicitarSondagemAsync(ANotifyHwnd1: HWND; ANotifyHwnd2: HWND = 0);
    procedure ObterSnapshot(out ASnap: TApiMobileDiagSnapshot);
    procedure LiberarFirewallPortas;
    procedure LiberarFirewallPorta3001;
    function LerUltimasLinhasLogNode(AMaxLinhas: Integer = 40): string;
    procedure FinalizarAoEncerrar;

    property Port: Integer read FPort;
    property WebPort: Integer read FWebPort;
    property LogFilePath: string read FLogFilePath;
  end;

function ApiMobileService: TApiMobileService;
function ApiMobileServiceAtivo: Boolean;
function FormatarUptimeSeg(ASeg: Integer): string;

implementation

uses
  uCriptografia;

const
  CREATE_NO_WINDOW = $08000000;

var
  G_ApiMobileService: TApiMobileService = nil;
  G_ApiMobileFinalized: Boolean = False;

function IsDebuggerPresent: BOOL; stdcall; external kernel32 name 'IsDebuggerPresent';

function EmModoDebug: Boolean;
begin
  // Evita que a thread de sondagem fique disparando requisicoes/excecoes Indy durante o debug na IDE.
  {$WARN SYMBOL_PLATFORM OFF}
  Result := (DebugHook <> 0) or IsDebuggerPresent;
  {$WARN SYMBOL_PLATFORM ON}
end;

type
  TApiMobileProbeThread = class(TThread)
  private
    FService: TApiMobileService;
    FPort: Integer;
    FHwnd1: HWND;
    FHwnd2: HWND;
  protected
    procedure Execute; override;
  public
    constructor Create(AService: TApiMobileService; APort: Integer; AHwnd1, AHwnd2: HWND);
  end;

function ApiMobileServiceAtivo: Boolean;
begin
  Result := (G_ApiMobileService <> nil) and (not G_ApiMobileFinalized);
end;

function ApiMobileService: TApiMobileService;
begin
  if G_ApiMobileService = nil then
    G_ApiMobileService := TApiMobileService.Create;
  Result := G_ApiMobileService;
end;

function FormatarUptimeSeg(ASeg: Integer): string;
var
  H, M, S: Integer;
begin
  if ASeg < 0 then ASeg := 0;
  H := ASeg div 3600;
  M := (ASeg mod 3600) div 60;
  S := ASeg mod 60;
  Result := Format('%.2dh %.2dm %.2ds', [H, M, S]);
end;

{ --- Mini Parser JSON leve para /api/diagnostics --- }

function SafeUtf8ToAnsi(const S: string): string;
var
  Dec: string;
begin
  Result := S;
  if S = '' then Exit;
  Dec := UTF8ToAnsi(S);
  if Dec <> '' then
    Result := Dec;
end;

function JsonUnescape(const S: string): string;
var
  Src: string;
  I, Len, Code: Integer;
  Ch: Char;
begin
  Src := SafeUtf8ToAnsi(S);
  Result := '';
  I := 1;
  Len := Length(Src);
  while I <= Len do
  begin
    Ch := Src[I];
    if (Ch = '\') and (I < Len) then
    begin
      Inc(I);
      case Src[I] of
        '"': Result := Result + '"';
        '\': Result := Result + '\';
        '/': Result := Result + '/';
        'n': Result := Result + ' ';
        'r': ;
        't': Result := Result + ' ';
        'u':
          if I + 4 <= Len then
          begin
            Code := StrToIntDef('$' + Copy(Src, I + 1, 4), 32);
            if (Code >= 32) and (Code <= 255) then
              Result := Result + Char(Code)
            else
              Result := Result + '?';
            Inc(I, 4);
          end;
      else
        Result := Result + Src[I];
      end;
    end
    else
      Result := Result + Ch;
    Inc(I);
  end;
end;

function JsonExtrairSecao(const AJson, AKey: string): string;
var
  Pat, Sub: string;
  P, I, Depth: Integer;
  InStr, Esc: Boolean;
  OpenCh, CloseCh: Char;
begin
  Result := '';
  Pat := '"' + AKey + '":';
  P := Pos(Pat, AJson);
  if P <= 0 then Exit;
  I := P + Length(Pat);
  while (I <= Length(AJson)) and (AJson[I] in [' ', #9, #10, #13]) do Inc(I);
  if I > Length(AJson) then Exit;
  if not (AJson[I] in ['{', '[']) then Exit;
  OpenCh := AJson[I];
  if OpenCh = '{' then CloseCh := '}' else CloseCh := ']';

  Depth := 0;
  InStr := False;
  Esc := False;
  Sub := '';
  while I <= Length(AJson) do
  begin
    if InStr then
    begin
      if Esc then
        Esc := False
      else if AJson[I] = '\' then
        Esc := True
      else if AJson[I] = '"' then
        InStr := False;
    end
    else
    begin
      if AJson[I] = '"' then
        InStr := True
      else if AJson[I] = OpenCh then
        Inc(Depth)
      else if AJson[I] = CloseCh then
      begin
        Dec(Depth);
        if Depth = 0 then
        begin
          Result := Copy(AJson, P + Length(Pat), I - (P + Length(Pat)) + 1);
          Exit;
        end;
      end;
    end;
    Inc(I);
  end;
end;

function JsonGetStr(const AJson, AKey: string; const ADefault: string = ''): string;
var
  Pat: string;
  P, I, StartIdx: Integer;
  Esc: Boolean;
begin
  Result := ADefault;
  Pat := '"' + AKey + '":';
  P := Pos(Pat, AJson);
  if P <= 0 then Exit;
  I := P + Length(Pat);
  while (I <= Length(AJson)) and (AJson[I] in [' ', #9, #10, #13]) do Inc(I);
  if (I > Length(AJson)) or (AJson[I] <> '"') then Exit;
  Inc(I);
  StartIdx := I;
  Esc := False;
  while I <= Length(AJson) do
  begin
    if Esc then
      Esc := False
    else if AJson[I] = '\' then
      Esc := True
    else if AJson[I] = '"' then
    begin
      Result := JsonUnescape(Copy(AJson, StartIdx, I - StartIdx));
      Exit;
    end;
    Inc(I);
  end;
end;

function JsonGetRawToken(const AJson, AKey: string): string;
var
  Pat: string;
  P, I, StartIdx: Integer;
begin
  Result := '';
  Pat := '"' + AKey + '":';
  P := Pos(Pat, AJson);
  if P <= 0 then Exit;
  I := P + Length(Pat);
  while (I <= Length(AJson)) and (AJson[I] in [' ', #9, #10, #13]) do Inc(I);
  StartIdx := I;
  while (I <= Length(AJson)) and (not (AJson[I] in [',', '}', ']', ' ', #9, #10, #13])) do
    Inc(I);
  Result := Trim(Copy(AJson, StartIdx, I - StartIdx));
end;

function JsonGetInt(const AJson, AKey: string; ADefault: Integer = 0): Integer;
begin
  Result := StrToIntDef(JsonGetRawToken(AJson, AKey), ADefault);
end;

function JsonGetBool(const AJson, AKey: string; ADefault: Boolean = False): Boolean;
var
  Tok: string;
begin
  Tok := LowerCase(JsonGetRawToken(AJson, AKey));
  if Tok = 'true' then Result := True
  else if Tok = 'false' then Result := False
  else Result := ADefault;
end;

procedure JsonSplitArrayObjects(const AArrayJson: string; AList: TStrings);
var
  I, Depth, ObjStart: Integer;
  InStr, Esc: Boolean;
begin
  AList.Clear;
  Depth := 0;
  ObjStart := 0;
  InStr := False;
  Esc := False;
  for I := 1 to Length(AArrayJson) do
  begin
    if InStr then
    begin
      if Esc then Esc := False
      else if AArrayJson[I] = '\' then Esc := True
      else if AArrayJson[I] = '"' then InStr := False;
    end
    else
    begin
      if AArrayJson[I] = '"' then InStr := True
      else if AArrayJson[I] = '{' then
      begin
        if Depth = 0 then ObjStart := I;
        Inc(Depth);
      end
      else if AArrayJson[I] = '}' then
      begin
        Dec(Depth);
        if (Depth = 0) and (ObjStart > 0) then
        begin
          AList.Add(Copy(AArrayJson, ObjStart, I - ObjStart + 1));
          ObjStart := 0;
        end;
      end;
    end;
  end;
end;

function FormatarHoraIsoCurta(const AIso: string): string;
var
  P: Integer;
  UtcSt, LocSt: TSystemTime;
begin
  // Converte "2026-11-19T23:31:44.123Z" (UTC) para horario local "20:31:44"
  if (Length(AIso) >= 19) and (AIso[5] = '-') and (AIso[8] = '-') and (AIso[11] = 'T') then
  begin
    FillChar(UtcSt, SizeOf(UtcSt), 0);
    UtcSt.wYear   := StrToIntDef(Copy(AIso, 1, 4), 2026);
    UtcSt.wMonth  := StrToIntDef(Copy(AIso, 6, 2), 1);
    UtcSt.wDay    := StrToIntDef(Copy(AIso, 9, 2), 1);
    UtcSt.wHour   := StrToIntDef(Copy(AIso, 12, 2), 0);
    UtcSt.wMinute := StrToIntDef(Copy(AIso, 15, 2), 0);
    UtcSt.wSecond := StrToIntDef(Copy(AIso, 18, 2), 0);
    if SystemTimeToTzSpecificLocalTime(nil, UtcSt, LocSt) then
    begin
      Result := Format('%.2d:%.2d:%.2d', [LocSt.wHour, LocSt.wMinute, LocSt.wSecond]);
      Exit;
    end;
  end;
  P := Pos('T', AIso);
  if (P > 0) and (Length(AIso) >= P + 8) then
    Result := Copy(AIso, P + 1, 8)
  else
    Result := Copy(AIso, 1, 8);
end;

procedure AplicarHeaderSegredoInterno(AHttp: TIdHTTP; const ASecret: string);
var
  Clean: string;
begin
  if AHttp = nil then Exit;
  Clean := Trim(StringReplace(StringReplace(ASecret, #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]));
  if Clean = '' then Exit;
  AHttp.Request.CustomHeaders.FoldLines := False;
  AHttp.Request.CustomHeaders.FoldLength := 1024;
  AHttp.Request.CustomHeaders.Add('X-Internal-Secret: ' + Clean);
end;

{ TApiMobileProbeThread }

constructor TApiMobileProbeThread.Create(AService: TApiMobileService; APort: Integer;
  AHwnd1, AHwnd2: HWND);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FService := AService;
  FPort := APort;
  FHwnd1 := AHwnd1;
  FHwnd2 := AHwnd2;
  Resume;
end;

procedure TApiMobileProbeThread.Execute;
var
  Http: TIdHTTP;
  Body, Secret: string;
begin
  try
    if (not EmModoDebug) and (not G_ApiMobileFinalized) and (FService <> nil) and (not FService.FShuttingDown) then
    begin
      Secret := FService.ObterSegredoInterno;
      Http := TIdHTTP.Create(nil);
      try
        Http.ReadTimeout := 1400;
        AplicarHeaderSegredoInterno(Http, Secret);
        try
          Body := Http.Get(Format('http://127.0.0.1:%d/api/diagnostics', [FPort]));
          if (not G_ApiMobileFinalized) and (FService <> nil) and (not FService.FShuttingDown) then
            FService.AplicarDiagnosticoJson(Body);
        except
          on E: Exception do
            if (not G_ApiMobileFinalized) and (FService <> nil) and (not FService.FShuttingDown) then
              FService.MarcarOfflineOuIniciando(E.Message);
        end;
      finally
        Http.Free;
      end;
    end;
  finally
    if (not G_ApiMobileFinalized) and (FService <> nil) then
    begin
      if (not FService.FShuttingDown) and (FService.FLock <> nil) then
      begin
        FService.FLock.Enter;
        try
          FService.FSnapshot.Estado := FService.FSnapshot.Estado;
          FService.FSondando := False;
        finally
          FService.FLock.Leave;
        end;
        if not EmModoDebug then
        begin
          if (FHwnd1 <> 0) and IsWindow(FHwnd1) then
            PostMessage(FHwnd1, WM_API_MOBILE_STATUS, 0, 0);
          if (FHwnd2 <> 0) and IsWindow(FHwnd2) then
            PostMessage(FHwnd2, WM_API_MOBILE_STATUS, 0, 0);
        end;
      end;
      InterlockedDecrement(FService.FActiveProbes);
    end;
  end;
end;

{ TApiMobileService }

constructor TApiMobileService.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FProcHandle := 0;
  FProcId := 0;
  FPort := 3001;
  FWebPort := 3002;
  FIniciadoTick := 0;
  FSondando := False;
  FActiveProbes := 0;
  FShuttingDown := False;
  FillChar(FSnapshot, SizeOf(FSnapshot), 0);
  FSnapshot.Estado := amsOffline;
  FSnapshot.ServerPort := FPort;
  FSnapshot.WebPort := FWebPort;
  FLogFilePath := IncludeTrailingPathDelimiter(LocalizarServerDir) + 'api_mobile.log';
  FInternalSecret := '';
end;

destructor TApiMobileService.Destroy;
var
  WaitStart: Cardinal;
begin
  FShuttingDown := True;
  FinalizarAoEncerrar;
  WaitStart := GetTickCount;
  while (FActiveProbes > 0) and (DWORD(GetTickCount - WaitStart) < 2500) do
    Sleep(10);
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TApiMobileService.ObterSegredoInterno: string;
var
  SecretPath, Val: string;
  SL: TStringList;
begin
  Result := '';
  if FShuttingDown or (FLock = nil) then Exit;

  SecretPath := IncludeTrailingPathDelimiter(LocalizarServerDir) + '.internal_secret';
  FLock.Enter;
  try
    if FileExists(SecretPath) then
    begin
      SL := TStringList.Create;
      try
        try
          SL.LoadFromFile(SecretPath);
          Val := Trim(SL.Text);
          if Length(Val) >= 16 then
          begin
            FInternalSecret := Val;
            Result := FInternalSecret;
            Exit;
          end;
        except
        end;
      finally
        SL.Free;
      end;
    end;

    if Trim(FInternalSecret) = '' then
      FInternalSecret := GerarSalt(32);

    if DirectoryExists(ExtractFilePath(SecretPath)) then
    begin
      SL := TStringList.Create;
      try
        try
          SL.Text := FInternalSecret;
          SL.SaveToFile(SecretPath);
        except
        end;
      finally
        SL.Free;
      end;
    end;
    Result := FInternalSecret;
  finally
    FLock.Leave;
  end;
end;

function TApiMobileService.LocalizarNodeExe: string;
var
  Buf: array[0..MAX_PATH] of Char;
  FilePart: PChar;
begin
  Result := '';
  if SearchPath(nil, 'node.exe', nil, MAX_PATH, Buf, FilePart) > 0 then
  begin
    Result := StrPas(Buf);
    Exit;
  end;
  if FileExists('C:\Program Files\nodejs\node.exe') then
    Result := 'C:\Program Files\nodejs\node.exe'
  else if FileExists('C:\Program Files (x86)\nodejs\node.exe') then
    Result := 'C:\Program Files (x86)\nodejs\node.exe';
end;

function TApiMobileService.LocalizarServerDir: string;
var
  BaseDir, AltDir: string;
begin
  BaseDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  Result := BaseDir + 'mobile\server';
  if not DirectoryExists(Result) then
  begin
    AltDir := ExpandFileName(BaseDir + '..\Letras Utility Mobile\server');
    if DirectoryExists(AltDir) then
      Result := AltDir
    else
    begin
      AltDir := ExpandFileName(BaseDir + '..\mobile\server');
      if DirectoryExists(AltDir) then
        Result := AltDir;
    end;
  end;
end;

function TApiMobileService.LocalizarWebDistIndex: string;
var
  SrvDir, WebDir1, WebDir2: string;
begin
  SrvDir := IncludeTrailingPathDelimiter(LocalizarServerDir);
  WebDir1 := ExpandFileName(SrvDir + '..\app\dist\letras-mobile\browser\index.html');
  if FileExists(WebDir1) then
  begin
    Result := WebDir1;
    Exit;
  end;
  WebDir2 := ExpandFileName(SrvDir + '..\web\index.html');
  if FileExists(WebDir2) then
  begin
    Result := WebDir2;
    Exit;
  end;
  Result := WebDir1;
end;

function TApiMobileService.WebProntoParaIniciar(out ADetalhe: string): Boolean;
var
  IdxPath: string;
begin
  IdxPath := LocalizarWebDistIndex;
  Result := FileExists(IdxPath);
  if Result then
    ADetalhe := IdxPath
  else
    ADetalhe := 'Build Web nao encontrado em: ' + IdxPath + ' (execute npm run build em "Letras Utility Mobile\app").';
end;

function TApiMobileService.ApiProntaParaIniciar(out ADetalhe: string): Boolean;
var
  NodeExe, SrvDir, EntryJs: string;
begin
  Result := False;
  NodeExe := LocalizarNodeExe;
  if NodeExe = '' then
  begin
    ADetalhe := 'Node.js (node.exe) nao encontrado no computador.';
    Exit;
  end;
  SrvDir := LocalizarServerDir;
  EntryJs := IncludeTrailingPathDelimiter(SrvDir) + 'dist\index.js';
  if not FileExists(EntryJs) then
  begin
    ADetalhe := 'Build do servidor nao encontrado em: ' + EntryJs;
    Exit;
  end;
  ADetalhe := EntryJs;
  Result := True;
end;

function TApiMobileService.ProcessoFilhoVivo: Boolean;
var
  ExitCode: DWORD;
begin
  Result := False;
  if FProcHandle = 0 then Exit;
  if GetExitCodeProcess(FProcHandle, ExitCode) then
    Result := (ExitCode = STILL_ACTIVE);
end;

procedure TApiMobileService.FecharHandleProcesso;
begin
  if FProcHandle <> 0 then
  begin
    CloseHandle(FProcHandle);
    FProcHandle := 0;
  end;
  FProcId := 0;
end;

function TApiMobileService.VerificarOnlineRapido(ATimeoutMs: Integer): Boolean;
var
  Http: TIdHTTP;
  Resp: string;
begin
  Result := False;
  Http := TIdHTTP.Create(nil);
  try
    Http.ReadTimeout := ATimeoutMs;
    try
      Resp := Http.Get(Format('http://127.0.0.1:%d/api/health', [FPort]));
      Result := Pos('"service":"letras-utility-lan-server"', Resp) > 0;
    except
      Result := False;
    end;
  finally
    Http.Free;
  end;
end;

function TApiMobileService.IniciarServidor(out AErro: string; AIniciarWeb: Boolean): Boolean;
var
  NodeExe, SrvDir, EntryJs, CmdLine: string;
  SA: TSecurityAttributes;
  LogHandle: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  Result := False;
  AErro := '';

  // Se ja esta respondendo na porta 3001, apenas marca como ativo sem duplicar processo
  if VerificarOnlineRapido(600) then
  begin
    FLock.Enter;
    try
      FSnapshot.Estado := amsOnline;
      FSnapshot.UltimoErro := '';
    finally
      FLock.Leave;
    end;
    if AIniciarWeb then
      Result := IniciarServidorWeb(AErro)
    else
      Result := True;
    Exit;
  end;

  NodeExe := LocalizarNodeExe;
  if NodeExe = '' then
  begin
    AErro := 'Node.js (node.exe) nao encontrado no PATH nem em C:\Program Files\nodejs.';
    Exit;
  end;

  SrvDir := LocalizarServerDir;
  EntryJs := IncludeTrailingPathDelimiter(SrvDir) + 'dist\index.js';
  if not FileExists(EntryJs) then
  begin
    AErro := 'Servidor nao compilado: ' + EntryJs + ' (execute npm run build em mobile\server).';
    Exit;
  end;

  FecharHandleProcesso;
  ObterSegredoInterno;
  FLogFilePath := IncludeTrailingPathDelimiter(SrvDir) + 'api_mobile.log';

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;

  LogHandle := CreateFile(
    PChar(FLogFilePath),
    GENERIC_WRITE,
    FILE_SHARE_READ or FILE_SHARE_WRITE,
    @SA,
    OPEN_ALWAYS,
    FILE_ATTRIBUTE_NORMAL,
    0);
  if LogHandle <> INVALID_HANDLE_VALUE then
  begin
    if GetFileSize(LogHandle, nil) > 5 * 1024 * 1024 then
    begin
      CloseHandle(LogHandle);
      SysUtils.DeleteFile(FLogFilePath + '.old');
      RenameFile(FLogFilePath, FLogFilePath + '.old');
      LogHandle := CreateFile(
        PChar(FLogFilePath),
        GENERIC_WRITE,
        FILE_SHARE_READ or FILE_SHARE_WRITE,
        @SA,
        CREATE_ALWAYS,
        FILE_ATTRIBUTE_NORMAL,
        0);
    end;
    if LogHandle <> INVALID_HANDLE_VALUE then
      SetFilePointer(LogHandle, 0, nil, FILE_END);
  end;

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;
  if LogHandle <> INVALID_HANDLE_VALUE then
  begin
    SI.dwFlags := SI.dwFlags or STARTF_USESTDHANDLES;
    SI.hStdOutput := LogHandle;
    SI.hStdError := LogHandle;
    SI.hStdInput := GetStdHandle(STD_INPUT_HANDLE);
  end;

  FillChar(PI, SizeOf(PI), 0);
  if AIniciarWeb then
    CmdLine := Format('"%s" "%s" --web', [NodeExe, EntryJs])
  else
    CmdLine := Format('"%s" "%s"', [NodeExe, EntryJs]);
  UniqueString(CmdLine);

  if CreateProcess(
    nil,
    PChar(CmdLine),
    nil,
    nil,
    (LogHandle <> INVALID_HANDLE_VALUE),
    CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS,
    nil,
    PChar(SrvDir),
    SI,
    PI) then
  begin
    CloseHandle(PI.hThread);
    FProcHandle := PI.hProcess;
    FProcId := PI.dwProcessId;
    FIniciadoTick := GetTickCount;

    FLock.Enter;
    try
      FSnapshot.Estado := amsIniciando;
      FSnapshot.IniciadoPeloDesktop := True;
      FSnapshot.Pid := Integer(FProcId);
      FSnapshot.UltimoErro := '';
    finally
      FLock.Leave;
    end;
    Result := True;
  end
  else
  begin
    AErro := Format('Falha no CreateProcess (erro Win32 #%d).', [GetLastError]);
    FLock.Enter;
    try
      FSnapshot.Estado := amsErro;
      FSnapshot.UltimoErro := AErro;
    finally
      FLock.Leave;
    end;
  end;

  if LogHandle <> INVALID_HANDLE_VALUE then
    CloseHandle(LogHandle);
end;

function TApiMobileService.IniciarServidorWeb(out AErro: string): Boolean;
var
  Http: TIdHTTP;
  ReqStream: TStringStream;
  Resp: string;
begin
  Result := False;
  AErro := '';

  if not VerificarOnlineRapido(600) then
  begin
    Result := IniciarServidor(AErro, True);
    Exit;
  end;

  Http := TIdHTTP.Create(nil);
  ReqStream := TStringStream.Create('{}');
  try
    Http.ReadTimeout := 2500;
    Http.Request.ContentType := 'application/json';
    AplicarHeaderSegredoInterno(Http, ObterSegredoInterno);
    try
      Resp := Http.Post(Format('http://127.0.0.1:%d/api/internal/web/start', [FPort]), ReqStream);
      Result := JsonGetBool(Resp, 'ok', False);
      if Result then
      begin
        FLock.Enter;
        try
          FSnapshot.WebRunning := True;
          FSnapshot.WebLastError := '';
          FSnapshot.AtualizadoEm := Now;
        finally
          FLock.Leave;
        end;
      end
      else
      begin
        AErro := JsonGetStr(Resp, 'error', 'Falha ao iniciar servidor Web.');
        FLock.Enter;
        try
          FSnapshot.WebRunning := False;
          FSnapshot.WebLastError := AErro;
        finally
          FLock.Leave;
        end;
      end;
    except
      on E: Exception do
        AErro := 'Erro ao iniciar API Web: ' + E.Message;
    end;
  finally
    ReqStream.Free;
    Http.Free;
  end;
end;

function TApiMobileService.PararServidorWeb(out AErro: string): Boolean;
var
  Http: TIdHTTP;
  ReqStream: TStringStream;
  Resp: string;
begin
  Result := False;
  AErro := '';

  if not VerificarOnlineRapido(500) then
  begin
    FLock.Enter;
    try
      FSnapshot.WebRunning := False;
      FSnapshot.WsWebClients := 0;
    finally
      FLock.Leave;
    end;
    Result := True;
    Exit;
  end;

  Http := TIdHTTP.Create(nil);
  ReqStream := TStringStream.Create('{}');
  try
    Http.ReadTimeout := 2000;
    Http.Request.ContentType := 'application/json';
    AplicarHeaderSegredoInterno(Http, ObterSegredoInterno);
    try
      Resp := Http.Post(Format('http://127.0.0.1:%d/api/internal/web/stop', [FPort]), ReqStream);
      Result := JsonGetBool(Resp, 'ok', True);
      if Result then
      begin
        FLock.Enter;
        try
          FSnapshot.WebRunning := False;
          FSnapshot.WsWebClients := 0;
          FSnapshot.AtualizadoEm := Now;
        finally
          FLock.Leave;
        end;
      end;
    except
      on E: Exception do
        AErro := 'Erro ao parar API Web: ' + E.Message;
    end;
  finally
    ReqStream.Free;
    Http.Free;
  end;
end;

procedure TApiMobileService.TentarShutdownHttpLocal;
var
  Http: TIdHTTP;
  ReqStream: TStringStream;
begin
  Http := TIdHTTP.Create(nil);
  ReqStream := TStringStream.Create('{}');
  try
    Http.ReadTimeout := 700;
    Http.Request.ContentType := 'application/json';
    AplicarHeaderSegredoInterno(Http, ObterSegredoInterno);
    try
      Http.Post(Format('http://127.0.0.1:%d/api/internal/shutdown', [FPort]), ReqStream);
    except
    end;
  finally
    ReqStream.Free;
    Http.Free;
  end;
end;

procedure TApiMobileService.PararServidor;
var
  PidExt: Integer;
  Cmd: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  if FProcHandle <> 0 then
  begin
    if ProcessoFilhoVivo then
    begin
      TentarShutdownHttpLocal;
      if WaitForSingleObject(FProcHandle, 1200) <> WAIT_OBJECT_0 then
      begin
        TerminateProcess(FProcHandle, 0);
        WaitForSingleObject(FProcHandle, 800);
      end;
    end;
    FecharHandleProcesso;
  end
  else
  begin
    TentarShutdownHttpLocal;
    Sleep(200);
    FLock.Enter;
    try
      PidExt := FSnapshot.Pid;
    finally
      FLock.Leave;
    end;
    if (PidExt > 0) and VerificarOnlineRapido(350) then
    begin
      FillChar(SI, SizeOf(SI), 0);
      SI.cb := SizeOf(SI);
      SI.dwFlags := STARTF_USESHOWWINDOW;
      SI.wShowWindow := SW_HIDE;
      FillChar(PI, SizeOf(PI), 0);
      Cmd := Format('taskkill /PID %d /F', [PidExt]);
      UniqueString(Cmd);
      if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
      begin
        WaitForSingleObject(PI.hProcess, 1500);
        CloseHandle(PI.hThread);
        CloseHandle(PI.hProcess);
      end;
    end;
  end;

  FLock.Enter;
  try
    FSnapshot.Estado := amsOffline;
    FSnapshot.IniciadoPeloDesktop := False;
    FSnapshot.Pid := 0;
    FSnapshot.UptimeSec := 0;
    FSnapshot.WsClients := 0;
    FSnapshot.WsMobileClients := 0;
    FSnapshot.WsWebClients := 0;
    FSnapshot.WebRunning := False;
    FSnapshot.UltimoErro := '';
    FSnapshot.AtualizadoEm := Now;
  finally
    FLock.Leave;
  end;
end;

function TApiMobileService.ReiniciarServidor(out AErro: string): Boolean;
var
  EstavaWeb: Boolean;
begin
  FLock.Enter;
  try
    EstavaWeb := FSnapshot.WebRunning;
  finally
    FLock.Leave;
  end;
  PararServidor;
  Sleep(250);
  Result := IniciarServidor(AErro, EstavaWeb);
end;

procedure TApiMobileService.AplicarDiagnosticoJson(const AJson: string);
var
  SecProc, SecNet, SecWeb, SecFb, SecBridge, ArrIps, ArrLogs: string;
  SL: TStringList;
  I: Integer;
begin
  SecProc   := JsonExtrairSecao(AJson, 'process');
  SecNet    := JsonExtrairSecao(AJson, 'network');
  SecWeb    := JsonExtrairSecao(AJson, 'web');
  SecFb     := JsonExtrairSecao(AJson, 'firebird');
  SecBridge := JsonExtrairSecao(AJson, 'desktopBridge');
  ArrIps    := JsonExtrairSecao(SecNet, 'lanIps');
  ArrLogs   := JsonExtrairSecao(SecBridge, 'recentLogs');

  SL := TStringList.Create;
  FLock.Enter;
  try
    FSnapshot.Estado := amsOnline;
    FSnapshot.IniciadoPeloDesktop := (FProcHandle <> 0) and ProcessoFilhoVivo;
    FSnapshot.Pid := JsonGetInt(SecProc, 'pid', Integer(FProcId));
    FSnapshot.NodeVersion := JsonGetStr(SecProc, 'nodeVersion', '');
    FSnapshot.UptimeSec := JsonGetInt(SecProc, 'uptimeSec', 0);
    FSnapshot.RssMB := JsonGetRawToken(SecProc, 'rssMB');
    FSnapshot.HeapUsedMB := JsonGetRawToken(SecProc, 'heapUsedMB');

    FSnapshot.ServerPort := JsonGetInt(SecNet, 'port', FPort);
    FSnapshot.WsClients := JsonGetInt(SecNet, 'wsClients', 0);
    FSnapshot.WsMobileClients := JsonGetInt(SecNet, 'wsMobileClients', 0);
    FSnapshot.WsWebClients := JsonGetInt(SecNet, 'wsWebClients', 0);

    FSnapshot.WebRunning := JsonGetBool(SecWeb, 'running', False);
    FSnapshot.WebPort := JsonGetInt(SecWeb, 'port', FWebPort);
    if FSnapshot.WebPort > 0 then
      FWebPort := FSnapshot.WebPort;
    FSnapshot.WebDistReady := JsonGetBool(SecWeb, 'distReady', False);
    FSnapshot.WebRequestsServed := JsonGetInt(SecWeb, 'requestsServed', 0);
    FSnapshot.WebLastError := JsonGetStr(SecWeb, 'lastError', '');

    JsonSplitArrayObjects(ArrIps, SL);
    SetLength(FSnapshot.LanIps, SL.Count);
    FSnapshot.PrimaryLanIp := '';
    for I := 0 to SL.Count - 1 do
    begin
      FSnapshot.LanIps[I].Iface := JsonGetStr(SL[I], 'iface', 'LAN');
      FSnapshot.LanIps[I].Ip := JsonGetStr(SL[I], 'ip', '');
      if (FSnapshot.PrimaryLanIp = '') and (FSnapshot.LanIps[I].Ip <> '') then
        FSnapshot.PrimaryLanIp := FSnapshot.LanIps[I].Ip;
    end;

    FSnapshot.FirebirdOnline := JsonGetBool(SecFb, 'online', False);
    FSnapshot.FirebirdLatencyMs := JsonGetInt(SecFb, 'latencyMs', 0);
    FSnapshot.FirebirdTarget := JsonGetStr(SecFb, 'target', '127.0.0.1:3050');
    FSnapshot.FirebirdError := JsonGetStr(SecFb, 'error', '');

    FSnapshot.DesktopBridgeOnline := JsonGetBool(SecBridge, 'online', False);
    FSnapshot.TelaoVisivel := JsonGetBool(SecBridge, 'telaoVisivel', False);
    FSnapshot.ProgramOwner := JsonGetStr(SecBridge, 'programOwner', 'none');
    FSnapshot.ProgramTitle := JsonGetStr(SecBridge, 'programTitle', '');
    FSnapshot.PreviewTitle := JsonGetStr(SecBridge, 'previewTitle', '');
    FSnapshot.HinoAtivo := JsonGetBool(SecBridge, 'hinoAtivo', False);
    FSnapshot.HinoTitulo := JsonGetStr(SecBridge, 'hinoTitulo', '');
    FSnapshot.TotalDispatched := JsonGetInt(SecBridge, 'totalDispatched', 0);
    FSnapshot.TotalFailed := JsonGetInt(SecBridge, 'totalFailed', 0);

    JsonSplitArrayObjects(ArrLogs, SL);
    SetLength(FSnapshot.RecentLogs, SL.Count);
    for I := 0 to SL.Count - 1 do
    begin
      FSnapshot.RecentLogs[I].Timestamp := FormatarHoraIsoCurta(JsonGetStr(SL[I], 'timestamp', ''));
      FSnapshot.RecentLogs[I].Act := UpperCase(JsonGetStr(SL[I], 'act', ''));
      FSnapshot.RecentLogs[I].Param := JsonGetStr(SL[I], 'param', '');
      FSnapshot.RecentLogs[I].Ok := JsonGetBool(SL[I], 'ok', True);
      FSnapshot.RecentLogs[I].LatencyMs := JsonGetInt(SL[I], 'latencyMs', 0);
      FSnapshot.RecentLogs[I].ErrorMsg := JsonGetStr(SL[I], 'error', '');
    end;

    FSnapshot.UltimoErro := '';
    FSnapshot.AtualizadoEm := Now;
  finally
    FLock.Leave;
    SL.Free;
  end;
end;

procedure TApiMobileService.MarcarOfflineOuIniciando(const AErro: string);
var
  Vivo: Boolean;
begin
  Vivo := ProcessoFilhoVivo;
  FLock.Enter;
  try
    if Vivo and ((GetTickCount - FIniciadoTick) < 12000) then
    begin
      FSnapshot.Estado := amsIniciando;
      FSnapshot.UltimoErro := '';
    end
    else
    begin
      if (FProcHandle <> 0) and (not Vivo) then
      begin
        FSnapshot.Estado := amsErro;
        FSnapshot.UltimoErro := 'Processo Node encerrou inesperadamente. Veja api_mobile.log.';
      end
      else
      begin
        FSnapshot.Estado := amsOffline;
        FSnapshot.UltimoErro := AErro;
      end;
      FSnapshot.WsClients := 0;
      FSnapshot.WsMobileClients := 0;
      FSnapshot.WsWebClients := 0;
      FSnapshot.WebRunning := False;
      FSnapshot.Pid := 0;
      FSnapshot.UptimeSec := 0;
    end;
    FSnapshot.AtualizadoEm := Now;
  finally
    FLock.Leave;
  end;
end;

procedure TApiMobileService.SolicitarSondagemAsync(ANotifyHwnd1, ANotifyHwnd2: HWND);
begin
  if EmModoDebug or FShuttingDown or (FLock = nil) then Exit;
  FLock.Enter;
  try
    if FShuttingDown or FSondando or (FActiveProbes > 0) then Exit;
    FSondando := True;
    InterlockedIncrement(FActiveProbes);
  finally
    FLock.Leave;
  end;
  TApiMobileProbeThread.Create(Self, FPort, ANotifyHwnd1, ANotifyHwnd2);
end;

procedure TApiMobileService.ObterSnapshot(out ASnap: TApiMobileDiagSnapshot);
var
  I: Integer;
begin
  FLock.Enter;
  try
    ASnap := FSnapshot;
    SetLength(ASnap.LanIps, Length(FSnapshot.LanIps));
    for I := 0 to High(FSnapshot.LanIps) do
      ASnap.LanIps[I] := FSnapshot.LanIps[I];
    SetLength(ASnap.RecentLogs, Length(FSnapshot.RecentLogs));
    for I := 0 to High(FSnapshot.RecentLogs) do
      ASnap.RecentLogs[I] := FSnapshot.RecentLogs[I];
  finally
    FLock.Leave;
  end;
end;

procedure TApiMobileService.LiberarFirewallPortas;
var
  Params: string;
  PortaApi, PortaWeb: Integer;
begin
  PortaApi := FPort;
  if PortaApi <= 0 then PortaApi := 3001;
  PortaWeb := FWebPort;
  if PortaWeb <= 0 then PortaWeb := 3002;
  Params := Format(
    '-NoProfile -ExecutionPolicy Bypass -Command ' +
    '"if (-not (Get-NetFirewallRule -DisplayName ''Letras Utility Mobile LAN (%d)'' -ErrorAction SilentlyContinue)) { ' +
    'New-NetFirewallRule -DisplayName ''Letras Utility Mobile LAN (%d)'' -Direction Inbound -Protocol TCP -LocalPort %d -Profile Private -Action Allow ' +
    '}; if (-not (Get-NetFirewallRule -DisplayName ''Letras Utility Web LAN (%d)'' -ErrorAction SilentlyContinue)) { ' +
    'New-NetFirewallRule -DisplayName ''Letras Utility Web LAN (%d)'' -Direction Inbound -Protocol TCP -LocalPort %d -Profile Private -Action Allow ' +
    '}; Write-Host ''Regras Firewall portas %d e %d verificadas com sucesso!'' -ForegroundColor Green; Start-Sleep -Seconds 2"',
    [PortaApi, PortaApi, PortaApi, PortaWeb, PortaWeb, PortaWeb, PortaApi, PortaWeb]);
  ShellExecute(0, 'runas', 'powershell.exe', PChar(Params), nil, SW_SHOWNORMAL);
end;

procedure TApiMobileService.LiberarFirewallPorta3001;
begin
  LiberarFirewallPortas;
end;

function TApiMobileService.LerUltimasLinhasLogNode(AMaxLinhas: Integer): string;
var
  FS: TFileStream;
  SL: TStringList;
  I, StartIdx: Integer;
begin
  Result := '';
  if not FileExists(FLogFilePath) then
  begin
    Result := '(Nenhum arquivo de log gerado ainda em ' + FLogFilePath + ')';
    Exit;
  end;
  SL := TStringList.Create;
  try
    try
      FS := TFileStream.Create(FLogFilePath, fmOpenRead or fmShareDenyNone);
      try
        SL.LoadFromStream(FS);
      finally
        FS.Free;
      end;
      StartIdx := SL.Count - AMaxLinhas;
      if StartIdx < 0 then StartIdx := 0;
      for I := StartIdx to SL.Count - 1 do
        Result := Result + SL[I] + #13#10;
    except
      on E: Exception do
        Result := 'Erro ao ler log: ' + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

procedure TApiMobileService.FinalizarAoEncerrar;
begin
  if FProcHandle <> 0 then
  begin
    if ProcessoFilhoVivo then
    begin
      TentarShutdownHttpLocal;
      if WaitForSingleObject(FProcHandle, 1000) <> WAIT_OBJECT_0 then
      begin
        TerminateProcess(FProcHandle, 0);
        WaitForSingleObject(FProcHandle, 800);
      end;
    end;
    FecharHandleProcesso;
  end;
end;

initialization

finalization
  G_ApiMobileFinalized := True;
  FreeAndNil(G_ApiMobileService);

end.
