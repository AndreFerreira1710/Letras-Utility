unit uWebIcons;

interface

uses
  Windows, SysUtils, Classes, Graphics, Math;

type
  { Estilo visual dos icones vetoriais Modern SaaS }
  TWebIconStyle = (
    wisAuto,
    wisNone,
    wisLinear,   { Estilo A: contorno fino }
    wisDuotone   { Estilo B: Duotone Suave (contorno + preenchimento translucido) }
  );

  { Catalogo de figuras vetoriais nativas }
  TWebIconKind = (
    wikAuto,
    wikNone,
    wikHome,
    wikGrid,
    wikMusic,
    wikHymnBook,
    wikBookOpen,
    wikBibleCross,
    wikFilm,
    wikPlayMedia,
    wikNotePen,
    wikClipboardStar,
    wikGear,
    wikSliders,
    wikSearch,
    wikSparkles,
    wikBrainAi,
    wikLayers,
    wikCast,
    wikMonitorPlay,
    wikEyeOff,
    wikMoonOff,
    wikSlides,
    wikPrinter,
    wikDocText,
    wikPlusCircle,
    wikCheckSave,
    wikTrash,
    wikRefresh,
    wikCloseTab,
    wikLogout,
    wikUsers,
    wikFolder,
    wikStopSquare,
    wikArrowLeft,
    wikArrowRight,
    wikArrowUp,
    wikArrowDown,
    wikCopy,
    wikEdit,
    wikImage,
    wikFilter,
    wikUser,
    wikLock,
    wikEye,
    wikAlertTriangle,
    wikAlertOctagon,
    wikHelpCircle,
    wikInfoCircle,
    wikCheckCircle,
    wikPause,
    wikCalendar
  );

  TGdiplusStartupInput = packed record
    GdiplusVersion: Cardinal;
    DebugEventCallback: Pointer;
    SuppressBackgroundThread: BOOL;
    SuppressExternalCodecs: BOOL;
  end;

  TGpRectF = packed record
    X: Single;
    Y: Single;
    Width: Single;
    Height: Single;
  end;
  PGpRectF = ^TGpRectF;

  PGpGraphics = Pointer;
  PGpPath = Pointer;
  PGpBrush = Pointer;
  PGpPen = Pointer;
  PGpBitmap = Pointer;
  ARGB = Cardinal;

function InitGdiPlus: Boolean;
function ColorToARGB(AColor: TColor; AAlpha: Byte = 255): ARGB;

procedure DrawSmoothRoundRectGdip(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  AFillColor, ABorderColor: TColor; ABorderWidth: Integer = 1);

procedure DrawSmoothRoundRectGradientGdip(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  ATopColor, ABottomColor, ABorderColor: TColor; ABorderWidth: Integer = 1);

procedure DrawChevronDownGdip(ACanvas: TCanvas; CX, CY, HalfW: Single;
  AColor: TColor; AStrokeWidth: Single = 1.8);

function LoadImageGdip(const ACaminho: string; APicture: TPicture;
  ABackColor: TColor = clBlack): Boolean;

function DrawScan0SmoothBicubicGdip(ADC: HDC; ADestW, ADestH: Integer;
  ASrcBits: Pointer; ASrcW, ASrcH, ASrcStride: Integer): Boolean;

procedure DrawWebIcon(ACanvas: TCanvas; const ARect: TRect; AKind: TWebIconKind;
  AColor: TColor; AOnSolidBg: Boolean = False; AStyle: TWebIconStyle = wisDuotone);

procedure DrawCircleGdip(ACanvas: TCanvas; CX, CY, R: Single;
  AFillColor, ABorderColor: TColor; ABorderWidth: Single = 1.0; AFillAlpha: Byte = 255);

procedure DrawCheckMarkGdip(ACanvas: TCanvas; const ARect: TRect;
  AColor: TColor; AStrokeWidth: Single = 1.9);

procedure DrawArcSpinnerGdip(ACanvas: TCanvas; const ARect: TRect;
  AAngleDeg, ASweepDeg: Single; ATrackColor, AActiveColor: TColor; AStrokeWidth: Single = 2.6);

procedure DrawVerticalGradient(ACanvas: TCanvas; const ARect: TRect;
  ATopColor, ABottomColor: TColor);

procedure ResolveEmptyStateDefaults(const AControlName: string; AIsGrid: Boolean;
  out AIcon: TWebIconKind; out ATitle, ASubtitle: string);

procedure DrawDuotoneEmptyState(ACanvas: TCanvas; const ARect: TRect;
  AIcon: TWebIconKind; const ATitle, ASubtitle: string;
  ABgColor: TColor = clWhite; const AFontName: string = 'Segoe UI');

function ResolveButtonIconKind(const AName, ACaption: string): TWebIconKind;
function ResolveTabIconKind(const ACaption: string; AIndex: Integer): TWebIconKind;
function ResolveTabAccentColor(const ACaption: string; AIndex: Integer): TColor;

implementation

uses
  ActiveX;

var
  GdipLib: HMODULE = 0;
  GdipToken: Cardinal = 0;
  GdipReady: Boolean = False;
  GdipFinalized: Boolean = False;

  GdiplusStartup: function(out Token: Cardinal; const Input: TGdiplusStartupInput; Output: Pointer): Integer; stdcall;
  GdiplusShutdown: procedure(Token: Cardinal); stdcall;
  GdipCreateFromHDC: function(hdc: HDC; out graphics: PGpGraphics): Integer; stdcall;
  GdipDeleteGraphics: function(graphics: PGpGraphics): Integer; stdcall;
  GdipSetSmoothingMode: function(graphics: PGpGraphics; smoothingMode: Integer): Integer; stdcall;
  GdipSetPixelOffsetMode: function(graphics: PGpGraphics; pixelOffsetMode: Integer): Integer; stdcall;
  GdipCreatePath: function(brushMode: Integer; out path: PGpPath): Integer; stdcall;
  GdipDeletePath: function(path: PGpPath): Integer; stdcall;
  GdipStartPathFigure: function(path: PGpPath): Integer; stdcall;
  GdipClosePathFigure: function(path: PGpPath): Integer; stdcall;
  GdipAddPathLine: function(path: PGpPath; x1, y1, x2, y2: Single): Integer; stdcall;
  GdipAddPathRectangle: function(path: PGpPath; x, y, width, height: Single): Integer; stdcall;
  GdipAddPathEllipse: function(path: PGpPath; x, y, width, height: Single): Integer; stdcall;
  GdipAddPathArc: function(path: PGpPath; x, y, width, height, startAngle, sweepAngle: Single): Integer; stdcall;
  GdipAddPathBezier: function(path: PGpPath; x1, y1, x2, y2, x3, y3, x4, y4: Single): Integer; stdcall;
  GdipCreateSolidFill: function(color: ARGB; out brush: PGpBrush): Integer; stdcall;
  GdipCreateLineBrushFromRect: function(rect: PGpRectF; color1, color2: ARGB;
    mode, wrapMode: Integer; out lineGradient: PGpBrush): Integer; stdcall;
  GdipDeleteBrush: function(brush: PGpBrush): Integer; stdcall;
  GdipCreatePen1: function(color: ARGB; width: Single; unitType: Integer; out pen: PGpPen): Integer; stdcall;
  GdipDeletePen: function(pen: PGpPen): Integer; stdcall;
  GdipSetPenLineCap197819: function(pen: PGpPen; startCap, endCap, dashCap: Integer): Integer; stdcall;
  GdipSetPenLineJoin: function(pen: PGpPen; lineJoin: Integer): Integer; stdcall;
  GdipFillPath: function(graphics: PGpGraphics; brush: PGpBrush; path: PGpPath): Integer; stdcall;
  GdipDrawPath: function(graphics: PGpGraphics; pen: PGpPen; path: PGpPath): Integer; stdcall;
  GdipCreateBitmapFromFile: function(filename: PWideChar; out bitmap: PGpBitmap): Integer; stdcall;
  GdipCreateBitmapFromStream: function(stream: IStream; out bitmap: PGpBitmap): Integer; stdcall;
  GdipCreateHBITMAPFromBitmap: function(bitmap: PGpBitmap; out hbmReturn: HBITMAP; background: ARGB): Integer; stdcall;
  GdipDisposeImage: function(image: PGpBitmap): Integer; stdcall;
  GdipSetInterpolationMode: function(graphics: PGpGraphics; interpolationMode: Integer): Integer; stdcall;
  GdipCreateBitmapFromScan0: function(width, height, stride, format: Integer; scan0: Pointer; out bitmap: PGpBitmap): Integer; stdcall;
  GdipCreateImageAttributes: function(out imageattr: Pointer): Integer; stdcall;
  GdipDisposeImageAttributes: function(imageattr: Pointer): Integer; stdcall;
  GdipSetImageAttributesWrapMode: function(imageattr: Pointer; wrap: Integer; argb: ARGB; clamp: BOOL): Integer; stdcall;
  GdipDrawImageRectRectI: function(graphics: PGpGraphics; image: PGpBitmap;
    dstx, dsty, dstwidth, dstheight, srcx, srcy, srcwidth, srcheight, srcUnit: Integer;
    imageAttributes, callback, callbackData: Pointer): Integer; stdcall;

function InitGdiPlus: Boolean;
var
  Input: TGdiplusStartupInput;
