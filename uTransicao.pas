unit uTransicao;

{==============================================================================
  Letras Utility - Motor de Composicao Visual e Transicoes vMix Pro
  Suporta:
    1) Transicoes de Video Reais por Hardware (Crossfade/Dissolve, Wipe H, Wipe V, FTB)
       usando janelas WS_EX_LAYERED sobre o pipeline GPU (Media Foundation / EVR).
    2) 4 Canais de Overlay Independentes (vMix Overlays 1, 2, 3, 4):
       - Canal 1: PIP Canto Inferior Direito (Imagem ou Video ao vivo)
       - Canal 2: PIP Canto Superior Direito (Imagem ou Video ao vivo)
       - Canal 3: Lower Third / Terco Inferior Broadcast (Banner / GC / Titulo)
       - Canal 4: PIP Canto Superior Esquerdo (Imagem ou Video ao vivo)
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls, Math,
  IniFiles, uWebIcons, uWebButton, uDirectShowPlayer, uVMixContracts, uGtTitler;

type
  TVMixTransitionStyle = uVMixContracts.TVMixTransitionStyle;

  TSlideTransitionCurve = (
    stcCosine,      { Curva trigonometrica suave estilo PowerPoint: 0.5 * (1 - cos(pi * t)) }
    stcSmoothstep,  { Hermite cubico: t*t*(3 - 2*t) }
    stcLinear       { Interpolacao linear }
  );

  TSlideTransitionEngineConfig = record
    UsarGPU: Boolean;
    Curva: TSlideTransitionCurve;
    UsarVSync: Boolean;
    FpsFallback: Integer;
    VideoModoGPU: Boolean;
    UsarMMCSS: Boolean;
    PrerollTimeoutMs: Integer;
    PreloadPreviewTBar: Boolean;
  end;

  TVideoPullFrameProc = function(ASlotIdx: Integer; const AD3D11Tex: IUnknown;
    ATargW, ATargH: Integer; out ADxgiAtualizado: Boolean): Boolean of object;

const
  WM_STAGE_TRANS_DONE = WM_APP + 412;

  vtsFade          = uVMixContracts.vtsFade;
  vtsWipeH         = uVMixContracts.vtsWipeH;
  vtsWipeV         = uVMixContracts.vtsWipeV;
  vtsCut           = uVMixContracts.vtsCut;
  vtsSlideH        = uVMixContracts.vtsSlideH;
  vtsZoom          = uVMixContracts.vtsZoom;
  vtsStinger       = uVMixContracts.vtsStinger;
  vtsMerge         = uVMixContracts.vtsMerge;
  vtsFly           = uVMixContracts.vtsFly;
  vtsCrossZoom     = uVMixContracts.vtsCrossZoom;
  vtsVerticalSlide = uVMixContracts.vtsVerticalSlide;
  vtsWipeReverse   = uVMixContracts.vtsWipeReverse;
  vtsForma         = uVMixContracts.vtsForma;
  vtsFormaCirculo  = uVMixContracts.vtsFormaCirculo;
  vtsFormaLosango  = uVMixContracts.vtsFormaLosango;
  vtsFormaCruz     = uVMixContracts.vtsFormaCruz;

type
  TOverlayBlendFunc = packed record
    BlendOp: Byte;
    BlendFlags: Byte;
    SourceConstantAlpha: Byte;
    AlphaFormat: Byte;
  end;

  TOverlayULWProc = function(hwnd: HWND; hdcDst: HDC; pptDst: PPoint;
    psize: PSize; hdcSrc: HDC; pptSrc: PPoint; crKey: COLORREF;
    pblend: Pointer; dwFlags: DWORD): BOOL; stdcall;

  { Palco de Transicao de Slides por Hardware Direct3D 9Ex + VSync em Thread Dedicada
    (Arquitetura equivalente ao PowerPoint: Dual-Texture Shader + DwmFlush / Present) }
  TSlideGpuStage = class(TWinControl)
  private
    FCritSec: TRTLCriticalSection;
    FStreamExecLock: array[0..1] of TRTLCriticalSection;
    FWakeEvent: THandle;
    FRenderThread: TThread;
    FCfg: TSlideTransitionEngineConfig;
    FMonitorRect: TRect;

    FD3D9Lib: HMODULE;
    FD3D11Lib: HMODULE;
    FDXGI1Lib: HMODULE;
    FMFPlatLib: HMODULE;
    FGpu: Pointer;         { PD3D9StageState: interfaces COM gerenciadas }
    FActiveAdapter: UINT;
    FBackW: Integer;
    FBackH: Integer;
    FGpuAtivo: Boolean;
    FDxgiAtivo: Boolean;
    FGpuFalhouDefinitivo: Boolean;
    FDeviceNeedsReset: Boolean;
    FUsePixelShader: Boolean;

    { Modelo Dual-Slot fisico 0/1: FProgIdx eh o Program ativo; (1 - FProgIdx) eh Incoming/Preview }
    FProgIdx: Integer;
    FHasSlot: array[0..1] of Boolean;
    FStreamActive: array[0..1] of Boolean;
    FStreamPull: array[0..1] of TVideoPullFrameProc;
    FSlotProfile: array[0..1] of TInputProProfile;
    FForcePresent: Boolean;
    FNotifyHwnd: HWND;
    FNotifyMsg: UINT;

    { Espelho de pixels BGRA 32bpp alinhados top-down (UI upload + fallback SW/Reset) }
    FSwW: Integer;
    FSwH: Integer;
    FSwStride: Integer;
    FSwBufBytes: Integer;
    FSwBits: array[0..1] of Pointer;
    FSwBitsSnap: Pointer;
    FSwMemDC: HDC;
    FSwDibFront: HBITMAP;
    FSwOldBmp: HBITMAP;
    FSwBitsFront: Pointer;
    FUploadScratch: TBitmap;
    FStingerScratch: TBitmap;

    { Estado da animacao de transicao + Fade-to-Black }
    FTransAtiva: Boolean;
    FTransStyle: TVMixTransitionStyle;
    FTransDuracaoMs: Integer;
    FTransStartQPC: Int64;
    FTransStartTick: Cardinal;
    FTransLastFrac: Double;
    FFtbAnimAtiva: Boolean;
    FFtbGain: Double;      { 1.0 = normal, 0.0 = preto }
    FFtbGainStart: Double;
    FFtbGainTarget: Double;
    FFtbDuracaoMs: Integer;
    FFtbStartQPC: Int64;
    FFtbStartTick: Cardinal;
    FQPFreq: Int64;
    FLastDrawMix: Double;
    FLastDrawStyle: TVMixTransitionStyle;
    FLastDrawFtb: Double;
    FLastRenderMs: Double;
    FCurrentFps: Double;
    FFpsCounter: Integer;
    FFpsWindowTick: Cardinal;

    function GetTemImagem: Boolean;
    function GetProgSlotIndex: Integer;
    function GetDestSlotIndex: Integer;
    function GarantirD3DExCarregado: Boolean;
    function GarantirDxgiD3D11DeviceLocked: Boolean;
    function GarantirStreamSharedTexturesLocked(W, H: Integer): Boolean;
    procedure LiberarDxgiDeviceLocked;
    procedure LiberarStreamSharedTexturesLocked;
    function CopiarStreamDxgiParaSlotTexLocked(ASlotIdx: Integer): Boolean;
    function ResolverAdapterParaJanela: UINT;
    procedure LiberarRecursosVram;
    procedure LiberarDispositivoGpu;
    procedure LiberarBuffersSw;
    function GarantirBuffersSw(W, H: Integer): Boolean;
    function GarantirDispositivoGpu(W, H: Integer): Boolean;
    function ConverterBitmapParaBgTopDown(ABmp: TBitmap; DstBits: Pointer; W, H: Integer): Boolean;
    function ConverterRawBgraParaBgTopDown(Bits: Pointer; Stride, SrcW, SrcH: Integer;
      TopDown: Boolean; DstBits: Pointer; W, H: Integer): Boolean;
    function UploadSwParaTexturaGpu(SrcBits: Pointer; W, H: Integer; const DstTex: Pointer): Boolean;
    procedure DesenharCenaGpu(const Tex0, Tex1: Pointer; AStyle: TVMixTransitionStyle;
      ASmoothProg, AFtbGain: Double; W, H: Integer);
    function RenderizarFrameGpuEm(const TargetRT: Pointer; AStyle: TVMixTransitionStyle;
      ASmoothProg, AFtbGain: Double; W, H: Integer): Boolean;
    function CapturarInterpolacaoAtualParaProgLocked: Boolean;
    procedure DesenharCenaSoftware(AStyle: TVMixTransitionStyle; ASmoothProg, AFtbGain: Double);
    procedure RenderizarAtualLocked(PresentToWindow: Boolean);
    procedure ConcluirAnimacoesExpiradasLocked(NowQPC: Int64; NowTick: Cardinal;
      out ANotifyOldSlot, ANotifyNewSlot: Integer);
    procedure SinalizarThreadRender;
    procedure RenderLoopWorker(AThread: TThread);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Msg: TWMPaint); message WM_PAINT;
    procedure WMLButtonDblClk(var Msg: TWMLButtonDblClk); message WM_LBUTTONDBLCLK;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure RecarregarConfig;
    procedure DefinirMonitorRect(const R: TRect);
    procedure ConfigurarNotificacaoTransicao(AHwnd: HWND; AMsg: UINT);
    procedure AquecerMotor;
    procedure ExibirBitmapImediato(ABmp: TBitmap);
    procedure CapturarCenaAtualComoOrigem;
    procedure PrepararDestinoTransicao(ABmp: TBitmap);
    procedure IniciarTransicaoPreparada(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
    procedure TransicionarParaBitmap(ABmp: TBitmap; AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
    procedure AplicarProgressoManual(APct0a100: Integer; AStyle: TVMixTransitionStyle);
    procedure ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);
    function CopiarCenaAtualParaBitmap(ADest: TBitmap): Boolean;
    function CopiarCenaReduzidaParaBitmap(ADest: TBitmap; MaxW, MaxH: Integer): Boolean;
    procedure PararTransicoes(ALimparImagens: Boolean = False);
    function EstaAnimando: Boolean;
    function MotorAtivoNome: string;

    { Pipeline GPU de streaming ao vivo (Video / Camera / Multi-Input) }
    function ObterDxgiDeviceManager: IUnknown;
    function ObterStreamTarget11(ASlotIdx: Integer; out AW, AH: Integer): IUnknown;
    procedure FlushD3D11Stream;
    procedure VincularStreamSlot(ASlotIdx: Integer; APullProc: TVideoPullFrameProc; ADrawOnce: Boolean = True);
    procedure DesvincularStreamSlot(ASlotIdx: Integer);
    procedure ConfigurarPerfilSlot(ASlotIdx: Integer; const AProfile: TInputProProfile);
    procedure AtualizarFrameStreamBGRA(ASlotIdx: Integer; Bits: Pointer; Stride, SrcW, SrcH: Integer;
      TopDown: Boolean);
    procedure NotificarFrameSlotPronto(ASlotIdx: Integer; AGpuDxgi: Boolean);
    procedure IniciarTransicaoParaSlot(ADestSlot: Integer; AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
    function ConfirmarPromocaoSlot: Integer;
    function CancelarSlotDestino: Integer;

    property GpuAtivo: Boolean read FGpuAtivo;
    property DxgiAtivo: Boolean read FDxgiAtivo;
    property TemImagem: Boolean read GetTemImagem;
    property ProgSlotIndex: Integer read GetProgSlotIndex;
    property DestSlotIndex: Integer read GetDestSlotIndex;
    property BackBufferW: Integer read FBackW;
    property BackBufferH: Integer read FBackH;
    property Config: TSlideTransitionEngineConfig read FCfg;
    property LastRenderMs: Double read FLastRenderMs;
    property CurrentFps: Double read FCurrentFps;
  published
    property OnDblClick;
  end;

  { Camada de Transicao / Snapshot / Fade-to-Black }
  TOverlayPreto = class(TCustomForm)
  private
    FDono: HWND;
    FSnapshot: TBitmap;
    FStageBmp: TBitmap;
    FOffsetX: Integer;
    FOffsetY: Integer;
    FZoomScale: Double;
    FStingerPct: Integer;
    FLastStyle: TVMixTransitionStyle;
    FSurfaceReady: Boolean;
    FSurfaceRect: TRect;
    FLastAlpha: Byte;
    FUseULW: Boolean;
    FUpdateLayeredWnd: TOverlayULWProc;
    procedure PrepararStageBase(W, H: Integer);
    procedure AtualizarSuperficieLayered(const ADstRect: TRect; ASrcX, ASrcY: Integer;
      Alpha: Byte; AForcarBitmap, ATrazParaTopo: Boolean);
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Msg: TMessage); message WM_MOUSEACTIVATE;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGND;
  public
    constructor CriarOverlay(ADonoHandle: HWND);
    destructor Destroy; override;
    procedure DefinirSnapshot(ABitmap: TBitmap);
    procedure LimparSnapshot;
    property Dono: HWND read FDono;
    procedure Posicionar(const R: TRect);
    procedure GarantirNoTopo;
    procedure DefinirAlpha(Alpha: Byte; const R: TRect);
    procedure AplicarProgressoFracao(const Frac0a1: Double; AStyle: TVMixTransitionStyle; const R: TRect);
    procedure AplicarProgressoTransicao(Pct0a100: Integer; AStyle: TVMixTransitionStyle; const R: TRect);
  end;

  { Canal de Overlay vMix Pro (Canais 1 a 4) sobre Video GPU }
  TOverlayCanalVMix = class(TCustomForm)
  private
    FDono: HWND;
    FCanal: Integer;
    FAtivo: Boolean;
    FIdMateria: Integer;
    FTitulo: string;
    FTipo: string;
    FCaminho: string;
    FImagemBmp: TBitmap;
    FPlayerPIP: TDirectShowPlayer;
    tmrLoopPIP: TTimer;
    FTmrFade: TTimer;
    FFadeMode: Integer;
    FFadeAlpha: Integer;
    FChromaActive: Boolean;
    FChromaColor: TColor;
    FChromaTolerance: Integer;
    FGtMode: Boolean;
    FGtAnim: TGtAnimationState;
    FLastMonitorRect: TRect;
    FLayeredBitmapMode: Boolean;
    procedure OnTimerPIP(Sender: TObject);
    procedure OnTimerFadeOverlay(Sender: TObject);
    procedure PrepararModoLayered(ALayeredBitmap: Boolean);
    procedure RenderizarChromaOverlay(const R: TRect);
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Msg: TMessage); message WM_MOUSEACTIVATE;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGnd;
  public
    constructor CriarCanal(ADonoHandle: HWND; ACanal: Integer);
    destructor Destroy; override;

    class function CalcularRectCanal(ACanal: Integer; const AMonitorRect: TRect): TRect;
    procedure AtivarOverlay(const ATitulo, ATipo, ACaminho: string; const AMonitorRect: TRect; AIdMateria: Integer = 0);
    procedure AtivarTituloGT(const APayload: TGtTitlePayload; const AMonitorRect: TRect);
    procedure ConfigurarChromaKey(AActive: Boolean; AKeyColor: TColor; ATolerance: Integer);
    procedure DesativarOverlay(AImediato: Boolean = False);
    procedure AtualizarPosicao(const AMonitorRect: TRect);

    property Canal: Integer read FCanal;
    property Ativo: Boolean read FAtivo;
    property IdMateria: Integer read FIdMateria write FIdMateria;
    property Titulo: string read FTitulo;
    property Tipo: string read FTipo;
    property Caminho: string read FCaminho;
    property GtMode: Boolean read FGtMode;
    property ChromaActive: Boolean read FChromaActive;
    property GtAnim: TGtAnimationState read FGtAnim;
  end;

  { Compositor de MultiView (ate 10 camadas configuraveis) }
  TMultiViewCompositor = class
  public
    class procedure CarregarPresetDoBanco(AIdPreset: Integer; out APreset: TMultiViewPreset);
    class procedure SalvarPresetNoBanco(AIdPreset: Integer; const ANomePreset: string; const APreset: TMultiViewPreset);
    class procedure ListarPresetsNoBanco(ALista, AIds: TStrings);
    class procedure ExcluirPresetNoBanco(AIdPreset: Integer);
    class procedure RenderizarParaBitmap(ABmp: TBitmap; const APreset: TMultiViewPreset;
      ACamadasBitmaps: array of TBitmap; const ALegendas: array of string);
  end;

function CurvaEasePowerPoint(const T: Double; ACurva: TSlideTransitionCurve = stcCosine): Double;
function LerConfigTransicaoGlobal: TSlideTransitionEngineConfig;
function StrToVMixTransitionStyle(const AStr: string;
  ADefault: TVMixTransitionStyle = vtsFade): TVMixTransitionStyle;
procedure LerTransicaoModuloINI(const ASecao: string; ADefaultStyle: TVMixTransitionStyle;
  ADefaultDuracaoMs: Integer; out AStyle: TVMixTransitionStyle; out ADuracaoMs: Integer);

procedure ChromaKeyBitmapToDib32(ASrc: TBitmap; ATargW, ATargH: Integer;
  AKeyColor: TColor; ATolerance: Integer; out hDib: HBITMAP; out pBits: Pointer);
procedure AplicarProcessamentoInputBitmap(ABmp: TBitmap; const AColor: TInputColorAdjust;
  const APos: TInputPositionTransform; const AKey: TInputKeyingCfg);
procedure AplicarProcessamentoBufferBGRA(DstBits: Pointer; W, H: Integer;
  const AColor: TInputColorAdjust; const AKey: TInputKeyingCfg);

function CapturarRegiao(const R: TRect): TBitmap;
function CapturarJanela(AHwnd: HWND): TBitmap;
procedure PreaquecerStingerAsync(const APathRaw: string);

implementation

uses
  MMSystem, ActiveX, IB_Components, IB_Access, udmDados, uCaptureDevice, uMediaNetCache;

type
  THMonitor = THandle;

  TD3DPresentParameters = packed record
    BackBufferWidth: UINT;
    BackBufferHeight: UINT;
    BackBufferFormat: DWORD;
    BackBufferCount: UINT;
    MultiSampleType: DWORD;
    MultiSampleQuality: DWORD;
    SwapEffect: DWORD;
    hDeviceWindow: HWND;
    Windowed: BOOL;
    EnableAutoDepthStencil: BOOL;
    AutoDepthStencilFormat: DWORD;
    Flags: DWORD;
    FullScreen_RefreshRateInHz: UINT;
    PresentationInterval: UINT;
  end;
  PD3DPresentParameters = ^TD3DPresentParameters;

  TD3DLockedRect = packed record
    Pitch: Integer;
    pBits: Pointer;
  end;

  TD3DViewport9 = packed record
    X, Y, Width, Height: DWORD;
    MinZ, MaxZ: Single;
  end;

  TD3DSlideVertex = packed record
    X, Y, Z, RHW: Single;
    Color: DWORD;
    U0, V0: Single;
    U1, V1: Single;
  end;

  IDirect3DDevice9Ex = interface;
  IDirect3DTexture9 = interface;
  IDirect3DSurface9 = interface;
  IDirect3DPixelShader9 = interface;

  IDirect3D9 = interface(IUnknown)
    ['{81BDCBCA-64D4-426d-AE8D-AD0147F4275C}']
    function RegisterSoftwareDevice(pInitializeFunction: Pointer): HResult; stdcall;
    function GetAdapterCount: UINT; stdcall;
    procedure _Slot5; stdcall;
    procedure _Slot6; stdcall;
    procedure _Slot7; stdcall;
    procedure _Slot8; stdcall;
    procedure _Slot9; stdcall;
    procedure _Slot10; stdcall;
    procedure _Slot11; stdcall;
    procedure _Slot12; stdcall;
    procedure _Slot13; stdcall;
    procedure _Slot14; stdcall;
    function GetAdapterMonitor(Adapter: UINT): THMonitor; stdcall;
    function CreateDevice(Adapter: UINT; DeviceType: DWORD; hFocusWindow: HWND;
      BehaviorFlags: DWORD; pPresentationParameters: PD3DPresentParameters;
      out ppReturnedDeviceInterface: IUnknown): HResult; stdcall;
  end;

  IDirect3D9Ex = interface(IDirect3D9)
    ['{02177241-69FC-400C-8FF1-93A44DF6861D}']
    procedure _Slot17; stdcall;
    procedure _Slot18; stdcall;
    procedure _Slot19; stdcall;
    function CreateDeviceEx(Adapter: UINT; DeviceType: DWORD; hFocusWindow: HWND;
      BehaviorFlags: DWORD; pPresentationParameters: PD3DPresentParameters;
      pFullscreenDisplayMode: Pointer;
      out ppReturnedDeviceInterface: IDirect3DDevice9Ex): HResult; stdcall;
    function GetAdapterLUID(Adapter: UINT; out pLUID: Int64): HResult; stdcall;
  end;

  IDirect3DSurface9 = interface(IUnknown)
    ['{0CFBAF3A-9FF6-429a-99B3-A2796AF8B89B}']
    procedure _Slot3; stdcall;
    procedure _Slot4; stdcall;
    procedure _Slot5; stdcall;
    procedure _Slot6; stdcall;
    procedure _Slot7; stdcall;
    procedure _Slot8; stdcall;
    procedure _Slot9; stdcall;
    procedure _Slot10; stdcall;
    procedure _Slot11; stdcall;
    procedure _Slot12; stdcall;
    function LockRect(out pLockedRect: TD3DLockedRect; pRect: PRect; Flags: DWORD): HResult; stdcall;
    function UnlockRect: HResult; stdcall;
    procedure _Slot15; stdcall;
    procedure _Slot16; stdcall;
  end;

  IDirect3DTexture9 = interface(IUnknown)
    ['{85C31227-3DE5-4f00-9B3A-F11AC38C18B5}']
    procedure _Slot3; stdcall;
    procedure _Slot4; stdcall;
    procedure _Slot5; stdcall;
    procedure _Slot6; stdcall;
    procedure _Slot7; stdcall;
    procedure _Slot8; stdcall;
    procedure _Slot9; stdcall;
    procedure _Slot10; stdcall;
    procedure _Slot11; stdcall;
    procedure _Slot12; stdcall;
    procedure _Slot13; stdcall;
    procedure _Slot14; stdcall;
    procedure _Slot15; stdcall;
    procedure _Slot16; stdcall;
    procedure _Slot17; stdcall;
    function GetSurfaceLevel(Level: UINT; out ppSurfaceLevel: IDirect3DSurface9): HResult; stdcall;
    function LockRect(Level: UINT; out pLockedRect: TD3DLockedRect; pRect: PRect; Flags: DWORD): HResult; stdcall;
    function UnlockRect(Level: UINT): HResult; stdcall;
    procedure _Slot21; stdcall;
  end;

  IDirect3DPixelShader9 = interface(IUnknown)
    ['{6D3BDBDC-5B02-4415-B852-CE5E8BCCB289}']
    procedure _Slot3; stdcall;
    procedure _Slot4; stdcall;
  end;

  IDirect3DDevice9 = interface(IUnknown)
    ['{D0223B96-BF7A-43fd-92BD-A43B0D82B9EB}']
    procedure _Slot3; stdcall;
    procedure _Slot4; stdcall;
    procedure _Slot5; stdcall;
    procedure _Slot6; stdcall;
    procedure _Slot7; stdcall;
    procedure _Slot8; stdcall;
    procedure _Slot9; stdcall;
    procedure _Slot10; stdcall;
    procedure _Slot11; stdcall;
    procedure _Slot12; stdcall;
    procedure _Slot13; stdcall;
    procedure _Slot14; stdcall;
    procedure _Slot15; stdcall;
    function Reset(pPresentationParameters: PD3DPresentParameters): HResult; stdcall;
    function Present(pSourceRect, pDestRect: PRect; hDestWindowOverride: HWND; pDirtyRegion: Pointer): HResult; stdcall;
    function GetBackBuffer(iSwapChain, iBackBuffer: UINT; BBType: DWORD; out ppBackBuffer: IDirect3DSurface9): HResult; stdcall;
    procedure _Slot19; stdcall;
    procedure _Slot20; stdcall;
    procedure _Slot21; stdcall;
    procedure _Slot22; stdcall;
    function CreateTexture(Width, Height, Levels: UINT; Usage, Format, Pool: DWORD;
      out ppTexture: IDirect3DTexture9; pSharedHandle: PHandle): HResult; stdcall;
    procedure _Slot24; stdcall;
    procedure _Slot25; stdcall;
    procedure _Slot26; stdcall;
    procedure _Slot27; stdcall;
    procedure _Slot28; stdcall;
    procedure _Slot29; stdcall;
    function UpdateSurface(pSourceSurface: IDirect3DSurface9; pSourceRect: PRect;
      pDestinationSurface: IDirect3DSurface9; pDestPoint: PPoint): HResult; stdcall;
    function UpdateTexture(pSourceTexture, pDestinationTexture: IDirect3DTexture9): HResult; stdcall;
    function GetRenderTargetData(pRenderTarget, pDestSurface: IDirect3DSurface9): HResult; stdcall;
    procedure _Slot33; stdcall;
    function StretchRect(pSourceSurface: IDirect3DSurface9; pSourceRect: PRect;
      pDestSurface: IDirect3DSurface9; pDestRect: PRect; Filter: DWORD): HResult; stdcall;
    function ColorFill(pSurface: IDirect3DSurface9; pRect: PRect; color: DWORD): HResult; stdcall;
    function CreateOffscreenPlainSurface(Width, Height, Format, Pool: DWORD;
      out ppSurface: IDirect3DSurface9; pSharedHandle: PHandle): HResult; stdcall;
    function SetRenderTarget(RenderTargetIndex: DWORD; pRenderTarget: IDirect3DSurface9): HResult; stdcall;
    function GetRenderTarget(RenderTargetIndex: DWORD; out ppRenderTarget: IDirect3DSurface9): HResult; stdcall;
    procedure _Slot39; stdcall;
    procedure _Slot40; stdcall;
    function BeginScene: HResult; stdcall;
    function EndScene: HResult; stdcall;
    function Clear(Count: DWORD; pRects: Pointer; Flags: DWORD; Color: DWORD; Z: Single; Stencil: DWORD): HResult; stdcall;
    procedure _Slot44; stdcall;
    procedure _Slot45; stdcall;
    procedure _Slot46; stdcall;
    function SetViewport(const pViewport: TD3DViewport9): HResult; stdcall;
    procedure _Slot48; stdcall;
    procedure _Slot49; stdcall;
    procedure _Slot50; stdcall;
    procedure _Slot51; stdcall;
    procedure _Slot52; stdcall;
    procedure _Slot53; stdcall;
    procedure _Slot54; stdcall;
    procedure _Slot55; stdcall;
    procedure _Slot56; stdcall;
    function SetRenderState(State, Value: DWORD): HResult; stdcall;
    procedure _Slot58; stdcall;
    procedure _Slot59; stdcall;
    procedure _Slot60; stdcall;
    procedure _Slot61; stdcall;
    procedure _Slot62; stdcall;
    procedure _Slot63; stdcall;
    procedure _Slot64; stdcall;
    function SetTexture(Stage: DWORD; pTexture: IDirect3DTexture9): HResult; stdcall;
    procedure _Slot66; stdcall;
    function SetTextureStageState(Stage, TSSType, Value: DWORD): HResult; stdcall;
    procedure _Slot68; stdcall;
    function SetSamplerState(Sampler, SampType, Value: DWORD): HResult; stdcall;
    procedure _Slot70; stdcall;
    procedure _Slot71; stdcall;
    procedure _Slot72; stdcall;
    procedure _Slot73; stdcall;
    procedure _Slot74; stdcall;
    procedure _Slot75; stdcall;
    procedure _Slot76; stdcall;
    procedure _Slot77; stdcall;
    procedure _Slot78; stdcall;
    procedure _Slot79; stdcall;
    procedure _Slot80; stdcall;
    procedure _Slot81; stdcall;
    procedure _Slot82; stdcall;
    function DrawPrimitiveUP(PrimitiveType, PrimitiveCount: UINT; pVertexStreamZeroData: Pointer;
      VertexStreamZeroStride: UINT): HResult; stdcall;
    procedure _Slot84; stdcall;
    procedure _Slot85; stdcall;
    procedure _Slot86; stdcall;
    procedure _Slot87; stdcall;
    procedure _Slot88; stdcall;
    function SetFVF(FVF: DWORD): HResult; stdcall;
    procedure _Slot90; stdcall;
    procedure _Slot91; stdcall;
    procedure _Slot92; stdcall;
    procedure _Slot93; stdcall;
    procedure _Slot94; stdcall;
    procedure _Slot95; stdcall;
    procedure _Slot96; stdcall;
    procedure _Slot97; stdcall;
    procedure _Slot98; stdcall;
    procedure _Slot99; stdcall;
    procedure _Slot100; stdcall;
    procedure _Slot101; stdcall;
    procedure _Slot102; stdcall;
    procedure _Slot103; stdcall;
    procedure _Slot104; stdcall;
    procedure _Slot105; stdcall;
    function CreatePixelShader(pFunction: PDWORD; out ppShader: IDirect3DPixelShader9): HResult; stdcall;
    function SetPixelShader(pShader: IDirect3DPixelShader9): HResult; stdcall;
    procedure _Slot108; stdcall;
    function SetPixelShaderConstantF(StartRegister: UINT; pConstantData: PSingle; Vector4fCount: UINT): HResult; stdcall;
    procedure _Slot110; stdcall;
    procedure _Slot111; stdcall;
    procedure _Slot112; stdcall;
    procedure _Slot113; stdcall;
    procedure _Slot114; stdcall;
    procedure _Slot115; stdcall;
    procedure _Slot116; stdcall;
    procedure _Slot117; stdcall;
    procedure _Slot118; stdcall;
  end;

  IDirect3DDevice9Ex = interface(IDirect3DDevice9)
    ['{B18B10CE-2649-405a-870F-95F777D4313A}']
    procedure _Slot119; stdcall;
    procedure _Slot120; stdcall;
    function PresentEx(pSourceRect, pDestRect: PRect; hDestWindowOverride: HWND;
      pDirtyRegion: Pointer; dwFlags: DWORD): HResult; stdcall;
    procedure _Slot122; stdcall;
    procedure _Slot123; stdcall;
    function WaitForVBlank(iSwapChain: UINT): HResult; stdcall;
    procedure _Slot125; stdcall;
    procedure _Slot126; stdcall;
    procedure _Slot127; stdcall;
    function CheckDeviceState(hDestinationWindow: HWND): HResult; stdcall;
    procedure _Slot129; stdcall;
    procedure _Slot130; stdcall;
    procedure _Slot131; stdcall;
    function ResetEx(pPresentationParameters: PD3DPresentParameters;
      pFullscreenDisplayMode: Pointer): HResult; stdcall;
    procedure _Slot133; stdcall;
  end;

  TDXGILuid = packed record
    LowPart: DWORD;
    HighPart: LongInt;
  end;

  TDXGIAdapterDesc1 = packed record
    Description: array[0..127] of WideChar;
    VendorId: UINT;
    DeviceId: UINT;
    SubSysId: UINT;
    Revision: UINT;
    DedicatedVideoMemory: DWORD;
    DedicatedSystemMemory: DWORD;
    SharedSystemMemory: DWORD;
    AdapterLuid: Int64;
    Flags: UINT;
  end;

  TDXGISampleDesc = packed record
    Count: UINT;
    Quality: UINT;
  end;

  TD3D11Texture2DDesc = packed record
    Width: UINT;
    Height: UINT;
    MipLevels: UINT;
    ArraySize: UINT;
    Format: DWORD;
    SampleDesc: TDXGISampleDesc;
    Usage: UINT;
    BindFlags: UINT;
    CPUAccessFlags: UINT;
    MiscFlags: UINT;
  end;
  PD3D11Texture2DDesc = ^TD3D11Texture2DDesc;

  IDXGIAdapter1 = interface(IUnknown)
    ['{29038F61-3839-4626-91FD-086879011A05}']
    function SetPrivateData(const Name: TGUID; DataSize: UINT; pData: Pointer): HResult; stdcall;
    function SetPrivateDataInterface(const Name: TGUID; pUnknown: IUnknown): HResult; stdcall;
    function GetPrivateData(const Name: TGUID; var pDataSize: UINT; pData: Pointer): HResult; stdcall;
    function GetParent(const riid: TGUID; out ppParent): HResult; stdcall;
    function EnumOutputs(Output: UINT; out ppOutput: IUnknown): HResult; stdcall;
    function GetDesc(pDesc: Pointer): HResult; stdcall;
    function CheckInterfaceSupport(const InterfaceName: TGUID; pUMDVersion: PInt64): HResult; stdcall;
    function GetDesc1(out pDesc: TDXGIAdapterDesc1): HResult; stdcall;
  end;

  IDXGIFactory1 = interface(IUnknown)
    ['{770AAE78-F26F-4DBA-A829-253C83D1B387}']
    function SetPrivateData(const Name: TGUID; DataSize: UINT; pData: Pointer): HResult; stdcall;
    function SetPrivateDataInterface(const Name: TGUID; pUnknown: IUnknown): HResult; stdcall;
    function GetPrivateData(const Name: TGUID; var pDataSize: UINT; pData: Pointer): HResult; stdcall;
    function GetParent(const riid: TGUID; out ppParent): HResult; stdcall;
    function EnumAdapters(Adapter: UINT; out ppAdapter: IUnknown): HResult; stdcall;
    function MakeWindowAssociation(WindowHandle: HWND; Flags: UINT): HResult; stdcall;
    function GetWindowAssociation(out pWindowHandle: HWND): HResult; stdcall;
    function CreateSwapChain(pDevice: IUnknown; pDesc: Pointer; out ppSwapChain: IUnknown): HResult; stdcall;
    function CreateSoftwareAdapter(Module: HMODULE; out ppAdapter: IUnknown): HResult; stdcall;
    function EnumAdapters1(Adapter: UINT; out ppAdapter: IDXGIAdapter1): HResult; stdcall;
    function IsCurrent: BOOL; stdcall;
  end;

  IDXGIResource = interface(IUnknown)
    ['{035F3AB4-482E-4E50-B41F-8A7F8BD8960B}']
    function SetPrivateData(const Name: TGUID; DataSize: UINT; pData: Pointer): HResult; stdcall;
    function SetPrivateDataInterface(const Name: TGUID; pUnknown: IUnknown): HResult; stdcall;
    function GetPrivateData(const Name: TGUID; var pDataSize: UINT; pData: Pointer): HResult; stdcall;
    function GetParent(const riid: TGUID; out ppParent): HResult; stdcall;
    function GetDevice(const riid: TGUID; out ppDevice): HResult; stdcall;
    function GetSharedHandle(out pSharedHandle: THandle): HResult; stdcall;
  end;

  ID3D10Multithread = interface(IUnknown)
    ['{9B7E4E00-342C-4106-A19F-4F2704F689F0}']
    procedure Enter; stdcall;
    procedure Leave; stdcall;
    function SetMultithreadProtected(bMTProtect: BOOL): BOOL; stdcall;
    function GetMultithreadProtected: BOOL; stdcall;
  end;

  ID3D11Texture2D = interface(IUnknown)
    ['{6F15AAF2-D208-4E89-9AB4-489535D34F9C}']
  end;

  ID3D11Device = interface(IUnknown)
    ['{DB6F6DDB-AC77-4E88-8253-819DF9BBF140}']
    procedure _S3; stdcall;
    procedure _S4; stdcall;
    function CreateTexture2D(pDesc: PD3D11Texture2DDesc; pInitialData: Pointer;
      out ppTexture2D: ID3D11Texture2D): HResult; stdcall;
  end;

  ID3D11DeviceContext = interface(IUnknown)
    ['{C0BFA96C-E089-44FB-8EAF-26F8796190DA}']
    procedure _3; stdcall; procedure _4; stdcall; procedure _5; stdcall; procedure _6; stdcall;
    procedure _7; stdcall; procedure _8; stdcall; procedure _9; stdcall; procedure _10; stdcall;
    procedure _11; stdcall; procedure _12; stdcall; procedure _13; stdcall; procedure _14; stdcall;
    procedure _15; stdcall; procedure _16; stdcall; procedure _17; stdcall; procedure _18; stdcall;
    procedure _19; stdcall; procedure _20; stdcall; procedure _21; stdcall; procedure _22; stdcall;
    procedure _23; stdcall; procedure _24; stdcall; procedure _25; stdcall; procedure _26; stdcall;
    procedure _27; stdcall; procedure _28; stdcall; procedure _29; stdcall; procedure _30; stdcall;
    procedure _31; stdcall; procedure _32; stdcall; procedure _33; stdcall; procedure _34; stdcall;
    procedure _35; stdcall; procedure _36; stdcall; procedure _37; stdcall; procedure _38; stdcall;
    procedure _39; stdcall; procedure _40; stdcall; procedure _41; stdcall; procedure _42; stdcall;
    procedure _43; stdcall; procedure _44; stdcall; procedure _45; stdcall; procedure _46; stdcall;
    procedure _47; stdcall; procedure _48; stdcall; procedure _49; stdcall; procedure _50; stdcall;
    procedure _51; stdcall; procedure _52; stdcall; procedure _53; stdcall; procedure _54; stdcall;
    procedure _55; stdcall; procedure _56; stdcall; procedure _57; stdcall; procedure _58; stdcall;
    procedure _59; stdcall; procedure _60; stdcall; procedure _61; stdcall; procedure _62; stdcall;
    procedure _63; stdcall; procedure _64; stdcall; procedure _65; stdcall; procedure _66; stdcall;
    procedure _67; stdcall; procedure _68; stdcall; procedure _69; stdcall; procedure _70; stdcall;
    procedure _71; stdcall; procedure _72; stdcall; procedure _73; stdcall; procedure _74; stdcall;
    procedure _75; stdcall; procedure _76; stdcall; procedure _77; stdcall; procedure _78; stdcall;
    procedure _79; stdcall; procedure _80; stdcall; procedure _81; stdcall; procedure _82; stdcall;
    procedure _83; stdcall; procedure _84; stdcall; procedure _85; stdcall; procedure _86; stdcall;
    procedure _87; stdcall; procedure _88; stdcall; procedure _89; stdcall; procedure _90; stdcall;
    procedure _91; stdcall; procedure _92; stdcall; procedure _93; stdcall; procedure _94; stdcall;
    procedure _95; stdcall; procedure _96; stdcall; procedure _97; stdcall; procedure _98; stdcall;
    procedure _99; stdcall; procedure _100; stdcall; procedure _101; stdcall; procedure _102; stdcall;
    procedure _103; stdcall; procedure _104; stdcall; procedure _105; stdcall; procedure _106; stdcall;
    procedure _107; stdcall; procedure _108; stdcall; procedure _109; stdcall; procedure _110; stdcall;
    procedure Flush; stdcall;
  end;

  IMFDXGIDeviceManager = interface(IUnknown)
    ['{EB533D5D-2DB6-40F8-97A9-494692014F07}']
    function CloseDeviceHandle(hDevice: THandle): HResult; stdcall;
    function GetVideoService(hDevice: THandle; const riid: TGUID; out ppService): HResult; stdcall;
    function LockDevice(hDevice: THandle; const riid: TGUID; out ppUnkDevice; fBlock: BOOL): HResult; stdcall;
    function OpenDeviceHandle(out phDevice: THandle): HResult; stdcall;
    function ResetDevice(pUnkDevice: IUnknown; resetToken: UINT): HResult; stdcall;
  end;

  PD3D9StageState = ^TD3D9StageState;
  TD3D9StageState = record
    D3DEx: IDirect3D9Ex;
    Device: IDirect3DDevice9Ex;
    PixelShader: IDirect3DPixelShader9;
    SysSurf: IDirect3DSurface9;
    Tex: array[0..1] of IDirect3DTexture9;
    TexSnap: IDirect3DTexture9;
    ThumbRT: IDirect3DTexture9;
    ThumbSys: IDirect3DSurface9;
    SysStingSurf: IDirect3DSurface9;
    TexStinger: IDirect3DTexture9;
    StingerW, StingerH, StingerLastIdx: Integer;
    Dev11: ID3D11Device;
    Dev11Ctx: ID3D11DeviceContext;
    DxgiMgr: IMFDXGIDeviceManager;
    DxgiResetToken: UINT;
    StreamTex11: array[0..1] of ID3D11Texture2D;
    StreamTex9: array[0..1] of IDirect3DTexture9;
    StreamSharedH: array[0..1] of THandle;
  end;

  TDirect3DCreate9ExProc = function(SDKVersion: UINT; out ppD3D: IDirect3D9Ex): HResult; stdcall;
  TD3D11CreateDeviceProc = function(pAdapter: IUnknown; DriverType: DWORD; Software: HMODULE; Flags: UINT;
    pFeatureLevels: PDWORD; FeatureLevels: UINT; SDKVersion: UINT; out ppDevice: ID3D11Device;
    pFeatureLevel: PDWORD; out ppImmediateContext: ID3D11DeviceContext): HResult; stdcall;
  TCreateDXGIFactory1Proc = function(const riid: TGUID; out ppFactory): HResult; stdcall;
  TMFCreateDXGIDeviceManagerProc = function(out resetToken: UINT; out ppDeviceManager: IMFDXGIDeviceManager): HResult; stdcall;
  TDwmFlushProc = function: HResult; stdcall;
  TMonitorFromWindowProc = function(hwnd: HWND; dwFlags: DWORD): THMonitor; stdcall;
  TAvSetMmThreadCharacteristicsAProc = function(TaskName: PAnsiChar; var TaskIndex: DWORD): THandle; stdcall;
  TAvSetMmThreadPriorityProc = function(AvrtHandle: THandle; Priority: Integer): BOOL; stdcall;
  TAvRevertMmThreadCharacteristicsProc = function(AvrtHandle: THandle): BOOL; stdcall;

  TStageRenderThread = class(TThread)
  private
    FOwner: TSlideGpuStage;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TSlideGpuStage);
    function IsTerminated: Boolean;
  end;

