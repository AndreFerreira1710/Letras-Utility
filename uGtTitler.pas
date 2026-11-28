unit uGtTitler;

interface

uses
  Windows, SysUtils, Classes, Graphics, Math,
  uWebIcons, uVMixContracts;

type
  TLayeredBlendFunc = packed record
    BlendOp: Byte;
    BlendFlags: Byte;
    SourceConstantAlpha: Byte;
    AlphaFormat: Byte;
  end;

  TGtAnimationState = class
  public
    StartTick: Cardinal;
    DurationMs: Integer;
    TickerOffsetPx: Double;
    LastTick: Cardinal;
    Active: Boolean;
    Payload: TGtTitlePayload;
    TimerRemainingSec: Integer;
    LastTimerSecTick: Cardinal;
    constructor Create;
    procedure Reset(const APayload: TGtTitlePayload);
    function ProgressNormalized: Double;
    function AutoHideExpired: Boolean;
    procedure StepTick;
  end;

function RenderGtTitleToDIB32(const APayload: TGtTitlePayload;
  ATargetW, ATargetH: Integer; const AAnimProgress, ATickerOffsetPx: Double;
  ATimerRemainingSec: Integer; out hDib: HBITMAP; out pBits: Pointer): Boolean;

function ApplyLayeredDibToWindow(AWnd: HWND; const AX, AY, AW, AH: Integer;
  hDib: HBITMAP; const AMasterAlpha: Byte = 255): Boolean;

function RenderGtTitleToCanvas(ACanvas: TCanvas; const ARect: TRect;
  const APayload: TGtTitlePayload; const ATickerOffsetPx: Double = 0.0;
  ATimerRemainingSec: Integer = 0): Boolean;

function FormatTimerHHMMSS(ASec: Integer): string;

{ DataSources para Titulos Dinamicos (Banco, TXT, JSON/RSS URL) }
function ResolverDataSourceBibliaOuWmb(const ATipo, ABusca: string;
  out AHeadline, ASubhead, ABadge: string): Boolean;
function ResolverDataSourceTextoTxt(const ACaminho: string; ALinhaIndex: Integer;
  out AHeadline, ASubhead: string): Boolean;
function ResolverDataSourceUrlJsonOuRss(const AUrl, ACampoTit, ACampoSub: string;
  out AHeadline, ASubhead: string): Boolean;

procedure CarregarTemplatesTitulos(ALista: TStrings; AIds: TStrings);
function CarregarTemplatePorId(AIdTemplate: Integer; var APayload: TGtTitlePayload): Boolean;

implementation

uses
  ActiveX, IB_Components, IB_Access, IdHTTP, udmDados;

const
  ULW_ALPHA        = $00000002;
  AC_SRC_OVER      = 0;
  AC_SRC_ALPHA     = 1;
  PXFMT_32BPP_PARGB = $000E200B;

type
  TGpRectF = packed record
    X, Y, Width, Height: Single;
  end;
  PGpRectF = ^TGpRectF;

  TGdipInput = packed record
    GdiplusVersion: Cardinal;
    DebugEventCallback: Pointer;
    SuppressBackgroundThread: BOOL;
    SuppressExternalCodecs: BOOL;
  end;

  TUpdateLayeredWindowFn = function(hWnd: HWND; hdcDst: HDC; pptDst: PPoint;
    psize: PSize; hdcSrc: HDC; pptSrc: PPoint; crKey: COLORREF;
    pblend: Pointer; dwFlags: DWORD): BOOL; stdcall;

var
  G_User32Checked: Boolean = False;
  G_UpdateLayeredWindow: TUpdateLayeredWindowFn = nil;

  G_GdipLib: HMODULE = 0;
  G_GdipToken: Cardinal = 0;
  G_GdipReady: Boolean = False;
  G_GdipFinalized: Boolean = False;

  fnGdipCreateBitmapFromScan0: function(Width, Height, Stride, Format: Integer; Scan0: Pointer; out Bitmap: Pointer): Integer; stdcall;
  fnGdipGetImageGraphicsContext: function(Image: Pointer; out Graphics: Pointer): Integer; stdcall;
  fnGdipDisposeImage: function(Image: Pointer): Integer; stdcall;
  fnGdipDeleteGraphics: function(Graphics: Pointer): Integer; stdcall;
  fnGdipSetSmoothingMode: function(Graphics: Pointer; Mode: Integer): Integer; stdcall;
  fnGdipSetTextRenderingHint: function(Graphics: Pointer; Hint: Integer): Integer; stdcall;
  fnGdipCreatePath: function(BrushMode: Integer; out Path: Pointer): Integer; stdcall;
  fnGdipDeletePath: function(Path: Pointer): Integer; stdcall;
  fnGdipStartPathFigure: function(Path: Pointer): Integer; stdcall;
  fnGdipClosePathFigure: function(Path: Pointer): Integer; stdcall;
  fnGdipAddPathArc: function(Path: Pointer; X, Y, W, H, StartAngle, SweepAngle: Single): Integer; stdcall;
  fnGdipAddPathLine: function(Path: Pointer; X1, Y1, X2, Y2: Single): Integer; stdcall;
  fnGdipCreateSolidFill: function(Color: DWORD; out Brush: Pointer): Integer; stdcall;
  fnGdipCreateLineBrushFromRect: function(Rect: PGpRectF; C1, C2: DWORD; Mode, Wrap: Integer; out Brush: Pointer): Integer; stdcall;
  fnGdipDeleteBrush: function(Brush: Pointer): Integer; stdcall;
  fnGdipFillPath: function(Graphics, Brush, Path: Pointer): Integer; stdcall;
  fnGdipDrawPath: function(Graphics, Pen, Path: Pointer): Integer; stdcall;
  fnGdipCreatePen1: function(Color: DWORD; Width: Single; UnitType: Integer; out Pen: Pointer): Integer; stdcall;
  fnGdipDeletePen: function(Pen: Pointer): Integer; stdcall;
  fnGdipFillRectangle: function(Graphics, Brush: Pointer; X, Y, W, H: Single): Integer; stdcall;
  fnGdipCreateFontFamilyFromName: function(Name: PWideChar; FontCollection: Pointer; out FontFamily: Pointer): Integer; stdcall;
  fnGdipDeleteFontFamily: function(FontFamily: Pointer): Integer; stdcall;
  fnGdipCreateFont: function(FontFamily: Pointer; EmSize: Single; Style, UnitType: Integer; out Font: Pointer): Integer; stdcall;
  fnGdipDeleteFont: function(Font: Pointer): Integer; stdcall;
  fnGdipCreateStringFormat: function(FormatAttributes: Integer; Language: Word; out Format: Pointer): Integer; stdcall;
  fnGdipDeleteStringFormat: function(Format: Pointer): Integer; stdcall;
  fnGdipSetStringFormatAlign: function(Format: Pointer; Align: Integer): Integer; stdcall;
  fnGdipSetStringFormatLineAlign: function(Format: Pointer; Align: Integer): Integer; stdcall;
  fnGdipSetStringFormatFlags: function(Format: Pointer; Flags: Integer): Integer; stdcall;
  fnGdipDrawString: function(Graphics: Pointer; Text: PWideChar; Len: Integer; Font: Pointer;
    LayoutRect: PGpRectF; StringFormat, Brush: Pointer): Integer; stdcall;