begin
  if GdipFinalized then
  begin
    Result := False;
    Exit;
  end;
  if GdipLib = 0 then
  begin
    GdipLib := LoadLibrary('gdiplus.dll');
    if GdipLib <> 0 then
    begin
      @GdiplusStartup := GetProcAddress(GdipLib, 'GdiplusStartup');
      @GdiplusShutdown := GetProcAddress(GdipLib, 'GdiplusShutdown');
      @GdipCreateFromHDC := GetProcAddress(GdipLib, 'GdipCreateFromHDC');
      @GdipDeleteGraphics := GetProcAddress(GdipLib, 'GdipDeleteGraphics');
      @GdipSetSmoothingMode := GetProcAddress(GdipLib, 'GdipSetSmoothingMode');
      @GdipSetPixelOffsetMode := GetProcAddress(GdipLib, 'GdipSetPixelOffsetMode');
      @GdipCreatePath := GetProcAddress(GdipLib, 'GdipCreatePath');
      @GdipDeletePath := GetProcAddress(GdipLib, 'GdipDeletePath');
      @GdipStartPathFigure := GetProcAddress(GdipLib, 'GdipStartPathFigure');
      @GdipClosePathFigure := GetProcAddress(GdipLib, 'GdipClosePathFigure');
      @GdipAddPathLine := GetProcAddress(GdipLib, 'GdipAddPathLine');
      @GdipAddPathRectangle := GetProcAddress(GdipLib, 'GdipAddPathRectangle');
      @GdipAddPathEllipse := GetProcAddress(GdipLib, 'GdipAddPathEllipse');
      @GdipAddPathArc := GetProcAddress(GdipLib, 'GdipAddPathArc');
      @GdipAddPathBezier := GetProcAddress(GdipLib, 'GdipAddPathBezier');
      @GdipCreateSolidFill := GetProcAddress(GdipLib, 'GdipCreateSolidFill');
      @GdipCreateLineBrushFromRect := GetProcAddress(GdipLib, 'GdipCreateLineBrushFromRect');
      @GdipDeleteBrush := GetProcAddress(GdipLib, 'GdipDeleteBrush');
      @GdipCreatePen1 := GetProcAddress(GdipLib, 'GdipCreatePen1');
      @GdipDeletePen := GetProcAddress(GdipLib, 'GdipDeletePen');
      @GdipSetPenLineCap197819 := GetProcAddress(GdipLib, 'GdipSetPenLineCap197819');
      @GdipSetPenLineJoin := GetProcAddress(GdipLib, 'GdipSetPenLineJoin');
      @GdipFillPath := GetProcAddress(GdipLib, 'GdipFillPath');
      @GdipDrawPath := GetProcAddress(GdipLib, 'GdipDrawPath');
      @GdipCreateBitmapFromFile := GetProcAddress(GdipLib, 'GdipCreateBitmapFromFile');
      @GdipCreateBitmapFromStream := GetProcAddress(GdipLib, 'GdipCreateBitmapFromStream');
      @GdipCreateHBITMAPFromBitmap := GetProcAddress(GdipLib, 'GdipCreateHBITMAPFromBitmap');
      @GdipDisposeImage := GetProcAddress(GdipLib, 'GdipDisposeImage');
      @GdipSetInterpolationMode := GetProcAddress(GdipLib, 'GdipSetInterpolationMode');
      @GdipCreateBitmapFromScan0 := GetProcAddress(GdipLib, 'GdipCreateBitmapFromScan0');
      @GdipCreateImageAttributes := GetProcAddress(GdipLib, 'GdipCreateImageAttributes');
      @GdipDisposeImageAttributes := GetProcAddress(GdipLib, 'GdipDisposeImageAttributes');
      @GdipSetImageAttributesWrapMode := GetProcAddress(GdipLib, 'GdipSetImageAttributesWrapMode');
      @GdipDrawImageRectRectI := GetProcAddress(GdipLib, 'GdipDrawImageRectRectI');

      if Assigned(GdiplusStartup) and Assigned(GdipCreateFromHDC) and
         Assigned(GdipCreatePath) and Assigned(GdipFillPath) then
      begin
        FillChar(Input, SizeOf(Input), 0);
        Input.GdiplusVersion := 1;
        if GdiplusStartup(GdipToken, Input, nil) = 0 then
          GdipReady := True;
      end;
    end;
  end;
  Result := GdipReady;
end;

function ColorToARGB(AColor: TColor; AAlpha: Byte = 255): ARGB;
var
  C: Longint;
begin
  C := ColorToRGB(AColor);
  Result := (ARGB(AAlpha) shl 24) or
            (ARGB(GetRValue(C)) shl 16) or
            (ARGB(GetGValue(C)) shl 8) or
            ARGB(GetBValue(C));
end;

function CreateRoundRectPathGdip(const ARect: TRect; ARadius: Integer): PGpPath;
var
  X, Y, W, H, D: Single;
begin
  Result := nil;
  if GdipCreatePath(0, Result) <> 0 then
  begin
    Result := nil;
    Exit;
  end;
  X := ARect.Left + 0.5;
  Y := ARect.Top + 0.5;
  W := (ARect.Right - ARect.Left) - 1.5;
  H := (ARect.Bottom - ARect.Top) - 1.5;
  if W < 1 then W := 1;
  if H < 1 then H := 1;
  D := ARadius * 2;
  if D > W then D := W;
  if D > H then D := H;

  if D <= 1 then
  begin
    GdipAddPathArc(Result, X, Y, 1, 1, 180, 90);
    GdipAddPathArc(Result, X + W - 1, Y, 1, 1, 270, 90);
    GdipAddPathArc(Result, X + W - 1, Y + H - 1, 1, 1, 0, 90);
    GdipAddPathArc(Result, X, Y + H - 1, 1, 1, 90, 90);
  end
  else
  begin
    GdipAddPathArc(Result, X, Y, D, D, 180, 90);
    GdipAddPathArc(Result, X + W - D, Y, D, D, 270, 90);
    GdipAddPathArc(Result, X + W - D, Y + H - D, D, D, 0, 90);
    GdipAddPathArc(Result, X, Y + H - D, D, D, 90, 90);
  end;
  GdipClosePathFigure(Result);
end;

procedure DrawSmoothRoundRectFallbackGdi(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  AFillColor, ABorderColor: TColor; ABorderWidth: Integer);
begin
  if AFillColor <> clNone then
  begin
    ACanvas.Brush.Color := AFillColor;
    ACanvas.Brush.Style := bsSolid;
  end
  else
    ACanvas.Brush.Style := bsClear;

  if (ABorderColor <> clNone) and (ABorderWidth > 0) then
  begin
    ACanvas.Pen.Color := ABorderColor;
    ACanvas.Pen.Width := ABorderWidth;
    ACanvas.Pen.Style := psSolid;
  end
  else
    ACanvas.Pen.Style := psClear;

  ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom, ARadius * 2, ARadius * 2);
end;

procedure DrawSmoothRoundRectGdip(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  AFillColor, ABorderColor: TColor; ABorderWidth: Integer = 1);
var
  G: PGpGraphics;
  Path: PGpPath;
  Brush: PGpBrush;
  Pen: PGpPen;
begin
  if InitGdiPlus then
  begin
    if GdipCreateFromHDC(ACanvas.Handle, G) = 0 then
    try
      GdipSetSmoothingMode(G, 4); { SmoothingModeAntiAlias }
      Path := CreateRoundRectPathGdip(ARect, ARadius);
      if Path <> nil then
      try
        if AFillColor <> clNone then
        begin
          if GdipCreateSolidFill(ColorToARGB(AFillColor, 255), Brush) = 0 then
          try
            GdipFillPath(G, Brush, Path);
          finally
            GdipDeleteBrush(Brush);
          end;
        end;

        if (ABorderColor <> clNone) and (ABorderWidth > 0) then
        begin
          if GdipCreatePen1(ColorToARGB(ABorderColor, 255), ABorderWidth, 2, Pen) = 0 then
          try
            GdipDrawPath(G, Pen, Path);
          finally
            GdipDeletePen(Pen);
          end;
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  DrawSmoothRoundRectFallbackGdi(ACanvas, ARect, ARadius, AFillColor, ABorderColor, ABorderWidth);
end;

procedure DrawSmoothRoundRectGradientGdip(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  ATopColor, ABottomColor, ABorderColor: TColor; ABorderWidth: Integer = 1);
var
  G: PGpGraphics;
  Path: PGpPath;
  Brush: PGpBrush;
  Pen: PGpPen;
  GradR: TGpRectF;
begin
  if (ATopColor = ABottomColor) or (ATopColor = clNone) or (ABottomColor = clNone) then
  begin
    if ATopColor <> clNone then
      DrawSmoothRoundRectGdip(ACanvas, ARect, ARadius, ATopColor, ABorderColor, ABorderWidth)
    else
      DrawSmoothRoundRectGdip(ACanvas, ARect, ARadius, ABottomColor, ABorderColor, ABorderWidth);
    Exit;
  end;

  if InitGdiPlus and Assigned(GdipCreateLineBrushFromRect) then
  begin
    if GdipCreateFromHDC(ACanvas.Handle, G) = 0 then
    try
      GdipSetSmoothingMode(G, 4);
      Path := CreateRoundRectPathGdip(ARect, ARadius);
      if Path <> nil then
      try
        GradR.X := ARect.Left;
        GradR.Y := ARect.Top;
        GradR.Width := Max(2, ARect.Right - ARect.Left);
        GradR.Height := Max(2, ARect.Bottom - ARect.Top);
        if GdipCreateLineBrushFromRect(@GradR, ColorToARGB(ATopColor, 255),
             ColorToARGB(ABottomColor, 255), 1 { LinearGradientModeVertical },
             3 { WrapModeTileFlipXY }, Brush) = 0 then
        try
          GdipFillPath(G, Brush, Path);
        finally
          GdipDeleteBrush(Brush);
        end;

        if (ABorderColor <> clNone) and (ABorderWidth > 0) then
        begin
          if GdipCreatePen1(ColorToARGB(ABorderColor, 255), ABorderWidth, 2, Pen) = 0 then
          try
            GdipDrawPath(G, Pen, Path);
          finally
            GdipDeletePen(Pen);
          end;
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  DrawSmoothRoundRectFallbackGdi(ACanvas, ARect, ARadius, ABottomColor, ABorderColor, ABorderWidth);
end;

procedure DrawChevronDownGdip(ACanvas: TCanvas; CX, CY, HalfW: Single;
  AColor: TColor; AStrokeWidth: Single = 1.8);
var
  G: PGpGraphics;
  Path: PGpPath;
  Pen: PGpPen;
  HalfH: Single;
begin
  HalfH := HalfW * 0.55;
  if InitGdiPlus then
  begin
    if GdipCreateFromHDC(ACanvas.Handle, G) = 0 then
    try
      GdipSetSmoothingMode(G, 4);
      if Assigned(GdipSetPixelOffsetMode) then
        GdipSetPixelOffsetMode(G, 2);
      if GdipCreatePath(0, Path) = 0 then
      try
        GdipStartPathFigure(Path);
        GdipAddPathLine(Path, CX - HalfW, CY - HalfH, CX, CY + HalfH);
        GdipAddPathLine(Path, CX, CY + HalfH, CX + HalfW, CY - HalfH);
        if GdipCreatePen1(ColorToARGB(AColor, 255), AStrokeWidth, 2, Pen) = 0 then
        try
          if Assigned(GdipSetPenLineCap197819) then
            GdipSetPenLineCap197819(Pen, 2, 2, 2);
          if Assigned(GdipSetPenLineJoin) then
            GdipSetPenLineJoin(Pen, 2);
          GdipDrawPath(G, Pen, Path);
        finally
          GdipDeletePen(Pen);
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  ACanvas.Pen.Color := AColor;
  ACanvas.Pen.Width := Max(1, Round(AStrokeWidth));
  ACanvas.Pen.Style := psSolid;
  ACanvas.MoveTo(Round(CX - HalfW), Round(CY - HalfH));
  ACanvas.LineTo(Round(CX), Round(CY + HalfH));
  ACanvas.LineTo(Round(CX + HalfW), Round(CY - HalfH));
end;

function LoadImageGdip(const ACaminho: string; APicture: TPicture;
  ABackColor: TColor = clBlack): Boolean;
const
  MAX_MEM_IMG_BYTES = 64 * 1024 * 1024;
  READ_CHUNK_BYTES  = 512 * 1024;