const
  D3D_SDK_VERSION = 32;
  D3DDEVTYPE_HAL = 1;
  D3DCREATE_FPU_PRESERVE = $00000002;
  D3DCREATE_MULTITHREADED = $00000004;
  D3DCREATE_SOFTWARE_VERTEXPROCESSING = $00000020;
  D3DCREATE_HARDWARE_VERTEXPROCESSING = $00000040;
  D3DFMT_A8R8G8B8 = 21;
  D3DFMT_X8R8G8B8 = 22;
  D3D11_SDK_VERSION = 7;
  D3D_DRIVER_TYPE_UNKNOWN = 0;
  D3D_DRIVER_TYPE_HARDWARE = 1;
  D3D11_CREATE_DEVICE_BGRA_SUPPORT = $00000020;
  D3D11_USAGE_DEFAULT = 0;
  D3D11_BIND_SHADER_RESOURCE = $00000008;
  D3D11_BIND_RENDER_TARGET = $00000020;
  D3D11_RESOURCE_MISC_SHARED = $00000002;
  DXGI_FORMAT_B8G8R8A8_UNORM = 87;
  AVRT_PRIORITY_HIGH = 1;
  IID_IDXGIFactory1: TGUID = '{770AAE78-F26F-4DBA-A829-253C83D1B387}';
  IID_IDXGIResource: TGUID = '{035F3AB4-482E-4E50-B41F-8A7F8BD8960B}';
  IID_ID3D10Multithread: TGUID = '{9B7E4E00-342C-4106-A19F-4F2704F689F0}';
  D3DPOOL_DEFAULT = 0;
  D3DPOOL_SYSTEMMEM = 2;
  D3DUSAGE_RENDERTARGET = $00000001;
  D3DSWAPEFFECT_DISCARD = 1;
  D3DPRESENT_INTERVAL_IMMEDIATE = $80000000;
  D3DCLEAR_TARGET = $00000001;
  D3DRS_ZENABLE = 7;
  D3DRS_SRCBLEND = 19;
  D3DRS_DESTBLEND = 20;
  D3DRS_CULLMODE = 22;
  D3DRS_ALPHABLENDENABLE = 27;
  D3DRS_LIGHTING = 137;
  D3DBLEND_ONE = 2;
  D3DBLEND_SRCALPHA = 5;
  D3DBLEND_INVSRCALPHA = 6;
  D3DCULL_NONE = 1;
  D3DSAMP_ADDRESSU = 1;
  D3DSAMP_ADDRESSV = 2;
  D3DSAMP_MAGFILTER = 5;
  D3DSAMP_MINFILTER = 6;
  D3DTADDRESS_CLAMP = 3;
  D3DTEXF_LINEAR = 2;
  D3DTSS_COLOROP = 1;
  D3DTSS_COLORARG1 = 2;
  D3DTSS_ALPHAOP = 4;
  D3DTSS_ALPHAARG1 = 5;
  D3DTOP_DISABLE = 1;
  D3DTOP_SELECTARG1 = 2;
  D3DTA_DIFFUSE = 0;
  D3DTA_TEXTURE = 2;
  D3DPT_TRIANGLESTRIP = 5;
  D3DPT_TRIANGLEFAN = 6;
  D3DFVF_XYZRHW = $004;
  D3DFVF_DIFFUSE = $040;
  D3DFVF_TEX2 = $200;
  MONITOR_DEFAULTTONEAREST_VAL = 2;

  { ps_2_0 bytecode compilado: rgb = lerp(tex2D(s0, uv0), tex2D(s1, uv1), c0.x) * c0.y; a = c0.z }
  CROSSFADE_PS20_TOKENS: array[0..36] of DWORD = (
    $FFFF0200, $0200001F, $80000000, $B0030000, $0200001F, $80000000, $B0030001, $0200001F,
    $90000000, $A00F0800, $0200001F, $90000000, $A00F0801, $03000042, $800F0000, $B0E40000,
    $A0E40800, $03000042, $800F0001, $B0E40001, $A0E40801, $04000012, $80070002, $A0000000,
    $80E40001, $80E40000, $03000005, $80070000, $80E40002, $A0550000, $02000001, $80080000,
    $A0AA0000, $02000001, $800F0800, $80E40000, $0000FFFF
  );

var
  GDwmResolved: Boolean = False;
  GDwmFlush: TDwmFlushProc = nil;
  GMonResolved: Boolean = False;
  GMonitorFromWnd: TMonitorFromWindowProc = nil;
  GAvrtResolved: Boolean = False;
  GAdvAvrtLib: HMODULE = 0;
  GAvSetMmThread: TAvSetMmThreadCharacteristicsAProc = nil;
  GAvSetMmPriority: TAvSetMmThreadPriorityProc = nil;
  GAvRevertMmThread: TAvRevertMmThreadCharacteristicsProc = nil;

procedure GarantirProcsCompositor;
var
  HDwm, HUsr: HMODULE;
begin
  if not GDwmResolved then
  begin
    GDwmResolved := True;
    HDwm := LoadLibrary('dwmapi.dll');
    if HDwm <> 0 then
      @GDwmFlush := GetProcAddress(HDwm, 'DwmFlush');
  end;
  if not GMonResolved then
  begin
    GMonResolved := True;
    HUsr := GetModuleHandle('user32.dll');
    if HUsr <> 0 then
      @GMonitorFromWnd := GetProcAddress(HUsr, 'MonitorFromWindow');
  end;
  if not GAvrtResolved then
  begin
    GAvrtResolved := True;
    GAdvAvrtLib := LoadLibrary('avrt.dll');
    if GAdvAvrtLib <> 0 then
    begin
      @GAvSetMmThread := GetProcAddress(GAdvAvrtLib, 'AvSetMmThreadCharacteristicsA');
      @GAvSetMmPriority := GetProcAddress(GAdvAvrtLib, 'AvSetMmThreadPriority');
      @GAvRevertMmThread := GetProcAddress(GAdvAvrtLib, 'AvRevertMmThreadCharacteristics');
    end;
  end;
end;

function CurvaEasePowerPoint(const T: Double; ACurva: TSlideTransitionCurve): Double;
var
  C: Double;
begin
  C := EnsureRange(T, 0.0, 1.0);
  case ACurva of
    stcCosine:
      Result := 0.5 * (1.0 - Cos(Pi * C));
    stcSmoothstep:
      Result := C * C * (3.0 - 2.0 * C);
  else
    Result := C;
  end;
end;

function LerConfigTransicaoGlobal: TSlideTransitionEngineConfig;
var
  IniPath, CurvaStr: string;
  Ini: TIniFile;
begin
  Result.UsarGPU := True;
  Result.Curva := stcCosine;
  Result.UsarVSync := True;
  Result.FpsFallback := 60;
  Result.VideoModoGPU := True;
  Result.UsarMMCSS := True;
  Result.PrerollTimeoutMs := 250;
  Result.PreloadPreviewTBar := True;

  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  if not FileExists(IniPath) then Exit;

  Ini := TIniFile.Create(IniPath);
  try
    Result.UsarGPU := Ini.ReadBool('TRANSICAO', 'UsarGPU', True);
    Result.UsarVSync := Ini.ReadBool('TRANSICAO', 'VSync', True);
    Result.FpsFallback := EnsureRange(Ini.ReadInteger('TRANSICAO', 'FpsFallback', 60), 24, 240);
    Result.VideoModoGPU := Ini.ReadBool('TRANSICAO', 'VideoModoGPU', True);
    Result.UsarMMCSS := Ini.ReadBool('TRANSICAO', 'MMCSS', True);
    Result.PrerollTimeoutMs := EnsureRange(Ini.ReadInteger('TRANSICAO', 'PrerollTimeoutMs', 250), 0, 3000);
    Result.PreloadPreviewTBar := Ini.ReadBool('TRANSICAO', 'PreloadPreviewTBar', True);
    CurvaStr := UpperCase(Trim(Ini.ReadString('TRANSICAO', 'CurvaSuavizacao', 'Cosine')));
    if CurvaStr = 'LINEAR' then
      Result.Curva := stcLinear
    else if (CurvaStr = 'SMOOTHSTEP') or (CurvaStr = 'CUBIC') then
      Result.Curva := stcSmoothstep
    else
      Result.Curva := stcCosine;
  finally
    Ini.Free;
  end;
end;

function StrToVMixTransitionStyle(const AStr: string;
  ADefault: TVMixTransitionStyle): TVMixTransitionStyle;
var
  U: string;
begin
  U := StringReplace(UpperCase(Trim(AStr)), '_', '', [rfReplaceAll]);
  U := StringReplace(U, ' ', '', [rfReplaceAll]);
  if (U = 'FADE') or (U = 'DISSOLVE') then
    Result := vtsFade
  else if (U = 'CUT') or (U = 'CORTE') then
    Result := vtsCut
  else if (U = 'SLIDE') or (U = 'SLIDEH') then
    Result := vtsSlideH
  else if U = 'WIPEH' then
    Result := vtsWipeH
  else if U = 'WIPEV' then
    Result := vtsWipeV
  else if U = 'STINGER' then
    Result := vtsStinger
  else if U = 'ZOOM' then
    Result := vtsZoom
  else if U = 'MERGE' then
    Result := vtsMerge
  else if U = 'FLY' then
    Result := vtsFly
  else if U = 'CROSSZOOM' then
    Result := vtsCrossZoom
  else if (U = 'VERTICALSLIDE') or (U = 'VERTSLIDE') or (U = 'SLIDEV') then
    Result := vtsVerticalSlide
  else if (U = 'WIPEREVERSE') or (U = 'WIPEREV') then
    Result := vtsWipeReverse
  else if (U = 'FORMA') or (U = 'FORMACAIXA') or (U = 'SHAPE') or (U = 'BOXOUT') or (U = 'CAIXA') then
    Result := vtsForma
  else if (U = 'FORMACIRCULO') or (U = 'CIRCLE') or (U = 'CIRCLEOUT') or (U = 'CIRCULO') then
    Result := vtsFormaCirculo
  else if (U = 'FORMALOSANGO') or (U = 'DIAMOND') or (U = 'DIAMONDOUT') or (U = 'LOSANGO') then
    Result := vtsFormaLosango
  else if (U = 'FORMACRUZ') or (U = 'PLUS') or (U = 'PLUSOUT') or (U = 'CRUZ') then
    Result := vtsFormaCruz
  else
    Result := ADefault;
end;

procedure LerTransicaoModuloINI(const ASecao: string; ADefaultStyle: TVMixTransitionStyle;
  ADefaultDuracaoMs: Integer; out AStyle: TVMixTransitionStyle; out ADuracaoMs: Integer);
var
  IniPath: string;
  Ini: TIniFile;
begin
  AStyle := ADefaultStyle;
  ADuracaoMs := ADefaultDuracaoMs;
  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  if not FileExists(IniPath) then Exit;

  Ini := TIniFile.Create(IniPath);
  try
    if Ini.ValueExists(ASecao, 'TransicaoPadrao') then
      AStyle := StrToVMixTransitionStyle(Ini.ReadString(ASecao, 'TransicaoPadrao', ''), ADefaultStyle);
    if Ini.ValueExists(ASecao, 'TransicaoDuracaoMs') then
      ADuracaoMs := Ini.ReadInteger(ASecao, 'TransicaoDuracaoMs', ADefaultDuracaoMs);
  finally
    Ini.Free;
  end;
end;

{ Cache thread-safe de Stinger real (PNG 32bpp PARGB / sequencia PNG / video via FFmpeg) }

type
  TGpStartupStinger = packed record
    GdiplusVersion: DWORD;
    DebugEventCallback: Pointer;
    SuppressBackgroundThread: BOOL;
    SuppressExternalCodecs: BOOL;
  end;

var
  G_StingerLock: TRTLCriticalSection;
  G_StingerLockReady: Boolean = False;
  G_StingerLoadedKey: string = '';
  G_StingerLoadingKey: string = '';
  G_StingerWorkers: Integer = 0;
  G_StingerShuttingDown: Boolean = False;
  G_StingerFrames: TList = nil;
  G_StingGdipLib: HMODULE = 0;
  G_StingGdipToken: DWORD = 0;
  G_StingGdipTried: Boolean = False;
  G_StingGdipReady: Boolean = False;
  fnStGdipStartup: function(out token: DWORD; input, output: Pointer): Integer; stdcall = nil;
  fnStGdipShutdown: procedure(token: DWORD); stdcall = nil;
  fnStGdipLoadFile: function(filename: PWideChar; out bitmap: Pointer): Integer; stdcall = nil;
  fnStGdipGetW: function(image: Pointer; out width: Cardinal): Integer; stdcall = nil;
  fnStGdipGetH: function(image: Pointer; out height: Cardinal): Integer; stdcall = nil;
  fnStGdipCreateScan0: function(width, height, stride, format: Integer; scan0: Pointer; out bitmap: Pointer): Integer; stdcall = nil;
  fnStGdipImgCtx: function(image: Pointer; out graphics: Pointer): Integer; stdcall = nil;
  fnStGdipDrawRectI: function(graphics, image: Pointer; x, y, width, height: Integer): Integer; stdcall = nil;
  fnStGdipSetInterp: function(graphics: Pointer; interpMode: Integer): Integer; stdcall = nil;
  fnStGdipDelG: function(graphics: Pointer): Integer; stdcall = nil;
  fnStGdipDispImg: function(image: Pointer): Integer; stdcall = nil;

function InitStingerGdiPlus: Boolean;
begin
  if G_StingerShuttingDown then
  begin
    Result := False;
    Exit;
  end;
  if G_StingGdipTried then
  begin
    Result := G_StingGdipReady;
    Exit;
  end;
  G_StingGdipTried := True;
  { Reutiliza o token GDI+ global de uWebIcons para evitar multiplos GdiplusStartup/Shutdown concorrentes (INST-16) }
  if not InitGdiPlus then
  begin
    Result := False;
    Exit;
  end;
  G_StingGdipLib := GetModuleHandle('gdiplus.dll');
  if G_StingGdipLib = 0 then
    G_StingGdipLib := LoadLibrary('gdiplus.dll');
  if G_StingGdipLib = 0 then
  begin
    Result := False;
    Exit;
  end;
  @fnStGdipLoadFile    := GetProcAddress(G_StingGdipLib, 'GdipCreateBitmapFromFile');
  @fnStGdipGetW        := GetProcAddress(G_StingGdipLib, 'GdipGetImageWidth');
  @fnStGdipGetH        := GetProcAddress(G_StingGdipLib, 'GdipGetImageHeight');
  @fnStGdipCreateScan0 := GetProcAddress(G_StingGdipLib, 'GdipCreateBitmapFromScan0');
  @fnStGdipImgCtx      := GetProcAddress(G_StingGdipLib, 'GdipGetImageGraphicsContext');
  @fnStGdipDrawRectI   := GetProcAddress(G_StingGdipLib, 'GdipDrawImageRectI');
  @fnStGdipSetInterp   := GetProcAddress(G_StingGdipLib, 'GdipSetInterpolationMode');
  @fnStGdipDelG        := GetProcAddress(G_StingGdipLib, 'GdipDeleteGraphics');
  @fnStGdipDispImg     := GetProcAddress(G_StingGdipLib, 'GdipDisposeImage');
  G_StingGdipReady := Assigned(fnStGdipLoadFile) and
     Assigned(fnStGdipGetW) and Assigned(fnStGdipGetH) and
     Assigned(fnStGdipCreateScan0) and Assigned(fnStGdipImgCtx) and
     Assigned(fnStGdipDrawRectI) and Assigned(fnStGdipDelG) and Assigned(fnStGdipDispImg);
  Result := G_StingGdipReady;
end;

function LoadStingerImagePremult32(const AFile: string): TBitmap;
const
  PXFMT_32BPP_PARGB = $000E200B;
var
  SrcGp, DstGp, G: Pointer;
  SrcW, SrcH: Cardinal;
  DstW, DstH, Y, RowBytes: Integer;
  PixBuf: Pointer;
  Scale: Double;
begin
  Result := nil;
  if (not FileExists(AFile)) or (not InitStingerGdiPlus) then Exit;

  SrcGp := nil;
  if (fnStGdipLoadFile(PWideChar(WideString(AFile)), SrcGp) <> 0) or (SrcGp = nil) then
    Exit;
  try
    SrcW := 0;
    SrcH := 0;
    fnStGdipGetW(SrcGp, SrcW);
    fnStGdipGetH(SrcGp, SrcH);
    if (SrcW = 0) or (SrcH = 0) then Exit;

    DstW := Integer(SrcW);
    DstH := Integer(SrcH);
    if (DstW > 1920) or (DstH > 1080) then
    begin
      Scale := Min(1920.0 / DstW, 1080.0 / DstH);
      DstW := Max(1, Round(DstW * Scale));
      DstH := Max(1, Round(DstH * Scale));
    end;

    RowBytes := DstW * 4;
    GetMem(PixBuf, RowBytes * DstH);
    try
      FillChar(PixBuf^, RowBytes * DstH, 0);
      DstGp := nil;
      if (fnStGdipCreateScan0(DstW, DstH, RowBytes, PXFMT_32BPP_PARGB, PixBuf, DstGp) = 0) and (DstGp <> nil) then
      try
        G := nil;
        if (fnStGdipImgCtx(DstGp, G) = 0) and (G <> nil) then
        begin
          if Assigned(fnStGdipSetInterp) then
            fnStGdipSetInterp(G, 6);
          fnStGdipDrawRectI(G, SrcGp, 0, 0, DstW, DstH);
          fnStGdipDelG(G);
        end;
      finally
        fnStGdipDispImg(DstGp);
      end
      else
        Exit;

      Result := TBitmap.Create;
      Result.PixelFormat := pf32bit;
      Result.Width := DstW;
      Result.Height := DstH;
      for Y := 0 to DstH - 1 do
        Move(PByte(Integer(PixBuf) + Y * RowBytes)^, Result.ScanLine[Y]^, RowBytes);
    finally
      FreeMem(PixBuf);
    end;
  finally
    fnStGdipDispImg(SrcGp);
  end;
end;

procedure LimparFramesListaStinger;
var
  I: Integer;
begin
  if G_StingerFrames = nil then Exit;
  for I := 0 to G_StingerFrames.Count - 1 do
    TObject(G_StingerFrames[I]).Free;
  G_StingerFrames.Clear;
end;

procedure LimparCacheStinger;
var
  T0: Cardinal;
begin
  G_StingerShuttingDown := True;
  T0 := GetTickCount;
  while (G_StingerWorkers > 0) and ((GetTickCount - T0) < 1500) do
    Sleep(10);

  if G_StingerLockReady then
    EnterCriticalSection(G_StingerLock);
  try
    LimparFramesListaStinger;
    FreeAndNil(G_StingerFrames);
    G_StingerLoadedKey := '';
    G_StingerLoadingKey := '';
  finally
    if G_StingerLockReady then
      LeaveCriticalSection(G_StingerLock);
  end;
  G_StingGdipReady := False;
  G_StingGdipLib := 0;
end;

type
  TStingerPreloadWorker = class(TThread)
  private
    FPath: string;
    FFFmpegExe: string;
  protected
    procedure Execute; override;
  public
    constructor Create(const APath, AFFmpegExe: string);
  end;

function CarregarStingerFramesInterno(const APathRaw, AFFmpegOverride: string; APermitirFFmpegBloqueante: Boolean): Integer; forward;

