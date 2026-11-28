unit uFormDestaques;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ShellAPI, IB_Components, IB_Access, IB_Grid,
  uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput,
  Grids;

type
  TFormDestaques = class(TForm)
    pnlTop: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    btnNovoDestaque: TWebButton;
    pnlBarraBotoes: TWebPanel;
    btnEditar: TWebButton;
    btnExcluir: TWebButton;
    btnAbrirTXT: TWebButton;
    btnAbrirPastaTXT: TWebButton;
    btnSnippets: TWebButton;
    btnImportarTXT: TWebButton;
    pnlCentral: TWebPanel;
    grdDestaques: TWebGrid;
    btnFiltros: TWebButton;
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnNovoDestaqueClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnAbrirTXTClick(Sender: TObject);
    procedure btnAbrirPastaTXTClick(Sender: TObject);
    procedure btnSnippetsClick(Sender: TObject);
    procedure btnImportarTXTClick(Sender: TObject);
    procedure grdDestaquesDblClick(Sender: TObject);
    procedure grdDestaquesKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnFiltrosClick(Sender: TObject);
    procedure btnLowerThirdOvl3Click(Sender: TObject);
    procedure btnAddAgendaClick(Sender: TObject);
  private
    FBtnLowerThirdOvl3: TWebButton;
    FBtnAddAgenda: TWebButton;
    procedure AjustarLayoutResponsivo;
    procedure AbrirEdicaoDestaque;
  public
    { Public declarations }
  end;

var
  FormDestaques: TFormDestaques;

implementation

uses udmDados, uFormCadDestaque, uFormSnippetsCultos, uAbas, uWebDialog,
     uDestaquesCst, uFormExibicao, uVMixContracts, uGtTitler, uProjectionManager,
     uHistoricoCultoService, uFormAgendaCulto;

{$R *.dfm}

procedure TFormDestaques.FormShow(Sender: TObject);
begin
  KeyPreview := True;
  OnKeyDown := FormKeyDownHandler;
  AjustarLayoutResponsivo;
  grdDestaques.DataSource := dmDados.dsDestaques;

  if not dmDados.qrDestaques.Active then
    dmDados.qrDestaques.Open;
end;

procedure TFormDestaques.FormResize(Sender: TObject);
begin
  AjustarLayoutResponsivo;
end;

procedure TFormDestaques.AjustarLayoutResponsivo;
begin
  if (pnlTop <> nil) and (btnNovoDestaque <> nil) then
  begin
    btnNovoDestaque.Anchors := [akTop, akLeft];
    btnNovoDestaque.Left := pnlTop.ClientWidth - 16 - btnNovoDestaque.Width;

    if FBtnLowerThirdOvl3 = nil then
    begin
      FBtnLowerThirdOvl3 := TWebButton.Create(Self);
      FBtnLowerThirdOvl3.Parent := pnlTop;
      FBtnLowerThirdOvl3.Width := 168;
      FBtnLowerThirdOvl3.Height := btnNovoDestaque.Height;
      FBtnLowerThirdOvl3.Top := btnNovoDestaque.Top;
      FBtnLowerThirdOvl3.ButtonStyle := wbsAmber;
      FBtnLowerThirdOvl3.Caption := 'Lower-Third Ovl 3';
      FBtnLowerThirdOvl3.OnClick := btnLowerThirdOvl3Click;
    end;
    FBtnLowerThirdOvl3.Left := btnNovoDestaque.Left - 10 - FBtnLowerThirdOvl3.Width;

    if FBtnAddAgenda = nil then
    begin
      FBtnAddAgenda := TWebButton.Create(Self);
      FBtnAddAgenda.Parent := pnlTop;
      FBtnAddAgenda.Width := 108;
      FBtnAddAgenda.Height := btnNovoDestaque.Height;
      FBtnAddAgenda.Top := btnNovoDestaque.Top;
      FBtnAddAgenda.ButtonStyle := wbsGhostBlue;
      FBtnAddAgenda.Caption := '+ Agenda';
      FBtnAddAgenda.OnClick := btnAddAgendaClick;
    end;
    FBtnAddAgenda.Left := FBtnLowerThirdOvl3.Left - 8 - FBtnAddAgenda.Width;

    if lblSub <> nil then
    begin
      if FBtnAddAgenda.Left - lblSub.Left - 12 > 120 then
        lblSub.Width := FBtnAddAgenda.Left - lblSub.Left - 12
      else
        lblSub.Width := 120;
    end;
  end;