var
  WPath: WideString;
  GpBmp: PGpBitmap;
  HBmp: HBITMAP;
  hFile: THandle;
  FileSizeLo, FileSizeHi, Remaining, ToRead, GotBytes: DWORD;
  HMem: HGLOBAL;
  PData: PByte;
  Stm: IStream;
  ReadOk: Boolean;
begin
  Result := False;
  if (APicture = nil) or (Trim(ACaminho) = '') then Exit;

  if InitGdiPlus and Assigned(GdipCreateHBITMAPFromBitmap) and Assigned(GdipDisposeImage) then
  begin
    WPath := WideString(ACaminho);

    { Caminho preferencial: leitura sequencial unica para RAM + fechamento imediato do handle
      antes da decodificacao GDI+ (evita lock/oplock break e leituras fragmentadas em SMB/NAS). }
    if Assigned(GdipCreateBitmapFromStream) then
    begin
      hFile := CreateFileW(PWideChar(WPath), GENERIC_READ,
        FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
        OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, 0);
      if hFile <> INVALID_HANDLE_VALUE then
      begin
        FileSizeHi := 0;
        FileSizeLo := GetFileSize(hFile, @FileSizeHi);
        if (FileSizeLo <> INVALID_FILE_SIZE) and (FileSizeHi = 0) and
           (FileSizeLo > 0) and (FileSizeLo <= MAX_MEM_IMG_BYTES) then
        begin
          HMem := GlobalAlloc(GMEM_MOVEABLE, FileSizeLo);
          if HMem <> 0 then
          begin
            ReadOk := False;
            PData := GlobalLock(HMem);
            if PData <> nil then
            try
              Remaining := FileSizeLo;
              ReadOk := True;
              while Remaining > 0 do
              begin
                if Remaining > READ_CHUNK_BYTES then
                  ToRead := READ_CHUNK_BYTES
                else
                  ToRead := Remaining;
                GotBytes := 0;
                if (not ReadFile(hFile, PData^, ToRead, GotBytes, nil)) or (GotBytes = 0) then
                begin
                  ReadOk := False;
                  Break;
                end;
                Inc(PData, GotBytes);
                Dec(Remaining, GotBytes);
              end;
            finally
              GlobalUnlock(HMem);
            end;
            CloseHandle(hFile);
            hFile := INVALID_HANDLE_VALUE;

            if ReadOk then
            begin
              Stm := nil;
              if Succeeded(CreateStreamOnHGlobal(HMem, True, Stm)) and (Stm <> nil) then
              begin
                HMem := 0; { IStream assume a posse e libera HGlobal ao soltar }
                try
                  GpBmp := nil;
                  if (GdipCreateBitmapFromStream(Stm, GpBmp) = 0) and (GpBmp <> nil) then
                  try
                    HBmp := 0;
                    if (GdipCreateHBITMAPFromBitmap(GpBmp, HBmp, ColorToARGB(ABackColor, 255)) = 0) and
                       (HBmp <> 0) then
                    begin
                      APicture.Bitmap.Handle := HBmp;
                      Result := True;
                      Exit;
                    end;
                  finally
                    GdipDisposeImage(GpBmp);
                  end;
                finally
                  Stm := nil;
                end;
              end;
            end;
            if HMem <> 0 then
              GlobalFree(HMem);
          end;
        end;
        if hFile <> INVALID_HANDLE_VALUE then
          CloseHandle(hFile);
      end
      else
        Exit; { Arquivo inexistente ou inacessivel }
    end;

    { Fallback direto por arquivo (somente se > 64MB ou sem GdipCreateBitmapFromStream) }
    if Assigned(GdipCreateBitmapFromFile) then
    begin
      GpBmp := nil;
      if (GdipCreateBitmapFromFile(PWideChar(WPath), GpBmp) = 0) and (GpBmp <> nil) then
      try
        HBmp := 0;
        if (GdipCreateHBITMAPFromBitmap(GpBmp, HBmp, ColorToARGB(ABackColor, 255)) = 0) and
           (HBmp <> 0) then
        begin
          APicture.Bitmap.Handle := HBmp;
          Result := True;
          Exit;
        end;
      finally
        GdipDisposeImage(GpBmp);
      end;
    end;
  end;

  if GetFileAttributesW(PWideChar(WideString(ACaminho))) = DWORD(-1) then Exit;
  try
    APicture.LoadFromFile(ACaminho);
    Result := True;
  except
    Result := False;
  end;
end;

function DrawScan0SmoothBicubicGdip(ADC: HDC; ADestW, ADestH: Integer;
  ASrcBits: Pointer; ASrcW, ASrcH, ASrcStride: Integer): Boolean;
const
  PixelFormat32bppRGB = $00022009;
  InterpolationModeHighQualityBicubic = 7;
  PixelOffsetModeHalf = 4;
  WrapModeTileFlipXY = 3;
  UnitPixel = 2;
var
  G: PGpGraphics;
  GpBmp: PGpBitmap;
  Attr: Pointer;
begin
  Result := False;
  if (ADC = 0) or (ADestW <= 0) or (ADestH <= 0) or (ASrcBits = nil) or
     (ASrcW < 2) or (ASrcH < 2) or (ASrcStride <= 0) then Exit;
  if not InitGdiPlus then Exit;
  if (not Assigned(GdipCreateFromHDC)) or (not Assigned(GdipDeleteGraphics)) or
     (not Assigned(GdipSetInterpolationMode)) or (not Assigned(GdipSetPixelOffsetMode)) or
     (not Assigned(GdipCreateBitmapFromScan0)) or (not Assigned(GdipDrawImageRectRectI)) or
     (not Assigned(GdipDisposeImage)) then
    Exit;

  G := nil;
  if GdipCreateFromHDC(ADC, G) <> 0 then Exit;
  try
    GdipSetInterpolationMode(G, InterpolationModeHighQualityBicubic);
    GdipSetPixelOffsetMode(G, PixelOffsetModeHalf);
    GpBmp := nil;
    if (GdipCreateBitmapFromScan0(ASrcW, ASrcH, ASrcStride, PixelFormat32bppRGB, ASrcBits, GpBmp) = 0) and
       (GpBmp <> nil) then
    try
      Attr := nil;
      if Assigned(GdipCreateImageAttributes) and Assigned(GdipDisposeImageAttributes) and
         Assigned(GdipSetImageAttributesWrapMode) then
      begin
        if GdipCreateImageAttributes(Attr) = 0 then
          GdipSetImageAttributesWrapMode(Attr, WrapModeTileFlipXY, 0, False);
      end;
      try
        Result := GdipDrawImageRectRectI(
          G, GpBmp, 0, 0, ADestW, ADestH, 0, 0, ASrcW, ASrcH,
          UnitPixel, Attr, nil, nil
        ) = 0;
      finally
        if (Attr <> nil) and Assigned(GdipDisposeImageAttributes) then
          GdipDisposeImageAttributes(Attr);
      end;
    finally
      GdipDisposeImage(GpBmp);
    end;
  finally
    GdipDeleteGraphics(G);
  end;
end;

{ Desenho vetorial escalavel (viewBox 0..24) em Estilo B Duotone / Estilo A Linear }

procedure BuildIconPaths(FillP, StrokeP: PGpPath; AKind: TWebIconKind; OX, OY, S: Single);

  function X(U: Single): Single;
  begin
    Result := OX + U * S;
  end;

  function Y(V: Single): Single;
  begin
    Result := OY + V * S;
  end;

  procedure Seg(P: PGpPath; X1, Y1, X2, Y2: Single);
  begin
    if P = nil then Exit;
    GdipStartPathFigure(P);
    GdipAddPathLine(P, X(X1), Y(Y1), X(X2), Y(Y2));
  end;

  procedure Poly(P: PGpPath; const Pts: array of Single; Closed: Boolean);
  var
    I: Integer;
  begin
    if (P = nil) or (Length(Pts) < 4) then Exit;
    GdipStartPathFigure(P);
    I := 0;
    while I + 3 <= High(Pts) do
    begin
      GdipAddPathLine(P, X(Pts[I]), Y(Pts[I + 1]), X(Pts[I + 2]), Y(Pts[I + 3]));
      Inc(I, 2);
    end;
    if Closed then
      GdipClosePathFigure(P);
  end;

  procedure RBox(P: PGpPath; RX, RY, RW, RH: Single);
  begin
    if P = nil then Exit;
    GdipStartPathFigure(P);
    GdipAddPathRectangle(P, X(RX), Y(RY), RW * S, RH * S);
  end;

  procedure RoundBox(P: PGpPath; RX, RY, RW, RH, RR: Single);
  var
    D, LeftX, TopY, Wpx, Hpx: Single;
  begin
    if P = nil then Exit;
    LeftX := X(RX);
    TopY := Y(RY);
    Wpx := RW * S;
    Hpx := RH * S;
    D := RR * 2 * S;
    if D > Wpx then D := Wpx;
    if D > Hpx then D := Hpx;
    GdipStartPathFigure(P);
    if D <= 0.8 then
      GdipAddPathRectangle(P, LeftX, TopY, Wpx, Hpx)
    else
    begin
      GdipAddPathArc(P, LeftX, TopY, D, D, 180, 90);
      GdipAddPathArc(P, LeftX + Wpx - D, TopY, D, D, 270, 90);
      GdipAddPathArc(P, LeftX + Wpx - D, TopY + Hpx - D, D, D, 0, 90);
      GdipAddPathArc(P, LeftX, TopY + Hpx - D, D, D, 90, 90);
      GdipClosePathFigure(P);
    end;
  end;

  procedure Circle(P: PGpPath; CX, CY, R: Single);
  begin
    if P = nil then Exit;
    GdipStartPathFigure(P);
    GdipAddPathEllipse(P, X(CX - R), Y(CY - R), R * 2 * S, R * 2 * S);
  end;

  procedure ArcSpan(P: PGpPath; RX, RY, RW, RH, StartAng, SweepAng: Single);
  begin
    if P = nil then Exit;
    GdipStartPathFigure(P);
    GdipAddPathArc(P, X(RX), Y(RY), RW * S, RH * S, StartAng, SweepAng);
  end;

  procedure Curve4(P: PGpPath; X1, Y1, X2, Y2, X3, Y3, X4, Y4: Single);
  begin
    if P = nil then Exit;
    GdipStartPathFigure(P);
    GdipAddPathBezier(P, X(X1), Y(Y1), X(X2), Y(Y2), X(X3), Y(Y3), X(X4), Y(Y4));
  end;

  procedure BuildGear;
  var
    I, Teeth: Integer;
    Ang0, Ang1, Ang2, Ang3, RIn, ROut, StepA: Single;
  begin
    { Anel preenchido via Alternate fill rule: externo + furo central }
    Circle(FillP, 12, 12, 7.6);
    Circle(FillP, 12, 12, 3.0);

    Circle(StrokeP, 12, 12, 3.0);
    Teeth := 8;
    RIn := 6.6;
    ROut := 9.4;
    StepA := (2 * Pi) / Teeth;
    GdipStartPathFigure(StrokeP);
    for I := 0 to Teeth - 1 do
    begin
      Ang0 := I * StepA;
      Ang1 := Ang0 + StepA * 0.22;
      Ang2 := Ang0 + StepA * 0.48;
      Ang3 := Ang0 + StepA * 0.72;
      GdipAddPathLine(StrokeP,
        X(12 + RIn * Cos(Ang0)),  Y(12 + RIn * Sin(Ang0)),
        X(12 + ROut * Cos(Ang1)), Y(12 + ROut * Sin(Ang1)));
      GdipAddPathLine(StrokeP,
        X(12 + ROut * Cos(Ang1)), Y(12 + ROut * Sin(Ang1)),
        X(12 + ROut * Cos(Ang2)), Y(12 + ROut * Sin(Ang2)));
      GdipAddPathLine(StrokeP,
        X(12 + ROut * Cos(Ang2)), Y(12 + ROut * Sin(Ang2)),
        X(12 + RIn * Cos(Ang3)),  Y(12 + RIn * Sin(Ang3)));
      GdipAddPathLine(StrokeP,
        X(12 + RIn * Cos(Ang3)),  Y(12 + RIn * Sin(Ang3)),
        X(12 + RIn * Cos(Ang0 + StepA)), Y(12 + RIn * Sin(Ang0 + StepA)));
    end;
    GdipClosePathFigure(StrokeP);
  end;

