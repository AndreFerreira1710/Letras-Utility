unit uAudioMixer;

interface

uses
  Windows, SysUtils, Classes, ActiveX, Math,
  uVMixContracts;

const
  CLSCTX_ALL = $17;
  EDataFlow_Render  = 0;
  EDataFlow_Capture = 1;
  ERole_Console     = 0;
  ERole_Multimedia  = 1;
  DEVICE_STATE_ACTIVE = $00000001;
  STGM_READ         = 0;

  CLSID_MMDeviceEnumerator: TGUID   = '{BCDE0395-E52F-467C-8E3D-C4579291692E}';
  IID_IMMDeviceEnumerator: TGUID    = '{A95664D2-9614-4F35-A746-DE8DB63617E6}';
  IID_IMMDeviceCollection: TGUID    = '{0BD7A1BE-7A1A-44DB-8397-CC5392387B5E}';
  IID_IMMDevice: TGUID              = '{D666063F-1587-4E43-81F1-B948E807363F}';
  IID_IPropertyStore: TGUID         = '{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}';
  IID_IAudioMeterInformation: TGUID = '{C02216F6-8C67-4B5B-9D00-D008E73E0064}';
  IID_IAudioEndpointVolume: TGUID   = '{5CDF2C82-841E-4546-9722-0CF74078229A}';

