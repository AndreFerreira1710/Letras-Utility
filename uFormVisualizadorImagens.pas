unit uFormVisualizadorImagens;

{==============================================================================
  Letras Utility - Modulo Visualizador de Imagens Pro (Opcao 1: FastStone Pro
  Studio + Dock Lateral de Ajuste Inteligente do Telao em Tempo Real).

  Inclui TODOS os 12 Recursos Avancados:
    1. Ponteiro Laser Virtual Suave (Laser Pointer com rastro luminoso ou Shift)
    2. Zoom Cinematografico Animado (Smooth Pan & Zoom interpolado a 60 FPS)
    3. Marca-Texto Fluorescente Translúcido (Highlighter para textos/documentos)
    4. Legenda / Rotulo Instantaneo de Rodape (Lower-Third sobre a Imagem)
    5. Fundo Inteligente Anti-Faixa Preta (Ambient Blur Background 16:9)
    6. Modo Comparacao Lado a Lado no Telao (Split-Screen 2 Imagens)
    7. Pinos Numerados de Explicacao (1, 2, 3... Step Badges)
    8. Colar Imagem Direto da Area de Transferencia (Ctrl+V / PrintScreen)
    9. Ajuste Rapido de Imagem Escura/Antiga (Brilho, Contraste, Nitidez, Rotacao 90)
   10. Bandeja de Favoritos / Fila do Culto (Pin Tray) + Agenda / Materias vMix
   11. Slideshow Automatico com Transicao Suave (Carrossel de Avisos/Eventos)
   12. Salvar / Exportar Imagem Anotada (.BMP/.JPG) e Presets (.luimg)
 ==============================================================================}

interface

uses
  Windows, Messages, MMSystem, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Math, ShellAPI, ShlObj, ActiveX, Clipbrd, Jpeg,
  {$WARN UNIT_PLATFORM OFF}
  FileCtrl,
  {$WARN UNIT_PLATFORM ON}
  IB_Components, IB_Access,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebDialog,
  uVMixContracts, uProjectionManager, uImagemAssociacaoIPC;

type
  TItemImagemGaleria = record
    CaminhoCompleto: string;
    NomeArquivo: string;
    Extensao: string;
    TamanhoBytes: Int64;
    DataModificacao: TDateTime;
    LarguraPx: Integer;
    AlturaPx: Integer;
    TemPresetSalvo: Boolean;
    ThumbBmp: TBitmap;
    ThumbCarregada: Boolean;
  end;

  TPastaItem = record
    Titulo: string;
    Caminho: string;
    EhAtalhoFixo: Boolean;
  end;

  TFavoritoPinItem = record
    CaminhoCompleto: string;
    NomeCurto: string;
    ThumbBmp: TBitmap;
  end;

  TFormVisualizadorImagens = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    // Barra Superior de Comando
    FpnlTopBar: TWebPanel;
    FlblTituloModulo: TWebLabel;
    FlblSubModulo: TWebLabel;
    FbtnAbrirArquivo: TWebButton;
    FbtnColarClipboard: TWebButton;
    FbtnEscolherPasta: TWebButton;
    FbtnSlideshow: TWebButton;
    FbtnEnviarAgenda: TWebButton;
    FbtnEnviarVMix: TWebButton;
    FbtnDefinirPadraoWin: TWebButton;
    FbtnProjetarTelao: TWebButton;
    FbtnFecharTelao: TWebButton;

    // 3 Paineis Principais (Opcao 1 - FastStone Pro Studio + Dock Smart)
    FpnlLeftFolders: TWebPanel;
    FpbFolders: TPaintBox;
    FpnlMetaBox: TWebPanel;
    FpbMetaBox: TPaintBox;

    FpnlCenterGrid: TWebPanel;
    FpnlGridHeader: TWebPanel;
    FlblPastaAtual: TWebLabel;
    FedtFiltroNome: TEdit;
    FbtnFixarPin: TWebButton;
    FbtnCompararSplit: TWebButton;
    FbtnAnteriorImg: TWebButton;
    FbtnProximaImg: TWebButton;
    FpbPinTray: TPaintBox;
    FpbThumbGrid: TPaintBox;

    FpnlRightDock: TWebPanel;
    FpbDockHeader: TPaintBox;
    FpnlDockTools: TWebPanel;
    FpbStageCanvas: TPaintBox;
    FpnlCaptionBar: TWebPanel;
    FlblCaptionPrompt: TWebLabel;
    FedtLegendaRodape: TEdit;
    FbtnAplicarLegenda: TWebButton;
    FbtnLimparLegenda: TWebButton;
    FpnlDockFooter: TWebPanel;
    FpbDockFooter: TPaintBox;

    // Botoes do Dock (3 fileiras compactas para acomodar os 12 recursos)
    FbtnToolCircular: TWebButton;
    FbtnToolSpotlight: TWebButton;
    FbtnToolSeta: TWebButton;
    FbtnToolRetangulo: TWebButton;
    FbtnToolMarcaTexto: TWebButton;
    FbtnToolPinoNum: TWebButton;
    FbtnToolLaser: TWebButton;
    FbtnToolPanZoom: TWebButton;
    FbtnToolLupa: TWebButton;

    FbtnZoomIn: TWebButton;
    FbtnZoomOut: TWebButton;
    FbtnZoomReset: TWebButton;
    FbtnGirar90: TWebButton;
    FbtnFlipH: TWebButton;
    FbtnBrilhoMais: TWebButton;
    FbtnBrilhoMenos: TWebButton;
    FbtnNitidez: TWebButton;
    FbtnAmbientBlur: TWebButton;

    FbtnDesfazerAnot: TWebButton;
    FbtnLimparAnot: TWebButton;
    FbtnSalvarPreset: TWebButton;
    FbtnExportarImg: TWebButton;
    FbtnCongelarTelao: TWebButton;

    // Estado da Galeria, Pastas e Bandeja de Favoritos (Pin Tray)
    FPastaAtual: string;
    FPastas: array of TPastaItem;
    FPastaHoverIdx: Integer;
    FPastaSelIdx: Integer;

    FItens: array of TItemImagemGaleria;
    FIndicesFiltrados: array of Integer;
    FSelVisIdx: Integer;
    FHoverVisIdx: Integer;
    FOnAirVisIdx: Integer;
    FScrollTopLinhas: Integer;
    FColunasGrade: Integer;
    FLinhasVisiveis: Integer;

    FPins: array of TFavoritoPinItem;
    FPinHoverIdx: Integer;

    // Timers (Miniaturas, Animacao Smooth Zoom 60fps e Slideshow Automatico)
    FTmrThumbLoader: TTimer;
    FTmrSmoothZoom: TTimer;
    FTmrSlideshow: TTimer;
    FSlideshowSegundos: Integer;

    // Bitmaps em Alta Resolucao + Mipmaps + Cache Multicapa 60fps
    FImagemRawBmp: TBitmap;
    FImagemProcessadaBmp: TBitmap;
    FMipHDBmp: TBitmap;
    FMipPreviewBmp: TBitmap;
    FSegundaImagemBmp: TBitmap;
    FSegundaMipBmp: TBitmap;
    FStageBufferBmp: TBitmap;
    FTelaoRenderBmp: TBitmap;
    FMetaBufferBmp: TBitmap;
    FRenderCacheStage: TRenderCacheVisualizador;
    FRenderCacheTelao: TRenderCacheVisualizador;
    FImagemVersion: Integer;
    FSegundaVersion: Integer;
    FAppPadraoRegistrado: Boolean;
    FUltimoZoomMetaPct: Integer;
    FStageDirty: Boolean;
    FTelaoDirty: Boolean;
    FStageBufferValido: Boolean;
    FInteracaoRapida: Boolean;
    FQualidadePendente: Boolean;
    FAnimandoZoom: Boolean;
    FRenderEmAndamento: Boolean;
    FHiResTimerAtivo: Boolean;
    FQPFreq: Int64;
    FLastFrameQPC: Int64;
    FLastZoomQPC: Int64;
    FUltimoMovimentoTick: Cardinal;
    FCaminhoImagemAtiva: string;
    FFerramentaAtiva: TTipoFerramentaProjecao;
    FCorDestaqueAtiva: TColor;
    FEspessuraAtiva: Integer;
    FEstadoAjuste: TEstadoAjusteProjecao;
    FImageFitRectStage: TRect;
    FArrastandoStage: Boolean;
    FArrasteStartPt: TPoint;
    FPanStartCenterX: Double;
    FPanStartCenterY: Double;
    FCorSwatchesRects: array[0..4] of TRect;

    procedure DefinirHiResTimer(AAtivo: Boolean);
    procedure MarcarStageSujo(ARepintarAgora: Boolean = False);
    procedure RenderizarStageBuffer(AModoRapido: Boolean);
    procedure PintarStageDireto(AModoRapido: Boolean);
    procedure SincronizarComTelaoRapido(AModoRapido: Boolean);
    procedure SolicitarFrameTempoReal(AModoRapido, AAtualizarTelao: Boolean);
    procedure ProcessarFrameTempoReal;
    procedure ConstruirInterfaceOpcao1;
    procedure MontarListaPastas(const APastaFoco: string);
    procedure CarregarPasta(const ACaminhoPasta: string; const ASelecionarArquivo: string = '');
    procedure AplicarFiltroGrade;
    procedure LimparItensGaleria;
    procedure LimparPinsFavoritos;
    procedure SelecionarItemVisivel(AVisIdx: Integer; AProjetarImediato: Boolean = False);
    function ImagemSelecionadaEstaNoAr: Boolean;
    procedure GarantirItemVisivelNoScroll(AVisIdx: Integer);
    procedure CarregarImagemAtivaEmAltaRes(const ACaminho: string);
    procedure ReprocessarImagemAtiva;
    procedure DefinirAlvoZoom(ANovoZoom, APanX, APanY: Double);
    procedure SincronizarComTelao(AUsarTransicaoSuave: Boolean);
    procedure AtualizarEstadoBotoesFerramentas;
    procedure OnProgramEncerradoExterno(Sender: TObject; ANovoDono: TProgramOwner);
    procedure OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnTimerCarregarThumbs(Sender: TObject);
    procedure OnTimerSmoothZoom(Sender: TObject);
    procedure OnTimerSlideshow(Sender: TObject);

    // Pintura e interacao da Arvore de Pastas + Metadados (Painel Esquerdo)
    procedure pbFoldersPaint(Sender: TObject);
    procedure pbFoldersMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbFoldersMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbMetaBoxPaint(Sender: TObject);

    // Pintura e interacao da Bandeja de Favoritos (Pin Tray) + Grade Central
    procedure pbPinTrayPaint(Sender: TObject);
    procedure pbPinTrayMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbPinTrayMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbThumbGridPaint(Sender: TObject);
    procedure pbThumbGridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbThumbGridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbThumbGridDblClick(Sender: TObject);
    procedure edtFiltroNomeChange(Sender: TObject);

    // Pintura e interacao do Dock Inteligente de Ajuste do Telao (Painel Direito)
    procedure pbDockHeaderPaint(Sender: TObject);
    procedure pbStageCanvasPaint(Sender: TObject);
    procedure pbStageCanvasMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbStageCanvasMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbStageCanvasMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbDockFooterPaint(Sender: TObject);
    procedure pbDockFooterMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

    // Handlers dos Botoes e dos 12 Recursos
    procedure btnAbrirArquivoClick(Sender: TObject);
    procedure btnColarClipboardClick(Sender: TObject);
    procedure btnEscolherPastaClick(Sender: TObject);
    procedure btnSlideshowClick(Sender: TObject);
    procedure btnEnviarAgendaClick(Sender: TObject);
    procedure btnEnviarVMixClick(Sender: TObject);
    procedure btnDefinirPadraoWinClick(Sender: TObject);
    procedure btnProjetarTelaoClick(Sender: TObject);
    procedure btnFecharTelaoClick(Sender: TObject);
    procedure btnFixarPinClick(Sender: TObject);
    procedure btnCompararSplitClick(Sender: TObject);
    procedure btnAnteriorImgClick(Sender: TObject);
    procedure btnProximaImgClick(Sender: TObject);
    procedure btnToolSelectClick(Sender: TObject);
    procedure btnZoomInClick(Sender: TObject);
    procedure btnZoomOutClick(Sender: TObject);
    procedure btnZoomResetClick(Sender: TObject);
    procedure btnGirar90Click(Sender: TObject);
    procedure btnFlipHClick(Sender: TObject);
    procedure btnBrilhoMaisClick(Sender: TObject);
    procedure btnBrilhoMenosClick(Sender: TObject);
    procedure btnNitidezClick(Sender: TObject);
    procedure btnAmbientBlurClick(Sender: TObject);
    procedure btnDesfazerAnotClick(Sender: TObject);
    procedure btnLimparAnotClick(Sender: TObject);
    procedure btnSalvarPresetClick(Sender: TObject);
    procedure btnExportarImgClick(Sender: TObject);
    procedure btnCongelarTelaoClick(Sender: TObject);
    procedure btnAplicarLegendaClick(Sender: TObject);
    procedure btnLimparLegendaClick(Sender: TObject);
    procedure edtLegendaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  protected
    function DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    function DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean; override;
  public
    procedure AbrirImagemExterna(const ACaminhoImagem: string; AProjetarDireto: Boolean = False);
    procedure RemotoProjetarAtual;
    procedure RemotoAplicarLaser(AAtivo: Boolean; ANormX, ANormY: Double);
    procedure RemotoAplicarZoomPan(AZoom, APanX, APanY: Double);
    procedure RemotoDefinirLegenda(const ATexto: string);
    procedure RemotoAlternarAmbientBlur;
    procedure RemotoGirar90;
    procedure RemotoResetarZoom;
    procedure RemotoPararTelao;
  end;

var
  FormVisualizadorImagens: TFormVisualizadorImagens;

implementation

uses
  udmDados, uFormExibicao, uFormAgendaCulto, uFormMaterias, uAbas, uHistoricoCultoService;

{$R *.dfm}

const
  CSIDL_PERSONAL_FOLDER  = $0005;
  CSIDL_DESKTOP_FOLDER   = $0010;
  CSIDL_PICTURES_FOLDER  = $0027;

  CORES_DESTAQUE: array[0..4] of TColor = (
    $005E3FF4, // Rose/Vermelho vibrante (#F43F5E)
    $000B9EF5, // Ambar Ouro (#F59E0B)
    $0081B910, // Verde Esmeralda (#10B981)
    $00F8BD38, // Azul Celeste (#38BDF8)
    $00FFFFFF  // Branco Puro
  );

function FormatarBytesCurto(ABytes: Int64): string;
begin
  if ABytes >= 1024 * 1024 then
    Result := FormatFloat('0.0 MB', ABytes / (1024 * 1024))
  else if ABytes >= 1024 then
    Result := FormatFloat('0 KB', ABytes / 1024)
  else
    Result := IntToStr(ABytes) + ' B';
end;

function ObterPastaEspecialWin(CSIDL: Integer): string;
var
  PIDL: PItemIDList;
  PathBuf: array[0..MAX_PATH] of Char;
begin
  Result := '';
  PIDL := nil;
  if SUCCEEDED(SHGetSpecialFolderLocation(0, CSIDL, PIDL)) and (PIDL <> nil) then
  begin
    if SHGetPathFromIDList(PIDL, PathBuf) then
      Result := IncludeTrailingPathDelimiter(StrPas(PathBuf));
    CoTaskMemFree(PIDL);
  end;
end;

procedure TFormVisualizadorImagens.FormCreate(Sender: TObject);
begin
  DoubleBuffered := True;
  Color := RGB(11, 16, 29);

  FImagemRawBmp := TBitmap.Create;
  FImagemRawBmp.PixelFormat := pf24bit;

  FImagemProcessadaBmp := TBitmap.Create;
  FImagemProcessadaBmp.PixelFormat := pf32bit;

  FMipHDBmp := TBitmap.Create;
  FMipHDBmp.PixelFormat := pf32bit;

  FMipPreviewBmp := TBitmap.Create;
  FMipPreviewBmp.PixelFormat := pf32bit;

  FSegundaImagemBmp := TBitmap.Create;
  FSegundaImagemBmp.PixelFormat := pf24bit;

  FSegundaMipBmp := TBitmap.Create;
  FSegundaMipBmp.PixelFormat := pf32bit;

  FStageBufferBmp := TBitmap.Create;
  FStageBufferBmp.PixelFormat := pf32bit;

  FTelaoRenderBmp := TBitmap.Create;
  FTelaoRenderBmp.PixelFormat := pf32bit;

  FMetaBufferBmp := TBitmap.Create;
  FMetaBufferBmp.PixelFormat := pf24bit;

  FRenderCacheStage := TRenderCacheVisualizador.Create;
  FRenderCacheTelao := TRenderCacheVisualizador.Create;

  FImagemVersion := 1;
  FSegundaVersion := 1;
  FAppPadraoRegistrado := LetrasUtilityEstaRegistradoPadrao;
  FUltimoZoomMetaPct := -1;
  FStageDirty := True;
  FTelaoDirty := False;
  FStageBufferValido := False;
  FInteracaoRapida := False;
  FQualidadePendente := False;
  FAnimandoZoom := False;
  FRenderEmAndamento := False;
  FHiResTimerAtivo := False;
  QueryPerformanceFrequency(FQPFreq);
  FLastFrameQPC := 0;
  FLastZoomQPC := 0;
  FUltimoMovimentoTick := 0;

  FSelVisIdx := -1;
  FHoverVisIdx := -1;
  FOnAirVisIdx := -1;
  FPastaHoverIdx := -1;
  FPastaSelIdx := 0;
  FPinHoverIdx := -1;
  FScrollTopLinhas := 0;
  FColunasGrade := 3;
  FLinhasVisiveis := 3;
  FSlideshowSegundos := 5;

  FFerramentaAtiva := tfCircular;
  FCorDestaqueAtiva := CORES_DESTAQUE[0];
  FEspessuraAtiva := 4;
  InicializarEstadoAjuste(FEstadoAjuste);

  ConstruirInterfaceOpcao1;

  FTmrThumbLoader := TTimer.Create(Self);
  FTmrThumbLoader.Interval := 25;
  FTmrThumbLoader.Enabled := False;
  FTmrThumbLoader.OnTimer := OnTimerCarregarThumbs;

  FTmrSmoothZoom := TTimer.Create(Self);
  FTmrSmoothZoom.Interval := 15; // 60 FPS real com timeBeginPeriod(1)
  FTmrSmoothZoom.Enabled := False;
  FTmrSmoothZoom.OnTimer := OnTimerSmoothZoom;

  FTmrSlideshow := TTimer.Create(Self);
  FTmrSlideshow.Interval := 5000;
  FTmrSlideshow.Enabled := False;
  FTmrSlideshow.OnTimer := OnTimerSlideshow;
