unit uVMixContracts;

interface

uses
  Windows, SysUtils, Classes, Graphics, Math;

const
  VMIX_BUS_BIT_MASTER = 1;
  VMIX_BUS_BIT_A      = 2;
  VMIX_BUS_BIT_B      = 4;
  VMIX_BUS_BIT_C      = 8;
  VMIX_BUS_BIT_D      = 16;

  VMIX_MULTIVIEW_MAX_LAYERS = 10;

type
  TVMixInputSubType = (
    vistImage,
    vistVideo,
    vistCamera,
    vistWindowCapture,
    vistScreenCapture,
    vistAudioOnly,
    vistBrowser,
    vistNdiOmt,
    vistTitleGt,
    vistReplay,
    vistColour
  );

  TVMixTransitionStyle = (
    vtsFade,
    vtsWipeH,
    vtsWipeV,
    vtsCut,
    vtsSlideH,
    vtsZoom,
    vtsStinger,
    vtsMerge,
    vtsFly,
    vtsCrossZoom,
    vtsVerticalSlide,
    vtsWipeReverse,
    vtsForma,
    vtsFormaCirculo,
    vtsFormaLosango,
    vtsFormaCruz
  );

  TVMixAudioBusId = (busMaster, busA, busB, busC, busD);

  TAudioBusState = record
    BusId: TVMixAudioBusId;
    Name: string;
    GainDb: Double;
    PeakL: Double;
    PeakR: Double;
    Muted: Boolean;
    Solo: Boolean;
    DuckingActive: Boolean;
    DuckingThresholdDb: Double;
    DuckingReductionDb: Double;
    EqEnabled: Boolean;
    EqLowDb: Double;
    EqMidDb: Double;
    EqHighDb: Double;
    CompressorEnabled: Boolean;
    CompressorThresholdDb: Double;
    CompressorRatio: Double;
  end;

  TAudioInputState = record
    InputId: Integer;
    GainDb: Double;
    PeakL: Double;
    PeakR: Double;
    Muted: Boolean;
    Solo: Boolean;
    Afv: Boolean;
    BusMask: Integer;
    NoiseGateEnabled: Boolean;
    NoiseGateDb: Double;
    CompressorEnabled: Boolean;
    CompressorRatio: Double;
    DelayMs: Integer;
  end;

  TInputColorAdjust = record
    Enabled: Boolean;
    Brightness: Double;   // -0.50 .. +0.50
    Contrast: Double;     //  0.50 ..  2.00
    Saturation: Double;   //  0.00 ..  2.00
    Gamma: Double;        //  0.40 ..  2.40
    RedGain: Double;      //  0.50 ..  1.50
    GreenGain: Double;    //  0.50 ..  1.50
    BlueGain: Double;     //  0.50 ..  1.50
  end;

  TInputPositionTransform = record
    Enabled: Boolean;
    PanX: Double;         // -1.0 .. +1.0
    PanY: Double;         // -1.0 .. +1.0
    ZoomX: Double;        //  0.10 ..  4.00
    ZoomY: Double;        //  0.10 ..  4.00
    RotateDeg: Double;    // -180.0 .. +180.0
    CropL: Double;        //  0.00 ..  0.49
    CropT: Double;        //  0.00 ..  0.49
    CropR: Double;        //  0.00 ..  0.49
    CropB: Double;        //  0.00 ..  0.49
    MirrorH: Boolean;
    Sharpen: Boolean;
  end;

  TInputKeyingCfg = record
    ChromaActive: Boolean;
    ChromaColor: TColor;
    ChromaTolerance: Integer;
    ChromaSpill: Integer;
    LumaKeyActive: Boolean;
    LumaMin: Integer;     // 0..255
    LumaMax: Integer;     // 0..255
  end;

  TInputTriggerRule = record
    OnTransitionIn: string;
    OnTransitionOut: string;
    OnCompletion: string;
    DelayMs: Integer;
    TargetInputId: Integer;
  end;

  TInputBrowserCfg = record
    Width: Integer;           // 1920 default (0 = Auto fit)
    Height: Integer;          // 1080 default (0 = Auto fit)
    ZoomPct: Integer;         // 25..300 (100 default)
    MouseEnabled: Boolean;    // True default (vMix default)
    KeyboardEnabled: Boolean; // False default (vMix default: protects hotkeys)
    AudioEnabled: Boolean;    // True default
    TransparentBg: Boolean;   // False default (True = ARGB 0,0,0,0 for overlays)
    CustomCSS: string;        // Custom CSS injected on NavigationCompleted
    AutoReloadSec: Integer;   // 0 = disabled
  end;

  TInputProProfile = record
    InputId: Integer;
    Color: TInputColorAdjust;
    Position: TInputPositionTransform;
    Keying: TInputKeyingCfg;
    Trigger: TInputTriggerRule;
    Browser: TInputBrowserCfg;
    NoiseGateEnabled: Boolean;
    NoiseGateDb: Double;
    CompressorEnabled: Boolean;
    CompressorRatio: Double;
    AudioDelayMs: Integer;
    EqLowDb: Double;
    EqMidDb: Double;
    EqHighDb: Double;
  end;

  TReplayEventItem = record
    EventId: Integer;
    Title: string;
    FilePath: string;
    StartSec: Integer;
    EndSec: Integer;
    SpeedPct: Integer;
    TimestampStr: string;
  end;

  TStudioTransitionSlot = record
    Style: TVMixTransitionStyle;
    DurationMs: Integer;
  end;

  TVMixAudioSnapshot = record
    MasterPeakL: Double;
    MasterPeakR: Double;
    MicPeakL: Double;
    MicPeakR: Double;
    BusAPeakL: Double;
    BusAPeakR: Double;
    BusBPeakL: Double;
    BusBPeakR: Double;
    BusCPeakL: Double;
    BusCPeakR: Double;
    BusDPeakL: Double;
    BusDPeakR: Double;
    HeadphonesPeakL: Double;
    HeadphonesPeakR: Double;
    MasterGainDb: Double;
    BusAGainDb: Double;
    BusBGainDb: Double;
    BusCGainDb: Double;
    BusDGainDb: Double;
    HeadphonesGainDb: Double;
    MasterMuted: Boolean;
    BusAMuted: Boolean;
    BusBMuted: Boolean;
    BusCMuted: Boolean;
    BusDMuted: Boolean;
    HeadphonesMuted: Boolean;
    SoloActive: Boolean;
    SoloPflMode: Boolean;
    DuckingActive: Boolean;
    WasapiReady: Boolean;
    DeviceName: string;
  end;

  TGtTitleKind = (
    gtkLowerThird,
    gtkVersiculo,
    gtkWmbCitacao,
    gtkHinoLetra,
    gtkTimer,
    gtkTicker,
    gtkCardAviso
  );

  TGtAnimStyle = (
    gasNone,
    gasFade,
    gasSlideLeft,
    gasSlideUp,
    gasRevealBar
  );

  TGtTitlePayload = record
    TemplateId: Integer;
    Kind: TGtTitleKind;
    AnimStyle: TGtAnimStyle;
    Headline: string;
    Subhead: string;
    Badge: string;
    AccentColor: TColor;
    BgColor: TColor;
    BgAlpha: Byte;
    TextColor: TColor;
    DurationMs: Integer;
    PosX: Double;
    PosY: Double;
    WidthNorm: Double;
    HeightNorm: Double;
    AutoHideSec: Integer;
    DataSourceKind: string;
    DataSourceRef: string;
    TimerTargetSec: Integer;
    TimerRunning: Boolean;
    TickerSpeedPx: Integer;
  end;

  TMultiViewLayerCfg = record
    SlotIndex: Integer;
    InputId: Integer;
    Enabled: Boolean;
    PosX: Double;
    PosY: Double;
    Width: Double;
    Height: Double;
    BorderColor: TColor;
    BorderWidth: Integer;
    CropL: Double;
    CropT: Double;
    CropR: Double;
    CropB: Double;
    ChromaActive: Boolean;
    ChromaColor: TColor;
    ChromaTolerance: Integer;
    ZOrder: Integer;
  end;

  TMultiViewPreset = array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TMultiViewLayerCfg;

  TCaptureDeviceInfo = record
    FriendlyName: string;
    DevicePath: string;
    IsWindow: Boolean;
    WindowHwnd: HWND;
    MonitorIndex: Integer;
  end;

  TStreamProfileInfo = record
    IdPerfil: Integer;
    Nome: string;
    Protocolo: string;
    ServerUrl: string;
    StreamKey: string;
    VideoKbps: Integer;
    AudioKbps: Integer;
    Fps: Integer;
    Largura: Integer;
    Altura: Integer;
    PresetEncoder: string;
    HwEncoder: string;
    RecordFolder: string;
    RecordFormat: string;
    StreamAudioDevice: string;
    Ativo: Boolean;
  end;

  TStreamTelemetry = record
    Active: Boolean;
    Mode: string;
    ProfileName: string;
    ElapsedSec: Integer;
    Fps: Double;
    BitrateKbps: Double;
    DroppedFrames: Integer;
    OutputTarget: string;
    LastError: string;
  end;

  TPtzCommand = (
    ptzStop,
    ptzPanLeft,
    ptzPanRight,
    ptzTiltUp,
    ptzTiltDown,
    ptzZoomIn,
    ptzZoomOut,
    ptzFocusAuto,
    ptzPresetRecall,
    ptzPresetSave,
    ptzHome
  );

  TPtzCameraCfg = record
    IdCamera: Integer;
    Nome: string;
    Protocolo: string;
    HostIp: string;
    Porta: Integer;
    Usuario: string;
    Senha: string;
    Ativo: Boolean;
  end;

  TVMixRuntimeConfig = record
    // [MEDIA_ENGINE]
    FFmpegPath: string;
    FFprobePath: string;
    HwDecodePreferred: Boolean;
    GpuMode: string;
    StingerPath: string;
    StingerCutMs: Integer;
    // [AUDIO_MIXER]
    DuckingEnabled: Boolean;
    DuckingThresholdDb: Double;
    DuckingReductionDb: Double;
    VuDecayFactor: Double;
    CaptureDeviceId: string;
    // [CAPTURE]
    DefaultCameraId: string;
    CaptureFps: Integer;
    WindowCaptureMode: string;
    // [NDI_OMT]
    NdiOmtEnabled: Boolean;
    NdiBridgeExePath: string;
    NdiPublishName: string;
    NdiPipeName: string;
    NdiSharedMemName: string;
    OmtPort: Integer;
    NdiDiscoveryTimeoutMs: Integer;
    // [STREAMING]
    StreamProfileName: string;
    StreamProtocol: string;
    StreamServerUrl: string;
    StreamKey: string;
    StreamVideoKbps: Integer;
    StreamAudioKbps: Integer;
    StreamFps: Integer;
    StreamWidth: Integer;
    StreamHeight: Integer;
    StreamPresetEncoder: string;
    StreamHwEncoder: string;
    RecordFolder: string;
    RecordFormat: string;
    StreamAudioDevice: string;
    // [WEB_CONTROLLER]
    WebCtrlEnabled: Boolean;
    WebCtrlPort: Integer;
    WebCtrlPinHash: string;
    WebCtrlBindHost: string;
    WebCtrlTallyEnabled: Boolean;
    // [PTZ]
    PtzActiveCameraId: Integer;
    PtzProtocol: string;
    PtzHost: string;
    PtzPort: Integer;
    PtzUsername: string;
    PtzPassword: string;
    // [VMIX_PRO] — Studio Chrome, 4 Programmable Transitions, Audio Dock, Replay, Clocks
    TransSlots: array[1..4] of TStudioTransitionSlot;
    QuickPlayStyle: string;
    QuickPlayMs: Integer;
    ShowTBar: Boolean;
    AudioDockVisible: Boolean;
    AudioDockWidth: Integer;
    ReplayBufferSec: Integer;
    ReplayFolder: string;
    ReplayDefaultSpeedPct: Integer;
    ProductionClockMin: Integer;
    SoloPflMode: Boolean;
    BusCName: string;
    BusDName: string;
  end;

  TVMixInputSnapshot = record
    IdMateria: Integer;
    Titulo: string;
    SubTipo: string;
    IsPreview: Boolean;
    IsProgram: Boolean;
    OverlayCanal: Integer;
    ChromaAtivo: Boolean;
    AudioMuted: Boolean;
  end;

  TVMixStatusSnapshot = record
    ProgramMateriaId: Integer;
    ProgramTitle: string;
    PreviewMateriaId: Integer;
    PreviewTitle: string;
    TransitionStyle: string;
    FadeToBlack: Boolean;
    RecordingActive: Boolean;
    StreamingActive: Boolean;
    Overlay1Active: Boolean;
    Overlay2Active: Boolean;
    Overlay3Active: Boolean;
    Overlay4Active: Boolean;
    StreamFps: Double;
    StreamKbps: Double;
    MasterPeakL: Double;
    MasterPeakR: Double;
    Inputs: array of TVMixInputSnapshot;
  end;

