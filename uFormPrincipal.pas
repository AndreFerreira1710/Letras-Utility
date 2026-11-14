unit uFormPrincipal;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, IB_Components, IB_Access, IB_Session,
  uWebButton, uWebLabel, uWebPanel, uWebInput, uWebTabBar, uWebController;

const
  WM_TELEMETRIA_DONE = WM_APP + 247;

type
  TFilaMateriaItem = record
    IdMateria: Integer;
    Titulo: string;
    Tipo: string;
    AudioAtivo: Boolean;
    LoopAtivo: Boolean;
    DuracaoSeg: Integer;
    ArquivoExiste: Boolean;
  end;

  TRecenteCultoItem = record
    IdRegistro: Integer;
    EhEstudo: Boolean;
    Titulo: string;
    Subtitulo: string;
  end;

  THinarioDistItem = record
    Pasta: string;
    PastaRaw: string;
    Total: Integer;
  end;

  TSistemaKPIs = record
    DbConectado: Boolean;
    DbLatenciaMs: Cardinal;
    DbTamanhoMB: Double;
    ReleaseBanco: Integer;
    VersaoSistema: string;
    TotalHinos: Integer;
    QtdHinarios: Integer;
    QtdHinariosAtivos: Integer;
    HinosSemLetra: Integer;
    TotalMensagensWMB: Integer;
    TotalParagrafosWMB: Integer;
    TotalVersiculosBiblia: Integer;
    TotalEstudos: Integer;
    TotalEstudosItens: Integer;
    TotalMaterias: Integer;
    MateriasVideo: Integer;
    MateriasImagem: Integer;
    MateriasDuracaoSeg: Integer;
    MateriasAusentes: Integer;
    TotalDestaques: Integer;
    TotalSnippets: Integer;
    UltimoDestaqueData: string;
    UltimoDestaquePregador: string;
    OperadoresAtivos: Integer;
    FalhasLoginHoje: Integer;
    QtdMonitores: Integer;
    MonitorTelaoTexto: string;
    TelaoAoVivo: Boolean;
    PastaHinosOk: Boolean;
    PastaDestaquesOk: Boolean;
    ScriptsHinoOk: Boolean;
    IndiceWmbFtsOk: Boolean;
    IndiceWmbMB: Double;
    GeminiApiKeyOk: Boolean;
    AtualizadoEm: TDateTime;
    FilaMaterias: array[0..4] of TFilaMateriaItem;
    QtdFilaItens: Integer;
    Recentes: array[0..3] of TRecenteCultoItem;
    QtdRecentes: Integer;
    HinariosDist: array[0..3] of THinarioDistItem;
    QtdHinariosDist: Integer;
    UltimoLogUsuario: string;
    UltimoLogAcao: string;
    UltimoLogHora: string;
  end;

  TFormPrincipal = class(TForm)
    pnlHeader: TWebPanel;
    imgLogo: TImage;
    lblAppTitulo: TWebLabel;
    lblAppSub: TWebLabel;
    lblOperadorInfo: TWebLabel;
    lblPerfilInfo: TWebLabel;
    btnFecharAba: TWebButton;
    btnLogout: TWebButton;
    tabBarPrincipal: TWebTabBar;
    pgcAbas: TPageControl;
    tabPrincipal: TTabSheet;
    pnlCardDedicatoria: TWebPanel;
    pnlBordaDedicatoria: TWebPanel;
    lblTagDedicatoria: TWebLabel;
    lblRefDedicatoria: TWebLabel;
    lblTextoDedicatoria: TWebLabel;
    btnProximaMensagem: TWebButton;
    pnlKpiStrip: TWebPanel;
    pnlKpiHinos: TWebPanel;
    pbKpiDotHinos: TPaintBox;
    lblKpiTitHinos: TWebLabel;
    lblKpiValHinos: TWebLabel;
    lblKpiSubHinos: TWebLabel;
    pnlKpiBiblia: TWebPanel;
    pbKpiDotBiblia: TPaintBox;
    lblKpiTitBiblia: TWebLabel;
    lblKpiValBiblia: TWebLabel;
    lblKpiSubBiblia: TWebLabel;
    pnlKpiMaterias: TWebPanel;
    pbKpiDotMaterias: TPaintBox;
    lblKpiTitMaterias: TWebLabel;
    lblKpiValMaterias: TWebLabel;
    lblKpiSubMaterias: TWebLabel;
    pnlKpiDestaques: TWebPanel;
    pbKpiDotDestaques: TPaintBox;
    lblKpiTitDestaques: TWebLabel;
    lblKpiValDestaques: TWebLabel;
    lblKpiSubDestaques: TWebLabel;
    pnlKpiSaude: TWebPanel;
    pbKpiDotSaude: TPaintBox;
    lblKpiTitSaude: TWebLabel;
    lblKpiValSaude: TWebLabel;
    lblKpiSubSaude: TWebLabel;
    pnlModulos: TWebPanel;
    pnlTileHinos: TWebPanel;
    lblIconHinos: TWebLabel;
    lblTituloHinos: TWebLabel;
    lblDescHinos: TWebLabel;
    btnAbrirHinos: TWebButton;
    pnlTileMaterias: TWebPanel;
    lblIconMaterias: TWebLabel;
    lblTituloMaterias: TWebLabel;
    lblDescMaterias: TWebLabel;
    btnAbrirMaterias: TWebButton;
    pnlTileDestaques: TWebPanel;
    lblIconDestaques: TWebLabel;
    lblTituloDestaques: TWebLabel;
    lblDescDestaques: TWebLabel;
    btnAbrirDestaques: TWebButton;
    pnlTileConfig: TWebPanel;
    lblIconConfig: TWebLabel;
    lblTituloConfig: TWebLabel;
    lblDescConfig: TWebLabel;
    btnAbrirConfig: TWebButton;
    pnlTileBiblia: TWebPanel;
    lblIconBiblia: TWebLabel;
    lblTituloBiblia: TWebLabel;
    lblDescBiblia: TWebLabel;
    btnAbrirBiblia: TWebButton;
    pnlStatus: TWebPanel;
    pbStatusPills: TPaintBox;
    btnAtualizarStatus: TWebButton;
    lblHora: TWebLabel;
    tmrRelogio: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure btnLogoutClick(Sender: TObject);
    procedure btnFecharAbaClick(Sender: TObject);
    procedure btnProximaMensagemClick(Sender: TObject);
    procedure btnAbrirHinosClick(Sender: TObject);
    procedure btnAbrirBibliaClick(Sender: TObject);
    procedure btnAbrirMateriasClick(Sender: TObject);
    procedure btnAbrirDestaquesClick(Sender: TObject);
    procedure btnAbrirConfigClick(Sender: TObject);
    procedure btnAtualizarStatusClick(Sender: TObject);
    procedure pgcAbasChange(Sender: TObject);
    procedure pbKpiDotPaint(Sender: TObject);
    procedure pbStatusPillsPaint(Sender: TObject);
    procedure tmrRelogioTimer(Sender: TObject);
  private
    FKPIs: TSistemaKPIs;
    FKpiDotCor: array[1..5] of TColor;
    FKpiDotHalo: array[1..5] of TColor;
    FTickStatus: Integer;
    FBentoAtivo: Boolean;
    FpnlBoxModulos: TWebPanel;
    FpnlBoxRecentes: TWebPanel;
    FpnlBoxAcervo: TWebPanel;
    FpnlBoxChecklist: TWebPanel;
    FpnlBoxFila: TWebPanel;
    FpbModulosHdr: TPaintBox;
    FpbChecklist: TPaintBox;
    FpbFila: TPaintBox;
    FpbRecentes: TPaintBox;
    FpbAcervo: TPaintBox;
    FlblMetaHinos: TWebLabel;
    FlblMetaBiblia: TWebLabel;
    FlblMetaMaterias: TWebLabel;
    FlblMetaDestaques: TWebLabel;
    FbtnQuickNovoDestaque: TWebButton;
    FbtnQuickEstudos: TWebButton;
    FbtnAbrirFilaCompleta: TWebButton;
    FbtnAbrirAgenda: TWebButton;
    FCheckRects: array[0..3] of TRect;
    FCheckHover: Integer;
    FFilaRects: array[0..4] of TRect;
    FFilaVisCount: Integer;
    FFilaHover: Integer;
    FRecentesRects: array[0..3] of TRect;
    FRecentesVisCount: Integer;
    FRecentesHover: Integer;
    FAcervoBarRects: array[0..3] of TRect;
    FAcervoBarCount: Integer;
    FAcervoLogRect: TRect;
    FAcervoHover: Integer;
    FTelemetriaGen: Integer;
    FTelemetriaEmAndamento: Boolean;
    FTelemetriaUltimoTick: Cardinal;
    procedure ConfigurarTemaEstiloA;
    procedure InicializarBentoCockpit;
    procedure LimparHoverBento;
    procedure BentoContainerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure CarregarMensagemDoDia;
    procedure AtualizarStatusTelaoInstantaneo;
    procedure WMTelemetriaDone(var Msg: TMessage); message WM_TELEMETRIA_DONE;
    procedure AplicarKPIsNaInterface;
    procedure AtualizarStatus(AForcar: Boolean = False);
    procedure AjustarLayoutKPIs;
    procedure AjustarLayoutModulos;
    procedure DefinirEstadoCardKPI(AIndice: Integer; ADotCor, ADotHalo: TColor;
      const AValor, ASubtexto, AHint: string; ASubCor: TColor;
      ACard: TWebPanel; ALblVal, ALblSub: TWebLabel; APbDot: TPaintBox);
    procedure AbrirConfigCaminhos;
    procedure AbrirConfigAuditoriaOuCaminhos;
    procedure AbrirBibliaAba(AIdx: Integer);
    procedure QuickNovoDestaqueClick(Sender: TObject);
    procedure QuickEstudosClick(Sender: TObject);
    procedure btnAbrirAgendaClick(Sender: TObject);
    procedure pbModulosHdrPaint(Sender: TObject);
    procedure pbChecklistPaint(Sender: TObject);
    procedure pbChecklistMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbChecklistMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbFilaPaint(Sender: TObject);
    procedure pbFilaMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbFilaMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbRecentesPaint(Sender: TObject);
    procedure pbRecentesMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbRecentesMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbAcervoPaint(Sender: TObject);
    procedure pbAcervoMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbAcervoMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WMVmixWebAction(var Msg: TMessage); message WM_VMIX_WEB_ACTION;
    procedure FormGlobalKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnGlobalStudioAction(const AAcao, AParam: string);
  public
    property TelemetryKPIs: TSistemaKPIs read FKPIs write FKPIs;
    procedure RefreshCockpitUI;
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

uses
  udmDados,
  uFormLogin,
  uFormHinos,
  uFormBibliaMens,
  uFormMaterias,
  uFormDestaques,
  uFormCadDestaque,
  uFormConfiguracoes,
  uFormExibicao,
  uAtualizaRelease,
  uAbas,
  uWebDialog,
  uVMixContracts,
  uShortcutsMidi,
  uProjectionManager,
  uFormAgendaCulto;

{$R *.dfm}

const
  CLR_DOT_BLUE_FG    = $00EB6325; // #2563EB
  CLR_DOT_BLUE_BG    = $00FEE2DB; // #DBEAFE
  CLR_DOT_AMBER_FG   = $000677D9; // #D97706
  CLR_DOT_AMBER_BG   = $00C7F3FE; // #FEF3C7
  CLR_DOT_INDIGO_FG  = $00E5464F; // #4F46E5
  CLR_DOT_INDIGO_BG  = $00FFF2EE; // #EEF2FF
  CLR_DOT_EMERALD_FG = $00699605; // #059669
  CLR_DOT_EMERALD_BG = $00E5FCD1; // #D1FAE5
  CLR_DOT_RED_FG     = $002626DC; // #DC2626
  CLR_DOT_RED_BG     = $00E2E2FE; // #FEE2E2

function BmpBufferParaCanvas(APaintBox: TPaintBox; out ABmp: TBitmap;
  ABgColor: TColor = clWhite): TCanvas;
begin
  ABmp := TBitmap.Create;
  ABmp.PixelFormat := pf24bit;
  ABmp.Width := APaintBox.ClientWidth;
  ABmp.Height := APaintBox.ClientHeight;
  ABmp.Canvas.Brush.Color := ABgColor;
  ABmp.Canvas.Brush.Style := bsSolid;
  ABmp.Canvas.FillRect(Rect(0, 0, ABmp.Width, ABmp.Height));
  Result := ABmp.Canvas;
end;

function TextoAnsiParaWide(const S: string): WideString;
var
  I: Integer;
begin
  Result := '';
  I := 1;
  while I <= Length(S) do
  begin
    if (I < Length(S)) and (S[I] = '-') and (S[I + 1] = '>') then
    begin
      Result := Result + WideChar($2192);
      Inc(I, 2);
    end
    else
    begin
      Result := Result + WideString(S[I]);
      Inc(I);
    end;
  end;
end;

procedure BentoDrawText(C: TCanvas; const ATexto: string; R: TRect; Flags: UINT);
var
  W: WideString;
begin
  if (C = nil) or (ATexto = '') then Exit;
  C.Brush.Style := bsClear;
  W := TextoAnsiParaWide(ATexto);
  DrawTextW(C.Handle, PWideChar(W), Length(W), R, Flags or DT_NOPREFIX);
end;

function BentoMedirTextoW(C: TCanvas; const ATexto: string): Integer;
var
  R: TRect;
  W: WideString;
begin
  Result := 0;
  if ATexto = '' then Exit;
  W := TextoAnsiParaWide(ATexto);
  R := Rect(0, 0, 0, 0);
  DrawTextW(C.Handle, PWideChar(W), Length(W), R, DT_CALCRECT or DT_SINGLELINE or DT_NOPREFIX);
  Result := R.Right - R.Left;
end;

function BentoDrawPill(C: TCanvas; X, Y, H: Integer; const ATexto: string;
  ABg, ABorder, ATxt: TColor; ADot: TColor = clNone): Integer;
var
  PadX, DotSpace, TW, PW, Rad, MidY: Integer;
  PR, TR: TRect;
begin
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  TW := BentoMedirTextoW(C, ATexto);
  PadX := 8;
  if ADot <> clNone then DotSpace := 11 else DotSpace := 0;
  PW := TW + (PadX * 2) + DotSpace;
  Result := PW;

  if H <= 22 then Rad := 6 else Rad := 8;
  PR := Rect(X, Y, X + PW, Y + H);
  DrawSmoothRoundRect(C, PR, Rad, ABg, ABorder, 1);

  if ADot <> clNone then
  begin
    MidY := (PR.Top + PR.Bottom) div 2;
    DrawSmoothRoundRect(C, Rect(X + PadX - 1, MidY - 3, X + PadX + 5, MidY + 3), 3, ADot, clNone, 0);
  end;

  C.Font.Color := ATxt;
  TR := Rect(X + PadX + DotSpace, PR.Top, PR.Right - PadX, PR.Bottom);
  BentoDrawText(C, ATexto, TR, DT_LEFT or DT_VCENTER or DT_SINGLELINE);
end;

function BentoDrawPillRight(C: TCanvas; RightEdge, Y, H: Integer; const ATexto: string;
  ABg, ABorder, ATxt: TColor; ADot: TColor = clNone): Integer;
var
  PadX, DotSpace, TW, PW: Integer;
begin
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  TW := BentoMedirTextoW(C, ATexto);
  PadX := 8;
  if ADot <> clNone then DotSpace := 11 else DotSpace := 0;
  PW := TW + (PadX * 2) + DotSpace;
  Result := BentoDrawPill(C, RightEdge - PW, Y, H, ATexto, ABg, ABorder, ATxt, ADot);
end;

procedure BentoDrawHeader(C: TCanvas; W: Integer; const ATitulo, ABadge: string;
  ABg, ABorder, ATxt: TColor; out ContentTop: Integer);
var
  PillW: Integer;
  TR: TRect;
