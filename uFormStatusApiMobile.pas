unit uFormStatusApiMobile;

{==============================================================================
  Letras Utility - Monitor da API Mobile & Ponte LAN (Estilo 1: Modern SaaS Clean)
  Construido 100% com componentes oficiais LetrasWebSaaS (TWebPanel, TWebButton,
  TWebLabel) e pintura double-buffered para status em tempo real sem flicker:
    - Cabecalho branco com LED de status, badge semafórico e botoes de controle
    - 4 Cards KPI (Processo Node, Celulares WS, Firebird 2.5, Ponte Telao 8088)
    - Coluna Esquerda: IPs da Rede LAN, Status Ao Vivo do Telao e Acoes Rapidas
    - Coluna Direita: Feed Cronologico em Tempo Real dos Comandos do Celular
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Clipbrd, ShellAPI, Math,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebDialog,
  uApiMobileService;

type
  TFormStatusApiMobile = class(TForm)
  private
    FSnap: TApiMobileDiagSnapshot;
    FTmrPoll: TTimer;
    FMostrandoLogBruto: Boolean;

    // 1. Header
    FpnlHeader: TWebPanel;
    FpbStatusDot: TPaintBox;
    FlblTitulo: TWebLabel;
    FlblSub: TWebLabel;
    FpbStatusPill: TPaintBox;
    FbtnIniciar: TWebButton;
    FbtnWebToggle: TWebButton;
    FbtnReiniciar: TWebButton;
    FbtnParar: TWebButton;
    FbtnFirewall: TWebButton;

    // 2. 4 KPI Cards
    FpnlKpiStrip: TWebPanel;
    FkpiCards: array[1..4] of TWebPanel;
    FkpiTit: array[1..4] of TWebLabel;
    FkpiVal: array[1..4] of TWebLabel;
    FkpiSub: array[1..4] of TWebLabel;

    // 3. Corpo 2 Colunas (Esquerda: Rede LAN + Telao | Direita: Log Tempo Real)
    FpnlCorpo: TWebPanel;
    FpnlLeftCard: TWebPanel;
    FlblLanTit: TWebLabel;
    FpbLanBox: TPaintBox;
    FlblTelaoTit: TWebLabel;
    FpbTelaoBox: TPaintBox;
    FbtnCopiarUrlWeb: TWebButton;
    FbtnAbrirWeb: TWebButton;
    FbtnCopiarIp: TWebButton;
    FbtnTestarPing: TWebButton;
    FbtnAbrirHealth: TWebButton;
    FbtnVerLogNode: TWebButton;

    FpnlRightCard: TWebPanel;
    FlblFeedTit: TWebLabel;
    FlblFeedHint: TWebLabel;
    FbtnAtualizarAgora: TWebButton;
    FlbLogs: TListBox;
    FmmoLogBruto: TMemo;

    procedure ConstruirInterface;
    procedure AjustarLayout;
    procedure AplicarSnapshotNaUI;
    procedure WMApiMobileStatus(var Msg: TMessage); message WM_API_MOBILE_STATUS;
    procedure OnTimerPoll(Sender: TObject);
    procedure OnFormResize(Sender: TObject);

    procedure pbStatusDotPaint(Sender: TObject);
    procedure pbStatusPillPaint(Sender: TObject);
    procedure pbLanBoxPaint(Sender: TObject);
    procedure pbTelaoBoxPaint(Sender: TObject);
    procedure lbLogsDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);

    procedure btnIniciarClick(Sender: TObject);
    procedure btnWebToggleClick(Sender: TObject);
    procedure btnReiniciarClick(Sender: TObject);
    procedure btnPararClick(Sender: TObject);
    procedure btnFirewallClick(Sender: TObject);
    procedure btnCopiarUrlWebClick(Sender: TObject);
    procedure btnAbrirWebClick(Sender: TObject);
    procedure btnCopiarIpClick(Sender: TObject);
    procedure btnTestarPingClick(Sender: TObject);
    procedure btnAbrirHealthClick(Sender: TObject);
    procedure btnVerLogNodeClick(Sender: TObject);
    procedure btnAtualizarAgoraClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    procedure AtualizarAgora;
  end;

var
  FormStatusApiMobile: TFormStatusApiMobile;

implementation

uses
  uFormPrincipal;

const
  CLR_API_EMERALD = $00699605; // #059669
  CLR_API_EMER_BG = $00E5FCD1; // #D1FAE5
  CLR_API_AMBER   = $000677D9; // #D97706
  CLR_API_AMB_BG  = $00C7F3FE; // #FEF3C7
  CLR_API_RED     = $002626DC; // #DC2626
  CLR_API_RED_BG  = $00E2E2FE; // #FEE2E2
  CLR_API_BLUE    = $00EB6325; // #2563EB
  CLR_API_BLUE_BG = $00FEE2DB; // #DBEAFE
  CLR_API_INDIGO  = $00E5464F; // #4F46E5

function ModuloBadgeDeAcao(const AAct: string; out ABg, AFg: TColor): string;
var
  U: string;
begin
  U := UpperCase(AAct);
  if Pos('HINO', U) > 0 then
  begin
    Result := 'HINO';
    ABg := CLR_API_BLUE_BG;
    AFg := CLR_API_BLUE;
  end
  else if (Pos('BIBLIA', U) > 0) or (Pos('WMB', U) > 0) then
  begin
    Result := 'BIBLIA/WMB';
    ABg := CLR_API_EMER_BG;
    AFg := CLR_API_EMERALD;
  end
  else if (Pos('MATERIA', U) > 0) or (Pos('VMIX', U) > 0) or (U = 'CUT') or
          (U = 'TAKE_FADE') or (U = 'FTB') or (Pos('OVERLAY', U) > 0) or
          (Pos('GT_', U) > 0) or (Pos('PTZ', U) > 0) or (Pos('SELECT_', U) > 0) then
  begin
    Result := 'VMIX';
    ABg := $00FFF2EE;
    AFg := CLR_API_INDIGO;
  end
  else if Pos('IMG_', U) > 0 then
  begin
    Result := 'IMAGEM';
    ABg := CLR_API_AMB_BG;
    AFg := CLR_API_AMBER;
  end
  else if Pos('AGENDA', U) > 0 then
  begin
    Result := 'AGENDA';
    ABg := CLR_API_EMER_BG;
    AFg := CLR_API_EMERALD;
  end
  else if Pos('MODULO', U) > 0 then
  begin
    Result := 'ABA';
    ABg := $00F1F5F9;
    AFg := CLR_TXT_CORPO;
  end
  else if Pos('DB_REFRESH', U) > 0 then
  begin
    Result := 'SYNC DB';
    ABg := CLR_API_BLUE_BG;
    AFg := CLR_API_BLUE;
  end
  else
  begin
    Result := 'TELAO';
    ABg := CLR_API_RED_BG;
    AFg := CLR_API_RED;
  end;
