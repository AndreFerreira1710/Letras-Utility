unit uFormEditorHino;

{==============================================================================
  Letras Utility - Estudio Visual de Camadas da Projecao de Hinos
  Reproduz o mesmo fluxo WYSIWYG da Biblia e Mensagem (EstilosHino.ini).
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Math,
  uHinoSlideEngine,
  uWebButton, uWebIcons, uWebLabel, uWebPanel, uWebInput, uWebDialog,
  uWebTabBar, uWebListBox, uWebToggle, uWebTrackBar;

type
  THinoHandleArrasto = (
    hhaNenhum,
    hhaMover,
    hhaSupEsq, hhaSupMeio, hhaSupDir,
    hhaMeioEsq, hhaMeioDir,
    hhaInfEsq, hhaInfMeio, hhaInfDir
  );

  THinoPreviewModo = (hpmEstrofe, hpmCoro, hpmCapa);

  TFormEditorHino = class(TForm)
    pnlTopBar: TWebPanel;
    lblTituloEditor: TWebLabel;
    lblSubEditor: TWebLabel;
    lblPreset: TWebLabel;
    cboPresets: TWebComboBox;
    btnCentralizarH: TWebButton;
    btnCentralizarV: TWebButton;
    chkGuiasSnap: TWebToggle;
    btnRestaurarPadrao: TWebButton;
    btnCancelar: TWebButton;
    btnSalvarAplicar: TWebButton;
    pnlMainArea: TWebPanel;
    pnlCanvasHost: TWebPanel;
    pbCanvas: TPaintBox;
    pnlCanvasFooter: TWebPanel;
    lblStatusCanvas: TWebLabel;
    lblModoPreview: TWebLabel;
    btnPrevEstrofe: TWebButton;
    btnPrevCoro: TWebButton;
    btnPrevCapa: TWebButton;
    pnlRightDock: TWebPanel;
    pnlLayersBox: TWebPanel;
    lblTituloLayers: TWebLabel;
    btnNovaCamada: TWebButton;
    btnExcluirCamada: TWebButton;
    btnSubirCamada: TWebButton;
    btnDescerCamada: TWebButton;
    lbCamadas: TWebListBox;
    pnlPropsBox: TWebPanel;
    tabBarInspector: TWebTabBar;
    pgcInspector: TPageControl;
    tabCamada: TTabSheet;
    lblPropNome: TWebLabel;
    edtPropTexto: TWebEdit;
    lblTagsHint: TWebLabel;
    lblPropFonte: TWebLabel;
    cboFonteNome: TWebComboBox;
    lblPropTam: TWebLabel;
    edtFonteTam: TWebEdit;
    btnTamMenos: TWebButton;
    btnTamMais: TWebButton;
    btnNegrito: TWebButton;
    btnItalico: TWebButton;
    btnSublinhado: TWebButton;
    btnAlinEsq: TWebButton;
    btnAlinCentro: TWebButton;
    btnAlinDir: TWebButton;
    chkAutoAjustar: TWebToggle;
    chkContorno: TWebToggle;
    chkCaixaAlta: TWebToggle;
    lblCorTexto: TWebLabel;
    pnlCorTextoPreview: TWebPanel;
    btnEscolherCorTexto: TWebButton;
    chkSombraTexto: TWebToggle;
    pnlCorSombraPreview: TWebPanel;
    btnEscolherCorSombra: TWebButton;
    lblCorCoro: TWebLabel;
    pnlCorCoroPreview: TWebPanel;
    btnEscolherCorCoro: TWebButton;
    lblEscopo: TWebLabel;
    cboEscopo: TWebComboBox;
    chkFundoCaixa: TWebToggle;
    pnlCorFundoCaixaPreview: TWebPanel;
    btnEscolherCorFundoCaixa: TWebButton;
    chkBordaCaixa: TWebToggle;
    pnlCorBordaCaixaPreview: TWebPanel;
    btnEscolherCorBordaCaixa: TWebButton;
    lblRaioBorda: TWebLabel;
    edtRaioCantos: TWebEdit;
    lblEspessuraBorda: TWebLabel;
    edtEspessuraBorda: TWebEdit;
    lblPosicaoBox: TWebLabel;
    edtPosX: TWebEdit;
    edtPosY: TWebEdit;
    edtPosW: TWebEdit;
    edtPosH: TWebEdit;
    tabFundoSlide: TTabSheet;
    lblTipoFundo: TWebLabel;
    cboTipoFundo: TWebComboBox;
    lblCorFundo1: TWebLabel;
    pnlCorFundo1Preview: TWebPanel;
    btnEscolherCorFundo1: TWebButton;
    lblCorFundo2: TWebLabel;
    pnlCorFundo2Preview: TWebPanel;
    btnEscolherCorFundo2: TWebButton;
    lblImgFundo: TWebLabel;
    edtImgFundo: TWebEdit;
    btnSelecionarImgFundo: TWebButton;
    btnLimparImgFundo: TWebButton;
    chkUsarFundoPPTX: TWebToggle;
    lblEscurecerImg: TWebLabel;
    lblEscurecerValor: TWebLabel;
    tbEscurecerImg: TWebTrackBar;
    dlgCor: TColorDialog;
    dlgAbrirImagem: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pbCanvasPaint(Sender: TObject);
    procedure pbCanvasMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure pbCanvasMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure lbCamadasDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbCamadasMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure lbCamadasClick(Sender: TObject);
    procedure btnNovaCamadaClick(Sender: TObject);
    procedure btnExcluirCamadaClick(Sender: TObject);
    procedure btnSubirCamadaClick(Sender: TObject);
    procedure btnDescerCamadaClick(Sender: TObject);
    procedure PropCamadaChange(Sender: TObject);
    procedure PropFundoChange(Sender: TObject);
    procedure btnTamMenosClick(Sender: TObject);
    procedure btnTamMaisClick(Sender: TObject);
    procedure btnEstiloFonteClick(Sender: TObject);
    procedure btnAlinhamentoClick(Sender: TObject);
    procedure btnEscolherCorTextoClick(Sender: TObject);
    procedure btnEscolherCorSombraClick(Sender: TObject);
    procedure btnEscolherCorCoroClick(Sender: TObject);
    procedure btnEscolherCorFundoCaixaClick(Sender: TObject);
    procedure btnEscolherCorBordaCaixaClick(Sender: TObject);
    procedure btnEscolherCorFundo1Click(Sender: TObject);
    procedure btnEscolherCorFundo2Click(Sender: TObject);
    procedure btnSelecionarImgFundoClick(Sender: TObject);
    procedure btnLimparImgFundoClick(Sender: TObject);
    procedure tbEscurecerImgChange(Sender: TObject);
    procedure edtCoordenadasExit(Sender: TObject);
    procedure cboPresetsChange(Sender: TObject);
    procedure btnCentralizarHClick(Sender: TObject);
    procedure btnCentralizarVClick(Sender: TObject);
    procedure chkGuiasSnapClick(Sender: TObject);
    procedure btnRestaurarPadraoClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnSalvarAplicarClick(Sender: TObject);
    procedure btnPreviewModoClick(Sender: TObject);
  private
    FEstilo: TEstiloSlideHino;
    FBmpSlideBuffer: TBitmap;
    FFallbackPres: THinoPresentation;
    FExternalPres: THinoPresentation;
    FExternalSlideAtual0: Integer;
    FPreviewModo: THinoPreviewModo;
    FCamadaSelecionadaIdx: Integer;
    FpopulandoProps: Boolean;
    FSlideRectNoCanvas: TRect;

    { Estado do Mouse Drag & Resize no Canvas }
    FArrastando: Boolean;
    FHandleAtivo: THinoHandleArrasto;
    FMouseDownPt: TPoint;
    FOrigX, FOrigY, FOrigW, FOrigH: Double;
    FSnapGuiaVerticalAtiva: Boolean;
    FSnapGuiaHorizontalAtiva: Boolean;

    function CamadaSelecionada: TCamadaHino;
    function CamadaVisivelNoModo(ACamada: TCamadaHino; AModo: THinoPreviewModo): Boolean;
    procedure SincronizarPreviewParaCamadaSelecionada;
    procedure SelecionarCamadaCompativelParaModo(AModo: THinoPreviewModo);
    procedure ObterSlidePreview(out APres: THinoPresentation; out ASlideIdx0: Integer);
    function CalcularSlideRectNoCanvas: TRect;
    procedure ObterHandlesCamada(const ARectCamada: TRect; out AHandles: array of TRect);
    function TestarHandleMouse(X, Y: Integer; const ARectCamada: TRect): THinoHandleArrasto;
    function EncontrarCamadaEmPonto(X, Y: Integer): Integer;
    procedure AtualizarListaCamadas;
    procedure CarregarPropriedadesCamadaNaUI;
    procedure CarregarPropriedadesFundoNaUI;
    procedure AtualizarBotoesFormatacaoUI;
    procedure AtualizarBotoesPreviewModoUI;
    procedure AtualizarStatusCoordenadas;
    procedure AjustarLayoutResponsivoEditor;
    procedure EditorMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
  public
    procedure DefinirHinoExemplo(const APres: THinoPresentation; ASlideIdx0: Integer = -1);
    procedure DefinirModoPreview(AModo: THinoPreviewModo);
    property Estilo: TEstiloSlideHino read FEstilo;
    property PreviewModo: THinoPreviewModo read FPreviewModo;
  end;

var
  FormEditorHino: TFormEditorHino;

implementation

{$R *.dfm}

{ TFormEditorHino }

procedure TFormEditorHino.FormCreate(Sender: TObject);
var
  I: Integer;
  TextoExemplo: string;
begin
  FEstilo := TEstiloSlideHino.Create;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);

  FBmpSlideBuffer := TBitmap.Create;
  FBmpSlideBuffer.PixelFormat := pf24bit;

  FFallbackPres := THinoPresentation.Create;
  TextoExemplo :=
    'PALAVRAS VERDADEIRAS' + #13#10 +
    'QUE JO'#195'O TESTIFICOU,' + #13#10#13#10 +
    '*A SANTA CIDADE,*' + #13#10 +
    '*NOVA JERUSAL'#201'M,*';
  FFallbackPres.Carregar(0, '', '001', '01 - A CIDADE SANTA',
    'Benedito Miranda Dias', 'HINOS', TextoExemplo);

  FExternalPres := nil;
  FExternalSlideAtual0 := -1;
  FPreviewModo := hpmEstrofe;

  FCamadaSelecionadaIdx := -1;
  FpopulandoProps := False;
  FArrastando := False;
  FHandleAtivo := hhaNenhum;

  pnlCanvasHost.DoubleBuffered := True;
  pnlRightDock.DoubleBuffered := True;
  lbCamadas.DoubleBuffered := True;

  { Popula lista de fontes com VAGRundschriftD no topo + fontes instaladas }
  cboFonteNome.Items.Clear;
  cboFonteNome.Items.Add('VAGRundschriftD');
  cboFonteNome.Items.Add('Rounded Mplus 1c ExtraBold');
  cboFonteNome.Items.Add('Rounded Mplus 1c Bold');
  cboFonteNome.Items.Add('Arial Rounded MT Bold');
  cboFonteNome.Items.Add('Inter');
  cboFonteNome.Items.Add('Segoe UI');
  cboFonteNome.Items.Add('Arial');
  cboFonteNome.Items.Add('Georgia');
  cboFonteNome.Items.Add('Trebuchet MS');
  cboFonteNome.Items.Add('Verdana');
  cboFonteNome.Items.Add('Impact');
  for I := 0 to Screen.Fonts.Count - 1 do
    if cboFonteNome.Items.IndexOf(Screen.Fonts[I]) < 0 then
      cboFonteNome.Items.Add(Screen.Fonts[I]);

  Self.OnMouseWheel := EditorMouseWheel;
  AjustarLayoutResponsivoEditor;
