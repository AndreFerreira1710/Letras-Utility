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
  uWebIcons, uWebButton, uDirectShowPlayer, uVMixContracts, uGtTitler;

type
  TVMixTransitionStyle = uVMixContracts.TVMixTransitionStyle;

const
  vtsFade    = uVMixContracts.vtsFade;
  vtsWipeH   = uVMixContracts.vtsWipeH;
  vtsWipeV   = uVMixContracts.vtsWipeV;
  vtsCut     = uVMixContracts.vtsCut;
  vtsSlideH  = uVMixContracts.vtsSlideH;
  vtsZoom    = uVMixContracts.vtsZoom;
  vtsStinger = uVMixContracts.vtsStinger;

type
  { Camada de Transicao / Snapshot / Fade-to-Black }
  TOverlayPreto = class(TCustomForm)
  private
    FDono: HWND;
    FSnapshot: TBitmap;
    FOffsetX: Integer;
    FOffsetY: Integer;
    FZoomScale: Double;
    FStingerPct: Integer;
    FLastStyle: TVMixTransitionStyle;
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
    procedure DefinirAlpha(Alpha: Byte; const R: TRect);
    procedure AplicarProgressoTransicao(Pct0a100: Integer; AStyle: TVMixTransitionStyle; const R: TRect);
  end;

  { Canal de Overlay vMix Pro (Canais 1 a 4) sobre Video GPU }
  TOverlayCanalVMix = class(TCustomForm)
  private
    FDono: HWND;
    FCanal: Integer;
    FAtivo: Boolean;
    FTitulo: string;
    FTipo: string;
    FCaminho: string;
    FImagemBmp: TBitmap;
    FPlayerPIP: TDirectShowPlayer;
    tmrLoopPIP: TTimer;
    FChromaActive: Boolean;
    FChromaColor: TColor;
    FChromaTolerance: Integer;
    FGtMode: Boolean;
    FGtAnim: TGtAnimationState;
    FLastMonitorRect: TRect;
    FLayeredBitmapMode: Boolean;
    procedure OnTimerPIP(Sender: TObject);
    procedure PrepararModoLayered(ALayeredBitmap: Boolean);
    procedure RenderizarChromaOverlay(const R: TRect);
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure WMMouseActivate(var Msg: TMessage); message WM_MOUSEACTIVATE;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGND;
  public
    constructor CriarCanal(ADonoHandle: HWND; ACanal: Integer);
    destructor Destroy; override;

    class function CalcularRectCanal(ACanal: Integer; const AMonitorRect: TRect): TRect;
    procedure AtivarOverlay(const ATitulo, ATipo, ACaminho: string; const AMonitorRect: TRect);
    procedure AtivarTituloGT(const APayload: TGtTitlePayload; const AMonitorRect: TRect);
    procedure ConfigurarChromaKey(AActive: Boolean; AKeyColor: TColor; ATolerance: Integer);
    procedure DesativarOverlay;
    procedure AtualizarPosicao(const AMonitorRect: TRect);

    property Canal: Integer read FCanal;
    property Ativo: Boolean read FAtivo;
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
    class procedure RenderizarParaBitmap(ABmp: TBitmap; const APreset: TMultiViewPreset;
      ACamadasBitmaps: array of TBitmap; const ALegendas: array of string);
  end;

procedure ChromaKeyBitmapToDib32(ASrc: TBitmap; ATargW, ATargH: Integer;
  AKeyColor: TColor; ATolerance: Integer; out hDib: HBITMAP; out pBits: Pointer);

function CapturarRegiao(const R: TRect): TBitmap;
function CapturarJanela(AHwnd: HWND): TBitmap;

implementation

uses
  IB_Components, IB_Access, udmDados, uCaptureDevice;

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
  Result.PixelFormat := pf24bit;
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
    Result.PixelFormat := pf24bit;
    Result.Width := 16;
    Result.Height := 16;
    Result.Canvas.Brush.Color := clBlack;
    Result.Canvas.FillRect(Rect(0, 0, 16, 16));
  end;
end;

{ TOverlayPreto }

constructor TOverlayPreto.CriarOverlay(ADonoHandle: HWND);
begin
  FDono := ADonoHandle;
  FOffsetX := 0;
  FOffsetY := 0;
  CreateNew(nil);
  BorderStyle := bsNone;
  Color := clBlack;
  Visible := False;
end;

destructor TOverlayPreto.Destroy;
begin
  FSnapshot.Free;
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
  if HandleAllocated then
    Invalidate;
end;

procedure TOverlayPreto.LimparSnapshot;
begin
  FreeAndNil(FSnapshot);
  FOffsetX := 0;
  FOffsetY := 0;
  FZoomScale := 1.0;
  FStingerPct := 0;
  if HandleAllocated then
    Invalidate;
end;

