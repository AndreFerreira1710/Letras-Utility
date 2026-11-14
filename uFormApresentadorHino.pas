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
  StdCtrls, ExtCtrls, Math,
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

    procedure CMDialogKey(var Msg: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure ComboCloseUpFocar(Sender: TObject);
    procedure btnEditarSlideClick(Sender: TObject);
    procedure btnRecarregarClick(Sender: TObject);
    procedure ConfigIconesBotoes;
    procedure CarregarMonitores;
    procedure LimparThumbnails;
    procedure GerarThumbnails;
    procedure RecalcularLayoutGrade;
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
  public
    procedure CarregarHino(AIdHino: Integer; const ACaminhoPPTX,
      ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string);
    procedure RecarregarEstiloGlobal;
    procedure NotificarPerdaTelao;
    procedure EditarTextoSlideAtual;
    procedure RecarregarApresentacaoPPTX;
  end;

function AbrirApresentadorHinoEmAba(AIdHino: Integer; const ACaminhoPPTX,
  ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string;
  AReutilizarAba: Boolean = False): TFormApresentadorHino;

implementation

uses
  udmDados, uAbas, uFormExibicao, uWebDialog, uFormEditorHino;

{$R *.dfm}

var
  G_ActiveHinoPresenter: TFormApresentadorHino = nil;
  G_PresentersAbertos: TList = nil;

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
  if FDuracaoTransMs <= 0 then FDuracaoTransMs := 300;
  FEstilo.AssignFrom(EstiloSlideHinoGlobal);
  FEstilo.TransicaoEstilo := FTransicaoAtiva;
  FEstilo.TransicaoDuracaoMs := FDuracaoTransMs;

  FThumbBmps := TList.Create;
  FBmpGridCache := TBitmap.Create;
  FBmpGridCache.PixelFormat := pf24bit;
  FGridCacheValido := False;
  FGridCols := 3;
  FGridCellW := 240;
  FGridCellH := 200;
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
  cboTransicao.Items.Add('Zoom 300ms');
  cboTransicao.Items.Add('Fade 300ms');
  cboTransicao.Items.Add('Corte Seco');
  case FTransicaoAtiva of
    vtsFade: cboTransicao.ItemIndex := 1;
    vtsCut:  cboTransicao.ItemIndex := 2;
  else
    cboTransicao.ItemIndex := 0;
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

  if btnAbrirPPTExt <> nil then
    btnAbrirPPTExt.Visible := FCfgGeral.PermitirBotaoPPTExterno;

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
  if G_PresentersAbertos <> nil then
    G_PresentersAbertos.Remove(Self);

  if G_ActiveHinoPresenter = Self then
    G_ActiveHinoPresenter := nil;
  if ProjectionManager.EstaNoArComo(poHino, Self) then
    ProjectionManager.PararProgram(True);

  LimparThumbnails;
  FreeAndNil(FThumbBmps);
  FreeAndNil(FBmpGridCache);
  FreeAndNil(FEstilo);
  FreeAndNil(FPres);
end;

procedure TFormApresentadorHino.FormShow(Sender: TObject);
begin
  AjustarLayoutResponsivo;
  RecalcularLayoutGrade;
  AtualizarCabecalhoEControles;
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
    1: begin FTransicaoAtiva := vtsFade; FDuracaoTransMs := 300; end;
    2: begin FTransicaoAtiva := vtsCut;  FDuracaoTransMs := 0;   end;
  else
    begin FTransicaoAtiva := vtsZoom; FDuracaoTransMs := 300; end;
  end;
  FCfgGeral.TransicaoPadrao := FTransicaoAtiva;
  FCfgGeral.TransicaoDuracaoMs := FDuracaoTransMs;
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
  FSelSlideIdx := 0;
  FLiveSlideIdx := 0;
  FHotSlideIdx := -1;
  FBlackout := False;
  FFundoLimpo := False;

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
  NextMonH, MonAreaH, MaxFrameH, MaxNextH: Integer;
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

    CtrlCardH := 152;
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
    btnPularCoro.SetBounds(12, 52, CardW - 24, 34);
    pbAtalhos.SetBounds(12, 92, CardW - 24, CtrlCardH - 100);
  end;
end;

procedure TFormApresentadorHino.RecalcularLayoutGrade;
var
  AvailW, Rows, ThumbImgH, TotalH: Integer;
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
  { 30px cabecalho interno + miniatura + 34px bloco de letra (2 linhas nitidas) }
  FGridCellH := 30 + ThumbImgH + 34;

  if FPres.SlideCount > 0 then
    Rows := (FPres.SlideCount + FGridCols - 1) div FGridCols
  else
    Rows := 1;

  TotalH := (FGridMargin * 2) + (Rows * FGridCellH) + (Max(0, Rows - 1) * FGridGap);
  if TotalH < sbxThumbs.ClientHeight then
    TotalH := sbxThumbs.ClientHeight;

  pnlThumbsHost.Width := Max(AvailW, (FGridMargin * 2) + (FGridCols * FGridCellW) + (Max(0, FGridCols - 1) * FGridGap));
  pnlThumbsHost.Height := TotalH;
  pbThumbs.SetBounds(0, 0, pnlThumbsHost.Width, pnlThumbsHost.Height);
  FGridCacheValido := False;
  pbThumbs.Invalidate;
end;

function TFormApresentadorHino.RetanguloCardPorIndice(AIdx: Integer): TRect;
var
  Col, Row, X0, Y0: Integer;
begin
  if (AIdx < 0) or (FGridCols <= 0) then
  begin
    Result := Rect(0, 0, 0, 0);
    Exit;
  end;
  Col := AIdx mod FGridCols;
  Row := AIdx div FGridCols;
  X0 := FGridMargin + Col * (FGridCellW + FGridGap);
  Y0 := FGridMargin + Row * (FGridCellH + FGridGap);
  Result := Rect(X0, Y0, X0 + FGridCellW, Y0 + FGridCellH);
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

procedure TFormApresentadorHino.RenderizarGridCache;
var
  C: TCanvas;
  I, ImgW, ImgH: Integer;
  CardR, HeadR, ImgR, BadgeR, LiveTagR, LyricsR: TRect;
  SlideObj: THinoDeckSlide;
  ThumbBmp: TBitmap;
  IsLiveCard, IsSelCard: Boolean;
  BorderCol, CardBg, TagBg, TagBorder, TagTxt, ImgBorderCol: TColor;
  TagCap, LiveCap, Line1, Line2, PreviewTxt: string;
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

  for I := 0 to FPres.SlideCount - 1 do
  begin
    CardR := RetanguloCardPorIndice(I);
    SlideObj := FPres.ObterSlide(I);
    IsLiveCard := FEstaNoAr and (G_ActiveHinoPresenter = Self) and (I = FLiveSlideIdx);
    IsSelCard := (I = FSelSlideIdx);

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
    DrawSmoothRoundRect(C, Rect(CardR.Left, CardR.Top + 2, CardR.Right, CardR.Bottom + 2),
      10, clNone, RGB(203, 213, 225), 1);
    DrawSmoothRoundRect(C, CardR, 10, CardBg, BorderCol, IfThen(IsLiveCard or IsSelCard, 2, 1));

    { Cabecalho interno do card (28px): badge do slide + pill de status }
    HeadR := Rect(CardR.Left + 8, CardR.Top + 5, CardR.Right - 8, CardR.Top + 27);
    TagCap := Format('#%d', [I + 1]);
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
            TagCap := Format('#%d  * CORO', [I + 1]);
            TagBg := RGB(254, 243, 199);
            TagBorder := RGB(245, 158, 11);
            TagTxt := RGB(146, 64, 14);
          end;
        hskBlankFinal:
          begin
            TagCap := Format('#%d  FINAL VAZIO', [I + 1]);
            TagBg := RGB(241, 245, 249);
            TagBorder := RGB(203, 213, 225);
            TagTxt := RGB(71, 85, 105);
          end;
      else
        if SlideObj.BlocoNumero > 0 then
          TagCap := Format('#%d  %d'#170' ESTROFE', [I + 1, SlideObj.BlocoNumero])
        else
          TagCap := Format('#%d  ESTROFE', [I + 1]);
        TagBg := RGB(239, 246, 255);
        TagBorder := RGB(191, 219, 254);
        TagTxt := RGB(29, 78, 216);
      end;
    end;

    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    BadgeR := Rect(HeadR.Left, HeadR.Top,
      Min(HeadR.Right, HeadR.Left + C.TextWidth(TagCap) + 14), HeadR.Bottom);
    DrawSmoothRoundRect(C, BadgeR, 5, TagBg, TagBorder, 1);
    C.Font.Color := TagTxt;
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(TagCap), Length(TagCap), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    if IsLiveCard then
    begin
      LiveCap := 'NO AR';
      LiveTagR := Rect(HeadR.Right - C.TextWidth(LiveCap) - 16, HeadR.Top, HeadR.Right, HeadR.Bottom);
      DrawSmoothRoundRect(C, LiveTagR, 5, RGB(220, 38, 38), RGB(185, 28, 28), 1);
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(LiveCap), Length(LiveCap), LiveTagR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end
    else if IsSelCard then
    begin
      LiveCap := 'PREVIEW';
      LiveTagR := Rect(HeadR.Right - C.TextWidth(LiveCap) - 16, HeadR.Top, HeadR.Right, HeadR.Bottom);
      DrawSmoothRoundRect(C, LiveTagR, 5, RGB(22, 163, 74), RGB(21, 128, 61), 1);
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(LiveCap), Length(LiveCap), LiveTagR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    { Miniatura do slide com cantos arredondados e borda nitida }
    ImgR := Rect(CardR.Left + 8, CardR.Top + 30, CardR.Left + 8 + ImgW, CardR.Top + 30 + ImgH);
    ThumbBmp := nil;
    if (I < FThumbBmps.Count) and (FThumbBmps[I] <> nil) then
      ThumbBmp := TBitmap(FThumbBmps[I]);
    DesenharBitmapComCantos(C, ImgR, ThumbBmp, FZoomLetra, 6, ImgBorderCol, CardBg);

    { Bloco inferior com ate 2 linhas legiveis da letra }
    LyricsR := Rect(CardR.Left + 10, ImgR.Bottom + 4, CardR.Right - 10, CardR.Bottom - 4);
    Line1 := '';
    Line2 := '';
    if SlideObj <> nil then
    begin
      if SlideObj.Kind = hskCapa then
      begin
        Line1 := Trim(SlideObj.TituloCapa);
        Line2 := Trim(SlideObj.AutorCapa);
      end
      else if SlideObj.Kind = hskBlankFinal then
        Line1 := '(Slide final em branco - fundo limpo)'
      else
      begin
        if SlideObj.Linhas.Count >= 1 then Line1 := Trim(SlideObj.Linhas[0]);
        if SlideObj.Linhas.Count >= 2 then Line2 := Trim(SlideObj.Linhas[1]);
        if (Line1 = '') and (Trim(SlideObj.TextoCorrido) <> '') then
          Line1 := Trim(SlideObj.TextoCorrido);
      end;
    end;

    PreviewTxt := Line1;
    if Line2 <> '' then
    begin
      if PreviewTxt <> '' then
        PreviewTxt := PreviewTxt + #13#10 + Line2
      else
        PreviewTxt := Line2;
    end;

    if PreviewTxt <> '' then
    begin
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      if (SlideObj <> nil) and (SlideObj.Kind = hskCoro) then
      begin
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(120, 53, 15);
      end
      else if (SlideObj <> nil) and (SlideObj.Kind = hskBlankFinal) then
      begin
        C.Font.Style := [fsItalic];
        C.Font.Color := RGB(100, 116, 139);
      end
      else
      begin
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(30, 41, 59);
      end;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(PreviewTxt), Length(PreviewTxt), LyricsR,
        DT_LEFT or DT_TOP or DT_NOPREFIX or DT_END_ELLIPSIS);
    end;
  end;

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
  Col, Row, RelX, RelY, Idx: Integer;
begin
  Result := -1;
  if (X < FGridMargin) or (Y < FGridMargin) then Exit;
  Col := (X - FGridMargin) div (FGridCellW + FGridGap);
  Row := (Y - FGridMargin) div (FGridCellH + FGridGap);
  if (Col < 0) or (Col >= FGridCols) or (Row < 0) then Exit;

  RelX := (X - FGridMargin) mod (FGridCellW + FGridGap);
  RelY := (Y - FGridMargin) mod (FGridCellH + FGridGap);
  if (RelX > FGridCellW) or (RelY > FGridCellH) then Exit;

  Idx := Row * FGridCols + Col;
  if (Idx >= 0) and (Idx < FPres.SlideCount) then
    Result := Idx;
end;

procedure TFormApresentadorHino.ScrollParaSlide(AIdx: Integer);
var
  Row, TopY, BotY: Integer;
begin
  if (sbxThumbs = nil) or (AIdx < 0) or (FGridCols <= 0) then Exit;
  Row := AIdx div FGridCols;
  TopY := FGridMargin + Row * (FGridCellH + FGridGap);
  BotY := TopY + FGridCellH + FGridMargin;
  if TopY < sbxThumbs.VertScrollBar.Position then
    sbxThumbs.VertScrollBar.Position := Max(0, TopY - FGridMargin)
  else if BotY > sbxThumbs.VertScrollBar.Position + sbxThumbs.ClientHeight then
    sbxThumbs.VertScrollBar.Position := BotY - sbxThumbs.ClientHeight;
end;

procedure TFormApresentadorHino.pbThumbsMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  FocarParaAtalhos;
  if Button <> mbLeft then Exit;
  Idx := SlideIndexPorPonto(X, Y);
  if Idx < 0 then Exit;

  FSelSlideIdx := Idx;
  FGridCacheValido := False;
  pbThumbs.Invalidate;
  pbLiveHeader.Invalidate;
  pbLiveMonitor.Invalidate;
  pbNextHeader.Invalidate;
  pbNextMonitor.Invalidate;
  AtualizarCabecalhoEControles;

  { Quando esta aba ja esta No Ar no Telao, 1 clique avanca ao vivo como no PowerPoint }
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    ProjetarSlideNoTelao(Idx, True);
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
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  PillR := Rect(R.Left, R.Top + 1, R.Left + C.TextWidth(TagTxt) + 16, R.Bottom - 1);
  DrawSmoothRoundRect(C, PillR, 6, RGB(241, 245, 249), RGB(203, 213, 225), 1);
  C.Font.Color := RGB(51, 65, 85);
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
  KEYS: array[0..7] of string = ('F5', 'F4', 'Espa'#231'o', 'Setas', '1-9', 'C', 'B', 'Esc');
  DESCS: array[0..7] of string = ('Projetar', 'Layout', 'Pr'#243'ximo', 'Navegar', 'Estrofe', 'Coro', 'Blackout', 'Parar');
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
  TelaoJaVisivel: Boolean;
begin
  if FPres.SlideCount = 0 then Exit;
  if ASlideIdx < 0 then ASlideIdx := 0;
  if ASlideIdx >= FPres.SlideCount then ASlideIdx := FPres.SlideCount - 1;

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
    begin
      FormExibicao.CapturarCenaParaTransicao;
      FormExibicao.ExibirBitmap(BmpTelao, False);
      FormExibicao.Update;
      FormExibicao.ExecutarTransicaoSuave(FTransicaoAtiva, FDuracaoTransMs);
    end
    else
    begin
      FormExibicao.ExibirBitmap(BmpTelao, False);
      FormExibicao.Update;
    end;
  finally
    BmpTelao.Free;
  end;

  FGridCacheValido := False;
  pbThumbs.Invalidate;
  pbLiveHeader.Invalidate;
  pbLiveMonitor.Invalidate;
  pbNextHeader.Invalidate;
  pbNextMonitor.Invalidate;
  ScrollParaSlide(FLiveSlideIdx);
  AtualizarCabecalhoEControles;
  FocarParaAtalhos;
end;

procedure TFormApresentadorHino.IrParaSlidePorModo(ASlideIdx: Integer;
  AComTransicao: Boolean);
begin
  if (FPres = nil) or (FPres.SlideCount = 0) then Exit;
  if ASlideIdx < 0 then ASlideIdx := 0;
  if ASlideIdx >= FPres.SlideCount then ASlideIdx := FPres.SlideCount - 1;

  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    ProjetarSlideNoTelao(ASlideIdx, AComTransicao)
  else
  begin
    FSelSlideIdx := ASlideIdx;
    FGridCacheValido := False;
    if pbThumbs <> nil then pbThumbs.Invalidate;
    if pbLiveHeader <> nil then pbLiveHeader.Invalidate;
    if pbLiveMonitor <> nil then pbLiveMonitor.Invalidate;
    if pbNextHeader <> nil then pbNextHeader.Invalidate;
    if pbNextMonitor <> nil then pbNextMonitor.Invalidate;
    ScrollParaSlide(ASlideIdx);
    AtualizarCabecalhoEControles;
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
    ProjectionManager.PararProgram(True)
  else if FormExibicao <> nil then
  begin
    FormExibicao.OnKeyDownExibicao := nil;
    FormExibicao.PararExibicao(False);
    FormExibicao.Hide;
  end;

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
    if lblSlidesInfo.Width < 365 then
      lblSlidesInfo.Caption := Format('SLIDES DO HINO (%d)  |  2x/Enter: Projetar', [FPres.SlideCount])
    else
      lblSlidesInfo.Caption := Format('SLIDES DO HINO (%d)  |  Clique: Preview  |  2x/Enter: Projetar', [FPres.SlideCount]);
  end;
end;

procedure TFormApresentadorHino.AtualizarCabecalhoEControles;
var
  NumTit, AutStr, OrigStr, FonteAtiva, HintStr: string;
  AtivoIdx, NextIdx: Integer;
begin
  if Trim(FPres.Numero) <> '' then
    NumTit := FPres.Numero + ' - ' + AnsiUpperCase(FPres.Titulo)
  else
    NumTit := AnsiUpperCase(FPres.Titulo);
  lblTituloHino.Caption := 'HINO ' + NumTit;
  lblTituloHino.Hint := 'Apresentador de Hino: ' + NumTit;

  AutStr := Trim(FPres.Autor);
  if AutStr = '' then AutStr := 'Autor Desconhecido';
  if FPres.CarregadoDePPTX then
    OrigStr := 'PPTX Nativo'
  else
    OrigStr := 'Base DB + Background';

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
  AlvoPPT: string;
begin
  AlvoPPT := Trim(FPres.CaminhoPPTXResolvido);
  if AlvoPPT = '' then
    AlvoPPT := Trim(FPres.CaminhoPPTX);
  if (AlvoPPT = '') or (not dmDados.AbrirArquivoPowerPoint(AlvoPPT)) then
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
  BaseIdx, CoroIdx: Integer;
begin
  if FEstaNoAr and (G_ActiveHinoPresenter = Self) then
    BaseIdx := FLiveSlideIdx
  else
    BaseIdx := FSelSlideIdx;

  CoroIdx := FPres.EncontrarProximoCoro(BaseIdx);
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

procedure TFormApresentadorHino.CMDialogKey(var Msg: TCMDialogKey);
var
  DummyShift: TShiftState;
begin
  if not ((ActiveControl is TComboBox) and TComboBox(ActiveControl).DroppedDown) then
  begin
    case Msg.CharCode of
      VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_SPACE, VK_RETURN, VK_PRIOR, VK_NEXT, VK_HOME, VK_END:
        begin
          if ActiveControl is TComboBox then
            FocarParaAtalhos;
          DummyShift := KeyDataToShiftState(Msg.KeyData);
          FormKeyDown(Self, Msg.CharCode, DummyShift);
          if Msg.CharCode = 0 then
          begin
            Msg.Result := 1;
            Exit;
          end;
        end;
    end;
  end;
  inherited;
end;

procedure TFormApresentadorHino.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  NumEstrofe, EstIdx: Integer;
begin
  if (ActiveControl is TComboBox) and TComboBox(ActiveControl).DroppedDown then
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
    VK_RIGHT, VK_DOWN, VK_NEXT, VK_SPACE:
      begin
        Key := 0;
        btnSlideProxClick(Self);
      end;
    VK_LEFT, VK_UP, VK_PRIOR:
      begin
        Key := 0;
        btnSlideAntClick(Self);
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
        Key := 0;
        btnSaltoCoroClick(Self);
      end;
    Ord('1')..Ord('9'):
      begin
        NumEstrofe := Key - Ord('0');
        Key := 0;
        EstIdx := FPres.EncontrarInicioEstrofe(NumEstrofe);
        if EstIdx >= 0 then
          IrParaSlidePorModo(EstIdx, True);
      end;
    VK_NUMPAD1..VK_NUMPAD9:
      begin
        NumEstrofe := Key - VK_NUMPAD0;
        Key := 0;
        EstIdx := FPres.EncontrarInicioEstrofe(NumEstrofe);
        if EstIdx >= 0 then
          IrParaSlidePorModo(EstIdx, True);
      end;
  end;
end;

procedure TFormApresentadorHino.OnTelaoKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  FormKeyDown(Sender, Key, Shift);
end;

initialization

finalization
  FreeAndNil(G_PresentersAbertos);

end.
