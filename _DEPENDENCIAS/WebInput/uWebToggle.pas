unit uWebToggle;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  uWebButton, uWebIcons, uWebPanel;

type
  TControlColorHelper = class(TControl);

  TWebToggle = class(TCustomControl)
  private
    FChecked: Boolean;
    FState: TCheckBoxState;
    FAlignment: TLeftRight;
    FCaption: string;
    FHot: Boolean;
    FPressed: Boolean;
    FFocused: Boolean;
    FSuppressToggleOnClick: Boolean;
    procedure SetChecked(Value: Boolean);
    procedure SetState(Value: TCheckBoxState);
    procedure SetAlignment(Value: TLeftRight);
    procedure SetCaption(const Value: string);
    function ResolveSurfaceColor(out IsDark: Boolean): TColor;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMDialogChar(var Message: TCMDialogChar); message CM_DIALOGCHAR;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  published
    property Alignment: TLeftRight read FAlignment write SetAlignment default taRightJustify;
    property Anchors;
    property BiDiMode;
    property Caption: string read FCaption write SetCaption;
    property Checked: Boolean read FChecked write SetChecked default False;
    property Color;
    property Constraints;
    property Cursor default crHandPoint;
    property Enabled;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property State: TCheckBoxState read FState write SetState default cbUnchecked;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnClick;
    property OnContextPopup;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

procedure Register;

implementation

function IsColorDark(AColor: TColor): Boolean;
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

constructor TWebToggle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csClickEvents, csCaptureMouse, csOpaque];
  DoubleBuffered := True;
  Width := 160;
  Height := 22;
  Cursor := crHandPoint;
  TabStop := True;
  ParentColor := True;
  FAlignment := taRightJustify;
  FChecked := False;
  FState := cbUnchecked;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Font.Color := CLR_TXT_CORPO;
end;

procedure TWebToggle.Loaded;
begin
  inherited Loaded;
  if ParentFont then
    Font.Name := ObterNomeFonte;
end;

procedure TWebToggle.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

function TWebToggle.ResolveSurfaceColor(out IsDark: Boolean): TColor;
begin
  if (not ParentColor) and (Color <> clBtnFace) then
    Result := Color
  else if Parent is TWebPanel then
    Result := TWebPanel(Parent).SurfaceColor
  else if Parent <> nil then
    Result := TControlColorHelper(Parent).Color
  else
    Result := CLR_APP_BG;

  IsDark := IsColorDark(Result);
end;

procedure TWebToggle.SetChecked(Value: Boolean);
begin
  if Value then
    SetState(cbChecked)
  else
    SetState(cbUnchecked);
end;

procedure TWebToggle.SetState(Value: TCheckBoxState);
begin
  if FState <> Value then
  begin
    FState := Value;
    FChecked := (Value = cbChecked);
    Invalidate;
    if not (csLoading in ComponentState) then
    begin
      FSuppressToggleOnClick := True;
      try
        inherited Click;
      finally
        FSuppressToggleOnClick := False;
      end;
    end;
  end;
end;

procedure TWebToggle.SetAlignment(Value: TLeftRight);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
    Invalidate;
  end;
end;

procedure TWebToggle.SetCaption(const Value: string);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
    Invalidate;
  end;
end;

procedure TWebToggle.Click;
begin
  if not FSuppressToggleOnClick then
  begin
    FChecked := not FChecked;
    if FChecked then
      FState := cbChecked
    else
      FState := cbUnchecked;
    Invalidate;
  end;
  inherited Click;
end;