function VMixInputSubTypeToStr(const ASubType: TVMixInputSubType): string;
function StrToVMixInputSubType(const AStr: string): TVMixInputSubType;
function VMixTransitionStyleToStr(const AStyle: TVMixTransitionStyle): string;
function StrToVMixTransitionStyle(const AStr: string): TVMixTransitionStyle;
function GtTitleKindToStr(const AKind: TGtTitleKind): string;
function StrToGtTitleKind(const AStr: string): TGtTitleKind;
function DefaultGtTitlePayload(const AKind: TGtTitleKind = gtkLowerThird): TGtTitlePayload;
procedure InitDefaultMultiViewPreset(var APreset: TMultiViewPreset);
function DefaultInputProProfile(AInputId: Integer = 0): TInputProProfile;
function LoadInputProProfile(AInputId: Integer; const ABaseDir: string = ''): TInputProProfile;
procedure SaveInputProProfile(const AProfile: TInputProProfile; const ABaseDir: string = '');
function BusMaskToText(ABusMask: Integer): string;
function ParseBusMaskText(const AStr: string): Integer;

implementation

uses
  IniFiles;

function VMixInputSubTypeToStr(const ASubType: TVMixInputSubType): string;
begin
  case ASubType of
    vistImage:         Result := 'IMAGEM';
    vistVideo:         Result := 'VIDEO';
    vistCamera:        Result := 'CAMERA';
    vistWindowCapture: Result := 'JANELA';
    vistScreenCapture: Result := 'TELA';
    vistAudioOnly:     Result := 'AUDIO';
    vistBrowser:       Result := 'BROWSER';
    vistNdiOmt:        Result := 'NDI_OMT';
    vistTitleGt:       Result := 'TITULO_GT';
    vistReplay:        Result := 'REPLAY';
    vistColour:        Result := 'COLOUR';
  else
    Result := 'VIDEO';
  end;
