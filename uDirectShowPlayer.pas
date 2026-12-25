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

  { GUIDs / Constantes MediaEngine Frame-Server (Win8+ / Win10 / Win11) & WIC & SampleGrabber }
  CLSID_MFMediaEngineClassFactory: TGUID = '{B44392DA-499B-446B-A4CB-005FEAD0E6D5}';
  IID_IMFMediaEngineClassFactory:  TGUID = '{4D645ACE-26AA-4688-9BE1-DF3516990B93}';
  IID_IMFMediaEngine:              TGUID = '{98A1B0BB-03EB-4935-AE7C-93C1FA0E1C93}';
  IID_IMFMediaEngineNotify:        TGUID = '{FEE7C112-E776-42B5-9BBF-0048524E2BD5}';
  IID_IMFAttributes:               TGUID = '{2CD2D921-C447-44A7-A13C-4ADABFC247E3}';
  MF_MEDIA_ENGINE_CALLBACK:        TGUID = '{C60381B8-83A4-41F8-A3D0-DE05076849A9}';
  MF_MEDIA_ENGINE_DXGI_MANAGER:    TGUID = '{065702DA-1094-486D-8617-EE7CC4EE4648}';
  MF_MEDIA_ENGINE_VIDEO_OUTPUT_FORMAT: TGUID = '{5066893C-8CF9-42BC-8B8A-472212E52726}';

  CLSID_WICImagingFactory1:        TGUID = '{CACAF262-9370-4615-A13B-9F5539DA4C0A}';
  IID_IWICImagingFactory:          TGUID = '{EC5EC8A9-C395-4314-9C77-54D7A935FF70}';
  IID_IWICBitmap:                  TGUID = '{00000121-A8F2-4877-BA0A-FD2B6645FB94}';
  IID_IWICBitmapLock:              TGUID = '{00000123-A8F2-4877-BA0A-FD2B6645FB94}';
  GUID_WICPixelFormat32bppBGRA:    TGUID = '{6FDDC324-4E03-4BFE-B185-3D77768DC90F}';

  CLSID_SampleGrabber:             TGUID = '{C1F400A0-3F08-11D3-9F0B-006008039E37}';
  CLSID_NullRenderer:              TGUID = '{C1F400A4-3F08-11D3-9F0B-006008039E37}';
  IID_ISampleGrabber:              TGUID = '{6B652FFF-11FE-4FCE-92AD-0266B5D7C78F}';
  IID_ISampleGrabberCB:            TGUID = '{0579154A-2B53-4994-B0D0-E773148EFF85}';
  MEDIATYPE_Audio:                 TGUID = '{73647561-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_RGB32:              TGUID = '{E436EB7E-524F-11CE-9F53-0020AF0BA770}';
  FORMAT_VideoInfo:                TGUID = '{05589F80-C356-11CE-BF01-00AA0055595A}';

  MF_SDK_VERSION = $0002;
  MF_API_VERSION = $0070;
  MF_VERSION = (MF_SDK_VERSION shl 16) or MF_API_VERSION;
  MFSTARTUP_LITE = $1;
  MF_MEDIA_ENGINE_REAL_TIME_MODE = $8;
  DXGI_FORMAT_B8G8R8A8_UNORM = 87;
  WICBitmapCacheOnLoad = 2;
  WICBitmapLockRead = 1;

  MF_ME_EVENT_ERROR           = 5;
  MF_ME_EVENT_LOADEDDATA      = 11;
  MF_ME_EVENT_CANPLAY         = 14;
  MF_ME_EVENT_ENDED           = 19;
  MF_ME_EVENT_FIRSTFRAMEREADY = 1009;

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

  PMFPMediaItemCreatedEvent = ^TMFPMediaItemCreatedEvent;
  TMFPMediaItemCreatedEvent = packed record
    header: TMFPEventHeader;
    pMediaItem: IMFPMediaItem;
    dwUserData: DWORD;
  end;

  IMFPMediaPlayerCallback = interface(IUnknown)
    ['{766C8FFB-5FDB-4FEA-A28D-B912996F51BD}']
    procedure OnMediaPlayerEvent(pEventHeader: PMFPEventHeader); stdcall;
  end;

  { MediaEngine Frame-Server COM Interfaces }
  IMFAttributes = interface(IUnknown)
    ['{2CD2D921-C447-44A7-A13C-4ADABFC247E3}']
    function GetItem(const guidKey: TGUID; pValue: Pointer): HResult; stdcall;
    function GetItemType(const guidKey: TGUID; out pType: DWORD): HResult; stdcall;
    function CompareItem(const guidKey: TGUID; pValue: Pointer; out pbResult: BOOL): HResult; stdcall;
    function Compare(pTheirs: IUnknown; MatchType: DWORD; out pbResult: BOOL): HResult; stdcall;
    function GetUINT32(const guidKey: TGUID; out punValue: DWORD): HResult; stdcall;
    function GetUINT64(const guidKey: TGUID; out punValue: Int64): HResult; stdcall;
    function GetDouble(const guidKey: TGUID; out pfValue: Double): HResult; stdcall;
    function GetGUID(const guidKey: TGUID; out pguidValue: TGUID): HResult; stdcall;
    function GetStringLength(const guidKey: TGUID; out pcchLength: DWORD): HResult; stdcall;
    function GetString(const guidKey: TGUID; pwszValue: PWideChar; cchBufSize: DWORD; pcchLength: PDWORD): HResult; stdcall;
    function GetAllocatedString(const guidKey: TGUID; out ppwszValue: PWideChar; out pcchLength: DWORD): HResult; stdcall;
    function GetBlobSize(const guidKey: TGUID; out pcbBlobSize: DWORD): HResult; stdcall;
    function GetBlob(const guidKey: TGUID; pBuf: Pointer; cbBufSize: DWORD; pcbBlobSize: PDWORD): HResult; stdcall;
    function GetAllocatedBlob(const guidKey: TGUID; out ppBuf: Pointer; out pcbSize: DWORD): HResult; stdcall;
    function GetUnknown(const guidKey, riid: TGUID; out ppv): HResult; stdcall;
    function SetItem(const guidKey: TGUID; pValue: Pointer): HResult; stdcall;
    function DeleteItem(const guidKey: TGUID): HResult; stdcall;
    function DeleteAllItems: HResult; stdcall;
    function SetUINT32(const guidKey: TGUID; unValue: DWORD): HResult; stdcall;
    function SetUINT64(const guidKey: TGUID; unValue: Int64): HResult; stdcall;
    function SetDouble(const guidKey: TGUID; fValue: Double): HResult; stdcall;
    function SetGUID(const guidKey, guidValue: TGUID): HResult; stdcall;
    function SetString(const guidKey: TGUID; wszValue: PWideChar): HResult; stdcall;
    function SetBlob(const guidKey: TGUID; pBuf: Pointer; cbBufSize: DWORD): HResult; stdcall;
    function SetUnknown(const guidKey: TGUID; pUnknown: IUnknown): HResult; stdcall;
    function LockStore: HResult; stdcall;
    function UnlockStore: HResult; stdcall;
    function GetCount(out pcItems: DWORD): HResult; stdcall;
    function GetItemByIndex(unIndex: DWORD; out pguidKey: TGUID; pValue: Pointer): HResult; stdcall;
    function CopyAllItems(pDest: IMFAttributes): HResult; stdcall;
  end;

  TMFVideoNormalizedRect = packed record
    left, top, right, bottom: Single;
  end;
  PMFVideoNormalizedRect = ^TMFVideoNormalizedRect;

  TMFARGB = packed record
    B, G, R, A: Byte;
  end;
  PMFARGB = ^TMFARGB;

  IMFMediaEngineNotify = interface(IUnknown)
    ['{FEE7C112-E776-42B5-9BBF-0048524E2BD5}']
    function EventNotify(event, param1, param2: DWORD): HResult; stdcall;
  end;

  IMFMediaEngine = interface(IUnknown)
    ['{98A1B0BB-03EB-4935-AE7C-93C1FA0E1C93}']
    function GetError(out ppError: IUnknown): HResult; stdcall;
    function SetErrorCode(error: DWORD): HResult; stdcall;
    function SetSourceElements(pSrcElements: IUnknown): HResult; stdcall;
    function SetSource(pUrl: PWideChar): HResult; stdcall;
    function GetCurrentSource(out ppUrl: PWideChar): HResult; stdcall;
    function GetNetworkState: Word; stdcall;
    function GetPreload: DWORD; stdcall;
    function SetPreload(Preload: DWORD): HResult; stdcall;
    function GetBuffered(out ppBuffered: IUnknown): HResult; stdcall;
    function Load: HResult; stdcall;
    function CanPlayType(pType: PWideChar; out pAnswer: DWORD): HResult; stdcall;
    function GetReadyState: Word; stdcall;
    function IsSeeking: BOOL; stdcall;
    function GetCurrentTime: Double; stdcall;
    function SetCurrentTime(seekTime: Double): HResult; stdcall;
    function GetStartTime: Double; stdcall;
    function GetDuration: Double; stdcall;
    function IsPaused: BOOL; stdcall;
    function GetDefaultPlaybackRate: Double; stdcall;
    function SetDefaultPlaybackRate(Rate: Double): HResult; stdcall;
    function GetPlaybackRate: Double; stdcall;
    function SetPlaybackRate(Rate: Double): HResult; stdcall;
    function GetPlayed(out ppPlayed: IUnknown): HResult; stdcall;
    function GetSeekable(out ppSeekable: IUnknown): HResult; stdcall;
    function IsEnded: BOOL; stdcall;
    function GetAutoPlay: BOOL; stdcall;
    function SetAutoPlay(AutoPlay: BOOL): HResult; stdcall;
    function GetLoop: BOOL; stdcall;
    function SetLoop(Loop: BOOL): HResult; stdcall;
    function Play: HResult; stdcall;
    function Pause: HResult; stdcall;
    function GetMuted: BOOL; stdcall;
    function SetMuted(Muted: BOOL): HResult; stdcall;
    function GetVolume: Double; stdcall;
    function SetVolume(Volume: Double): HResult; stdcall;
    function HasVideo: BOOL; stdcall;
    function HasAudio: BOOL; stdcall;
    function GetNativeVideoSize(out cx, cy: DWORD): HResult; stdcall;
    function GetVideoAspectRatio(out cx, cy: DWORD): HResult; stdcall;
    function Shutdown: HResult; stdcall;
    function TransferVideoFrame(pDstSurf: IUnknown; pSrc: PMFVideoNormalizedRect;
      const pDst: TRect; pBorderClr: PMFARGB): HResult; stdcall;
    function OnVideoStreamTick(out pPts: Int64): HResult; stdcall;
  end;

  IMFMediaEngineClassFactory = interface(IUnknown)
    ['{4D645ACE-26AA-4688-9BE1-DF3516990B93}']
    function CreateInstance(dwFlags: DWORD; pAttr: IMFAttributes; out ppPlayer: IMFMediaEngine): HResult; stdcall;
    function CreateTimeRange(out ppTimeRange: IUnknown): HResult; stdcall;
    function CreateError(out ppError: IUnknown): HResult; stdcall;
  end;

  IWICBitmapLock = interface(IUnknown)
    ['{00000123-A8F2-4877-BA0A-FD2B6645FB94}']
    function GetSize(out puiWidth, puiHeight: UINT): HResult; stdcall;
    function GetStride(out pcbStride: UINT): HResult; stdcall;
    function GetDataPointer(out pcbBufferSize: UINT; out ppbData: PByte): HResult; stdcall;
    function GetPixelFormat(out pPixelFormat: TGUID): HResult; stdcall;
  end;

  IWICBitmap = interface(IUnknown)
    ['{00000121-A8F2-4877-BA0A-FD2B6645FB94}']
    function GetSize(out puiWidth, puiHeight: UINT): HResult; stdcall;
    function GetPixelFormat(out pPixelFormat: TGUID): HResult; stdcall;
    function GetResolution(out pDpiX, pDpiY: Double): HResult; stdcall;
    function CopyPalette(pIPalette: IUnknown): HResult; stdcall;
    function CopyPixels(prc: Pointer; cbStride, cbBufferSize: UINT; pbBuffer: PByte): HResult; stdcall;
    function Lock(prcLock: Pointer; flags: DWORD; out ppILock: IWICBitmapLock): HResult; stdcall;
    function SetPalette(pIPalette: IUnknown): HResult; stdcall;
    function SetResolution(dpiX, dpiY: Double): HResult; stdcall;
  end;

  IWICImagingFactory = interface(IUnknown)
    ['{EC5EC8A9-C395-4314-9C77-54D7A935FF70}']
    procedure _S03; stdcall; procedure _S04; stdcall; procedure _S05; stdcall; procedure _S06; stdcall;
    procedure _S07; stdcall; procedure _S08; stdcall; procedure _S09; stdcall; procedure _S10; stdcall;
    procedure _S11; stdcall; procedure _S12; stdcall; procedure _S13; stdcall; procedure _S14; stdcall;
    procedure _S15; stdcall; procedure _S16; stdcall;
    function CreateBitmap(uiWidth, uiHeight: UINT; const pixelFormat: TGUID;
      option: DWORD; out ppIBitmap: IWICBitmap): HResult; stdcall;
  end;

  { DirectShow SampleGrabber COM Interfaces }
  TAMMediaType = packed record
    majortype, subtype: TGUID;
    bFixedSizeSamples, bTemporalCompression: BOOL;
    lSampleSize: ULONG;
    formattype: TGUID;
    pUnk: IUnknown;
    cbFormat: ULONG;
    pbFormat: PByte;
  end;
  PAMMediaType = ^TAMMediaType;

  TVideoInfoHeader = packed record
    rcSource: TRect;
    rcTarget: TRect;
    dwBitRate: DWORD;
    dwBitErrorRate: DWORD;
    AvgTimePerFrame: Int64;
    bmiHeader: TBitmapInfoHeader;
  end;
  PVideoInfoHeader = ^TVideoInfoHeader;

  ISampleGrabberCB = interface(IUnknown)
    ['{0579154A-2B53-4994-B0D0-E773148EFF85}']
    function SampleCB(SampleTime: Double; pSample: IUnknown): HResult; stdcall;
    function BufferCB(SampleTime: Double; pBuffer: PByte; BufferLen: Longint): HResult; stdcall;
  end;

  ISampleGrabber = interface(IUnknown)
    ['{6B652FFF-11FE-4FCE-92AD-0266B5D7C78F}']
    function SetOneShot(OneShot: BOOL): HResult; stdcall;
    function SetMediaType(const pType: TAMMediaType): HResult; stdcall;
    function GetConnectedMediaType(out pType: TAMMediaType): HResult; stdcall;
    function SetBufferSamples(BufferThem: BOOL): HResult; stdcall;
    function GetCurrentBuffer(var pBufferSize: Longint; pBuffer: Pointer): HResult; stdcall;
    function GetCurrentSample(out ppSample: IUnknown): HResult; stdcall;
    function SetCallback(pCallback: ISampleGrabberCB; WhichMethodToCallback: Longint): HResult; stdcall;
  end;

  TOnPushBgraFrame = procedure(ASlotIdx: Integer; Bits: Pointer; Stride, SrcW, SrcH: Integer;
    TopDown: Boolean) of object;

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

  TMFMediaEngineNotify = class(TInterfacedObject, IMFMediaEngineNotify)
  private
    FOwner: TDirectShowPlayer;
  public
    constructor Create(AOwner: TDirectShowPlayer);
    function EventNotify(event, param1, param2: DWORD): HResult; stdcall;
  end;

  TSampleGrabberCBImpl = class(TInterfacedObject, ISampleGrabberCB)
  private
    FOwner: TDirectShowPlayer;
  public
    constructor Create(AOwner: TDirectShowPlayer);
    function SampleCB(SampleTime: Double; pSample: IUnknown): HResult; stdcall;
    function BufferCB(SampleTime: Double; pBuffer: PByte; BufferLen: Longint): HResult; stdcall;
  end;

  { Engine Principal de Video vMix Pro (MediaEngine GPU Zero-Copy + WIC + DirectShow SampleGrabber/EVR) }
  TDirectShowPlayer = class
  private
    { Pipeline 1: Media Foundation GPU (mfplay.dll) - modo painel filho }
    FMFPlayer: IMFPMediaPlayer;
    FMFItem: IMFPMediaItem;
    FMFCallback: IMFPMediaPlayerCallback;
    FUsandoMF: Boolean;
    FMFItemReady: Boolean;
    FCargaGen: Cardinal; { muda a cada Fechar: detecta carga substituida por outra }
    FMFError: Boolean;
    FMFStateEvent: THandle;
    FPendingPlay: Boolean;
    FPendingSeekSeg: Double;
    FSeekPendingMF: Boolean;
    FLastSeekTargetSeg: Double;
    FLastSeekTick: Cardinal;
    FFFprobeDurationChecked: Boolean;
    FFimDeMidiaDetectado: Boolean;

    { Pipeline 2: MediaEngine Windowless Frame-Server (DXGI Zero-Copy + WIC Fallback) }
    FMediaEngine: IMFMediaEngine;
    FMECallbackObj: TMFMediaEngineNotify;
    FMECallback: IMFMediaEngineNotify;
    FMFPlatStarted: Boolean;
    FUsandoME: Boolean;
    FMEUsandoDxgi: Boolean;
    FMEReady: Boolean;
    FMEError: Boolean;
    FMEStateEvent: THandle;
    FMEHasVideo: Boolean;
    FMEEnded: Boolean;
    FNativeW: Integer;
    FNativeH: Integer;
    FWicFactory: IWICImagingFactory;
    FWicBitmap: IWICBitmap;
    FForcePullNextFrame: Boolean;

    { Pipeline 3: DirectShow EVR / SampleGrabber (evr.dll + quartz.dll + qedit) }
    FGraph: IGraphBuilder;
    FEvrFilter: IUnknown;
    FEvrDisplay: IMFVideoDisplayControl;
    FSGFilter: IUnknown;
    FSGNullFilter: IUnknown;
    FSampleGrabber: ISampleGrabber;
    FSGCallbackObj: TSampleGrabberCBImpl;
    FSGCallback: ISampleGrabberCB;
    FUsandoSampleGrabber: Boolean;
    FSGCritSec: TRTLCriticalSection;
    FSGBuf: Pointer;
    FSGBufCap: Integer;
    FSGWidth: Integer;
    FSGHeight: Integer;
    FSGTopDown: Boolean;
    FSGDirty: Boolean;
    FComInitHR: HResult;

    FMediaControl: IMediaControl;
    FMediaSeeking: IMediaSeeking;
    FMediaEvent: IMediaEventEx;
    FVideoWindow: IVideoWindow;
    FBasicAudio: IBasicAudio;

    { Vinculo para modo textura GPU / Compositor }
    FUsandoTextureMode: Boolean;
    FSlotIdxVinculado: Integer;
    FOnPushSwFrame: TOnPushBgraFrame;

    { Estado e Configuracoes vMix Pro }
    FBackendPreferido: TVMixPlayerBackend;
    FCaminho: string;
    FCaminhoEfetivo: string;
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
    function TentarCarregarMediaEngine(const ACaminho: string; const ADxgiMgr: IUnknown;
      const AInitTex11: IUnknown; ATargW, ATargH, APrerollMs: Integer;
      AStartPaused: Boolean; out AFirstFrameDxgi: Boolean): Boolean;
    function TentarCarregarDirectShowSampleGrabber(const ACaminho: string; AStartPaused: Boolean): Boolean;
    procedure ProcessarEventoMF(pEventHeader: PMFPEventHeader);
    procedure ProcessarEventoME(AEvent: DWORD);
    procedure ProcessarSampleBufferCB(pBuffer: PByte; BufferLen: Longint);
    procedure SincronizarViewportSeNecessario;
    function TransferirQuadroMediaEngineWIC(ASlotIdx: Integer; ABitmapDest: TBitmap): Boolean;
    function EsperarEventoCOMSeguro(AEvent: THandle; ATimeoutMs: Cardinal;
      APumpWindowMsgs: Boolean): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function CarregarArquivo(const ACaminho: string; AParentHwnd: HWND): Boolean;
    function CarregarArquivoPausado(const ACaminho: string; AParentHwnd: HWND; AStartSeg: Double = 0): Boolean;
    function CarregarArquivoParaTextura(const ACaminho: string; const ADxgiMgr, AInitTex11: IUnknown;
      ATargW, ATargH, ASlotIdx, APrerollMs: Integer; APushSwFrame: TOnPushBgraFrame;
      AStartPaused: Boolean; out AFirstFrameDxgi: Boolean): Boolean;
    function CarregarCameraDirectShow(const ADeviceSpec: string; AParentHwnd: HWND): Boolean;
    function CarregarCameraParaTextura(const ADeviceSpec: string; ASlotIdx: Integer;
      APushSwFrame: TOnPushBgraFrame; APrerollMs: Integer): Boolean;
    function PuxarQuadroParaTextura(ASlotIdx: Integer; const AD3D11Tex: IUnknown;
      ATargW, ATargH: Integer; out ADxgiAtualizado: Boolean): Boolean;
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
    property UsandoTextureMode: Boolean read FUsandoTextureMode;
    property Loop: Boolean read FLoop write SetLoop;
    property Mudo: Boolean read FMudo write SetMudo;
    property Volume: Integer read FVolumeLinear write SetVolume;
    property Rate: Double read FRate write SetRate;
    property MarkInSeg: Double read FMarkInSeg write FMarkInSeg;
    property MarkOutSeg: Double read FMarkOutSeg write FMarkOutSeg;
  end;