procedure TOverlayPreto.Paint;
var
  R, DstR: TRect;
  Zw, Zh, Cx, Cy, BarX: Integer;
begin
  R := ClientRect;
  if (FLastStyle = vtsStinger) and (FStingerPct > 0) and (FStingerPct < 100) then
  begin
    if (FStingerPct < 50) and (FSnapshot <> nil) then
      Canvas.Draw(0, 0, FSnapshot)
    else
    begin
      Canvas.Brush.Color := RGB(15, 23, 42);
      Canvas.FillRect(R);
    end;
    BarX := Round((R.Right + 240) * (FStingerPct / 100.0)) - 120;
    Canvas.Brush.Color := RGB(16, 185, 129);
    Canvas.FillRect(Rect(BarX - 90, 0, BarX + 90, R.Bottom));
    Canvas.Brush.Color := RGB(56, 189, 248);
    Canvas.FillRect(Rect(BarX - 28, 0, BarX + 28, R.Bottom));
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
  Params.ExStyle := WS_EX_LAYERED or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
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

procedure TOverlayPreto.DefinirAlpha(Alpha: Byte; const R: TRect);
begin
  if Alpha = 0 then
  begin
    ShowWindow(Handle, SW_HIDE);
    Exit;
  end;
  FOffsetX := 0;
  FOffsetY := 0;
  SetLayeredWindowAttributes(Handle, 0, Alpha, LWA_ALPHA);
  Posicionar(R);
  if FSnapshot <> nil then
    RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
end;

procedure TOverlayPreto.AplicarProgressoTransicao(Pct0a100: Integer;
  AStyle: TVMixTransitionStyle; const R: TRect);
var
  Alpha: Byte;
  SubR: TRect;
  W, H, CutX, CutY: Integer;
begin
  FLastStyle := AStyle;
  if Pct0a100 >= 100 then
  begin
    ShowWindow(Handle, SW_HIDE);
    FZoomScale := 1.0;
    FStingerPct := 0;
    Exit;
  end;
  if Pct0a100 < 0 then Pct0a100 := 0;

  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then Exit;

  case AStyle of
    vtsWipeH:
      begin
        CutX := Round(W * (Pct0a100 / 100.0));
        FOffsetX := CutX;
        FOffsetY := 0;
        SubR := Rect(R.Left + CutX, R.Top, R.Right, R.Bottom);
        SetLayeredWindowAttributes(Handle, 0, 255, LWA_ALPHA);
        Posicionar(SubR);
        RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;

    vtsWipeV:
      begin
        CutY := Round(H * (Pct0a100 / 100.0));
        FOffsetX := 0;
        FOffsetY := CutY;
        SubR := Rect(R.Left, R.Top + CutY, R.Right, R.Bottom);
        SetLayeredWindowAttributes(Handle, 0, 255, LWA_ALPHA);
        Posicionar(SubR);
        RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;

    vtsSlideH:
      begin
        CutX := Round(W * (Pct0a100 / 100.0));
        FOffsetX := 0;
        FOffsetY := 0;
        SubR := Rect(R.Left - CutX, R.Top, R.Right - CutX, R.Bottom);
        Alpha := Round(255.0 * (1.0 - 0.35 * (Pct0a100 / 100.0)));
        SetLayeredWindowAttributes(Handle, 0, Alpha, LWA_ALPHA);
        Posicionar(SubR);
        RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;

    vtsZoom:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        FZoomScale := 1.0 + (0.35 * (Pct0a100 / 100.0));
        Alpha := Round(255.0 * ((100 - Pct0a100) / 100.0));
        DefinirAlpha(Alpha, R);
        RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;

    vtsStinger:
      begin
        FOffsetX := 0;
        FOffsetY := 0;
        FStingerPct := Pct0a100;
        if Pct0a100 < 50 then
          Alpha := 255
        else
          Alpha := Round(255.0 * ((100 - Pct0a100) / 50.0));
        DefinirAlpha(Alpha, R);
        RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW);
      end;
  else
    begin
      { Crossfade / Dissolve Suave }
      FOffsetX := 0;
      FOffsetY := 0;
      Alpha := Round(255.0 * ((100 - Pct0a100) / 100.0));
      DefinirAlpha(Alpha, R);
    end;
  end;
end;

{ TOverlayCanalVMix }

constructor TOverlayCanalVMix.CriarCanal(ADonoHandle: HWND; ACanal: Integer);
begin
  FDono := ADonoHandle;
  FCanal := ACanal;
  FAtivo := False;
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
end;

destructor TOverlayCanalVMix.Destroy;
begin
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
  Params.ExStyle := WS_EX_LAYERED or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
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
    SetWindowLong(Handle, GWL_EXSTYLE, ExSt or WS_EX_LAYERED);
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

    // Auto-desativa ticker/animacao? Timer e ticker continuam rodando; estatico para de repintar apos entrada
    if (Progress >= 1.0) and (FGtAnim.Payload.Kind <> gtkTicker) and
       (FGtAnim.Payload.Kind <> gtkTimer) then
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

