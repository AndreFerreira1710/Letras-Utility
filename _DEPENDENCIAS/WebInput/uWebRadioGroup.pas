unit uWebRadioGroup;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  uWebButton, uWebIcons, uWebPanel;

type
  TWebRadioGroup = class(TCustomControl)
  private
    FCaption: string;
    FColumns: Integer;
    FCornerRadius: Integer;
    FItems: TStrings;
    FItemIndex: Integer;
    FHotIndex: Integer;
    FFocused: Boolean;
    procedure SetCaption(const Value: string);
    procedure SetColumns(Value: Integer);
    procedure SetCornerRadius(Value: Integer);
    procedure SetItems(Value: TStrings);
    procedure SetItemIndex(Value: Integer);
    procedure ItemsChanged(Sender: TObject);
    function GetItemRect(AIndex: Integer): TRect;
    function ItemAtPos(X, Y: Integer): Integer;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property BiDiMode;
    property Caption: string read FCaption write SetCaption;
    property Color;
    property Columns: Integer read FColumns write SetColumns default 1;
    property Constraints;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 7;
    property Cursor default crHandPoint;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property ItemIndex: Integer read FItemIndex write SetItemIndex default -1;
    property Items: TStrings read FItems write SetItems;
    property ParentBiDiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnClick;
    property OnContextPopup;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnStartDock;
    property OnStartDrag;
  end;

procedure Register;

implementation

type
  TControlColorAccess = class(TControl)
  public
    property Color;
  end;

{ TWebRadioGroup }

constructor TWebRadioGroup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csCaptureMouse, csOpaque];
  DoubleBuffered := True;
  Width := 240;
  Height := 64;
  TabStop := True;
  Cursor := crHandPoint;
  FColumns := 1;
  FCornerRadius := 7;
  FItemIndex := -1;
  FHotIndex := -1;
  FItems := TStringList.Create;
  TStringList(FItems).OnChange := ItemsChanged;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

destructor TWebRadioGroup.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

procedure TWebRadioGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebRadioGroup');
end;

procedure TWebRadioGroup.Loaded;
begin
  inherited Loaded;
  Font.Name := ObterNomeFonte;
  if FItemIndex >= FItems.Count then
    FItemIndex := FItems.Count - 1;
end;

procedure TWebRadioGroup.ItemsChanged(Sender: TObject);
begin
  if FItemIndex >= FItems.Count then
    FItemIndex := FItems.Count - 1;
  Invalidate;
end;

procedure TWebRadioGroup.SetCaption(const Value: string);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
    Invalidate;
  end;
end;

procedure TWebRadioGroup.SetColumns(Value: Integer);
begin
  if Value < 1 then Value := 1;
  if FColumns <> Value then
  begin
    FColumns := Value;
    Invalidate;
  end;
end;

procedure TWebRadioGroup.SetCornerRadius(Value: Integer);
begin
  if Value < 2 then Value := 2;
  if FCornerRadius <> Value then
  begin
    FCornerRadius := Value;
    Invalidate;
  end;
end;

procedure TWebRadioGroup.SetItems(Value: TStrings);
begin
  FItems.Assign(Value);
end;

procedure TWebRadioGroup.SetItemIndex(Value: Integer);
begin
  if Value < -1 then Value := -1;
  if Value >= FItems.Count then Value := FItems.Count - 1;
  if FItemIndex <> Value then
  begin
    FItemIndex := Value;
    Invalidate;
  end;
end;

function TWebRadioGroup.GetItemRect(AIndex: Integer): TRect;
const
  GapX = 8;
  GapY = 6;
  Pad = 2;
var
  Cols, Rows, Col, Row, TopY, UsableW, UsableH, CellW, CellH: Integer;