type
  TPropertyKey = packed record
    fmtid: TGUID;
    pid: DWORD;
  end;

  IPropertyStore = interface(IUnknown)
    ['{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}']
    function GetCount(out cProps: DWORD): HResult; stdcall;
    function GetAt(iProp: DWORD; out pkey: TPropertyKey): HResult; stdcall;
    function GetValue(const key: TPropertyKey; out pv: TPropVariant): HResult; stdcall;
  end;

  IMMDevice = interface(IUnknown)
    ['{D666063F-1587-4E43-81F1-B948E807363F}']
    function Activate(const iid: TGUID; dwClsCtx: DWORD; pActivationParams: Pointer;
      out ppInterface): HResult; stdcall;
    function OpenPropertyStore(stgmAccess: DWORD; out ppProperties: IPropertyStore): HResult; stdcall;
    function GetId(out ppstrId: PWideChar): HResult; stdcall;
    function GetState(out pdwState: DWORD): HResult; stdcall;
  end;

  IMMDeviceCollection = interface(IUnknown)
    ['{0BD7A1BE-7A1A-44DB-8397-CC5392387B5E}']
    function GetCount(out pcDevices: UINT): HResult; stdcall;
    function Item(nDevice: UINT; out ppDevice: IMMDevice): HResult; stdcall;
  end;

  IMMDeviceEnumerator = interface(IUnknown)
    ['{A95664D2-9614-4F35-A746-DE8DB63617E6}']
    function EnumAudioEndpoints(dataFlow: DWORD; dwStateMask: DWORD;
      out ppDevices: IMMDeviceCollection): HResult; stdcall;
    function GetDefaultAudioEndpoint(dataFlow: DWORD; role: DWORD;
      out ppEndpoint: IMMDevice): HResult; stdcall;
    function GetDevice(pwstrId: PWideChar; out ppDevice: IMMDevice): HResult; stdcall;
    function RegisterEndpointNotificationCallback(pClient: Pointer): HResult; stdcall;
    function UnregisterEndpointNotificationCallback(pClient: Pointer): HResult; stdcall;
  end;

  IAudioMeterInformation = interface(IUnknown)
    ['{C02216F6-8C67-4B5B-9D00-D008E73E0064}']
    function GetPeakValue(out pfPeak: Single): HResult; stdcall;
    function GetMeteringChannelCount(out pnChannels: UINT): HResult; stdcall;
    function GetChannelsPeakValues(u32ChannelCount: UINT; afPeakValues: PSingle): HResult; stdcall;
    function QueryHardwareSupport(out pdwHardwareSupportMask: DWORD): HResult; stdcall;
  end;

  IAudioEndpointVolume = interface(IUnknown)
    ['{5CDF2C82-841E-4546-9722-0CF74078229A}']
    function RegisterControlChangeNotify(pNotify: Pointer): HResult; stdcall;
    function UnregisterControlChangeNotify(pNotify: Pointer): HResult; stdcall;
    function GetChannelCount(out pnChannelCount: UINT): HResult; stdcall;
    function SetMasterVolumeLevel(fLevelDB: Single; pguidEventContext: PGUID): HResult; stdcall;
    function SetMasterVolumeLevelScalar(fLevel: Single; pguidEventContext: PGUID): HResult; stdcall;
    function GetMasterVolumeLevel(out pfLevelDB: Single): HResult; stdcall;
    function GetMasterVolumeLevelScalar(out pfLevel: Single): HResult; stdcall;
  end;

  TWasapiDeviceItem = record
    DeviceId: string;
    FriendlyName: string;
    IsCapture: Boolean;
  end;
  TWasapiDeviceArray = array of TWasapiDeviceItem;

  TVMixAudioEngine = class
  private
    FComInitHR: HResult;
    FInitialized: Boolean;
    FEnumerator: IMMDeviceEnumerator;
    FRenderDevice: IMMDevice;
    FCaptureDevice: IMMDevice;
    FMeterRender: IAudioMeterInformation;
    FMeterCapture: IAudioMeterInformation;
    FRenderEndpointName: string;
    FCaptureEndpointName: string;
    FCaptureDeviceId: string;
    FBuses: array[TVMixAudioBusId] of TAudioBusState;
    FHeadphonesGainDb: Double;
    FHeadphonesMuted: Boolean;
    FHeadphonesPeakL: Double;
    FHeadphonesPeakR: Double;
    FSmoothMasterL: Double;
    FSmoothMasterR: Double;
    FSmoothMicL: Double;
    FSmoothMicR: Double;
    FDuckingHoldTicks: Integer;
    FDuckingCurrentFactor: Double;
    FCurrentMediaBusMask: Integer;
    FCurrentMediaAfv: Boolean;
    FCurrentMediaGainDb: Double;
    procedure InitBusDefaults;
    function ReadDeviceFriendlyName(ADev: IMMDevice): string;
    function ReadMeterStereo(AMeter: IAudioMeterInformation; out AL, AR: Double): Boolean;
    function ApplyDecay(const ANewVal, APrevVal, ADecay: Double): Double;
  public
    constructor Create;
    destructor Destroy; override;
    function Inicializar: Boolean;
    procedure ReconectarEndpoints;
    function ListarDispositivos(ACapture: Boolean; out AItens: TWasapiDeviceArray): Integer;
    procedure SelecionarMicrofone(const ADeviceId: string);
    procedure ConfigurarMidiaAtual(const ABusMask: Integer; const AAfv: Boolean; const AGainDb: Double);

    function AmostraVU(AVolumeSlider0_100: Integer; AReproduzindoMedia: Boolean;
      const AMidiaMuted: Boolean = False): TVMixAudioSnapshot;

    function ObterFatorReducaoDucking: Double;
    function CalcularFatorAudioEfetivo(AVolumeSlider0_100: Integer; const AGainDb: Double;
      AMuted: Boolean; ABusMask: Integer; AHasSoloBus: Boolean; const ANoiseGateEnabled: Boolean = False;
      const ANoiseGateDb: Double = -50.0; const ACompressorEnabled: Boolean = False;
      const ACompressorRatio: Double = 2.0): Double;
    function LinearParaDb(const ALinear: Double): Double;
    function DbParaLinear(const ADb: Double): Double;

    function GetBus(ABus: TVMixAudioBusId): TAudioBusState;
    procedure SetBusGainDb(ABus: TVMixAudioBusId; const ADb: Double);
    procedure SetBusMute(ABus: TVMixAudioBusId; AMuted: Boolean);
    procedure SetBusSolo(ABus: TVMixAudioBusId; ASolo: Boolean);
    procedure SetBusEq(ABus: TVMixAudioBusId; AEnabled: Boolean; const ALowDb, AMidDb, AHighDb: Double);
    procedure SetBusCompressor(ABus: TVMixAudioBusId; AEnabled: Boolean; const AThresholdDb, ARatio: Double);
    procedure SetHeadphonesGainDb(const ADb: Double);
    procedure SetHeadphonesMute(AMuted: Boolean);
    procedure SetDucking(const AEnabled: Boolean; const AThresholdDb, AReductionDb: Double);

    procedure CarregarBusesDoBanco;
    procedure SalvarBusNoBanco(ABus: TVMixAudioBusId);

    property Initialized: Boolean read FInitialized;
    property RenderEndpointName: string read FRenderEndpointName;
    property CaptureEndpointName: string read FCaptureEndpointName;
    property HeadphonesGainDb: Double read FHeadphonesGainDb;
    property HeadphonesMuted: Boolean read FHeadphonesMuted;
  end;

function AudioMixerEngine: TVMixAudioEngine;
function AudioMixerEngineAtivo: Boolean;

implementation

uses
  IB_Components, IB_Access, udmDados;

const
  PKEY_Device_FriendlyName: TPropertyKey = (
    fmtid: '{A45C254E-DF1C-4EFD-8020-67D146A850E0}';
    pid: 14
  );

function PropVariantClear(var pvar: TPropVariant): HResult; stdcall; external 'ole32.dll';

var
  G_AudioMixerEngine: TVMixAudioEngine = nil;
  G_AudioMixerFinalized: Boolean = False;

function AudioMixerEngineAtivo: Boolean;
begin
  Result := (G_AudioMixerEngine <> nil) and (not G_AudioMixerFinalized);
end;

function AudioMixerEngine: TVMixAudioEngine;
begin
  if G_AudioMixerEngine = nil then
    G_AudioMixerEngine := TVMixAudioEngine.Create;
  Result := G_AudioMixerEngine;
end;

{ TVMixAudioEngine }