end;

{ TFormStatusApiMobile }

constructor TFormStatusApiMobile.Create(AOwner: TComponent);
begin
  CreateNew(AOwner, 0);
end;

constructor TFormStatusApiMobile.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Color := CLR_APP_BG;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  DoubleBuffered := True;
  FMostrandoLogBruto := False;
  Finalize(FSnap);
  FillChar(FSnap, SizeOf(FSnap), 0);
  FSnap.Estado := amsOffline;
  FSnap.ServerPort := 3001;
  FSnap.WebPort := 3002;

  ConstruirInterface;
  OnResize := OnFormResize;

  FTmrPoll := TTimer.Create(Self);
  FTmrPoll.Interval := 1200;
  FTmrPoll.OnTimer := OnTimerPoll;
  FTmrPoll.Enabled := True;

  if ApiMobileServiceAtivo then
  begin
    ApiMobileService.ObterSnapshot(FSnap);
    AplicarSnapshotNaUI;
    AtualizarAgora;
  end;
end;

destructor TFormStatusApiMobile.Destroy;
begin
  if FTmrPoll <> nil then
    FTmrPoll.Enabled := False;
  inherited Destroy;
end;

procedure TFormStatusApiMobile.ConstruirInterface;
const
  KPI_ACCENTS: array[1..4] of TColor = (
    CLR_API_EMERALD, CLR_API_BLUE, CLR_API_INDIGO, CLR_API_AMBER
  );
  KPI_TITS: array[1..4] of string = (
    'PROCESSO NODE',
    'CLIENTES (MOBILE / WEB)',
    'FIREBIRD 2.5 (3050)',
    'PONTE TEL'#195'O (8088)'
  );
var
  I: Integer;
