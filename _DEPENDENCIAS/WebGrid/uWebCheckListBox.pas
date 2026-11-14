unit uWebCheckListBox;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  CheckLst, Math, uWebButton, uWebIcons;

type
  { Estilo 1A - Row Card + Checkbox GDI+ + Pill Contagem }
  TWebCheckListBox = class(TCheckListBox)
  private
    FHotIndex: Integer;
    FToggleOnRowClick: Boolean;
    FShowCountPills: Boolean;
    FShowEmptyState: Boolean;
    FEmptyTitle: string;
    FEmptySubtitle: string;
    FEmptyIcon: TWebIconKind;
    FBorderColor: TColor;
    FActiveBorderColor: TColor;
    procedure SetEmptyTitle(const Value: string);
    procedure SetEmptySubtitle(const Value: string);
    procedure SetEmptyIcon(Value: TWebIconKind);
    procedure SetBorderColor(Value: TColor);
    procedure SetActiveBorderColor(Value: TColor);
    procedure InvalidateItemRow(AIndex: Integer);
    procedure PaintFlatBorder;
    procedure DrawModernItem(Index: Integer; const ARect: TRect; AState: TOwnerDrawState);
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure ToggleItemCheck(AIndex: Integer); virtual;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyPress(var Key: Char); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property ToggleOnRowClick: Boolean read FToggleOnRowClick write FToggleOnRowClick default True;
    property ShowCountPills: Boolean read FShowCountPills write FShowCountPills default True;
    property ShowEmptyState: Boolean read FShowEmptyState write FShowEmptyState default True;
    property EmptyTitle: string read FEmptyTitle write SetEmptyTitle;
    property EmptySubtitle: string read FEmptySubtitle write SetEmptySubtitle;
    property EmptyIcon: TWebIconKind read FEmptyIcon write SetEmptyIcon default wikAuto;
    property BorderColor: TColor read FBorderColor write SetBorderColor default $00E1D5CB;
    property ActiveBorderColor: TColor read FActiveBorderColor write SetActiveBorderColor default $00EB6325;
  end;

procedure Register;

implementation