implementation

uses
  Math, uCaptureDevice, udmDados, uMediaNetCache;

const
  PM_QS_SENDMESSAGE_DS = QS_SENDMESSAGE shl 16;

type
  TMFPCreateMediaPlayerProc = function(
    pwszURL: PWideChar;
    fStartPlayback: BOOL;
    creationOptions: DWORD;
    pCallback: IMFPMediaPlayerCallback;
    hWnd: HWND;
    out ppMediaPlayer: IMFPMediaPlayer
  ): HResult; stdcall;

  TMFStartupProc = function(Version, dwFlags: DWORD): HResult; stdcall;
  TMFShutdownProc = function: HResult; stdcall;
  TMFCreateAttributesProc = function(out ppMFAttributes: IMFAttributes; cInitialSize: DWORD): HResult; stdcall;

var
  G_MFPlayHandle: HMODULE = 0;
  G_MFPCreateMediaPlayer: TMFPCreateMediaPlayerProc = nil;
  G_MFPlayTentado: Boolean = False;

  G_MFPlatHandle: HMODULE = 0;
  G_MFStartup: TMFStartupProc = nil;
  G_MFShutdown: TMFShutdownProc = nil;
  G_MFCreateAttributes: TMFCreateAttributesProc = nil;
  G_MFPlatTentado: Boolean = False;

