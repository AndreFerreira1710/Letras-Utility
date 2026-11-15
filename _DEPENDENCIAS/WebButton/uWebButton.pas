unit uWebButton;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  uWebIcons;

const
  // =========================================================================
  // PALETA OFICIAL: MODERN SAAS CLEAN (TAILWIND / LINEAR / STRIPE)
  // =========================================================================
  FONTE_PADRAO         = 'Inter';
  FONTE_FALLBACK       = 'Segoe UI';

  // Cores de Fundo e Superficies
  CLR_APP_BG           = $00FCFAF8; // #F8FAFC (Slate 50)
  CLR_CARD_BG          = $00FFFFFF; // #FFFFFF (Branco Puro)
  CLR_CARD_BG_ALT      = $00F9F5F1; // #F1F5F9 (Slate 100)
  CLR_BORDA_CARD       = $00F0E8E2; // #E2E8F0 (Slate 200)
  CLR_BORDA_HOVER      = $00E1D5CB; // #CBD5E1 (Slate 300)

  // Cores de Acento e Identidade
  CLR_PRIMARIA         = $00EB6325; // #2563EB (Royal Blue)
  CLR_PRIMARIA_HOVER   = $00D84E1D; // #1D4ED8 (Dark Royal Blue)
  CLR_PRIMARIA_BG      = $00FFF6EF; // #EFF6FF (Blue 50)
  CLR_SECUNDARIA       = $002A170F; // #0F172A (Slate 900)

  // Cores de Tipografia
  CLR_TXT_TITULO       = $002A170F; // #0F172A (Slate 900)
  CLR_TXT_CORPO        = $00554133; // #334155 (Slate 700)
  CLR_TXT_MUTED        = $008B7464; // #64748B (Slate 500)
  CLR_TXT_BRANCO       = $00FFFFFF; // #FFFFFF
  CLR_AMBER_DARK       = $000953B4; // #B45309 (Amber 700)

  // Cores de Estados e Alertas
  CLR_SUCESSO          = $00699605; // #059669 (Emerald 600)
  CLR_SUCESSO_BG       = $00F4FBF7; // #F7FBF4 (Emerald 50)
  CLR_PERIGO           = $002626DC; // #DC2626 (Red 600)
  CLR_PERIGO_BG        = $00F2F2FE; // #FEF2F2 (Red 50)
  CLR_AVISO            = $000677D9; // #D97706 (Amber 600)

  // Cores do TWebGrid (Web Data Table)
  CLR_GRID_LINE        = $00F0E8E2; // #E2E8F0 (Divisoria sutil)
  CLR_GRID_HEADER_BG   = $00F9F5F1; // #F1F5F9 (Slate 100)
  CLR_GRID_HEADER_TXT  = $002A170F; // #0F172A (Negrito)
  CLR_GRID_ROW_PAR     = $00FFFFFF; // #FFFFFF (Branco)
  CLR_GRID_ROW_IMPAR   = $00FCFAF8; // #F8FAFC (Slate 50 - Zebrado)
  CLR_GRID_SEL_BG      = $00FEAFDB; // #DBEAFE (Azul Translucido)
  CLR_GRID_SEL_TXT     = $008A3A1E; // #1E3A8A (Azul Marinho escuro legivel)

