unit uFormFiltroHinariosDtSearch;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, CheckLst, IB_Components, IB_Access,
  uWebButton, uWebLabel, uWebPanel, uWebInput, uWebToggle, uWebRadioGroup,
  uWebListBox, uWebCheckListBox, uDtSearchEngine;

type
  TFormFiltroHinariosDtSearch = class(TForm)
    pnlHeader: TWebPanel;
    lblTitulo: TWebLabel;
    lblSubTitulo: TWebLabel;
    btnFechar: TWebButton;
    pnlCentral: TWebPanel;
    pnlEsquerda: TWebPanel;
    lblHinariosDisponiveis: TWebLabel;
    lblContadorSelecionados: TWebLabel;
    pnlAcoesLista: TWebPanel;
    btnMarcarTodos: TWebButton;
    btnDesmarcarTodos: TWebButton;
    btnInverterSelecao: TWebButton;
    clbHinarios: TWebCheckListBox;
    pnlOpcoesBusca: TWebPanel;
    lblTituloOpcoes: TWebLabel;
    chkSemAcentos: TWebToggle;
    chkSinonimos: TWebToggle;
    chkStemming: TWebToggle;
    rgTipoBusca: TWebRadioGroup;
    lblFuzziness: TWebLabel;
    cboFuzziness: TWebComboBox;
    lblOrdenacao: TWebLabel;
    cboOrdenacao: TWebComboBox;
    pnlDireita: TWebPanel;
    lblTituloOperadores: TWebLabel;
    lblSubOperadores: TWebLabel;
    pnlGradeOperadores: TWebPanel;
    btnAnd: TWebButton;
    btnOr: TWebButton;
    btnNot: TWebButton;
    btnNear: TWebButton;
    btnFrase: TWebButton;
    btnSinonimosExp: TWebButton;
    lblTituloPalavras: TWebLabel;
    lblSubPalavras: TWebLabel;
    edtFiltroPalavra: TWebEdit;
    chkOcultarCurtas: TWebToggle;
    lstPalavrasFrequentes: TWebListBox;
    pnlPreviewBusca: TWebPanel;
    lblPreviewBusca: TWebLabel;
    edtPreviewBusca: TWebEdit;
    pnlRodape: TWebPanel;
    btnAplicar: TWebButton;
    btnCancelar: TWebButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnFecharClick(Sender: TObject);
    procedure btnMarcarTodosClick(Sender: TObject);
    procedure btnDesmarcarTodosClick(Sender: TObject);
    procedure btnInverterSelecaoClick(Sender: TObject);
    procedure clbHinariosClickCheck(Sender: TObject);
    procedure btnAndClick(Sender: TObject);
    procedure btnOrClick(Sender: TObject);
    procedure btnNotClick(Sender: TObject);
    procedure btnNearClick(Sender: TObject);
    procedure btnFraseClick(Sender: TObject);
    procedure btnSinonimosExpClick(Sender: TObject);
    procedure lstPalavrasFrequentesDblClick(Sender: TObject);
    procedure edtPreviewBuscaChange(Sender: TObject);
    procedure edtFiltroPalavraChange(Sender: TObject);
    procedure chkOcultarCurtasClick(Sender: TObject);
    procedure btnAplicarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    FEditAlvo: TWebEdit;
    FIndexRef: TDtSearchIndex;
    FPastasOriginal: TStringList;
    FListaPastasReais: TStringList;
    procedure CarregarHinariosDoBanco;
    procedure CarregarPalavrasFrequentes;
    procedure AtualizarContadorHinarios;
    procedure InserirTextoNoEditAlvo(const ATexto: string; AAdicionarEspacos: Boolean = True);
    procedure SincronizarPreviewEdit;
  public
    class function Executar(AEditBusca: TWebEdit; AIndex: TDtSearchIndex;
      APastasSelecionadas: TStringList; var ASemAcentos, AUsarSinonimos,
      AUsarStemming: Boolean; var AModoBusca, AFuzziness, ASortMode: Integer): Boolean;
  end;

var
  FormFiltroHinariosDtSearch: TFormFiltroHinariosDtSearch;

implementation

uses udmDados;

{$R *.dfm}

{ Metodo Estatico de Execucao }

class function TFormFiltroHinariosDtSearch.Executar(AEditBusca: TWebEdit;
  AIndex: TDtSearchIndex; APastasSelecionadas: TStringList;
  var ASemAcentos, AUsarSinonimos, AUsarStemming: Boolean;
  var AModoBusca, AFuzziness, ASortMode: Integer): Boolean;
var
  F: TFormFiltroHinariosDtSearch;
  I: Integer;
  NomePasta: string;