{ Entrega so o que o Media Foundation / EVR precisa para abrir o video (janelas internas deles,
  pintura). Teclado, mouse, WM_TIMER e comandos do proprio programa ficam na fila ate a carga
  terminar. Antes tudo era despachado aqui dentro: o timer da tela (250ms) via o Preview "ainda
  fechado" e mandava abrir o MESMO video de novo por cima da carga em andamento, em cascata -
  com video de rede o programa travava ou dava Access Violation.
  Retorna False se o programa esta encerrando. }
function BombearMensagensDeCarga: Boolean;
const
  FAIXAS: array[0..4, 0..1] of UINT = (
    ($0000, $009F),   { janela / WM_PAINT }
    ($00AE, $00FE),   { pula mouse nao-cliente e WM_INPUT }
    ($010A, $0111),   { pula teclado, WM_SYSCOMMAND e WM_TIMER }
    ($0114, $01FF),
    ($0258, $FFFF));  { pula mouse, drop de arquivos e touch }
var
  I, N: Integer;
  Msg: TMsg;
  Adiadas: array of TMsg;
begin
  Result := True;
  N := 0;
  SetLength(Adiadas, 0);
  for I := Low(FAIXAS) to High(FAIXAS) do
  begin
    while PeekMessage(Msg, 0, FAIXAS[I, 0], FAIXAS[I, 1], PM_REMOVE) do
    begin
      if Msg.message = WM_QUIT then
      begin
        PostQuitMessage(Msg.wParam);
        Result := False;
        Break;
      end;
      if ((Msg.message = WM_HOTKEY) or (Msg.message >= WM_USER)) and
         ((Msg.hwnd = 0) or (FindControl(Msg.hwnd) <> nil)) then
      begin
        SetLength(Adiadas, N + 1);
        Adiadas[N] := Msg;
        Inc(N);
      end
      else
      begin
        TranslateMessage(Msg);
        DispatchMessage(Msg);
      end;
    end;
    if not Result then Break;
  end;
  { Devolve na mesma ordem para serem tratadas depois da carga }
  for I := 0 to N - 1 do
  begin
    if Adiadas[I].hwnd <> 0 then
      PostMessage(Adiadas[I].hwnd, Adiadas[I].message, Adiadas[I].wParam, Adiadas[I].lParam)
    else
      PostThreadMessage(GetCurrentThreadId, Adiadas[I].message, Adiadas[I].wParam, Adiadas[I].lParam);
  end;
end;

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

function GarantirMFPlatDLL: Boolean;
begin
  if not G_MFPlatTentado then
  begin
    G_MFPlatTentado := True;
    G_MFPlatHandle := GetModuleHandle('mfplat.dll');
    if G_MFPlatHandle = 0 then
      G_MFPlatHandle := LoadLibrary('mfplat.dll');
    if G_MFPlatHandle <> 0 then
    begin
      @G_MFStartup := GetProcAddress(G_MFPlatHandle, 'MFStartup');
      @G_MFShutdown := GetProcAddress(G_MFPlatHandle, 'MFShutdown');
      @G_MFCreateAttributes := GetProcAddress(G_MFPlatHandle, 'MFCreateAttributes');
    end;
  end;
  Result := Assigned(G_MFStartup) and Assigned(G_MFShutdown) and Assigned(G_MFCreateAttributes);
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

{ TMFMediaEngineNotify }

constructor TMFMediaEngineNotify.Create(AOwner: TDirectShowPlayer);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TMFMediaEngineNotify.EventNotify(event, param1, param2: DWORD): HResult;
begin
  if FOwner <> nil then
    FOwner.ProcessarEventoME(event);
  Result := S_OK;
end;

{ TSampleGrabberCBImpl }

constructor TSampleGrabberCBImpl.Create(AOwner: TDirectShowPlayer);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TSampleGrabberCBImpl.SampleCB(SampleTime: Double; pSample: IUnknown): HResult;
begin
  Result := S_OK;
end;

function TSampleGrabberCBImpl.BufferCB(SampleTime: Double; pBuffer: PByte; BufferLen: Longint): HResult;
begin
  if (FOwner <> nil) and (pBuffer <> nil) and (BufferLen > 0) then
    FOwner.ProcessarSampleBufferCB(pBuffer, BufferLen);
  Result := S_OK;
end;

{ TDirectShowPlayer }

constructor TDirectShowPlayer.Create;
begin
  inherited Create;
  FComInitHR := CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
  InitializeCriticalSection(FSGCritSec);
  FMFStateEvent := CreateEvent(nil, True, False, nil);
  FMEStateEvent := CreateEvent(nil, True, False, nil);
  FBackendPreferido := vpbAutoGPU;
  FCarregado := False;
  FEstaTocando := False;
  FUsandoMF := False;
  FUsandoME := False;
  FUsandoSampleGrabber := False;
  FUsandoTextureMode := False;
  FSlotIdxVinculado := 0;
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
  FSeekPendingMF := False;
  FLastSeekTargetSeg := 0;
  FLastSeekTick := 0;
  FFFprobeDurationChecked := False;
  FFimDeMidiaDetectado := False;
end;

destructor TDirectShowPlayer.Destroy;
begin
  try
    Fechar;
  except
  end;
  DeleteCriticalSection(FSGCritSec);
  if FMFStateEvent <> 0 then
  begin
    CloseHandle(FMFStateEvent);
    FMFStateEvent := 0;
  end;
  if FMEStateEvent <> 0 then
  begin
    CloseHandle(FMEStateEvent);
    FMEStateEvent := 0;
  end;
  if (FComInitHR = S_OK) or (FComInitHR = S_FALSE) then
    CoUninitialize;
  inherited Destroy;
end;

procedure TDirectShowPlayer.LimparInterfaces;
begin
  if FMediaEngine <> nil then
  begin
    try
      FMediaEngine.SetMuted(True);
      FMediaEngine.Pause;
      FMediaEngine.Shutdown;
    except
    end;
  end;
  if FMECallbackObj <> nil then
    FMECallbackObj.FOwner := nil;
  FMECallbackObj := nil;
  FMECallback := nil;
  FMediaEngine := nil;
  FWicBitmap := nil;
  FWicFactory := nil;
  if FMFPlatStarted and Assigned(G_MFShutdown) then
  begin
    try
      G_MFShutdown;
    except
    end;
  end;
  FMFPlatStarted := False;
  FUsandoME := False;
  FMEUsandoDxgi := False;
  FMEReady := False;
  FMEError := False;
  FMEHasVideo := False;
  FMEEnded := False;
  FNativeW := 0;
  FNativeH := 0;
  FForcePullNextFrame := False;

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
  FSeekPendingMF := False;
  FLastSeekTargetSeg := 0;
  FLastSeekTick := 0;

  if FSampleGrabber <> nil then
  begin
    try
      FSampleGrabber.SetCallback(nil, 1);
    except
    end;
  end;
  if FSGCallbackObj <> nil then
    FSGCallbackObj.FOwner := nil;
  FSGCallbackObj := nil;
  FSGCallback := nil;
  FSampleGrabber := nil;
  FSGNullFilter := nil;
  FSGFilter := nil;
  FUsandoSampleGrabber := False;

  EnterCriticalSection(FSGCritSec);
  try
    if FSGBuf <> nil then
    begin
      FreeMem(FSGBuf);
      FSGBuf := nil;
    end;
    FSGBufCap := 0;
    FSGWidth := 0;
    FSGHeight := 0;
    FSGDirty := False;
  finally
    LeaveCriticalSection(FSGCritSec);
  end;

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

  FUsandoTextureMode := False;
  FOnPushSwFrame := nil;
  FCarregado := False;
  FEstaTocando := False;
  FFimDeMidiaDetectado := False;
  FIsLiveCapture := False;
