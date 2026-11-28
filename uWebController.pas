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

  TMobileLiveSnapshot = record
    TelaoVisivel: Boolean;
    ProgramOwner: string;
    FtbGlobal: Boolean;
    MasterAudioMuted: Boolean;
    HinoAtivo: Boolean;
    HinoId: Integer;
    HinoTitulo: string;
    HinoSlideIdx: Integer;
    HinoSlideTotal: Integer;
    HinoBlackout: Boolean;
    HinoSoFundo: Boolean;
    HinoSlideKind: string;
    HinoSlideLabel: string;
    HinoSlideText: string;
    HinoNextKind: string;
    HinoNextLabel: string;
    HinoNextText: string;
  end;

  TPinRateEntry = record
    IP: string;
    Fails: Integer;
    BlockedUntil: TDateTime;
  end;

  TVMixWebController = class
  private
    FServer: TIdHTTPServer;
    FLock: TCriticalSection;
    FSnapshot: TVMixStatusSnapshot;
    FLiveSnapshot: TMobileLiveSnapshot;
    FActionQueue: TStringList;
    FNotifyHwnd: HWND;
    FOnAction: TWebActionEvent;
    FRunning: Boolean;
    FPort: Integer;
    FInternalSecret: string;
    FPinRate: array of TPinRateEntry;
    procedure OnCommandGet(AThread: TIdPeerThread;
      ARequestInfo: TIdHTTPRequestInfo; AResponseInfo: TIdHTTPResponseInfo);
    function BuildHtmlPage: string;
    function BuildStateJson: string;
    function BuildTallyJson: string;
    function JsonEscape(const S: string): string;
    function Utf8ParaAnsiSeguro(const S: string): string;
    function LerSegredoInternoLocal: string;
    function EhLocalhostIP(const AIP: string): Boolean;
    function ValidarBridgeLocal(ARequestInfo: TIdHTTPRequestInfo): Boolean;
    function ValidarPinComRateLimit(ARequestInfo: TIdHTTPRequestInfo; out ABloqueado: Boolean): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function Iniciar(APort: Integer; ANotifyHwnd: HWND; out AErro: string): Boolean;
    procedure Parar;
    procedure AtualizarNotifyHwnd(AHwnd: HWND);
    function TemAcoesPendentes: Boolean;
    procedure AtualizarSnapshot(const ASnapshot: TVMixStatusSnapshot);
    procedure AtualizarLiveSnapshot(const ALive: TMobileLiveSnapshot);
    procedure ProcessarFilaAcoes;

    property Running: Boolean read FRunning;
    property Port: Integer read FPort;
    property OnAction: TWebActionEvent read FOnAction write FOnAction;
  end;

function WebControllerServer: TVMixWebController;
function WebControllerAtivo: Boolean;

implementation

uses
  udmDados, uCriptografia;

function FmtJsonFloat(const AVal: Double; ADecimals: Integer = 2): string;
begin
  Result := StringReplace(Format('%.*f', [ADecimals, AVal]), DecimalSeparator, '.', [rfReplaceAll]);
end;

var
  G_WebController: TVMixWebController = nil;
  G_WebControllerFinalized: Boolean = False;

function WebControllerAtivo: Boolean;
begin
  Result := (G_WebController <> nil) and (not G_WebControllerFinalized);
end;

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
  FServer.KeepAlive := False;
  FServer.SessionState := False;
  FServer.AutoStartSession := False;
  FServer.SessionTimeOut := 0;
  FServer.TerminateWaitTime := 1000;
  FServer.OnCommandGet := OnCommandGet;
  FRunning := False;
  FPort := 8088;
  FNotifyHwnd := 0;
  FInternalSecret := '';
  SetLength(FPinRate, 0);
  Finalize(FSnapshot);
  FillChar(FSnapshot, SizeOf(FSnapshot), 0);
  Finalize(FLiveSnapshot);
  FillChar(FLiveSnapshot, SizeOf(FLiveSnapshot), 0);
  FLiveSnapshot.ProgramOwner := 'none';
end;

