unit uDestaquesCadService;

{==============================================================================
  Letras Utility - Servico Loopback Local + Firebird 2.5 (DestaquesCad Web)
  Hospeda a interface VS Code Modern 2026 com Monaco Editor offline via
  TIdHTTPServer (127.0.0.1) autenticado por token de sessao, servindo assets
  estaticos de ASSETS\monaco\ diretamente na thread HTTP e despachando operacoes
  Firebird / TXT / Lower-Third vMix / INI com seguranca na Main STA Thread.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs, Math, ShellAPI,
  IdTCPServer, IdCustomHTTPServer, IdHTTPServer, IdSocketHandle,
  IB_Components, IB_Access,
  uDocumentosIgrejaJson, uVSCodeThemeConfig;

const
  WM_DESTAQUES_API = WM_APP + 540;

type
  TDestaquesDraftSyncProc = procedure(AIdDestaque: Integer; ADirty: Boolean;
    const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string) of object;
  TDestaquesSavedProc = procedure(AIdSalvo: Integer; const ATitulo, AArquivoTxt: string) of object;
  TDestaquesCloseReqProc = procedure(AForce: Boolean) of object;

  TDestaquesCadService = class
  private
    FServer: TIdHTTPServer;
    FMsgWnd: HWND;
    FLock: TCriticalSection;
    FInstList: TList;
    FInstSeq: Integer;
    FRunning: Boolean;
    FPort: Integer;
    FToken: string;
    FOvl3Active: Boolean;

    procedure WndProc(var Msg: TMessage);
    procedure OnCommandGet(AThread: TIdPeerThread;
      ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
    function LerCorpoPost(ARequestInfo: TIdHTTPRequestInfo): string;
    function EhLocalhost(const AIP: string): Boolean;
    function ValidarToken(ARequestInfo: TIdHTTPRequestInfo): Boolean;
    function ServirArquivoMonaco(const ADocPath: string; AResponseInfo: TIdHTTPResponseInfo): Boolean;
    function CarregarHtmlUI(const AInstId: string; AInitialId: Integer): string;

    function DispatchApiMainThread(const ADoc, AMethod, AQueryInst: string;
      AQueryId: Integer; const ABody: string; out AHttpStatus: Integer): string;

    function FindInstIndex(const AInstId: string): Integer;
    function ObterIdAtualInstancia(const AInstId: string): Integer;
    procedure NotificarDraftInstancia(const AInstId: string; AIdDestaque: Integer;
      ADirty: Boolean; const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string);
    procedure NotificarSalvoInstancia(const AInstId: string; AIdSalvo: Integer;
      const ATitulo, AArquivoTxt: string);
    procedure NotificarFecharInstancia(const AInstId: string; AForce: Boolean);

    function SerializarDestaqueJson(AIdDestaque: Integer; AIsNew: Boolean;
      const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string): string;
    function CarregarDestaqueJsonDoBanco(AIdDestaque: Integer; out AOutTit, AOutPreg, AOutDataIso,
      AOutDesc, AOutArq: string; out AFound: Boolean): string;
    function SerializarRecentesDoBanco: string;
    function SerializarSnippetsDoBanco: string;
    function SerializarSettingsObj(const ACfg: TVSCodeSettings): string;

    function ApiBootstrap(const AInstId: string; ARequestedId: Integer): string;
    function ApiDestaqueLoad(const ABody: string): string;
    function ApiDestaqueNew(const ABody: string): string;
    function ApiDestaqueDraft(const ABody: string): string;
    function ApiDestaqueSave(const ABody: string): string;
    function ApiSnippetsList: string;
    function ApiSnippetsSave(const ABody: string): string;
    function ApiSnippetsDelete(const ABody: string): string;
    function ApiSettingsSave(const ABody: string): string;
    function ApiSettingsReset: string;
    function ApiLowerThird(const ABody: string): string;
    function ApiOpenFolder(const ABody: string): string;
    function ApiOpenTxt(const ABody: string): string;
    function ApiTabClose(const ABody: string): string;
  public
    constructor Create;
    destructor Destroy; override;

    function Iniciar(out AErro: string): Boolean;
    procedure Parar;
    function ObterUrlInicial(const AInstId: string; AIdDestaque: Integer): string;
    function MonacoDisponivel: Boolean;
    function ObterPastaMonaco: string;
    function ObterPastaDestaques: string;

    function RegistrarInstancia(AIdDestaque: Integer;
      AOnDraftSync: TDestaquesDraftSyncProc;
      AOnSaved: TDestaquesSavedProc;
      AOnCloseReq: TDestaquesCloseReqProc): string;
    procedure AtualizarIdInstancia(const AInstId: string; AIdDestaque: Integer);
    procedure RemoverInstancia(const AInstId: string);

    function SalvarDestaqueNoBanco(var AIdDestaque: Integer;
      const ATitulo, APregador, ADataIso, ADescricao: string;
      const AInstId: string; out ANomeArquivoTXT, AErro: string): Boolean;
    function PrecarregarDraftDoBanco(AIdDestaque: Integer;
      out ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string): Boolean;

    property Running: Boolean read FRunning;
    property Port: Integer read FPort;
    property Token: string read FToken;
    property Ovl3Active: Boolean read FOvl3Active;
  end;

function DestaquesCadService: TDestaquesCadService;
function DestaquesCadServiceAtivo: Boolean;
procedure EncerrarDestaquesCadService;

implementation

uses
  Forms, udmDados, uHistoricoCultoService, uVMixContracts, uGtTitler, uProjectionManager;

{$R DestaquesCadUI.res}

type
  PDestApiCall = ^TDestApiCall;
  TDestApiCall = record
    Doc: string;
    Method: string;
    QueryInst: string;
    QueryId: Integer;
    Body: string;
    HttpStatus: Integer;
    RespJson: string;
    DoneEvent: THandle;
  end;

  PDestInstRec = ^TDestInstRec;
  TDestInstRec = record
    InstId: string;
    IdDestaque: Integer;
    OnDraftSync: TDestaquesDraftSyncProc;
    OnSaved: TDestaquesSavedProc;
    OnCloseReq: TDestaquesCloseReqProc;
  end;

var
  G_DestSvc: TDestaquesCadService = nil;
  G_DestFinalized: Boolean = False;

function DestaquesCadServiceAtivo: Boolean;
begin
  Result := (G_DestSvc <> nil) and (not G_DestFinalized);
end;

function DestaquesCadService: TDestaquesCadService;
begin
  if G_DestSvc = nil then
    G_DestSvc := TDestaquesCadService.Create;
  Result := G_DestSvc;
end;

procedure EncerrarDestaquesCadService;
begin
  G_DestFinalized := True;
  if G_DestSvc <> nil then
  begin
    try
      G_DestSvc.Parar;
    except
    end;
    FreeAndNil(G_DestSvc);
  end;
end;

function GerarTokenDest: string;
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

function LerHeaderDestCI(AReq: TIdHTTPRequestInfo; const AName: string): string;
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

function MimeTypeParaExt(const AExt: string): string;
var
  E: string;
begin
  E := LowerCase(AExt);
  if (E = '.js') or (E = '.mjs') then Result := 'application/javascript; charset=utf-8'
  else if E = '.css' then Result := 'text/css; charset=utf-8'
  else if E = '.json' then Result := 'application/json; charset=utf-8'
  else if E = '.ttf' then Result := 'font/ttf'
  else if E = '.woff' then Result := 'font/woff'
  else if E = '.woff2' then Result := 'font/woff2'
  else if E = '.svg' then Result := 'image/svg+xml'
  else if E = '.png' then Result := 'image/png'
  else if E = '.html' then Result := 'text/html; charset=utf-8'
  else Result := 'application/octet-stream';
end;

function ParseIsoDateSafe(const AIso: string; ADefault: TDateTime): TDateTime;
var
  Y, M, D: Integer;
begin
  Result := ADefault;
  if Length(Trim(AIso)) < 10 then Exit;
  Y := StrToIntDef(Copy(Trim(AIso), 1, 4), 0);
  M := StrToIntDef(Copy(Trim(AIso), 6, 2), 0);
  D := StrToIntDef(Copy(Trim(AIso), 9, 2), 0);
  if (Y >= 1990) and (Y <= 2100) and (M >= 1) and (M <= 12) and (D >= 1) and (D <= 31) then
  try
    Result := EncodeDate(Y, M, D);
  except
    Result := ADefault;
  end;
end;

function RemoverEspacosFinaisTexto(const S: string): string;
var
  SL: TStringList;
  I: Integer;
begin
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  SL := TStringList.Create;
  try
    SL.Text := AdjustLineBreaks(S);
    for I := 0 to SL.Count - 1 do
      SL[I] := TrimRight(SL[I]);
    Result := SL.Text;
    if (Length(Result) >= 2) and (Copy(Result, Length(Result) - 1, 2) = #13#10) then
      Delete(Result, Length(Result) - 1, 2);
  finally
    SL.Free;
  end;
end;

function BoolJson(B: Boolean): string;
begin
  if B then Result := 'true' else Result := 'false';
end;

{ TDestaquesCadService }

constructor TDestaquesCadService.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FInstList := TList.Create;
  FInstSeq := 0;
  FMsgWnd := Classes.AllocateHWnd(WndProc);
  FToken := GerarTokenDest;
  FRunning := False;
  FPort := 18111;
  FOvl3Active := False;

  FServer := TIdHTTPServer.Create(nil);
  FServer.KeepAlive := True;
  FServer.SessionState := False;
  FServer.AutoStartSession := False;
  FServer.SessionTimeOut := 0;
  FServer.TerminateWaitTime := 1000;
  FServer.OnCommandGet := OnCommandGet;
end;

destructor TDestaquesCadService.Destroy;
var
  I: Integer;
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
  if FInstList <> nil then
  begin
    for I := 0 to FInstList.Count - 1 do
      Dispose(PDestInstRec(FInstList[I]));
    FreeAndNil(FInstList);
  end;
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TDestaquesCadService.Iniciar(out AErro: string): Boolean;
var
  TryPort: Integer;
  Binding: TIdSocketHandle;
begin
  Result := True;
  AErro := '';
  if FRunning and FServer.Active then Exit;

  Result := False;
  for TryPort := 18111 to 18135 do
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

procedure TDestaquesCadService.Parar;
begin
  FRunning := False;
  if FServer <> nil then
  try
    FServer.Active := False;
  except
  end;
end;

function TDestaquesCadService.ObterUrlInicial(const AInstId: string; AIdDestaque: Integer): string;
begin
  Result := Format('http://127.0.0.1:%d/?token=%s&inst=%s&id=%d',
    [FPort, FToken, AInstId, AIdDestaque]);
end;

function TDestaquesCadService.ObterPastaMonaco: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'ASSETS\monaco');
end;

function TDestaquesCadService.MonacoDisponivel: Boolean;
begin
  Result := FileExists(ObterPastaMonaco + 'vs\loader.js') and
            FileExists(ObterPastaMonaco + 'vs\editor\editor.main.js');
end;

function TDestaquesCadService.ObterPastaDestaques: string;
begin
  Result := Trim(udmDados.G_CaminhoDestaques);
  if Result = '' then
    Result := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';
  Result := IncludeTrailingPathDelimiter(Result);
end;

function TDestaquesCadService.FindInstIndex(const AInstId: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to FInstList.Count - 1 do
    if SameText(PDestInstRec(FInstList[I])^.InstId, AInstId) then
    begin
      Result := I;
      Exit;
    end;
end;

function TDestaquesCadService.RegistrarInstancia(AIdDestaque: Integer;
  AOnDraftSync: TDestaquesDraftSyncProc;
  AOnSaved: TDestaquesSavedProc;
  AOnCloseReq: TDestaquesCloseReqProc): string;
var
  R: PDestInstRec;
begin
  FLock.Enter;
  try
    Inc(FInstSeq);
    Result := 'inst_' + IntToStr(FInstSeq);
    New(R);
    R^.InstId := Result;
    R^.IdDestaque := AIdDestaque;
    R^.OnDraftSync := AOnDraftSync;
    R^.OnSaved := AOnSaved;
    R^.OnCloseReq := AOnCloseReq;
    FInstList.Add(R);
  finally
    FLock.Leave;
  end;
end;

procedure TDestaquesCadService.AtualizarIdInstancia(const AInstId: string; AIdDestaque: Integer);
var
  Idx: Integer;
begin
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
      PDestInstRec(FInstList[Idx])^.IdDestaque := AIdDestaque;
  finally
    FLock.Leave;
  end;
end;

procedure TDestaquesCadService.RemoverInstancia(const AInstId: string);
var
  Idx: Integer;
begin
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
    begin
      Dispose(PDestInstRec(FInstList[Idx]));
      FInstList.Delete(Idx);
    end;
  finally
    FLock.Leave;
  end;
end;

function TDestaquesCadService.ObterIdAtualInstancia(const AInstId: string): Integer;
var
  Idx: Integer;
begin
  Result := 0;
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
      Result := PDestInstRec(FInstList[Idx])^.IdDestaque;
  finally
    FLock.Leave;
  end;
end;

procedure TDestaquesCadService.NotificarDraftInstancia(const AInstId: string;
  AIdDestaque: Integer; ADirty: Boolean;
  const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string);
var
  Idx: Integer;
  CB: TDestaquesDraftSyncProc;
begin
  CB := nil;
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
    begin
      PDestInstRec(FInstList[Idx])^.IdDestaque := AIdDestaque;
      CB := PDestInstRec(FInstList[Idx])^.OnDraftSync;
    end;
  finally
    FLock.Leave;
  end;
  if Assigned(CB) then
    CB(AIdDestaque, ADirty, ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt);
end;

procedure TDestaquesCadService.NotificarSalvoInstancia(const AInstId: string;
  AIdSalvo: Integer; const ATitulo, AArquivoTxt: string);
var
  Idx: Integer;
  CB: TDestaquesSavedProc;
begin
  CB := nil;
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
    begin
      PDestInstRec(FInstList[Idx])^.IdDestaque := AIdSalvo;
      CB := PDestInstRec(FInstList[Idx])^.OnSaved;
    end;
  finally
    FLock.Leave;
  end;
  if Assigned(CB) then
    CB(AIdSalvo, ATitulo, AArquivoTxt);
end;

procedure TDestaquesCadService.NotificarFecharInstancia(const AInstId: string; AForce: Boolean);
var
  Idx: Integer;
  CB: TDestaquesCloseReqProc;
begin
  CB := nil;
  FLock.Enter;
  try
    Idx := FindInstIndex(AInstId);
    if Idx >= 0 then
      CB := PDestInstRec(FInstList[Idx])^.OnCloseReq;
  finally
    FLock.Leave;
  end;
  if Assigned(CB) then
    CB(AForce);
end;

function TDestaquesCadService.EhLocalhost(const AIP: string): Boolean;
var
  S: string;
begin
  S := Trim(AIP);
  Result := (S = '127.0.0.1') or (S = '::1') or (S = '::ffff:127.0.0.1');
end;

function TDestaquesCadService.ValidarToken(ARequestInfo: TIdHTTPRequestInfo): Boolean;
var
  T: string;
begin
  Result := False;
  if not EhLocalhost(ARequestInfo.RemoteIP) then Exit;
  T := LerHeaderDestCI(ARequestInfo, 'X-Dest-Token');
  if T = '' then
    T := Trim(ARequestInfo.Params.Values['token']);
  Result := (T <> '') and (T = FToken);
end;

function TDestaquesCadService.LerCorpoPost(ARequestInfo: TIdHTTPRequestInfo): string;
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

function TDestaquesCadService.ServirArquivoMonaco(const ADocPath: string;
  AResponseInfo: TIdHTTPResponseInfo): Boolean;
var
  RelPath, BaseDir, FullPath: string;
begin
  Result := False;
  if Pos('/monaco/', LowerCase(ADocPath)) <> 1 then Exit;

  RelPath := Copy(ADocPath, 9, MaxInt);
  if (RelPath = '') or (Pos('..', RelPath) > 0) or (Pos(':', RelPath) > 0) or
     (Pos(#0, RelPath) > 0) or (Pos('\', RelPath) > 0) then
    Exit;

  RelPath := StringReplace(RelPath, '/', '\', [rfReplaceAll]);
  BaseDir := ObterPastaMonaco;
  FullPath := ExpandFileName(BaseDir + RelPath);

  if Pos(AnsiUpperCase(BaseDir), AnsiUpperCase(FullPath)) <> 1 then
    Exit;

  if not FileExists(FullPath) then
    Exit;

  AResponseInfo.ResponseNo := 200;
  AResponseInfo.CustomHeaders.Add('Cache-Control: public, max-age=86400');
  AResponseInfo.ContentType := MimeTypeParaExt(ExtractFileExt(FullPath));
  AResponseInfo.ContentStream := TFileStream.Create(FullPath, fmOpenRead or fmShareDenyNone);
  AResponseInfo.FreeContentStream := True;
  Result := True;
end;

function TDestaquesCadService.CarregarHtmlUI(const AInstId: string; AInitialId: Integer): string;
var
  RS: TResourceStream;
  FS: TFileStream;
  DevFile: string;
begin
  Result := '';
  try
    if FindResource(HInstance, 'DESTAQUES_CAD_UI', RT_RCDATA) <> 0 then
    begin
      RS := TResourceStream.Create(HInstance, 'DESTAQUES_CAD_UI', RT_RCDATA);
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
    DevFile := ExtractFilePath(ParamStr(0)) + 'ui_destaques_cad.html';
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
    Result := '<html><body style="background:#191A1B;color:#E5E7EB;font-family:Segoe UI;padding:30px"><h2>Recurso UI de DestaquesCad n&atilde;o encontrado.</h2></body></html>'
  else
  begin
    Result := StringReplace(Result, '__DEST_SESSION_TOKEN__', FToken, [rfReplaceAll]);
    Result := StringReplace(Result, '__DEST_INST_ID__', AInstId, [rfReplaceAll]);
    Result := StringReplace(Result, '__DEST_INITIAL_ID__', IntToStr(AInitialId), [rfReplaceAll]);
    Result := StringReplace(Result, '__DEST_MONACO_OK__', BoolJson(MonacoDisponivel), [rfReplaceAll]);
  end;
end;

procedure TDestaquesCadService.WndProc(var Msg: TMessage);
var
  CallPtr: PDestApiCall;
begin
  if Msg.Msg = WM_DESTAQUES_API then
  begin
    CallPtr := PDestApiCall(Msg.LParam);
    if CallPtr <> nil then
    begin
      try
        try
          CallPtr^.RespJson := DispatchApiMainThread(
            CallPtr^.Doc, CallPtr^.Method, CallPtr^.QueryInst,
            CallPtr^.QueryId, CallPtr^.Body, CallPtr^.HttpStatus);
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

procedure TDestaquesCadService.OnCommandGet(AThread: TIdPeerThread;
  ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
var
  DocRaw, DocLow, InstParam: string;
  IdParam: Integer;
  CallRec: TDestApiCall;
begin
  if (not FRunning) or G_DestFinalized then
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

  DocRaw := Trim(ARequestInfo.Document);
  DocLow := LowerCase(DocRaw);

  if DocLow = '/favicon.ico' then
  begin
    AResponseInfo.ResponseNo := 204;
    AResponseInfo.ContentText := '';
    Exit;
  end;

  { Assets estaticos do Monaco Editor servidos diretamente na thread HTTP (alta performance) }
  if Pos('/monaco/', DocLow) = 1 then
  begin
    if not ServirArquivoMonaco(DocRaw, AResponseInfo) then
    begin
      AResponseInfo.ResponseNo := 404;
      AResponseInfo.ContentText := 'Monaco asset not found';
    end;
    Exit;
  end;

  AResponseInfo.CustomHeaders.Add('Cache-Control: no-store');

  if (DocLow = '') or (DocLow = '/') or (DocLow = '/index.html') then
  begin
    if not ValidarToken(ARequestInfo) then
    begin
      AResponseInfo.ResponseNo := 403;
      AResponseInfo.ContentText := 'Token de sessao invalido.';
      Exit;
    end;
    InstParam := Trim(ARequestInfo.Params.Values['inst']);
    IdParam := StrToIntDef(Trim(ARequestInfo.Params.Values['id']), 0);
    AResponseInfo.ContentType := 'text/html; charset=utf-8';
    AResponseInfo.ContentText := CarregarHtmlUI(InstParam, IdParam);
    Exit;
  end;

  if Pos('/api/', DocLow) = 1 then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    if not ValidarToken(ARequestInfo) then
    begin
      AResponseInfo.ResponseNo := 403;
      AResponseInfo.ContentText := '{"ok":false,"error":"Token de sessao invalido."}';
      Exit;
    end;

    CallRec.Doc := DocLow;
    CallRec.Method := UpperCase(Trim(ARequestInfo.Command));
    CallRec.QueryInst := Trim(ARequestInfo.Params.Values['inst']);
    CallRec.QueryId := StrToIntDef(Trim(ARequestInfo.Params.Values['id']), -1);
    CallRec.Body := LerCorpoPost(ARequestInfo);
    CallRec.HttpStatus := 200;
    CallRec.RespJson := '{"ok":false,"error":"Sem resposta do servico."}';
    CallRec.DoneEvent := CreateEvent(nil, True, False, nil);
    try
      if PostMessage(FMsgWnd, WM_DESTAQUES_API, 0, LPARAM(@CallRec)) then
      begin
        if WaitForSingleObject(CallRec.DoneEvent, 60000) <> WAIT_OBJECT_0 then
        begin
          CallRec.HttpStatus := 504;
          CallRec.RespJson := '{"ok":false,"error":"Tempo limite excedido aguardando servico Firebird."}';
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
  MAIN THREAD FIREBIRD + SETTINGS + PROJECTION DISPATCHER
  ============================================================================ }

function TDestaquesCadService.SerializarDestaqueJson(AIdDestaque: Integer; AIsNew: Boolean;
  const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string): string;
var
  Buf: TStringStream;
begin
  Buf := TStringStream.Create('');
  try
    Buf.WriteString('{');
    Buf.WriteString('"id":' + IntToStr(AIdDestaque) + ',');
    Buf.WriteString('"isNew":' + BoolJson(AIsNew) + ',');
    Buf.WriteString('"titulo":"' + DocJsonEscape(ATitulo) + '",');
    Buf.WriteString('"pregador":"' + DocJsonEscape(APregador) + '",');
    Buf.WriteString('"dataCulto":"' + DocJsonEscape(ADataIso) + '",');
    Buf.WriteString('"descricao":"' + DocJsonEscape(ADescricao) + '",');
    Buf.WriteString('"arquivoTxt":"' + DocJsonEscape(AArquivoTxt) + '"');
    Buf.WriteString('}');
    Result := Buf.DataString;
  finally
    Buf.Free;
  end;
end;

function TDestaquesCadService.PrecarregarDraftDoBanco(AIdDestaque: Integer;
  out ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string): Boolean;
begin
  CarregarDestaqueJsonDoBanco(AIdDestaque, ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt, Result);
end;

function TDestaquesCadService.CarregarDestaqueJsonDoBanco(AIdDestaque: Integer;
  out AOutTit, AOutPreg, AOutDataIso, AOutDesc, AOutArq: string; out AFound: Boolean): string;
var
  Q: TIB_Query;
  Dt: TDateTime;
begin
  AFound := False;
  AOutTit := FormatDateTime('dddd dd.mm.yyyy', Now);
  AOutPreg := '';
  AOutDataIso := FormatDateTime('yyyy-mm-dd', Date);
  AOutDesc := '';
  AOutArq := '';

  if (AIdDestaque > 0) and (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text :=
        'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, ARQUIVO_TXT ' +
        'FROM DESTAQUES WHERE ID_DESTAQUE = :P_ID';
      Q.ParamByName('P_ID').AsInteger := AIdDestaque;
      Q.Open;
      if not Q.IsEmpty then
      begin
        AFound := True;
        AOutTit := Q.FieldByName('TITULO').AsString;
        AOutPreg := Q.FieldByName('PREGADOR').AsString;
        AOutDesc := AdjustLineBreaks(Q.FieldByName('DESCRICAO').AsString);
        AOutArq := Trim(Q.FieldByName('ARQUIVO_TXT').AsString);
        if Q.FieldByName('DATA_CULTO').IsNull then
          Dt := Date
        else
          Dt := Q.FieldByName('DATA_CULTO').AsDateTime;
        AOutDataIso := FormatDateTime('yyyy-mm-dd', Dt);
      end;
      Q.Close;
    finally
      Q.Free;
    end;
  end;

  if AFound then
    Result := SerializarDestaqueJson(AIdDestaque, False, AOutTit, AOutPreg, AOutDataIso, AOutDesc, AOutArq)
  else
    Result := SerializarDestaqueJson(0, True, AOutTit, AOutPreg, AOutDataIso, AOutDesc, AOutArq);
end;

function TDestaquesCadService.SerializarRecentesDoBanco: string;
var
  Q: TIB_Query;
  Buf: TStringStream;
  First: Boolean;
  DataIso: string;
begin
  Result := '[]';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  Buf := TStringStream.Create('');
  dmDados.criaQuery(Q);
  try
    Buf.WriteString('[');
    Q.SQL.Text :=
      'SELECT FIRST 40 ID_DESTAQUE, TITULO, PREGADOR, DATA_CULTO, ARQUIVO_TXT ' +
      'FROM DESTAQUES ORDER BY ID_DESTAQUE DESC';
    Q.Open;
    First := True;
    while not Q.Eof do
    begin
      if not First then Buf.WriteString(',');
      First := False;
      if Q.FieldByName('DATA_CULTO').IsNull then
        DataIso := ''
      else
        DataIso := FormatDateTime('yyyy-mm-dd', Q.FieldByName('DATA_CULTO').AsDateTime);

      Buf.WriteString('{');
      Buf.WriteString('"id":' + IntToStr(Q.FieldByName('ID_DESTAQUE').AsInteger) + ',');
      Buf.WriteString('"titulo":"' + DocJsonEscape(Trim(Q.FieldByName('TITULO').AsString)) + '",');
      Buf.WriteString('"pregador":"' + DocJsonEscape(Trim(Q.FieldByName('PREGADOR').AsString)) + '",');
      Buf.WriteString('"dataCulto":"' + DocJsonEscape(DataIso) + '",');
      Buf.WriteString('"arquivoTxt":"' + DocJsonEscape(Trim(Q.FieldByName('ARQUIVO_TXT').AsString)) + '"');
      Buf.WriteString('}');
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

function TDestaquesCadService.SerializarSnippetsDoBanco: string;
var
  Q: TIB_Query;
  Buf: TStringStream;
  First: Boolean;
begin
  Result := '[]';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  Buf := TStringStream.Create('');
  dmDados.criaQuery(Q);
  try
    Buf.WriteString('[');
    Q.SQL.Text :=
      'SELECT ID_SNIPPET, TITULO, PREFIXO, CONTEUDO, DESCRICAO ' +
      'FROM SNIPPETS_CULTOS ORDER BY ID_SNIPPET';
    Q.Open;
    First := True;
    while not Q.Eof do
    begin
      if not First then Buf.WriteString(',');
      First := False;
      Buf.WriteString('{');
      Buf.WriteString('"id":' + IntToStr(Q.FieldByName('ID_SNIPPET').AsInteger) + ',');
      Buf.WriteString('"titulo":"' + DocJsonEscape(Trim(Q.FieldByName('TITULO').AsString)) + '",');
      Buf.WriteString('"prefixo":"' + DocJsonEscape(Trim(Q.FieldByName('PREFIXO').AsString)) + '",');
      Buf.WriteString('"conteudo":"' + DocJsonEscape(AdjustLineBreaks(Q.FieldByName('CONTEUDO').AsString)) + '",');
      Buf.WriteString('"descricao":"' + DocJsonEscape(Trim(Q.FieldByName('DESCRICAO').AsString)) + '"');
      Buf.WriteString('}');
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

function TDestaquesCadService.SerializarSettingsObj(const ACfg: TVSCodeSettings): string;
var
  ThemeIdStr, LineNumStr, WsStr, MinAutoStr, MinSizeStr, CurStr, AutoSaveStr: string;
begin
  case ACfg.ColorTheme of
    vct2026Dark:    ThemeIdStr := '2026dark';
    vctDarkModern:  ThemeIdStr := 'darkmodern';
    vctLightModern: ThemeIdStr := 'lightmodern';
    vctMonokai:     ThemeIdStr := 'monokai';
  else
    ThemeIdStr := 'dracula';
  end;

  case ACfg.LineNumbers of
    vlnRelative: LineNumStr := 'relative';
    vlnOff:      LineNumStr := 'off';
  else
    LineNumStr := 'on';
  end;

  case ACfg.RenderWhitespace of
    vwsBoundary: WsStr := 'boundary';
    vwsAll:      WsStr := 'all';
  else
    WsStr := 'none';
  end;

  if ACfg.MinimapAutohide = vmaNone then MinAutoStr := 'none' else MinAutoStr := 'mouseover';
  if ACfg.MinimapSize = vmsProportional then MinSizeStr := 'proportional' else MinSizeStr := 'fill';

  case ACfg.CursorStyle of
    vcsBlock:     CurStr := 'block';
    vcsUnderline: CurStr := 'underline';
  else
    CurStr := 'line';
  end;

  if ACfg.AutoSave = vasOff then AutoSaveStr := 'off' else AutoSaveStr := 'afterDelay';

  Result := '{' +
    '"colorTheme":"' + ThemeIdStr + '",' +
    '"activityBarVisible":' + BoolJson(ACfg.ActivityBarVisible) + ',' +
    '"sideBarVisible":' + BoolJson(ACfg.SideBarVisible) + ',' +
    '"sideBarWidth":' + IntToStr(ACfg.SideBarWidth) + ',' +
    '"statusBarVisible":' + BoolJson(ACfg.StatusBarVisible) + ',' +
    '"breadcrumbsEnabled":' + BoolJson(ACfg.BreadcrumbsEnabled) + ',' +
    '"fontFamily":"' + DocJsonEscape(ACfg.FontFamily) + '",' +
    '"fontSize":' + IntToStr(ACfg.FontSize) + ',' +
    '"lineNumbers":"' + LineNumStr + '",' +
    '"renderLineHighlight":' + BoolJson(ACfg.RenderLineHighlight) + ',' +
    '"renderWhitespace":"' + WsStr + '",' +
    '"guidesIndentation":' + BoolJson(ACfg.GuidesIndentation) + ',' +
    '"rulerColumn":' + IntToStr(ACfg.RulerColumn) + ',' +
    '"minimapEnabled":' + BoolJson(ACfg.MinimapEnabled) + ',' +
    '"minimapAutohide":"' + MinAutoStr + '",' +
    '"minimapSize":"' + MinSizeStr + '",' +
    '"tabSize":' + IntToStr(ACfg.TabSize) + ',' +
    '"insertSpaces":' + BoolJson(ACfg.InsertSpaces) + ',' +
    '"wordWrap":' + BoolJson(ACfg.WordWrap) + ',' +
    '"autoClosingBrackets":' + BoolJson(ACfg.AutoClosingBrackets) + ',' +
    '"autoClosingQuotes":' + BoolJson(ACfg.AutoClosingQuotes) + ',' +
    '"autoSurround":' + BoolJson(ACfg.AutoSurround) + ',' +
    '"autoIndent":' + BoolJson(ACfg.AutoIndent) + ',' +
    '"quickSuggestions":' + BoolJson(ACfg.QuickSuggestions) + ',' +
    '"cursorStyle":"' + CurStr + '",' +
    '"mouseWheelZoom":' + BoolJson(ACfg.MouseWheelZoom) + ',' +
    '"trimTrailingWhitespace":' + BoolJson(ACfg.TrimTrailingWhitespaceOnSave) + ',' +
    '"autoSave":"' + AutoSaveStr + '",' +
    '"autoSaveDelayMs":' + IntToStr(ACfg.AutoSaveDelayMs) +
  '}';
end;

function TDestaquesCadService.ApiBootstrap(const AInstId: string; ARequestedId: Integer): string;
var
  EffId: Integer;
  Tit, Preg, DataIso, Desc, Arq, DestJson, SettingsJsonRaw: string;
  Found: Boolean;
  Cfg: TVSCodeSettings;
begin
  EffId := ARequestedId;
  if EffId < 0 then
    EffId := ObterIdAtualInstancia(AInstId);

  DestJson := CarregarDestaqueJsonDoBanco(EffId, Tit, Preg, DataIso, Desc, Arq, Found);
  if Found then
    NotificarDraftInstancia(AInstId, EffId, False, Tit, Preg, DataIso, Desc, Arq)
  else
    NotificarDraftInstancia(AInstId, 0, False, Tit, Preg, DataIso, Desc, Arq);

  Cfg := LoadVSCodeSettingsFromINI(GetDefaultVSCodeIniPath);
  SettingsJsonRaw := VSCodeSettingsToJSON(Cfg);

  Result := '{' +
    '"ok":true,' +
    '"monacoAvailable":' + BoolJson(MonacoDisponivel) + ',' +
    '"ovl3Active":' + BoolJson(FOvl3Active) + ',' +
    '"operatorName":"' + DocJsonEscape(udmDados.G_NomeOperador) + '",' +
    '"operatorUser":"' + DocJsonEscape(udmDados.G_UsuarioLogado) + '",' +
    '"destaquesFolder":"' + DocJsonEscape(ObterPastaDestaques) + '",' +
    '"destaque":' + DestJson + ',' +
    '"recents":' + SerializarRecentesDoBanco + ',' +
    '"snippets":' + SerializarSnippetsDoBanco + ',' +
    '"settings":' + SerializarSettingsObj(Cfg) + ',' +
    '"settingsJson":"' + DocJsonEscape(SettingsJsonRaw) + '"' +
  '}';
end;

function TDestaquesCadService.ApiDestaqueLoad(const ABody: string): string;
var
  J: TDocJsonVal;
  InstId, Tit, Preg, DataIso, Desc, Arq, DestJson: string;
  TargetId: Integer;
  Found: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    InstId := J.GetStr('inst', '');
    TargetId := J.GetInt('id', 0);
  finally
    J.Free;
  end;

  DestJson := CarregarDestaqueJsonDoBanco(TargetId, Tit, Preg, DataIso, Desc, Arq, Found);
  if Found then
  begin
    NotificarDraftInstancia(InstId, TargetId, False, Tit, Preg, DataIso, Desc, Arq);
    NotificarSalvoInstancia(InstId, TargetId, Tit, Arq);
  end;

  Result := '{"ok":true,"found":' + BoolJson(Found) + ',"destaque":' + DestJson + '}';
end;

function TDestaquesCadService.ApiDestaqueNew(const ABody: string): string;
var
  J: TDocJsonVal;
  InstId, Tit, DataIso, DestJson: string;
begin
  J := ParseDocJson(ABody);
  try
    InstId := J.GetStr('inst', '');
  finally
    J.Free;
  end;

  Tit := FormatDateTime('dddd dd.mm.yyyy', Now);
  DataIso := FormatDateTime('yyyy-mm-dd', Date);
  DestJson := SerializarDestaqueJson(0, True, Tit, '', DataIso, '', '');
  NotificarDraftInstancia(InstId, 0, False, Tit, '', DataIso, '', '');
  NotificarSalvoInstancia(InstId, 0, 'Novo Destaque', '');
  Result := '{"ok":true,"destaque":' + DestJson + '}';
end;

function TDestaquesCadService.ApiDestaqueDraft(const ABody: string): string;
var
  J: TDocJsonVal;
  InstId, Tit, Preg, DataIso, Desc, Arq: string;
  IdDest: Integer;
  IsDirty: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    InstId := J.GetStr('inst', '');
    IdDest := J.GetInt('id', 0);
    IsDirty := J.GetBool('dirty', False);
    Tit := J.GetStr('titulo', '');
    Preg := J.GetStr('pregador', '');
    DataIso := J.GetStr('dataCulto', FormatDateTime('yyyy-mm-dd', Date));
    Desc := J.GetStr('descricao', '');
    Arq := J.GetStr('arquivoTxt', '');
  finally
    J.Free;
  end;

  NotificarDraftInstancia(InstId, IdDest, IsDirty, Tit, Preg, DataIso, Desc, Arq);
  Result := '{"ok":true}';
end;

function TDestaquesCadService.SalvarDestaqueNoBanco(var AIdDestaque: Integer;
  const ATitulo, APregador, ADataIso, ADescricao: string;
  const AInstId: string; out ANomeArquivoTXT, AErro: string): Boolean;
var
  Q: TIB_Query;
  Cfg: TVSCodeSettings;
  Tit, Preg, Desc, AcaoDest: string;
  DtCulto: TDateTime;
  IdSalvo: Integer;
  EhNovo: Boolean;
begin
  Result := False;
  ANomeArquivoTXT := '';
  AErro := '';

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AErro := 'Conex'#227'o com o banco Firebird n'#227'o est'#225' ativa.';
    Exit;
  end;

  Tit := Trim(ATitulo);
  if Tit = '' then
  begin
    AErro := 'Por favor, informe o t'#237'tulo dos destaques do culto.';
    Exit;
  end;

  Preg := APregador;
  Desc := AdjustLineBreaks(ADescricao);
  Cfg := LoadVSCodeSettingsFromINI(GetDefaultVSCodeIniPath);
  if Cfg.TrimTrailingWhitespaceOnSave then
    Desc := RemoverEspacosFinaisTexto(Desc);
  DtCulto := ParseIsoDateSafe(ADataIso, Date);

  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT ' +
      'FROM DESTAQUES WHERE ID_DESTAQUE = :P_ID';
    Q.KeyLinks.Text := 'DESTAQUES.ID_DESTAQUE';
    Q.KeyRelation := 'DESTAQUES';
    Q.RequestLive := True;
    if AIdDestaque > 0 then
      Q.ParamByName('P_ID').AsInteger := AIdDestaque
    else
      Q.ParamByName('P_ID').AsInteger := -1;
    Q.Open;

    EhNovo := Q.IsEmpty;
    if EhNovo then
    begin
      Q.Insert;
      IdSalvo := dmDados.ObterProximoID('GEN_DESTAQUES_ID');
      Q.FieldByName('ID_DESTAQUE').AsInteger := IdSalvo;
      Q.FieldByName('DATA_CADASTRO').AsDateTime := Now;
      ANomeArquivoTXT := '';
    end
    else
    begin
      IdSalvo := Q.FieldByName('ID_DESTAQUE').AsInteger;
      ANomeArquivoTXT := Trim(Q.FieldByName('ARQUIVO_TXT').AsString);
      Q.Edit;
    end;

    dmDados.ExportarDestaqueTXT(Tit, Preg, Desc, ANomeArquivoTXT);

    Q.FieldByName('TITULO').AsString := Tit;
    Q.FieldByName('PREGADOR').AsString := Preg;
    Q.FieldByName('DESCRICAO').AsString := Desc;
    Q.FieldByName('DATA_CULTO').AsDateTime := DtCulto;
    Q.FieldByName('ARQUIVO_TXT').AsString := ANomeArquivoTXT;
    Q.Post;
    dmDados.IB_Transaction1.CommitRetaining;
    Q.Close;

    AIdDestaque := IdSalvo;

    if dmDados.qrDestaques.Active then
    begin
      dmDados.qrDestaques.Refresh;
      dmDados.qrDestaques.Locate('ID_DESTAQUE', IdSalvo, []);
    end;

    if AInstId <> '' then
    begin
      NotificarDraftInstancia(AInstId, IdSalvo, False, Tit, Preg, FormatDateTime('yyyy-mm-dd', DtCulto), Desc, ANomeArquivoTXT);
      NotificarSalvoInstancia(AInstId, IdSalvo, Tit, ANomeArquivoTXT);
    end;

    if EhNovo then AcaoDest := 'CRIOU_DESTAQUE' else AcaoDest := 'EDITOU_DESTAQUE';
    RegistrarHistoricoCulto('DESTAQUE', AcaoDest, Tit,
      Trim('Pregador: ' + Preg + ' | Arquivo: ' + ANomeArquivoTXT),
      Desc, IdSalvo, ANomeArquivoTXT);

    Result := True;
  finally
    Q.Free;
  end;
end;

function TDestaquesCadService.ApiDestaqueSave(const ABody: string): string;
var
  J: TDocJsonVal;
  InstId, Tit, Preg, DataIso, Desc, NomeArq, Erro: string;
  IdDest: Integer;
begin
  J := ParseDocJson(ABody);
  try
    InstId := J.GetStr('inst', '');
    IdDest := J.GetInt('id', 0);
    Tit := J.GetStr('titulo', '');
    Preg := J.GetStr('pregador', '');
    DataIso := J.GetStr('dataCulto', FormatDateTime('yyyy-mm-dd', Date));
    Desc := J.GetStr('descricao', '');
  finally
    J.Free;
  end;

  if not SalvarDestaqueNoBanco(IdDest, Tit, Preg, DataIso, Desc, InstId, NomeArq, Erro) then
  begin
    Result := '{"ok":false,"error":"' + DocJsonEscape(Erro) + '"}';
    Exit;
  end;

  Result := '{' +
    '"ok":true,' +
    '"id":' + IntToStr(IdDest) + ',' +
    '"arquivoTxt":"' + DocJsonEscape(NomeArq) + '",' +
    '"savedAt":"' + FormatDateTime('hh:nn:ss', Now) + '",' +
    '"recents":' + SerializarRecentesDoBanco +
  '}';
end;

function TDestaquesCadService.ApiSnippetsList: string;
begin
  Result := '{"ok":true,"snippets":' + SerializarSnippetsDoBanco + '}';
end;

function TDestaquesCadService.ApiSnippetsSave(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdSnip: Integer;
  Tit, Pref, Cont, Desc: string;
begin
  J := ParseDocJson(ABody);
  try
    IdSnip := J.GetInt('id', 0);
    Tit := Trim(J.GetStr('titulo', ''));
    Pref := Trim(J.GetStr('prefixo', ''));
    Cont := AdjustLineBreaks(J.GetStr('conteudo', ''));
    Desc := Trim(J.GetStr('descricao', ''));
  finally
    J.Free;
  end;

  if Tit = '' then
  begin
    Result := '{"ok":false,"error":"Informe o T'#237'tulo do Snippet."}';
    Exit;
  end;

  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_SNIPPET, TITULO, PREFIXO, CONTEUDO, DESCRICAO ' +
      'FROM SNIPPETS_CULTOS WHERE ID_SNIPPET = :P_ID';
    Q.KeyLinks.Text := 'SNIPPETS_CULTOS.ID_SNIPPET';
    Q.KeyRelation := 'SNIPPETS_CULTOS';
    Q.RequestLive := True;
    if IdSnip > 0 then
      Q.ParamByName('P_ID').AsInteger := IdSnip
    else
      Q.ParamByName('P_ID').AsInteger := -1;
    Q.Open;

    if Q.IsEmpty then
    begin
      Q.Insert;
      IdSnip := dmDados.ObterProximoID('GEN_SNIPPETS_CULTOS_ID');
      Q.FieldByName('ID_SNIPPET').AsInteger := IdSnip;
    end
    else
    begin
      IdSnip := Q.FieldByName('ID_SNIPPET').AsInteger;
      Q.Edit;
    end;

    Q.FieldByName('TITULO').AsString := Tit;
    Q.FieldByName('PREFIXO').AsString := Pref;
    Q.FieldByName('CONTEUDO').AsString := Cont;
    Q.FieldByName('DESCRICAO').AsString := Desc;
    Q.Post;
    dmDados.IB_Transaction1.CommitRetaining;
    Q.Close;
  finally
    Q.Free;
  end;

  Result := '{"ok":true,"id":' + IntToStr(IdSnip) + ',"snippets":' + SerializarSnippetsDoBanco + '}';
end;

function TDestaquesCadService.ApiSnippetsDelete(const ABody: string): string;
var
  J: TDocJsonVal;
  Q: TIB_Query;
  IdSnip: Integer;
begin
  J := ParseDocJson(ABody);
  try
    IdSnip := J.GetInt('id', 0);
  finally
    J.Free;
  end;

  if IdSnip > 0 then
  begin
    dmDados.criaQuery(Q);
    try
      Q.SQL.Text := 'DELETE FROM SNIPPETS_CULTOS WHERE ID_SNIPPET = :P_ID';
      Q.ParamByName('P_ID').AsInteger := IdSnip;
      Q.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    finally
      Q.Free;
    end;
  end;

  Result := '{"ok":true,"snippets":' + SerializarSnippetsDoBanco + '}';
end;

function TDestaquesCadService.ApiSettingsSave(const ABody: string): string;
var
  J, SObj: TDocJsonVal;
  Cfg: TVSCodeSettings;
  RawJson, V: string;
begin
  Cfg := LoadVSCodeSettingsFromINI(GetDefaultVSCodeIniPath);
  J := ParseDocJson(ABody);
  try
    RawJson := Trim(J.GetStr('json', ''));
    if RawJson <> '' then
    begin
      if not ParseVSCodeJSONSettings(RawJson, Cfg) then
      begin
        Result := '{"ok":false,"error":"Nenhuma chave v'#225'lida reconhecida no settings.json."}';
        Exit;
      end;
    end
    else
    begin
      SObj := J.Field('settings');
      if SObj = nil then SObj := J;

      if SObj.HasField('colorTheme') then
      begin
        V := LowerCase(Trim(SObj.GetStr('colorTheme', 'dracula')));
        if Pos('2026', V) > 0 then Cfg.ColorTheme := vct2026Dark
        else if Pos('darkmodern', V) > 0 then Cfg.ColorTheme := vctDarkModern
        else if Pos('light', V) > 0 then Cfg.ColorTheme := vctLightModern
        else if Pos('monokai', V) > 0 then Cfg.ColorTheme := vctMonokai
        else Cfg.ColorTheme := vctDracula;
      end;
      if SObj.HasField('activityBarVisible') then Cfg.ActivityBarVisible := SObj.GetBool('activityBarVisible', Cfg.ActivityBarVisible);
      if SObj.HasField('sideBarVisible') then Cfg.SideBarVisible := SObj.GetBool('sideBarVisible', Cfg.SideBarVisible);
      if SObj.HasField('sideBarWidth') then Cfg.SideBarWidth := EnsureRange(SObj.GetInt('sideBarWidth', Cfg.SideBarWidth), 180, 480);
      if SObj.HasField('statusBarVisible') then Cfg.StatusBarVisible := SObj.GetBool('statusBarVisible', Cfg.StatusBarVisible);
      if SObj.HasField('breadcrumbsEnabled') then Cfg.BreadcrumbsEnabled := SObj.GetBool('breadcrumbsEnabled', Cfg.BreadcrumbsEnabled);
      if SObj.HasField('fontFamily') then
      begin
        V := Trim(SObj.GetStr('fontFamily', Cfg.FontFamily));
        if V <> '' then Cfg.FontFamily := V;
      end;
      if SObj.HasField('fontSize') then Cfg.FontSize := EnsureRange(SObj.GetInt('fontSize', Cfg.FontSize), 8, 36);
      if SObj.HasField('lineNumbers') then
      begin
        V := LowerCase(Trim(SObj.GetStr('lineNumbers', 'on')));
        if V = 'relative' then Cfg.LineNumbers := vlnRelative
        else if V = 'off' then Cfg.LineNumbers := vlnOff
        else Cfg.LineNumbers := vlnOn;
      end;
      if SObj.HasField('renderLineHighlight') then Cfg.RenderLineHighlight := SObj.GetBool('renderLineHighlight', Cfg.RenderLineHighlight);
      if SObj.HasField('renderWhitespace') then
      begin
        V := LowerCase(Trim(SObj.GetStr('renderWhitespace', 'none')));
        if V = 'boundary' then Cfg.RenderWhitespace := vwsBoundary
        else if V = 'all' then Cfg.RenderWhitespace := vwsAll
        else Cfg.RenderWhitespace := vwsNone;
      end;
      if SObj.HasField('guidesIndentation') then Cfg.GuidesIndentation := SObj.GetBool('guidesIndentation', Cfg.GuidesIndentation);
      if SObj.HasField('rulerColumn') then Cfg.RulerColumn := EnsureRange(SObj.GetInt('rulerColumn', Cfg.RulerColumn), 0, 240);
      if SObj.HasField('minimapEnabled') then Cfg.MinimapEnabled := SObj.GetBool('minimapEnabled', Cfg.MinimapEnabled);
      if SObj.HasField('minimapAutohide') then
      begin
        if LowerCase(Trim(SObj.GetStr('minimapAutohide', 'mouseover'))) = 'none' then
          Cfg.MinimapAutohide := vmaNone
        else
          Cfg.MinimapAutohide := vmaMouseOver;
      end;
      if SObj.HasField('minimapSize') then
      begin
        if LowerCase(Trim(SObj.GetStr('minimapSize', 'fill'))) = 'proportional' then
          Cfg.MinimapSize := vmsProportional
        else
          Cfg.MinimapSize := vmsFill;
      end;
      if SObj.HasField('tabSize') then Cfg.TabSize := EnsureRange(SObj.GetInt('tabSize', Cfg.TabSize), 1, 8);
      if SObj.HasField('insertSpaces') then Cfg.InsertSpaces := SObj.GetBool('insertSpaces', Cfg.InsertSpaces);
      if SObj.HasField('wordWrap') then Cfg.WordWrap := SObj.GetBool('wordWrap', Cfg.WordWrap);
      if SObj.HasField('autoClosingBrackets') then Cfg.AutoClosingBrackets := SObj.GetBool('autoClosingBrackets', Cfg.AutoClosingBrackets);
      if SObj.HasField('autoClosingQuotes') then Cfg.AutoClosingQuotes := SObj.GetBool('autoClosingQuotes', Cfg.AutoClosingQuotes);
      if SObj.HasField('autoSurround') then Cfg.AutoSurround := SObj.GetBool('autoSurround', Cfg.AutoSurround);
      if SObj.HasField('autoIndent') then Cfg.AutoIndent := SObj.GetBool('autoIndent', Cfg.AutoIndent);
      if SObj.HasField('quickSuggestions') then Cfg.QuickSuggestions := SObj.GetBool('quickSuggestions', Cfg.QuickSuggestions);
      if SObj.HasField('cursorStyle') then
      begin
        V := LowerCase(Trim(SObj.GetStr('cursorStyle', 'line')));
        if V = 'block' then Cfg.CursorStyle := vcsBlock
        else if V = 'underline' then Cfg.CursorStyle := vcsUnderline
        else Cfg.CursorStyle := vcsLine;
      end;
      if SObj.HasField('mouseWheelZoom') then Cfg.MouseWheelZoom := SObj.GetBool('mouseWheelZoom', Cfg.MouseWheelZoom);
      if SObj.HasField('trimTrailingWhitespace') then Cfg.TrimTrailingWhitespaceOnSave := SObj.GetBool('trimTrailingWhitespace', Cfg.TrimTrailingWhitespaceOnSave);
      if SObj.HasField('autoSave') then
      begin
        if LowerCase(Trim(SObj.GetStr('autoSave', 'afterDelay'))) = 'off' then
          Cfg.AutoSave := vasOff
        else
          Cfg.AutoSave := vasAfterDelay;
      end;
      if SObj.HasField('autoSaveDelayMs') then Cfg.AutoSaveDelayMs := EnsureRange(SObj.GetInt('autoSaveDelayMs', Cfg.AutoSaveDelayMs), 300, 15000);
    end;
  finally
    J.Free;
  end;

  Cfg.LayoutStyle := vlsModern2026;
  SaveVSCodeSettingsToINI(GetDefaultVSCodeIniPath, Cfg);
  G_TamFontDestaques := IntToStr(Cfg.FontSize);
  if dmDados <> nil then
    dmDados.SalvarConfiguracoes;

  Result := '{' +
    '"ok":true,' +
    '"settings":' + SerializarSettingsObj(Cfg) + ',' +
    '"settingsJson":"' + DocJsonEscape(VSCodeSettingsToJSON(Cfg)) + '"' +
  '}';
end;

function TDestaquesCadService.ApiSettingsReset: string;
var
  Cfg: TVSCodeSettings;
begin
  Cfg := DefaultVSCodeSettings;
  Cfg.LayoutStyle := vlsModern2026;
  SaveVSCodeSettingsToINI(GetDefaultVSCodeIniPath, Cfg);
  G_TamFontDestaques := IntToStr(Cfg.FontSize);
  if dmDados <> nil then
    dmDados.SalvarConfiguracoes;

  Result := '{' +
    '"ok":true,' +
    '"settings":' + SerializarSettingsObj(Cfg) + ',' +
    '"settingsJson":"' + DocJsonEscape(VSCodeSettingsToJSON(Cfg)) + '"' +
  '}';
end;

function TDestaquesCadService.ApiLowerThird(const ABody: string): string;
var
  J: TDocJsonVal;
  Tit, Preg, DescTxt: string;
  IdDest: Integer;
  Payload: TGtTitlePayload;
  Projetou: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    IdDest := J.GetInt('id', 0);
    Tit := Trim(J.GetStr('titulo', ''));
    Preg := Trim(J.GetStr('pregador', ''));
    DescTxt := Trim(J.GetStr('descricao', ''));
  finally
    J.Free;
  end;

  Payload := DefaultGtTitlePayload(gtkLowerThird);
  if Tit <> '' then Payload.Headline := Tit else Payload.Headline := 'Destaque do Culto';
  if Preg <> '' then
    Payload.Subhead := Preg
  else if DescTxt <> '' then
    Payload.Subhead := Copy(StringReplace(DescTxt, #13#10, ' ', [rfReplaceAll]), 1, 120)
  else
    Payload.Subhead := FormatDateTime('dd/mm/yyyy', Now);

  Projetou := ProjectionManager.AlternarTituloOverlayGT(3, Payload);
  if Projetou then
  begin
    FOvl3Active := not FOvl3Active;
    RegistrarHistoricoCulto('DESTAQUE', 'PROJETOU_DESTAQUE', Payload.Headline,
      Trim('Lower-Third Ovl 3 | ' + Payload.Subhead), DescTxt, IdDest, Tit);
  end;

  Result := '{"ok":true,"toggled":' + BoolJson(Projetou) + ',"ovl3Active":' + BoolJson(FOvl3Active) + '}';
end;

function TDestaquesCadService.ApiOpenFolder(const ABody: string): string;
var
  Pasta: string;
begin
  Pasta := ObterPastaDestaques;
  ForceDirectories(Pasta);
  ShellExecute(0, 'explore', PChar(Pasta), nil, nil, SW_SHOWNORMAL);
  Result := '{"ok":true}';
end;

function TDestaquesCadService.ApiOpenTxt(const ABody: string): string;
var
  J: TDocJsonVal;
  Arq, FullPath: string;
begin
  J := ParseDocJson(ABody);
  try
    Arq := ExtractFileName(Trim(J.GetStr('arquivoTxt', '')));
  finally
    J.Free;
  end;

  if Arq = '' then
  begin
    Result := '{"ok":false,"error":"Salve o destaque primeiro para gerar o arquivo TXT."}';
    Exit;
  end;

  FullPath := ObterPastaDestaques + Arq;
  if not FileExists(FullPath) then
  begin
    Result := '{"ok":false,"error":"Arquivo TXT n'#227'o encontrado: ' + DocJsonEscape(FullPath) + '"}';
    Exit;
  end;

  ShellExecute(0, 'open', PChar(FullPath), nil, nil, SW_SHOWNORMAL);
  Result := '{"ok":true}';
end;

function TDestaquesCadService.ApiTabClose(const ABody: string): string;
var
  J: TDocJsonVal;
  InstId: string;
  ForceClose: Boolean;
begin
  J := ParseDocJson(ABody);
  try
    InstId := J.GetStr('inst', '');
    ForceClose := J.GetBool('force', False);
  finally
    J.Free;
  end;

  NotificarFecharInstancia(InstId, ForceClose);
  Result := '{"ok":true}';
end;

function TDestaquesCadService.DispatchApiMainThread(const ADoc, AMethod, AQueryInst: string;
  AQueryId: Integer; const ABody: string; out AHttpStatus: Integer): string;
begin
  AHttpStatus := 200;
  if ADoc = '/api/bootstrap' then
    Result := ApiBootstrap(AQueryInst, AQueryId)
  else if ADoc = '/api/destaque/load' then
    Result := ApiDestaqueLoad(ABody)
  else if ADoc = '/api/destaque/new' then
    Result := ApiDestaqueNew(ABody)
  else if ADoc = '/api/destaque/draft' then
    Result := ApiDestaqueDraft(ABody)
  else if ADoc = '/api/destaque/save' then
    Result := ApiDestaqueSave(ABody)
  else if ADoc = '/api/snippets' then
    Result := ApiSnippetsList
  else if ADoc = '/api/snippets/save' then
    Result := ApiSnippetsSave(ABody)
  else if ADoc = '/api/snippets/delete' then
    Result := ApiSnippetsDelete(ABody)
  else if ADoc = '/api/settings/save' then
    Result := ApiSettingsSave(ABody)
  else if ADoc = '/api/settings/reset' then
    Result := ApiSettingsReset
  else if ADoc = '/api/lowerthird' then
    Result := ApiLowerThird(ABody)
  else if ADoc = '/api/open-folder' then
    Result := ApiOpenFolder(ABody)
  else if ADoc = '/api/open-txt' then
    Result := ApiOpenTxt(ABody)
  else if ADoc = '/api/tab/close' then
    Result := ApiTabClose(ABody)
  else
  begin
    AHttpStatus := 404;
    Result := '{"ok":false,"error":"Endpoint n'#227'o encontrado: ' + DocJsonEscape(ADoc) + '"}';
  end;
end;

end.