end;

procedure TFormEditorHino.FormDestroy(Sender: TObject);
begin
  FBmpSlideBuffer.Free;
  FFallbackPres.Free;
  FEstilo.Free;
end;

procedure TFormEditorHino.DefinirHinoExemplo(const APres: THinoPresentation;
  ASlideIdx0: Integer = -1);
var
  Sl: THinoDeckSlide;
begin
  FExternalPres := APres;
  FExternalSlideAtual0 := ASlideIdx0;
  if (APres <> nil) and (ASlideIdx0 >= 0) and (ASlideIdx0 < APres.SlideCount) then
  begin
    Sl := APres.ObterSlide(ASlideIdx0);
    if Sl <> nil then
    begin
      case Sl.Kind of
        hskCapa: FPreviewModo := hpmCapa;
        hskCoro: FPreviewModo := hpmCoro;
      else
        FPreviewModo := hpmEstrofe;
      end;
    end;
  end;
  AtualizarBotoesPreviewModoUI;
end;

procedure TFormEditorHino.DefinirModoPreview(AModo: THinoPreviewModo);
begin
  FPreviewModo := AModo;
  SelecionarCamadaCompativelParaModo(AModo);
  AtualizarBotoesPreviewModoUI;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.AjustarLayoutResponsivoEditor;
var
  RightX, FooterW, BtnX: Integer;
begin
  if (pnlTopBar = nil) or (btnSalvarAplicar = nil) then Exit;

  RightX := pnlTopBar.ClientWidth - 12;

  btnSalvarAplicar.Width := 126;
  btnSalvarAplicar.Left := RightX - btnSalvarAplicar.Width;
  RightX := btnSalvarAplicar.Left - 6;

  btnCancelar.Width := 78;
  btnCancelar.Left := RightX - btnCancelar.Width;
  RightX := btnCancelar.Left - 6;

  btnRestaurarPadrao.Width := 80;
  btnRestaurarPadrao.Left := RightX - btnRestaurarPadrao.Width;
  RightX := btnRestaurarPadrao.Left - 8;

  chkGuiasSnap.Width := 142;
  chkGuiasSnap.Left := RightX - chkGuiasSnap.Width;
  RightX := chkGuiasSnap.Left - 6;

  btnCentralizarV.Width := 82;
  btnCentralizarV.Left := RightX - btnCentralizarV.Width;
  RightX := btnCentralizarV.Left - 6;

  btnCentralizarH.Width := 82;
  btnCentralizarH.Left := RightX - btnCentralizarH.Width;
  RightX := btnCentralizarH.Left - 10;

  if RightX > 420 then
  begin
    lblPreset.Visible := True;
    cboPresets.Visible := True;
    lblPreset.Left := 270;
    cboPresets.Left := 318;
    cboPresets.Width := Min(240, Max(120, RightX - 318));
  end
  else
  begin
    lblPreset.Visible := False;
    cboPresets.Visible := False;
  end;

  if (pnlCanvasFooter <> nil) and (lblStatusCanvas <> nil) and (btnPrevCapa <> nil) then
  begin
    FooterW := pnlCanvasFooter.ClientWidth;
    BtnX := FooterW - 10;

    btnPrevCapa.Width := 62;
    btnPrevCapa.Left := BtnX - btnPrevCapa.Width;
    BtnX := btnPrevCapa.Left - 4;

    btnPrevCoro.Width := 58;
    btnPrevCoro.Left := BtnX - btnPrevCoro.Width;
    BtnX := btnPrevCoro.Left - 4;

    btnPrevEstrofe.Width := 68;
    btnPrevEstrofe.Left := BtnX - btnPrevEstrofe.Width;
    BtnX := btnPrevEstrofe.Left - 8;

    if BtnX > 320 then
    begin
      lblModoPreview.Visible := True;
      lblModoPreview.Left := BtnX - 36;
      BtnX := lblModoPreview.Left - 10;
    end
    else
      lblModoPreview.Visible := False;

    lblStatusCanvas.Left := 12;
    lblStatusCanvas.Width := Max(140, BtnX - 12);
  end;
