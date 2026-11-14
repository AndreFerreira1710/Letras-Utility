unit uWebDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  ExtCtrls, uWebButton, uWebIcons;

type
  TWebDialogKind = (wdkConfirm, wdkDanger, wdkWarning, wdkInfo, wdkSuccess);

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
  const ATextoCancelar: string = 'Cancelar'): TModalResult;

procedure WebAlerta(const AMensagem: string;
  const ATitulo: string = 'Aten'#231#227'o';
  ATipo: TWebDialogKind = wdkWarning);

procedure WebSucesso(const AMensagem: string;
  const ATitulo: string = 'Opera'#231#227'o Conclu'#237'da');

procedure WebErro(const AMensagem: string;
  const ATitulo: string = 'N'#227'o foi poss'#237'vel concluir');

implementation

uses Math, uFormAguarde;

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

function WebPerguntar3Opcoes(const ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar: string): TModalResult;
var
  Dlg: TFormWebDialog;
  AguardeAtivo: Boolean;
  TitAnt, SubAnt: string;
begin
  PausarAguardeSeAtivo(AguardeAtivo, TitAnt, SubAnt);
  try
    Dlg := TFormWebDialog.CreateNew(Application);
    try
      Dlg.MontarLayout(wdkWarning, ATitulo, AMensagem, ATextoSim, ATextoMeio, ATextoCancelar, 3);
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

end.
