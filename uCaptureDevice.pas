unit uCaptureDevice;

interface

uses
  Windows, SysUtils, Classes, ActiveX, ComObj, Graphics, Forms,
  uVMixContracts;

const
  CLSID_SystemDeviceEnum: TGUID         = '{62BE5D10-60EB-11D0-BD3B-00A0C911CE86}';
  IID_ICreateDevEnum: TGUID             = '{29840822-5B84-11D0-BD3B-00A0C911CE86}';
  CLSID_VideoInputDeviceCategory: TGUID = '{860BB310-5D01-11D0-BD3B-00A0C911CE86}';
  CLSID_AudioInputDeviceCategory: TGUID = '{33D9A762-90C8-11D0-BD11-00A0C911CE86}';
  CLSID_CaptureGraphBuilder2: TGUID     = '{BF87B6E1-8C27-11D0-B3F0-00AA003761C5}';
  IID_ICaptureGraphBuilder2: TGUID      = '{93E5A4E0-2D50-11D2-ABFA-00A0C9C6E38D}';
  PIN_CATEGORY_PREVIEW: TGUID           = '{FB6C4282-0353-11D1-905F-0000C0CC16BA}';
  PIN_CATEGORY_CAPTURE: TGUID           = '{FB6C4281-0353-11D1-905F-0000C0CC16BA}';
  MEDIATYPE_Video: TGUID                = '{73646976-0000-0010-8000-00AA00389B71}';
  IID_IBaseFilter: TGUID                = '{56A86895-0AD4-11CE-B03A-0020AF0BA770}';

type
  ICreateDevEnum = interface(IUnknown)
    ['{29840822-5B84-11D0-BD3B-00A0C911CE86}']
    function CreateClassEnumerator(const clsidDeviceClass: TGUID;
      out ppEnumMoniker: IEnumMoniker; dwFlags: DWORD): HResult; stdcall;
  end;

  ICaptureGraphBuilder2 = interface(IUnknown)
    ['{93E5A4E0-2D50-11D2-ABFA-00A0C9C6E38D}']
    function SetFiltergraph(pfg: IUnknown): HResult; stdcall;
    function GetFiltergraph(out ppfg: IUnknown): HResult; stdcall;
    function SetOutputFileName(const pType: TGUID; lpstrFile: PWideChar;
      out ppf: IUnknown; out ppSink: IUnknown): HResult; stdcall;
    function FindInterface(pCategory, pType: PGUID; pf: IUnknown;
      const riid: TGUID; out ppint): HResult; stdcall;
    function RenderStream(pCategory, pType: PGUID; pSource: IUnknown;
      pfCompressor, pfRenderer: IUnknown): HResult; stdcall;
  end;

  TCaptureDeviceArray = array of TCaptureDeviceInfo;

function ListarCamerasDirectShow(out ADevices: TCaptureDeviceArray): Integer;
function ListarMicrofonesDirectShow(out ADevices: TCaptureDeviceArray): Integer;
function CriarFiltroCameraDirectShow(const ADeviceSpec: string; out AFilter: IUnknown): Boolean;
function ListarJanelasVisiveis(out AWindows: TCaptureDeviceArray; const AExcludeHwnd: HWND = 0): Integer;
function ListarMonitoresDisponiveis(out AMonitors: TCaptureDeviceArray): Integer;
function CapturarMonitorParaBitmap(AMonitorIndex: Integer; ABmp: TBitmap): Boolean;
function CapturarJanelaParaBitmap(ATargetHwnd: HWND; ABmp: TBitmap; const AUsePrintWindow: Boolean = True): Boolean;
function CapturarFonteTelaOuJanela(const ASpec: string; ABmp: TBitmap): Boolean;
function ResolverHwndJanela(const ASpec: string): HWND;

implementation

uses
  udmDados;

const
  PW_RENDERFULLCONTENT = 2;

type
  TPrintWindowProc = function(hwnd: HWND; hdcBlt: HDC; nFlags: UINT): BOOL; stdcall;

var
  G_PrintWindowResolved: Boolean = False;
  G_PrintWindow: TPrintWindowProc = nil;

function GarantirPrintWindow: Boolean;
var
  H: HMODULE;
begin
  if not G_PrintWindowResolved then
  begin
    G_PrintWindowResolved := True;
    H := GetModuleHandle('user32.dll');
    if H <> 0 then
      @G_PrintWindow := GetProcAddress(H, 'PrintWindow');
  end;
  Result := Assigned(G_PrintWindow);
end;

function ListarDispositivosDirectShowPorCategoria(const ACategory: TGUID;
  const APrefix: string; out ADevices: TCaptureDeviceArray): Integer;
