unit uWebPanel;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls, StdCtrls,
  uWebButton, uWebIcons;

type
  TWebPanelRole = (
    wprAuto,
    wprPlain,
    wprHeader,
    wprTopHeader,
    wprToolbar,
    wprFilterBar,
    wprCard,
    wprDedicatoriaCard,
    wprAccentLeft,
    wprStatusFooter,
    wprStatusBar,
    wprSidePanel,
    wprBottomPanel,
    wprDarkPreview,
    wprSurface,
    wprBackground,
    wprHeroDark,
    wprSubHeader,
    wprStatusPill,
    wprColorSwatch,
    wprHudDark,
    wprCockpitHeader,
    wprCockpitFooter,
    wprCockpitCanvas,
    wprKpiCard
  );

  TWebCardBadge = (
    wcbAuto,
    wcbNone,
    wcbBlue,
    wcbAmber,
    wcbIndigo,
    wcbEmerald,
    wcbSlate,
    wcbHinos,
    wcbBiblia,
    wcbMaterias,
    wcbDestaques,
    wcbConfig
  );

  TWebPanel = class(ExtCtrls.TPanel)
  private
    FPanelRole: TWebPanelRole;
    FCardBadge: TWebCardBadge;
    FCornerRadius: Integer;
    FAccentColor: TColor;
    FHot: Boolean;
    procedure SetPanelRole(const Value: TWebPanelRole);
    procedure SetCardBadge(const Value: TWebCardBadge);
    procedure SetCornerRadius(const Value: Integer);
    procedure SetAccentColor(const Value: TColor);
    function ResolveRole: TWebPanelRole;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMColorChanged(var Message: TMessage); message CM_COLORCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure SetParent(AParent: TWinControl); override;
    procedure Loaded; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    function SurfaceColor: TColor;
    procedure PaintChildBackground(AChild: TControl; ACanvas: TCanvas; const ARect: TRect);
  published
    property AccentColor: TColor read FAccentColor write SetAccentColor default clNone;
    property PanelRole: TWebPanelRole read FPanelRole write SetPanelRole default wprAuto;
    property CardBadge: TWebCardBadge read FCardBadge write SetCardBadge default wcbAuto;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 12;
    property BevelInner default bvNone;
    property BevelOuter default bvNone;
    property BorderStyle default bsNone;
  end;

procedure Register;

implementation

type
  TControlColorAccess = class(TControl)
  public
    property Color;
  end;

constructor TWebPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  DoubleBuffered := True;
  ParentBackground := False;
  BevelOuter := bvNone;
  BevelInner := bvNone;
  BorderStyle := bsNone;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  FPanelRole := wprAuto;
  FCardBadge := wcbAuto;
  FCornerRadius := 12;
  FAccentColor := clNone;
end;

procedure TWebPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebPanel');
end;

procedure TWebPanel.SetParent(AParent: TWinControl);
var
  Frm: TCustomForm;
begin
  inherited SetParent(AParent);
  if AParent <> nil then
  begin
    Frm := GetParentForm(AParent);
    if (Frm <> nil) and (TForm(Frm).Color = clBtnFace) then
    begin
      TForm(Frm).Color := CLR_APP_BG;
      TForm(Frm).Font.Name := ObterNomeFonte;
      TForm(Frm).DoubleBuffered := True;
    end;
  end;
end;

procedure TWebPanel.SetPanelRole(const Value: TWebPanelRole);
begin
  if FPanelRole <> Value then
  begin
    FPanelRole := Value;
    Invalidate;
  end;
end;

procedure TWebPanel.SetCardBadge(const Value: TWebCardBadge);
begin
  if FCardBadge <> Value then
  begin
    FCardBadge := Value;
    Invalidate;
  end;
end;

procedure TWebPanel.SetCornerRadius(const Value: Integer);
begin
  if FCornerRadius <> Value then
  begin
    FCornerRadius := Value;
    Invalidate;
  end;
end;

procedure TWebPanel.SetAccentColor(const Value: TColor);
begin
  if FAccentColor <> Value then
  begin
    FAccentColor := Value;
    Invalidate;
  end;
end;

procedure TWebPanel.Loaded;
var
  I: Integer;
  C: TControl;
