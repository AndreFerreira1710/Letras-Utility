unit uWebTabBar;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ComCtrls,
  uWebButton, uWebIcons;

type
  TWebTabCloseEvent = procedure(Sender: TObject; ATabIndex: Integer) of object;
  TWebTabRectArray = array of TRect;
  TWebTabIntArray = array of Integer;

  TWebTabBar = class(TCustomControl)
  private
    FPageControl: TPageControl;
    FAllowCloseTabs: Boolean;
    FIconStyle: TWebIconStyle;
    FHotTab: Integer;
    FHotCloseBtn: Integer;
    FPopupTabIndex: Integer;
    FHiddenPages: TList;
    FDarkMode: Boolean;
    FOnTabClose: TWebTabCloseEvent;
    FOnTabChange: TNotifyEvent;
    procedure SetPageControl(const Value: TPageControl);
    procedure SetAllowCloseTabs(const Value: Boolean);
    procedure SetIconStyle(const Value: TWebIconStyle);
    procedure SetDarkMode(const Value: Boolean);
    function GetTabCleanCaption(APage: TTabSheet): string;
    function GetTabAccentColor(const ACaption: string; AIndex: Integer): TColor;
    procedure CalcTabRects(out AIndices: TWebTabIntArray; out ARects, ACloseRects: TWebTabRectArray);
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SyncTabs;
    procedure ActivateTab(AIndex: Integer);
    procedure SetTabHidden(APage: TTabSheet; AHidden: Boolean);
    function IsTabHidden(APage: TTabSheet): Boolean;
    function TabAtPoint(X, Y: Integer): Integer;
    property PopupTabIndex: Integer read FPopupTabIndex;
  published
    property Align default alTop;
    property AllowCloseTabs: Boolean read FAllowCloseTabs write SetAllowCloseTabs default True;
    property Anchors;
    property DarkMode: Boolean read FDarkMode write SetDarkMode default False;
    property Enabled;
    property Font;
    property IconStyle: TWebIconStyle read FIconStyle write SetIconStyle default wisAuto;
    property PageControl: TPageControl read FPageControl write SetPageControl;
    property PopupMenu;
    property ShowHint;
    property Visible;
    property OnTabClose: TWebTabCloseEvent read FOnTabClose write FOnTabClose;
    property OnTabChange: TNotifyEvent read FOnTabChange write FOnTabChange;
  end;

procedure Register;

implementation

constructor TWebTabBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csClickEvents, csDoubleClicks, csCaptureMouse, csOpaque];
  DoubleBuffered := True;
  Height := 42;
  Align := alTop;
  Cursor := crHandPoint;
  FAllowCloseTabs := True;
  FIconStyle := wisAuto;
  FDarkMode := False;
  FHotTab := -1;
  FHotCloseBtn := -1;
  FPopupTabIndex := -1;
  FHiddenPages := TList.Create;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

destructor TWebTabBar.Destroy;
begin
  FHiddenPages.Free;
  FHiddenPages := nil;
  inherited Destroy;
end;

procedure TWebTabBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TWebTabBar.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FPageControl then
    begin
      FPageControl := nil;
      Invalidate;
    end
    else if (FHiddenPages <> nil) and (AComponent is TTabSheet) then
      FHiddenPages.Remove(AComponent);
  end;
end;

procedure TWebTabBar.Loaded;
begin
  inherited Loaded;
  Font.Name := ObterNomeFonte;
  if FPageControl <> nil then
  begin
    SyncTabs;
    if not (csDesigning in ComponentState) then
    begin
      if FPageControl.ActivePage <> nil then
        ActivateTab(FPageControl.ActivePage.PageIndex)
      else if FPageControl.PageCount > 0 then
        ActivateTab(0);
    end;
  end;
end;

procedure TWebTabBar.SetPageControl(const Value: TPageControl);
begin
  if FPageControl <> Value then
  begin
    FPageControl := Value;
    if Value <> nil then
      Value.FreeNotification(Self);
    SyncTabs;
  end;
end;

procedure TWebTabBar.SetAllowCloseTabs(const Value: Boolean);
begin
  if FAllowCloseTabs <> Value then
  begin
    FAllowCloseTabs := Value;
    Invalidate;
  end;
end;

procedure TWebTabBar.SetIconStyle(const Value: TWebIconStyle);
begin
  if FIconStyle <> Value then
  begin
    FIconStyle := Value;
    Invalidate;
  end;
end;

