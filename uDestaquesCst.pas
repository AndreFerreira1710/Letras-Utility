unit uDestaquesCst;

{==============================================================================
  Pesquisa Inteligente de Destaques (estilo Spotlight + Previa).

  Uma unica caixa de busca: o texto digitado e interpretado pelo motor
  uDestaquesSearchEngine (pregador, leitura biblica, tipo de culto, mes, ano,
  dia, hino, secao, "frase", -excluir) e vira filtros (chips) removiveis.
  A lista mostra os cultos por relevancia com o trecho encontrado e a
  previa a direita exibe o destaque completo com realce.

  [Enter] aplica o resultado na grade de Destaques e posiciona no culto
  selecionado.
==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, uWebPanel, uWebButton, uWebInput, uWebLabel,
  uWebListBox, uWebToggle, uDestaquesSearchEngine;

type
  TDestSugestao = record
    Grupo: string;
    Texto: string;
    Valor: string;
    Info: string;
  end;

  TDestChipArea = record
    Chip: TDestChip;
    R: TRect;
    RX: TRect;
  end;

  TFDestaquesCst = class(TForm)
    pnlHeader: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    pnlBusca: TWebPanel;
    edtBusca: TWebEdit;
    btnLimpar: TWebButton;
    btnRapCeia: TWebButton;
    btnRapOracao: TWebButton;
    btnRapEsteMes: TWebButton;
    btnRapAnoPassado: TWebButton;
    btnRapClipe: TWebButton;
    btnRapBatismo: TWebButton;
    chkSinonimos: TWebToggle;
    chkAproximada: TWebToggle;
    pbChips: TPaintBox;
    pnlCorpo: TWebPanel;
    pnlEsquerda: TWebPanel;
    pnlHeadRes: TWebPanel;
    lblTotal: TLabel;
    lstResultados: TWebListBox;
    pnlDireita: TWebPanel;
    pnlHeadPrev: TWebPanel;
    lblPrevTitulo: TLabel;
    lblPrevMeta: TLabel;
    pbEntidades: TPaintBox;
    lstPreview: TWebListBox;
    pnlRodape: TWebPanel;
    lblStatus: TWebLabel;
    btnMostrarTodos: TWebButton;
    btnConfirma: TWebButton;
    btnCancela: TWebButton;
    lstSugestoes: TWebListBox;
    tmrBusca: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtBuscaChange(Sender: TObject);
    procedure edtBuscaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtBuscaExit(Sender: TObject);
    procedure edtBuscaKeyPress(Sender: TObject; var Key: Char);
    procedure tmrBuscaTimer(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnRapidoClick(Sender: TObject);
    procedure OpcaoMotorClick(Sender: TObject);
    procedure pbChipsPaint(Sender: TObject);
    procedure pbChipsMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbChipsMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure lstResultadosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lstResultadosClick(Sender: TObject);
    procedure lstResultadosDblClick(Sender: TObject);
    procedure lstResultadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lstPreviewMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure lstPreviewDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure pbEntidadesPaint(Sender: TObject);
    procedure lstSugestoesDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lstSugestoesMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btnMostrarTodosClick(Sender: TObject);
    procedure btnConfirmaClick(Sender: TObject);
    procedure btnCancelaClick(Sender: TObject);
  private
    FIndice: TDestaquesIndex;
    FConsulta: TDestConsulta;
    FResultados: TDestResultadoArray;
    FSugs: array of TDestSugestao;
    FChipAreas: array of TDestChipArea;
    FDocPrev: Integer;          // indice em FResultados mostrado na previa
    FAtualizandoTexto: Boolean;
    FMostrarPct: Boolean;       // so quando a relevancia diferencia os resultados
    FTempoIndice: Cardinal;
    procedure CMDialogKey(var Message: TCMDialogKey); message CM_DIALOGKEY;
    procedure CarregarIndice;
    procedure AjustarLayout;
    procedure AjustarTamanhoTela;
    procedure ExecutarBusca;
    procedure AtualizarLista(AManterId: Integer);
    procedure MontarPrevia;
    procedure AtualizarStatus;
    procedure GerarSugestoes;
    procedure EsconderSugestoes;
    procedure AceitarSugestao;
    procedure MoverSelecao(ADelta: Integer);
    function IdSelecionado: Integer;
    procedure AplicarNaGrade(ATodos: Boolean);
    procedure DefinirTextoBusca(const S: string; ABuscarJa: Boolean);
  public
  end;

var
  FDestaquesCst: TFDestaquesCst;

implementation

uses
  udmDados, uWebDialog, IB_Components, IB_Access;

{$R *.dfm}

const
  CLR_TEXTO     = $002A170F; // #0F172A
  CLR_TEXTO2    = $00554133; // #334155
  CLR_MUDO      = $008B7464; // #64748B
  CLR_LINHA     = $00F0E8E2; // #E2E8F0
  CLR_ACENTO    = $00EB6325; // #2563EB
  CLR_ACENTO_BG = $00FFF6EF;
  CLR_MARCA     = $008AE6FD; // #FDE68A
  CLR_FUZZY     = $00E8CFFB; // #FBCFE8
  CLR_REF_BG    = $00FEE9ED; // #EDE9FE
  CLR_REF_FG    = $00B6215B; // #5B21B6
  CLR_TIPO_BG   = $00F5FAD1; // #D1FAE5
  CLR_TIPO_FG   = $005F4606; // #065F46
  CLR_HINO_BG   = $00C7F3FE; // #FEF3C7
  CLR_HINO_FG   = $000E4092; // #92400E
  CLR_SECAO     = $008A3A1E; // #1E3A8A
  CLR_CLIPE     = $00094BB4; // #B45309

  MAX_SUGESTOES = 8;

var
  GUltimaBusca: string = '';
  GUltimoId: Integer = 0;

{------------------------------------------------------------------------------}
{ Desenho                                                                       }
{------------------------------------------------------------------------------}

function PilulaEsq(C: TCanvas; const ATexto: string; AX, AY: Integer;
  ABg, AFg: TColor; ALimite: Integer): Integer;
var
  R: TRect;
  W: Integer;
begin
  W := C.TextWidth(ATexto) + 14;
  if (ALimite > 0) and (AX + W > ALimite) then
  begin
    Result := -1;
    Exit;
  end;
  R := Rect(AX, AY, AX + W, AY + 18);
  DrawSmoothRoundRect(C, R, 6, ABg, clNone, 0);
  C.Brush.Style := bsClear;
  C.Font.Color := AFg;
  DrawText(C.Handle, PChar(ATexto), Length(ATexto), R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  Result := R.Right + 4;
end;

{ Texto com realce e quebra de linha. AMedir = so calcula a altura.
  AMaxLinhas = 0 sem limite; ao estourar termina com reticencias. }
function DesenharRealce(C: TCanvas; const ATexto: string; const ASpans: TDestSpanArray;
  const R: TRect; AMaxLinhas: Integer; ACor: TColor; AMedir: Boolean): Integer;
var
  Estilo: array of Byte; // 0 normal, 1 marca, 2 fuzzy, 3 ref
  I, J, K, X, Y, LH, Linhas, WPal, WEsp, WRun, IniRun: Integer;
  Pal: string;
  Parar: Boolean;

  procedure DesenharRun(const S: string; AEst: Byte; AX: Integer);
  var
    RR: TRect;
    W: Integer;
  begin
    W := C.TextWidth(S);
    if AEst <> 0 then
    begin
      RR := Rect(AX - 1, Y, AX + W + 1, Y + LH - 1);
      case AEst of
        1: C.Brush.Color := CLR_MARCA;
        2: C.Brush.Color := CLR_FUZZY;
      else
        C.Brush.Color := CLR_REF_BG;
      end;
      C.Brush.Style := bsSolid;
      C.FillRect(RR);
    end;
    C.Brush.Style := bsClear;
    if AEst = 3 then C.Font.Color := CLR_REF_FG else C.Font.Color := ACor;
    C.TextOut(AX, Y + 1, S);
  end;

begin
  LH := C.TextHeight('Ag') + 3;
  SetLength(Estilo, Length(ATexto) + 1);
  for I := 0 to High(Estilo) do Estilo[I] := 0;
  for I := 0 to High(ASpans) do
    for J := ASpans[I].Ini to ASpans[I].Ini + ASpans[I].Len - 1 do
      if (J >= 1) and (J <= Length(ATexto)) then
        Estilo[J] := Ord(ASpans[I].Kind) + 1;

  X := R.Left;
  Y := R.Top;
  Linhas := 1;
  WEsp := C.TextWidth(' ');
  Parar := False;
  I := 1;
  while (I <= Length(ATexto)) and not Parar do
  begin
    if ATexto[I] in [' ', #9] then
    begin
      if X > R.Left then
      begin
        if (not AMedir) and (Estilo[I] <> 0) and (I < Length(ATexto)) and (Estilo[I + 1] <> 0) then
          DesenharRun(' ', Estilo[I], X);
        Inc(X, WEsp);
      end;
      Inc(I);
      Continue;
    end;
    J := I;
    while (J <= Length(ATexto)) and not (ATexto[J] in [' ', #9]) do Inc(J);
    Pal := Copy(ATexto, I, J - I);
    WPal := C.TextWidth(Pal);
    if (X + WPal > R.Right) and (X > R.Left) then
    begin
      if (AMaxLinhas > 0) and (Linhas >= AMaxLinhas) then
      begin
        if not AMedir then
        begin
          C.Brush.Style := bsClear;
          C.Font.Color := CLR_MUDO;
          if X + C.TextWidth('...') <= R.Right + 12 then
            C.TextOut(X, Y + 1, '...');
        end;
        Parar := True;
        Break;
      end;
      Inc(Linhas);
      Inc(Y, LH);
      X := R.Left;
    end;
    if not AMedir then
    begin
      { desenha a palavra em trechos do mesmo estilo }
      K := I;
      while K < J do
      begin
        IniRun := K;
        while (K < J) and (Estilo[K] = Estilo[IniRun]) do Inc(K);
        DesenharRun(Copy(ATexto, IniRun, K - IniRun), Estilo[IniRun], X);
        WRun := C.TextWidth(Copy(ATexto, IniRun, K - IniRun));
        Inc(X, WRun);
      end;
    end
    else
      Inc(X, WPal);
    I := J;
  end;
  C.Brush.Style := bsSolid;
  Result := Linhas * LH;
end;

function SemMarcador(const S: string): string;
begin
  Result := Trim(S);
  while (Result <> '') and (Result[1] in ['-', '>', '*', #149]) do
    Result := Trim(Copy(Result, 2, MaxInt));
end;

{ remapeia spans quando o texto exibido tem prefixo removido }
function DeslocarSpans(const A: TDestSpanArray; ADesloc: Integer): TDestSpanArray;
var
  I, N: Integer;
begin
  SetLength(Result, 0);
  N := 0;
  for I := 0 to High(A) do
    if A[I].Ini + A[I].Len - 1 - ADesloc >= 1 then
    begin
      SetLength(Result, N + 1);
      Result[N] := A[I];
      Result[N].Ini := A[I].Ini - ADesloc;
      if Result[N].Ini < 1 then
      begin
        Result[N].Len := Result[N].Len + Result[N].Ini - 1;
        Result[N].Ini := 1;
      end;
      Inc(N);
    end;
end;

function TextoSemMarcadorComSpans(const ALinha: string; const ASpans: TDestSpanArray;
  out ASpansOut: TDestSpanArray): string;
var
  P: Integer;
begin
  P := 1;
  while (P <= Length(ALinha)) and (ALinha[P] in [' ', #9, '-', '>', '*', #149]) do Inc(P);
  Result := Copy(ALinha, P, MaxInt);
  ASpansOut := DeslocarSpans(ASpans, P - 1);
end;

function QtdCultos(N: Integer): string;
begin
  if N = 1 then Result := '1 culto' else Result := IntToStr(N) + ' cultos';
end;

function DataBR(const D: TDateTime): string;
begin
  if D <= 0 then Result := 'sem data' else Result := FormatDateTime('dd/mm/yyyy', D);
end;

function MetaDoc(D: TDestDoc): string;
begin
  Result := '';
  if D.Pregador <> '' then Result := D.Pregador + '   '#183'   ';
  if D.DiaSemana > 0 then Result := Result + DEST_DIAS_CURTO[D.DiaSemana] + ' ';
  Result := Result + DataBR(D.DataRef) + '   '#183'   #' + IntToStr(D.Id);
end;

{------------------------------------------------------------------------------}
{ Ciclo de vida                                                                }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.FormCreate(Sender: TObject);
begin
  FIndice := TDestaquesIndex.Create;
  FConsulta := TDestConsulta.Create;
  FDocPrev := -1;
  edtBusca.Placeholder := 'Ex.: ceia jo'#227'o 13   '#183'   pr isaias dezembro   '#183'   "lava-p'#233's" -batismo   '#183'   hino 214';
  lstResultados.EmptyTitle := 'Nenhum destaque encontrado';
  lstResultados.EmptySubtitle := 'Remova um filtro ou ative a busca aproximada.';
  lstPreview.EmptyTitle := 'Selecione um resultado';
  lstPreview.EmptySubtitle := 'O destaque completo aparece aqui com os termos realcados.';
  lstSugestoes.Parent := Self;
  lstSugestoes.Visible := False;
end;

procedure TFDestaquesCst.FormDestroy(Sender: TObject);
begin
  FConsulta.Free;
  FIndice.Free;
end;

procedure TFDestaquesCst.FormShow(Sender: TObject);
begin
  AjustarTamanhoTela;
  AjustarLayout;
  CarregarIndice;
  DefinirTextoBusca(GUltimaBusca, False);
  ExecutarBusca;
  AtualizarLista(GUltimoId);
  edtBusca.SetFocus;
  edtBusca.SelectAll;
end;

procedure TFDestaquesCst.FormResize(Sender: TObject);
begin
  if FConsulta = nil then Exit;
  AjustarLayout;
  EsconderSugestoes;
  pbChips.Invalidate;
  if FDocPrev >= 0 then MontarPrevia;
end;

{ Cabe na area de trabalho (DPI alto / notebook) e centraliza. }
procedure TFDestaquesCst.AjustarTamanhoTela;
var
  WA: TRect;
begin
  WA := Screen.WorkAreaRect;
  if Width > (WA.Right - WA.Left) - 16 then Width := (WA.Right - WA.Left) - 16;
  if Height > (WA.Bottom - WA.Top) - 16 then Height := (WA.Bottom - WA.Top) - 16;
  Left := WA.Left + ((WA.Right - WA.Left) - Width) div 2;
  Top := WA.Top + ((WA.Bottom - WA.Top) - Height) div 2;
end;

{ Posiciona pelo tamanho real (nao depende de Anchors/DesignSize, que se
  perdem com escala de DPI e fontes maiores). }
procedure TFDestaquesCst.AjustarLayout;
const
  M = 20;
  G = 8;
var
  W, XFimRapidos, XToggles: Integer;
begin
  { barra de busca }
  W := pnlBusca.ClientWidth;
  btnLimpar.Left := W - M - btnLimpar.Width;
  edtBusca.Width := btnLimpar.Left - G - edtBusca.Left;

  { toggles a direita da linha de atalhos; sem espaco, descem para a linha dos chips }
  XFimRapidos := btnRapClipe.Left + btnRapClipe.Width + 16;
  XToggles := W - M - chkAproximada.Width - G - chkSinonimos.Width;
  if XToggles >= XFimRapidos then
  begin
    chkSinonimos.Top := btnRapClipe.Top + (btnRapClipe.Height - chkSinonimos.Height) div 2;
    pbChips.Width := W - M - pbChips.Left;
  end
  else
  begin
    chkSinonimos.Top := pbChips.Top + (pbChips.Height - chkSinonimos.Height) div 2;
    pbChips.Width := XToggles - 16 - pbChips.Left;
  end;
  chkAproximada.Top := chkSinonimos.Top;
  chkSinonimos.Left := XToggles;
  chkAproximada.Left := W - M - chkAproximada.Width;

  { rodape }
  W := pnlRodape.ClientWidth;
  btnCancela.Left := W - M - btnCancela.Width;
  btnConfirma.Left := btnCancela.Left - G - btnConfirma.Width;
  btnMostrarTodos.Left := btnConfirma.Left - G - btnMostrarTodos.Width;
  lblStatus.Visible := lblStatus.Left + lblStatus.Width < btnMostrarTodos.Left - G;

  { colunas: lista ~48%, previa o resto }
  pnlEsquerda.Width := Round(pnlCorpo.ClientWidth * 0.48);
  lblPrevTitulo.Width := pnlHeadPrev.ClientWidth - lblPrevTitulo.Left - M;
  lblPrevMeta.Width := lblPrevTitulo.Width;
  pbEntidades.Width := lblPrevTitulo.Width;
end;

procedure TFDestaquesCst.CarregarIndice;
var
  Q: TIB_Query;
  T0: Cardinal;
  DC, DCad: TDateTime;
begin
  T0 := GetTickCount;
  FIndice.Clear;
  Screen.Cursor := crHourGlass;
  dmDados.criaQuery(Q);
  try
    Q.SQL.Text :=
      'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT ' +
      'FROM DESTAQUES';
    try
      Q.Open;
      while not Q.Eof do
      begin
        if Q.FieldByName('DATA_CULTO').IsNull then DC := 0
        else DC := Q.FieldByName('DATA_CULTO').AsDateTime;
        if Q.FieldByName('DATA_CADASTRO').IsNull then DCad := 0
        else DCad := Q.FieldByName('DATA_CADASTRO').AsDateTime;
        FIndice.AdicionarDoc(Q.FieldByName('ID_DESTAQUE').AsInteger,
          Q.FieldByName('TITULO').AsString, Q.FieldByName('PREGADOR').AsString,
          Q.FieldByName('DESCRICAO').AsString, Q.FieldByName('ARQUIVO_TXT').AsString,
          Trunc(DC), Trunc(DCad));
        Q.Next;
      end;
      Q.Close;
    except
      on E: Exception do
        WebErro('Erro ao carregar os destaques para pesquisa: ' + E.Message, 'Pesquisa de Destaques');
    end;
  finally
    Q.Free;
    Screen.Cursor := crDefault;
  end;
  FIndice.Finalizar;
  FTempoIndice := GetTickCount - T0;
end;

{------------------------------------------------------------------------------}
{ Busca                                                                        }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.DefinirTextoBusca(const S: string; ABuscarJa: Boolean);
begin
  FAtualizandoTexto := True;
  try
    edtBusca.Text := S;
    edtBusca.SelStart := Length(S);
  finally
    FAtualizandoTexto := False;
  end;
  if ABuscarJa then
  begin
    tmrBusca.Enabled := False;
    ExecutarBusca;
  end;
end;

procedure TFDestaquesCst.ExecutarBusca;
var
  IdAnt: Integer;
begin
  IdAnt := IdSelecionado;
  FIndice.Interpretar(edtBusca.Text, FConsulta);
  FResultados := FIndice.Buscar(FConsulta, chkSinonimos.Checked, chkAproximada.Checked);
  pbChips.Invalidate;
  AtualizarLista(IdAnt);
end;

function TFDestaquesCst.IdSelecionado: Integer;
var
  I: Integer;
begin
  I := lstResultados.ItemIndex;
  if (I >= 0) and (I <= High(FResultados)) then
    Result := FResultados[I].Doc.Id
  else
    Result := 0;
end;

procedure TFDestaquesCst.AtualizarLista(AManterId: Integer);
var
  I, Sel: Integer;
begin
  Sel := 0;
  FMostrarPct := False;
  for I := 0 to High(FResultados) do
    if FResultados[I].Pct < 95 then FMostrarPct := True;
  lstResultados.Items.BeginUpdate;
  try
    lstResultados.Items.Clear;
    for I := 0 to High(FResultados) do
    begin
      lstResultados.Items.Add(IntToStr(FResultados[I].Doc.Id));
      if (AManterId > 0) and (FResultados[I].Doc.Id = AManterId) then Sel := I;
    end;
  finally
    lstResultados.Items.EndUpdate;
  end;
  if Length(FResultados) > 0 then
    lstResultados.ItemIndex := Sel
  else
    lstResultados.ItemIndex := -1;
  MontarPrevia;
  AtualizarStatus;
end;

procedure TFDestaquesCst.AtualizarStatus;
var
  N: Integer;
begin
  N := Length(FResultados);
  if FConsulta.Vazia then
    lblTotal.Caption := Format('  %d destaques  '#183'  mais recentes primeiro', [N])
  else if N = 1 then
    lblTotal.Caption := '  1 destaque encontrado  '#183'  ordenado por relev'#226'ncia'
  else
    lblTotal.Caption := Format('  %d destaques encontrados  '#183'  ordenados por relev'#226'ncia', [N]);
  lblStatus.Caption := Format('%d destaques indexados em %d ms  '#183'  Tab aceita sugest'#227'o  '#183 +
    '  Enter aplica  '#183'  Esc limpa',
    [FIndice.Count, FTempoIndice]);
end;

procedure TFDestaquesCst.edtBuscaChange(Sender: TObject);
begin
  if FAtualizandoTexto then Exit;
  GerarSugestoes;
  tmrBusca.Enabled := False;
  tmrBusca.Enabled := True;
end;

procedure TFDestaquesCst.tmrBuscaTimer(Sender: TObject);
begin
  tmrBusca.Enabled := False;
  ExecutarBusca;
end;

procedure TFDestaquesCst.OpcaoMotorClick(Sender: TObject);
begin
  ExecutarBusca;
end;

procedure TFDestaquesCst.btnLimparClick(Sender: TObject);
begin
  EsconderSugestoes;
  DefinirTextoBusca('', True);
  edtBusca.SetFocus;
end;

procedure TFDestaquesCst.btnRapidoClick(Sender: TObject);
var
  Q, Atual: string;
begin
  if Sender = btnRapCeia then Q := 'tipo:ceia'
  else if Sender = btnRapOracao then Q := 'tipo:oracao'
  else if Sender = btnRapBatismo then Q := 'tipo:batismo'
  else if Sender = btnRapEsteMes then Q := 'este m'#234's'
  else if Sender = btnRapAnoPassado then Q := 'ano passado'
  else if Sender = btnRapClipe then Q := 'clipe'
  else Exit;
  Atual := Trim(edtBusca.Text);
  if Pos(DestFold(Q), DestFold(Atual)) = 0 then
  begin
    if Atual <> '' then Atual := Atual + ' ';
    DefinirTextoBusca(Atual + Q + ' ', True);
  end;
  EsconderSugestoes;
  edtBusca.SetFocus;
  edtBusca.SelStart := Length(edtBusca.Text);
end;

{------------------------------------------------------------------------------}
{ Teclado                                                                      }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.CMDialogKey(var Message: TCMDialogKey);
begin
  if (Message.CharCode = VK_TAB) and lstSugestoes.Visible and (ActiveControl = edtBusca) then
  begin
    AceitarSugestao;
    Message.Result := 1;
    Exit;
  end;
  inherited;
end;

procedure TFDestaquesCst.MoverSelecao(ADelta: Integer);
var
  I: Integer;
begin
  if lstResultados.Items.Count = 0 then Exit;
  I := lstResultados.ItemIndex + ADelta;
  if I < 0 then I := 0;
  if I > lstResultados.Items.Count - 1 then I := lstResultados.Items.Count - 1;
  if I <> lstResultados.ItemIndex then
  begin
    lstResultados.ItemIndex := I;
    MontarPrevia;
  end;
end;

procedure TFDestaquesCst.edtBuscaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_DOWN:
      begin
        if tmrBusca.Enabled and not lstSugestoes.Visible then tmrBuscaTimer(nil);
        if lstSugestoes.Visible then
        begin
          if lstSugestoes.ItemIndex < lstSugestoes.Items.Count - 1 then
            lstSugestoes.ItemIndex := lstSugestoes.ItemIndex + 1;
        end
        else
          MoverSelecao(1);
        Key := 0;
      end;
    VK_UP:
      begin
        if tmrBusca.Enabled and not lstSugestoes.Visible then tmrBuscaTimer(nil);
        if lstSugestoes.Visible then
        begin
          if lstSugestoes.ItemIndex > 0 then
            lstSugestoes.ItemIndex := lstSugestoes.ItemIndex - 1;
        end
        else
          MoverSelecao(-1);
        Key := 0;
      end;
    VK_NEXT:
      begin
        if tmrBusca.Enabled then tmrBuscaTimer(nil);
        MoverSelecao(5);
        Key := 0;
      end;
    VK_PRIOR:
      begin
        MoverSelecao(-5);
        Key := 0;
      end;
    VK_RETURN:
      begin
        Key := 0;
        if lstSugestoes.Visible and (lstSugestoes.ItemIndex >= 0) then
          AceitarSugestao
        else
        begin
          if tmrBusca.Enabled then tmrBuscaTimer(nil);
          btnConfirmaClick(nil);
        end;
      end;
    VK_ESCAPE:
      begin
        Key := 0;
        if lstSugestoes.Visible then
          EsconderSugestoes
        else if edtBusca.Text <> '' then
          DefinirTextoBusca('', True)
        else
          ModalResult := mrCancel;
      end;
  end;
end;

procedure TFDestaquesCst.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ((Key = Ord('K')) and (ssCtrl in Shift)) or (Key = VK_F3) then
  begin
    Key := 0;
    edtBusca.SetFocus;
    edtBusca.SelectAll;
  end
  else if (Key = VK_ESCAPE) and (ActiveControl <> edtBusca) then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

procedure TFDestaquesCst.edtBuscaKeyPress(Sender: TObject; var Key: Char);
begin
  { evita o bipe do Windows no Enter/Esc de um TEdit }
  if (Key = #13) or (Key = #27) then Key := #0;
end;

procedure TFDestaquesCst.edtBuscaExit(Sender: TObject);
begin
  EsconderSugestoes;
end;

{------------------------------------------------------------------------------}
{ Sugestoes                                                                    }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.GerarSugestoes;
var
  Txt, Ult, UF, Campo, Parcial: string;
  I, P, N, Q: Integer;

  procedure Add(const AGrupo, ATexto, AValor, AInfo: string);
  begin
    if N >= MAX_SUGESTOES then Exit;
    if DestFold(AValor) = DestFold(Ult) then Exit;
    SetLength(FSugs, N + 1);
    FSugs[N].Grupo := AGrupo;
    FSugs[N].Texto := ATexto;
    FSugs[N].Valor := AValor;
    FSugs[N].Info := AInfo;
    Inc(N);
  end;

  function Comeca(const AAlvoF: string): Boolean;
  var
    K: Integer;
  begin
    { comeca no inicio ou no inicio de qualquer palavra }
    K := Pos(Parcial, AAlvoF);
    Result := (Parcial <> '') and (K > 0) and ((K = 1) or (AAlvoF[K - 1] in [' ', '.', '-']));
  end;

begin
  N := 0;
  SetLength(FSugs, 0);
  Txt := edtBusca.Text;
  if (Txt = '') or (Txt[Length(Txt)] = ' ') or (edtBusca.SelStart < Length(Txt)) then
  begin
    EsconderSugestoes;
    Exit;
  end;
  P := Length(Txt);
  while (P > 0) and (Txt[P] <> ' ') do Dec(P);
  Ult := Copy(Txt, P + 1, MaxInt);
  UF := DestFold(Ult);
  { campo:parcial }
  Campo := '';
  Parcial := UF;
  I := Pos(':', UF);
  if I > 1 then
  begin
    Campo := Copy(UF, 1, I - 1);
    Parcial := StringReplace(Copy(UF, I + 1, MaxInt), '"', '', [rfReplaceAll]);
  end;

  if (Campo = '') and (Length(Parcial) < 2) then
  begin
    EsconderSugestoes;
    Exit;
  end;

  if (Campo = '') or (Campo = 'pregador') then
    for I := 0 to FIndice.Pregadores.Count - 1 do
      if ((Campo <> '') and (Parcial = '')) or Comeca(DestFold(FIndice.Pregadores[I])) then
        Add('PREGADOR', FIndice.Pregadores[I], 'pregador:"' + FIndice.Pregadores[I] + '"',
          QtdCultos(Integer(FIndice.Pregadores.Objects[I])));

  if (Campo = '') or (Campo = 'ref') then
    for I := 0 to DEST_LIVROS_QTD - 1 do
      if (Length(Parcial) >= 2) and (Pos(Parcial, DestFold(DEST_LIVROS[I])) = 1) then
      begin
        Q := FIndice.ContarDocsComLivro(I);
        if Q > 0 then
          Add('LIVRO', DEST_LIVROS[I] + '  (digite o cap'#237'tulo)', DEST_LIVROS[I],
            QtdCultos(Q));
      end;

  if (Campo = '') or (Campo = 'tipo') then
    for I := Low(DEST_TIPOS_CHAVE) to High(DEST_TIPOS_CHAVE) do
      if ((Campo <> '') and (Parcial = '')) or Comeca(DestFold(DEST_TIPOS[I])) or
         (Pos(Parcial, DEST_TIPOS_CHAVE[I]) = 1) then
        Add('TIPO', DEST_TIPOS[I], 'tipo:' + DEST_TIPOS_CHAVE[I], '');

  if (Campo = '') or (Campo = 'mes') then
    for I := 1 to 12 do
      if ((Campo <> '') and (Parcial = '')) or ((Length(Parcial) >= 3) and (Pos(Parcial, DEST_MESES[I]) = 1)) then
        Add('M'#202'S', DEST_MESES_EXIB[I], DEST_MESES[I], '');

  if (Campo = '') or (Campo = 'dia') then
    for I := 1 to 7 do
      if ((Campo <> '') and (Parcial = '')) or ((Length(Parcial) >= 3) and (Pos(Parcial, DEST_DIAS[I]) = 1)) then
        Add('DIA', DEST_DIAS_EXIB[I], DEST_DIAS[I], '');

  if (Campo = '') or (Campo = 'secao') then
    for I := 0 to FIndice.Secoes.Count - 1 do
      if ((Campo <> '') and (Parcial = '')) or ((Length(Parcial) >= 3) and Comeca(DestFold(FIndice.Secoes[I]))) then
        Add('SE'#199#195'O', FIndice.Secoes[I], 'secao:"' + FIndice.Secoes[I] + '"',
          QtdCultos(Integer(FIndice.Secoes.Objects[I])));

  if Campo = '' then
  begin
    if Pos(Parcial, 'pregador') = 1 then Add('FILTRO', 'pregador:  nome de quem pregou', 'pregador:', '');
    if Pos(Parcial, 'ref') = 1 then Add('FILTRO', 'ref:  leitura b'#237'blica', 'ref:', '');
    if Pos(Parcial, 'tipo') = 1 then Add('FILTRO', 'tipo:  ceia, batismo, ora'#231#227'o...', 'tipo:', '');
    if Pos(Parcial, 'hino') = 1 then Add('FILTRO', 'hino:  n'#250'mero do hino cantado', 'hino:', '');
    if Pos(Parcial, 'secao') = 1 then Add('FILTRO', 'secao:  parte do roteiro (## ...)', 'secao:', '');
  end;

  if N = 0 then
  begin
    EsconderSugestoes;
    Exit;
  end;

  lstSugestoes.Items.BeginUpdate;
  try
    lstSugestoes.Items.Clear;
    for I := 0 to N - 1 do lstSugestoes.Items.Add(FSugs[I].Valor);
  finally
    lstSugestoes.Items.EndUpdate;
  end;
  lstSugestoes.Left := pnlBusca.Left + edtBusca.Left;
  lstSugestoes.Top := pnlBusca.Top + edtBusca.Top + edtBusca.Height + 2;
  lstSugestoes.Width := edtBusca.Width;
  lstSugestoes.Height := N * lstSugestoes.ItemHeight + 4;
  lstSugestoes.ItemIndex := 0;
  lstSugestoes.Visible := True;
  lstSugestoes.BringToFront;
end;

procedure TFDestaquesCst.EsconderSugestoes;
begin
  if lstSugestoes.Visible then lstSugestoes.Visible := False;
end;

procedure TFDestaquesCst.AceitarSugestao;
var
  Txt, V: string;
  P, I: Integer;
begin
  I := lstSugestoes.ItemIndex;
  if (I < 0) or (I > High(FSugs)) then Exit;
  V := FSugs[I].Valor;
  Txt := edtBusca.Text;
  P := Length(Txt);
  while (P > 0) and (Txt[P] <> ' ') do Dec(P);
  Txt := Copy(Txt, 1, P) + V;
  if V[Length(V)] <> ':' then Txt := Txt + ' ';
  EsconderSugestoes;
  DefinirTextoBusca(Txt, V[Length(V)] <> ':');
  if V[Length(V)] = ':' then GerarSugestoes;
  edtBusca.SetFocus;
  edtBusca.SelStart := Length(edtBusca.Text);
end;

procedure TFDestaquesCst.lstSugestoesMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
begin
  I := lstSugestoes.ItemAtPos(Point(X, Y), True);
  if I >= 0 then
  begin
    lstSugestoes.ItemIndex := I;
    AceitarSugestao;
  end;
end;

procedure TFDestaquesCst.lstSugestoesDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  R: TRect;
begin
  if (Index < 0) or (Index > High(FSugs)) then Exit;
  C := lstSugestoes.Canvas;
  C.Font.Name := ObterNomeFonte;
  if odSelected in State then C.Brush.Color := CLR_ACENTO_BG else C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  if odSelected in State then
  begin
    C.Brush.Color := CLR_ACENTO;
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top + 4, Rect.Left + 3, Rect.Bottom - 4));
  end;
  C.Brush.Style := bsClear;
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_MUDO;
  R := Classes.Rect(Rect.Left + 12, Rect.Top, Rect.Left + 92, Rect.Bottom);
  DrawText(C.Handle, PChar(FSugs[Index].Grupo), -1, R, DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX);
  C.Font.Size := 10;
  C.Font.Style := [];
  C.Font.Color := CLR_TEXTO;
  R := Classes.Rect(Rect.Left + 96, Rect.Top, Rect.Right - 110, Rect.Bottom);
  DrawText(C.Handle, PChar(FSugs[Index].Texto), -1, R,
    DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
  C.Font.Size := 8;
  C.Font.Color := CLR_MUDO;
  R := Classes.Rect(Rect.Right - 108, Rect.Top, Rect.Right - 10, Rect.Bottom);
  DrawText(C.Handle, PChar(FSugs[Index].Info), -1, R,
    DT_SINGLELINE or DT_VCENTER or DT_RIGHT or DT_NOPREFIX);
  C.Brush.Style := bsSolid;
end;

{------------------------------------------------------------------------------}
{ Chips                                                                        }
{------------------------------------------------------------------------------}

procedure CoresChip(AKind: TDestChipKind; out ABg, ABorda, AFg: TColor);
begin
  case AKind of
    dckPregador: begin ABg := $00FFF6EF; ABorda := $00FEDBBF; AFg := $008A3A1E; end;
    dckRef:      begin ABg := CLR_REF_BG; ABorda := $00FED6DD; AFg := CLR_REF_FG; end;
    dckTipo:     begin ABg := CLR_TIPO_BG; ABorda := $00D0E7A7; AFg := CLR_TIPO_FG; end;
    dckAno, dckMes, dckDia:
                 begin ABg := CLR_HINO_BG; ABorda := $008AE6FD; AFg := CLR_HINO_FG; end;
    dckHino:     begin ABg := CLR_HINO_BG; ABorda := $008AE6FD; AFg := CLR_HINO_FG; end;
    dckSecao:    begin ABg := $00FEF2E0; ABorda := $00FDE6BA; AFg := $00855907; end;
    dckExcluir:  begin ABg := $00E2E2FE; ABorda := $00CACAFE; AFg := $001C1CB9; end;
  else
    begin ABg := $00F9F5F1; ABorda := $00E1D5CB; AFg := CLR_TEXTO2; end;
  end;
end;

procedure TFDestaquesCst.pbChipsPaint(Sender: TObject);
var
  C: TCanvas;
  Chips: TDestChipArray;
  I, X, Y, WRot, WVal, W, N: Integer;
  Bg, Borda, Fg: TColor;
  R: TRect;
begin
  C := pbChips.Canvas;
  C.Brush.Color := pnlBusca.Color;
  C.FillRect(pbChips.ClientRect);
  if FConsulta = nil then Exit;
  C.Font.Name := ObterNomeFonte;
  SetLength(FChipAreas, 0);
  Chips := FConsulta.Chips;
  X := 0;
  Y := 3;
  if Length(Chips) = 0 then
  begin
    C.Brush.Style := bsClear;
    C.Font.Size := 9;
    C.Font.Style := [fsItalic];
    C.Font.Color := CLR_MUDO;
    C.TextOut(2, Y + 4, 'Nenhum filtro: mostrando todos os destaques. Digite pregador, leitura, ' +
      'tipo de culto, m'#234's, ano, hino ou qualquer palavra.');
    C.Brush.Style := bsSolid;
    Exit;
  end;
  N := 0;
  for I := 0 to High(Chips) do
  begin
    C.Font.Size := 7;
    C.Font.Style := [fsBold];
    WRot := C.TextWidth(Chips[I].Rotulo);
    C.Font.Size := 9;
    C.Font.Style := [];
    WVal := C.TextWidth(Chips[I].Valor);
    W := 10 + WRot + 6 + WVal + 22;
    if X + W > pbChips.Width then Break;
    CoresChip(Chips[I].Kind, Bg, Borda, Fg);
    R := Rect(X, Y, X + W, Y + 24);
    DrawSmoothRoundRect(C, R, 12, Bg, Borda, 1);
    C.Brush.Style := bsClear;
    C.Font.Size := 7;
    C.Font.Style := [fsBold];
    C.Font.Color := Fg;
    C.TextOut(X + 10, Y + 6, Chips[I].Rotulo);
    C.Font.Size := 9;
    C.Font.Style := [];
    C.Font.Color := CLR_TEXTO;
    C.TextOut(X + 10 + WRot + 6, Y + 4, Chips[I].Valor);
    C.Font.Color := CLR_MUDO;
    C.Font.Style := [fsBold];
    C.TextOut(R.Right - 16, Y + 4, 'x');
    SetLength(FChipAreas, N + 1);
    FChipAreas[N].Chip := Chips[I];
    FChipAreas[N].R := R;
    FChipAreas[N].RX := Rect(R.Right - 20, R.Top, R.Right, R.Bottom);
    Inc(N);
    X := R.Right + 6;
  end;
  C.Brush.Style := bsSolid;
end;

procedure TFDestaquesCst.pbChipsMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
begin
  for I := 0 to High(FChipAreas) do
    if PtInRect(FChipAreas[I].R, Point(X, Y)) then
    begin
      pbChips.Cursor := crHandPoint;
      pbChips.Hint := 'Clique para remover este filtro';
      pbChips.ShowHint := True;
      Exit;
    end;
  pbChips.Cursor := crDefault;
  pbChips.ShowHint := False;
end;

procedure TFDestaquesCst.pbChipsMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
begin
  for I := 0 to High(FChipAreas) do
    if PtInRect(FChipAreas[I].R, Point(X, Y)) then
    begin
      FConsulta.RemoverChip(FChipAreas[I].Chip);
      DefinirTextoBusca(FConsulta.ParaTexto, True);
      edtBusca.SetFocus;
      edtBusca.SelStart := Length(edtBusca.Text);
      Exit;
    end;
end;

{------------------------------------------------------------------------------}
{ Lista de resultados                                                          }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.lstResultadosDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, R, BarR: TRect;
  Sel, Hot: Boolean;
  D: TDestDoc;
  Res: TDestResultado;
  Trechos: TList;
  I, X, Y, XPct, Lin: Integer;
  Spans, Spans2: TDestSpanArray;
  Txt, Rot: string;
begin
  if (Index < 0) or (Index > High(FResultados)) then Exit;
  Res := FResultados[Index];
  D := Res.Doc;
  C := lstResultados.Canvas;
  Sel := odSelected in State;
  Hot := (not Sel) and (lstResultados.HotIndex = Index);

  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  CardR := Classes.Rect(Rect.Left + 8, Rect.Top + 4, Rect.Right - 8, Rect.Bottom - 4);
  if Sel then
    DrawSmoothRoundRect(C, CardR, 8, CLR_ACENTO_BG, CLR_ACENTO, 2)
  else if Hot then
    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)
  else
    DrawSmoothRoundRect(C, CardR, 8, clWhite, CLR_LINHA, 1);
  if Sel then
  begin
    BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 8, CardR.Left + 6, CardR.Bottom - 8);
    DrawSmoothRoundRect(C, BarR, 2, CLR_ACENTO, clNone, 0);
  end;

  C.Font.Name := ObterNomeFonte;

  { relevancia }
  XPct := CardR.Right - 10;
  if FMostrarPct and (Res.Pct > 0) then
  begin
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := CLR_MUDO;
    Txt := IntToStr(Res.Pct) + '%';
    C.Brush.Style := bsClear;
    C.TextOut(XPct - C.TextWidth(Txt), CardR.Top + 9, Txt);
    XPct := XPct - C.TextWidth(Txt) - 6;
    R := Classes.Rect(XPct - 46, CardR.Top + 14, XPct, CardR.Top + 19);
    DrawSmoothRoundRect(C, R, 2, CLR_LINHA, clNone, 0);
    R.Right := R.Left + Round(46 * Res.Pct / 100);
    if R.Right > R.Left + 2 then DrawSmoothRoundRect(C, R, 2, CLR_ACENTO, clNone, 0);
    XPct := XPct - 54;
  end;

  { titulo com realce }
  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  Spans := DestSpansLinha(D.TituloF, -1, Res);
  Txt := D.Titulo;
  if Txt = '' then Txt := '(sem t'#237'tulo)';
  if Sel then
    DesenharRealce(C, Txt, Spans, Classes.Rect(CardR.Left + 14, CardR.Top + 6, XPct, CardR.Top + 24), 1, CLR_SECAO, False)
  else
    DesenharRealce(C, Txt, Spans, Classes.Rect(CardR.Left + 14, CardR.Top + 6, XPct, CardR.Top + 24), 1, CLR_TEXTO, False);

  { meta }
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := CLR_MUDO;
  C.Brush.Style := bsClear;
  R := Classes.Rect(CardR.Left + 14, CardR.Top + 26, CardR.Right - 10, CardR.Top + 42);
  Txt := MetaDoc(D);
  DrawText(C.Handle, PChar(Txt), -1, R, DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  { trechos }
  Trechos := DestTrechos(Res, 2);
  try
    Y := CardR.Top + 44;
    for I := 0 to Trechos.Count - 1 do
    begin
      Lin := Integer(Trechos[I]);
      X := CardR.Left + 14;
      C.Font.Size := 7;
      C.Font.Style := [fsBold];
      C.Font.Color := CLR_MUDO;
      Rot := D.Linhas[Lin].Secao;
      if Rot <> '' then
      begin
        Rot := AnsiUpperCase(Rot) + ' '#187;
        if C.TextWidth(Rot) > 140 then
        begin
          while (Length(Rot) > 4) and (C.TextWidth(Rot + '...') > 140) do Delete(Rot, Length(Rot) - 2, 1);
        end;
        C.Brush.Style := bsClear;
        C.TextOut(X, Y + 2, Rot);
        X := X + C.TextWidth(Rot) + 5;
      end;
      C.Font.Size := 9;
      C.Font.Style := [];
      Spans := DestSpansLinha(D.Linhas[Lin].Folded, Lin, Res);
      Txt := TextoSemMarcadorComSpans(D.Linhas[Lin].Texto, Spans, Spans2);
      DesenharRealce(C, Txt, Spans2, Classes.Rect(X, Y, CardR.Right - 10, Y + 18), 1, CLR_TEXTO2, False);
      Inc(Y, 18);
    end;
  finally
    Trechos.Free;
  end;

  { pilulas: tipo, leituras, hinos }
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  X := CardR.Left + 14;
  Y := CardR.Bottom - 24;
  for I := Low(DEST_TIPOS_CHAVE) to High(DEST_TIPOS_CHAVE) do
    if D.TemTipo(DEST_TIPOS_CHAVE[I]) and (X > 0) then
      X := PilulaEsq(C, DEST_TIPOS[I], X, Y, CLR_TIPO_BG, CLR_TIPO_FG, CardR.Right - 10);
  for I := 0 to High(D.Refs) do
  begin
    if (X < 0) or (I >= 3) then Break;
    X := PilulaEsq(C, DestRefRotulo(D.Refs[I]), X, Y, CLR_REF_BG, CLR_REF_FG, CardR.Right - 10);
  end;
  if (X > 0) and (D.Hinos <> '') then
  begin
    Txt := StringReplace(Copy(D.Hinos, 2, Length(D.Hinos) - 2), ';', ', ', [rfReplaceAll]);
    X := PilulaEsq(C, 'Hino ' + Txt, X, Y, CLR_HINO_BG, CLR_HINO_FG, CardR.Right - 10);
  end;
  if (X > 0) and (D.Clipes.Count > 0) then
    PilulaEsq(C, 'Clipe', X, Y, $00F9F5F1, CLR_TEXTO2, CardR.Right - 10);
  C.Brush.Style := bsSolid;
end;

procedure TFDestaquesCst.lstResultadosClick(Sender: TObject);
begin
  MontarPrevia;
end;

procedure TFDestaquesCst.lstResultadosDblClick(Sender: TObject);
begin
  btnConfirmaClick(nil);
end;

procedure TFDestaquesCst.lstResultadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnConfirmaClick(nil);
  end;
end;

{------------------------------------------------------------------------------}
{ Previa                                                                       }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.MontarPrevia;
var
  I, Prim: Integer;
  Res: TDestResultado;
  D: TDestDoc;
begin
  I := lstResultados.ItemIndex;
  if (I < 0) or (I > High(FResultados)) then
  begin
    FDocPrev := -1;
    lblPrevTitulo.Caption := '';
    lblPrevMeta.Caption := '';
    lstPreview.Items.Clear;
    pbEntidades.Invalidate;
    Exit;
  end;
  FDocPrev := I;
  Res := FResultados[I];
  D := Res.Doc;
  if D.Titulo <> '' then lblPrevTitulo.Caption := D.Titulo else lblPrevTitulo.Caption := '(sem t'#237'tulo)';
  lblPrevMeta.Caption := MetaDoc(D);
  pbEntidades.Invalidate;

  Prim := -1;
  lstPreview.Items.BeginUpdate;
  try
    lstPreview.Items.Clear;
    for I := 0 to High(D.Linhas) do
    begin
      lstPreview.Items.Add('');
      if (Prim < 0) and (Length(DestSpansLinha(D.Linhas[I].Folded, I, Res)) > 0) then
        Prim := I;
    end;
  finally
    lstPreview.Items.EndUpdate;
  end;
  if Prim > 2 then lstPreview.TopIndex := Prim - 2 else lstPreview.TopIndex := 0;
end;

procedure TFDestaquesCst.lstPreviewMeasureItem(Control: TWinControl; Index: Integer;
  var Height: Integer);
var
  D: TDestDoc;
  L: TDestLinha;
  W: Integer;
  Vazio: TDestSpanArray;
begin
  Height := 22;
  if (FDocPrev < 0) or (FDocPrev > High(FResultados)) then Exit;
  D := FResultados[FDocPrev].Doc;
  if (Index < 0) or (Index > High(D.Linhas)) then Exit;
  L := D.Linhas[Index];
  if Trim(L.Texto) = '' then
  begin
    Height := 8;
    Exit;
  end;
  if L.EhSecao then
  begin
    Height := 34;
    Exit;
  end;
  W := lstPreview.ClientWidth - 52;
  if W < 200 then W := 400;
  lstPreview.Canvas.Font.Name := ObterNomeFonte;
  lstPreview.Canvas.Font.Size := 10;
  lstPreview.Canvas.Font.Style := [];
  SetLength(Vazio, 0);
  Height := DesenharRealce(lstPreview.Canvas, SemMarcador(L.Texto), Vazio,
    Rect(0, 0, W, 0), 0, clBlack, True) + 6;
end;

procedure TFDestaquesCst.lstPreviewDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  D: TDestDoc;
  L: TDestLinha;
  Res: TDestResultado;
  Spans, Spans2: TDestSpanArray;
  Txt: string;
  R: TRect;
  Cor: TColor;
begin
  C := lstPreview.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  if (FDocPrev < 0) or (FDocPrev > High(FResultados)) then Exit;
  Res := FResultados[FDocPrev];
  D := Res.Doc;
  if (Index < 0) or (Index > High(D.Linhas)) then Exit;
  L := D.Linhas[Index];
  C.Font.Name := ObterNomeFonte;
  if Trim(L.Texto) = '' then Exit;

  if L.EhSecao then
  begin
    R := Classes.Rect(Rect.Left + 16, Rect.Top + 10, Rect.Left + 20, Rect.Bottom - 4);
    DrawSmoothRoundRect(C, R, 2, CLR_ACENTO, clNone, 0);
    C.Brush.Style := bsClear;
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := CLR_SECAO;
    C.TextOut(Rect.Left + 28, Rect.Top + 12, AnsiUpperCase(L.Secao));
    C.Brush.Style := bsSolid;
    Exit;
  end;

  Spans := DestSpansLinha(L.Folded, Index, Res);
  Txt := TextoSemMarcadorComSpans(L.Texto, Spans, Spans2);
  C.Font.Size := 10;
  C.Font.Style := [];
  if L.EhClipe then
  begin
    Cor := CLR_CLIPE;
    C.Brush.Style := bsClear;
    C.Font.Color := CLR_CLIPE;
    C.TextOut(Rect.Left + 18, Rect.Top + 1, #187);
  end
  else
  begin
    Cor := CLR_TEXTO2;
    C.Brush.Color := $00C2B5A9;
    C.Brush.Style := bsSolid;
    C.FillRect(Classes.Rect(Rect.Left + 20, Rect.Top + 8, Rect.Left + 24, Rect.Top + 12));
  end;
  DesenharRealce(C, Txt, Spans2, Classes.Rect(Rect.Left + 32, Rect.Top, Rect.Right - 20, Rect.Bottom),
    0, Cor, False);
end;

procedure TFDestaquesCst.pbEntidadesPaint(Sender: TObject);
var
  C: TCanvas;
  D: TDestDoc;
  X, I, J, Lim: Integer;
  Vistos, S: string;

  procedure Rotulo(const ATxt: string; AY: Integer);
  begin
    C.Brush.Style := bsClear;
    C.Font.Size := 7;
    C.Font.Style := [fsBold];
    C.Font.Color := CLR_MUDO;
    C.TextOut(0, AY + 3, ATxt);
  end;

begin
  C := pbEntidades.Canvas;
  C.Brush.Color := pnlHeadPrev.Color;
  C.FillRect(pbEntidades.ClientRect);
  if (FDocPrev < 0) or (FDocPrev > High(FResultados)) then Exit;
  D := FResultados[FDocPrev].Doc;
  C.Font.Name := ObterNomeFonte;
  Lim := pbEntidades.Width - 4;

  Rotulo('LEITURAS', 0);
  X := 70;
  Vistos := '|';
  C.Font.Size := 8;
  C.Font.Style := [];
  for I := 0 to High(D.Refs) do
  begin
    S := DestRefRotulo(D.Refs[I]);
    if Pos('|' + S + '|', Vistos) > 0 then Continue;
    Vistos := Vistos + S + '|';
    C.Font.Size := 8;
    C.Font.Style := [];
    X := PilulaEsq(C, S, X, 0, CLR_REF_BG, CLR_REF_FG, Lim);
    if X < 0 then Break;
  end;
  if Length(D.Refs) = 0 then
  begin
    C.Font.Size := 8; C.Font.Style := []; C.Font.Color := CLR_MUDO;
    C.TextOut(70, 2, #151);
  end;

  Rotulo('CULTO', 24);
  X := 70;
  C.Font.Size := 8;
  C.Font.Style := [];
  for I := Low(DEST_TIPOS_CHAVE) to High(DEST_TIPOS_CHAVE) do
    if D.TemTipo(DEST_TIPOS_CHAVE[I]) and (X > 0) then
      X := PilulaEsq(C, DEST_TIPOS[I], X, 24, CLR_TIPO_BG, CLR_TIPO_FG, Lim);
  if (X > 0) and (D.Hinos <> '') then
  begin
    S := Copy(D.Hinos, 2, Length(D.Hinos) - 2);
    while (X > 0) and (S <> '') do
    begin
      J := Pos(';', S);
      if J = 0 then J := Length(S) + 1;
      X := PilulaEsq(C, 'Hino ' + Copy(S, 1, J - 1), X, 24, CLR_HINO_BG, CLR_HINO_FG, Lim);
      Delete(S, 1, J);
    end;
  end;
  if (X > 0) and (D.Clipes.Count > 0) then
  begin
    if D.Clipes.Count = 1 then S := '1 clipe' else S := IntToStr(D.Clipes.Count) + ' clipes';
    X := PilulaEsq(C, S, X, 24, $00F9F5F1, CLR_TEXTO2, Lim);
  end;
  if (X > 0) and (D.SecoesExib.Count > 0) then
  begin
    if D.SecoesExib.Count = 1 then S := '1 se'#231#227'o'
    else S := IntToStr(D.SecoesExib.Count) + ' se'#231#245'es';
    PilulaEsq(C, S, X, 24, $00F9F5F1, CLR_TEXTO2, Lim);
  end;
  C.Brush.Style := bsSolid;
end;

{------------------------------------------------------------------------------}
{ Aplicar na grade                                                             }
{------------------------------------------------------------------------------}

procedure TFDestaquesCst.AplicarNaGrade(ATodos: Boolean);
const
  BASE_SQL =
    'SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT ' +
    'FROM DESTAQUES ' +
    'WHERE ID_DESTAQUE IS NOT NULL ';
  ORDER_SQL = ' ORDER BY ID_DESTAQUE DESC';
  LOTE_IN = 500;
  MAX_CASE = 400;
var
  Where, Lista, OrdemSql: string;
  I, IdSel: Integer;
begin
  IdSel := IdSelecionado;
  Where := '';
  OrdemSql := ORDER_SQL;
  if not ATodos then
  begin
    Lista := '';
    for I := 0 to High(FResultados) do
    begin
      if (I mod LOTE_IN) = 0 then
      begin
        if Lista <> '' then Lista := Lista + ') OR ';
        Lista := Lista + 'ID_DESTAQUE IN (';
      end
      else
        Lista := Lista + ',';
      Lista := Lista + IntToStr(FResultados[I].Doc.Id);
    end;
    Where := ' AND (' + Lista + ')) ';
    { mantem a ordem de relevancia na grade }
    if (not FConsulta.Vazia) and (Length(FResultados) <= MAX_CASE) then
    begin
      OrdemSql := ' ORDER BY CASE ID_DESTAQUE';
      for I := 0 to High(FResultados) do
        OrdemSql := OrdemSql + ' WHEN ' + IntToStr(FResultados[I].Doc.Id) + ' THEN ' + IntToStr(I);
      OrdemSql := OrdemSql + ' ELSE ' + IntToStr(Length(FResultados)) + ' END, ID_DESTAQUE DESC';
    end
    else if not FConsulta.Vazia then
      OrdemSql := ' ORDER BY DATA_CULTO DESC, ID_DESTAQUE DESC';
  end;

  try
    dmDados.qrDestaques.Close;
    dmDados.qrDestaques.SQLWhere.Clear;
    dmDados.qrDestaques.SQL.Text := BASE_SQL + Where + OrdemSql;
    dmDados.qrDestaques.Open;
    if IdSel > 0 then
      dmDados.qrDestaques.Locate('ID_DESTAQUE', IdSel, []);
  except
    on E: Exception do
    begin
      dmDados.qrDestaques.SQLWhere.Clear;
      dmDados.qrDestaques.SQL.Text := BASE_SQL + ORDER_SQL;
      try
        dmDados.qrDestaques.Open;
      except
      end;
      WebErro('Erro ao aplicar a pesquisa: ' + E.Message, 'Pesquisa de Destaques');
      Exit;
    end;
  end;

  if ATodos then GUltimaBusca := '' else GUltimaBusca := Trim(edtBusca.Text);
  GUltimoId := IdSel;
  ModalResult := mrOk;
end;

procedure TFDestaquesCst.btnConfirmaClick(Sender: TObject);
begin
  EsconderSugestoes;
  if FConsulta.Vazia then
  begin
    AplicarNaGrade(True);
    Exit;
  end;
  if Length(FResultados) = 0 then
  begin
    WebAlerta('Nenhum destaque corresponde a esta pesquisa. Remova algum filtro ou ' +
      'ative a busca aproximada.', 'Pesquisa de Destaques', wdkInfo);
    edtBusca.SetFocus;
    Exit;
  end;
  AplicarNaGrade(False);
end;

procedure TFDestaquesCst.btnMostrarTodosClick(Sender: TObject);
begin
  AplicarNaGrade(True);
end;

procedure TFDestaquesCst.btnCancelaClick(Sender: TObject);
begin
  GUltimaBusca := Trim(edtBusca.Text);
  ModalResult := mrCancel;
end;

end.