begin
  PillW := 0;
  if ABadge <> '' then
    PillW := BentoDrawPillRight(C, W - 2, 1, 20, ABadge, ABg, ABorder, ATxt);

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(71, 85, 105);
  TR := Rect(2, 1, W - PillW - 10, 22);
  BentoDrawText(C, UpperCase(ATitulo), TR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  C.Pen.Color := RGB(234, 240, 247);
  C.Pen.Width := 1;
  C.MoveTo(0, 24);
  C.LineTo(W, 24);
  ContentTop := 29;
end;

function BentoHitRect(const ARects: array of TRect; ACount, X, Y: Integer): Integer;
var
  I: Integer;
  Pt: TPoint;
begin
  Result := -1;
  Pt := Point(X, Y);
  for I := 0 to ACount - 1 do
  begin
    if (I <= High(ARects)) and PtInRect(ARects[I], Pt) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

{$WARN SYMBOL_PLATFORM OFF}
function ObterTamanhoArquivoBytes(const ACaminho: string): Int64;
var
  SR: TSearchRec;
begin
  Result := 0;
  if (Trim(ACaminho) <> '') and (FindFirst(ACaminho, faAnyFile, SR) = 0) then
  begin
    try
      Result := (Int64(SR.FindData.nFileSizeHigh) shl 32) or SR.FindData.nFileSizeLow;
    finally
      SysUtils.FindClose(SR);
    end;
  end;
end;
{$WARN SYMBOL_PLATFORM ON}

function FormatarMilhar(AValor: Integer): string;
begin
  Result := FormatFloat('#,##0', AValor);
end;

function FormatarDuracaoCurta(ATotalSeg: Integer): string;
var
  H, M, S: Integer;
begin
  if ATotalSeg <= 0 then
  begin
    Result := '0s';
    Exit;
  end;
  H := ATotalSeg div 3600;
  M := (ATotalSeg mod 3600) div 60;
  S := ATotalSeg mod 60;
  if H > 0 then
    Result := Format('%dh%2.2dm', [H, M])
  else if M > 0 then
    Result := Format('%dm%2.2ds', [M, S])
  else
    Result := Format('%ds', [S]);
end;

function ContarItensPipe(const S: string): Integer;
var
  Resto, Item: string;
  P: Integer;
begin
  Result := 0;
  Resto := Trim(S);
  if Resto = '' then Exit;
  Resto := Resto + '|';
  while Length(Resto) > 0 do
  begin
    P := Pos('|', Resto);
    if P <= 0 then Break;
    Item := Trim(Copy(Resto, 1, P - 1));
    if Item <> '' then
      Inc(Result);
    Delete(Resto, 1, P);
  end;
end;

function LerEnvVar(const ANome: string): string;
var
  Buf: array[0..511] of Char;
  Len: DWORD;
begin
  Result := '';
  Len := Windows.GetEnvironmentVariable(PChar(ANome), Buf, SizeOf(Buf));
  if (Len > 0) and (Len < SizeOf(Buf)) then
    Result := Trim(StrPas(Buf));
end;

function VerificarChaveGemini(const AAppDir: string): Boolean;
var
  IniPath, Linha, Chave, Valor: string;
  SL: TStringList;
  I, P: Integer;
begin
  Result := (LerEnvVar('GEMINI_API_KEY') <> '') or (LerEnvVar('GOOGLE_API_KEY') <> '');
  if Result then Exit;

  IniPath := IncludeTrailingPathDelimiter(AAppDir) + 'LetrasConfig.ini';
  if not FileExists(IniPath) then Exit;

  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(IniPath);
      for I := 0 to SL.Count - 1 do
      begin
        Linha := Trim(SL[I]);
        if (Linha = '') or (Linha[1] = '[') or (Linha[1] = ';') then
          Continue;
        P := Pos('=', Linha);
        if P > 0 then
        begin
          Chave := Trim(Copy(Linha, 1, P - 1));
          Valor := Trim(Copy(Linha, P + 1, MaxInt));
          if (SameText(Chave, 'GeminiApiKey') or SameText(Chave, 'ApiKey')) and (Valor <> '') then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
    except
    end;
  finally
    SL.Free;
  end;
end;

type
  TTelemetriaSnapInput = record
    DbConectadoInicial: Boolean;
    FbServer: string;
    FbPath: string;
    FbUser: string;
    FbPass: string;
    AppDir: string;
    PastaHinos: string;
    PastaDestaques: string;
    SelPipe: string;
  end;

  TTelemetriaPayload = class
  public
    KPIs: TSistemaKPIs;
  end;

  TTelemetriaThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FIn: TTelemetriaSnapInput;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer;
      const AInput: TTelemetriaSnapInput);
  end;

constructor TTelemetriaThread.Create(AOwnerWnd: HWND; AGeneration: Integer;
  const AInput: TTelemetriaSnapInput);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGeneration := AGeneration;
  FIn := AInput;
  Resume;
end;

procedure TTelemetriaThread.Execute;
var
  Payload: TTelemetriaPayload;
  Sess: TIB_Session;
  Conn: TIB_Connection;
  Trans: TIB_Transaction;
  qr: TIB_Query;
  Tabs: TStringList;
  I, DurMat, QtdItens: Integer;
  T0: Cardinal;
  CaminhoMat, TipoMat, TitMat, PastaRaw, NomePasta, DtTxt, Preg, TitTxt: string;

  function HasTab(const ATabName: string): Boolean;
  begin
    Result := (Tabs <> nil) and (Tabs.IndexOf(UpperCase(Trim(ATabName))) >= 0);
  end;

  function ExecScalarInt(const ASQL: string): Integer;
  begin
    Result := 0;
    try
      qr.Close;
      qr.SQL.Text := ASQL;
      qr.Open;
      if not qr.IsEmpty then
        Result := qr.Fields[0].AsInteger;
      qr.Close;
    except
      Result := 0;
    end;
  end;
