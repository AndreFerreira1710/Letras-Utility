unit uVSCodeEditorWidgets;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Math,
  uVSCodeThemeConfig, uWebInput;

type
  TVSCodeActivityView = (
    vavExplorer,
    vavSearch,
    vavSnippets,
    vavOutline,
    vavSettings
  );

  TActivityViewEvent = procedure(Sender: TObject; AView: TVSCodeActivityView) of object;

  TVSCodeActivityBar = class(TCustomControl)
  private
    FActiveView: TVSCodeActivityView;
    FSideBarOpen: Boolean;
    FSnippetsCount: Integer;
    FPalette: TVSCodeThemePalette;
    FHoverIndex: Integer;
    FOnSelectView: TActivityViewEvent;
    FBackBmp: TBitmap;
    procedure SetActiveView(const Value: TVSCodeActivityView);
    procedure SetSideBarOpen(const Value: Boolean);
    procedure SetSnippetsCount(const Value: Integer);
    procedure SetPalette(const Value: TVSCodeThemePalette);
    function HitTestView(Y: Integer): Integer;
    function ItemRectForIndex(AIdx: Integer): TRect;
    procedure UpdateHintForIndex(AIdx: Integer);
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property ActiveView: TVSCodeActivityView read FActiveView write SetActiveView;
    property SideBarOpen: Boolean read FSideBarOpen write SetSideBarOpen;
    property SnippetsCount: Integer read FSnippetsCount write SetSnippetsCount;
    property Palette: TVSCodeThemePalette read FPalette write SetPalette;
    property OnSelectView: TActivityViewEvent read FOnSelectView write FOnSelectView;
  end;

  TVSCodeLineGutter = class(TCustomControl)
  private
    FMemo: TWebIBMemo;
    FLineNumbersMode: TVSCodeLineNumbersMode;
    FPalette: TVSCodeThemePalette;
    FBackBmp: TBitmap;
    procedure SetMemo(const Value: TWebIBMemo);
    procedure SetLineNumbersMode(const Value: TVSCodeLineNumbersMode);
    procedure SetPalette(const Value: TVSCodeThemePalette);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SincronizarComMemo;
    property Memo: TWebIBMemo read FMemo write SetMemo;
    property LineNumbersMode: TVSCodeLineNumbersMode read FLineNumbersMode write SetLineNumbersMode;
    property Palette: TVSCodeThemePalette read FPalette write SetPalette;
  end;

  TVSCodeMinimap = class(TCustomControl)
  private
    FMemo: TWebIBMemo;
    FPalette: TVSCodeThemePalette;
    FAutohideMode: TVSCodeMinimapAutohide;
    FSizeMode: TVSCodeMinimapSize;
    FSearchTerm: string;
    FMouseInside: Boolean;
    FDragging: Boolean;
    FBackBmp: TBitmap;
    procedure SetMemo(const Value: TWebIBMemo);
    procedure SetPalette(const Value: TVSCodeThemePalette);
    procedure SetAutohideMode(const Value: TVSCodeMinimapAutohide);
    procedure SetSizeMode(const Value: TVSCodeMinimapSize);
    procedure SetSearchTerm(const Value: string);
    procedure ScrollMemoFromY(Y: Integer);
    function CalcLineHeightAndMaxVis(out AFirstVis, AVisLines, ATotalLines: Integer;
      out ALnStepPx: Double): Boolean;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SincronizarComMemo;
    property Memo: TWebIBMemo read FMemo write SetMemo;
    property Palette: TVSCodeThemePalette read FPalette write SetPalette;
    property AutohideMode: TVSCodeMinimapAutohide read FAutohideMode write SetAutohideMode;
    property SizeMode: TVSCodeMinimapSize read FSizeMode write SetSizeMode;
    property SearchTerm: string read FSearchTerm write SetSearchTerm;
  end;

implementation

{ TVSCodeActivityBar }