constructor TStingerPreloadWorker.Create(const APath, AFFmpegExe: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  Priority := tpLower;
  FPath := APath;
  FFFmpegExe := AFFmpegExe;
  InterlockedIncrement(G_StingerWorkers);
  Resume;
end;

procedure TStingerPreloadWorker.Execute;
begin
  try
    if not G_StingerShuttingDown then
      CarregarStingerFramesInterno(FPath, FFFmpegExe, True);
  finally
    if G_StingerLockReady then
    begin
      EnterCriticalSection(G_StingerLock);
      try
        G_StingerLoadingKey := '';
      finally
        LeaveCriticalSection(G_StingerLock);
      end;
    end;
    InterlockedDecrement(G_StingerWorkers);
  end;
end;

procedure PreaquecerStingerAsync(const APathRaw: string);
var
  APath, KeyStr, FFExe: string;
  AgeVal: Integer;
  PrecisaWorker: Boolean;
begin
  if (not G_StingerLockReady) or G_StingerShuttingDown then Exit;
  APath := Trim(APathRaw);
  if APath = '' then Exit;
  if (not ((Length(APath) >= 2) and (APath[2] = ':'))) and (not DirectoryExists(APath)) then
    APath := ExpandFileName(ExtractFilePath(ParamStr(0)) + APath);
  if DirectoryExists(APath) then
    KeyStr := 'DIR|' + LowerCase(APath)
  else if FileExists(APath) then
  begin
    AgeVal := FileAge(APath);
    KeyStr := 'FILE|' + LowerCase(APath) + '|' + IntToStr(AgeVal);
  end
  else
    Exit;

  PrecisaWorker := False;
  EnterCriticalSection(G_StingerLock);
  try
    if (G_StingerLoadedKey <> KeyStr) and (G_StingerLoadingKey <> KeyStr) and (G_StingerWorkers < 1) then
    begin
      G_StingerLoadingKey := KeyStr;
      PrecisaWorker := True;
    end;
  finally
    LeaveCriticalSection(G_StingerLock);
  end;

  if PrecisaWorker then
  begin
    FFExe := '';
    if dmDados <> nil then
      FFExe := dmDados.ResolverCaminhoFFmpeg;
    TStingerPreloadWorker.Create(APath, FFExe);
  end;
end;

function CarregarStingerFramesInterno(const APathRaw, AFFmpegOverride: string; APermitirFFmpegBloqueante: Boolean): Integer;
var
  APath, KeyStr, Ext, TempDir, CacheDir, HashHex, FFExe, Cmd: string;
  HVal: Cardinal;
  I: Integer;
  SR: TSearchRec;
  Files: TStringList;
  LoadedBmps: TList;
  Bmp: TBitmap;
  SI: TStartupInfo;
  PI: TProcessInformation;
  BufTemp: array[0..MAX_PATH] of Char;
  AgeVal: Integer;
begin
  Result := 0;
  if (not G_StingerLockReady) or G_StingerShuttingDown then Exit;
  APath := Trim(APathRaw);
  if APath = '' then
  begin
    EnterCriticalSection(G_StingerLock);
    try
      LimparFramesListaStinger;
      G_StingerLoadedKey := '';
    finally
      LeaveCriticalSection(G_StingerLock);
    end;
    Exit;
  end;

  if (not ((Length(APath) >= 2) and (APath[2] = ':'))) and (not DirectoryExists(APath)) then
    APath := ExpandFileName(ExtractFilePath(ParamStr(0)) + APath);

  if DirectoryExists(APath) then
    KeyStr := 'DIR|' + LowerCase(APath)
  else if FileExists(APath) then
  begin
    AgeVal := FileAge(APath);
    KeyStr := 'FILE|' + LowerCase(APath) + '|' + IntToStr(AgeVal);
  end
  else
  begin
    EnterCriticalSection(G_StingerLock);
    try
      LimparFramesListaStinger;
      G_StingerLoadedKey := '';
    finally
      LeaveCriticalSection(G_StingerLock);
    end;
    Exit;
  end;

  EnterCriticalSection(G_StingerLock);
  try
    if (G_StingerLoadedKey = KeyStr) and (G_StingerFrames <> nil) then
    begin
      Result := G_StingerFrames.Count;
      Exit;
    end;
  finally
    LeaveCriticalSection(G_StingerLock);
  end;

  Files := TStringList.Create;
  try
    if DirectoryExists(APath) then
    begin
      if FindFirst(IncludeTrailingPathDelimiter(APath) + '*.*', faAnyFile and (not faDirectory), SR) = 0 then
      try
        repeat
          Ext := LowerCase(ExtractFileExt(SR.Name));
          if (Ext = '.png') or (Ext = '.bmp') or (Ext = '.tga') then
            Files.Add(IncludeTrailingPathDelimiter(APath) + SR.Name);
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
      Files.Sort;
    end
    else
    begin
      Ext := LowerCase(ExtractFileExt(APath));
      if (Ext = '.png') or (Ext = '.bmp') or (Ext = '.jpg') or (Ext = '.jpeg') then
        Files.Add(APath)
      else if (Ext = '.mov') or (Ext = '.mp4') or (Ext = '.webm') or (Ext = '.avi') or (Ext = '.mkv') then
      begin
        GetTempPath(MAX_PATH, BufTemp);
        TempDir := IncludeTrailingPathDelimiter(string(BufTemp)) + 'LetrasStingerCache\';
        HVal := $811C9DC5;
        for I := 1 to Length(KeyStr) do
          HVal := (HVal xor Ord(KeyStr[I])) * $01000193;
        HashHex := IntToHex(Integer(HVal), 8);
        CacheDir := TempDir + HashHex + '\';
        ForceDirectories(CacheDir);

        if not FileExists(CacheDir + 'f_001.png') then
        begin
          { NUNCA bloquear a UI thread rodando FFmpeg por ate 12s (INST-03): dispara worker assincrono }
          if not APermitirFFmpegBloqueante then
          begin
            PreaquecerStingerAsync(APath);
            Exit;
          end;

          FFExe := AFFmpegOverride;
          if (FFExe = '') and (dmDados <> nil) then
            FFExe := dmDados.ResolverCaminhoFFmpeg;
          if (FFExe <> '') and ((ExtractFilePath(FFExe) = '') or FileExists(FFExe)) then
          begin
            Cmd := Format('"%s" -y -hide_banner -loglevel error -i "%s" -vf fps=25,scale=1280:-1 -vframes 45 "%sf_%%03d.png"',
              [FFExe, APath, CacheDir]);
            FillChar(SI, SizeOf(SI), 0);
            SI.cb := SizeOf(SI);
            SI.dwFlags := STARTF_USESHOWWINDOW;
            SI.wShowWindow := SW_HIDE;
            FillChar(PI, SizeOf(PI), 0);
            if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
            begin
              if WaitForSingleObject(PI.hProcess, 12000) = WAIT_TIMEOUT then
                TerminateProcess(PI.hProcess, 1);
              CloseHandle(PI.hProcess);
              CloseHandle(PI.hThread);
            end;
          end;
        end;

        if FindFirst(CacheDir + 'f_*.png', faAnyFile and (not faDirectory), SR) = 0 then
        try
          repeat
            Files.Add(CacheDir + SR.Name);
          until FindNext(SR) <> 0;
        finally
          FindClose(SR);
        end;
        Files.Sort;
      end;
    end;

    { Decodifica os PNGs FORA do G_StingerLock para nao prender a thread de renderizacao }
    LoadedBmps := TList.Create;
    try
      for I := 0 to Min(Files.Count - 1, 44) do
      begin
        if G_StingerShuttingDown then Break;
        Bmp := LoadStingerImagePremult32(Files[I]);
        if Bmp <> nil then
          LoadedBmps.Add(Bmp);
      end;

      EnterCriticalSection(G_StingerLock);
      try
        if G_StingerFrames = nil then
          G_StingerFrames := TList.Create;
        LimparFramesListaStinger;
        for I := 0 to LoadedBmps.Count - 1 do
          G_StingerFrames.Add(LoadedBmps[I]);
        LoadedBmps.Clear;
        if G_StingerFrames.Count > 0 then
          G_StingerLoadedKey := KeyStr;
        Result := G_StingerFrames.Count;
      finally
        LeaveCriticalSection(G_StingerLock);
      end;
    finally
      for I := 0 to LoadedBmps.Count - 1 do
        TObject(LoadedBmps[I]).Free;
      LoadedBmps.Free;
    end;
  finally
    Files.Free;
  end;
end;

function GarantirStingerFrames(const APathRaw: string): Integer;
begin
  Result := CarregarStingerFramesInterno(APathRaw, '', GetCurrentThreadId <> MainThreadID);
end;

function CopiarStingerFrameParaBitmap(const AFrac: Double; out AIdx: Integer; ADest: TBitmap): Boolean;
var
  Idx, Y, RowBytes: Integer;
  SrcBmp: TBitmap;
begin
  Result := False;
  AIdx := -1;
  if (not G_StingerLockReady) or (ADest = nil) then Exit;
  EnterCriticalSection(G_StingerLock);
  try
    if (G_StingerFrames = nil) or (G_StingerFrames.Count = 0) then Exit;
    Idx := EnsureRange(Round(EnsureRange(AFrac, 0.0, 1.0) * (G_StingerFrames.Count - 1)), 0, G_StingerFrames.Count - 1);
    SrcBmp := TBitmap(G_StingerFrames[Idx]);
    if (SrcBmp = nil) or (SrcBmp.Width <= 0) or (SrcBmp.Height <= 0) then Exit;
    AIdx := Idx;
    if (ADest.PixelFormat <> pf32bit) or (ADest.Width <> SrcBmp.Width) or (ADest.Height <> SrcBmp.Height) then
    begin
      ADest.PixelFormat := pf32bit;
      ADest.Width := SrcBmp.Width;
      ADest.Height := SrcBmp.Height;
    end;
    RowBytes := SrcBmp.Width * 4;
    for Y := 0 to SrcBmp.Height - 1 do
      Move(SrcBmp.ScanLine[Y]^, ADest.ScanLine[Y]^, RowBytes);
    Result := True;
  finally
    LeaveCriticalSection(G_StingerLock);
  end;
end;

{ TStageRenderThread }

constructor TStageRenderThread.Create(AOwner: TSlideGpuStage);
begin
  FOwner := AOwner;
  FreeOnTerminate := False;
  inherited Create(True);
  Priority := tpHigher;
  Resume;
end;

procedure TStageRenderThread.Execute;
var
  ComInitHR: HResult;
begin
  ComInitHR := CoInitializeEx(nil, COINIT_MULTITHREADED);
  try
    while not Terminated do
    begin
      WaitForSingleObject(FOwner.FWakeEvent, INFINITE);
      if Terminated then Break;
      FOwner.RenderLoopWorker(Self);
    end;
  finally
    if (ComInitHR = S_OK) or (ComInitHR = S_FALSE) then
      CoUninitialize;
  end;
end;

function TStageRenderThread.IsTerminated: Boolean;
begin
  Result := Terminated;
end;

{ TSlideGpuStage }

constructor TSlideGpuStage.Create(AOwner: TComponent);
var
  PState: PD3D9StageState;
  I: Integer;
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  InitializeCriticalSection(FCritSec);
  for I := 0 to 1 do
    InitializeCriticalSection(FStreamExecLock[I]);
  FWakeEvent := CreateEvent(nil, True, False, nil);
  QueryPerformanceFrequency(FQPFreq);
  New(PState);
  FillChar(PState^, SizeOf(TD3D9StageState), 0);
  PState^.StingerLastIdx := -1;
  FGpu := PState;

  FUploadScratch := TBitmap.Create;
  FUploadScratch.PixelFormat := pf32bit;
  FStingerScratch := TBitmap.Create;
  FStingerScratch.PixelFormat := pf32bit;
  FCfg := LerConfigTransicaoGlobal;
  FMonitorRect := Rect(0, 0, 1920, 1080);
  FProgIdx := 0;
  FSlotProfile[0] := DefaultInputProProfile(0);
  FSlotProfile[1] := DefaultInputProProfile(0);
  FFtbGain := 1.0;
  FFtbGainStart := 1.0;
  FFtbGainTarget := 1.0;
  FLastDrawFtb := 1.0;
  FTransStyle := vtsFade;
  FLastDrawStyle := vtsFade;
  FLastRenderMs := 0.0;
  FCurrentFps := 0.0;
  FFpsCounter := 0;
  FFpsWindowTick := GetTickCount;
  FRenderThread := TStageRenderThread.Create(Self);
end;

destructor TSlideGpuStage.Destroy;
var
  PState: PD3D9StageState;
  I: Integer;
begin
  PararTransicoes(True);
  if FRenderThread <> nil then
  begin
    FRenderThread.Terminate;
    SetEvent(FWakeEvent);
    FRenderThread.WaitFor;
    FreeAndNil(FRenderThread);
  end;

  EnterCriticalSection(FCritSec);
  try
    LiberarDispositivoGpu;
    LiberarBuffersSw;
    FreeAndNil(FUploadScratch);
    FreeAndNil(FStingerScratch);
    PState := PD3D9StageState(FGpu);
    if PState <> nil then
    begin
      Finalize(PState^);
      Dispose(PState);
      FGpu := nil;
    end;
    if FMFPlatLib <> 0 then
    begin
      FreeLibrary(FMFPlatLib);
      FMFPlatLib := 0;
    end;
    if FDXGI1Lib <> 0 then
    begin
      FreeLibrary(FDXGI1Lib);
      FDXGI1Lib := 0;
    end;
    if FD3D11Lib <> 0 then
    begin
      FreeLibrary(FD3D11Lib);
      FD3D11Lib := 0;
    end;
    if FD3D9Lib <> 0 then
    begin
      FreeLibrary(FD3D9Lib);
      FD3D9Lib := 0;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;

  if FWakeEvent <> 0 then
  begin
    CloseHandle(FWakeEvent);
    FWakeEvent := 0;
  end;
  for I := 0 to 1 do
    DeleteCriticalSection(FStreamExecLock[I]);
  DeleteCriticalSection(FCritSec);
  inherited Destroy;
end;

procedure TSlideGpuStage.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_CHILD or WS_CLIPSIBLINGS;
  Params.WindowClass.style := Params.WindowClass.style or CS_OWNDC or CS_DBLCLKS;
  Params.WindowClass.hbrBackground := 0;
end;

procedure TSlideGpuStage.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

procedure TSlideGpuStage.WMLButtonDblClk(var Msg: TWMLButtonDblClk);
begin
  inherited;
  if Assigned(OnDblClick) then
    OnDblClick(Self);
end;

procedure TSlideGpuStage.WMPaint(var Msg: TWMPaint);
var
  PS: TPaintStruct;
  DC, DestDC: HDC;
  PState: PD3D9StageState;
  W, H: Integer;
begin
  DC := BeginPaint(Handle, PS);
  try
    if not TryEnterCriticalSection(FCritSec) then Exit;
    try
      W := ClientWidth;
      H := ClientHeight;
      if (W <= 0) or (H <= 0) then Exit;
      PState := PD3D9StageState(FGpu);

      if not FHasSlot[FProgIdx and 1] then
      begin
        Windows.FillRect(DC, ClientRect, GetStockObject(BLACK_BRUSH));
        Exit;
      end;

      { Present estica o back buffer para a area da janela: mesmo com tamanho diferente
        (logo apos redimensionar, antes do reset do device) desenha a cena em vez de pintar
        preto por cima do que a thread de render acabou de apresentar. }
      if FGpuAtivo and (PState <> nil) and (PState^.Device <> nil) and
         (FBackW > 0) and (FBackH > 0) then
      begin
        RenderizarAtualLocked(False);
        PState^.Device.Present(nil, nil, 0, nil);
      end
      else if (FSwMemDC <> 0) and (FSwW = W) and (FSwH = H) then
      begin
        DestDC := DC;
        BitBlt(DestDC, 0, 0, W, H, FSwMemDC, 0, 0, SRCCOPY);
      end
      else
        Windows.FillRect(DC, ClientRect, GetStockObject(BLACK_BRUSH));
    finally
      LeaveCriticalSection(FCritSec);
    end;
  finally
    EndPaint(Handle, PS);
  end;
end;

procedure TSlideGpuStage.Resize;
begin
  inherited Resize;
  if not HandleAllocated then Exit;
  EnterCriticalSection(FCritSec);
  try
    if (ClientWidth > 0) and (ClientHeight > 0) and
       ((ClientWidth <> FBackW) or (ClientHeight <> FBackH)) then
    begin
      FDeviceNeedsReset := True;
      { Redesenha ja no novo tamanho, mesmo sem quadro novo (video pausado, imagem
        parada). Sem isso o reset do device so acontecia no proximo quadro e a area
        ficava preta (ex.: compositor levado para o monitor do Program). }
      FForcePresent := True;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
  SinalizarThreadRender;
end;

procedure TSlideGpuStage.RecarregarConfig;
begin
  EnterCriticalSection(FCritSec);
  try
    FCfg := LerConfigTransicaoGlobal;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.DefinirMonitorRect(const R: TRect);
begin
  EnterCriticalSection(FCritSec);
  try
    FMonitorRect := R;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.ConfigurarNotificacaoTransicao(AHwnd: HWND; AMsg: UINT);
begin
  EnterCriticalSection(FCritSec);
  try
    FNotifyHwnd := AHwnd;
    FNotifyMsg := AMsg;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.GetTemImagem: Boolean;
begin
  EnterCriticalSection(FCritSec);
  try
    Result := FHasSlot[FProgIdx and 1];
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.GetProgSlotIndex: Integer;
begin
  EnterCriticalSection(FCritSec);
  try
    Result := FProgIdx and 1;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.GetDestSlotIndex: Integer;
begin
  EnterCriticalSection(FCritSec);
  try
    Result := 1 - (FProgIdx and 1);
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.GarantirD3DExCarregado: Boolean;
var
  PState: PD3D9StageState;
  CreateEx: TDirect3DCreate9ExProc;
  HR: HResult;
begin
  Result := False;
  if (not FCfg.UsarGPU) or FGpuFalhouDefinitivo then Exit;
  PState := PD3D9StageState(FGpu);
  if PState = nil then Exit;
  if PState^.D3DEx <> nil then
  begin
    Result := True;
    Exit;
  end;

  if FD3D9Lib = 0 then
    FD3D9Lib := LoadLibrary('d3d9.dll');
  if FD3D9Lib = 0 then
  begin
    FGpuFalhouDefinitivo := True;
    Exit;
  end;

  @CreateEx := GetProcAddress(FD3D9Lib, 'Direct3DCreate9Ex');
  if not Assigned(CreateEx) then
  begin
    FGpuFalhouDefinitivo := True;
    Exit;
  end;

  HR := CreateEx(D3D_SDK_VERSION, PState^.D3DEx);
  if Failed(HR) or (PState^.D3DEx = nil) then
  begin
    PState^.D3DEx := nil;
    FGpuFalhouDefinitivo := True;
    Exit;
  end;
  Result := True;
end;

function TSlideGpuStage.ResolverAdapterParaJanela: UINT;
var
  PState: PD3D9StageState;
  HMon: THMonitor;
  I, Cnt: UINT;
begin
  Result := 0;
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.D3DEx = nil) then Exit;

  GarantirProcsCompositor;
  if not Assigned(GMonitorFromWnd) then Exit;

  HMon := GMonitorFromWnd(Handle, MONITOR_DEFAULTTONEAREST_VAL);
  if HMon = 0 then Exit;

  Cnt := PState^.D3DEx.GetAdapterCount;
  if Cnt > 0 then
  begin
    for I := 0 to Cnt - 1 do
    begin
      if PState^.D3DEx.GetAdapterMonitor(I) = HMon then
      begin
        Result := I;
        Exit;
      end;
    end;
  end;
end;

procedure TSlideGpuStage.LiberarStreamSharedTexturesLocked;
var
  PState: PD3D9StageState;
  I: Integer;
begin
  PState := PD3D9StageState(FGpu);
  if PState = nil then Exit;
  for I := 0 to 1 do
  begin
    PState^.StreamTex9[I] := nil;
    PState^.StreamTex11[I] := nil;
    PState^.StreamSharedH[I] := 0;
  end;
end;

procedure TSlideGpuStage.LiberarDxgiDeviceLocked;
var
  PState: PD3D9StageState;
begin
  LiberarStreamSharedTexturesLocked;
  PState := PD3D9StageState(FGpu);
  if PState <> nil then
  begin
    PState^.DxgiMgr := nil;
    PState^.DxgiResetToken := 0;
    PState^.Dev11Ctx := nil;
    PState^.Dev11 := nil;
  end;
  FDxgiAtivo := False;
end;

function TSlideGpuStage.GarantirDxgiD3D11DeviceLocked: Boolean;
var
  PState: PD3D9StageState;
  D3D11CreateProc: TD3D11CreateDeviceProc;
  CreateFac1Proc: TCreateDXGIFactory1Proc;
  MFCreateMgrProc: TMFCreateDXGIDeviceManagerProc;
  TargetLuid: Int64;
  Fac1: IDXGIFactory1;
  CandAdapter, MatchedAdapter: IDXGIAdapter1;
  ADesc1: TDXGIAdapterDesc1;
  Idx: UINT;
  MT10: ID3D10Multithread;
  HR: HResult;
begin
  Result := False;
  if (not FCfg.UsarGPU) or (not FCfg.VideoModoGPU) then
  begin
    LiberarDxgiDeviceLocked;
    Exit;
  end;

  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.D3DEx = nil) or (PState^.Device = nil) then Exit;
  if (PState^.Dev11 <> nil) and (PState^.Dev11Ctx <> nil) and (PState^.DxgiMgr <> nil) then
  begin
    FDxgiAtivo := True;
    Result := True;
    Exit;
  end;

  LiberarDxgiDeviceLocked;
  if FD3D11Lib = 0 then FD3D11Lib := LoadLibrary('d3d11.dll');
  if FDXGI1Lib = 0 then FDXGI1Lib := LoadLibrary('dxgi.dll');
  if FMFPlatLib = 0 then FMFPlatLib := LoadLibrary('mfplat.dll');
  if (FD3D11Lib = 0) or (FMFPlatLib = 0) then Exit;

  @D3D11CreateProc := GetProcAddress(FD3D11Lib, 'D3D11CreateDevice');
  @MFCreateMgrProc := GetProcAddress(FMFPlatLib, 'MFCreateDXGIDeviceManager');
  if (not Assigned(D3D11CreateProc)) or (not Assigned(MFCreateMgrProc)) then Exit;

  MatchedAdapter := nil;
  if (FDXGI1Lib <> 0) and Succeeded(PState^.D3DEx.GetAdapterLUID(FActiveAdapter, TargetLuid)) then
  begin
    @CreateFac1Proc := GetProcAddress(FDXGI1Lib, 'CreateDXGIFactory1');
    if Assigned(CreateFac1Proc) and Succeeded(CreateFac1Proc(IID_IDXGIFactory1, Fac1)) and (Fac1 <> nil) then
    begin
      Idx := 0;
      while Succeeded(Fac1.EnumAdapters1(Idx, CandAdapter)) and (CandAdapter <> nil) do
      begin
        if Succeeded(CandAdapter.GetDesc1(ADesc1)) and (ADesc1.AdapterLuid = TargetLuid) then
        begin
          MatchedAdapter := CandAdapter;
          Break;
        end;
        CandAdapter := nil;
        Inc(Idx);
      end;
    end;
  end;

  if MatchedAdapter <> nil then
    HR := D3D11CreateProc(MatchedAdapter, D3D_DRIVER_TYPE_UNKNOWN, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT,
      nil, 0, D3D11_SDK_VERSION, PState^.Dev11, nil, PState^.Dev11Ctx)
  else
    HR := D3D11CreateProc(nil, D3D_DRIVER_TYPE_HARDWARE, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT,
      nil, 0, D3D11_SDK_VERSION, PState^.Dev11, nil, PState^.Dev11Ctx);

  if Failed(HR) or (PState^.Dev11 = nil) or (PState^.Dev11Ctx = nil) then
  begin
    LiberarDxgiDeviceLocked;
    Exit;
  end;

  if Succeeded(PState^.Dev11.QueryInterface(IID_ID3D10Multithread, MT10)) and (MT10 <> nil) then
    MT10.SetMultithreadProtected(True);

  HR := MFCreateMgrProc(PState^.DxgiResetToken, PState^.DxgiMgr);
  if Failed(HR) or (PState^.DxgiMgr = nil) then
  begin
    LiberarDxgiDeviceLocked;
    Exit;
  end;

  HR := PState^.DxgiMgr.ResetDevice(PState^.Dev11, PState^.DxgiResetToken);
  if Failed(HR) then
  begin
    LiberarDxgiDeviceLocked;
    Exit;
  end;

  FDxgiAtivo := True;
  Result := True;
end;

function TSlideGpuStage.GarantirStreamSharedTexturesLocked(W, H: Integer): Boolean;
var
  PState: PD3D9StageState;
  Desc11: TD3D11Texture2DDesc;
  I: Integer;
  Res: IDXGIResource;
  SharedH: THandle;
  HR: HResult;
  Surf: IDirect3DSurface9;
begin
  Result := False;
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.Device = nil) or (W <= 0) or (H <= 0) then Exit;
  if not GarantirDxgiD3D11DeviceLocked then Exit;

  if (PState^.StreamTex11[0] <> nil) and (PState^.StreamTex9[0] <> nil) and
     (PState^.StreamTex11[1] <> nil) and (PState^.StreamTex9[1] <> nil) then
  begin
    Result := True;
    Exit;
  end;

  LiberarStreamSharedTexturesLocked;
  FillChar(Desc11, SizeOf(Desc11), 0);
  Desc11.Width := W;
  Desc11.Height := H;
  Desc11.MipLevels := 1;
  Desc11.ArraySize := 1;
  Desc11.Format := DXGI_FORMAT_B8G8R8A8_UNORM;
  Desc11.SampleDesc.Count := 1;
  Desc11.Usage := D3D11_USAGE_DEFAULT;
  Desc11.BindFlags := D3D11_BIND_SHADER_RESOURCE or D3D11_BIND_RENDER_TARGET;
  Desc11.MiscFlags := D3D11_RESOURCE_MISC_SHARED;

  for I := 0 to 1 do
  begin
    HR := PState^.Dev11.CreateTexture2D(@Desc11, nil, PState^.StreamTex11[I]);
    if Failed(HR) or (PState^.StreamTex11[I] = nil) then
    begin
      LiberarStreamSharedTexturesLocked;
      FDxgiAtivo := False;
      Exit;
    end;
    if Failed(PState^.StreamTex11[I].QueryInterface(IID_IDXGIResource, Res)) or (Res = nil) then
    begin
      LiberarStreamSharedTexturesLocked;
      FDxgiAtivo := False;
      Exit;
    end;
    SharedH := 0;
    if Failed(Res.GetSharedHandle(SharedH)) or (SharedH = 0) then
    begin
      LiberarStreamSharedTexturesLocked;
      FDxgiAtivo := False;
      Exit;
    end;
    PState^.StreamSharedH[I] := SharedH;
    HR := PState^.Device.CreateTexture(W, H, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8,
      D3DPOOL_DEFAULT, PState^.StreamTex9[I], @PState^.StreamSharedH[I]);
    if Failed(HR) or (PState^.StreamTex9[I] = nil) then
    begin
      LiberarStreamSharedTexturesLocked;
      FDxgiAtivo := False;
      Exit;
    end;
    if Succeeded(PState^.StreamTex9[I].GetSurfaceLevel(0, Surf)) and (Surf <> nil) then
      PState^.Device.ColorFill(Surf, nil, $FF000000);
  end;

  FDxgiAtivo := True;
  Result := True;
end;

function TSlideGpuStage.CopiarStreamDxgiParaSlotTexLocked(ASlotIdx: Integer): Boolean;
var
  PState: PD3D9StageState;
  SrcSurf, DstSurf: IDirect3DSurface9;
  SIdx: Integer;
begin
  Result := False;
  SIdx := ASlotIdx and 1;
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.Device = nil) or (PState^.StreamTex9[SIdx] = nil) or
     (PState^.Tex[SIdx] = nil) then Exit;
  if Failed(PState^.StreamTex9[SIdx].GetSurfaceLevel(0, SrcSurf)) or (SrcSurf = nil) then Exit;
  if Failed(PState^.Tex[SIdx].GetSurfaceLevel(0, DstSurf)) or (DstSurf = nil) then Exit;
  Result := Succeeded(PState^.Device.StretchRect(SrcSurf, nil, DstSurf, nil, D3DTEXF_LINEAR));
  if Result then
    FHasSlot[SIdx] := True;
end;

procedure TSlideGpuStage.LiberarRecursosVram;
var
  PState: PD3D9StageState;
begin
  LiberarStreamSharedTexturesLocked;
  PState := PD3D9StageState(FGpu);
  if PState = nil then Exit;
  PState^.Tex[0] := nil;
  PState^.Tex[1] := nil;
  PState^.TexSnap := nil;
  PState^.ThumbRT := nil;
  PState^.ThumbSys := nil;
  PState^.TexStinger := nil;
  PState^.SysStingSurf := nil;
  PState^.StingerW := 0;
  PState^.StingerH := 0;
  PState^.StingerLastIdx := -1;
  PState^.SysSurf := nil;
end;

procedure TSlideGpuStage.LiberarDispositivoGpu;
var
  PState: PD3D9StageState;
begin
  LiberarDxgiDeviceLocked;
  LiberarRecursosVram;
  PState := PD3D9StageState(FGpu);
  if PState <> nil then
  begin
    PState^.PixelShader := nil;
    PState^.Device := nil;
  end;
  FGpuAtivo := False;
  FDxgiAtivo := False;
  FUsePixelShader := False;
  FBackW := 0;
  FBackH := 0;
end;

procedure TSlideGpuStage.LiberarBuffersSw;
var
  I: Integer;
begin
  for I := 0 to 1 do
  begin
    if FSwBits[I] <> nil then
    begin
      FreeMem(FSwBits[I]);
      FSwBits[I] := nil;
    end;
  end;
  if FSwBitsSnap <> nil then
  begin
    FreeMem(FSwBitsSnap);
    FSwBitsSnap := nil;
  end;
  if (FSwMemDC <> 0) and (FSwOldBmp <> 0) then
    SelectObject(FSwMemDC, FSwOldBmp);
  FSwOldBmp := 0;
  if FSwDibFront <> 0 then
  begin
    DeleteObject(FSwDibFront);
    FSwDibFront := 0;
  end;
  if FSwMemDC <> 0 then
  begin
    DeleteDC(FSwMemDC);
    FSwMemDC := 0;
  end;
  FSwBitsFront := nil;
  FSwW := 0;
  FSwH := 0;
  FSwStride := 0;
  FSwBufBytes := 0;
end;

function TSlideGpuStage.GarantirBuffersSw(W, H: Integer): Boolean;
var
  BMI: TBitmapInfo;
begin
  Result := False;
  if (W <= 0) or (H <= 0) then Exit;
  if (FSwW = W) and (FSwH = H) and (FSwBits[0] <> nil) and (FSwBits[1] <> nil) and
     (FSwBitsSnap <> nil) and (FSwBitsFront <> nil) and (FSwMemDC <> 0) then
  begin
    Result := True;
    Exit;
  end;

  LiberarBuffersSw;
  FSwW := W;
  FSwH := H;
  FSwStride := W * 4;
  FSwBufBytes := FSwStride * H;

  GetMem(FSwBits[0], FSwBufBytes);
  GetMem(FSwBits[1], FSwBufBytes);
  GetMem(FSwBitsSnap, FSwBufBytes);
  FillChar(FSwBits[0]^, FSwBufBytes, 0);
  FillChar(FSwBits[1]^, FSwBufBytes, 0);
  FillChar(FSwBitsSnap^, FSwBufBytes, 0);

  FillChar(BMI, SizeOf(BMI), 0);
  BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  BMI.bmiHeader.biWidth := W;
  BMI.bmiHeader.biHeight := -H; { top-down para ScanLine[0] coincidir com linha 0 }
  BMI.bmiHeader.biPlanes := 1;
  BMI.bmiHeader.biBitCount := 32;
  BMI.bmiHeader.biCompression := BI_RGB;

  FSwMemDC := CreateCompatibleDC(0);
  FSwDibFront := CreateDIBSection(FSwMemDC, BMI, DIB_RGB_COLORS, FSwBitsFront, 0, 0);
  if (FSwMemDC = 0) or (FSwDibFront = 0) or (FSwBitsFront = nil) then
  begin
    LiberarBuffersSw;
    Exit;
  end;
  FSwOldBmp := SelectObject(FSwMemDC, FSwDibFront);
  FillChar(FSwBitsFront^, FSwBufBytes, 0);
  Result := True;
end;

function TSlideGpuStage.GarantirDispositivoGpu(W, H: Integer): Boolean;
var
  PState: PD3D9StageState;
  Adapter: UINT;
  PP: TD3DPresentParameters;
  HR: HResult;
  PrecisaRecriarDev, PrecisaReset: Boolean;
  I: Integer;
  Surf: IDirect3DSurface9;
begin
  Result := False;
  if (W <= 0) or (H <= 0) then Exit;
  if not GarantirBuffersSw(W, H) then Exit;
  if not GarantirD3DExCarregado then Exit;

  if not HandleAllocated then
    HandleNeeded;

  PState := PD3D9StageState(FGpu);
  Adapter := ResolverAdapterParaJanela;
  PrecisaRecriarDev := (PState^.Device = nil) or (Adapter <> FActiveAdapter);
  PrecisaReset := FDeviceNeedsReset or (FBackW <> W) or (FBackH <> H);

  if (not PrecisaRecriarDev) and (PState^.Device <> nil) then
  begin
    HR := PState^.Device.CheckDeviceState(Handle);
    if (HR <> S_OK) and (HR <> $08760878) then { <> S_OK e <> S_PRESENT_OCCLUDED }
    begin
      if HR = $08760877 then { S_PRESENT_MODE_CHANGED }
        PrecisaReset := True
      else
        PrecisaRecriarDev := True;
    end;
  end;

  FillChar(PP, SizeOf(PP), 0);
  PP.BackBufferWidth := W;
  PP.BackBufferHeight := H;
  PP.BackBufferFormat := D3DFMT_X8R8G8B8;
  PP.BackBufferCount := 1;
  PP.SwapEffect := D3DSWAPEFFECT_DISCARD;
  PP.hDeviceWindow := Handle;
  PP.Windowed := True;
  PP.PresentationInterval := D3DPRESENT_INTERVAL_IMMEDIATE;

  if (not PrecisaRecriarDev) and PrecisaReset then
  begin
    LiberarRecursosVram;
    HR := PState^.Device.ResetEx(@PP, nil);
    if Failed(HR) then
      PrecisaRecriarDev := True;
  end;

  if PrecisaRecriarDev then
  begin
    LiberarDispositivoGpu;
    FActiveAdapter := Adapter;
    HR := PState^.D3DEx.CreateDeviceEx(Adapter, D3DDEVTYPE_HAL, Handle,
      D3DCREATE_HARDWARE_VERTEXPROCESSING or D3DCREATE_MULTITHREADED or D3DCREATE_FPU_PRESERVE,
      @PP, nil, PState^.Device);
    if Failed(HR) then
    begin
      PState^.Device := nil;
      HR := PState^.D3DEx.CreateDeviceEx(Adapter, D3DDEVTYPE_HAL, Handle,
        D3DCREATE_SOFTWARE_VERTEXPROCESSING or D3DCREATE_MULTITHREADED or D3DCREATE_FPU_PRESERVE,
        @PP, nil, PState^.Device);
    end;
    if Failed(HR) or (PState^.Device = nil) then
    begin
      LiberarDispositivoGpu;
      Exit;
    end;

    HR := PState^.Device.CreatePixelShader(@CROSSFADE_PS20_TOKENS[0], PState^.PixelShader);
    FUsePixelShader := Succeeded(HR) and (PState^.PixelShader <> nil);
  end;

  if (PState^.SysSurf = nil) or (PState^.Tex[0] = nil) or (PState^.Tex[1] = nil) or
     (PState^.TexSnap = nil) or (FBackW <> W) or (FBackH <> H) then
  begin
    LiberarRecursosVram;
    HR := PState^.Device.CreateOffscreenPlainSurface(W, H, D3DFMT_X8R8G8B8, D3DPOOL_SYSTEMMEM,
      PState^.SysSurf, nil);
    if Succeeded(HR) then
      HR := PState^.Device.CreateTexture(W, H, 1, D3DUSAGE_RENDERTARGET, D3DFMT_X8R8G8B8,
        D3DPOOL_DEFAULT, PState^.Tex[0], nil);
    if Succeeded(HR) then
      HR := PState^.Device.CreateTexture(W, H, 1, D3DUSAGE_RENDERTARGET, D3DFMT_X8R8G8B8,
        D3DPOOL_DEFAULT, PState^.Tex[1], nil);
    if Succeeded(HR) then
      HR := PState^.Device.CreateTexture(W, H, 1, D3DUSAGE_RENDERTARGET, D3DFMT_X8R8G8B8,
        D3DPOOL_DEFAULT, PState^.TexSnap, nil);

    if Failed(HR) then
    begin
      LiberarDispositivoGpu;
      Exit;
    end;

    for I := 0 to 1 do
    begin
      if (PState^.Tex[I] <> nil) and Succeeded(PState^.Tex[I].GetSurfaceLevel(0, Surf)) and (Surf <> nil) then
        PState^.Device.ColorFill(Surf, nil, $FF000000);
    end;

    FBackW := W;
    FBackH := H;
    FDeviceNeedsReset := False;
    FGpuAtivo := True;

    GarantirStreamSharedTexturesLocked(W, H);

    for I := 0 to 1 do
    begin
      if FHasSlot[I] and (not FStreamActive[I]) and (FSwBits[I] <> nil) then
        UploadSwParaTexturaGpu(FSwBits[I], W, H, Pointer(PState^.Tex[I]));
    end;
  end
  else
  begin
    FDeviceNeedsReset := False;
    FGpuAtivo := True;
    if FCfg.VideoModoGPU and ((PState^.StreamTex11[0] = nil) or (PState^.StreamTex9[0] = nil)) then
      GarantirStreamSharedTexturesLocked(W, H);
  end;

  Result := FGpuAtivo;
end;

function TSlideGpuStage.ConverterBitmapParaBgTopDown(ABmp: TBitmap; DstBits: Pointer;
  W, H: Integer): Boolean;
var
  Y, Nw, Nh, Ox, Oy, SrcW, SrcH: Integer;
  SrcBmp: TBitmap;
  DstPtr: PByte;
  SrcPtr: PByte;
begin
  Result := False;
  if (ABmp = nil) or (DstBits = nil) or (W <= 0) or (H <= 0) then Exit;

  SrcBmp := ABmp;
  if (ABmp.PixelFormat <> pf32bit) or (ABmp.Width <> W) or (ABmp.Height <> H) then
  begin
    if FUploadScratch.PixelFormat <> pf32bit then
      FUploadScratch.PixelFormat := pf32bit;
    if (FUploadScratch.Width <> W) or (FUploadScratch.Height <> H) then
    begin
      FUploadScratch.Width := W;
      FUploadScratch.Height := H;
    end;
    FUploadScratch.Canvas.Brush.Color := clBlack;
    FUploadScratch.Canvas.Brush.Style := bsSolid;
    FUploadScratch.Canvas.FillRect(Rect(0, 0, W, H));

    SrcW := ABmp.Width;
    SrcH := ABmp.Height;
    if (SrcW > 0) and (SrcH > 0) then
    begin
      if (SrcW = W) and (SrcH = H) then
        BitBlt(FUploadScratch.Canvas.Handle, 0, 0, W, H, ABmp.Canvas.Handle, 0, 0, SRCCOPY)
      else
      begin
        if (SrcW / SrcH) > (W / H) then
        begin
          Nw := W;
          Nh := Max(1, Round(W * (SrcH / SrcW)));
        end
        else
        begin
          Nh := H;
          Nw := Max(1, Round(H * (SrcW / SrcH)));
        end;
        Ox := (W - Nw) div 2;
        Oy := (H - Nh) div 2;
        SetStretchBltMode(FUploadScratch.Canvas.Handle, HALFTONE);
        SetBrushOrgEx(FUploadScratch.Canvas.Handle, 0, 0, nil);
        StretchBlt(FUploadScratch.Canvas.Handle, Ox, Oy, Nw, Nh,
          ABmp.Canvas.Handle, 0, 0, SrcW, SrcH, SRCCOPY);
      end;
    end;
    SrcBmp := FUploadScratch;
  end;

  for Y := 0 to H - 1 do
  begin
    SrcPtr := SrcBmp.ScanLine[Y];
    DstPtr := PByte(Integer(DstBits) + Y * W * 4);
    Move(SrcPtr^, DstPtr^, W * 4);
  end;
  Result := True;