procedure TWebTabBar.SetDarkMode(const Value: Boolean);
begin
  if FDarkMode <> Value then
  begin
    FDarkMode := Value;
    Invalidate;
  end;
end;

function TWebTabBar.GetTabCleanCaption(APage: TTabSheet): string;
var
  P: Integer;
begin
  if APage = nil then
  begin
    Result := '';
    Exit;
  end;
  Result := Trim(APage.Caption);
  P := Pos('[x]', LowerCase(Result));
  if P > 0 then
    Result := Trim(Copy(Result, 1, P - 1));
end;

function TWebTabBar.GetTabAccentColor(const ACaption: string; AIndex: Integer): TColor;
begin
  Result := ResolveTabAccentColor(ACaption, AIndex);
end;

procedure TWebTabBar.SetTabHidden(APage: TTabSheet; AHidden: Boolean);
begin
  if (APage = nil) or (FHiddenPages = nil) then Exit;
  if AHidden then
  begin
    if FHiddenPages.IndexOf(APage) < 0 then
    begin
      FHiddenPages.Add(APage);
      APage.FreeNotification(Self);
    end;
    if not (csDesigning in ComponentState) and APage.TabVisible then
      APage.TabVisible := False;
  end
  else
    FHiddenPages.Remove(APage);

  if (FPageControl <> nil) and (FPageControl.ActivePage = APage) and AHidden then
  begin
    SyncTabs;
  end
  else
    Invalidate;
end;

function TWebTabBar.IsTabHidden(APage: TTabSheet): Boolean;
begin
  Result := (APage = nil) or ((FHiddenPages <> nil) and (FHiddenPages.IndexOf(APage) >= 0));
end;

function TWebTabBar.TabAtPoint(X, Y: Integer): Integer;
var
  TabIndices: TWebTabIntArray;
  TabRects, CloseRects: TWebTabRectArray;
  V: Integer;
  Pt: TPoint;
begin
  Result := -1;
  if FPageControl = nil then Exit;
  CalcTabRects(TabIndices, TabRects, CloseRects);
  Pt := Point(X, Y);
  for V := 0 to Length(TabIndices) - 1 do
  begin
    if PtInRect(TabRects[V], Pt) then
    begin
      Result := TabIndices[V];
      Exit;
    end;
  end;
end;

procedure TWebTabBar.SyncTabs;
var
  I: Integer;
begin
  if (FPageControl <> nil) and (not (csDesigning in ComponentState)) then
  begin
    { Esconde as abas nativas estilo Windows 95 do TPageControl em tempo de execucao }
    for I := 0 to FPageControl.PageCount - 1 do
    begin
      if FPageControl.Pages[I].TabVisible then
        FPageControl.Pages[I].TabVisible := False;
    end;
    if ((FPageControl.ActivePage = nil) or IsTabHidden(FPageControl.ActivePage)) and
       (FPageControl.PageCount > 0) then
    begin
      for I := 0 to FPageControl.PageCount - 1 do
      begin
        if not IsTabHidden(FPageControl.Pages[I]) then
        begin
          FPageControl.ActivePage := FPageControl.Pages[I];
          Break;
        end;
      end;
    end;
  end;
  Invalidate;
end;

procedure TWebTabBar.ActivateTab(AIndex: Integer);
var
  I: Integer;
begin
  if (FPageControl = nil) or (AIndex < 0) or (AIndex >= FPageControl.PageCount) then
    Exit;
  if IsTabHidden(FPageControl.Pages[AIndex]) then
    Exit;

  if not (csDesigning in ComponentState) then
  begin
    for I := 0 to FPageControl.PageCount - 1 do
      if FPageControl.Pages[I].TabVisible then
        FPageControl.Pages[I].TabVisible := False;
  end;

  FPageControl.ActivePage := FPageControl.Pages[AIndex];
  if FPageControl.ActivePage <> nil then
  begin
    FPageControl.ActivePage.Visible := True;
    FPageControl.ActivePage.BringToFront;
  end;

  if Assigned(FPageControl.OnChange) then
    FPageControl.OnChange(FPageControl);
  if Assigned(FOnTabChange) then
    FOnTabChange(Self);

  Invalidate;
end;

procedure TWebTabBar.CalcTabRects(out AIndices: TWebTabIntArray; out ARects, ACloseRects: TWebTabRectArray);
var
  I, V, X, W, TextW, VisCount, TotalW, AvailW: Integer;
  Widths: array of Integer;
  Cap: string;
  HasClose: Boolean;
