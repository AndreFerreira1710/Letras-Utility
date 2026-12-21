unit uFormApresentadorHino;

{==============================================================================
  Letras Utility - Apresentador Nativo de Hinos em Aba (Opcao A: PowerPoint Presenter)
  Abre em multiplas abas simultaneas (GerenciadorAbas.AbrirAbaMultipla),
  exibindo grade visual 16:9 de slides + Telao Ao Vivo + Proximo Slide.
  Estilo Telao 1 (Classico PPT Fiel) com Transicao Padrao Zoom 300ms.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Menus, Math,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput,
  uVMixContracts, uHinoSlideEngine, uProjectionManager;

type
  TFormApresentadorHino = class(TForm)
    pnlHeader: TWebPanel;
    pbHeaderBadge: TPaintBox;
    lblTituloHino: TWebLabel;
    lblSubHino: TWebLabel;
    lblMonitor: TWebLabel;
    cboMonitores: TWebComboBox;
    lblTransicao: TWebLabel;
    cboTransicao: TWebComboBox;
    btnProjetar: TWebButton;
    btnBlackout: TWebButton;
    btnSoFundo: TWebButton;
    btnPararTelao: TWebButton;
    btnAbrirPPTExt: TWebButton;
    pnlCorpo: TWebPanel;
    pnlSlidesPane: TWebPanel;
    pnlSlidesTop: TWebPanel;
    lblSlidesInfo: TWebLabel;
    btnEditarLayout: TWebButton;
    btnModoMiniatura: TWebButton;
    btnSaltoCapa: TWebButton;
    btnSaltoCoro: TWebButton;
    btnSaltoFinal: TWebButton;
    sbxThumbs: TScrollBox;
    pnlThumbsHost: TWebPanel;
    pbThumbs: TPaintBox;
    splPrincipal: TSplitter;
    pnlPalcoRight: TWebPanel;
    pnlLiveCard: TWebPanel;
    pbLiveHeader: TPaintBox;
    pbLiveMonitor: TPaintBox;
    pnlNextCard: TWebPanel;
    pbNextHeader: TPaintBox;
    pbNextMonitor: TPaintBox;
    pnlControlesPalco: TWebPanel;
    btnSlideAnt: TWebButton;
    btnSlideProx: TWebButton;
    btnPularCoro: TWebButton;
    pbAtalhos: TPaintBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure cboMonitoresChange(Sender: TObject);
    procedure cboTransicaoChange(Sender: TObject);
    procedure btnProjetarClick(Sender: TObject);
    procedure btnBlackoutClick(Sender: TObject);
    procedure btnSoFundoClick(Sender: TObject);
    procedure btnPararTelaoClick(Sender: TObject);
    procedure btnAbrirPPTExtClick(Sender: TObject);
    procedure btnEditarLayoutClick(Sender: TObject);
    procedure btnModoMiniaturaClick(Sender: TObject);
    procedure btnSaltoCapaClick(Sender: TObject);
    procedure btnSaltoCoroClick(Sender: TObject);
    procedure btnSaltoFinalClick(Sender: TObject);
    procedure btnSlideAntClick(Sender: TObject);
    procedure btnSlideProxClick(Sender: TObject);
    procedure pbHeaderBadgePaint(Sender: TObject);
    procedure pbThumbsPaint(Sender: TObject);
    procedure pbThumbsMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbThumbsMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ResetHoverMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbThumbsDblClick(Sender: TObject);
    procedure pbLiveHeaderPaint(Sender: TObject);
    procedure pbLiveMonitorPaint(Sender: TObject);
    procedure pbLiveMonitorDblClick(Sender: TObject);
    procedure pbNextHeaderPaint(Sender: TObject);
    procedure pbNextMonitorPaint(Sender: TObject);
    procedure pbNextMonitorDblClick(Sender: TObject);
    procedure pbAtalhosPaint(Sender: TObject);
  private
    FPres: THinoPresentation;
    FEstilo: TEstiloSlideHino;
    FCfgGeral: THinoConfigGeral;
    FThumbBmps: TList;
    FBmpGridCache: TBitmap;
    FGridCacheValido: Boolean;
    FCacheSelIdx: Integer;
    FCacheLiveIdx: Integer;
    FCacheNoAr: Boolean;
    FGridCols: Integer;
    FGridCellW: Integer;
    FGridCellH: Integer;
    FGridMargin: Integer;
    FGridGap: Integer;
    FHotSlideIdx: Integer;
    FZoomLetra: Boolean;
    FSelSlideIdx: Integer;
    FLiveSlideIdx: Integer;
    FEstaNoAr: Boolean;
    FBlackout: Boolean;
    FFundoLimpo: Boolean;
    FTransicaoAtiva: TVMixTransitionStyle;
    FDuracaoTransMs: Integer;
    FLetraFallbackSalva: string;
    FBtnEditarSlide: TWebButton;
    FBtnRecarregar: TWebButton;
    FBtnMiniplayer: TWebButton;
    FOverlayGcAtivo: Boolean;
    FBtnOverlayGc: TWebButton;
    FBtnAtemDsk: TWebButton;
    FBtnAtemDskOnAir: TWebButton;
    FPmnAtemDsk: TPopupMenu;
    FItensMedley: THinoItensMedley;
    FCardRects: array of TRect;
    FBandasR: array of TRect;
    FBandasTxt: array of string;
    FGridAlturaConteudo: Integer;

    function TemFocoTeclado: Boolean;
    function TratarTeclaApresentador(var KeyCode: Word; Shift: TShiftState): Boolean;
    procedure CMChildKey(var Msg: TMessage); message CM_CHILDKEY;
    procedure CMDialogKey(var Msg: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure ComboCloseUpFocar(Sender: TObject);
    procedure btnEditarSlideClick(Sender: TObject);
    procedure btnRecarregarClick(Sender: TObject);
    procedure btnMiniplayerClick(Sender: TObject);
    procedure ConfigIconesBotoes;
    procedure CarregarMonitores;
    procedure LimparThumbnails;
    procedure GerarThumbnails;
    procedure RecalcularLayoutGrade;
    procedure DesenharCardSlideGrid(ACanvas: TCanvas; AIdx, AImgW, AImgH: Integer);
    procedure RedesenharCardsSelecaoGrid(AOldSel, AOldLive: Integer; AOldNoAr: Boolean);
    procedure RenderizarGridCache;
    procedure AjustarLayoutResponsivo;
    procedure AtualizarTextosResponsivosHeader;
    procedure AtualizarCabecalhoEControles;
    procedure SincronizarComOutrosPresenters;
    procedure OnProjectionEncerrada(Sender: TObject; ANovoDono: TProgramOwner);
    function ObterMonitorAlvo: Integer;
    function SlideIndexPorPonto(X, Y: Integer): Integer;
    function RetanguloCardPorIndice(AIdx: Integer): TRect;
    procedure DesenharBitmapComCantos(ACanvas: TCanvas; const ARect: TRect;
      ABmp: TBitmap; ACropLowerBand: Boolean; ARadius: Integer;
      ABorderCol: TColor; ABgCol: TColor = clWhite);
    procedure ScrollParaSlide(AIdx: Integer);
    procedure ThumbsMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ProjetarSlideNoTelao(ASlideIdx: Integer; AComTransicao: Boolean);
    procedure IrParaSlidePorModo(ASlideIdx: Integer; AComTransicao: Boolean = True);
    procedure EncerrarProjecaoTelao;
    procedure FocarParaAtalhos;
    procedure btnOverlayGcClick(Sender: TObject);
    function MontarPayloadGcSlide(ASlideIdx: Integer): TGtTitlePayload;
    procedure PublicarOverlayGcSeAtivo;
    procedure btnAtemDskClick(Sender: TObject);
    procedure btnAtemDskOnAirClick(Sender: TObject);
    procedure OnAtemEstadoAlterado(Sender: TObject);
    procedure AtualizarBotoesAtemDsk;
    procedure ConcluirCarga;
    procedure MontarLayoutCards;
    function RotuloHinoDoSlide(AIdx: Integer): string;
    procedure PularHinoMedley(ADelta: Integer);
  public
    procedure CarregarHino(AIdHino: Integer; const ACaminhoPPTX,
      ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string);
    procedure CarregarMedley(const AItens: THinoItensMedley);
    procedure RecarregarEstiloGlobal;
    procedure NotificarPerdaTelao;
    procedure EditarTextoSlideAtual;
    procedure RecarregarApresentacaoPPTX;

    function SlideAtivoIndex: Integer;
    function ObterThumbnailSlide(AIdx: Integer): TBitmap;
    function OverlayGcAtivo: Boolean;
    procedure MiniplayerIrParaSlide(AIdx: Integer; AForcarProjetarNoAr: Boolean);
    procedure MiniplayerAvancarSlide;
    procedure MiniplayerVoltarSlide;
    procedure MiniplayerPularCoro;
    procedure MiniplayerAlternarBlackout;
    procedure MiniplayerAlternarSoFundo;
    procedure MiniplayerAlternarFtb;
    procedure MiniplayerPararTelao;
    procedure ProximoSlideRemoto;
    procedure SlideAnteriorRemoto;
    procedure AlternarOverlayGcRemoto;

    property Pres: THinoPresentation read FPres;
    property Estilo: TEstiloSlideHino read FEstilo;
    property SelSlideIdx: Integer read FSelSlideIdx;
    property LiveSlideIdx: Integer read FLiveSlideIdx;
    property EstaNoAr: Boolean read FEstaNoAr;
    property BlackoutAtivo: Boolean read FBlackout;
    property FundoLimpoAtivo: Boolean read FFundoLimpo;
    property TransicaoAtiva: TVMixTransitionStyle read FTransicaoAtiva;
    property DuracaoTransMs: Integer read FDuracaoTransMs;
  end;

function AbrirApresentadorHinoEmAba(AIdHino: Integer; const ACaminhoPPTX,
  ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string;
  AReutilizarAba: Boolean = False): TFormApresentadorHino;
function AbrirMedleyHinosEmAba(const AItens: THinoItensMedley): TFormApresentadorHino;
function ObterApresentadorHinoAtivo: TFormApresentadorHino;

implementation

uses
  udmDados, uAbas, uFormExibicao, uWebDialog, uFormEditorHino, uFormMiniplayerHino,
  uHistoricoCultoService, uGtTitler, uAtemSwitcher;

{$R *.dfm}

var
  G_ActiveHinoPresenter: TFormApresentadorHino = nil;
  G_LastFocusedPresenter: TFormApresentadorHino = nil;
  G_PresentersAbertos: TList = nil;

function ObterApresentadorHinoAtivo: TFormApresentadorHino;
begin
  if (G_ActiveHinoPresenter <> nil) and (G_PresentersAbertos <> nil) and
     (G_PresentersAbertos.IndexOf(G_ActiveHinoPresenter) >= 0) then
  begin
    Result := G_ActiveHinoPresenter;
    Exit;
  end;
  if (G_LastFocusedPresenter <> nil) and (G_PresentersAbertos <> nil) and
     (G_PresentersAbertos.IndexOf(G_LastFocusedPresenter) >= 0) then
  begin
    Result := G_LastFocusedPresenter;
    Exit;
  end;
  if (G_PresentersAbertos <> nil) and (G_PresentersAbertos.Count > 0) then
    Result := TFormApresentadorHino(G_PresentersAbertos[G_PresentersAbertos.Count - 1])
  else
    Result := nil;
end;

function AbrirApresentadorHinoEmAba(AIdHino: Integer; const ACaminhoPPTX,
  ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string;
  AReutilizarAba: Boolean = False): TFormApresentadorHino;
var
  Frm: TForm;
  ChaveAba, TitAba, NumFmt, TitFmt: string;
  Reutilizar: Boolean;
  I: Integer;
  PresExist, PresAlvo: TFormApresentadorHino;
begin
  Result := nil;
  NumFmt := Trim(ANumero);
  TitFmt := Trim(ATitulo);
  if TitFmt = '' then
    TitFmt := ChangeFileExt(ExtractFileName(ACaminhoPPTX), '');

  if AIdHino > 0 then
    ChaveAba := 'HINO_PRES_' + IntToStr(AIdHino)
  else
    ChaveAba := 'HINO_PRES_ARQ_' + UpperCase(Trim(ACaminhoPPTX));

  if NumFmt <> '' then
    TitAba := 'Hino: ' + NumFmt + ' - ' + TitFmt
  else
    TitAba := 'Hino: ' + TitFmt;

  if Length(TitAba) > 34 then
    TitAba := Copy(TitAba, 1, 31) + '...';

  Reutilizar := AReutilizarAba or ((GetKeyState(VK_SHIFT) and $8000) <> 0);
  if Reutilizar and (GerenciadorAbas <> nil) and (G_PresentersAbertos <> nil) then
  begin
    PresAlvo := nil;
    for I := 0 to G_PresentersAbertos.Count - 1 do
    begin
      PresExist := TFormApresentadorHino(G_PresentersAbertos[I]);
      if (PresExist <> nil) and (PresExist <> G_ActiveHinoPresenter) and (not PresExist.FEstaNoAr) then
      begin
        PresAlvo := PresExist;
        Break;
      end;
    end;
    if PresAlvo <> nil then
      GerenciadorAbas.AtualizarAbaDoForm(PresAlvo, TitAba, ChaveAba);
  end;

  GerenciadorAbas.AbrirAbaMultipla(TFormApresentadorHino, TitAba, ChaveAba, Frm);
  if (Frm <> nil) and (Frm is TFormApresentadorHino) then
  begin
    Result := TFormApresentadorHino(Frm);
    Result.CarregarHino(AIdHino, ACaminhoPPTX, ANumero, ATitulo, AAutor, AHinario, ALetraFallback);
  end;
end;

function AbrirMedleyHinosEmAba(const AItens: THinoItensMedley): TFormApresentadorHino;
var
  Frm: TForm;
  ChaveAba, TitAba: string;
begin
  Result := nil;
  if Length(AItens) = 0 then Exit;
  ChaveAba := 'HINO_MEDLEY_' + FormatDateTime('yyyymmddhhnnsszzz', Now);
  TitAba := Format('Medley: %d hinos', [Length(AItens)]);
  GerenciadorAbas.AbrirAbaMultipla(TFormApresentadorHino, TitAba, ChaveAba, Frm);
  if (Frm <> nil) and (Frm is TFormApresentadorHino) then
  begin
    Result := TFormApresentadorHino(Frm);
    Result.CarregarMedley(AItens);
  end;
end;

{ TFormApresentadorHino }

procedure TFormApresentadorHino.ConfigIconesBotoes;
begin
  if btnProjetar <> nil then
  begin
    btnProjetar.IconKind := wikMonitorPlay;
    btnProjetar.IconStyle := wisDuotone;
  end;
  if btnBlackout <> nil then
  begin
    btnBlackout.IconKind := wikEyeOff;
    btnBlackout.IconStyle := wisDuotone;
  end;
  if btnSoFundo <> nil then
  begin
    btnSoFundo.IconKind := wikImage;
    btnSoFundo.IconStyle := wisDuotone;
  end;
  if btnPararTelao <> nil then
  begin
    btnPararTelao.IconKind := wikStopSquare;
    btnPararTelao.IconStyle := wisDuotone;
  end;
  if btnAbrirPPTExt <> nil then
  begin
    btnAbrirPPTExt.IconKind := wikSlides;
    btnAbrirPPTExt.IconStyle := wisDuotone;
  end;
  if btnEditarLayout <> nil then
  begin
    btnEditarLayout.IconKind := wikSliders;
    btnEditarLayout.IconStyle := wisDuotone;
  end;
  if btnModoMiniatura <> nil then
  begin
    btnModoMiniatura.IconKind := wikSearch;
    btnModoMiniatura.IconStyle := wisDuotone;
  end;
  if btnSaltoCapa <> nil then
  begin
    btnSaltoCapa.IconKind := wikHome;
    btnSaltoCapa.IconStyle := wisDuotone;
  end;
  if btnSaltoCoro <> nil then
  begin
    btnSaltoCoro.IconKind := wikMusic;
    btnSaltoCoro.IconStyle := wisDuotone;
  end;
  if btnSaltoFinal <> nil then
  begin
    btnSaltoFinal.IconKind := wikCheckCircle;
    btnSaltoFinal.IconStyle := wisDuotone;
  end;
  if btnSlideAnt <> nil then
  begin
    btnSlideAnt.IconKind := wikArrowLeft;
    btnSlideAnt.IconStyle := wisLinear;
  end;
  if btnSlideProx <> nil then
  begin
    btnSlideProx.IconKind := wikArrowRight;
    btnSlideProx.IconStyle := wisLinear;
  end;
  if btnPularCoro <> nil then
  begin
    btnPularCoro.IconKind := wikMusic;
    btnPularCoro.IconStyle := wisDuotone;
  end;
end;

procedure TFormApresentadorHino.FormCreate(Sender: TObject);
begin
  if G_PresentersAbertos = nil then
    G_PresentersAbertos := TList.Create;
  G_PresentersAbertos.Add(Self);

  KeyPreview := True;
  DoubleBuffered := True;

  FPres := THinoPresentation.Create;
  FEstilo := TEstiloSlideHino.Create;
  FCfgGeral := LerConfigApresentacaoHinos;
  FTransicaoAtiva := FCfgGeral.TransicaoPadrao;
  FDuracaoTransMs := FCfgGeral.TransicaoDuracaoMs;
  if (FTransicaoAtiva = vtsFade) and (FDuracaoTransMs <= 0) then
    FDuracaoTransMs := 500
  else if (FTransicaoAtiva <> vtsCut) and (FDuracaoTransMs <= 0) then
    FDuracaoTransMs := 350;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;

  FThumbBmps := TList.Create;
  FBmpGridCache := TBitmap.Create;
  FBmpGridCache.PixelFormat := pf24bit;
  FGridCacheValido := False;
  FCacheSelIdx := -1;
  FCacheLiveIdx := -1;
  FCacheNoAr := False;
  FGridCols := 3;
  FGridCellW := 240;
  FGridCellH := 164;
  FGridMargin := 14;
  FGridGap := 14;
  FHotSlideIdx := -1;
  FZoomLetra := False;

  FSelSlideIdx := 0;
  FLiveSlideIdx := 0;
  FEstaNoAr := False;
  FBlackout := False;
  FFundoLimpo := False;

  ConfigIconesBotoes;

  cboTransicao.Items.Clear;
  cboTransicao.Items.Add('Forma 300ms (PPT)');
  cboTransicao.Items.Add('Forma C'#237'rculo 300ms');
  cboTransicao.Items.Add('Forma Losango 300ms');
  cboTransicao.Items.Add('Forma Cruz 300ms');
  cboTransicao.Items.Add('Fade 500ms');
  cboTransicao.Items.Add('Fade 350ms');
  cboTransicao.Items.Add('Zoom 350ms');
  cboTransicao.Items.Add('Deslizar 350ms');
  cboTransicao.Items.Add('Corte Seco');
  case FTransicaoAtiva of
    vtsForma:
      begin
        cboTransicao.ItemIndex := 0;
        if FDuracaoTransMs <= 0 then FDuracaoTransMs := 300;
      end;
    vtsFormaCirculo:
      begin
        cboTransicao.ItemIndex := 1;
        if FDuracaoTransMs <= 0 then FDuracaoTransMs := 300;
      end;
    vtsFormaLosango:
      begin
        cboTransicao.ItemIndex := 2;
        if FDuracaoTransMs <= 0 then FDuracaoTransMs := 300;
      end;
    vtsFormaCruz:
      begin
        cboTransicao.ItemIndex := 3;
        if FDuracaoTransMs <= 0 then FDuracaoTransMs := 300;
      end;
    vtsCut:    cboTransicao.ItemIndex := 8;
    vtsSlideH: cboTransicao.ItemIndex := 7;
    vtsZoom:   cboTransicao.ItemIndex := 6;
  else
    if (FDuracaoTransMs > 0) and (FDuracaoTransMs <= 400) then
    begin
      cboTransicao.ItemIndex := 5;
      FDuracaoTransMs := 350;
    end
    else
    begin
      cboTransicao.ItemIndex := 4;
      FDuracaoTransMs := 500;
    end;
  end;

  CarregarMonitores;
  if cboMonitores <> nil then
    cboMonitores.OnCloseUp := ComboCloseUpFocar;
  if cboTransicao <> nil then
    cboTransicao.OnCloseUp := ComboCloseUpFocar;

  FBtnEditarSlide := TWebButton.Create(Self);
  if pnlSlidesTop <> nil then
    FBtnEditarSlide.Parent := pnlSlidesTop
  else if btnEditarLayout <> nil then
    FBtnEditarSlide.Parent := btnEditarLayout.Parent;
  FBtnEditarSlide.ButtonStyle := wbsSecondary;
  FBtnEditarSlide.Caption := 'Editar Slide [F2]';
  FBtnEditarSlide.Hint := 'Editar texto do slide atual em tempo real (Atalho: F2)';
  FBtnEditarSlide.ShowHint := True;
  FBtnEditarSlide.IconKind := wikEdit;
  FBtnEditarSlide.IconStyle := wisDuotone;
  FBtnEditarSlide.Cursor := crHandPoint;
  FBtnEditarSlide.TabStop := False;
  FBtnEditarSlide.OnClick := btnEditarSlideClick;
  if btnEditarLayout <> nil then
  begin
    FBtnEditarSlide.Top := btnEditarLayout.Top;
    FBtnEditarSlide.Height := btnEditarLayout.Height;
    FBtnEditarSlide.Font.Assign(btnEditarLayout.Font);
  end
  else
  begin
    FBtnEditarSlide.Top := 7;
    FBtnEditarSlide.Height := 30;
  end;

  FBtnRecarregar := TWebButton.Create(Self);
  if pnlSlidesTop <> nil then
    FBtnRecarregar.Parent := pnlSlidesTop
  else if btnEditarLayout <> nil then
    FBtnRecarregar.Parent := btnEditarLayout.Parent;
  FBtnRecarregar.ButtonStyle := wbsSecondary;
  FBtnRecarregar.Caption := 'Recarregar [Ctrl+R]';
  FBtnRecarregar.Hint := 'Recarregar slides do arquivo PPTX em disco (Atalho: Ctrl+R)';
  FBtnRecarregar.ShowHint := True;
  FBtnRecarregar.IconKind := wikRefresh;
  FBtnRecarregar.IconStyle := wisDuotone;
  FBtnRecarregar.Cursor := crHandPoint;
  FBtnRecarregar.TabStop := False;
  FBtnRecarregar.OnClick := btnRecarregarClick;
  if btnEditarLayout <> nil then
  begin
    FBtnRecarregar.Top := btnEditarLayout.Top;
    FBtnRecarregar.Height := btnEditarLayout.Height;
    FBtnRecarregar.Font.Assign(btnEditarLayout.Font);
  end
  else
  begin
    FBtnRecarregar.Top := 7;
    FBtnRecarregar.Height := 30;
  end;

  FBtnMiniplayer := TWebButton.Create(Self);
  if pnlSlidesTop <> nil then
    FBtnMiniplayer.Parent := pnlSlidesTop
  else if btnEditarLayout <> nil then
    FBtnMiniplayer.Parent := btnEditarLayout.Parent;
  FBtnMiniplayer.ButtonStyle := wbsPrimary;
  FBtnMiniplayer.Caption := 'Miniplayer [F9]';
  FBtnMiniplayer.Hint := 'Abrir Miniplayer Flutuante Estilo Spotify sempre no topo (Atalho: F9)';
  FBtnMiniplayer.ShowHint := True;
  FBtnMiniplayer.IconKind := wikMonitorPlay;
  FBtnMiniplayer.IconStyle := wisDuotone;
  FBtnMiniplayer.Cursor := crHandPoint;
  FBtnMiniplayer.TabStop := False;
  FBtnMiniplayer.OnClick := btnMiniplayerClick;
  if btnEditarLayout <> nil then
  begin
    FBtnMiniplayer.Top := btnEditarLayout.Top;
    FBtnMiniplayer.Height := btnEditarLayout.Height;
    FBtnMiniplayer.Font.Assign(btnEditarLayout.Font);
  end
  else
  begin
    FBtnMiniplayer.Top := 7;
    FBtnMiniplayer.Height := 30;
  end;

  if btnAbrirPPTExt <> nil then
    btnAbrirPPTExt.Visible := FCfgGeral.PermitirBotaoPPTExterno;

  FOverlayGcAtivo := False;
  FBtnOverlayGc := TWebButton.Create(Self);
  if pnlControlesPalco <> nil then
    FBtnOverlayGc.Parent := pnlControlesPalco
  else
    FBtnOverlayGc.Parent := Self;
  FBtnOverlayGc.ButtonStyle := wbsAmber;
  FBtnOverlayGc.Caption := 'GC Ovl 3 [G]';
  FBtnOverlayGc.Hint := 'Alternar Lower-Third (Overlay 3) com a letra do slide atual (Atalho: G)';
  FBtnOverlayGc.ShowHint := True;
  FBtnOverlayGc.Cursor := crHandPoint;
  FBtnOverlayGc.TabStop := False;
  FBtnOverlayGc.OnClick := btnOverlayGcClick;
  if btnPularCoro <> nil then
    FBtnOverlayGc.Font.Assign(btnPularCoro.Font);

  FPmnAtemDsk := CriarMenuPopupAtemDsk(Self, OnAtemEstadoAlterado);

  FBtnAtemDsk := TWebButton.Create(Self);
  if pnlControlesPalco <> nil then
    FBtnAtemDsk.Parent := pnlControlesPalco
  else
    FBtnAtemDsk.Parent := Self;
  FBtnAtemDsk.CornerRadius := 8;
  FBtnAtemDsk.IconKind := wikLayers;
  FBtnAtemDsk.IconStyle := wisDuotone;
  FBtnAtemDsk.ShowHint := True;
  FBtnAtemDsk.Cursor := crHandPoint;
  FBtnAtemDsk.TabStop := False;
  FBtnAtemDsk.PopupMenu := FPmnAtemDsk;
  FBtnAtemDsk.OnClick := btnAtemDskClick;
  if btnPularCoro <> nil then
    FBtnAtemDsk.Font.Assign(btnPularCoro.Font);

  FBtnAtemDskOnAir := TWebButton.Create(Self);
  if pnlControlesPalco <> nil then
    FBtnAtemDskOnAir.Parent := pnlControlesPalco
  else
    FBtnAtemDskOnAir.Parent := Self;
  FBtnAtemDskOnAir.CornerRadius := 8;
  FBtnAtemDskOnAir.ShowHint := True;
  FBtnAtemDskOnAir.Cursor := crHandPoint;
  FBtnAtemDskOnAir.TabStop := False;
  FBtnAtemDskOnAir.PopupMenu := FPmnAtemDsk;
  FBtnAtemDskOnAir.OnClick := btnAtemDskOnAirClick;
  if btnPularCoro <> nil then
    FBtnAtemDskOnAir.Font.Assign(btnPularCoro.Font);

  AtemSwitcher.AdicionarListener(OnAtemEstadoAlterado);
  AtemSwitcher.ConectarSeConfigurado;
  AtualizarBotoesAtemDsk;

  if pnlHeader <> nil then pnlHeader.DoubleBuffered := True;
  if pnlSlidesTop <> nil then pnlSlidesTop.DoubleBuffered := True;
  if pnlSlidesPane <> nil then pnlSlidesPane.DoubleBuffered := True;
  if pnlPalcoRight <> nil then pnlPalcoRight.DoubleBuffered := True;
  if pnlLiveCard <> nil then pnlLiveCard.DoubleBuffered := True;
  if pnlNextCard <> nil then pnlNextCard.DoubleBuffered := True;
  if pnlControlesPalco <> nil then pnlControlesPalco.DoubleBuffered := True;
  if sbxThumbs <> nil then
  begin
    sbxThumbs.DoubleBuffered := True;
    sbxThumbs.VertScrollBar.Tracking := True;
    sbxThumbs.VertScrollBar.Increment := 48;
  end;
  if pnlThumbsHost <> nil then pnlThumbsHost.DoubleBuffered := True;
  if pnlHeader <> nil then pnlHeader.OnMouseMove := ResetHoverMouseMove;
  if pnlSlidesTop <> nil then pnlSlidesTop.OnMouseMove := ResetHoverMouseMove;
  if pnlPalcoRight <> nil then pnlPalcoRight.OnMouseMove := ResetHoverMouseMove;
  Self.OnMouseWheel := ThumbsMouseWheel;
end;

procedure TFormApresentadorHino.FormDestroy(Sender: TObject);
begin
  if AtemSwitcherAtivo then
    AtemSwitcher.RemoverListener(OnAtemEstadoAlterado);
  if G_PresentersAbertos <> nil then
    G_PresentersAbertos.Remove(Self);

  if G_ActiveHinoPresenter = Self then
    G_ActiveHinoPresenter := nil;
  if G_LastFocusedPresenter = Self then
    G_LastFocusedPresenter := nil;
  if ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poHino, Self) then
    ProjectionManager.PararProgram(True);
  if (not Application.Terminated) and (not MiniplayerHinoBloqueado) then
    MiniplayerHinoSincronizar;

  LimparThumbnails;
  FreeAndNil(FThumbBmps);
  FreeAndNil(FBmpGridCache);
  FreeAndNil(FEstilo);
  FreeAndNil(FPres);
end;

procedure TFormApresentadorHino.FormShow(Sender: TObject);
begin
  G_LastFocusedPresenter := Self;
  AjustarLayoutResponsivo;
  RecalcularLayoutGrade;
  AtualizarCabecalhoEControles;
  MiniplayerHinoSincronizar;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.FormResize(Sender: TObject);
begin
  AjustarLayoutResponsivo;
  RecalcularLayoutGrade;
  if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
  if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
  if pbNextHeader <> nil then pbNextHeader.Invalidate;
  if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
  if pbAtalhos <> nil then pbAtalhos.Invalidate;
end;

procedure TFormApresentadorHino.FocarParaAtalhos;
begin
  if Visible and Enabled and CanFocus then
  try
    SetFocus;
  except
  end;
end;

procedure TFormApresentadorHino.CarregarMonitores;
var
  I, AlvoIni: Integer;
  Desc: string;
begin
  cboMonitores.Items.Clear;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[I].Primary then
      Desc := Format('Monitor %d (Principal %dx%d)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height])
    else
      Desc := Format('Monitor %d (Tel'#227'o %dx%d)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height]);
    cboMonitores.Items.Add(Desc);
  end;

  AlvoIni := FCfgGeral.MonitorHinos;
  if AlvoIni < 0 then
    AlvoIni := udmDados.G_MonitorPadrao;

  if (AlvoIni >= 0) and (AlvoIni < cboMonitores.Items.Count) then
    cboMonitores.ItemIndex := AlvoIni
  else if cboMonitores.Items.Count > 1 then
    cboMonitores.ItemIndex := 1
  else if cboMonitores.Items.Count > 0 then
    cboMonitores.ItemIndex := 0;
end;

function TFormApresentadorHino.ObterMonitorAlvo: Integer;
begin
  Result := cboMonitores.ItemIndex;
  if Result < 0 then
    Result := udmDados.G_MonitorPadrao;
  if (Result < 0) or (Result >= Screen.MonitorCount) then
    Result := 0;
end;

procedure TFormApresentadorHino.cboMonitoresChange(Sender: TObject);
begin
  if cboMonitores.ItemIndex >= 0 then
  begin
    FCfgGeral.MonitorHinos := cboMonitores.ItemIndex;
    ProjectionManager.DefinirMonitorProgram(cboMonitores.ItemIndex,
      FEstaNoAr and (G_ActiveHinoPresenter = Self));
    if FEstaNoAr and (G_ActiveHinoPresenter = Self) and (FormExibicao <> nil) then
      ProjetarSlideNoTelao(FLiveSlideIdx, False);
  end;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.cboTransicaoChange(Sender: TObject);
begin
  case cboTransicao.ItemIndex of
    0: begin FTransicaoAtiva := vtsForma;        FDuracaoTransMs := 300; end;
    1: begin FTransicaoAtiva := vtsFormaCirculo; FDuracaoTransMs := 300; end;
    2: begin FTransicaoAtiva := vtsFormaLosango; FDuracaoTransMs := 300; end;
    3: begin FTransicaoAtiva := vtsFormaCruz;    FDuracaoTransMs := 300; end;
    4: begin FTransicaoAtiva := vtsFade;         FDuracaoTransMs := 500; end;
    5: begin FTransicaoAtiva := vtsFade;         FDuracaoTransMs := 350; end;
    6: begin FTransicaoAtiva := vtsZoom;         FDuracaoTransMs := 350; end;
    7: begin FTransicaoAtiva := vtsSlideH;       FDuracaoTransMs := 350; end;
    8: begin FTransicaoAtiva := vtsCut;          FDuracaoTransMs := 0;   end;
  else
    begin FTransicaoAtiva := vtsForma; FDuracaoTransMs := 300; end;
  end;
  FCfgGeral.TransicaoPadrao := FTransicaoAtiva;
  FCfgGeral.TransicaoDuracaoMs := FDuracaoTransMs;
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;
  SalvarConfigApresentacaoHinos(FCfgGeral);
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.CarregarHino(AIdHino: Integer;
  const ACaminhoPPTX, ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string);
begin
  FLetraFallbackSalva := ALetraFallback;
  FCfgGeral := LerConfigApresentacaoHinos;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;

  FPres.Carregar(AIdHino, ACaminhoPPTX, ANumero, ATitulo, AAutor, AHinario, ALetraFallback);
  SetLength(FItensMedley, 0);
  ConcluirCarga;
end;

procedure TFormApresentadorHino.CarregarMedley(const AItens: THinoItensMedley);
begin
  FLetraFallbackSalva := '';
  FCfgGeral := LerConfigApresentacaoHinos;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;
  FItensMedley := Copy(AItens, 0, Length(AItens));
  FPres.CarregarMedley(FItensMedley);
  ConcluirCarga;
end;

procedure TFormApresentadorHino.ConcluirCarga;
begin
  if FCfgGeral.PularParaSegundoSlideAoAbrir and (FPres.SlideCount >= 2) then
    FSelSlideIdx := 1
  else
    FSelSlideIdx := 0;
  FLiveSlideIdx := FSelSlideIdx;
  FHotSlideIdx := -1;
  FBlackout := False;
  FFundoLimpo := False;
  FOverlayGcAtivo := ProjectionManagerAtivo and ProjectionManager.OverlayAtivo(3);
  { No medley a edicao de texto fica desativada (cada slide vem de um PPTX) }
  if FBtnEditarSlide <> nil then
    FBtnEditarSlide.Enabled := not FPres.EhMedley;

  GerarThumbnails;
  AjustarLayoutResponsivo;
  RecalcularLayoutGrade;
  AtualizarCabecalhoEControles;

  if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
  if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
  if pbNextHeader <> nil then pbNextHeader.Invalidate;
  if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
  if pbAtalhos <> nil then pbAtalhos.Invalidate;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.LimparThumbnails;
var
  I: Integer;
begin
  if FThumbBmps = nil then Exit;
  for I := 0 to FThumbBmps.Count - 1 do
    TBitmap(FThumbBmps[I]).Free;
  FThumbBmps.Clear;
  FGridCacheValido := False;
end;

procedure TFormApresentadorHino.GerarThumbnails;
var
  I: Integer;
  Bmp: TBitmap;
begin
  LimparThumbnails;
  for I := 0 to FPres.SlideCount - 1 do
  begin
    Bmp := TBitmap.Create;
    THinoSlideRenderer.RenderizarSlide(FPres, I, FEstilo, Bmp, 320, 180, False, False);
    FThumbBmps.Add(Bmp);
  end;
  FGridCacheValido := False;
end;

procedure TFormApresentadorHino.AjustarLayoutResponsivo;
var
  MargemDir, Espaco, TopB, AltB, Rx, MonW, TransW, TitAvailW: Integer;
  RightW, Pad, CardW, LiveFrameH, LiveCardH, NextCardH, CtrlCardH, AvailH,
  NextMonH, MonAreaH, MaxFrameH, MaxNextH, AtemAutoW: Integer;
begin
  if pnlHeader <> nil then
  begin
    MargemDir := 14;
    Espaco := 5;
    TopB := 16;
    AltB := 36;
    Rx := pnlHeader.ClientWidth - MargemDir;

    if (btnAbrirPPTExt <> nil) and btnAbrirPPTExt.Visible then
    begin
      btnAbrirPPTExt.SetBounds(Rx - 90, TopB, 90, AltB);
      Rx := btnAbrirPPTExt.Left - Espaco;
    end;

    btnPararTelao.SetBounds(Rx - 110, TopB, 110, AltB);
    Rx := btnPararTelao.Left - Espaco;

    btnSoFundo.SetBounds(Rx - 100, TopB, 100, AltB);
    Rx := btnSoFundo.Left - Espaco;

    btnBlackout.SetBounds(Rx - 102, TopB, 102, AltB);
    Rx := btnBlackout.Left - Espaco;

    btnProjetar.SetBounds(Rx - 136, TopB, 136, AltB);
    Rx := btnProjetar.Left - 10;

    if pnlHeader.ClientWidth >= 1420 then
    begin
      TransW := 136;
      MonW := 224;
    end
    else if pnlHeader.ClientWidth >= 1180 then
    begin
      TransW := 122;
      MonW := 204;
    end
    else
    begin
      TransW := 112;
      MonW := 168;
    end;

    cboTransicao.SetBounds(Rx - TransW, 26, TransW, 25);
    lblTransicao.SetBounds(cboTransicao.Left, 9, TransW, 14);
    Rx := cboTransicao.Left - 6;

    cboMonitores.SetBounds(Rx - MonW, 26, MonW, 25);
    lblMonitor.SetBounds(cboMonitores.Left, 9, MonW, 14);

    if pbHeaderBadge <> nil then
      pbHeaderBadge.SetBounds(14, 14, 40, 40);
    lblTituloHino.Left := 64;
    lblSubHino.Left := 64;
    TitAvailW := cboMonitores.Left - 74;
    if TitAvailW < 140 then TitAvailW := 140;
    lblTituloHino.Width := TitAvailW;
    lblSubHino.Width := TitAvailW;
  end;

  if (pnlSlidesTop <> nil) and (btnSaltoFinal <> nil) then
  begin
    Rx := pnlSlidesTop.ClientWidth - 12;
    btnSaltoFinal.Left := Rx - btnSaltoFinal.Width;
    btnSaltoCoro.Left := btnSaltoFinal.Left - 6 - btnSaltoCoro.Width;
    btnSaltoCapa.Left := btnSaltoCoro.Left - 6 - btnSaltoCapa.Width;
    Rx := btnSaltoCapa.Left;
    if btnModoMiniatura <> nil then
    begin
      btnModoMiniatura.Left := Rx - 8 - btnModoMiniatura.Width;
      Rx := btnModoMiniatura.Left;
    end;
    if btnEditarLayout <> nil then
    begin
      if pnlSlidesTop.ClientWidth < 860 then
      begin
        btnEditarLayout.Width := 112;
        btnEditarLayout.Caption := 'Layout [F4]';
      end
      else
      begin
        btnEditarLayout.Width := 136;
        btnEditarLayout.Caption := 'Editar Layout [F4]';
      end;
      btnEditarLayout.Left := Rx - 6 - btnEditarLayout.Width;
      Rx := btnEditarLayout.Left;
    end;
    if FBtnEditarSlide <> nil then
    begin
      if pnlSlidesTop.ClientWidth < 980 then
      begin
        FBtnEditarSlide.Width := 94;
        FBtnEditarSlide.Caption := 'Editar [F2]';
      end
      else
      begin
        FBtnEditarSlide.Width := 126;
        FBtnEditarSlide.Caption := 'Editar Slide [F2]';
      end;
      FBtnEditarSlide.Left := Rx - 6 - FBtnEditarSlide.Width;
      Rx := FBtnEditarSlide.Left;
    end;
    if FBtnRecarregar <> nil then
    begin
      if pnlSlidesTop.ClientWidth < 980 then
      begin
        FBtnRecarregar.Width := 102;
        FBtnRecarregar.Caption := 'PPTX [Ctrl+R]';
      end
      else
      begin
        FBtnRecarregar.Width := 136;
        FBtnRecarregar.Caption := 'Recarregar [Ctrl+R]';
      end;
      FBtnRecarregar.Left := Rx - 6 - FBtnRecarregar.Width;
      Rx := FBtnRecarregar.Left;
    end;
    if FBtnMiniplayer <> nil then
    begin
      if pnlSlidesTop.ClientWidth < 980 then
      begin
        FBtnMiniplayer.Width := 102;
        FBtnMiniplayer.Caption := 'Mini [F9]';
      end
      else
      begin
        FBtnMiniplayer.Width := 124;
        FBtnMiniplayer.Caption := 'Miniplayer [F9]';
      end;
      FBtnMiniplayer.Left := Rx - 6 - FBtnMiniplayer.Width;
      Rx := FBtnMiniplayer.Left;
    end;
    if (lblSlidesInfo <> nil) and (Rx - 20 > 80) then
      lblSlidesInfo.Width := Rx - 20;
  end;
  AtualizarTextosResponsivosHeader;

  if (pnlPalcoRight <> nil) and (pnlLiveCard <> nil) and
     (pnlNextCard <> nil) and (pnlControlesPalco <> nil) then
  begin
    if ClientWidth >= 1600 then
    begin
      RightW := Round(ClientWidth * 0.28);
      if RightW < 380 then RightW := 380;
      if RightW > 456 then RightW := 456;
    end
    else if ClientWidth > 0 then
    begin
      RightW := Round(ClientWidth * 0.30);
      if RightW < 344 then RightW := 344;
      if RightW > 428 then RightW := 428;
    end
    else
      RightW := pnlPalcoRight.Width;
    if pnlPalcoRight.Width <> RightW then
      pnlPalcoRight.Width := RightW;

    Pad := 10;
    CardW := Max(260, pnlPalcoRight.ClientWidth - (Pad * 2));
    AvailH := pnlPalcoRight.ClientHeight;

    CtrlCardH := 194;
    MaxFrameH := Round((CardW - 20) * 9 / 16);
    { Divide altura util proporcionalmente entre Live (56%) e Proximo (44%) }
    MonAreaH := Max(170, AvailH - (Pad * 4) - CtrlCardH - 48 - 44);
    LiveFrameH := Min(MaxFrameH, Round(MonAreaH * 0.56));
    if LiveFrameH < 96 then LiveFrameH := 96;
    LiveCardH := 40 + LiveFrameH + 10;

    pnlLiveCard.SetBounds(Pad, Pad, CardW, LiveCardH);
    pbLiveHeader.SetBounds(10, 8, CardW - 20, 26);
    pbLiveMonitor.SetBounds(10, 38, CardW - 20, LiveFrameH);

    MaxNextH := Max(86, AvailH - (pnlLiveCard.Top + pnlLiveCard.Height) - CtrlCardH - (Pad * 3) - 44);
    NextMonH := Min(MaxFrameH - 12, MaxNextH);
    if NextMonH < 86 then NextMonH := 86;
    NextCardH := 36 + NextMonH + 10;
    pnlNextCard.SetBounds(Pad, pnlLiveCard.Top + pnlLiveCard.Height + Pad, CardW, NextCardH);
    pbNextHeader.SetBounds(10, 7, CardW - 20, 24);
    pbNextMonitor.SetBounds(10, 34, CardW - 20, NextMonH);

    pnlControlesPalco.SetBounds(Pad,
      Min(AvailH - Pad - CtrlCardH, pnlNextCard.Top + pnlNextCard.Height + Pad),
      CardW, CtrlCardH);
    btnSlideAnt.Width := (CardW - 32) div 2;
    btnSlideAnt.SetBounds(12, 10, btnSlideAnt.Width, 36);
    btnSlideProx.SetBounds(btnSlideAnt.Left + btnSlideAnt.Width + 8, 10, btnSlideAnt.Width, 36);
    if FBtnOverlayGc <> nil then
    begin
      btnPularCoro.SetBounds(12, 52, (CardW - 32) div 2, 34);
      FBtnOverlayGc.SetBounds(btnPularCoro.Left + btnPularCoro.Width + 8, 52,
        (CardW - 24) - btnPularCoro.Width - 8, 34);
    end
    else
      btnPularCoro.SetBounds(12, 52, CardW - 24, 34);

    if (FBtnAtemDsk <> nil) and (FBtnAtemDskOnAir <> nil) then
    begin
      AtemAutoW := Round((CardW - 32) * 0.60);
      FBtnAtemDsk.SetBounds(12, 92, AtemAutoW, 36);
      FBtnAtemDskOnAir.SetBounds(12 + AtemAutoW + 8, 92, (CardW - 24) - AtemAutoW - 8, 36);
      pbAtalhos.SetBounds(12, 134, CardW - 24, CtrlCardH - 142);
    end
    else
      pbAtalhos.SetBounds(12, 92, CardW - 24, CtrlCardH - 100);
    AtualizarBotoesAtemDsk;
  end;
end;

procedure TFormApresentadorHino.RecalcularLayoutGrade;
var
  AvailW, ThumbImgH, TotalH: Integer;
begin
  if (sbxThumbs = nil) or (pnlThumbsHost = nil) or (pbThumbs = nil) then Exit;

  AvailW := sbxThumbs.ClientWidth - 6;
  if AvailW < 280 then AvailW := 280;

  FGridMargin := 14;
  FGridGap := 12;

  if AvailW >= 1160 then
    FGridCols := 4
  else if AvailW >= 740 then
    FGridCols := 3
  else if AvailW >= 460 then
    FGridCols := 2
  else
    FGridCols := 1;

  FGridCellW := (AvailW - (FGridMargin * 2) - (FGridGap * (FGridCols - 1))) div FGridCols;
  if FGridCellW < 190 then FGridCellW := 190;
  if FZoomLetra then
    ThumbImgH := Round((FGridCellW - 16) * 0.36)
  else
    ThumbImgH := Round((FGridCellW - 16) * 9 / 16);
  { 30px cabecalho interno + miniatura + 8px margem inferior }
  FGridCellH := 30 + ThumbImgH + 8;

  MontarLayoutCards;
  TotalH := FGridAlturaConteudo;
  if TotalH < sbxThumbs.ClientHeight then
    TotalH := sbxThumbs.ClientHeight;

  pnlThumbsHost.Width := Max(AvailW, (FGridMargin * 2) + (FGridCols * FGridCellW) + (Max(0, FGridCols - 1) * FGridGap));
  pnlThumbsHost.Height := TotalH;
  pbThumbs.SetBounds(0, 0, pnlThumbsHost.Width, pnlThumbsHost.Height);
  FGridCacheValido := False;
  pbThumbs.Invalidate;
end;

procedure TFormApresentadorHino.MontarLayoutCards;
const
  ALT_BANDA = 26;
var
  I, Col, X, Y, HinoAnt, HinoAtual, LargTotal, N: Integer;
  P: THinoPresentation;
  Txt: string;
begin
  { Posicao de cada card calculada uma vez. No medley, cada hino comeca
    numa linha nova, abaixo de uma faixa com o nome dele. }
  SetLength(FCardRects, FPres.SlideCount);
  SetLength(FBandasR, 0);
  SetLength(FBandasTxt, 0);
  if FGridCols <= 0 then FGridCols := 1;
  LargTotal := (FGridCols * FGridCellW) + (Max(0, FGridCols - 1) * FGridGap);
  Y := FGridMargin;
  Col := 0;
  HinoAnt := -1;
  for I := 0 to FPres.SlideCount - 1 do
  begin
    if FPres.EhMedley then
    begin
      HinoAtual := FPres.IndiceHinoDoSlide(I);
      if HinoAtual <> HinoAnt then
      begin
        if Col > 0 then
        begin
          Y := Y + FGridCellH + FGridGap;
          Col := 0;
        end;
        P := FPres.PresDoSlide(I);
        if Trim(P.Numero) <> '' then
          Txt := Format('%d  '#183'  Hino %s - %s', [HinoAtual + 1, Trim(P.Numero), Trim(P.Titulo)])
        else
          Txt := Format('%d  '#183'  %s', [HinoAtual + 1, Trim(P.Titulo)]);
        N := Length(FBandasR);
        SetLength(FBandasR, N + 1);
        SetLength(FBandasTxt, N + 1);
        FBandasR[N] := Rect(FGridMargin, Y, FGridMargin + LargTotal, Y + ALT_BANDA);
        FBandasTxt[N] := Txt;
        Y := Y + ALT_BANDA + 8;
        HinoAnt := HinoAtual;
      end;
    end;
    X := FGridMargin + Col * (FGridCellW + FGridGap);
    FCardRects[I] := Rect(X, Y, X + FGridCellW, Y + FGridCellH);
    Inc(Col);
    if Col >= FGridCols then
    begin
      Col := 0;
      Y := Y + FGridCellH + FGridGap;
    end;
  end;
  if Col > 0 then
    Y := Y + FGridCellH
  else if FPres.SlideCount > 0 then
    Y := Y - FGridGap;
  FGridAlturaConteudo := Y + FGridMargin;
end;

function TFormApresentadorHino.RotuloHinoDoSlide(AIdx: Integer): string;
var
  P: THinoPresentation;
begin
  Result := '';
  if (FPres = nil) or (not FPres.EhMedley) then Exit;
  P := FPres.PresDoSlide(AIdx);
  if P = nil then Exit;
  Result := Format('Hino %d/%d', [FPres.IndiceHinoDoSlide(AIdx) + 1, FPres.QtdHinos]);
  if Trim(P.Numero) <> '' then
    Result := Result + ' '#183' ' + Trim(P.Numero) + ' - ' + Trim(P.Titulo)
  else
    Result := Result + ' '#183' ' + Trim(P.Titulo);
end;

procedure TFormApresentadorHino.PularHinoMedley(ADelta: Integer);
var
  Alvo, Idx: Integer;
begin
  if (FPres = nil) or (not FPres.EhMedley) then Exit;
  Alvo := FPres.IndiceHinoDoSlide(SlideAtivoIndex) + ADelta;
  if (Alvo < 0) or (Alvo >= FPres.QtdHinos) then
  begin
    FocarParaAtalhos;
    Exit;
  end;
  Idx := FPres.InicioDoHino(Alvo);
  if Idx >= 0 then
    IrParaSlidePorModo(Idx, True)
  else
    FocarParaAtalhos;
end;

function TFormApresentadorHino.RetanguloCardPorIndice(AIdx: Integer): TRect;
begin
  if (AIdx < 0) or (AIdx >= Length(FCardRects)) then
    Result := Rect(0, 0, 0, 0)
  else
    Result := FCardRects[AIdx];
end;

procedure TFormApresentadorHino.DesenharBitmapComCantos(ACanvas: TCanvas;
  const ARect: TRect; ABmp: TBitmap; ACropLowerBand: Boolean; ARadius: Integer;
  ABorderCol: TColor; ABgCol: TColor);
var
  W, H, CenterY, BandH, TopY: Integer;
  MemBmp: TBitmap;
  Rgn: HRGN;
  SrcR, LocalR: TRect;
begin
  if (ACanvas = nil) or (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then Exit;

  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  LocalR := Rect(0, 0, W, H);

  MemBmp := TBitmap.Create;
  try
    MemBmp.PixelFormat := pf24bit;
    MemBmp.Width := W;
    MemBmp.Height := H;
    MemBmp.Canvas.Brush.Color := ABgCol;
    MemBmp.Canvas.Brush.Style := bsSolid;
    MemBmp.Canvas.FillRect(LocalR);

    Rgn := CreateRoundRectRgn(0, 0, W + 1, H + 1, ARadius * 2, ARadius * 2);
    if Rgn <> 0 then
      SelectClipRgn(MemBmp.Canvas.Handle, Rgn);
    try
      if ABmp <> nil then
      begin
        SetStretchBltMode(MemBmp.Canvas.Handle, HALFTONE);
        SetBrushOrgEx(MemBmp.Canvas.Handle, 0, 0, nil);
        if ACropLowerBand then
        begin
          if (FEstilo <> nil) and (FEstilo.LetraY < 0.50) then
          begin
            { Recorta faixa central da letra para layouts centralizados }
            CenterY := Round(ABmp.Height * (FEstilo.LetraY + FEstilo.LetraH * 0.50));
            BandH := Max(24, Round(ABmp.Height * 0.54));
            TopY := EnsureRange(CenterY - (BandH div 2), 0, Max(0, ABmp.Height - BandH));
            SrcR := Rect(0, TopY, ABmp.Width, Min(ABmp.Height, TopY + BandH));
          end
          else
          begin
            { Recorta terco inferior alargado (pauta musical + texto grande) }
            SrcR := Rect(0, Round(ABmp.Height * 0.62), ABmp.Width, ABmp.Height);
          end;
          MemBmp.Canvas.CopyRect(LocalR, ABmp.Canvas, SrcR);
        end
        else
          MemBmp.Canvas.StretchDraw(LocalR, ABmp);
      end
      else
      begin
        MemBmp.Canvas.Brush.Color := RGB(15, 23, 42);
        MemBmp.Canvas.Brush.Style := bsSolid;
        MemBmp.Canvas.FillRect(LocalR);
      end;
    finally
      SelectClipRgn(MemBmp.Canvas.Handle, 0);
      if Rgn <> 0 then
        DeleteObject(Rgn);
    end;

    DrawSmoothRoundRect(MemBmp.Canvas, LocalR, ARadius, clNone, ABorderCol, 1);
    ACanvas.Draw(ARect.Left, ARect.Top, MemBmp);
  finally
    MemBmp.Free;
  end;
end;

procedure TFormApresentadorHino.DesenharCardSlideGrid(ACanvas: TCanvas; AIdx, AImgW, AImgH: Integer);
var
  CardR, HeadR, ImgR, BadgeR, LiveTagR: TRect;
  SlideObj: THinoDeckSlide;
  ThumbBmp: TBitmap;
  IsLiveCard, IsSelCard: Boolean;
  BorderCol, CardBg, TagBg, TagBorder, TagTxt, ImgBorderCol: TColor;
  TagCap, LiveCap: string;
begin
  if (AIdx < 0) or (AIdx >= FPres.SlideCount) then Exit;

  CardR := RetanguloCardPorIndice(AIdx);
  SlideObj := FPres.ObterSlide(AIdx);
  IsLiveCard := FEstaNoAr and (G_ActiveHinoPresenter = Self) and (AIdx = FLiveSlideIdx);
  IsSelCard := (AIdx = FSelSlideIdx);

  if IsLiveCard then
  begin
    CardBg := RGB(254, 242, 242);
    BorderCol := RGB(220, 38, 38);
    ImgBorderCol := RGB(239, 68, 68);
  end
  else if IsSelCard then
  begin
    CardBg := RGB(239, 246, 255);
    BorderCol := RGB(37, 99, 235);
    ImgBorderCol := RGB(59, 130, 246);
  end
  else if (SlideObj <> nil) and (SlideObj.Kind = hskCoro) then
  begin
    CardBg := RGB(255, 252, 239);
    BorderCol := RGB(245, 158, 11);
    ImgBorderCol := RGB(217, 119, 6);
  end
  else
  begin
    CardBg := clWhite;
    BorderCol := RGB(203, 213, 225);
    ImgBorderCol := RGB(30, 41, 59);
  end;

  { Sombra suave inferior de card SaaS }
  DrawSmoothRoundRect(ACanvas, Rect(CardR.Left, CardR.Top + 2, CardR.Right, CardR.Bottom + 2),
    10, clNone, RGB(203, 213, 225), 1);
  DrawSmoothRoundRect(ACanvas, CardR, 10, CardBg, BorderCol, IfThen(IsLiveCard or IsSelCard, 2, 1));

  { Cabecalho interno do card (28px): badge do slide + pill de status }
  HeadR := Rect(CardR.Left + 8, CardR.Top + 5, CardR.Right - 8, CardR.Top + 27);
  TagCap := Format('#%d', [AIdx + 1]);
  TagBg := RGB(241, 245, 249);
  TagBorder := RGB(203, 213, 225);
  TagTxt := RGB(51, 65, 85);

  if SlideObj <> nil then
  begin
    case SlideObj.Kind of
      hskCapa:
        begin
          TagCap := 'SLIDE 1  |  CAPA';
          TagBg := RGB(224, 242, 254);
          TagBorder := RGB(125, 211, 252);
          TagTxt := RGB(3, 105, 161);
        end;
      hskCoro:
        begin
          TagCap := Format('#%d  * CORO', [AIdx + 1]);
          TagBg := RGB(254, 243, 199);
          TagBorder := RGB(245, 158, 11);
          TagTxt := RGB(146, 64, 14);
        end;
      hskBlankFinal:
        begin
          TagCap := Format('#%d  FINAL VAZIO', [AIdx + 1]);
          TagBg := RGB(241, 245, 249);
          TagBorder := RGB(203, 213, 225);
          TagTxt := RGB(71, 85, 105);
        end;
    else
      if SlideObj.BlocoNumero > 0 then
        TagCap := Format('#%d  %d'#170' ESTROFE', [AIdx + 1, SlideObj.BlocoNumero])
      else
        TagCap := Format('#%d  ESTROFE', [AIdx + 1]);
      TagBg := RGB(239, 246, 255);
      TagBorder := RGB(191, 219, 254);
      TagTxt := RGB(29, 78, 216);
    end;
  end;

  ACanvas.Font.Name := ObterNomeFonte;
  ACanvas.Font.Size := 8;
  ACanvas.Font.Style := [fsBold];
  BadgeR := Rect(HeadR.Left, HeadR.Top,
    Min(HeadR.Right, HeadR.Left + ACanvas.TextWidth(TagCap) + 14), HeadR.Bottom);
  DrawSmoothRoundRect(ACanvas, BadgeR, 5, TagBg, TagBorder, 1);
  ACanvas.Font.Color := TagTxt;
  ACanvas.Brush.Style := bsClear;
  DrawText(ACanvas.Handle, PChar(TagCap), Length(TagCap), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  if IsLiveCard then
  begin
    LiveCap := 'NO AR';
    LiveTagR := Rect(HeadR.Right - ACanvas.TextWidth(LiveCap) - 16, HeadR.Top, HeadR.Right, HeadR.Bottom);
    DrawSmoothRoundRect(ACanvas, LiveTagR, 5, RGB(220, 38, 38), RGB(185, 28, 28), 1);
    ACanvas.Font.Color := clWhite;
    ACanvas.Brush.Style := bsClear;
    DrawText(ACanvas.Handle, PChar(LiveCap), Length(LiveCap), LiveTagR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end
  else if IsSelCard then
  begin
    LiveCap := 'PREVIEW';
    LiveTagR := Rect(HeadR.Right - ACanvas.TextWidth(LiveCap) - 16, HeadR.Top, HeadR.Right, HeadR.Bottom);
    DrawSmoothRoundRect(ACanvas, LiveTagR, 5, RGB(22, 163, 74), RGB(21, 128, 61), 1);
    ACanvas.Font.Color := clWhite;
    ACanvas.Brush.Style := bsClear;
    DrawText(ACanvas.Handle, PChar(LiveCap), Length(LiveCap), LiveTagR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;

  { Miniatura do slide com cantos arredondados e borda nitida }
  ImgR := Rect(CardR.Left + 8, CardR.Top + 30, CardR.Left + 8 + AImgW, CardR.Top + 30 + AImgH);
  ThumbBmp := nil;
  if (AIdx < FThumbBmps.Count) and (FThumbBmps[AIdx] <> nil) then
    ThumbBmp := TBitmap(FThumbBmps[AIdx]);
  DesenharBitmapComCantos(ACanvas, ImgR, ThumbBmp, FZoomLetra, 6, ImgBorderCol, CardBg);
end;

procedure TFormApresentadorHino.RedesenharCardsSelecaoGrid(AOldSel, AOldLive: Integer; AOldNoAr: Boolean);
var
  C: TCanvas;
  ImgW, ImgH, K, CurIdx, J: Integer;
  Candidatos: array[0..3] of Integer;
  CardR, ClearR: TRect;
  JaDesenhado: Boolean;
begin
  if (not FGridCacheValido) or (pbThumbs.Width <> FBmpGridCache.Width) or
     (pbThumbs.Height <> FBmpGridCache.Height) or (FPres = nil) then
  begin
    FGridCacheValido := False;
    if pbThumbs <> nil then pbThumbs.Invalidate;
    Exit;
  end;

  C := FBmpGridCache.Canvas;
  ImgW := FGridCellW - 16;
  if FZoomLetra then
    ImgH := Round(ImgW * 0.36)
  else
    ImgH := Round(ImgW * 9 / 16);

  Candidatos[0] := AOldSel;
  if AOldNoAr then
    Candidatos[1] := AOldLive
  else
    Candidatos[1] := -1;
  Candidatos[2] := FSelSlideIdx;
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    Candidatos[3] := FLiveSlideIdx
  else
    Candidatos[3] := -1;

  for K := 0 to 3 do
  begin
    CurIdx := Candidatos[K];
    if (CurIdx < 0) or (CurIdx >= FPres.SlideCount) then Continue;
    JaDesenhado := False;
    for J := 0 to K - 1 do
      if Candidatos[J] = CurIdx then
      begin
        JaDesenhado := True;
        Break;
      end;
    if JaDesenhado then Continue;

    CardR := RetanguloCardPorIndice(CurIdx);
    ClearR := Rect(Max(0, CardR.Left - 3), Max(0, CardR.Top - 3),
      Min(FBmpGridCache.Width, CardR.Right + 3), Min(FBmpGridCache.Height, CardR.Bottom + 4));
    C.Brush.Color := RGB(232, 238, 245);
    C.Brush.Style := bsSolid;
    C.FillRect(ClearR);
    DesenharCardSlideGrid(C, CurIdx, ImgW, ImgH);
  end;

  FCacheSelIdx := FSelSlideIdx;
  FCacheLiveIdx := FLiveSlideIdx;
  FCacheNoAr := FEstaNoAr and (G_ActiveHinoPresenter = Self);
  if pbThumbs <> nil then
    pbThumbs.Invalidate;
end;

procedure TFormApresentadorHino.RenderizarGridCache;
var
  C: TCanvas;
  I, ImgW, ImgH: Integer;
  BandR: TRect;
begin
  if (pbThumbs.Width <= 0) or (pbThumbs.Height <= 0) then Exit;

  FBmpGridCache.Width := pbThumbs.Width;
  FBmpGridCache.Height := pbThumbs.Height;
  C := FBmpGridCache.Canvas;

  C.Brush.Color := RGB(232, 238, 245);
  C.Brush.Style := bsSolid;
  C.FillRect(Rect(0, 0, FBmpGridCache.Width, FBmpGridCache.Height));

  ImgW := FGridCellW - 16;
  if FZoomLetra then
    ImgH := Round(ImgW * 0.36)
  else
    ImgH := Round(ImgW * 9 / 16);

  { Medley: faixa com o nome de cada hino }
  for I := 0 to Length(FBandasR) - 1 do
  begin
    DrawSmoothRoundRect(C, FBandasR[I], 6, RGB(219, 234, 254), RGB(191, 219, 254), 1);
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(30, 58, 138);
    C.Brush.Style := bsClear;
    BandR := FBandasR[I];
    BandR.Left := BandR.Left + 10;
    BandR.Right := BandR.Right - 10;
    DrawText(C.Handle, PChar(FBandasTxt[I]), Length(FBandasTxt[I]), BandR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;
  C.Brush.Style := bsSolid;

  for I := 0 to FPres.SlideCount - 1 do
    DesenharCardSlideGrid(C, I, ImgW, ImgH);

  FCacheSelIdx := FSelSlideIdx;
  FCacheLiveIdx := FLiveSlideIdx;
  FCacheNoAr := FEstaNoAr and (G_ActiveHinoPresenter = Self);
  FGridCacheValido := True;
end;

procedure TFormApresentadorHino.pbHeaderBadgePaint(Sender: TObject);
var
  R, IconR: TRect;
begin
  R := pbHeaderBadge.ClientRect;
  pbHeaderBadge.Canvas.Brush.Color := clWhite;
  pbHeaderBadge.Canvas.FillRect(R);
  DrawSmoothRoundRect(pbHeaderBadge.Canvas, R, 10, RGB(239, 246, 255), RGB(191, 219, 254), 1);
  IconR := Rect(R.Left + 8, R.Top + 8, R.Right - 8, R.Bottom - 8);
  DrawWebIcon(pbHeaderBadge.Canvas, IconR, wikSlides, RGB(37, 99, 235), False, wisDuotone);
end;

procedure TFormApresentadorHino.pbThumbsPaint(Sender: TObject);
var
  HotR: TRect;
begin
  if not FGridCacheValido then
    RenderizarGridCache;
  if (FBmpGridCache <> nil) and (FBmpGridCache.Width > 0) then
    pbThumbs.Canvas.Draw(0, 0, FBmpGridCache);

  if (FHotSlideIdx >= 0) and (FHotSlideIdx < FPres.SlideCount) and
     (FHotSlideIdx <> FSelSlideIdx) and
     (not (FEstaNoAr and (G_ActiveHinoPresenter = Self) and (FHotSlideIdx = FLiveSlideIdx))) then
  begin
    HotR := RetanguloCardPorIndice(FHotSlideIdx);
    DrawSmoothRoundRect(pbThumbs.Canvas, HotR, 10, clNone, RGB(96, 165, 250), 2);
  end;
end;

procedure TFormApresentadorHino.pbThumbsMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  Idx := SlideIndexPorPonto(X, Y);
  if Idx <> FHotSlideIdx then
  begin
    FHotSlideIdx := Idx;
    pbThumbs.Invalidate;
  end;
end;

procedure TFormApresentadorHino.ResetHoverMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FHotSlideIdx <> -1 then
  begin
    FHotSlideIdx := -1;
    if pbThumbs <> nil then pbThumbs.Invalidate;
  end;
end;

procedure TFormApresentadorHino.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  if FHotSlideIdx <> -1 then
  begin
    FHotSlideIdx := -1;
    if pbThumbs <> nil then pbThumbs.Invalidate;
  end;
end;

function TFormApresentadorHino.SlideIndexPorPonto(X, Y: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to Min(Length(FCardRects), FPres.SlideCount) - 1 do
    if PtInRect(FCardRects[I], Point(X, Y)) then
    begin
      Result := I;
      Exit;
    end;
end;

procedure TFormApresentadorHino.ScrollParaSlide(AIdx: Integer);
var
  R: TRect;
  I, TopY, BotY: Integer;
begin
  if (sbxThumbs = nil) or (AIdx < 0) or (AIdx >= Length(FCardRects)) then Exit;
  R := FCardRects[AIdx];
  TopY := R.Top;
  { Medley: no primeiro slide de um hino, mostra tambem a faixa do hino }
  for I := 0 to Length(FBandasR) - 1 do
    if (FBandasR[I].Bottom <= R.Top) and (R.Top - FBandasR[I].Bottom <= 10) then
      TopY := FBandasR[I].Top;
  BotY := R.Bottom + FGridMargin;
  if TopY < sbxThumbs.VertScrollBar.Position then
    sbxThumbs.VertScrollBar.Position := Max(0, TopY - FGridMargin)
  else if BotY > sbxThumbs.VertScrollBar.Position + sbxThumbs.ClientHeight then
    sbxThumbs.VertScrollBar.Position := BotY - sbxThumbs.ClientHeight;
end;

procedure TFormApresentadorHino.pbThumbsMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx, OldSel, OldLive: Integer;
  OldNoAr: Boolean;
begin
  FocarParaAtalhos;
  if Button <> mbLeft then Exit;
  Idx := SlideIndexPorPonto(X, Y);
  if Idx < 0 then Exit;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
  begin
    ProjetarSlideNoTelao(Idx, True);
    Exit;
  end;

  OldSel := FSelSlideIdx;
  OldLive := FLiveSlideIdx;
  OldNoAr := FCacheNoAr;
  FSelSlideIdx := Idx;
  RedesenharCardsSelecaoGrid(OldSel, OldLive, OldNoAr);
  pbLiveHeader.Invalidate;
  pbLiveMonitor.Invalidate;
  pbNextHeader.Invalidate;
  pbNextMonitor.Invalidate;
  AtualizarCabecalhoEControles;
end;

procedure TFormApresentadorHino.pbThumbsDblClick(Sender: TObject);
begin
  if (FSelSlideIdx >= 0) and (FSelSlideIdx < FPres.SlideCount) then
    ProjetarSlideNoTelao(FSelSlideIdx, True);
end;

procedure TFormApresentadorHino.ThumbsMouseWheel(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if sbxThumbs = nil then Exit;
  sbxThumbs.VertScrollBar.Position := sbxThumbs.VertScrollBar.Position - (WheelDelta div 2);
  Handled := True;
end;

procedure TFormApresentadorHino.pbLiveHeaderPaint(Sender: TObject);
var
  C: TCanvas;
  R, PillR, InfoR: TRect;
  PillBg, PillBorder, PillTxt, DotCol: TColor;
  AtivoIdx: Integer;
  SAtivo: THinoDeckSlide;
  StatusTxt, InfoTxt: string;
begin
  R := pbLiveHeader.ClientRect;
  C := pbLiveHeader.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(R);

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    AtivoIdx := FLiveSlideIdx
  else
    AtivoIdx := FSelSlideIdx;
  SAtivo := FPres.ObterSlide(AtivoIdx);

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
  begin
    if FBlackout then
    begin
      StatusTxt := 'BLACKOUT NO AR';
      PillBg := RGB(30, 41, 59);
      PillBorder := RGB(15, 23, 42);
      PillTxt := clWhite;
      DotCol := RGB(248, 113, 113);
    end
    else
    begin
      StatusTxt := 'AO VIVO NO TEL'#195'O';
      PillBg := RGB(254, 226, 226);
      PillBorder := RGB(252, 165, 165);
      PillTxt := RGB(185, 28, 28);
      DotCol := RGB(220, 38, 38);
    end;
  end
  else
  begin
    StatusTxt := 'PREVIEW PRONTO';
    PillBg := RGB(236, 253, 245);
    PillBorder := RGB(167, 243, 208);
    PillTxt := RGB(6, 95, 70);
    DotCol := RGB(16, 185, 129);
  end;

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  PillR := Rect(R.Left, R.Top + 2, R.Left + C.TextWidth(StatusTxt) + 28, R.Bottom - 2);
  DrawSmoothRoundRect(C, PillR, 12, PillBg, PillBorder, 1);
  DrawCircleGdip(C, PillR.Left + 12, (PillR.Top + PillR.Bottom) * 0.5, 4.0, DotCol, clNone, 0, 255);
  C.Font.Color := PillTxt;
  C.Brush.Style := bsClear;
  InfoR := Rect(PillR.Left + 20, PillR.Top, PillR.Right - 6, PillR.Bottom);
  DrawText(C.Handle, PChar(StatusTxt), Length(StatusTxt), InfoR, DT_LEFT or DT_VCENTER or DT_SINGLELINE);

  if SAtivo <> nil then
    InfoTxt := Format('%s  (%d/%d)', [SAtivo.RotuloCurto, AtivoIdx + 1, FPres.SlideCount])
  else
    InfoTxt := Format('Slide %d/%d', [AtivoIdx + 1, FPres.SlideCount]);
  if FPres.EhMedley then
    InfoTxt := RotuloHinoDoSlide(AtivoIdx) + '  |  ' + InfoTxt;

  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(51, 65, 85);
  InfoR := Rect(PillR.Right + 8, R.Top, R.Right, R.Bottom);
  DrawText(C.Handle, PChar(InfoTxt), Length(InfoTxt), InfoR,
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormApresentadorHino.pbLiveMonitorPaint(Sender: TObject);
var
  IdxDraw, AvailW, AvailH, DrawW, DrawH, Ox, Oy: Integer;
  Bmp: TBitmap;
  ImgR: TRect;
  FrameCol, BayCol: TColor;
begin
  if (pbLiveMonitor.Width <= 0) or (pbLiveMonitor.Height <= 0) then Exit;

  pbLiveMonitor.Canvas.Brush.Color := clWhite;
  pbLiveMonitor.Canvas.Brush.Style := bsSolid;
  pbLiveMonitor.Canvas.FillRect(pbLiveMonitor.ClientRect);

  if FPres.SlideCount = 0 then Exit;
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    IdxDraw := FLiveSlideIdx
  else
    IdxDraw := FSelSlideIdx;

  AvailW := pbLiveMonitor.Width;
  AvailH := pbLiveMonitor.Height;
  DrawW := AvailW;
  DrawH := Round(DrawW * 9 / 16);
  if DrawH > AvailH then
  begin
    DrawH := AvailH;
    DrawW := Round(DrawH * 16 / 9);
  end;
  if (DrawW < 16) or (DrawH < 9) then Exit;

  BayCol := clWhite;
  if DrawW < AvailW - 6 then
  begin
    BayCol := RGB(241, 245, 249);
    DrawSmoothRoundRect(pbLiveMonitor.Canvas, pbLiveMonitor.ClientRect, 8,
      BayCol, RGB(226, 232, 240), 1);
  end;

  Ox := (pbLiveMonitor.Width - DrawW) div 2;
  Oy := (pbLiveMonitor.Height - DrawH) div 2;
  ImgR := Rect(Ox, Oy, Ox + DrawW, Oy + DrawH);

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    FrameCol := RGB(220, 38, 38)
  else
    FrameCol := RGB(30, 41, 59);

  Bmp := TBitmap.Create;
  try
    THinoSlideRenderer.RenderizarSlide(FPres, IdxDraw, FEstilo, Bmp, DrawW, DrawH,
      FBlackout and FEstaNoAr, FFundoLimpo and FEstaNoAr);
    DesenharBitmapComCantos(pbLiveMonitor.Canvas, ImgR, Bmp, False, 8, FrameCol, BayCol);
  finally
    Bmp.Free;
  end;
end;

procedure TFormApresentadorHino.pbLiveMonitorDblClick(Sender: TObject);
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    ProjetarSlideNoTelao(FLiveSlideIdx, True)
  else
    ProjetarSlideNoTelao(FSelSlideIdx, True);
end;

procedure TFormApresentadorHino.pbNextHeaderPaint(Sender: TObject);
var
  C: TCanvas;
  R, PillR, InfoR: TRect;
  BaseIdx, NextIdx: Integer;
  SProx: THinoDeckSlide;
  TagTxt, InfoTxt: string;
  MudaHino: Boolean;
begin
  R := pbNextHeader.ClientRect;
  C := pbNextHeader.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(R);

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    BaseIdx := FLiveSlideIdx
  else
    BaseIdx := FSelSlideIdx;
  NextIdx := BaseIdx + 1;

  TagTxt := 'PR'#211'XIMO';
  { Medley: o proximo slide ja e de outro hino }
  MudaHino := FPres.EhMedley and (NextIdx < FPres.SlideCount) and
    (FPres.IndiceHinoDoSlide(NextIdx) <> FPres.IndiceHinoDoSlide(BaseIdx));
  if MudaHino then
    TagTxt := 'PR'#211'XIMO HINO';
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  PillR := Rect(R.Left, R.Top + 1, R.Left + C.TextWidth(TagTxt) + 16, R.Bottom - 1);
  if MudaHino then
  begin
    DrawSmoothRoundRect(C, PillR, 6, RGB(236, 253, 245), RGB(110, 231, 183), 1);
    C.Font.Color := RGB(4, 120, 87);
  end
  else
  begin
    DrawSmoothRoundRect(C, PillR, 6, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    C.Font.Color := RGB(51, 65, 85);
  end;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(TagTxt), Length(TagTxt), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  if NextIdx >= FPres.SlideCount then
    InfoTxt := 'Fim da Apresenta'#231#227'o'
  else
  begin
    SProx := FPres.ObterSlide(NextIdx);
    if SProx <> nil then
      InfoTxt := SProx.RotuloCurto
    else
      InfoTxt := Format('Slide %d', [NextIdx + 1]);
  end;

  if MudaHino then
    InfoTxt := RotuloHinoDoSlide(NextIdx);

  C.Font.Color := RGB(71, 85, 105);
  InfoR := Rect(PillR.Right + 8, R.Top, R.Right, R.Bottom);
  DrawText(C.Handle, PChar(InfoTxt), Length(InfoTxt), InfoR,
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormApresentadorHino.pbNextMonitorPaint(Sender: TObject);
var
  BaseIdx, NextIdx, AvailW, AvailH, DrawW, DrawH, Ox, Oy: Integer;
  Bmp: TBitmap;
  ImgR: TRect;
  BayCol: TColor;
begin
  if (pbNextMonitor.Width <= 0) or (pbNextMonitor.Height <= 0) then Exit;

  pbNextMonitor.Canvas.Brush.Color := clWhite;
  pbNextMonitor.Canvas.Brush.Style := bsSolid;
  pbNextMonitor.Canvas.FillRect(pbNextMonitor.ClientRect);

  if FPres.SlideCount = 0 then Exit;
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    BaseIdx := FLiveSlideIdx
  else
    BaseIdx := FSelSlideIdx;

  NextIdx := BaseIdx + 1;
  if NextIdx >= FPres.SlideCount then
    NextIdx := FPres.SlideCount - 1;

  AvailW := pbNextMonitor.Width;
  AvailH := pbNextMonitor.Height;
  DrawW := AvailW;
  DrawH := Round(DrawW * 9 / 16);
  if DrawH > AvailH then
  begin
    DrawH := AvailH;
    DrawW := Round(DrawH * 16 / 9);
  end;
  if (DrawW < 16) or (DrawH < 9) then Exit;

  BayCol := clWhite;
  if DrawW < AvailW - 6 then
  begin
    BayCol := RGB(241, 245, 249);
    DrawSmoothRoundRect(pbNextMonitor.Canvas, pbNextMonitor.ClientRect, 6,
      BayCol, RGB(226, 232, 240), 1);
  end;

  Ox := (pbNextMonitor.Width - DrawW) div 2;
  Oy := (pbNextMonitor.Height - DrawH) div 2;
  ImgR := Rect(Ox, Oy, Ox + DrawW, Oy + DrawH);

  Bmp := TBitmap.Create;
  try
    THinoSlideRenderer.RenderizarSlide(FPres, NextIdx, FEstilo, Bmp, DrawW, DrawH, False, False);
    DesenharBitmapComCantos(pbNextMonitor.Canvas, ImgR, Bmp, False, 6, RGB(148, 163, 184), BayCol);
  finally
    Bmp.Free;
  end;
end;

procedure TFormApresentadorHino.pbNextMonitorDblClick(Sender: TObject);
var
  BaseIdx, NextIdx: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    BaseIdx := FLiveSlideIdx
  else
    BaseIdx := FSelSlideIdx;
  NextIdx := BaseIdx + 1;
  if NextIdx < FPres.SlideCount then
    IrParaSlidePorModo(NextIdx, True);
end;

procedure TFormApresentadorHino.pbAtalhosPaint(Sender: TObject);
const
  KEYS: array[0..8] of string = ('F5', 'F4', 'Espa'#231'o', 'Setas', '1-9', 'C', 'B', 'F8', 'Esc');
  DESCS: array[0..8] of string = ('Projetar', 'Layout', 'Pr'#243'ximo', 'Navegar', 'Estrofe', 'Coro', 'Blackout', 'DSK ATEM', 'Parar');
var
  C: TCanvas;
  R, KeyR, TxtR: TRect;
  I, X, Y, KeyW, DescW, ItemW, ChipH: Integer;
begin
  R := pbAtalhos.ClientRect;
  C := pbAtalhos.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(R);

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  ChipH := 20;
  X := 0;
  Y := 2;

  for I := Low(KEYS) to High(KEYS) do
  begin
    C.Font.Style := [fsBold];
    KeyW := C.TextWidth(KEYS[I]) + 10;
    C.Font.Style := [];
    DescW := C.TextWidth(DESCS[I]) + 6;
    ItemW := KeyW + DescW + 8;

    if (X > 0) and (X + ItemW > R.Right) then
    begin
      X := 0;
      Inc(Y, ChipH + 5);
    end;
    if Y + ChipH > R.Bottom then Break;

    KeyR := Rect(X, Y, X + KeyW, Y + ChipH);
    DrawSmoothRoundRect(C, KeyR, 5, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(30, 41, 59);
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(KEYS[I]), Length(KEYS[I]), KeyR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    TxtR := Rect(KeyR.Right + 4, Y, X + ItemW - 2, Y + ChipH);
    C.Font.Style := [];
    C.Font.Color := RGB(100, 116, 139);
    DrawText(C.Handle, PChar(DESCS[I]), Length(DESCS[I]), TxtR, DT_LEFT or DT_VCENTER or DT_SINGLELINE);

    Inc(X, ItemW);
  end;
end;

procedure TFormApresentadorHino.SincronizarComOutrosPresenters;
var
  I: Integer;
  P: TFormApresentadorHino;
begin
  if G_PresentersAbertos = nil then Exit;
  for I := 0 to G_PresentersAbertos.Count - 1 do
  begin
    P := TFormApresentadorHino(G_PresentersAbertos[I]);
    if (P <> nil) and (P <> Self) then
      P.NotificarPerdaTelao;
  end;
end;

procedure TFormApresentadorHino.NotificarPerdaTelao;
begin
  if FEstaNoAr then
  begin
    FEstaNoAr := False;
    FGridCacheValido := False;
    AtualizarCabecalhoEControles;
    if pbThumbs <> nil then pbThumbs.Invalidate;
    if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
    if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
    if pbNextHeader <> nil then pbNextHeader.Invalidate;
    if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
  end;
end;

procedure TFormApresentadorHino.OnProjectionEncerrada(Sender: TObject;
  ANovoDono: TProgramOwner);
begin
  if G_ActiveHinoPresenter = Self then
    G_ActiveHinoPresenter := nil;
  FBlackout := False;
  FFundoLimpo := False;
  NotificarPerdaTelao;
end;

procedure TFormApresentadorHino.ProjetarSlideNoTelao(ASlideIdx: Integer;
  AComTransicao: Boolean);
var
  BmpTelao: TBitmap;
  TelaoJaVisivel, OldNoAr: Boolean;
  OldSel, OldLive: Integer;
  SlideCur: THinoDeckSlide;
  TitHino, DetHino, TxtHino: string;
  PresH: THinoPresentation;
begin
  if FPres.SlideCount = 0 then Exit;
  if ASlideIdx < 0 then ASlideIdx := 0;
  if ASlideIdx >= FPres.SlideCount then ASlideIdx := FPres.SlideCount - 1;

  OldSel := FSelSlideIdx;
  OldLive := FLiveSlideIdx;
  OldNoAr := FEstaNoAr and (G_ActiveHinoPresenter = Self);

  FSelSlideIdx := ASlideIdx;
  FLiveSlideIdx := ASlideIdx;
  FEstaNoAr := True;

  if G_ActiveHinoPresenter <> Self then
    SincronizarComOutrosPresenters;
  G_ActiveHinoPresenter := Self;

  ProjectionManager.AssumirProgram(poHino, Self, OnProjectionEncerrada, ObterMonitorAlvo);
  TelaoJaVisivel := FormExibicao.Visible and (not FormExibicao.VideoAberto);
  ProjectionManager.RegistrarKeyDownTelao(OnTelaoKeyDown);

  BmpTelao := TBitmap.Create;
  try
    THinoSlideRenderer.RenderizarSlide(FPres, FLiveSlideIdx, FEstilo, BmpTelao,
      FormExibicao.MonitorWidth, FormExibicao.MonitorHeight, FBlackout, FFundoLimpo);

    if TelaoJaVisivel and AComTransicao and (FTransicaoAtiva <> vtsCut) and (FDuracaoTransMs > 0) then
      FormExibicao.TransicionarParaBitmap(BmpTelao, FTransicaoAtiva, FDuracaoTransMs, False)
    else
    begin
      FormExibicao.ExibirBitmap(BmpTelao, False);
      FormExibicao.Update;
    end;
  finally
    BmpTelao.Free;
  end;

  RedesenharCardsSelecaoGrid(OldSel, OldLive, OldNoAr);
  pbLiveHeader.Invalidate;
  pbLiveMonitor.Invalidate;
  pbNextHeader.Invalidate;
  pbNextMonitor.Invalidate;
  ScrollParaSlide(FLiveSlideIdx);
  AtualizarCabecalhoEControles;

  SlideCur := FPres.ObterSlide(FLiveSlideIdx);
  { Medley: o historico registra o hino de origem do slide }
  PresH := FPres.PresDoSlide(FLiveSlideIdx);
  if Trim(PresH.Numero) <> '' then
    TitHino := 'Hino ' + Trim(PresH.Numero) + ' - ' + Trim(PresH.Titulo)
  else
    TitHino := Trim(PresH.Titulo);
  if SlideCur <> nil then
  begin
    DetHino := Format('%s | Slide %d/%d (%s)', [PresH.Hinario, FLiveSlideIdx + 1, FPres.SlideCount, SlideCur.RotuloCurto]);
    TxtHino := SlideCur.TextoCorrido;
  end
  else
  begin
    DetHino := Format('%s | Slide %d/%d', [PresH.Hinario, FLiveSlideIdx + 1, FPres.SlideCount]);
    TxtHino := '';
  end;
  if FPres.EhMedley then
    DetHino := Format('Medley %d/%d | ', [FPres.IndiceHinoDoSlide(FLiveSlideIdx) + 1, FPres.QtdHinos]) + DetHino;
  RegistrarHistoricoCulto('HINO', 'PROJETOU_HINO', TitHino, DetHino, TxtHino,
    PresH.IdHino, PresH.CaminhoPPTXResolvido);

  PublicarOverlayGcSeAtivo;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.IrParaSlidePorModo(ASlideIdx: Integer;
  AComTransicao: Boolean);
var
  OldSel, OldLive: Integer;
  OldNoAr: Boolean;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  if ASlideIdx < 0 then ASlideIdx := 0;
  if ASlideIdx >= FPres.SlideCount then ASlideIdx := FPres.SlideCount - 1;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    ProjetarSlideNoTelao(ASlideIdx, AComTransicao)
  else
  begin
    OldSel := FSelSlideIdx;
    OldLive := FLiveSlideIdx;
    OldNoAr := FCacheNoAr;
    FSelSlideIdx := ASlideIdx;
    RedesenharCardsSelecaoGrid(OldSel, OldLive, OldNoAr);
    if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
    if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
    if pbNextHeader <> nil then pbNextHeader.Invalidate;
    if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
    ScrollParaSlide(ASlideIdx);
    AtualizarCabecalhoEControles;
    PublicarOverlayGcSeAtivo;
    FocarParaAtalhos;
  end;
end;

procedure TFormApresentadorHino.EncerrarProjecaoTelao;
begin
  FEstaNoAr := False;
  FBlackout := False;
  FFundoLimpo := False;
  if G_ActiveHinoPresenter = Self then
    G_ActiveHinoPresenter := nil;

  if ProjectionManager.EstaNoArComo(poHino, Self) then
    ProjectionManager.PararProgram(True);

  FGridCacheValido := False;
  pbThumbs.Invalidate;
  pbLiveHeader.Invalidate;
  pbLiveMonitor.Invalidate;
  pbNextHeader.Invalidate;
  pbNextMonitor.Invalidate;
  AtualizarCabecalhoEControles;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.AtualizarTextosResponsivosHeader;
var
  AutStr, OrigStr, LayoutCurto, Cand: string;
begin
  if (FPres = nil) or (FEstilo = nil) then Exit;

  if lblSubHino <> nil then
  begin
    AutStr := Trim(FPres.Autor);
    if AutStr = '' then AutStr := 'Autor Desconhecido';
    if FPres.CarregadoDePPTX then
      OrigStr := 'PPTX Nativo'
    else
      OrigStr := 'Base DB';
    if FPres.EhMedley then
    begin
      AutStr := Format('%d hinos', [FPres.QtdHinos]);
      OrigStr := 'Medley';
    end;
    LayoutCurto := ObterNomeCurtoPresetHino(FEstilo.IdPreset);

    Canvas.Font.Assign(lblSubHino.Font);
    Cand := Format('%s | %s | %d Slides | Layout: %s',
      [AutStr, OrigStr, FPres.SlideCount, LayoutCurto]);
    if Canvas.TextWidth(Cand) <= lblSubHino.Width - 4 then
      lblSubHino.Caption := Cand
    else
    begin
      Cand := Format('%s | %s | %d Slides | %s',
        [AutStr, OrigStr, FPres.SlideCount, LayoutCurto]);
      if Canvas.TextWidth(Cand) <= lblSubHino.Width - 4 then
        lblSubHino.Caption := Cand
      else
      begin
        Cand := Format('%s | %d Slides | %s',
          [OrigStr, FPres.SlideCount, LayoutCurto]);
        if Canvas.TextWidth(Cand) <= lblSubHino.Width - 4 then
          lblSubHino.Caption := Cand
        else
          lblSubHino.Caption := Format('%d Slides | %s',
            [FPres.SlideCount, LayoutCurto]);
      end;
    end;
  end;

  if lblSlidesInfo <> nil then
  begin
    if FPres.EhMedley then
      Cand := 'SLIDES DO MEDLEY'
    else
      Cand := 'SLIDES DO HINO';
    if lblSlidesInfo.Width < 365 then
      lblSlidesInfo.Caption := Format('%s (%d)  |  2x/Enter: Projetar', [Cand, FPres.SlideCount])
    else
      lblSlidesInfo.Caption := Format('%s (%d)  |  Clique: Preview  |  2x/Enter: Projetar', [Cand, FPres.SlideCount]);
  end;
end;

procedure TFormApresentadorHino.AtualizarCabecalhoEControles;
var
  NumTit, AutStr, OrigStr, FonteAtiva, HintStr: string;
  AtivoIdx, NextIdx, I: Integer;
  PresH: THinoPresentation;
begin
  if Trim(FPres.Numero) <> '' then
    NumTit := FPres.Numero + ' - ' + AnsiUpperCase(FPres.Titulo)
  else
    NumTit := AnsiUpperCase(FPres.Titulo);
  lblTituloHino.Caption := 'HINO ' + NumTit;
  lblTituloHino.Hint := 'Apresentador de Hino: ' + NumTit;
  if FPres.EhMedley then
  begin
    lblTituloHino.Caption := 'MEDLEY  '#183'  SEQU'#202'NCIA DIN'#194'MICA';
    NumTit := '';
    for I := 0 to FPres.QtdHinos - 1 do
    begin
      PresH := FPres.HinoDoMedley(I);
      if PresH <> nil then
        NumTit := NumTit + #13#10 + IntToStr(I + 1) + '. ' +
          Trim(Trim(PresH.Numero) + ' - ' + Trim(PresH.Titulo));
    end;
    lblTituloHino.Hint := 'Medley de hinos:' + NumTit;
  end;

  AutStr := Trim(FPres.Autor);
  if AutStr = '' then AutStr := 'Autor Desconhecido';
  if FPres.CarregadoDePPTX then
    OrigStr := 'PPTX Nativo'
  else
    OrigStr := 'Base DB + Background';
  if FPres.EhMedley then
  begin
    AutStr := Format('%d hinos', [FPres.QtdHinos]);
    OrigStr := 'Medley';
  end;

  FonteAtiva := ResolverNomeFonteAtiva(FEstilo);
  HintStr := AutStr + '  |  ' + OrigStr + '  |  ' + IntToStr(FPres.SlideCount) + ' Slides';
  HintStr := HintStr + #13#10'Layout ativo: ' + ObterNomePresetHino(FEstilo.IdPreset);
  if FonteAtiva <> '' then
  begin
    if (Pos('VAG', UpperCase(FonteAtiva)) > 0) or (Pos('RUND', UpperCase(FonteAtiva)) > 0) then
      HintStr := HintStr + #13#10'Fonte ativa: ' + FonteAtiva
    else
      HintStr := HintStr + #13#10'Fonte ativa: ' + FonteAtiva + ' (fallback - copie VAGRundschriftD.ttf em FONTS\)';
  end;
  if Trim(FPres.CaminhoPPTXResolvido) <> '' then
    HintStr := HintStr + #13#10 + FPres.CaminhoPPTXResolvido;
  lblSubHino.Hint := HintStr;
  AtualizarTextosResponsivosHeader;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    AtivoIdx := FLiveSlideIdx
  else
    AtivoIdx := FSelSlideIdx;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
  begin
    btnProjetar.Caption := 'Atualizar [F5]';
    btnProjetar.ButtonStyle := wbsDanger;
  end
  else
  begin
    btnProjetar.Caption := 'Projetar [F5]';
    btnProjetar.ButtonStyle := wbsPrimary;
  end;

  NextIdx := AtivoIdx + 1;
  btnSlideProx.Enabled := (NextIdx < FPres.SlideCount);
  btnSlideAnt.Enabled := (AtivoIdx > 0);
  btnBlackout.Enabled := FEstaNoAr and (G_ActiveHinoPresenter = Self);
  btnSoFundo.Enabled := FEstaNoAr and (G_ActiveHinoPresenter = Self);
  btnPararTelao.Enabled := FEstaNoAr or ((FormExibicao <> nil) and FormExibicao.Visible);

  if FBlackout then
    btnBlackout.Caption := 'Voltar [B]'
  else
    btnBlackout.Caption := 'Blackout [B]';

  if FFundoLimpo then
    btnSoFundo.Caption := 'Com Letra [F]'
  else
    btnSoFundo.Caption := 'S'#243' Fundo [F]';

  if btnEditarLayout <> nil then
  begin
    btnEditarLayout.Hint := 'Est'#250'dio Visual de Camadas (Layout: ' + ObterNomePresetHino(FEstilo.IdPreset) + ')' + #13#10 +
      ObterDescricaoPresetHino(FEstilo.IdPreset) + #13#10 +
      'Atalho: [F4] - Edite texto, fontes, cores, caixas e fundo por camadas.';
  end;

  if btnModoMiniatura <> nil then
  begin
    if FZoomLetra then
      btnModoMiniatura.Caption := 'Slide 16:9'
    else
      btnModoMiniatura.Caption := 'Zoom Letra';
  end;

  if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
  if pbNextHeader <> nil then pbNextHeader.Invalidate;
  if FBtnMiniplayer <> nil then
  begin
    if MiniplayerHinoVisivel then
      FBtnMiniplayer.ButtonStyle := wbsSuccess
    else
      FBtnMiniplayer.ButtonStyle := wbsPrimary;
  end;
  FOverlayGcAtivo := FOverlayGcAtivo and ProjectionManagerAtivo and ProjectionManager.OverlayAtivo(3);
  if FBtnOverlayGc <> nil then
  begin
    if FOverlayGcAtivo then
    begin
      FBtnOverlayGc.Caption := 'GC NO AR [G]';
      FBtnOverlayGc.ButtonStyle := wbsSuccess;
    end
    else
    begin
      FBtnOverlayGc.Caption := 'GC Ovl 3 [G]';
      FBtnOverlayGc.ButtonStyle := wbsAmber;
    end;
  end;
  AtualizarBotoesAtemDsk;
  MiniplayerHinoSincronizar;
end;

procedure TFormApresentadorHino.btnEditarLayoutClick(Sender: TObject);
var
  FrmEditor: TFormEditorHino;
  I: Integer;
  P: TFormApresentadorHino;
begin
  FrmEditor := TFormEditorHino.Create(Self);
  try
    if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
      FrmEditor.DefinirHinoExemplo(FPres, FLiveSlideIdx)
    else
      FrmEditor.DefinirHinoExemplo(FPres, FSelSlideIdx);

    if FrmEditor.ShowModal = mrOk then
    begin
      if G_PresentersAbertos <> nil then
      begin
        for I := 0 to G_PresentersAbertos.Count - 1 do
        begin
          P := TFormApresentadorHino(G_PresentersAbertos[I]);
          if P <> nil then
            P.RecarregarEstiloGlobal;
        end;
      end
      else
        RecarregarEstiloGlobal;
    end;
  finally
    FrmEditor.Free;
    FocarParaAtalhos;
  end;
end;

procedure TFormApresentadorHino.RecarregarEstiloGlobal;
var
  EraRodape: Boolean;
begin
  if FEstilo = nil then Exit;
  EraRodape := (FEstilo.LetraY >= 0.50);
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;

  if FZoomLetra and EraRodape and (FEstilo.LetraY < 0.50) then
    FZoomLetra := False;

  GerarThumbnails;
  AjustarLayoutResponsivo;
  RecalcularLayoutGrade;
  AtualizarCabecalhoEControles;

  if pbThumbs <> nil then pbThumbs.Invalidate;
  if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
  if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
  if pbNextHeader <> nil then pbNextHeader.Invalidate;
  if pbNextMonitor <> nil then pbNextMonitor.Invalidate;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    ProjetarSlideNoTelao(FLiveSlideIdx, False);
end;

procedure TFormApresentadorHino.ComboCloseUpFocar(Sender: TObject);
begin
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.btnEditarSlideClick(Sender: TObject);
begin
  EditarTextoSlideAtual;
end;

procedure TFormApresentadorHino.btnRecarregarClick(Sender: TObject);
begin
  RecarregarApresentacaoPPTX;
end;

procedure TFormApresentadorHino.EditarTextoSlideAtual;
var
  Idx, I: Integer;
  SlideObj: THinoDeckSlide;
  Dlg: TForm;
  LblInfo: TWebLabel;
  Memo: TMemo;
  ChkCoro: TCheckBox;
  BtnOk, BtnCancel: TWebButton;
  RestoAut: string;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then
  begin
    FocarParaAtalhos;
    Exit;
  end;
  if FPres.EhMedley then
  begin
    WebAlerta('No medley a edi'#231#227'o de texto fica desativada.' + #13#10 +
      'Abra o hino sozinho para editar o slide.', 'Medley de Hinos', wdkInfo);
    FocarParaAtalhos;
    Exit;
  end;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    Idx := FLiveSlideIdx
  else
    Idx := FSelSlideIdx;

  if (Idx < 0) or (Idx >= FPres.SlideCount) then
    Idx := 0;

  SlideObj := FPres.ObterSlide(Idx);
  if SlideObj = nil then
  begin
    FocarParaAtalhos;
    Exit;
  end;

  Dlg := TForm.Create(Self);
  try
    Dlg.Caption := Format('Editar Texto do Slide %d de %d', [Idx + 1, FPres.SlideCount]);
    Dlg.Width := 560;
    Dlg.Height := 340;
    Dlg.Position := poMainFormCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.Color := clWhite;

    LblInfo := TWebLabel.Create(Dlg);
    LblInfo.Parent := Dlg;
    LblInfo.SetBounds(16, 12, 520, 20);
    LblInfo.Font.Name := 'Segoe UI';
    LblInfo.Font.Size := 10;
    LblInfo.Font.Style := [fsBold];
    LblInfo.Caption := Format('Slide %d/%d - Edite as linhas para ajuste rapido em tela:', [Idx + 1, FPres.SlideCount]);

    Memo := TMemo.Create(Dlg);
    Memo.Parent := Dlg;
    Memo.SetBounds(16, 38, 520, 186);
    Memo.Font.Name := 'Segoe UI';
    Memo.Font.Size := 11;
    Memo.ScrollBars := ssVertical;
    Memo.Lines.Assign(SlideObj.Linhas);

    ChkCoro := TCheckBox.Create(Dlg);
    ChkCoro.Parent := Dlg;
    ChkCoro.SetBounds(16, 232, 320, 22);
    ChkCoro.Font.Name := 'Segoe UI';
    ChkCoro.Font.Size := 9;
    ChkCoro.Caption := 'Marcar como Coro / Refr'#227'o (Amarelo)';
    ChkCoro.Checked := (SlideObj.Kind = hskCoro);
    ChkCoro.Enabled := (SlideObj.Kind <> hskCapa);

    BtnCancel := TWebButton.Create(Dlg);
    BtnCancel.Parent := Dlg;
    BtnCancel.SetBounds(326, 266, 100, 34);
    BtnCancel.ButtonStyle := wbsSecondary;
    BtnCancel.Caption := 'Cancelar';
    BtnCancel.Cancel := True;
    BtnCancel.ModalResult := mrCancel;

    BtnOk := TWebButton.Create(Dlg);
    BtnOk.Parent := Dlg;
    BtnOk.SetBounds(436, 266, 100, 34);
    BtnOk.ButtonStyle := wbsPrimary;
    BtnOk.Caption := 'Aplicar';
    BtnOk.Default := True;
    BtnOk.ModalResult := mrOk;

    if Dlg.ShowModal = mrOk then
    begin
      SlideObj.Linhas.Assign(Memo.Lines);
      while (SlideObj.Linhas.Count > 0) and (Trim(SlideObj.Linhas[SlideObj.Linhas.Count - 1]) = '') do
        SlideObj.Linhas.Delete(SlideObj.Linhas.Count - 1);

      SlideObj.TextoCorrido := Trim(StringReplace(SlideObj.Linhas.Text, #13#10, ' ', [rfReplaceAll]));
      if SlideObj.Kind = hskCapa then
      begin
        if SlideObj.Linhas.Count > 0 then
        begin
          SlideObj.TituloCapa := Trim(SlideObj.Linhas[0]);
          RestoAut := '';
          for I := 1 to SlideObj.Linhas.Count - 1 do
          begin
            if Trim(SlideObj.Linhas[I]) <> '' then
            begin
              if RestoAut <> '' then
                RestoAut := RestoAut + ' ';
              RestoAut := RestoAut + Trim(SlideObj.Linhas[I]);
            end;
          end;
          SlideObj.AutorCapa := RestoAut;
        end
        else
        begin
          SlideObj.TituloCapa := '';
          SlideObj.AutorCapa := '';
        end;
      end
      else if Trim(SlideObj.Linhas.Text) = '' then
        SlideObj.Kind := hskBlankFinal
      else if ChkCoro.Checked then
        SlideObj.Kind := hskCoro
      else
        SlideObj.Kind := hskEstrofe;

      if (FThumbBmps <> nil) and (Idx < FThumbBmps.Count) and (TBitmap(FThumbBmps[Idx]) <> nil) then
        THinoSlideRenderer.RenderizarSlide(FPres, Idx, FEstilo, TBitmap(FThumbBmps[Idx]), 320, 180, False, False);

      FGridCacheValido := False;
      AtualizarCabecalhoEControles;
      if pbThumbs <> nil then pbThumbs.Invalidate;
      if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
      if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
      if pbNextHeader <> nil then pbNextHeader.Invalidate;
      if pbNextMonitor <> nil then pbNextMonitor.Invalidate;

      if FEstaNoAr and (G_ActiveHinoPresenter = Self) and (Idx = FLiveSlideIdx) then
        ProjetarSlideNoTelao(FLiveSlideIdx, False);
    end;
  finally
    Dlg.Free;
    FocarParaAtalhos;
  end;
end;

procedure TFormApresentadorHino.RecarregarApresentacaoPPTX;
var
  WasNoAr, OldBlackout, OldFundoLimpo: Boolean;
  OldSel, OldLive: Integer;
begin
  if FPres = nil then Exit;

  WasNoAr := FEstaNoAr and (G_ActiveHinoPresenter = Self);
  OldBlackout := FBlackout;
  OldFundoLimpo := FFundoLimpo;
  OldSel := FSelSlideIdx;
  OldLive := FLiveSlideIdx;

  if FPres.EhMedley then
    CarregarMedley(FItensMedley)
  else
    CarregarHino(FPres.IdHino, FPres.CaminhoPPTX, FPres.Numero,
      FPres.Titulo, FPres.Autor, FPres.Hinario, FLetraFallbackSalva);

  if FPres.SlideCount > 0 then
  begin
    if OldSel < 0 then OldSel := 0;
    if OldSel >= FPres.SlideCount then OldSel := FPres.SlideCount - 1;
    FSelSlideIdx := OldSel;

    if WasNoAr then
    begin
      if OldLive < 0 then OldLive := 0;
      if OldLive >= FPres.SlideCount then OldLive := FPres.SlideCount - 1;
      FLiveSlideIdx := OldLive;
      FEstaNoAr := True;
      FBlackout := OldBlackout;
      FFundoLimpo := OldFundoLimpo;
      ProjetarSlideNoTelao(FLiveSlideIdx, False);
    end;
  end;

  ScrollParaSlide(FSelSlideIdx);
  FGridCacheValido := False;
  AtualizarCabecalhoEControles;
  if pbThumbs <> nil then pbThumbs.Invalidate;
  if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
  if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
  if pbNextHeader <> nil then pbNextHeader.Invalidate;
  if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.btnModoMiniaturaClick(Sender: TObject);
begin
  FZoomLetra := not FZoomLetra;
  RecalcularLayoutGrade;
  AtualizarCabecalhoEControles;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.btnProjetarClick(Sender: TObject);
begin
  ProjetarSlideNoTelao(FSelSlideIdx, True);
end;

procedure TFormApresentadorHino.btnBlackoutClick(Sender: TObject);
begin
  if not (FEstaNoAr and (G_ActiveHinoPresenter = Self)) then
  begin
    FocarParaAtalhos;
    Exit;
  end;
  FBlackout := not FBlackout;
  ProjetarSlideNoTelao(FLiveSlideIdx, False);
end;

procedure TFormApresentadorHino.btnSoFundoClick(Sender: TObject);
begin
  if not (FEstaNoAr and (G_ActiveHinoPresenter = Self)) then
  begin
    FocarParaAtalhos;
    Exit;
  end;
  FFundoLimpo := not FFundoLimpo;
  ProjetarSlideNoTelao(FLiveSlideIdx, True);
end;

procedure TFormApresentadorHino.btnPararTelaoClick(Sender: TObject);
begin
  EncerrarProjecaoTelao;
end;

procedure TFormApresentadorHino.btnAbrirPPTExtClick(Sender: TObject);
var
  AlvoPPT, TitRes: string;
  P: THinoPresentation;
begin
  { Medley: abre o PPTX do hino do slide atual }
  P := FPres.PresDoSlide(SlideAtivoIndex);
  AlvoPPT := Trim(P.CaminhoPPTXResolvido);
  if AlvoPPT = '' then
    AlvoPPT := Trim(P.CaminhoPPTX);
  if (AlvoPPT <> '') and dmDados.AbrirArquivoPowerPoint(AlvoPPT) then
  begin
    if Trim(P.Numero) <> '' then
      TitRes := Trim(P.Numero + ' - ' + P.Titulo)
    else
      TitRes := Trim(P.Titulo);
    RegistrarHistoricoCulto('HINO', 'ABRIU_PPT_HINO', TitRes,
      'Apresentador de Hinos | PowerPoint Externo | ' + Trim(P.Hinario),
      FLetraFallbackSalva, P.IdHino, AlvoPPT);
  end
  else
    WebAlerta('Arquivo .pptx n'#227'o encontrado para abrir no PowerPoint externo.' + #13#10 +
      'Voc'#234' pode continuar projetando normalmente pelo apresentador interno.',
      'Arquivo PPTX', wdkInfo);
end;

procedure TFormApresentadorHino.btnSaltoCapaClick(Sender: TObject);
begin
  IrParaSlidePorModo(0, True);
end;

procedure TFormApresentadorHino.btnSaltoCoroClick(Sender: TObject);
var
  BaseIdx, CoroIdx, HinoBase, I: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    BaseIdx := FLiveSlideIdx
  else
    BaseIdx := FSelSlideIdx;

  CoroIdx := FPres.EncontrarProximoCoro(BaseIdx);
  if FPres.EhMedley then
  begin
    { Medley: procura o coro dentro do hino atual (depois; se nao houver, antes) }
    HinoBase := FPres.IndiceHinoDoSlide(BaseIdx);
    CoroIdx := -1;
    for I := BaseIdx + 1 to FPres.SlideCount - 1 do
      if (FPres.IndiceHinoDoSlide(I) = HinoBase) and (FPres.ObterSlide(I).Kind = hskCoro) then
      begin
        CoroIdx := I;
        Break;
      end;
    if CoroIdx < 0 then
      for I := 0 to BaseIdx do
        if (FPres.IndiceHinoDoSlide(I) = HinoBase) and (FPres.ObterSlide(I).Kind = hskCoro) then
        begin
          CoroIdx := I;
          Break;
        end;
  end;
  if CoroIdx < 0 then
  begin
    WebAlerta('Este hino n'#227'o possui slide marcado como Coro / Refr'#227'o.', 'Coro', wdkInfo);
    FocarParaAtalhos;
    Exit;
  end;

  IrParaSlidePorModo(CoroIdx, True);
end;

procedure TFormApresentadorHino.btnSaltoFinalClick(Sender: TObject);
begin
  if FPres.SlideCount = 0 then Exit;
  IrParaSlidePorModo(FPres.SlideCount - 1, True);
end;

procedure TFormApresentadorHino.btnSlideAntClick(Sender: TObject);
var
  AtualIdx: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    AtualIdx := FLiveSlideIdx
  else
    AtualIdx := FSelSlideIdx;
  if AtualIdx > 0 then
    IrParaSlidePorModo(AtualIdx - 1, True)
  else
    FocarParaAtalhos;
end;

procedure TFormApresentadorHino.btnSlideProxClick(Sender: TObject);
var
  AtualIdx: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    AtualIdx := FLiveSlideIdx
  else
    AtualIdx := FSelSlideIdx;
  if AtualIdx + 1 < FPres.SlideCount then
    IrParaSlidePorModo(AtualIdx + 1, True)
  else
    FocarParaAtalhos;
end;

function TFormApresentadorHino.TemFocoTeclado: Boolean;
var
  FocoHwnd: HWND;
begin
  Result := False;
  if (not Visible) or (not Showing) or (not Enabled) or (not HandleAllocated) then
    Exit;
  FocoHwnd := Windows.GetFocus;
  Result := Focused or ((FocoHwnd <> 0) and Windows.IsChild(Handle, FocoHwnd));
end;

function TFormApresentadorHino.TratarTeclaApresentador(var KeyCode: Word;
  Shift: TShiftState): Boolean;
var
  CtrlFoco: TWinControl;
begin
  Result := False;
  if not TemFocoTeclado then
    Exit;
  if ssAlt in Shift then
    Exit;

  CtrlFoco := Screen.ActiveControl;
  if (CtrlFoco is TComboBox) and TComboBox(CtrlFoco).DroppedDown then
    Exit;

  case KeyCode of
    VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_SPACE, VK_RETURN, VK_PRIOR, VK_NEXT, VK_HOME, VK_END:
      begin
        if CtrlFoco is TComboBox then
          FocarParaAtalhos;
        FormKeyDown(Self, KeyCode, Shift);
        Result := (KeyCode = 0);
      end;
  end;
end;

procedure TFormApresentadorHino.CMChildKey(var Msg: TMessage);
var
  KeyCode: Word;
  Shift: TShiftState;
begin
  if TemFocoTeclado then
  begin
    KeyCode := Word(Msg.WParam);
    Shift := [];
    if GetKeyState(VK_SHIFT) < 0 then
      Include(Shift, ssShift);
    if GetKeyState(VK_CONTROL) < 0 then
      Include(Shift, ssCtrl);
    if GetKeyState(VK_MENU) < 0 then
      Include(Shift, ssAlt);
    if TratarTeclaApresentador(KeyCode, Shift) then
    begin
      Msg.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TFormApresentadorHino.CMDialogKey(var Msg: TCMDialogKey);
begin
  { Abas ocultas/inativas do TPageControl ainda recebem Broadcast(CM_DIALOGKEY)
    vindo do FormPrincipal; so capturar teclas quando este apresentador
    estiver visivel, ativo na tela e detendo o foco de teclado. }
  if TratarTeclaApresentador(Msg.CharCode, KeyDataToShiftState(Msg.KeyData)) then
  begin
    Msg.Result := 1;
    Exit;
  end;
  inherited;
end;

procedure TFormApresentadorHino.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  NumEstrofe, EstIdx: Integer;
  CtrlFoco: TWinControl;
begin
  if (FormExibicao = nil) or (Sender <> FormExibicao) then
  begin
    if not TemFocoTeclado then
      Exit;
  end;

  CtrlFoco := Screen.ActiveControl;
  if (CtrlFoco is TComboBox) and TComboBox(CtrlFoco).DroppedDown then
    Exit;

  case Key of
    VK_F2:
      begin
        if Shift = [] then
        begin
          Key := 0;
          EditarTextoSlideAtual;
        end;
      end;
    VK_F4:
      begin
        if not (ssAlt in Shift) then
        begin
          Key := 0;
          btnEditarLayoutClick(Self);
        end;
      end;
    VK_F5, VK_RETURN:
      begin
        Key := 0;
        btnProjetarClick(Self);
      end;
    VK_F9:
      begin
        Key := 0;
        btnMiniplayerClick(Self);
      end;
    VK_RIGHT, VK_DOWN, VK_NEXT, VK_SPACE:
      begin
        if (Key = VK_RIGHT) and (ssCtrl in Shift) and FPres.EhMedley then
        begin
          Key := 0;
          PularHinoMedley(1);
        end
        else
        begin
          Key := 0;
          btnSlideProxClick(Self);
        end;
      end;
    VK_LEFT, VK_UP, VK_PRIOR:
      begin
        if (Key = VK_LEFT) and (ssCtrl in Shift) and FPres.EhMedley then
        begin
          Key := 0;
          PularHinoMedley(-1);
        end
        else
        begin
          Key := 0;
          btnSlideAntClick(Self);
        end;
      end;
    VK_HOME:
      begin
        Key := 0;
        btnSaltoCapaClick(Self);
      end;
    VK_END:
      begin
        Key := 0;
        btnSaltoFinalClick(Self);
      end;
    VK_ESCAPE:
      begin
        if FEstaNoAr or ((FormExibicao <> nil) and FormExibicao.Visible) then
        begin
          Key := 0;
          EncerrarProjecaoTelao;
        end;
      end;
    Ord('R'):
      begin
        if ssCtrl in Shift then
        begin
          Key := 0;
          RecarregarApresentacaoPPTX;
        end;
      end;
    Ord('B'):
      begin
        if Shift = [] then
        begin
          Key := 0;
          btnBlackoutClick(Self);
        end;
      end;
    Ord('F'):
      begin
        if Shift = [] then
        begin
          Key := 0;
          btnSoFundoClick(Self);
        end;
      end;
    Ord('C'):
      begin
        if Shift = [] then
        begin
          Key := 0;
          btnSaltoCoroClick(Self);
        end;
      end;
    Ord('G'):
      begin
        if Shift = [] then
        begin
          Key := 0;
          AlternarOverlayGcRemoto;
        end;
      end;
    VK_F8:
      begin
        if Shift = [] then
        begin
          Key := 0;
          btnAtemDskClick(Self);
        end
        else if Shift = [ssShift] then
        begin
          Key := 0;
          btnAtemDskOnAirClick(Self);
        end;
      end;
    Ord('T'):
      begin
        if Shift = [] then
        begin
          Key := 0;
          MiniplayerAlternarFtb;
        end;
      end;
    Ord('1')..Ord('9'):
      begin
        if Shift = [] then
        begin
          NumEstrofe := Key - Ord('0');
          Key := 0;
          EstIdx := FPres.EncontrarInicioEstrofeNoHino(NumEstrofe, SlideAtivoIndex);
          if EstIdx >= 0 then
            IrParaSlidePorModo(EstIdx, True);
        end;
      end;
    VK_NUMPAD1..VK_NUMPAD9:
      begin
        if Shift = [] then
        begin
          NumEstrofe := Key - VK_NUMPAD0;
          Key := 0;
          EstIdx := FPres.EncontrarInicioEstrofeNoHino(NumEstrofe, SlideAtivoIndex);
          if EstIdx >= 0 then
            IrParaSlidePorModo(EstIdx, True);
        end;
      end;
  end;
end;

procedure TFormApresentadorHino.OnTelaoKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  FormKeyDown(Sender, Key, Shift);
end;

procedure TFormApresentadorHino.btnMiniplayerClick(Sender: TObject);
begin
  G_LastFocusedPresenter := Self;
  MiniplayerHinoAlternar;
  AtualizarCabecalhoEControles;
  FocarParaAtalhos;
end;

function TFormApresentadorHino.SlideAtivoIndex: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    Result := FLiveSlideIdx
  else
    Result := FSelSlideIdx;
end;

function TFormApresentadorHino.ObterThumbnailSlide(AIdx: Integer): TBitmap;
begin
  if (FThumbBmps <> nil) and (AIdx >= 0) and (AIdx < FThumbBmps.Count) then
    Result := TBitmap(FThumbBmps[AIdx])
  else
    Result := nil;
end;

procedure TFormApresentadorHino.MiniplayerIrParaSlide(AIdx: Integer; AForcarProjetarNoAr: Boolean);
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  G_LastFocusedPresenter := Self;
  if AForcarProjetarNoAr or (FEstaNoAr and (G_ActiveHinoPresenter = Self)) then
    ProjetarSlideNoTelao(AIdx, True)
  else
    IrParaSlidePorModo(AIdx, True);
end;

procedure TFormApresentadorHino.MiniplayerAvancarSlide;
var
  Idx: Integer;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  G_LastFocusedPresenter := Self;
  Idx := SlideAtivoIndex;
  if Idx + 1 < FPres.SlideCount then
    IrParaSlidePorModo(Idx + 1, True);
end;

procedure TFormApresentadorHino.MiniplayerVoltarSlide;
var
  Idx: Integer;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  G_LastFocusedPresenter := Self;
  Idx := SlideAtivoIndex;
  if Idx > 0 then
    IrParaSlidePorModo(Idx - 1, True);
end;

procedure TFormApresentadorHino.MiniplayerPularCoro;
var
  CoroIdx: Integer;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  G_LastFocusedPresenter := Self;
  CoroIdx := FPres.EncontrarProximoCoro(SlideAtivoIndex);
  if CoroIdx >= 0 then
    IrParaSlidePorModo(CoroIdx, True);
end;

procedure TFormApresentadorHino.MiniplayerAlternarBlackout;
begin
  G_LastFocusedPresenter := Self;
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
  begin
    FBlackout := not FBlackout;
    ProjetarSlideNoTelao(FLiveSlideIdx, False);
  end;
end;

procedure TFormApresentadorHino.MiniplayerAlternarSoFundo;
begin
  G_LastFocusedPresenter := Self;
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
  begin
    FFundoLimpo := not FFundoLimpo;
    ProjetarSlideNoTelao(FLiveSlideIdx, True);
  end;
end;

procedure TFormApresentadorHino.MiniplayerAlternarFtb;
begin
  G_LastFocusedPresenter := Self;
  if ProjectionManagerAtivo then
    ProjectionManager.AlternarFadeToBlack(400);
  AtualizarCabecalhoEControles;
  MiniplayerHinoSincronizar;
end;

procedure TFormApresentadorHino.MiniplayerPararTelao;
begin
  G_LastFocusedPresenter := Self;
  EncerrarProjecaoTelao;
  MiniplayerHinoSincronizar;
end;

function TFormApresentadorHino.MontarPayloadGcSlide(ASlideIdx: Integer): TGtTitlePayload;
var
  SlideCur: THinoDeckSlide;
  I: Integer;
  LinhasTxt: string;
  PresH: THinoPresentation;
begin
  Result := DefaultGtTitlePayload(gtkHinoLetra);
  PresH := nil;
  if FPres <> nil then
    PresH := FPres.PresDoSlide(ASlideIdx);
  if (PresH <> nil) and (Trim(PresH.Numero) <> '') then
    Result.Headline := 'Hino ' + Trim(PresH.Numero) + ' - ' + Trim(PresH.Titulo)
  else if PresH <> nil then
    Result.Headline := Trim(PresH.Titulo);

  LinhasTxt := '';
  if FPres <> nil then
  begin
    SlideCur := FPres.ObterSlide(ASlideIdx);
    if SlideCur <> nil then
    begin
      for I := 0 to SlideCur.Linhas.Count - 1 do
      begin
        if Trim(SlideCur.Linhas[I]) <> '' then
        begin
          if LinhasTxt <> '' then LinhasTxt := LinhasTxt + ' / ';
          LinhasTxt := LinhasTxt + Trim(SlideCur.Linhas[I]);
        end;
      end;
      if LinhasTxt = '' then
      begin
        if SlideCur.Kind = hskBlankFinal then
          LinhasTxt := Trim(PresH.Hinario)
        else
          LinhasTxt := SlideCur.RotuloCurto;
      end;
    end;
  end;
  Result.Subhead := LinhasTxt;
end;

procedure TFormApresentadorHino.PublicarOverlayGcSeAtivo;
var
  Payload: TGtTitlePayload;
begin
  if (not FOverlayGcAtivo) or (FPres = nil) then Exit;
  Payload := MontarPayloadGcSlide(SlideAtivoIndex);
  ProjectionManager.ExibirTituloOverlayGT(3, Payload, ObterMonitorAlvo);
end;

procedure TFormApresentadorHino.btnOverlayGcClick(Sender: TObject);
begin
  AlternarOverlayGcRemoto;
  FocarParaAtalhos;
end;

function TFormApresentadorHino.OverlayGcAtivo: Boolean;
begin
  Result := FOverlayGcAtivo and ProjectionManagerAtivo and ProjectionManager.OverlayAtivo(3);
end;

procedure TFormApresentadorHino.ProximoSlideRemoto;
begin
  MiniplayerAvancarSlide;
end;

procedure TFormApresentadorHino.SlideAnteriorRemoto;
begin
  MiniplayerVoltarSlide;
end;

procedure TFormApresentadorHino.AlternarOverlayGcRemoto;
var
  Payload: TGtTitlePayload;
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  G_LastFocusedPresenter := Self;
  if FOverlayGcAtivo and ProjectionManagerAtivo and ProjectionManager.OverlayAtivo(3) then
  begin
    FOverlayGcAtivo := False;
    ProjectionManager.DesativarOverlay(3);
  end
  else
  begin
    Payload := MontarPayloadGcSlide(SlideAtivoIndex);
    FOverlayGcAtivo := True;
    ProjectionManager.ExibirTituloOverlayGT(3, Payload, ObterMonitorAlvo);
    RegistrarHistoricoCulto('HINO', 'PROJETOU_HINO', Payload.Headline,
      Trim('GC Ovl 3 Ao Vivo | Slide ' + IntToStr(SlideAtivoIndex + 1) + '/' + IntToStr(FPres.SlideCount)),
      Payload.Subhead, FPres.PresDoSlide(SlideAtivoIndex).IdHino,
      FPres.PresDoSlide(SlideAtivoIndex).CaminhoPPTXResolvido);
  end;
  AtualizarCabecalhoEControles;
end;

procedure TFormApresentadorHino.AtualizarBotoesAtemDsk;
begin
  AplicarEstadoVisualBotaoAtemDsk(FBtnAtemDsk, FBtnAtemDskOnAir,
    (pnlControlesPalco <> nil) and (pnlControlesPalco.ClientWidth < 340), 'F8');
end;

procedure TFormApresentadorHino.OnAtemEstadoAlterado(Sender: TObject);
begin
  if csDestroying in ComponentState then Exit;
  AtualizarBotoesAtemDsk;
end;

procedure TFormApresentadorHino.btnAtemDskClick(Sender: TObject);
begin
  AtemSwitcher.ExecutarBotaoPrincipal(Self);
  AtualizarBotoesAtemDsk;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.btnAtemDskOnAirClick(Sender: TObject);
begin
  if AtemSwitcher.EstaConectado then
    AtemSwitcher.AlternarDSKOnAir
  else
    EditarConfigAtemModal(Self);
  AtualizarBotoesAtemDsk;
  FocarParaAtalhos;
end;

initialization

finalization
  FreeAndNil(G_PresentersAbertos);

end.