constructor TVSCodeActivityBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Width := 48;
  FActiveView := vavExplorer;
  FSideBarOpen := True;
  FSnippetsCount := 0;
  FPalette := GetVSCodeThemePalette(vctDracula);
  FHoverIndex := -1;
  FBackBmp := TBitmap.Create;
  Cursor := crHandPoint;
  ShowHint := True;
end;

destructor TVSCodeActivityBar.Destroy;
begin
  FreeAndNil(FBackBmp);
  inherited Destroy;
end;

procedure TVSCodeActivityBar.SetActiveView(const Value: TVSCodeActivityView);
begin
  if FActiveView <> Value then
  begin
    FActiveView := Value;
    Invalidate;
  end;
end;

procedure TVSCodeActivityBar.SetSideBarOpen(const Value: Boolean);
begin
  if FSideBarOpen <> Value then
  begin
    FSideBarOpen := Value;
    Invalidate;
  end;
end;

procedure TVSCodeActivityBar.SetSnippetsCount(const Value: Integer);
begin
  if FSnippetsCount <> Value then
  begin
    FSnippetsCount := Value;
    Invalidate;
  end;
end;

procedure TVSCodeActivityBar.SetPalette(const Value: TVSCodeThemePalette);
begin
  FPalette := Value;
  Invalidate;
end;

procedure TVSCodeActivityBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TVSCodeActivityBar.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHoverIndex <> -1 then
  begin
    FHoverIndex := -1;
    Invalidate;
  end;
end;

function TVSCodeActivityBar.ItemRectForIndex(AIdx: Integer): TRect;
const
  ITEM_H = 48;
begin
  if AIdx = Ord(vavSettings) then
    Result := Rect(0, Max(ITEM_H * 4, Height - ITEM_H - 4), Width, Max(ITEM_H * 5, Height - 4))
  else
    Result := Rect(0, 4 + AIdx * ITEM_H, Width, 4 + (AIdx + 1) * ITEM_H);
end;

function TVSCodeActivityBar.HitTestView(Y: Integer): Integer;
var
  I: Integer;
  R: TRect;
begin
  Result := -1;
  for I := 0 to Ord(High(TVSCodeActivityView)) do
  begin
    R := ItemRectForIndex(I);
    if (Y >= R.Top) and (Y < R.Bottom) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure TVSCodeActivityBar.UpdateHintForIndex(AIdx: Integer);
begin
  case TVSCodeActivityView(AIdx) of
    vavExplorer: Hint := 'Explorer: Metadados e Destaques Recentes (Ctrl+B)';
    vavSearch:   Hint := 'Localizar e Substituir no Destaque (Ctrl+F / Ctrl+H)';
    vavSnippets: Hint := 'Snippets de Culto (Inserir Modelos)';
    vavOutline:  Hint := 'Outline: Se'#231#245'es e T'#243'picos do Destaque';
    vavSettings: Hint := 'Configura'#231#245'es do VS Code e Temas (UI + settings.json)';
  else
    Hint := '';
  end;
end;

procedure DrawVectorIcon(C: TCanvas; const R: TRect; AView: TVSCodeActivityView; AColor: TColor);
var
  CX, CY, Rad: Integer;