begin
  SetLength(AIndices, 0);
  SetLength(ARects, 0);
  SetLength(ACloseRects, 0);
  if FPageControl = nil then Exit;

  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 9;
  Canvas.Font.Style := [fsBold];

  VisCount := 0;
  for I := 0 to FPageControl.PageCount - 1 do
    if not IsTabHidden(FPageControl.Pages[I]) then
      Inc(VisCount);

  if VisCount = 0 then Exit;

  SetLength(AIndices, VisCount);
  SetLength(ARects, VisCount);
  SetLength(ACloseRects, VisCount);
  SetLength(Widths, VisCount);

  V := 0;
  TotalW := 0;
  for I := 0 to FPageControl.PageCount - 1 do
  begin
    if IsTabHidden(FPageControl.Pages[I]) then
      Continue;
    AIndices[V] := I;
    Cap := GetTabCleanCaption(FPageControl.Pages[I]);
    TextW := Canvas.TextWidth(Cap);
    HasClose := FAllowCloseTabs and (I > 0);
    if FIconStyle = wisNone then
    begin
      if HasClose then
        W := TextW + 62
      else
        W := TextW + 40;
      if W < 120 then W := 120;
      if W > 240 then W := 240;
    end
    else
    begin
      if HasClose then
        W := TextW + 68
      else
        W := TextW + 46;
      if W < 126 then W := 126;
      if W > 260 then W := 260;
    end;
    Widths[V] := W;
    Inc(TotalW, W + 6);
    Inc(V);
  end;

  AvailW := ClientWidth - 20;
  if (AvailW > 200) and (TotalW > AvailW) and (TotalW > 0) then
  begin
    for V := 0 to VisCount - 1 do
    begin
      Widths[V] := (Widths[V] * AvailW) div TotalW;
      if Widths[V] < 85 then Widths[V] := 85;
    end;
  end;

  X := 12;
  for V := 0 to VisCount - 1 do
  begin
    W := Widths[V];
    I := AIndices[V];
    HasClose := FAllowCloseTabs and (I > 0);
    ARects[V] := Rect(X, 6, X + W, Height);
    if HasClose then
      ACloseRects[V] := Rect(X + W - 26, 15, X + W - 8, 33)
    else
      ACloseRects[V] := Rect(0, 0, 0, 0);

    Inc(X, W + 6);
  end;
end;

procedure TWebTabBar.Paint;
var
  R, TabR, CloseR, TextR, DotR: TRect;
  TabIndices: TWebTabIntArray;
  TabRects, CloseRects: TWebTabRectArray;
  V, I: Integer;
  IsActive, IsHot, IsCloseHot, HasClose: Boolean;
  Cap, FontName: string;
  BarBg, BarLineCol, ActiveBg, TabBg, TabBorder, TextCol, AccentCol, IconCol: TColor;