begin
  case AKind of
    wikHome:
      begin
        Poly(FillP, [5, 10.2, 12, 4.2, 19, 10.2, 19, 20.5, 14, 20.5, 14, 14, 10, 14, 10, 20.5, 5, 20.5], True);
        Poly(StrokeP, [3, 10.5, 12, 3, 21, 10.5], False);
        Poly(StrokeP, [5, 9.5, 5, 20.5, 10, 20.5, 10, 14, 14, 14, 14, 20.5, 19, 20.5, 19, 9.5], False);
      end;

    wikGrid:
      begin
        RoundBox(FillP, 3, 3, 7.5, 7.5, 1.5);
        RoundBox(FillP, 13.5, 3, 7.5, 7.5, 1.5);
        RoundBox(FillP, 3, 13.5, 7.5, 7.5, 1.5);
        RoundBox(FillP, 13.5, 13.5, 7.5, 7.5, 1.5);
        RoundBox(StrokeP, 3, 3, 7.5, 7.5, 1.5);
        RoundBox(StrokeP, 13.5, 3, 7.5, 7.5, 1.5);
        RoundBox(StrokeP, 3, 13.5, 7.5, 7.5, 1.5);
        RoundBox(StrokeP, 13.5, 13.5, 7.5, 7.5, 1.5);
      end;

    wikMusic:
      begin
        Circle(FillP, 6.2, 18, 2.9);
        Circle(FillP, 17.8, 16, 2.9);
        Poly(FillP, [9, 5, 20.5, 3, 20.5, 7, 9, 9], True);
        Poly(StrokeP, [9, 18, 9, 5, 20.5, 3, 20.5, 16], False);
        Seg(StrokeP, 9, 8.6, 20.5, 6.6);
        Circle(StrokeP, 6.2, 18, 2.9);
        Circle(StrokeP, 17.8, 16, 2.9);
      end;

    wikHymnBook:
      begin
        RoundBox(FillP, 4.5, 2.5, 15, 16, 2);
        Poly(StrokeP, [4.5, 19.5, 4.5, 4.5, 6.5, 2.5, 19.5, 2.5, 19.5, 21.5, 6.5, 21.5, 4.5, 19.5], False);
        Seg(StrokeP, 6.5, 17.5, 19.5, 17.5);
        Poly(StrokeP, [10, 12.5, 10, 7.5, 15.5, 6.5, 15.5, 11.5], False);
        Circle(StrokeP, 8.8, 12.6, 1.4);
        Circle(StrokeP, 14.3, 11.6, 1.4);
      end;

    wikBookOpen:
      begin
        Poly(FillP, [2, 4.5, 9, 4.5, 12, 7.2, 12, 19.8, 9.2, 17.8, 2, 17.8], True);
        Poly(FillP, [22, 4.5, 15, 4.5, 12, 7.2, 12, 19.8, 14.8, 17.8, 22, 17.8], True);
        Poly(StrokeP, [12, 7.2, 9.2, 4.5, 2, 4.5, 2, 18, 9.5, 18, 12, 20, 14.5, 18, 22, 18, 22, 4.5, 14.8, 4.5, 12, 7.2], False);
        Seg(StrokeP, 12, 7.2, 12, 20);
        Seg(StrokeP, 5, 9, 8.8, 9);
        Seg(StrokeP, 15.2, 9, 19, 9);
      end;

    wikBibleCross:
      begin
        RoundBox(FillP, 4, 2.5, 16, 19, 2);
        RoundBox(StrokeP, 4, 2.5, 16, 19, 2);
        Seg(StrokeP, 12, 6.8, 12, 16);
        Seg(StrokeP, 8.5, 10, 15.5, 10);
      end;

    wikFilm:
      begin
        RoundBox(FillP, 2, 4, 20, 16, 2.2);
        RoundBox(StrokeP, 2, 4, 20, 16, 2.2);
        Seg(StrokeP, 7, 4, 7, 20);
        Seg(StrokeP, 17, 4, 17, 20);
        Seg(StrokeP, 2, 8, 7, 8);
        Seg(StrokeP, 2, 12, 22, 12);
        Seg(StrokeP, 2, 16, 7, 16);
        Seg(StrokeP, 17, 8, 22, 8);
        Seg(StrokeP, 17, 16, 22, 16);
      end;

    wikPlayMedia:
      begin
        Poly(FillP, [7, 4.5, 19, 12, 7, 19.5], True);
        Poly(StrokeP, [7, 4.5, 19, 12, 7, 19.5], True);
      end;

    wikNotePen:
      begin
        Poly(FillP, [16.5, 3.5, 20.5, 7.5, 7.5, 20.5, 3, 21, 3.5, 16.5], True);
        Seg(StrokeP, 12, 20.5, 21, 20.5);
        Poly(StrokeP, [16.5, 3.5, 20.5, 7.5, 7.5, 20.5, 3, 21, 3.5, 16.5], True);
        Seg(StrokeP, 14.2, 5.8, 18.2, 9.8);
      end;

    wikClipboardStar:
      begin
        RoundBox(FillP, 5, 4, 14, 17, 2);
        RoundBox(StrokeP, 5, 4, 14, 17, 2);
        Poly(StrokeP, [9, 4, 9, 2, 15, 2, 15, 4], False);
        Seg(StrokeP, 9, 10.5, 15, 10.5);
        Seg(StrokeP, 9, 14.5, 13.5, 14.5);
      end;

    wikGear:
      BuildGear;

    wikSliders:
      begin
        RBox(FillP, 2, 11.5, 4, 4);
        RBox(FillP, 10, 6.5, 4, 4);
        RBox(FillP, 18, 13.5, 4, 4);
        Seg(StrokeP, 4, 21, 4, 15.5);
        Seg(StrokeP, 4, 11.5, 4, 3);
        Seg(StrokeP, 2, 13.5, 6, 13.5);
        Seg(StrokeP, 12, 21, 12, 10.5);
        Seg(StrokeP, 12, 6.5, 12, 3);
        Seg(StrokeP, 10, 8.5, 14, 8.5);
        Seg(StrokeP, 20, 21, 20, 17.5);
        Seg(StrokeP, 20, 13.5, 20, 3);
        Seg(StrokeP, 18, 15.5, 22, 15.5);
      end;

    wikSearch:
      begin
        Circle(FillP, 10.5, 10.5, 6.5);
        Circle(StrokeP, 10.5, 10.5, 6.5);
        Seg(StrokeP, 15.3, 15.3, 21, 21);
      end;

    wikSparkles, wikBrainAi:
      begin
        Poly(FillP, [11.5, 2.5, 14, 9.5, 21, 12, 14, 14.5, 11.5, 21.5, 9, 14.5, 2, 12, 9, 9.5], True);
        Poly(StrokeP, [11.5, 2.5, 14, 9.5, 21, 12, 14, 14.5, 11.5, 21.5, 9, 14.5, 2, 12, 9, 9.5], True);
        Seg(StrokeP, 19.5, 3, 19.5, 6.5);
        Seg(StrokeP, 17.8, 4.75, 21.2, 4.75);
      end;

    wikLayers:
      begin
        Poly(FillP, [12, 3, 22, 8, 12, 13, 2, 8], True);
        Poly(StrokeP, [12, 3, 22, 8, 12, 13, 2, 8], True);
        Poly(StrokeP, [2, 12.5, 12, 17.5, 22, 12.5], False);
        Poly(StrokeP, [2, 17, 12, 22, 22, 17], False);
      end;

    wikCast:
      begin
        RoundBox(FillP, 2.5, 4, 19.5, 15.5, 2);
        Poly(StrokeP, [2.5, 8.5, 2.5, 5.5, 4, 4, 20.5, 4, 22, 5.5, 22, 18, 20.5, 19.5, 14.5, 19.5], False);
        ArcSpan(StrokeP, -3, 14.5, 10, 10, 270, 90);
        ArcSpan(StrokeP, -7, 10.5, 18, 18, 270, 90);
        Circle(StrokeP, 3, 19, 0.9);
      end;

    wikMonitorPlay:
      begin
        RoundBox(FillP, 2, 3.5, 20, 13.5, 2);
        RoundBox(StrokeP, 2, 3.5, 20, 13.5, 2);
        Poly(StrokeP, [10, 7.2, 15.2, 10.2, 10, 13.2], True);
        Seg(StrokeP, 12, 17, 12, 20.5);
        Seg(StrokeP, 8, 20.5, 16, 20.5);
      end;

    wikEyeOff, wikMoonOff:
      begin
        GdipStartPathFigure(FillP);
        GdipAddPathBezier(FillP, X(2), Y(12), X(6.5), Y(5), X(17.5), Y(5), X(22), Y(12));
        GdipAddPathBezier(FillP, X(22), Y(12), X(17.5), Y(19), X(6.5), Y(19), X(2), Y(12));
        GdipClosePathFigure(FillP);

        Curve4(StrokeP, 2, 12, 6.5, 5, 17.5, 5, 22, 12);
        Curve4(StrokeP, 22, 12, 17.5, 19, 6.5, 19, 2, 12);
        Circle(StrokeP, 12, 12, 2.4);
        Seg(StrokeP, 3, 3, 21, 21);
      end;

    wikSlides:
      begin
        RoundBox(FillP, 2.5, 4, 19, 12.5, 2);
        RoundBox(StrokeP, 2.5, 4, 19, 12.5, 2);
        Seg(StrokeP, 12, 16.5, 12, 20.5);
        Seg(StrokeP, 8, 20.5, 16, 20.5);
        Seg(StrokeP, 7, 8.8, 17, 8.8);
        Seg(StrokeP, 7, 12.2, 13, 12.2);
      end;

    wikPrinter:
      begin
        RoundBox(FillP, 2.5, 9, 19, 8.5, 2);
        Poly(StrokeP, [6.5, 9, 6.5, 3, 17.5, 3, 17.5, 9], False);
        RoundBox(StrokeP, 2.5, 9, 19, 8.5, 2);
        RBox(StrokeP, 6.5, 14, 11, 7);
      end;

    wikDocText:
      begin
        Poly(FillP, [5, 2.5, 14, 2.5, 19, 7.5, 19, 21.5, 5, 21.5], True);
        Poly(StrokeP, [5, 2.5, 14, 2.5, 19, 7.5, 19, 21.5, 5, 21.5], True);
        Poly(StrokeP, [14, 2.5, 14, 7.5, 19, 7.5], False);
        Seg(StrokeP, 8.5, 12.5, 15.5, 12.5);
        Seg(StrokeP, 8.5, 16.5, 14, 16.5);
      end;

    wikPlusCircle:
      begin
        Circle(FillP, 12, 12, 9);
        Circle(StrokeP, 12, 12, 9);
        Seg(StrokeP, 12, 8, 12, 16);
        Seg(StrokeP, 8, 12, 16, 12);
      end;

    wikCheckSave:
      begin
        Poly(FillP, [4, 3, 16, 3, 20, 7, 20, 20.5, 4, 20.5], True);
        Poly(StrokeP, [4, 3, 16, 3, 20, 7, 20, 20.5, 4, 20.5], True);
        RBox(StrokeP, 7.5, 13.5, 9, 7);
        RBox(StrokeP, 7.5, 3, 7.5, 5);
      end;

    wikTrash:
      begin
        Poly(FillP, [5, 6.5, 19, 6.5, 17.8, 20.5, 6.2, 20.5], True);
        Seg(StrokeP, 3, 6.5, 21, 6.5);
        Poly(StrokeP, [8.5, 6.5, 8.5, 3.5, 15.5, 3.5, 15.5, 6.5], False);
        Poly(StrokeP, [5, 6.5, 6.2, 20.5, 17.8, 20.5, 19, 6.5], False);
        Seg(StrokeP, 10, 10.5, 10, 16.5);
        Seg(StrokeP, 14, 10.5, 14, 16.5);
      end;

    wikRefresh:
      begin
        Circle(FillP, 12, 12, 8.5);
        ArcSpan(StrokeP, 3.5, 3.5, 17, 17, -25, 295);
        Poly(StrokeP, [20.5, 3.5, 20.5, 9.2, 14.8, 9.2], False);
      end;

    wikCloseTab:
      begin
        RoundBox(FillP, 3, 4, 18, 16, 2.4);
        RoundBox(StrokeP, 3, 4, 18, 16, 2.4);
        Seg(StrokeP, 9.2, 9.2, 14.8, 14.8);
        Seg(StrokeP, 14.8, 9.2, 9.2, 14.8);
      end;

    wikLogout:
      begin
        RBox(FillP, 3.5, 3.5, 6.5, 17);
        Poly(StrokeP, [10, 3.5, 3.5, 3.5, 3.5, 20.5, 10, 20.5], False);
        Seg(StrokeP, 9.5, 12, 20.5, 12);
        Poly(StrokeP, [15.8, 7.2, 20.5, 12, 15.8, 16.8], False);
      end;

    wikUsers:
      begin
        Circle(FillP, 9.2, 7.5, 3.5);
        Poly(FillP, [2.5, 20, 4.5, 15, 9.2, 13.8, 14, 15, 16, 20], True);
        Circle(StrokeP, 9.2, 7.5, 3.5);
        ArcSpan(StrokeP, 2.5, 14, 13.5, 12, 180, 180);
        ArcSpan(StrokeP, 14, 4, 5, 6.8, -80, 160);
        ArcSpan(StrokeP, 16, 14.5, 5.5, 10, 270, 90);
      end;

    wikFolder:
      begin
        Poly(FillP, [2, 5, 9, 5, 11, 7.5, 22, 7.5, 22, 19.5, 2, 19.5], True);
        Poly(StrokeP, [2, 5, 9, 5, 11, 7.5, 22, 7.5, 22, 19.5, 2, 19.5], True);
      end;

    wikStopSquare:
      begin
        RoundBox(FillP, 5, 5, 14, 14, 2.4);
        RoundBox(StrokeP, 5, 5, 14, 14, 2.4);
      end;

    wikArrowLeft:
      begin
        Circle(FillP, 12, 12, 8.5);
        Poly(StrokeP, [14.5, 6.5, 8.5, 12, 14.5, 17.5], False);
      end;

    wikArrowRight:
      begin
        Circle(FillP, 12, 12, 8.5);
        Poly(StrokeP, [9.5, 6.5, 15.5, 12, 9.5, 17.5], False);
      end;

    wikArrowUp:
      begin
        Circle(FillP, 12, 12, 8.5);
        Seg(StrokeP, 12, 17, 12, 7);
        Poly(StrokeP, [7.5, 11.5, 12, 7, 16.5, 11.5], False);
      end;

    wikArrowDown:
      begin
        Circle(FillP, 12, 12, 8.5);
        Seg(StrokeP, 12, 7, 12, 17);
        Poly(StrokeP, [7.5, 12.5, 12, 17, 16.5, 12.5], False);
      end;

    wikCopy:
      begin
        RoundBox(FillP, 9, 9, 11, 11, 1.8);
        RoundBox(StrokeP, 9, 9, 11, 11, 1.8);
        Poly(StrokeP, [6, 15, 4, 15, 4, 4, 15, 4, 15, 6], False);
      end;

    wikEdit:
      begin
        Poly(FillP, [11.5, 14, 9, 15, 10, 12.5, 18.5, 4, 20, 5.5], True);
        Poly(StrokeP, [11, 4.5, 4.5, 4.5, 4.5, 19.5, 19.5, 19.5, 19.5, 13], False);
        Poly(StrokeP, [18.5, 3.5, 20.5, 5.5, 12, 14, 9, 15, 10, 12], True);
      end;

    wikImage:
      begin
        Poly(FillP, [3.5, 17.5, 8.5, 12, 12.5, 16, 16, 12.8, 20.5, 17.5, 20.5, 19.5, 3.5, 19.5], True);
        RoundBox(StrokeP, 3, 4, 18, 16, 2);
        Circle(StrokeP, 8.5, 9, 1.4);
        Poly(StrokeP, [3.5, 17.5, 8.5, 12, 12.5, 16, 16, 12.8, 20.5, 17.5], False);
      end;

    wikFilter:
      begin
        Poly(FillP, [3, 4.5, 21, 4.5, 14, 12.8, 14, 19, 10, 20.5, 10, 12.8], True);
        Poly(StrokeP, [3, 4.5, 21, 4.5, 14, 12.8, 14, 19, 10, 20.5, 10, 12.8], True);
      end;

    wikUser:
      begin
        Circle(FillP, 12, 8, 3.8);
        Circle(StrokeP, 12, 8, 3.8);
        GdipStartPathFigure(FillP);
        GdipAddPathBezier(FillP, X(5), Y(20), X(6.5), Y(14.5), X(17.5), Y(14.5), X(19), Y(20));
        GdipClosePathFigure(FillP);
        Curve4(StrokeP, 5, 20, 6.5, 14.5, 17.5, 14.5, 19, 20);
      end;

    wikLock:
      begin
        RoundBox(FillP, 5, 10.5, 14, 10, 2.2);
        RoundBox(StrokeP, 5, 10.5, 14, 10, 2.2);
        ArcSpan(StrokeP, 8.2, 4.2, 7.6, 12.5, 180, 180);
        Seg(StrokeP, 8.2, 10.5, 8.2, 10.2);
        Seg(StrokeP, 15.8, 10.5, 15.8, 10.2);
        Circle(StrokeP, 12, 15.5, 1.1);
      end;

    wikEye:
      begin
        GdipStartPathFigure(FillP);
        GdipAddPathBezier(FillP, X(2), Y(12), X(6.5), Y(5), X(17.5), Y(5), X(22), Y(12));
        GdipAddPathBezier(FillP, X(22), Y(12), X(17.5), Y(19), X(6.5), Y(19), X(2), Y(12));
        GdipClosePathFigure(FillP);
        Curve4(StrokeP, 2, 12, 6.5, 5, 17.5, 5, 22, 12);
        Curve4(StrokeP, 22, 12, 17.5, 19, 6.5, 19, 2, 12);
        Circle(StrokeP, 12, 12, 2.8);
      end;

    wikAlertTriangle:
      begin
        Poly(FillP, [12, 3.5, 21.2, 19.5, 2.8, 19.5], True);
        Poly(StrokeP, [12, 3.5, 21.2, 19.5, 2.8, 19.5], True);
        Seg(StrokeP, 12, 9.2, 12, 14.2);
        Circle(StrokeP, 12, 17.0, 0.7);
      end;

    wikAlertOctagon:
      begin
        Circle(FillP, 12, 12, 9.0);
        Circle(StrokeP, 12, 12, 9.0);
        Seg(StrokeP, 12, 7.6, 12, 13.6);
        Circle(StrokeP, 12, 16.8, 0.8);
      end;

    wikHelpCircle:
      begin
        Circle(FillP, 12, 12, 9.0);
        Circle(StrokeP, 12, 12, 9.0);
        ArcSpan(StrokeP, 9.2, 7.2, 5.6, 5.2, 180, 225);
        Seg(StrokeP, 12, 12.4, 12, 14.2);
        Circle(StrokeP, 12, 16.9, 0.7);
      end;

    wikInfoCircle:
      begin
        Circle(FillP, 12, 12, 9.0);
        Circle(StrokeP, 12, 12, 9.0);
        Seg(StrokeP, 12, 11, 12, 16.8);
        Circle(StrokeP, 12, 7.6, 0.75);
      end;

    wikCheckCircle:
      begin
        Circle(FillP, 12, 12, 9.0);
        Circle(StrokeP, 12, 12, 9.0);
        Poly(StrokeP, [8.2, 12.2, 10.9, 15.0, 16.4, 9.2], False);
      end;

    wikPause:
      begin
        RoundBox(FillP, 6.2, 5.5, 4.2, 13.0, 1.3);
        RoundBox(FillP, 13.6, 5.5, 4.2, 13.0, 1.3);
        RoundBox(StrokeP, 6.2, 5.5, 4.2, 13.0, 1.3);
        RoundBox(StrokeP, 13.6, 5.5, 4.2, 13.0, 1.3);
      end;
    wikCalendar:
      begin
        RoundBox(FillP, 3.2, 4.8, 17.6, 5.0, 1.8);
        RoundBox(FillP, 7.0, 13.0, 3.4, 3.2, 0.8);
        RoundBox(StrokeP, 3.2, 4.8, 17.6, 16.0, 2.4);
        Seg(StrokeP, 3.4, 9.8, 20.6, 9.8);
        Seg(StrokeP, 8.0, 2.6, 8.0, 6.4);
        Seg(StrokeP, 16.0, 2.6, 16.0, 6.4);
        RoundBox(StrokeP, 7.0, 13.0, 3.4, 3.2, 0.8);
        Seg(StrokeP, 13.2, 14.6, 16.8, 14.6);
      end;
  end;