end;

function StrToVMixInputSubType(const AStr: string): TVMixInputSubType;
var
  S: string;
begin
  S := UpperCase(Trim(AStr));
  if (S = 'IMAGEM') or (S = 'IMAGE') or (S = 'FOTO') then
    Result := vistImage
  else if (S = 'CAMERA') or (S = 'WEBCAM') or (S = 'UVC') then
    Result := vistCamera
  else if (S = 'JANELA') or (S = 'WINDOW') then
    Result := vistWindowCapture
  else if (S = 'TELA') or (S = 'SCREEN') or (S = 'MONITOR') then
    Result := vistScreenCapture
  else if (S = 'AUDIO') or (S = 'SOM') then
    Result := vistAudioOnly
  else if (S = 'BROWSER') or (S = 'WEB') then
    Result := vistBrowser
  else if (S = 'NDI') or (S = 'OMT') or (S = 'NDI_OMT') then
    Result := vistNdiOmt
  else if (S = 'TITULO') or (S = 'TITULO_GT') or (S = 'GT') then
    Result := vistTitleGt
  else if (S = 'REPLAY') then
    Result := vistReplay
  else if (S = 'COLOUR') or (S = 'COLOR') or (S = 'COR') then
    Result := vistColour
  else
    Result := vistVideo;
end;

function VMixTransitionStyleToStr(const AStyle: TVMixTransitionStyle): string;
begin
  case AStyle of
    vtsFade:          Result := 'Fade';
    vtsWipeH:         Result := 'WipeH';
    vtsWipeV:         Result := 'WipeV';
    vtsCut:           Result := 'Cut';
    vtsSlideH:        Result := 'SlideH';
    vtsZoom:          Result := 'Zoom';
    vtsStinger:       Result := 'Stinger';
    vtsMerge:         Result := 'Merge';
    vtsFly:           Result := 'Fly';
    vtsCrossZoom:     Result := 'CrossZoom';
    vtsVerticalSlide: Result := 'VertSlide';
    vtsWipeReverse:   Result := 'WipeRev';
    vtsForma:         Result := 'Forma';
    vtsFormaCirculo:  Result := 'FormaCirculo';
    vtsFormaLosango:  Result := 'FormaLosango';
    vtsFormaCruz:     Result := 'FormaCruz';
  else
    Result := 'Fade';
  end;
end;

function StrToVMixTransitionStyle(const AStr: string): TVMixTransitionStyle;
var
  S: string;