end;

procedure TFormEditorHino.FormShow(Sender: TObject);
var
  I: Integer;
begin
  AjustarLayoutResponsivoEditor;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);

  FpopulandoProps := True;
  try
    if (FEstilo.IdPreset >= 0) and (FEstilo.IdPreset < cboPresets.Items.Count) then
      cboPresets.ItemIndex := FEstilo.IdPreset
    else
      cboPresets.ItemIndex := 0;
  finally
    FpopulandoProps := False;
  end;

  FCamadaSelecionadaIdx := -1;
  if FPreviewModo = hpmCapa then
  begin
    for I := 0 to FEstilo.Camadas.Count - 1 do
      if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CAPA_TITULO') then
      begin
        FCamadaSelecionadaIdx := I;
        Break;
      end;
  end
  else
  begin
    for I := 0 to FEstilo.Camadas.Count - 1 do
      if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CORPO_LETRA') then
      begin
        FCamadaSelecionadaIdx := I;
        Break;
      end;
  end;

  if (FCamadaSelecionadaIdx < 0) and (FEstilo.Camadas.Count > 0) then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;

  AtualizarBotoesPreviewModoUI;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  CarregarPropriedadesFundoNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.FormResize(Sender: TObject);
begin
  AjustarLayoutResponsivoEditor;
  pbCanvas.Invalidate;
end;

function TFormEditorHino.CamadaSelecionada: TCamadaHino;
begin
  if (FCamadaSelecionadaIdx >= 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count) then
    Result := TCamadaHino(FEstilo.Camadas[FCamadaSelecionadaIdx])
  else
    Result := nil;
end;

function TFormEditorHino.CamadaVisivelNoModo(ACamada: TCamadaHino;
  AModo: THinoPreviewModo): Boolean;
begin
  Result := False;
  if ACamada = nil then Exit;
  case ACamada.Escopo of
    eshTodos: Result := True;
    eshCapa: Result := (AModo = hpmCapa);
    eshLetras: Result := (AModo in [hpmEstrofe, hpmCoro]);
  end;
end;

procedure TFormEditorHino.SincronizarPreviewParaCamadaSelecionada;
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  if (L.Escopo = eshCapa) and (FPreviewModo <> hpmCapa) then
  begin
    FPreviewModo := hpmCapa;
    AtualizarBotoesPreviewModoUI;
  end
  else if (L.Escopo = eshLetras) and (FPreviewModo = hpmCapa) then
  begin
    FPreviewModo := hpmEstrofe;
    AtualizarBotoesPreviewModoUI;
  end;
end;

procedure TFormEditorHino.SelecionarCamadaCompativelParaModo(AModo: THinoPreviewModo);
var
  L: TCamadaHino;
  I: Integer;
begin
  L := CamadaSelecionada;
  if (L <> nil) and CamadaVisivelNoModo(L, AModo) then Exit;

  if AModo = hpmCapa then
  begin
    for I := FEstilo.Camadas.Count - 1 downto 0 do
      if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CAPA_TITULO') then
      begin
        FCamadaSelecionadaIdx := I;
        Exit;
      end;
  end
  else
  begin
    for I := FEstilo.Camadas.Count - 1 downto 0 do
      if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CORPO_LETRA') then
      begin
        FCamadaSelecionadaIdx := I;
        Exit;
      end;
  end;

  for I := FEstilo.Camadas.Count - 1 downto 0 do
  begin
    L := TCamadaHino(FEstilo.Camadas[I]);
    if CamadaVisivelNoModo(L, AModo) and L.Visivel then
    begin
      FCamadaSelecionadaIdx := I;
      Exit;
    end;
  end;
end;

procedure TFormEditorHino.ObterSlidePreview(out APres: THinoPresentation;
  out ASlideIdx0: Integer);
var
  I: Integer;
  AlvoKind: THinoSlideKind;
  Sl: THinoDeckSlide;
begin
  APres := FFallbackPres;
  ASlideIdx0 := 1;

  case FPreviewModo of
    hpmCapa: AlvoKind := hskCapa;
    hpmCoro: AlvoKind := hskCoro;
  else
    AlvoKind := hskEstrofe;
  end;

  if (FExternalPres <> nil) and (FExternalPres.SlideCount > 0) then
  begin
    if (FExternalSlideAtual0 >= 0) and (FExternalSlideAtual0 < FExternalPres.SlideCount) then
    begin
      Sl := FExternalPres.ObterSlide(FExternalSlideAtual0);
      if (Sl <> nil) and (Sl.Kind = AlvoKind) then
      begin
        APres := FExternalPres;
        ASlideIdx0 := FExternalSlideAtual0;
        Exit;
      end;
    end;

    for I := 0 to FExternalPres.SlideCount - 1 do
    begin
      Sl := FExternalPres.ObterSlide(I);
      if (Sl <> nil) and (Sl.Kind = AlvoKind) then
      begin
        APres := FExternalPres;
        ASlideIdx0 := I;
        Exit;
      end;
    end;
  end;

  case AlvoKind of
    hskCapa: ASlideIdx0 := 0;
    hskCoro: ASlideIdx0 := 2;
  else
    ASlideIdx0 := 1;
  end;
end;

function TFormEditorHino.CalcularSlideRectNoCanvas: TRect;
var
  AvailW, AvailH, SlideW, SlideH, LeftX, TopY: Integer;
begin
  AvailW := pbCanvas.Width - 40;
  AvailH := pbCanvas.Height - 40;
  if AvailW < 160 then AvailW := 160;
  if AvailH < 90 then AvailH := 90;

  SlideW := AvailW;
  SlideH := (SlideW * 9) div 16;
  if SlideH > AvailH then
  begin
    SlideH := AvailH;
    SlideW := (SlideH * 16) div 9;
  end;

  LeftX := (pbCanvas.Width - SlideW) div 2;
  TopY := (pbCanvas.Height - SlideH) div 2;
  Result := Rect(LeftX, TopY, LeftX + SlideW, TopY + SlideH);
end;

procedure TFormEditorHino.ObterHandlesCamada(const ARectCamada: TRect;
  out AHandles: array of TRect);
const
  R = 5;
var
  MidX, MidY: Integer;
begin
  MidX := (ARectCamada.Left + ARectCamada.Right) div 2;
  MidY := (ARectCamada.Top + ARectCamada.Bottom) div 2;

  AHandles[0] := Rect(ARectCamada.Left - R, ARectCamada.Top - R, ARectCamada.Left + R, ARectCamada.Top + R);
  AHandles[1] := Rect(MidX - R, ARectCamada.Top - R, MidX + R, ARectCamada.Top + R);
  AHandles[2] := Rect(ARectCamada.Right - R, ARectCamada.Top - R, ARectCamada.Right + R, ARectCamada.Top + R);
  AHandles[3] := Rect(ARectCamada.Left - R, MidY - R, ARectCamada.Left + R, MidY + R);
  AHandles[4] := Rect(ARectCamada.Right - R, MidY - R, ARectCamada.Right + R, MidY + R);
  AHandles[5] := Rect(ARectCamada.Left - R, ARectCamada.Bottom - R, ARectCamada.Left + R, ARectCamada.Bottom + R);
  AHandles[6] := Rect(MidX - R, ARectCamada.Bottom - R, MidX + R, ARectCamada.Bottom + R);
  AHandles[7] := Rect(ARectCamada.Right - R, ARectCamada.Bottom - R, ARectCamada.Right + R, ARectCamada.Bottom + R);
end;

function TFormEditorHino.TestarHandleMouse(X, Y: Integer;
  const ARectCamada: TRect): THinoHandleArrasto;
var
  H: array[0..7] of TRect;
  HitR: TRect;
