unit uFormDocumentosIgreja;

{==============================================================================
  Letras Utility - Modulo Documentos da Igreja
  Hospeda a interface moderna completa (Tabela de Passes, Tabela Diaconos e
  Envelopes) via Edge WebView2 nativo (uWebBrowserEngine) conectada ao servico
  Firebird 2.5 + Excel COM local (uDocumentosIgrejaService).
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ShellAPI,
  uWebIcons, uWebButton, uWebLabel, uWebPanel,
  uVMixContracts, uWebBrowserEngine, uDocumentosIgrejaService, uDocumentosIgrejaExcel;

const
  WM_DOC_INIT_WEBVIEW = WM_APP + 520;

type
  TFormDocumentosIgreja = class(TForm)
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
    FSubModuloInicial: string;
    FUrlAtual: string;

    procedure ConstruirInterface;
    procedure AgendarInicializacaoWebView;
    procedure InicializarWebViewAgora;
    procedure SincronizarBoundsWebView;
    procedure WMDocInitWebView(var Msg: TMessage); message WM_DOC_INIT_WEBVIEW;
    procedure CMShowingChanged(var Msg: TMessage); message CM_SHOWINGCHANGED;
    procedure FormShowHandler(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
    procedure FormDestroyHandler(Sender: TObject);
    procedure OnWebHostStateChanged(Sender: TObject);
    procedure OnTmrSyncTimer(Sender: TObject);
    procedure btnAbrirNavegadorClick(Sender: TObject);
    procedure btnAbrirPastaClick(Sender: TObject);
    procedure btnRecarregarClick(Sender: TObject);
    procedure MostrarFallback(const AMotivo: string);
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure AbrirSubModulo(const ASubModulo: string);
  end;

implementation

uses
  uWebDialog;

{ TFormDocumentosIgreja }

constructor TFormDocumentosIgreja.Create(AOwner: TComponent);
begin
  CreateNew(AOwner, 0);
end;

constructor TFormDocumentosIgreja.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Color := CLR_APP_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  FInitAgendado := False;
  FInicializado := False;
  FSyncTicks := 0;
  FSubModuloInicial := 'passes';
  FUrlAtual := '';
  FWebHost := nil;

  OnShow := FormShowHandler;
  OnResize := FormResizeHandler;
  OnDestroy := FormDestroyHandler;

  ConstruirInterface;
end;

procedure TFormDocumentosIgreja.ConstruirInterface;
begin
  FpnlHost := TPanel.Create(Self);
  FpnlHost.Parent := Self;
  FpnlHost.Align := alClient;
  FpnlHost.BevelOuter := bvNone;
  FpnlHost.Color := CLR_APP_BG;
  FpnlHost.ParentBackground := False;

  FlblCarregando := TWebLabel.Create(Self);
  FlblCarregando.Parent := FpnlHost;
  FlblCarregando.Align := alClient;
  FlblCarregando.Alignment := taCenter;
  FlblCarregando.Layout := tlCenter;
  FlblCarregando.LabelStyle := wlsMuted;
  FlblCarregando.Font.Size := 11;
  FlblCarregando.Font.Style := [fsBold];
  FlblCarregando.Caption := 'Carregando Documentos da Igreja (Tabela de Passes, Di'#225'conos e Envelopes)...';

  FpnlFallback := TWebPanel.Create(Self);
  FpnlFallback.Parent := Self;
  FpnlFallback.Align := alClient;
  FpnlFallback.PanelRole := wprCard;
  FpnlFallback.CornerRadius := 12;
  FpnlFallback.Visible := False;

  FlblFallbackTit := TWebLabel.Create(Self);
  FlblFallbackTit.Parent := FpnlFallback;
  FlblFallbackTit.LabelStyle := wlsTitle;
  FlblFallbackTit.Caption := 'Documentos da Igreja (Modo Navegador Externo)';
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
  FbtnAbrirNavegador.Caption := 'Abrir Documentos no Navegador';
  FbtnAbrirNavegador.SetBounds(36, 168, 250, 40);
  FbtnAbrirNavegador.OnClick := btnAbrirNavegadorClick;

  FbtnAbrirPasta := TWebButton.Create(Self);
  FbtnAbrirPasta.Parent := FpnlFallback;
  FbtnAbrirPasta.ButtonStyle := wbsSecondary;
  FbtnAbrirPasta.IconKind := wikFolder;
  FbtnAbrirPasta.Caption := 'Abrir Pasta DOCUMENTOS_IGREJA';
  FbtnAbrirPasta.SetBounds(298, 168, 250, 40);
  FbtnAbrirPasta.OnClick := btnAbrirPastaClick;

  FbtnRecarregar := TWebButton.Create(Self);
  FbtnRecarregar.Parent := FpnlFallback;
  FbtnRecarregar.ButtonStyle := wbsSuccess;
  FbtnRecarregar.IconKind := wikRefresh;
  FbtnRecarregar.Caption := 'Tentar Embutido Novamente';
  FbtnRecarregar.SetBounds(560, 168, 210, 40);
  FbtnRecarregar.OnClick := btnRecarregarClick;

  FTmrSync := TTimer.Create(Self);
  FTmrSync.Enabled := False;
  FTmrSync.Interval := 120;
  FTmrSync.OnTimer := OnTmrSyncTimer;
end;

procedure TFormDocumentosIgreja.MostrarFallback(const AMotivo: string);
begin
  if FTmrSync <> nil then FTmrSync.Enabled := False;
  FpnlHost.Visible := False;
  FlblFallbackDesc.Caption := AMotivo + #13#10 +
    'O servidor local de Documentos da Igreja est'#225' ativo e voc'#234' pode operar normalmente clicando abaixo.';
  FpnlFallback.Visible := True;
end;

procedure TFormDocumentosIgreja.AgendarInicializacaoWebView;
begin
  if FInicializado or FInitAgendado then Exit;
  if not HandleAllocated then HandleNeeded;
  if HandleAllocated then
  begin
    FInitAgendado := True;
    PostMessage(Handle, WM_DOC_INIT_WEBVIEW, 0, 0);
  end;
end;

procedure TFormDocumentosIgreja.WMDocInitWebView(var Msg: TMessage);
begin
  FInitAgendado := False;
  if (csDestroying in ComponentState) or FInicializado then Exit;

  { Aguarda o TTabSheet ficar efetivamente ativo/visivel com dimensoes reais antes de criar o HWND do WebView2 }
  if (not Showing) or (FpnlHost.ClientWidth < 80) or (FpnlHost.ClientHeight < 80) then
  begin
    FSyncTicks := 0;
    FTmrSync.Enabled := True;
    Exit;
  end;

  InicializarWebViewAgora;
end;

procedure TFormDocumentosIgreja.InicializarWebViewAgora;
var
  Erro: string;
  Cfg: TInputBrowserCfg;
begin
  if FInicializado or (csDestroying in ComponentState) then Exit;
  FInicializado := True;

  if not DocumentosIgrejaService.Iniciar(Erro) then
  begin
    MostrarFallback('Falha ao iniciar servidor local de Documentos da Igreja: ' + Erro);
    Exit;
  end;

  FUrlAtual := DocumentosIgrejaService.ObterUrlInicial(FSubModuloInicial);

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
  Cfg.Width := 1;   // Width=1 e Height=0 garante 100% da area e Zoom 1.0 nativo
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
    FWebHost.HostPanel.Color := CLR_APP_BG;

  // Garante sincronizacao de bounds assim que o controller assincrono concluir
  FSyncTicks := 0;
  FTmrSync.Enabled := True;
end;

procedure TFormDocumentosIgreja.SincronizarBoundsWebView;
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

procedure TFormDocumentosIgreja.OnWebHostStateChanged(Sender: TObject);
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

procedure TFormDocumentosIgreja.OnTmrSyncTimer(Sender: TObject);
begin
  if csDestroying in ComponentState then
  begin
    FTmrSync.Enabled := False;
    Exit;
  end;

  Inc(FSyncTicks);

  // Caso ainda nao tenha inicializado por aguardar o TabSheet ficar visivel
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

procedure TFormDocumentosIgreja.CMShowingChanged(var Msg: TMessage);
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

procedure TFormDocumentosIgreja.FormShowHandler(Sender: TObject);
begin
  if not FInicializado then
    AgendarInicializacaoWebView
  else
    SincronizarBoundsWebView;
end;

procedure TFormDocumentosIgreja.FormResizeHandler(Sender: TObject);
begin
  if (not FInicializado) and Showing and (FpnlHost.ClientWidth >= 80) and (FpnlHost.ClientHeight >= 80) then
    AgendarInicializacaoWebView
  else
    SincronizarBoundsWebView;
end;

procedure TFormDocumentosIgreja.FormDestroyHandler(Sender: TObject);
begin
  if FTmrSync <> nil then
    FTmrSync.Enabled := False;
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

procedure TFormDocumentosIgreja.AbrirSubModulo(const ASubModulo: string);
begin
  FSubModuloInicial := LowerCase(Trim(ASubModulo));
  if FSubModuloInicial = '' then FSubModuloInicial := 'passes';
  if FInicializado and DocumentosIgrejaService.Running then
  begin
    FUrlAtual := DocumentosIgrejaService.ObterUrlInicial(FSubModuloInicial);
    if (FWebHost <> nil) and FWebHost.Active then
      FWebHost.Navigate(FUrlAtual);
  end;
end;

procedure TFormDocumentosIgreja.btnAbrirNavegadorClick(Sender: TObject);
begin
  if FUrlAtual <> '' then
    ShellExecute(0, 'open', PChar(FUrlAtual), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormDocumentosIgreja.btnAbrirPastaClick(Sender: TObject);
var
  Pasta: string;
begin
  Pasta := ObterPastaDocumentosIgreja;
  ForceDirectories(Pasta);
  ShellExecute(0, 'open', PChar(Pasta), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormDocumentosIgreja.btnRecarregarClick(Sender: TObject);
begin
  FInicializado := False;
  FInitAgendado := False;
  InicializarWebViewAgora;
end;

end.