end;

procedure TDirectShowPlayer.Fechar;
begin
  FCargaGen := (FCargaGen + 1) and $7FFFFFFF;
  if FMediaEngine <> nil then
  begin
    try
      FMediaEngine.SetMuted(True);
      FMediaEngine.Pause;
    except
    end;
  end;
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
  FCaminhoEfetivo := '';
  FParentHwnd := 0;
  FLastWidth := 0;
  FLastHeight := 0;
  FDuracaoCacheSeg := 0;
  FPendingPlay := False;
  FPendingSeekSeg := -1;
  FFFprobeDurationChecked := False;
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

function TDirectShowPlayer.EsperarEventoCOMSeguro(AEvent: THandle; ATimeoutMs: Cardinal;
  APumpWindowMsgs: Boolean): Boolean;
var
  T0, Elapsed, SliceMs: Cardinal;
  WaitRes: DWORD;
  Msg: TMsg;
begin
  Result := False;
  if AEvent = 0 then Exit;
  T0 := GetTickCount;
  while True do
  begin
    if WaitForSingleObject(AEvent, 0) = WAIT_OBJECT_0 then
    begin
      Result := True;
      Exit;
    end;
    Elapsed := GetTickCount - T0;
    if Elapsed >= ATimeoutMs then Exit;
    SliceMs := Min(Cardinal(25), ATimeoutMs - Elapsed);

    if APumpWindowMsgs then
    begin
      WaitRes := MsgWaitForMultipleObjects(1, AEvent, False, SliceMs, QS_ALLINPUT);
      if WaitRes = WAIT_OBJECT_0 then
      begin
        Result := True;
        Exit;
      end;
      if not BombearMensagensDeCarga then Exit;
    end
    else
    begin
      { Entrega mensagens COM STA (SendMessage) e WM_PAINT sem despachar cliques reentrantes }
      WaitRes := MsgWaitForMultipleObjects(1, AEvent, False, SliceMs, QS_SENDMESSAGE or QS_PAINT);
      if WaitRes = WAIT_OBJECT_0 then
      begin
        Result := True;
        Exit;
      end;
      PeekMessage(Msg, 0, 0, 0, PM_NOREMOVE or PM_QS_SENDMESSAGE_DS);
      while PeekMessage(Msg, 0, WM_PAINT, WM_PAINT, PM_REMOVE) do
        DispatchMessage(Msg);
    end;
  end;
end;

procedure TDirectShowPlayer.ProcessarEventoMF(pEventHeader: PMFPEventHeader);
var
  PV: TPropVariant;
  EvCreated: PMFPMediaItemCreatedEvent;
