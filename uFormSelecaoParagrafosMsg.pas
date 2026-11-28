unit uFormSelecaoParagrafosMsg;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, CheckLst, ShellAPI, Printers, ComObj, Clipbrd, Math,
  IB_Components, IB_Access,
  uWebButton, uWebLabel, uWebPanel, uWebInput, uWebCheckListBox;

type
  TItemParagrafoSel = class
  public
    IDParagrafo: Integer;
    IDMensagem: Integer;
    CodigoMensagem: string;
    TituloMensagem: string;
    DataFormatada: string;
    LocalSermao: string;
    Traducao: string;
    Ano: Integer;
    NumParagrafo: Integer;
    Texto: string;
    EhFoco: Boolean;
  end;

  TFormSelecaoParagrafosMsg = class(TForm)
    pnlTop: TWebPanel;
    lblTituloSermao: TWebLabel;
    lblSubInfo: TWebLabel;
    btnFechar: TWebButton;
    pnlResumoIA: TWebPanel;
    lblTituloResumo: TWebLabel;
    lblTextoResumo: TWebLabel;
    pnlBarraFerramentas: TWebPanel;
    lblSelecao: TWebLabel;
    lblDe: TWebLabel;
    lblAte: TWebLabel;
    lblTotalMarcados: TWebLabel;
    btnMarcarTodos: TWebButton;
    btnDesmarcarTodos: TWebButton;
    edtParIni: TWebEdit;
    edtParFim: TWebEdit;
    btnMarcarBloco: TWebButton;
    btnRolarParaFoco: TWebButton;
    pnlCorpo: TWebPanel;
    clbParagrafos: TWebCheckListBox;
    pnlRodape: TWebPanel;
    btnExportarWord: TWebButton;
    btnImprimir: TWebButton;
    btnCopiarTexto: TWebButton;
    btnProjetarTelao: TWebButton;
    dlgSalvarDocx: TSaveDialog;
    dlgImprimir: TPrintDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnFecharClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure clbParagrafosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure clbParagrafosMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure clbParagrafosMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure clbParagrafosClick(Sender: TObject);
    procedure clbParagrafosClickCheck(Sender: TObject);
    procedure clbParagrafosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnMarcarTodosClick(Sender: TObject);
    procedure btnDesmarcarTodosClick(Sender: TObject);
    procedure btnMarcarBlocoClick(Sender: TObject);
    procedure btnRolarParaFocoClick(Sender: TObject);
    procedure btnExportarWordClick(Sender: TObject);
    procedure btnImprimirClick(Sender: TObject);
    procedure btnCopiarTextoClick(Sender: TObject);
    procedure btnProjetarTelaoClick(Sender: TObject);
  private
    FListaParagrafos: TList;
    FIDMensagem: Integer;
    FCodigoMsg: string;
    FTituloMsg: string;
    FDataMsg: string;
    FLocalMsg: string;
    FFocoParagrafo: Integer;
    FResumoContexto: string;
    procedure LimparParagrafos;
    procedure AtualizarContador;
    function ObterTotalMarcados: Integer;
    procedure RolarAteParagrafo(AParNum: Integer);
    procedure GerarRTFFormatado(const ACaminhoArq: string);
    procedure GerarDocxViaScript(const ACaminhoDocx: string);
    function CalcularAlturaItemParagrafo(const ATexto: string): Integer;
    procedure RecalcularAlturas;
  public
    procedure AbrirMensagemFocada(const AMensagemId: Integer;
      const ACodigoMsg, ATituloMsg, ADataMsg, ALocalMsg: string;
      const AParagrafoFoco: Integer; const AResumoContexto: string = '');
  end;

var
  FormSelecaoParagrafosMsg: TFormSelecaoParagrafosMsg;

implementation

uses
  udmDados, uWebDialog, uFormBibliaMens;

{$R *.dfm}

{ Helper para desenhar cartoes arredondados }
procedure DrawSmoothRoundRect(ACanvas: TCanvas; const ARect: TRect; ARadius: Integer;
  ABackColor, ABorderColor: TColor; ABorderWidth: Integer = 1);
var
  OldPenColor, OldBrushColor: TColor;
  OldPenWidth: Integer;
  OldBrushStyle: TBrushStyle;
begin
  OldPenColor := ACanvas.Pen.Color;
  OldBrushColor := ACanvas.Brush.Color;
  OldPenWidth := ACanvas.Pen.Width;
  OldBrushStyle := ACanvas.Brush.Style;
  try
    if ABorderWidth <= 0 then
      ACanvas.Pen.Style := psClear
    else
    begin
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Color := ABorderColor;
      ACanvas.Pen.Width := ABorderWidth;
    end;

    if ABackColor = clNone then
      ACanvas.Brush.Style := bsClear
    else
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := ABackColor;
    end;

    ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom, ARadius * 2, ARadius * 2);
  finally
    ACanvas.Pen.Color := OldPenColor;
    ACanvas.Brush.Color := OldBrushColor;
    ACanvas.Pen.Width := OldPenWidth;
    ACanvas.Brush.Style := OldBrushStyle;
  end;
