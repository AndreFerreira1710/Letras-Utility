unit uFormConfiguracoes;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, FileCtrl, IB_Components, IB_Access, IB_Controls, IB_Grid,
  Mask, IB_EditButton, Grids, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput, uWebTabBar, uWebToggle;

type
  TFormConfiguracoes = class(TForm)
    pnlHeader: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    tabBarConfig: TWebTabBar;
    pgcConfig: TPageControl;
    tsOperadores: TTabSheet;
    grdOperadores: TWebGrid;
    splOperadores: TSplitter;
    pnlEditOperador: TWebPanel;
    lblNomeOp: TWebLabel;
    lblUsuarioOp: TWebLabel;
    lblSenhaOp: TWebLabel;
    lblPermissaoOp: TWebLabel;
    IB_EditNome: TWebIBEdit;
    IB_EditUsuario: TWebIBEdit;
    IB_EditSenha: TWebIBEdit;
    cboPermissao: TWebComboBox;
    chkAtivo: TWebToggle;
    btnNovoOp: TWebButton;
    btnSalvarOp: TWebButton;
    btnCancelarOp: TWebButton;
    btnExcluirOp: TWebButton;
    tsCaminhos: TTabSheet;
    pnlCaminhos: TWebPanel;
    lblCaminhoHinos: TWebLabel;
    lblCaminhoTxt: TWebLabel;
    lblMonitorPref: TWebLabel;
    lblBancoFB: TWebLabel;
    edtCaminhoHinos: TWebEdit;
    btnBrowseHinos: TWebButton;
    edtCaminhoDestaques: TWebEdit;
    btnBrowseDestaques: TWebButton;
    cboMonitorPadrao: TWebComboBox;
    edtBancoDados: TWebEdit;
    btnSalvarConfig: TWebButton;
    btnSincronizarHinos: TWebButton;
    btnAtualizarMensagens: TWebButton;
    edtTamFontePadrao: TWebEdit;
    WebLabel1: TWebLabel;
    procedure FormShow(Sender: TObject);
    procedure btnNovoOpClick(Sender: TObject);
    procedure btnSalvarOpClick(Sender: TObject);
    procedure btnCancelarOpClick(Sender: TObject);
    procedure btnExcluirOpClick(Sender: TObject);
    procedure grdOperadoresDblClick(Sender: TObject);
    procedure btnBrowseHinosClick(Sender: TObject);
    procedure btnBrowseDestaquesClick(Sender: TObject);
    procedure btnSalvarConfigClick(Sender: TObject);
    procedure btnSincronizarHinosClick(Sender: TObject);
    procedure btnAtualizarMensagensClick(Sender: TObject);
    procedure btnConfigVMixStudioClick(Sender: TObject);
  private
    FCarregando: Boolean;
    FBtnConfigVMixStudio: TWebButton;
    procedure CarregarMonitores;
    procedure SincronizarCamposOperador;
    procedure DataSetAfterScroll(IB_Dataset: TIB_Dataset);
  public
    { Public declarations }
  end;

var
  FormConfiguracoes: TFormConfiguracoes;

implementation

uses udmDados, uWebDialog, uFormAguarde, uCriptografia, uVMixDialogs;

{$R *.dfm}

procedure TFormConfiguracoes.FormShow(Sender: TObject);
begin
  FCarregando := True;
  try
    // Controle de Acesso Baseado em Papel (RBAC)
    if UpperCase(Trim(udmDados.G_Permissao)) <> 'ADMIN' then
    begin
      tsOperadores.TabVisible := False;
      pgcConfig.ActivePage := tsCaminhos;
      edtBancoDados.ReadOnly := True;
    end
    else
    begin
      tsOperadores.TabVisible := True;
      pgcConfig.ActivePage := tsOperadores;
      edtBancoDados.ReadOnly := False;
    end;

    grdOperadores.DataSource := dmDados.dsOperadores;

    IB_EditNome.DataSource := dmDados.dsOperadores;
    IB_EditNome.DataField := 'NOME';

    IB_EditUsuario.DataSource := dmDados.dsOperadores;
    IB_EditUsuario.DataField := 'USUARIO';

    // Senha desvinculada de binding direto para prevencao de vazamento e mascarada
    IB_EditSenha.DataSource := nil;
    IB_EditSenha.DataField := '';
    IB_EditSenha.PasswordChar := '*';
    IB_EditSenha.Text := '';

    dmDados.qrOperadores.AfterScroll := DataSetAfterScroll;

    edtCaminhoHinos.Text     := udmDados.G_CaminhoHinos;
    edtCaminhoDestaques.Text := udmDados.G_CaminhoDestaques;
    edtBancoDados.Text       := udmDados.G_BancoFB;
    edtTamFontePadrao.Text   := udmDados.G_TamFontDestaques;

    CarregarMonitores;
    SincronizarCamposOperador;
    if (FBtnConfigVMixStudio = nil) and (tsCaminhos <> nil) then
    begin
      FBtnConfigVMixStudio := TWebButton.Create(Self);
      FBtnConfigVMixStudio.Parent := tsCaminhos;
      FBtnConfigVMixStudio.Left := 32;
      FBtnConfigVMixStudio.Top := 374;
      FBtnConfigVMixStudio.Width := 340;
      FBtnConfigVMixStudio.Height := 42;
      FBtnConfigVMixStudio.ButtonStyle := wbsDarkSlate;
      FBtnConfigVMixStudio.Caption := 'Config Studio vMix Pro (FFmpeg / Stream / Web PIN)';
      FBtnConfigVMixStudio.OnClick := btnConfigVMixStudioClick;
    end;
  finally
    FCarregando := False;
  end;
