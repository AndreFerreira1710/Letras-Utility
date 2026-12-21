unit uWmbPesquisaCliente;

{ Cliente do motor de pesquisa com IA das Mensagens (gemini_wmb_search.py).
  Movido de uFormBibliaMens sem mudanca de comportamento: worker Python
  persistente (daemon JSONL), fallback por linha de comando e a thread que
  devolve o JSON ao form por WM_WMB_IA_DONE. }

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs;

const
  WM_WMB_IA_DONE = WM_APP + 240;

type
  TWmbIAResultPayload = class
  public
    JsonStr: string;
    ErroMsg: string;
  end;

  { Worker Python Persistente (P-02): elimina cold-start do interpretador/SQLite e arquivo .key em disco }
  TWmbDaemonClient = class
  private
    FLock: TCriticalSection;
    FProcHandle: THandle;
    FStdinWrite: THandle;
    FStdoutRead: THandle;
    FScriptPath: string;
    function ProcessoVivo: Boolean;
    procedure EncerrarInterno;
    function GarantirIniciado(const APyScript: string): Boolean;
    function JsonEscapeUtf8(const SAnsi: string): string;
    function LerLinhaStdout(ATimeoutMs: DWORD; out ALine: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Consultar(const APyScript, ATermo, AApiKey, AOutJsonPath: string;
      ATimeoutMs: DWORD): Boolean;
    procedure Finalizar;
  end;

  TBuscaWmbIAThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FPyScript: string;
    FTermo: string;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer;
      const APyScript, ATermo: string);
  end;

function ObterWmbDaemon: TWmbDaemonClient;

implementation

uses
  udmDados, uZipWriterNativo;

var
  G_WmbDaemon: TWmbDaemonClient = nil;

function ObterWmbDaemon: TWmbDaemonClient;
begin
  if G_WmbDaemon = nil then
    G_WmbDaemon := TWmbDaemonClient.Create;
  Result := G_WmbDaemon;
end;

constructor TWmbDaemonClient.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FProcHandle := 0;
  FStdinWrite := 0;
  FStdoutRead := 0;
  FScriptPath := '';
end;

destructor TWmbDaemonClient.Destroy;
begin
  Finalizar;
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TWmbDaemonClient.ProcessoVivo: Boolean;
var
  ExitCode: DWORD;
begin
  Result := (FProcHandle <> 0) and GetExitCodeProcess(FProcHandle, ExitCode) and
            (ExitCode = STILL_ACTIVE);
end;

procedure TWmbDaemonClient.EncerrarInterno;
var
  QuitMsg: string;
  Written: DWORD;
begin
  if FStdinWrite <> 0 then
  begin
    QuitMsg := '{"cmd":"quit"}' + #10;
    WriteFile(FStdinWrite, QuitMsg[1], Length(QuitMsg), Written, nil);
    CloseHandle(FStdinWrite);
    FStdinWrite := 0;
  end;
  if FStdoutRead <> 0 then
  begin
    CloseHandle(FStdoutRead);
    FStdoutRead := 0;
  end;
  if FProcHandle <> 0 then
  begin
    if WaitForSingleObject(FProcHandle, 300) = WAIT_TIMEOUT then
      TerminateProcess(FProcHandle, 0);
    CloseHandle(FProcHandle);
    FProcHandle := 0;
  end;
end;

procedure TWmbDaemonClient.Finalizar;
begin
  if FLock = nil then Exit;
  FLock.Enter;
  try
    EncerrarInterno;
  finally
    FLock.Leave;
  end;
end;

function TWmbDaemonClient.JsonEscapeUtf8(const SAnsi: string): string;
var
  U: string;
  I: Integer;
  Ch: Char;
begin
  U := AnsiParaUTF8Puro(SAnsi);
  Result := '';
  for I := 1 to Length(U) do
  begin
    Ch := U[I];
    case Ch of
      '\': Result := Result + '\\';
      '"': Result := Result + '\"';
      #10: Result := Result + '\n';
      #13: Result := Result + '\r';
      #9:  Result := Result + '\t';
    else
      if Ord(Ch) >= 32 then
        Result := Result + Ch;
    end;
  end;
end;

function TWmbDaemonClient.GarantirIniciado(const APyScript: string): Boolean;
var
  SA: TSecurityAttributes;
  hInR, hInW, hOutR, hOutW, hNullErr: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Cmd: string;
