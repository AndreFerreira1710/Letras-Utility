unit uWebIBDate;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  StdCtrls, Mask, Math, IB_Components, IB_EditButton, IB_Controls,
  uWebButton, uWebIcons;

type
  TWebIBDate = class;

  TWebDateCell = record
    DateVal: TDateTime;
    DayNum: Word;
    InMonth: Boolean;
  end;

  { Popup Calendario Moderno Estilo 2A - SaaS Clean Blue }
  TWebDatePopup = class(TCustomControl)
  private
    FOwnerDate: TWebIBDate;
    FViewYear: Word;
    FViewMonth: Word;
    FSelectedDate: TDateTime;
    FHasSelection: Boolean;
    FCells: array[0..41] of TWebDateCell;
    FPrevRect: TRect;
    FNextRect: TRect;
    FTodayRect: TRect;
    FClearRect: TRect;
    FCellRects: array[0..41] of TRect;
    FHoverKind: Integer; { 0=none, 1=prev, 2=next, 3=cell, 4=today, 5=clear }
    FHoverCell: Integer;
    FClosing: Boolean;
    procedure BuildCalendarGrid;
    procedure UpdateLayoutRects(const ARect: TRect);
    procedure HitTestPoint(X, Y: Integer; out AKind, ACell: Integer);
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
    procedure WMCaptureChanged(var Message: TMessage); message WM_CAPTURECHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure PaintToCanvas(ACanvas: TCanvas; const ARect: TRect);
    procedure ShowAtControl(ADateCtrl: TWebIBDate; AInitDate: TDateTime; AHasDate: Boolean);
    procedure ClosePopup;
  end;

  { TIB_Date Modernizado Estilo 2A - Input Clean + Clear x + Badge #EFF6FF }
  TWebIBDate = class(TIB_Date)
  private
    FPlaceholder: string;
    FShowClearButton: Boolean;
    FHoverBtn: Integer; { 0=none, 1=cal, 2=clear }
    FPopup: TWebDatePopup;
    FPopupOpen: Boolean;
    FPrevEmpty: Boolean;
    FReservedW: Integer;
    procedure SetPlaceholder(const Value: string);
    procedure SetShowClearButton(Value: Boolean);
    function HasWebPanelParent: Boolean;
    function GetActionReserveWidth: Integer;
    procedure GetButtonRects(out AClearR, ACalR: TRect);
    procedure UpdateEditTextRect;
    procedure PaintRightOverlay(ATargetDC: HDC = 0);
    procedure PaintStandaloneBorder(DC: HDC);
    procedure ApplyPickedDate(ADate: TDateTime);
    procedure ClearDateValue;
    procedure TogglePopup;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonUp(var Message: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMSetCursor(var Message: TWMSetCursor); message WM_SETCURSOR;
    procedure WMKeyDown(var Message: TWMKeyDown); message WM_KEYDOWN;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Change; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure DoEditButtonClick; override;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function IsDateEmpty: Boolean;
    procedure CloseCalendarPopup;
    procedure RenderPreview(ACanvas: TCanvas; const ARect: TRect; AIsFocused: Boolean = False);
    property PopupCalendar: TWebDatePopup read FPopup;
  published
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property ShowClearButton: Boolean read FShowClearButton write SetShowClearButton default True;
  end;

procedure Register;

implementation

const
  POPUP_W = 252;
  POPUP_H = 258;
  HDR_H   = 38;
  WK_H    = 24;
  FTR_H   = 38;

  MESES_PT: array[1..12] of string = (
    'Janeiro', 'Fevereiro', 'Mar'#231'o', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  );

  DIAS_SEMANA_PT: array[0..6] of string = (
    'Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'S'#225'b'
  );

function SameCalendarDay(D1, D2: TDateTime): Boolean;
begin
  Result := Trunc(D1) = Trunc(D2);
end;

function SafeScreenPtInRect(const R: TRect; P: TPoint): Boolean;
begin
  Result := (P.X >= R.Left) and (P.X < R.Right) and (P.Y >= R.Top) and (P.Y < R.Bottom);
end;

{ TWebDatePopup }

constructor TWebDatePopup.Create(AOwner: TComponent);
var
  Y, M, D: Word;
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csCaptureMouse, csClickEvents];
  DoubleBuffered := True;
  Width := POPUP_W;
  Height := POPUP_H;
  FHoverKind := 0;
  FHoverCell := -1;
  DecodeDate(SysUtils.Date, Y, M, D);
  FViewYear := Y;
  FViewMonth := M;
  FSelectedDate := SysUtils.Date;
  FHasSelection := False;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  BuildCalendarGrid;
  UpdateLayoutRects(Classes.Rect(0, 0, POPUP_W, POPUP_H));
end;

procedure TWebDatePopup.CreateParams(var Params: TCreateParams);
var
  ParentFrm: TCustomForm;
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP or WS_CLIPCHILDREN;
  Params.ExStyle := WS_EX_TOOLWINDOW or WS_EX_TOPMOST;
  if (GetVersion and $FF) >= 5 then
    Params.WindowClass.Style := Params.WindowClass.Style or $00020000; { CS_DROPSHADOW }
  if (FOwnerDate <> nil) then
  begin
    ParentFrm := GetParentForm(FOwnerDate);
    if ParentFrm <> nil then
      Params.WndParent := ParentFrm.Handle;
  end;
  StrPCopy(Params.WinClassName, 'TLetrasWebDatePopup');
end;

procedure TWebDatePopup.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

procedure TWebDatePopup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TWebDatePopup.WMCaptureChanged(var Message: TMessage);
begin
  inherited;
  if (not FClosing) and Visible and (Message.LParam <> Integer(Handle)) then
    ClosePopup;
end;

procedure TWebDatePopup.BuildCalendarGrid;
var
  FirstDay, StartDay, CurDay: TDateTime;
  LeadCols, I: Integer;
  Y, M, D: Word;
begin
  FirstDay := EncodeDate(FViewYear, FViewMonth, 1);
  LeadCols := DayOfWeek(FirstDay) - 1; { 0=Dom..6=Sab }
  StartDay := FirstDay - LeadCols;
  for I := 0 to 41 do
  begin
    CurDay := StartDay + I;
    DecodeDate(CurDay, Y, M, D);
    FCells[I].DateVal := CurDay;
    FCells[I].DayNum := D;
    FCells[I].InMonth := (M = FViewMonth) and (Y = FViewYear);
  end;
end;

procedure TWebDatePopup.UpdateLayoutRects(const ARect: TRect);
var
  I, Col, Row: Integer;
  GridLeft, GridTop, GridW, GridH, CellW, CellH, PadX, FtrTop: Integer;
begin
  FPrevRect := Classes.Rect(ARect.Left + 10, ARect.Top + 7, ARect.Left + 34, ARect.Top + 31);
  FNextRect := Classes.Rect(ARect.Right - 34, ARect.Top + 7, ARect.Right - 10, ARect.Top + 31);

  PadX := 10;
  GridLeft := ARect.Left + PadX;
  GridW := (ARect.Right - ARect.Left) - PadX * 2;
  GridTop := ARect.Top + HDR_H + WK_H + 2;
  FtrTop := ARect.Bottom - FTR_H;
  GridH := FtrTop - GridTop - 4;
  CellW := GridW div 7;
  CellH := GridH div 6;

  for I := 0 to 41 do
  begin
    Col := I mod 7;
    Row := I div 7;
    FCellRects[I] := Classes.Rect(
      GridLeft + Col * CellW + 1,
      GridTop + Row * CellH + 1,
      GridLeft + (Col + 1) * CellW - 1,
      GridTop + (Row + 1) * CellH - 1
    );
  end;

  FTodayRect := Classes.Rect(ARect.Left + 10, FtrTop + 6, ARect.Left + 74, ARect.Bottom - 6);
  FClearRect := Classes.Rect(ARect.Right - 76, FtrTop + 6, ARect.Right - 10, ARect.Bottom - 6);
end;

procedure TWebDatePopup.HitTestPoint(X, Y: Integer; out AKind, ACell: Integer);
var
  P: TPoint;
  I: Integer;
begin
  AKind := 0;
  ACell := -1;
  P := Point(X, Y);

  if SafeScreenPtInRect(FPrevRect, P) then
  begin
    AKind := 1;
    Exit;
  end;
  if SafeScreenPtInRect(FNextRect, P) then
  begin
    AKind := 2;
    Exit;
  end;
  if SafeScreenPtInRect(FTodayRect, P) then
  begin
    AKind := 4;
    Exit;
  end;
  if SafeScreenPtInRect(FClearRect, P) then
  begin
    AKind := 5;
    Exit;
  end;
  for I := 0 to 41 do
    if SafeScreenPtInRect(FCellRects[I], P) then
    begin
      AKind := 3;
      ACell := I;
      Exit;
    end;
end;

procedure TWebDatePopup.ShowAtControl(ADateCtrl: TWebIBDate; AInitDate: TDateTime; AHasDate: Boolean);
var
  P: TPoint;
  ScrR, RgnR: TRect;
  Rgn: HRGN;
  Y, M, D: Word;
  Mon: TMonitor;
begin
  FOwnerDate := ADateCtrl;
  FHasSelection := AHasDate and (AInitDate > 100);
  if FHasSelection then
    FSelectedDate := Trunc(AInitDate)
  else
    FSelectedDate := SysUtils.Date;

  DecodeDate(FSelectedDate, Y, M, D);
  FViewYear := Y;
  FViewMonth := M;
  FHoverKind := 0;
  FHoverCell := -1;
  FClosing := False;
  BuildCalendarGrid;
  UpdateLayoutRects(Classes.Rect(0, 0, POPUP_W, POPUP_H));

  P := ADateCtrl.ClientToScreen(Point(0, ADateCtrl.Height + 5));
  Mon := Screen.MonitorFromPoint(P);
  if Mon <> nil then
    ScrR := Mon.WorkareaRect
  else
    ScrR := Classes.Rect(0, 0, Screen.Width, Screen.Height);

  if P.Y + POPUP_H > ScrR.Bottom - 4 then
    P.Y := ADateCtrl.ClientToScreen(Point(0, 0)).Y - POPUP_H - 5;
  if P.X + POPUP_W > ScrR.Right - 4 then
    P.X := ScrR.Right - POPUP_W - 4;
  if P.X < ScrR.Left + 4 then
    P.X := ScrR.Left + 4;

  Width := POPUP_W;
  Height := POPUP_H;
  HandleNeeded;
  RgnR := Classes.Rect(0, 0, Width + 1, Height + 1);
  Rgn := CreateRoundRectRgn(RgnR.Left, RgnR.Top, RgnR.Right, RgnR.Bottom, 11, 11);
  SetWindowRgn(Handle, Rgn, True);

  SetWindowPos(Handle, HWND_TOPMOST, P.X, P.Y, Width, Height,
    SWP_SHOWWINDOW or SWP_NOACTIVATE);
  Visible := True;
  Invalidate;
  SetCapture(Handle);
end;

procedure TWebDatePopup.ClosePopup;
begin
  if FClosing then Exit;
  FClosing := True;
  try
    if GetCapture = Handle then
      ReleaseCapture;
    if HandleAllocated then
      ShowWindow(Handle, SW_HIDE);
    Visible := False;
    if FOwnerDate <> nil then
      FOwnerDate.FPopupOpen := False;
  finally
    FClosing := False;
  end;
end;

procedure TWebDatePopup.Paint;
begin
  PaintToCanvas(Canvas, ClientRect);
end;

procedure TWebDatePopup.PaintToCanvas(ACanvas: TCanvas; const ARect: TRect);
var
  HdrR, WkR, FtrR, TitleR, DayHdrR, CellR: TRect;
  I, Col, ColW, MidY, MidX: Integer;
  TodayDate: TDateTime;
  TitleStr, DayStr: string;
  IsToday, IsSel, IsHover, IsWknd: Boolean;
  FillC, BdrC, TxtC: TColor;

  procedure DrawNavChevron(const R: TRect; IsRight, Hot: Boolean);
  var
    CX, CY: Integer;
    PenC: TColor;
  begin
    if Hot then
      DrawSmoothRoundRectGdip(ACanvas, R, 6, RGB(239, 246, 255), RGB(37, 99, 235), 1)
    else
      DrawSmoothRoundRectGdip(ACanvas, R, 6, clWhite, RGB(226, 232, 240), 1);

    if Hot then PenC := RGB(37, 99, 235) else PenC := RGB(71, 85, 105);
    CX := (R.Left + R.Right) div 2;
    CY := (R.Top + R.Bottom) div 2;
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Width := 2;
    ACanvas.Pen.Color := PenC;
    if IsRight then
    begin
      ACanvas.MoveTo(CX - 2, CY - 4);
      ACanvas.LineTo(CX + 2, CY);
      ACanvas.LineTo(CX - 2, CY + 4);
    end
    else
    begin
      ACanvas.MoveTo(CX + 2, CY - 4);
      ACanvas.LineTo(CX - 2, CY);
      ACanvas.LineTo(CX + 2, CY + 4);
    end;
  end;

begin
  UpdateLayoutRects(ARect);

  { Card externo arredondado Estilo 2A }
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ARect);
  DrawSmoothRoundRectGdip(ACanvas, ARect, 10, clWhite, RGB(203, 213, 225), 1);

  { Header #F8FAFC com mes/ano + botoes < > }
  HdrR := Classes.Rect(ARect.Left + 1, ARect.Top + 1, ARect.Right - 1, ARect.Top + HDR_H);
  DrawSmoothRoundRectGdip(ACanvas, HdrR, 9, RGB(248, 250, 252), clNone, 0);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGB(248, 250, 252);
  ACanvas.FillRect(Classes.Rect(HdrR.Left, HdrR.Top + 10, HdrR.Right, HdrR.Bottom));
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := RGB(226, 232, 240);
  ACanvas.MoveTo(HdrR.Left, HdrR.Bottom);
  ACanvas.LineTo(HdrR.Right, HdrR.Bottom);

  DrawNavChevron(FPrevRect, False, FHoverKind = 1);
  DrawNavChevron(FNextRect, True, FHoverKind = 2);

  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 9;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGB(15, 23, 42);
  TitleStr := MESES_PT[FViewMonth] + ' ' + IntToStr(FViewYear);
  TitleR := Classes.Rect(FPrevRect.Right + 4, HdrR.Top, FNextRect.Left - 4, HdrR.Bottom);
  DrawText(ACanvas.Handle, PChar(TitleStr), Length(TitleStr), TitleR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Linha de dias da semana: Dom..Sab }
  WkR := Classes.Rect(ARect.Left + 10, HdrR.Bottom + 2, ARect.Right - 10, HdrR.Bottom + WK_H);
  ColW := (WkR.Right - WkR.Left) div 7;
  ACanvas.Font.Size := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGB(100, 116, 139);
  for Col := 0 to 6 do
  begin
    DayHdrR := Classes.Rect(WkR.Left + Col * ColW, WkR.Top, WkR.Left + (Col + 1) * ColW, WkR.Bottom);
    DrawText(ACanvas.Handle, PChar(DIAS_SEMANA_PT[Col]), Length(DIAS_SEMANA_PT[Col]),
      DayHdrR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  { Grade 6x7 de dias }
  TodayDate := SysUtils.Date;
  ACanvas.Font.Size := 9;
  for I := 0 to 41 do
  begin
    CellR := FCellRects[I];
    IsToday := SameCalendarDay(FCells[I].DateVal, TodayDate);
    IsSel := FHasSelection and SameCalendarDay(FCells[I].DateVal, FSelectedDate);
    IsHover := (FHoverKind = 3) and (FHoverCell = I);
    IsWknd := ((I mod 7) = 0) or ((I mod 7) = 6);

    if IsSel then
    begin
      DrawSmoothRoundRectGradientGdip(ACanvas, CellR, 6,
        RGB(59, 130, 246), RGB(37, 99, 235), RGB(29, 78, 216), 1);
      ACanvas.Font.Style := [fsBold];
      TxtC := clWhite;
    end
    else
    begin
      if IsHover then
      begin
        FillC := RGB(239, 246, 255);
        if IsToday then BdrC := RGB(59, 130, 246) else BdrC := RGB(191, 219, 254);
        DrawSmoothRoundRectGdip(ACanvas, CellR, 6, FillC, BdrC, 1);
      end
      else if IsToday then
        DrawSmoothRoundRectGdip(ACanvas, CellR, 6, clWhite, RGB(147, 197, 253), 1);

      if not FCells[I].InMonth then
      begin
        ACanvas.Font.Style := [];
        TxtC := RGB(203, 213, 225);
      end
      else if IsToday then
      begin
        ACanvas.Font.Style := [fsBold];
        TxtC := RGB(29, 78, 216);
      end
      else if IsWknd then
      begin
        ACanvas.Font.Style := [];
        TxtC := RGB(100, 116, 139);
      end
      else
      begin
        ACanvas.Font.Style := [];
        TxtC := RGB(30, 41, 59);
      end;
    end;

    ACanvas.Brush.Style := bsClear;
    ACanvas.Font.Color := TxtC;
    DayStr := IntToStr(FCells[I].DayNum);
    DrawText(ACanvas.Handle, PChar(DayStr), Length(DayStr), CellR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  { Footer #FAFBFD com pills [Hoje] e [Limpar] }
  FtrR := Classes.Rect(ARect.Left + 1, ARect.Bottom - FTR_H, ARect.Right - 1, ARect.Bottom - 1);
  DrawSmoothRoundRectGdip(ACanvas, FtrR, 9, RGB(250, 251, 253), clNone, 0);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGB(250, 251, 253);
  ACanvas.FillRect(Classes.Rect(FtrR.Left, FtrR.Top, FtrR.Right, FtrR.Top + 10));
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := RGB(241, 245, 249);
  ACanvas.MoveTo(FtrR.Left, FtrR.Top);
  ACanvas.LineTo(FtrR.Right, FtrR.Top);

  { Botao Hoje }
  if FHoverKind = 4 then
    DrawSmoothRoundRectGdip(ACanvas, FTodayRect, 6, RGB(219, 234, 254), RGB(59, 130, 246), 1)
  else
    DrawSmoothRoundRectGdip(ACanvas, FTodayRect, 6, RGB(239, 246, 255), RGB(191, 219, 254), 1);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGB(29, 78, 216);
  MidX := 0; MidY := 0;
  if (MidX = 0) and (MidY = 0) then ; { silencia warning de var nao usada caso compilador alerte }
  DrawText(ACanvas.Handle, 'Hoje', 4, FTodayRect,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Botao Limpar }
  if FHoverKind = 5 then
  begin
    DrawSmoothRoundRectGdip(ACanvas, FClearRect, 6, RGB(254, 226, 226), RGB(252, 165, 165), 1);
    ACanvas.Font.Color := RGB(220, 38, 38);
  end
  else
  begin
    DrawSmoothRoundRectGdip(ACanvas, FClearRect, 6, RGB(241, 245, 249), RGB(226, 232, 240), 1);
    ACanvas.Font.Color := RGB(71, 85, 105);
  end;
  DrawText(ACanvas.Handle, 'Limpar', 6, FClearRect,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Contorno externo nitido por cima de tudo }
  DrawSmoothRoundRectGdip(ACanvas, ARect, 10, clNone, RGB(203, 213, 225), 1);
end;

procedure TWebDatePopup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewKind, NewCell: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  if (X < 0) or (Y < 0) or (X >= Width) or (Y >= Height) then
  begin
    NewKind := 0;
    NewCell := -1;
    Cursor := crArrow;
  end
  else
  begin
    HitTestPoint(X, Y, NewKind, NewCell);
    if NewKind <> 0 then Cursor := crHandPoint else Cursor := crArrow;
  end;

  if (NewKind <> FHoverKind) or (NewCell <> FHoverCell) then
  begin
    FHoverKind := NewKind;
    FHoverCell := NewCell;
    Invalidate;
  end;
end;

procedure TWebDatePopup.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Kind, Cell: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (X < 0) or (Y < 0) or (X >= Width) or (Y >= Height) then
  begin
    ClosePopup;
    Exit;
  end;
  if Button <> mbLeft then Exit;

  HitTestPoint(X, Y, Kind, Cell);
  case Kind of
    1: begin
         Dec(FViewMonth);
         if FViewMonth < 1 then
         begin
           FViewMonth := 12;
           Dec(FViewYear);
         end;
         BuildCalendarGrid;
         Invalidate;
       end;
    2: begin
         Inc(FViewMonth);
         if FViewMonth > 12 then
         begin
           FViewMonth := 1;
           Inc(FViewYear);
         end;
         BuildCalendarGrid;
         Invalidate;
       end;
    3: if (Cell >= 0) and (Cell <= 41) then
       begin
         if FOwnerDate <> nil then
           FOwnerDate.ApplyPickedDate(FCells[Cell].DateVal);
         ClosePopup;
       end;
    4: begin
         if FOwnerDate <> nil then
           FOwnerDate.ApplyPickedDate(SysUtils.Date);
         ClosePopup;
       end;
    5: begin
         if FOwnerDate <> nil then
           FOwnerDate.ClearDateValue;
         ClosePopup;
       end;
  end;
end;

procedure TWebDatePopup.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Visible and HandleAllocated and (GetCapture <> Handle) then
    SetCapture(Handle);
end;

{ TWebIBDate }

constructor TWebIBDate.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPlaceholder := 'dd/mm/aaaa';
  FShowClearButton := True;
  FHoverBtn := 0;
  FPopup := nil;
  FPopupOpen := False;
  FPrevEmpty := True;
  FReservedW := -1;

  BorderStyle := bsNone;
  Ctl3D := False;
  ParentCtl3D := False;
  Color := clWhite;
  ButtonStyle := ebsNone;
  AlwaysShowButton := False;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  Font.Color := RGB(15, 23, 42);
  Width := 132;
  Height := 23;
end;

destructor TWebIBDate.Destroy;
begin
  if FPopup <> nil then
  begin
    FPopup.ClosePopup;
    FreeAndNil(FPopup);
  end;
  inherited Destroy;
end;

procedure TWebIBDate.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := (Params.Style or ES_MULTILINE) and (not ES_WANTRETURN) and (not ES_AUTOVSCROLL);
  StrPCopy(Params.WinClassName, 'TLetrasWebIBDate');
end;

procedure TWebIBDate.CreateWnd;
begin
  inherited CreateWnd;
  FReservedW := -1;
  UpdateEditTextRect;
end;

procedure TWebIBDate.Loaded;
begin
  inherited Loaded;
  BorderStyle := bsNone;
  Ctl3D := False;
  ParentCtl3D := False;
  Color := clWhite;
  ButtonStyle := ebsNone;
  AlwaysShowButton := False;
  Font.Name := 'Segoe UI';
  if Font.Size = 8 then
    Font.Size := 9;
  FReservedW := -1;
  if HandleAllocated then
    UpdateEditTextRect;
end;

procedure TWebIBDate.SetPlaceholder(const Value: string);
begin
  if FPlaceholder <> Value then
  begin
    FPlaceholder := Value;
    Invalidate;
  end;
end;

procedure TWebIBDate.SetShowClearButton(Value: Boolean);
begin
  if FShowClearButton <> Value then
  begin
    FShowClearButton := Value;
    FReservedW := -1;
    UpdateEditTextRect;
    Invalidate;
  end;
end;

function TWebIBDate.HasWebPanelParent: Boolean;
begin
  Result := (Parent <> nil) and (Pos('TWebPanel', Parent.ClassName) = 1);
end;

function TWebIBDate.IsDateEmpty: Boolean;
var
  I: Integer;
  S: string;
begin
  S := Text;
  for I := 1 to Length(S) do
    if S[I] in ['0'..'9'] then
    begin
      Result := False;
      Exit;
    end;
  Result := True;
end;

function TWebIBDate.GetActionReserveWidth: Integer;
begin
  Result := 28; { CalBtnR width 24 + 4px respiro }
  if FShowClearButton and (not IsDateEmpty) and Enabled and (not ReadOnly) then
    Result := 46; { Clear 15px + Cal 24px + espacos }
end;

procedure TWebIBDate.GetButtonRects(out AClearR, ACalR: TRect);
var
  PadV, CalW, ClearSz, MidY: Integer;
begin
  if HasWebPanelParent then PadV := 1 else PadV := 2;
  CalW := 23;
  ACalR := Classes.Rect(ClientWidth - CalW - PadV, PadV, ClientWidth - PadV, ClientHeight - PadV);
  if ACalR.Bottom <= ACalR.Top then
    ACalR := Classes.Rect(ClientWidth - CalW - 1, 1, ClientWidth - 1, ClientHeight - 1);

  if FShowClearButton and (not IsDateEmpty) and Enabled and (not ReadOnly) then
  begin
    ClearSz := 15;
    MidY := ClientHeight div 2;
    AClearR := Classes.Rect(ACalR.Left - 3 - ClearSz, MidY - (ClearSz div 2),
      ACalR.Left - 3, MidY - (ClearSz div 2) + ClearSz);
  end
  else
    FillChar(AClearR, SizeOf(AClearR), 0);
end;

procedure TWebIBDate.UpdateEditTextRect;
var
  R: TRect;
  ResW, LeftPad, TopPad: Integer;
begin
  if not HandleAllocated then Exit;
  ResW := GetActionReserveWidth;
  if HasWebPanelParent then
  begin
    LeftPad := 2;
    TopPad := Max(1, (ClientHeight - 15) div 2);
  end
  else
  begin
    LeftPad := 8;
    TopPad := Max(2, (ClientHeight - 15) div 2);
  end;
  R := Classes.Rect(LeftPad, TopPad, Max(LeftPad + 20, ClientWidth - ResW), ClientHeight - 1);
  SendMessage(Handle, EM_SETRECTNP, 0, Longint(@R));
  SendMessage(Handle, EM_SETMARGINS, EC_LEFTMARGIN or EC_RIGHTMARGIN, MakeLParam(LeftPad, ResW));
  FReservedW := ResW;
end;

procedure TWebIBDate.Change;
var
  CurEmpty: Boolean;
begin
  inherited Change;
  CurEmpty := IsDateEmpty;
  if CurEmpty <> FPrevEmpty then
  begin
    FPrevEmpty := CurEmpty;
    UpdateEditTextRect;
    Invalidate;
  end;
end;

procedure TWebIBDate.ApplyPickedDate(ADate: TDateTime);
begin
  if Assigned(Field) then
  begin
    if DataLink.Edit then
    begin
      Field.AsDateTime := Trunc(ADate);
      Modified := True;
    end;
  end
  else
  begin
    Value := Trunc(ADate);
    Modified := True;
  end;
  if CanFocus and (not Focused) then SetFocus;
  UpdateEditTextRect;
  Invalidate;
end;

procedure TWebIBDate.ClearDateValue;
begin
  if ReadOnly or (not Enabled) then Exit;
  if Assigned(Field) then
  begin
    if DataLink.Edit then
    begin
      Field.Clear;
      Modified := True;
    end;
  end
  else
  begin
    Text := '';
    Modified := True;
  end;
  if CanFocus and (not Focused) then SetFocus;
  UpdateEditTextRect;
  Invalidate;
end;

procedure TWebIBDate.CloseCalendarPopup;
begin
  if FPopup <> nil then
    FPopup.ClosePopup;
  FPopupOpen := False;
  Invalidate;
end;

procedure TWebIBDate.TogglePopup;
var
  InitD: TDateTime;
  HasD: Boolean;
  CurText: string;
begin
  if ReadOnly or (not Enabled) then Exit;

  if FPopup = nil then
  begin
    FPopup := TWebDatePopup.Create(Self);
    FPopup.FOwnerDate := Self;
  end;

  if FPopupOpen and FPopup.Visible then
  begin
    CloseCalendarPopup;
    Exit;
  end;

  HasD := not IsDateEmpty;
  InitD := SysUtils.Date;
  if HasD then
  begin
    CurText := Trim(Text);
    try
      InitD := StrToDate(CurText);
    except
      HasD := False;
      InitD := SysUtils.Date;
    end;
  end;

  if CanFocus and (not Focused) then
    SetFocus;
  FPopupOpen := True;
  FPopup.ShowAtControl(Self, InitD, HasD);
  Invalidate;
end;

procedure TWebIBDate.DoEditButtonClick;
begin
  TogglePopup;
end;

procedure TWebIBDate.WMSize(var Message: TWMSize);
begin
  inherited;
  FReservedW := -1;
  UpdateEditTextRect;
end;

procedure TWebIBDate.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
  Invalidate;
end;

procedure TWebIBDate.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
  Invalidate;
end;

procedure TWebIBDate.WMKeyDown(var Message: TWMKeyDown);
begin
  if (Message.CharCode = VK_ESCAPE) and FPopupOpen then
  begin
    CloseCalendarPopup;
    Message.Result := 0;
    Exit;
  end;
  if (Message.CharCode = VK_F4) or
     ((Message.CharCode = VK_DOWN) and ((GetKeyState(VK_MENU) and $8000) <> 0)) then
  begin
    TogglePopup;
    Message.Result := 0;
    Exit;
  end;
  inherited;
end;

procedure TWebIBDate.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  ClearR, CalR: TRect;
  NewHover: Integer;
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  GetButtonRects(ClearR, CalR);
  P := Point(X, Y);
  NewHover := 0;
  if (ClearR.Right > ClearR.Left) and SafeScreenPtInRect(ClearR, P) then
    NewHover := 2
  else if SafeScreenPtInRect(CalR, P) then
    NewHover := 1;

  if NewHover <> FHoverBtn then
  begin
    FHoverBtn := NewHover;
    Invalidate;
  end;
end;

procedure TWebIBDate.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHoverBtn <> 0 then
  begin
    FHoverBtn := 0;
    Invalidate;
  end;
end;

procedure TWebIBDate.WMSetCursor(var Message: TWMSetCursor);
var
  P: TPoint;
  ClearR, CalR: TRect;
begin
  if (Message.HitTest = HTCLIENT) and HandleAllocated then
  begin
    GetCursorPos(P);
    P := ScreenToClient(P);
    GetButtonRects(ClearR, CalR);
    if ((ClearR.Right > ClearR.Left) and SafeScreenPtInRect(ClearR, P)) or
       SafeScreenPtInRect(CalR, P) then
    begin
      Windows.SetCursor(LoadCursor(0, IDC_HAND));
      Message.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TWebIBDate.WMLButtonDown(var Message: TWMLButtonDown);
var
  ClearR, CalR: TRect;
  P: TPoint;
begin
  GetButtonRects(ClearR, CalR);
  P := Point(Message.XPos, Message.YPos);
  if (ClearR.Right > ClearR.Left) and SafeScreenPtInRect(ClearR, P) then
  begin
    ClearDateValue;
    Message.Result := 0;
    Exit;
  end;
  if SafeScreenPtInRect(CalR, P) then
  begin
    TogglePopup;
    Message.Result := 0;
    Exit;
  end;
  inherited;
end;

procedure TWebIBDate.WMLButtonUp(var Message: TWMLButtonUp);
var
  ClearR, CalR: TRect;
  P: TPoint;
begin
  GetButtonRects(ClearR, CalR);
  P := Point(Message.XPos, Message.YPos);
  if ((ClearR.Right > ClearR.Left) and SafeScreenPtInRect(ClearR, P)) or
     SafeScreenPtInRect(CalR, P) then
  begin
    Message.Result := 0;
    Exit;
  end;
  inherited;
end;

procedure TWebIBDate.WndProc(var Message: TMessage);
begin
  if (Message.Msg = WM_SETTEXT) or (Message.Msg = WM_PASTE) or (Message.Msg = WM_CLEAR) then
  begin
    inherited WndProc(Message);
    UpdateEditTextRect;
    Invalidate;
    Exit;
  end;
  inherited WndProc(Message);
end;

procedure TWebIBDate.PaintStandaloneBorder(DC: HDC);
var
  C: TCanvas;
  R: TRect;
  BdrC: TColor;
begin
  if HasWebPanelParent then Exit;
  C := TCanvas.Create;
  try
    C.Handle := DC;
    R := Classes.Rect(0, 0, ClientWidth, ClientHeight);
    if Focused or FPopupOpen then BdrC := RGB(37, 99, 235) else BdrC := RGB(203, 213, 225);
    DrawSmoothRoundRectGdip(C, R, 6, clNone, BdrC, 1);
  finally
    C.Handle := 0;
    C.Free;
  end;
end;

procedure TWebIBDate.PaintRightOverlay(ATargetDC: HDC = 0);
var
  DC: HDC;
  C: TCanvas;
  ClearR, CalR, EraseR, PlaceholderR, IconR: TRect;
  CalFill, CalBdr, IconC, ClrBg, ClrBdr, ClrFg: TColor;
  MidX, MidY, LeftPad, ResW: Integer;
begin
  if not HandleAllocated then Exit;
  ResW := GetActionReserveWidth;
  if ResW <> FReservedW then
    UpdateEditTextRect;

  GetButtonRects(ClearR, CalR);
  if ATargetDC <> 0 then
    DC := ATargetDC
  else
    DC := GetDC(Handle);
  if DC = 0 then Exit;
  C := TCanvas.Create;
  try
    C.Handle := DC;
    C.Font := Font;

    { Placeholder "dd/mm/aaaa" quando vazio e sem foco (oculta os "/" da mascara) }
    if IsDateEmpty and (not Focused) and (FPlaceholder <> '') then
    begin
      if HasWebPanelParent then LeftPad := 2 else LeftPad := 8;
      PlaceholderR := Classes.Rect(LeftPad, 1, Max(LeftPad + 10, ClientWidth - ResW), ClientHeight - 1);
      C.Brush.Style := bsSolid;
      C.Brush.Color := Color;
      C.FillRect(PlaceholderR);
      C.Brush.Style := bsClear;
      C.Font.Color := RGB(148, 163, 184);
      DrawText(C.Handle, PChar(FPlaceholder), Length(FPlaceholder), PlaceholderR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;

    { Fundo limpo na zona dos botoes a direita }
    EraseR := Classes.Rect(Max(0, ClientWidth - ResW), 1, ClientWidth - 1, ClientHeight - 1);
    C.Brush.Style := bsSolid;
    C.Brush.Color := Color;
    C.FillRect(EraseR);

    { Botao Clear "x" mini pill quando preenchido }
    if ClearR.Right > ClearR.Left then
    begin
      if FHoverBtn = 2 then
      begin
        ClrBg := RGB(254, 226, 226);
        ClrBdr := RGB(252, 165, 165);
        ClrFg := RGB(220, 38, 38);
      end
      else
      begin
        ClrBg := RGB(241, 245, 249);
        ClrBdr := RGB(226, 232, 240);
        ClrFg := RGB(100, 116, 139);
      end;
      DrawCircleGdip(C, (ClearR.Left + ClearR.Right) * 0.5, (ClearR.Top + ClearR.Bottom) * 0.5,
        (ClearR.Right - ClearR.Left) * 0.5, ClrBg, ClrBdr, 1.0);
      MidX := (ClearR.Left + ClearR.Right) div 2;
      MidY := (ClearR.Top + ClearR.Bottom) div 2;
      C.Pen.Style := psSolid;
      C.Pen.Width := 1;
      C.Pen.Color := ClrFg;
      C.MoveTo(MidX - 2, MidY - 2);
      C.LineTo(MidX + 3, MidY + 3);
      C.MoveTo(MidX + 2, MidY - 2);
      C.LineTo(MidX - 3, MidY + 3);
    end;

    { Badge Calendario Estilo 2A: #EFF6FF + #BFDBFE + icone wikCalendar #2563EB }
    if not Enabled then
    begin
      CalFill := RGB(248, 250, 252);
      CalBdr := RGB(226, 232, 240);
      IconC := RGB(148, 163, 184);
    end
    else if FPopupOpen then
    begin
      CalFill := RGB(37, 99, 235);
      CalBdr := RGB(29, 78, 216);
      IconC := clWhite;
    end
    else if FHoverBtn = 1 then
    begin
      CalFill := RGB(219, 234, 254); { #DBEAFE }
      CalBdr := RGB(147, 197, 253);  { #93C5FD }
      IconC := RGB(29, 78, 216);
    end
    else
    begin
      CalFill := RGB(239, 246, 255); { #EFF6FF }
      CalBdr := RGB(191, 219, 254);  { #BFDBFE }
      IconC := RGB(37, 99, 235);     { #2563EB }
    end;

    DrawSmoothRoundRectGdip(C, CalR, 5, CalFill, CalBdr, 1);
    MidX := (CalR.Left + CalR.Right) div 2;
    MidY := (CalR.Top + CalR.Bottom) div 2;
    IconR := Classes.Rect(MidX - 7, MidY - 7, MidX + 7, MidY + 7);
    DrawWebIcon(C, IconR, wikCalendar, IconC, FPopupOpen, wisDuotone);

    PaintStandaloneBorder(DC);
  finally
    C.Handle := 0;
    C.Free;
    if ATargetDC = 0 then
      ReleaseDC(Handle, DC);
  end;
end;

procedure TWebIBDate.WMPaint(var Message: TWMPaint);
var
  Saved: Integer;
begin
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
  PaintRightOverlay(Message.DC);
end;

procedure TWebIBDate.RenderPreview(ACanvas: TCanvas; const ARect: TRect; AIsFocused: Boolean = False);
var
  OutR, CalR, ClearR, TextR, IconR: TRect;
  ValText: string;
  EmptyNow: Boolean;
  MidX, MidY: Integer;
begin
  if ACanvas = nil then Exit;
  OutR := ARect;
  if AIsFocused then
  begin
    DrawSmoothRoundRectGdip(ACanvas, Classes.Rect(OutR.Left - 2, OutR.Top - 2, OutR.Right + 2, OutR.Bottom + 2),
      8, clNone, RGB(191, 219, 254), 2);
    DrawSmoothRoundRectGdip(ACanvas, OutR, 6, clWhite, RGB(37, 99, 235), 1);
  end
  else
    DrawSmoothRoundRectGdip(ACanvas, OutR, 6, clWhite, RGB(203, 213, 225), 1);

  EmptyNow := IsDateEmpty;
  CalR := Classes.Rect(OutR.Right - 27, OutR.Top + 4, OutR.Right - 4, OutR.Bottom - 4);
  if EmptyNow then
    ClearR := Classes.Rect(0, 0, 0, 0)
  else
    ClearR := Classes.Rect(CalR.Left - 18, (OutR.Top + OutR.Bottom - 15) div 2,
      CalR.Left - 3, (OutR.Top + OutR.Bottom + 15) div 2);

  if ClearR.Right > ClearR.Left then
  begin
    DrawCircleGdip(ACanvas, (ClearR.Left + ClearR.Right) * 0.5, (ClearR.Top + ClearR.Bottom) * 0.5,
      7.5, RGB(241, 245, 249), RGB(226, 232, 240), 1.0);
    MidX := (ClearR.Left + ClearR.Right) div 2;
    MidY := (ClearR.Top + ClearR.Bottom) div 2;
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Width := 1;
    ACanvas.Pen.Color := RGB(100, 116, 139);
    ACanvas.MoveTo(MidX - 2, MidY - 2);
    ACanvas.LineTo(MidX + 3, MidY + 3);
    ACanvas.MoveTo(MidX + 2, MidY - 2);
    ACanvas.LineTo(MidX - 3, MidY + 3);
  end;

  DrawSmoothRoundRectGdip(ACanvas, CalR, 5, RGB(239, 246, 255), RGB(191, 219, 254), 1);
  MidX := (CalR.Left + CalR.Right) div 2;
  MidY := (CalR.Top + CalR.Bottom) div 2;
  IconR := Classes.Rect(MidX - 7, MidY - 7, MidX + 7, MidY + 7);
  DrawWebIcon(ACanvas, IconR, wikCalendar, RGB(37, 99, 235), False, wisDuotone);

  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := 9;
  ACanvas.Font.Style := [];
  if EmptyNow then
  begin
    ValText := FPlaceholder;
    ACanvas.Font.Color := RGB(148, 163, 184);
  end
  else
  begin
    ValText := Text;
    ACanvas.Font.Color := RGB(15, 23, 42);
  end;
  if ClearR.Right > ClearR.Left then
    TextR := Classes.Rect(OutR.Left + 10, OutR.Top + 1, ClearR.Left - 6, OutR.Bottom - 1)
  else
    TextR := Classes.Rect(OutR.Left + 10, OutR.Top + 1, CalR.Left - 6, OutR.Bottom - 1);
  DrawText(ACanvas.Handle, PChar(ValText), Length(ValText), TextR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebIBDate]);
end;

initialization
  Classes.RegisterClass(TWebIBDate);

end.