begin
  S := UpperCase(Trim(AStr));
  if (S = 'WIPEH') or (S = 'WIPE H') or (S = 'WIPE') then
    Result := vtsWipeH
  else if (S = 'WIPEV') or (S = 'WIPE V') or (S = 'VERTICALWIPE') then
    Result := vtsWipeV
  else if (S = 'WIPEREV') or (S = 'WIPEREVERSE') then
    Result := vtsWipeReverse
  else if (S = 'CUT') or (S = 'CORTE') then
    Result := vtsCut
  else if (S = 'SLIDEH') or (S = 'SLIDE') then
    Result := vtsSlideH
  else if (S = 'VERTSLIDE') or (S = 'VERTICALSLIDE') then
    Result := vtsVerticalSlide
  else if (S = 'ZOOM') then
    Result := vtsZoom
  else if (S = 'CROSSZOOM') then
    Result := vtsCrossZoom
  else if (S = 'MERGE') then
    Result := vtsMerge
  else if (S = 'FLY') or (S = 'FLYROTATE') then
    Result := vtsFly
  else if (S = 'STINGER') or (S = 'STINGER1') then
    Result := vtsStinger
  else if (S = 'FORMA') or (S = 'FORMACAIXA') or (S = 'SHAPE') or (S = 'BOXOUT') or (S = 'CAIXA') then
    Result := vtsForma
  else if (S = 'FORMACIRCULO') or (S = 'FORMA CIRCULO') or (S = 'CIRCLE') or (S = 'CIRCLEOUT') or (S = 'CIRCULO') then
    Result := vtsFormaCirculo
  else if (S = 'FORMALOSANGO') or (S = 'FORMA LOSANGO') or (S = 'DIAMOND') or (S = 'DIAMONDOUT') or (S = 'LOSANGO') then
    Result := vtsFormaLosango
  else if (S = 'FORMACRUZ') or (S = 'FORMA CRUZ') or (S = 'PLUS') or (S = 'PLUSOUT') or (S = 'CRUZ') then
    Result := vtsFormaCruz
  else
    Result := vtsFade;
end;

function GtTitleKindToStr(const AKind: TGtTitleKind): string;
begin
  case AKind of
    gtkLowerThird: Result := 'LOWER_THIRD';
    gtkVersiculo:  Result := 'VERSICULO';
    gtkWmbCitacao: Result := 'WMB_CITACAO';
    gtkHinoLetra:  Result := 'HINO_LETRA';
    gtkTimer:      Result := 'TIMER';
    gtkTicker:     Result := 'TICKER';
    gtkCardAviso:  Result := 'CARD_AVISO';
  else
    Result := 'LOWER_THIRD';
  end;
end;

function StrToGtTitleKind(const AStr: string): TGtTitleKind;
var
  S: string;
begin
  S := UpperCase(Trim(AStr));
  if S = 'VERSICULO' then
    Result := gtkVersiculo
  else if S = 'WMB_CITACAO' then
    Result := gtkWmbCitacao
  else if S = 'HINO_LETRA' then
    Result := gtkHinoLetra
  else if S = 'TIMER' then
    Result := gtkTimer
  else if S = 'TICKER' then
    Result := gtkTicker
  else if S = 'CARD_AVISO' then
    Result := gtkCardAviso
  else
    Result := gtkLowerThird;
end;

function DefaultGtTitlePayload(const AKind: TGtTitleKind): TGtTitlePayload;
begin
  Result.TemplateId := 0;
  Result.Kind := AKind;
  Result.AnimStyle := gasSlideLeft;
  Result.Headline := '';
  Result.Subhead := '';
  Result.Badge := 'AO VIVO';
  Result.AccentColor := RGB(16, 185, 129);
  Result.BgColor := RGB(15, 23, 42);
  Result.BgAlpha := 232;
  Result.TextColor := RGB(248, 250, 252);
  Result.DurationMs := 320;
  Result.DataSourceKind := 'MANUAL';
  Result.DataSourceRef := '';
  Result.TimerTargetSec := 300;
  Result.TimerRunning := False;
  Result.TickerSpeedPx := 90;
  Result.AutoHideSec := 0;

  case AKind of
    gtkLowerThird:
      begin
        Result.PosX := 0.04;
        Result.PosY := 0.77;
        Result.WidthNorm := 0.56;
        Result.HeightNorm := 0.16;
        Result.Badge := 'PALAVRA';
      end;
    gtkVersiculo:
      begin
        Result.PosX := 0.05;
        Result.PosY := 0.72;
        Result.WidthNorm := 0.90;
        Result.HeightNorm := 0.22;
        Result.Badge := 'B'#205'BLIA SAGRADA';
        Result.AccentColor := RGB(56, 189, 248);
        Result.AnimStyle := gasFade;
      end;
    gtkWmbCitacao:
      begin
        Result.PosX := 0.05;
        Result.PosY := 0.70;
        Result.WidthNorm := 0.90;
        Result.HeightNorm := 0.24;
        Result.Badge := 'A MENSAGEM';
        Result.AccentColor := RGB(245, 158, 11);
        Result.AnimStyle := gasFade;
      end;
    gtkHinoLetra:
      begin
        Result.PosX := 0.06;
        Result.PosY := 0.74;
        Result.WidthNorm := 0.88;
        Result.HeightNorm := 0.20;
        Result.Badge := 'LOUVOR';
        Result.AccentColor := RGB(168, 85, 247);
        Result.AnimStyle := gasSlideUp;
      end;
    gtkTimer:
      begin
        Result.PosX := 0.76;
        Result.PosY := 0.05;
        Result.WidthNorm := 0.20;
        Result.HeightNorm := 0.13;
        Result.Badge := 'CRON'#212'METRO';
        Result.AccentColor := RGB(239, 68, 68);
        Result.AnimStyle := gasFade;
      end;
    gtkTicker:
      begin
        Result.PosX := 0.00;
        Result.PosY := 0.91;
        Result.WidthNorm := 1.00;
        Result.HeightNorm := 0.07;
        Result.Badge := 'AVISOS';
        Result.AccentColor := RGB(37, 99, 235);
        Result.AnimStyle := gasSlideUp;
      end;
    gtkCardAviso:
      begin
        Result.PosX := 0.62;
        Result.PosY := 0.05;
        Result.WidthNorm := 0.34;
        Result.HeightNorm := 0.22;
        Result.Badge := 'AVISO';
        Result.AccentColor := RGB(234, 179, 8);
        Result.AnimStyle := gasSlideLeft;
      end;
  end;
