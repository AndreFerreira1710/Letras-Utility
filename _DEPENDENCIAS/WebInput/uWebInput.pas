unit uWebInput;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls,
  Clipbrd, IB_Components, IB_Controls, uWebButton, uWebIcons, Dialogs;

type
  TMultiCursorStatusEvent = procedure(Sender: TObject; AAtivo: Boolean;
    AQtdOcorrencias: Integer; const APalavra: string) of object;

  TExpandirPrefixoSnippetEvent = procedure(Sender: TObject; const APrefixo: string;
    var AConteudoSnippet: string; var AExpandir: Boolean) of object;

  TWebEditKind = (
    wekAuto,
    wekText,
    wekSearch,
    wekPassword,
    wekUser,
    wekNumber
  );

  TWebEdit = class(StdCtrls.TEdit)
  private
    FHot: Boolean;
    FHotRightBtn: Boolean;
    FSwallowUp: Boolean;
    FWasEmpty: Boolean;
    FRevealPassword: Boolean;
    FOrigPasswordChar: Char;
    FCurLeftMargin: Integer;
    FCurRightMargin: Integer;
    FEditKind: TWebEditKind;
    FPlaceholder: string;
    FShortcutBadge: string;
    FShowClearButton: Boolean;
    procedure SetEditKind(Value: TWebEditKind);
    procedure SetPlaceholder(const Value: string);
    procedure SetShortcutBadge(const Value: string);
    procedure SetShowClearButton(Value: Boolean);
    function ResolveEditKind: TWebEditKind;
    function ResolvePlaceholder: string;
    function ResolveShortcutBadge: string;
    function HasLeftIcon: Boolean;
    function RightActionKind: Integer;
    function GetRightButtonRect(const AClientR: TRect): TRect;
    procedure UpdateMargins;
    procedure PaintFlatBorder;
    procedure PaintClientDecorations(ATargetDC: HDC = 0);
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMPrintClient(var Message: TMessage); message WM_PRINTCLIENT;
    procedure WMSetText(var Message: TWMSetText); message WM_SETTEXT;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonUp(var Message: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMMouseMove(var Message: TWMMouseMove); message WM_MOUSEMOVE;
    procedure WMSetCursor(var Message: TWMSetCursor); message WM_SETCURSOR;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property EditKind: TWebEditKind read FEditKind write SetEditKind default wekAuto;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property ShortcutBadge: string read FShortcutBadge write SetShortcutBadge;
    property ShowClearButton: Boolean read FShowClearButton write SetShowClearButton default True;
  end;

  TWebMemo = class(StdCtrls.TMemo)
  private
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

  TWebComboBox = class(StdCtrls.TComboBox)
  private
    FHot: Boolean;
    FDroppedDown: Boolean;
    FTargetHeight: Integer;
    procedure PaintModernCombo;
    procedure PaintModernComboToDC(ADC: HDC);
    procedure UpdateDropDownWidth;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMNCPaint(var Message: TWMNCPaint); message WM_NCPAINT;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure CNCommand(var Message: TWMCommand); message CN_COMMAND;
    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TWebIBEdit = class(IB_Controls.TIB_Edit)
  private
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

  TWebIBMemo = class(IB_Controls.TIB_Memo)
  private
    FOcorrencias: array of TPoint; // X = StartPos (0-based), Y = Length
    FPalavraOriginal: string;
    FSubstituindoMulti: Boolean;
    FSuprimirProximoKeyPress: Boolean;
    FTextoUltimaBusca: string;
    FOnMultiCursorChange: TMultiCursorStatusEvent;
    FOnExpandirPrefixo: TExpandirPrefixoSnippetEvent;
    procedure GarantirEdicaoDataset;
    procedure NotificarMultiCursor;
    procedure OrdenarOcorrencias;
    function OcorrenciaJaExiste(AStartPos: Integer): Boolean;
    procedure ExtrairPalavraNoCursor(out AStartPos, ALen: Integer; out APalavra: string);
    procedure ExecutarCtrlD;
    procedure DesfazerUltimoCursor;
    procedure ExecutarSelecionarTodasOcorrencias;
    procedure AplicarTextoMultiCursor(const ANovoTexto: string; AModo: Integer);
    procedure MoverLinhaAtual(ADirecao: Integer);
    procedure DuplicarLinhaAtual(ADirecao: Integer);
    procedure ExcluirLinhaAtual;
    procedure SelecionarLinhaAtual;
    procedure CopiarLinhaAtual;
    procedure InserirLinhaAcimaOuAbaixo(AAcima: Boolean);
    procedure AlternarMarcadorLinha;
    function TentarExpandirSnippetNoTab: Boolean;
    procedure IndentarOuDesindentarLinha(ADesindentar: Boolean);
    procedure ExcluirPalavraAEsquerda;
    procedure ExcluirPalavraADireita;
    procedure TransformarCaixaTexto(AModo: Integer);
    procedure AlternarNegritoMarkdown;
    procedure JuntarLinhas;
    procedure SmartHome(ASelect: Boolean);
    procedure EnvolverSelecao(AOpen, AClose: Char);
    procedure LocalizarTexto(ANovoPrompt: Boolean; ADirecao: Integer);
    procedure IrParaLinha;
    procedure PularParaDelimitadorCorrespondente;
    procedure DesenharOverlayMultiCursor;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    procedure CNKeyDown(var Message: TWMKeyDown); message CN_KEYDOWN;
  protected
    procedure Loaded; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LimparMultiCursor;
    function MultiCursorAtivo: Boolean;
    procedure ExibirGuiaAtalhosVSCode;
    property OnMultiCursorChange: TMultiCursorStatusEvent read FOnMultiCursorChange write FOnMultiCursorChange;
    property OnExpandirPrefixo: TExpandirPrefixoSnippetEvent read FOnExpandirPrefixo write FOnExpandirPrefixo;
  published
    property BorderStyle default bsNone;
    property Ctl3D default False;
    property ParentCtl3D default False;
  end;

type
  TWebInputPromptHook = function(const ATitulo, APrompt, APlaceholder,
    AConfirmCaption, AShortcutHint: string; var AValor: string): Boolean;

var
  WebInputPromptHook: TWebInputPromptHook = nil;

procedure Register;

implementation

procedure DrawFlatControlBorder(AHandle: HWND; AWidth, AHeight: Integer;
  ABorderColor, AInnerColor: TColor);
var
  DC: HDC;
  PenOuter, PenInner, OldPen: HPEN;
  OldBrush: HBRUSH;
begin
  if not IsWindowVisible(AHandle) then Exit;
  DC := GetWindowDC(AHandle);
  if DC = 0 then Exit;
  try
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    PenOuter := CreatePen(PS_SOLID, 1, ColorToRGB(ABorderColor));
    PenInner := CreatePen(PS_SOLID, 1, ColorToRGB(AInnerColor));
    try
      OldPen := SelectObject(DC, PenOuter);
      Rectangle(DC, 0, 0, AWidth, AHeight);
      SelectObject(DC, PenInner);
      Rectangle(DC, 1, 1, AWidth - 1, AHeight - 1);
      SelectObject(DC, OldPen);
    finally
      DeleteObject(PenOuter);
      DeleteObject(PenInner);
      SelectObject(DC, OldBrush);
    end;
  finally
    ReleaseDC(AHandle, DC);
  end;
end;

function EhCaracterePalavra(C: Char): Boolean;
begin
  Result := (C in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.', '-']) or (Byte(C) >= 192);
end;

const
  WEB_EM_SETMARGINS = $00D3;
  WEB_EC_LEFTMARGIN = 1;
  WEB_EC_RIGHTMARGIN = 2;

{ TWebEdit }

constructor TWebEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Color := clWhite;
  FEditKind := wekAuto;
  FShowClearButton := True;
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  FOrigPasswordChar := #0;
  FRevealPassword := False;
  FWasEmpty := True;
end;

procedure TWebEdit.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebEdit');
end;

procedure TWebEdit.CreateWnd;
begin
  inherited CreateWnd;
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  FWasEmpty := (Text = '');
  UpdateMargins;
end;

procedure TWebEdit.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  Color := clWhite;
  Font.Name := ObterNomeFonte;
  if Font.Size = 8 then
    Font.Size := 9;
  if PasswordChar <> #0 then
    FOrigPasswordChar := PasswordChar;
  FWasEmpty := (Text = '');
  FCurLeftMargin := -1;
  FCurRightMargin := -1;
  if HandleAllocated then
    UpdateMargins;
end;

procedure TWebEdit.SetEditKind(Value: TWebEditKind);
begin
  if FEditKind <> Value then
  begin
    FEditKind := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

procedure TWebEdit.SetPlaceholder(const Value: string);
begin
  if FPlaceholder <> Value then
  begin
    FPlaceholder := Value;
    Invalidate;
  end;
end;

procedure TWebEdit.SetShortcutBadge(const Value: string);
begin
  if FShortcutBadge <> Value then
  begin
    FShortcutBadge := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

procedure TWebEdit.SetShowClearButton(Value: Boolean);
begin
  if FShowClearButton <> Value then
  begin
    FShowClearButton := Value;
    UpdateMargins;
    Invalidate;
  end;
end;

function TWebEdit.ResolveEditKind: TWebEditKind;
var
  UpperName: string;
begin
  if FEditKind <> wekAuto then
  begin
    Result := FEditKind;
    Exit;
  end;

  if Width < 110 then
  begin
    Result := wekNumber;
    Exit;
  end;

  UpperName := UpperCase(Name);
  if (PasswordChar <> #0) or (FOrigPasswordChar <> #0) or (Pos('SENHA', UpperName) > 0) then
    Result := wekPassword
  else if (Pos('USUARIO', UpperName) > 0) or (Pos('USER', UpperName) > 0) or (Pos('LOGIN', UpperName) > 0) then
    Result := wekUser
  else if (Pos('PESQUISA', UpperName) > 0) or (Pos('BUSCA', UpperName) > 0) or
          (Pos('FILTRO', UpperName) > 0) or (Pos('TERMO', UpperName) > 0) or
          (Pos('PROMPT', UpperName) > 0) then
    Result := wekSearch
  else
    Result := wekText;
end;

function TWebEdit.ResolvePlaceholder: string;
var
  UpperName: string;
begin
  if FPlaceholder <> '' then
  begin
    Result := FPlaceholder;
    Exit;
  end;

  if Width < 110 then
  begin
    Result := '';
    Exit;
  end;

  UpperName := UpperCase(Name);
  if UpperName = 'EDTBUSCAWEB' then
    Result := 'Buscar letra online...'
  else if UpperName = 'EDTBUSCARAPIDA' then
    Result := 'Buscar referencia ou texto...'
  else if UpperName = 'EDTPESQUISA' then
    Result := 'Pesquisar hino por numero, titulo ou letra...'
  else if UpperName = 'EDTPROMPTIA' then
    Result := 'Descreva o tema do esboco ou pergunta biblica...'
  else if UpperName = 'EDTFILTROLIVRO' then
    Result := 'Filtrar livro...'
  else if UpperName = 'EDTFILTROTITULOMSG' then
    Result := 'Filtrar mensagem...'
  else if UpperName = 'EDTBUSCAINTERNAMSG' then
    Result := 'Localizar na mensagem...'
  else if UpperName = 'EDTPREVIEWBUSCA' then
    Result := 'Filtrar palavra ou termo...'
  else if UpperName = 'EDTTERMOBUSCABIB' then
    Result := 'Termo para buscar na Biblia...'
  else if UpperName = 'EDTTERMOBUSCAMSG' then
    Result := 'Termo para buscar nas mensagens...'
  else if UpperName = 'EDTUSUARIO' then
    Result := 'Digite seu usuario'
  else if UpperName = 'EDTSENHA' then
    Result := 'Digite sua senha'
  else
    Result := '';
end;

function TWebEdit.ResolveShortcutBadge: string;
var
  UpperName: string;
begin
  if FShortcutBadge <> '' then
  begin
    Result := FShortcutBadge;
    Exit;
  end;

  if Width < 190 then
  begin
    Result := '';
    Exit;
  end;

  UpperName := UpperCase(Name);
  if (UpperName = 'EDTBUSCAWEB') or (UpperName = 'EDTBUSCARAPIDA') or
     (UpperName = 'EDTPESQUISA') or (UpperName = 'EDTTERMOBUSCABIB') or
     (UpperName = 'EDTTERMOBUSCAMSG') or (UpperName = 'EDTPROMPTIA') then
    Result := 'Enter'
  else
    Result := '';
end;

function TWebEdit.HasLeftIcon: Boolean;
begin
  Result := (Width >= 110) and (ResolveEditKind in [wekSearch, wekPassword, wekUser]);
end;

function TWebEdit.RightActionKind: Integer;
var
  Kind: TWebEditKind;
begin
  Result := 0;
  if (Width < 110) or (not Enabled) then
    Exit;

  Kind := ResolveEditKind;
  if Kind = wekPassword then
    Result := 2
  else if (Kind = wekSearch) and FShowClearButton and (Text <> '') and (not ReadOnly) then
    Result := 1
  else if (Text = '') and (ResolveShortcutBadge <> '') then
    Result := 3;
end;

function TWebEdit.GetRightButtonRect(const AClientR: TRect): TRect;
var
  BtnW, TopY, BotY: Integer;
begin
  BtnW := 20;
  TopY := AClientR.Top + 1;
  BotY := AClientR.Bottom - 1;
  Result := Rect(AClientR.Right - BtnW - 2, TopY, AClientR.Right - 2, BotY);
end;

procedure TWebEdit.UpdateMargins;
var
  LeftM, RightM, RightAct, BadgeW: Integer;
  KbdText: string;
  Bmp: Graphics.TBitmap;
begin
  if not HandleAllocated then Exit;

  if HasLeftIcon then
    LeftM := 23
  else
    LeftM := 4;

  RightAct := RightActionKind;
  case RightAct of
    1: RightM := 22;
    2: RightM := 24;
    3:
      begin
        KbdText := ResolveShortcutBadge;
        Bmp := Graphics.TBitmap.Create;
        try
          Bmp.Canvas.Font.Name := Font.Name;
          Bmp.Canvas.Font.Size := 7;
          Bmp.Canvas.Font.Style := [fsBold];
          BadgeW := Bmp.Canvas.TextWidth(KbdText) + 10;
        finally
          Bmp.Free;
        end;
        RightM := BadgeW + 6;
      end;
  else
    RightM := 4;
  end;

  if (LeftM <> FCurLeftMargin) or (RightM <> FCurRightMargin) then
  begin
    FCurLeftMargin := LeftM;
    FCurRightMargin := RightM;
    SendMessage(Handle, WEB_EM_SETMARGINS,
      WEB_EC_LEFTMARGIN or WEB_EC_RIGHTMARGIN, MakeLong(LeftM, RightM));
  end;
end;

procedure TWebEdit.Change;
var
  NowEmpty: Boolean;
begin
  NowEmpty := (Text = '');
  if NowEmpty <> FWasEmpty then
  begin
    FWasEmpty := NowEmpty;
    UpdateMargins;
    if HandleAllocated then
      InvalidateRect(Handle, nil, True);
  end;
  inherited Change;
end;

procedure TWebEdit.WMSetText(var Message: TWMSetText);
var
  NowEmpty: Boolean;
begin
  inherited;
  NowEmpty := (Text = '');
  if NowEmpty <> FWasEmpty then
  begin
    FWasEmpty := NowEmpty;
    UpdateMargins;
    if HandleAllocated then
      InvalidateRect(Handle, nil, True);
  end;
end;

procedure TWebEdit.WMSize(var Message: TWMSize);
begin
  inherited;
  UpdateMargins;
end;

procedure TWebEdit.PaintFlatBorder;
var
  BorderCol: TColor;
begin
  if BorderStyle <> bsSingle then Exit;

  if (Parent <> nil) and (Parent.ClassName = 'TWebPanel') then
    BorderCol := Color
  else if Focused then
    BorderCol := RGB(37, 99, 235)   { #2563EB Royal Blue }
  else if FHot then
    BorderCol := RGB(148, 163, 184) { #94A3B8 Slate 400 }
  else
    BorderCol := RGB(203, 213, 225); { #CBD5E1 Slate 300 }

  DrawFlatControlBorder(Handle, Width, Height, BorderCol, Color);
end;

procedure TWebEdit.PaintClientDecorations(ATargetDC: HDC = 0);
var
  DC: HDC;
  C: TCanvas;
  ClientR, ClearFillR, IconR, BtnR, PillR, PhR: TRect;
  ClientW, ClientH, LeftM, RightM, RightAct, IconSize, IconTop, CX, CY: Integer;
  Kind: TWebEditKind;
  IconKind: TWebIconKind;
  IconCol, BtnCol: TColor;
  Ph, KbdText: string;
begin
  if (not HandleAllocated) or ((ATargetDC = 0) and (not IsWindowVisible(Handle))) then Exit;
  Windows.GetClientRect(Handle, ClientR);
  ClientW := ClientR.Right - ClientR.Left;
  ClientH := ClientR.Bottom - ClientR.Top;
  if (ClientW <= 8) or (ClientH <= 8) then Exit;

  LeftM := FCurLeftMargin;
  if LeftM < 0 then LeftM := 4;
  RightM := FCurRightMargin;
  if RightM < 0 then RightM := 4;

  RightAct := RightActionKind;
  Ph := ResolvePlaceholder;
  if (not HasLeftIcon) and (RightAct = 0) and not ((Text = '') and (Ph <> '')) then
    Exit;

  if ATargetDC <> 0 then
    DC := ATargetDC
  else
  begin
    DC := GetDC(Handle);
    if DC = 0 then Exit;
  end;
  C := TCanvas.Create;
  try
    C.Handle := DC;

    { Garante fundo limpo nos espacos reservados pelas margens }
    if HasLeftIcon and (LeftM >= 20) then
    begin
      ClearFillR := Rect(0, 0, LeftM - 1, ClientH);
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(ClearFillR);

      Kind := ResolveEditKind;
      if Kind = wekSearch then
        IconKind := wikSearch
      else if Kind = wekPassword then
        IconKind := wikLock
      else
        IconKind := wikUser;

      if ClientH <= 20 then
        IconSize := 13
      else
        IconSize := 14;
      IconTop := (ClientH - IconSize) div 2;
      if Focused then
        IconCol := RGB(37, 99, 235)
      else
        IconCol := RGB(100, 116, 139);
      IconR := Rect(5, IconTop, 5 + IconSize, IconTop + IconSize);
      DrawWebIcon(C, IconR, IconKind, IconCol, False, wisDuotone);
    end;

    if (Text = '') and (Ph <> '') then
    begin
      PhR := Rect(LeftM + 2, 0, ClientW - RightM - 2, ClientH);
      if PhR.Right > PhR.Left + 8 then
      begin
        C.Font.Assign(Font);
        C.Font.Color := RGB(148, 163, 184); { #94A3B8 Slate 400 placeholder }
        C.Brush.Style := bsClear;
        DrawText(C.Handle, PChar(Ph), Length(Ph), PhR,
          DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
      end;
    end;

    if RightAct > 0 then
    begin
      ClearFillR := Rect(ClientW - RightM + 1, 0, ClientW, ClientH);
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(ClearFillR);

      case RightAct of
        1:
          begin
            BtnR := GetRightButtonRect(ClientR);
            if FHotRightBtn then
              DrawSmoothRoundRect(C, BtnR, 4, RGB(241, 245, 249), clNone, 0);
            if FHotRightBtn then
              BtnCol := RGB(15, 23, 42)
            else
              BtnCol := RGB(100, 116, 139);
            CX := (BtnR.Left + BtnR.Right) div 2;
            CY := (BtnR.Top + BtnR.Bottom) div 2;
            DrawWebIcon(C, Rect(CX - 5, CY - 5, CX + 6, CY + 6), wikCloseTab, BtnCol, False, wisLinear);
          end;
        2:
          begin
            BtnR := GetRightButtonRect(ClientR);
            if FHotRightBtn then
              DrawSmoothRoundRect(C, BtnR, 4, RGB(241, 245, 249), clNone, 0);
            if FRevealPassword then
            begin
              IconKind := wikEyeOff;
              BtnCol := RGB(37, 99, 235);
            end
            else
            begin
              IconKind := wikEye;
              if FHotRightBtn then
                BtnCol := RGB(37, 99, 235)
              else
                BtnCol := RGB(100, 116, 139);
            end;
            CX := (BtnR.Left + BtnR.Right) div 2;
            CY := (BtnR.Top + BtnR.Bottom) div 2;
            DrawWebIcon(C, Rect(CX - 7, CY - 7, CX + 7, CY + 7), IconKind, BtnCol, False, wisDuotone);
          end;
        3:
          begin
            KbdText := ResolveShortcutBadge;
            PillR := Rect(ClientW - RightM + 2, (ClientH - 16) div 2,
              ClientW - 3, (ClientH + 16) div 2);
            if PillR.Top < 1 then PillR.Top := 1;
            if PillR.Bottom > ClientH - 1 then PillR.Bottom := ClientH - 1;
            DrawSmoothRoundRect(C, PillR, 4, RGB(241, 245, 249), RGB(203, 213, 225), 1);
            C.Font.Name := Font.Name;
            C.Font.Size := 7;
            C.Font.Style := [fsBold];
            C.Font.Color := RGB(100, 116, 139);
            C.Brush.Style := bsClear;
            DrawText(C.Handle, PChar(KbdText), Length(KbdText), PillR,
              DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
          end;
      end;
    end;
  finally
    C.Handle := 0;
    C.Free;
    if ATargetDC = 0 then
      ReleaseDC(Handle, DC);
  end;
end;

procedure TWebEdit.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  PaintFlatBorder;
end;

procedure TWebEdit.WMPaint(var Message: TWMPaint);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations(Message.DC);
end;

procedure TWebEdit.WMPrintClient(var Message: TMessage);
begin
  inherited;
  PaintClientDecorations(HDC(Message.WParam));
end;

procedure TWebEdit.WMLButtonDown(var Message: TWMLButtonDown);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  Pt: TPoint;
begin
  RightAct := RightActionKind;
  if RightAct in [1, 2] then
  begin
    Windows.GetClientRect(Handle, ClientR);
    BtnR := GetRightButtonRect(ClientR);
    Pt := Point(SmallInt(Message.XPos), SmallInt(Message.YPos));
    if PtInRect(BtnR, Pt) then
    begin
      FSwallowUp := True;
      if CanFocus and (not Focused) then
        SetFocus;
      if RightAct = 1 then
      begin
        Clear;
      end
      else
      begin
        if FRevealPassword then
        begin
          FRevealPassword := False;
          if FOrigPasswordChar = #0 then
            FOrigPasswordChar := '*';
          PasswordChar := FOrigPasswordChar;
        end
        else
        begin
          if PasswordChar <> #0 then
            FOrigPasswordChar := PasswordChar;
          if FOrigPasswordChar = #0 then
            FOrigPasswordChar := '*';
          FRevealPassword := True;
          PasswordChar := #0;
        end;
        Invalidate;
      end;
      Message.Result := 0;
      Exit;
    end;
  end;
  FSwallowUp := False;
  inherited;
end;

procedure TWebEdit.WMLButtonUp(var Message: TWMLButtonUp);
begin
  if FSwallowUp then
  begin
    FSwallowUp := False;
    Message.Result := 0;
    Exit;
  end;
  inherited;
end;

procedure TWebEdit.WMMouseMove(var Message: TWMMouseMove);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  Pt: TPoint;
  NewHotBtn: Boolean;
begin
  inherited;
  RightAct := RightActionKind;
  NewHotBtn := False;
  if RightAct in [1, 2] then
  begin
    Windows.GetClientRect(Handle, ClientR);
    BtnR := GetRightButtonRect(ClientR);
    Pt := Point(SmallInt(Message.XPos), SmallInt(Message.YPos));
    NewHotBtn := PtInRect(BtnR, Pt);
  end;
  if NewHotBtn <> FHotRightBtn then
  begin
    FHotRightBtn := NewHotBtn;
    PaintClientDecorations;
  end;
end;

procedure TWebEdit.WMSetCursor(var Message: TWMSetCursor);
var
  RightAct: Integer;
  ClientR, BtnR: TRect;
  ScreenPt, ClientPt: TPoint;
begin
  if (Message.HitTest = HTCLIENT) and (RightActionKind in [1, 2]) and HandleAllocated then
  begin
    RightAct := RightActionKind;
    if (RightAct in [1, 2]) and GetCursorPos(ScreenPt) then
    begin
      ClientPt := ScreenToClient(ScreenPt);
      Windows.GetClientRect(Handle, ClientR);
      BtnR := GetRightButtonRect(ClientR);
      if PtInRect(BtnR, ClientPt) then
      begin
        Windows.SetCursor(Screen.Cursors[crHandPoint]);
        Message.Result := 1;
        Exit;
      end;
    end;
  end;
  inherited;
end;

procedure TWebEdit.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  PaintFlatBorder;
end;

procedure TWebEdit.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  if FHotRightBtn then
  begin
    FHotRightBtn := False;
    PaintClientDecorations;
  end;
  PaintFlatBorder;
end;

procedure TWebEdit.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebEdit.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  PaintFlatBorder;
  PaintClientDecorations;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebMemo }

constructor TWebMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_APP_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebMemo.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebMemo');
end;

procedure TWebMemo.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  Font.Name := ObterNomeFonte;
end;

procedure TWebMemo.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebMemo.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebComboBox }

constructor TWebComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Color := clWhite;
  Style := csOwnerDrawFixed;
  ItemHeight := 28;
  FTargetHeight := 24;
end;

procedure TWebComboBox.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  StrPCopy(Params.WinClassName, 'TLetrasWebCombo');
end;

procedure TWebComboBox.CreateWnd;
var
  EditH: Integer;
begin
  inherited CreateWnd;
  if FTargetHeight < 21 then
    FTargetHeight := Height;
  if FTargetHeight < 21 then
    FTargetHeight := 24;
  EditH := FTargetHeight - 6;
  if EditH < 16 then
    EditH := 16;
  SendMessage(Handle, CB_SETITEMHEIGHT, WPARAM(-1), EditH);
  SendMessage(Handle, CB_SETITEMHEIGHT, 0, 28);
end;

procedure TWebComboBox.Loaded;
var
  SavedIdx, SavedH, EditH: Integer;
begin
  SavedH := Height;
  if SavedH < 21 then SavedH := 24;
  FTargetHeight := SavedH;
  inherited Loaded;
  Ctl3D := False;
  Color := clWhite;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;

  SavedIdx := ItemIndex;
  if Style <> csOwnerDrawFixed then
    Style := csOwnerDrawFixed;
  if ItemHeight <> 28 then
    ItemHeight := 28;
  if HandleAllocated then
  begin
    EditH := FTargetHeight - 6;
    if EditH < 16 then EditH := 16;
    SendMessage(Handle, CB_SETITEMHEIGHT, WPARAM(-1), EditH);
    SendMessage(Handle, CB_SETITEMHEIGHT, 0, 28);
  end;
  if (SavedIdx >= 0) and (SavedIdx < Items.Count) then
    ItemIndex := SavedIdx;
end;

procedure TWebComboBox.UpdateDropDownWidth;
var
  I, MaxW, TextW, DropW: Integer;
  TempBmp: TBitmap;
begin
  if not HandleAllocated then Exit;
  MaxW := 0;
  TempBmp := TBitmap.Create;
  try
    TempBmp.Canvas.Font.Assign(Font);
    TempBmp.Canvas.Font.Name := ObterNomeFonte;
    TempBmp.Canvas.Font.Style := [fsBold];
    for I := 0 to Items.Count - 1 do
    begin
      TextW := TempBmp.Canvas.TextWidth(Items[I]);
      if TextW > MaxW then
        MaxW := TextW;
    end;
  finally
    TempBmp.Free;
  end;

  DropW := MaxW + 44;
  if DropW < Width then
    DropW := Width;
  SendMessage(Handle, CB_SETDROPPEDWIDTH, DropW, 0);
end;

procedure TWebComboBox.CNCommand(var Message: TWMCommand);
begin
  if Message.NotifyCode = CBN_DROPDOWN then
  begin
    FDroppedDown := True;
    UpdateDropDownWidth;
    PaintModernCombo;
  end
  else if Message.NotifyCode = CBN_CLOSEUP then
  begin
    FDroppedDown := False;
    PaintModernCombo;
  end;
  inherited;
end;

procedure TWebComboBox.CNDrawItem(var Message: TWMDrawItem);
var
  State: TOwnerDrawState;
  DIS: PDrawItemStruct;
begin
  DIS := Message.DrawItemStruct;
  if DIS = nil then Exit;
  State := TOwnerDrawState(LongRec(DIS.itemState).Lo);
  if (DIS.itemState and ODS_COMBOBOXEDIT) <> 0 then
    Include(State, odComboBoxEdit);
  if (DIS.itemState and ODS_DEFAULT) <> 0 then
    Include(State, odDefault);

  Canvas.Handle := DIS.hDC;
  try
    Canvas.Font := Font;
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Brush := Brush;
    DrawItem(Integer(DIS.itemID), DIS.rcItem, State);
  finally
    Canvas.Handle := 0;
  end;
  Message.Result := 1;
end;

procedure TWebComboBox.DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  PillR, TextR, AccentR: TRect;
  Txt: string;
begin
  if Assigned(OnDrawItem) then
  begin
    OnDrawItem(Self, Index, Rect, State);
    Exit;
  end;

  if (Index >= 0) and (Index < Items.Count) then
    Txt := Items[Index]
  else
    Txt := '';

  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ObterNomeFonte;
  Canvas.Font.Size := 9;

  if odComboBoxEdit in State then
  begin
    if Enabled then
      Canvas.Brush.Color := clWhite
    else
      Canvas.Brush.Color := RGB(248, 250, 252);
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(Rect);

    if Enabled then
      Canvas.Font.Color := RGB(15, 23, 42)   { #0F172A }
    else
      Canvas.Font.Color := RGB(148, 163, 184);
    Canvas.Font.Style := [];
    Canvas.Brush.Style := bsClear;
    TextR := Classes.Rect(Rect.Left + 8, Rect.Top, Rect.Right - 4, Rect.Bottom);
    DrawText(Canvas.Handle, PChar(Txt), Length(Txt), TextR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
    Exit;
  end;

  { Itens do menu suspenso: Estilo 1B - Pill #EFF6FF + Accent Bar #2563EB }
  Canvas.Brush.Color := clWhite;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(Rect);

  PillR := Classes.Rect(Rect.Left + 4, Rect.Top + 2, Rect.Right - 4, Rect.Bottom - 2);
  if odSelected in State then
  begin
    DrawSmoothRoundRectGdip(Canvas, PillR, 6,
      RGB(239, 246, 255), RGB(191, 219, 254), 1); { #EFF6FF / #BFDBFE }
    AccentR := Classes.Rect(PillR.Left + 2, PillR.Top + 4, PillR.Left + 5, PillR.Bottom - 4);
    DrawSmoothRoundRectGdip(Canvas, AccentR, 2, RGB(37, 99, 235), clNone, 0);
    Canvas.Font.Color := RGB(29, 78, 216); { #1D4ED8 }
    Canvas.Font.Style := [fsBold];
  end
  else
  begin
    Canvas.Font.Color := RGB(51, 65, 85);  { #334155 }
    Canvas.Font.Style := [];
  end;

  Canvas.Brush.Style := bsClear;
  TextR := Classes.Rect(PillR.Left + 11, PillR.Top, PillR.Right - 8, PillR.Bottom);
  DrawText(Canvas.Handle, PChar(Txt), Length(Txt), TextR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TWebComboBox.PaintModernCombo;
begin
  PaintModernComboToDC(0);
end;

procedure TWebComboBox.PaintModernComboToDC(ADC: HDC);
var
  DC: HDC;
  C: TCanvas;
  BorderCol, PillBg, PillBorder, ArrowCol: TColor;
  PenBorder, PenInner, OldPen: HPEN;
  OldBrush: HBRUSH;
  BtnZone, PillR: TRect;
  PillRadius: Integer;
  Cx, Cy: Single;
  UseWindowDC: Boolean;
begin
  UseWindowDC := (ADC = 0);
  if UseWindowDC then
  begin
    if not HandleAllocated or not IsWindowVisible(Handle) then Exit;
  end
  else if not HandleAllocated then
    Exit;

  if not Enabled then
    BorderCol := RGB(226, 232, 240)
  else if Focused or FDroppedDown then
    BorderCol := RGB(37, 99, 235)   { #2563EB }
  else if FHot then
    BorderCol := RGB(148, 163, 184) { #94A3B8 }
  else
    BorderCol := RGB(203, 213, 225); { #CBD5E1 }

  if not Enabled then
  begin
    PillBg := RGB(241, 245, 249);
    PillBorder := RGB(226, 232, 240);
    ArrowCol := RGB(148, 163, 184);
  end
  else if FDroppedDown or Focused then
  begin
    PillBg := RGB(219, 234, 254);   { #DBEAFE }
    PillBorder := RGB(147, 197, 253);{ #93C5FD }
    ArrowCol := RGB(29, 78, 216);   { #1D4ED8 }
  end
  else
  begin
    PillBg := RGB(239, 246, 255);   { #EFF6FF }
    PillBorder := RGB(191, 219, 254);{ #BFDBFE }
    ArrowCol := RGB(37, 99, 235);   { #2563EB }
  end;

  if UseWindowDC then
    DC := GetWindowDC(Handle)
  else
    DC := ADC;
  if DC = 0 then Exit;
  try
    OldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    PenBorder := CreatePen(PS_SOLID, 1, ColorToRGB(BorderCol));
    PenInner := CreatePen(PS_SOLID, 1, ColorToRGB(Color));
    try
      OldPen := SelectObject(DC, PenBorder);
      Rectangle(DC, 0, 0, Width, Height);
      SelectObject(DC, PenInner);
      Rectangle(DC, 1, 1, Width - 1, Height - 1);
      SelectObject(DC, OldPen);
    finally
      DeleteObject(PenBorder);
      DeleteObject(PenInner);
      SelectObject(DC, OldBrush);
    end;

    BtnZone := Classes.Rect(Width - 26, 2, Width - 2, Height - 2);
    PillR := Classes.Rect(Width - 25, 3, Width - 3, Height - 3);
    PillRadius := 5;
    if (PillR.Bottom - PillR.Top) <= 18 then
      PillRadius := 4;

    C := TCanvas.Create;
    try
      C.Handle := DC;
      C.Brush.Color := Color;
      C.Brush.Style := bsSolid;
      C.FillRect(BtnZone);

      DrawSmoothRoundRectGdip(C, PillR, PillRadius, PillBg, PillBorder, 1);

      Cx := (PillR.Left + PillR.Right) * 0.5;
      Cy := (PillR.Top + PillR.Bottom) * 0.5;
      DrawChevronDownGdip(C, Cx, Cy, 3.6, ArrowCol, 1.7);
    finally
      C.Handle := 0;
      C.Free;
    end;
  finally
    if UseWindowDC then
      ReleaseDC(Handle, DC);
  end;
end;

procedure TWebComboBox.WMNCPaint(var Message: TWMNCPaint);
begin
  inherited;
  PaintModernCombo;
end;

procedure TWebComboBox.WMPaint(var Message: TWMPaint);
var
  EditR: TRect;
begin
  if Message.DC <> 0 then
  begin
    Canvas.Handle := Message.DC;
    try
      EditR := Classes.Rect(2, 2, Width - 26, Height - 2);
      DrawItem(ItemIndex, EditR, [odComboBoxEdit]);
    finally
      Canvas.Handle := 0;
    end;
    PaintModernComboToDC(Message.DC);
    Message.Result := 0;
    Exit;
  end;
  inherited;
  PaintModernCombo;
end;

procedure TWebComboBox.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHot := True;
  PaintModernCombo;
end;

procedure TWebComboBox.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHot := False;
  PaintModernCombo;
end;

procedure TWebComboBox.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  PaintModernCombo;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebComboBox.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  PaintModernCombo;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebIBEdit }

constructor TWebIBEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebIBEdit.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
end;

procedure TWebIBEdit.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebIBEdit.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

{ TWebIBMemo }

constructor TWebIBMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Ctl3D := False;
  ParentCtl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  WantTabs := True;
  SetLength(FOcorrencias, 0);
  FSubstituindoMulti := False;
  FSuprimirProximoKeyPress := False;
  FTextoUltimaBusca := '';
end;

procedure TWebIBMemo.Loaded;
begin
  inherited Loaded;
  Ctl3D := False;
  BorderStyle := bsNone;
  Color := CLR_CARD_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  WantTabs := True;
end;

procedure TWebIBMemo.GarantirEdicaoDataset;
begin
  if (DataSource <> nil) and (DataSource.Dataset <> nil) then
  begin
    if DataSource.Dataset.Active and not (DataSource.Dataset.State in [dssInsert, dssEdit]) then
      DataSource.Dataset.Edit;
  end;
end;

function TWebIBMemo.MultiCursorAtivo: Boolean;
begin
  Result := Length(FOcorrencias) > 0;
end;

procedure TWebIBMemo.NotificarMultiCursor;
begin
  if Assigned(FOnMultiCursorChange) then
    FOnMultiCursorChange(Self, Length(FOcorrencias) > 0, Length(FOcorrencias), FPalavraOriginal);
end;

procedure TWebIBMemo.LimparMultiCursor;
begin
  if Length(FOcorrencias) > 0 then
  begin
    SetLength(FOcorrencias, 0);
    FPalavraOriginal := '';
    FSubstituindoMulti := False;
    Invalidate;
    NotificarMultiCursor;
  end;
end;

procedure TWebIBMemo.OrdenarOcorrencias;
var
  I, J: Integer;
  Tmp: TPoint;
begin
  for I := 0 to High(FOcorrencias) - 1 do
    for J := I + 1 to High(FOcorrencias) do
      if FOcorrencias[J].X < FOcorrencias[I].X then
      begin
        Tmp := FOcorrencias[I];
        FOcorrencias[I] := FOcorrencias[J];
        FOcorrencias[J] := Tmp;
      end;
end;

function TWebIBMemo.OcorrenciaJaExiste(AStartPos: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FOcorrencias) do
    if FOcorrencias[I].X = AStartPos then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TWebIBMemo.ExtrairPalavraNoCursor(out AStartPos, ALen: Integer; out APalavra: string);
var
  S: string;
  Pos1Based, Ini, Fim, N: Integer;
begin
  S := Text;
  N := Length(S);
  if SelLength > 0 then
  begin
    AStartPos := SelStart;
    ALen := SelLength;
    APalavra := Copy(S, AStartPos + 1, ALen);
    Exit;
  end;

  Pos1Based := SelStart + 1;
  if (Pos1Based > 1) and ((Pos1Based > N) or not EhCaracterePalavra(S[Pos1Based])) and
     EhCaracterePalavra(S[Pos1Based - 1]) then
    Dec(Pos1Based);

  if (Pos1Based >= 1) and (Pos1Based <= N) and EhCaracterePalavra(S[Pos1Based]) then
  begin
    Ini := Pos1Based;
    while (Ini > 1) and EhCaracterePalavra(S[Ini - 1]) do
      Dec(Ini);
    Fim := Pos1Based;
    while (Fim < N) and EhCaracterePalavra(S[Fim + 1]) do
      Inc(Fim);

    AStartPos := Ini - 1;
    ALen := Fim - Ini + 1;
    APalavra := Copy(S, Ini, ALen);
  end
  else
  begin
    AStartPos := SelStart;
    ALen := 0;
    APalavra := '';
  end;
end;

procedure TWebIBMemo.ExecutarCtrlD;
var
  S, SUpper, AlvoUpper, Palavra: string;
  StartPos, Len, UltimaPos, BuscaAPartir, AchouIdx, N: Integer;
begin
  S := Text;
  if S = '' then Exit;

  // 1a ativacao: se nada estava selecionado no Memo, seleciona a palavra sob o cursor
  if not MultiCursorAtivo then
  begin
    if SelLength = 0 then
    begin
      ExtrairPalavraNoCursor(StartPos, Len, Palavra);
      if Len = 0 then Exit;
      SelStart := StartPos;
      SelLength := Len;
      FPalavraOriginal := Palavra;
      FSubstituindoMulti := False;
      SetLength(FOcorrencias, 1);
      FOcorrencias[0] := Point(StartPos, Len);
      Invalidate;
      NotificarMultiCursor;
      Exit;
    end
    else
    begin
      StartPos := SelStart;
      Len := SelLength;
      FPalavraOriginal := Copy(S, StartPos + 1, Len);
      FSubstituindoMulti := False;
      SetLength(FOcorrencias, 1);
      FOcorrencias[0] := Point(StartPos, Len);
    end;
  end;

  // Ja esta em Multi-Cursor: busca a proxima ocorrencia igual a FPalavraOriginal
  if FPalavraOriginal = '' then Exit;
  Len := Length(FPalavraOriginal);
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FPalavraOriginal);

  UltimaPos := FOcorrencias[High(FOcorrencias)].X + FOcorrencias[High(FOcorrencias)].Y + 1;
  BuscaAPartir := UltimaPos;
  AchouIdx := 0;

  // Busca da ultima ocorrencia ate o final do texto
  while BuscaAPartir <= Length(SUpper) - Len + 1 do
  begin
    if Copy(SUpper, BuscaAPartir, Len) = AlvoUpper then
    begin
      if not OcorrenciaJaExiste(BuscaAPartir - 1) then
      begin
        AchouIdx := BuscaAPartir;
        Break;
      end;
    end;
    Inc(BuscaAPartir);
  end;

  // Se nao achou ate o fim, faz wrap-around buscando do inicio do texto
  if AchouIdx = 0 then
  begin
    BuscaAPartir := 1;
    while BuscaAPartir < UltimaPos do
    begin
      if Copy(SUpper, BuscaAPartir, Len) = AlvoUpper then
      begin
        if not OcorrenciaJaExiste(BuscaAPartir - 1) then
        begin
          AchouIdx := BuscaAPartir;
          Break;
        end;
      end;
      Inc(BuscaAPartir);
    end;
  end;

  if AchouIdx > 0 then
  begin
    N := Length(FOcorrencias);
    SetLength(FOcorrencias, N + 1);
    FOcorrencias[N] := Point(AchouIdx - 1, Len);
    OrdenarOcorrencias;

    // Move a selecao principal para a nova ocorrencia encontrada (fazendo scroll automatico se necessario)
    SelStart := AchouIdx - 1;
    SelLength := Len;
    Perform(EM_SCROLLCARET, 0, 0);
  end;

  Invalidate;
  NotificarMultiCursor;
end;

procedure TWebIBMemo.DesfazerUltimoCursor;
var
  N: Integer;
begin
  if not MultiCursorAtivo then Exit;
  N := Length(FOcorrencias);
  if N <= 1 then
  begin
    LimparMultiCursor;
    Exit;
  end;

  SetLength(FOcorrencias, N - 1);
  SelStart := FOcorrencias[High(FOcorrencias)].X;
  SelLength := FOcorrencias[High(FOcorrencias)].Y;
  Perform(EM_SCROLLCARET, 0, 0);
  Invalidate;
  NotificarMultiCursor;
end;

procedure TWebIBMemo.ExecutarSelecionarTodasOcorrencias;
var
  S, SUpper, AlvoUpper, Palavra: string;
  StartPos, Len, I, N: Integer;
begin
  S := Text;
  if S = '' then Exit;

  if not MultiCursorAtivo then
  begin
    ExtrairPalavraNoCursor(StartPos, Len, Palavra);
    if Len = 0 then Exit;
    FPalavraOriginal := Palavra;
  end;

  if FPalavraOriginal = '' then Exit;
  Len := Length(FPalavraOriginal);
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FPalavraOriginal);

  SetLength(FOcorrencias, 0);
  FSubstituindoMulti := False;

  I := 1;
  while I <= Length(SUpper) - Len + 1 do
  begin
    if Copy(SUpper, I, Len) = AlvoUpper then
    begin
      N := Length(FOcorrencias);
      SetLength(FOcorrencias, N + 1);
      FOcorrencias[N] := Point(I - 1, Len);
      Inc(I, Len);
    end
    else
      Inc(I);
  end;

  if Length(FOcorrencias) > 0 then
  begin
    SelStart := FOcorrencias[0].X;
    SelLength := FOcorrencias[0].Y;
  end;

  Invalidate;
  NotificarMultiCursor;
end;

{ AModo: 0 = Digitar/Colar texto, 1 = Backspace, 2 = Delete }
procedure TWebIBMemo.AplicarTextoMultiCursor(const ANovoTexto: string; AModo: Integer);
var
  I, OldStart, OldLen, NewLen, AcumuladoDelta, Delta: Integer;
  S, AtualTrecho, NovoTrecho: string;
  Deltas, NovosLens, NovosStarts: array of Integer;
begin
  if not MultiCursorAtivo then Exit;

  GarantirEdicaoDataset;
  OrdenarOcorrencias;
  S := Text;

  SetLength(Deltas, Length(FOcorrencias));
  SetLength(NovosLens, Length(FOcorrencias));
  SetLength(NovosStarts, Length(FOcorrencias));

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    for I := High(FOcorrencias) downto 0 do
    begin
      OldStart := FOcorrencias[I].X;
      OldLen   := FOcorrencias[I].Y;
      AtualTrecho := Copy(S, OldStart + 1, OldLen);

      if not FSubstituindoMulti then
      begin
        // Primeira edicao apos selecionar com Ctrl+D: substitui a palavra selecionada inteira
        if AModo = 0 then
          NovoTrecho := ANovoTexto
        else
          NovoTrecho := '';
        NewLen := Length(NovoTrecho);
        SelStart := OldStart;
        SelLength := OldLen;
        SelText := NovoTrecho;
        NovosStarts[I] := OldStart;
        NovosLens[I] := NewLen;
        Deltas[I] := NewLen - OldLen;
      end
      else
      begin
        // Edicoes subsequentes: anexa ao final da ocorrencia ou apaga 1 caractere
        if AModo = 0 then
        begin
          NovoTrecho := AtualTrecho + ANovoTexto;
          NewLen := Length(NovoTrecho);
          SelStart := OldStart;
          SelLength := OldLen;
          SelText := NovoTrecho;
          NovosStarts[I] := OldStart;
          NovosLens[I] := NewLen;
          Deltas[I] := NewLen - OldLen;
        end
        else if AModo = 1 then // Backspace
        begin
          if OldLen > 0 then
          begin
            NovoTrecho := Copy(AtualTrecho, 1, OldLen - 1);
            NewLen := Length(NovoTrecho);
            SelStart := OldStart;
            SelLength := OldLen;
            SelText := NovoTrecho;
            NovosStarts[I] := OldStart;
            NovosLens[I] := NewLen;
            Deltas[I] := NewLen - OldLen;
          end
          else if OldStart > 0 then
          begin
            SelStart := OldStart - 1;
            SelLength := 1;
            SelText := '';
            NovosStarts[I] := OldStart - 1;
            NovosLens[I] := 0;
            Deltas[I] := -1;
          end
          else
          begin
            NovosStarts[I] := OldStart;
            NovosLens[I] := 0;
            Deltas[I] := 0;
          end;
        end
        else // Delete
        begin
          SelStart := OldStart + OldLen;
          SelLength := 1;
          SelText := '';
          NovosStarts[I] := OldStart;
          NovosLens[I] := OldLen;
          Deltas[I] := -1;
        end;
      end;
    end;

    FSubstituindoMulti := True;

    AcumuladoDelta := 0;
    for I := 0 to High(FOcorrencias) do
    begin
      Delta := Deltas[I];
      FOcorrencias[I].X := NovosStarts[I] + AcumuladoDelta;
      FOcorrencias[I].Y := NovosLens[I];
      Inc(AcumuladoDelta, Delta);
    end;

    // Posiciona o cursor nativo no final da primeira ocorrencia
    SelStart := FOcorrencias[0].X + FOcorrencias[0].Y;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    InvalidateRect(Handle, nil, True);
  end;

  NotificarMultiCursor;
end;

procedure TWebIBMemo.MoverLinhaAtual(ADirecao: Integer);
var
  LinhaIdx, DestIdx, ColOffset, LineStartChar: Integer;
  Tmp: string;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;

  DestIdx := LinhaIdx + ADirecao;
  if (DestIdx < 0) or (DestIdx >= Lines.Count) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Tmp := Lines[LinhaIdx];
    Lines[LinhaIdx] := Lines[DestIdx];
    Lines[DestIdx] := Tmp;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, DestIdx, 0);
    if ColOffset > Length(Lines[DestIdx]) then
      ColOffset := Length(Lines[DestIdx]);
    SelStart := LineStartChar + ColOffset;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
end;

procedure TWebIBMemo.DuplicarLinhaAtual(ADirecao: Integer);
var
  LinhaIdx, NovoIdx, ColOffset, LineStartChar: Integer;
  TextoLinha: string;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  TextoLinha := Lines[LinhaIdx];

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    if ADirecao > 0 then
    begin
      NovoIdx := LinhaIdx + 1;
      Lines.Insert(NovoIdx, TextoLinha);
    end
    else
    begin
      NovoIdx := LinhaIdx;
      Lines.Insert(NovoIdx, TextoLinha);
    end;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NovoIdx, 0);
    if ColOffset > Length(TextoLinha) then
      ColOffset := Length(TextoLinha);
    SelStart := LineStartChar + ColOffset;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
end;

procedure TWebIBMemo.ExcluirLinhaAtual;
var
  LinhaIdx, LineStartChar: Integer;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  if Lines.Count = 0 then Exit;
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Lines.Delete(LinhaIdx);
    if LinhaIdx >= Lines.Count then
      LinhaIdx := Lines.Count - 1;
    if LinhaIdx >= 0 then
    begin
      LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
      SelStart := LineStartChar;
    end
    else
      SelStart := 0;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
end;

procedure TWebIBMemo.SelecionarLinhaAtual;
var
  LinhaIdx, LineStartChar, LineLen: Integer;
begin
  LimparMultiCursor;
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  LineLen := Length(Lines[LinhaIdx]);
  SelStart := LineStartChar;
  SelLength := LineLen;
end;

procedure TWebIBMemo.CopiarLinhaAtual;
var
  LinhaIdx: Integer;
begin
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx >= 0) and (LinhaIdx < Lines.Count) then
    Clipboard.AsText := Lines[LinhaIdx] + #13#10;
end;

procedure TWebIBMemo.InserirLinhaAcimaOuAbaixo(AAcima: Boolean);
var
  LinhaIdx, NovoIdx, LineStartChar: Integer;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if LinhaIdx < 0 then LinhaIdx := 0;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    if AAcima then
    begin
      NovoIdx := LinhaIdx;
      Lines.Insert(NovoIdx, '');
    end
    else
    begin
      NovoIdx := LinhaIdx + 1;
      if NovoIdx > Lines.Count then
        Lines.Add('')
      else
        Lines.Insert(NovoIdx, '');
    end;

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NovoIdx, 0);
    SelStart := LineStartChar;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
end;

procedure TWebIBMemo.AlternarMarcadorLinha;
var
  LinhaIdx, LineStartChar, ColOffset: Integer;
  S: string;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  S := Lines[LinhaIdx];

  if Copy(TrimLeft(S), 1, 2) = '- ' then
  begin
    Delete(S, Pos('- ', S), 2);
    Dec(ColOffset, 2);
    if ColOffset < 0 then ColOffset := 0;
  end
  else
  begin
    S := '- ' + S;
    Inc(ColOffset, 2);
  end;

  Lines[LinhaIdx] := S;
  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  SelStart := LineStartChar + ColOffset;
  SelLength := 0;
end;

function TWebIBMemo.TentarExpandirSnippetNoTab: Boolean;
var
  S, Prefixo, ConteudoSnippet: string;
  PosCursor, Ini: Integer;
  Expandir: Boolean;
begin
  Result := False;
  if not Assigned(FOnExpandirPrefixo) then Exit;
  if SelLength > 0 then Exit;

  S := Text;
  PosCursor := SelStart; // 0-based
  if (PosCursor <= 0) or (PosCursor > Length(S)) then Exit;

  Ini := PosCursor;
  while (Ini > 0) and (S[Ini] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '-']) do
    Dec(Ini);

  if Ini = PosCursor then Exit;
  Prefixo := Copy(S, Ini + 1, PosCursor - Ini);

  ConteudoSnippet := '';
  Expandir := False;
  FOnExpandirPrefixo(Self, Prefixo, ConteudoSnippet, Expandir);

  if Expandir and (ConteudoSnippet <> '') then
  begin
    GarantirEdicaoDataset;
    SelStart := Ini;
    SelLength := PosCursor - Ini;
    SelText := ConteudoSnippet;
    Result := True;
  end;
end;

procedure TWebIBMemo.IndentarOuDesindentarLinha(ADesindentar: Boolean);
var
  LinhaIdx, LineStartChar, ColOffset: Integer;
  S: string;
begin
  GarantirEdicaoDataset;
  if ADesindentar then
  begin
    LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
    if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;
    LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
    ColOffset := SelStart - LineStartChar;
    S := Lines[LinhaIdx];
    if Copy(S, 1, 2) = '  ' then
    begin
      Delete(S, 1, 2);
      Lines[LinhaIdx] := S;
      Dec(ColOffset, 2);
      if ColOffset < 0 then ColOffset := 0;
      SelStart := LineStartChar + ColOffset;
    end
    else if (Length(S) > 0) and (S[1] in [' ', #9]) then
    begin
      Delete(S, 1, 1);
      Lines[LinhaIdx] := S;
      Dec(ColOffset, 1);
      if ColOffset < 0 then ColOffset := 0;
      SelStart := LineStartChar + ColOffset;
    end;
  end
  else
  begin
    SelText := '  ';
  end;
end;

procedure TWebIBMemo.ExcluirPalavraAEsquerda;
var
  S: string;
  PosIni, PosFim: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;

  GarantirEdicaoDataset;

  if SelLength > 0 then
  begin
    SelText := '';
    Exit;
  end;

  S := Text;
  PosFim := SelStart; // 0-based index
  if PosFim <= 0 then Exit;

  PosIni := PosFim;

  // 1. Pula espacos ou tabulacoes imediatamente a esquerda
  while (PosIni > 0) and (S[PosIni] in [' ', #9]) do
    Dec(PosIni);

  // 2. Se encontrou quebra de linha, apaga a quebra de linha
  if (PosIni > 0) and (S[PosIni] in [#13, #10]) then
  begin
    while (PosIni > 0) and (S[PosIni] in [#13, #10]) do
      Dec(PosIni);
  end
  else if (PosIni > 0) and EhCaracterePalavra(S[PosIni]) then
  begin
    while (PosIni > 0) and EhCaracterePalavra(S[PosIni]) do
      Dec(PosIni);
  end
  else if PosIni > 0 then
  begin
    while (PosIni > 0) and not EhCaracterePalavra(S[PosIni]) and
          not (S[PosIni] in [' ', #9, #13, #10]) do
      Dec(PosIni);
  end;

  SelStart := PosIni;
  SelLength := PosFim - PosIni;
  SelText := '';
end;

procedure TWebIBMemo.ExcluirPalavraADireita;
var
  S: string;
  PosIni, PosFim, Tam: Integer;
begin
  if MultiCursorAtivo then
    LimparMultiCursor;

  GarantirEdicaoDataset;

  if SelLength > 0 then
  begin
    SelText := '';
    Exit;
  end;

  S := Text;
  Tam := Length(S);
  PosIni := SelStart + 1; // 1-based index in S
  if PosIni > Tam then Exit;

  PosFim := PosIni;

  // 1. Pula espacos ou tabulacoes a direita
  while (PosFim <= Tam) and (S[PosFim] in [' ', #9]) do
    Inc(PosFim);

  if (PosFim <= Tam) and (S[PosFim] in [#13, #10]) then
  begin
    while (PosFim <= Tam) and (S[PosFim] in [#13, #10]) do
      Inc(PosFim);
  end
  else if (PosFim <= Tam) and EhCaracterePalavra(S[PosFim]) then
  begin
    while (PosFim <= Tam) and EhCaracterePalavra(S[PosFim]) do
      Inc(PosFim);
  end
  else if PosFim <= Tam then
  begin
    while (PosFim <= Tam) and not EhCaracterePalavra(S[PosFim]) and
          not (S[PosFim] in [' ', #9, #13, #10]) do
      Inc(PosFim);
  end;

  SelStart := PosIni - 1;
  SelLength := PosFim - PosIni;
  SelText := '';
end;

procedure TWebIBMemo.TransformarCaixaTexto(AModo: Integer);
var
  S, T: string;
  PosIni, Len, Idx: Integer;
  NovaPalavra: Boolean;
begin
  GarantirEdicaoDataset;
  if SelLength > 0 then
  begin
    PosIni := SelStart;
    Len := SelLength;
    S := SelText;
  end
  else
  begin
    ExtrairPalavraNoCursor(PosIni, Len, S);
    if Len = 0 then Exit;
    SelStart := PosIni;
    SelLength := Len;
  end;

  case AModo of
    0: T := AnsiUpperCase(S);
    1: T := AnsiLowerCase(S);
    2:
    begin
      T := AnsiLowerCase(S);
      NovaPalavra := True;
      for Idx := 1 to Length(T) do
      begin
        if T[Idx] in [' ', #9, #13, #10, '-', '_', '/', '(', '[', '{', '.', ',', ':', ';', '*', '"', #39] then
          NovaPalavra := True
        else if NovaPalavra then
        begin
          T[Idx] := AnsiUpperCase(T[Idx])[1];
          NovaPalavra := False;
        end;
      end;
    end;
  end;

  SelText := T;
  SelStart := PosIni;
  SelLength := Length(T);
end;

procedure TWebIBMemo.AlternarNegritoMarkdown;
var
  S, T: string;
  PosIni, Len: Integer;
begin
  GarantirEdicaoDataset;
  if SelLength > 0 then
  begin
    PosIni := SelStart;
    Len := SelLength;
    S := SelText;

    if (Length(S) >= 4) and (Copy(S, 1, 2) = '**') and (Copy(S, Length(S) - 1, 2) = '**') then
    begin
      T := Copy(S, 3, Length(S) - 4);
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end
    else if (Length(S) >= 2) and (S[1] = '*') and (S[Length(S)] = '*') then
    begin
      T := Copy(S, 2, Length(S) - 2);
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end
    else
    begin
      T := '**' + S + '**';
      SelText := T;
      SelStart := PosIni;
      SelLength := Length(T);
    end;
  end
  else
  begin
    PosIni := SelStart;
    SelText := '****';
    SelStart := PosIni + 2;
    SelLength := 0;
  end;
end;

procedure TWebIBMemo.JuntarLinhas;
var
  LinhaIdx, LineStartChar: Integer;
  Linha1, Linha2, NovaLinha: string;
begin
  LimparMultiCursor;
  GarantirEdicaoDataset;

  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count - 1) then Exit;

  SendMessage(Handle, WM_SETREDRAW, 0, 0);
  try
    Linha1 := Lines[LinhaIdx];
    Linha2 := TrimLeft(Lines[LinhaIdx + 1]);

    if (Length(Linha1) > 0) and (Linha1[Length(Linha1)] <> ' ') and (Length(Linha2) > 0) then
      NovaLinha := Linha1 + ' ' + Linha2
    else
      NovaLinha := Linha1 + Linha2;

    Lines[LinhaIdx] := NovaLinha;
    Lines.Delete(LinhaIdx + 1);

    LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
    SelStart := LineStartChar + Length(Linha1) + 1;
    SelLength := 0;
  finally
    SendMessage(Handle, WM_SETREDRAW, 1, 0);
    Invalidate;
  end;
end;

procedure TWebIBMemo.SmartHome(ASelect: Boolean);
var
  LinhaIdx, LineStartChar, ColOffset, PrimeiroNaoBranco: Integer;
  S: string;
  NovoSelStart, CursorFim: Integer;
begin
  LinhaIdx := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
  if (LinhaIdx < 0) or (LinhaIdx >= Lines.Count) then Exit;

  LineStartChar := SendMessage(Handle, EM_LINEINDEX, LinhaIdx, 0);
  ColOffset := SelStart - LineStartChar;
  S := Lines[LinhaIdx];

  PrimeiroNaoBranco := 0;
  while (PrimeiroNaoBranco < Length(S)) and (S[PrimeiroNaoBranco + 1] in [' ', #9]) do
    Inc(PrimeiroNaoBranco);

  if ColOffset = PrimeiroNaoBranco then
    NovoSelStart := LineStartChar
  else
    NovoSelStart := LineStartChar + PrimeiroNaoBranco;

  if ASelect then
  begin
    CursorFim := SelStart + SelLength;
    if NovoSelStart < CursorFim then
    begin
      SelStart := NovoSelStart;
      SelLength := CursorFim - NovoSelStart;
    end
    else
    begin
      SelStart := CursorFim;
      SelLength := NovoSelStart - CursorFim;
    end;
  end
  else
  begin
    SelStart := NovoSelStart;
    SelLength := 0;
  end;
end;

procedure TWebIBMemo.EnvolverSelecao(AOpen, AClose: Char);
var
  PosIni, Len: Integer;
  S: string;
begin
  PosIni := SelStart;
  Len := SelLength;
  S := SelText;
  SelText := AOpen + S + AClose;
  SelStart := PosIni + 1;
  SelLength := Len;
end;

function ExecutarPromptWebInput(const ATitulo, APrompt, APlaceholder,
  AConfirmCaption, AShortcutHint: string; var AValor: string): Boolean;
begin
  if Assigned(WebInputPromptHook) then
    Result := WebInputPromptHook(ATitulo, APrompt, APlaceholder,
      AConfirmCaption, AShortcutHint, AValor)
  else
    Result := InputQuery(ATitulo, APrompt, AValor);
end;

procedure TWebIBMemo.LocalizarTexto(ANovoPrompt: Boolean; ADirecao: Integer);
var
  S, SUpper, AlvoUpper, Termo: string;
  PosInicio, PosEncontrada, Len: Integer;
begin
  Termo := FTextoUltimaBusca;
  if ANovoPrompt then
  begin
    if SelLength > 0 then
      Termo := SelText;
    if not ExecutarPromptWebInput('Localizar nos Destaques (VS Code)',
      'Texto a pesquisar:', 'Digite o termo para localizar...',
      'Localizar', 'Ctrl+F', Termo) then
      Exit;
    if Trim(Termo) = '' then Exit;
    FTextoUltimaBusca := Termo;
  end;

  if FTextoUltimaBusca = '' then Exit;

  S := Text;
  SUpper := AnsiUpperCase(S);
  AlvoUpper := AnsiUpperCase(FTextoUltimaBusca);
  Len := Length(AlvoUpper);

  if ADirecao >= 0 then
  begin
    PosInicio := SelStart + SelLength + 1;
    if PosInicio > Length(S) then
      PosInicio := 1;

    PosEncontrada := Pos(AlvoUpper, Copy(SUpper, PosInicio, Length(SUpper)));
    if PosEncontrada > 0 then
      PosEncontrada := PosInicio + PosEncontrada - 1
    else
      PosEncontrada := Pos(AlvoUpper, Copy(SUpper, 1, PosInicio - 1));
  end
  else
  begin
    PosEncontrada := 0;
    PosInicio := SelStart;
    while PosInicio >= 1 do
    begin
      if Copy(SUpper, PosInicio, Len) = AlvoUpper then
      begin
        PosEncontrada := PosInicio;
        Break;
      end;
      Dec(PosInicio);
    end;
    if PosEncontrada = 0 then
    begin
      PosInicio := Length(SUpper) - Len + 1;
      while PosInicio > SelStart do
      begin
        if Copy(SUpper, PosInicio, Len) = AlvoUpper then
        begin
          PosEncontrada := PosInicio;
          Break;
        end;
        Dec(PosInicio);
      end;
    end;
  end;

  if PosEncontrada > 0 then
  begin
    SelStart := PosEncontrada - 1;
    SelLength := Len;
    Perform(EM_SCROLLCARET, 0, 0);
  end;
end;

procedure TWebIBMemo.IrParaLinha;
var
  NumLinhaStr: string;
  NumLinha, LineStartChar: Integer;
begin
  NumLinhaStr := IntToStr(SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0) + 1);
  if not ExecutarPromptWebInput('Ir para Linha (VS Code - Ctrl+G)',
    'N'#250'mero da linha (1 a ' + IntToStr(Lines.Count) + '):',
    'Ex: 1, 42, 120...', 'Ir para Linha', 'Ctrl+G', NumLinhaStr) then
    Exit;

  NumLinha := StrToIntDef(Trim(NumLinhaStr), 0) - 1;
  if (NumLinha >= 0) and (NumLinha < Lines.Count) then
  begin
    LineStartChar := SendMessage(Handle, EM_LINEINDEX, NumLinha, 0);
    SelStart := LineStartChar;
    SelLength := 0;
    Perform(EM_SCROLLCARET, 0, 0);
  end;
end;

procedure TWebIBMemo.PularParaDelimitadorCorrespondente;
var
  S: string;
  PosCur, I, Depth, Tam: Integer;
  Ch, Par: Char;
  Frente: Boolean;
begin
  S := Text;
  Tam := Length(S);
  PosCur := SelStart + 1;
  if (PosCur < 1) or (PosCur > Tam) then Exit;

  Ch := S[PosCur];
  Frente := True;
  Par := #0;

  case Ch of
    '(': begin Par := ')'; Frente := True; end;
    ')': begin Par := '('; Frente := False; end;
    '[': begin Par := ']'; Frente := True; end;
    ']': begin Par := '['; Frente := False; end;
    '{': begin Par := '}'; Frente := True; end;
    '}': begin Par := '{'; Frente := False; end;
    '"': begin Par := '"'; Frente := True; end;
    #39: begin Par := #39; Frente := True; end;
    '*': begin Par := '*'; Frente := True; end;
  else
    if (PosCur > 1) and (S[PosCur - 1] in [')', ']', '}', '"', #39, '*']) then
    begin
      Dec(PosCur);
      Ch := S[PosCur];
      case Ch of
        ')': begin Par := '('; Frente := False; end;
        ']': begin Par := '['; Frente := False; end;
        '}': begin Par := '{'; Frente := False; end;
        '"': begin Par := '"'; Frente := False; end;
        #39: begin Par := #39; Frente := False; end;
        '*': begin Par := '*'; Frente := False; end;
      end;
    end
    else
      Exit;
  end;

  if Par = #0 then Exit;

  Depth := 1;
  if Frente then
  begin
    for I := PosCur + 1 to Tam do
    begin
      if (Ch <> Par) and (S[I] = Ch) then
        Inc(Depth)
      else if S[I] = Par then
      begin
        Dec(Depth);
        if Depth = 0 then
        begin
          SelStart := I - 1;
          SelLength := 0;
          Perform(EM_SCROLLCARET, 0, 0);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for I := PosCur - 1 downto 1 do
    begin
      if (Ch <> Par) and (S[I] = Ch) then
        Inc(Depth)
      else if S[I] = Par then
      begin
        Dec(Depth);
        if Depth = 0 then
        begin
          SelStart := I - 1;
          SelLength := 0;
          Perform(EM_SCROLLCARET, 0, 0);
          Exit;
        end;
      end;
    end;
  end;
end;

procedure TWebIBMemo.ExibirGuiaAtalhosVSCode;
var
  Msg: string;
begin
  Msg :=
    'ATALHOS DO VISUAL STUDIO CODE NO EDITOR DE DESTAQUES' + #13#10 +
    '-----------------------------------------------------------------------------------' + #13#10 +
    '[EDI'#199#195'O E SELE'#199#195'O MULTI-CURSOR]' + #13#10 +
    '  - Ctrl + D : Seleciona a palavra e adiciona a pr'#243'xima ocorr'#234'ncia' + #13#10 +
    '  - Ctrl + U : Desfaz a adi'#231#227'o do '#250'ltimo cursor (Cursor Undo)' + #13#10 +
    '  - Ctrl + Shift + L : Seleciona TODAS as ocorr'#234'ncias no texto' + #13#10 +
    '  - Ctrl + L : Seleciona a linha inteira atual' + #13#10 +
    '  - ESC : Sai do modo multi-cursor' + #13#10#13#10 +
    '[MANIPULA'#199#195'O DE LINHAS]' + #13#10 +
    '  - Alt + Seta Cima / Baixo : Move a linha atual' + #13#10 +
    '  - Shift + Alt + Seta Cima / Baixo (ou Ctrl+Shift+D) : Duplica a linha' + #13#10 +
    '  - Ctrl + Shift + K : Exclui a linha atual' + #13#10 +
    '  - Ctrl + Enter : Insere linha em branco abaixo' + #13#10 +
    '  - Ctrl + Shift + Enter : Insere linha em branco acima' + #13#10 +
    '  - Ctrl + C (sem sele'#231#227'o) : Copia a linha inteira (+ CRLF)' + #13#10 +
    '  - Ctrl + X (sem sele'#231#227'o) : Recorta a linha inteira (+ CRLF)' + #13#10 +
    '  - Ctrl + J : Junta a linha atual com a pr'#243'xima (Join Lines)' + #13#10 +
    '  - Ctrl + / ou Ctrl + ; : Alterna marcador de t'#243'pico (- )' + #13#10#13#10 +
    '[PALAVRAS E TEXTO]' + #13#10 +
    '  - Ctrl + Backspace : Apaga a palavra '#224' esquerda' + #13#10 +
    '  - Ctrl + Delete : Apaga a palavra '#224' direita' + #13#10 +
    '  - Ctrl + B : Alterna negrito Markdown (**texto**)' + #13#10 +
    '  - Ctrl + Shift + U : Converte sele'#231#227'o ou palavra para MAI'#218'SCULAS' + #13#10 +
    '  - Ctrl + Shift + Y : Converte sele'#231#227'o ou palavra para min'#250'sculas' + #13#10 +
    '  - Shift + Alt + C : Capitaliza Palavras (Title Case)' + #13#10 +
    '  - Auto-Wrap : Digite (, [, {, ", #39, *, `, < ou _ sobre sele'#231#227'o para envolver' + #13#10#13#10 +
    '[NAVEGA'#199#195'O E BUSCA]' + #13#10 +
    '  - Home inteligente : 1'#186' toque pula para texto, 2'#186' coluna 0' + #13#10 +
    '  - Ctrl + F : Localizar texto' + #13#10 +
    '  - F3 / Shift + F3 : Localizar pr'#243'ximo / anterior' + #13#10 +
    '  - Ctrl + G : Ir para n'#250'mero de linha' + #13#10 +
    '  - Ctrl + Shift + \ : Pula para delimitador correspondente' + #13#10 +
    '  - Ctrl + Z / Ctrl + Y : Desfazer / Refazer' + #13#10 +
    '  - [prefixo] + Tab : Expande Snippet cadastrado (ex: ceia + Tab)' + #13#10 +
    '  - Tab / Shift + Tab : Indentar / Desindentar 2 espa'#231'os' + #13#10 +
    '  - Ctrl + S : Salvar destaques';
  ShowMessage(Msg);
end;

procedure TWebIBMemo.CNKeyDown(var Message: TWMKeyDown);
begin
  // Permite capturar Tab dentro do Memo sem que o Form mude de foco
  if Message.CharCode = VK_TAB then
  begin
    KeyDown(Message.CharCode, KeyDataToShiftState(Message.KeyData));
    if Message.CharCode = 0 then
    begin
      Message.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TWebIBMemo.KeyDown(var Key: Word; Shift: TShiftState);
begin
  FSuprimirProximoKeyPress := False;

  // ESC: sai do Modo Multi-Cursor (Ctrl+D)
  if (Key = VK_ESCAPE) and MultiCursorAtivo then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    LimparMultiCursor;
    Exit;
  end;

  // Ctrl + Backspace: Apaga a palavra inteira a esquerda (evita caractere #127 no Windows)
  if (Key = VK_BACK) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExcluirPalavraAEsquerda;
    Exit;
  end;

  // Ctrl + Delete: Apaga a palavra a direita
  if (Key = VK_DELETE) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExcluirPalavraADireita;
    Exit;
  end;

  // Home inteligente (Smart Home): 1a vez salta para o 1o caractere nao-branco, 2a vez coluna 0
  if (Key = VK_HOME) and not (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    SmartHome(ssShift in Shift);
    Exit;
  end;

  // Ctrl + D: Seleciona a palavra atual e adiciona a proxima ocorrencia igual
  if (Key = Ord('D')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExecutarCtrlD;
    Exit;
  end;

  // Ctrl + U: Desfaz o ultimo cursor adicionado (Cursor Undo no Multi-Cursor)
  if (Key = Ord('U')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if MultiCursorAtivo then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      DesfazerUltimoCursor;
      Exit;
    end;
  end;

  // Ctrl + Shift + L: Seleciona TODAS as ocorrencias da palavra atual no texto
  if (Key = Ord('L')) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExecutarSelecionarTodasOcorrencias;
    Exit;
  end;

  // Ctrl + Shift + K: Exclui a linha inteira atual
  if (Key = Ord('K')) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    ExcluirLinhaAtual;
    Exit;
  end;

  // Ctrl + Shift + D ou Shift + Alt + Baixo: Duplica a linha atual para baixo
  if ((Key = Ord('D')) and (ssCtrl in Shift) and (ssShift in Shift)) or
     ((Key = VK_DOWN) and (ssAlt in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    DuplicarLinhaAtual(1);
    Exit;
  end;

  // Shift + Alt + Cima: Duplica a linha atual para cima
  if (Key = VK_UP) and (ssAlt in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    DuplicarLinhaAtual(-1);
    Exit;
  end;

  // Alt + Seta Cima / Alt + Seta Baixo: Move a linha atual para cima ou para baixo
  if (Key = VK_UP) and (ssAlt in Shift) and not (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    MoverLinhaAtual(-1);
    Exit;
  end;

  if (Key = VK_DOWN) and (ssAlt in Shift) and not (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    MoverLinhaAtual(1);
    Exit;
  end;

  // Ctrl + L: Seleciona a linha inteira atual
  if (Key = Ord('L')) and (ssCtrl in Shift) and not (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    SelecionarLinhaAtual;
    Exit;
  end;

  // Ctrl + Enter / Ctrl + Shift + Enter: Insere nova linha abaixo ou acima
  if (Key = VK_RETURN) and (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    InserirLinhaAcimaOuAbaixo(ssShift in Shift);
    Exit;
  end;

  // Ctrl + C (sem selecao): Copia a linha inteira atual (+ CRLF) para a area de transferencia
  if (Key = Ord('C')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if SelLength = 0 then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      CopiarLinhaAtual;
      Exit;
    end;
  end;

  // Ctrl + X (sem selecao): Recorta a linha inteira atual (+ CRLF) e a exclui
  if (Key = Ord('X')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    if SelLength = 0 then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      CopiarLinhaAtual;
      ExcluirLinhaAtual;
      Exit;
    end;
  end;

  // Ctrl + J: Junta a linha atual com a proxima linha (Join Lines)
  if (Key = Ord('J')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    JuntarLinhas;
    Exit;
  end;

  // Ctrl + B: Alterna negrito Markdown (**texto**) na selecao ou insere ****
  if (Key = Ord('B')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarNegritoMarkdown;
    Exit;
  end;

  // Ctrl + Shift + U: Transforma o texto selecionado (ou palavra atual) em MAIUSCULAS
  if (Key = Ord('U')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    TransformarCaixaTexto(0);
    Exit;
  end;

  // Ctrl + Shift + Y: Transforma o texto selecionado (ou palavra atual) em minusculas
  if (Key = Ord('Y')) and (ssCtrl in Shift) and (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    TransformarCaixaTexto(1);
    Exit;
  end;

  // Shift + Alt + C: Transforma o texto em Capitalizado / Title Case
  if (Key = Ord('C')) and (ssAlt in Shift) and (ssShift in Shift) and not (ssCtrl in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    TransformarCaixaTexto(2);
    Exit;
  end;

  // Ctrl + / ou Ctrl + ; : Alterna marcador "- " no inicio da linha
  if ((Key in [191, 193, 186]) or (Key = VK_DIVIDE)) and (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    AlternarMarcadorLinha;
    Exit;
  end;

  // Ctrl + F: Localizar texto (Busca rapida)
  if (Key = Ord('F')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    LocalizarTexto(True, 1);
    Exit;
  end;

  // F3 / Shift + F3: Localizar proximo / anterior
  if (Key = VK_F3) and not (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if ssShift in Shift then
      LocalizarTexto(False, -1)
    else
      LocalizarTexto(False, 1);
    Exit;
  end;

  // Ctrl + G: Ir para linha (Go to Line)
  if (Key = Ord('G')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    IrParaLinha;
    Exit;
  end;

  // Ctrl + Y ou Ctrl + Shift + Z: Redo (Refazer)
  if ((Key = Ord('Y')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift)) or
     ((Key = Ord('Z')) and (ssCtrl in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    SendMessage(Handle, EM_UNDO, 0, 0);
    Exit;
  end;

  // Ctrl + Shift + \: Pula para o delimitador/par correspondente (), [], {}, "", '', **
  if (Key = 220) and (ssCtrl in Shift) and (ssShift in Shift) then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    PularParaDelimitadorCorrespondente;
    Exit;
  end;

  // Tab / Shift + Tab: Expande prefixo de Snippet (ex: ceia + Tab) ou indenta
  if Key = VK_TAB then
  begin
    Key := 0;
    FSuprimirProximoKeyPress := True;
    if MultiCursorAtivo then
      LimparMultiCursor;

    if not (ssShift in Shift) then
    begin
      if not TentarExpandirSnippetNoTab then
        IndentarOuDesindentarLinha(False);
    end
    else
      IndentarOuDesindentarLinha(True);
    Exit;
  end;

  // Se o Modo Multi-Cursor estiver ativo, intercepta Backspace, Delete, Ctrl+V e Setas
  if MultiCursorAtivo then
  begin
    if Key = VK_BACK then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      AplicarTextoMultiCursor('', 1);
      Exit;
    end
    else if Key = VK_DELETE then
    begin
      Key := 0;
      FSuprimirProximoKeyPress := True;
      AplicarTextoMultiCursor('', 2);
      Exit;
    end
    else if (Key = Ord('V')) and (ssCtrl in Shift) then
    begin
      if Clipboard.HasFormat(CF_TEXT) then
      begin
        Key := 0;
        FSuprimirProximoKeyPress := True;
        AplicarTextoMultiCursor(Clipboard.AsText, 0);
        Exit;
      end;
    end
    else if Key in [VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_HOME, VK_END, VK_PRIOR, VK_NEXT] then
    begin
      LimparMultiCursor;
    end;
  end;

  inherited KeyDown(Key, Shift);
end;

procedure TWebIBMemo.KeyPress(var Key: Char);
begin
  if FSuprimirProximoKeyPress then
  begin
    FSuprimirProximoKeyPress := False;
    Key := #0;
    Exit;
  end;

  if Key = #9 then
  begin
    Key := #0;
    Exit;
  end;

  // Suprime caractere #127 (Ctrl+Backspace no Windows Edit)
  if Key = #127 then
  begin
    Key := #0;
    Exit;
  end;

  if MultiCursorAtivo then
  begin
    if Key = #27 then // ESC
    begin
      Key := #0;
      LimparMultiCursor;
      Exit;
    end
    else if Key = #8 then // Backspace ja tratado no KeyDown
    begin
      Key := #0;
      Exit;
    end
    else if Key = #13 then // Enter encerra o modo multi-cursor
    begin
      LimparMultiCursor;
    end
    else if Byte(Key) >= 32 then
    begin
      AplicarTextoMultiCursor(Key, 0);
      Key := #0;
      Exit;
    end;
  end;

  // Auto-Surround no estilo VS Code: ao selecionar texto e digitar delimitadores,
  // envolve a selecao em vez de substitui-la
  if (SelLength > 0) and not MultiCursorAtivo and
     (Key in ['(', '[', '{', '"', #39, '*', '`', '<', '_']) then
  begin
    GarantirEdicaoDataset;
    case Key of
      '(': EnvolverSelecao('(', ')');
      '[': EnvolverSelecao('[', ']');
      '{': EnvolverSelecao('{', '}');
      '"': EnvolverSelecao('"', '"');
      #39: EnvolverSelecao(#39, #39);
      '*': EnvolverSelecao('*', '*');
      '`': EnvolverSelecao('`', '`');
      '<': EnvolverSelecao('<', '>');
      '_': EnvolverSelecao('_', '_');
    end;
    Key := #0;
    Exit;
  end;

  inherited KeyPress(Key);
end;

procedure TWebIBMemo.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MultiCursorAtivo then
    LimparMultiCursor;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TWebIBMemo.DesenharOverlayMultiCursor;
var
  DC: HDC;
  MemCanvas: TCanvas;
  I, StartPos, Len, PtX, PtY, WordW, LineH: Integer;
  LRes: LRESULT;
  S, Trecho: string;
  BoxR: TRect;
begin
  if not MultiCursorAtivo or not HandleAllocated or not IsWindowVisible(Handle) then Exit;

  DC := GetDC(Handle);
  if DC = 0 then Exit;
  MemCanvas := TCanvas.Create;
  try
    MemCanvas.Handle := DC;
    MemCanvas.Font.Assign(Font);
    S := Text;
    LineH := Abs(Font.Height) + 5;
    if LineH < 16 then LineH := 16;

    for I := 0 to High(FOcorrencias) do
    begin
      StartPos := FOcorrencias[I].X;
      Len      := FOcorrencias[I].Y;
      PtX      := 0;
      PtY      := 0;
      if StartPos < 0 then Continue;

      if (StartPos >= Length(S)) and (StartPos > 0) then
      begin
        LRes := SendMessage(Handle, EM_POSFROMCHAR, StartPos - 1, 0);
        if LRes = -1 then Continue;
        PtX := SmallInt(LoWord(LRes)) + MemCanvas.TextWidth(Copy(S, StartPos, 1));
        PtY := SmallInt(HiWord(LRes));
      end
      else
      begin
        LRes := SendMessage(Handle, EM_POSFROMCHAR, StartPos, 0);
        if LRes = -1 then Continue;
        PtX := SmallInt(LoWord(LRes));
        PtY := SmallInt(HiWord(LRes));
      end;

      if (PtY < -LineH) or (PtY > ClientHeight) then Continue;

      Trecho := Copy(S, StartPos + 1, Len);
      WordW := MemCanvas.TextWidth(Trecho);

      if Len > 0 then
      begin
        BoxR := Rect(PtX - 1, PtY, PtX + WordW + 2, PtY + LineH);

        // Moldura Azul Royal (#2563EB) destacando cada ocorrencia selecionada
        MemCanvas.Brush.Style := bsClear;
        MemCanvas.Pen.Style := psSolid;
        MemCanvas.Pen.Width := 2;
        MemCanvas.Pen.Color := RGB(37, 99, 235);
        MemCanvas.Rectangle(BoxR.Left, BoxR.Top, BoxR.Right, BoxR.Bottom);

        // Cursor vertical pulsante na ponta direita de cada ocorrencia
        MemCanvas.Pen.Width := 2;
        MemCanvas.Pen.Color := RGB(29, 78, 216);
        MemCanvas.MoveTo(BoxR.Right, BoxR.Top - 1);
        MemCanvas.LineTo(BoxR.Right, BoxR.Bottom + 1);
      end
      else
      begin
        // Multi-Cursores com largura zero (ex: apos apagar a palavra com Backspace)
        MemCanvas.Pen.Style := psSolid;
        MemCanvas.Pen.Width := 2;
        MemCanvas.Pen.Color := RGB(37, 99, 235);
        MemCanvas.MoveTo(PtX, PtY);
        MemCanvas.LineTo(PtX, PtY + LineH);
        MemCanvas.MoveTo(PtX - 2, PtY);
        MemCanvas.LineTo(PtX + 3, PtY);
        MemCanvas.MoveTo(PtX - 2, PtY + LineH);
        MemCanvas.LineTo(PtX + 3, PtY + LineH);
      end;
    end;
  finally
    MemCanvas.Handle := 0;
    MemCanvas.Free;
    ReleaseDC(Handle, DC);
  end;
end;

procedure TWebIBMemo.WMPaint(var Message: TWMPaint);
begin
  inherited;
  if MultiCursorAtivo then
    DesenharOverlayMultiCursor;
end;

procedure TWebIBMemo.WMVScroll(var Message: TWMVScroll);
begin
  inherited;
  if MultiCursorAtivo then
    Invalidate;
end;

procedure TWebIBMemo.WMMouseWheel(var Message: TWMMouseWheel);
begin
  inherited;
  if MultiCursorAtivo then
    Invalidate;
end;

procedure TWebIBMemo.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if Parent <> nil then Parent.Invalidate;
end;

procedure TWebIBMemo.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  if MultiCursorAtivo then
    LimparMultiCursor;
  if Parent <> nil then Parent.Invalidate;
end;

procedure Register;
begin
  RegisterComponents('Letras Web SaaS', [
    TWebEdit,
    TWebMemo,
    TWebComboBox,
    TWebIBEdit,
    TWebIBMemo
  ]);
end;

initialization
  Classes.RegisterClasses([TWebEdit, TWebMemo, TWebComboBox, TWebIBEdit, TWebIBMemo]);

end.