end;

procedure DrawCheckMark(ACanvas: TCanvas; const ARect: TRect; AColor: TColor);
var
  Pts: array[0..2] of TPoint;
  OldPenColor: TColor;
  OldPenWidth: Integer;
begin
  Pts[0] := Point(ARect.Left + 4, ARect.Top + 9);
  Pts[1] := Point(ARect.Left + 7, ARect.Top + 12);
  Pts[2] := Point(ARect.Left + 13, ARect.Top + 5);
  OldPenColor := ACanvas.Pen.Color;
  OldPenWidth := ACanvas.Pen.Width;
  try
    ACanvas.Pen.Color := AColor;
    ACanvas.Pen.Width := 2;
    ACanvas.Polyline(Pts);
  finally
    ACanvas.Pen.Color := OldPenColor;
    ACanvas.Pen.Width := OldPenWidth;
  end;
end;

procedure TFormSelecaoParagrafosMsg.FormCreate(Sender: TObject);
begin
  FListaParagrafos := TList.Create;
  clbParagrafos.DoubleBuffered := True;
end;

procedure TFormSelecaoParagrafosMsg.FormDestroy(Sender: TObject);
begin
  LimparParagrafos;
  FListaParagrafos.Free;
end;

procedure TFormSelecaoParagrafosMsg.LimparParagrafos;
var
  I: Integer;
begin
  for I := 0 to FListaParagrafos.Count - 1 do
    TObject(FListaParagrafos[I]).Free;
  FListaParagrafos.Clear;
  clbParagrafos.Items.Clear;
end;

procedure TFormSelecaoParagrafosMsg.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    Close;
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    btnProjetarTelaoClick(Self);
  end;
end;

procedure TFormSelecaoParagrafosMsg.btnFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFormSelecaoParagrafosMsg.AbrirMensagemFocada(const AMensagemId: Integer;
  const ACodigoMsg, ATituloMsg, ADataMsg, ALocalMsg: string;
  const AParagrafoFoco: Integer; const AResumoContexto: string);
var
  qr: TIB_Query;
  Item: TItemParagrafoSel;
  IdxFoco, I: Integer;
  SqlStr: string;