begin
  CX := (R.Left + R.Right) div 2;
  CY := (R.Top + R.Bottom) div 2;
  C.Pen.Color := ColorToRGB(AColor);
  C.Pen.Width := 2;
  C.Brush.Style := bsClear;

  case AView of
    vavExplorer:
    begin
      { Documento / Arquivos }
      C.MoveTo(CX - 7, CY - 9);
      C.LineTo(CX + 3, CY - 9);
      C.LineTo(CX + 8, CY - 4);
      C.LineTo(CX + 8, CY + 9);
      C.LineTo(CX - 7, CY + 9);
      C.LineTo(CX - 7, CY - 9);
      C.Pen.Width := 1;
      C.MoveTo(CX + 3, CY - 9);
      C.LineTo(CX + 3, CY - 4);
      C.LineTo(CX + 8, CY - 4);
      C.MoveTo(CX - 4, CY);
      C.LineTo(CX + 4, CY);
      C.MoveTo(CX - 4, CY + 4);
      C.LineTo(CX + 3, CY + 4);
    end;

    vavSearch:
    begin
      { Lupa }
      C.Ellipse(CX - 8, CY - 8, CX + 4, CY + 4);
      C.MoveTo(CX + 3, CY + 3);
      C.LineTo(CX + 9, CY + 9);
    end;

    vavSnippets:
    begin
      { Chave / Snippet </> }
      C.MoveTo(CX - 4, CY - 5);
      C.LineTo(CX - 9, CY);
      C.LineTo(CX - 4, CY + 5);
      C.MoveTo(CX + 4, CY - 5);
      C.LineTo(CX + 9, CY);
      C.LineTo(CX + 4, CY + 5);
      C.Pen.Width := 1;
      C.MoveTo(CX + 2, CY - 7);
      C.LineTo(CX - 2, CY + 7);
    end;

    vavOutline:
    begin
      { Lista estruturada }
      C.Pen.Width := 2;
      C.MoveTo(CX - 8, CY - 6); C.LineTo(CX - 6, CY - 6);
      C.MoveTo(CX - 3, CY - 6); C.LineTo(CX + 8, CY - 6);
      C.MoveTo(CX - 8, CY);     C.LineTo(CX - 6, CY);
      C.MoveTo(CX - 3, CY);     C.LineTo(CX + 8, CY);
      C.MoveTo(CX - 8, CY + 6); C.LineTo(CX - 6, CY + 6);
      C.MoveTo(CX - 3, CY + 6); C.LineTo(CX + 8, CY + 6);
    end;

    vavSettings:
    begin
      { Engrenagem minimalista }
      Rad := 6;
      C.Ellipse(CX - Rad, CY - Rad, CX + Rad + 1, CY + Rad + 1);
      C.Pen.Width := 1;
      C.Ellipse(CX - 2, CY - 2, CX + 3, CY + 3);
      C.Pen.Width := 2;
      C.MoveTo(CX, CY - 10); C.LineTo(CX, CY - 7);
      C.MoveTo(CX, CY + 7);  C.LineTo(CX, CY + 10);
      C.MoveTo(CX - 10, CY); C.LineTo(CX - 7, CY);
      C.MoveTo(CX + 7, CY);  C.LineTo(CX + 10, CY);
      C.MoveTo(CX - 7, CY - 7); C.LineTo(CX - 5, CY - 5);
      C.MoveTo(CX + 5, CY + 5); C.LineTo(CX + 7, CY + 7);
      C.MoveTo(CX + 7, CY - 7); C.LineTo(CX + 5, CY - 5);
      C.MoveTo(CX - 5, CY + 5); C.LineTo(CX - 7, CY + 7);
    end;
  end;
end;

procedure TVSCodeActivityBar.Paint;
var
  I: Integer;
  R, BadgeR: TRect;
  IsActive, IsHot: Boolean;
  IconCol: TColor;
  C: TCanvas;
  BadgeTxt: string;
