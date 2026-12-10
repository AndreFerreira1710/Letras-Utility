unit uFormMaterias;

{==============================================================================
  Letras Utility - Estudio vMix Pro Broadcast (Materias Separadas)
  Engine 100% Nativa na GPU:
    - Media Foundation GPU (DXVA2 / EVR in-process via mfplay.dll)
    - DirectShow Enhanced Video Renderer (EVR in-process via evr.dll)
    - Zero VLC / Zero Windows Media Player / Zero Processos Externos.
  Recursos vMix Pro Completos:
    1. Transicoes Reais de Video na GPU (Crossfade/Dissolve, Wipe H, Wipe V, Cut, T-Bar, FTB)
    2. Mark In [ / Mark Out ], Slow-Motion / Velocidade (0.25x a 2.0x) e Frame Step (+1f)
    3. Preview e Program 100% Independentes e Simultaneos em GPU (incluindo espelho local)
    4. Aba e Motor de PlayList vMix (Auto-Play Sequencial, Reordenacao, Loop da Fila, Quick Play)
    5. 4 Canais de Overlay simultaneos (1: PIP Inf.Dir, 2: PIP Sup.Dir, 3: Lower Third, 4: PIP Sup.Esq)
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Menus, Jpeg, ActiveX, ShellAPI, Math,
  IB_Components, IB_Access, IB_Grid,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput, uWebToggle,
  uWebTrackBar, uWebGrid,
  uDirectShowPlayer, uTransicao, uVMixContracts, uWebController, uProjectionManager,
  uWebBrowserEngine;

const
  WM_MATERIA_THUMB_DONE     = WM_APP + 248;
  WM_MATERIA_NETCACHE_READY = WM_APP + 249;
  WM_MATERIA_START_MIRROR   = WM_APP + 250;
  WM_MATERIA_POST_SHOW      = WM_APP + 251;
  WM_MATERIA_PROCESS_DROP   = WM_APP + 252;

type
  TDeckViewMode = (dvmCards, dvmPlaylist, dvmMixer, dvmGrade);

  TMateriaCardItem = record
    ID: Integer;
    RecNo: Integer;
    Ordem: Integer;
    Titulo: string;
    Tipo: string;
    Caminho: string;
    Volume: Integer;
    AudioAtivo: Boolean;
    LoopAtivo: Boolean;
    DuracaoSeg: Integer;
    MarkInSeg: Integer;
    MarkOutSeg: Integer;
    VelocidadePct: Integer;
    AutoNext: Boolean;
    OverlayCanal: Integer;
    FonteSubTipo: string;
    ChromaAtivo: Boolean;
    ChromaCor: TColor;
    ChromaTol: Integer;
    AfvAtivo: Boolean;
    BusDestino: string;
    GanhoDb: Double;
    HasProFx: Boolean;
    HasKeying: Boolean;
    ArquivoOk: Boolean;
    ThumbBmp: TBitmap;
  end;

  TFormMaterias = class(TForm)
    pnlTop: TWebPanel;
    lblTitulo: TWebLabel;
    lblMonitor: TWebLabel;
    lblPlayer: TWebLabel;
    cboMonitores: TWebComboBox;
    cboPlayer: TWebComboBox;
    btnFullscreenTelao: TWebButton;
    btnFecharExibicao: TWebButton;
    pnlStudioDeck: TWebPanel;
    pnlMonitorPreview: TWebPanel;
    pnlHeaderPreview: TWebPanel;
    lblHeaderPreview: TWebLabel;
    lblPreviewTag: TWebLabel;
    pnlBoxPreview: TWebPanel;
    imgPreview: TImage;
    pnlFooterPreview: TWebPanel;
    lblPreview: TWebLabel;
    lblInfoItem: TWebLabel;
    btnMarkInPrev: TWebButton;
    btnMarkOutPrev: TWebButton;
    btnClearInOutPrev: TWebButton;
    btnStepPrev: TWebButton;
    btnRatePrev: TWebButton;
    lblTimePreview: TWebLabel;
    pbScrubPreview: TPaintBox;
    btnPlayPrev: TWebButton;
    btnStopPrev: TWebButton;
    btnReinicPrev: TWebButton;
    btnPrevRew5: TWebButton;
    btnPrevFwd5: TWebButton;
    tbVolPreview: TWebTrackBar;
    pnlCenterSwitcher: TWebPanel;
    btnExibir: TWebButton;
    btnCut: TWebButton;
    btnFade: TWebButton;
    btnTransStyle: TWebButton;
    btnPararLateral: TWebButton;
    pnlTBarBox: TWebPanel;
    lblTBarTitulo: TWebLabel;
    tbTBar: TWebTrackBar;
    lblFadeMs: TWebLabel;
    edtFadeMs: TWebEdit;
    lblFtbMs: TWebLabel;
    edtFtbMs: TWebEdit;
    chkFadeAudio: TWebToggle;
    chkLoopVideo: TWebToggle;
    chkAutoNext: TWebToggle;
    pnlTimecodeBox: TWebPanel;
    lblClockStudio: TWebLabel;
    lblTempoVideo: TWebLabel;
    pnlMonitorProgram: TWebPanel;
    pnlHeaderProgram: TWebPanel;
    lblHeaderProgram: TWebLabel;
    lblLiveBadge: TWebLabel;
    pnlBoxProgram: TWebPanel;
    imgProgram: TImage;
    pnlProgramVideo: TWebPanel;
    pnlFooterProgram: TWebPanel;
    lblInfoProgram: TWebLabel;
    btnStepProg: TWebButton;
    btnRateProg: TWebButton;
    lblTimeProgram: TWebLabel;
    pbScrubProgram: TPaintBox;
    btnPlayPauseVideo: TWebButton;
    btnStopVideo: TWebButton;
    btnReinicProg: TWebButton;
    btnRetroceder10: TWebButton;
    btnAvancar10: TWebButton;
    btnMudoVideo: TWebButton;
    tbVolumeVideo: TWebTrackBar;
    pnlBotoes: TWebPanel;
    btnAbaInputs: TWebButton;
    btnAbaPlaylist: TWebButton;
    btnAbaMixer: TWebButton;
    btnAbaGrade: TWebButton;
    btnAddImagem: TWebButton;
    btnAddVideo: TWebButton;
    btnRemover: TWebButton;
    btnLimparTodos: TWebButton;
    btnProjetarLateral: TWebButton;
    pnlCentral: TWebPanel;
    pnlCardsDeck: TWebPanel;
    pbCards: TPaintBox;
    pnlPlaylistDeck: TWebPanel;
    pbPlaylist: TPaintBox;
    pnlMixerDeck: TWebPanel;
    pbAudioMixer: TPaintBox;
    pnlGradeDeck: TWebPanel;
    grdMaterias: TWebGrid;
    dlgOpenImagem: TOpenDialog;
    dlgOpenVideo: TOpenDialog;
    tmrVideo: TTimer;
    tmrAudioVU: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnAtualizarMonitoresClick(Sender: TObject);
    procedure cboMonitoresChange(Sender: TObject);
    procedure cboPlayerChange(Sender: TObject);
    procedure btnAddImagemClick(Sender: TObject);
    procedure btnAddVideoClick(Sender: TObject);
    procedure btnRemoverClick(Sender: TObject);
    procedure btnLimparTodosClick(Sender: TObject);
    procedure btnExibirClick(Sender: TObject);
    procedure btnFecharExibicaoClick(Sender: TObject);
    procedure btnFullscreenTelaoClick(Sender: TObject);
    procedure grdMateriasDblClick(Sender: TObject);
    procedure grdMateriasKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnPlayPauseVideoClick(Sender: TObject);
    procedure btnStopVideoClick(Sender: TObject);
    procedure btnRetroceder10Click(Sender: TObject);
    procedure btnAvancar10Click(Sender: TObject);
    procedure tbPosicaoVideoChange(Sender: TObject);
    procedure tbVolumeVideoChange(Sender: TObject);
    procedure btnMudoVideoClick(Sender: TObject);
    procedure chkLoopVideoClick(Sender: TObject);
    procedure tmrVideoTimer(Sender: TObject);
    procedure btnCutClick(Sender: TObject);
    procedure btnFadeClick(Sender: TObject);
    procedure btnFTBClick(Sender: TObject);
    procedure tbTBarChange(Sender: TObject);
    procedure edtTransicaoExit(Sender: TObject);
    procedure edtTransicaoKeyPress(Sender: TObject; var Key: Char);
    procedure btnPlayPrevClick(Sender: TObject);
    procedure btnStopPrevClick(Sender: TObject);
    procedure btnReinicPrevClick(Sender: TObject);
    procedure btnPrevRew5Click(Sender: TObject);
    procedure btnPrevFwd5Click(Sender: TObject);
    procedure pbScrubPreviewPaint(Sender: TObject);
    procedure pbScrubPreviewMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubPreviewMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubPreviewMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tbVolPreviewChange(Sender: TObject);
    procedure pbScrubProgramPaint(Sender: TObject);
    procedure pbScrubProgramMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubProgramMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubProgramMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnReinicProgClick(Sender: TObject);
    procedure btnMarkInPrevClick(Sender: TObject);
    procedure btnMarkOutPrevClick(Sender: TObject);
    procedure btnClearInOutPrevClick(Sender: TObject);
    procedure btnStepPrevClick(Sender: TObject);
    procedure btnRatePrevClick(Sender: TObject);
    procedure btnStepProgClick(Sender: TObject);
    procedure btnRateProgClick(Sender: TObject);
    procedure btnTransStyleClick(Sender: TObject);
    procedure chkAutoNextClick(Sender: TObject);
    procedure btnAbaInputsClick(Sender: TObject);
    procedure btnAbaPlaylistClick(Sender: TObject);
    procedure btnAbaMixerClick(Sender: TObject);
    procedure btnAbaGradeClick(Sender: TObject);
    procedure pbCardsPaint(Sender: TObject);
    procedure pbCardsMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbCardsDblClick(Sender: TObject);
    procedure pbPlaylistPaint(Sender: TObject);
    procedure pbPlaylistMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbPlaylistDblClick(Sender: TObject);
    procedure pbAudioMixerPaint(Sender: TObject);
    procedure pbAudioMixerMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tmrAudioVUTimer(Sender: TObject);
  private
    FCarregando: Boolean;
    FInicializado: Boolean;
    FEmAjusteLayout: Boolean;
    FViewMode: TDeckViewMode;
    FFTBAtivo: Boolean;
    FFadeOldVol: Integer;
    FTBarCapturado: Boolean;
    FTBarAtualizando: Boolean;
    FTBarProgramVol: Integer;
    FTBarPreviewVol: Integer;
    FTransitionStyle: TVMixTransitionStyle;
    FAutoNextAtivo: Boolean;

    { Estado do Preview }
    FPreviewVideoAberto: Boolean;
    FPreviewPendenteLoad: Boolean;
    FEstaTocandoPreview: Boolean;
    FPosSegPreview: Double;
    FDurSegPreview: Double;
    FMarkInPreview: Double;
    FMarkOutPreview: Double;
    FRatePreview: Double;
    FLastSeekPrevTick: Cardinal;
    FDraggingScrubPrev: Boolean;
    FTipoPreviewAtivo: string;
    FCaminhoPreviewAtivo: string;
    FTituloPreviewAtivo: string;
    FIdPreviewAtivo: Integer;
    FRecNoPreviewAtivo: Integer;

    { Estado do Program }
    FDraggingScrubProg: Boolean;
    FTipoProgramAtivo: string;
    FCaminhoProgramAtivo: string;
    FTituloProgramAtivo: string;
    FIdProgramAtivo: Integer;
    FRecNoProgramAtivo: Integer;
    FMarkInProgram: Double;
    FMarkOutProgram: Double;
    FRateProgram: Double;

    { Medidores VU e Dock Lateral vMix 29 Pro }
    FVUMaster: Double;
    FVUInput: array[0..31] of Double;
    FLastAudioSnap: TVMixAudioSnapshot;
    pnlAudioDock: TWebPanel;
    pbAudioDock: TPaintBox;
    FDragAudioTarget: Integer;
    FDragAudioMixerFull: Boolean;
    FDragFaderTop: Integer;
    FDragFaderBot: Integer;
    FInputSoloId: Integer;

    { Categorias, Scroll Vertical e Barra Mestre vMix 29 Pro }
    pnlCategoryBar: TWebPanel;
    btnCatAll: TWebButton;
    btnCatVideo: TWebButton;
    btnCatImagem: TWebButton;
    btnCatCap: TWebButton;
    btnCatGtNdi: TWebButton;
    btnCardAddInput: TWebButton;
    btnCardSettings: TWebButton;
    edtBuscaCards: TWebEdit;
    FCategoryFilter: string;
    FCardSearchQuery: string;
    FCardsScrollY: Integer;
    FCardsContentH: Integer;
    FPlaylistScrollY: Integer;
    FPlaylistContentH: Integer;
    FMixerScrollX: Integer;
    FMixerContentW: Integer;
    FDragCardFromIdx: Integer;
    FDragCardOverIdx: Integer;
    FDragCardStartPt: TPoint;
    FDraggingCard: Boolean;
    FContextCardIdx: Integer;
    pmCardContext: TPopupMenu;

    btnTransSlot: array[1..4] of TWebButton;
    btnCenterOvl: array[1..4] of TWebButton;
    pbTBarVertical: TPaintBox;
    FTBarDragging: Boolean;
    FTBarInvertido: Boolean;
    FTmrTriggerDelay: TTimer;
    FPendingTrigger: TInputTriggerRule;
    FPendingTriggerPhase: Integer;
    FPendingTriggerSourceId: Integer;

    pnlVmixBottomBar: TWebPanel;
    btnVmAddInput: TWebButton;
    btnVmRecord: TWebButton;
    btnVmExternal: TWebButton;
    btnVmFullScr: TWebButton;
    btnVmStream: TWebButton;
    btnVmReplay: TWebButton;
    btnVmPlayList: TWebButton;
    btnVmOverlay: TWebButton;
    btnVmPtz: TWebButton;
    btnVmGt: TWebButton;
    btnVmMultiView: TWebButton;
    btnVmAudioDock: TWebButton;
    btnVmClocks: TWebButton;
    btnVmConfig: TWebButton;

    { Barra Live de Controle Web Browser no Monitor Program }
    pnlWebBarProg: TWebPanel;
    btnWebBack: TWebButton;
    btnWebFwd: TWebButton;
    btnWebReload: TWebButton;
    edtWebUrlBar: TWebEdit;
    btnWebGo: TWebButton;
    btnWebMouse: TWebButton;
    btnWebKb: TWebButton;
    btnWebZoomOut: TWebButton;
    btnWebZoomIn: TWebButton;
    btnWebPopout: TWebButton;

    { Host + Barra Interativa Web Browser no Monitor Preview }
    FWebBrowserPreview: TVMixWebBrowserHost;
    FWebPreviewIdMateria: Integer;
    FWebPreviewMuted: Boolean;
    pnlWebBarPrev: TWebPanel;
    btnPrevWebBack: TWebButton;
    btnPrevWebFwd: TWebButton;
    btnPrevWebReload: TWebButton;
    edtPrevWebUrl: TWebEdit;
    btnPrevWebGo: TWebButton;
    btnPrevWebMouse: TWebButton;
    btnPrevWebKb: TWebButton;
    btnPrevWebAudio: TWebButton;
    btnPrevWebPopout: TWebButton;

    FLastCpuKernel: Int64;
    FLastCpuUser: Int64;
    FLastCpuTick: Cardinal;
    FCpuUsagePct: Double;
    FTriggerDepth: Integer;

    { Players GPU Nativos (Preview independente + Espelho Zero-Double-Decode do Program) }
    FPnlPreviewVideo: TPanel;
    FDSPlayerPreview: TDirectShowPlayer;
    FDSPlayerProgramMirror: TDirectShowPlayer;
    FMirrorBmp: TBitmap;
    FMirrorAtivo: Boolean;
    FLastMirrorFrameTick: Cardinal;
    FSuprimirAutoLoadPreviewVideo: Boolean;
    FMirrorGen: Integer;
    FMirrorPendingPath: string;
    FMirrorPendingStartSec: Integer;
    FNetSyncBaseTitle: string;
    FPendingNetTakeId: Integer;
    FPendingNetTakeCut: Boolean;
    FPendingNetTakeStyle: TVMixTransitionStyle;
    FPendingNetTakeMs: Integer;

    { Cache de Entradas e Miniaturas }
    FListaCache: array of TMateriaCardItem;
    FThumbPaths: TStringList;
    FThumbBitmaps: TList;
    FDurPaths: TStringList;
    FThumbPending: TStringList;
    FThumbGen: Integer;

    { Fade de Audio Nao-Bloqueante }
    FTmrAudioFade: TTimer;
    FAudioFadeAtivo: Boolean;
    FAudioFadeInicioVol: Integer;
    FAudioFadeAlvoVol: Integer;
    FAudioFadeDuracaoMs: Integer;
    FAudioFadeInicioTick: Cardinal;
    FAudioFadeDualCrossfade: Boolean;
    FAudioFadeOutInicioVol: Integer;
    FLastDuckFactor: Double;

    { Barra Studio Pro (Releases 9..13) }
    pnlStudioTools: TWebPanel;
    btnNovaCaptura: TWebButton;
    btnTitulosGC: TWebButton;
    btnMultiView: TWebButton;
    btnPresetsCulto: TWebButton;
    btnStreamRec: TWebButton;
    btnPtzWebMidi: TWebButton;
    btnDuckingToggle: TWebButton;
    btnHealthCheck: TWebButton;
    btnSafeLock: TWebButton;
    btnAtemDsk: TWebButton;
    FMenuAtemDsk: TPopupMenu;
    FLiveSafeLock: Boolean;
    FBtnAddAgenda: TWebButton;
    lblStudioStatusBar: TWebLabel;
    FWebSnapshotTick: Integer;

    { Sincronizacao Thread-Safe do Cache de Materias }
    FCacheLock: TRTLCriticalSection;
    FSincronizando: Boolean;

    { Drag & Drop Nativo Estilo vMix (OLE IDropTarget + Fallback WM_DROPFILES UIPI) }
    FOleDropInited: Boolean;
    FOleDropRegistered: Boolean;
    FDropTargetObj: TObject;
    FDropTargetIntf: IDropTarget;
    FPendingDropPaths: array of WideString;
    FPendingDropOnPreview: Boolean;
    FDropHoverAtivo: Boolean;
    FDropHoverQtd: Integer;
    FDropHoverPreview: Boolean;

    procedure WMDropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
    procedure WMMateriaProcessDrop(var Msg: TMessage); message WM_MATERIA_PROCESS_DROP;
    procedure RegistrarAceiteDragDropJanela;
    procedure RevogarAceiteDragDropJanela;
    procedure AtualizarHoverDrop(AAtivo: Boolean; AQtdValidos: Integer; const AScreenPt: TPoint);
    procedure EnfileirarDropDeHDrop(AhDrop: THandle; const AScreenPt: TPoint; ATemScreenPt: Boolean);
    procedure DesenharOverlayDropZone(ACanvas: TCanvas; const ARect: TRect);

    procedure WMVmixWebAction(var Msg: TMessage); message WM_VMIX_WEB_ACTION;
    procedure WMMateriaThumbDone(var Msg: TMessage); message WM_MATERIA_THUMB_DONE;
    procedure WMMateriaNetCacheReady(var Msg: TMessage); message WM_MATERIA_NETCACHE_READY;
    procedure WMMateriaStartMirror(var Msg: TMessage); message WM_MATERIA_START_MIRROR;
    procedure WMMateriaPostShow(var Msg: TMessage); message WM_MATERIA_POST_SHOW;
    function PrepararMidiaLocalAntesDeProjetar(const ACaminho, ATitulo: string;
      ATimeoutMs: Cardinal; out ALocalPath: string): Boolean;
    procedure AgendarPrefetchRedeLista;
    procedure AgendarEspelhoProgramLocal(const ACaminho: string; AStartSec: Integer);
    procedure FormStudioKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnNovaCapturaClick(Sender: TObject);
    procedure btnTitulosGCClick(Sender: TObject);
    procedure btnMultiViewClick(Sender: TObject);
    procedure btnPresetsCultoClick(Sender: TObject);
    procedure btnStreamRecClick(Sender: TObject);
    procedure btnPtzWebMidiClick(Sender: TObject);
    procedure btnDuckingToggleClick(Sender: TObject);
    procedure btnHealthCheckClick(Sender: TObject);
    procedure btnSafeLockClick(Sender: TObject);
    procedure btnAtemDskClick(Sender: TObject);
    procedure OnAtemStateChanged(Sender: TObject);
    procedure edtBuscaCardsChange(Sender: TObject);
    procedure edtBuscaCardsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pbCardsMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbCardsMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    function HitTestCardIndex(X, Y: Integer; out ACardR: TRect): Integer;
    procedure ReordenarCardPorDrag(AFromIdx, AToIdx: Integer);
    procedure ConstruirMenuContextoCards;
    procedure OnCardCtxAction(Sender: TObject);
    function VerificarSafeLockDestrutivo(const AAcaoDesc: string): Boolean;
    procedure btnAddAgendaClick(Sender: TObject);
    procedure OnExecutarAcaoRemotaOuAtalho(const AAcao, AParam: string);
    procedure OnProjectionEncerrada(Sender: TObject; ANovoDono: TProgramOwner);
    procedure OnPresetCultoRecarregado(Sender: TObject);
    procedure PublicarSnapshotWeb;
    procedure AtualizarTextoDuckingStatus;
    procedure AtualizarCaptionsSlotsTransicao;
    procedure AtualizarBotoesBarraPro;
    procedure AplicarFiltroCategoria(const ACat: string);
    procedure btnCatFiltroClick(Sender: TObject);
    procedure btnCardAddInputClick(Sender: TObject);
    procedure btnCardSettingsClick(Sender: TObject);
    procedure btnTransSlotClick(Sender: TObject);
    procedure btnTransSlotMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnCenterOvlClick(Sender: TObject);
    procedure pbTBarVerticalPaint(Sender: TObject);
    procedure pbTBarVerticalMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbTBarVerticalMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbTBarVerticalMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure AtualizarTBarPorCoordenada(Y: Integer);
    procedure FormStudioMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure pbAudioDockPaint(Sender: TObject);
    procedure pbAudioDockMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbAudioDockMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbAudioDockMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbAudioMixerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbAudioMixerMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnVmRecordClick(Sender: TObject);
    procedure btnVmExternalClick(Sender: TObject);
    procedure btnVmReplayClick(Sender: TObject);
    procedure btnVmPlayListClick(Sender: TObject);
    procedure btnVmOverlayClick(Sender: TObject);
    procedure btnVmAudioDockClick(Sender: TObject);
    procedure btnVmClocksClick(Sender: TObject);
    procedure btnVmConfigClick(Sender: TObject);

    procedure pnlProgramVideoResize(Sender: TObject);
    procedure AtualizarBarraWebBrowserProgram;
    procedure OnFormExibicaoWebState(Sender: TObject);
    procedure btnWebBackClick(Sender: TObject);
    procedure btnWebFwdClick(Sender: TObject);
    procedure btnWebReloadClick(Sender: TObject);
    procedure btnWebGoClick(Sender: TObject);
    procedure edtWebUrlBarKeyPress(Sender: TObject; var Key: Char);
    procedure btnWebMouseClick(Sender: TObject);
    procedure btnWebKbClick(Sender: TObject);
    procedure btnWebZoomOutClick(Sender: TObject);
    procedure btnWebZoomInClick(Sender: TObject);
    procedure btnWebPopoutClick(Sender: TObject);

    procedure FecharWebBrowserPreview;
    procedure pnlPreviewVideoResize(Sender: TObject);
    procedure AtualizarBarraWebBrowserPreview;
    procedure OnPreviewWebState(Sender: TObject);
    procedure btnPrevWebBackClick(Sender: TObject);
    procedure btnPrevWebFwdClick(Sender: TObject);
    procedure btnPrevWebReloadClick(Sender: TObject);
    procedure btnPrevWebGoClick(Sender: TObject);
    procedure edtPrevWebUrlKeyPress(Sender: TObject; var Key: Char);
    procedure btnPrevWebMouseClick(Sender: TObject);
    procedure btnPrevWebKbClick(Sender: TObject);
    procedure btnPrevWebAudioClick(Sender: TObject);
    procedure btnPrevWebPopoutClick(Sender: TObject);

    function ItemPassaFiltro(const AItem: TMateriaCardItem): Boolean;
    procedure CalcularFlagsProCard(AIdMateria: Integer; ADbChroma: Boolean; out AHasFx, AHasKey: Boolean);
    procedure ExecutarTransicaoComEstilo(AStyle: TVMixTransitionStyle; ADurMs: Integer);
    procedure AbrirConfigEntradaPorCacheIdx(AIdxCache: Integer);
    procedure AplicarPerfilEntradaNoProgram(AIdMateria: Integer; AExecutarTriggerIn: Boolean);
    procedure AplicarVolumeEfetivoProgram(AIgnorarFadeAtivo: Boolean = False);
    procedure ExecutarAcaoTriggerFase(const ATrig: TInputTriggerRule; APhase: Integer; ASourceId: Integer = 0);
    procedure OnTmrTriggerDelay(Sender: TObject);
    procedure ProjetarEntradaLiveNdiOmt(const ATitulo, ACaminho: string; AUsarTelao: Boolean);
    procedure AtualizarCpuProcesso;
    procedure DesenharCanalAudioVMix(C: TCanvas; const StripR: TRect; const Titulo: string;
      VuL, VuR, GainDb: Double; Muted, Solo, HasSoloCol, Afv, IsMaster, Compact: Boolean;
      const SubTag, FootTag: string; AccentCol: TColor);
    procedure AplicarMouseFaderAudio(ADragTarget, Y, FaderTop, FaderBottom: Integer);

    procedure InicializarEstudioVMix;
    function ObterBackendSelecionado: TVMixPlayerBackend;
    function ProximaVelocidadeVMix(ARateAtual: Double): Double;
    function NomeEstiloTransicao(AStyle: TVMixTransitionStyle): string;
    procedure SalvarParametrosVMixNoBanco(ARecNo: Integer; AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
    procedure SalvarParametrosVMixPorId(AIdMateria, AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
    function PosicionarDatasetPorId(AIdMateria: Integer): Boolean;
    procedure MoverItemPlaylist(AIdxCache, ADelta: Integer);
    procedure IrParaItemPlaylist(ADelta: Integer);
    function ObterIndiceCachePorId(AIdMateria: Integer): Integer;
    function ObterIndiceCachePorRecNo(ARecNo: Integer): Integer;
    function ObterIndiceCachePorTitulo(const ATitulo: string): Integer;
    procedure AcionarAutoPlayProximoItem;

    procedure CarregarMonitores;
    procedure AjustarLayoutMonitores;
    procedure AtualizarPreviewItem;
    procedure ExibirItemAtual;
    procedure DataSetAfterScroll(IB_Dataset: TIB_Dataset);
    procedure SetViewMode(AMode: TDeckViewMode);
    procedure InvalidarDeckAtivo;
    procedure DesenharCardMonitor(AImage: TImage; const Titulo, Caminho: string;
      ArquivoValido, ModoProgram: Boolean);

    function FormatarTempoSegundos(TotalSeg: Double): string;
    function FormatarTempoCurto(TotalSeg: Double): string;
    function FormatarTempoTriplo(PosSeg, DurSeg: Double): string;
    function ValidarArquivoMidia(const Caminho: string; out MsgErro: string): Boolean;

    procedure GarantirContainerPreview;
    procedure IniciarPlayerPreview(const Caminho: string; StartSec: Integer = 0);
    procedure CarregarPreviewVideoPausado(const Caminho: string; StartSec: Double = 0);
    procedure RenderizarImagemNoMonitor(AImage: TImage; const Titulo, Caminho: string; ModoProgram: Boolean);
    procedure PararPlayerPreview;
    procedure PausarOuContinuarPreview;
    procedure DefinirPosicaoPreview(Segundos: Double);
    procedure DefinirVolumePreview(Vol0a100: Integer);
    procedure AtualizarEstadoPreview;
    procedure SincronizarDuracaoPreviewObtida(AIdMateria: Integer; const ACaminho: string; ADurSeg: Double);

    procedure IniciarEspelhoProgramLocal(const Caminho: string; StartSec: Integer = 0);
    procedure PararEspelhoProgramLocal;
    procedure ComandoEspelhoProgramLocal(const Cmd: string);

    procedure LimparThumbsCache;
    function MontarChaveThumb(AIdMateria: Integer; const ACaminho: string): string;
    function ExtrairThumbEInfoShell(const Caminho, Tipo: string; out DurSeg: Integer): TBitmap;
    function ObterThumbCache(const Caminho, Tipo: string): TBitmap;
    function ObterThumbCachePorID(AIdMateria: Integer; const Caminho, Tipo: string; ANeedsDur: Boolean = False): TBitmap;
    function ObterDuracaoCachePorID(AIdMateria: Integer; const Caminho: string): Integer;
    function ObterDuracaoCache(const Caminho: string): Integer;
    procedure SolicitarThumbAsync(AIdMateria: Integer; const ACaminho, ATipo: string; ANeedsDur: Boolean);
    procedure RequisitarThumbsEDuracoesPendentes;
    procedure IniciarFadeAudioAsync(AVolInicio, AVolAlvo, ADuracaoMs: Integer);
    procedure IniciarFadeAudioDualAsync(AVolOutInicio, AVolInInicio, AVolInAlvo, ADuracaoMs: Integer);
    procedure OnTimerAudioFade(Sender: TObject);
    procedure SincronizarCacheMaterias;
    procedure DesenharBitmapProporcional(ACanvas: TCanvas; const DestR: TRect; ABmp: TBitmap);
    function BuildGtPayloadFromCaminho(const ATitulo, ACaminho: string): TGtTitlePayload;
    procedure IniciarGravacaoRemotaSemModal;
  protected
    procedure CreateWnd; override;
    procedure DestroyWindowHandle; override;
  public
    destructor Destroy; override;
    procedure GarantirListaCarregadaLeve;
    procedure DefinirTransicaoRemota(const AStyleStr: string; ADuracaoMs: Integer = 0);
    procedure ExecutarTakeTransicaoRemota(const AStyleStr: string = ''; ADuracaoMs: Integer = 0);
    procedure SelecionarMateriaPorID(AIdMateria: Integer; ARemotoRapido: Boolean = False);
    procedure RecarregarListaRemota;
    procedure ProjetarMateriaPorIDRemoto(AIdMateria: Integer; AUsarCut: Boolean = False;
      const AStyleStr: string = ''; ADuracaoMs: Integer = 0);
    function CopiarAmostraEntradaParaBitmap(AIdMateria: Integer; const ACaminho, ATipo: string; ADest: TBitmap): Boolean;
  end;

var
  FormMaterias: TFormMaterias;

implementation

uses
  udmDados, uFormExibicao, uAudioMixer, uCaptureDevice, uStreamRecorder,
  uShortcutsMidi, uNdiOmtBridge, uVMixDialogs, uHistoricoCultoService,
  uMediaNetCache, uGtTitler, uFormAgendaCulto, uWebDialog, uAtemSwitcher, FileCtrl;

{$R *.dfm}

const
  CLSID_ShellItem: TGUID = '{9AC9FBE1-E0A2-4AD6-B4EE-E212013EA917}';
  IID_IShellItemImageFactory: TGUID = '{BCC18B79-BA16-442F-80C4-8A59C30C463B}';
  IID_IPropertyStore: TGUID = '{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}';
  FMTID_MediaDuration: TGUID = '{64440490-4C8B-11D1-8B70-080036B11A03}';
  SIIGBF_RESIZETOFIT = $00000000;
  SIIGBF_THUMBNAILONLY = $00000008;
  GP_PIXELFORMAT_32BPPARGB = $0026200A;

type
  IShellItemImageFactory = interface(IUnknown)
    ['{BCC18B79-BA16-442F-80C4-8A59C30C463B}']
    function GetImage(size: TSize; flags: Integer; out phbm: HBITMAP): HResult; stdcall;
  end;

  TThumbPropKey = packed record
    fmtid: TGUID;
    pid: DWORD;
  end;
  PThumbPropKey = ^TThumbPropKey;

  TThumbPropVar = packed record
    vt: Word;
    wReserved1: Word;
    wReserved2: Word;
    wReserved3: Word;
    hVal: Int64;
  end;

  IPropertyStore = interface(IUnknown)
    ['{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}']
    function GetCount(out cProps: DWORD): HResult; stdcall;
    function GetAt(iProp: DWORD; out pkey: TThumbPropKey): HResult; stdcall;
    function GetValue(const key: TThumbPropKey; out pv: TThumbPropVar): HResult; stdcall;
    function SetValue(const key: TThumbPropKey; const propvar: TThumbPropVar): HResult; stdcall;
    function Commit: HResult; stdcall;
  end;

  TSHCreateItemFromParsingName = function(pszPath: PWideChar; const pbc: IBindCtx;
    const riid: TIID; out ppv): HResult; stdcall;
  TSHGetPropertyStoreFromParsingName = function(pszPath: PWideChar; const pbc: IBindCtx;
    flags: DWORD; const riid: TIID; out ppv): HResult; stdcall;

  TMateriaThumbPayload = class
  public
    IdMateria: Integer;
    Chave: string;
    Caminho: string;
    Tipo: string;
    HBmp: HBITMAP;
    DurSeg: Integer;
  end;

  TThumbJob = class
  public
    OwnerWnd: HWND;
    Gen: Integer;
    IdMateria: Integer;
    Chave: string;
    Caminho: string;
    Tipo: string;
    NeedsDur: Boolean;
    ProbeExe: string;
    FFmpegExe: string;
  end;

  TMateriaThumbThread = class(TThread)
  protected
    procedure ProcessarJob(AJob: TThumbJob);
    procedure Execute; override;
  public
    constructor Create;
  end;

const
  MAX_THUMB_WORKERS = 2;

var
  G_ThumbGdipCS: TRTLCriticalSection;
  G_ThumbQueueCS: TRTLCriticalSection;
  G_ThumbQueue: TList = nil;
  G_ThumbCSAlive: Boolean = False;
  G_ThumbShuttingDown: Boolean = False;
  G_ThumbWorkersAtivos: Integer = 0;
  G_ThumbGdipInitTried: Boolean = False;
  G_ThumbGdipReady: Boolean = False;
  G_ThumbCreateBmpFile: function(filename: PWideChar; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbCreateBmpStream: function(stream: IStream; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbGetImgWidth: function(image: Pointer; out width: Cardinal): Integer; stdcall = nil;
  G_ThumbGetImgHeight: function(image: Pointer; out height: Cardinal): Integer; stdcall = nil;
  G_ThumbCreateScan0: function(width, height, stride, format: Integer; scan0: Pointer; out bitmap: Pointer): Integer; stdcall = nil;
  G_ThumbGetImgGfx: function(image: Pointer; out graphics: Pointer): Integer; stdcall = nil;
  G_ThumbGfxClear: function(graphics: Pointer; color: Cardinal): Integer; stdcall = nil;
  G_ThumbSetInterp: function(graphics: Pointer; mode: Integer): Integer; stdcall = nil;
  G_ThumbDrawImgRectI: function(graphics, image: Pointer; x, y, width, height: Integer): Integer; stdcall = nil;
  G_ThumbCreateHBmp: function(bitmap: Pointer; out hbmReturn: HBITMAP; background: Cardinal): Integer; stdcall = nil;
  G_ThumbDelGfx: function(graphics: Pointer): Integer; stdcall = nil;
  G_ThumbDisposeImg: function(image: Pointer): Integer; stdcall = nil;

function GarantirGdiPlusThumbApi: Boolean;
var
  HMod: HMODULE;
begin
  if G_ThumbShuttingDown then
  begin
    Result := False;
    Exit;
  end;
  if not G_ThumbGdipInitTried then
  begin
    G_ThumbGdipInitTried := True;
    if InitGdiPlus then
    begin
      HMod := GetModuleHandle('gdiplus.dll');
      if HMod = 0 then
        HMod := LoadLibrary('gdiplus.dll');
      if HMod <> 0 then
      begin
        @G_ThumbCreateBmpFile := GetProcAddress(HMod, 'GdipCreateBitmapFromFile');
        @G_ThumbCreateBmpStream := GetProcAddress(HMod, 'GdipCreateBitmapFromStream');
        @G_ThumbGetImgWidth := GetProcAddress(HMod, 'GdipGetImageWidth');
        @G_ThumbGetImgHeight := GetProcAddress(HMod, 'GdipGetImageHeight');
        @G_ThumbCreateScan0 := GetProcAddress(HMod, 'GdipCreateBitmapFromScan0');
        @G_ThumbGetImgGfx := GetProcAddress(HMod, 'GdipGetImageGraphicsContext');
        @G_ThumbGfxClear := GetProcAddress(HMod, 'GdipGraphicsClear');
        @G_ThumbSetInterp := GetProcAddress(HMod, 'GdipSetInterpolationMode');
        @G_ThumbDrawImgRectI := GetProcAddress(HMod, 'GdipDrawImageRectI');
        @G_ThumbCreateHBmp := GetProcAddress(HMod, 'GdipCreateHBITMAPFromBitmap');
        @G_ThumbDelGfx := GetProcAddress(HMod, 'GdipDeleteGraphics');
        @G_ThumbDisposeImg := GetProcAddress(HMod, 'GdipDisposeImage');
        G_ThumbGdipReady := Assigned(G_ThumbCreateBmpFile) and Assigned(G_ThumbGetImgWidth) and
          Assigned(G_ThumbGetImgHeight) and Assigned(G_ThumbCreateScan0) and
          Assigned(G_ThumbGetImgGfx) and Assigned(G_ThumbGfxClear) and
          Assigned(G_ThumbDrawImgRectI) and Assigned(G_ThumbCreateHBmp) and
          Assigned(G_ThumbDelGfx) and Assigned(G_ThumbDisposeImg);
      end;
    end;
  end;
  Result := G_ThumbGdipReady;
end;

function CarregarArquivoParaStreamMemoria(const ACaminho: string; out AStm: IStream): Boolean;
const
  MAX_STREAM_IMG = 64 * 1024 * 1024;
  CHUNK_SZ       = 512 * 1024;
var
  hFile: THandle;
  SizeLo, SizeHi, Rem, ToRead, Got: DWORD;
  HMem: HGLOBAL;
  P: PByte;
  OkRead: Boolean;
begin
  Result := False;
  AStm := nil;
  if Trim(ACaminho) = '' then Exit;

  hFile := CreateFileW(PWideChar(WideString(ACaminho)), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
    OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, 0);
  if hFile = INVALID_HANDLE_VALUE then Exit;

  try
    SizeHi := 0;
    SizeLo := GetFileSize(hFile, @SizeHi);
    if (SizeLo = INVALID_FILE_SIZE) or (SizeHi <> 0) or (SizeLo = 0) or (SizeLo > MAX_STREAM_IMG) then
      Exit;

    HMem := GlobalAlloc(GMEM_MOVEABLE, SizeLo);
    if HMem = 0 then Exit;

    OkRead := False;
    P := GlobalLock(HMem);
    if P <> nil then
    try
      Rem := SizeLo;
      OkRead := True;
      while Rem > 0 do
      begin
        if Rem > CHUNK_SZ then ToRead := CHUNK_SZ else ToRead := Rem;
        Got := 0;
        if (not ReadFile(hFile, P^, ToRead, Got, nil)) or (Got = 0) then
        begin
          OkRead := False;
          Break;
        end;
        Inc(P, Got);
        Dec(Rem, Got);
      end;
    finally
      GlobalUnlock(HMem);
    end;

    if OkRead and Succeeded(CreateStreamOnHGlobal(HMem, True, AStm)) and (AStm <> nil) then
      Result := True
    else
      GlobalFree(HMem);
  finally
    CloseHandle(hFile);
  end;
end;

function ExtrairThumbImagemGdipHBmp(const ACaminho: string; MaxW, MaxH: Integer): HBITMAP;
var
  WPath: WideString;
  SrcImg, DstImg, Gfx: Pointer;
  OrigW, OrigH: Cardinal;
  TW, TH: Integer;
  Scale: Double;
  HBmp: HBITMAP;
  MemStm: IStream;
  HasMemStm: Boolean;
begin
  Result := 0;
  if G_ThumbShuttingDown or (not G_ThumbCSAlive) then Exit;
  if Trim(ACaminho) = '' then Exit;
  if (MaxW <= 0) or (MaxH <= 0) then Exit;

  { Le os bytes do arquivo FORA da secao critica GDI+ para nunca travar outras threads em I/O SMB }
  MemStm := nil;
  HasMemStm := CarregarArquivoParaStreamMemoria(ACaminho, MemStm);
  if (not HasMemStm) and (not ArquivoExisteFast(ACaminho)) then Exit;

  EnterCriticalSection(G_ThumbGdipCS);
  try
    if not GarantirGdiPlusThumbApi then Exit;

    WPath := ACaminho;
    SrcImg := nil;
    DstImg := nil;
    Gfx := nil;
    try
      if HasMemStm and Assigned(G_ThumbCreateBmpStream) then
      begin
        if G_ThumbCreateBmpStream(MemStm, SrcImg) <> 0 then
          SrcImg := nil;
      end;
      if SrcImg = nil then
      begin
        if (G_ThumbCreateBmpFile(PWideChar(WPath), SrcImg) <> 0) or (SrcImg = nil) then Exit;
      end;

      OrigW := 0;
      OrigH := 0;
      G_ThumbGetImgWidth(SrcImg, OrigW);
      G_ThumbGetImgHeight(SrcImg, OrigH);
      if (OrigW = 0) or (OrigH = 0) then Exit;

      Scale := Min(MaxW / OrigW, MaxH / OrigH);
      if Scale > 1.0 then Scale := 1.0;
      TW := Max(1, Round(OrigW * Scale));
      TH := Max(1, Round(OrigH * Scale));

      if (G_ThumbCreateScan0(TW, TH, 0, GP_PIXELFORMAT_32BPPARGB, nil, DstImg) <> 0) or (DstImg = nil) then
        Exit;

      if (G_ThumbGetImgGfx(DstImg, Gfx) <> 0) or (Gfx = nil) then
        Exit;

      G_ThumbGfxClear(Gfx, $FF0A0F1C);
      if Assigned(G_ThumbSetInterp) then
        G_ThumbSetInterp(Gfx, 7);
      G_ThumbDrawImgRectI(Gfx, SrcImg, 0, 0, TW, TH);

      HBmp := 0;
      if (G_ThumbCreateHBmp(DstImg, HBmp, $FF0A0F1C) = 0) and (HBmp <> 0) then
        Result := HBmp;
    finally
      if Gfx <> nil then G_ThumbDelGfx(Gfx);
      if DstImg <> nil then G_ThumbDisposeImg(DstImg);
      if SrcImg <> nil then G_ThumbDisposeImg(SrcImg);
      MemStm := nil;
    end;
  finally
    LeaveCriticalSection(G_ThumbGdipCS);
  end;
end;

function ProbeDuracaoShellProperty(const ACaminho: string): Double;
var
  Shell32Handle: HMODULE;
  SHGetPropStore: TSHGetPropertyStoreFromParsingName;
  Store: IPropertyStore;
  WPath: WideString;
  PK: TThumbPropKey;
  PV: TThumbPropVar;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not FileExists(ACaminho)) then Exit;

  Shell32Handle := GetModuleHandle('shell32.dll');
  if Shell32Handle = 0 then
    Shell32Handle := LoadLibrary('shell32.dll');
  if Shell32Handle = 0 then Exit;

  @SHGetPropStore := GetProcAddress(Shell32Handle, 'SHGetPropertyStoreFromParsingName');
  if not Assigned(SHGetPropStore) then Exit;

  WPath := ACaminho;
  if Succeeded(SHGetPropStore(PWideChar(WPath), nil, 0, IID_IPropertyStore, Store)) and (Store <> nil) then
  try
    PK.fmtid := FMTID_MediaDuration;
    PK.pid := 3;
    FillChar(PV, SizeOf(PV), 0);
    if Succeeded(Store.GetValue(PK, PV)) then
    begin
      if ((PV.vt = 20) or (PV.vt = 21)) and (PV.hVal > 0) then
        Result := PV.hVal / 10000000.0;
    end;
  finally
    Store := nil;
  end;
end;

function ProbeDuracaoFFprobeExe(const AProbeExe, ACaminho: string): Double;
var
  Cmd, OutStr, S: string;
  SA: TSecurityAttributes;
  hRead, hWrite: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buf: array[0..511] of Char;
  BytesRead: DWORD;
  WaitRes: DWORD;
  MS: TMemoryStream;
  Lines: TStringList;
  I: Integer;
  ValD: Double;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not ArquivoExisteFast(ACaminho)) then Exit;
  if Trim(AProbeExe) = '' then Exit;
  if (ExtractFilePath(AProbeExe) <> '') and (not ArquivoExisteFast(AProbeExe)) then Exit;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;
  if not CreatePipe(hRead, hWrite, @SA, 0) then Exit;

  try
    SetHandleInformation(hRead, HANDLE_FLAG_INHERIT, 0);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
    SI.wShowWindow := SW_HIDE;
    SI.hStdOutput := hWrite;
    SI.hStdError := hWrite;

    Cmd := '"' + AProbeExe + '" -v quiet -probesize 1000000 -analyzeduration 1000000 -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "' + ACaminho + '"';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;

      WaitRes := WaitForSingleObject(PI.hProcess, 3000);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);

      MS := TMemoryStream.Create;
      try
        while ReadFile(hRead, Buf, SizeOf(Buf), BytesRead, nil) and (BytesRead > 0) do
          MS.WriteBuffer(Buf[0], BytesRead);
        if MS.Size > 0 then
        begin
          SetLength(OutStr, MS.Size);
          MS.Position := 0;
          MS.ReadBuffer(OutStr[1], MS.Size);
        end
        else
          OutStr := '';
      finally
        MS.Free;
      end;

      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);

      Lines := TStringList.Create;
      try
        Lines.Text := OutStr;
        for I := 0 to Lines.Count - 1 do
        begin
          S := Trim(Lines[I]);
          if S = '' then Continue;
          S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
          S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
          ValD := StrToFloatDef(S, 0.0);
          if ValD > 0 then
          begin
            Result := ValD;
            Break;
          end;
        end;
      finally
        Lines.Free;
      end;
    end;
  finally
    if hWrite <> 0 then CloseHandle(hWrite);
    if hRead <> 0 then CloseHandle(hRead);
  end;
end;

function ExtrairFrameVideoFFmpegHBmp(const AFFmpegExe, ACaminho: string; ADurSeg: Double): HBITMAP;
var
  TempDir: array[0..MAX_PATH] of Char;
  TmpBmp, SeekStr, Cmd: string;
  SeekSec: Double;

  function ExecutarCapturaFFmpeg(const ASeekOpt: string): Boolean;
  var
    SI: TStartupInfo;
    PI: TProcessInformation;
    WaitRes: DWORD;
    SR: TSearchRec;
  begin
    Result := False;
    if FileExists(TmpBmp) then
      DeleteFile(TmpBmp);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    if ASeekOpt <> '' then
      Cmd := '"' + AFFmpegExe + '" -y -hide_banner -loglevel quiet -ss ' + ASeekOpt +
             ' -i "' + ACaminho + '" -vframes 1 -vf "scale=320:180:force_original_aspect_ratio=decrease" -f image2 "' + TmpBmp + '"'
    else
      Cmd := '"' + AFFmpegExe + '" -y -hide_banner -loglevel quiet -i "' + ACaminho +
             '" -vframes 1 -vf "scale=320:180:force_original_aspect_ratio=decrease" -f image2 "' + TmpBmp + '"';

    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      WaitRes := WaitForSingleObject(PI.hProcess, 5000);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);
      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);
    end;

    if FileExists(TmpBmp) then
    begin
      if FindFirst(TmpBmp, faAnyFile, SR) = 0 then
      begin
        Result := SR.Size > 0;
        FindClose(SR);
      end;
    end;
  end;

begin
  Result := 0;
  if (Trim(ACaminho) = '') or (not ArquivoExisteFast(ACaminho)) then Exit;
  if Trim(AFFmpegExe) = '' then Exit;
  if (ExtractFilePath(AFFmpegExe) <> '') and (not ArquivoExisteFast(AFFmpegExe)) then Exit;

  if GetTempPath(SizeOf(TempDir), TempDir) = 0 then Exit;
  TmpBmp := IncludeTrailingPathDelimiter(string(TempDir)) +
            Format('lu_th_%d_%d_%d.bmp', [GetCurrentProcessId, GetCurrentThreadId, GetTickCount]);

  try
    if ADurSeg > 0 then
    begin
      SeekSec := ADurSeg * 0.12;
      if SeekSec > 1.5 then SeekSec := 1.5;
      if SeekSec < 0.2 then SeekSec := 0;
    end
    else
      SeekSec := 1.0;

    if SeekSec > 0.05 then
      SeekStr := StringReplace(Format('%.2f', [SeekSec]), ',', '.', [rfReplaceAll])
    else
      SeekStr := '';

    if (SeekStr <> '') and ExecutarCapturaFFmpeg(SeekStr) then
      Result := LoadImage(0, PChar(TmpBmp), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE or LR_CREATEDIBSECTION)
    else if ExecutarCapturaFFmpeg('') then
      Result := LoadImage(0, PChar(TmpBmp), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE or LR_CREATEDIBSECTION);
  finally
    if FileExists(TmpBmp) then
      DeleteFile(TmpBmp);
  end;
end;

procedure EnfileirarThumbJob(AJob: TThumbJob);
var
  SpawnWorker: Boolean;
begin
  if AJob = nil then Exit;
  if G_ThumbShuttingDown or (not G_ThumbCSAlive) then
  begin
    AJob.Free;
    Exit;
  end;

  SpawnWorker := False;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue = nil then
      G_ThumbQueue := TList.Create;
    G_ThumbQueue.Add(AJob);
    if G_ThumbWorkersAtivos < MAX_THUMB_WORKERS then
    begin
      Inc(G_ThumbWorkersAtivos);
      SpawnWorker := True;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;

  if SpawnWorker then
  begin
    try
      TMateriaThumbThread.Create;
    except
      EnterCriticalSection(G_ThumbQueueCS);
      try
        if G_ThumbWorkersAtivos > 0 then
          Dec(G_ThumbWorkersAtivos);
      finally
        LeaveCriticalSection(G_ThumbQueueCS);
      end;
    end;
  end;
end;

function PegarProximoThumbJobOuSair: TThumbJob;
begin
  Result := nil;
  if not G_ThumbCSAlive then Exit;

  EnterCriticalSection(G_ThumbQueueCS);
  try
    if (not G_ThumbShuttingDown) and (G_ThumbQueue <> nil) and (G_ThumbQueue.Count > 0) then
    begin
      Result := TThumbJob(G_ThumbQueue[0]);
      G_ThumbQueue.Delete(0);
    end
    else
    begin
      { Decrementa atomicamente dentro do mesmo lock para nunca deixar job orfao na fila }
      if G_ThumbWorkersAtivos > 0 then
        Dec(G_ThumbWorkersAtivos);
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

constructor TMateriaThumbThread.Create;
begin
  inherited Create(True);
  FreeOnTerminate := True;
  Priority := tpLower;
  Resume;
end;

procedure TMateriaThumbThread.ProcessarJob(AJob: TThumbJob);
var
  Payload: TMateriaThumbPayload;
  Shell32Handle: HMODULE;
  SHCreateItem: TSHCreateItemFromParsingName;
  Factory: IShellItemImageFactory;
  WPath: WideString;
  Sz: TSize;
  HBmp: HBITMAP;
  DurD: Double;
  WorkPath: string;
  IsRemoteDirect: Boolean;
begin
  if (AJob = nil) or Terminated or G_ThumbShuttingDown or (not IsWindow(AJob.OwnerWnd)) then Exit;

  Payload := TMateriaThumbPayload.Create;
  Payload.IdMateria := AJob.IdMateria;
  Payload.Chave := AJob.Chave;
  Payload.Caminho := AJob.Caminho;
  Payload.Tipo := AJob.Tipo;
  Payload.HBmp := 0;
  Payload.DurSeg := 0;
  DurD := 0.0;
  try
    try
      WorkPath := AJob.Caminho;
      if EhCaminhoRede(AJob.Caminho) then
      begin
        if not NetMediaCache.TentarObterLocalPronto(AJob.Caminho, WorkPath) then
        begin
          if SameText(AJob.Tipo, 'IMAGEM') then
          begin
            { Imagens de rede sao copiadas 1 unica vez para SSD local e servidas de la }
            if not NetMediaCache.GarantirLocalParaUso(AJob.Caminho, 15000, WorkPath) then
              WorkPath := AJob.Caminho;
          end
          else
            WorkPath := AJob.Caminho;
        end;
      end;

      IsRemoteDirect := EhCaminhoRede(WorkPath);

      if (not Terminated) and (not G_ThumbShuttingDown) and ArquivoExisteFast(WorkPath) then
      begin
        if AJob.NeedsDur and (not Terminated) and (not G_ThumbShuttingDown) and IsWindow(AJob.OwnerWnd) then
        begin
          DurD := ProbeDuracaoFFprobeExe(AJob.ProbeExe, WorkPath);
          if (DurD <= 0) and (not IsRemoteDirect) then
            DurD := ProbeDuracaoShellProperty(WorkPath);
          if DurD > 0 then
            Payload.DurSeg := Max(1, Round(DurD));
        end;

        if (not Terminated) and (not G_ThumbShuttingDown) and SameText(AJob.Tipo, 'IMAGEM') then
          Payload.HBmp := ExtrairThumbImagemGdipHBmp(WorkPath, 320, 180);

        { NUNCA invocar Shell Thumbnail (IShellItemImageFactory) diretamente sobre UNC/SMB:
          em NAS Windows Shell pode travar 5..30s e prender handles remotos }
        if (not Terminated) and (not G_ThumbShuttingDown) and (Payload.HBmp = 0) and (not IsRemoteDirect) then
        begin
          Shell32Handle := GetModuleHandle('shell32.dll');
          if Shell32Handle = 0 then
            Shell32Handle := LoadLibrary('shell32.dll');
          if Shell32Handle <> 0 then
          begin
            @SHCreateItem := GetProcAddress(Shell32Handle, 'SHCreateItemFromParsingName');
            if Assigned(SHCreateItem) then
            begin
              WPath := WorkPath;
              if Succeeded(SHCreateItem(PWideChar(WPath), nil, IID_IShellItemImageFactory, Factory)) and
                 (Factory <> nil) then
              begin
                Sz.cx := 320;
                Sz.cy := 180;
                HBmp := 0;
                if SameText(AJob.Tipo, 'IMAGEM') then
                begin
                  if Succeeded(Factory.GetImage(Sz, SIIGBF_RESIZETOFIT, HBmp)) and (HBmp <> 0) then
                    Payload.HBmp := HBmp;
                end
                else
                begin
                  if Succeeded(Factory.GetImage(Sz, SIIGBF_THUMBNAILONLY, HBmp)) and (HBmp <> 0) then
                    Payload.HBmp := HBmp;
                end;
                Factory := nil;
              end;
            end;
          end;
        end;

        if (not Terminated) and (Payload.HBmp = 0) and SameText(AJob.Tipo, 'VIDEO') then
          Payload.HBmp := ExtrairFrameVideoFFmpegHBmp(AJob.FFmpegExe, WorkPath, DurD);
      end;

      if G_ThumbShuttingDown or (not IsWindow(AJob.OwnerWnd)) or
         (not PostMessage(AJob.OwnerWnd, WM_MATERIA_THUMB_DONE, WPARAM(AJob.Gen), LPARAM(Payload))) then
      begin
        if Payload.HBmp <> 0 then
          DeleteObject(Payload.HBmp);
        Payload.Free;
      end;
    except
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
  finally
  end;
end;

procedure TMateriaThumbThread.Execute;
var
  InitHr: HResult;
  Job: TThumbJob;
  Decrementado: Boolean;
begin
  InitHr := CoInitialize(nil);
  Decrementado := False;
  try
    while not Terminated do
    begin
      Job := PegarProximoThumbJobOuSair;
      if Job = nil then
      begin
        Decrementado := True;
        Break;
      end;
      try
        ProcessarJob(Job);
      finally
        Job.Free;
      end;
    end;
  finally
    if Succeeded(InitHr) then
      CoUninitialize;
    if (not Decrementado) and G_ThumbCSAlive then
    begin
      EnterCriticalSection(G_ThumbQueueCS);
      try
        if G_ThumbWorkersAtivos > 0 then
          Dec(G_ThumbWorkersAtivos);
      finally
        LeaveCriticalSection(G_ThumbQueueCS);
      end;
    end;
  end;
end;

{ ============================================================================
  UTILITARIOS DE FORMATACAO, VALIDACAO E SHELL THUMBNAILS
  ============================================================================ }

function TFormMaterias.FormatarTempoSegundos(TotalSeg: Double): string;
var
  Tot, H, M, S: Integer;
begin
  if TotalSeg < 0 then TotalSeg := 0;
  Tot := Round(TotalSeg);
  H := Tot div 3600;
  M := (Tot mod 3600) div 60;
  S := Tot mod 60;
  Result := Format('%.2d:%.2d:%.2d', [H, M, S]);
end;

function TFormMaterias.FormatarTempoCurto(TotalSeg: Double): string;
var
  Tot, H, M, S: Integer;
begin
  if TotalSeg < 0 then TotalSeg := 0;
  Tot := Round(TotalSeg);
  H := Tot div 3600;
  M := (Tot mod 3600) div 60;
  S := Tot mod 60;
  if H > 0 then
    Result := Format('%d:%.2d:%.2d', [H, M, S])
  else
    Result := Format('%.2d:%.2d', [M, S]);
end;

function TFormMaterias.FormatarTempoTriplo(PosSeg, DurSeg: Double): string;
var
  RemSeg: Double;
begin
  if PosSeg < 0 then PosSeg := 0;
  if DurSeg < 0 then DurSeg := 0;
  RemSeg := DurSeg - PosSeg;
  if RemSeg < 0 then RemSeg := 0;
  Result := Format('%s / %s / -%s', [
    FormatarTempoSegundos(PosSeg),
    FormatarTempoSegundos(DurSeg),
    FormatarTempoSegundos(RemSeg)
  ]);
end;

function IsLiveSourceSpec(const ACaminho: string): Boolean;
var
  U: string;
begin
  U := UpperCase(Trim(ACaminho));
  Result := (Pos('CAMERA://', U) = 1) or
            (Pos('TELA://', U) = 1) or
            (Pos('JANELA://', U) = 1) or
            (Pos('NDI://', U) = 1) or
            (Pos('OMT://', U) = 1) or
            (Pos('GT://', U) = 1) or
            IsWebBrowserSpec(ACaminho);
end;

function BusDestinoParaMask(const ABus: string): Integer;
begin
  Result := ParseBusMaskText(ABus);
end;

function ResolverTipoOverlay(const AItem: TMateriaCardItem): string;
begin
  Result := AItem.Tipo;
  if (AItem.FonteSubTipo = 'CAMERA') or
     (AItem.FonteSubTipo = 'TELA') or
     (AItem.FonteSubTipo = 'JANELA') or
     (AItem.FonteSubTipo = 'TITULO_GT') or
     (AItem.FonteSubTipo = 'NDI_OMT') or
     (AItem.FonteSubTipo = 'WEB_BROWSER') then
    Result := AItem.FonteSubTipo;
end;

function TFormMaterias.EnsureFormExibicao: Boolean;
begin
  Result := False;
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  Result := (FormExibicao <> nil) and FormExibicao.HandleAllocated;
end;

function TFormMaterias.ValidarArquivoMidia(const Caminho: string; out MsgErro: string): Boolean;
begin
  Result := NetMediaCache.ValidarArquivoMidiaFast(Caminho, MsgErro);
end;

procedure TFormMaterias.DesenharBitmapProporcional(ACanvas: TCanvas; const DestR: TRect; ABmp: TBitmap);
var
  DestW, DestH, DrawW, DrawH, OffX, OffY: Integer;
  ScaleX, ScaleY, Scale: Double;
  OldMode: Integer;
begin
  if (ACanvas = nil) or (ABmp = nil) or (ABmp.Width <= 0) or (ABmp.Height <= 0) then
    Exit;

  DestW := DestR.Right - DestR.Left;
  DestH := DestR.Bottom - DestR.Top;
  if (DestW <= 0) or (DestH <= 0) then
    Exit;

  ScaleX := DestW / ABmp.Width;
  ScaleY := DestH / ABmp.Height;
  if ScaleX < ScaleY then
    Scale := ScaleX
  else
    Scale := ScaleY;

  DrawW := Round(ABmp.Width * Scale);
  DrawH := Round(ABmp.Height * Scale);
  OffX := DestR.Left + ((DestW - DrawW) div 2);
  OffY := DestR.Top + ((DestH - DrawH) div 2);

  OldMode := SetStretchBltMode(ACanvas.Handle, HALFTONE);
  SetBrushOrgEx(ACanvas.Handle, 0, 0, nil);
  StretchBlt(ACanvas.Handle, OffX, OffY, DrawW, DrawH,
    ABmp.Canvas.Handle, 0, 0, ABmp.Width, ABmp.Height, SRCCOPY);
  SetStretchBltMode(ACanvas.Handle, OldMode);
end;

function TFormMaterias.MontarChaveThumb(AIdMateria: Integer; const ACaminho: string): string;
begin
  if AIdMateria > 0 then
    Result := 'ID:' + IntToStr(AIdMateria) + '|' + UpperCase(Trim(ACaminho))
  else
    Result := 'PATH|' + UpperCase(Trim(ACaminho));
end;

procedure TFormMaterias.LimparThumbsCache;
var
  I: Integer;
begin
  Inc(FThumbGen);
  if FThumbBitmaps <> nil then
  begin
    for I := 0 to FThumbBitmaps.Count - 1 do
      TObject(FThumbBitmaps[I]).Free;
    FThumbBitmaps.Clear;
  end;
  if FThumbPaths <> nil then
    FThumbPaths.Clear;
  if FDurPaths <> nil then
    FDurPaths.Clear;
  if FThumbPending <> nil then
    FThumbPending.Clear;
end;

function TFormMaterias.ExtrairThumbEInfoShell(const Caminho, Tipo: string; out DurSeg: Integer): TBitmap;
var
  Shell32Handle: HMODULE;
  SHCreateItem: TSHCreateItemFromParsingName;
  Factory: IShellItemImageFactory;
  HBmp: HBITMAP;
  Sz: TSize;
  WPath: WideString;
  Pic: TPicture;
  TmpBmp: TBitmap;
begin
  Result := nil;
  DurSeg := 0;
  if IsLiveSourceSpec(Caminho) then
  begin
    if (Pos('TELA://', UpperCase(Trim(Caminho))) = 1) or
       (Pos('JANELA://', UpperCase(Trim(Caminho))) = 1) then
    begin
      TmpBmp := TBitmap.Create;
      if CapturarFonteTelaOuJanela(Caminho, TmpBmp) and (TmpBmp.Width > 0) then
        Result := TmpBmp
      else
        TmpBmp.Free;
    end;
    Exit;
  end;
  if not FileExists(Caminho) then Exit;

  if SameText(Tipo, 'IMAGEM') then
  begin
    Pic := TPicture.Create;
    try
      if CarregarImagemGdiPlus(Caminho, Pic, RGB(10, 15, 28)) and
         (Pic.Graphic <> nil) and (Pic.Width > 0) then
      begin
        Result := TBitmap.Create;
        Result.Width := Pic.Width;
        Result.Height := Pic.Height;
        Result.Canvas.Draw(0, 0, Pic.Graphic);
        Exit;
      end;
    finally
      Pic.Free;
    end;
  end;

  Shell32Handle := GetModuleHandle('shell32.dll');
  if Shell32Handle = 0 then
    Shell32Handle := LoadLibrary('shell32.dll');

  if Shell32Handle <> 0 then
  begin
    @SHCreateItem := GetProcAddress(Shell32Handle, 'SHCreateItemFromParsingName');
    if Assigned(SHCreateItem) then
    begin
      WPath := Caminho;
      if Succeeded(SHCreateItem(PWideChar(WPath), nil, IID_IShellItemImageFactory, Factory)) and
         (Factory <> nil) then
      begin
        Sz.cx := 320;
        Sz.cy := 180;
        HBmp := 0;
        if Succeeded(Factory.GetImage(Sz, SIIGBF_RESIZETOFIT, HBmp)) and (HBmp <> 0) then
        begin
          var TempBmp := TBitmap.Create;
          try
            TempBmp.Handle := HBmp;
            Result := TBitmap.Create;
            Result.Assign(TempBmp);
          finally
            TempBmp.Free;
          end;
        end;
        Factory := nil;
      end;
    end;
  end;
end;

procedure TFormMaterias.SolicitarThumbAsync(AIdMateria: Integer;
  const ACaminho, ATipo: string; ANeedsDur: Boolean);
var
  Chave, ProbeExe, FFmpegExe: string;
  Job: TThumbJob;
begin
  if (Trim(ACaminho) = '') or IsLiveSourceSpec(ACaminho) then Exit;
  if csDestroying in ComponentState then Exit;
  if not HandleAllocated then Exit;

  if FThumbGen < 0 then
    FThumbGen := 0;

  if FThumbPending = nil then
  begin
    FThumbPending := TStringList.Create;
    FThumbPending.Sorted := True;
    FThumbPending.Duplicates := dupIgnore;
  end;

  Chave := MontarChaveThumb(AIdMateria, ACaminho);
  if FThumbPending.IndexOf(Chave) >= 0 then Exit;
  FThumbPending.Add(Chave);

  ProbeExe := '';
  FFmpegExe := '';
  if dmDados <> nil then
  begin
    if ANeedsDur then
      ProbeExe := dmDados.ResolverCaminhoFFprobe;
    if SameText(ATipo, 'VIDEO') then
      FFmpegExe := dmDados.ResolverCaminhoFFmpeg;
  end;

  Job := TThumbJob.Create;
  Job.OwnerWnd := Handle;
  Job.Gen := FThumbGen;
  Job.IdMateria := AIdMateria;
  Job.Chave := Chave;
  Job.Caminho := ACaminho;
  Job.Tipo := ATipo;
  Job.NeedsDur := ANeedsDur;
  Job.ProbeExe := ProbeExe;
  Job.FFmpegExe := FFmpegExe;
  EnfileirarThumbJob(Job);
end;

procedure TFormMaterias.AgendarPrefetchRedeLista;
var
  I: Integer;
  Cam: string;
  Hw: HWND;
begin
  if (not HandleAllocated) or (csDestroying in ComponentState) then Exit;
  if not NetMediaCache.Enabled then Exit;
  Hw := Handle;

  { 1a passada: imagens de rede (pequenas, ficam prontas em milissegundos) }
  for I := 0 to High(FListaCache) do
  begin
    Cam := Trim(FListaCache[I].Caminho);
    if (Cam = '') or IsLiveSourceSpec(Cam) then Continue;
    if SameText(FListaCache[I].Tipo, 'IMAGEM') and EhCaminhoRede(Cam) then
      NetMediaCache.SolicitarPrefetch(Cam, False, Hw, WM_MATERIA_NETCACHE_READY, True);
  end;

  { 2a passada: videos/audios de rede em background sequencial (Lane 1) }
  for I := 0 to High(FListaCache) do
  begin
    Cam := Trim(FListaCache[I].Caminho);
    if (Cam = '') or IsLiveSourceSpec(Cam) then Continue;
    if (not SameText(FListaCache[I].Tipo, 'IMAGEM')) and EhCaminhoRede(Cam) then
      NetMediaCache.SolicitarPrefetch(Cam, False, Hw, WM_MATERIA_NETCACHE_READY, False);
  end;
end;

procedure TFormMaterias.RequisitarThumbsEDuracoesPendentes;
var
  I: Integer;
  PrecisaThumb, PrecisaDur: Boolean;
begin
  if (not HandleAllocated) or (csDestroying in ComponentState) then Exit;
  if FThumbGen < 0 then FThumbGen := 0;

  for I := 0 to High(FListaCache) do
  begin
    if (Trim(FListaCache[I].Caminho) = '') or IsLiveSourceSpec(FListaCache[I].Caminho) then
      Continue;
    PrecisaThumb := (FListaCache[I].ThumbBmp = nil) and (not SameText(FListaCache[I].Tipo, 'AUDIO'));
    PrecisaDur := (SameText(FListaCache[I].Tipo, 'VIDEO') or SameText(FListaCache[I].Tipo, 'AUDIO')) and
                  (FListaCache[I].DuracaoSeg <= 0);
    if PrecisaThumb or PrecisaDur then
      SolicitarThumbAsync(FListaCache[I].ID, FListaCache[I].Caminho, FListaCache[I].Tipo, PrecisaDur);
  end;
  AgendarPrefetchRedeLista;
end;

procedure TFormMaterias.SincronizarDuracaoPreviewObtida(AIdMateria: Integer;
  const ACaminho: string; ADurSeg: Double);
var
  I, DurInt: Integer;
  Chave: string;
  qrUpd: TIB_Query;
begin
  DurInt := Round(ADurSeg);
  if DurInt <= 0 then Exit;

  if FDurPaths = nil then
    FDurPaths := TStringList.Create;
  Chave := MontarChaveThumb(AIdMateria, ACaminho);
  if StrToIntDef(FDurPaths.Values[Chave], 0) <= 0 then
    FDurPaths.Values[Chave] := IntToStr(DurInt);

  for I := 0 to High(FListaCache) do
  begin
    if ((AIdMateria > 0) and (FListaCache[I].ID = AIdMateria)) or
       SameText(Trim(FListaCache[I].Caminho), Trim(ACaminho)) then
    begin
      if FListaCache[I].DuracaoSeg <= 0 then
        FListaCache[I].DuracaoSeg := DurInt;
      if AIdMateria <= 0 then
        AIdMateria := FListaCache[I].ID;
    end;
  end;

  if (AIdMateria > 0) and (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    qrUpd := TIB_Query.Create(nil);
    try
      qrUpd.IB_Connection := dmDados.cnMestre;
      qrUpd.IB_Transaction := dmDados.IB_Transaction1;
      qrUpd.SQL.Text := 'UPDATE MATERIAS SET DURACAO_SEG = :P_DUR ' +
                        'WHERE ID_MATERIA = :P_ID AND COALESCE(DURACAO_SEG, 0) <= 0';
      qrUpd.ParamByName('P_DUR').AsInteger := DurInt;
      qrUpd.ParamByName('P_ID').AsInteger := AIdMateria;
      try
        qrUpd.ExecSQL;
        if dmDados.IB_Transaction1.InTransaction then
          dmDados.IB_Transaction1.CommitRetaining;
      except
      end;
    finally
      qrUpd.Free;
    end;
  end;

  InvalidarDeckAtivo;
end;

function TFormMaterias.ObterThumbCachePorID(AIdMateria: Integer;
  const Caminho, Tipo: string; ANeedsDur: Boolean): TBitmap;
var
  Idx, DurSeg: Integer;
  Chave: string;
  Bmp: TBitmap;
begin
  Result := nil;
  if Trim(Caminho) = '' then Exit;

  if FThumbPaths = nil then
  begin
    FThumbPaths := TStringList.Create;
    FThumbBitmaps := TList.Create;
    FDurPaths := TStringList.Create;
  end;

  Chave := MontarChaveThumb(AIdMateria, Caminho);
  Idx := FThumbPaths.IndexOf(Chave);
  if (Idx < 0) and (AIdMateria <= 0) then
  begin
    for Idx := 0 to High(FListaCache) do
      if SameText(FListaCache[Idx].Caminho, Trim(Caminho)) and (FListaCache[Idx].ThumbBmp <> nil) then
      begin
        Result := FListaCache[Idx].ThumbBmp;
        Exit;
      end;
    Idx := FThumbPaths.IndexOf(MontarChaveThumb(0, Caminho));
  end;

  if Idx >= 0 then
  begin
    Result := TBitmap(FThumbBitmaps[Idx]);
    if ANeedsDur and SameText(Tipo, 'VIDEO') and (ObterDuracaoCachePorID(AIdMateria, Caminho) <= 0) then
      SolicitarThumbAsync(AIdMateria, Caminho, Tipo, True);
    Exit;
  end;

  if IsLiveSourceSpec(Caminho) then
  begin
    Bmp := ExtrairThumbEInfoShell(Caminho, Tipo, DurSeg);
    FThumbPaths.Add(Chave);
    FThumbBitmaps.Add(Bmp);
    FDurPaths.Values[Chave] := IntToStr(DurSeg);
    Result := Bmp;
    Exit;
  end;

  SolicitarThumbAsync(AIdMateria, Caminho, Tipo, ANeedsDur or SameText(Tipo, 'VIDEO'));
end;

function TFormMaterias.ObterThumbCache(const Caminho, Tipo: string): TBitmap;
begin
  Result := ObterThumbCachePorID(0, Caminho, Tipo, False);
end;

function TFormMaterias.ObterDuracaoCachePorID(AIdMateria: Integer; const Caminho: string): Integer;
var
  Chave: string;
begin
  Result := 0;
  if FDurPaths = nil then Exit;
  Chave := MontarChaveThumb(AIdMateria, Caminho);
  Result := StrToIntDef(FDurPaths.Values[Chave], 0);
  if (Result <= 0) and (AIdMateria > 0) then
    Result := StrToIntDef(FDurPaths.Values[MontarChaveThumb(0, Caminho)], 0);
end;

function TFormMaterias.ObterDuracaoCache(const Caminho: string): Integer;
begin
  Result := ObterDuracaoCachePorID(0, Caminho);
end;

procedure TFormMaterias.WMMateriaThumbDone(var Msg: TMessage);
var
  Payload: TMateriaThumbPayload;
  Idx, I, P: Integer;
  Bmp: TBitmap;
  qrUpd: TIB_Query;
  PrecisaRedrawPreview: Boolean;
begin
  if (csDestroying in ComponentState) or (not HandleAllocated) then
  begin
    if Msg.LParam <> 0 then
    begin
      Payload := TMateriaThumbPayload(Msg.LParam);
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
    Exit;
  end;

  Payload := TMateriaThumbPayload(Msg.LParam);
  try
    if (Payload = nil) or (FThumbGen < 0) or (Integer(Msg.WParam) <> FThumbGen) then
      Exit;

    if FThumbPending <> nil then
    begin
      P := FThumbPending.IndexOf(Payload.Chave);
      if P >= 0 then
        FThumbPending.Delete(P);
    end;

    if FThumbPaths = nil then
    begin
      FThumbPaths := TStringList.Create;
      FThumbBitmaps := TList.Create;
      FDurPaths := TStringList.Create;
    end;

    Bmp := nil;
    if Payload.HBmp <> 0 then
    begin
      var TempBmp := TBitmap.Create;
      try
        TempBmp.Handle := Payload.HBmp;
        Bmp := TBitmap.Create;
        Bmp.Assign(TempBmp);
      finally
        TempBmp.Free;
      end;
      Payload.HBmp := 0;
    end;

    Idx := FThumbPaths.IndexOf(Payload.Chave);
    if Idx >= 0 then
    begin
      if (Bmp <> nil) then
      begin
        TObject(FThumbBitmaps[Idx]).Free;
        FThumbBitmaps[Idx] := Bmp;
      end
      else if FThumbBitmaps[Idx] <> nil then
      begin
        Bmp := TBitmap(FThumbBitmaps[Idx]);
      end;
    end
    else
    begin
      FThumbPaths.Add(Payload.Chave);
      FThumbBitmaps.Add(Bmp);
    end;

    if Payload.DurSeg > 0 then
      FDurPaths.Values[Payload.Chave] := IntToStr(Payload.DurSeg);

    PrecisaRedrawPreview := SameText(Trim(FCaminhoPreviewAtivo), Trim(Payload.Caminho));
    EnterCriticalSection(FCacheLock);
    try
      for I := 0 to High(FListaCache) do
      begin
        if ((Payload.IdMateria > 0) and (FListaCache[I].ID = Payload.IdMateria)) or
           SameText(Trim(FListaCache[I].Caminho), Trim(Payload.Caminho)) then
        begin
          if Bmp <> nil then
            FListaCache[I].ThumbBmp := Bmp;
          if (Payload.DurSeg > 0) and (FListaCache[I].DuracaoSeg <= 0) then
            FListaCache[I].DuracaoSeg := Payload.DurSeg;
        end;
      end;
    finally
      LeaveCriticalSection(FCacheLock);
    end;

    if (Payload.DurSeg > 0) and (Payload.IdMateria > 0) and
       (dmDados <> nil) and dmDados.cnMestre.Connected then
    begin
      qrUpd := TIB_Query.Create(nil);
      try
        qrUpd.IB_Connection := dmDados.cnMestre;
        qrUpd.IB_Transaction := dmDados.IB_Transaction1;
        qrUpd.SQL.Text := 'UPDATE MATERIAS SET DURACAO_SEG = :P_DUR ' +
                          'WHERE ID_MATERIA = :P_ID AND COALESCE(DURACAO_SEG, 0) <= 0';
        qrUpd.ParamByName('P_DUR').AsInteger := Payload.DurSeg;
        qrUpd.ParamByName('P_ID').AsInteger := Payload.IdMateria;
        try
          qrUpd.ExecSQL;
          if dmDados.IB_Transaction1.InTransaction then
            dmDados.IB_Transaction1.CommitRetaining;
        except
        end;
      finally
        qrUpd.Free;
      end;
    end;

    if PrecisaRedrawPreview then
    begin
      if (Payload.DurSeg > 0) and ((FDurSegPreview <= 0) or (not FPreviewVideoAberto)) then
      begin
        FDurSegPreview := Payload.DurSeg;
        lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
        pbScrubPreview.Invalidate;
      end;
      if (not FPreviewVideoAberto) and (Bmp <> nil) then
      begin
        if SameText(FTipoPreviewAtivo, 'IMAGEM') then
          RenderizarImagemNoMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, False)
        else
          DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, True, False);
      end;
    end;

    InvalidarDeckAtivo;
  finally
    if Payload <> nil then
    begin
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
  end;
end;

procedure TFormMaterias.WMMateriaNetCacheReady(var Msg: TMessage);
var
  LocalPath: string;
  IdxPend, TakeId, TakeMs: Integer;
  TakeCut: Boolean;
  TakeStyle: TVMixTransitionStyle;
begin
  if (csDestroying in ComponentState) or (not HandleAllocated) then Exit;

  { Se havia um Take de rede aguardando cache local sem travar a UI, dispara assim que ficar pronto }
  if FPendingNetTakeId > 0 then
  begin
    IdxPend := ObterIndiceCachePorId(FPendingNetTakeId);
    if (IdxPend >= 0) and NetMediaCache.TentarObterLocalPronto(FListaCache[IdxPend].Caminho, LocalPath) then
    begin
      TakeId := FPendingNetTakeId;
      TakeCut := FPendingNetTakeCut;
      TakeStyle := FPendingNetTakeStyle;
      TakeMs := FPendingNetTakeMs;
      FPendingNetTakeId := 0;
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.Caption := 'Cache local pronto: projetando ' + FListaCache[IdxPend].Titulo;
      SelecionarMateriaPorID(TakeId, True);
      if TakeCut then
        btnCutClick(Self)
      else
        ExecutarTransicaoComEstilo(TakeStyle, TakeMs);
      Exit;
    end;
  end;

  if (FCaminhoPreviewAtivo = '') or (not EhCaminhoRede(FCaminhoPreviewAtivo)) then Exit;

  if NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, LocalPath) then
  begin
    if SameText(FTipoPreviewAtivo, 'IMAGEM') then
      RenderizarImagemNoMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, False)
    else if SameText(FTipoPreviewAtivo, 'VIDEO') and (not FPreviewVideoAberto) and
            (not FSuprimirAutoLoadPreviewVideo) then
      CarregarPreviewVideoPausado(LocalPath, FPosSegPreview);
  end;
end;

procedure TFormMaterias.WMMateriaStartMirror(var Msg: TMessage);
begin
  if (csDestroying in ComponentState) or (not HandleAllocated) then Exit;
  if Integer(Msg.WParam) <> FMirrorGen then Exit;
  if (FMirrorPendingPath = '') or (not SameText(FTipoProgramAtivo, 'VIDEO')) then Exit;
  if (FormExibicao = nil) or (not FormExibicao.VideoAberto) then Exit;

  IniciarEspelhoProgramLocal(FMirrorPendingPath, FMirrorPendingStartSec);
end;

function TriggerActionIsActive(const S: string): Boolean;
var
  T: string;
begin
  T := UpperCase(Trim(S));
  Result := (T <> '') and (T <> 'NONE') and (T <> 'NENHUM') and (T <> 'OFF');
end;

function TFormMaterias.PrepararMidiaLocalAntesDeProjetar(const ACaminho, ATitulo: string;
  ATimeoutMs: Cardinal; out ALocalPath: string): Boolean;
var
  BoundedWait: Cardinal;
  IsImg: Boolean;
  Ext: string;
begin
  ALocalPath := Trim(ACaminho);
  Result := True;
  if (ALocalPath = '') or IsLiveSourceSpec(ALocalPath) or (not EhCaminhoRede(ALocalPath)) then
    Exit;

  if NetMediaCache.TentarObterLocalPronto(ALocalPath, ALocalPath) then
    Exit;

  FNetSyncBaseTitle := ATitulo;
  if FNetSyncBaseTitle = '' then
    FNetSyncBaseTitle := ExtractFileName(ACaminho);

  Ext := LowerCase(ExtractFileExt(ACaminho));
  IsImg := (Ext = '.png') or (Ext = '.jpg') or (Ext = '.jpeg') or (Ext = '.bmp');

  { NUNCA congelar a UI thread por 10..45s em SMB lento (INST-03):
    tenta janela curta (400ms para imagem, 250ms para video) e agenda prefetch prioritario assincrono }
  if IsImg then
    BoundedWait := Min(ATimeoutMs, Cardinal(450))
  else
    BoundedWait := Min(ATimeoutMs, Cardinal(250));

  Result := NetMediaCache.GarantirLocalParaUso(ACaminho, BoundedWait, ALocalPath);
  if not Result then
  begin
    if HandleAllocated then
      NetMediaCache.SolicitarPrefetch(ACaminho, True, Handle, WM_MATERIA_NETCACHE_READY, IsImg);
    ALocalPath := Trim(ACaminho);
    if lblStudioStatusBar <> nil then
      lblStudioStatusBar.Caption := 'Sincronizando midia de rede em segundo plano: ' + FNetSyncBaseTitle;
  end;
end;

procedure TFormMaterias.AgendarEspelhoProgramLocal(const ACaminho: string; AStartSec: Integer);
begin
  Inc(FMirrorGen);
  FMirrorPendingPath := ACaminho;
  FMirrorPendingStartSec := AStartSec;
  if HandleAllocated and (not (csDestroying in ComponentState)) then
    PostMessage(Handle, WM_MATERIA_START_MIRROR, WPARAM(FMirrorGen), 0)
  else
    IniciarEspelhoProgramLocal(ACaminho, AStartSec);
end;

procedure TFormMaterias.CalcularFlagsProCard(AIdMateria: Integer; ADbChroma: Boolean;
  out AHasFx, AHasKey: Boolean);
var
  Prof: TInputProProfile;
begin
  Prof := LoadInputProProfile(AIdMateria);
  AHasFx := Prof.Color.Enabled or Prof.Position.Enabled or
    TriggerActionIsActive(Prof.Trigger.OnTransitionIn) or
    TriggerActionIsActive(Prof.Trigger.OnTransitionOut) or
    TriggerActionIsActive(Prof.Trigger.OnCompletion);
  AHasKey := ADbChroma or Prof.Keying.ChromaActive or Prof.Keying.LumaKeyActive;
end;

function TFormMaterias.ItemPassaFiltro(const AItem: TMateriaCardItem): Boolean;
var
  F, Sub, T, Q, Hay: string;
begin
  F := UpperCase(Trim(FCategoryFilter));
  T := UpperCase(Trim(AItem.Tipo));
  Sub := UpperCase(Trim(AItem.FonteSubTipo));
  if (F = '') or (F = 'ALL') then
    Result := True
  else if F = 'VIDEO' then
    Result := (T = 'VIDEO') or (T = 'AUDIO')
  else if F = 'IMAGEM' then
    Result := (T = 'IMAGEM') and (Sub <> 'TITULO_GT')
  else if F = 'CAPTURA' then
    Result := (Sub = 'CAMERA') or (Sub = 'TELA') or (Sub = 'JANELA') or
      ((T = 'CAPTURA') and (Sub <> 'TITULO_GT') and (Sub <> 'NDI_OMT'))
  else if F = 'GT_NDI' then
    Result := (Sub = 'TITULO_GT') or (Sub = 'NDI_OMT') or (Sub = 'WEB_BROWSER') or
      (Pos('GT://', UpperCase(AItem.Caminho)) = 1) or
      (Pos('NDI://', UpperCase(AItem.Caminho)) = 1) or
      (Pos('OMT://', UpperCase(AItem.Caminho)) = 1) or
      IsWebBrowserSpec(AItem.Caminho)
  else
    Result := True;

  if not Result then Exit;

  Q := UpperCase(Trim(FCardSearchQuery));
  if Q <> '' then
  begin
    Hay := UpperCase(AItem.Titulo + ' ' + ExtractFileName(AItem.Caminho) + ' ' + AItem.FonteSubTipo);
    Result := Pos(Q, Hay) > 0;
  end;
end;

procedure TFormMaterias.SincronizarCacheMaterias;
var
  BM: string;
  Idx, DurBanco, DurCalc: Integer;
  Tipo, Caminho: string;
begin
  if FSincronizando then Exit;
  FSincronizando := True;
  try
    EnterCriticalSection(FCacheLock);
    try
      SetLength(FListaCache, 0);
      if (dmDados = nil) or (not dmDados.qrMaterias.Active) or dmDados.qrMaterias.IsEmpty then
        Exit;

      FCarregando := True;
      try
        BM := dmDados.qrMaterias.Bookmark;
        dmDados.qrMaterias.DisableControls;
        try
          dmDados.qrMaterias.First;
          Idx := 0;
          while not dmDados.qrMaterias.Eof do
      begin
        SetLength(FListaCache, Idx + 1);
        FListaCache[Idx].ID := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
        FListaCache[Idx].RecNo := dmDados.qrMaterias.RecNo;
        FListaCache[Idx].Ordem := dmDados.qrMaterias.FieldByName('ORDEM').AsInteger;
        FListaCache[Idx].Titulo := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
        Tipo := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
        Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
        FListaCache[Idx].Tipo := Tipo;
        FListaCache[Idx].Caminho := Caminho;

        FListaCache[Idx].Volume := 100;
        if (dmDados.qrMaterias.FindField('VOLUME') <> nil) and
           (not dmDados.qrMaterias.FieldByName('VOLUME').IsNull) then
          FListaCache[Idx].Volume := dmDados.qrMaterias.FieldByName('VOLUME').AsInteger;

        FListaCache[Idx].AudioAtivo := True;
        if (dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').IsNull) then
          FListaCache[Idx].AudioAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString)) <> 'N');

        FListaCache[Idx].LoopAtivo := False;
        if (dmDados.qrMaterias.FindField('LOOP_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('LOOP_ATIVO').IsNull) then
          FListaCache[Idx].LoopAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('LOOP_ATIVO').AsString)) = 'S');

        DurBanco := 0;
        if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('DURACAO_SEG').IsNull) then
          DurBanco := dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger;

        FListaCache[Idx].MarkInSeg := 0;
        if (dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('MARK_IN_SEG').IsNull) then
          FListaCache[Idx].MarkInSeg := dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger;

        FListaCache[Idx].MarkOutSeg := 0;
        if (dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').IsNull) then
          FListaCache[Idx].MarkOutSeg := dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger;

        FListaCache[Idx].VelocidadePct := 100;
        if (dmDados.qrMaterias.FindField('VELOCIDADE') <> nil) and
           (not dmDados.qrMaterias.FieldByName('VELOCIDADE').IsNull) and
           (dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger > 0) then
          FListaCache[Idx].VelocidadePct := dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger;

        FListaCache[Idx].AutoNext := False;
        if (dmDados.qrMaterias.FindField('AUTO_NEXT') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AUTO_NEXT').IsNull) then
          FListaCache[Idx].AutoNext := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString)) = 'S');

        FListaCache[Idx].OverlayCanal := 0;
        if (dmDados.qrMaterias.FindField('OVERLAY_CANAL') <> nil) and
           (not dmDados.qrMaterias.FieldByName('OVERLAY_CANAL').IsNull) then
          FListaCache[Idx].OverlayCanal := dmDados.qrMaterias.FieldByName('OVERLAY_CANAL').AsInteger;

        FListaCache[Idx].FonteSubTipo := Tipo;
        if (dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').IsNull) and
           (Trim(dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString) <> '') then
          FListaCache[Idx].FonteSubTipo := UpperCase(Trim(dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString));

        FListaCache[Idx].ChromaAtivo := False;
        if (dmDados.qrMaterias.FindField('CHROMA_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_ATIVO').IsNull) then
          FListaCache[Idx].ChromaAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('CHROMA_ATIVO').AsString)) = 'S');

        FListaCache[Idx].ChromaCor := TColor(RGB(0, 177, 64));
        if (dmDados.qrMaterias.FindField('CHROMA_COR') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_COR').IsNull) then
          FListaCache[Idx].ChromaCor := TColor(dmDados.qrMaterias.FieldByName('CHROMA_COR').AsInteger);

        FListaCache[Idx].ChromaTol := 48;
        if (dmDados.qrMaterias.FindField('CHROMA_TOLERANCIA') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').IsNull) and
           (dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').AsInteger > 0) then
          FListaCache[Idx].ChromaTol := dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').AsInteger;

        FListaCache[Idx].AfvAtivo := True;
        if (dmDados.qrMaterias.FindField('AFV_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AFV_ATIVO').IsNull) then
          FListaCache[Idx].AfvAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AFV_ATIVO').AsString)) <> 'N');

        FListaCache[Idx].BusDestino := 'M';
        if (dmDados.qrMaterias.FindField('BUS_DESTINO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('BUS_DESTINO').IsNull) and
           (Trim(dmDados.qrMaterias.FieldByName('BUS_DESTINO').AsString) <> '') then
          FListaCache[Idx].BusDestino := UpperCase(Trim(dmDados.qrMaterias.FieldByName('BUS_DESTINO').AsString));

        FListaCache[Idx].GanhoDb := 0.0;
        if (dmDados.qrMaterias.FindField('GANHO_DB') <> nil) and
           (not dmDados.qrMaterias.FieldByName('GANHO_DB').IsNull) then
          FListaCache[Idx].GanhoDb := dmDados.qrMaterias.FieldByName('GANHO_DB').AsFloat;

        CalcularFlagsProCard(FListaCache[Idx].ID, FListaCache[Idx].ChromaAtivo,
          FListaCache[Idx].HasProFx, FListaCache[Idx].HasKeying);
        FListaCache[Idx].ArquivoOk := (Caminho <> '') and
          (IsLiveSourceSpec(Caminho) or ArquivoExisteFast(NetMediaCache.ResolverCaminhoEfetivoRapido(Caminho)));

        FListaCache[Idx].ThumbBmp := ObterThumbCachePorID(FListaCache[Idx].ID, Caminho, Tipo, DurBanco <= 0);
        DurCalc := ObterDuracaoCachePorID(FListaCache[Idx].ID, Caminho);
        if DurBanco > 0 then
          FListaCache[Idx].DuracaoSeg := DurBanco
        else if DurCalc > 0 then
          FListaCache[Idx].DuracaoSeg := DurCalc
        else
          FListaCache[Idx].DuracaoSeg := 0;

        Inc(Idx);
        dmDados.qrMaterias.Next;
      end;
      dmDados.qrMaterias.Bookmark := BM;
    finally
      dmDados.qrMaterias.EnableControls;
    end;
  finally
    FCarregando := False;
  end;
  AgendarPrefetchRedeLista;
  finally
    LeaveCriticalSection(FCacheLock);
  end;
  finally
    FSincronizando := False;
  end;
end;

function TFormMaterias.ObterIndiceCachePorId(AIdMateria: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  if AIdMateria <= 0 then Exit;
  EnterCriticalSection(FCacheLock);
  try
    for I := 0 to High(FListaCache) do
      if FListaCache[I].ID = AIdMateria then
      begin
        Result := I;
        Exit;
      end;
  finally
    LeaveCriticalSection(FCacheLock);
  end;
end;

function TFormMaterias.PosicionarDatasetPorId(AIdMateria: Integer): Boolean;
var
  OldCarr: Boolean;
begin
  Result := False;
  if (AIdMateria <= 0) or (dmDados = nil) or (not dmDados.qrMaterias.Active) or dmDados.qrMaterias.IsEmpty then
    Exit;
  if dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger = AIdMateria then
  begin
    Result := True;
    Exit;
  end;
  OldCarr := FCarregando;
  FCarregando := True;
  try
    Result := dmDados.qrMaterias.Locate('ID_MATERIA', AIdMateria, []);
  finally
    FCarregando := OldCarr;
  end;
end;

function TFormMaterias.ObterIndiceCachePorRecNo(ARecNo: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  EnterCriticalSection(FCacheLock);
  try
    for I := 0 to High(FListaCache) do
      if FListaCache[I].RecNo = ARecNo then
      begin
        Result := I;
        Exit;
      end;
  finally
    LeaveCriticalSection(FCacheLock);
  end;
end;

function TFormMaterias.ObterIndiceCachePorTitulo(const ATitulo: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  EnterCriticalSection(FCacheLock);
  try
    for I := 0 to High(FListaCache) do
      if SameText(FListaCache[I].Titulo, ATitulo) then
      begin
        Result := I;
        Exit;
      end;
  finally
    LeaveCriticalSection(FCacheLock);
  end;
end;

procedure TFormMaterias.SalvarParametrosVMixPorId(AIdMateria, AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
var
  Idx, CurId: Integer;
begin
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) or (AIdMateria <= 0) then
    Exit;

  Idx := ObterIndiceCachePorId(AIdMateria);
  if Idx >= 0 then
  begin
    EnterCriticalSection(FCacheLock);
    try
      FListaCache[Idx].MarkInSeg := AMarkIn;
      FListaCache[Idx].MarkOutSeg := AMarkOut;
      FListaCache[Idx].VelocidadePct := AVelPct;
      FListaCache[Idx].AutoNext := AAutoNext;
    finally
      LeaveCriticalSection(FCacheLock);
    end;
  end;

  FCarregando := True;
  try
    CurId := 0;
    if not dmDados.qrMaterias.IsEmpty then
      CurId := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
    try
      if PosicionarDatasetPorId(AIdMateria) then
      begin
        dmDados.qrMaterias.Edit;
        if dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil then
          dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger := AMarkIn;
        if dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil then
          dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger := AMarkOut;
        if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
          dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := AVelPct;
        if dmDados.qrMaterias.FindField('AUTO_NEXT') <> nil then
        begin
          if AAutoNext then
            dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString := 'S'
          else
            dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString := 'N';
        end;
        dmDados.qrMaterias.Post;
        dmDados.IB_Transaction1.CommitRetaining;
      end;
    except
    end;
    if (CurId > 0) and (CurId <> AIdMateria) then
      PosicionarDatasetPorId(CurId);
  finally
    FCarregando := False;
  end;
end;

procedure TFormMaterias.SalvarParametrosVMixNoBanco(ARecNo: Integer;
  AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
var
  Idx: Integer;
begin
  Idx := ObterIndiceCachePorRecNo(ARecNo);
  if Idx >= 0 then
    SalvarParametrosVMixPorId(FListaCache[Idx].ID, AMarkIn, AMarkOut, AVelPct, AAutoNext)
  else if FIdPreviewAtivo > 0 then
    SalvarParametrosVMixPorId(FIdPreviewAtivo, AMarkIn, AMarkOut, AVelPct, AAutoNext);
end;

procedure TFormMaterias.MoverItemPlaylist(AIdxCache, ADelta: Integer);
var
  NovoIdx, IdA, IdB, OrdemA, OrdemB, TargetID: Integer;
begin
  EnterCriticalSection(FCacheLock);
  try
    if (AIdxCache < 0) or (AIdxCache > High(FListaCache)) then Exit;
    NovoIdx := AIdxCache + ADelta;
    if (NovoIdx < 0) or (NovoIdx > High(FListaCache)) then Exit;

    IdA := FListaCache[AIdxCache].ID;
    IdB := FListaCache[NovoIdx].ID;
    OrdemA := FListaCache[AIdxCache].Ordem;
    OrdemB := FListaCache[NovoIdx].Ordem;
    if OrdemA = OrdemB then
    begin
      OrdemA := AIdxCache + 1;
      OrdemB := NovoIdx + 1;
    end;
    TargetID := IdA;
  finally
    LeaveCriticalSection(FCacheLock);
  end;

  FCarregando := True;
  try
    dmDados.ExecutarComandoSQL(Format('UPDATE MATERIAS SET ORDEM = %d WHERE ID_MATERIA = %d', [OrdemB, IdA]));
    dmDados.ExecutarComandoSQL(Format('UPDATE MATERIAS SET ORDEM = %d WHERE ID_MATERIA = %d', [OrdemA, IdB]));
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Close;
    dmDados.qrMaterias.Open;
  finally
    FCarregando := False;
  end;

  SincronizarCacheMaterias;
  PosicionarDatasetPorId(TargetID);
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.IrParaItemPlaylist(ADelta: Integer);
var
  IdxAtual, NovoIdx, TargetId: Integer;
begin
  EnterCriticalSection(FCacheLock);
  try
    if Length(FListaCache) = 0 then Exit;

    IdxAtual := ObterIndiceCachePorId(FIdProgramAtivo);
    if IdxAtual < 0 then
      IdxAtual := ObterIndiceCachePorId(FIdPreviewAtivo);
    if IdxAtual < 0 then
      IdxAtual := ObterIndiceCachePorTitulo(FTituloProgramAtivo);
    if IdxAtual < 0 then
      IdxAtual := 0;

    NovoIdx := IdxAtual + ADelta;
    if NovoIdx > High(FListaCache) then
    begin
      if chkLoopVideo.Checked then
        NovoIdx := 0
      else
        NovoIdx := High(FListaCache);
    end
    else if NovoIdx < 0 then
    begin
      if chkLoopVideo.Checked then
        NovoIdx := High(FListaCache)
      else
        NovoIdx := 0;
    end;

    if (NovoIdx >= 0) and (NovoIdx <= High(FListaCache)) then
      TargetId := FListaCache[NovoIdx].ID
    else
      TargetId := 0;
  finally
    LeaveCriticalSection(FCacheLock);
  end;

  if TargetId > 0 then
  begin
    FSuprimirAutoLoadPreviewVideo := True;
    try
      PosicionarDatasetPorId(TargetId);
      AtualizarPreviewItem;
    finally
      FSuprimirAutoLoadPreviewVideo := False;
    end;
    btnFadeClick(Self);
    InvalidarDeckAtivo;
  end;
end;

{ ============================================================================
  ENGINES GPU NATIVAS: PREVIEW E ESPELHO LOCAL DO PROGRAM
  ============================================================================ }

function TFormMaterias.ObterBackendSelecionado: TVMixPlayerBackend;
begin
  if cboPlayer = nil then
  begin
    Result := vpbMediaFoundationGPU;
    Exit;
  end;

  case cboPlayer.ItemIndex of
    0: Result := vpbMediaFoundationGPU;
    1: Result := vpbDirectShowEVR;
    2: Result := vpbAutoGPU;
  else
    Result := vpbMediaFoundationGPU;
  end;
end;

procedure TFormMaterias.GarantirContainerPreview;
begin
  if FPnlPreviewVideo = nil then
  begin
    FPnlPreviewVideo := TPanel.Create(Self);
    FPnlPreviewVideo.Parent := pnlBoxPreview;
    FPnlPreviewVideo.Align := alClient;
    FPnlPreviewVideo.BevelOuter := bvNone;
    FPnlPreviewVideo.Color := clBlack;
    FPnlPreviewVideo.Visible := False;
    FPnlPreviewVideo.OnDblClick := btnExibirClick;
    FPnlPreviewVideo.OnResize := pnlPreviewVideoResize;
  end;
  if FDSPlayerPreview = nil then
    FDSPlayerPreview := TDirectShowPlayer.Create;
end;

procedure TFormMaterias.RenderizarImagemNoMonitor(AImage: TImage;
  const Titulo, Caminho: string; ModoProgram: Boolean);
var
  Pic: TPicture;
  Thumb: TBitmap;
  W, H: Integer;
  CanvasBmp: TBitmap;
  Efetivo: string;
begin
  if AImage = nil then Exit;
  if Trim(Caminho) = '' then
  begin
    DesenharCardMonitor(AImage, Titulo, Caminho, False, ModoProgram);
    Exit;
  end;

  Efetivo := NetMediaCache.ResolverCaminhoEfetivoRapido(Caminho);

  { Para Preview de imagem na rede ainda nao sincronizada: dispara copia em background
    sem travar a UI e mostra a miniatura em cache imediatamente; ao concluir atualiza sozinho }
  if (not ModoProgram) and EhCaminhoRede(Efetivo) then
  begin
    if HandleAllocated then
      NetMediaCache.SolicitarPrefetch(Caminho, True, Handle, WM_MATERIA_NETCACHE_READY, True);
    Thumb := ObterThumbCache(Caminho, 'IMAGEM');
    if (Thumb <> nil) and (Thumb.Width > 0) then
    begin
      W := AImage.Width;
      H := AImage.Height;
      if (W > 0) and (H > 0) then
      begin
        CanvasBmp := TBitmap.Create;
        try
          CanvasBmp.Width := W;
          CanvasBmp.Height := H;
          CanvasBmp.Canvas.Brush.Color := RGB(10, 15, 28);
          CanvasBmp.Canvas.FillRect(Rect(0, 0, W, H));
          DesenharBitmapProporcional(CanvasBmp.Canvas, Rect(0, 0, W, H), Thumb);
          AImage.Picture.Assign(CanvasBmp);
          Exit;
        finally
          CanvasBmp.Free;
        end;
      end
      else
      begin
        AImage.Picture.Assign(Thumb);
        Exit;
      end;
    end;
    DesenharCardMonitor(AImage, Titulo, Caminho, True, ModoProgram);
    Exit;
  end;

  if ModoProgram and EhCaminhoRede(Efetivo) then
    PrepararMidiaLocalAntesDeProjetar(Caminho, Titulo, 8000, Efetivo);

  if not ArquivoExisteFast(Efetivo) then
  begin
    DesenharCardMonitor(AImage, Titulo, Caminho, False, ModoProgram);
    Exit;
  end;

  Pic := TPicture.Create;
  try
    if LoadImageGdip(Efetivo, Pic, RGB(10, 15, 28)) and
       (Pic.Graphic <> nil) and (Pic.Width > 0) and (Pic.Height > 0) then
    begin
      AImage.Picture.Assign(Pic.Graphic);
      Exit;
    end;
  finally
    Pic.Free;
  end;

  Thumb := ObterThumbCache(Caminho, 'IMAGEM');
  if (Thumb <> nil) and (Thumb.Width > 0) then
  begin
    W := AImage.Width;
    H := AImage.Height;
    if (W > 0) and (H > 0) then
    begin
      CanvasBmp := TBitmap.Create;
      try
        CanvasBmp.Width := W;
        CanvasBmp.Height := H;
        CanvasBmp.Canvas.Brush.Color := RGB(10, 15, 28);
        CanvasBmp.Canvas.FillRect(Rect(0, 0, W, H));
        DesenharBitmapProporcional(CanvasBmp.Canvas, Rect(0, 0, W, H), Thumb);
        AImage.Picture.Assign(CanvasBmp);
        Exit;
      finally
        CanvasBmp.Free;
      end;
    end
    else
    begin
      AImage.Picture.Assign(Thumb);
      Exit;
    end;
  end;

  DesenharCardMonitor(AImage, Titulo, Caminho, True, ModoProgram);
end;

procedure TFormMaterias.CarregarPreviewVideoPausado(const Caminho: string; StartSec: Double);
var
  InitPos, DurReal: Double;
  IdxCache, MatId: Integer;
  Efetivo: string;
begin
  PararPlayerPreview;
  Efetivo := NetMediaCache.ResolverCaminhoEfetivoRapido(Caminho);
  if (Efetivo = '') or (not ArquivoExisteFast(Efetivo)) then Exit;

  GarantirContainerPreview;
  imgPreview.Visible := False;
  FPnlPreviewVideo.Visible := True;
  FPnlPreviewVideo.BringToFront;
  FPnlPreviewVideo.HandleNeeded;
  pnlBoxPreview.Realign;

  if (not IsWindowVisible(FPnlPreviewVideo.Handle)) or
     (FPnlPreviewVideo.ClientWidth <= 4) or (FPnlPreviewVideo.ClientHeight <= 4) then
  begin
    FPnlPreviewVideo.Visible := False;
    imgPreview.Visible := True;
    FPreviewPendenteLoad := True;
    Exit;
  end;

  FPreviewPendenteLoad := False;
  FDSPlayerPreview.BackendPreferido := ObterBackendSelecionado;
  FDSPlayerPreview.Loop := False;
  FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);

  InitPos := StartSec;
  if (InitPos <= 0) and (FMarkInPreview > 0) then
    InitPos := FMarkInPreview;

  if FDSPlayerPreview.CarregarArquivoPausado(Efetivo, FPnlPreviewVideo.Handle, InitPos) then
  begin
    FDSPlayerPreview.SetVolume(tbVolPreview.Position);
    FDSPlayerPreview.SetRate(FRatePreview);
    FPreviewVideoAberto := True;
    FEstaTocandoPreview := False;
    btnPlayPrev.Caption := '> Play';

    DurReal := FDSPlayerPreview.GetDuracaoSeg;
    if DurReal > 0 then
    begin
      FDurSegPreview := DurReal;
      IdxCache := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
      if IdxCache >= 0 then MatId := FListaCache[IdxCache].ID else MatId := 0;
      SincronizarDuracaoPreviewObtida(MatId, Caminho, DurReal);
    end;
    FPosSegPreview := FDSPlayerPreview.GetPosicaoSeg;
    if (FPosSegPreview <= 0.05) and (InitPos > 0.05) then
      FPosSegPreview := InitPos;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end
  else
  begin
    FPnlPreviewVideo.Visible := False;
    imgPreview.Visible := True;
    DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, Caminho, ArquivoExisteFast(Efetivo), False);
  end;
end;

procedure TFormMaterias.IniciarPlayerPreview(const Caminho: string; StartSec: Integer);
var
  InitPos, DurReal: Double;
  IdxCache, MatId: Integer;
  Efetivo: string;
begin
  PararPlayerPreview;
  PrepararMidiaLocalAntesDeProjetar(Caminho, FTituloPreviewAtivo, 30000, Efetivo);
  if not ArquivoExisteFast(Efetivo) then Exit;

  GarantirContainerPreview;
  imgPreview.Visible := False;
  FPnlPreviewVideo.Visible := True;
  FPnlPreviewVideo.BringToFront;
  FPnlPreviewVideo.HandleNeeded;
  pnlBoxPreview.Realign;

  FDSPlayerPreview.BackendPreferido := ObterBackendSelecionado;
  FDSPlayerPreview.Loop := False;
  FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);

  if FDSPlayerPreview.CarregarArquivo(Efetivo, FPnlPreviewVideo.Handle) then
  begin
    FPreviewPendenteLoad := False;
    FDSPlayerPreview.SetVolume(tbVolPreview.Position);
    FDSPlayerPreview.SetRate(FRatePreview);

    DurReal := FDSPlayerPreview.GetDuracaoSeg;
    if DurReal > 0 then
    begin
      FDurSegPreview := DurReal;
      IdxCache := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
      if IdxCache >= 0 then MatId := FListaCache[IdxCache].ID else MatId := 0;
      SincronizarDuracaoPreviewObtida(MatId, Caminho, DurReal);
    end;

    InitPos := StartSec;
    if (InitPos <= 0) and (FMarkInPreview > 0) then
      InitPos := FMarkInPreview;
    if InitPos > 0 then
      FDSPlayerPreview.SetPosicaoSeg(InitPos);

    FDSPlayerPreview.Play;
    FPreviewVideoAberto := True;
    FEstaTocandoPreview := True;
    btnPlayPrev.Caption := '|| Pause';
  end
  else
  begin
    FPnlPreviewVideo.Visible := False;
    imgPreview.Visible := True;
  end;
end;

procedure TFormMaterias.PararPlayerPreview;
begin
  FPreviewVideoAberto := False;
  FEstaTocandoPreview := False;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.Fechar;
  if FPnlPreviewVideo <> nil then
    FPnlPreviewVideo.Visible := False;
  if imgPreview <> nil then
    imgPreview.Visible := True;
  if btnPlayPrev <> nil then
    btnPlayPrev.Caption := '> Play';
end;

procedure TFormMaterias.PausarOuContinuarPreview;
begin
  if not FPreviewVideoAberto or (FDSPlayerPreview = nil) then Exit;

  if FEstaTocandoPreview then
  begin
    FDSPlayerPreview.Pause;
    FEstaTocandoPreview := False;
    btnPlayPrev.Caption := '> Play';
  end
  else
  begin
    FDSPlayerPreview.Play;
    FEstaTocandoPreview := True;
    btnPlayPrev.Caption := '|| Pause';
  end;
end;

procedure TFormMaterias.DefinirPosicaoPreview(Segundos: Double);
var
  Dur: Double;
  LocalP: string;
begin
  Dur := FDurSegPreview;
  if Dur <= 0 then Dur := 36000;
  if Segundos < 0 then Segundos := 0;
  if Segundos > Dur then Segundos := Dur;
  FPosSegPreview := Segundos;

  if (not FPreviewVideoAberto) and SameText(FTipoPreviewAtivo, 'VIDEO') and
     (Trim(FCaminhoPreviewAtivo) <> '') and ArquivoExisteFast(FCaminhoPreviewAtivo) then
  begin
    if NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, LocalP) then
      CarregarPreviewVideoPausado(LocalP, Segundos)
    else if HandleAllocated then
      NetMediaCache.SolicitarPrefetch(FCaminhoPreviewAtivo, True, Handle, WM_MATERIA_NETCACHE_READY, False);
    Exit;
  end;

  if FPreviewVideoAberto and (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
  begin
    if (not FDraggingScrubPrev) or ((GetTickCount - FLastSeekPrevTick) >= 55) then
    begin
      FLastSeekPrevTick := GetTickCount;
      FDSPlayerPreview.SetPosicaoSeg(Segundos);
    end;
  end;
end;

procedure TFormMaterias.DefinirVolumePreview(Vol0a100: Integer);
begin
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    FDSPlayerPreview.SetVolume(Vol0a100);
end;

procedure TFormMaterias.AtualizarEstadoPreview;
var
  D, P: Double;
  IdxCache, MatId: Integer;
begin
  if not FPreviewVideoAberto or (FDSPlayerPreview = nil) or (not FDSPlayerPreview.Carregado) then
    Exit;

  FDSPlayerPreview.VerificarFimDeMidia;
  D := FDSPlayerPreview.GetDuracaoSeg;
  P := FDSPlayerPreview.GetPosicaoSeg;
  if (D > 0) and (Abs(D - FDurSegPreview) > 0.5) then
  begin
    FDurSegPreview := D;
    IdxCache := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
    if IdxCache >= 0 then MatId := FListaCache[IdxCache].ID else MatId := 0;
    SincronizarDuracaoPreviewObtida(MatId, FCaminhoPreviewAtivo, D);
  end
  else if D > 0 then
    FDurSegPreview := D;

  FPosSegPreview := P;
  FEstaTocandoPreview := FDSPlayerPreview.EstaTocando;
  if FEstaTocandoPreview then
    btnPlayPrev.Caption := '|| Pause'
  else
    btnPlayPrev.Caption := '> Play';
end;

procedure TFormMaterias.IniciarEspelhoProgramLocal(const Caminho: string; StartSec: Integer);
begin
  { Arquitetura Zero-Double-Decode (INST-05 / MEL-01):
    Em vez de abrir um 2o decodificador DirectShow/MF completo do mesmo video,
    espelha quadros reduzidos diretamente do compositor GPU de FormExibicao em imgProgram }
  PararEspelhoProgramLocal;
  FMirrorAtivo := True;
  FLastMirrorFrameTick := 0;
  pnlProgramVideo.Visible := False;
  imgProgram.Visible := True;
  if FMirrorBmp = nil then
    FMirrorBmp := TBitmap.Create;
  if (FormExibicao <> nil) and FormExibicao.Visible and
     FormExibicao.CopiarQuadroAtualProgram(FMirrorBmp, Max(160, imgProgram.Width), Max(90, imgProgram.Height)) then
    imgProgram.Picture.Bitmap.Assign(FMirrorBmp)
  else
    DesenharCardMonitor(imgProgram, FTituloProgramAtivo, Caminho, True, True);
end;

procedure TFormMaterias.PararEspelhoProgramLocal;
begin
  Inc(FMirrorGen);
  FMirrorPendingPath := '';
  FMirrorAtivo := False;
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.Fechar;
end;

procedure TFormMaterias.ComandoEspelhoProgramLocal(const Cmd: string);
begin
  if not FMirrorAtivo then Exit;
  FLastMirrorFrameTick := 0;
  if (FormExibicao <> nil) and FormExibicao.Visible then
  begin
    if FMirrorBmp = nil then
      FMirrorBmp := TBitmap.Create;
    if FormExibicao.CopiarQuadroAtualProgram(FMirrorBmp, Max(160, imgProgram.Width), Max(90, imgProgram.Height)) then
      imgProgram.Picture.Bitmap.Assign(FMirrorBmp);
  end;
end;

{ ============================================================================
  CONTROLES VMIX PRO (MARK IN/OUT, VELOCIDADE, STEP, TRANSICOES, AUTO-NEXT)
  ============================================================================ }

function TFormMaterias.ProximaVelocidadeVMix(ARateAtual: Double): Double;
begin
  if ARateAtual < 0.45 then Result := 0.50
  else if ARateAtual < 0.70 then Result := 0.75
  else if ARateAtual < 0.95 then Result := 1.00
  else if ARateAtual < 1.20 then Result := 1.25
  else if ARateAtual < 1.45 then Result := 1.50
  else if ARateAtual < 1.90 then Result := 2.00
  else Result := 0.25;
end;

function TFormMaterias.NomeEstiloTransicao(AStyle: TVMixTransitionStyle): string;
begin
  case AStyle of
    vtsWipeH:         Result := 'Wipe H';
    vtsWipeV:         Result := 'Wipe V';
    vtsSlideH:        Result := 'Slide H';
    vtsZoom:          Result := 'Zoom';
    vtsStinger:       Result := 'Stinger';
    vtsCut:           Result := 'Corte';
    vtsMerge:         Result := 'Merge';
    vtsFly:           Result := 'Fly';
    vtsCrossZoom:     Result := 'CrossZoom';
    vtsVerticalSlide: Result := 'VertSlide';
    vtsWipeReverse:   Result := 'Wipe Rev';
    vtsForma:         Result := 'Forma';
    vtsFormaCirculo:  Result := 'Forma Circ';
    vtsFormaLosango:  Result := 'Forma Los';
    vtsFormaCruz:     Result := 'Forma Cruz';
  else
    Result := 'Dissolve';
  end;
end;

procedure TFormMaterias.cboPlayerChange(Sender: TObject);
begin
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.BackendPreferido := ObterBackendSelecionado;
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.BackendPreferido := ObterBackendSelecionado;
  if FormExibicao <> nil then
    FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
end;

procedure TFormMaterias.btnMarkInPrevClick(Sender: TObject);
var
  Idx: Integer;
  ItemAutoNext: Boolean;
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  FMarkInPreview := FPosSegPreview;
  if (FMarkOutPreview > 0) and (FMarkOutPreview <= FMarkInPreview) then
    FMarkOutPreview := 0;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx >= 0 then
    ItemAutoNext := FListaCache[Idx].AutoNext
  else
    ItemAutoNext := FAutoNextAtivo;
  SalvarParametrosVMixPorId(FIdPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), ItemAutoNext);
  AtualizarBarraWebBrowserPreview;
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnMarkOutPrevClick(Sender: TObject);
var
  Idx: Integer;
  ItemAutoNext: Boolean;
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  if FPosSegPreview > FMarkInPreview then
    FMarkOutPreview := FPosSegPreview
  else
    FMarkOutPreview := FDurSegPreview;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx >= 0 then
    ItemAutoNext := FListaCache[Idx].AutoNext
  else
    ItemAutoNext := FAutoNextAtivo;
  SalvarParametrosVMixPorId(FIdPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), ItemAutoNext);
  AtualizarBarraWebBrowserPreview;
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnClearInOutPrevClick(Sender: TObject);
var
  Idx: Integer;
  ItemAutoNext: Boolean;
begin
  FMarkInPreview := 0;
  FMarkOutPreview := 0;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(0, 0);
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx >= 0 then
    ItemAutoNext := FListaCache[Idx].AutoNext
  else
    ItemAutoNext := FAutoNextAtivo;
  SalvarParametrosVMixPorId(FIdPreviewAtivo, 0, 0,
    Round(FRatePreview * 100), ItemAutoNext);
  AtualizarBarraWebBrowserPreview;
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnStepPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  if not FPreviewVideoAberto then
    CarregarPreviewVideoPausado(FCaminhoPreviewAtivo, FPosSegPreview);
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
  begin
    FDSPlayerPreview.FrameStep;
    FEstaTocandoPreview := False;
    btnPlayPrev.Caption := '> Play';
    AtualizarEstadoPreview;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end;
end;

procedure TFormMaterias.btnRatePrevClick(Sender: TObject);
var
  Idx: Integer;
  ItemAutoNext: Boolean;
begin
  FRatePreview := ProximaVelocidadeVMix(FRatePreview);
  if btnRatePrev <> nil then
    btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    FDSPlayerPreview.SetRate(FRatePreview);
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx >= 0 then
    ItemAutoNext := FListaCache[Idx].AutoNext
  else
    ItemAutoNext := FAutoNextAtivo;
  SalvarParametrosVMixPorId(FIdPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), ItemAutoNext);
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnStepProgClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarQuadro;
    ComandoEspelhoProgramLocal('step');
    btnPlayPauseVideo.Caption := '> Reproduzir';
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnRateProgClick(Sender: TObject);
var
  Idx: Integer;
  ItemAutoNext: Boolean;
begin
  FRateProgram := ProximaVelocidadeVMix(FRateProgram);
  if btnRateProg <> nil then
    btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
    FormExibicao.DefinirVelocidade(FRateProgram);
  if FIdProgramAtivo > 0 then
  begin
    Idx := ObterIndiceCachePorId(FIdProgramAtivo);
    if Idx >= 0 then
      ItemAutoNext := FListaCache[Idx].AutoNext
    else
      ItemAutoNext := FAutoNextAtivo;
    SalvarParametrosVMixPorId(FIdProgramAtivo, Round(FMarkInProgram), Round(FMarkOutProgram),
      Round(FRateProgram * 100), ItemAutoNext);
  end;
  InvalidarDeckAtivo;
end;

function ProximoEstiloTransicaoCiclo(AAtual: TVMixTransitionStyle): TVMixTransitionStyle;
const
  Ordem: array[0..14] of TVMixTransitionStyle = (
    vtsFade, vtsForma, vtsFormaCirculo, vtsFormaLosango, vtsFormaCruz,
    vtsMerge, vtsWipeH, vtsWipeV, vtsWipeReverse,
    vtsSlideH, vtsVerticalSlide, vtsZoom, vtsCrossZoom, vtsFly, vtsStinger
  );
var
  I: Integer;
begin
  Result := vtsFade;
  for I := 0 to High(Ordem) do
    if Ordem[I] = AAtual then
    begin
      Result := Ordem[(I + 1) mod Length(Ordem)];
      Exit;
    end;
end;

procedure TFormMaterias.btnTransStyleClick(Sender: TObject);
var
  Nome: string;
begin
  FTransitionStyle := ProximoEstiloTransicaoCiclo(FTransitionStyle);
  Nome := NomeEstiloTransicao(FTransitionStyle);
  if btnTransStyle <> nil then
    btnTransStyle.Caption := 'Efeito: ' + Nome;
  if FTransitionStyle = vtsStinger then
  begin
    btnFade.Caption := 'Stinger [Vinheta]';
    PreaquecerStingerAsync(G_VMixCfg.StingerPath);
  end
  else
    btnFade.Caption := Nome + ' [Take]';
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.AtualizarCaptionsSlotsTransicao;
var
  I: Integer;
  Cap: string;
begin
  for I := 1 to 4 do
    if btnTransSlot[I] <> nil then
    begin
      Cap := NomeEstiloTransicao(G_VMixCfg.TransSlots[I].Style);
      if SameText(Cap, 'Dissolve') then Cap := 'Fade';
      if Length(Cap) > 7 then Cap := Copy(Cap, 1, 7);
      btnTransSlot[I].Caption := Format('%d:%s', [I, Cap]);
    end;
end;

procedure TFormMaterias.btnTransSlotClick(Sender: TObject);
var
  Slot: Integer;
begin
  if not (Sender is TComponent) then Exit;
  Slot := TComponent(Sender).Tag;
  if (Slot < 1) or (Slot > 4) then Exit;
  ExecutarTransicaoComEstilo(G_VMixCfg.TransSlots[Slot].Style, G_VMixCfg.TransSlots[Slot].DurationMs);
end;

procedure TFormMaterias.btnTransSlotMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Slot: Integer;
begin
  if Button <> mbRight then Exit;
  if not (Sender is TComponent) then Exit;
  Slot := TComponent(Sender).Tag;
  if (Slot < 1) or (Slot > 4) then Exit;
  G_VMixCfg.TransSlots[Slot].Style := ProximoEstiloTransicaoCiclo(G_VMixCfg.TransSlots[Slot].Style);
  if dmDados <> nil then
    dmDados.SalvarConfigVMixIni;
  AtualizarCaptionsSlotsTransicao;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnCenterOvlClick(Sender: TObject);
var
  Canal, Idx: Integer;
begin
  if not (Sender is TComponent) then Exit;
  Canal := EnsureRange(TComponent(Sender).Tag, 1, 4);
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if ProjectionManager.ProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);

  if FormExibicao.OverlayCanalAtivo(Canal) then
    FormExibicao.DesativarOverlayCanal(Canal)
  else
  begin
    Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
    if Idx < 0 then
      Idx := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
  if Idx < 0 then Idx := ObterIndiceCachePorTitulo(FTituloPreviewAtivo);
    if Idx >= 0 then
    begin
      FormExibicao.ConfigurarChromaOverlay(Canal, FListaCache[Idx].ChromaAtivo,
        FListaCache[Idx].ChromaCor, FListaCache[Idx].ChromaTol);
      FormExibicao.AlternarOverlayCanal(Canal, FListaCache[Idx].Titulo,
        ResolverTipoOverlay(FListaCache[Idx]), FListaCache[Idx].Caminho, FListaCache[Idx].ID);
    end;
  end;
  AtualizarBotoesBarraPro;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.chkAutoNextClick(Sender: TObject);
begin
  if chkAutoNext <> nil then
    FAutoNextAtivo := chkAutoNext.Checked;
  if FRecNoPreviewAtivo > 0 then
    SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
      Round(FRatePreview * 100), FAutoNextAtivo);
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.AcionarAutoPlayProximoItem;
begin
  IrParaItemPlaylist(1);
end;

{ ============================================================================
  CICLO DE VIDA DO FORMULARIO E LAYOUT RESPONSIVO
  ============================================================================ }

procedure CancelarJobsThumbsDaJanela(AOwnerWnd: HWND);
var
  I: Integer;
  J: TThumbJob;
begin
  if (AOwnerWnd = 0) or (not G_ThumbCSAlive) then Exit;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue <> nil then
    begin
      for I := G_ThumbQueue.Count - 1 downto 0 do
      begin
        J := TThumbJob(G_ThumbQueue[I]);
        if (J <> nil) and (J.OwnerWnd = AOwnerWnd) then
        begin
          J.Free;
          G_ThumbQueue.Delete(I);
        end;
      end;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

procedure TFormMaterias.DestroyWindowHandle;
begin
  RevogarAceiteDragDropJanela;
  if HandleAllocated then
    CancelarJobsThumbsDaJanela(Handle);
  if csDestroying in ComponentState then
    FThumbGen := -1
  else
    Inc(FThumbGen);
  if FThumbPending <> nil then
    FThumbPending.Clear;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  PararPlayerPreview;
  PararEspelhoProgramLocal;
  inherited DestroyWindowHandle;
end;

procedure TFormMaterias.CreateWnd;
begin
  inherited CreateWnd;
  if FThumbGen < 0 then
    FThumbGen := 0;
  InitializeCriticalSection(FCacheLock);
  InitGdiPlus;
  RegistrarAceiteDragDropJanela;
  if FThumbPending <> nil then
    FThumbPending.Clear;
  if FInicializado and (not (csDestroying in ComponentState)) then
    RequisitarThumbsEDuracoesPendentes;
end;

destructor TFormMaterias.Destroy;
begin
  FThumbGen := -1;
  RevogarAceiteDragDropJanela;
  FDropTargetIntf := nil;
  FDropTargetObj := nil;
  if FOleDropInited then
  begin
    OleUninitialize;
    FOleDropInited := False;
  end;
  SetLength(FPendingDropPaths, 0);
  if HandleAllocated then
    CancelarJobsThumbsDaJanela(Handle);
  if FTmrTriggerDelay <> nil then
    FTmrTriggerDelay.Enabled := False;
  FreeAndNil(FTmrTriggerDelay);
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  if (dmDados <> nil) and (dmDados.qrMaterias <> nil) then
    dmDados.qrMaterias.AfterScroll := nil;
  if ProjectionManagerAtivo then
  begin
    ProjectionManager.UnregisterStudioHandler(OnExecutarAcaoRemotaOuAtalho);
    if ProjectionManager.EstaNoArComo(poMateria, Self) then
      ProjectionManager.PararProgram(True);
  end;
  if AtemSwitcherAtivo then
    AtemSwitcher.RemoverListener(OnAtemStateChanged);
  if FormExibicao <> nil then
    FormExibicao.ConfigurarPainelHostPadrao(nil);
  PararPlayerPreview;
  PararEspelhoProgramLocal;
  FreeAndNil(FMirrorBmp);
  FreeAndNil(FDSPlayerPreview);
  FreeAndNil(FDSPlayerProgramMirror);
  LimparThumbsCache;
  FreeAndNil(FThumbPaths);
  FreeAndNil(FThumbBitmaps);
  FreeAndNil(FDurPaths);
  FreeAndNil(FThumbPending);
  FreeAndNil(pmCardContext);
  DeleteCriticalSection(FCacheLock);
  inherited Destroy;
end;

procedure TFormMaterias.AtualizarBotoesBarraPro;
var
  Ch: Integer;
  Ativo: Boolean;
begin
  for Ch := 1 to 4 do
    if btnCenterOvl[Ch] <> nil then
    begin
      Ativo := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Ch);
      if Ativo then
        btnCenterOvl[Ch].ButtonStyle := wbsPrimary
      else
        btnCenterOvl[Ch].ButtonStyle := wbsDarkSlate;
    end;

  if btnVmRecord <> nil then
  begin
    Ativo := StreamRecorderEngine.EstaAtivo and SameText(StreamRecorderEngine.ObterTelemetria.Mode, 'FILE');
    if Ativo then
    begin
      btnVmRecord.ButtonStyle := wbsDanger;
      btnVmRecord.Caption := 'REC ON';
    end
    else
    begin
      btnVmRecord.ButtonStyle := wbsDarkDanger;
      btnVmRecord.Caption := 'Record';
    end;
  end;

  if btnVmStream <> nil then
  begin
    Ativo := StreamRecorderEngine.EstaAtivo and (not SameText(StreamRecorderEngine.ObterTelemetria.Mode, 'FILE'));
    if Ativo then
      btnVmStream.ButtonStyle := wbsDanger
    else
      btnVmStream.ButtonStyle := wbsDarkSlate;
  end;

  if btnVmExternal <> nil then
  begin
    if NdiOmtBridge.Active then
    begin
      if SameText(NdiOmtBridge.ObterStatusBadge, 'NDI:LIVE') then
        btnVmExternal.ButtonStyle := wbsSuccess
      else
        btnVmExternal.ButtonStyle := wbsPrimary;
      btnVmExternal.Caption := NdiOmtBridge.ObterStatusBadge;
    end
    else
    begin
      btnVmExternal.ButtonStyle := wbsDarkSlate;
      btnVmExternal.Caption := 'External';
    end;
  end;

  if btnVmAudioDock <> nil then
  begin
    if (pnlAudioDock <> nil) and pnlAudioDock.Visible then
      btnVmAudioDock.ButtonStyle := wbsPrimary
    else
      btnVmAudioDock.ButtonStyle := wbsDarkSlate;
  end;
end;

procedure TFormMaterias.pbTBarVerticalPaint(Sender: TObject);
var
  C: TCanvas;
  R, TrackR, HandleR, ArrowR: TRect;
  Pct, TrackH, KnobY: Integer;
  AccCol: TColor;
begin
  if pbTBarVertical = nil then Exit;
  C := pbTBarVertical.Canvas;
  R := pbTBarVertical.ClientRect;
  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(R);

  Pct := EnsureRange(tbTBar.Position, 0, 100);
  if FTBarInvertido then Pct := 100 - Pct;

  { Canal de deslizamento vertical aluminio escuro }
  TrackR := Rect((R.Right div 2) - 5, 8, (R.Right div 2) + 5, R.Bottom - 20);
  DrawSmoothRoundRect(C, TrackR, 4, RGB(7, 11, 20), RGB(51, 65, 85), 1);

  if tbTBar.Position > 0 then
    AccCol := RGB(16, 185, 129)
  else
    AccCol := RGB(59, 130, 246);

  TrackH := TrackR.Bottom - TrackR.Top - 16;
  if TrackH < 10 then TrackH := 10;
  KnobY := TrackR.Top + Round((Pct / 100.0) * TrackH);

  { Traco iluminado do progresso T-Bar }
  if FTBarInvertido then
    DrawSmoothRoundRect(C, Rect(TrackR.Left + 2, KnobY + 8, TrackR.Right - 2, TrackR.Bottom - 2),
      2, AccCol, clNone, 0)
  else
    DrawSmoothRoundRect(C, Rect(TrackR.Left + 2, TrackR.Top + 2, TrackR.Right - 2, KnobY + 8),
      2, AccCol, clNone, 0);

  { Handle T-Bar metalico central }
  HandleR := Rect(6, KnobY, R.Right - 6, KnobY + 16);
  DrawSmoothRoundRect(C, HandleR, 4, RGB(226, 232, 240), AccCol, 2);
  C.Pen.Color := RGB(51, 65, 85);
  C.MoveTo(HandleR.Left + 8, HandleR.Top + 8);
  C.LineTo(HandleR.Right - 8, HandleR.Top + 8);

  { Indicador de direcao + percentual no rodape }
  ArrowR := Rect(2, R.Bottom - 18, R.Right - 2, R.Bottom - 1);
  C.Brush.Style := bsClear;
  C.Font.Name := 'Inter';
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(148, 163, 184);
  if FTBarInvertido then
    DrawText(C.Handle, PChar(Format('^ %d%%', [tbTBar.Position])), -1, ArrowR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, PChar(Format('v %d%%', [tbTBar.Position])), -1, ArrowR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormMaterias.AtualizarTBarPorCoordenada(Y: Integer);
var
  TrackTop, TrackBot, PosPct: Integer;
  Frac: Double;
begin
  if pbTBarVertical = nil then Exit;
  TrackTop := 14;
  TrackBot := Max(TrackTop + 12, pbTBarVertical.Height - 26);
  Frac := EnsureRange((Y - TrackTop) / (TrackBot - TrackTop), 0.0, 1.0);
  if FTBarInvertido then Frac := 1.0 - Frac;
  PosPct := Round(Frac * 100.0);
  if PosPct <> tbTBar.Position then
    tbTBar.Position := PosPct;
  pbTBarVertical.Invalidate;
end;

procedure TFormMaterias.pbTBarVerticalMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  FTBarDragging := True;
  SetCaptureControl(pbTBarVertical);
  AtualizarTBarPorCoordenada(Y);
end;

procedure TFormMaterias.pbTBarVerticalMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if FTBarDragging then
  begin
    if not (ssLeft in Shift) then
    begin
      FTBarDragging := False;
      if GetCaptureControl = pbTBarVertical then
        SetCaptureControl(nil);
      Exit;
    end;
    AtualizarTBarPorCoordenada(Y);
  end;
end;

procedure TFormMaterias.pbTBarVerticalMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FTBarDragging := False;
  if GetCaptureControl = pbTBarVertical then
    SetCaptureControl(nil);
end;

procedure TFormMaterias.AplicarFiltroCategoria(const ACat: string);
  procedure StyleCat(ABtn: TWebButton; const AKey: string);
  begin
    if ABtn = nil then Exit;
    if SameText(FCategoryFilter, AKey) then ABtn.ButtonStyle := wbsPrimary
    else ABtn.ButtonStyle := wbsDarkSlate;
  end;
begin
  FCategoryFilter := UpperCase(Trim(ACat));
  if FCategoryFilter = '' then FCategoryFilter := 'ALL';
  FCardsScrollY := 0;
  StyleCat(btnCatAll, 'ALL');
  StyleCat(btnCatVideo, 'VIDEO');
  StyleCat(btnCatImagem, 'IMAGEM');
  StyleCat(btnCatCap, 'CAPTURA');
  StyleCat(btnCatGtNdi, 'GT_NDI');
  if pbCards <> nil then pbCards.Invalidate;
end;

procedure TFormMaterias.btnCatFiltroClick(Sender: TObject);
begin
  if not (Sender is TComponent) then Exit;
  case TComponent(Sender).Tag of
    1: AplicarFiltroCategoria('VIDEO');
    2: AplicarFiltroCategoria('IMAGEM');
    3: AplicarFiltroCategoria('CAPTURA');
    4: AplicarFiltroCategoria('GT_NDI');
  else
    AplicarFiltroCategoria('ALL');
  end;
end;

procedure TFormMaterias.FormStudioMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  MaxScroll: Integer;
begin
  if (FViewMode = dvmCards) and (pbCards <> nil) and pnlCardsDeck.Visible then
  begin
    MaxScroll := Max(0, FCardsContentH - pbCards.ClientHeight + 16);
    if WheelDelta > 0 then
      FCardsScrollY := Max(0, FCardsScrollY - 56)
    else
      FCardsScrollY := Min(MaxScroll, FCardsScrollY + 56);
    pbCards.Invalidate;
    Handled := True;
  end
  else if (FViewMode = dvmPlaylist) and (pbPlaylist <> nil) and (pnlPlaylistDeck <> nil) and pnlPlaylistDeck.Visible then
  begin
    MaxScroll := Max(0, FPlaylistContentH - Max(40, pbPlaylist.ClientHeight - 54));
    if WheelDelta > 0 then
      FPlaylistScrollY := Max(0, FPlaylistScrollY - 40)
    else
      FPlaylistScrollY := Min(MaxScroll, FPlaylistScrollY + 40);
    pbPlaylist.Invalidate;
    Handled := True;
  end
  else if (FViewMode = dvmMixer) and (pbAudioMixer <> nil) and pnlMixerDeck.Visible then
  begin
    MaxScroll := Max(0, FMixerContentW - Max(80, pbAudioMixer.ClientWidth - 610));
    if WheelDelta > 0 then
      FMixerScrollX := Max(0, FMixerScrollX - 100)
    else
      FMixerScrollX := Min(MaxScroll, FMixerScrollX + 100);
    pbAudioMixer.Invalidate;
    Handled := True;
  end;
end;

procedure TFormMaterias.InicializarEstudioVMix;
    function MakeToolBtn(const ACap: string; AStyle: TWebButtonStyle; AClick: TNotifyEvent): TWebButton;
    begin
      Result := TWebButton.Create(Self);
      Result.Parent := pnlStudioTools;
      Result.Caption := ACap;
      Result.ButtonStyle := AStyle;
      Result.Font.Name := 'Inter';
      Result.Font.Size := 8;
      Result.Font.Style := [fsBold];
      Result.OnClick := AClick;
    end;
    function MakeDynBtn(AParent: TWinControl; const ACap: string; AStyle: TWebButtonStyle;
      ATag: Integer; AClick: TNotifyEvent): TWebButton;
    begin
      Result := TWebButton.Create(Self);
      Result.Parent := AParent;
      Result.Caption := ACap;
      Result.ButtonStyle := AStyle;
      Result.Tag := ATag;
      Result.Font.Name := 'Inter';
      Result.Font.Size := 8;
      Result.Font.Style := [fsBold];
      Result.OnClick := AClick;
    end;
var
  TargetHwnd: HWND;
  I: Integer;
begin
  if FInicializado then Exit;
  FInicializado := True;

  FCarregando := True;
  try
    if FRatePreview <= 0 then FRatePreview := 1.0;
    if FRateProgram <= 0 then FRateProgram := 1.0;
    FTransitionStyle := vtsFade;
    FCategoryFilter := 'ALL';
    FCardSearchQuery := '';
    FCardsScrollY := 0;
    FDragAudioTarget := -99;
    FDragCardFromIdx := -1;
    FDragCardOverIdx := -1;
    FDraggingCard := False;
    FContextCardIdx := -1;
    FLiveSafeLock := False;
    KeyPreview := True;
    OnKeyDown := FormStudioKeyDown;
    OnMouseWheel := FormStudioMouseWheel;

    pnlStudioDeck.DoubleBuffered := True;
    pnlCenterSwitcher.DoubleBuffered := True;
    pnlTBarBox.DoubleBuffered := True;
    pnlCentral.DoubleBuffered := True;
    pnlCardsDeck.DoubleBuffered := True;
    pnlMixerDeck.DoubleBuffered := True;

    if FTmrAudioFade = nil then
    begin
      FTmrAudioFade := TTimer.Create(Self);
      FTmrAudioFade.Interval := 25;
      FTmrAudioFade.Enabled := False;
      FTmrAudioFade.OnTimer := OnTimerAudioFade;
      FAudioFadeAtivo := False;
      FLastDuckFactor := 1.0;
    end;

    { Dock da barra Studio Pro e controles vMix 29 Pro }
    if pnlStudioTools = nil then
    begin
      DisableAlign;
      try
        pnlStudioTools := TWebPanel.Create(Self);
        pnlStudioTools.Parent := Self;
        pnlStudioTools.Align := alTop;
        pnlStudioTools.Height := 36;
        pnlStudioTools.BevelOuter := bvNone;
        pnlStudioTools.PanelRole := wprPlain;
        pnlStudioTools.Color := RGB(15, 23, 42);
        pnlStudioTools.Top := pnlBotoes.Top + pnlBotoes.Height;

        btnNovaCaptura := MakeToolBtn('+ Captura', wbsPrimary, btnNovaCapturaClick);
        btnTitulosGC := MakeToolBtn('Titulos GC', wbsAmber, btnTitulosGCClick);
        btnMultiView := MakeToolBtn('MultiView', wbsDarkSlate, btnMultiViewClick);
        btnPresetsCulto := MakeToolBtn('Presets Culto', wbsDarkSlate, btnPresetsCultoClick);
        btnStreamRec := MakeToolBtn('Stream / Rec', wbsDarkDanger, btnStreamRecClick);
        btnPtzWebMidi := MakeToolBtn('PTZ / Web / MIDI', wbsSecondary, btnPtzWebMidiClick);
        btnDuckingToggle := MakeToolBtn('Ducking: OFF', wbsDarkSlate, btnDuckingToggleClick);
        btnHealthCheck := MakeToolBtn('Check Midia', wbsDarkSlate, btnHealthCheckClick);
        btnSafeLock := MakeToolBtn('Trava: OFF', wbsDarkSlate, btnSafeLockClick);
        btnAtemDsk := MakeToolBtn('ATEM DSK', wbsDarkSlate, btnAtemDskClick);
        FMenuAtemDsk := CriarMenuPopupAtemDsk(Self, OnAtemStateChanged);
        btnAtemDsk.PopupMenu := FMenuAtemDsk;
        AtemSwitcher.AdicionarListener(OnAtemStateChanged);
        AtemSwitcher.ConectarSeConfigurado;
        AplicarEstadoVisualBotaoAtemDsk(btnAtemDsk, nil, True);

        lblStudioStatusBar := TWebLabel.Create(Self);
        lblStudioStatusBar.Parent := pnlStudioTools;
        lblStudioStatusBar.LabelStyle := wlsCustom;
        lblStudioStatusBar.Transparent := True;
        lblStudioStatusBar.AutoSize := False;
        lblStudioStatusBar.Font.Name := 'Inter';
        lblStudioStatusBar.Font.Size := 8;
        lblStudioStatusBar.Font.Color := RGB(148, 163, 184);
        lblStudioStatusBar.Caption := 'Studio Pro Pronto';

        { 4 Botoes de Transicao Programaveis + T-Bar Vertical + Master Overlay 1..4 no Switcher Central }
        for I := 1 to 4 do
        begin
          btnTransSlot[I] := MakeDynBtn(pnlCenterSwitcher, Format('%d:Trans', [I]),
            wbsDarkSlate, I, btnTransSlotClick);
          btnTransSlot[I].OnMouseDown := btnTransSlotMouseDown;
          btnTransSlot[I].Font.Size := 7;

          btnCenterOvl[I] := MakeDynBtn(pnlCenterSwitcher, IntToStr(I),
            wbsDarkSlate, I, btnCenterOvlClick);
          btnCenterOvl[I].Font.Size := 7;
        end;
        AtualizarCaptionsSlotsTransicao;

        tbTBar.Visible := False;
        pbTBarVertical := TPaintBox.Create(Self);
        pbTBarVertical.Parent := pnlTBarBox;
        pbTBarVertical.OnPaint := pbTBarVerticalPaint;
        pbTBarVertical.OnMouseDown := pbTBarVerticalMouseDown;
        pbTBarVertical.OnMouseMove := pbTBarVerticalMouseMove;
        pbTBarVertical.OnMouseUp := pbTBarVerticalMouseUp;
        pbTBarVertical.Cursor := crSizeNS;

        { Barra de Categorias dos Cards (All, Video, Imagem, Cam/Cap, GT/NDI, + Add, Config Input) }
        pnlCategoryBar := TWebPanel.Create(Self);
        pnlCategoryBar.Parent := pnlCardsDeck;
        pnlCategoryBar.Align := alTop;
        pnlCategoryBar.Height := 30;
        pnlCategoryBar.BevelOuter := bvNone;
        pnlCategoryBar.PanelRole := wprPlain;
        pnlCategoryBar.Color := RGB(15, 23, 42);
        btnCatAll := MakeDynBtn(pnlCategoryBar, 'All', wbsPrimary, 0, btnCatFiltroClick);
        btnCatVideo := MakeDynBtn(pnlCategoryBar, 'Video', wbsDarkSlate, 1, btnCatFiltroClick);
        btnCatImagem := MakeDynBtn(pnlCategoryBar, 'Imagem', wbsDarkSlate, 2, btnCatFiltroClick);
        btnCatCap := MakeDynBtn(pnlCategoryBar, 'Cam / Cap', wbsDarkSlate, 3, btnCatFiltroClick);
        btnCatGtNdi := MakeDynBtn(pnlCategoryBar, 'GT / NDI', wbsDarkSlate, 4, btnCatFiltroClick);
        edtBuscaCards := TWebEdit.Create(Self);
        edtBuscaCards.Parent := pnlCategoryBar;
        edtBuscaCards.Color := RGB(11, 15, 25);
        edtBuscaCards.Font.Color := RGB(241, 245, 249);
        edtBuscaCards.Font.Size := 8;
        edtBuscaCards.Placeholder := 'Buscar entrada (Ctrl+F)...';
        edtBuscaCards.OnChange := edtBuscaCardsChange;
        edtBuscaCards.OnKeyDown := edtBuscaCardsKeyDown;
        btnCardAddInput := MakeDynBtn(pnlCategoryBar, '+ Add Input', wbsSuccess, 0, btnCardAddInputClick);
        btnCardSettings := MakeDynBtn(pnlCategoryBar, 'Config Input', wbsSecondary, 0, btnCardSettingsClick);
        pbCards.OnMouseMove := pbCardsMouseMove;
        pbCards.OnMouseUp := pbCardsMouseUp;
        ConstruirMenuContextoCards;

        { Right-Docked Audio Mixer Pro (Master / Bus A / Bus B / Phones / Program) }
        pnlAudioDock := TWebPanel.Create(Self);
        pnlAudioDock.Parent := pnlCentral;
        pnlAudioDock.Align := alRight;
        pnlAudioDock.Width := EnsureRange(G_VMixCfg.AudioDockWidth, 210, 420);
        pnlAudioDock.BevelOuter := bvNone;
        pnlAudioDock.PanelRole := wprPlain;
        pnlAudioDock.Color := RGB(13, 18, 30);
        pnlAudioDock.DoubleBuffered := True;
        pnlAudioDock.Visible := G_VMixCfg.AudioDockVisible;

        pbAudioDock := TPaintBox.Create(Self);
        pbAudioDock.Parent := pnlAudioDock;
        pbAudioDock.Align := alClient;
        pbAudioDock.OnPaint := pbAudioDockPaint;
        pbAudioDock.OnMouseDown := pbAudioDockMouseDown;
        pbAudioDock.OnMouseMove := pbAudioDockMouseMove;
        pbAudioDock.OnMouseUp := pbAudioDockMouseUp;

        pbAudioMixer.OnMouseMove := pbAudioMixerMouseMove;
        pbAudioMixer.OnMouseUp := pbAudioMixerMouseUp;

        { Barra Mestre Inferior vMix 29 Pro (+ Add Input, Record, External, FullScr, Stream, Replay, PlayList, Overlay, PTZ, GT, MultiView, Audio, Clocks, Config) }
        pnlVmixBottomBar := TWebPanel.Create(Self);
        pnlVmixBottomBar.Parent := Self;
        pnlVmixBottomBar.Align := alBottom;
        pnlVmixBottomBar.Height := 36;
        pnlVmixBottomBar.BevelOuter := bvNone;
        pnlVmixBottomBar.PanelRole := wprPlain;
        pnlVmixBottomBar.Color := RGB(12, 18, 32);

        btnVmAddInput := MakeDynBtn(pnlVmixBottomBar, '+ Add Input', wbsSuccess, 0, btnCardAddInputClick);
        btnVmRecord := MakeDynBtn(pnlVmixBottomBar, 'Record', wbsDarkDanger, 0, btnVmRecordClick);
        btnVmExternal := MakeDynBtn(pnlVmixBottomBar, 'External', wbsDarkSlate, 0, btnVmExternalClick);
        btnVmFullScr := MakeDynBtn(pnlVmixBottomBar, 'FullScreen', wbsDarkSlate, 0, btnFullscreenTelaoClick);
        btnVmStream := MakeDynBtn(pnlVmixBottomBar, 'Stream', wbsDarkSlate, 0, btnStreamRecClick);
        btnVmReplay := MakeDynBtn(pnlVmixBottomBar, 'Replay', wbsAmber, 0, btnVmReplayClick);
        btnVmPlayList := MakeDynBtn(pnlVmixBottomBar, 'PlayList', wbsDarkSlate, 0, btnVmPlayListClick);
        btnVmOverlay := MakeDynBtn(pnlVmixBottomBar, 'Overlay', wbsDarkSlate, 0, btnVmOverlayClick);
        btnVmPtz := MakeDynBtn(pnlVmixBottomBar, 'PTZ/MIDI', wbsDarkSlate, 0, btnPtzWebMidiClick);
        btnVmGt := MakeDynBtn(pnlVmixBottomBar, 'GT Title', wbsDarkSlate, 0, btnTitulosGCClick);
        btnVmMultiView := MakeDynBtn(pnlVmixBottomBar, 'MultiView', wbsDarkSlate, 0, btnMultiViewClick);
        btnVmAudioDock := MakeDynBtn(pnlVmixBottomBar, 'Audio Mix', wbsPrimary, 0, btnVmAudioDockClick);
        btnVmClocks := MakeDynBtn(pnlVmixBottomBar, 'Clocks/Stats', wbsDarkSlate, 0, btnVmClocksClick);
        btnVmConfig := MakeDynBtn(pnlVmixBottomBar, 'Config Pro', wbsSecondary, 0, btnVmConfigClick);
        AtualizarBotoesBarraPro;

        { Barra Live Web Browser dentro do Monitor Program (visivel somente com Web Browser ativo) }
        if (pnlMonitorProgram <> nil) and (pnlWebBarProg = nil) then
        begin
          pnlWebBarProg := TWebPanel.Create(Self);
          pnlWebBarProg.Parent := pnlMonitorProgram;
          pnlWebBarProg.Align := alBottom;
          pnlWebBarProg.Height := 28;
          pnlWebBarProg.BevelOuter := bvNone;
          pnlWebBarProg.PanelRole := wprPlain;
          pnlWebBarProg.Color := RGB(15, 23, 42);
          pnlWebBarProg.Visible := False;
          if pnlFooterProgram <> nil then
            pnlWebBarProg.Top := pnlFooterProgram.Top - 1;

          btnWebBack := TWebButton.Create(Self);
          btnWebBack.Parent := pnlWebBarProg;
          btnWebBack.SetBounds(4, 2, 26, 24);
          btnWebBack.Caption := '<';
          btnWebBack.ButtonStyle := wbsDarkSlate;
          btnWebBack.OnClick := btnWebBackClick;

          btnWebFwd := TWebButton.Create(Self);
          btnWebFwd.Parent := pnlWebBarProg;
          btnWebFwd.SetBounds(32, 2, 26, 24);
          btnWebFwd.Caption := '>';
          btnWebFwd.ButtonStyle := wbsDarkSlate;
          btnWebFwd.OnClick := btnWebFwdClick;

          btnWebReload := TWebButton.Create(Self);
          btnWebReload.Parent := pnlWebBarProg;
          btnWebReload.SetBounds(60, 2, 30, 24);
          btnWebReload.Caption := 'R';
          btnWebReload.ButtonStyle := wbsDarkSlate;
          btnWebReload.OnClick := btnWebReloadClick;

          edtWebUrlBar := TWebEdit.Create(Self);
          edtWebUrlBar.Parent := pnlWebBarProg;
          edtWebUrlBar.SetBounds(94, 2, 160, 24);
          edtWebUrlBar.Anchors := [akLeft, akTop, akRight];
          edtWebUrlBar.Color := RGB(15, 23, 42);
          edtWebUrlBar.Font.Color := RGB(241, 245, 249);
          edtWebUrlBar.Font.Size := 8;
          edtWebUrlBar.OnKeyPress := edtWebUrlBarKeyPress;

          btnWebGo := TWebButton.Create(Self);
          btnWebGo.Parent := pnlWebBarProg;
          btnWebGo.SetBounds(258, 2, 28, 24);
          btnWebGo.Anchors := [akTop, akRight];
          btnWebGo.Caption := 'Ir';
          btnWebGo.ButtonStyle := wbsPrimary;
          btnWebGo.OnClick := btnWebGoClick;

          btnWebMouse := TWebButton.Create(Self);
          btnWebMouse.Parent := pnlWebBarProg;
          btnWebMouse.SetBounds(290, 2, 54, 24);
          btnWebMouse.Anchors := [akTop, akRight];
          btnWebMouse.Caption := 'Mouse';
          btnWebMouse.Font.Size := 7;
          btnWebMouse.ButtonStyle := wbsSuccess;
          btnWebMouse.OnClick := btnWebMouseClick;

          btnWebKb := TWebButton.Create(Self);
          btnWebKb.Parent := pnlWebBarProg;
          btnWebKb.SetBounds(346, 2, 42, 24);
          btnWebKb.Anchors := [akTop, akRight];
          btnWebKb.Caption := 'Kb';
          btnWebKb.Font.Size := 7;
          btnWebKb.ButtonStyle := wbsDarkSlate;
          btnWebKb.OnClick := btnWebKbClick;

          btnWebZoomOut := TWebButton.Create(Self);
          btnWebZoomOut.Parent := pnlWebBarProg;
          btnWebZoomOut.SetBounds(390, 2, 18, 24);
          btnWebZoomOut.Anchors := [akTop, akRight];
          btnWebZoomOut.Caption := '-';
          btnWebZoomOut.ButtonStyle := wbsDarkSlate;
          btnWebZoomOut.OnClick := btnWebZoomOutClick;

          btnWebZoomIn := TWebButton.Create(Self);
          btnWebZoomIn.Parent := pnlWebBarProg;
          btnWebZoomIn.SetBounds(410, 2, 18, 24);
          btnWebZoomIn.Anchors := [akTop, akRight];
          btnWebZoomIn.Caption := '+';
          btnWebZoomIn.ButtonStyle := wbsDarkSlate;
          btnWebZoomIn.OnClick := btnWebZoomInClick;

          btnWebPopout := TWebButton.Create(Self);
          btnWebPopout.Parent := pnlWebBarProg;
          btnWebPopout.SetBounds(360, 2, 54, 24);
          btnWebPopout.Anchors := [akTop, akRight];
          btnWebPopout.Caption := 'Ampliar';
          btnWebPopout.Font.Size := 7;
          btnWebPopout.ButtonStyle := wbsSecondary;
          btnWebPopout.OnClick := btnWebPopoutClick;
        end;

        { Barra Live Web Browser dentro do Monitor Preview (cue/controle antes de jogar ao ar) }
        if (pnlMonitorPreview <> nil) and (pnlWebBarPrev = nil) then
        begin
          FWebPreviewMuted := True;
          pnlWebBarPrev := TWebPanel.Create(Self);
          pnlWebBarPrev.Parent := pnlMonitorPreview;
          pnlWebBarPrev.Align := alBottom;
          pnlWebBarPrev.Height := 28;
          pnlWebBarPrev.BevelOuter := bvNone;
          pnlWebBarPrev.PanelRole := wprPlain;
          pnlWebBarPrev.Color := RGB(15, 23, 42);
          pnlWebBarPrev.Visible := False;
          if pnlFooterPreview <> nil then
            pnlWebBarPrev.Top := pnlFooterPreview.Top - 1;

          btnPrevWebBack := TWebButton.Create(Self);
          btnPrevWebBack.Parent := pnlWebBarPrev;
          btnPrevWebBack.SetBounds(4, 2, 22, 24);
          btnPrevWebBack.Caption := '<';
          btnPrevWebBack.ButtonStyle := wbsDarkSlate;
          btnPrevWebBack.OnClick := btnPrevWebBackClick;

          btnPrevWebFwd := TWebButton.Create(Self);
          btnPrevWebFwd.Parent := pnlWebBarPrev;
          btnPrevWebFwd.SetBounds(28, 2, 22, 24);
          btnPrevWebFwd.Caption := '>';
          btnPrevWebFwd.ButtonStyle := wbsDarkSlate;
          btnPrevWebFwd.OnClick := btnPrevWebFwdClick;

          btnPrevWebReload := TWebButton.Create(Self);
          btnPrevWebReload.Parent := pnlWebBarPrev;
          btnPrevWebReload.SetBounds(52, 2, 24, 24);
          btnPrevWebReload.Caption := 'R';
          btnPrevWebReload.ButtonStyle := wbsDarkSlate;
          btnPrevWebReload.OnClick := btnPrevWebReloadClick;

          edtPrevWebUrl := TWebEdit.Create(Self);
          edtPrevWebUrl.Parent := pnlWebBarPrev;
          edtPrevWebUrl.SetBounds(80, 2, 110, 24);
          edtPrevWebUrl.Color := RGB(15, 23, 42);
          edtPrevWebUrl.Font.Color := RGB(241, 245, 249);
          edtPrevWebUrl.Font.Size := 8;
          edtPrevWebUrl.OnKeyPress := edtPrevWebUrlKeyPress;

          btnPrevWebGo := TWebButton.Create(Self);
          btnPrevWebGo.Parent := pnlWebBarPrev;
          btnPrevWebGo.SetBounds(194, 2, 24, 24);
          btnPrevWebGo.Caption := 'Ir';
          btnPrevWebGo.ButtonStyle := wbsPrimary;
          btnPrevWebGo.OnClick := btnPrevWebGoClick;

          btnPrevWebMouse := TWebButton.Create(Self);
          btnPrevWebMouse.Parent := pnlWebBarPrev;
          btnPrevWebMouse.SetBounds(220, 2, 54, 24);
          btnPrevWebMouse.Caption := 'Mouse:ON';
          btnPrevWebMouse.Font.Size := 7;
          btnPrevWebMouse.ButtonStyle := wbsSuccess;
          btnPrevWebMouse.OnClick := btnPrevWebMouseClick;

          btnPrevWebKb := TWebButton.Create(Self);
          btnPrevWebKb.Parent := pnlWebBarPrev;
          btnPrevWebKb.SetBounds(276, 2, 42, 24);
          btnPrevWebKb.Caption := 'Kb:OFF';
          btnPrevWebKb.Font.Size := 7;
          btnPrevWebKb.ButtonStyle := wbsDarkSlate;
          btnPrevWebKb.OnClick := btnPrevWebKbClick;

          btnPrevWebAudio := TWebButton.Create(Self);
          btnPrevWebAudio.Parent := pnlWebBarPrev;
          btnPrevWebAudio.SetBounds(320, 2, 48, 24);
          btnPrevWebAudio.Caption := 'Mudo';
          btnPrevWebAudio.Font.Size := 7;
          btnPrevWebAudio.ButtonStyle := wbsDarkSlate;
          btnPrevWebAudio.OnClick := btnPrevWebAudioClick;

          btnPrevWebPopout := TWebButton.Create(Self);
          btnPrevWebPopout.Parent := pnlWebBarPrev;
          btnPrevWebPopout.SetBounds(370, 2, 52, 24);
          btnPrevWebPopout.Caption := 'Ampliar';
          btnPrevWebPopout.Font.Size := 7;
          btnPrevWebPopout.ButtonStyle := wbsSecondary;
          btnPrevWebPopout.OnClick := btnPrevWebPopoutClick;
        end;

        if (pnlTop <> nil) and (FBtnAddAgenda = nil) then
        begin
          FBtnAddAgenda := TWebButton.Create(Self);
          FBtnAddAgenda.Parent := pnlTop;
          FBtnAddAgenda.Top := btnFullscreenTelao.Top;
          FBtnAddAgenda.Height := btnFullscreenTelao.Height;
          FBtnAddAgenda.Width := 92;
          FBtnAddAgenda.Anchors := [akTop, akLeft];
          FBtnAddAgenda.ButtonStyle := wbsGhostBlue;
          FBtnAddAgenda.Caption := '+ Agenda';
          FBtnAddAgenda.OnClick := btnAddAgendaClick;
        end;

        if pnlProgramVideo <> nil then
          pnlProgramVideo.OnResize := pnlProgramVideoResize;
        if FormExibicao <> nil then
          FormExibicao.OnWebBrowserStateChanged := OnFormExibicaoWebState;
      finally
        EnableAlign;
      end;
      Realign;
      if pnlCentral <> nil then pnlCentral.Realign;
      if pnlCardsDeck <> nil then pnlCardsDeck.Realign;
    end;

    cboPlayer.Items.Clear;
    cboPlayer.Items.Add('Media Foundation GPU (DXVA2)');
    cboPlayer.Items.Add('DirectShow EVR (Nativo GPU)');
    cboPlayer.Items.Add('Auto Hybrid GPU (MF + EVR)');
    cboPlayer.ItemIndex := 0;
    cboPlayer.OnChange := cboPlayerChange;

    CarregarMonitores;

    AudioMixerEngine.Inicializar;
    AudioMixerEngine.CarregarBusesDoBanco;
    AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
      G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);
    AtualizarTextoDuckingStatus;

    ProjectionManager.RegisterStudioHandler(OnExecutarAcaoRemotaOuAtalho);
    if FormExibicao <> nil then
      FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
    TargetHwnd := 0;
    if (Application <> nil) and (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
      TargetHwnd := Application.MainForm.Handle
    else if HandleAllocated then
      TargetHwnd := Handle;
    if (TargetHwnd <> 0) and G_VMixCfg.WebCtrlEnabled and
       (Trim(G_VMixCfg.WebCtrlPinHash) <> '') and (not WebControllerServer.Running) then
    begin
      if Assigned(WebControllerServer.OnAction) then
        PublicarSnapshotWeb;
    end;

    if (dmDados <> nil) and (not dmDados.qrMaterias.Active) then
      dmDados.qrMaterias.Open;

    if dmDados <> nil then
    begin
      dmDados.qrMaterias.AfterScroll := DataSetAfterScroll;
      grdMaterias.DataSource := dmDados.dsMaterias;
    end;

    SincronizarCacheMaterias;
    SetViewMode(dvmCards);
    DesenharCardMonitor(imgProgram, 'EM ESPERA (STANDBY)', '', True, True);
    PreaquecerStingerAsync(G_VMixCfg.StingerPath);
  finally
    FCarregando := False;
  end;

  AjustarLayoutMonitores;
  if Showing then
    AtualizarPreviewItem
  else
    FPreviewPendenteLoad := True;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.FormCreate(Sender: TObject);
begin
  OnDestroy := FormDestroy;
  InicializarEstudioVMix;
end;

procedure TFormMaterias.FormDestroy(Sender: TObject);
begin
  FecharWebBrowserPreview;
  PararPlayerPreview;
  PararEspelhoProgramLocal;
end;

procedure TFormMaterias.FormShow(Sender: TObject);
begin
  if not FInicializado then
    InicializarEstudioVMix;

  Realign;
  AjustarLayoutMonitores;
  RequisitarThumbsEDuracoesPendentes;
  if FPreviewPendenteLoad and (not FPreviewVideoAberto) then
    AtualizarPreviewItem;
  InvalidarDeckAtivo;

  if HandleAllocated then
    PostMessage(Handle, WM_MATERIA_POST_SHOW, 0, 0);
end;

procedure TFormMaterias.WMMateriaPostShow(var Msg: TMessage);
begin
  if (csDestroying in ComponentState) or (not Visible) or (not Showing) then
    Exit;

  Realign;
  AjustarLayoutMonitores;
  if FPreviewPendenteLoad and (not FPreviewVideoAberto) then
    AtualizarPreviewItem;
  InvalidarDeckAtivo;
  if HandleAllocated then
    RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_ALLCHILDREN or RDW_UPDATENOW);
end;

procedure TFormMaterias.FormResize(Sender: TObject);
begin
  AjustarLayoutMonitores;
end;

procedure TFormMaterias.InvalidarDeckAtivo;
begin
  if FCarregando then Exit;
  case FViewMode of
    dvmCards:    if pbCards <> nil then pbCards.Invalidate;
    dvmPlaylist: if pbPlaylist <> nil then pbPlaylist.Invalidate;
    dvmMixer:    if pbAudioMixer <> nil then pbAudioMixer.Invalidate;
    dvmGrade:    if grdMaterias <> nil then grdMaterias.Invalidate;
  end;
end;

procedure TFormMaterias.AjustarLayoutMonitores;
var
  DeckW, DeckH, MonW, CenterW, Margin: Integer;
  DisponivelH, IdealDeckH: Integer;
begin
  if FEmAjusteLayout or (csDestroying in ComponentState) then
    Exit;
  if (pnlStudioDeck = nil) or (pnlMonitorPreview = nil) or
     (pnlCenterSwitcher = nil) or (pnlMonitorProgram = nil) then
    Exit;
  if (ClientWidth < 100) or (ClientHeight < 100) then
    Exit;

  FEmAjusteLayout := True;
  try
  { 0. Definir alturas/larguras dos containers estruturais e realinhar antes de medir ClientWidth }
  pnlTop.Height := 44;
  pnlBotoes.Height := 42;

  DisponivelH := ClientHeight - pnlTop.Height - pnlBotoes.Height;
  if pnlStudioTools <> nil then Dec(DisponivelH, pnlStudioTools.Height);
  if pnlVmixBottomBar <> nil then Dec(DisponivelH, pnlVmixBottomBar.Height);

  if DisponivelH < 240 then
    IdealDeckH := 170
  else
  begin
    IdealDeckH := Round(DisponivelH * 0.50);
    if IdealDeckH < 220 then IdealDeckH := 220;
    if IdealDeckH > 344 then IdealDeckH := 344;
    if DisponivelH - IdealDeckH < 130 then
      IdealDeckH := DisponivelH - 130;
  end;
  if IdealDeckH < 170 then IdealDeckH := 170;
  pnlStudioDeck.Height := IdealDeckH;

  if pnlStudioTools <> nil then
    pnlStudioTools.Top := pnlBotoes.Top + pnlBotoes.Height;

  if pnlAudioDock <> nil then
  begin
    pnlAudioDock.Visible := G_VMixCfg.AudioDockVisible;
    pnlAudioDock.Width := EnsureRange(G_VMixCfg.AudioDockWidth, 210, 420);
  end;

  Realign;
  if pnlCentral <> nil then pnlCentral.Realign;
  if pnlCardsDeck <> nil then pnlCardsDeck.Realign;

  { 1. Ajuste responsivo do cabecalho superior (pnlTop) }
  if (pnlTop <> nil) and (btnFecharExibicao <> nil) and (btnFullscreenTelao <> nil) then
  begin
    btnFecharExibicao.Anchors := [akTop, akLeft];
    btnFullscreenTelao.Anchors := [akTop, akLeft];

    if pnlTop.ClientWidth < 1120 then
    begin
      btnFecharExibicao.Width := 110;
      btnFecharExibicao.Caption := 'Fechar [Esc]';
      btnFullscreenTelao.Width := 120;
      btnFullscreenTelao.Caption := 'Fullscreen';
    end
    else
    begin
      btnFecharExibicao.Width := 122;
      btnFecharExibicao.Caption := 'Fechar Tel'#227'o [Esc]';
      btnFullscreenTelao.Width := 136;
      btnFullscreenTelao.Caption := 'Fullscreen Tel'#227'o';
    end;

    btnFecharExibicao.Left := pnlTop.ClientWidth - 12 - btnFecharExibicao.Width;
    btnFullscreenTelao.Left := btnFecharExibicao.Left - 8 - btnFullscreenTelao.Width;

    if FBtnAddAgenda <> nil then
    begin
      FBtnAddAgenda.Top := btnFullscreenTelao.Top;
      FBtnAddAgenda.Height := btnFullscreenTelao.Height;
      FBtnAddAgenda.Width := 92;
      FBtnAddAgenda.Left := btnFullscreenTelao.Left - 8 - FBtnAddAgenda.Width;
    end;

    if (cboMonitores <> nil) and (cboPlayer <> nil) and (lblPlayer <> nil) then
    begin
      if pnlTop.ClientWidth < 1120 then
      begin
        cboMonitores.Width := 150;
        lblPlayer.Left := cboMonitores.Left + cboMonitores.Width + 8;
        cboPlayer.Left := lblPlayer.Left + lblPlayer.Width + 6;
        cboPlayer.Width := 145;
      end
      else
      begin
        cboMonitores.Width := 200;
        lblPlayer.Left := cboMonitores.Left + cboMonitores.Width + 12;
        cboPlayer.Left := lblPlayer.Left + lblPlayer.Width + 8;
        cboPlayer.Width := 185;
      end;
    end;
  end;

  { 2. Ajuste dos monitores no deck central }
  DeckW := pnlStudioDeck.ClientWidth;
  DeckH := pnlStudioDeck.ClientHeight;
  Margin := 10;
  CenterW := 166;

  MonW := (DeckW - (Margin * 2) - CenterW - 16) div 2;
  if MonW < 180 then MonW := 180;

  pnlMonitorPreview.SetBounds(Margin, 4, MonW, DeckH - 8);
  pnlCenterSwitcher.SetBounds(Margin + MonW + 8, 4, CenterW, DeckH - 8);
  pnlMonitorProgram.SetBounds(Margin + MonW + 8 + CenterW + 8, 4, MonW, DeckH - 8);
  pnlMonitorPreview.Realign;
  pnlMonitorProgram.Realign;

  if lblPreviewTag <> nil then
    lblPreviewTag.Left := MonW - 76;
  if lblLiveBadge <> nil then
    lblLiveBadge.Left := MonW - 92;

  { Rodape do Preview: [ In | Out ] | Limpar | +1f | 1.00x + Timeline }
  if (btnRatePrev <> nil) and (btnStepPrev <> nil) and (btnClearInOutPrev <> nil) and
     (btnMarkOutPrev <> nil) and (btnMarkInPrev <> nil) then
  begin
    btnRatePrev.SetBounds(MonW - 56, 3, 48, 20);
    btnStepPrev.SetBounds(btnRatePrev.Left - 38, 3, 36, 20);
    btnClearInOutPrev.SetBounds(btnStepPrev.Left - 46, 3, 44, 20);
    btnMarkOutPrev.SetBounds(btnClearInOutPrev.Left - 44, 3, 42, 20);
    btnMarkInPrev.SetBounds(btnMarkOutPrev.Left - 42, 3, 40, 20);
    lblInfoItem.Width := Max(60, btnMarkInPrev.Left - lblInfoItem.Left - 6);
  end;
  if lblTimePreview <> nil then
    lblTimePreview.Width := MonW - 16;
  if pbScrubPreview <> nil then
    pbScrubPreview.Width := MonW - 16;
  if tbVolPreview <> nil then
    tbVolPreview.Width := Max(80, MonW - tbVolPreview.Left - 10);

  { Rodape do Program: +1f | 1.00x + Timeline }
  if (btnRateProg <> nil) and (btnStepProg <> nil) then
  begin
    btnRateProg.SetBounds(MonW - 58, 3, 50, 20);
    btnStepProg.SetBounds(btnRateProg.Left - 40, 3, 38, 20);
    lblInfoProgram.Width := Max(60, btnStepProg.Left - lblInfoProgram.Left - 6);
  end;
  if lblTimeProgram <> nil then
    lblTimeProgram.Width := MonW - 16;
  if pbScrubProgram <> nil then
    pbScrubProgram.Width := MonW - 16;
  if tbVolumeVideo <> nil then
    tbVolumeVideo.Width := Max(60, MonW - tbVolumeVideo.Left - 10);

  { Ajuste interno do Switcher Central estilo vMix 29 Pro }
  begin
    { Linha superior: Cut / Quick Play + Take / Efeito }
    btnCut.SetBounds(4, 3, 76, 22);
    btnExibir.SetBounds(84, 3, CenterW - 88, 22);
    btnFade.SetBounds(4, 27, 76, 22);
    if btnTransStyle <> nil then btnTransStyle.SetBounds(84, 27, CenterW - 88, 22);

    { Coluna esquerda: 4 Transicoes Programaveis + Duracoes + FTB }
    for Margin := 1 to 4 do
      if btnTransSlot[Margin] <> nil then
      begin
        if G_VMixCfg.ShowTBar then
          btnTransSlot[Margin].SetBounds(4, 53 + (Margin - 1) * 23, 84, 21)
        else
          btnTransSlot[Margin].SetBounds(4, 53 + (Margin - 1) * 23, CenterW - 8, 21);
      end;

    lblFadeMs.Visible := False;
    lblFtbMs.Visible := False;
    if G_VMixCfg.ShowTBar then
    begin
      edtFadeMs.SetBounds(4, 147, 40, 19);
      edtFtbMs.SetBounds(47, 147, 41, 19);
      btnPararLateral.SetBounds(4, 169, 84, 22);
      pnlTBarBox.Visible := True;
      pnlTBarBox.SetBounds(92, 53, CenterW - 96, 138);
      lblTBarTitulo.SetBounds(2, pnlTBarBox.ClientHeight - 16, pnlTBarBox.ClientWidth - 4, 14);
      if pbTBarVertical <> nil then
        pbTBarVertical.SetBounds(2, 2, pnlTBarBox.ClientWidth - 4, Max(40, pnlTBarBox.ClientHeight - 18));
    end
    else
    begin
      pnlTBarBox.Visible := False;
      edtFadeMs.SetBounds(4, 147, 74, 19);
      edtFtbMs.SetBounds(84, 147, CenterW - 88, 19);
      btnPararLateral.SetBounds(4, 169, CenterW - 8, 22);
    end;

    chkFadeAudio.SetBounds(6, 194, (CenterW - 12) div 2, 15);
    chkLoopVideo.SetBounds(6 + (CenterW - 12) div 2, 194, (CenterW - 12) div 2, 15);
    if chkAutoNext <> nil then chkAutoNext.SetBounds(6, 211, CenterW - 12, 15);

    { Linha Overlay Master [1] [2] [3] [4] }
    MonW := (CenterW - 16) div 4;
    for Margin := 1 to 4 do
      if btnCenterOvl[Margin] <> nil then
        btnCenterOvl[Margin].SetBounds(4 + (Margin - 1) * (MonW + 3), 230, MonW, 20);

    pnlTimecodeBox.SetBounds(4, Max(254, DeckH - 46), CenterW - 8, 36);
  end;

  { 4. Ajuste da barra de abas e botoes (pnlBotoes) }
  if (pnlBotoes <> nil) and (btnProjetarLateral <> nil) then
  begin
    btnProjetarLateral.Anchors := [akTop, akLeft];
    if pnlBotoes.ClientWidth < 1120 then
    begin
      btnAbaInputs.SetBounds(8, 6, 118, 30);
      if btnAbaPlaylist <> nil then btnAbaPlaylist.SetBounds(130, 6, 110, 30);
      btnAbaMixer.SetBounds(244, 6, 112, 30);
      btnAbaGrade.SetBounds(360, 6, 112, 30);
      btnAddImagem.SetBounds(478, 6, 88, 30);
      btnAddVideo.SetBounds(570, 6, 84, 30);
      btnRemover.SetBounds(658, 6, 78, 30);
      btnLimparTodos.SetBounds(740, 6, 64, 30);
      btnProjetarLateral.Width := 148;
      btnProjetarLateral.Caption := 'Enviar Tel'#227'o [Enter]';
    end
    else
    begin
      btnAbaInputs.SetBounds(12, 6, 142, 30);
      if btnAbaPlaylist <> nil then btnAbaPlaylist.SetBounds(160, 6, 134, 30);
      btnAbaMixer.SetBounds(300, 6, 132, 30);
      btnAbaGrade.SetBounds(438, 6, 132, 30);
      btnAddImagem.SetBounds(580, 6, 104, 30);
      btnAddVideo.SetBounds(690, 6, 100, 30);
      btnRemover.SetBounds(796, 6, 88, 30);
      btnLimparTodos.SetBounds(890, 6, 72, 30);
      btnProjetarLateral.Width := 200;
      btnProjetarLateral.Caption := 'Enviar para Tel'#227'o [Enter]';
    end;
    btnProjetarLateral.Left := pnlBotoes.ClientWidth - 12 - btnProjetarLateral.Width;
  end;

  { 5. Ajuste da barra Studio Pro (pnlStudioTools) }
  if (pnlStudioTools <> nil) and (btnNovaCaptura <> nil) then
  begin
    if pnlStudioTools.ClientWidth < 1260 then
    begin
      btnNovaCaptura.SetBounds(6, 5, 76, 26);
      btnTitulosGC.SetBounds(85, 5, 72, 26);
      btnMultiView.SetBounds(160, 5, 70, 26);
      btnPresetsCulto.SetBounds(233, 5, 84, 26);
      btnStreamRec.SetBounds(320, 5, 82, 26);
      btnPtzWebMidi.SetBounds(405, 5, 98, 26);
      btnDuckingToggle.SetBounds(506, 5, 84, 26);
      if btnHealthCheck <> nil then btnHealthCheck.SetBounds(593, 5, 76, 26);
      if btnSafeLock <> nil then btnSafeLock.SetBounds(672, 5, 76, 26);
      if btnAtemDsk <> nil then btnAtemDsk.SetBounds(751, 5, 84, 26);
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.SetBounds(842, 9, Max(80, pnlStudioTools.ClientWidth - 850), 18);
    end
    else
    begin
      btnNovaCaptura.SetBounds(10, 5, 88, 26);
      btnTitulosGC.SetBounds(102, 5, 84, 26);
      btnMultiView.SetBounds(190, 5, 82, 26);
      btnPresetsCulto.SetBounds(276, 5, 100, 26);
      btnStreamRec.SetBounds(380, 5, 96, 26);
      btnPtzWebMidi.SetBounds(480, 5, 116, 26);
      btnDuckingToggle.SetBounds(600, 5, 98, 26);
      if btnHealthCheck <> nil then btnHealthCheck.SetBounds(702, 5, 86, 26);
      if btnSafeLock <> nil then btnSafeLock.SetBounds(792, 5, 88, 26);
      if btnAtemDsk <> nil then btnAtemDsk.SetBounds(884, 5, 96, 26);
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.SetBounds(988, 9, Max(100, pnlStudioTools.ClientWidth - 998), 18);
    end;
  end;

  { 6. Barra de Categorias dos Cards + Busca Rapida (pnlCategoryBar) }
  if (pnlCategoryBar <> nil) and (btnCatAll <> nil) then
  begin
    btnCatAll.SetBounds(8, 3, 52, 24);
    btnCatVideo.SetBounds(64, 3, 60, 24);
    btnCatImagem.SetBounds(128, 3, 64, 24);
    btnCatCap.SetBounds(196, 3, 74, 24);
    btnCatGtNdi.SetBounds(274, 3, 70, 24);
    if btnCardAddInput <> nil then
      btnCardAddInput.SetBounds(Max(560, pnlCategoryBar.ClientWidth - 104), 3, 96, 24);
    if btnCardSettings <> nil then
      btnCardSettings.SetBounds(Max(458, btnCardAddInput.Left - 100), 3, 96, 24);
    if edtBuscaCards <> nil then
      edtBuscaCards.SetBounds(350, 3, Max(96, Min(260, btnCardSettings.Left - 358)), 24);
  end;

  { 7. Barra Mestre Inferior vMix 29 Pro (pnlVmixBottomBar) }
  if (pnlVmixBottomBar <> nil) and (btnVmAddInput <> nil) then
  begin
    DeckW := Max(64, (pnlVmixBottomBar.ClientWidth - 28) div 14);
    btnVmAddInput.SetBounds(6, 5, DeckW - 3, 26);
    btnVmRecord.SetBounds(6 + DeckW * 1, 5, DeckW - 3, 26);
    btnVmExternal.SetBounds(6 + DeckW * 2, 5, DeckW - 3, 26);
    btnVmFullScr.SetBounds(6 + DeckW * 3, 5, DeckW - 3, 26);
    btnVmStream.SetBounds(6 + DeckW * 4, 5, DeckW - 3, 26);
    btnVmReplay.SetBounds(6 + DeckW * 5, 5, DeckW - 3, 26);
    btnVmPlayList.SetBounds(6 + DeckW * 6, 5, DeckW - 3, 26);
    btnVmOverlay.SetBounds(6 + DeckW * 7, 5, DeckW - 3, 26);
    btnVmPtz.SetBounds(6 + DeckW * 8, 5, DeckW - 3, 26);
    btnVmGt.SetBounds(6 + DeckW * 9, 5, DeckW - 3, 26);
    btnVmMultiView.SetBounds(6 + DeckW * 10, 5, DeckW - 3, 26);
    btnVmAudioDock.SetBounds(6 + DeckW * 11, 5, DeckW - 3, 26);
    btnVmClocks.SetBounds(6 + DeckW * 12, 5, DeckW - 3, 26);
    btnVmConfig.SetBounds(6 + DeckW * 13, 5, pnlVmixBottomBar.ClientWidth - (6 + DeckW * 13) - 6, 26);
  end;

  if (pnlWebBarProg <> nil) and pnlWebBarProg.Visible then
    AtualizarBarraWebBrowserProgram;
  if (pnlWebBarPrev <> nil) and pnlWebBarPrev.Visible then
    AtualizarBarraWebBrowserPreview;

  if pbTBarVertical <> nil then pbTBarVertical.Invalidate;
  if pbScrubPreview <> nil then pbScrubPreview.Invalidate;
  if pbScrubProgram <> nil then pbScrubProgram.Invalidate;
  if (pbAudioDock <> nil) and (pnlAudioDock <> nil) and pnlAudioDock.Visible then
    pbAudioDock.Invalidate;
  InvalidarDeckAtivo;
  finally
    FEmAjusteLayout := False;
  end;
end;

procedure TFormMaterias.pnlProgramVideoResize(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.RedimensionarWebBrowser;
end;

procedure TFormMaterias.OnFormExibicaoWebState(Sender: TObject);
begin
  AtualizarBarraWebBrowserProgram;
end;

procedure TFormMaterias.AtualizarBarraWebBrowserProgram;
var
  Ativo: Boolean;
  W, BtnRightX, UrlW: Integer;
begin
  if pnlWebBarProg = nil then Exit;
  Ativo := (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo;
  if pnlWebBarProg.Visible <> Ativo then
  begin
    pnlWebBarProg.Visible := Ativo;
    if (pnlFooterProgram <> nil) and Ativo then
      pnlWebBarProg.Top := pnlFooterProgram.Top - pnlWebBarProg.Height;
  end;
  if not Ativo then Exit;

  if btnWebBack <> nil then btnWebBack.Enabled := True;
  if btnWebFwd <> nil then btnWebFwd.Enabled := True;
  if (edtWebUrlBar <> nil) and (not edtWebUrlBar.Focused) then
    edtWebUrlBar.Text := FormExibicao.WebBrowserUrlAtual;
  if btnWebMouse <> nil then
  begin
    if FormExibicao.WebBrowserMouseAtivo then
    begin
      btnWebMouse.Caption := 'Mouse:ON';
      btnWebMouse.ButtonStyle := wbsSuccess;
    end
    else
    begin
      btnWebMouse.Caption := 'Mouse:OFF';
      btnWebMouse.ButtonStyle := wbsDarkSlate;
    end;
  end;
  if btnWebKb <> nil then
  begin
    if FormExibicao.WebBrowserTecladoAtivo then
    begin
      btnWebKb.Caption := 'Kb:ON';
      btnWebKb.ButtonStyle := wbsAmber;
    end
    else
    begin
      btnWebKb.Caption := 'Kb:OFF';
      btnWebKb.ButtonStyle := wbsDarkSlate;
    end;
  end;

  W := pnlWebBarProg.ClientWidth;
  if W > 260 then
  begin
    btnWebBack.SetBounds(4, 2, 22, 24);
    btnWebFwd.SetBounds(28, 2, 22, 24);
    btnWebReload.SetBounds(52, 2, 24, 24);
    if btnWebPopout <> nil then
    begin
      btnWebPopout.SetBounds(W - 56, 2, 52, 24);
      btnWebZoomIn.SetBounds(btnWebPopout.Left - 20, 2, 18, 24);
    end
    else
      btnWebZoomIn.SetBounds(W - 22, 2, 18, 24);
    btnWebZoomOut.SetBounds(btnWebZoomIn.Left - 20, 2, 18, 24);
    btnWebKb.SetBounds(btnWebZoomOut.Left - 46, 2, 44, 24);
    btnWebMouse.SetBounds(btnWebKb.Left - 62, 2, 60, 24);
    btnWebGo.SetBounds(btnWebMouse.Left - 26, 2, 24, 24);
    BtnRightX := btnWebGo.Left - 4;
    UrlW := Max(50, BtnRightX - 80);
    edtWebUrlBar.SetBounds(80, 2, UrlW, 24);
  end;
end;

procedure TFormMaterias.btnWebBackClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserVoltar;
end;

procedure TFormMaterias.btnWebFwdClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserAvancar;
end;

procedure TFormMaterias.btnWebReloadClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserRecarregar;
end;

procedure TFormMaterias.btnWebGoClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo and (edtWebUrlBar <> nil) and
     (Trim(edtWebUrlBar.Text) <> '') then
  begin
    FormExibicao.NavegarWebBrowser(edtWebUrlBar.Text);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.edtWebUrlBarKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnWebGoClick(Sender);
  end;
end;

procedure TFormMaterias.btnWebMouseClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.WebBrowserDefinirMouse(not FormExibicao.WebBrowserMouseAtivo);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.btnWebKbClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.WebBrowserDefinirTeclado(not FormExibicao.WebBrowserTecladoAtivo);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.btnWebZoomOutClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.WebBrowserDefinirZoom(FormExibicao.WebBrowserZoomAtual - 10);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.btnWebZoomInClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.WebBrowserDefinirZoom(FormExibicao.WebBrowserZoomAtual + 10);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.btnWebPopoutClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.AbrirPopoutWebBrowser('PROGRAM: ' + FTituloProgramAtivo);
    AtualizarBarraWebBrowserProgram;
  end;
end;

procedure TFormMaterias.FecharWebBrowserPreview;
begin
  FWebPreviewIdMateria := 0;
  if FWebBrowserPreview <> nil then
  begin
    FWebBrowserPreview.CloseBrowser;
    FreeAndNil(FWebBrowserPreview);
  end;
  AtualizarBarraWebBrowserPreview;
end;

procedure TFormMaterias.pnlPreviewVideoResize(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
    FWebBrowserPreview.UpdateBounds;
end;

procedure TFormMaterias.OnPreviewWebState(Sender: TObject);
begin
  AtualizarBarraWebBrowserPreview;
end;

procedure TFormMaterias.AtualizarBarraWebBrowserPreview;
var
  Ativo: Boolean;
  W, BtnRightX, UrlW: Integer;
begin
  if pnlWebBarPrev = nil then Exit;
  Ativo := (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active;
  if pnlWebBarPrev.Visible <> Ativo then
  begin
    pnlWebBarPrev.Visible := Ativo;
    if (pnlFooterPreview <> nil) and Ativo then
      pnlWebBarPrev.Top := pnlFooterPreview.Top - pnlWebBarPrev.Height;
  end;
  if not Ativo then Exit;

  if (edtPrevWebUrl <> nil) and (not edtPrevWebUrl.Focused) then
    edtPrevWebUrl.Text := FWebBrowserPreview.CurrentUrl;
  if btnPrevWebMouse <> nil then
  begin
    if FWebBrowserPreview.MouseEnabled then
    begin
      btnPrevWebMouse.Caption := 'Mouse:ON';
      btnPrevWebMouse.ButtonStyle := wbsSuccess;
    end
    else
    begin
      btnPrevWebMouse.Caption := 'Mouse:OFF';
      btnPrevWebMouse.ButtonStyle := wbsDarkSlate;
    end;
  end;
  if btnPrevWebKb <> nil then
  begin
    if FWebBrowserPreview.KeyboardEnabled then
    begin
      btnPrevWebKb.Caption := 'Kb:ON';
      btnPrevWebKb.ButtonStyle := wbsAmber;
    end
    else
    begin
      btnPrevWebKb.Caption := 'Kb:OFF';
      btnPrevWebKb.ButtonStyle := wbsDarkSlate;
    end;
  end;
  if btnPrevWebAudio <> nil then
  begin
    if FWebBrowserPreview.Muted then
    begin
      btnPrevWebAudio.Caption := 'Mudo';
      btnPrevWebAudio.ButtonStyle := wbsDarkSlate;
    end
    else
    begin
      btnPrevWebAudio.Caption := 'Som';
      btnPrevWebAudio.ButtonStyle := wbsSuccess;
    end;
  end;

  W := pnlWebBarPrev.ClientWidth;
  if W > 260 then
  begin
    btnPrevWebBack.SetBounds(4, 2, 22, 24);
    btnPrevWebFwd.SetBounds(28, 2, 22, 24);
    btnPrevWebReload.SetBounds(52, 2, 24, 24);
    btnPrevWebPopout.SetBounds(W - 56, 2, 52, 24);
    btnPrevWebAudio.SetBounds(btnPrevWebPopout.Left - 46, 2, 44, 24);
    btnPrevWebKb.SetBounds(btnPrevWebAudio.Left - 46, 2, 44, 24);
    btnPrevWebMouse.SetBounds(btnPrevWebKb.Left - 62, 2, 60, 24);
    btnPrevWebGo.SetBounds(btnPrevWebMouse.Left - 26, 2, 24, 24);
    BtnRightX := btnPrevWebGo.Left - 4;
    UrlW := Max(50, BtnRightX - 80);
    edtPrevWebUrl.SetBounds(80, 2, UrlW, 24);
  end;
end;

procedure TFormMaterias.btnPrevWebBackClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
    FWebBrowserPreview.GoBack;
end;

procedure TFormMaterias.btnPrevWebFwdClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
    FWebBrowserPreview.GoForward;
end;

procedure TFormMaterias.btnPrevWebReloadClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
    FWebBrowserPreview.Reload;
end;

procedure TFormMaterias.btnPrevWebGoClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active and
     (edtPrevWebUrl <> nil) and (Trim(edtPrevWebUrl.Text) <> '') then
  begin
    FWebBrowserPreview.Navigate(edtPrevWebUrl.Text);
    AtualizarBarraWebBrowserPreview;
  end;
end;

procedure TFormMaterias.edtPrevWebUrlKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnPrevWebGoClick(Sender);
  end;
end;

procedure TFormMaterias.btnPrevWebMouseClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
  begin
    FWebBrowserPreview.SetMouseEnabled(not FWebBrowserPreview.MouseEnabled);
    AtualizarBarraWebBrowserPreview;
  end;
end;

procedure TFormMaterias.btnPrevWebKbClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
  begin
    FWebBrowserPreview.SetKeyboardEnabled(not FWebBrowserPreview.KeyboardEnabled);
    AtualizarBarraWebBrowserPreview;
  end;
end;

procedure TFormMaterias.btnPrevWebAudioClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
  begin
    FWebPreviewMuted := not FWebBrowserPreview.Muted;
    FWebBrowserPreview.SetMuted(FWebPreviewMuted);
    AtualizarBarraWebBrowserPreview;
  end;
end;

procedure TFormMaterias.btnPrevWebPopoutClick(Sender: TObject);
begin
  if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
  begin
    AbrirJanelaInterativaWebBrowser(FWebBrowserPreview, 'PREVIEW: ' + FTituloPreviewAtivo);
    AtualizarBarraWebBrowserPreview;
  end;
end;

procedure TFormMaterias.CarregarMonitores;
var
  I: Integer;
  Descricao, PrimarioStr: string;
begin
  cboMonitores.Items.Clear;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[I].Primary then
      PrimarioStr := '(Principal)'
    else
      PrimarioStr := '(Secund'#225'rio / Tel'#227'o)';

    Descricao := Format('Monitor %d: %d x %d  %s',
      [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height, PrimarioStr]);
    cboMonitores.Items.Add(Descricao);
  end;

  if (udmDados.G_MonitorPadrao >= 0) and (udmDados.G_MonitorPadrao < Screen.MonitorCount) then
    cboMonitores.ItemIndex := udmDados.G_MonitorPadrao
  else if Screen.MonitorCount > 1 then
    cboMonitores.ItemIndex := 1
  else
    cboMonitores.ItemIndex := 0;
end;

procedure TFormMaterias.btnAtualizarMonitoresClick(Sender: TObject);
begin
  CarregarMonitores;
end;

procedure TFormMaterias.cboMonitoresChange(Sender: TObject);
begin
  ProjectionManager.DefinirMonitorProgram(cboMonitores.ItemIndex,
    ProjectionManager.EstaNoArComo(poMateria, Self));
end;

procedure TFormMaterias.DataSetAfterScroll(IB_Dataset: TIB_Dataset);
begin
  if not FCarregando then
    AtualizarPreviewItem;
end;

procedure TFormMaterias.DesenharCardMonitor(AImage: TImage;
  const Titulo, Caminho: string; ArquivoValido, ModoProgram: Boolean);
var
  Bmp: TBitmap;
  W, H, Cx, Cy: Integer;
  R: TRect;
  AccentCol: TColor;
  TagStr: string;
  Pts: array[0..2] of TPoint;
  ThumbBmp: TBitmap;
begin
  W := AImage.Width;
  H := AImage.Height;
  if (W <= 0) or (H <= 0) then Exit;

  Bmp := TBitmap.Create;
  try
    Bmp.Width := W;
    Bmp.Height := H;

    Bmp.Canvas.Brush.Color := RGB(10, 15, 28);
    Bmp.Canvas.FillRect(Rect(0, 0, W, H));

    Bmp.Canvas.Pen.Color := RGB(24, 34, 54);
    Bmp.Canvas.MoveTo(0, H div 2);
    Bmp.Canvas.LineTo(W, H div 2);
    Bmp.Canvas.MoveTo(W div 2, 0);
    Bmp.Canvas.LineTo(W div 2, H);

    Cx := W div 2;
    Cy := (H div 2) - 22;

    if Caminho = '' then
    begin
      Bmp.Canvas.Brush.Style := bsClear;
      Bmp.Canvas.Font.Name := 'Inter';
      Bmp.Canvas.Font.Size := 11;
      Bmp.Canvas.Font.Color := RGB(100, 116, 139);
      Bmp.Canvas.Font.Style := [fsBold];
      R := Rect(16, (H div 2) - 12, W - 16, (H div 2) + 20);
      DrawText(Bmp.Canvas.Handle, PChar(Titulo), -1, R, DT_CENTER or DT_SINGLELINE);
    end
    else if ArquivoValido then
    begin
      if ModoProgram then
        AccentCol := RGB(16, 185, 129)
      else
        AccentCol := RGB(245, 158, 11);

      if (Pos('NDI://', UpperCase(Caminho)) = 1) or (Pos('OMT://', UpperCase(Caminho)) = 1) then
      begin
        DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 54, Cy - 20, Cx + 54, Cy + 20),
          10, AccentCol, clNone, 0);
        Bmp.Canvas.Brush.Style := bsClear;
        Bmp.Canvas.Font.Name := 'Inter';
        Bmp.Canvas.Font.Size := 11;
        Bmp.Canvas.Font.Color := clWhite;
        Bmp.Canvas.Font.Style := [fsBold];
        R := Rect(Cx - 54, Cy - 20, Cx + 54, Cy + 20);
        DrawText(Bmp.Canvas.Handle, 'NDI / OMT', 9, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 9;
        if NdiOmtBridge.SidecarExecutavelDisponivel then
        begin
          Bmp.Canvas.Font.Color := AccentCol;
          TagStr := 'FONTE DE REDE NDI/OMT (' + NdiOmtBridge.ObterStatusBadge + ')';
        end
        else
        begin
          Bmp.Canvas.Font.Color := RGB(251, 191, 36);
          TagStr := 'BRIDGE AUSENTE (LetrasNdiBridge.exe)';
        end;
        R := Rect(10, Cy + 30, W - 10, Cy + 50);
        DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 8;
        Bmp.Canvas.Font.Color := RGB(203, 213, 225);
        Bmp.Canvas.Font.Style := [];
        R := Rect(14, Cy + 52, W - 14, H - 8);
        DrawText(Bmp.Canvas.Handle, PChar(Caminho), -1, R, DT_CENTER or DT_WORDBREAK);
        ThumbBmp := nil;
      end
      else if IsWebBrowserSpec(Caminho) then
      begin
        DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 68, Cy - 20, Cx + 68, Cy + 20),
          10, RGB(14, 116, 144), RGB(56, 189, 248), 1);
        Bmp.Canvas.Brush.Style := bsClear;
        Bmp.Canvas.Font.Name := 'Inter';
        Bmp.Canvas.Font.Size := 11;
        Bmp.Canvas.Font.Color := clWhite;
        Bmp.Canvas.Font.Style := [fsBold];
        R := Rect(Cx - 68, Cy - 20, Cx + 68, Cy + 20);
        DrawText(Bmp.Canvas.Handle, 'WEB BROWSER', 11, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 9;
        if ModoProgram then
        begin
          Bmp.Canvas.Font.Color := AccentCol;
          TagStr := 'CHROMIUM WEBVIEW2 AO VIVO NO TEL'#195'O';
        end
        else
        begin
          Bmp.Canvas.Font.Color := RGB(56, 189, 248);
          TagStr := 'CHROMIUM WEBVIEW2 (PRONTO PARA PROJETAR)';
        end;
        R := Rect(10, Cy + 30, W - 10, Cy + 50);
        DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 8;
        Bmp.Canvas.Font.Color := RGB(203, 213, 225);
        Bmp.Canvas.Font.Style := [];
        R := Rect(14, Cy + 52, W - 14, H - 8);
        DrawText(Bmp.Canvas.Handle, PChar(ExtractWebBrowserUrl(Caminho)), -1, R, DT_CENTER or DT_WORDBREAK);
        ThumbBmp := nil;
      end
      else
        ThumbBmp := ObterThumbCache(Caminho, '');
      if (Pos('NDI://', UpperCase(Caminho)) = 1) or (Pos('OMT://', UpperCase(Caminho)) = 1) or
         IsWebBrowserSpec(Caminho) then
      begin
        // Diagnostico NDI/OMT/WebBrowser ja renderizado acima
      end
      else if ThumbBmp <> nil then
      begin
        DesenharBitmapProporcional(Bmp.Canvas, Rect(0, 0, W, H), ThumbBmp);

        if (not ModoProgram) and (FTipoPreviewAtivo = 'VIDEO') then
        begin
          DrawSmoothRoundRect(Bmp.Canvas, Rect(12, H - 32, W - 12, H - 6),
            6, RGB(15, 23, 42), AccentCol, 1);
          Bmp.Canvas.Brush.Style := bsClear;
          Bmp.Canvas.Font.Name := 'Inter';
          Bmp.Canvas.Font.Size := 8;
          Bmp.Canvas.Font.Color := clWhite;
          Bmp.Canvas.Font.Style := [fsBold];
          R := Rect(20, H - 30, W - 20, H - 8);
          TagStr := #149' GPU PRONTA (CLIQUE EM "> PLAY" PARA REPRODUZIR NO PREVIEW)';
          DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
        end;
      end
      else
      begin
        DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 28, Cy - 24, Cx + 28, Cy + 24),
          12, AccentCol, clNone, 0);

        Bmp.Canvas.Brush.Color := clWhite;
        Bmp.Canvas.Pen.Color := clWhite;
        Pts[0] := Point(Cx - 8, Cy - 11);
        Pts[1] := Point(Cx - 8, Cy + 11);
        Pts[2] := Point(Cx + 12, Cy);
        Bmp.Canvas.Polygon(Pts);

        Bmp.Canvas.Brush.Style := bsClear;
        Bmp.Canvas.Font.Name := 'Inter';
        Bmp.Canvas.Font.Size := 10;
        Bmp.Canvas.Font.Color := AccentCol;
        Bmp.Canvas.Font.Style := [fsBold];
        R := Rect(12, Cy + 34, W - 12, Cy + 54);
        if ModoProgram then
          TagStr := 'GPU ATIVA NO TEL'#195'O (' + UpperCase(ExtractFileExt(Caminho)) + ')'
        else
          TagStr := 'PRONTO NO PREVIEW GPU (' + UpperCase(ExtractFileExt(Caminho)) + ')';
        DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 9;
        Bmp.Canvas.Font.Color := RGB(226, 232, 240);
        Bmp.Canvas.Font.Style := [];
        R := Rect(16, Cy + 58, W - 16, H - 10);
        DrawText(Bmp.Canvas.Handle, PChar(ExtractFileName(Caminho)), -1, R, DT_CENTER or DT_WORDBREAK);
      end;
    end
    else
    begin
      DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 24, Cy - 22, Cx + 24, Cy + 22),
        10, RGB(220, 38, 38), clNone, 0);
      Bmp.Canvas.Brush.Style := bsClear;
      Bmp.Canvas.Font.Name := 'Inter';
      Bmp.Canvas.Font.Size := 16;
      Bmp.Canvas.Font.Color := clWhite;
      Bmp.Canvas.Font.Style := [fsBold];
      R := Rect(Cx - 24, Cy - 22, Cx + 24, Cy + 22);
      DrawText(Bmp.Canvas.Handle, '!', 1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      Bmp.Canvas.Font.Size := 9;
      Bmp.Canvas.Font.Color := RGB(248, 113, 113);
      R := Rect(12, Cy + 30, W - 12, H - 10);
      DrawText(Bmp.Canvas.Handle, 'ARQUIVO INDISPON'#205'VEL / NA NUVEM', -1, R, DT_CENTER or DT_SINGLELINE);
    end;

    AImage.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormMaterias.AtualizarPreviewItem;
var
  Tipo, Caminho, Titulo, MsgErro, LocalPath: string;
  Valido, SameWebPreview: Boolean;
  DurShell, IdxCache, VelPct, NetPct, CurId: Integer;
  NetSt: TNetCacheState;
  BrowserCfg: TInputBrowserCfg;
begin
  SameWebPreview := False;
  if (dmDados <> nil) and dmDados.qrMaterias.Active and (not dmDados.qrMaterias.IsEmpty) then
  begin
    Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
    CurId := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
    SameWebPreview := IsWebBrowserSpec(Caminho) and (FWebBrowserPreview <> nil) and
                      FWebBrowserPreview.Active and (FWebPreviewIdMateria > 0) and
                      (FWebPreviewIdMateria = CurId);
  end;

  if not SameWebPreview then
    FecharWebBrowserPreview;
  PararPlayerPreview;

  if (dmDados = nil) or (not dmDados.qrMaterias.Active) or dmDados.qrMaterias.IsEmpty then
  begin
    FIdPreviewAtivo := 0;
    FRecNoPreviewAtivo := 0;
    FTipoPreviewAtivo := '';
    FCaminhoPreviewAtivo := '';
    FTituloPreviewAtivo := '';
    lblHeaderPreview.Caption := 'PREVIEW '#149' (Vazio)';
    lblPreviewTag.Caption := 'SEM SINAL';
    lblInfoItem.Caption := '(Nenhuma mat'#233'ria cadastrada)';
    lblTimePreview.Caption := '00:00:00 / 00:00:00 / 00:00:00';
    FPosSegPreview := 0;
    FDurSegPreview := 0;
    FMarkInPreview := 0;
    FMarkOutPreview := 0;
    FRatePreview := 1.0;
    FEstaTocandoPreview := False;
    DesenharCardMonitor(imgPreview, 'NENHUMA MAT'#201'RIA SELECIONADA', '', True, False);
    AtualizarBarraWebBrowserPreview;
    pbScrubPreview.Invalidate;
    InvalidarDeckAtivo;
    Exit;
  end;

  Tipo    := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
  Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
  Titulo  := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
  CurId   := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;

  FTipoPreviewAtivo := Tipo;
  FCaminhoPreviewAtivo := Caminho;
  FTituloPreviewAtivo := Titulo;
  FIdPreviewAtivo := CurId;
  FRecNoPreviewAtivo := dmDados.qrMaterias.RecNo;

  FMarkInPreview := 0;
  FMarkOutPreview := 0;
  VelPct := 100;
  IdxCache := ObterIndiceCachePorId(CurId);
  if IdxCache >= 0 then
  begin
    FMarkInPreview := FListaCache[IdxCache].MarkInSeg;
    FMarkOutPreview := FListaCache[IdxCache].MarkOutSeg;
    VelPct := FListaCache[IdxCache].VelocidadePct;
  end
  else
  begin
    if (dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil) and
       (not dmDados.qrMaterias.FieldByName('MARK_IN_SEG').IsNull) then
      FMarkInPreview := dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger;
    if (dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil) and
       (not dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').IsNull) then
      FMarkOutPreview := dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger;
    if (dmDados.qrMaterias.FindField('VELOCIDADE') <> nil) and
       (not dmDados.qrMaterias.FieldByName('VELOCIDADE').IsNull) and
       (dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger > 0) then
      VelPct := dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger;
  end;
  if VelPct <= 0 then VelPct := 100;
  FRatePreview := VelPct / 100.0;
  if btnRatePrev <> nil then
    btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);

  lblHeaderPreview.Caption := 'PREVIEW '#149' [' + Tipo + '] ' + Titulo;
  if IdxCache >= 0 then
    lblPreviewTag.Caption := 'INPUT ' + IntToStr(IdxCache + 1)
  else
    lblPreviewTag.Caption := 'INPUT #' + IntToStr(CurId);
  if IsWebBrowserSpec(Caminho) then
    lblInfoItem.Caption := Titulo + ' (' + ExtractWebBrowserUrl(Caminho) + ')'
  else
    lblInfoItem.Caption := Titulo + ' (' + ExtractFileName(Caminho) + ')';

  Valido := ValidarArquivoMidia(Caminho, MsgErro);

  if Tipo = 'IMAGEM' then
  begin
    FPreviewPendenteLoad := False;
    FPosSegPreview := 0;
    FDurSegPreview := 0;
    FEstaTocandoPreview := False;
    lblTimePreview.Caption := 'IMAGEM EST'#193'TICA';
    if Valido then
    begin
      if (IdxCache >= 0) and (FListaCache[IdxCache].ThumbBmp = nil) then
        SolicitarThumbAsync(FListaCache[IdxCache].ID, Caminho, 'IMAGEM', False);
      RenderizarImagemNoMonitor(imgPreview, Titulo, Caminho, False);
    end
    else
      DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);
  end
  else if (Tipo = 'VIDEO') or (Tipo = 'CAPTURA') or IsLiveSourceSpec(Caminho) then
  begin
    if IsLiveSourceSpec(Caminho) or (Tipo = 'CAPTURA') then
    begin
      FPreviewPendenteLoad := False;
      FDurSegPreview := 0;
      FPosSegPreview := 0;
      FEstaTocandoPreview := False;
      if IsWebBrowserSpec(Caminho) then
      begin
        lblTimePreview.Caption := 'WEB BROWSER (PREVIEW)';
        if not FSuprimirAutoLoadPreviewVideo then
        begin
          GarantirContainerPreview;
          imgPreview.Visible := False;
          FPnlPreviewVideo.Visible := True;
          FPnlPreviewVideo.BringToFront;
          if SameWebPreview then
            FWebBrowserPreview.UpdateBounds
          else
          begin
            if FWebBrowserPreview = nil then
            begin
              FWebBrowserPreview := TVMixWebBrowserHost.Create(Self);
              FWebBrowserPreview.OnStateChanged := OnPreviewWebState;
            end;
            BrowserCfg := LoadInputProProfile(CurId).Browser;
            BrowserCfg.MouseEnabled := True;
            if FWebBrowserPreview.AttachAndLoad(FPnlPreviewVideo, Caminho, BrowserCfg) then
            begin
              FWebPreviewMuted := True;
              FWebBrowserPreview.SetMuted(True);
              FWebPreviewIdMateria := CurId;
            end
            else
            begin
              FWebPreviewIdMateria := 0;
              FPnlPreviewVideo.Visible := False;
              imgPreview.Visible := True;
              DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
            end;
          end;
        end
        else
          DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
      end
      else
      begin
        lblTimePreview.Caption := 'CAPTURA AO VIVO';
        if SameText(Copy(Trim(Caminho), 1, 9), 'CAMERA://') then
        begin
          GarantirContainerPreview;
          imgPreview.Visible := False;
          FPnlPreviewVideo.Visible := True;
          FPnlPreviewVideo.BringToFront;
          if not FDSPlayerPreview.CarregarCameraDirectShow(Caminho, FPnlPreviewVideo.Handle) then
          begin
            FPnlPreviewVideo.Visible := False;
            imgPreview.Visible := True;
            DesenharCardMonitor(imgPreview, Titulo, Caminho, Valido, False);
          end;
        end
        else
          DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
      end;
    end
    else
    begin
      FDurSegPreview := 0;
      if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and
         (dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger > 0) then
        FDurSegPreview := dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger;

      if FDurSegPreview <= 0 then
      begin
        if IdxCache >= 0 then
          DurShell := ObterDuracaoCachePorID(FListaCache[IdxCache].ID, Caminho)
        else
          DurShell := ObterDuracaoCache(Caminho);
        if DurShell > 0 then
          FDurSegPreview := DurShell;
      end;

      if IdxCache >= 0 then
      begin
        if (FListaCache[IdxCache].ThumbBmp = nil) or (FDurSegPreview <= 0) then
          SolicitarThumbAsync(FListaCache[IdxCache].ID, Caminho, 'VIDEO', FDurSegPreview <= 0);
      end
      else if FDurSegPreview <= 0 then
        SolicitarThumbAsync(0, Caminho, 'VIDEO', True);

      if FMarkInPreview > 0 then
        FPosSegPreview := FMarkInPreview
      else
        FPosSegPreview := 0;

      FEstaTocandoPreview := False;
      lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);

      if Valido then
      begin
        if FSuprimirAutoLoadPreviewVideo then
        begin
          { Em Quick/Cut direto para Program: nao desperdicamos tempo abrindo Preview descartavel }
          if EhCaminhoRede(Caminho) and HandleAllocated then
            NetMediaCache.SolicitarPrefetch(Caminho, True, Handle, WM_MATERIA_NETCACHE_READY, False);
          DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
        end
        else if NetMediaCache.TentarObterLocalPronto(Caminho, LocalPath) then
        begin
          CarregarPreviewVideoPausado(LocalPath, FPosSegPreview);
          if not FPreviewVideoAberto then
            DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
        end
        else
        begin
          { Video de rede ainda nao sincronizado: copia em alta prioridade sem congelar a UI }
          if HandleAllocated then
            NetMediaCache.SolicitarPrefetch(Caminho, True, Handle, WM_MATERIA_NETCACHE_READY, False);
          if NetMediaCache.ObterProgresso(Caminho, NetSt, NetPct) and (NetPct > 0) then
            lblTimePreview.Caption := Format('SINCRONIZANDO REDE -> CACHE LOCAL (%d%%)', [NetPct])
          else
            lblTimePreview.Caption := 'SINCRONIZANDO REDE -> CACHE LOCAL...';
          DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
        end;
      end
      else
        DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);
    end;
  end
  else
  begin
    FPreviewPendenteLoad := False;
    DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);
  end;

  AtualizarBarraWebBrowserPreview;
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.ProjetarEntradaLiveNdiOmt(const ATitulo, ACaminho: string;
  AUsarTelao: Boolean);
var
  DiagBmp: TBitmap;
  RDiag: TRect;
begin
  FormExibicao.DesativarMultiViewTelao;
  pnlProgramVideo.Visible := False;
  imgProgram.Visible := True;
  DesenharCardMonitor(imgProgram, ATitulo, ACaminho, True, True);
  if NdiOmtBridge.SidecarExecutavelDisponivel and AUsarTelao then
  begin
    FormExibicao.ExibirCapturaLive(ACaminho);
    lblInfoProgram.Caption := 'AO VIVO NDI/OMT [TELAO]: ' + ATitulo;
  end
  else
  begin
    if AUsarTelao then
    begin
      DiagBmp := TBitmap.Create;
      try
        DiagBmp.PixelFormat := pf24bit;
        DiagBmp.Width := 1280;
        DiagBmp.Height := 720;
        DiagBmp.Canvas.Brush.Color := RGB(15, 23, 42);
        DiagBmp.Canvas.FillRect(Rect(0, 0, 1280, 720));
        DiagBmp.Canvas.Font.Name := 'Segoe UI';
        DiagBmp.Canvas.Font.Size := 28;
        DiagBmp.Canvas.Font.Style := [fsBold];
        DiagBmp.Canvas.Font.Color := RGB(251, 191, 36);
        DiagBmp.Canvas.Brush.Style := bsClear;
        RDiag := Rect(80, 260, 1200, 340);
        DrawText(DiagBmp.Canvas.Handle,
          PChar('NDI / OMT BRIDGE INDISPONIVEL (' + ACaminho + ')'), -1,
          RDiag, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        DiagBmp.Canvas.Font.Size := 16;
        DiagBmp.Canvas.Font.Style := [];
        DiagBmp.Canvas.Font.Color := RGB(226, 232, 240);
        RDiag := Rect(80, 350, 1200, 440);
        DrawText(DiagBmp.Canvas.Handle,
          'Coloque LetrasNdiBridge.exe na pasta do aplicativo para receber feeds NDI/OMT.', -1,
          RDiag, DT_CENTER or DT_WORDBREAK);
        FormExibicao.ExibirBitmap(DiagBmp, False);
      finally
        DiagBmp.Free;
      end;
    end;
    lblInfoProgram.Caption := 'NDI/OMT AGUARDANDO BRIDGE: ' + ATitulo;
  end;
  lblTimeProgram.Caption := NdiOmtBridge.ObterStatusBadge;
end;

procedure TFormMaterias.ExibirItemAtual;
var
  Tipo, Caminho, CaminhoLocal, Titulo, MsgErro, UrlLive: string;
  VolMat, StartSec, IdxCache, IdMatReg: Integer;
  UsarTelaoExterno: Boolean;
  BrowserCfg: TInputBrowserCfg;
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
  begin
    ShowMessage('Nenhuma mat'#233'ria selecionada para exibir.');
    Exit;
  end;

  Tipo    := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
  Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
  Titulo  := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
  IdMatReg := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;

  VolMat := 100;
  if dmDados.qrMaterias.FindField('VOLUME') <> nil then
  begin
    if not dmDados.qrMaterias.FieldByName('VOLUME').IsNull then
      VolMat := dmDados.qrMaterias.FieldByName('VOLUME').AsInteger;
  end;

  if not ValidarArquivoMidia(Caminho, MsgErro) then
  begin
    ShowMessage(MsgErro);
    Exit;
  end;

  CaminhoLocal := Caminho;
  if Tipo = 'IMAGEM' then
    PrepararMidiaLocalAntesDeProjetar(Caminho, Titulo, 450, CaminhoLocal)
  else if ((Tipo = 'VIDEO') or (Tipo = 'AUDIO')) and (not IsLiveSourceSpec(Caminho)) then
    PrepararMidiaLocalAntesDeProjetar(Caminho, Titulo, 250, CaminhoLocal);

  { Se havia outro input no Program, dispara eventual Trigger OnTransitionOut do input sainte }
  if (FIdProgramAtivo > 0) and (FIdProgramAtivo <> IdMatReg) then
    ExecutarAcaoTriggerFase(LoadInputProProfile(FIdProgramAtivo).Trigger, 1, FIdProgramAtivo);

  FIdProgramAtivo := IdMatReg;
  FRecNoProgramAtivo := dmDados.qrMaterias.RecNo;
  IdxCache := ObterIndiceCachePorId(IdMatReg);
  if IdxCache >= 0 then
  begin
    FMarkInProgram := FListaCache[IdxCache].MarkInSeg;
    FMarkOutProgram := FListaCache[IdxCache].MarkOutSeg;
    FRateProgram := FListaCache[IdxCache].VelocidadePct / 100.0;
  end
  else
  begin
    FMarkInProgram := FMarkInPreview;
    FMarkOutProgram := FMarkOutPreview;
    FRateProgram := FRatePreview;
  end;
  if FRateProgram <= 0 then FRateProgram := 1.0;
  if btnRateProg <> nil then
    btnRateProg.Caption := Format('%.2fx', [FRateProgram]);

  StartSec := Round(FPosSegPreview);
  if (StartSec <= 0) and (FMarkInProgram > 0) then
    StartSec := Round(FMarkInProgram);
  if (FMarkOutProgram > 0) and (StartSec >= FMarkOutProgram) then
  begin
    if FMarkInProgram > 0 then
      StartSec := Round(FMarkInProgram)
    else
      StartSec := 0;
  end;

  if FPreviewVideoAberto then
  begin
    PararPlayerPreview;
    if Tipo = 'IMAGEM' then
      RenderizarImagemNoMonitor(imgPreview, Titulo, Caminho, False)
    else
      DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
  end;

  PararEspelhoProgramLocal;

  ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);
  FormExibicao.OnWebBrowserStateChanged := OnFormExibicaoWebState;
  FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
  FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
  FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  FormExibicao.ConfigurarCorteInOut(FMarkInProgram, FMarkOutProgram);
  FormExibicao.DefinirVelocidade(FRateProgram);
  FormExibicao.ConfigurarModoControles('none');

  FTipoProgramAtivo := Tipo;
  FCaminhoProgramAtivo := Caminho;
  FTituloProgramAtivo := Titulo;
  lblHeaderProgram.Caption := 'PROGRAM (AO VIVO) '#149' [' + Tipo + '] ' + Titulo;

  if IdxCache >= 0 then
  begin
    AudioMixerEngine.ConfigurarMidiaAtual(BusDestinoParaMask(FListaCache[IdxCache].BusDestino),
      FListaCache[IdxCache].AfvAtivo, FListaCache[IdxCache].GanhoDb);
    AplicarPerfilEntradaNoProgram(FListaCache[IdxCache].ID, False);
  end
  else
  begin
    AudioMixerEngine.ConfigurarMidiaAtual(VMIX_BUS_BIT_MASTER, True, 0.0);
    AplicarPerfilEntradaNoProgram(0, False);
  end;

  UsarTelaoExterno := ((cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1)) or
                      ((FormExibicao <> nil) and FormExibicao.Visible);

  if Pos('GT://', UpperCase(Caminho)) = 1 then
  begin
    ProjectionManager.AlternarTituloOverlayGT(3,
      BuildGtPayloadFromCaminho(Titulo, Caminho), cboMonitores.ItemIndex);
    lblInfoProgram.Caption := 'GT TITLE ATIVO NO OVERLAY 3: ' + Titulo;
    lblTimeProgram.Caption := 'GT / CG AO VIVO';
    AtualizarBotoesBarraPro;
  end
  else if (Pos('NDI://', UpperCase(Caminho)) = 1) or (Pos('OMT://', UpperCase(Caminho)) = 1) then
    ProjetarEntradaLiveNdiOmt(Titulo, Caminho, UsarTelaoExterno)
  else if IsWebBrowserSpec(Caminho) then
  begin
    FormExibicao.DesativarMultiViewTelao;
    if IdxCache >= 0 then
      BrowserCfg := LoadInputProProfile(FListaCache[IdxCache].ID).Browser
    else
      BrowserCfg := DefaultInputProProfile(0).Browser;

    if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
    begin
      UrlLive := FWebBrowserPreview.CurrentUrl;
      if Trim(UrlLive) = '' then UrlLive := Caminho;
      FWebPreviewIdMateria := 0;
      if FPnlPreviewVideo <> nil then
        FPnlPreviewVideo.Visible := False;
      if imgPreview <> nil then
      begin
        imgPreview.Visible := True;
        DesenharCardMonitor(imgPreview, Titulo, UrlLive, True, False);
      end;
      if UsarTelaoExterno then
      begin
        pnlProgramVideo.Visible := False;
        imgProgram.Visible := True;
        DesenharCardMonitor(imgProgram, Titulo, UrlLive, True, True);
        FormExibicao.AdotarWebBrowserLive(FWebBrowserPreview, UrlLive, BrowserCfg);
        lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + Titulo;
      end
      else
      begin
        imgProgram.Visible := False;
        pnlProgramVideo.Visible := True;
        pnlProgramVideo.BringToFront;
        FormExibicao.AdotarWebBrowserEmPainel(FWebBrowserPreview, UrlLive, pnlProgramVideo, BrowserCfg);
        lblInfoProgram.Caption := 'AO VIVO WEB [PROGRAM]: ' + Titulo;
      end;
      AtualizarBarraWebBrowserPreview;
    end
    else
    begin
      if UsarTelaoExterno then
      begin
        pnlProgramVideo.Visible := False;
        imgProgram.Visible := True;
        DesenharCardMonitor(imgProgram, Titulo, Caminho, True, True);
        FormExibicao.ExibirWebBrowserLive(Caminho, BrowserCfg);
        lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + Titulo;
      end
      else
      begin
        imgProgram.Visible := False;
        pnlProgramVideo.Visible := True;
        pnlProgramVideo.BringToFront;
        FormExibicao.ExibirWebBrowserEmPainel(Caminho, pnlProgramVideo, BrowserCfg);
        lblInfoProgram.Caption := 'AO VIVO WEB [PROGRAM]: ' + Titulo;
      end;
    end;
    if FormExibicao = nil then Exit;
    FormExibicao.DefinirVolume(VolMat);
    tbVolumeVideo.Position := VolMat;
    lblTimeProgram.Caption := 'WEB BROWSER AO VIVO';
  end
  else if (Tipo = 'CAPTURA') or IsLiveSourceSpec(Caminho) then
  begin
    FormExibicao.DesativarMultiViewTelao;
    if UsarTelaoExterno then
    begin
      pnlProgramVideo.Visible := False;
      imgProgram.Visible := True;
      DesenharCardMonitor(imgProgram, Titulo, Caminho, True, True);
      FormExibicao.ExibirCapturaLive(Caminho);
      lblInfoProgram.Caption := 'AO VIVO CAPTURA [TELAO]: ' + Titulo;
    end
    else
    begin
      imgProgram.Visible := False;
      pnlProgramVideo.Visible := True;
      pnlProgramVideo.BringToFront;
      FormExibicao.ExibirCapturaEmPainel(Caminho, pnlProgramVideo);
      lblInfoProgram.Caption := 'AO VIVO CAPTURA [PROGRAM]: ' + Titulo;
    end;
    lblTimeProgram.Caption := 'CAPTURA AO VIVO';
  end
  else if Tipo = 'IMAGEM' then
  begin
    pnlProgramVideo.Visible := False;
    imgProgram.Visible := True;
    RenderizarImagemNoMonitor(imgProgram, Titulo, CaminhoLocal, True);
    if UsarTelaoExterno then
    begin
      FormExibicao.ExibirImagem(CaminhoLocal);
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O E PROGRAM: ' + Titulo;
    end
    else
      lblInfoProgram.Caption := 'AO VIVO NO PROGRAM: ' + Titulo;
    lblTimeProgram.Caption := 'IMAGEM NO AR';
  end
  else if (Tipo = 'VIDEO') or (Tipo = 'AUDIO') then
  begin
    imgProgram.Visible := False;
    pnlProgramVideo.Visible := True;
    pnlProgramVideo.BringToFront;

    if UsarTelaoExterno then
    begin
      FormExibicao.ExibirVideo(CaminhoLocal, StartSec);
      if (FormExibicao = nil) or Application.Terminated or (csDestroying in ComponentState) then
        Exit;
      if FormExibicao.VideoAberto then
        AgendarEspelhoProgramLocal(CaminhoLocal, StartSec);
    end
    else
    begin
      FormExibicao.ExibirVideoEmPainel(CaminhoLocal, pnlProgramVideo, StartSec);
      if (FormExibicao = nil) or Application.Terminated or (csDestroying in ComponentState) then
        Exit;
    end;

    if FormExibicao.VideoAberto then
    begin
      lblInfoProgram.Caption := 'AO VIVO GPU [' + FormExibicao.NomeEngineAtiva + ']: ' + Titulo;
      FormExibicao.DefinirVolume(VolMat);
      tbVolumeVideo.Position := VolMat;
      btnPlayPauseVideo.Caption := '|| Pausar';
    end
    else
    begin
      lblInfoProgram.Caption := 'FALHA AO ABRIR M'#205'DIA: ' + Titulo;
      btnPlayPauseVideo.Caption := '> Reproduzir';
    end;
  end
  else
    ShowMessage('Tipo de mat'#233'ria n'#227'o reconhecido: ' + Tipo);

  if IdMatReg <= 0 then
  begin
    if IdxCache >= 0 then
      IdMatReg := FListaCache[IdxCache].ID;
  end;
  RegistrarHistoricoCulto('MATERIA', 'PROJETOU_MATERIA', Titulo,
    'Tipo: ' + Tipo + ' | Arquivo: ' + ExtractFileName(Caminho),
    Caminho, IdMatReg, Caminho);

  AtualizarBarraWebBrowserProgram;
  pbScrubProgram.Invalidate;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnFullscreenTelaoClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  FormExibicao.OnWebBrowserStateChanged := OnFormExibicaoWebState;
  FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
  FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  FormExibicao.ConfigurarCorteInOut(FMarkInProgram, FMarkOutProgram);
  FormExibicao.DefinirVelocidade(FRateProgram);
  FormExibicao.ConfigurarModoControles('none');

  if FormExibicao.Visible then
  begin
    PararEspelhoProgramLocal;
    if FormExibicao.WebBrowserAtivo then
    begin
      imgProgram.Visible := False;
      pnlProgramVideo.Visible := True;
      pnlProgramVideo.BringToFront;
      FormExibicao.TransferirWebBrowserParaPainel(pnlProgramVideo);
      lblInfoProgram.Caption := 'AO VIVO WEB [PROGRAM]: ' + FTituloProgramAtivo;
    end
    else if FormExibicao.VideoAberto then
    begin
      imgProgram.Visible := False;
      pnlProgramVideo.Visible := True;
      FormExibicao.TransferirVideoParaPainel(pnlProgramVideo);
      lblInfoProgram.Caption := 'AO VIVO NO PROGRAM: [V'#205'DEO] ' + FTituloProgramAtivo;
    end
    else
    begin
      FormExibicao.Hide;
      if FTituloProgramAtivo <> '' then
        lblInfoProgram.Caption := 'AO VIVO NO PROGRAM: ' + FTituloProgramAtivo;
    end;
  end
  else
  begin
    ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);
    if FormExibicao.WebBrowserAtivo then
    begin
      pnlProgramVideo.Visible := False;
      imgProgram.Visible := True;
      DesenharCardMonitor(imgProgram, FTituloProgramAtivo, FCaminhoProgramAtivo, True, True);
      FormExibicao.TransferirWebBrowserParaTelao;
      lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + FTituloProgramAtivo;
    end
    else if (FTipoProgramAtivo = 'VIDEO') and FormExibicao.VideoAberto then
    begin
      FormExibicao.TransferirVideoParaTelao;
      AgendarEspelhoProgramLocal(NetMediaCache.ResolverCaminhoEfetivoRapido(FCaminhoProgramAtivo),
        Round(FormExibicao.ObterPosicaoSegundos));
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [V'#205'DEO] ' + FTituloProgramAtivo;
    end
    else if (FTipoProgramAtivo = 'IMAGEM') and (FCaminhoProgramAtivo <> '') then
    begin
      FormExibicao.ExibirImagem(FCaminhoProgramAtivo);
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [IMAGEM] ' + FTituloProgramAtivo;
    end
    else
    begin
      ExibirItemAtual;
      if not FormExibicao.Visible then
      begin
        if FormExibicao.WebBrowserAtivo then
        begin
          pnlProgramVideo.Visible := False;
          imgProgram.Visible := True;
          DesenharCardMonitor(imgProgram, FTituloProgramAtivo, FCaminhoProgramAtivo, True, True);
          FormExibicao.TransferirWebBrowserParaTelao;
          lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + FTituloProgramAtivo;
        end
        else if (FTipoProgramAtivo = 'VIDEO') and FormExibicao.VideoAberto then
        begin
          FormExibicao.TransferirVideoParaTelao;
          AgendarEspelhoProgramLocal(NetMediaCache.ResolverCaminhoEfetivoRapido(FCaminhoProgramAtivo),
            Round(FormExibicao.ObterPosicaoSegundos));
          lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [V'#205'DEO] ' + FTituloProgramAtivo;
        end
        else if (FTipoProgramAtivo = 'IMAGEM') and (FCaminhoProgramAtivo <> '') then
        begin
          FormExibicao.ExibirImagem(FCaminhoProgramAtivo);
          lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [IMAGEM] ' + FTituloProgramAtivo;
        end;
      end;
    end;
  end;
  AtualizarBarraWebBrowserProgram;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.OnProjectionEncerrada(Sender: TObject;
  ANovoDono: TProgramOwner);
begin
  PararEspelhoProgramLocal;
  FTipoProgramAtivo := '';
  FCaminhoProgramAtivo := '';
  FTituloProgramAtivo := '';
  FIdProgramAtivo := 0;
  FRecNoProgramAtivo := 0;
  FFTBAtivo := False;
  pnlProgramVideo.Visible := False;
  imgProgram.Visible := True;
  lblHeaderProgram.Caption := 'PROGRAM (AO VIVO) '#149' EM ESPERA';
  lblInfoProgram.Caption := 'Nenhum sinal ativo no Program / Tel'#227'o';
  lblTimeProgram.Caption := '00:00:00 / 00:00:00 / 00:00:00';
  DesenharCardMonitor(imgProgram, 'EM ESPERA (STANDBY)', '', True, True);
  if btnPararLateral <> nil then
  begin
    btnPararLateral.Caption := 'FTB [Blackout]';
    btnPararLateral.ButtonStyle := wbsSecondary;
  end;
  btnPlayPauseVideo.Caption := '> Reproduzir';
  AtualizarBarraWebBrowserProgram;
  pbScrubProgram.Invalidate;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnFecharExibicaoClick(Sender: TObject);
begin
  if ProjectionManager.EstaNoArComo(poMateria, Self) then
    ProjectionManager.PararProgram(False)
  else
  begin
    PararEspelhoProgramLocal;
    ProjectionManager.DesativarTodosOverlays;
    if ProjectionManager.ProgramOwner <> poNone then
      ProjectionManager.PararProgram(False);
    OnProjectionEncerrada(Self, poNone);
  end;
end;

{ ============================================================================
  SWITCHER CENTRAL: QUICK PLAY, CUT, FADE/WIPE GPU, T-BAR E FTB
  ============================================================================ }

procedure TFormMaterias.btnExibirClick(Sender: TObject);
begin
  btnFadeClick(Sender);
end;

procedure TFormMaterias.btnCutClick(Sender: TObject);
var
  LocalPath: string;
begin
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  FAudioFadeDualCrossfade := False;
  if FTBarCapturado and (FormExibicao <> nil) then
  begin
    FormExibicao.CancelarTransicaoTBar;
    FTBarCapturado := False;
    FTBarAtualizando := True;
    try
      tbTBar.Position := 0;
    finally
      FTBarAtualizando := False;
    end;
    lblTBarTitulo.Caption := 'T-BAR [0%]';
    if pbTBarVertical <> nil then pbTBarVertical.Invalidate;
  end;

  { NOVO: Se o item de Preview e um VIDEO em rede nao sincronizado, aguarda cache local antes de Cut }
  if (FTipoPreviewAtivo = 'VIDEO') and (FCaminhoPreviewAtivo <> '') and EhCaminhoRede(FCaminhoPreviewAtivo) then
  begin
    if not NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, LocalPath) then
    begin
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.Caption := 'Sincronizando video de rede... aguarde';
      FPendingNetTakeId := FIdPreviewAtivo;
      FPendingNetTakeCut := True;
      FPendingNetTakeStyle := vtsCut;
      FPendingNetTakeMs := 0;
      if HandleAllocated then
        NetMediaCache.SolicitarPrefetch(FCaminhoPreviewAtivo, True, Handle, WM_MATERIA_NETCACHE_READY, False);
      Exit; // WM_MATERIA_NETCACHE_READY disparara o Cut quando pronto
    end;
  end;

  ExibirItemAtual;
  if FIdProgramAtivo > 0 then
    AplicarPerfilEntradaNoProgram(FIdProgramAtivo, True);
end;

procedure TFormMaterias.IniciarFadeAudioAsync(AVolInicio, AVolAlvo, ADuracaoMs: Integer);
begin
  if FormExibicao = nil then Exit;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  FAudioFadeDualCrossfade := False;

  if ADuracaoMs <= 0 then
  begin
    FormExibicao.DefinirVolume(AVolAlvo);
    Exit;
  end;

  FAudioFadeInicioVol := AVolInicio;
  FAudioFadeAlvoVol := AVolAlvo;
  FAudioFadeOutInicioVol := 0;
  FAudioFadeDuracaoMs := ADuracaoMs;
  FAudioFadeInicioTick := GetTickCount;
  FAudioFadeAtivo := True;
  FormExibicao.DefinirVolume(AVolInicio);
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := True;
end;

procedure TFormMaterias.IniciarFadeAudioDualAsync(AVolOutInicio, AVolInInicio, AVolInAlvo,
  ADuracaoMs: Integer);
begin
  if FormExibicao = nil then Exit;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;

  if not FormExibicao.TemDeckSainteAtivo then
  begin
    IniciarFadeAudioAsync(AVolInInicio, AVolInAlvo, ADuracaoMs);
    Exit;
  end;

  if ADuracaoMs <= 0 then
  begin
    FormExibicao.DefinirVolumeTransicao(0, AVolInAlvo);
    Exit;
  end;

  FAudioFadeDualCrossfade := True;
  FAudioFadeOutInicioVol := EnsureRange(AVolOutInicio, 0, 100);
  FAudioFadeInicioVol := EnsureRange(AVolInInicio, 0, 100);
  FAudioFadeAlvoVol := EnsureRange(AVolInAlvo, 0, 100);
  FAudioFadeDuracaoMs := ADuracaoMs;
  FAudioFadeInicioTick := GetTickCount;
  FAudioFadeAtivo := True;
  FormExibicao.DefinirVolumeTransicao(FAudioFadeOutInicioVol, FAudioFadeInicioVol);
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := True;
end;

procedure TFormMaterias.OnTimerAudioFade(Sender: TObject);
var
  Elapsed: Cardinal;
  Frac: Double;
  VolAtual, VolOut, VolIn: Integer;
begin
  if (not FAudioFadeAtivo) or (FormExibicao = nil) or
     ((not FormExibicao.VideoAberto) and (not FormExibicao.TemDeckSainteAtivo)) then
  begin
    if FTmrAudioFade <> nil then
      FTmrAudioFade.Enabled := False;
    FAudioFadeAtivo := False;
    FAudioFadeDualCrossfade := False;
    Exit;
  end;

  Elapsed := GetTickCount - FAudioFadeInicioTick;
  if (FAudioFadeDuracaoMs <= 0) or (Integer(Elapsed) >= FAudioFadeDuracaoMs) then
  begin
    if FTmrAudioFade <> nil then
      FTmrAudioFade.Enabled := False;
    FAudioFadeAtivo := False;
    if FAudioFadeDualCrossfade then
    begin
      FAudioFadeDualCrossfade := False;
      FormExibicao.DefinirVolumeTransicao(0, FAudioFadeAlvoVol);
    end
    else
      FormExibicao.DefinirVolume(FAudioFadeAlvoVol);
    Exit;
  end;

  Frac := Elapsed / FAudioFadeDuracaoMs;
  if Frac < 0 then Frac := 0 else if Frac > 1 then Frac := 1;
  if FAudioFadeDualCrossfade then
  begin
    VolOut := Round(FAudioFadeOutInicioVol * (1.0 - Frac));
    VolIn := Round(FAudioFadeInicioVol + (FAudioFadeAlvoVol - FAudioFadeInicioVol) * Frac);
    FormExibicao.DefinirVolumeTransicao(VolOut, VolIn);
  end
  else
  begin
    VolAtual := Round(FAudioFadeInicioVol + (FAudioFadeAlvoVol - FAudioFadeInicioVol) * Frac);
    FormExibicao.DefinirVolume(VolAtual);
  end;
end;

function ExtrairCanalOverlayDeComando(const ACmd: string): Integer;
var
  I: Integer;
begin
  Result := 1;
  for I := Length(ACmd) downto 1 do
    if ACmd[I] in ['1'..'4'] then
    begin
      Result := Ord(ACmd[I]) - Ord('0');
      Exit;
    end;
end;

procedure TFormMaterias.OnTmrTriggerDelay(Sender: TObject);
begin
  if FTmrTriggerDelay <> nil then
    FTmrTriggerDelay.Enabled := False;
  if csDestroying in ComponentState then Exit;
  ExecutarAcaoTriggerFase(FPendingTrigger, FPendingTriggerPhase, FPendingTriggerSourceId);
end;

procedure TFormMaterias.AplicarPerfilEntradaNoProgram(AIdMateria: Integer;
  AExecutarTriggerIn: Boolean);
var
  Prof: TInputProProfile;
begin
  if AIdMateria <= 0 then
    Prof := DefaultInputProProfile(0)
  else
    Prof := LoadInputProProfile(AIdMateria);
  if FormExibicao <> nil then
    FormExibicao.AplicarInputProProfile(Prof);
  if FTmrTriggerDelay <> nil then
    FTmrTriggerDelay.Enabled := False;
  if AExecutarTriggerIn and TriggerActionIsActive(Prof.Trigger.OnTransitionIn) then
  begin
    if Prof.Trigger.DelayMs > 0 then
    begin
      FPendingTrigger := Prof.Trigger;
      FPendingTriggerPhase := 0;
      FPendingTriggerSourceId := AIdMateria;
      if FTmrTriggerDelay = nil then
      begin
        FTmrTriggerDelay := TTimer.Create(Self);
        FTmrTriggerDelay.OnTimer := OnTmrTriggerDelay;
      end;
      FTmrTriggerDelay.Interval := EnsureRange(Prof.Trigger.DelayMs, 50, 30000);
      FTmrTriggerDelay.Enabled := True;
    end
    else
      ExecutarAcaoTriggerFase(Prof.Trigger, 0, AIdMateria);
  end;
end;

procedure TFormMaterias.ExecutarAcaoTriggerFase(const ATrig: TInputTriggerRule;
  APhase: Integer; ASourceId: Integer);
var
  Cmd, Act: string;
  Ch, Idx, TargetId: Integer;
begin
  if FTriggerDepth >= 2 then Exit;
  case APhase of
    0: Cmd := UpperCase(Trim(ATrig.OnTransitionIn));
    1: Cmd := UpperCase(Trim(ATrig.OnTransitionOut));
    2: Cmd := UpperCase(Trim(ATrig.OnCompletion));
  else
    Cmd := '';
  end;
  if not TriggerActionIsActive(Cmd) then Exit;

  TargetId := ATrig.TargetInputId;
  if TargetId <= 0 then
    TargetId := ASourceId;

  Inc(FTriggerDepth);
  try
    Act := Cmd;
    if Act = 'OVERLAYOFFALL' then
    begin
      if FormExibicao <> nil then
        FormExibicao.DesativarTodosOverlays;
      AtualizarBotoesBarraPro;
      InvalidarDeckAtivo;
    end
    else if Pos('OVERLAYOFF', Act) = 1 then
    begin
      Ch := ExtrairCanalOverlayDeComando(Act);
      if FormExibicao <> nil then
        FormExibicao.DesativarOverlayCanal(Ch);
      AtualizarBotoesBarraPro;
      InvalidarDeckAtivo;
    end
    else if Pos('OVERLAY', Act) = 1 then
    begin
      Ch := ExtrairCanalOverlayDeComando(Act);
      if FormExibicao = nil then
        Application.CreateForm(TFormExibicao, FormExibicao);
      if ProjectionManager.ProgramOwner = poNone then
        FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
      Idx := ObterIndiceCachePorId(TargetId);
      if Idx < 0 then
        Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
      if Idx >= 0 then
      begin
        FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[Idx].ChromaAtivo,
          FListaCache[Idx].ChromaCor, FListaCache[Idx].ChromaTol);
        FormExibicao.AlternarOverlayCanal(Ch, FListaCache[Idx].Titulo,
          ResolverTipoOverlay(FListaCache[Idx]), FListaCache[Idx].Caminho, FListaCache[Idx].ID);
      end;
      AtualizarBotoesBarraPro;
      InvalidarDeckAtivo;
    end
    else if Act = 'AUDIOON' then
    begin
      Idx := ObterIndiceCachePorId(TargetId);
      if Idx >= 0 then
        FListaCache[Idx].AudioAtivo := True;
      if ((TargetId <= 0) or (FIdProgramAtivo = TargetId)) and (FormExibicao <> nil) and FormExibicao.EstaMudo then
        btnMudoVideoClick(Self);
      InvalidarDeckAtivo;
    end
    else if Act = 'AUDIOOFF' then
    begin
      Idx := ObterIndiceCachePorId(TargetId);
      if Idx >= 0 then
        FListaCache[Idx].AudioAtivo := False;
      if ((TargetId <= 0) or (FIdProgramAtivo = TargetId)) and (FormExibicao <> nil) and (not FormExibicao.EstaMudo) then
        btnMudoVideoClick(Self);
      InvalidarDeckAtivo;
    end
    else if (Act = 'FADETOINPUT') or (Act = 'FADE') or (Act = 'TRANSITION') then
    begin
      if (ATrig.TargetInputId > 0) and (ATrig.TargetInputId <> FIdPreviewAtivo) then
        SelecionarMateriaPorID(ATrig.TargetInputId, True);
      btnFadeClick(Self);
    end
    else if (Act = 'CUTTOINPUT') or (Act = 'CUT') then
    begin
      if (ATrig.TargetInputId > 0) and (ATrig.TargetInputId <> FIdPreviewAtivo) then
        SelecionarMateriaPorID(ATrig.TargetInputId, True);
      btnCutClick(Self);
    end
    else if (ATrig.TargetInputId > 0) and (Pos('SELECT', Act) > 0) then
      SelecionarMateriaPorID(ATrig.TargetInputId, True)
    else if (Pos('NEXT', Act) > 0) or (Act = 'PLAYNEXT') then
      AcionarAutoPlayProximoItem
    else if Act = 'FTB' then
      btnFTBClick(Self);
  finally
    Dec(FTriggerDepth);
  end;
end;

procedure TFormMaterias.AplicarVolumeEfetivoProgram(AIgnorarFadeAtivo: Boolean);
var
  Idx, BaseVol, EffVol, BusMask: Integer;
  MutedIn: Boolean;
  GainDb, EffFactor: Double;
  Prof: TInputProProfile;
begin
  if (FormExibicao = nil) or FFTBAtivo then Exit;
  if FAudioFadeAtivo and (not AIgnorarFadeAtivo) then Exit;

  Idx := ObterIndiceCachePorId(FIdProgramAtivo);
  if Idx >= 0 then
  begin
    BaseVol := EnsureRange(FListaCache[Idx].Volume, 0, 100);
    GainDb := FListaCache[Idx].GanhoDb;
    MutedIn := not FListaCache[Idx].AudioAtivo;
    BusMask := BusDestinoParaMask(FListaCache[Idx].BusDestino);
    Prof := LoadInputProProfile(FListaCache[Idx].ID);
  end
  else
  begin
    BaseVol := EnsureRange(tbVolumeVideo.Position, 0, 100);
    GainDb := 0.0;
    MutedIn := FormExibicao.EstaMudo;
    BusMask := VMIX_BUS_BIT_MASTER;
    Prof := DefaultInputProProfile(0);
  end;

  EffFactor := AudioMixerEngine.CalcularFatorAudioEfetivo(BaseVol, GainDb, MutedIn,
    BusMask, FLastAudioSnap.SoloActive, Prof.NoiseGateEnabled, Prof.NoiseGateDb,
    Prof.CompressorEnabled, Prof.CompressorRatio);
  EffVol := EnsureRange(Round(EffFactor * 100.0), 0, 100);
  FormExibicao.DefinirVolume(EffVol);
end;

procedure TFormMaterias.ExecutarTransicaoComEstilo(AStyle: TVMixTransitionStyle; ADurMs: Integer);
var
  FadeDuration, TargetVol, OldVol: Integer;
  TinhaCenaAtiva: Boolean;
  PreTipo, PreCam, PreTit, PreLocal: string;
  LocalPath: string;
begin
  FadeDuration := Max(80, ADurMs);

  { Garante midia de rede ja em SSD local ANTES de capturar a cena de saida,
    mantendo o video/imagem atual rodando fluido no telao durante o staging }
  if (dmDados <> nil) and dmDados.qrMaterias.Active and (not dmDados.qrMaterias.IsEmpty) then
  begin
    PreTipo := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
    PreCam  := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
    PreTit  := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
    if (PreCam <> '') and (not IsLiveSourceSpec(PreCam)) and EhCaminhoRede(PreCam) then
    begin
      if PreTipo = 'IMAGEM' then
        PrepararMidiaLocalAntesDeProjetar(PreCam, PreTit, 450, PreLocal)
      else if (PreTipo = 'VIDEO') or (PreTipo = 'AUDIO') then
        PrepararMidiaLocalAntesDeProjetar(PreCam, PreTit, 250, PreLocal);
    end;
  end;

  { NOVO: Se o item de Preview e um VIDEO em rede nao sincronizado, aguarda cache local antes de transicionar }
  if (FTipoPreviewAtivo = 'VIDEO') and (FCaminhoPreviewAtivo <> '') and EhCaminhoRede(FCaminhoPreviewAtivo) then
  begin
    if not NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, LocalPath) then
    begin
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.Caption := 'Sincronizando video de rede... aguarde';
      FPendingNetTakeId := FIdPreviewAtivo;
      FPendingNetTakeCut := False;
      FPendingNetTakeStyle := AStyle;
      FPendingNetTakeMs := FadeDuration;
      if HandleAllocated then
        NetMediaCache.SolicitarPrefetch(FCaminhoPreviewAtivo, True, Handle, WM_MATERIA_NETCACHE_READY, False);
      Exit; // WM_MATERIA_NETCACHE_READY disparara o take quando pronto
    end;
  end;

  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  FAudioFadeDualCrossfade := False;

  TinhaCenaAtiva := (FormExibicao <> nil) and
    ((FTituloProgramAtivo <> '') or
     ((not ((cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1))) and
       (pnlBoxProgram <> nil) and pnlBoxProgram.Visible and (AStyle <> vtsCut)));
  if (FormExibicao = nil) and (not ((cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1))) and
     (pnlBoxProgram <> nil) and pnlBoxProgram.Visible and (AStyle <> vtsCut) then
  begin
    if not EnsureFormExibicao then Exit;
    FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
    TinhaCenaAtiva := True;
  end
  else if FormExibicao <> nil then
    FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);

  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
    OldVol := tbVolumeVideo.Position
  else
    OldVol := 0;

  if TinhaCenaAtiva then
    FormExibicao.CapturarCenaParaTransicao;

  ExibirItemAtual;
  if Application.Terminated or (csDestroying in ComponentState) then
    Exit;
  if (pnlBoxProgram <> nil) and pnlBoxProgram.Visible then
    pnlBoxProgram.Update;

  if TinhaCenaAtiva and (FormExibicao <> nil) then
    FormExibicao.ExecutarTransicaoSuave(AStyle, FadeDuration);

  if chkFadeAudio.Checked and (FormExibicao <> nil) and
     (FormExibicao.VideoAberto or FormExibicao.TemDeckSainteAtivo) then
  begin
    if FormExibicao.VideoAberto then
      TargetVol := tbVolumeVideo.Position
    else
      TargetVol := 0;
    IniciarFadeAudioDualAsync(OldVol, 0, TargetVol, FadeDuration);
  end;

  if FIdProgramAtivo > 0 then
    AplicarPerfilEntradaNoProgram(FIdProgramAtivo, True);
end;

procedure TFormMaterias.btnFadeClick(Sender: TObject);
var
  FadeDuration: Integer;
begin
  FadeDuration := StrToIntDef(edtFadeMs.Text, 500);
  ExecutarTransicaoComEstilo(FTransitionStyle, FadeDuration);
end;

procedure TFormMaterias.btnFTBClick(Sender: TObject);
var
  FtbDuration: Integer;
begin
  FFTBAtivo := not FFTBAtivo;
  FtbDuration := StrToIntDef(edtFtbMs.Text, 800);

  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  if FFTBAtivo then
  begin
    btnPararLateral.Caption := 'FTB ATIVO';
    btnPararLateral.ButtonStyle := wbsDanger;

    if FormExibicao.VideoAberto then
    begin
      FFadeOldVol := tbVolumeVideo.Position;
      IniciarFadeAudioAsync(FFadeOldVol, 0, FtbDuration);
    end;
    ProjectionManager.DefinirFadeToBlack(True, FtbDuration);
  end
  else
  begin
    btnPararLateral.Caption := 'FTB [Blackout]';
    btnPararLateral.ButtonStyle := wbsSecondary;

    ProjectionManager.DefinirFadeToBlack(False, FtbDuration);
    if FormExibicao.VideoAberto and (FFadeOldVol > 0) then
      IniciarFadeAudioAsync(0, FFadeOldVol, FtbDuration);
  end;
end;

procedure TFormMaterias.tbTBarChange(Sender: TObject);
var
  PosPercent, VolOut, VolIn, VolMat, IdxCache: Integer;
  UsarTelaoExterno, TinhaProgramAntes: Boolean;
  StartPosPrev: Double;
  Tipo, Caminho, CaminhoLocal, Titulo, UrlLive: string;
  BrowserCfg: TInputBrowserCfg;
begin
  if FTBarAtualizando then Exit;
  PosPercent := tbTBar.Position;
  lblTBarTitulo.Caption := Format('T-BAR [%d%%]', [PosPercent]);

  if (PosPercent > 0) and (FormExibicao = nil) then
  begin
    Application.CreateForm(TFormExibicao, FormExibicao);
    FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
  end;

  if FormExibicao <> nil then
  begin
    if (PosPercent > 0) and (not FTBarCapturado) then
    begin
      TinhaProgramAntes := (FIdProgramAtivo > 0) or (FTituloProgramAtivo <> '');
      if TinhaProgramAntes and FormExibicao.VideoAberto then
        FTBarProgramVol := tbVolumeVideo.Position
      else
        FTBarProgramVol := 0;

      FTBarPreviewVol := 100;
      IdxCache := ObterIndiceCachePorId(FIdPreviewAtivo);
      if IdxCache < 0 then
        IdxCache := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
      if IdxCache >= 0 then
      begin
        if FListaCache[IdxCache].AudioAtivo and FListaCache[IdxCache].AfvAtivo then
          FTBarPreviewVol := EnsureRange(FListaCache[IdxCache].Volume, 0, 100)
        else
          FTBarPreviewVol := 0;
      end
      else if dmDados.qrMaterias.Active and (not dmDados.qrMaterias.IsEmpty) and
              (dmDados.qrMaterias.FindField('VOLUME') <> nil) and
              (not dmDados.qrMaterias.FieldByName('VOLUME').IsNull) then
        FTBarPreviewVol := EnsureRange(dmDados.qrMaterias.FieldByName('VOLUME').AsInteger, 0, 100);

      UsarTelaoExterno := ((cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1)) or
                          ((FormExibicao <> nil) and FormExibicao.Visible);
      FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);

      if UsarTelaoExterno and (FTipoPreviewAtivo <> '') and (FCaminhoPreviewAtivo <> '') and
         (IsLiveSourceSpec(FCaminhoPreviewAtivo) or ArquivoExisteFast(FCaminhoPreviewAtivo)) then
      begin
        if not FormExibicao.Visible then
        begin
          ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);
          FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
          { Preenche slot inicial preto para permitir transicao suave 0..100% mesmo partindo de Standby (INST-10) }
          if FMirrorBmp = nil then
            FMirrorBmp := TBitmap.Create;
          FMirrorBmp.PixelFormat := pf32bit;
          FMirrorBmp.Width := 320;
          FMirrorBmp.Height := 180;
          FMirrorBmp.Canvas.Brush.Color := clBlack;
          FMirrorBmp.Canvas.FillRect(Rect(0, 0, 320, 180));
          FormExibicao.ExibirBitmap(FMirrorBmp, False);
        end;

        if FPreviewVideoAberto and (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
        begin
          FPosSegPreview := FDSPlayerPreview.GetPosicaoSeg;
          if FEstaTocandoPreview then
            FDSPlayerPreview.Pause;
        end;
        StartPosPrev := FPosSegPreview;
        if (StartPosPrev <= 0) and (FMarkInPreview > 0) then
          StartPosPrev := FMarkInPreview;
        if (FMarkOutPreview > 0) and (StartPosPrev >= FMarkOutPreview) then
        begin
          if FMarkInPreview > 0 then
            StartPosPrev := FMarkInPreview
          else
            StartPosPrev := 0;
        end;

        CaminhoLocal := FCaminhoPreviewAtivo;
        if (not IsLiveSourceSpec(FCaminhoPreviewAtivo)) and EhCaminhoRede(FCaminhoPreviewAtivo) then
        begin
          if SameText(FTipoPreviewAtivo, 'IMAGEM') then
            PrepararMidiaLocalAntesDeProjetar(FCaminhoPreviewAtivo, FTituloPreviewAtivo, 450, CaminhoLocal)
          else
            PrepararMidiaLocalAntesDeProjetar(FCaminhoPreviewAtivo, FTituloPreviewAtivo, 250, CaminhoLocal);
        end;

        FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
        FormExibicao.PrepararPreviewParaTransicao(FTipoPreviewAtivo, CaminhoLocal, nil,
          StartPosPrev, FMarkInPreview, FMarkOutPreview, FRatePreview, chkLoopVideo.Checked);
      end
      else
      begin
        FormExibicao.CapturarCenaParaTransicao;
        if (not UsarTelaoExterno) and (FTipoPreviewAtivo <> '') and (FCaminhoPreviewAtivo <> '') then
          ExibirItemAtual;
      end;

      FTBarCapturado := True;
    end;

    if FTBarCapturado then
    begin
      FormExibicao.AplicarTransicaoTBar(PosPercent, FTransitionStyle);
      VolOut := Round(FTBarProgramVol * ((100 - PosPercent) / 100.0));
      VolIn := Round(FTBarPreviewVol * (PosPercent / 100.0));
      if FormExibicao.TemTransicaoTBarPrecarregada then
        FormExibicao.DefinirVolumeTransicao(VolOut, VolIn)
      else if FormExibicao.VideoAberto then
        FormExibicao.DefinirVolume(VolIn);
    end;
  end;

  if PosPercent >= 95 then
  begin
    FTBarAtualizando := True;
    try
      tbTBar.Position := 0;
    finally
      FTBarAtualizando := False;
    end;
    FTBarCapturado := False;
    lblTBarTitulo.Caption := 'T-BAR [0%]';
    if pbTBarVertical <> nil then pbTBarVertical.Invalidate;

    UsarTelaoExterno := ((cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1)) or
                        ((FormExibicao <> nil) and FormExibicao.Visible);

    if (FormExibicao <> nil) and FormExibicao.TemTransicaoTBarPrecarregada and
       (FTipoPreviewAtivo <> '') and (FCaminhoPreviewAtivo <> '') then
    begin
      Tipo := UpperCase(Trim(FTipoPreviewAtivo));
      Caminho := Trim(FCaminhoPreviewAtivo);
      Titulo := Trim(FTituloPreviewAtivo);
      VolMat := FTBarPreviewVol;

      if not ProjectionManager.EstaNoArComo(poMateria, Self) then
        ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);

      if (FIdProgramAtivo > 0) and (FIdProgramAtivo <> FIdPreviewAtivo) then
        ExecutarAcaoTriggerFase(LoadInputProProfile(FIdProgramAtivo).Trigger, 1, FIdProgramAtivo);

      FIdProgramAtivo := FIdPreviewAtivo;
      FRecNoProgramAtivo := FRecNoPreviewAtivo;
      IdxCache := ObterIndiceCachePorId(FIdProgramAtivo);
      if IdxCache >= 0 then
      begin
        FMarkInProgram := FListaCache[IdxCache].MarkInSeg;
        FMarkOutProgram := FListaCache[IdxCache].MarkOutSeg;
        FRateProgram := FListaCache[IdxCache].VelocidadePct / 100.0;
        AudioMixerEngine.ConfigurarMidiaAtual(BusDestinoParaMask(FListaCache[IdxCache].BusDestino),
          FListaCache[IdxCache].AfvAtivo, FListaCache[IdxCache].GanhoDb);
      end
      else
      begin
        FMarkInProgram := FMarkInPreview;
        FMarkOutProgram := FMarkOutPreview;
        FRateProgram := FRatePreview;
        AudioMixerEngine.ConfigurarMidiaAtual(VMIX_BUS_BIT_MASTER, True, 0.0);
      end;
      if FRateProgram <= 0 then FRateProgram := 1.0;
      if btnRateProg <> nil then
        btnRateProg.Caption := Format('%.2fx', [FRateProgram]);

      if FPreviewVideoAberto then
      begin
        PararPlayerPreview;
        if Tipo = 'IMAGEM' then
          RenderizarImagemNoMonitor(imgPreview, Titulo, Caminho, False)
        else
          DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
      end;
      PararEspelhoProgramLocal;

      FormExibicao.ConfirmarTransicaoTBar(VolMat);

      if FIdProgramAtivo > 0 then
        AplicarPerfilEntradaNoProgram(FIdProgramAtivo, True)
      else
        AplicarPerfilEntradaNoProgram(0, False);

      FTipoProgramAtivo := Tipo;
      FCaminhoProgramAtivo := Caminho;
      FTituloProgramAtivo := Titulo;
      lblHeaderProgram.Caption := 'PROGRAM (AO VIVO) '#149' [' + Tipo + '] ' + Titulo;

      if Pos('GT://', UpperCase(Caminho)) = 1 then
      begin
        ProjectionManager.AlternarTituloOverlayGT(3,
          BuildGtPayloadFromCaminho(Titulo, Caminho), cboMonitores.ItemIndex);
        lblInfoProgram.Caption := 'GT TITLE ATIVO NO OVERLAY 3: ' + Titulo;
        lblTimeProgram.Caption := 'GT / CG AO VIVO';
        AtualizarBotoesBarraPro;
      end
      else if (Pos('NDI://', UpperCase(Caminho)) = 1) or (Pos('OMT://', UpperCase(Caminho)) = 1) then
        ProjetarEntradaLiveNdiOmt(Titulo, Caminho, UsarTelaoExterno)
      else if IsWebBrowserSpec(Caminho) then
      begin
        FormExibicao.DesativarMultiViewTelao;
        BrowserCfg := LoadInputProProfile(FIdProgramAtivo).Browser;
        if (FWebBrowserPreview <> nil) and FWebBrowserPreview.Active then
        begin
          UrlLive := FWebBrowserPreview.CurrentUrl;
          if Trim(UrlLive) = '' then UrlLive := Caminho;
          FWebPreviewIdMateria := 0;
          if UsarTelaoExterno then
          begin
            pnlProgramVideo.Visible := False;
            imgProgram.Visible := True;
            DesenharCardMonitor(imgProgram, Titulo, UrlLive, True, True);
            FormExibicao.AdotarWebBrowserLive(FWebBrowserPreview, UrlLive, BrowserCfg);
            lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + Titulo;
          end
          else
          begin
            imgProgram.Visible := False;
            pnlProgramVideo.Visible := True;
            pnlProgramVideo.BringToFront;
            FormExibicao.AdotarWebBrowserEmPainel(FWebBrowserPreview, UrlLive, pnlProgramVideo, BrowserCfg);
            lblInfoProgram.Caption := 'AO VIVO WEB [PROGRAM]: ' + Titulo;
          end;
          AtualizarBarraWebBrowserPreview;
        end
        else if UsarTelaoExterno then
        begin
          pnlProgramVideo.Visible := False;
          imgProgram.Visible := True;
          DesenharCardMonitor(imgProgram, Titulo, Caminho, True, True);
          FormExibicao.ExibirWebBrowserLive(Caminho, BrowserCfg);
          lblInfoProgram.Caption := 'AO VIVO WEB [TEL'#195'O]: ' + Titulo;
        end
        else
        begin
          imgProgram.Visible := False;
          pnlProgramVideo.Visible := True;
          pnlProgramVideo.BringToFront;
          FormExibicao.ExibirWebBrowserEmPainel(Caminho, pnlProgramVideo, BrowserCfg);
          lblInfoProgram.Caption := 'AO VIVO WEB [PROGRAM]: ' + Titulo;
        end;
        AtualizarBarraWebBrowserProgram;
        lblTimeProgram.Caption := 'WEB BROWSER AO VIVO';
      end
      else if (Tipo = 'CAPTURA') or IsLiveSourceSpec(Caminho) then
      begin
        FormExibicao.DesativarMultiViewTelao;
        if UsarTelaoExterno then
        begin
          AgendarEspelhoProgramLocal(Caminho, 0);
          lblInfoProgram.Caption := 'AO VIVO CAPTURA [TELAO]: ' + Titulo;
        end
        else
        begin
          imgProgram.Visible := False;
          pnlProgramVideo.Visible := True;
          pnlProgramVideo.BringToFront;
          FormExibicao.ExibirCapturaEmPainel(Caminho, pnlProgramVideo);
          lblInfoProgram.Caption := 'AO VIVO CAPTURA [PROGRAM]: ' + Titulo;
        end;
        lblTimeProgram.Caption := 'CAPTURA AO VIVO';
      end
      else if Tipo = 'IMAGEM' then
      begin
        pnlProgramVideo.Visible := False;
        imgProgram.Visible := True;
        RenderizarImagemNoMonitor(imgProgram, Titulo, Caminho, True);
        lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O E PROGRAM: ' + Titulo;
        lblTimeProgram.Caption := 'IMAGEM NO AR';
      end
      else if (Tipo = 'VIDEO') or (Tipo = 'AUDIO') then
      begin
        CaminhoLocal := NetMediaCache.ResolverCaminhoEfetivoRapido(Caminho);
        AgendarEspelhoProgramLocal(CaminhoLocal, Round(FormExibicao.ObterPosicaoSegundos));
        lblInfoProgram.Caption := 'AO VIVO GPU [' + FormExibicao.NomeEngineAtiva + ']: ' + Titulo;
        tbVolumeVideo.Position := VolMat;
        AplicarVolumeEfetivoProgram(True);
        btnPlayPauseVideo.Caption := '|| Pausar';
      end;

      RegistrarHistoricoCulto('MATERIA', 'PROJETOU_MATERIA', Titulo,
        'T-Bar | Tipo: ' + Tipo + ' | Arquivo: ' + ExtractFileName(Caminho),
        Caminho, FIdProgramAtivo, Caminho);

      pbScrubProgram.Invalidate;
      InvalidarDeckAtivo;
      PublicarSnapshotWeb;
    end
    else
    begin
      if FormExibicao <> nil then
        FormExibicao.AplicarTransicaoTBar(100, FTransitionStyle);
      if FIdProgramAtivo <> FIdPreviewAtivo then
        ExibirItemAtual;
      if FIdProgramAtivo > 0 then
        AplicarPerfilEntradaNoProgram(FIdProgramAtivo, True);
    end;
  end
  else if PosPercent = 0 then
  begin
    if FTBarCapturado and (FormExibicao <> nil) then
      FormExibicao.CancelarTransicaoTBar;
    FTBarCapturado := False;
  end;
  if pbTBarVertical <> nil then pbTBarVertical.Invalidate;
end;

procedure TFormMaterias.edtTransicaoExit(Sender: TObject);
begin
end;

procedure TFormMaterias.edtTransicaoKeyPress(Sender: TObject; var Key: Char);
begin
  if not (Key in ['0'..'9', #8]) then
    Key := #0;
end;

procedure TFormMaterias.chkLoopVideoClick(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.Loop := chkLoopVideo.Checked;
  InvalidarDeckAtivo;
end;

{ ============================================================================
  DRAG & DROP NATIVO ESTILO VMIX (OLE IDropTarget + FALLBACK WM_DROPFILES UIPI)
  ============================================================================ }

const
  MSGFLT_ALLOW_W32              = 1;
  WM_COPYGLOBALDATA_W32         = $0049;
  PROCESS_QUERY_LIMITED_INFO_W32 = $1000;
  TOKEN_ELEVATION_TYPE_CLASS    = 18;
  TOKEN_INTEGRITY_LEVEL_CLASS   = 25;
  TOKEN_ELEVATION_TYPE_FULL_W32 = 2;

type
  TChangeWindowMessageFilterExProc = function(hWnd: HWND; message: UINT;
    action: DWORD; pChangeFilterStruct: Pointer): BOOL; stdcall;
  TChangeWindowMessageFilterProc = function(message: UINT; dwFlag: DWORD): BOOL; stdcall;
  TGetShellWindowProc = function: HWND; stdcall;

  TTokenMandatoryLabelW32 = record
    Sid: Pointer;
    Attributes: DWORD;
  end;

  TMateriasDropTarget = class(TInterfacedObject, IDropTarget)
  private
    FOwner: TFormMaterias;
    FLastValidCount: Integer;
  public
    constructor Create(AOwner: TFormMaterias);
    procedure Detach;
    function DragEnter(const dataObj: IDataObject; grfKeyState: Longint;
      pt: TPoint; var dwEffect: Longint): HResult; stdcall;
    function DragOver(grfKeyState: Longint; pt: TPoint;
      var dwEffect: Longint): HResult; stdcall;
    function DragLeave: HResult; stdcall;
    function Drop(const dataObj: IDataObject; grfKeyState: Longint; pt: TPoint;
      var dwEffect: Longint): HResult; stdcall;
  end;

function ShellDragQueryFileW(hDrop: THandle; iFile: UINT; lpszFile: PWideChar;
  cch: UINT): UINT; stdcall; external 'shell32.dll' name 'DragQueryFileW';
function ShellDragQueryPoint(hDrop: THandle; var lppt: TPoint): BOOL; stdcall;
  external 'shell32.dll' name 'DragQueryPoint';
function KernelGetShortPathNameW(lpszLongPath, lpszShortPath: PWideChar;
  cchBuffer: DWORD): DWORD; stdcall; external 'kernel32.dll' name 'GetShortPathNameW';
function AdvGetTokenInformation(TokenHandle: THandle; TokenInformationClass: DWORD;
  TokenInformation: Pointer; TokenInformationLength: DWORD;
  var ReturnLength: DWORD): BOOL; stdcall; external 'advapi32.dll' name 'GetTokenInformation';
function AdvGetSidSubAuthorityCount(pSid: Pointer): PByte; stdcall;
  external 'advapi32.dll' name 'GetSidSubAuthorityCount';
function AdvGetSidSubAuthority(pSid: Pointer; nSubAuthority: DWORD): PDWORD; stdcall;
  external 'advapi32.dll' name 'GetSidSubAuthority';

procedure LiberarMensagensDropUIPI(AWnd: HWND);
var
  HUser32: HMODULE;
  FnEx: TChangeWindowMessageFilterExProc;
  FnGlobal: TChangeWindowMessageFilterProc;
begin
  if AWnd = 0 then Exit;
  HUser32 := GetModuleHandle('user32.dll');
  if HUser32 = 0 then Exit;

  @FnEx := GetProcAddress(HUser32, 'ChangeWindowMessageFilterEx');
  if Assigned(FnEx) then
  begin
    FnEx(AWnd, WM_DROPFILES, MSGFLT_ALLOW_W32, nil);
    FnEx(AWnd, WM_COPYDATA, MSGFLT_ALLOW_W32, nil);
    FnEx(AWnd, WM_COPYGLOBALDATA_W32, MSGFLT_ALLOW_W32, nil);
    Exit;
  end;

  @FnGlobal := GetProcAddress(HUser32, 'ChangeWindowMessageFilter');
  if Assigned(FnGlobal) then
  begin
    FnGlobal(WM_DROPFILES, MSGFLT_ALLOW_W32);
    FnGlobal(WM_COPYDATA, MSGFLT_ALLOW_W32);
    FnGlobal(WM_COPYGLOBALDATA_W32, MSGFLT_ALLOW_W32);
  end;
end;

function ObterIntegrityRidProcesso(AProcHandle: THandle; out ARid: DWORD): Boolean;
var
  HTok: THandle;
  NeedLen: DWORD;
  Buf: array[0..255] of Byte;
  Lbl: ^TTokenMandatoryLabelW32;
  PCount: PByte;
  PRid: PDWORD;
begin
  Result := False;
  ARid := 0;
  HTok := 0;
  if not OpenProcessToken(AProcHandle, TOKEN_QUERY, HTok) then
    Exit;
  try
    NeedLen := 0;
    FillChar(Buf, SizeOf(Buf), 0);
    if AdvGetTokenInformation(HTok, TOKEN_INTEGRITY_LEVEL_CLASS, @Buf[0], SizeOf(Buf), NeedLen) then
    begin
      Lbl := @Buf[0];
      if Lbl^.Sid <> nil then
      begin
        PCount := AdvGetSidSubAuthorityCount(Lbl^.Sid);
        if (PCount <> nil) and (PCount^ > 0) then
        begin
          PRid := AdvGetSidSubAuthority(Lbl^.Sid, DWORD(PCount^ - 1));
          if PRid <> nil then
          begin
            ARid := PRid^;
            Result := True;
          end;
        end;
      end;
    end;
  finally
    CloseHandle(HTok);
  end;
end;

function ProcessoAcimaDoExplorerUIPI: Boolean;
var
  MyRid, ShellRid, ShellPid, ElevType, NeedLen: DWORD;
  HUser32: HMODULE;
  FnGetShellWnd: TGetShellWindowProc;
  ShellWnd: HWND;
  HShellProc, HTok: THandle;
begin
  Result := False;
  if ObterIntegrityRidProcesso(GetCurrentProcess, MyRid) then
  begin
    HUser32 := GetModuleHandle('user32.dll');
    if HUser32 <> 0 then
    begin
      @FnGetShellWnd := GetProcAddress(HUser32, 'GetShellWindow');
      if Assigned(FnGetShellWnd) then
      begin
        ShellWnd := FnGetShellWnd;
        if ShellWnd <> 0 then
        begin
          ShellPid := 0;
          GetWindowThreadProcessId(ShellWnd, @ShellPid);
          if ShellPid <> 0 then
          begin
            HShellProc := OpenProcess(PROCESS_QUERY_LIMITED_INFO_W32, False, ShellPid);
            if HShellProc = 0 then
              HShellProc := OpenProcess(PROCESS_QUERY_INFORMATION, False, ShellPid);
            if HShellProc <> 0 then
            try
              if ObterIntegrityRidProcesso(HShellProc, ShellRid) then
              begin
                Result := (MyRid > ShellRid);
                Exit;
              end;
            finally
              CloseHandle(HShellProc);
            end;
          end;
        end;
      end;
    end;
  end;

  HTok := 0;
  if OpenProcessToken(GetCurrentProcess, TOKEN_QUERY, HTok) then
  try
    ElevType := 0;
    NeedLen := 0;
    if AdvGetTokenInformation(HTok, TOKEN_ELEVATION_TYPE_CLASS, @ElevType, SizeOf(ElevType), NeedLen) then
      Result := (ElevType = TOKEN_ELEVATION_TYPE_FULL_W32);
  finally
    CloseHandle(HTok);
  end;
end;

function ExtrairExtensaoWideLower(const AWPath: WideString): string;
var
  I, DotPos: Integer;
  Ch: WideChar;
begin
  Result := '';
  DotPos := 0;
  for I := Length(AWPath) downto 1 do
  begin
    Ch := AWPath[I];
    if (Ch = '\') or (Ch = '/') or (Ch = ':') then
      Break;
    if Ch = '.' then
    begin
      DotPos := I;
      Break;
    end;
  end;
  if (DotPos > 0) and (DotPos < Length(AWPath)) then
    Result := LowerCase(string(Copy(AWPath, DotPos, Length(AWPath) - DotPos + 1)));
end;

function ExtrairTituloArquivoWide(const AWPath: WideString): string;
var
  I, SlashPos, DotPos: Integer;
  BaseW, CleanW: WideString;
  Ch: WideChar;
  AnsiS: string;
begin
  SlashPos := 0;
  DotPos := 0;
  for I := Length(AWPath) downto 1 do
  begin
    Ch := AWPath[I];
    if (DotPos = 0) and (Ch = '.') then
      DotPos := I;
    if (Ch = '\') or (Ch = '/') then
    begin
      SlashPos := I;
      Break;
    end;
  end;

  if (DotPos > SlashPos + 1) then
    BaseW := Copy(AWPath, SlashPos + 1, DotPos - SlashPos - 1)
  else
    BaseW := Copy(AWPath, SlashPos + 1, MaxInt);

  CleanW := '';
  for I := 1 to Length(BaseW) do
  begin
    Ch := BaseW[I];
    if Ord(Ch) >= 32 then
      CleanW := CleanW + Ch;
  end;

  AnsiS := Trim(string(CleanW));
  { Remove '?' gerados por emojis fora da pagina WIN1252 preservando texto util }
  if WideString(AnsiS) <> CleanW then
  begin
    Result := '';
    for I := 1 to Length(AnsiS) do
      if AnsiS[I] <> '?' then
        Result := Result + AnsiS[I];
    Result := Trim(Result);
  end
  else
    Result := AnsiS;

  if Result = '' then
    Result := 'Midia Drop';
end;

function ClassificarExtensaoMidiaDrop(const AExtLower: string;
  out ADbTipo, ASubTipo: string): Boolean;
begin
  Result := True;
  if (AExtLower = '.mp4') or (AExtLower = '.mkv') or (AExtLower = '.mov') or
     (AExtLower = '.wmv') or (AExtLower = '.avi') or (AExtLower = '.mpeg') or
     (AExtLower = '.mpg') or (AExtLower = '.webm') or (AExtLower = '.m4v') or
     (AExtLower = '.ts') or (AExtLower = '.mts') or (AExtLower = '.m2ts') or
     (AExtLower = '.flv') or (AExtLower = '.3gp') or (AExtLower = '.vob') or
     (AExtLower = '.asf') then
  begin
    ADbTipo  := 'VIDEO';
    ASubTipo := 'VIDEO';
    Exit;
  end;

  if (AExtLower = '.jpg') or (AExtLower = '.jpeg') or (AExtLower = '.png') or
     (AExtLower = '.bmp') or (AExtLower = '.gif') or (AExtLower = '.webp') or
     (AExtLower = '.tif') or (AExtLower = '.tiff') or (AExtLower = '.jfif') or
     (AExtLower = '.ico') then
  begin
    ADbTipo  := 'IMAGEM';
    ASubTipo := 'IMAGEM';
    Exit;
  end;

  if (AExtLower = '.mp3') or (AExtLower = '.wav') or (AExtLower = '.aac') or
     (AExtLower = '.m4a') or (AExtLower = '.ogg') or (AExtLower = '.flac') or
     (AExtLower = '.wma') or (AExtLower = '.opus') then
  begin
    ADbTipo  := 'AUDIO';
    ASubTipo := 'AUDIO';
    Exit;
  end;

  ADbTipo  := '';
  ASubTipo := '';
  Result   := False;
end;

function NormalizarCaminhoDropParaBanco(const AWPath: WideString; out ACaminhoAnsi: string): Boolean;
var
  CandAnsi: string;
  ShortBuf: array[0..1023] of WideChar;
  ShortLen: DWORD;
begin
  Result := False;
  ACaminhoAnsi := '';
  if Length(AWPath) = 0 then Exit;

  CandAnsi := Trim(string(AWPath));
  if (CandAnsi <> '') and (Length(CandAnsi) <= 300) and
     (WideString(CandAnsi) = AWPath) then
  begin
    ACaminhoAnsi := CandAnsi;
    Result := True;
    Exit;
  end;

  FillChar(ShortBuf, SizeOf(ShortBuf), 0);
  ShortLen := KernelGetShortPathNameW(PWideChar(AWPath), @ShortBuf[0], Length(ShortBuf) - 1);
  if ShortLen > 0 then
  begin
    CandAnsi := Trim(string(WideString(PWideChar(@ShortBuf[0]))));
    if (CandAnsi <> '') and (Length(CandAnsi) <= 300) then
    begin
      ACaminhoAnsi := CandAnsi;
      Result := True;
      Exit;
    end;
  end;

  if (CandAnsi <> '') and (Length(CandAnsi) <= 300) and ArquivoExisteFast(CandAnsi) then
  begin
    ACaminhoAnsi := CandAnsi;
    Result := True;
  end;
end;

function ContarItensAceitaveisEmHDrop(AhDrop: THandle): Integer;
var
  Total, I, Len: UINT;
  WPath: WideString;
  Attrs: DWORD;
  DbT, SubT: string;
begin
  Result := 0;
  if AhDrop = 0 then Exit;
  Total := ShellDragQueryFileW(AhDrop, $FFFFFFFF, nil, 0);
  if Total = 0 then Exit;

  for I := 0 to Total - 1 do
  begin
    Len := ShellDragQueryFileW(AhDrop, I, nil, 0);
    if Len = 0 then Continue;
    SetLength(WPath, Len);
    ShellDragQueryFileW(AhDrop, I, PWideChar(WPath), Len + 1);
    if ClassificarExtensaoMidiaDrop(ExtrairExtensaoWideLower(WPath), DbT, SubT) then
      Inc(Result)
    else
    begin
      Attrs := GetFileAttributesW(PWideChar(WPath));
      if (Attrs <> DWORD(-1)) and ((Attrs and FILE_ATTRIBUTE_DIRECTORY) <> 0) then
        Inc(Result);
    end;
  end;
end;

function InspecionarDataObjectHDrop(const ADataObj: IDataObject): Integer;
var
  Fmt: TFormatEtc;
  Medium: TStgMedium;
begin
  Result := 0;
  if ADataObj = nil then Exit;
  Fmt.cfFormat := CF_HDROP;
  Fmt.ptd      := nil;
  Fmt.dwAspect := DVASPECT_CONTENT;
  Fmt.lindex   := -1;
  Fmt.tymed    := TYMED_HGLOBAL;
  FillChar(Medium, SizeOf(Medium), 0);
  if Succeeded(ADataObj.GetData(Fmt, Medium)) then
  try
    if Medium.hGlobal <> 0 then
      Result := ContarItensAceitaveisEmHDrop(Medium.hGlobal);
  finally
    ReleaseStgMedium(Medium);
  end;
end;

procedure OrdenarWideStrings(var AArr: array of WideString; ACount: Integer);
var
  I, J: Integer;
  Tmp: WideString;
begin
  for I := 1 to ACount - 1 do
  begin
    Tmp := AArr[I];
    J := I - 1;
    while (J >= 0) and
          (CompareStringW(LOCALE_USER_DEFAULT, NORM_IGNORECASE,
             PWideChar(AArr[J]), Length(AArr[J]),
             PWideChar(Tmp), Length(Tmp)) = CSTR_GREATER_THAN) do
    begin
      AArr[J + 1] := AArr[J];
      Dec(J);
    end;
    AArr[J + 1] := Tmp;
  end;
end;

{ TMateriasDropTarget }

constructor TMateriasDropTarget.Create(AOwner: TFormMaterias);
begin
  inherited Create;
  FOwner := AOwner;
  FLastValidCount := 0;
end;

procedure TMateriasDropTarget.Detach;
begin
  FOwner := nil;
end;

function TMateriasDropTarget.DragEnter(const dataObj: IDataObject;
  grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult;
begin
  FLastValidCount := InspecionarDataObjectHDrop(dataObj);
  if (FOwner <> nil) and (FLastValidCount > 0) then
  begin
    dwEffect := DROPEFFECT_COPY;
    FOwner.AtualizarHoverDrop(True, FLastValidCount, pt);
  end
  else
  begin
    dwEffect := DROPEFFECT_NONE;
    if FOwner <> nil then
      FOwner.AtualizarHoverDrop(False, 0, pt);
  end;
  Result := S_OK;
end;

function TMateriasDropTarget.DragOver(grfKeyState: Longint; pt: TPoint;
  var dwEffect: Longint): HResult;
begin
  if (FOwner <> nil) and (FLastValidCount > 0) then
  begin
    dwEffect := DROPEFFECT_COPY;
    FOwner.AtualizarHoverDrop(True, FLastValidCount, pt);
  end
  else
    dwEffect := DROPEFFECT_NONE;
  Result := S_OK;
end;

function TMateriasDropTarget.DragLeave: HResult;
begin
  FLastValidCount := 0;
  if FOwner <> nil then
    FOwner.AtualizarHoverDrop(False, 0, Point(0, 0));
  Result := S_OK;
end;

function TMateriasDropTarget.Drop(const dataObj: IDataObject;
  grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult;
var
  Fmt: TFormatEtc;
  Medium: TStgMedium;
begin
  FLastValidCount := 0;
  if FOwner = nil then
  begin
    dwEffect := DROPEFFECT_NONE;
    Result := S_OK;
    Exit;
  end;

  FOwner.AtualizarHoverDrop(False, 0, pt);

  Fmt.cfFormat := CF_HDROP;
  Fmt.ptd      := nil;
  Fmt.dwAspect := DVASPECT_CONTENT;
  Fmt.lindex   := -1;
  Fmt.tymed    := TYMED_HGLOBAL;
  FillChar(Medium, SizeOf(Medium), 0);
  if Succeeded(dataObj.GetData(Fmt, Medium)) then
  try
    if Medium.hGlobal <> 0 then
    begin
      FOwner.EnfileirarDropDeHDrop(Medium.hGlobal, pt, True);
      dwEffect := DROPEFFECT_COPY;
    end
    else
      dwEffect := DROPEFFECT_NONE;
  finally
    ReleaseStgMedium(Medium);
  end
  else
    dwEffect := DROPEFFECT_NONE;

  Result := S_OK;
end;

procedure TFormMaterias.RegistrarAceiteDragDropJanela;
var
  HR: HResult;
  DropObj: TMateriasDropTarget;
begin
  if (not HandleAllocated) or (csDestroying in ComponentState) then
    Exit;

  LiberarMensagensDropUIPI(Handle);
  FOleDropRegistered := False;

  { Em execucao padrao (mesmo Integrity Level do Explorer), registra IDropTarget
    OLE para highlight em tempo real no Deck/Preview. Caso o app esteja rodando
    elevado acima do Explorer (UIPI), usa WM_DROPFILES + filtro UIPI que nao sofre
    E_ACCESSDENIED no COM RPC. }
  if not ProcessoAcimaDoExplorerUIPI then
  begin
    if not FOleDropInited then
      FOleDropInited := Succeeded(OleInitialize(nil));
    if FOleDropInited then
    begin
      if FDropTargetIntf = nil then
      begin
        DropObj := TMateriasDropTarget.Create(Self);
        FDropTargetObj  := DropObj;
        FDropTargetIntf := DropObj;
      end;
      HR := RegisterDragDrop(Handle, FDropTargetIntf);
      FOleDropRegistered := (HR = S_OK) or (HR = DRAGDROP_E_ALREADYREGISTERED);
    end;
  end;

  if not FOleDropRegistered then
    DragAcceptFiles(Handle, True);
end;

procedure TFormMaterias.RevogarAceiteDragDropJanela;
begin
  FDropHoverAtivo   := False;
  FDropHoverQtd     := 0;
  FDropHoverPreview := False;

  if HandleAllocated then
  begin
    if FOleDropRegistered then
    begin
      RevokeDragDrop(Handle);
      FOleDropRegistered := False;
    end
    else
      DragAcceptFiles(Handle, False);
  end;

  if (csDestroying in ComponentState) and (FDropTargetObj <> nil) then
    TMateriasDropTarget(FDropTargetObj).Detach;
end;

procedure TFormMaterias.AtualizarHoverDrop(AAtivo: Boolean; AQtdValidos: Integer;
  const AScreenPt: TPoint);
var
  SobrePrev, Mudou: Boolean;
  PrevPt: TPoint;
begin
  SobrePrev := False;
  if AAtivo and (pnlMonitorPreview <> nil) and pnlMonitorPreview.Showing then
  begin
    PrevPt := pnlMonitorPreview.ScreenToClient(AScreenPt);
    SobrePrev := PtInRect(pnlMonitorPreview.ClientRect, PrevPt);
  end;

  Mudou := (FDropHoverAtivo <> AAtivo) or
           (FDropHoverQtd <> AQtdValidos) or
           (FDropHoverPreview <> SobrePrev);
  if not Mudou then Exit;

  FDropHoverAtivo   := AAtivo;
  FDropHoverQtd     := AQtdValidos;
  FDropHoverPreview := SobrePrev;

  if lblStudioStatusBar <> nil then
  begin
    if not AAtivo then
      lblStudioStatusBar.Caption := 'Studio Pro Pronto'
    else if SobrePrev then
      lblStudioStatusBar.Caption := Format('Solte no Preview para adicionar e carregar (%d item(ns))', [AQtdValidos])
    else
      lblStudioStatusBar.Caption := Format('Solte para adicionar %d entrada(s) ao Deck', [AQtdValidos]);
  end;

  if pbCards <> nil then pbCards.Invalidate;
  if pbPlaylist <> nil then pbPlaylist.Invalidate;
end;

procedure TFormMaterias.DesenharOverlayDropZone(ACanvas: TCanvas; const ARect: TRect);
var
  BoxR, BannerR, TxtR: TRect;
  AccBorder, AccBg: TColor;
  Msg: string;
  BannerW, BannerH, Cx, Cy: Integer;
begin
  if (not FDropHoverAtivo) or (ACanvas = nil) then Exit;
  if (ARect.Right - ARect.Left < 80) or (ARect.Bottom - ARect.Top < 48) then Exit;

  if FDropHoverPreview then
  begin
    AccBorder := RGB(245, 158, 11);
    AccBg     := RGB(69, 26, 3);
    if FDropHoverQtd = 1 then
      Msg := '+ SOLTAR E CARREGAR NO PREVIEW (1 M'#205'DIA)'
    else
      Msg := Format('+ SOLTAR E CARREGAR NO PREVIEW (%d M'#205'DIAS)', [FDropHoverQtd]);
  end
  else
  begin
    AccBorder := RGB(16, 185, 129);
    AccBg     := RGB(6, 78, 59);
    if FDropHoverQtd = 1 then
      Msg := '+ SOLTE AQUI PARA ADICIONAR AO DECK (1 M'#205'DIA)'
    else
      Msg := Format('+ SOLTE AQUI PARA ADICIONAR AO DECK (%d M'#205'DIAS)', [FDropHoverQtd]);
  end;

  BoxR := Rect(ARect.Left + 4, ARect.Top + 4, ARect.Right - 4, ARect.Bottom - 4);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Style   := psSolid;
  ACanvas.Pen.Width   := 2;
  ACanvas.Pen.Color   := AccBorder;
  ACanvas.Rectangle(BoxR.Left, BoxR.Top, BoxR.Right, BoxR.Bottom);
  ACanvas.Pen.Width   := 1;

  BannerW := Min(BoxR.Right - BoxR.Left - 24, 430);
  BannerH := 42;
  Cx := (BoxR.Left + BoxR.Right) div 2;
  Cy := (BoxR.Top + BoxR.Bottom) div 2;
  BannerR := Rect(Cx - (BannerW div 2), Cy - (BannerH div 2),
                  Cx + (BannerW div 2), Cy + (BannerH div 2));

  DrawSmoothRoundRect(ACanvas, BannerR, 8, AccBg, AccBorder, 2);
  ACanvas.Font.Name  := 'Inter';
  ACanvas.Font.Size  := 9;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.Brush.Style := bsClear;
  TxtR := BannerR;
  DrawText(ACanvas.Handle, PChar(Msg), -1, TxtR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormMaterias.EnfileirarDropDeHDrop(AhDrop: THandle;
  const AScreenPt: TPoint; ATemScreenPt: Boolean);
var
  Total, I, Len: UINT;
  BaseIdx: Integer;
  WPath: WideString;
  PrevPt: TPoint;
begin
  if (AhDrop = 0) or (csDestroying in ComponentState) then Exit;
  Total := ShellDragQueryFileW(AhDrop, $FFFFFFFF, nil, 0);
  if Total = 0 then Exit;

  if ATemScreenPt and (pnlMonitorPreview <> nil) and pnlMonitorPreview.Showing then
  begin
    PrevPt := pnlMonitorPreview.ScreenToClient(AScreenPt);
    FPendingDropOnPreview := PtInRect(pnlMonitorPreview.ClientRect, PrevPt);
  end
  else
    FPendingDropOnPreview := False;

  BaseIdx := Length(FPendingDropPaths);
  SetLength(FPendingDropPaths, BaseIdx + Integer(Total));
  for I := 0 to Total - 1 do
  begin
    Len := ShellDragQueryFileW(AhDrop, I, nil, 0);
    if Len > 0 then
    begin
      SetLength(WPath, Len);
      ShellDragQueryFileW(AhDrop, I, PWideChar(WPath), Len + 1);
      FPendingDropPaths[BaseIdx + Integer(I)] := WPath;
    end
    else
      FPendingDropPaths[BaseIdx + Integer(I)] := '';
  end;

  if HandleAllocated then
    PostMessage(Handle, WM_MATERIA_PROCESS_DROP, 0, 0);
end;

procedure TFormMaterias.WMDropFiles(var Msg: TWMDropFiles);
var
  ClientPt, ScreenPt: TPoint;
  HasPt: Boolean;
begin
  Msg.Result := 0;
  if Msg.Drop = 0 then Exit;
  try
    ClientPt := Point(0, 0);
    HasPt := ShellDragQueryPoint(Msg.Drop, ClientPt);
    if HasPt then
      ScreenPt := ClientToScreen(ClientPt)
    else
      ScreenPt := Point(0, 0);
    EnfileirarDropDeHDrop(Msg.Drop, ScreenPt, HasPt);
  finally
    DragFinish(Msg.Drop);
  end;
end;

procedure TFormMaterias.WMMateriaProcessDrop(var Msg: TMessage);
var
  RawPaths, ExpandedFiles, DirFiles: array of WideString;
  ExpandedCount, DirCount, I, J: Integer;
  DropOnPrev: Boolean;
  WItem, DirMask, SubFile: WideString;
  Attrs: DWORD;
  FindData: TWin32FindDataW;
  HFind: THandle;
  DbTipo, SubTipo, CaminhoAnsi, TituloLimpo, UltimoTitulo: string;
  ProxOrdem, NewId, FirstNewId, DurSeg, AddedCount, IgnoredCount, IdxFirst: Integer;
  OldCarregando: Boolean;
begin
  if (csDestroying in ComponentState) or (not HandleAllocated) then Exit;

  procedure AppendExpandedFile(const AFileW: WideString);
  begin
    if ExpandedCount >= Length(ExpandedFiles) then
      SetLength(ExpandedFiles, Max(16, Length(ExpandedFiles) * 2));
    ExpandedFiles[ExpandedCount] := AFileW;
    Inc(ExpandedCount);
  end;

begin
  if (csDestroying in ComponentState) or (Length(FPendingDropPaths) = 0) then
    Exit;

  DropOnPrev := FPendingDropOnPreview;
  FPendingDropOnPreview := False;
  SetLength(RawPaths, Length(FPendingDropPaths));
  for I := 0 to High(FPendingDropPaths) do
    RawPaths[I] := FPendingDropPaths[I];
  SetLength(FPendingDropPaths, 0);

  ExpandedCount := 0;
  IgnoredCount  := 0;

  for I := 0 to High(RawPaths) do
  begin
    WItem := RawPaths[I];
    if Length(WItem) = 0 then Continue;

    Attrs := GetFileAttributesW(PWideChar(WItem));
    if (Attrs <> DWORD(-1)) and ((Attrs and FILE_ATTRIBUTE_DIRECTORY) <> 0) then
    begin
      if (WItem[Length(WItem)] = '\') or (WItem[Length(WItem)] = '/') then
        DirMask := WItem + '*'
      else
        DirMask := WItem + '\*';

      DirCount := 0;
      SetLength(DirFiles, 0);
      HFind := Windows.FindFirstFileW(PWideChar(DirMask), FindData);
      if HFind <> INVALID_HANDLE_VALUE then
      try
        repeat
          if (FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0 then
          begin
            SubFile := WideString(PWideChar(@FindData.cFileName[0]));
            if ClassificarExtensaoMidiaDrop(ExtrairExtensaoWideLower(SubFile), DbTipo, SubTipo) then
            begin
              if DirCount >= Length(DirFiles) then
                SetLength(DirFiles, Max(16, Length(DirFiles) * 2));
              if (WItem[Length(WItem)] = '\') or (WItem[Length(WItem)] = '/') then
                DirFiles[DirCount] := WItem + SubFile
              else
                DirFiles[DirCount] := WItem + '\' + SubFile;
              Inc(DirCount);
            end;
          end;
        until not Windows.FindNextFileW(HFind, FindData);
      finally
        Windows.FindClose(HFind);
      end;

      if DirCount > 1 then
        OrdenarWideStrings(DirFiles, DirCount);
      for J := 0 to DirCount - 1 do
        AppendExpandedFile(DirFiles[J]);
    end
    else if ClassificarExtensaoMidiaDrop(ExtrairExtensaoWideLower(WItem), DbTipo, SubTipo) then
      AppendExpandedFile(WItem)
    else
      Inc(IgnoredCount);
  end;

  if ExpandedCount = 0 then
  begin
    if lblStudioStatusBar <> nil then
      lblStudioStatusBar.Caption := 'Nenhum arquivo de v'#237'deo/imagem compat'#237'vel no item arrastado.';
    Exit;
  end;

  if dmDados = nil then Exit;
  if not dmDados.qrMaterias.Active then
    dmDados.qrMaterias.Open;

  ProxOrdem := dmDados.qrMaterias.RecordCount + 1;
  for I := 0 to High(FListaCache) do
    if FListaCache[I].Ordem >= ProxOrdem then
      ProxOrdem := FListaCache[I].Ordem + 1;

  AddedCount   := 0;
  FirstNewId   := 0;
  UltimoTitulo := '';

  OldCarregando := FCarregando;
  FCarregando   := True;
  dmDados.qrMaterias.DisableControls;
  try
    for I := 0 to ExpandedCount - 1 do
    begin
      if not ClassificarExtensaoMidiaDrop(ExtrairExtensaoWideLower(ExpandedFiles[I]), DbTipo, SubTipo) then
      begin
        Inc(IgnoredCount);
        Continue;
      end;
      if not NormalizarCaminhoDropParaBanco(ExpandedFiles[I], CaminhoAnsi) then
      begin
        Inc(IgnoredCount);
        Continue;
      end;

      TituloLimpo := ExtrairTituloArquivoWide(ExpandedFiles[I]);

      dmDados.qrMaterias.Insert;
      if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
        dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
      NewId := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;

      dmDados.qrMaterias.FieldByName('TITULO').AsString          := Copy(TituloLimpo, 1, 100);
      dmDados.qrMaterias.FieldByName('TIPO').AsString            := DbTipo;
      dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(CaminhoAnsi, 1, 300);
      dmDados.qrMaterias.FieldByName('ORDEM').AsInteger          := ProxOrdem;
      dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
      if dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil then
        dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString := SubTipo;
      if dmDados.qrMaterias.FindField('DISPOSITIVO_ID') <> nil then
        dmDados.qrMaterias.FieldByName('DISPOSITIVO_ID').AsString := Copy(CaminhoAnsi, 1, 300);
      if dmDados.qrMaterias.FindField('VOLUME') <> nil then
        dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
      if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
      begin
        if DbTipo = 'IMAGEM' then
          dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N'
        else
          dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
      end;
      if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
        dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
      if ((DbTipo = 'VIDEO') or (DbTipo = 'AUDIO')) and
         (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) then
      begin
        DurSeg := ObterDuracaoCachePorID(NewId, CaminhoAnsi);
        if DurSeg > 0 then
          dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger := DurSeg;
      end;
      dmDados.qrMaterias.Post;

      if FirstNewId = 0 then
        FirstNewId := NewId;
      UltimoTitulo := TituloLimpo;
      Inc(ProxOrdem);
      Inc(AddedCount);
    end;
  finally
    dmDados.qrMaterias.EnableControls;
    FCarregando := OldCarregando;
  end;

  if AddedCount <= 0 then
  begin
    if lblStudioStatusBar <> nil then
      lblStudioStatusBar.Caption := 'N'#227'o foi poss'#237'vel importar o(s) arquivo(s) arrastado(s).';
    Exit;
  end;

  dmDados.IB_Transaction1.CommitRetaining;
  SincronizarCacheMaterias;

  { Garante visibilidade imediata se filtro/busca ativa esconderia o novo item }
  IdxFirst := ObterIndiceCachePorId(FirstNewId);
  if (IdxFirst >= 0) and (not ItemPassaFiltro(FListaCache[IdxFirst])) then
  begin
    if (edtBuscaCards <> nil) and (Trim(edtBuscaCards.Text) <> '') then
    begin
      FCardSearchQuery := '';
      edtBuscaCards.Text := '';
    end;
    if not SameText(FCategoryFilter, 'ALL') then
      AplicarFiltroCategoria('ALL');
  end;

  { Se soltou direto no Monitor Preview, ou se o Preview nao esta reproduzindo video em cue,
    seleciona o primeiro item recem-adicionado no Preview pronto para Cut / Fade }
  if DropOnPrev or (FIdPreviewAtivo <= 0) or (not FEstaTocandoPreview) then
  begin
    OldCarregando := FCarregando;
    FCarregando := True;
    try
      PosicionarDatasetPorId(FirstNewId);
    finally
      FCarregando := OldCarregando;
    end;
    AtualizarPreviewItem;
  end
  else if FIdPreviewAtivo > 0 then
  begin
    OldCarregando := FCarregando;
    FCarregando := True;
    try
      PosicionarDatasetPorId(FIdPreviewAtivo);
    finally
      FCarregando := OldCarregando;
    end;
  end;

  { Rola o Deck para exibir os novos cards adicionados no final da fila }
  if (FViewMode = dvmCards) and (pbCards <> nil) and (Length(FListaCache) > 0) then
  begin
    pbCards.Invalidate;
    pbCards.Update;
    if FCardsContentH > pbCards.ClientHeight then
      FCardsScrollY := Max(0, FCardsContentH - pbCards.ClientHeight + 16);
  end
  else if (FViewMode = dvmPlaylist) and (pbPlaylist <> nil) and (Length(FListaCache) > 0) then
  begin
    FPlaylistContentH := (Length(FListaCache) * 40) + 8;
    if FPlaylistContentH > Max(40, pbPlaylist.ClientHeight - 54) then
      FPlaylistScrollY := Max(0, FPlaylistContentH - Max(40, pbPlaylist.ClientHeight - 54));
  end;

  InvalidarDeckAtivo;
  PublicarSnapshotWeb;

  if lblStudioStatusBar <> nil then
  begin
    if AddedCount = 1 then
      lblStudioStatusBar.Caption := Format('+ Entrada adicionada: %s', [UltimoTitulo])
    else if IgnoredCount > 0 then
      lblStudioStatusBar.Caption := Format('+ %d m'#237'dias adicionadas ao Deck (%d ignorada(s))', [AddedCount, IgnoredCount])
    else
      lblStudioStatusBar.Caption := Format('+ %d m'#237'dias adicionadas ao Deck', [AddedCount]);
  end;
end;

{ ============================================================================
  GERENCIAMENTO DE ENTRADAS (ADD IMAGEM, ADD VIDEO, REMOVER, LIMPAR)
  ============================================================================ }

procedure TFormMaterias.btnAddImagemClick(Sender: TObject);
var
  Titulo, Caminho: string;
  Ordem: Integer;
begin
  if dlgOpenImagem.Execute then
  begin
    Caminho := dlgOpenImagem.FileName;
    Titulo  := ChangeFileExt(ExtractFileName(Caminho), '');
    Ordem   := dmDados.qrMaterias.RecordCount + 1;

    dmDados.qrMaterias.Insert;
    if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
      dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
    dmDados.qrMaterias.FieldByName('TITULO').AsString := Titulo;
    dmDados.qrMaterias.FieldByName('TIPO').AsString := 'IMAGEM';
    dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Caminho;
    dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
    dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
    if dmDados.qrMaterias.FindField('VOLUME') <> nil then
      dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
    if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
      dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N';
    if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
      dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
    dmDados.qrMaterias.Post;
    dmDados.IB_Transaction1.CommitRetaining;

    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.btnAddVideoClick(Sender: TObject);
var
  Titulo, Caminho, MsgErro: string;
  Ordem, DurSeg: Integer;
begin
  if dlgOpenVideo.Execute then
  begin
    Caminho := dlgOpenVideo.FileName;
    Titulo  := ChangeFileExt(ExtractFileName(Caminho), '');
    Ordem   := dmDados.qrMaterias.RecordCount + 1;

    if not ValidarArquivoMidia(Caminho, MsgErro) then
    begin
      if MessageDlg(MsgErro + #13#10#13#10 +
                    'Deseja adicionar o v'#237'deo '#224' lista mesmo assim para quando for baixado?',
                    mtWarning, [mbYes, mbNo], 0) <> mrYes then
        Exit;
    end;

    dmDados.qrMaterias.Insert;
    if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
      dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
    DurSeg := ObterDuracaoCachePorID(dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger, Caminho);
    dmDados.qrMaterias.FieldByName('TITULO').AsString := Titulo;
    dmDados.qrMaterias.FieldByName('TIPO').AsString := 'VIDEO';
    dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Caminho;
    dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
    dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
    if dmDados.qrMaterias.FindField('VOLUME') <> nil then
      dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
    if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
      dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
    if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and (DurSeg > 0) then
      dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger := DurSeg;
    if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
      dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
    dmDados.qrMaterias.Post;
    dmDados.IB_Transaction1.CommitRetaining;

    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.btnRemoverClick(Sender: TObject);
var
  ID, Ch: Integer;
  Tit, MsgConf: string;
  EstavaNoProgram: Boolean;
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
    Exit;
  if not VerificarSafeLockDestrutivo('remover uma entrada do Deck') then
    Exit;

  ID := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
  Tit := dmDados.qrMaterias.FieldByName('TITULO').AsString;
  EstavaNoProgram := (ID > 0) and (FIdProgramAtivo = ID);
  if EstavaNoProgram then
    MsgConf := 'ATEN'#199#195'O: A mat'#233'ria "' + Tit + '" est'#225' AO VIVO no Program agora!' + #13#10 +
               'Deseja encerrar sua exibi'#231#227'o e remov'#234'-la da lista?'
  else
    MsgConf := 'Deseja remover a mat'#233'ria "' + Tit + '" da lista?';

  if MessageDlg(MsgConf, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    PararPlayerPreview;
    if FWebPreviewIdMateria = ID then
      FecharWebBrowserPreview;

    { Desliga qualquer canal de Overlay 1..4 que esteja exibindo esta materia (INST-13) }
    if FormExibicao <> nil then
    begin
      for Ch := 1 to 4 do
        if FormExibicao.OverlayCanalAtivo(Ch) and
           ((FormExibicao.IdMateriaOverlayCanal(Ch) = ID) or
            ((FormExibicao.IdMateriaOverlayCanal(Ch) = 0) and SameText(FormExibicao.TituloOverlayCanal(Ch), Tit))) then
          FormExibicao.DesativarOverlayCanal(Ch);
    end;

    { Se estava no Program, derruba de forma limpa para nao deixar estado orfao no ar }
    if EstavaNoProgram then
    begin
      if ProjectionManager.EstaNoArComo(poMateria, Self) then
        ProjectionManager.PararProgram(False);
      OnProjectionEncerrada(Self, poNone);
    end;

    try
      dmDados.qrMaterias.Delete;
    except
      dmDados.ExecutarComandoSQL('DELETE FROM MATERIAS WHERE ID_MATERIA = ' + IntToStr(ID));
      dmDados.qrMaterias.Close;
      dmDados.qrMaterias.Open;
    end;
    dmDados.IB_Transaction1.CommitRetaining;
    SincronizarCacheMaterias;
    AtualizarBotoesBarraPro;
    AtualizarPreviewItem;
    PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.btnLimparTodosClick(Sender: TObject);
var
  MsgConf: string;
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
    Exit;
  if not VerificarSafeLockDestrutivo('limpar todas as entradas do Deck') then
    Exit;

  if (FIdProgramAtivo > 0) or ((FormExibicao <> nil) and
     (FormExibicao.OverlayCanalAtivo(1) or FormExibicao.OverlayCanalAtivo(2) or
      FormExibicao.OverlayCanalAtivo(3) or FormExibicao.OverlayCanalAtivo(4))) then
    MsgConf := 'H'#225' conte'#250'do ativo no Program/Overlays. Limpar TODAS as mat'#233'rias encerrar'#225' a transmiss'#227'o atual. Continuar?'
  else
    MsgConf := 'Tem certeza que deseja limpar TODAS as mat'#233'rias da lista?';

  if MessageDlg(MsgConf, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    PararPlayerPreview;
    FecharWebBrowserPreview;
    if FormExibicao <> nil then
      FormExibicao.DesativarTodosOverlays;
    if ProjectionManager.EstaNoArComo(poMateria, Self) then
      ProjectionManager.PararProgram(False);
    if FIdProgramAtivo > 0 then
      OnProjectionEncerrada(Self, poNone);

    dmDados.ExecutarComandoSQL('DELETE FROM MATERIAS');
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Close;
    dmDados.qrMaterias.Open;
    SincronizarCacheMaterias;
    AtualizarBotoesBarraPro;
    AtualizarPreviewItem;
    PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.grdMateriasDblClick(Sender: TObject);
begin
  ExibirItemAtual;
end;

procedure TFormMaterias.grdMateriasKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExibirItemAtual;
  end;
end;

{ ============================================================================
  CONTROLES DE TRANSPORTE DO PREVIEW (COM MARK IN / MARK OUT VISUAL)
  ============================================================================ }

procedure TFormMaterias.btnPlayPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo = 'VIDEO' then
  begin
    if not FPreviewVideoAberto then
      IniciarPlayerPreview(FCaminhoPreviewAtivo, Round(FPosSegPreview))
    else
      PausarOuContinuarPreview;
  end;
end;

procedure TFormMaterias.btnStopPrevClick(Sender: TObject);
var
  StopPos: Double;
  StopPathLocal: string;
begin
  if FMarkInPreview > 0 then
    StopPos := FMarkInPreview
  else
    StopPos := 0;

  if FTipoPreviewAtivo = 'VIDEO' then
  begin
    FPosSegPreview := StopPos;
    if FPreviewVideoAberto and (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    begin
      FDSPlayerPreview.Pause;
      FDSPlayerPreview.SetPosicaoSeg(StopPos);
      FEstaTocandoPreview := False;
      btnPlayPrev.Caption := '> Play';
    end
    else
    begin
      PararPlayerPreview;
      if ArquivoExisteFast(FCaminhoPreviewAtivo) then
      begin
        if NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, StopPathLocal) then
          CarregarPreviewVideoPausado(StopPathLocal, StopPos)
        else
          DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, True, False);
      end
      else
        DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, False, False);
    end;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  end
  else
  begin
    PararPlayerPreview;
    FPosSegPreview := StopPos;
  end;
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnReinicPrevClick(Sender: TObject);
begin
  if FMarkInPreview > 0 then
    DefinirPosicaoPreview(FMarkInPreview)
  else
    DefinirPosicaoPreview(0);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnPrevRew5Click(Sender: TObject);
begin
  DefinirPosicaoPreview(FPosSegPreview - 5);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnPrevFwd5Click(Sender: TObject);
begin
  DefinirPosicaoPreview(FPosSegPreview + 5);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.pbScrubPreviewPaint(Sender: TObject);
var
  C: TCanvas;
  R, ProgR: TRect;
  Pct: Double;
  ThumbX, InX, OutX: Integer;
begin
  C := pbScrubPreview.Canvas;
  R := pbScrubPreview.ClientRect;

  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(R);

  DrawSmoothRoundRect(C, Rect(0, 3, R.Right, R.Bottom - 3), 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);

  if (FDurSegPreview > 0) and ((FMarkInPreview > 0) or (FMarkOutPreview > 0)) then
  begin
    InX := 0;
    OutX := R.Right;
    if FMarkInPreview > 0 then
      InX := EnsureRange(Round((FMarkInPreview / FDurSegPreview) * R.Right), 0, R.Right);
    if (FMarkOutPreview > 0) and (FMarkOutPreview <= FDurSegPreview) then
      OutX := EnsureRange(Round((FMarkOutPreview / FDurSegPreview) * R.Right), 0, R.Right);
    if OutX > InX then
      DrawSmoothRoundRect(C, Rect(InX, 2, OutX, R.Bottom - 2), 3, RGB(14, 116, 144), RGB(56, 189, 248), 1);
  end;

  Pct := 0;
  if FDurSegPreview > 0 then
    Pct := FPosSegPreview / FDurSegPreview;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;

  ThumbX := Round(Pct * (R.Right - 12)) + 6;
  if Pct > 0 then
  begin
    ProgR := Rect(0, 3, ThumbX, R.Bottom - 3);
    DrawSmoothRoundRect(C, ProgR, 4, RGB(217, 119, 6), clNone, 0);
  end;

  if (FDurSegPreview > 0) and (FMarkInPreview > 0) then
  begin
    InX := EnsureRange(Round((FMarkInPreview / FDurSegPreview) * (R.Right - 4)) + 2, 2, R.Right - 2);
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(InX - 1, 0, InX + 2, R.Bottom));
    C.FillRect(Rect(InX, 0, InX + 5, 2));
    C.FillRect(Rect(InX, R.Bottom - 2, InX + 5, R.Bottom));
  end;
  if (FDurSegPreview > 0) and (FMarkOutPreview > 0) then
  begin
    OutX := EnsureRange(Round((FMarkOutPreview / FDurSegPreview) * (R.Right - 4)) + 2, 2, R.Right - 2);
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(OutX - 1, 0, OutX + 2, R.Bottom));
    C.FillRect(Rect(OutX - 4, 0, OutX + 1, 2));
    C.FillRect(Rect(OutX - 4, R.Bottom - 2, OutX + 1, R.Bottom));
  end;

  DrawSmoothRoundRect(C, Rect(ThumbX - 6, 1, ThumbX + 6, R.Bottom - 1), 6, clWhite, RGB(217, 119, 6), 1);
end;

procedure TFormMaterias.pbScrubPreviewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDraggingScrubPrev := True;
    SetCaptureControl(pbScrubPreview);
    if (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
    begin
      DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
      lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
      pbScrubPreview.Invalidate;
    end;
  end
  else if (Button = mbRight) and (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
  begin
    if ssShift in Shift then
    begin
      DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
      FMarkOutPreview := FPosSegPreview;
      btnMarkOutPrevClick(Self);
    end
    else
    begin
      DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
      btnMarkInPrevClick(Self);
    end;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  end;
end;

procedure TFormMaterias.pbScrubPreviewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FDraggingScrubPrev and (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
  begin
    DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end;
end;

procedure TFormMaterias.pbScrubPreviewMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDraggingScrubPrev then
  begin
    FDraggingScrubPrev := False;
    if GetCaptureControl = pbScrubPreview then
      SetCaptureControl(nil);
    if (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
    begin
      DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
      lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
      pbScrubPreview.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.tbVolPreviewChange(Sender: TObject);
begin
  DefinirVolumePreview(tbVolPreview.Position);
end;

{ ============================================================================
  CONTROLES DE TRANSPORTE DO PROGRAM (SINCRONIZADOS COM TELAO E ESPELHO GPU)
  ============================================================================ }

procedure TFormMaterias.pbScrubProgramPaint(Sender: TObject);
var
  C: TCanvas;
  R, ProgR: TRect;
  Pct, DurSeg, PosSeg: Double;
  ThumbX, InX, OutX: Integer;
begin
  C := pbScrubProgram.Canvas;
  R := pbScrubProgram.ClientRect;

  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(R);

  DrawSmoothRoundRect(C, Rect(0, 3, R.Right, R.Bottom - 3), 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);

  DurSeg := 0;
  Pct := 0;
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    PosSeg := FormExibicao.ObterPosicaoSegundos;
    if DurSeg > 0 then
      Pct := PosSeg / DurSeg;
  end;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;

  if (DurSeg > 0) and ((FMarkInProgram > 0) or (FMarkOutProgram > 0)) then
  begin
    InX := 0;
    OutX := R.Right;
    if FMarkInProgram > 0 then
      InX := Round((FMarkInProgram / DurSeg) * R.Right);
    if (FMarkOutProgram > 0) and (FMarkOutProgram <= DurSeg) then
      OutX := Round((FMarkOutProgram / DurSeg) * R.Right);
    if OutX > InX then
      DrawSmoothRoundRect(C, Rect(InX, 2, OutX, R.Bottom - 2), 3, RGB(6, 78, 59), RGB(52, 211, 153), 1);
  end;

  ThumbX := Round(Pct * (R.Right - 12)) + 6;
  if Pct > 0 then
  begin
    ProgR := Rect(0, 3, ThumbX, R.Bottom - 3);
    DrawSmoothRoundRect(C, ProgR, 4, RGB(5, 150, 105), clNone, 0);
  end;

  if (DurSeg > 0) and (FMarkInProgram > 0) then
  begin
    InX := Round((FMarkInProgram / DurSeg) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(InX - 1, 0, InX + 2, R.Bottom));
  end;
  if (DurSeg > 0) and (FMarkOutProgram > 0) then
  begin
    OutX := Round((FMarkOutProgram / DurSeg) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(OutX - 1, 0, OutX + 2, R.Bottom));
  end;

  DrawSmoothRoundRect(C, Rect(ThumbX - 6, 1, ThumbX + 6, R.Bottom - 1), 6, clWhite, RGB(5, 150, 105), 1);
end;

procedure TFormMaterias.pbScrubProgramMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DurSeg, NovaPos: Double;
begin
  if (Button = mbLeft) and (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FDraggingScrubProg := True;
    SetCaptureControl(pbScrubProgram);
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    if (DurSeg > 0) and (pbScrubProgram.Width > 0) then
    begin
      NovaPos := (X / pbScrubProgram.Width) * DurSeg;
      FormExibicao.DefinirPosicao(NovaPos);
      ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(NovaPos)));
      pbScrubProgram.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.pbScrubProgramMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  DurSeg, NovaPos: Double;
begin
  if FDraggingScrubProg and (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    if (DurSeg > 0) and (pbScrubProgram.Width > 0) then
    begin
      NovaPos := (X / pbScrubProgram.Width) * DurSeg;
      FormExibicao.DefinirPosicao(NovaPos);
      ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(NovaPos)));
      pbScrubProgram.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.pbScrubProgramMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FDraggingScrubProg := False;
  if GetCaptureControl = pbScrubProgram then
    SetCaptureControl(nil);
end;

procedure TFormMaterias.btnPlayPauseVideoClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    if FormExibicao.EstaReproduzindo then
    begin
      FormExibicao.PausarVideo;
      ComandoEspelhoProgramLocal('pause');
      btnPlayPauseVideo.Caption := '> Reproduzir';
    end
    else
    begin
      FormExibicao.ContinuarVideo;
      ComandoEspelhoProgramLocal('pause');
      btnPlayPauseVideo.Caption := '|| Pausar';
    end;
    pbScrubProgram.Invalidate;
  end
  else
    ExibirItemAtual;
end;

procedure TFormMaterias.btnStopVideoClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.PararVideo;
    ComandoEspelhoProgramLocal('seek 0');
    ComandoEspelhoProgramLocal('pause');
    btnPlayPauseVideo.Caption := '> Reproduzir';
    lblTimeProgram.Caption := '00:00:00 / ' + FormExibicao.ObterDuracaoTexto + ' / 00:00:00';
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnReinicProgClick(Sender: TObject);
var
  InitPos: Double;
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    if FMarkInProgram > 0 then
      InitPos := FMarkInProgram
    else
      InitPos := 0;
    FormExibicao.DefinirPosicao(InitPos);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(InitPos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnRetroceder10Click(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarPosicao(-10);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(FormExibicao.ObterPosicaoSegundos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnAvancar10Click(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarPosicao(10);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(FormExibicao.ObterPosicaoSegundos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.tbVolumeVideoChange(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.DefinirVolume(tbVolumeVideo.Position);
end;

procedure TFormMaterias.btnMudoVideoClick(Sender: TObject);
begin
  if FormExibicao <> nil then
  begin
    FormExibicao.AlternarMudo;
    if FormExibicao.EstaMudo then
      btnMudoVideo.Caption := 'Mudo'
    else
      btnMudoVideo.Caption := 'Som';
  end;
end;

procedure TFormMaterias.tbPosicaoVideoChange(Sender: TObject);
begin
end;

{ ============================================================================
  DECK MULTIFUNCAO (CARDS DE ENTRADAS, PLAYLIST VMIX, MIXER DE AUDIO, GRADE)
  ============================================================================ }

procedure TFormMaterias.SetViewMode(AMode: TDeckViewMode);
begin
  FViewMode := AMode;
  pnlCardsDeck.Visible := (AMode = dvmCards);
  if pnlPlaylistDeck <> nil then
    pnlPlaylistDeck.Visible := (AMode = dvmPlaylist);
  pnlMixerDeck.Visible := (AMode = dvmMixer);
  pnlGradeDeck.Visible := (AMode = dvmGrade);

  btnAbaInputs.ButtonStyle := wbsSecondary;
  if btnAbaPlaylist <> nil then
    btnAbaPlaylist.ButtonStyle := wbsAmber;
  btnAbaMixer.ButtonStyle := wbsSecondary;
  btnAbaGrade.ButtonStyle := wbsSecondary;

  case AMode of
    dvmCards:
      begin
        btnAbaInputs.ButtonStyle := wbsPrimary;
        pbCards.Invalidate;
      end;
    dvmPlaylist:
      begin
        if btnAbaPlaylist <> nil then
          btnAbaPlaylist.ButtonStyle := wbsPrimary;
        if pbPlaylist <> nil then
          pbPlaylist.Invalidate;
      end;
    dvmMixer:
      begin
        btnAbaMixer.ButtonStyle := wbsPrimary;
        pbAudioMixer.Invalidate;
      end;
    dvmGrade:
      begin
        btnAbaGrade.ButtonStyle := wbsPrimary;
        grdMaterias.Invalidate;
      end;
  end;
end;

procedure TFormMaterias.btnAbaInputsClick(Sender: TObject);
begin
  SetViewMode(dvmCards);
end;

procedure TFormMaterias.btnAbaPlaylistClick(Sender: TObject);
begin
  SetViewMode(dvmPlaylist);
end;

procedure TFormMaterias.btnAbaMixerClick(Sender: TObject);
begin
  SetViewMode(dvmMixer);
end;

procedure TFormMaterias.btnAbaGradeClick(Sender: TObject);
begin
  SetViewMode(dvmGrade);
end;

procedure CalcularGeometriaCard(const CardR: TRect;
  out GearR, QuickR, CutR, RateR, AutoR, AudioR: TRect);
begin
  GearR := Rect(CardR.Right - 22, CardR.Top + 3, CardR.Right - 4, CardR.Top + 19);
  QuickR := Rect(CardR.Left + 6, CardR.Bottom - 46, CardR.Left + 56, CardR.Bottom - 27);
  CutR := Rect(CardR.Left + 59, CardR.Bottom - 46, CardR.Left + 99, CardR.Bottom - 27);
  RateR := Rect(CardR.Left + 102, CardR.Bottom - 46, CardR.Left + 152, CardR.Bottom - 27);
  AutoR := Rect(CardR.Left + 155, CardR.Bottom - 46, CardR.Right - 6, CardR.Bottom - 27);
  AudioR := Rect(CardR.Left + 148, CardR.Bottom - 24, CardR.Right - 6, CardR.Bottom - 5);
end;

function CalcularRectOvlCard(const CardR: TRect; Ch: Integer): TRect;
var
  X: Integer;
begin
  X := CardR.Left + 6 + ((Ch - 1) * 35);
  Result := Rect(X, CardR.Bottom - 24, X + 32, CardR.Bottom - 5);
end;

procedure TFormMaterias.AbrirConfigEntradaPorCacheIdx(AIdxCache: Integer);
var
  Changed, WasAudioActive, WasWeb: Boolean;
  EditedId, NewIdx: Integer;
  OldUrl, NewUrl: string;
  Prof: TInputProProfile;
begin
  if (AIdxCache < 0) or (AIdxCache > High(FListaCache)) then Exit;
  EditedId := FListaCache[AIdxCache].ID;
  OldUrl := Trim(FListaCache[AIdxCache].Caminho);
  WasWeb := IsWebBrowserSpec(OldUrl);
  if not ExecutarDialogoInputSettingsVMix(EditedId,
    FListaCache[AIdxCache].Titulo, FListaCache[AIdxCache].Tipo,
    FListaCache[AIdxCache].Caminho, Changed) then
    Exit;

  if Changed then
  begin
    WasAudioActive := (FIdProgramAtivo > 0) and (FIdProgramAtivo = EditedId);
    if WasWeb and (dmDados <> nil) and dmDados.qrMaterias.Active then
      dmDados.qrMaterias.Refresh;
    SincronizarCacheMaterias;
    AtualizarPreviewItem;
    if WasAudioActive and (FormExibicao <> nil) then
    begin
      Prof := LoadInputProProfile(EditedId);
      FormExibicao.AplicarInputProProfile(Prof);
      NewIdx := ObterIndiceCachePorId(EditedId);
      if WasWeb and FormExibicao.WebBrowserAtivo and (NewIdx >= 0) then
      begin
        NewUrl := Trim(FListaCache[NewIdx].Caminho);
        FCaminhoProgramAtivo := NewUrl;
        if (NewUrl <> '') and (not SameText(ExtractWebBrowserUrl(NewUrl), ExtractWebBrowserUrl(OldUrl))) then
          FormExibicao.NavegarWebBrowser(NewUrl);
        AtualizarBarraWebBrowserProgram;
      end
      else if (NewIdx >= 0) and SameText(FListaCache[NewIdx].Tipo, 'IMAGEM') and ArquivoExisteFast(FListaCache[NewIdx].Caminho) then
        FormExibicao.ExibirImagem(FListaCache[NewIdx].Caminho);
    end;
    InvalidarDeckAtivo;
    PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.btnCardSettingsClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx < 0 then Idx := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
  if (Idx < 0) and (Length(FListaCache) > 0) then Idx := 0;
  AbrirConfigEntradaPorCacheIdx(Idx);
end;

procedure TFormMaterias.btnCardAddInputClick(Sender: TObject);
var
  SubTipo, Spec, Titulo, DbTipo: string;
  Ordem, DurSeg, NewId: Integer;
  BrowserCfg: TInputBrowserCfg;
  Prof: TInputProProfile;
begin
  if not ExecutarDialogoAddInputVMix(SubTipo, Spec, Titulo) then Exit;
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) then Exit;

  if SameText(SubTipo, 'IMAGEM') then DbTipo := 'IMAGEM'
  else if SameText(SubTipo, 'VIDEO') then DbTipo := 'VIDEO'
  else if SameText(SubTipo, 'AUDIO') then DbTipo := 'AUDIO'
  else DbTipo := 'CAPTURA';

  Ordem := dmDados.qrMaterias.RecordCount + 1;
  dmDados.qrMaterias.Insert;
  if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
    dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
  NewId := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
  dmDados.qrMaterias.FieldByName('TITULO').AsString := Copy(Titulo, 1, 100);
  dmDados.qrMaterias.FieldByName('TIPO').AsString := DbTipo;
  dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(Spec, 1, 300);
  dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
  dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
  if dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil then
    dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString := SubTipo;
  if dmDados.qrMaterias.FindField('DISPOSITIVO_ID') <> nil then
    dmDados.qrMaterias.FieldByName('DISPOSITIVO_ID').AsString := Copy(Spec, 1, 300);
  if dmDados.qrMaterias.FindField('VOLUME') <> nil then
    dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
  if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
    dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
  if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
    dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
  if (DbTipo = 'VIDEO') and (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) then
  begin
    DurSeg := ObterDuracaoCachePorID(NewId, Spec);
    if DurSeg > 0 then
      dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger := DurSeg;
  end;
  dmDados.qrMaterias.Post;
  dmDados.IB_Transaction1.CommitRetaining;

  if (NewId > 0) and ObterUltimoBrowserCfgAddInput(BrowserCfg) then
  begin
    Prof := LoadInputProProfile(NewId);
    Prof.Browser := BrowserCfg;
    SaveInputProProfile(Prof);
  end;

  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.pbCardsPaint(Sender: TObject);
var
  C: TCanvas;
  R, CardR, ThumbR, GearR, QuickR, CutR, RateR, AutoR, AudioR, BtnR, TempR, ScrollR: TRect;
  I, Ch, CardW, CardH, Gap, CurX, CurY, TagLeft, ShownCount, MaxScroll, BarH, BarY: Integer;
  Titulo, Tipo, BadgeStr, RateStr, BusStr: string;
  IsPreview, IsProgram, OvlAtivo, AutoItem: Boolean;
  BorderCol, BadgeCol, OvlBg, OvlBorder: TColor;
begin
  C := pbCards.Canvas;
  R := pbCards.ClientRect;

  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  if Length(FListaCache) = 0 then
  begin
    FCardsContentH := 0;
    C.Font.Name := 'Inter';
    C.Font.Size := 10;
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    TempR := R;
    DrawText(C.Handle, 'NENHUMA ENTRADA CADASTRADA. ARRASTE V'#205'DEOS/IMAGENS AQUI OU CLIQUE EM "+ ADD INPUT".',
      -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    DesenharOverlayDropZone(C, R);
    Exit;
  end;

  CardW := 224;
  CardH := 156;
  Gap := 12;
  CurX := 12;
  CurY := 10 - FCardsScrollY;
  ShownCount := 0;

  for I := 0 to High(FListaCache) do
  begin
    if not ItemPassaFiltro(FListaCache[I]) then Continue;
    Inc(ShownCount);

    Titulo := FListaCache[I].Titulo;
    Tipo := FListaCache[I].Tipo;

    IsProgram := (FIdProgramAtivo > 0) and (FListaCache[I].ID = FIdProgramAtivo);
    IsPreview := (FIdPreviewAtivo > 0) and (FListaCache[I].ID = FIdPreviewAtivo);
    AutoItem  := FListaCache[I].AutoNext or FAutoNextAtivo;

    CardR := Rect(CurX, CurY, CurX + CardW, CurY + CardH);
    CalcularGeometriaCard(CardR, GearR, QuickR, CutR, RateR, AutoR, AudioR);

    if (CardR.Bottom >= 0) and (CardR.Top <= R.Bottom) then
    begin
      if FDraggingCard and (FDragCardOverIdx = I) and (FDragCardFromIdx <> I) then
      begin
        BorderCol := RGB(56, 189, 248);
        BadgeCol  := RGB(2, 132, 199);
      end
      else if IsProgram then
      begin
        BorderCol := RGB(5, 150, 105);
        BadgeCol  := RGB(5, 150, 105);
      end
      else if IsPreview then
      begin
        BorderCol := RGB(217, 119, 6);
        BadgeCol  := RGB(217, 119, 6);
      end
      else if not FListaCache[I].ArquivoOk then
      begin
        BorderCol := RGB(185, 28, 28);
        BadgeCol  := RGB(69, 10, 10);
      end
      else
      begin
        BorderCol := RGB(39, 51, 74);
        BadgeCol  := RGB(30, 41, 59);
      end;

      DrawSmoothRoundRect(C, CardR, 8, RGB(15, 23, 42), BorderCol, 2);
      DrawSmoothRoundRect(C, Rect(CardR.Left + 2, CardR.Top + 2, CardR.Right - 2, CardR.Top + 22),
        6, BadgeCol, clNone, 0);

      C.Font.Name := 'Inter';
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      TempR := Rect(CardR.Left + 6, CardR.Top + 4, CardR.Right - 58, CardR.Top + 20);
      DrawText(C.Handle, PChar(Format('%d '#149' %s', [I + 1, Titulo])), -1,
        TempR, DT_LEFT or DT_SINGLELINE or DT_END_ELLIPSIS);

      TempR := Rect(CardR.Right - 56, CardR.Top + 4, GearR.Left - 3, CardR.Top + 20);
      if IsProgram then
        DrawText(C.Handle, 'LIVE', -1, TempR, DT_RIGHT or DT_SINGLELINE)
      else if IsPreview then
        DrawText(C.Handle, 'PRV', -1, TempR, DT_RIGHT or DT_SINGLELINE);

      { Botao Configuracao da Entrada (Engrenagem vMix 29) }
      DrawSmoothRoundRect(C, GearR, 3, RGB(15, 23, 42), RGB(71, 85, 105), 1);
      C.Font.Size := 7;
      C.Font.Color := RGB(203, 213, 225);
      TempR := GearR;
      DrawText(C.Handle, 'CFG', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      { Thumbnail Box }
      ThumbR := Rect(CardR.Left + 8, CardR.Top + 26, CardR.Right - 8, CardR.Bottom - 50);
      DrawSmoothRoundRect(C, ThumbR, 4, RGB(10, 15, 28), RGB(30, 41, 59), 1);

      if (FListaCache[I].ThumbBmp <> nil) and (FListaCache[I].ThumbBmp.Width > 0) then
      begin
        DesenharBitmapProporcional(C, Rect(ThumbR.Left + 2, ThumbR.Top + 2, ThumbR.Right - 2, ThumbR.Bottom - 2),
          FListaCache[I].ThumbBmp);

        TempR := Rect(ThumbR.Right - 56, ThumbR.Bottom - 16, ThumbR.Right - 3, ThumbR.Bottom - 2);
        DrawSmoothRoundRect(C, TempR, 3, RGB(15, 23, 42), RGB(51, 65, 85), 1);
        C.Font.Size := 7;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(248, 250, 252);
        C.Brush.Style := bsClear;
        if Tipo = 'VIDEO' then
          DrawText(C.Handle, PChar(FormatarTempoSegundos(FListaCache[I].DuracaoSeg)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
        else if Tipo = 'AUDIO' then
          DrawText(C.Handle, 'AUDIO', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
        else
          DrawText(C.Handle, 'IMAGEM', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end
      else
      begin
        C.Font.Size := 8;
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(100, 116, 139);
        TempR := ThumbR;
        if Tipo = 'VIDEO' then
          DrawText(C.Handle, PChar('[ V'#205'DEO GPU '#149' ' + FormatarTempoCurto(FListaCache[I].DuracaoSeg) + ' ]'), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
        else if FListaCache[I].FonteSubTipo = 'TITULO_GT' then
          DrawText(C.Handle, '[ GT TITLE / CG ]', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
        else if (FListaCache[I].FonteSubTipo = 'WEB_BROWSER') or IsWebBrowserSpec(FListaCache[I].Caminho) then
        begin
          DrawSmoothRoundRect(C, Rect(ThumbR.Left + 8, ThumbR.Top + 10, ThumbR.Left + 46, ThumbR.Top + 26),
            3, RGB(14, 116, 144), RGB(56, 189, 248), 1);
          C.Font.Size := 7; C.Font.Color := clWhite; C.Brush.Style := bsClear;
          TempR := Rect(ThumbR.Left + 8, ThumbR.Top + 10, ThumbR.Left + 46, ThumbR.Top + 26);
          DrawText(C.Handle, 'WEB', 3, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
          C.Font.Size := 8; C.Font.Color := RGB(56, 189, 248);
          TempR := Rect(ThumbR.Left + 8, ThumbR.Top + 32, ThumbR.Right - 8, ThumbR.Bottom - 8);
          DrawText(C.Handle, PChar(ExtractWebBrowserHostLabel(FListaCache[I].Caminho)),
            -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
        end
        else if Tipo = 'CAPTURA' then
          DrawText(C.Handle, PChar('[ ' + FListaCache[I].FonteSubTipo + ' LIVE ]'), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
        else
          DrawText(C.Handle, '[ IMAGEM ]', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;

      if not FListaCache[I].ArquivoOk then
      begin
        TempR := Rect(ThumbR.Left + 3, ThumbR.Top + 3, ThumbR.Left + 58, ThumbR.Top + 17);
        DrawSmoothRoundRect(C, TempR, 3, RGB(185, 28, 28), RGB(248, 113, 113), 1);
        C.Font.Size := 7; C.Font.Style := [fsBold]; C.Font.Color := clWhite; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'OFFLINE', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;

      { Badges de Mark In/Out + FX Color/Crop + Chroma Keying no rodape da miniatura }
      TagLeft := ThumbR.Left + 3;
      if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
      begin
        BadgeStr := Format('%s-%s', [FormatarTempoCurto(FListaCache[I].MarkInSeg),
          FormatarTempoCurto(FListaCache[I].MarkOutSeg)]);
        TempR := Rect(TagLeft, ThumbR.Bottom - 16, TagLeft + 62, ThumbR.Bottom - 2);
        DrawSmoothRoundRect(C, TempR, 3, RGB(14, 116, 144), RGB(56, 189, 248), 1);
        C.Font.Size := 7;
        C.Font.Style := [fsBold];
        C.Font.Color := clWhite;
        C.Brush.Style := bsClear;
        DrawText(C.Handle, PChar(BadgeStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        Inc(TagLeft, 65);
      end;
      if FListaCache[I].HasProFx then
      begin
        TempR := Rect(TagLeft, ThumbR.Bottom - 16, TagLeft + 24, ThumbR.Bottom - 2);
        DrawSmoothRoundRect(C, TempR, 3, RGB(180, 83, 9), RGB(245, 158, 11), 1);
        C.Font.Size := 7; C.Font.Color := clWhite; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'FX', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        Inc(TagLeft, 27);
      end;
      if FListaCache[I].HasKeying then
      begin
        TempR := Rect(TagLeft, ThumbR.Bottom - 16, TagLeft + 28, ThumbR.Bottom - 2);
        DrawSmoothRoundRect(C, TempR, 3, RGB(4, 120, 87), RGB(16, 185, 129), 1);
        C.Font.Size := 7; C.Font.Color := clWhite; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'KEY', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;

      { LINHA 1 DE BOTOES DO CARD: [Quick] [Cut] [Velocidade] [Auto-Play] }
      DrawSmoothRoundRect(C, QuickR, 4, RGB(5, 150, 105), clNone, 0);
      C.Font.Size := 7; C.Font.Style := [fsBold]; C.Font.Color := clWhite; C.Brush.Style := bsClear;
      TempR := QuickR; DrawText(C.Handle, 'Quick', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      DrawSmoothRoundRect(C, CutR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
      TempR := CutR; DrawText(C.Handle, 'Cut', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      RateStr := Format('%.2fx', [FListaCache[I].VelocidadePct / 100.0]);
      if FListaCache[I].VelocidadePct <> 100 then
        DrawSmoothRoundRect(C, RateR, 4, RGB(217, 119, 6), RGB(245, 158, 11), 1)
      else
        DrawSmoothRoundRect(C, RateR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
      TempR := RateR; DrawText(C.Handle, PChar(RateStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      if AutoItem then
        DrawSmoothRoundRect(C, AutoR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
      else
        DrawSmoothRoundRect(C, AutoR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
      TempR := AutoR;
      if AutoItem then
        DrawText(C.Handle, 'Auto:ON', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
      else
        DrawText(C.Handle, 'Auto', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      { LINHA 2 DE BOTOES DO CARD: Overlay [1] [2] [3] [4] + Audio [BUS/MUTE] }
      for Ch := 1 to 4 do
      begin
        BtnR := CalcularRectOvlCard(CardR, Ch);
        OvlAtivo := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Ch) and
                    ((FormExibicao.IdMateriaOverlayCanal(Ch) = FListaCache[I].ID) or
                     ((FormExibicao.IdMateriaOverlayCanal(Ch) = 0) and SameText(FormExibicao.TituloOverlayCanal(Ch), Titulo)));
        if OvlAtivo then
        begin
          OvlBg := RGB(37, 99, 235);
          OvlBorder := RGB(96, 165, 250);
        end
        else
        begin
          OvlBg := RGB(23, 33, 53);
          OvlBorder := RGB(51, 65, 85);
        end;
        DrawSmoothRoundRect(C, BtnR, 4, OvlBg, OvlBorder, 1);
        TempR := BtnR;
        DrawText(C.Handle, PChar(IntToStr(Ch)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;

      BusStr := FListaCache[I].BusDestino;
      if BusStr = '' then BusStr := 'M';
      if FListaCache[I].AudioAtivo then
      begin
        DrawSmoothRoundRect(C, AudioR, 4, RGB(20, 83, 45), RGB(34, 197, 94), 1);
        TempR := AudioR;
        DrawText(C.Handle, PChar('AUD:' + Copy(BusStr, 1, 3)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end
      else
      begin
        DrawSmoothRoundRect(C, AudioR, 4, RGB(69, 10, 10), RGB(239, 68, 68), 1);
        TempR := AudioR;
        DrawText(C.Handle, 'MUTED', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
    end;

    Inc(CurX, CardW + Gap);
    if CurX + CardW > R.Right - 14 then
    begin
      CurX := 12;
      Inc(CurY, CardH + Gap);
    end;
  end;

  if ShownCount = 0 then
  begin
    FCardsContentH := 0;
    C.Font.Name := 'Inter';
    C.Font.Size := 10;
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    TempR := R;
    DrawText(C.Handle, 'NENHUMA ENTRADA NESTA CATEGORIA. CLIQUE EM "ALL" OU "+ ADD INPUT".',
      -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end
  else
  begin
    if CurX = 12 then
      FCardsContentH := CurY + FCardsScrollY
    else
      FCardsContentH := CurY + FCardsScrollY + CardH + Gap;

    MaxScroll := Max(0, FCardsContentH - R.Bottom + 10);
    if MaxScroll > 0 then
    begin
      ScrollR := Rect(R.Right - 8, 6, R.Right - 3, R.Bottom - 6);
      DrawSmoothRoundRect(C, ScrollR, 2, RGB(20, 30, 48), clNone, 0);
      BarH := Max(24, Round(((ScrollR.Bottom - ScrollR.Top) * R.Bottom) / Max(1, FCardsContentH)));
      BarY := ScrollR.Top + Round(((ScrollR.Bottom - ScrollR.Top - BarH) * FCardsScrollY) / MaxScroll);
      DrawSmoothRoundRect(C, Rect(ScrollR.Left, BarY, ScrollR.Right, BarY + BarH),
        2, RGB(59, 130, 246), clNone, 0);
    end;
  end;

  DesenharOverlayDropZone(C, R);
end;

procedure TFormMaterias.pbCardsMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  CardW, CardH, Gap, CurX, CurY, I, Ch, NewVelPct, QuickMs: Integer;
  R, CardR, GearR, BtnQuickR, BtnCutR, BtnRateR, BtnAutoR, BtnAudioR, BtnOvlR: TRect;
  NovaVel: Double;
  NovoAuto, NovoAudio: Boolean;
  QuickSt: TVMixTransitionStyle;
  PtScr: TPoint;
begin
  if Length(FListaCache) = 0 then Exit;

  CardW := 224;
  CardH := 156;
  Gap := 12;
  CurX := 12;
  CurY := 10 - FCardsScrollY;
  R := pbCards.ClientRect;

  for I := 0 to High(FListaCache) do
  begin
    if not ItemPassaFiltro(FListaCache[I]) then Continue;

    CardR := Rect(CurX, CurY, CurX + CardW, CurY + CardH);
    if PtInRect(CardR, Point(X, Y)) then
    begin
      CalcularGeometriaCard(CardR, GearR, BtnQuickR, BtnCutR, BtnRateR, BtnAutoR, BtnAudioR);

      if PtInRect(GearR, Point(X, Y)) then
      begin
        AbrirConfigEntradaPorCacheIdx(I);
        Exit;
      end;

      if PtInRect(BtnAudioR, Point(X, Y)) then
      begin
        if Button = mbRight then
          AbrirConfigEntradaPorCacheIdx(I)
        else
        begin
          NovoAudio := not FListaCache[I].AudioAtivo;
          FListaCache[I].AudioAtivo := NovoAudio;
          FCarregando := True;
          try
            if PosicionarDatasetPorId(FListaCache[I].ID) then
            begin
              dmDados.qrMaterias.Edit;
              if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
              begin
                if NovoAudio then dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S'
                else dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N';
              end;
              dmDados.qrMaterias.Post;
              dmDados.IB_Transaction1.CommitRetaining;
            end;
          except
          end;
          FCarregando := False;
          if (FIdProgramAtivo = FListaCache[I].ID) and (FormExibicao <> nil) then
          begin
            if FormExibicao.EstaMudo <> (not NovoAudio) then FormExibicao.AlternarMudo;
            AplicarVolumeEfetivoProgram;
          end;
          pbCards.Invalidate;
          PublicarSnapshotWeb;
        end;
        Exit;
      end;

      { 1. Canais de Overlay [1..4] }
      for Ch := 1 to 4 do
      begin
        BtnOvlR := CalcularRectOvlCard(CardR, Ch);
        if PtInRect(BtnOvlR, Point(X, Y)) then
        begin
          if FormExibicao = nil then
            Application.CreateForm(TFormExibicao, FormExibicao);
          if ProjectionManager.ProgramOwner = poNone then
            FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
          FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[I].ChromaAtivo,
            FListaCache[I].ChromaCor, FListaCache[I].ChromaTol);
          FormExibicao.AlternarOverlayCanal(Ch, FListaCache[I].Titulo,
            ResolverTipoOverlay(FListaCache[I]), FListaCache[I].Caminho, FListaCache[I].ID);
          AtualizarBotoesBarraPro;
          pbCards.Invalidate;
          PublicarSnapshotWeb;
          Exit;
        end;
      end;

      { 2. Botao de Velocidade no Card [1.00x] }
      if PtInRect(BtnRateR, Point(X, Y)) then
      begin
        NovaVel := ProximaVelocidadeVMix(FListaCache[I].VelocidadePct / 100.0);
        NewVelPct := Round(NovaVel * 100);
        SalvarParametrosVMixPorId(FListaCache[I].ID, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, NewVelPct, FListaCache[I].AutoNext);
        if FIdPreviewAtivo = FListaCache[I].ID then
        begin
          FRatePreview := NovaVel;
          if btnRatePrev <> nil then btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
          if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
            FDSPlayerPreview.SetRate(FRatePreview);
        end;
        if FIdProgramAtivo = FListaCache[I].ID then
        begin
          FRateProgram := NovaVel;
          if btnRateProg <> nil then btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
          if (FormExibicao <> nil) and FormExibicao.VideoAberto then
            FormExibicao.DefinirVelocidade(FRateProgram);
        end;
        pbCards.Invalidate;
        Exit;
      end;

      { 3. Botao Auto-Play no Card [Auto] }
      if PtInRect(BtnAutoR, Point(X, Y)) then
      begin
        NovoAuto := not FListaCache[I].AutoNext;
        FAutoNextAtivo := NovoAuto;
        if chkAutoNext <> nil then chkAutoNext.Checked := NovoAuto;
        SalvarParametrosVMixPorId(FListaCache[I].ID, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, FListaCache[I].VelocidadePct, NovoAuto);
        pbCards.Invalidate;
        Exit;
      end;

      if (Button = mbLeft) and (PtInRect(BtnQuickR, Point(X, Y)) or PtInRect(BtnCutR, Point(X, Y))) then
      begin
        FSuprimirAutoLoadPreviewVideo := True;
        try
          PosicionarDatasetPorId(FListaCache[I].ID);
          AtualizarPreviewItem;
        finally
          FSuprimirAutoLoadPreviewVideo := False;
        end;
      end
      else
      begin
        PosicionarDatasetPorId(FListaCache[I].ID);
        AtualizarPreviewItem;
      end;

      if Button = mbRight then
      begin
        FContextCardIdx := I;
        if pmCardContext = nil then
          ConstruirMenuContextoCards;
        PtScr := pbCards.ClientToScreen(Point(X, Y));
        if pmCardContext <> nil then
          pmCardContext.Popup(PtScr.X, PtScr.Y);
        Exit;
      end;

      { 4. Botao Quick Play do Card (usa QuickPlayStyle/Ms do VMIX_PRO) }
      if PtInRect(BtnQuickR, Point(X, Y)) then
      begin
        QuickSt := StrToVMixTransitionStyle(G_VMixCfg.QuickPlayStyle);
        QuickMs := Max(80, G_VMixCfg.QuickPlayMs);
        ExecutarTransicaoComEstilo(QuickSt, QuickMs);
        pbCards.Invalidate;
        Exit;
      end;

      { 5. Botao Cut do Card }
      if PtInRect(BtnCutR, Point(X, Y)) then
      begin
        btnCutClick(Self);
        pbCards.Invalidate;
        Exit;
      end;

      { Inicia candidato a Drag-and-Drop de reordenacao do Card (MEL-02) }
      if Button = mbLeft then
      begin
        FDragCardFromIdx := I;
        FDragCardOverIdx := I;
        FDragCardStartPt := Point(X, Y);
        FDraggingCard := False;
        SetCaptureControl(pbCards);
      end;

      pbCards.Invalidate;
      Exit;
    end;

    Inc(CurX, CardW + Gap);
    if CurX + CardW > R.Right - 14 then
    begin
      CurX := 12;
      Inc(CurY, CardH + Gap);
    end;
  end;
end;

function TFormMaterias.HitTestCardIndex(X, Y: Integer; out ACardR: TRect): Integer;
var
  CardW, CardH, Gap, CurX, CurY, I: Integer;
  R: TRect;
begin
  Result := -1;
  ACardR := Rect(0, 0, 0, 0);
  if (pbCards = nil) or (Length(FListaCache) = 0) then Exit;
  CardW := 224;
  CardH := 156;
  Gap := 12;
  CurX := 12;
  CurY := 10 - FCardsScrollY;
  R := pbCards.ClientRect;
  for I := 0 to High(FListaCache) do
  begin
    if not ItemPassaFiltro(FListaCache[I]) then Continue;
    ACardR := Rect(CurX, CurY, CurX + CardW, CurY + CardH);
    if PtInRect(ACardR, Point(X, Y)) then
    begin
      Result := I;
      Exit;
    end;
    Inc(CurX, CardW + Gap);
    if CurX + CardW > R.Right - 14 then
    begin
      CurX := 12;
      Inc(CurY, CardH + Gap);
    end;
  end;
end;

procedure TFormMaterias.pbCardsMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  HoverIdx: Integer;
  DummyR: TRect;
begin
  if FDragCardFromIdx < 0 then Exit;
  if not (ssLeft in Shift) then
  begin
    pbCardsMouseUp(Sender, mbLeft, Shift, X, Y);
    Exit;
  end;
  if (not FDraggingCard) and ((Abs(X - FDragCardStartPt.X) > 8) or (Abs(Y - FDragCardStartPt.Y) > 8)) then
  begin
    FDraggingCard := True;
    pbCards.Cursor := crDrag;
  end;
  if FDraggingCard then
  begin
    HoverIdx := HitTestCardIndex(X, Y, DummyR);
    if HoverIdx <> FDragCardOverIdx then
    begin
      FDragCardOverIdx := HoverIdx;
      pbCards.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.pbCardsMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  FromIdx, ToIdx: Integer;
  DummyR: TRect;
begin
  if GetCaptureControl = pbCards then
    SetCaptureControl(nil);
  pbCards.Cursor := crDefault;
  FromIdx := FDragCardFromIdx;
  ToIdx := HitTestCardIndex(X, Y, DummyR);
  FDragCardFromIdx := -1;
  FDragCardOverIdx := -1;
  if FDraggingCard then
  begin
    FDraggingCard := False;
    if (FromIdx >= 0) and (ToIdx >= 0) and (FromIdx <> ToIdx) then
      ReordenarCardPorDrag(FromIdx, ToIdx)
    else
      pbCards.Invalidate;
  end;
end;

procedure TFormMaterias.ReordenarCardPorDrag(AFromIdx, AToIdx: Integer);
var
  Ids: array of Integer;
  I, N, MovedId: Integer;
begin
  EnterCriticalSection(FCacheLock);
  try
    N := Length(FListaCache);
    if (AFromIdx < 0) or (AFromIdx >= N) or (AToIdx < 0) or (AToIdx >= N) or (AFromIdx = AToIdx) then
      Exit;

    SetLength(Ids, N);
    for I := 0 to N - 1 do
      Ids[I] := FListaCache[I].ID;
    MovedId := Ids[AFromIdx];
    if AFromIdx < AToIdx then
    begin
      for I := AFromIdx to AToIdx - 1 do
        Ids[I] := Ids[I + 1];
    end
    else
    begin
      for I := AFromIdx downto AToIdx + 1 do
        Ids[I] := Ids[I - 1];
    end;
    Ids[AToIdx] := MovedId;
  finally
    LeaveCriticalSection(FCacheLock);
  end;

  FCarregando := True;
  try
    for I := 0 to N - 1 do
      dmDados.ExecutarComandoSQL(Format('UPDATE MATERIAS SET ORDEM = %d WHERE ID_MATERIA = %d',
        [I + 1, Ids[I]]));
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Close;
    dmDados.qrMaterias.Open;
  finally
    FCarregando := False;
  end;

  SincronizarCacheMaterias;
  PosicionarDatasetPorId(MovedId);
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.ConstruirMenuContextoCards;
  procedure AddItem(const ACap: string; ATag: Integer);
  var
    MI: TMenuItem;
  begin
    MI := TMenuItem.Create(pmCardContext);
    MI.Caption := ACap;
    MI.Tag := ATag;
    MI.OnClick := OnCardCtxAction;
    pmCardContext.Items.Add(MI);
  end;
begin
  if pmCardContext <> nil then Exit;
  pmCardContext := TPopupMenu.Create(Self);
  AddItem('Carregar no Preview', 1);
  AddItem('Transicao Take para o Ar', 2);
  AddItem('Corte Seco (Cut) para o Ar', 3);
  AddItem('-', 0);
  AddItem('Alternar Overlay 1 (PIP Inf. Dir)', 11);
  AddItem('Alternar Overlay 2 (PIP Sup. Dir)', 12);
  AddItem('Alternar Overlay 3 (Lower-Third GC)', 13);
  AddItem('Alternar Overlay 4 (PIP Sup. Esq)', 14);
  AddItem('-', 0);
  AddItem('Configuracoes Pro da Entrada (Cor / Crop / Key / Triggers)...', 20);
  AddItem('Capturar Quadro Atual como Miniatura', 21);
  AddItem('Duplicar Entrada', 22);
  AddItem('Renomear Entrada...', 23);
  AddItem('Relocalizar Arquivo Ausente...', 24);
  AddItem('Verificar Saude / Relocalizar Pasta em Lote...', 25);
  AddItem('Enviar para Agenda do Culto', 26);
  AddItem('-', 0);
  AddItem('Remover Entrada', 30);
end;

procedure TFormMaterias.OnCardCtxAction(Sender: TObject);
var
  ActTag, Idx, Ch, NewId, KeyIdx: Integer;
  NovoTit, NovoArq, ChaveThumb: string;
  Dlg: TOpenDialog;
  Prof: TInputProProfile;
  SnapThumb: TBitmap;
begin
  if not (Sender is TComponent) then Exit;
  ActTag := TComponent(Sender).Tag;
  Idx := FContextCardIdx;
  if (Idx < 0) or (Idx > High(FListaCache)) then Exit;

  case ActTag of
    1:
      begin
        PosicionarDatasetPorId(FListaCache[Idx].ID);
        AtualizarPreviewItem;
        InvalidarDeckAtivo;
      end;
    2:
      begin
        PosicionarDatasetPorId(FListaCache[Idx].ID);
        AtualizarPreviewItem;
        btnFadeClick(Self);
      end;
    3:
      begin
        PosicionarDatasetPorId(FListaCache[Idx].ID);
        AtualizarPreviewItem;
        btnCutClick(Self);
      end;
    11..14:
      begin
        Ch := ActTag - 10;
        if FormExibicao = nil then
          Application.CreateForm(TFormExibicao, FormExibicao);
        if ProjectionManager.ProgramOwner = poNone then
          FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
        FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[Idx].ChromaAtivo,
          FListaCache[Idx].ChromaCor, FListaCache[Idx].ChromaTol);
        FormExibicao.AlternarOverlayCanal(Ch, FListaCache[Idx].Titulo,
          ResolverTipoOverlay(FListaCache[Idx]), FListaCache[Idx].Caminho, FListaCache[Idx].ID);
        AtualizarBotoesBarraPro;
        InvalidarDeckAtivo;
        PublicarSnapshotWeb;
      end;
    20:
      AbrirConfigEntradaPorCacheIdx(Idx);
    21:
      begin
        SnapThumb := nil;
        if (FIdProgramAtivo = FListaCache[Idx].ID) and (FormExibicao <> nil) then
        begin
          SnapThumb := TBitmap.Create;
          if not FormExibicao.CopiarQuadroAtualProgram(SnapThumb, 320, 180) then
            FreeAndNil(SnapThumb);
        end
        else if (FIdPreviewAtivo = FListaCache[Idx].ID) and FPreviewVideoAberto and
                (FPnlPreviewVideo <> nil) and FPnlPreviewVideo.HandleAllocated then
          SnapThumb := CapturarJanela(FPnlPreviewVideo.Handle);

        if (SnapThumb <> nil) and (SnapThumb.Width > 8) then
        begin
          ChaveThumb := MontarChaveThumb(FListaCache[Idx].ID, FListaCache[Idx].Caminho);
          KeyIdx := FThumbPaths.IndexOf(ChaveThumb);
          if KeyIdx >= 0 then
          begin
            TObject(FThumbBitmaps[KeyIdx]).Free;
            FThumbBitmaps[KeyIdx] := SnapThumb;
          end
          else
          begin
            FThumbPaths.Add(ChaveThumb);
            FThumbBitmaps.Add(SnapThumb);
          end;
          FListaCache[Idx].ThumbBmp := SnapThumb;
          InvalidarDeckAtivo;
        end
        else
        begin
          FreeAndNil(SnapThumb);
          WebAlerta('Reproduza a entrada no Preview ou no Program para capturar o quadro atual.');
        end;
      end;
    22:
      begin
        if (dmDados = nil) or (not dmDados.qrMaterias.Active) then Exit;
        NewId := dmDados.ObterProximoID('GEN_MATERIAS_ID');
        Prof := LoadInputProProfile(FListaCache[Idx].ID);
        dmDados.qrMaterias.Insert;
        dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := NewId;
        dmDados.qrMaterias.FieldByName('TITULO').AsString := Copy(FListaCache[Idx].Titulo + ' (Copia)', 1, 100);
        dmDados.qrMaterias.FieldByName('TIPO').AsString := FListaCache[Idx].Tipo;
        dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := FListaCache[Idx].Caminho;
        dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Length(FListaCache) + 1;
        dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
        if dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil then
          dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString := FListaCache[Idx].FonteSubTipo;
        if dmDados.qrMaterias.FindField('VOLUME') <> nil then
          dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := FListaCache[Idx].Volume;
        if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
        begin
          if FListaCache[Idx].AudioAtivo then dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S'
          else dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N';
        end;
        if dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil then
          dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger := FListaCache[Idx].DuracaoSeg;
        if dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil then
          dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger := FListaCache[Idx].MarkInSeg;
        if dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil then
          dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger := FListaCache[Idx].MarkOutSeg;
        if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
          dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := FListaCache[Idx].VelocidadePct;
        if dmDados.qrMaterias.FindField('BUS_DESTINO') <> nil then
          dmDados.qrMaterias.FieldByName('BUS_DESTINO').AsString := FListaCache[Idx].BusDestino;
        if dmDados.qrMaterias.FindField('GANHO_DB') <> nil then
          dmDados.qrMaterias.FieldByName('GANHO_DB').AsFloat := FListaCache[Idx].GanhoDb;
        dmDados.qrMaterias.Post;
        dmDados.IB_Transaction1.CommitRetaining;
        Prof.InputId := NewId;
        SaveInputProProfile(Prof);
        SincronizarCacheMaterias;
        PosicionarDatasetPorId(NewId);
        AtualizarPreviewItem;
        InvalidarDeckAtivo;
        PublicarSnapshotWeb;
      end;
    23:
      begin
        NovoTit := FListaCache[Idx].Titulo;
        if InputQuery('Renomear Entrada Broadcast', 'Novo nome da entrada:', NovoTit) and
           (Trim(NovoTit) <> '') then
        begin
          FCarregando := True;
          try
            if PosicionarDatasetPorId(FListaCache[Idx].ID) then
            begin
              dmDados.qrMaterias.Edit;
              dmDados.qrMaterias.FieldByName('TITULO').AsString := Copy(Trim(NovoTit), 1, 100);
              dmDados.qrMaterias.Post;
              dmDados.IB_Transaction1.CommitRetaining;
            end;
          finally
            FCarregando := False;
          end;
          SincronizarCacheMaterias;
          if FIdPreviewAtivo = FListaCache[Idx].ID then AtualizarPreviewItem;
          InvalidarDeckAtivo;
          PublicarSnapshotWeb;
        end;
      end;
    24:
      begin
        Dlg := TOpenDialog.Create(Self);
        try
          Dlg.Title := 'Relocalizar arquivo de midia para "' + FListaCache[Idx].Titulo + '"';
          Dlg.FileName := ExtractFileName(FListaCache[Idx].Caminho);
          if Dlg.Execute and FileExists(Dlg.FileName) then
          begin
            NovoArq := Dlg.FileName;
            FCarregando := True;
            try
              if PosicionarDatasetPorId(FListaCache[Idx].ID) then
              begin
                dmDados.qrMaterias.Edit;
                dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(NovoArq, 1, 300);
                dmDados.qrMaterias.Post;
                dmDados.IB_Transaction1.CommitRetaining;
              end;
            finally
              FCarregando := False;
            end;
            SincronizarCacheMaterias;
            AtualizarPreviewItem;
            InvalidarDeckAtivo;
          end;
        finally
          Dlg.Free;
        end;
      end;
    25:
      btnHealthCheckClick(Self);
    26:
      begin
        PosicionarDatasetPorId(FListaCache[Idx].ID);
        AtualizarPreviewItem;
        btnAddAgendaClick(Self);
      end;
    30:
      begin
        PosicionarDatasetPorId(FListaCache[Idx].ID);
        btnRemoverClick(Self);
      end;
  end;
end;

procedure TFormMaterias.pbCardsDblClick(Sender: TObject);
begin
  ExibirItemAtual;
end;

{ ============================================================================
  ABA PLAYLIST VMIX PRO (SEQUENCIA AUTOMATICA, REORDENACAO, CORTE, VELOCIDADE)
  ============================================================================ }

procedure TFormMaterias.pbPlaylistPaint(Sender: TObject);
var
  C: TCanvas;
  R, TopBarR, BtnR, RowR, TempR, ThumbR: TRect;
  I, Ch, RowY, RowH, RightX, OvlX, SavedDC: Integer;
  Titulo, Tipo, InfoStr, CorteStr, RateStr: string;
  IsProgram, IsPreview, AutoItem, OvlAtivo: Boolean;
  RowBg, RowBorder, StatusCol, OvlBg, OvlBorder: TColor;
begin
  C := pbPlaylist.Canvas;
  R := pbPlaylist.ClientRect;

  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  { 1. Barra de Controle Master da PlayList vMix (Topo) }
  TopBarR := Rect(12, 8, R.Right - 12, 44);
  DrawSmoothRoundRect(C, TopBarR, 8, RGB(15, 23, 42), RGB(39, 51, 74), 1);

  C.Font.Name := 'Inter';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Brush.Style := bsClear;

  { Botao 1: [> INICIAR PLAYLIST] }
  BtnR := Rect(20, 13, 162, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(5, 150, 105), RGB(16, 185, 129), 1);
  C.Font.Color := clWhite;
  TempR := BtnR;
  DrawText(C.Handle, '> INICIAR PLAYLIST', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 2: [<< ANTERIOR] }
  BtnR := Rect(168, 13, 266, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  DrawText(C.Handle, '<< ANTERIOR', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 3: [PROXIMA >>] }
  BtnR := Rect(272, 13, 376, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(37, 99, 235), RGB(59, 130, 246), 1);
  TempR := BtnR;
  DrawText(C.Handle, 'PR'#211'XIMA >>', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 4: [AUTO-PLAY SEQUENCIAL: ON/OFF] }
  BtnR := Rect(384, 13, 566, 39);
  if FAutoNextAtivo then
    DrawSmoothRoundRect(C, BtnR, 5, RGB(14, 116, 144), RGB(56, 189, 248), 1)
  else
    DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  if FAutoNextAtivo then
    DrawText(C.Handle, 'AUTO-PLAY FILA: ATIVO', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, 'AUTO-PLAY FILA: OFF', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 5: [LOOP DA FILA: ON/OFF] }
  BtnR := Rect(572, 13, 712, 39);
  if chkLoopVideo.Checked then
    DrawSmoothRoundRect(C, BtnR, 5, RGB(217, 119, 6), RGB(245, 158, 11), 1)
  else
    DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  if chkLoopVideo.Checked then
    DrawText(C.Handle, 'LOOP FILA: ATIVO', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, 'LOOP FILA: OFF', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 6: [EFEITO TRANSICAO] }
  BtnR := Rect(718, 13, 874, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(96, 165, 250), 1);
  TempR := BtnR;
  DrawText(C.Handle, PChar('TRANSI'#199#195'O: ' + UpperCase(NomeEstiloTransicao(FTransitionStyle))),
    -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 7: [LIMPAR OVERLAYS] }
  if R.Right > 1030 then
  begin
    BtnR := Rect(880, 13, Min(R.Right - 20, 1036), 39);
    DrawSmoothRoundRect(C, BtnR, 5, RGB(127, 29, 29), RGB(185, 28, 28), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'LIMPAR OVERLAYS', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;

  if Length(FListaCache) = 0 then
  begin
    C.Font.Size := 10;
    C.Font.Color := RGB(100, 116, 139);
    TempR := Rect(12, 54, R.Right - 12, R.Bottom - 12);
    DrawText(C.Handle, 'PLAYLIST VAZIA. ARRASTE V'#205'DEOS/IMAGENS AQUI OU ADICIONE ENTRADAS PARA O ROTEIRO.',
      -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    DesenharOverlayDropZone(C, Rect(0, 48, R.Right, R.Bottom));
    Exit;
  end;

  { 2. Linhas Interativas da Fila da PlayList com Scroll Vertical (INST-11) }
  RowH := 40;
  FPlaylistContentH := (Length(FListaCache) * RowH) + 8;
  if FPlaylistScrollY > Max(0, FPlaylistContentH - Max(40, R.Bottom - 54)) then
    FPlaylistScrollY := Max(0, FPlaylistContentH - Max(40, R.Bottom - 54));
  if FPlaylistScrollY < 0 then
    FPlaylistScrollY := 0;
  RowY := 52 - FPlaylistScrollY;

  SavedDC := SaveDC(C.Handle);
  try
    IntersectClipRect(C.Handle, 0, 50, R.Right, R.Bottom);
    for I := 0 to High(FListaCache) do
    begin
      if RowY > R.Bottom - 2 then Break;
      if RowY + RowH < 50 then
      begin
        Inc(RowY, RowH);
        Continue;
      end;

      Titulo := FListaCache[I].Titulo;
    Tipo := FListaCache[I].Tipo;
    IsProgram := (FIdProgramAtivo > 0) and (FListaCache[I].ID = FIdProgramAtivo);
    IsPreview := (FIdPreviewAtivo > 0) and (FListaCache[I].ID = FIdPreviewAtivo);
    AutoItem  := FListaCache[I].AutoNext or FAutoNextAtivo;

    RowR := Rect(12, RowY, R.Right - 12, RowY + RowH - 4);

    if IsProgram then
    begin
      RowBg := RGB(6, 46, 36);
      RowBorder := RGB(16, 185, 129);
      StatusCol := RGB(5, 150, 105);
    end
    else if IsPreview then
    begin
      RowBg := RGB(45, 28, 12);
      RowBorder := RGB(245, 158, 11);
      StatusCol := RGB(217, 119, 6);
    end
    else
    begin
      RowBg := RGB(15, 23, 42);
      RowBorder := RGB(39, 51, 74);
      StatusCol := RGB(51, 65, 85);
    end;

    DrawSmoothRoundRect(C, RowR, 6, RowBg, RowBorder, 1);

    { Badge #Ordem + Status }
    BtnR := Rect(RowR.Left + 6, RowR.Top + 6, RowR.Left + 92, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, StatusCol, clNone, 0);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    TempR := BtnR;
    if IsProgram then
      DrawText(C.Handle, PChar(Format('#%d '#149' NO AR', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else if IsPreview then
      DrawText(C.Handle, PChar(Format('#%d '#149' PREVIEW', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, PChar(Format('#%d '#149' NA FILA', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    { Miniatura }
    ThumbR := Rect(RowR.Left + 98, RowR.Top + 4, RowR.Left + 148, RowR.Bottom - 4);
    DrawSmoothRoundRect(C, ThumbR, 3, RGB(10, 15, 28), RGB(51, 65, 85), 1);
    if (FListaCache[I].ThumbBmp <> nil) and (FListaCache[I].ThumbBmp.Width > 0) then
      DesenharBitmapProporcional(C, Rect(ThumbR.Left + 1, ThumbR.Top + 1, ThumbR.Right - 1, ThumbR.Bottom - 1),
        FListaCache[I].ThumbBmp);

    { Botoes do lado direito da linha }
    RightX := RowR.Right - 8;

    { Canais de Overlay [OVL 1..4] }
    for Ch := 4 downto 1 do
    begin
      OvlX := RightX - 38;
      BtnR := Rect(OvlX, RowR.Top + 6, RightX, RowR.Bottom - 6);
      OvlAtivo := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Ch) and
                  ((FormExibicao.IdMateriaOverlayCanal(Ch) = FListaCache[I].ID) or
                   ((FormExibicao.IdMateriaOverlayCanal(Ch) = 0) and SameText(FormExibicao.TituloOverlayCanal(Ch), Titulo)));
      if OvlAtivo then
      begin
        OvlBg := RGB(37, 99, 235);
        OvlBorder := RGB(96, 165, 250);
      end
      else
      begin
        OvlBg := RGB(23, 33, 53);
        OvlBorder := RGB(51, 65, 85);
      end;
      DrawSmoothRoundRect(C, BtnR, 4, OvlBg, OvlBorder, 1);
      TempR := BtnR;
      DrawText(C.Handle, PChar('OV' + IntToStr(Ch)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      RightX := OvlX - 4;
    end;

    { Botao Auto-Next Individual }
    BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if AutoItem then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    if AutoItem then
      DrawText(C.Handle, 'Auto: SIM', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, 'Auto: N'#195'O', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Botao Velocidade }
    RateStr := Format('Vel %.2fx', [FListaCache[I].VelocidadePct / 100.0]);
    BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if FListaCache[I].VelocidadePct <> 100 then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(217, 119, 6), RGB(245, 158, 11), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, PChar(RateStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Badge Corte Mark In / Mark Out }
    if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
      CorteStr := Format('[%s .. %s]', [FormatarTempoCurto(FListaCache[I].MarkInSeg), FormatarTempoCurto(FListaCache[I].MarkOutSeg)])
    else
      CorteStr := '[Sem Corte]';
    BtnR := Rect(RightX - 96, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(23, 33, 53), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, PChar(CorteStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Botoes de Reordenar [Subir] [Descer] e [> Tocar] }
    BtnR := Rect(RightX - 64, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(5, 150, 105), clNone, 0);
    TempR := BtnR;
    DrawText(C.Handle, '> No Ar', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 4;

    BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'Descer', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 4;

    BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'Subir', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 8;

    { Titulo e Duracao/Subtipo Real da Materia na Linha (INST-11) }
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    if Tipo = 'VIDEO' then
      InfoStr := Format('%s   [V'#205'DEO '#149' %s]', [Titulo, FormatarTempoSegundos(FListaCache[I].DuracaoSeg)])
    else if Tipo = 'AUDIO' then
      InfoStr := Format('%s   ['#193'UDIO '#149' %s]', [Titulo, FormatarTempoSegundos(FListaCache[I].DuracaoSeg)])
    else if (FListaCache[I].FonteSubTipo = 'WEB_BROWSER') or IsWebBrowserSpec(FListaCache[I].Caminho) then
      InfoStr := Format('%s   [WEB BROWSER '#149' %s]', [Titulo, ExtractWebBrowserHostLabel(FListaCache[I].Caminho)])
    else if (FListaCache[I].FonteSubTipo = 'TITULO_GT') or (Pos('GT://', UpperCase(FListaCache[I].Caminho)) = 1) then
      InfoStr := Format('%s   [GT TITLE / CG]', [Titulo])
    else if (FListaCache[I].FonteSubTipo = 'CAMERA') or (Pos('CAMERA://', UpperCase(FListaCache[I].Caminho)) = 1) then
      InfoStr := Format('%s   [C'#194'MERA AO VIVO]', [Titulo])
    else if (FListaCache[I].FonteSubTipo = 'NDI_OMT') or (Pos('NDI://', UpperCase(FListaCache[I].Caminho)) = 1) or
            (Pos('OMT://', UpperCase(FListaCache[I].Caminho)) = 1) then
      InfoStr := Format('%s   [NDI / OMT LIVE]', [Titulo])
    else if Tipo = 'CAPTURA' then
      InfoStr := Format('%s   [CAPTURA %s]', [Titulo, FListaCache[I].FonteSubTipo])
    else
      InfoStr := Format('%s   [IMAGEM]', [Titulo]);
    TempR := Rect(RowR.Left + 156, RowR.Top + 4, RightX, RowR.Bottom - 4);
    DrawText(C.Handle, PChar(InfoStr), -1, TempR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    Inc(RowY, RowH);
    end;
  finally
    RestoreDC(C.Handle, SavedDC);
  end;

  { Barra de rolagem vertical da PlayList quando houver mais itens que a altura visivel }
  if FPlaylistContentH > (R.Bottom - 54) then
  begin
    BtnR := Rect(R.Right - 9, 52, R.Right - 4, R.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 2, RGB(20, 30, 48), clNone, 0);
    OvlX := Max(24, Round(((BtnR.Bottom - BtnR.Top) * (R.Bottom - 54)) / Max(1, FPlaylistContentH)));
    RightX := BtnR.Top + Round(((BtnR.Bottom - BtnR.Top - OvlX) * FPlaylistScrollY) /
      Max(1, FPlaylistContentH - (R.Bottom - 54)));
    DrawSmoothRoundRect(C, Rect(BtnR.Left, RightX, BtnR.Right, RightX + OvlX),
      2, RGB(59, 130, 246), clNone, 0);
  end;

  DesenharOverlayDropZone(C, Rect(0, 48, R.Right, R.Bottom));
end;

procedure TFormMaterias.pbPlaylistMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  R, RowR, BtnR: TRect;
  I, Ch, RowY, RowH, RightX, OvlX, TargetRec, NewVelPct: Integer;
  NovaVel: Double;
  NovoAuto: Boolean;
begin
  R := pbPlaylist.ClientRect;

  { 1. Cliques na Barra Superior da PlayList (Y = 8..44) }
  if (Y >= 8) and (Y <= 44) then
  begin
    { [> INICIAR PLAYLIST] }
    if PtInRect(Rect(20, 13, 162, 39), Point(X, Y)) then
    begin
      if Length(FListaCache) = 0 then Exit;
      FAutoNextAtivo := True;
      if chkAutoNext <> nil then chkAutoNext.Checked := True;
      if FIdPreviewAtivo <= 0 then
      begin
        PosicionarDatasetPorId(FListaCache[0].ID);
        AtualizarPreviewItem;
      end;
      btnFadeClick(Self);
      pbPlaylist.Invalidate;
      Exit;
    end;

    { [<< ANTERIOR] }
    if PtInRect(Rect(168, 13, 266, 39), Point(X, Y)) then
    begin
      IrParaItemPlaylist(-1);
      Exit;
    end;

    { [PROXIMA >>] }
    if PtInRect(Rect(272, 13, 376, 39), Point(X, Y)) then
    begin
      IrParaItemPlaylist(1);
      Exit;
    end;

    { [AUTO-PLAY FILA] }
    if PtInRect(Rect(384, 13, 566, 39), Point(X, Y)) then
    begin
      FAutoNextAtivo := not FAutoNextAtivo;
      if chkAutoNext <> nil then chkAutoNext.Checked := FAutoNextAtivo;
      chkAutoNextClick(Self);
      Exit;
    end;

    { [LOOP FILA] }
    if PtInRect(Rect(572, 13, 712, 39), Point(X, Y)) then
    begin
      chkLoopVideo.Checked := not chkLoopVideo.Checked;
      chkLoopVideoClick(Self);
      Exit;
    end;

    { [EFEITO TRANSICAO] }
    if PtInRect(Rect(718, 13, 874, 39), Point(X, Y)) then
    begin
      btnTransStyleClick(Self);
      Exit;
    end;

    { [LIMPAR OVERLAYS] }
    if (R.Right > 1030) and PtInRect(Rect(880, 13, Min(R.Right - 20, 1036), 39), Point(X, Y)) then
    begin
      if FormExibicao <> nil then
        FormExibicao.DesativarTodosOverlays;
      pbPlaylist.Invalidate;
      Exit;
    end;

    Exit;
  end;

  { 2. Cliques nas Linhas da Fila (considerando FPlaylistScrollY) }
  if Length(FListaCache) = 0 then Exit;
  RowH := 40;
  RowY := 52 - FPlaylistScrollY;

  for I := 0 to High(FListaCache) do
  begin
    if RowY + RowH < 50 then
    begin
      Inc(RowY, RowH);
      Continue;
    end;
    if RowY > R.Bottom - 4 then Break;
    RowR := Rect(12, RowY, R.Right - 18, RowY + RowH - 4);
    TargetRec := FListaCache[I].ID;

    if PtInRect(RowR, Point(X, Y)) then
    begin
      RightX := RowR.Right - 8;

      { Overlays 4..1 }
      for Ch := 4 downto 1 do
      begin
        OvlX := RightX - 38;
        BtnR := Rect(OvlX, RowR.Top + 6, RightX, RowR.Bottom - 6);
        if PtInRect(BtnR, Point(X, Y)) then
        begin
          if FormExibicao = nil then
            Application.CreateForm(TFormExibicao, FormExibicao);
          if ProjectionManager.ProgramOwner = poNone then
            FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
          FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[I].ChromaAtivo,
            FListaCache[I].ChromaCor, FListaCache[I].ChromaTol);
          FormExibicao.AlternarOverlayCanal(Ch, FListaCache[I].Titulo,
            ResolverTipoOverlay(FListaCache[I]), FListaCache[I].Caminho, FListaCache[I].ID);
          AtualizarBotoesBarraPro;
          pbPlaylist.Invalidate;
          PublicarSnapshotWeb;
          Exit;
        end;
        RightX := OvlX - 4;
      end;

      { Botao Auto-Next }
      BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        NovoAuto := not FListaCache[I].AutoNext;
        FAutoNextAtivo := NovoAuto;
        if chkAutoNext <> nil then chkAutoNext.Checked := NovoAuto;
        SalvarParametrosVMixPorId(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, FListaCache[I].VelocidadePct, NovoAuto);
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 6;

      { Botao Velocidade }
      BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        NovaVel := ProximaVelocidadeVMix(FListaCache[I].VelocidadePct / 100.0);
        NewVelPct := Round(NovaVel * 100);
        SalvarParametrosVMixPorId(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, NewVelPct, FListaCache[I].AutoNext);
        if FIdPreviewAtivo = TargetRec then
        begin
          FRatePreview := NovaVel;
          if btnRatePrev <> nil then btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
        end;
        if FIdProgramAtivo = TargetRec then
        begin
          FRateProgram := NovaVel;
          if btnRateProg <> nil then btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
          if (FormExibicao <> nil) and FormExibicao.VideoAberto then
            FormExibicao.DefinirVelocidade(FRateProgram);
        end;
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 6;

      { Badge Corte In/Out (seleciona no Preview) }
      BtnR := Rect(RightX - 96, RowR.Top + 6, RightX, RowR.Bottom - 6);
      RightX := BtnR.Left - 6;

      { Botao [> No Ar] }
      BtnR := Rect(RightX - 64, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        FSuprimirAutoLoadPreviewVideo := True;
        try
          PosicionarDatasetPorId(TargetRec);
          AtualizarPreviewItem;
        finally
          FSuprimirAutoLoadPreviewVideo := False;
        end;
        btnFadeClick(Self);
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 4;

      { Botao [Descer] }
      BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        MoverItemPlaylist(I, 1);
        Exit;
      end;
      RightX := BtnR.Left - 4;

      { Botao [Subir] }
      BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        MoverItemPlaylist(I, -1);
        Exit;
      end;

      { Clique normal na linha: carrega no Preview }
      if Button = mbRight then
        AbrirConfigEntradaPorCacheIdx(I)
      else
      begin
        PosicionarDatasetPorId(TargetRec);
        AtualizarPreviewItem;
      end;
      pbPlaylist.Invalidate;
      Exit;
    end;

    Inc(RowY, RowH);
  end;
end;

procedure TFormMaterias.pbPlaylistDblClick(Sender: TObject);
begin
  btnFadeClick(Self);
end;

{ ============================================================================
  MIXER DE AUDIO MULTICANAL COM VU METERS
  ============================================================================ }

type
  TMixerStripEntry = record
    TargetId: Integer; // -1=Master,-2=A,-3=B,-4=C,-5=D,-6=Phones,>=0=CacheIdx
    Titulo: string;
    SubTag: string;
    FootTag: string;
    VuL: Double;
    VuR: Double;
    GainDb: Double;
    Muted: Boolean;
    Solo: Boolean;
    HasSoloCol: Boolean;
    Afv: Boolean;
    IsMaster: Boolean;
    AccentCol: TColor;
  end;

  TMixerStripArray = array of TMixerStripEntry;

function DbGainToSliderFrac(const AGainDb: Double): Double;
begin
  Result := EnsureRange((AGainDb + 48.0) / 54.0, 0.0, 1.0);
end;

function SliderFracToDbGain(const AFrac: Double): Double;
begin
  Result := -48.0 + EnsureRange(AFrac, 0.0, 1.0) * 54.0;
end;

{ Curva nominal de canal de entrada: 0..100% -> -48.0 dB .. 0.0 dB (sem inflar 100% para +6 dB: INST-08) }
function InputVolPctToDb(AVolPct: Integer): Double;
var
  F: Double;
begin
  F := EnsureRange(AVolPct / 100.0, 0.0, 1.0);
  if F <= 0.001 then
    Result := -48.0
  else
    Result := -48.0 + (F * 48.0);
end;

procedure CalcularTrilhaFaderCanal(const StripR: TRect; out AFaderTop, AFaderBot: Integer);
begin
  AFaderTop := StripR.Top + 38;
  AFaderBot := StripR.Bottom - 54;
  if AFaderBot <= AFaderTop + 20 then
    AFaderBot := AFaderTop + 24;
end;

procedure TFormMaterias.DesenharCanalAudioVMix(C: TCanvas; const StripR: TRect;
  const Titulo: string; VuL, VuR, GainDb: Double; Muted, Solo, HasSoloCol,
  Afv, IsMaster, Compact: Boolean; const SubTag, FootTag: string; AccentCol: TColor);
var
  VuL_R, VuR_R, FaderR, MuteR, SoloR, AfvR, FootR, TempR, SegR: TRect;
  FaderPct: Double;
  VuH, VuSegs, S, FaderTop, FaderBot, BtnY, MidX: Integer;
  SegCol, HdrCol: TColor;
begin
  if IsMaster then
    DrawSmoothRoundRect(C, StripR, 7, RGB(15, 23, 42), AccentCol, 2)
  else
    DrawSmoothRoundRect(C, StripR, 7, RGB(15, 23, 42), RGB(39, 51, 74), 1);

  if IsMaster then HdrCol := AccentCol else HdrCol := RGB(30, 41, 59);
  DrawSmoothRoundRect(C, Rect(StripR.Left + 2, StripR.Top + 2, StripR.Right - 2, StripR.Top + 22),
    5, HdrCol, clNone, 0);

  C.Font.Name := 'Inter';
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  TempR := Rect(StripR.Left + 4, StripR.Top + 4, StripR.Right - 4, StripR.Top + 20);
  DrawText(C.Handle, PChar(Titulo), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  { Subtag / dB no topo abaixo do titulo }
  TempR := Rect(StripR.Left + 3, StripR.Top + 23, StripR.Right - 3, StripR.Top + 36);
  C.Font.Size := 7;
  C.Font.Color := RGB(148, 163, 184);
  if SubTag <> '' then
    DrawText(C.Handle, PChar(SubTag), -1, TempR, DT_CENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, PChar(Format('%.1fdB', [GainDb])), -1, TempR, DT_CENTER or DT_SINGLELINE);

  CalcularTrilhaFaderCanal(StripR, FaderTop, FaderBot);

  { Medidor VU estereo L/R }
  VuL_R := Rect(StripR.Left + 8, FaderTop, StripR.Left + 15, FaderBot);
  VuR_R := Rect(StripR.Left + 17, FaderTop, StripR.Left + 24, FaderBot);
  DrawSmoothRoundRect(C, VuL_R, 2, RGB(8, 12, 22), RGB(30, 41, 59), 1);
  DrawSmoothRoundRect(C, VuR_R, 2, RGB(8, 12, 22), RGB(30, 41, 59), 1);

  VuSegs := 16;
  VuH := VuL_R.Bottom - VuL_R.Top - 2;
  for S := 0 to VuSegs - 1 do
  begin
    if S >= 13 then SegCol := RGB(239, 68, 68)
    else if S >= 10 then SegCol := RGB(245, 158, 11)
    else SegCol := RGB(16, 185, 129);

    if (S / VuSegs) <= EnsureRange(VuL, 0.0, 1.0) then
    begin
      SegR := Rect(VuL_R.Left + 1, VuL_R.Bottom - 1 - Round((S + 1) * (VuH / VuSegs)),
        VuL_R.Right - 1, VuL_R.Bottom - 1 - Round(S * (VuH / VuSegs)) - 1);
      C.Brush.Color := SegCol;
      C.FillRect(SegR);
    end;
    if (S / VuSegs) <= EnsureRange(VuR, 0.0, 1.0) then
    begin
      SegR := Rect(VuR_R.Left + 1, VuR_R.Bottom - 1 - Round((S + 1) * (VuH / VuSegs)),
        VuR_R.Right - 1, VuR_R.Bottom - 1 - Round(S * (VuH / VuSegs)) - 1);
      C.Brush.Color := SegCol;
      C.FillRect(SegR);
    end;
  end;

  { Trilha e Knob do Fader vertical }
  FaderR := Rect(StripR.Right - 28, FaderTop, StripR.Right - 6, FaderBot);
  MidX := (FaderR.Left + FaderR.Right) div 2;
  DrawSmoothRoundRect(C, Rect(MidX - 2, FaderR.Top, MidX + 2, FaderR.Bottom),
    2, RGB(30, 41, 59), clNone, 0);

  if IsMaster then
    FaderPct := EnsureRange((GainDb + 48.0) / 54.0, 0.0, 1.0)
  else
    FaderPct := EnsureRange((GainDb + 48.0) / 48.0, 0.0, 1.0);
  VuH := FaderR.Bottom - FaderR.Top - 10;
  DrawSmoothRoundRect(C, Rect(FaderR.Left + 1, FaderR.Bottom - 10 - Round(FaderPct * VuH),
    FaderR.Right - 1, FaderR.Bottom - Round(FaderPct * VuH)), 3, clWhite, AccentCol, 2);

  { Botoes [M] Mute e [S] Solo (e [AFV] para inputs) }
  BtnY := StripR.Bottom - 49;
  if HasSoloCol then
  begin
    MuteR := Rect(StripR.Left + 6, BtnY, MidX - 1, BtnY + 18);
    SoloR := Rect(MidX + 1, BtnY, StripR.Right - 6, BtnY + 18);
    if Muted then
      DrawSmoothRoundRect(C, MuteR, 3, RGB(220, 38, 38), clNone, 0)
    else
      DrawSmoothRoundRect(C, MuteR, 3, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    C.Brush.Style := bsClear; C.Font.Color := clWhite; C.Font.Size := 7;
    TempR := MuteR; DrawText(C.Handle, 'M', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    if Solo then
      DrawSmoothRoundRect(C, SoloR, 3, RGB(217, 119, 6), RGB(251, 191, 36), 1)
    else
      DrawSmoothRoundRect(C, SoloR, 3, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := SoloR; DrawText(C.Handle, 'S', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end
  else
  begin
    MuteR := Rect(StripR.Left + 6, BtnY, StripR.Right - 6, BtnY + 18);
    if Muted then
      DrawSmoothRoundRect(C, MuteR, 3, RGB(220, 38, 38), clNone, 0)
    else
      DrawSmoothRoundRect(C, MuteR, 3, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    C.Brush.Style := bsClear; C.Font.Color := clWhite; C.Font.Size := 7;
    TempR := MuteR;
    if Afv then DrawText(C.Handle, 'MUTE [AFV]', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else DrawText(C.Handle, 'MUTE', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    AfvR := MuteR;
  end;

  { Tag de rodape (dB / Ducking / Rotulo) }
  FootR := Rect(StripR.Left + 6, StripR.Bottom - 26, StripR.Right - 6, StripR.Bottom - 6);
  if IsMaster and (AudioMixerEngine.ObterFatorReducaoDucking < 0.99) then
    DrawSmoothRoundRect(C, FootR, 4, RGB(217, 119, 6), clNone, 0)
  else
    DrawSmoothRoundRect(C, FootR, 4, RGB(20, 30, 48), RGB(51, 65, 85), 1);
  C.Brush.Style := bsClear; C.Font.Size := 7; C.Font.Color := RGB(226, 232, 240);
  TempR := FootR;
  DrawText(C.Handle, PChar(FootTag), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure BuildMixerStripsList(const Form: TFormMaterias; const Snap: TVMixAudioSnapshot;
  DockMode: Boolean; out Strips: TMixerStripArray);
var
  B: TAudioBusState;
  I, ProgIdx, Cap: Integer;
  procedure AppendBus(ATargetId: Integer; const ATitle: string; ABus: TVMixAudioBusId;
    AVuL, AVuR: Double; Accent: TColor; IsMst: Boolean);
  var
    K: Integer;
  begin
    B := AudioMixerEngine.GetBus(ABus);
    K := Length(Strips);
    SetLength(Strips, K + 1);
    Strips[K].TargetId := ATargetId;
    Strips[K].Titulo := ATitle;
    Strips[K].SubTag := Format('%.1fdB', [B.GainDb]);
    if IsMst and (AudioMixerEngine.ObterFatorReducaoDucking < 0.99) then
      Strips[K].FootTag := 'DUCK ON'
    else
      Strips[K].FootTag := Format('%.0fdB', [B.GainDb]);
    Strips[K].VuL := AVuL;
    Strips[K].VuR := AVuR;
    Strips[K].GainDb := B.GainDb;
    Strips[K].Muted := B.Muted;
    Strips[K].Solo := B.Solo;
    Strips[K].HasSoloCol := not IsMst;
    Strips[K].Afv := False;
    Strips[K].IsMaster := IsMst;
    Strips[K].AccentCol := Accent;
  end;
  procedure AppendPhones;
  var
    K: Integer;
  begin
    K := Length(Strips);
    SetLength(Strips, K + 1);
    Strips[K].TargetId := -6;
    Strips[K].Titulo := 'PHONES';
    if Snap.SoloPflMode then Strips[K].SubTag := 'PFL'
    else Strips[K].SubTag := 'AFL';
    Strips[K].FootTag := Format('%.0fdB', [AudioMixerEngine.HeadphonesGainDb]);
    Strips[K].VuL := Snap.HeadphonesPeakL;
    Strips[K].VuR := Snap.HeadphonesPeakR;
    Strips[K].GainDb := AudioMixerEngine.HeadphonesGainDb;
    Strips[K].Muted := AudioMixerEngine.HeadphonesMuted;
    Strips[K].Solo := Snap.SoloActive;
    Strips[K].HasSoloCol := False;
    Strips[K].Afv := False;
    Strips[K].IsMaster := True;
    Strips[K].AccentCol := RGB(14, 165, 233);
  end;
  procedure AppendInput(Idx: Integer);
  var
    K: Integer;
    VolDb, PreDb: Double;
    BusLbl: string;
  begin
    K := Length(Strips);
    SetLength(Strips, K + 1);
    VolDb := InputVolPctToDb(Form.FListaCache[Idx].Volume);
    PreDb := Form.FListaCache[Idx].GanhoDb;
    if Form.FListaCache[Idx].BusDestino <> '' then
      BusLbl := Form.FListaCache[Idx].BusDestino
    else
      BusLbl := 'M';
    if Abs(PreDb) >= 0.1 then
    begin
      if PreDb > 0 then
        BusLbl := Format('%s +%.0fdB', [BusLbl, PreDb])
      else
        BusLbl := Format('%s %.0fdB', [BusLbl, PreDb]);
    end;

    Strips[K].TargetId := Idx;
    Strips[K].Titulo := Format('%d:%s', [Idx + 1, Form.FListaCache[Idx].Titulo]);
    Strips[K].SubTag := BusLbl;
    Strips[K].FootTag := Format('%d%% (%.0fdB)', [Form.FListaCache[Idx].Volume, VolDb + PreDb]);
    { Corrige off-by-one: antes lia FVUInput[(Idx + 1) mod 32] (INST-09) }
    Strips[K].VuL := Form.FVUInput[Idx mod 32];
    Strips[K].VuR := Strips[K].VuL;
    Strips[K].GainDb := VolDb;
    Strips[K].Muted := not Form.FListaCache[Idx].AudioAtivo;
    Strips[K].Solo := (Form.FInputSoloId > 0) and (Form.FInputSoloId = Form.FListaCache[Idx].ID);
    Strips[K].HasSoloCol := True;
    Strips[K].Afv := Form.FListaCache[Idx].AfvAtivo;
    Strips[K].IsMaster := False;
    if (Form.FIdProgramAtivo > 0) and (Form.FListaCache[Idx].ID = Form.FIdProgramAtivo) then
      Strips[K].AccentCol := RGB(5, 150, 105)
    else
      Strips[K].AccentCol := RGB(37, 99, 235);
  end;
begin
  SetLength(Strips, 0);
  AppendBus(-1, 'MASTER', busMaster, Snap.MasterPeakL, Snap.MasterPeakR, RGB(5, 150, 105), True);
  AppendBus(-2, 'BUS A', busA, Snap.BusAPeakL, Snap.BusAPeakR, RGB(59, 130, 246), True);
  AppendBus(-3, 'BUS B', busB, Snap.BusBPeakL, Snap.BusBPeakR, RGB(217, 119, 6), True);

  if DockMode then
  begin
    AppendPhones;
    ProgIdx := Form.ObterIndiceCachePorId(Form.FIdProgramAtivo);
    if ProgIdx < 0 then
      ProgIdx := Form.ObterIndiceCachePorId(Form.FIdPreviewAtivo);
    if ProgIdx >= 0 then
      AppendInput(ProgIdx);
  end
  else
  begin
    AppendBus(-4, UpperCase(Copy(G_VMixCfg.BusCName, 1, 8)), busC, Snap.BusCPeakL, Snap.BusCPeakR, RGB(168, 85, 247), True);
    AppendBus(-5, UpperCase(Copy(G_VMixCfg.BusDName, 1, 8)), busD, Snap.BusDPeakL, Snap.BusDPeakR, RGB(236, 72, 153), True);
    AppendPhones;
    Cap := Length(Form.FListaCache);
    for I := 0 to Cap - 1 do
      AppendInput(I);
  end;
end;

procedure TFormMaterias.AplicarMouseFaderAudio(ADragTarget, Y, FaderTop, FaderBottom: Integer);
var
  Frac, NewDb: Double;
  NewVol, TargetId: Integer;
begin
  if FaderBottom <= FaderTop + 4 then Exit;
  Frac := EnsureRange(1.0 - ((Y - FaderTop) / (FaderBottom - FaderTop)), 0.0, 1.0);
  NewDb := SliderFracToDbGain(Frac);
  NewVol := EnsureRange(Round(Frac * 100.0), 0, 100);

  case ADragTarget of
    -1:
      begin
        { Master Bus independente: NAO sobrescreve tbVolumeVideo nem o volume individual do input (INST-08) }
        AudioMixerEngine.SetBusGainDb(busMaster, NewDb);
        AplicarVolumeEfetivoProgram;
      end;
    -2:
      begin
        AudioMixerEngine.SetBusGainDb(busA, NewDb);
        AplicarVolumeEfetivoProgram;
      end;
    -3:
      begin
        AudioMixerEngine.SetBusGainDb(busB, NewDb);
        AplicarVolumeEfetivoProgram;
      end;
    -4: AudioMixerEngine.SetBusGainDb(busC, NewDb);
    -5: AudioMixerEngine.SetBusGainDb(busD, NewDb);
    -6: AudioMixerEngine.SetHeadphonesGainDb(NewDb);
  else
    if (ADragTarget >= 0) and (ADragTarget <= High(FListaCache)) then
    begin
      FListaCache[ADragTarget].Volume := NewVol;
      TargetId := FListaCache[ADragTarget].ID;
      FCarregando := True;
      try
        if PosicionarDatasetPorId(TargetId) then
        begin
          dmDados.qrMaterias.Edit;
          if dmDados.qrMaterias.FindField('VOLUME') <> nil then
            dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := NewVol;
          dmDados.qrMaterias.Post;
          dmDados.IB_Transaction1.CommitRetaining;
        end;
      except
      end;
      FCarregando := False;
      if FIdProgramAtivo = TargetId then
      begin
        tbVolumeVideo.Position := NewVol;
        AplicarVolumeEfetivoProgram;
      end;
      if (FIdPreviewAtivo = TargetId) and FPreviewVideoAberto then
        DefinirVolumePreview(NewVol);
    end;
  end;

  if pbAudioMixer <> nil then pbAudioMixer.Invalidate;
  if pbAudioDock <> nil then pbAudioDock.Invalidate;
end;

procedure PaintMixerGridCommon(Form: TFormMaterias; C: TCanvas; const R: TRect;
  DockMode: Boolean);
var
  Strips: TMixerStripArray;
  I, StripW, StripH, Gap, CurX, TopY: Integer;
  StripR, HdrR: TRect;
begin
  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  TopY := 6;
  if DockMode then
  begin
    HdrR := Rect(4, 4, R.Right - 4, 24);
    DrawSmoothRoundRect(C, HdrR, 4, RGB(15, 23, 42), RGB(39, 51, 74), 1);
    C.Font.Name := 'Inter';
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(226, 232, 240);
    C.Brush.Style := bsClear;
    if Form.FLastAudioSnap.SoloPflMode then
      DrawText(C.Handle, 'AUDIO MIXER [PFL SOLO]', -1, HdrR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, 'AUDIO MIXER [AFL SOLO]', -1, HdrR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    TopY := 28;
  end;

  BuildMixerStripsList(Form, Form.FLastAudioSnap, DockMode, Strips);
  if Length(Strips) = 0 then Exit;

  if DockMode then
  begin
    Gap := 4;
    StripW := Max(46, (R.Right - 8 - (Gap * (Length(Strips) - 1))) div Length(Strips));
    StripH := Max(120, R.Bottom - TopY - 6);
    CurX := 4;
    Form.FMixerContentW := 0;
  end
  else
  begin
    Gap := 8;
    StripW := 92;
    StripH := Max(140, R.Bottom - 18);
    Form.FMixerContentW := Max(0, (Length(Strips) - 6) * (StripW + Gap));
    Form.FMixerScrollX := EnsureRange(Form.FMixerScrollX, 0,
      Max(0, Form.FMixerContentW - Max(80, R.Right - 620)));
    CurX := 10;
  end;

  for I := 0 to High(Strips) do
  begin
    { No mixer completo, os 6 barramentos fixos (Master, A..D, Phones) ficam ancorados a esquerda
      e os canais de entrada rolam horizontalmente com a roda do mouse }
    if (not DockMode) and (I = 6) then
      Dec(CurX, Form.FMixerScrollX);
    if (not DockMode) and (I >= 6) and (CurX < 610) then
    begin
      Inc(CurX, StripW + Gap);
      Continue;
    end;
    if CurX + StripW > R.Right - 2 then Break;
    StripR := Rect(CurX, TopY, CurX + StripW, TopY + StripH);
    Form.DesenharCanalAudioVMix(C, StripR, Strips[I].Titulo, Strips[I].VuL, Strips[I].VuR,
      Strips[I].GainDb, Strips[I].Muted, Strips[I].Solo, Strips[I].HasSoloCol,
      Strips[I].Afv, Strips[I].IsMaster, DockMode, Strips[I].SubTag, Strips[I].FootTag,
      Strips[I].AccentCol);
    Inc(CurX, StripW + Gap);
  end;
end;

function HandleMixerMouseDownCommon(Form: TFormMaterias; APaintCtrl: TControl; const R: TRect;
  DockMode: Boolean; Button: TMouseButton; X, Y: Integer): Boolean;
var
  Strips: TMixerStripArray;
  I, StripW, StripH, Gap, CurX, TopY, BtnY, MidX, TargetId, FTop, FBot: Integer;
  StripR, MuteR, SoloR, FaderR: TRect;
  BusId: TVMixAudioBusId;
  NovoAudio: Boolean;
begin
  Result := False;
  if DockMode then TopY := 28 else TopY := 6;
  BuildMixerStripsList(Form, Form.FLastAudioSnap, DockMode, Strips);
  if Length(Strips) = 0 then Exit;

  if DockMode then
  begin
    Gap := 4;
    StripW := Max(46, (R.Right - 8 - (Gap * (Length(Strips) - 1))) div Length(Strips));
    StripH := Max(120, R.Bottom - TopY - 6);
    CurX := 4;
  end
  else
  begin
    Gap := 8;
    StripW := 92;
    StripH := Max(140, R.Bottom - 18);
    CurX := 10;
  end;

  for I := 0 to High(Strips) do
  begin
    if (not DockMode) and (I = 6) then
      Dec(CurX, Form.FMixerScrollX);
    if (not DockMode) and (I >= 6) and (CurX < 610) then
    begin
      Inc(CurX, StripW + Gap);
      Continue;
    end;
    if CurX + StripW > R.Right - 2 then Break;

    StripR := Rect(CurX, TopY, CurX + StripW, TopY + StripH);
    if PtInRect(StripR, Point(X, Y)) then
    begin
      if (Button = mbRight) and (Strips[I].TargetId >= 0) then
      begin
        Form.AbrirConfigEntradaPorCacheIdx(Strips[I].TargetId);
        Result := True;
        Exit;
      end;

      BtnY := StripR.Bottom - 49;
      MidX := (StripR.Left + StripR.Right) div 2;

      { Clique Mute [M] ou Solo [S] }
      if (Y >= BtnY) and (Y <= BtnY + 18) then
      begin
        if Strips[I].HasSoloCol then
        begin
          MuteR := Rect(StripR.Left + 6, BtnY, MidX - 1, BtnY + 18);
          SoloR := Rect(MidX + 1, BtnY, StripR.Right - 6, BtnY + 18);
        end
        else
        begin
          MuteR := Rect(StripR.Left + 6, BtnY, StripR.Right - 6, BtnY + 18);
          SoloR := Rect(-1, -1, -1, -1);
        end;

        case Strips[I].TargetId of
          -1: BusId := busMaster;
          -2: BusId := busA;
          -3: BusId := busB;
          -4: BusId := busC;
          -5: BusId := busD;
        else
          BusId := busMaster;
        end;

        if (Strips[I].TargetId <= -1) and (Strips[I].TargetId >= -5) then
        begin
          if PtInRect(MuteR, Point(X, Y)) then
          begin
            AudioMixerEngine.SetBusMute(BusId, not Strips[I].Muted);
            AudioMixerEngine.SalvarBusNoBanco(BusId);
          end
          else if PtInRect(SoloR, Point(X, Y)) then
          begin
            AudioMixerEngine.SetBusSolo(BusId, not Strips[I].Solo);
            AudioMixerEngine.SalvarBusNoBanco(BusId);
          end;
          Form.AplicarVolumeEfetivoProgram;
        end
        else if Strips[I].TargetId = -6 then
          AudioMixerEngine.SetHeadphonesMute(not AudioMixerEngine.HeadphonesMuted)
        else if Strips[I].TargetId >= 0 then
        begin
          TargetId := Form.FListaCache[Strips[I].TargetId].ID;
          if PtInRect(SoloR, Point(X, Y)) then
          begin
            if Form.FInputSoloId = TargetId then
              Form.FInputSoloId := 0
            else
            begin
              Form.FInputSoloId := TargetId;
              Form.SelecionarMateriaPorID(TargetId, False);
            end;
          end
          else
          begin
            NovoAudio := not Form.FListaCache[Strips[I].TargetId].AudioAtivo;
            Form.FListaCache[Strips[I].TargetId].AudioAtivo := NovoAudio;
            Form.FCarregando := True;
            try
              if Form.PosicionarDatasetPorId(TargetId) then
              begin
                dmDados.qrMaterias.Edit;
                if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
                begin
                  if NovoAudio then dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S'
                  else dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N';
                end;
                dmDados.qrMaterias.Post;
                dmDados.IB_Transaction1.CommitRetaining;
              end;
            except
            end;
            Form.FCarregando := False;
            if (Form.FIdProgramAtivo = TargetId) and (FormExibicao <> nil) then
            begin
              if FormExibicao.EstaMudo <> (not NovoAudio) then
                FormExibicao.AlternarMudo;
              Form.AplicarVolumeEfetivoProgram;
            end;
          end;
        end;

        if Form.pbAudioMixer <> nil then Form.pbAudioMixer.Invalidate;
        if Form.pbAudioDock <> nil then Form.pbAudioDock.Invalidate;
        if Form.pbCards <> nil then Form.pbCards.Invalidate;
        Form.PublicarSnapshotWeb;
        Result := True;
        Exit;
      end;

      { Drag do fader vertical usando exatamente a mesma geometria de DesenharCanalAudioVMix + SetCapture (INST-07) }
      CalcularTrilhaFaderCanal(StripR, FTop, FBot);
      FaderR := Rect(StripR.Right - 28, FTop, StripR.Right - 6, FBot);
      if (Y >= FaderR.Top - 8) and (Y <= FaderR.Bottom + 8) then
      begin
        Form.FDragAudioTarget := Strips[I].TargetId;
        Form.FDragAudioMixerFull := not DockMode;
        Form.FDragFaderTop := FTop;
        Form.FDragFaderBot := FBot;
        if APaintCtrl <> nil then
          SetCaptureControl(APaintCtrl);
        Form.AplicarMouseFaderAudio(Strips[I].TargetId, Y, FTop, FBot);
        Result := True;
        Exit;
      end;
    end;
    Inc(CurX, StripW + Gap);
  end;
end;

procedure TFormMaterias.pbAudioMixerPaint(Sender: TObject);
begin
  PaintMixerGridCommon(Self, pbAudioMixer.Canvas, pbAudioMixer.ClientRect, False);
end;

procedure TFormMaterias.pbAudioDockPaint(Sender: TObject);
begin
  if pbAudioDock <> nil then
    PaintMixerGridCommon(Self, pbAudioDock.Canvas, pbAudioDock.ClientRect, True);
end;

procedure TFormMaterias.pbAudioMixerMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  HandleMixerMouseDownCommon(Self, pbAudioMixer, pbAudioMixer.ClientRect, False, Button, X, Y);
end;

procedure TFormMaterias.pbAudioDockMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if pbAudioDock <> nil then
    HandleMixerMouseDownCommon(Self, pbAudioDock, pbAudioDock.ClientRect, True, Button, X, Y);
end;

procedure TFormMaterias.pbAudioMixerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (FDragAudioTarget <> -99) and FDragAudioMixerFull then
  begin
    if not (ssLeft in Shift) then
    begin
      pbAudioMixerMouseUp(Sender, mbLeft, Shift, X, Y);
      Exit;
    end;
    AplicarMouseFaderAudio(FDragAudioTarget, Y, FDragFaderTop, FDragFaderBot);
  end;
end;

procedure TFormMaterias.pbAudioDockMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (FDragAudioTarget <> -99) and (not FDragAudioMixerFull) and (pbAudioDock <> nil) then
  begin
    if not (ssLeft in Shift) then
    begin
      pbAudioDockMouseUp(Sender, mbLeft, Shift, X, Y);
      Exit;
    end;
    AplicarMouseFaderAudio(FDragAudioTarget, Y, FDragFaderTop, FDragFaderBot);
  end;
end;

procedure TFormMaterias.pbAudioMixerMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (GetCaptureControl = pbAudioMixer) or (GetCaptureControl = pbAudioDock) then
    SetCaptureControl(nil);
  case FDragAudioTarget of
    -1: AudioMixerEngine.SalvarBusNoBanco(busMaster);
    -2: AudioMixerEngine.SalvarBusNoBanco(busA);
    -3: AudioMixerEngine.SalvarBusNoBanco(busB);
    -4: AudioMixerEngine.SalvarBusNoBanco(busC);
    -5: AudioMixerEngine.SalvarBusNoBanco(busD);
  end;
  FDragAudioTarget := -99;
end;

procedure TFormMaterias.pbAudioDockMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  pbAudioMixerMouseUp(Sender, Button, Shift, X, Y);
end;

procedure TFormMaterias.AtualizarCpuProcesso;
var
  ftCreate, ftExit, ftKernel, ftUser: TFileTime;
  CurK, CurU, Dk, Du: Int64;
  NowT, Dt: Cardinal;
begin
  if not GetProcessTimes(GetCurrentProcess, ftCreate, ftExit, ftKernel, ftUser) then Exit;
  NowT := GetTickCount;
  CurK := (Int64(ftKernel.dwHighDateTime) shl 32) or ftKernel.dwLowDateTime;
  CurU := (Int64(ftUser.dwHighDateTime) shl 32) or ftUser.dwLowDateTime;
  if FLastCpuTick <> 0 then
  begin
    Dt := NowT - FLastCpuTick;
    if Dt > 200 then
    begin
      Dk := CurK - FLastCpuKernel;
      Du := CurU - FLastCpuUser;
      FCpuUsagePct := EnsureRange(((Dk + Du) / 10000.0) / Dt * 100.0, 0.0, 100.0);
    end;
  end;
  FLastCpuKernel := CurK;
  FLastCpuUser := CurU;
  FLastCpuTick := NowT;
end;

procedure TFormMaterias.btnVmRecordClick(Sender: TObject);
begin
  if GetKeyState(VK_SHIFT) < 0 then
    ExecutarDialogoStreamRec(cboMonitores.ItemIndex)
  else if StreamRecorderEngine.EstaAtivo and SameText(StreamRecorderEngine.ObterTelemetria.Mode, 'FILE') then
    StreamRecorderEngine.Parar
  else if StreamRecorderEngine.EstaAtivo then
    ExecutarDialogoStreamRec(cboMonitores.ItemIndex)
  else
  begin
    IniciarGravacaoRemotaSemModal;
    if not StreamRecorderEngine.EstaAtivo then
      ExecutarDialogoStreamRec(cboMonitores.ItemIndex);
  end;
  AtualizarBotoesBarraPro;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnVmExternalClick(Sender: TObject);
var
  StatusMsg: string;
begin
  if NdiOmtBridge.Active then
    NdiOmtBridge.PararPublicacao
  else if not NdiOmtBridge.IniciarPublicacao(StatusMsg) then
    ShowMessage('External/NDI: ' + StatusMsg);
  AtualizarBotoesBarraPro;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnVmReplayClick(Sender: TObject);
var
  PlayFile: string;
  SpeedPct: Integer;
begin
  if not ExecutarDialogoReplayVMix(FCaminhoProgramAtivo, PlayFile, SpeedPct) then Exit;
  if (PlayFile = '') or (not FileExists(PlayFile)) then Exit;

  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);
  FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
  FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
  FormExibicao.DefinirVelocidade(EnsureRange(SpeedPct, 25, 200) / 100.0);
  FormExibicao.ConfigurarModoControles('none');
  FRateProgram := EnsureRange(SpeedPct, 25, 200) / 100.0;
  if btnRateProg <> nil then btnRateProg.Caption := Format('%.2fx', [FRateProgram]);

  FTipoProgramAtivo := 'VIDEO';
  FCaminhoProgramAtivo := PlayFile;
  FTituloProgramAtivo := 'REPLAY ' + ChangeFileExt(ExtractFileName(PlayFile), '');
  FIdProgramAtivo := 0;
  FRecNoProgramAtivo := 0;
  lblHeaderProgram.Caption := Format('REPLAY [%d%%] %s', [SpeedPct, FTituloProgramAtivo]);

  if (cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1) then
  begin
    FormExibicao.ExibirVideo(PlayFile, 0);
    IniciarEspelhoProgramLocal(PlayFile, 0);
  end
  else
  begin
    imgProgram.Visible := False;
    pnlProgramVideo.Visible := True;
    pnlProgramVideo.BringToFront;
    FormExibicao.ExibirVideoEmPainel(PlayFile, pnlProgramVideo, 0);
  end;

  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnVmPlayListClick(Sender: TObject);
begin
  if FViewMode = dvmPlaylist then
    SetViewMode(dvmCards)
  else
    SetViewMode(dvmPlaylist);
end;

procedure TFormMaterias.btnVmOverlayClick(Sender: TObject);
var
  NotifyHwnd: HWND;
begin
  NotifyHwnd := Handle;
  if (Application <> nil) and (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
    NotifyHwnd := Application.MainForm.Handle;
  ExecutarDialogoOverlayConfig(NotifyHwnd);
  AtualizarBotoesBarraPro;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnVmAudioDockClick(Sender: TObject);
begin
  G_VMixCfg.AudioDockVisible := not G_VMixCfg.AudioDockVisible;
  if dmDados <> nil then
    dmDados.SalvarConfigVMixIni;
  AjustarLayoutMonitores;
  AtualizarBotoesBarraPro;
end;

procedure TFormMaterias.btnVmClocksClick(Sender: TObject);
var
  RenderMs, Fps: Double;
  Motor, AudioInf, StreamInf: string;
  Tel: TStreamTelemetry;
begin
  AtualizarCpuProcesso;
  RenderMs := 0.0; Fps := 0.0; Motor := 'GDI';
  if FormExibicao <> nil then
    FormExibicao.ObterStatsStageGpu(RenderMs, Fps, Motor);
  AudioInf := Format('%s | Master %.1f dB | BusA %.1f dB | BusB %.1f dB',
    [AudioMixerEngine.RenderEndpointName,
     AudioMixerEngine.GetBus(busMaster).GainDb,
     AudioMixerEngine.GetBus(busA).GainDb,
     AudioMixerEngine.GetBus(busB).GainDb]);
  Tel := StreamRecorderEngine.ObterTelemetria;
  if Tel.Active then
    StreamInf := Format('%s ATIVO: %.0f kbps @ %.1f fps', [Tel.Mode, Tel.BitrateKbps, Tel.Fps])
  else if NdiOmtBridge.Active then
    StreamInf := 'External NDI/OMT ATIVO'
  else
    StreamInf := 'Streaming / Gravacao em espera';
  ExecutarDialogoClocksStats(FCpuUsagePct, RenderMs, Fps, AudioInf, StreamInf);
end;

procedure TFormMaterias.btnVmConfigClick(Sender: TObject);
begin
  ExecutarDialogoConfigAvancadaVMix;
  PreaquecerStingerAsync(G_VMixCfg.StingerPath);
  AtualizarCaptionsSlotsTransicao;
  AtualizarTextoDuckingStatus;
  AjustarLayoutMonitores;
  AtualizarBotoesBarraPro;
end;

procedure TFormMaterias.tmrAudioVUTimer(Sender: TObject);
var
  I: Integer;
  Reprod, Mudo: Boolean;
  Snap: TVMixAudioSnapshot;
  PrevMaster, RenderMs, Fps, DuckFactor: Double;
  Tel: TStreamTelemetry;
  StatusTxt, Motor: string;
begin
  Reprod := (FormExibicao <> nil) and FormExibicao.VideoAberto and FormExibicao.EstaReproduzindo;
  Mudo := (FormExibicao <> nil) and FormExibicao.EstaMudo;
  PrevMaster := FVUMaster;

  Snap := AudioMixerEngine.AmostraVU(tbVolumeVideo.Position, Reprod, Mudo);
  FLastAudioSnap := Snap;
  FVUMaster := Max(Snap.MasterPeakL, Snap.MasterPeakR);
  { Medicao VU individual real por canal (INST-09):
    Somente entradas efetivamente em reproducao (Program, Preview em PFL/Play, Captura Mic/Cam)
    apresentam sinal; canais parados decaem balisticamente para zero }
  for I := 0 to 31 do
  begin
    if I <= High(FListaCache) then
    begin
      if Reprod and (not Mudo) and (FIdProgramAtivo > 0) and
         (FListaCache[I].ID = FIdProgramAtivo) and FListaCache[I].AudioAtivo then
        FVUInput[I] := EnsureRange(FVUMaster * EnsureRange(FListaCache[I].Volume / 100.0, 0.0, 1.0), 0.0, 1.0)
      else if FPreviewVideoAberto and FEstaTocandoPreview and (FIdPreviewAtivo > 0) and
              (FListaCache[I].ID = FIdPreviewAtivo) then
        FVUInput[I] := EnsureRange(Max(0.18, FVUMaster) * (tbVolPreview.Position / 100.0), 0.0, 1.0)
      else if FListaCache[I].AudioAtivo and
              ((FListaCache[I].FonteSubTipo = 'CAMERA') or (FListaCache[I].Tipo = 'CAPTURA')) and
              (Snap.MicPeakL > 0.02) and (FIdProgramAtivo = FListaCache[I].ID) then
        FVUInput[I] := EnsureRange(Max(Snap.MicPeakL, Snap.MicPeakR) * (FListaCache[I].Volume / 100.0), 0.0, 1.0)
      else
      begin
        FVUInput[I] := FVUInput[I] * 0.68;
        if FVUInput[I] < 0.004 then FVUInput[I] := 0.0;
      end;
    end
    else
      FVUInput[I] := 0.0;
  end;

  if (FormExibicao <> nil) and Reprod and (not FAudioFadeAtivo) and (not FFTBAtivo) then
  begin
    DuckFactor := AudioMixerEngine.ObterFatorReducaoDucking;
    if (G_VMixCfg.DuckingEnabled and (DuckFactor < 0.999)) or (FLastDuckFactor < 0.999) then
    begin
      AplicarVolumeEfetivoProgram;
      FLastDuckFactor := DuckFactor;
    end;
  end;

  if (FVUMaster > 0.01) or (Abs(FVUMaster - PrevMaster) > 0.01) or
     (Snap.BusAPeakL > 0.01) or (Snap.MicPeakL > 0.01) then
  begin
    if FViewMode = dvmMixer then
      pbAudioMixer.Invalidate;
    if (pnlAudioDock <> nil) and pnlAudioDock.Visible and (pbAudioDock <> nil) then
      pbAudioDock.Invalidate;
  end;

  Inc(FWebSnapshotTick);
  if (FWebSnapshotTick mod 4) = 0 then
  begin
    AtualizarCpuProcesso;
    AtualizarBotoesBarraPro;
    if lblStudioStatusBar <> nil then
    begin
      RenderMs := 0.0; Fps := 0.0; Motor := 'GDI';
      if FormExibicao <> nil then
        FormExibicao.ObterStatsStageGpu(RenderMs, Fps, Motor);

      Tel := StreamRecorderEngine.ObterTelemetria;
      StatusTxt := Format('CPU:%.0f%% | %s %.1ffps (%.1fms) | ', [FCpuUsagePct, Motor, Fps, RenderMs]);
      if Tel.Active then
        StatusTxt := StatusTxt + Format('[%s %.0fkbps] | ', [Tel.Mode, Tel.BitrateKbps]);
      if WebControllerServer.Running then
        StatusTxt := StatusTxt + Format('Web:%d | ', [WebControllerServer.Port]);
      if NdiOmtBridge.Active then
        StatusTxt := StatusTxt + NdiOmtBridge.ObterStatusBadge + ' | ';
      StatusTxt := StatusTxt + 'Audio: ' + Copy(AudioMixerEngine.RenderEndpointName, 1, 24);
      if AudioMixerEngine.ObterFatorReducaoDucking < 0.99 then
        StatusTxt := StatusTxt + ' [DUCK]';
      lblStudioStatusBar.Caption := StatusTxt;
    end;
    if WebControllerServer.Running then
      PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.tmrVideoTimer(Sender: TObject);
var
  PosSeg, DurSeg, EffEnd, RemSeg, RenderMs, Fps: Double;
  Ch, ActiveOvls, IdxProg, NetPct: Integer;
  DeveAutoAvancar: Boolean;
  Motor, LocalPrev: string;
  Prof: TInputProProfile;
  NetSt: TNetCacheState;
begin
  lblClockStudio.Caption := FormatDateTime('hh:nn:ss', Now);

  ActiveOvls := 0;
  RenderMs := 0.0; Fps := 0.0; Motor := '';
  if FormExibicao <> nil then
  begin
    for Ch := 1 to 4 do
      if FormExibicao.OverlayCanalAtivo(Ch) then
        Inc(ActiveOvls);
    FormExibicao.ObterStatsStageGpu(RenderMs, Fps, Motor);
  end;
  if ActiveOvls > 0 then
    lblTempoVideo.Caption := Format('OVL:%d | %.1fms', [ActiveOvls, RenderMs])
  else if Fps > 0.5 then
    lblTempoVideo.Caption := Format('%.1f fps | %.1fms', [Fps, RenderMs])
  else
    lblTempoVideo.Caption := 'vMix GPU LIVE';

  if FPreviewVideoAberto and (not FDraggingScrubPrev) then
  begin
    AtualizarEstadoPreview;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end
  else if (not FPreviewVideoAberto) and SameText(FTipoPreviewAtivo, 'VIDEO') and
          (FCaminhoPreviewAtivo <> '') and EhCaminhoRede(FCaminhoPreviewAtivo) then
  begin
    if NetMediaCache.ObterProgresso(FCaminhoPreviewAtivo, NetSt, NetPct) then
    begin
      if NetSt in [ncsQueued, ncsCopying] then
      begin
        if NetPct > 0 then
          lblTimePreview.Caption := Format('SINCRONIZANDO REDE -> CACHE LOCAL (%d%%)', [NetPct])
        else
          lblTimePreview.Caption := 'SINCRONIZANDO REDE -> CACHE LOCAL...';
      end
      else if (NetSt = ncsReady) and (not FSuprimirAutoLoadPreviewVideo) and
              NetMediaCache.TentarObterLocalPronto(FCaminhoPreviewAtivo, LocalPrev) then
        CarregarPreviewVideoPausado(LocalPrev, FPosSegPreview);
    end;
  end;

  if FMirrorAtivo and (FormExibicao <> nil) and FormExibicao.Visible and
     ((GetTickCount - FLastMirrorFrameTick) >= 55) then
  begin
    FLastMirrorFrameTick := GetTickCount;
    if FMirrorBmp = nil then
      FMirrorBmp := TBitmap.Create;
    if FormExibicao.CopiarQuadroAtualProgram(FMirrorBmp,
         Max(160, imgProgram.Width), Max(90, imgProgram.Height)) then
    begin
      if pnlProgramVideo.Visible then
        pnlProgramVideo.Visible := False;
      if not imgProgram.Visible then
        imgProgram.Visible := True;
      imgProgram.Picture.Bitmap.Assign(FMirrorBmp);
    end;
  end;

  if (FormExibicao = nil) or (not FormExibicao.VideoAberto) then
    Exit;

  if FDraggingScrubProg then
    Exit;

  FormExibicao.AtualizarEstadoPlayer;

  if FormExibicao.EstaReproduzindo then
    btnPlayPauseVideo.Caption := '|| Pausar'
  else
    btnPlayPauseVideo.Caption := '> Reproduzir';

  DurSeg := FormExibicao.ObterDuracaoSegundos;
  PosSeg := FormExibicao.ObterPosicaoSegundos;

  { Alerta visual de contagem regressiva de fim de midia (<10s Ambar, <5s Vermelho) (MEL-05) }
  EffEnd := DurSeg;
  if (FMarkOutProgram > 0) and ((EffEnd <= 0) or (FMarkOutProgram < EffEnd)) then
    EffEnd := FMarkOutProgram;
  RemSeg := EffEnd - PosSeg;
  if FormExibicao.EstaReproduzindo and (EffEnd > 1.0) and (RemSeg > 0.0) and (RemSeg <= 5.0) then
    lblTimeProgram.Font.Color := RGB(248, 113, 113)
  else if FormExibicao.EstaReproduzindo and (EffEnd > 1.0) and (RemSeg > 5.0) and (RemSeg <= 10.0) then
    lblTimeProgram.Font.Color := RGB(251, 191, 36)
  else
    lblTimeProgram.Font.Color := RGB(148, 163, 184);

  lblTimeProgram.Caption := FormatarTempoTriplo(PosSeg, DurSeg);
  pbScrubProgram.Invalidate;

  { Playlist Automatica e Trigger OnCompletion ao atingir fim do video ou Mark Out }
  if FormExibicao.ConsumirFimDeMidia and (not chkLoopVideo.Checked) then
  begin
    IdxProg := ObterIndiceCachePorId(FIdProgramAtivo);
    if IdxProg < 0 then
      IdxProg := ObterIndiceCachePorTitulo(FTituloProgramAtivo);
    if (IdxProg >= 0) and (FListaCache[IdxProg].ID > 0) then
    begin
      Prof := LoadInputProProfile(FListaCache[IdxProg].ID);
      if TriggerActionIsActive(Prof.Trigger.OnCompletion) then
      begin
        if Prof.Trigger.DelayMs > 0 then
        begin
          FPendingTrigger := Prof.Trigger;
          FPendingTriggerPhase := 2;
          FPendingTriggerSourceId := FListaCache[IdxProg].ID;
          if FTmrTriggerDelay = nil then
          begin
            FTmrTriggerDelay := TTimer.Create(Self);
            FTmrTriggerDelay.OnTimer := OnTmrTriggerDelay;
          end;
          FTmrTriggerDelay.Interval := EnsureRange(Prof.Trigger.DelayMs, 50, 30000);
          FTmrTriggerDelay.Enabled := True;
        end
        else
          ExecutarAcaoTriggerFase(Prof.Trigger, 2, FListaCache[IdxProg].ID);
      end;
    end;

    DeveAutoAvancar := FAutoNextAtivo;
    if (not DeveAutoAvancar) and (IdxProg >= 0) and FListaCache[IdxProg].AutoNext then
      DeveAutoAvancar := True;
    if DeveAutoAvancar then
      AcionarAutoPlayProximoItem;
  end;
end;

{ ============================================================================
  ACOES STUDIO PRO (RELEASES 9..13): CAPTURA / GC / MULTIVIEW / STREAM / WEB
  ============================================================================ }

procedure TFormMaterias.WMVmixWebAction(var Msg: TMessage);
begin
  WebControllerServer.ProcessarFilaAcoes;
end;

procedure TFormMaterias.FormStudioKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  InTextControl: Boolean;
begin
  if (ssCtrl in Shift) and (Key = Ord('F')) then
  begin
    if FViewMode <> dvmCards then
      SetViewMode(dvmCards);
    if (edtBuscaCards <> nil) and edtBuscaCards.CanFocus then
    begin
      edtBuscaCards.SetFocus;
      edtBuscaCards.SelectAll;
    end;
    Key := 0;
    Exit;
  end;

  InTextControl := (ActiveControl <> nil) and (ActiveControl is TCustomEdit);
  if (not InTextControl) and (Shift = []) and SameText(FTipoPreviewAtivo, 'VIDEO') then
  begin
    if Key = Ord('I') then
    begin
      btnMarkInPrevClick(Self);
      Key := 0;
      Exit;
    end
    else if Key = Ord('O') then
    begin
      btnMarkOutPrevClick(Self);
      Key := 0;
      Exit;
    end;
  end;

  if ShortcutsMidiManager.ProcessarTeclaFormulario(Key, Shift) then
    Key := 0;
end;

procedure TFormMaterias.edtBuscaCardsChange(Sender: TObject);
begin
  if edtBuscaCards <> nil then
    FCardSearchQuery := Trim(edtBuscaCards.Text)
  else
    FCardSearchQuery := '';
  FCardsScrollY := 0;
  if pbCards <> nil then
    pbCards.Invalidate;
end;

procedure TFormMaterias.edtBuscaCardsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    edtBuscaCards.Text := '';
    FCardSearchQuery := '';
    if pbCards <> nil then pbCards.Invalidate;
    Key := 0;
  end;
end;

function TFormMaterias.VerificarSafeLockDestrutivo(const AAcaoDesc: string): Boolean;
begin
  if FLiveSafeLock then
  begin
    WebAlerta('TRAVA LIVE ATIVA: desative o botao "TRAVA LIVE" na barra Studio Pro antes de ' + AAcaoDesc + '.');
    Result := False;
    Exit;
  end;
  if StreamRecorderEngine.EstaAtivo and (Pos('limpar', LowerCase(AAcaoDesc)) > 0) then
  begin
    WebAlerta('GRAVACAO / STREAMING EM ANDAMENTO: pare o Record/Stream antes de ' + AAcaoDesc + '.');
    Result := False;
    Exit;
  end;
  Result := True;
end;

procedure TFormMaterias.btnSafeLockClick(Sender: TObject);
begin
  FLiveSafeLock := not FLiveSafeLock;
  if btnSafeLock <> nil then
  begin
    if FLiveSafeLock then
    begin
      btnSafeLock.Caption := 'TRAVA LIVE';
      btnSafeLock.ButtonStyle := wbsDanger;
    end
    else
    begin
      btnSafeLock.Caption := 'Trava: OFF';
      btnSafeLock.ButtonStyle := wbsDarkSlate;
    end;
  end;
end;

procedure TFormMaterias.btnAtemDskClick(Sender: TObject);
begin
  AtemSwitcher.ExecutarBotaoPrincipal(Self);
  AplicarEstadoVisualBotaoAtemDsk(btnAtemDsk, nil, True);
end;

procedure TFormMaterias.OnAtemStateChanged(Sender: TObject);
begin
  if (btnAtemDsk <> nil) and (not (csDestroying in ComponentState)) then
    AplicarEstadoVisualBotaoAtemDsk(btnAtemDsk, nil, True);
end;

procedure TFormMaterias.btnHealthCheckClick(Sender: TObject);
var
  I, MissingCnt, RelinkedCnt: Integer;
  DirBusca, Cand: string;
begin
  MissingCnt := 0;
  for I := 0 to High(FListaCache) do
  begin
    FListaCache[I].ArquivoOk := (FListaCache[I].Caminho <> '') and
      (IsLiveSourceSpec(FListaCache[I].Caminho) or
       ArquivoExisteFast(NetMediaCache.ResolverCaminhoEfetivoRapido(FListaCache[I].Caminho)));
    if not FListaCache[I].ArquivoOk then
      Inc(MissingCnt);
  end;
  InvalidarDeckAtivo;

  if MissingCnt = 0 then
  begin
    WebSucesso(Format('Health Check Concluido: todas as %d entradas estao ONLINE e prontas para o culto.',
      [Length(FListaCache)]));
    Exit;
  end;

  if not WebConfirmar('Arquivos Offline Detectados',
    Format('Foram encontradas %d entrada(s) com arquivo ausente/offline.' + #13#10 +
           'Deseja selecionar uma pasta para relocalizar automaticamente em lote pelo nome do arquivo?',
           [MissingCnt])) then
    Exit;

  DirBusca := ExtractFilePath(ParamStr(0));
  if not SelectDirectory('Selecione a pasta onde estao as midias do culto:', '', DirBusca) then
    Exit;

  RelinkedCnt := 0;
  FCarregando := True;
  try
    for I := 0 to High(FListaCache) do
    begin
      if FListaCache[I].ArquivoOk or IsLiveSourceSpec(FListaCache[I].Caminho) then
        Continue;
      Cand := IncludeTrailingPathDelimiter(DirBusca) + ExtractFileName(FListaCache[I].Caminho);
      if FileExists(Cand) and PosicionarDatasetPorId(FListaCache[I].ID) then
      begin
        dmDados.qrMaterias.Edit;
        dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(Cand, 1, 300);
        dmDados.qrMaterias.Post;
        Inc(RelinkedCnt);
      end;
    end;
    if RelinkedCnt > 0 then
      dmDados.IB_Transaction1.CommitRetaining;
  finally
    FCarregando := False;
  end;

  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
  WebSucesso(Format('Relocalizacao concluida: %d de %d arquivo(s) reconectado(s).',
    [RelinkedCnt, MissingCnt]));
end;

procedure TFormMaterias.AtualizarTextoDuckingStatus;
begin
  if btnDuckingToggle = nil then Exit;
  if G_VMixCfg.DuckingEnabled then
  begin
    btnDuckingToggle.Caption := 'Ducking: ON';
    btnDuckingToggle.ButtonStyle := wbsAmber;
  end
  else
  begin
    btnDuckingToggle.Caption := 'Ducking: OFF';
    btnDuckingToggle.ButtonStyle := wbsDarkSlate;
  end;
end;

procedure TFormMaterias.btnNovaCapturaClick(Sender: TObject);
var
  SubTipo, Spec, Titulo: string;
  Ordem: Integer;
begin
  if not ExecutarDialogoNovaCaptura(SubTipo, Spec, Titulo) then Exit;
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) then Exit;

  Ordem := dmDados.qrMaterias.RecordCount + 1;
  dmDados.qrMaterias.Insert;
  if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
    dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
  dmDados.qrMaterias.FieldByName('TITULO').AsString := Copy(Titulo, 1, 100);
  dmDados.qrMaterias.FieldByName('TIPO').AsString := 'CAPTURA';
  dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(Spec, 1, 300);
  dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
  dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
  if dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil then
    dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString := SubTipo;
  if dmDados.qrMaterias.FindField('DISPOSITIVO_ID') <> nil then
    dmDados.qrMaterias.FieldByName('DISPOSITIVO_ID').AsString := Copy(Spec, 1, 300);
  if dmDados.qrMaterias.FindField('VOLUME') <> nil then
    dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
  if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
    dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
  if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
    dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
  dmDados.qrMaterias.Post;
  dmDados.IB_Transaction1.CommitRetaining;

  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnTitulosGCClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if ProjectionManager.ProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  ExecutarDialogoTitulosGC;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnMultiViewClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if ProjectionManager.ProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  ExecutarDialogoMultiView;
end;

procedure TFormMaterias.OnPresetCultoRecarregado(Sender: TObject);
begin
  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnPresetsCultoClick(Sender: TObject);
begin
  ExecutarDialogoPresetsCulto(OnPresetCultoRecarregado);
end;

procedure TFormMaterias.btnStreamRecClick(Sender: TObject);
begin
  ExecutarDialogoStreamRec(cboMonitores.ItemIndex);
end;

procedure TFormMaterias.btnPtzWebMidiClick(Sender: TObject);
var
  NotifyHwnd: HWND;
begin
  NotifyHwnd := Handle;
  if (Application <> nil) and (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
    NotifyHwnd := Application.MainForm.Handle;
  ExecutarDialogoPtzEControle(NotifyHwnd);
  ShortcutsMidiManager.RecarregarDoBanco;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnDuckingToggleClick(Sender: TObject);
begin
  G_VMixCfg.DuckingEnabled := not G_VMixCfg.DuckingEnabled;
  AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
    G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);
  if dmDados <> nil then
    dmDados.SalvarConfigVMixIni;
  AtualizarTextoDuckingStatus;
end;

function ExtrairCampoPipeMat(const S: string; AIndex: Integer): string;
var
  P, Idx: Integer;
  Rem: string;
begin
  Result := '';
  Rem := S;
  Idx := 0;
  while True do
  begin
    P := Pos('|', Rem);
    if P = 0 then
    begin
      if Idx = AIndex then
        Result := Rem;
      Exit;
    end;
    if Idx = AIndex then
    begin
      Result := Copy(Rem, 1, P - 1);
      Exit;
    end;
    Rem := Copy(Rem, P + 1, MaxInt);
    Inc(Idx);
    if Idx > 16 then Exit;
  end;
end;

function TFormMaterias.BuildGtPayloadFromCaminho(const ATitulo, ACaminho: string): TGtTitlePayload;
var
  Spec, KindPart, HeadPart, SubPart: string;
begin
  Result := DefaultGtTitlePayload(gtkLowerThird);
  Spec := Trim(ACaminho);
  if SameText(Copy(Spec, 1, 5), 'GT://') then
    Spec := Trim(Copy(Spec, 6, MaxInt));
  KindPart := UpperCase(Trim(ExtrairCampoPipeMat(Spec, 0)));
  if KindPart = 'TIMER' then
    Result := DefaultGtTitlePayload(gtkTimer)
  else if KindPart = 'TICKER' then
    Result := DefaultGtTitlePayload(gtkTicker)
  else if KindPart = 'VERSICULO' then
    Result := DefaultGtTitlePayload(gtkVersiculo)
  else if (KindPart = 'WMB') or (KindPart = 'MENSAGEM') then
    Result := DefaultGtTitlePayload(gtkWmbCitacao)
  else if KindPart = 'HINO' then
    Result := DefaultGtTitlePayload(gtkHinoLetra)
  else if KindPart = 'CARD' then
    Result := DefaultGtTitlePayload(gtkCardAviso);

  HeadPart := Trim(ExtrairCampoPipeMat(Spec, 1));
  SubPart := Trim(ExtrairCampoPipeMat(Spec, 2));
  if HeadPart <> '' then
    Result.Headline := HeadPart
  else if Trim(ATitulo) <> '' then
    Result.Headline := Trim(ATitulo);
  if SubPart <> '' then
    Result.Subhead := SubPart;
end;

procedure TFormMaterias.IniciarGravacaoRemotaSemModal;
var
  Perfis: TStreamProfileArray;
  Prof: TStreamProfileInfo;
  MicDevs: TCaptureDeviceArray;
  AudioDev: string;
  I: Integer;
  Achou: Boolean;
  PtTL, PtBR: TPoint;
  CapRect: TRect;
  PCapRect: PRect;
begin
  if StreamRecorderEngine.EstaAtivo then Exit;
  Achou := False;
  StreamRecorderEngine.ListarPerfisDoBanco(Perfis);
  for I := 0 to High(Perfis) do
  begin
    if SameText(Perfis[I].Nome, G_VMixCfg.StreamProfileName) and Perfis[I].Ativo and
       SameText(Perfis[I].Protocolo, 'FILE') then
    begin
      Prof := Perfis[I];
      Achou := True;
      Break;
    end;
  end;
  if not Achou then
  begin
    for I := 0 to High(Perfis) do
      if Perfis[I].Ativo and SameText(Perfis[I].Protocolo, 'FILE') then
      begin
        Prof := Perfis[I];
        Achou := True;
        Break;
      end;
  end;
  if not Achou then
  begin
    Finalize(Prof);
    FillChar(Prof, SizeOf(Prof), 0);
    Prof.Nome := G_VMixCfg.StreamProfileName;
    if Prof.Nome = '' then Prof.Nome := 'Gravacao Local HD (MP4)';
    Prof.Protocolo := 'FILE';
    Prof.VideoKbps := EnsureRange(G_VMixCfg.StreamVideoKbps, 400, 35000);
    Prof.AudioKbps := EnsureRange(G_VMixCfg.StreamAudioKbps, 64, 320);
    Prof.Fps := EnsureRange(G_VMixCfg.StreamFps, 15, 60);
    Prof.Largura := EnsureRange(G_VMixCfg.StreamWidth, 640, 3840);
    Prof.Altura := EnsureRange(G_VMixCfg.StreamHeight, 360, 2160);
    Prof.PresetEncoder := G_VMixCfg.StreamPresetEncoder;
    Prof.HwEncoder := G_VMixCfg.StreamHwEncoder;
    Prof.RecordFolder := G_VMixCfg.RecordFolder;
    Prof.RecordFormat := G_VMixCfg.RecordFormat;
    Prof.Ativo := True;
  end;

  { Resolve dispositivo de audio configurado ou autodetecta primeiro dispositivo DirectShow (INST-14) }
  if SameText(Trim(G_VMixCfg.StreamAudioDevice), 'NONE') then
    AudioDev := ''
  else if Trim(G_VMixCfg.StreamAudioDevice) <> '' then
    AudioDev := Trim(G_VMixCfg.StreamAudioDevice)
  else
  begin
    AudioDev := '';
    ListarMicrofonesDirectShow(MicDevs);
    if Length(MicDevs) > 0 then
      AudioDev := MicDevs[0].FriendlyName;
  end;

  { Em operacao de monitor unico sem FormExibicao visivel, captura a regiao do monitor Program }
  PCapRect := nil;
  if ((FormExibicao = nil) or (not FormExibicao.Visible)) and
     (pnlBoxProgram <> nil) and pnlBoxProgram.Showing and (pnlBoxProgram.ClientWidth >= 128) and
     (pnlBoxProgram.ClientHeight >= 96) then
  begin
    PtTL := pnlBoxProgram.ClientToScreen(Point(0, 0));
    PtBR := pnlBoxProgram.ClientToScreen(Point(pnlBoxProgram.ClientWidth, pnlBoxProgram.ClientHeight));
    CapRect := Rect(PtTL.X, PtTL.Y, PtBR.X, PtBR.Y);
    PCapRect := @CapRect;
  end;

  StreamRecorderEngine.IniciarGravacaoOuStream(Prof, cboMonitores.ItemIndex, AudioDev, False, PCapRect);
end;

procedure TFormMaterias.GarantirListaCarregadaLeve;
begin
  if (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    if (not dmDados.qrMaterias.Active) or (Length(FListaCache) = 0) then
      RecarregarListaRemota
    else
      PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.DefinirTransicaoRemota(const AStyleStr: string; ADuracaoMs: Integer);
var
  Nome: string;
begin
  if Trim(AStyleStr) <> '' then
    FTransitionStyle := uTransicao.StrToVMixTransitionStyle(AStyleStr, FTransitionStyle);

  Nome := NomeEstiloTransicao(FTransitionStyle);
  if btnTransStyle <> nil then
    btnTransStyle.Caption := 'Efeito: ' + Nome;
  if btnFade <> nil then
  begin
    if FTransitionStyle = vtsStinger then
      btnFade.Caption := 'Stinger [Vinheta]'
    else
      btnFade.Caption := Nome + ' [Take]';
  end;

  if (ADuracaoMs >= 50) and (edtFadeMs <> nil) then
    edtFadeMs.Text := IntToStr(EnsureRange(ADuracaoMs, 50, 5000));

  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.ExecutarTakeTransicaoRemota(const AStyleStr: string; ADuracaoMs: Integer);
begin
  if (Trim(AStyleStr) <> '') or (ADuracaoMs > 0) then
    DefinirTransicaoRemota(AStyleStr, ADuracaoMs);

  if FTransitionStyle = vtsCut then
    btnCutClick(Self)
  else
    btnFadeClick(Self);
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.OnExecutarAcaoRemotaOuAtalho(const AAcao, AParam: string);
var
  Acao, StyleArg: string;
  Idx, Canal, TargetId, DurMs, Slot: Integer;
begin
  Acao := UpperCase(Trim(AAcao));
  if (Acao = 'TAKE_FADE') or (Acao = 'TAKE_TRANSITION') then
  begin
    StyleArg := Trim(ExtrairCampoPipeMat(AParam, 0));
    DurMs := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 1)), 0);
    ExecutarTakeTransicaoRemota(StyleArg, DurMs);
  end
  else if Acao = 'SET_TRANSITION' then
  begin
    StyleArg := Trim(ExtrairCampoPipeMat(AParam, 0));
    DurMs := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 1)), 0);
    DefinirTransicaoRemota(StyleArg, DurMs);
  end
  else if Acao = 'TRANS_SLOT' then
  begin
    Slot := EnsureRange(StrToIntDef(Trim(AParam), 1), 1, 4);
    ExecutarTransicaoComEstilo(G_VMixCfg.TransSlots[Slot].Style, G_VMixCfg.TransSlots[Slot].DurationMs);
  end
  else if Acao = 'CUT' then
    btnCutClick(Self)
  else if Acao = 'FTB' then
    btnFTBClick(Self)
  else if (Acao = 'FULLSCREEN_TOGGLE') or (Acao = 'FULLSCREEN') then
    btnFullscreenTelaoClick(Self)
  else if Acao = 'OVERLAY_TOGGLE' then
  begin
    Canal := EnsureRange(StrToIntDef(AParam, 3), 1, 4);
    if FormExibicao = nil then
      Application.CreateForm(TFormExibicao, FormExibicao);
    FormExibicao.ConfigurarPainelHostPadrao(pnlBoxProgram);
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
    if FormExibicao.OverlayCanalAtivo(Canal) then
      FormExibicao.DesativarOverlayCanal(Canal)
    else
    begin
      Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
      if Idx < 0 then
        Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx < 0 then Idx := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
      if Idx >= 0 then
      begin
        FormExibicao.ConfigurarChromaOverlay(Canal, FListaCache[Idx].ChromaAtivo,
          FListaCache[Idx].ChromaCor, FListaCache[Idx].ChromaTol);
        FormExibicao.AlternarOverlayCanal(Canal, FListaCache[Idx].Titulo,
          ResolverTipoOverlay(FListaCache[Idx]), FListaCache[Idx].Caminho, FListaCache[Idx].ID);
      end;
    end;
    AtualizarBotoesBarraPro;
    InvalidarDeckAtivo;
  end
  else if Acao = 'REC_TOGGLE' then
  begin
    if StreamRecorderEngine.EstaAtivo then
      StreamRecorderEngine.Parar
    else
      IniciarGravacaoRemotaSemModal;
  end
  else if Acao = 'SELECT_PREVIEW' then
  begin
    TargetId := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 0)), 0);
    if TargetId > 0 then
      SelecionarMateriaPorID(TargetId, True);
  end
  else if Acao = 'MATERIA_PROJETAR' then
  begin
    TargetId := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 0)), 0);
    StyleArg := Trim(ExtrairCampoPipeMat(AParam, 1));
    DurMs := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 2)), 0);
    if TargetId > 0 then
      ProjetarMateriaPorIDRemoto(TargetId, False, StyleArg, DurMs);
  end
  else if Acao = 'MATERIA_CUT' then
  begin
    TargetId := StrToIntDef(Trim(ExtrairCampoPipeMat(AParam, 0)), 0);
    if TargetId > 0 then
      ProjetarMateriaPorIDRemoto(TargetId, True);
  end
  else if Acao = 'SET_VOLUME' then
  begin
    tbVolumeVideo.Position := EnsureRange(StrToIntDef(Trim(AParam), tbVolumeVideo.Position), 0, 100);
    if FIdProgramAtivo > 0 then
    begin
      Idx := ObterIndiceCachePorId(FIdProgramAtivo);
      if Idx >= 0 then
        FListaCache[Idx].Volume := tbVolumeVideo.Position;
    end;
    AplicarVolumeEfetivoProgram(True);
  end
  else if Acao = 'MASTER_MUTE' then
  begin
    AudioMixerEngine.SetBusMute(busMaster, not AudioMixerEngine.GetBus(busMaster).Muted);
    AudioMixerEngine.SalvarBusNoBanco(busMaster);
    AplicarVolumeEfetivoProgram(True);
    if pbAudioMixer <> nil then pbAudioMixer.Invalidate;
    if pbAudioDock <> nil then pbAudioDock.Invalidate;
  end
  else if Acao = 'NEXT_INPUT' then
    AcionarAutoPlayProximoItem
  else if (Acao = 'BROWSER_NAVIGATE') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.NavegarWebBrowser(AParam);
    AtualizarBarraWebBrowserProgram;
  end
  else if (Acao = 'BROWSER_RELOAD') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserRecarregar
  else if (Acao = 'BROWSER_BACK') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserVoltar
  else if (Acao = 'BROWSER_FORWARD') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
    FormExibicao.WebBrowserAvancar
  else if (Acao = 'BROWSER_KEYBOARD') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    if Trim(AParam) = '' then
      FormExibicao.WebBrowserDefinirTeclado(not FormExibicao.WebBrowserTecladoAtivo)
    else
      FormExibicao.WebBrowserDefinirTeclado((Trim(AParam) = '1') or SameText(Trim(AParam), 'TRUE'));
    AtualizarBarraWebBrowserProgram;
  end
  else if (Acao = 'BROWSER_MOUSE') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    if Trim(AParam) = '' then
      FormExibicao.WebBrowserDefinirMouse(not FormExibicao.WebBrowserMouseAtivo)
    else
      FormExibicao.WebBrowserDefinirMouse((Trim(AParam) = '1') or SameText(Trim(AParam), 'TRUE'));
    AtualizarBarraWebBrowserProgram;
  end
  else if (Acao = 'BROWSER_ZOOM') and (FormExibicao <> nil) and FormExibicao.WebBrowserAtivo then
  begin
    FormExibicao.WebBrowserDefinirZoom(StrToIntDef(Trim(AParam), 100));
    AtualizarBarraWebBrowserProgram;
  end;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.PublicarSnapshotWeb;
var
  Snap: TVMixStatusSnapshot;
  Tel: TStreamTelemetry;
  I: Integer;
begin
  Finalize(Snap);
  FillChar(Snap, SizeOf(Snap), 0);
  Snap.ProgramMateriaId := FIdProgramAtivo;
  Snap.ProgramTitle := FTituloProgramAtivo;
  Snap.PreviewMateriaId := FIdPreviewAtivo;
  Snap.PreviewTitle := FTituloPreviewAtivo;
  Snap.TransitionStyle := NomeEstiloTransicao(FTransitionStyle);
  Snap.FadeToBlack := FFTBAtivo;

  Tel := StreamRecorderEngine.ObterTelemetria;
  Snap.RecordingActive := Tel.Active and SameText(Tel.Mode, 'FILE');
  Snap.StreamingActive := Tel.Active and (not SameText(Tel.Mode, 'FILE'));
  Snap.StreamFps := Tel.Fps;
  Snap.StreamKbps := Tel.BitrateKbps;

  if FormExibicao <> nil then
  begin
    Snap.Overlay1Active := FormExibicao.OverlayCanalAtivo(1);
    Snap.Overlay2Active := FormExibicao.OverlayCanalAtivo(2);
    Snap.Overlay3Active := FormExibicao.OverlayCanalAtivo(3);
    Snap.Overlay4Active := FormExibicao.OverlayCanalAtivo(4);
  end;

  Snap.MasterPeakL := FVUMaster;
  Snap.MasterPeakR := FVUMaster;

  SetLength(Snap.Inputs, Length(FListaCache));
  for I := 0 to High(FListaCache) do
  begin
    Snap.Inputs[I].IdMateria := FListaCache[I].ID;
    Snap.Inputs[I].Titulo := FListaCache[I].Titulo;
    Snap.Inputs[I].SubTipo := FListaCache[I].FonteSubTipo;
    Snap.Inputs[I].IsPreview := (FIdPreviewAtivo > 0) and (FListaCache[I].ID = FIdPreviewAtivo);
    Snap.Inputs[I].IsProgram := (FIdProgramAtivo > 0) and (FListaCache[I].ID = FIdProgramAtivo);
    Snap.Inputs[I].OverlayCanal := FListaCache[I].OverlayCanal;
    Snap.Inputs[I].ChromaAtivo := FListaCache[I].ChromaAtivo;
    Snap.Inputs[I].AudioMuted := not FListaCache[I].AudioAtivo;
  end;

  WebControllerServer.AtualizarSnapshot(Snap);
end;

procedure TFormMaterias.SelecionarMateriaPorID(AIdMateria: Integer; ARemotoRapido: Boolean);
var
  Achou, OldSup: Boolean;
begin
  if AIdMateria <= 0 then Exit;
  if not dmDados.qrMaterias.Active then
    dmDados.AbrirDatasetsOperacionais;

  { Evita recarregar Preview/DirectShow se este ID ja esta selecionado }
  if (FIdPreviewAtivo > 0) and (FIdPreviewAtivo = AIdMateria) then
  begin
    PublicarSnapshotWeb;
    Exit;
  end;

  Achou := PosicionarDatasetPorId(AIdMateria);
  if not Achou then
  begin
    RecarregarListaRemota;
    Achou := PosicionarDatasetPorId(AIdMateria);
  end;

  if Achou then
  begin
    if ARemotoRapido then
    begin
      OldSup := FSuprimirAutoLoadPreviewVideo;
      FSuprimirAutoLoadPreviewVideo := True;
      try
        AtualizarPreviewItem;
      finally
        FSuprimirAutoLoadPreviewVideo := OldSup;
      end;
    end
    else
      AtualizarPreviewItem;

    if pbCards <> nil then pbCards.Invalidate;
    if pbPlaylist <> nil then pbPlaylist.Invalidate;
    PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.RecarregarListaRemota;
begin
  if (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    if dmDados.qrMaterias.Active then
      dmDados.qrMaterias.Refresh
    else
      dmDados.qrMaterias.Open;
    SincronizarCacheMaterias;
    InvalidarDeckAtivo;
    PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.ProjetarMateriaPorIDRemoto(AIdMateria: Integer; AUsarCut: Boolean;
  const AStyleStr: string; ADuracaoMs: Integer);
begin
  if AIdMateria <= 0 then Exit;
  if (Trim(AStyleStr) <> '') or (ADuracaoMs > 0) then
    DefinirTransicaoRemota(AStyleStr, ADuracaoMs);

  SelecionarMateriaPorID(AIdMateria, True);
  if AUsarCut or (FTransitionStyle = vtsCut) then
    btnCutClick(Self)
  else
    btnFadeClick(Self);
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnAddAgendaClick(Sender: TObject);
var
  Idx, IdMat: Integer;
  Tit, Tipo, Cam: string;
begin
  IdMat := 0;
  Tit := '';
  Tipo := '';
  Cam := '';
  Idx := ObterIndiceCachePorId(FIdPreviewAtivo);
  if Idx < 0 then Idx := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
  if (Idx >= 0) and (Idx <= High(FListaCache)) then
  begin
    IdMat := FListaCache[Idx].ID;
    Tit := Trim(FListaCache[Idx].Titulo);
    Tipo := Trim(FListaCache[Idx].Tipo);
    Cam := Trim(FListaCache[Idx].Caminho);
  end
  else if (dmDados <> nil) and dmDados.qrMaterias.Active and (not dmDados.qrMaterias.IsEmpty) then
  begin
    IdMat := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
    Tit := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
    Tipo := Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString);
    Cam := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
  end;

  if (IdMat <= 0) or (Tit = '') then
  begin
    WebAlerta('Selecione uma mat'#233'ria ou entrada no Deck para adicionar '#224' Agenda do Culto.',
      'Nenhuma Entrada Selecionada', wdkInfo);
    Exit;
  end;

  if AgendaAdicionarItem('MATERIA', Tit, Tipo, IdMat, Cam) > 0 then
    WebSucesso('Mat'#233'ria "' + Tit + '" adicionada '#224' Agenda do Culto!');
end;

function TFormMaterias.CopiarAmostraEntradaParaBitmap(AIdMateria: Integer;
  const ACaminho, ATipo: string; ADest: TBitmap): Boolean;
var
  Efetivo: string;
  Pic: TPicture;
  Thumb: TBitmap;
  Idx: Integer;
begin
  Result := False;
  if ADest = nil then Exit;
  ADest.PixelFormat := pf32bit;
  ADest.Width := 280;
  ADest.Height := 160;
  ADest.Canvas.Brush.Color := RGB(10, 15, 28);
  ADest.Canvas.FillRect(Rect(0, 0, 280, 160));

  { 1. Se esta entrada esta AO VIVO no Program agora, captura o quadro real em exibicao }
  if (AIdMateria > 0) and (FIdProgramAtivo = AIdMateria) and (FormExibicao <> nil) and
     FormExibicao.CopiarQuadroAtualProgram(ADest, 280, 160) then
  begin
    Result := True;
    Exit;
  end;

  { 2. Se for imagem em disco/cache, carrega via GDI+ na resolucao do preview mantendo proporcao }
  Efetivo := NetMediaCache.ResolverCaminhoEfetivoRapido(ACaminho);
  if SameText(Trim(ATipo), 'IMAGEM') and (Efetivo <> '') and ArquivoExisteFast(Efetivo) then
  begin
    Pic := TPicture.Create;
    try
      if LoadImageGdip(Efetivo, Pic, RGB(10, 15, 28)) and (Pic.Graphic <> nil) and (Pic.Width > 0) then
      begin
        Thumb := TBitmap.Create;
        try
          Thumb.PixelFormat := pf32bit;
          Thumb.Width := Pic.Width;
          Thumb.Height := Pic.Height;
          Thumb.Canvas.Draw(0, 0, Pic.Graphic);
          DesenharBitmapProporcional(ADest.Canvas, Rect(0, 0, 280, 160), Thumb);
        finally
          Thumb.Free;
        end;
        Result := True;
        Exit;
      end;
    finally
      Pic.Free;
    end;
  end;

  { 3. Se for video ou captura com miniatura ja extraida no cache, desenha a miniatura }
  Thumb := nil;
  Idx := ObterIndiceCachePorId(AIdMateria);
  if (Idx >= 0) and (FListaCache[Idx].ThumbBmp <> nil) and (FListaCache[Idx].ThumbBmp.Width > 0) then
    Thumb := FListaCache[Idx].ThumbBmp
  else if Trim(ACaminho) <> '' then
    Thumb := ObterThumbCachePorID(AIdMateria, ACaminho, ATipo, False);

  if (Thumb <> nil) and (Thumb.Width > 0) then
  begin
    DesenharBitmapProporcional(ADest.Canvas, Rect(0, 0, 280, 160), Thumb);
    Result := True;
  end;
end;

procedure LimparFilaThumbsPendente;
var
  I: Integer;
begin
  if not G_ThumbCSAlive then Exit;
  EnterCriticalSection(G_ThumbQueueCS);
  try
    if G_ThumbQueue <> nil then
    begin
      for I := 0 to G_ThumbQueue.Count - 1 do
        TObject(G_ThumbQueue[I]).Free;
      G_ThumbQueue.Clear;
    end;
  finally
    LeaveCriticalSection(G_ThumbQueueCS);
  end;
end;

var
  G_ThumbWaitStart: Cardinal;

initialization
  InitializeCriticalSection(G_ThumbGdipCS);
  InitializeCriticalSection(G_ThumbQueueCS);
  G_ThumbQueue := TList.Create;
  G_ThumbCSAlive := True;
  RegisterClass(TFormMaterias);

finalization
  G_ThumbShuttingDown := True;
  G_ThumbGdipReady := False;
  if G_ThumbCSAlive then
  begin
    LimparFilaThumbsPendente;
    G_ThumbWaitStart := GetTickCount;
    while (G_ThumbWorkersAtivos > 0) and ((GetTickCount - G_ThumbWaitStart) < 2000) do
      Sleep(10);
    G_ThumbCSAlive := False;
    FreeAndNil(G_ThumbQueue);
    DeleteCriticalSection(G_ThumbQueueCS);
    DeleteCriticalSection(G_ThumbGdipCS);
  end;

end.
