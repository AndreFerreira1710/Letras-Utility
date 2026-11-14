unit uDirectShowPlayer;

{==============================================================================
  Letras Utility - vMix Pro Broadcast GPU Media Engine (In-Process)
  Arquitetura Hibrida de Alta Performance:
    1) Pipeline Primario: Microsoft Media Foundation GPU (mfplay.dll / DXVA2 / EVR)
       Decodificacao nativa por hardware para MP4 (H.264/HEVC/AAC), MOV, M4V,
       MKV, AVI, WMV, MP3, WAV sem processos externos e sem codecs de terceiros.
    2) Pipeline Secundario: DirectShow Enhanced Video Renderer (evr.dll / quartz.dll)
       Com suporte a IMFVideoDisplayControl na GPU e fallback VMR/VideoWindow.
  Recursos vMix Pro nativos:
    - Multi-instancia simultanea (Preview + Program + Telao + Overlays PIP)
    - Controle de Velocidade / Slow-Motion (0.25x a 2.0x) via SetRate
    - Avanco Quadro a Quadro (FrameStep)
    - Pontos de Corte Mark In / Mark Out em tempo real com Loop de trecho
    - Captura de Frame em Bitmap para Transicoes Reais (Crossfade / Wipe)
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ActiveX;

const
  { GUIDs DirectShow (quartz.dll) }
  CLSID_FilterGraph: TGUID = '{E436EBB3-524F-11CE-9F53-0020AF0BA770}';
  CLSID_EnhancedVideoRenderer: TGUID = '{FA10746C-9B63-4B6C-BC49-FC300EA5F256}';

  IID_IBaseFilter:   TGUID = '{56A86895-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IGraphBuilder: TGUID = '{56A868A9-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IMediaControl: TGUID = '{56A868B1-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IMediaEvent:   TGUID = '{56A868B6-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IMediaEventEx: TGUID = '{56A868C0-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IMediaSeeking: TGUID = '{56A868B9-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IVideoWindow:  TGUID = '{56A868B4-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IBasicAudio:   TGUID = '{56A868B3-0AD4-11CE-B03A-0020AF0BA770}';
  IID_IBasicVideo:   TGUID = '{56A868B5-0AD4-11CE-B03A-0020AF0BA770}';

  { GUIDs EVR / Media Foundation }
  IID_IMFGetService: TGUID = '{FA993888-4383-415A-A930-DD472A8CF6F7}';
  IID_IMFVideoDisplayControl: TGUID = '{A490B1E4-AB84-4D31-A1B2-181E03B1077A}';
  MR_VIDEO_RENDER_SERVICE: TGUID = '{1092A86C-AB1A-459A-A336-831FBC4D11FF}';

  IID_IMFPMediaPlayer: TGUID = '{A714590A-58AF-430A-85BF-44F5EC838D85}';
  IID_IMFPMediaItem: TGUID = '{90EB3E6B-ECBF-45CC-B1DA-C6FE3EA70D57}';
  IID_IMFPMediaPlayerCallback: TGUID = '{766C8FFB-5FDB-4FEA-A28D-B912996F51BD}';
  MFP_POSITIONTYPE_100NS: TGUID = '{00000000-0000-0000-0000-000000000000}';

  TIME_FORMAT_MEDIA_TIME: TGUID = '{7B78FC04-8C76-11CF-BC3C-00AA00AC74F6}';

  { Constantes de VideoWindow }
  WS_CHILD_CLIP = WS_CHILD or WS_CLIPSIBLINGS or WS_CLIPCHILDREN;

  { Constantes de Aspect Ratio EVR / MFPlay }
  MFVideoARMode_None            = $00000000;
  MFVideoARMode_PreservePicture = $00000001;
  MFVideoARMode_PreservePixel   = $00000002;

  { Estados MFPlay }
  MFP_MEDIAPLAYER_STATE_EMPTY    = 0;
  MFP_MEDIAPLAYER_STATE_STOPPED  = 1;
  MFP_MEDIAPLAYER_STATE_PLAYING  = 2;
  MFP_MEDIAPLAYER_STATE_PAUSED   = 3;
  MFP_MEDIAPLAYER_STATE_SHUTDOWN = 4;

  { Eventos MFPlay }
  MFP_EVENT_TYPE_PLAY               = 0;
  MFP_EVENT_TYPE_PAUSE              = 1;
  MFP_EVENT_TYPE_STOP               = 2;
  MFP_EVENT_TYPE_POSITION_SET       = 3;
  MFP_EVENT_TYPE_RATE_SET           = 4;
  MFP_EVENT_TYPE_MEDIAITEM_CREATED  = 5;
  MFP_EVENT_TYPE_MEDIAITEM_SET      = 6;
  MFP_EVENT_TYPE_FRAME_STEP         = 7;
  MFP_EVENT_TYPE_MEDIAITEM_CLEARED  = 8;
  MFP_EVENT_TYPE_MF                 = 9;
  MFP_EVENT_TYPE_ERROR              = 10;
  MFP_EVENT_TYPE_PLAYBACK_ENDED     = 11;

  { Constantes de Seeking DirectShow }
  AM_SEEKING_NoPositioning          = $00;
  AM_SEEKING_AbsolutePositioning    = $01;
  AM_SEEKING_RelativePositioning    = $02;
  AM_SEEKING_IncrementalPositioning = $03;
  AM_SEEKING_SeekToKeyFrame         = $04;
  AM_SEEKING_ReturnTime             = $08;

  { Eventos DirectShow }
  EC_COMPLETE   = $0001;
  EC_USERABORT  = $0002;
  EC_ERRORABORT = $0003;

  { Tipos PROPVARIANT }
  VT_EMPTY = 0;
  VT_I8    = 20;
  VT_UI8   = 21;

type
  PPropVariant = ^TPropVariant;
  TPropVariant = packed record
    vt: Word;
    wReserved1: Word;
    wReserved2: Word;
    wReserved3: Word;
    hVal: Int64;
  end;

  OAFilterState = (State_Stopped, State_Paused, State_Running);

  IGraphBuilder = interface(IUnknown)
    ['{56A868A9-0AD4-11CE-B03A-0020AF0BA770}']
    function AddFilter(pFilter: IUnknown; pName: PWideChar): HResult; stdcall;
    function RemoveFilter(pFilter: IUnknown): HResult; stdcall;
    function EnumFilters(out ppEnum: IUnknown): HResult; stdcall;
    function FindFilterByName(pName: PWideChar; out ppFilter: IUnknown): HResult; stdcall;
    function ConnectDirect(ppinOut, ppinIn: IUnknown; const pmt: Pointer): HResult; stdcall;
    function Reconnect(ppin: IUnknown): HResult; stdcall;
    function Disconnect(ppin: IUnknown): HResult; stdcall;
    function SetDefaultSyncSource: HResult; stdcall;
    function Connect(ppinOut, ppinIn: IUnknown): HResult; stdcall;
    function Render(ppinOut: IUnknown): HResult; stdcall;
    function RenderFile(lpwstrFile: PWideChar; lpwstrPlayList: PWideChar): HResult; stdcall;
    function AddSourceFilter(lpwstrFileName, lpwstrFilterName: PWideChar; out ppFilter: IUnknown): HResult; stdcall;
    function SetLogFile(hFile: THandle): HResult; stdcall;
    function Abort: HResult; stdcall;
    function ShouldOperationContinue: HResult; stdcall;
  end;

  IMediaControl = interface(IDispatch)
    ['{56A868B1-0AD4-11CE-B03A-0020AF0BA770}']
    function Run: HResult; stdcall;
    function Pause: HResult; stdcall;
    function Stop: HResult; stdcall;
    function GetState(msTimeout: Longint; out pfs: OAFilterState): HResult; stdcall;
    function RenderFile(const strFilename: WideString): HResult; stdcall;
    function AddSourceFilter(const strFilename: WideString; out ppUnk: IDispatch): HResult; stdcall;
    function Get_FilterCollection(out ppUnk: IDispatch): HResult; stdcall;
    function Get_RegFilterCollection(out ppUnk: IDispatch): HResult; stdcall;
    function StopWhenReady: HResult; stdcall;
  end;

  IMediaEvent = interface(IDispatch)
    ['{56A868B6-0AD4-11CE-B03A-0020AF0BA770}']
    function GetEventHandle(out hEvent: THandle): HResult; stdcall;
    function GetEvent(out lEventCode: Longint; out lParam1, lParam2: Longint; msTimeout: Longint): HResult; stdcall;
    function WaitForCompletion(msTimeout: Longint; out pEvCode: Longint): HResult; stdcall;
    function CancelDefaultHandling(lEvCode: Longint): HResult; stdcall;
    function RestoreDefaultHandling(lEvCode: Longint): HResult; stdcall;
    function FreeEventParams(lEvCode: Longint; lParam1, lParam2: Longint): HResult; stdcall;
  end;

  IMediaEventEx = interface(IMediaEvent)
    ['{56A868C0-0AD4-11CE-B03A-0020AF0BA770}']
    function SetNotifyWindow(hwnd: HWND; lMsg: Longint; lInstanceData: Longint): HResult; stdcall;
    function SetNotifyFlags(lNoNotifyFlags: Longint): HResult; stdcall;
    function GetNotifyFlags(out lplNoNotifyFlags: Longint): HResult; stdcall;
  end;

  IMediaSeeking = interface(IUnknown)
    ['{56A868B9-0AD4-11CE-B03A-0020AF0BA770}']
    function GetCapabilities(out pCapabilities: DWORD): HResult; stdcall;
    function CheckCapabilities(var pCapabilities: DWORD): HResult; stdcall;
    function IsFormatSupported(const pFormat: TGUID): HResult; stdcall;
    function QueryPreferredFormat(out pFormat: TGUID): HResult; stdcall;
    function GetTimeFormat(out pFormat: TGUID): HResult; stdcall;
    function IsUsingTimeFormat(const pFormat: TGUID): HResult; stdcall;
    function SetTimeFormat(const pFormat: TGUID): HResult; stdcall;
    function GetDuration(out pDuration: Int64): HResult; stdcall;
    function GetStopPosition(out pStop: Int64): HResult; stdcall;
    function GetCurrentPosition(out pCurrent: Int64): HResult; stdcall;
    function ConvertTimeFormat(out pTarget: Int64; const pTargetFormat: TGUID;
      Source: Int64; const pSourceFormat: TGUID): HResult; stdcall;
    function SetPositions(var pCurrent: Int64; dwCurrentFlags: DWORD;
      var pStop: Int64; dwStopFlags: DWORD): HResult; stdcall;
    function GetPositions(out pCurrent, pStop: Int64): HResult; stdcall;
    function GetAvailable(out pEarliest, pLatest: Int64): HResult; stdcall;
    function SetRate(dRate: Double): HResult; stdcall;
    function GetRate(out pdRate: Double): HResult; stdcall;
    function GetPreroll(out pllPreroll: Int64): HResult; stdcall;
  end;

  IVideoWindow = interface(IDispatch)
    ['{56A868B4-0AD4-11CE-B03A-0020AF0BA770}']
    function Set_Caption(const strCaption: WideString): HResult; stdcall;
    function Get_Caption(out strCaption: WideString): HResult; stdcall;
    function Set_WindowStyle(WindowStyle: Longint): HResult; stdcall;
    function Get_WindowStyle(out WindowStyle: Longint): HResult; stdcall;
    function Set_WindowStyleEx(WindowStyleEx: Longint): HResult; stdcall;
    function Get_WindowStyleEx(out WindowStyleEx: Longint): HResult; stdcall;
    function Set_AutoShow(AutoShow: Longint): HResult; stdcall;
    function Get_AutoShow(out AutoShow: Longint): HResult; stdcall;
    function Set_WindowState(WindowState: Longint): HResult; stdcall;
    function Get_WindowState(out WindowState: Longint): HResult; stdcall;
    function Set_BackgroundPalette(BackgroundPalette: Longint): HResult; stdcall;
    function Get_BackgroundPalette(out BackgroundPalette: Longint): HResult; stdcall;
    function Set_Visible(Visible: Longint): HResult; stdcall;
    function Get_Visible(out Visible: Longint): HResult; stdcall;
    function Set_Left(Left: Longint): HResult; stdcall;
    function Get_Left(out Left: Longint): HResult; stdcall;
    function Set_Width(Width: Longint): HResult; stdcall;
    function Get_Width(out Width: Longint): HResult; stdcall;
    function Set_Top(Top: Longint): HResult; stdcall;
    function Get_Top(out Top: Longint): HResult; stdcall;
    function Set_Height(Height: Longint): HResult; stdcall;
    function Get_Height(out Height: Longint): HResult; stdcall;
    function Set_Owner(Owner: HWND): HResult; stdcall;
    function Get_Owner(out Owner: HWND): HResult; stdcall;
    function Set_MessageDrain(Drain: HWND): HResult; stdcall;
    function Get_MessageDrain(out Drain: HWND): HResult; stdcall;
    function Get_BorderColor(out Color: Longint): HResult; stdcall;
    function Set_BorderColor(Color: Longint): HResult; stdcall;
    function Get_FullScreenMode(out FullScreenMode: Longint): HResult; stdcall;
    function Set_FullScreenMode(FullScreenMode: Longint): HResult; stdcall;
    function SetWindowForeground(Focus: Longint): HResult; stdcall;
    function NotifyOwnerMessage(hwnd: HWND; uMsg: UINT; wParam: WPARAM; lParam: LPARAM): HResult; stdcall;
    function SetWindowPosition(Left, Top, Width, Height: Longint): HResult; stdcall;
    function GetWindowPosition(out Left, Top, Width, Height: Longint): HResult; stdcall;
    function GetMinIdealImageSize(out Width, Height: Longint): HResult; stdcall;
    function GetMaxIdealImageSize(out Width, Height: Longint): HResult; stdcall;
    function RestoreSymbolPalette: HResult; stdcall;
  end;

  IBasicAudio = interface(IDispatch)
    ['{56A868B3-0AD4-11CE-B03A-0020AF0BA770}']
    function Set_Volume(lVolume: Longint): HResult; stdcall;
    function Get_Volume(out lVolume: Longint): HResult; stdcall;
    function Set_Balance(lBalance: Longint): HResult; stdcall;
    function Get_Balance(out lBalance: Longint): HResult; stdcall;
  end;

  IMFGetService = interface(IUnknown)
    ['{FA993888-4383-415A-A930-DD472A8CF6F7}']
    function GetService(const guidService: TGUID; const riid: TGUID; out ppvObject): HResult; stdcall;
  end;

  IMFVideoDisplayControl = interface(IUnknown)
    ['{A490B1E4-AB84-4D31-A1B2-181E03B1077A}']
    function GetNativeVideoSize(pszVideo, pszARVideo: PSize): HResult; stdcall;
    function GetIdealVideoSize(pszMin, pszMax: PSize): HResult; stdcall;
    function SetVideoPosition(pnrcSource: Pointer; prcDest: PRect): HResult; stdcall;
    function GetVideoPosition(pnrcSource: Pointer; prcDest: PRect): HResult; stdcall;
    function SetAspectRatioMode(dwAspectRatioMode: DWORD): HResult; stdcall;
    function GetAspectRatioMode(out pdwAspectRatioMode: DWORD): HResult; stdcall;
    function SetVideoWindow(hwndVideo: HWND): HResult; stdcall;
    function GetVideoWindow(out phwndVideo: HWND): HResult; stdcall;
    function RepaintVideo: HResult; stdcall;
    function GetCurrentImage(pBih: PBitmapInfoHeader; out pDib: PByte; out pcbDib: DWORD; pTimeStamp: PInt64): HResult; stdcall;
    function SetBorderColor(Clr: COLORREF): HResult; stdcall;
    function GetBorderColor(out pClr: COLORREF): HResult; stdcall;
    function SetRenderingPrefs(dwRenderFlags: DWORD): HResult; stdcall;
    function GetRenderingPrefs(out pdwRenderFlags: DWORD): HResult; stdcall;
    function SetFullscreen(fFullscreen: BOOL): HResult; stdcall;
    function GetFullscreen(out pfFullscreen: BOOL): HResult; stdcall;
  end;

  IMFPMediaPlayer = interface;
  IMFPMediaItem = interface;

  IMFPMediaPlayer = interface(IUnknown)
    ['{A714590A-58AF-430A-85BF-44F5EC838D85}']
    function Play: HResult; stdcall;
    function Pause: HResult; stdcall;
    function Stop: HResult; stdcall;
    function FrameStep: HResult; stdcall;
    function SetPosition(const guidPositionType: TGUID; const pvPositionValue: TPropVariant): HResult; stdcall;
    function GetPosition(const guidPositionType: TGUID; out pvPositionValue: TPropVariant): HResult; stdcall;
    function GetDuration(const guidPositionType: TGUID; out pvDurationValue: TPropVariant): HResult; stdcall;
    function SetRate(flRate: Single): HResult; stdcall;
    function GetRate(out pflRate: Single): HResult; stdcall;
    function GetSupportedRates(fForwardDirection: BOOL; out pflSlowestRate, pflFastestRate: Single): HResult; stdcall;
    function GetState(out peState: DWORD): HResult; stdcall;
    function CreateMediaItemFromURL(pwszURL: PWideChar; fSync: BOOL; dwUserData: DWORD; out ppMediaItem: IMFPMediaItem): HResult; stdcall;
    function CreateMediaItemFromObject(pIUnknownObj: IUnknown; fSync: BOOL; dwUserData: DWORD; out ppMediaItem: IMFPMediaItem): HResult; stdcall;
    function SetMediaItem(pIMFPMediaItem: IMFPMediaItem): HResult; stdcall;
    function ClearMediaItem: HResult; stdcall;
    function GetMediaItem(out ppIMFPMediaItem: IMFPMediaItem): HResult; stdcall;
    function GetVolume(out pflVolume: Single): HResult; stdcall;
    function SetVolume(flVolume: Single): HResult; stdcall;
    function GetBalance(out pflBalance: Single): HResult; stdcall;
    function SetBalance(flBalance: Single): HResult; stdcall;
    function GetMute(out pfMute: BOOL): HResult; stdcall;
    function SetMute(fMute: BOOL): HResult; stdcall;
    function GetNativeVideoSize(pszVideo, pszARVideo: PSize): HResult; stdcall;
    function GetIdealVideoSize(pszMin, pszMax: PSize): HResult; stdcall;
    function SetVideoSourceRect(pnrcSource: Pointer): HResult; stdcall;
    function GetVideoSourceRect(pnrcSource: Pointer): HResult; stdcall;
    function SetAspectRatioMode(dwAspectRatioMode: DWORD): HResult; stdcall;
    function GetAspectRatioMode(out pdwAspectRatioMode: DWORD): HResult; stdcall;
    function GetVideoWindow(out phwndVideo: HWND): HResult; stdcall;
    function UpdateVideo: HResult; stdcall;
    function SetBorderColor(Clr: COLORREF): HResult; stdcall;
    function GetBorderColor(out pClr: COLORREF): HResult; stdcall;
    function InsertEffect(pEffect: IUnknown; fOptional: BOOL): HResult; stdcall;
    function RemoveEffect(pEffect: IUnknown): HResult; stdcall;
    function RemoveAllEffects: HResult; stdcall;
    function Shutdown: HResult; stdcall;
  end;

  IMFPMediaItem = interface(IUnknown)
    ['{90EB3E6B-ECBF-45CC-B1DA-C6FE3EA70D57}']
    function GetMediaPlayer(out ppMediaPlayer: IMFPMediaPlayer): HResult; stdcall;
    function GetURL(out ppwszURL: PWideChar): HResult; stdcall;
    function GetObject(out ppIUnknown: IUnknown): HResult; stdcall;
    function GetUserData(out pdwUserData: DWORD): HResult; stdcall;
    function SetUserData(dwUserData: DWORD): HResult; stdcall;
    function GetStartStopPosition(pguidStartPositionType: PGUID; pvStartValue: PPropVariant;
      pguidStopPositionType: PGUID; pvStopValue: PPropVariant): HResult; stdcall;
    function SetStartStopPosition(pguidStartPositionType: PGUID; pvStartValue: PPropVariant;
      pguidStopPositionType: PGUID; pvStopValue: PPropVariant): HResult; stdcall;
    function HasVideo(pfHasVideo, pfSelected: PBOOL): HResult; stdcall;
    function HasAudio(pfHasAudio, pfSelected: PBOOL): HResult; stdcall;
    function IsProtected(out pfProtected: BOOL): HResult; stdcall;
    function GetDuration(const guidPositionType: TGUID; out pvDurationValue: TPropVariant): HResult; stdcall;
    function GetNumberOfStreams(out pdwStreamCount: DWORD): HResult; stdcall;
    function GetStreamSelection(dwStreamIndex: DWORD; out pfEnabled: BOOL): HResult; stdcall;
    function SetStreamSelection(dwStreamIndex: DWORD; fEnabled: BOOL): HResult; stdcall;
    function GetStreamAttribute(dwStreamIndex: DWORD; const guidMFAttribute: TGUID; out pvValue: TPropVariant): HResult; stdcall;
    function GetPresentationAttribute(const guidMFAttribute: TGUID; out pvValue: TPropVariant): HResult; stdcall;
    function GetCharacteristics(out pCharacteristics: DWORD): HResult; stdcall;
    function SetStreamSink(dwStreamIndex: DWORD; pMediaSink: IUnknown): HResult; stdcall;
    function GetMetadata(out ppMetadataStore: IUnknown): HResult; stdcall;
  end;

  PMFPEventHeader = ^TMFPEventHeader;
  TMFPEventHeader = packed record
    eEventType: DWORD;
    hrEvent: HResult;
    pMediaPlayer: IMFPMediaPlayer;
    eState: DWORD;
    pPropertyStore: IUnknown;
  end;

  IMFPMediaPlayerCallback = interface(IUnknown)
    ['{766C8FFB-5FDB-4FEA-A28D-B912996F51BD}']
    procedure OnMediaPlayerEvent(pEventHeader: PMFPEventHeader); stdcall;
  end;

  TDirectShowState = (dssNone, dssStopped, dssPaused, dssRunning);
  TVMixPlayerBackend = (vpbAutoGPU, vpbMediaFoundationGPU, vpbDirectShowEVR);

  TDirectShowPlayer = class;

  { Callback COM interno para eventos assincronos do Media Foundation }
  TMFPlayerCallback = class(TInterfacedObject, IMFPMediaPlayerCallback)
  private
    FOwner: TDirectShowPlayer;
  public
    constructor Create(AOwner: TDirectShowPlayer);
    procedure OnMediaPlayerEvent(pEventHeader: PMFPEventHeader); stdcall;
  end;

  { Engine Principal de Video vMix Pro (Media Foundation GPU + DirectShow EVR) }
  TDirectShowPlayer = class
  private
    { Pipeline 1: Media Foundation GPU (mfplay.dll) }
    FMFPlayer: IMFPMediaPlayer;
    FMFItem: IMFPMediaItem;
    FMFCallback: IMFPMediaPlayerCallback;
    FUsandoMF: Boolean;
    FMFItemReady: Boolean;
    FMFError: Boolean;
    FPendingPlay: Boolean;
    FPendingSeekSeg: Double;
    FFimDeMidiaDetectado: Boolean;

    { Pipeline 2: DirectShow EVR / VMR (evr.dll + quartz.dll) }
    FGraph: IGraphBuilder;
    FEvrFilter: IUnknown;
    FEvrDisplay: IMFVideoDisplayControl;
    FMediaControl: IMediaControl;
    FMediaSeeking: IMediaSeeking;
    FMediaEvent: IMediaEventEx;
    FVideoWindow: IVideoWindow;
    FBasicAudio: IBasicAudio;

    { Estado e Configuracoes vMix Pro }
    FBackendPreferido: TVMixPlayerBackend;
    FCaminho: string;
    FParentHwnd: HWND;
    FLastWidth: Integer;
    FLastHeight: Integer;
    FIsLiveCapture: Boolean;
    FCarregado: Boolean;
    FEstaTocando: Boolean;
    FLoop: Boolean;
    FMudo: Boolean;
    FVolumeLinear: Integer; { 0 a 100 }
    FRate: Double;          { 0.25 a 2.0 }
    FMarkInSeg: Double;     { Ponto de Entrada }
    FMarkOutSeg: Double;    { Ponto de Saida (0 = ate o fim) }
    FDuracaoCacheSeg: Double;

    function LinearParaDecibels(Vol: Integer): Longint;
    procedure LimparInterfaces;
    function TentarCarregarMediaFoundation(const ACaminho: string; AParentHwnd: HWND): Boolean;
    function TentarCarregarDirectShowEVR(const ACaminho: string; AParentHwnd: HWND): Boolean;
    procedure ProcessarEventoMF(pEventHeader: PMFPEventHeader);
    procedure SincronizarViewportSeNecessario;
  public
    constructor Create;
    destructor Destroy; override;

    function CarregarArquivo(const ACaminho: string; AParentHwnd: HWND): Boolean;
    function CarregarCameraDirectShow(const ADeviceSpec: string; AParentHwnd: HWND): Boolean;
    function ObterDuracaoFFprobe(const ACaminho: string): Double;
    procedure Fechar;

    procedure Play;
    procedure Pause;
    procedure Stop;
    procedure Reiniciar;
    procedure FrameStep;

    procedure Redimensionar(Width, Height: Integer);
    procedure Reposicionar(Left, Top, Width, Height: Integer);

    function GetPosicaoSeg: Double;
    procedure SetPosicaoSeg(Segundos: Double);
    function GetDuracaoSeg: Double;

    procedure SetVolume(Vol0a100: Integer);
    procedure SetMudo(Ativo: Boolean);
    procedure SetLoop(Ativo: Boolean);
    procedure SetRate(ARate: Double);
    function GetRate: Double;
    procedure ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);

    function CapturarFrame(ABitmap: TBitmap): Boolean;
    function VerificarFimDeMidia: Boolean;
    function GetEstado: TDirectShowState;
    function NomeEngineAtiva: string;

    property BackendPreferido: TVMixPlayerBackend read FBackendPreferido write FBackendPreferido;
    property Caminho: string read FCaminho;
    property Carregado: Boolean read FCarregado;
    property IsLiveCapture: Boolean read FIsLiveCapture;
    property EstaTocando: Boolean read FEstaTocando;
    property Loop: Boolean read FLoop write SetLoop;
    property Mudo: Boolean read FMudo write SetMudo;
    property Volume: Integer read FVolumeLinear write SetVolume;
    property Rate: Double read FRate write SetRate;
    property MarkInSeg: Double read FMarkInSeg write FMarkInSeg;
    property MarkOutSeg: Double read FMarkOutSeg write FMarkOutSeg;
  end;

implementation

uses
  Math, uCaptureDevice, udmDados;

type
  TMFPCreateMediaPlayerProc = function(
    pwszURL: PWideChar;
    fStartPlayback: BOOL;
    creationOptions: DWORD;
    pCallback: IMFPMediaPlayerCallback;
    hWnd: HWND;
    out ppMediaPlayer: IMFPMediaPlayer
  ): HResult; stdcall;

var
  G_MFPlayHandle: HMODULE = 0;
  G_MFPCreateMediaPlayer: TMFPCreateMediaPlayerProc = nil;
  G_MFPlayTentado: Boolean = False;

function GarantirMFPlayDLL: Boolean;
begin
  if not G_MFPlayTentado then
  begin
    G_MFPlayTentado := True;
    G_MFPlayHandle := GetModuleHandle('mfplay.dll');
    if G_MFPlayHandle = 0 then
      G_MFPlayHandle := LoadLibrary('mfplay.dll');
    if G_MFPlayHandle <> 0 then
      @G_MFPCreateMediaPlayer := GetProcAddress(G_MFPlayHandle, 'MFPCreateMediaPlayer');
  end;
  Result := Assigned(G_MFPCreateMediaPlayer);
end;

{ TMFPlayerCallback }

constructor TMFPlayerCallback.Create(AOwner: TDirectShowPlayer);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TMFPlayerCallback.OnMediaPlayerEvent(pEventHeader: PMFPEventHeader);
begin
  if (FOwner <> nil) and (pEventHeader <> nil) then
    FOwner.ProcessarEventoMF(pEventHeader);
end;

{ TDirectShowPlayer }

constructor TDirectShowPlayer.Create;
begin
  inherited Create;
  CoInitialize(nil);
  FBackendPreferido := vpbAutoGPU;
  FCarregado := False;
  FEstaTocando := False;
  FUsandoMF := False;
  FLoop := False;
  FMudo := False;
  FVolumeLinear := 100;
  FRate := 1.0;
  FMarkInSeg := 0;
  FMarkOutSeg := 0;
  FDuracaoCacheSeg := 0;
  FParentHwnd := 0;
  FLastWidth := 0;
  FLastHeight := 0;
  FPendingPlay := False;
  FPendingSeekSeg := -1;
  FFimDeMidiaDetectado := False;
end;

destructor TDirectShowPlayer.Destroy;
begin
  Fechar;
  CoUninitialize;
  inherited Destroy;
end;

procedure TDirectShowPlayer.LimparInterfaces;
begin
  if FMFPlayer <> nil then
  begin
    try
      FMFPlayer.Shutdown;
    except
    end;
  end;
  FMFItem := nil;
  FMFPlayer := nil;
  FMFCallback := nil;
  FUsandoMF := False;
  FMFItemReady := False;
  FMFError := False;

  if FEvrDisplay <> nil then
  begin
    try
      FEvrDisplay.SetVideoWindow(0);
    except
    end;
  end;
  FEvrDisplay := nil;
  FEvrFilter := nil;

  if FVideoWindow <> nil then
  begin
    try
      FVideoWindow.Set_Visible(0);
      FVideoWindow.Set_Owner(0);
    except
    end;
  end;
  FVideoWindow := nil;
  FBasicAudio := nil;
  FMediaSeeking := nil;
  FMediaEvent := nil;
  FMediaControl := nil;
  FGraph := nil;

  FCarregado := False;
  FEstaTocando := False;
  FFimDeMidiaDetectado := False;
  FIsLiveCapture := False;
end;

procedure TDirectShowPlayer.Fechar;
begin
  if FMFPlayer <> nil then
  begin
    try
      FMFPlayer.Stop;
    except
    end;
  end;
  if FMediaControl <> nil then
  begin
    try
      FMediaControl.Stop;
    except
    end;
  end;
  LimparInterfaces;
  FCaminho := '';
  FParentHwnd := 0;
  FLastWidth := 0;
  FLastHeight := 0;
  FDuracaoCacheSeg := 0;
  FPendingPlay := False;
  FPendingSeekSeg := -1;
end;

function TDirectShowPlayer.LinearParaDecibels(Vol: Integer): Longint;
begin
  if Vol <= 0 then
    Result := -10000
  else if Vol >= 100 then
    Result := 0
  else
    Result := Round((Ln(Vol / 100.0) / Ln(10.0)) * 4000.0);

  if Result < -10000 then Result := -10000;
  if Result > 0 then Result := 0;
end;

procedure TDirectShowPlayer.ProcessarEventoMF(pEventHeader: PMFPEventHeader);
var
  PV: TPropVariant;
begin
  if pEventHeader = nil then Exit;
  if Failed(pEventHeader^.hrEvent) then
  begin
    FMFError := True;
    Exit;
  end;

  case pEventHeader^.eEventType of
    MFP_EVENT_TYPE_MEDIAITEM_SET:
      begin
        FMFItemReady := True;
        if FMFPlayer <> nil then
        begin
          FMFPlayer.SetAspectRatioMode(MFVideoARMode_PreservePicture);
          FMFPlayer.SetBorderColor(0);
          FillChar(PV, SizeOf(PV), 0);
          if Succeeded(FMFPlayer.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
            FDuracaoCacheSeg := PV.hVal / 10000000.0;

          SetVolume(FVolumeLinear);
          if Abs(FRate - 1.0) > 0.01 then
            FMFPlayer.SetRate(FRate);

          if FPendingSeekSeg > 0 then
          begin
            SetPosicaoSeg(FPendingSeekSeg);
            FPendingSeekSeg := -1;
          end
          else if FMarkInSeg > 0 then
            SetPosicaoSeg(FMarkInSeg);

          if FPendingPlay then
          begin
            FPendingPlay := False;
            FMFPlayer.Play;
            FEstaTocando := True;
          end;
          FMFPlayer.UpdateVideo;
        end;
      end;

    MFP_EVENT_TYPE_PLAY:
      begin
        FEstaTocando := True;
        if FMFPlayer <> nil then
          FMFPlayer.UpdateVideo;
      end;

    MFP_EVENT_TYPE_PAUSE:
      FEstaTocando := False;

    MFP_EVENT_TYPE_STOP:
      FEstaTocando := False;

    MFP_EVENT_TYPE_PLAYBACK_ENDED:
      begin
        if FLoop then
        begin
          if FMarkInSeg > 0 then
            SetPosicaoSeg(FMarkInSeg)
          else
            SetPosicaoSeg(0);
          if FMFPlayer <> nil then
            FMFPlayer.Play;
          FEstaTocando := True;
        end
        else
        begin
          FEstaTocando := False;
          FFimDeMidiaDetectado := True;
        end;
      end;

    MFP_EVENT_TYPE_ERROR:
      FMFError := True;
  end;
end;

function TDirectShowPlayer.TentarCarregarMediaFoundation(const ACaminho: string; AParentHwnd: HWND): Boolean;
var
  WidePath: WideString;
  HR: HResult;
  PV: TPropVariant;
  StartTick: DWORD;
  Msg: TMsg;
  Rct: TRect;
begin
  Result := False;
  if (AParentHwnd = 0) or (not IsWindow(AParentHwnd)) or (not IsWindowVisible(AParentHwnd)) then
    Exit;
  if (not Windows.GetClientRect(AParentHwnd, Rct)) or (Rct.Right <= 4) or (Rct.Bottom <= 4) then
    Exit;
  if not GarantirMFPlayDLL then Exit;

  WidePath := ACaminho;
  FMFItemReady := False;
  FMFError := False;
  FMFCallback := TMFPlayerCallback.Create(Self);

  try
    HR := G_MFPCreateMediaPlayer(nil, False, 0, FMFCallback, AParentHwnd, FMFPlayer);
    if Failed(HR) or (FMFPlayer = nil) then
    begin
      LimparInterfaces;
      Exit;
    end;

    FMFPlayer.SetAspectRatioMode(MFVideoARMode_PreservePicture);
    FMFPlayer.SetBorderColor(0);

    HR := FMFPlayer.CreateMediaItemFromURL(PWideChar(WidePath), True, 0, FMFItem);
    if Failed(HR) or (FMFItem = nil) then
    begin
      LimparInterfaces;
      Exit;
    end;

    FillChar(PV, SizeOf(PV), 0);
    if Succeeded(FMFItem.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
      FDuracaoCacheSeg := PV.hVal / 10000000.0;

    HR := FMFPlayer.SetMediaItem(FMFItem);
    if Failed(HR) then
    begin
      LimparInterfaces;
      Exit;
    end;

    { Aguarda ate 220ms pelo evento de topologia pronta para que Play/Seek subsequentes sejam imediatos }
    StartTick := GetTickCount;
    while (not FMFItemReady) and (not FMFError) and ((GetTickCount - StartTick) < 220) do
    begin
      while PeekMessage(Msg, 0, 0, 0, PM_REMOVE) do
      begin
        TranslateMessage(Msg);
        DispatchMessage(Msg);
      end;
      if FMFItemReady or FMFError then Break;
      Sleep(5);
    end;

    if FMFError then
    begin
      LimparInterfaces;
      Exit;
    end;

    FUsandoMF := True;
    FCarregado := True;
    SetVolume(FVolumeLinear);
    if AParentHwnd <> 0 then
      FMFPlayer.UpdateVideo;
    Result := True;
  except
    LimparInterfaces;
    Result := False;
  end;
end;

function TDirectShowPlayer.TentarCarregarDirectShowEVR(const ACaminho: string; AParentHwnd: HWND): Boolean;
var
  WidePath: WideString;
  HR: HResult;
  Rct: TRect;
  DurInt: Int64;
  GetService: IMFGetService;
begin
  Result := False;
  WidePath := ACaminho;

  HR := CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER,
    IID_IGraphBuilder, FGraph);
  if Failed(HR) or (FGraph = nil) then Exit;

  HR := FGraph.QueryInterface(IID_IMediaControl, FMediaControl);
  if Failed(HR) then
  begin
    LimparInterfaces;
    Exit;
  end;

  { Adiciona o Enhanced Video Renderer (EVR GPU) com IID_IBaseFilter somente se a janela estiver visivel }
  if (AParentHwnd <> 0) and IsWindow(AParentHwnd) and IsWindowVisible(AParentHwnd) then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    if (Rct.Right > 4) and (Rct.Bottom > 4) then
    begin
      try
        if Succeeded(CoCreateInstance(CLSID_EnhancedVideoRenderer, nil, CLSCTX_INPROC_SERVER,
          IID_IBaseFilter, FEvrFilter)) and (FEvrFilter <> nil) then
        begin
          if Succeeded(FGraph.AddFilter(FEvrFilter, 'Enhanced Video Renderer')) then
          begin
            if Succeeded(FEvrFilter.QueryInterface(IID_IMFGetService, GetService)) and (GetService <> nil) then
            begin
              if Succeeded(GetService.GetService(MR_VIDEO_RENDER_SERVICE,
                IID_IMFVideoDisplayControl, FEvrDisplay)) and (FEvrDisplay <> nil) then
              begin
                FEvrDisplay.SetVideoWindow(AParentHwnd);
                FEvrDisplay.SetAspectRatioMode(MFVideoARMode_PreservePicture);
                FEvrDisplay.SetBorderColor(0);
                FEvrDisplay.SetVideoPosition(nil, @Rct);
              end
              else
              begin
                FGraph.RemoveFilter(FEvrFilter);
                FEvrFilter := nil;
              end;
              GetService := nil;
            end
            else
            begin
              FGraph.RemoveFilter(FEvrFilter);
              FEvrFilter := nil;
            end;
          end
          else
            FEvrFilter := nil;
        end;
      except
        if (FGraph <> nil) and (FEvrFilter <> nil) then
        begin
          try
            FGraph.RemoveFilter(FEvrFilter);
          except
          end;
        end;
        FEvrDisplay := nil;
        FEvrFilter := nil;
      end;
    end;
  end;

  FGraph.QueryInterface(IID_IMediaSeeking, FMediaSeeking);
  FGraph.QueryInterface(IID_IMediaEventEx, FMediaEvent);
  FGraph.QueryInterface(IID_IVideoWindow, FVideoWindow);
  FGraph.QueryInterface(IID_IBasicAudio, FBasicAudio);

  if (AParentHwnd = 0) and (FVideoWindow <> nil) then
  begin
    FVideoWindow.Set_AutoShow(0);
    FVideoWindow.Set_Visible(0);
  end;

  HR := FGraph.RenderFile(PWideChar(WidePath), nil);
  if Failed(HR) then
  begin
    LimparInterfaces;
    Exit;
  end;

  { Se o EVR conectou na GPU, atualiza a janela; caso contrario usa IVideoWindow }
  if (FEvrDisplay <> nil) and (AParentHwnd <> 0) then
  begin
    try
      Windows.GetClientRect(AParentHwnd, Rct);
      if (Rct.Right > 0) and (Rct.Bottom > 0) then
        FEvrDisplay.SetVideoPosition(nil, @Rct);
      FEvrDisplay.RepaintVideo;
    except
    end;
  end
  else if (FVideoWindow <> nil) and (AParentHwnd <> 0) then
  begin
    FVideoWindow.Set_Owner(AParentHwnd);
    FVideoWindow.Set_WindowStyle(WS_CHILD_CLIP);
    Windows.GetClientRect(AParentHwnd, Rct);
    FVideoWindow.SetWindowPosition(0, 0, Rct.Right, Rct.Bottom);
    FVideoWindow.Set_Visible(-1);
  end
  else if (FVideoWindow <> nil) and (AParentHwnd = 0) then
  begin
    FVideoWindow.Set_AutoShow(0);
    FVideoWindow.Set_Visible(0);
  end;

  FDuracaoCacheSeg := 0;
  if FMediaSeeking <> nil then
  begin
    FMediaSeeking.SetTimeFormat(TIME_FORMAT_MEDIA_TIME);
    if Succeeded(FMediaSeeking.GetDuration(DurInt)) and (DurInt > 0) then
      FDuracaoCacheSeg := DurInt / 10000000.0;
  end;

  FUsandoMF := False;
  FCarregado := True;
  SetVolume(FVolumeLinear);
  if Abs(FRate - 1.0) > 0.01 then
    SetRate(FRate);
  if FMarkInSeg > 0 then
    SetPosicaoSeg(FMarkInSeg);
  Result := True;
end;

function TDirectShowPlayer.CarregarArquivo(const ACaminho: string; AParentHwnd: HWND): Boolean;
var
  Rct: TRect;
begin
  Result := False;
  Fechar;

  if (ACaminho = '') or (not FileExists(ACaminho)) then Exit;

  FCaminho := ACaminho;
  FParentHwnd := AParentHwnd;
  if AParentHwnd <> 0 then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    FLastWidth := Rct.Right;
    FLastHeight := Rct.Bottom;
  end;

  if FBackendPreferido = vpbDirectShowEVR then
  begin
    Result := TentarCarregarDirectShowEVR(ACaminho, AParentHwnd);
    if not Result then
      Result := TentarCarregarMediaFoundation(ACaminho, AParentHwnd);
  end
  else
  begin
    { Padrao vMix GPU: Media Foundation DXVA2/EVR primario + DirectShow EVR fallback }
    Result := TentarCarregarMediaFoundation(ACaminho, AParentHwnd);
    if not Result then
      Result := TentarCarregarDirectShowEVR(ACaminho, AParentHwnd);
  end;
end;

function TDirectShowPlayer.CarregarCameraDirectShow(const ADeviceSpec: string; AParentHwnd: HWND): Boolean;
var
  HR: HResult;
  Rct: TRect;
  SrcFilter: IUnknown;
  CapBuilder: ICaptureGraphBuilder2;
  GetService: IMFGetService;
  Rendered: Boolean;
begin
  Result := False;
  Fechar;

  if Trim(ADeviceSpec) = '' then Exit;
  if not CriarFiltroCameraDirectShow(ADeviceSpec, SrcFilter) or (SrcFilter = nil) then Exit;

  FCaminho := ADeviceSpec;
  FParentHwnd := AParentHwnd;
  if AParentHwnd <> 0 then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    FLastWidth := Rct.Right;
    FLastHeight := Rct.Bottom;
  end;

  HR := CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER, IID_IGraphBuilder, FGraph);
  if Failed(HR) or (FGraph = nil) then Exit;

  HR := CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER,
    IID_ICaptureGraphBuilder2, CapBuilder);
  if Failed(HR) or (CapBuilder = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;

  CapBuilder.SetFiltergraph(FGraph);
  HR := FGraph.AddFilter(SrcFilter, 'UVC Capture Source');
  if Failed(HR) then
  begin
    LimparInterfaces;
    Exit;
  end;

  FGraph.QueryInterface(IID_IMediaControl, FMediaControl);
  FGraph.QueryInterface(IID_IMediaEventEx, FMediaEvent);
  FGraph.QueryInterface(IID_IBasicAudio, FBasicAudio);

  Rendered := False;
  if (AParentHwnd <> 0) and IsWindow(AParentHwnd) and IsWindowVisible(AParentHwnd) then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    if (Rct.Right > 4) and (Rct.Bottom > 4) then
    begin
      try
        if Succeeded(CoCreateInstance(CLSID_EnhancedVideoRenderer, nil, CLSCTX_INPROC_SERVER,
          IID_IBaseFilter, FEvrFilter)) and (FEvrFilter <> nil) then
        begin
          if Succeeded(FGraph.AddFilter(FEvrFilter, 'Enhanced Video Renderer')) then
          begin
            if Succeeded(FEvrFilter.QueryInterface(IID_IMFGetService, GetService)) and (GetService <> nil) then
            begin
              if Succeeded(GetService.GetService(MR_VIDEO_RENDER_SERVICE,
                IID_IMFVideoDisplayControl, FEvrDisplay)) and (FEvrDisplay <> nil) then
              begin
                FEvrDisplay.SetVideoWindow(AParentHwnd);
                FEvrDisplay.SetAspectRatioMode(MFVideoARMode_PreservePicture);
                FEvrDisplay.SetBorderColor(0);
                FEvrDisplay.SetVideoPosition(nil, @Rct);
                HR := CapBuilder.RenderStream(@PIN_CATEGORY_PREVIEW, @MEDIATYPE_Video, SrcFilter, nil, FEvrFilter);
                if Failed(HR) then
                  HR := CapBuilder.RenderStream(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Video, SrcFilter, nil, FEvrFilter);
                Rendered := Succeeded(HR);
              end;
              GetService := nil;
            end;
          end;
          if not Rendered then
          begin
            if FEvrDisplay <> nil then FEvrDisplay.SetVideoWindow(0);
            FEvrDisplay := nil;
            try
              FGraph.RemoveFilter(FEvrFilter);
            except
            end;
            FEvrFilter := nil;
          end;
        end;
      except
        FEvrDisplay := nil;
        FEvrFilter := nil;
      end;
    end;
  end;

  if not Rendered then
  begin
    HR := CapBuilder.RenderStream(@PIN_CATEGORY_PREVIEW, @MEDIATYPE_Video, SrcFilter, nil, nil);
    if Failed(HR) then
      HR := CapBuilder.RenderStream(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Video, SrcFilter, nil, nil);
    Rendered := Succeeded(HR);
  end;

  if not Rendered then
  begin
    LimparInterfaces;
    Exit;
  end;

  FGraph.QueryInterface(IID_IVideoWindow, FVideoWindow);
  if (FEvrDisplay <> nil) and (AParentHwnd <> 0) then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    if (Rct.Right > 0) and (Rct.Bottom > 0) then
      FEvrDisplay.SetVideoPosition(nil, @Rct);
    FEvrDisplay.RepaintVideo;
  end
  else if (FVideoWindow <> nil) and (AParentHwnd <> 0) then
  begin
    FVideoWindow.Set_Owner(AParentHwnd);
    FVideoWindow.Set_WindowStyle(WS_CHILD_CLIP);
    Windows.GetClientRect(AParentHwnd, Rct);
    FVideoWindow.SetWindowPosition(0, 0, Rct.Right, Rct.Bottom);
    FVideoWindow.Set_Visible(-1);
  end;

  FUsandoMF := False;
  FCarregado := True;
  FIsLiveCapture := True;
  FDuracaoCacheSeg := 0;
  SetVolume(FVolumeLinear);
  if FMediaControl <> nil then
  begin
    if Succeeded(FMediaControl.Run) then
      FEstaTocando := True;
  end;
  Result := True;
end;

function TDirectShowPlayer.ObterDuracaoFFprobe(const ACaminho: string): Double;
var
  ProbeExe, Cmd, OutStr, S: string;
  SA: TSecurityAttributes;
  hRead, hWrite: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buf: array[0..511] of Char;
  BytesRead, Avail: DWORD;
  WaitRes: DWORD;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not FileExists(ACaminho)) then Exit;
  if dmDados = nil then Exit;

  ProbeExe := dmDados.ResolverCaminhoFFprobe;
  if (ProbeExe = '') then Exit;
  if (ExtractFilePath(ProbeExe) <> '') and (not FileExists(ProbeExe)) then Exit;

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

    Cmd := '"' + ProbeExe + '" -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "' + ACaminho + '"';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;
      OutStr := '';
      WaitRes := WaitForSingleObject(PI.hProcess, 3500);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);

      while PeekNamedPipe(hRead, nil, 0, nil, @Avail, nil) and (Avail > 0) do
      begin
        FillChar(Buf, SizeOf(Buf), 0);
        if ReadFile(hRead, Buf, SizeOf(Buf) - 1, BytesRead, nil) and (BytesRead > 0) then
          OutStr := OutStr + Copy(Buf, 1, BytesRead)
        else
          Break;
      end;

      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);

      S := Trim(OutStr);
      S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
      S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
      Result := StrToFloatDef(S, 0.0);
    end;
  finally
    if hWrite <> 0 then CloseHandle(hWrite);
    if hRead <> 0 then CloseHandle(hRead);
  end;