end;

procedure TFormConfiguracoes.CarregarMonitores;
var
  I: Integer;
  Descricao, PrimarioStr: string;
begin
  cboMonitorPadrao.Items.Clear;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[I].Primary then
      PrimarioStr := '(Principal)'
    else
      PrimarioStr := '(Secund'#225'rio / Tel'#227'o)';

    Descricao := Format('Monitor %d: %d x %d  %s',
      [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height, PrimarioStr]);
    cboMonitorPadrao.Items.Add(Descricao);
  end;

  if (udmDados.G_MonitorPadrao >= 0) and (udmDados.G_MonitorPadrao < Screen.MonitorCount) then
    cboMonitorPadrao.ItemIndex := udmDados.G_MonitorPadrao
  else
    cboMonitorPadrao.ItemIndex := 0;
end;

procedure TFormConfiguracoes.DataSetAfterScroll(IB_Dataset: TIB_Dataset);
begin
  if not FCarregando then
    SincronizarCamposOperador;
end;

procedure TFormConfiguracoes.SincronizarCamposOperador;
var
  Perm, Ativo: string;
begin
  IB_EditSenha.Text := '';
  if not dmDados.qrOperadores.Active or dmDados.qrOperadores.IsEmpty then
    Exit;

  Perm  := UpperCase(Trim(dmDados.qrOperadores.FieldByName('PERMISSAO').AsString));
  Ativo := UpperCase(Trim(dmDados.qrOperadores.FieldByName('ATIVO').AsString));

  if Perm = 'OPERADOR' then
    cboPermissao.ItemIndex := 1
  else
    cboPermissao.ItemIndex := 0;

  chkAtivo.Checked := (Ativo = 'S');
end;

procedure TFormConfiguracoes.btnNovoOpClick(Sender: TObject);
begin
  dmDados.qrOperadores.Insert;
  cboPermissao.ItemIndex := 0;
  chkAtivo.Checked := True;
  IB_EditSenha.Text := '';
  IB_EditNome.SetFocus;
end;

procedure TFormConfiguracoes.btnSalvarOpClick(Sender: TObject);
var
  NovaSenha, SalvarHash: string;