end;

procedure TFormVisualizadorImagens.DefinirHiResTimer(AAtivo: Boolean);
begin
  if AAtivo = FHiResTimerAtivo then Exit;
  if AAtivo then
  begin
    timeBeginPeriod(1);
    FHiResTimerAtivo := True;
  end
  else
  begin
    timeEndPeriod(1);
    FHiResTimerAtivo := False;
  end;
end;

procedure TFormVisualizadorImagens.FormDestroy(Sender: TObject);
begin
  DefinirHiResTimer(False);
  if FTmrThumbLoader <> nil then FTmrThumbLoader.Enabled := False;
  if FTmrSmoothZoom <> nil then FTmrSmoothZoom.Enabled := False;
  if FTmrSlideshow <> nil then FTmrSlideshow.Enabled := False;

  if ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self) then
    ProjectionManager.PararProgram(True);

  LimparItensGaleria;
  LimparPinsFavoritos;
  FreeAndNil(FImagemRawBmp);
  FreeAndNil(FImagemProcessadaBmp);
  FreeAndNil(FMipHDBmp);
  FreeAndNil(FMipPreviewBmp);
  FreeAndNil(FSegundaImagemBmp);
  FreeAndNil(FSegundaMipBmp);
  FreeAndNil(FStageBufferBmp);
  FreeAndNil(FTelaoRenderBmp);
  FreeAndNil(FMetaBufferBmp);
  FreeAndNil(FRenderCacheStage);
  FreeAndNil(FRenderCacheTelao);
end;

procedure TFormVisualizadorImagens.ConstruirInterfaceOpcao1;
  function CriarBotao(AParent: TWinControl; const ACaption: string;
    AStyle: TWebButtonStyle; AWidth: Integer; AOnClick: TNotifyEvent;
    ATag: Integer = 0): TWebButton;
  begin
    Result := TWebButton.Create(Self);
    Result.Parent := AParent;
    Result.Width := AWidth;
    Result.Height := 28;
    Result.Caption := ACaption;
    Result.ButtonStyle := AStyle;
    Result.CornerRadius := 7;
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.Tag := ATag;
    Result.OnClick := AOnClick;
  end;