constructor TVMixAudioEngine.Create;
begin
  inherited Create;
  FComInitHR := CoInitialize(nil);
  FInitialized := False;
  FSmoothMasterL := 0.0;
  FSmoothMasterR := 0.0;
  FSmoothMicL := 0.0;
  FSmoothMicR := 0.0;
  FDuckingHoldTicks := 0;
  FDuckingCurrentFactor := 1.0;
  FCurrentMediaBusMask := VMIX_BUS_BIT_MASTER or VMIX_BUS_BIT_A;
  FCurrentMediaAfv := True;
  FCurrentMediaGainDb := 0.0;
  FHeadphonesGainDb := 0.0;
  FHeadphonesMuted := False;
  FHeadphonesPeakL := 0.0;
  FHeadphonesPeakR := 0.0;
  InitBusDefaults;
end;

destructor TVMixAudioEngine.Destroy;
begin
  FMeterCapture := nil;
  FMeterRender := nil;
  FCaptureDevice := nil;
  FRenderDevice := nil;
  FEnumerator := nil;
  if (FComInitHR = S_OK) or (FComInitHR = S_FALSE) then
    CoUninitialize;
  inherited Destroy;
end;

procedure TVMixAudioEngine.InitBusDefaults;
var
  B: TVMixAudioBusId;
begin
  for B := Low(TVMixAudioBusId) to High(TVMixAudioBusId) do
  begin
    Finalize(FBuses[B]);
    FillChar(FBuses[B], SizeOf(FBuses[B]), 0);
    FBuses[B].BusId := B;
    FBuses[B].GainDb := 0.0;
    FBuses[B].DuckingThresholdDb := -28.0;
    FBuses[B].DuckingReductionDb := -10.0;
    FBuses[B].CompressorThresholdDb := -14.0;
    FBuses[B].CompressorRatio := 2.5;
  end;

  FBuses[busMaster].Name := 'Master';
  FBuses[busA].Name      := 'Bus A (Stream)';
  FBuses[busB].Name      := 'Bus B (Retorno)';
  if Trim(G_VMixCfg.BusCName) <> '' then
    FBuses[busC].Name := G_VMixCfg.BusCName
  else
    FBuses[busC].Name := 'Bus C (Gravacao)';
  if Trim(G_VMixCfg.BusDName) <> '' then
    FBuses[busD].Name := G_VMixCfg.BusDName
  else
    FBuses[busD].Name := 'Bus D (Auxiliar)';
end;

function TVMixAudioEngine.ReadDeviceFriendlyName(ADev: IMMDevice): string;
var
  Store: IPropertyStore;
  PV: TPropVariant;
begin
  Result := '';
  if ADev = nil then Exit;
  if Succeeded(ADev.OpenPropertyStore(STGM_READ, Store)) and (Store <> nil) then
  begin
    FillChar(PV, SizeOf(PV), 0);
    if Succeeded(Store.GetValue(PKEY_Device_FriendlyName, PV)) then
    begin
      if (PV.vt = VT_LPWSTR) and (PV.pwszVal <> nil) then
        Result := WideCharToString(PV.pwszVal);
      PropVariantClear(PV);
    end;
    Store := nil;
  end;
end;

function TVMixAudioEngine.Inicializar: Boolean;
begin
  Result := False;
  if FEnumerator = nil then
  begin
    if Failed(CoCreateInstance(CLSID_MMDeviceEnumerator, nil, CLSCTX_ALL,
      IID_IMMDeviceEnumerator, FEnumerator)) or (FEnumerator = nil) then
    begin
      FInitialized := False;
      Exit;
    end;
  end;

  ReconectarEndpoints;
  FInitialized := (FMeterRender <> nil) or (FMeterCapture <> nil);
  Result := FInitialized;
end;

procedure TVMixAudioEngine.ReconectarEndpoints;
var
  WideId: WideString;
begin
  FMeterRender := nil;
  FRenderDevice := nil;
  FRenderEndpointName := '';

  FMeterCapture := nil;
  FCaptureDevice := nil;
  FCaptureEndpointName := '';

  if FEnumerator = nil then Exit;

  try
    if Succeeded(FEnumerator.GetDefaultAudioEndpoint(EDataFlow_Render, ERole_Multimedia, FRenderDevice)) and
       (FRenderDevice <> nil) then
    begin
      FRenderEndpointName := ReadDeviceFriendlyName(FRenderDevice);
      FRenderDevice.Activate(IID_IAudioMeterInformation, CLSCTX_ALL, nil, FMeterRender);
    end;
  except
    FMeterRender := nil;
  end;

  try
    if Trim(FCaptureDeviceId) <> '' then
    begin
      WideId := FCaptureDeviceId;
      if Failed(FEnumerator.GetDevice(PWideChar(WideId), FCaptureDevice)) then
        FCaptureDevice := nil;
    end;

    if FCaptureDevice = nil then
      FEnumerator.GetDefaultAudioEndpoint(EDataFlow_Capture, ERole_Multimedia, FCaptureDevice);

    if FCaptureDevice <> nil then
    begin
      FCaptureEndpointName := ReadDeviceFriendlyName(FCaptureDevice);
      FCaptureDevice.Activate(IID_IAudioMeterInformation, CLSCTX_ALL, nil, FMeterCapture);
    end;
  except
    FMeterCapture := nil;
  end;
