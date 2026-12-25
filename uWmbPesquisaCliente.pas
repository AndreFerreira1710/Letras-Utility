unit uWmbPesquisaCliente;

{ Cliente do motor de pesquisa das Mensagens (gemini_wmb_search.py): worker Python
  persistente (daemon JSONL).
  - Busca por palavras: BuscarPalavras, direto no indice, em centesimos de segundo.
  - Pesquisa com IA: thread que devolve o JSON ao form em duas etapas, a busca local
    (WM_WMB_IA_PARCIAL) e a da IA (WM_WMB_IA_DONE), com fallback por linha de comando. }

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs;

const
  WM_WMB_IA_DONE = WM_APP + 240;
  WM_WMB_IA_PARCIAL = WM_APP + 241;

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
    FGeracao: Integer;
    FPedido: Integer;       { numero do ultimo pedido; a resposta volta com ele }
    FSemResposta: Integer;  { buscas por palavras seguidas sem resposta }
    FPausaAte: DWORD;       { ate la a busca por palavras nem tenta o worker (0 = sem pausa) }
    function ProcessoVivo: Boolean;
    procedure EncerrarInterno;
    function GarantirIniciado(const APyScript: string): Boolean;
    function JsonEscapeUtf8(const SAnsi: string): string;
    function LerLinhaStdout(ATimeoutMs: DWORD; AGeracao: Integer; out ALine: string): Boolean;
    function Pedir(const APyScript, ACampos, AOutPath: string; ATimeoutMs: DWORD;
      AGeracao: Integer): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Consultar(const APyScript, ATermo, AApiKey, AOutJsonPath: string;
      ASoLocal: Boolean; ATimeoutMs: DWORD; AGeracao: Integer): Boolean;
    { Busca por palavras. AModo: 0 = todas, 1 = frase exata, 2 = qualquer. ALinhas recebe
      "total, sermoes no indice, 1 se so achou pedacos de palavras, contagem de cada palavra"
      e depois um paragrafo por linha: "codigo do sermao, numero, texto" (campos separados
      por tabulacao).
      False = o indice nao respondeu; quem chama pesquisa no banco. }
    function BuscarPalavras(const APyScript: string; APalavras: TStrings; const AFrase: string;
      AModo, AAnoIni, AAnoFim, AOrdem, ALimite: Integer; ALinhas: TStrings): Boolean;
    { Abre o worker antes da primeira pesquisa }
    procedure Aquecer(const APyScript: string);
    procedure Finalizar;
    { Numero da pesquisa valida; ao mudar, a consulta anterior e abandonada na hora }
    property Geracao: Integer read FGeracao write FGeracao;
  end;

  TBuscaWmbIAThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FPyScript: string;
    FTermo: string;
    function Cancelada: Boolean;
    procedure Entregar(AMsg: UINT; APayload: TWmbIAResultPayload);
    procedure ConsultarPorLinhaDeComando(const AOutJson: string; APayload: TWmbIAResultPayload);
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer;
      const APyScript, ATermo: string);
  end;

function ObterWmbDaemon: TWmbDaemonClient;

implementation

uses
  udmDados, uZipWriterNativo, uEscriturasComum;

const
  { A primeira pesquisa depois de instalar pode montar o indice de citacoes }
  ESPERA_LOCAL_MS = 90000;
  { O script se limita a menos que isso e devolve a busca local se a IA falhar }
  ESPERA_IA_MS = 35000;
  { A busca por palavras prende a tela: sem resposta nesse prazo ela segue pelo banco, e
    as seguintes nem tentam o worker durante a pausa }
  ESPERA_PALAVRAS_MS = 4000;
  PAUSA_PALAVRAS_MS = 30000;

var
  G_WmbDaemon: TWmbDaemonClient = nil;

function ObterWmbDaemon: TWmbDaemonClient;
begin
  if G_WmbDaemon = nil then
    G_WmbDaemon := TWmbDaemonClient.Create;
  Result := G_WmbDaemon;
end;

function ArquivoTemporario(const ANome: string): string;
var
  Pasta: array[0..MAX_PATH] of Char;
begin
  GetTempPath(MAX_PATH, Pasta);
  Result := IncludeTrailingPathDelimiter(Pasta) + ANome;
end;

{ Um por programa aberto, reaproveitado a cada busca por palavras }
function ArquivoPalavras: string;
begin
  Result := ArquivoTemporario(Format('ia_wmb_p_%d.txt', [GetCurrentProcessId]));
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
  SysUtils.DeleteFile(ArquivoPalavras);
end;