end;

procedure DrawWebIcon(ACanvas: TCanvas; const ARect: TRect; AKind: TWebIconKind;
  AColor: TColor; AOnSolidBg: Boolean = False; AStyle: TWebIconStyle = wisDuotone);
var
  G: PGpGraphics;
  FillPath, StrokePath: PGpPath;
  Brush: PGpBrush;
  Pen: PGpPen;
  W, H, Side, OX, OY, S, PenW: Single;
  FillAlpha: Byte;
begin
  if (AKind = wikNone) or (AKind = wikAuto) or (AStyle = wisNone) then Exit;
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W < 8) or (H < 8) then Exit;

  Side := Min(W, H);
  S := Side / 24.0;
  OX := ARect.Left + (W - Side) * 0.5;
  OY := ARect.Top + (H - Side) * 0.5;
  PenW := Max(1.35, 1.85 * S);

  if AStyle = wisAuto then
    AStyle := wisDuotone;

  if AOnSolidBg then
    FillAlpha := 72  { ~28% }
  else
    FillAlpha := 52; { ~20% }

  if InitGdiPlus then
  begin
    if GdipCreateFromHDC(ACanvas.Handle, G) = 0 then
    try
      GdipSetSmoothingMode(G, 4); { SmoothingModeAntiAlias }
      if Assigned(GdipSetPixelOffsetMode) then
        GdipSetPixelOffsetMode(G, 2); { PixelOffsetModeHighQuality }

      if (GdipCreatePath(0, FillPath) = 0) and (GdipCreatePath(0, StrokePath) = 0) then
      try
        BuildIconPaths(FillPath, StrokePath, AKind, OX, OY, S);

        { Camada Duotone Suave (Estilo B) }
        if AStyle = wisDuotone then
        begin
          if GdipCreateSolidFill(ColorToARGB(AColor, FillAlpha), Brush) = 0 then
          try
            GdipFillPath(G, Brush, FillPath);
          finally
            GdipDeleteBrush(Brush);
          end;
        end;

        { Camada Linear / Contorno Nitido }
        if GdipCreatePen1(ColorToARGB(AColor, 255), PenW, 2, Pen) = 0 then
        try
          if Assigned(GdipSetPenLineCap197819) then
            GdipSetPenLineCap197819(Pen, 2, 2, 2); { LineCapRound }
          if Assigned(GdipSetPenLineJoin) then
            GdipSetPenLineJoin(Pen, 2); { LineJoinRound }
          GdipDrawPath(G, Pen, StrokePath);
        finally
          GdipDeletePen(Pen);
        end;
      finally
        if StrokePath <> nil then GdipDeletePath(StrokePath);
        if FillPath <> nil then GdipDeletePath(FillPath);
      end
      else
      begin
        if FillPath <> nil then GdipDeletePath(FillPath);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
  end;