end;

procedure TDirectShowPlayer.SincronizarViewportSeNecessario;
var
  Rct: TRect;
begin
  if (not FCarregado) or (FParentHwnd = 0) or (not IsWindow(FParentHwnd)) then Exit;
  if Windows.GetClientRect(FParentHwnd, Rct) then
  begin
    if (Rct.Right > 0) and (Rct.Bottom > 0) and
       ((Rct.Right <> FLastWidth) or (Rct.Bottom <> FLastHeight)) then
    begin
      FLastWidth := Rct.Right;
      FLastHeight := Rct.Bottom;
      Redimensionar(Rct.Right, Rct.Bottom);
    end;
  end;
end;

procedure TDirectShowPlayer.Play;
begin
  if not FCarregado then Exit;
  FFimDeMidiaDetectado := False;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    if FMFItemReady then
    begin
      FMFPlayer.Play;
      FMFPlayer.UpdateVideo;
    end
    else
      FPendingPlay := True;
    FEstaTocando := True;
  end
  else if FMediaControl <> nil then
  begin
    FMediaControl.Run;
    FEstaTocando := True;
  end;
end;

procedure TDirectShowPlayer.Pause;
begin
  if not FCarregado then Exit;
  FPendingPlay := False;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    FMFPlayer.Pause;
    FEstaTocando := False;
  end
  else if FMediaControl <> nil then
  begin
    FMediaControl.Pause;
    FEstaTocando := False;
  end;