procedure TOverlayCanalVMix.AtivarOverlay(const ATitulo, ATipo, ACaminho: string;
  const AMonitorRect: TRect);
var
  Pic: TPicture;
  TargetR: TRect;
  StepAlpha: Integer;
begin
  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;
  tmrLoopPIP.Enabled := False;
  FGtMode := False;
  FLastMonitorRect := AMonitorRect;

  FTitulo := ATitulo;
  FTipo := UpperCase(Trim(ATipo));
  FCaminho := Trim(ACaminho);
  FAtivo := True;

  TargetR := CalcularRectCanal(FCanal, AMonitorRect);
  SetBounds(TargetR.Left, TargetR.Top, TargetR.Right - TargetR.Left, TargetR.Bottom - TargetR.Top);

  if (FTipo = 'IMAGEM') and FileExists(FCaminho) then
  begin
    Pic := TPicture.Create;
    try
      if CarregarImagemGdiPlus(FCaminho, Pic, RGB(15, 23, 42)) then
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
  SetLayeredWindowAttributes(Handle, 0, 10, LWA_ALPHA);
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
    tmrLoopPIP.Interval := 66;
    tmrLoopPIP.Enabled := True;
  end
  else if (FTipo = 'VIDEO') and FileExists(FCaminho) and (FPlayerPIP <> nil) then
  begin
    if FPlayerPIP.CarregarArquivo(FCaminho, Handle) then
    begin
      FPlayerPIP.Loop := True;
      FPlayerPIP.Mudo := True;
      FPlayerPIP.Play;
      tmrLoopPIP.Interval := 250;
      tmrLoopPIP.Enabled := True;
    end;
  end;

  { Fade-in suave do Overlay estilo vMix }
  for StepAlpha := 1 to 6 do
  begin
    SetLayeredWindowAttributes(Handle, 0, Byte(Min(248, StepAlpha * 41)), LWA_ALPHA);
    Sleep(18);
  end;
end;

procedure TOverlayCanalVMix.AtivarTituloGT(const APayload: TGtTitlePayload; const AMonitorRect: TRect);
var
  MonW, MonH, X, Y, W, H: Integer;
  hDib: HBITMAP;
  pBits: Pointer;
begin
  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;
  tmrLoopPIP.Enabled := False;
  FLastMonitorRect := AMonitorRect;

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

procedure TOverlayCanalVMix.DesativarOverlay;
var
  StepAlpha: Integer;
begin
  if not FAtivo then Exit;
  tmrLoopPIP.Enabled := False;

  if (not FLayeredBitmapMode) and HandleAllocated and IsWindowVisible(Handle) then
  begin
    for StepAlpha := 5 downto 1 do
    begin
      SetLayeredWindowAttributes(Handle, 0, Byte(StepAlpha * 45), LWA_ALPHA);
      Sleep(15);
    end;
  end;

  if FPlayerPIP <> nil then
    FPlayerPIP.Fechar;

  ShowWindow(Handle, SW_HIDE);
  FAtivo := False;
  FGtMode := False;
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

class procedure TMultiViewCompositor.RenderizarParaBitmap(ABmp: TBitmap; const APreset: TMultiViewPreset;
  ACamadasBitmaps: array of TBitmap; const ALegendas: array of string);
var
  W, H, I, SrcIdx: Integer;
  DstR, SrcR: TRect;
  SrcBmp: TBitmap;
  Leg: string;
begin
  if (ABmp = nil) or (ABmp.Width <= 0) or (ABmp.Height <= 0) then Exit;
  W := ABmp.Width;
  H := ABmp.Height;
  ABmp.Canvas.Brush.Color := RGB(9, 13, 24);
  ABmp.Canvas.FillRect(Rect(0, 0, W, H));

  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    if not APreset[I].Enabled then Continue;
    DstR.Left   := Round(W * EnsureRange(APreset[I].PosX, 0.0, 0.95));
    DstR.Top    := Round(H * EnsureRange(APreset[I].PosY, 0.0, 0.95));
    DstR.Right  := DstR.Left + Max(24, Round(W * EnsureRange(APreset[I].Width, 0.05, 1.0)));
    DstR.Bottom := DstR.Top  + Max(18, Round(H * EnsureRange(APreset[I].Height, 0.05, 1.0)));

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
      if (SrcR.Right > SrcR.Left) and (SrcR.Bottom > SrcR.Top) then
      begin
        SetStretchBltMode(ABmp.Canvas.Handle, HALFTONE);
        ABmp.Canvas.CopyRect(DstR, SrcBmp.Canvas, SrcR);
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
      DrawText(ABmp.Canvas.Handle, PChar(Leg), -1, DstR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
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

end.