end;

procedure DrawCircleGdip(ACanvas: TCanvas; CX, CY, R: Single;
  AFillColor, ABorderColor: TColor; ABorderWidth: Single = 1.0; AFillAlpha: Byte = 255);
var
  G: PGpGraphics;
  Path: PGpPath;
  Brush: PGpBrush;
  Pen: PGpPen;
begin
  if R <= 0.5 then Exit;

  if InitGdiPlus and (GdipCreateFromHDC(ACanvas.Handle, G) = 0) then
  begin
    try
      GdipSetSmoothingMode(G, 4);
      if Assigned(GdipSetPixelOffsetMode) then
        GdipSetPixelOffsetMode(G, 2);

      if GdipCreatePath(0, Path) = 0 then
      try
        GdipAddPathEllipse(Path, CX - R, CY - R, R * 2, R * 2);

        if AFillColor <> clNone then
        begin
          if GdipCreateSolidFill(ColorToARGB(AFillColor, AFillAlpha), Brush) = 0 then
          try
            GdipFillPath(G, Brush, Path);
          finally
            GdipDeleteBrush(Brush);
          end;
        end;

        if (ABorderColor <> clNone) and (ABorderWidth > 0) then
        begin
          if GdipCreatePen1(ColorToARGB(ABorderColor, 255), ABorderWidth, 2, Pen) = 0 then
          try
            GdipDrawPath(G, Pen, Path);
          finally
            GdipDeletePen(Pen);
          end;
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  if AFillColor <> clNone then
  begin
    ACanvas.Brush.Color := AFillColor;
    ACanvas.Brush.Style := bsSolid;
  end
  else
    ACanvas.Brush.Style := bsClear;
  if (ABorderColor <> clNone) and (ABorderWidth > 0) then
  begin
    ACanvas.Pen.Color := ABorderColor;
    ACanvas.Pen.Width := Max(1, Round(ABorderWidth));
    ACanvas.Pen.Style := psSolid;
  end
  else
    ACanvas.Pen.Style := psClear;
  ACanvas.Ellipse(Round(CX - R), Round(CY - R), Round(CX + R), Round(CY + R));
end;

procedure DrawArcSpinnerGdip(ACanvas: TCanvas; const ARect: TRect;
  AAngleDeg, ASweepDeg: Single; ATrackColor, AActiveColor: TColor; AStrokeWidth: Single = 2.6);
var
  G: PGpGraphics;
  Path: PGpPath;
  Pen: PGpPen;
  W, H, Side, LeftX, TopY: Single;
begin
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  Side := Min(W, H);
  if Side < 8 then Exit;
  LeftX := ARect.Left + (W - Side) * 0.5;
  TopY := ARect.Top + (H - Side) * 0.5;

  if InitGdiPlus and (GdipCreateFromHDC(ACanvas.Handle, G) = 0) then
  begin
    try
      GdipSetSmoothingMode(G, 4);
      if Assigned(GdipSetPixelOffsetMode) then
        GdipSetPixelOffsetMode(G, 2);

      if ATrackColor <> clNone then
      begin
        if GdipCreatePath(0, Path) = 0 then
        try
          GdipAddPathEllipse(Path, LeftX, TopY, Side, Side);
          if GdipCreatePen1(ColorToARGB(ATrackColor, 255), AStrokeWidth, 2, Pen) = 0 then
          try
            GdipDrawPath(G, Pen, Path);
          finally
            GdipDeletePen(Pen);
          end;
        finally
          GdipDeletePath(Path);
        end;
      end;

      if (AActiveColor <> clNone) and (GdipCreatePath(0, Path) = 0) then
      try
        GdipStartPathFigure(Path);
        GdipAddPathArc(Path, LeftX, TopY, Side, Side, AAngleDeg, ASweepDeg);
        if GdipCreatePen1(ColorToARGB(AActiveColor, 255), AStrokeWidth, 2, Pen) = 0 then
        try
          if Assigned(GdipSetPenLineCap197819) then
            GdipSetPenLineCap197819(Pen, 2, 2, 2); { LineCapRound }
          GdipDrawPath(G, Pen, Path);
        finally
          GdipDeletePen(Pen);
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := AActiveColor;
  ACanvas.Pen.Width := Max(1, Round(AStrokeWidth));
  ACanvas.Ellipse(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom);
end;

procedure DrawVerticalGradient(ACanvas: TCanvas; const ARect: TRect;
  ATopColor, ABottomColor: TColor);
var
  C1, C2: COLORREF;
  R1, G1, B1, R2, G2, B2: Integer;
  Y, H, R, G, B: Integer;
  T: Double;
begin
  H := ARect.Bottom - ARect.Top;
  if (H <= 0) or (ARect.Right <= ARect.Left) then Exit;

  C1 := ColorToRGB(ATopColor);
  C2 := ColorToRGB(ABottomColor);
  R1 := GetRValue(C1); G1 := GetGValue(C1); B1 := GetBValue(C1);
  R2 := GetRValue(C2); G2 := GetGValue(C2); B2 := GetBValue(C2);

  ACanvas.Brush.Style := bsSolid;
  for Y := 0 to H - 1 do
  begin
    if H > 1 then
      T := Y / (H - 1)
    else
      T := 0.0;
    R := R1 + Round((R2 - R1) * T);
    G := G1 + Round((G2 - G1) * T);
    B := B1 + Round((B2 - B1) * T);
    ACanvas.Brush.Color := RGB(R, G, B);
    ACanvas.FillRect(Rect(ARect.Left, ARect.Top + Y, ARect.Right, ARect.Top + Y + 1));
  end;
end;

function ResolveButtonIconKind(const AName, ACaption: string): TWebIconKind;
var
  N, C: string;