begin
  Result := False;
  F := TFormFiltroHinariosDtSearch.Create(Application);
  try
    F.FEditAlvo := AEditBusca;
    F.FIndexRef := AIndex;
    F.chkSemAcentos.Checked := ASemAcentos;
    F.chkSinonimos.Checked  := AUsarSinonimos;
    F.chkStemming.Checked   := AUsarStemming;
    if (AModoBusca >= 0) and (AModoBusca <= 3) then
      F.rgTipoBusca.ItemIndex := AModoBusca
    else
      F.rgTipoBusca.ItemIndex := 0;

    if (AFuzziness >= 0) and (AFuzziness <= 3) then
      F.cboFuzziness.ItemIndex := AFuzziness
    else
      F.cboFuzziness.ItemIndex := 0;

    if (ASortMode >= 0) and (ASortMode <= 2) then
      F.cboOrdenacao.ItemIndex := ASortMode
    else
      F.cboOrdenacao.ItemIndex := 0;

    F.CarregarHinariosDoBanco;

    { Marca as pastas que ja estavam selecionadas anteriormente }
    if (APastasSelecionadas <> nil) and (APastasSelecionadas.Count > 0) then
    begin
      for I := 0 to F.clbHinarios.Items.Count - 1 do
      begin
        NomePasta := F.FListaPastasReais[I];
        F.clbHinarios.Checked[I] := (APastasSelecionadas.IndexOf(NomePasta) >= 0);
      end;
    end
    else
    begin
      { Se nada selecionado, marca todos por padrao para busca global }
      for I := 0 to F.clbHinarios.Items.Count - 1 do
        F.clbHinarios.Checked[I] := True;
    end;

    F.AtualizarContadorHinarios;
    F.CarregarPalavrasFrequentes;
    F.SincronizarPreviewEdit;

    if F.ShowModal = mrOk then
    begin
      Result := True;
      ASemAcentos    := F.chkSemAcentos.Checked;
      AUsarSinonimos := F.chkSinonimos.Checked;
      AUsarStemming  := F.chkStemming.Checked;
      AModoBusca     := F.rgTipoBusca.ItemIndex;
      if F.cboFuzziness.ItemIndex >= 0 then
        AFuzziness := F.cboFuzziness.ItemIndex
      else
        AFuzziness := 0;
      if F.cboOrdenacao.ItemIndex >= 0 then
        ASortMode := F.cboOrdenacao.ItemIndex
      else
        ASortMode := 0;

      if APastasSelecionadas <> nil then
      begin
        APastasSelecionadas.Clear;
        for I := 0 to F.clbHinarios.Items.Count - 1 do
        begin
          if F.clbHinarios.Checked[I] then
            APastasSelecionadas.Add(F.FListaPastasReais[I]);
        end;
      end;
    end;
  finally
    F.Free;
  end;
end;

{ Eventos do Formulario }

procedure TFormFiltroHinariosDtSearch.FormCreate(Sender: TObject);
begin
  FPastasOriginal := TStringList.Create;
  FListaPastasReais := TStringList.Create;
  ShowHint := True;
  btnNear.Hint := 'Proximidade bidirecional W/N (tamb'#233'm aceita PRE/N e NOT W/N no campo)';
  btnAnd.Hint := 'Ambos os termos ou express'#245'es devem estar presentes';
  btnOr.Hint := 'Pelo menos um dos termos deve ocorrer';
  btnNot.Hint := 'Exclui hinos com o termo (suporta AND NOT e NOT W/N)';
  btnFrase.Hint := 'No modo Booleana dtSearch, palavras seguidas sem operador j'#225' buscam frase exata cont'#237'gua';
  btnSinonimosExp.Hint := 'Expande a '#250'ltima palavra em grupo (A OR B OR C) com sin'#244'nimos b'#237'blicos';
end;

procedure TFormFiltroHinariosDtSearch.FormDestroy(Sender: TObject);
begin
  FPastasOriginal.Free;
  FListaPastasReais.Free;
end;

procedure TFormFiltroHinariosDtSearch.FormShow(Sender: TObject);
begin
  AtualizarContadorHinarios;
  SincronizarPreviewEdit;
  if clbHinarios.CanFocus then
    clbHinarios.SetFocus;
end;

procedure TFormFiltroHinariosDtSearch.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    btnAplicarClick(Self);
  end;
end;

procedure TFormFiltroHinariosDtSearch.btnFecharClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFormFiltroHinariosDtSearch.CarregarHinariosDoBanco;
var
  qr: TIB_Query;
  PastaNome, ItemLegenda: string;
  QtdHinos: Integer;