begin
  if pEventHeader = nil then Exit;
  if Failed(pEventHeader^.hrEvent) then
  begin
    FMFError := True;
    if FMFStateEvent <> 0 then SetEvent(FMFStateEvent);
    Exit;
  end;

  case pEventHeader^.eEventType of
    MFP_EVENT_TYPE_MEDIAITEM_CREATED:
      begin
        EvCreated := PMFPMediaItemCreatedEvent(pEventHeader);
        if (EvCreated <> nil) and (EvCreated^.pMediaItem <> nil) and (FMFPlayer <> nil) then
        begin
          FMFItem := EvCreated^.pMediaItem;
          FillChar(PV, SizeOf(PV), 0);
          if Succeeded(FMFItem.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
            FDuracaoCacheSeg := PV.hVal / 10000000.0;
          if Failed(FMFPlayer.SetMediaItem(FMFItem)) then
          begin
            FMFError := True;
            if FMFStateEvent <> 0 then SetEvent(FMFStateEvent);
          end;
        end
        else
        begin
          FMFError := True;
          if FMFStateEvent <> 0 then SetEvent(FMFStateEvent);
        end;
      end;

    MFP_EVENT_TYPE_MEDIAITEM_SET:
      begin
        FMFItemReady := True;
        if FMFStateEvent <> 0 then SetEvent(FMFStateEvent);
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

          if FPendingSeekSeg >= 0 then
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
      begin
        FEstaTocando := False;
        if FMFPlayer <> nil then
          FMFPlayer.UpdateVideo;
      end;

    MFP_EVENT_TYPE_STOP:
      FEstaTocando := False;

    MFP_EVENT_TYPE_POSITION_SET:
      begin
        FSeekPendingMF := False;
        if FMFPlayer <> nil then
          FMFPlayer.UpdateVideo;
      end;

    MFP_EVENT_TYPE_FRAME_STEP:
      begin
        FEstaTocando := False;
        FSeekPendingMF := False;
        if FMFPlayer <> nil then
          FMFPlayer.UpdateVideo;
      end;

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
      begin
        FMFError := True;
        if FMFStateEvent <> 0 then SetEvent(FMFStateEvent);
      end;
  end;
end;

function TDirectShowPlayer.TentarCarregarMediaFoundation(const ACaminho: string; AParentHwnd: HWND): Boolean;
var
  WidePath: WideString;
  HR: HResult;
  PV: TPropVariant;
  IsNetPath: Boolean;
  WaitMs, Gen: Cardinal;
begin
  Result := False;
  Gen := FCargaGen;
  if (AParentHwnd = 0) or (not IsWindow(AParentHwnd)) then
    Exit;
  if not GarantirMFPlayDLL then Exit;

  WidePath := ACaminho;
  IsNetPath := EhCaminhoRede(ACaminho);
  FMFItemReady := False;
  FMFError := False;
  if FMFStateEvent <> 0 then ResetEvent(FMFStateEvent);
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

    if IsNetPath then
    begin
      { Fallback de rede sem cache local: cria item assincrono para nao congelar a UI em SMB }
      HR := FMFPlayer.CreateMediaItemFromURL(PWideChar(WidePath), False, 0, FMFItem);
      if Failed(HR) then
      begin
        LimparInterfaces;
        Exit;
      end;
      WaitMs := 1800;
    end
    else
    begin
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
      WaitMs := 220;
    end;

    { Aguarda pelo evento de topologia pronta sem travar fila de mensagens }
    EsperarEventoCOMSeguro(FMFStateEvent, WaitMs, True);

    { Outra carga/fechamento aconteceu durante a espera: esta aqui nao vale mais }
    if (FCargaGen <> Gen) or (FMFPlayer = nil) then
      Exit;

    if FMFError then
    begin
      LimparInterfaces;
      Exit;
    end;

    FUsandoMF := True;
    FCarregado := True;
    SetVolume(FVolumeLinear);
    if (AParentHwnd <> 0) and IsWindowVisible(AParentHwnd) then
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

  { Adiciona o Enhanced Video Renderer (EVR GPU) com IID_IBaseFilter }
  if (AParentHwnd <> 0) and IsWindow(AParentHwnd) then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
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
              if (Rct.Right > 4) and (Rct.Bottom > 4) then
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

procedure TDirectShowPlayer.ProcessarEventoME(AEvent: DWORD);
begin
  case AEvent of
    MF_ME_EVENT_LOADEDDATA,
    MF_ME_EVENT_CANPLAY,
    MF_ME_EVENT_FIRSTFRAMEREADY:
      begin
        FMEReady := True;
        if FMEStateEvent <> 0 then SetEvent(FMEStateEvent);
      end;
    MF_ME_EVENT_ERROR:
      begin
        FMEError := True;
        if FMEStateEvent <> 0 then SetEvent(FMEStateEvent);
      end;
    MF_ME_EVENT_ENDED:
      begin
        FMEEnded := True;
        FFimDeMidiaDetectado := True;
      end;
  end;
end;

procedure TDirectShowPlayer.ProcessarSampleBufferCB(pBuffer: PByte; BufferLen: Longint);
begin
  if (pBuffer = nil) or (BufferLen <= 0) then Exit;
  EnterCriticalSection(FSGCritSec);
  try
    if BufferLen > FSGBufCap then
    begin
      ReallocMem(FSGBuf, BufferLen);
      FSGBufCap := BufferLen;
    end;
    Move(pBuffer^, FSGBuf^, BufferLen);
    FSGDirty := True;
  finally
    LeaveCriticalSection(FSGCritSec);
  end;
end;

function TDirectShowPlayer.TransferirQuadroMediaEngineWIC(ASlotIdx: Integer;
  ABitmapDest: TBitmap): Boolean;
var
  HR: HResult;
  Rct: TRect;
  Bdr: TMFARGB;
  Lock: IWICBitmapLock;
  Stride, BufSz: UINT;
  PData: PByte;
  Y, RowBytes: Integer;
  SrcRow, DstRow: PByte;
begin
  Result := False;
  if (FMediaEngine = nil) or (FNativeW <= 0) or (FNativeH <= 0) then Exit;

  if FWicFactory = nil then
  begin
    HR := CoCreateInstance(CLSID_WICImagingFactory1, nil, CLSCTX_INPROC_SERVER,
      IID_IWICImagingFactory, FWicFactory);
    if Failed(HR) or (FWicFactory = nil) then Exit;
  end;

  if FWicBitmap = nil then
  begin
    HR := FWicFactory.CreateBitmap(FNativeW, FNativeH, GUID_WICPixelFormat32bppBGRA,
      WICBitmapCacheOnLoad, FWicBitmap);
    if Failed(HR) or (FWicBitmap = nil) then Exit;
  end;

  Rct := Rect(0, 0, FNativeW, FNativeH);
  FillChar(Bdr, SizeOf(Bdr), 0);
  HR := FMediaEngine.TransferVideoFrame(FWicBitmap, nil, Rct, @Bdr);
  if Failed(HR) then Exit;

  Lock := nil;
  if Failed(FWicBitmap.Lock(nil, WICBitmapLockRead, Lock)) or (Lock = nil) then Exit;
  try
    if Failed(Lock.GetStride(Stride)) or Failed(Lock.GetDataPointer(BufSz, PData)) or
       (PData = nil) or (Stride = 0) then Exit;

    if ABitmapDest <> nil then
    begin
      ABitmapDest.PixelFormat := pf32bit;
      ABitmapDest.Width := FNativeW;
      ABitmapDest.Height := FNativeH;
      RowBytes := FNativeW * 4;
      for Y := 0 to FNativeH - 1 do
      begin
        SrcRow := PByte(Integer(PData) + Y * Integer(Stride));
        DstRow := ABitmapDest.ScanLine[Y];
        Move(SrcRow^, DstRow^, RowBytes);
      end;
    end;

    if (ASlotIdx >= 0) and Assigned(FOnPushSwFrame) then
      FOnPushSwFrame(ASlotIdx, PData, Integer(Stride), FNativeW, FNativeH, True);
    Result := True;
  finally
    Lock := nil;
  end;
end;

function TDirectShowPlayer.TentarCarregarMediaEngine(const ACaminho: string;
  const ADxgiMgr: IUnknown; const AInitTex11: IUnknown; ATargW, ATargH, APrerollMs: Integer;
  AStartPaused: Boolean; out AFirstFrameDxgi: Boolean): Boolean;
var
  Attr: IMFAttributes;
  Factory: IMFMediaEngineClassFactory;
  WUrl: WideString;
  HR: HResult;
  T0, WaitReadyMs, WaitFrameMs: Cardinal;
  NW, NH: DWORD;
  Dur: Double;
  Pts: Int64;
  Rct: TRect;
  Bdr: TMFARGB;
  PassDxgi: Integer;
  UseMgr: IUnknown;
  TickOK: Boolean;
begin
  Result := False;
  AFirstFrameDxgi := False;
  if not GarantirMFPlatDLL then Exit;
  if Failed(G_MFStartup(MF_VERSION, MFSTARTUP_LITE)) then Exit;
  FMFPlatStarted := True;

  if Failed(CoCreateInstance(CLSID_MFMediaEngineClassFactory, nil, CLSCTX_INPROC_SERVER,
     IID_IMFMediaEngineClassFactory, Factory)) or (Factory = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;

  for PassDxgi := 0 to 1 do
  begin
    if (PassDxgi = 0) and (ADxgiMgr <> nil) then
      UseMgr := ADxgiMgr
    else if PassDxgi = 0 then
    begin
      UseMgr := nil;
      { Sem DxgiMgr: tenta direto WIC neste passe e nao repete }
    end
    else
      Break;

    FMEReady := False;
    FMEError := False;
    FMEEnded := False;
    FMEUsandoDxgi := UseMgr <> nil;
    if FMEStateEvent <> 0 then ResetEvent(FMEStateEvent);
    Attr := nil;
    if Failed(G_MFCreateAttributes(Attr, 6)) or (Attr = nil) then Continue;

    if FMECallbackObj <> nil then FMECallbackObj.FOwner := nil;
    FMECallbackObj := TMFMediaEngineNotify.Create(Self);
    FMECallback := FMECallbackObj;
    Attr.SetUnknown(MF_MEDIA_ENGINE_CALLBACK, FMECallback);
    Attr.SetUINT32(MF_MEDIA_ENGINE_VIDEO_OUTPUT_FORMAT, DXGI_FORMAT_B8G8R8A8_UNORM);
    if UseMgr <> nil then
      Attr.SetUnknown(MF_MEDIA_ENGINE_DXGI_MANAGER, UseMgr);

    FMediaEngine := nil;
    HR := Factory.CreateInstance(MF_MEDIA_ENGINE_REAL_TIME_MODE, Attr, FMediaEngine);
    if Succeeded(HR) and (FMediaEngine <> nil) then
    begin
      WUrl := NormalizarUrlArquivoParaMediaEngine(ACaminho);
      HR := FMediaEngine.SetSource(PWideChar(WUrl));
      if Succeeded(HR) then
      begin
        WaitReadyMs := Cardinal(Max(1800, APrerollMs));
        EsperarEventoCOMSeguro(FMEStateEvent, WaitReadyMs, False);

        if (not FMEError) and (FMEReady or (FMediaEngine.GetReadyState >= 3)) then
          Break;
      end;
      try
        FMediaEngine.Shutdown;
      except
      end;
      FMediaEngine := nil;
    end;

    if UseMgr = nil then Break;
    { Em caminho de rede que sofreu timeout (nao erro de codec DXGI), evita repetir outro timeout de 1.8s }
    if EhCaminhoRede(ACaminho) and (not FMEError) then Break;

    { Se falhou com DXGI manager, tenta fallback WIC Frame-Server sem DXGI Manager }
    if ADxgiMgr <> nil then
    begin
      FMEReady := False;
      FMEError := False;
      FMEEnded := False;
      FMEUsandoDxgi := False;
      if FMEStateEvent <> 0 then ResetEvent(FMEStateEvent);
      Attr := nil;
      if Succeeded(G_MFCreateAttributes(Attr, 4)) and (Attr <> nil) then
      begin
        if FMECallbackObj <> nil then FMECallbackObj.FOwner := nil;
        FMECallbackObj := TMFMediaEngineNotify.Create(Self);
        FMECallback := FMECallbackObj;
        Attr.SetUnknown(MF_MEDIA_ENGINE_CALLBACK, FMECallback);
        Attr.SetUINT32(MF_MEDIA_ENGINE_VIDEO_OUTPUT_FORMAT, DXGI_FORMAT_B8G8R8A8_UNORM);
        FMediaEngine := nil;
        HR := Factory.CreateInstance(MF_MEDIA_ENGINE_REAL_TIME_MODE, Attr, FMediaEngine);
        if Succeeded(HR) and (FMediaEngine <> nil) then
        begin
          WUrl := NormalizarUrlArquivoParaMediaEngine(ACaminho);
          if Succeeded(FMediaEngine.SetSource(PWideChar(WUrl))) then
          begin
            WaitReadyMs := Cardinal(Max(1800, APrerollMs));
            EsperarEventoCOMSeguro(FMEStateEvent, WaitReadyMs, False);
            if (not FMEError) and (FMEReady or (FMediaEngine.GetReadyState >= 3)) then
              Break;
          end;
          try
            FMediaEngine.Shutdown;
          except
          end;
          FMediaEngine := nil;
        end;
      end;
    end;
    Break;
  end;

  if FMediaEngine = nil then
  begin
    LimparInterfaces;
    Exit;
  end;

  FMEHasVideo := FMediaEngine.HasVideo;
  if (not FMEHasVideo) and (not FMediaEngine.HasAudio) then
  begin
    LimparInterfaces;
    Exit;
  end;

  FDuracaoCacheSeg := 0;
  Dur := FMediaEngine.GetDuration;
  if (not IsNan(Dur)) and (Dur > 0) and (Dur < 864000.0) then
    FDuracaoCacheSeg := Dur;

  if FMEHasVideo then
  begin
    NW := 0; NH := 0;
    FMediaEngine.GetNativeVideoSize(NW, NH);
    FNativeW := Integer(NW);
    FNativeH := Integer(NH);
    if (FNativeW <= 0) or (FNativeH <= 0) then
    begin
      FNativeW := Max(1, ATargW);
      FNativeH := Max(1, ATargH);
    end;
  end;

  { Silencio total durante pre-roll para nao vazar clique de audio antes da transicao }
  FMediaEngine.SetMuted(True);
  FMediaEngine.SetVolume(0.0);
  FMediaEngine.SetLoop(FLoop and (FMarkOutSeg <= 0));
  if FRate <> 1.0 then
  begin
    FMediaEngine.SetDefaultPlaybackRate(FRate);
    FMediaEngine.SetPlaybackRate(FRate);
  end;
  if FMarkInSeg > 0 then
    FMediaEngine.SetCurrentTime(FMarkInSeg);

  if FMEHasVideo and (APrerollMs > 0) then
  begin
    FMediaEngine.Play;
    WaitFrameMs := Cardinal(Max(80, APrerollMs));
    T0 := GetTickCount;
    TickOK := False;
    while (not FMEError) and ((GetTickCount - T0) < WaitFrameMs) do
    begin
      Pts := -1;
      if FMediaEngine.OnVideoStreamTick(Pts) = S_OK then
      begin
        TickOK := True;
        Break;
      end;
      Sleep(4);
    end;

    if TickOK or (FMediaEngine.GetReadyState >= 3) then
    begin
      if FMEUsandoDxgi and (AInitTex11 <> nil) and (ATargW > 0) and (ATargH > 0) then
      begin
        Rct := Rect(0, 0, ATargW, ATargH);
        FillChar(Bdr, SizeOf(Bdr), 0);
        if Succeeded(FMediaEngine.TransferVideoFrame(AInitTex11, nil, Rct, @Bdr)) then
          AFirstFrameDxgi := True
        else
        begin
          FMEUsandoDxgi := False;
          TransferirQuadroMediaEngineWIC(FSlotIdxVinculado, nil);
        end;
      end
      else
        TransferirQuadroMediaEngineWIC(FSlotIdxVinculado, nil);
    end;

    if AStartPaused then
    begin
      FMediaEngine.Pause;
      if FMarkInSeg > 0 then
        FMediaEngine.SetCurrentTime(FMarkInSeg)
      else
        FMediaEngine.SetCurrentTime(0);
      FEstaTocando := False;
    end
    else
      FEstaTocando := True;
  end
  else
  begin
    if AStartPaused then
    begin
      FMediaEngine.Pause;
      FEstaTocando := False;
    end
    else
    begin
      FMediaEngine.Play;
      FEstaTocando := True;
    end;
  end;

  FMediaEngine.SetMuted(FMudo);
  FMediaEngine.SetVolume(FVolumeLinear / 100.0);

  FUsandoME := True;
  FUsandoTextureMode := True;
  FCarregado := True;
  Result := True;
end;

function TDirectShowPlayer.TentarCarregarDirectShowSampleGrabber(const ACaminho: string;
  AStartPaused: Boolean): Boolean;
var
  WidePath: WideString;
  HR: HResult;
  SrcFilter: IUnknown;
  CapBuilder: ICaptureGraphBuilder2;
  MT: TAMMediaType;
  PVIH: PVideoInfoHeader;
  Rendered: Boolean;
  DurInt: Int64;
  W, H: Integer;
  T0: Cardinal;
begin
  Result := False;
  WidePath := ACaminho;
  if Failed(CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER, IID_IGraphBuilder, FGraph)) or
     (FGraph = nil) then Exit;
  if Failed(CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER,
     IID_ICaptureGraphBuilder2, CapBuilder)) or (CapBuilder = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;
  CapBuilder.SetFiltergraph(FGraph);

  if Failed(CoCreateInstance(CLSID_SampleGrabber, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FSGFilter)) or
     (FSGFilter = nil) or
     Failed(FSGFilter.QueryInterface(IID_ISampleGrabber, FSampleGrabber)) or (FSampleGrabber = nil) or
     Failed(CoCreateInstance(CLSID_NullRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FSGNullFilter)) or
     (FSGNullFilter = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;

  FillChar(MT, SizeOf(MT), 0);
  MT.majortype := MEDIATYPE_Video;
  MT.subtype := MEDIASUBTYPE_RGB32;
  FSampleGrabber.SetMediaType(MT);
  FSampleGrabber.SetOneShot(False);
  FSampleGrabber.SetBufferSamples(False);

  if Failed(FGraph.AddFilter(FSGFilter, 'Sample Grabber')) or
     Failed(FGraph.AddFilter(FSGNullFilter, 'Null Renderer')) then
  begin
    LimparInterfaces;
    Exit;
  end;

  Rendered := False;
  SrcFilter := nil;
  if Succeeded(FGraph.AddSourceFilter(PWideChar(WidePath), 'Media Source', SrcFilter)) and
     (SrcFilter <> nil) then
  begin
    HR := CapBuilder.RenderStream(nil, @MEDIATYPE_Video, SrcFilter, FSGFilter, FSGNullFilter);
    Rendered := Succeeded(HR);
    if Rendered then
      CapBuilder.RenderStream(nil, @MEDIATYPE_Audio, SrcFilter, nil, nil);
  end;

  if not Rendered then
  begin
    LimparInterfaces;
    Exit;
  end;

  W := 0; H := 0;
  FillChar(MT, SizeOf(MT), 0);
  if Succeeded(FSampleGrabber.GetConnectedMediaType(MT)) then
  begin
    try
      if IsEqualGUID(MT.formattype, FORMAT_VideoInfo) and (MT.pbFormat <> nil) and
         (MT.cbFormat >= SizeOf(TVideoInfoHeader)) then
      begin
        PVIH := PVideoInfoHeader(MT.pbFormat);
        W := Abs(PVIH^.bmiHeader.biWidth);
        FSGTopDown := PVIH^.bmiHeader.biHeight < 0;
        H := Abs(PVIH^.bmiHeader.biHeight);
      end;
    finally
      if MT.pbFormat <> nil then CoTaskMemFree(MT.pbFormat);
      MT.pUnk := nil;
    end;
  end;

  if (W <= 0) or (H <= 0) then
  begin
    LimparInterfaces;
    Exit;
  end;

  EnterCriticalSection(FSGCritSec);
  try
    FSGWidth := W;
    FSGHeight := H;
    FSGDirty := False;
  finally
    LeaveCriticalSection(FSGCritSec);
  end;
  FNativeW := W;
  FNativeH := H;

  FSGCallbackObj := TSampleGrabberCBImpl.Create(Self);
  FSGCallback := FSGCallbackObj;
  FSampleGrabber.SetCallback(FSGCallback, 1);

  FGraph.QueryInterface(IID_IMediaControl, FMediaControl);
  FGraph.QueryInterface(IID_IMediaSeeking, FMediaSeeking);
  FGraph.QueryInterface(IID_IMediaEventEx, FMediaEvent);
  FGraph.QueryInterface(IID_IVideoWindow, FVideoWindow);
  FGraph.QueryInterface(IID_IBasicAudio, FBasicAudio);

  if FVideoWindow <> nil then
  begin
    FVideoWindow.Set_AutoShow(0);
    FVideoWindow.Set_Visible(0);
  end;

  FDuracaoCacheSeg := 0;
  if (FMediaSeeking <> nil) and Succeeded(FMediaSeeking.GetDuration(DurInt)) and (DurInt > 0) then
    FDuracaoCacheSeg := DurInt / 10000000.0;

  FUsandoSampleGrabber := True;
  FUsandoTextureMode := True;
  FCarregado := True;

  if FBasicAudio <> nil then FBasicAudio.Set_Volume(-10000);
  if FMediaControl <> nil then
  begin
    FMediaControl.Run;
    T0 := GetTickCount;
    while (not FSGDirty) and ((GetTickCount - T0) < 250) do
      Sleep(5);
    if AStartPaused then
    begin
      FMediaControl.Pause;
      SetPosicaoSeg(FMarkInSeg);
      FEstaTocando := False;
    end
    else
      FEstaTocando := True;
  end;
  if FRate <> 1.0 then
    SetRate(FRate);
  SetVolume(FVolumeLinear);
  Result := True;
end;

function TDirectShowPlayer.CarregarArquivo(const ACaminho: string; AParentHwnd: HWND): Boolean;
var
  Rct: TRect;
  Efetivo: string;
  Gen: Cardinal;
begin
  Result := False;
  Fechar;
  Gen := FCargaGen;

  Efetivo := NetMediaCache.ResolverCaminhoEfetivoRapido(ACaminho);
  if (Efetivo = '') or (not ArquivoExisteFast(Efetivo)) then Exit;

  FCaminho := ACaminho;
  FCaminhoEfetivo := Efetivo;
  FParentHwnd := AParentHwnd;
  if AParentHwnd <> 0 then
  begin
    Windows.GetClientRect(AParentHwnd, Rct);
    FLastWidth := Rct.Right;
    FLastHeight := Rct.Bottom;
  end;

  if FBackendPreferido = vpbDirectShowEVR then
  begin
    Result := TentarCarregarDirectShowEVR(Efetivo, AParentHwnd);
    if (not Result) and (FCargaGen = Gen) then
      Result := TentarCarregarMediaFoundation(Efetivo, AParentHwnd);
  end
  else
  begin
    { Padrao vMix GPU: Media Foundation DXVA2/EVR primario + DirectShow EVR fallback }
    Result := TentarCarregarMediaFoundation(Efetivo, AParentHwnd);
    if (not Result) and (FCargaGen = Gen) then
      Result := TentarCarregarDirectShowEVR(Efetivo, AParentHwnd);
  end;
end;

function TDirectShowPlayer.CarregarArquivoPausado(const ACaminho: string; AParentHwnd: HWND;
  AStartSeg: Double): Boolean;
var
  OrigMute: Boolean;
  OrigVol: Integer;
  StartTick, Gen: Cardinal;
  TargetPos: Double;
  MFState: DWORD;
  DSState: OAFilterState;
  PV: TPropVariant;
  DurInt: Int64;
begin
  Result := False;
  OrigMute := FMudo;
  OrigVol := FVolumeLinear;

  if not CarregarArquivo(ACaminho, AParentHwnd) then Exit;
  Result := True;
  Gen := FCargaGen;

  try
    TargetPos := AStartSeg;
    if (TargetPos <= 0) and (FMarkInSeg > 0) then
      TargetPos := FMarkInSeg;
    if TargetPos < 0 then
      TargetPos := 0;

    if FUsandoMF and (FMFPlayer <> nil) then
    begin
      FPendingPlay := False;
      FMFPlayer.SetMute(True);
      FMFPlayer.SetVolume(0);

      StartTick := GetTickCount;
      while (not FMFItemReady) and (not FMFError) and ((GetTickCount - StartTick) < 450) do
      begin
        if (not BombearMensagensDeCarga) or (FCargaGen <> Gen) then
        begin
          Result := False;
          Exit;
        end;
        if FMFItemReady or FMFError then Break;
        Sleep(5);
      end;

      if FDuracaoCacheSeg <= 0 then
      begin
        FillChar(PV, SizeOf(PV), 0);
        if Succeeded(FMFPlayer.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
          FDuracaoCacheSeg := PV.hVal / 10000000.0
        else if FMFItem <> nil then
        begin
          FillChar(PV, SizeOf(PV), 0);
          if Succeeded(FMFItem.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
            FDuracaoCacheSeg := PV.hVal / 10000000.0;
        end;
      end;

      if (FDuracaoCacheSeg > 0.1) and (TargetPos > FDuracaoCacheSeg - 0.05) then
        TargetPos := FDuracaoCacheSeg - 0.05;

      { Preroll silencioso de ~65ms para materializar o swapchain EVR do frame inicial }
      FMFPlayer.Play;
      StartTick := GetTickCount;
      while (GetTickCount - StartTick) < 65 do
      begin
        if (not BombearMensagensDeCarga) or (FCargaGen <> Gen) then
        begin
          Result := False;
          Exit;
        end;
        Sleep(5);
      end;

      FMFPlayer.Pause;
      StartTick := GetTickCount;
      while (GetTickCount - StartTick) < 90 do
      begin
        if (not BombearMensagensDeCarga) or (FCargaGen <> Gen) then
        begin
          Result := False;
          Exit;
        end;
        MFState := 0;
        if Succeeded(FMFPlayer.GetState(MFState)) and (MFState = MFP_MEDIAPLAYER_STATE_PAUSED) then
          Break;
        Sleep(5);
      end;
      FEstaTocando := False;

      SetPosicaoSeg(TargetPos);
      StartTick := GetTickCount;
      while FSeekPendingMF and ((GetTickCount - StartTick) < 100) do
      begin
        if (not BombearMensagensDeCarga) or (FCargaGen <> Gen) then
        begin
          Result := False;
          Exit;
        end;
        Sleep(5);
      end;
      FMFPlayer.UpdateVideo;
    end
    else if FMediaControl <> nil then
    begin
      if FBasicAudio <> nil then
        FBasicAudio.Set_Volume(-10000);
      FMediaControl.Pause;
      DSState := State_Paused;
      FMediaControl.GetState(250, DSState);
      if (FDuracaoCacheSeg <= 0) and (FMediaSeeking <> nil) then
      begin
        DurInt := 0;
        if Succeeded(FMediaSeeking.GetDuration(DurInt)) and (DurInt > 0) then
          FDuracaoCacheSeg := DurInt / 10000000.0;
      end;
      if (FDuracaoCacheSeg > 0.1) and (TargetPos > FDuracaoCacheSeg - 0.05) then
        TargetPos := FDuracaoCacheSeg - 0.05;
      SetPosicaoSeg(TargetPos);
      if FEvrDisplay <> nil then
        FEvrDisplay.RepaintVideo;
      FEstaTocando := False;
    end;
  finally
    FMudo := OrigMute;
    FVolumeLinear := OrigVol;
    SetVolume(OrigVol);
  end;
end;

function TDirectShowPlayer.CarregarArquivoParaTextura(const ACaminho: string;
  const ADxgiMgr, AInitTex11: IUnknown; ATargW, ATargH, ASlotIdx, APrerollMs: Integer;
  APushSwFrame: TOnPushBgraFrame; AStartPaused: Boolean;
  out AFirstFrameDxgi: Boolean): Boolean;
var
  DummyDxgi: Boolean;
  Efetivo: string;
begin
  Result := False;
  AFirstFrameDxgi := False;
  Fechar;

  Efetivo := NetMediaCache.ResolverCaminhoEfetivoRapido(ACaminho);
  if (Efetivo = '') or (not ArquivoExisteFast(Efetivo)) then Exit;

  FCaminho := ACaminho;
  FCaminhoEfetivo := Efetivo;
  FParentHwnd := 0;
  FSlotIdxVinculado := ASlotIdx and 1;
  FOnPushSwFrame := APushSwFrame;

  if FBackendPreferido <> vpbDirectShowEVR then
    Result := TentarCarregarMediaEngine(Efetivo, ADxgiMgr, AInitTex11, ATargW, ATargH,
      APrerollMs, AStartPaused, AFirstFrameDxgi);

  if not Result then
  begin
    Result := TentarCarregarDirectShowSampleGrabber(Efetivo, AStartPaused);
    if Result then
      PuxarQuadroParaTextura(FSlotIdxVinculado, nil, ATargW, ATargH, DummyDxgi);
  end;
end;

function TDirectShowPlayer.CarregarCameraParaTextura(const ADeviceSpec: string;
  ASlotIdx: Integer; APushSwFrame: TOnPushBgraFrame; APrerollMs: Integer): Boolean;
var
  HR: HResult;
  SrcFilter: IUnknown;
  CapBuilder: ICaptureGraphBuilder2;
  MT: TAMMediaType;
  PVIH: PVideoInfoHeader;
  Rendered, DummyDxgi: Boolean;
  W, H: Integer;
  T0: Cardinal;
begin
  Result := False;
  Fechar;
  if Trim(ADeviceSpec) = '' then Exit;
  if not CriarFiltroCameraDirectShow(ADeviceSpec, SrcFilter) or (SrcFilter = nil) then Exit;

  FCaminho := ADeviceSpec;
  FParentHwnd := 0;
  FSlotIdxVinculado := ASlotIdx and 1;
  FOnPushSwFrame := APushSwFrame;

  if Failed(CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER, IID_IGraphBuilder, FGraph)) or
     (FGraph = nil) then Exit;
  if Failed(CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER,
     IID_ICaptureGraphBuilder2, CapBuilder)) or (CapBuilder = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;
  CapBuilder.SetFiltergraph(FGraph);

  if Failed(CoCreateInstance(CLSID_SampleGrabber, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FSGFilter)) or
     (FSGFilter = nil) or
     Failed(FSGFilter.QueryInterface(IID_ISampleGrabber, FSampleGrabber)) or (FSampleGrabber = nil) or
     Failed(CoCreateInstance(CLSID_NullRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FSGNullFilter)) or
     (FSGNullFilter = nil) then
  begin
    LimparInterfaces;
    Exit;
  end;

  FillChar(MT, SizeOf(MT), 0);
  MT.majortype := MEDIATYPE_Video;
  MT.subtype := MEDIASUBTYPE_RGB32;
  FSampleGrabber.SetMediaType(MT);
  FSampleGrabber.SetOneShot(False);
  FSampleGrabber.SetBufferSamples(False);

  if Failed(FGraph.AddFilter(SrcFilter, 'UVC Capture Source')) or
     Failed(FGraph.AddFilter(FSGFilter, 'Sample Grabber')) or
     Failed(FGraph.AddFilter(FSGNullFilter, 'Null Renderer')) then
  begin
    LimparInterfaces;
    Exit;
  end;

  HR := CapBuilder.RenderStream(@PIN_CATEGORY_PREVIEW, @MEDIATYPE_Video, SrcFilter, FSGFilter, FSGNullFilter);
  if Failed(HR) then
    HR := CapBuilder.RenderStream(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Video, SrcFilter, FSGFilter, FSGNullFilter);
  Rendered := Succeeded(HR);
  if not Rendered then
  begin
    LimparInterfaces;
    Exit;
  end;

  W := 0; H := 0;
  FillChar(MT, SizeOf(MT), 0);
  if Succeeded(FSampleGrabber.GetConnectedMediaType(MT)) then
  begin
    try
      if IsEqualGUID(MT.formattype, FORMAT_VideoInfo) and (MT.pbFormat <> nil) and
         (MT.cbFormat >= SizeOf(TVideoInfoHeader)) then
      begin
        PVIH := PVideoInfoHeader(MT.pbFormat);
        W := Abs(PVIH^.bmiHeader.biWidth);
        FSGTopDown := PVIH^.bmiHeader.biHeight < 0;
        H := Abs(PVIH^.bmiHeader.biHeight);
      end;
    finally
      if MT.pbFormat <> nil then CoTaskMemFree(MT.pbFormat);
      MT.pUnk := nil;
    end;
  end;

  if (W <= 0) or (H <= 0) then
  begin
    LimparInterfaces;
    Exit;
  end;

  EnterCriticalSection(FSGCritSec);
  try
    FSGWidth := W;
    FSGHeight := H;
    FSGDirty := False;
  finally
    LeaveCriticalSection(FSGCritSec);
  end;
  FNativeW := W;
  FNativeH := H;

  FSGCallbackObj := TSampleGrabberCBImpl.Create(Self);
  FSGCallback := FSGCallbackObj;
  FSampleGrabber.SetCallback(FSGCallback, 1);

  FGraph.QueryInterface(IID_IMediaControl, FMediaControl);
  FGraph.QueryInterface(IID_IMediaEventEx, FMediaEvent);
  FGraph.QueryInterface(IID_IBasicAudio, FBasicAudio);
  FGraph.QueryInterface(IID_IVideoWindow, FVideoWindow);
  if FVideoWindow <> nil then
  begin
    FVideoWindow.Set_AutoShow(0);
    FVideoWindow.Set_Visible(0);
  end;

  FUsandoSampleGrabber := True;
  FUsandoTextureMode := True;
  FCarregado := True;
  FIsLiveCapture := True;
  FDuracaoCacheSeg := 0;
  SetVolume(FVolumeLinear);

  if FMediaControl <> nil then
  begin
    if Succeeded(FMediaControl.Run) then
      FEstaTocando := True;
    if APrerollMs > 0 then
    begin
      T0 := GetTickCount;
      while (not FSGDirty) and ((GetTickCount - T0) < Cardinal(APrerollMs)) do
        Sleep(5);
      PuxarQuadroParaTextura(FSlotIdxVinculado, nil, W, H, DummyDxgi);
    end;
  end;
  Result := True;
end;

function TDirectShowPlayer.PuxarQuadroParaTextura(ASlotIdx: Integer; const AD3D11Tex: IUnknown;
  ATargW, ATargH: Integer; out ADxgiAtualizado: Boolean): Boolean;
var
  Pts: Int64;
  Rct: TRect;
  Bdr: TMFARGB;
  TickOK: Boolean;
  MinBytes: Integer;
begin
  Result := False;
  ADxgiAtualizado := False;
  if not FCarregado then Exit;

  if FUsandoME and (FMediaEngine <> nil) and FMEHasVideo then
  begin
    Pts := -1;
    TickOK := FForcePullNextFrame or (FMediaEngine.OnVideoStreamTick(Pts) = S_OK);
    if not TickOK then Exit;
    FForcePullNextFrame := False;

    if FMEUsandoDxgi and (AD3D11Tex <> nil) and (ATargW > 0) and (ATargH > 0) then
    begin
      Rct := Rect(0, 0, ATargW, ATargH);
      FillChar(Bdr, SizeOf(Bdr), 0);
      if Succeeded(FMediaEngine.TransferVideoFrame(AD3D11Tex, nil, Rct, @Bdr)) then
      begin
        ADxgiAtualizado := True;
        Result := True;
        Exit;
      end;
      { Fallback automatico para WIC Frame-Server se Transfer DXGI falhar }
      FMEUsandoDxgi := False;
    end;

    Result := TransferirQuadroMediaEngineWIC(ASlotIdx, nil);
    Exit;
  end;

  if FUsandoSampleGrabber then
  begin
    EnterCriticalSection(FSGCritSec);
    try
      if FSGDirty and (FSGBuf <> nil) and (FSGWidth > 0) and (FSGHeight > 0) and
         Assigned(FOnPushSwFrame) then
      begin
        MinBytes := FSGWidth * FSGHeight * 4;
        if FSGBufCap >= MinBytes then
        begin
          FOnPushSwFrame(ASlotIdx, FSGBuf, FSGWidth * 4, FSGWidth, FSGHeight, FSGTopDown);
          FSGDirty := False;
          Result := True;
        end;
      end;
    finally
      LeaveCriticalSection(FSGCritSec);
    end;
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
  if (Trim(ACaminho) = '') or (not ArquivoExisteFast(ACaminho)) then Exit;
  if dmDados = nil then Exit;

  ProbeExe := dmDados.ResolverCaminhoFFprobe;
  if (ProbeExe = '') then Exit;
  if (ExtractFilePath(ProbeExe) <> '') and (not ArquivoExisteFast(ProbeExe)) then Exit;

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

    Cmd := '"' + ProbeExe + '" -v quiet -probesize 1000000 -analyzeduration 1000000 -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "' + ACaminho + '"';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;
      OutStr := '';
      WaitRes := WaitForSingleObject(PI.hProcess, 1500);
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
  FMEEnded := False;

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.SetMuted(FMudo);
    FMediaEngine.SetVolume(FVolumeLinear / 100.0);
    FMediaEngine.SetLoop(FLoop and (FMarkOutSeg <= 0));
    FMediaEngine.Play;
    FEstaTocando := True;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.Pause;
    FEstaTocando := False;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.Pause;
    FEstaTocando := False;
    if FMarkInSeg > 0 then
      SetPosicaoSeg(FMarkInSeg)
    else
      SetPosicaoSeg(0);
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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
  if FUsandoME and (FMediaEngine <> nil) then
  begin
    Pause;
    SetPosicaoSeg(GetPosicaoSeg + 0.0334);
    FForcePullNextFrame := True;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
  begin
    FEstaTocando := False;
    FSeekPendingMF := False;
    FMFPlayer.FrameStep;
    FMFPlayer.UpdateVideo;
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
  PosD: Double;
begin
  Result := 0;
  if not FCarregado then Exit;

  if not FUsandoTextureMode then
    SincronizarViewportSeNecessario;

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    PosD := FMediaEngine.GetCurrentTime;
    if (not IsNan(PosD)) and (PosD >= 0) then
      Result := PosD;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
  begin
    if FSeekPendingMF then
    begin
      if (GetTickCount - FLastSeekTick) < 600 then
      begin
        FillChar(PV, SizeOf(PV), 0);
        if Succeeded(FMFPlayer.GetPosition(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal >= 0) then
        begin
          PosD := PV.hVal / 10000000.0;
          if Abs(PosD - FLastSeekTargetSeg) <= 0.25 then
          begin
            FSeekPendingMF := False;
            Result := PosD;
          end
          else
            Result := FLastSeekTargetSeg;
        end
        else
          Result := FLastSeekTargetSeg;
        Exit;
      end
      else
        FSeekPendingMF := False;
    end;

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

  FLastSeekTargetSeg := Segundos;
  FLastSeekTick := GetTickCount;

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.SetCurrentTime(Segundos);
    FMEEnded := False;
    FForcePullNextFrame := True;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
  begin
    if not FMFItemReady then
    begin
      FPendingSeekSeg := Segundos;
      Exit;
    end;
    FSeekPendingMF := True;
    FillChar(PV, SizeOf(PV), 0);
    PV.vt := VT_I8;
    PV.hVal := Round(Segundos * 10000000.0);
    FMFPlayer.SetPosition(MFP_POSITIONTYPE_100NS, PV);
    FMFPlayer.UpdateVideo;
  end
  else if FMediaSeeking <> nil then
  begin
    PosInt := Round(Segundos * 10000000.0);
    StopInt := 0;
    FMediaSeeking.SetPositions(PosInt, AM_SEEKING_AbsolutePositioning,
      StopInt, AM_SEEKING_NoPositioning);
    if FEvrDisplay <> nil then
      FEvrDisplay.RepaintVideo;
  end;
end;

function TDirectShowPlayer.GetDuracaoSeg: Double;
var
  PV: TPropVariant;
  DurInt: Int64;
  DurD: Double;
begin
  if (FDuracaoCacheSeg <= 0) and FCarregado then
  begin
    if FUsandoME and (FMediaEngine <> nil) then
    begin
      DurD := FMediaEngine.GetDuration;
      if (not IsNan(DurD)) and (DurD > 0) and (DurD < 864000.0) then
        FDuracaoCacheSeg := DurD;
    end
    else if FUsandoMF and (FMFPlayer <> nil) then
    begin
      FillChar(PV, SizeOf(PV), 0);
      if Succeeded(FMFPlayer.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
        FDuracaoCacheSeg := PV.hVal / 10000000.0
      else if FMFItem <> nil then
      begin
        FillChar(PV, SizeOf(PV), 0);
        if Succeeded(FMFItem.GetDuration(MFP_POSITIONTYPE_100NS, PV)) and (PV.hVal > 0) then
          FDuracaoCacheSeg := PV.hVal / 10000000.0;
      end;
    end
    else if FMediaSeeking <> nil then
    begin
      if Succeeded(FMediaSeeking.GetDuration(DurInt)) and (DurInt > 0) then
        FDuracaoCacheSeg := DurInt / 10000000.0;
    end;

    if (FDuracaoCacheSeg <= 0) and (not FIsLiveCapture) and (not FFFprobeDurationChecked) and
       (not (FUsandoMF and (not FMFItemReady))) and
       (FCaminhoEfetivo <> '') and (not EhCaminhoRede(FCaminhoEfetivo)) and
       ArquivoExisteFast(FCaminhoEfetivo) then
    begin
      FFFprobeDurationChecked := True;
      DurD := ObterDuracaoFFprobe(FCaminhoEfetivo);
      if DurD > 0 then
        FDuracaoCacheSeg := DurD;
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

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.SetVolume(FVolumeLinear / 100.0);
    FMediaEngine.SetMuted(FMudo);
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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
  if FUsandoME and (FMediaEngine <> nil) then
    FMediaEngine.SetLoop(FLoop and (FMarkOutSeg <= 0));
end;

procedure TDirectShowPlayer.SetRate(ARate: Double);
begin
  if ARate < 0.25 then ARate := 0.25;
  if ARate > 2.0 then ARate := 2.0;
  FRate := ARate;

  if not FCarregado then Exit;
  if FUsandoME and (FMediaEngine <> nil) then
  begin
    FMediaEngine.SetDefaultPlaybackRate(FRate);
    FMediaEngine.SetPlaybackRate(FRate);
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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
  if FUsandoME and (FMediaEngine <> nil) then
    FMediaEngine.SetLoop(FLoop and (FMarkOutSeg <= 0));
end;

function TDirectShowPlayer.CapturarFrame(ABitmap: TBitmap): Boolean;
var
  Rct: TRect;
  DC: HDC;
  W, H, Y, RowBytes, SrcY: Integer;
  SrcRow, DstRow: PByte;
begin
  Result := False;
  if ABitmap = nil then Exit;

  if FUsandoME and (FMediaEngine <> nil) and FMEHasVideo then
  begin
    Result := TransferirQuadroMediaEngineWIC(-1, ABitmap);
    Exit;
  end;

  if FUsandoSampleGrabber then
  begin
    EnterCriticalSection(FSGCritSec);
    try
      if (FSGBuf <> nil) and (FSGWidth > 0) and (FSGHeight > 0) and
         (FSGBufCap >= FSGWidth * FSGHeight * 4) then
      begin
        ABitmap.PixelFormat := pf32bit;
        ABitmap.Width := FSGWidth;
        ABitmap.Height := FSGHeight;
        RowBytes := FSGWidth * 4;
        for Y := 0 to FSGHeight - 1 do
        begin
          if FSGTopDown then SrcY := Y else SrcY := FSGHeight - 1 - Y;
          SrcRow := PByte(Integer(FSGBuf) + SrcY * RowBytes);
          DstRow := ABitmap.ScanLine[Y];
          Move(SrcRow^, DstRow^, RowBytes);
        end;
        Result := True;
      end;
    finally
      LeaveCriticalSection(FSGCritSec);
    end;
    Exit;
  end;

  if (FParentHwnd = 0) or (not IsWindow(FParentHwnd)) then Exit;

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

  if not FUsandoTextureMode then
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

  { 2. Verifica eventos de fim de midia no MediaEngine (Texture Frame-Server) }
  if FUsandoME and (FMediaEngine <> nil) then
  begin
    if FMEEnded or FMediaEngine.IsEnded then
    begin
      FMEEnded := False;
      if FLoop and (FMarkOutSeg <= 0) then
        Reiniciar
      else
      begin
        FEstaTocando := False;
        Result := True;
      end;
    end;
    Exit;
  end;

  { 3. Verifica eventos de fim de midia no Media Foundation }
  if FUsandoMF then
  begin
    if FFimDeMidiaDetectado then
    begin
      FFimDeMidiaDetectado := False;
      Result := True;
    end;
    Exit;
  end;

  { 4. Verifica eventos de fim de midia no DirectShow EVR / SampleGrabber }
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

  if FUsandoME and (FMediaEngine <> nil) then
  begin
    if FMediaEngine.IsEnded then
      Result := dssStopped
    else if FMediaEngine.IsPaused then
      Result := dssPaused
    else
      Result := dssRunning;
  end
  else if FUsandoMF and (FMFPlayer <> nil) then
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
  else if FUsandoME then
  begin
    if FMEUsandoDxgi then
      Result := 'MediaEngine DXGI Zero-Copy (GPU)'
    else
      Result := 'MediaEngine WIC Frame-Server';
  end
  else if FUsandoSampleGrabber then
    Result := 'DirectShow SampleGrabber Texture'
  else if FUsandoMF then
    Result := 'Media Foundation GPU (DXVA2/EVR)'
  else if FEvrDisplay <> nil then
    Result := 'DirectShow EVR (GPU)'
  else
    Result := 'DirectShow Quartz';
end;

end.