begin
  N := UpperCase(Trim(AName));
  C := UpperCase(Trim(ACaption));

  { Botoes de micro-simbolos ou alternadores compactos permanecem limpos }
  if (N = 'BTNNEGRITO') or (N = 'BTNITALICO') or (N = 'BTNSUBLINHADO') or
     (N = 'BTNALINESQ') or (N = 'BTNALINCENTRO') or (N = 'BTNALINDIR') or
     (N = 'BTNTAMMENOS') or (N = 'BTNTAMMAIS') or
     (N = 'BTNPAGINAANTERIOR') or (N = 'BTNPAGINAPROXIMA') or
     (N = 'BTNAND') or (N = 'BTNOR') or (N = 'BTNNOT') or (N = 'BTNNEAR') or (N = 'BTNFRASE') or
     (N = 'BTNTESTTODOS') or (N = 'BTNTESTAT') or (N = 'BTNTESTNT') or
     (Pos('BTNMODOBIB', N) = 1) or (Pos('BTNMODOMSG', N) = 1) or
     (N = 'BTNCUT') or (N = 'BTNFADE') or
     (N = 'BTNIRPARAPAR') or (N = 'BTNLIMPARBUSCA') or (N = 'BTNMUDOVIDEO') or
     (Pos('BTNESCOLHERCOR', N) = 1) then
  begin
    Result := wikNone;
    Exit;
  end;

  { 1. Saida / Fechar / Parar }
  if (Pos('LOGOUT', N) > 0) or (N = 'BTNSAIR') or (Pos('LOGOUT', C) > 0) then
    Result := wikLogout
  else if (Pos('FECHARABA', N) > 0) or (Pos('FECHAR ABA', C) > 0) then
    Result := wikCloseTab
  else if (Pos('FECHAREXIBICAO', N) > 0) or (Pos('PARARLATERAL', N) > 0) or
          (Pos('STOP', N) > 0) or (C = 'PARAR') or (Pos('PARAR [', C) > 0) or
          (Pos('FECHAR TEL', C) > 0) or (Pos('SAIR TEL', C) > 0) then
    Result := wikStopSquare
  else if (N = 'BTNFECHAR') or (N = 'BTNCANCELAR') or (N = 'BTNCANCELA') or
          (N = 'BTNCANCELAROP') or (N = 'BTNHUDFECHAR') then
    Result := wikCloseTab

  { 2. Inteligencia Artificial (Gemini) }
  else if (Pos('PESQUISAIA', N) > 0) or (Pos('RESULTADOIA', N) > 0) or (Pos('GEMINI', C) > 0) then
    Result := wikSparkles

  { 3. Excluir / Limpar }
  else if (Pos('EXCLUIR', N) > 0) or (Pos('REMOVER', N) > 0) or
          (Pos('LIMPARTODOS', N) > 0) or (Pos('LIMPARIMGFUNDO', N) > 0) or
          (C = 'EXCLUIR') or (C = 'EXCL.') then
    Result := wikTrash
  else if (Pos('LIMPAR', N) > 0) or (Pos('DESMARCAR', N) > 0) then
    Result := wikCloseTab

  { 4. Blackout / Tela Preta }
  else if (Pos('BLACKOUT', N) > 0) or (Pos('TELA PRETA', C) > 0) then
    Result := wikEyeOff

  { 5. Telao / Projecao / Play / Pause }
  else if (Pos('FULLSCREEN', N) > 0) then
    Result := wikMonitorPlay
  else if (Pos('PROJETAR', N) > 0) or (Pos('EXIBIR', N) > 0) then
    Result := wikCast
  else if (Pos('PAUSAR', C) > 0) or (Pos('PAUSE', N) > 0) then
    Result := wikPause
  else if (Pos('REPRODUZIR', C) > 0) or (Pos('PLAY', N) > 0) then
    Result := wikPlayMedia

  { 6. Modulos Principais na Home }
  else if (N = 'BTNABRIRHINOS') or (Pos('PPT', N) > 0) or (Pos('GERARHINO', N) > 0) or (Pos('.PPTX', C) > 0) then
    Result := wikSlides
  else if (N = 'BTNABRIRBIBLIA') then
    Result := wikBookOpen
  else if (N = 'BTNABRIRMATERIAS') then
    Result := wikFilm
  else if (N = 'BTNABRIRDESTAQUES') then
    Result := wikNotePen
  else if (N = 'BTNABRIRCONFIG') then
    Result := wikGear

  { 7. Impressao & Documentos }
  else if (Pos('IMPRIMIR', N) > 0) or (Pos('IMPRIMIR', C) > 0) then
    Result := wikPrinter
  else if (Pos('WORD', N) > 0) or (Pos('RTF', N) > 0) or (Pos('TXT', N) > 0) or
          (Pos('FORMATARLETRA', N) > 0) or (Pos('ABRIRSERMAOFOCADO', N) > 0) or
          (Pos('BUSCAMSGABRIR', N) > 0) or (Pos('USARLETRA', N) > 0) or
          (Pos('BIBBUSCAABRIRCAP', N) > 0) or (Pos('ABRISELECAO', N) > 0) or
          (Pos('ABRIRSELECAO', N) > 0) then
    Result := wikDocText

  { 8. Salvar / Confirmar }
  else if (Pos('SALVAR', N) > 0) or (Pos('CONFIRMA', N) > 0) or
          (Pos('APLICAR', N) > 0) or (Pos('MARCARTODOS', N) > 0) or
          (Pos('MARCARBLOCO', N) > 0) then
    Result := wikCheckSave
  else if (Pos('ENTRAR', N) > 0) then
    Result := wikUsers

  { 9. Pesquisa }
  else if (Pos('BUSCAR', N) > 0) or (Pos('EXECBUSCA', N) > 0) or
          (Pos('PESQUISAR', N) > 0) or (Pos('ROLARPARAFOCO', N) > 0) then
    Result := wikSearch

  { 10. Atualizacao & Sincronizacao }
  else if (Pos('ATUALIZAR', N) > 0) or (Pos('SINCRONIZAR', N) > 0) or
          (Pos('REINDEXAR', N) > 0) or (Pos('IMPORTAR', N) > 0) or
          (Pos('PROXIMAMENSAGEM', N) > 0) or (Pos('REINIC', N) > 0) or
          (Pos('RESTAURAR', N) > 0) then
    Result := wikRefresh

  { 11. Navegacao / Ordenacao }
  else if (Pos('SUBIR', N) > 0) then
    Result := wikArrowUp
  else if (Pos('DESCER', N) > 0) then
    Result := wikArrowDown
  else if (Pos('ANT', N) > 0) or (Pos('REW', N) > 0) or
          (Pos('BACK', N) > 0) or (Pos('RETROCEDER', N) > 0) then
    Result := wikArrowLeft
  else if (Pos('PROX', N) > 0) or (Pos('FWD', N) > 0) or (Pos('AVANCAR', N) > 0) then
    Result := wikArrowRight
  else if (Pos('CENTRALIZAR', N) > 0) or (Pos('ABAGRADE', N) > 0) then
    Result := wikGrid

  { 12. Midia / Novo / Estudos / Ajustes }
  else if (Pos('IMAGEM', N) > 0) or (Pos('IMGFUNDO', N) > 0) then
    Result := wikImage
  else if (Pos('VIDEO', N) > 0) or (Pos('ABAINPUTS', N) > 0) then
    Result := wikFilm
  else if (Pos('NOVO', N) > 0) or (Pos('NOVA', N) > 0) or (Pos('ADD', N) > 0) or
          (Copy(C, 1, 1) = '+') then
    Result := wikPlusCircle
  else if (Pos('FIXARFILA', N) > 0) then
    Result := wikLayers
  else if (Pos('COPIAR', N) > 0) then
    Result := wikCopy
  else if (Pos('EDITARLAYOUT', N) > 0) or (Pos('PROPRIEDADES', N) > 0) or (Pos('ABAMIXER', N) > 0) then
    Result := wikSliders
  else if (Pos('EDITAR', N) > 0) or (Pos('RENOMEAR', N) > 0) or
          (Pos('SNIPPET', N) > 0) or (Pos('CORO', N) > 0) or (Pos('NOTA', N) > 0) then
    Result := wikEdit
  else if (Pos('FILTRO', N) > 0) or (Pos('SINONIMOS', N) > 0) or (Pos('INVERTER', N) > 0) then
    Result := wikFilter
  else if (Pos('PASTA', N) > 0) or (Pos('BROWSE', N) > 0) then
    Result := wikFolder
  else if (Pos('NAVEGADOR', N) > 0) then
    Result := wikSearch
  else if (Pos('ESTUDO', N) > 0) then
    Result := wikLayers
  else
    Result := wikNone;
end;

function ResolveTabIconKind(const ACaption: string; AIndex: Integer): TWebIconKind;
var
  U: string;