function GarantirUpdateLayeredWindow: Boolean;
var
  H: HMODULE;
begin
  if not G_User32Checked then
  begin
    G_User32Checked := True;
    H := GetModuleHandle('user32.dll');
    if H <> 0 then
      @G_UpdateLayeredWindow := GetProcAddress(H, 'UpdateLayeredWindow');
  end;
  Result := Assigned(G_UpdateLayeredWindow);
end;

function GarantirGdipTexto: Boolean;
begin
  if G_GdipFinalized then
  begin
    Result := False;
    Exit;
  end;
  if G_GdipLib = 0 then
  begin
    { Reutiliza o token GDI+ global do processo (uWebIcons.InitGdiPlus) para evitar shutdown concorrente (INST-16) }
    if not InitGdiPlus then
    begin
      Result := False;
      Exit;
    end;
    G_GdipLib := GetModuleHandle('gdiplus.dll');
    if G_GdipLib = 0 then
      G_GdipLib := LoadLibrary('gdiplus.dll');
    if G_GdipLib <> 0 then
    begin
      @fnGdipCreateBitmapFromScan0 := GetProcAddress(G_GdipLib, 'GdipCreateBitmapFromScan0');
      @fnGdipGetImageGraphicsContext := GetProcAddress(G_GdipLib, 'GdipGetImageGraphicsContext');
      @fnGdipDisposeImage := GetProcAddress(G_GdipLib, 'GdipDisposeImage');
      @fnGdipDeleteGraphics := GetProcAddress(G_GdipLib, 'GdipDeleteGraphics');
      @fnGdipSetSmoothingMode := GetProcAddress(G_GdipLib, 'GdipSetSmoothingMode');
      @fnGdipSetTextRenderingHint := GetProcAddress(G_GdipLib, 'GdipSetTextRenderingHint');
      @fnGdipCreatePath := GetProcAddress(G_GdipLib, 'GdipCreatePath');
      @fnGdipDeletePath := GetProcAddress(G_GdipLib, 'GdipDeletePath');
      @fnGdipStartPathFigure := GetProcAddress(G_GdipLib, 'GdipStartPathFigure');
      @fnGdipClosePathFigure := GetProcAddress(G_GdipLib, 'GdipClosePathFigure');
      @fnGdipAddPathArc := GetProcAddress(G_GdipLib, 'GdipAddPathArc');
      @fnGdipAddPathLine := GetProcAddress(G_GdipLib, 'GdipAddPathLine');
      @fnGdipCreateSolidFill := GetProcAddress(G_GdipLib, 'GdipCreateSolidFill');
      @fnGdipCreateLineBrushFromRect := GetProcAddress(G_GdipLib, 'GdipCreateLineBrushFromRect');
      @fnGdipDeleteBrush := GetProcAddress(G_GdipLib, 'GdipDeleteBrush');
      @fnGdipFillPath := GetProcAddress(G_GdipLib, 'GdipFillPath');
      @fnGdipDrawPath := GetProcAddress(G_GdipLib, 'GdipDrawPath');
      @fnGdipCreatePen1 := GetProcAddress(G_GdipLib, 'GdipCreatePen1');
      @fnGdipDeletePen := GetProcAddress(G_GdipLib, 'GdipDeletePen');
      @fnGdipFillRectangle := GetProcAddress(G_GdipLib, 'GdipFillRectangle');
      @fnGdipCreateFontFamilyFromName := GetProcAddress(G_GdipLib, 'GdipCreateFontFamilyFromName');
      @fnGdipDeleteFontFamily := GetProcAddress(G_GdipLib, 'GdipDeleteFontFamily');
      @fnGdipCreateFont := GetProcAddress(G_GdipLib, 'GdipCreateFont');
      @fnGdipDeleteFont := GetProcAddress(G_GdipLib, 'GdipDeleteFont');
      @fnGdipCreateStringFormat := GetProcAddress(G_GdipLib, 'GdipCreateStringFormat');
      @fnGdipDeleteStringFormat := GetProcAddress(G_GdipLib, 'GdipDeleteStringFormat');
      @fnGdipSetStringFormatAlign := GetProcAddress(G_GdipLib, 'GdipSetStringFormatAlign');
      @fnGdipSetStringFormatLineAlign := GetProcAddress(G_GdipLib, 'GdipSetStringFormatLineAlign');
      @fnGdipSetStringFormatFlags := GetProcAddress(G_GdipLib, 'GdipSetStringFormatFlags');
      @fnGdipDrawString := GetProcAddress(G_GdipLib, 'GdipDrawString');

      G_GdipReady := Assigned(fnGdipCreateBitmapFromScan0) and
         Assigned(fnGdipGetImageGraphicsContext) and Assigned(fnGdipDrawString);
    end;
  end;
  Result := G_GdipReady;
end;

function MakeARGB(AColor: TColor; AAlpha: Byte): DWORD;
var
  RGBVal: Longint;
begin
  RGBVal := ColorToRGB(AColor);
  Result := (DWORD(AAlpha) shl 24) or
            (DWORD(GetRValue(RGBVal)) shl 16) or
            (DWORD(GetGValue(RGBVal)) shl 8) or
            DWORD(GetBValue(RGBVal));
end;

function CreateRoundedPath(X, Y, W, H, Radius: Single): Pointer;
var
  D: Single;
  P: Pointer;