begin
  inherited Loaded;
  BevelOuter := bvNone;
  BevelInner := bvNone;
  BorderStyle := bsNone;
  Font.Name := ObterNomeFonte;
  DoubleBuffered := True;

  if Owner is TCustomForm then
  begin
    TForm(Owner).DoubleBuffered := True;
    if TForm(Owner).Color = clBtnFace then
      TForm(Owner).Color := CLR_APP_BG;
  end;

  { Ajusta labels de icone nos cards do Dashboard para ficarem centralizados no badge }
  for I := 0 to ControlCount - 1 do
  begin
    C := Controls[I];
    if (C is TLabel) and (Pos('LBLICON', UpperCase(C.Name)) = 1) then
    begin
      if (FCardBadge <> wcbNone) and
         ((FCardBadge <> wcbAuto) or (Pos('PNLTILE', UpperCase(Name)) = 1)) then
        TLabel(C).Visible := False
      else
      begin
        TLabel(C).AutoSize := False;
        TLabel(C).SetBounds(20, 16, 42, 42);
        TLabel(C).Alignment := taCenter;
        TLabel(C).Layout := tlCenter;
        TLabel(C).Transparent := True;
        TLabel(C).Font.Name := ObterNomeFonte;
        TLabel(C).Font.Size := 15;
        TLabel(C).Font.Style := [fsBold];
      end;
    end
    else if (C is TLabel) and (Pos('LBLTITULO', UpperCase(C.Name)) = 1) and
            (Pos('PNLTILE', UpperCase(Name)) = 1) then
    begin
      C.Left := 74;
      C.Top := 24;
    end;
  end;
end;

function TWebPanel.ResolveRole: TWebPanelRole;
var
  N: string;
begin
  if FPanelRole <> wprAuto then
  begin
    Result := FPanelRole;
    Exit;
  end;

  N := UpperCase(Name);
  if (N = 'PNLBORDADEDICATORIA') then
    Result := wprDedicatoriaCard
  else if (N = 'PNLHERO') then
    Result := wprHeroDark
  else if (Pos('PNLTILE', N) = 1) then
    Result := wprCard
  else if (N = 'PNLBOXPREVIEW') or (N = 'PNLBOXPROGRAM') or (N = 'PNLPROGRAMVIDEO') or (N = 'PNLTIMECODEBOX') then
    Result := wprDarkPreview
  else if (N = 'PNLHEADER') or (N = 'PNLTOP') then
    Result := wprHeader
  else if (N = 'PNLFILTROS') or (N = 'PNLBOTOES') or (N = 'PNLBARRABOTOES') then
    Result := wprToolbar
  else if (N = 'PNLSTATUS') or (N = 'PNLRODAPE') then
    Result := wprStatusFooter
  else if (N = 'PNLLATERAL') then
    Result := wprSidePanel
  else if (N = 'PNLBADGEWEB') then
    Result := wprStatusPill
  else if (N = 'PNLHEADERRESULTADOS') or (N = 'PNLHEADERPREVIEW') or (N = 'PNLOPCOESPREVIEW') then
    Result := wprSubHeader
  else if (Pos('PNLCOR', N) = 1) and (Pos('PREVIEW', N) > 0) then
    Result := wprColorSwatch
  else if (N = 'PNLHUD') then
    Result := wprHudDark
  else if (N = 'PNLPREVIEW') or (N = 'PNLCONTROLEVIDEO') or (N = 'PNLEDITOPERADOR') then
    Result := wprBottomPanel
  else
    Result := wprPlain;
end;

procedure TWebPanel.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  if ResolveRole in [wprCard, wprKpiCard, wprColorSwatch] then
  begin
    FHot := True;
    Invalidate;
  end;
end;

procedure TWebPanel.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHot then
  begin
    FHot := False;
    Invalidate;
  end;
end;

procedure TWebPanel.CMColorChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWebPanel.CMTextChanged(var Message: TMessage);
begin
  inherited;
  if ResolveRole in [wprStatusPill, wprStatusFooter, wprStatusBar, wprSubHeader] then
    Invalidate;
end;

function EhCorEscuraPanel(AColor: TColor): Boolean;
var
  C: Longint;
  Luma: Integer;
begin
  C := ColorToRGB(AColor);
  Luma := (GetRValue(C) * 299 + GetGValue(C) * 587 + GetBValue(C) * 114) div 1000;
  Result := Luma < 96;
end;

function TWebPanel.SurfaceColor: TColor;
var
  Role: TWebPanelRole;
  N: string;