begin
  U := UpperCase(Trim(ACaption));
  if (Pos('PAINEL', U) > 0) or (Pos('PRINCIPAL', U) > 0) then
    Result := wikHome
  else if (Pos('BUSCA', U) > 0) then
    Result := wikSearch
  else if (Pos('PESQUISA IA', U) > 0) or (Pos('GEMINI', U) > 0) then
    Result := wikSparkles
  else if (Pos('HINO', U) > 0) or (Pos('GERADOR', U) > 0) then
    Result := wikMusic
  else if (Pos('IMPRIMIR', U) > 0) or (Pos('IMPRESS', U) > 0) then
    Result := wikPrinter
  else if (Pos('BIBLIA', U) > 0) or (Pos('B'#205'BLIA', U) > 0) or (Pos('LEITURA', U) > 0) then
    Result := wikBookOpen
  else if (Pos('ESTUDO', U) > 0) then
    Result := wikLayers
  else if (Pos('MENSAG', U) > 0) then
    Result := wikDocText
  else if (Pos('MAT', U) > 0) then
    Result := wikFilm
  else if (Pos('DESTAQUE', U) > 0) or (Pos('CULTO', U) > 0) then
    Result := wikNotePen
  else if (Pos('OPERADOR', U) > 0) then
    Result := wikUsers
  else if (Pos('CAMINHO', U) > 0) or (Pos('PASTA', U) > 0) then
    Result := wikFolder
  else if (Pos('CONFIG', U) > 0) then
    Result := wikGear
  else if (Pos('PROPRIEDADES', U) > 0) or (Pos('CAMADA', U) > 0) then
    Result := wikSliders
  else if (Pos('FUNDO', U) > 0) or (Pos('SLIDE', U) > 0) then
    Result := wikImage
  else if AIndex = 0 then
    Result := wikHome
  else
    Result := wikDocText;
end;

function ResolveTabAccentColor(const ACaption: string; AIndex: Integer): TColor;
var
  U: string;
begin
  U := UpperCase(Trim(ACaption));
  if (Pos('PAINEL', U) > 0) or (Pos('PRINCIPAL', U) > 0) then
    Result := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if (Pos('PESQUISA IA', U) > 0) or (Pos('GEMINI', U) > 0) then
    Result := RGB(99, 102, 241)  { #6366F1 Violet/Indigo }
  else if (Pos('BUSCA NA B', U) > 0) then
    Result := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if (Pos('BUSCA', U) > 0) then
    Result := RGB(71, 85, 105)   { #475569 Slate }
  else if (Pos('HINO', U) > 0) or (Pos('GERADOR', U) > 0) then
    Result := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if (Pos('IMPRIMIR', U) > 0) or (Pos('IMPRESS', U) > 0) then
    Result := RGB(71, 85, 105)   { #475569 Slate }
  else if (Pos('BIBLIA', U) > 0) or (Pos('B'#205'BLIA', U) > 0) or (Pos('LEITURA', U) > 0) then
    Result := RGB(217, 119, 6)   { #D97706 Amber/Gold }
  else if (Pos('ESTUDO', U) > 0) then
    Result := RGB(79, 70, 229)   { #4F46E5 Indigo }
  else if (Pos('MENSAG', U) > 0) then
    Result := RGB(5, 150, 105)   { #059669 Emerald }
  else if (Pos('MAT', U) > 0) then
    Result := RGB(79, 70, 229)   { #4F46E5 Indigo }
  else if (Pos('DESTAQUE', U) > 0) or (Pos('CULTO', U) > 0) then
    Result := RGB(5, 150, 105)   { #059669 Emerald }
  else if (Pos('OPERADOR', U) > 0) then
    Result := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if (Pos('CAMINHO', U) > 0) or (Pos('PASTA', U) > 0) then
    Result := RGB(217, 119, 6)   { #D97706 Amber }
  else if AIndex = 0 then
    Result := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else
    Result := RGB(71, 85, 105);  { #475569 Slate }
end;

procedure ResolveEmptyStateDefaults(const AControlName: string; AIsGrid: Boolean;
  out AIcon: TWebIconKind; out ATitle, ASubtitle: string);
var
  N: string;
begin
  N := UpperCase(Trim(AControlName));
  if Pos('HINO', N) > 0 then
  begin
    AIcon := wikMusic;
    ATitle := 'Nenhum hino carregado';
    ASubtitle := 'Use a busca ou escolha uma colet'#226'nea para listar os hinos.';
  end
  else if (Pos('BIBLIA', N) > 0) or (Pos('VERSICULO', N) > 0) or (Pos('ESTUDO', N) > 0) then
  begin
    AIcon := wikBookOpen;
    ATitle := 'Nenhum vers'#237'culo encontrado';
    ASubtitle := 'Ajuste os termos ou os filtros da pesquisa b'#237'blica.';
  end
  else if Pos('MENSAG', N) > 0 then
  begin
    AIcon := wikDocText;
    ATitle := 'Nenhuma mensagem na fila';
    ASubtitle := 'Clique em atualizar ou cadastre uma nova mensagem.';
  end
  else if (Pos('MATERIAL', N) > 0) or (Pos('FILA', N) > 0) then
  begin
    AIcon := wikSlides;
    ATitle := 'Fila de exibi'#231#227'o vazia';
    ASubtitle := 'Adicione materiais, v'#237'deos ou slides para exibir no culto.';
  end
  else if Pos('RESULTADO', N) > 0 then
  begin
    AIcon := wikSearch;
    ATitle := 'Nenhum resultado encontrado';
    ASubtitle := 'Digite o termo desejado e clique em Buscar para iniciar.';
  end
  else if (Pos('ESTROFE', N) > 0) or (Pos('PREVIEW', N) > 0) then
  begin
    AIcon := wikDocText;
    ATitle := 'Nenhuma estrofe para exibir';
    ASubtitle := 'Selecione um resultado ao lado para carregar a letra.';
  end
  else if (Pos('DESTAQUE', N) > 0) or (Pos('HISTORICO', N) > 0) then
  begin
    AIcon := wikNotePen;
    ATitle := 'Nenhum destaque salvo';
    ASubtitle := 'Os vers'#237'culos e trechos marcados aparecer'#227'o aqui.';
  end
  else if Pos('OPERADOR', N) > 0 then
  begin
    AIcon := wikUsers;
    ATitle := 'Nenhum operador listado';
    ASubtitle := 'Cadastre ou atualize os operadores dispon'#237'veis.';
  end
  else if AIsGrid then
  begin
    AIcon := wikSearch;
    ATitle := 'Nenhum registro encontrado';
    ASubtitle := 'Refine a busca ou selecione outra op'#231#227'o para carregar dados.';
  end
  else
  begin
    AIcon := wikDocText;
    ATitle := 'Lista vazia';
    ASubtitle := 'Aguardando conte'#250'do para exibi'#231#227'o.';
  end;
end;

procedure DrawDuotoneEmptyState(ACanvas: TCanvas; const ARect: TRect;
  AIcon: TWebIconKind; const ATitle, ASubtitle: string;
  ABgColor: TColor; const AFontName: string);
var
  W, H, MaxSubW, TitleH, SubH, BadgeDiam, GapIconTitle, GapTitleSub: Integer;
  TotalH, CurY, IconSize, CX: Integer;
  IsCompact: Boolean;
  IconR, TitleR, SubR, CalcR: TRect;
  EffIcon: TWebIconKind;
begin
  if ACanvas = nil then Exit;

  ACanvas.Brush.Color := ABgColor;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.FillRect(ARect);

  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W < 90) or (H < 56) then Exit;

  EffIcon := AIcon;
  if (EffIcon = wikAuto) or (EffIcon = wikNone) then
    EffIcon := wikSearch;

  IsCompact := H < 132;
  if IsCompact then
  begin
    BadgeDiam := 36;
    IconSize := 18;
    GapIconTitle := 6;
    GapTitleSub := 2;
  end
  else
  begin
    BadgeDiam := 52;
    IconSize := 24;
    GapIconTitle := 10;
    GapTitleSub := 4;
  end;

  MaxSubW := W - 36;
  if MaxSubW > 320 then MaxSubW := 320;
  if MaxSubW < 80 then MaxSubW := W - 16;

  TitleH := 0;
  if Trim(ATitle) <> '' then
  begin
    ACanvas.Font.Name := AFontName;
    if IsCompact then
      ACanvas.Font.Size := 9
    else
      ACanvas.Font.Size := 10;
    ACanvas.Font.Style := [fsBold];
    CalcR := Classes.Rect(0, 0, MaxSubW, 80);
    DrawText(ACanvas.Handle, PChar(ATitle), Length(ATitle), CalcR,
      DT_CALCRECT or DT_CENTER or DT_WORDBREAK or DT_NOPREFIX);
    TitleH := CalcR.Bottom - CalcR.Top;
  end;

  SubH := 0;
  if (Trim(ASubtitle) <> '') and ((not IsCompact) or (H >= 96)) then
  begin
    ACanvas.Font.Name := AFontName;
    ACanvas.Font.Size := 8;
    ACanvas.Font.Style := [];
    CalcR := Classes.Rect(0, 0, MaxSubW, 80);
    DrawText(ACanvas.Handle, PChar(ASubtitle), Length(ASubtitle), CalcR,
      DT_CALCRECT or DT_CENTER or DT_WORDBREAK or DT_NOPREFIX);
    SubH := CalcR.Bottom - CalcR.Top;
  end;

  TotalH := BadgeDiam;
  if TitleH > 0 then Inc(TotalH, GapIconTitle + TitleH);
  if SubH > 0 then Inc(TotalH, GapTitleSub + SubH);

  CurY := ARect.Top + ((H - TotalH) div 2);
  if CurY < ARect.Top + 6 then CurY := ARect.Top + 6;
  CX := ARect.Left + (W div 2);

  { Circulo Duotone GDI+ (#EFF6FF fill + #BFDBFE ring + icone #2563EB) }
  DrawCircleGdip(ACanvas, CX, CurY + (BadgeDiam * 0.5), BadgeDiam * 0.5,
    RGB(239, 246, 255), RGB(191, 219, 254), 1.2);
  IconR := Classes.Rect(CX - (IconSize div 2), CurY + ((BadgeDiam - IconSize) div 2),
    CX + (IconSize div 2), CurY + ((BadgeDiam + IconSize) div 2));
  DrawWebIcon(ACanvas, IconR, EffIcon, RGB(37, 99, 235), False, wisDuotone);

  Inc(CurY, BadgeDiam + GapIconTitle);
  ACanvas.Brush.Style := bsClear;

  if TitleH > 0 then
  begin
    ACanvas.Font.Name := AFontName;
    if IsCompact then
      ACanvas.Font.Size := 9
    else
      ACanvas.Font.Size := 10;
    ACanvas.Font.Style := [fsBold];
    ACanvas.Font.Color := RGB(15, 23, 42); { #0F172A Slate 900 }
    TitleR := Classes.Rect(CX - (MaxSubW div 2), CurY, CX + (MaxSubW div 2), CurY + TitleH + 2);
    DrawText(ACanvas.Handle, PChar(ATitle), Length(ATitle), TitleR,
      DT_CENTER or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
    Inc(CurY, TitleH + GapTitleSub);
  end;

  if SubH > 0 then
  begin
    ACanvas.Font.Name := AFontName;
    ACanvas.Font.Size := 8;
    ACanvas.Font.Style := [];
    ACanvas.Font.Color := RGB(100, 116, 139); { #64748B Slate 500 }
    SubR := Classes.Rect(CX - (MaxSubW div 2), CurY, CX + (MaxSubW div 2), ARect.Bottom - 4);
    DrawText(ACanvas.Handle, PChar(ASubtitle), Length(ASubtitle), SubR,
      DT_CENTER or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
  end;
end;

procedure DrawCheckMarkGdip(ACanvas: TCanvas; const ARect: TRect;
  AColor: TColor; AStrokeWidth: Single = 1.9);
var
  G: PGpGraphics;
  Path: PGpPath;
  Pen: PGpPen;
  W, H, X1, Y1, X2, Y2, X3, Y3: Single;
  OldPenW: Integer;
  OldPenC: TColor;
begin
  if ACanvas = nil then Exit;
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W < 6) or (H < 6) then Exit;

  X1 := ARect.Left + W * 0.24;
  Y1 := ARect.Top + H * 0.53;
  X2 := ARect.Left + W * 0.43;
  Y2 := ARect.Top + H * 0.72;
  X3 := ARect.Left + W * 0.77;
  Y3 := ARect.Top + H * 0.30;

  if InitGdiPlus and Assigned(GdipCreatePen1) and Assigned(GdipDrawPath) then
  begin
    if GdipCreateFromHDC(ACanvas.Handle, G) = 0 then
    try
      GdipSetSmoothingMode(G, 4);
      if Assigned(GdipSetPixelOffsetMode) then
        GdipSetPixelOffsetMode(G, 2);
      if GdipCreatePath(0, Path) = 0 then
      try
        GdipStartPathFigure(Path);
        GdipAddPathLine(Path, X1, Y1, X2, Y2);
        GdipAddPathLine(Path, X2, Y2, X3, Y3);
        if GdipCreatePen1(ColorToARGB(AColor, 255), AStrokeWidth, 2, Pen) = 0 then
        try
          if Assigned(GdipSetPenLineCap197819) then
            GdipSetPenLineCap197819(Pen, 2, 2, 2);
          if Assigned(GdipSetPenLineJoin) then
            GdipSetPenLineJoin(Pen, 2);
          GdipDrawPath(G, Pen, Path);
        finally
          GdipDeletePen(Pen);
        end;
      finally
        GdipDeletePath(Path);
      end;
    finally
      GdipDeleteGraphics(G);
    end;
    Exit;
  end;

  OldPenW := ACanvas.Pen.Width;
  OldPenC := ACanvas.Pen.Color;
  try
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Color := AColor;
    ACanvas.Pen.Width := Max(1, Round(AStrokeWidth));
    ACanvas.MoveTo(Round(X1), Round(Y1));
    ACanvas.LineTo(Round(X2), Round(Y2));
    ACanvas.LineTo(Round(X3), Round(Y3));
  finally
    ACanvas.Pen.Color := OldPenC;
    ACanvas.Pen.Width := OldPenW;
  end;
end;

initialization

finalization
  GdipFinalized := True;
  if GdipReady and Assigned(GdiplusShutdown) and (GdipToken <> 0) then
  try
    GdiplusShutdown(GdipToken);
  except
  end;
  GdipReady := False;
  GdipToken := 0;
  if GdipLib <> 0 then
  begin
    FreeLibrary(GdipLib);
    GdipLib := 0;
  end;

end.