begin
  Result := nil;
  if not Assigned(fnGdipCreatePath) then Exit;
  if fnGdipCreatePath(0, P) <> 0 then Exit;

  D := Radius * 2.0;
  if D > W then D := W;
  if D > H then D := H;
  if D < 2.0 then D := 2.0;

  fnGdipStartPathFigure(P);
  fnGdipAddPathArc(P, X, Y, D, D, 180, 90);
  fnGdipAddPathArc(P, X + W - D, Y, D, D, 270, 90);
  fnGdipAddPathArc(P, X + W - D, Y + H - D, D, D, 0, 90);
  fnGdipAddPathArc(P, X, Y + H - D, D, D, 90, 90);
  fnGdipClosePathFigure(P);
  Result := P;
end;

function FormatTimerHHMMSS(ASec: Integer): string;
var
  H, M, S: Integer;
begin
  if ASec < 0 then ASec := 0;
  H := ASec div 3600;
  M := (ASec mod 3600) div 60;
  S := ASec mod 60;
  if H > 0 then
    Result := Format('%.2d:%.2d:%.2d', [H, M, S])
  else
    Result := Format('%.2d:%.2d', [M, S]);
end;

function CreateDib32TopDown(W, H: Integer; out hDib: HBITMAP; out pBits: Pointer): Boolean;
var
  BMI: TBitmapInfo;
begin
  Result := False;
  hDib := 0;
  pBits := nil;
  if (W <= 0) or (H <= 0) then Exit;

  FillChar(BMI, SizeOf(BMI), 0);
  BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  BMI.bmiHeader.biWidth := W;
  BMI.bmiHeader.biHeight := -H; // Top-down para GdipCreateBitmapFromScan0 positivo
  BMI.bmiHeader.biPlanes := 1;
  BMI.bmiHeader.biBitCount := 32;
  BMI.bmiHeader.biCompression := BI_RGB;

  hDib := CreateDIBSection(0, BMI, DIB_RGB_COLORS, pBits, 0, 0);
  if (hDib <> 0) and (pBits <> nil) then
  begin
    FillChar(pBits^, W * H * 4, 0);
    Result := True;
  end
  else
  begin
    if hDib <> 0 then DeleteObject(hDib);
    hDib := 0;
    pBits := nil;
  end;
end;

procedure DrawTitleGraphics(G: Pointer; const APayload: TGtTitlePayload;
  ATargetW, ATargetH: Integer; const AAnimProgress, ATickerOffsetPx: Double;
  ATimerRemainingSec: Integer);
var
  Ease, OffsetX, OffsetY, DrawX, DrawY, DrawW, DrawH: Single;
  P, PBadge, BrushBg, BrushAcc, BrushTxt, BrushSub, PenBorder: Pointer;
  RFCard, RFBadge, RFHead, RFSub: TGpRectF;
  Fam, FntHead, FntSub, FntBadge: Pointer;
  FmtLeft, FmtCenter, FmtNoWrap: Pointer;
  WHead, WSub, WBadge: WideString;
  AlphaBg, AlphaTxt, AlphaAcc: Byte;
  BgCol2: TColor;
  FontSzHead, FontSzSub, FontSzBadge, AccBarW: Single;