end;

function TVMixAudioEngine.ListarDispositivos(ACapture: Boolean; out AItens: TWasapiDeviceArray): Integer;
var
  Col: IMMDeviceCollection;
  Dev: IMMDevice;
  Count, I: UINT;
  Flow: DWORD;
  PWId: PWideChar;
begin
  SetLength(AItens, 0);
  Result := 0;
  if not Inicializar and (FEnumerator = nil) then Exit;

  if ACapture then
    Flow := EDataFlow_Capture
  else
    Flow := EDataFlow_Render;

  if Succeeded(FEnumerator.EnumAudioEndpoints(Flow, DEVICE_STATE_ACTIVE, Col)) and (Col <> nil) then
  begin
    if Succeeded(Col.GetCount(Count)) and (Count > 0) then
    begin
      SetLength(AItens, Count);
      for I := 0 to Count - 1 do
      begin
        Dev := nil;
        if Succeeded(Col.Item(I, Dev)) and (Dev <> nil) then
        begin
          PWId := nil;
          if Succeeded(Dev.GetId(PWId)) and (PWId <> nil) then
          begin
            AItens[Result].DeviceId := WideCharToString(PWId);
            CoTaskMemFree(PWId);
          end;
          AItens[Result].FriendlyName := ReadDeviceFriendlyName(Dev);
          if Trim(AItens[Result].FriendlyName) = '' then
            AItens[Result].FriendlyName := AItens[Result].DeviceId;
          AItens[Result].IsCapture := ACapture;
          Inc(Result);
          Dev := nil;
        end;
      end;
      SetLength(AItens, Result);
    end;
  end;
end;

procedure TVMixAudioEngine.SelecionarMicrofone(const ADeviceId: string);
begin
  FCaptureDeviceId := Trim(ADeviceId);
  G_VMixCfg.CaptureDeviceId := FCaptureDeviceId;
  ReconectarEndpoints;
end;

procedure TVMixAudioEngine.ConfigurarMidiaAtual(const ABusMask: Integer; const AAfv: Boolean; const AGainDb: Double);
begin
  FCurrentMediaBusMask := ABusMask;
  FCurrentMediaAfv := AAfv;
  FCurrentMediaGainDb := AGainDb;
end;

function TVMixAudioEngine.ReadMeterStereo(AMeter: IAudioMeterInformation; out AL, AR: Double): Boolean;
var
  ChCount: UINT;
  Peaks: array[0..7] of Single;
  SinglePeak: Single;
begin
  Result := False;
  AL := 0.0;
  AR := 0.0;
  if AMeter = nil then Exit;

  try
    ChCount := 0;
    if Succeeded(AMeter.GetMeteringChannelCount(ChCount)) and (ChCount >= 2) then
    begin
      if ChCount > 8 then ChCount := 8;
      FillChar(Peaks, SizeOf(Peaks), 0);
      if Succeeded(AMeter.GetChannelsPeakValues(ChCount, @Peaks[0])) then
      begin
        AL := EnsureRange(Peaks[0], 0.0, 1.0);
        AR := EnsureRange(Peaks[1], 0.0, 1.0);
        Result := True;
        Exit;
      end;
    end;

    SinglePeak := 0.0;
    if Succeeded(AMeter.GetPeakValue(SinglePeak)) then
    begin
      AL := EnsureRange(SinglePeak, 0.0, 1.0);
      AR := AL;
      Result := True;
    end;
  except
    Result := False;
  end;
end;

function TVMixAudioEngine.ApplyDecay(const ANewVal, APrevVal, ADecay: Double): Double;
var
  D: Double;
begin
  D := EnsureRange(ADecay, 0.20, 0.96);
  if ANewVal >= APrevVal then
    Result := ANewVal
  else
    Result := APrevVal * D;
  if Result < 0.002 then
    Result := 0.0;
end;

function TVMixAudioEngine.LinearParaDb(const ALinear: Double): Double;
begin
  if ALinear <= 0.00001 then
    Result := -96.0
  else
    Result := 20.0 * Log10(ALinear);
end;

function TVMixAudioEngine.DbParaLinear(const ADb: Double): Double;
begin
  if ADb <= -90.0 then
    Result := 0.0
  else
    Result := Power(10.0, ADb / 20.0);
end;

function TVMixAudioEngine.AmostraVU(AVolumeSlider0_100: Integer; AReproduzindoMedia: Boolean;
  const AMidiaMuted: Boolean): TVMixAudioSnapshot;
var
  RawMasterL, RawMasterR: Double;
  RawMicL, RawMicR: Double;
  Decay, MasterMul, BusAMul, BusBMul, BusCMul, BusDMul, MicDb, TargetDuck: Double;
  MediaGainLin, MicMax, HpMul, HpRawL, HpRawR: Double;
  HasSolo: Boolean;