end;

function TSlideGpuStage.ConverterRawBgraParaBgTopDown(Bits: Pointer; Stride, SrcW, SrcH: Integer;
  TopDown: Boolean; DstBits: Pointer; W, H: Integer): Boolean;
var
  Y, Nw, Nh, Ox, Oy, SrcY: Integer;
  BMI: TBitmapInfo;
  SrcRow, DstRow: PByte;
begin
  Result := False;
  if (Bits = nil) or (DstBits = nil) or (SrcW <= 0) or (SrcH <= 0) or (W <= 0) or (H <= 0) then Exit;
  if Stride <= 0 then Stride := SrcW * 4;

  if (SrcW = W) and (SrcH = H) then
  begin
    if TopDown and (Stride = W * 4) then
      Move(Bits^, DstBits^, W * H * 4)
    else
    begin
      for Y := 0 to H - 1 do
      begin
        if TopDown then SrcY := Y else SrcY := H - 1 - Y;
        SrcRow := PByte(Integer(Bits) + SrcY * Stride);
        DstRow := PByte(Integer(DstBits) + Y * W * 4);
        Move(SrcRow^, DstRow^, W * 4);
      end;
    end;
    Result := True;
    Exit;
  end;

  if FUploadScratch.PixelFormat <> pf32bit then
    FUploadScratch.PixelFormat := pf32bit;
  if (FUploadScratch.Width <> W) or (FUploadScratch.Height <> H) then
  begin
    FUploadScratch.Width := W;
    FUploadScratch.Height := H;
  end;
  FUploadScratch.Canvas.Brush.Color := clBlack;
  FUploadScratch.Canvas.Brush.Style := bsSolid;
  FUploadScratch.Canvas.FillRect(Rect(0, 0, W, H));

  if (SrcW / SrcH) > (W / H) then
  begin
    Nw := W;
    Nh := Max(1, Round(W * (SrcH / SrcW)));
  end
  else
  begin
    Nh := H;
    Nw := Max(1, Round(H * (SrcW / SrcH)));
  end;
  Ox := (W - Nw) div 2;
  Oy := (H - Nh) div 2;

  FillChar(BMI, SizeOf(BMI), 0);
  BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  if (Stride mod 4 = 0) and (Stride >= SrcW * 4) then
    BMI.bmiHeader.biWidth := Stride div 4
  else
    BMI.bmiHeader.biWidth := SrcW;
  if TopDown then
    BMI.bmiHeader.biHeight := -SrcH
  else
    BMI.bmiHeader.biHeight := SrcH;
  BMI.bmiHeader.biPlanes := 1;
  BMI.bmiHeader.biBitCount := 32;
  BMI.bmiHeader.biCompression := BI_RGB;

  SetStretchBltMode(FUploadScratch.Canvas.Handle, HALFTONE);
  SetBrushOrgEx(FUploadScratch.Canvas.Handle, 0, 0, nil);
  StretchDIBits(FUploadScratch.Canvas.Handle, Ox, Oy, Nw, Nh,
    0, 0, SrcW, SrcH, Bits, BMI, DIB_RGB_COLORS, SRCCOPY);

  for Y := 0 to H - 1 do
  begin
    SrcRow := FUploadScratch.ScanLine[Y];
    DstRow := PByte(Integer(DstBits) + Y * W * 4);
    Move(SrcRow^, DstRow^, W * 4);
  end;
  Result := True;
end;

function TSlideGpuStage.UploadSwParaTexturaGpu(SrcBits: Pointer; W, H: Integer;
  const DstTex: Pointer): Boolean;
var
  PState: PD3D9StageState;
  Tex: IDirect3DTexture9;
  LR: TD3DLockedRect;
  DstSurf: IDirect3DSurface9;
  Y, RowBytes: Integer;
  P, Q: PByte;
begin
  Result := False;
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.Device = nil) or (PState^.SysSurf = nil) or
     (SrcBits = nil) or (DstTex = nil) then Exit;

  Tex := IDirect3DTexture9(DstTex);
  if Failed(PState^.SysSurf.LockRect(LR, nil, 0)) then Exit;
  try
    RowBytes := W * 4;
    if LR.Pitch = RowBytes then
      Move(SrcBits^, LR.pBits^, RowBytes * H)
    else
    begin
      for Y := 0 to H - 1 do
      begin
        P := PByte(Integer(SrcBits) + Y * RowBytes);
        Q := PByte(Integer(LR.pBits) + Y * LR.Pitch);
        Move(P^, Q^, RowBytes);
      end;
    end;
  finally
    PState^.SysSurf.UnlockRect;
  end;

  if Failed(Tex.GetSurfaceLevel(0, DstSurf)) then Exit;
  Result := Succeeded(PState^.Device.UpdateSurface(PState^.SysSurf, nil, DstSurf, nil));
end;

procedure TSlideGpuStage.DesenharCenaGpu(const Tex0, Tex1: Pointer;
  AStyle: TVMixTransitionStyle; ASmoothProg, AFtbGain: Double; W, H: Integer);
var
  PState: PD3D9StageState;
  Dev: IDirect3DDevice9Ex;
  T0, T1: IDirect3DTexture9;
  Verts: array[0..3] of TD3DSlideVertex;
  C0: array[0..3] of Single;
  VP: TD3DViewport9;

  procedure SetupQuad(X0, Y0, X1, Y1, U0a, V0a, U0b, V0b, U1a, V1a, U1b, V1b: Single; AColor: DWORD);
  begin
    Verts[0].X := X0 - 0.5; Verts[0].Y := Y0 - 0.5; Verts[0].Z := 0.0; Verts[0].RHW := 1.0;
    Verts[0].Color := AColor; Verts[0].U0 := U0a; Verts[0].V0 := V0a; Verts[0].U1 := U1a; Verts[0].V1 := V1a;

    Verts[1].X := X1 - 0.5; Verts[1].Y := Y0 - 0.5; Verts[1].Z := 0.0; Verts[1].RHW := 1.0;
    Verts[1].Color := AColor; Verts[1].U0 := U0b; Verts[1].V0 := V0a; Verts[1].U1 := U1b; Verts[1].V1 := V1a;

    Verts[2].X := X0 - 0.5; Verts[2].Y := Y1 - 0.5; Verts[2].Z := 0.0; Verts[2].RHW := 1.0;
    Verts[2].Color := AColor; Verts[2].U0 := U0a; Verts[2].V0 := V0b; Verts[2].U1 := U1a; Verts[2].V1 := V1b;

    Verts[3].X := X1 - 0.5; Verts[3].Y := Y1 - 0.5; Verts[3].Z := 0.0; Verts[3].RHW := 1.0;
    Verts[3].Color := AColor; Verts[3].U0 := U0b; Verts[3].V0 := V0b; Verts[3].U1 := U1b; Verts[3].V1 := V1b;
  end;

  procedure DrawTexturedPS(const S0, S1: IDirect3DTexture9; Mix, Gain, OutA: Single);
  begin
    C0[0] := Mix; C0[1] := Gain; C0[2] := OutA; C0[3] := 0.0;
    Dev.SetTexture(0, S0);
    Dev.SetTexture(1, S1);
    Dev.SetPixelShader(PState^.PixelShader);
    Dev.SetPixelShaderConstantF(0, @C0[0], 1);
    Dev.DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, @Verts[0], SizeOf(TD3DSlideVertex));
  end;

  procedure DrawSolidQuad(X0, Y0, X1, Y1: Single; ARGBColor: DWORD);
  begin
    Dev.SetPixelShader(nil);
    Dev.SetTexture(0, nil);
    Dev.SetTexture(1, nil);
    Dev.SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_SELECTARG1);
    Dev.SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_DIFFUSE);
    Dev.SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_SELECTARG1);
    Dev.SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_DIFFUSE);
    Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
    Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
    Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
    SetupQuad(X0, Y0, X1, Y1, 0, 0, 1, 1, 0, 0, 1, 1, ARGBColor);
    Dev.DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, @Verts[0], SizeOf(TD3DSlideVertex));
  end;

  procedure SetupQuadComPerfilSlot(ASlotIdx: Integer; X0, Y0, X1, Y1: Single; AColor: DWORD);
  var
    PosCfg: TInputPositionTransform;
    U0, V0, U1, V1, TmpU: Single;
    Cx, Cy, Hw, Hh, Px, Py, Rad, CosA, SinA: Single;
    Lx: array[0..3] of Single;
    Ly: array[0..3] of Single;
    J: Integer;
  begin
    PosCfg := FSlotProfile[ASlotIdx and 1].Position;
    if not PosCfg.Enabled then
    begin
      SetupQuad(X0, Y0, X1, Y1, 0, 0, 1, 1, 0, 0, 1, 1, AColor);
      Exit;
    end;

    U0 := EnsureRange(PosCfg.CropL, 0.0, 0.48);
    V0 := EnsureRange(PosCfg.CropT, 0.0, 0.48);
    U1 := EnsureRange(1.0 - EnsureRange(PosCfg.CropR, 0.0, 0.48), U0 + 0.02, 1.0);
    V1 := EnsureRange(1.0 - EnsureRange(PosCfg.CropB, 0.0, 0.48), V0 + 0.02, 1.0);
    if PosCfg.MirrorH then
    begin
      TmpU := U0;
      U0 := U1;
      U1 := TmpU;
    end;

    Cx := (X0 + X1) * 0.5 + EnsureRange(PosCfg.PanX, -1.0, 1.0) * ((X1 - X0) * 0.5);
    Cy := (Y0 + Y1) * 0.5 + EnsureRange(PosCfg.PanY, -1.0, 1.0) * ((Y1 - Y0) * 0.5);
    Hw := ((X1 - X0) * 0.5) * EnsureRange(PosCfg.ZoomX, 0.10, 4.00);
    Hh := ((Y1 - Y0) * 0.5) * EnsureRange(PosCfg.ZoomY, 0.10, 4.00);

    Lx[0] := -Hw; Ly[0] := -Hh;
    Lx[1] :=  Hw; Ly[1] := -Hh;
    Lx[2] := -Hw; Ly[2] :=  Hh;
    Lx[3] :=  Hw; Ly[3] :=  Hh;

    Rad := PosCfg.RotateDeg * (Pi / 180.0);
    CosA := Cos(Rad);
    SinA := Sin(Rad);

    SetupQuad(X0, Y0, X1, Y1, U0, V0, U1, V1, U0, V0, U1, V1, AColor);
    for J := 0 to 3 do
    begin
      if Abs(PosCfg.RotateDeg) > 0.05 then
      begin
        Px := Cx + (Lx[J] * CosA - Ly[J] * SinA);
        Py := Cy + (Lx[J] * SinA + Ly[J] * CosA);
      end
      else
      begin
        Px := Cx + Lx[J];
        Py := Cy + Ly[J];
      end;
      Verts[J].X := Px - 0.5;
      Verts[J].Y := Py - 0.5;
    end;
  end;

  { Desenha um quad alinhado aos pixels da tela (UV 1:1 fixo, sem esticar o slide) }
  procedure DrawScreenAlignedQuadPS(X0, Y0, X1, Y1, Mix, Gain: Single);
  var
    Cx0, Cy0, Cx1, Cy1, U0, V0, U1, V1: Single;
  begin
    Cx0 := EnsureRange(X0, 0.0, W);
    Cy0 := EnsureRange(Y0, 0.0, H);
    Cx1 := EnsureRange(X1, 0.0, W);
    Cy1 := EnsureRange(Y1, 0.0, H);
    if (Cx1 <= Cx0 + 0.25) or (Cy1 <= Cy0 + 0.25) then Exit;
    U0 := Cx0 / W;
    V0 := Cy0 / H;
    U1 := Cx1 / W;
    V1 := Cy1 / H;
    SetupQuad(Cx0, Cy0, Cx1, Cy1, U0, V0, U1, V1, U0, V0, U1, V1, $FFFFFFFF);
    DrawTexturedPS(T0, T1, Mix, Gain, 1.0);
  end;

  { Desenha um poligono radial (Circulo/Elipse ou Losango) com UV 1:1 fixo na tela }
  procedure DrawScreenAlignedFanPS(Rx, Ry, Mix, Gain: Single; NumSegs: Integer);
  var
    FanVerts: array[0..66] of TD3DSlideVertex;
    K, Segs: Integer;
    Ang, Vx, Vy, Cx, Cy: Single;
  begin
    if (Rx <= 0.5) or (Ry <= 0.5) then Exit;
    Segs := EnsureRange(NumSegs, 4, 64);
    Cx := W * 0.5;
    Cy := H * 0.5;

    FanVerts[0].X := Cx - 0.5;
    FanVerts[0].Y := Cy - 0.5;
    FanVerts[0].Z := 0.0;
    FanVerts[0].RHW := 1.0;
    FanVerts[0].Color := $FFFFFFFF;
    FanVerts[0].U0 := 0.5;
    FanVerts[0].V0 := 0.5;
    FanVerts[0].U1 := 0.5;
    FanVerts[0].V1 := 0.5;

    for K := 0 to Segs do
    begin
      Ang := (2.0 * Pi * K) / Segs;
      Vx := Cx + Rx * Cos(Ang);
      Vy := Cy + Ry * Sin(Ang);
      FanVerts[K + 1].X := Vx - 0.5;
      FanVerts[K + 1].Y := Vy - 0.5;
      FanVerts[K + 1].Z := 0.0;
      FanVerts[K + 1].RHW := 1.0;
      FanVerts[K + 1].Color := $FFFFFFFF;
      FanVerts[K + 1].U0 := Vx / W;
      FanVerts[K + 1].V0 := Vy / H;
      FanVerts[K + 1].U1 := Vx / W;
      FanVerts[K + 1].V1 := Vy / H;
    end;

    C0[0] := Mix; C0[1] := Gain; C0[2] := 1.0; C0[3] := 0.0;
    Dev.SetTexture(0, T0);
    Dev.SetTexture(1, T1);
    Dev.SetPixelShader(PState^.PixelShader);
    Dev.SetPixelShaderConstantF(0, @C0[0], 1);
    Dev.DrawPrimitiveUP(D3DPT_TRIANGLEFAN, Segs, @FanVerts[0], SizeOf(TD3DSlideVertex));
  end;

var
  S, FtbG, Z0, Z1, HalfSpan, HalfSpan1, CutPos, Shift, BarX, ScaleA, ScaleB, Ox1, Oy1: Single;
  RingR, FeatherSpan, MixStep, CutFrac: Single;
  RingIdx, StIdx, StW, StH, SY: Integer;
  AlphaB, DimAlpha: Byte;
  LRSt: TD3DLockedRect;
  StSurf: IDirect3DSurface9;
  HRSt: HResult;
  RowBytesSt: Integer;