begin
  Ease := EnsureRange(AAnimProgress, 0.0, 1.0);
  // Ease-out cubico
  Ease := 1.0 - Power(1.0 - Ease, 3.0);

  DrawX := 6.0;
  DrawY := 6.0;
  DrawW := ATargetW - 12.0;
  DrawH := ATargetH - 12.0;
  if DrawW < 40 then DrawW := 40;
  if DrawH < 24 then DrawH := 24;

  OffsetX := 0.0;
  OffsetY := 0.0;
  AlphaBg := APayload.BgAlpha;
  if AlphaBg = 0 then AlphaBg := 228;
  AlphaTxt := 255;
  AlphaAcc := 255;

  case APayload.AnimStyle of
    gasSlideLeft:
      begin
        OffsetX := -(1.0 - Ease) * DrawW * 0.55;
        AlphaBg := Round(AlphaBg * Ease);
        AlphaTxt := Round(255 * Ease);
        AlphaAcc := Round(255 * Ease);
      end;
    gasSlideUp:
      begin
        OffsetY := (1.0 - Ease) * DrawH * 0.75;
        AlphaBg := Round(AlphaBg * Ease);
        AlphaTxt := Round(255 * Ease);
        AlphaAcc := Round(255 * Ease);
      end;
    gasFade:
      begin
        AlphaBg := Round(AlphaBg * Ease);
        AlphaTxt := Round(255 * Ease);
        AlphaAcc := Round(255 * Ease);
      end;
    gasRevealBar:
      begin
        DrawW := Max(24.0, DrawW * Ease);
        AlphaTxt := Round(255 * EnsureRange((Ease - 0.15) / 0.85, 0.0, 1.0));
      end;
  end;

  DrawX := DrawX + OffsetX;
  DrawY := DrawY + OffsetY;

  fnGdipSetSmoothingMode(G, 4);     // AntiAlias
  fnGdipSetTextRenderingHint(G, 4); // AntiAliasGridFit (limpo em PARGB)

  BgCol2 := RGB(
    EnsureRange(GetRValue(ColorToRGB(APayload.BgColor)) + 16, 0, 255),
    EnsureRange(GetGValue(ColorToRGB(APayload.BgColor)) + 20, 0, 255),
    EnsureRange(GetBValue(ColorToRGB(APayload.BgColor)) + 30, 0, 255)
  );

  RFCard.X := DrawX;
  RFCard.Y := DrawY;
  RFCard.Width := DrawW;
  RFCard.Height := DrawH;

  P := CreateRoundedPath(DrawX, DrawY, DrawW, DrawH, 12.0);
  BrushBg := nil;
  fnGdipCreateLineBrushFromRect(@RFCard, MakeARGB(APayload.BgColor, AlphaBg),
    MakeARGB(BgCol2, AlphaBg), 0, 0, BrushBg);
  if (P <> nil) and (BrushBg <> nil) then
    fnGdipFillPath(G, BrushBg, P);

  PenBorder := nil;
  if Assigned(fnGdipCreatePen1) and (P <> nil) then
  begin
    fnGdipCreatePen1(MakeARGB(APayload.AccentColor, Round(AlphaAcc * 0.65)), 1.6, 2, PenBorder);
    if PenBorder <> nil then
      fnGdipDrawPath(G, PenBorder, P);
  end;
  if PenBorder <> nil then fnGdipDeletePen(PenBorder);
  if BrushBg <> nil then fnGdipDeleteBrush(BrushBg);
  if P <> nil then fnGdipDeletePath(P);

  // Barra lateral de destaque (Accent Stripe)
  AccBarW := 6.0;
  BrushAcc := nil;
  fnGdipCreateSolidFill(MakeARGB(APayload.AccentColor, AlphaAcc), BrushAcc);
  if BrushAcc <> nil then
  begin
    PBadge := CreateRoundedPath(DrawX + 2.0, DrawY + 8.0, AccBarW, DrawH - 16.0, 3.0);
    if PBadge <> nil then
    begin
      fnGdipFillPath(G, BrushAcc, PBadge);
      fnGdipDeletePath(PBadge);
    end;
  end;

  // Fonte Segoe UI (padrao moderno Windows)
  Fam := nil;
  if Assigned(fnGdipCreateFontFamilyFromName) then
  begin
    if fnGdipCreateFontFamilyFromName('Segoe UI', nil, Fam) <> 0 then
      fnGdipCreateFontFamilyFromName('Arial', nil, Fam);
  end;

  FmtLeft := nil;
  FmtCenter := nil;
  FmtNoWrap := nil;
  if Assigned(fnGdipCreateStringFormat) then
  begin
    fnGdipCreateStringFormat(0, 0, FmtLeft);
    if FmtLeft <> nil then
    begin
      fnGdipSetStringFormatAlign(FmtLeft, 0);     // Left
      fnGdipSetStringFormatLineAlign(FmtLeft, 0); // Top
    end;
    fnGdipCreateStringFormat(0, 0, FmtCenter);
    if FmtCenter <> nil then
    begin
      fnGdipSetStringFormatAlign(FmtCenter, 1);
      fnGdipSetStringFormatLineAlign(FmtCenter, 1);
    end;
    fnGdipCreateStringFormat($00001000, 0, FmtNoWrap); // StringFormatFlagsNoWrap
    if FmtNoWrap <> nil then
    begin
      fnGdipSetStringFormatAlign(FmtNoWrap, 0);
      fnGdipSetStringFormatLineAlign(FmtNoWrap, 1);
    end;
  end;

  BrushTxt := nil;
  BrushSub := nil;
  fnGdipCreateSolidFill(MakeARGB(APayload.TextColor, AlphaTxt), BrushTxt);
  fnGdipCreateSolidFill(MakeARGB(RGB(203, 213, 225), AlphaTxt), BrushSub);

  if Fam <> nil then
  begin
    FontSzBadge := EnsureRange(DrawH * 0.14, 10.0, 15.0);
    FontSzHead  := EnsureRange(DrawH * 0.25, 14.0, 34.0);
    FontSzSub   := EnsureRange(DrawH * 0.17, 11.0, 22.0);

    if APayload.Kind = gtkTimer then
    begin
      FontSzHead := EnsureRange(DrawH * 0.42, 18.0, 48.0);
      FontSzBadge := EnsureRange(DrawH * 0.16, 10.0, 14.0);
    end
    else if APayload.Kind = gtkTicker then
    begin
      FontSzHead := EnsureRange(DrawH * 0.42, 14.0, 26.0);
      FontSzBadge := EnsureRange(DrawH * 0.34, 11.0, 18.0);
    end;

    FntBadge := nil;
    FntHead := nil;
    FntSub := nil;
    fnGdipCreateFont(Fam, FontSzBadge, 1, 2, FntBadge); // UnitPixel = 2, Bold = 1
    fnGdipCreateFont(Fam, FontSzHead, 1, 2, FntHead);
    fnGdipCreateFont(Fam, FontSzSub, 0, 2, FntSub);

    if APayload.Kind = gtkTicker then
    begin
      // Modo Ticker: badge fixo a esquerda + texto corrido horizontal
      RFBadge.X := DrawX + 14.0;
      RFBadge.Y := DrawY + 6.0;
      RFBadge.Width := 130.0;
      RFBadge.Height := DrawH - 12.0;
      PBadge := CreateRoundedPath(RFBadge.X, RFBadge.Y, RFBadge.Width, RFBadge.Height, 6.0);
      if (PBadge <> nil) and (BrushAcc <> nil) then
      begin
        fnGdipFillPath(G, BrushAcc, PBadge);
        fnGdipDeletePath(PBadge);
      end;

      WBadge := Trim(APayload.Badge);
      if WBadge = '' then WBadge := 'AVISOS';
      if (FntBadge <> nil) and (BrushTxt <> nil) and (FmtCenter <> nil) then
        fnGdipDrawString(G, PWideChar(WBadge), Length(WBadge), FntBadge, @RFBadge, FmtCenter, BrushTxt);

      WHead := Trim(APayload.Headline);
      if Trim(APayload.Subhead) <> '' then
        WHead := WHead + '   |   ' + Trim(APayload.Subhead);
      RFHead.X := RFBadge.X + RFBadge.Width + 16.0 - ATickerOffsetPx;
      RFHead.Y := DrawY + 4.0;
      RFHead.Width := Max(2000.0, DrawW * 3.0);
      RFHead.Height := DrawH - 8.0;
      if (FntHead <> nil) and (BrushTxt <> nil) and (FmtNoWrap <> nil) then
        fnGdipDrawString(G, PWideChar(WHead), Length(WHead), FntHead, @RFHead, FmtNoWrap, BrushTxt);
    end
    else if APayload.Kind = gtkTimer then
    begin
      WBadge := Trim(APayload.Badge);
      if WBadge = '' then WBadge := 'TEMPO';
      RFBadge.X := DrawX + 18.0;
      RFBadge.Y := DrawY + 8.0;
      RFBadge.Width := DrawW - 28.0;
      RFBadge.Height := FontSzBadge + 8.0;
      if (FntBadge <> nil) and (BrushAcc <> nil) and (FmtCenter <> nil) then
        fnGdipDrawString(G, PWideChar(WBadge), Length(WBadge), FntBadge, @RFBadge, FmtCenter, BrushAcc);

      WHead := FormatTimerHHMMSS(ATimerRemainingSec);
      RFHead.X := DrawX + 14.0;
      RFHead.Y := DrawY + FontSzBadge + 14.0;
      RFHead.Width := DrawW - 22.0;
      RFHead.Height := DrawH - FontSzBadge - 18.0;
      if (FntHead <> nil) and (BrushTxt <> nil) and (FmtCenter <> nil) then
        fnGdipDrawString(G, PWideChar(WHead), Length(WHead), FntHead, @RFHead, FmtCenter, BrushTxt);
    end
    else
    begin
      // Badge superior colorido
      if Trim(APayload.Badge) <> '' then
      begin
        RFBadge.X := DrawX + 20.0;
        RFBadge.Y := DrawY + 10.0;
        RFBadge.Width := Min(DrawW - 36.0, Max(110.0, Length(APayload.Badge) * (FontSzBadge * 0.72) + 24.0));
        RFBadge.Height := FontSzBadge + 8.0;
        PBadge := CreateRoundedPath(RFBadge.X, RFBadge.Y, RFBadge.Width, RFBadge.Height, 6.0);
        if (PBadge <> nil) and (BrushAcc <> nil) then
        begin
          fnGdipFillPath(G, BrushAcc, PBadge);
          fnGdipDeletePath(PBadge);
        end;
        WBadge := APayload.Badge;
        if (FntBadge <> nil) and (BrushTxt <> nil) and (FmtCenter <> nil) then
          fnGdipDrawString(G, PWideChar(WBadge), Length(WBadge), FntBadge, @RFBadge, FmtCenter, BrushTxt);
      end
      else
        RFBadge.Height := 0;

      WHead := APayload.Headline;
      WSub  := APayload.Subhead;

      RFHead.X := DrawX + 20.0;
      if RFBadge.Height > 0 then
        RFHead.Y := DrawY + 14.0 + RFBadge.Height + 4.0
      else
        RFHead.Y := DrawY + 14.0;
      RFHead.Width := DrawW - 34.0;
      RFHead.Height := IfThen(Trim(WSub) <> '', FontSzHead * 1.45, DrawH - (RFHead.Y - DrawY) - 8.0);
      if (FntHead <> nil) and (BrushTxt <> nil) and (FmtLeft <> nil) then
        fnGdipDrawString(G, PWideChar(WHead), Length(WHead), FntHead, @RFHead, FmtLeft, BrushTxt);

      if Trim(WSub) <> '' then
      begin
        RFSub.X := DrawX + 20.0;
        RFSub.Y := RFHead.Y + FontSzHead + 8.0;
        RFSub.Width := DrawW - 34.0;
        RFSub.Height := Max(20.0, DrawY + DrawH - RFSub.Y - 8.0);
        if (FntSub <> nil) and (BrushSub <> nil) and (FmtLeft <> nil) then
          fnGdipDrawString(G, PWideChar(WSub), Length(WSub), FntSub, @RFSub, FmtLeft, BrushSub);
      end;
    end;

    if FntBadge <> nil then fnGdipDeleteFont(FntBadge);
    if FntHead <> nil then fnGdipDeleteFont(FntHead);
    if FntSub <> nil then fnGdipDeleteFont(FntSub);
    fnGdipDeleteFontFamily(Fam);
  end;

  if BrushAcc <> nil then fnGdipDeleteBrush(BrushAcc);
  if BrushTxt <> nil then fnGdipDeleteBrush(BrushTxt);
  if BrushSub <> nil then fnGdipDeleteBrush(BrushSub);
  if FmtLeft <> nil then fnGdipDeleteStringFormat(FmtLeft);
  if FmtCenter <> nil then fnGdipDeleteStringFormat(FmtCenter);
  if FmtNoWrap <> nil then fnGdipDeleteStringFormat(FmtNoWrap);