begin
  if (Width <= 0) or (Height <= 0) then Exit;
  FBackBmp.Width := Width;
  FBackBmp.Height := Height;
  C := FBackBmp.Canvas;

  C.Brush.Style := bsSolid;
  C.Brush.Color := ColorToRGB(FPalette.ActivityBarBg);
  C.FillRect(Rect(0, 0, Width, Height));

  for I := 0 to Ord(High(TVSCodeActivityView)) do
  begin
    R := ItemRectForIndex(I);
    IsActive := FSideBarOpen and (Ord(FActiveView) = I);
    IsHot := (FHoverIndex = I);

    if IsHot and (not IsActive) then
      VSFillRectAlpha(C.Handle, R, FPalette.ActivityBarFg, 18);

    if IsActive then
    begin
      VSFillRectAlpha(C.Handle, R, FPalette.ActivityBarFg, 12);
      C.Brush.Color := ColorToRGB(FPalette.ActivityBarActiveBorder);
      C.FillRect(Rect(0, R.Top + 4, 3, R.Bottom - 4));
      IconCol := FPalette.ActivityBarFg;
    end
    else if IsHot then
      IconCol := FPalette.ActivityBarFg
    else
      IconCol := FPalette.ActivityBarInactiveFg;

    DrawVectorIcon(C, R, TVSCodeActivityView(I), IconCol);

    if (TVSCodeActivityView(I) = vavSnippets) and (FSnippetsCount > 0) then
    begin
      BadgeTxt := IntToStr(FSnippetsCount);
      BadgeR := Rect(Width - 19, R.Bottom - 19, Width - 3, R.Bottom - 4);
      C.Brush.Style := bsSolid;
      C.Brush.Color := ColorToRGB(FPalette.ActivityBarBadgeBg);
      C.Pen.Color := ColorToRGB(FPalette.ActivityBarBadgeBg);
      C.RoundRect(BadgeR.Left, BadgeR.Top, BadgeR.Right, BadgeR.Bottom, 8, 8);
      C.Brush.Style := bsClear;
      C.Font.Name := 'Segoe UI';
      C.Font.Size := 7;
      C.Font.Style := [fsBold];
      C.Font.Color := ColorToRGB(FPalette.ActivityBarBadgeFg);
      DrawText(C.Handle, PChar(BadgeTxt), Length(BadgeTxt), BadgeR,
        DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;
  end;

  { Borda direita separadora sutil }
  C.Pen.Width := 1;
  C.Pen.Color := ColorToRGB(FPalette.SideBarBorder);
  C.MoveTo(Width - 1, 0);
  C.LineTo(Width - 1, Height);

  Canvas.Draw(0, 0, FBackBmp);
end;

procedure TVSCodeActivityBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  Idx := HitTestView(Y);
  if Idx <> FHoverIndex then
  begin
    FHoverIndex := Idx;
    UpdateHintForIndex(Idx);
    Invalidate;
  end;
end;

procedure TVSCodeActivityBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then Exit;
  Idx := HitTestView(Y);
  if (Idx >= 0) and Assigned(FOnSelectView) then
    FOnSelectView(Self, TVSCodeActivityView(Idx));
end;

{ TVSCodeLineGutter }

constructor TVSCodeLineGutter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Width := 50;
  FLineNumbersMode := vlnOn;
  FPalette := GetVSCodeThemePalette(vctDracula);
  FBackBmp := TBitmap.Create;
  Cursor := crArrow;
end;

destructor TVSCodeLineGutter.Destroy;
begin
  FreeAndNil(FBackBmp);
  inherited Destroy;
end;

procedure TVSCodeLineGutter.SetMemo(const Value: TWebIBMemo);
begin
  FMemo := Value;
  SincronizarComMemo;
end;

procedure TVSCodeLineGutter.SetLineNumbersMode(const Value: TVSCodeLineNumbersMode);
begin
  if FLineNumbersMode <> Value then
  begin
    FLineNumbersMode := Value;
    Visible := Value <> vlnOff;
    SincronizarComMemo;
  end;
end;

procedure TVSCodeLineGutter.SetPalette(const Value: TVSCodeThemePalette);
begin
  FPalette := Value;
  Invalidate;
end;

procedure TVSCodeLineGutter.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TVSCodeLineGutter.SincronizarComMemo;
var
  Digits, TargetW: Integer;
begin
  Visible := FLineNumbersMode <> vlnOff;
  if not Visible then Exit;
  if (FMemo <> nil) and FMemo.HandleAllocated then
  begin
    Digits := Length(IntToStr(Max(1, FMemo.Lines.Count)));
    if Digits < 2 then Digits := 2;
    TargetW := 24 + Digits * Max(8, Abs(FMemo.Font.Height) div 2 + 2);
    if TargetW < 46 then TargetW := 46;
    if TargetW > 76 then TargetW := 76;
    if Width <> TargetW then Width := TargetW;
  end;
  Invalidate;
end;

procedure TVSCodeLineGutter.Paint;
var
  C: TCanvas;
  FmtR, NumR: TRect;
  FirstVis, CurLine, LineH, TopPad, VisCnt, I, LineIdx, DisplayVal, MaxLines: Integer;
  NumStr, LineTxt: string;
  IsActive, IsHeader: Boolean;
begin
  if (Width <= 0) or (Height <= 0) then Exit;
  FBackBmp.Width := Width;
  FBackBmp.Height := Height;
  C := FBackBmp.Canvas;

  C.Brush.Style := bsSolid;
  C.Brush.Color := ColorToRGB(FPalette.EditorBg);
  C.FillRect(Rect(0, 0, Width, Height));

  { Divisoria sutil separando gutter do editor }
  C.Pen.Color := ColorToRGB(FPalette.SideBarBorder);
  C.Pen.Width := 1;
  C.MoveTo(Width - 1, 0);
  C.LineTo(Width - 1, Height);

  if (FMemo = nil) or (not FMemo.HandleAllocated) or (FLineNumbersMode = vlnOff) then
  begin
    Canvas.Draw(0, 0, FBackBmp);
    Exit;
  end;

  C.Font.Name := FMemo.Font.Name;
  C.Font.Size := FMemo.Font.Size;
  LineH := Max(12, C.TextHeight('Wg'));
  SendMessage(FMemo.Handle, EM_GETRECT, 0, Longint(@FmtR));
  TopPad := Max(1, FmtR.Top);

  FirstVis := SendMessage(FMemo.Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
  CurLine := SendMessage(FMemo.Handle, EM_LINEFROMCHAR, FMemo.SelStart, 0);
  MaxLines := Max(1, FMemo.Lines.Count);
  VisCnt := ((Height - TopPad) div LineH) + 2;

  for I := 0 to VisCnt - 1 do
  begin
    LineIdx := FirstVis + I;
    if LineIdx >= MaxLines then Break;

    NumR := Rect(4, TopPad + I * LineH, Width - 10, TopPad + (I + 1) * LineH);
    if NumR.Top >= Height then Break;

    IsActive := (LineIdx = CurLine);
    if IsActive then
      VSFillRectAlpha(C.Handle, Rect(0, NumR.Top, Width - 1, NumR.Bottom), FPalette.EditorLineHighlight, 48);

    if FLineNumbersMode = vlnRelative then
    begin
      if IsActive then DisplayVal := LineIdx + 1
      else DisplayVal := Abs(LineIdx - CurLine);
    end
    else
      DisplayVal := LineIdx + 1;

    NumStr := IntToStr(DisplayVal);
    if IsActive then
    begin
      C.Font.Color := ColorToRGB(FPalette.LineNumberActiveFg);
      C.Font.Style := [fsBold];
    end
    else
    begin
      C.Font.Color := ColorToRGB(FPalette.LineNumberFg);
      C.Font.Style := [];
    end;

    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(NumStr), Length(NumStr), NumR,
      DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

    if LineIdx < FMemo.Lines.Count then
    begin
      LineTxt := TrimLeft(FMemo.Lines[LineIdx]);
      IsHeader := (Length(LineTxt) > 0) and (LineTxt[1] = '#');
      if IsHeader then
      begin
        C.Brush.Style := bsSolid;
        C.Brush.Color := ColorToRGB(FPalette.AccentPrimary);
        C.FillRect(Rect(Width - 7, NumR.Top + (LineH div 2) - 2, Width - 3, NumR.Top + (LineH div 2) + 2));
      end;
    end;
  end;

  Canvas.Draw(0, 0, FBackBmp);
end;

procedure TVSCodeLineGutter.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  FmtR: TRect;
  FirstVis, LineH, TopPad, TargetLine: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or (FMemo = nil) or (not FMemo.HandleAllocated) then Exit;
  Canvas.Font.Assign(FMemo.Font);
  LineH := Max(12, Canvas.TextHeight('Wg'));
  SendMessage(FMemo.Handle, EM_GETRECT, 0, Longint(@FmtR));
  TopPad := Max(1, FmtR.Top);
  FirstVis := SendMessage(FMemo.Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
  TargetLine := FirstVis + Max(0, (Y - TopPad) div LineH) + 1;
  FMemo.IrParaLinhaNumero(TargetLine);
  Invalidate;
end;

{ TVSCodeMinimap }

constructor TVSCodeMinimap.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Width := 78;
  FAutohideMode := vmaMouseOver;
  FSizeMode := vmsFill;
  FPalette := GetVSCodeThemePalette(vctDracula);
  FMouseInside := False;
  FDragging := False;
  FBackBmp := TBitmap.Create;
  Cursor := crHandPoint;
end;

destructor TVSCodeMinimap.Destroy;
begin
  FreeAndNil(FBackBmp);
  inherited Destroy;
end;

procedure TVSCodeMinimap.SetMemo(const Value: TWebIBMemo);
begin
  FMemo := Value;
  SincronizarComMemo;
end;

procedure TVSCodeMinimap.SetPalette(const Value: TVSCodeThemePalette);
begin
  FPalette := Value;
  Invalidate;
end;

procedure TVSCodeMinimap.SetAutohideMode(const Value: TVSCodeMinimapAutohide);
begin
  if FAutohideMode <> Value then
  begin
    FAutohideMode := Value;
    Invalidate;
  end;
end;

procedure TVSCodeMinimap.SetSizeMode(const Value: TVSCodeMinimapSize);
begin
  if FSizeMode <> Value then
  begin
    FSizeMode := Value;
    Invalidate;
  end;
end;

procedure TVSCodeMinimap.SetSearchTerm(const Value: string);
begin
  if FSearchTerm <> Value then
  begin
    FSearchTerm := Value;
    Invalidate;
  end;
end;

procedure TVSCodeMinimap.SincronizarComMemo;
begin
  if Visible then Invalidate;
end;

procedure TVSCodeMinimap.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TVSCodeMinimap.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FMouseInside := True;
  Invalidate;
end;

procedure TVSCodeMinimap.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FMouseInside := False;
  Invalidate;
end;

function TVSCodeMinimap.CalcLineHeightAndMaxVis(out AFirstVis, AVisLines, ATotalLines: Integer;
  out ALnStepPx: Double): Boolean;
var
  FmtR: TRect;
  LineH: Integer;
begin
  Result := False;
  AFirstVis := 0;
  AVisLines := 1;
  ATotalLines := 1;
  ALnStepPx := 3.0;
  if (FMemo = nil) or (not FMemo.HandleAllocated) then Exit;

  Canvas.Font.Assign(FMemo.Font);
  LineH := Max(12, Canvas.TextHeight('Wg'));
  SendMessage(FMemo.Handle, EM_GETRECT, 0, Longint(@FmtR));
  if FmtR.Bottom <= FmtR.Top then FmtR := FMemo.ClientRect;

  AFirstVis := SendMessage(FMemo.Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
  AVisLines := Max(1, (FmtR.Bottom - FmtR.Top) div LineH);
  ATotalLines := Max(1, FMemo.Lines.Count);

  if (FSizeMode = vmsFill) and (ATotalLines * 3 > Height - 8) then
    ALnStepPx := Max(1.2, (Height - 8) / ATotalLines)
  else
    ALnStepPx := 3.2;

  Result := True;
end;

procedure TVSCodeMinimap.Paint;
var
  C: TCanvas;
  FirstVis, VisLines, TotalLines, CurLine, I, YPx, BarW, BarH: Integer;
  StepPx: Double;
  LineTxt, SearchU: string;
  LineCol: TColor;
  SliderR: TRect;
  ShowSlider: Boolean;
begin
  if (Width <= 0) or (Height <= 0) then Exit;
  FBackBmp.Width := Width;
  FBackBmp.Height := Height;
  C := FBackBmp.Canvas;

  C.Brush.Style := bsSolid;
  C.Brush.Color := ColorToRGB(FPalette.MinimapBg);
  C.FillRect(Rect(0, 0, Width, Height));

  { Borda esquerda }
  C.Pen.Width := 1;
  C.Pen.Color := ColorToRGB(FPalette.SideBarBorder);
  C.MoveTo(0, 0);
  C.LineTo(0, Height);

  if not CalcLineHeightAndMaxVis(FirstVis, VisLines, TotalLines, StepPx) then
  begin
    Canvas.Draw(0, 0, FBackBmp);
    Exit;
  end;

  CurLine := SendMessage(FMemo.Handle, EM_LINEFROMCHAR, FMemo.SelStart, 0);
  SearchU := AnsiUpperCase(Trim(FSearchTerm));
  BarH := Max(1, Min(2, Trunc(StepPx)));

  for I := 0 to FMemo.Lines.Count - 1 do
  begin
    YPx := 4 + Round(I * StepPx);
    if YPx >= Height - 3 then Break;
    LineTxt := TrimRight(FMemo.Lines[I]);
    if Trim(LineTxt) = '' then Continue;

    BarW := Min(Width - 12, Max(4, Round(Length(LineTxt) * 0.9)));
    if (SearchU <> '') and (Pos(SearchU, AnsiUpperCase(LineTxt)) > 0) then
      LineCol := FPalette.AccentOrange
    else if (Length(TrimLeft(LineTxt)) > 0) and (TrimLeft(LineTxt)[1] = '#') then
      LineCol := FPalette.AccentPrimary
    else if (Length(TrimLeft(LineTxt)) >= 2) and (Copy(TrimLeft(LineTxt), 1, 2) = '- ') then
      LineCol := FPalette.AccentCyan
    else if I = CurLine then
      LineCol := FPalette.EditorFg
    else
      LineCol := FPalette.LineNumberFg;

    C.Brush.Color := ColorToRGB(LineCol);
    C.FillRect(Rect(6, YPx, 6 + BarW, YPx + BarH));
  end;

  { Slider do viewport atual }
  ShowSlider := (FAutohideMode = vmaNone) or FMouseInside or FDragging;
  if ShowSlider then
  begin
    SliderR := Rect(
      1,
      4 + Round(FirstVis * StepPx),
      Width - 1,
      Min(Height - 2, 4 + Round((FirstVis + VisLines) * StepPx))
    );
    if SliderR.Bottom <= SliderR.Top + 14 then
      SliderR.Bottom := Min(Height - 2, SliderR.Top + 14);
    VSFillRectAlpha(C.Handle, SliderR, FPalette.MinimapSlider, 95);
    C.Brush.Style := bsClear;
    C.Pen.Color := ColorToRGB(FPalette.AccentPrimary);
    C.Rectangle(SliderR.Left, SliderR.Top, SliderR.Right, SliderR.Bottom);
  end;

  Canvas.Draw(0, 0, FBackBmp);
end;

procedure TVSCodeMinimap.ScrollMemoFromY(Y: Integer);
var
  FirstVis, VisLines, TotalLines, TargetFirst, Delta: Integer;
  StepPx: Double;
begin
  if not CalcLineHeightAndMaxVis(FirstVis, VisLines, TotalLines, StepPx) then Exit;
  TargetFirst := Round((Y - 4) / Max(0.5, StepPx)) - (VisLines div 2);
  TargetFirst := EnsureRange(TargetFirst, 0, Max(0, TotalLines - VisLines));
  Delta := TargetFirst - FirstVis;
  if Delta <> 0 then
  begin
    SendMessage(FMemo.Handle, EM_LINESCROLL, 0, Delta);
    FMemo.Invalidate;
    Invalidate;
  end;
end;

procedure TVSCodeMinimap.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then Exit;
  FDragging := True;
  ScrollMemoFromY(Y);
end;

procedure TVSCodeMinimap.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if FDragging then
    ScrollMemoFromY(Y);
end;

procedure TVSCodeMinimap.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FDragging := False;
    Invalidate;
  end;
end;

end.