begin
  { --- 1. CABECALHO ESTILO 1 (BRANCO MODERNO) --- }
  FpnlHeader := TWebPanel.Create(Self);
  FpnlHeader.Parent := Self;
  FpnlHeader.PanelRole := wprHeader;
  FpnlHeader.Align := alTop;
  FpnlHeader.Height := 68;

  FpbStatusDot := TPaintBox.Create(Self);
  FpbStatusDot.Parent := FpnlHeader;
  FpbStatusDot.SetBounds(18, 25, 18, 18);
  FpbStatusDot.OnPaint := pbStatusDotPaint;

  FlblTitulo := TWebLabel.Create(Self);
  FlblTitulo.Parent := FpnlHeader;
  FlblTitulo.AutoSize := True;
  FlblTitulo.Font.Name := ObterNomeFonte;
  FlblTitulo.Font.Size := 13;
  FlblTitulo.Font.Style := [fsBold];
  FlblTitulo.Font.Color := CLR_TXT_TITULO;
  FlblTitulo.Caption := 'Monitor da API Mobile & Web LAN';
  FlblTitulo.Left := 44;
  FlblTitulo.Top := 12;

  FlblSub := TWebLabel.Create(Self);
  FlblSub.Parent := FpnlHeader;
  FlblSub.AutoSize := True;
  FlblSub.Font.Name := ObterNomeFonte;
  FlblSub.Font.Size := 8;
  FlblSub.Font.Color := CLR_TXT_MUTED;
  FlblSub.Caption := 'API Mobile (:3001) ' + #149 + ' Web App (:3002) ' + #149 + ' Firebird 2.5 ' + #149 + ' Bridge Desktop 8088';
  FlblSub.Left := 44;
  FlblSub.Top := 38;

  FpbStatusPill := TPaintBox.Create(Self);
  FpbStatusPill.Parent := FpnlHeader;
  FpbStatusPill.SetBounds(348, 15, 154, 24);
  FpbStatusPill.OnPaint := pbStatusPillPaint;

  FbtnIniciar := TWebButton.Create(Self);
  FbtnIniciar.Parent := FpnlHeader;
  FbtnIniciar.ButtonStyle := wbsSuccess;
  FbtnIniciar.CornerRadius := 8;
  FbtnIniciar.Caption := 'Iniciar';
  FbtnIniciar.IconKind := wikPlayMedia;
  FbtnIniciar.IconStyle := wisDuotone;
  FbtnIniciar.OnClick := btnIniciarClick;

  FbtnWebToggle := TWebButton.Create(Self);
  FbtnWebToggle.Parent := FpnlHeader;
  FbtnWebToggle.ButtonStyle := wbsPrimary;
  FbtnWebToggle.CornerRadius := 8;
  FbtnWebToggle.Caption := 'Ligar Web';
  FbtnWebToggle.OnClick := btnWebToggleClick;

  FbtnReiniciar := TWebButton.Create(Self);
  FbtnReiniciar.Parent := FpnlHeader;
  FbtnReiniciar.ButtonStyle := wbsPrimary;
  FbtnReiniciar.CornerRadius := 8;
  FbtnReiniciar.Caption := 'Reiniciar';
  FbtnReiniciar.IconKind := wikRefresh;
  FbtnReiniciar.IconStyle := wisDuotone;
  FbtnReiniciar.OnClick := btnReiniciarClick;

  FbtnParar := TWebButton.Create(Self);
  FbtnParar.Parent := FpnlHeader;
  FbtnParar.ButtonStyle := wbsDanger;
  FbtnParar.CornerRadius := 8;
  FbtnParar.Caption := 'Parar';
  FbtnParar.IconKind := wikStopSquare;
  FbtnParar.IconStyle := wisDuotone;
  FbtnParar.OnClick := btnPararClick;

  FbtnFirewall := TWebButton.Create(Self);
  FbtnFirewall.Parent := FpnlHeader;
  FbtnFirewall.ButtonStyle := wbsSecondary;
  FbtnFirewall.CornerRadius := 8;
  FbtnFirewall.Caption := 'Firewall';
  FbtnFirewall.OnClick := btnFirewallClick;

  { --- 2. FAIXA DOS 4 CARDS KPI --- }
  FpnlKpiStrip := TWebPanel.Create(Self);
  FpnlKpiStrip.Parent := Self;
  FpnlKpiStrip.PanelRole := wprCockpitCanvas;
  FpnlKpiStrip.Align := alTop;
  FpnlKpiStrip.Height := 104;

  for I := 1 to 4 do
  begin
    FkpiCards[I] := TWebPanel.Create(Self);
    FkpiCards[I].Parent := FpnlKpiStrip;
    FkpiCards[I].PanelRole := wprKpiCard;
    FkpiCards[I].AccentColor := KPI_ACCENTS[I];
    FkpiCards[I].CornerRadius := 10;

    FkpiTit[I] := TWebLabel.Create(Self);
    FkpiTit[I].Parent := FkpiCards[I];
    FkpiTit[I].AutoSize := False;
    FkpiTit[I].Font.Name := ObterNomeFonte;
    FkpiTit[I].Font.Size := 8;
    FkpiTit[I].Font.Style := [fsBold];
    FkpiTit[I].Font.Color := CLR_TXT_MUTED;
    FkpiTit[I].Caption := KPI_TITS[I];

    FkpiVal[I] := TWebLabel.Create(Self);
    FkpiVal[I].Parent := FkpiCards[I];
    FkpiVal[I].AutoSize := False;
    FkpiVal[I].Font.Name := ObterNomeFonte;
    FkpiVal[I].Font.Size := 15;
    FkpiVal[I].Font.Style := [fsBold];
    FkpiVal[I].Font.Color := CLR_TXT_TITULO;
    FkpiVal[I].Caption := '-';

    FkpiSub[I] := TWebLabel.Create(Self);
    FkpiSub[I].Parent := FkpiCards[I];
    FkpiSub[I].AutoSize := False;
    FkpiSub[I].Font.Name := ObterNomeFonte;
    FkpiSub[I].Font.Size := 8;
    FkpiSub[I].Font.Color := CLR_TXT_MUTED;
    FkpiSub[I].Caption := 'Aguardando telemetria...';
  end;

  { --- 3. CORPO PRINCIPAL (2 COLUNAS) --- }
  FpnlCorpo := TWebPanel.Create(Self);
  FpnlCorpo.Parent := Self;
  FpnlCorpo.PanelRole := wprCockpitCanvas;
  FpnlCorpo.Align := alClient;

  { Coluna Esquerda: Rede LAN + Status Telao + Acoes }
  FpnlLeftCard := TWebPanel.Create(Self);
  FpnlLeftCard.Parent := FpnlCorpo;
  FpnlLeftCard.PanelRole := wprCard;
  FpnlLeftCard.CornerRadius := 12;

  FlblLanTit := TWebLabel.Create(Self);
  FlblLanTit.Parent := FpnlLeftCard;
  FlblLanTit.Font.Name := ObterNomeFonte;
  FlblLanTit.Font.Size := 8;
  FlblLanTit.Font.Style := [fsBold];
  FlblLanTit.Font.Color := CLR_TXT_MUTED;
  FlblLanTit.Caption := 'ACESSO NA REDE LOCAL (LAN)';

  FpbLanBox := TPaintBox.Create(Self);
  FpbLanBox.Parent := FpnlLeftCard;
  FpbLanBox.OnPaint := pbLanBoxPaint;

  FlblTelaoTit := TWebLabel.Create(Self);
  FlblTelaoTit.Parent := FpnlLeftCard;
  FlblTelaoTit.Font.Name := ObterNomeFonte;
  FlblTelaoTit.Font.Size := 8;
  FlblTelaoTit.Font.Style := [fsBold];
  FlblTelaoTit.Font.Color := CLR_TXT_MUTED;
  FlblTelaoTit.Caption := 'ESTADO AO VIVO DO DESKTOP / TEL'#195'O';

  FpbTelaoBox := TPaintBox.Create(Self);
  FpbTelaoBox.Parent := FpnlLeftCard;
  FpbTelaoBox.OnPaint := pbTelaoBoxPaint;

  FbtnCopiarUrlWeb := TWebButton.Create(Self);
  FbtnCopiarUrlWeb.Parent := FpnlLeftCard;
  FbtnCopiarUrlWeb.ButtonStyle := wbsSuccess;
  FbtnCopiarUrlWeb.CornerRadius := 8;
  FbtnCopiarUrlWeb.Caption := 'Copiar URL Web';
  FbtnCopiarUrlWeb.OnClick := btnCopiarUrlWebClick;

  FbtnAbrirWeb := TWebButton.Create(Self);
  FbtnAbrirWeb.Parent := FpnlLeftCard;
  FbtnAbrirWeb.ButtonStyle := wbsPrimary;
  FbtnAbrirWeb.CornerRadius := 8;
  FbtnAbrirWeb.Caption := 'Abrir Web';
  FbtnAbrirWeb.OnClick := btnAbrirWebClick;

  FbtnCopiarIp := TWebButton.Create(Self);
  FbtnCopiarIp.Parent := FpnlLeftCard;
  FbtnCopiarIp.ButtonStyle := wbsSecondary;
  FbtnCopiarIp.CornerRadius := 8;
  FbtnCopiarIp.Caption := 'Copiar IP API';
  FbtnCopiarIp.OnClick := btnCopiarIpClick;

  FbtnTestarPing := TWebButton.Create(Self);
  FbtnTestarPing.Parent := FpnlLeftCard;
  FbtnTestarPing.ButtonStyle := wbsSecondary;
  FbtnTestarPing.CornerRadius := 8;
  FbtnTestarPing.Caption := 'Testar Ping';
  FbtnTestarPing.OnClick := btnTestarPingClick;

  FbtnAbrirHealth := TWebButton.Create(Self);
  FbtnAbrirHealth.Parent := FpnlLeftCard;
  FbtnAbrirHealth.ButtonStyle := wbsSecondary;
  FbtnAbrirHealth.CornerRadius := 8;
  FbtnAbrirHealth.Caption := 'Abrir /api/health';
  FbtnAbrirHealth.OnClick := btnAbrirHealthClick;

  FbtnVerLogNode := TWebButton.Create(Self);
  FbtnVerLogNode.Parent := FpnlLeftCard;
  FbtnVerLogNode.ButtonStyle := wbsSecondary;
  FbtnVerLogNode.CornerRadius := 8;
  FbtnVerLogNode.Caption := 'Log Node.js';
  FbtnVerLogNode.OnClick := btnVerLogNodeClick;

  { Coluna Direita: Execucao em Tempo Real (Comandos do Celular / Web) }
  FpnlRightCard := TWebPanel.Create(Self);
  FpnlRightCard.Parent := FpnlCorpo;
  FpnlRightCard.PanelRole := wprCard;
  FpnlRightCard.CornerRadius := 12;

  FlblFeedTit := TWebLabel.Create(Self);
  FlblFeedTit.Parent := FpnlRightCard;
  FlblFeedTit.Font.Name := ObterNomeFonte;
  FlblFeedTit.Font.Size := 8;
  FlblFeedTit.Font.Style := [fsBold];
  FlblFeedTit.Font.Color := CLR_TXT_MUTED;
  FlblFeedTit.Caption := 'EXECU'#199#195'O EM TEMPO REAL (COMANDOS MOBILE / WEB)';

  FlblFeedHint := TWebLabel.Create(Self);
  FlblFeedHint.Parent := FpnlRightCard;
  FlblFeedHint.Font.Name := ObterNomeFonte;
  FlblFeedHint.Font.Size := 8;
  FlblFeedHint.Font.Color := CLR_TXT_MUTED;
  FlblFeedHint.Caption := 'Auto-refresh 1.2s';

  FbtnAtualizarAgora := TWebButton.Create(Self);
  FbtnAtualizarAgora.Parent := FpnlRightCard;
  FbtnAtualizarAgora.ButtonStyle := wbsSecondary;
  FbtnAtualizarAgora.CornerRadius := 7;
  FbtnAtualizarAgora.Caption := 'Atualizar';
  FbtnAtualizarAgora.OnClick := btnAtualizarAgoraClick;

  FlbLogs := TListBox.Create(Self);
  FlbLogs.Parent := FpnlRightCard;
  FlbLogs.BorderStyle := bsNone;
  FlbLogs.Color := CLR_CARD_BG;
  FlbLogs.Style := lbOwnerDrawFixed;
  FlbLogs.ItemHeight := 42;
  FlbLogs.OnDrawItem := lbLogsDrawItem;

  FmmoLogBruto := TMemo.Create(Self);
  FmmoLogBruto.Parent := FpnlRightCard;
  FmmoLogBruto.BorderStyle := bsNone;
  FmmoLogBruto.ReadOnly := True;
  FmmoLogBruto.ScrollBars := ssVertical;
  FmmoLogBruto.Color := RGB(15, 23, 42);
  FmmoLogBruto.Font.Name := 'Consolas';
  FmmoLogBruto.Font.Size := 9;
  FmmoLogBruto.Font.Color := RGB(226, 232, 240);
  FmmoLogBruto.Visible := False;
