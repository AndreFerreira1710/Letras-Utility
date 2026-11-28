unit uVSCodeThemeConfig;

interface

uses
  Windows, SysUtils, Classes, Graphics, IniFiles;

type
  TVSCodeThemeId = (
    vctDracula,
    vct2026Dark,
    vctDarkModern,
    vctLightModern,
    vctMonokai
  );

  TVSCodeLayoutStyle = (
    vlsClassicIDE,
    vlsModern2026,
    vlsCompactBroadcast
  );

  TVSCodeLineNumbersMode = (
    vlnOn,
    vlnRelative,
    vlnOff
  );

  TVSCodeWhitespaceMode = (
    vwsNone,
    vwsBoundary,
    vwsAll
  );

  TVSCodeMinimapAutohide = (
    vmaNone,
    vmaMouseOver
  );

  TVSCodeMinimapSize = (
    vmsProportional,
    vmsFill
  );

  TVSCodeCursorStyle = (
    vcsLine,
    vcsBlock,
    vcsUnderline
  );

  TVSCodeAutoSaveMode = (
    vasOff,
    vasAfterDelay
  );

  TVSCodeThemePalette = record
    Name: string;
    ShortName: string;
    IsDark: Boolean;
    EditorBg: TColor;
    EditorFg: TColor;
    EditorLineHighlight: TColor;
    EditorSelection: TColor;
    EditorFindMatch: TColor;
    LineNumberFg: TColor;
    LineNumberActiveFg: TColor;
    IndentGuideColor: TColor;
    WhitespaceColor: TColor;
    RulerColor: TColor;
    ActivityBarBg: TColor;
    ActivityBarFg: TColor;
    ActivityBarInactiveFg: TColor;
    ActivityBarActiveBorder: TColor;
    ActivityBarBadgeBg: TColor;
    ActivityBarBadgeFg: TColor;
    SideBarBg: TColor;
    SideBarFg: TColor;
    SideBarBorder: TColor;
    SideBarSectionBg: TColor;
    TitleBarBg: TColor;
    TitleBarFg: TColor;
    TitleBarBorder: TColor;
    TabsBg: TColor;
    TabActiveBg: TColor;
    TabActiveFg: TColor;
    TabActiveBorderTop: TColor;
    TabInactiveBg: TColor;
    TabInactiveFg: TColor;
    TabBorder: TColor;
    BreadcrumbBg: TColor;
    BreadcrumbFg: TColor;
    BreadcrumbFocusFg: TColor;
    StatusBarBg: TColor;
    StatusBarFg: TColor;
    StatusBarBorder: TColor;
    StatusBarRemoteBg: TColor;
    StatusBarRemoteFg: TColor;
    WidgetBg: TColor;
    WidgetBorder: TColor;
    InputBg: TColor;
    InputFg: TColor;
    InputBorder: TColor;
    ButtonBg: TColor;
    ButtonFg: TColor;
    AccentPrimary: TColor;
    AccentSecondary: TColor;
    AccentGreen: TColor;
    AccentOrange: TColor;
    AccentCyan: TColor;
    MinimapBg: TColor;
    MinimapSlider: TColor;
  end;

  TVSCodeSettings = record
    ColorTheme: TVSCodeThemeId;
    LayoutStyle: TVSCodeLayoutStyle;
    ActivityBarVisible: Boolean;
    SideBarVisible: Boolean;
    SideBarWidth: Integer;
    StatusBarVisible: Boolean;
    BreadcrumbsEnabled: Boolean;
    FontFamily: string;
    FontSize: Integer;
    LineNumbers: TVSCodeLineNumbersMode;
    RenderLineHighlight: Boolean;
    RenderWhitespace: TVSCodeWhitespaceMode;
    GuidesIndentation: Boolean;
    RulerColumn: Integer;
    MinimapEnabled: Boolean;
    MinimapAutohide: TVSCodeMinimapAutohide;
    MinimapSize: TVSCodeMinimapSize;
    TabSize: Integer;
    InsertSpaces: Boolean;
    WordWrap: Boolean;
    AutoClosingBrackets: Boolean;
    AutoClosingQuotes: Boolean;
    AutoSurround: Boolean;
    AutoIndent: Boolean;
    QuickSuggestions: Boolean;
    CursorStyle: TVSCodeCursorStyle;
    MouseWheelZoom: Boolean;
    TrimTrailingWhitespaceOnSave: Boolean;
    AutoSave: TVSCodeAutoSaveMode;
    AutoSaveDelayMs: Integer;
  end;

function DefaultVSCodeSettings: TVSCodeSettings;
function GetVSCodeThemePalette(ATheme: TVSCodeThemeId): TVSCodeThemePalette;
function GetVSCodeThemeName(ATheme: TVSCodeThemeId): string;
function GetVSCodeLayoutName(ALayout: TVSCodeLayoutStyle): string;
function GetDefaultVSCodeIniPath: string;
function LoadVSCodeSettingsFromINI(const AIniPath: string): TVSCodeSettings;
procedure SaveVSCodeSettingsToINI(const AIniPath: string; const ACfg: TVSCodeSettings);
function VSCodeSettingsToJSON(const ACfg: TVSCodeSettings): string;
function ParseVSCodeJSONSettings(const AJson: string; var ACfg: TVSCodeSettings): Boolean;
procedure VSFillRectAlpha(ADC: HDC; const ARect: TRect; AColor: TColor; AAlpha: Byte);

implementation

type
  TMsImgAlphaBlend = function(hdcDest: HDC; xoriginDest, yoriginDest, wDest, hDest: Integer;
    hdcSrc: HDC; xoriginSrc, yoriginSrc, wSrc, hSrc: Integer; ftn: TBlendFunction): BOOL; stdcall;

var
  GMsImgHandle: HMODULE = 0;
  GAlphaBlendProc: TMsImgAlphaBlend = nil;
  GAlphaBlendInit: Boolean = False;

procedure EnsureAlphaBlendLoaded;
begin
  if GAlphaBlendInit then Exit;
  GAlphaBlendInit := True;
  GMsImgHandle := LoadLibrary('msimg32.dll');
  if GMsImgHandle <> 0 then
    @GAlphaBlendProc := GetProcAddress(GMsImgHandle, 'AlphaBlend');
end;

procedure VSFillRectAlpha(ADC: HDC; const ARect: TRect; AColor: TColor; AAlpha: Byte);
var
  MemDC: HDC;
  Bmp, OldBmp: HBITMAP;
  BI: TBitmapInfo;
  Bits: Pointer;
  PixelVal, RGBVal: Cardinal;
  R, G, B: Byte;
  BF: TBlendFunction;
  Br: HBRUSH;