end;

function RenderGtTitleToDIB32(const APayload: TGtTitlePayload;
  ATargetW, ATargetH: Integer; const AAnimProgress, ATickerOffsetPx: Double;
  ATimerRemainingSec: Integer; out hDib: HBITMAP; out pBits: Pointer): Boolean;
var
  GpBmp, G: Pointer;
begin
  Result := False;
  hDib := 0;
  pBits := nil;
  if not GarantirGdipTexto then Exit;
  if (ATargetW < 16) or (ATargetH < 16) then Exit;

  if not CreateDib32TopDown(ATargetW, ATargetH, hDib, pBits) then Exit;

  GpBmp := nil;
  G := nil;
  try
    if fnGdipCreateBitmapFromScan0(ATargetW, ATargetH, ATargetW * 4, PXFMT_32BPP_PARGB, pBits, GpBmp) = 0 then
    begin
      if fnGdipGetImageGraphicsContext(GpBmp, G) = 0 then
      begin
        DrawTitleGraphics(G, APayload, ATargetW, ATargetH, AAnimProgress, ATickerOffsetPx, ATimerRemainingSec);
        Result := True;
      end;
    end;
  finally
    if G <> nil then fnGdipDeleteGraphics(G);
    if GpBmp <> nil then fnGdipDisposeImage(GpBmp);
  end;

  if (not Result) and (hDib <> 0) then
  begin
    DeleteObject(hDib);
    hDib := 0;
    pBits := nil;
  end;
end;

function ApplyLayeredDibToWindow(AWnd: HWND; const AX, AY, AW, AH: Integer;
  hDib: HBITMAP; const AMasterAlpha: Byte): Boolean;
var
  ScreenDC, MemDC: HDC;
  OldBmp: HGDIOBJ;
  PtDst, PtSrc: TPoint;
  Sz: TSize;
  BF: TLayeredBlendFunc;
begin
  Result := False;
  if (AWnd = 0) or (not IsWindow(AWnd)) or (hDib = 0) then Exit;
  if not GarantirUpdateLayeredWindow then Exit;

  ScreenDC := GetDC(0);
  MemDC := CreateCompatibleDC(ScreenDC);
  OldBmp := SelectObject(MemDC, hDib);
  try
    PtDst.X := AX;
    PtDst.Y := AY;
    PtSrc.X := 0;
    PtSrc.Y := 0;
    Sz.cx := AW;
    Sz.cy := AH;
    BF.BlendOp := AC_SRC_OVER;
    BF.BlendFlags := 0;
    BF.SourceConstantAlpha := AMasterAlpha;
    BF.AlphaFormat := AC_SRC_ALPHA;
    Result := G_UpdateLayeredWindow(AWnd, ScreenDC, @PtDst, @Sz, MemDC, @PtSrc, 0, @BF, ULW_ALPHA);
  finally
    SelectObject(MemDC, OldBmp);
    DeleteDC(MemDC);
    ReleaseDC(0, ScreenDC);
  end;
end;

