unit uFormConfiguracoes;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, FileCtrl, IB_Components, IB_Access, IB_Controls,
  IB_Grid, Mask, IB_EditButton, Grids, uWebButton, uWebLabel, uWebPanel,
  uWebGrid, uWebInput, uWebTabBar, uWebToggle, uWebIcons;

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
    procedure FormDestroy(Sender: TObject);
  private
    FCarregando: Boolean;
    FJaInicializado: Boolean;
    FBtnConfigVMixStudio: TWebButton;
    FlblGeminiKey: TWebLabel;
    FedtGeminiKey: TWebEdit;
    FlblHinosPres: TWebLabel;
    FChkHinoNativo: TWebToggle;
    FChkHinoPularCapa: TWebToggle;
    FChkHinoBotaoPpt: TWebToggle;
    FlblAtemTitulo: TWebLabel;
    FlblAtemIp: TWebLabel;
    FlblAtemPorta: TWebLabel;
    FlblAtemDsk: TWebLabel;
    FlblAtemStatus: TWebLabel;
    FedtAtemHost: TWebEdit;
    FedtAtemPort: TWebEdit;
    FcboAtemDsk: TWebComboBox;
    FChkAtemAutoConectar: TWebToggle;
    FBtnAtemTestar: TWebButton;
    FtsHorariosCulto: TTabSheet;
    FpnlCultoTopo: TWebPanel;
    FlblCultoTitulo: TWebLabel;
    FlblCultoSub: TWebLabel;
    FlblTolerancia: TWebLabel;
    FedtTolerancia: TWebEdit;
    FpbStatusCulto: TPaintBox;
    FpnlCultoGrade: TWebPanel;
    FpnlCultoColHdr: TWebPanel;
    FlblColDia: TWebLabel;
    FlblColCulto1: TWebLabel;
    FlblColIni1: TWebLabel;
    FlblColFim1: TWebLabel;
    FlblColTurno2: TWebLabel;
    FlblColCulto2: TWebLabel;
    FlblColIni2: TWebLabel;
    FlblColFim2: TWebLabel;
    FscbCultos: TScrollBox;
    FCultoRowPnl: array[1..7] of TWebPanel;
    FChkDiaAtivo: array[1..7] of TWebToggle;
    FEdtNome1: array[1..7] of TWebEdit;
    FEdtIni1: array[1..7] of TWebEdit;
    FlblAte1: array[1..7] of TWebLabel;
    FEdtFim1: array[1..7] of TWebEdit;
    FChkTurno2: array[1..7] of TWebToggle;
    FEdtNome2: array[1..7] of TWebEdit;
    FEdtIni2: array[1..7] of TWebEdit;
    FlblAte2: array[1..7] of TWebLabel;
    FEdtFim2: array[1..7] of TWebEdit;
    FpnlCultoFooter: TWebPanel;
    FbtnSalvarHorarios: TWebButton;
    FbtnReclassificarHist: TWebButton;
    FbtnAbrirHistoricoCultos: TWebButton;
    FbtnRestaurarPadraoCultos: TWebButton;
    FTimerStatusCulto: TTimer;
    procedure CarregarMonitores;
    procedure SincronizarCamposOperador;
    procedure DataSetAfterScroll(IB_Dataset: TIB_Dataset);
    function ContarOutrosAdminsAtivos(const AIgnorarID: Integer): Integer;
    procedure ConstruirAbaHorariosCulto;
    procedure AjustarLayoutHorariosCulto;
    procedure CarregarHorariosCultoNaUI;
    procedure AtualizarEstadoLinhaCulto(ADia: Integer);
    function SalvarHorariosCultoDaUI(ASilencioso: Boolean): Boolean;
    procedure FormResizeHandler(Sender: TObject);
    procedure tsHorariosCultoShow(Sender: TObject);
    procedure chkDiaCultoClick(Sender: TObject);
    procedure edtHoraCultoExit(Sender: TObject);
    procedure pbStatusCultoPaint(Sender: TObject);
    procedure tmrStatusCultoTimer(Sender: TObject);
    procedure btnSalvarHorariosClick(Sender: TObject);
    procedure btnReclassificarHistClick(Sender: TObject);
    procedure btnAbrirHistoricoCultosClick(Sender: TObject);
    procedure btnRestaurarPadraoCultosClick(Sender: TObject);
    procedure btnAtemTestarClick(Sender: TObject);
    procedure OnAtemConfigStatusChanged(Sender: TObject);
    procedure AtualizarStatusAtemConfig;
    procedure SalvarConfigAtemDaUI(AConectarAgora: Boolean);
  public
    { Public declarations }
    procedure AbrirAbaHorariosCulto;
  end;

var
  FormConfiguracoes: TFormConfiguracoes;

implementation

uses
  udmDados, uWebDialog, uFormAguarde, uCriptografia, uVMixDialogs, uAbas,
  uHistoricoCultoService, uFormHistoricoCulto, uProjectionManager, uHinoSlideEngine,
  uAtemSwitcher;

{$R *.dfm}

type
  TPythonWorkerThread = class(TThread)
  private
    FCmdLine: string;
    FWorkDir: string;
  public
    ExitCode: Cardinal;
    LaunchOK: Boolean;
    ErrorMsg: string;
    constructor Create(const ACmdLine, AWorkDir: string);
  protected
    procedure Execute; override;
  end;