end;

procedure TDirectShowPlayer.Stop;
begin
  if not FCarregado then Exit;
  FPendingPlay := False;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    FMFPlayer.Pause;
    FEstaTocando := False;
    if FMarkInSeg > 0 then
      SetPosicaoSeg(FMarkInSeg)
    else
      SetPosicaoSeg(0);
  end
  else if FMediaControl <> nil then
  begin
    FMediaControl.Stop;
    FEstaTocando := False;
    if FMarkInSeg > 0 then
      SetPosicaoSeg(FMarkInSeg)
    else
      SetPosicaoSeg(0);
  end;
end;

procedure TDirectShowPlayer.Reiniciar;
begin
  if FMarkInSeg > 0 then
    SetPosicaoSeg(FMarkInSeg)
  else
    SetPosicaoSeg(0);
  Play;
end;

procedure TDirectShowPlayer.FrameStep;
begin
  if not FCarregado then Exit;
  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    FEstaTocando := False;
    FMFPlayer.FrameStep;
  end
  else
  begin
    Pause;
    SetPosicaoSeg(GetPosicaoSeg + 0.04); { +1 frame @ 25fps }
  end;
end;

procedure TDirectShowPlayer.Redimensionar(Width, Height: Integer);
var
  Rct: TRect;
begin
  if (not FCarregado) or (FParentHwnd = 0) then Exit;
  FLastWidth := Width;
  FLastHeight := Height;
  Rct := Rect(0, 0, Width, Height);

  if FUsandoMF and (FMFPlayer <> nil) then
    FMFPlayer.UpdateVideo
  else if FEvrDisplay <> nil then
  begin
    FEvrDisplay.SetVideoPosition(nil, @Rct);
    FEvrDisplay.RepaintVideo;
  end
  else if FVideoWindow <> nil then
    FVideoWindow.SetWindowPosition(0, 0, Width, Height);