var
  DevEnum: ICreateDevEnum;
  EnumMon: IEnumMoniker;
  Moniker: IMoniker;
  PropBag: IPropertyBag;
  BindCtx: IBindCtx;
  Fetched: Longint;
  VName, VPath: OleVariant;
  DispName: PWideChar;
  FN, DP: string;
begin
  SetLength(ADevices, 0);
  Result := 0;

  try
    if Failed(CoCreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC_SERVER,
      IID_ICreateDevEnum, DevEnum)) or (DevEnum = nil) then
      Exit;

    if DevEnum.CreateClassEnumerator(ACategory, EnumMon, 0) <> S_OK then
      Exit;

    if EnumMon = nil then Exit;

    while EnumMon.Next(1, Moniker, @Fetched) = S_OK do
    begin
      if Moniker <> nil then
      begin
        FN := '';
        DP := '';

        if Succeeded(Moniker.BindToStorage(nil, nil, IPropertyBag, PropBag)) and (PropBag <> nil) then
        begin
          VariantInit(VName);
          if Succeeded(PropBag.Read('FriendlyName', VName, nil)) then
            FN := Trim(string(VName));

          VariantInit(VPath);
          if Succeeded(PropBag.Read('DevicePath', VPath, nil)) then
            DP := Trim(string(VPath));
          PropBag := nil;
        end;

        if DP = '' then
        begin
          DispName := nil;
          if Succeeded(CreateBindCtx(0, BindCtx)) and (BindCtx <> nil) then
          begin
            if Succeeded(Moniker.GetDisplayName(BindCtx, nil, DispName)) and (DispName <> nil) then
            begin
              DP := WideCharToString(DispName);
              CoTaskMemFree(DispName);
            end;
            BindCtx := nil;
          end;
        end;

        if FN = '' then
          FN := Format('%s %d', [APrefix, Result + 1]);

        SetLength(ADevices, Result + 1);
        ADevices[Result].FriendlyName := FN;
        ADevices[Result].DevicePath := DP;
        ADevices[Result].IsWindow := False;
        ADevices[Result].WindowHwnd := 0;
        ADevices[Result].MonitorIndex := -1;
        Inc(Result);

        Moniker := nil;
      end;
    end;
  except
    // Hardware de captura pode estar bloqueado por outro processo
  end;
end;

function ListarCamerasDirectShow(out ADevices: TCaptureDeviceArray): Integer;
begin
  Result := ListarDispositivosDirectShowPorCategoria(CLSID_VideoInputDeviceCategory, 'Camera', ADevices);
end;

function ListarMicrofonesDirectShow(out ADevices: TCaptureDeviceArray): Integer;
begin
  Result := ListarDispositivosDirectShowPorCategoria(CLSID_AudioInputDeviceCategory, 'Microfone', ADevices);
end;

function CriarFiltroCameraDirectShow(const ADeviceSpec: string; out AFilter: IUnknown): Boolean;
var
  CleanSpec, FN, DP: string;
  DevEnum: ICreateDevEnum;
  EnumMon: IEnumMoniker;
  Moniker: IMoniker;
  PropBag: IPropertyBag;
  BindCtx: IBindCtx;
  Fetched: Longint;
  VName, VPath: OleVariant;
  DispName: PWideChar;
  WideSpec: WideString;
  Eaten: Longint;
begin
  Result := False;
  AFilter := nil;

  CleanSpec := Trim(ADeviceSpec);
  if SameText(Copy(CleanSpec, 1, 9), 'CAMERA://') then
    CleanSpec := Copy(CleanSpec, 10, MaxInt);

  if CleanSpec = '' then Exit;

  try
    // Tenta abrir diretamente como moniker display name (@device:pnp:...)
    if (Pos('@device:', LowerCase(CleanSpec)) = 1) and
       Succeeded(CreateBindCtx(0, BindCtx)) and (BindCtx <> nil) then
    begin
      WideSpec := CleanSpec;
      if Succeeded(MkParseDisplayName(BindCtx, PWideChar(WideSpec), Eaten, Moniker)) and (Moniker <> nil) then
      begin
        if Succeeded(Moniker.BindToObject(BindCtx, nil, IID_IBaseFilter, AFilter)) and (AFilter <> nil) then
        begin
          Result := True;
          Exit;
        end;
        Moniker := nil;
      end;
      BindCtx := nil;
    end;

    if Failed(CoCreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC_SERVER,
      IID_ICreateDevEnum, DevEnum)) or (DevEnum = nil) then
      Exit;

    if DevEnum.CreateClassEnumerator(CLSID_VideoInputDeviceCategory, EnumMon, 0) <> S_OK then
      Exit;

    while EnumMon.Next(1, Moniker, @Fetched) = S_OK do
    begin
      if Moniker <> nil then
      begin
        FN := '';
        DP := '';
        if Succeeded(Moniker.BindToStorage(nil, nil, IPropertyBag, PropBag)) and (PropBag <> nil) then
        begin
          VariantInit(VName);
          if Succeeded(PropBag.Read('FriendlyName', VName, nil)) then
            FN := Trim(string(VName));
          VariantInit(VPath);
          if Succeeded(PropBag.Read('DevicePath', VPath, nil)) then
            DP := Trim(string(VPath));
          PropBag := nil;
        end;

        if DP = '' then
        begin
          DispName := nil;
          if Succeeded(CreateBindCtx(0, BindCtx)) and (BindCtx <> nil) then
          begin
            if Succeeded(Moniker.GetDisplayName(BindCtx, nil, DispName)) and (DispName <> nil) then
            begin
              DP := WideCharToString(DispName);
              CoTaskMemFree(DispName);
            end;
            BindCtx := nil;
          end;
        end;

        if SameText(FN, CleanSpec) or SameText(DP, CleanSpec) or
           (Pos(LowerCase(CleanSpec), LowerCase(FN)) > 0) then
        begin
          if Succeeded(Moniker.BindToObject(nil, nil, IID_IBaseFilter, AFilter)) and (AFilter <> nil) then
          begin
            Result := True;
            Exit;
          end;
        end;
        Moniker := nil;
      end;
    end;
  except
    AFilter := nil;
    Result := False;
  end;