begin
  clbHinarios.Items.Clear;
  FListaPastasReais.Clear;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT PASTA, COUNT(1) AS TOTAL FROM HINOS GROUP BY PASTA ORDER BY PASTA';
    qr.Open;
    while not qr.Eof do
    begin
      PastaNome := Trim(qr.FieldByName('PASTA').AsString);
      QtdHinos  := qr.FieldByName('TOTAL').AsInteger;
      if PastaNome <> '' then
      begin
        ItemLegenda := Format('%s  (%d hinos)', [PastaNome, QtdHinos]);
        clbHinarios.Items.Add(ItemLegenda);
        FListaPastasReais.Add(PastaNome);
      end;
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;
end;

procedure TFormFiltroHinariosDtSearch.CarregarPalavrasFrequentes;
var
  Freqs: TDtWordFreqArray;
  PastasFiltro: TStringList;
  I: Integer;
  Prefix: string;
begin
  lstPalavrasFrequentes.Items.Clear;
  if (FIndexRef = nil) or (FIndexRef.DocCount = 0) then
  begin
    lstPalavrasFrequentes.Items.Add('(Execute ou reindexe para carregar o vocabul'#225'rio ao vivo)');
    Exit;
  end;

  PastasFiltro := TStringList.Create;
  try
    for I := 0 to clbHinarios.Items.Count - 1 do
      if clbHinarios.Checked[I] and (I < FListaPastasReais.Count) then
        PastasFiltro.Add(FListaPastasReais[I]);

    if PastasFiltro.Count = 0 then
    begin
      lstPalavrasFrequentes.Items.Add('(Marque ao menos um hin'#225'rio para listar palavras)');
      Exit;
    end;

    // Se todos estiverem marcados, passa nil para contabilizar todo o corpus diretamente
    if PastasFiltro.Count >= FListaPastasReais.Count then
      PastasFiltro.Clear;

    Prefix := '';
    if edtFiltroPalavra <> nil then
      Prefix := Trim(edtFiltroPalavra.Text);

    FIndexRef.GetWordFrequencies(PastasFiltro, Prefix, 250,
      (chkOcultarCurtas <> nil) and chkOcultarCurtas.Checked, Freqs);

    lstPalavrasFrequentes.Items.BeginUpdate;
    try
      for I := 0 to High(Freqs) do
        lstPalavrasFrequentes.Items.Add(Format('%-18s  (%d ocorr. / %d hinos)',
          [Freqs[I].Word, Freqs[I].TotalCount, Freqs[I].DocCount]));
    finally
      lstPalavrasFrequentes.Items.EndUpdate;
    end;
  finally
    PastasFiltro.Free;
  end;
end;

procedure TFormFiltroHinariosDtSearch.AtualizarContadorHinarios;
var
  I, Marcados, Total: Integer;
begin
  Marcados := 0;
  Total := clbHinarios.Items.Count;
  for I := 0 to Total - 1 do
    if clbHinarios.Checked[I] then
      Inc(Marcados);

  if Marcados = Total then
    lblContadorSelecionados.Caption := Format('Todos marcados (%d hin'#225'rios)', [Total])
  else if Marcados = 0 then
    lblContadorSelecionados.Caption := 'Nenhum hin'#225'rio marcado'
  else
    lblContadorSelecionados.Caption := Format('%d de %d hin'#225'rios marcados', [Marcados, Total]);
end;

procedure TFormFiltroHinariosDtSearch.btnMarcarTodosClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to clbHinarios.Items.Count - 1 do
    clbHinarios.Checked[I] := True;
  AtualizarContadorHinarios;
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.btnDesmarcarTodosClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to clbHinarios.Items.Count - 1 do
    clbHinarios.Checked[I] := False;
  AtualizarContadorHinarios;
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.btnInverterSelecaoClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to clbHinarios.Items.Count - 1 do
    clbHinarios.Checked[I] := not clbHinarios.Checked[I];
  AtualizarContadorHinarios;
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.clbHinariosClickCheck(Sender: TObject);
begin
  AtualizarContadorHinarios;
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.SincronizarPreviewEdit;
begin
  if FEditAlvo <> nil then
    edtPreviewBusca.Text := FEditAlvo.Text
  else
    edtPreviewBusca.Text := '';
end;

procedure TFormFiltroHinariosDtSearch.InserirTextoNoEditAlvo(const ATexto: string; AAdicionarEspacos: Boolean);
var
  TextoAtual, NovoTexto: string;
begin
  if FEditAlvo = nil then Exit;

  TextoAtual := Trim(FEditAlvo.Text);
  if TextoAtual = '' then
    NovoTexto := Trim(ATexto)
  else if AAdicionarEspacos then
    NovoTexto := TextoAtual + ' ' + Trim(ATexto) + ' '
  else
    NovoTexto := TextoAtual + ' ' + Trim(ATexto);

  FEditAlvo.Text := NovoTexto;
  FEditAlvo.SelStart := Length(NovoTexto);
  SincronizarPreviewEdit;
end;

procedure TFormFiltroHinariosDtSearch.btnAndClick(Sender: TObject);
begin
  InserirTextoNoEditAlvo('AND', True);
end;

procedure TFormFiltroHinariosDtSearch.btnOrClick(Sender: TObject);
begin
  InserirTextoNoEditAlvo('OR', True);
end;

procedure TFormFiltroHinariosDtSearch.btnNotClick(Sender: TObject);
begin
  InserirTextoNoEditAlvo('NOT', True);
end;

procedure TFormFiltroHinariosDtSearch.btnNearClick(Sender: TObject);
begin
  InserirTextoNoEditAlvo('W/5', True);
end;

procedure TFormFiltroHinariosDtSearch.btnFraseClick(Sender: TObject);
var
  TextoAtual: string;
begin
  if FEditAlvo = nil then Exit;
  TextoAtual := Trim(FEditAlvo.Text);
  if (Length(TextoAtual) >= 2) and (TextoAtual[1] = '"') and (TextoAtual[Length(TextoAtual)] = '"') then
    Exit;

  if TextoAtual = '' then
    FEditAlvo.Text := '""'
  else
    FEditAlvo.Text := '"' + TextoAtual + '"';

  FEditAlvo.SelStart := Length(FEditAlvo.Text);
  SincronizarPreviewEdit;
end;

procedure TFormFiltroHinariosDtSearch.btnSinonimosExpClick(Sender: TObject);
var
  TextoAtual, UltimaPalavra, Expressao: string;
  Sins: TStringList;
  P, I: Integer;
begin
  if FEditAlvo = nil then Exit;
  TextoAtual := Trim(FEditAlvo.Text);
  UltimaPalavra := TextoAtual;
  P := LastDelimiter(' ', UltimaPalavra);
  if P > 0 then
    UltimaPalavra := Trim(Copy(UltimaPalavra, P + 1, MaxInt));
  UltimaPalavra := StringReplace(UltimaPalavra, '"', '', [rfReplaceAll]);
  UltimaPalavra := StringReplace(UltimaPalavra, '(', '', [rfReplaceAll]);
  UltimaPalavra := StringReplace(UltimaPalavra, ')', '', [rfReplaceAll]);

  Sins := TStringList.Create;
  try
    if UltimaPalavra <> '' then
      DtExpandSynonyms(UltimaPalavra, Sins);

    if Sins.Count > 1 then
    begin
      Expressao := '(';
      for I := 0 to Sins.Count - 1 do
      begin
        if I > 0 then Expressao := Expressao + ' OR ';
        Expressao := Expressao + Sins[I];
      end;
      Expressao := Expressao + ')';
      InserirTextoNoEditAlvo(Expressao, True);
    end
    else
      InserirTextoNoEditAlvo('(ceu OR gloria OR paraiso)', True);
  finally
    Sins.Free;
  end;
end;

procedure TFormFiltroHinariosDtSearch.lstPalavrasFrequentesDblClick(Sender: TObject);
var
  Linha, Palavra: string;
  P: Integer;
begin
  if lstPalavrasFrequentes.ItemIndex < 0 then Exit;
  Linha := lstPalavrasFrequentes.Items[lstPalavrasFrequentes.ItemIndex];
  if (Linha = '') or (Linha[1] = '(') then Exit;
  P := Pos('(', Linha);
  if P > 0 then
    Palavra := Trim(Copy(Linha, 1, P - 1))
  else
    Palavra := Trim(Linha);

  if Palavra <> '' then
    InserirTextoNoEditAlvo(Palavra, False);
end;

procedure TFormFiltroHinariosDtSearch.edtFiltroPalavraChange(Sender: TObject);
begin
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.chkOcultarCurtasClick(Sender: TObject);
begin
  CarregarPalavrasFrequentes;
end;

procedure TFormFiltroHinariosDtSearch.edtPreviewBuscaChange(Sender: TObject);
begin
  if (FEditAlvo <> nil) and (FEditAlvo.Text <> edtPreviewBusca.Text) then
    FEditAlvo.Text := edtPreviewBusca.Text;
end;

procedure TFormFiltroHinariosDtSearch.btnAplicarClick(Sender: TObject);
var
  I, Marcados: Integer;
begin
  Marcados := 0;
  for I := 0 to clbHinarios.Items.Count - 1 do
    if clbHinarios.Checked[I] then
      Inc(Marcados);

  if Marcados = 0 then
  begin
    ShowMessage('Por favor, selecione ao menos um hin'#225'rio na lista antes de aplicar.');
    Exit;
  end;

  ModalResult := mrOk;
end;

procedure TFormFiltroHinariosDtSearch.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