end;

procedure TFormDestaques.AbrirEdicaoDestaque;
var
  IdDestaque: Integer;
  Tit: string;
  Frm: TForm;
begin
  if not dmDados.qrDestaques.Active or dmDados.qrDestaques.IsEmpty then
  begin
    btnNovoDestaqueClick(nil);
    Exit;
  end;

  IdDestaque := dmDados.qrDestaques.FieldByName('ID_DESTAQUE').AsInteger;
  Tit := Trim(dmDados.qrDestaques.FieldByName('TITULO').AsString);
  if Tit = '' then
    Tit := '#' + IntToStr(IdDestaque);

  GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque, 'Destaque: ' + Tit,
    'DESTAQUE_' + IntToStr(IdDestaque), Frm);

  if (Frm <> nil) and (Frm is TFormCadDestaque) then
  begin
    if TFormCadDestaque(Frm).IdDestaque <> IdDestaque then
      TFormCadDestaque(Frm).CarregarDestaque(IdDestaque);
  end;
end;

procedure TFormDestaques.btnNovoDestaqueClick(Sender: TObject);
var
  Frm: TForm;
begin
  if not dmDados.qrDestaques.Active then
    dmDados.qrDestaques.Open;

  GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque, 'Novo Destaque', '', Frm);
  if (Frm <> nil) and (Frm is TFormCadDestaque) then
    TFormCadDestaque(Frm).IniciarNovoDestaque;
end;

procedure TFormDestaques.btnEditarClick(Sender: TObject);
begin
  AbrirEdicaoDestaque;
end;

procedure TFormDestaques.btnExcluirClick(Sender: TObject);
var
  Tit, NomeArq, CaminhoPasta, CaminhoCompleto: string;
  IdDestaque, I: Integer;
begin
  if not dmDados.qrDestaques.Active or dmDados.qrDestaques.IsEmpty then
    Exit;

  IdDestaque := dmDados.qrDestaques.FieldByName('ID_DESTAQUE').AsInteger;
  Tit := dmDados.qrDestaques.FieldByName('TITULO').AsString;
  NomeArq := ExtractFileName(Trim(dmDados.qrDestaques.FieldByName('ARQUIVO_TXT').AsString));

  if WebConfirmarExclusao('Excluir Destaque do Culto?',
       'Deseja realmente excluir as anota'#231#245'es do destaque "' + Tit + '"?' + #13#10 +
       'Esta a'#231#227'o remover'#225' o registro do banco de dados e o TXT vinculado.',
       'Sim, Excluir', 'Cancelar') then
  begin
    for I := Screen.FormCount - 1 downto 0 do
    begin
      if (Screen.Forms[I] is TFormCadDestaque) and
         (TFormCadDestaque(Screen.Forms[I]).IdDestaque = IdDestaque) then
      begin
        TFormCadDestaque(Screen.Forms[I]).DescartarAlteracoesSemConfirmar;
      end;
    end;
    GerenciadorAbas.FecharAbaPorChave('DESTAQUE_' + IntToStr(IdDestaque));

    dmDados.qrDestaques.Delete;
    dmDados.IB_Transaction1.CommitRetaining;

    if NomeArq <> '' then
    begin
      CaminhoPasta := Trim(udmDados.G_CaminhoDestaques);
      if CaminhoPasta = '' then
        CaminhoPasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';
      CaminhoCompleto := IncludeTrailingPathDelimiter(CaminhoPasta) + NomeArq;
      if FileExists(CaminhoCompleto) then
        SysUtils.DeleteFile(CaminhoCompleto);
    end;
  end;
end;

