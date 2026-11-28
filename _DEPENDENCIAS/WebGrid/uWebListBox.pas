unit uWebListBox;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  uWebButton, uWebIcons;

type
  TWebListBox = class(StdCtrls.TListBox)
  private
    FHotIndex: Integer;
    FShowIndexPills: Boolean;
    FShowEmptyState: Boolean;
    FEmptyTitle: string;
    FEmptySubtitle: string;
    FEmptyIcon: TWebIconKind;
    FLastEmptyPainted: Boolean;
    procedure SetHotIndex(Value: Integer);
    procedure SetShowIndexPills(Value: Boolean);
    procedure SetShowEmptyState(Value: Boolean);
    procedure SetEmptyTitle(const Value: string);
    procedure SetEmptySubtitle(const Value: string);
    procedure SetEmptyIcon(Value: TWebIconKind);
    function ShouldDrawEmptyState: Boolean;
    procedure DrawEmptyStateToDC(ADC: HDC);
    procedure InvalidateItemIndex(AIndex: Integer);
    procedure PaintFlatBorder;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
  protected
    procedure Loaded; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
    property HotIndex: Integer read FHotIndex;
  published
    property BorderStyle default bsSingle;
    property Ctl3D default False;
    property ParentCtl3D default False;
    property ShowIndexPills: Boolean read FShowIndexPills write SetShowIndexPills default True;
    property ShowEmptyState: Boolean read FShowEmptyState write SetShowEmptyState default True;
    property EmptyTitle: string read FEmptyTitle write SetEmptyTitle;
    property EmptySubtitle: string read FEmptySubtitle write SetEmptySubtitle;
    property EmptyIcon: TWebIconKind read FEmptyIcon write SetEmptyIcon default wikAuto;
  end;

procedure Register;

implementation

constructor TWebListBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  DoubleBuffered := True;
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsSingle;
  Color := clWhite;
  Style := lbOwnerDrawFixed;
  ItemHeight := 34;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Font.Color := CLR_TXT_CORPO;
  FHotIndex := -1;
  FShowIndexPills := True;
  FShowEmptyState := True;
  FEmptyIcon := wikAuto;
end;

procedure TWebListBox.Loaded;
begin
  inherited Loaded;
  DoubleBuffered := True;
  Ctl3D := False;
  ParentCtl3D := False;
  Font.Name := ObterNomeFonte;
  if not Assigned(OnDrawItem) then
  begin
    Style := lbOwnerDrawFixed;
    if ItemHeight < 30 then
      ItemHeight := 34;
  end;
end;

procedure TWebListBox.SetShowIndexPills(Value: Boolean);
begin
  if FShowIndexPills <> Value then
  begin
    FShowIndexPills := Value;
    Invalidate;
  end;
end;

procedure TWebListBox.SetShowEmptyState(Value: Boolean);
begin
  if FShowEmptyState <> Value then
  begin
    FShowEmptyState := Value;
    Invalidate;
  end;
end;

procedure TWebListBox.SetEmptyTitle(const Value: string);
begin
  if FEmptyTitle <> Value then
  begin
    FEmptyTitle := Value;
    Invalidate;
  end;
end;

procedure TWebListBox.SetEmptySubtitle(const Value: string);
begin
  if FEmptySubtitle <> Value then
  begin
    FEmptySubtitle := Value;
    Invalidate;
  end;
end;

procedure TWebListBox.SetEmptyIcon(Value: TWebIconKind);
begin
  if FEmptyIcon <> Value then
  begin
    FEmptyIcon := Value;
    Invalidate;
  end;
end;

function TWebListBox.ShouldDrawEmptyState: Boolean;
begin
  Result := FShowEmptyState and (Items.Count = 0) and
            (not (csDesigning in ComponentState)) and
            (not (csLoading in ComponentState));
end;

procedure TWebListBox.DrawEmptyStateToDC(ADC: HDC);
var
  W, H: Integer;
  DefIcon, EffIcon: TWebIconKind;
  DefTitle, DefSub, EffTitle, EffSub: string;
  Bmp: TBitmap;
begin
  W := ClientWidth;
  H := ClientHeight;
  if (ADC = 0) or (W <= 0) or (H <= 0) then Exit;

  ResolveEmptyStateDefaults(Name, False, DefIcon, DefTitle, DefSub);
  if FEmptyIcon <> wikAuto then
    EffIcon := FEmptyIcon
  else
    EffIcon := DefIcon;
  if Trim(FEmptyTitle) <> '' then
    EffTitle := FEmptyTitle
  else
    EffTitle := DefTitle;
  if Trim(FEmptySubtitle) <> '' then
    EffSub := FEmptySubtitle
  else
    EffSub := DefSub;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf32bit;
    Bmp.Width := W;
    Bmp.Height := H;
    DrawDuotoneEmptyState(Bmp.Canvas, Classes.Rect(0, 0, W, H),
      EffIcon, EffTitle, EffSub, Color, ObterNomeFonte);
    BitBlt(ADC, 0, 0, W, H, Bmp.Canvas.Handle, 0, 0, SRCCOPY);
  finally
    Bmp.Free;
  end;
end;

procedure TWebListBox.InvalidateItemIndex(AIndex: Integer);
var
  R: TRect;
begin
  if HandleAllocated and (AIndex >= 0) and (AIndex < Items.Count) then
  begin
    if SendMessage(Handle, LB_GETITEMRECT, AIndex, Longint(@R)) <> LB_ERR then
      InvalidateRect(Handle, @R, False);
  end;
end;