type
  TWebButtonStyle = (
    wbsAuto,
    wbsPrimary,
    wbsSecondary,
    wbsDanger,
    wbsSuccess,
    wbsDark,
    wbsGhostBlue,
    wbsWarning,
    wbsOutline,
    wbsDarkSlate,
    wbsDarkDanger,
    wbsAmber,
    wbsSky
  );

  TWebButton = class(TCustomControl)
  private
    FCaption: string;
    FDefault: Boolean;
    FCancel: Boolean;
    FModalResult: TModalResult;
    FButtonStyle: TWebButtonStyle;
    FCornerRadius: Integer;
    FIconKind: TWebIconKind;
    FIconStyle: TWebIconStyle;
    FHot: Boolean;
    FPressed: Boolean;
    FFocused: Boolean;
    procedure SetCaption(const Value: string);
    procedure SetDefault(const Value: Boolean);
    procedure SetButtonStyle(const Value: TWebButtonStyle);
    procedure SetCornerRadius(const Value: Integer);
    procedure SetIconKind(const Value: TWebIconKind);
    procedure SetIconStyle(const Value: TWebIconStyle);
    function ResolveEffectiveStyle: TWebButtonStyle;
    procedure GetStyleColors(AStyle: TWebButtonStyle; out ABackColor, ABorderColor, ATextColor: TColor);
    function GetStyleGradient(AStyle: TWebButtonStyle; out ATopColor, ABottomColor: TColor): Boolean;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMDialogKey(var Message: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMDialogChar(var Message: TCMDialogChar); message CM_DIALOGCHAR;
    procedure CMFocusChanged(var Message: TCMFocusChanged); message CM_FOCUSCHANGED;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure SetParent(AParent: TWinControl); override;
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
    property Action;
    property Align;
    property Anchors;
    property BiDiMode;
    property ButtonStyle: TWebButtonStyle read FButtonStyle write SetButtonStyle default wbsAuto;
    property Cancel: Boolean read FCancel write FCancel default False;
    property Caption: string read FCaption write SetCaption;
    property Constraints;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 8;
    property Cursor default crHandPoint;
    property Default: Boolean read FDefault write SetDefault default False;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property IconKind: TWebIconKind read FIconKind write SetIconKind default wikAuto;
    property IconStyle: TWebIconStyle read FIconStyle write SetIconStyle default wisAuto;
    property ModalResult: TModalResult read FModalResult write FModalResult default 0;
    property ParentBiDiMode;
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

function ObterNomeFonte: string;

procedure DrawSmoothRoundRect(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  AFillColor, ABorderColor: TColor; ABorderWidth: Integer = 1);

procedure DrawSmoothRoundRectGradient(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  ATopColor, ABottomColor, ABorderColor: TColor; ABorderWidth: Integer = 1);

function CarregarImagemGdiPlus(const ACaminho: string; APicture: TPicture;
  ABackColor: TColor = clBlack): Boolean;

procedure Register;

implementation

uses
  uWebPanel;

type
  TControlColorAccess = class(TControl)
  public
    property Color;
  end;

function ObterNomeFonte: string;
begin
  if (Screen <> nil) and (Screen.Fonts.IndexOf(FONTE_PADRAO) >= 0) then
    Result := FONTE_PADRAO
  else
    Result := FONTE_FALLBACK;
end;

function IsColorDark(AColor: TColor): Boolean;
var
  C: Cardinal;
  Lum: Integer;
begin
  C := ColorToRGB(AColor);
  Lum := (GetRValue(C) * 299 + GetGValue(C) * 587 + GetBValue(C) * 114) div 1000;
  Result := Lum < 128;
end;

procedure DrawSmoothRoundRect(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  AFillColor, ABorderColor: TColor; ABorderWidth: Integer = 1);
begin
  DrawSmoothRoundRectGdip(ACanvas, ARect, ARadius, AFillColor, ABorderColor, ABorderWidth);
end;

procedure DrawSmoothRoundRectGradient(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  ATopColor, ABottomColor, ABorderColor: TColor; ABorderWidth: Integer = 1);
begin
  DrawSmoothRoundRectGradientGdip(ACanvas, ARect, ARadius,
    ATopColor, ABottomColor, ABorderColor, ABorderWidth);
end;

function CarregarImagemGdiPlus(const ACaminho: string; APicture: TPicture;
  ABackColor: TColor = clBlack): Boolean;
begin
  Result := LoadImageGdip(ACaminho, APicture, ABackColor);
end;

{ TWebButton }

constructor TWebButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csClickEvents, csDoubleClicks, csCaptureMouse, csOpaque];
  DoubleBuffered := True;
  Width := 120;
  Height := 36;
  TabStop := True;
  Cursor := crHandPoint;
  FButtonStyle := wbsAuto;
  FCornerRadius := 8;
  FIconKind := wikAuto;
  FIconStyle := wisAuto;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Font.Style := [fsBold];