procedure TFormDestaques.btnAbrirTXTClick(Sender: TObject);
var
  NomeArq, CaminhoPasta, CaminhoCompleto: string;
begin
  if not dmDados.qrDestaques.Active or dmDados.qrDestaques.IsEmpty then
  begin
    WebAlerta('Selecione um destaque na lista para abrir o arquivo TXT correspondente.',
      'Nenhum Destaque Selecionado', wdkInfo);
    Exit;
  end;

  NomeArq := dmDados.qrDestaques.FieldByName('ARQUIVO_TXT').AsString;
  CaminhoPasta := udmDados.G_CaminhoDestaques;
  if Trim(CaminhoPasta) = '' then
    CaminhoPasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';

  CaminhoCompleto := IncludeTrailingPathDelimiter(CaminhoPasta) + NomeArq;

  if FileExists(CaminhoCompleto) then
    ShellExecute(0, 'open', PChar(CaminhoCompleto), nil, nil, SW_SHOWNORMAL)
  else
    WebErro('O arquivo TXT n'#227'o foi encontrado no caminho esperado:' + #13#10 + CaminhoCompleto,
      'Arquivo TXT N'#227'o Encontrado');
end;

procedure TFormDestaques.btnAbrirPastaTXTClick(Sender: TObject);
var
  CaminhoPasta: string;
begin
  CaminhoPasta := udmDados.G_CaminhoDestaques;
  if Trim(CaminhoPasta) = '' then
    CaminhoPasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';

  if not DirectoryExists(CaminhoPasta) then
    ForceDirectories(CaminhoPasta);

  ShellExecute(0, 'explore', PChar(CaminhoPasta), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormDestaques.btnSnippetsClick(Sender: TObject);
var
  I: Integer;
begin
  try
    Application.CreateForm(TFormSnippetsCultos, FormSnippetsCultos);
    FormSnippetsCultos.ShowModal;
  finally
    FreeAndNil(FormSnippetsCultos);
  end;
  for I := 0 to Screen.FormCount - 1 do
    if Screen.Forms[I] is TFormCadDestaque then
      TFormCadDestaque(Screen.Forms[I]).CarregarListaSnippets;
end;

procedure TFormDestaques.btnImportarTXTClick(Sender: TObject);
var
  CaminhoPasta, Erro: string;
  QtdImp, QtdAtu: Integer;
begin
  CaminhoPasta := Trim(udmDados.G_CaminhoDestaques);
  if CaminhoPasta = '' then
    CaminhoPasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';

  if not WebConfirmar('Importar Destaques em TXT?',
       'Deseja importar para o banco de dados os arquivos .txt da pasta configurada?' + #13#10 +
       '"' + CaminhoPasta + '"',
       'Sim, Importar Agora', 'Cancelar') then
    Exit;

  if dmDados.ImportarDestaquesTXT(QtdImp, QtdAtu, Erro) then
  begin
    WebSucesso(
      Format('Importa'#231#227'o conclu'#237'da com sucesso!' + #13#10#13#10 +
             '- Novos destaques importados: %d' + #13#10 +
             '- Destaques existentes atualizados: %d' + #13#10 +
             '- Pasta: %s',
             [QtdImp, QtdAtu, CaminhoPasta]),
      'Destaques Importados');
  end
  else
    WebErro('Ocorreu uma falha ao importar os arquivos TXT:' + #13#10 + Erro,
      'Erro na Importa'#231#227'o');
end;

procedure TFormDestaques.grdDestaquesDblClick(Sender: TObject);
begin
  AbrirEdicaoDestaque;
end;

procedure TFormDestaques.grdDestaquesKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    AbrirEdicaoDestaque;
  end
  else if Key = VK_F2 then
  begin
    Key := 0;
    btnNovoDestaqueClick(nil);
  end;
end;

procedure TFormDestaques.FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ActiveControl is TCustomEdit then Exit;
  if Key = VK_F2 then
  begin
    Key := 0;
    btnNovoDestaqueClick(nil);
  end
  else if (Key = VK_RETURN) and (ActiveControl = grdDestaques) then
  begin
    Key := 0;
    AbrirEdicaoDestaque;
  end;
end;

procedure TFormDestaques.btnFiltrosClick(Sender: TObject);
begin
  try
    Application.CreateForm(TFDestaquesCst, FDestaquesCst);
    FDestaquesCst.ShowModal;
  finally
    FreeAndNil(FDestaquesCst);
  end;
end;

procedure TFormDestaques.btnLowerThirdOvl3Click(Sender: TObject);
var
  ColId, ColTit, ColPreg, ColDesc, ColData: TIB_Column;
  Payload: TGtTitlePayload;
  Tit, Preg, DescTxt, DataStr: string;
  IdDest: Integer;
begin
  if not dmDados.qrDestaques.Active or dmDados.qrDestaques.IsEmpty then
  begin
    WebAlerta('Selecione um destaque na lista para enviar como Lower-Third (Overlay 3).',
      'Nenhum Destaque Selecionado', wdkInfo);
    Exit;
  end;

  Tit := '';
  Preg := '';
  DescTxt := '';
  DataStr := '';

  IdDest := 0;
  ColId := dmDados.qrDestaques.FindField('ID_DESTAQUE');
  if ColId <> nil then IdDest := ColId.AsInteger;
  ColTit := dmDados.qrDestaques.FindField('TITULO');
  if ColTit <> nil then Tit := Trim(ColTit.AsString);
  ColPreg := dmDados.qrDestaques.FindField('PREGADOR');
  if ColPreg <> nil then Preg := Trim(ColPreg.AsString);
  ColDesc := dmDados.qrDestaques.FindField('DESCRICAO');
  if ColDesc <> nil then DescTxt := Trim(ColDesc.AsString);
  ColData := dmDados.qrDestaques.FindField('DATA_CULTO');
  if ColData <> nil then DataStr := Trim(ColData.AsString);

  Payload := DefaultGtTitlePayload(gtkLowerThird);
  if Tit <> '' then
    Payload.Headline := Tit
  else
    Payload.Headline := 'Destaque do Culto';

  if (Preg <> '') and (DataStr <> '') then
    Payload.Subhead := Preg + '  |  ' + DataStr
  else if Preg <> '' then
    Payload.Subhead := Preg
  else if DescTxt <> '' then
    Payload.Subhead := Copy(StringReplace(DescTxt, #13#10, ' ', [rfReplaceAll]), 1, 120)
  else
    Payload.Subhead := DataStr;

  if ProjectionManager.AlternarTituloOverlayGT(3, Payload) then
    RegistrarHistoricoCulto('DESTAQUE', 'PROJETOU_DESTAQUE', Payload.Headline,
      Trim('Lower-Third Ovl 3 | ' + Payload.Subhead), DescTxt, IdDest, Tit);
end;

procedure TFormDestaques.btnAddAgendaClick(Sender: TObject);
var
  IdDest: Integer;
  Tit, Preg, ArqTxt, Sub: string;
begin
  if not dmDados.qrDestaques.Active or dmDados.qrDestaques.IsEmpty then
  begin
    WebAlerta('Selecione um destaque na lista para adicionar '#224' Agenda do Culto.',
      'Nenhum Destaque Selecionado', wdkInfo);
    Exit;
  end;
  IdDest := dmDados.qrDestaques.FieldByName('ID_DESTAQUE').AsInteger;
  Tit := Trim(dmDados.qrDestaques.FieldByName('TITULO').AsString);
  Preg := Trim(dmDados.qrDestaques.FieldByName('PREGADOR').AsString);
  ArqTxt := Trim(dmDados.qrDestaques.FieldByName('ARQUIVO_TXT').AsString);
  if Tit = '' then Tit := 'Destaque #' + IntToStr(IdDest);
  if Preg <> '' then Sub := 'Pregador: ' + Preg else Sub := 'Destaques do Culto';
  if AgendaAdicionarItem('DESTAQUE', Tit, Sub, IdDest, ArqTxt) > 0 then
    WebSucesso('Destaque "' + Tit + '" adicionado '#224' Agenda do Culto!');
end;

end.