begin
  if not FInitialized then
    Inicializar;

  Decay := G_VMixCfg.VuDecayFactor;
  if (Decay < 0.2) or (Decay > 0.96) then
    Decay := 0.82;

  RawMasterL := 0.0;
  RawMasterR := 0.0;
  RawMicL := 0.0;
  RawMicR := 0.0;

  ReadMeterStereo(FMeterRender, RawMasterL, RawMasterR);
  ReadMeterStereo(FMeterCapture, RawMicL, RawMicR);

  FSmoothMasterL := ApplyDecay(RawMasterL, FSmoothMasterL, Decay);
  FSmoothMasterR := ApplyDecay(RawMasterR, FSmoothMasterR, Decay);
  FSmoothMicL    := ApplyDecay(RawMicL, FSmoothMicL, Decay);
  FSmoothMicR    := ApplyDecay(RawMicR, FSmoothMicR, Decay);

  // Calculo de Ducking automatico pelo nivel do microfone
  MicMax := Max(FSmoothMicL, FSmoothMicR);
  MicDb := LinearParaDb(MicMax);
  if G_VMixCfg.DuckingEnabled and (FMeterCapture <> nil) then
  begin
    if MicDb >= FBuses[busMaster].DuckingThresholdDb then
      FDuckingHoldTicks := 12; // ~0.6s hold em timer de 50ms

    if FDuckingHoldTicks > 0 then
    begin
      Dec(FDuckingHoldTicks);
      TargetDuck := DbParaLinear(FBuses[busMaster].DuckingReductionDb);
      FBuses[busMaster].DuckingActive := True;
    end
    else
    begin
      TargetDuck := 1.0;
      FBuses[busMaster].DuckingActive := False;
    end;
  end
  else
  begin
    TargetDuck := 1.0;
    FBuses[busMaster].DuckingActive := False;
    FDuckingHoldTicks := 0;
  end;
  FDuckingCurrentFactor := FDuckingCurrentFactor * 0.72 + TargetDuck * 0.28;

  HasSolo := FBuses[busMaster].Solo or FBuses[busA].Solo or FBuses[busB].Solo or
             FBuses[busC].Solo or FBuses[busD].Solo;

  MediaGainLin := EnsureRange(AVolumeSlider0_100 / 100.0, 0.0, 1.2) * DbParaLinear(FCurrentMediaGainDb);
  if AMidiaMuted then
    MediaGainLin := 0.0;
  if FCurrentMediaAfv and (not AReproduzindoMedia) then
    MediaGainLin := 0.0;

  MasterMul := DbParaLinear(FBuses[busMaster].GainDb);
  if FBuses[busMaster].Muted or ((not G_VMixCfg.SoloPflMode) and HasSolo and (not FBuses[busMaster].Solo)) then
    MasterMul := 0.0;

  BusAMul := DbParaLinear(FBuses[busA].GainDb);
  if FBuses[busA].Muted or ((not G_VMixCfg.SoloPflMode) and HasSolo and (not FBuses[busA].Solo)) then
    BusAMul := 0.0;

  BusBMul := DbParaLinear(FBuses[busB].GainDb);
  if FBuses[busB].Muted or ((not G_VMixCfg.SoloPflMode) and HasSolo and (not FBuses[busB].Solo)) then
    BusBMul := 0.0;

  BusCMul := DbParaLinear(FBuses[busC].GainDb);
  if FBuses[busC].Muted or ((not G_VMixCfg.SoloPflMode) and HasSolo and (not FBuses[busC].Solo)) then
    BusCMul := 0.0;

  BusDMul := DbParaLinear(FBuses[busD].GainDb);
  if FBuses[busD].Muted or ((not G_VMixCfg.SoloPflMode) and HasSolo and (not FBuses[busD].Solo)) then
    BusDMul := 0.0;

  // Se nao ha signal do WASAPI durante silencio, medidor real fica em zero (zero fake Random!)
  FBuses[busMaster].PeakL := EnsureRange(FSmoothMasterL * MasterMul, 0.0, 1.0);
  FBuses[busMaster].PeakR := EnsureRange(FSmoothMasterR * MasterMul, 0.0, 1.0);

  if (FCurrentMediaBusMask and VMIX_BUS_BIT_A) <> 0 then
  begin
    FBuses[busA].PeakL := EnsureRange((FSmoothMasterL * MediaGainLin + FSmoothMicL * 0.7) * BusAMul, 0.0, 1.0);
    FBuses[busA].PeakR := EnsureRange((FSmoothMasterR * MediaGainLin + FSmoothMicR * 0.7) * BusAMul, 0.0, 1.0);
  end
  else
  begin
    FBuses[busA].PeakL := EnsureRange(FSmoothMicL * BusAMul, 0.0, 1.0);
    FBuses[busA].PeakR := EnsureRange(FSmoothMicR * BusAMul, 0.0, 1.0);
  end;

  if (FCurrentMediaBusMask and VMIX_BUS_BIT_B) <> 0 then
  begin
    FBuses[busB].PeakL := EnsureRange(FSmoothMasterL * MediaGainLin * BusBMul, 0.0, 1.0);
    FBuses[busB].PeakR := EnsureRange(FSmoothMasterR * MediaGainLin * BusBMul, 0.0, 1.0);
  end
  else
  begin
    FBuses[busB].PeakL := 0.0;
    FBuses[busB].PeakR := 0.0;
  end;

  if (FCurrentMediaBusMask and VMIX_BUS_BIT_C) <> 0 then
  begin
    FBuses[busC].PeakL := EnsureRange(FSmoothMasterL * MediaGainLin * BusCMul, 0.0, 1.0);
    FBuses[busC].PeakR := EnsureRange(FSmoothMasterR * MediaGainLin * BusCMul, 0.0, 1.0);
  end
  else
  begin
    FBuses[busC].PeakL := 0.0;
    FBuses[busC].PeakR := 0.0;
  end;

  if (FCurrentMediaBusMask and VMIX_BUS_BIT_D) <> 0 then
  begin
    FBuses[busD].PeakL := EnsureRange(FSmoothMasterL * MediaGainLin * BusDMul, 0.0, 1.0);
    FBuses[busD].PeakR := EnsureRange(FSmoothMasterR * MediaGainLin * BusDMul, 0.0, 1.0);
  end
  else
  begin
    FBuses[busD].PeakL := 0.0;
    FBuses[busD].PeakR := 0.0;
  end;

  if FHeadphonesMuted then
  begin
    FHeadphonesPeakL := 0.0;
    FHeadphonesPeakR := 0.0;
  end
  else
  begin
    HpMul := DbParaLinear(FHeadphonesGainDb);
    if HasSolo then
    begin
      HpRawL := 0.0;
      HpRawR := 0.0;
      if FBuses[busMaster].Solo then begin HpRawL := Max(HpRawL, FSmoothMasterL); HpRawR := Max(HpRawR, FSmoothMasterR); end;
      if FBuses[busA].Solo then begin HpRawL := Max(HpRawL, FBuses[busA].PeakL); HpRawR := Max(HpRawR, FBuses[busA].PeakR); end;
      if FBuses[busB].Solo then begin HpRawL := Max(HpRawL, FBuses[busB].PeakL); HpRawR := Max(HpRawR, FBuses[busB].PeakR); end;
      if FBuses[busC].Solo then begin HpRawL := Max(HpRawL, FBuses[busC].PeakL); HpRawR := Max(HpRawR, FBuses[busC].PeakR); end;
      if FBuses[busD].Solo then begin HpRawL := Max(HpRawL, FBuses[busD].PeakL); HpRawR := Max(HpRawR, FBuses[busD].PeakR); end;
      FHeadphonesPeakL := EnsureRange(HpRawL * HpMul, 0.0, 1.0);
      FHeadphonesPeakR := EnsureRange(HpRawR * HpMul, 0.0, 1.0);
    end
    else
    begin
      FHeadphonesPeakL := EnsureRange(FBuses[busMaster].PeakL * HpMul, 0.0, 1.0);
      FHeadphonesPeakR := EnsureRange(FBuses[busMaster].PeakR * HpMul, 0.0, 1.0);
    end;
  end;

  Result.MasterPeakL      := FBuses[busMaster].PeakL;
  Result.MasterPeakR      := FBuses[busMaster].PeakR;
  Result.MicPeakL         := FSmoothMicL;
  Result.MicPeakR         := FSmoothMicR;
  Result.BusAPeakL        := FBuses[busA].PeakL;
  Result.BusAPeakR        := FBuses[busA].PeakR;
  Result.BusBPeakL        := FBuses[busB].PeakL;
  Result.BusBPeakR        := FBuses[busB].PeakR;
  Result.BusCPeakL        := FBuses[busC].PeakL;
  Result.BusCPeakR        := FBuses[busC].PeakR;
  Result.BusDPeakL        := FBuses[busD].PeakL;
  Result.BusDPeakR        := FBuses[busD].PeakR;
  Result.HeadphonesPeakL  := FHeadphonesPeakL;
  Result.HeadphonesPeakR  := FHeadphonesPeakR;
  Result.MasterGainDb     := FBuses[busMaster].GainDb;
  Result.BusAGainDb       := FBuses[busA].GainDb;
  Result.BusBGainDb       := FBuses[busB].GainDb;
  Result.BusCGainDb       := FBuses[busC].GainDb;
  Result.BusDGainDb       := FBuses[busD].GainDb;
  Result.HeadphonesGainDb := FHeadphonesGainDb;
  Result.MasterMuted      := FBuses[busMaster].Muted;
  Result.BusAMuted        := FBuses[busA].Muted;
  Result.BusBMuted        := FBuses[busB].Muted;
  Result.BusCMuted        := FBuses[busC].Muted;
  Result.BusDMuted        := FBuses[busD].Muted;
  Result.HeadphonesMuted  := FHeadphonesMuted;
  Result.SoloActive       := HasSolo;
  Result.SoloPflMode      := G_VMixCfg.SoloPflMode;
  Result.DuckingActive    := FBuses[busMaster].DuckingActive;
  Result.WasapiReady      := FInitialized;
  Result.DeviceName       := FRenderEndpointName;
