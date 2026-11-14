unit uWebTrackBar;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ComCtrls,
  uWebButton, uWebIcons, uWebPanel;

type
  TControlColorAcc = class(TControl);

  TWebTrackBar = class(TCustomControl)
  private
    FMin: Integer;
    FMax: Integer;
    FPosition: Integer;
    FFrequency: Integer;
    FTickMarks: TTickMark;
    FTickStyle: TTickStyle;
    FOrientation: TTrackBarOrientation;
    FDragging: Boolean;
    FFiringOnChange: Boolean;
    FHot: Boolean;
    FFocused: Boolean;
    FOnChange: TNotifyEvent;
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
    procedure UpdatePositionFromX(X: Integer);
    function ResolveSurfaceColor(out IsDark: Boolean): TColor;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    procedure CNKeyDown(var Message: TWMKeyDown); message CN_KEYDOWN;
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property Color;
    property Constraints;
    property Cursor default crHandPoint;
    property Enabled;
    property Frequency: Integer read FFrequency write FFrequency default 1;
    property Max: Integer read FMax write SetMax default 10;
    property Min: Integer read FMin write SetMin default 0;
    property Orientation: TTrackBarOrientation read FOrientation write FOrientation default trHorizontal;
    property ParentColor;
    property ParentShowHint;
    property PopupMenu;
    property Position: Integer read FPosition write SetPosition default 0;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property TickMarks: TTickMark read FTickMarks write FTickMarks default tmBottomRight;
    property TickStyle: TTickStyle read FTickStyle write FTickStyle default tsAuto;
    property Visible;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

procedure Register;

implementation

function IsTrackBgDark(AColor: TColor): Boolean;
var
  C: COLORREF;
  R, G, B: Byte;
begin
  C := ColorToRGB(AColor);
  R := GetRValue(C);
  G := GetGValue(C);
  B := GetBValue(C);
  Result := ((R * 299 + G * 587 + B * 114) div 1000) < 128;
end;

constructor TWebTrackBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csClickEvents, csCaptureMouse, csOpaque];
  DoubleBuffered := True;
  Width := 150;
  Height := 28;
  Cursor := crHandPoint;
  TabStop := True;
  ParentColor := True;
  FMin := 0;
  FMax := 10;
  FPosition := 0;
  FFrequency := 1;
  FTickMarks := tmBottomRight;
  FTickStyle := tsAuto;
  FOrientation := trHorizontal;
end;

procedure TWebTrackBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

function TWebTrackBar.ResolveSurfaceColor(out IsDark: Boolean): TColor;
begin
  if (not ParentColor) and (Color <> clBtnFace) then
    Result := Color
  else if Parent is TWebPanel then
    Result := TWebPanel(Parent).SurfaceColor
  else if Parent <> nil then
    Result := TControlColorAcc(Parent).Color
  else
    Result := CLR_APP_BG;

  IsDark := IsTrackBgDark(Result);
end;

procedure TWebTrackBar.SetMin(Value: Integer);
begin
  if FMin <> Value then
  begin
    FMin := Value;
    if FMax < FMin then FMax := FMin;
    if FPosition < FMin then SetPosition(FMin) else Invalidate;
  end;
end;

procedure TWebTrackBar.SetMax(Value: Integer);
begin
  if FMax <> Value then
  begin
    FMax := Value;
    if FMin > FMax then FMin := FMax;
    if FPosition > FMax then SetPosition(FMax) else Invalidate;
  end;
end;

procedure TWebTrackBar.SetPosition(Value: Integer);
var
  Clamped: Integer;
  WasFiring: Boolean;
begin
  if csLoading in ComponentState then
  begin
    FPosition := Value;
    Exit;
  end;
  Clamped := Value;
  if Clamped < FMin then Clamped := FMin;
  if Clamped > FMax then Clamped := FMax;
  if FFiringOnChange and FDragging then
  begin
    FDragging := False;
    if HandleAllocated and (GetCapture = Handle) then
      ReleaseCapture;
  end;
  if FPosition <> Clamped then
  begin
    FPosition := Clamped;
    Invalidate;
    if Assigned(FOnChange) then
    begin
      WasFiring := FFiringOnChange;
      FFiringOnChange := True;
      try
        FOnChange(Self);
      finally
        FFiringOnChange := WasFiring;
      end;
    end;
  end;
end;

procedure TWebTrackBar.Loaded;
begin
  inherited Loaded;
  if FMax < FMin then FMax := FMin;
  if FPosition < FMin then FPosition := FMin;
  if FPosition > FMax then FPosition := FMax;
  Invalidate;
end;

procedure TWebTrackBar.UpdatePositionFromX(X: Integer);
var
  Pad, TrackW, RelX, NewPos: Integer;
  Frac: Double;
begin
  Pad := 9;
  TrackW := ClientWidth - (Pad * 2);
  if TrackW <= 1 then Exit;
  RelX := X - Pad;
  if RelX < 0 then RelX := 0;
  if RelX > TrackW then RelX := TrackW;
  Frac := RelX / TrackW;
  NewPos := FMin + Round(Frac * (FMax - FMin));
  SetPosition(NewPos);