begin
  if ProcessoVivo and SameText(FScriptPath, APyScript) then
  begin
    Result := True;
    Exit;
  end;

  EncerrarInterno;
  Result := False;
  if not FileExists(APyScript) then Exit;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;

  hInR := 0; hInW := 0; hOutR := 0; hOutW := 0;
  if not CreatePipe(hInR, hInW, @SA, 0) then Exit;
  if not CreatePipe(hOutR, hOutW, @SA, 0) then
  begin
    CloseHandle(hInR); CloseHandle(hInW);
    Exit;
  end;

  SetHandleInformation(hInW, HANDLE_FLAG_INHERIT, 0);
  SetHandleInformation(hOutR, HANDLE_FLAG_INHERIT, 0);
  hNullErr := CreateFile('NUL', GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_WRITE,
    @SA, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
  SI.wShowWindow := SW_HIDE;
  SI.hStdInput := hInR;
  SI.hStdOutput := hOutW;
  if hNullErr <> INVALID_HANDLE_VALUE then
    SI.hStdError := hNullErr
  else
    SI.hStdError := hOutW;

  Cmd := Format('python.exe -u "%s" --daemon', [APyScript]);
  FillChar(PI, SizeOf(PI), 0);
  if CreateProcess(nil, PChar(Cmd), nil, nil, True,
       CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil,
       PChar(ExtractFileDir(APyScript)), SI, PI) then
  begin
    CloseHandle(hInR);
    CloseHandle(hOutW);
    if hNullErr <> INVALID_HANDLE_VALUE then CloseHandle(hNullErr);
    CloseHandle(PI.hThread);
    FProcHandle := PI.hProcess;
    FStdinWrite := hInW;
    FStdoutRead := hOutR;
    FScriptPath := APyScript;
    Result := True;
  end
  else
  begin
    CloseHandle(hInR); CloseHandle(hInW);
    CloseHandle(hOutR); CloseHandle(hOutW);
    if hNullErr <> INVALID_HANDLE_VALUE then CloseHandle(hNullErr);
  end;
end;

function TWmbDaemonClient.LerLinhaStdout(ATimeoutMs: DWORD; out ALine: string): Boolean;
var
  StartTick: DWORD;
  Avail, BytesRead: DWORD;
  Ch: Char;
begin
  Result := False;
  ALine := '';
  StartTick := GetTickCount;
  while (GetTickCount - StartTick) < ATimeoutMs do
  begin
    if not ProcessoVivo then Exit;
    Avail := 0;
    if PeekNamedPipe(FStdoutRead, nil, 0, nil, @Avail, nil) and (Avail > 0) then
    begin
      while Avail > 0 do
      begin
        BytesRead := 0;
        if not ReadFile(FStdoutRead, Ch, 1, BytesRead, nil) or (BytesRead = 0) then
          Exit;
        if Ch = #10 then
        begin
          Result := True;
          Exit;
        end
        else if Ch <> #13 then
          ALine := ALine + Ch;
        if not PeekNamedPipe(FStdoutRead, nil, 0, nil, @Avail, nil) then
          Break;
      end;
    end
    else
      Sleep(12);
  end;
end;

function TWmbDaemonClient.Consultar(const APyScript, ATermo, AApiKey,
  AOutJsonPath: string; ATimeoutMs: DWORD): Boolean;
var
  ReqLine, RespLine: string;
  Written: DWORD;
begin
  Result := False;
  FLock.Enter;
  try
    if not GarantirIniciado(APyScript) then Exit;
    ReqLine := '{"q":"' + JsonEscapeUtf8(ATermo) +
               '","api_key":"' + JsonEscapeUtf8(AApiKey) +
               '","out":"' + JsonEscapeUtf8(AOutJsonPath) + '"}' + #10;
    Written := 0;
    if (not WriteFile(FStdinWrite, ReqLine[1], Length(ReqLine), Written, nil)) or
       (Written = 0) then
    begin
      EncerrarInterno;
      Exit;
    end;
    FlushFileBuffers(FStdinWrite);

    if LerLinhaStdout(ATimeoutMs, RespLine) and
       (Pos('"ok": true', LowerCase(RespLine)) > 0) and
       FileExists(AOutJsonPath) then
      Result := True
    else
      EncerrarInterno;
  finally
    FLock.Leave;
  end;
end;

constructor TBuscaWmbIAThread.Create(AOwnerWnd: HWND; AGeneration: Integer;
  const APyScript, ATermo: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGeneration := AGeneration;
  FPyScript := APyScript;
  FTermo := ATermo;
  Resume;
end;

procedure TBuscaWmbIAThread.Execute;
var
  TmpDir, QueryFile, OutJson, CmdLine, ApiKeyMem: string;
  SLQuery, SLOut: TStringList;
  SI: TStartupInfo;
  PI: TProcessInformation;
  WaitRes, ElapsedMs: DWORD;
  Payload: TWmbIAResultPayload;
  ProcAlive, UsouDaemon: Boolean;
begin
  Payload := TWmbIAResultPayload.Create;
  SetLength(TmpDir, MAX_PATH + 1);
  SetLength(TmpDir, GetTempPath(MAX_PATH, PChar(TmpDir)));
  TmpDir := IncludeTrailingPathDelimiter(TmpDir);
  QueryFile := TmpDir + Format('ia_wmb_q_%d_%d.txt', [GetCurrentProcessId, GetTickCount]);
  OutJson := TmpDir + Format('ia_wmb_r_%d_%d.json', [GetCurrentProcessId, GetTickCount]);
  ApiKeyMem := Trim(udmDados.G_GeminiApiKey);

  try
    try
      { 1. Caminho rapido (P-02): Worker Python persistente sem cold-start e sem gravar .key em disco }
      UsouDaemon := (not Terminated) and IsWindow(FOwnerWnd) and
        ObterWmbDaemon.Consultar(FPyScript, FTermo, ApiKeyMem, OutJson, 35000);

      if UsouDaemon and FileExists(OutJson) then
      begin
        SLOut := TStringList.Create;
        try
          SLOut.LoadFromFile(OutJson);
          Payload.JsonStr := SLOut.Text;
        finally
          SLOut.Free;
        end;
      end
      else
      begin
        { 2. Fallback resiliente CLI caso o pipe tenha sido interrompido }
        SLQuery := TStringList.Create;
        try
          SLQuery.Text := FTermo;
          SLQuery.SaveToFile(QueryFile);
        finally
          SLQuery.Free;
        end;

        { gemini_wmb_search.py descriptografa DPAPI diretamente de LetrasConfig.ini via CryptUnprotectData }
        CmdLine := Format('python.exe "%s" -q "%s" -o "%s"', [FPyScript, QueryFile, OutJson]);
        FillChar(SI, SizeOf(SI), 0);
        SI.cb := SizeOf(SI);
        SI.dwFlags := STARTF_USESHOWWINDOW;
        SI.wShowWindow := SW_HIDE;

        if not CreateProcess(nil, PChar(CmdLine), nil, nil, False,
             CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil,
             PChar(ExtractFileDir(FPyScript)), SI, PI) then
        begin
          Payload.ErroMsg := 'N'#227'o foi poss'#237'vel executar o motor Python de pesquisa com IA.';
        end
        else
        begin
          try
            ElapsedMs := 0;
            ProcAlive := True;
            while ProcAlive do
            begin
              if Terminated or (not IsWindow(FOwnerWnd)) then
              begin
                TerminateProcess(PI.hProcess, 1);
                Payload.ErroMsg := 'Pesquisa cancelada.';
                Break;
              end;
              WaitRes := WaitForSingleObject(PI.hProcess, 80);
              if WaitRes <> WAIT_TIMEOUT then
                ProcAlive := False
              else
              begin
                Inc(ElapsedMs, 80);
                if ElapsedMs >= 45000 then
                begin
                  TerminateProcess(PI.hProcess, 1);
                  Payload.ErroMsg := 'Tempo limite excedido na consulta IA.';
                  Break;
                end;
              end;
            end;
          finally
            CloseHandle(PI.hProcess);
            CloseHandle(PI.hThread);
          end;

          if Payload.ErroMsg = '' then
          begin
            if FileExists(OutJson) then
            begin
              SLOut := TStringList.Create;
              try
                SLOut.LoadFromFile(OutJson);
                Payload.JsonStr := SLOut.Text;
              finally
                SLOut.Free;
              end;
            end
            else
              Payload.ErroMsg := 'Nenhum resultado retornado pela consulta com IA.';
          end;
        end;
      end;
    except
      on E: Exception do
        Payload.ErroMsg := 'Erro na consulta IA: ' + E.Message;
    end;
  finally
    if FileExists(QueryFile) then
      SysUtils.DeleteFile(QueryFile);
    if FileExists(OutJson) then
      SysUtils.DeleteFile(OutJson);
  end;

  if IsWindow(FOwnerWnd) then
  begin
    if not PostMessage(FOwnerWnd, WM_WMB_IA_DONE, WPARAM(FGeneration), LPARAM(Payload)) then
      Payload.Free;
  end
  else
    Payload.Free;
end;

initialization

finalization
  if G_WmbDaemon <> nil then
  begin
    G_WmbDaemon.Finalizar;
    FreeAndNil(G_WmbDaemon);
  end;

end.