end;

function TVMixAudioEngine.ObterFatorReducaoDucking: Double;
begin
  Result := EnsureRange(FDuckingCurrentFactor, 0.15, 1.0);
end;

function TVMixAudioEngine.CalcularFatorAudioEfetivo(AVolumeSlider0_100: Integer; const AGainDb: Double;
  AMuted: Boolean; ABusMask: Integer; AHasSoloBus: Boolean; const ANoiseGateEnabled: Boolean;
  const ANoiseGateDb: Double; const ACompressorEnabled: Boolean; const ACompressorRatio: Double): Double;
var
  BaseLin, BusMul, CompScale: Double;
  RoutedSolo: Boolean;
begin
  Result := 0.0;
  if AMuted then Exit;
  if (ABusMask and (VMIX_BUS_BIT_MASTER or VMIX_BUS_BIT_A or VMIX_BUS_BIT_B or
                    VMIX_BUS_BIT_C or VMIX_BUS_BIT_D)) = 0 then
    Exit;

  BaseLin := EnsureRange(AVolumeSlider0_100 / 100.0, 0.0, 1.5) * DbParaLinear(AGainDb);
  RoutedSolo :=
    (((ABusMask and VMIX_BUS_BIT_MASTER) <> 0) and FBuses[busMaster].Solo) or
    (((ABusMask and VMIX_BUS_BIT_A) <> 0) and FBuses[busA].Solo) or
    (((ABusMask and VMIX_BUS_BIT_B) <> 0) and FBuses[busB].Solo) or
    (((ABusMask and VMIX_BUS_BIT_C) <> 0) and FBuses[busC].Solo) or
    (((ABusMask and VMIX_BUS_BIT_D) <> 0) and FBuses[busD].Solo);

  if (ABusMask and VMIX_BUS_BIT_MASTER) <> 0 then
  begin
    if FBuses[busMaster].Muted or ((not G_VMixCfg.SoloPflMode) and AHasSoloBus and (not RoutedSolo)) then
      BusMul := 0.0
    else
      BusMul := DbParaLinear(FBuses[busMaster].GainDb);
  end
  else
  begin
    if ((not G_VMixCfg.SoloPflMode) and AHasSoloBus and (not RoutedSolo)) then
      BusMul := 0.0
    else
      BusMul := 1.0;
  end;

  if ANoiseGateEnabled and (LinearParaDb(Max(0.0001, BaseLin)) < ANoiseGateDb) then
    BaseLin := BaseLin * 0.15;

  if ACompressorEnabled and (ACompressorRatio > 1.0) and (BaseLin > 0.75) then
  begin
    CompScale := 0.75 + ((BaseLin - 0.75) / EnsureRange(ACompressorRatio, 1.0, 20.0));
    BaseLin := CompScale;
  end;

  Result := EnsureRange(BaseLin * BusMul * ObterFatorReducaoDucking, 0.0, 1.5);
