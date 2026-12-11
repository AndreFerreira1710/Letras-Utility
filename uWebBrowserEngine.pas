unit uWebBrowserEngine;

{==============================================================================
  Letras Utility - Engine Chromium Web Browser Input (vMix Pro 29 Architecture)
  Host Win32/COM puro em Delphi 7 para Microsoft Edge WebView2 (Chromium) via
  EmbeddedBrowserWebView.dll / WebView2Loader.dll.

  Recursos equivalentes ao vMix Web Browser (Help23 + vMix 29 CefBrowserInstance):
    - Carregamento de URLs completas (YouTube, streams, paineis HTML, overlays)
    - Controle de Viewport customizado (Width x Height) com preserva de aspecto
    - Audio isolado por WebView2 (ICoreWebView2_8.put_IsMuted + volume HTML5)
    - Fundo transparente RGBA (ICoreWebView2Controller2.put_DefaultBackgroundColor)
    - Custom CSS injetado automaticamente em todo NavigationCompleted
    - Controle independente de Mouse ON/OFF e Teclado ON/OFF (preserva hotkeys)
    - Navegacao Live (Back / Forward / Reload / Navigate / Zoom 25..300% / AutoReload)
    - Reparenting Live entre painel Program e Telao Fullscreen sem recarregar pagina
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, ExtCtrls, Forms,
  ActiveX, Registry, Math, uVMixContracts;

type
  { Win32 BOOL para COM/WebView2: TRUE = 1, FALSE = 0.
    IMPORTANTE: Em Delphi 7, BOOL = LongBool converte True para -1 ($FFFFFFFF),
    o que faz ICoreWebView2Settings.put_IsScriptEnabled(-1) interpretar como 0
    (desabilitando todo o JavaScript da pagina). Usar TWV2Bool (Integer 0/1). }
  TWV2Bool = Integer;

const
  WV2_FALSE: TWV2Bool = 0;
  WV2_TRUE:  TWV2Bool = 1;

type
  TCoreWebView2Color = packed record
    A, R, G, B: Byte;
  end;

  ICoreWebView2 = interface;
  ICoreWebView2Settings = interface;
  ICoreWebView2Controller = interface;
  ICoreWebView2Controller2 = interface;
  ICoreWebView2Environment = interface;

  ICoreWebView2ExecuteScriptCompletedHandler = interface(IUnknown)
    ['{49511172-CC67-4BCA-9923-137112F4C4CC}']
    function Invoke(errorCode: HResult; resultObjectAsJson: PWideChar): HResult; stdcall;
  end;

  ICoreWebView2NavigationCompletedEventHandler = interface(IUnknown)
    ['{D33A35BF-1C49-4F98-93AB-006E0533FE1C}']
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

  ICoreWebView2SourceChangedEventHandler = interface(IUnknown)
    ['{3C067F9F-5388-4772-8B48-79F7EF1AB37C}']
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

  ICoreWebView2DocumentTitleChangedEventHandler = interface(IUnknown)
    ['{F5F2B923-953E-4042-9F95-F3A118E1AFD4}']
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

  ICoreWebView2CreateCoreWebView2ControllerCompletedHandler = interface(IUnknown)
    ['{6C4819F3-C9B7-4260-8127-C9F5BDE7F68C}']
    function Invoke(errorCode: HResult; createdController: ICoreWebView2Controller): HResult; stdcall;
  end;

  ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler = interface(IUnknown)
    ['{4E8A3389-C9D8-4BD2-B6B5-124FEE6CC14D}']
    function Invoke(errorCode: HResult; createdEnvironment: ICoreWebView2Environment): HResult; stdcall;
  end;

  ICoreWebView2Settings = interface(IUnknown)
    ['{E562E4F0-D7FA-43AC-8D71-C05150499F00}']
    function get_IsScriptEnabled(out isScriptEnabled: TWV2Bool): HResult; stdcall;
    function put_IsScriptEnabled(isScriptEnabled: TWV2Bool): HResult; stdcall;
    function get_IsWebMessageEnabled(out isWebMessageEnabled: TWV2Bool): HResult; stdcall;
    function put_IsWebMessageEnabled(isWebMessageEnabled: TWV2Bool): HResult; stdcall;
    function get_AreDefaultScriptDialogsEnabled(out areDefaultScriptDialogsEnabled: TWV2Bool): HResult; stdcall;
    function put_AreDefaultScriptDialogsEnabled(areDefaultScriptDialogsEnabled: TWV2Bool): HResult; stdcall;
    function get_IsStatusBarEnabled(out isStatusBarEnabled: TWV2Bool): HResult; stdcall;
    function put_IsStatusBarEnabled(isStatusBarEnabled: TWV2Bool): HResult; stdcall;
    function get_AreDevToolsEnabled(out areDevToolsEnabled: TWV2Bool): HResult; stdcall;
    function put_AreDevToolsEnabled(areDevToolsEnabled: TWV2Bool): HResult; stdcall;
    function get_AreDefaultContextMenusEnabled(out enabled: TWV2Bool): HResult; stdcall;
    function put_AreDefaultContextMenusEnabled(enabled: TWV2Bool): HResult; stdcall;
    function get_AreHostObjectsAllowed(out allowed: TWV2Bool): HResult; stdcall;
    function put_AreHostObjectsAllowed(allowed: TWV2Bool): HResult; stdcall;
    function get_IsZoomControlEnabled(out enabled: TWV2Bool): HResult; stdcall;
    function put_IsZoomControlEnabled(enabled: TWV2Bool): HResult; stdcall;
    function get_IsBuiltInErrorPageEnabled(out enabled: TWV2Bool): HResult; stdcall;
    function put_IsBuiltInErrorPageEnabled(enabled: TWV2Bool): HResult; stdcall;
  end;

  ICoreWebView2Environment = interface(IUnknown)
    ['{B96D755E-0319-4E92-A296-23436F46A1FC}']
    function CreateCoreWebView2Controller(parentWindow: HWND;
      handler: ICoreWebView2CreateCoreWebView2ControllerCompletedHandler): HResult; stdcall;
    function CreateWebResourceResponse(content: IUnknown; statusCode: Integer;
      reasonPhrase, headers: PWideChar; out response: IUnknown): HResult; stdcall;
    function get_BrowserVersionString(out versionInfo: PWideChar): HResult; stdcall;
  end;

  ICoreWebView2Controller = interface(IUnknown)
    ['{4D00C0D1-9434-4EB6-80CB-8DF1485D68B7}']
    function get_IsVisible(out isVisible: TWV2Bool): HResult; stdcall;
    function put_IsVisible(isVisible: TWV2Bool): HResult; stdcall;
    function get_Bounds(out bounds: TRect): HResult; stdcall;
    function put_Bounds(bounds: TRect): HResult; stdcall;
    function get_ZoomFactor(out zoomFactor: Double): HResult; stdcall;
    function put_ZoomFactor(zoomFactor: Double): HResult; stdcall;
    function add_ZoomFactorChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ZoomFactorChanged(token: Int64): HResult; stdcall;
    function SetBoundsAndZoomFactor(bounds: TRect; zoomFactor: Double): HResult; stdcall;
    function MoveFocus(reason: Integer): HResult; stdcall;
    function add_MoveFocusRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_MoveFocusRequested(token: Int64): HResult; stdcall;
    function add_GotFocus(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_GotFocus(token: Int64): HResult; stdcall;
    function add_LostFocus(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_LostFocus(token: Int64): HResult; stdcall;
    function add_AcceleratorKeyPressed(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_AcceleratorKeyPressed(token: Int64): HResult; stdcall;
    function get_ParentWindow(out parentWindow: HWND): HResult; stdcall;
    function put_ParentWindow(parentWindow: HWND): HResult; stdcall;
    function NotifyParentWindowPositionChanged: HResult; stdcall;
    function Close: HResult; stdcall;
    function get_CoreWebView2(out coreWebView2: ICoreWebView2): HResult; stdcall;
  end;

  ICoreWebView2Controller2 = interface(ICoreWebView2Controller)
    ['{C979903E-D4CA-4228-92EB-47EE3FA96EAB}']
    function get_DefaultBackgroundColor(out backgroundColor: TCoreWebView2Color): HResult; stdcall;
    function put_DefaultBackgroundColor(backgroundColor: TCoreWebView2Color): HResult; stdcall;
  end;

  ICoreWebView2 = interface(IUnknown)
    ['{76ECEACB-0462-4D94-AC83-423A6793775E}']
    function get_Settings(out settings: ICoreWebView2Settings): HResult; stdcall;
    function get_Source(out uri: PWideChar): HResult; stdcall;
    function Navigate(uri: PWideChar): HResult; stdcall;
    function NavigateToString(htmlContent: PWideChar): HResult; stdcall;
    function add_NavigationStarting(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_NavigationStarting(token: Int64): HResult; stdcall;
    function add_ContentLoading(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ContentLoading(token: Int64): HResult; stdcall;
    function add_SourceChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_SourceChanged(token: Int64): HResult; stdcall;
    function add_HistoryChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_HistoryChanged(token: Int64): HResult; stdcall;
    function add_NavigationCompleted(eventHandler: ICoreWebView2NavigationCompletedEventHandler; out token: Int64): HResult; stdcall;
    function remove_NavigationCompleted(token: Int64): HResult; stdcall;
    function add_FrameNavigationStarting(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_FrameNavigationStarting(token: Int64): HResult; stdcall;
    function add_FrameNavigationCompleted(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_FrameNavigationCompleted(token: Int64): HResult; stdcall;
    function add_ScriptDialogOpening(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ScriptDialogOpening(token: Int64): HResult; stdcall;
    function add_PermissionRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_PermissionRequested(token: Int64): HResult; stdcall;
    function add_ProcessFailed(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ProcessFailed(token: Int64): HResult; stdcall;
    function AddScriptToExecuteOnDocumentCreated(javaScript: PWideChar; handler: IUnknown): HResult; stdcall;
    function RemoveScriptToExecuteOnDocumentCreated(id: PWideChar): HResult; stdcall;
    function ExecuteScript(javaScript: PWideChar; handler: ICoreWebView2ExecuteScriptCompletedHandler): HResult; stdcall;
    function CapturePreview(imageFormat: Integer; imageStream: IUnknown; handler: IUnknown): HResult; stdcall;
    function Reload: HResult; stdcall;
    function PostWebMessageAsJson(webMessageAsJson: PWideChar): HResult; stdcall;
    function PostWebMessageAsString(webMessageAsString: PWideChar): HResult; stdcall;
    function add_WebMessageReceived(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_WebMessageReceived(token: Int64): HResult; stdcall;
    function CallDevToolsProtocolMethod(methodName, parametersAsJson: PWideChar; handler: IUnknown): HResult; stdcall;
    function get_BrowserProcessId(out value: DWORD): HResult; stdcall;
    function get_CanGoBack(out canGoBack: TWV2Bool): HResult; stdcall;
    function get_CanGoForward(out canGoForward: TWV2Bool): HResult; stdcall;
    function GoBack: HResult; stdcall;
    function GoForward: HResult; stdcall;
    function GetDevToolsProtocolEventReceiver(eventName: PWideChar; out receiver: IUnknown): HResult; stdcall;
    function Stop: HResult; stdcall;
    function add_NewWindowRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_NewWindowRequested(token: Int64): HResult; stdcall;
    function add_DocumentTitleChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_DocumentTitleChanged(token: Int64): HResult; stdcall;
    function get_DocumentTitle(out title: PWideChar): HResult; stdcall;
    function AddHostObjectToScript(name: PWideChar; const obj: OleVariant): HResult; stdcall;
    function RemoveHostObjectFromScript(name: PWideChar): HResult; stdcall;
    function OpenDevToolsWindow: HResult; stdcall;
    function add_ContainsFullScreenElementChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ContainsFullScreenElementChanged(token: Int64): HResult; stdcall;
    function get_ContainsFullScreenElement(out containsFullScreenElement: TWV2Bool): HResult; stdcall;
    function add_WebResourceRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_WebResourceRequested(token: Int64): HResult; stdcall;
    function AddWebResourceRequestedFilter(uri: PWideChar; resourceContext: Integer): HResult; stdcall;
    function RemoveWebResourceRequestedFilter(uri: PWideChar; resourceContext: Integer): HResult; stdcall;
    function add_WindowCloseRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_WindowCloseRequested(token: Int64): HResult; stdcall;
  end;

  ICoreWebView2_2 = interface(ICoreWebView2)
    ['{9E8F0CF8-E670-4B5E-B2BC-73E061E3184C}']
    function add_WebResourceResponseReceived(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_WebResourceResponseReceived(token: Int64): HResult; stdcall;
    function NavigateWithWebResourceRequest(request: IUnknown): HResult; stdcall;
    function add_DOMContentLoaded(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_DOMContentLoaded(token: Int64): HResult; stdcall;
    function get_CookieManager(out cookieManager: IUnknown): HResult; stdcall;
    function get_Environment(out environment: ICoreWebView2Environment): HResult; stdcall;
  end;

  ICoreWebView2_3 = interface(ICoreWebView2_2)
    ['{A0D6DF20-3B92-416D-AA0C-437A9C727857}']
    function TrySuspend(handler: IUnknown): HResult; stdcall;
    function Resume: HResult; stdcall;
    function get_IsSuspended(out isSuspended: TWV2Bool): HResult; stdcall;
    function SetVirtualHostNameToFolderMapping(hostName, folderPath: PWideChar; accessKind: Integer): HResult; stdcall;
    function ClearVirtualHostNameToFolderMapping(hostName: PWideChar): HResult; stdcall;
  end;

  ICoreWebView2_4 = interface(ICoreWebView2_3)
    ['{20D02D59-6DF2-42DC-BD06-F98A694B1302}']
    function add_FrameCreated(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_FrameCreated(token: Int64): HResult; stdcall;
    function add_DownloadStarting(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_DownloadStarting(token: Int64): HResult; stdcall;
  end;

  ICoreWebView2_5 = interface(ICoreWebView2_4)
    ['{BEDB11B8-D63C-11EB-B8BC-0242AC130003}']
    function add_ClientCertificateRequested(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_ClientCertificateRequested(token: Int64): HResult; stdcall;
  end;

  ICoreWebView2_6 = interface(ICoreWebView2_5)
    ['{499AADAC-D92C-4589-8A75-111BFC167795}']
    function OpenTaskManagerWindow: HResult; stdcall;
  end;

  ICoreWebView2_7 = interface(ICoreWebView2_6)
    ['{79C24D83-09A3-45AE-9418-487F32A58740}']
    function PrintToPdf(resultFilePath: PWideChar; printSettings: IUnknown; handler: IUnknown): HResult; stdcall;
  end;

  ICoreWebView2_8 = interface(ICoreWebView2_7)
    ['{E9632730-6E1E-43AB-B7B8-7B2C9E62E094}']
    function add_IsMutedChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_IsMutedChanged(token: Int64): HResult; stdcall;
    function get_IsMuted(out value: TWV2Bool): HResult; stdcall;
    function put_IsMuted(value: TWV2Bool): HResult; stdcall;
    function add_IsDocumentPlayingAudioChanged(eventHandler: IUnknown; out token: Int64): HResult; stdcall;
    function remove_IsDocumentPlayingAudioChanged(token: Int64): HResult; stdcall;
    function get_IsDocumentPlayingAudio(out value: TWV2Bool): HResult; stdcall;
  end;

  TVMixWebBrowserHost = class(TComponent)
  private
    FHostPanel: TPanel;
    FParkingWnd: HWND; { janela oculta onde o WebView2 fica durante a troca de pai }
    FAutoReloadTimer: TTimer;
    FController: ICoreWebView2Controller;
    FWebView: ICoreWebView2;
    FNavToken: Int64;
    FSrcToken: Int64;
    FTitleToken: Int64;
    FCtrlInitDone: Boolean;
    FCtrlInitHR: HResult;
    FCreatePending: Boolean;
    FCreateGen: Integer;
    FClosing: Boolean;
    FActive: Boolean;
    FReady: Boolean;
    FMuted: Boolean;
    FVolumePct: Integer;
    FCfg: TInputBrowserCfg;
    FCurrentUrl: string;
    FCurrentTitle: string;
    FBrowserVersion: string;
    FLastError: string;
    FPendingUrl: string;
    FOnStateChanged: TNotifyEvent;

    FNavHandlerIntf: ICoreWebView2NavigationCompletedEventHandler;
    FSrcHandlerIntf: ICoreWebView2SourceChangedEventHandler;
    FTitleHandlerIntf: ICoreWebView2DocumentTitleChangedEventHandler;
    FNavHandlerObj: TObject;
    FSrcHandlerObj: TObject;
    FTitleHandlerObj: TObject;

    procedure HostPanelResize(Sender: TObject);
    procedure AutoReloadTimerTick(Sender: TObject);
    procedure NotifyStateChanged;
    procedure UnhookEvents;
    function StartControllerAsync(AGen: Integer): Boolean;
    function InitControllerForPanel(ATimeoutMs: Cardinal): Boolean;
    function CalcEffectiveZoom(ADrawW: Integer): Double;
    procedure SyncAudioToPage;
    procedure SyncKeyboardPolicyToPage;
    function JsEscapeString(const AStr: string): string;
    function ExecJs(const AJavascript: string): Boolean;
    function QueryViewportWidthSync(ATimeoutMs: Cardinal = 400): Integer;
    procedure OnInternalEnvDone(AErr: HResult; const AEnv: ICoreWebView2Environment);
    procedure OnInternalCtrlDone(AErr: HResult; const ACtrl: ICoreWebView2Controller);
    procedure OnInternalNavCompleted;
    procedure OnInternalSourceChanged;
    procedure OnInternalTitleChanged;
    function GetCanGoBack: Boolean;
    function GetCanGoForward: Boolean;
    function GetParkingWnd: HWND;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function AttachAndLoad(AParent: TWinControl; const ASpec: string; const ACfg: TInputBrowserCfg): Boolean;
    procedure ReparentTo(ANewParent: TWinControl);
    procedure FocusBrowser;
    procedure Navigate(const AUrlOrSpec: string);
    procedure GoBack;
    procedure GoForward;
    procedure Reload;
    procedure Stop;
    procedure UpdateBounds;
    procedure ApplyConfig(const ACfg: TInputBrowserCfg);
    procedure SetMuted(AMuted: Boolean);
    procedure SetVolumePct(AVol0a100: Integer);
    procedure SetMouseEnabled(AEnabled: Boolean);
    procedure SetKeyboardEnabled(AEnabled: Boolean);
    procedure SetZoomPct(AZoomPct: Integer);
    procedure InjectCustomCSS(const ACss: string);
    function ExecuteScript(const AJavascript: string): Boolean;
    function MeasureViewportWidthPx: Integer;
    procedure CloseBrowser;

    property Active: Boolean read FActive;
    property Ready: Boolean read FReady;
    property CurrentUrl: string read FCurrentUrl;
    property CurrentTitle: string read FCurrentTitle;
    property BrowserVersion: string read FBrowserVersion;
    property LastError: string read FLastError;
    property CanGoBack: Boolean read GetCanGoBack;
    property CanGoForward: Boolean read GetCanGoForward;
    property Muted: Boolean read FMuted;
    property MouseEnabled: Boolean read FCfg.MouseEnabled;
    property KeyboardEnabled: Boolean read FCfg.KeyboardEnabled;
    property ZoomPct: Integer read FCfg.ZoomPct;
    property Config: TInputBrowserCfg read FCfg;
    property HostPanel: TPanel read FHostPanel;
    property OnStateChanged: TNotifyEvent read FOnStateChanged write FOnStateChanged;
  end;

function IsWebBrowserSpec(const ASpec: string): Boolean;
function NormalizeWebBrowserUrl(const AInput: string): string;
function BuildWebBrowserSpec(const AInput: string): string;
function ExtractWebBrowserUrl(const ASpec: string): string;
function ExtractWebBrowserHostLabel(const ASpec: string): string;
function FindWebView2RuntimeDll: string;
function WebView2RuntimeDisponivel: Boolean;
function DefaultWebView2ProfileDir: string;
function LimparCacheWebView2(const AProfileDir: string = ''): Boolean;
procedure AbrirJanelaInterativaWebBrowser(AHost: TVMixWebBrowserHost; const ATitulo: string);

implementation

uses
  StdCtrls;

type
  TCreateWebViewEnvWithOptsInternal = function(checkRunning: TWV2Bool; runtimeType: Integer;
    userDataFolder: PWideChar; options: IUnknown;
    envCompletedHandler: ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler): HResult; stdcall;

  TCreateCoreWebView2EnvWithOpts = function(browserExecutableFolder, userDataFolder: PWideChar;
    environmentOptions: IUnknown;
    envCompletedHandler: ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler): HResult; stdcall;

  TWVEnvHandler = class(TInterfacedObject, ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler)
  private
    FOwner: TVMixWebBrowserHost;
  public
    constructor Create(AOwner: TVMixWebBrowserHost);
    procedure ClearOwner;
    function Invoke(errorCode: HResult; createdEnvironment: ICoreWebView2Environment): HResult; stdcall;
  end;

  TWVCtrlHandler = class(TInterfacedObject, ICoreWebView2CreateCoreWebView2ControllerCompletedHandler)
  private
    FOwner: TVMixWebBrowserHost;
  public
    constructor Create(AOwner: TVMixWebBrowserHost);
    procedure ClearOwner;
    function Invoke(errorCode: HResult; createdController: ICoreWebView2Controller): HResult; stdcall;
  end;

  TWVNavHandler = class(TInterfacedObject, ICoreWebView2NavigationCompletedEventHandler)
  private
    FOwner: TVMixWebBrowserHost;
  public
    constructor Create(AOwner: TVMixWebBrowserHost);
    procedure ClearOwner;
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

  TWVSrcHandler = class(TInterfacedObject, ICoreWebView2SourceChangedEventHandler)
  private
    FOwner: TVMixWebBrowserHost;
  public
    constructor Create(AOwner: TVMixWebBrowserHost);
    procedure ClearOwner;
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

  TWVTitleHandler = class(TInterfacedObject, ICoreWebView2DocumentTitleChangedEventHandler)
  private
    FOwner: TVMixWebBrowserHost;
  public
    constructor Create(AOwner: TVMixWebBrowserHost);
    procedure ClearOwner;
    function Invoke(sender: ICoreWebView2; args: IUnknown): HResult; stdcall;
  end;

var
  G_OleInitialized: Boolean = False;
  G_WebView2Lib: HMODULE = 0;
  G_IsLoaderDll: Boolean = False;
  G_SharedEnv: ICoreWebView2Environment = nil;
  G_SharedVersion: string = '';
  G_EnvInitDone: Boolean = False;
  G_EnvInitInProgress: Boolean = False;
  G_EnvInitHR: HResult = E_FAIL;
  G_EnvHandlerIntf: ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler = nil;
  G_EnvWaiters: TList = nil;

const
  EDGE_WEBVIEW_CLIENT_GUID = '{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';

function IsWebBrowserSpec(const ASpec: string): Boolean;
var
  U: string;
begin
  U := UpperCase(Trim(ASpec));
  Result := (Pos('WEB://', U) = 1) or
            (Pos('BROWSER://', U) = 1) or
            (Pos('HTTP://', U) = 1) or
            (Pos('HTTPS://', U) = 1);
end;

function NormalizeWebBrowserUrl(const AInput: string): string;
var
  S, U: string;
begin
  S := Trim(AInput);
  U := UpperCase(S);
  if Pos('WEB://', U) = 1 then
    S := Trim(Copy(S, 7, MaxInt))
  else if Pos('BROWSER://', U) = 1 then
    S := Trim(Copy(S, 11, MaxInt));

  if S = '' then
  begin
    Result := 'about:blank';
    Exit;
  end;

  U := UpperCase(S);
  if (Pos('HTTP://', U) = 1) or (Pos('HTTPS://', U) = 1) or
     (Pos('FILE://', U) = 1) or (Pos('ABOUT:', U) = 1) or (Pos('DATA:', U) = 1) then
    Result := S
  else if (Pos('//', S) = 1) then
    Result := 'https:' + S
  else
    Result := 'https://' + S;
end;

function BuildWebBrowserSpec(const AInput: string): string;
begin
  Result := 'WEB://' + NormalizeWebBrowserUrl(AInput);
end;

function ExtractWebBrowserUrl(const ASpec: string): string;
begin
  Result := NormalizeWebBrowserUrl(ASpec);
end;

function ExtractWebBrowserHostLabel(const ASpec: string): string;
var
  Url, S: string;
  P: Integer;
begin
  Url := ExtractWebBrowserUrl(ASpec);
  S := Url;
  P := Pos('://', S);
  if P > 0 then
    S := Copy(S, P + 3, MaxInt);
  P := Pos('/', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  P := Pos('?', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  if SameText(Copy(S, 1, 4), 'www.') then
    S := Copy(S, 5, MaxInt);
  if S = '' then S := Url;
  Result := S;
end;

function DefaultWebView2ProfileDir: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'WebView2Profile';
end;

function TryFindEdgeEmbeddedInBaseDir(const ABaseDir: string; const APrefVer: string): string;
var
  Cand: string;
  SR: TSearchRec;
  BestName: string;
begin
  Result := '';
  if ABaseDir = '' then Exit;
  if APrefVer <> '' then
  begin
    Cand := IncludeTrailingPathDelimiter(ABaseDir) + APrefVer + '\EBWebView\x86\EmbeddedBrowserWebView.dll';
    if FileExists(Cand) then
    begin
      Result := Cand;
      Exit;
    end;
  end;
  BestName := '';
  if FindFirst(IncludeTrailingPathDelimiter(ABaseDir) + '*.*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') and
           (SR.Name[1] in ['0'..'9']) then
        begin
          Cand := IncludeTrailingPathDelimiter(ABaseDir) + SR.Name + '\EBWebView\x86\EmbeddedBrowserWebView.dll';
          if FileExists(Cand) and (SR.Name > BestName) then
          begin
            BestName := SR.Name;
            Result := Cand;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function FindWebView2RuntimeDll: string;
var
  ExeDir, LocalLoader, Pv, Loc: string;
  Reg: TRegistry;
  RootIdx: Integer;
begin
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  LocalLoader := ExeDir + 'WebView2Loader.dll';
  if FileExists(LocalLoader) then
  begin
    Result := LocalLoader;
    Exit;
  end;

  Result := '';
  for RootIdx := 0 to 1 do
  begin
    Reg := TRegistry.Create(KEY_READ);
    try
      if RootIdx = 0 then Reg.RootKey := HKEY_LOCAL_MACHINE
      else Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKeyReadOnly('SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\' + EDGE_WEBVIEW_CLIENT_GUID) or
         Reg.OpenKeyReadOnly('SOFTWARE\Microsoft\EdgeUpdate\Clients\' + EDGE_WEBVIEW_CLIENT_GUID) then
      begin
        Pv := Trim(Reg.ReadString('pv'));
        Loc := Trim(Reg.ReadString('location'));
        if Loc = '' then
          Loc := 'C:\Program Files (x86)\Microsoft\EdgeWebView\Application';
        Result := TryFindEdgeEmbeddedInBaseDir(Loc, Pv);
        if Result <> '' then Exit;
      end;
    finally
      Reg.Free;
    end;
  end;

  Result := TryFindEdgeEmbeddedInBaseDir('C:\Program Files (x86)\Microsoft\EdgeWebView\Application', '');
  if Result = '' then
    Result := TryFindEdgeEmbeddedInBaseDir('C:\Program Files (x86)\Microsoft\Edge\Application', '');
end;

function WebView2RuntimeDisponivel: Boolean;
begin
  Result := FindWebView2RuntimeDll <> '';
end;

procedure DeleteDirRecursiveSafe(const ADir: string);
var
  SR: TSearchRec;
  Path, Item: string;
begin
  Path := IncludeTrailingPathDelimiter(ADir);
  if FindFirst(Path + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          Item := Path + SR.Name;
          if (SR.Attr and faDirectory) <> 0 then
            DeleteDirRecursiveSafe(Item)
          else
            DeleteFile(PChar(Item));
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
  RemoveDir(ADir);
end;

function LimparCacheWebView2(const AProfileDir: string): Boolean;
var
  Base, DefDir: string;
begin
  Base := Trim(AProfileDir);
  if Base = '' then
    Base := DefaultWebView2ProfileDir;
  DefDir := IncludeTrailingPathDelimiter(Base) + 'EBWebView\Default\';
  DeleteDirRecursiveSafe(DefDir + 'Cache');
  DeleteDirRecursiveSafe(DefDir + 'Code Cache');
  DeleteDirRecursiveSafe(DefDir + 'GPUCache');
  DeleteFile(PChar(DefDir + 'Cookies'));
  Result := True;
end;

procedure EnsureOleInitOnce;
begin
  if not G_OleInitialized then
  begin
    OleInitialize(nil);
    G_OleInitialized := True;
  end;
end;

procedure RegisterEnvWaiter(AHost: TVMixWebBrowserHost);
begin
  if AHost = nil then Exit;
  if G_EnvWaiters = nil then
    G_EnvWaiters := TList.Create;
  if G_EnvWaiters.IndexOf(AHost) < 0 then
    G_EnvWaiters.Add(AHost);
end;

procedure UnregisterEnvWaiter(AHost: TVMixWebBrowserHost);
begin
  if (AHost <> nil) and (G_EnvWaiters <> nil) then
    G_EnvWaiters.Remove(AHost);
end;

function GarantirWebView2EnvAsync(AOwnerHost: TVMixWebBrowserHost; out AErrMsg: string): Boolean;
var
  DllPath, Udf: string;
  WData: WideString;
  HR: HResult;
  FnInternal: TCreateWebViewEnvWithOptsInternal;
  FnLoader: TCreateCoreWebView2EnvWithOpts;
  HandlerObj: TWVEnvHandler;
begin
  Result := True;
  AErrMsg := '';
  EnsureOleInitOnce;
  if G_SharedEnv <> nil then Exit;

  if G_EnvInitInProgress then
  begin
    RegisterEnvWaiter(AOwnerHost);
    Exit;
  end;

  if G_WebView2Lib = 0 then
  begin
    DllPath := FindWebView2RuntimeDll;
    if DllPath = '' then
    begin
      AErrMsg := 'Microsoft Edge WebView2 Runtime (x86) nao encontrado no sistema.';
      Result := False;
      Exit;
    end;
    G_IsLoaderDll := SameText(ExtractFileName(DllPath), 'WebView2Loader.dll');
    G_WebView2Lib := LoadLibrary(PChar(DllPath));
    if G_WebView2Lib = 0 then
    begin
      AErrMsg := 'Falha ao carregar WebView2 DLL: ' + DllPath;
      Result := False;
      Exit;
    end;
  end;

  Udf := DefaultWebView2ProfileDir;
  ForceDirectories(Udf);
  WData := Udf;
  G_EnvInitDone := False;
  G_EnvInitHR := E_FAIL;
  G_EnvInitInProgress := True;
  RegisterEnvWaiter(AOwnerHost);

  HandlerObj := TWVEnvHandler.Create(nil);
  G_EnvHandlerIntf := HandlerObj;
  if G_IsLoaderDll then
  begin
    @FnLoader := GetProcAddress(G_WebView2Lib, 'CreateCoreWebView2EnvironmentWithOptions');
    if not Assigned(FnLoader) then
    begin
      G_EnvInitInProgress := False;
      G_EnvHandlerIntf := nil;
      UnregisterEnvWaiter(AOwnerHost);
      AErrMsg := 'CreateCoreWebView2EnvironmentWithOptions ausente em WebView2Loader.dll.';
      Result := False;
      Exit;
    end;
    HR := FnLoader(nil, PWideChar(WData), nil, G_EnvHandlerIntf);
  end
  else
  begin
    @FnInternal := GetProcAddress(G_WebView2Lib, 'CreateWebViewEnvironmentWithOptionsInternal');
    if not Assigned(FnInternal) then
    begin
      G_EnvInitInProgress := False;
      G_EnvHandlerIntf := nil;
      UnregisterEnvWaiter(AOwnerHost);
      AErrMsg := 'CreateWebViewEnvironmentWithOptionsInternal ausente no Runtime EdgeWebView2.';
      Result := False;
      Exit;
    end;
    HR := FnInternal(WV2_TRUE, 0, PWideChar(WData), nil, G_EnvHandlerIntf);
  end;

  if Failed(HR) then
  begin
    G_EnvInitInProgress := False;
    G_EnvHandlerIntf := nil;
    UnregisterEnvWaiter(AOwnerHost);
    AErrMsg := Format('Falha ao inicializar WebView2 Environment (HR=0x%.8x).', [HR]);
    Result := False;
    Exit;
  end;
end;

{ COM Callback Helpers }

constructor TWVEnvHandler.Create(AOwner: TVMixWebBrowserHost);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TWVEnvHandler.ClearOwner;
begin
  FOwner := nil;
end;

function TWVEnvHandler.Invoke(errorCode: HResult; createdEnvironment: ICoreWebView2Environment): HResult;
var
  Ver: PWideChar;
  SnapList: TList;
  I: Integer;
  Waiter: TVMixWebBrowserHost;
begin
  G_EnvInitHR := errorCode;
  G_EnvInitInProgress := False;
  if Succeeded(errorCode) and (createdEnvironment <> nil) then
  begin
    G_SharedEnv := createdEnvironment;
    Ver := nil;
    if Succeeded(createdEnvironment.get_BrowserVersionString(Ver)) and (Ver <> nil) then
    begin
      G_SharedVersion := WideString(Ver);
      CoTaskMemFree(Ver);
    end;
  end;
  G_EnvInitDone := True;
  G_EnvHandlerIntf := nil;

  if FOwner <> nil then
    FOwner.OnInternalEnvDone(errorCode, createdEnvironment);

  if (G_EnvWaiters <> nil) and (G_EnvWaiters.Count > 0) then
  begin
    SnapList := TList.Create;
    try
      for I := 0 to G_EnvWaiters.Count - 1 do
        SnapList.Add(G_EnvWaiters[I]);
      G_EnvWaiters.Clear;
      for I := 0 to SnapList.Count - 1 do
      begin
        Waiter := TVMixWebBrowserHost(SnapList[I]);
        if (Waiter <> nil) and (Waiter <> FOwner) then
          Waiter.OnInternalEnvDone(errorCode, createdEnvironment);
      end;
    finally
      SnapList.Free;
    end;
  end;
  Result := S_OK;
end;

constructor TWVCtrlHandler.Create(AOwner: TVMixWebBrowserHost);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TWVCtrlHandler.ClearOwner;
begin
  FOwner := nil;
end;

function TWVCtrlHandler.Invoke(errorCode: HResult; createdController: ICoreWebView2Controller): HResult;
begin
  if FOwner <> nil then
    FOwner.OnInternalCtrlDone(errorCode, createdController);
  Result := S_OK;
end;

constructor TWVNavHandler.Create(AOwner: TVMixWebBrowserHost);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TWVNavHandler.ClearOwner;
begin
  FOwner := nil;
end;

function TWVNavHandler.Invoke(sender: ICoreWebView2; args: IUnknown): HResult;
begin
  if FOwner <> nil then
    FOwner.OnInternalNavCompleted;
  Result := S_OK;
end;

constructor TWVSrcHandler.Create(AOwner: TVMixWebBrowserHost);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TWVSrcHandler.ClearOwner;
begin
  FOwner := nil;
end;

function TWVSrcHandler.Invoke(sender: ICoreWebView2; args: IUnknown): HResult;
begin
  if FOwner <> nil then
    FOwner.OnInternalSourceChanged;
  Result := S_OK;
end;

constructor TWVTitleHandler.Create(AOwner: TVMixWebBrowserHost);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TWVTitleHandler.ClearOwner;
begin
  FOwner := nil;
end;

function TWVTitleHandler.Invoke(sender: ICoreWebView2; args: IUnknown): HResult;
begin
  if FOwner <> nil then
    FOwner.OnInternalTitleChanged;
  Result := S_OK;
end;

{ TVMixWebBrowserHost }

constructor TVMixWebBrowserHost.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHostPanel := TPanel.Create(Self);
  FHostPanel.BevelOuter := bvNone;
  FHostPanel.Color := clBlack;
  FHostPanel.ParentBackground := False;
  FHostPanel.Visible := False;
  FHostPanel.OnResize := HostPanelResize;

  FAutoReloadTimer := TTimer.Create(Self);
  FAutoReloadTimer.Enabled := False;
  FAutoReloadTimer.OnTimer := AutoReloadTimerTick;

  FVolumePct := 100;
  FMuted := False;
  FCfg.Width := 1920;
  FCfg.Height := 1080;
  FCfg.ZoomPct := 100;
  FCfg.MouseEnabled := True;
  FCfg.KeyboardEnabled := False;
  FCfg.AudioEnabled := True;
  FCfg.TransparentBg := False;
  FCfg.CustomCSS := '';
  FCfg.AutoReloadSec := 0;
end;

destructor TVMixWebBrowserHost.Destroy;
begin
  CloseBrowser;
  FreeAndNil(FAutoReloadTimer);
  FreeAndNil(FHostPanel);
  if FParkingWnd <> 0 then
  begin
    DestroyWindow(FParkingWnd);
    FParkingWnd := 0;
  end;
  inherited Destroy;
end;

procedure TVMixWebBrowserHost.HostPanelResize(Sender: TObject);
begin
  if FActive then
    UpdateBounds;
end;

procedure TVMixWebBrowserHost.AutoReloadTimerTick(Sender: TObject);
begin
  if FActive and FReady and (FWebView <> nil) then
    Reload;
end;

procedure TVMixWebBrowserHost.NotifyStateChanged;
begin
  if Assigned(FOnStateChanged) and (not FClosing) then
    FOnStateChanged(Self);
end;

procedure TVMixWebBrowserHost.OnInternalEnvDone(AErr: HResult; const AEnv: ICoreWebView2Environment);
begin
  FBrowserVersion := G_SharedVersion;
  if FClosing or (not FActive) then
  begin
    FCreatePending := False;
    Exit;
  end;
  if Failed(AErr) or (AEnv = nil) then
  begin
    FCreatePending := False;
    FLastError := Format('Falha no callback WebView2 Environment (HR=0x%.8x).', [AErr]);
    NotifyStateChanged;
    Exit;
  end;
  if FCreatePending and (FController = nil) then
    StartControllerAsync(FCreateGen);
end;

procedure TVMixWebBrowserHost.UnhookEvents;
begin
  if FWebView <> nil then
  begin
    try
      if FNavToken <> 0 then FWebView.remove_NavigationCompleted(FNavToken);
      if FSrcToken <> 0 then FWebView.remove_SourceChanged(FSrcToken);
      if FTitleToken <> 0 then FWebView.remove_DocumentTitleChanged(FTitleToken);
    except
    end;
  end;
  FNavToken := 0;
  FSrcToken := 0;
  FTitleToken := 0;
  if FNavHandlerObj <> nil then
    TWVNavHandler(FNavHandlerObj).ClearOwner;
  if FSrcHandlerObj <> nil then
    TWVSrcHandler(FSrcHandlerObj).ClearOwner;
  if FTitleHandlerObj <> nil then
    TWVTitleHandler(FTitleHandlerObj).ClearOwner;
  FNavHandlerObj := nil;
  FSrcHandlerObj := nil;
  FTitleHandlerObj := nil;
  FNavHandlerIntf := nil;
  FSrcHandlerIntf := nil;
  FTitleHandlerIntf := nil;
end;

procedure TVMixWebBrowserHost.OnInternalCtrlDone(AErr: HResult; const ACtrl: ICoreWebView2Controller);
var
  Setts: ICoreWebView2Settings;
  Ctrl2: ICoreWebView2Controller2;
  Col: TCoreWebView2Color;
  NavObj: TWVNavHandler;
  SrcObj: TWVSrcHandler;
  TitObj: TWVTitleHandler;
  WUrl: WideString;
begin
  FCtrlInitHR := AErr;
  FCreatePending := False;
  FCtrlInitDone := True;

  if FClosing or (not FActive) or (FHostPanel = nil) then
  begin
    if ACtrl <> nil then
    try
      ACtrl.Close;
    except
    end;
    Exit;
  end;

  if Succeeded(AErr) and (ACtrl <> nil) then
  begin
    FController := ACtrl;
    { Configura fundo escuro/transparente ANTES de exibir ou navegar para eliminar flash branco (MEL-07) }
    if Succeeded(FController.QueryInterface(ICoreWebView2Controller2, Ctrl2)) and (Ctrl2 <> nil) then
    begin
      if FCfg.TransparentBg then
      begin
        Col.A := 0; Col.R := 0; Col.G := 0; Col.B := 0;
      end
      else
      begin
        Col.A := 255; Col.R := 10; Col.G := 15; Col.B := 28;
      end;
      Ctrl2.put_DefaultBackgroundColor(Col);
    end;

    if Succeeded(FController.get_CoreWebView2(FWebView)) and (FWebView <> nil) then
    begin
      if Succeeded(FWebView.get_Settings(Setts)) and (Setts <> nil) then
      begin
        Setts.put_IsScriptEnabled(WV2_TRUE);
        Setts.put_IsWebMessageEnabled(WV2_TRUE);
        Setts.put_AreDefaultScriptDialogsEnabled(WV2_TRUE);
        Setts.put_IsStatusBarEnabled(WV2_FALSE);
        Setts.put_AreDefaultContextMenusEnabled(WV2_TRUE);
        Setts.put_IsZoomControlEnabled(WV2_TRUE);
        Setts.put_AreDevToolsEnabled(WV2_TRUE);
      end;

      NavObj := TWVNavHandler.Create(Self);
      SrcObj := TWVSrcHandler.Create(Self);
      TitObj := TWVTitleHandler.Create(Self);
      FNavHandlerObj := NavObj;
      FSrcHandlerObj := SrcObj;
      FTitleHandlerObj := TitObj;
      FNavHandlerIntf := NavObj;
      FSrcHandlerIntf := SrcObj;
      FTitleHandlerIntf := TitObj;
      FWebView.add_NavigationCompleted(FNavHandlerIntf, FNavToken);
      FWebView.add_SourceChanged(FSrcHandlerIntf, FSrcToken);
      FWebView.add_DocumentTitleChanged(FTitleHandlerIntf, FTitleToken);
      FReady := True;

      if FHostPanel.HandleAllocated then
        FController.put_ParentWindow(FHostPanel.Handle);
      ApplyConfig(FCfg);
      UpdateBounds;
      FController.put_IsVisible(WV2_TRUE);

      if Trim(FPendingUrl) <> '' then
      begin
        WUrl := FPendingUrl;
        FCurrentUrl := FPendingUrl;
        FWebView.Navigate(PWideChar(WUrl));
      end;
      NotifyStateChanged;
    end;
  end
  else
  begin
    FLastError := Format('Erro ao criar WebView2 Controller (HR=0x%.8x).', [AErr]);
    NotifyStateChanged;
  end;
end;

procedure TVMixWebBrowserHost.OnInternalNavCompleted;
var
  Src, Tit: PWideChar;
begin
  if (FWebView = nil) or FClosing then Exit;
  Src := nil;
  if Succeeded(FWebView.get_Source(Src)) and (Src <> nil) then
  begin
    FCurrentUrl := WideString(Src);
    CoTaskMemFree(Src);
  end;
  Tit := nil;
  if Succeeded(FWebView.get_DocumentTitle(Tit)) and (Tit <> nil) then
  begin
    FCurrentTitle := WideString(Tit);
    CoTaskMemFree(Tit);
  end;
  if Trim(FCfg.CustomCSS) <> '' then
    InjectCustomCSS(FCfg.CustomCSS);
  SyncAudioToPage;
  SyncKeyboardPolicyToPage;
  UpdateBounds;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.OnInternalSourceChanged;
var
  Src: PWideChar;
begin
  if (FWebView = nil) or FClosing then Exit;
  Src := nil;
  if Succeeded(FWebView.get_Source(Src)) and (Src <> nil) then
  begin
    FCurrentUrl := WideString(Src);
    CoTaskMemFree(Src);
  end;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.OnInternalTitleChanged;
var
  Tit: PWideChar;
begin
  if (FWebView = nil) or FClosing then Exit;
  Tit := nil;
  if Succeeded(FWebView.get_DocumentTitle(Tit)) and (Tit <> nil) then
  begin
    FCurrentTitle := WideString(Tit);
    CoTaskMemFree(Tit);
  end;
  NotifyStateChanged;
end;

function TVMixWebBrowserHost.StartControllerAsync(AGen: Integer): Boolean;
var
  CtrlObj: TWVCtrlHandler;
  CtrlIntf: ICoreWebView2CreateCoreWebView2ControllerCompletedHandler;
  HR: HResult;
begin
  Result := False;
  if FClosing or (not FActive) or (AGen <> FCreateGen) or (G_SharedEnv = nil) then Exit;
  if FController <> nil then
  begin
    Result := True;
    Exit;
  end;

  FHostPanel.HandleNeeded;
  if not FHostPanel.HandleAllocated then
  begin
    FLastError := 'Falha ao alocar HWND hospedeiro do WebView2.';
    FCreatePending := False;
    Exit;
  end;

  FCtrlInitDone := False;
  FCtrlInitHR := E_FAIL;
  FCreatePending := True;
  CtrlObj := TWVCtrlHandler.Create(Self);
  CtrlIntf := CtrlObj;
  HR := G_SharedEnv.CreateCoreWebView2Controller(FHostPanel.Handle, CtrlIntf);
  if Failed(HR) then
  begin
    CtrlObj.ClearOwner;
    CtrlIntf := nil;
    FCreatePending := False;
    FLastError := Format('CreateCoreWebView2Controller falhou (HR=0x%.8x).', [HR]);
    Exit;
  end;
  Result := True;
end;

function TVMixWebBrowserHost.InitControllerForPanel(ATimeoutMs: Cardinal): Boolean;
begin
  Result := False;
  if FController <> nil then
  begin
    Result := True;
    Exit;
  end;
  Inc(FCreateGen);
  FCreatePending := True;
  if not GarantirWebView2EnvAsync(Self, FLastError) then
  begin
    FCreatePending := False;
    Exit;
  end;
  FBrowserVersion := G_SharedVersion;
  if G_SharedEnv <> nil then
    Result := StartControllerAsync(FCreateGen)
  else
    Result := True; { Aguardando callback assincrono de OnInternalEnvDone sem bloquear UI }
end;

function TVMixWebBrowserHost.AttachAndLoad(AParent: TWinControl; const ASpec: string;
  const ACfg: TInputBrowserCfg): Boolean;
var
  TargetUrl: string;
  WUrl: WideString;
  HR: HResult;
begin
  Result := False;
  if AParent = nil then Exit;
  FClosing := False;
  FLastError := '';

  TargetUrl := NormalizeWebBrowserUrl(ASpec);
  FPendingUrl := TargetUrl;
  FCurrentUrl := TargetUrl;
  FCfg := ACfg;
  if FCfg.ZoomPct < 25 then FCfg.ZoomPct := 100;

  FHostPanel.Color := RGB(10, 15, 28);
  { Mesma protecao de ReparentTo: a troca de Parent destroi o HWND do painel }
  if (FController <> nil) and (FHostPanel.Parent <> AParent) and (GetParkingWnd <> 0) then
    FController.put_ParentWindow(FParkingWnd);
  FHostPanel.Parent := AParent;
  FHostPanel.Align := alClient;
  FHostPanel.Visible := True;
  AParent.Realign;
  FHostPanel.HandleNeeded;
  if FHostPanel.HandleAllocated then
    UpdateWindow(FHostPanel.Handle);

  FActive := True;
  if FController = nil then
  begin
    if not InitControllerForPanel(0) then
    begin
      FActive := False;
      FHostPanel.Visible := False;
      Exit;
    end;
    Result := True;
    NotifyStateChanged;
    Exit;
  end;

  if FHostPanel.HandleAllocated then
    FController.put_ParentWindow(FHostPanel.Handle);
  ApplyConfig(FCfg);
  UpdateBounds;
  FController.put_IsVisible(WV2_TRUE);

  if FWebView <> nil then
  begin
    WUrl := TargetUrl;
    HR := FWebView.Navigate(PWideChar(WUrl));
    if Failed(HR) then
    begin
      FLastError := Format('Navigate falhou (HR=0x%.8x).', [HR]);
      Exit;
    end;
  end;

  Result := True;
  NotifyStateChanged;
end;

function TVMixWebBrowserHost.GetParkingWnd: HWND;
begin
  { Janela popup oculta, fora da hierarquia da VCL: a VCL nunca a destroi. }
  if (FParkingWnd = 0) or (not IsWindow(FParkingWnd)) then
    FParkingWnd := CreateWindowEx(WS_EX_TOOLWINDOW, 'STATIC', 'VMixWebBrowserParking',
      WS_POPUP, 0, 0, 16, 16, 0, 0, HInstance, nil);
  Result := FParkingWnd;
end;

procedure TVMixWebBrowserHost.ReparentTo(ANewParent: TWinControl);
var
  Parking: HWND;
begin
  if ANewParent = nil then Exit;

  { Trocar o Parent de um TWinControl faz a VCL (Delphi 7) DESTRUIR o HWND dele
    (TWinControl.RemoveControl -> DestroyHandle). O Windows destroi junto a janela do
    WebView2, que e filha desse HWND: o navegador ficava em branco e sem teclado depois
    de "Ampliar" ou de ir/voltar do telao. Por isso o WebView2 e estacionado numa janela
    propria antes da troca e so depois e preso ao novo HWND do painel. }
  if (FController <> nil) and (FHostPanel.Parent <> ANewParent) then
  begin
    Parking := GetParkingWnd;
    if Parking <> 0 then
      FController.put_ParentWindow(Parking);
  end;

  FHostPanel.Parent := ANewParent;
  FHostPanel.Align := alClient;
  FHostPanel.Visible := True;
  ANewParent.Realign;
  FHostPanel.HandleNeeded;
  if FHostPanel.HandleAllocated then
  begin
    { HWND novo nasce habilitado: reaplica a politica de mouse do input }
    EnableWindow(FHostPanel.Handle, FCfg.MouseEnabled);
    UpdateWindow(FHostPanel.Handle);
  end;
  if FController <> nil then
  begin
    if FHostPanel.HandleAllocated then
      FController.put_ParentWindow(FHostPanel.Handle);
    FController.put_IsVisible(WV2_TRUE);
    UpdateBounds;
  end;
end;

procedure TVMixWebBrowserHost.FocusBrowser;
begin
  { COREWEBVIEW2_MOVE_FOCUS_REASON_PROGRAMMATIC = 0 }
  if (FController <> nil) and FCfg.KeyboardEnabled then
    FController.MoveFocus(0);
end;

procedure TVMixWebBrowserHost.Navigate(const AUrlOrSpec: string);
var
  Url: string;
  WUrl: WideString;
begin
  Url := NormalizeWebBrowserUrl(AUrlOrSpec);
  FCurrentUrl := Url;
  FPendingUrl := Url;
  if FWebView <> nil then
  begin
    WUrl := Url;
    FWebView.Navigate(PWideChar(WUrl));
  end;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.GoBack;
begin
  if (FWebView <> nil) and CanGoBack then
    FWebView.GoBack;
end;

procedure TVMixWebBrowserHost.GoForward;
begin
  if (FWebView <> nil) and CanGoForward then
    FWebView.GoForward;
end;

procedure TVMixWebBrowserHost.Reload;
begin
  if FWebView <> nil then
    FWebView.Reload;
end;

procedure TVMixWebBrowserHost.Stop;
begin
  if FWebView <> nil then
    FWebView.Stop;
end;

function TVMixWebBrowserHost.GetCanGoBack: Boolean;
var
  B: TWV2Bool;
begin
  Result := False;
  if (FWebView <> nil) and Succeeded(FWebView.get_CanGoBack(B)) then
    Result := (B <> 0);
end;

function TVMixWebBrowserHost.GetCanGoForward: Boolean;
var
  B: TWV2Bool;
begin
  Result := False;
  if (FWebView <> nil) and Succeeded(FWebView.get_CanGoForward(B)) then
    Result := (B <> 0);
end;

function TVMixWebBrowserHost.CalcEffectiveZoom(ADrawW: Integer): Double;
var
  LogicalW: Integer;
  AutoScale: Double;
begin
  LogicalW := FCfg.Width;
  if LogicalW <= 0 then LogicalW := 1920;
  if ADrawW <= 0 then
    AutoScale := 1.0
  else
  begin
    { Escala viewport desktop (ex: 1920x1080) dentro de monitores pequenos do Studio sem acionar layout mobile estreito }
    AutoScale := ADrawW / LogicalW;
    if AutoScale > 1.0 then AutoScale := 1.0;
  end;
  Result := EnsureRange(AutoScale * (EnsureRange(FCfg.ZoomPct, 25, 300) / 100.0), 0.25, 4.0);
end;

procedure TVMixWebBrowserHost.UpdateBounds;
var
  R, Dst: TRect;
  HostW, HostH, DrawW, DrawH: Integer;
  TargetRatio, HostRatio, EffZoom: Double;
begin
  if (FController = nil) or (FHostPanel = nil) or (not FHostPanel.HandleAllocated) then
    Exit;

  R := FHostPanel.ClientRect;
  HostW := R.Right - R.Left;
  HostH := R.Bottom - R.Top;
  if (HostW <= 0) or (HostH <= 0) then Exit;

  if (FCfg.Width > 0) and (FCfg.Height > 0) then
  begin
    TargetRatio := FCfg.Width / FCfg.Height;
    HostRatio := HostW / HostH;
    if Abs(TargetRatio - HostRatio) < 0.01 then
      Dst := R
    else if TargetRatio > HostRatio then
    begin
      DrawW := HostW;
      DrawH := Max(1, Round(HostW / TargetRatio));
      Dst := Rect(0, (HostH - DrawH) div 2, DrawW, ((HostH - DrawH) div 2) + DrawH);
    end
    else
    begin
      DrawH := HostH;
      DrawW := Max(1, Round(HostH * TargetRatio));
      Dst := Rect((HostW - DrawW) div 2, 0, ((HostW - DrawW) div 2) + DrawW, DrawH);
    end;
  end
  else
    Dst := R;

  EffZoom := CalcEffectiveZoom(Dst.Right - Dst.Left);
  FController.SetBoundsAndZoomFactor(Dst, EffZoom);
  FController.NotifyParentWindowPositionChanged;
end;

function TVMixWebBrowserHost.JsEscapeString(const AStr: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(AStr) do
  begin
    Ch := AStr[I];
    case Ch of
      '\': Result := Result + '\\';
      '''': Result := Result + '\''';
      '"': Result := Result + '\"';
      #13: Result := Result + '\r';
      #10: Result := Result + '\n';
      #9:  Result := Result + '\t';
    else
      Result := Result + Ch;
    end;
  end;
end;

function TVMixWebBrowserHost.ExecJs(const AJavascript: string): Boolean;
var
  WScript: WideString;
begin
  Result := False;
  if (FWebView = nil) or (Trim(AJavascript) = '') then Exit;
  WScript := AJavascript;
  Result := Succeeded(FWebView.ExecuteScript(PWideChar(WScript), nil));
end;

function TVMixWebBrowserHost.ExecuteScript(const AJavascript: string): Boolean;
begin
  Result := ExecJs(AJavascript);
end;

type
  TWVScriptResultCB = class(TInterfacedObject, ICoreWebView2ExecuteScriptCompletedHandler)
  public
    Done: Boolean;
    JsonRes: string;
    function Invoke(errorCode: HResult; resultObjectAsJson: PWideChar): HResult; stdcall;
  end;

function TWVScriptResultCB.Invoke(errorCode: HResult; resultObjectAsJson: PWideChar): HResult;
begin
  if Succeeded(errorCode) and (resultObjectAsJson <> nil) then
    JsonRes := WideString(resultObjectAsJson)
  else
    JsonRes := '';
  Done := True;
  Result := S_OK;
end;

function TVMixWebBrowserHost.QueryViewportWidthSync(ATimeoutMs: Cardinal): Integer;
begin
  if FCfg.Width > 0 then
    Result := FCfg.Width
  else if (FHostPanel <> nil) and (FHostPanel.ClientWidth > 0) then
    Result := FHostPanel.ClientWidth
  else
    Result := 1920;
end;

function TVMixWebBrowserHost.MeasureViewportWidthPx: Integer;
begin
  Result := QueryViewportWidthSync(500);
end;

procedure TVMixWebBrowserHost.SyncAudioToPage;
var
  WV8: ICoreWebView2_8;
  EffectiveMute: Boolean;
  MuteFlag: TWV2Bool;
  VolStr: string;
begin
  if FWebView = nil then Exit;
  EffectiveMute := FMuted or (not FCfg.AudioEnabled) or (FVolumePct <= 0);
  if EffectiveMute then MuteFlag := WV2_TRUE else MuteFlag := WV2_FALSE;
  if Succeeded(FWebView.QueryInterface(ICoreWebView2_8, WV8)) and (WV8 <> nil) then
    WV8.put_IsMuted(MuteFlag);

  VolStr := StringReplace(FormatFloat('0.00', EnsureRange(FVolumePct, 0, 100) / 100.0), ',', '.', [rfReplaceAll]);
  ExecJs(
    '(function(){try{' +
    'var v=' + VolStr + ',m=' + LowerCase(BoolToStr(EffectiveMute, True)) + ';' +
    'document.querySelectorAll("video,audio").forEach(function(el){el.muted=m;el.volume=v;});' +
    '}catch(e){}})();');
end;

procedure TVMixWebBrowserHost.SyncKeyboardPolicyToPage;
begin
  if FWebView = nil then Exit;
  if FCfg.KeyboardEnabled then
  begin
    ExecJs('window.__vmixKbEnabled=true;');
    if FController <> nil then
      FController.MoveFocus(0);
  end
  else
  begin
    ExecJs(
      '(function(){' +
      'window.__vmixKbEnabled=false;' +
      'if(!window.__vmixKbHook){window.__vmixKbHook=true;' +
      'window.addEventListener("keydown",function(e){if(!window.__vmixKbEnabled){e.stopPropagation();e.preventDefault();}},true);' +
      'window.addEventListener("keypress",function(e){if(!window.__vmixKbEnabled){e.stopPropagation();e.preventDefault();}},true);' +
      '}if(document.activeElement&&document.activeElement.blur)document.activeElement.blur();' +
      '})();');
  end;
end;

procedure TVMixWebBrowserHost.ApplyConfig(const ACfg: TInputBrowserCfg);
var
  Ctrl2: ICoreWebView2Controller2;
  Col: TCoreWebView2Color;
begin
  FCfg := ACfg;
  FCfg.ZoomPct := EnsureRange(FCfg.ZoomPct, 25, 300);

  if FController <> nil then
  begin
    if Succeeded(FController.QueryInterface(ICoreWebView2Controller2, Ctrl2)) and (Ctrl2 <> nil) then
    begin
      if FCfg.TransparentBg then
      begin
        Col.A := 0; Col.R := 0; Col.G := 0; Col.B := 0;
      end
      else
      begin
        Col.A := 255; Col.R := 10; Col.G := 15; Col.B := 28;
      end;
      Ctrl2.put_DefaultBackgroundColor(Col);
    end;
  end;

  if (FHostPanel <> nil) and FHostPanel.HandleAllocated then
    EnableWindow(FHostPanel.Handle, FCfg.MouseEnabled);

  SyncAudioToPage;
  SyncKeyboardPolicyToPage;
  if Trim(FCfg.CustomCSS) <> '' then
    InjectCustomCSS(FCfg.CustomCSS);

  if FAutoReloadTimer <> nil then
  begin
    if (FCfg.AutoReloadSec >= 5) and FActive then
    begin
      FAutoReloadTimer.Interval := EnsureRange(FCfg.AutoReloadSec, 5, 86400) * 1000;
      FAutoReloadTimer.Enabled := True;
    end
    else
      FAutoReloadTimer.Enabled := False;
  end;

  UpdateBounds;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.SetMuted(AMuted: Boolean);
begin
  FMuted := AMuted;
  SyncAudioToPage;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.SetVolumePct(AVol0a100: Integer);
begin
  FVolumePct := EnsureRange(AVol0a100, 0, 100);
  SyncAudioToPage;
end;

procedure TVMixWebBrowserHost.SetMouseEnabled(AEnabled: Boolean);
begin
  FCfg.MouseEnabled := AEnabled;
  if (FHostPanel <> nil) and FHostPanel.HandleAllocated then
    EnableWindow(FHostPanel.Handle, AEnabled);
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.SetKeyboardEnabled(AEnabled: Boolean);
begin
  FCfg.KeyboardEnabled := AEnabled;
  SyncKeyboardPolicyToPage;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.SetZoomPct(AZoomPct: Integer);
begin
  FCfg.ZoomPct := EnsureRange(AZoomPct, 25, 300);
  UpdateBounds;
  NotifyStateChanged;
end;

procedure TVMixWebBrowserHost.InjectCustomCSS(const ACss: string);
var
  EscCss: string;
begin
  FCfg.CustomCSS := ACss;
  if FWebView = nil then Exit;
  EscCss := JsEscapeString(ACss);
  ExecJs(
    '(function(){try{' +
    'var id="__vmix_custom_css",s=document.getElementById(id);' +
    'if(!s){s=document.createElement("style");s.id=id;(document.head||document.documentElement).appendChild(s);}' +
    's.textContent="' + EscCss + '";' +
    '}catch(e){}})();');
end;

procedure TVMixWebBrowserHost.CloseBrowser;
var
  WV8: ICoreWebView2_8;
begin
  FClosing := True;
  try
    Inc(FCreateGen);
    FCreatePending := False;
    UnregisterEnvWaiter(Self);
    if FAutoReloadTimer <> nil then
      FAutoReloadTimer.Enabled := False;
    if FWebView <> nil then
    begin
      if Succeeded(FWebView.QueryInterface(ICoreWebView2_8, WV8)) and (WV8 <> nil) then
        WV8.put_IsMuted(WV2_TRUE);
      ExecJs('document.querySelectorAll("video,audio").forEach(function(e){try{e.pause();e.src="";}catch(_){}});');
      try
        FWebView.Stop;
        FWebView.Navigate('about:blank');
      except
      end;
    end;
    UnhookEvents;
    if FController <> nil then
    begin
      try
        FController.put_IsVisible(WV2_FALSE);
        FController.Close;
      except
      end;
    end;
    FWebView := nil;
    FController := nil;
    if FHostPanel <> nil then
    begin
      FHostPanel.Visible := False;
      FHostPanel.Parent := nil;
    end;
    FActive := False;
    FReady := False;
    FCurrentUrl := '';
    FCurrentTitle := '';
  finally
    FClosing := False;
  end;
end;

type
  TPopoutBrowserHelper = class
  public
    Host: TVMixWebBrowserHost;
    Frm: TForm;
    EdtUrl: TEdit;
    BtnAudio: TButton;
    BtnGo: TButton;
    BtnClose: TButton;
    TmrUi: TTimer;
    FocoInicialFeito: Boolean;
    procedure SyncUi;
    procedure TopResize(Sender: TObject);
    procedure TmrUiTick(Sender: TObject);
    procedure BackClick(Sender: TObject);
    procedure FwdClick(Sender: TObject);
    procedure ReloadClick(Sender: TObject);
    procedure GoClick(Sender: TObject);
    procedure AudioClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure UrlKeyPress(Sender: TObject; var Key: Char);
  end;

procedure TPopoutBrowserHelper.SyncUi;
begin
  if (EdtUrl <> nil) and (Host <> nil) and (not EdtUrl.Focused) then
    EdtUrl.Text := Host.CurrentUrl;
  if (BtnAudio <> nil) and (Host <> nil) then
  begin
    if Host.Muted then
      BtnAudio.Caption := 'Som: MUDO'
    else
      BtnAudio.Caption := 'Som: ATIVO';
  end;
end;

procedure TPopoutBrowserHelper.TopResize(Sender: TObject);
var
  W: Integer;
begin
  { Layout calculado a partir da largura real da barra. Com Anchors, a regra era gravada
    antes do form ter tamanho final e os botoes da direita (Ir, Som, Voltar ao Studio)
    acabavam fora da janela. }
  if (Sender = nil) or (not (Sender is TControl)) then Exit;
  W := TControl(Sender).Width;
  if BtnClose <> nil then BtnClose.SetBounds(W - 154, 5, 146, 26);
  if BtnAudio <> nil then BtnAudio.SetBounds(W - 270, 5, 108, 26);
  if BtnGo <> nil then BtnGo.SetBounds(W - 320, 5, 42, 26);
  if EdtUrl <> nil then EdtUrl.SetBounds(164, 6, Max(120, W - 320 - 8 - 164), 24);
end;

procedure TPopoutBrowserHelper.TmrUiTick(Sender: TObject);
begin
  if Host = nil then Exit;
  { Foco inicial no site (so funciona com a janela ja visivel), depois mantem a barra
    de endereco em dia com a navegacao. }
  if (not FocoInicialFeito) and (Frm <> nil) and Frm.Visible then
  begin
    FocoInicialFeito := True;
    Host.FocusBrowser;
  end;
  SyncUi;
end;

procedure TPopoutBrowserHelper.BackClick(Sender: TObject);
begin
  if Host <> nil then Host.GoBack;
  SyncUi;
end;

procedure TPopoutBrowserHelper.FwdClick(Sender: TObject);
begin
  if Host <> nil then Host.GoForward;
  SyncUi;
end;

procedure TPopoutBrowserHelper.ReloadClick(Sender: TObject);
begin
  if Host <> nil then Host.Reload;
end;

procedure TPopoutBrowserHelper.GoClick(Sender: TObject);
begin
  if (Host <> nil) and (EdtUrl <> nil) and (Trim(EdtUrl.Text) <> '') then
    Host.Navigate(EdtUrl.Text);
end;

procedure TPopoutBrowserHelper.AudioClick(Sender: TObject);
begin
  if Host <> nil then
    Host.SetMuted(not Host.Muted);
  SyncUi;
end;

procedure TPopoutBrowserHelper.CloseClick(Sender: TObject);
begin
  if Frm <> nil then Frm.ModalResult := mrOk;
end;

procedure TPopoutBrowserHelper.UrlKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    GoClick(Sender);
  end;
end;

procedure AbrirJanelaInterativaWebBrowser(AHost: TVMixWebBrowserHost; const ATitulo: string);
var
  Helper: TPopoutBrowserHelper;
  PnlTop, PnlBody: TPanel;
  BtnBack, BtnFwd, BtnRel: TButton;
  OrigParent: TWinControl;
  OrigMouse, OrigKb: Boolean;
begin
  if (AHost = nil) or (not AHost.Active) or (AHost.HostPanel = nil) then Exit;
  OrigParent := AHost.HostPanel.Parent;
  OrigMouse := AHost.MouseEnabled;
  OrigKb := AHost.KeyboardEnabled;

  Helper := TPopoutBrowserHelper.Create;
  try
    Helper.Host := AHost;
    Helper.Frm := TForm.CreateNew(nil);
    try
      Helper.Frm.Caption := 'Web Browser Interativo vMix Pro - ' + ATitulo;
      Helper.Frm.Width := 1180;
      Helper.Frm.Height := 720;
      Helper.Frm.Position := poScreenCenter;
      Helper.Frm.Color := RGB(11, 15, 25);

      PnlTop := TPanel.Create(Helper.Frm);
      PnlTop.Parent := Helper.Frm;
      PnlTop.Align := alTop;
      PnlTop.Height := 36;
      PnlTop.BevelOuter := bvNone;
      PnlTop.Color := RGB(15, 23, 42);
      PnlTop.ParentBackground := False;

      BtnBack := TButton.Create(Helper.Frm);
      BtnBack.Parent := PnlTop;
      BtnBack.SetBounds(8, 5, 32, 26);
      BtnBack.Caption := '<';
      BtnBack.OnClick := Helper.BackClick;

      BtnFwd := TButton.Create(Helper.Frm);
      BtnFwd.Parent := PnlTop;
      BtnFwd.SetBounds(44, 5, 32, 26);
      BtnFwd.Caption := '>';
      BtnFwd.OnClick := Helper.FwdClick;

      BtnRel := TButton.Create(Helper.Frm);
      BtnRel.Parent := PnlTop;
      BtnRel.SetBounds(80, 5, 76, 26);
      BtnRel.Caption := 'Recarregar';
      BtnRel.OnClick := Helper.ReloadClick;

      Helper.EdtUrl := TEdit.Create(Helper.Frm);
      Helper.EdtUrl.Parent := PnlTop;
      Helper.EdtUrl.SetBounds(164, 6, 680, 24);
      Helper.EdtUrl.Color := RGB(30, 41, 59);
      Helper.EdtUrl.Font.Color := clWhite;
      Helper.EdtUrl.OnKeyPress := Helper.UrlKeyPress;

      Helper.BtnGo := TButton.Create(Helper.Frm);
      Helper.BtnGo.Parent := PnlTop;
      Helper.BtnGo.Caption := 'Ir';
      Helper.BtnGo.OnClick := Helper.GoClick;

      Helper.BtnAudio := TButton.Create(Helper.Frm);
      Helper.BtnAudio.Parent := PnlTop;
      Helper.BtnAudio.OnClick := Helper.AudioClick;

      Helper.BtnClose := TButton.Create(Helper.Frm);
      Helper.BtnClose.Parent := PnlTop;
      Helper.BtnClose.Caption := 'Voltar ao Studio';
      Helper.BtnClose.OnClick := Helper.CloseClick;

      PnlTop.OnResize := Helper.TopResize;
      Helper.TopResize(PnlTop);

      PnlBody := TPanel.Create(Helper.Frm);
      PnlBody.Parent := Helper.Frm;
      PnlBody.Align := alClient;
      PnlBody.BevelOuter := bvNone;
      PnlBody.Color := clBlack;
      PnlBody.ParentBackground := False;

      { Reparenta primeiro e so depois libera mouse/teclado: o HWND do painel e recriado
        na troca e a politica precisa valer para o HWND novo. }
      AHost.ReparentTo(PnlBody);
      AHost.SetMouseEnabled(True);
      AHost.SetKeyboardEnabled(True);
      Helper.SyncUi;

      Helper.TmrUi := TTimer.Create(Helper.Frm);
      Helper.TmrUi.Interval := 400;
      Helper.TmrUi.OnTimer := Helper.TmrUiTick;
      Helper.TmrUi.Enabled := True;

      Helper.Frm.ShowModal;
    finally
      if Helper.TmrUi <> nil then
        Helper.TmrUi.Enabled := False;
      try
        { Volta ao Studio antes de restaurar a politica, pelo mesmo motivo acima }
        if OrigParent <> nil then
          AHost.ReparentTo(OrigParent);
        AHost.SetMouseEnabled(OrigMouse);
        AHost.SetKeyboardEnabled(OrigKb);
      except
      end;
      Helper.Frm.Free;
    end;
  finally
    Helper.Free;
  end;
end;

initialization

finalization
  G_EnvHandlerIntf := nil;
  FreeAndNil(G_EnvWaiters);
  G_SharedEnv := nil;
  if G_WebView2Lib <> 0 then
  begin
    FreeLibrary(G_WebView2Lib);
    G_WebView2Lib := 0;
  end;
  if G_OleInitialized then
  begin
    OleUninitialize;
    G_OleInitialized := False;
  end;

end.