begin
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.Device = nil) or (Tex0 = nil) or (W <= 0) or (H <= 0) then Exit;
  Dev := PState^.Device;
  T0 := IDirect3DTexture9(Tex0);
  if Tex1 <> nil then
    T1 := IDirect3DTexture9(Tex1)
  else
    T1 := T0;

  S := EnsureRange(ASmoothProg, 0.0, 1.0);
  FtbG := EnsureRange(AFtbGain, 0.0, 1.0);

  VP.X := 0; VP.Y := 0; VP.Width := W; VP.Height := H; VP.MinZ := 0.0; VP.MaxZ := 1.0;
  Dev.SetViewport(VP);
  Dev.SetRenderState(D3DRS_ZENABLE, 0);
  Dev.SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
  Dev.SetRenderState(D3DRS_LIGHTING, 0);
  Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
  Dev.SetFVF(D3DFVF_XYZRHW or D3DFVF_DIFFUSE or D3DFVF_TEX2);
  Dev.SetSamplerState(0, D3DSAMP_MAGFILTER, D3DTEXF_LINEAR);
  Dev.SetSamplerState(0, D3DSAMP_MINFILTER, D3DTEXF_LINEAR);
  Dev.SetSamplerState(0, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
  Dev.SetSamplerState(0, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
  Dev.SetSamplerState(1, D3DSAMP_MAGFILTER, D3DTEXF_LINEAR);
  Dev.SetSamplerState(1, D3DSAMP_MINFILTER, D3DTEXF_LINEAR);
  Dev.SetSamplerState(1, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
  Dev.SetSamplerState(1, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);

  if (not FUsePixelShader) or (PState^.PixelShader = nil) then
  begin
    { Fallback Fixed-Function sem Shader 2.0 }
    Dev.SetPixelShader(nil);
    Dev.SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_SELECTARG1);
    Dev.SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_TEXTURE);
    Dev.SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_SELECTARG1);
    Dev.SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_DIFFUSE);
    Dev.SetTextureStageState(1, D3DTSS_COLOROP, D3DTOP_DISABLE);
    Dev.SetTexture(1, nil);
    Dev.SetTexture(0, T0);
    SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
    Dev.DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, @Verts[0], SizeOf(TD3DSlideVertex));
    if (S > 0.001) and (T1 <> T0) then
    begin
      AlphaB := Byte(Round(255.0 * S));
      Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
      Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
      Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
      Dev.SetTexture(0, T1);
      SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, (DWORD(AlphaB) shl 24) or $00FFFFFF);
      Dev.DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, @Verts[0], SizeOf(TD3DSlideVertex));
    end;
    if FtbG < 0.999 then
    begin
      DimAlpha := Byte(Round(255.0 * (1.0 - FtbG)));
      DrawSolidQuad(0, 0, W, H, DWORD(DimAlpha) shl 24);
    end;
    Exit;
  end;

  if (S <= 0.0) or (AStyle = vtsCut) or (T1 = T0) then
  begin
    if (AStyle = vtsCut) and (S >= 0.5) and (T1 <> T0) then
    begin
      if FSlotProfile[1 - (FProgIdx and 1)].Position.Enabled then
        DrawSolidQuad(0, 0, W, H, $FF000000);
      Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
      SetupQuadComPerfilSlot(1 - (FProgIdx and 1), 0, 0, W, H, $FFFFFFFF);
      DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
    end
    else
    begin
      if FSlotProfile[FProgIdx and 1].Position.Enabled then
        DrawSolidQuad(0, 0, W, H, $FF000000);
      Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
      SetupQuadComPerfilSlot(FProgIdx and 1, 0, 0, W, H, $FFFFFFFF);
      DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
    end;
    Exit;
  end;

  case AStyle of
    vtsZoom:
      begin
        { Slide A faz zoom suave enquanto dissolve em Hardware para Slide B }
        Z0 := 1.0 + 0.28 * S;
        HalfSpan := 0.5 / Z0;
        SetupQuad(0, 0, W, H, 0.5 - HalfSpan, 0.5 - HalfSpan, 0.5 + HalfSpan, 0.5 + HalfSpan,
          0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T1, S, FtbG, 1.0);
      end;

    vtsSlideH:
      begin
        { Efeito Push / Empurrar estilo PowerPoint: A sai a esquerda, B entra da direita }
        Shift := W * S;
        SetupQuad(W - Shift, 0, (2 * W) - Shift, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
        if Shift < W then
        begin
          SetupQuad(-Shift, 0, W - Shift, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
        end;
      end;

    vtsWipeH:
      begin
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
        CutPos := W * S;
        if CutPos < W then
        begin
          SetupQuad(CutPos, 0, W, H, CutPos / W, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
        end;
      end;

    vtsWipeV:
      begin
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
        CutPos := H * S;
        if CutPos < H then
        begin
          SetupQuad(0, CutPos, W, H, 0, CutPos / H, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
        end;
      end;

    vtsStinger:
      begin
        if (FTransDuracaoMs > 0) and (G_VMixCfg.StingerCutMs > 0) then
          CutFrac := EnsureRange(G_VMixCfg.StingerCutMs / FTransDuracaoMs, 0.1, 0.9)
        else
          CutFrac := 0.5;
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        if S < CutFrac then
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0)
        else
          DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);

        if (FStingerScratch <> nil) and CopiarStingerFrameParaBitmap(S, StIdx, FStingerScratch) and
           (FStingerScratch.Width > 0) and (FStingerScratch.Height > 0) then
        begin
          StW := FStingerScratch.Width;
          StH := FStingerScratch.Height;
          if (PState^.TexStinger = nil) or (PState^.SysStingSurf = nil) or
             (PState^.StingerW <> StW) or (PState^.StingerH <> StH) then
          begin
            PState^.TexStinger := nil;
            PState^.SysStingSurf := nil;
            PState^.StingerW := StW;
            PState^.StingerH := StH;
            PState^.StingerLastIdx := -1;
            HRSt := Dev.CreateOffscreenPlainSurface(StW, StH, D3DFMT_A8R8G8B8,
              D3DPOOL_SYSTEMMEM, PState^.SysStingSurf, nil);
            if Succeeded(HRSt) then
              HRSt := Dev.CreateTexture(StW, StH, 1, 0, D3DFMT_A8R8G8B8,
                D3DPOOL_DEFAULT, PState^.TexStinger, nil);
            if Failed(HRSt) then
            begin
              PState^.TexStinger := nil;
              PState^.SysStingSurf := nil;
            end;
          end;

          if (PState^.TexStinger <> nil) and (PState^.SysStingSurf <> nil) then
          begin
            if PState^.StingerLastIdx <> StIdx then
            begin
              if Succeeded(PState^.SysStingSurf.LockRect(LRSt, nil, 0)) then
              try
                RowBytesSt := StW * 4;
                for SY := 0 to StH - 1 do
                  Move(FStingerScratch.ScanLine[SY]^,
                       PByte(Integer(LRSt.pBits) + SY * LRSt.Pitch)^, RowBytesSt);
              finally
                PState^.SysStingSurf.UnlockRect;
              end;
              if Succeeded(PState^.TexStinger.GetSurfaceLevel(0, StSurf)) and (StSurf <> nil) then
              begin
                Dev.UpdateSurface(PState^.SysStingSurf, nil, StSurf, nil);
                PState^.StingerLastIdx := StIdx;
              end;
            end;
            Dev.SetPixelShader(nil);
            Dev.SetTexture(1, nil);
            Dev.SetTexture(0, PState^.TexStinger);
            Dev.SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_SELECTARG1);
            Dev.SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_TEXTURE);
            Dev.SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_SELECTARG1);
            Dev.SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_TEXTURE);
            Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
            Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_ONE);
            Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
            SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
            Dev.DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, @Verts[0], SizeOf(TD3DSlideVertex));
            Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
          end;
        end
        else
        begin
          BarX := (W + 240.0) * S - 120.0;
          DrawSolidQuad(BarX - 90.0, 0, BarX + 90.0, H, $E010B981);
          DrawSolidQuad(BarX - 28.0, 0, BarX + 28.0, H, $F038BDF8);
        end;
      end;

    vtsVerticalSlide:
      begin
        Shift := H * S;
        SetupQuad(0, H - Shift, W, (2 * H) - Shift, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
        if Shift < H then
        begin
          SetupQuad(0, -Shift, W, H - Shift, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
        end;
      end;

    vtsWipeReverse:
      begin
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, 1.0);
        CutPos := W * (1.0 - S);
        if CutPos > 0.5 then
        begin
          SetupQuad(0, 0, CutPos, H, 0, 0, CutPos / W, 1, 0, 0, 1, 1, $FFFFFFFF);
          DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);
        end;
      end;

    vtsCrossZoom:
      begin
        Z0 := 1.0 + 0.45 * S;
        HalfSpan := 0.5 / Z0;
        SetupQuad(0, 0, W, H, 0.5 - HalfSpan, 0.5 - HalfSpan, 0.5 + HalfSpan, 0.5 + HalfSpan,
          0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        Z1 := 1.45 - 0.45 * S;
        HalfSpan1 := 0.5 / Z1;
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
        Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
        Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
        SetupQuad(0, 0, W, H, 0.5 - HalfSpan1, 0.5 - HalfSpan1, 0.5 + HalfSpan1, 0.5 + HalfSpan1,
          0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, S);
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
      end;

    vtsMerge:
      begin
        DrawSolidQuad(0, 0, W, H, $FF000000);
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
        ScaleA := 1.0 - 0.14 * S;
        Ox1 := (W - W * ScaleA) * 0.35;
        Oy1 := (H - H * ScaleA) * 0.5;
        SetupQuad(Ox1, Oy1, Ox1 + W * ScaleA, Oy1 + H * ScaleA, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        ScaleB := 0.70 + 0.30 * S;
        Ox1 := (W - W * ScaleB) * 0.5 + (W * 0.08 * (1.0 - S));
        Oy1 := (H - H * ScaleB) * 0.5;
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
        Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
        Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
        SetupQuad(Ox1, Oy1, Ox1 + W * ScaleB, Oy1 + H * ScaleB, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, S);
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
      end;

    vtsFly:
      begin
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        ScaleB := 0.12 + 0.88 * S;
        Ox1 := W * (1.0 - ScaleB);
        Oy1 := H * (1.0 - ScaleB);
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
        Dev.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
        Dev.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
        SetupQuad(Ox1, Oy1, Ox1 + W * ScaleB, Oy1 + H * ScaleB, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T1, T1, 0.0, FtbG, Min(1.0, S * 1.35));
        Dev.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
      end;

    vtsForma:
      begin
        { Transicao PowerPoint "Forma" (Caixa / BoxOut - <p:zoom/> ppEffectBoxOut = 3073):
          Ambos os slides permanecem em escala 1:1 fixa (fundo estatico sem deformar),
          revelando o Slide B a partir do centro para as bordas com borda suavizada (feather). }
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        FeatherSpan := 0.048;
        for RingIdx := 4 downto 0 do
        begin
          RingR := S * (1.0 + FeatherSpan) - (RingIdx - 2) * (FeatherSpan * 0.45);
          RingR := EnsureRange(RingR, 0.0, 1.0);
          if RingIdx = 0 then
            MixStep := 1.0
          else
            MixStep := 1.0 - (RingIdx * 0.20);
          DrawScreenAlignedQuadPS(
            W * (0.5 - RingR * 0.5), H * (0.5 - RingR * 0.5),
            W * (0.5 + RingR * 0.5), H * (0.5 + RingR * 0.5),
            MixStep, FtbG);
        end;
      end;

    vtsFormaCirculo:
      begin
        { Transicao PowerPoint "Forma: Circulo" (<p:circle/> ppEffectCircleOut = 3845):
          Mascara eliptica/circular expandindo do centro ate cobrir os 4 cantos (Sqrt(2)). }
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        FeatherSpan := 0.052;
        for RingIdx := 4 downto 0 do
        begin
          RingR := S * (1.0 + FeatherSpan) - (RingIdx - 2) * (FeatherSpan * 0.45);
          RingR := EnsureRange(RingR, 0.0, 1.05);
          if RingIdx = 0 then
            MixStep := 1.0
          else
            MixStep := 1.0 - (RingIdx * 0.20);
          DrawScreenAlignedFanPS(
            (W * 0.5 * 1.41421356) * RingR,
            (H * 0.5 * 1.41421356) * RingR,
            MixStep, FtbG, 64);
        end;
      end;

    vtsFormaLosango:
      begin
        { Transicao PowerPoint "Forma: Losango" (<p:diamond/> ppEffectDiamondOut = 3846):
          Mascara em losango expandindo do centro ate cobrir os 4 cantos (fator 2.0 nos eixos). }
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        FeatherSpan := 0.052;
        for RingIdx := 4 downto 0 do
        begin
          RingR := S * (1.0 + FeatherSpan) - (RingIdx - 2) * (FeatherSpan * 0.45);
          RingR := EnsureRange(RingR, 0.0, 1.05);
          if RingIdx = 0 then
            MixStep := 1.0
          else
            MixStep := 1.0 - (RingIdx * 0.20);
          DrawScreenAlignedFanPS(W * RingR, H * RingR, MixStep, FtbG, 4);
        end;
      end;

    vtsFormaCruz:
      begin
        { Transicao PowerPoint "Forma: Cruz" (<p:plus/> ppEffectPlusOut = 3851):
          Cruz central expandindo horizontal e verticalmente ate as bordas. }
        SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
        DrawTexturedPS(T0, T0, 0.0, FtbG, 1.0);

        FeatherSpan := 0.048;
        for RingIdx := 4 downto 0 do
        begin
          RingR := S * (1.0 + FeatherSpan) - (RingIdx - 2) * (FeatherSpan * 0.45);
          RingR := EnsureRange(RingR, 0.0, 1.0);
          if RingIdx = 0 then
            MixStep := 1.0
          else
            MixStep := 1.0 - (RingIdx * 0.20);
          DrawScreenAlignedQuadPS(0, H * (0.5 - RingR * 0.5), W, H * (0.5 + RingR * 0.5), MixStep, FtbG);
          DrawScreenAlignedQuadPS(W * (0.5 - RingR * 0.5), 0, W * (0.5 + RingR * 0.5), H, MixStep, FtbG);
        end;
      end;
  else
    begin
      { vtsFade: Crossfade Dual-Texture Shader de Passo Unico identico ao PowerPoint }
      SetupQuad(0, 0, W, H, 0, 0, 1, 1, 0, 0, 1, 1, $FFFFFFFF);
      DrawTexturedPS(T0, T1, S, FtbG, 1.0);
    end;
  end;
end;

function TSlideGpuStage.RenderizarFrameGpuEm(const TargetRT: Pointer;
  AStyle: TVMixTransitionStyle; ASmoothProg, AFtbGain: Double; W, H: Integer): Boolean;
var
  PState: PD3D9StageState;
  Dev: IDirect3DDevice9Ex;
  OrigRT, DstSurf: IDirect3DSurface9;
  HR: HResult;
  TexSrc0, TexSrc1: Pointer;
  PIdx, DIdx: Integer;
begin
  Result := False;
  PIdx := FProgIdx and 1;
  DIdx := 1 - PIdx;
  PState := PD3D9StageState(FGpu);
  if (PState = nil) or (PState^.Device = nil) or (PState^.Tex[PIdx] = nil) then Exit;
  Dev := PState^.Device;

  DstSurf := nil;
  OrigRT := nil;
  if TargetRT <> nil then
  begin
    if Failed(Dev.GetRenderTarget(0, OrigRT)) then Exit;
    if Failed(IDirect3DTexture9(TargetRT).GetSurfaceLevel(0, DstSurf)) then Exit;
    if Failed(Dev.SetRenderTarget(0, DstSurf)) then Exit;
  end;

  try
    HR := Dev.BeginScene;
    if Failed(HR) then Exit;
    try
      TexSrc0 := Pointer(PState^.Tex[PIdx]);
      if FHasSlot[DIdx] and (PState^.Tex[DIdx] <> nil) then
        TexSrc1 := Pointer(PState^.Tex[DIdx])
      else
        TexSrc1 := TexSrc0;
      DesenharCenaGpu(TexSrc0, TexSrc1, AStyle, ASmoothProg, AFtbGain, W, H);
    finally
      Dev.EndScene;
    end;
    Result := True;
  finally
    if OrigRT <> nil then
      Dev.SetRenderTarget(0, OrigRT);
  end;
end;

function TSlideGpuStage.CapturarInterpolacaoAtualParaProgLocked: Boolean;
var
  PState: PD3D9StageState;
  TmpTex: IDirect3DTexture9;
  TmpSw: Pointer;
  SmoothS: Double;
  PIdx, DIdx: Integer;
begin
  Result := False;
  PIdx := FProgIdx and 1;
  DIdx := 1 - PIdx;
  if not FHasSlot[PIdx] then Exit;
  SmoothS := CurvaEasePowerPoint(FTransLastFrac, FCfg.Curva);

  if FGpuAtivo then
  begin
    PState := PD3D9StageState(FGpu);
    if (PState <> nil) and (PState^.TexSnap <> nil) and
       RenderizarFrameGpuEm(Pointer(PState^.TexSnap), FTransStyle, SmoothS, 1.0, FBackW, FBackH) then
    begin
      TmpTex := PState^.Tex[PIdx];
      PState^.Tex[PIdx] := PState^.TexSnap;
      PState^.TexSnap := TmpTex;
      Result := True;
    end;
  end;

  { Tambem captura estado no espelho Software caso ocorra resize ou modo fallback }
  if (FSwBits[PIdx] <> nil) and (FSwBits[DIdx] <> nil) and (FSwBitsSnap <> nil) and (FSwW > 0) and (FSwH > 0) then
  begin
    DesenharCenaSoftware(FTransStyle, SmoothS, 1.0);
    Move(FSwBitsFront^, FSwBitsSnap^, FSwBufBytes);
    TmpSw := FSwBits[PIdx];
    FSwBits[PIdx] := FSwBitsSnap;
    FSwBitsSnap := TmpSw;
    Result := True;
  end;
end;

procedure TSlideGpuStage.DesenharCenaSoftware(AStyle: TVMixTransitionStyle;
  ASmoothProg, AFtbGain: Double);
var
  W, H, X, Y, I, TotalPx, WInt, InvInt, FtbInt, CutPos, Shift, BarX, SrcX, SrcY, Ox2, Oy2, Zw2, Zh2: Integer;
  S, ZoomA, Z1, ScaleB, HalfW, HalfH, DxNorm, DyNorm, DistShape, FeatherSw, ThrSw, CutFrac: Double;
  PA, PB, PDst: PCardinal;
  Ca, Cb, Rb, G, ChR, ChG, ChB: Cardinal;
  PByteA, PByteB, PByteDst: PByte;
  PIdx, DIdx, StIdx, StW, StH, SxSt, SySt, AlphaSt, InvAlphaSt: Integer;
  SwSrc, SwDst: Pointer;
  StRow, DstRowSt: PByteArray;
begin
  PIdx := FProgIdx and 1;
  DIdx := 1 - PIdx;
  SwSrc := FSwBits[PIdx];
  SwDst := FSwBits[DIdx];
  if (SwSrc = nil) or (FSwBitsFront = nil) or (FSwW <= 0) or (FSwH <= 0) then Exit;
  W := FSwW;
  H := FSwH;
  TotalPx := W * H;
  S := EnsureRange(ASmoothProg, 0.0, 1.0);
  FtbInt := Round(EnsureRange(AFtbGain, 0.0, 1.0) * 256.0);

  if (not FHasSlot[DIdx]) or (SwDst = nil) or (S <= 0.0) or (AStyle = vtsCut) then
  begin
    if (AStyle = vtsCut) and (S >= 0.5) and (SwDst <> nil) and FHasSlot[DIdx] then
      PA := PCardinal(SwDst)
    else
      PA := PCardinal(SwSrc);
    if FtbInt >= 256 then
      Move(PA^, FSwBitsFront^, FSwBufBytes)
    else
    begin
      PDst := PCardinal(FSwBitsFront);
      for I := 0 to TotalPx - 1 do
      begin
        Ca := PA^;
        Rb := (((Ca and $00FF00FF) * Cardinal(FtbInt)) shr 8) and $00FF00FF;
        G := (((Ca and $0000FF00) * Cardinal(FtbInt)) shr 8) and $0000FF00;
        PDst^ := Rb or G or $FF000000;
        Inc(PA);
        Inc(PDst);
      end;
    end;
    Exit;
  end;

  case AStyle of
    vtsSlideH:
      begin
        Shift := Round(W * S);
        for Y := 0 to H - 1 do
        begin
          PByteDst := PByte(Integer(FSwBitsFront) + Y * FSwStride);
          PByteA := PByte(Integer(SwSrc) + Y * FSwStride);
          PByteB := PByte(Integer(SwDst) + Y * FSwStride);
          if W - Shift > 0 then
            Move(PByte(Integer(PByteA) + Shift * 4)^, PByteDst^, (W - Shift) * 4);
          if Shift > 0 then
            Move(PByteB^, PByte(Integer(PByteDst) + (W - Shift) * 4)^, Shift * 4);
        end;
      end;

    vtsWipeH:
      begin
        CutPos := Round(W * S);
        for Y := 0 to H - 1 do
        begin
          PByteDst := PByte(Integer(FSwBitsFront) + Y * FSwStride);
          PByteA := PByte(Integer(SwSrc) + Y * FSwStride);
          PByteB := PByte(Integer(SwDst) + Y * FSwStride);
          if CutPos > 0 then
            Move(PByteB^, PByteDst^, CutPos * 4);
          if W - CutPos > 0 then
            Move(PByte(Integer(PByteA) + CutPos * 4)^, PByte(Integer(PByteDst) + CutPos * 4)^, (W - CutPos) * 4);
        end;
      end;

    vtsWipeV:
      begin
        CutPos := Round(H * S);
        if CutPos > 0 then
          Move(SwDst^, FSwBitsFront^, CutPos * FSwStride);
        if H - CutPos > 0 then
          Move(PByte(Integer(SwSrc) + CutPos * FSwStride)^,
               PByte(Integer(FSwBitsFront) + CutPos * FSwStride)^,
               (H - CutPos) * FSwStride);
      end;

    vtsStinger:
      begin
        if (FTransDuracaoMs > 0) and (G_VMixCfg.StingerCutMs > 0) then
          CutFrac := EnsureRange(G_VMixCfg.StingerCutMs / FTransDuracaoMs, 0.1, 0.9)
        else
          CutFrac := 0.5;
        if S < CutFrac then
          Move(SwSrc^, FSwBitsFront^, FSwBufBytes)
        else
          Move(SwDst^, FSwBitsFront^, FSwBufBytes);

        if (FStingerScratch <> nil) and CopiarStingerFrameParaBitmap(S, StIdx, FStingerScratch) and
           (FStingerScratch.Width > 0) and (FStingerScratch.Height > 0) then
        begin
          StW := FStingerScratch.Width;
          StH := FStingerScratch.Height;
          for Y := 0 to H - 1 do
          begin
            SySt := (Y * StH) div H;
            StRow := FStingerScratch.ScanLine[SySt];
            DstRowSt := PByteArray(Integer(FSwBitsFront) + Y * FSwStride);
            for X := 0 to W - 1 do
            begin
              SxSt := (X * StW) div W;
              AlphaSt := StRow[SxSt * 4 + 3];
              if AlphaSt = 0 then Continue;
              if AlphaSt = 255 then
              begin
                DstRowSt[X * 4 + 0] := StRow[SxSt * 4 + 0];
                DstRowSt[X * 4 + 1] := StRow[SxSt * 4 + 1];
                DstRowSt[X * 4 + 2] := StRow[SxSt * 4 + 2];
                DstRowSt[X * 4 + 3] := 255;
              end
              else
              begin
                InvAlphaSt := 255 - AlphaSt;
                DstRowSt[X * 4 + 0] := Min(255, StRow[SxSt * 4 + 0] + ((DstRowSt[X * 4 + 0] * InvAlphaSt) div 255));
                DstRowSt[X * 4 + 1] := Min(255, StRow[SxSt * 4 + 1] + ((DstRowSt[X * 4 + 1] * InvAlphaSt) div 255));
                DstRowSt[X * 4 + 2] := Min(255, StRow[SxSt * 4 + 2] + ((DstRowSt[X * 4 + 2] * InvAlphaSt) div 255));
                DstRowSt[X * 4 + 3] := 255;
              end;
            end;
          end;
        end
        else
        begin
          BarX := Round((W + 240) * S) - 120;
          for Y := 0 to H - 1 do
          begin
            PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
            for X := Max(0, BarX - 90) to Min(W - 1, BarX + 90) do
            begin
              if Abs(X - BarX) <= 28 then
                PCardinal(Integer(PDst) + X * 4)^ := $FF38BDF8
              else
                PCardinal(Integer(PDst) + X * 4)^ := $FF10B981;
            end;
          end;
        end;
      end;

    vtsZoom:
      begin
        ZoomA := 1.0 + 0.28 * S;
        WInt := Round(S * 256.0);
        InvInt := 256 - WInt;
        for Y := 0 to H - 1 do
        begin
          SrcY := EnsureRange(Round((H * 0.5) + ((Y - H * 0.5) / ZoomA)), 0, H - 1);
          PA := PCardinal(Integer(SwSrc) + SrcY * FSwStride);
          PB := PCardinal(Integer(SwDst) + Y * FSwStride);
          PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
          for X := 0 to W - 1 do
          begin
            SrcX := EnsureRange(Round((W * 0.5) + ((X - W * 0.5) / ZoomA)), 0, W - 1);
            Ca := PCardinal(Integer(PA) + SrcX * 4)^;
            Cb := PB^;
            Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
            G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $0000FF00;
            PDst^ := Rb or G or $FF000000;
            Inc(PB);
            Inc(PDst);
          end;
        end;
      end;

    vtsVerticalSlide:
      begin
        Shift := Round(H * S);
        for Y := 0 to H - 1 do
        begin
          PByteDst := PByte(Integer(FSwBitsFront) + Y * FSwStride);
          if Y < H - Shift then
          begin
            PByteA := PByte(Integer(SwSrc) + (Y + Shift) * FSwStride);
            Move(PByteA^, PByteDst^, FSwStride);
          end
          else
          begin
            PByteB := PByte(Integer(SwDst) + (Y - (H - Shift)) * FSwStride);
            Move(PByteB^, PByteDst^, FSwStride);
          end;
        end;
      end;

    vtsWipeReverse:
      begin
        CutPos := Round(W * (1.0 - S));
        for Y := 0 to H - 1 do
        begin
          PByteDst := PByte(Integer(FSwBitsFront) + Y * FSwStride);
          PByteA := PByte(Integer(SwSrc) + Y * FSwStride);
          PByteB := PByte(Integer(SwDst) + Y * FSwStride);
          if CutPos > 0 then
            Move(PByteA^, PByteDst^, CutPos * 4);
          if W - CutPos > 0 then
            Move(PByte(Integer(PByteB) + CutPos * 4)^, PByte(Integer(PByteDst) + CutPos * 4)^, (W - CutPos) * 4);
        end;
      end;

    vtsCrossZoom:
      begin
        ZoomA := 1.0 + 0.45 * S;
        Z1 := 1.45 - 0.45 * S;
        WInt := Round(S * 256.0);
        InvInt := 256 - WInt;
        for Y := 0 to H - 1 do
        begin
          SrcY := EnsureRange(Round((H * 0.5) + ((Y - H * 0.5) / ZoomA)), 0, H - 1);
          Oy2 := EnsureRange(Round((H * 0.5) + ((Y - H * 0.5) / Z1)), 0, H - 1);
          PA := PCardinal(Integer(SwSrc) + SrcY * FSwStride);
          PB := PCardinal(Integer(SwDst) + Oy2 * FSwStride);
          PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
          for X := 0 to W - 1 do
          begin
            SrcX := EnsureRange(Round((W * 0.5) + ((X - W * 0.5) / ZoomA)), 0, W - 1);
            Ox2 := EnsureRange(Round((W * 0.5) + ((X - W * 0.5) / Z1)), 0, W - 1);
            Ca := PCardinal(Integer(PA) + SrcX * 4)^;
            Cb := PCardinal(Integer(PB) + Ox2 * 4)^;
            Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
            G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $0000FF00;
            PDst^ := Rb or G or $FF000000;
            Inc(PDst);
          end;
        end;
      end;

    vtsMerge:
      begin
        ScaleB := 0.70 + 0.30 * S;
        Zw2 := Max(1, Round(W * ScaleB));
        Zh2 := Max(1, Round(H * ScaleB));
        Ox2 := Round((W - Zw2) * 0.5 + (W * 0.08 * (1.0 - S)));
        Oy2 := (H - Zh2) div 2;
        WInt := Round(S * 256.0);
        InvInt := 256 - WInt;
        for Y := 0 to H - 1 do
        begin
          PA := PCardinal(Integer(SwSrc) + Y * FSwStride);
          PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
          if (Y >= Oy2) and (Y < Oy2 + Zh2) then
          begin
            SrcY := EnsureRange(Round((Y - Oy2) / ScaleB), 0, H - 1);
            PB := PCardinal(Integer(SwDst) + SrcY * FSwStride);
          end
          else
            PB := nil;
          for X := 0 to W - 1 do
          begin
            Ca := PA^;
            if (PB <> nil) and (X >= Ox2) and (X < Ox2 + Zw2) then
            begin
              SrcX := EnsureRange(Round((X - Ox2) / ScaleB), 0, W - 1);
              Cb := PCardinal(Integer(PB) + SrcX * 4)^;
              Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
              G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $0000FF00;
              PDst^ := Rb or G or $FF000000;
            end
            else
              PDst^ := Ca;
            Inc(PA);
            Inc(PDst);
          end;
        end;
      end;

    vtsFly:
      begin
        Move(SwSrc^, FSwBitsFront^, FSwBufBytes);
        ScaleB := 0.12 + 0.88 * S;
        Zw2 := Max(1, Round(W * ScaleB));
        Zh2 := Max(1, Round(H * ScaleB));
        Ox2 := Round(W * (1.0 - ScaleB));
        Oy2 := Round(H * (1.0 - ScaleB));
        WInt := Round(EnsureRange(S * 1.35, 0.0, 1.0) * 256.0);
        InvInt := 256 - WInt;
        for Y := Max(0, Oy2) to Min(H - 1, Oy2 + Zh2 - 1) do
        begin
          SrcY := EnsureRange(Round((Y - Oy2) / ScaleB), 0, H - 1);
          PB := PCardinal(Integer(SwDst) + SrcY * FSwStride);
          PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
          for X := Max(0, Ox2) to Min(W - 1, Ox2 + Zw2 - 1) do
          begin
            SrcX := EnsureRange(Round((X - Ox2) / ScaleB), 0, W - 1);
            Ca := PCardinal(Integer(PDst) + X * 4)^;
            Cb := PCardinal(Integer(PB) + SrcX * 4)^;
            Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
            G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $0000FF00;
            PCardinal(Integer(PDst) + X * 4)^ := Rb or G or $FF000000;
          end;
        end;
      end;

    vtsForma, vtsFormaCirculo, vtsFormaLosango, vtsFormaCruz:
      begin
        HalfW := Max(1.0, W * 0.5);
        HalfH := Max(1.0, H * 0.5);
        FeatherSw := 0.048;
        ThrSw := S * (1.0 + FeatherSw * 2.0) - FeatherSw;
        for Y := 0 to H - 1 do
        begin
          DyNorm := Abs((Y + 0.5) - HalfH) / HalfH;
          PA := PCardinal(Integer(SwSrc) + Y * FSwStride);
          PB := PCardinal(Integer(SwDst) + Y * FSwStride);
          PDst := PCardinal(Integer(FSwBitsFront) + Y * FSwStride);
          for X := 0 to W - 1 do
          begin
            DxNorm := Abs((X + 0.5) - HalfW) / HalfW;
            case AStyle of
              vtsFormaCirculo:
                DistShape := Sqrt(DxNorm * DxNorm + DyNorm * DyNorm) * 0.70710678;
              vtsFormaLosango:
                DistShape := (DxNorm + DyNorm) * 0.5;
              vtsFormaCruz:
                DistShape := Min(DxNorm, DyNorm);
            else
              DistShape := Max(DxNorm, DyNorm);
            end;

            if DistShape <= ThrSw - FeatherSw then
              PDst^ := PB^ or $FF000000
            else if DistShape >= ThrSw + FeatherSw then
              PDst^ := PA^ or $FF000000
            else
            begin
              WInt := Round(((ThrSw + FeatherSw - DistShape) / (2.0 * FeatherSw)) * 256.0);
              WInt := EnsureRange(WInt, 0, 256);
              InvInt := 256 - WInt;
              Ca := PA^;
              Cb := PB^;
              Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
              G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $00FF00FF;
              PDst^ := Rb or G or $FF000000;
            end;
            Inc(PA);
            Inc(PB);
            Inc(PDst);
          end;
        end;
      end;
  else
    begin
      { Crossfade de alta velocidade (32bpp packed R&B / G) }
      WInt := Round(S * 256.0);
      InvInt := 256 - WInt;
      PA := PCardinal(SwSrc);
      PB := PCardinal(SwDst);
      PDst := PCardinal(FSwBitsFront);
      for I := 0 to TotalPx - 1 do
      begin
        Ca := PA^;
        Cb := PB^;
        Rb := (((Ca and $00FF00FF) * Cardinal(InvInt) + (Cb and $00FF00FF) * Cardinal(WInt)) shr 8) and $00FF00FF;
        G := (((Ca and $0000FF00) * Cardinal(InvInt) + (Cb and $0000FF00) * Cardinal(WInt)) shr 8) and $0000FF00;
        PDst^ := Rb or G or $FF000000;
        Inc(PA);
        Inc(PB);
        Inc(PDst);
      end;
    end;
  end;

  if FtbInt < 256 then
  begin
    PDst := PCardinal(FSwBitsFront);
    for I := 0 to TotalPx - 1 do
    begin
      Ca := PDst^;
      ChB := ((Ca and $FF) * Cardinal(FtbInt)) shr 8;
      ChG := (((Ca shr 8) and $FF) * Cardinal(FtbInt)) shr 8;
      ChR := (((Ca shr 16) and $FF) * Cardinal(FtbInt)) shr 8;
      PDst^ := $FF000000 or (ChR shl 16) or (ChG shl 8) or ChB;
      Inc(PDst);
    end;
  end;
end;

procedure TSlideGpuStage.RenderizarAtualLocked(PresentToWindow: Boolean);
var
  PState: PD3D9StageState;
  SmoothMix, FtbMix: Double;
  DC: HDC;
begin
  if not FHasSlot[FProgIdx and 1] then Exit;
  SmoothMix := CurvaEasePowerPoint(FLastDrawMix, FCfg.Curva);
  FtbMix := EnsureRange(FLastDrawFtb, 0.0, 1.0);

  if FGpuAtivo then
  begin
    PState := PD3D9StageState(FGpu);
    if (PState <> nil) and (PState^.Device <> nil) and
       RenderizarFrameGpuEm(nil, FLastDrawStyle, SmoothMix, FtbMix, FBackW, FBackH) then
    begin
      if PresentToWindow and HandleAllocated then
        PState^.Device.Present(nil, nil, 0, nil);
      Exit;
    end;
  end;

  DesenharCenaSoftware(FLastDrawStyle, SmoothMix, FtbMix);
  if PresentToWindow and HandleAllocated and (FSwMemDC <> 0) then
  begin
    DC := GetDC(Handle);
    if DC <> 0 then
    begin
      try
        BitBlt(DC, 0, 0, FSwW, FSwH, FSwMemDC, 0, 0, SRCCOPY);
      finally
        ReleaseDC(Handle, DC);
      end;
    end;
  end;
end;

procedure TSlideGpuStage.ConcluirAnimacoesExpiradasLocked(NowQPC: Int64; NowTick: Cardinal;
  out ANotifyOldSlot, ANotifyNewSlot: Integer);
var
  ElapsedMs, T: Double;
  OldIdx, NewIdx: Integer;
begin
  ANotifyOldSlot := -1;
  ANotifyNewSlot := -1;
  if FTransAtiva then
  begin
    if FQPFreq > 0 then
      ElapsedMs := (NowQPC - FTransStartQPC) * 1000.0 / FQPFreq
    else
      ElapsedMs := NowTick - FTransStartTick;

    if FTransDuracaoMs <= 0 then
      T := 1.0
    else
      T := EnsureRange(ElapsedMs / FTransDuracaoMs, 0.0, 1.0);

    FTransLastFrac := T;
    FLastDrawMix := T;
    FLastDrawStyle := FTransStyle;

    if T >= 1.0 then
    begin
      OldIdx := FProgIdx and 1;
      NewIdx := 1 - OldIdx;
      FTransAtiva := False;
      FTransLastFrac := 0.0;
      if FHasSlot[NewIdx] then
      begin
        FProgIdx := NewIdx;
        FHasSlot[OldIdx] := False;
        FStreamActive[OldIdx] := False;
        FStreamPull[OldIdx] := nil;
        ANotifyOldSlot := OldIdx;
        ANotifyNewSlot := NewIdx;
      end;
      FLastDrawMix := 0.0;
    end;
  end;

  if FFtbAnimAtiva then
  begin
    if FQPFreq > 0 then
      ElapsedMs := (NowQPC - FFtbStartQPC) * 1000.0 / FQPFreq
    else
      ElapsedMs := NowTick - FFtbStartTick;

    if FFtbDuracaoMs <= 0 then
      T := 1.0
    else
      T := EnsureRange(ElapsedMs / FFtbDuracaoMs, 0.0, 1.0);

    FFtbGain := FFtbGainStart + (FFtbGainTarget - FFtbGainStart) * CurvaEasePowerPoint(T, FCfg.Curva);
    FLastDrawFtb := FFtbGain;
    if T >= 1.0 then
    begin
      FFtbAnimAtiva := False;
      FFtbGain := FFtbGainTarget;
      FLastDrawFtb := FFtbGain;
    end;
  end;
end;

procedure TSlideGpuStage.SinalizarThreadRender;
begin
  if FWakeEvent <> 0 then
    SetEvent(FWakeEvent);
end;

procedure TSlideGpuStage.RenderLoopWorker(AThread: TThread);
var
  NowQPC, PrevFlushQPC, PostFlushQPC, RenderQ0, RenderQ1: Int64;
  NowTick: Cardinal;
  StillActive, NeedDraw, PulledAny, UpdatedSlot, DxgiUpd, PullRes: Boolean;
  FlushMs, IntervalTarget: Double;
  SleepMs, I, TargW, TargH, NotifyOld, NotifyNew: Integer;
  PullProcs: array[0..1] of TVideoPullFrameProc;
  Targets11: array[0..1] of IUnknown;
  IsActiveSlot: array[0..1] of Boolean;
  PState: PD3D9StageState;
  AvrtHandle: THandle;
  AvrtTaskIdx: DWORD;
  NotifyW: HWND;
  NotifyM: UINT;
  DxgiFlushCtx: ID3D11DeviceContext;
  UseMmcss: Boolean;
begin
  GarantirProcsCompositor;
  timeBeginPeriod(1);
  AvrtHandle := 0;
  try
    EnterCriticalSection(FCritSec);
    try
      UseMmcss := FCfg.UsarMMCSS;
    finally
      LeaveCriticalSection(FCritSec);
    end;
    if UseMmcss and Assigned(GAvSetMmThread) then
    begin
      AvrtTaskIdx := 0;
      AvrtHandle := GAvSetMmThread('Playback', AvrtTaskIdx);
      if (AvrtHandle <> 0) and Assigned(GAvSetMmPriority) then
        GAvSetMmPriority(AvrtHandle, AVRT_PRIORITY_HIGH);
    end;

    while (AThread <> nil) and (not TStageRenderThread(AThread).IsTerminated) do
    begin
      EnterCriticalSection(FCritSec);
      try
        PState := PD3D9StageState(FGpu);
        TargW := Max(1, Max(FBackW, FSwW));
        TargH := Max(1, Max(FBackH, FSwH));
        for I := 0 to 1 do
        begin
          IsActiveSlot[I] := FStreamActive[I] and Assigned(FStreamPull[I]);
          if IsActiveSlot[I] then
            PullProcs[I] := FStreamPull[I]
          else
            PullProcs[I] := nil;
          if IsActiveSlot[I] and (PState <> nil) and (PState^.StreamTex11[I] <> nil) and
             (not FSlotProfile[I].Color.Enabled) and
             (not FSlotProfile[I].Keying.ChromaActive) and
             (not FSlotProfile[I].Keying.LumaKeyActive) then
            Targets11[I] := PState^.StreamTex11[I]
          else
            Targets11[I] := nil;
        end;
        if (PState <> nil) and (PState^.Dev11Ctx <> nil) then
          DxgiFlushCtx := PState^.Dev11Ctx
        else
          DxgiFlushCtx := nil;
      finally
        LeaveCriticalSection(FCritSec);
      end;

      PulledAny := False;
      for I := 0 to 1 do
      begin
        if IsActiveSlot[I] and Assigned(PullProcs[I]) then
        begin
          DxgiUpd := False;
          UpdatedSlot := False;
          EnterCriticalSection(FStreamExecLock[I]);
          try
            if FStreamActive[I] and Assigned(FStreamPull[I]) then
              PullRes := PullProcs[I](I, Targets11[I], TargW, TargH, DxgiUpd)
            else
              PullRes := False;
          finally
            LeaveCriticalSection(FStreamExecLock[I]);
          end;

          if PullRes then
          begin
            if DxgiUpd then
            begin
              if DxgiFlushCtx <> nil then
                DxgiFlushCtx.Flush;
              EnterCriticalSection(FCritSec);
              try
                if FStreamActive[I] then
                  UpdatedSlot := CopiarStreamDxgiParaSlotTexLocked(I);
              finally
                LeaveCriticalSection(FCritSec);
              end;
              if UpdatedSlot then
                PulledAny := True;
            end
            else
              PulledAny := True;
          end;
        end;
      end;
      Targets11[0] := nil;
      Targets11[1] := nil;
      DxgiFlushCtx := nil;

      QueryPerformanceCounter(NowQPC);
      NowTick := GetTickCount;

      NotifyOld := -1;
      NotifyNew := -1;
      NotifyW := 0;
      NotifyM := 0;

      EnterCriticalSection(FCritSec);
      try
        if (not FTransAtiva) and (not FFtbAnimAtiva) and
           (not FStreamActive[0]) and (not FStreamActive[1]) and (not FForcePresent) then
        begin
          ResetEvent(FWakeEvent);
          StillActive := False;
        end
        else
        begin
          NeedDraw := FTransAtiva or FFtbAnimAtiva or PulledAny or FForcePresent;
          FForcePresent := False;
          ConcluirAnimacoesExpiradasLocked(NowQPC, NowTick, NotifyOld, NotifyNew);
          if NotifyOld >= 0 then
          begin
            NeedDraw := True;
            NotifyW := FNotifyHwnd;
            NotifyM := FNotifyMsg;
          end;
          if NeedDraw then
          begin
            QueryPerformanceCounter(RenderQ0);
            RenderizarAtualLocked(True);
            QueryPerformanceCounter(RenderQ1);
            if FQPFreq > 0 then
              FLastRenderMs := (RenderQ1 - RenderQ0) * 1000.0 / FQPFreq;
            Inc(FFpsCounter);
            if NowTick - FFpsWindowTick >= 1000 then
            begin
              FCurrentFps := FFpsCounter * 1000.0 / Max(1, Integer(NowTick - FFpsWindowTick));
              FFpsCounter := 0;
              FFpsWindowTick := NowTick;
            end;
          end;
          StillActive := FTransAtiva or FFtbAnimAtiva or FStreamActive[0] or FStreamActive[1] or FForcePresent;
          if not StillActive then
            ResetEvent(FWakeEvent);
        end;
      finally
        LeaveCriticalSection(FCritSec);
      end;

      if (NotifyOld >= 0) and (NotifyW <> 0) and (NotifyM <> 0) then
        PostMessage(NotifyW, NotifyM, WPARAM(NotifyOld), LPARAM(NotifyNew));

      if (not StillActive) or (AThread = nil) or TStageRenderThread(AThread).IsTerminated then Break;

      { Pacing VSync identico ao vMix / PowerPoint (DwmFlush) com fallback temporizado }
      if FCfg.UsarVSync and Assigned(GDwmFlush) then
      begin
        QueryPerformanceCounter(PrevFlushQPC);
        if Succeeded(GDwmFlush) then
        begin
          QueryPerformanceCounter(PostFlushQPC);
          if FQPFreq > 0 then
            FlushMs := (PostFlushQPC - PrevFlushQPC) * 1000.0 / FQPFreq
          else
            FlushMs := 16.0;
          if FlushMs < 2.0 then
          begin
            IntervalTarget := 1000.0 / Max(24, FCfg.FpsFallback);
            Sleep(Max(1, Round(IntervalTarget - FlushMs)));
          end;
        end
        else
        begin
          SleepMs := Max(1, Round(1000.0 / Max(24, FCfg.FpsFallback)));
          Sleep(SleepMs);
        end;
      end
      else
      begin
        SleepMs := Max(1, Round(1000.0 / Max(24, FCfg.FpsFallback)));
        Sleep(SleepMs);
      end;
    end;
  finally
    if (AvrtHandle <> 0) and Assigned(GAvRevertMmThread) then
      GAvRevertMmThread(AvrtHandle);
    timeEndPeriod(1);
  end;
end;

procedure TSlideGpuStage.AquecerMotor;
var
  W, H: Integer;
begin
  EnterCriticalSection(FCritSec);
  try
    W := ClientWidth;
    H := ClientHeight;
    if W <= 0 then W := Max(1, FMonitorRect.Right - FMonitorRect.Left);
    if H <= 0 then H := Max(1, FMonitorRect.Bottom - FMonitorRect.Top);
    if (W > 0) and (H > 0) then
      GarantirDispositivoGpu(W, H);
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.ExibirBitmapImediato(ABmp: TBitmap);
var
  W, H, PIdx, DIdx: Integer;
  PState: PD3D9StageState;
begin
  if ABmp = nil then Exit;
  if not HandleAllocated then HandleNeeded;

  EnterCriticalSection(FStreamExecLock[0]);
  try
    EnterCriticalSection(FStreamExecLock[1]);
    try
      EnterCriticalSection(FCritSec);
      try
        PIdx := FProgIdx and 1;
        DIdx := 1 - PIdx;
        FTransAtiva := False;
        FTransLastFrac := 0.0;
        FHasSlot[DIdx] := False;
        FStreamActive[PIdx] := False;
        FStreamPull[PIdx] := nil;
        FStreamActive[DIdx] := False;
        FStreamPull[DIdx] := nil;

        W := Max(1, ClientWidth);
        H := Max(1, ClientHeight);
        GarantirBuffersSw(W, H);
        GarantirDispositivoGpu(W, H);
        if not ConverterBitmapParaBgTopDown(ABmp, FSwBits[PIdx], W, H) then Exit;

        FHasSlot[PIdx] := True;
        if FGpuAtivo then
        begin
          PState := PD3D9StageState(FGpu);
          if PState <> nil then
            UploadSwParaTexturaGpu(FSwBits[PIdx], W, H, Pointer(PState^.Tex[PIdx]));
        end;

        FLastDrawMix := 0.0;
        FLastDrawStyle := vtsCut;
        FLastDrawFtb := FFtbGain;
        RenderizarAtualLocked(True);
        if (not FFtbAnimAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
          ResetEvent(FWakeEvent);
      finally
        LeaveCriticalSection(FCritSec);
      end;
    finally
      LeaveCriticalSection(FStreamExecLock[1]);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[0]);
  end;
end;

procedure TSlideGpuStage.CapturarCenaAtualComoOrigem;
var
  W, H, DIdx: Integer;
begin
  EnterCriticalSection(FCritSec);
  try
    W := Max(1, ClientWidth);
    H := Max(1, ClientHeight);
    GarantirBuffersSw(W, H);
    GarantirDispositivoGpu(W, H);
    if FTransAtiva then
    begin
      CapturarInterpolacaoAtualParaProgLocked;
      DIdx := 1 - (FProgIdx and 1);
      FTransAtiva := False;
      FTransLastFrac := 0.0;
      FHasSlot[DIdx] := False;
      FStreamActive[DIdx] := False;
      FStreamPull[DIdx] := nil;
      FLastDrawMix := 0.0;
    end;
    if (not FFtbAnimAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
      ResetEvent(FWakeEvent);
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.PrepararDestinoTransicao(ABmp: TBitmap);
var
  W, H, PIdx, DIdx: Integer;
  PState: PD3D9StageState;
begin
  if ABmp = nil then Exit;
  if not HandleAllocated then HandleNeeded;

  EnterCriticalSection(FCritSec);
  try
    W := Max(1, ClientWidth);
    H := Max(1, ClientHeight);
    GarantirBuffersSw(W, H);
    GarantirDispositivoGpu(W, H);
    PIdx := FProgIdx and 1;
    DIdx := 1 - PIdx;

    if not FHasSlot[PIdx] then
    begin
      FStreamActive[PIdx] := False;
      FStreamPull[PIdx] := nil;
      ConverterBitmapParaBgTopDown(ABmp, FSwBits[PIdx], W, H);
      FHasSlot[PIdx] := True;
      if FGpuAtivo then
      begin
        PState := PD3D9StageState(FGpu);
        if PState <> nil then
          UploadSwParaTexturaGpu(FSwBits[PIdx], W, H, Pointer(PState^.Tex[PIdx]));
      end;
      FHasSlot[DIdx] := False;
      Exit;
    end;

    FStreamActive[DIdx] := False;
    FStreamPull[DIdx] := nil;
    if ConverterBitmapParaBgTopDown(ABmp, FSwBits[DIdx], W, H) then
    begin
      FHasSlot[DIdx] := True;
      if FGpuAtivo then
      begin
        PState := PD3D9StageState(FGpu);
        if PState <> nil then
          UploadSwParaTexturaGpu(FSwBits[DIdx], W, H, Pointer(PState^.Tex[DIdx]));
      end;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.IniciarTransicaoPreparada(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
var
  PIdx, DIdx, DummyOld, DummyNew: Integer;
begin
  if (AStyle = vtsStinger) and (ADuracaoMs > 0) then
    GarantirStingerFrames(G_VMixCfg.StingerPath);
  DummyOld := -1;
  DummyNew := -1;
  EnterCriticalSection(FCritSec);
  try
    PIdx := FProgIdx and 1;
    DIdx := 1 - PIdx;
    if (not FHasSlot[PIdx]) or (not FHasSlot[DIdx]) or (AStyle = vtsCut) or (ADuracaoMs <= 0) then
    begin
      if FHasSlot[DIdx] then
      begin
        FTransAtiva := True;
        FTransStyle := vtsCut;
        FTransDuracaoMs := 0;
        ConcluirAnimacoesExpiradasLocked(0, 0, DummyOld, DummyNew);
      end
      else
      begin
        FLastDrawMix := 0.0;
        FLastDrawFtb := FFtbGain;
      end;
      RenderizarAtualLocked(True);
      if (FNotifyHwnd <> 0) and (FNotifyMsg <> 0) and (DummyOld >= 0) then
        PostMessage(FNotifyHwnd, FNotifyMsg, WPARAM(DummyOld), LPARAM(DummyNew));
      Exit;
    end;

    FTransStyle := AStyle;
    FTransDuracaoMs := ADuracaoMs;
    FTransLastFrac := 0.0;
    QueryPerformanceCounter(FTransStartQPC);
    FTransStartTick := GetTickCount;
    FTransAtiva := True;

    FLastDrawMix := 0.0;
    FLastDrawStyle := AStyle;
    FLastDrawFtb := FFtbGain;
    RenderizarAtualLocked(True);
    SinalizarThreadRender;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.TransicionarParaBitmap(ABmp: TBitmap; AStyle: TVMixTransitionStyle;
  ADuracaoMs: Integer);
var
  W, H, PIdx, DIdx: Integer;
  PState: PD3D9StageState;
begin
  if ABmp = nil then Exit;
  if not HandleAllocated then HandleNeeded;
  if (AStyle = vtsStinger) and (ADuracaoMs > 0) then
    GarantirStingerFrames(G_VMixCfg.StingerPath);

  EnterCriticalSection(FCritSec);
  try
    W := Max(1, ClientWidth);
    H := Max(1, ClientHeight);
    GarantirBuffersSw(W, H);
    GarantirDispositivoGpu(W, H);
    PIdx := FProgIdx and 1;
    DIdx := 1 - PIdx;

    if (not FHasSlot[PIdx]) or (AStyle = vtsCut) or (ADuracaoMs <= 0) then
    begin
      FTransAtiva := False;
      FTransLastFrac := 0.0;
      FHasSlot[DIdx] := False;
      FStreamActive[PIdx] := False;
      FStreamPull[PIdx] := nil;
      FStreamActive[DIdx] := False;
      FStreamPull[DIdx] := nil;
      if ConverterBitmapParaBgTopDown(ABmp, FSwBits[PIdx], W, H) then
      begin
        FHasSlot[PIdx] := True;
        if FGpuAtivo then
        begin
          PState := PD3D9StageState(FGpu);
          if PState <> nil then
            UploadSwParaTexturaGpu(FSwBits[PIdx], W, H, Pointer(PState^.Tex[PIdx]));
        end;
        FLastDrawMix := 0.0;
        FLastDrawStyle := vtsCut;
        FLastDrawFtb := FFtbGain;
        RenderizarAtualLocked(True);
      end;
      if (not FFtbAnimAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
        ResetEvent(FWakeEvent);
      Exit;
    end;

    if FTransAtiva then
    begin
      CapturarInterpolacaoAtualParaProgLocked;
      FStreamActive[PIdx] := False;
      FStreamPull[PIdx] := nil;
      FTransAtiva := False;
      FTransLastFrac := 0.0;
    end;

    FStreamActive[DIdx] := False;
    FStreamPull[DIdx] := nil;
    if not ConverterBitmapParaBgTopDown(ABmp, FSwBits[DIdx], W, H) then Exit;
    FHasSlot[DIdx] := True;
    if FGpuAtivo then
    begin
      PState := PD3D9StageState(FGpu);
      if PState <> nil then
        UploadSwParaTexturaGpu(FSwBits[DIdx], W, H, Pointer(PState^.Tex[DIdx]));
    end;

    FTransStyle := AStyle;
    FTransDuracaoMs := ADuracaoMs;
    FTransLastFrac := 0.0;
    QueryPerformanceCounter(FTransStartQPC);
    FTransStartTick := GetTickCount;
    FTransAtiva := True;

    FLastDrawMix := 0.0;
    FLastDrawStyle := AStyle;
    FLastDrawFtb := FFtbGain;
    RenderizarAtualLocked(True);
    SinalizarThreadRender;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.AplicarProgressoManual(APct0a100: Integer; AStyle: TVMixTransitionStyle);
var
  T: Double;
begin
  if AStyle = vtsStinger then
    GarantirStingerFrames(G_VMixCfg.StingerPath);
  T := EnsureRange(APct0a100 / 100.0, 0.0, 1.0);
  EnterCriticalSection(FCritSec);
  try
    FTransAtiva := False;
    FTransStyle := AStyle;
    FTransLastFrac := T;
    FLastDrawStyle := AStyle;
    FLastDrawMix := T;
    FLastDrawFtb := FFtbGain;
    RenderizarAtualLocked(True);
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);
var
  PIdx: Integer;
begin
  EnterCriticalSection(FCritSec);
  try
    PIdx := FProgIdx and 1;
    FFtbGainStart := FFtbGain;
    if AAtivar then FFtbGainTarget := 0.0 else FFtbGainTarget := 1.0;

    if ADuracaoMs <= 0 then
    begin
      FFtbAnimAtiva := False;
      FFtbGain := FFtbGainTarget;
      FLastDrawFtb := FFtbGain;
      if FHasSlot[PIdx] then
        RenderizarAtualLocked(True);
      if (not FTransAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
        ResetEvent(FWakeEvent);
      Exit;
    end;

    FFtbDuracaoMs := ADuracaoMs;
    QueryPerformanceCounter(FFtbStartQPC);
    FFtbStartTick := GetTickCount;
    FFtbAnimAtiva := True;
    FLastDrawFtb := FFtbGain;
    if FHasSlot[PIdx] then
      RenderizarAtualLocked(True);
    SinalizarThreadRender;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.CopiarCenaAtualParaBitmap(ADest: TBitmap): Boolean;
var
  Y, RowBytes, PIdx, CW, CH: Integer;
  SrcPtr, DstPtr: PByte;
  S, FtbM: Double;
  PState: PD3D9StageState;
  SnapSurf: IDirect3DSurface9;
  LR: TD3DLockedRect;
begin
  Result := False;
  if ADest = nil then Exit;

  EnterCriticalSection(FCritSec);
  try
    PIdx := FProgIdx and 1;
    if not FHasSlot[PIdx] then Exit;

    if FGpuAtivo then
    begin
      PState := PD3D9StageState(FGpu);
      if (PState <> nil) and (PState^.Device <> nil) and (PState^.TexSnap <> nil) and
         (PState^.SysSurf <> nil) and (FBackW > 0) and (FBackH > 0) then
      begin
        if FTransAtiva or (FLastDrawMix > 0.001) then
          S := CurvaEasePowerPoint(FLastDrawMix, FCfg.Curva)
        else
          S := 0.0;
        FtbM := EnsureRange(FLastDrawFtb, 0.0, 1.0);
        if RenderizarFrameGpuEm(Pointer(PState^.TexSnap), FLastDrawStyle, S, FtbM, FBackW, FBackH) and
           Succeeded(PState^.TexSnap.GetSurfaceLevel(0, SnapSurf)) and (SnapSurf <> nil) and
           Succeeded(PState^.Device.GetRenderTargetData(SnapSurf, PState^.SysSurf)) and
           Succeeded(PState^.SysSurf.LockRect(LR, nil, 0)) then
        begin
          try
            CW := FBackW;
            CH := FBackH;
            ADest.PixelFormat := pf32bit;
            ADest.Width := CW;
            ADest.Height := CH;
            RowBytes := CW * 4;
            for Y := 0 to CH - 1 do
            begin
              SrcPtr := PByte(Integer(LR.pBits) + Y * LR.Pitch);
              DstPtr := ADest.ScanLine[Y];
              Move(SrcPtr^, DstPtr^, RowBytes);
            end;
            Result := True;
            Exit;
          finally
            PState^.SysSurf.UnlockRect;
          end;
        end;
      end;
    end;

    if (FSwBits[PIdx] = nil) or (FSwW <= 0) or (FSwH <= 0) then Exit;
    if FTransAtiva or FFtbAnimAtiva or (FLastDrawMix > 0.001) or (FLastDrawFtb < 0.999) then
    begin
      S := CurvaEasePowerPoint(FLastDrawMix, FCfg.Curva);
      DesenharCenaSoftware(FLastDrawStyle, S, FLastDrawFtb);
      SrcPtr := PByte(FSwBitsFront);
    end
    else
      SrcPtr := PByte(FSwBits[PIdx]);

    ADest.PixelFormat := pf32bit;
    ADest.Width := FSwW;
    ADest.Height := FSwH;
    RowBytes := FSwW * 4;
    for Y := 0 to FSwH - 1 do
    begin
      DstPtr := ADest.ScanLine[Y];
      Move(PByte(Integer(SrcPtr) + Y * FSwStride)^, DstPtr^, RowBytes);
    end;
    Result := True;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.CopiarCenaReduzidaParaBitmap(ADest: TBitmap; MaxW, MaxH: Integer): Boolean;
const
  TH_W = 320;
  TH_H = 180;
var
  Y, RowBytes, PIdx, TW, TH: Integer;
  SrcPtr, DstPtr: PByte;
  S, FtbM: Double;
  PState: PD3D9StageState;
  ThumbSurf, SrcTexSurf: IDirect3DSurface9;
  LR: TD3DLockedRect;
  BMI: TBitmapInfo;
begin
  Result := False;
  if ADest = nil then Exit;
  TW := EnsureRange(MaxW, 64, 480);
  TH := EnsureRange(MaxH, 36, 270);

  EnterCriticalSection(FCritSec);
  try
    PIdx := FProgIdx and 1;
    if not FHasSlot[PIdx] then Exit;

    if FGpuAtivo then
    begin
      PState := PD3D9StageState(FGpu);
      if (PState <> nil) and (PState^.Device <> nil) and (FBackW > 0) and (FBackH > 0) then
      begin
        if PState^.ThumbRT = nil then
          PState^.Device.CreateTexture(TH_W, TH_H, 1, D3DUSAGE_RENDERTARGET, D3DFMT_X8R8G8B8,
            D3DPOOL_DEFAULT, PState^.ThumbRT, nil);
        if PState^.ThumbSys = nil then
          PState^.Device.CreateOffscreenPlainSurface(TH_W, TH_H, D3DFMT_X8R8G8B8, D3DPOOL_SYSTEMMEM,
            PState^.ThumbSys, nil);

        if (PState^.ThumbRT <> nil) and (PState^.ThumbSys <> nil) and
           Succeeded(PState^.ThumbRT.GetSurfaceLevel(0, ThumbSurf)) and (ThumbSurf <> nil) then
        begin
          if FTransAtiva or (FLastDrawMix > 0.001) or (FLastDrawFtb < 0.999) then
          begin
            S := CurvaEasePowerPoint(FLastDrawMix, FCfg.Curva);
            FtbM := EnsureRange(FLastDrawFtb, 0.0, 1.0);
            RenderizarFrameGpuEm(Pointer(PState^.ThumbRT), FLastDrawStyle, S, FtbM, TH_W, TH_H);
          end
          else if (PState^.Tex[PIdx] <> nil) and Succeeded(PState^.Tex[PIdx].GetSurfaceLevel(0, SrcTexSurf)) and
                  (SrcTexSurf <> nil) then
            PState^.Device.StretchRect(SrcTexSurf, nil, ThumbSurf, nil, D3DTEXF_LINEAR);

          if Succeeded(PState^.Device.GetRenderTargetData(ThumbSurf, PState^.ThumbSys)) and
             Succeeded(PState^.ThumbSys.LockRect(LR, nil, 0)) then
          try
            ADest.PixelFormat := pf32bit;
            ADest.Width := TH_W;
            ADest.Height := TH_H;
            RowBytes := TH_W * 4;
            for Y := 0 to TH_H - 1 do
            begin
              SrcPtr := PByte(Integer(LR.pBits) + Y * LR.Pitch);
              DstPtr := ADest.ScanLine[Y];
              Move(SrcPtr^, DstPtr^, RowBytes);
            end;
            Result := True;
            Exit;
          finally
            PState^.ThumbSys.UnlockRect;
          end;
        end;
      end;
    end;

    if (FSwBits[PIdx] = nil) or (FSwW <= 0) or (FSwH <= 0) then Exit;
    if FTransAtiva or FFtbAnimAtiva or (FLastDrawMix > 0.001) or (FLastDrawFtb < 0.999) then
    begin
      S := CurvaEasePowerPoint(FLastDrawMix, FCfg.Curva);
      DesenharCenaSoftware(FLastDrawStyle, S, FLastDrawFtb);
      SrcPtr := PByte(FSwBitsFront);
    end
    else
      SrcPtr := PByte(FSwBits[PIdx]);

    ADest.PixelFormat := pf32bit;
    ADest.Width := TW;
    ADest.Height := TH;
    FillChar(BMI, SizeOf(BMI), 0);
    BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
    BMI.bmiHeader.biWidth := FSwW;
    BMI.bmiHeader.biHeight := -FSwH;
    BMI.bmiHeader.biPlanes := 1;
    BMI.bmiHeader.biBitCount := 32;
    BMI.bmiHeader.biCompression := BI_RGB;
    SetStretchBltMode(ADest.Canvas.Handle, HALFTONE);
    StretchDIBits(ADest.Canvas.Handle, 0, 0, TW, TH, 0, 0, FSwW, FSwH,
      SrcPtr, BMI, DIB_RGB_COLORS, SRCCOPY);
    Result := True;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.PararTransicoes(ALimparImagens: Boolean);
begin
  EnterCriticalSection(FStreamExecLock[0]);
  try
    EnterCriticalSection(FStreamExecLock[1]);
    try
      EnterCriticalSection(FCritSec);
      try
        FTransAtiva := False;
        FFtbAnimAtiva := False;
        FForcePresent := False;
        FTransLastFrac := 0.0;
        FFtbGain := 1.0;
        FFtbGainStart := 1.0;
        FFtbGainTarget := 1.0;
        FLastDrawMix := 0.0;
        FLastDrawFtb := 1.0;
        if ALimparImagens then
        begin
          FStreamActive[0] := False;
          FStreamActive[1] := False;
          FStreamPull[0] := nil;
          FStreamPull[1] := nil;
          FHasSlot[0] := False;
          FHasSlot[1] := False;
          FProgIdx := 0;
        end;
        if ALimparImagens or ((not FStreamActive[0]) and (not FStreamActive[1])) then
          ResetEvent(FWakeEvent);
      finally
        LeaveCriticalSection(FCritSec);
      end;
    finally
      LeaveCriticalSection(FStreamExecLock[1]);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[0]);
  end;
end;

function TSlideGpuStage.EstaAnimando: Boolean;
begin
  EnterCriticalSection(FCritSec);
  try
    Result := FTransAtiva or FFtbAnimAtiva;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.MotorAtivoNome: string;
begin
  if FGpuAtivo then
  begin
    if FDxgiAtivo then
    begin
      if FUsePixelShader then
        Result := 'Direct3D 9Ex PS2.0 + DXGI Zero-Copy + DwmFlush'
      else
        Result := 'Direct3D 9Ex FF + DXGI Zero-Copy';
    end
    else if FUsePixelShader then
      Result := 'Direct3D 9Ex PS2.0 + DwmFlush'
    else
      Result := 'Direct3D 9Ex Fixed-Function';
  end
  else
    Result := 'Software 32bpp DIB + DwmFlush';
end;

function TSlideGpuStage.ObterDxgiDeviceManager: IUnknown;
var
  PState: PD3D9StageState;
  W, H: Integer;
begin
  Result := nil;
  EnterCriticalSection(FCritSec);
  try
    W := ClientWidth;
    H := ClientHeight;
    if W <= 0 then W := Max(1, FMonitorRect.Right - FMonitorRect.Left);
    if H <= 0 then H := Max(1, FMonitorRect.Bottom - FMonitorRect.Top);
    if (W > 0) and (H > 0) then
      GarantirDispositivoGpu(W, H);
    PState := PD3D9StageState(FGpu);
    if (PState <> nil) and FDxgiAtivo and (PState^.DxgiMgr <> nil) then
      Result := PState^.DxgiMgr;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.ObterStreamTarget11(ASlotIdx: Integer; out AW, AH: Integer): IUnknown;
var
  PState: PD3D9StageState;
  SIdx: Integer;
begin
  Result := nil;
  AW := 0;
  AH := 0;
  SIdx := ASlotIdx and 1;
  EnterCriticalSection(FCritSec);
  try
    PState := PD3D9StageState(FGpu);
    if (PState <> nil) and FDxgiAtivo and (PState^.StreamTex11[SIdx] <> nil) then
    begin
      Result := PState^.StreamTex11[SIdx];
      AW := FBackW;
      AH := FBackH;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.FlushD3D11Stream;
var
  PState: PD3D9StageState;
  Ctx: ID3D11DeviceContext;
begin
  Ctx := nil;
  EnterCriticalSection(FCritSec);
  try
    PState := PD3D9StageState(FGpu);
    if (PState <> nil) and (PState^.Dev11Ctx <> nil) then
      Ctx := PState^.Dev11Ctx;
  finally
    LeaveCriticalSection(FCritSec);
  end;
  if Ctx <> nil then
    Ctx.Flush;
end;

procedure TSlideGpuStage.VincularStreamSlot(ASlotIdx: Integer;
  APullProc: TVideoPullFrameProc; ADrawOnce: Boolean);
var
  SIdx, W, H: Integer;
begin
  SIdx := ASlotIdx and 1;
  if not HandleAllocated then HandleNeeded;
  EnterCriticalSection(FStreamExecLock[SIdx]);
  try
    EnterCriticalSection(FCritSec);
    try
      W := ClientWidth;
      H := ClientHeight;
      if W <= 0 then W := Max(1, FMonitorRect.Right - FMonitorRect.Left);
      if H <= 0 then H := Max(1, FMonitorRect.Bottom - FMonitorRect.Top);
      GarantirBuffersSw(Max(1, W), Max(1, H));
      GarantirDispositivoGpu(Max(1, W), Max(1, H));

      FStreamPull[SIdx] := APullProc;
      FStreamActive[SIdx] := Assigned(APullProc);
      if ADrawOnce and (SIdx = (FProgIdx and 1)) then
        FForcePresent := True;
      if FStreamActive[SIdx] or FTransAtiva or FFtbAnimAtiva then
        SinalizarThreadRender;
    finally
      LeaveCriticalSection(FCritSec);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[SIdx]);
  end;
end;

procedure TSlideGpuStage.DesvincularStreamSlot(ASlotIdx: Integer);
var
  SIdx: Integer;
begin
  SIdx := ASlotIdx and 1;
  EnterCriticalSection(FStreamExecLock[SIdx]);
  try
    EnterCriticalSection(FCritSec);
    try
      FStreamActive[SIdx] := False;
      FStreamPull[SIdx] := nil;
    finally
      LeaveCriticalSection(FCritSec);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[SIdx]);
  end;
end;

procedure TSlideGpuStage.ConfigurarPerfilSlot(ASlotIdx: Integer; const AProfile: TInputProProfile);
var
  SIdx: Integer;
begin
  SIdx := ASlotIdx and 1;
  EnterCriticalSection(FCritSec);
  try
    FSlotProfile[SIdx] := AProfile;
    if FHasSlot[SIdx] then
    begin
      if (not FStreamActive[0]) and (not FStreamActive[1]) and (not FTransAtiva) then
        RenderizarAtualLocked(True)
      else
      begin
        FForcePresent := True;
        SinalizarThreadRender;
      end;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.AtualizarFrameStreamBGRA(ASlotIdx: Integer; Bits: Pointer;
  Stride, SrcW, SrcH: Integer; TopDown: Boolean);
var
  SIdx, W, H: Integer;
  PState: PD3D9StageState;
begin
  if (Bits = nil) or (SrcW <= 0) or (SrcH <= 0) then Exit;
  SIdx := ASlotIdx and 1;
  EnterCriticalSection(FCritSec);
  try
    { Evita consultar ClientWidth/ClientHeight VCL na thread de renderizacao }
    W := FBackW;
    H := FBackH;
    if W <= 0 then W := FSwW;
    if H <= 0 then H := FSwH;
    if W <= 0 then W := Max(1, FMonitorRect.Right - FMonitorRect.Left);
    if H <= 0 then H := Max(1, FMonitorRect.Bottom - FMonitorRect.Top);
    if (W <= 0) or (H <= 0) then Exit;
    if not GarantirBuffersSw(W, H) then Exit;

    if ConverterRawBgraParaBgTopDown(Bits, Stride, SrcW, SrcH, TopDown, FSwBits[SIdx], W, H) then
    begin
      if FSlotProfile[SIdx].Color.Enabled or FSlotProfile[SIdx].Keying.ChromaActive or
         FSlotProfile[SIdx].Keying.LumaKeyActive then
        AplicarProcessamentoBufferBGRA(FSwBits[SIdx], W, H, FSlotProfile[SIdx].Color, FSlotProfile[SIdx].Keying);
      FHasSlot[SIdx] := True;
      if FGpuAtivo then
      begin
        PState := PD3D9StageState(FGpu);
        if (PState <> nil) and (PState^.Tex[SIdx] <> nil) then
          UploadSwParaTexturaGpu(FSwBits[SIdx], W, H, Pointer(PState^.Tex[SIdx]));
      end;
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.NotificarFrameSlotPronto(ASlotIdx: Integer; AGpuDxgi: Boolean);
var
  SIdx: Integer;
begin
  SIdx := ASlotIdx and 1;
  if AGpuDxgi then
    FlushD3D11Stream;
  EnterCriticalSection(FCritSec);
  try
    if AGpuDxgi then
      CopiarStreamDxgiParaSlotTexLocked(SIdx)
    else
      FHasSlot[SIdx] := True;
    if (SIdx = (FProgIdx and 1)) and (not FTransAtiva) then
    begin
      FLastDrawMix := 0.0;
      RenderizarAtualLocked(True);
    end;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

procedure TSlideGpuStage.IniciarTransicaoParaSlot(ADestSlot: Integer;
  AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
var
  PIdx, DIdx, DummyOld, DummyNew: Integer;
begin
  DummyOld := -1;
  DummyNew := -1;
  EnterCriticalSection(FCritSec);
  try
    PIdx := FProgIdx and 1;
    DIdx := ADestSlot and 1;
    if DIdx = PIdx then Exit;

    if (not FHasSlot[PIdx]) or (AStyle = vtsCut) or (ADuracaoMs <= 0) then
    begin
      if FHasSlot[DIdx] then
      begin
        FTransAtiva := True;
        FTransStyle := vtsCut;
        FTransDuracaoMs := 0;
        ConcluirAnimacoesExpiradasLocked(0, 0, DummyOld, DummyNew);
      end
      else
      begin
        FLastDrawMix := 0.0;
        FLastDrawFtb := FFtbGain;
      end;
      RenderizarAtualLocked(True);
      if (FNotifyHwnd <> 0) and (FNotifyMsg <> 0) and (DummyOld >= 0) then
        PostMessage(FNotifyHwnd, FNotifyMsg, WPARAM(DummyOld), LPARAM(DummyNew));
      Exit;
    end;

    if not FHasSlot[DIdx] then Exit;
    FTransStyle := AStyle;
    FTransDuracaoMs := ADuracaoMs;
    FTransLastFrac := 0.0;
    QueryPerformanceCounter(FTransStartQPC);
    FTransStartTick := GetTickCount;
    FTransAtiva := True;

    FLastDrawMix := 0.0;
    FLastDrawStyle := AStyle;
    FLastDrawFtb := FFtbGain;
    RenderizarAtualLocked(True);
    SinalizarThreadRender;
  finally
    LeaveCriticalSection(FCritSec);
  end;
end;

function TSlideGpuStage.ConfirmarPromocaoSlot: Integer;
var
  OldIdx, NewIdx: Integer;
begin
  Result := -1;
  EnterCriticalSection(FStreamExecLock[0]);
  try
    EnterCriticalSection(FStreamExecLock[1]);
    try
      EnterCriticalSection(FCritSec);
      try
        OldIdx := FProgIdx and 1;
        NewIdx := 1 - OldIdx;
        FTransAtiva := False;
        FTransLastFrac := 0.0;
        if FHasSlot[NewIdx] then
        begin
          FProgIdx := NewIdx;
          FHasSlot[OldIdx] := False;
          FStreamActive[OldIdx] := False;
          FStreamPull[OldIdx] := nil;
          FLastDrawMix := 0.0;
          FLastDrawStyle := vtsCut;
          RenderizarAtualLocked(True);
          Result := OldIdx;
        end
        else
        begin
          FLastDrawMix := 0.0;
          RenderizarAtualLocked(True);
        end;
        if (not FFtbAnimAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
          ResetEvent(FWakeEvent);
      finally
        LeaveCriticalSection(FCritSec);
      end;
    finally
      LeaveCriticalSection(FStreamExecLock[1]);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[0]);
  end;
end;

function TSlideGpuStage.CancelarSlotDestino: Integer;
var
  DIdx: Integer;
begin
  EnterCriticalSection(FStreamExecLock[0]);
  try
    EnterCriticalSection(FStreamExecLock[1]);
    try
      EnterCriticalSection(FCritSec);
      try
        DIdx := 1 - (FProgIdx and 1);
        FTransAtiva := False;
        FTransLastFrac := 0.0;
        FHasSlot[DIdx] := False;
        FStreamActive[DIdx] := False;
        FStreamPull[DIdx] := nil;
        FLastDrawMix := 0.0;
        FLastDrawStyle := vtsCut;
        if FHasSlot[FProgIdx and 1] then
          RenderizarAtualLocked(True);
        if (not FFtbAnimAtiva) and (not FStreamActive[0]) and (not FStreamActive[1]) then
          ResetEvent(FWakeEvent);
        Result := DIdx;
      finally
        LeaveCriticalSection(FCritSec);
      end;
    finally
      LeaveCriticalSection(FStreamExecLock[1]);
    end;
  finally
    LeaveCriticalSection(FStreamExecLock[0]);
  end;
end;

function CapturarRegiao(const R: TRect): TBitmap;
var
  DC: HDC;
  W, H: Integer;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if W < 1 then W := 1;
  if H < 1 then H := 1;

  Result := TBitmap.Create;
  Result.PixelFormat := pf32bit;
  Result.Width := W;
  Result.Height := H;
  DC := GetDC(0);
  if DC <> 0 then
  begin
    try
      BitBlt(Result.Canvas.Handle, 0, 0, W, H, DC,
        R.Left, R.Top, SRCCOPY or $40000000);
    finally
      ReleaseDC(0, DC);
    end;
  end;
end;

function CapturarJanela(AHwnd: HWND): TBitmap;
var
  R: TRect;
begin
  if (AHwnd <> 0) and IsWindow(AHwnd) and GetWindowRect(AHwnd, R) then
    Result := CapturarRegiao(R)
  else
  begin
    Result := TBitmap.Create;
    Result.PixelFormat := pf32bit;
    Result.Width := 16;
    Result.Height := 16;
    Result.Canvas.Brush.Color := clBlack;
    Result.Canvas.FillRect(Rect(0, 0, 16, 16));
  end;
end;

{ TOverlayPreto }

const
  COverlayULWAlpha  = $00000002;
  COverlayAcSrcOver = $00;

constructor TOverlayPreto.CriarOverlay(ADonoHandle: HWND);
var
  HUser: HMODULE;
begin
  FDono := ADonoHandle;
  FOffsetX := 0;
  FOffsetY := 0;
  FZoomScale := 1.0;
  FStingerPct := 0;
  FSurfaceReady := False;
  FSurfaceRect := Rect(0, 0, 0, 0);
  FLastAlpha := 0;
  FStageBmp := TBitmap.Create;
  FStageBmp.PixelFormat := pf32bit;
  FUpdateLayeredWnd := nil;
  HUser := GetModuleHandle('user32.dll');
  if HUser <> 0 then
    @FUpdateLayeredWnd := GetProcAddress(HUser, 'UpdateLayeredWindow');
  FUseULW := Assigned(FUpdateLayeredWnd);

  CreateNew(nil);
  BorderStyle := bsNone;
  Color := clBlack;
  Visible := False;
end;

destructor TOverlayPreto.Destroy;
begin
  FSnapshot.Free;
  FStageBmp.Free;
  inherited Destroy;
end;

procedure TOverlayPreto.DefinirSnapshot(ABitmap: TBitmap);
begin
  if FSnapshot <> ABitmap then
  begin
    FSnapshot.Free;
    FSnapshot := ABitmap;
  end;
  FOffsetX := 0;
  FOffsetY := 0;
  FZoomScale := 1.0;
  FStingerPct := 0;
  FSurfaceReady := False;
  FSurfaceRect := Rect(0, 0, 0, 0);
  if (not FUseULW) and HandleAllocated then
    Invalidate;
end;

procedure TOverlayPreto.LimparSnapshot;
begin
  FreeAndNil(FSnapshot);
  FOffsetX := 0;
  FOffsetY := 0;
  FZoomScale := 1.0;
  FStingerPct := 0;
  FSurfaceReady := False;
  FSurfaceRect := Rect(0, 0, 0, 0);
  if (not FUseULW) and HandleAllocated then
    Invalidate;
end;

procedure TOverlayPreto.PrepararStageBase(W, H: Integer);
begin
  if (W <= 0) or (H <= 0) then Exit;
  if FStageBmp.PixelFormat <> pf32bit then
    FStageBmp.PixelFormat := pf32bit;
  if (FStageBmp.Width <> W) or (FStageBmp.Height <> H) then
  begin
    FStageBmp.Width := W;
    FStageBmp.Height := H;
  end;

  if (FSnapshot <> nil) and (FSnapshot.Width > 0) and (FSnapshot.Height > 0) then
  begin
    if (FSnapshot.Width = W) and (FSnapshot.Height = H) then
      BitBlt(FStageBmp.Canvas.Handle, 0, 0, W, H, FSnapshot.Canvas.Handle, 0, 0, SRCCOPY)
    else
    begin
      FStageBmp.Canvas.Brush.Color := clBlack;
      FStageBmp.Canvas.FillRect(Rect(0, 0, W, H));
      SetStretchBltMode(FStageBmp.Canvas.Handle, HALFTONE);
      FStageBmp.Canvas.StretchDraw(Rect(0, 0, W, H), FSnapshot);
    end;
  end
  else
  begin
    FStageBmp.Canvas.Brush.Color := clBlack;
    FStageBmp.Canvas.FillRect(Rect(0, 0, W, H));
  end;
end;

procedure TOverlayPreto.AtualizarSuperficieLayered(const ADstRect: TRect;
  ASrcX, ASrcY: Integer; Alpha: Byte; AForcarBitmap, ATrazParaTopo: Boolean);
var
  W, H: Integer;
  MesmaPos: Boolean;
  PtDst, PtSrc: TPoint;
  Sz: TSize;
  BF: TOverlayBlendFunc;
  Ok: Boolean;
begin
  W := ADstRect.Right - ADstRect.Left;
  H := ADstRect.Bottom - ADstRect.Top;

  if (Alpha = 0) or (W <= 0) or (H <= 0) then
  begin
    if HandleAllocated then
    begin
      SetWindowRgn(Handle, 0, False);
      if IsWindowVisible(Handle) then
        ShowWindow(Handle, SW_HIDE);
    end;
    FSurfaceReady := False;
    FLastAlpha := 0;
    Exit;
  end;

  if not HandleAllocated then
    HandleNeeded;

  if FUseULW then
  begin
    MesmaPos := (FSurfaceRect.Left = ADstRect.Left) and (FSurfaceRect.Top = ADstRect.Top) and
                (FSurfaceRect.Right = ADstRect.Right) and (FSurfaceRect.Bottom = ADstRect.Bottom);

    if (not AForcarBitmap) and FSurfaceReady and MesmaPos and
       (ASrcX = 0) and (ASrcY = 0) and IsWindowVisible(Handle) then
    begin
      if Alpha <> FLastAlpha then
      begin
        BF.BlendOp := COverlayAcSrcOver;
        BF.BlendFlags := 0;
        BF.SourceConstantAlpha := Alpha;
        BF.AlphaFormat := 0;
        FUpdateLayeredWnd(Handle, 0, nil, nil, 0, nil, 0, @BF, COverlayULWAlpha);
        FLastAlpha := Alpha;
      end;
      if ATrazParaTopo then
        GarantirNoTopo;
      Exit;
    end;

    if (FStageBmp.Width < ASrcX + W) or (FStageBmp.Height < ASrcY + H) then
      PrepararStageBase(ASrcX + W, ASrcY + H);

    PtDst := Point(ADstRect.Left, ADstRect.Top);
    PtSrc := Point(ASrcX, ASrcY);
    Sz.cx := W;
    Sz.cy := H;
    BF.BlendOp := COverlayAcSrcOver;
    BF.BlendFlags := 0;
    BF.SourceConstantAlpha := Alpha;
    BF.AlphaFormat := 0;

    { Comita os pixels + alpha ANTES de tornar a janela visivel: zero frame preto/piscada }
    Ok := FUpdateLayeredWnd(Handle, 0, @PtDst, @Sz,
      FStageBmp.Canvas.Handle, @PtSrc, 0, @BF, COverlayULWAlpha);
    if Ok then
    begin
      FSurfaceReady := True;
      FSurfaceRect := ADstRect;
      FLastAlpha := Alpha;
      if (not IsWindowVisible(Handle)) or ATrazParaTopo then
        SetWindowPos(Handle, HWND_TOP, ADstRect.Left, ADstRect.Top, W, H,
          SWP_NOACTIVATE or SWP_SHOWWINDOW or SWP_NOMOVE or SWP_NOSIZE);
      Exit;
    end;
    FUseULW := False;
  end;

  { Fallback LWA_ALPHA caso UpdateLayeredWindow nao esteja disponivel }
  FOffsetX := ASrcX;
  FOffsetY := ASrcY;
  SetLayeredWindowAttributes(Handle, 0, Alpha, LWA_ALPHA);
  FLastAlpha := Alpha;
  if not IsWindowVisible(Handle) then
  begin
    SetWindowPos(Handle, HWND_TOP, ADstRect.Left, ADstRect.Top, W, H, SWP_NOACTIVATE);
    if (FSnapshot <> nil) or AForcarBitmap then
      RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
    ShowWindow(Handle, SW_SHOWNA);
  end
  else
  begin
    if (not EqualRect(FSurfaceRect, ADstRect)) or ATrazParaTopo then
      SetWindowPos(Handle, HWND_TOP, ADstRect.Left, ADstRect.Top, W, H,
        SWP_NOACTIVATE or SWP_SHOWWINDOW);
    if AForcarBitmap then
      RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
  end;
  FSurfaceRect := ADstRect;
end;

procedure CopiarCanvasStingerParaOverlay(ACanvas: TCanvas; W, H: Integer; const Frac: Double);
var
  StBmp: TBitmap;
  StIdx: Integer;
  MemDC: HDC;
  OldObj: HGDIOBJ;
  BF: TBlendFunction;
begin
  if (ACanvas = nil) or (W <= 0) or (H <= 0) then Exit;
  if GarantirStingerFrames(G_VMixCfg.StingerPath) <= 0 then
  begin
    StIdx := Round((W + 240) * EnsureRange(Frac, 0.0, 1.0)) - 120;
    ACanvas.Brush.Color := RGB(16, 185, 129);
    ACanvas.FillRect(Rect(StIdx - 90, 0, StIdx + 90, H));
    ACanvas.Brush.Color := RGB(56, 189, 248);
    ACanvas.FillRect(Rect(StIdx - 28, 0, StIdx + 28, H));
    Exit;
  end;
  StBmp := TBitmap.Create;
  try
    StBmp.PixelFormat := pf32bit;
    if CopiarStingerFrameParaBitmap(Frac, StIdx, StBmp) and (StBmp.Width > 0) and (StBmp.Height > 0) then
    begin
      MemDC := CreateCompatibleDC(ACanvas.Handle);
      if MemDC <> 0 then
      try
        OldObj := SelectObject(MemDC, StBmp.Handle);
        BF.BlendOp := AC_SRC_OVER;
        BF.BlendFlags := 0;
        BF.SourceConstantAlpha := 255;
        BF.AlphaFormat := AC_SRC_ALPHA;
        Windows.AlphaBlend(ACanvas.Handle, 0, 0, W, H,
          MemDC, 0, 0, StBmp.Width, StBmp.Height, BF);
        SelectObject(MemDC, OldObj);
      finally
        DeleteDC(MemDC);
      end;
    end;
  finally
    StBmp.Free;
  end;
end;

procedure TOverlayPreto.Paint;
var
  R, DstR: TRect;
  Zw, Zh, Cx, Cy, CutPct: Integer;
begin
  R := ClientRect;
  if (FLastStyle = vtsStinger) and (FStingerPct > 0) and (FStingerPct < 100) then
  begin
    if G_VMixCfg.StingerCutMs > 0 then
      CutPct := EnsureRange(Round((G_VMixCfg.StingerCutMs / 600.0) * 100.0), 10, 90)
    else
      CutPct := 50;
    if (FStingerPct < CutPct) and (FSnapshot <> nil) then
      Canvas.Draw(0, 0, FSnapshot)
    else
    begin
      Canvas.Brush.Color := RGB(15, 23, 42);
      Canvas.FillRect(R);
    end;
    CopiarCanvasStingerParaOverlay(Canvas, R.Right, R.Bottom, FStingerPct / 100.0);
    Exit;
  end;

  if FSnapshot <> nil then
  begin
    if (FLastStyle = vtsZoom) and (FZoomScale > 1.01) then
    begin
      Zw := Round(FSnapshot.Width * FZoomScale);
      Zh := Round(FSnapshot.Height * FZoomScale);
      Cx := (R.Right - Zw) div 2;
      Cy := (R.Bottom - Zh) div 2;
      DstR := Rect(Cx, Cy, Cx + Zw, Cy + Zh);
      SetStretchBltMode(Canvas.Handle, HALFTONE);
      Canvas.StretchDraw(DstR, FSnapshot);
    end
    else
      Canvas.Draw(-FOffsetX, -FOffsetY, FSnapshot);
  end
  else
  begin
    Canvas.Brush.Color := clBlack;
    Canvas.FillRect(R);
  end;
end;

procedure TOverlayPreto.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP;
  Params.ExStyle := WS_EX_LAYERED or WS_EX_TRANSPARENT or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
  Params.WndParent := FDono;
  StrPCopy(Params.WinClassName, 'TLetrasOverlayPreto');
end;

procedure TOverlayPreto.WMMouseActivate(var Msg: TMessage);
begin
  Msg.Result := MA_NOACTIVATE;
end;

procedure TOverlayPreto.WMEraseBkgnd(var Msg: TMessage);
var
  R: TRect;
begin
  if FSnapshot = nil then
  begin
    Windows.GetClientRect(Handle, R);
    Windows.FillRect(HDC(Msg.WParam), R, GetStockObject(BLACK_BRUSH));
  end;
  Msg.Result := 1;
end;

procedure TOverlayPreto.Posicionar(const R: TRect);
begin
  SetWindowPos(Handle, HWND_TOP, R.Left, R.Top, R.Right - R.Left,
    R.Bottom - R.Top, SWP_NOACTIVATE or SWP_SHOWWINDOW);
end;

procedure TOverlayPreto.GarantirNoTopo;
begin
  if HandleAllocated and IsWindowVisible(Handle) then
    SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
end;

procedure TOverlayPreto.DefinirAlpha(Alpha: Byte; const R: TRect);
var
  W, H: Integer;
  PrecisaRedraw: Boolean;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (Alpha = 0) or (W <= 0) or (H <= 0) then
  begin
    if HandleAllocated then
    begin
      SetWindowRgn(Handle, 0, False);
      if IsWindowVisible(Handle) then
        ShowWindow(Handle, SW_HIDE);
    end;
    FSurfaceReady := False;
    FLastAlpha := 0;
    Exit;
  end;

  FOffsetX := 0;
  FOffsetY := 0;
  PrecisaRedraw := (not FSurfaceReady) or (FStageBmp.Width <> W) or (FStageBmp.Height <> H);
  if PrecisaRedraw then
    PrepararStageBase(W, H);
  AtualizarSuperficieLayered(R, 0, 0, Alpha, PrecisaRedraw, not IsWindowVisible(Handle));
end;

procedure TOverlayPreto.AplicarProgressoFracao(const Frac0a1: Double;
  AStyle: TVMixTransitionStyle; const R: TRect);
var
  T, S, Scale: Double;
  Alpha: Byte;
  SubR: TRect;
  W, H, Zw, Zh, CutX, CutY, BarX, HalfW, HalfH, Rx, Ry: Integer;
  SrcW, SrcH, SrcX, SrcY, PctInt: Integer;
  StgC: TCanvas;
  OuterRgn, HoleRgn, HoleRgn2: HRGN;
  DiamPts: array[0..3] of TPoint;
begin
  FLastStyle := AStyle;
  T := EnsureRange(Frac0a1, 0.0, 1.0);
  if T >= 1.0 then
  begin
    DefinirAlpha(0, R);
    FZoomScale := 1.0;
    FStingerPct := 0;
    Exit;
  end;

  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then Exit;

  { Curva suave identica ao PowerPoint (cosseno trigonometrico: 0.5*(1 - cos(pi*t))) }
  S := CurvaEasePowerPoint(T, stcCosine);

  case AStyle of
    vtsWipeH:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        CutX := Round(W * S);
        if CutX >= W then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        SubR := Rect(R.Left + CutX, R.Top, R.Right, R.Bottom);
        AtualizarSuperficieLayered(SubR, CutX, 0, 255, False, not IsWindowVisible(Handle));
      end;

    vtsWipeV:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        CutY := Round(H * S);
        if CutY >= H then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        SubR := Rect(R.Left, R.Top + CutY, R.Right, R.Bottom);
        AtualizarSuperficieLayered(SubR, 0, CutY, 255, False, not IsWindowVisible(Handle));
      end;

    vtsSlideH:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        CutX := Round(W * S);
        SubR := Rect(R.Left - CutX, R.Top, R.Right - CutX, R.Bottom);
        Alpha := Byte(Round(255.0 * (1.0 - 0.35 * S)));
        AtualizarSuperficieLayered(SubR, 0, 0, Alpha, False, not IsWindowVisible(Handle));
      end;

    vtsZoom:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        FZoomScale := 1.0 + (0.35 * S);
        Alpha := Byte(Round(255.0 * (1.0 - S)));
        if Alpha = 0 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        if (FStageBmp.Width <> W) or (FStageBmp.Height <> H) then
        begin
          FStageBmp.PixelFormat := pf32bit;
          FStageBmp.Width := W;
          FStageBmp.Height := H;
        end;
        if (FSnapshot <> nil) and (FSnapshot.Width > 0) and (FSnapshot.Height > 0) then
        begin
          SrcW := Max(1, Round(FSnapshot.Width / FZoomScale));
          SrcH := Max(1, Round(FSnapshot.Height / FZoomScale));
          SrcX := (FSnapshot.Width - SrcW) div 2;
          SrcY := (FSnapshot.Height - SrcH) div 2;
          SetStretchBltMode(FStageBmp.Canvas.Handle, HALFTONE);
          StretchBlt(FStageBmp.Canvas.Handle, 0, 0, W, H,
            FSnapshot.Canvas.Handle, SrcX, SrcY, SrcW, SrcH, SRCCOPY);
        end
        else
        begin
          FStageBmp.Canvas.Brush.Color := clBlack;
          FStageBmp.Canvas.FillRect(Rect(0, 0, W, H));
        end;
        AtualizarSuperficieLayered(R, 0, 0, Alpha, True, not IsWindowVisible(Handle));
      end;

    vtsStinger:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        PctInt := Round(T * 100.0);
        FStingerPct := PctInt;
        if G_VMixCfg.StingerCutMs > 0 then
          SrcW := EnsureRange(Round((G_VMixCfg.StingerCutMs / 600.0) * 100.0), 10, 90)
        else
          SrcW := 50;
        if PctInt < SrcW then
          Alpha := 255
        else
          Alpha := Byte(Round(255.0 * ((100.0 - T * 100.0) / Max(1, 100 - SrcW))));
        if Alpha = 0 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        if (FStageBmp.Width <> W) or (FStageBmp.Height <> H) then
        begin
          FStageBmp.PixelFormat := pf32bit;
          FStageBmp.Width := W;
          FStageBmp.Height := H;
        end;
        StgC := FStageBmp.Canvas;
        if (PctInt < SrcW) and (FSnapshot <> nil) then
          BitBlt(StgC.Handle, 0, 0, W, H, FSnapshot.Canvas.Handle, 0, 0, SRCCOPY)
        else
        begin
          StgC.Brush.Color := RGB(15, 23, 42);
          StgC.FillRect(Rect(0, 0, W, H));
        end;
        CopiarCanvasStingerParaOverlay(StgC, W, H, T);
        AtualizarSuperficieLayered(R, 0, 0, Alpha, True, not IsWindowVisible(Handle));
      end;

    vtsVerticalSlide:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        CutY := Round(H * S);
        SubR := Rect(R.Left, R.Top - CutY, R.Right, R.Bottom - CutY);
        Alpha := Byte(Round(255.0 * (1.0 - 0.35 * S)));
        AtualizarSuperficieLayered(SubR, 0, 0, Alpha, False, not IsWindowVisible(Handle));
      end;

    vtsWipeReverse:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        CutX := Round(W * (1.0 - S));
        if CutX <= 0 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        SubR := Rect(R.Left, R.Top, R.Left + CutX, R.Bottom);
        AtualizarSuperficieLayered(SubR, 0, 0, 255, False, not IsWindowVisible(Handle));
      end;

    vtsCrossZoom:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        FZoomScale := 1.0 + (0.85 * S);
        Alpha := Byte(Round(255.0 * (1.0 - S)));
        if Alpha = 0 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        if (FStageBmp.Width <> W) or (FStageBmp.Height <> H) then
        begin
          FStageBmp.PixelFormat := pf32bit;
          FStageBmp.Width := W;
          FStageBmp.Height := H;
        end;
        if (FSnapshot <> nil) and (FSnapshot.Width > 0) and (FSnapshot.Height > 0) then
        begin
          SrcW := Max(1, Round(FSnapshot.Width / FZoomScale));
          SrcH := Max(1, Round(FSnapshot.Height / FZoomScale));
          SrcX := (FSnapshot.Width - SrcW) div 2;
          SrcY := (FSnapshot.Height - SrcH) div 2;
          SetStretchBltMode(FStageBmp.Canvas.Handle, HALFTONE);
          StretchBlt(FStageBmp.Canvas.Handle, 0, 0, W, H,
            FSnapshot.Canvas.Handle, SrcX, SrcY, SrcW, SrcH, SRCCOPY);
        end
        else
        begin
          FStageBmp.Canvas.Brush.Color := clBlack;
          FStageBmp.Canvas.FillRect(Rect(0, 0, W, H));
        end;
        AtualizarSuperficieLayered(R, 0, 0, Alpha, True, not IsWindowVisible(Handle));
      end;

    vtsMerge:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        Alpha := Byte(Round(255.0 * (1.0 - S)));
        if Alpha = 0 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        Scale := 1.0 - (0.22 * S);
        Zw := Max(4, Round(W * Scale));
        Zh := Max(4, Round(H * Scale));
        CutX := R.Left + Round((W - Zw) * 0.30);
        CutY := R.Top + ((H - Zh) div 2);
        SubR := Rect(CutX, CutY, CutX + Zw, CutY + Zh);
        FStageBmp.PixelFormat := pf32bit;
        if (FStageBmp.Width <> Zw) or (FStageBmp.Height <> Zh) then
        begin
          FStageBmp.Width := Zw;
          FStageBmp.Height := Zh;
        end;
        if (FSnapshot <> nil) and (FSnapshot.Width > 0) and (FSnapshot.Height > 0) then
        begin
          SetStretchBltMode(FStageBmp.Canvas.Handle, HALFTONE);
          StretchBlt(FStageBmp.Canvas.Handle, 0, 0, Zw, Zh,
            FSnapshot.Canvas.Handle, 0, 0, FSnapshot.Width, FSnapshot.Height, SRCCOPY);
        end
        else
        begin
          FStageBmp.Canvas.Brush.Color := clBlack;
          FStageBmp.Canvas.FillRect(Rect(0, 0, Zw, Zh));
        end;
        AtualizarSuperficieLayered(SubR, 0, 0, Alpha, True, not IsWindowVisible(Handle));
      end;

    vtsFly:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        Alpha := Byte(Round(255.0 * (1.0 - 0.85 * S)));
        if Alpha < 6 then
        begin
          DefinirAlpha(0, R);
          Exit;
        end;
        Scale := 1.0 - (0.55 * S);
        Zw := Max(4, Round(W * Scale));
        Zh := Max(4, Round(H * Scale));
        CutX := R.Left + (W - Zw);
        CutY := R.Top;
        SubR := Rect(CutX, CutY, CutX + Zw, CutY + Zh);
        FStageBmp.PixelFormat := pf32bit;
        if (FStageBmp.Width <> Zw) or (FStageBmp.Height <> Zh) then
        begin
          FStageBmp.Width := Zw;
          FStageBmp.Height := Zh;
        end;
        if (FSnapshot <> nil) and (FSnapshot.Width > 0) and (FSnapshot.Height > 0) then
        begin
          SetStretchBltMode(FStageBmp.Canvas.Handle, HALFTONE);
          StretchBlt(FStageBmp.Canvas.Handle, 0, 0, Zw, Zh,
            FSnapshot.Canvas.Handle, 0, 0, FSnapshot.Width, FSnapshot.Height, SRCCOPY);
        end
        else
        begin
          FStageBmp.Canvas.Brush.Color := clBlack;
          FStageBmp.Canvas.FillRect(Rect(0, 0, Zw, Zh));
        end;
        AtualizarSuperficieLayered(SubR, 0, 0, Alpha, True, not IsWindowVisible(Handle));
      end;

    vtsForma, vtsFormaCirculo, vtsFormaLosango, vtsFormaCruz:
      begin
        if (not FSurfaceReady) or (FStageBmp.Width < W) or (FStageBmp.Height < H) then
          PrepararStageBase(W, H);
        FOffsetX := 0;
        FOffsetY := 0;
        AtualizarSuperficieLayered(R, 0, 0, 255, False, not IsWindowVisible(Handle));
        if HandleAllocated then
        begin
          HalfW := W div 2;
          HalfH := H div 2;
          OuterRgn := CreateRectRgn(0, 0, W, H);
          HoleRgn := 0;
          case AStyle of
            vtsFormaCirculo:
              begin
                Rx := Round(HalfW * 1.41421356 * S);
                Ry := Round(HalfH * 1.41421356 * S);
                HoleRgn := CreateEllipticRgn(HalfW - Rx, HalfH - Ry, HalfW + Rx, HalfH + Ry);
              end;
            vtsFormaLosango:
              begin
                Rx := Round(W * S);
                Ry := Round(H * S);
                DiamPts[0] := Point(HalfW, HalfH - Ry);
                DiamPts[1] := Point(HalfW + Rx, HalfH);
                DiamPts[2] := Point(HalfW, HalfH + Ry);
                DiamPts[3] := Point(HalfW - Rx, HalfH);
                HoleRgn := CreatePolygonRgn(DiamPts[0], 4, WINDING);
              end;
            vtsFormaCruz:
              begin
                Rx := Round(HalfW * S);
                Ry := Round(HalfH * S);
                HoleRgn := CreateRectRgn(0, HalfH - Ry, W, HalfH + Ry);
                HoleRgn2 := CreateRectRgn(HalfW - Rx, 0, HalfW + Rx, H);
                CombineRgn(HoleRgn, HoleRgn, HoleRgn2, RGN_OR);
                DeleteObject(HoleRgn2);
              end;
          else
            begin
              Rx := Round(HalfW * S);
              Ry := Round(HalfH * S);
              HoleRgn := CreateRectRgn(HalfW - Rx, HalfH - Ry, HalfW + Rx, HalfH + Ry);
            end;
          end;
          if HoleRgn <> 0 then
          begin
            CombineRgn(OuterRgn, OuterRgn, HoleRgn, RGN_DIFF);
            DeleteObject(HoleRgn);
          end;
          SetWindowRgn(Handle, OuterRgn, True);
        end;
      end;
  else
    begin
      { Crossfade / Dissolve Suave estilo PowerPoint }
      FOffsetX := 0;
      FOffsetY := 0;
      Alpha := Byte(Round(255.0 * (1.0 - S)));
      DefinirAlpha(Alpha, R);
    end;
  end;
end;

procedure TOverlayPreto.AplicarProgressoTransicao(Pct0a100: Integer;
  AStyle: TVMixTransitionStyle; const R: TRect);
begin
  AplicarProgressoFracao(Pct0a100 / 100.0, AStyle, R);
end;

{ TOverlayCanalVMix }

constructor TOverlayCanalVMix.CriarCanal(ADonoHandle: HWND; ACanal: Integer);
begin
  FDono := ADonoHandle;
  FCanal := ACanal;
  FAtivo := False;
  FIdMateria := 0;
  FFadeMode := 0;
  FFadeAlpha := 0;
  FChromaActive := False;
  FChromaColor := RGB(0, 177, 64);
  FChromaTolerance := 48;
  FGtMode := False;
  FLayeredBitmapMode := False;
  FGtAnim := TGtAnimationState.Create;
  FImagemBmp := TBitmap.Create;
  FPlayerPIP := TDirectShowPlayer.Create;
  FPlayerPIP.Loop := True;
  FPlayerPIP.Mudo := True; { PIP overlays iniciam mudos para nao conflitar com audio master }

  CreateNew(nil);
  BorderStyle := bsNone;
  Color := RGB(15, 23, 42);
  Visible := False;

  tmrLoopPIP := TTimer.Create(Self);
  tmrLoopPIP.Interval := 250;
  tmrLoopPIP.Enabled := False;
  tmrLoopPIP.OnTimer := OnTimerPIP;

  FTmrFade := TTimer.Create(Self);
  FTmrFade.Interval := 16;
  FTmrFade.Enabled := False;
  FTmrFade.OnTimer := OnTimerFadeOverlay;
end;

destructor TOverlayCanalVMix.Destroy;
begin
  if FTmrFade <> nil then
    FTmrFade.Enabled := False;
  tmrLoopPIP.Enabled := False;
  if FPlayerPIP <> nil then
    FreeAndNil(FPlayerPIP);
  FreeAndNil(FImagemBmp);
  FreeAndNil(FGtAnim);
  inherited Destroy;
end;

procedure TOverlayCanalVMix.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP;
  Params.ExStyle := WS_EX_LAYERED or WS_EX_TRANSPARENT or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
  Params.WndParent := FDono;
  StrPCopy(Params.WinClassName, PChar('TLetrasVMixOv' + IntToStr(FCanal)));
end;

procedure TOverlayCanalVMix.WMMouseActivate(var Msg: TMessage);
begin
  Msg.Result := MA_NOACTIVATE;
end;

procedure TOverlayCanalVMix.WMEraseBkgnd(var Msg: TMessage);
begin
  Msg.Result := 1;
end;

class function TOverlayCanalVMix.CalcularRectCanal(ACanal: Integer; const AMonitorRect: TRect): TRect;
var
  MonW, MonH, PipW, PipH, MarginX, MarginY: Integer;
begin
  MonW := AMonitorRect.Right - AMonitorRect.Left;
  MonH := AMonitorRect.Bottom - AMonitorRect.Top;
  if MonW < 100 then MonW := 1024;
  if MonH < 100 then MonH := 768;

  PipW := Round(MonW * 0.28);
  PipH := Round(MonH * 0.28);
  MarginX := Round(MonW * 0.025);
  MarginY := Round(MonH * 0.035);

  case ACanal of
    1: { Canal 1: PIP Canto Inferior Direito }
      Result := Rect(
        AMonitorRect.Right - PipW - MarginX,
        AMonitorRect.Bottom - PipH - MarginY,
        AMonitorRect.Right - MarginX,
        AMonitorRect.Bottom - MarginY);

    2: { Canal 2: PIP Canto Superior Direito }
      Result := Rect(
        AMonitorRect.Right - PipW - MarginX,
        AMonitorRect.Top + MarginY,
        AMonitorRect.Right - MarginX,
        AMonitorRect.Top + MarginY + PipH);

    3: { Canal 3: Lower Third / Terco Inferior Broadcast }
      Result := Rect(
        AMonitorRect.Left + Round(MonW * 0.06),
        AMonitorRect.Bottom - Round(MonH * 0.19),
        AMonitorRect.Right - Round(MonW * 0.06),
        AMonitorRect.Bottom - Round(MonH * 0.05));

    4: { Canal 4: PIP Canto Superior Esquerdo }
      Result := Rect(
        AMonitorRect.Left + MarginX,
        AMonitorRect.Top + MarginY,
        AMonitorRect.Left + MarginX + PipW,
        AMonitorRect.Top + MarginY + PipH);
  else
    Result := Rect(AMonitorRect.Right - PipW - MarginX, AMonitorRect.Bottom - PipH - MarginY,
      AMonitorRect.Right - MarginX, AMonitorRect.Bottom - MarginY);
  end;
end;

procedure TOverlayCanalVMix.PrepararModoLayered(ALayeredBitmap: Boolean);
var
  ExSt: Longint;
begin
  if not HandleAllocated then HandleNeeded;
  if FLayeredBitmapMode <> ALayeredBitmap then
  begin
    FLayeredBitmapMode := ALayeredBitmap;
    ExSt := GetWindowLong(Handle, GWL_EXSTYLE);
    SetWindowLong(Handle, GWL_EXSTYLE, ExSt and (not WS_EX_LAYERED));
    SetWindowLong(Handle, GWL_EXSTYLE, ExSt or WS_EX_LAYERED or WS_EX_TRANSPARENT);
  end;
end;

procedure TOverlayCanalVMix.RenderizarChromaOverlay(const R: TRect);
var
  hDib: HBITMAP;
  pBits: Pointer;
  W, H: Integer;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 4) or (H <= 4) or (FImagemBmp = nil) or (FImagemBmp.Width <= 0) then Exit;

  PrepararModoLayered(True);
  ChromaKeyBitmapToDib32(FImagemBmp, W, H, FChromaColor, FChromaTolerance, hDib, pBits);
  if hDib <> 0 then
  try
    SetWindowPos(Handle, HWND_TOP, R.Left, R.Top, W, H, SWP_NOACTIVATE or SWP_SHOWWINDOW);
    ApplyLayeredDibToWindow(Handle, R.Left, R.Top, W, H, hDib, 255);
  finally
    DeleteObject(hDib);
  end;
end;

procedure TOverlayCanalVMix.OnTimerPIP(Sender: TObject);
var
  R: TRect;
  W, H: Integer;
  hDib: HBITMAP;
  pBits: Pointer;
  Progress: Double;
begin
  if not FAtivo then Exit;

  if FGtMode and (FGtAnim <> nil) then
  begin
    FGtAnim.StepTick;
    if FGtAnim.AutoHideExpired then
    begin
      DesativarOverlay;
      Exit;
    end;
    Progress := FGtAnim.ProgressNormalized;
    R := Rect(Left, Top, Left + Width, Top + Height);
    W := Width;
    H := Height;
    if (W > 8) and (H > 8) then
    begin
      if RenderGtTitleToDIB32(FGtAnim.Payload, W, H, Progress,
           FGtAnim.TickerOffsetPx, FGtAnim.TimerRemainingSec, hDib, pBits) then
      try
        ApplyLayeredDibToWindow(Handle, Left, Top, W, H, hDib, 255);
      finally
        DeleteObject(hDib);
      end;
    end;

    // Auto-desativa ticker/animacao? Timer, ticker e AutoHideSec > 0 continuam rodando; estatico sem auto-hide para de repintar
    if (Progress >= 1.0) and (FGtAnim.Payload.Kind <> gtkTicker) and
       (FGtAnim.Payload.Kind <> gtkTimer) and (FGtAnim.Payload.AutoHideSec <= 0) then
      tmrLoopPIP.Enabled := False;
    Exit;
  end;

  if ((FTipo = 'VIDEO') or (FTipo = 'CAMERA')) and (FPlayerPIP <> nil) and FPlayerPIP.Carregado then
    FPlayerPIP.VerificarFimDeMidia
  else if ((FTipo = 'TELA') or (FTipo = 'JANELA')) and (FImagemBmp <> nil) then
  begin
    if CapturarFonteTelaOuJanela(FCaminho, FImagemBmp) then
      Invalidate;
  end;
end;

procedure TOverlayCanalVMix.OnTimerFadeOverlay(Sender: TObject);
begin
  if (not HandleAllocated) or (csDestroying in ComponentState) then
  begin
    if FTmrFade <> nil then FTmrFade.Enabled := False;
    FFadeMode := 0;
    Exit;
  end;

  if FFadeMode = 1 then
  begin
    Inc(FFadeAlpha, 44);
    if FFadeAlpha >= 248 then
    begin
      FFadeAlpha := 248;
      FFadeMode := 0;
      FTmrFade.Enabled := False;
    end;
    if not FLayeredBitmapMode then
      SetLayeredWindowAttributes(Handle, 0, Byte(FFadeAlpha), LWA_ALPHA);
  end
  else if FFadeMode = 2 then
  begin
    Dec(FFadeAlpha, 52);
    if FFadeAlpha <= 0 then
    begin
      FFadeAlpha := 0;
      FFadeMode := 0;
      FTmrFade.Enabled := False;
      if FPlayerPIP <> nil then
        FPlayerPIP.Fechar;
      ShowWindow(Handle, SW_HIDE);
      FGtMode := False;
      FIdMateria := 0;
      FTitulo := '';
      FTipo := '';
      FCaminho := '';
    end
    else if not FLayeredBitmapMode then
      SetLayeredWindowAttributes(Handle, 0, Byte(FFadeAlpha), LWA_ALPHA);
  end
  else
    FTmrFade.Enabled := False;
end;

procedure TOverlayCanalVMix.AtivarOverlay(const ATitulo, ATipo, ACaminho: string;
  const AMonitorRect: TRect; AIdMateria: Integer);
var
  Pic: TPicture;
  TargetR: TRect;
  Efetivo: string;
begin
  if FTmrFade <> nil then
    FTmrFade.Enabled := False;
  FFadeMode := 0;

  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;
  tmrLoopPIP.Enabled := False;
  FGtMode := False;
  FLastMonitorRect := AMonitorRect;

  FIdMateria := AIdMateria;
  FTitulo := ATitulo;
  FTipo := UpperCase(Trim(ATipo));
  FCaminho := Trim(ACaminho);
  FAtivo := True;

  TargetR := CalcularRectCanal(FCanal, AMonitorRect);
  SetBounds(TargetR.Left, TargetR.Top, TargetR.Right - TargetR.Left, TargetR.Bottom - TargetR.Top);

  Efetivo := FCaminho;
  if (FTipo = 'IMAGEM') or (FTipo = 'VIDEO') then
  begin
    if not NetMediaCache.TentarObterLocalPronto(FCaminho, Efetivo) then
    begin
      if FTipo = 'IMAGEM' then
      begin
        if not NetMediaCache.GarantirLocalParaUso(FCaminho, 450, Efetivo) then
          Efetivo := FCaminho;
      end
      else
      begin
        NetMediaCache.SolicitarPrefetch(FCaminho, True, 0, 0, False);
        Efetivo := FCaminho;
      end;
    end;
  end;

  if (FTipo = 'IMAGEM') and ArquivoExisteFast(Efetivo) then
  begin
    Pic := TPicture.Create;
    try
      if CarregarImagemGdiPlus(Efetivo, Pic, RGB(15, 23, 42)) then
      begin
        FImagemBmp.PixelFormat := pf24bit;
        FImagemBmp.Width := Width;
        FImagemBmp.Height := Height;
        FImagemBmp.Canvas.Brush.Color := RGB(15, 23, 42);
        FImagemBmp.Canvas.FillRect(Rect(0, 0, Width, Height));
        FImagemBmp.Canvas.StretchDraw(Rect(2, 2, Width - 2, Height - 2), Pic.Graphic);
      end;
    finally
      Pic.Free;
    end;

    if FChromaActive then
    begin
      RenderizarChromaOverlay(TargetR);
      Exit;
    end;
  end;

  PrepararModoLayered(False);
  FFadeAlpha := 35;
  SetLayeredWindowAttributes(Handle, 0, Byte(FFadeAlpha), LWA_ALPHA);
  SetWindowPos(Handle, HWND_TOP, TargetR.Left, TargetR.Top,
    TargetR.Right - TargetR.Left, TargetR.Bottom - TargetR.Top,
    SWP_NOACTIVATE or SWP_SHOWWINDOW);
  Invalidate;

  if (FTipo = 'CAMERA') and (FCaminho <> '') and (FPlayerPIP <> nil) then
  begin
    if FPlayerPIP.CarregarCameraDirectShow(FCaminho, Handle) then
    begin
      FPlayerPIP.Mudo := True;
      tmrLoopPIP.Interval := 250;
      tmrLoopPIP.Enabled := True;
    end;
  end
  else if ((FTipo = 'TELA') or (FTipo = 'JANELA')) and (FCaminho <> '') then
  begin
    CapturarFonteTelaOuJanela(FCaminho, FImagemBmp);
    Invalidate;
    tmrLoopPIP.Interval := EnsureRange(1000 div Max(5, G_VMixCfg.CaptureFps), 16, 200);
    tmrLoopPIP.Enabled := True;
  end
  else if (FTipo = 'VIDEO') and ArquivoExisteFast(Efetivo) and (FPlayerPIP <> nil) then
  begin
    if FPlayerPIP.CarregarArquivo(Efetivo, Handle) then
    begin
      FPlayerPIP.Loop := True;
      FPlayerPIP.Mudo := True;
      FPlayerPIP.Play;
      tmrLoopPIP.Interval := 250;
      tmrLoopPIP.Enabled := True;
    end;
  end;

  { Fade-in assincrono nao-bloqueante a ~60 Hz (zero Sleep na thread principal) }
  FFadeMode := 1;
  if FTmrFade <> nil then
    FTmrFade.Enabled := True;
end;

procedure TOverlayCanalVMix.AtivarTituloGT(const APayload: TGtTitlePayload; const AMonitorRect: TRect);
var
  MonW, MonH, X, Y, W, H: Integer;
  hDib: HBITMAP;
  pBits: Pointer;
begin
  if FTmrFade <> nil then
    FTmrFade.Enabled := False;
  FFadeMode := 0;
  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;
  tmrLoopPIP.Enabled := False;
  FLastMonitorRect := AMonitorRect;

  FIdMateria := 0;
  FTitulo := APayload.Headline;
  FTipo := 'TITULO_GT';
  FCaminho := '';
  FGtMode := True;
  FAtivo := True;

  MonW := Max(320, AMonitorRect.Right - AMonitorRect.Left);
  MonH := Max(240, AMonitorRect.Bottom - AMonitorRect.Top);

  X := AMonitorRect.Left + Round(MonW * EnsureRange(APayload.PosX, 0.0, 0.90));
  Y := AMonitorRect.Top  + Round(MonH * EnsureRange(APayload.PosY, 0.0, 0.90));
  W := Max(200, Round(MonW * EnsureRange(APayload.WidthNorm, 0.15, 1.0)));
  H := Max(56,  Round(MonH * EnsureRange(APayload.HeightNorm, 0.05, 0.60)));

  FGtAnim.Reset(APayload);
  PrepararModoLayered(True);
  SetBounds(X, Y, W, H);
  SetWindowPos(Handle, HWND_TOP, X, Y, W, H, SWP_NOACTIVATE or SWP_SHOWWINDOW);

  if RenderGtTitleToDIB32(FGtAnim.Payload, W, H, FGtAnim.ProgressNormalized,
       0.0, FGtAnim.TimerRemainingSec, hDib, pBits) then
  try
    ApplyLayeredDibToWindow(Handle, X, Y, W, H, hDib, 255);
  finally
    DeleteObject(hDib);
  end;

  tmrLoopPIP.Interval := 33;
  tmrLoopPIP.Enabled := True;
end;

procedure TOverlayCanalVMix.ConfigurarChromaKey(AActive: Boolean; AKeyColor: TColor; ATolerance: Integer);
var
  R: TRect;
begin
  FChromaActive := AActive;
  FChromaColor := AKeyColor;
  FChromaTolerance := EnsureRange(ATolerance, 4, 180);
  if FAtivo and (FTipo = 'IMAGEM') then
  begin
    R := Rect(Left, Top, Left + Width, Top + Height);
    if FChromaActive then
      RenderizarChromaOverlay(R)
    else
    begin
      PrepararModoLayered(False);
      SetLayeredWindowAttributes(Handle, 0, 248, LWA_ALPHA);
      Invalidate;
    end;
  end;
end;

procedure TOverlayCanalVMix.DesativarOverlay(AImediato: Boolean);
begin
  if (not FAtivo) and (FFadeMode <> 2) then Exit;
  tmrLoopPIP.Enabled := False;
  FAtivo := False;

  if (not AImediato) and (not (csDestroying in ComponentState)) and
     (not FLayeredBitmapMode) and HandleAllocated and IsWindowVisible(Handle) and
     (FTmrFade <> nil) then
  begin
    if FFadeAlpha <= 0 then
      FFadeAlpha := 248;
    FFadeMode := 2;
    FTmrFade.Enabled := True;
    Exit;
  end;

  if FTmrFade <> nil then
    FTmrFade.Enabled := False;
  FFadeMode := 0;
  FFadeAlpha := 0;
  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;
  if HandleAllocated then
    ShowWindow(Handle, SW_HIDE);
  FGtMode := False;
  FIdMateria := 0;
  FTitulo := '';
  FTipo := '';
  FCaminho := '';
end;

procedure TOverlayCanalVMix.AtualizarPosicao(const AMonitorRect: TRect);
var
  TargetR: TRect;
begin
  if not FAtivo then Exit;
  FLastMonitorRect := AMonitorRect;
  if FGtMode and (FGtAnim <> nil) then
  begin
    AtivarTituloGT(FGtAnim.Payload, AMonitorRect);
    Exit;
  end;

  TargetR := CalcularRectCanal(FCanal, AMonitorRect);
  SetWindowPos(Handle, HWND_TOP, TargetR.Left, TargetR.Top,
    TargetR.Right - TargetR.Left, TargetR.Bottom - TargetR.Top,
    SWP_NOACTIVATE or SWP_SHOWWINDOW);
  if FChromaActive and (FTipo = 'IMAGEM') then
    RenderizarChromaOverlay(TargetR)
  else if ((FTipo = 'VIDEO') or (FTipo = 'CAMERA')) and (FPlayerPIP <> nil) and FPlayerPIP.Carregado then
    FPlayerPIP.Redimensionar(TargetR.Right - TargetR.Left, TargetR.Bottom - TargetR.Top)
  else
    Invalidate;
end;

procedure TOverlayCanalVMix.Paint;
var
  R, TextR, AccentR: TRect;
begin
  if FGtMode or (FChromaActive and (FTipo = 'IMAGEM')) then
    Exit;

  if ((FTipo = 'VIDEO') or (FTipo = 'CAMERA')) and (FPlayerPIP <> nil) and FPlayerPIP.Carregado then
    Exit;

  R := ClientRect;
  Canvas.Brush.Color := RGB(15, 23, 42);
  Canvas.FillRect(R);

  if ((FTipo = 'IMAGEM') or (FTipo = 'TELA') or (FTipo = 'JANELA')) and (FImagemBmp <> nil) and (FImagemBmp.Width > 0) then
  begin
    SetStretchBltMode(Canvas.Handle, HALFTONE);
    Canvas.StretchDraw(Rect(2, 2, R.Right - 2, R.Bottom - 2), FImagemBmp);
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := RGB(37, 99, 235);
    Canvas.Pen.Width := 2;
    Canvas.Rectangle(1, 1, R.Right - 1, R.Bottom - 1);
  end
  else
  begin
    { Estilo Lower-Third / Card Broadcast }
    DrawSmoothRoundRect(Canvas, Rect(0, 0, R.Right, R.Bottom), 8,
      RGB(15, 23, 42), RGB(37, 99, 235), 2);
    AccentR := Rect(0, 0, 8, R.Bottom);
    DrawSmoothRoundRect(Canvas, AccentR, 4, RGB(16, 185, 129), clNone, 0);

    Canvas.Brush.Style := bsClear;
    Canvas.Font.Name := 'Inter';
    Canvas.Font.Size := 10;
    Canvas.Font.Color := RGB(16, 185, 129);
    Canvas.Font.Style := [fsBold];
    TextR := Rect(20, 10, R.Right - 16, 30);
    DrawText(Canvas.Handle, PChar('OVERLAY ' + IntToStr(FCanal) + ' - NO AR'), -1,
      TextR, DT_LEFT or DT_SINGLELINE);

    Canvas.Font.Size := 14;
    Canvas.Font.Color := clWhite;
    Canvas.Font.Style := [fsBold];
    TextR := Rect(20, 32, R.Right - 16, R.Bottom - 10);
    DrawText(Canvas.Handle, PChar(FTitulo), -1, TextR,
      DT_LEFT or DT_VCENTER or DT_WORDBREAK);
  end;
end;

procedure ChromaKeyBitmapToDib32(ASrc: TBitmap; ATargW, ATargH: Integer;
  AKeyColor: TColor; ATolerance: Integer; out hDib: HBITMAP; out pBits: Pointer);
var
  Tmp: TBitmap;
  BMI: TBitmapInfo;
  Y, X, KR, KG, KB, Tol, Dist: Integer;
  R, G, B, A: Byte;
  SrcRow, DstRow: PByteArray;
  KeyRgb: Longint;
begin
  hDib := 0;
  pBits := nil;
  if (ASrc = nil) or (ATargW <= 0) or (ATargH <= 0) then Exit;

  Tmp := TBitmap.Create;
  try
    Tmp.PixelFormat := pf32bit;
    Tmp.Width := ATargW;
    Tmp.Height := ATargH;
    SetStretchBltMode(Tmp.Canvas.Handle, HALFTONE);
    Tmp.Canvas.StretchDraw(Rect(0, 0, ATargW, ATargH), ASrc);

    FillChar(BMI, SizeOf(BMI), 0);
    BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
    BMI.bmiHeader.biWidth := ATargW;
    BMI.bmiHeader.biHeight := -ATargH;
    BMI.bmiHeader.biPlanes := 1;
    BMI.bmiHeader.biBitCount := 32;
    BMI.bmiHeader.biCompression := BI_RGB;

    hDib := CreateDIBSection(0, BMI, DIB_RGB_COLORS, pBits, 0, 0);
    if (hDib = 0) or (pBits = nil) then Exit;

    KeyRgb := ColorToRGB(AKeyColor);
    KR := GetRValue(KeyRgb);
    KG := GetGValue(KeyRgb);
    KB := GetBValue(KeyRgb);
    Tol := Max(4, ATolerance) * 3;

    for Y := 0 to ATargH - 1 do
    begin
      SrcRow := Tmp.ScanLine[Y];
      DstRow := Pointer(Integer(pBits) + Y * ATargW * 4);
      for X := 0 to ATargW - 1 do
      begin
        B := SrcRow[X * 4 + 0];
        G := SrcRow[X * 4 + 1];
        R := SrcRow[X * 4 + 2];
        Dist := Abs(Integer(R) - KR) + Abs(Integer(G) - KG) + Abs(Integer(B) - KB);
        if Dist <= Tol then
          A := 0
        else if Dist <= Tol + 54 then
          A := Round(255.0 * ((Dist - Tol) / 54.0))
        else
          A := 255;

        DstRow[X * 4 + 0] := (B * A) div 255;
        DstRow[X * 4 + 1] := (G * A) div 255;
        DstRow[X * 4 + 2] := (R * A) div 255;
        DstRow[X * 4 + 3] := A;
      end;
    end;
  finally
    Tmp.Free;
  end;
end;

procedure AplicarProcessamentoInputBitmap(ABmp: TBitmap; const AColor: TInputColorAdjust;
  const APos: TInputPositionTransform; const AKey: TInputKeyingCfg);

  function BuildColorLutVal(AIdx: Integer; const AGain, ALift, AContrast, AGamma: Double): Byte;
  var
    V, InvG: Double;
  begin
    V := AIdx / 255.0;
    V := AContrast * (V + ALift * (1.0 - V)) * AGain;
    V := EnsureRange(V, 0.0, 1.0);
    InvG := 1.0 / EnsureRange(AGamma, 0.25, 3.0);
    if Abs(InvG - 1.0) > 0.005 then
      V := Power(V, InvG);
    Result := Byte(EnsureRange(Round(V * 255.0), 0, 255));
  end;

var
  W, H, X, Y, CL, CT, CR, CB, Cw, Ch, SrcX, SrcY: Integer;
  KR, KG, KB, Tol, Dist, Luma, R, G, B, A, MaxRB, SpillAmt: Integer;
  ZoomX, ZoomY, PanX, PanY, Rad, CosA, SinA, Cx, Cy, Dx, Dy, Rx, Ry, Sat: Double;
  NeedGeom, NeedPixel, HasNonZeroAlpha: Boolean;
  LutR, LutG, LutB: array[0..255] of Byte;
  Tmp: TBitmap;
  SrcRow, DstRow: PByteArray;
  KeyRgb: Longint;
  I: Integer;
begin
  if (ABmp = nil) or ABmp.Empty or (ABmp.Width <= 0) or (ABmp.Height <= 0) then Exit;

  NeedGeom := APos.Enabled and (
    (APos.CropL > 0.001) or (APos.CropT > 0.001) or (APos.CropR > 0.001) or (APos.CropB > 0.001) or
    (Abs(APos.ZoomX - 1.0) > 0.005) or (Abs(APos.ZoomY - 1.0) > 0.005) or
    (Abs(APos.PanX) > 0.002) or (Abs(APos.PanY) > 0.002) or
    (Abs(APos.RotateDeg) > 0.05) or APos.MirrorH);
  NeedPixel := AColor.Enabled or AKey.ChromaActive or AKey.LumaKeyActive;
  if (not NeedGeom) and (not NeedPixel) then Exit;

  ABmp.PixelFormat := pf32bit;
  W := ABmp.Width;
  H := ABmp.Height;

  // Bitmaps pf32bit desenhados via GDI (FillRect/StretchDraw) ficam com canal Alpha = 0; normaliza para 255
  HasNonZeroAlpha := False;
  for Y := 0 to H - 1 do
  begin
    SrcRow := ABmp.ScanLine[Y];
    for X := 0 to W - 1 do
      if SrcRow[X * 4 + 3] <> 0 then
      begin
        HasNonZeroAlpha := True;
        Break;
      end;
    if HasNonZeroAlpha then Break;
  end;
  if not HasNonZeroAlpha then
  begin
    for Y := 0 to H - 1 do
    begin
      DstRow := ABmp.ScanLine[Y];
      for X := 0 to W - 1 do
        DstRow[X * 4 + 3] := 255;
    end;
  end;

  if NeedGeom then
  begin
    CL := EnsureRange(Round(W * EnsureRange(APos.CropL, 0.0, 0.49)), 0, W - 2);
    CT := EnsureRange(Round(H * EnsureRange(APos.CropT, 0.0, 0.49)), 0, H - 2);
    CR := EnsureRange(W - Round(W * EnsureRange(APos.CropR, 0.0, 0.49)), CL + 2, W);
    CB := EnsureRange(H - Round(H * EnsureRange(APos.CropB, 0.0, 0.49)), CT + 2, H);
    Cw := Max(1, CR - CL);
    Ch := Max(1, CB - CT);
    ZoomX := EnsureRange(APos.ZoomX, 0.10, 4.00);
    ZoomY := EnsureRange(APos.ZoomY, 0.10, 4.00);
    PanX  := EnsureRange(APos.PanX, -1.0, 1.0) * (W * 0.5);
    PanY  := EnsureRange(APos.PanY, -1.0, 1.0) * (H * 0.5);
    Rad   := -APos.RotateDeg * (Pi / 180.0);
    CosA  := Cos(Rad);
    SinA  := Sin(Rad);
    Cx    := CL + Cw * 0.5;
    Cy    := CT + Ch * 0.5;

    Tmp := TBitmap.Create;
    try
      Tmp.PixelFormat := pf32bit;
      Tmp.Width := W;
      Tmp.Height := H;
      for Y := 0 to H - 1 do
      begin
        DstRow := Tmp.ScanLine[Y];
        for X := 0 to W - 1 do
        begin
          Dx := (X - W * 0.5 - PanX) / ZoomX;
          Dy := (Y - H * 0.5 - PanY) / ZoomY;
          if APos.MirrorH then
            Dx := -Dx;
          if Abs(APos.RotateDeg) > 0.05 then
          begin
            Rx := Dx * CosA - Dy * SinA;
            Ry := Dx * SinA + Dy * CosA;
          end
          else
          begin
            Rx := Dx;
            Ry := Dy;
          end;
          SrcX := Round(Cx + Rx);
          SrcY := Round(Cy + Ry);
          if (SrcX >= CL) and (SrcX < CR) and (SrcY >= CT) and (SrcY < CB) then
          begin
            SrcRow := ABmp.ScanLine[SrcY];
            DstRow[X * 4 + 0] := SrcRow[SrcX * 4 + 0];
            DstRow[X * 4 + 1] := SrcRow[SrcX * 4 + 1];
            DstRow[X * 4 + 2] := SrcRow[SrcX * 4 + 2];
            DstRow[X * 4 + 3] := SrcRow[SrcX * 4 + 3];
          end
          else
          begin
            DstRow[X * 4 + 0] := 0;
            DstRow[X * 4 + 1] := 0;
            DstRow[X * 4 + 2] := 0;
            DstRow[X * 4 + 3] := 0;
          end;
        end;
      end;
      ABmp.Assign(Tmp);
      ABmp.PixelFormat := pf32bit;
    finally
      Tmp.Free;
    end;
  end;

  if not NeedPixel then Exit;

  if AColor.Enabled then
  begin
    for I := 0 to 255 do
    begin
      LutR[I] := BuildColorLutVal(I, AColor.RedGain,   AColor.Brightness, AColor.Contrast, AColor.Gamma);
      LutG[I] := BuildColorLutVal(I, AColor.GreenGain, AColor.Brightness, AColor.Contrast, AColor.Gamma);
      LutB[I] := BuildColorLutVal(I, AColor.BlueGain,  AColor.Brightness, AColor.Contrast, AColor.Gamma);
    end;
    Sat := EnsureRange(AColor.Saturation, 0.0, 2.0);
  end
  else
  begin
    for I := 0 to 255 do
    begin
      LutR[I] := I;
      LutG[I] := I;
      LutB[I] := I;
    end;
    Sat := 1.0;
  end;

  KeyRgb := ColorToRGB(AKey.ChromaColor);
  KR := GetRValue(KeyRgb);
  KG := GetGValue(KeyRgb);
  KB := GetBValue(KeyRgb);
  Tol := Max(4, AKey.ChromaTolerance) * 3;
  SpillAmt := EnsureRange(AKey.ChromaSpill, 0, 100);

  for Y := 0 to H - 1 do
  begin
    DstRow := ABmp.ScanLine[Y];
    for X := 0 to W - 1 do
    begin
      A := DstRow[X * 4 + 3];
      if A = 0 then
      begin
        DstRow[X * 4 + 0] := 0;
        DstRow[X * 4 + 1] := 0;
        DstRow[X * 4 + 2] := 0;
        Continue;
      end;
      B := LutB[DstRow[X * 4 + 0]];
      G := LutG[DstRow[X * 4 + 1]];
      R := LutR[DstRow[X * 4 + 2]];

      if AColor.Enabled and (Abs(Sat - 1.0) > 0.01) then
      begin
        Luma := (77 * R + 150 * G + 29 * B) shr 8;
        R := EnsureRange(Luma + Round((R - Luma) * Sat), 0, 255);
        G := EnsureRange(Luma + Round((G - Luma) * Sat), 0, 255);
        B := EnsureRange(Luma + Round((B - Luma) * Sat), 0, 255);
      end;

      if AKey.LumaKeyActive then
      begin
        Luma := (77 * R + 150 * G + 29 * B) shr 8;
        if (Luma < AKey.LumaMin) or (Luma > AKey.LumaMax) then
        begin
          R := 0; G := 0; B := 0; A := 0;
        end;
      end;

      if AKey.ChromaActive and (A > 0) then
      begin
        Dist := Abs(R - KR) + Abs(G - KG) + Abs(B - KB);
        if Dist <= Tol then
        begin
          R := 0; G := 0; B := 0; A := 0;
        end
        else if Dist <= Tol + 54 then
        begin
          A := Round(255.0 * ((Dist - Tol) / 54.0));
          R := (R * A) div 255;
          G := (G * A) div 255;
          B := (B * A) div 255;
        end
        else if (SpillAmt > 0) and (KG >= KR) and (KG >= KB) then
        begin
          MaxRB := Max(R, B);
          if G > MaxRB then
            G := G - (((G - MaxRB) * SpillAmt) div 100);
        end;
      end;

      DstRow[X * 4 + 0] := B;
      DstRow[X * 4 + 1] := G;
      DstRow[X * 4 + 2] := R;
      DstRow[X * 4 + 3] := A;
    end;
  end;
end;

procedure AplicarProcessamentoBufferBGRA(DstBits: Pointer; W, H: Integer;
  const AColor: TInputColorAdjust; const AKey: TInputKeyingCfg);

  function BuildLutVal(AIdx: Integer; const AGain, ALift, AContrast, AGamma: Double): Byte;
  var
    V, InvG: Double;
  begin
    V := AIdx / 255.0;
    V := AContrast * (V + ALift * (1.0 - V)) * AGain;
    V := EnsureRange(V, 0.0, 1.0);
    InvG := 1.0 / EnsureRange(AGamma, 0.25, 3.0);
    if Abs(InvG - 1.0) > 0.005 then
      V := Power(V, InvG);
    Result := Byte(EnsureRange(Round(V * 255.0), 0, 255));
  end;

var
  I, TotalPx, KR, KG, KB, Tol, Dist, Luma, R, G, B, MaxRB, SpillAmt: Integer;
  Sat: Double;
  LutR, LutG, LutB: array[0..255] of Byte;
  KeyRgb: Longint;
  P: PByteArray;
begin
  if (DstBits = nil) or (W <= 0) or (H <= 0) then Exit;
  if (not AColor.Enabled) and (not AKey.ChromaActive) and (not AKey.LumaKeyActive) then Exit;

  if AColor.Enabled then
  begin
    for I := 0 to 255 do
    begin
      LutR[I] := BuildLutVal(I, AColor.RedGain,   AColor.Brightness, AColor.Contrast, AColor.Gamma);
      LutG[I] := BuildLutVal(I, AColor.GreenGain, AColor.Brightness, AColor.Contrast, AColor.Gamma);
      LutB[I] := BuildLutVal(I, AColor.BlueGain,  AColor.Brightness, AColor.Contrast, AColor.Gamma);
    end;
    Sat := EnsureRange(AColor.Saturation, 0.0, 2.0);
  end
  else
  begin
    for I := 0 to 255 do
    begin
      LutR[I] := I;
      LutG[I] := I;
      LutB[I] := I;
    end;
    Sat := 1.0;
  end;

  KeyRgb := ColorToRGB(AKey.ChromaColor);
  KR := GetRValue(KeyRgb);
  KG := GetGValue(KeyRgb);
  KB := GetBValue(KeyRgb);
  Tol := Max(4, AKey.ChromaTolerance) * 3;
  SpillAmt := EnsureRange(AKey.ChromaSpill, 0, 100);

  TotalPx := W * H;
  for I := 0 to TotalPx - 1 do
  begin
    P := Pointer(Integer(DstBits) + I * 4);
    B := LutB[P[0]];
    G := LutG[P[1]];
    R := LutR[P[2]];

    if AColor.Enabled and (Abs(Sat - 1.0) > 0.01) then
    begin
      Luma := (77 * R + 150 * G + 29 * B) shr 8;
      R := EnsureRange(Luma + Round((R - Luma) * Sat), 0, 255);
      G := EnsureRange(Luma + Round((G - Luma) * Sat), 0, 255);
      B := EnsureRange(Luma + Round((B - Luma) * Sat), 0, 255);
    end;

    if AKey.LumaKeyActive then
    begin
      Luma := (77 * R + 150 * G + 29 * B) shr 8;
      if (Luma < AKey.LumaMin) or (Luma > AKey.LumaMax) then
      begin
        R := 0; G := 0; B := 0;
      end;
    end;

    if AKey.ChromaActive then
    begin
      Dist := Abs(R - KR) + Abs(G - KG) + Abs(B - KB);
      if Dist <= Tol then
      begin
        R := 0; G := 0; B := 0;
      end
      else if Dist <= Tol + 54 then
      begin
        R := (R * (Dist - Tol)) div 54;
        G := (G * (Dist - Tol)) div 54;
        B := (B * (Dist - Tol)) div 54;
      end
      else if (SpillAmt > 0) and (KG >= KR) and (KG >= KB) then
      begin
        MaxRB := Max(R, B);
        if G > MaxRB then
          G := G - (((G - MaxRB) * SpillAmt) div 100);
      end;
    end;

    P[0] := B;
    P[1] := G;
    P[2] := R;
    P[3] := 255;
  end;
end;

{ TMultiViewCompositor }

class procedure TMultiViewCompositor.CarregarPresetDoBanco(AIdPreset: Integer; out APreset: TMultiViewPreset);
var
  qr: TIB_Query;
  Slot: Integer;
begin
  InitDefaultMultiViewPreset(APreset);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT SLOT_INDICE, ID_MATERIA, VISIVEL, POS_X, POS_Y, LARGURA, ALTURA, ' +
      '       CROP_L, CROP_T, CROP_R, CROP_B, BORDA_COR, BORDA_LARGURA, ' +
      '       CHROMA_ATIVO, CHROMA_COR, CHROMA_TOLERANCIA, ORDEM_Z ' +
      'FROM MULTIVIEW_CAMADAS WHERE ID_PRESET_MV = :P ORDER BY SLOT_INDICE';
    qr.ParamByName('P').AsInteger := AIdPreset;
    try
      qr.Open;
      while not qr.Eof do
      begin
        Slot := qr.FieldByName('SLOT_INDICE').AsInteger;
        if (Slot >= 1) and (Slot <= VMIX_MULTIVIEW_MAX_LAYERS) then
        begin
          with APreset[Slot - 1] do
          begin
            SlotIndex := Slot;
            InputId := qr.FieldByName('ID_MATERIA').AsInteger;
            Enabled := UpperCase(Trim(qr.FieldByName('VISIVEL').AsString)) = 'S';
            PosX := qr.FieldByName('POS_X').AsFloat;
            PosY := qr.FieldByName('POS_Y').AsFloat;
            Width := qr.FieldByName('LARGURA').AsFloat;
            Height := qr.FieldByName('ALTURA').AsFloat;
            CropL := qr.FieldByName('CROP_L').AsFloat;
            CropT := qr.FieldByName('CROP_T').AsFloat;
            CropR := qr.FieldByName('CROP_R').AsFloat;
            CropB := qr.FieldByName('CROP_B').AsFloat;
            BorderColor := TColor(qr.FieldByName('BORDA_COR').AsInteger);
            BorderWidth := qr.FieldByName('BORDA_LARGURA').AsInteger;
            ChromaActive := UpperCase(Trim(qr.FieldByName('CHROMA_ATIVO').AsString)) = 'S';
            ChromaColor := TColor(qr.FieldByName('CHROMA_COR').AsInteger);
            ChromaTolerance := qr.FieldByName('CHROMA_TOLERANCIA').AsInteger;
            ZOrder := qr.FieldByName('ORDEM_Z').AsInteger;
          end;
        end;
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

class procedure TMultiViewCompositor.SalvarPresetNoBanco(AIdPreset: Integer;
  const ANomePreset: string; const APreset: TMultiViewPreset);
var
  qr: TIB_Query;
  I, NovoId: Integer;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    try
      qr.SQL.Text := 'DELETE FROM MULTIVIEW_CAMADAS WHERE ID_PRESET_MV = :P';
      qr.ParamByName('P').AsInteger := AIdPreset;
      qr.ExecSQL;

      qr.SQL.Text :=
        'INSERT INTO MULTIVIEW_CAMADAS (ID_CAMADA, ID_PRESET_MV, NOME_PRESET, SLOT_INDICE, ID_MATERIA, ' +
        '  VISIVEL, POS_X, POS_Y, LARGURA, ALTURA, CROP_L, CROP_T, CROP_R, CROP_B, ' +
        '  BORDA_COR, BORDA_LARGURA, CHROMA_ATIVO, CHROMA_COR, CHROMA_TOLERANCIA, ORDEM_Z) ' +
        'VALUES (:IDC, :IDP, :NP, :SL, :IDM, :VIS, :PX, :PY, :LW, :LH, :CL, :CT, :CR, :CB, :BC, :BW, :CA, :CC, :CTOL, :OZ)';

      for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
      begin
        NovoId := dmDados.ObterProximoID('GEN_MULTIVIEW_CAMADAS_ID');
        qr.ParamByName('IDC').AsInteger := NovoId;
        qr.ParamByName('IDP').AsInteger := AIdPreset;
        qr.ParamByName('NP').AsString := Copy(Trim(ANomePreset), 1, 80);
        qr.ParamByName('SL').AsInteger := I + 1;
        qr.ParamByName('IDM').AsInteger := APreset[I].InputId;
        if APreset[I].Enabled then qr.ParamByName('VIS').AsString := 'S' else qr.ParamByName('VIS').AsString := 'N';
        qr.ParamByName('PX').AsFloat := APreset[I].PosX;
        qr.ParamByName('PY').AsFloat := APreset[I].PosY;
        qr.ParamByName('LW').AsFloat := APreset[I].Width;
        qr.ParamByName('LH').AsFloat := APreset[I].Height;
        qr.ParamByName('CL').AsFloat := APreset[I].CropL;
        qr.ParamByName('CT').AsFloat := APreset[I].CropT;
        qr.ParamByName('CR').AsFloat := APreset[I].CropR;
        qr.ParamByName('CB').AsFloat := APreset[I].CropB;
        qr.ParamByName('BC').AsInteger := Integer(APreset[I].BorderColor);
        qr.ParamByName('BW').AsInteger := APreset[I].BorderWidth;
        if APreset[I].ChromaActive then qr.ParamByName('CA').AsString := 'S' else qr.ParamByName('CA').AsString := 'N';
        qr.ParamByName('CC').AsInteger := Integer(APreset[I].ChromaColor);
        qr.ParamByName('CTOL').AsInteger := APreset[I].ChromaTolerance;
        qr.ParamByName('OZ').AsInteger := APreset[I].ZOrder;
        qr.ExecSQL;
      end;
      dmDados.IB_Transaction1.CommitRetaining;
    except
    end;
  finally
    qr.Free;
  end;
end;

class procedure TMultiViewCompositor.ListarPresetsNoBanco(ALista, AIds: TStrings);
var
  qr: TIB_Query;
begin
  if ALista <> nil then ALista.Clear;
  if AIds <> nil then AIds.Clear;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT DISTINCT ID_PRESET_MV, NOME_PRESET ' +
      'FROM MULTIVIEW_CAMADAS ' +
      'ORDER BY ID_PRESET_MV';
    try
      qr.Open;
      while not qr.Eof do
      begin
        if AIds <> nil then
          AIds.Add(IntToStr(qr.FieldByName('ID_PRESET_MV').AsInteger));
        if ALista <> nil then
          ALista.Add(Format('#%d - %s', [qr.FieldByName('ID_PRESET_MV').AsInteger,
            Trim(qr.FieldByName('NOME_PRESET').AsString)]));
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

class procedure TMultiViewCompositor.ExcluirPresetNoBanco(AIdPreset: Integer);
var
  qr: TIB_Query;
begin
  if (AIdPreset <= 1) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'DELETE FROM MULTIVIEW_CAMADAS WHERE ID_PRESET_MV = :P';
    qr.ParamByName('P').AsInteger := AIdPreset;
    try
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    except
    end;
  finally
    qr.Free;
  end;
end;

class procedure TMultiViewCompositor.RenderizarParaBitmap(ABmp: TBitmap; const APreset: TMultiViewPreset;
  ACamadasBitmaps: array of TBitmap; const ALegendas: array of string);
var
  W, H, I, J, K, TmpOrd, SrcIdx, CropW, CropH, DstW, DstH: Integer;
  DstR, SrcR, TxtR: TRect;
  SrcBmp, CropBmp: TBitmap;
  Leg: string;
  Order: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of Integer;
  hDib: HBITMAP;
  pBits: Pointer;
  MemDC: HDC;
  OldObj: HGDIOBJ;
  BF: TBlendFunction;
begin
  if (ABmp = nil) or (ABmp.Width <= 0) or (ABmp.Height <= 0) then Exit;
  W := ABmp.Width;
  H := ABmp.Height;
  ABmp.Canvas.Brush.Color := RGB(9, 13, 24);
  ABmp.Canvas.FillRect(Rect(0, 0, W, H));

  for K := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
    Order[K] := K;
  for K := 1 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    TmpOrd := Order[K];
    J := K - 1;
    while (J >= 0) and (APreset[Order[J]].ZOrder > APreset[TmpOrd].ZOrder) do
    begin
      Order[J + 1] := Order[J];
      Dec(J);
    end;
    Order[J + 1] := TmpOrd;
  end;

  for K := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    I := Order[K];
    if not APreset[I].Enabled then Continue;
    DstR.Left   := Round(W * EnsureRange(APreset[I].PosX, 0.0, 0.95));
    DstR.Top    := Round(H * EnsureRange(APreset[I].PosY, 0.0, 0.95));
    DstW := Max(24, Round(W * EnsureRange(APreset[I].Width, 0.05, 1.0)));
    DstH := Max(18, Round(H * EnsureRange(APreset[I].Height, 0.05, 1.0)));
    DstR.Right  := DstR.Left + DstW;
    DstR.Bottom := DstR.Top  + DstH;

    SrcBmp := nil;
    SrcIdx := I;
    if (SrcIdx <= High(ACamadasBitmaps)) then
      SrcBmp := ACamadasBitmaps[SrcIdx];

    if (SrcBmp <> nil) and (SrcBmp.Width > 0) and (SrcBmp.Height > 0) then
    begin
      SrcR.Left   := Round(SrcBmp.Width  * EnsureRange(APreset[I].CropL, 0.0, 0.45));
      SrcR.Top    := Round(SrcBmp.Height * EnsureRange(APreset[I].CropT, 0.0, 0.45));
      SrcR.Right  := SrcBmp.Width  - Round(SrcBmp.Width  * EnsureRange(APreset[I].CropR, 0.0, 0.45));
      SrcR.Bottom := SrcBmp.Height - Round(SrcBmp.Height * EnsureRange(APreset[I].CropB, 0.0, 0.45));
      CropW := SrcR.Right - SrcR.Left;
      CropH := SrcR.Bottom - SrcR.Top;
      if (CropW > 0) and (CropH > 0) then
      begin
        if APreset[I].ChromaActive then
        begin
          CropBmp := TBitmap.Create;
          try
            CropBmp.PixelFormat := pf24bit;
            CropBmp.Width := CropW;
            CropBmp.Height := CropH;
            CropBmp.Canvas.CopyRect(Rect(0, 0, CropW, CropH), SrcBmp.Canvas, SrcR);
            ChromaKeyBitmapToDib32(CropBmp, DstW, DstH, APreset[I].ChromaColor,
              APreset[I].ChromaTolerance, hDib, pBits);
            if hDib <> 0 then
            try
              MemDC := CreateCompatibleDC(ABmp.Canvas.Handle);
              if MemDC <> 0 then
              try
                OldObj := SelectObject(MemDC, hDib);
                BF.BlendOp := AC_SRC_OVER;
                BF.BlendFlags := 0;
                BF.SourceConstantAlpha := 255;
                BF.AlphaFormat := AC_SRC_ALPHA;
                Windows.AlphaBlend(ABmp.Canvas.Handle, DstR.Left, DstR.Top, DstW, DstH,
                  MemDC, 0, 0, DstW, DstH, BF);
                SelectObject(MemDC, OldObj);
              finally
                DeleteDC(MemDC);
              end;
            finally
              DeleteObject(hDib);
            end;
          finally
            CropBmp.Free;
          end;
        end
        else
        begin
          SetStretchBltMode(ABmp.Canvas.Handle, HALFTONE);
          ABmp.Canvas.CopyRect(DstR, SrcBmp.Canvas, SrcR);
        end;
      end;
    end
    else
    begin
      ABmp.Canvas.Brush.Color := RGB(24, 34, 56);
      ABmp.Canvas.FillRect(DstR);
      Leg := Format('Camada %d', [I + 1]);
      if I <= High(ALegendas) then
        if Trim(ALegendas[I]) <> '' then Leg := ALegendas[I];
      ABmp.Canvas.Font.Color := RGB(148, 163, 184);
      ABmp.Canvas.Font.Name := 'Segoe UI';
      ABmp.Canvas.Font.Size := 10;
      ABmp.Canvas.Brush.Style := bsClear;
      TxtR := DstR;
      DrawText(ABmp.Canvas.Handle, PChar(Leg), -1, TxtR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    if APreset[I].BorderWidth > 0 then
    begin
      ABmp.Canvas.Brush.Style := bsClear;
      ABmp.Canvas.Pen.Color := APreset[I].BorderColor;
      ABmp.Canvas.Pen.Width := APreset[I].BorderWidth;
      ABmp.Canvas.Rectangle(DstR);
    end;
  end;
end;

initialization
  InitializeCriticalSection(G_StingerLock);
  G_StingerLockReady := True;

finalization
  LimparCacheStinger;
  if G_StingerLockReady then
  begin
    G_StingerLockReady := False;
    DeleteCriticalSection(G_StingerLock);
  end;

end.