end;

type
  PEnumWinCtx = ^TEnumWinCtx;
  TEnumWinCtx = record
    Items: ^TCaptureDeviceArray;
    Count: Integer;
    ExcludeHwnd: HWND;
    TargetTitle: string;
    FoundHwnd: HWND;
  end;

function EnumWindowsProcCapture(AWnd: HWND; ALParam: LPARAM): BOOL; stdcall;
var
  Ctx: PEnumWinCtx;
  TitleBuf: array[0..255] of Char;
  Len: Integer;
  R: TRect;
  Titulo: string;
begin
  Result := True;
  Ctx := PEnumWinCtx(ALParam);
  if Ctx = nil then Exit;
  if AWnd = Ctx^.ExcludeHwnd then Exit;
  if not IsWindowVisible(AWnd) then Exit;
  if IsIconic(AWnd) then Exit;

  GetWindowRect(AWnd, R);
  if ((R.Right - R.Left) < 64) or ((R.Bottom - R.Top) < 64) then Exit;

  Len := GetWindowTextA(AWnd, TitleBuf, SizeOf(TitleBuf));
  if Len <= 0 then Exit;
  Titulo := Trim(StrPas(TitleBuf));
  if Titulo = '' then Exit;
  if SameText(Titulo, 'Program Manager') then Exit;

  if Ctx^.TargetTitle <> '' then
  begin
    if Pos(LowerCase(Ctx^.TargetTitle), LowerCase(Titulo)) > 0 then
    begin
      Ctx^.FoundHwnd := AWnd;
      Result := False;
    end;
    Exit;
  end;

  SetLength(Ctx^.Items^, Ctx^.Count + 1);
  Ctx^.Items^[Ctx^.Count].FriendlyName := Titulo;
  Ctx^.Items^[Ctx^.Count].DevicePath := 'JANELA://' + IntToStr(AWnd);
  Ctx^.Items^[Ctx^.Count].IsWindow := True;
  Ctx^.Items^[Ctx^.Count].WindowHwnd := AWnd;
  Ctx^.Items^[Ctx^.Count].MonitorIndex := -1;
  Inc(Ctx^.Count);
end;

function ListarJanelasVisiveis(out AWindows: TCaptureDeviceArray; const AExcludeHwnd: HWND): Integer;
var
  Ctx: TEnumWinCtx;
begin
  SetLength(AWindows, 0);
  FillChar(Ctx, SizeOf(Ctx), 0);
  Ctx.Items := @AWindows;
  Ctx.Count := 0;
  Ctx.ExcludeHwnd := AExcludeHwnd;
  EnumWindows(@EnumWindowsProcCapture, LPARAM(@Ctx));
  Result := Ctx.Count;
end;

function ListarMonitoresDisponiveis(out AMonitors: TCaptureDeviceArray): Integer;
var
  I: Integer;