end;

function TVMixAudioEngine.GetBus(ABus: TVMixAudioBusId): TAudioBusState;
begin
  Result := FBuses[ABus];
end;

procedure TVMixAudioEngine.SetBusGainDb(ABus: TVMixAudioBusId; const ADb: Double);
begin
  FBuses[ABus].GainDb := EnsureRange(ADb, -48.0, 12.0);
end;

procedure TVMixAudioEngine.SetBusMute(ABus: TVMixAudioBusId; AMuted: Boolean);
begin
  FBuses[ABus].Muted := AMuted;
end;

procedure TVMixAudioEngine.SetBusSolo(ABus: TVMixAudioBusId; ASolo: Boolean);
begin
  FBuses[ABus].Solo := ASolo;
end;

procedure TVMixAudioEngine.SetBusEq(ABus: TVMixAudioBusId; AEnabled: Boolean;
  const ALowDb, AMidDb, AHighDb: Double);
begin
  FBuses[ABus].EqEnabled := AEnabled;
  FBuses[ABus].EqLowDb   := EnsureRange(ALowDb, -18.0, 18.0);
  FBuses[ABus].EqMidDb   := EnsureRange(AMidDb, -18.0, 18.0);
  FBuses[ABus].EqHighDb  := EnsureRange(AHighDb, -18.0, 18.0);
end;

procedure TVMixAudioEngine.SetBusCompressor(ABus: TVMixAudioBusId; AEnabled: Boolean;
  const AThresholdDb, ARatio: Double);
begin
  FBuses[ABus].CompressorEnabled     := AEnabled;
  FBuses[ABus].CompressorThresholdDb := EnsureRange(AThresholdDb, -48.0, 0.0);
  FBuses[ABus].CompressorRatio       := EnsureRange(ARatio, 1.0, 20.0);
end;

procedure TVMixAudioEngine.SetHeadphonesGainDb(const ADb: Double);
begin
  FHeadphonesGainDb := EnsureRange(ADb, -48.0, 12.0);
end;

procedure TVMixAudioEngine.SetHeadphonesMute(AMuted: Boolean);
begin
  FHeadphonesMuted := AMuted;
end;

