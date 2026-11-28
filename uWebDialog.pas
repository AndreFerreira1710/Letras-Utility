unit uWebDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  ExtCtrls, uWebButton, uWebIcons;

type
  TWebDialogKind = (wdkConfirm, wdkDanger, wdkWarning, wdkInfo, wdkSuccess);

const
  CLR_PAL_BG           = $002A170F; { #0F172A }
  CLR_PAL_SURFACE      = $003B291E; { #1E293B }
  CLR_PAL_SURFACE_HOT  = $00493426; { #263449 }
  CLR_PAL_FOOTER       = $0020110B; { #0B1120 }
  CLR_PAL_BORDER       = $00554133; { #334155 }
  CLR_PAL_BORDER_HOVER = $00695547; { #475569 }
  CLR_PAL_SKY          = $00F8BD38; { #38BDF8 }
  CLR_PAL_SKY_BTN      = $00C78402; { #0284C7 }
  CLR_PAL_SKY_BADGE_BG = $006E4A0C; { #0C4A6E }
  CLR_PAL_TXT_MAIN     = $00FCFAF8; { #F8FAFC }
  CLR_PAL_TXT_BODY     = $00E1D5CB; { #CBD5E1 }
  CLR_PAL_TXT_MUTED    = $00B8A394; { #94A3B8 }
  CLR_PAL_TXT_DIM      = $008B7464; { #64748B }

type
  TDarkPaletteEdit = class(TEdit)
  private
    FPlaceholder: string;
    procedure SetPlaceholder(const Value: string);
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    procedure Change; override;
    procedure KeyPress(var Key: Char); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
  end;

  TFormWebInputDialog = class(TForm)
  private
    FTitulo: string;
    FPrompt: string;
    FShortcutHint: string;
    FIcon: TWebIconKind;
    FHeaderHeight: Integer;
    FFooterHeight: Integer;
    FInputRect: TRect;
    FEscRect: TRect;
    FEscHot: Boolean;
    FInputFocused: Boolean;
    FEdtValor: TDarkPaletteEdit;
    FBtnOk: TWebButton;
    FBtnCancel: TWebButton;
    procedure BtnClickHandler(Sender: TObject);
    procedure EdtEnterHandler(Sender: TObject);
    procedure EdtExitHandler(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoShow; override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure MontarLayout(const ATitulo, APrompt, AValorInicial: string;
      AIcon: TWebIconKind; const AConfirmCaption, AShortcutHint, APlaceholder: string);
    property EditValor: TDarkPaletteEdit read FEdtValor;
  end;

  TFormWebDialog = class(TForm)
  private
    FKind: TWebDialogKind;
    FTitulo: string;
    FMensagem: string;
    FFooterHeight: Integer;
    FBtnPrimary: TWebButton;
    FBtnMid: TWebButton;
    FBtnCancel: TWebButton;
    procedure BtnClickHandler(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure AplicarRegiaoArredondada;
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure MontarLayout(AKind: TWebDialogKind; const ATitulo, AMensagem: string;
      const ATxtPrimary, ATxtMid, ATxtCancel: string; AModoBotoes: Integer);
  end;

function WebConfirmar(const ATitulo, AMensagem: string;
  const ATextoSim: string = 'Sim, Confirmar';
  const ATextoNao: string = 'Cancelar';
  ATipo: TWebDialogKind = wdkConfirm): Boolean;

function WebConfirmarExclusao(const ATitulo, AMensagem: string;
  const ATextoSim: string = 'Sim, Excluir';
  const ATextoNao: string = 'Cancelar'): Boolean;

function WebPerguntar3Opcoes(const ATitulo, AMensagem: string;
  const ATextoSim: string = 'Substituir Tudo';
  const ATextoMeio: string = 'Adicionar ao Final';
  const ATextoCancelar: string = 'Cancelar';
  ATipo: TWebDialogKind = wdkWarning): TModalResult;

procedure WebAlerta(const AMensagem: string;
  const ATitulo: string = 'Aten'#231#227'o';
  ATipo: TWebDialogKind = wdkWarning);

procedure WebSucesso(const AMensagem: string;
  const ATitulo: string = 'Opera'#231#227'o Conclu'#237'da');

procedure WebErro(const AMensagem: string;
  const ATitulo: string = 'N'#227'o foi poss'#237'vel concluir');

function WebInputQuery(const ATitulo, APrompt: string; var AValor: string;
  AIcon: TWebIconKind = wikEdit; const AConfirmCaption: string = 'Confirmar';
  const AShortcutHint: string = ''; const APlaceholder: string = ''): Boolean;

procedure AplicarRegiaoArredondadaForm(AForm: TForm; ARadiusEllipse: Integer = 24);

procedure AplicarScrollbarEscura(AWnd: HWND);

procedure DesenharMolduraPalette(ACanvas: TCanvas; AWidth, AHeight,
  AHeaderHeight, AFooterHeight: Integer; const ATitulo, ASubtitulo,
  AShortcutHint: string; AIcon: TWebIconKind; AEscHot: Boolean;
  out AEscRect: TRect);

procedure DesenharContainerInputPalette(ACanvas: TCanvas; const ARect: TRect;
  AFocused: Boolean; AIcon: TWebIconKind = wikSearch);

implementation

uses Math, uFormAguarde, uWebInput;

procedure PausarAguardeSeAtivo(out EstavaAtivo: Boolean; out ATitulo, ASubtitulo: string);
begin
  EstavaAtivo := (FormAguarde <> nil) and FormAguarde.Visible;
  if EstavaAtivo then
  begin
    ATitulo := FormAguarde.Titulo;
    ASubtitulo := FormAguarde.Subtitulo;
    ExibirAguarde(False);
  end
  else
  begin
    ATitulo := '';
    ASubtitulo := '';
  end;
end;

procedure RestaurarAguardeSePausado(EstavaAtivo: Boolean; const ATitulo, ASubtitulo: string);
begin
  if EstavaAtivo then
    ExibirAguarde(True, ATitulo, ASubtitulo);
end;

function WebConfirmar(const ATitulo, AMensagem, ATextoSim, ATextoNao: string;
  ATipo: TWebDialogKind): Boolean;
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(ATipo, ATitulo, AMensagem, ATextoSim, '', ATextoNao, 2);
      Result := (Dlg.ShowModal = mrYes);
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

function WebConfirmarExclusao(const ATitulo, AMensagem, ATextoSim, ATextoNao: string): Boolean;
begin
  Result := WebConfirmar(ATitulo, AMensagem, ATextoSim, ATextoNao, wdkDanger);
end;

function WebPerguntar3Opcoes(const ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar: string;
  ATipo: TWebDialogKind): TModalResult;
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(ATipo, ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar, 3);
      Result := Dlg.ShowModal;
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

procedure WebAlerta(const AMensagem, ATitulo: string; ATipo: TWebDialogKind);
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(ATipo, ATitulo, AMensagem, 'Entendi', '', '', 1);
      Dlg.ShowModal;
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

procedure WebSucesso(const AMensagem, ATitulo: string);
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(wdkSuccess, ATitulo, AMensagem, 'OK, Fechar', '', '', 1);
      Dlg.ShowModal;
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

procedure WebErro(const AMensagem, ATitulo: string);
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(wdkDanger, ATitulo, AMensagem, 'Fechar', '', '', 1);
      Dlg.ShowModal;
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

{ TFormWebDialog }

constructor TFormWebDialog.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Position := poScreenCenter;
  KeyPreview := True;
  DoubleBuffered := True;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Width := 468;
  Height := 196;
  FFooterHeight := 58;
end;

procedure TFormWebDialog.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WindowClass.style := Params.WindowClass.style or CS_DROPSHADOW;
end;

procedure TFormWebDialog.AplicarRegiaoArredondada;
var
  Rgn: HRGN;
begin
  if HandleAllocated then
  begin
    Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, 14, 14);
    SetWindowRgn(Handle, Rgn, True);
  end;
end;

procedure TFormWebDialog.BtnClickHandler(Sender: TObject);
begin
  if Sender is TWebButton then
    ModalResult := TWebButton(Sender).ModalResult;
end;

procedure TFormWebDialog.MontarLayout(AKind: TWebDialogKind;
  const ATitulo, AMensagem, ATxtPrimary, ATxtMid, ATxtCancel: string;
  AModoBotoes: Integer);
var
  CalcR: TRect;
  MsgH, BodyH, BtnTop, CurRight, WPrimary, WMid, WCancel: Integer;
begin
  FKind := AKind;
  FTitulo := ATitulo;
  FMensagem := AMensagem;

  if AModoBotoes = 3 then
    Width := 516
  else
    Width := 464;

  // Mede a altura real do texto da mensagem com quebra de linha
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 9;
  Canvas.Font.Style := [];
  CalcR := Rect(0, 0, Width - 104, 10);
  DrawText(Canvas.Handle, PChar(FMensagem), -1, CalcR, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  MsgH := CalcR.Bottom - CalcR.Top;

  BodyH := Max(98, 52 + MsgH + 24);
  Height := BodyH + FFooterHeight;

  AplicarRegiaoArredondada;

  BtnTop := Height - FFooterHeight + 12;
  CurRight := Width - 20;

  Canvas.Font.Style := [fsBold];
  WPrimary := Max(118, Canvas.TextWidth(ATxtPrimary) + 48);

  // Botao Primario (a direita)
  FBtnPrimary := TWebButton.Create(Self);
  FBtnPrimary.Parent := Self;
  FBtnPrimary.Caption := ATxtPrimary;
  FBtnPrimary.Width := WPrimary;
  FBtnPrimary.Height := 34;
  FBtnPrimary.Top := BtnTop;
  FBtnPrimary.Left := CurRight - WPrimary;
  FBtnPrimary.Default := True;
  FBtnPrimary.OnClick := BtnClickHandler;

  if AKind = wdkDanger then
    FBtnPrimary.ButtonStyle := wbsDanger
  else
    FBtnPrimary.ButtonStyle := wbsPrimary;

  if AModoBotoes = 1 then
    FBtnPrimary.ModalResult := mrOk
  else
    FBtnPrimary.ModalResult := mrYes;

  CurRight := FBtnPrimary.Left - 10;

  // Botao Intermediario (3 opcoes - ex: Adicionar ao Final)
  if AModoBotoes = 3 then
  begin
    WMid := Max(134, Canvas.TextWidth(ATxtMid) + 46);
    FBtnMid := TWebButton.Create(Self);
    FBtnMid.Parent := Self;
    FBtnMid.Caption := ATxtMid;
    FBtnMid.Width := WMid;
    FBtnMid.Height := 34;
    FBtnMid.Top := BtnTop;
    FBtnMid.Left := CurRight - WMid;
    FBtnMid.ButtonStyle := wbsSuccess;
    FBtnMid.ModalResult := mrNo;
    FBtnMid.OnClick := BtnClickHandler;
    CurRight := FBtnMid.Left - 10;
  end;

  // Botao Secundario / Cancelar (a esquerda dos botoes de acao)
  if AModoBotoes >= 2 then
  begin
    Canvas.Font.Style := [];
    WCancel := Max(104, Canvas.TextWidth(ATxtCancel) + 46);
    FBtnCancel := TWebButton.Create(Self);
    FBtnCancel.Parent := Self;
    FBtnCancel.Caption := ATxtCancel;
    FBtnCancel.Width := WCancel;
    FBtnCancel.Height := 34;
    FBtnCancel.Top := BtnTop;
    FBtnCancel.Left := CurRight - WCancel;
    FBtnCancel.ButtonStyle := wbsSecondary;
    FBtnCancel.Cancel := True;
    if AModoBotoes = 2 then
      FBtnCancel.ModalResult := mrNo
    else
      FBtnCancel.ModalResult := mrCancel;
    FBtnCancel.OnClick := BtnClickHandler;
  end;
end;

procedure TFormWebDialog.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFormWebDialog.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if (Button = mbLeft) and (Y < Height - FFooterHeight) then
  begin
    ReleaseCapture;
    Perform(WM_SYSCOMMAND, $F012, 0);
  end;
end;

procedure TFormWebDialog.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    if FBtnCancel <> nil then
      ModalResult := FBtnCancel.ModalResult
    else
      ModalResult := mrCancel;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if FBtnPrimary <> nil then
      ModalResult := FBtnPrimary.ModalResult;
  end
  else if (FBtnCancel <> nil) and (FBtnMid = nil) then
  begin
    if Key in [Ord('S'), Ord('Y')] then
    begin
      Key := 0;
      ModalResult := mrYes;
    end
    else if Key = Ord('N') then
    begin
      Key := 0;
      ModalResult := mrNo;
    end;
  end;
end;

procedure TFormWebDialog.Paint;
var
  R, FooterR, IconCircle, IconInnerR, MsgRect: TRect;
  CircleBg, CircleBorder, IconCol: TColor;
  IconKind: TWebIconKind;
begin
  R := ClientRect;

  // 1. Corpo superior branco puro
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := CLR_CARD_BG;
  Canvas.FillRect(R);

  // 2. Rodape cinza claro (#F8FAFC) com linha divisoria (#E2E8F0)
  FooterR := Rect(1, Height - FFooterHeight, Width - 1, Height - 1);
  Canvas.Brush.Color := CLR_APP_BG;
  Canvas.FillRect(FooterR);

  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := 1;
  Canvas.Pen.Color := CLR_BORDA_CARD;
  Canvas.MoveTo(1, Height - FFooterHeight);
  Canvas.LineTo(Width - 1, Height - FFooterHeight);

  // 3. Configura cores semanticas e icone Duotone a esquerda (3A)
  case FKind of
    wdkDanger:
      begin
        CircleBg     := $00F2F2FE; // #FEF2F2 (Red 50)
        CircleBorder := $00CACAFE; // #FECACA (Red 200)
        IconCol      := CLR_PERIGO; // #DC2626
        IconKind     := wikAlertOctagon;
      end;
    wdkWarning:
      begin
        CircleBg     := $00EBFAFF; // #FFFBEB (Amber 50)
        CircleBorder := $008AE6FD; // #FDE68A (Amber 200)
        IconCol      := CLR_AVISO;  // #D97706
        IconKind     := wikAlertTriangle;
      end;
    wdkSuccess:
      begin
        CircleBg     := $00F5FDEC; // #ECFDF5 (Emerald 50)
        CircleBorder := $00D0F3A7; // #A7F3D0 (Emerald 200)
        IconCol      := CLR_SUCESSO; // #059669
        IconKind     := wikCheckCircle;
      end;
    wdkInfo:
      begin
        CircleBg     := $00FFF6EF; // #EFF6FF (Blue 50)
        CircleBorder := $00FEDBBF; // #BFDBFE (Blue 200)
        IconCol      := CLR_PRIMARIA; // #2563EB
        IconKind     := wikInfoCircle;
      end;
  else
    begin
      CircleBg     := $00FFF6EF; // #EFF6FF (Blue 50)
      CircleBorder := $00FEDBBF; // #BFDBFE (Blue 200)
      IconCol      := CLR_PRIMARIA; // #2563EB
      IconKind     := wikHelpCircle;
    end;
  end;

  IconCircle := Rect(22, 22, 66, 66);
  DrawSmoothRoundRect(Canvas, IconCircle, 22, CircleBg, CircleBorder, 1);
  IconInnerR := Rect(IconCircle.Left + 11, IconCircle.Top + 11,
    IconCircle.Right - 11, IconCircle.Bottom - 11);
  DrawWebIcon(Canvas, IconInnerR, IconKind, IconCol, False, wisDuotone);

  // 4. Titulo do Card (#0F172A)
  SetBkMode(Canvas.Handle, TRANSPARENT);
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 11;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := CLR_TXT_TITULO;
  Canvas.TextOut(80, 22, FTitulo);

  // 5. Mensagem descritiva (#334155)
  Canvas.Font.Size := 9;
  Canvas.Font.Style := [];
  Canvas.Font.Color := CLR_TXT_CORPO;
  MsgRect := Rect(80, 48, Width - 22, Height - FFooterHeight - 12);
  DrawText(Canvas.Handle, PChar(FMensagem), -1, MsgRect, DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);

  // 6. Borda arredondada externa do Card
  DrawSmoothRoundRect(Canvas, R, 7, clNone, $00D5C5B8, 1);
end;

{ Helpers compartilhados Command Palette Dark (Opcao 4) }

procedure AplicarRegiaoArredondadaForm(AForm: TForm; ARadiusEllipse: Integer);
var
  Rgn: HRGN;
begin
  if (AForm <> nil) and AForm.HandleAllocated then
  begin
    Rgn := CreateRoundRectRgn(0, 0, AForm.Width + 1, AForm.Height + 1,
      ARadiusEllipse, ARadiusEllipse);
    SetWindowRgn(AForm.Handle, Rgn, True);
  end;
end;

procedure AplicarScrollbarEscura(AWnd: HWND);
type
  TSetWindowTheme = function(hwnd: HWND; pszSubAppName, pszSubIdList: PWideChar): HRESULT; stdcall;
var
  Lib: HMODULE;
  Fn: TSetWindowTheme;
begin
  if AWnd = 0 then Exit;
  Lib := GetModuleHandle('uxtheme.dll');
  if Lib = 0 then
    Lib := LoadLibrary('uxtheme.dll');
  if Lib <> 0 then
  begin
    @Fn := GetProcAddress(Lib, 'SetWindowTheme');
    if Assigned(Fn) then
      Fn(AWnd, 'DarkMode_Explorer', nil);
  end;
end;

procedure DesenharMolduraPalette(ACanvas: TCanvas; AWidth, AHeight,
  AHeaderHeight, AFooterHeight: Integer; const ATitulo, ASubtitulo,
  AShortcutHint: string; AIcon: TWebIconKind; AEscHot: Boolean;
  out AEscRect: TRect);
var
  R, FooterR, IconBox, IconInnerR, ScRect, TextR: TRect;
  EscFill, EscBorder, EscTxt: TColor;
  RightBound, BadgeW: Integer;
begin
  R := Rect(0, 0, AWidth, AHeight);

  { 1. Superficie principal #0F172A }
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := CLR_PAL_BG;
  ACanvas.FillRect(R);

  { 2. Rodape escuro #0B1120 com linha superior #1E293B }
  FooterR := Rect(1, AHeight - AFooterHeight, AWidth - 1, AHeight - 1);
  ACanvas.Brush.Color := CLR_PAL_FOOTER;
  ACanvas.FillRect(FooterR);

  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := CLR_PAL_SURFACE;
  ACanvas.MoveTo(1, AHeight - AFooterHeight);
  ACanvas.LineTo(AWidth - 1, AHeight - AFooterHeight);

  { 3. Chip do icone no cabecalho (#1E293B / #334155 / #38BDF8) }
  IconBox := Rect(18, 12, 52, 46);
  DrawSmoothRoundRect(ACanvas, IconBox, 8, CLR_PAL_SURFACE, CLR_PAL_BORDER, 1);
  IconInnerR := Rect(IconBox.Left + 8, IconBox.Top + 8, IconBox.Right - 8, IconBox.Bottom - 8);
  DrawWebIcon(ACanvas, IconInnerR, AIcon, CLR_PAL_SKY, False, wisDuotone);

  { 4. Pill clicavel [ESC] no canto direito do cabecalho }
  AEscRect := Rect(AWidth - 54, 17, AWidth - 18, 41);
  if AEscHot then
  begin
    EscFill := CLR_PAL_SURFACE_HOT;
    EscBorder := CLR_PAL_SKY;
    EscTxt := CLR_PAL_TXT_MAIN;
  end
  else
  begin
    EscFill := CLR_PAL_SURFACE;
    EscBorder := CLR_PAL_BORDER;
    EscTxt := CLR_PAL_TXT_MUTED;
  end;
  DrawSmoothRoundRect(ACanvas, AEscRect, 6, EscFill, EscBorder, 1);

  SetBkMode(ACanvas.Handle, TRANSPARENT);
  ACanvas.Font.Name := ObterNomeFonte;
  ACanvas.Font.Size := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := EscTxt;
  DrawText(ACanvas.Handle, 'ESC', 3, AEscRect,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  RightBound := AEscRect.Left - 10;

  { 5. Pill opcional de atalho (ex: Ctrl+F, Ctrl+G) }
  if AShortcutHint <> '' then
  begin
    BadgeW := Min(110, Max(44, ACanvas.TextWidth(AShortcutHint) + 16));
    ScRect := Rect(AEscRect.Left - 8 - BadgeW, 17, AEscRect.Left - 8, 41);
    DrawSmoothRoundRect(ACanvas, ScRect, 6, CLR_PAL_SKY_BADGE_BG, CLR_PAL_SKY_BTN, 1);
    ACanvas.Font.Color := CLR_PAL_SKY;
    DrawText(ACanvas.Handle, PChar(AShortcutHint), -1, ScRect,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    RightBound := ScRect.Left - 10;
  end;

  { 6. Titulo e subtitulo do cabecalho }
  ACanvas.Font.Name := ObterNomeFonte;
  if ASubtitulo <> '' then
  begin
    ACanvas.Font.Size := 11;
    ACanvas.Font.Style := [fsBold];
    ACanvas.Font.Color := CLR_PAL_TXT_MAIN;
    TextR := Rect(64, 10, RightBound, 30);
    DrawText(ACanvas.Handle, PChar(ATitulo), -1, TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

    ACanvas.Font.Size := 8;
    ACanvas.Font.Style := [];
    ACanvas.Font.Color := CLR_PAL_TXT_MUTED;
    TextR := Rect(64, 30, RightBound, 46);
    DrawText(ACanvas.Handle, PChar(ASubtitulo), -1, TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end
  else
  begin
    ACanvas.Font.Size := 11;
    ACanvas.Font.Style := [fsBold];
    ACanvas.Font.Color := CLR_PAL_TXT_MAIN;
    TextR := Rect(64, 14, RightBound, AHeaderHeight - 14);
    DrawText(ACanvas.Handle, PChar(ATitulo), -1, TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end;

  { 7. Divisoria sutil abaixo do cabecalho }
  ACanvas.Pen.Color := CLR_PAL_SURFACE;
  ACanvas.MoveTo(1, AHeaderHeight - 1);
  ACanvas.LineTo(AWidth - 1, AHeaderHeight - 1);

  { 8. Borda externa do shell Command Palette (#334155) }
  DrawSmoothRoundRect(ACanvas, R, 12, clNone, CLR_PAL_BORDER, 1);
end;

procedure DesenharContainerInputPalette(ACanvas: TCanvas; const ARect: TRect;
  AFocused: Boolean; AIcon: TWebIconKind);
var
  BorderCol, IconCol: TColor;
  IconR: TRect;
  CenterY: Integer;
begin
  if AFocused then
  begin
    BorderCol := CLR_PAL_SKY;
    IconCol := CLR_PAL_SKY;
  end
  else
  begin
    BorderCol := CLR_PAL_BORDER;
    IconCol := CLR_PAL_TXT_DIM;
  end;

  DrawSmoothRoundRect(ACanvas, ARect, 8, CLR_PAL_SURFACE, BorderCol, 1);

  CenterY := (ARect.Top + ARect.Bottom) div 2;
  IconR := Rect(ARect.Left + 11, CenterY - 8, ARect.Left + 27, CenterY + 8);
  DrawWebIcon(ACanvas, IconR, AIcon, IconCol, False, wisLinear);
end;

{ TDarkPaletteEdit }

constructor TDarkPaletteEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BorderStyle := bsNone;
  Ctl3D := False;
  ParentCtl3D := False;
  Color := CLR_PAL_SURFACE;
  Font.Name := ObterNomeFonte;
  Font.Size := 10;
  Font.Color := CLR_PAL_TXT_MAIN;
end;

procedure TDarkPaletteEdit.SetPlaceholder(const Value: string);
begin
  if FPlaceholder <> Value then
  begin
    FPlaceholder := Value;
    Invalidate;
  end;
end;

procedure TDarkPaletteEdit.Change;
begin
  inherited;
  Invalidate;
end;

procedure TDarkPaletteEdit.KeyPress(var Key: Char);
begin
  if Key in [#13, #27] then
    Key := #0;
  inherited KeyPress(Key);
end;

procedure TDarkPaletteEdit.WMPaint(var Message: TWMPaint);
var
  DC: HDC;
  R: TRect;
  OldFont: HGDIOBJ;
  OldMode: Integer;
begin
  inherited;
  if (Text = '') and (FPlaceholder <> '') then
  begin
    DC := GetDC(Handle);
    if DC <> 0 then
    try
      R := ClientRect;
      Inc(R.Left, 2);
      Dec(R.Right, 2);
      OldFont := SelectObject(DC, Font.Handle);
      SetTextColor(DC, ColorToRGB(CLR_PAL_TXT_DIM));
      OldMode := SetBkMode(DC, TRANSPARENT);
      DrawText(DC, PChar(FPlaceholder), -1, R,
        DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX or DT_END_ELLIPSIS);
      SetBkMode(DC, OldMode);
      SelectObject(DC, OldFont);
    finally
      ReleaseDC(Handle, DC);
    end;
  end;
end;

{ TFormWebInputDialog }

function WebInputQuery(const ATitulo, APrompt: string; var AValor: string;
  AIcon: TWebIconKind; const AConfirmCaption, AShortcutHint,
  APlaceholder: string): Boolean;
var
  Dlg: TFormWebInputDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  Result := False;
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebInputDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(ATitulo, APrompt, AValor, AIcon,
        AConfirmCaption, AShortcutHint, APlaceholder);
      if Dlg.ShowModal = mrOk then
      begin
        AValor := Dlg.EditValor.Text;
        Result := True;
      end;
    finally
      Dlg.Free;
    end;
  finally
    RestaurarAguardeSePausado(AguardeAtivo, TitAnt, SubAnt);
  end;
end;

constructor TFormWebInputDialog.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Position := poScreenCenter;
  KeyPreview := True;
  DoubleBuffered := True;
  Color := CLR_PAL_FOOTER;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Width := 496;
  Height := 224;
  FHeaderHeight := 58;
  FFooterHeight := 58;
  FIcon := wikEdit;
end;

procedure TFormWebInputDialog.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WindowClass.style := Params.WindowClass.style or CS_DROPSHADOW;
end;

procedure TFormWebInputDialog.BtnClickHandler(Sender: TObject);
begin
  if Sender is TWebButton then
    ModalResult := TWebButton(Sender).ModalResult;
end;

procedure TFormWebInputDialog.EdtEnterHandler(Sender: TObject);
begin
  FInputFocused := True;
  Invalidate;
end;

procedure TFormWebInputDialog.EdtExitHandler(Sender: TObject);
begin
  FInputFocused := False;
  Invalidate;
end;

procedure TFormWebInputDialog.MontarLayout(const ATitulo, APrompt, AValorInicial: string;
  AIcon: TWebIconKind; const AConfirmCaption, AShortcutHint, APlaceholder: string);
var
  CalcR: TRect;
  PromptH, InputTop, BtnTop, WOk, WCancel: Integer;
  EffConfirm, EffPlaceholder: string;
begin
  FTitulo := ATitulo;
  FPrompt := Trim(APrompt);
  FShortcutHint := Trim(AShortcutHint);
  FIcon := AIcon;

  EffConfirm := Trim(AConfirmCaption);
  if EffConfirm = '' then
    EffConfirm := 'Confirmar';

  EffPlaceholder := Trim(APlaceholder);
  if EffPlaceholder = '' then
    EffPlaceholder := 'Digite o valor desejado...';

  Width := 496;
  FHeaderHeight := 58;
  FFooterHeight := 58;

  if FPrompt <> '' then
  begin
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Font.Size := 9;
    Canvas.Font.Style := [];
    CalcR := Rect(0, 0, Width - 40, 0);
    DrawText(Canvas.Handle, PChar(FPrompt), -1, CalcR,
      DT_LEFT or DT_TOP or DT_WORDBREAK or DT_CALCRECT or DT_NOPREFIX);
    PromptH := Max(18, CalcR.Bottom);
    InputTop := FHeaderHeight + 16 + PromptH + 10;
  end
  else
    InputTop := FHeaderHeight + 18;

  FInputRect := Rect(20, InputTop, Width - 20, InputTop + 40);
  Height := FInputRect.Bottom + 22 + FFooterHeight;

  FEdtValor := TDarkPaletteEdit.Create(Self);
  FEdtValor.Parent := Self;
  FEdtValor.SetBounds(FInputRect.Left + 36, FInputRect.Top + 11,
    (FInputRect.Right - FInputRect.Left) - 48, 18);
  FEdtValor.Text := AValorInicial;
  FEdtValor.Placeholder := EffPlaceholder;
  FEdtValor.TabOrder := 0;
  FEdtValor.OnEnter := EdtEnterHandler;
  FEdtValor.OnExit := EdtExitHandler;

  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 9;
  Canvas.Font.Style := [fsBold];
  WOk := Max(112, Canvas.TextWidth(EffConfirm) + 38);
  WCancel := 96;
  BtnTop := Height - FFooterHeight + 12;

  FBtnOk := TWebButton.Create(Self);
  FBtnOk.Parent := Self;
  FBtnOk.Caption := EffConfirm;
  FBtnOk.Width := WOk;
  FBtnOk.Height := 34;
  FBtnOk.Top := BtnTop;
  FBtnOk.Left := Width - 18 - WOk;
  FBtnOk.ButtonStyle := wbsSky;
  FBtnOk.CornerRadius := 8;
  FBtnOk.Default := True;
  FBtnOk.ModalResult := mrOk;
  FBtnOk.TabOrder := 1;
  FBtnOk.OnClick := BtnClickHandler;

  FBtnCancel := TWebButton.Create(Self);
  FBtnCancel.Parent := Self;
  FBtnCancel.Caption := 'Cancelar';
  FBtnCancel.Width := WCancel;
  FBtnCancel.Height := 34;
  FBtnCancel.Top := BtnTop;
  FBtnCancel.Left := FBtnOk.Left - 10 - WCancel;
  FBtnCancel.ButtonStyle := wbsDarkSlate;
  FBtnCancel.CornerRadius := 8;
  FBtnCancel.Cancel := True;
  FBtnCancel.ModalResult := mrCancel;
  FBtnCancel.TabOrder := 2;
  FBtnCancel.OnClick := BtnClickHandler;

  FInputFocused := True;
  AplicarRegiaoArredondadaForm(Self, 24);
end;

procedure TFormWebInputDialog.DoShow;
begin
  inherited;
  AplicarRegiaoArredondadaForm(Self, 24);
  if (FEdtValor <> nil) and FEdtValor.CanFocus then
  begin
    FEdtValor.SetFocus;
    FEdtValor.SelectAll;
  end;
end;

procedure TFormWebInputDialog.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFormWebInputDialog.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FEscHot then
  begin
    FEscHot := False;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFormWebInputDialog.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Hot: Boolean;
begin
  inherited;
  Hot := PtInRect(FEscRect, Point(X, Y));
  if Hot <> FEscHot then
  begin
    FEscHot := Hot;
    if FEscHot then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFormWebInputDialog.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if Button <> mbLeft then Exit;
  if PtInRect(FEscRect, Point(X, Y)) then
  begin
    ModalResult := mrCancel;
    Exit;
  end;
  if PtInRect(FInputRect, Point(X, Y)) then
  begin
    if (FEdtValor <> nil) and FEdtValor.CanFocus then
      FEdtValor.SetFocus;
    Exit;
  end;
  if Y < Height - FFooterHeight then
  begin
    ReleaseCapture;
    Perform(WM_SYSCOMMAND, $F012, 0);
  end;
end;

procedure TFormWebInputDialog.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    ModalResult := mrOk;
  end;
end;

procedure TFormWebInputDialog.Paint;
var
  PromptR, HintR: TRect;
begin
  DesenharMolduraPalette(Canvas, Width, Height, FHeaderHeight, FFooterHeight,
    FTitulo, 'Entrada r'#225'pida', FShortcutHint, FIcon, FEscHot, FEscRect);

  SetBkMode(Canvas.Handle, TRANSPARENT);
  Canvas.Font.Name := ObterNomeFonte;

  if FPrompt <> '' then
  begin
    Canvas.Font.Size := 9;
    Canvas.Font.Style := [];
    Canvas.Font.Color := CLR_PAL_TXT_BODY;
    PromptR := Rect(20, FHeaderHeight + 16, Width - 20, FInputRect.Top - 8);
    DrawText(Canvas.Handle, PChar(FPrompt), -1, PromptR,
      DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
  end;

  DesenharContainerInputPalette(Canvas, FInputRect, FInputFocused, FIcon);

  { Dica de atalho no rodape esquerdo }
  Canvas.Font.Size := 8;
  Canvas.Font.Style := [];
  Canvas.Font.Color := CLR_PAL_TXT_DIM;
  HintR := Rect(20, Height - FFooterHeight, FBtnCancel.Left - 12, Height);
  DrawText(Canvas.Handle, 'Enter confirmar  '#183'  Esc cancelar', -1, HintR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

function PromptHookParaWebInput(const ATitulo, APrompt, APlaceholder,
  AConfirmCaption, AShortcutHint: string; var AValor: string): Boolean;
var
  Icone: TWebIconKind;
begin
  if AShortcutHint = 'Ctrl+G' then
    Icone := wikDocText
  else
    Icone := wikSearch;
  Result := WebInputQuery(ATitulo, APrompt, AValor, Icone,
    AConfirmCaption, AShortcutHint, APlaceholder);
end;

function ChoiceHookParaWebInput(const ATitulo, AMensagem,
  ATextoSim, ATextoMeio, ATextoCancelar: string): TModalResult;
begin
  Result := WebPerguntar3Opcoes(ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar);
end;

initialization
  uWebInput.WebInputPromptHook := PromptHookParaWebInput;
  uWebInput.WebInputChoiceHook := ChoiceHookParaWebInput;

finalization
  uWebInput.WebInputPromptHook := nil;
  uWebInput.WebInputChoiceHook := nil;

end.