end;

procedure TDirectShowPlayer.Reposicionar(Left, Top, Width, Height: Integer);
var
  Rct: TRect;
begin
  if (not FCarregado) or (FParentHwnd = 0) then Exit;
  Rct := Rect(Left, Top, Left + Width, Top + Height);

  if FUsandoMF and (FMFPlayer <> nil) then
    FMFPlayer.UpdateVideo
  else if FEvrDisplay <> nil then
  begin
    FEvrDisplay.SetVideoPosition(nil, @Rct);
    FEvrDisplay.RepaintVideo;
  end
  else if FVideoWindow <> nil then
    FVideoWindow.SetWindowPosition(Left, Top, Width, Height);
end;

function TDirectShowPlayer.GetPosicaoSeg: Double;
var
  CurInt: Int64;
  PV: TPropVariant;
begin
  Result := 0;
  if not FCarregado then Exit;

  SincronizarViewportSeNecessario;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    FillChar(PV, SizeOf(PV), 0);
    if Succeeded(FMFPlayer.GetPosition(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal >= 0) then
      Result := PV.hVal / 10000000.0;
  end
  else if FMediaSeeking <> nil then
  begin
    if Succeeded(FMediaSeeking.GetCurrentPosition(CurInt)) and (CurInt >= 0) then
      Result := CurInt / 10000000.0;
  end;
end;

procedure TDirectShowPlayer.SetPosicaoSeg(Segundos: Double);
var
  PosInt, StopInt: Int64;
  PV: TPropVariant;
begin
  if not FCarregado then Exit;
  if Segundos < 0 then Segundos := 0;
  if (FDuracaoCacheSeg > 0) and (Segundos > FDuracaoCacheSeg) then
    Segundos := FDuracaoCacheSeg;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    if not FMFItemReady then
    begin
      FPendingSeekSeg := Segundos;
      Exit;
    end;
    FillChar(PV, SizeOf(PV), 0);
    PV.vt := VT_I8;
    PV.hVal := Round(Segundos * 10000000.0);
    FMFPlayer.SetPosition(MFP_POSITIONTYPE_100NS, PV);
  end
  else if FMediaSeeking <> nil then
  begin
    PosInt := Round(Segundos * 10000000.0);
    StopInt := 0;
    FMediaSeeking.SetPositions(PosInt, AM_SEEKING_AbsolutePositioning,
      StopInt, AM_SEEKING_NoPositioning);
  end;
end;

function TDirectShowPlayer.GetDuracaoSeg: Double;
var
  PV: TPropVariant;
  DurInt: Int64;
begin
  if (FDuracaoCacheSeg <= 0) and FCarregado then
  begin
    if FUsandoMF and (FMFPlayer <> nil) then
    begin
      FillChar(PV, SizeOf(PV), 0);
      if Succeeded(FMFPlayer.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
        FDuracaoCacheSeg := PV.hVal / 10000000.0;
    end
    else if FMediaSeeking <> nil then
    begin
      if Succeeded(FMediaSeeking.GetDuration(DurInt)) and (DurInt > 0) then
        FDuracaoCacheSeg := DurInt / 10000000.0;
    end;
  end;
  Result := FDuracaoCacheSeg;
end;

procedure TDirectShowPlayer.SetVolume(Vol0a100: Integer);
var
  VolFloat: Single;
begin
  if Vol0a100 < 0 then Vol0a100 := 0;
  if Vol0a100 > 100 then Vol0a100 := 100;
  FVolumeLinear := Vol0a100;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    VolFloat := FVolumeLinear / 100.0;
    FMFPlayer.SetVolume(VolFloat);
    FMFPlayer.SetMute(FMudo);
  end
  else if FBasicAudio <> nil then
  begin
    if FMudo then
      FBasicAudio.Set_Volume(-10000)
    else
      FBasicAudio.Set_Volume(LinearParaDecibels(FVolumeLinear));
  end;
end;

procedure TDirectShowPlayer.SetMudo(Ativo: Boolean);
begin
  FMudo := Ativo;
  SetVolume(FVolumeLinear);
end;

procedure TDirectShowPlayer.SetLoop(Ativo: Boolean);
begin
  FLoop := Ativo;
end;

procedure TDirectShowPlayer.SetRate(ARate: Double);
begin
  if ARate < 0.25 then ARate := 0.25;
  if ARate > 2.0 then ARate := 2.0;
  FRate := ARate;

  if not FCarregado then Exit;
  if FUsandoMF and (FMFPlayer <> nil) then
    FMFPlayer.SetRate(FRate)
  else if FMediaSeeking <> nil then
    FMediaSeeking.SetRate(FRate);
end;

function TDirectShowPlayer.GetRate: Double;
begin
  Result := FRate;
end;

procedure TDirectShowPlayer.ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);
begin
  if AMarkInSeg < 0 then AMarkInSeg := 0;
  if AMarkOutSeg < 0 then AMarkOutSeg := 0;
  FMarkInSeg := AMarkInSeg;
  FMarkOutSeg := AMarkOutSeg;
end;

function TDirectShowPlayer.CapturarFrame(ABitmap: TBitmap): Boolean;
var
  Rct: TRect;
  DC: HDC;
  W, H: Integer;
begin
  Result := False;
  if (ABitmap = nil) or (FParentHwnd = 0) or (not IsWindow(FParentHwnd)) then Exit;

  if not Windows.GetClientRect(FParentHwnd, Rct) then Exit;
  W := Rct.Right - Rct.Left;
  H := Rct.Bottom - Rct.Top;
  if (W <= 0) or (H <= 0) then Exit;

  ABitmap.PixelFormat := pf24bit;
  ABitmap.Width := W;
  ABitmap.Height := H;

  DC := GetDC(FParentHwnd);
  if DC <> 0 then
  begin
    try
      Result := BitBlt(ABitmap.Canvas.Handle, 0, 0, W, H, DC, 0, 0, SRCCOPY or $40000000);
    finally
      ReleaseDC(FParentHwnd, DC);
    end;
  end;
end;

function TDirectShowPlayer.VerificarFimDeMidia: Boolean;
var
  EvCode: Longint;
  Param1, Param2: Longint;
  PosAtual: Double;
begin
  Result := False;
  if not FCarregado then Exit;

  SincronizarViewportSeNecessario;

  { 1. Verifica ponto de corte Mark Out (vMix Cut Out) }
  if FEstaTocando and (FMarkOutSeg > 0) and (FMarkOutSeg > FMarkInSeg) then
  begin
    PosAtual := GetPosicaoSeg;
    if PosAtual >= FMarkOutSeg then
    begin
      if FLoop then
      begin
        SetPosicaoSeg(FMarkInSeg);
        Play;
      end
      else
      begin
        Pause;
        SetPosicaoSeg(FMarkOutSeg);
        Result := True;
        Exit;
      end;
    end;
  end;

  { 2. Verifica eventos de fim de midia no Media Foundation }
  if FUsandoMF then
  begin
    if FFimDeMidiaDetectado then
    begin
      FFimDeMidiaDetectado := False;
      Result := True;
    end;
    Exit;
  end;

  { 3. Verifica eventos de fim de midia no DirectShow EVR }
  if FMediaEvent <> nil then
  begin
    while Succeeded(FMediaEvent.GetEvent(EvCode, Param1, Param2, 0)) do
    begin
      FMediaEvent.FreeEventParams(EvCode, Param1, Param2);
      if EvCode = EC_COMPLETE then
      begin
        if FLoop then
          Reiniciar
        else
        begin
          Result := True;
          FEstaTocando := False;
          Stop;
        end;
      end;
    end;
  end;
end;

function TDirectShowPlayer.GetEstado: TDirectShowState;
var
  FS: OAFilterState;
  MFState: DWORD;
begin
  Result := dssNone;
  if not FCarregado then Exit;

  if FUsandoMF and (FMFPlayer <> nil) then
  begin
    if Succeeded(FMFPlayer.GetState(MFState)) then
    begin
      case MFState of
        MFP_MEDIAPLAYER_STATE_STOPPED: Result := dssStopped;
        MFP_MEDIAPLAYER_STATE_PAUSED:  Result := dssPaused;
        MFP_MEDIAPLAYER_STATE_PLAYING: Result := dssRunning;
      end;
    end;
  end
  else if (FMediaControl <> nil) and Succeeded(FMediaControl.GetState(10, FS)) then
  begin
    case FS of
      State_Stopped: Result := dssStopped;
      State_Paused:  Result := dssPaused;
      State_Running: Result := dssRunning;
    end;
  end;
end;

function TDirectShowPlayer.NomeEngineAtiva: string;
begin
  if not FCarregado then
    Result := 'Standby'
  else if FUsandoMF then
    Result := 'Media Foundation GPU (DXVA2/EVR)'
  else if FEvrDisplay <> nil then
    Result := 'DirectShow EVR (GPU)'
  else
    Result := 'DirectShow Quartz';
end;

end.