begin
  SetRectEmpty(Result);
  if (AIndex < 0) or (AIndex >= FItems.Count) then Exit;

  if Trim(FCaption) <> '' then
    TopY := 20
  else
    TopY := Pad;

  Cols := FColumns;
  if Cols < 1 then Cols := 1;
  Rows := (FItems.Count + Cols - 1) div Cols;
  if Rows < 1 then Rows := 1;

  UsableW := ClientWidth - (Pad * 2) - ((Cols - 1) * GapX);
  UsableH := (ClientHeight - TopY - Pad) - ((Rows - 1) * GapY);
  if UsableW < Cols then UsableW := Cols;
  if UsableH < Rows then UsableH := Rows;

  CellW := UsableW div Cols;
  CellH := UsableH div Rows;
  if CellH < 22 then CellH := 22;

  Row := AIndex div Cols;
  Col := AIndex mod Cols;

  Result.Left := Pad + Col * (CellW + GapX);
  Result.Top := TopY + Row * (CellH + GapY);
  if Col = Cols - 1 then
    Result.Right := ClientWidth - Pad
  else
    Result.Right := Result.Left + CellW;

  if Row = Rows - 1 then
    Result.Bottom := ClientHeight - Pad
  else
    Result.Bottom := Result.Top + CellH;

  if Result.Bottom > ClientHeight - Pad then
    Result.Bottom := ClientHeight - Pad;
end;

function TWebRadioGroup.ItemAtPos(X, Y: Integer): Integer;
var
  I: Integer;
  Pt: TPoint;
begin
  Result := -1;
  Pt := Point(X, Y);
  for I := 0 to FItems.Count - 1 do
  begin
    if PtInRect(GetItemRect(I), Pt) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure TWebRadioGroup.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHotIndex <> -1 then
  begin
    FHotIndex := -1;
    Invalidate;
  end;
end;

procedure TWebRadioGroup.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWebRadioGroup.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  FFocused := True;
  Invalidate;
end;

procedure TWebRadioGroup.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FFocused := False;
  Invalidate;
end;

procedure TWebRadioGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TWebRadioGroup.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS;
end;

procedure TWebRadioGroup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  if not Enabled then
  begin
    if FHotIndex <> -1 then
    begin
      FHotIndex := -1;
      Invalidate;
    end;
    Exit;
  end;
  Idx := ItemAtPos(X, Y);
  if Idx <> FHotIndex then
  begin
    FHotIndex := Idx;
    Invalidate;
  end;
end;

procedure TWebRadioGroup.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if not Enabled then Exit;
  if Button = mbLeft then
  begin
    if CanFocus and not Focused then
      SetFocus;
    Idx := ItemAtPos(X, Y);
    if Idx >= 0 then
    begin
      if FItemIndex <> Idx then
      begin
        FItemIndex := Idx;
        Invalidate;
      end;
      Click;
    end;
  end;
end;

procedure TWebRadioGroup.KeyDown(var Key: Word; Shift: TShiftState);
var
  NewIdx, Cols: Integer;
begin
  inherited KeyDown(Key, Shift);
  if (not Enabled) or (FItems.Count = 0) then Exit;

  NewIdx := FItemIndex;
  Cols := FColumns;
  if Cols < 1 then Cols := 1;

  case Key of
    VK_LEFT:
      if NewIdx < 0 then NewIdx := 0
      else if NewIdx > 0 then Dec(NewIdx);
    VK_RIGHT:
      if NewIdx < 0 then NewIdx := 0
      else if NewIdx < FItems.Count - 1 then Inc(NewIdx);
    VK_UP:
      if NewIdx < 0 then NewIdx := 0
      else if NewIdx - Cols >= 0 then Dec(NewIdx, Cols)
      else if NewIdx > 0 then Dec(NewIdx);
    VK_DOWN:
      if NewIdx < 0 then NewIdx := 0
      else if NewIdx + Cols < FItems.Count then Inc(NewIdx, Cols)
      else if NewIdx < FItems.Count - 1 then Inc(NewIdx);
    VK_SPACE:
      if NewIdx < 0 then NewIdx := 0;
  else
    Exit;
  end;

  Key := 0;
  if NewIdx <> FItemIndex then
  begin
    FItemIndex := NewIdx;
    Invalidate;
    Click;
  end;
end;

procedure TWebRadioGroup.Paint;
var
  R, CapR, CardR, HaloR, TextR: TRect;
  I: Integer;
  IsSelected, IsHot: Boolean;
  CardBg, CardBorder, TextCol, RingBorder: TColor;
  RadioCX, RadioCY: Single;