end;

procedure TFormStatusApiMobile.AjustarLayout;
var
  W, H, Gap, AreaW, CardW, Rem, I, X, LeftW, RightW, BtnW, BotY: Integer;
begin
  W := ClientWidth;
  if W < 400 then Exit;

  { Header buttons aligned right }
  X := FpnlHeader.ClientWidth - 16;
  FbtnFirewall.SetBounds(X - 88, 17, 88, 34);    Dec(X, 96);
  FbtnParar.SetBounds(X - 82, 17, 82, 34);       Dec(X, 90);
  FbtnReiniciar.SetBounds(X - 96, 17, 96, 34);   Dec(X, 104);
  FbtnWebToggle.SetBounds(X - 102, 17, 102, 34); Dec(X, 110);
  FbtnIniciar.SetBounds(X - 86, 17, 86, 34);

  if FlblTitulo <> nil then
    FpbStatusPill.Left := FlblTitulo.Left + FlblTitulo.Width + 14;

  { 4 KPI Cards }
  Gap := 12;
  AreaW := FpnlKpiStrip.ClientWidth - 32;
  CardW := (AreaW - (Gap * 3)) div 4;
  if CardW < 150 then CardW := 150;
  Rem := AreaW - ((CardW * 4) + (Gap * 3));
  if Rem < 0 then Rem := 0;

  for I := 1 to 4 do
  begin
    if I < 4 then
      FkpiCards[I].SetBounds(16 + (I - 1) * (CardW + Gap), 10, CardW, FpnlKpiStrip.ClientHeight - 16)
    else
      FkpiCards[I].SetBounds(16 + (I - 1) * (CardW + Gap), 10, CardW + Rem, FpnlKpiStrip.ClientHeight - 16);

    FkpiTit[I].SetBounds(14, 10, FkpiCards[I].Width - 28, 16);
    FkpiVal[I].SetBounds(14, 29, FkpiCards[I].Width - 28, 26);
    FkpiSub[I].SetBounds(14, FkpiCards[I].Height - 22, FkpiCards[I].Width - 28, 16);
  end;

  { Main 2-column body }
  H := FpnlCorpo.ClientHeight;
  if H < 180 then H := 180;
  LeftW := Max(300, Round((FpnlCorpo.ClientWidth - 44) * 0.36));
  if LeftW > 420 then LeftW := 420;
  RightW := Max(260, FpnlCorpo.ClientWidth - 44 - LeftW);

  FpnlLeftCard.SetBounds(16, 4, LeftW, H - 20);
  FpnlRightCard.SetBounds(16 + LeftW + 12, 4, RightW, H - 20);

  { Inside Left Card }
  FlblLanTit.SetBounds(16, 14, LeftW - 32, 16);
  FpbLanBox.SetBounds(16, 36, LeftW - 32, 134);

  FlblTelaoTit.SetBounds(16, 182, LeftW - 32, 16);
  BotY := FpnlLeftCard.Height - 124;
  if BotY < 268 then BotY := 268;
  FpbTelaoBox.SetBounds(16, 204, LeftW - 32, Max(58, BotY - 214));

  BtnW := (LeftW - 40) div 2;
  FbtnCopiarUrlWeb.SetBounds(16, FpnlLeftCard.Height - 118, BtnW, 32);
  FbtnAbrirWeb.SetBounds(16 + BtnW + 8, FpnlLeftCard.Height - 118, BtnW, 32);
  FbtnCopiarIp.SetBounds(16, FpnlLeftCard.Height - 80, BtnW, 32);
  FbtnTestarPing.SetBounds(16 + BtnW + 8, FpnlLeftCard.Height - 80, BtnW, 32);
  FbtnAbrirHealth.SetBounds(16, FpnlLeftCard.Height - 42, BtnW, 32);
  FbtnVerLogNode.SetBounds(16 + BtnW + 8, FpnlLeftCard.Height - 42, BtnW, 32);

  { Inside Right Card }
  FlblFeedTit.SetBounds(16, 16, RightW - 190, 16);
  FbtnAtualizarAgora.SetBounds(RightW - 96, 10, 80, 28);
  FlblFeedHint.SetBounds(RightW - 210, 16, 106, 16);

  FlbLogs.SetBounds(14, 44, RightW - 28, FpnlRightCard.Height - 58);
  FmmoLogBruto.SetBounds(14, 44, RightW - 28, FpnlRightCard.Height - 58);