begin
  // 1. Barra Superior
  FpnlTopBar := TWebPanel.Create(Self);
  FpnlTopBar.Parent := Self;
  FpnlTopBar.PanelRole := wprCockpitHeader;
  FpnlTopBar.SetBounds(0, 0, ClientWidth, 50);

  FlblTituloModulo := TWebLabel.Create(Self);
  FlblTituloModulo.Parent := FpnlTopBar;
  FlblTituloModulo.LabelStyle := wlsCustom;
  FlblTituloModulo.Font.Name := 'Segoe UI';
  FlblTituloModulo.Font.Size := 10;
  FlblTituloModulo.Font.Style := [fsBold];
  FlblTituloModulo.Font.Color := clWhite;
  FlblTituloModulo.Caption := 'VISUALIZADOR DE IMAGENS PRO';
  FlblTituloModulo.SetBounds(12, 6, 310, 18);

  FlblSubModulo := TWebLabel.Create(Self);
  FlblSubModulo.Parent := FpnlTopBar;
  FlblSubModulo.LabelStyle := wlsCustom;
  FlblSubModulo.Font.Name := 'Segoe UI';
  FlblSubModulo.Font.Size := 8;
  FlblSubModulo.Font.Color := RGB(147, 197, 253);
  FlblSubModulo.Caption := '12 Recursos Inteligentes: Laser, Zoom 60fps, Marca-Texto, Pinos, Split 2x, Ctrl+V e Slideshow';
  FlblSubModulo.SetBounds(12, 26, 470, 16);

  FbtnAbrirArquivo     := CriarBotao(FpnlTopBar, '+ Abrir...', wbsPrimary, 78, btnAbrirArquivoClick);
  FbtnColarClipboard   := CriarBotao(FpnlTopBar, 'Colar [Ctrl+V]', wbsDarkSlate, 96, btnColarClipboardClick);
  FbtnEscolherPasta    := CriarBotao(FpnlTopBar, 'Pasta...', wbsDarkSlate, 66, btnEscolherPastaClick);
  FbtnSlideshow        := CriarBotao(FpnlTopBar, 'Slideshow', wbsDarkSlate, 82, btnSlideshowClick);
  FbtnEnviarAgenda     := CriarBotao(FpnlTopBar, '+ Agenda', wbsDarkSlate, 74, btnEnviarAgendaClick);
  FbtnEnviarVMix       := CriarBotao(FpnlTopBar, '+ vMix', wbsDarkSlate, 64, btnEnviarVMixClick);
  FbtnDefinirPadraoWin := CriarBotao(FpnlTopBar, 'App Padr'#227'o Win', wbsAmber, 112, btnDefinirPadraoWinClick);
  FbtnProjetarTelao    := CriarBotao(FpnlTopBar, 'Projetar [Enter]', wbsSuccess, 122, btnProjetarTelaoClick);
  FbtnFecharTelao      := CriarBotao(FpnlTopBar, 'Parar [Esc]', wbsDarkDanger, 84, btnFecharTelaoClick);

  // 2. Painel Esquerdo (Arvore de Pastas + Card EXIF/Metadados)
  FpnlLeftFolders := TWebPanel.Create(Self);
  FpnlLeftFolders.Parent := Self;
  FpnlLeftFolders.PanelRole := wprCockpitFooter;

  FpbFolders := TPaintBox.Create(Self);
  FpbFolders.Parent := FpnlLeftFolders;
  FpbFolders.Cursor := crHandPoint;
  FpbFolders.OnPaint := pbFoldersPaint;
  FpbFolders.OnMouseMove := pbFoldersMouseMove;
  FpbFolders.OnMouseDown := pbFoldersMouseDown;

  FpnlMetaBox := TWebPanel.Create(Self);
  FpnlMetaBox.Parent := FpnlLeftFolders;
  FpnlMetaBox.PanelRole := wprCockpitHeader;

  FpbMetaBox := TPaintBox.Create(Self);
  FpbMetaBox.Parent := FpnlMetaBox;
  FpbMetaBox.Align := alClient;
  FpbMetaBox.OnPaint := pbMetaBoxPaint;

  // 3. Painel Central (Bandeja de Favoritos Pin Tray + Grade de Miniaturas)
  FpnlCenterGrid := TWebPanel.Create(Self);
  FpnlCenterGrid.Parent := Self;
  FpnlCenterGrid.PanelRole := wprCockpitFooter;

  FpnlGridHeader := TWebPanel.Create(Self);
  FpnlGridHeader.Parent := FpnlCenterGrid;
  FpnlGridHeader.PanelRole := wprCockpitHeader;
  FpnlGridHeader.Height := 38;

  FlblPastaAtual := TWebLabel.Create(Self);
  FlblPastaAtual.Parent := FpnlGridHeader;
  FlblPastaAtual.LabelStyle := wlsCustom;
  FlblPastaAtual.Font.Name := 'Segoe UI';
  FlblPastaAtual.Font.Size := 8;
  FlblPastaAtual.Font.Style := [fsBold];
  FlblPastaAtual.Font.Color := RGB(191, 219, 254);
  FlblPastaAtual.SetBounds(8, 10, 180, 18);

  FedtFiltroNome := TEdit.Create(Self);
  FedtFiltroNome.Parent := FpnlGridHeader;
  FedtFiltroNome.Color := RGB(15, 23, 42);
  FedtFiltroNome.Font.Name := 'Segoe UI';
  FedtFiltroNome.Font.Size := 8;
  FedtFiltroNome.Font.Color := clWhite;
  FedtFiltroNome.Text := '';
  FedtFiltroNome.Hint := 'Filtrar imagens na pasta por nome...';
  FedtFiltroNome.ShowHint := True;
  FedtFiltroNome.OnChange := edtFiltroNomeChange;

  FbtnFixarPin      := CriarBotao(FpnlGridHeader, '* Fixar Fila', wbsAmber, 82, btnFixarPinClick);
  FbtnCompararSplit := CriarBotao(FpnlGridHeader, 'Comparar 2x', wbsDarkSlate, 86, btnCompararSplitClick);
  FbtnAnteriorImg   := CriarBotao(FpnlGridHeader, '<', wbsDarkSlate, 32, btnAnteriorImgClick);
  FbtnProximaImg    := CriarBotao(FpnlGridHeader, '>', wbsDarkSlate, 32, btnProximaImgClick);

  FpbPinTray := TPaintBox.Create(Self);
  FpbPinTray.Parent := FpnlCenterGrid;
  FpbPinTray.Cursor := crHandPoint;
  FpbPinTray.OnPaint := pbPinTrayPaint;
  FpbPinTray.OnMouseMove := pbPinTrayMouseMove;
  FpbPinTray.OnMouseDown := pbPinTrayMouseDown;

  FpbThumbGrid := TPaintBox.Create(Self);
  FpbThumbGrid.Parent := FpnlCenterGrid;
  FpbThumbGrid.Cursor := crHandPoint;
  FpbThumbGrid.OnPaint := pbThumbGridPaint;
  FpbThumbGrid.OnMouseMove := pbThumbGridMouseMove;
  FpbThumbGrid.OnMouseDown := pbThumbGridMouseDown;
  FpbThumbGrid.OnDblClick := pbThumbGridDblClick;

  // 4. Painel Direito (Dock Inteligente de Ajuste da Projecao com os 12 Recursos)
  FpnlRightDock := TWebPanel.Create(Self);
  FpnlRightDock.Parent := Self;
  FpnlRightDock.PanelRole := wprCockpitFooter;
  FpnlRightDock.DoubleBuffered := True;

  FpbDockHeader := TPaintBox.Create(Self);
  FpbDockHeader.Parent := FpnlRightDock;
  FpbDockHeader.Height := 30;
  FpbDockHeader.OnPaint := pbDockHeaderPaint;

  FpnlDockTools := TWebPanel.Create(Self);
  FpnlDockTools.Parent := FpnlRightDock;
  FpnlDockTools.PanelRole := wprCockpitHeader;
  FpnlDockTools.Height := 96;

  // Linha 1: Ferramentas de Destaque Ao Vivo (Circular, Spotlight, Seta, Quadro, Marca-Texto, Pinos 123, Laser, Pan, Lupa)
  FbtnToolCircular   := CriarBotao(FpnlDockTools, 'Circular', wbsAmber, 62, btnToolSelectClick, Ord(tfCircular));
  FbtnToolSpotlight  := CriarBotao(FpnlDockTools, 'Spotlight', wbsDarkSlate, 64, btnToolSelectClick, Ord(tfSpotlight));
  FbtnToolSeta       := CriarBotao(FpnlDockTools, 'Seta', wbsDarkSlate, 46, btnToolSelectClick, Ord(tfSeta));
  FbtnToolRetangulo  := CriarBotao(FpnlDockTools, 'Quadro', wbsDarkSlate, 54, btnToolSelectClick, Ord(tfRetangulo));
  FbtnToolMarcaTexto := CriarBotao(FpnlDockTools, 'Grifar', wbsDarkSlate, 52, btnToolSelectClick, Ord(tfMarcaTexto));
  FbtnToolPinoNum    := CriarBotao(FpnlDockTools, 'Pino 123', wbsDarkSlate, 62, btnToolSelectClick, Ord(tfPinoNumero));
  FbtnToolLaser      := CriarBotao(FpnlDockTools, 'Laser', wbsDarkSlate, 48, btnToolSelectClick, Ord(tfLaser));
  FbtnToolPanZoom    := CriarBotao(FpnlDockTools, 'Mover', wbsDarkSlate, 50, btnToolSelectClick, Ord(tfPanZoom));
  FbtnToolLupa       := CriarBotao(FpnlDockTools, 'Lupa', wbsDarkSlate, 46, btnToolSelectClick, Ord(tfLupa));

  // Linha 2: Zoom Cinematografico, Rotacao 90, Espelhar, Brilho +/-, Nitidez (Sharpen) e Ambient Blur
  FbtnZoomIn         := CriarBotao(FpnlDockTools, 'Zoom +', wbsPrimary, 56, btnZoomInClick);
  FbtnZoomOut        := CriarBotao(FpnlDockTools, 'Zoom -', wbsDarkSlate, 56, btnZoomOutClick);
  FbtnZoomReset      := CriarBotao(FpnlDockTools, '100%', wbsDarkSlate, 46, btnZoomResetClick);
  FbtnGirar90        := CriarBotao(FpnlDockTools, 'Girar 90', wbsDarkSlate, 60, btnGirar90Click);
  FbtnFlipH          := CriarBotao(FpnlDockTools, 'Espelhar', wbsDarkSlate, 58, btnFlipHClick);
  FbtnBrilhoMais     := CriarBotao(FpnlDockTools, 'Luz +', wbsDarkSlate, 48, btnBrilhoMaisClick);
  FbtnBrilhoMenos    := CriarBotao(FpnlDockTools, 'Luz -', wbsDarkSlate, 48, btnBrilhoMenosClick);
  FbtnNitidez        := CriarBotao(FpnlDockTools, 'Nitidez', wbsDarkSlate, 56, btnNitidezClick);
  FbtnAmbientBlur    := CriarBotao(FpnlDockTools, 'Fundo Blur', wbsPrimary, 70, btnAmbientBlurClick);

  // Linha 3: Edicao, Salvar Preset (.luimg), Exportar Imagem Anotada e Congelar Telao
  FbtnDesfazerAnot   := CriarBotao(FpnlDockTools, 'Desfazer', wbsDarkSlate, 62, btnDesfazerAnotClick);
  FbtnLimparAnot     := CriarBotao(FpnlDockTools, 'Limpar Tudo', wbsDarkDanger, 78, btnLimparAnotClick);
  FbtnSalvarPreset   := CriarBotao(FpnlDockTools, 'Salvar Preset', wbsDarkSlate, 86, btnSalvarPresetClick);
  FbtnExportarImg    := CriarBotao(FpnlDockTools, 'Exportar JPG', wbsDarkSlate, 84, btnExportarImgClick);
  FbtnCongelarTelao  := CriarBotao(FpnlDockTools, 'Congelar Tel'#227'o', wbsDarkSlate, 96, btnCongelarTelaoClick);

  FpbStageCanvas := TPaintBox.Create(Self);
  FpbStageCanvas.Parent := FpnlRightDock;
  FpbStageCanvas.Cursor := crCross;
  FpbStageCanvas.OnPaint := pbStageCanvasPaint;
  FpbStageCanvas.OnMouseDown := pbStageCanvasMouseDown;
  FpbStageCanvas.OnMouseMove := pbStageCanvasMouseMove;
  FpbStageCanvas.OnMouseUp := pbStageCanvasMouseUp;

  // Barra de Legenda Instantanea (Lower-Third sobre a Foto - Recurso 4)
  FpnlCaptionBar := TWebPanel.Create(Self);
  FpnlCaptionBar.Parent := FpnlRightDock;
  FpnlCaptionBar.PanelRole := wprCockpitHeader;
  FpnlCaptionBar.Height := 34;

  FlblCaptionPrompt := TWebLabel.Create(Self);
  FlblCaptionPrompt.Parent := FpnlCaptionBar;
  FlblCaptionPrompt.LabelStyle := wlsCustom;
  FlblCaptionPrompt.Font.Name := 'Segoe UI';
  FlblCaptionPrompt.Font.Size := 8;
  FlblCaptionPrompt.Font.Style := [fsBold];
  FlblCaptionPrompt.Font.Color := RGB(251, 191, 36);
  FlblCaptionPrompt.Caption := 'LEGENDA TEL'#195'O:';
  FlblCaptionPrompt.SetBounds(8, 9, 96, 16);

  FedtLegendaRodape := TEdit.Create(Self);
  FedtLegendaRodape.Parent := FpnlCaptionBar;
  FedtLegendaRodape.Color := RGB(15, 23, 42);
  FedtLegendaRodape.Font.Name := 'Segoe UI';
  FedtLegendaRodape.Font.Size := 8;
  FedtLegendaRodape.Font.Color := clWhite;
  FedtLegendaRodape.Hint := 'Digite um titulo ou legenda (use | para sublegenda) e pressione Enter';
  FedtLegendaRodape.ShowHint := True;
  FedtLegendaRodape.OnKeyDown := edtLegendaKeyDown;

  FbtnAplicarLegenda := CriarBotao(FpnlCaptionBar, 'Exibir Tarja', wbsPrimary, 78, btnAplicarLegendaClick);
  FbtnLimparLegenda  := CriarBotao(FpnlCaptionBar, 'Ocultar', wbsDarkSlate, 58, btnLimparLegendaClick);

  FpnlDockFooter := TWebPanel.Create(Self);
  FpnlDockFooter.Parent := FpnlRightDock;
  FpnlDockFooter.PanelRole := wprCockpitHeader;
  FpnlDockFooter.Height := 46;

  FpbDockFooter := TPaintBox.Create(Self);
  FpbDockFooter.Parent := FpnlDockFooter;
  FpbDockFooter.Align := alClient;
  FpbDockFooter.Cursor := crHandPoint;
  FpbDockFooter.OnPaint := pbDockFooterPaint;
  FpbDockFooter.OnMouseDown := pbDockFooterMouseDown;

  AtualizarEstadoBotoesFerramentas;
end;

procedure TFormVisualizadorImagens.FormShow(Sender: TObject);
var
  PastaInicial, PastaPics, PastaApp: string;
begin
  FAppPadraoRegistrado := LetrasUtilityEstaRegistradoPadrao;
  FormResize(Self);
  if (FPastaAtual = '') and (Length(FItens) = 0) then
  begin
    PastaApp := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
    PastaPics := ObterPastaEspecialWin(CSIDL_PICTURES_FOLDER);
    if (PastaPics <> '') and DirectoryExists(PastaPics) then
      PastaInicial := PastaPics
    else
      PastaInicial := PastaApp;
    CarregarPasta(PastaInicial, '');
  end;
end;

procedure TFormVisualizadorImagens.FormResize(Sender: TObject);
var
  W, H, TopH, BodyH, LeftW, RightW, CenterW, Pad, PinTrayH: Integer;
  X, Row1Y, Row2Y, Row3Y: Integer;
begin
  W := ClientWidth;
  H := ClientHeight;
  if (W < 300) or (H < 240) then Exit;

  TopH := 50;
  FpnlTopBar.SetBounds(0, 0, W, TopH);

  // Posiciona botoes da TopBar da direita para a esquerda
  X := W - 8;
  FbtnFecharTelao.SetBounds(X - FbtnFecharTelao.Width, 11, FbtnFecharTelao.Width, 28);
  Dec(X, FbtnFecharTelao.Width + 5);

  FbtnProjetarTelao.SetBounds(X - FbtnProjetarTelao.Width, 11, FbtnProjetarTelao.Width, 28);
  Dec(X, FbtnProjetarTelao.Width + 6);

  FbtnDefinirPadraoWin.SetBounds(X - FbtnDefinirPadraoWin.Width, 11, FbtnDefinirPadraoWin.Width, 28);
  Dec(X, FbtnDefinirPadraoWin.Width + 5);

  FbtnEnviarVMix.SetBounds(X - FbtnEnviarVMix.Width, 11, FbtnEnviarVMix.Width, 28);
  Dec(X, FbtnEnviarVMix.Width + 5);

  FbtnEnviarAgenda.SetBounds(X - FbtnEnviarAgenda.Width, 11, FbtnEnviarAgenda.Width, 28);
  Dec(X, FbtnEnviarAgenda.Width + 5);

  FbtnSlideshow.SetBounds(X - FbtnSlideshow.Width, 11, FbtnSlideshow.Width, 28);
  Dec(X, FbtnSlideshow.Width + 5);

  FbtnEscolherPasta.SetBounds(X - FbtnEscolherPasta.Width, 11, FbtnEscolherPasta.Width, 28);
  Dec(X, FbtnEscolherPasta.Width + 5);

  FbtnColarClipboard.SetBounds(X - FbtnColarClipboard.Width, 11, FbtnColarClipboard.Width, 28);
  Dec(X, FbtnColarClipboard.Width + 5);

  FbtnAbrirArquivo.SetBounds(X - FbtnAbrirArquivo.Width, 11, FbtnAbrirArquivo.Width, 28);

  // Calcula larguras dos 3 Paineis (Opcao 1: FastStone 3-Panel Studio)
  BodyH := H - TopH;
  LeftW := Max(210, Round(W * 0.17));
  if LeftW > 255 then LeftW := 255;

  RightW := Max(500, Round(W * 0.42));
  if RightW > 650 then RightW := 650;

  CenterW := W - LeftW - RightW;
  if CenterW < 310 then
  begin
    CenterW := 310;
    RightW := Max(420, W - LeftW - CenterW);
  end;

  // Painel Esquerdo
  FpnlLeftFolders.SetBounds(0, TopH, LeftW, BodyH);
  FpnlMetaBox.SetBounds(6, BodyH - 196, LeftW - 12, 190);
  FpbFolders.SetBounds(6, 6, LeftW - 12, FpnlMetaBox.Top - 12);

  // Painel Central (Header + Pin Tray + Grade)
  FpnlCenterGrid.SetBounds(LeftW, TopH, CenterW, BodyH);
  FpnlGridHeader.SetBounds(0, 0, CenterW, 38);

  X := CenterW - 6;
  FbtnProximaImg.SetBounds(X - 32, 5, 32, 28);   Dec(X, 35);
  FbtnAnteriorImg.SetBounds(X - 32, 5, 32, 28);  Dec(X, 37);
  FbtnCompararSplit.SetBounds(X - 86, 5, 86, 28); Dec(X, 90);
  FbtnFixarPin.SetBounds(X - 80, 5, 80, 28);     Dec(X, 85);

  FedtFiltroNome.SetBounds(Max(110, X - 130), 8, 126, 22);
  FlblPastaAtual.SetBounds(8, 10, Max(70, FedtFiltroNome.Left - 14), 18);

  PinTrayH := 56;
  FpbPinTray.SetBounds(6, 42, CenterW - 12, PinTrayH);
  FpbThumbGrid.SetBounds(6, 42 + PinTrayH + 4, CenterW - 12, BodyH - (42 + PinTrayH + 10));

  // Painel Direito (Dock de Ajuste Inteligente)
  FpnlRightDock.SetBounds(LeftW + CenterW, TopH, RightW, BodyH);
  FpbDockHeader.SetBounds(0, 0, RightW, 30);
  FpnlDockTools.SetBounds(0, 30, RightW, 96);

  Pad := 5;
  Row1Y := 4;
  X := Pad;
  FbtnToolCircular.SetBounds(X, Row1Y, 58, 26);   Inc(X, 61);
  FbtnToolSpotlight.SetBounds(X, Row1Y, 62, 26);  Inc(X, 65);
  FbtnToolSeta.SetBounds(X, Row1Y, 44, 26);       Inc(X, 47);
  FbtnToolRetangulo.SetBounds(X, Row1Y, 52, 26);  Inc(X, 55);
  FbtnToolMarcaTexto.SetBounds(X, Row1Y, 50, 26); Inc(X, 53);
  FbtnToolPinoNum.SetBounds(X, Row1Y, 60, 26);    Inc(X, 63);
  FbtnToolLaser.SetBounds(X, Row1Y, 46, 26);      Inc(X, 49);
  FbtnToolPanZoom.SetBounds(X, Row1Y, 50, 26);    Inc(X, 53);
  FbtnToolLupa.SetBounds(X, Row1Y, 46, 26);

  Row2Y := 34;
  X := Pad;
  FbtnZoomIn.SetBounds(X, Row2Y, 54, 26);         Inc(X, 57);
  FbtnZoomOut.SetBounds(X, Row2Y, 54, 26);        Inc(X, 57);
  FbtnZoomReset.SetBounds(X, Row2Y, 44, 26);      Inc(X, 47);
  FbtnGirar90.SetBounds(X, Row2Y, 58, 26);        Inc(X, 61);
  FbtnFlipH.SetBounds(X, Row2Y, 58, 26);          Inc(X, 61);
  FbtnBrilhoMais.SetBounds(X, Row2Y, 46, 26);     Inc(X, 49);
  FbtnBrilhoMenos.SetBounds(X, Row2Y, 46, 26);    Inc(X, 49);
  FbtnNitidez.SetBounds(X, Row2Y, 54, 26);        Inc(X, 57);
  FbtnAmbientBlur.SetBounds(X, Row2Y, 68, 26);

  Row3Y := 64;
  X := Pad;
  FbtnDesfazerAnot.SetBounds(X, Row3Y, 64, 26);   Inc(X, 68);
  FbtnLimparAnot.SetBounds(X, Row3Y, 78, 26);     Inc(X, 82);
  FbtnSalvarPreset.SetBounds(X, Row3Y, 86, 26);   Inc(X, 90);
  FbtnExportarImg.SetBounds(X, Row3Y, 84, 26);    Inc(X, 88);
  FbtnCongelarTelao.SetBounds(X, Row3Y, 96, 26);

  FpnlDockFooter.SetBounds(0, BodyH - 46, RightW, 46);
  FpnlCaptionBar.SetBounds(0, FpnlDockFooter.Top - 34, RightW, 34);
  FbtnLimparLegenda.SetBounds(RightW - 62, 4, 56, 26);
  FbtnAplicarLegenda.SetBounds(FbtnLimparLegenda.Left - 82, 4, 78, 26);
  FedtLegendaRodape.SetBounds(106, 6, Max(80, FbtnAplicarLegenda.Left - 112), 22);

  FpbStageCanvas.SetBounds(8, 130, RightW - 16, FpnlCaptionBar.Top - 134);
  FStageDirty := True;
  FStageBufferValido := False;

  FpbFolders.Invalidate;
  FpbMetaBox.Invalidate;
  FpbPinTray.Invalidate;
  FpbThumbGrid.Invalidate;
  FpbDockHeader.Invalidate;
  FpbStageCanvas.Invalidate;
  FpbDockFooter.Invalidate;
end;

procedure TFormVisualizadorImagens.MontarListaPastas(const APastaFoco: string);
var
  SR: TSearchRec;
  DirBase, PaiDir, SubDir: string;

  procedure AddItem(const ATitulo, ACaminho: string; AFixo: Boolean);
  var
    N: Integer;
  begin
    if (ACaminho = '') or (not DirectoryExists(ACaminho)) then Exit;
    N := Length(FPastas);
    SetLength(FPastas, N + 1);
    FPastas[N].Titulo := ATitulo;
    FPastas[N].Caminho := IncludeTrailingPathDelimiter(ACaminho);
    FPastas[N].EhAtalhoFixo := AFixo;
  end;
begin
  SetLength(FPastas, 0);
  AddItem('Minhas Imagens (Windows)', ObterPastaEspecialWin(CSIDL_PICTURES_FOLDER), True);
  AddItem('Area de Trabalho (Desktop)', ObterPastaEspecialWin(CSIDL_DESKTOP_FOLDER), True);
  AddItem('Documentos', ObterPastaEspecialWin(CSIDL_PERSONAL_FOLDER), True);
  AddItem('Pasta do Letras Utility', ExtractFilePath(ParamStr(0)), True);

  DirBase := IncludeTrailingPathDelimiter(APastaFoco);
  if DirectoryExists(DirBase) then
  begin
    PaiDir := ExpandFileName(DirBase + '..');
    if (PaiDir <> '') and (not SameText(IncludeTrailingPathDelimiter(PaiDir), DirBase)) and
       DirectoryExists(PaiDir) then
      AddItem('.. (Subir Pasta Acima)', PaiDir, False);

    AddItem('[Pasta Atual] ' + ExtractFileName(ExcludeTrailingPathDelimiter(DirBase)), DirBase, False);
    FPastaSelIdx := High(FPastas);

    if FindFirst(DirBase + '*.*', faDirectory, SR) = 0 then
    begin
      try
        repeat
          if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') then
          begin
            SubDir := DirBase + SR.Name;
            AddItem('   ' + SR.Name, SubDir, False);
          end;
        until FindNext(SR) <> 0;
      finally
        SysUtils.FindClose(SR);
      end;
    end;
  end;
  FpbFolders.Invalidate;
end;

procedure TFormVisualizadorImagens.LimparItensGaleria;
var
  I: Integer;
begin
  for I := 0 to High(FItens) do
    if FItens[I].ThumbBmp <> nil then
      FreeAndNil(FItens[I].ThumbBmp);
  SetLength(FItens, 0);
  SetLength(FIndicesFiltrados, 0);
  FSelVisIdx := -1;
  FHoverVisIdx := -1;
  FOnAirVisIdx := -1;
end;

procedure TFormVisualizadorImagens.LimparPinsFavoritos;
var
  I: Integer;
begin
  for I := 0 to High(FPins) do
    if FPins[I].ThumbBmp <> nil then
      FreeAndNil(FPins[I].ThumbBmp);
  SetLength(FPins, 0);
end;

procedure TFormVisualizadorImagens.CarregarPasta(const ACaminhoPasta: string;
  const ASelecionarArquivo: string);
var
  SR: TSearchRec;
  DirNorm, FullFile: string;
  N, I, TargetVis: Integer;
begin
  if (ACaminhoPasta = '') or (not DirectoryExists(ACaminhoPasta)) then Exit;
  DirNorm := IncludeTrailingPathDelimiter(ACaminhoPasta);
  FPastaAtual := DirNorm;

  FTmrThumbLoader.Enabled := False;
  LimparItensGaleria;
  MontarListaPastas(DirNorm);

  if FindFirst(DirNorm + '*.*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) = 0) and (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          FullFile := DirNorm + SR.Name;
          if EhExtensaoImagemSuportada(FullFile) then
          begin
            N := Length(FItens);
            SetLength(FItens, N + 1);
            FItens[N].CaminhoCompleto := FullFile;
            FItens[N].NomeArquivo := SR.Name;
            FItens[N].Extensao := UpperCase(Copy(ExtractFileExt(SR.Name), 2, 10));
            {$WARN SYMBOL_PLATFORM OFF}
            FItens[N].TamanhoBytes := (Int64(SR.FindData.nFileSizeHigh) shl 32) or SR.FindData.nFileSizeLow;
            {$WARN SYMBOL_PLATFORM ON}
            try
              FItens[N].DataModificacao := FileDateToDateTime(SR.Time);
            except
              FItens[N].DataModificacao := Now;
            end;
            FItens[N].LarguraPx := 0;
            FItens[N].AlturaPx := 0;
            FItens[N].TemPresetSalvo := FileExists(CaminhoPresetParaImagem(FullFile));
            FItens[N].ThumbBmp := nil;
            FItens[N].ThumbCarregada := False;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      SysUtils.FindClose(SR);
    end;
  end;

  AplicarFiltroGrade;

  FlblPastaAtual.Caption := Format('%s (%d)', [ExtractFileName(ExcludeTrailingPathDelimiter(DirNorm)), Length(FIndicesFiltrados)]);
  FlblPastaAtual.Hint := DirNorm;

  TargetVis := 0;
  if ASelecionarArquivo <> '' then
  begin
    for I := 0 to High(FIndicesFiltrados) do
      if SameText(FItens[FIndicesFiltrados[I]].CaminhoCompleto, ASelecionarArquivo) or
         SameText(FItens[FIndicesFiltrados[I]].NomeArquivo, ExtractFileName(ASelecionarArquivo)) then
      begin
        TargetVis := I;
        Break;
      end;
  end;

  if Length(FIndicesFiltrados) > 0 then
    SelecionarItemVisivel(TargetVis, False)
  else
  begin
    FCaminhoImagemAtiva := '';
    FImagemRawBmp.Width := 0;
    FImagemRawBmp.Height := 0;
    FImagemProcessadaBmp.Width := 0;
    FImagemProcessadaBmp.Height := 0;
    FMipHDBmp.Width := 0;
    FMipHDBmp.Height := 0;
    FMipPreviewBmp.Width := 0;
    FMipPreviewBmp.Height := 0;
    Inc(FImagemVersion);
    FRenderCacheStage.Invalidar;
    FRenderCacheTelao.Invalidar;
    FStageBufferValido := False;
    MarcarStageSujo(True);
    FpbMetaBox.Invalidate;
  end;

  FTmrThumbLoader.Enabled := Length(FItens) > 0;
end;

procedure TFormVisualizadorImagens.AplicarFiltroGrade;
var
  Filtro: string;
  I, N: Integer;
begin
  Filtro := UpperCase(Trim(FedtFiltroNome.Text));
  SetLength(FIndicesFiltrados, 0);
  for I := 0 to High(FItens) do
  begin
    if (Filtro = '') or (Pos(Filtro, UpperCase(FItens[I].NomeArquivo)) > 0) then
    begin
      N := Length(FIndicesFiltrados);
      SetLength(FIndicesFiltrados, N + 1);
      FIndicesFiltrados[N] := I;
    end;
  end;
  FScrollTopLinhas := 0;
  if Length(FIndicesFiltrados) > 0 then
    FSelVisIdx := 0
  else
    FSelVisIdx := -1;
  FpbThumbGrid.Invalidate;
end;

procedure TFormVisualizadorImagens.OnTimerCarregarThumbs(Sender: TObject);
var
  I, RealIdx: Integer;
  FullBmp, Thumb: TBitmap;
  Scale: Double;
  TW, TH, OffX, OffY: Integer;
begin
  for I := 0 to High(FIndicesFiltrados) do
  begin
    RealIdx := FIndicesFiltrados[I];
    if not FItens[RealIdx].ThumbCarregada then
    begin
      FItens[RealIdx].ThumbCarregada := True;
      FullBmp := TBitmap.Create;
      try
        if CarregarImagemMultiFormato(FItens[RealIdx].CaminhoCompleto, FullBmp) and
           (FullBmp.Width > 0) and (FullBmp.Height > 0) then
        begin
          FItens[RealIdx].LarguraPx := FullBmp.Width;
          FItens[RealIdx].AlturaPx := FullBmp.Height;

          Thumb := TBitmap.Create;
          Thumb.PixelFormat := pf24bit;
          Thumb.Width := 160;
          Thumb.Height := 100;
          Thumb.Canvas.Brush.Color := RGB(9, 13, 24);
          Thumb.Canvas.FillRect(Rect(0, 0, 160, 100));

          Scale := Min(160 / FullBmp.Width, 100 / FullBmp.Height);
          TW := Max(1, Round(FullBmp.Width * Scale));
          TH := Max(1, Round(FullBmp.Height * Scale));
          OffX := (160 - TW) div 2;
          OffY := (100 - TH) div 2;

          SetStretchBltMode(Thumb.Canvas.Handle, HALFTONE);
          SetBrushOrgEx(Thumb.Canvas.Handle, 0, 0, nil);
          StretchBlt(
            Thumb.Canvas.Handle, OffX, OffY, TW, TH,
            FullBmp.Canvas.Handle, 0, 0, FullBmp.Width, FullBmp.Height, SRCCOPY
          );
          FItens[RealIdx].ThumbBmp := Thumb;
        end;
      finally
        FullBmp.Free;
      end;

      FpbThumbGrid.Invalidate;
      if I = FSelVisIdx then
        FpbMetaBox.Invalidate;
      Exit;
    end;
  end;

  FTmrThumbLoader.Enabled := False;
end;

procedure TFormVisualizadorImagens.GarantirItemVisivelNoScroll(AVisIdx: Integer);
var
  LinhaItem, TotalLinhas: Integer;
begin
  if (AVisIdx < 0) or (FColunasGrade <= 0) then Exit;
  LinhaItem := AVisIdx div FColunasGrade;
  if LinhaItem < FScrollTopLinhas then
    FScrollTopLinhas := LinhaItem
  else if LinhaItem >= FScrollTopLinhas + FLinhasVisiveis then
    FScrollTopLinhas := Max(0, LinhaItem - FLinhasVisiveis + 1);

  TotalLinhas := (Length(FIndicesFiltrados) + FColunasGrade - 1) div FColunasGrade;
  if FScrollTopLinhas > Max(0, TotalLinhas - 1) then
    FScrollTopLinhas := Max(0, TotalLinhas - 1);
end;

procedure TFormVisualizadorImagens.ReprocessarImagemAtiva;
begin
  if (FImagemRawBmp = nil) or (FImagemRawBmp.Width <= 0) then
  begin
    FImagemProcessadaBmp.Width := 0;
    FImagemProcessadaBmp.Height := 0;
    FMipHDBmp.Width := 0;
    FMipHDBmp.Height := 0;
    FMipPreviewBmp.Width := 0;
    FMipPreviewBmp.Height := 0;
    Inc(FImagemVersion);
    FRenderCacheStage.Invalidar;
    FRenderCacheTelao.Invalidar;
    FStageBufferValido := False;
    FStageDirty := True;
    Exit;
  end;

  AplicarTransformacoesImagem(
    FImagemRawBmp, FImagemProcessadaBmp,
    FEstadoAjuste.RotacaoGraus,
    FEstadoAjuste.BrilhoDelta,
    FEstadoAjuste.ContrasteDelta,
    FEstadoAjuste.NitidezAtiva
  );

  GerarMipmapReduzido(FImagemProcessadaBmp, FMipHDBmp, 1920);
  GerarMipmapReduzido(FImagemProcessadaBmp, FMipPreviewBmp, 960);
  Inc(FImagemVersion);
  FRenderCacheStage.Invalidar;
  FRenderCacheTelao.Invalidar;
  FStageBufferValido := False;
  FStageDirty := True;
end;

procedure TFormVisualizadorImagens.CarregarImagemAtivaEmAltaRes(const ACaminho: string);
var
  ManterSplit: Boolean;
  SegPath: string;
begin
  ManterSplit := FEstadoAjuste.ComparacaoSplitAtiva;
  SegPath := FEstadoAjuste.CaminhoSegundaImagem;

  FCaminhoImagemAtiva := ACaminho;
  InicializarEstadoAjuste(FEstadoAjuste);

  // Recurso 12: Se existir um preset .luimg salvo para esta imagem, carrega automaticamente!
  CarregarPresetMarcacoesImagem(ACaminho, FEstadoAjuste);

  if ManterSplit and (SegPath <> '') then
  begin
    FEstadoAjuste.ComparacaoSplitAtiva := True;
    FEstadoAjuste.CaminhoSegundaImagem := SegPath;
  end;

  if FEstadoAjuste.SublegendaRodape <> '' then
    FedtLegendaRodape.Text := FEstadoAjuste.LegendaRodape + ' | ' + FEstadoAjuste.SublegendaRodape
  else
    FedtLegendaRodape.Text := FEstadoAjuste.LegendaRodape;

  if not CarregarImagemMultiFormato(ACaminho, FImagemRawBmp) then
  begin
    FImagemRawBmp.Width := 0;
    FImagemRawBmp.Height := 0;
  end;

  ReprocessarImagemAtiva;
  AtualizarEstadoBotoesFerramentas;
  FpbStageCanvas.Invalidate;
  FpbDockHeader.Invalidate;
  FpbDockFooter.Invalidate;
  FpbMetaBox.Invalidate;
end;

procedure TFormVisualizadorImagens.SelecionarItemVisivel(AVisIdx: Integer; AProjetarImediato: Boolean);
var
  RealIdx: Integer;
begin
  if (AVisIdx < 0) or (AVisIdx > High(FIndicesFiltrados)) then Exit;
  FSelVisIdx := AVisIdx;
  GarantirItemVisivelNoScroll(AVisIdx);
  RealIdx := FIndicesFiltrados[AVisIdx];

  CarregarImagemAtivaEmAltaRes(FItens[RealIdx].CaminhoCompleto);
  if (FItens[RealIdx].LarguraPx = 0) and (FImagemRawBmp.Width > 0) then
  begin
    FItens[RealIdx].LarguraPx := FImagemRawBmp.Width;
    FItens[RealIdx].AlturaPx := FImagemRawBmp.Height;
  end;

  FpbThumbGrid.Invalidate;
  FpbMetaBox.Invalidate;

  if AProjetarImediato then
  begin
    FOnAirVisIdx := AVisIdx;
    SincronizarComTelao(True);
    FpbThumbGrid.Invalidate;
  end;
end;

function TFormVisualizadorImagens.ImagemSelecionadaEstaNoAr: Boolean;
begin
  Result := ProjectionManagerAtivo and
            ProjectionManager.EstaNoArComo(poImagem, Self) and
            (FSelVisIdx >= 0) and
            (FSelVisIdx = FOnAirVisIdx);
end;

procedure TFormVisualizadorImagens.MarcarStageSujo(ARepintarAgora: Boolean);
begin
  FStageDirty := True;
  if ARepintarAgora and (FpbStageCanvas <> nil) then
    FpbStageCanvas.Invalidate;
end;

procedure TFormVisualizadorImagens.RenderizarStageBuffer(AModoRapido: Boolean);
var
  W, H: Integer;
  C: TCanvas;
  BadgeTxt: string;
begin
  W := FpbStageCanvas.ClientWidth;
  H := FpbStageCanvas.ClientHeight;
  if (W < 20) or (H < 20) then Exit;

  RenderizarQuadroComCache(
    FImagemProcessadaBmp, FMipHDBmp, FMipPreviewBmp,
    FSegundaImagemBmp, FSegundaMipBmp, FStageBufferBmp,
    FImagemVersion, FSegundaVersion, FEstadoAjuste,
    W, H, AModoRapido, FRenderCacheStage, FImageFitRectStage
  );

  C := FStageBufferBmp.Canvas;
  C.Brush.Style := bsClear;
  C.Pen.Style := psSolid;
  C.Pen.Width := 1;
  C.Pen.Color := RGB(38, 53, 84);
  C.Rectangle(0, 0, W, H);

  if FImagemProcessadaBmp.Width > 0 then
  begin
    if FEstadoAjuste.ComparacaoSplitAtiva then
      BadgeTxt := Format('SPLIT 2X  |  ZOOM: %d%%', [Round(FEstadoAjuste.ZoomFactor * 100)])
    else
      BadgeTxt := Format('ZOOM: %d%%', [Round(FEstadoAjuste.ZoomFactor * 100)]);

    DrawSmoothRoundRectGdip(C, Rect(10, 10, 26 + C.TextWidth(BadgeTxt), 32), 6,
      RGB(15, 23, 42), RGB(59, 130, 246), 1);
    C.Font.Name := 'Segoe UI';
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(147, 197, 253);
    C.Brush.Style := bsClear;
    C.TextOut(18, 14, BadgeTxt);
  end;

  FStageBufferValido := True;
  FStageDirty := False;
end;

procedure TFormVisualizadorImagens.PintarStageDireto(AModoRapido: Boolean);
var
  W, H: Integer;
begin
  if (FpbStageCanvas = nil) or (not FpbStageCanvas.Visible) or
     (FpnlRightDock = nil) or (not FpnlRightDock.HandleAllocated) then
    Exit;

  RenderizarStageBuffer(AModoRapido);
  W := FStageBufferBmp.Width;
  H := FStageBufferBmp.Height;
  if (W > 0) and (H > 0) then
    BitBlt(FpbStageCanvas.Canvas.Handle, 0, 0, W, H,
      FStageBufferBmp.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TFormVisualizadorImagens.SincronizarComTelaoRapido(AModoRapido: Boolean);
var
  AlvoW, AlvoH: Integer;
  DummyFit: TRect;
begin
  if (FImagemProcessadaBmp = nil) or (FImagemProcessadaBmp.Width <= 0) then Exit;
  if FEstadoAjuste.CongelarTelao then Exit;
  if (FormExibicao = nil) or (not ProjectionManagerAtivo) or
     (not ProjectionManager.EstaNoArComo(poImagem, Self)) then
    Exit;

  AlvoW := Max(640, FormExibicao.MonitorWidth);
  AlvoH := Max(360, FormExibicao.MonitorHeight);

  RenderizarQuadroComCache(
    FImagemProcessadaBmp, FMipHDBmp, FMipPreviewBmp,
    FSegundaImagemBmp, FSegundaMipBmp, FTelaoRenderBmp,
    FImagemVersion, FSegundaVersion, FEstadoAjuste,
    AlvoW, AlvoH, AModoRapido, FRenderCacheTelao, DummyFit
  );

  FormExibicao.AtualizarFrameBitmapRapido(FTelaoRenderBmp);
end;

procedure TFormVisualizadorImagens.SolicitarFrameTempoReal(AModoRapido, AAtualizarTelao: Boolean);
var
  NowQPC: Int64;
  ElapsedSec: Double;
begin
  FStageDirty := True;
  if AAtualizarTelao then
    FTelaoDirty := True;
  if AModoRapido then
  begin
    FInteracaoRapida := True;
    FQualidadePendente := True;
  end;
  FUltimoMovimentoTick := GetTickCount;

  DefinirHiResTimer(True);
  FTmrSmoothZoom.Enabled := True;

  if (FQPFreq > 0) and (not FRenderEmAndamento) then
  begin
    QueryPerformanceCounter(NowQPC);
    if FLastFrameQPC = 0 then
      ElapsedSec := 1.0
    else
      ElapsedSec := (NowQPC - FLastFrameQPC) / FQPFreq;
    if ElapsedSec >= 0.0145 then
      ProcessarFrameTempoReal;
  end;
end;

procedure TFormVisualizadorImagens.ProcessarFrameTempoReal;
var
  NowQPC: Int64;
  DtSeg: Double;
  MovedZoom, NoAr, ModoRapidoAtual, MetaZoomChanged: Boolean;
  ZoomPct: Integer;
begin
  if FRenderEmAndamento then Exit;
  FRenderEmAndamento := True;
  try
    QueryPerformanceCounter(NowQPC);
    FLastFrameQPC := NowQPC;

    NoAr := ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self);

    if FAnimandoZoom then
    begin
      if (FQPFreq > 0) and (FLastZoomQPC > 0) then
        DtSeg := (NowQPC - FLastZoomQPC) / FQPFreq
      else
        DtSeg := 1.0 / 60.0;
      FLastZoomQPC := NowQPC;

      MovedZoom := InterpolarPassoZoomSuaveDt(FEstadoAjuste, DtSeg);
      if MovedZoom then
      begin
        FStageDirty := True;
        FInteracaoRapida := True;
        FQualidadePendente := True;
        FUltimoMovimentoTick := GetTickCount;
        if NoAr then
          FTelaoDirty := True;
      end
      else
      begin
        FAnimandoZoom := False;
        if not FArrastandoStage then
        begin
          FStageDirty := True;
          if NoAr then
            FTelaoDirty := True;
          FInteracaoRapida := False;
          FQualidadePendente := False;
        end;
      end;
    end;

    ModoRapidoAtual := FInteracaoRapida;
    if FStageDirty then
      PintarStageDireto(ModoRapidoAtual);

    if FTelaoDirty then
    begin
      FTelaoDirty := False;
      if NoAr and (not FEstadoAjuste.CongelarTelao) then
        SincronizarComTelaoRapido(ModoRapidoAtual);
    end;

    FInteracaoRapida := False;

    if FQualidadePendente and (not FAnimandoZoom) and (not FArrastandoStage) and
       (GetTickCount - FUltimoMovimentoTick >= 75) then
    begin
      FQualidadePendente := False;
      PintarStageDireto(False);
      if NoAr and (not FEstadoAjuste.CongelarTelao) then
        SincronizarComTelaoRapido(False);
      ZoomPct := Round(FEstadoAjuste.ZoomFactor * 100);
      if ZoomPct <> FUltimoZoomMetaPct then
        FpbMetaBox.Invalidate;
    end
    else
    begin
      ZoomPct := Round(FEstadoAjuste.ZoomFactor * 100);
      MetaZoomChanged := (Abs(ZoomPct - FUltimoZoomMetaPct) >= 12) or
                         ((not FAnimandoZoom) and (not FArrastandoStage) and (ZoomPct <> FUltimoZoomMetaPct));
      if MetaZoomChanged and (not FQualidadePendente) then
        FpbMetaBox.Invalidate;
    end;

    if (not FAnimandoZoom) and (not FStageDirty) and (not FTelaoDirty) and (not FQualidadePendente) then
    begin
      FTmrSmoothZoom.Enabled := False;
      DefinirHiResTimer(False);
    end;
  finally
    FRenderEmAndamento := False;
  end;
end;

procedure TFormVisualizadorImagens.DefinirAlvoZoom(ANovoZoom, APanX, APanY: Double);
var
  NowQPC: Int64;
begin
  FEstadoAjuste.AlvoZoomFactor := EnsureRange(ANovoZoom, 1.0, 8.0);
  if FEstadoAjuste.AlvoZoomFactor <= 1.02 then
  begin
    FEstadoAjuste.AlvoZoomFactor := 1.0;
    FEstadoAjuste.AlvoPanCenterX := 0.5;
    FEstadoAjuste.AlvoPanCenterY := 0.5;
  end
  else
  begin
    FEstadoAjuste.AlvoPanCenterX := EnsureRange(APanX, 0.0, 1.0);
    FEstadoAjuste.AlvoPanCenterY := EnsureRange(APanY, 0.0, 1.0);
  end;

  if not FAnimandoZoom then
  begin
    FAnimandoZoom := True;
    QueryPerformanceCounter(FLastZoomQPC);
  end;
  DefinirHiResTimer(True);
  FTmrSmoothZoom.Enabled := True;

  if (FQPFreq > 0) and (not FRenderEmAndamento) then
  begin
    QueryPerformanceCounter(NowQPC);
    if (FLastFrameQPC = 0) or (((NowQPC - FLastFrameQPC) / FQPFreq) >= 0.0145) then
      ProcessarFrameTempoReal;
  end;
end;

procedure TFormVisualizadorImagens.OnTimerSmoothZoom(Sender: TObject);
begin
  ProcessarFrameTempoReal;
end;

procedure TFormVisualizadorImagens.OnTimerSlideshow(Sender: TObject);
var
  ProxIdx: Integer;
begin
  if Length(FIndicesFiltrados) <= 0 then
  begin
    FTmrSlideshow.Enabled := False;
    AtualizarEstadoBotoesFerramentas;
    Exit;
  end;

  ProxIdx := FSelVisIdx + 1;
  if ProxIdx > High(FIndicesFiltrados) then
    ProxIdx := 0;
  SelecionarItemVisivel(ProxIdx, True);
end;

procedure TFormVisualizadorImagens.SincronizarComTelao(AUsarTransicaoSuave: Boolean);
var
  AlvoW, AlvoH, PrevOnAir: Integer;
  DummyFit: TRect;
  NomeArqImg, DetImg: string;
  EstavaNoAr: Boolean;
begin
  if (FImagemProcessadaBmp = nil) or (FImagemProcessadaBmp.Width <= 0) then Exit;
  if FEstadoAjuste.CongelarTelao then Exit;

  EstavaNoAr := ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self);
  if not EstavaNoAr then
  begin
    ProjectionManager.AssumirProgram(poImagem, Self, OnProgramEncerradoExterno, -1);
    ProjectionManager.RegistrarKeyDownTelao(OnTelaoKeyDown);
  end;

  if FormExibicao = nil then Exit;
  AlvoW := Max(640, FormExibicao.MonitorWidth);
  AlvoH := Max(360, FormExibicao.MonitorHeight);

  RenderizarQuadroComCache(
    FImagemProcessadaBmp, FMipHDBmp, FMipPreviewBmp,
    FSegundaImagemBmp, FSegundaMipBmp, FTelaoRenderBmp,
    FImagemVersion, FSegundaVersion, FEstadoAjuste,
    AlvoW, AlvoH, False, FRenderCacheTelao, DummyFit
  );

  if AUsarTransicaoSuave and FormExibicao.Visible then
    FormExibicao.TransicionarParaBitmap(FTelaoRenderBmp, vtsFade, 320, False)
  else if EstavaNoAr then
    FormExibicao.AtualizarFrameBitmapRapido(FTelaoRenderBmp)
  else
    FormExibicao.ExibirBitmap(FTelaoRenderBmp, False);

  PrevOnAir := FOnAirVisIdx;
  FOnAirVisIdx := FSelVisIdx;

  // Evita redesenhar a grade inteira de miniaturas em frames continuos de laser/pan/zoom!
  if (not EstavaNoAr) or (PrevOnAir <> FSelVisIdx) or AUsarTransicaoSuave then
  begin
    FpbDockHeader.Invalidate;
    FpbThumbGrid.Invalidate;
  end;

  if AUsarTransicaoSuave or (PrevOnAir <> FSelVisIdx) then
  begin
    NomeArqImg := ExtractFileName(FCaminhoImagemAtiva);
    if NomeArqImg = '' then NomeArqImg := 'Imagem Projetada';
    DetImg := 'Pasta: ' + ExtractFileDir(FCaminhoImagemAtiva);
    if FEstadoAjuste.LegendaRodape <> '' then
      DetImg := DetImg + ' | Legenda: ' + FEstadoAjuste.LegendaRodape;
    RegistrarHistoricoCulto('IMAGEM', 'PROJETOU_IMAGEM', NomeArqImg, DetImg,
      FCaminhoImagemAtiva, 0, FCaminhoImagemAtiva);
  end;
end;

procedure TFormVisualizadorImagens.OnProgramEncerradoExterno(Sender: TObject; ANovoDono: TProgramOwner);
begin
  FOnAirVisIdx := -1;
  if FTmrSlideshow <> nil then
    FTmrSlideshow.Enabled := False;
  AtualizarEstadoBotoesFerramentas;
  FpbDockHeader.Invalidate;
  FpbThumbGrid.Invalidate;
end;

procedure TFormVisualizadorImagens.OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  FormKeyDown(Sender, Key, Shift);
end;

procedure TFormVisualizadorImagens.AbrirImagemExterna(const ACaminhoImagem: string; AProjetarDireto: Boolean);
var
  PastaAlvo: string;
begin
  if (ACaminhoImagem = '') or (not FileExists(ACaminhoImagem)) then Exit;
  PastaAlvo := ExtractFilePath(ACaminhoImagem);
  CarregarPasta(PastaAlvo, ACaminhoImagem);
  if AProjetarDireto and (FSelVisIdx >= 0) then
    SincronizarComTelao(True);
end;

procedure TFormVisualizadorImagens.AtualizarEstadoBotoesFerramentas;
  procedure SetActiveBtn(ABtn: TWebButton; AAtivo: Boolean; AStyleAtivo: TWebButtonStyle = wbsAmber);
  begin
    if ABtn = nil then Exit;
    if AAtivo then
      ABtn.ButtonStyle := AStyleAtivo
    else
      ABtn.ButtonStyle := wbsDarkSlate;
    ABtn.Invalidate;
  end;
begin
  SetActiveBtn(FbtnToolCircular,   FFerramentaAtiva = tfCircular);
  SetActiveBtn(FbtnToolSpotlight,  FFerramentaAtiva = tfSpotlight);
  SetActiveBtn(FbtnToolSeta,       FFerramentaAtiva = tfSeta);
  SetActiveBtn(FbtnToolRetangulo,  FFerramentaAtiva = tfRetangulo);
  SetActiveBtn(FbtnToolMarcaTexto, FFerramentaAtiva = tfMarcaTexto);
  SetActiveBtn(FbtnToolPinoNum,    FFerramentaAtiva = tfPinoNumero);
  SetActiveBtn(FbtnToolLaser,      (FFerramentaAtiva = tfLaser) or FEstadoAjuste.LaserAtivo);
  SetActiveBtn(FbtnToolPanZoom,    FFerramentaAtiva = tfPanZoom);
  SetActiveBtn(FbtnToolLupa,       FEstadoAjuste.LupaAtiva);

  SetActiveBtn(FbtnNitidez,        FEstadoAjuste.NitidezAtiva, wbsPrimary);
  SetActiveBtn(FbtnAmbientBlur,    FEstadoAjuste.AmbientBlurFundo, wbsPrimary);
  SetActiveBtn(FbtnCompararSplit,  FEstadoAjuste.ComparacaoSplitAtiva, wbsPrimary);

  if FbtnSlideshow <> nil then
  begin
    if (FTmrSlideshow <> nil) and FTmrSlideshow.Enabled then
    begin
      FbtnSlideshow.Caption := Format('Slide [%ds]', [FSlideshowSegundos]);
      FbtnSlideshow.ButtonStyle := wbsSuccess;
    end
    else
    begin
      FbtnSlideshow.Caption := 'Slideshow';
      FbtnSlideshow.ButtonStyle := wbsDarkSlate;
    end;
    FbtnSlideshow.Invalidate;
  end;

  if FbtnCongelarTelao <> nil then
  begin
    if FEstadoAjuste.CongelarTelao then
    begin
      FbtnCongelarTelao.Caption := 'Tel'#227'o Congel.';
      FbtnCongelarTelao.ButtonStyle := wbsPrimary;
    end
    else
    begin
      FbtnCongelarTelao.Caption := 'Congelar Tel'#227'o';
      FbtnCongelarTelao.ButtonStyle := wbsDarkSlate;
    end;
    FbtnCongelarTelao.Invalidate;
  end;
end;

{==============================================================================
  Pintura do Painel Esquerdo (Arvore de Pastas + Card EXIF)
 ==============================================================================}

procedure TFormVisualizadorImagens.pbFoldersPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, I, Y, RowH: Integer;
  R: TRect;
begin
  W := FpbFolders.ClientWidth;
  H := FpbFolders.ClientHeight;
  if (W < 20) or (H < 20) then Exit;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Width := W;
    Bmp.Height := H;
    C := Bmp.Canvas;

    C.Brush.Color := RGB(13, 19, 34);
    C.FillRect(Rect(0, 0, W, H));

    C.Brush.Color := RGB(19, 28, 49);
    C.FillRect(Rect(0, 0, W, 26));
    C.Font.Name := 'Segoe UI';
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(147, 197, 253);
    C.Brush.Style := bsClear;
    C.TextOut(8, 6, 'PASTAS & NAVEGA'#199#195'O');

    RowH := 25;
    Y := 30;
    for I := 0 to High(FPastas) do
    begin
      if Y + RowH > H then Break;
      R := Rect(4, Y, W - 4, Y + RowH - 2);

      if I = FPastaSelIdx then
        DrawSmoothRoundRectGdip(C, R, 6, RGB(30, 58, 138), RGB(59, 130, 246), 1)
      else if I = FPastaHoverIdx then
        DrawSmoothRoundRectGdip(C, R, 6, RGB(24, 35, 60), RGB(51, 65, 85), 1);

      C.Font.Name := 'Segoe UI';
      C.Font.Size := 8;
      if I = FPastaSelIdx then
      begin
        C.Font.Style := [fsBold];
        C.Font.Color := clWhite;
      end
      else if FPastas[I].EhAtalhoFixo then
      begin
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(251, 191, 36);
      end
      else
      begin
        C.Font.Style := [];
        C.Font.Color := RGB(203, 213, 225);
      end;

      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(FPastas[I].Titulo), Length(FPastas[I].Titulo),
        R, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

      Inc(Y, RowH);
    end;

    FpbFolders.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormVisualizadorImagens.pbFoldersMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  if Y < 30 then
    Idx := -1
  else
    Idx := (Y - 30) div 25;
  if (Idx < 0) or (Idx > High(FPastas)) then
    Idx := -1;
  if Idx <> FPastaHoverIdx then
  begin
    FPastaHoverIdx := Idx;
    FpbFolders.Invalidate;
  end;
end;

procedure TFormVisualizadorImagens.pbFoldersMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  if Button <> mbLeft then Exit;
  if Y < 30 then Exit;
  Idx := (Y - 30) div 25;
  if (Idx >= 0) and (Idx <= High(FPastas)) then
  begin
    FPastaSelIdx := Idx;
    CarregarPasta(FPastas[Idx].Caminho, '');
  end;
end;

procedure TFormVisualizadorImagens.pbMetaBoxPaint(Sender: TObject);
var
  C: TCanvas;
  W, H, RealIdx, ZoomPct: Integer;
  Item: TItemImagemGaleria;
  StatusPadrao: string;
begin
  W := FpbMetaBox.ClientWidth;
  H := FpbMetaBox.ClientHeight;
  if (W < 20) or (H < 20) then Exit;

  if FMetaBufferBmp.PixelFormat <> pf24bit then
    FMetaBufferBmp.PixelFormat := pf24bit;
  if (FMetaBufferBmp.Width <> W) or (FMetaBufferBmp.Height <> H) then
  begin
    FMetaBufferBmp.Width := W;
    FMetaBufferBmp.Height := H;
  end;
  C := FMetaBufferBmp.Canvas;

  C.Brush.Color := RGB(9, 14, 26);
  C.FillRect(Rect(0, 0, W, H));

  C.Brush.Color := RGB(19, 28, 49);
  C.FillRect(Rect(0, 0, W, 24));
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(147, 197, 253);
  C.Brush.Style := bsClear;
  C.TextOut(8, 5, 'PROPRIEDADES / EXIF');

  ZoomPct := Round(FEstadoAjuste.ZoomFactor * 100);
  FUltimoZoomMetaPct := ZoomPct;

  if (FSelVisIdx >= 0) and (FSelVisIdx <= High(FIndicesFiltrados)) then
  begin
    RealIdx := FIndicesFiltrados[FSelVisIdx];
    Item := FItens[RealIdx];

    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    C.TextOut(8, 29, Copy(Item.NomeArquivo, 1, 28));

    C.Font.Style := [];
    C.Font.Color := RGB(148, 163, 184);
    C.TextOut(8, 47, Format('Formato: %s  |  %s', [Item.Extensao, FormatarBytesCurto(Item.TamanhoBytes)]));
    C.TextOut(8, 64, Format('Dimens'#245'es: %d x %d px', [Item.LarguraPx, Item.AlturaPx]));
    C.TextOut(8, 81, Format('Zoom: %d%% | Rot: %d'#176' | Luz: %d',
      [ZoomPct, FEstadoAjuste.RotacaoGraus, FEstadoAjuste.BrilhoDelta]));
    C.TextOut(8, 98, Format('Marca'#231#245'es: %d | Pinos: #%d',
      [FEstadoAjuste.QtdAnotacoes, FEstadoAjuste.ProximoNumeroPino - 1]));

    if Item.TemPresetSalvo then
    begin
      C.Font.Color := RGB(56, 189, 248);
      C.Font.Style := [fsBold];
      C.TextOut(8, 116, 'Preset .luimg: Carregado');
    end;
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(100, 116, 139);
    C.TextOut(8, 44, 'Nenhuma imagem selecionada');
  end;

  if FAppPadraoRegistrado then
  begin
    StatusPadrao := 'App Padr'#227'o Windows: ATIVO';
    C.Font.Color := RGB(52, 211, 153);
  end
  else
  begin
    StatusPadrao := 'App Padr'#227'o: Clique no topo';
    C.Font.Color := RGB(251, 191, 36);
  end;
  C.Font.Style := [fsBold];
  C.TextOut(8, H - 22, StatusPadrao);

  BitBlt(FpbMetaBox.Canvas.Handle, 0, 0, W, H, FMetaBufferBmp.Canvas.Handle, 0, 0, SRCCOPY);
end;

{==============================================================================
  Recurso 10: Bandeja de Favoritos / Fila do Culto (Pin Tray) + Grade Central
 ==============================================================================}

procedure TFormVisualizadorImagens.pbPinTrayPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, I, X, CardW: Integer;
  R, PicR, TxtR: TRect;
begin
  W := FpbPinTray.ClientWidth;
  H := FpbPinTray.ClientHeight;
  if (W < 30) or (H < 20) then Exit;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Width := W;
    Bmp.Height := H;
    C := Bmp.Canvas;

    DrawSmoothRoundRectGdip(C, Rect(0, 0, W, H), 8, RGB(15, 23, 42), RGB(30, 58, 138), 1);

    C.Font.Name := 'Segoe UI';
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(251, 191, 36);
    C.Brush.Style := bsClear;
    C.TextOut(10, 8, 'FILA DO CULTO');
    C.Font.Size := 7;
    C.Font.Color := RGB(148, 163, 184);
    C.TextOut(10, 24, Format('(%d fixadas)', [Length(FPins)]));

    if Length(FPins) = 0 then
    begin
      C.Font.Size := 8;
      C.Font.Style := [];
      C.Font.Color := RGB(148, 163, 184);
      C.TextOut(110, 19, 'Clique em "* Fixar Fila" para separar imagens de pastas diferentes para usar rapido durante o culto.');
      FpbPinTray.Canvas.Draw(0, 0, Bmp);
      Exit;
    end;

    X := 104;
    CardW := 118;
    for I := 0 to High(FPins) do
    begin
      if X + CardW > W - 6 then Break;
      R := Rect(X, 4, X + CardW, H - 4);
      if SameText(FPins[I].CaminhoCompleto, FCaminhoImagemAtiva) then
        DrawSmoothRoundRectGdip(C, R, 6, RGB(30, 58, 138), RGB(251, 191, 36), 2)
      else if I = FPinHoverIdx then
        DrawSmoothRoundRectGdip(C, R, 6, RGB(24, 35, 60), RGB(59, 130, 246), 1)
      else
        DrawSmoothRoundRectGdip(C, R, 6, RGB(19, 28, 49), RGB(51, 65, 85), 1);

      PicR := Rect(R.Left + 4, R.Top + 4, R.Left + 44, R.Bottom - 4);
      if FPins[I].ThumbBmp <> nil then
      begin
        SetStretchBltMode(C.Handle, HALFTONE);
        StretchBlt(
          C.Handle, PicR.Left, PicR.Top, PicR.Right - PicR.Left, PicR.Bottom - PicR.Top,
          FPins[I].ThumbBmp.Canvas.Handle, 0, 0, FPins[I].ThumbBmp.Width, FPins[I].ThumbBmp.Height, SRCCOPY
        );
      end;

      TxtR := Rect(PicR.Right + 5, R.Top + 4, R.Right - 4, R.Bottom - 4);
      C.Font.Name := 'Segoe UI';
      C.Font.Size := 7;
      C.Font.Style := [fsBold];
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(FPins[I].NomeCurto), Length(FPins[I].NomeCurto),
        TxtR, DT_LEFT or DT_VCENTER or DT_WORDBREAK or DT_END_ELLIPSIS);

      Inc(X, CardW + 6);
    end;

    FpbPinTray.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormVisualizadorImagens.pbPinTrayMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  if X < 104 then
    Idx := -1
  else
    Idx := (X - 104) div 124;
  if (Idx < 0) or (Idx > High(FPins)) then
    Idx := -1;
  if Idx <> FPinHoverIdx then
  begin
    FPinHoverIdx := Idx;
    FpbPinTray.Invalidate;
  end;
end;

procedure TFormVisualizadorImagens.pbPinTrayMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx, I: Integer;
begin
  if X < 104 then Exit;
  Idx := (X - 104) div 124;
  if (Idx < 0) or (Idx > High(FPins)) then Exit;

  if Button = mbRight then
  begin
    // Botao direito remove da Bandeja de Favoritos
    if FPins[Idx].ThumbBmp <> nil then
      FreeAndNil(FPins[Idx].ThumbBmp);
    for I := Idx to High(FPins) - 1 do
      FPins[I] := FPins[I + 1];
    SetLength(FPins, Length(FPins) - 1);
    FPinHoverIdx := -1;
    FpbPinTray.Invalidate;
    Exit;
  end;

  if Button = mbLeft then
    AbrirImagemExterna(FPins[Idx].CaminhoCompleto, ProjectionManager.EstaNoArComo(poImagem, Self));
end;

procedure TFormVisualizadorImagens.pbThumbGridPaint(Sender: TObject);
var
  Bmp: TBitmap;
  C: TCanvas;
  W, H, CardW, CardH, Gap, Col, Row, VisIdx, RealIdx: Integer;
  X, Y: Integer;
  CardR, PicR, BadgeR, PresetR, NameR: TRect;
  Item: TItemImagemGaleria;
  BorderCol, BgCol: TColor;
begin
  W := FpbThumbGrid.ClientWidth;
  H := FpbThumbGrid.ClientHeight;
  if (W < 40) or (H < 40) then Exit;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Width := W;
    Bmp.Height := H;
    C := Bmp.Canvas;

    C.Brush.Color := RGB(11, 16, 29);
    C.FillRect(Rect(0, 0, W, H));

    Gap := 10;
    FColunasGrade := Max(1, (W - Gap) div 164);
    CardW := (W - Gap * (FColunasGrade + 1)) div FColunasGrade;
    CardH := 132;
    FLinhasVisiveis := Max(1, H div (CardH + Gap));

    if Length(FIndicesFiltrados) = 0 then
    begin
      C.Font.Name := 'Segoe UI';
      C.Font.Size := 9;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(100, 116, 139);
      C.Brush.Style := bsClear;
      CardR := Rect(0, 0, W, H);
      DrawText(C.Handle, 'Nenhuma imagem nesta pasta. Use "+ Abrir...", "Colar [Ctrl+V]" ou escolha outra pasta.',
        -1, CardR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      FpbThumbGrid.Canvas.Draw(0, 0, Bmp);
      Exit;
    end;

    for Row := 0 to FLinhasVisiveis do
    begin
      for Col := 0 to FColunasGrade - 1 do
      begin
        VisIdx := (FScrollTopLinhas + Row) * FColunasGrade + Col;
        if (VisIdx < 0) or (VisIdx > High(FIndicesFiltrados)) then Continue;

        RealIdx := FIndicesFiltrados[VisIdx];
        Item := FItens[RealIdx];

        X := Gap + Col * (CardW + Gap);
        Y := Gap + Row * (CardH + Gap);
        if Y > H then Continue;

        CardR := Rect(X, Y, X + CardW, Y + CardH);

        if VisIdx = FOnAirVisIdx then
        begin
          BgCol := RGB(6, 46, 34);
          BorderCol := RGB(16, 185, 129);
        end
        else if VisIdx = FSelVisIdx then
        begin
          BgCol := RGB(38, 29, 14);
          BorderCol := RGB(245, 158, 11);
        end
        else if VisIdx = FHoverVisIdx then
        begin
          BgCol := RGB(24, 35, 60);
          BorderCol := RGB(71, 85, 105);
        end
        else
        begin
          BgCol := RGB(19, 28, 46);
          BorderCol := RGB(30, 41, 59);
        end;

        DrawSmoothRoundRectGdip(C, CardR, 8, BgCol, BorderCol, 2);

        PicR := Rect(CardR.Left + 6, CardR.Top + 6, CardR.Right - 6, CardR.Top + 90);
        C.Brush.Style := bsSolid;
        C.Brush.Color := RGB(9, 13, 24);
        C.FillRect(PicR);

        if Item.ThumbBmp <> nil then
        begin
          SetStretchBltMode(C.Handle, HALFTONE);
          StretchBlt(
            C.Handle, PicR.Left, PicR.Top, PicR.Right - PicR.Left, PicR.Bottom - PicR.Top,
            Item.ThumbBmp.Canvas.Handle, 0, 0, Item.ThumbBmp.Width, Item.ThumbBmp.Height, SRCCOPY
          );
        end;

        if Item.TemPresetSalvo then
        begin
          PresetR := Rect(PicR.Left + 4, PicR.Top + 4, PicR.Left + 52, PicR.Top + 19);
          DrawSmoothRoundRectGdip(C, PresetR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1);
          C.Font.Name := 'Segoe UI';
          C.Font.Size := 7;
          C.Font.Style := [fsBold];
          C.Font.Color := clWhite;
          C.Brush.Style := bsClear;
          DrawText(C.Handle, 'PRESET', -1, PresetR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        end;

        if VisIdx = FOnAirVisIdx then
        begin
          BadgeR := Rect(PicR.Right - 64, PicR.Top + 4, PicR.Right - 4, PicR.Top + 20);
          DrawSmoothRoundRectGdip(C, BadgeR, 4, RGB(5, 150, 105), RGB(52, 211, 153), 1);
          C.Font.Name := 'Segoe UI';
          C.Font.Size := 7;
          C.Font.Style := [fsBold];
          C.Font.Color := clWhite;
          C.Brush.Style := bsClear;
          DrawText(C.Handle, 'NO TEL'#195'O', -1, BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        end
        else
        begin
          BadgeR := Rect(PicR.Right - 42, PicR.Top + 4, PicR.Right - 4, PicR.Top + 19);
          DrawSmoothRoundRectGdip(C, BadgeR, 4, RGB(15, 23, 42), RGB(51, 65, 85), 1);
          C.Font.Name := 'Segoe UI';
          C.Font.Size := 7;
          C.Font.Style := [fsBold];
          C.Font.Color := RGB(203, 213, 225);
          C.Brush.Style := bsClear;
          DrawText(C.Handle, PChar(Item.Extensao), -1, BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        end;

        NameR := Rect(CardR.Left + 7, CardR.Top + 94, CardR.Right - 7, CardR.Top + 112);
        C.Font.Name := 'Segoe UI';
        C.Font.Size := 8;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(241, 245, 249);
        C.Brush.Style := bsClear;
        DrawText(C.Handle, PChar(Item.NomeArquivo), Length(Item.NomeArquivo),
          NameR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

        C.Font.Size := 7;
        C.Font.Style := [];
        C.Font.Color := RGB(148, 163, 184);
        if Item.LarguraPx > 0 then
          C.TextOut(CardR.Left + 7, CardR.Top + 112,
            Format('%dx%d  |  %s', [Item.LarguraPx, Item.AlturaPx, FormatarBytesCurto(Item.TamanhoBytes)]))
        else
          C.TextOut(CardR.Left + 7, CardR.Top + 112, FormatarBytesCurto(Item.TamanhoBytes));
      end;
    end;

    FpbThumbGrid.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormVisualizadorImagens.pbThumbGridMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Gap, CardW, CardH, Col, Row, VisIdx: Integer;
begin
  Gap := 10;
  if FColunasGrade <= 0 then FColunasGrade := 1;
  CardW := (FpbThumbGrid.ClientWidth - Gap * (FColunasGrade + 1)) div FColunasGrade;
  CardH := 132;

  Col := (X - Gap) div Max(1, CardW + Gap);
  Row := (Y - Gap) div (CardH + Gap);
  if (Col >= 0) and (Col < FColunasGrade) and (Row >= 0) then
    VisIdx := (FScrollTopLinhas + Row) * FColunasGrade + Col
  else
    VisIdx := -1;

  if (VisIdx < 0) or (VisIdx > High(FIndicesFiltrados)) then
    VisIdx := -1;

  if VisIdx <> FHoverVisIdx then
  begin
    FHoverVisIdx := VisIdx;
    FpbThumbGrid.Invalidate;
  end;
end;

procedure TFormVisualizadorImagens.pbThumbGridMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  RealIdx: Integer;
begin
  pbThumbGridMouseMove(Sender, Shift, X, Y);
  if FHoverVisIdx < 0 then Exit;

  // Se estiver no modo Comparacao 2x e clicar com o Botao Direito na miniatura, define como 2a Imagem!
  if (Button = mbRight) and (FHoverVisIdx <= High(FIndicesFiltrados)) then
  begin
    RealIdx := FIndicesFiltrados[FHoverVisIdx];
    if CarregarImagemMultiFormato(FItens[RealIdx].CaminhoCompleto, FSegundaImagemBmp) then
    begin
      Inc(FSegundaVersion);
      GerarMipmapReduzido(FSegundaImagemBmp, FSegundaMipBmp, 1280);
      FRenderCacheStage.InvalidarBase;
      FRenderCacheTelao.InvalidarBase;
      FStageBufferValido := False;
      FEstadoAjuste.ComparacaoSplitAtiva := True;
      FEstadoAjuste.CaminhoSegundaImagem := FItens[RealIdx].CaminhoCompleto;
      AtualizarEstadoBotoesFerramentas;
      MarcarStageSujo(True);
      if ProjectionManager.EstaNoArComo(poImagem, Self) then
        SincronizarComTelao(True);
    end;
    Exit;
  end;

  if Button = mbLeft then
    SelecionarItemVisivel(FHoverVisIdx, False);
end;

procedure TFormVisualizadorImagens.pbThumbGridDblClick(Sender: TObject);
begin
  if FSelVisIdx >= 0 then
    SelecionarItemVisivel(FSelVisIdx, True);
end;

procedure TFormVisualizadorImagens.edtFiltroNomeChange(Sender: TObject);
begin
  AplicarFiltroGrade;
end;

{==============================================================================
  Dock Inteligente de Ajuste de Projecao (Painel Direito)
 ==============================================================================}

procedure TFormVisualizadorImagens.pbDockHeaderPaint(Sender: TObject);
var
  C: TCanvas;
  W, H: Integer;
  NoAr: Boolean;
  StatusTxt: string;
begin
  W := FpbDockHeader.ClientWidth;
  H := FpbDockHeader.ClientHeight;
  C := FpbDockHeader.Canvas;

  C.Brush.Color := RGB(23, 37, 84);
  C.FillRect(Rect(0, 0, W, H));

  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  C.TextOut(10, 7, 'PALCO INTELIGENTE DO TEL'#195'O (SHIFT = LASER | RODA = ZOOM 60FPS)');

  NoAr := ProjectionManager.EstaNoArComo(poImagem, Self);
  if FEstadoAjuste.CongelarTelao then
  begin
    StatusTxt := 'CONGELADO';
    C.Font.Color := RGB(56, 189, 248);
  end
  else if NoAr then
  begin
    StatusTxt := 'AO VIVO NO TEL'#195'O';
    C.Font.Color := RGB(52, 211, 153);
  end
  else
  begin
    StatusTxt := 'PREVIEW PRONTO';
    C.Font.Color := RGB(251, 191, 36);
  end;
  C.TextOut(W - C.TextWidth(StatusTxt) - 12, 7, StatusTxt);
end;

procedure TFormVisualizadorImagens.pbStageCanvasPaint(Sender: TObject);
var
  W, H: Integer;
begin
  W := FpbStageCanvas.ClientWidth;
  H := FpbStageCanvas.ClientHeight;
  if (W < 20) or (H < 20) then Exit;

  if FStageDirty or (not FStageBufferValido) or
     (FStageBufferBmp.Width <> W) or (FStageBufferBmp.Height <> H) then
    RenderizarStageBuffer(False);

  BitBlt(FpbStageCanvas.Canvas.Handle, 0, 0, W, H,
    FStageBufferBmp.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TFormVisualizadorImagens.pbStageCanvasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  TW, TH, NormX, NormY: Integer;
  ItemPino: TAnoteItem;
  NoAr: Boolean;
begin
  if (FImagemProcessadaBmp = nil) or (FImagemProcessadaBmp.Width <= 0) then Exit;

  TW := Max(1, FImageFitRectStage.Right - FImageFitRectStage.Left);
  TH := Max(1, FImageFitRectStage.Bottom - FImageFitRectStage.Top);
  NoAr := ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self);

  // Botao Direito ativa/desativa Lupa Instantanea no ponto clicado
  if Button = mbRight then
  begin
    FEstadoAjuste.LupaAtiva := not FEstadoAjuste.LupaAtiva;
    FEstadoAjuste.LupaNormX := EnsureRange((X - FImageFitRectStage.Left) / TW, 0.0, 1.0);
    FEstadoAjuste.LupaNormY := EnsureRange((Y - FImageFitRectStage.Top) / TH, 0.0, 1.0);
    AtualizarEstadoBotoesFerramentas;
    SolicitarFrameTempoReal(False, NoAr);
    Exit;
  end;

  if Button <> mbLeft then Exit;

  NormX := EnsureRange(MulDiv(X - FImageFitRectStage.Left, 10000, TW), 0, 10000);
  NormY := EnsureRange(MulDiv(Y - FImageFitRectStage.Top, 10000, TH), 0, 10000);

  // Recurso 7: Pinos Numerados (1, 2, 3...) - coloca no clique imediato!
  if FFerramentaAtiva = tfPinoNumero then
  begin
    if FEstadoAjuste.QtdAnotacoes <= High(FEstadoAjuste.Anotacoes) then
    begin
      FillChar(ItemPino, SizeOf(ItemPino), 0);
      ItemPino.Tipo := tfPinoNumero;
      ItemPino.X1 := NormX;
      ItemPino.Y1 := NormY;
      ItemPino.X2 := NormX;
      ItemPino.Y2 := NormY;
      ItemPino.Cor := FCorDestaqueAtiva;
      ItemPino.Espessura := FEspessuraAtiva;
      ItemPino.NumeroPino := FEstadoAjuste.ProximoNumeroPino;
      Inc(FEstadoAjuste.ProximoNumeroPino);

      FEstadoAjuste.Anotacoes[FEstadoAjuste.QtdAnotacoes] := ItemPino;
      Inc(FEstadoAjuste.QtdAnotacoes);

      MarcarStageSujo(False);
      PintarStageDireto(False);
      FpbMetaBox.Invalidate;
      if NoAr then
        SincronizarComTelaoRapido(False);
    end;
    Exit;
  end;

  // Recurso 1: Ponteiro Laser Virtual
  if FFerramentaAtiva = tfLaser then
  begin
    FEstadoAjuste.LaserAtivo := True;
    AtualizarPosicaoLaser(FEstadoAjuste,
      (X - FImageFitRectStage.Left) / TW,
      (Y - FImageFitRectStage.Top) / TH);
    FArrastandoStage := True;
    SolicitarFrameTempoReal(False, NoAr);
    Exit;
  end;

  FArrastandoStage := True;
  FArrasteStartPt := Point(X, Y);
  FPanStartCenterX := FEstadoAjuste.AlvoPanCenterX;
  FPanStartCenterY := FEstadoAjuste.AlvoPanCenterY;

  if FFerramentaAtiva in [tfCircular, tfRetangulo, tfSpotlight, tfSeta, tfMarcaTexto] then
  begin
    FEstadoAjuste.RascunhoAtivo := True;
    FEstadoAjuste.Rascunho.Tipo := FFerramentaAtiva;
    FEstadoAjuste.Rascunho.X1 := NormX;
    FEstadoAjuste.Rascunho.Y1 := NormY;
    FEstadoAjuste.Rascunho.X2 := NormX;
    FEstadoAjuste.Rascunho.Y2 := NormY;
    FEstadoAjuste.Rascunho.Cor := FCorDestaqueAtiva;
    FEstadoAjuste.Rascunho.Espessura := FEspessuraAtiva;
    FEstadoAjuste.Rascunho.SpotlightAtivo := (FFerramentaAtiva = tfSpotlight) or FEstadoAjuste.SpotlightGlobal;
  end;
end;

procedure TFormVisualizadorImagens.pbStageCanvasMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  TW, TH, NormX, NormY: Integer;
  DX, DY: Double;
  LaserPorShift, NoAr, NeedFrame, FastFrame: Boolean;
begin
  if (FImagemProcessadaBmp = nil) or (FImagemProcessadaBmp.Width <= 0) then Exit;

  TW := Max(1, FImageFitRectStage.Right - FImageFitRectStage.Left);
  TH := Max(1, FImageFitRectStage.Bottom - FImageFitRectStage.Top);
  NoAr := ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self);
  NeedFrame := False;
  FastFrame := False;

  // Recurso 1: Segurar SHIFT ou estar na ferramenta Laser projeta o Ponteiro Laser Virtual ao vivo!
  LaserPorShift := (ssShift in Shift) or (FFerramentaAtiva = tfLaser);
  if LaserPorShift then
  begin
    FEstadoAjuste.LaserAtivo := True;
    AtualizarPosicaoLaser(FEstadoAjuste,
      (X - FImageFitRectStage.Left) / TW,
      (Y - FImageFitRectStage.Top) / TH);
    NeedFrame := True;
    if not FArrastandoStage then
    begin
      SolicitarFrameTempoReal(False, NoAr);
      Exit;
    end;
  end
  else if FEstadoAjuste.LaserAtivo and (FFerramentaAtiva <> tfLaser) then
  begin
    FEstadoAjuste.LaserAtivo := False;
    NeedFrame := True;
  end;

  if FEstadoAjuste.LupaAtiva then
  begin
    FEstadoAjuste.LupaNormX := EnsureRange((X - FImageFitRectStage.Left) / TW, 0.0, 1.0);
    FEstadoAjuste.LupaNormY := EnsureRange((Y - FImageFitRectStage.Top) / TH, 0.0, 1.0);
    if not FArrastandoStage then
      NeedFrame := True;
  end;

  if FArrastandoStage then
  begin
    if FFerramentaAtiva = tfPanZoom then
    begin
      DX := (FArrasteStartPt.X - X) / Max(1.0, TW * FEstadoAjuste.ZoomFactor);
      DY := (FArrasteStartPt.Y - Y) / Max(1.0, TH * FEstadoAjuste.ZoomFactor);
      FEstadoAjuste.PanCenterX := EnsureRange(FPanStartCenterX + DX, 0.0, 1.0);
      FEstadoAjuste.PanCenterY := EnsureRange(FPanStartCenterY + DY, 0.0, 1.0);
      FEstadoAjuste.AlvoPanCenterX := FEstadoAjuste.PanCenterX;
      FEstadoAjuste.AlvoPanCenterY := FEstadoAjuste.PanCenterY;
      NeedFrame := True;
      FastFrame := True;
    end
    else if FEstadoAjuste.RascunhoAtivo then
    begin
      NormX := EnsureRange(MulDiv(X - FImageFitRectStage.Left, 10000, TW), 0, 10000);
      NormY := EnsureRange(MulDiv(Y - FImageFitRectStage.Top, 10000, TH), 0, 10000);
      FEstadoAjuste.Rascunho.X2 := NormX;
      FEstadoAjuste.Rascunho.Y2 := NormY;
      NeedFrame := True;
    end
    else if FFerramentaAtiva = tfLaser then
      NeedFrame := True;
  end;

  if NeedFrame then
    SolicitarFrameTempoReal(FastFrame, NoAr);
end;

procedure TFormVisualizadorImagens.pbStageCanvasMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  NoAr: Boolean;
begin
  if not FArrastandoStage then Exit;
  FArrastandoStage := False;
  NoAr := ProjectionManagerAtivo and ProjectionManager.EstaNoArComo(poImagem, Self);

  if (FFerramentaAtiva = tfPanZoom) and FQualidadePendente then
  begin
    FQualidadePendente := False;
    FInteracaoRapida := False;
    FStageDirty := True;
    PintarStageDireto(False);
    if NoAr and (not FEstadoAjuste.CongelarTelao) then
      SincronizarComTelaoRapido(False);
  end;

  if FEstadoAjuste.RascunhoAtivo then
  begin
    FEstadoAjuste.RascunhoAtivo := False;
    if (Abs(FEstadoAjuste.Rascunho.X2 - FEstadoAjuste.Rascunho.X1) > 100) or
       (Abs(FEstadoAjuste.Rascunho.Y2 - FEstadoAjuste.Rascunho.Y1) > 100) then
    begin
      if FEstadoAjuste.QtdAnotacoes <= High(FEstadoAjuste.Anotacoes) then
      begin
        FEstadoAjuste.Anotacoes[FEstadoAjuste.QtdAnotacoes] := FEstadoAjuste.Rascunho;
        Inc(FEstadoAjuste.QtdAnotacoes);
      end;
    end;
    FStageDirty := True;
    PintarStageDireto(False);
    FpbMetaBox.Invalidate;
    if NoAr and (not FEstadoAjuste.CongelarTelao) then
      SincronizarComTelaoRapido(False);
  end;
end;

procedure TFormVisualizadorImagens.pbDockFooterPaint(Sender: TObject);
var
  C: TCanvas;
  W, H, I, SX: Integer;
  SR: TRect;
begin
  W := FpbDockFooter.ClientWidth;
  H := FpbDockFooter.ClientHeight;
  C := FpbDockFooter.Canvas;

  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(Rect(0, 0, W, H));

  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(148, 163, 184);
  C.Brush.Style := bsClear;
  C.TextOut(10, 14, 'COR DO DESTAQUE:');

  SX := 122;
  for I := 0 to High(CORES_DESTAQUE) do
  begin
    SR := Rect(SX, 10, SX + 24, 34);
    FCorSwatchesRects[I] := SR;
    if CORES_DESTAQUE[I] = FCorDestaqueAtiva then
      DrawSmoothRoundRectGdip(C, Rect(SR.Left - 2, SR.Top - 2, SR.Right + 2, SR.Bottom + 2),
        7, CORES_DESTAQUE[I], clWhite, 2)
    else
      DrawSmoothRoundRectGdip(C, SR, 6, CORES_DESTAQUE[I], RGB(51, 65, 85), 1);
    Inc(SX, 32);
  end;

  C.Font.Color := RGB(203, 213, 225);
  C.TextOut(SX + 8, 7, 'Shift + Mouse = Laser ao Vivo');
  C.Font.Color := RGB(147, 197, 253);
  C.TextOut(SX + 8, 23, 'Bot'#227'o Direito = Lupa 3x / 2'#170' Foto');
end;

procedure TFormVisualizadorImagens.pbDockFooterMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
begin
  for I := 0 to High(FCorSwatchesRects) do
    if PtInRect(FCorSwatchesRects[I], Point(X, Y)) then
    begin
      FCorDestaqueAtiva := CORES_DESTAQUE[I];
      FpbDockFooter.Invalidate;
      Exit;
    end;
end;

{==============================================================================
  Handlers dos 12 Recursos Avancados
 ==============================================================================}

procedure TFormVisualizadorImagens.btnAbrirArquivoClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Abrir Imagem no Letras Utility';
    Dlg.Filter := 'Imagens Suportadas (*.jpg;*.jpeg;*.png;*.webp;*.bmp;*.gif;*.tif;*.ico)|' +
                  '*.jpg;*.jpeg;*.jpe;*.png;*.webp;*.bmp;*.gif;*.tif;*.tiff;*.ico|Todos os Arquivos (*.*)|*.*';
    if Dlg.Execute and FileExists(Dlg.FileName) then
      AbrirImagemExterna(Dlg.FileName, False);
  finally
    Dlg.Free;
  end;
end;

// Recurso 8: Colar Imagem Direto da Area de Transferencia (Ctrl+V / PrintScreen / WhatsApp)
procedure TFormVisualizadorImagens.btnColarClipboardClick(Sender: TObject);
var
  ClipBmp: TBitmap;
  PastaCapturas, NomeArq: string;
begin
  if not Clipboard.HasFormat(CF_BITMAP) then
  begin
    WebAlerta('A '#193'rea de Transfer'#234'ncia n'#227'o cont'#233'm uma imagem no momento.' + #13#10 +
              'Copie uma foto (Ctrl+C no WhatsApp/Navegador) ou tire um PrintScreen (Win+Shift+S) e tente novamente.');
    Exit;
  end;

  PastaCapturas := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'Capturas_Imagens\';
  ForceDirectories(PastaCapturas);
  NomeArq := PastaCapturas + 'Clipboard_' + FormatDateTime('yyyymmdd_hhnnss_zzz', Now) + '.bmp';

  ClipBmp := TBitmap.Create;
  try
    ClipBmp.Assign(Clipboard);
    ClipBmp.PixelFormat := pf24bit;
    ClipBmp.SaveToFile(NomeArq);
  finally
    ClipBmp.Free;
  end;

  AbrirImagemExterna(NomeArq, False);
end;

procedure TFormVisualizadorImagens.btnEscolherPastaClick(Sender: TObject);
var
  DirEscolhido: string;
begin
  DirEscolhido := FPastaAtual;
  if SelectDirectory('Selecione a pasta de imagens:', '', DirEscolhido) then
    CarregarPasta(DirEscolhido, '');
end;

// Recurso 11: Slideshow Automatico com Transicao Suave
procedure TFormVisualizadorImagens.btnSlideshowClick(Sender: TObject);
var
  SegStr: string;
begin
  if FTmrSlideshow.Enabled then
  begin
    FTmrSlideshow.Enabled := False;
    AtualizarEstadoBotoesFerramentas;
    Exit;
  end;

  if Length(FIndicesFiltrados) <= 1 then
  begin
    WebAlerta('Abra uma pasta com pelo menos 2 imagens para iniciar o Slideshow Autom'#225'tico.');
    Exit;
  end;

  SegStr := IntToStr(FSlideshowSegundos);
  if WebInputQuery('Slideshow Autom'#225'tico no Tel'#227'o',
     'Tempo de exibi'#231#227'o por imagem (em segundos):',
     SegStr, wikSlides, 'Iniciar Slideshow', '', 'Ex: 5, 8, 10') then
  begin
    FSlideshowSegundos := EnsureRange(StrToIntDef(Trim(SegStr), 5), 2, 120);
    FTmrSlideshow.Interval := FSlideshowSegundos * 1000;
    FEstadoAjuste.CongelarTelao := False;
    SincronizarComTelao(True);
    FTmrSlideshow.Enabled := True;
    AtualizarEstadoBotoesFerramentas;
  end;
end;

// Recurso 10A: Enviar Imagem Direto para a Agenda do Culto
procedure TFormVisualizadorImagens.btnEnviarAgendaClick(Sender: TObject);
var
  IdMateria, NovoIdAgenda: Integer;
  qr: TIB_Query;
  TituloImg: string;
begin
  if (FCaminhoImagemAtiva = '') or (not FileExists(FCaminhoImagemAtiva)) then Exit;

  TituloImg := ExtractFileName(FCaminhoImagemAtiva);
  IdMateria := 0;

  if (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := 'SELECT FIRST 1 ID_MATERIA FROM MATERIAS WHERE UPPER(CAMINHO_ARQUIVO) = :CAM';
      qr.ParamByName('CAM').AsString := UpperCase(FCaminhoImagemAtiva);
      qr.Open;
      if not qr.IsEmpty then
        IdMateria := qr.FieldByName('ID_MATERIA').AsInteger;
      qr.Close;

      if IdMateria <= 0 then
      begin
        IdMateria := dmDados.ObterProximoID('GEN_MATERIAS_ID');
        qr.SQL.Text :=
          'INSERT INTO MATERIAS (ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, VOLUME, AUDIO_ATIVO, LOOP_ATIVO, ORDEM) ' +
          'VALUES (:ID, :TIT, ''IMAGEM'', ''IMAGEM'', :CAM, 100, ''N'', ''N'', :ORD)';
        qr.ParamByName('ID').AsInteger := IdMateria;
        qr.ParamByName('TIT').AsString := Copy(TituloImg, 1, 100);
        qr.ParamByName('CAM').AsString := Copy(FCaminhoImagemAtiva, 1, 300);
        qr.ParamByName('ORD').AsInteger := IdMateria;
        qr.ExecSQL;
        if dmDados.IB_Transaction1.InTransaction then
          dmDados.IB_Transaction1.CommitRetaining;
        if dmDados.qrMaterias.Active then
          dmDados.qrMaterias.Refresh;
      end;
    finally
      qr.Free;
    end;
  end;

  NovoIdAgenda := AgendaAdicionarItem('IMAGEM', TituloImg, 'Imagem (' + ExtractFileExt(TituloImg) + ')',
    IdMateria, FCaminhoImagemAtiva, FEstadoAjuste.LegendaRodape);
  if NovoIdAgenda > 0 then
    WebSucesso('Imagem "' + TituloImg + '" adicionada '#224' Agenda do Culto!', 'Agenda do Culto');
end;

// Recurso 10B: Enviar Imagem para o Estudio Materias Separadas (vMix)
procedure TFormVisualizadorImagens.btnEnviarVMixClick(Sender: TObject);
var
  IdMateria: Integer;
  qr: TIB_Query;
  TituloImg: string;
  Frm: TForm;
begin
  if (FCaminhoImagemAtiva = '') or (not FileExists(FCaminhoImagemAtiva)) then Exit;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  TituloImg := ExtractFileName(FCaminhoImagemAtiva);
  IdMateria := dmDados.ObterProximoID('GEN_MATERIAS_ID');

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'INSERT INTO MATERIAS (ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, VOLUME, AUDIO_ATIVO, LOOP_ATIVO, ORDEM) ' +
      'VALUES (:ID, :TIT, ''IMAGEM'', ''IMAGEM'', :CAM, 100, ''N'', ''N'', :ORD)';
    qr.ParamByName('ID').AsInteger := IdMateria;
    qr.ParamByName('TIT').AsString := Copy(TituloImg, 1, 100);
    qr.ParamByName('CAM').AsString := Copy(FCaminhoImagemAtiva, 1, 300);
    qr.ParamByName('ORD').AsInteger := IdMateria;
    qr.ExecSQL;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
  finally
    qr.Free;
  end;

  if dmDados.qrMaterias.Active then
    dmDados.qrMaterias.Refresh;

  GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
  if Frm is TFormMaterias then
    TFormMaterias(Frm).SelecionarMateriaPorID(IdMateria);
end;

procedure TFormVisualizadorImagens.btnDefinirPadraoWinClick(Sender: TObject);
var
  MsgDetalhe: string;
begin
  if RegistrarLetrasUtilityPadraoImagens(MsgDetalhe) then
  begin
    FAppPadraoRegistrado := True;
    FpbMetaBox.Invalidate;
    WebSucesso(MsgDetalhe, 'Aplicativo Padr'#227'o Registrado');
  end
  else
    WebErro(MsgDetalhe);
end;

procedure TFormVisualizadorImagens.btnProjetarTelaoClick(Sender: TObject);
begin
  if (FSelVisIdx >= 0) and (FImagemProcessadaBmp.Width > 0) then
  begin
    FEstadoAjuste.CongelarTelao := False;
    AtualizarEstadoBotoesFerramentas;
    SincronizarComTelao(True);
  end;
end;

procedure TFormVisualizadorImagens.btnFecharTelaoClick(Sender: TObject);
begin
  if FTmrSlideshow <> nil then
    FTmrSlideshow.Enabled := False;
  if ProjectionManager.EstaNoArComo(poImagem, Self) then
  begin
    ProjectionManager.PararProgram(True);
    FOnAirVisIdx := -1;
    AtualizarEstadoBotoesFerramentas;
    FpbDockHeader.Invalidate;
    FpbThumbGrid.Invalidate;
  end;
end;

// Recurso 10C: Fixar Imagem na Bandeja de Favoritos / Fila do Culto (Pin Tray)
procedure TFormVisualizadorImagens.btnFixarPinClick(Sender: TObject);
var
  I, N, RealIdx: Integer;
  ThumbCopy: TBitmap;
begin
  if (FSelVisIdx < 0) or (FSelVisIdx > High(FIndicesFiltrados)) then Exit;
  RealIdx := FIndicesFiltrados[FSelVisIdx];

  for I := 0 to High(FPins) do
    if SameText(FPins[I].CaminhoCompleto, FItens[RealIdx].CaminhoCompleto) then
      Exit;

  N := Length(FPins);
  SetLength(FPins, N + 1);
  FPins[N].CaminhoCompleto := FItens[RealIdx].CaminhoCompleto;
  FPins[N].NomeCurto := FItens[RealIdx].NomeArquivo;

  ThumbCopy := TBitmap.Create;
  ThumbCopy.PixelFormat := pf24bit;
  ThumbCopy.Width := 80;
  ThumbCopy.Height := 52;
  SetStretchBltMode(ThumbCopy.Canvas.Handle, HALFTONE);
  if FItens[RealIdx].ThumbBmp <> nil then
    StretchBlt(ThumbCopy.Canvas.Handle, 0, 0, 80, 52,
      FItens[RealIdx].ThumbBmp.Canvas.Handle, 0, 0,
      FItens[RealIdx].ThumbBmp.Width, FItens[RealIdx].ThumbBmp.Height, SRCCOPY)
  else if FImagemProcessadaBmp.Width > 0 then
    StretchBlt(ThumbCopy.Canvas.Handle, 0, 0, 80, 52,
      FImagemProcessadaBmp.Canvas.Handle, 0, 0,
      FImagemProcessadaBmp.Width, FImagemProcessadaBmp.Height, SRCCOPY);

  FPins[N].ThumbBmp := ThumbCopy;
  FpbPinTray.Invalidate;
end;

// Recurso 6: Modo Comparacao Lado a Lado no Telao (Split-Screen 2 Imagens)
procedure TFormVisualizadorImagens.btnCompararSplitClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  ProxIdx, RealIdx: Integer;
begin
  if FEstadoAjuste.ComparacaoSplitAtiva then
  begin
    FEstadoAjuste.ComparacaoSplitAtiva := False;
    AtualizarEstadoBotoesFerramentas;
    MarcarStageSujo(True);
    if ProjectionManager.EstaNoArComo(poImagem, Self) then
      SincronizarComTelao(True);
    Exit;
  end;

  // Se houver uma proxima imagem na grade e ainda nao tiver 2a imagem carregada, sugere ou abre dialogo
  if (FSegundaImagemBmp.Width <= 0) and (FSelVisIdx >= 0) and
     (FSelVisIdx + 1 <= High(FIndicesFiltrados)) then
  begin
    ProxIdx := FSelVisIdx + 1;
    RealIdx := FIndicesFiltrados[ProxIdx];
    if CarregarImagemMultiFormato(FItens[RealIdx].CaminhoCompleto, FSegundaImagemBmp) then
    begin
      Inc(FSegundaVersion);
      GerarMipmapReduzido(FSegundaImagemBmp, FSegundaMipBmp, 1280);
      FRenderCacheStage.InvalidarBase;
      FRenderCacheTelao.InvalidarBase;
      FStageBufferValido := False;
      FEstadoAjuste.ComparacaoSplitAtiva := True;
      FEstadoAjuste.CaminhoSegundaImagem := FItens[RealIdx].CaminhoCompleto;
      AtualizarEstadoBotoesFerramentas;
      MarcarStageSujo(True);
      if ProjectionManager.EstaNoArComo(poImagem, Self) then
        SincronizarComTelao(True);
      Exit;
    end;
  end;

  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Escolha a 2'#170' Imagem para Compara'#231#227'o Lado a Lado (ou clique com Bot'#227'o Direito na grade)';
    Dlg.Filter := 'Imagens (*.jpg;*.jpeg;*.png;*.webp;*.bmp;*.gif;*.tif)|*.jpg;*.jpeg;*.png;*.webp;*.bmp;*.gif;*.tif';
    if Dlg.Execute and CarregarImagemMultiFormato(Dlg.FileName, FSegundaImagemBmp) then
    begin
      Inc(FSegundaVersion);
      GerarMipmapReduzido(FSegundaImagemBmp, FSegundaMipBmp, 1280);
      FRenderCacheStage.InvalidarBase;
      FRenderCacheTelao.InvalidarBase;
      FStageBufferValido := False;
      FEstadoAjuste.ComparacaoSplitAtiva := True;
      FEstadoAjuste.CaminhoSegundaImagem := Dlg.FileName;
      AtualizarEstadoBotoesFerramentas;
      MarcarStageSujo(True);
      if ProjectionManager.EstaNoArComo(poImagem, Self) then
        SincronizarComTelao(True);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TFormVisualizadorImagens.btnAnteriorImgClick(Sender: TObject);
begin
  if FSelVisIdx > 0 then
    SelecionarItemVisivel(FSelVisIdx - 1, False);
end;

procedure TFormVisualizadorImagens.btnProximaImgClick(Sender: TObject);
begin
  if (FSelVisIdx >= 0) and (FSelVisIdx < High(FIndicesFiltrados)) then
    SelecionarItemVisivel(FSelVisIdx + 1, False);
end;

procedure TFormVisualizadorImagens.btnToolSelectClick(Sender: TObject);
var
  TagVal: Integer;
begin
  if not (Sender is TComponent) then Exit;
  TagVal := TComponent(Sender).Tag;
  if TagVal = Ord(tfLupa) then
  begin
    FEstadoAjuste.LupaAtiva := not FEstadoAjuste.LupaAtiva;
  end
  else
  begin
    FFerramentaAtiva := TTipoFerramentaProjecao(TagVal);
    FEstadoAjuste.SpotlightGlobal := (FFerramentaAtiva = tfSpotlight);
    FEstadoAjuste.LaserAtivo := (FFerramentaAtiva = tfLaser);
  end;
  AtualizarEstadoBotoesFerramentas;
  MarcarStageSujo(True);
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnZoomInClick(Sender: TObject);
begin
  DefinirAlvoZoom(FEstadoAjuste.AlvoZoomFactor * 1.28,
    FEstadoAjuste.AlvoPanCenterX, FEstadoAjuste.AlvoPanCenterY);
end;

procedure TFormVisualizadorImagens.btnZoomOutClick(Sender: TObject);
begin
  DefinirAlvoZoom(FEstadoAjuste.AlvoZoomFactor / 1.28,
    FEstadoAjuste.AlvoPanCenterX, FEstadoAjuste.AlvoPanCenterY);
end;

procedure TFormVisualizadorImagens.btnZoomResetClick(Sender: TObject);
begin
  DefinirAlvoZoom(1.0, 0.5, 0.5);
end;

// Recurso 9: Girar 90, Espelhar, Brilho +/-, Nitidez (Sharpen) e Fundo Blur
procedure TFormVisualizadorImagens.btnGirar90Click(Sender: TObject);
begin
  FEstadoAjuste.RotacaoGraus := (FEstadoAjuste.RotacaoGraus + 90) mod 360;
  ReprocessarImagemAtiva;
  FpbStageCanvas.Invalidate;
  FpbMetaBox.Invalidate;
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnFlipHClick(Sender: TObject);
begin
  FEstadoAjuste.FlipH := not FEstadoAjuste.FlipH;
  MarcarStageSujo(True);
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnBrilhoMaisClick(Sender: TObject);
begin
  FEstadoAjuste.BrilhoDelta := EnsureRange(FEstadoAjuste.BrilhoDelta + 15, -90, 90);
  FEstadoAjuste.ContrasteDelta := EnsureRange(FEstadoAjuste.ContrasteDelta + 6, -60, 60);
  ReprocessarImagemAtiva;
  FpbStageCanvas.Invalidate;
  FpbMetaBox.Invalidate;
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnBrilhoMenosClick(Sender: TObject);
begin
  FEstadoAjuste.BrilhoDelta := EnsureRange(FEstadoAjuste.BrilhoDelta - 15, -90, 90);
  FEstadoAjuste.ContrasteDelta := EnsureRange(FEstadoAjuste.ContrasteDelta - 6, -60, 60);
  ReprocessarImagemAtiva;
  FpbStageCanvas.Invalidate;
  FpbMetaBox.Invalidate;
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnNitidezClick(Sender: TObject);
begin
  FEstadoAjuste.NitidezAtiva := not FEstadoAjuste.NitidezAtiva;
  ReprocessarImagemAtiva;
  AtualizarEstadoBotoesFerramentas;
  FpbStageCanvas.Invalidate;
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnAmbientBlurClick(Sender: TObject);
begin
  FEstadoAjuste.AmbientBlurFundo := not FEstadoAjuste.AmbientBlurFundo;
  AtualizarEstadoBotoesFerramentas;
  MarcarStageSujo(True);
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelaoRapido(False);
end;

procedure TFormVisualizadorImagens.btnDesfazerAnotClick(Sender: TObject);
begin
  if FEstadoAjuste.QtdAnotacoes > 0 then
  begin
    if FEstadoAjuste.Anotacoes[FEstadoAjuste.QtdAnotacoes - 1].Tipo = tfPinoNumero then
      FEstadoAjuste.ProximoNumeroPino := Max(1, FEstadoAjuste.ProximoNumeroPino - 1);
    Dec(FEstadoAjuste.QtdAnotacoes);
    MarcarStageSujo(True);
    FpbMetaBox.Invalidate;
    if ProjectionManager.EstaNoArComo(poImagem, Self) then
      SincronizarComTelaoRapido(False);
  end;
end;

procedure TFormVisualizadorImagens.btnLimparAnotClick(Sender: TObject);
begin
  FEstadoAjuste.QtdAnotacoes := 0;
  FEstadoAjuste.ProximoNumeroPino := 1;
  FEstadoAjuste.RascunhoAtivo := False;
  FEstadoAjuste.SpotlightGlobal := False;
  FEstadoAjuste.LupaAtiva := False;
  FEstadoAjuste.LaserAtivo := False;
  FEstadoAjuste.BrilhoDelta := 0;
  FEstadoAjuste.ContrasteDelta := 0;
  FEstadoAjuste.NitidezAtiva := False;
  ReprocessarImagemAtiva;
  AtualizarEstadoBotoesFerramentas;
  FpbStageCanvas.Invalidate;
  FpbMetaBox.Invalidate;
  if ProjectionManager.EstaNoArComo(poImagem, Self) then
    SincronizarComTelaoRapido(False);
end;

// Recurso 12A: Salvar Preset de Marcacoes (.luimg)
procedure TFormVisualizadorImagens.btnSalvarPresetClick(Sender: TObject);
var
  RealIdx: Integer;
begin
  if FCaminhoImagemAtiva = '' then Exit;
  if SalvarPresetMarcacoesImagem(FCaminhoImagemAtiva, FEstadoAjuste) then
  begin
    if (FSelVisIdx >= 0) and (FSelVisIdx <= High(FIndicesFiltrados)) then
    begin
      RealIdx := FIndicesFiltrados[FSelVisIdx];
      FItens[RealIdx].TemPresetSalvo := True;
      FpbThumbGrid.Invalidate;
      FpbMetaBox.Invalidate;
    end;
    WebSucesso('Preset de marca'#231#245'es, zoom, pinos e legenda salvo em:' + #13#10 +
               CaminhoPresetParaImagem(FCaminhoImagemAtiva) + #13#10 +
               'Sempre que esta imagem for aberta, os destaques ser'#227'o carregados automaticamente!');
  end;
end;

// Recurso 12B: Exportar Imagem Anotada em Alta Definicao (.JPG / .BMP)
procedure TFormVisualizadorImagens.btnExportarImgClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  OutBmp: TBitmap;
  Jpg: TJPEGImage;
  DummyFit: TRect;
  W, H: Integer;
begin
  if (FImagemProcessadaBmp = nil) or (FImagemProcessadaBmp.Width <= 0) then Exit;

  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := 'Exportar Imagem com Destaques e Anota'#231#245'es';
    Dlg.Filter := 'Imagem JPEG (*.jpg)|*.jpg|Bitmap (*.bmp)|*.bmp';
    Dlg.DefaultExt := 'jpg';
    Dlg.FileName := ChangeFileExt(ExtractFileName(FCaminhoImagemAtiva), '_Destaque.jpg');
    if not Dlg.Execute then Exit;

    W := Max(1920, FImagemProcessadaBmp.Width);
    H := Max(1080, FImagemProcessadaBmp.Height);

    OutBmp := TBitmap.Create;
    try
      RenderizarQuadroAjusteInteligente(
        FImagemProcessadaBmp, FSegundaImagemBmp, OutBmp, FEstadoAjuste, W, H, DummyFit
      );

      if SameText(ExtractFileExt(Dlg.FileName), '.bmp') then
        OutBmp.SaveToFile(Dlg.FileName)
      else
      begin
        Jpg := TJPEGImage.Create;
        try
          Jpg.CompressionQuality := 95;
          Jpg.Assign(OutBmp);
          Jpg.SaveToFile(Dlg.FileName);
        finally
          Jpg.Free;
        end;
      end;

      WebSucesso('Imagem exportada com sucesso em:' + #13#10 + Dlg.FileName);
    finally
      OutBmp.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TFormVisualizadorImagens.btnCongelarTelaoClick(Sender: TObject);
begin
  FEstadoAjuste.CongelarTelao := not FEstadoAjuste.CongelarTelao;
  AtualizarEstadoBotoesFerramentas;
  FpbDockHeader.Invalidate;
  if (not FEstadoAjuste.CongelarTelao) and ProjectionManager.EstaNoArComo(poImagem, Self) then
    SincronizarComTelao(True);
end;

// Recurso 4: Legenda / Rotulo Instantaneo de Rodape (Lower-Third sobre a Foto)
procedure TFormVisualizadorImagens.btnAplicarLegendaClick(Sender: TObject);
var
  Txt: string;
  P: Integer;
begin
  Txt := Trim(FedtLegendaRodape.Text);
  P := Pos('|', Txt);
  if P > 0 then
  begin
    FEstadoAjuste.LegendaRodape := Trim(Copy(Txt, 1, P - 1));
    FEstadoAjuste.SublegendaRodape := Trim(Copy(Txt, P + 1, MaxInt));
  end
  else
  begin
    FEstadoAjuste.LegendaRodape := Txt;
    FEstadoAjuste.SublegendaRodape := '';
  end;

  MarcarStageSujo(True);
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelao(True);
end;

procedure TFormVisualizadorImagens.btnLimparLegendaClick(Sender: TObject);
begin
  FedtLegendaRodape.Text := '';
  FEstadoAjuste.LegendaRodape := '';
  FEstadoAjuste.SublegendaRodape := '';
  MarcarStageSujo(True);
  if ImagemSelecionadaEstaNoAr then
    SincronizarComTelao(True);
end;

procedure TFormVisualizadorImagens.edtLegendaKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnAplicarLegendaClick(nil);
  end;
end;

function TFormVisualizadorImagens.DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean;
var
  PtStage: TPoint;
  TW, TH: Integer;
  PanX, PanY: Double;
begin
  Result := True;
  PtStage := FpbStageCanvas.ScreenToClient(MousePos);
  if PtInRect(FpbStageCanvas.ClientRect, PtStage) then
  begin
    TW := Max(1, FImageFitRectStage.Right - FImageFitRectStage.Left);
    TH := Max(1, FImageFitRectStage.Bottom - FImageFitRectStage.Top);
    PanX := FEstadoAjuste.AlvoPanCenterX;
    PanY := FEstadoAjuste.AlvoPanCenterY;
    if FEstadoAjuste.AlvoZoomFactor < 1.15 then
    begin
      PanX := EnsureRange((PtStage.X - FImageFitRectStage.Left) / TW, 0.12, 0.88);
      PanY := EnsureRange((PtStage.Y - FImageFitRectStage.Top) / TH, 0.12, 0.88);
    end;
    DefinirAlvoZoom(FEstadoAjuste.AlvoZoomFactor * 1.25, PanX, PanY);
  end
  else
  begin
    if FScrollTopLinhas > 0 then
    begin
      Dec(FScrollTopLinhas);
      FpbThumbGrid.Invalidate;
    end;
  end;
end;

function TFormVisualizadorImagens.DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean;
var
  PtStage: TPoint;
  TotalLinhas: Integer;
begin
  Result := True;
  PtStage := FpbStageCanvas.ScreenToClient(MousePos);
  if PtInRect(FpbStageCanvas.ClientRect, PtStage) then
    btnZoomOutClick(nil)
  else
  begin
    TotalLinhas := (Length(FIndicesFiltrados) + Max(1, FColunasGrade) - 1) div Max(1, FColunasGrade);
    if FScrollTopLinhas < Max(0, TotalLinhas - FLinhasVisiveis) then
    begin
      Inc(FScrollTopLinhas);
      FpbThumbGrid.Invalidate;
    end;
  end;
end;

procedure TFormVisualizadorImagens.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // Atalho Global Ctrl+V para colar imagem direto da Area de Transferencia (Recurso 8)
  if (ssCtrl in Shift) and (Key = Ord('V')) and
     (ActiveControl <> FedtFiltroNome) and (ActiveControl <> FedtLegendaRodape) then
  begin
    Key := 0;
    btnColarClipboardClick(nil);
    Exit;
  end;

  if (ActiveControl = FedtFiltroNome) or (ActiveControl = FedtLegendaRodape) then
  begin
    if (Key = VK_RETURN) and (ActiveControl = FedtFiltroNome) then
    begin
      Key := 0;
      btnProjetarTelaoClick(nil);
    end;
    Exit;
  end;

  case Key of
    VK_LEFT:
      begin
        Key := 0;
        btnAnteriorImgClick(nil);
      end;
    VK_RIGHT:
      begin
        Key := 0;
        btnProximaImgClick(nil);
      end;
    VK_RETURN:
      begin
        Key := 0;
        btnProjetarTelaoClick(nil);
      end;
    VK_ESCAPE:
      begin
        Key := 0;
        btnFecharTelaoClick(nil);
      end;
    VK_ADD, 187:
      begin
        Key := 0;
        btnZoomInClick(nil);
      end;
    VK_SUBTRACT, 189:
      begin
        Key := 0;
        btnZoomOutClick(nil);
      end;
    Ord('0'):
      begin
        Key := 0;
        btnZoomResetClick(nil);
      end;
  end;
end;

procedure TFormVisualizadorImagens.RemotoProjetarAtual;
begin
  btnProjetarTelaoClick(nil);
end;

procedure TFormVisualizadorImagens.RemotoAplicarLaser(AAtivo: Boolean; ANormX, ANormY: Double);
begin
  FEstadoAjuste.LaserAtivo := AAtivo;
  if AAtivo then
    AtualizarPosicaoLaser(FEstadoAjuste, EnsureRange(ANormX, 0.0, 1.0), EnsureRange(ANormY, 0.0, 1.0));
  AtualizarEstadoBotoesFerramentas;
  SolicitarFrameTempoReal(False, ImagemSelecionadaEstaNoAr);
end;

procedure TFormVisualizadorImagens.RemotoAplicarZoomPan(AZoom, APanX, APanY: Double);
begin
  FEstadoAjuste.ZoomFactor := EnsureRange(AZoom, 1.0, 8.0);
  FEstadoAjuste.AlvoZoomFactor := FEstadoAjuste.ZoomFactor;
  FEstadoAjuste.PanCenterX := EnsureRange(APanX, 0.0, 1.0);
  FEstadoAjuste.PanCenterY := EnsureRange(APanY, 0.0, 1.0);
  FEstadoAjuste.AlvoPanCenterX := FEstadoAjuste.PanCenterX;
  FEstadoAjuste.AlvoPanCenterY := FEstadoAjuste.PanCenterY;
  SolicitarFrameTempoReal(True, ImagemSelecionadaEstaNoAr);
end;

procedure TFormVisualizadorImagens.RemotoDefinirLegenda(const ATexto: string);
begin
  if FedtLegendaRodape <> nil then
    FedtLegendaRodape.Text := Trim(ATexto);
  if Trim(ATexto) = '' then
    btnLimparLegendaClick(nil)
  else
    btnAplicarLegendaClick(nil);
end;

procedure TFormVisualizadorImagens.RemotoAlternarAmbientBlur;
begin
  btnAmbientBlurClick(nil);
end;

procedure TFormVisualizadorImagens.RemotoGirar90;
begin
  btnGirar90Click(nil);
end;

procedure TFormVisualizadorImagens.RemotoResetarZoom;
begin
  btnZoomResetClick(nil);
end;

procedure TFormVisualizadorImagens.RemotoPararTelao;
begin
  btnFecharTelaoClick(nil);
end;

end.
