unit uVMixContracts;

interface

uses
  Windows, SysUtils, Classes, Graphics;

const
  VMIX_BUS_BIT_MASTER = 1;
  VMIX_BUS_BIT_A      = 2;
  VMIX_BUS_BIT_B      = 4;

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
    vistTitleGt
  );

  TVMixTransitionStyle = (
    vtsFade,
    vtsWipeH,
    vtsWipeV,
    vtsCut,
    vtsSlideH,
    vtsZoom,
    vtsStinger
  );

  TVMixAudioBusId = (busMaster, busA, busB);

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
    MasterGainDb: Double;
    BusAGainDb: Double;
    BusBGainDb: Double;
    MasterMuted: Boolean;
    BusAMuted: Boolean;
    BusBMuted: Boolean;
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
    RecordFolder: string;
    RecordFormat: string;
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

implementation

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
  else
    Result := vistVideo;
end;

function VMixTransitionStyleToStr(const AStyle: TVMixTransitionStyle): string;
begin
  case AStyle of
    vtsFade:    Result := 'Fade';
    vtsWipeH:   Result := 'WipeH';
    vtsWipeV:   Result := 'WipeV';
    vtsCut:     Result := 'Cut';
    vtsSlideH:  Result := 'SlideH';
    vtsZoom:    Result := 'Zoom';
    vtsStinger: Result := 'Stinger';
  else
    Result := 'Fade';
  end;
end;

function StrToVMixTransitionStyle(const AStr: string): TVMixTransitionStyle;
var
  S: string;
begin
  S := UpperCase(Trim(AStr));
  if (S = 'WIPEH') or (S = 'WIPE H') then
    Result := vtsWipeH
  else if (S = 'WIPEV') or (S = 'WIPE V') then
    Result := vtsWipeV
  else if (S = 'CUT') or (S = 'CORTE') then
    Result := vtsCut
  else if (S = 'SLIDEH') or (S = 'SLIDE') then
    Result := vtsSlideH
  else if (S = 'ZOOM') then
    Result := vtsZoom
  else if (S = 'STINGER') then
    Result := vtsStinger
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

end.