procedure TWebListBox.SetHotIndex(Value: Integer);
var
  OldIdx: Integer;
begin
  if FHotIndex <> Value then
  begin
    OldIdx := FHotIndex;
    FHotIndex := Value;
    InvalidateItemIndex(OldIdx);
    InvalidateItemIndex(FHotIndex);
  end;
end;

procedure TWebListBox.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  Idx := ItemAtPos(Point(X, Y), True);
  SetHotIndex(Idx);
end;

procedure TWebListBox.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  SetHotIndex(-1);
end;

procedure TWebListBox.PaintFlatBorder;
var
  DC: HDC;
  PenB, OldPen: HPEN;
  OldBrush: HBRUSH;
  Col: TColor;
begin
  if not HandleAllocated or not IsWindowVisible(Handle) then Exit;
  if Focused then
    Col := RGB(37, 99, 235)
  else
    Col := RGB(226, 232, 240);

  DC := GetWindowDC(Handle);
  if DC = 0 then Exit;
  try
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    PenB := CreatePen(PS_SOLID, 1, ColorToRGB(Col));
    try
      OldPen := SelectObject(DC, PenB);
      Rectangle(DC, 0, 0, Width, Height);
      SelectObject(DC, OldPen);
    finally
      DeleteObject(PenB);
      SelectObject(DC, OldBrush);
    end;
  finally
    ReleaseDC(Handle, DC);
  end;
end;

procedure TWebListBox.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  PaintFlatBorder;
end;

procedure TWebListBox.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  if ShouldDrawEmptyState then
  begin
    Message.Result := 1;
    Exit;
  end;
  inherited;
end;

procedure TWebListBox.WMSize(var Message: TWMSize);
begin
  inherited;
  if ShouldDrawEmptyState then
    Invalidate;
end;

procedure TWebListBox.WMPaint(var Message: TWMPaint);
var
  PS: TPaintStruct;
  DC: HDC;
begin
  if ShouldDrawEmptyState then
  begin
    FLastEmptyPainted := True;
    if Message.DC <> 0 then
      DrawEmptyStateToDC(Message.DC)
    else
    begin
      DC := BeginPaint(Handle, PS);
      try
        DrawEmptyStateToDC(DC);
      finally
        EndPaint(Handle, PS);
      end;
    end;
    PaintFlatBorder;
    Message.Result := 0;
    Exit;
  end;

  if FLastEmptyPainted then
  begin
    FLastEmptyPainted := False;
    if HandleAllocated then
      InvalidateRect(Handle, nil, True);
  end;
  inherited;
  PaintFlatBorder;
end;

procedure TWebListBox.DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, PillR, TxtR, BarR: TRect;
  IsSel, IsHot: Boolean;
  ItemTxt, PillTxt: string;
  PillW, TextLeft: Integer;
begin
  if Assigned(OnDrawItem) then
  begin
    OnDrawItem(Self, Index, Rect, State);
    Exit;
  end;

  C := Canvas;
  C.Brush.Color := Color;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  if (Index < 0) or (Index >= Items.Count) then Exit;

  IsSel := odSelected in State;
  IsHot := (not IsSel) and (Index = FHotIndex);
  ItemTxt := Trim(Items[Index]);

  CardR := Classes.Rect(Rect.Left + 6, Rect.Top + 2, Rect.Right - 6, Rect.Bottom - 2);
  if IsSel then
    DrawSmoothRoundRect(C, CardR, 7, RGB(239, 246, 255), RGB(191, 219, 254), 1)
  else if IsHot then
    DrawSmoothRoundRect(C, CardR, 7, RGB(248, 250, 252), RGB(226, 232, 240), 1)
  else
    DrawSmoothRoundRect(C, CardR, 7, clWhite, RGB(241, 245, 249), 1);

  if IsSel then
  begin
    BarR := Classes.Rect(CardR.Left, CardR.Top + 5, CardR.Left + 4, CardR.Bottom - 5);
    DrawSmoothRoundRect(C, BarR, 2, RGB(37, 99, 235), clNone, 0);
  end;

  TextLeft := CardR.Left + 10;
  if FShowIndexPills then
  begin
    PillTxt := '#' + IntToStr(Index + 1);
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    PillW := C.TextWidth(PillTxt) + 12;
    if PillW < 28 then PillW := 28;
    PillR := Classes.Rect(TextLeft, CardR.Top + ((CardR.Bottom - CardR.Top - 18) div 2),
      TextLeft + PillW, CardR.Top + ((CardR.Bottom - CardR.Top - 18) div 2) + 18);
    if IsSel then
    begin
      DrawSmoothRoundRect(C, PillR, 5, RGB(37, 99, 235), clNone, 0);
      C.Font.Color := clWhite;
    end
    else
    begin
      DrawSmoothRoundRect(C, PillR, 5, RGB(241, 245, 249), RGB(226, 232, 240), 1);
      C.Font.Color := RGB(71, 85, 105);
    end;
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(PillTxt), Length(PillTxt), PillR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    TextLeft := PillR.Right + 8;
  end;

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  if IsSel then
  begin
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(30, 58, 138);
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(51, 65, 85);
  end;
  C.Brush.Style := bsClear;
  TxtR := Classes.Rect(TextLeft, CardR.Top + 2, CardR.Right - 8, CardR.Bottom - 2);
  DrawText(C.Handle, PChar(ItemTxt), Length(ItemTxt), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebListBox]);
end;

initialization
  if Classes.GetClass('TWebListBox') = nil then
    Classes.RegisterClass(TWebListBox);

end.