begin
  Payload := TTelemetriaPayload.Create;
  FillChar(Payload.KPIs, SizeOf(TSistemaKPIs), 0);
  Payload.KPIs.VersaoSistema := VERSAO_SISTEMA_ATUAL;
  Payload.KPIs.ReleaseBanco := ULTIMA_RELEASE_CODIGO;
  Payload.KPIs.DbConectado := FIn.DbConectadoInicial;
  Payload.KPIs.DbTamanhoMB := ObterTamanhoArquivoBytes(FIn.FbPath) / (1024.0 * 1024.0);
  Payload.KPIs.PastaHinosOk := (Trim(FIn.PastaHinos) <> '') and DirectoryExists(FIn.PastaHinos);
  Payload.KPIs.PastaDestaquesOk := (Trim(FIn.PastaDestaques) <> '') and DirectoryExists(FIn.PastaDestaques);
  Payload.KPIs.ScriptsHinoOk := FileExists(FIn.AppDir + 'template_hino.pptx') and FileExists(FIn.AppDir + 'index_hinos.ps1');
  Payload.KPIs.IndiceWmbFtsOk := FileExists(FIn.AppDir + 'DATA\wmb_index.db');
  Payload.KPIs.IndiceWmbMB := ObterTamanhoArquivoBytes(FIn.AppDir + 'DATA\wmb_index.db') / (1024.0 * 1024.0);
  Payload.KPIs.GeminiApiKeyOk := VerificarChaveGemini(FIn.AppDir);
  Payload.KPIs.AtualizadoEm := Now;

  if (not Terminated) and IsWindow(FOwnerWnd) and FIn.DbConectadoInicial and (Trim(FIn.FbPath) <> '') then
  begin
    Tabs := TStringList.Create;
    Tabs.Sorted := True;
    Tabs.Duplicates := dupIgnore;
    Sess := TIB_Session.Create(nil);
    try
      Conn := TIB_Connection.Create(Sess);
      Trans := TIB_Transaction.Create(Sess);
      qr := TIB_Query.Create(Sess);
      try
        Conn.Protocol := cpTCP_IP;
        Conn.Server := FIn.FbServer;
        Conn.Path := FIn.FbPath;
        Conn.Username := FIn.FbUser;
        Conn.Password := FIn.FbPass;
        Conn.CharSet := 'WIN1252';
        Trans.IB_Connection := Conn;
        Trans.Isolation := tiCommitted;
        qr.IB_Connection := Conn;
        qr.IB_Transaction := Trans;

        try
          T0 := GetTickCount;
          Conn.Connect;
          Payload.KPIs.DbConectado := Conn.Connected;
          Payload.KPIs.DbLatenciaMs := GetTickCount - T0;
        except
          Payload.KPIs.DbConectado := False;
        end;

        if Payload.KPIs.DbConectado and (not Terminated) and IsWindow(FOwnerWnd) then
        begin
          try
            qr.Close;
            qr.SQL.Text := 'SELECT TRIM(RDB$RELATION_NAME) FROM RDB$RELATIONS WHERE COALESCE(RDB$SYSTEM_FLAG, 0) = 0';
            qr.Open;
            while not qr.Eof do
            begin
              Tabs.Add(UpperCase(Trim(qr.Fields[0].AsString)));
              qr.Next;
            end;
            qr.Close;
          except
          end;

          try
            qr.Close;
            qr.SQL.Text :=
              'SELECT COUNT(*) AS TOTAL, COUNT(DISTINCT PASTA) AS QTD_HINARIOS, ' +
              'COALESCE(SUM(CASE WHEN LETRA_TEXTO IS NULL OR CHAR_LENGTH(LETRA_TEXTO) = 0 THEN 1 ELSE 0 END), 0) AS SEM_LETRA ' +
              'FROM HINOS';
            qr.Open;
            if not qr.IsEmpty then
            begin
              Payload.KPIs.TotalHinos := qr.FieldByName('TOTAL').AsInteger;
              Payload.KPIs.QtdHinarios := qr.FieldByName('QTD_HINARIOS').AsInteger;
              Payload.KPIs.HinosSemLetra := qr.FieldByName('SEM_LETRA').AsInteger;
            end;
            qr.Close;
          except
            try
              qr.Close;
              qr.SQL.Text := 'SELECT COUNT(*) AS TOTAL, COUNT(DISTINCT PASTA) AS QTD_HINARIOS FROM HINOS';
              qr.Open;
              if not qr.IsEmpty then
              begin
                Payload.KPIs.TotalHinos := qr.FieldByName('TOTAL').AsInteger;
                Payload.KPIs.QtdHinarios := qr.FieldByName('QTD_HINARIOS').AsInteger;
              end;
              qr.Close;
            except
            end;
          end;

          Payload.KPIs.QtdHinariosAtivos := ContarItensPipe(FIn.SelPipe);
          if Payload.KPIs.QtdHinariosAtivos <= 0 then
            Payload.KPIs.QtdHinariosAtivos := Payload.KPIs.QtdHinarios;

          if HasTab('WMB_MENSAGENS') then
          begin
            try
              qr.Close;
              qr.SQL.Text := 'SELECT COUNT(*) AS QTD_MSG, COALESCE(SUM(QTD_PARAGRAFOS), 0) AS QTD_PAR FROM WMB_MENSAGENS';
              qr.Open;
              if not qr.IsEmpty then
              begin
                Payload.KPIs.TotalMensagensWMB := qr.FieldByName('QTD_MSG').AsInteger;
                Payload.KPIs.TotalParagrafosWMB := qr.FieldByName('QTD_PAR').AsInteger;
              end;
              qr.Close;
            except
            end;
          end;

          if HasTab('BIBLIA_VERSICULOS') then
            Payload.KPIs.TotalVersiculosBiblia := ExecScalarInt('SELECT COUNT(*) FROM BIBLIA_VERSICULOS');
          if HasTab('ESTUDOS') then
            Payload.KPIs.TotalEstudos := ExecScalarInt('SELECT COUNT(*) FROM ESTUDOS');
          if HasTab('ESTUDOS_ITENS') then
            Payload.KPIs.TotalEstudosItens := ExecScalarInt('SELECT COUNT(*) FROM ESTUDOS_ITENS');

          try
            qr.Close;
            try
              qr.SQL.Text :=
                'SELECT ID_MATERIA, TITULO, CAMINHO_ARQUIVO, TIPO, ' +
                'COALESCE(DURACAO_SEG, 0) AS DURACAO_SEG, ' +
                'COALESCE(AUDIO_ATIVO, ''S'') AS AUDIO_ATIVO, ' +
                'COALESCE(LOOP_ATIVO, ''N'') AS LOOP_ATIVO ' +
                'FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';
              qr.Open;
            except
              qr.Close;
              qr.SQL.Text :=
                'SELECT ID_MATERIA, TITULO, CAMINHO_ARQUIVO, TIPO, 0 AS DURACAO_SEG, ' +
                '''S'' AS AUDIO_ATIVO, ''N'' AS LOOP_ATIVO FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';
              qr.Open;
            end;
            while (not qr.Eof) and (not Terminated) do
            begin
              Inc(Payload.KPIs.TotalMaterias);
              TipoMat := UpperCase(Trim(qr.FieldByName('TIPO').AsString));
              if Pos('VIDEO', TipoMat) > 0 then
                Inc(Payload.KPIs.MateriasVideo)
              else
                Inc(Payload.KPIs.MateriasImagem);

              DurMat := qr.FieldByName('DURACAO_SEG').AsInteger;
              Payload.KPIs.MateriasDuracaoSeg := Payload.KPIs.MateriasDuracaoSeg + DurMat;
              CaminhoMat := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
              if (CaminhoMat = '') or (not FileExists(CaminhoMat)) then
                Inc(Payload.KPIs.MateriasAusentes);

              if Payload.KPIs.QtdFilaItens < 5 then
              begin
                I := Payload.KPIs.QtdFilaItens;
                TitMat := Trim(qr.FieldByName('TITULO').AsString);
                if TitMat = '' then TitMat := ExtractFileName(CaminhoMat);
                if TitMat = '' then TitMat := Format('Item #%d', [Payload.KPIs.TotalMaterias]);
                Payload.KPIs.FilaMaterias[I].IdMateria := qr.FieldByName('ID_MATERIA').AsInteger;
                Payload.KPIs.FilaMaterias[I].Titulo := TitMat;
                Payload.KPIs.FilaMaterias[I].Tipo := TipoMat;
                Payload.KPIs.FilaMaterias[I].AudioAtivo := UpperCase(Trim(qr.FieldByName('AUDIO_ATIVO').AsString)) <> 'N';
                Payload.KPIs.FilaMaterias[I].LoopAtivo := UpperCase(Trim(qr.FieldByName('LOOP_ATIVO').AsString)) = 'S';
                Payload.KPIs.FilaMaterias[I].DuracaoSeg := DurMat;
                Payload.KPIs.FilaMaterias[I].ArquivoExiste := (CaminhoMat <> '') and FileExists(CaminhoMat);
                Inc(Payload.KPIs.QtdFilaItens);
              end;
              qr.Next;
            end;
            qr.Close;
          except
          end;

          Payload.KPIs.TotalDestaques := ExecScalarInt('SELECT COUNT(*) FROM DESTAQUES');
          try
            qr.Close;
            qr.SQL.Text := 'SELECT FIRST 1 PREGADOR, DATA_CULTO FROM DESTAQUES ORDER BY DATA_CULTO DESC, ID_DESTAQUE DESC';
            qr.Open;
            if not qr.IsEmpty then
            begin
              if not qr.FieldByName('DATA_CULTO').IsNull then
                Payload.KPIs.UltimoDestaqueData := FormatDateTime('dd/mm', qr.FieldByName('DATA_CULTO').AsDateTime);
              Payload.KPIs.UltimoDestaquePregador := Trim(qr.FieldByName('PREGADOR').AsString);
            end;
            qr.Close;
          except
          end;

          if HasTab('SNIPPETS_CULTOS') then
            Payload.KPIs.TotalSnippets := ExecScalarInt('SELECT COUNT(*) FROM SNIPPETS_CULTOS');

          Payload.KPIs.OperadoresAtivos := ExecScalarInt('SELECT COUNT(*) FROM OPERADORES WHERE ATIVO = ''S''');

          if HasTab('LOG_SISTEMA') then
          begin
            Payload.KPIs.FalhasLoginHoje := ExecScalarInt(
              'SELECT COUNT(*) FROM LOG_SISTEMA WHERE ACAO = ''LOGIN_FALHA'' AND DATA_HORA >= CURRENT_DATE');
            try
              qr.Close;
              qr.SQL.Text := 'SELECT FIRST 1 USUARIO, MODULO, ACAO, DATA_HORA FROM LOG_SISTEMA ORDER BY ID_LOG DESC';
              qr.Open;
              if not qr.IsEmpty then
              begin
                Payload.KPIs.UltimoLogUsuario := Trim(qr.FieldByName('USUARIO').AsString);
                Payload.KPIs.UltimoLogAcao := Trim(qr.FieldByName('ACAO').AsString);
                if not qr.FieldByName('DATA_HORA').IsNull then
                  Payload.KPIs.UltimoLogHora := FormatDateTime('hh:nn', qr.FieldByName('DATA_HORA').AsDateTime);
              end;
              qr.Close;
            except
            end;
          end;

          if HasTab('CONTROLE_VERSAO') then
          begin
            try
              qr.Close;
              qr.SQL.Text := 'SELECT FIRST 1 ULTIMA_RELEASE, VERSAO_SISTEMA FROM CONTROLE_VERSAO WHERE ID_CONTROLE = 1';
              qr.Open;
              if not qr.IsEmpty then
              begin
                Payload.KPIs.ReleaseBanco := qr.FieldByName('ULTIMA_RELEASE').AsInteger;
                if Trim(qr.FieldByName('VERSAO_SISTEMA').AsString) <> '' then
                  Payload.KPIs.VersaoSistema := Trim(qr.FieldByName('VERSAO_SISTEMA').AsString);
              end;
              qr.Close;
            except
            end;
          end;

          // Cockpit: Ultimos Destaques (FIRST 2)
          try
            qr.Close;
            qr.SQL.Text :=
              'SELECT FIRST 2 ID_DESTAQUE, TITULO, PREGADOR, DATA_CULTO FROM DESTAQUES ' +
              'ORDER BY DATA_CULTO DESC, ID_DESTAQUE DESC';
            qr.Open;
            while (not qr.Eof) and (Payload.KPIs.QtdRecentes < 2) do
            begin
              DtTxt := '';
              if not qr.FieldByName('DATA_CULTO').IsNull then
                DtTxt := FormatDateTime('dd/mm', qr.FieldByName('DATA_CULTO').AsDateTime);
              Preg := Trim(qr.FieldByName('PREGADOR').AsString);
              TitTxt := Trim(qr.FieldByName('TITULO').AsString);

              I := Payload.KPIs.QtdRecentes;
              Payload.KPIs.Recentes[I].IdRegistro := qr.FieldByName('ID_DESTAQUE').AsInteger;
              Payload.KPIs.Recentes[I].EhEstudo := False;
              if TitTxt <> '' then
                Payload.KPIs.Recentes[I].Titulo := TitTxt
              else if (DtTxt <> '') and (Preg <> '') then
                Payload.KPIs.Recentes[I].Titulo := Format('Culto %s %s %s', [DtTxt, #149, Preg])
              else
                Payload.KPIs.Recentes[I].Titulo := 'Culto ' + DtTxt;

              if Preg <> '' then
                Payload.KPIs.Recentes[I].Subtitulo := Trim(Format('%s %s Pregador: %s', [DtTxt, #149, Preg]))
              else
                Payload.KPIs.Recentes[I].Subtitulo := 'Destaque salvo ' + DtTxt;
              Inc(Payload.KPIs.QtdRecentes);
              qr.Next;
            end;
            qr.Close;
          except
          end;

          // Cockpit: Estudos recentes (FIRST 2)
          if HasTab('ESTUDOS') then
          begin
            try
              qr.Close;
              if HasTab('ESTUDOS_ITENS') then
                qr.SQL.Text :=
                  'SELECT FIRST 2 E.ID_ESTUDO, E.TITULO, E.DATA_ATUALIZACAO, ' +
                  '(SELECT COUNT(*) FROM ESTUDOS_ITENS I WHERE I.ID_ESTUDO = E.ID_ESTUDO) AS QTD_ITENS ' +
                  'FROM ESTUDOS E ORDER BY E.DATA_ATUALIZACAO DESC, E.ID_ESTUDO DESC'
              else
                qr.SQL.Text :=
                  'SELECT FIRST 2 ID_ESTUDO, TITULO, DATA_ATUALIZACAO, 0 AS QTD_ITENS ' +
                  'FROM ESTUDOS ORDER BY DATA_ATUALIZACAO DESC, ID_ESTUDO DESC';
              qr.Open;
              while (not qr.Eof) and (Payload.KPIs.QtdRecentes < 4) do
              begin
                TitTxt := Trim(qr.FieldByName('TITULO').AsString);
                if TitTxt = '' then TitTxt := 'Estudo sem t'#237'tulo';
                QtdItens := qr.FieldByName('QTD_ITENS').AsInteger;
                DtTxt := '';
                if not qr.FieldByName('DATA_ATUALIZACAO').IsNull then
                  DtTxt := FormatDateTime('dd/mm', qr.FieldByName('DATA_ATUALIZACAO').AsDateTime);

                I := Payload.KPIs.QtdRecentes;
                Payload.KPIs.Recentes[I].IdRegistro := qr.FieldByName('ID_ESTUDO').AsInteger;
                Payload.KPIs.Recentes[I].EhEstudo := True;
                Payload.KPIs.Recentes[I].Titulo := TitTxt;
                if QtdItens > 0 then
                  Payload.KPIs.Recentes[I].Subtitulo := Format('%d trecho(s) %s Atualiz. %s', [QtdItens, #149, DtTxt])
                else
                  Payload.KPIs.Recentes[I].Subtitulo := 'Estudo salvo ' + DtTxt;
                Inc(Payload.KPIs.QtdRecentes);
                qr.Next;
              end;
              qr.Close;
            except
            end;
          end;

          // Cockpit: Top 3 Hinarios
          try
            qr.Close;
            qr.SQL.Text :=
              'SELECT FIRST 3 PASTA, COUNT(1) AS TOTAL FROM HINOS ' +
              'WHERE PASTA IS NOT NULL GROUP BY PASTA ORDER BY 2 DESC';
            qr.Open;
            while (not qr.Eof) and (Payload.KPIs.QtdHinariosDist < 3) do
            begin
              PastaRaw := Trim(qr.FieldByName('PASTA').AsString);
              NomePasta := ExtractFileName(ExcludeTrailingPathDelimiter(PastaRaw));
              if NomePasta = '' then NomePasta := PastaRaw;
              if NomePasta = '' then NomePasta := 'Raiz';
              I := Payload.KPIs.QtdHinariosDist;
              Payload.KPIs.HinariosDist[I].Pasta := NomePasta;
              Payload.KPIs.HinariosDist[I].PastaRaw := PastaRaw;
              Payload.KPIs.HinariosDist[I].Total := qr.FieldByName('TOTAL').AsInteger;
              Inc(Payload.KPIs.QtdHinariosDist);
              qr.Next;
            end;
            qr.Close;
          except
          end;

          if Trans.InTransaction then
            Trans.Commit;
          if Conn.Connected then
            Conn.Disconnect;
        end;
      finally
        qr.Free;
        Trans.Free;
        Conn.Free;
      end;
    finally
      Sess.Free;
      Tabs.Free;
    end;
  end;

  if (not Terminated) and IsWindow(FOwnerWnd) then
  begin
    if not PostMessage(FOwnerWnd, WM_TELEMETRIA_DONE, WPARAM(FGeneration), LPARAM(Payload)) then
      Payload.Free;
  end
  else
    Payload.Free;
end;

procedure TFormPrincipal.ConfigurarTemaEstiloA;
begin
  Color := RGB(228, 234, 242);
  tabPrincipal.Brush.Color := RGB(228, 234, 242);

  pnlHeader.PanelRole := wprCockpitHeader;
  lblAppTitulo.Font.Color := clWhite;
  lblAppSub.Font.Color := RGB(148, 163, 184);
  lblOperadorInfo.Font.Color := RGB(147, 197, 253);
  lblPerfilInfo.Font.Color := RGB(203, 213, 225);
  btnFecharAba.ButtonStyle := wbsDarkSlate;
  btnFecharAba.CornerRadius := 8;
  btnLogout.ButtonStyle := wbsDarkDanger;
  btnLogout.CornerRadius := 8;

  if FbtnAbrirAgenda = nil then
  begin
    FbtnAbrirAgenda := TWebButton.Create(Self);
    FbtnAbrirAgenda.Parent := pnlHeader;
    FbtnAbrirAgenda.Width := 148;
    FbtnAbrirAgenda.Height := 36;
    FbtnAbrirAgenda.Caption := 'Agenda do Culto';
    FbtnAbrirAgenda.ButtonStyle := wbsAmber;
    FbtnAbrirAgenda.CornerRadius := 8;
    FbtnAbrirAgenda.Font.Name := ObterNomeFonte;
    FbtnAbrirAgenda.Font.Size := 9;
    FbtnAbrirAgenda.Font.Style := [fsBold];
    FbtnAbrirAgenda.OnClick := btnAbrirAgendaClick;
  end;

  tabBarPrincipal.DarkMode := True;

  pnlCardDedicatoria.PanelRole := wprCockpitCanvas;
  pnlKpiStrip.PanelRole := wprCockpitCanvas;
  pnlModulos.PanelRole := wprCockpitCanvas;

  pnlKpiHinos.PanelRole := wprKpiCard;
  pnlKpiHinos.AccentColor := RGB(37, 99, 235);
  pnlKpiBiblia.PanelRole := wprKpiCard;
  pnlKpiBiblia.AccentColor := RGB(5, 150, 105);
  pnlKpiMaterias.PanelRole := wprKpiCard;
  pnlKpiMaterias.AccentColor := RGB(79, 70, 229);
  pnlKpiDestaques.PanelRole := wprKpiCard;
  pnlKpiDestaques.AccentColor := RGB(16, 185, 129);
  pnlKpiSaude.PanelRole := wprKpiCard;
  pnlKpiSaude.AccentColor := RGB(217, 119, 6);

  btnAbrirHinos.ButtonStyle := wbsPrimary;
  btnAbrirHinos.CornerRadius := 7;
  btnAbrirBiblia.ButtonStyle := wbsAmber;
  btnAbrirBiblia.CornerRadius := 7;
  btnAbrirMaterias.ButtonStyle := wbsSuccess;
  btnAbrirMaterias.CornerRadius := 7;
  btnAbrirDestaques.ButtonStyle := wbsPrimary;
  btnAbrirDestaques.CornerRadius := 7;
  btnAbrirConfig.ButtonStyle := wbsDarkSlate;
  btnAbrirConfig.CornerRadius := 7;

  pnlStatus.PanelRole := wprCockpitFooter;
  btnAtualizarStatus.ButtonStyle := wbsDarkSlate;
  btnAtualizarStatus.CornerRadius := 6;
  lblHora.Font.Color := RGB(203, 213, 225);
end;

procedure TFormPrincipal.InicializarBentoCockpit;
  function CriarBoxBento(ATabOrder: Integer): TWebPanel;
  begin
    Result := TWebPanel.Create(Self);
    Result.Parent := pnlModulos;
    Result.PanelRole := wprCard;
    Result.CornerRadius := 10;
    Result.TabOrder := ATabOrder;
    Result.OnMouseMove := BentoContainerMouseMove;
  end;

  function CriarPaintBoxBento(AParent: TWebPanel; AOnPaint: TNotifyEvent;
    AOnMove: TMouseMoveEvent; AOnDown: TMouseEvent): TPaintBox;
  begin
    Result := TPaintBox.Create(Self);
    Result.Parent := AParent;
    Result.Cursor := crHandPoint;
    Result.OnPaint := AOnPaint;
    Result.OnMouseMove := AOnMove;
    Result.OnMouseDown := AOnDown;
  end;

  function CriarBotaoAcao(AParent: TWebPanel; const ACaption: string;
    AOnClick: TNotifyEvent): TWebButton;
  begin
    Result := TWebButton.Create(Self);
    Result.Parent := AParent;
    Result.ButtonStyle := wbsSecondary;
    Result.CornerRadius := 7;
    Result.Font.Name := ObterNomeFonte;
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.Caption := ACaption;
    Result.OnClick := AOnClick;
  end;

  function PrepararTile(ATile: TWebPanel; ALblIcon, ALblTit, ALblDesc: TWebLabel;
    ABtn: TWebButton; AAccent, AMetaColor: TColor; AClick: TNotifyEvent): TWebLabel;
  begin
    ATile.Parent := FpnlBoxModulos;
    ATile.AccentColor := AAccent;
    ATile.CornerRadius := 9;
    ATile.Cursor := crHandPoint;
    ATile.OnClick := AClick;

    if ALblIcon <> nil then
      ALblIcon.Visible := False;

    if ALblTit <> nil then
    begin
      ALblTit.AutoSize := False;
      ALblTit.Font.Name := ObterNomeFonte;
      ALblTit.Font.Size := 10;
      ALblTit.Font.Style := [fsBold];
      ALblTit.Font.Color := RGB(15, 23, 42);
      ALblTit.Cursor := crHandPoint;
      ALblTit.OnClick := AClick;
    end;

    if ALblDesc <> nil then
    begin
      ALblDesc.Font.Name := ObterNomeFonte;
      ALblDesc.Font.Size := 8;
      ALblDesc.Font.Color := RGB(71, 85, 105);
      ALblDesc.Cursor := crHandPoint;
      ALblDesc.OnClick := AClick;
    end;

    if ABtn <> nil then
    begin
      ABtn.Font.Name := ObterNomeFonte;
      ABtn.Font.Style := [fsBold];
    end;

    Result := TWebLabel.Create(Self);
    Result.Parent := ATile;
    Result.AutoSize := False;
    Result.LabelStyle := wlsCustom;
    Result.Font.Name := ObterNomeFonte;
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.Font.Color := AMetaColor;
    Result.Cursor := crHandPoint;
    Result.OnClick := AClick;
  end;
begin
  if FBentoAtivo then Exit;

  FCheckHover := -1;
  FFilaHover := -1;
  FRecentesHover := -1;
  FAcervoHover := -1;
  pnlModulos.OnMouseMove := BentoContainerMouseMove;

  FpnlBoxModulos := CriarBoxBento(0);
  FpnlBoxRecentes := CriarBoxBento(1);
  FpnlBoxAcervo := CriarBoxBento(2);
  FpnlBoxChecklist := CriarBoxBento(3);
  FpnlBoxFila := CriarBoxBento(4);

  FpbModulosHdr := TPaintBox.Create(Self);
  FpbModulosHdr.Parent := FpnlBoxModulos;
  FpbModulosHdr.OnPaint := pbModulosHdrPaint;

  FlblMetaHinos := PrepararTile(pnlTileHinos, lblIconHinos, lblTituloHinos, lblDescHinos,
    btnAbrirHinos, RGB(37, 99, 235), RGB(37, 99, 235), btnAbrirHinosClick);
  FlblMetaBiblia := PrepararTile(pnlTileBiblia, lblIconBiblia, lblTituloBiblia, lblDescBiblia,
    btnAbrirBiblia, RGB(217, 119, 6), RGB(180, 83, 9), btnAbrirBibliaClick);
  FlblMetaMaterias := PrepararTile(pnlTileMaterias, lblIconMaterias, lblTituloMaterias, lblDescMaterias,
    btnAbrirMaterias, RGB(79, 70, 229), RGB(79, 70, 229), btnAbrirMateriasClick);
  FlblMetaDestaques := PrepararTile(pnlTileDestaques, lblIconDestaques, lblTituloDestaques, lblDescDestaques,
    btnAbrirDestaques, RGB(5, 150, 105), RGB(5, 150, 105), btnAbrirDestaquesClick);

  PrepararTile(pnlTileConfig, lblIconConfig, lblTituloConfig, lblDescConfig,
    btnAbrirConfig, RGB(71, 85, 105), RGB(71, 85, 105), btnAbrirConfigClick).Visible := False;
  lblTituloConfig.Caption := 'CONFIGURA'#199#213'ES & ACERVO';

  FpbChecklist := CriarPaintBoxBento(FpnlBoxChecklist, pbChecklistPaint, pbChecklistMouseMove, pbChecklistMouseDown);
  FpbFila := CriarPaintBoxBento(FpnlBoxFila, pbFilaPaint, pbFilaMouseMove, pbFilaMouseDown);
  FpbRecentes := CriarPaintBoxBento(FpnlBoxRecentes, pbRecentesPaint, pbRecentesMouseMove, pbRecentesMouseDown);
  FpbAcervo := CriarPaintBoxBento(FpnlBoxAcervo, pbAcervoPaint, pbAcervoMouseMove, pbAcervoMouseDown);

  FbtnAbrirFilaCompleta := CriarBotaoAcao(FpnlBoxFila, 'Abrir Fila Completa ->', btnAbrirMateriasClick);
  FbtnQuickNovoDestaque := CriarBotaoAcao(FpnlBoxRecentes, '+ Novo Destaque', QuickNovoDestaqueClick);
  FbtnQuickEstudos := CriarBotaoAcao(FpnlBoxRecentes, 'Meus Estudos', QuickEstudosClick);

  FBentoAtivo := True;
end;

procedure TFormPrincipal.LimparHoverBento;
begin
  if FCheckHover <> -1 then
  begin
    FCheckHover := -1;
    if FpbChecklist <> nil then FpbChecklist.Invalidate;
  end;
  if FFilaHover <> -1 then
  begin
    FFilaHover := -1;
    if FpbFila <> nil then FpbFila.Invalidate;
  end;
  if FRecentesHover <> -1 then
  begin
    FRecentesHover := -1;
    if FpbRecentes <> nil then FpbRecentes.Invalidate;
  end;
  if FAcervoHover <> -1 then
  begin
    FAcervoHover := -1;
    if FpbAcervo <> nil then FpbAcervo.Invalidate;
  end;
end;

procedure TFormPrincipal.BentoContainerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  LimparHoverBento;
end;

procedure TFormPrincipal.FormCreate(Sender: TObject);
var
  I: Integer;
  WebErr: string;
begin
  for I := 1 to 5 do
  begin
    FKpiDotCor[I] := CLR_PRIMARIA;
    FKpiDotHalo[I] := CLR_DOT_BLUE_BG;
  end;
  FKPIs.VersaoSistema := VERSAO_SISTEMA_ATUAL;
  FKPIs.ReleaseBanco := ULTIMA_RELEASE_CODIGO;
  FTickStatus := 0;
  FTelemetriaGen := 0;
  FTelemetriaEmAndamento := False;
  FTelemetriaUltimoTick := 0;
  KeyPreview := True;
  OnKeyDown := FormGlobalKeyDown;
  GerenciadorAbas.Inicializar(pgcAbas, tabPrincipal);
  OnDestroy := FormDestroy;
  ConfigurarTemaEstiloA;
  InicializarBentoCockpit;

  ShortcutsMidiManager.OnExecuteAction := OnGlobalStudioAction;
  ShortcutsMidiManager.RecarregarDoBanco;
  WebControllerServer.OnAction := OnGlobalStudioAction;
  if G_VMixCfg.WebCtrlEnabled and (Trim(G_VMixCfg.WebCtrlPinHash) <> '') then
    WebControllerServer.Iniciar(G_VMixCfg.WebCtrlPort, Handle, WebErr);
end;

procedure TFormPrincipal.FormResize(Sender: TObject);
var
  i: Integer;
  Compacto: Boolean;
begin
  Compacto := ClientHeight < 810;

  if pnlHeader <> nil then
  begin
    if Compacto then
      pnlHeader.Height := 66
    else
      pnlHeader.Height := 82;

    if imgLogo <> nil then
    begin
      if Compacto then
      begin
        imgLogo.SetBounds(16, 10, 46, 46);
        if lblAppTitulo <> nil then
        begin
          lblAppTitulo.Font.Size := 14;
          lblAppTitulo.SetBounds(74, 10, 240, 24);
        end;
        if lblAppSub <> nil then
        begin
          lblAppSub.Font.Size := 9;
          lblAppSub.SetBounds(74, 35, 390, 18);
        end;
      end
      else
      begin
        imgLogo.SetBounds(16, 10, 62, 62);
        if lblAppTitulo <> nil then
        begin
          lblAppTitulo.Font.Size := 16;
          lblAppTitulo.SetBounds(92, 14, 260, 28);
        end;
        if lblAppSub <> nil then
        begin
          lblAppSub.Font.Size := 10;
          lblAppSub.SetBounds(92, 44, 410, 18);
        end;
      end;
    end;

    if (btnLogout <> nil) and (btnFecharAba <> nil) then
    begin
      if Compacto then
      begin
        btnLogout.Height := 34;
        btnFecharAba.Height := 34;
      end
      else
      begin
        btnLogout.Height := 40;
        btnFecharAba.Height := 40;
      end;
      btnLogout.Top := (pnlHeader.ClientHeight - btnLogout.Height) div 2;
      btnFecharAba.Top := btnLogout.Top;

      btnLogout.Anchors := [akTop, akLeft];
      btnFecharAba.Anchors := [akTop, akLeft];
      btnLogout.Left := pnlHeader.ClientWidth - 16 - btnLogout.Width;
      btnFecharAba.Left := btnLogout.Left - 10 - btnFecharAba.Width;

      if lblPerfilInfo <> nil then
      begin
        lblPerfilInfo.Anchors := [akTop, akLeft];
        lblPerfilInfo.Left := btnFecharAba.Left - 16 - lblPerfilInfo.Width;
        if Compacto then lblPerfilInfo.Top := 34 else lblPerfilInfo.Top := 44;
      end;

      if lblOperadorInfo <> nil then
      begin
        lblOperadorInfo.Anchors := [akTop, akLeft];
        lblOperadorInfo.Left := btnFecharAba.Left - 16 - lblOperadorInfo.Width;
        if Compacto then lblOperadorInfo.Top := 13 else lblOperadorInfo.Top := 20;
      end;

      if FbtnAbrirAgenda <> nil then
      begin
        FbtnAbrirAgenda.Height := btnFecharAba.Height;
        FbtnAbrirAgenda.Top := btnFecharAba.Top;
        FbtnAbrirAgenda.Left := lblOperadorInfo.Left - 18 - FbtnAbrirAgenda.Width;
        if lblPerfilInfo <> nil then
        begin
          if lblPerfilInfo.Left - 18 - FbtnAbrirAgenda.Width < FbtnAbrirAgenda.Left then
            FbtnAbrirAgenda.Left := lblPerfilInfo.Left - 18 - FbtnAbrirAgenda.Width;
        end;
        FbtnAbrirAgenda.Visible := FbtnAbrirAgenda.Left >= 515;
      end;
    end;
  end;

  if tabBarPrincipal <> nil then
  begin
    if Compacto then tabBarPrincipal.Height := 36 else tabBarPrincipal.Height := 40;
  end;

  if pnlCardDedicatoria <> nil then
  begin
    if Compacto then pnlCardDedicatoria.Height := 76 else pnlCardDedicatoria.Height := 94;
    if pnlBordaDedicatoria <> nil then
    begin
      pnlBordaDedicatoria.Anchors := [akLeft, akTop];
      if Compacto then pnlBordaDedicatoria.Top := 5 else pnlBordaDedicatoria.Top := 7;
      pnlBordaDedicatoria.Left := 16;
      pnlBordaDedicatoria.Width := pnlCardDedicatoria.ClientWidth - 32;
      pnlBordaDedicatoria.Height := pnlCardDedicatoria.ClientHeight - (pnlBordaDedicatoria.Top * 2);

      if btnProximaMensagem <> nil then
      begin
        btnProximaMensagem.Anchors := [akTop, akLeft];
        if Compacto then btnProximaMensagem.Height := 38 else btnProximaMensagem.Height := 44;
        btnProximaMensagem.Width := 116;
        btnProximaMensagem.Left := pnlBordaDedicatoria.ClientWidth - 130;
        btnProximaMensagem.Top := (pnlBordaDedicatoria.ClientHeight - btnProximaMensagem.Height) div 2;
      end;

      if lblRefDedicatoria <> nil then
      begin
        lblRefDedicatoria.Anchors := [akLeft, akTop];
        lblRefDedicatoria.SetBounds(240, 10, pnlBordaDedicatoria.ClientWidth - 240 - 140, 16);
      end;

      if lblTextoDedicatoria <> nil then
      begin
        lblTextoDedicatoria.Anchors := [akLeft, akTop];
        if Compacto then
        begin
          lblTextoDedicatoria.Font.Size := 10;
          lblTextoDedicatoria.SetBounds(16, 30, pnlBordaDedicatoria.ClientWidth - 156,
            pnlBordaDedicatoria.ClientHeight - 33);
        end
        else
        begin
          lblTextoDedicatoria.Font.Size := 11;
          lblTextoDedicatoria.SetBounds(16, 33, pnlBordaDedicatoria.ClientWidth - 156,
            pnlBordaDedicatoria.ClientHeight - 38);
        end;
      end;
    end;
  end;

  if pnlKpiStrip <> nil then
  begin
    if Compacto then pnlKpiStrip.Height := 76 else pnlKpiStrip.Height := 90;
  end;

  // Ajuste responsivo da barra inferior de Status Pills
  if (pnlStatus <> nil) and (lblHora <> nil) and (btnAtualizarStatus <> nil) and (pbStatusPills <> nil) then
  begin
    if Compacto then pnlStatus.Height := 32 else pnlStatus.Height := 36;
    btnAtualizarStatus.Height := pnlStatus.ClientHeight - 10;
    btnAtualizarStatus.Top := 5;
    lblHora.Top := (pnlStatus.ClientHeight - lblHora.Height) div 2;

    lblHora.Anchors := [akTop, akLeft];
    btnAtualizarStatus.Anchors := [akTop, akLeft];
    lblHora.Left := pnlStatus.ClientWidth - 14 - lblHora.Width;
    btnAtualizarStatus.Left := lblHora.Left - 12 - btnAtualizarStatus.Width;
    pbStatusPills.Left := 12;
    pbStatusPills.Top := 1;
    pbStatusPills.Height := pnlStatus.ClientHeight - 2;
    if btnAtualizarStatus.Left - 22 > 60 then
      pbStatusPills.Width := btnAtualizarStatus.Left - 22
    else
      pbStatusPills.Width := 60;
    pbStatusPills.Invalidate;
  end;

  AjustarLayoutKPIs;
  AjustarLayoutModulos;

  // Propaga o redimensionamento para os forms filhos na aba ativa
  if (pgcAbas <> nil) and (pgcAbas.ActivePage <> nil) and (pgcAbas.ActivePage <> tabPrincipal) then
  begin
    for i := 0 to pgcAbas.ActivePage.ControlCount - 1 do
    begin
      if (pgcAbas.ActivePage.Controls[i] is TForm) then
      begin
        TForm(pgcAbas.ActivePage.Controls[i]).Realign;
        if Assigned(TForm(pgcAbas.ActivePage.Controls[i]).OnResize) then
          TForm(pgcAbas.ActivePage.Controls[i]).OnResize(pgcAbas.ActivePage.Controls[i]);
      end;
    end;
  end;
end;

procedure TFormPrincipal.AjustarLayoutKPIs;
var
  AreaW, CardW, Gap, Rem: Integer;

  procedure PosicionarCard(ACard: TWebPanel; ATit, AVal, ASub: TWebLabel; APbDot: TPaintBox;
    ALeft, AWidth: Integer);
  begin
    if ACard = nil then Exit;
    ACard.Left := ALeft;
    ACard.Top := 3;
    ACard.Width := AWidth;
    ACard.Height := pnlKpiStrip.ClientHeight - 7;

    if APbDot <> nil then
    begin
      APbDot.Left := AWidth - 24;
      APbDot.Top := 10;
    end;
    if ATit <> nil then
    begin
      ATit.Left := 14;
      ATit.Top := 9;
      ATit.Width := AWidth - 42;
    end;
    if AVal <> nil then
    begin
      AVal.Left := 14;
      if ACard.Height < 74 then
      begin
        AVal.Font.Size := 15;
        AVal.Top := 24;
      end
      else
      begin
        AVal.Font.Size := 17;
        AVal.Top := 28;
      end;
      AVal.Width := AWidth - 28;
    end;
    if ASub <> nil then
    begin
      ASub.Left := 14;
      ASub.Top := ACard.Height - 21;
      ASub.Width := AWidth - 28;
    end;
  end;
begin
  if pnlKpiStrip = nil then Exit;
  Gap := 12;
  AreaW := pnlKpiStrip.ClientWidth - 32;
  CardW := (AreaW - (Gap * 4)) div 5;
  if CardW < 150 then CardW := 150;
  Rem := AreaW - ((CardW * 5) + (Gap * 4));
  if Rem < 0 then Rem := 0;

  PosicionarCard(pnlKpiHinos, lblKpiTitHinos, lblKpiValHinos, lblKpiSubHinos, pbKpiDotHinos,
    16, CardW);
  PosicionarCard(pnlKpiBiblia, lblKpiTitBiblia, lblKpiValBiblia, lblKpiSubBiblia, pbKpiDotBiblia,
    16 + (CardW + Gap), CardW);
  PosicionarCard(pnlKpiMaterias, lblKpiTitMaterias, lblKpiValMaterias, lblKpiSubMaterias, pbKpiDotMaterias,
    16 + (CardW + Gap) * 2, CardW);
  PosicionarCard(pnlKpiDestaques, lblKpiTitDestaques, lblKpiValDestaques, lblKpiSubDestaques, pbKpiDotDestaques,
    16 + (CardW + Gap) * 3, CardW);
  PosicionarCard(pnlKpiSaude, lblKpiTitSaude, lblKpiValSaude, lblKpiSubSaude, pbKpiDotSaude,
    16 + (CardW + Gap) * 4, CardW + Rem);
end;

procedure TFormPrincipal.AjustarLayoutModulos;
var
  W, H, PadX, PadY, BotY, InnerW, InnerH: Integer;
  ColGap, RowGap, LeftW, RightW: Integer;
  BotH, ModBoxH, CheckH, FilaH: Integer;
  SubGap, SubW, BtnH, QGap, QW: Integer;
  GridPadX, GridTop, GapTileX, GapTileY, ConfigH, TileW, TileH, CfgTop, CfgBtnW: Integer;
  ShowDesc: Boolean;

  procedure LayoutTile(ATile: TWebPanel; ATit, AMeta, ADesc: TWebLabel; ABtn: TWebButton;
    ALeft, ATop, AW, AH: Integer);
  var
    BtnHeight: Integer;
  begin
    ATile.SetBounds(ALeft, ATop, AW, AH);
    if ATit <> nil then
      ATit.SetBounds(58, 10, AW - 68, 18);
    if AMeta <> nil then
      AMeta.SetBounds(58, 28, AW - 68, 16);

    if AH < 98 then BtnHeight := 25 else BtnHeight := 30;
    if ABtn <> nil then
    begin
      if AH < 98 then ABtn.Font.Size := 8 else ABtn.Font.Size := 9;
      ABtn.SetBounds(12, AH - BtnHeight - 8, AW - 24, BtnHeight);
    end;

    if ADesc <> nil then
    begin
      if ShowDesc and (ABtn <> nil) then
      begin
        ADesc.Visible := True;
        ADesc.SetBounds(14, 52, AW - 28, ABtn.Top - 56);
      end
      else
        ADesc.Visible := False;
    end;
  end;
begin
  if (pnlModulos = nil) or (not FBentoAtivo) then Exit;

  W := pnlModulos.ClientWidth;
  H := pnlModulos.ClientHeight;
  if (W < 300) or (H < 240) then Exit;

  PadX := 16;
  PadY := 6;
  BotY := 8;
  InnerW := W - (PadX * 2);
  InnerH := H - PadY - BotY;

  ColGap := 12;
  RowGap := 10;
  LeftW := Round(InnerW * 0.58);
  RightW := InnerW - ColGap - LeftW;

  // Coluna Direita: Checklist + Fila de Materias
  if InnerH < 430 then
  begin
    CheckH := Round((InnerH - RowGap) * 0.44);
    if CheckH < 164 then CheckH := 164;
  end
  else
  begin
    CheckH := Round((InnerH - RowGap) * 0.40);
    if CheckH > 224 then CheckH := 224;
  end;
  FilaH := InnerH - RowGap - CheckH;
  if FilaH < 150 then
  begin
    FilaH := 150;
    CheckH := InnerH - RowGap - FilaH;
  end;

  FpnlBoxChecklist.SetBounds(PadX + LeftW + ColGap, PadY, RightW, CheckH);
  FpbChecklist.SetBounds(10, 8, RightW - 20, CheckH - 15);

  FpnlBoxFila.SetBounds(PadX + LeftW + ColGap, PadY + CheckH + RowGap, RightW, FilaH);
  if FilaH < 210 then BtnH := 25 else BtnH := 28;
  FbtnAbrirFilaCompleta.SetBounds(12, FilaH - BtnH - 8, RightW - 24, BtnH);
  FpbFila.SetBounds(10, 8, RightW - 20, FbtnAbrirFilaCompleta.Top - 12);

  // Coluna Esquerda: Box Modulos + Split (Recentes | Hinarios/Log)
  if InnerH < 420 then
    BotH := 126
  else
  begin
    BotH := Round((InnerH - RowGap) * 0.34);
    if BotH > 186 then BotH := 186;
  end;
  ModBoxH := InnerH - RowGap - BotH;

  FpnlBoxModulos.SetBounds(PadX, PadY, LeftW, ModBoxH);
  FpbModulosHdr.SetBounds(10, 7, LeftW - 20, 26);

  GridPadX := 10;
  GridTop := 35;
  GapTileX := 8;
  if ModBoxH < 275 then
  begin
    GapTileY := 6;
    ConfigH := 38;
  end
  else
  begin
    GapTileY := 8;
    ConfigH := 44;
  end;

  TileW := (LeftW - (GridPadX * 2) - GapTileX) div 2;
  TileH := (ModBoxH - GridTop - 8 - GapTileY - ConfigH - GapTileY) div 2;
  ShowDesc := TileH >= 112;

  LayoutTile(pnlTileHinos, lblTituloHinos, FlblMetaHinos, lblDescHinos, btnAbrirHinos,
    GridPadX, GridTop, TileW, TileH);
  LayoutTile(pnlTileBiblia, lblTituloBiblia, FlblMetaBiblia, lblDescBiblia, btnAbrirBiblia,
    GridPadX + TileW + GapTileX, GridTop, LeftW - (GridPadX * 2) - TileW - GapTileX, TileH);
  LayoutTile(pnlTileMaterias, lblTituloMaterias, FlblMetaMaterias, lblDescMaterias, btnAbrirMaterias,
    GridPadX, GridTop + TileH + GapTileY, TileW, TileH);
  LayoutTile(pnlTileDestaques, lblTituloDestaques, FlblMetaDestaques, lblDescDestaques, btnAbrirDestaques,
    GridPadX + TileW + GapTileX, GridTop + TileH + GapTileY, LeftW - (GridPadX * 2) - TileW - GapTileX, TileH);

  // Banner Horizontal Configuracoes
  CfgTop := GridTop + (TileH * 2) + (GapTileY * 2);
  pnlTileConfig.SetBounds(GridPadX, CfgTop, LeftW - (GridPadX * 2), ConfigH);
  if pnlTileConfig.Width < 470 then CfgBtnW := 156 else CfgBtnW := 186;
  btnAbrirConfig.Font.Size := 8;
  btnAbrirConfig.Caption := 'Abrir Configura'#231#245'es ->';
  btnAbrirConfig.SetBounds(pnlTileConfig.Width - CfgBtnW - 10, (ConfigH - 26) div 2, CfgBtnW, 26);

  lblTituloConfig.Left := 58;
  lblTituloConfig.Font.Size := 9;
  if (ConfigH >= 42) and (btnAbrirConfig.Left > 260) then
  begin
    lblTituloConfig.SetBounds(58, 4, btnAbrirConfig.Left - 68, 17);
    lblDescConfig.Visible := True;
    lblDescConfig.Caption := 'Operadores, pastas PPTX/TXT, monitor do tel'#227'o e banco';
    lblDescConfig.Font.Size := 8;
    lblDescConfig.SetBounds(58, 21, btnAbrirConfig.Left - 68, 16);
  end
  else
  begin
    lblTituloConfig.SetBounds(58, (ConfigH - 18) div 2, btnAbrirConfig.Left - 68, 18);
    lblDescConfig.Visible := False;
  end;

  // Bottom Left Split
  SubGap := 10;
  SubW := (LeftW - SubGap) div 2;
  FpnlBoxRecentes.SetBounds(PadX, PadY + ModBoxH + RowGap, SubW, BotH);
  FpnlBoxAcervo.SetBounds(PadX + SubW + SubGap, PadY + ModBoxH + RowGap, LeftW - SubW - SubGap, BotH);

  if BotH < 140 then BtnH := 24 else BtnH := 26;
  QGap := 6;
  QW := (FpnlBoxRecentes.ClientWidth - 20 - QGap) div 2;
  FbtnQuickNovoDestaque.SetBounds(10, BotH - BtnH - 7, QW, BtnH);
  FbtnQuickEstudos.SetBounds(10 + QW + QGap, BotH - BtnH - 7, FpnlBoxRecentes.ClientWidth - 20 - QW - QGap, BtnH);
  FpbRecentes.SetBounds(10, 7, FpnlBoxRecentes.ClientWidth - 20, FbtnQuickNovoDestaque.Top - 11);
  FpbAcervo.SetBounds(10, 7, FpnlBoxAcervo.ClientWidth - 20, BotH - 14);
end;

procedure TFormPrincipal.FormShow(Sender: TObject);
var
  LogoPath: string;
begin
  WindowState := wsMaximized;

  LogoPath := ExtractFilePath(ParamStr(0)) + 'logo.bmp';
  if FileExists(LogoPath) then
  begin
    try
      imgLogo.Picture.LoadFromFile(LogoPath);
    except
    end;
  end;

  lblOperadorInfo.Caption := 'Operador: ' + udmDados.G_NomeOperador + ' (' + udmDados.G_UsuarioLogado + ')';
  lblPerfilInfo.Caption   := 'Perfil: ' + udmDados.G_Permissao;

  lblTituloBiblia.Caption := 'B'#205'BLIA & MENSAGENS';
  lblDescBiblia.Caption   := 'B'#237'blia Sagrada (ARC), Busca na B'#237'blia, 415 Mensagens de W. M. Branham, Busca nas Mensagens e Estudos.';
  btnAbrirBiblia.Caption  := 'Acessar B'#237'blia & Mensagens ->';

  CarregarMensagemDoDia;
  AtualizarStatus;
  FormResize(Self);
end;

procedure TFormPrincipal.CarregarMensagemDoDia;
var
  Tipo, Titulo, Ref, Texto: string;
begin
  if dmDados.ObterMensagemInspiradora(Tipo, Titulo, Ref, Texto) then
  begin
    if Tipo = 'VERSICULO' then
      lblTagDedicatoria.Caption := 'VERS'#205'CULO DO DIA (ARC):'
    else
      lblTagDedicatoria.Caption := 'MENSAGEM DE W. M. BRANHAM:';

    lblRefDedicatoria.Caption   := Ref;
    lblTextoDedicatoria.Caption := '"' + Texto + '"';
  end;
end;

procedure TFormPrincipal.DefinirEstadoCardKPI(AIndice: Integer; ADotCor, ADotHalo: TColor;
  const AValor, ASubtexto, AHint: string; ASubCor: TColor;
  ACard: TWebPanel; ALblVal, ALblSub: TWebLabel; APbDot: TPaintBox);
begin
  FKpiDotCor[AIndice] := ADotCor;
  FKpiDotHalo[AIndice] := ADotHalo;

  if ALblVal <> nil then
    ALblVal.Caption := AValor;
  if ALblSub <> nil then
  begin
    ALblSub.Caption := ASubtexto;
    ALblSub.Font.Color := ASubCor;
  end;
  if ACard <> nil then
    ACard.Hint := AHint;
  if ALblVal <> nil then
    ALblVal.Hint := AHint;
  if ALblSub <> nil then
    ALblSub.Hint := AHint;
  if APbDot <> nil then
  begin
    APbDot.Hint := AHint;
    APbDot.Invalidate;
  end;
end;

procedure TFormPrincipal.AplicarKPIsNaInterface;
var
  SubHinos, HintHinos: string;
  SubBiblia, HintBiblia: string;
  ValMaterias, SubMaterias, HintMaterias: string;
  SubDestaques, HintDestaques: string;
  ValSaude, SubSaude, HintSaude: string;
  DotCor, HaloCor, SubCor: TColor;
  Alertas: Integer;
begin
  // Card 1: Hinos
  if not FKPIs.PastaHinosOk then
  begin
    DotCor := CLR_DOT_AMBER_FG;
    HaloCor := CLR_DOT_AMBER_BG;
    SubCor := CLR_AMBER_DARK;
    SubHinos := 'Pasta de hinos n'#227'o encontrada';
  end
  else
  begin
    DotCor := CLR_DOT_BLUE_FG;
    HaloCor := CLR_DOT_BLUE_BG;
    SubCor := CLR_TXT_MUTED;
    SubHinos := Format('%d hin'#225'rios %s %d ativos', [FKPIs.QtdHinarios, #149, FKPIs.QtdHinariosAtivos]);
    if FKPIs.HinosSemLetra > 0 then
      SubHinos := SubHinos + Format(' %s %d s/ letra', [#149, FKPIs.HinosSemLetra]);
  end;
  HintHinos := Format(
    'Acervo de Hinos: %s arquivos indexados'#13#10 +
    'Hin'#225'rios: %d (%d selecionados no filtro)'#13#10 +
    'Hinos sem texto indexado: %d'#13#10 +
    'Pasta configurada: %s'#13#10 +
    'Clique para abrir Letras de Hinos',
    [FormatarMilhar(FKPIs.TotalHinos), FKPIs.QtdHinarios, FKPIs.QtdHinariosAtivos,
     FKPIs.HinosSemLetra, udmDados.G_CaminhoHinos]);
  DefinirEstadoCardKPI(1, DotCor, HaloCor, FormatarMilhar(FKPIs.TotalHinos), SubHinos, HintHinos,
    SubCor, pnlKpiHinos, lblKpiValHinos, lblKpiSubHinos, pbKpiDotHinos);

  // Card 2: WMB & Biblia
  if FKPIs.IndiceWmbFtsOk and FKPIs.GeminiApiKeyOk then
  begin
    DotCor := CLR_DOT_EMERALD_FG;
    HaloCor := CLR_DOT_EMERALD_BG;
  end
  else
  begin
    DotCor := CLR_DOT_AMBER_FG;
    HaloCor := CLR_DOT_AMBER_BG;
  end;
  SubBiblia := Format('%s %s %s %d estudos',
    [FormatarMilhar(FKPIs.TotalParagrafosWMB), #167, #149, FKPIs.TotalEstudos]);
  HintBiblia := Format(
    'Serm'#245'es W. M. Branham: %s (%s par'#225'grafos)'#13#10 +
    'B'#237'blia Sagrada (ARC): %s vers'#237'culos'#13#10 +
    'Estudos salvos: %d (%d itens)'#13#10 +
    'Indice FTS5 (wmb_index.db): %s | Chave Gemini: %s'#13#10 +
    'Clique para abrir B'#237'blia & Mensagens',
    [FormatarMilhar(FKPIs.TotalMensagensWMB), FormatarMilhar(FKPIs.TotalParagrafosWMB),
     FormatarMilhar(FKPIs.TotalVersiculosBiblia), FKPIs.TotalEstudos, FKPIs.TotalEstudosItens,
     FormatFloat('0.0', FKPIs.IndiceWmbMB) + ' MB',
     BoolToStr(FKPIs.GeminiApiKeyOk, True)]);
  DefinirEstadoCardKPI(2, DotCor, HaloCor,
    Format('%s serm'#245'es', [FormatarMilhar(FKPIs.TotalMensagensWMB)]),
    SubBiblia, HintBiblia, CLR_TXT_MUTED, pnlKpiBiblia, lblKpiValBiblia, lblKpiSubBiblia, pbKpiDotBiblia);

  // Card 3: Materias do Culto
  ValMaterias := Format('%d itens', [FKPIs.TotalMaterias]);
  if FKPIs.MateriasAusentes > 0 then
  begin
    DotCor := CLR_DOT_RED_FG;
    HaloCor := CLR_DOT_RED_BG;
    SubCor := CLR_PERIGO;
    SubMaterias := Format('%d arquivo(s) ausente(s) no disco!', [FKPIs.MateriasAusentes]);
  end
  else if FKPIs.TotalMaterias = 0 then
  begin
    DotCor := CLR_DOT_INDIGO_FG;
    HaloCor := CLR_DOT_INDIGO_BG;
    SubCor := CLR_TXT_MUTED;
    SubMaterias := 'Fila vazia para o culto';
  end
  else
  begin
    DotCor := CLR_DOT_INDIGO_FG;
    HaloCor := CLR_DOT_INDIGO_BG;
    SubCor := CLR_TXT_MUTED;
    SubMaterias := Format('%d v'#237'deo %s %d img %s %s',
      [FKPIs.MateriasVideo, #149, FKPIs.MateriasImagem, #149, FormatarDuracaoCurta(FKPIs.MateriasDuracaoSeg)]);
  end;
  HintMaterias := Format(
    'Fila de Mat'#233'rias Separadas: %d itens'#13#10 +
    'V'#237'deos: %d | Imagens: %d | Dura'#231#227'o total: %s'#13#10 +
    'Arquivos ausentes no disco: %d'#13#10 +
    'Clique para abrir Mat'#233'rias Separadas',
    [FKPIs.TotalMaterias, FKPIs.MateriasVideo, FKPIs.MateriasImagem,
     FormatarDuracaoCurta(FKPIs.MateriasDuracaoSeg), FKPIs.MateriasAusentes]);
  DefinirEstadoCardKPI(3, DotCor, HaloCor, ValMaterias, SubMaterias, HintMaterias,
    SubCor, pnlKpiMaterias, lblKpiValMaterias, lblKpiSubMaterias, pbKpiDotMaterias);

  // Card 4: Destaques & Cultos
  if not FKPIs.PastaDestaquesOk then
  begin
    DotCor := CLR_DOT_AMBER_FG;
    HaloCor := CLR_DOT_AMBER_BG;
    SubCor := CLR_AMBER_DARK;
    SubDestaques := 'Pasta de destaques n'#227'o encontrada';
  end
  else
  begin
    DotCor := CLR_DOT_EMERALD_FG;
    HaloCor := CLR_DOT_EMERALD_BG;
    SubCor := CLR_TXT_MUTED;
    if FKPIs.UltimoDestaqueData <> '' then
    begin
      if FKPIs.UltimoDestaquePregador <> '' then
        SubDestaques := Format(#218'lt: %s %s %s', [FKPIs.UltimoDestaqueData, #149, FKPIs.UltimoDestaquePregador])
      else
        SubDestaques := Format(#218'ltimo registro: %s (%d snippets)', [FKPIs.UltimoDestaqueData, FKPIs.TotalSnippets]);
    end
    else
      SubDestaques := Format('%d modelos de snippet', [FKPIs.TotalSnippets]);
  end;
  HintDestaques := Format(
    'Destaques do Culto: %s registro(s)'#13#10 +
    #218'ltimo culto: %s (%s)'#13#10 +
    'Modelos (Snippets): %d | Pasta TXT: %s'#13#10 +
    'Clique para abrir Destaques do Culto',
    [FormatarMilhar(FKPIs.TotalDestaques), FKPIs.UltimoDestaqueData,
     FKPIs.UltimoDestaquePregador, FKPIs.TotalSnippets, udmDados.G_CaminhoDestaques]);
  DefinirEstadoCardKPI(4, DotCor, HaloCor,
    Format('%s cultos', [FormatarMilhar(FKPIs.TotalDestaques)]),
    SubDestaques, HintDestaques, SubCor, pnlKpiDestaques, lblKpiValDestaques, lblKpiSubDestaques, pbKpiDotDestaques);

  // Card 5: Prontidao do Sistema (Pre-Culto)
  Alertas := 0;
  if not FKPIs.DbConectado then Inc(Alertas);
  if FKPIs.QtdMonitores < 2 then Inc(Alertas);
  if (not FKPIs.PastaHinosOk) or (not FKPIs.PastaDestaquesOk) or (not FKPIs.ScriptsHinoOk) then Inc(Alertas);
  if FKPIs.MateriasAusentes > 0 then Inc(Alertas);
  if FKPIs.FalhasLoginHoje > 0 then Inc(Alertas);

  if FKPIs.TelaoAoVivo then
    ValSaude := 'Tel'#227'o AO VIVO'
  else if FKPIs.QtdMonitores = 1 then
    ValSaude := '1 Monitor'
  else
    ValSaude := Format('%d Monitores', [FKPIs.QtdMonitores]);

  if not FKPIs.DbConectado then
  begin
    DotCor := CLR_DOT_RED_FG;
    HaloCor := CLR_DOT_RED_BG;
    SubCor := CLR_PERIGO;
    SubSaude := 'Firebird desconectado!';
  end
  else if FKPIs.MateriasAusentes > 0 then
  begin
    DotCor := CLR_DOT_RED_FG;
    HaloCor := CLR_DOT_RED_BG;
    SubCor := CLR_PERIGO;
    SubSaude := Format('%d alerta(s): revisar m'#237'dias', [Alertas]);
  end
  else if Alertas > 0 then
  begin
    DotCor := CLR_DOT_AMBER_FG;
    HaloCor := CLR_DOT_AMBER_BG;
    SubCor := CLR_AMBER_DARK;
    if FKPIs.QtdMonitores < 2 then
      SubSaude := 'Sem 2'#186' monitor (Tel'#227'o)'
    else
      SubSaude := Format('%d ponto(s) de aten'#231#227'o', [Alertas]);
  end
  else
  begin
    DotCor := CLR_DOT_EMERALD_FG;
    HaloCor := CLR_DOT_EMERALD_BG;
    SubCor := CLR_SUCESSO;
    SubSaude := Format('Tel'#227'o %s %s Ambiente OK', [FKPIs.MonitorTelaoTexto, #149]);
  end;

  HintSaude := Format(
    'Firebird 2.5: %s (%d ms | %.1f MB | Rel. %d)'#13#10 +
    'Monitores: %d (Tel'#227'o: %s) | Operadores ativos: %d'#13#10 +
    'Falhas de login hoje: %d | Scripts/Template: %s'#13#10 +
    'Atualizado '#224's %s - Clique para abrir Configura'#231#245'es',
    [BoolToStr(FKPIs.DbConectado, True), FKPIs.DbLatenciaMs, FKPIs.DbTamanhoMB, FKPIs.ReleaseBanco,
     FKPIs.QtdMonitores, FKPIs.MonitorTelaoTexto, FKPIs.OperadoresAtivos,
     FKPIs.FalhasLoginHoje, BoolToStr(FKPIs.ScriptsHinoOk, True),
     FormatDateTime('hh:nn:ss', FKPIs.AtualizadoEm)]);
  if pnlKpiSaude <> nil then
    pnlKpiSaude.AccentColor := DotCor;
  DefinirEstadoCardKPI(5, DotCor, HaloCor, ValSaude, SubSaude, HintSaude,
    SubCor, pnlKpiSaude, lblKpiValSaude, lblKpiSubSaude, pbKpiDotSaude);

  if FlblMetaHinos <> nil then
  begin
    FlblMetaHinos.Caption := Format('%s hinos %s %d hin'#225'rios',
      [FormatarMilhar(FKPIs.TotalHinos), #149, FKPIs.QtdHinarios]);
    if not FKPIs.PastaHinosOk then
      FlblMetaHinos.Font.Color := RGB(180, 83, 9)
    else
      FlblMetaHinos.Font.Color := RGB(37, 99, 235);
  end;

  if FlblMetaBiblia <> nil then
    FlblMetaBiblia.Caption := Format('ARC + %s serm'#245'es + IA',
      [FormatarMilhar(FKPIs.TotalMensagensWMB)]);

  if FlblMetaMaterias <> nil then
  begin
    if FKPIs.MateriasAusentes > 0 then
    begin
      FlblMetaMaterias.Font.Color := RGB(220, 38, 38);
      FlblMetaMaterias.Caption := Format('%d arquivo(s) ausente(s)!', [FKPIs.MateriasAusentes]);
    end
    else if FKPIs.TotalMaterias = 0 then
    begin
      FlblMetaMaterias.Font.Color := RGB(100, 116, 139);
      FlblMetaMaterias.Caption := 'Fila vazia no momento';
    end
    else
    begin
      FlblMetaMaterias.Font.Color := RGB(79, 70, 229);
      FlblMetaMaterias.Caption := Format('%d itens prontos na fila', [FKPIs.TotalMaterias]);
    end;
  end;

  if FlblMetaDestaques <> nil then
  begin
    if FKPIs.UltimoDestaqueData <> '' then
      FlblMetaDestaques.Caption := Format('%d cultos %s '#218'lt: %s',
        [FKPIs.TotalDestaques, #149, FKPIs.UltimoDestaqueData])
    else
      FlblMetaDestaques.Caption := Format('%d registro(s) salvos', [FKPIs.TotalDestaques]);
  end;

  if pbStatusPills <> nil then
  begin
    pbStatusPills.Hint := HintSaude;
    pbStatusPills.Invalidate;
  end;

  if FpbModulosHdr <> nil then FpbModulosHdr.Invalidate;
  if FpbChecklist <> nil then FpbChecklist.Invalidate;
  if FpbFila <> nil then FpbFila.Invalidate;
  if FpbRecentes <> nil then FpbRecentes.Invalidate;
  if FpbAcervo <> nil then FpbAcervo.Invalidate;
end;

procedure TFormPrincipal.RefreshCockpitUI;
begin
  AplicarKPIsNaInterface;
  lblHora.Caption := FormatDateTime('dd/mm/yyyy hh:nn:ss', Now);
end;

procedure TFormPrincipal.AtualizarStatusTelaoInstantaneo;
var
  MonIdx: Integer;
begin
  FKPIs.QtdMonitores := Screen.MonitorCount;
  MonIdx := udmDados.G_MonitorPadrao;
  if (MonIdx < 0) or (MonIdx >= Screen.MonitorCount) then
    MonIdx := 0;
  if Screen.MonitorCount > 0 then
    FKPIs.MonitorTelaoTexto := Format('%dx%d', [Screen.Monitors[MonIdx].Width, Screen.Monitors[MonIdx].Height])
  else
    FKPIs.MonitorTelaoTexto := 'N/D';
  FKPIs.TelaoAoVivo := (FormExibicao <> nil) and FormExibicao.Visible;
  RefreshCockpitUI;
end;

procedure TFormPrincipal.WMTelemetriaDone(var Msg: TMessage);
var
  Payload: TTelemetriaPayload;
  TelaoLive: Boolean;
  QtdMon: Integer;
  MonTxt: string;
begin
  Payload := TTelemetriaPayload(Msg.LParam);
  try
    if Integer(Msg.WParam) <> FTelemetriaGen then
      Exit;

    FTelemetriaEmAndamento := False;
    FTelemetriaUltimoTick := GetTickCount;

    TelaoLive := (FormExibicao <> nil) and FormExibicao.Visible;
    QtdMon := FKPIs.QtdMonitores;
    MonTxt := FKPIs.MonitorTelaoTexto;

    if Payload <> nil then
    begin
      FKPIs := Payload.KPIs;
      FKPIs.TelaoAoVivo := TelaoLive;
      FKPIs.QtdMonitores := QtdMon;
      FKPIs.MonitorTelaoTexto := MonTxt;
    end;
    RefreshCockpitUI;
  finally
    Payload.Free;
  end;
end;

procedure TFormPrincipal.AtualizarStatus(AForcar: Boolean);
var
  Snap: TTelemetriaSnapInput;
begin
  AtualizarStatusTelaoInstantaneo;

  if (not AForcar) and (FTelemetriaUltimoTick <> 0) and
     (GetTickCount - FTelemetriaUltimoTick < 15000) then
    Exit;

  if FTelemetriaEmAndamento and (not AForcar) then
    Exit;

  Inc(FTelemetriaGen);
  FTelemetriaEmAndamento := True;

  Snap.DbConectadoInicial := (dmDados <> nil) and dmDados.cnMestre.Connected;
  Snap.FbServer := udmDados.G_ServidorFB;
  Snap.FbPath := udmDados.G_BancoFB;
  Snap.FbUser := udmDados.G_UsuarioFB;
  Snap.FbPass := udmDados.G_SenhaFB;
  Snap.AppDir := ExtractFilePath(ParamStr(0));
  Snap.PastaHinos := udmDados.G_CaminhoHinos;
  Snap.PastaDestaques := udmDados.G_CaminhoDestaques;
  if dmDados <> nil then
    Snap.SelPipe := dmDados.ObterHinariosSelecionados
  else
    Snap.SelPipe := '';

  TTelemetriaThread.Create(Handle, FTelemetriaGen, Snap);
end;

procedure TFormPrincipal.pbKpiDotPaint(Sender: TObject);
var
  Pb: TPaintBox;
  Idx: Integer;
begin
  if not (Sender is TPaintBox) then Exit;
  Pb := TPaintBox(Sender);
  Idx := Pb.Tag;
  if (Idx < 1) or (Idx > 5) then Idx := 1;

  Pb.Canvas.Brush.Color := clWhite;
  Pb.Canvas.Brush.Style := bsSolid;
  Pb.Canvas.FillRect(Pb.ClientRect);

  DrawSmoothRoundRect(Pb.Canvas, Rect(0, 0, 14, 14), 7, FKpiDotHalo[Idx], clNone, 0);
  DrawSmoothRoundRect(Pb.Canvas, Rect(3, 3, 11, 11), 4, FKpiDotCor[Idx], clNone, 0);
end;

procedure TFormPrincipal.pbStatusPillsPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  R: TRect;
  X, PillH, PillTop, PW: Integer;

  procedure DrawFooterPill(const AText: string; ABg, ABorder, ATxt, ADot: TColor);
  begin
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    PW := BentoMedirTextoW(C, AText) + 39;
    if X + PW > R.Right - 4 then Exit;
    BentoDrawPill(C, X, PillTop, PillH, AText, ABg, ABorder, ATxt, ADot);
    X := X + PW + 7;
  end;
begin
  if (pbStatusPills = nil) or (pbStatusPills.ClientWidth < 20) then Exit;
  R := pbStatusPills.ClientRect;
  C := BmpBufferParaCanvas(pbStatusPills, Bmp, RGB(15, 23, 42));
  try
    PillH := R.Bottom - 8;
    if PillH < 18 then PillH := 18;
    PillTop := (R.Bottom - PillH) div 2;
    X := 0;

    // Pill 1: Banco Firebird 2.5
    if FKPIs.DbConectado then
      DrawFooterPill(
        Format('Firebird 2.5: %d ms %s %.0f MB', [FKPIs.DbLatenciaMs, #149, FKPIs.DbTamanhoMB]),
        RGB(16, 49, 48), RGB(20, 92, 74), RGB(110, 231, 183), RGB(16, 185, 129))
    else
      DrawFooterPill('Firebird: Desconectado',
        RGB(62, 24, 34), RGB(145, 42, 54), RGB(252, 165, 165), RGB(239, 68, 68));

    // Pill 2: Pastas e Scripts
    if FKPIs.PastaHinosOk and FKPIs.PastaDestaquesOk and FKPIs.ScriptsHinoOk then
      DrawFooterPill('Pastas & Scripts OK',
        RGB(16, 49, 48), RGB(20, 92, 74), RGB(110, 231, 183), RGB(16, 185, 129))
    else
      DrawFooterPill('Verificar Pastas/Scripts',
        RGB(54, 41, 22), RGB(120, 79, 21), RGB(252, 211, 77), RGB(245, 158, 11));

    // Pill 3: Motor IA WMB
    if FKPIs.IndiceWmbFtsOk and FKPIs.GeminiApiKeyOk then
      DrawFooterPill('IA WMB: FTS5 + Gemini',
        RGB(16, 49, 48), RGB(20, 92, 74), RGB(110, 231, 183), RGB(16, 185, 129))
    else if FKPIs.IndiceWmbFtsOk then
      DrawFooterPill('IA WMB: FTS5 (Sem API Key)',
        RGB(54, 41, 22), RGB(120, 79, 21), RGB(252, 211, 77), RGB(245, 158, 11))
    else
      DrawFooterPill('IA WMB: Indice ausente',
        RGB(62, 24, 34), RGB(145, 42, 54), RGB(252, 165, 165), RGB(239, 68, 68));

    // Pill 4: Projecao / Monitores
    if FKPIs.TelaoAoVivo then
      DrawFooterPill('Tel'#227'o AO VIVO',
        RGB(24, 44, 79), RGB(47, 89, 161), RGB(147, 197, 253), RGB(59, 130, 246))
    else if FKPIs.QtdMonitores >= 2 then
      DrawFooterPill(Format('Tel'#227'o: %d Monitores (%s)', [FKPIs.QtdMonitores, FKPIs.MonitorTelaoTexto]),
        RGB(16, 49, 48), RGB(20, 92, 74), RGB(110, 231, 183), RGB(16, 185, 129))
    else
      DrawFooterPill('1 Monitor (Sem Tel'#227'o)',
        RGB(54, 41, 22), RGB(120, 79, 21), RGB(252, 211, 77), RGB(245, 158, 11));

    // Pill 5: Versao, Release & Auditoria
    if FKPIs.FalhasLoginHoje > 0 then
      DrawFooterPill(Format('v%s %s %d falha(s) login', [FKPIs.VersaoSistema, #149, FKPIs.FalhasLoginHoje]),
        RGB(54, 41, 22), RGB(120, 79, 21), RGB(252, 211, 77), RGB(245, 158, 11))
    else
      DrawFooterPill(Format('v%s %s Rel. %d %s %d op.', [FKPIs.VersaoSistema, #149, FKPIs.ReleaseBanco, #149, FKPIs.OperadoresAtivos]),
        RGB(30, 41, 59), RGB(60, 77, 102), RGB(203, 213, 225), RGB(148, 163, 184));

    pbStatusPills.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure DrawBentoRowBox(C: TCanvas; const R: TRect; AHot: Boolean; AAlert: Boolean = False);
var
  Bg, Brd: TColor;
begin
  if AHot then
    Bg := RGB(239, 246, 255)
  else if AAlert then
    Bg := RGB(254, 242, 242)
  else
    Bg := RGB(248, 250, 252);

  if AHot then
    Brd := RGB(147, 197, 253)
  else if AAlert then
    Brd := RGB(252, 165, 165)
  else
    Brd := RGB(219, 227, 238);

  DrawSmoothRoundRect(C, R, 7, Bg, Brd, 1);
end;

procedure TFormPrincipal.AbrirConfigCaminhos;
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormConfiguracoes, 'Configura'#231#245'es', Frm);
  if Frm is TFormConfiguracoes then
  begin
    if TFormConfiguracoes(Frm).tsCaminhos <> nil then
    begin
      if TFormConfiguracoes(Frm).tabBarConfig <> nil then
      begin
        TFormConfiguracoes(Frm).tabBarConfig.SyncTabs;
        TFormConfiguracoes(Frm).tabBarConfig.ActivateTab(TFormConfiguracoes(Frm).tsCaminhos.PageIndex);
      end;
      if TFormConfiguracoes(Frm).pgcConfig <> nil then
        TFormConfiguracoes(Frm).pgcConfig.ActivePage := TFormConfiguracoes(Frm).tsCaminhos;
    end;
  end;
end;

procedure TFormPrincipal.AbrirConfigAuditoriaOuCaminhos;
var
  Frm: TForm;
  AlvoTab: TTabSheet;
begin
  GerenciadorAbas.AbrirAba(TFormConfiguracoes, 'Configura'#231#245'es', Frm);
  if Frm is TFormConfiguracoes then
  begin
    AlvoTab := TFormConfiguracoes(Frm).tsCaminhos;
    if SameText(Trim(udmDados.G_Permissao), 'ADMIN') and
       (TFormConfiguracoes(Frm).tsOperadores <> nil) then
      AlvoTab := TFormConfiguracoes(Frm).tsOperadores;
    if AlvoTab <> nil then
    begin
      if TFormConfiguracoes(Frm).tabBarConfig <> nil then
      begin
        TFormConfiguracoes(Frm).tabBarConfig.SyncTabs;
        TFormConfiguracoes(Frm).tabBarConfig.ActivateTab(AlvoTab.PageIndex);
      end;
      if TFormConfiguracoes(Frm).pgcConfig <> nil then
        TFormConfiguracoes(Frm).pgcConfig.ActivePage := AlvoTab;
    end;
  end;
end;

procedure TFormPrincipal.AbrirBibliaAba(AIdx: Integer);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
  if (Frm is TFormBibliaMens) and (TFormBibliaMens(Frm).tabBarBibliaMens <> nil) then
    TFormBibliaMens(Frm).tabBarBibliaMens.ActivateTab(AIdx);
end;

procedure TFormPrincipal.QuickNovoDestaqueClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormDestaques, 'Destaques do Culto', Frm);
  if Frm is TFormDestaques then
    TFormDestaques(Frm).btnNovoDestaqueClick(nil);
end;

procedure TFormPrincipal.QuickEstudosClick(Sender: TObject);
begin
  AbrirBibliaAba(4); { tsEstudo }
end;

procedure TFormPrincipal.btnAbrirAgendaClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormAgendaCulto, 'Agenda do Culto', Frm);
  if Frm is TFormAgendaCulto then
    TFormAgendaCulto(Frm).Recarregar;
end;

procedure TFormPrincipal.pbModulosHdrPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  TopY: Integer;
begin
  if (FpbModulosHdr = nil) or (FpbModulosHdr.ClientWidth < 40) then Exit;
  C := BmpBufferParaCanvas(FpbModulosHdr, Bmp);
  try
    BentoDrawHeader(C, FpbModulosHdr.ClientWidth,
      'M'#243'dulos de Opera'#231#227'o', '5 atalhos diretos',
      RGB(219, 234, 254), RGB(191, 219, 254), RGB(29, 78, 216), TopY);
    FpbModulosHdr.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormPrincipal.pbChecklistPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, TopY, I, RowH, Gap, Y, LeftTagW, RightTagW, AlertCnt: Integer;
  RR, TitR, SubR: TRect;
  PStatus, PTit, PSub, PRight: array[0..3] of string;
  PBg, PBrd, PTxt: array[0..3] of TColor;
begin
  if (FpbChecklist = nil) or (FpbChecklist.ClientWidth < 60) then Exit;
  W := FpbChecklist.ClientWidth;
  H := FpbChecklist.ClientHeight;
  C := BmpBufferParaCanvas(FpbChecklist, Bmp);
  try
    AlertCnt := 0;

    // 0: Projecao / Telao
    if FKPIs.TelaoAoVivo then
    begin
      PStatus[0] := 'AO VIVO';
      PBg[0] := RGB(219, 234, 254); PBrd[0] := RGB(147, 197, 253); PTxt[0] := RGB(29, 78, 216);
      PTit[0] := 'Proje'#231#227'o / Tel'#227'o Ativo';
      PSub[0] := Format('Transmitindo %s (%s)', [FKPIs.MonitorTelaoTexto, Format('%d monitor(es)', [FKPIs.QtdMonitores])]);
      PRight[0] := 'Tel'#227'o ON';
    end
    else if FKPIs.QtdMonitores >= 2 then
    begin
      PStatus[0] := 'OK';
      PBg[0] := RGB(220, 252, 231); PBrd[0] := RGB(167, 243, 208); PTxt[0] := RGB(22, 101, 52);
      PTit[0] := 'Proje'#231#227'o / Tel'#227'o (Windows)';
      PSub[0] := Format('%d monitores %s Padr'#227'o %s', [FKPIs.QtdMonitores, #149, FKPIs.MonitorTelaoTexto]);
      PRight[0] := 'Pronto';
    end
    else
    begin
      Inc(AlertCnt);
      PStatus[0] := 'Aten'#231#227'o';
      PBg[0] := RGB(254, 243, 199); PBrd[0] := RGB(253, 230, 138); PTxt[0] := RGB(146, 64, 14);
      PTit[0] := 'Proje'#231#227'o / Tel'#227'o (Windows)';
      PSub[0] := 'Apenas 1 monitor conectado no momento';
      PRight[0] := 'Configurar ->';
    end;

    // 1: Firebird 2.5
    if FKPIs.DbConectado then
    begin
      PStatus[1] := 'OK';
      PBg[1] := RGB(220, 252, 231); PBrd[1] := RGB(167, 243, 208); PTxt[1] := RGB(22, 101, 52);
      PTit[1] := 'Banco Firebird 2.5 Conectado';
      PSub[1] := Format('Lat'#234'ncia %d ms %s %.0f MB %s Release %d',
        [FKPIs.DbLatenciaMs, #149, FKPIs.DbTamanhoMB, #149, FKPIs.ReleaseBanco]);
      PRight[1] := 'Ativo';
    end
    else
    begin
      Inc(AlertCnt);
      PStatus[1] := 'Alerta';
      PBg[1] := RGB(254, 226, 226); PBrd[1] := RGB(254, 202, 202); PTxt[1] := RGB(185, 28, 28);
      PTit[1] := 'Banco Firebird 2.5 Desconectado';
      PSub[1] := 'Clique para testar novamente a conex'#227'o';
      PRight[1] := 'Reconectar';
    end;

    // 2: Pastas e Scripts
    if FKPIs.PastaHinosOk and FKPIs.PastaDestaquesOk and FKPIs.ScriptsHinoOk then
    begin
      PStatus[2] := 'OK';
      PBg[2] := RGB(220, 252, 231); PBrd[2] := RGB(167, 243, 208); PTxt[2] := RGB(22, 101, 52);
      PTit[2] := 'Pastas PPTX, Destaques & Scripts';
      if FKPIs.HinosSemLetra > 0 then
        PSub[2] := Format('Pastas OK %s %d hino(s) sem letra indexada', [#149, FKPIs.HinosSemLetra])
      else
        PSub[2] := 'template_hino.pptx e index_hinos.ps1 prontos';
      PRight[2] := 'Verificado';
    end
    else
    begin
      Inc(AlertCnt);
      PStatus[2] := 'Alerta';
      PBg[2] := RGB(254, 226, 226); PBrd[2] := RGB(254, 202, 202); PTxt[2] := RGB(185, 28, 28);
      PTit[2] := 'Pastas PPTX, Destaques ou Scripts';
      PSub[2] := 'Caminho de hinos/TXT ou script PS1 pendente';
      PRight[2] := 'Corrigir ->';
    end;

    // 3: IA WMB FTS5 + Gemini
    if FKPIs.IndiceWmbFtsOk and FKPIs.GeminiApiKeyOk then
    begin
      PStatus[3] := 'OK';
      PBg[3] := RGB(220, 252, 231); PBrd[3] := RGB(167, 243, 208); PTxt[3] := RGB(22, 101, 52);
      PTit[3] := 'IA WMB (SQLite FTS5 + Gemini)';
      PSub[3] := Format('%s %s indexados e API Gemini ativa', [FormatarMilhar(FKPIs.TotalParagrafosWMB), #167]);
      PRight[3] := 'Abrir IA ->';
    end
    else if FKPIs.IndiceWmbFtsOk then
    begin
      Inc(AlertCnt);
      PStatus[3] := 'Aten'#231#227'o';
      PBg[3] := RGB(254, 243, 199); PBrd[3] := RGB(253, 230, 138); PTxt[3] := RGB(146, 64, 14);
      PTit[3] := Format('IA WMB (FTS5 Ativo %s Sem Gemini)', [#149]);
      PSub[3] := Format('Base %.1f MB local %s Chave API n'#227'o configurada', [FKPIs.IndiceWmbMB, #149]);
      PRight[3] := 'Revisar';
    end
    else
    begin
      Inc(AlertCnt);
      PStatus[3] := 'Alerta';
      PBg[3] := RGB(254, 226, 226); PBrd[3] := RGB(254, 202, 202); PTxt[3] := RGB(185, 28, 28);
      PTit[3] := 'IA WMB (wmb_index.db Ausente)';
      PSub[3] := 'Arquivo DATA\wmb_index.db n'#227'o encontrado';
      PRight[3] := 'Verificar';
    end;

    if AlertCnt = 0 then
      BentoDrawHeader(C, W, 'Checklist Pr'#233'-Culto', 'Tudo pronto',
        RGB(220, 252, 231), RGB(167, 243, 208), RGB(22, 101, 52), TopY)
    else
      BentoDrawHeader(C, W, 'Checklist Pr'#233'-Culto', Format('%d aten'#231#227'o', [AlertCnt]),
        RGB(254, 243, 199), RGB(253, 230, 138), RGB(180, 83, 9), TopY);

    Gap := 4;
    RowH := (H - TopY - 2 - (Gap * 3)) div 4;
    if RowH < 26 then RowH := 26;

    for I := 0 to 3 do
    begin
      Y := TopY + I * (RowH + Gap);
      RR := Rect(0, Y, W, Y + RowH);
      FCheckRects[I] := RR;
      DrawBentoRowBox(C, RR, FCheckHover = I);

      LeftTagW := BentoDrawPill(C, RR.Left + 7, Y + (RowH - 20) div 2, 20, PStatus[I],
        PBg[I], PBrd[I], PTxt[I]);

      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      RightTagW := BentoMedirTextoW(C, PRight[I]);
      C.Font.Color := RGB(100, 116, 139);
      if Pos('->', PRight[I]) > 0 then
        C.Font.Color := RGB(37, 99, 235);
      BentoDrawText(C, PRight[I], Rect(RR.Right - RightTagW - 10, Y, RR.Right - 8, Y + RowH),
        DT_RIGHT or DT_VCENTER or DT_SINGLELINE);

      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(15, 23, 42);
      TitR := Rect(RR.Left + 7 + LeftTagW + 8, Y + 2, RR.Right - RightTagW - 16, Y + (RowH div 2) + 2);
      BentoDrawText(C, PTit[I], TitR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

      C.Font.Style := [];
      C.Font.Color := RGB(100, 116, 139);
      SubR := Rect(TitR.Left, Y + (RowH div 2) - 1, TitR.Right, Y + RowH - 2);
      BentoDrawText(C, PSub[I], SubR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
    end;

    FpbChecklist.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormPrincipal.pbChecklistMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
begin
  Hit := BentoHitRect(FCheckRects, 4, X, Y);
  if Hit <> FCheckHover then
  begin
    FCheckHover := Hit;
    FpbChecklist.Invalidate;
  end;
end;

procedure TFormPrincipal.pbChecklistMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
begin
  if Button <> mbLeft then Exit;
  Hit := BentoHitRect(FCheckRects, 4, X, Y);
  case Hit of
    0, 2: AbrirConfigCaminhos;
    1:
      begin
        if not FKPIs.DbConectado then
          AbrirConfigCaminhos
        else
          AtualizarStatus(True);
      end;
    3: AbrirBibliaAba(5); { tsPesquisaIA }
  end;
end;

procedure TFormPrincipal.pbFilaPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, TopY, I, RowH, Gap, Y, MaxFit, ChipW, PillW: Integer;
  BadgeTxt, AudioTxt, SubTxt, KindTxt: string;
  BadgeBg, BadgeBrd, BadgeTxtCol, KBg, KBrd, KTxt: TColor;
  RR, TitR, SubR: TRect;
begin
  if (FpbFila = nil) or (FpbFila.ClientWidth < 60) then Exit;
  W := FpbFila.ClientWidth;
  H := FpbFila.ClientHeight;
  C := BmpBufferParaCanvas(FpbFila, Bmp);
  try
    FFilaVisCount := 0;

    if FKPIs.MateriasAusentes > 0 then
    begin
      BadgeTxt := Format('%d ausente(s)!', [FKPIs.MateriasAusentes]);
      BadgeBg := RGB(254, 226, 226); BadgeBrd := RGB(254, 202, 202); BadgeTxtCol := RGB(185, 28, 28);
    end
    else if FKPIs.TotalMaterias = 0 then
    begin
      BadgeTxt := 'Fila vazia';
      BadgeBg := RGB(241, 245, 249); BadgeBrd := RGB(226, 232, 240); BadgeTxtCol := RGB(100, 116, 139);
    end
    else
    begin
      BadgeTxt := Format('%d itens (%d v'#237'd %s %d img)', [FKPIs.TotalMaterias, FKPIs.MateriasVideo, #149, FKPIs.MateriasImagem]);
      BadgeBg := RGB(219, 234, 254); BadgeBrd := RGB(191, 219, 254); BadgeTxtCol := RGB(29, 78, 216);
    end;

    BentoDrawHeader(C, W, 'Fila de Mat'#233'rias do Culto', BadgeTxt,
      BadgeBg, BadgeBrd, BadgeTxtCol, TopY);

    if FKPIs.QtdFilaItens = 0 then
    begin
      RR := Rect(0, TopY + 4, W, H - 4);
      DrawBentoRowBox(C, RR, FFilaHover = 0);
      FFilaRects[0] := RR;
      FFilaVisCount := 1;
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 9;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(71, 85, 105);
      BentoDrawText(C, 'Nenhuma mat'#233'ria separada na fila',
        Rect(RR.Left + 12, RR.Top + 14, RR.Right - 12, RR.Top + 36), DT_CENTER or DT_SINGLELINE);
      C.Font.Size := 8;
      C.Font.Style := [];
      C.Font.Color := RGB(100, 116, 139);
      BentoDrawText(C, 'Use o bot'#227'o abaixo para adicionar v'#237'deos ou imagens ao tel'#227'o',
        Rect(RR.Left + 12, RR.Top + 36, RR.Right - 12, RR.Bottom - 8), DT_CENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
    end
    else
    begin
      Gap := 3;
      RowH := (H - TopY - 2 - (Gap * (FKPIs.QtdFilaItens - 1))) div FKPIs.QtdFilaItens;
      if RowH > 34 then RowH := 34;
      if RowH < 25 then RowH := 25;
      MaxFit := (H - TopY + Gap) div (RowH + Gap);
      if MaxFit > FKPIs.QtdFilaItens then MaxFit := FKPIs.QtdFilaItens;
      if MaxFit < 1 then MaxFit := 1;
      FFilaVisCount := MaxFit;

      for I := 0 to MaxFit - 1 do
      begin
        Y := TopY + I * (RowH + Gap);
        RR := Rect(0, Y, W, Y + RowH);
        FFilaRects[I] := RR;
        DrawBentoRowBox(C, RR, FFilaHover = I, not FKPIs.FilaMaterias[I].ArquivoExiste);

        ChipW := BentoDrawPill(C, RR.Left + 6, Y + (RowH - 19) div 2, 19,
          '#' + IntToStr(I + 1), RGB(219, 234, 254), RGB(191, 219, 254), RGB(29, 78, 216));

        if not FKPIs.FilaMaterias[I].ArquivoExiste then
        begin
          KindTxt := 'AUSENTE';
          KBg := RGB(254, 226, 226); KBrd := RGB(254, 202, 202); KTxt := RGB(185, 28, 28);
        end
        else if Pos('VIDEO', FKPIs.FilaMaterias[I].Tipo) > 0 then
        begin
          KindTxt := 'V'#205'DEO';
          KBg := RGB(224, 231, 255); KBrd := RGB(199, 210, 254); KTxt := RGB(55, 48, 163);
        end
        else
        begin
          KindTxt := 'IMAGEM';
          KBg := RGB(209, 250, 229); KBrd := RGB(167, 243, 208); KTxt := RGB(6, 95, 70);
        end;

        PillW := BentoDrawPillRight(C, RR.Right - 7, Y + (RowH - 19) div 2, 19,
          KindTxt, KBg, KBrd, KTxt);

        C.Font.Name := ObterNomeFonte;
        C.Font.Size := 8;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(15, 23, 42);
        TitR := Rect(RR.Left + 6 + ChipW + 7, Y + 1, RR.Right - PillW - 14, Y + (RowH div 2) + 2);
        BentoDrawText(C, FKPIs.FilaMaterias[I].Titulo, TitR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

        if FKPIs.FilaMaterias[I].AudioAtivo then AudioTxt := #193'udio ON' else AudioTxt := 'Mudo';
        if not FKPIs.FilaMaterias[I].ArquivoExiste then
          SubTxt := 'Arquivo n'#227'o encontrado em disco!'
        else if FKPIs.FilaMaterias[I].DuracaoSeg > 0 then
          SubTxt := Format('%s %s %s %s Em disco',
            [AudioTxt, #149, FormatarDuracaoCurta(FKPIs.FilaMaterias[I].DuracaoSeg), #149])
        else if FKPIs.FilaMaterias[I].LoopAtivo then
          SubTxt := AudioTxt + ' ' + #149 + ' Loop ON ' + #149 + ' Em disco'
        else
          SubTxt := AudioTxt + ' ' + #149 + ' Arquivo validado em disco';

        C.Font.Style := [];
        if not FKPIs.FilaMaterias[I].ArquivoExiste then
          C.Font.Color := RGB(185, 28, 28)
        else
          C.Font.Color := RGB(100, 116, 139);
        SubR := Rect(TitR.Left, Y + (RowH div 2) - 1, TitR.Right, Y + RowH - 2);
        if RowH >= 28 then
          BentoDrawText(C, SubTxt, SubR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
      end;
    end;

    FpbFila.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormPrincipal.pbFilaMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
begin
  Hit := BentoHitRect(FFilaRects, FFilaVisCount, X, Y);
  if Hit <> FFilaHover then
  begin
    FFilaHover := Hit;
    FpbFila.Invalidate;
  end;
end;

procedure TFormPrincipal.pbFilaMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
  Frm: TForm;
begin
  if Button <> mbLeft then Exit;
  Hit := BentoHitRect(FFilaRects, FFilaVisCount, X, Y);
  if Hit >= 0 then
  begin
    GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
    if (Hit < FKPIs.QtdFilaItens) and (FKPIs.FilaMaterias[Hit].IdMateria > 0) and
       (Frm is TFormMaterias) then
      TFormMaterias(Frm).SelecionarMateriaPorID(FKPIs.FilaMaterias[Hit].IdMateria);
  end;
end;

procedure TFormPrincipal.pbRecentesPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, TopY, I, MaxFit, RowH, Gap, Y, PillW: Integer;
  RR, TitR, SubR: TRect;
  TagTxt: string;
  TBg, TBrd, TTxt: TColor;
begin
  if (FpbRecentes = nil) or (FpbRecentes.ClientWidth < 60) then Exit;
  W := FpbRecentes.ClientWidth;
  H := FpbRecentes.ClientHeight;
  C := BmpBufferParaCanvas(FpbRecentes, Bmp);
  try
    FRecentesVisCount := 0;
    BentoDrawHeader(C, W, #218'ltimos Cultos & Estudos', 'Hist'#243'rico',
      RGB(219, 234, 254), RGB(191, 219, 254), RGB(29, 78, 216), TopY);

    if FKPIs.QtdRecentes = 0 then
    begin
      RR := Rect(0, TopY + 2, W, H - 2);
      DrawBentoRowBox(C, RR, FRecentesHover = 0);
      FRecentesRects[0] := RR;
      FRecentesVisCount := 1;
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [];
      C.Font.Color := RGB(100, 116, 139);
      BentoDrawText(C, 'Nenhum destaque ou estudo registrado ainda',
        RR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
    end
    else
    begin
      Gap := 4;
      if H < 105 then MaxFit := 2 else MaxFit := 3;
      if MaxFit > FKPIs.QtdRecentes then MaxFit := FKPIs.QtdRecentes;
      RowH := (H - TopY - 2 - (Gap * (MaxFit - 1))) div MaxFit;
      if RowH > 34 then RowH := 34;
      if RowH < 24 then RowH := 24;
      FRecentesVisCount := MaxFit;

      for I := 0 to MaxFit - 1 do
      begin
        Y := TopY + I * (RowH + Gap);
        RR := Rect(0, Y, W, Y + RowH);
        FRecentesRects[I] := RR;
        DrawBentoRowBox(C, RR, FRecentesHover = I);

        if FKPIs.Recentes[I].EhEstudo then
        begin
          TagTxt := 'Estudo';
          TBg := RGB(219, 234, 254); TBrd := RGB(191, 219, 254); TTxt := RGB(30, 64, 175);
        end
        else
        begin
          TagTxt := 'Destaque';
          TBg := RGB(220, 252, 231); TBrd := RGB(167, 243, 208); TTxt := RGB(22, 101, 52);
        end;

        PillW := BentoDrawPillRight(C, RR.Right - 6, Y + (RowH - 19) div 2, 19,
          TagTxt, TBg, TBrd, TTxt);

        C.Font.Name := ObterNomeFonte;
        C.Font.Size := 8;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(15, 23, 42);
        TitR := Rect(RR.Left + 8, Y + 1, RR.Right - PillW - 12, Y + (RowH div 2) + 2);
        BentoDrawText(C, FKPIs.Recentes[I].Titulo, TitR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

        C.Font.Style := [];
        C.Font.Color := RGB(100, 116, 139);
        SubR := Rect(RR.Left + 8, Y + (RowH div 2) - 1, RR.Right - PillW - 12, Y + RowH - 2);
        if RowH >= 26 then
          BentoDrawText(C, FKPIs.Recentes[I].Subtitulo, SubR,
            DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
      end;
    end;

    FpbRecentes.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormPrincipal.pbRecentesMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
begin
  Hit := BentoHitRect(FRecentesRects, FRecentesVisCount, X, Y);
  if Hit <> FRecentesHover then
  begin
    FRecentesHover := Hit;
    FpbRecentes.Invalidate;
  end;
end;

procedure TFormPrincipal.pbRecentesMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
  Frm: TForm;
  IdReg: Integer;
begin
  if Button <> mbLeft then Exit;
  Hit := BentoHitRect(FRecentesRects, FRecentesVisCount, X, Y);
  if Hit < 0 then Exit;
  if FKPIs.QtdRecentes = 0 then
    btnAbrirDestaquesClick(nil)
  else if Hit < FKPIs.QtdRecentes then
  begin
    IdReg := FKPIs.Recentes[Hit].IdRegistro;
    if FKPIs.Recentes[Hit].EhEstudo then
    begin
      AbrirBibliaAba(4);
      if (IdReg > 0) and (GerenciadorAbas <> nil) then
      begin
        GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
        if Frm is TFormBibliaMens then
          TFormBibliaMens(Frm).AbrirEstudoPorID(IdReg);
      end;
    end
    else if IdReg > 0 then
    begin
      GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque,
        'Destaque: ' + FKPIs.Recentes[Hit].Titulo,
        'DESTAQUE_' + IntToStr(IdReg), Frm);
      if (Frm is TFormCadDestaque) and (TFormCadDestaque(Frm).IdDestaque <> IdReg) then
        TFormCadDestaque(Frm).CarregarDestaque(IdReg);
    end
    else
      btnAbrirDestaquesClick(nil);
  end;
end;

procedure TFormPrincipal.pbAcervoPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, TopY, I, BarAreaH, BarRowH, MaxTotal, Y, LblW, NumW, TrackLeft, TrackW, FillW, LogH, PillW: Integer;
  TrackR, FillR: TRect;
  BarCols: array[0..2] of TColor;
  LogTxt, PillTxt: string;
  PBg, PBrd, PTxt: TColor;
begin
  if (FpbAcervo = nil) or (FpbAcervo.ClientWidth < 60) then Exit;
  W := FpbAcervo.ClientWidth;
  H := FpbAcervo.ClientHeight;
  C := BmpBufferParaCanvas(FpbAcervo, Bmp);
  try
    FAcervoBarCount := 0;
    BentoDrawHeader(C, W, 'Hin'#225'rios & Auditoria',
      Format('%s hinos', [FormatarMilhar(FKPIs.TotalHinos)]),
      RGB(219, 234, 254), RGB(191, 219, 254), RGB(29, 78, 216), TopY);

    BarCols[0] := RGB(37, 99, 235);
    BarCols[1] := RGB(79, 70, 229);
    BarCols[2] := RGB(5, 150, 105);

    LogH := 24;
    if H < 116 then LogH := 22;
    FAcervoLogRect := Rect(0, H - LogH - 1, W, H - 1);
    BarAreaH := FAcervoLogRect.Top - TopY - 5;

    if FKPIs.QtdHinariosDist > 0 then
    begin
      MaxTotal := FKPIs.HinariosDist[0].Total;
      if MaxTotal <= 0 then MaxTotal := 1;
      FAcervoBarCount := FKPIs.QtdHinariosDist;
      if FAcervoBarCount > 3 then FAcervoBarCount := 3;

      BarRowH := BarAreaH div FAcervoBarCount;
      if BarRowH > 24 then BarRowH := 24;
      if BarRowH < 15 then BarRowH := 15;

      LblW := Round(W * 0.38);
      if LblW > 140 then LblW := 140;
      if LblW < 76 then LblW := 76;
      NumW := 38;
      TrackLeft := LblW + 6;
      TrackW := W - TrackLeft - NumW - 6;

      for I := 0 to FAcervoBarCount - 1 do
      begin
        Y := TopY + I * BarRowH;
        FAcervoBarRects[I] := Rect(0, Y, W, Y + BarRowH);
        if FAcervoHover = I then
          DrawSmoothRoundRect(C, FAcervoBarRects[I], 5, RGB(239, 246, 255), clNone, 0);

        C.Font.Name := ObterNomeFonte;
        C.Font.Size := 8;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(71, 85, 105);
        BentoDrawText(C, FKPIs.HinariosDist[I].Pasta,
          Rect(2, Y, LblW, Y + BarRowH), DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

        if TrackW > 20 then
        begin
          TrackR := Rect(TrackLeft, Y + (BarRowH - 7) div 2, TrackLeft + TrackW, Y + (BarRowH + 7) div 2);
          DrawSmoothRoundRect(C, TrackR, 3, RGB(226, 232, 240), clNone, 0);
          FillW := Round((FKPIs.HinariosDist[I].Total / MaxTotal) * TrackW);
          if FillW < 8 then FillW := 8;
          if FillW > TrackW then FillW := TrackW;
          FillR := Rect(TrackR.Left, TrackR.Top, TrackR.Left + FillW, TrackR.Bottom);
          DrawSmoothRoundRect(C, FillR, 3, BarCols[I mod 3], clNone, 0);
        end;

        C.Font.Color := RGB(15, 23, 42);
        BentoDrawText(C, FormatarMilhar(FKPIs.HinariosDist[I].Total),
          Rect(W - NumW, Y, W - 2, Y + BarRowH), DT_RIGHT or DT_VCENTER or DT_SINGLELINE);
      end;
    end
    else
    begin
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [];
      C.Font.Color := RGB(100, 116, 139);
      BentoDrawText(C, 'Nenhum hin'#225'rio indexado no momento',
        Rect(4, TopY + 4, W - 4, FAcervoLogRect.Top - 4), DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    // Faixa inferior: Ultimo Log do Sistema
    DrawBentoRowBox(C, FAcervoLogRect, FAcervoHover = 99);
    if FKPIs.FalhasLoginHoje > 0 then
    begin
      PillTxt := Format('%d falha(s)', [FKPIs.FalhasLoginHoje]);
      PBg := RGB(254, 243, 199); PBrd := RGB(253, 230, 138); PTxt := RGB(146, 64, 14);
    end
    else
    begin
      PillTxt := 'Auditoria OK';
      PBg := RGB(220, 252, 231); PBrd := RGB(167, 243, 208); PTxt := RGB(22, 101, 52);
    end;

    PillW := BentoDrawPillRight(C, FAcervoLogRect.Right - 5,
      FAcervoLogRect.Top + (LogH - 17) div 2, 17, PillTxt, PBg, PBrd, PTxt);

    if FKPIs.UltimoLogAcao <> '' then
      LogTxt := Trim(Format('Log: %s (%s) %s %s', [FKPIs.UltimoLogAcao, FKPIs.UltimoLogUsuario, #149, FKPIs.UltimoLogHora]))
    else
      LogTxt := Format('%d operador(es) ativo(s)', [FKPIs.OperadoresAtivos]);

    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(71, 85, 105);
    BentoDrawText(C, LogTxt,
      Rect(FAcervoLogRect.Left + 7, FAcervoLogRect.Top, FAcervoLogRect.Right - PillW - 10, FAcervoLogRect.Bottom),
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    FpbAcervo.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormPrincipal.pbAcervoMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
begin
  if PtInRect(FAcervoLogRect, Point(X, Y)) then
    Hit := 99
  else
    Hit := BentoHitRect(FAcervoBarRects, FAcervoBarCount, X, Y);
  if Hit <> FAcervoHover then
  begin
    FAcervoHover := Hit;
    FpbAcervo.Invalidate;
  end;
end;

procedure TFormPrincipal.pbAcervoMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Hit: Integer;
  Frm: TForm;
begin
  if Button <> mbLeft then Exit;
  if PtInRect(FAcervoLogRect, Point(X, Y)) then
    AbrirConfigAuditoriaOuCaminhos
  else
  begin
    Hit := BentoHitRect(FAcervoBarRects, FAcervoBarCount, X, Y);
    if Hit >= 0 then
    begin
      GerenciadorAbas.AbrirAba(TFormHinos, 'Letras de Hinos', Frm);
      if (Hit < FKPIs.QtdHinariosDist) and (FKPIs.HinariosDist[Hit].PastaRaw <> '') and
         (Frm is TFormHinos) then
        TFormHinos(Frm).SelecionarHinarioPorNome(FKPIs.HinariosDist[Hit].PastaRaw);
    end;
  end;
end;

procedure TFormPrincipal.btnAtualizarStatusClick(Sender: TObject);
begin
  AtualizarStatus(True);
end;

procedure TFormPrincipal.pgcAbasChange(Sender: TObject);
begin
  if (pgcAbas <> nil) and (pgcAbas.ActivePage = tabPrincipal) then
  begin
    FTickStatus := 0;
    AtualizarStatus(False);
  end;
end;

procedure TFormPrincipal.btnProximaMensagemClick(Sender: TObject);
begin
  CarregarMensagemDoDia;
end;

procedure TFormPrincipal.btnAbrirHinosClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormHinos, 'Letras de Hinos', Frm);
end;

procedure TFormPrincipal.btnAbrirBibliaClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
end;

procedure TFormPrincipal.btnAbrirMateriasClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
end;

procedure TFormPrincipal.btnAbrirDestaquesClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormDestaques, 'Destaques do Culto', Frm);
end;

procedure TFormPrincipal.btnAbrirConfigClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormConfiguracoes, 'Configura'#231#245'es', Frm);
end;

procedure TFormPrincipal.btnFecharAbaClick(Sender: TObject);
begin
  GerenciadorAbas.FecharAbaAtiva;
end;

procedure TFormPrincipal.btnLogoutClick(Sender: TObject);
var
  Res: TModalResult;
  FrmLogin: TFormLogin;
  AntigoOperador: string;
begin
  Res := WebPerguntar3Opcoes('Sess'#227'o do Operador',
    'Deseja encerrar o sistema Letras Utility ou apenas trocar de operador?',
    'Sair do Sistema', 'Trocar Operador', 'Cancelar');

  if Res = mrYes then
  begin
    Close;
    Exit;
  end;

  if Res = mrNo then
  begin
    GerenciadorAbas.FecharTodasAbas;
    if (GerenciadorAbas.PageControl <> nil) and (GerenciadorAbas.PageControl.PageCount > 1) then
      Exit;

    AntigoOperador := udmDados.G_UsuarioLogado;
    FrmLogin := TFormLogin.Create(nil);
    try
      if FrmLogin.ShowModal = mrOk then
      begin
        lblOperadorInfo.Caption := 'Operador: ' + udmDados.G_NomeOperador + ' (' + udmDados.G_UsuarioLogado + ')';
        lblPerfilInfo.Caption   := 'Perfil: ' + udmDados.G_Permissao;
        dmDados.GravarLogSistema('AUTENTICACAO', 'TROCA_OPERADOR',
          'Operador alternado de ' + AntigoOperador + ' para ' + udmDados.G_UsuarioLogado);
        RefreshCockpitUI;
      end;
    finally
      FrmLogin.Free;
    end;
  end;
end;

procedure TFormPrincipal.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  Application.Terminate;
end;

procedure TFormPrincipal.WMVmixWebAction(var Msg: TMessage);
begin
  WebControllerServer.ProcessarFilaAcoes;
end;

procedure TFormPrincipal.FormGlobalKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if ShortcutsMidiManager.ProcessarTeclaFormulario(Key, Shift) then
    Key := 0;
end;

procedure TFormPrincipal.OnGlobalStudioAction(const AAcao, AParam: string);
begin
  ProjectionManager.DespacharAcaoRemota(AAcao, AParam);
end;

procedure TFormPrincipal.FormDestroy(Sender: TObject);
begin
  FTelemetriaGen := -1;
  FTelemetriaEmAndamento := False;
  ProjectionManager.UnregisterStudioHandler(nil);
  WebControllerServer.OnAction := nil;
  WebControllerServer.Parar;
  ShortcutsMidiManager.OnExecuteAction := nil;
  ShortcutsMidiManager.AtivarGlobalHotKeys(False);
  ShortcutsMidiManager.FecharMidiDevice;
  if GerenciadorAbas <> nil then
    GerenciadorAbas.Finalizar;
end;

procedure TFormPrincipal.tmrRelogioTimer(Sender: TObject);
var
  TelaoAtivoAgora: Boolean;
begin
  lblHora.Caption := FormatDateTime('dd/mm/yyyy hh:nn:ss', Now);

  // Atualiza status visual do Telao imediatamente se mudou
  TelaoAtivoAgora := (FormExibicao <> nil) and FormExibicao.Visible;
  if (TelaoAtivoAgora <> FKPIs.TelaoAoVivo) or (Screen.MonitorCount <> FKPIs.QtdMonitores) then
  begin
    AtualizarStatusTelaoInstantaneo;
    FTickStatus := 0;
    Exit;
  end;

  // Refresh automatico de KPIs e saude a cada 30 segundos enquanto na aba principal
  Inc(FTickStatus);
  if FTickStatus >= 30 then
  begin
    FTickStatus := 0;
    if (pgcAbas <> nil) and (pgcAbas.ActivePage = tabPrincipal) then
      AtualizarStatus(False);
  end;
end;

end.