end;

procedure TWebButton.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebButton');
end;

procedure TWebButton.SetParent(AParent: TWinControl);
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

procedure TWebButton.Loaded;
begin
  inherited Loaded;
  Cursor := crHandPoint;
  Font.Name := ObterNomeFonte;
  if not (fsBold in Font.Style) then
    Font.Style := Font.Style + [fsBold];
  if Owner is TCustomForm then
    TForm(Owner).DoubleBuffered := True;
  Invalidate;
end;

function TWebButton.ResolveEffectiveStyle: TWebButtonStyle;
var
  N, C: string;
begin
  if FButtonStyle <> wbsAuto then
  begin
    Result := FButtonStyle;
    Exit;
  end;

  N := UpperCase(Name);
  C := UpperCase(FCaption);

  if (Pos('LOGOUT', N) > 0) or (Pos('SAIR', N) > 0) or
     (Pos('REMOVER', N) > 0) or (Pos('EXCLUIR', N) > 0) or
     (Pos('FECHAREXIBICAO', N) > 0) or (Pos('PARARLATERAL', N) > 0) or
     (Pos('STOP', N) > 0) or (Pos('LOGOUT', C) > 0) or (Pos('EXCLUIR', C) > 0) then
    Result := wbsDanger
  else if (Pos('EXIBIR', N) > 0) or (Pos('PROJETAR', N) > 0) or
          (Pos('SALVAR', N) > 0) or (Pos('DESTAQUES', N) > 0) then
    Result := wbsSuccess
  else if (Pos('CONFIG', N) > 0) and (Pos('ABRIR', N) > 0) then
    Result := wbsDark
  else if (Pos('PROXIMAMENSAGEM', N) > 0) or (Pos('ATUALIZARMENSAGENS', N) > 0) then
    Result := wbsGhostBlue
  else if (Pos('ABRIRPPT', N) > 0) or (Pos('ABRIRHINOS', N) > 0) or
          (Pos('ABRIRMATERIAS', N) > 0) or (Pos('NOVO', N) > 0) or
          (Pos('ENTRAR', N) > 0) or (Pos('PLAY', N) > 0) or
          (Pos('SINCRONIZAR', N) > 0) or FDefault then
    Result := wbsPrimary
  else
    Result := wbsSecondary;
end;

procedure TWebButton.GetStyleColors(AStyle: TWebButtonStyle;
  out ABackColor, ABorderColor, ATextColor: TColor);
