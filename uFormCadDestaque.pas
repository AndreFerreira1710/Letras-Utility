unit uFormCadDestaque;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, IB_Components, IB_Controls,
  IB_Access, Mask, IB_EditButton, uWebButton, uWebLabel, uWebPanel, uWebInput;

type
  TFormCadDestaque = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    btnGerenciarSnippets: TWebButton;
    pnlCorpo: TWebPanel;
    lblSnippets: TWebLabel;
    lblSubSnippet: TWebLabel;
    lblCampoTitulo: TWebLabel;
    lblCampoPregador: TWebLabel;
    lblCampoDestaques: TWebLabel;
    lblAtalhosVSCode: TWebLabel;
    cboSnippets: TWebComboBox;
    IB_EditTitulo: TWebIBEdit;
    IB_EditPregador: TWebIBEdit;
    IB_MemoDestaques: TWebIBMemo;
    pnlRodape: TWebPanel;
    lblStatusArquivo: TWebLabel;
    btnSalvar: TWebButton;
    btnCancelar: TWebButton;
    qrDestaque: TIB_Query;
    dsDestaque: TIB_DataSource;
    qSnippetsCultos: TIB_Query;
    dsSnippetsCultos: TIB_DataSource;
    WebLabel1: TWebLabel;
    edtTamFonte: TWebEdit;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure cboSnippetsChange(Sender: TObject);
    procedure btnGerenciarSnippetsClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure edtTamFonteEnter(Sender: TObject);
    procedure edtTamFonteExit(Sender: TObject);
    procedure lblAtalhosVSCodeClick(Sender: TObject);
  private
    FIdDestaque : Integer;
    FCarregandoSnippets: Boolean;
    FCarregandoRegistro: Boolean;
    FStatusPadrao, sTamFonteOld: string;
    FOrigTitulo: string;
    FOrigPregador: string;
    FOrigDescricao: string;
    FIgnorarCloseQuery: Boolean;
    FAlterado: Boolean;
    procedure GarantirConexaoQueries;
    procedure RegistrarSnapshotOriginal;
    function TemAlteracoesPendentes: Boolean;
    function SalvarDestaque(AMostrarConfirmacao: Boolean): Boolean;
    procedure AoEditarCampo(Sender: TObject);
    procedure AoMudarStatusMultiCursor(Sender: TObject; AAtivo: Boolean;
      AQtdOcorrencias: Integer; const APalavra: string);
    procedure AoExpandirPrefixoSnippet(Sender: TObject; const APrefixo: string;
      var AConteudoSnippet: string; var AExpandir: Boolean);
  public
    procedure CarregarListaSnippets;
    procedure IniciarNovoDestaque;
    procedure CarregarDestaque(AIdDestaque: Integer);
    procedure DescartarAlteracoesSemConfirmar;
    property IdDestaque: Integer read FIdDestaque;
  end;

var
  FormCadDestaque: TFormCadDestaque;

implementation

uses udmDados, uAbas, uFormSnippetsCultos, uWebDialog;

{$R *.dfm}

procedure TFormCadDestaque.GarantirConexaoQueries;
begin
  qrDestaque.IB_Connection := dmDados.cnMestre;
  qrDestaque.IB_Transaction := dmDados.IB_Transaction1;

  qSnippetsCultos.IB_Connection := dmDados.cnMestre;
  qSnippetsCultos.IB_Transaction := dmDados.IB_Transaction1;
end;

procedure TFormCadDestaque.FormShow(Sender: TObject);
begin
  GarantirConexaoQueries;
  CarregarListaSnippets;
  OnCloseQuery := FormCloseQuery;
  IB_EditTitulo.OnChange := AoEditarCampo;
  IB_EditPregador.OnChange := AoEditarCampo;
  IB_MemoDestaques.OnChange := AoEditarCampo;
  IB_MemoDestaques.OnMultiCursorChange := AoMudarStatusMultiCursor;
  IB_MemoDestaques.OnExpandirPrefixo := AoExpandirPrefixoSnippet;

  lblAtalhosVSCode.Cursor := crHandPoint;
  lblAtalhosVSCode.Hint := 'Clique para visualizar o guia com todos os atalhos do VS Code suportados';
  lblAtalhosVSCode.ShowHint := True;

  if Trim(G_TamFontDestaques) <> '' then
  begin
    edtTamFonte.Text := Trim(G_TamFontDestaques);
    IB_MemoDestaques.Font.Size := StrToInt(Trim(G_TamFontDestaques));
  end;