begin
  Role := ResolveRole;
  if (not (Role in [wprHeroDark, wprDarkPreview, wprHudDark, wprCockpitHeader, wprCockpitFooter, wprCockpitCanvas])) and
     (Color <> clBtnFace) and (Color <> clWhite) and EhCorEscuraPanel(Color) then
  begin
    Result := Color;
    Exit;
  end;
  N := UpperCase(Name);
  case Role of
    wprHeroDark, wprDarkPreview, wprHudDark, wprCockpitHeader, wprCockpitFooter:
      Result := RGB(15, 23, 42);
    wprCockpitCanvas:
      Result := RGB(228, 234, 242);
    wprKpiCard:
      Result := clWhite;
    wprSubHeader:
      if (N = 'PNLOPCOESPREVIEW') then
        Result := RGB(248, 250, 252)
      else
        Result := clWhite;
    wprToolbar, wprFilterBar, wprBackground:
      Result := RGB(248, 250, 252);
    wprCard, wprDedicatoriaCard, wprAccentLeft,
    wprHeader, wprTopHeader, wprStatusFooter, wprStatusBar,
    wprSidePanel, wprBottomPanel, wprStatusPill:
      Result := clWhite;
    wprSurface:
      if (N = 'PNLCARDDEDICATORIA') or (N = 'PNLMODULOS') or ((N = 'PNLCENTRAL') and (Color = clBtnFace)) then
        Result := RGB(248, 250, 252)
      else
        Result := clWhite;
  else
    if (N = 'PNLCARDDEDICATORIA') or (N = 'PNLMODULOS') or ((N = 'PNLCENTRAL') and (Color = clBtnFace)) then
      Result := RGB(248, 250, 252)
    else
      Result := Color;
  end;
end;

procedure TWebPanel.Paint;
var
  R, BadgeR, InputR, PillR: TRect;
  Role: TWebPanelRole;
  BadgeBg, BadgeAccent, BorderCol, ShadowCol, InputBorder, ParentBg,
  PillBg, PillBorder, PillText, DotCol, RingCol: TColor;
  BadgeIcon: TWebIconKind;
  N: string;
  I, PillRadius, BadgeLeft, BadgeTop: Integer;
  C: TControl;
  IsFocusedInput, DrawBadge, IsActivePill: Boolean;