begin
  if Trim(IB_EditNome.Text) = '' then
  begin
    WebAlerta('Por favor, informe o nome do operador.', 'Campo Obrigat'#243'rio');
    IB_EditNome.SetFocus;
    Exit;
  end;

  if Trim(IB_EditUsuario.Text) = '' then
  begin
    WebAlerta('Por favor, informe o usu'#225'rio para login.', 'Campo Obrigat'#243'rio');
    IB_EditUsuario.SetFocus;
    Exit;
  end;

  NovaSenha := Trim(IB_EditSenha.Text);

  // Insercao de novo operador: senha e obrigatoria e com comprimento minimo
  if dmDados.qrOperadores.State = dssInsert then
  begin
    if NovaSenha = '' then
    begin
      WebAlerta('Por favor, informe a senha do novo operador.', 'Campo Obrigat'#243'rio');
      IB_EditSenha.SetFocus;
      Exit;
    end;

    if Length(NovaSenha) < 4 then
    begin
      WebAlerta('A senha deve possuir no m'#237'nimo 4 caracteres para maior seguran'#231'a.', 'Seguran'#231'a da Senha');
      IB_EditSenha.SetFocus;
      Exit;
    end;

    SalvarHash := GerarHashSenha(NovaSenha);
    dmDados.qrOperadores.FieldByName('SENHA').AsString := SalvarHash;
  end
  else
  begin
    // Edicao de operador existente: altera a senha apenas se o usuario preencheu o campo
    if NovaSenha <> '' then
    begin
      if Length(NovaSenha) < 4 then
      begin
        WebAlerta('A senha deve possuir no m'#237'nimo 4 caracteres para maior seguran'#231'a.', 'Seguran'#231'a da Senha');
        IB_EditSenha.SetFocus;
        Exit;
      end;

      if dmDados.qrOperadores.State <> dssEdit then
        dmDados.qrOperadores.Edit;

      SalvarHash := GerarHashSenha(NovaSenha);
      dmDados.qrOperadores.FieldByName('SENHA').AsString := SalvarHash;
    end;
  end;

  dmDados.qrOperadores.FieldByName('PERMISSAO').AsString := cboPermissao.Text;
  if chkAtivo.Checked then
    dmDados.qrOperadores.FieldByName('ATIVO').AsString := 'S'
  else
    dmDados.qrOperadores.FieldByName('ATIVO').AsString := 'N';

  if (dmDados.qrOperadores.State = dssInsert) and dmDados.qrOperadores.FieldByName('ID_OPERADOR').IsNull then
    dmDados.qrOperadores.FieldByName('ID_OPERADOR').AsInteger := dmDados.ObterProximoID('GEN_OPERADORES_ID');

  dmDados.qrOperadores.Post;
  dmDados.IB_Transaction1.CommitRetaining;
  IB_EditSenha.Text := '';

  dmDados.GravarLogSistema('OPERADORES', 'SALVAR_OPERADOR',
    'Operador gravado: ' + dmDados.qrOperadores.FieldByName('USUARIO').AsString +
    ' (Perfil: ' + dmDados.qrOperadores.FieldByName('PERMISSAO').AsString + ')');

  WebSucesso('Dados do operador gravados com sucesso!', 'Operador Salvo');
end;

procedure TFormConfiguracoes.btnCancelarOpClick(Sender: TObject);
begin
  if dmDados.qrOperadores.State in [dssInsert, dssEdit] then
    dmDados.qrOperadores.Cancel;
  SincronizarCamposOperador;
end;

procedure TFormConfiguracoes.btnExcluirOpClick(Sender: TObject);
var
  NomeOp: string;
begin
  if not dmDados.qrOperadores.Active or dmDados.qrOperadores.IsEmpty then
    Exit;

  NomeOp := dmDados.qrOperadores.FieldByName('NOME').AsString;
  if dmDados.qrOperadores.RecordCount <= 1 then
  begin
    WebAlerta('N'#227'o '#233' poss'#237'vel excluir o '#250'nico operador cadastrado no sistema.',
      'A'#231#227'o N'#227'o Permitida');
    Exit;
  end;

  if WebConfirmarExclusao('Excluir Operador?',
       'Deseja realmente excluir o operador "' + NomeOp + '"?',
       'Sim, Excluir', 'Cancelar') then
  begin
    dmDados.qrOperadores.Delete;
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.GravarLogSistema('OPERADORES', 'EXCLUIR_OPERADOR', 'Operador excluido: ' + NomeOp);
    SincronizarCamposOperador;
  end;
end;

procedure TFormConfiguracoes.grdOperadoresDblClick(Sender: TObject);
begin
  if not dmDados.qrOperadores.Active or dmDados.qrOperadores.IsEmpty then
    Exit;
  dmDados.qrOperadores.Edit;
  IB_EditNome.SetFocus;
end;

procedure TFormConfiguracoes.btnBrowseHinosClick(Sender: TObject);
var
  DirEscolhido: string;
begin
  DirEscolhido := edtCaminhoHinos.Text;
  if SelectDirectory('Selecione a Pasta dos Hinos PowerPoint', '', DirEscolhido) then
    edtCaminhoHinos.Text := DirEscolhido;
end;

procedure TFormConfiguracoes.btnBrowseDestaquesClick(Sender: TObject);
var
  DirEscolhido: string;
begin
  DirEscolhido := edtCaminhoDestaques.Text;
  if SelectDirectory('Selecione a Pasta dos Arquivos TXT de Destaques', '', DirEscolhido) then
    edtCaminhoDestaques.Text := DirEscolhido;
end;

procedure TFormConfiguracoes.btnSalvarConfigClick(Sender: TObject);
var
  PastaHinosAlterada, PastaDestaquesAlterada: Boolean;
  QtdImp, QtdAtu: Integer;
  Erro: string;
begin
  if Trim(edtCaminhoHinos.Text) = '' then
  begin
    WebAlerta('Por favor, informe a pasta dos Hinos.', 'Campo Obrigat'#243'rio');
    edtCaminhoHinos.SetFocus;
    Exit;
  end;

  if Trim(edtCaminhoDestaques.Text) = '' then
  begin
    WebAlerta('Por favor, informe a pasta de Destaques.', 'Campo Obrigat'#243'rio');
    edtCaminhoDestaques.SetFocus;
    Exit;
  end;

  PastaHinosAlterada := not SameText(Trim(edtCaminhoHinos.Text), Trim(udmDados.G_CaminhoHinos));
  PastaDestaquesAlterada := not SameText(Trim(edtCaminhoDestaques.Text), Trim(udmDados.G_CaminhoDestaques));

  udmDados.G_CaminhoHinos     := Trim(edtCaminhoHinos.Text);
  udmDados.G_CaminhoDestaques := Trim(edtCaminhoDestaques.Text);
  udmDados.G_BancoFB          := edtBancoDados.Text;
  if cboMonitorPadrao.ItemIndex >= 0 then
    udmDados.G_MonitorPadrao  := cboMonitorPadrao.ItemIndex;

  if Trim(edtTamFontePadrao.Text) <> '' then
    udmDados.G_TamFontDestaques := Trim(edtTamFontePadrao.Text);

  dmDados.SalvarConfiguracoes;
  WebSucesso('Configura'#231#245'es do sistema salvas com sucesso!', 'Configura'#231#245'es Salvas');

  if PastaHinosAlterada and DirectoryExists(udmDados.G_CaminhoHinos) then
  begin
    if WebConfirmar('Indexar Hinos da Nova Pasta?',
         'A pasta dos hinos foi alterada.' + #13#10 +
         'Deseja sincronizar e indexar agora os hinos da nova pasta?',
         'Sim, Indexar Agora', 'Depois') then
      btnSincronizarHinosClick(nil);
  end;

  if PastaDestaquesAlterada and DirectoryExists(udmDados.G_CaminhoDestaques) then
  begin
    if WebConfirmar('Importar Destaques da Nova Pasta?',
         'A pasta de destaques TXT foi alterada.' + #13#10 +
         'Deseja importar agora os arquivos .txt existentes na nova pasta para o banco?',
         'Sim, Importar TXTs', 'Depois') then
    begin
      if dmDados.ImportarDestaquesTXT(QtdImp, QtdAtu, Erro) then
        WebSucesso(Format('Foram importados %d novos destaques e %d atualizados.', [QtdImp, QtdAtu]),
          'Importa'#231#227'o de Destaques')
      else
        WebErro('Falha ao importar os arquivos TXT:' + #13#10 + Erro);
    end;
  end;
end;

procedure TFormConfiguracoes.btnSincronizarHinosClick(Sender: TObject);
var
  Qtd: Integer;
  Erro: string;
  Ok: Boolean;
begin
  Ok := dmDados.ReindexarHinos(Qtd, Erro);

  if Ok then
    WebSucesso(Format('Sincroniza'#231#227'o conclu'#237'da: %d hinos indexados a partir de:' + #13#10 + '%s',
                      [Qtd, udmDados.G_CaminhoHinos]),
               'Hinos Sincronizados')
  else
    WebErro('Falha ao sincronizar os hinos:' + #13#10 + Erro, 'Erro na Indexa'#231#227'o');
end;

procedure TFormConfiguracoes.btnAtualizarMensagensClick(Sender: TObject);
var
  AppDir, ScriptTabernaculo: string;
  Res: Integer;
  I: Integer;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  ScriptTabernaculo := AppDir + 'import_mensagens_tabernaculo.py';

  ExibirAguarde(True, 'Atualizando Mensagens e Cita'#231#245'es...',
    'Consultando base oficial do Tabern'#225'culo da F'#233' e gravando no banco...');
  try
    if FileExists(ScriptTabernaculo) then
    begin
      Res := WinExec(PChar('py "' + ScriptTabernaculo + '"'), SW_HIDE);
      if Res > 31 then
      begin
        for I := 1 to 70 do
        begin
          Sleep(50);
          if FormAguarde <> nil then
            FormAguarde.AvancarAnimacao;
        end;
      end;
    end;

    dmDados.qrDedicatorias.Close;
    dmDados.qrDedicatorias.Open;
  finally
    ExibirAguarde(False);
  end;

  WebSucesso('Mensagens de William M. Branham atualizadas com sucesso a partir de:' + #13#10 +
             'https://busca.tabernaculodafe.org.br' + #13#10#13#10 +
             Format('Total de mensagens e vers'#237'culos dispon'#237'veis: %d', [dmDados.qrDedicatorias.RecordCount]),
             'Mensagens Atualizadas');
end;

procedure TFormConfiguracoes.btnConfigVMixStudioClick(Sender: TObject);
begin
  ExecutarDialogoConfigAvancadaVMix;
end;

end.
