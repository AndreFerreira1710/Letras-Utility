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
    function LinearParaDb(const ALinear: Double): Double;
    function DbParaLinear(const ADb: Double): Double;

    function GetBus(ABus: TVMixAudioBusId): TAudioBusState;
    procedure SetBusGainDb(ABus: TVMixAudioBusId; const ADb: Double);
    procedure SetBusMute(ABus: TVMixAudioBusId; AMuted: Boolean);
    procedure SetBusSolo(ABus: TVMixAudioBusId; ASolo: Boolean);
    procedure SetDucking(const AEnabled: Boolean; const AThresholdDb, AReductionDb: Double);

    procedure CarregarBusesDoBanco;
    procedure SalvarBusNoBanco(ABus: TVMixAudioBusId);

    property Initialized: Boolean read FInitialized;
    property RenderEndpointName: string read FRenderEndpointName;
    property CaptureEndpointName: string read FCaptureEndpointName;
  end;

function AudioMixerEngine: TVMixAudioEngine;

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
  CoInitialize(nil);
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
  InitBusDefaults;
end;

destructor TVMixAudioEngine.Destroy;
begin
  FMeterCapture := nil;
  FMeterRender := nil;
  FCaptureDevice := nil;
  FRenderDevice := nil;
  FEnumerator := nil;
  CoUninitialize;
  inherited Destroy;
end;

procedure TVMixAudioEngine.InitBusDefaults;
begin
  FBuses[busMaster].BusId := busMaster;
  FBuses[busMaster].Name := 'Master';
  FBuses[busMaster].GainDb := 0.0;
  FBuses[busMaster].PeakL := 0.0;
  FBuses[busMaster].PeakR := 0.0;
  FBuses[busMaster].Muted := False;
  FBuses[busMaster].Solo := False;
  FBuses[busMaster].DuckingActive := False;
  FBuses[busMaster].DuckingThresholdDb := -28.0;
  FBuses[busMaster].DuckingReductionDb := -10.0;

  FBuses[busA].BusId := busA;
  FBuses[busA].Name := 'Bus A (Stream)';
  FBuses[busA].GainDb := 0.0;
  FBuses[busA].PeakL := 0.0;
  FBuses[busA].PeakR := 0.0;
  FBuses[busA].Muted := False;
  FBuses[busA].Solo := False;
  FBuses[busA].DuckingActive := False;
  FBuses[busA].DuckingThresholdDb := -28.0;
  FBuses[busA].DuckingReductionDb := -10.0;

  FBuses[busB].BusId := busB;
  FBuses[busB].Name := 'Bus B (Retorno)';
  FBuses[busB].GainDb := 0.0;
  FBuses[busB].PeakL := 0.0;
  FBuses[busB].PeakR := 0.0;
  FBuses[busB].Muted := False;
  FBuses[busB].Solo := False;
  FBuses[busB].DuckingActive := False;
  FBuses[busB].DuckingThresholdDb := -28.0;
  FBuses[busB].DuckingReductionDb := -10.0;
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
  Decay, MasterMul, BusAMul, BusBMul, MicDb, TargetDuck: Double;
  MediaGainLin, MicMax: Double;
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

  HasSolo := FBuses[busMaster].Solo or FBuses[busA].Solo or FBuses[busB].Solo;

  MediaGainLin := EnsureRange(AVolumeSlider0_100 / 100.0, 0.0, 1.2) * DbParaLinear(FCurrentMediaGainDb);
  if AMidiaMuted then
    MediaGainLin := 0.0;
  if FCurrentMediaAfv and (not AReproduzindoMedia) then
    MediaGainLin := 0.0;

  MasterMul := DbParaLinear(FBuses[busMaster].GainDb);
  if FBuses[busMaster].Muted or (HasSolo and (not FBuses[busMaster].Solo)) then
    MasterMul := 0.0;

  BusAMul := DbParaLinear(FBuses[busA].GainDb);
  if FBuses[busA].Muted or (HasSolo and (not FBuses[busA].Solo)) then
    BusAMul := 0.0;

  BusBMul := DbParaLinear(FBuses[busB].GainDb);
  if FBuses[busB].Muted or (HasSolo and (not FBuses[busB].Solo)) then
    BusBMul := 0.0;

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

  Result.MasterPeakL   := FBuses[busMaster].PeakL;
  Result.MasterPeakR   := FBuses[busMaster].PeakR;
  Result.MicPeakL      := FSmoothMicL;
  Result.MicPeakR      := FSmoothMicR;
  Result.BusAPeakL     := FBuses[busA].PeakL;
  Result.BusAPeakR     := FBuses[busA].PeakR;
  Result.BusBPeakL     := FBuses[busB].PeakL;
  Result.BusBPeakR     := FBuses[busB].PeakR;
  Result.MasterGainDb  := FBuses[busMaster].GainDb;
  Result.BusAGainDb    := FBuses[busA].GainDb;
  Result.BusBGainDb    := FBuses[busB].GainDb;
  Result.MasterMuted   := FBuses[busMaster].Muted;
  Result.BusAMuted     := FBuses[busA].Muted;
  Result.BusBMuted     := FBuses[busB].Muted;
  Result.DuckingActive := FBuses[busMaster].DuckingActive;
  Result.WasapiReady   := FInitialized;
  Result.DeviceName    := FRenderEndpointName;
end;

function TVMixAudioEngine.ObterFatorReducaoDucking: Double;
begin
  Result := EnsureRange(FDuckingCurrentFactor, 0.15, 1.0);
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
  Cod: string;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  case ABus of
    busA: Cod := 'A';
    busB: Cod := 'B';
  else
    Cod := 'M';
  end;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'UPDATE AUDIO_BUSES SET GANHO_DB = :G, MUDO = :M, SOLO = :S, ' +
      '       DUCKING_ATIVO = :DA, DUCKING_THRESHOLD_DB = :DT, DUCKING_REDUCAO_DB = :DR ' +
      'WHERE CODIGO = :COD';
    qr.ParamByName('G').AsFloat := FBuses[ABus].GainDb;
    if FBuses[ABus].Muted then qr.ParamByName('M').AsString := 'S' else qr.ParamByName('M').AsString := 'N';
    if FBuses[ABus].Solo then qr.ParamByName('S').AsString := 'S' else qr.ParamByName('S').AsString := 'N';
    if G_VMixCfg.DuckingEnabled then qr.ParamByName('DA').AsString := 'S' else qr.ParamByName('DA').AsString := 'N';
    qr.ParamByName('DT').AsFloat := FBuses[ABus].DuckingThresholdDb;
    qr.ParamByName('DR').AsFloat := FBuses[ABus].DuckingReductionDb;
    qr.ParamByName('COD').AsString := Cod;
    try
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
    except
    end;
  finally
    qr.Free;
  end;
end;

initialization

finalization
  FreeAndNil(G_AudioMixerEngine);

end.