begin
  R := ClientRect;

  if Parent is TWebPanel then
    TWebPanel(Parent).PaintChildBackground(Self, Canvas, R)
  else if Parent <> nil then
  begin
    Canvas.Brush.Color := TControlColorAccess(Parent).Color;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(R);
  end
  else
  begin
    Canvas.Brush.Color := RGB(248, 250, 252);
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(R);
  end;

  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Brush.Style := bsClear;

  if Trim(FCaption) <> '' then
  begin
    Canvas.Font.Size := 8;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := RGB(100, 116, 139);
    CapR := Rect(2, 0, ClientWidth - 2, 18);
    DrawText(Canvas.Handle, PChar(FCaption), Length(FCaption), CapR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;

  for I := 0 to FItems.Count - 1 do
  begin
    CardR := GetItemRect(I);
    if IsRectEmpty(CardR) then Continue;

    IsSelected := (I = FItemIndex);
    IsHot := (I = FHotIndex) and Enabled;

    if not Enabled then
    begin
      CardBg := RGB(241, 245, 249);
      CardBorder := RGB(226, 232, 240);
      TextCol := RGB(148, 163, 184);
      RingBorder := RGB(148, 163, 184);
    end
    else if IsSelected then
    begin
      CardBg := RGB(239, 246, 255);    { #EFF6FF }
      CardBorder := RGB(37, 99, 235);  { #2563EB }
      TextCol := RGB(30, 58, 138);     { #1E3A8A }
      RingBorder := RGB(37, 99, 235);  { #2563EB }
    end
    else if IsHot then
    begin
      CardBg := RGB(248, 250, 252);    { #F8FAFC }
      CardBorder := RGB(148, 163, 184);{ #94A3B8 }
      TextCol := RGB(15, 23, 42);      { #0F172A }
      RingBorder := RGB(100, 116, 139);{ #64748B }
    end
    else
    begin
      CardBg := clWhite;
      CardBorder := RGB(203, 213, 225);{ #CBD5E1 }
      TextCol := RGB(51, 65, 85);      { #334155 }
      RingBorder := RGB(148, 163, 184);{ #94A3B8 }
    end;

    if FFocused and Enabled and IsSelected then
    begin
      HaloR := CardR;
      InflateRect(HaloR, 2, 2);
      DrawSmoothRoundRectGdip(Canvas, HaloR, FCornerRadius + 2,
        RGB(191, 219, 254), clNone, 0);
    end;

    DrawSmoothRoundRectGdip(Canvas, CardR, FCornerRadius, CardBg, CardBorder, 1);

    { Circulos concentricos GDI+ (Estilo 2B: Mini Radio Cards) }
    RadioCX := CardR.Left + 14.0;
    RadioCY := (CardR.Top + CardR.Bottom) * 0.5;
    if IsSelected then
    begin
      DrawCircleGdip(Canvas, RadioCX, RadioCY, 6.2, clWhite, RingBorder, 1.8);
      if Enabled then
        DrawCircleGdip(Canvas, RadioCX, RadioCY, 3.1, RGB(37, 99, 235), clNone, 0)
      else
        DrawCircleGdip(Canvas, RadioCX, RadioCY, 3.1, RGB(148, 163, 184), clNone, 0);
    end
    else
      DrawCircleGdip(Canvas, RadioCX, RadioCY, 6.2, clWhite, RingBorder, 1.4);

    Canvas.Font.Assign(Font);
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Font.Color := TextCol;
    if IsSelected then
      Canvas.Font.Style := [fsBold]
    else
      Canvas.Font.Style := [];
    Canvas.Brush.Style := bsClear;

    TextR := Rect(CardR.Left + 26, CardR.Top, CardR.Right - 8, CardR.Bottom);
    DrawText(Canvas.Handle, PChar(FItems[I]), Length(FItems[I]), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebRadioGroup]);
end;

initialization
  if Classes.GetClass('TWebRadioGroup') = nil then
    Classes.RegisterClass(TWebRadioGroup);

end.