begin
  if not Enabled then
  begin
    if (AStyle in [wbsDarkSlate, wbsDarkDanger]) or
       ((AStyle = wbsSky) and (Parent <> nil) and
        (((Parent is TWebPanel) and IsColorDark(TWebPanel(Parent).SurfaceColor)) or
         ((not (Parent is TWebPanel)) and IsColorDark(TControlColorAccess(Parent).Color)))) then
    begin
      ABackColor := RGB(30, 41, 59);   { #1E293B }
      ABorderColor := RGB(51, 65, 85); { #334155 }
      ATextColor := RGB(100, 116, 139);{ #64748B }
    end
    else
    begin
      ABackColor := RGB(241, 245, 249);
      ABorderColor := RGB(226, 232, 240);
      ATextColor := RGB(148, 163, 184);
    end;
    Exit;
  end;

  case AStyle of
    wbsPrimary:
      begin
        ATextColor := clWhite;
        if FPressed then
        begin
          ABackColor := RGB(30, 64, 175);   { #1E40AF }
          ABorderColor := RGB(30, 58, 138); { #1E3A8A }
        end
        else if FHot then
        begin
          ABackColor := RGB(29, 78, 216);   { #1D4ED8 }
          ABorderColor := RGB(30, 64, 175); { #1E40AF }
        end
        else
        begin
          ABackColor := RGB(37, 99, 235);   { #2563EB Royal Blue }
          ABorderColor := RGB(29, 78, 216); { #1D4ED8 }
        end;
      end;

    wbsDanger:
      begin
        if FPressed then
        begin
          ABackColor := RGB(254, 202, 202); { #FECACA }
          ABorderColor := RGB(248, 113, 113);
          ATextColor := RGB(153, 27, 27);   { #991B1B }
        end
        else if FHot then
        begin
          ABackColor := RGB(254, 226, 226); { #FEE2E2 }
          ABorderColor := RGB(252, 165, 165);
          ATextColor := RGB(185, 28, 28);   { #B91C1C }
        end
        else
        begin
          ABackColor := RGB(254, 242, 242); { #FEF2F2 }
          ABorderColor := RGB(254, 202, 202); { #FECACA }
          ATextColor := RGB(220, 38, 38);   { #DC2626 }
        end;
      end;

    wbsSuccess:
      begin
        ATextColor := clWhite;
        if FPressed then
        begin
          ABackColor := RGB(6, 95, 70);     { #065F46 }
          ABorderColor := RGB(6, 78, 59);
        end
        else if FHot then
        begin
          ABackColor := RGB(4, 120, 87);    { #047857 }
          ABorderColor := RGB(6, 95, 70);
        end
        else
        begin
          ABackColor := RGB(5, 150, 105);   { #059669 Emerald }
          ABorderColor := RGB(4, 120, 87);
        end;
      end;

    wbsDark:
      begin
        ATextColor := clWhite;
        if FPressed then
        begin
          ABackColor := RGB(51, 65, 85);    { #334155 }
          ABorderColor := RGB(51, 65, 85);
        end
        else if FHot then
        begin
          ABackColor := RGB(30, 41, 59);    { #1E293B }
          ABorderColor := RGB(30, 41, 59);
        end
        else
        begin
          ABackColor := RGB(15, 23, 42);    { #0F172A Slate 900 }
          ABorderColor := RGB(15, 23, 42);
        end;
      end;

    wbsGhostBlue:
      begin
        if FPressed then
        begin
          ABackColor := RGB(191, 219, 254); { #BFDBFE }
          ABorderColor := RGB(96, 165, 250);
          ATextColor := RGB(30, 58, 138);
        end
        else if FHot then
        begin
          ABackColor := RGB(219, 234, 254); { #DBEAFE }
          ABorderColor := RGB(147, 197, 253);
          ATextColor := RGB(30, 64, 175);
        end
        else
        begin
          ABackColor := RGB(239, 246, 255); { #EFF6FF }
          ABorderColor := RGB(191, 219, 254); { #BFDBFE }
          ATextColor := RGB(29, 78, 216);   { #1D4ED8 }
        end;
      end;

    wbsDarkSlate:
      begin
        if FPressed then
        begin
          ABackColor := RGB(15, 23, 42);    { #0F172A }
          ABorderColor := RGB(71, 85, 105); { #475569 }
          ATextColor := clWhite;
        end
        else if FHot then
        begin
          ABackColor := RGB(51, 65, 85);    { #334155 }
          ABorderColor := RGB(71, 85, 105); { #475569 }
          ATextColor := clWhite;
        end
        else
        begin
          ABackColor := RGB(30, 41, 59);    { #1E293B }
          ABorderColor := RGB(51, 65, 85);  { #334155 }
          ATextColor := RGB(226, 232, 240); { #E2E8F0 }
        end;
      end;

    wbsDarkDanger:
      begin
        if FPressed then
        begin
          ABackColor := RGB(69, 10, 10);    { #450A0A }
          ABorderColor := RGB(185, 28, 28); { #B91C1C }
          ATextColor := clWhite;
        end
        else if FHot then
        begin
          ABackColor := RGB(153, 27, 27);   { #991B1B }
          ABorderColor := RGB(220, 38, 38); { #DC2626 }
          ATextColor := RGB(254, 226, 226); { #FEE2E2 }
        end
        else
        begin
          ABackColor := RGB(127, 29, 29);   { #7F1D1D }
          ABorderColor := RGB(153, 27, 27); { #991B1B }
          ATextColor := RGB(254, 202, 202); { #FECACA }
        end;
      end;

    wbsAmber:
      begin
        ATextColor := clWhite;
        if FPressed then
        begin
          ABackColor := RGB(146, 64, 14);   { #92400E }
          ABorderColor := RGB(120, 53, 15); { #78350F }
        end
        else if FHot then
        begin
          ABackColor := RGB(180, 83, 9);    { #B45309 }
          ABorderColor := RGB(146, 64, 14); { #92400E }
        end
        else
        begin
          ABackColor := RGB(217, 119, 6);   { #D97706 }
          ABorderColor := RGB(180, 83, 9);  { #B45309 }
        end;
      end;

    wbsSky:
      begin
        ATextColor := clWhite;
        if FPressed then
        begin
          ABackColor := RGB(3, 105, 161);   { #0369A1 }
          ABorderColor := RGB(7, 89, 133);  { #075985 }
        end
        else if FHot then
        begin
          ABackColor := RGB(2, 132, 199);   { #0284C7 }
          ABorderColor := RGB(14, 165, 233);{ #0EA5E9 }
        end
        else
        begin
          ABackColor := RGB(2, 132, 199);   { #0284C7 }
          ABorderColor := RGB(56, 189, 248);{ #38BDF8 }
        end;
      end;
  else
    { wbsSecondary - Botao branco clean estilo SaaS }
    if FPressed then
    begin
      ABackColor := RGB(226, 232, 240);   { #E2E8F0 }
      ABorderColor := RGB(148, 163, 184); { #94A3B8 }
      ATextColor := RGB(15, 23, 42);
    end
    else if FHot then
    begin
      ABackColor := RGB(241, 245, 249);   { #F1F5F9 }
      ABorderColor := RGB(148, 163, 184); { #94A3B8 }
      ATextColor := RGB(15, 23, 42);      { #0F172A }
    end
    else
    begin
      ABackColor := clWhite;              { #FFFFFF }
      ABorderColor := RGB(203, 213, 225); { #CBD5E1 }
      ATextColor := RGB(51, 65, 85);      { #334155 }
    end;
  end;
end;

function TWebButton.GetStyleGradient(AStyle: TWebButtonStyle;
  out ATopColor, ABottomColor: TColor): Boolean;
begin
  Result := False;
  if (not Enabled) or FPressed then
    Exit;

  case AStyle of
    wbsPrimary:
      begin
        Result := True;
        if FHot then
        begin
          ATopColor := RGB(37, 99, 235);  { #2563EB }
          ABottomColor := RGB(29, 78, 216); { #1D4ED8 }
        end
        else
        begin
          ATopColor := RGB(59, 130, 246); { #3B82F6 }
          ABottomColor := RGB(37, 99, 235); { #2563EB }
        end;
      end;

    wbsSuccess:
      begin
        Result := True;
        if FHot then
        begin
          ATopColor := RGB(5, 150, 105);  { #059669 }
          ABottomColor := RGB(4, 120, 87); { #047857 }
        end
        else
        begin
          ATopColor := RGB(16, 185, 129); { #10B981 }
          ABottomColor := RGB(5, 150, 105); { #059669 }
        end;
      end;

    wbsAmber:
      begin
        Result := True;
        if FHot then
        begin
          ATopColor := RGB(217, 119, 6);  { #D97706 }
          ABottomColor := RGB(180, 83, 9); { #B45309 }
        end
        else
        begin
          ATopColor := RGB(245, 158, 11); { #F59E0B }
          ABottomColor := RGB(217, 119, 6); { #D97706 }
        end;
      end;

    wbsSky:
      begin
        Result := True;
        if FHot then
        begin
          ATopColor := RGB(2, 132, 199);   { #0284C7 }
          ABottomColor := RGB(3, 105, 161);{ #0369A1 }
        end
        else
        begin
          ATopColor := RGB(14, 165, 233);  { #0EA5E9 }
          ABottomColor := RGB(2, 132, 199);{ #0284C7 }
        end;
      end;
  end;
end;

function CaptionParaWide(const S: string): WideString;
var
  Rest: string;
  P: Integer;
begin
  Result := '';
  Rest := S;
  while Length(Rest) > 0 do
  begin
    P := Pos('->', Rest);
    if P > 0 then
    begin
      if P > 1 then
        Result := Result + WideString(Copy(Rest, 1, P - 1));
      Result := Result + WideChar($2192);
      Delete(Rest, 1, P + 1);
    end
    else
    begin
      Result := Result + WideString(Rest);
      Break;
    end;
  end;
end;

procedure TWebButton.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TWebButton.Paint;
var
  R, BtnR, TextR, CalcR, IconR: TRect;
  BackColor, BorderColor, TextColor, ParentBg, TopGrad, BotGrad: TColor;
  EffStyle: TWebButtonStyle;
  EffIcon: TWebIconKind;
  EffIconStyle: TWebIconStyle;
  Flags: Cardinal;
  CleanCaption: string;
  WideCap: WideString;
  HasMultiLine, HasIcon, OnSolid, DarkParent, HasGradient: Boolean;
  BtnW, BtnH, BodyH, BodyRadius, TextW, TextH, IconSize, IconGap, TotalW, StartX, IconTop: Integer;
begin
  R := ClientRect;
  BtnW := R.Right - R.Left;
  BtnH := R.Bottom - R.Top;

  { Pinta o fundo real do container pai nos cantos externos ao arredondamento }
  if Parent is TWebPanel then
  begin
    ParentBg := TWebPanel(Parent).SurfaceColor;
    TWebPanel(Parent).PaintChildBackground(Self, Canvas, R);
  end
  else
  begin
    if Parent <> nil then
      ParentBg := TControlColorAccess(Parent).Color
    else
      ParentBg := RGB(248, 250, 252);

    Canvas.Brush.Color := ParentBg;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(R);
  end;

  DarkParent := IsColorDark(ParentBg);

  EffStyle := ResolveEffectiveStyle;
  GetStyleColors(EffStyle, BackColor, BorderColor, TextColor);
  HasGradient := GetStyleGradient(EffStyle, TopGrad, BotGrad);

  if FFocused and Enabled then
  begin
    { Estilo 4A: Halo externo 2px #BFDBFE fora do corpo do botao }
    BtnR := Rect(R.Left + 2, R.Top + 2, R.Right - 2, R.Bottom - 2);
    if FCornerRadius > 2 then
      BodyRadius := FCornerRadius - 1
    else
      BodyRadius := FCornerRadius;

    if not DarkParent then
      DrawSmoothRoundRect(Canvas, R, FCornerRadius + 2, RGB(191, 219, 254), clNone, 0)
    else if EffStyle = wbsSky then
      DrawSmoothRoundRect(Canvas, R, FCornerRadius + 2, RGB(56, 189, 248), clNone, 0)
    else
      DrawSmoothRoundRect(Canvas, R, FCornerRadius + 2, RGB(59, 130, 246), clNone, 0);

    if EffStyle in [wbsSecondary, wbsGhostBlue, wbsOutline] then
      BorderColor := RGB(37, 99, 235);
  end
  else
  begin
    BtnR := Rect(R.Left, R.Top, R.Right, R.Bottom - 1);
    BodyRadius := FCornerRadius;

    { Desenha sombra sutil apenas sob a borda inferior em superficies claras }
    if (not FPressed) and Enabled and (not DarkParent) and (BtnH >= 12) then
    begin
      DrawSmoothRoundRect(Canvas, Rect(R.Left, R.Top + 3, R.Right, R.Bottom),
        FCornerRadius, clNone, RGB(226, 232, 240), 1);
    end;
  end;

  { Desenha o corpo arredondado anti-aliased do botao (gradiente nos primarios) }
  if HasGradient then
    DrawSmoothRoundRectGradient(Canvas, BtnR, BodyRadius, TopGrad, BotGrad, BorderColor, 1)
  else
    DrawSmoothRoundRect(Canvas, BtnR, BodyRadius, BackColor, BorderColor, 1);

  BodyH := BtnR.Bottom - BtnR.Top;

  { Prepara fonte antes de medir texto e icone }
  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := TextColor;
  Canvas.Brush.Style := bsClear;

  CleanCaption := FCaption;
  WideCap := CaptionParaWide(CleanCaption);
  HasMultiLine := Pos(#13, CleanCaption) > 0;

  { Resolve icone vetorial Estilo B (Duotone Suave) e ajusta ao tamanho util }
  EffIconStyle := FIconStyle;
  if EffIconStyle = wisAuto then
    EffIconStyle := wisDuotone;

  if (EffIconStyle = wisNone) or (Trim(CleanCaption) = '') then
    EffIcon := wikNone
  else if FIconKind <> wikAuto then
    EffIcon := FIconKind
  else
    EffIcon := ResolveButtonIconKind(Name, FCaption);

  CalcR := Rect(0, 0, BtnW - 10, BtnH);
  if HasMultiLine then
    DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), CalcR, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX)
  else
    DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), CalcR, DT_CALCRECT or DT_SINGLELINE or DT_NOPREFIX);
  TextW := CalcR.Right - CalcR.Left;
  TextH := CalcR.Bottom - CalcR.Top;

  if BtnH >= 32 then
    IconSize := 15
  else if BtnH >= 26 then
    IconSize := 13
  else
    IconSize := 12;
  IconGap := 5;

  HasIcon := (EffIcon <> wikNone) and (TextW + IconSize + IconGap + 8 <= BtnW);
  if (not HasIcon) and (EffIcon <> wikNone) and (IconSize > 13) and (TextW + 13 + 4 + 8 <= BtnW) then
  begin
    IconSize := 13;
    IconGap := 4;
    HasIcon := True;
  end;

  if HasIcon then
  begin
    TotalW := IconSize + IconGap + TextW;
    StartX := BtnR.Left + ((BtnR.Right - BtnR.Left - TotalW) div 2);
    IconTop := BtnR.Top + ((BodyH - IconSize) div 2);
    IconR := Rect(StartX, IconTop, StartX + IconSize, IconTop + IconSize);
    if FPressed then
      OffsetRect(IconR, 0, 1);

    OnSolid := Enabled and (EffStyle in [wbsPrimary, wbsSuccess, wbsDark, wbsDarkSlate, wbsDarkDanger, wbsAmber, wbsSky]);
    DrawWebIcon(Canvas, IconR, EffIcon, TextColor, OnSolid, EffIconStyle);

    if HasMultiLine then
    begin
      TextR := Rect(StartX + IconSize + IconGap,
        BtnR.Top + ((BodyH - TextH) div 2),
        BtnR.Right - 4,
        BtnR.Bottom);
      if FPressed then
        OffsetRect(TextR, 0, 1);
      DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), TextR, DT_LEFT or DT_WORDBREAK or DT_NOPREFIX);
    end
    else
    begin
      TextR := Rect(StartX + IconSize + IconGap, BtnR.Top, BtnR.Right - 4, BtnR.Bottom);
      if FPressed then
        OffsetRect(TextR, 0, 1);
      DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), TextR,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;
    Exit;
  end;

  { Sem icone (ex: botoes simbolicos ou muito estreitos): centraliza normalmente }
  TextR := BtnR;
  if FPressed then
    OffsetRect(TextR, 0, 1);

  if HasMultiLine then
  begin
    Flags := DT_CENTER or DT_VCENTER or DT_WORDBREAK or DT_NOPREFIX;
    DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), TextR, Flags or DT_CALCRECT);
    TextR.Left := BtnR.Left + 6;
    TextR.Right := BtnR.Right - 6;
    OffsetRect(TextR, 0, ((BtnR.Bottom - BtnR.Top) - (TextR.Bottom - TextR.Top)) div 2 - TextR.Top);
    if FPressed then OffsetRect(TextR, 0, 1);
    DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), TextR, DT_CENTER or DT_WORDBREAK or DT_NOPREFIX);
  end
  else
  begin
    Flags := DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX;
    DrawTextW(Canvas.Handle, PWideChar(WideCap), Length(WideCap), TextR, Flags);
  end;
end;

procedure TWebButton.SetCaption(const Value: string);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
    Invalidate;
  end;
end;

procedure TWebButton.SetDefault(const Value: Boolean);
begin
  if FDefault <> Value then
  begin
    FDefault := Value;
    Invalidate;
  end;
end;

procedure TWebButton.SetButtonStyle(const Value: TWebButtonStyle);
begin
  if FButtonStyle <> Value then
  begin
    FButtonStyle := Value;
    Invalidate;
  end;
end;

procedure TWebButton.SetCornerRadius(const Value: Integer);
begin
  if FCornerRadius <> Value then
  begin
    FCornerRadius := Value;
    Invalidate;
  end;
end;

procedure TWebButton.SetIconKind(const Value: TWebIconKind);
begin
  if FIconKind <> Value then
  begin
    FIconKind := Value;
    Invalidate;
  end;
end;

procedure TWebButton.SetIconStyle(const Value: TWebIconStyle);
begin
  if FIconStyle <> Value then
  begin
    FIconStyle := Value;
    Invalidate;
  end;
end;

procedure TWebButton.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  Invalidate;
end;

procedure TWebButton.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  FPressed := False;
  Invalidate;
end;

procedure TWebButton.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWebButton.CMFocusChanged(var Message: TCMFocusChanged);
begin
  inherited;
  FFocused := (Message.Sender = Self);
  Invalidate;
end;

procedure TWebButton.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  FFocused := True;
  Invalidate;
end;

procedure TWebButton.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FFocused := False;
  FPressed := False;
  Invalidate;
end;

procedure TWebButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and Enabled then
  begin
    if CanFocus then SetFocus;
    FPressed := True;
    Invalidate;
  end;
end;

procedure TWebButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FPressed := False;
  Invalidate;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TWebButton.Click;
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Self);
  if (Form <> nil) and (ModalResult <> mrNone) then
    Form.ModalResult := ModalResult;
  inherited Click;
end;

procedure TWebButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_SPACE) or (Key = VK_RETURN) then
  begin
    FPressed := True;
    Invalidate;
  end;
end;

procedure TWebButton.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUp(Key, Shift);
  if FPressed and ((Key = VK_SPACE) or (Key = VK_RETURN)) then
  begin
    FPressed := False;
    Invalidate;
    Click;
  end;
end;

procedure TWebButton.CMDialogKey(var Message: TCMDialogKey);
begin
  with Message do
    if (((CharCode = VK_RETURN) and FDefault) or
        ((CharCode = VK_ESCAPE) and FCancel)) and
       (KeyDataToShiftState(Message.KeyData) = []) and CanFocus and Visible and Enabled then
    begin
      Click;
      Result := 1;
    end
    else
      inherited;
end;

procedure TWebButton.CMDialogChar(var Message: TCMDialogChar);
begin
  with Message do
    if IsAccel(CharCode, FCaption) and CanFocus and Visible and Enabled then
    begin
      Click;
      Result := 1;
    end
    else
      inherited;
end;

procedure RemoverConflitoWebButton;
var
  ExistingClass: TPersistentClass;
begin
  ExistingClass := Classes.GetClass('TWebButton');
  while (ExistingClass <> nil) and (ExistingClass <> TWebButton) do
  begin
    Classes.UnregisterClass(ExistingClass);
    ExistingClass := Classes.GetClass('TWebButton');
  end;
  if Classes.GetClass('TWebButton') = nil then
    Classes.RegisterClass(TWebButton);
end;

procedure Register;
begin
  RemoverConflitoWebButton;
  RegisterComponents('Letras Web SaaS', [TWebButton]);
end;

initialization
  RemoverConflitoWebButton;

end.