begin
  ObterHandlesCamada(ARectCamada, H);
  if PtInRect(H[0], Point(X, Y)) then begin Result := hhaSupEsq; Exit; end;
  if PtInRect(H[1], Point(X, Y)) then begin Result := hhaSupMeio; Exit; end;
  if PtInRect(H[2], Point(X, Y)) then begin Result := hhaSupDir; Exit; end;
  if PtInRect(H[3], Point(X, Y)) then begin Result := hhaMeioEsq; Exit; end;
  if PtInRect(H[4], Point(X, Y)) then begin Result := hhaMeioDir; Exit; end;
  if PtInRect(H[5], Point(X, Y)) then begin Result := hhaInfEsq; Exit; end;
  if PtInRect(H[6], Point(X, Y)) then begin Result := hhaInfMeio; Exit; end;
  if PtInRect(H[7], Point(X, Y)) then begin Result := hhaInfDir; Exit; end;

  HitR := ARectCamada;
  InflateRect(HitR, 3, 3);
  if PtInRect(HitR, Point(X, Y)) then
    Result := hhaMover
  else
    Result := hhaNenhum;
end;

function TFormEditorHino.EncontrarCamadaEmPonto(X, Y: Integer): Integer;
var
  I, SlideW, SlideH: Integer;
  L: TCamadaHino;
  RCanvas: TRect;
begin
  Result := -1;
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  for I := FEstilo.Camadas.Count - 1 downto 0 do
  begin
    L := TCamadaHino(FEstilo.Camadas[I]);
    if (not L.Visivel) or (not CamadaVisivelNoModo(L, FPreviewModo)) then Continue;
    RCanvas := L.ObterRectPixels(SlideW, SlideH);
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    InflateRect(RCanvas, 4, 6);
    if PtInRect(RCanvas, Point(X, Y)) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure TFormEditorHino.pbCanvasPaint(Sender: TObject);
var
  C: TCanvas;
  SlideW, SlideH, I, MidX, MidY: Integer;
  PresPrev: THinoPresentation;
  IdxPrev: Integer;
  L: TCamadaHino;
  RLocal, RCanvas, TagR: TRect;
  Handles: array[0..7] of TRect;
  TagTxt: string;
begin
  C := pbCanvas.Canvas;

  { Workspace cinza-chumbo escuro }
  C.Brush.Color := RGB(30, 34, 42);
  C.Brush.Style := bsSolid;
  C.FillRect(pbCanvas.ClientRect);

  FSlideRectNoCanvas := CalcularSlideRectNoCanvas;
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;

  { Sombra projetada do palco 16:9 }
  C.Brush.Color := RGB(15, 18, 24);
  C.FillRect(Rect(FSlideRectNoCanvas.Left + 6, FSlideRectNoCanvas.Top + 6,
                  FSlideRectNoCanvas.Right + 6, FSlideRectNoCanvas.Bottom + 6));

  ObterSlidePreview(PresPrev, IdxPrev);
  THinoSlideRenderer.RenderizarSlide(PresPrev, IdxPrev, FEstilo,
    FBmpSlideBuffer, SlideW, SlideH, False, False);
  C.Draw(FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top, FBmpSlideBuffer);

  { Borda externa do palco }
  C.Brush.Style := bsClear;
  C.Pen.Color := RGB(71, 85, 105);
  C.Pen.Style := psSolid;
  C.Pen.Width := 1;
  C.Rectangle(FSlideRectNoCanvas.Left - 1, FSlideRectNoCanvas.Top - 1,
              FSlideRectNoCanvas.Right + 1, FSlideRectNoCanvas.Bottom + 1);

  { Guias de Alinhamento central }
  if chkGuiasSnap.Checked then
  begin
    MidX := (FSlideRectNoCanvas.Left + FSlideRectNoCanvas.Right) div 2;
    MidY := (FSlideRectNoCanvas.Top + FSlideRectNoCanvas.Bottom) div 2;

    C.Pen.Style := psDot;
    C.Pen.Width := 1;
    if FSnapGuiaVerticalAtiva then
      C.Pen.Color := RGB(244, 63, 94)
    else
      C.Pen.Color := RGB(56, 189, 248);
    C.MoveTo(MidX, FSlideRectNoCanvas.Top);
    C.LineTo(MidX, FSlideRectNoCanvas.Bottom);

    if FSnapGuiaHorizontalAtiva then
      C.Pen.Color := RGB(244, 63, 94)
    else
      C.Pen.Color := RGB(56, 189, 248);
    C.MoveTo(FSlideRectNoCanvas.Left, MidY);
    C.LineTo(FSlideRectNoCanvas.Right, MidY);
    C.Pen.Style := psSolid;
  end;

  { Bounding Box + 8 Handles da Camada Selecionada }
  L := CamadaSelecionada;
  if (L <> nil) and L.Visivel and CamadaVisivelNoModo(L, FPreviewModo) then
  begin
    RLocal := L.ObterRectPixels(SlideW, SlideH);
    RCanvas := RLocal;
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);

    C.Brush.Style := bsClear;
    if L.Bloqueada then
      C.Pen.Color := RGB(245, 158, 11)
    else
      C.Pen.Color := RGB(0, 229, 255);
    C.Pen.Width := 2;
    C.Rectangle(RCanvas);
    C.Pen.Width := 1;

    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    TagTxt := L.Nome;
    if L.Bloqueada then TagTxt := TagTxt + ' [BLOQUEADA]';
    TagR := Rect(RCanvas.Left, RCanvas.Top - 19,
                 RCanvas.Left + C.TextWidth(TagTxt) + 12, RCanvas.Top - 1);
    if TagR.Top < 2 then
      OffsetRect(TagR, 0, 20);
    C.Brush.Color := RGB(14, 116, 144);
    C.Brush.Style := bsSolid;
    C.FillRect(TagR);
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(TagTxt), Length(TagTxt), TagR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    if not L.Bloqueada then
    begin
      ObterHandlesCamada(RCanvas, Handles);
      for I := 0 to 7 do
      begin
        C.Brush.Color := clWhite;
        C.Brush.Style := bsSolid;
        C.Pen.Color := RGB(14, 116, 144);
        C.Pen.Width := 1;
        C.Rectangle(Handles[I]);
      end;
    end;
  end;
end;

procedure TFormEditorHino.pbCanvasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  L: TCamadaHino;
  SlideW, SlideH, NovoIdx: Integer;
  RCanvas: TRect;
  H: THinoHandleArrasto;
begin
  if Button <> mbLeft then Exit;

  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  L := CamadaSelecionada;
  if (L <> nil) and L.Visivel and (not L.Bloqueada) and CamadaVisivelNoModo(L, FPreviewModo) then
  begin
    RCanvas := L.ObterRectPixels(SlideW, SlideH);
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    H := TestarHandleMouse(X, Y, RCanvas);
    if H <> hhaNenhum then
    begin
      if H = hhaMover then
      begin
        NovoIdx := EncontrarCamadaEmPonto(X, Y);
        if (NovoIdx >= 0) and (NovoIdx <> FCamadaSelecionadaIdx) then
        begin
          FCamadaSelecionadaIdx := NovoIdx;
          L := CamadaSelecionada;
          AtualizarListaCamadas;
          CarregarPropriedadesCamadaNaUI;
        end;
      end;

      if (L <> nil) and (not L.Bloqueada) then
      begin
        FArrastando := True;
        FHandleAtivo := H;
        FMouseDownPt := Point(X, Y);
        FOrigX := L.X;
        FOrigY := L.Y;
        FOrigW := L.W;
        FOrigH := L.H;
        pbCanvas.Invalidate;
        Exit;
      end;
    end;
  end;

  NovoIdx := EncontrarCamadaEmPonto(X, Y);
  if NovoIdx >= 0 then
  begin
    FCamadaSelecionadaIdx := NovoIdx;
    L := CamadaSelecionada;
    AtualizarListaCamadas;
    CarregarPropriedadesCamadaNaUI;
    AtualizarStatusCoordenadas;
    if (L <> nil) and (not L.Bloqueada) then
    begin
      FArrastando := True;
      FHandleAtivo := hhaMover;
      FMouseDownPt := Point(X, Y);
      FOrigX := L.X;
      FOrigY := L.Y;
      FOrigW := L.W;
      FOrigH := L.H;
    end;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.pbCanvasMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  L: TCamadaHino;
  SlideW, SlideH: Integer;
  DX, DY, CentroX, CentroY: Double;
  RCanvas: TRect;
  H: THinoHandleArrasto;