end;

procedure InitDefaultMultiViewPreset(var APreset: TMultiViewPreset);
var
  I: Integer;
begin
  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    APreset[I].SlotIndex := I + 1;
    APreset[I].InputId := 0;
    APreset[I].Enabled := False;
    APreset[I].BorderColor := RGB(56, 189, 248);
    APreset[I].BorderWidth := 2;
    APreset[I].CropL := 0.0;
    APreset[I].CropT := 0.0;
    APreset[I].CropR := 0.0;
    APreset[I].CropB := 0.0;
    APreset[I].ChromaActive := False;
    APreset[I].ChromaColor := RGB(0, 177, 64);
    APreset[I].ChromaTolerance := 48;
    APreset[I].ZOrder := I + 1;
  end;
  // Layout padrao Dual Split + PIP para culto
  APreset[0].PosX := 0.00; APreset[0].PosY := 0.00; APreset[0].Width := 1.00; APreset[0].Height := 1.00; APreset[0].BorderWidth := 0;
  APreset[1].PosX := 0.68; APreset[1].PosY := 0.64; APreset[1].Width := 0.29; APreset[1].Height := 0.29;
  APreset[2].PosX := 0.03; APreset[2].PosY := 0.64; APreset[2].Width := 0.29; APreset[2].Height := 0.29;
  APreset[3].PosX := 0.03; APreset[3].PosY := 0.04; APreset[3].Width := 0.24; APreset[3].Height := 0.24;
  for I := 4 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    APreset[I].PosX := 0.04 + ((I - 4) * 0.14);
    APreset[I].PosY := 0.05;
    APreset[I].Width := 0.22;
    APreset[I].Height := 0.22;
  end;
end;

function IniFloatSafeRead(Ini: TIniFile; const Sec, Key: string; const Def: Double): Double;
var
  S: string;
begin
  S := Trim(Ini.ReadString(Sec, Key, ''));
  if S = '' then
  begin
    Result := Def;
    Exit;
  end;
  S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
  S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
  Result := StrToFloatDef(S, Def);
end;

procedure IniFloatSafeWrite(Ini: TIniFile; const Sec, Key: string; const Val: Double);
var
  S: string;
begin
  S := FormatFloat('0.000', Val);
  S := StringReplace(S, ',', '.', [rfReplaceAll]);
  Ini.WriteString(Sec, Key, S);
end;

function ResolveInputsProIniPath(const ABaseDir: string): string;
var
  Dir: string;
begin
  Dir := Trim(ABaseDir);
  if Dir = '' then
    Dir := ExtractFilePath(ParamStr(0));
  Result := IncludeTrailingPathDelimiter(Dir) + 'VMixInputsPro.ini';
end;

function DefaultInputProProfile(AInputId: Integer): TInputProProfile;
begin
  Finalize(Result);
  FillChar(Result, SizeOf(Result), 0);
  Result.InputId := AInputId;
  Result.Color.Enabled := False;
  Result.Color.Brightness := 0.0;
  Result.Color.Contrast := 1.0;
  Result.Color.Saturation := 1.0;
  Result.Color.Gamma := 1.0;
  Result.Color.RedGain := 1.0;
  Result.Color.GreenGain := 1.0;
  Result.Color.BlueGain := 1.0;

  Result.Position.Enabled := False;
  Result.Position.PanX := 0.0;
  Result.Position.PanY := 0.0;
  Result.Position.ZoomX := 1.0;
  Result.Position.ZoomY := 1.0;
  Result.Position.RotateDeg := 0.0;
  Result.Position.CropL := 0.0;
  Result.Position.CropT := 0.0;
  Result.Position.CropR := 0.0;
  Result.Position.CropB := 0.0;
  Result.Position.MirrorH := False;
  Result.Position.Sharpen := False;

  Result.Keying.ChromaActive := False;
  Result.Keying.ChromaColor := TColor(RGB(0, 177, 64));
  Result.Keying.ChromaTolerance := 48;
  Result.Keying.ChromaSpill := 18;
  Result.Keying.LumaKeyActive := False;
  Result.Keying.LumaMin := 0;
  Result.Keying.LumaMax := 18;

  Result.Trigger.OnTransitionIn := 'NONE';
  Result.Trigger.OnTransitionOut := 'NONE';
  Result.Trigger.OnCompletion := 'NONE';
  Result.Trigger.DelayMs := 0;
  Result.Trigger.TargetInputId := 0;

  Result.Browser.Width := 1920;
  Result.Browser.Height := 1080;
  Result.Browser.ZoomPct := 100;
  Result.Browser.MouseEnabled := True;
  Result.Browser.KeyboardEnabled := False;
  Result.Browser.AudioEnabled := True;
  Result.Browser.TransparentBg := False;
  Result.Browser.CustomCSS := '';
  Result.Browser.AutoReloadSec := 0;

  Result.NoiseGateEnabled := False;
  Result.NoiseGateDb := -45.0;
  Result.CompressorEnabled := False;
  Result.CompressorRatio := 3.0;
  Result.AudioDelayMs := 0;
  Result.EqLowDb := 0.0;
  Result.EqMidDb := 0.0;
  Result.EqHighDb := 0.0;
end;

