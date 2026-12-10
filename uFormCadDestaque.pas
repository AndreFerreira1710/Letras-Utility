unit uFormCadDestaque;

{==============================================================================
  Letras Utility - Cadastro / Editor de Destaques do Culto (WebView2 + Monaco)
  Hospeda a interface VS Code Modern 2026 com Monaco Editor offline via Edge
  WebView2 nativo (uWebBrowserEngine) conectada ao servico loopback Firebird
  local (uDestaquesCadService), no mesmo padrao de TFormDocumentosIgreja.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ShellAPI,
  uWebIcons, uWebButton, uWebLabel, uWebPanel,
  uVMixContracts, uWebBrowserEngine, uDestaquesCadService;

const
  WM_DEST_INIT_WEBVIEW = WM_APP + 545;
  WM_DEST_CLOSE_TAB    = WM_APP + 546;

type
  TFormCadDestaque = class(TForm)
  private
    FpnlHost: TPanel;
    FlblCarregando: TWebLabel;
    FpnlFallback: TWebPanel;
    FlblFallbackTit: TWebLabel;
    FlblFallbackDesc: TWebLabel;
    FbtnAbrirNavegador: TWebButton;
    FbtnAbrirPasta: TWebButton;
    FbtnRecarregar: TWebButton;
    FWebHost: TVMixWebBrowserHost;
    FTmrSync: TTimer;
    FSyncTicks: Integer;
    FInitAgendado: Boolean;
    FInicializado: Boolean;
    FUrlAtual: string;

    FInstId: string;
    FIdDestaque: Integer;
    FAlterado: Boolean;
    FIgnorarCloseQuery: Boolean;
    FTituloDraft: string;
    FPregadorDraft: string;
    FDataIsoDraft: string;
    FDescricaoDraft: string;
    FArquivoTxtDraft: string;

    procedure ConstruirInterface;
    procedure AgendarInicializacaoWebView;
    procedure InicializarWebViewAgora;
    procedure SincronizarBoundsWebView;
    procedure WMDestInitWebView(var Msg: TMessage); message WM_DEST_INIT_WEBVIEW;
    procedure WMDestCloseTab(var Msg: TMessage); message WM_DEST_CLOSE_TAB;
    procedure CMShowingChanged(var Msg: TMessage); message CM_SHOWINGCHANGED;
    procedure FormShowHandler(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
    procedure FormCloseQueryHandler(Sender: TObject; var CanClose: Boolean);
    procedure FormDestroyHandler(Sender: TObject);
    procedure OnWebHostStateChanged(Sender: TObject);
    procedure OnTmrSyncTimer(Sender: TObject);
    procedure btnAbrirNavegadorClick(Sender: TObject);
    procedure btnAbrirPastaClick(Sender: TObject);
    procedure btnRecarregarClick(Sender: TObject);
    procedure MostrarFallback(const AMotivo: string);

    procedure OnSvcDraftSync(AIdDestaque: Integer; ADirty: Boolean;
      const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string);
    procedure OnSvcSaved(AIdSalvo: Integer; const ATitulo, AArquivoTxt: string);
    procedure OnSvcCloseReq(AForce: Boolean);
  protected
    procedure DoCreate; override;
  public
    procedure CarregarListaSnippets;
    procedure IniciarNovoDestaque;
    procedure CarregarDestaque(AIdDestaque: Integer);
    procedure DescartarAlteracoesSemConfirmar;
    procedure ProjetarLowerThirdOvl3;
    property IdDestaque: Integer read FIdDestaque;
  end;

var
  FormCadDestaque: TFormCadDestaque;

implementation

uses
  udmDados, uAbas, uWebDialog, uHistoricoCultoService, uGtTitler, uProjectionManager;

{$R *.dfm}

const
  CLR_VSC_BG = $00211A19; // #191A21

{ TFormCadDestaque }

procedure TFormCadDestaque.DoCreate;
begin
  inherited DoCreate;
  BorderStyle := bsNone;
  Color := CLR_VSC_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;

  FInitAgendado := False;
  FInicializado := False;
  FSyncTicks := 0;
  FUrlAtual := '';
  FWebHost := nil;
  FIdDestaque := 0;
  FAlterado := False;
  FIgnorarCloseQuery := False;
  FTituloDraft := FormatDateTime('dddd dd.mm.yyyy', Now);
  FPregadorDraft := '';
  FDataIsoDraft := FormatDateTime('yyyy-mm-dd', Date);
  FDescricaoDraft := '';
  FArquivoTxtDraft := '';

  FInstId := DestaquesCadService.RegistrarInstancia(
    0, OnSvcDraftSync, OnSvcSaved, OnSvcCloseReq);

  OnShow := FormShowHandler;
  OnResize := FormResizeHandler;
  OnCloseQuery := FormCloseQueryHandler;
  OnDestroy := FormDestroyHandler;

  ConstruirInterface;
end;

procedure TFormCadDestaque.ConstruirInterface;
begin
  FpnlHost := TPanel.Create(Self);
  FpnlHost.Parent := Self;
  FpnlHost.Align := alClient;
  FpnlHost.BevelOuter := bvNone;
  FpnlHost.Color := CLR_VSC_BG;
  FpnlHost.ParentBackground := False;

  FlblCarregando := TWebLabel.Create(Self);
  FlblCarregando.Parent := FpnlHost;
  FlblCarregando.Align := alClient;
  FlblCarregando.Alignment := taCenter;
  FlblCarregando.Layout := tlCenter;
  FlblCarregando.LabelStyle := wlsCustom;
  FlblCarregando.Font.Color := $00E5E7EB;
  FlblCarregando.Font.Size := 11;
  FlblCarregando.Font.Style := [fsBold];
  FlblCarregando.Caption := 'Carregando DestaquesCad (VS Code Modern 2026 + Monaco Editor)...';

  FpnlFallback := TWebPanel.Create(Self);
  FpnlFallback.Parent := Self;
  FpnlFallback.Align := alClient;
  FpnlFallback.PanelRole := wprCard;
  FpnlFallback.CornerRadius := 12;
  FpnlFallback.Visible := False;

  FlblFallbackTit := TWebLabel.Create(Self);
  FlblFallbackTit.Parent := FpnlFallback;
  FlblFallbackTit.LabelStyle := wlsTitle;
  FlblFallbackTit.Caption := 'Destaques do Culto (Modo Navegador Externo)';
  FlblFallbackTit.SetBounds(36, 36, 620, 32);

  FlblFallbackDesc := TWebLabel.Create(Self);
  FlblFallbackDesc.Parent := FpnlFallback;
  FlblFallbackDesc.LabelStyle := wlsMuted;
  FlblFallbackDesc.WordWrap := True;
  FlblFallbackDesc.AutoSize := False;
  FlblFallbackDesc.Caption := 'Inicializando servico local...';
  FlblFallbackDesc.SetBounds(36, 78, 660, 72);

  FbtnAbrirNavegador := TWebButton.Create(Self);
  FbtnAbrirNavegador.Parent := FpnlFallback;
  FbtnAbrirNavegador.ButtonStyle := wbsPrimary;
  FbtnAbrirNavegador.IconKind := wikDocText;
  FbtnAbrirNavegador.Caption := 'Abrir Editor no Navegador';
  FbtnAbrirNavegador.SetBounds(36, 168, 230, 40);
  FbtnAbrirNavegador.OnClick := btnAbrirNavegadorClick;

  FbtnAbrirPasta := TWebButton.Create(Self);
  FbtnAbrirPasta.Parent := FpnlFallback;
  FbtnAbrirPasta.ButtonStyle := wbsSecondary;
  FbtnAbrirPasta.IconKind := wikFolder;
  FbtnAbrirPasta.Caption := 'Abrir Pasta DESTAQUES';
  FbtnAbrirPasta.SetBounds(278, 168, 220, 40);
  FbtnAbrirPasta.OnClick := btnAbrirPastaClick;

  FbtnRecarregar := TWebButton.Create(Self);
  FbtnRecarregar.Parent := FpnlFallback;
  FbtnRecarregar.ButtonStyle := wbsSuccess;
  FbtnRecarregar.IconKind := wikRefresh;
  FbtnRecarregar.Caption := 'Tentar Embutido Novamente';
  FbtnRecarregar.SetBounds(510, 168, 210, 40);
  FbtnRecarregar.OnClick := btnRecarregarClick;

  FTmrSync := TTimer.Create(Self);
  FTmrSync.Enabled := False;
  FTmrSync.Interval := 120;
  FTmrSync.OnTimer := OnTmrSyncTimer;
end;

procedure TFormCadDestaque.MostrarFallback(const AMotivo: string);
begin
  if FTmrSync <> nil then FTmrSync.Enabled := False;
  FpnlHost.Visible := False;
  FlblFallbackDesc.Caption := AMotivo + #13#10 +
    'O servi'#231'o local de Destaques est'#225' ativo e voc'#234' pode operar normalmente clicando abaixo.';
  FpnlFallback.Visible := True;
end;

procedure TFormCadDestaque.AgendarInicializacaoWebView;
begin
  if FInicializado or FInitAgendado then Exit;
  if not HandleAllocated then HandleNeeded;
  if HandleAllocated then
  begin
    FInitAgendado := True;
    PostMessage(Handle, WM_DEST_INIT_WEBVIEW, 0, 0);
  end;
end;

procedure TFormCadDestaque.WMDestInitWebView(var Msg: TMessage);
begin
  FInitAgendado := False;
  if (csDestroying in ComponentState) or FInicializado then Exit;

  if (not Showing) or (FpnlHost.ClientWidth < 80) or (FpnlHost.ClientHeight < 80) then
  begin
    FSyncTicks := 0;
    FTmrSync.Enabled := True;
    Exit;
  end;

  InicializarWebViewAgora;
end;

procedure TFormCadDestaque.WMDestCloseTab(var Msg: TMessage);
begin
  if csDestroying in ComponentState then Exit;
  if Msg.WParam <> 0 then
    DescartarAlteracoesSemConfirmar;

  if Parent is TWinControl then
    GerenciadorAbas.FecharAbaDoForm(Self)
  else if CloseQuery then
  begin
    DescartarAlteracoesSemConfirmar;
    ModalResult := mrCancel;
  end;
end;

procedure TFormCadDestaque.InicializarWebViewAgora;
var
  Erro: string;
  Cfg: TInputBrowserCfg;
begin
  if FInicializado or (csDestroying in ComponentState) then Exit;
  FInicializado := True;

  if not DestaquesCadService.Iniciar(Erro) then
  begin
    MostrarFallback('Falha ao iniciar servidor local de Destaques: ' + Erro);
    Exit;
  end;

  FUrlAtual := DestaquesCadService.ObterUrlInicial(FInstId, FIdDestaque);

  if not WebView2RuntimeDisponivel then
  begin
    MostrarFallback('Microsoft Edge WebView2 Runtime (x86) n'#227'o encontrado nesta m'#225'quina.');
    Exit;
  end;

  Realign;
  FpnlHost.Realign;
  FpnlHost.HandleNeeded;
  if FpnlHost.HandleAllocated then
    UpdateWindow(FpnlHost.Handle);

  FillChar(Cfg, SizeOf(Cfg), 0);
  Cfg.Width := 1;
  Cfg.Height := 0;
  Cfg.ZoomPct := 100;
  Cfg.AudioEnabled := False;
  Cfg.MouseEnabled := True;
  Cfg.KeyboardEnabled := True;
  Cfg.TransparentBg := False;
  Cfg.AutoReloadSec := 0;
  Cfg.CustomCSS := '';

  FpnlFallback.Visible := False;
  FpnlHost.Visible := True;
  FlblCarregando.Visible := False;

  if FWebHost = nil then
  begin
    FWebHost := TVMixWebBrowserHost.Create(Self);
    FWebHost.OnStateChanged := OnWebHostStateChanged;
  end;

  if not FWebHost.AttachAndLoad(FpnlHost, FUrlAtual, Cfg) then
  begin
    MostrarFallback('N'#227'o foi poss'#237'vel inicializar o painel WebView2: ' + FWebHost.LastError);
    Exit;
  end;

  if FWebHost.HostPanel <> nil then
    FWebHost.HostPanel.Color := CLR_VSC_BG;

  FSyncTicks := 0;
  FTmrSync.Enabled := True;
end;

procedure TFormCadDestaque.SincronizarBoundsWebView;
begin
  if (FWebHost = nil) or (not FInicializado) or (not Showing) then Exit;
  if (FpnlHost = nil) or (FpnlHost.ClientWidth <= 0) or (FpnlHost.ClientHeight <= 0) then Exit;
  FpnlHost.Realign;
  if FWebHost.HostPanel <> nil then
    FWebHost.HostPanel.SetBounds(0, 0, FpnlHost.ClientWidth, FpnlHost.ClientHeight);
  FWebHost.UpdateBounds;
  if FpnlHost.HandleAllocated then
    RedrawWindow(FpnlHost.Handle, nil, 0, RDW_INVALIDATE or RDW_UPDATENOW or RDW_ALLCHILDREN);
end;

procedure TFormCadDestaque.OnWebHostStateChanged(Sender: TObject);
begin
  if (csDestroying in ComponentState) or (FWebHost = nil) then Exit;
  if FWebHost.LastError <> '' then
  begin
    MostrarFallback('Erro no componente WebView2: ' + FWebHost.LastError);
    Exit;
  end;
  if FWebHost.Ready and Showing then
  begin
    SincronizarBoundsWebView;
    if FSyncTicks > 12 then FSyncTicks := 12;
    FTmrSync.Enabled := True;
  end;
end;

procedure TFormCadDestaque.OnTmrSyncTimer(Sender: TObject);
begin
  if csDestroying in ComponentState then
  begin
    FTmrSync.Enabled := False;
    Exit;
  end;

  Inc(FSyncTicks);

  if not FInicializado then
  begin
    if Showing and (FpnlHost.ClientWidth >= 80) and (FpnlHost.ClientHeight >= 80) then
    begin
      FTmrSync.Enabled := False;
      InicializarWebViewAgora;
    end
    else if FSyncTicks >= 30 then
    begin
      FTmrSync.Enabled := False;
      InicializarWebViewAgora;
    end;
    Exit;
  end;

  if Showing and (FWebHost <> nil) and FWebHost.Ready then
  begin
    SincronizarBoundsWebView;
    if FSyncTicks >= 15 then
      FTmrSync.Enabled := False;
  end
  else if FSyncTicks >= 50 then
    FTmrSync.Enabled := False;
end;

procedure TFormCadDestaque.CMShowingChanged(var Msg: TMessage);
begin
  inherited;
  if Showing and (not (csDestroying in ComponentState)) then
  begin
    if not FInicializado then
      AgendarInicializacaoWebView
    else if FWebHost <> nil then
    begin
      if FWebHost.Ready then
        FWebHost.ReparentTo(FpnlHost);
      SincronizarBoundsWebView;
    end;
  end;
end;

procedure TFormCadDestaque.FormShowHandler(Sender: TObject);
begin
  if not FInicializado then
    AgendarInicializacaoWebView
  else
    SincronizarBoundsWebView;
end;

procedure TFormCadDestaque.FormResizeHandler(Sender: TObject);
begin
  if (not FInicializado) and Showing and (FpnlHost.ClientWidth >= 80) and (FpnlHost.ClientHeight >= 80) then
    AgendarInicializacaoWebView
  else
    SincronizarBoundsWebView;
end;

procedure TFormCadDestaque.FormCloseQueryHandler(Sender: TObject; var CanClose: Boolean);
var
  Resp: TModalResult;
  Tit, Arq, Erro: string;
begin
  if FIgnorarCloseQuery or (not FAlterado) then
  begin
    CanClose := True;
    Exit;
  end;

  Tit := Trim(FTituloDraft);
  if Tit = '' then Tit := 'Sem t'#237'tulo';

  Resp := WebPerguntar3Opcoes(
    'Salvar Altera'#231#245'es do Destaque?',
    'Existem altera'#231#245'es n'#227'o salvas em "' + Tit + '".' + #13#10 +
    'Deseja salvar antes de fechar?',
    'Salvar e Fechar',
    'Descartar',
    'Cancelar');

  if Resp = mrYes then
  begin
    CanClose := DestaquesCadService.SalvarDestaqueNoBanco(
      FIdDestaque, FTituloDraft, FPregadorDraft, FDataIsoDraft, FDescricaoDraft,
      FInstId, Arq, Erro);
    if not CanClose then
      WebAlerta(Erro, 'Campo Obrigat'#243'rio');
  end
  else if Resp = mrNo then
  begin
    DescartarAlteracoesSemConfirmar;
    CanClose := True;
  end
  else
    CanClose := False;
end;

procedure TFormCadDestaque.FormDestroyHandler(Sender: TObject);
begin
  if FTmrSync <> nil then
    FTmrSync.Enabled := False;
  if FInstId <> '' then
  begin
    if DestaquesCadServiceAtivo then
      DestaquesCadService.RemoverInstancia(FInstId);
    FInstId := '';
  end;
  if FWebHost <> nil then
  begin
    FWebHost.OnStateChanged := nil;
    try
      FWebHost.CloseBrowser;
    except
    end;
    FreeAndNil(FWebHost);
  end;
end;

procedure TFormCadDestaque.OnSvcDraftSync(AIdDestaque: Integer; ADirty: Boolean;
  const ATitulo, APregador, ADataIso, ADescricao, AArquivoTxt: string);
begin
  if csDestroying in ComponentState then Exit;
  FIdDestaque := AIdDestaque;
  FAlterado := ADirty;
  FTituloDraft := ATitulo;
  FPregadorDraft := APregador;
  FDataIsoDraft := ADataIso;
  FDescricaoDraft := ADescricao;
  FArquivoTxtDraft := AArquivoTxt;
end;

procedure TFormCadDestaque.OnSvcSaved(AIdSalvo: Integer; const ATitulo, AArquivoTxt: string);
var
  AbaTit, Chave: string;
begin
  if csDestroying in ComponentState then Exit;
  FIdDestaque := AIdSalvo;
  FAlterado := False;
  FArquivoTxtDraft := AArquivoTxt;
  if AIdSalvo > 0 then
  begin
    AbaTit := 'Destaque: ' + Trim(ATitulo);
    Chave := 'DESTAQUE_' + IntToStr(AIdSalvo);
  end
  else
  begin
    AbaTit := 'Novo Destaque';
    Chave := '';
  end;
  if GerenciadorAbas <> nil then
    GerenciadorAbas.AtualizarAbaDoForm(Self, AbaTit, Chave);
end;

procedure TFormCadDestaque.OnSvcCloseReq(AForce: Boolean);
begin
  if (csDestroying in ComponentState) or (not HandleAllocated) then Exit;
  PostMessage(Handle, WM_DEST_CLOSE_TAB, WPARAM(Ord(AForce)), 0);
end;

procedure TFormCadDestaque.CarregarListaSnippets;
begin
  if FInicializado and (FWebHost <> nil) and FWebHost.Ready then
    FWebHost.ExecuteScript('if(window.__destReloadSnippets){window.__destReloadSnippets();}');
end;

procedure TFormCadDestaque.IniciarNovoDestaque;
begin
  FIdDestaque := 0;
  FAlterado := False;
  FIgnorarCloseQuery := False;
  FTituloDraft := FormatDateTime('dddd dd.mm.yyyy', Now);
  FPregadorDraft := '';
  FDataIsoDraft := FormatDateTime('yyyy-mm-dd', Date);
  FDescricaoDraft := '';
  FArquivoTxtDraft := '';
  DestaquesCadService.AtualizarIdInstancia(FInstId, 0);

  if FInicializado and (FWebHost <> nil) and FWebHost.Ready then
    FWebHost.ExecuteScript('if(window.__destNewDoc){window.__destNewDoc();}');
end;

procedure TFormCadDestaque.CarregarDestaque(AIdDestaque: Integer);
begin
  FIdDestaque := AIdDestaque;
  FAlterado := False;
  FIgnorarCloseQuery := False;
  DestaquesCadService.PrecarregarDraftDoBanco(AIdDestaque,
    FTituloDraft, FPregadorDraft, FDataIsoDraft, FDescricaoDraft, FArquivoTxtDraft);
  DestaquesCadService.AtualizarIdInstancia(FInstId, AIdDestaque);

  if FInicializado and (FWebHost <> nil) and FWebHost.Ready then
    FWebHost.ExecuteScript(Format('if(window.__destReloadDoc){window.__destReloadDoc(%d);}', [AIdDestaque]));
end;

procedure TFormCadDestaque.DescartarAlteracoesSemConfirmar;
begin
  FIgnorarCloseQuery := True;
  FAlterado := False;
end;

procedure TFormCadDestaque.ProjetarLowerThirdOvl3;
var
  Payload: TGtTitlePayload;
  Tit, Preg, DescTxt: string;
begin
  Tit := Trim(FTituloDraft);
  Preg := Trim(FPregadorDraft);
  DescTxt := Trim(FDescricaoDraft);

  Payload := DefaultGtTitlePayload(gtkLowerThird);
  if Tit <> '' then
    Payload.Headline := Tit
  else
    Payload.Headline := 'Destaque do Culto';

  if Preg <> '' then
    Payload.Subhead := Preg
  else if DescTxt <> '' then
    Payload.Subhead := Copy(StringReplace(DescTxt, #13#10, ' ', [rfReplaceAll]), 1, 120)
  else
    Payload.Subhead := FormatDateTime('dd/mm/yyyy', Now);

  if ProjectionManager.AlternarTituloOverlayGT(3, Payload) then
  begin
    RegistrarHistoricoCulto('DESTAQUE', 'PROJETOU_DESTAQUE', Payload.Headline,
      Trim('Lower-Third Ovl 3 | ' + Payload.Subhead), DescTxt, FIdDestaque, Tit);
    if FInicializado and (FWebHost <> nil) and FWebHost.Ready then
      FWebHost.ExecuteScript('if(window.__destSetOvl3){window.__destSetOvl3(true);}');
  end;
end;

procedure TFormCadDestaque.btnAbrirNavegadorClick(Sender: TObject);
begin
  if FUrlAtual <> '' then
    ShellExecute(0, 'open', PChar(FUrlAtual), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormCadDestaque.btnAbrirPastaClick(Sender: TObject);
var
  Pasta: string;
begin
  Pasta := DestaquesCadService.ObterPastaDestaques;
  ForceDirectories(Pasta);
  ShellExecute(0, 'explore', PChar(Pasta), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormCadDestaque.btnRecarregarClick(Sender: TObject);
begin
  FInicializado := False;
  FInitAgendado := False;
  InicializarWebViewAgora;
end;

end.