begin
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  L := CamadaSelecionada;

  if FArrastando and (L <> nil) and (not L.Bloqueada) then
  begin
    DX := (X - FMouseDownPt.X) / SlideW;
    DY := (Y - FMouseDownPt.Y) / SlideH;
    FSnapGuiaVerticalAtiva := False;
    FSnapGuiaHorizontalAtiva := False;

    case FHandleAtivo of
      hhaMover:
      begin
        L.X := FOrigX + DX;
        L.Y := FOrigY + DY;

        if chkGuiasSnap.Checked then
        begin
          CentroX := L.X + (L.W * 0.5);
          if Abs(CentroX - 0.50) < 0.012 then
          begin
            L.X := 0.50 - (L.W * 0.5);
            FSnapGuiaVerticalAtiva := True;
          end;
          CentroY := L.Y + (L.H * 0.5);
          if Abs(CentroY - 0.50) < 0.012 then
          begin
            L.Y := 0.50 - (L.H * 0.5);
            FSnapGuiaHorizontalAtiva := True;
          end;
        end;
      end;
      hhaSupEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;
      hhaSupMeio:
      begin
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;
      hhaSupDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;
      hhaMeioEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
      end;
      hhaMeioDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
      end;
      hhaInfEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
        L.H := Max(0.02, FOrigH + DY);
      end;
      hhaInfMeio:
      begin
        L.H := Max(0.02, FOrigH + DY);
      end;
      hhaInfDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
        L.H := Max(0.02, FOrigH + DY);
      end;
    end;

    AtualizarStatusCoordenadas;
    FpopulandoProps := True;
    try
      edtPosX.Text := IntToStr(Round(L.X * 100));
      edtPosY.Text := IntToStr(Round(L.Y * 100));
      edtPosW.Text := IntToStr(Round(L.W * 100));
      edtPosH.Text := IntToStr(Round(L.H * 100));
    finally
      FpopulandoProps := False;
    end;
    pbCanvas.Invalidate;
    Exit;
  end;

  if (L <> nil) and L.Visivel and (not L.Bloqueada) and CamadaVisivelNoModo(L, FPreviewModo) then
  begin
    RCanvas := L.ObterRectPixels(SlideW, SlideH);
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    H := TestarHandleMouse(X, Y, RCanvas);
    case H of
      hhaSupEsq, hhaInfDir: pbCanvas.Cursor := crSizeNWSE;
      hhaSupDir, hhaInfEsq: pbCanvas.Cursor := crSizeNESW;
      hhaSupMeio, hhaInfMeio: pbCanvas.Cursor := crSizeNS;
      hhaMeioEsq, hhaMeioDir: pbCanvas.Cursor := crSizeWE;
      hhaMover: pbCanvas.Cursor := crSizeAll;
    else
      if EncontrarCamadaEmPonto(X, Y) >= 0 then
        pbCanvas.Cursor := crHandPoint
      else
        pbCanvas.Cursor := crDefault;
    end;
  end
  else if EncontrarCamadaEmPonto(X, Y) >= 0 then
    pbCanvas.Cursor := crHandPoint
  else
    pbCanvas.Cursor := crDefault;
end;

procedure TFormEditorHino.pbCanvasMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FArrastando then
  begin
    FArrastando := False;
    FHandleAtivo := hhaNenhum;
    FSnapGuiaVerticalAtiva := False;
    FSnapGuiaHorizontalAtiva := False;
    FEstilo.SincronizarCamposLegado;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.EditorMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  PtCanvas: TPoint;
  L: TCamadaHino;
begin
  PtCanvas := pbCanvas.ScreenToClient(MousePos);
  if PtInRect(pbCanvas.ClientRect, PtCanvas) then
  begin
    L := CamadaSelecionada;
    if (L <> nil) and (L.Tipo = tchTexto) and (not L.Bloqueada) then
    begin
      if WheelDelta > 0 then
        L.FonteTamanho := Min(120, L.FonteTamanho + 2)
      else
        L.FonteTamanho := Max(8, L.FonteTamanho - 2);
      CarregarPropriedadesCamadaNaUI;
      AtualizarStatusCoordenadas;
      pbCanvas.Invalidate;
      Handled := True;
    end;
  end;
end;

procedure TFormEditorHino.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  L: TCamadaHino;
  Passo: Double;
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
    Exit;
  end;
  if (ssCtrl in Shift) and (Key = Ord('S')) then
  begin
    Key := 0;
    btnSalvarAplicarClick(nil);
    Exit;
  end;

  if (ActiveControl is TCustomEdit) or (ActiveControl is TCustomComboBox) or
     (ActiveControl is TCustomListBox) then
    Exit;

  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;

  if ssShift in Shift then
    Passo := 0.010
  else
    Passo := 0.002;

  case Key of
    VK_LEFT:
      begin
        L.X := L.X - Passo;
        Key := 0;
      end;
    VK_RIGHT:
      begin
        L.X := L.X + Passo;
        Key := 0;
      end;
    VK_UP:
      begin
        L.Y := L.Y - Passo;
        Key := 0;
      end;
    VK_DOWN:
      begin
        L.Y := L.Y + Passo;
        Key := 0;
      end;
  else
    Exit;
  end;

  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.AtualizarStatusCoordenadas;
var
  L: TCamadaHino;
  ModoTxt: string;
begin
  case FPreviewModo of
    hpmCapa: ModoTxt := 'Capa';
    hpmCoro: ModoTxt := 'Coro';
  else
    ModoTxt := 'Estrofe';
  end;

  L := CamadaSelecionada;
  if L = nil then
    lblStatusCanvas.Caption := Format('[%s] Nenhuma camada selecionada', [ModoTxt])
  else
    lblStatusCanvas.Caption := Format(
      '[%s] %s  |  X:%.1f%% Y:%.1f%% L:%.1f%% A:%.1f%%  |  %s (%dpt)',
      [ModoTxt, L.Nome, L.X * 100, L.Y * 100, L.W * 100, L.H * 100,
       L.FonteNome, L.FonteTamanho]);
end;

procedure TFormEditorHino.AtualizarBotoesPreviewModoUI;
begin
  if FPreviewModo = hpmEstrofe then
    btnPrevEstrofe.ButtonStyle := wbsPrimary
  else
    btnPrevEstrofe.ButtonStyle := wbsSecondary;

  if FPreviewModo = hpmCoro then
    btnPrevCoro.ButtonStyle := wbsPrimary
  else
    btnPrevCoro.ButtonStyle := wbsSecondary;

  if FPreviewModo = hpmCapa then
    btnPrevCapa.ButtonStyle := wbsPrimary
  else
    btnPrevCapa.ButtonStyle := wbsSecondary;
end;

procedure TFormEditorHino.btnPreviewModoClick(Sender: TObject);
begin
  if Sender = btnPrevCapa then
    DefinirModoPreview(hpmCapa)
  else if Sender = btnPrevCoro then
    DefinirModoPreview(hpmCoro)
  else
    DefinirModoPreview(hpmEstrofe);
end;

procedure TFormEditorHino.AtualizarListaCamadas;
var
  I, ListIdx: Integer;
  L: TCamadaHino;
begin
  lbCamadas.Items.BeginUpdate;
  try
    lbCamadas.Items.Clear;
    for I := FEstilo.Camadas.Count - 1 downto 0 do
    begin
      L := TCamadaHino(FEstilo.Camadas[I]);
      lbCamadas.Items.AddObject(L.Nome, TObject(I));
    end;

    for ListIdx := 0 to lbCamadas.Items.Count - 1 do
    begin
      if Integer(lbCamadas.Items.Objects[ListIdx]) = FCamadaSelecionadaIdx then
      begin
        lbCamadas.ItemIndex := ListIdx;
        Break;
      end;
    end;
  finally
    lbCamadas.Items.EndUpdate;
  end;