function EncodeCssIniValue(const ACss: string): string;
begin
  Result := StringReplace(ACss, #13#10, '|NL|', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '|NL|', [rfReplaceAll]);
  Result := StringReplace(Result, #13, '', [rfReplaceAll]);
end;

function DecodeCssIniValue(const AStr: string): string;
begin
  Result := StringReplace(AStr, '|NL|', #13#10, [rfReplaceAll]);
end;

{ Cache em memoria dos perfis Pro por input.
  Antes cada chamada abria o VMixInputsPro.ini e lia ~50 chaves (GetPrivateProfileString),
  o que acontecia por item em toda recarga da lista e a cada take/VU.
  O cache e invalidado quando o arquivo muda (data/tamanho) ou quando SaveInputProProfile grava. }
type
  TInputProCacheEntry = record
    InputId: Integer;
    Profile: TInputProProfile;
  end;

var
  G_ProfCacheCS: TRTLCriticalSection;
  G_ProfCacheCSOk: Boolean = False;
  G_ProfCachePath: string = '';
  G_ProfCacheStampLo: DWORD = 0;
  G_ProfCacheStampHi: DWORD = 0;
  G_ProfCacheSize: DWORD = 0;
  G_ProfCacheExists: Boolean = False;
  G_ProfCacheItems: array of TInputProCacheEntry;

procedure InvalidarCacheInputPro;
begin
  if not G_ProfCacheCSOk then Exit;
  EnterCriticalSection(G_ProfCacheCS);
  try
    SetLength(G_ProfCacheItems, 0);
    G_ProfCachePath := '';
  finally
    LeaveCriticalSection(G_ProfCacheCS);
  end;
end;

function LoadInputProProfileFromIni(AInputId: Integer; const ABaseDir: string): TInputProProfile; forward;

function LoadInputProProfile(AInputId: Integer; const ABaseDir: string): TInputProProfile;
var
  Path: string;
  FAD: TWin32FileAttributeData;
  Existe: Boolean;
  I, N: Integer;
begin
  Result := DefaultInputProProfile(AInputId);
  if AInputId <= 0 then Exit;
  if not G_ProfCacheCSOk then
  begin
    Result := LoadInputProProfileFromIni(AInputId, ABaseDir);
    Exit;
  end;

  Path := ResolveInputsProIniPath(ABaseDir);
  FillChar(FAD, SizeOf(FAD), 0);
  Existe := GetFileAttributesEx(PChar(Path), GetFileExInfoStandard, @FAD) and
            ((FAD.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0);

  EnterCriticalSection(G_ProfCacheCS);
  try
    if (not SameText(G_ProfCachePath, Path)) or (Existe <> G_ProfCacheExists) or
       (FAD.ftLastWriteTime.dwLowDateTime <> G_ProfCacheStampLo) or
       (FAD.ftLastWriteTime.dwHighDateTime <> G_ProfCacheStampHi) or
       (FAD.nFileSizeLow <> G_ProfCacheSize) then
    begin
      SetLength(G_ProfCacheItems, 0);
      G_ProfCachePath := Path;
      G_ProfCacheExists := Existe;
      G_ProfCacheStampLo := FAD.ftLastWriteTime.dwLowDateTime;
      G_ProfCacheStampHi := FAD.ftLastWriteTime.dwHighDateTime;
      G_ProfCacheSize := FAD.nFileSizeLow;
    end;
    for I := 0 to High(G_ProfCacheItems) do
      if G_ProfCacheItems[I].InputId = AInputId then
      begin
        Result := G_ProfCacheItems[I].Profile;
        Exit;
      end;
  finally
    LeaveCriticalSection(G_ProfCacheCS);
  end;

  if Existe then
    Result := LoadInputProProfileFromIni(AInputId, ABaseDir);

  EnterCriticalSection(G_ProfCacheCS);
  try
    if SameText(G_ProfCachePath, Path) then
    begin
      N := Length(G_ProfCacheItems);
      SetLength(G_ProfCacheItems, N + 1);
      G_ProfCacheItems[N].InputId := AInputId;
      G_ProfCacheItems[N].Profile := Result;
    end;
  finally
    LeaveCriticalSection(G_ProfCacheCS);
  end;
end;

function LoadInputProProfileFromIni(AInputId: Integer; const ABaseDir: string): TInputProProfile;
var
  Ini: TIniFile;
  Sec, Path: string;
begin
  Result := DefaultInputProProfile(AInputId);
  if AInputId <= 0 then Exit;
  Path := ResolveInputsProIniPath(ABaseDir);
  if not FileExists(Path) then Exit;
  Sec := 'INPUT_' + IntToStr(AInputId);
  Ini := TIniFile.Create(Path);
  try
    Result.Color.Enabled := Ini.ReadInteger(Sec, 'ColorEnabled', 0) <> 0;
    Result.Color.Brightness := IniFloatSafeRead(Ini, Sec, 'Brightness', 0.0);
    Result.Color.Contrast := IniFloatSafeRead(Ini, Sec, 'Contrast', 1.0);
    Result.Color.Saturation := IniFloatSafeRead(Ini, Sec, 'Saturation', 1.0);
    Result.Color.Gamma := IniFloatSafeRead(Ini, Sec, 'Gamma', 1.0);
    Result.Color.RedGain := IniFloatSafeRead(Ini, Sec, 'RedGain', 1.0);
    Result.Color.GreenGain := IniFloatSafeRead(Ini, Sec, 'GreenGain', 1.0);
    Result.Color.BlueGain := IniFloatSafeRead(Ini, Sec, 'BlueGain', 1.0);

    Result.Position.Enabled := Ini.ReadInteger(Sec, 'PosEnabled', 0) <> 0;
    Result.Position.PanX := IniFloatSafeRead(Ini, Sec, 'PanX', 0.0);
    Result.Position.PanY := IniFloatSafeRead(Ini, Sec, 'PanY', 0.0);
    Result.Position.ZoomX := IniFloatSafeRead(Ini, Sec, 'ZoomX', 1.0);
    Result.Position.ZoomY := IniFloatSafeRead(Ini, Sec, 'ZoomY', 1.0);
    Result.Position.RotateDeg := IniFloatSafeRead(Ini, Sec, 'RotateDeg', 0.0);
    Result.Position.CropL := IniFloatSafeRead(Ini, Sec, 'CropL', 0.0);
    Result.Position.CropT := IniFloatSafeRead(Ini, Sec, 'CropT', 0.0);
    Result.Position.CropR := IniFloatSafeRead(Ini, Sec, 'CropR', 0.0);
    Result.Position.CropB := IniFloatSafeRead(Ini, Sec, 'CropB', 0.0);
    Result.Position.MirrorH := Ini.ReadInteger(Sec, 'MirrorH', 0) <> 0;
    Result.Position.Sharpen := Ini.ReadInteger(Sec, 'Sharpen', 0) <> 0;

    Result.Keying.ChromaActive := Ini.ReadInteger(Sec, 'ChromaActive', 0) <> 0;
    Result.Keying.ChromaColor := TColor(Ini.ReadInteger(Sec, 'ChromaColor', RGB(0, 177, 64)));
    Result.Keying.ChromaTolerance := Ini.ReadInteger(Sec, 'ChromaTolerance', 48);
    Result.Keying.ChromaSpill := Ini.ReadInteger(Sec, 'ChromaSpill', 18);
    Result.Keying.LumaKeyActive := Ini.ReadInteger(Sec, 'LumaKeyActive', 0) <> 0;
    Result.Keying.LumaMin := Ini.ReadInteger(Sec, 'LumaMin', 0);
    Result.Keying.LumaMax := Ini.ReadInteger(Sec, 'LumaMax', 18);

    Result.Trigger.OnTransitionIn := Ini.ReadString(Sec, 'TriggerOnIn', 'NONE');
    Result.Trigger.OnTransitionOut := Ini.ReadString(Sec, 'TriggerOnOut', 'NONE');
    Result.Trigger.OnCompletion := Ini.ReadString(Sec, 'TriggerOnEnd', 'NONE');
    Result.Trigger.DelayMs := Ini.ReadInteger(Sec, 'TriggerDelayMs', 0);
    Result.Trigger.TargetInputId := Ini.ReadInteger(Sec, 'TriggerTargetId', 0);

    Result.Browser.Width := Ini.ReadInteger(Sec, 'WebWidth', 1920);
    Result.Browser.Height := Ini.ReadInteger(Sec, 'WebHeight', 1080);
    Result.Browser.ZoomPct := EnsureRange(Ini.ReadInteger(Sec, 'WebZoomPct', 100), 25, 300);
    Result.Browser.MouseEnabled := Ini.ReadInteger(Sec, 'WebMouseEnabled', 1) <> 0;
    Result.Browser.KeyboardEnabled := Ini.ReadInteger(Sec, 'WebKeyboardEnabled', 0) <> 0;
    Result.Browser.AudioEnabled := Ini.ReadInteger(Sec, 'WebAudioEnabled', 1) <> 0;
    Result.Browser.TransparentBg := Ini.ReadInteger(Sec, 'WebTransparentBg', 0) <> 0;
    Result.Browser.CustomCSS := DecodeCssIniValue(Ini.ReadString(Sec, 'WebCustomCSS', ''));
    Result.Browser.AutoReloadSec := Max(0, Ini.ReadInteger(Sec, 'WebAutoReloadSec', 0));

    Result.NoiseGateEnabled := Ini.ReadInteger(Sec, 'NoiseGateEnabled', 0) <> 0;
    Result.NoiseGateDb := IniFloatSafeRead(Ini, Sec, 'NoiseGateDb', -45.0);
    Result.CompressorEnabled := Ini.ReadInteger(Sec, 'CompEnabled', 0) <> 0;
    Result.CompressorRatio := IniFloatSafeRead(Ini, Sec, 'CompRatio', 3.0);
    Result.AudioDelayMs := Ini.ReadInteger(Sec, 'AudioDelayMs', 0);
    Result.EqLowDb := IniFloatSafeRead(Ini, Sec, 'EqLowDb', 0.0);
    Result.EqMidDb := IniFloatSafeRead(Ini, Sec, 'EqMidDb', 0.0);
    Result.EqHighDb := IniFloatSafeRead(Ini, Sec, 'EqHighDb', 0.0);
  finally
    Ini.Free;
  end;
end;

procedure SaveInputProProfile(const AProfile: TInputProProfile; const ABaseDir: string);
var
  Ini: TIniFile;
  Sec: string;
begin
  if AProfile.InputId <= 0 then Exit;
  InvalidarCacheInputPro;
  Sec := 'INPUT_' + IntToStr(AProfile.InputId);
  Ini := TIniFile.Create(ResolveInputsProIniPath(ABaseDir));
  try
    Ini.WriteInteger(Sec, 'ColorEnabled', Ord(AProfile.Color.Enabled));
    IniFloatSafeWrite(Ini, Sec, 'Brightness', AProfile.Color.Brightness);
    IniFloatSafeWrite(Ini, Sec, 'Contrast', AProfile.Color.Contrast);
    IniFloatSafeWrite(Ini, Sec, 'Saturation', AProfile.Color.Saturation);
    IniFloatSafeWrite(Ini, Sec, 'Gamma', AProfile.Color.Gamma);
    IniFloatSafeWrite(Ini, Sec, 'RedGain', AProfile.Color.RedGain);
    IniFloatSafeWrite(Ini, Sec, 'GreenGain', AProfile.Color.GreenGain);
    IniFloatSafeWrite(Ini, Sec, 'BlueGain', AProfile.Color.BlueGain);

    Ini.WriteInteger(Sec, 'PosEnabled', Ord(AProfile.Position.Enabled));
    IniFloatSafeWrite(Ini, Sec, 'PanX', AProfile.Position.PanX);
    IniFloatSafeWrite(Ini, Sec, 'PanY', AProfile.Position.PanY);
    IniFloatSafeWrite(Ini, Sec, 'ZoomX', AProfile.Position.ZoomX);
    IniFloatSafeWrite(Ini, Sec, 'ZoomY', AProfile.Position.ZoomY);
    IniFloatSafeWrite(Ini, Sec, 'RotateDeg', AProfile.Position.RotateDeg);
    IniFloatSafeWrite(Ini, Sec, 'CropL', AProfile.Position.CropL);
    IniFloatSafeWrite(Ini, Sec, 'CropT', AProfile.Position.CropT);
    IniFloatSafeWrite(Ini, Sec, 'CropR', AProfile.Position.CropR);
    IniFloatSafeWrite(Ini, Sec, 'CropB', AProfile.Position.CropB);
    Ini.WriteInteger(Sec, 'MirrorH', Ord(AProfile.Position.MirrorH));
    Ini.WriteInteger(Sec, 'Sharpen', Ord(AProfile.Position.Sharpen));

    Ini.WriteInteger(Sec, 'ChromaActive', Ord(AProfile.Keying.ChromaActive));
    Ini.WriteInteger(Sec, 'ChromaColor', Integer(AProfile.Keying.ChromaColor));
    Ini.WriteInteger(Sec, 'ChromaTolerance', AProfile.Keying.ChromaTolerance);
    Ini.WriteInteger(Sec, 'ChromaSpill', AProfile.Keying.ChromaSpill);
    Ini.WriteInteger(Sec, 'LumaKeyActive', Ord(AProfile.Keying.LumaKeyActive));
    Ini.WriteInteger(Sec, 'LumaMin', AProfile.Keying.LumaMin);
    Ini.WriteInteger(Sec, 'LumaMax', AProfile.Keying.LumaMax);

    Ini.WriteString(Sec, 'TriggerOnIn', AProfile.Trigger.OnTransitionIn);
    Ini.WriteString(Sec, 'TriggerOnOut', AProfile.Trigger.OnTransitionOut);
    Ini.WriteString(Sec, 'TriggerOnEnd', AProfile.Trigger.OnCompletion);
    Ini.WriteInteger(Sec, 'TriggerDelayMs', AProfile.Trigger.DelayMs);
    Ini.WriteInteger(Sec, 'TriggerTargetId', AProfile.Trigger.TargetInputId);

    Ini.WriteInteger(Sec, 'WebWidth', AProfile.Browser.Width);
    Ini.WriteInteger(Sec, 'WebHeight', AProfile.Browser.Height);
    Ini.WriteInteger(Sec, 'WebZoomPct', EnsureRange(AProfile.Browser.ZoomPct, 25, 300));
    Ini.WriteInteger(Sec, 'WebMouseEnabled', Ord(AProfile.Browser.MouseEnabled));
    Ini.WriteInteger(Sec, 'WebKeyboardEnabled', Ord(AProfile.Browser.KeyboardEnabled));
    Ini.WriteInteger(Sec, 'WebAudioEnabled', Ord(AProfile.Browser.AudioEnabled));
    Ini.WriteInteger(Sec, 'WebTransparentBg', Ord(AProfile.Browser.TransparentBg));
    Ini.WriteString(Sec, 'WebCustomCSS', EncodeCssIniValue(AProfile.Browser.CustomCSS));
    Ini.WriteInteger(Sec, 'WebAutoReloadSec', Max(0, AProfile.Browser.AutoReloadSec));

    Ini.WriteInteger(Sec, 'NoiseGateEnabled', Ord(AProfile.NoiseGateEnabled));
    IniFloatSafeWrite(Ini, Sec, 'NoiseGateDb', AProfile.NoiseGateDb);
    Ini.WriteInteger(Sec, 'CompEnabled', Ord(AProfile.CompressorEnabled));
    IniFloatSafeWrite(Ini, Sec, 'CompRatio', AProfile.CompressorRatio);
    Ini.WriteInteger(Sec, 'AudioDelayMs', AProfile.AudioDelayMs);
    IniFloatSafeWrite(Ini, Sec, 'EqLowDb', AProfile.EqLowDb);
    IniFloatSafeWrite(Ini, Sec, 'EqMidDb', AProfile.EqMidDb);
    IniFloatSafeWrite(Ini, Sec, 'EqHighDb', AProfile.EqHighDb);
  finally
    Ini.Free;
    InvalidarCacheInputPro;
  end;
end;

function BusMaskToText(ABusMask: Integer): string;
begin
  Result := '';
  if (ABusMask and VMIX_BUS_BIT_MASTER) <> 0 then Result := Result + 'M';
  if (ABusMask and VMIX_BUS_BIT_A) <> 0 then Result := Result + 'A';
  if (ABusMask and VMIX_BUS_BIT_B) <> 0 then Result := Result + 'B';
  if (ABusMask and VMIX_BUS_BIT_C) <> 0 then Result := Result + 'C';
  if (ABusMask and VMIX_BUS_BIT_D) <> 0 then Result := Result + 'D';
  if Result = '' then Result := 'M';
end;

function ParseBusMaskText(const AStr: string): Integer;
var
  S: string;
begin
  S := UpperCase(Trim(AStr));
  Result := 0;
  if Pos('M', S) > 0 then Result := Result or VMIX_BUS_BIT_MASTER;
  if Pos('A', S) > 0 then Result := Result or VMIX_BUS_BIT_A;
  if Pos('B', S) > 0 then Result := Result or VMIX_BUS_BIT_B;
  if Pos('C', S) > 0 then Result := Result or VMIX_BUS_BIT_C;
  if Pos('D', S) > 0 then Result := Result or VMIX_BUS_BIT_D;
  if Result = 0 then Result := VMIX_BUS_BIT_MASTER;
end;

initialization
  InitializeCriticalSection(G_ProfCacheCS);
  G_ProfCacheCSOk := True;

finalization
  G_ProfCacheCSOk := False;
  SetLength(G_ProfCacheItems, 0);
  DeleteCriticalSection(G_ProfCacheCS);

end.