begin
  Result := Screen.MonitorCount;
  SetLength(AMonitors, Result);
  for I := 0 to Result - 1 do
  begin
    if Screen.Monitors[I].Primary then
      AMonitors[I].FriendlyName := Format('Monitor %d (%dx%d Principal)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height])
    else
      AMonitors[I].FriendlyName := Format('Monitor %d (%dx%d Secundario)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height]);
    AMonitors[I].DevicePath := 'TELA://' + IntToStr(I);
    AMonitors[I].IsWindow := False;
    AMonitors[I].WindowHwnd := 0;
    AMonitors[I].MonitorIndex := I;
  end;
end;

function ResolverHwndJanela(const ASpec: string): HWND;
var
  S: string;
  Ctx: TEnumWinCtx;
  Num: Int64;
begin
  Result := 0;
  S := Trim(ASpec);
  if SameText(Copy(S, 1, 9), 'JANELA://') then
    S := Trim(Copy(S, 10, MaxInt));
  if SameText(Copy(S, 1, 5), 'HWND:') or SameText(Copy(S, 1, 5), 'HWND=') then
    S := Trim(Copy(S, 6, MaxInt));
  if S = '' then Exit;

  if TryStrToInt64(S, Num) then
  begin
    if IsWindow(HWND(Num)) then
      Result := HWND(Num);
    Exit;
  end;

  FillChar(Ctx, SizeOf(Ctx), 0);
  Ctx.TargetTitle := S;
  EnumWindows(@EnumWindowsProcCapture, LPARAM(@Ctx));
  Result := Ctx.FoundHwnd;
end;

function CapturarMonitorParaBitmap(AMonitorIndex: Integer; ABmp: TBitmap): Boolean;
var
  Mon: TMonitor;
  DeskDC: HDC;
  W, H: Integer;
begin
  Result := False;
  if (ABmp = nil) or (Screen.MonitorCount <= 0) then Exit;
  if (AMonitorIndex < 0) or (AMonitorIndex >= Screen.MonitorCount) then
    AMonitorIndex := 0;

  Mon := Screen.Monitors[AMonitorIndex];
  W := Mon.Width;
  H := Mon.Height;
  if (W <= 0) or (H <= 0) then Exit;

  ABmp.PixelFormat := pf32bit;
  ABmp.Width := W;
  ABmp.Height := H;

  DeskDC := GetDC(0);
  if DeskDC = 0 then Exit;
  try
    Result := BitBlt(ABmp.Canvas.Handle, 0, 0, W, H, DeskDC, Mon.Left, Mon.Top, SRCCOPY);
  finally
    ReleaseDC(0, DeskDC);
  end;
end;

function CapturarJanelaParaBitmap(ATargetHwnd: HWND; ABmp: TBitmap; const AUsePrintWindow: Boolean): Boolean;
var
  R: TRect;
  W, H: Integer;
  WinDC: HDC;
  OkPrint: Boolean;
begin
  Result := False;
  if (ABmp = nil) or (ATargetHwnd = 0) or (not IsWindow(ATargetHwnd)) then Exit;
  if IsIconic(ATargetHwnd) then Exit;

  GetWindowRect(ATargetHwnd, R);
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 8) or (H <= 8) then Exit;

  ABmp.PixelFormat := pf32bit;
  ABmp.Width := W;
  ABmp.Height := H;

  OkPrint := False;
  if AUsePrintWindow and GarantirPrintWindow then
  begin
    OkPrint := G_PrintWindow(ATargetHwnd, ABmp.Canvas.Handle, PW_RENDERFULLCONTENT);
    if not OkPrint then
      OkPrint := G_PrintWindow(ATargetHwnd, ABmp.Canvas.Handle, 0);
  end;

  if OkPrint then
  begin
    Result := True;
    Exit;
  end;

  WinDC := GetWindowDC(ATargetHwnd);
  if WinDC <> 0 then
  try
    Result := BitBlt(ABmp.Canvas.Handle, 0, 0, W, H, WinDC, 0, 0, SRCCOPY);
  finally
    ReleaseDC(ATargetHwnd, WinDC);
  end;
end;

function CapturarFonteTelaOuJanela(const ASpec: string; ABmp: TBitmap): Boolean;
var
  S: string;
  MonIdx: Integer;
  TargetWnd: HWND;
  UsePrint: Boolean;
begin
  Result := False;
  S := Trim(ASpec);
  if SameText(Copy(S, 1, 7), 'TELA://') then
  begin
    S := Trim(Copy(S, 8, MaxInt));
    if SameText(Copy(S, 1, 8), 'MONITOR:') then
      S := Trim(Copy(S, 9, MaxInt));
    MonIdx := StrToIntDef(S, 0);
    Result := CapturarMonitorParaBitmap(MonIdx, ABmp);
  end
  else if SameText(Copy(S, 1, 9), 'JANELA://') then
  begin
    TargetWnd := ResolverHwndJanela(S);
    if TargetWnd <> 0 then
    begin
      UsePrint := not SameText(G_VMixCfg.WindowCaptureMode, 'BITBLT');
      Result := CapturarJanelaParaBitmap(TargetWnd, ABmp, UsePrint);
    end;
  end;
end;

end.