function GdipCreateFromHDCProcAvailable(ADC: HDC; out AG: Pointer): Boolean;
type
  TCreateFromHDC = function(hdc: HDC; out g: Pointer): Integer; stdcall;
var
  Fn: TCreateFromHDC;
begin
  Result := False;
  AG := nil;
  if G_GdipLib = 0 then Exit;
  @Fn := GetProcAddress(G_GdipLib, 'GdipCreateFromHDC');
  if Assigned(Fn) then
    Result := (Fn(ADC, AG) = 0) and (AG <> nil);
end;

function RenderGtTitleToCanvas(ACanvas: TCanvas; const ARect: TRect;
  const APayload: TGtTitlePayload; const ATickerOffsetPx: Double;
  ATimerRemainingSec: Integer): Boolean;
var
  W, H: Integer;
  G: Pointer;
begin
  Result := False;
  if (ACanvas = nil) or (not GarantirGdipTexto) then Exit;
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W < 20) or (H < 16) then Exit;

  G := nil;
  if (G_GdipLib <> 0) and GdipCreateFromHDCProcAvailable(ACanvas.Handle, G) then
  try
    DrawTitleGraphics(G, APayload, W, H, 1.0, ATickerOffsetPx, ATimerRemainingSec);
    Result := True;
  finally
    fnGdipDeleteGraphics(G);
  end;
end;

{ TGtAnimationState }

constructor TGtAnimationState.Create;
begin
  inherited Create;
  Active := False;
  DurationMs := 320;
  TickerOffsetPx := 0.0;
  TimerRemainingSec := 0;
end;

procedure TGtAnimationState.Reset(const APayload: TGtTitlePayload);
begin
  Payload := APayload;
  StartTick := GetTickCount;
  LastTick := StartTick;
  LastTimerSecTick := StartTick;
  DurationMs := Max(80, APayload.DurationMs);
  TickerOffsetPx := 0.0;
  TimerRemainingSec := APayload.TimerTargetSec;
  Active := True;
end;

function TGtAnimationState.ProgressNormalized: Double;
var
  Elapsed: Cardinal;
begin
  if (not Active) or (Payload.AnimStyle = gasNone) then
  begin
    Result := 1.0;
    Exit;
  end;
  Elapsed := GetTickCount - StartTick;
  Result := EnsureRange(Elapsed / Max(1, DurationMs), 0.0, 1.0);
end;

function TGtAnimationState.AutoHideExpired: Boolean;
var
  Elapsed: DWORD;
begin
  Result := Active and (Payload.AutoHideSec > 0);
  if Result then
  begin
    Elapsed := DWORD(GetTickCount - StartTick);
    Result := Elapsed >= DWORD(Max(0, DurationMs) + Payload.AutoHideSec * 1000);
  end;
end;

procedure TGtAnimationState.StepTick;
var
  NowTick: Cardinal;
  DtSec, WrapSpan: Double;
  TextoLen: Integer;
begin
  if not Active then Exit;
  NowTick := GetTickCount;
  DtSec := DWORD(NowTick - LastTick) / 1000.0;
  LastTick := NowTick;

  if Payload.Kind = gtkTicker then
  begin
    TickerOffsetPx := TickerOffsetPx + DtSec * Max(20, Payload.TickerSpeedPx);
    TextoLen := Length(Trim(Payload.Headline));
    if Trim(Payload.Subhead) <> '' then
      TextoLen := TextoLen + 7 + Length(Trim(Payload.Subhead));
    WrapSpan := Max(900.0, TextoLen * 15.0 + 480.0);
    if TickerOffsetPx > WrapSpan then
      TickerOffsetPx := -320.0;
  end
  else if (Payload.Kind = gtkTimer) and Payload.TimerRunning and (TimerRemainingSec > 0) then
  begin
    if (NowTick - LastTimerSecTick) >= 1000 then
    begin
      LastTimerSecTick := NowTick;
      Dec(TimerRemainingSec);
      if TimerRemainingSec < 0 then
        TimerRemainingSec := 0;
    end;
  end;
end;

function ResolverDataSourceBibliaOuWmb(const ATipo, ABusca: string;
  out AHeadline, ASubhead, ABadge: string): Boolean;
var
  qr: TIB_Query;
  FiltroTipo, Termo: string;
