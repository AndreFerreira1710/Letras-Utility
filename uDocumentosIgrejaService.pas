unit uDocumentosIgrejaService;

{==============================================================================
  Letras Utility - Servico Firebird 2.5 + API Loopback Local (Documentos Igreja)
  Gerencia persistencia em LETRAS.FDB (IBO), sincronizacao bidirecional com
  Excel COM (uDocumentosIgrejaExcel) e servidor HTTP 127.0.0.1 autenticado por
  token de sessao para o frontend WebView2 de TFormDocumentosIgreja.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs, Math, ShellAPI,
  IdTCPServer, IdCustomHTTPServer, IdHTTPServer, IdSocketHandle,
  IB_Components, IB_Access,
  uDocumentosIgrejaJson, uDocumentosIgrejaExcel;

const
  WM_DOC_IGREJA_API = WM_APP + 512;

type
  TDocumentosIgrejaService = class
  private
    FServer: TIdHTTPServer;
    FMsgWnd: HWND;
    FLock: TCriticalSection;
    FRunning: Boolean;
    FPort: Integer;
    FToken: string;
    FInitialSyncChecked: Boolean;
    FExcelChecked: Boolean;
    FExcelAvailable: Boolean;
    FExcelVersion: string;

    procedure WndProc(var Msg: TMessage);
    procedure OnCommandGet(AThread: TIdPeerThread;
      ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
    function LerCorpoPost(ARequestInfo: TIdHTTPRequestInfo): string;
    function EhLocalhost(const AIP: string): Boolean;
    function ValidarToken(ARequestInfo: TIdHTTPRequestInfo): Boolean;
    function CarregarHtmlUI: string;

    { Execucao na Main STA Thread (IBO + Excel COM seguros) }
    function DispatchApiMainThread(const ADoc, AMethod, ABody: string; out AHttpStatus: Integer): string;
    procedure GarantirTabelasEImportacaoInicial;
    procedure ImportarPassesParaBanco(ALimparAntes: Boolean);
    procedure ImportarDiaconosParaBanco(ALimparAntes: Boolean);
    procedure ImportarEnvelopesParaBanco(ALimparAntes: Boolean);

    function ApiBootstrap: string;
    function ApiPassesNew(const ABody: string): string;
    function ApiPassesSave(const ABody: string): string;
    function ApiPassesDelete(const ABody: string): string;
    function ApiDiaconosNew(const ABody: string): string;
    function ApiDiaconosSave(const ABody: string): string;
    function ApiDiaconosDelete(const ABody: string): string;
    function ApiEnvelopesSave(const ABody: string): string;
    function ApiEnvelopesDelete(const ABody: string): string;
    function ApiEnvelopesBulk(const ABody: string): string;
    function ApiEnvelopesLayout(const ABody: string): string;
    function ApiEnvelopesSyncExcel: string;
    function ApiReimportExcel(const ABody: string): string;
    function ApiOpenFolder(const ABody: string): string;
    function ApiPathsGet(const ABody: string; ATestLive: Boolean): string;
    function ApiPathsSave(const ABody: string): string;
    function ApiPathsBrowse(const ABody: string): string;

    procedure CarregarCaminhosConfigurados;
    function SerializarCaminhosJson(const ACfg: TDocIgrejaPathsConfig; AIncluirStatus: Boolean): string;

    function SerializarPassesDoBanco: string;
    function SerializarDiaconosDoBanco: string;
    function SerializarEnvelopesDoBanco: string;
    function LerConfigJson(const AChave, ADefaultJson: string): string;
    procedure GravarConfigJson(const AChave, AValorJson: string);
  public
    constructor Create;
    destructor Destroy; override;

    function Iniciar(out AErro: string): Boolean;
    procedure Parar;
    function ObterUrlInicial(const ASubModulo: string = ''): string;

    property Running: Boolean read FRunning;
    property Port: Integer read FPort;
    property Token: string read FToken;
  end;

function DocumentosIgrejaService: TDocumentosIgrejaService;
function DocumentosIgrejaServiceAtivo: Boolean;
procedure EncerrarDocumentosIgrejaService;

implementation

uses
  Forms, Dialogs, ShlObj, ActiveX, udmDados, uAtualizaRelease;

{$R DocIgrejaUI.res}

type
  PDocApiCall = ^TDocApiCall;
  TDocApiCall = record
    Doc: string;
    Method: string;
    Body: string;
    HttpStatus: Integer;
    RespJson: string;
    DoneEvent: THandle;
  end;

var
  G_DocIgrejaSvc: TDocumentosIgrejaService = nil;
  G_DocIgrejaFinalized: Boolean = False;

function DocumentosIgrejaServiceAtivo: Boolean;
begin
  Result := (G_DocIgrejaSvc <> nil) and (not G_DocIgrejaFinalized);
end;

function DocumentosIgrejaService: TDocumentosIgrejaService;
begin
  if G_DocIgrejaSvc = nil then
    G_DocIgrejaSvc := TDocumentosIgrejaService.Create;
  Result := G_DocIgrejaSvc;
end;

procedure EncerrarDocumentosIgrejaService;
begin
  G_DocIgrejaFinalized := True;
  if G_DocIgrejaSvc <> nil then
  begin
    try
      G_DocIgrejaSvc.Parar;
    except
    end;
    FreeAndNil(G_DocIgrejaSvc);
  end;
end;

function GerarTokenSessao: string;
var
  I: Integer;
  G: TGUID;
begin
  if CreateGUID(G) = S_OK then
  begin
    Result := GUIDToString(G);
    Result := StringReplace(Result, '{', '', [rfReplaceAll]);
    Result := StringReplace(Result, '}', '', [rfReplaceAll]);
    Result := StringReplace(Result, '-', '', [rfReplaceAll]);
    Result := LowerCase(Result);
  end
  else
  begin
    Randomize;
    Result := '';
    for I := 1 to 24 do
      Result := Result + IntToHex(Random(16), 1);
  end;
end;

function MakeEmptyPassesRowsJson(ACount: Integer): string;
var
  Buf: TStringStream;
  I: Integer;
begin
  Buf := TStringStream.Create('');
  Buf.WriteString('[');
  try
    for I := 1 to ACount do
    begin
      if I > 1 then Buf.WriteString(',');
      Buf.WriteString('{"nome":"","d1":"","q1":"","d2":"","q2":"","d3":"","q3":"","d4":"","q4":"","d5":"","q5":"","d6":"","q6":"","d7":"","q7":"","d8":"","q8":"","styles":{}}');
    end;
    Buf.WriteString(']');
    Result := Buf.DataString;
  finally
    Buf.Free;
  end;
end;

function LerHeaderCI(AReq: TIdHTTPRequestInfo; const AName: string): string;
var
  I, P: Integer;
  L, K: string;
begin
  Result := '';
  if (AReq = nil) or (AReq.RawHeaders = nil) then Exit;
  for I := 0 to AReq.RawHeaders.Count - 1 do
  begin
    L := AReq.RawHeaders[I];
    P := Pos(':', L);
    if P > 1 then
    begin
      K := Trim(Copy(L, 1, P - 1));
      if SameText(K, AName) then
      begin
        Result := Trim(Copy(L, P + 1, MaxInt));
        Exit;
      end;
    end;
  end;
end;

{ TDocumentosIgrejaService }

constructor TDocumentosIgrejaService.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FMsgWnd := Classes.AllocateHWnd(WndProc);
  FToken := GerarTokenSessao;
  FRunning := False;
  FPort := 18089;
  FInitialSyncChecked := False;
  FExcelChecked := False;
  FExcelAvailable := False;
  FExcelVersion := '';

  FServer := TIdHTTPServer.Create(nil);
  FServer.KeepAlive := True;
  FServer.SessionState := False;
  FServer.AutoStartSession := False;
  FServer.SessionTimeOut := 0;
  FServer.TerminateWaitTime := 1000;
  FServer.OnCommandGet := OnCommandGet;
end;

destructor TDocumentosIgrejaService.Destroy;
begin
  Parar;
  if FServer <> nil then
    FServer.OnCommandGet := nil;
  FreeAndNil(FServer);
  if FMsgWnd <> 0 then
  begin
    Classes.DeallocateHWnd(FMsgWnd);
    FMsgWnd := 0;
  end;
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TDocumentosIgrejaService.Iniciar(out AErro: string): Boolean;
var
  TryPort: Integer;
  Binding: TIdSocketHandle;
begin
  Result := True;
  AErro := '';
  if FRunning and FServer.Active then Exit;

  Result := False;
  for TryPort := 18089 to 18110 do
  begin
    try
      FServer.Active := False;
      FServer.Bindings.Clear;
      Binding := FServer.Bindings.Add;
      Binding.IP := '127.0.0.1';
      Binding.Port := TryPort;
      FServer.DefaultPort := TryPort;
      FServer.Active := True;
      FPort := TryPort;
      FRunning := True;
      Result := True;
      Exit;
    except
      on E: Exception do
        AErro := E.Message;
    end;
  end;
end;

procedure TDocumentosIgrejaService.Parar;
begin
  FRunning := False;
  if FServer <> nil then
  try
    FServer.Active := False;
  except
  end;
end;

function TDocumentosIgrejaService.ObterUrlInicial(const ASubModulo: string): string;
begin
  Result := Format('http://127.0.0.1:%d/?token=%s', [FPort, FToken]);
  if Trim(ASubModulo) <> '' then
    Result := Result + '&sub=' + LowerCase(Trim(ASubModulo));
end;

function TDocumentosIgrejaService.EhLocalhost(const AIP: string): Boolean;
var
  S: string;
begin
  S := Trim(AIP);
  Result := (S = '127.0.0.1') or (S = '::1') or (S = '::ffff:127.0.0.1');
end;

function TDocumentosIgrejaService.ValidarToken(ARequestInfo: TIdHTTPRequestInfo): Boolean;
var
  T: string;
begin
  Result := False;
  if not EhLocalhost(ARequestInfo.RemoteIP) then Exit;
  T := LerHeaderCI(ARequestInfo, 'X-Doc-Token');
  if T = '' then
    T := Trim(ARequestInfo.Params.Values['token']);
  Result := (T <> '') and (T = FToken);
end;

function TDocumentosIgrejaService.LerCorpoPost(ARequestInfo: TIdHTTPRequestInfo): string;
var
  Sz: Integer;
begin
  Result := '';
  if (ARequestInfo.PostStream <> nil) and (ARequestInfo.PostStream.Size > 0) then
  begin
    Sz := ARequestInfo.PostStream.Size;
    ARequestInfo.PostStream.Position := 0;
    SetLength(Result, Sz);
    ARequestInfo.PostStream.ReadBuffer(Result[1], Sz);
    Exit;
  end;
  if Trim(ARequestInfo.UnparsedParams) <> '' then
    Result := ARequestInfo.UnparsedParams
  else if Trim(ARequestInfo.FormParams) <> '' then
    Result := ARequestInfo.FormParams;
end;

function TDocumentosIgrejaService.CarregarHtmlUI: string;
var
  RS: TResourceStream;
  FS: TFileStream;
  DevFile: string;
begin
  Result := '';
  // Prioridade: recurso embutido no EXE (100% autocontido); fallback: arquivo local se existir
  try
    if FindResource(HInstance, 'DOC_IGREJA_UI', RT_RCDATA) <> 0 then
    begin
      RS := TResourceStream.Create(HInstance, 'DOC_IGREJA_UI', RT_RCDATA);
      try
        if RS.Size > 0 then
        begin
          SetLength(Result, RS.Size);
          RS.ReadBuffer(Result[1], RS.Size);
        end;
      finally
        RS.Free;
      end;
    end;
  except
    Result := '';
  end;

  if Result = '' then
  begin
    DevFile := ExtractFilePath(ParamStr(0)) + 'ui_documentos_igreja.html';
    if FileExists(DevFile) then
    begin
      FS := TFileStream.Create(DevFile, fmOpenRead or fmShareDenyNone);
      try
        if FS.Size > 0 then
        begin
          SetLength(Result, FS.Size);
          FS.ReadBuffer(Result[1], FS.Size);
        end;
      finally
        FS.Free;
      end;
    end;
  end;

  if Result = '' then
    Result := '<html><body style="font-family:Segoe UI;padding:30px"><h2>Recurso UI de Documentos da Igreja n&atilde;o encontrado.</h2></body></html>'
  else
    Result := StringReplace(Result, '__DOC_SESSION_TOKEN__', FToken, [rfReplaceAll]);
end;

procedure TDocumentosIgrejaService.WndProc(var Msg: TMessage);
var
  CallPtr: PDocApiCall;
begin
  if Msg.Msg = WM_DOC_IGREJA_API then
  begin
    CallPtr := PDocApiCall(Msg.LParam);
    if CallPtr <> nil then
    begin
      try
        try
          CallPtr^.RespJson := DispatchApiMainThread(CallPtr^.Doc, CallPtr^.Method, CallPtr^.Body, CallPtr^.HttpStatus);
        except
          on E: Exception do
          begin
            CallPtr^.HttpStatus := 500;
            CallPtr^.RespJson := '{"ok":false,"error":"' + DocJsonEscape(E.Message) + '"}';
          end;
        end;
      finally
        if CallPtr^.DoneEvent <> 0 then
          SetEvent(CallPtr^.DoneEvent);
      end;
    end;
    Msg.Result := 1;
  end
  else
    Msg.Result := DefWindowProc(FMsgWnd, Msg.Msg, Msg.WParam, Msg.LParam);
end;

procedure TDocumentosIgrejaService.OnCommandGet(AThread: TIdPeerThread;
  ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
var
  Doc: string;
  CallRec: TDocApiCall;
begin
  if (not FRunning) or G_DocIgrejaFinalized then
  begin
    AResponseInfo.ResponseNo := 503;
    AResponseInfo.ContentText := 'Service Stopping';
    Exit;
  end;

  if not EhLocalhost(ARequestInfo.RemoteIP) then
  begin
    AResponseInfo.ResponseNo := 403;
    AResponseInfo.ContentText := 'Forbidden';
    Exit;
  end;

  Doc := LowerCase(Trim(ARequestInfo.Document));
  AResponseInfo.CustomHeaders.Add('Cache-Control: no-store');

  if Doc = '/favicon.ico' then
  begin
    AResponseInfo.ResponseNo := 204;
    AResponseInfo.ContentText := '';
    Exit;
  end;

  if (Doc = '') or (Doc = '/') or (Doc = '/index.html') then
  begin
    if not ValidarToken(ARequestInfo) then
    begin
      AResponseInfo.ResponseNo := 403;
      AResponseInfo.ContentText := 'Token de sessao invalido.';
      Exit;
    end;
    AResponseInfo.ContentType := 'text/html; charset=utf-8';
    AResponseInfo.ContentText := CarregarHtmlUI;
    Exit;
  end;

  if Pos('/api/', Doc) = 1 then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    if not ValidarToken(ARequestInfo) then
    begin
      AResponseInfo.ResponseNo := 403;
      AResponseInfo.ContentText := '{"ok":false,"error":"Token de sessao invalido."}';
      Exit;
    end;

    CallRec.Doc := Doc;
    CallRec.Method := UpperCase(Trim(ARequestInfo.Command));
    CallRec.Body := LerCorpoPost(ARequestInfo);
    CallRec.HttpStatus := 200;
    CallRec.RespJson := '{"ok":false,"error":"Sem resposta do servico."}';
    CallRec.DoneEvent := CreateEvent(nil, True, False, nil);
    try
      // Usa PostMessage + Event (nunca SendMessage) para evitar RPC_E_CANTCALLOUT_ININPUTSYNCCALL em chamadas Excel COM!
      if PostMessage(FMsgWnd, WM_DOC_IGREJA_API, 0, LPARAM(@CallRec)) then
      begin
        if Doc = '/api/paths/browse' then
        begin
          if WaitForSingleObject(CallRec.DoneEvent, 300000) <> WAIT_OBJECT_0 then
          begin
            CallRec.HttpStatus := 504;
            CallRec.RespJson := '{"ok":false,"error":"Tempo limite excedido aguardando selecao de arquivo."}';
          end;
        end
        else if WaitForSingleObject(CallRec.DoneEvent, 90000) <> WAIT_OBJECT_0 then
        begin
          CallRec.HttpStatus := 504;
          CallRec.RespJson := '{"ok":false,"error":"Tempo limite excedido aguardando servico local."}';
        end;
      end
      else
      begin
        CallRec.HttpStatus := 500;
        CallRec.RespJson := '{"ok":false,"error":"Falha ao enfileirar requisicao na thread principal."}';
      end;
    finally
      if CallRec.DoneEvent <> 0 then
        CloseHandle(CallRec.DoneEvent);
    end;

    AResponseInfo.ResponseNo := CallRec.HttpStatus;
    AResponseInfo.ContentText := CallRec.RespJson;
    Exit;
  end;

  AResponseInfo.ResponseNo := 404;
  AResponseInfo.ContentText := 'Not Found';
end;

{ ============================================================================
  MAIN THREAD FIREBIRD + EXCEL DISPATCHER
  ============================================================================ }

procedure TDocumentosIgrejaService.GarantirTabelasEImportacaoInicial;
var
  Q: TIB_Query;
  CntP, CntD, CntE: Integer;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  if (not TabelaExiste('DOC_PASSES_TABELA')) or
     (not TabelaExiste('DOC_DIACONOS_ESCALA')) or
     (not TabelaExiste('DOC_ENVELOPES')) or
     (not TabelaExiste('DOC_IGREJA_CONFIG')) then
  begin
    ResetarCacheReleases;
    ExecutarAtualizacaoReleases;
  end;

  CarregarCaminhosConfigurados;

  if FInitialSyncChecked then Exit;
  FInitialSyncChecked := True;

  dmDados.criaQuery(Q);
  try
    Q.SQL.Text := 'SELECT COUNT(*) FROM DOC_PASSES_TABELA';
    Q.Open; CntP := Q.Fields[0].AsInteger; Q.Close;

    Q.SQL.Text := 'SELECT COUNT(*) FROM DOC_DIACONOS_ESCALA';
    Q.Open; CntD := Q.Fields[0].AsInteger; Q.Close;

    Q.SQL.Text := 'SELECT COUNT(*) FROM DOC_ENVELOPES';
    Q.Open; CntE := Q.Fields[0].AsInteger; Q.Close;
  finally
    Q.Free;
  end;

  if CntP = 0 then ImportarPassesParaBanco(False);
  if CntD = 0 then ImportarDiaconosParaBanco(False);
  if CntE = 0 then ImportarEnvelopesParaBanco(False);
end;

procedure TDocumentosIgrejaService.ImportarPassesParaBanco(ALimparAntes: Boolean);
var
  Tit, Mes, RowsJson, Err: string;
  Ano, NewId: Integer;
  Ent, Sai: Double;
  Q: TIB_Query;
begin
  if not ImportarTabelaPassesExcel(Tit, Mes, Ano, Ent, Sai, RowsJson, Err) then
  begin
    // Se nao existe Excel ainda, cria um modelo padrao limpo no banco
    Tit := 'Rela'#231#227'o de Passes M'#234's: NOVEMBRO - 2026';
    Mes := 'NOVEMBRO';
    Ano := 2026;
    Ent := 0;
    Sai := 0;
    RowsJson := MakeEmptyPassesRowsJson(22);
  end;

  dmDados.criaQuery(Q);
  try
    if ALimparAntes then
    begin
      Q.SQL.Text := 'DELETE FROM DOC_PASSES_TABELA';
      Q.ExecSQL;
    end;
    NewId := dmDados.ObterProximoID('GEN_DOC_PASSES_ID');
    Q.SQL.Text :=
      'INSERT INTO DOC_PASSES_TABELA ' +
      '(ID_TABELA, MES_REF, ANO_REF, TITULO, ENTRADA, SAIDA, VALOR_UNIT, AUTO_SAIDA, DADOS_JSON, SINCRONIZADO, DATA_ATUALIZACAO) ' +
      'VALUES (:ID, :MES, :ANO, :TIT, :ENT, :SAI, :VUNIT, :AUTOS, :DADOS, ''S'', CURRENT_TIMESTAMP)';
    Q.ParamByName('ID').AsInteger := NewId;
    Q.ParamByName('MES').AsString := Copy(Mes, 1, 30);
    Q.ParamByName('ANO').AsInteger := Ano;
    Q.ParamByName('TIT').AsString := Copy(Tit, 1, 200);
    Q.ParamByName('ENT').AsDouble := Ent;
    Q.ParamByName('SAI').AsDouble := Sai;
    Q.ParamByName('VUNIT').AsDouble := 4.50;
    Q.ParamByName('AUTOS').AsString := 'S';
    Q.ParamByName('DADOS').AsString := RowsJson;
    Q.ExecSQL;
    dmDados.IB_Transaction1.CommitRetaining;
  finally
    Q.Free;
  end;
end;

procedure TDocumentosIgrejaService.ImportarDiaconosParaBanco(ALimparAntes: Boolean);
var
  EscJson, Err: string;
  Total, I, NewId: Integer;
  Arr, Item, DeacNode, RowsNode: TDocJsonVal;
  Q: TIB_Query;
begin
  if not ImportarTodasEscalasDiaconosExcel(EscJson, Total, Err) then Exit;

  Arr := ParseDocJson(EscJson);
  try
    if (Arr = nil) or (Arr.Kind <> djkArray) then Exit;

    dmDados.criaQuery(Q);
    try
      if ALimparAntes then
      begin
        Q.SQL.Text := 'DELETE FROM DOC_DIACONOS_ESCALA';
        Q.ExecSQL;
      end;

      Q.SQL.Text :=
        'INSERT INTO DOC_DIACONOS_ESCALA ' +
        '(ID_ESCALA, TITULO, MES_REF, ANO_REF, DIACONOS_JSON, LINHAS_JSON, ORIGEM, LINHA_EXCEL, SINCRONIZADO, DATA_ATUALIZACAO) ' +
        'VALUES (:ID, :TIT, :MES, :ANO, :DIAC, :LINHAS, ''Oficial XLS'', :LXL, ''S'', CURRENT_TIMESTAMP)';

      for I := 0 to Arr.Count - 1 do
      begin
        Item := Arr[I];
        DeacNode := Item.Field('deacons');
        RowsNode := Item.Field('rows');
        if (DeacNode = nil) or (RowsNode = nil) then Continue;

        NewId := dmDados.ObterProximoID('GEN_DOC_DIACONOS_ID');
        Q.ParamByName('ID').AsInteger := NewId;
        Q.ParamByName('TIT').AsString := Copy(Item.GetStr('title'), 1, 200);
        Q.ParamByName('MES').AsString := Copy(Item.GetStr('mes'), 1, 30);
        Q.ParamByName('ANO').AsInteger := Item.GetInt('ano', 0);
        Q.ParamByName('DIAC').AsString := DeacNode.ToJson;
        Q.ParamByName('LINHAS').AsString := RowsNode.ToJson;
        Q.ParamByName('LXL').AsInteger := Item.GetInt('titleRow', 0);
        Q.ExecSQL;
      end;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
  finally
    Arr.Free;
  end;
end;

procedure TDocumentosIgrejaService.ImportarEnvelopesParaBanco(ALimparAntes: Boolean);
var
  EnvJson, Err, DiffStr: string;
  Q26, QBase, QUnif, I, NewId: Integer;
  Arr, Item, DiffNode: TDocJsonVal;
  Q: TIB_Query;
begin
  if not ImportarEnvelopesExcel(EnvJson, Q26, QBase, QUnif, Err) then Exit;

  Arr := ParseDocJson(EnvJson);
  try
    if (Arr = nil) or (Arr.Kind <> djkArray) then Exit;

    dmDados.criaQuery(Q);
    try
      if ALimparAntes then
      begin
        Q.SQL.Text := 'DELETE FROM DOC_ENVELOPES';
        Q.ExecSQL;
      end;

      Q.SQL.Text :=
        'INSERT INTO DOC_ENVELOPES ' +
        '(ID_ENVELOPE, NOME, ENDERECO, BAIRRO, TELEFONE, IMPRIMIR, ORIGEM, DIFF_JSON, IMPRESSO, DATA_IMPRESSAO, DATA_ATUALIZACAO) ' +
        'VALUES (:ID, :NOME, :ENDR, :BAI, :TEL, :IMP, :ORIG, :DIFF, ''N'', '''', CURRENT_TIMESTAMP)';

      for I := 0 to Arr.Count - 1 do
      begin
        Item := Arr[I];
        DiffNode := Item.Field('diff');
        if (DiffNode <> nil) and (DiffNode.Kind <> djkNull) then
          DiffStr := DiffNode.ToJson
        else
          DiffStr := '';

        NewId := dmDados.ObterProximoID('GEN_DOC_ENVELOPES_ID');
        Q.ParamByName('ID').AsInteger := NewId;
        Q.ParamByName('NOME').AsString := Copy(Item.GetStr('nome'), 1, 200);
        Q.ParamByName('ENDR').AsString := Copy(Item.GetStr('end'), 1, 250);
        Q.ParamByName('BAI').AsString  := Copy(Item.GetStr('bairro'), 1, 120);
        Q.ParamByName('TEL').AsString  := Copy(Item.GetStr('tel'), 1, 120);
        Q.ParamByName('IMP').AsString  := Copy(UpperCase(Item.GetStr('imp')), 1, 2);
        Q.ParamByName('ORIG').AsString := Copy(Item.GetStr('src', 'both'), 1, 20);
        Q.ParamByName('DIFF').AsString := DiffStr;
        Q.ExecSQL;
      end;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
  finally
    Arr.Free;
  end;
end;

function TDocumentosIgrejaService.LerConfigJson(const AChave, ADefaultJson: string): string;
var
  Q: TIB_Query;
begin
  Result := ADefaultJson;
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text := 'SELECT VALOR_JSON FROM DOC_IGREJA_CONFIG WHERE CHAVE = :C';
    Q.ParamByName('C').AsString := AChave;
    Q.Open;
    if (not Q.IsEmpty) and (Trim(Q.FieldByName('VALOR_JSON').AsString) <> '') then
      Result := Trim(Q.FieldByName('VALOR_JSON').AsString);
    Q.Close;
  finally
    Q.Free;
  end;
end;

procedure TDocumentosIgrejaService.GravarConfigJson(const AChave, AValorJson: string);
var
  Q: TIB_Query;
begin
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'UPDATE OR INSERT INTO DOC_IGREJA_CONFIG (CHAVE, VALOR_JSON, DATA_ATUALIZACAO) ' +
      'VALUES (:C, :V, CURRENT_TIMESTAMP) MATCHING (CHAVE)';
    Q.ParamByName('C').AsString := Copy(AChave, 1, 60);
    Q.ParamByName('V').AsString := AValorJson;
    Q.ExecSQL;
    dmDados.IB_Transaction1.CommitRetaining;
  finally
    Q.Free;
  end;
end;

function TDocumentosIgrejaService.SerializarPassesDoBanco: string;
var
  Q: TIB_Query;
  Buf: TStringStream;
  First: Boolean;
  RowsRaw, DtStr, Lbl: string;
begin
  Buf := TStringStream.Create('');
  Buf.WriteString('[');
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_TABELA, MES_REF, ANO_REF, TITULO, ENTRADA, SAIDA, VALOR_UNIT, AUTO_SAIDA, ' +
      'DADOS_JSON, SINCRONIZADO, DATA_ATUALIZACAO FROM DOC_PASSES_TABELA ORDER BY ID_TABELA DESC';
    Q.Open;
    First := True;
    while not Q.Eof do
    begin
      if not First then Buf.WriteString(',');
      First := False;
      RowsRaw := Trim(Q.FieldByName('DADOS_JSON').AsString);
      if RowsRaw = '' then RowsRaw := '[]';
      if Q.FieldByName('DATA_ATUALIZACAO').IsNull then
        DtStr := ''
      else
        DtStr := FormatDateTime('dd/mm/yyyy hh:nn', Q.FieldByName('DATA_ATUALIZACAO').AsDateTime);
      Lbl := Trim(Q.FieldByName('MES_REF').AsString);
      if Q.FieldByName('ANO_REF').AsInteger > 0 then
        Lbl := Lbl + ' - ' + IntToStr(Q.FieldByName('ANO_REF').AsInteger);

      Buf.WriteString(Format(
        '{"id":%d,"mes":"%s","ano":%d,"label":"%s","title":"%s","entrada":%s,"saida":%s,"unitPrice":%s,"autoSaida":%s,"synced":%s,"updatedAt":"%s","rows":%s}',
        [Q.FieldByName('ID_TABELA').AsInteger,
         DocJsonEscape(Q.FieldByName('MES_REF').AsString),
         Q.FieldByName('ANO_REF').AsInteger,
         DocJsonEscape(Lbl),
         DocJsonEscape(Q.FieldByName('TITULO').AsString),
         DocJsonFloat(Q.FieldByName('ENTRADA').AsDouble, 2),
         DocJsonFloat(Q.FieldByName('SAIDA').AsDouble, 2),
         DocJsonFloat(Q.FieldByName('VALOR_UNIT').AsDouble, 2),
         LowerCase(BoolToStr(Trim(Q.FieldByName('AUTO_SAIDA').AsString) <> 'N', True)),
         LowerCase(BoolToStr(Trim(Q.FieldByName('SINCRONIZADO').AsString) = 'S', True)),
         DocJsonEscape(DtStr),
         RowsRaw]));
      Q.Next;
    end;
    Q.Close;
    Buf.WriteString(']');
    Result := Buf.DataString;
  finally
    Q.Free;
    Buf.Free;
  end;
end;

function TDocumentosIgrejaService.SerializarDiaconosDoBanco: string;
var
  Q: TIB_Query;
  Buf: TStringStream;
  First: Boolean;
  DeacRaw, RowsRaw: string;
begin
  Buf := TStringStream.Create('');
  Buf.WriteString('[');
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_ESCALA, TITULO, MES_REF, ANO_REF, DIACONOS_JSON, LINHAS_JSON, ORIGEM, LINHA_EXCEL, SINCRONIZADO ' +
      'FROM DOC_DIACONOS_ESCALA ORDER BY ID_ESCALA DESC';
    Q.Open;
    First := True;
    while not Q.Eof do
    begin
      if not First then Buf.WriteString(',');
      First := False;
      DeacRaw := Trim(Q.FieldByName('DIACONOS_JSON').AsString);
      if DeacRaw = '' then DeacRaw := '[]';
      RowsRaw := Trim(Q.FieldByName('LINHAS_JSON').AsString);
      if RowsRaw = '' then RowsRaw := '[]';

      Buf.WriteString(Format(
        '{"id":%d,"title":"%s","mes":"%s","ano":%d,"source":"%s","linhaExcel":%d,"synced":%s,"deacons":%s,"rows":%s}',
        [Q.FieldByName('ID_ESCALA').AsInteger,
         DocJsonEscape(Q.FieldByName('TITULO').AsString),
         DocJsonEscape(Q.FieldByName('MES_REF').AsString),
         Q.FieldByName('ANO_REF').AsInteger,
         DocJsonEscape(Q.FieldByName('ORIGEM').AsString),
         Q.FieldByName('LINHA_EXCEL').AsInteger,
         LowerCase(BoolToStr(Trim(Q.FieldByName('SINCRONIZADO').AsString) = 'S', True)),
         DeacRaw,
         RowsRaw]));
      Q.Next;
    end;
    Q.Close;
    Buf.WriteString(']');
    Result := Buf.DataString;
  finally
    Q.Free;
    Buf.Free;
  end;
end;

function TDocumentosIgrejaService.SerializarEnvelopesDoBanco: string;
var
  Q: TIB_Query;
  Buf: TStringStream;
  First: Boolean;
  DiffRaw: string;
begin
  Buf := TStringStream.Create('');
  Buf.WriteString('[');
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_ENVELOPE, NOME, ENDERECO, BAIRRO, TELEFONE, IMPRIMIR, ORIGEM, DIFF_JSON, IMPRESSO, DATA_IMPRESSAO ' +
      'FROM DOC_ENVELOPES ORDER BY UPPER(NOME), ID_ENVELOPE';
    Q.Open;
    First := True;
    while not Q.Eof do
    begin
      if not First then Buf.WriteString(',');
      First := False;
      DiffRaw := Trim(Q.FieldByName('DIFF_JSON').AsString);
      if DiffRaw = '' then DiffRaw := 'null';

      Buf.WriteString(Format(
        '{"id":%d,"nome":"%s","end":"%s","bairro":"%s","tel":"%s","imp":"%s","src":"%s","diff":%s,"printed":%s,"printedAt":"%s"}',
        [Q.FieldByName('ID_ENVELOPE').AsInteger,
         DocJsonEscape(Q.FieldByName('NOME').AsString),
         DocJsonEscape(Q.FieldByName('ENDERECO').AsString),
         DocJsonEscape(Q.FieldByName('BAIRRO').AsString),
         DocJsonEscape(Q.FieldByName('TELEFONE').AsString),
         DocJsonEscape(Trim(Q.FieldByName('IMPRIMIR').AsString)),
         DocJsonEscape(Trim(Q.FieldByName('ORIGEM').AsString)),
         DiffRaw,
         LowerCase(BoolToStr(Trim(Q.FieldByName('IMPRESSO').AsString) = 'S', True)),
         DocJsonEscape(Trim(Q.FieldByName('DATA_IMPRESSAO').AsString))]));
      Q.Next;
    end;
    Q.Close;
    Buf.WriteString(']');
    Result := Buf.DataString;
  finally
    Q.Free;
    Buf.Free;
  end;
end;

function TDocumentosIgrejaService.ApiBootstrap: string;
var
  LayoutJson: string;
begin
  GarantirTabelasEImportacaoInicial;
  if not FExcelChecked then
  begin
    FExcelChecked := True;
    FExcelAvailable := ExcelComDisponivel(FExcelVersion);
  end;
  LayoutJson := LerConfigJson('ENVELOPE_LAYOUT', 'null');

  Result :=
    '{"ok":true,' +
    '"folderPath":"' + DocJsonEscape(ObterPastaDocumentosIgreja) + '",' +
    '"excelAvailable":' + LowerCase(BoolToStr(FExcelAvailable, True)) + ',' +
    '"excelVersion":"' + DocJsonEscape(FExcelVersion) + '",' +
    '"paths":' + SerializarCaminhosJson(ObterCaminhosDocumentosIgrejaAtuais, False) + ',' +
    '"passes":' + SerializarPassesDoBanco + ',' +
    '"diaconos":' + SerializarDiaconosDoBanco + ',' +
    '"envelopes":' + SerializarEnvelopesDoBanco + ',' +
    '"layout":' + LayoutJson + '}';
end;

function TDocumentosIgrejaService.ApiPassesNew(const ABody: string): string;
var
  J, RowsNode: TDocJsonVal;
  Q: TIB_Query;
  NewId: Integer;
  RowsStr, DtStr: string;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    RowsNode := J.Field('rows');
    if RowsNode <> nil then RowsStr := RowsNode.ToJson else RowsStr := MakeEmptyPassesRowsJson(22);

    NewId := dmDados.ObterProximoID('GEN_DOC_PASSES_ID');
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text :=
        'INSERT INTO DOC_PASSES_TABELA ' +
        '(ID_TABELA, MES_REF, ANO_REF, TITULO, ENTRADA, SAIDA, VALOR_UNIT, AUTO_SAIDA, DADOS_JSON, SINCRONIZADO, DATA_ATUALIZACAO) ' +
        'VALUES (:ID, :MES, :ANO, :TIT, :ENT, :SAI, :VUNIT, :AUTOS, :DADOS, ''N'', CURRENT_TIMESTAMP)';
      Q.ParamByName('ID').AsInteger := NewId;
      Q.ParamByName('MES').AsString := Copy(J.GetStr('mes', 'DEZEMBRO'), 1, 30);
      Q.ParamByName('ANO').AsInteger := J.GetInt('ano', 2026);
      Q.ParamByName('TIT').AsString := Copy(J.GetStr('title'), 1, 200);
      Q.ParamByName('ENT').AsDouble := J.GetFloat('entrada', 0);
      Q.ParamByName('SAI').AsDouble := J.GetFloat('saida', 0);
      Q.ParamByName('VUNIT').AsDouble := J.GetFloat('unitPrice', 4.50);
      if J.GetBool('autoSaida', True) then Q.ParamByName('AUTOS').AsString := 'S' else Q.ParamByName('AUTOS').AsString := 'N';
      Q.ParamByName('DADOS').AsString := RowsStr;
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
    dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'NOVA_TABELA_PASSES', J.GetStr('title'));
    DtStr := FormatDateTime('dd/mm/yyyy hh:nn', Now);
    Result := Format('{"ok":true,"id":%d,"updatedAt":"%s"}', [NewId, DocJsonEscape(DtStr)]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiPassesSave(const ABody: string): string;
var
  J, RowsNode: TDocJsonVal;
  Q: TIB_Query;
  IdTab: Integer;
  Tit, RowsStr, ExErr, DtStr: string;
  Ent, Sai, VUnit: Double;
  AutoS, SyncEx, SyncOk: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    IdTab := J.GetInt('id', 0);
    Tit := J.GetStr('title');
    Ent := J.GetFloat('entrada', 0);
    Sai := J.GetFloat('saida', 0);
    VUnit := J.GetFloat('unitPrice', 4.50);
    AutoS := J.GetBool('autoSaida', True);
    SyncEx := J.GetBool('syncExcel', True);
    RowsNode := J.Field('rows');
    if RowsNode <> nil then RowsStr := RowsNode.ToJson else RowsStr := '[]';

    SyncOk := False;
    ExErr := '';
    if SyncEx then
      SyncOk := SalvarTabelaPassesExcel(Tit, RowsStr, Ent, Sai, VUnit, AutoS, ExErr);

    dmDados.criaQuery(Q);
    try
      Q.SQL.Text :=
        'UPDATE DOC_PASSES_TABELA SET ' +
        'TITULO = :TIT, ENTRADA = :ENT, SAIDA = :SAI, VALOR_UNIT = :VUNIT, ' +
        'AUTO_SAIDA = :AUTOS, DADOS_JSON = :DADOS, SINCRONIZADO = :SYNC, DATA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
        'WHERE ID_TABELA = :ID';
      Q.ParamByName('ID').AsInteger := IdTab;
      Q.ParamByName('TIT').AsString := Copy(Tit, 1, 200);
      Q.ParamByName('ENT').AsDouble := Ent;
      Q.ParamByName('SAI').AsDouble := Sai;
      Q.ParamByName('VUNIT').AsDouble := VUnit;
      if AutoS then Q.ParamByName('AUTOS').AsString := 'S' else Q.ParamByName('AUTOS').AsString := 'N';
      Q.ParamByName('DADOS').AsString := RowsStr;
      if SyncOk then Q.ParamByName('SYNC').AsString := 'S' else Q.ParamByName('SYNC').AsString := 'N';
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;

    dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'SALVAR_PASSES', Tit + ' (Excel=' + BoolToStr(SyncOk, True) + ')');
    DtStr := FormatDateTime('dd/mm/yyyy hh:nn', Now);
    Result := Format('{"ok":true,"synced":%s,"updatedAt":"%s","excelError":"%s"}',
      [LowerCase(BoolToStr(SyncOk, True)), DocJsonEscape(DtStr), DocJsonEscape(ExErr)]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiPassesDelete(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdTab: Integer;
begin
  J := ParseDocJson(ABody);
  try
    IdTab := 0;
    if J <> nil then IdTab := J.GetInt('id', 0);
    if IdTab <= 0 then
    begin
      Result := '{"ok":false,"error":"ID invalido."}';
      Exit;
    end;
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text := 'DELETE FROM DOC_PASSES_TABELA WHERE ID_TABELA = :ID';
      Q.ParamByName('ID').AsInteger := IdTab;
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
    Result := '{"ok":true}';
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiDiaconosNew(const ABody: string): string;
var
  J, DeacNode, RowsNode: TDocJsonVal;
  Q: TIB_Query;
  NewId, LinhaEx: Integer;
  Tit, Mes, DeacStr, RowsStr, ExErr: string;
  SyncEx, SyncOk: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    Tit := J.GetStr('title');
    Mes := J.GetStr('mes');
    DeacNode := J.Field('deacons');
    RowsNode := J.Field('rows');
    if DeacNode <> nil then DeacStr := DeacNode.ToJson else DeacStr := '[]';
    if RowsNode <> nil then RowsStr := RowsNode.ToJson else RowsStr := '[]';
    SyncEx := J.GetBool('syncExcel', False);

    LinhaEx := 0;
    SyncOk := False;
    ExErr := '';
    if SyncEx then
      SyncOk := SalvarEscalaDiaconosExcel(Tit, DeacStr, RowsStr, LinhaEx, ExErr);

    NewId := dmDados.ObterProximoID('GEN_DOC_DIACONOS_ID');
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text :=
        'INSERT INTO DOC_DIACONOS_ESCALA ' +
        '(ID_ESCALA, TITULO, MES_REF, ANO_REF, DIACONOS_JSON, LINHAS_JSON, ORIGEM, LINHA_EXCEL, SINCRONIZADO, DATA_ATUALIZACAO) ' +
        'VALUES (:ID, :TIT, :MES, :ANO, :DIAC, :LINHAS, ''Gerada'', :LXL, :SYNC, CURRENT_TIMESTAMP)';
      Q.ParamByName('ID').AsInteger := NewId;
      Q.ParamByName('TIT').AsString := Copy(Tit, 1, 200);
      Q.ParamByName('MES').AsString := Copy(Mes, 1, 30);
      Q.ParamByName('ANO').AsInteger := J.GetInt('ano', 2026);
      Q.ParamByName('DIAC').AsString := DeacStr;
      Q.ParamByName('LINHAS').AsString := RowsStr;
      Q.ParamByName('LXL').AsInteger := LinhaEx;
      if SyncOk then Q.ParamByName('SYNC').AsString := 'S' else Q.ParamByName('SYNC').AsString := 'N';
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;

    dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'NOVA_ESCALA_DIACONOS', Tit);
    Result := Format('{"ok":true,"id":%d,"linhaExcel":%d,"synced":%s,"excelError":"%s"}',
      [NewId, LinhaEx, LowerCase(BoolToStr(SyncOk, True)), DocJsonEscape(ExErr)]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiDiaconosSave(const ABody: string): string;
var
  J, DeacNode, RowsNode: TDocJsonVal;
  Q: TIB_Query;
  IdEsc, LinhaEx: Integer;
  Tit, DeacStr, RowsStr, ExErr: string;
  SyncEx, SyncOk: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    IdEsc := J.GetInt('id', 0);
    Tit := J.GetStr('title');
    LinhaEx := J.GetInt('linhaExcel', 0);
    DeacNode := J.Field('deacons');
    RowsNode := J.Field('rows');
    if DeacNode <> nil then DeacStr := DeacNode.ToJson else DeacStr := '[]';
    if RowsNode <> nil then RowsStr := RowsNode.ToJson else RowsStr := '[]';
    SyncEx := J.GetBool('syncExcel', True);

    SyncOk := False;
    ExErr := '';
    if SyncEx then
      SyncOk := SalvarEscalaDiaconosExcel(Tit, DeacStr, RowsStr, LinhaEx, ExErr);

    dmDados.criaQuery(Q);
    try
      Q.SQL.Text :=
        'UPDATE DOC_DIACONOS_ESCALA SET ' +
        'TITULO = :TIT, DIACONOS_JSON = :DIAC, LINHAS_JSON = :LINHAS, ' +
        'LINHA_EXCEL = :LXL, SINCRONIZADO = :SYNC, DATA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
        'WHERE ID_ESCALA = :ID';
      Q.ParamByName('ID').AsInteger := IdEsc;
      Q.ParamByName('TIT').AsString := Copy(Tit, 1, 200);
      Q.ParamByName('DIAC').AsString := DeacStr;
      Q.ParamByName('LINHAS').AsString := RowsStr;
      Q.ParamByName('LXL').AsInteger := LinhaEx;
      if SyncOk then Q.ParamByName('SYNC').AsString := 'S' else Q.ParamByName('SYNC').AsString := 'N';
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;

    dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'SALVAR_DIACONOS', Tit + ' (Excel=' + BoolToStr(SyncOk, True) + ')');
    Result := Format('{"ok":true,"synced":%s,"linhaExcel":%d,"excelError":"%s"}',
      [LowerCase(BoolToStr(SyncOk, True)), LinhaEx, DocJsonEscape(ExErr)]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiDiaconosDelete(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdEsc: Integer;
begin
  J := ParseDocJson(ABody);
  try
    IdEsc := 0;
    if J <> nil then IdEsc := J.GetInt('id', 0);
    if IdEsc <= 0 then
    begin
      Result := '{"ok":false,"error":"ID invalido."}';
      Exit;
    end;
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text := 'DELETE FROM DOC_DIACONOS_ESCALA WHERE ID_ESCALA = :ID';
      Q.ParamByName('ID').AsInteger := IdEsc;
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
    Result := '{"ok":true}';
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiEnvelopesSave(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdEnv: Integer;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    IdEnv := J.GetInt('id', 0);
    dmDados.criaQuery(Q);
    try
      if IdEnv <= 0 then
      begin
        IdEnv := dmDados.ObterProximoID('GEN_DOC_ENVELOPES_ID');
        Q.SQL.Text :=
          'INSERT INTO DOC_ENVELOPES ' +
          '(ID_ENVELOPE, NOME, ENDERECO, BAIRRO, TELEFONE, IMPRIMIR, ORIGEM, DIFF_JSON, IMPRESSO, DATA_IMPRESSAO, DATA_ATUALIZACAO) ' +
          'VALUES (:ID, :NOME, :ENDR, :BAI, :TEL, :IMP, ''novo'', '''', ''N'', '''', CURRENT_TIMESTAMP)';
      end
      else
      begin
        Q.SQL.Text :=
          'UPDATE DOC_ENVELOPES SET ' +
          'NOME = :NOME, ENDERECO = :ENDR, BAIRRO = :BAI, TELEFONE = :TEL, ' +
          'IMPRIMIR = :IMP, DATA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
          'WHERE ID_ENVELOPE = :ID';
      end;
      Q.ParamByName('ID').AsInteger := IdEnv;
      Q.ParamByName('NOME').AsString := Copy(J.GetStr('nome'), 1, 200);
      Q.ParamByName('ENDR').AsString := Copy(J.GetStr('end'), 1, 250);
      Q.ParamByName('BAI').AsString  := Copy(J.GetStr('bairro'), 1, 120);
      Q.ParamByName('TEL').AsString  := Copy(J.GetStr('tel'), 1, 120);
      Q.ParamByName('IMP').AsString  := Copy(UpperCase(J.GetStr('imp')), 1, 2);
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
    Result := Format('{"ok":true,"id":%d}', [IdEnv]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiEnvelopesDelete(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdEnv: Integer;
begin
  J := ParseDocJson(ABody);
  try
    IdEnv := 0;
    if J <> nil then IdEnv := J.GetInt('id', 0);
    if IdEnv <= 0 then
    begin
      Result := '{"ok":false,"error":"ID invalido."}';
      Exit;
    end;
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text := 'DELETE FROM DOC_ENVELOPES WHERE ID_ENVELOPE = :ID';
      Q.ParamByName('ID').AsInteger := IdEnv;
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
    Result := '{"ok":true}';
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiEnvelopesBulk(const ABody: string): string;
var
  J, IdsArr, DiffObj: TDocJsonVal;
  Q, QUpd: TIB_Query;
  Act, Val, DtStr, RawDiff, Endr, Bai, Tel, Imp, CleanBai: string;
  I, Affected, IdEnv: Integer;

  function MapBairroNormalizado(const S: string): string;
  var
    T: string;
  begin
    T := Trim(S);
    if SameText(T, 'Santa Monica') then Result := 'Santa M'#244'nica'
    else if SameText(T, 'Chacaras Tubalina') then Result := 'Ch'#225'caras Tubalina'
    else if SameText(T, 'Jaragua') then Result := 'Jaragu'#225
    else if SameText(T, 'Jardim California') then Result := 'Jardim Calif'#243'rnia'
    else if SameText(T, 'S'#227'o Jorge I') or SameText(T, 'Sao Jorge I') then Result := 'S'#227'o Jorge'
    else if SameText(T, 'Shopping Park I') then Result := 'Shopping Park'
    else Result := T;
  end;
begin
  J := ParseDocJson(ABody);
  Affected := 0;
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON invalido."}';
      Exit;
    end;
    Act := LowerCase(J.GetStr('action'));
    IdsArr := J.Field('ids');

    dmDados.criaQuery(Q);
    dmDados.criaQuery(QUpd);
    try
      if (Act = 'set_imp') and (IdsArr <> nil) then
      begin
        Val := Copy(UpperCase(J.GetStr('value')), 1, 2);
        Q.SQL.Text := 'UPDATE DOC_ENVELOPES SET IMPRIMIR = :V, DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ENVELOPE = :ID';
        for I := 0 to IdsArr.Count - 1 do
        begin
          Q.ParamByName('V').AsString := Val;
          Q.ParamByName('ID').AsInteger := IdsArr[I].AsInt;
          Q.ExecSQL;
          Inc(Affected);
        end;
      end
      else if (Act = 'mark_printed') and (IdsArr <> nil) then
      begin
        DtStr := FormatDateTime('dd/mm/yyyy', Now);
        Q.SQL.Text := 'UPDATE DOC_ENVELOPES SET IMPRESSO = ''S'', DATA_IMPRESSAO = :DT WHERE ID_ENVELOPE = :ID';
        for I := 0 to IdsArr.Count - 1 do
        begin
          Q.ParamByName('DT').AsString := DtStr;
          Q.ParamByName('ID').AsInteger := IdsArr[I].AsInt;
          Q.ExecSQL;
          Inc(Affected);
        end;
      end
      else if Act = 'reset_printed' then
      begin
        Q.SQL.Text := 'UPDATE DOC_ENVELOPES SET IMPRESSO = ''N'', DATA_IMPRESSAO = ''''';
        Q.ExecSQL;
        Inc(Affected);
      end
      else if Act = 'resolve_diff' then
      begin
        IdEnv := J.GetInt('id', 0);
        Val := LowerCase(J.GetStr('choice', '2026'));
        Q.SQL.Text := 'SELECT ENDERECO, BAIRRO, TELEFONE, IMPRIMIR, DIFF_JSON FROM DOC_ENVELOPES WHERE ID_ENVELOPE = :ID';
        Q.ParamByName('ID').AsInteger := IdEnv;
        Q.Open;
        if not Q.IsEmpty then
        begin
          Endr := Q.FieldByName('ENDERECO').AsString;
          Bai  := Q.FieldByName('BAIRRO').AsString;
          Tel  := Q.FieldByName('TELEFONE').AsString;
          Imp  := Q.FieldByName('IMPRIMIR').AsString;
          RawDiff := Trim(Q.FieldByName('DIFF_JSON').AsString);
          Q.Close;

          if (Val = 'base') and (RawDiff <> '') then
          begin
            DiffObj := ParseDocJson(RawDiff);
            try
              if (DiffObj <> nil) and (DiffObj.Kind = djkObject) then
              begin
                if DiffObj.HasField('end') then Endr := DiffObj.GetStr('end');
                if DiffObj.HasField('bairro') then Bai := DiffObj.GetStr('bairro');
                if DiffObj.HasField('tel') then Tel := DiffObj.GetStr('tel');
                if DiffObj.HasField('imp') then Imp := DiffObj.GetStr('imp');
              end;
            finally
              DiffObj.Free;
            end;
          end;

          QUpd.SQL.Text :=
            'UPDATE DOC_ENVELOPES SET ENDERECO = :E, BAIRRO = :B, TELEFONE = :T, IMPRIMIR = :I, ' +
            'DIFF_JSON = '''', DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ENVELOPE = :ID';
          QUpd.ParamByName('E').AsString := Copy(Endr, 1, 250);
          QUpd.ParamByName('B').AsString := Copy(Bai, 1, 120);
          QUpd.ParamByName('T').AsString := Copy(Tel, 1, 120);
          QUpd.ParamByName('I').AsString := Copy(Imp, 1, 2);
          QUpd.ParamByName('ID').AsInteger := IdEnv;
          QUpd.ExecSQL;
          Inc(Affected);
        end
        else
          Q.Close;
      end
      else if Act = 'apply_all_base' then
      begin
        Q.SQL.Text := 'SELECT ID_ENVELOPE, ENDERECO, BAIRRO, TELEFONE, IMPRIMIR, DIFF_JSON FROM DOC_ENVELOPES WHERE DIFF_JSON IS NOT NULL';
        Q.Open;
        QUpd.SQL.Text :=
          'UPDATE DOC_ENVELOPES SET ENDERECO = :E, BAIRRO = :B, TELEFONE = :T, IMPRIMIR = :I, ' +
          'DIFF_JSON = '''', DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ENVELOPE = :ID';
        while not Q.Eof do
        begin
          RawDiff := Trim(Q.FieldByName('DIFF_JSON').AsString);
          if (RawDiff <> '') and (Pos('onlyInBase', RawDiff) = 0) and (Pos('missingInBase', RawDiff) = 0) then
          begin
            Endr := Q.FieldByName('ENDERECO').AsString;
            Bai  := Q.FieldByName('BAIRRO').AsString;
            Tel  := Q.FieldByName('TELEFONE').AsString;
            Imp  := Q.FieldByName('IMPRIMIR').AsString;
            DiffObj := ParseDocJson(RawDiff);
            try
              if (DiffObj <> nil) and (DiffObj.Kind = djkObject) then
              begin
                if DiffObj.HasField('end') then Endr := DiffObj.GetStr('end');
                if DiffObj.HasField('bairro') then Bai := DiffObj.GetStr('bairro');
                if DiffObj.HasField('tel') then Tel := DiffObj.GetStr('tel');
                if DiffObj.HasField('imp') then Imp := DiffObj.GetStr('imp');
              end;
            finally
              DiffObj.Free;
            end;
            QUpd.ParamByName('E').AsString := Copy(Endr, 1, 250);
            QUpd.ParamByName('B').AsString := Copy(Bai, 1, 120);
            QUpd.ParamByName('T').AsString := Copy(Tel, 1, 120);
            QUpd.ParamByName('I').AsString := Copy(Imp, 1, 2);
            QUpd.ParamByName('ID').AsInteger := Q.FieldByName('ID_ENVELOPE').AsInteger;
            QUpd.ExecSQL;
            Inc(Affected);
          end;
          Q.Next;
        end;
        Q.Close;
      end
      else if Act = 'normalize_bairros' then
      begin
        Q.SQL.Text := 'SELECT ID_ENVELOPE, BAIRRO FROM DOC_ENVELOPES';
        Q.Open;
        QUpd.SQL.Text := 'UPDATE DOC_ENVELOPES SET BAIRRO = :B WHERE ID_ENVELOPE = :ID';
        while not Q.Eof do
        begin
          Bai := Q.FieldByName('BAIRRO').AsString;
          CleanBai := MapBairroNormalizado(Bai);
          if CleanBai <> Bai then
          begin
            QUpd.ParamByName('B').AsString := Copy(CleanBai, 1, 120);
            QUpd.ParamByName('ID').AsInteger := Q.FieldByName('ID_ENVELOPE').AsInteger;
            QUpd.ExecSQL;
            Inc(Affected);
          end;
          Q.Next;
        end;
        Q.Close;
      end;

      dmDados.IB_Transaction1.CommitRetaining;
    finally
      QUpd.Free;
      Q.Free;
    end;

    Result := Format('{"ok":true,"affected":%d,"envelopes":%s}', [Affected, SerializarEnvelopesDoBanco]);
  finally
    J.Free;
  end;
end;

function TDocumentosIgrejaService.ApiEnvelopesLayout(const ABody: string): string;
begin
  if Trim(ABody) = '' then
  begin
    Result := '{"ok":false,"error":"Layout vazio."}';
    Exit;
  end;
  GravarConfigJson('ENVELOPE_LAYOUT', ABody);
  Result := '{"ok":true}';
end;

function TDocumentosIgrejaService.ApiEnvelopesSyncExcel: string;
var
  EnvJson, Err: string;
  QTot, QBase: Integer;
begin
  EnvJson := SerializarEnvelopesDoBanco;
  if SalvarEnvelopesExcel(EnvJson, QTot, QBase, Err) then
  begin
    dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'SYNC_EXCEL_ENVELOPES',
      Format('Total=%d Base=%d', [QTot, QBase]));
    Result := Format('{"ok":true,"qtdTotal":%d,"qtdBase":%d}', [QTot, QBase]);
  end
  else
    Result := '{"ok":false,"error":"' + DocJsonEscape(Err) + '"}';
end;

function TDocumentosIgrejaService.ApiReimportExcel(const ABody: string): string;
var
  J: TDocJsonVal;
  Target: string;
begin
  Target := 'all';
  J := ParseDocJson(ABody);
  try
    if (J <> nil) and (J.Kind = djkObject) then
      Target := LowerCase(J.GetStr('target', 'all'));
  finally
    J.Free;
  end;

  if (Target = 'all') or (Target = 'passes') then
    ImportarPassesParaBanco(True);
  if (Target = 'all') or (Target = 'diaconos') then
    ImportarDiaconosParaBanco(True);
  if (Target = 'all') or (Target = 'envelopes') then
    ImportarEnvelopesParaBanco(True);

  dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'REIMPORT_EXCEL', 'target=' + Target);
  Result := ApiBootstrap;
end;

procedure TDocumentosIgrejaService.CarregarCaminhosConfigurados;
var
  RawJson: string;
  J: TDocJsonVal;
  Cfg: TDocIgrejaPathsConfig;
begin
  FillChar(Cfg, SizeOf(Cfg), 0);
  RawJson := LerConfigJson('FILE_PATHS', '');
  if RawJson <> '' then
  begin
    J := ParseDocJson(RawJson);
    try
      if (J <> nil) and (J.Kind = djkObject) then
      begin
        Cfg.PastaBase        := Trim(J.GetStr('pastaBase'));
        Cfg.CaminhoPasses    := Trim(J.GetStr('passes'));
        Cfg.CaminhoDiaconos  := Trim(J.GetStr('diaconos'));
        Cfg.CaminhoEnvMatriz := Trim(J.GetStr('envMatriz'));
        Cfg.CaminhoEnvBase   := Trim(J.GetStr('envBase'));
        Cfg.PastaBackups     := Trim(J.GetStr('pastaBackups'));
      end;
    finally
      J.Free;
    end;
  end;
  DefinirCaminhosDocumentosIgreja(Cfg);
end;

function TDocumentosIgrejaService.SerializarCaminhosJson(const ACfg: TDocIgrejaPathsConfig;
  AIncluirStatus: Boolean): string;
var
  Def: TDocIgrejaPathsConfig;
  EffBase, EffPasses, EffDiac, EffEnvM, EffEnvB, EffBkp: string;
  StBase, StPasses, StDiac, StEnvM, StEnvB: Boolean;
begin
  Def := ObterCaminhosDocumentosIgrejaPadrao;
  if Trim(ACfg.PastaBase) <> '' then EffBase := IncludeTrailingPathDelimiter(Trim(ACfg.PastaBase)) else EffBase := Def.PastaBase;
  if Trim(ACfg.CaminhoPasses) <> '' then EffPasses := Trim(ACfg.CaminhoPasses) else EffPasses := EffBase + 'Tabela de Passes.xlsx';
  if Trim(ACfg.CaminhoDiaconos) <> '' then EffDiac := Trim(ACfg.CaminhoDiaconos) else EffDiac := EffBase + 'TABELA DIACONOS OFICIAL.xls';
  if Trim(ACfg.CaminhoEnvMatriz) <> '' then EffEnvM := Trim(ACfg.CaminhoEnvMatriz) else EffEnvM := EffBase + 'Envelopes 2026\Envelopes 2026.xlsx';
  if Trim(ACfg.CaminhoEnvBase) <> '' then EffEnvB := Trim(ACfg.CaminhoEnvBase) else EffEnvB := EffBase + 'Envelopes 2026\Envelopes 2026 - Base para imprimir.xlsx';
  if Trim(ACfg.PastaBackups) <> '' then EffBkp := IncludeTrailingPathDelimiter(Trim(ACfg.PastaBackups)) else EffBkp := Def.PastaBackups;

  Result :=
    '{"configured":{' +
      '"pastaBase":"' + DocJsonEscape(ACfg.PastaBase) + '",' +
      '"passes":"' + DocJsonEscape(ACfg.CaminhoPasses) + '",' +
      '"diaconos":"' + DocJsonEscape(ACfg.CaminhoDiaconos) + '",' +
      '"envMatriz":"' + DocJsonEscape(ACfg.CaminhoEnvMatriz) + '",' +
      '"envBase":"' + DocJsonEscape(ACfg.CaminhoEnvBase) + '",' +
      '"pastaBackups":"' + DocJsonEscape(ACfg.PastaBackups) + '"' +
    '},"effective":{' +
      '"pastaBase":"' + DocJsonEscape(EffBase) + '",' +
      '"passes":"' + DocJsonEscape(EffPasses) + '",' +
      '"diaconos":"' + DocJsonEscape(EffDiac) + '",' +
      '"envMatriz":"' + DocJsonEscape(EffEnvM) + '",' +
      '"envBase":"' + DocJsonEscape(EffEnvB) + '",' +
      '"pastaBackups":"' + DocJsonEscape(EffBkp) + '"' +
    '},"defaults":{' +
      '"pastaBase":"' + DocJsonEscape(Def.PastaBase) + '",' +
      '"passes":"' + DocJsonEscape(Def.CaminhoPasses) + '",' +
      '"diaconos":"' + DocJsonEscape(Def.CaminhoDiaconos) + '",' +
      '"envMatriz":"' + DocJsonEscape(Def.CaminhoEnvMatriz) + '",' +
      '"envBase":"' + DocJsonEscape(Def.CaminhoEnvBase) + '",' +
      '"pastaBackups":"' + DocJsonEscape(Def.PastaBackups) + '"' +
    '},"isNetwork":{' +
      '"pastaBase":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffBase), True)) + ',' +
      '"passes":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffPasses), True)) + ',' +
      '"diaconos":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffDiac), True)) + ',' +
      '"envMatriz":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffEnvM), True)) + ',' +
      '"envBase":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffEnvB), True)) + ',' +
      '"pastaBackups":' + LowerCase(BoolToStr(EhCaminhoRedeUNC(EffBkp), True)) +
    '}';

  if AIncluirStatus then
  begin
    StBase   := DirectoryExists(ExcludeTrailingPathDelimiter(EffBase));
    StPasses := FileExists(EffPasses);
    StDiac   := FileExists(EffDiac);
    StEnvM   := FileExists(EffEnvM);
    StEnvB   := FileExists(EffEnvB);
    Result := Result + ',"status":{' +
      '"pastaBase":' + LowerCase(BoolToStr(StBase, True)) + ',' +
      '"passes":' + LowerCase(BoolToStr(StPasses, True)) + ',' +
      '"diaconos":' + LowerCase(BoolToStr(StDiac, True)) + ',' +
      '"envMatriz":' + LowerCase(BoolToStr(StEnvM, True)) + ',' +
      '"envBase":' + LowerCase(BoolToStr(StEnvB, True)) +
    '}';
  end;
  Result := Result + '}';
end;

function TDocumentosIgrejaService.ApiPathsGet(const ABody: string; ATestLive: Boolean): string;
var
  J: TDocJsonVal;
  Cfg: TDocIgrejaPathsConfig;
begin
  CarregarCaminhosConfigurados;
  Cfg := ObterCaminhosDocumentosIgrejaAtuais;
  if ATestLive and (Trim(ABody) <> '') then
  begin
    J := ParseDocJson(ABody);
    try
      if (J <> nil) and (J.Kind = djkObject) then
      begin
        Cfg.PastaBase        := Trim(J.GetStr('pastaBase'));
        Cfg.CaminhoPasses    := Trim(J.GetStr('passes'));
        Cfg.CaminhoDiaconos  := Trim(J.GetStr('diaconos'));
        Cfg.CaminhoEnvMatriz := Trim(J.GetStr('envMatriz'));
        Cfg.CaminhoEnvBase   := Trim(J.GetStr('envBase'));
        Cfg.PastaBackups     := Trim(J.GetStr('pastaBackups'));
      end;
    finally
      J.Free;
    end;
  end;
  Result := '{"ok":true,"paths":' + SerializarCaminhosJson(Cfg, True) + '}';
end;

function TDocumentosIgrejaService.ApiPathsSave(const ABody: string): string;
var
  J: TDocJsonVal;
  Cfg: TDocIgrejaPathsConfig;
  SaveJson: string;
  DoReimport: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    if (J = nil) or (J.Kind <> djkObject) then
    begin
      Result := '{"ok":false,"error":"JSON de caminhos invalido."}';
      Exit;
    end;
    Cfg.PastaBase        := Trim(J.GetStr('pastaBase'));
    Cfg.CaminhoPasses    := Trim(J.GetStr('passes'));
    Cfg.CaminhoDiaconos  := Trim(J.GetStr('diaconos'));
    Cfg.CaminhoEnvMatriz := Trim(J.GetStr('envMatriz'));
    Cfg.CaminhoEnvBase   := Trim(J.GetStr('envBase'));
    Cfg.PastaBackups     := Trim(J.GetStr('pastaBackups'));
    DoReimport           := J.GetBool('reimport', False);
  finally
    J.Free;
  end;

  DefinirCaminhosDocumentosIgreja(Cfg);
  Cfg := ObterCaminhosDocumentosIgrejaAtuais;

  SaveJson :=
    '{"pastaBase":"' + DocJsonEscape(Cfg.PastaBase) + '",' +
    '"passes":"' + DocJsonEscape(Cfg.CaminhoPasses) + '",' +
    '"diaconos":"' + DocJsonEscape(Cfg.CaminhoDiaconos) + '",' +
    '"envMatriz":"' + DocJsonEscape(Cfg.CaminhoEnvMatriz) + '",' +
    '"envBase":"' + DocJsonEscape(Cfg.CaminhoEnvBase) + '",' +
    '"pastaBackups":"' + DocJsonEscape(Cfg.PastaBackups) + '"}';

  GravarConfigJson('FILE_PATHS', SaveJson);
  dmDados.GravarLogSistema('DOCUMENTOS_IGREJA', 'CONFIG_CAMINHOS',
    'Base=' + Cfg.PastaBase + ' | Diaconos=' + Cfg.CaminhoDiaconos + ' | Passes=' + Cfg.CaminhoPasses);

  if DoReimport then
  begin
    ImportarPassesParaBanco(True);
    ImportarDiaconosParaBanco(True);
    ImportarEnvelopesParaBanco(True);
    Result := ApiBootstrap;
  end
  else
    Result := '{"ok":true,"paths":' + SerializarCaminhosJson(Cfg, True) + '}';
end;

function BrowseFolderCallbackProc(Wnd: HWND; uMsg: UINT; lParam, lpData: LPARAM): Integer; stdcall;
begin
  if (uMsg = BFFM_INITIALIZED) and (lpData <> 0) then
    SendMessage(Wnd, BFFM_SETSELECTION, 1, lpData);
  Result := 0;
end;

function SelecionarPastaWindows(AOwnerWnd: HWND; const ATitulo, AInicial: string; out APasta: string): Boolean;
var
  BI: TBrowseInfo;
  Pidl: PItemIDList;
  Buf: array[0..MAX_PATH] of Char;
  Malloc: IMalloc;
  InitDir: string;
begin
  Result := False;
  APasta := '';
  InitDir := ExcludeTrailingPathDelimiter(Trim(AInicial));
  FillChar(BI, SizeOf(BI), 0);
  BI.hwndOwner := AOwnerWnd;
  BI.lpszTitle := PChar(ATitulo);
  BI.ulFlags := BIF_RETURNONLYFSDIRS or $0040; // BIF_NEWDIALOGSTYLE
  if (InitDir <> '') and DirectoryExists(InitDir) then
  begin
    BI.lpfn := @BrowseFolderCallbackProc;
    BI.lParam := LPARAM(PChar(InitDir));
  end;
  Pidl := SHBrowseForFolder(BI);
  if Pidl <> nil then
  begin
    try
      if SHGetPathFromIDList(Pidl, Buf) then
      begin
        APasta := StrPas(Buf);
        Result := (APasta <> '');
      end;
    finally
      if Succeeded(SHGetMalloc(Malloc)) and (Malloc <> nil) then
        Malloc.Free(Pidl);
    end;
  end;
end;

function TDocumentosIgrejaService.ApiPathsBrowse(const ABody: string): string;
var
  J: TDocJsonVal;
  Kind, CurPath, InitDir, SelPath, Titulo, Filtro: string;
  Dlg: TOpenDialog;
  OwnerWnd: HWND;
begin
  Kind := '';
  CurPath := '';
  J := ParseDocJson(ABody);
  try
    if (J <> nil) and (J.Kind = djkObject) then
    begin
      Kind := LowerCase(Trim(J.GetStr('kind')));
      CurPath := Trim(J.GetStr('currentPath'));
    end;
  finally
    J.Free;
  end;

  OwnerWnd := Application.Handle;
  if (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
  begin
    OwnerWnd := Application.MainForm.Handle;
    SetForegroundWindow(OwnerWnd);
  end;

  if (Kind = 'pastabase') or (Kind = 'pastabackups') then
  begin
    if Kind = 'pastabackups' then
      Titulo := 'Selecione a pasta para Backups autom'#225'ticos (local ou rede)'
    else
      Titulo := 'Selecione a pasta raiz de Documentos da Igreja (local ou rede \\NAS...)';
    if CurPath = '' then
    begin
      if Kind = 'pastabackups' then CurPath := ObterPastaBackupsDocumentosIgreja
      else CurPath := ObterPastaDocumentosIgreja;
    end;
    if SelecionarPastaWindows(OwnerWnd, Titulo, CurPath, SelPath) then
      Result := '{"ok":true,"cancelled":false,"path":"' + DocJsonEscape(SelPath) + '"}'
    else
      Result := '{"ok":true,"cancelled":true,"path":""}';
    Exit;
  end;

  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Options := [ofHideReadOnly, ofPathMustExist, ofFileMustExist, ofEnableSizing];
    if Kind = 'passes' then
    begin
      Titulo := 'Selecionar Planilha - Tabela de Passes';
      Filtro := 'Planilhas Excel (*.xlsx;*.xls)|*.xlsx;*.xls|Todos os arquivos (*.*)|*.*';
      if CurPath = '' then CurPath := ObterCaminhoExcelPasses;
    end
    else if Kind = 'diaconos' then
    begin
      Titulo := 'Selecionar Planilha - Tabela de Di'#225'conos';
      Filtro := 'Planilhas Excel (*.xls;*.xlsx)|*.xls;*.xlsx|Todos os arquivos (*.*)|*.*';
      if CurPath = '' then CurPath := ObterCaminhoExcelDiaconos;
    end
    else if Kind = 'envmatriz' then
    begin
      Titulo := 'Selecionar Planilha - Envelopes Matriz (Envelopes 2026.xlsx)';
      Filtro := 'Planilhas Excel (*.xlsx;*.xls)|*.xlsx;*.xls|Todos os arquivos (*.*)|*.*';
      if CurPath = '' then CurPath := ObterCaminhoExcelEnvelopesMatriz;
    end
    else
    begin
      Titulo := 'Selecionar Planilha - Envelopes Base para Imprimir';
      Filtro := 'Planilhas Excel (*.xlsx;*.xls)|*.xlsx;*.xls|Todos os arquivos (*.*)|*.*';
      if CurPath = '' then CurPath := ObterCaminhoExcelEnvelopesBase;
    end;

    Dlg.Title := Titulo;
    Dlg.Filter := Filtro;
    InitDir := ExtractFilePath(CurPath);
    if (InitDir <> '') and DirectoryExists(ExcludeTrailingPathDelimiter(InitDir)) then
      Dlg.InitialDir := ExcludeTrailingPathDelimiter(InitDir);
    if FileExists(CurPath) then
      Dlg.FileName := ExtractFileName(CurPath);

    if Dlg.Execute then
      Result := '{"ok":true,"cancelled":false,"path":"' + DocJsonEscape(Dlg.FileName) + '"}'
    else
      Result := '{"ok":true,"cancelled":true,"path":""}';
  finally
    Dlg.Free;
  end;
end;

function TDocumentosIgrejaService.ApiOpenFolder(const ABody: string): string;
var
  J: TDocJsonVal;
  Target, CustomPath, Pasta: string;
begin
  Target := 'base';
  CustomPath := '';
  if Trim(ABody) <> '' then
  begin
    J := ParseDocJson(ABody);
    try
      if (J <> nil) and (J.Kind = djkObject) then
      begin
        Target := LowerCase(Trim(J.GetStr('target', 'base')));
        CustomPath := Trim(J.GetStr('path'));
      end;
    finally
      J.Free;
    end;
  end;

  if CustomPath <> '' then
  begin
    if DirectoryExists(ExcludeTrailingPathDelimiter(CustomPath)) then
      Pasta := CustomPath
    else
      Pasta := ExtractFilePath(CustomPath);
  end
  else if Target = 'passes' then
    Pasta := ExtractFilePath(ObterCaminhoExcelPasses)
  else if Target = 'diaconos' then
    Pasta := ExtractFilePath(ObterCaminhoExcelDiaconos)
  else if Target = 'envelopes' then
    Pasta := ExtractFilePath(ObterCaminhoExcelEnvelopesMatriz)
  else if Target = 'backups' then
    Pasta := ObterPastaBackupsDocumentosIgreja
  else
    Pasta := ObterPastaDocumentosIgreja;

  if (Pasta = '') then
    Pasta := ObterPastaDocumentosIgreja;
  if (not EhCaminhoRedeUNC(Pasta)) and (not DirectoryExists(ExcludeTrailingPathDelimiter(Pasta))) then
    ForceDirectories(Pasta);

  ShellExecute(0, 'open', PChar(Pasta), nil, nil, SW_SHOWNORMAL);
  Result := '{"ok":true,"opened":"' + DocJsonEscape(Pasta) + '"}';
end;

function TDocumentosIgrejaService.DispatchApiMainThread(const ADoc, AMethod, ABody: string;
  out AHttpStatus: Integer): string;
begin
  AHttpStatus := 200;
  if ADoc = '/api/bootstrap' then
    Result := ApiBootstrap
  else if ADoc = '/api/passes/new' then
    Result := ApiPassesNew(ABody)
  else if ADoc = '/api/passes/save' then
    Result := ApiPassesSave(ABody)
  else if ADoc = '/api/passes/delete' then
    Result := ApiPassesDelete(ABody)
  else if ADoc = '/api/diaconos/new' then
    Result := ApiDiaconosNew(ABody)
  else if ADoc = '/api/diaconos/save' then
    Result := ApiDiaconosSave(ABody)
  else if ADoc = '/api/diaconos/delete' then
    Result := ApiDiaconosDelete(ABody)
  else if ADoc = '/api/envelopes/save' then
    Result := ApiEnvelopesSave(ABody)
  else if ADoc = '/api/envelopes/delete' then
    Result := ApiEnvelopesDelete(ABody)
  else if ADoc = '/api/envelopes/bulk' then
    Result := ApiEnvelopesBulk(ABody)
  else if ADoc = '/api/envelopes/layout' then
    Result := ApiEnvelopesLayout(ABody)
  else if ADoc = '/api/envelopes/sync-excel' then
    Result := ApiEnvelopesSyncExcel
  else if ADoc = '/api/reimport-excel' then
    Result := ApiReimportExcel(ABody)
  else if ADoc = '/api/open-folder' then
    Result := ApiOpenFolder(ABody)
  else if ADoc = '/api/paths' then
    Result := ApiPathsGet(ABody, False)
  else if ADoc = '/api/paths/test' then
    Result := ApiPathsGet(ABody, True)
  else if ADoc = '/api/paths/save' then
    Result := ApiPathsSave(ABody)
  else if ADoc = '/api/paths/browse' then
    Result := ApiPathsBrowse(ABody)
  else
  begin
    AHttpStatus := 404;
    Result := '{"ok":false,"error":"Endpoint desconhecido: ' + DocJsonEscape(ADoc) + '"}';
  end;
end;

initialization

finalization
  EncerrarDocumentosIgrejaService;

end.