const
  CLR_CARD_BG_NORM    = clWhite;
  CLR_CARD_BDR_NORM   = $00F0E8E2; { #E2E8F0 Slate 200 }
  CLR_CARD_BG_HOT     = $00FCFAF8; { #F8FAFC Slate 50 }
  CLR_CARD_BDR_HOT    = $00E1D5CB; { #CBD5E1 Slate 300 }
  CLR_CARD_BG_CHK     = $00FFF6EF; { #EFF6FF Blue 50 }
  CLR_CARD_BG_CHKHOT  = $00FFEFE0; { #E0EFFF }
  CLR_CARD_BDR_CHK    = $00FDC593; { #93C5FD Blue 300 }
  CLR_ACCENT_BLUE     = $00EB6325; { #2563EB Blue 600 }
  CLR_ACCENT_TOP      = $00F6823B; { #3B82F6 Blue 500 }
  CLR_ACCENT_DARK     = $00D84E1D; { #1D4ED8 Blue 700 }
  CLR_PILL_CHK_BG     = $00FEEADB; { #DBEAFE Blue 100 }
  CLR_PILL_CHK_BDR    = $00FEBFDB; { #DBBFFE -> use RGB(191,219,254) directly in code }
  CLR_PILL_NORM_BG    = $00F9F5F1; { #F1F5F9 Slate 100 }
  CLR_TEXT_DARK       = $002A170F; { #0F172A Slate 900 }
  CLR_TEXT_NORM       = $00554133; { #334155 Slate 700 }
  CLR_TEXT_MUTED      = $008B7464; { #64748B Slate 500 }
  CLR_TEXT_DIS        = $00B8A394; { #94A3B8 Slate 400 }

procedure SplitCountPill(const ARawText: string; out AMainText, APillText: string);
var
  OpenPos, K, Len: Integer;
  Candidate: string;
  HasDigit: Boolean;
begin
  AMainText := ARawText;
  APillText := '';
  Len := Length(ARawText);
  if (Len > 4) and (ARawText[Len] = ')') then
  begin
    OpenPos := Len - 1;
    while (OpenPos >= 1) and (ARawText[OpenPos] <> '(') do
      Dec(OpenPos);
    if (OpenPos > 2) and (OpenPos < Len - 1) then
    begin
      Candidate := Copy(ARawText, OpenPos + 1, Len - OpenPos - 1);
      HasDigit := False;
      for K := 1 to Length(Candidate) do
        if Candidate[K] in ['0'..'9'] then
        begin
          HasDigit := True;
          Break;
        end;
      if HasDigit then
      begin
        APillText := Trim(Candidate);
        AMainText := TrimRight(Copy(ARawText, 1, OpenPos - 1));
      end;
    end;
  end;
end;

{ TWebCheckListBox }

constructor TWebCheckListBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHotIndex := -1;
  FToggleOnRowClick := True;
  FShowCountPills := True;
  FShowEmptyState := True;
  FEmptyIcon := wikAuto;
  FBorderColor := RGB(203, 213, 225);       { #CBD5E1 }
  FActiveBorderColor := RGB(37, 99, 235);   { #2563EB }
  DoubleBuffered := True;
  Style := lbOwnerDrawFixed;
  ItemHeight := 38;
  Ctl3D := False;
  BorderStyle := bsSingle;
  Flat := True;
  Color := clWhite;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
end;

procedure TWebCheckListBox.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebCheckListBox');
end;

procedure TWebCheckListBox.CreateWnd;
begin
  inherited CreateWnd;
  if HandleAllocated then
    SetWindowPos(Handle, 0, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED);
end;

procedure TWebCheckListBox.Loaded;
begin
  inherited Loaded;
  DoubleBuffered := True;
  if (not Assigned(OnDrawItem)) and (Style <> lbOwnerDrawVariable) then
  begin
    Style := lbOwnerDrawFixed;
    if ItemHeight < 34 then
      ItemHeight := 38;
    Ctl3D := False;
    BorderStyle := bsSingle;
    Color := clWhite;
    if (Font.Name = 'MS Sans Serif') or (Font.Name = 'Tahoma') then
      Font.Name := 'Segoe UI';
    if Font.Size = 8 then
      Font.Size := 9;
  end;
end;

procedure TWebCheckListBox.SetEmptyTitle(const Value: string);
begin
  if FEmptyTitle <> Value then
  begin
    FEmptyTitle := Value;
    if Items.Count = 0 then Invalidate;
  end;
end;

procedure TWebCheckListBox.SetEmptySubtitle(const Value: string);
begin
  if FEmptySubtitle <> Value then
  begin
    FEmptySubtitle := Value;
    if Items.Count = 0 then Invalidate;
  end;
end;

procedure TWebCheckListBox.SetEmptyIcon(Value: TWebIconKind);
begin
  if FEmptyIcon <> Value then
  begin
    FEmptyIcon := Value;
    if Items.Count = 0 then Invalidate;
  end;
end;

procedure TWebCheckListBox.SetBorderColor(Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    if HandleAllocated and (BorderStyle = bsSingle) then
      PaintFlatBorder;
  end;
end;

procedure TWebCheckListBox.SetActiveBorderColor(Value: TColor);
begin
  if FActiveBorderColor <> Value then
  begin
    FActiveBorderColor := Value;
    if HandleAllocated and (BorderStyle = bsSingle) then
      PaintFlatBorder;
  end;
end;

procedure TWebCheckListBox.InvalidateItemRow(AIndex: Integer);
var
  R: TRect;
begin
  if not HandleAllocated then Exit;
  if (AIndex >= 0) and (AIndex < Items.Count) then
  begin
    R := ItemRect(AIndex);
    R.Left := 0;
    R.Right := ClientWidth;
    if (R.Bottom > R.Top) and (R.Bottom >= 0) and (R.Top <= ClientHeight) then
      InvalidateRect(Handle, @R, False);
  end;
end;

procedure TWebCheckListBox.ToggleItemCheck(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= Items.Count) then Exit;
  if not ItemEnabled[AIndex] or Header[AIndex] then Exit;

  if AllowGrayed then
  begin
    case State[AIndex] of
      cbUnchecked: State[AIndex] := cbChecked;
      cbChecked: State[AIndex] := cbGrayed;
      cbGrayed: State[AIndex] := cbUnchecked;
    end;
  end
  else
    Checked[AIndex] := not Checked[AIndex];

  ClickCheck;
  InvalidateItemRow(AIndex);
end;

procedure TWebCheckListBox.PaintFlatBorder;
var
  DC: HDC;
  R: TRect;
  Pen, OldPen: HPEN;
  OldBrush: HBRUSH;
  C: TColor;
begin
  if not HandleAllocated or (BorderStyle <> bsSingle) then Exit;
  DC := GetWindowDC(Handle);
  if DC = 0 then Exit;
  try
    GetWindowRect(Handle, R);
    OffsetRect(R, -R.Left, -R.Top);
    if Focused then
      C := FActiveBorderColor
    else
      C := FBorderColor;
    Pen := CreatePen(PS_SOLID, 1, ColorToRGB(C));
    OldPen := SelectObject(DC, Pen);
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    try
      Rectangle(DC, R.Left, R.Top, R.Right, R.Bottom);
    finally
      SelectObject(DC, OldBrush);
      SelectObject(DC, OldPen);
      DeleteObject(Pen);
    end;
  finally
    ReleaseDC(Handle, DC);
  end;
end;

procedure TWebCheckListBox.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  if BorderStyle = bsSingle then
    PaintFlatBorder;
end;

procedure TWebCheckListBox.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  Br: HBRUSH;
begin
  if not Assigned(OnDrawItem) and HandleAllocated then
  begin
    R := ClientRect;
    Br := CreateSolidBrush(ColorToRGB(Color));
    try
      FillRect(Message.DC, R, Br);
    finally
      DeleteObject(Br);
    end;
    Message.Result := 1;
  end
  else
    inherited;
end;

procedure TWebCheckListBox.WMPaint(var Message: TWMPaint);
var
  UpdR, FullR: TRect;
  C: TCanvas;
  DC: HDC;
  Saved: Integer;
  EffTitle, EffSub: string;
  EffIcon: TWebIconKind;
begin
  if (not Assigned(OnDrawItem)) and HandleAllocated and
     GetUpdateRect(Handle, UpdR, False) then
  begin
    { TCheckListBox.InvalidateCheck so invalida ~0..18px; expande para o card todo }
    if (UpdR.Right > UpdR.Left) and (UpdR.Right <= 32) and (ClientWidth > 40) then
    begin
      FullR := Classes.Rect(0, UpdR.Top, ClientWidth, UpdR.Bottom);
      InvalidateRect(Handle, @FullR, False);
    end;
  end;

  if Message.DC <> 0 then
  begin
    Saved := SaveDC(Message.DC);
    try
      inherited;
    finally
      if Saved <> 0 then
        RestoreDC(Message.DC, Saved);
    end;
  end
  else
    inherited;

  if (not Assigned(OnDrawItem)) and FShowEmptyState and (Items.Count = 0) and HandleAllocated then
  begin
    EffTitle := FEmptyTitle;
    if Trim(EffTitle) = '' then
      EffTitle := 'Lista vazia';
    EffSub := FEmptySubtitle;
    if Trim(EffSub) = '' then
      EffSub := 'Nenhum item dispon'#237'vel para sele'#231#227'o.';
    EffIcon := FEmptyIcon;
    if (EffIcon = wikAuto) or (EffIcon = wikNone) then
      EffIcon := wikCheckCircle;

    if Message.DC <> 0 then
      DC := Message.DC
    else
      DC := GetDC(Handle);
    if DC <> 0 then
    begin
      C := TCanvas.Create;
      try
        C.Handle := DC;
        DrawDuotoneEmptyState(C, ClientRect, EffIcon, EffTitle, EffSub, Color, Font.Name);
      finally
        C.Handle := 0;
        C.Free;
        if Message.DC = 0 then
          ReleaseDC(Handle, DC);
      end;
    end;
  end;

  if BorderStyle = bsSingle then
  begin
    if Message.DC = 0 then
      PaintFlatBorder
    else
    begin
      C := TCanvas.Create;
      try
        C.Handle := Message.DC;
        C.Brush.Style := bsClear;
        C.Pen.Style := psSolid;
        C.Pen.Width := 1;
        if Focused then C.Pen.Color := FActiveBorderColor else C.Pen.Color := FBorderColor;
        C.Rectangle(0, 0, ClientWidth, ClientHeight);
      finally
        C.Handle := 0;
        C.Free;
      end;
    end;
  end;
end;

procedure TWebCheckListBox.CNDrawItem(var Message: TWMDrawItem);
var
  DrawState: TOwnerDrawState;
begin
  if Assigned(OnDrawItem) then
  begin
    inherited;
    Exit;
  end;

  with Message.DrawItemStruct^ do
  begin
    if itemAction = ODA_FOCUS then Exit;
    if not HandleAllocated then Exit;

    DrawState := [];
    if (itemState and ODS_SELECTED) <> 0 then Include(DrawState, odSelected);
    if (itemState and ODS_DISABLED) <> 0 then Include(DrawState, odDisabled);
    if (itemState and ODS_FOCUS) <> 0 then Include(DrawState, odFocused);
    if (itemState and ODS_GRAYED) <> 0 then Include(DrawState, odGrayed);

    Canvas.Handle := hDC;
    Canvas.Font := Font;
    Canvas.Brush := Brush;
    try
      if (Integer(itemID) >= 0) and (Integer(itemID) < Items.Count) then
        DrawModernItem(Integer(itemID), rcItem, DrawState)
      else
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := Color;
        Canvas.FillRect(rcItem);
      end;
    finally
      Canvas.Handle := 0;
    end;
  end;
  Message.Result := 1;
end;

procedure TWebCheckListBox.DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  if Assigned(OnDrawItem) then
    inherited DrawItem(Index, Rect, State)
  else
    DrawModernItem(Index, Rect, State);
end;

procedure TWebCheckListBox.DrawModernItem(Index: Integer; const ARect: TRect; AState: TOwnerDrawState);
var
  CardR, AccentR, ChkR, DashR, PillR, TextR: TRect;
  IsChecked, IsGrayed, IsEnabled, IsHot, IsHeaderRow: Boolean;
  CardFill, CardBorder, BoxBorder, PillBg, PillBorder, PillTextColor: TColor;
  RawText, MainText, PillText: string;
  CardW, ChkTop, PillW, PillH, MidY, HdrPad: Integer;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(ARect);

  if (Index < 0) or (Index >= Items.Count) then Exit;

  IsHeaderRow := Header[Index];
  if IsHeaderRow then
  begin
    CardR := Classes.Rect(ARect.Left + 6, ARect.Top + 3, ARect.Right - 6, ARect.Bottom - 3);
    DrawSmoothRoundRectGdip(Canvas, CardR, 6, RGB(248, 250, 252), RGB(226, 232, 240), 1);
    Canvas.Font.Name := Font.Name;
    Canvas.Font.Size := 8;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := RGB(71, 85, 105);
    Canvas.Brush.Style := bsClear;
    HdrPad := CardR.Left + 10;
    TextR := Classes.Rect(HdrPad, CardR.Top, CardR.Right - 10, CardR.Bottom);
    MainText := UpperCase(Items[Index]);
    DrawText(Canvas.Handle, PChar(MainText), Length(MainText), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    Exit;
  end;

  CardW := ARect.Right - ARect.Left - 12;
  if CardW < 40 then Exit;

  CardR := Classes.Rect(ARect.Left + 6, ARect.Top + 2, ARect.Right - 6, ARect.Bottom - 2);
  IsGrayed := Self.State[Index] = cbGrayed;
  IsChecked := Checked[Index] or IsGrayed;
  IsEnabled := Enabled and ItemEnabled[Index] and not (odDisabled in AState);
  IsHot := (Index = FHotIndex) and IsEnabled;

  if not IsEnabled then
  begin
    CardFill := RGB(248, 250, 252);
    CardBorder := RGB(226, 232, 240);
  end
  else if IsChecked then
  begin
    if IsHot then
      CardFill := RGB(224, 239, 255)
    else
      CardFill := RGB(239, 246, 255); { #EFF6FF }
    CardBorder := RGB(147, 197, 253);   { #93C5FD }
  end
  else if IsHot then
  begin
    CardFill := RGB(248, 250, 252);     { #F8FAFC }
    CardBorder := RGB(203, 213, 225);   { #CBD5E1 }
  end
  else
  begin
    CardFill := clWhite;
    CardBorder := RGB(226, 232, 240);   { #E2E8F0 }
  end;

  DrawSmoothRoundRectGdip(Canvas, CardR, 7, CardFill, CardBorder, 1);

  { Barra lateral de acento 3px no card marcado }
  if IsChecked and IsEnabled and (CardR.Bottom - CardR.Top >= 18) then
  begin
    AccentR := Classes.Rect(CardR.Left + 3, CardR.Top + 6, CardR.Left + 6, CardR.Bottom - 6);
    DrawSmoothRoundRectGdip(Canvas, AccentR, 2, CLR_ACCENT_BLUE, CLR_ACCENT_BLUE, 0);
  end;

  { Checkbox GDI+ 17x17 arredondado (radius 5) }
  ChkTop := (CardR.Top + CardR.Bottom - 17) div 2;
  ChkR := Classes.Rect(CardR.Left + 12, ChkTop, CardR.Left + 29, ChkTop + 17);
  if IsChecked then
  begin
    if IsEnabled then
      DrawSmoothRoundRectGradientGdip(Canvas, ChkR, 5,
        RGB(59, 130, 246), RGB(37, 99, 235), RGB(29, 78, 216), 1)
    else
      DrawSmoothRoundRectGdip(Canvas, ChkR, 5, RGB(148, 163, 184), RGB(148, 163, 184), 1);

    if IsGrayed then
    begin
      MidY := (ChkR.Top + ChkR.Bottom) div 2;
      DashR := Classes.Rect(ChkR.Left + 4, MidY - 1, ChkR.Right - 4, MidY + 1);
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := clWhite;
      Canvas.FillRect(DashR);
    end
    else
      DrawCheckMarkGdip(Canvas, ChkR, clWhite, 2.0);
  end
  else
  begin
    if not IsEnabled then
      BoxBorder := RGB(226, 232, 240)
    else if IsHot then
      BoxBorder := RGB(148, 163, 184)
    else
      BoxBorder := RGB(203, 213, 225); { #CBD5E1 }
    DrawSmoothRoundRectGdip(Canvas, ChkR, 5, clWhite, BoxBorder, 1);
  end;

  { Parse de Pill de Contagem no sufixo "Nome (120 hinos)" }
  RawText := Items[Index];
  if FShowCountPills then
    SplitCountPill(RawText, MainText, PillText)
  else
  begin
    MainText := RawText;
    PillText := '';
  end;

  PillW := 0;
  FillChar(PillR, SizeOf(PillR), 0);
  if (PillText <> '') and (CardW >= 160) then
  begin
    Canvas.Font.Name := Font.Name;
    Canvas.Font.Size := 8;
    Canvas.Font.Style := [fsBold];
    PillW := Min(120, Canvas.TextWidth(PillText) + 14);
    if PillW > CardW div 2 then
      PillText := '';
  end
  else
    PillText := '';

  if PillText <> '' then
  begin
    PillH := 20;
    PillR := Classes.Rect(
      CardR.Right - 10 - PillW,
      (CardR.Top + CardR.Bottom - PillH) div 2,
      CardR.Right - 10,
      (CardR.Top + CardR.Bottom + PillH) div 2);

    if not IsEnabled then
    begin
      PillBg := RGB(241, 245, 249);
      PillBorder := RGB(226, 232, 240);
      PillTextColor := RGB(148, 163, 184);
    end
    else if IsChecked then
    begin
      PillBg := RGB(219, 234, 254);     { #DBEAFE }
      PillBorder := RGB(191, 219, 254); { #BFDBFE }
      PillTextColor := RGB(29, 78, 216);{ #1D4ED8 }
    end
    else
    begin
      PillBg := RGB(241, 245, 249);     { #F1F5F9 }
      PillBorder := RGB(226, 232, 240); { #E2E8F0 }
      PillTextColor := RGB(100, 116, 139); { #64748B }
    end;

    DrawSmoothRoundRectGdip(Canvas, PillR, 10, PillBg, PillBorder, 1);
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := PillTextColor;
    DrawText(Canvas.Handle, PChar(PillText), Length(PillText), PillR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    TextR := Classes.Rect(ChkR.Right + 10, CardR.Top + 1, PillR.Left - 8, CardR.Bottom - 1);
  end
  else
    TextR := Classes.Rect(ChkR.Right + 10, CardR.Top + 1, CardR.Right - 10, CardR.Bottom - 1);

  { Texto principal }
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Name := Font.Name;
  Canvas.Font.Size := Font.Size;
  if IsChecked then
    Canvas.Font.Style := [fsBold]
  else
    Canvas.Font.Style := [];

  if not IsEnabled then
    Canvas.Font.Color := RGB(148, 163, 184)
  else if IsChecked then
    Canvas.Font.Color := RGB(15, 23, 42)
  else
    Canvas.Font.Color := RGB(51, 65, 85);

  DrawText(Canvas.Handle, PChar(MainText), Length(MainText), TextR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TWebCheckListBox.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx, OldHot: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  if Assigned(OnDrawItem) then Exit;

  Idx := ItemAtPos(Point(X, Y), True);
  if (Idx >= 0) and (Idx < Items.Count) and (not Header[Idx]) and ItemEnabled[Idx] then
    Cursor := crHandPoint
  else
  begin
    Cursor := crDefault;
    Idx := -1;
  end;

  if Idx <> FHotIndex then
  begin
    OldHot := FHotIndex;
    FHotIndex := Idx;
    if OldHot >= 0 then InvalidateItemRow(OldHot);
    if FHotIndex >= 0 then InvalidateItemRow(FHotIndex);
  end;
end;

procedure TWebCheckListBox.CMMouseLeave(var Message: TMessage);
var
  OldHot: Integer;
begin
  inherited;
  if FHotIndex >= 0 then
  begin
    OldHot := FHotIndex;
    FHotIndex := -1;
    InvalidateItemRow(OldHot);
  end;
end;

procedure TWebCheckListBox.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
  OldState: TCheckBoxState;
  InVisualCheck: Boolean;
begin
  if Assigned(OnDrawItem) then
  begin
    inherited MouseDown(Button, Shift, X, Y);
    Exit;
  end;

  Idx := ItemAtPos(Point(X, Y), True);
  if (Button = mbLeft) and (Idx >= 0) and (Idx < Items.Count) and
     ItemEnabled[Idx] and (not Header[Idx]) then
  begin
    OldState := Self.State[Idx];
    inherited MouseDown(Button, Shift, X, Y);
    InVisualCheck := (X >= 14) and (X <= 38);
    { Se X caiu no checkbox nativo invisivel (0..GetCheckWidth), inherited ja alternou OldState;
      se X caiu fora, alternamos aqui para clique no card inteiro sem double-toggle }
    if (Self.State[Idx] = OldState) and (FToggleOnRowClick or InVisualCheck) then
      ToggleItemCheck(Idx)
    else
      InvalidateItemRow(Idx);
  end
  else
    inherited MouseDown(Button, Shift, X, Y);
end;

procedure TWebCheckListBox.KeyPress(var Key: Char);
var
  Idx: Integer;
begin
  Idx := ItemIndex;
  inherited KeyPress(Key);
  if (not Assigned(OnDrawItem)) and (Key = ' ') and (Idx >= 0) and (Idx < Items.Count) then
    InvalidateItemRow(Idx);
end;

procedure TWebCheckListBox.WMVScroll(var Message: TWMVScroll);
var
  OldHot: Integer;
begin
  inherited;
  if (not Assigned(OnDrawItem)) and (Style <> lbOwnerDrawVariable) then
  begin
    if FHotIndex >= 0 then
    begin
      OldHot := FHotIndex;
      FHotIndex := -1;
      InvalidateItemRow(OldHot);
    end;
    Invalidate;
  end;
end;

procedure TWebCheckListBox.WMMouseWheel(var Message: TWMMouseWheel);
var
  OldHot: Integer;
begin
  inherited;
  if (not Assigned(OnDrawItem)) and (Style <> lbOwnerDrawVariable) then
  begin
    if FHotIndex >= 0 then
    begin
      OldHot := FHotIndex;
      FHotIndex := -1;
      InvalidateItemRow(OldHot);
    end;
    Invalidate;
  end;
end;

procedure TWebCheckListBox.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if BorderStyle = bsSingle then PaintFlatBorder;
end;

procedure TWebCheckListBox.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if BorderStyle = bsSingle then PaintFlatBorder;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebCheckListBox]);
end;

initialization
  Classes.RegisterClass(TWebCheckListBox);

end.