end;

procedure TFormStatusApiMobile.OnFormResize(Sender: TObject);
begin
  AjustarLayout;
end;

procedure TFormStatusApiMobile.AplicarSnapshotNaUI;
var
  I: Integer;
  ModoStr: string;
begin
  { Atualiza botoes de servico }
  FbtnIniciar.Enabled := (FSnap.Estado = amsOffline) or (FSnap.Estado = amsErro);
  FbtnParar.Enabled   := (FSnap.Estado = amsOnline) or (FSnap.Estado = amsIniciando);
  FbtnReiniciar.Enabled := True;

  if FSnap.WebRunning then
  begin
    FbtnWebToggle.Caption := 'Parar Web';
    FbtnWebToggle.ButtonStyle := wbsSecondary;
  end
  else
  begin
    FbtnWebToggle.Caption := 'Ligar Web';
    FbtnWebToggle.ButtonStyle := wbsPrimary;
  end;
  FbtnWebToggle.Enabled := (FSnap.Estado <> amsIniciando);
  FbtnAbrirWeb.Enabled := (FSnap.Estado = amsOnline) and FSnap.WebRunning;
  FbtnCopiarUrlWeb.Enabled := (FSnap.Estado = amsOnline) and (FSnap.PrimaryLanIp <> '');

  { Card 1: Processo Node }
  if FSnap.Estado = amsOnline then
  begin
    if FSnap.IniciadoPeloDesktop then ModoStr := 'Segundo plano' else ModoStr := 'Externo';
    FkpiVal[1].Caption := Format('PID %d', [FSnap.Pid]);
    FkpiSub[1].Caption := Format('%s %s %s MB %s %s',
      [FormatarUptimeSeg(FSnap.UptimeSec), #149, FSnap.RssMB, #149, ModoStr]);
    FkpiCards[1].AccentColor := CLR_API_EMERALD;
  end
  else if FSnap.Estado = amsIniciando then
  begin
    FkpiVal[1].Caption := 'Iniciando...';
    FkpiSub[1].Caption := Format('PID %d %s carregando Fastify...', [FSnap.Pid, #149]);
    FkpiCards[1].AccentColor := CLR_API_AMBER;
  end
  else
  begin
    FkpiVal[1].Caption := 'Parado';
    if FSnap.UltimoErro <> '' then
      FkpiSub[1].Caption := Copy(FSnap.UltimoErro, 1, 56)
    else
      FkpiSub[1].Caption := 'Clique em "Iniciar" acima';
    FkpiCards[1].AccentColor := CLR_API_RED;
  end;

  { Card 2: Clientes Mobile / Web WebSocket }
  if FSnap.Estado = amsOnline then
  begin
    FkpiVal[2].Caption := Format('%d conectado(s)', [FSnap.WsClients]);
    if FSnap.WebRunning then
      FkpiSub[2].Caption := Format('Mobile: %d %s Web: %d (Web :%d ON)',
        [FSnap.WsMobileClients, #149, FSnap.WsWebClients, FSnap.WebPort])
    else
      FkpiSub[2].Caption := Format('Mobile: %d %s Web: %d (Web OFF)',
        [FSnap.WsMobileClients, #149, FSnap.WsWebClients]);
  end
  else
  begin
    FkpiVal[2].Caption := '0 conectados';
    FkpiSub[2].Caption := 'Aguardando API ficar online';
  end;

  { Card 3: Firebird 2.5 }
  if (FSnap.Estado = amsOnline) and FSnap.FirebirdOnline then
  begin
    FkpiVal[3].Caption := Format('%d ms (OK)', [FSnap.FirebirdLatencyMs]);
    FkpiSub[3].Caption := FSnap.FirebirdTarget + ' ' + #149 + ' LETRAS.FDB';
    FkpiCards[3].AccentColor := CLR_API_INDIGO;
  end
  else if FSnap.Estado = amsOnline then
  begin
    FkpiVal[3].Caption := 'Erro DB';
    FkpiSub[3].Caption := Copy(FSnap.FirebirdError, 1, 48);
    FkpiCards[3].AccentColor := CLR_API_RED;
  end
  else
  begin
    FkpiVal[3].Caption := 'Sem leitura';
    FkpiSub[3].Caption := '127.0.0.1:3050';
    FkpiCards[3].AccentColor := CLR_TXT_MUTED;
  end;

  { Card 4: Ponte Telao 8088 }
  if FSnap.Estado = amsOnline then
  begin
    if FSnap.DesktopBridgeOnline then
      FkpiVal[4].Caption := 'Ativa (OK)'
    else
      FkpiVal[4].Caption := 'Porta 8088 Off';
    FkpiSub[4].Caption := Format('%d OK / %d erro(s)',
      [Max(0, FSnap.TotalDispatched - FSnap.TotalFailed), FSnap.TotalFailed]);
    if FSnap.DesktopBridgeOnline then
      FkpiCards[4].AccentColor := CLR_API_EMERALD
    else
      FkpiCards[4].AccentColor := CLR_API_RED;
  end
  else
  begin
    FkpiVal[4].Caption := 'Aguardando API';
    FkpiSub[4].Caption := 'http://127.0.0.1:8088';
    FkpiCards[4].AccentColor := CLR_API_AMBER;
  end;

  { Feed de comandos em tempo real }
  FlbLogs.Items.BeginUpdate;
  try
    FlbLogs.Items.Clear;
    if Length(FSnap.RecentLogs) = 0 then
      FlbLogs.Items.Add('EMPTY')
    else
      for I := 0 to High(FSnap.RecentLogs) do
        FlbLogs.Items.Add(IntToStr(I));
  finally
    FlbLogs.Items.EndUpdate;
  end;

  if FMostrandoLogBruto and ApiMobileServiceAtivo then
    FmmoLogBruto.Text := ApiMobileService.LerUltimasLinhasLogNode(60);

  if FSnap.AtualizadoEm > 0 then
    FlblFeedHint.Caption := 'Atualizado ' + FormatDateTime('hh:nn:ss', FSnap.AtualizadoEm);

  FpbStatusDot.Invalidate;
  FpbStatusPill.Invalidate;
  FpbLanBox.Invalidate;
  FpbTelaoBox.Invalidate;
  FlbLogs.Invalidate;
end;

procedure TFormStatusApiMobile.WMApiMobileStatus(var Msg: TMessage);
begin
  if not ApiMobileServiceAtivo then Exit;
  ApiMobileService.ObterSnapshot(FSnap);
  AplicarSnapshotNaUI;
end;

procedure TFormStatusApiMobile.AtualizarAgora;
var
  MainHwnd: HWND;
begin
  if not ApiMobileServiceAtivo then Exit;
  MainHwnd := 0;
  if (FormPrincipal <> nil) and FormPrincipal.HandleAllocated then
    MainHwnd := FormPrincipal.Handle;
  if HandleAllocated then
    ApiMobileService.SolicitarSondagemAsync(Handle, MainHwnd)
  else if MainHwnd <> 0 then
    ApiMobileService.SolicitarSondagemAsync(MainHwnd, 0);
end;

procedure TFormStatusApiMobile.OnTimerPoll(Sender: TObject);
begin
  if Visible then
    AtualizarAgora;
end;

procedure TFormStatusApiMobile.pbStatusDotPaint(Sender: TObject);
var
  C: TCanvas;
  Fg, Halo: TColor;
begin
  C := FpbStatusDot.Canvas;
  C.Brush.Color := CLR_CARD_BG;
  C.FillRect(FpbStatusDot.ClientRect);
  case FSnap.Estado of
    amsOnline:    begin Fg := CLR_API_EMERALD; Halo := CLR_API_EMER_BG; end;
    amsIniciando: begin Fg := CLR_API_AMBER;   Halo := CLR_API_AMB_BG; end;
  else
    begin Fg := CLR_API_RED; Halo := CLR_API_RED_BG; end;
  end;
  DrawSmoothRoundRect(C, Rect(1, 1, 17, 17), 8, Halo, clNone, 0);
  DrawSmoothRoundRect(C, Rect(4, 4, 14, 14), 5, Fg, clNone, 0);
end;

procedure TFormStatusApiMobile.pbStatusPillPaint(Sender: TObject);
var
  C: TCanvas;
  Bg, Bord, Txt: TColor;
  CaptionTxt: string;
  R: TRect;
begin
  C := FpbStatusPill.Canvas;
  R := FpbStatusPill.ClientRect;
  C.Brush.Color := CLR_CARD_BG;
  C.FillRect(R);
  case FSnap.Estado of
    amsOnline:
      begin
        Bg := CLR_API_EMER_BG; Bord := CLR_API_EMERALD; Txt := CLR_API_EMERALD;
        if FSnap.WebRunning then
          CaptionTxt := Format('MOB :%d | WEB :%d', [FSnap.ServerPort, FSnap.WebPort])
        else
          CaptionTxt := Format('MOBILE :%d | WEB OFF', [FSnap.ServerPort]);
      end;
    amsIniciando:
      begin
        Bg := CLR_API_AMB_BG; Bord := CLR_API_AMBER; Txt := CLR_API_AMBER;
        CaptionTxt := 'INICIANDO...';
      end;
  else
    begin
      Bg := CLR_API_RED_BG; Bord := CLR_API_RED; Txt := CLR_API_RED;
      CaptionTxt := 'OFFLINE';
    end;
  end;
  DrawSmoothRoundRect(C, Rect(0, 1, R.Right - 1, R.Bottom - 1), 11, Bg, Bord, 1);
  C.Brush.Style := bsClear;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := Txt;
  DrawText(C.Handle, PChar(CaptionTxt), Length(CaptionTxt), R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
end;

procedure TFormStatusApiMobile.pbLanBoxPaint(Sender: TObject);
var
  C: TCanvas;
  R: TRect;
  I, Y, WebPorta: Integer;
  LineL, LineR, IpPrinc: string;
begin
  C := FpbLanBox.Canvas;
  R := FpbLanBox.ClientRect;
  DrawSmoothRoundRect(C, R, 10, CLR_APP_BG, CLR_BORDA_CARD, 1);
  C.Brush.Style := bsClear;

  if (FSnap.Estado <> amsOnline) or (Length(FSnap.LanIps) = 0) then
  begin
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 9;
    C.Font.Style := [];
    C.Font.Color := CLR_TXT_MUTED;
    LineL := 'Inicie a API Mobile/Web para listar os endere'#231'os LAN dispon'#237'veis.';
    R.Left := 14; R.Right := R.Right - 14;
    DrawText(C.Handle, PChar(LineL), Length(LineL), R,
      DT_LEFT or DT_VCENTER or DT_WORDBREAK or DT_NOPREFIX);
    Exit;
  end;

  WebPorta := FSnap.WebPort;
  if WebPorta <= 0 then WebPorta := 3002;
  IpPrinc := FSnap.PrimaryLanIp;
  if IpPrinc = '' then IpPrinc := FSnap.LanIps[0].Ip;

  Y := 10;
  { Linha 1: API Mobile }
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_TXT_MUTED;
  C.TextOut(14, Y + 1, 'API Mobile (APK):');
  LineR := Format('http://%s:%d', [IpPrinc, FSnap.ServerPort]);
  C.Font.Name := 'Consolas';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_TXT_TITULO;
  C.TextOut(R.Right - C.TextWidth(LineR) - 14, Y, LineR);

  { Linha 2: API Web }
  Inc(Y, 24);
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_TXT_MUTED;
  C.TextOut(14, Y + 1, 'Acesso Web (Browser):');
  if FSnap.WebRunning then
  begin
    LineR := Format('http://%s:%d', [IpPrinc, WebPorta]);
    C.Font.Color := CLR_API_EMERALD;
  end
  else
  begin
    LineR := Format(':%d (Desligada)', [WebPorta]);
    C.Font.Color := CLR_TXT_MUTED;
  end;
  C.Font.Name := 'Consolas';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.TextOut(R.Right - C.TextWidth(LineR) - 14, Y, LineR);

  { Interfaces adicionais se houver }
  Inc(Y, 24);
  for I := 1 to Min(High(FSnap.LanIps), 2) do
  begin
    LineL := FSnap.LanIps[I].Iface + ':';
    LineR := FSnap.LanIps[I].Ip;
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := CLR_TXT_MUTED;
    C.TextOut(14, Y + 1, LineL);
    C.Font.Name := 'Consolas';
    C.Font.Size := 8;
    C.Font.Color := CLR_TXT_CORPO;
    C.TextOut(R.Right - C.TextWidth(LineR) - 14, Y + 1, LineR);
    Inc(Y, 20);
  end;

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := CLR_API_BLUE;
  C.TextOut(14, R.Bottom - 22,
    Format('Navegador (PC/Celular): digite http://%s:%d na mesma rede.', [IpPrinc, WebPorta]));
end;

procedure TFormStatusApiMobile.pbTelaoBoxPaint(Sender: TObject);
var
  C: TCanvas;
  R: TRect;
  Y: Integer;
  StatusTelao, Det1, Det2: string;
  DotCol: TColor;
begin
  C := FpbTelaoBox.Canvas;
  R := FpbTelaoBox.ClientRect;
  DrawSmoothRoundRect(C, R, 10, CLR_APP_BG, CLR_BORDA_CARD, 1);
  C.Brush.Style := bsClear;

  if FSnap.TelaoVisivel then
  begin
    StatusTelao := 'TEL'#195'O AO VIVO (' + UpperCase(FSnap.ProgramOwner) + ')';
    DotCol := CLR_API_RED;
  end
  else
  begin
    StatusTelao := 'Tel'#227'o em espera (Standby)';
    DotCol := CLR_TXT_MUTED;
  end;

  Y := 14;
  DrawSmoothRoundRect(C, Rect(14, Y + 2, 24, Y + 12), 5, DotCol, clNone, 0);
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_TXT_TITULO;
  C.TextOut(32, Y, StatusTelao);

  Inc(Y, 26);
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := CLR_TXT_CORPO;
  if FSnap.HinoTitulo <> '' then
    Det1 := 'Hino ativo: ' + FSnap.HinoTitulo
  else if FSnap.ProgramTitle <> '' then
    Det1 := 'Program: ' + FSnap.ProgramTitle
  else
    Det1 := 'Nenhum conte'#250'do em Program no momento.';
  C.TextOut(14, Y, Copy(Det1, 1, 52));

  Inc(Y, 20);
  C.Font.Color := CLR_TXT_MUTED;
  if FSnap.PreviewTitle <> '' then
    Det2 := 'Preview vMix: ' + FSnap.PreviewTitle
  else
    Det2 := 'Node: ' + FSnap.NodeVersion + '  ' + #149 + '  Heap: ' + FSnap.HeapUsedMB + ' MB';
  C.TextOut(14, Y, Copy(Det2, 1, 54));
end;

procedure TFormStatusApiMobile.lbLogsDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TApiMobileLogEntry;
  ModTxt, DescTxt, LatTxt, OkTxt: string;
  ModBg, ModFg, StBg, StFg: TColor;
  RowR, PillR, TxtR, StR: TRect;
begin
  C := FlbLogs.Canvas;
  C.Brush.Color := CLR_CARD_BG;
  C.FillRect(Rect);

  if (FlbLogs.Items.Count = 1) and (FlbLogs.Items[0] = 'EMPTY') then
  begin
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 9;
    C.Font.Style := [];
    C.Font.Color := CLR_TXT_MUTED;
    TxtR := Rect;
    TxtR.Left := 12;
    DrawText(C.Handle, 'Nenhum comando recebido do celular ainda. Ao operar o APK, cada a'#231#227'o aparecer'#225' aqui em tempo real.',
      -1, TxtR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    Exit;
  end;

  if (Index < 0) or (Index > High(FSnap.RecentLogs)) then Exit;
  Item := FSnap.RecentLogs[Index];

  RowR := Classes.Rect(Rect.Left + 2, Rect.Top + 2, Rect.Right - 4, Rect.Bottom - 2);
  if Index mod 2 = 0 then
    DrawSmoothRoundRect(C, RowR, 8, CLR_CARD_BG, CLR_BORDA_CARD, 1)
  else
    DrawSmoothRoundRect(C, RowR, 8, CLR_APP_BG, CLR_BORDA_CARD, 1);

  C.Brush.Style := bsClear;

  { Timestamp }
  C.Font.Name := 'Consolas';
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := CLR_TXT_MUTED;
  C.TextOut(RowR.Left + 10, RowR.Top + 12, Item.Timestamp);

  { Module pill }
  ModTxt := ModuloBadgeDeAcao(Item.Act, ModBg, ModFg);
  PillR := Classes.Rect(RowR.Left + 74, RowR.Top + 8, RowR.Left + 150, RowR.Bottom - 8);
  DrawSmoothRoundRect(C, PillR, 6, ModBg, clNone, 0);
  C.Brush.Style := bsClear;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := ModFg;
  DrawText(C.Handle, PChar(ModTxt), Length(ModTxt), PillR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Status pill OK/ERR right }
  if Item.Ok then
  begin
    StBg := CLR_API_EMER_BG; StFg := CLR_API_EMERALD; OkTxt := 'OK';
  end
  else
  begin
    StBg := CLR_API_RED_BG; StFg := CLR_API_RED; OkTxt := 'ERR';
  end;
  StR := Classes.Rect(RowR.Right - 46, RowR.Top + 8, RowR.Right - 10, RowR.Bottom - 8);
  DrawSmoothRoundRect(C, StR, 6, StBg, clNone, 0);
  C.Brush.Style := bsClear;
  C.Font.Color := StFg;
  DrawText(C.Handle, PChar(OkTxt), Length(OkTxt), StR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Latency }
  LatTxt := Format('%d ms', [Item.LatencyMs]);
  C.Font.Name := 'Consolas';
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := CLR_TXT_MUTED;
  C.TextOut(StR.Left - 52, RowR.Top + 12, LatTxt);

  { Action + Param }
  if Item.Param <> '' then
    DescTxt := Item.Act + '  (' + Item.Param + ')'
  else
    DescTxt := Item.Act;
  if (not Item.Ok) and (Item.ErrorMsg <> '') then
    DescTxt := DescTxt + ' - ' + Item.ErrorMsg;

  TxtR := Classes.Rect(PillR.Right + 10, RowR.Top + 4, StR.Left - 58, RowR.Bottom - 4);
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := CLR_TXT_TITULO;
  DrawText(C.Handle, PChar(DescTxt), Length(DescTxt), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TFormStatusApiMobile.btnIniciarClick(Sender: TObject);
var
  DetWeb, Erro: string;
  Resp: TModalResult;
begin
  if ApiMobileService.WebProntoParaIniciar(DetWeb) then
  begin
    Resp := WebPerguntar3Opcoes(
      'Iniciar API Mobile e Web',
      'Como deseja iniciar o servidor de rede local?'#13#10 +
      '  '#149' Mobile + Web: inicia a API (:' + IntToStr(ApiMobileService.Port) +
      ') e o acesso via navegador (:' + IntToStr(ApiMobileService.WebPort) + ')'#13#10 +
      '  '#149' S'#243' Mobile: inicia apenas a API para o aplicativo Android',
      'Mobile + Web', 'S'#243' Mobile', 'Cancelar', wdkConfirm);
    if Resp = mrCancel then Exit;
    if not ApiMobileService.IniciarServidor(Erro, Resp = mrYes) then
      WebErro(Erro, 'Erro ao Iniciar Servidor')
    else
      AtualizarAgora;
  end
  else
  begin
    if not ApiMobileService.IniciarServidor(Erro, False) then
      WebErro(Erro, 'Erro ao Iniciar API Mobile')
    else
      AtualizarAgora;
  end;
end;

procedure TFormStatusApiMobile.btnWebToggleClick(Sender: TObject);
var
  Erro: string;
begin
  if FSnap.WebRunning then
  begin
    if not ApiMobileService.PararServidorWeb(Erro) then
      WebErro(Erro, 'Erro ao Parar API Web')
    else
    begin
      AtualizarAgora;
      if (FormPrincipal <> nil) and FormPrincipal.HandleAllocated then
        PostMessage(FormPrincipal.Handle, WM_API_MOBILE_STATUS, 0, 0);
    end;
  end
  else
  begin
    if not ApiMobileService.IniciarServidorWeb(Erro) then
      WebErro(Erro, 'Erro ao Iniciar API Web')
    else
    begin
      AtualizarAgora;
      if (FormPrincipal <> nil) and FormPrincipal.HandleAllocated then
        PostMessage(FormPrincipal.Handle, WM_API_MOBILE_STATUS, 0, 0);
    end;
  end;
end;

procedure TFormStatusApiMobile.btnReiniciarClick(Sender: TObject);
var
  Erro: string;
begin
  if not ApiMobileService.ReiniciarServidor(Erro) then
    WebErro(Erro, 'Erro ao Reiniciar API Mobile')
  else
    AtualizarAgora;
end;

procedure TFormStatusApiMobile.btnPararClick(Sender: TObject);
begin
  if WebConfirmar('Parar API Mobile & Web',
     'Deseja encerrar o servidor? Todos os celulares e navegadores Web conectados perder'#227'o a conex'#227'o at'#233' reiniciar.',
     'Sim, Parar Tudo', 'Cancelar', wdkDanger) then
  begin
    ApiMobileService.PararServidor;
    ApiMobileService.ObterSnapshot(FSnap);
    AplicarSnapshotNaUI;
    if (FormPrincipal <> nil) and FormPrincipal.HandleAllocated then
      PostMessage(FormPrincipal.Handle, WM_API_MOBILE_STATUS, 0, 0);
  end;
end;

procedure TFormStatusApiMobile.btnFirewallClick(Sender: TObject);
begin
  ApiMobileService.LiberarFirewallPortas;
end;

procedure TFormStatusApiMobile.btnCopiarUrlWebClick(Sender: TObject);
var
  Txt: string;
  PortaWeb: Integer;
begin
  PortaWeb := FSnap.WebPort;
  if PortaWeb <= 0 then PortaWeb := ApiMobileService.WebPort;
  if FSnap.PrimaryLanIp <> '' then
  begin
    Txt := Format('http://%s:%d', [FSnap.PrimaryLanIp, PortaWeb]);
    Clipboard.AsText := Txt;
    WebSucesso('URL Web copiada para a '#225'rea de transfer'#234'ncia:' + #13#10 + Txt +
      #13#10#13#10'Cole no navegador de outro PC ou celular na mesma rede.', 'URL Web Copiada');
  end
  else
    WebAlerta('A API precisa estar online para detectar o IP da rede local.');
end;

procedure TFormStatusApiMobile.btnAbrirWebClick(Sender: TObject);
var
  Url: string;
  PortaWeb: Integer;
begin
  PortaWeb := FSnap.WebPort;
  if PortaWeb <= 0 then PortaWeb := ApiMobileService.WebPort;
  if FSnap.PrimaryLanIp <> '' then
    Url := Format('http://%s:%d', [FSnap.PrimaryLanIp, PortaWeb])
  else
    Url := Format('http://127.0.0.1:%d', [PortaWeb]);
  ShellExecute(0, 'open', PChar(Url), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormStatusApiMobile.btnCopiarIpClick(Sender: TObject);
var
  Txt: string;
begin
  if FSnap.PrimaryLanIp <> '' then
  begin
    Txt := Format('%s:%d', [FSnap.PrimaryLanIp, FSnap.ServerPort]);
    Clipboard.AsText := Txt;
    WebSucesso('Endere'#231'o copiado para a '#225'rea de transfer'#234'ncia:' + #13#10 + Txt, 'IP LAN Copiado');
  end
  else
    WebAlerta('A API precisa estar online para detectar o IP da rede local.');
end;

procedure TFormStatusApiMobile.btnTestarPingClick(Sender: TObject);
begin
  AtualizarAgora;
  if ApiMobileService.VerificarOnlineRapido(1200) then
    WebSucesso('API Mobile respondeu OK em http://127.0.0.1:' + IntToStr(ApiMobileService.Port) + '/api/health!', 'Teste de Ping OK')
  else
    WebAlerta('A API Mobile n'#227'o respondeu na porta ' + IntToStr(ApiMobileService.Port) + '. Clique em Iniciar.');
end;

procedure TFormStatusApiMobile.btnAbrirHealthClick(Sender: TObject);
begin
  ShellExecute(0, 'open', PChar(Format('http://127.0.0.1:%d/api/health', [ApiMobileService.Port])),
    nil, nil, SW_SHOWNORMAL);
end;

procedure TFormStatusApiMobile.btnVerLogNodeClick(Sender: TObject);
begin
  FMostrandoLogBruto := not FMostrandoLogBruto;
  FlbLogs.Visible := not FMostrandoLogBruto;
  FmmoLogBruto.Visible := FMostrandoLogBruto;
  if FMostrandoLogBruto then
  begin
    FbtnVerLogNode.Caption := 'Ver Comandos';
    FlblFeedTit.Caption := 'CONSOLE DO PROCESSO NODE.JS (mobile\server\api_mobile.log)';
    FmmoLogBruto.Text := ApiMobileService.LerUltimasLinhasLogNode(80);
  end
  else
  begin
    FbtnVerLogNode.Caption := 'Log Node.js';
    FlblFeedTit.Caption := 'EXECU'#199#195'O EM TEMPO REAL (COMANDOS MOBILE / WEB)';
  end;
end;

procedure TFormStatusApiMobile.btnAtualizarAgoraClick(Sender: TObject);
begin
  AtualizarAgora;
end;

end.