procedure TWebToggle.Paint;
var
  R, TrackR, TextR, HaloR: TRect;
  BgCol, TrackBg, TrackBorder, TextCol, KnobBorder: TColor;
  IsDark, IsCompact: Boolean;
  TrackW, TrackH, TrackRadius, TrackLeft, TrackTop, Gap: Integer;
  KnobCX, KnobCY, KnobR: Single;
  DispCap: string;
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

  IsCompact := (Width < 105) or (Height <= 18);
  if IsCompact then
  begin
    TrackW := 26;
    TrackH := 15;
    KnobR := 5.2;
    Gap := 5;
  end
  else
  begin
    TrackW := 34;
    TrackH := 18;
    KnobR := 6.5;
    Gap := 8;
  end;
  TrackRadius := TrackH div 2;
  TrackTop := (R.Bottom - R.Top - TrackH) div 2;
  if TrackTop < 0 then TrackTop := 0;

  if FAlignment = taLeftJustify then
  begin
    TrackLeft := R.Right - TrackW - 2;
    TextR := Rect(R.Left + 2, R.Top, TrackLeft - Gap, R.Bottom);
  end
  else
  begin
    TrackLeft := R.Left + 2;
    TextR := Rect(TrackLeft + TrackW + Gap, R.Top, R.Right, R.Bottom);
  end;

  TrackR := Rect(TrackLeft, TrackTop, TrackLeft + TrackW, TrackTop + TrackH);

  if not Enabled then
  begin
    if IsDark then
    begin
      TrackBg := RGB(51, 65, 85);
      TrackBorder := RGB(71, 85, 105);
      TextCol := RGB(100, 116, 139);
    end
    else
    begin
      TrackBg := RGB(226, 232, 240);
      TrackBorder := RGB(203, 213, 225);
      TextCol := RGB(148, 163, 184);
    end;
    KnobBorder := RGB(203, 213, 225);
  end
  else if FChecked then
  begin
    if FPressed then
      TrackBg := RGB(30, 64, 175)
    else if FHot then
      TrackBg := RGB(29, 78, 216)
    else
      TrackBg := RGB(37, 99, 235); { #2563EB Royal Blue }
    TrackBorder := TrackBg;
    KnobBorder := RGB(29, 78, 216);
    if IsDark then
      TextCol := clWhite
    else if (Font.Color <> clWindowText) and (Font.Color <> clDefault) then
      TextCol := Font.Color
    else
      TextCol := CLR_TXT_TITULO;
  end
  else
  begin
    if IsDark then
    begin
      if FHot then
        TrackBg := RGB(71, 85, 105)
      else
        TrackBg := RGB(51, 65, 85);
      TrackBorder := RGB(100, 116, 139);
      KnobBorder := RGB(51, 65, 85);
      TextCol := RGB(226, 232, 240);
    end
    else
    begin
      if FHot then
        TrackBg := RGB(148, 163, 184)
      else
        TrackBg := RGB(203, 213, 225); { #CBD5E1 Slate 300 }
      TrackBorder := TrackBg;
      KnobBorder := RGB(148, 163, 184);
      if (Font.Color <> clWindowText) and (Font.Color <> clDefault) then
        TextCol := Font.Color
      else
        TextCol := CLR_TXT_CORPO;
    end;
  end;

  { Halo discreto quando focado por teclado }
  if FFocused and Enabled then
  begin
    HaloR := Rect(TrackR.Left - 2, TrackR.Top - 2, TrackR.Right + 2, TrackR.Bottom + 2);
    DrawSmoothRoundRect(Canvas, HaloR, TrackRadius + 2, clNone, RGB(191, 219, 254), 1);
  end;

  { Trilho arredondado Switch Pill (Estilo 1A) }
  DrawSmoothRoundRect(Canvas, TrackR, TrackRadius, TrackBg, TrackBorder, 1);

  { Knob circular branco anti-aliased }
  KnobCY := (TrackR.Top + TrackR.Bottom) * 0.5;
  if FChecked then
    KnobCX := TrackR.Right - TrackRadius
  else
    KnobCX := TrackR.Left + TrackRadius;

  DrawCircleGdip(Canvas, KnobCX, KnobCY, KnobR, clWhite, KnobBorder, 0.9);

  { Rotulo ao lado do Switch }
  if FCaption <> '' then
  begin
    Canvas.Font.Assign(Font);
    Canvas.Font.Name := ObterNomeFonte;
    if Font.Size = 8 then
      Canvas.Font.Size := 9;
    Canvas.Font.Color := TextCol;
    Canvas.Brush.Style := bsClear;
    DispCap := FCaption;
    DrawText(Canvas.Handle, PChar(DispCap), Length(DispCap), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;
end;

procedure TWebToggle.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  Invalidate;
end;

procedure TWebToggle.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  FPressed := False;
  Invalidate;
end;

procedure TWebToggle.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWebToggle.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  FFocused := True;
  Invalidate;
end;

procedure TWebToggle.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FFocused := False;
  FPressed := False;
  Invalidate;
end;

procedure TWebToggle.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and Enabled then
  begin
    if CanFocus then SetFocus;
    FPressed := True;
    Invalidate;
  end;
end;

procedure TWebToggle.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FPressed := False;
  Invalidate;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TWebToggle.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_SPACE) and Enabled then
  begin
    FPressed := True;
    Invalidate;
  end;
end;

procedure TWebToggle.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUp(Key, Shift);
  if FPressed and (Key = VK_SPACE) and Enabled then
  begin
    FPressed := False;
    Click;
  end;
end;

procedure TWebToggle.CMDialogChar(var Message: TCMDialogChar);
begin
  with Message do
    if IsAccel(CharCode, FCaption) and CanFocus and Visible and Enabled then
    begin
      SetFocus;
      Click;
      Result := 1;
    end
    else
      inherited;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebToggle]);
end;

initialization
  if Classes.GetClass('TWebToggle') = nil then
    Classes.RegisterClass(TWebToggle);

end.