constructor TPythonWorkerThread.Create(const ACmdLine, AWorkDir: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCmdLine := ACmdLine;
  FWorkDir := AWorkDir;
  ExitCode := Cardinal(-1);
  LaunchOK := False;
  ErrorMsg := '';
  Resume;
end;

procedure TPythonWorkerThread.Execute;
var
  SI: TStartupInfo;
  PI: TProcessInformation;
  Cmd: AnsiString;
begin
  ZeroMemory(@SI, SizeOf(SI));
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;
  ZeroMemory(@PI, SizeOf(PI));

  Cmd := AnsiString(FCmdLine);
  UniqueString(Cmd);
  if CreateProcessA(nil, PAnsiChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, PAnsiChar(AnsiString(FWorkDir)), SI, PI) then
  begin
    LaunchOK := True;
    while WaitForSingleObject(PI.hProcess, 80) = WAIT_TIMEOUT do
    begin
      if Terminated then
      begin
        TerminateProcess(PI.hProcess, 1);
        Break;
      end;
    end;
    if not GetExitCodeProcess(PI.hProcess, ExitCode) then
      ExitCode := Cardinal(-1);
    CloseHandle(PI.hProcess);
    CloseHandle(PI.hThread);
  end
  else
    ErrorMsg := SysErrorMessage(GetLastError);
end;

function OperadorEhAdmin: Boolean;
begin
  Result := Pos('ADMIN', UpperCase(Trim(udmDados.G_Permissao))) > 0;
end;

procedure TFormConfiguracoes.FormShow(Sender: TObject);
var
  EhAdmin: Boolean;
begin
  OnDestroy := FormDestroy;
  OnResize := FormResizeHandler;
  FCarregando := True;
  try
    ConstruirAbaHorariosCulto;

    EhAdmin := OperadorEhAdmin;

    // Controle de Acesso Baseado em Papel (RBAC) com ocultacao real no TWebTabBar
    tsOperadores.TabVisible := EhAdmin;
    tabBarConfig.SetTabHidden(tsOperadores, not EhAdmin);
    btnNovoOp.Enabled := EhAdmin;
    btnSalvarOp.Enabled := EhAdmin;
    btnCancelarOp.Enabled := EhAdmin;
    btnExcluirOp.Enabled := EhAdmin;
    btnSalvarConfig.Enabled := EhAdmin;
    edtBancoDados.ReadOnly := not EhAdmin;
    if FbtnSalvarHorarios <> nil then FbtnSalvarHorarios.Enabled := EhAdmin;
    if FbtnReclassificarHist <> nil then FbtnReclassificarHist.Enabled := EhAdmin;
    if FbtnRestaurarPadraoCultos <> nil then FbtnRestaurarPadraoCultos.Enabled := EhAdmin;

    if (not EhAdmin) and (pgcConfig.ActivePage = tsOperadores) then
      pgcConfig.ActivePage := tsCaminhos
    else if not FJaInicializado then
    begin
      if EhAdmin then
        pgcConfig.ActivePage := tsOperadores
      else
        pgcConfig.ActivePage := tsCaminhos;
    end;
    tabBarConfig.SyncTabs;

    if not FJaInicializado then
    begin
      if (dmDados <> nil) and dmDados.cnMestre.Connected and (not dmDados.qrOperadores.Active) then
      begin
        dmDados.qrOperadores.Open;
        if dmDados.qrOperadores.FindField('SENHA') <> nil then
          dmDados.qrOperadores.FieldByName('SENHA').Visible := False;
      end;

      grdOperadores.DataSource := dmDados.dsOperadores;

      IB_EditNome.DataSource := dmDados.dsOperadores;
      IB_EditNome.DataField := 'NOME';

      IB_EditUsuario.DataSource := dmDados.dsOperadores;
      IB_EditUsuario.DataField := 'USUARIO';

      // Senha desvinculada de binding direto para prevencao de vazamento e mascarada
      IB_EditSenha.DataSource := dmDados.dsOperadores;
      IB_EditSenha.DataField := 'SENHA';
      IB_EditSenha.PasswordChar := '*';
      IB_EditSenha.Text := '';

      dmDados.qrOperadores.AfterScroll := DataSetAfterScroll;

      edtCaminhoHinos.Text := udmDados.G_CaminhoHinos;
      edtCaminhoDestaques.Text := udmDados.G_CaminhoDestaques;
      edtBancoDados.Text := udmDados.G_BancoFB;
      edtTamFontePadrao.Text := udmDados.G_TamFontDestaques;

      CarregarMonitores;
      SincronizarCamposOperador;
      if (FBtnConfigVMixStudio = nil) and (pnlCaminhos <> nil) then
      begin
        FBtnConfigVMixStudio := TWebButton.Create(Self);
        FBtnConfigVMixStudio.Parent := pnlCaminhos;
        FBtnConfigVMixStudio.Left := 32;
        FBtnConfigVMixStudio.Top := 378;
        FBtnConfigVMixStudio.Width := 340;
        FBtnConfigVMixStudio.Height := 42;
        FBtnConfigVMixStudio.ButtonStyle := wbsDarkSlate;
        FBtnConfigVMixStudio.Caption := 'Config Studio vMix Pro (FFmpeg / Stream / Web PIN)';
        FBtnConfigVMixStudio.OnClick := btnConfigVMixStudioClick;

        FlblGeminiKey := TWebLabel.Create(Self);
        FlblGeminiKey.Parent := pnlCaminhos;
        FlblGeminiKey.Left := 824;
        FlblGeminiKey.Top := 95;
        FlblGeminiKey.Caption := 'Chave API Google Gemini (Pesquisa IA WMB - Criptografada):';
        FlblGeminiKey.Font.Name := 'Segoe UI';
        FlblGeminiKey.Font.Size := 9;
        FlblGeminiKey.Font.Style := [fsBold];

        FedtGeminiKey := TWebEdit.Create(Self);
        FedtGeminiKey.Parent := pnlCaminhos;
        FedtGeminiKey.SetBounds(824, 115, 350, 24);
        FedtGeminiKey.PasswordChar := '*';

        FlblHinosPres := TWebLabel.Create(Self);
        FlblHinosPres.Parent := pnlCaminhos;
        FlblHinosPres.Left := 824;
        FlblHinosPres.Top := 165;
        FlblHinosPres.Caption := 'Apresentacao de Hinos (Motor Nativo & PowerPoint):';
        FlblHinosPres.Font.Name := 'Segoe UI';
        FlblHinosPres.Font.Size := 9;
        FlblHinosPres.Font.Style := [fsBold];

        FChkHinoNativo := TWebToggle.Create(Self);
        FChkHinoNativo.Parent := pnlCaminhos;
        FChkHinoNativo.SetBounds(824, 190, 350, 24);
        FChkHinoNativo.Caption := 'Usar Apresentador Nativo de Hinos (60fps GPU)';

        FChkHinoPularCapa := TWebToggle.Create(Self);
        FChkHinoPularCapa.Parent := pnlCaminhos;
        FChkHinoPularCapa.SetBounds(824, 222, 350, 24);
        FChkHinoPularCapa.Caption := 'Pular Capa (Iniciar no 2o Slide ao Abrir Hino)';

        FChkHinoBotaoPpt := TWebToggle.Create(Self);
        FChkHinoBotaoPpt.Parent := pnlCaminhos;
        FChkHinoBotaoPpt.SetBounds(824, 254, 350, 24);
        FChkHinoBotaoPpt.Caption := 'Exibir Botao para Abrir no PowerPoint Externo';

        FlblAtemTitulo := TWebLabel.Create(Self);
        FlblAtemTitulo.Parent := pnlCaminhos;
        FlblAtemTitulo.Left := 824;
        FlblAtemTitulo.Top := 292;
        FlblAtemTitulo.Caption := 'ATEM Switcher (Downstream Key via UDP):';
        FlblAtemTitulo.Font.Name := 'Segoe UI';
        FlblAtemTitulo.Font.Size := 9;
        FlblAtemTitulo.Font.Style := [fsBold];

        FlblAtemIp := TWebLabel.Create(Self);
        FlblAtemIp.Parent := pnlCaminhos;
        FlblAtemIp.Left := 824;
        FlblAtemIp.Top := 314;
        FlblAtemIp.Caption := 'IP do ATEM:';
        FlblAtemIp.Font.Name := 'Segoe UI';
        FlblAtemIp.Font.Size := 8;
        FlblAtemIp.Font.Style := [fsBold];

        FedtAtemHost := TWebEdit.Create(Self);
        FedtAtemHost.Parent := pnlCaminhos;
        FedtAtemHost.SetBounds(824, 332, 176, 22);
        FedtAtemHost.Placeholder := 'Ex: 192.168.1.240';

        FlblAtemPorta := TWebLabel.Create(Self);
        FlblAtemPorta.Parent := pnlCaminhos;
        FlblAtemPorta.Left := 1010;
        FlblAtemPorta.Top := 314;
        FlblAtemPorta.Caption := 'Porta UDP:';
        FlblAtemPorta.Font.Name := 'Segoe UI';
        FlblAtemPorta.Font.Size := 8;
        FlblAtemPorta.Font.Style := [fsBold];

        FedtAtemPort := TWebEdit.Create(Self);
        FedtAtemPort.Parent := pnlCaminhos;
        FedtAtemPort.SetBounds(1010, 332, 68, 22);
        FedtAtemPort.ShowClearButton := False;
        FedtAtemPort.EditKind := wekNumber;

        FlblAtemDsk := TWebLabel.Create(Self);
        FlblAtemDsk.Parent := pnlCaminhos;
        FlblAtemDsk.Left := 1088;
        FlblAtemDsk.Top := 314;
        FlblAtemDsk.Caption := 'DSK Alvo:';
        FlblAtemDsk.Font.Name := 'Segoe UI';
        FlblAtemDsk.Font.Size := 8;
        FlblAtemDsk.Font.Style := [fsBold];

        FcboAtemDsk := TWebComboBox.Create(Self);
        FcboAtemDsk.Parent := pnlCaminhos;
        FcboAtemDsk.SetBounds(1088, 332, 86, 24);
        FcboAtemDsk.Items.Add('DSK 1');
        FcboAtemDsk.Items.Add('DSK 2');

        FChkAtemAutoConectar := TWebToggle.Create(Self);
        FChkAtemAutoConectar.Parent := pnlCaminhos;
        FChkAtemAutoConectar.SetBounds(824, 366, 350, 24);
        FChkAtemAutoConectar.Caption := 'Conectar automaticamente ao ATEM';

        FBtnAtemTestar := TWebButton.Create(Self);
        FBtnAtemTestar.Parent := pnlCaminhos;
        FBtnAtemTestar.SetBounds(824, 398, 164, 34);
        FBtnAtemTestar.ButtonStyle := wbsPrimary;
        FBtnAtemTestar.Caption := 'Conectar / Testar';
        FBtnAtemTestar.OnClick := btnAtemTestarClick;

        FlblAtemStatus := TWebLabel.Create(Self);
        FlblAtemStatus.Parent := pnlCaminhos;
        FlblAtemStatus.AutoSize := False;
        FlblAtemStatus.SetBounds(998, 406, 176, 20);
        FlblAtemStatus.LabelStyle := wlsCustom;
        FlblAtemStatus.Font.Name := 'Segoe UI';
        FlblAtemStatus.Font.Size := 9;
        FlblAtemStatus.Font.Style := [fsBold];
        FlblAtemStatus.ShowHint := True;

        AtemSwitcher.AdicionarListener(OnAtemConfigStatusChanged);
      end;
      FJaInicializado := True;
    end;
    if FBtnConfigVMixStudio <> nil then
      FBtnConfigVMixStudio.Enabled := EhAdmin;
    if FedtAtemHost <> nil then FedtAtemHost.ReadOnly := not EhAdmin;
    if FedtAtemPort <> nil then FedtAtemPort.ReadOnly := not EhAdmin;
    if FcboAtemDsk <> nil then FcboAtemDsk.Enabled := EhAdmin;
    if FChkAtemAutoConectar <> nil then FChkAtemAutoConectar.Enabled := EhAdmin;
    if FBtnAtemTestar <> nil then FBtnAtemTestar.Enabled := EhAdmin;
    if FedtGeminiKey <> nil then
      FedtGeminiKey.Text := udmDados.G_GeminiApiKey;
    with LerConfigApresentacaoHinos do
    begin
      if FChkHinoNativo <> nil then FChkHinoNativo.Checked := UsarApresentadorNativo;
      if FChkHinoPularCapa <> nil then FChkHinoPularCapa.Checked := PularParaSegundoSlideAoAbrir;
      if FChkHinoBotaoPpt <> nil then FChkHinoBotaoPpt.Checked := PermitirBotaoPPTExterno;
    end;
    with AtemSwitcher.ObterConfig do
    begin
      if FedtAtemHost <> nil then FedtAtemHost.Text := Host;
      if FedtAtemPort <> nil then FedtAtemPort.Text := IntToStr(Port);
      if FcboAtemDsk <> nil then
      begin
        if DskIndex = 1 then FcboAtemDsk.ItemIndex := 1 else FcboAtemDsk.ItemIndex := 0;
      end;
      if FChkAtemAutoConectar <> nil then FChkAtemAutoConectar.Checked := AutoConectar;
    end;
    AtualizarStatusAtemConfig;
    CarregarHorariosCultoNaUI;
    AjustarLayoutHorariosCulto;
    if FTimerStatusCulto <> nil then
      FTimerStatusCulto.Enabled := True;
  finally
    FCarregando := False;
  end;
end;

procedure TFormConfiguracoes.FormDestroy(Sender: TObject);
begin
  if AtemSwitcherAtivo then
    AtemSwitcher.RemoverListener(OnAtemConfigStatusChanged);
  if FTimerStatusCulto <> nil then
    FTimerStatusCulto.Enabled := False;
  if (dmDados <> nil) and (dmDados.qrOperadores <> nil) then
    dmDados.qrOperadores.AfterScroll := nil;
end;

function TFormConfiguracoes.ContarOutrosAdminsAtivos(const AIgnorarID: Integer): Integer;
var
  qrCnt: TIB_Query;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
    Exit;
  qrCnt := TIB_Query.Create(nil);
  try
    qrCnt.IB_Connection := dmDados.cnMestre;
    qrCnt.IB_Transaction := dmDados.IB_Transaction1;
    qrCnt.SQL.Text := 'SELECT COUNT(*) AS QTD FROM OPERADORES ' + 'WHERE UPPER(PERMISSAO) = ''ADMIN'' AND ATIVO = ''S'' AND ID_OPERADOR <> :P_ID';
    qrCnt.ParamByName('P_ID').AsInteger := AIgnorarID;
    qrCnt.Open;
    if not qrCnt.IsEmpty then
      Result := qrCnt.FieldByName('QTD').AsInteger;
    qrCnt.Close;
  finally
    qrCnt.Free;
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

    Descricao := Format('Monitor %d: %d x %d  %s', [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height, PrimarioStr]);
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

  Perm := UpperCase(Trim(dmDados.qrOperadores.FieldByName('PERMISSAO').AsString));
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
  IDAtual: Integer;
  SeraAdminAtivo: Boolean;
begin
  if UpperCase(Trim(udmDados.G_Permissao)) <> 'ADMIN' then
  begin
    WebAlerta('Apenas administradores podem gerenciar operadores.', 'Acesso Negado');
    Exit;
  end;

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
  if not (dmDados.qrOperadores.State in [dssInsert, dssEdit]) then
    dmDados.qrOperadores.Edit;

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

      SalvarHash := GerarHashSenha(NovaSenha);
      dmDados.qrOperadores.FieldByName('SENHA').AsString := SalvarHash;
    end;
  end;

  IDAtual := dmDados.qrOperadores.FieldByName('ID_OPERADOR').AsInteger;
  SeraAdminAtivo := (UpperCase(Trim(cboPermissao.Text)) = 'ADMIN') and chkAtivo.Checked;
  if (dmDados.qrOperadores.State = dssEdit) and (not SeraAdminAtivo) and (ContarOutrosAdminsAtivos(IDAtual) = 0) then
  begin
    WebAlerta('N'#227'o '#233' poss'#237'vel rebaixar ou desativar o '#250'nico administrador ativo do sistema.', 'A'#231#227'o N'#227'o Permitida');
    Exit;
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

  dmDados.GravarLogSistema('OPERADORES', 'SALVAR_OPERADOR', 'Operador gravado: ' + dmDados.qrOperadores.FieldByName('USUARIO').AsString + ' (Perfil: ' + dmDados.qrOperadores.FieldByName('PERMISSAO').AsString + ')');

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
  NomeOp, UserOp: string;
  IDAtual: Integer;
begin
  if UpperCase(Trim(udmDados.G_Permissao)) <> 'ADMIN' then
  begin
    WebAlerta('Apenas administradores podem excluir operadores.', 'Acesso Negado');
    Exit;
  end;

  if not dmDados.qrOperadores.Active or dmDados.qrOperadores.IsEmpty then
    Exit;

  IDAtual := dmDados.qrOperadores.FieldByName('ID_OPERADOR').AsInteger;
  NomeOp := dmDados.qrOperadores.FieldByName('NOME').AsString;
  UserOp := dmDados.qrOperadores.FieldByName('USUARIO').AsString;

  if SameText(Trim(UserOp), Trim(udmDados.G_UsuarioLogado)) then
  begin
    WebAlerta('N'#227'o '#233' poss'#237'vel excluir o pr'#243'prio operador conectado na sess'#227'o atual.', 'A'#231#227'o N'#227'o Permitida');
    Exit;
  end;

  if dmDados.qrOperadores.RecordCount <= 1 then
  begin
    WebAlerta('N'#227'o '#233' poss'#237'vel excluir o '#250'nico operador cadastrado no sistema.', 'A'#231#227'o N'#227'o Permitida');
    Exit;
  end;

  if (UpperCase(Trim(dmDados.qrOperadores.FieldByName('PERMISSAO').AsString)) = 'ADMIN') and (ContarOutrosAdminsAtivos(IDAtual) = 0) then
  begin
    WebAlerta('N'#227'o '#233' poss'#237'vel excluir o '#250'nico administrador ativo do sistema.', 'A'#231#227'o N'#227'o Permitida');
    Exit;
  end;

  if WebConfirmarExclusao('Excluir Operador?', 'Deseja realmente excluir o operador "' + NomeOp + '"?', 'Sim, Excluir', 'Cancelar') then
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
  PastaHinosAlterada, PastaDestaquesAlterada, BancoAlterado: Boolean;
  QtdImp, QtdAtu, TamFonte: Integer;
  Erro, NovoBanco, BancoAnterior: string;
  EhServidorLocal: Boolean;
  CfgHinos: THinoConfigGeral;
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;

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

  if Trim(edtTamFontePadrao.Text) <> '' then
  begin
    TamFonte := StrToIntDef(Trim(edtTamFontePadrao.Text), -1);
    if (TamFonte < 6) or (TamFonte > 72) then
    begin
      WebAlerta('Informe um tamanho de fonte v'#225'lido entre 6 e 72 para os Destaques.', 'Valor Inv'#225'lido');
      edtTamFontePadrao.SetFocus;
      Exit;
    end;
    udmDados.G_TamFontDestaques := IntToStr(TamFonte);
  end;

  PastaHinosAlterada := not SameText(Trim(edtCaminhoHinos.Text), Trim(udmDados.G_CaminhoHinos));
  PastaDestaquesAlterada := not SameText(Trim(edtCaminhoDestaques.Text), Trim(udmDados.G_CaminhoDestaques));
  NovoBanco := Trim(edtBancoDados.Text);
  BancoAlterado := (UpperCase(Trim(udmDados.G_Permissao)) = 'ADMIN') and (NovoBanco <> '') and (not SameText(NovoBanco, Trim(udmDados.G_BancoFB)));

  if BancoAlterado then
  begin
    EhServidorLocal := SameText(Trim(udmDados.G_ServidorFB), '127.0.0.1') or SameText(Trim(udmDados.G_ServidorFB), 'localhost') or (Trim(udmDados.G_ServidorFB) = '');
    if EhServidorLocal and (not FileExists(NovoBanco)) then
    begin
      WebErro('O arquivo de banco Firebird informado n'#227'o foi encontrado localmente:' + #13#10 + NovoBanco, 'Banco N'#227'o Encontrado');
      edtBancoDados.SetFocus;
      Exit;
    end;

    if not WebConfirmar('Alterar Banco de Dados?', 'O sistema tentar'#225' reconectar imediatamente ao novo caminho de banco informado:' + #13#10 + NovoBanco + #13#10#13#10 + 'Deseja continuar?', 'Sim, Reconectar', 'Cancelar') then
      Exit;

    BancoAnterior := udmDados.G_BancoFB;
    udmDados.G_BancoFB := NovoBanco;
    if not dmDados.ConectarBanco then
    begin
      Erro := udmDados.G_UltimoErroConexao;
      udmDados.G_BancoFB := BancoAnterior;
      dmDados.ConectarBanco;
      dmDados.AbrirDatasetsOperacionais;
      edtBancoDados.Text := BancoAnterior;
      WebErro('Falha ao conectar no novo banco informado. A conex'#227'o anterior foi restaurada.' + #13#10#13#10 + Erro, 'Erro de Conex'#227'o Firebird');
      Exit;
    end;
    dmDados.AbrirDatasetsOperacionais;
  end;

  udmDados.G_CaminhoHinos := Trim(edtCaminhoHinos.Text);
  udmDados.G_CaminhoDestaques := Trim(edtCaminhoDestaques.Text);
  if cboMonitorPadrao.ItemIndex >= 0 then
  begin
    udmDados.G_MonitorPadrao := cboMonitorPadrao.ItemIndex;
    if ProjectionManagerAtivo then
      ProjectionManager.DefinirMonitorProgram(udmDados.G_MonitorPadrao, True);
  end;

  if FedtGeminiKey <> nil then
    udmDados.G_GeminiApiKey := Trim(FedtGeminiKey.Text);

  CfgHinos := LerConfigApresentacaoHinos;
  if FChkHinoNativo <> nil then
    CfgHinos.UsarApresentadorNativo := FChkHinoNativo.Checked;
  if FChkHinoPularCapa <> nil then
    CfgHinos.PularParaSegundoSlideAoAbrir := FChkHinoPularCapa.Checked;
  if FChkHinoBotaoPpt <> nil then
    CfgHinos.PermitirBotaoPPTExterno := FChkHinoBotaoPpt.Checked;
  SalvarConfigApresentacaoHinos(CfgHinos);

  SalvarConfigAtemDaUI(False);

  dmDados.SalvarConfiguracoes;
  WebSucesso('Configura'#231#245'es do sistema salvas com sucesso!', 'Configura'#231#245'es Salvas');

  if PastaHinosAlterada and DirectoryExists(udmDados.G_CaminhoHinos) then
  begin
    if WebConfirmar('Indexar Hinos da Nova Pasta?', 'A pasta dos hinos foi alterada.' + #13#10 + 'Deseja sincronizar e indexar agora os hinos da nova pasta?', 'Sim, Indexar Agora', 'Depois') then
      btnSincronizarHinosClick(nil);
  end;

  if PastaDestaquesAlterada and DirectoryExists(udmDados.G_CaminhoDestaques) then
  begin
    if WebConfirmar('Importar Destaques da Nova Pasta?', 'A pasta de destaques TXT foi alterada.' + #13#10 + 'Deseja importar agora os arquivos .txt existentes na nova pasta para o banco?', 'Sim, Importar TXTs', 'Depois') then
    begin
      if dmDados.ImportarDestaquesTXT(QtdImp, QtdAtu, Erro) then
        WebSucesso(Format('Foram importados %d novos destaques e %d atualizados.', [QtdImp, QtdAtu]), 'Importa'#231#227'o de Destaques')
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
    WebSucesso(Format('Sincroniza'#231#227'o conclu'#237'da: %d hinos indexados a partir de:' + #13#10 + '%s', [Qtd, udmDados.G_CaminhoHinos]), 'Hinos Sincronizados')
  else
    WebErro('Falha ao sincronizar os hinos:' + #13#10 + Erro, 'Erro na Indexa'#231#227'o');
end;

procedure TFormConfiguracoes.btnAtualizarMensagensClick(Sender: TObject);
var
  AppDir, ScriptTabernaculo, Cmd: string;
  Worker: TPythonWorkerThread;
  ExitCod: Cardinal;
  LaunchOk: Boolean;
  ErrMsg: string;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  ScriptTabernaculo := AppDir + 'import_mensagens_tabernaculo.py';

  if not FileExists(ScriptTabernaculo) then
  begin
    WebErro('Script de importa'#231#227'o n'#227'o encontrado:' + #13#10 + ScriptTabernaculo, 'Script N'#227'o Encontrado');
    Exit;
  end;

  btnAtualizarMensagens.Enabled := False;
  ExibirAguarde(True, 'Atualizando Mensagens e Cita'#231#245'es...', 'Consultando base oficial do Tabern'#225'culo da F'#233' e gravando no banco...');
  try
    Cmd := 'py "' + ScriptTabernaculo + '"';
    Worker := TPythonWorkerThread.Create(Cmd, AppDir);
    try
      while not Worker.Terminated do
      begin
        if WaitForSingleObject(Worker.Handle, 40) = WAIT_OBJECT_0 then
          Break;
        if Application.Terminated or (csDestroying in ComponentState) then
        begin
          Worker.Terminate;
          Break;
        end;
        if FormAguarde <> nil then
          FormAguarde.AvancarAnimacao;
        Application.ProcessMessages;
      end;
      LaunchOk := Worker.LaunchOK;
      ExitCod := Worker.ExitCode;
      ErrMsg := Worker.ErrorMsg;
    finally
      Worker.Free;
    end;

    if not LaunchOk then
    begin
      Cmd := 'python "' + ScriptTabernaculo + '"';
      Worker := TPythonWorkerThread.Create(Cmd, AppDir);
      try
        while not Worker.Terminated do
        begin
          if WaitForSingleObject(Worker.Handle, 40) = WAIT_OBJECT_0 then
            Break;
          if FormAguarde <> nil then
            FormAguarde.AvancarAnimacao;
          Application.ProcessMessages;
        end;
        LaunchOk := Worker.LaunchOK;
        ExitCod := Worker.ExitCode;
        ErrMsg := Worker.ErrorMsg;
      finally
        Worker.Free;
      end;
    end;

    if dmDados.cnMestre.Connected then
    begin
      dmDados.qrDedicatorias.Close;
      dmDados.qrDedicatorias.Open;
    end;
  finally
    ExibirAguarde(False);
    btnAtualizarMensagens.Enabled := True;
  end;

  if not LaunchOk then
    WebErro('N'#227'o foi poss'#237'vel iniciar o interpretador Python (py/python).' + #13#10 + ErrMsg, 'Erro ao Executar Importa'#231#227'o')
  else if ExitCod <> 0 then
    WebErro(Format('O script de atualiza'#231#227'o encerrou com c'#243'digo de erro %d.', [ExitCod]), 'Falha na Importa'#231#227'o')
  else
    WebSucesso('Mensagens de William M. Branham atualizadas com sucesso a partir de:' + #13#10 + 'https://busca.tabernaculodafe.org.br' + #13#10#13#10 + Format('Total de mensagens e vers'#237'culos dispon'#237'veis: %d', [dmDados.qrDedicatorias.RecordCount]), 'Mensagens Atualizadas');
end;

procedure TFormConfiguracoes.btnConfigVMixStudioClick(Sender: TObject);
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;
  ExecutarDialogoConfigAvancadaVMix;
end;

procedure TFormConfiguracoes.AbrirAbaHorariosCulto;
begin
  ConstruirAbaHorariosCulto;
  if FtsHorariosCulto <> nil then
  begin
    FtsHorariosCulto.TabVisible := True;
    tabBarConfig.SyncTabs;
    tabBarConfig.ActivateTab(FtsHorariosCulto.PageIndex);
    pgcConfig.ActivePage := FtsHorariosCulto;
  end;
  CarregarHorariosCultoNaUI;
  AjustarLayoutHorariosCulto;
end;

procedure TFormConfiguracoes.ConstruirAbaHorariosCulto;
var
  D: Integer;

  function CriarColHdrLabel(const ACap: string): TWebLabel;
  begin
    Result := TWebLabel.Create(Self);
    Result.Parent := FpnlCultoColHdr;
    Result.Top := 7;
    Result.Font.Name := 'Segoe UI';
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.Font.Color := RGB(51, 65, 85);
    Result.Caption := ACap;
  end;

  function CriarHoraEdit(ATag: Integer): TWebEdit;
  begin
    Result := TWebEdit.Create(Self);
    Result.Top := 8;
    Result.Width := 58;
    Result.Height := 28;
    Result.ShowClearButton := False;
    Result.EditKind := wekText;
    Result.MaxLength := 5;
    Result.Tag := ATag;
    Result.OnExit := edtHoraCultoExit;
  end;
begin
  if FtsHorariosCulto <> nil then
    Exit;

  FtsHorariosCulto := TTabSheet.Create(Self);
  FtsHorariosCulto.PageControl := pgcConfig;
  FtsHorariosCulto.Caption := '  Hor'#225'rios dos Cultos  ';
  FtsHorariosCulto.OnShow := tsHorariosCultoShow;

  FpnlCultoTopo := TWebPanel.Create(Self);
  FpnlCultoTopo.Parent := FtsHorariosCulto;
  FpnlCultoTopo.Align := alTop;
  FpnlCultoTopo.Height := 72;
  FpnlCultoTopo.PanelRole := wprSurface;
  FpnlCultoTopo.Color := RGB(248, 250, 252);

  FlblCultoTitulo := TWebLabel.Create(Self);
  FlblCultoTitulo.Parent := FpnlCultoTopo;
  FlblCultoTitulo.Left := 18;
  FlblCultoTitulo.Top := 12;
  FlblCultoTitulo.Font.Name := 'Segoe UI';
  FlblCultoTitulo.Font.Size := 11;
  FlblCultoTitulo.Font.Style := [fsBold];
  FlblCultoTitulo.Font.Color := RGB(15, 23, 42);
  FlblCultoTitulo.Caption := 'Agenda Semanal dos Cultos';

  FlblCultoSub := TWebLabel.Create(Self);
  FlblCultoSub.Parent := FpnlCultoTopo;
  FlblCultoSub.Left := 18;
  FlblCultoSub.Top := 36;
  FlblCultoSub.Font.Name := 'Segoe UI';
  FlblCultoSub.Font.Size := 8;
  FlblCultoSub.Font.Color := RGB(71, 85, 105);
  FlblCultoSub.AutoSize := False;
  FlblCultoSub.Height := 18;
  FlblCultoSub.Caption := 'Configure os dias ativos e hor'#225'rios dos cultos para classificar automaticamente o Hist'#243'rico.';

  FlblTolerancia := TWebLabel.Create(Self);
  FlblTolerancia.Parent := FpnlCultoTopo;
  FlblTolerancia.Top := 24;
  FlblTolerancia.Font.Name := 'Segoe UI';
  FlblTolerancia.Font.Size := 8;
  FlblTolerancia.Font.Style := [fsBold];
  FlblTolerancia.Font.Color := RGB(51, 65, 85);
  FlblTolerancia.Caption := 'Toler'#226'ncia (min):';

  FedtTolerancia := TWebEdit.Create(Self);
  FedtTolerancia.Parent := FpnlCultoTopo;
  FedtTolerancia.Top := 19;
  FedtTolerancia.Width := 56;
  FedtTolerancia.Height := 28;
  FedtTolerancia.EditKind := wekNumber;
  FedtTolerancia.ShowClearButton := False;
  FedtTolerancia.MaxLength := 3;
  FedtTolerancia.Text := '15';
  FedtTolerancia.Hint := 'Margem em minutos antes do in'#237'cio e depois do fim do culto (ex: 15 min).';
  FedtTolerancia.ShowHint := True;

  FpbStatusCulto := TPaintBox.Create(Self);
  FpbStatusCulto.Parent := FpnlCultoTopo;
  FpbStatusCulto.Top := 11;
  FpbStatusCulto.Width := 340;
  FpbStatusCulto.Height := 50;
  FpbStatusCulto.OnPaint := pbStatusCultoPaint;

  FpnlCultoFooter := TWebPanel.Create(Self);
  FpnlCultoFooter.Parent := FtsHorariosCulto;
  FpnlCultoFooter.Align := alBottom;
  FpnlCultoFooter.Height := 58;
  FpnlCultoFooter.PanelRole := wprSurface;
  FpnlCultoFooter.Color := RGB(255, 255, 255);

  FbtnSalvarHorarios := TWebButton.Create(Self);
  FbtnSalvarHorarios.Parent := FpnlCultoFooter;
  FbtnSalvarHorarios.Left := 16;
  FbtnSalvarHorarios.Top := 10;
  FbtnSalvarHorarios.Width := 184;
  FbtnSalvarHorarios.Height := 38;
  FbtnSalvarHorarios.ButtonStyle := wbsPrimary;
  FbtnSalvarHorarios.IconKind := wikCheckSave;
  FbtnSalvarHorarios.IconStyle := wisDuotone;
  FbtnSalvarHorarios.Caption := 'Salvar Hor'#225'rios';
  FbtnSalvarHorarios.OnClick := btnSalvarHorariosClick;

  FbtnReclassificarHist := TWebButton.Create(Self);
  FbtnReclassificarHist.Parent := FpnlCultoFooter;
  FbtnReclassificarHist.Left := 210;
  FbtnReclassificarHist.Top := 10;
  FbtnReclassificarHist.Width := 204;
  FbtnReclassificarHist.Height := 38;
  FbtnReclassificarHist.ButtonStyle := wbsAmber;
  FbtnReclassificarHist.IconKind := wikRefresh;
  FbtnReclassificarHist.IconStyle := wisDuotone;
  FbtnReclassificarHist.Caption := 'Reclassificar Hist'#243'rico';
  FbtnReclassificarHist.Hint := 'Reavalia todos os registros j'#225' salvos com base nesta agenda.';
  FbtnReclassificarHist.ShowHint := True;
  FbtnReclassificarHist.OnClick := btnReclassificarHistClick;

  FbtnAbrirHistoricoCultos := TWebButton.Create(Self);
  FbtnAbrirHistoricoCultos.Parent := FpnlCultoFooter;
  FbtnAbrirHistoricoCultos.Left := 424;
  FbtnAbrirHistoricoCultos.Top := 10;
  FbtnAbrirHistoricoCultos.Width := 214;
  FbtnAbrirHistoricoCultos.Height := 38;
  FbtnAbrirHistoricoCultos.ButtonStyle := wbsDarkSlate;
  FbtnAbrirHistoricoCultos.IconKind := wikCalendar;
  FbtnAbrirHistoricoCultos.IconStyle := wisDuotone;
  FbtnAbrirHistoricoCultos.Caption := 'Abrir Hist'#243'rico de Cultos';
  FbtnAbrirHistoricoCultos.OnClick := btnAbrirHistoricoCultosClick;

  FbtnRestaurarPadraoCultos := TWebButton.Create(Self);
  FbtnRestaurarPadraoCultos.Parent := FpnlCultoFooter;
  FbtnRestaurarPadraoCultos.Top := 10;
  FbtnRestaurarPadraoCultos.Width := 230;
  FbtnRestaurarPadraoCultos.Height := 38;
  FbtnRestaurarPadraoCultos.ButtonStyle := wbsSecondary;
  FbtnRestaurarPadraoCultos.Caption := 'Padr'#227'o (Dom, Qua e Sex)';
  FbtnRestaurarPadraoCultos.OnClick := btnRestaurarPadraoCultosClick;

  FpnlCultoGrade := TWebPanel.Create(Self);
  FpnlCultoGrade.Parent := FtsHorariosCulto;
  FpnlCultoGrade.Align := alClient;
  FpnlCultoGrade.PanelRole := wprPlain;
  FpnlCultoGrade.Color := RGB(241, 245, 249);

  FpnlCultoColHdr := TWebPanel.Create(Self);
  FpnlCultoColHdr.Parent := FpnlCultoGrade;
  FpnlCultoColHdr.Align := alTop;
  FpnlCultoColHdr.Height := 28;
  FpnlCultoColHdr.PanelRole := wprPlain;
  FpnlCultoColHdr.Color := RGB(226, 232, 240);

  FlblColDia := CriarColHdrLabel('DIA ATIVO');
  FlblColCulto1 := CriarColHdrLabel('1'#186' CULTO (NOME)');
  FlblColIni1 := CriarColHdrLabel('IN'#205'CIO');
  FlblColFim1 := CriarColHdrLabel('FIM');
  FlblColTurno2 := CriarColHdrLabel('2'#186' TURNO');
  FlblColCulto2 := CriarColHdrLabel('2'#186' HOR'#193'RIO (OPCIONAL)');
  FlblColIni2 := CriarColHdrLabel('IN'#205'CIO 2');
  FlblColFim2 := CriarColHdrLabel('FIM 2');

  FscbCultos := TScrollBox.Create(Self);
  FscbCultos.Parent := FpnlCultoGrade;
  FscbCultos.Align := alClient;
  FscbCultos.BorderStyle := bsNone;
  FscbCultos.Color := RGB(241, 245, 249);

  for D := 1 to 7 do
  begin
    FCultoRowPnl[D] := TWebPanel.Create(Self);
    FCultoRowPnl[D].Parent := FscbCultos;
    FCultoRowPnl[D].Left := 10;
    FCultoRowPnl[D].Top := 6 + (D - 1) * 46;
    FCultoRowPnl[D].Height := 41;
    FCultoRowPnl[D].PanelRole := wprKpiCard;
    FCultoRowPnl[D].CornerRadius := 8;
    FCultoRowPnl[D].AccentColor := RGB(203, 213, 225);

    FChkDiaAtivo[D] := TWebToggle.Create(Self);
    FChkDiaAtivo[D].Parent := FCultoRowPnl[D];
    FChkDiaAtivo[D].Left := 12;
    FChkDiaAtivo[D].Top := 9;
    FChkDiaAtivo[D].Width := 112;
    FChkDiaAtivo[D].Height := 24;
    FChkDiaAtivo[D].Font.Name := 'Segoe UI';
    FChkDiaAtivo[D].Font.Size := 9;
    FChkDiaAtivo[D].Font.Style := [fsBold];
    if D = 1 then FChkDiaAtivo[D].Caption := 'Domingo'
    else if D = 2 then FChkDiaAtivo[D].Caption := 'Segunda'
    else if D = 3 then FChkDiaAtivo[D].Caption := 'Ter'#231'a'
    else if D = 4 then FChkDiaAtivo[D].Caption := 'Quarta'
    else if D = 5 then FChkDiaAtivo[D].Caption := 'Quinta'
    else if D = 6 then FChkDiaAtivo[D].Caption := 'Sexta'
    else FChkDiaAtivo[D].Caption := 'S'#225'bado';
    FChkDiaAtivo[D].Tag := D;
    FChkDiaAtivo[D].OnClick := chkDiaCultoClick;

    FEdtNome1[D] := TWebEdit.Create(Self);
    FEdtNome1[D].Parent := FCultoRowPnl[D];
    FEdtNome1[D].Top := 7;
    FEdtNome1[D].Height := 27;
    FEdtNome1[D].ShowClearButton := False;
    FEdtNome1[D].EditKind := wekText;
    FEdtNome1[D].MaxLength := 60;
    FEdtNome1[D].Placeholder := 'Ex: Culto da Noite';

    FEdtIni1[D] := CriarHoraEdit(D * 10 + 1);
    FEdtIni1[D].Parent := FCultoRowPnl[D];
    FEdtIni1[D].Top := 7;
    FEdtIni1[D].Height := 27;

    FlblAte1[D] := TWebLabel.Create(Self);
    FlblAte1[D].Parent := FCultoRowPnl[D];
    FlblAte1[D].Top := 12;
    FlblAte1[D].Font.Name := 'Segoe UI';
    FlblAte1[D].Font.Size := 8;
    FlblAte1[D].Font.Color := RGB(100, 116, 139);
    FlblAte1[D].Caption := #224's';

    FEdtFim1[D] := CriarHoraEdit(D * 10 + 2);
    FEdtFim1[D].Parent := FCultoRowPnl[D];
    FEdtFim1[D].Top := 7;
    FEdtFim1[D].Height := 27;

    FChkTurno2[D] := TWebToggle.Create(Self);
    FChkTurno2[D].Parent := FCultoRowPnl[D];
    FChkTurno2[D].Top := 9;
    FChkTurno2[D].Width := 88;
    FChkTurno2[D].Height := 24;
    FChkTurno2[D].Font.Name := 'Segoe UI';
    FChkTurno2[D].Font.Size := 8;
    FChkTurno2[D].Font.Style := [fsBold];
    FChkTurno2[D].Caption := '2'#186' Turno';
    FChkTurno2[D].Tag := D;
    FChkTurno2[D].OnClick := chkDiaCultoClick;

    FEdtNome2[D] := TWebEdit.Create(Self);
    FEdtNome2[D].Parent := FCultoRowPnl[D];
    FEdtNome2[D].Top := 7;
    FEdtNome2[D].Height := 27;
    FEdtNome2[D].ShowClearButton := False;
    FEdtNome2[D].EditKind := wekText;
    FEdtNome2[D].MaxLength := 60;
    FEdtNome2[D].Placeholder := 'Ex: Escola Dominical';

    FEdtIni2[D] := CriarHoraEdit(D * 10 + 3);
    FEdtIni2[D].Parent := FCultoRowPnl[D];
    FEdtIni2[D].Top := 7;
    FEdtIni2[D].Height := 27;

    FlblAte2[D] := TWebLabel.Create(Self);
    FlblAte2[D].Parent := FCultoRowPnl[D];
    FlblAte2[D].Top := 12;
    FlblAte2[D].Font.Name := 'Segoe UI';
    FlblAte2[D].Font.Size := 8;
    FlblAte2[D].Font.Color := RGB(100, 116, 139);
    FlblAte2[D].Caption := #224's';

    FEdtFim2[D] := CriarHoraEdit(D * 10 + 4);
    FEdtFim2[D].Parent := FCultoRowPnl[D];
  end;

  FTimerStatusCulto := TTimer.Create(Self);
  FTimerStatusCulto.Interval := 15000;
  FTimerStatusCulto.Enabled := False;
  FTimerStatusCulto.OnTimer := tmrStatusCultoTimer;
end;

procedure TFormConfiguracoes.AjustarLayoutHorariosCulto;
var
  D, W, RowW, EspacoNomes, WNome1, WNome2: Integer;
  X, XDia, XN1, XI1, XF1, XT2, XN2, XI2, XF2: Integer;
begin
  if FtsHorariosCulto = nil then
    Exit;

  W := FpnlCultoTopo.ClientWidth;
  if W < 700 then W := 1180;

  if FpbStatusCulto <> nil then
  begin
    FpbStatusCulto.Left := W - 16 - FpbStatusCulto.Width;
    if FedtTolerancia <> nil then
    begin
      FedtTolerancia.Left := FpbStatusCulto.Left - 18 - FedtTolerancia.Width;
      if FlblTolerancia <> nil then
      begin
        FlblTolerancia.Left := FedtTolerancia.Left - 8 - FlblTolerancia.Width;
        if FlblCultoSub <> nil then
        begin
          if FlblTolerancia.Left - 28 > 220 then
            FlblCultoSub.Width := FlblTolerancia.Left - 28
          else
            FlblCultoSub.Width := 220;
        end;
      end;
    end;
  end;

  if FbtnRestaurarPadraoCultos <> nil then
    FbtnRestaurarPadraoCultos.Left := FpnlCultoFooter.ClientWidth - 16 - FbtnRestaurarPadraoCultos.Width;

  if FscbCultos = nil then
    Exit;
  RowW := FscbCultos.ClientWidth - 20;
  if RowW < 860 then
    RowW := 860;

  EspacoNomes := RowW - 552;
  if EspacoNomes < 280 then EspacoNomes := 280;
  WNome1 := Round(EspacoNomes * 0.54);
  WNome2 := EspacoNomes - WNome1;

  XDia := 12;
  XN1 := XDia + 118;
  XI1 := XN1 + WNome1 + 8;
  XF1 := XI1 + 58 + 22;
  XT2 := XF1 + 58 + 18;
  XN2 := XT2 + 94;
  XI2 := XN2 + WNome2 + 8;
  XF2 := XI2 + 58 + 22;

  X := 10;
  FlblColDia.Left := X + XDia;
  FlblColCulto1.Left := X + XN1;
  FlblColIni1.Left := X + XI1;
  FlblColFim1.Left := X + XF1;
  FlblColTurno2.Left := X + XT2;
  FlblColCulto2.Left := X + XN2;
  FlblColIni2.Left := X + XI2;
  FlblColFim2.Left := X + XF2;

  for D := 1 to 7 do
  begin
    if FCultoRowPnl[D] = nil then Continue;
    FCultoRowPnl[D].Width := RowW;
    FChkDiaAtivo[D].Left := XDia;
    FEdtNome1[D].Left := XN1;
    FEdtNome1[D].Width := WNome1;
    FEdtIni1[D].Left := XI1;
    FlblAte1[D].Left := XI1 + 61;
    FEdtFim1[D].Left := XF1;
    FChkTurno2[D].Left := XT2;
    FEdtNome2[D].Left := XN2;
    FEdtNome2[D].Width := WNome2;
    FEdtIni2[D].Left := XI2;
    FlblAte2[D].Left := XI2 + 61;
    FEdtFim2[D].Left := XF2;
  end;
end;

procedure TFormConfiguracoes.FormResizeHandler(Sender: TObject);
begin
  AjustarLayoutHorariosCulto;
end;

procedure TFormConfiguracoes.tsHorariosCultoShow(Sender: TObject);
begin
  AjustarLayoutHorariosCulto;
  if FpbStatusCulto <> nil then
    FpbStatusCulto.Invalidate;
end;

procedure TFormConfiguracoes.AtualizarEstadoLinhaCulto(ADia: Integer);
var
  Ativo1, Ativo2: Boolean;

  procedure AplicarVisual(Edt: TWebEdit; Habilitado: Boolean);
  begin
    Edt.Enabled := Habilitado;
    if Habilitado then
    begin
      Edt.Color := clWhite;
      Edt.Font.Color := RGB(15, 23, 42);
    end
    else
    begin
      Edt.Color := RGB(241, 245, 249);
      Edt.Font.Color := RGB(148, 163, 184);
    end;
  end;
begin
  if (ADia < 1) or (ADia > 7) or (FCultoRowPnl[ADia] = nil) then
    Exit;

  Ativo1 := FChkDiaAtivo[ADia].Checked;
  Ativo2 := Ativo1 and FChkTurno2[ADia].Checked;

  if Ativo1 then
    FCultoRowPnl[ADia].AccentColor := RGB(22, 163, 74)
  else
    FCultoRowPnl[ADia].AccentColor := RGB(203, 213, 225);

  AplicarVisual(FEdtNome1[ADia], Ativo1);
  AplicarVisual(FEdtIni1[ADia], Ativo1);
  AplicarVisual(FEdtFim1[ADia], Ativo1);

  FChkTurno2[ADia].Enabled := Ativo1;
  AplicarVisual(FEdtNome2[ADia], Ativo2);
  AplicarVisual(FEdtIni2[ADia], Ativo2);
  AplicarVisual(FEdtFim2[ADia], Ativo2);
  FCultoRowPnl[ADia].Invalidate;
end;

procedure TFormConfiguracoes.CarregarHorariosCultoNaUI;
var
  Lista: TArrayCultoSemana;
  I, D, Tol: Integer;
  AntCarregando: Boolean;
begin
  if FtsHorariosCulto = nil then
    Exit;

  AntCarregando := FCarregando;
  FCarregando := True;
  try
    CarregarCultosSemana(Lista);
    Tol := 15;
    for D := 1 to 7 do
    begin
      FChkDiaAtivo[D].Checked := False;
      FEdtNome1[D].Text := 'Culto de ' + NomeDiaSemanaPT(D);
      FEdtIni1[D].Text := '19:30';
      FEdtFim1[D].Text := '21:30';
      FChkTurno2[D].Checked := False;
      if D = 1 then
      begin
        FEdtNome2[D].Text := 'Escola Dominical (Manh'#227')';
        FEdtIni2[D].Text := '09:00';
        FEdtFim2[D].Text := '11:30';
      end
      else
      begin
        FEdtNome2[D].Text := '2'#186' Hor'#225'rio';
        FEdtIni2[D].Text := '09:00';
        FEdtFim2[D].Text := '11:00';
      end;
    end;

    for I := 0 to Length(Lista) - 1 do
    begin
      D := Lista[I].DiaSemana;
      if (D < 1) or (D > 7) then Continue;
      Tol := Lista[I].ToleranciaMin;
      if Lista[I].Turno = 1 then
      begin
        FChkDiaAtivo[D].Checked := Lista[I].Ativo;
        if Trim(Lista[I].NomeCulto) <> '' then
          FEdtNome1[D].Text := Lista[I].NomeCulto;
        FEdtIni1[D].Text := NormalizarHoraHHNN(Lista[I].HoraInicio, '19:30');
        FEdtFim1[D].Text := NormalizarHoraHHNN(Lista[I].HoraFim, '21:30');
      end
      else if Lista[I].Turno = 2 then
      begin
        FChkTurno2[D].Checked := Lista[I].Ativo;
        if Trim(Lista[I].NomeCulto) <> '' then
          FEdtNome2[D].Text := Lista[I].NomeCulto;
        FEdtIni2[D].Text := NormalizarHoraHHNN(Lista[I].HoraInicio, '09:00');
        FEdtFim2[D].Text := NormalizarHoraHHNN(Lista[I].HoraFim, '11:30');
      end;
    end;
    FedtTolerancia.Text := IntToStr(Tol);
    for D := 1 to 7 do
      AtualizarEstadoLinhaCulto(D);
  finally
    FCarregando := AntCarregando;
  end;

  if FpbStatusCulto <> nil then
    FpbStatusCulto.Invalidate;
end;

procedure TFormConfiguracoes.chkDiaCultoClick(Sender: TObject);
begin
  if FCarregando then
    Exit;
  if Sender is TControl then
    AtualizarEstadoLinhaCulto(TControl(Sender).Tag);
end;

procedure TFormConfiguracoes.edtHoraCultoExit(Sender: TObject);
var
  Edt: TWebEdit;
  MinTmp: Integer;
  Digs: string;
  I: Integer;
begin
  if not (Sender is TWebEdit) then Exit;
  Edt := TWebEdit(Sender);
  Digs := '';
  for I := 1 to Length(Edt.Text) do
    if Edt.Text[I] in ['0'..'9'] then
      Digs := Digs + Edt.Text[I];

  if (Length(Digs) = 4) and (Pos(':', Edt.Text) = 0) then
    Edt.Text := Copy(Digs, 1, 2) + ':' + Copy(Digs, 3, 2);

  if ParseHoraHHNNParaMinutos(Edt.Text, MinTmp) then
    Edt.Text := MinutosParaHHNN(MinTmp)
  else
  begin
    if (Edt.Tag mod 10) in [1, 3] then
      Edt.Text := NormalizarHoraHHNN(Edt.Text, '19:30')
    else
      Edt.Text := NormalizarHoraHHNN(Edt.Text, '21:30');
  end;
end;

function TFormConfiguracoes.SalvarHorariosCultoDaUI(ASilencioso: Boolean): Boolean;
var
  Lista: array[0..13] of TCultoSemanaItem;
  D, Idx, Tol, MinIni, MinFim: Integer;
  Erro, IniStr, FimStr: string;
begin
  Result := False;
  if FtsHorariosCulto = nil then Exit;

  Tol := StrToIntDef(Trim(FedtTolerancia.Text), 15);
  if Tol < 0 then Tol := 0;
  if Tol > 120 then Tol := 120;
  FedtTolerancia.Text := IntToStr(Tol);

  Idx := 0;
  for D := 1 to 7 do
  begin
    if FChkDiaAtivo[D].Checked then
    begin
      if not ParseHoraHHNNParaMinutos(FEdtIni1[D].Text, MinIni) then
      begin
        WebAlerta(Format('Hor'#225'rio inicial inv'#225'lido em %s (1'#186' culto). Use o formato HH:MM, ex: 19:30.', [NomeDiaSemanaPT(D)]), 'Valida'#231#227'o de Hor'#225'rio');
        if FEdtIni1[D].CanFocus then FEdtIni1[D].SetFocus;
        Exit;
      end;
      if not ParseHoraHHNNParaMinutos(FEdtFim1[D].Text, MinFim) then
      begin
        WebAlerta(Format('Hor'#225'rio final inv'#225'lido em %s (1'#186' culto). Use o formato HH:MM, ex: 21:30.', [NomeDiaSemanaPT(D)]), 'Valida'#231#227'o de Hor'#225'rio');
        if FEdtFim1[D].CanFocus then FEdtFim1[D].SetFocus;
        Exit;
      end;
    end;
    IniStr := NormalizarHoraHHNN(FEdtIni1[D].Text, '19:30');
    FimStr := NormalizarHoraHHNN(FEdtFim1[D].Text, '21:30');
    FEdtIni1[D].Text := IniStr;
    FEdtFim1[D].Text := FimStr;

    Lista[Idx].IdCulto := (D - 1) * 2 + 1;
    Lista[Idx].DiaSemana := D;
    Lista[Idx].Turno := 1;
    Lista[Idx].NomeCulto := Trim(FEdtNome1[D].Text);
    if Lista[Idx].NomeCulto = '' then
      Lista[Idx].NomeCulto := 'Culto de ' + NomeDiaSemanaPT(D);
    Lista[Idx].Ativo := FChkDiaAtivo[D].Checked;
    Lista[Idx].HoraInicio := IniStr;
    Lista[Idx].HoraFim := FimStr;
    Lista[Idx].ToleranciaMin := Tol;
    Inc(Idx);

    if FChkDiaAtivo[D].Checked and FChkTurno2[D].Checked then
    begin
      if not ParseHoraHHNNParaMinutos(FEdtIni2[D].Text, MinIni) then
      begin
        WebAlerta(Format('Hor'#225'rio inicial inv'#225'lido em %s (2'#186' turno). Use o formato HH:MM, ex: 09:00.', [NomeDiaSemanaPT(D)]), 'Valida'#231#227'o de Hor'#225'rio');
        if FEdtIni2[D].CanFocus then FEdtIni2[D].SetFocus;
        Exit;
      end;
      if not ParseHoraHHNNParaMinutos(FEdtFim2[D].Text, MinFim) then
      begin
        WebAlerta(Format('Hor'#225'rio final inv'#225'lido em %s (2'#186' turno). Use o formato HH:MM, ex: 11:30.', [NomeDiaSemanaPT(D)]), 'Valida'#231#227'o de Hor'#225'rio');
        if FEdtFim2[D].CanFocus then FEdtFim2[D].SetFocus;
        Exit;
      end;
    end;
    IniStr := NormalizarHoraHHNN(FEdtIni2[D].Text, '09:00');
    FimStr := NormalizarHoraHHNN(FEdtFim2[D].Text, '11:30');
    FEdtIni2[D].Text := IniStr;
    FEdtFim2[D].Text := FimStr;

    Lista[Idx].IdCulto := (D - 1) * 2 + 2;
    Lista[Idx].DiaSemana := D;
    Lista[Idx].Turno := 2;
    Lista[Idx].NomeCulto := Trim(FEdtNome2[D].Text);
    if Lista[Idx].NomeCulto = '' then
      Lista[Idx].NomeCulto := '2'#186' Turno de ' + NomeDiaSemanaPT(D);
    Lista[Idx].Ativo := FChkDiaAtivo[D].Checked and FChkTurno2[D].Checked;
    Lista[Idx].HoraInicio := IniStr;
    Lista[Idx].HoraFim := FimStr;
    Lista[Idx].ToleranciaMin := Tol;
    Inc(Idx);
  end;

  if SalvarCultosSemana(Lista, Erro) then
  begin
    CarregarHorariosCultoNaUI;
    if FpbStatusCulto <> nil then
      FpbStatusCulto.Invalidate;
    Result := True;
    if not ASilencioso then
      WebSucesso('Agenda semanal de cultos salva com sucesso!' + #13#10 +
        'As pr'#243'ximas proje'#231#245'es e destaques j'#225' usar'#227'o esta configura'#231#227'o automaticamente.',
        'Hor'#225'rios dos Cultos Salvos');
  end
  else
    WebErro('Falha ao salvar hor'#225'rios dos cultos:' + #13#10 + Erro, 'Erro ao Salvar');
end;

procedure TFormConfiguracoes.btnSalvarHorariosClick(Sender: TObject);
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;
  SalvarHorariosCultoDaUI(False);
end;

procedure TFormConfiguracoes.btnReclassificarHistClick(Sender: TObject);
var
  Qtd: Integer;
  Erro: string;
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;

  if not SalvarHorariosCultoDaUI(True) then
    Exit;

  if not WebConfirmar(
    'Reclassificar Hist'#243'rico',
    'Deseja reclassificar todo o Hist'#243'rico de Cultos salvo at'#233' agora de acordo com os hor'#225'rios configurados acima?' + #13#10#13#10 +
    'Isso atualizar'#225' automaticamente quais registros pertencem a "Em Culto" ou "Fora do Hor'#225'rio".',
    'Reclassificar', 'Cancelar', wdkConfirm) then
    Exit;

  if ReclassificarHistoricoPelaAgendaAtual(Qtd, Erro) then
    WebSucesso(Format('Reclassifica'#231#227'o conclu'#237'da!' + #13#10 + '%d registro(s) atualizado(s) com a nova agenda.', [Qtd]),
      'Hist'#243'rico Reclassificado')
  else
    WebErro('Erro ao reclassificar hist'#243'rico:' + #13#10 + Erro, 'Erro');
end;

procedure TFormConfiguracoes.btnAbrirHistoricoCultosClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormHistoricoCulto, 'Hist'#243'rico de Cultos', Frm);
end;

procedure TFormConfiguracoes.btnRestaurarPadraoCultosClick(Sender: TObject);
var
  D: Integer;
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;

  if not WebConfirmar('Restaurar Padr'#227'o Semanal',
    'Preencher os campos com o padr'#227'o sugerido (Domingo 18:30-21:30 + EBD 09:00-11:30, Quarta 19:30-21:30 e Sexta 19:30-21:30)?',
    'Aplicar Padr'#227'o', 'Cancelar', wdkConfirm) then
    Exit;

  FCarregando := True;
  try
    FedtTolerancia.Text := '15';
    for D := 1 to 7 do
    begin
      FChkDiaAtivo[D].Checked := (D in [1, 4, 6]);
      FChkTurno2[D].Checked := (D = 1);
      if D = 1 then
      begin
        FEdtNome1[D].Text := 'Culto de Domingo (Noite)';
        FEdtIni1[D].Text := '18:30';
        FEdtFim1[D].Text := '21:30';
        FEdtNome2[D].Text := 'Escola Dominical (Manh'#227')';
        FEdtIni2[D].Text := '09:00';
        FEdtFim2[D].Text := '11:30';
      end
      else
      begin
        FEdtNome1[D].Text := 'Culto de ' + NomeDiaSemanaPT(D);
        FEdtIni1[D].Text := '19:30';
        FEdtFim1[D].Text := '21:30';
        FEdtNome2[D].Text := '2'#186' Hor'#225'rio';
        FEdtIni2[D].Text := '09:00';
        FEdtFim2[D].Text := '11:00';
      end;
      AtualizarEstadoLinhaCulto(D);
    end;
  finally
    FCarregando := False;
  end;
  WebAlerta('Padr'#227'o preenchido na tela. Ajuste os hor'#225'rios desejados e clique em "Salvar Hor'#225'rios".', 'Agenda Preenchida', wdkInfo);
end;

procedure TFormConfiguracoes.pbStatusCultoPaint(Sender: TObject);
var
  C: TCanvas;
  R, RTxt: TRect;
  EmCulto: Boolean;
  MsgStatus, ProxStr, SubTxt: string;
begin
  if FpbStatusCulto = nil then Exit;
  ObterStatusCultoAgora(EmCulto, MsgStatus, ProxStr);

  C := FpbStatusCulto.Canvas;
  R := Rect(0, 0, FpbStatusCulto.Width, FpbStatusCulto.Height);
  C.Brush.Color := RGB(248, 250, 252);
  C.FillRect(R);

  if EmCulto then
  begin
    DrawSmoothRoundRect(C, Rect(1, 1, R.Right - 1, R.Bottom - 1), 10, RGB(236, 253, 245), RGB(110, 231, 183), 1);
    C.Brush.Color := RGB(16, 185, 129);
    C.Pen.Color := RGB(16, 185, 129);
    C.Ellipse(12, 19, 22, 29);
    C.Brush.Style := bsClear;
    C.Font.Name := 'Segoe UI';
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(6, 95, 70);
    RTxt := Rect(30, 6, R.Right - 8, 25);
    DrawText(C.Handle, PChar(MsgStatus), Length(MsgStatus), RTxt,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := RGB(4, 120, 87);
    SubTxt := 'Registros agora entram como EM CULTO';
    RTxt := Rect(30, 25, R.Right - 8, R.Bottom - 5);
    DrawText(C.Handle, PChar(SubTxt), Length(SubTxt), RTxt,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end
  else
  begin
    DrawSmoothRoundRect(C, Rect(1, 1, R.Right - 1, R.Bottom - 1), 10, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    C.Brush.Color := RGB(148, 163, 184);
    C.Pen.Color := RGB(148, 163, 184);
    C.Ellipse(12, 19, 22, 29);
    C.Brush.Style := bsClear;
    C.Font.Name := 'Segoe UI';
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(51, 65, 85);
    SubTxt := 'Fora do Hor'#225'rio de Culto';
    RTxt := Rect(30, 6, R.Right - 8, 25);
    DrawText(C.Handle, PChar(SubTxt), Length(SubTxt), RTxt,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := RGB(100, 116, 139);
    if ProxStr <> '' then
      SubTxt := ProxStr
    else
      SubTxt := 'Nenhum culto ativo configurado';
    RTxt := Rect(30, 25, R.Right - 8, R.Bottom - 5);
    DrawText(C.Handle, PChar(SubTxt), Length(SubTxt), RTxt,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end;
end;

procedure TFormConfiguracoes.tmrStatusCultoTimer(Sender: TObject);
begin
  if FpbStatusCulto <> nil then
    FpbStatusCulto.Invalidate;
end;

procedure TFormConfiguracoes.SalvarConfigAtemDaUI(AConectarAgora: Boolean);
var
  CfgAtem: TAtemConfig;
  P: Integer;
begin
  if FedtAtemHost = nil then Exit;
  CfgAtem := AtemSwitcher.ObterConfig;
  CfgAtem.Host := Trim(FedtAtemHost.Text);
  if FedtAtemPort <> nil then
  begin
    P := StrToIntDef(Trim(FedtAtemPort.Text), ATEM_DEFAULT_PORT);
    if (P > 0) and (P <= 65535) then
      CfgAtem.Port := P
    else
      CfgAtem.Port := ATEM_DEFAULT_PORT;
  end;
  if FcboAtemDsk <> nil then
  begin
    if FcboAtemDsk.ItemIndex = 1 then
      CfgAtem.DskIndex := 1
    else
      CfgAtem.DskIndex := 0;
  end;
  if FChkAtemAutoConectar <> nil then
    CfgAtem.AutoConectar := FChkAtemAutoConectar.Checked;

  if AConectarAgora then
  begin
    AtemSwitcher.SalvarConfig(CfgAtem, False);
    AtemSwitcher.Reconectar;
  end
  else
    AtemSwitcher.SalvarConfig(CfgAtem, True);
end;

procedure TFormConfiguracoes.AtualizarStatusAtemConfig;
var
  Snap: TAtemSnapshot;
  DskSt: TAtemDskState;
begin
  if (FlblAtemStatus = nil) or (FBtnAtemTestar = nil) then Exit;
  AtemSwitcher.ObterSnapshot(Snap);
  if Snap.DskIndex < ATEM_MAX_DSK then
    DskSt := Snap.Dsk[Snap.DskIndex]
  else
    FillChar(DskSt, SizeOf(DskSt), 0);

  case Snap.ConnState of
    acsConnected:
      begin
        FBtnAtemTestar.Caption := 'Desconectar ATEM';
        FBtnAtemTestar.ButtonStyle := wbsDanger;
        FlblAtemStatus.Font.Color := RGB(5, 150, 105);
        if Trim(Snap.ProductName) <> '' then
          FlblAtemStatus.Caption := 'Conectado (' + Snap.ProductName + ')'
        else if DskSt.Known and DskSt.OnAir then
          FlblAtemStatus.Caption := Format('Conectado (DSK %d ON AIR)', [Snap.DskIndex + 1])
        else
          FlblAtemStatus.Caption := 'Conectado';
        FlblAtemStatus.Hint := FlblAtemStatus.Caption;
      end;
    acsConnecting:
      begin
        FBtnAtemTestar.Caption := 'Desconectar';
        FBtnAtemTestar.ButtonStyle := wbsSky;
        FlblAtemStatus.Font.Color := RGB(2, 132, 199);
        FlblAtemStatus.Caption := 'Conectando...';
        FlblAtemStatus.Hint := Format('Aguardando resposta de %s:%d', [Snap.Host, Snap.Port]);
      end;
    acsRejectedFull:
      begin
        FBtnAtemTestar.Caption := 'Tentar Novamente';
        FBtnAtemTestar.ButtonStyle := wbsDanger;
        FlblAtemStatus.Font.Color := RGB(220, 38, 38);
        FlblAtemStatus.Caption := 'ATEM Lotado';
        FlblAtemStatus.Hint := Snap.LastError;
      end;
    acsError:
      begin
        FBtnAtemTestar.Caption := 'Conectar / Testar';
        FBtnAtemTestar.ButtonStyle := wbsPrimary;
        FlblAtemStatus.Font.Color := RGB(220, 38, 38);
        FlblAtemStatus.Caption := 'Sem resposta';
        FlblAtemStatus.Hint := Snap.LastError;
      end;
  else
    begin
      FBtnAtemTestar.Caption := 'Conectar / Testar';
      FBtnAtemTestar.ButtonStyle := wbsPrimary;
      FlblAtemStatus.Font.Color := RGB(100, 116, 139);
      FlblAtemStatus.Caption := 'Desconectado';
      FlblAtemStatus.Hint := '';
    end;
  end;
end;

procedure TFormConfiguracoes.OnAtemConfigStatusChanged(Sender: TObject);
begin
  if csDestroying in ComponentState then Exit;
  AtualizarStatusAtemConfig;
end;

procedure TFormConfiguracoes.btnAtemTestarClick(Sender: TObject);
var
  Snap: TAtemSnapshot;
  HostUI: string;
  PortUI: Integer;
begin
  if not OperadorEhAdmin then
  begin
    WebAlerta('Permiss'#227'o de Administrador obrigat'#243'ria.', 'Acesso Restrito');
    Exit;
  end;

  HostUI := '';
  if FedtAtemHost <> nil then
    HostUI := Trim(FedtAtemHost.Text);
  PortUI := ATEM_DEFAULT_PORT;
  if FedtAtemPort <> nil then
    PortUI := StrToIntDef(Trim(FedtAtemPort.Text), ATEM_DEFAULT_PORT);

  AtemSwitcher.ObterSnapshot(Snap);
  if (Snap.ConnState in [acsConnected, acsConnecting]) and
     SameText(HostUI, Snap.Host) and (PortUI = Snap.Port) then
  begin
    AtemSwitcher.Desconectar;
    AtualizarStatusAtemConfig;
    Exit;
  end;

  if HostUI = '' then
  begin
    WebAlerta('Informe o endere'#231'o IP do ATEM Switcher para testar a conex'#227'o.', 'Campo Obrigat'#243'rio');
    if (FedtAtemHost <> nil) and FedtAtemHost.CanFocus then
      FedtAtemHost.SetFocus;
    Exit;
  end;

  if (PortUI <= 0) or (PortUI > 65535) then
  begin
    WebAlerta('Informe uma porta UDP v'#225'lida (padr'#227'o: 9910).', 'Porta Inv'#225'lida');
    if (FedtAtemPort <> nil) and FedtAtemPort.CanFocus then
      FedtAtemPort.SetFocus;
    Exit;
  end;

  SalvarConfigAtemDaUI(True);
  AtualizarStatusAtemConfig;
end;

end.