end;

procedure TFormEditorHino.lbCamadasDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CamadaIdx, MidY: Integer;
  L: TCamadaHino;
  EyeR, LockR, TxtR, PillR, IconR: TRect;
  Selecionado, IsHot: Boolean;
  TipoBadge: string;
  PillBg, PillFg, EyeCol: TColor;
begin
  C := lbCamadas.Canvas;
  if (Index < 0) or (Index >= lbCamadas.Items.Count) then Exit;

  CamadaIdx := Integer(lbCamadas.Items.Objects[Index]);
  if (CamadaIdx < 0) or (CamadaIdx >= FEstilo.Camadas.Count) then Exit;
  L := TCamadaHino(FEstilo.Camadas[CamadaIdx]);

  Selecionado := (CamadaIdx = FCamadaSelecionadaIdx);
  IsHot := (not Selecionado) and (lbCamadas.HotIndex = Index);
  MidY := (Rect.Top + Rect.Bottom) div 2;

  if Selecionado then
    C.Brush.Color := RGB(219, 234, 254)
  else if IsHot then
    C.Brush.Color := RGB(239, 246, 255)
  else if Odd(Index) then
    C.Brush.Color := RGB(248, 250, 252)
  else
    C.Brush.Color := clWhite;

  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  if Selecionado then
  begin
    C.Brush.Color := RGB(37, 99, 235);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top, Rect.Left + 3, Rect.Bottom - 1));
  end
  else if IsHot then
  begin
    C.Brush.Color := RGB(147, 197, 253);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top + 3, Rect.Left + 2, Rect.Bottom - 4));
  end;

  C.Pen.Color := RGB(226, 232, 240);
  C.MoveTo(Rect.Left, Rect.Bottom - 1);
  C.LineTo(Rect.Right, Rect.Bottom - 1);

  { Botao Olho }
  EyeR := Classes.Rect(Rect.Left + 4, MidY - 10, Rect.Left + 26, MidY + 10);
  if L.Visivel then
  begin
    DrawSmoothRoundRect(C, EyeR, 5, RGB(37, 99, 235), RGB(29, 78, 216), 1);
    EyeCol := clWhite;
    IconR := Classes.Rect((EyeR.Left + EyeR.Right) div 2 - 6, MidY - 6,
      (EyeR.Left + EyeR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikEye, EyeCol, False, wisDuotone);
  end
  else
  begin
    DrawSmoothRoundRect(C, EyeR, 5, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    EyeCol := RGB(148, 163, 184);
    IconR := Classes.Rect((EyeR.Left + EyeR.Right) div 2 - 6, MidY - 6,
      (EyeR.Left + EyeR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikEyeOff, EyeCol, False, wisDuotone);
  end;

  { Botao Cadeado }
  LockR := Classes.Rect(Rect.Left + 30, MidY - 10, Rect.Left + 52, MidY + 10);
  if L.Bloqueada then
  begin
    DrawSmoothRoundRect(C, LockR, 5, RGB(254, 243, 199), RGB(245, 158, 11), 1);
    IconR := Classes.Rect((LockR.Left + LockR.Right) div 2 - 6, MidY - 6,
      (LockR.Left + LockR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikLock, RGB(180, 83, 9), False, wisDuotone);
  end
  else
  begin
    DrawSmoothRoundRect(C, LockR, 5, RGB(248, 250, 252), RGB(226, 232, 240), 1);
    DrawCircleGdip(C, (LockR.Left + LockR.Right) / 2, MidY, 3.0,
      clNone, RGB(148, 163, 184), 1.3, 255);
  end;

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  if Selecionado then
  begin
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(30, 58, 138);
  end
  else if not L.Visivel then
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(148, 163, 184);
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(30, 41, 59);
  end;

  TxtR := Classes.Rect(Rect.Left + 58, Rect.Top, Rect.Right - 50, Rect.Bottom);
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(L.Nome), Length(L.Nome), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  case L.Tipo of
    tchCaixaMoldura:
      begin
        TipoBadge := 'BOX';
        PillBg := RGB(238, 242, 255);
        PillFg := RGB(79, 70, 229);
      end;
    tchLinhaHorizontal:
      begin
        TipoBadge := 'LIN';
        PillBg := RGB(241, 245, 249);
        PillFg := RGB(71, 85, 105);
      end;
  else
    case L.Escopo of
      eshCapa:
        begin
          TipoBadge := 'CAPA';
          PillBg := RGB(254, 243, 199);
          PillFg := RGB(180, 83, 9);
        end;
      eshLetras:
        begin
          TipoBadge := 'LETRA';
          PillBg := RGB(239, 246, 255);
          PillFg := RGB(37, 99, 235);
        end;
    else
      begin
        TipoBadge := 'ALL';
        PillBg := RGB(236, 253, 245);
        PillFg := RGB(5, 150, 105);
      end;
    end;
  end;

  PillR := Classes.Rect(Rect.Right - 46, MidY - 9, Rect.Right - 6, MidY + 9);
  DrawSmoothRoundRect(C, PillR, 5, PillBg, clNone, 0);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := PillFg;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(TipoBadge), Length(TipoBadge), PillR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormEditorHino.lbCamadasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ItemIdx, CamadaIdx: Integer;
  L: TCamadaHino;
begin
  ItemIdx := lbCamadas.ItemAtPos(Point(X, Y), True);
  if (ItemIdx < 0) or (ItemIdx >= lbCamadas.Items.Count) then Exit;

  CamadaIdx := Integer(lbCamadas.Items.Objects[ItemIdx]);
  if (CamadaIdx < 0) or (CamadaIdx >= FEstilo.Camadas.Count) then Exit;
  L := TCamadaHino(FEstilo.Camadas[CamadaIdx]);

  if (X >= 4) and (X <= 26) then
  begin
    L.Visivel := not L.Visivel;
    lbCamadas.Invalidate;
    pbCanvas.Invalidate;
    Exit;
  end;

  if (X >= 30) and (X <= 52) then
  begin
    L.Bloqueada := not L.Bloqueada;
    lbCamadas.Invalidate;
    pbCanvas.Invalidate;
    Exit;
  end;

  FCamadaSelecionadaIdx := CamadaIdx;
  lbCamadas.ItemIndex := ItemIdx;
  SincronizarPreviewParaCamadaSelecionada;
  lbCamadas.Invalidate;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.lbCamadasClick(Sender: TObject);
begin
  if (lbCamadas.ItemIndex >= 0) and (lbCamadas.ItemIndex < lbCamadas.Items.Count) then
  begin
    FCamadaSelecionadaIdx := Integer(lbCamadas.Items.Objects[lbCamadas.ItemIndex]);
    SincronizarPreviewParaCamadaSelecionada;
    lbCamadas.Invalidate;
    CarregarPropriedadesCamadaNaUI;
    AtualizarStatusCoordenadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.CarregarPropriedadesCamadaNaUI;
var
  L: TCamadaHino;
  IdxF: Integer;
  IsTxt: Boolean;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;

  FpopulandoProps := True;
  try
    IsTxt := (L.Tipo = tchTexto);

    lblPropNome.Caption := 'CAMADA: ' + UpperCase(L.Nome);
    edtPropTexto.Text := L.TextoTemplate;
    edtPropTexto.Enabled := IsTxt;

    IdxF := cboFonteNome.Items.IndexOf(L.FonteNome);
    if IdxF < 0 then
    begin
      cboFonteNome.Items.Insert(0, L.FonteNome);
      IdxF := 0;
    end;
    cboFonteNome.ItemIndex := IdxF;
    cboFonteNome.Enabled := IsTxt;

    edtFonteTam.Text := IntToStr(L.FonteTamanho);
    edtFonteTam.Enabled := IsTxt;
    btnTamMenos.Enabled := IsTxt;
    btnTamMais.Enabled := IsTxt;

    chkAutoAjustar.Checked := L.AutoAjustarFonte;
    chkAutoAjustar.Enabled := IsTxt;
    chkContorno.Checked := L.ContornoAtivo;
    chkContorno.Enabled := IsTxt;
    chkCaixaAlta.Checked := L.CaixaAlta;
    chkCaixaAlta.Enabled := IsTxt;
    chkSombraTexto.Checked := L.SombraAtiva;
    chkSombraTexto.Enabled := IsTxt;

    pnlCorTextoPreview.Color := L.CorTexto;
    pnlCorSombraPreview.Color := L.CorSombra;
    pnlCorCoroPreview.Color := L.CorCoro;
    cboEscopo.ItemIndex := Ord(L.Escopo);

    chkFundoCaixa.Checked := L.FundoAtivo;
    pnlCorFundoCaixaPreview.Color := L.CorFundo;
    chkBordaCaixa.Checked := L.BordaAtiva;
    pnlCorBordaCaixaPreview.Color := L.CorBorda;
    edtRaioCantos.Text := IntToStr(L.RaioCantos);
    edtEspessuraBorda.Text := IntToStr(L.EspessuraBorda);

    edtPosX.Text := IntToStr(Round(L.X * 100));
    edtPosY.Text := IntToStr(Round(L.Y * 100));
    edtPosW.Text := IntToStr(Round(L.W * 100));
    edtPosH.Text := IntToStr(Round(L.H * 100));

    AtualizarBotoesFormatacaoUI;
  finally
    FpopulandoProps := False;
  end;
end;

procedure TFormEditorHino.AtualizarBotoesFormatacaoUI;
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;

  if L.Negrito then btnNegrito.ButtonStyle := wbsPrimary else btnNegrito.ButtonStyle := wbsSecondary;
  if L.Italico then btnItalico.ButtonStyle := wbsPrimary else btnItalico.ButtonStyle := wbsSecondary;
  if L.Sublinhado then btnSublinhado.ButtonStyle := wbsPrimary else btnSublinhado.ButtonStyle := wbsSecondary;

  if L.AlinhamentoH = 0 then btnAlinEsq.ButtonStyle := wbsPrimary else btnAlinEsq.ButtonStyle := wbsSecondary;
  if L.AlinhamentoH = 1 then btnAlinCentro.ButtonStyle := wbsPrimary else btnAlinCentro.ButtonStyle := wbsSecondary;
  if L.AlinhamentoH = 2 then btnAlinDir.ButtonStyle := wbsPrimary else btnAlinDir.ButtonStyle := wbsSecondary;
end;

procedure TFormEditorHino.CarregarPropriedadesFundoNaUI;
begin
  FpopulandoProps := True;
  try
    cboTipoFundo.ItemIndex := EnsureRange(FEstilo.TipoFundo, 0, 2);
    pnlCorFundo1Preview.Color := FEstilo.CorFundoTop;
    pnlCorFundo2Preview.Color := FEstilo.CorFundoBottom;
    edtImgFundo.Text := FEstilo.CaminhoImagemFundo;
    chkUsarFundoPPTX.Checked := FEstilo.UsarFundoEmbutidoPPTX;
    tbEscurecerImg.Position := EnsureRange(FEstilo.EscurecerFundoPct, 0, 90);
    lblEscurecerValor.Caption := IntToStr(tbEscurecerImg.Position) + '%';
  finally
    FpopulandoProps := False;
  end;
end;

procedure TFormEditorHino.PropCamadaChange(Sender: TObject);
var
  L: TCamadaHino;
  EscChanged: Boolean;
begin
  if FpopulandoProps then Exit;
  L := CamadaSelecionada;
  if L = nil then Exit;

  L.TextoTemplate := edtPropTexto.Text;
  if cboFonteNome.ItemIndex >= 0 then
    L.FonteNome := cboFonteNome.Items[cboFonteNome.ItemIndex];
  L.FonteTamanho := Max(8, Min(120, StrToIntDef(edtFonteTam.Text, L.FonteTamanho)));
  L.AutoAjustarFonte := chkAutoAjustar.Checked;
  L.ContornoAtivo := chkContorno.Checked;
  L.CaixaAlta := chkCaixaAlta.Checked;
  L.SombraAtiva := chkSombraTexto.Checked;

  EscChanged := (cboEscopo.ItemIndex >= 0) and (Ord(L.Escopo) <> cboEscopo.ItemIndex);
  if cboEscopo.ItemIndex >= 0 then
    L.Escopo := TEscopoSlideHino(EnsureRange(cboEscopo.ItemIndex, 0, 2));

  L.FundoAtivo := chkFundoCaixa.Checked;
  L.BordaAtiva := chkBordaCaixa.Checked;
  L.RaioCantos := Max(0, Min(60, StrToIntDef(edtRaioCantos.Text, L.RaioCantos)));
  L.EspessuraBorda := Max(1, Min(12, StrToIntDef(edtEspessuraBorda.Text, L.EspessuraBorda)));

  if EscChanged then
  begin
    SincronizarPreviewParaCamadaSelecionada;
    lbCamadas.Invalidate;
  end;

  FEstilo.SincronizarCamposLegado;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnTamMenosClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  L.FonteTamanho := Max(8, L.FonteTamanho - 2);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnTamMaisClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  L.FonteTamanho := Min(120, L.FonteTamanho + 2);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnEstiloFonteClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  if Sender = btnNegrito then L.Negrito := not L.Negrito
  else if Sender = btnItalico then L.Italico := not L.Italico
  else if Sender = btnSublinhado then L.Sublinhado := not L.Sublinhado;
  AtualizarBotoesFormatacaoUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnAlinhamentoClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  if Sender = btnAlinEsq then L.AlinhamentoH := 0
  else if Sender = btnAlinCentro then L.AlinhamentoH := 1
  else if Sender = btnAlinDir then L.AlinhamentoH := 2;
  AtualizarBotoesFormatacaoUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnEscolherCorTextoClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorTexto;
  if dlgCor.Execute then
  begin
    L.CorTexto := dlgCor.Color;
    if L.Tipo = tchLinhaHorizontal then
      L.CorFundo := L.CorTexto;
    pnlCorTextoPreview.Color := L.CorTexto;
    FEstilo.SincronizarCamposLegado;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnEscolherCorSombraClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorSombra;
  if dlgCor.Execute then
  begin
    L.CorSombra := dlgCor.Color;
    L.SombraAtiva := True;
    chkSombraTexto.Checked := True;
    pnlCorSombraPreview.Color := L.CorSombra;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnEscolherCorCoroClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorCoro;
  if dlgCor.Execute then
  begin
    L.CorCoro := dlgCor.Color;
    pnlCorCoroPreview.Color := L.CorCoro;
    FEstilo.SincronizarCamposLegado;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnEscolherCorFundoCaixaClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorFundo;
  if dlgCor.Execute then
  begin
    L.CorFundo := dlgCor.Color;
    L.FundoAtivo := True;
    chkFundoCaixa.Checked := True;
    pnlCorFundoCaixaPreview.Color := L.CorFundo;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnEscolherCorBordaCaixaClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorBorda;
  if dlgCor.Execute then
  begin
    L.CorBorda := dlgCor.Color;
    L.BordaAtiva := True;
    chkBordaCaixa.Checked := True;
    pnlCorBordaCaixaPreview.Color := L.CorBorda;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.edtCoordenadasExit(Sender: TObject);
var
  L: TCamadaHino;
begin
  if FpopulandoProps then Exit;
  L := CamadaSelecionada;
  if L = nil then Exit;

  L.X := StrToIntDef(edtPosX.Text, Round(L.X * 100)) / 100.0;
  L.Y := StrToIntDef(edtPosY.Text, Round(L.Y * 100)) / 100.0;
  L.W := Max(3, StrToIntDef(edtPosW.Text, Round(L.W * 100))) / 100.0;
  L.H := Max(2, StrToIntDef(edtPosH.Text, Round(L.H * 100))) / 100.0;
  FEstilo.SincronizarCamposLegado;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.PropFundoChange(Sender: TObject);
begin
  if FpopulandoProps then Exit;
  if cboTipoFundo.ItemIndex >= 0 then
    FEstilo.TipoFundo := cboTipoFundo.ItemIndex;
  FEstilo.UsarImagemFundo := (FEstilo.TipoFundo = 2);
  FEstilo.UsarFundoEmbutidoPPTX := chkUsarFundoPPTX.Checked;
  FEstilo.CaminhoImagemFundo := Trim(edtImgFundo.Text);
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnEscolherCorFundo1Click(Sender: TObject);
begin
  dlgCor.Color := FEstilo.CorFundoTop;
  if dlgCor.Execute then
  begin
    FEstilo.CorFundoTop := dlgCor.Color;
    pnlCorFundo1Preview.Color := FEstilo.CorFundoTop;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnEscolherCorFundo2Click(Sender: TObject);
begin
  dlgCor.Color := FEstilo.CorFundoBottom;
  if dlgCor.Execute then
  begin
    FEstilo.CorFundoBottom := dlgCor.Color;
    pnlCorFundo2Preview.Color := FEstilo.CorFundoBottom;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnSelecionarImgFundoClick(Sender: TObject);
begin
  if dlgAbrirImagem.Execute then
  begin
    FEstilo.CaminhoImagemFundo := dlgAbrirImagem.FileName;
    FEstilo.TipoFundo := 2;
    FEstilo.UsarImagemFundo := True;
    CarregarPropriedadesFundoNaUI;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnLimparImgFundoClick(Sender: TObject);
var
  PadraoPng: string;
begin
  PadraoPng := ExtractFilePath(ParamStr(0)) + 'background_hino.png';
  if FileExists(PadraoPng) then
  begin
    FEstilo.CaminhoImagemFundo := PadraoPng;
    FEstilo.TipoFundo := 2;
    FEstilo.UsarImagemFundo := True;
  end
  else
  begin
    FEstilo.CaminhoImagemFundo := '';
    if FEstilo.TipoFundo = 2 then
      FEstilo.TipoFundo := 0;
    FEstilo.UsarImagemFundo := (FEstilo.TipoFundo = 2);
  end;
  CarregarPropriedadesFundoNaUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.tbEscurecerImgChange(Sender: TObject);
begin
  if FpopulandoProps then Exit;
  FEstilo.EscurecerFundoPct := tbEscurecerImg.Position;
  lblEscurecerValor.Caption := IntToStr(FEstilo.EscurecerFundoPct) + '%';
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.cboPresetsChange(Sender: TObject);
var
  I: Integer;
begin
  if FpopulandoProps then Exit;
  if cboPresets.ItemIndex < 0 then Exit;

  FEstilo.CarregarPreset(cboPresets.ItemIndex, ExtractFilePath(ParamStr(0)));
  FCamadaSelecionadaIdx := -1;
  for I := 0 to FEstilo.Camadas.Count - 1 do
    if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CORPO_LETRA') then
    begin
      FCamadaSelecionadaIdx := I;
      Break;
    end;
  if (FCamadaSelecionadaIdx < 0) and (FEstilo.Camadas.Count > 0) then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;

  SincronizarPreviewParaCamadaSelecionada;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  CarregarPropriedadesFundoNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnCentralizarHClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;
  L.X := 0.50 - (L.W * 0.5);
  FEstilo.SincronizarCamposLegado;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnCentralizarVClick(Sender: TObject);
var
  L: TCamadaHino;
begin
  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;
  L.Y := 0.50 - (L.H * 0.5);
  FEstilo.SincronizarCamposLegado;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.chkGuiasSnapClick(Sender: TObject);
begin
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnNovaCamadaClick(Sender: TObject);
var
  Nova: TCamadaHino;
  Num: Integer;
  Esc: TEscopoSlideHino;
begin
  Num := FEstilo.Camadas.Count + 1;
  if FPreviewModo = hpmCapa then
    Esc := eshCapa
  else
    Esc := eshLetras;

  Nova := FEstilo.AdicionarCamada('CUSTOM_' + IntToStr(Num),
    Format('%d. R'#243'tulo Personalizado', [Num]), tchTexto, Esc, 0.15, 0.08, 0.70, 0.07);
  Nova.TextoTemplate := '{NUMERO} - {TITULO}';
  Nova.FonteNome := 'VAGRundschriftD';
  Nova.FonteTamanho := 18;
  Nova.CorTexto := RGB(251, 191, 36);
  Nova.CorCoro := RGB(251, 191, 36);

  FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnExcluirCamadaClick(Sender: TObject);
begin
  if (FCamadaSelecionadaIdx < 0) or (FCamadaSelecionadaIdx >= FEstilo.Camadas.Count) then Exit;
  if FEstilo.Camadas.Count <= 1 then
  begin
    WebAlerta('O slide precisa manter pelo menos uma camada ativa.', 'Aten'#231#227'o', wdkInfo);
    Exit;
  end;

  TCamadaHino(FEstilo.Camadas[FCamadaSelecionadaIdx]).Free;
  FEstilo.Camadas.Delete(FCamadaSelecionadaIdx);
  if FCamadaSelecionadaIdx >= FEstilo.Camadas.Count then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;

  FEstilo.SincronizarCamposLegado;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorHino.btnSubirCamadaClick(Sender: TObject);
begin
  if (FCamadaSelecionadaIdx >= 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count - 1) then
  begin
    FEstilo.Camadas.Exchange(FCamadaSelecionadaIdx, FCamadaSelecionadaIdx + 1);
    Inc(FCamadaSelecionadaIdx);
    AtualizarListaCamadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnDescerCamadaClick(Sender: TObject);
begin
  if (FCamadaSelecionadaIdx > 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count) then
  begin
    FEstilo.Camadas.Exchange(FCamadaSelecionadaIdx, FCamadaSelecionadaIdx - 1);
    Dec(FCamadaSelecionadaIdx);
    AtualizarListaCamadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnRestaurarPadraoClick(Sender: TObject);
var
  I: Integer;
begin
  if WebConfirmar('Restaurar Layout Padr'#227'o?',
       'Deseja restaurar todas as camadas e posi'#231#245'es para o modelo Cl'#225'ssico PowerPoint Padr'#227'o?',
       'Sim, Restaurar', 'Cancelar') then
  begin
    FpopulandoProps := True;
    try
      cboPresets.ItemIndex := 0;
    finally
      FpopulandoProps := False;
    end;
    FEstilo.CarregarPreset(0, ExtractFilePath(ParamStr(0)));
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;
    for I := 0 to FEstilo.Camadas.Count - 1 do
      if SameText(TCamadaHino(FEstilo.Camadas[I]).ID, 'CORPO_LETRA') then
      begin
        FCamadaSelecionadaIdx := I;
        Break;
      end;
    SincronizarPreviewParaCamadaSelecionada;
    AtualizarListaCamadas;
    CarregarPropriedadesCamadaNaUI;
    CarregarPropriedadesFundoNaUI;
    AtualizarStatusCoordenadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorHino.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFormEditorHino.btnSalvarAplicarClick(Sender: TObject);
var
  Cfg: THinoConfigGeral;
begin
  FEstilo.SincronizarCamposLegado;
  EstiloSlideHinoGlobal.AssignFrom(FEstilo);
  EstiloSlideHinoGlobal.SalvarEmArquivo(CaminhoArquivoEstiloHino);
  Cfg := LerConfigApresentacaoHinos;
  Cfg.EstiloAtivo := FEstilo.IdPreset;
  SalvarConfigApresentacaoHinos(Cfg);
  THinoSlideRenderer.LimparCacheFundo;
  ModalResult := mrOk;
end;

end.