procedure TWmbDaemonClient.Aquecer(const APyScript: string);
begin
  FLock.Enter;
  try
    GarantirIniciado(APyScript);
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

function TWmbDaemonClient.LerLinhaStdout(ATimeoutMs: DWORD; AGeracao: Integer;
  out ALine: string): Boolean;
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
    if (FGeracao <> AGeracao) or (not ProcessoVivo) then Exit;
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

{ Manda um pedido e espera a resposta com o mesmo numero; resposta atrasada de pedido
  anterior e descartada. Quem chama ja entrou em FLock. Sem FlushFileBuffers: num pipe ele
  so volta quando o worker le, o que prenderia a tela com o worker ainda abrindo. }
function TWmbDaemonClient.Pedir(const APyScript, ACampos, AOutPath: string;
  ATimeoutMs: DWORD; AGeracao: Integer): Boolean;
var
  Linha: string;
  Inicio, Decorrido, Gravados: DWORD;
begin
  Result := False;
  if not GarantirIniciado(APyScript) then Exit;
  Inc(FPedido);
  Linha := Format('{"id":%d,"out":"%s",%s}'#10, [FPedido, JsonEscapeUtf8(AOutPath), ACampos]);
  Gravados := 0;
  if (not WriteFile(FStdinWrite, Linha[1], Length(Linha), Gravados, nil)) or (Gravados = 0) then
    Exit;
  Inicio := GetTickCount;
  repeat
    Decorrido := GetTickCount - Inicio;
    if (Decorrido >= ATimeoutMs) or
       (not LerLinhaStdout(ATimeoutMs - Decorrido, AGeracao, Linha)) then Exit;
  until Pos(Format('"id": %d', [FPedido]), Linha) > 0;
  Result := (Pos('"ok": true', Linha) > 0) and FileExists(AOutPath);
end;

function TWmbDaemonClient.Consultar(const APyScript, ATermo, AApiKey,
  AOutJsonPath: string; ASoLocal: Boolean; ATimeoutMs: DWORD; AGeracao: Integer): Boolean;
const
  SO_LOCAL: array[Boolean] of string = ('false', 'true');
begin
  Result := False;
  FLock.Enter;
  try
    if FGeracao <> AGeracao then Exit;
    Result := Pedir(APyScript, '"q":"' + JsonEscapeUtf8(ATermo) + '","api_key":"' +
      JsonEscapeUtf8(AApiKey) + '","local_only":' + SO_LOCAL[ASoLocal], AOutJsonPath,
      ATimeoutMs, AGeracao);
    { demora ou pesquisa cancelada: o worker ainda esta preso na IA, e a proxima pesquisa
      nao deve esperar por ele }
    if not Result then
      EncerrarInterno;
  finally
    FLock.Leave;
  end;
end;

function TWmbDaemonClient.BuscarPalavras(const APyScript: string; APalavras: TStrings;
  const AFrase: string; AModo, AAnoIni, AAnoFim, AOrdem, ALimite: Integer;
  ALinhas: TStrings): Boolean;
var
  Lista: string;
  I: Integer;
begin
  Result := False;
  if (FPausaAte <> 0) and (Integer(FPausaAte - GetTickCount) > 0) then Exit;
  FPausaAte := 0;
  Lista := '';
  for I := 0 to APalavras.Count - 1 do
    Lista := Lista + APalavras[I] + '|';
  FLock.Enter;
  try
    Result := Pedir(APyScript, Format('"cmd":"palavras","palavras":"%s","frase":"%s","modo":%d,' +
      '"ano_ini":%d,"ano_fim":%d,"ordem":%d,"limite":%d', [JsonEscapeUtf8(Lista),
      JsonEscapeUtf8(AFrase), AModo, AAnoIni, AAnoFim, AOrdem, ALimite]), ArquivoPalavras,
      ESPERA_PALAVRAS_MS, FGeracao);
    if Result then
    begin
      FSemResposta := 0;
      ALinhas.LoadFromFile(ArquivoPalavras);
      Result := ALinhas.Count > 0;
    end
    else
    begin
      { Pode ser so a abertura demorada, e o worker continua; na segunda vez e reiniciado }
      FPausaAte := GetTickCount + PAUSA_PALAVRAS_MS;
      Inc(FSemResposta);
      if FSemResposta > 1 then
      begin
        FSemResposta := 0;
        EncerrarInterno;
      end;
    end;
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

function LerArquivoTexto(const ACaminho: string): string;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.LoadFromFile(ACaminho);
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

function TBuscaWmbIAThread.Cancelada: Boolean;
begin
  Result := Terminated or (not IsWindow(FOwnerWnd)) or (ObterWmbDaemon.Geracao <> FGeneration);
end;

{ Passa o resultado (e a posse dele) para o form }
procedure TBuscaWmbIAThread.Entregar(AMsg: UINT; APayload: TWmbIAResultPayload);
begin
  if Cancelada or
     (not PostMessage(FOwnerWnd, AMsg, WPARAM(FGeneration), LPARAM(APayload))) then
    APayload.Free;
end;

procedure TBuscaWmbIAThread.Execute;
var
  OutJson, ApiKeyMem: string;
  Payload: TWmbIAResultPayload;
  Ok: Boolean;
begin
  Payload := TWmbIAResultPayload.Create;
  OutJson := ArquivoTemporario(Format('ia_wmb_r_%d_%d.json', [GetCurrentProcessId, GetTickCount]));
  ApiKeyMem := Trim(udmDados.G_GeminiApiKey);

  try
    try
      { 1. Busca local pelo worker persistente: a lista aparece na hora }
      Ok := (not Cancelada) and ObterWmbDaemon.Consultar(FPyScript, FTermo, ApiKeyMem,
        OutJson, True, ESPERA_LOCAL_MS, FGeneration);
      if Ok then
      begin
        Payload.JsonStr := LerArquivoTexto(OutJson);
        { "final": resposta ja guardada no cache, ou nao ha IA para consultar }
        if ExtrairCampoJsonVal(Payload.JsonStr, 'final') <> 'sim' then
        begin
          Entregar(WM_WMB_IA_PARCIAL, Payload);
          Payload := TWmbIAResultPayload.Create;
          { 2. A IA le os trechos, escolhe os melhores e escreve o resumo }
          Ok := ObterWmbDaemon.Consultar(FPyScript, FTermo, ApiKeyMem, OutJson, False,
            ESPERA_IA_MS, FGeneration);
          if Ok then
            Payload.JsonStr := LerArquivoTexto(OutJson);
        end;
      end;
      { 3. Worker indisponivel: roda o script uma vez pela linha de comando }
      if (not Ok) and (not Cancelada) then
        ConsultarPorLinhaDeComando(OutJson, Payload);
    except
      on E: Exception do
        Payload.ErroMsg := 'Erro na consulta IA: ' + E.Message;
    end;
  finally
    if FileExists(OutJson) then
      SysUtils.DeleteFile(OutJson);
  end;

  Entregar(WM_WMB_IA_DONE, Payload);
end;

procedure TBuscaWmbIAThread.ConsultarPorLinhaDeComando(const AOutJson: string;
  APayload: TWmbIAResultPayload);
var
  QueryFile, CmdLine: string;
  SLQuery: TStringList;
  SI: TStartupInfo;
  PI: TProcessInformation;
  WaitRes, ElapsedMs: DWORD;
  ProcAlive: Boolean;
begin
  QueryFile := ChangeFileExt(AOutJson, '_q.txt');
  try
    SLQuery := TStringList.Create;
    try
      SLQuery.Text := FTermo;
      SLQuery.SaveToFile(QueryFile);
    finally
      SLQuery.Free;
    end;

    { gemini_wmb_search.py descriptografa DPAPI diretamente de LetrasConfig.ini via CryptUnprotectData }
    CmdLine := Format('python.exe "%s" -q "%s" -o "%s"', [FPyScript, QueryFile, AOutJson]);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;

    if not CreateProcess(nil, PChar(CmdLine), nil, nil, False,
         CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil,
         PChar(ExtractFileDir(FPyScript)), SI, PI) then
    begin
      APayload.ErroMsg := 'N'#227'o foi poss'#237'vel executar o motor Python de pesquisa com IA.';
      Exit;
    end;
    try
      ElapsedMs := 0;
      ProcAlive := True;
      while ProcAlive do
      begin
        if Cancelada then
        begin
          TerminateProcess(PI.hProcess, 1);
          APayload.ErroMsg := 'Pesquisa cancelada.';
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
            APayload.ErroMsg := 'Tempo limite excedido na consulta IA.';
            Break;
          end;
        end;
      end;
    finally
      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);
    end;

    if APayload.ErroMsg = '' then
    begin
      if FileExists(AOutJson) then
        APayload.JsonStr := LerArquivoTexto(AOutJson)
      else
        APayload.ErroMsg := 'Nenhum resultado retornado pela consulta com IA.';
    end;
  finally
    if FileExists(QueryFile) then
      SysUtils.DeleteFile(QueryFile);
  end;
end;

initialization

finalization
  if G_WmbDaemon <> nil then
  begin
    G_WmbDaemon.Finalizar;
    FreeAndNil(G_WmbDaemon);
  end;

end.