end;

procedure TWebTrackBar.Paint;
var
  R, TrackR, FillR: TRect;
  BgCol, TrackBg, FillCol, ThumbBorder: TColor;
  IsDark: Boolean;
  Pad, TrackLeft, TrackRight, TrackW, MidY, ThumbX: Integer;
  Ratio: Double;
begin
  R := ClientRect;
  BgCol := ResolveSurfaceColor(IsDark);

  if (Parent is TWebPanel) and ParentColor then
    TWebPanel(Parent).PaintChildBackground(Self, Canvas, R)
  else
  begin
    Canvas.Brush.Color := BgCol;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(R);
  end;

  Pad := 9;
  TrackLeft := R.Left + Pad;
  TrackRight := R.Right - Pad;
  if TrackRight <= TrackLeft + 8 then Exit;
  TrackW := TrackRight - TrackLeft;
  MidY := (R.Top + R.Bottom) div 2;

  if FMax > FMin then
    Ratio := (FPosition - FMin) / (FMax - FMin)
  else
    Ratio := 0.0;
  if Ratio < 0 then Ratio := 0;
  if Ratio > 1 then Ratio := 1;

  ThumbX := TrackLeft + Round(Ratio * TrackW);

  if IsDark then
    TrackBg := RGB(51, 65, 85)
  else
    TrackBg := RGB(226, 232, 240); { #E2E8F0 }

  if not Enabled then
  begin
    FillCol := RGB(148, 163, 184);
    ThumbBorder := RGB(148, 163, 184);
  end
  else if FDragging or FHot or FFocused then
  begin
    FillCol := RGB(29, 78, 216); { #1D4ED8 }
    ThumbBorder := RGB(37, 99, 235);
  end
  else
  begin
    FillCol := RGB(37, 99, 235); { #2563EB }
    ThumbBorder := RGB(37, 99, 235);
  end;

  { Trilho de fundo }
  TrackR := Rect(TrackLeft, MidY - 3, TrackRight, MidY + 3);
  DrawSmoothRoundRect(Canvas, TrackR, 3, TrackBg, clNone, 0);

  { Preenchimento ativo }
  if ThumbX > TrackLeft + 2 then
  begin
    FillR := Rect(TrackLeft, MidY - 3, ThumbX, MidY + 3);
    DrawSmoothRoundRect(Canvas, FillR, 3, FillCol, clNone, 0);
  end;

  { Halo do Thumb em hover/focus/arraste }
  if Enabled and (FDragging or FHot or FFocused) then
  begin
    if IsDark then
      DrawCircleGdip(Canvas, ThumbX, MidY, 9.5, RGB(37, 99, 235), clNone, 0, 75)
    else
      DrawCircleGdip(Canvas, ThumbX, MidY, 9.5, RGB(37, 99, 235), clNone, 0, 42);
  end;

  { Thumb circular branco com borda nitida }
  DrawCircleGdip(Canvas, ThumbX, MidY, 6.5, clWhite, ThumbBorder, 2.0);
end;

procedure TWebTrackBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and Enabled then
  begin
    if CanFocus then SetFocus;
    FDragging := True;
    UpdatePositionFromX(X);
  end;
end;

procedure TWebTrackBar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if FDragging and Enabled then
    UpdatePositionFromX(X);
end;

procedure TWebTrackBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    FDragging := False;
    Invalidate;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TWebTrackBar.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  Invalidate;
end;

procedure TWebTrackBar.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  Invalidate;
end;

procedure TWebTrackBar.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWebTrackBar.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  FFocused := True;
  Invalidate;
end;

procedure TWebTrackBar.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FFocused := False;
  FDragging := False;
  Invalidate;
end;

procedure TWebTrackBar.WMMouseWheel(var Message: TWMMouseWheel);
begin
  if Enabled then
  begin
    if Message.WheelDelta > 0 then
      SetPosition(FPosition + 2)
    else
      SetPosition(FPosition - 2);
    Message.Result := 1;
  end
  else
    inherited;
end;

procedure TWebTrackBar.CNKeyDown(var Message: TWMKeyDown);
var
  Step: Integer;
begin
  Step := 1;
  if FMax - FMin >= 50 then Step := 2;
  if Enabled and (Message.CharCode in [VK_LEFT, VK_DOWN, VK_RIGHT, VK_UP, VK_HOME, VK_END]) then
  begin
    case Message.CharCode of
      VK_LEFT, VK_DOWN: SetPosition(FPosition - Step);
      VK_RIGHT, VK_UP: SetPosition(FPosition + Step);
      VK_HOME: SetPosition(FMin);
      VK_END: SetPosition(FMax);
    end;
    Message.Result := 1;
  end
  else
    inherited;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebTrackBar]);
end;

initialization
  if Classes.GetClass('TWebTrackBar') = nil then
    Classes.RegisterClass(TWebTrackBar);

end.