begin
  FIDMensagem := AMensagemId;
  FCodigoMsg := ACodigoMsg;
  FTituloMsg := ATituloMsg;
  FDataMsg := ADataMsg;
  FLocalMsg := ALocalMsg;
  FFocoParagrafo := AParagrafoFoco;
  FResumoContexto := AResumoContexto;

  lblTituloSermao.Caption := Format('SERM'#195'O: %s', [UpperCase(FTituloMsg)]);
  lblSubInfo.Caption := Format('Data: %s  |  Local: %s  |  C'#243'digo: %s',
    [FDataMsg, FLocalMsg, FCodigoMsg]);

  if Trim(FResumoContexto) <> '' then
  begin
    pnlResumoIA.Visible := True;
    lblTextoResumo.Caption := FResumoContexto;
  end
  else
    pnlResumoIA.Visible := False;

  LimparParagrafos;
  Screen.Cursor := crHourGlass;
  clbParagrafos.Items.BeginUpdate;
  try
    qr := TIB_Query.Create(Self);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;

      if FIDMensagem > 0 then
        SqlStr := Format('SELECT ID_PARAGRAFO, ID_MENSAGEM, CODIGO_MENSAGEM, ANO, NUM_PARAGRAFO, TEXTO ' +
                         'FROM WMB_PARAGRAFOS WHERE ID_MENSAGEM = %d ORDER BY NUM_PARAGRAFO', [FIDMensagem])
      else
        SqlStr := 'SELECT ID_PARAGRAFO, ID_MENSAGEM, CODIGO_MENSAGEM, ANO, NUM_PARAGRAFO, TEXTO ' +
                  'FROM WMB_PARAGRAFOS WHERE CODIGO_MENSAGEM = ' + QuotedStr(FCodigoMsg) + ' ORDER BY NUM_PARAGRAFO';

      qr.SQL.Text := SqlStr;
      qr.Open;

      while not qr.Eof do
      begin
        Item := TItemParagrafoSel.Create;
        Item.IDParagrafo := qr.FieldByName('ID_PARAGRAFO').AsInteger;
        Item.IDMensagem := qr.FieldByName('ID_MENSAGEM').AsInteger;
        Item.CodigoMensagem := qr.FieldByName('CODIGO_MENSAGEM').AsString;
        Item.TituloMensagem := FTituloMsg;
        Item.DataFormatada := FDataMsg;
        Item.LocalSermao := FLocalMsg;
        Item.Ano := qr.FieldByName('ANO').AsInteger;
        Item.NumParagrafo := qr.FieldByName('NUM_PARAGRAFO').AsInteger;
        Item.Texto := qr.FieldByName('TEXTO').AsString;
        Item.EhFoco := (Item.NumParagrafo = FFocoParagrafo);

        FListaParagrafos.Add(Item);
        clbParagrafos.Items.AddObject(IntToStr(Item.NumParagrafo), Item);

        qr.Next;
      end;
      qr.Close;
    finally
      qr.Free;
    end;
  finally
    clbParagrafos.Items.EndUpdate;
    RecalcularAlturas;
    Screen.Cursor := crDefault;
  end;

  lblSubInfo.Caption := Format('Data: %s  |  Local: %s  |  Total de %d par'#225'grafos',
    [FDataMsg, FLocalMsg, clbParagrafos.Items.Count]);

  { Posiciona o foco e marca o paragrafo alvo }
  IdxFoco := -1;
  for I := 0 to clbParagrafos.Items.Count - 1 do
  begin
    Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
    if (Item <> nil) and (Item.NumParagrafo = FFocoParagrafo) then
    begin
      IdxFoco := I;
      clbParagrafos.Checked[I] := True;
      Break;
    end;
  end;

  if IdxFoco >= 0 then
  begin
    clbParagrafos.ItemIndex := IdxFoco;
    RolarAteParagrafo(FFocoParagrafo);
  end
  else if clbParagrafos.Items.Count > 0 then
    clbParagrafos.ItemIndex := 0;

  { Preenche os campos de intervalo com valores uteis ao redor do foco }
  if FFocoParagrafo > 0 then
  begin
    edtParIni.Text := IntToStr(FFocoParagrafo);
    edtParFim.Text := IntToStr(FFocoParagrafo);
  end;

  AtualizarContador;
  RecalcularAlturas;
  ShowModal;
end;

procedure TFormSelecaoParagrafosMsg.RolarAteParagrafo(AParNum: Integer);
var
  I, Idx: Integer;
  Item: TItemParagrafoSel;
begin
  Idx := -1;
  for I := 0 to clbParagrafos.Items.Count - 1 do
  begin
    Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
    if (Item <> nil) and (Item.NumParagrafo = AParNum) then
    begin
      Idx := I;
      Break;
    end;
  end;

  if Idx >= 0 then
  begin
    clbParagrafos.ItemIndex := Idx;
    SendMessage(clbParagrafos.Handle, LB_SETTOPINDEX, Max(0, Idx - 2), 0);
  end;
end;

function TFormSelecaoParagrafosMsg.CalcularAlturaItemParagrafo(const ATexto: string): Integer;
var
  W, HTexto: Integer;
  RCalc: TRect;
begin
  if Trim(ATexto) = '' then
  begin
    Result := 76;
    Exit;
  end;

  W := clbParagrafos.ClientWidth - 76;
  if W < 250 then W := 750;

  clbParagrafos.Canvas.Font.Name := 'Segoe UI';
  clbParagrafos.Canvas.Font.Size := 9;
  clbParagrafos.Canvas.Font.Style := [];

  RCalc := Classes.Rect(0, 0, W, 0);
  HTexto := DrawText(clbParagrafos.Canvas.Handle, PChar(ATexto), Length(ATexto),
    RCalc, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);

  { Layout do card:
    Margem superior fora do card: 3px
    Linha do badge + titulo: 28px
    Altura do texto: HTexto
    Margem inferior dentro do card: 10px
    Margem inferior fora do card: 3px
    Total = HTexto + 44 }
  Result := HTexto + 44;
  if Result < 76 then
    Result := 76;
end;

procedure TFormSelecaoParagrafosMsg.RecalcularAlturas;
var
  I, NewH, CurH: Integer;
  Item: TItemParagrafoSel;
  Changed: Boolean;
begin
  if (clbParagrafos = nil) or (not clbParagrafos.HandleAllocated) then Exit;
  if clbParagrafos.Items.Count = 0 then Exit;

  Changed := False;
  for I := 0 to clbParagrafos.Items.Count - 1 do
  begin
    Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
    if (Item <> nil) and (Item.Texto <> '') then
      NewH := CalcularAlturaItemParagrafo(Item.Texto)
    else
      NewH := 76;

    CurH := SendMessage(clbParagrafos.Handle, LB_GETITEMHEIGHT, I, 0);
    if CurH <> NewH then
    begin
      SendMessage(clbParagrafos.Handle, LB_SETITEMHEIGHT, I, NewH);
      Changed := True;
    end;
  end;
  if Changed then
    clbParagrafos.Invalidate;
end;

procedure TFormSelecaoParagrafosMsg.FormResize(Sender: TObject);
begin
  RecalcularAlturas;
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosMeasureItem(Control: TWinControl;
  Index: Integer; var Height: Integer);
var
  Item: TItemParagrafoSel;
begin
  if (Index >= 0) and (Index < clbParagrafos.Items.Count) then
  begin
    Item := TItemParagrafoSel(clbParagrafos.Items.Objects[Index]);
    if (Item <> nil) and (Item.Texto <> '') then
    begin
      Height := CalcularAlturaItemParagrafo(Item.Texto);
      Exit;
    end;
  end;
  Height := 76;
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  if (Button = mbLeft) and (X >= 16) and (X <= 38) then
  begin
    Idx := clbParagrafos.ItemAtPos(Point(X, Y), True);
    if (Idx >= 0) and (Idx < clbParagrafos.Items.Count) then
    begin
      clbParagrafos.Checked[Idx] := not clbParagrafos.Checked[Idx];
      AtualizarContador;
      clbParagrafos.Invalidate;
    end;
  end;
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TItemParagrafoSel;
  CardR, BadgeR, TxtR, BoxR, FullR: TRect;
  Sel, Checked: Boolean;
  BadgeStr, TituloStr: string;
  BgCol, BorderCol, BadgeBg, CheckBorderCol, CheckFillCol: TColor;
  CheckLeft, CheckTop: Integer;
begin
  C := clbParagrafos.Canvas;

  { Limpa o fundo de toda a largura do item, inclusive a coluna de selecao }
  FullR := Classes.Rect(0, Rect.Top, Rect.Right, Rect.Bottom);
  C.Brush.Color := RGB(241, 245, 249);
  C.Brush.Style := bsSolid;
  C.FillRect(FullR);

  if (Index < 0) or (Index >= clbParagrafos.Items.Count) then Exit;
  Item := TItemParagrafoSel(clbParagrafos.Items.Objects[Index]);
  if Item = nil then Exit;

  Sel := (odSelected in State);
  Checked := clbParagrafos.Checked[Index];

  { Card do paragrafo }
  CardR := Classes.Rect(38, Rect.Top + 3, Rect.Right - 8, Rect.Bottom - 3);

  if Item.EhFoco then
  begin
    { Destaque Ouro/Ambar para o paragrafo focado pela IA }
    BgCol := RGB(254, 243, 199);
    BorderCol := RGB(245, 158, 11);
    BadgeBg := RGB(217, 119, 6);
  end
  else if Checked then
  begin
    { Azul suave para paragrafos marcados }
    BgCol := RGB(239, 246, 255);
    BorderCol := RGB(59, 130, 246);
    BadgeBg := RGB(33, 61, 138);
  end
  else if Sel then
  begin
    BgCol := RGB(248, 250, 252);
    BorderCol := RGB(147, 197, 253);
    BadgeBg := RGB(71, 85, 105);
  end
  else
  begin
    BgCol := clWhite;
    BorderCol := RGB(226, 232, 240);
    BadgeBg := RGB(33, 61, 138);
  end;

  DrawSmoothRoundRect(C, CardR, 8, BgCol, BorderCol, 1);

  { Checkbox customizado moderno alinhado no topo da linha (junto ao badge) }
  CheckLeft := 10;
  CheckTop := CardR.Top + 6;
  BoxR := Classes.Rect(CheckLeft, CheckTop, CheckLeft + 18, CheckTop + 18);

  if Checked then
  begin
    if Item.EhFoco then
    begin
      CheckFillCol := RGB(217, 119, 6);
      CheckBorderCol := RGB(180, 83, 9);
    end
    else
    begin
      CheckFillCol := RGB(37, 99, 235);
      CheckBorderCol := RGB(29, 78, 216);
    end;
    DrawSmoothRoundRect(C, BoxR, 4, CheckFillCol, CheckBorderCol, 1);
    DrawCheckMark(C, BoxR, clWhite);
  end
  else
  begin
    DrawSmoothRoundRect(C, BoxR, 4, clWhite, RGB(203, 213, 225), 1);
  end;

  { Badge com o numero do paragrafo }
  BadgeStr := #167' ' + IntToStr(Item.NumParagrafo);
  if Item.EhFoco then
    BadgeStr := #167' ' + IntToStr(Item.NumParagrafo) + ' [FOCO IA]';

  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  BadgeR := Classes.Rect(CardR.Left + 10, CardR.Top + 6,
    CardR.Left + 24 + C.TextWidth(BadgeStr), CardR.Top + 24);

  DrawSmoothRoundRect(C, BadgeR, 5, BadgeBg, BadgeBg, 1);
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Titulo/Origem da Mensagem na linha do badge }
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(100, 116, 139);
  TituloStr := Format('%s (%s)', [Item.TituloMensagem, Item.DataFormatada]);
  C.TextOut(BadgeR.Right + 10, CardR.Top + 8, TituloStr);

  { Texto do paragrafo completo - altura dinamica ajustada sem corte }
  TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 30, CardR.Right - 12, CardR.Bottom - 6);
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [];
  C.Font.Color := RGB(15, 23, 42);
  DrawText(C.Handle, PChar(Item.Texto), Length(Item.Texto), TxtR, DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosClick(Sender: TObject);
begin
  AtualizarContador;
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosClickCheck(Sender: TObject);
begin
  AtualizarContador;
  clbParagrafos.Invalidate;
end;

procedure TFormSelecaoParagrafosMsg.clbParagrafosKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_SPACE then
  begin
    AtualizarContador;
    clbParagrafos.Invalidate;
  end;
end;

procedure TFormSelecaoParagrafosMsg.AtualizarContador;
var
  Total: Integer;
begin
  Total := ObterTotalMarcados;
  lblTotalMarcados.Caption := Format('%d par'#225'grafo(s) selecionado(s)', [Total]);
end;

function TFormSelecaoParagrafosMsg.ObterTotalMarcados: Integer;
var
  I, Cnt: Integer;
begin
  Cnt := 0;
  for I := 0 to clbParagrafos.Items.Count - 1 do
    if clbParagrafos.Checked[I] then
      Inc(Cnt);
  Result := Cnt;
end;

procedure TFormSelecaoParagrafosMsg.btnMarcarTodosClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to clbParagrafos.Items.Count - 1 do
    clbParagrafos.Checked[I] := True;
  AtualizarContador;
  clbParagrafos.Invalidate;
end;

procedure TFormSelecaoParagrafosMsg.btnDesmarcarTodosClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to clbParagrafos.Items.Count - 1 do
    clbParagrafos.Checked[I] := False;
  AtualizarContador;
  clbParagrafos.Invalidate;
end;

procedure TFormSelecaoParagrafosMsg.btnMarcarBlocoClick(Sender: TObject);
var
  IniP, FimP, I, PNum: Integer;
  Item: TItemParagrafoSel;
begin
  IniP := StrToIntDef(Trim(edtParIni.Text), 0);
  FimP := StrToIntDef(Trim(edtParFim.Text), 0);

  if (IniP <= 0) or (FimP <= 0) then
  begin
    WebAlerta('Informe os n'#250'meros inicial e final do bloco de par'#225'grafos.', 'Marcar Bloco');
    Exit;
  end;

  if IniP > FimP then
  begin
    PNum := IniP;
    IniP := FimP;
    FimP := PNum;
  end;

  for I := 0 to clbParagrafos.Items.Count - 1 do
  begin
    Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
    if (Item <> nil) and (Item.NumParagrafo >= IniP) and (Item.NumParagrafo <= FimP) then
      clbParagrafos.Checked[I] := True;
  end;

  AtualizarContador;
  clbParagrafos.Invalidate;
  RolarAteParagrafo(IniP);
end;

procedure TFormSelecaoParagrafosMsg.btnRolarParaFocoClick(Sender: TObject);
begin
  if FFocoParagrafo > 0 then
    RolarAteParagrafo(FFocoParagrafo)
  else if clbParagrafos.Items.Count > 0 then
    RolarAteParagrafo(1);
end;

procedure TFormSelecaoParagrafosMsg.btnCopiarTextoClick(Sender: TObject);
var
  SL: TStringList;
  I: Integer;
  Item: TItemParagrafoSel;
begin
  if ObterTotalMarcados = 0 then
  begin
    WebAlerta('Nenhum par'#225'grafo foi marcado para copiar.', 'Copiar');
    Exit;
  end;

  SL := TStringList.Create;
  try
    SL.Add(Format('=== %s (%s) ===', [FTituloMsg, FDataMsg]));
    if Trim(FResumoContexto) <> '' then
    begin
      SL.Add('Nota Teologica Contextual: ' + FResumoContexto);
      SL.Add('');
    end;

    for I := 0 to clbParagrafos.Items.Count - 1 do
    begin
      if clbParagrafos.Checked[I] then
      begin
        Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
        if Item <> nil then
        begin
          SL.Add(Format(#167'%d - "%s"', [Item.NumParagrafo, Item.Texto]));
          SL.Add('');
        end;
      end;
    end;

    Clipboard.AsText := SL.Text;
    WebSucesso(Format('%d par'#225'grafo(s) copiado(s) para a '#193'rea de Transfer'#234'ncia!', [ObterTotalMarcados]), 'Copiado');
  finally
    SL.Free;
  end;
end;

procedure TFormSelecaoParagrafosMsg.btnProjetarTelaoClick(Sender: TObject);
var
  Item: TItemParagrafoSel;
begin
  if clbParagrafos.ItemIndex < 0 then Exit;
  Item := TItemParagrafoSel(clbParagrafos.Items.Objects[clbParagrafos.ItemIndex]);
  if Item = nil then Exit;

  if FormBibliaMens <> nil then
  begin
    FormBibliaMens.DefinirItemPreview(
      Format(#167'%d - %s (%d)', [Item.NumParagrafo, Item.TituloMensagem, Item.Ano]),
      'WMB ' + Item.Traducao,
      Item.TituloMensagem,
      Item.NumParagrafo,
      Item.NumParagrafo,
      Item.Texto,
      Item.IDMensagem
    );
    FormBibliaMens.ProjetarPreviewAtual(True);
    WebSucesso(Format('Par'#225'grafo '#167'%d projetado no tel'#227'o!', [Item.NumParagrafo]), 'Tel'#227'o');
  end;
end;

function EscaparRtfTexto(const S: string): string;
begin
  Result := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '{', '\{', [rfReplaceAll]);
  Result := StringReplace(Result, '}', '\}', [rfReplaceAll]);
end;

function SanitizarArgPowerShell(const S: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    Ch := S[I];
    if Ch = '"' then
      Result := Result + ''''
    else if Ch in ['`', '$', ';', #13, #10] then
      Result := Result + ' '
    else if Ord(Ch) >= 32 then
      Result := Result + Ch;
  end;
  Result := Trim(Result);
end;

procedure TFormSelecaoParagrafosMsg.GerarRTFFormatado(const ACaminhoArq: string);
var
  SL: TStringList;
  I: Integer;
  Item: TItemParagrafoSel;
  TxtLimpo: string;
begin
  SL := TStringList.Create;
  try
    SL.Add('{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\fnil\fcharset0 Georgia;}{\f1\fnil\fcharset0 Segoe UI;}}');
    SL.Add('{\colortbl ;\red33\green61\blue138;\red180\green83\blue9;\red51\green65\blue85;\red15\green23\blue42;}');
    SL.Add('\viewkind4\uc1\pard\qc\cf1\f1\fs32\b ' + EscaparRtfTexto(FTituloMsg) + '\b0\fs22\cf3\par');
    SL.Add('\i Data: ' + EscaparRtfTexto(FDataMsg) + '   |   Local: ' + EscaparRtfTexto(FLocalMsg) + '\i0\par\par');

    if Trim(FResumoContexto) <> '' then
    begin
      SL.Add('\pard\ql\cf1\f1\fs20\b Contexto Teol\''f3gico da Pesquisa (Gemini Flash):\b0\par');
      SL.Add('\cf3\f1\fs20\i ' + EscaparRtfTexto(FResumoContexto) + '\i0\par\par');
    end;

    for I := 0 to clbParagrafos.Items.Count - 1 do
    begin
      if clbParagrafos.Checked[I] then
      begin
        Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
        if Item <> nil then
        begin
          TxtLimpo := EscaparRtfTexto(Item.Texto);

          SL.Add(Format('\pard\qj\fi360\cf2\f0\fs24\b \''a7 %d\b0   \cf4 %s\par\par',
            [Item.NumParagrafo, TxtLimpo]));
        end;
      end;
    end;

    SL.Add('\pard\qc\cf3\f1\fs18\i Letras Utility - Tabern\''e1culo da F\''e9 - Gerado em ' +
      FormatDateTime('dd/mm/yyyy hh:nn', Now) + '\i0\par');
    SL.Add('}');
    SL.SaveToFile(ACaminhoArq);
  finally
    SL.Free;
  end;
end;

procedure TFormSelecaoParagrafosMsg.GerarDocxViaScript(const ACaminhoDocx: string);
var
  TmpTxt, ScriptPs1, CmdLinha: string;
  SL: TStringList;
  I: Integer;
  Item: TItemParagrafoSel;
  SI: TStartupInfo;
  PI: TProcessInformation;
  ExitCode: DWORD;
  ExecOk: Boolean;
begin
  TmpTxt := ChangeFileExt(ACaminhoDocx, '.tmp.txt');
  SL := TStringList.Create;
  try
    for I := 0 to clbParagrafos.Items.Count - 1 do
    begin
      if clbParagrafos.Checked[I] then
      begin
        Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
        if Item <> nil then
          SL.Add(Format('[' + #167 + ' %d] %s', [Item.NumParagrafo, Item.Texto]));
      end;
    end;
    SL.SaveToFile(TmpTxt);
  finally
    SL.Free;
  end;

  try
    ScriptPs1 := ExtractFilePath(ParamStr(0)) + 'gerar_docx_mensagem.ps1';
    if not FileExists(ScriptPs1) then
      ScriptPs1 := ExtractFilePath(ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)))) + 'gerar_docx_mensagem.ps1';

    if not FileExists(ScriptPs1) then
    begin
      GerarRTFFormatado(ChangeFileExt(ACaminhoDocx, '.rtf'));
      Exit;
    end;

    CmdLinha := Format('powershell.exe -ExecutionPolicy Bypass -NoProfile -File "%s" -Titulo "%s" -Subtitulo "%s" -ResumoIA "%s" -ArquivoEntrada "%s" -SaidaDocx "%s"',
      [ScriptPs1,
       SanitizarArgPowerShell(FTituloMsg),
       SanitizarArgPowerShell(FDataMsg + ' - ' + FLocalMsg),
       SanitizarArgPowerShell(FResumoContexto),
       TmpTxt,
       ACaminhoDocx]);
    UniqueString(CmdLinha);

    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    FillChar(PI, SizeOf(PI), 0);

    ExecOk := False;
    if CreateProcess(nil, PChar(CmdLinha), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      try
        if WaitForSingleObject(PI.hProcess, 15000) = WAIT_TIMEOUT then
          TerminateProcess(PI.hProcess, 1)
        else if GetExitCodeProcess(PI.hProcess, ExitCode) and (ExitCode = 0) then
          ExecOk := True;
      finally
        CloseHandle(PI.hProcess);
        CloseHandle(PI.hThread);
      end;
    end;

    if (not ExecOk) or (not FileExists(ACaminhoDocx)) then
    begin
      { Se PowerShell falhar, salva formato RTF que abre no Word com 100% de compatibilidade }
      GerarRTFFormatado(ChangeFileExt(ACaminhoDocx, '.rtf'));
    end;
  finally
    if FileExists(TmpTxt) then
      SysUtils.DeleteFile(TmpTxt);
  end;
end;

procedure TFormSelecaoParagrafosMsg.btnExportarWordClick(Sender: TObject);
var
  Ext, ArqFinal: string;
begin
  if ObterTotalMarcados = 0 then
  begin
    WebAlerta('Marque ao menos um par'#225'grafo na lista antes de salvar.', 'Exportar Word');
    Exit;
  end;

  dlgSalvarDocx.FileName := StringReplace(FTituloMsg, ' ', '_', [rfReplaceAll]) + '_Paragrafos.docx';
  if not dlgSalvarDocx.Execute then Exit;

  ArqFinal := dlgSalvarDocx.FileName;
  Ext := LowerCase(ExtractFileExt(ArqFinal));

  Screen.Cursor := crHourGlass;
  try
    if Ext = '.rtf' then
      GerarRTFFormatado(ArqFinal)
    else if Ext = '.docx' then
    begin
      GerarDocxViaScript(ArqFinal);
      { Se o arquivo DOCX foi gerado com sucesso }
      if not FileExists(ArqFinal) then
      begin
        { Fallback para RTF se o powershell estiver bloqueado }
        ArqFinal := ChangeFileExt(ArqFinal, '.rtf');
        GerarRTFFormatado(ArqFinal);
      end;
    end
    else
      GerarRTFFormatado(ArqFinal);
  finally
    Screen.Cursor := crDefault;
  end;

  if FileExists(ArqFinal) then
  begin
    if WebConfirmar('Documento Conclu'#237'do',
       'Arquivo gerado com sucesso em:' + #13#10 + ArqFinal + #13#10#13#10 +
       'Deseja abrir o documento agora?') then
      ShellExecute(Handle, 'open', PChar(ArqFinal), nil, nil, SW_SHOWNORMAL);
  end;
end;

procedure TFormSelecaoParagrafosMsg.btnImprimirClick(Sender: TObject);
var
  I, Y, LinhaAlt, MargemEsq, MargemDir, MargemTop, MargemBottom: Integer;
  LarguraUtil, PagNum: Integer;
  Item: TItemParagrafoSel;
  CabStr, TitStr, RodStr, ParNumStr, TextoRestante, LinhaAtual: string;
  PosEspaco: Integer;

  procedure NovaPagina;
  begin
    if PagNum > 0 then
      Printer.NewPage;
    Inc(PagNum);
    Y := MargemTop;

    { Cabecalho da Pagina }
    Printer.Canvas.Font.Name := 'Segoe UI';
    Printer.Canvas.Font.Size := 9;
    Printer.Canvas.Font.Style := [fsBold];
    Printer.Canvas.Font.Color := RGB(100, 116, 139);
    CabStr := 'TABERN'#193'CULO DA F'#201'  '#149'  LETRAS UTILITY  '#149'  MENSAGENS DE WILLIAM MARRION BRANHAM';
    Printer.Canvas.TextOut(MargemEsq, Y, CabStr);
    Inc(Y, LinhaAlt);

    Printer.Canvas.Font.Size := 13;
    Printer.Canvas.Font.Color := RGB(33, 61, 138);
    TitStr := Format('%s (%s)', [FTituloMsg, FDataMsg]);
    Printer.Canvas.TextOut(MargemEsq, Y, TitStr);
    Inc(Y, Round(LinhaAlt * 1.5));

    Printer.Canvas.Pen.Color := RGB(203, 213, 225);
    Printer.Canvas.Pen.Width := 2;
    Printer.Canvas.MoveTo(MargemEsq, Y);
    Printer.Canvas.LineTo(MargemDir, Y);
    Inc(Y, LinhaAlt);
  end;

begin
  if ObterTotalMarcados = 0 then
  begin
    WebAlerta('Marque ao menos um par'#225'grafo na lista antes de imprimir.', 'Imprimir');
    Exit;
  end;

  if not dlgImprimir.Execute then Exit;

  Screen.Cursor := crHourGlass;
  try
    Printer.Title := 'Paragrafos WMB - ' + FTituloMsg;
    Printer.BeginDoc;
    try
      MargemEsq := Round(Printer.PageWidth * 0.08);
      MargemDir := Round(Printer.PageWidth * 0.92);
      MargemTop := Round(Printer.PageHeight * 0.06);
      MargemBottom := Round(Printer.PageHeight * 0.94);
      LarguraUtil := MargemDir - MargemEsq;

      Printer.Canvas.Font.Name := 'Georgia';
      Printer.Canvas.Font.Size := 10;
      LinhaAlt := Round(Printer.Canvas.TextHeight('Wg') * 1.35);
      PagNum := 0;

      NovaPagina;

      { Se houver nota contextual, imprime bloco introdutorio }
      if Trim(FResumoContexto) <> '' then
      begin
        Printer.Canvas.Font.Name := 'Segoe UI';
        Printer.Canvas.Font.Size := 9;
        Printer.Canvas.Font.Style := [fsItalic];
        Printer.Canvas.Font.Color := RGB(71, 85, 105);
        Printer.Canvas.TextOut(MargemEsq, Y, 'Nota Contextual (Gemini Flash): ' + Copy(FResumoContexto, 1, 110));
        Inc(Y, LinhaAlt);
        if Length(FResumoContexto) > 110 then
        begin
          Printer.Canvas.TextOut(MargemEsq, Y, Copy(FResumoContexto, 111, 120));
          Inc(Y, LinhaAlt);
        end;
        Inc(Y, LinhaAlt div 2);
      end;

      for I := 0 to clbParagrafos.Items.Count - 1 do
      begin
        if clbParagrafos.Checked[I] then
        begin
          Item := TItemParagrafoSel(clbParagrafos.Items.Objects[I]);
          if Item <> nil then
          begin
            if Y > (MargemBottom - (LinhaAlt * 3)) then
              NovaPagina;

            { Numero do paragrafo em negrito e destaque }
            Printer.Canvas.Font.Name := 'Georgia';
            Printer.Canvas.Font.Size := 11;
            Printer.Canvas.Font.Style := [fsBold];
            Printer.Canvas.Font.Color := RGB(180, 83, 9);
            ParNumStr := Format(#167' %d', [Item.NumParagrafo]);
            Printer.Canvas.TextOut(MargemEsq, Y, ParNumStr);
            Inc(Y, LinhaAlt);

            { Texto do paragrafo com quebra automatica de linha }
            Printer.Canvas.Font.Size := 10;
            Printer.Canvas.Font.Style := [];
            Printer.Canvas.Font.Color := clBlack;

            TextoRestante := Trim(Item.Texto);
            while TextoRestante <> '' do
            begin
              if Y > MargemBottom then
                NovaPagina;

              LinhaAtual := '';
              while (TextoRestante <> '') and
                    (Printer.Canvas.TextWidth(LinhaAtual + Copy(TextoRestante, 1, Pos(' ', TextoRestante + ' '))) < LarguraUtil) do
              begin
                PosEspaco := Pos(' ', TextoRestante);
                if PosEspaco = 0 then
                begin
                  LinhaAtual := LinhaAtual + TextoRestante;
                  TextoRestante := '';
                end
                else
                begin
                  LinhaAtual := LinhaAtual + Copy(TextoRestante, 1, PosEspaco);
                  Delete(TextoRestante, 1, PosEspaco);
                end;
              end;

              if LinhaAtual = '' then
              begin
                LinhaAtual := Copy(TextoRestante, 1, 80);
                Delete(TextoRestante, 1, 80);
              end;

              Printer.Canvas.TextOut(MargemEsq + 20, Y, Trim(LinhaAtual));
              Inc(Y, LinhaAlt);
            end;

            Inc(Y, LinhaAlt div 2);
          end;
        end;
      end;

      { Rodape final }
      RodStr := Format('Gerado pelo Letras Utility em %s  '#149'  Total de p'#225'ginas: %d',
        [FormatDateTime('dd/mm/yyyy hh:nn', Now), PagNum]);
      Printer.Canvas.Font.Name := 'Segoe UI';
      Printer.Canvas.Font.Size := 8;
      Printer.Canvas.Font.Color := RGB(148, 163, 184);
      Printer.Canvas.TextOut(MargemEsq, MargemBottom + 10, RodStr);

      Printer.EndDoc;
      WebSucesso(Format('Documento com %d par'#225'grafo(s) enviado com sucesso para a impressora!', [ObterTotalMarcados]), 'Impress'#227'o');
    except
      on E: Exception do
      begin
        Printer.Abort;
        raise Exception.Create('Erro ao imprimir: ' + E.Message);
      end;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

end.
