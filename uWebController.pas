unit uWebController;

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs, Math,
  IdTCPServer, IdCustomHTTPServer, IdHTTPServer, IdSocketHandle,
  uVMixContracts;

const
  WM_VMIX_WEB_ACTION = WM_APP + 401;

type
  TWebActionEvent = procedure(const AAcao, AParam: string) of object;

  TVMixWebController = class
  private
    FServer: TIdHTTPServer;
    FLock: TCriticalSection;
    FSnapshot: TVMixStatusSnapshot;
    FActionQueue: TStringList;
    FNotifyHwnd: HWND;
    FOnAction: TWebActionEvent;
    FRunning: Boolean;
    FPort: Integer;
    procedure OnCommandGet(AThread: TIdPeerThread;
      ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
    function BuildHtmlPage: string;
    function BuildStateJson: string;
    function BuildTallyJson: string;
    function JsonEscape(const S: string): string;
    function ValidarPin(ARequestInfo: TIdHTTPRequestInfo): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function Iniciar(APort: Integer; ANotifyHwnd: HWND; out AErro: string): Boolean;
    procedure Parar;
    procedure AtualizarSnapshot(const ASnapshot: TVMixStatusSnapshot);
    procedure ProcessarFilaAcoes;

    property Running: Boolean read FRunning;
    property Port: Integer read FPort;
    property OnAction: TWebActionEvent read FOnAction write FOnAction;
  end;

function WebControllerServer: TVMixWebController;

implementation

uses
  udmDados;

var
  G_WebController: TVMixWebController = nil;

function WebControllerServer: TVMixWebController;
begin
  if G_WebController = nil then
    G_WebController := TVMixWebController.Create;
  Result := G_WebController;
end;

{ TVMixWebController }

constructor TVMixWebController.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FActionQueue := TStringList.Create;
  FServer := TIdHTTPServer.Create(nil);
  FServer.OnCommandGet := OnCommandGet;
  FRunning := False;
  FPort := 8088;
  FNotifyHwnd := 0;
  FillChar(FSnapshot, SizeOf(FSnapshot), 0);
end;

destructor TVMixWebController.Destroy;
begin
  Parar;
  FreeAndNil(FServer);
  FreeAndNil(FActionQueue);
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TVMixWebController.JsonEscape(const S: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    Ch := S[I];
    case Ch of
      '\': Result := Result + '\\';
      '"': Result := Result + '\"';
      '<': Result := Result + '\u003c';
      '>': Result := Result + '\u003e';
      '&': Result := Result + '\u0026';
      #10: Result := Result + '\n';
      #13: Result := Result + '\r';
      #9:  Result := Result + '\t';
    else
      if Ord(Ch) >= 32 then
        Result := Result + Ch;
    end;
  end;
end;

function TVMixWebController.ValidarPin(ARequestInfo: TIdHTTPRequestInfo): Boolean;
var
  PinReq: string;
begin
  // Se o operador ainda nao configurou PIN no sistema, bloqueia comandos remotos de escrita por seguranca
  if Trim(G_VMixCfg.WebCtrlPinHash) = '' then
  begin
    Result := False;
    Exit;
  end;

  PinReq := Trim(ARequestInfo.Params.Values['pin']);
  if PinReq = '' then
    PinReq := Trim(ARequestInfo.RawHeaders.Values['X-Vmix-Pin']);

  if (dmDados <> nil) then
    Result := dmDados.VerificarPinWebController(PinReq)
  else
    Result := False;
end;

function TVMixWebController.BuildTallyJson: string;
var
  B: string;
begin
  FLock.Enter;
  try
    B := Format('{"pgmId":%d,"pgmTitle":"%s","prvId":%d,"prvTitle":"%s","ftb":%s,"rec":%s,"live":%s}',
      [FSnapshot.ProgramMateriaId, JsonEscape(FSnapshot.ProgramTitle),
       FSnapshot.PreviewMateriaId, JsonEscape(FSnapshot.PreviewTitle),
       LowerCase(BoolToStr(FSnapshot.FadeToBlack, True)),
       LowerCase(BoolToStr(FSnapshot.RecordingActive, True)),
       LowerCase(BoolToStr(FSnapshot.StreamingActive, True))]);
  finally
    FLock.Leave;
  end;
  Result := B;
end;

function TVMixWebController.BuildStateJson: string;
var
  SL: TStringList;
  I: Integer;
  ItemLine: string;
  PinSet: Boolean;
begin
  PinSet := Trim(G_VMixCfg.WebCtrlPinHash) <> '';
  SL := TStringList.Create;
  FLock.Enter;
  try
    SL.Add('{');
    SL.Add(Format('  "programId": %d,', [FSnapshot.ProgramMateriaId]));
    SL.Add(Format('  "programTitle": "%s",', [JsonEscape(FSnapshot.ProgramTitle)]));
    SL.Add(Format('  "previewId": %d,', [FSnapshot.PreviewMateriaId]));
    SL.Add(Format('  "previewTitle": "%s",', [JsonEscape(FSnapshot.PreviewTitle)]));
    SL.Add(Format('  "transitionStyle": "%s",', [JsonEscape(FSnapshot.TransitionStyle)]));
    SL.Add(Format('  "ftb": %s,', [LowerCase(BoolToStr(FSnapshot.FadeToBlack, True))]));
    SL.Add(Format('  "recording": %s,', [LowerCase(BoolToStr(FSnapshot.RecordingActive, True))]));
    SL.Add(Format('  "streaming": %s,', [LowerCase(BoolToStr(FSnapshot.StreamingActive, True))]));
    SL.Add(Format('  "ov1": %s, "ov2": %s, "ov3": %s, "ov4": %s,',
      [LowerCase(BoolToStr(FSnapshot.Overlay1Active, True)),
       LowerCase(BoolToStr(FSnapshot.Overlay2Active, True)),
       LowerCase(BoolToStr(FSnapshot.Overlay3Active, True)),
       LowerCase(BoolToStr(FSnapshot.Overlay4Active, True))]));
    SL.Add(Format('  "pinConfigured": %s,', [LowerCase(BoolToStr(PinSet, True))]));
    SL.Add('  "inputs": [');
    for I := 0 to Length(FSnapshot.Inputs) - 1 do
    begin
      ItemLine := Format(
        '    {"id":%d,"title":"%s","sub":"%s","prv":%s,"pgm":%s,"ov":%d,"chroma":%s}',
        [FSnapshot.Inputs[I].IdMateria,
         JsonEscape(FSnapshot.Inputs[I].Titulo),
         JsonEscape(FSnapshot.Inputs[I].SubTipo),
         LowerCase(BoolToStr(FSnapshot.Inputs[I].IsPreview, True)),
         LowerCase(BoolToStr(FSnapshot.Inputs[I].IsProgram, True)),
         FSnapshot.Inputs[I].OverlayCanal,
         LowerCase(BoolToStr(FSnapshot.Inputs[I].ChromaAtivo, True))]);
      if I < Length(FSnapshot.Inputs) - 1 then
        ItemLine := ItemLine + ',';
      SL.Add(ItemLine);
    end;
    SL.Add('  ]');
    SL.Add('}');
    Result := SL.Text;
  finally
    FLock.Leave;
    SL.Free;
  end;
end;

function TVMixWebController.BuildHtmlPage: string;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.Add('<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8">');
    SL.Add('<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">');
    SL.Add('<title>Letras Utility - Web Controller vMix</title><style>');
    SL.Add('*{box-sizing:border-box;font-family:system-ui,-apple-system,Segoe UI,sans-serif}');
    SL.Add('body{margin:0;background:#090d18;color:#f1f5f9;padding:12px}');
    SL.Add('.hdr{display:flex;justify-content:space-between;align-items:center;margin-bottom:12px}');
    SL.Add('.hdr h1{font-size:16px;margin:0;color:#38bdf8}');
    SL.Add('.pin{display:flex;gap:6px;align-items:center}');
    SL.Add('.pin input{width:96px;padding:6px 8px;border-radius:6px;border:1px solid #334155;background:#0f172a;color:#fff}');
    SL.Add('.tally{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-bottom:12px}');
    SL.Add('.box{padding:10px;border-radius:8px;background:#111827;border:2px solid #1e293b}');
    SL.Add('.box.prv{border-color:#22c55e}.box.pgm{border-color:#ef4444}');
    SL.Add('.lbl{font-size:11px;font-weight:700;opacity:.8;letter-spacing:.5px}');
    SL.Add('.val{font-size:14px;font-weight:600;margin-top:4px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}');
    SL.Add('.btns{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin-bottom:14px}');
    SL.Add('button{padding:12px 6px;border:0;border-radius:8px;font-weight:700;color:#fff;background:#1e293b;cursor:pointer}');
    SL.Add('button:active{transform:scale(.97)}.b-cut{background:#2563eb}.b-fade{background:#059669}');
    SL.Add('.b-ftb{background:#b91c1c}.b-rec{background:#d97706}.b-on{outline:2px solid #38bdf8;background:#0284c7}');
    SL.Add('.inputs{display:grid;grid-template-columns:repeat(auto-fill,minmax(140px,1fr));gap:8px}');
    SL.Add('.card{padding:10px;border-radius:8px;background:#111827;border:2px solid #1e293b;text-align:left}');
    SL.Add('.card.pgm{border-color:#ef4444;background:#2a1215}.card.prv{border-color:#22c55e;background:#0d2818}');
    SL.Add('.msg{font-size:12px;color:#fbbf24;margin-bottom:8px;min-height:16px}</style></head><body>');
    SL.Add('<div class="hdr"><h1>LETRAS STUDIO WEB</h1>');
    SL.Add('<div class="pin"><input id="pin" type="password" placeholder="PIN"></div></div>');
    SL.Add('<div id="msg" class="msg"></div>');
    SL.Add('<div class="tally">');
    SL.Add('  <div class="box prv"><div class="lbl">PREVIEW</div><div id="prvT" class="val">-</div></div>');
    SL.Add('  <div class="box pgm"><div class="lbl">NO AR (PROGRAM)</div><div id="pgmT" class="val">-</div></div>');
    SL.Add('</div>');
    SL.Add('<div class="btns">');
    SL.Add('  <button class="b-cut" onclick="act(''cut'','''')">CUT</button>');
    SL.Add('  <button class="b-fade" onclick="act(''take_fade'','''')">FADE TAKE</button>');
    SL.Add('  <button id="bFtb" class="b-ftb" onclick="act(''ftb'','''')">FTB</button>');
    SL.Add('  <button id="bRec" class="b-rec" onclick="act(''rec_toggle'','''')">REC / LIVE</button>');
    SL.Add('  <button id="ov1" onclick="act(''overlay_toggle'',''1'')">OVL 1 PIP</button>');
    SL.Add('  <button id="ov2" onclick="act(''overlay_toggle'',''2'')">OVL 2 PIP</button>');
    SL.Add('  <button id="ov3" onclick="act(''overlay_toggle'',''3'')">OVL 3 GC</button>');
    SL.Add('  <button id="ov4" onclick="act(''overlay_toggle'',''4'')">OVL 4 PIP</button>');
    SL.Add('</div>');
    SL.Add('<div id="inp" class="inputs"></div><script>');
    SL.Add('const pEl=document.getElementById("pin");pEl.value=localStorage.getItem("lmx_pin")||"";');
    SL.Add('pEl.onchange=()=>localStorage.setItem("lmx_pin",pEl.value);');
    SL.Add('async function act(a,p){const r=await fetch(`/api/action?act=${encodeURIComponent(a)}&param=${encodeURIComponent(p)}`,');
    SL.Add('  {method:"POST",headers:{"X-Vmix-Pin":pEl.value}});');
    SL.Add('  const j=await r.json();document.getElementById("msg").textContent=j.ok?"":(j.error||"Erro");refresh();}');
    SL.Add('function escHtml(v){return String(v==null?"":v).replace(/[&<>"'']/g,function(m){return({"&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;","''":"&#39;"})[m];});}');
    SL.Add('async function refresh(){try{const r=await fetch("/api/state");const s=await r.json();');
    SL.Add('  document.getElementById("prvT").textContent=s.previewTitle||"-";');
    SL.Add('  document.getElementById("pgmT").textContent=s.programTitle||"-";');
    SL.Add('  ["1","2","3","4"].forEach(n=>document.getElementById("ov"+n).className=s["ov"+n]?"b-on":"");');
    SL.Add('  document.getElementById("bFtb").className="b-ftb"+(s.ftb?" b-on":"");');
    SL.Add('  document.getElementById("bRec").className="b-rec"+((s.recording||s.streaming)?" b-on":"");');
    SL.Add('  if(!s.pinConfigured)document.getElementById("msg").textContent="Defina um PIN em Configuracoes para autorizar comandos.";');
    SL.Add('  const h=(s.inputs||[]).map(x=>{const id=Number(x.id)||0;return `<button class="card ${x.pgm?"pgm":(x.prv?"prv":"")}" data-id="${id}">`');
    SL.Add('   +`<div class="lbl">${escHtml(x.sub)}</div><div class="val">${escHtml(x.title)}</div></button>`;}).join("");');
    SL.Add('  const inp=document.getElementById("inp");inp.innerHTML=h;}catch(e){}}');
    SL.Add('document.getElementById("inp").addEventListener("click",function(e){const b=e.target.closest("button.card[data-id]");if(b)act("select_preview",b.getAttribute("data-id"));});');
    SL.Add('setInterval(refresh,800);refresh();</script></body></html>');
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

procedure TVMixWebController.OnCommandGet(AThread: TIdPeerThread;
  ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
var
  Doc, Act, Param: string;
begin
  Doc := LowerCase(Trim(ARequestInfo.Document));
  AResponseInfo.CustomHeaders.Add('Cache-Control: no-store');

  if (Doc = '') or (Doc = '/') or (Doc = '/index.html') then
  begin
    AResponseInfo.ContentType := 'text/html; charset=utf-8';
    AResponseInfo.ContentText := BuildHtmlPage;
    Exit;
  end;

  if Doc = '/api/tally' then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    AResponseInfo.ContentText := BuildTallyJson;
    Exit;
  end;

  if Doc = '/api/state' then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    AResponseInfo.ContentText := BuildStateJson;
    Exit;
  end;

  if Doc = '/api/action' then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    if not ValidarPin(ARequestInfo) then
    begin
      AResponseInfo.ResponseNo := 403;
      AResponseInfo.ContentText := '{"ok":false,"error":"PIN invalido ou nao configurado."}';
      Exit;
    end;

    Act := LowerCase(Trim(ARequestInfo.Params.Values['act']));
    Param := Trim(ARequestInfo.Params.Values['param']);
    if Act = '' then
    begin
      AResponseInfo.ResponseNo := 400;
      AResponseInfo.ContentText := '{"ok":false,"error":"Parametro act ausente."}';
      Exit;
    end;

    FLock.Enter;
    try
      FActionQueue.Add(Act + '=' + Param);
    finally
      FLock.Leave;
    end;

    if (FNotifyHwnd <> 0) and IsWindow(FNotifyHwnd) then
      PostMessage(FNotifyHwnd, WM_VMIX_WEB_ACTION, 0, 0);

    AResponseInfo.ContentText := '{"ok":true}';
    Exit;
  end;

  AResponseInfo.ResponseNo := 404;
  AResponseInfo.ContentText := 'Not Found';
end;

function TVMixWebController.Iniciar(APort: Integer; ANotifyHwnd: HWND; out AErro: string): Boolean;
var
  Binding: TIdSocketHandle;
begin
  Result := False;
  AErro := '';
  Parar;

  FNotifyHwnd := ANotifyHwnd;
  FPort := EnsureRange(APort, 1024, 65535);
  try
    FServer.Bindings.Clear;
    Binding := FServer.Bindings.Add;
    if Trim(G_VMixCfg.WebCtrlBindHost) <> '' then
      Binding.IP := G_VMixCfg.WebCtrlBindHost
    else
      Binding.IP := '0.0.0.0';
    Binding.Port := FPort;
    FServer.DefaultPort := FPort;
    FServer.Active := True;
    FRunning := FServer.Active;
    Result := FRunning;
  except
    on E: Exception do
    begin
      FRunning := False;
      AErro := E.Message;
    end;
  end;
end;

procedure TVMixWebController.Parar;
begin
  FRunning := False;
  if FServer <> nil then
  try
    FServer.Active := False;
  except
  end;
end;

procedure TVMixWebController.AtualizarSnapshot(const ASnapshot: TVMixStatusSnapshot);
var
  I: Integer;
begin
  FLock.Enter;
  try
    FSnapshot.ProgramMateriaId := ASnapshot.ProgramMateriaId;
    FSnapshot.ProgramTitle     := ASnapshot.ProgramTitle;
    FSnapshot.PreviewMateriaId := ASnapshot.PreviewMateriaId;
    FSnapshot.PreviewTitle     := ASnapshot.PreviewTitle;
    FSnapshot.TransitionStyle  := ASnapshot.TransitionStyle;
    FSnapshot.FadeToBlack      := ASnapshot.FadeToBlack;
    FSnapshot.RecordingActive  := ASnapshot.RecordingActive;
    FSnapshot.StreamingActive  := ASnapshot.StreamingActive;
    FSnapshot.Overlay1Active   := ASnapshot.Overlay1Active;
    FSnapshot.Overlay2Active   := ASnapshot.Overlay2Active;
    FSnapshot.Overlay3Active   := ASnapshot.Overlay3Active;
    FSnapshot.Overlay4Active   := ASnapshot.Overlay4Active;
    FSnapshot.StreamFps        := ASnapshot.StreamFps;
    FSnapshot.StreamKbps       := ASnapshot.StreamKbps;
    FSnapshot.MasterPeakL      := ASnapshot.MasterPeakL;
    FSnapshot.MasterPeakR      := ASnapshot.MasterPeakR;
    SetLength(FSnapshot.Inputs, Length(ASnapshot.Inputs));
    for I := 0 to Length(ASnapshot.Inputs) - 1 do
      FSnapshot.Inputs[I] := ASnapshot.Inputs[I];
  finally
    FLock.Leave;
  end;
end;

procedure TVMixWebController.ProcessarFilaAcoes;
var
  Pending: TStringList;
  I, P: Integer;
  Line, Act, Param: string;
begin
  Pending := TStringList.Create;
  try
    FLock.Enter;
    try
      if FActionQueue.Count > 0 then
      begin
        Pending.Assign(FActionQueue);
        FActionQueue.Clear;
      end;
    finally
      FLock.Leave;
    end;

    for I := 0 to Pending.Count - 1 do
    begin
      Line := Pending[I];
      P := Pos('=', Line);
      if P > 0 then
      begin
        Act := Copy(Line, 1, P - 1);
        Param := Copy(Line, P + 1, MaxInt);
        if Assigned(FOnAction) then
          FOnAction(Act, Param);
      end;
    end;
  finally
    Pending.Free;
  end;
end;

initialization

finalization
  FreeAndNil(G_WebController);

end.