begin
  R := ClientRect;
  FontName := ObterNomeFonte;

  if FDarkMode then
  begin
    BarBg := RGB(30, 41, 59);       { #1E293B Slate 800 }
    BarLineCol := RGB(203, 213, 225);{ #CBD5E1 Slate 300 }
    ActiveBg := RGB(228, 234, 242); { #E4EAF2 Canvas Estilo A }
  end
  else
  begin
    BarBg := RGB(241, 245, 249);    { #F1F5F9 Slate 100 }
    BarLineCol := RGB(226, 232, 240);{ #E2E8F0 Slate 200 }
    ActiveBg := clWhite;
  end;

  { Fundo da barra de abas }
  Canvas.Brush.Color := BarBg;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(R);

  { Linha divisoria inferior sem relevo 3D }
  Canvas.Pen.Color := BarLineCol;
  Canvas.Pen.Width := 1;
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);

  if (FPageControl = nil) or (FPageControl.PageCount = 0) then
  begin
    if csDesigning in ComponentState then
    begin
      Canvas.Font.Name := FontName;
      Canvas.Font.Size := 8;
      if FDarkMode then
        Canvas.Font.Color := RGB(148, 163, 184)
      else
        Canvas.Font.Color := RGB(100, 116, 139);
      Canvas.Brush.Style := bsClear;
      TextR := Rect(14, 0, R.Right - 14, R.Bottom);
      DrawText(Canvas.Handle, 'TWebTabBar (vincule a propriedade PageControl)', -1,
        TextR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;
    Exit;
  end;

  CalcTabRects(TabIndices, TabRects, CloseRects);

  for V := 0 to Length(TabIndices) - 1 do
  begin
    I := TabIndices[V];
    TabR := TabRects[V];
    CloseR := CloseRects[V];
    IsActive := (FPageControl.ActivePage = FPageControl.Pages[I]);
    IsHot := (FHotTab = I);
    IsCloseHot := (FHotCloseBtn = I);
    HasClose := FAllowCloseTabs and (I > 0);
    Cap := GetTabCleanCaption(FPageControl.Pages[I]);
    AccentCol := GetTabAccentColor(Cap, I);

    if FDarkMode then
    begin
      if IsActive then
      begin
        TabBg := ActiveBg;
        TabBorder := RGB(203, 213, 225);
        TextCol := RGB(15, 23, 42);
      end
      else if IsHot then
      begin
        TabBg := RGB(51, 65, 85);       { #334155 }
        TabBorder := RGB(71, 85, 105);
        TextCol := clWhite;
      end
      else
      begin
        TabBg := RGB(39, 53, 73);       { #273549 }
        TabBorder := RGB(51, 65, 85);
        TextCol := RGB(203, 213, 225);  { #CBD5E1 }
      end;
    end
    else
    begin
      if IsActive then
      begin
        TabBg := clWhite;
        TabBorder := RGB(226, 232, 240);
        TextCol := RGB(37, 99, 235); { #2563EB Royal Blue }
      end
      else if IsHot then
      begin
        TabBg := RGB(226, 232, 240); { #E2E8F0 Hover }
        TabBorder := RGB(203, 213, 225);
        TextCol := RGB(15, 23, 42);
      end
      else
      begin
        TabBg := RGB(248, 250, 252); { #F8FAFC }
        TabBorder := RGB(226, 232, 240);
        TextCol := RGB(71, 85, 105); { #475569 }
      end;
    end;

    { Desenha corpo arredondado da aba (estendendo abaixo para cortar o canto inferior) }
    DrawSmoothRoundRect(Canvas, Rect(TabR.Left, TabR.Top, TabR.Right, TabR.Bottom + 8),
      8, TabBg, TabBorder, 1);

    if IsActive then
    begin
      { Na aba ativa, apaga a linha inferior para conectar com o conteudo abaixo }
      Canvas.Brush.Color := ActiveBg;
      Canvas.Brush.Style := bsSolid;
      Canvas.FillRect(Rect(TabR.Left + 1, R.Bottom - 2, TabR.Right - 1, R.Bottom));

      { Barra superior de 3px na aba ativa }
      if FDarkMode then
        DrawSmoothRoundRect(Canvas, Rect(TabR.Left + 2, TabR.Top, TabR.Right - 2, TabR.Top + 4),
          2, RGB(59, 130, 246), clNone, 0)
      else
        DrawSmoothRoundRect(Canvas, Rect(TabR.Left + 2, TabR.Top, TabR.Right - 2, TabR.Top + 4),
          2, RGB(37, 99, 235), clNone, 0);
    end
    else
    begin
      { Restaura a linha divisoria inferior nas abas inativas }
      Canvas.Pen.Color := BarLineCol;
      Canvas.MoveTo(TabR.Left, R.Bottom - 1);
      Canvas.LineTo(TabR.Right, R.Bottom - 1);
    end;

    { Figura Duotone Suave (Estilo B) a esquerda da aba }
    IconCol := AccentCol;
    if FDarkMode and (not IsActive) then
    begin
      if (GetRValue(ColorToRGB(IconCol)) * 299 +
          GetGValue(ColorToRGB(IconCol)) * 587 +
          GetBValue(ColorToRGB(IconCol)) * 114) < 130000 then
        IconCol := RGB(147, 197, 253);
    end;

    if FIconStyle = wisNone then
    begin
      DotR := Rect(TabR.Left + 12, TabR.Top + 14, TabR.Left + 20, TabR.Top + 22);
      DrawSmoothRoundRect(Canvas, DotR, 4, IconCol, clNone, 0);
    end
    else
    begin
      DotR := Rect(TabR.Left + 10,
        TabR.Top + ((TabR.Bottom - TabR.Top - 16) div 2),
        TabR.Left + 26,
        TabR.Top + ((TabR.Bottom - TabR.Top - 16) div 2) + 16);
      DrawWebIcon(Canvas, DotR, ResolveTabIconKind(Cap, I), IconCol, False, FIconStyle);
    end;

    { Titulo da aba }
    Canvas.Font.Name := FontName;
    Canvas.Font.Size := 9;
    if IsActive then
      Canvas.Font.Style := [fsBold]
    else
      Canvas.Font.Style := [];
    Canvas.Font.Color := TextCol;
    Canvas.Brush.Style := bsClear;

    if FIconStyle = wisNone then
    begin
      if HasClose then
        TextR := Rect(TabR.Left + 26, TabR.Top + 2, CloseR.Left - 4, TabR.Bottom)
      else
        TextR := Rect(TabR.Left + 26, TabR.Top + 2, TabR.Right - 10, TabR.Bottom);
    end
    else
    begin
      if HasClose then
        TextR := Rect(TabR.Left + 31, TabR.Top + 2, CloseR.Left - 4, TabR.Bottom)
      else
        TextR := Rect(TabR.Left + 31, TabR.Top + 2, TabR.Right - 10, TabR.Bottom);
    end;

    DrawText(Canvas.Handle, PChar(Cap), Length(Cap), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

    { Botao [X] moderno nas abas fechaveis }
    if HasClose then
    begin
      if IsCloseHot then
      begin
        DrawSmoothRoundRect(Canvas, CloseR, 5, RGB(239, 68, 68), clNone, 0); { #EF4444 Red }
        Canvas.Pen.Color := clWhite;
      end
      else
      begin
        if IsActive then
        begin
          if FDarkMode then
            DrawSmoothRoundRect(Canvas, CloseR, 5, RGB(203, 213, 225), clNone, 0)
          else
            DrawSmoothRoundRect(Canvas, CloseR, 5, RGB(241, 245, 249), clNone, 0);
        end;
        if FDarkMode and (not IsActive) then
          Canvas.Pen.Color := RGB(203, 213, 225)
        else
          Canvas.Pen.Color := RGB(100, 116, 139); { #64748B }
      end;

      { Desenha o icone X nitido }
      Canvas.Pen.Width := 2;
      Canvas.MoveTo(CloseR.Left + 5, CloseR.Top + 5);
      Canvas.LineTo(CloseR.Right - 5, CloseR.Bottom - 5);
      Canvas.MoveTo(CloseR.Right - 5, CloseR.Top + 5);
      Canvas.LineTo(CloseR.Left + 5, CloseR.Bottom - 5);
      Canvas.Pen.Width := 1;
    end;
  end;
end;

procedure TWebTabBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  TabIndices: TWebTabIntArray;
  TabRects, CloseRects: TWebTabRectArray;
  V, I, NewHotTab, NewHotClose: Integer;
  Pt: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  if FPageControl = nil then Exit;

  CalcTabRects(TabIndices, TabRects, CloseRects);

  Pt := Point(X, Y);
  NewHotTab := -1;
  NewHotClose := -1;

  for V := 0 to Length(TabIndices) - 1 do
  begin
    if PtInRect(TabRects[V], Pt) then
    begin
      I := TabIndices[V];
      NewHotTab := I;
      if FAllowCloseTabs and (I > 0) and PtInRect(CloseRects[V], Pt) then
        NewHotClose := I;
      Break;
    end;
  end;

  if (NewHotTab <> FHotTab) or (NewHotClose <> FHotCloseBtn) then
  begin
    FHotTab := NewHotTab;
    FHotCloseBtn := NewHotClose;
    Invalidate;
  end;
end;

procedure TWebTabBar.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if (FHotTab <> -1) or (FHotCloseBtn <> -1) then
  begin
    FHotTab := -1;
    FHotCloseBtn := -1;
    Invalidate;
  end;
end;

procedure TWebTabBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  TabIndices: TWebTabIntArray;
  TabRects, CloseRects: TWebTabRectArray;
  V, I: Integer;
  Pt: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if FPageControl = nil then Exit;

  FPopupTabIndex := -1;
  CalcTabRects(TabIndices, TabRects, CloseRects);
  Pt := Point(X, Y);

  for V := 0 to Length(TabIndices) - 1 do
  begin
    if PtInRect(TabRects[V], Pt) then
    begin
      I := TabIndices[V];
      FPopupTabIndex := I;

      { Clique no botao X ou clique com botao do meio fecha a aba (duplo clique nao fecha por acidente) }
      if FAllowCloseTabs and (I > 0) and
         ((Button = mbMiddle) or
          ((Button = mbLeft) and PtInRect(CloseRects[V], Pt))) then
      begin
        if Assigned(FOnTabClose) then
          FOnTabClose(Self, I);
        Exit;
      end;

      if Button = mbLeft then
      begin
        ActivateTab(I);
        Exit;
      end;
      Exit;
    end;
  end;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebTabBar]);
end;

initialization
  if Classes.GetClass('TWebTabBar') = nil then
    Classes.RegisterClass(TWebTabBar);

end.