begin
  R := ClientRect;
  Role := ResolveRole;
  N := UpperCase(Name);

  case Role of
    wprCard:
      begin
        if Parent is TWebPanel then
          ParentBg := TWebPanel(Parent).SurfaceColor
        else if Parent <> nil then
          ParentBg := TControlColorAccess(Parent).Color
        else
          ParentBg := RGB(248, 250, 252);

        { Fundo real do container pai nos cantos externos ao card arredondado }
        Canvas.Brush.Color := ParentBg;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);

        if ColorToRGB(ParentBg) = ColorToRGB(RGB(228, 234, 242)) then
          ShadowCol := RGB(203, 213, 225) { #CBD5E1 mais visivel sobre #E4EAF2 }
        else
          ShadowCol := RGB(226, 232, 240);

        { Sombra sutil inferior }
        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top + 2, R.Right, R.Bottom),
          FCornerRadius, clNone, ShadowCol, 1);

        if FHot then
          BorderCol := RGB(147, 197, 253) { #93C5FD Blue hover border }
        else
          BorderCol := ShadowCol;

        { Corpo branco arredondado do Card }
        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top, R.Right, R.Bottom - 1),
          FCornerRadius, clWhite, BorderCol, 1);

        { Barra lateral semantica esquerda (Estilo A Bento) }
        if FAccentColor <> clNone then
          DrawSmoothRoundRect(Canvas, Rect(R.Left + 1, R.Top + 7, R.Left + 5, R.Bottom - 8),
            2, FAccentColor, clNone, 0);

        { Desenha o Badge colorido arredondado com icone Duotone (Estilo B) }
        DrawBadge := False;
        BadgeBg := RGB(241, 245, 249);
        BadgeAccent := RGB(71, 85, 105);
        BadgeIcon := wikGear;
        case FCardBadge of
          wcbBlue, wcbHinos:
            begin
              DrawBadge := True;
              BadgeBg := RGB(239, 246, 255);
              BadgeAccent := RGB(37, 99, 235);
              BadgeIcon := wikMusic;
            end;
          wcbAmber, wcbBiblia:
            begin
              DrawBadge := True;
              BadgeBg := RGB(254, 243, 199);
              BadgeAccent := RGB(180, 83, 9);
              BadgeIcon := wikBookOpen;
            end;
          wcbIndigo, wcbMaterias:
            begin
              DrawBadge := True;
              BadgeBg := RGB(238, 242, 255);
              BadgeAccent := RGB(79, 70, 229);
              BadgeIcon := wikFilm;
            end;
          wcbEmerald, wcbDestaques:
            begin
              DrawBadge := True;
              BadgeBg := RGB(236, 253, 245);
              BadgeAccent := RGB(5, 150, 105);
              BadgeIcon := wikNotePen;
            end;
          wcbSlate, wcbConfig:
            begin
              DrawBadge := True;
              BadgeBg := RGB(241, 245, 249);
              BadgeAccent := RGB(71, 85, 105);
              BadgeIcon := wikGear;
            end;
          wcbAuto:
            if Pos('PNLTILE', N) = 1 then
            begin
              DrawBadge := True;
              if Pos('HINOS', N) > 0 then
              begin
                BadgeBg := RGB(239, 246, 255); { #EFF6FF Soft Blue }
                BadgeAccent := RGB(37, 99, 235); { #2563EB }
                BadgeIcon := wikMusic;
              end
              else if Pos('BIBLIA', N) > 0 then
              begin
                BadgeBg := RGB(254, 243, 199); { #FEF3C7 Soft Amber/Gold }
                BadgeAccent := RGB(180, 83, 9); { #B45309 }
                BadgeIcon := wikBookOpen;
              end
              else if Pos('MATERIAS', N) > 0 then
              begin
                BadgeBg := RGB(238, 242, 255); { #EEF2FF Soft Indigo }
                BadgeAccent := RGB(79, 70, 229); { #4F46E5 }
                BadgeIcon := wikFilm;
              end
              else if Pos('DESTAQUES', N) > 0 then
              begin
                BadgeBg := RGB(236, 253, 245); { #ECFDF5 Soft Emerald }
                BadgeAccent := RGB(5, 150, 105); { #059669 }
                BadgeIcon := wikNotePen;
              end
              else
              begin
                BadgeBg := RGB(241, 245, 249); { #F1F5F9 Soft Slate }
                BadgeAccent := RGB(71, 85, 105); { #475569 }
                BadgeIcon := wikGear;
              end;
            end;
        end;

        if DrawBadge then
        begin
          if (R.Bottom - R.Top) <= 64 then
          begin
            BadgeLeft := 14;
            if FAccentColor <> clNone then BadgeLeft := 16;
            BadgeTop := ((R.Bottom - R.Top) - 32) div 2;
            BadgeR := Rect(BadgeLeft, BadgeTop, BadgeLeft + 32, BadgeTop + 32);
            DrawSmoothRoundRect(Canvas, BadgeR, 8, BadgeBg, clNone, 0);
            DrawWebIcon(Canvas,
              Rect(BadgeR.Left + 7, BadgeR.Top + 7, BadgeR.Right - 7, BadgeR.Bottom - 7),
              BadgeIcon, BadgeAccent, False, wisDuotone);
          end
          else if (R.Bottom - R.Top) <= 118 then
          begin
            BadgeLeft := 14;
            if FAccentColor <> clNone then BadgeLeft := 16;
            BadgeR := Rect(BadgeLeft, 12, BadgeLeft + 34, 46);
            DrawSmoothRoundRect(Canvas, BadgeR, 9, BadgeBg, clNone, 0);
            DrawWebIcon(Canvas,
              Rect(BadgeR.Left + 8, BadgeR.Top + 8, BadgeR.Right - 8, BadgeR.Bottom - 8),
              BadgeIcon, BadgeAccent, False, wisDuotone);
          end
          else
          begin
            BadgeR := Rect(20, 16, 62, 58);
            DrawSmoothRoundRect(Canvas, BadgeR, 10, BadgeBg, clNone, 0);
            DrawWebIcon(Canvas,
              Rect(BadgeR.Left + 10, BadgeR.Top + 10, BadgeR.Right - 10, BadgeR.Bottom - 10),
              BadgeIcon, BadgeAccent, False, wisDuotone);
          end;
        end;
      end;

    wprKpiCard:
      begin
        if Parent is TWebPanel then
          ParentBg := TWebPanel(Parent).SurfaceColor
        else if Parent <> nil then
          ParentBg := TControlColorAccess(Parent).Color
        else
          ParentBg := RGB(248, 250, 252);

        Canvas.Brush.Color := ParentBg;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);

        if ColorToRGB(ParentBg) = ColorToRGB(RGB(228, 234, 242)) then
          ShadowCol := RGB(203, 213, 225)
        else
          ShadowCol := RGB(226, 232, 240);

        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top + 2, R.Right, R.Bottom),
          FCornerRadius, clNone, ShadowCol, 1);

        if FHot then
          BorderCol := RGB(147, 197, 253)
        else
          BorderCol := ShadowCol;

        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top, R.Right, R.Bottom - 1),
          FCornerRadius, clWhite, BorderCol, 1);

        { Barra colorida superior de 3px no card KPI }
        if FAccentColor <> clNone then
          DrawSmoothRoundRect(Canvas, Rect(R.Left + 6, R.Top + 1, R.Right - 6, R.Top + 4),
            2, FAccentColor, clNone, 0);
      end;

    wprDedicatoriaCard, wprAccentLeft:
      begin
        if Parent is TWebPanel then
          ParentBg := TWebPanel(Parent).SurfaceColor
        else if Parent <> nil then
          ParentBg := TControlColorAccess(Parent).Color
        else
          ParentBg := RGB(248, 250, 252);

        Canvas.Brush.Color := ParentBg;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);

        if ColorToRGB(ParentBg) = ColorToRGB(RGB(228, 234, 242)) then
          ShadowCol := RGB(203, 213, 225)
        else
          ShadowCol := RGB(226, 232, 240);

        { Sombra sutil inferior }
        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top + 2, R.Right, R.Bottom),
          FCornerRadius, clNone, ShadowCol, 1);

        { Card branco arredondado }
        DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top, R.Right, R.Bottom - 1),
          FCornerRadius, clWhite, ShadowCol, 1);

        { Barra lateral esquerda azul Royal (#2563EB) de destaque }
        DrawSmoothRoundRect(Canvas, Rect(R.Left + 1, R.Top + 8, R.Left + 6, R.Bottom - 9),
          3, RGB(37, 99, 235), clNone, 0);

        { Pill badge azul claro atras de 'DEDICATORIA & PALAVRA DO DIA:' }
        DrawSmoothRoundRect(Canvas, Rect(12, 7, 232, 28),
          6, RGB(239, 246, 255), RGB(219, 234, 254), 1);
      end;

    wprDarkPreview:
      begin
        Canvas.Brush.Color := clWhite;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        DrawSmoothRoundRect(Canvas, R, 8, RGB(15, 23, 42), RGB(203, 213, 225), 1);
      end;

    wprHeader, wprTopHeader:
      begin
        if EhCorEscuraPanel(Color) then
        begin
          Canvas.Brush.Color := Color;
          Canvas.Brush.Style := bsSolid;
          Canvas.FillRect(R);
          Canvas.Pen.Color := RGB(68, 71, 90);
        end
        else
        begin
          Canvas.Brush.Color := clWhite;
          Canvas.Brush.Style := bsSolid;
          Canvas.FillRect(R);
          { Linha divisoria inferior #E2E8F0 }
          Canvas.Pen.Color := RGB(226, 232, 240);
        end;
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);
      end;

    wprToolbar, wprFilterBar:
      begin
        if EhCorEscuraPanel(Color) then
        begin
          Canvas.Brush.Color := Color;
          Canvas.Brush.Style := bsSolid;
          Canvas.FillRect(R);
          Canvas.Pen.Color := RGB(68, 71, 90);
          Canvas.Pen.Width := 1;
          Canvas.MoveTo(R.Left, R.Top);
          Canvas.LineTo(R.Right, R.Top);
          Canvas.MoveTo(R.Left, R.Bottom - 1);
          Canvas.LineTo(R.Right, R.Bottom - 1);
        end
        else
        begin
          Canvas.Brush.Color := RGB(248, 250, 252); { #F8FAFC }
          Canvas.Brush.Style := bsSolid;
          Canvas.FillRect(R);
          { Linha divisoria inferior #E2E8F0 }
          Canvas.Pen.Color := RGB(226, 232, 240);
          Canvas.Pen.Width := 1;
          Canvas.MoveTo(R.Left, R.Bottom - 1);
          Canvas.LineTo(R.Right, R.Bottom - 1);
        end;
      end;

    wprStatusFooter, wprStatusBar:
      begin
        if EhCorEscuraPanel(Color) then
          Canvas.Brush.Color := Color
        else
          Canvas.Brush.Color := clWhite;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        { Linha divisoria superior #E2E8F0 ou Dracula #44475A }
        if EhCorEscuraPanel(Color) then
          Canvas.Pen.Color := RGB(68, 71, 90)
        else
          Canvas.Pen.Color := RGB(226, 232, 240);
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);

        if Caption <> '' then
        begin
          Canvas.Font.Assign(Font);
          Canvas.Font.Name := ObterNomeFonte;
          if EhCorEscuraPanel(Color) then
            Canvas.Font.Color := RGB(248, 248, 242)
          else
            Canvas.Font.Color := RGB(71, 85, 105);
          Canvas.Brush.Style := bsClear;
          BadgeR := Rect(R.Left + 14, R.Top, R.Right - 14, R.Bottom);
          DrawText(Canvas.Handle, PChar(Caption), Length(Caption), BadgeR,
            DT_LEFT or DT_VCENTER or DT_SINGLELINE);
        end;
      end;

    wprSidePanel:
      begin
        Canvas.Brush.Color := clWhite;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        { Linha divisoria esquerda #E2E8F0 }
        Canvas.Pen.Color := RGB(226, 232, 240);
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Left, R.Bottom);
      end;

    wprBottomPanel:
      begin
        Canvas.Brush.Color := clWhite;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        { Linha divisoria superior #E2E8F0 }
        Canvas.Pen.Color := RGB(226, 232, 240);
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);
      end;

    wprBackground:
      begin
        Canvas.Brush.Color := RGB(248, 250, 252);
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
      end;

    wprHeroDark:
      begin
        DrawVerticalGradient(Canvas, R, RGB(15, 23, 42), RGB(30, 58, 138));
        DrawCircleGdip(Canvas, R.Right - 16, R.Top + 34, 72, RGB(59, 130, 246), clNone, 0, 22);
        DrawCircleGdip(Canvas, R.Left + 34, R.Bottom - 18, 56, clWhite, clNone, 0, 12);
        Canvas.Pen.Color := RGB(30, 64, 175);
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Right - 1, R.Top);
        Canvas.LineTo(R.Right - 1, R.Bottom);
        for I := 0 to ControlCount - 1 do
        begin
          C := Controls[I];
          if C.Visible and (C is TImage) then
            DrawSmoothRoundRect(Canvas,
              Rect(C.Left - 10, C.Top - 10, C.BoundsRect.Right + 10, C.BoundsRect.Bottom + 10),
              18, clWhite, RGB(147, 197, 253), 1);
        end;
      end;

    wprSurface:
      begin
        Canvas.Brush.Color := SurfaceColor;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        if (N = 'PNLPREVIEW') or (N = 'PNLCONTROLEVIDEO') or (N = 'PNLEDITOPERADOR') then
        begin
          Canvas.Pen.Color := RGB(226, 232, 240);
          Canvas.Pen.Width := 1;
          Canvas.MoveTo(R.Left, R.Top);
          Canvas.LineTo(R.Right, R.Top);
        end;
      end;

    wprSubHeader:
      begin
        Canvas.Brush.Color := SurfaceColor;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        { Linha divisoria inferior #E2E8F0 sem relevo 3D }
        Canvas.Pen.Color := RGB(226, 232, 240);
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);
      end;

    wprStatusPill:
      begin
        if Parent is TWebPanel then
          ParentBg := TWebPanel(Parent).SurfaceColor
        else if Parent <> nil then
          ParentBg := TControlColorAccess(Parent).Color
        else
          ParentBg := clWhite;

        Canvas.Brush.Color := ParentBg;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);

        IsActivePill := (ColorToRGB(Color) <> ColorToRGB($00F1F5F9)) and
                        (Pos('GERAIS', UpperCase(Caption)) = 0);
        if IsActivePill then
        begin
          PillBg := RGB(236, 253, 245);    { #ECFDF5 Emerald 50 }
          PillBorder := RGB(167, 243, 208);{ #A7F3D0 Emerald 200 }
          DotCol := RGB(16, 185, 129);     { #10B981 Emerald 500 }
          RingCol := RGB(167, 243, 208);   { #A7F3D0 pulse ring }
          PillText := RGB(6, 95, 70);      { #065F46 Emerald 800 }
        end
        else
        begin
          PillBg := RGB(241, 245, 249);    { #F1F5F9 Slate 100 }
          PillBorder := RGB(203, 213, 225);{ #CBD5E1 Slate 300 }
          DotCol := RGB(148, 163, 184);    { #94A3B8 Slate 400 }
          RingCol := RGB(226, 232, 240);   { #E2E8F0 Slate 200 }
          PillText := RGB(71, 85, 105);    { #475569 Slate 600 }
        end;

        PillR := Rect(R.Left, R.Top + 2, R.Right, R.Bottom - 2);
        PillRadius := (PillR.Bottom - PillR.Top) div 2;
        if PillRadius < 6 then PillRadius := 6;
        DrawSmoothRoundRect(Canvas, PillR, PillRadius, PillBg, PillBorder, 1);

        DrawCircleGdip(Canvas, PillR.Left + 13, (PillR.Top + PillR.Bottom) * 0.5,
          6.0, RingCol, clNone, 0, 160);
        DrawCircleGdip(Canvas, PillR.Left + 13, (PillR.Top + PillR.Bottom) * 0.5,
          3.5, DotCol, clNone, 0, 255);

        Canvas.Font.Assign(Font);
        Canvas.Font.Name := ObterNomeFonte;
        Canvas.Font.Style := [fsBold];
        Canvas.Font.Color := PillText;
        Canvas.Brush.Style := bsClear;
        BadgeR := Rect(PillR.Left + 24, PillR.Top, PillR.Right - 8, PillR.Bottom);
        DrawText(Canvas.Handle, PChar(Caption), Length(Caption), BadgeR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
      end;

    wprColorSwatch:
      begin
        if Parent is TWebPanel then
          ParentBg := TWebPanel(Parent).SurfaceColor
        else if Parent <> nil then
          ParentBg := TControlColorAccess(Parent).Color
        else
          ParentBg := clWhite;

        Canvas.Brush.Color := ParentBg;
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);

        if FHot then
          BorderCol := RGB(37, 99, 235)    { #2563EB hover }
        else
          BorderCol := RGB(203, 213, 225); { #CBD5E1 }

        DrawSmoothRoundRect(Canvas, R, 6, Color, BorderCol, 1);
      end;

    wprHudDark:
      begin
        Canvas.Brush.Color := RGB(15, 23, 42); { #0F172A Slate 900 }
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        Canvas.Pen.Color := RGB(30, 41, 59);   { #1E293B Slate 800 }
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);
      end;

    wprCockpitHeader:
      begin
        DrawVerticalGradient(Canvas, R, RGB(15, 23, 42), RGB(26, 38, 58));
        Canvas.Pen.Color := RGB(51, 65, 85);   { #334155 }
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);
        for I := 0 to ControlCount - 1 do
        begin
          C := Controls[I];
          if C.Visible and (C is TImage) then
            DrawSmoothRoundRect(Canvas,
              Rect(C.Left - 5, C.Top - 4, C.BoundsRect.Right + 5, C.BoundsRect.Bottom + 4),
              10, clWhite, RGB(148, 163, 184), 1);
        end;
      end;

    wprCockpitFooter:
      begin
        Canvas.Brush.Color := RGB(15, 23, 42); { #0F172A Slate 900 }
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
        Canvas.Pen.Color := RGB(51, 65, 85);   { #334155 }
        Canvas.Pen.Width := 1;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);
      end;

    wprCockpitCanvas:
      begin
        Canvas.Brush.Color := RGB(228, 234, 242); { #E4EAF2 Slate Cockpit BG }
        Canvas.Brush.Style := bsSolid;
        Canvas.FillRect(R);
      end;
  else
    begin
      Canvas.Brush.Color := SurfaceColor;
      Canvas.Brush.Style := bsSolid;
      Canvas.FillRect(R);
    end;
  end;

  { Desenha molduras SaaS arredondadas (6px radius) ao redor de TWebEdit, TWebIBEdit, TWebMemo, TWebIBMemo filhos }
  for I := 0 to ControlCount - 1 do
  begin
    C := Controls[I];
    if not C.Visible then Continue;
    if C is TCustomEdit then
    begin
      IsFocusedInput := (C is TWinControl) and TWinControl(C).Focused;
      InputR := Rect(C.Left - 5, C.Top - 4, C.BoundsRect.Right + 5, C.BoundsRect.Bottom + 4);
      if EhCorEscuraPanel(SurfaceColor) or EhCorEscuraPanel(TControlColorAccess(C).Color) then
      begin
        if IsFocusedInput then
        begin
          InputBorder := RGB(189, 147, 249); { #BD93F9 Dracula Purple focus }
          DrawSmoothRoundRect(Canvas,
            Rect(InputR.Left - 2, InputR.Top - 2, InputR.Right + 2, InputR.Bottom + 2),
            8, clNone, RGB(98, 114, 164), 2);
        end
        else
          InputBorder := RGB(68, 71, 90);    { #44475A Dracula Border }
      end
      else
      begin
        if IsFocusedInput then
        begin
          InputBorder := RGB(37, 99, 235);   { #2563EB Royal Blue focus }
          DrawSmoothRoundRect(Canvas,
            Rect(InputR.Left - 2, InputR.Top - 2, InputR.Right + 2, InputR.Bottom + 2),
            8, clNone, RGB(191, 219, 254), 2);
        end
        else
          InputBorder := RGB(203, 213, 225); { #CBD5E1 Slate 300 }
      end;

      DrawSmoothRoundRect(Canvas, InputR, 6, TControlColorAccess(C).Color, InputBorder, 1);
    end
    else if (C is TCustomComboBox) and (C is TWinControl) and TWinControl(C).Focused then
    begin
      InputR := C.BoundsRect;
      if EhCorEscuraPanel(SurfaceColor) or EhCorEscuraPanel(TControlColorAccess(C).Color) then
        DrawSmoothRoundRect(Canvas,
          Rect(InputR.Left - 2, InputR.Top - 2, InputR.Right + 2, InputR.Bottom + 2),
          6, clNone, RGB(189, 147, 249), 2)
      else
        DrawSmoothRoundRect(Canvas,
          Rect(InputR.Left - 2, InputR.Top - 2, InputR.Right + 2, InputR.Bottom + 2),
          6, clNone, RGB(191, 219, 254), 2);
    end;
  end;
end;

procedure TWebPanel.PaintChildBackground(AChild: TControl; ACanvas: TCanvas; const ARect: TRect);
var
  H, Y1, Y2: Integer;
  T1, T2: Double;
  TopCol, BotCol: TColor;
  Role: TWebPanelRole;
begin
  Role := ResolveRole;
  if (Role = wprHeroDark) and (AChild <> nil) and (ClientHeight > 0) then
  begin
    H := ClientHeight;
    Y1 := AChild.Top + ARect.Top;
    Y2 := AChild.Top + ARect.Bottom;
    if Y1 < 0 then Y1 := 0;
    if Y2 < Y1 then Y2 := Y1;
    if Y2 > H then Y2 := H;
    T1 := Y1 / H;
    T2 := Y2 / H;
    TopCol := RGB(15 + Round(T1 * (30 - 15)), 23 + Round(T1 * (58 - 23)), 42 + Round(T1 * (138 - 42)));
    BotCol := RGB(15 + Round(T2 * (30 - 15)), 23 + Round(T2 * (58 - 23)), 42 + Round(T2 * (138 - 42)));
    DrawVerticalGradient(ACanvas, ARect, TopCol, BotCol);
    Exit;
  end;
  if (Role = wprCockpitHeader) and (AChild <> nil) and (ClientHeight > 0) then
  begin
    H := ClientHeight;
    Y1 := AChild.Top + ARect.Top;
    Y2 := AChild.Top + ARect.Bottom;
    if Y1 < 0 then Y1 := 0;
    if Y2 < Y1 then Y2 := Y1;
    if Y2 > H then Y2 := H;
    T1 := Y1 / H;
    T2 := Y2 / H;
    TopCol := RGB(15 + Round(T1 * (26 - 15)), 23 + Round(T1 * (38 - 23)), 42 + Round(T1 * (58 - 42)));
    BotCol := RGB(15 + Round(T2 * (26 - 15)), 23 + Round(T2 * (38 - 23)), 42 + Round(T2 * (58 - 42)));
    DrawVerticalGradient(ACanvas, ARect, TopCol, BotCol);
    Exit;
  end;
  ACanvas.Brush.Color := SurfaceColor;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.FillRect(ARect);
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [TWebPanel]);
end;

initialization
  if Classes.GetClass('TWebPanel') = nil then
    Classes.RegisterClass(TWebPanel);

end.