destructor TVMixWebController.Destroy;
begin
  FOnAction := nil;
  FNotifyHwnd := 0;
  Parar;
  if FServer <> nil then
    FServer.OnCommandGet := nil;
  FreeAndNil(FServer);
  FreeAndNil(FActionQueue);
  SetLength(FPinRate, 0);
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TVMixWebController.JsonEscape(const S: string): string;
var
  I: Integer;
  W: WideString;
  Wc: WideChar;
begin
  Result := '';
  W := WideString(S);
  for I := 1 to Length(W) do
  begin
    Wc := W[I];
    case Ord(Wc) of
      Ord('\'): Result := Result + '\\';
      Ord('"'): Result := Result + '\"';
      Ord('<'): Result := Result + '\u003c';
      Ord('>'): Result := Result + '\u003e';
      Ord('&'): Result := Result + '\u0026';
      10:       Result := Result + '\n';
      13:       Result := Result + '\r';
      9:        Result := Result + '\t';
    else
      if Ord(Wc) > 127 then
        Result := Result + Format('\u%.4x', [Ord(Wc)])
      else if Ord(Wc) >= 32 then
        Result := Result + Char(Ord(Wc));
    end;
  end;
end;

function TVMixWebController.Utf8ParaAnsiSeguro(const S: string): string;
var
  Decoded: string;
begin
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  try
    Decoded := Utf8ToAnsi(S);
    if Decoded <> '' then
      Result := Decoded
    else
      Result := S;
  except
    Result := S;
  end;
end;

function LerHeaderCaseInsensitive(ARequestInfo: TIdHTTPRequestInfo; const AHeaderName: string): string;
var
  I, P: Integer;
  Line, Nome: string;
begin
  Result := '';
  if (ARequestInfo = nil) or (ARequestInfo.RawHeaders = nil) then Exit;
  for I := 0 to ARequestInfo.RawHeaders.Count - 1 do
  begin
    Line := ARequestInfo.RawHeaders[I];
    P := Pos(':', Line);
    if P > 1 then
    begin
      Nome := Trim(Copy(Line, 1, P - 1));
      if SameText(Nome, AHeaderName) then
      begin
        Result := Trim(Copy(Line, P + 1, MaxInt));
        Exit;
      end;
    end;
  end;
end;

function TVMixWebController.EhLocalhostIP(const AIP: string): Boolean;
var
  Clean: string;
begin
  Clean := Trim(AIP);
  Result := (Clean = '127.0.0.1') or (Clean = '::1') or (Clean = '::ffff:127.0.0.1');
end;

function TVMixWebController.LerSegredoInternoLocal: string;
var
  BaseDir, Caminho1, Caminho2, Caminho3, CaminhoAlvo: string;
  FS: TFileStream;
  Buf: string;
begin
  if FInternalSecret <> '' then
  begin
    Result := FInternalSecret;
    Exit;
  end;

  BaseDir := ExtractFilePath(ParamStr(0));
  Caminho1 := BaseDir + 'mobile\server\.internal_secret';
  Caminho2 := ExpandFileName(BaseDir + '..\Letras Utility Mobile\server\.internal_secret');
  Caminho3 := ExpandFileName(BaseDir + '..\mobile\server\.internal_secret');
  CaminhoAlvo := '';
  if FileExists(Caminho1) then
    CaminhoAlvo := Caminho1
  else if FileExists(Caminho2) then
    CaminhoAlvo := Caminho2
  else if FileExists(Caminho3) then
    CaminhoAlvo := Caminho3;

  if CaminhoAlvo <> '' then
  begin
    try
      FS := TFileStream.Create(CaminhoAlvo, fmOpenRead or fmShareDenyNone);
      try
        if FS.Size > 0 then
        begin
          SetLength(Buf, FS.Size);
          FS.ReadBuffer(Buf[1], FS.Size);
          FInternalSecret := Trim(Buf);
        end;
      finally
        FS.Free;
      end;
    except
      FInternalSecret := '';
    end;
  end;
  Result := FInternalSecret;
end;

function TVMixWebController.ValidarBridgeLocal(ARequestInfo: TIdHTTPRequestInfo): Boolean;
var
  LocalBridgeHdr, ExpectedSecret, ProvidedSecret: string;
begin
  Result := False;
  if ARequestInfo = nil then Exit;
  if not EhLocalhostIP(ARequestInfo.RemoteIP) then Exit;
  LocalBridgeHdr := LerHeaderCaseInsensitive(ARequestInfo, 'X-Letras-Local-Bridge');
  if LocalBridgeHdr <> '1' then Exit;

  ExpectedSecret := LerSegredoInternoLocal;
  if ExpectedSecret <> '' then
  begin
    ProvidedSecret := LerHeaderCaseInsensitive(ARequestInfo, 'X-Internal-Secret');
    Result := TempoConstanteIgual(ProvidedSecret, ExpectedSecret);
  end
  else
    Result := True;
end;

function TVMixWebController.ValidarPinComRateLimit(ARequestInfo: TIdHTTPRequestInfo; out ABloqueado: Boolean): Boolean;
var
  PinReq, RemoteIP: string;
  I, Idx: Integer;
  Agora: TDateTime;
begin
  ABloqueado := False;
  if ValidarBridgeLocal(ARequestInfo) then
  begin
    Result := True;
    Exit;
  end;

  // Se o operador ainda nao configurou PIN no sistema, bloqueia comandos externos de escrita por seguranca
  if Trim(G_VMixCfg.WebCtrlPinHash) = '' then
  begin
    Result := False;
    Exit;
  end;

  RemoteIP := Trim(ARequestInfo.RemoteIP);
  Agora := Now;
  Idx := -1;
  FLock.Enter;
  try
    for I := 0 to Length(FPinRate) - 1 do
    begin
      if FPinRate[I].IP = RemoteIP then
      begin
        Idx := I;
        if (FPinRate[I].BlockedUntil > 0) and (Agora < FPinRate[I].BlockedUntil) then
        begin
          ABloqueado := True;
          Result := False;
          Exit;
        end;
        if (FPinRate[I].BlockedUntil > 0) and (Agora >= FPinRate[I].BlockedUntil) then
        begin
          FPinRate[I].Fails := 0;
          FPinRate[I].BlockedUntil := 0;
        end;
        Break;
      end;
    end;
  finally
    FLock.Leave;
  end;

  PinReq := LerHeaderCaseInsensitive(ARequestInfo, 'X-Vmix-Pin');
  if (dmDados <> nil) and (not (csDestroying in dmDados.ComponentState)) then
    Result := dmDados.VerificarPinWebController(PinReq)
  else
    Result := False;

  FLock.Enter;
  try
    if Idx < 0 then
    begin
      for I := 0 to Length(FPinRate) - 1 do
        if FPinRate[I].IP = RemoteIP then
        begin
          Idx := I;
          Break;
        end;
    end;

    if Result then
    begin
      if Idx >= 0 then
      begin
        FPinRate[Idx].Fails := 0;
        FPinRate[Idx].BlockedUntil := 0;
      end;
    end
    else
    begin
      if Idx < 0 then
      begin
        if Length(FPinRate) >= 128 then
        begin
          for I := 1 to Length(FPinRate) - 1 do
            FPinRate[I - 1] := FPinRate[I];
          Idx := Length(FPinRate) - 1;
        end
        else
        begin
          Idx := Length(FPinRate);
          SetLength(FPinRate, Idx + 1);
        end;
        FPinRate[Idx].IP := RemoteIP;
        FPinRate[Idx].Fails := 0;
        FPinRate[Idx].BlockedUntil := 0;
      end;
      Inc(FPinRate[Idx].Fails);
      if FPinRate[Idx].Fails >= 5 then
      begin
        FPinRate[Idx].BlockedUntil := Now + (60.0 / 86400.0);
        ABloqueado := True;
      end;
    end;
  finally
    FLock.Leave;
  end;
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
    SL.Add('  "streamFps": ' + FmtJsonFloat(FSnapshot.StreamFps, 1) + ',');
    SL.Add('  "streamKbps": ' + FmtJsonFloat(FSnapshot.StreamKbps, 0) + ',');
    SL.Add('  "masterPeakL": ' + FmtJsonFloat(FSnapshot.MasterPeakL, 3) + ',');
    SL.Add('  "masterPeakR": ' + FmtJsonFloat(FSnapshot.MasterPeakR, 3) + ',');
    SL.Add(Format('  "audioMuted": %s,',
      [LowerCase(BoolToStr(FLiveSnapshot.MasterAudioMuted, True))]));
    SL.Add(Format('  "telaoVisivel": %s,', [LowerCase(BoolToStr(FLiveSnapshot.TelaoVisivel, True))]));
    SL.Add(Format('  "programOwner": "%s",', [JsonEscape(FLiveSnapshot.ProgramOwner)]));
    SL.Add(Format('  "ftbGlobal": %s,', [LowerCase(BoolToStr(FLiveSnapshot.FtbGlobal, True))]));
    SL.Add(Format(
      '  "hino": {"ativo":%s,"id":%d,"titulo":"%s","slideIdx":%d,"slideTotal":%d,"blackout":%s,"soFundo":%s,' +
      '"slideKind":"%s","slideLabel":"%s","slideText":"%s","nextKind":"%s","nextLabel":"%s","nextText":"%s"},',
      [LowerCase(BoolToStr(FLiveSnapshot.HinoAtivo, True)),
       FLiveSnapshot.HinoId,
       JsonEscape(FLiveSnapshot.HinoTitulo),
       FLiveSnapshot.HinoSlideIdx,
       FLiveSnapshot.HinoSlideTotal,
       LowerCase(BoolToStr(FLiveSnapshot.HinoBlackout, True)),
       LowerCase(BoolToStr(FLiveSnapshot.HinoSoFundo, True)),
       JsonEscape(FLiveSnapshot.HinoSlideKind),
       JsonEscape(FLiveSnapshot.HinoSlideLabel),
       JsonEscape(FLiveSnapshot.HinoSlideText),
       JsonEscape(FLiveSnapshot.HinoNextKind),
       JsonEscape(FLiveSnapshot.HinoNextLabel),
       JsonEscape(FLiveSnapshot.HinoNextText)]));
    SL.Add('  "inputs": [');
    for I := 0 to Length(FSnapshot.Inputs) - 1 do
    begin
      ItemLine := Format(
        '    {"id":%d,"title":"%s","sub":"%s","prv":%s,"pgm":%s,"ov":%d,"chroma":%s,"muted":%s}',
        [FSnapshot.Inputs[I].IdMateria,
         JsonEscape(FSnapshot.Inputs[I].Titulo),
         JsonEscape(FSnapshot.Inputs[I].SubTipo),
         LowerCase(BoolToStr(FSnapshot.Inputs[I].IsPreview, True)),
         LowerCase(BoolToStr(FSnapshot.Inputs[I].IsProgram, True)),
         FSnapshot.Inputs[I].OverlayCanal,
         LowerCase(BoolToStr(FSnapshot.Inputs[I].ChromaAtivo, True)),
         LowerCase(BoolToStr(FSnapshot.Inputs[I].AudioMuted, True))]);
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
    SL.Add('.hino{display:flex;flex-wrap:wrap;gap:8px;align-items:center;justify-content:space-between;padding:10px;border-radius:8px;background:#0f172a;border:1px solid #1e293b;margin-bottom:14px}');
    SL.Add('.hino-info{flex:1;min-width:180px}.hino-btns{display:flex;gap:6px}');
    SL.Add('.hino-btns button{padding:8px 12px;font-size:12px}');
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
    SL.Add('<div class="hino" style="margin-bottom:10px">');
    SL.Add('  <div class="hino-info"><div class="lbl">AUDIO MASTER / VOLUME PROGRAM</div>');
    SL.Add('    <input id="volRng" type="range" min="0" max="100" value="100" style="width:100%;margin-top:6px" onchange="act(''set_volume'',this.value)"></div>');
    SL.Add('  <div class="hino-btns"><button id="bMuteM" onclick="act(''master_mute'','''')">MASTER MUTE</button>');
    SL.Add('    <button onclick="act(''next_input'','''')">PROXIMA &#9654;&#9654;</button></div>');
    SL.Add('</div>');
    SL.Add('<div class="hino">');
    SL.Add('  <div class="hino-info"><div class="lbl">HINOS AO VIVO</div><div id="hinoT" class="val">Nenhum hino em palco</div></div>');
    SL.Add('  <div class="hino-btns">');
    SL.Add('    <button onclick="act(''hino_prev'','''')">&#9664; Prev</button>');
    SL.Add('    <button onclick="act(''hino_next'','''')">Next &#9654;</button>');
    SL.Add('    <button id="bHinoGc" onclick="act(''hino_overlay_gc'','''')">GC Ovl 3</button>');
    SL.Add('  </div>');
    SL.Add('</div>');
    SL.Add('<div id="inp" class="inputs"></div><script>');
    SL.Add('const pEl=document.getElementById("pin");pEl.value=localStorage.getItem("lmx_pin")||"";');
    SL.Add('pEl.onchange=()=>localStorage.setItem("lmx_pin",pEl.value);');
    SL.Add('async function act(a,p){const r=await fetch(`/api/action?act=${encodeURIComponent(a)}&param=${encodeURIComponent(p)}`,');
    SL.Add('  {method:"POST",headers:{"X-Vmix-Pin":pEl.value}});');
    SL.Add('  const j=await r.json();document.getElementById("msg").textContent=j.ok?"":(j.error||"Erro");refresh();}');
    SL.Add('function escHtml(v){return String(v==null?"":v).replace(/[&<>"'']/g,function(m){return({"&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;","''":"&#39;"})[m];});}');
    SL.Add('async function refresh(){try{const r=await fetch("/api/state",{headers:{"X-Vmix-Pin":pEl.value}});const s=await r.json();');
    SL.Add('  if(!r.ok){document.getElementById("msg").textContent=s.error||("HTTP "+r.status);return;}');
    SL.Add('  document.getElementById("prvT").textContent=s.previewTitle||"-";');
    SL.Add('  document.getElementById("pgmT").textContent=s.programTitle||"-";');
    SL.Add('  ["1","2","3","4"].forEach(n=>document.getElementById("ov"+n).className=s["ov"+n]?"b-on":"");');
    SL.Add('  document.getElementById("bFtb").className="b-ftb"+(s.ftb?" b-on":"");');
    SL.Add('  document.getElementById("bRec").className="b-rec"+((s.recording||s.streaming)?" b-on":"");');
    SL.Add('  const hn=s.hino||{};const hEl=document.getElementById("hinoT");');
    SL.Add('  if(hn.id>0){hEl.textContent=(hn.titulo||"Hino")+(hn.slideTotal>0?(" ["+(hn.slideIdx+1)+"/"+hn.slideTotal+"]"):"");}');
    SL.Add('  else{hEl.textContent="Nenhum hino em palco";}');
    SL.Add('  document.getElementById("bHinoGc").className=s.ov3?"b-on":"";');
    SL.Add('  document.getElementById("bMuteM").className=s.audioMuted?"b-ftb b-on":"";');
    SL.Add('  if(!s.pinConfigured)document.getElementById("msg").textContent="Defina um PIN em Configuracoes para autorizar comandos.";');
    SL.Add('  const h=(s.inputs||[]).map(x=>{const id=Number(x.id)||0;return `<div class="card ${x.pgm?"pgm":(x.prv?"prv":"")}" data-id="${id}">`');
    SL.Add('   +`<div style="cursor:pointer" data-sel="${id}"><div class="lbl">${escHtml(x.sub)}${x.muted?" [MUTE]":""}</div><div class="val">${escHtml(x.title)}</div></div>`');
    SL.Add('   +`<div style="display:flex;gap:4px;margin-top:6px"><button style="flex:1;padding:5px" data-q="${id}" class="b-fade">Quick</button><button style="flex:1;padding:5px" data-c="${id}" class="b-cut">Cut</button></div></div>`;}).join("");');
    SL.Add('  const inp=document.getElementById("inp");inp.innerHTML=h;}catch(e){}}');
    SL.Add('document.getElementById("inp").addEventListener("click",function(e){');
    SL.Add('  const q=e.target.closest("button[data-q]");if(q){act("materia_projetar",q.getAttribute("data-q"));return;}');
    SL.Add('  const c=e.target.closest("button[data-c]");if(c){act("materia_cut",c.getAttribute("data-c"));return;}');
    SL.Add('  const b=e.target.closest(".card[data-id]");if(b)act("select_preview",b.getAttribute("data-id"));});');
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
  BloqueadoPin, PinConfigured: Boolean;
begin
  if (not FRunning) or G_WebControllerFinalized then
  begin
    AResponseInfo.ResponseNo := 503;
    AResponseInfo.CloseConnection := True;
    AResponseInfo.ContentText := 'Service Stopping';
    Exit;
  end;
  if (not G_VMixCfg.WebCtrlEnabled) and (not EhLocalhostIP(ARequestInfo.RemoteIP)) then
  begin
    AResponseInfo.ResponseNo := 403;
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    AResponseInfo.ContentText := '{"ok":false,"error":"Web Controller externo desativado nas configuracoes."}';
    Exit;
  end;
  Doc := LowerCase(Trim(ARequestInfo.Document));
  AResponseInfo.CustomHeaders.Add('Cache-Control: no-store');

  if (Doc = '') or (Doc = '/') or (Doc = '/index.html') then
  begin
    AResponseInfo.ContentType := 'text/html; charset=utf-8';
    AResponseInfo.ContentText := BuildHtmlPage;
    Exit;
  end;

  PinConfigured := Trim(G_VMixCfg.WebCtrlPinHash) <> '';

  if (Doc = '/api/tally') or (Doc = '/api/state') then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    if (not EhLocalhostIP(ARequestInfo.RemoteIP)) and PinConfigured then
    begin
      if not ValidarPinComRateLimit(ARequestInfo, BloqueadoPin) then
      begin
        if BloqueadoPin then
        begin
          AResponseInfo.ResponseNo := 429;
          AResponseInfo.ContentText := '{"ok":false,"error":"Muitas tentativas de PIN invalidas. Aguarde 60s."}';
        end
        else
        begin
          AResponseInfo.ResponseNo := 403;
          AResponseInfo.ContentText := '{"ok":false,"error":"Informe um PIN valido em X-Vmix-Pin."}';
        end;
        Exit;
      end;
    end;
    if Doc = '/api/tally' then
      AResponseInfo.ContentText := BuildTallyJson
    else
      AResponseInfo.ContentText := BuildStateJson;
    Exit;
  end;

  if Doc = '/api/action' then
  begin
    AResponseInfo.ContentType := 'application/json; charset=utf-8';
    if not SameText(ARequestInfo.Command, 'POST') then
    begin
      AResponseInfo.ResponseNo := 405;
      AResponseInfo.ContentText := '{"ok":false,"error":"Metodo HTTP invalido. Use POST."}';
      Exit;
    end;
    if not ValidarPinComRateLimit(ARequestInfo, BloqueadoPin) then
    begin
      if BloqueadoPin then
      begin
        AResponseInfo.ResponseNo := 429;
        AResponseInfo.ContentText := '{"ok":false,"error":"Muitas tentativas de PIN invalidas. Aguarde 60s."}';
      end
      else
      begin
        AResponseInfo.ResponseNo := 403;
        AResponseInfo.ContentText := '{"ok":false,"error":"PIN invalido ou nao configurado."}';
      end;
      Exit;
    end;

    Act := LowerCase(Trim(ARequestInfo.Params.Values['act']));
    Param := Utf8ParaAnsiSeguro(Trim(ARequestInfo.Params.Values['param']));
    Act := StringReplace(StringReplace(Act, #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]);
    Param := StringReplace(StringReplace(Param, #13, ' ', [rfReplaceAll]), #10, ' ', [rfReplaceAll]);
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
    if not G_VMixCfg.WebCtrlEnabled then
      Binding.IP := '127.0.0.1'
    else if Trim(G_VMixCfg.WebCtrlBindHost) <> '' then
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

procedure TVMixWebController.AtualizarNotifyHwnd(AHwnd: HWND);
begin
  if (AHwnd <> 0) and IsWindow(AHwnd) then
    FNotifyHwnd := AHwnd;
end;

function TVMixWebController.TemAcoesPendentes: Boolean;
begin
  FLock.Enter;
  try
    Result := (FActionQueue <> nil) and (FActionQueue.Count > 0);
  finally
    FLock.Leave;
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

procedure TVMixWebController.AtualizarLiveSnapshot(const ALive: TMobileLiveSnapshot);
begin
  FLock.Enter;
  try
    FLiveSnapshot := ALive;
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
  G_WebControllerFinalized := True;
  FreeAndNil(G_WebController);

end.