end;

procedure TFormCadDestaque.RegistrarSnapshotOriginal;
begin
  FOrigTitulo := IB_EditTitulo.Text;
  FOrigPregador := IB_EditPregador.Text;
  FOrigDescricao := IB_MemoDestaques.Text;
  FAlterado := False;
  FIgnorarCloseQuery := False;
end;

function TFormCadDestaque.TemAlteracoesPendentes: Boolean;
begin
  if FIgnorarCloseQuery or (not qrDestaque.Active) then
  begin
    Result := False;
    Exit;
  end;
  Result := FAlterado or
    (IB_EditTitulo.Text <> FOrigTitulo) or
    (IB_EditPregador.Text <> FOrigPregador) or
    (IB_MemoDestaques.Text <> FOrigDescricao);
end;

procedure TFormCadDestaque.DescartarAlteracoesSemConfirmar;
begin
  FIgnorarCloseQuery := True;
  FAlterado := False;
  IB_MemoDestaques.LimparMultiCursor;
  if qrDestaque.Active and (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Cancel;
end;

procedure TFormCadDestaque.AoEditarCampo(Sender: TObject);
begin
  if FCarregandoRegistro then Exit;
  if (IB_EditTitulo.Text <> FOrigTitulo) or
     (IB_EditPregador.Text <> FOrigPregador) or
     (IB_MemoDestaques.Text <> FOrigDescricao) then
  begin
    FAlterado := True;
    if (not IB_MemoDestaques.MultiCursorAtivo) and (lblStatusArquivo <> nil) then
    begin
      lblStatusArquivo.Font.Color := $001F5BB8;
      lblStatusArquivo.Font.Style := [];
      lblStatusArquivo.Caption := '* Altera'#231#245'es n'#227'o salvas (Ctrl+S para salvar)';
    end;
  end
  else
  begin
    FAlterado := False;
    if (not IB_MemoDestaques.MultiCursorAtivo) and (lblStatusArquivo <> nil) then
    begin
      lblStatusArquivo.Font.Color := CLR_TXT_MUTED;
      lblStatusArquivo.Font.Style := [];
      lblStatusArquivo.Caption := FStatusPadrao;
    end;
  end;
end;

procedure TFormCadDestaque.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  Resp: TModalResult;
  Tit: string;
begin
  if not TemAlteracoesPendentes then
  begin
    CanClose := True;
    Exit;
  end;

  Tit := Trim(IB_EditTitulo.Text);
  if Tit = '' then Tit := 'Sem t'#237'tulo';

  Resp := WebPerguntar3Opcoes(
    'Salvar Altera'#231#245'es do Destaque?',
    'Existem altera'#231#245'es n'#227'o salvas em "' + Tit + '".' + #13#10 +
    'Deseja salvar antes de fechar?',
    'Salvar e Fechar',
    'Descartar',
    'Cancelar');

  if Resp = mrYes then
    CanClose := SalvarDestaque(False)
  else if Resp = mrNo then
  begin
    DescartarAlteracoesSemConfirmar;
    CanClose := True;
  end
  else
    CanClose := False;
end;

procedure TFormCadDestaque.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  IB_MemoDestaques.LimparMultiCursor;
  if qrDestaque.Active and (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Cancel;
end;

procedure TFormCadDestaque.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // Atalho VS Code Ctrl + S para salvar imediatamente os destaques (nao-bloqueante)
  if (Key = Ord('S')) and (ssCtrl in Shift) and not (ssShift in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    SalvarDestaque(False);
  end;
end;

procedure TFormCadDestaque.AoMudarStatusMultiCursor(Sender: TObject; AAtivo: Boolean;
  AQtdOcorrencias: Integer; const APalavra: string);
begin
  if AAtivo then
  begin
    lblStatusArquivo.Font.Color := CLR_PRIMARIA;
    lblStatusArquivo.Font.Style := [fsBold];
    lblStatusArquivo.Caption := Format(
      'MULTI-CURSOR ATIVO (Ctrl+D): %d ocorr'#234'ncia(s) de "%s" — Digite para editar todas ou [ESC] p/ sair',
      [AQtdOcorrencias, Copy(APalavra, 1, 24)]);
  end
  else
  begin
    lblStatusArquivo.Font.Color := CLR_TXT_MUTED;
    lblStatusArquivo.Font.Style := [];
    if FStatusPadrao <> '' then
      lblStatusArquivo.Caption := FStatusPadrao
    else
      lblStatusArquivo.Caption := 'Pronto para edi'#231#227'o dos destaques.';
  end;
end;

procedure TFormCadDestaque.AoExpandirPrefixoSnippet(Sender: TObject; const APrefixo: string;
  var AConteudoSnippet: string; var AExpandir: Boolean);
var
  PrefBuscado, PrefBanco, TitSnippet: string;
begin
  AExpandir := False;
  AConteudoSnippet := '';
  PrefBuscado := AnsiUpperCase(Trim(APrefixo));
  if PrefBuscado = '' then Exit;

  GarantirConexaoQueries;
  if not qSnippetsCultos.Active then
    qSnippetsCultos.Open;

  qSnippetsCultos.First;
  while not qSnippetsCultos.Eof do
  begin
    PrefBanco := AnsiUpperCase(Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString));
    if (PrefBanco <> '') and (PrefBanco = PrefBuscado) then
    begin
      TitSnippet := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
      AConteudoSnippet := qSnippetsCultos.FieldByName('CONTEUDO').AsString;
      AExpandir := True;
      FStatusPadrao := 'Snippet "' + TitSnippet + '" expandido via atalho [' + APrefixo + ' + Tab].';
      lblStatusArquivo.Caption := FStatusPadrao;
      Exit;
    end;
    qSnippetsCultos.Next;
  end;
end;

procedure TFormCadDestaque.CarregarListaSnippets;
var
  IdSnippet: Integer;
  NomeSnippet, Prefixo: string;
begin
  FCarregandoSnippets := True;
  try
    GarantirConexaoQueries;
    cboSnippets.Items.Clear;
    cboSnippets.Items.Add('-- Selecione um Snippet de Culto --');

    qSnippetsCultos.Close;
    qSnippetsCultos.Open;
    while not qSnippetsCultos.Eof do
    begin
      IdSnippet := qSnippetsCultos.FieldByName('ID_SNIPPET').AsInteger;
      NomeSnippet := Trim(qSnippetsCultos.FieldByName('TITULO').AsString);
      Prefixo := Trim(qSnippetsCultos.FieldByName('PREFIXO').AsString);
      if Prefixo <> '' then
        cboSnippets.Items.AddObject(NomeSnippet + ' [' + Prefixo + ']', TObject(IdSnippet))
      else
        cboSnippets.Items.AddObject(NomeSnippet, TObject(IdSnippet));
      qSnippetsCultos.Next;
    end;

    cboSnippets.ItemIndex := 0;
  finally
    FCarregandoSnippets := False;
  end;
end;

procedure TFormCadDestaque.IniciarNovoDestaque;
begin
  FCarregandoRegistro := True;
  try
    GarantirConexaoQueries;
    CarregarListaSnippets;
    IB_MemoDestaques.LimparMultiCursor;

    FIdDestaque := 0;
    qrDestaque.Close;
    qrDestaque.ParamByName('P_ID').AsInteger := -1;
    qrDestaque.Open;
    qrDestaque.Insert;

    qrDestaque.FieldByName('TITULO').AsString := FormatDateTime('dddd dd.mm.yyyy', Now);
    qrDestaque.FieldByName('DATA_CULTO').AsDateTime := Date;

    lblTituloForm.Caption := 'NOVO DESTAQUE DO CULTO';
    FStatusPadrao := 'Novo registro em edi'#231#227'o (ainda n'#227'o salvo)';
    lblStatusArquivo.Font.Color := CLR_TXT_MUTED;
    lblStatusArquivo.Font.Style := [];
    lblStatusArquivo.Caption := FStatusPadrao;
    RegistrarSnapshotOriginal;
  finally
    FCarregandoRegistro := False;
  end;

  if IB_EditTitulo.CanFocus then
    IB_EditTitulo.SetFocus;
end;

procedure TFormCadDestaque.CarregarDestaque(AIdDestaque: Integer);
var
  Tit, Arq: string;
begin
  FCarregandoRegistro := True;
  try
    GarantirConexaoQueries;
    CarregarListaSnippets;
    IB_MemoDestaques.LimparMultiCursor;

    FIdDestaque := AIdDestaque;
    qrDestaque.Close;
    qrDestaque.ParamByName('P_ID').AsInteger := AIdDestaque;
    qrDestaque.Open;

    if not qrDestaque.IsEmpty then
    begin
      Tit := qrDestaque.FieldByName('TITULO').AsString;
      Arq := qrDestaque.FieldByName('ARQUIVO_TXT').AsString;
      lblTituloForm.Caption := 'EDITANDO DESTAQUE: ' + UpperCase(Tit);
      if Trim(Arq) <> '' then
        FStatusPadrao := 'Arquivo TXT: ' + Arq
      else
        FStatusPadrao := 'Registro #' + IntToStr(AIdDestaque) + ' carregado.';
      lblStatusArquivo.Font.Color := CLR_TXT_MUTED;
      lblStatusArquivo.Font.Style := [];
      lblStatusArquivo.Caption := FStatusPadrao;
      qrDestaque.Edit;
    end;
    RegistrarSnapshotOriginal;
  finally
    FCarregandoRegistro := False;
  end;

  if IB_MemoDestaques.CanFocus then
    IB_MemoDestaques.SetFocus;
end;

procedure TFormCadDestaque.cboSnippetsChange(Sender: TObject);
var
  IdEscolhido: Integer;
  ConteudoSnippet, TitSnippet, TextoAtual: string;
  Resp: TModalResult;
begin
  if FCarregandoSnippets then Exit;
  if cboSnippets.ItemIndex <= 0 then Exit;

  IdEscolhido := Integer(cboSnippets.Items.Objects[cboSnippets.ItemIndex]);
  if not qSnippetsCultos.Active then
    qSnippetsCultos.Open;

  if qSnippetsCultos.Locate('ID_SNIPPET', IdEscolhido, []) then
  begin
    TitSnippet := qSnippetsCultos.FieldByName('TITULO').AsString;
    ConteudoSnippet := qSnippetsCultos.FieldByName('CONTEUDO').AsString;

    if not qrDestaque.Active then
      IniciarNovoDestaque;

    if not (qrDestaque.State in [dssInsert, dssEdit]) then
      qrDestaque.Edit;

    TextoAtual := Trim(qrDestaque.FieldByName('DESCRICAO').AsString);
    if TextoAtual = '' then
    begin
      qrDestaque.FieldByName('DESCRICAO').AsString := ConteudoSnippet;
    end
    else
    begin
      Resp := WebPerguntar3Opcoes(
        'Inserir Snippet "' + TitSnippet + '"',
        'O campo de destaques j'#225' possui anota'#231#245'es. Como deseja aplicar o modelo selecionado?',
        'Substituir Tudo',
        'Adicionar ao Final',
        'Cancelar');
      if Resp = mrYes then
        qrDestaque.FieldByName('DESCRICAO').AsString := ConteudoSnippet
      else if Resp = mrNo then
        qrDestaque.FieldByName('DESCRICAO').AsString := TextoAtual + #13#10#13#10 + ConteudoSnippet;
    end;

    if IB_MemoDestaques.CanFocus then
      IB_MemoDestaques.SetFocus;
  end;
end;

procedure TFormCadDestaque.btnGerenciarSnippetsClick(Sender: TObject);
begin
  try
    Application.CreateForm(TFormSnippetsCultos, FormSnippetsCultos);
    FormSnippetsCultos.ShowModal;
  finally
    FreeAndNil(FormSnippetsCultos);
  end;
  CarregarListaSnippets;
end;

function TFormCadDestaque.SalvarDestaque(AMostrarConfirmacao: Boolean): Boolean;
var
  NomeArquivoTXT: string;
  Tit, Preg, Desc: string;
  IdSalvo: Integer;
begin
  Result := False;
  if not qrDestaque.Active then Exit;

  IB_MemoDestaques.LimparMultiCursor;

  if not (qrDestaque.State in [dssInsert, dssEdit]) then
    qrDestaque.Edit;

  if Trim(IB_EditTitulo.Text) = '' then
  begin
    WebAlerta('Por favor, informe o t'#237'tulo dos destaques do culto.', 'Campo Obrigat'#243'rio');
    IB_EditTitulo.SetFocus;
    Exit;
  end;

  Tit  := IB_EditTitulo.Text;
  Preg := IB_EditPregador.Text;
  Desc := IB_MemoDestaques.Text;

  if qrDestaque.FieldByName('TITULO').AsString <> Tit then
    qrDestaque.FieldByName('TITULO').AsString := Tit;
  if qrDestaque.FieldByName('PREGADOR').AsString <> Preg then
    qrDestaque.FieldByName('PREGADOR').AsString := Preg;
  if qrDestaque.FieldByName('DESCRICAO').AsString <> Desc then
    qrDestaque.FieldByName('DESCRICAO').AsString := Desc;

  // Recupera o nome do arquivo TXT ja vinculado ao registro (se houver) para evitar duplicacao
  NomeArquivoTXT := Trim(qrDestaque.FieldByName('ARQUIVO_TXT').AsString);

  // Exporta ou atualiza o arquivo TXT na pasta DESTAQUES (mantem e altera o mesmo arquivo)
  dmDados.ExportarDestaqueTXT(Tit, Preg, Desc, NomeArquivoTXT);
  if (qrDestaque.State = dssInsert) and qrDestaque.FieldByName('ID_DESTAQUE').IsNull then
    qrDestaque.FieldByName('ID_DESTAQUE').AsInteger := dmDados.ObterProximoID('GEN_DESTAQUES_ID');

  qrDestaque.FieldByName('ARQUIVO_TXT').AsString := NomeArquivoTXT;
  IdSalvo := qrDestaque.FieldByName('ID_DESTAQUE').AsInteger;

  qrDestaque.Post;
  dmDados.IB_Transaction1.CommitRetaining;

  FIdDestaque := IdSalvo;
  FCarregandoRegistro := True;
  try
    qrDestaque.Edit;
  finally
    FCarregandoRegistro := False;
  end;

  // Atualiza a listagem principal de Destaques
  if dmDados.qrDestaques.Active then
  begin
    dmDados.qrDestaques.Refresh;
    dmDados.qrDestaques.Locate('ID_DESTAQUE', IdSalvo, []);
  end;

  lblTituloForm.Caption := 'EDITANDO DESTAQUE: ' + UpperCase(Tit);
  FStatusPadrao := Format('Salvo '#224's %s em %s', [FormatDateTime('hh:nn:ss', Now), NomeArquivoTXT]);
  lblStatusArquivo.Font.Color := $002E7D32;
  lblStatusArquivo.Font.Style := [fsBold];
  lblStatusArquivo.Caption := FStatusPadrao;
  RegistrarSnapshotOriginal;

  // Atualiza o nome e chave da aba estilo Notepad Windows 11
  GerenciadorAbas.AtualizarAbaDoForm(Self, 'Destaque: ' + Tit, 'DESTAQUE_' + IntToStr(IdSalvo));

  Result := True;
  if AMostrarConfirmacao then
    WebSucesso('Destaques salvos com sucesso!' + #13#10#13#10 +
               'Arquivo na pasta DESTAQUES:' + #13#10 + NomeArquivoTXT,
               'Destaque Salvo');
end;

procedure TFormCadDestaque.btnSalvarClick(Sender: TObject);
begin
  SalvarDestaque(Sender = btnSalvar);
end;

procedure TFormCadDestaque.btnCancelarClick(Sender: TObject);
begin
  if Parent is TWinControl then
    GerenciadorAbas.FecharAbaDoForm(Self)
  else if CloseQuery then
  begin
    DescartarAlteracoesSemConfirmar;
    ModalResult := mrCancel;
  end;
end;

procedure TFormCadDestaque.edtTamFonteEnter(Sender: TObject);
begin
  sTamFonteOld := edtTamFonte.Text;
end;

procedure TFormCadDestaque.edtTamFonteExit(Sender: TObject);
begin
  if (Trim(sTamFonteOld) <> Trim(edtTamFonte.Text)) and
     (Trim(edtTamFonte.Text) <> '') then
  begin
    G_TamFontDestaques := Trim(edtTamFonte.Text);
    dmDados.SalvarConfiguracoes;
    IB_MemoDestaques.Font.Size := StrToInt(Trim(G_TamFontDestaques));
  end
  else
  if Trim(edtTamFonte.Text) = '' then
  begin
    edtTamFonte.Text := Trim(G_TamFontDestaques);
  end;
end;

procedure TFormCadDestaque.lblAtalhosVSCodeClick(Sender: TObject);
begin
  IB_MemoDestaques.ExibirGuiaAtalhosVSCode;
end;

end.