procedure TVMixAudioEngine.SetDucking(const AEnabled: Boolean; const AThresholdDb, AReductionDb: Double);
begin
  G_VMixCfg.DuckingEnabled := AEnabled;
  G_VMixCfg.DuckingThresholdDb := EnsureRange(AThresholdDb, -60.0, -3.0);
  G_VMixCfg.DuckingReductionDb := EnsureRange(AReductionDb, -36.0, 0.0);
  FBuses[busMaster].DuckingThresholdDb := G_VMixCfg.DuckingThresholdDb;
  FBuses[busMaster].DuckingReductionDb := G_VMixCfg.DuckingReductionDb;
end;

procedure TVMixAudioEngine.CarregarBusesDoBanco;
var
  qr: TIB_Query;
  Cod: string;
  Bus: TVMixAudioBusId;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, ' +
      '       DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB ' +
      'FROM AUDIO_BUSES';
    try
      qr.Open;
      while not qr.Eof do
      begin
        Cod := UpperCase(Trim(qr.FieldByName('CODIGO').AsString));
        if Cod = 'A' then Bus := busA
        else if Cod = 'B' then Bus := busB
        else if Cod = 'C' then Bus := busC
        else if Cod = 'D' then Bus := busD
        else Bus := busMaster;

        if Trim(qr.FieldByName('NOME').AsString) <> '' then
          FBuses[Bus].Name := qr.FieldByName('NOME').AsString;
        FBuses[Bus].GainDb := qr.FieldByName('GANHO_DB').AsFloat;
        FBuses[Bus].Muted  := UpperCase(Trim(qr.FieldByName('MUDO').AsString)) = 'S';
        FBuses[Bus].Solo   := UpperCase(Trim(qr.FieldByName('SOLO').AsString)) = 'S';
        FBuses[Bus].DuckingThresholdDb := qr.FieldByName('DUCKING_THRESHOLD_DB').AsFloat;
        FBuses[Bus].DuckingReductionDb := qr.FieldByName('DUCKING_REDUCAO_DB').AsFloat;
        if Bus = busMaster then
          G_VMixCfg.DuckingEnabled := UpperCase(Trim(qr.FieldByName('DUCKING_ATIVO').AsString)) = 'S';
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

procedure TVMixAudioEngine.SalvarBusNoBanco(ABus: TVMixAudioBusId);
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
  Cod, BusNome: string;
  Existe: Boolean;
  NovoId: Integer;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  case ABus of
    busA: Cod := 'A';
    busB: Cod := 'B';
    busC: Cod := 'C';
    busD: Cod := 'D';
  else
    Cod := 'M';
  end;

  BusNome := Trim(FBuses[ABus].Name);
  if BusNome = '' then
    BusNome := 'Bus ' + Cod;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      try
        qr.SQL.Text := 'SELECT ID_BUS FROM AUDIO_BUSES WHERE CODIGO = :COD';
        qr.ParamByName('COD').AsString := Cod;
        qr.Open;
        Existe := not qr.IsEmpty;
        qr.Close;

        if Existe then
        begin
          qr.SQL.Text :=
            'UPDATE AUDIO_BUSES SET NOME = :NM, GANHO_DB = :G, MUDO = :M, SOLO = :S, ' +
            '       DUCKING_ATIVO = :DA, DUCKING_THRESHOLD_DB = :DT, DUCKING_REDUCAO_DB = :DR ' +
            'WHERE CODIGO = :COD';
        end
        else
        begin
          qr.SQL.Text := 'SELECT COALESCE(MAX(ID_BUS), 0) + 1 AS NEXT_ID FROM AUDIO_BUSES';
          qr.Open;
          NovoId := qr.FieldByName('NEXT_ID').AsInteger;
          qr.Close;
          if NovoId <= 0 then NovoId := 1;
          qr.SQL.Text :=
            'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, ' +
            '       DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
            'VALUES (:IDB, :COD, :NM, :G, :M, :S, :DA, :DT, :DR)';
          qr.ParamByName('IDB').AsInteger := NovoId;
        end;

        qr.ParamByName('NM').AsString := Copy(BusNome, 1, 40);
        qr.ParamByName('G').AsFloat := FBuses[ABus].GainDb;
        if FBuses[ABus].Muted then qr.ParamByName('M').AsString := 'S' else qr.ParamByName('M').AsString := 'N';
        if FBuses[ABus].Solo then qr.ParamByName('S').AsString := 'S' else qr.ParamByName('S').AsString := 'N';
        if G_VMixCfg.DuckingEnabled then qr.ParamByName('DA').AsString := 'S' else qr.ParamByName('DA').AsString := 'N';
        qr.ParamByName('DT').AsFloat := FBuses[ABus].DuckingThresholdDb;
        qr.ParamByName('DR').AsFloat := FBuses[ABus].DuckingReductionDb;
        qr.ParamByName('COD').AsString := Cod;
        qr.ExecSQL;
        Trans.Commit;
      except
        if Trans.InTransaction then
          Trans.Rollback;
      end;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;
end;

initialization

finalization
  G_AudioMixerFinalized := True;
  FreeAndNil(G_AudioMixerEngine);

end.