begin
  Result := False;
  AHeadline := '';
  ASubhead := '';
  ABadge := 'PALAVRA';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  FiltroTipo := UpperCase(Trim(ATipo));
  Termo := UpperCase(Trim(ABusca));

  { Atalho 1-Clique (@ATIVO ou vazio): captura imediatamente o item posicionado nos modulos Hinos/Destaques/Dedicatorias (REC-07) }
  if (Termo = '') or (Termo = '@ATIVO') or (Termo = 'ATIVO') then
  begin
    if (FiltroTipo = 'HINOS') and dmDados.qrHinos.Active and (not dmDados.qrHinos.IsEmpty) then
    begin
      ABadge := 'HINO';
      AHeadline := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString + ' - ' +
        dmDados.qrHinos.FieldByName('TITULO').AsString);
      ASubhead := Trim(Copy(StringReplace(dmDados.qrHinos.FieldByName('LETRA_TEXTO').AsString,
        #13#10, ' / ', [rfReplaceAll]), 1, 220));
      Result := AHeadline <> '';
      if Result then Exit;
    end
    else if (FiltroTipo = 'DESTAQUES') and dmDados.qrDestaques.Active and (not dmDados.qrDestaques.IsEmpty) then
    begin
      ABadge := 'PREGACAO';
      AHeadline := Trim(dmDados.qrDestaques.FieldByName('TITULO').AsString);
      ASubhead := Trim(dmDados.qrDestaques.FieldByName('PREGADOR').AsString + ' - ' +
        Copy(dmDados.qrDestaques.FieldByName('DESCRICAO').AsString, 1, 180));
      Result := AHeadline <> '';
      if Result then Exit;
    end
    else if dmDados.qrDedicatorias.Active and (not dmDados.qrDedicatorias.IsEmpty) then
    begin
      ABadge := 'PALAVRA';
      AHeadline := Trim(dmDados.qrDedicatorias.FieldByName('REFERENCIA').AsString);
      if AHeadline = '' then
        AHeadline := Trim(dmDados.qrDedicatorias.FieldByName('TITULO').AsString);
      ASubhead := Trim(dmDados.qrDedicatorias.FieldByName('TEXTO').AsString);
      Result := (AHeadline <> '') or (ASubhead <> '');
      if Result then Exit;
    end;
    if (Termo = '@ATIVO') or (Termo = 'ATIVO') then
      Termo := '';
  end;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    if FiltroTipo = 'HINOS' then
    begin
      ABadge := 'HINO';
      qr.SQL.Text :=
        'SELECT FIRST 1 NUMERO, TITULO, AUTOR, LETRA_TEXTO FROM HINOS ' +
        'WHERE UPPER(TITULO) CONTAINING :T OR UPPER(NUMERO) CONTAINING :T ' +
        'ORDER BY NUMERO, TITULO';
      qr.ParamByName('T').AsString := Termo;
      qr.Open;
      if not qr.IsEmpty then
      begin
        AHeadline := Trim(qr.FieldByName('NUMERO').AsString + ' - ' + qr.FieldByName('TITULO').AsString);
        ASubhead := Trim(Copy(StringReplace(qr.FieldByName('LETRA_TEXTO').AsString, #13#10, ' / ', [rfReplaceAll]), 1, 220));
        Result := True;
      end;
    end
    else if FiltroTipo = 'DESTAQUES' then
    begin
      ABadge := 'PREGACAO';
      qr.SQL.Text :=
        'SELECT FIRST 1 TITULO, PREGADOR, DESCRICAO FROM DESTAQUES ' +
        'WHERE UPPER(TITULO) CONTAINING :T OR UPPER(PREGADOR) CONTAINING :T ' +
        'ORDER BY ID_DESTAQUE DESC';
      qr.ParamByName('T').AsString := Termo;
      qr.Open;
      if not qr.IsEmpty then
      begin
        AHeadline := Trim(qr.FieldByName('TITULO').AsString);
        ASubhead := Trim(qr.FieldByName('PREGADOR').AsString + ' - ' + Copy(qr.FieldByName('DESCRICAO').AsString, 1, 180));
        Result := True;
      end;
    end
    else
    begin
      if (FiltroTipo = 'WMB_PARAGRAFOS') or (FiltroTipo = 'WMB') then
      begin
        ABadge := 'A MENSAGEM';
        qr.SQL.Text :=
          'SELECT FIRST 1 m.TITULO, m.DATA_FORMATADA, p.NUM_PARAGRAFO, p.TEXTO ' +
          'FROM WMB_PARAGRAFOS p ' +
          'INNER JOIN WMB_MENSAGENS m ON m.ID_MENSAGEM = p.ID_MENSAGEM ' +
          'WHERE UPPER(m.TITULO) CONTAINING :T OR UPPER(m.CODIGO) CONTAINING :T OR UPPER(p.TEXTO) CONTAINING :T ' +
          'ORDER BY m.ANO, p.NUM_PARAGRAFO';
        qr.ParamByName('T').AsString := Termo;
        qr.Open;
        if not qr.IsEmpty then
        begin
          AHeadline := Trim(qr.FieldByName('TITULO').AsString +
            ' (' + qr.FieldByName('DATA_FORMATADA').AsString + ') #' +
            IntToStr(qr.FieldByName('NUM_PARAGRAFO').AsInteger));
          ASubhead := Trim(qr.FieldByName('TEXTO').AsString);
          Result := True;
        end;
        qr.Close;

        if not Result then
        begin
          qr.SQL.Text :=
            'SELECT FIRST 1 TITULO, REFERENCIA, TEXTO FROM DEDICATORIAS ' +
            'WHERE UPPER(TIPO) <> ''VERSICULO'' AND (UPPER(TITULO) CONTAINING :T OR UPPER(REFERENCIA) CONTAINING :T OR UPPER(TEXTO) CONTAINING :T)';
          qr.ParamByName('T').AsString := Termo;
          qr.Open;
          if not qr.IsEmpty then
          begin
            AHeadline := Trim(qr.FieldByName('REFERENCIA').AsString);
            if AHeadline = '' then
              AHeadline := Trim(qr.FieldByName('TITULO').AsString);
            ASubhead := Trim(qr.FieldByName('TEXTO').AsString);
            Result := True;
          end;
        end;
      end
      else
      begin
        ABadge := 'B'#205'BLIA';
        qr.SQL.Text :=
          'SELECT FIRST 1 REFERENCIA, TEXTO FROM BIBLIA_VERSICULOS ' +
          'WHERE UPPER(REFERENCIA) CONTAINING :T OR UPPER(NOME_LIVRO) CONTAINING :T OR UPPER(TEXTO) CONTAINING :T ' +
          'ORDER BY ID_LIVRO, CAPITULO, VERSICULO';
        qr.ParamByName('T').AsString := Termo;
        qr.Open;
        if not qr.IsEmpty then
        begin
          AHeadline := Trim(qr.FieldByName('REFERENCIA').AsString);
          ASubhead := Trim(qr.FieldByName('TEXTO').AsString);
          Result := True;
        end;
        qr.Close;

        if not Result then
        begin
          qr.SQL.Text :=
            'SELECT FIRST 1 TITULO, REFERENCIA, TEXTO FROM DEDICATORIAS ' +
            'WHERE UPPER(REFERENCIA) CONTAINING :T OR UPPER(TEXTO) CONTAINING :T OR UPPER(TITULO) CONTAINING :T';
          qr.ParamByName('T').AsString := Termo;
          qr.Open;
          if not qr.IsEmpty then
          begin
            AHeadline := Trim(qr.FieldByName('REFERENCIA').AsString);
            if AHeadline = '' then
              AHeadline := Trim(qr.FieldByName('TITULO').AsString);
            ASubhead := Trim(qr.FieldByName('TEXTO').AsString);
            Result := True;
          end;
        end;
      end;
    end;
    qr.Close;
  finally
    qr.Free;
  end;
end;

function ResolverDataSourceTextoTxt(const ACaminho: string; ALinhaIndex: Integer;
  out AHeadline, ASubhead: string): Boolean;
var
  SL: TStringList;
  Idx: Integer;
begin
  Result := False;
  AHeadline := '';
  ASubhead := '';
  if (Trim(ACaminho) = '') or (not FileExists(ACaminho)) then Exit;

  SL := TStringList.Create;
  try
    SL.LoadFromFile(ACaminho);
    if SL.Count = 0 then Exit;
    Idx := EnsureRange(ALinhaIndex, 0, SL.Count - 1);
    AHeadline := Trim(SL[Idx]);
    if (Idx + 1) < SL.Count then
      ASubhead := Trim(SL[Idx + 1])
    else if SL.Count > 1 then
      ASubhead := Trim(SL[0]);
    Result := AHeadline <> '';
  finally
    SL.Free;
  end;
end;

function ExtractJsonField(const AJson, AField: string): string;
var
  Pat: string;
  P, Q: Integer;
begin
  Result := '';
  Pat := '"' + AField + '"';
  P := Pos(Pat, AJson);
  if P <= 0 then Exit;
  P := P + Length(Pat);
  while (P <= Length(AJson)) and (AJson[P] in [' ', #9, #13, #10, ':']) do Inc(P);
  if P > Length(AJson) then Exit;
  if AJson[P] = '"' then
  begin
    Inc(P);
    Q := P;
    while (Q <= Length(AJson)) and (AJson[Q] <> '"') do
    begin
      if AJson[Q] = '\' then Inc(Q);
      Inc(Q);
    end;
    Result := Copy(AJson, P, Q - P);
  end
  else
  begin
    Q := P;
    while (Q <= Length(AJson)) and not (AJson[Q] in [',', '}', ']']) do Inc(Q);
    Result := Trim(Copy(AJson, P, Q - P));
  end;
end;

function ExtractXmlTag(const AXml, ATag: string): string;
var
  OpenT, CloseT: string;
  P1, P2: Integer;
begin
  Result := '';
  OpenT := '<' + ATag + '>';
  CloseT := '</' + ATag + '>';
  P1 := Pos(OpenT, AXml);
  if P1 <= 0 then Exit;
  P1 := P1 + Length(OpenT);
  P2 := Pos(CloseT, Copy(AXml, P1, MaxInt));
  if P2 <= 0 then Exit;
  Result := Trim(Copy(AXml, P1, P2 - 1));
  Result := StringReplace(Result, '<![CDATA[', '', [rfReplaceAll]);
  Result := StringReplace(Result, ']]>', '', [rfReplaceAll]);
end;

function ResolverDataSourceUrlJsonOuRss(const AUrl, ACampoTit, ACampoSub: string;
  out AHeadline, ASubhead: string): Boolean;
var
  Http: TIdHTTP;
  Body, TitField, SubField: string;
begin
  Result := False;
  AHeadline := '';
  ASubhead := '';
  if Trim(AUrl) = '' then Exit;

  TitField := Trim(ACampoTit);
  if TitField = '' then TitField := 'title';
  SubField := Trim(ACampoSub);
  if SubField = '' then SubField := 'subtitle';

  Http := TIdHTTP.Create(nil);
  try
    Http.ReadTimeout := 3000;
    try
      Body := Http.Get(Trim(AUrl));
    except
      Exit;
    end;

    if Trim(Body) = '' then Exit;
    if Body[1] = '<' then
    begin
      AHeadline := ExtractXmlTag(Body, TitField);
      if AHeadline = '' then AHeadline := ExtractXmlTag(Body, 'title');
      ASubhead := ExtractXmlTag(Body, SubField);
      if ASubhead = '' then ASubhead := ExtractXmlTag(Body, 'description');
    end
    else
    begin
      AHeadline := ExtractJsonField(Body, TitField);
      ASubhead := ExtractJsonField(Body, SubField);
    end;
    Result := (AHeadline <> '') or (ASubhead <> '');
  finally
    Http.Free;
  end;
end;

procedure CarregarTemplatesTitulos(ALista: TStrings; AIds: TStrings);
var
  qr: TIB_Query;
begin
  ALista.Clear;
  if AIds <> nil then AIds.Clear;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_TEMPLATE, NOME, CATEGORIA FROM TITULOS_TEMPLATES WHERE ATIVO = ''S'' ORDER BY ID_TEMPLATE';
    try
      qr.Open;
      while not qr.Eof do
      begin
        ALista.Add(qr.FieldByName('NOME').AsString + ' [' + qr.FieldByName('CATEGORIA').AsString + ']');
        if AIds <> nil then
          AIds.Add(IntToStr(qr.FieldByName('ID_TEMPLATE').AsInteger));
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

function CarregarTemplatePorId(AIdTemplate: Integer; var APayload: TGtTitlePayload): Boolean;
var
  qr: TIB_Query;
  AnimStr: string;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) or (AIdTemplate <= 0) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, COR_DESTAQUE, COR_FUNDO, ' +
      '       COR_TEXTO, OPACIDADE, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS ' +
      'FROM TITULOS_TEMPLATES WHERE ID_TEMPLATE = :ID';
    qr.ParamByName('ID').AsInteger := AIdTemplate;
    try
      qr.Open;
      if not qr.IsEmpty then
      begin
        APayload := DefaultGtTitlePayload(StrToGtTitleKind(qr.FieldByName('CATEGORIA').AsString));
        APayload.TemplateId := qr.FieldByName('ID_TEMPLATE').AsInteger;
        APayload.AccentColor := TColor(qr.FieldByName('COR_DESTAQUE').AsInteger);
        APayload.BgColor := TColor(qr.FieldByName('COR_FUNDO').AsInteger);
        APayload.TextColor := TColor(qr.FieldByName('COR_TEXTO').AsInteger);
        APayload.BgAlpha := EnsureRange(qr.FieldByName('OPACIDADE').AsInteger, 80, 255);
        APayload.PosX := qr.FieldByName('POS_X').AsFloat;
        APayload.PosY := qr.FieldByName('POS_Y').AsFloat;
        APayload.WidthNorm := qr.FieldByName('LARGURA').AsFloat;
        APayload.HeightNorm := qr.FieldByName('ALTURA').AsFloat;
        APayload.DurationMs := qr.FieldByName('DURACAO_MS').AsInteger;
        AnimStr := UpperCase(Trim(qr.FieldByName('ANIMACAO').AsString));
        if AnimStr = 'FADE' then APayload.AnimStyle := gasFade
        else if AnimStr = 'SLIDE_UP' then APayload.AnimStyle := gasSlideUp
        else if AnimStr = 'REVEAL' then APayload.AnimStyle := gasRevealBar
        else if AnimStr = 'NONE' then APayload.AnimStyle := gasNone
        else APayload.AnimStyle := gasSlideLeft;
        Result := True;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

initialization

finalization
  G_GdipFinalized := True;
  G_GdipReady := False;
  G_GdipToken := 0;
  G_GdipLib := 0;

end.