begin
  if (ADC = 0) or (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then Exit;
  if AAlpha = 0 then Exit;

  if AAlpha = 255 then
  begin
    Br := CreateSolidBrush(ColorToRGB(AColor));
    try
      FillRect(ADC, ARect, Br);
    finally
      DeleteObject(Br);
    end;
    Exit;
  end;

  EnsureAlphaBlendLoaded;
  if not Assigned(GAlphaBlendProc) then
  begin
    Br := CreateSolidBrush(ColorToRGB(AColor));
    try
      FillRect(ADC, ARect, Br);
    finally
      DeleteObject(Br);
    end;
    Exit;
  end;

  RGBVal := ColorToRGB(AColor);
  R := GetRValue(RGBVal);
  G := GetGValue(RGBVal);
  B := GetBValue(RGBVal);
  { Bitmap 32bpp DIB stores BGRA little-endian: B in low byte, R in byte 2 }
  PixelVal := (Cardinal(255) shl 24) or (Cardinal(R) shl 16) or (Cardinal(G) shl 8) or Cardinal(B);

  FillChar(BI, SizeOf(BI), 0);
  BI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  BI.bmiHeader.biWidth := 1;
  BI.bmiHeader.biHeight := 1;
  BI.bmiHeader.biPlanes := 1;
  BI.bmiHeader.biBitCount := 32;
  BI.bmiHeader.biCompression := BI_RGB;

  Bits := nil;
  MemDC := CreateCompatibleDC(ADC);
  if MemDC = 0 then Exit;
  Bmp := CreateDIBSection(ADC, BI, DIB_RGB_COLORS, Bits, 0, 0);
  if (Bmp = 0) or (Bits = nil) then
  begin
    if Bmp <> 0 then DeleteObject(Bmp);
    DeleteDC(MemDC);
    Exit;
  end;

  try
    PCardinal(Bits)^ := PixelVal;
    OldBmp := SelectObject(MemDC, Bmp);
    try
      BF.BlendOp := AC_SRC_OVER;
      BF.BlendFlags := 0;
      BF.SourceConstantAlpha := AAlpha;
      BF.AlphaFormat := 0;
      GAlphaBlendProc(ADC, ARect.Left, ARect.Top, ARect.Right - ARect.Left, ARect.Bottom - ARect.Top,
        MemDC, 0, 0, 1, 1, BF);
    finally
      SelectObject(MemDC, OldBmp);
    end;
  finally
    DeleteObject(Bmp);
    DeleteDC(MemDC);
  end;
end;

function ClampInt(AVal, AMin, AMax: Integer): Integer;
begin
  Result := AVal;
  if Result < AMin then Result := AMin
  else if Result > AMax then Result := AMax;
end;

function DefaultVSCodeSettings: TVSCodeSettings;
begin
  Result.ColorTheme := vctDracula;
  Result.LayoutStyle := vlsClassicIDE;
  Result.ActivityBarVisible := True;
  Result.SideBarVisible := True;
  Result.SideBarWidth := 260;
  Result.StatusBarVisible := True;
  Result.BreadcrumbsEnabled := True;
  Result.FontFamily := 'Consolas';
  Result.FontSize := 12;
  Result.LineNumbers := vlnOn;
  Result.RenderLineHighlight := True;
  Result.RenderWhitespace := vwsNone;
  Result.GuidesIndentation := True;
  Result.RulerColumn := 0;
  Result.MinimapEnabled := True;
  Result.MinimapAutohide := vmaMouseOver;
  Result.MinimapSize := vmsFill;
  Result.TabSize := 2;
  Result.InsertSpaces := True;
  Result.WordWrap := True;
  Result.AutoClosingBrackets := True;
  Result.AutoClosingQuotes := True;
  Result.AutoSurround := True;
  Result.AutoIndent := True;
  Result.QuickSuggestions := True;
  Result.CursorStyle := vcsLine;
  Result.MouseWheelZoom := True;
  Result.TrimTrailingWhitespaceOnSave := False;
  Result.AutoSave := vasAfterDelay;
  Result.AutoSaveDelayMs := 1000;
end;

function GetVSCodeThemePalette(ATheme: TVSCodeThemeId): TVSCodeThemePalette;
begin
  case ATheme of
    vctDracula:
    begin
      Result.Name := 'Dracula Official';
      Result.ShortName := 'Dracula';
      Result.IsDark := True;
      Result.EditorBg := $00362A28;               // #282A36
      Result.EditorFg := $00F2F8F8;               // #F8F8F2
      Result.EditorLineHighlight := $005A4744;    // #44475A
      Result.EditorSelection := $005A4744;        // #44475A
      Result.EditorFindMatch := $006CB8FF;        // #FFB86C
      Result.LineNumberFg := $00A47262;           // #6272A4
      Result.LineNumberActiveFg := $00F2F8F8;     // #F8F8F2
      Result.IndentGuideColor := $005A4744;       // #44475A
      Result.WhitespaceColor := $00786058;        // subtle #586078
      Result.RulerColor := $005A4744;             // #44475A
      Result.ActivityBarBg := $00463734;          // #343746
      Result.ActivityBarFg := $00F2F8F8;          // #F8F8F2
      Result.ActivityBarInactiveFg := $00A47262;  // #6272A4
      Result.ActivityBarActiveBorder := $00C679FF;// #FF79C6
      Result.ActivityBarBadgeBg := $00C679FF;     // #FF79C6
      Result.ActivityBarBadgeFg := $00F2F8F8;     // #F8F8F2
      Result.SideBarBg := $002C2221;              // #21222C
      Result.SideBarFg := $00F2F8F8;              // #F8F8F2
      Result.SideBarBorder := $00211A19;          // #191A21
      Result.SideBarSectionBg := $00362A28;       // #282A36
      Result.TitleBarBg := $002C2221;             // #21222C
      Result.TitleBarFg := $00F2F8F8;             // #F8F8F2
      Result.TitleBarBorder := $00211A19;         // #191A21
      Result.TabsBg := $00211A19;                 // #191A21
      Result.TabActiveBg := $00362A28;            // #282A36
      Result.TabActiveFg := $00F2F8F8;            // #F8F8F2
      Result.TabActiveBorderTop := $00C679FF;     // #FF79C6
      Result.TabInactiveBg := $002C2221;          // #21222C
      Result.TabInactiveFg := $00A47262;          // #6272A4
      Result.TabBorder := $00211A19;              // #191A21
      Result.BreadcrumbBg := $00362A28;           // #282A36
      Result.BreadcrumbFg := $00A47262;           // #6272A4
      Result.BreadcrumbFocusFg := $00F2F8F8;      // #F8F8F2
      Result.StatusBarBg := $00211A19;            // #191A21
      Result.StatusBarFg := $00F2F8F8;            // #F8F8F2
      Result.StatusBarBorder := $00211A19;        // #191A21
      Result.StatusBarRemoteBg := $00F993BD;      // #BD93F9
      Result.StatusBarRemoteFg := $00362A28;      // #282A36
      Result.WidgetBg := $002C2221;               // #21222C
      Result.WidgetBorder := $00A47262;           // #6272A4
      Result.InputBg := $00362A28;                // #282A36
      Result.InputFg := $00F2F8F8;                // #F8F8F2
      Result.InputBorder := $005A4744;            // #44475A
      Result.ButtonBg := $005A4744;               // #44475A
      Result.ButtonFg := $00F2F8F8;               // #F8F8F2
      Result.AccentPrimary := $00F993BD;          // #BD93F9
      Result.AccentSecondary := $00C679FF;        // #FF79C6
      Result.AccentGreen := $007BFA50;            // #50FA7B
      Result.AccentOrange := $006CB8FF;           // #FFB86C
      Result.AccentCyan := $00FDE98B;             // #8BE9FD
      Result.MinimapBg := $00362A28;              // #282A36
      Result.MinimapSlider := $005A4744;          // #44475A
    end;

    vct2026Dark:
    begin
      Result.Name := 'VS Code 2026 Dark';
      Result.ShortName := '2026 Dark';
      Result.IsDark := True;
      Result.EditorBg := $00141312;               // #121314
      Result.EditorFg := $00BFBEBB;               // #BBBEBF
      Result.EditorLineHighlight := $00262524;    // #242526
      Result.EditorSelection := $00826727;        // #276782
      Result.EditorFindMatch := $009F7E30;        // #307E9F
      Result.LineNumberFg := $00898885;           // #858889
      Result.LineNumberActiveFg := $00BFBEBB;     // #BBBEBF
      Result.IndentGuideColor := $003A3938;       // #38393A
      Result.WhitespaceColor := $004D4C4A;        // #4A4C4D
      Result.RulerColor := $002C2B2A;             // #2A2B2C
      Result.ActivityBarBg := $001B1A19;          // #191A1B
      Result.ActivityBarFg := $00BFBFBF;          // #BFBFBF
      Result.ActivityBarInactiveFg := $008C8C8C;  // #8C8C8C
      Result.ActivityBarActiveBorder := $00BC9439;// #3994BC
      Result.ActivityBarBadgeBg := $009F7E30;     // #307E9F
      Result.ActivityBarBadgeFg := $00FFFFFF;     // #FFFFFF
      Result.SideBarBg := $001B1A19;              // #191A1B
      Result.SideBarFg := $00BFBFBF;              // #BFBFBF
      Result.SideBarBorder := $002C2B2A;          // #2A2B2C
      Result.SideBarSectionBg := $001B1A19;       // #191A1B
      Result.TitleBarBg := $001B1A19;             // #191A1B
      Result.TitleBarFg := $008C8C8C;             // #8C8C8C
      Result.TitleBarBorder := $002C2B2A;         // #2A2B2C
      Result.TabsBg := $001B1A19;                 // #191A1B
      Result.TabActiveBg := $00141312;            // #121314
      Result.TabActiveFg := $00BFBFBF;            // #BFBFBF
      Result.TabActiveBorderTop := $00BC9439;     // #3994BC
      Result.TabInactiveBg := $001B1A19;          // #191A1B
      Result.TabInactiveFg := $008C8C8C;          // #8C8C8C
      Result.TabBorder := $002C2B2A;              // #2A2B2C
      Result.BreadcrumbBg := $00141312;           // #121314
      Result.BreadcrumbFg := $00898885;           // #858889
      Result.BreadcrumbFocusFg := $00BFBEBB;      // #BBBEBF
      Result.StatusBarBg := $001B1A19;            // #191A1B
      Result.StatusBarFg := $00BFBEBB;            // #BBBEBF
      Result.StatusBarBorder := $002C2B2A;        // #2A2B2C
      Result.StatusBarRemoteBg := $009F7E30;      // #307E9F
      Result.StatusBarRemoteFg := $00FFFFFF;      // #FFFFFF
      Result.WidgetBg := $00222120;               // #202122
      Result.WidgetBorder := $002C2B2A;           // #2A2B2C
      Result.InputBg := $001B1A19;                // #191A1B
      Result.InputFg := $00BFBEBB;                // #BBBEBF
      Result.InputBorder := $00383634;            // #343638
      Result.ButtonBg := $009F7E30;               // #307E9F
      Result.ButtonFg := $00FFFFFF;               // #FFFFFF
      Result.AccentPrimary := $00BC9439;          // #3994BC
      Result.AccentSecondary := $009F7E30;        // #307E9F
      Result.AccentGreen := $0084B86B;            // #6BB884
      Result.AccentOrange := $007BC0E5;           // #E5C07B
      Result.AccentCyan := $00DFC256;             // #56C2DF
      Result.MinimapBg := $00141312;              // #121314
      Result.MinimapSlider := $00826727;          // #276782
    end;

    vctDarkModern:
    begin
      Result.Name := 'Dark Modern';
      Result.ShortName := 'Dark Modern';
      Result.IsDark := True;
      Result.EditorBg := $001F1F1F;               // #1F1F1F
      Result.EditorFg := $00CCCCCC;               // #CCCCCC
      Result.EditorLineHighlight := $002E2D2A;    // #2A2D2E
      Result.EditorSelection := $00784F26;        // #264F78
      Result.EditorFindMatch := $00036A9E;        // #9E6A03
      Result.LineNumberFg := $0081766E;           // #6E7681
      Result.LineNumberActiveFg := $00CCCCCC;     // #CCCCCC
      Result.IndentGuideColor := $00404040;       // #404040
      Result.WhitespaceColor := $00505050;        // #505050
      Result.RulerColor := $00383838;             // #383838
      Result.ActivityBarBg := $00181818;          // #181818
      Result.ActivityBarFg := $00D7D7D7;          // #D7D7D7
      Result.ActivityBarInactiveFg := $00868686;  // #868686
      Result.ActivityBarActiveBorder := $00D47800;// #0078D4
      Result.ActivityBarBadgeBg := $00D47800;     // #0078D4
      Result.ActivityBarBadgeFg := $00FFFFFF;     // #FFFFFF
      Result.SideBarBg := $00181818;              // #181818
      Result.SideBarFg := $00CCCCCC;              // #CCCCCC
      Result.SideBarBorder := $002B2B2B;          // #2B2B2B
      Result.SideBarSectionBg := $00181818;       // #181818
      Result.TitleBarBg := $00181818;             // #181818
      Result.TitleBarFg := $00CCCCCC;             // #CCCCCC
      Result.TitleBarBorder := $002B2B2B;         // #2B2B2B
      Result.TabsBg := $00181818;                 // #181818
      Result.TabActiveBg := $001F1F1F;            // #1F1F1F
      Result.TabActiveFg := $00FFFFFF;            // #FFFFFF
      Result.TabActiveBorderTop := $00D47800;     // #0078D4
      Result.TabInactiveBg := $00181818;          // #181818
      Result.TabInactiveFg := $009D9D9D;          // #9D9D9D
      Result.TabBorder := $002B2B2B;              // #2B2B2B
      Result.BreadcrumbBg := $001F1F1F;           // #1F1F1F
      Result.BreadcrumbFg := $00868686;           // #868686
      Result.BreadcrumbFocusFg := $00CCCCCC;      // #CCCCCC
      Result.StatusBarBg := $00181818;            // #181818
      Result.StatusBarFg := $00CCCCCC;            // #CCCCCC
      Result.StatusBarBorder := $002B2B2B;        // #2B2B2B
      Result.StatusBarRemoteBg := $00D47800;      // #0078D4
      Result.StatusBarRemoteFg := $00FFFFFF;      // #FFFFFF
      Result.WidgetBg := $00202020;               // #202020
      Result.WidgetBorder := $003C3C3C;           // #3C3C3C
      Result.InputBg := $00313131;                // #313131
      Result.InputFg := $00CCCCCC;                // #CCCCCC
      Result.InputBorder := $003C3C3C;            // #3C3C3C
      Result.ButtonBg := $00D47800;               // #0078D4
      Result.ButtonFg := $00FFFFFF;               // #FFFFFF
      Result.AccentPrimary := $00D47800;          // #0078D4
      Result.AccentSecondary := $00FEA64D;        // #4DA6FE
      Result.AccentGreen := $0085D189;            // #89D185
      Result.AccentOrange := $0000A7CC;           // #CCA700
      Result.AccentCyan := $00FECC4F;             // #4FCCFE
      Result.MinimapBg := $001F1F1F;              // #1F1F1F
      Result.MinimapSlider := $004F4F4F;          // #4F4F4F
    end;

    vctLightModern:
    begin
      Result.Name := 'Light Modern';
      Result.ShortName := 'Light Modern';
      Result.IsDark := False;
      Result.EditorBg := $00FFFFFF;               // #FFFFFF
      Result.EditorFg := $003B3B3B;               // #3B3B3B
      Result.EditorLineHighlight := $00F7F4F2;    // #F2F4F7
      Result.EditorSelection := $00FFD6AD;        // #ADD6FF
      Result.EditorFindMatch := $00A6D6FF;        // #FFD6A6
      Result.LineNumberFg := $0081766E;           // #6E7681
      Result.LineNumberActiveFg := $001E1E1E;     // #1E1E1E
      Result.IndentGuideColor := $00D3D3D3;       // #D3D3D3
      Result.WhitespaceColor := $00C8C8C8;        // #C8C8C8
      Result.RulerColor := $00E0E0E0;             // #E0E0E0
      Result.ActivityBarBg := $00F8F8F8;          // #F8F8F8
      Result.ActivityBarFg := $001E1E1E;          // #1E1E1E
      Result.ActivityBarInactiveFg := $00616161;  // #616161
      Result.ActivityBarActiveBorder := $00B85F00;// #005FB8
      Result.ActivityBarBadgeBg := $00B85F00;     // #005FB8
      Result.ActivityBarBadgeFg := $00FFFFFF;     // #FFFFFF
      Result.SideBarBg := $00F8F8F8;              // #F8F8F8
      Result.SideBarFg := $003B3B3B;              // #3B3B3B
      Result.SideBarBorder := $00E5E5E5;          // #E5E5E5
      Result.SideBarSectionBg := $00EFEFEF;       // #EFEFEF
      Result.TitleBarBg := $00F8F8F8;             // #F8F8F8
      Result.TitleBarFg := $001E1E1E;             // #1E1E1E
      Result.TitleBarBorder := $00E5E5E5;         // #E5E5E5
      Result.TabsBg := $00F8F8F8;                 // #F8F8F8
      Result.TabActiveBg := $00FFFFFF;            // #FFFFFF
      Result.TabActiveFg := $003B3B3B;            // #3B3B3B
      Result.TabActiveBorderTop := $00B85F00;     // #005FB8
      Result.TabInactiveBg := $00F8F8F8;          // #F8F8F8
      Result.TabInactiveFg := $00616161;          // #616161
      Result.TabBorder := $00E5E5E5;              // #E5E5E5
      Result.BreadcrumbBg := $00FFFFFF;           // #FFFFFF
      Result.BreadcrumbFg := $00616161;           // #616161
      Result.BreadcrumbFocusFg := $001E1E1E;      // #1E1E1E
      Result.StatusBarBg := $00F8F8F8;            // #F8F8F8
      Result.StatusBarFg := $003B3B3B;            // #3B3B3B
      Result.StatusBarBorder := $00E5E5E5;        // #E5E5E5
      Result.StatusBarRemoteBg := $00B85F00;      // #005FB8
      Result.StatusBarRemoteFg := $00FFFFFF;      // #FFFFFF
      Result.WidgetBg := $00F3F3F3;               // #F3F3F3
      Result.WidgetBorder := $00CECECE;           // #CECECE
      Result.InputBg := $00FFFFFF;                // #FFFFFF
      Result.InputFg := $003B3B3B;                // #3B3B3B
      Result.InputBorder := $00CECECE;            // #CECECE
      Result.ButtonBg := $00B85F00;               // #005FB8
      Result.ButtonFg := $00FFFFFF;               // #FFFFFF
      Result.AccentPrimary := $00B85F00;          // #005FB8
      Result.AccentSecondary := $00D47800;        // #0078D4
      Result.AccentGreen := $00107C10;            // #107C10
      Result.AccentOrange := $000070B8;           // #B87000
      Result.AccentCyan := $00996800;             // #006899
      Result.MinimapBg := $00FFFFFF;              // #FFFFFF
      Result.MinimapSlider := $00D0D0D0;          // #D0D0D0
    end;

    vctMonokai:
    begin
      Result.Name := 'Monokai Classic';
      Result.ShortName := 'Monokai';
      Result.IsDark := True;
      Result.EditorBg := $00222827;               // #272822
      Result.EditorFg := $00F2F8F8;               // #F8F8F2
      Result.EditorLineHighlight := $00323D3E;    // #3E3D32
      Result.EditorSelection := $003E4849;        // #49483E
      Result.EditorFindMatch := $001F97FD;        // #FD971F
      Result.LineNumberFg := $008A9090;           // #90908A
      Result.LineNumberActiveFg := $00BFC2C2;     // #C2C2BF
      Result.IndentGuideColor := $00414746;       // #464741
      Result.WhitespaceColor := $00414746;        // #464741
      Result.RulerColor := $00394341;             // #414339
      Result.ActivityBarBg := $00222827;          // #272822
      Result.ActivityBarFg := $00F2F8F8;          // #F8F8F2
      Result.ActivityBarInactiveFg := $008A9090;  // #90908A
      Result.ActivityBarActiveBorder := $007226F9;// #F92672
      Result.ActivityBarBadgeBg := $001862AC;     // #AC6218
      Result.ActivityBarBadgeFg := $00FFFFFF;     // #FFFFFF
      Result.SideBarBg := $001C1F1E;              // #1E1F1C
      Result.SideBarFg := $00C7CCCC;              // #CCCCC7
      Result.SideBarBorder := $00394341;          // #414339
      Result.SideBarSectionBg := $00222827;       // #272822
      Result.TitleBarBg := $001C1F1E;             // #1E1F1C
      Result.TitleBarFg := $00F2F8F8;             // #F8F8F2
      Result.TitleBarBorder := $00394341;         // #414339
      Result.TabsBg := $001C1F1E;                 // #1E1F1C
      Result.TabActiveBg := $00222827;            // #272822
      Result.TabActiveFg := $00F2F8F8;            // #F8F8F2
      Result.TabActiveBorderTop := $007226F9;     // #F92672
      Result.TabInactiveBg := $002F3534;          // #34352F
      Result.TabInactiveFg := $00C7CCCC;          // #CCCCC7
      Result.TabBorder := $001C1F1E;              // #1E1F1C
      Result.BreadcrumbBg := $00222827;           // #272822
      Result.BreadcrumbFg := $008A9090;           // #90908A
      Result.BreadcrumbFocusFg := $00F2F8F8;      // #F8F8F2
      Result.StatusBarBg := $00394341;            // #414339
      Result.StatusBarFg := $00F2F8F8;            // #F8F8F2
      Result.StatusBarBorder := $00394341;        // #414339
      Result.StatusBarRemoteBg := $001862AC;      // #AC6218
      Result.StatusBarRemoteFg := $00FFFFFF;      // #FFFFFF
      Result.WidgetBg := $001C1F1E;               // #1E1F1C
      Result.WidgetBorder := $00394341;           // #414339
      Result.InputBg := $00394341;                // #414339
      Result.InputFg := $00F2F8F8;                // #F8F8F2
      Result.InputBorder := $005E7175;            // #75715E
      Result.ButtonBg := $005E7175;               // #75715E
      Result.ButtonFg := $00FFFFFF;               // #FFFFFF
      Result.AccentPrimary := $002EE2A6;          // #A6E22E
      Result.AccentSecondary := $007226F9;        // #F92672
      Result.AccentGreen := $002EE2A6;            // #A6E22E
      Result.AccentOrange := $001F97FD;           // #FD971F
      Result.AccentCyan := $00EFD966;             // #66D9EF
      Result.MinimapBg := $00222827;              // #272822
      Result.MinimapSlider := $005E7175;          // #75715E
    end;
  else
    Result := GetVSCodeThemePalette(vctDracula);
  end;
end;

function GetVSCodeThemeName(ATheme: TVSCodeThemeId): string;
begin
  Result := GetVSCodeThemePalette(ATheme).Name;
end;

function GetVSCodeLayoutName(ALayout: TVSCodeLayoutStyle): string;
begin
  case ALayout of
    vlsModern2026:       Result := 'Estilo 2 — Modern 2026 Floating Cards';
    vlsCompactBroadcast: Result := 'Estilo 3 — Compact Broadcast (Palco)';
  else
    Result := 'Estilo 1 — Dracula IDE Cl'#225'ssico';
  end;
end;

function GetDefaultVSCodeIniPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
end;

function ThemeToKey(ATheme: TVSCodeThemeId): string;
begin
  case ATheme of
    vct2026Dark:    Result := 'VS Code 2026 Dark';
    vctDarkModern:  Result := 'Dark Modern';
    vctLightModern: Result := 'Light Modern';
    vctMonokai:     Result := 'Monokai Classic';
  else
    Result := 'Dracula Official';
  end;
end;

function KeyToTheme(const S: string): TVSCodeThemeId;
var
  U: string;
begin
  U := UpperCase(Trim(S));
  if (Pos('2026', U) > 0) then Result := vct2026Dark
  else if (Pos('DARK MODERN', U) > 0) then Result := vctDarkModern
  else if (Pos('LIGHT', U) > 0) then Result := vctLightModern
  else if (Pos('MONOKAI', U) > 0) then Result := vctMonokai
  else Result := vctDracula;
end;

function LayoutToKey(ALayout: TVSCodeLayoutStyle): string;
begin
  case ALayout of
    vlsModern2026:       Result := 'modern-2026-floating';
    vlsCompactBroadcast: Result := 'compact-broadcast';
  else
    Result := 'classic-ide';
  end;
end;

function KeyToLayout(const S: string): TVSCodeLayoutStyle;
var
  U: string;
begin
  U := LowerCase(Trim(S));
  if (Pos('modern', U) > 0) or (Pos('2026', U) > 0) or (Pos('floating', U) > 0) then
    Result := vlsModern2026
  else if (Pos('compact', U) > 0) or (Pos('broadcast', U) > 0) then
    Result := vlsCompactBroadcast
  else
    Result := vlsClassicIDE;
end;

function LineNumbersToKey(AMode: TVSCodeLineNumbersMode): string;
begin
  case AMode of
    vlnRelative: Result := 'relative';
    vlnOff:      Result := 'off';
  else
    Result := 'on';
  end;
end;

function KeyToLineNumbers(const S: string): TVSCodeLineNumbersMode;
var
  U: string;
begin
  U := LowerCase(Trim(S));
  if U = 'relative' then Result := vlnRelative
  else if U = 'off' then Result := vlnOff
  else Result := vlnOn;
end;

function WhitespaceToKey(AMode: TVSCodeWhitespaceMode): string;
begin
  case AMode of
    vwsBoundary: Result := 'boundary';
    vwsAll:      Result := 'all';
  else
    Result := 'none';
  end;
end;

function KeyToWhitespace(const S: string): TVSCodeWhitespaceMode;
var
  U: string;
begin
  U := LowerCase(Trim(S));
  if U = 'boundary' then Result := vwsBoundary
  else if U = 'all' then Result := vwsAll
  else Result := vwsNone;
end;

function MinimapAutoToKey(AMode: TVSCodeMinimapAutohide): string;
begin
  if AMode = vmaNone then Result := 'none'
  else Result := 'mouseover';
end;

function KeyToMinimapAuto(const S: string): TVSCodeMinimapAutohide;
begin
  if LowerCase(Trim(S)) = 'none' then Result := vmaNone
  else Result := vmaMouseOver;
end;

function MinimapSizeToKey(AMode: TVSCodeMinimapSize): string;
begin
  if AMode = vmsProportional then Result := 'proportional'
  else Result := 'fill';
end;

function KeyToMinimapSize(const S: string): TVSCodeMinimapSize;
begin
  if LowerCase(Trim(S)) = 'proportional' then Result := vmsProportional
  else Result := vmsFill;
end;

function CursorStyleToKey(AMode: TVSCodeCursorStyle): string;
begin
  case AMode of
    vcsBlock:     Result := 'block';
    vcsUnderline: Result := 'underline';
  else
    Result := 'line';
  end;
end;

function KeyToCursorStyle(const S: string): TVSCodeCursorStyle;
var
  U: string;
begin
  U := LowerCase(Trim(S));
  if U = 'block' then Result := vcsBlock
  else if U = 'underline' then Result := vcsUnderline
  else Result := vcsLine;
end;

function AutoSaveToKey(AMode: TVSCodeAutoSaveMode): string;
begin
  if AMode = vasOff then Result := 'off'
  else Result := 'afterDelay';
end;

function KeyToAutoSave(const S: string): TVSCodeAutoSaveMode;
begin
  if LowerCase(Trim(S)) = 'off' then Result := vasOff
  else Result := vasAfterDelay;
end;

function LoadVSCodeSettingsFromINI(const AIniPath: string): TVSCodeSettings;
var
  Ini: TIniFile;
  LegacyFont: Integer;
begin
  Result := DefaultVSCodeSettings;
  if not FileExists(AIniPath) then Exit;

  Ini := TIniFile.Create(AIniPath);
  try
    { Aproveita fonte legada do CONFIG se editor.fontSize ainda nao gravado }
    LegacyFont := StrToIntDef(Trim(Ini.ReadString('CONFIG', 'TAM_FONTE_DESTAQUES', '')), 0);
    if (LegacyFont >= 8) and (LegacyFont <= 36) then
      Result.FontSize := LegacyFont;

    Result.ColorTheme := KeyToTheme(Ini.ReadString('VSCODE_WORKBENCH', 'ColorTheme', ThemeToKey(Result.ColorTheme)));
    Result.LayoutStyle := KeyToLayout(Ini.ReadString('VSCODE_WORKBENCH', 'LayoutStyle', LayoutToKey(Result.LayoutStyle)));
    Result.ActivityBarVisible := Ini.ReadBool('VSCODE_WORKBENCH', 'ActivityBarVisible', Result.ActivityBarVisible);
    Result.SideBarVisible := Ini.ReadBool('VSCODE_WORKBENCH', 'SideBarVisible', Result.SideBarVisible);
    Result.SideBarWidth := ClampInt(Ini.ReadInteger('VSCODE_WORKBENCH', 'SideBarWidth', Result.SideBarWidth), 180, 480);
    Result.StatusBarVisible := Ini.ReadBool('VSCODE_WORKBENCH', 'StatusBarVisible', Result.StatusBarVisible);
    Result.BreadcrumbsEnabled := Ini.ReadBool('VSCODE_WORKBENCH', 'BreadcrumbsEnabled', Result.BreadcrumbsEnabled);

    Result.FontFamily := Trim(Ini.ReadString('VSCODE_EDITOR', 'FontFamily', Result.FontFamily));
    if Result.FontFamily = '' then Result.FontFamily := 'Consolas';
    Result.FontSize := ClampInt(Ini.ReadInteger('VSCODE_EDITOR', 'FontSize', Result.FontSize), 8, 36);
    Result.LineNumbers := KeyToLineNumbers(Ini.ReadString('VSCODE_EDITOR', 'LineNumbers', LineNumbersToKey(Result.LineNumbers)));
    Result.RenderLineHighlight := Ini.ReadBool('VSCODE_EDITOR', 'RenderLineHighlight', Result.RenderLineHighlight);
    Result.RenderWhitespace := KeyToWhitespace(Ini.ReadString('VSCODE_EDITOR', 'RenderWhitespace', WhitespaceToKey(Result.RenderWhitespace)));
    Result.GuidesIndentation := Ini.ReadBool('VSCODE_EDITOR', 'GuidesIndentation', Result.GuidesIndentation);
    Result.RulerColumn := ClampInt(Ini.ReadInteger('VSCODE_EDITOR', 'RulerColumn', Result.RulerColumn), 0, 240);
    Result.MinimapEnabled := Ini.ReadBool('VSCODE_EDITOR', 'MinimapEnabled', Result.MinimapEnabled);
    Result.MinimapAutohide := KeyToMinimapAuto(Ini.ReadString('VSCODE_EDITOR', 'MinimapAutohide', MinimapAutoToKey(Result.MinimapAutohide)));
    Result.MinimapSize := KeyToMinimapSize(Ini.ReadString('VSCODE_EDITOR', 'MinimapSize', MinimapSizeToKey(Result.MinimapSize)));
    Result.TabSize := ClampInt(Ini.ReadInteger('VSCODE_EDITOR', 'TabSize', Result.TabSize), 1, 8);
    Result.InsertSpaces := Ini.ReadBool('VSCODE_EDITOR', 'InsertSpaces', Result.InsertSpaces);
    Result.WordWrap := Ini.ReadBool('VSCODE_EDITOR', 'WordWrap', Result.WordWrap);
    Result.AutoClosingBrackets := Ini.ReadBool('VSCODE_EDITOR', 'AutoClosingBrackets', Result.AutoClosingBrackets);
    Result.AutoClosingQuotes := Ini.ReadBool('VSCODE_EDITOR', 'AutoClosingQuotes', Result.AutoClosingQuotes);
    Result.AutoSurround := Ini.ReadBool('VSCODE_EDITOR', 'AutoSurround', Result.AutoSurround);
    Result.AutoIndent := Ini.ReadBool('VSCODE_EDITOR', 'AutoIndent', Result.AutoIndent);
    Result.QuickSuggestions := Ini.ReadBool('VSCODE_EDITOR', 'QuickSuggestions', Result.QuickSuggestions);
    Result.CursorStyle := KeyToCursorStyle(Ini.ReadString('VSCODE_EDITOR', 'CursorStyle', CursorStyleToKey(Result.CursorStyle)));
    Result.MouseWheelZoom := Ini.ReadBool('VSCODE_EDITOR', 'MouseWheelZoom', Result.MouseWheelZoom);
    Result.TrimTrailingWhitespaceOnSave := Ini.ReadBool('VSCODE_EDITOR', 'TrimTrailingWhitespaceOnSave', Result.TrimTrailingWhitespaceOnSave);
    Result.AutoSave := KeyToAutoSave(Ini.ReadString('VSCODE_EDITOR', 'AutoSave', AutoSaveToKey(Result.AutoSave)));
    Result.AutoSaveDelayMs := ClampInt(Ini.ReadInteger('VSCODE_EDITOR', 'AutoSaveDelayMs', Result.AutoSaveDelayMs), 300, 15000);
  finally
    Ini.Free;
  end;
end;

procedure SaveVSCodeSettingsToINI(const AIniPath: string; const ACfg: TVSCodeSettings);
var
  Ini: TIniFile;
  Dir: string;
begin
  Dir := ExtractFileDir(AIniPath);
  if (Dir <> '') and not DirectoryExists(Dir) then
    ForceDirectories(Dir);

  Ini := TIniFile.Create(AIniPath);
  try
    Ini.WriteString('VSCODE_WORKBENCH', 'ColorTheme', ThemeToKey(ACfg.ColorTheme));
    Ini.WriteString('VSCODE_WORKBENCH', 'LayoutStyle', LayoutToKey(ACfg.LayoutStyle));
    Ini.WriteBool('VSCODE_WORKBENCH', 'ActivityBarVisible', ACfg.ActivityBarVisible);
    Ini.WriteBool('VSCODE_WORKBENCH', 'SideBarVisible', ACfg.SideBarVisible);
    Ini.WriteInteger('VSCODE_WORKBENCH', 'SideBarWidth', ClampInt(ACfg.SideBarWidth, 180, 480));
    Ini.WriteBool('VSCODE_WORKBENCH', 'StatusBarVisible', ACfg.StatusBarVisible);
    Ini.WriteBool('VSCODE_WORKBENCH', 'BreadcrumbsEnabled', ACfg.BreadcrumbsEnabled);

    Ini.WriteString('VSCODE_EDITOR', 'FontFamily', ACfg.FontFamily);
    Ini.WriteInteger('VSCODE_EDITOR', 'FontSize', ClampInt(ACfg.FontSize, 8, 36));
    Ini.WriteString('VSCODE_EDITOR', 'LineNumbers', LineNumbersToKey(ACfg.LineNumbers));
    Ini.WriteBool('VSCODE_EDITOR', 'RenderLineHighlight', ACfg.RenderLineHighlight);
    Ini.WriteString('VSCODE_EDITOR', 'RenderWhitespace', WhitespaceToKey(ACfg.RenderWhitespace));
    Ini.WriteBool('VSCODE_EDITOR', 'GuidesIndentation', ACfg.GuidesIndentation);
    Ini.WriteInteger('VSCODE_EDITOR', 'RulerColumn', ClampInt(ACfg.RulerColumn, 0, 240));
    Ini.WriteBool('VSCODE_EDITOR', 'MinimapEnabled', ACfg.MinimapEnabled);
    Ini.WriteString('VSCODE_EDITOR', 'MinimapAutohide', MinimapAutoToKey(ACfg.MinimapAutohide));
    Ini.WriteString('VSCODE_EDITOR', 'MinimapSize', MinimapSizeToKey(ACfg.MinimapSize));
    Ini.WriteInteger('VSCODE_EDITOR', 'TabSize', ClampInt(ACfg.TabSize, 1, 8));
    Ini.WriteBool('VSCODE_EDITOR', 'InsertSpaces', ACfg.InsertSpaces);
    Ini.WriteBool('VSCODE_EDITOR', 'WordWrap', ACfg.WordWrap);
    Ini.WriteBool('VSCODE_EDITOR', 'AutoClosingBrackets', ACfg.AutoClosingBrackets);
    Ini.WriteBool('VSCODE_EDITOR', 'AutoClosingQuotes', ACfg.AutoClosingQuotes);
    Ini.WriteBool('VSCODE_EDITOR', 'AutoSurround', ACfg.AutoSurround);
    Ini.WriteBool('VSCODE_EDITOR', 'AutoIndent', ACfg.AutoIndent);
    Ini.WriteBool('VSCODE_EDITOR', 'QuickSuggestions', ACfg.QuickSuggestions);
    Ini.WriteString('VSCODE_EDITOR', 'CursorStyle', CursorStyleToKey(ACfg.CursorStyle));
    Ini.WriteBool('VSCODE_EDITOR', 'MouseWheelZoom', ACfg.MouseWheelZoom);
    Ini.WriteBool('VSCODE_EDITOR', 'TrimTrailingWhitespaceOnSave', ACfg.TrimTrailingWhitespaceOnSave);
    Ini.WriteString('VSCODE_EDITOR', 'AutoSave', AutoSaveToKey(ACfg.AutoSave));
    Ini.WriteInteger('VSCODE_EDITOR', 'AutoSaveDelayMs', ClampInt(ACfg.AutoSaveDelayMs, 300, 15000));
  finally
    Ini.Free;
  end;
end;

function BoolToJson(B: Boolean): string;
begin
  if B then Result := 'true' else Result := 'false';
end;

function EscapeJsonStr(const S: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    if S[I] = '\' then Result := Result + '\\'
    else if S[I] = '"' then Result := Result + '\"'
    else Result := Result + S[I];
  end;
end;

function VSCodeSettingsToJSON(const ACfg: TVSCodeSettings): string;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.Add('{');
    SL.Add('  "workbench.colorTheme": "' + EscapeJsonStr(ThemeToKey(ACfg.ColorTheme)) + '",');
    SL.Add('  "workbench.layoutStyle": "' + EscapeJsonStr(LayoutToKey(ACfg.LayoutStyle)) + '",');
    SL.Add('  "workbench.activityBar.visible": ' + BoolToJson(ACfg.ActivityBarVisible) + ',');
    SL.Add('  "workbench.sideBar.visible": ' + BoolToJson(ACfg.SideBarVisible) + ',');
    SL.Add('  "workbench.sideBar.width": ' + IntToStr(ACfg.SideBarWidth) + ',');
    SL.Add('  "workbench.statusBar.visible": ' + BoolToJson(ACfg.StatusBarVisible) + ',');
    SL.Add('  "breadcrumbs.enabled": ' + BoolToJson(ACfg.BreadcrumbsEnabled) + ',');
    SL.Add('  "editor.fontFamily": "' + EscapeJsonStr(ACfg.FontFamily) + '",');
    SL.Add('  "editor.fontSize": ' + IntToStr(ACfg.FontSize) + ',');
    SL.Add('  "editor.lineNumbers": "' + LineNumbersToKey(ACfg.LineNumbers) + '",');
    SL.Add('  "editor.renderLineHighlight": ' + BoolToJson(ACfg.RenderLineHighlight) + ',');
    SL.Add('  "editor.renderWhitespace": "' + WhitespaceToKey(ACfg.RenderWhitespace) + '",');
    SL.Add('  "editor.guides.indentation": ' + BoolToJson(ACfg.GuidesIndentation) + ',');
    SL.Add('  "editor.rulerColumn": ' + IntToStr(ACfg.RulerColumn) + ',');
    SL.Add('  "editor.minimap.enabled": ' + BoolToJson(ACfg.MinimapEnabled) + ',');
    SL.Add('  "editor.minimap.autohide": "' + MinimapAutoToKey(ACfg.MinimapAutohide) + '",');
    SL.Add('  "editor.minimap.size": "' + MinimapSizeToKey(ACfg.MinimapSize) + '",');
    SL.Add('  "editor.tabSize": ' + IntToStr(ACfg.TabSize) + ',');
    SL.Add('  "editor.insertSpaces": ' + BoolToJson(ACfg.InsertSpaces) + ',');
    SL.Add('  "editor.wordWrap": ' + BoolToJson(ACfg.WordWrap) + ',');
    SL.Add('  "editor.autoClosingBrackets": ' + BoolToJson(ACfg.AutoClosingBrackets) + ',');
    SL.Add('  "editor.autoClosingQuotes": ' + BoolToJson(ACfg.AutoClosingQuotes) + ',');
    SL.Add('  "editor.autoSurround": ' + BoolToJson(ACfg.AutoSurround) + ',');
    SL.Add('  "editor.autoIndent": ' + BoolToJson(ACfg.AutoIndent) + ',');
    SL.Add('  "editor.quickSuggestions": ' + BoolToJson(ACfg.QuickSuggestions) + ',');
    SL.Add('  "editor.cursorStyle": "' + CursorStyleToKey(ACfg.CursorStyle) + '",');
    SL.Add('  "editor.mouseWheelZoom": ' + BoolToJson(ACfg.MouseWheelZoom) + ',');
    SL.Add('  "files.trimTrailingWhitespace": ' + BoolToJson(ACfg.TrimTrailingWhitespaceOnSave) + ',');
    SL.Add('  "files.autoSave": "' + AutoSaveToKey(ACfg.AutoSave) + '",');
    SL.Add('  "files.autoSaveDelay": ' + IntToStr(ACfg.AutoSaveDelayMs));
    SL.Add('}');
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

function ExtractJsonValue(const AJson, AKey: string; out AVal: string; out AIsQuoted: Boolean): Boolean;
var
  KeyToken: string;
  P, N, Ini: Integer;
begin
  Result := False;
  AVal := '';
  AIsQuoted := False;
  KeyToken := '"' + AKey + '"';
  P := Pos(KeyToken, AJson);
  if P <= 0 then Exit;
  P := P + Length(KeyToken);
  N := Length(AJson);
  while (P <= N) and (AJson[P] <> ':') do Inc(P);
  if (P > N) or (AJson[P] <> ':') then Exit;
  Inc(P);
  while (P <= N) and (AJson[P] in [' ', #9, #13, #10]) do Inc(P);
  if P > N then Exit;

  if AJson[P] = '"' then
  begin
    AIsQuoted := True;
    Inc(P);
    while P <= N do
    begin
      if (AJson[P] = '\') and (P < N) then
      begin
        AVal := AVal + AJson[P + 1];
        Inc(P, 2);
        Continue;
      end;
      if AJson[P] = '"' then
      begin
        Result := True;
        Exit;
      end;
      AVal := AVal + AJson[P];
      Inc(P);
    end;
  end
  else
  begin
    Ini := P;
    while (P <= N) and not (AJson[P] in [',', '}', #13, #10]) do Inc(P);
    AVal := Trim(Copy(AJson, Ini, P - Ini));
    Result := AVal <> '';
  end;
end;

function JsonValToBool(const V: string; ADefault: Boolean): Boolean;
var
  L: string;
begin
  L := LowerCase(Trim(V));
  if L = 'true' then Result := True
  else if L = 'false' then Result := False
  else Result := ADefault;
end;

function ParseVSCodeJSONSettings(const AJson: string; var ACfg: TVSCodeSettings): Boolean;
var
  V: string;
  Q: Boolean;
  AnyHit: Boolean;
begin
  AnyHit := False;
  if ExtractJsonValue(AJson, 'workbench.colorTheme', V, Q) then begin ACfg.ColorTheme := KeyToTheme(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'workbench.layoutStyle', V, Q) then begin ACfg.LayoutStyle := KeyToLayout(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'workbench.activityBar.visible', V, Q) then begin ACfg.ActivityBarVisible := JsonValToBool(V, ACfg.ActivityBarVisible); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'workbench.sideBar.visible', V, Q) then begin ACfg.SideBarVisible := JsonValToBool(V, ACfg.SideBarVisible); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'workbench.sideBar.width', V, Q) then begin ACfg.SideBarWidth := ClampInt(StrToIntDef(V, ACfg.SideBarWidth), 180, 480); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'workbench.statusBar.visible', V, Q) then begin ACfg.StatusBarVisible := JsonValToBool(V, ACfg.StatusBarVisible); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'breadcrumbs.enabled', V, Q) then begin ACfg.BreadcrumbsEnabled := JsonValToBool(V, ACfg.BreadcrumbsEnabled); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.fontFamily', V, Q) then begin if Trim(V) <> '' then ACfg.FontFamily := Trim(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.fontSize', V, Q) then begin ACfg.FontSize := ClampInt(StrToIntDef(V, ACfg.FontSize), 8, 36); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.lineNumbers', V, Q) then begin ACfg.LineNumbers := KeyToLineNumbers(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.renderLineHighlight', V, Q) then begin ACfg.RenderLineHighlight := JsonValToBool(V, ACfg.RenderLineHighlight); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.renderWhitespace', V, Q) then begin ACfg.RenderWhitespace := KeyToWhitespace(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.guides.indentation', V, Q) then begin ACfg.GuidesIndentation := JsonValToBool(V, ACfg.GuidesIndentation); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.rulerColumn', V, Q) then begin ACfg.RulerColumn := ClampInt(StrToIntDef(V, ACfg.RulerColumn), 0, 240); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.minimap.enabled', V, Q) then begin ACfg.MinimapEnabled := JsonValToBool(V, ACfg.MinimapEnabled); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.minimap.autohide', V, Q) then begin ACfg.MinimapAutohide := KeyToMinimapAuto(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.minimap.size', V, Q) then begin ACfg.MinimapSize := KeyToMinimapSize(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.tabSize', V, Q) then begin ACfg.TabSize := ClampInt(StrToIntDef(V, ACfg.TabSize), 1, 8); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.insertSpaces', V, Q) then begin ACfg.InsertSpaces := JsonValToBool(V, ACfg.InsertSpaces); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.wordWrap', V, Q) then
  begin
    if Q then
      ACfg.WordWrap := LowerCase(Trim(V)) <> 'off'
    else
      ACfg.WordWrap := JsonValToBool(V, ACfg.WordWrap);
    AnyHit := True;
  end;
  if ExtractJsonValue(AJson, 'editor.autoClosingBrackets', V, Q) then
  begin
    if Q then
      ACfg.AutoClosingBrackets := LowerCase(Trim(V)) <> 'never'
    else
      ACfg.AutoClosingBrackets := JsonValToBool(V, ACfg.AutoClosingBrackets);
    AnyHit := True;
  end;
  if ExtractJsonValue(AJson, 'editor.autoClosingQuotes', V, Q) then
  begin
    if Q then
      ACfg.AutoClosingQuotes := LowerCase(Trim(V)) <> 'never'
    else
      ACfg.AutoClosingQuotes := JsonValToBool(V, ACfg.AutoClosingQuotes);
    AnyHit := True;
  end;
  if ExtractJsonValue(AJson, 'editor.autoSurround', V, Q) then
  begin
    if Q then
      ACfg.AutoSurround := LowerCase(Trim(V)) <> 'never'
    else
      ACfg.AutoSurround := JsonValToBool(V, ACfg.AutoSurround);
    AnyHit := True;
  end;
  if ExtractJsonValue(AJson, 'editor.autoIndent', V, Q) then
  begin
    if Q then
      ACfg.AutoIndent := LowerCase(Trim(V)) <> 'none'
    else
      ACfg.AutoIndent := JsonValToBool(V, ACfg.AutoIndent);
    AnyHit := True;
  end;
  if ExtractJsonValue(AJson, 'editor.quickSuggestions', V, Q) then begin ACfg.QuickSuggestions := JsonValToBool(V, ACfg.QuickSuggestions); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.cursorStyle', V, Q) then begin ACfg.CursorStyle := KeyToCursorStyle(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'editor.mouseWheelZoom', V, Q) then begin ACfg.MouseWheelZoom := JsonValToBool(V, ACfg.MouseWheelZoom); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'files.trimTrailingWhitespace', V, Q) then begin ACfg.TrimTrailingWhitespaceOnSave := JsonValToBool(V, ACfg.TrimTrailingWhitespaceOnSave); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'files.autoSave', V, Q) then begin ACfg.AutoSave := KeyToAutoSave(V); AnyHit := True; end;
  if ExtractJsonValue(AJson, 'files.autoSaveDelay', V, Q) then begin ACfg.AutoSaveDelayMs := ClampInt(StrToIntDef(V, ACfg.AutoSaveDelayMs), 300, 15000); AnyHit := True; end;
  Result := AnyHit;
end;

end.
