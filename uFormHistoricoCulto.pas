unit uFormHistoricoCulto;

{==============================================================================
  Letras Utility - Modulo Historico de Cultos & Acoes (Estilo 4 - Tema Claro)
  Exibe tudo o que foi projetado (Biblia, Mensagens WMB, Hinos, Midias) ou
  criado/editado (Novos Destaques), classificando automaticamente em:
    - EM CULTO (conforme agenda semanal configurada em CULTOS_SEMANA)
    - FORA DO HORARIO (ensaios, preparacao ou testes)

  Layout 3 Colunas em Tema Claro (Cockpit):
    1. KPIs superiores + Barra de Filtros (Periodo / Em Culto / Modulo / Busca)
    2. Coluna Esquerda: Sessoes / Cultos Agrupados
    3. Coluna Central: Timeline Cronologica Clara com Badges Semanticas
    4. Coluna Direita: Inspetor de Conteudo Completo + Reabrir/Reprojetar/Exportar
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Math, Clipbrd, ShellAPI,
  IB_Components, IB_Access,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput,
  uHistoricoCultoService;

type
  TFormHistoricoCulto = class(TForm)
  private
    FpnlHeader: TWebPanel;
    FlblTitulo: TWebLabel;
    FlblSub: TWebLabel;
    FbtnAtualizar: TWebButton;
    FbtnConfigHorarios: TWebButton;
    FbtnReclassificar: TWebButton;
    FbtnExportar: TWebButton;

    FpnlKpiStrip: TWebPanel;
    FkpiCards: array[1..5] of TWebPanel;
    FkpiTit: array[1..5] of TWebLabel;
    FkpiVal: array[1..5] of TWebLabel;
    FkpiSub: array[1..5] of TWebLabel;

    FpnlFiltros: TWebPanel;
    FcboPeriodoData: TWebComboBox;
    FbtnPerTodos: TWebButton;
    FbtnPerCulto: TWebButton;
    FbtnPerFora: TWebButton;
    FbtnModTodos: TWebButton;
    FbtnModBiblia: TWebButton;
    FbtnModMsg: TWebButton;
    FbtnModHino: TWebButton;
    FbtnModDestaque: TWebButton;
    FbtnModMidia: TWebButton;
    FedtBusca: TWebEdit;

    FpnlCorpo: TWebPanel;
    FpnlColSessoes: TWebPanel;
    FlblHdrSessoes: TWebLabel;
    FlbSessoes: TListBox;

    FpnlColTimeline: TWebPanel;
    FlblHdrTimeline: TWebLabel;
    FlbTimeline: TListBox;

    FpnlColInspetor: TWebPanel;
    FlblHdrInspetor: TWebLabel;
    FpbInspHeader: TPaintBox;
    FlblInspTitulo: TWebLabel;
    FlblInspMeta: TWebLabel;
    FmmoInspConteudo: TWebMemo;
    FbtnInspAbrir: TWebButton;
    FbtnInspReprojetar: TWebButton;
    FbtnInspCopiar: TWebButton;
    FbtnInspExcluir: TWebButton;
    FbtnLimparFora: TWebButton;

    FTimerBusca: TTimer;
    FTimerStatus: TTimer;

    FListaBruta: THistoricoCultoArray;
    FListaVisivel: THistoricoCultoArray;
    FSessoes: THistoricoSessaoArray;
    FFiltroEmCulto: string;   // 'ALL' | 'CULTO' | 'FORA'
    FFiltroModulo: string;    // 'ALL' | 'BIBLIA' | 'MENSAGEM' | 'HINO' | 'DESTAQUE' | 'MIDIAS'
    FSessaoSelecionada: string;
    FInicializado: Boolean;

    procedure ConstruirInterface;
    procedure AjustarLayoutResponsivo;
    procedure FormShowHandler(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
    procedure FormDestroyHandler(Sender: TObject);
    procedure FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);

    procedure cboPeriodoDataChange(Sender: TObject);
    procedure btnFiltroCultoClick(Sender: TObject);
    procedure btnFiltroModuloClick(Sender: TObject);
    procedure edtBuscaChange(Sender: TObject);
    procedure tmrBuscaTimer(Sender: TObject);
    procedure tmrStatusTimer(Sender: TObject);

    procedure btnAtualizarClick(Sender: TObject);
    procedure btnConfigHorariosClick(Sender: TObject);
    procedure btnReclassificarClick(Sender: TObject);
    procedure btnExportarClick(Sender: TObject);

    procedure lbSessoesDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbSessoesClick(Sender: TObject);

    procedure lbTimelineDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbTimelineClick(Sender: TObject);
    procedure lbTimelineDblClick(Sender: TObject);

    procedure pbInspHeaderPaint(Sender: TObject);
    procedure btnInspAbrirClick(Sender: TObject);
    procedure btnInspReprojetarClick(Sender: TObject);
    procedure btnInspCopiarClick(Sender: TObject);
    procedure btnInspExcluirClick(Sender: TObject);
    procedure btnLimparForaClick(Sender: TObject);

    procedure AtualizarEstiloBotoesFiltro;
    procedure AtualizarBannerStatusAgora;
    procedure AplicarFiltroSessaoERenderizar;
    procedure AtualizarKPIs;
    procedure AtualizarInspetor;
    function ObterRegistroSelecionado(out AReg: THistoricoCultoRegistro): Boolean;
    procedure NavegarParaRegistro(const AReg: THistoricoCultoRegistro; AProjetarAgora: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure RecarregarHistorico;
  end;

implementation

uses
  udmDados, uAbas, uWebDialog, uHinoSlideEngine,
  uFormBibliaMens, uFormHinos, uFormApresentadorHino,
  uFormDestaques, uFormCadDestaque, uFormMaterias,
  uFormVisualizadorImagens, uFormConfiguracoes;

const
  CLR_CANVAS_LIGHT = $00F2EAE4; // #E4EAF2 (RGB 228,234,242)

{ TFormHistoricoCulto }

constructor TFormHistoricoCulto.Create(AOwner: TComponent);
begin
  CreateNew(AOwner, 0);
end;

constructor TFormHistoricoCulto.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Color := RGB(228, 234, 242);
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  DoubleBuffered := True;

  FFiltroEmCulto := 'ALL';
  FFiltroModulo := 'ALL';
  FSessaoSelecionada := '';
  FInicializado := False;

  OnShow := FormShowHandler;
  OnResize := FormResizeHandler;
  OnDestroy := FormDestroyHandler;
  KeyPreview := True;
  OnKeyDown := FormKeyDownHandler;

  ConstruirInterface;
end;

procedure TFormHistoricoCulto.ConstruirInterface;
var
  I: Integer;
begin
  if FInicializado then Exit;

  // 1. HEADER ESCURO PADRAO DO SISTEMA
  FpnlHeader := TWebPanel.Create(Self);
  FpnlHeader.Parent := Self;
  FpnlHeader.Align := alTop;
  FpnlHeader.Height := 64;
  FpnlHeader.PanelRole := wprCockpitHeader;

  FlblTitulo := TWebLabel.Create(Self);
  FlblTitulo.Parent := FpnlHeader;
  FlblTitulo.SetBounds(18, 10, 480, 22);
  FlblTitulo.Caption := 'HIST'#211'RICO DE CULTOS & A'#199#213'ES NO SISTEMA';
  FlblTitulo.Font.Name := 'Segoe UI';
  FlblTitulo.Font.Size := 13;
  FlblTitulo.Font.Style := [fsBold];
  FlblTitulo.Font.Color := clWhite;

  FlblSub := TWebLabel.Create(Self);
  FlblSub.Parent := FpnlHeader;
  FlblSub.SetBounds(18, 35, 560, 18);
  FlblSub.Caption := 'Verificando agenda semanal de cultos...';
  FlblSub.Font.Name := 'Segoe UI';
  FlblSub.Font.Size := 8;
  FlblSub.Font.Style := [fsBold];
  FlblSub.Font.Color := RGB(125, 211, 252);

  FbtnExportar := TWebButton.Create(Self);
  FbtnExportar.Parent := FpnlHeader;
  FbtnExportar.Width := 156;
  FbtnExportar.Height := 34;
  FbtnExportar.ButtonStyle := wbsPrimary;
  FbtnExportar.IconKind := wikDocText;
  FbtnExportar.IconStyle := wisDuotone;
  FbtnExportar.Caption := 'Exportar Relat'#243'rio';
  FbtnExportar.OnClick := btnExportarClick;

  FbtnConfigHorarios := TWebButton.Create(Self);
  FbtnConfigHorarios.Parent := FpnlHeader;
  FbtnConfigHorarios.Width := 150;
  FbtnConfigHorarios.Height := 34;
  FbtnConfigHorarios.ButtonStyle := wbsDarkSlate;
  FbtnConfigHorarios.IconKind := wikCalendar;
  FbtnConfigHorarios.IconStyle := wisDuotone;
  FbtnConfigHorarios.Caption := 'Hor'#225'rios Cultos';
  FbtnConfigHorarios.OnClick := btnConfigHorariosClick;

  FbtnReclassificar := TWebButton.Create(Self);
  FbtnReclassificar.Parent := FpnlHeader;
  FbtnReclassificar.Width := 136;
  FbtnReclassificar.Height := 34;
  FbtnReclassificar.ButtonStyle := wbsAmber;
  FbtnReclassificar.IconKind := wikRefresh;
  FbtnReclassificar.IconStyle := wisDuotone;
  FbtnReclassificar.Caption := 'Reclassificar';
  FbtnReclassificar.Hint := 'Recalcula quais registros ocorreram em Culto ou Fora pela agenda configurada.';
  FbtnReclassificar.ShowHint := True;
  FbtnReclassificar.OnClick := btnReclassificarClick;

  FbtnAtualizar := TWebButton.Create(Self);
  FbtnAtualizar.Parent := FpnlHeader;
  FbtnAtualizar.Width := 106;
  FbtnAtualizar.Height := 34;
  FbtnAtualizar.ButtonStyle := wbsDarkSlate;
  FbtnAtualizar.IconKind := wikRefresh;
  FbtnAtualizar.IconStyle := wisDuotone;
  FbtnAtualizar.Caption := 'Atualizar';
  FbtnAtualizar.OnClick := btnAtualizarClick;

  // 2. FAIXA DE KPIs (5 Cards Brancos no Tema Claro)
  FpnlKpiStrip := TWebPanel.Create(Self);
  FpnlKpiStrip.Parent := Self;
  FpnlKpiStrip.Align := alTop;
  FpnlKpiStrip.Height := 82;
  FpnlKpiStrip.PanelRole := wprCockpitCanvas;

  for I := 1 to 5 do
  begin
    FkpiCards[I] := TWebPanel.Create(Self);
    FkpiCards[I].Parent := FpnlKpiStrip;
    FkpiCards[I].PanelRole := wprKpiCard;
    FkpiCards[I].CornerRadius := 10;

    FkpiTit[I] := TWebLabel.Create(Self);
    FkpiTit[I].Parent := FkpiCards[I];
    FkpiTit[I].Font.Name := 'Segoe UI';
    FkpiTit[I].Font.Size := 8;
    FkpiTit[I].Font.Style := [fsBold];
    FkpiTit[I].Font.Color := RGB(100, 116, 139);

    FkpiVal[I] := TWebLabel.Create(Self);
    FkpiVal[I].Parent := FkpiCards[I];
    FkpiVal[I].Font.Name := 'Segoe UI';
    FkpiVal[I].Font.Size := 15;
    FkpiVal[I].Font.Style := [fsBold];
    FkpiVal[I].Font.Color := RGB(15, 23, 42);

    FkpiSub[I] := TWebLabel.Create(Self);
    FkpiSub[I].Parent := FkpiCards[I];
    FkpiSub[I].Font.Name := 'Segoe UI';
    FkpiSub[I].Font.Size := 8;
    FkpiSub[I].Font.Color := RGB(71, 85, 105);
  end;

  FkpiCards[1].AccentColor := RGB(22, 163, 74);   FkpiTit[1].Caption := 'DURANTE OS CULTOS';
  FkpiCards[2].AccentColor := RGB(100, 116, 139); FkpiTit[2].Caption := 'FORA DO HOR'#193'RIO';
  FkpiCards[3].AccentColor := RGB(2, 132, 199);   FkpiTit[3].Caption := 'B'#205'BLIA & MENSAGENS';
  FkpiCards[4].AccentColor := RGB(37, 99, 235);   FkpiTit[4].Caption := 'HINOS PROJETADOS';
  FkpiCards[5].AccentColor := RGB(147, 51, 234);  FkpiTit[5].Caption := 'DESTAQUES / M'#205'DIAS';

  // 3. BARRA DE FILTROS CLARA
  FpnlFiltros := TWebPanel.Create(Self);
  FpnlFiltros.Parent := Self;
  FpnlFiltros.Align := alTop;
  FpnlFiltros.Height := 52;
  FpnlFiltros.PanelRole := wprFilterBar;

  FcboPeriodoData := TWebComboBox.Create(Self);
  FcboPeriodoData.Parent := FpnlFiltros;
  FcboPeriodoData.Style := csOwnerDrawFixed;
  FcboPeriodoData.ItemHeight := 24;
  FcboPeriodoData.Items.Add('Hoje');
  FcboPeriodoData.Items.Add(#218'ltimos 7 dias');
  FcboPeriodoData.Items.Add(#218'ltimos 30 dias');
  FcboPeriodoData.Items.Add('Este M'#234's');
  FcboPeriodoData.Items.Add('Todo o Hist'#243'rico');
  FcboPeriodoData.ItemIndex := 2; // Padrao: Ultimos 30 dias
  FcboPeriodoData.OnChange := cboPeriodoDataChange;

  FbtnPerTodos := TWebButton.Create(Self);
  FbtnPerTodos.Parent := FpnlFiltros;
  FbtnPerTodos.Caption := 'Todos';
  FbtnPerTodos.Tag := 0;
  FbtnPerTodos.OnClick := btnFiltroCultoClick;

  FbtnPerCulto := TWebButton.Create(Self);
  FbtnPerCulto.Parent := FpnlFiltros;
  FbtnPerCulto.Caption := 'Em Culto';
  FbtnPerCulto.Tag := 1;
  FbtnPerCulto.OnClick := btnFiltroCultoClick;

  FbtnPerFora := TWebButton.Create(Self);
  FbtnPerFora.Parent := FpnlFiltros;
  FbtnPerFora.Caption := 'Fora Hor'#225'rio';
  FbtnPerFora.Tag := 2;
  FbtnPerFora.OnClick := btnFiltroCultoClick;

  FbtnModTodos := TWebButton.Create(Self);
  FbtnModTodos.Parent := FpnlFiltros;
  FbtnModTodos.Caption := 'Todos M'#243'd.';
  FbtnModTodos.Tag := 0;
  FbtnModTodos.OnClick := btnFiltroModuloClick;

  FbtnModBiblia := TWebButton.Create(Self);
  FbtnModBiblia.Parent := FpnlFiltros;
  FbtnModBiblia.Caption := 'B'#237'blia';
  FbtnModBiblia.Tag := 1;
  FbtnModBiblia.OnClick := btnFiltroModuloClick;

  FbtnModMsg := TWebButton.Create(Self);
  FbtnModMsg.Parent := FpnlFiltros;
  FbtnModMsg.Caption := 'Mensagem';
  FbtnModMsg.Tag := 2;
  FbtnModMsg.OnClick := btnFiltroModuloClick;

  FbtnModHino := TWebButton.Create(Self);
  FbtnModHino.Parent := FpnlFiltros;
  FbtnModHino.Caption := 'Hinos';
  FbtnModHino.Tag := 3;
  FbtnModHino.OnClick := btnFiltroModuloClick;

  FbtnModDestaque := TWebButton.Create(Self);
  FbtnModDestaque.Parent := FpnlFiltros;
  FbtnModDestaque.Caption := 'Destaques';
  FbtnModDestaque.Tag := 4;
  FbtnModDestaque.OnClick := btnFiltroModuloClick;

  FbtnModMidia := TWebButton.Create(Self);
  FbtnModMidia.Parent := FpnlFiltros;
  FbtnModMidia.Caption := 'M'#237'dias';
  FbtnModMidia.Tag := 5;
  FbtnModMidia.OnClick := btnFiltroModuloClick;

  FedtBusca := TWebEdit.Create(Self);
  FedtBusca.Parent := FpnlFiltros;
  FedtBusca.EditKind := wekSearch;
  FedtBusca.Placeholder := 'Buscar vers'#237'culo, hino, destaque ou operador...';
  FedtBusca.OnChange := edtBuscaChange;

  // 4. CORPO 3 COLUNAS TEMA CLARO (Sessoes | Timeline | Inspetor)
  FpnlCorpo := TWebPanel.Create(Self);
  FpnlCorpo.Parent := Self;
  FpnlCorpo.Align := alClient;
  FpnlCorpo.PanelRole := wprCockpitCanvas;

  // Coluna Esquerda: Sessoes Agrupadas
  FpnlColSessoes := TWebPanel.Create(Self);
  FpnlColSessoes.Parent := FpnlCorpo;
  FpnlColSessoes.PanelRole := wprCard;
  FpnlColSessoes.CornerRadius := 10;

  FlblHdrSessoes := TWebLabel.Create(Self);
  FlblHdrSessoes.Parent := FpnlColSessoes;
  FlblHdrSessoes.SetBounds(14, 12, 240, 18);
  FlblHdrSessoes.Caption := 'SESS'#213'ES / CULTOS NO PER'#205'ODO';
  FlblHdrSessoes.Font.Name := 'Segoe UI';
  FlblHdrSessoes.Font.Size := 8;
  FlblHdrSessoes.Font.Style := [fsBold];
  FlblHdrSessoes.Font.Color := RGB(29, 78, 216);

  FlbSessoes := TListBox.Create(Self);
  FlbSessoes.Parent := FpnlColSessoes;
  FlbSessoes.BorderStyle := bsNone;
  FlbSessoes.Color := clWhite;
  FlbSessoes.Style := lbOwnerDrawFixed;
  FlbSessoes.ItemHeight := 54;
  FlbSessoes.OnDrawItem := lbSessoesDrawItem;
  FlbSessoes.OnClick := lbSessoesClick;

  // Coluna Central: Timeline Cronologica Clara
  FpnlColTimeline := TWebPanel.Create(Self);
  FpnlColTimeline.Parent := FpnlCorpo;
  FpnlColTimeline.PanelRole := wprCard;
  FpnlColTimeline.CornerRadius := 10;

  FlblHdrTimeline := TWebLabel.Create(Self);
  FlblHdrTimeline.Parent := FpnlColTimeline;
  FlblHdrTimeline.SetBounds(14, 12, 460, 18);
  FlblHdrTimeline.Caption := 'LINHA DO TEMPO CRONOL'#211'GICA (0 registros)';
  FlblHdrTimeline.Font.Name := 'Segoe UI';
  FlblHdrTimeline.Font.Size := 8;
  FlblHdrTimeline.Font.Style := [fsBold];
  FlblHdrTimeline.Font.Color := RGB(15, 23, 42);

  FlbTimeline := TListBox.Create(Self);
  FlbTimeline.Parent := FpnlColTimeline;
  FlbTimeline.BorderStyle := bsNone;
  FlbTimeline.Color := clWhite;
  FlbTimeline.Style := lbOwnerDrawFixed;
  FlbTimeline.ItemHeight := 70;
  FlbTimeline.OnDrawItem := lbTimelineDrawItem;
  FlbTimeline.OnClick := lbTimelineClick;
  FlbTimeline.OnDblClick := lbTimelineDblClick;

  // Coluna Direita: Inspetor de Conteudo Completo
  FpnlColInspetor := TWebPanel.Create(Self);
  FpnlColInspetor.Parent := FpnlCorpo;
  FpnlColInspetor.PanelRole := wprCard;
  FpnlColInspetor.CornerRadius := 10;

  FlblHdrInspetor := TWebLabel.Create(Self);
  FlblHdrInspetor.Parent := FpnlColInspetor;
  FlblHdrInspetor.SetBounds(14, 12, 280, 18);
  FlblHdrInspetor.Caption := 'DETALHES DO REGISTRO';
  FlblHdrInspetor.Font.Name := 'Segoe UI';
  FlblHdrInspetor.Font.Size := 8;
  FlblHdrInspetor.Font.Style := [fsBold];
  FlblHdrInspetor.Font.Color := RGB(180, 83, 9);

  FpbInspHeader := TPaintBox.Create(Self);
  FpbInspHeader.Parent := FpnlColInspetor;
  FpbInspHeader.OnPaint := pbInspHeaderPaint;

  FlblInspTitulo := TWebLabel.Create(Self);
  FlblInspTitulo.Parent := FpnlColInspetor;
  FlblInspTitulo.AutoSize := False;
  FlblInspTitulo.WordWrap := True;
  FlblInspTitulo.Font.Name := 'Segoe UI';
  FlblInspTitulo.Font.Size := 10;
  FlblInspTitulo.Font.Style := [fsBold];
  FlblInspTitulo.Font.Color := RGB(15, 23, 42);

  FlblInspMeta := TWebLabel.Create(Self);
  FlblInspMeta.Parent := FpnlColInspetor;
  FlblInspMeta.AutoSize := False;
  FlblInspMeta.WordWrap := True;
  FlblInspMeta.Font.Name := 'Segoe UI';
  FlblInspMeta.Font.Size := 8;
  FlblInspMeta.Font.Color := RGB(71, 85, 105);

  FmmoInspConteudo := TWebMemo.Create(Self);
  FmmoInspConteudo.Parent := FpnlColInspetor;
  FmmoInspConteudo.ReadOnly := True;
  FmmoInspConteudo.ScrollBars := ssVertical;
  FmmoInspConteudo.Color := RGB(248, 250, 252);
  FmmoInspConteudo.Font.Name := 'Segoe UI';
  FmmoInspConteudo.Font.Size := 9;
  FmmoInspConteudo.Font.Color := RGB(15, 23, 42);

  FbtnInspAbrir := TWebButton.Create(Self);
  FbtnInspAbrir.Parent := FpnlColInspetor;
  FbtnInspAbrir.ButtonStyle := wbsPrimary;
  FbtnInspAbrir.IconKind := wikBookOpen;
  FbtnInspAbrir.IconStyle := wisDuotone;
  FbtnInspAbrir.Caption := 'Abrir no M'#243'dulo';
  FbtnInspAbrir.OnClick := btnInspAbrirClick;

  FbtnInspReprojetar := TWebButton.Create(Self);
  FbtnInspReprojetar.Parent := FpnlColInspetor;
  FbtnInspReprojetar.ButtonStyle := wbsSuccess;
  FbtnInspReprojetar.IconKind := wikMonitorPlay;
  FbtnInspReprojetar.IconStyle := wisDuotone;
  FbtnInspReprojetar.Caption := 'Reprojetar Agora';
  FbtnInspReprojetar.OnClick := btnInspReprojetarClick;

  FbtnInspCopiar := TWebButton.Create(Self);
  FbtnInspCopiar.Parent := FpnlColInspetor;
  FbtnInspCopiar.ButtonStyle := wbsSecondary;
  FbtnInspCopiar.IconKind := wikCopy;
  FbtnInspCopiar.IconStyle := wisDuotone;
  FbtnInspCopiar.Caption := 'Copiar Texto';
  FbtnInspCopiar.OnClick := btnInspCopiarClick;

  FbtnInspExcluir := TWebButton.Create(Self);
  FbtnInspExcluir.Parent := FpnlColInspetor;
  FbtnInspExcluir.ButtonStyle := wbsDanger;
  FbtnInspExcluir.IconKind := wikTrash;
  FbtnInspExcluir.IconStyle := wisDuotone;
  FbtnInspExcluir.Caption := 'Excluir';
  FbtnInspExcluir.OnClick := btnInspExcluirClick;

  FbtnLimparFora := TWebButton.Create(Self);
  FbtnLimparFora.Parent := FpnlColSessoes;
  FbtnLimparFora.ButtonStyle := wbsOutline;
  FbtnLimparFora.Caption := 'Limpar A'#231#245'es Fora de Culto';
  FbtnLimparFora.OnClick := btnLimparForaClick;

  FTimerBusca := TTimer.Create(Self);
  FTimerBusca.Interval := 280;
  FTimerBusca.Enabled := False;
  FTimerBusca.OnTimer := tmrBuscaTimer;

  FTimerStatus := TTimer.Create(Self);
  FTimerStatus.Interval := 20000;
  FTimerStatus.Enabled := False;
  FTimerStatus.OnTimer := tmrStatusTimer;

  FInicializado := True;
  AtualizarEstiloBotoesFiltro;
  AjustarLayoutResponsivo;
end;

procedure TFormHistoricoCulto.FormShowHandler(Sender: TObject);
begin
  AjustarLayoutResponsivo;
  if FTimerStatus <> nil then
    FTimerStatus.Enabled := True;
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.FormResizeHandler(Sender: TObject);
begin
  AjustarLayoutResponsivo;
end;

procedure TFormHistoricoCulto.FormDestroyHandler(Sender: TObject);
begin
  if FTimerBusca <> nil then FTimerBusca.Enabled := False;
  if FTimerStatus <> nil then FTimerStatus.Enabled := False;
end;

procedure TFormHistoricoCulto.FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (ssCtrl in Shift) and (Key = Ord('F')) then
  begin
    Key := 0;
    if (FedtBusca <> nil) and FedtBusca.Visible and FedtBusca.CanFocus then
      FedtBusca.SetFocus;
    Exit;
  end;
  if ActiveControl is TCustomEdit then Exit;
  if Key = VK_F5 then
  begin
    Key := 0;
    btnInspReprojetarClick(nil);
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    btnInspAbrirClick(nil);
  end;
end;

procedure TFormHistoricoCulto.AjustarLayoutResponsivo;
var
  Rx, W, H, I, KpiGap, KpiW, Rem, X, BtnY: Integer;
  Col1W, Col3W, Col2W, PadX, GapCol, BodyH, InspBtnW: Integer;
begin
  if not FInicializado then Exit;

  if FpnlHeader <> nil then
  begin
    Rx := FpnlHeader.ClientWidth - 16;
    FbtnExportar.SetBounds(Rx - FbtnExportar.Width, 15, FbtnExportar.Width, 34);
    Rx := FbtnExportar.Left - 8;

    FbtnConfigHorarios.SetBounds(Rx - FbtnConfigHorarios.Width, 15, FbtnConfigHorarios.Width, 34);
    Rx := FbtnConfigHorarios.Left - 8;

    FbtnReclassificar.SetBounds(Rx - FbtnReclassificar.Width, 15, FbtnReclassificar.Width, 34);
    Rx := FbtnReclassificar.Left - 8;

    FbtnAtualizar.SetBounds(Rx - FbtnAtualizar.Width, 15, FbtnAtualizar.Width, 34);
    FlblSub.Width := Max(180, FbtnAtualizar.Left - 28);
  end;

  if FpnlKpiStrip <> nil then
  begin
    KpiGap := 10;
    W := FpnlKpiStrip.ClientWidth - 32;
    KpiW := Max(120, (W - KpiGap * 4) div 5);
    Rem := Max(0, W - (KpiW * 5 + KpiGap * 4));
    for I := 1 to 5 do
    begin
      if I = 5 then
        FkpiCards[I].SetBounds(16 + (KpiW + KpiGap) * (I - 1), 8, KpiW + Rem, 68)
      else
        FkpiCards[I].SetBounds(16 + (KpiW + KpiGap) * (I - 1), 8, KpiW, 68);
      FkpiTit[I].SetBounds(12, 8, FkpiCards[I].Width - 20, 15);
      FkpiVal[I].SetBounds(12, 23, FkpiCards[I].Width - 20, 24);
      FkpiSub[I].SetBounds(12, 47, FkpiCards[I].Width - 20, 16);
    end;
  end;

  if FpnlFiltros <> nil then
  begin
    BtnY := 11;
    X := 16;
    FcboPeriodoData.SetBounds(X, BtnY + 2, 134, 26);
    Inc(X, 144);

    FbtnPerTodos.SetBounds(X, BtnY, 64, 30);   Inc(X, 68);
    FbtnPerCulto.SetBounds(X, BtnY, 78, 30);   Inc(X, 82);
    FbtnPerFora.SetBounds(X, BtnY, 96, 30);    Inc(X, 108);

    FbtnModTodos.SetBounds(X, BtnY, 82, 30);    Inc(X, 86);
    FbtnModBiblia.SetBounds(X, BtnY, 60, 30);   Inc(X, 64);
    FbtnModMsg.SetBounds(X, BtnY, 82, 30);      Inc(X, 86);
    FbtnModHino.SetBounds(X, BtnY, 60, 30);     Inc(X, 64);
    FbtnModDestaque.SetBounds(X, BtnY, 84, 30); Inc(X, 88);
    FbtnModMidia.SetBounds(X, BtnY, 62, 30);    Inc(X, 72);

    W := FpnlFiltros.ClientWidth - 16 - X;
    if W >= 110 then
    begin
      FedtBusca.Visible := True;
      FedtBusca.SetBounds(X, BtnY + 3, W, 24);
    end
    else
      FedtBusca.Visible := False;
  end;

  if FpnlCorpo <> nil then
  begin
    PadX := 16;
    GapCol := 10;
    W := FpnlCorpo.ClientWidth - PadX * 2;
    H := FpnlCorpo.ClientHeight;
    BodyH := Max(220, H - 18);

    if W >= 1160 then
    begin
      Col1W := 268;
      Col3W := 336;
    end
    else
    begin
      Col1W := 228;
      Col3W := 284;
    end;
    Col2W := Max(240, W - Col1W - Col3W - GapCol * 2);

    FpnlColSessoes.SetBounds(PadX, 8, Col1W, BodyH);
    FbtnLimparFora.SetBounds(10, BodyH - 38, Col1W - 20, 28);
    FlbSessoes.SetBounds(8, 34, Col1W - 16, FbtnLimparFora.Top - 40);

    FpnlColTimeline.SetBounds(PadX + Col1W + GapCol, 8, Col2W, BodyH);
    FlblHdrTimeline.Width := Col2W - 28;
    FlbTimeline.SetBounds(8, 34, Col2W - 16, BodyH - 42);

    FpnlColInspetor.SetBounds(PadX + Col1W + GapCol + Col2W + GapCol, 8, Col3W, BodyH);
    FpbInspHeader.SetBounds(12, 34, Col3W - 24, 30);
    FlblInspTitulo.SetBounds(12, 70, Col3W - 24, 42);
    FlblInspMeta.SetBounds(12, 114, Col3W - 24, 34);

    InspBtnW := (Col3W - 30) div 2;
    FbtnInspCopiar.SetBounds(12, BodyH - 42, InspBtnW, 32);
    FbtnInspExcluir.SetBounds(18 + InspBtnW, BodyH - 42, InspBtnW, 32);
    FbtnInspAbrir.SetBounds(12, BodyH - 80, InspBtnW, 34);
    FbtnInspReprojetar.SetBounds(18 + InspBtnW, BodyH - 80, InspBtnW, 34);
    FmmoInspConteudo.SetBounds(12, 152, Col3W - 24, Max(80, FbtnInspAbrir.Top - 160));
  end;
end;

procedure TFormHistoricoCulto.AtualizarEstiloBotoesFiltro;
begin
  if FFiltroEmCulto = 'CULTO' then
  begin
    FbtnPerTodos.ButtonStyle := wbsSecondary;
    FbtnPerCulto.ButtonStyle := wbsSuccess;
    FbtnPerFora.ButtonStyle := wbsSecondary;
  end
  else if FFiltroEmCulto = 'FORA' then
  begin
    FbtnPerTodos.ButtonStyle := wbsSecondary;
    FbtnPerCulto.ButtonStyle := wbsSecondary;
    FbtnPerFora.ButtonStyle := wbsDarkSlate;
  end
  else
  begin
    FbtnPerTodos.ButtonStyle := wbsPrimary;
    FbtnPerCulto.ButtonStyle := wbsSecondary;
    FbtnPerFora.ButtonStyle := wbsSecondary;
  end;

  FbtnModTodos.ButtonStyle    := wbsSecondary;
  FbtnModBiblia.ButtonStyle   := wbsSecondary;
  FbtnModMsg.ButtonStyle      := wbsSecondary;
  FbtnModHino.ButtonStyle     := wbsSecondary;
  FbtnModDestaque.ButtonStyle := wbsSecondary;
  FbtnModMidia.ButtonStyle    := wbsSecondary;

  if FFiltroModulo = 'BIBLIA' then
    FbtnModBiblia.ButtonStyle := wbsSky
  else if FFiltroModulo = 'MENSAGEM' then
    FbtnModMsg.ButtonStyle := wbsAmber
  else if FFiltroModulo = 'HINO' then
    FbtnModHino.ButtonStyle := wbsPrimary
  else if FFiltroModulo = 'DESTAQUE' then
    FbtnModDestaque.ButtonStyle := wbsWarning
  else if FFiltroModulo = 'MIDIAS' then
    FbtnModMidia.ButtonStyle := wbsSuccess
  else
    FbtnModTodos.ButtonStyle := wbsPrimary;
end;

procedure TFormHistoricoCulto.AtualizarBannerStatusAgora;
var
  EmCulto: Boolean;
  MsgStatus, ProxStr: string;
begin
  ObterStatusCultoAgora(EmCulto, MsgStatus, ProxStr);
  if EmCulto then
  begin
    FlblSub.Font.Color := RGB(74, 222, 128);
    FlblSub.Caption := MsgStatus + '   |   ' + ProxStr;
  end
  else
  begin
    FlblSub.Font.Color := RGB(147, 197, 253);
    FlblSub.Caption := MsgStatus + '   |   ' + ProxStr;
  end;
end;

procedure TFormHistoricoCulto.RecarregarHistorico;
var
  DtIni, DtFim, Hoje: TDateTime;
  Y, M, D: Word;
  I, SelIdx: Integer;
  OldSessao: string;
begin
  AtualizarBannerStatusAgora;
  Hoje := Date;
  DtFim := Hoje;
  case FcboPeriodoData.ItemIndex of
    0: DtIni := Hoje;
    1: DtIni := Hoje - 6;
    2: DtIni := Hoje - 29;
    3:
      begin
        DecodeDate(Hoje, Y, M, D);
        DtIni := EncodeDate(Y, M, 1);
      end;
  else
    begin
      DtIni := 0;
      DtFim := 0;
    end;
  end;

  ListarHistoricoCulto(DtIni, DtFim, FFiltroEmCulto, FFiltroModulo,
    Trim(FedtBusca.Text), FListaBruta);

  OldSessao := FSessaoSelecionada;
  AgruparSessoesHistorico(FListaBruta, FSessoes);

  FlbSessoes.Items.BeginUpdate;
  try
    FlbSessoes.Items.Clear;
    FlbSessoes.Items.Add('Todas as Sess'#245'es (' + IntToStr(Length(FListaBruta)) + ')');
    SelIdx := 0;
    for I := 0 to High(FSessoes) do
    begin
      FlbSessoes.Items.Add(FSessoes[I].Titulo);
      if (OldSessao <> '') and (FSessoes[I].ChaveSessao = OldSessao) then
        SelIdx := I + 1;
    end;
    FlbSessoes.ItemIndex := SelIdx;
    if SelIdx = 0 then
      FSessaoSelecionada := '';
  finally
    FlbSessoes.Items.EndUpdate;
  end;

  AtualizarKPIs;
  AplicarFiltroSessaoERenderizar;
end;

procedure TFormHistoricoCulto.AtualizarKPIs;
var
  I, QtdCulto, QtdFora, QtdBib, QtdMsg, QtdHino, QtdDest, QtdMidia: Integer;
begin
  QtdCulto := 0;
  QtdFora := 0;
  QtdBib := 0;
  QtdMsg := 0;
  QtdHino := 0;
  QtdDest := 0;
  QtdMidia := 0;

  for I := 0 to High(FListaBruta) do
  begin
    if FListaBruta[I].DentroCulto then
      Inc(QtdCulto)
    else
      Inc(QtdFora);

    if FListaBruta[I].Modulo = 'BIBLIA' then Inc(QtdBib)
    else if FListaBruta[I].Modulo = 'MENSAGEM' then Inc(QtdMsg)
    else if FListaBruta[I].Modulo = 'HINO' then Inc(QtdHino)
    else if FListaBruta[I].Modulo = 'DESTAQUE' then Inc(QtdDest)
    else Inc(QtdMidia);
  end;

  FkpiVal[1].Caption := IntToStr(QtdCulto);
  FkpiSub[1].Caption := Format('%d sess'#227'o('#245'es) listadas', [Length(FSessoes)]);

  FkpiVal[2].Caption := IntToStr(QtdFora);
  FkpiSub[2].Caption := 'Ensaios, preparo e testes';

  FkpiVal[3].Caption := IntToStr(QtdBib + QtdMsg);
  FkpiSub[3].Caption := Format('%d B'#237'blia  '#149'  %d Mensagens', [QtdBib, QtdMsg]);

  FkpiVal[4].Caption := IntToStr(QtdHino);
  FkpiSub[4].Caption := 'Apresentador e PPT externo';

  FkpiVal[5].Caption := IntToStr(QtdDest + QtdMidia);
  FkpiSub[5].Caption := Format('%d Destaques  '#149'  %d M'#237'dias', [QtdDest, QtdMidia]);
end;

procedure TFormHistoricoCulto.AplicarFiltroSessaoERenderizar;
var
  I, N: Integer;
  Match: Boolean;
begin
  SetLength(FListaVisivel, 0);
  for I := 0 to High(FListaBruta) do
  begin
    if FSessaoSelecionada = '' then
      Match := True
    else
      Match := (ChaveSessaoParaRegistro(FListaBruta[I]) = FSessaoSelecionada);
    if Match then
    begin
      N := Length(FListaVisivel);
      SetLength(FListaVisivel, N + 1);
      FListaVisivel[N] := FListaBruta[I];
    end;
  end;

  FlblHdrTimeline.Caption := Format('LINHA DO TEMPO CRONOL'#211'GICA (%d registro(s))', [Length(FListaVisivel)]);

  FlbTimeline.Items.BeginUpdate;
  try
    FlbTimeline.Items.Clear;
    for I := 0 to High(FListaVisivel) do
      FlbTimeline.Items.Add(FListaVisivel[I].TituloResumo);
    if FlbTimeline.Items.Count > 0 then
      FlbTimeline.ItemIndex := 0;
  finally
    FlbTimeline.Items.EndUpdate;
  end;

  AtualizarInspetor;
end;

function TFormHistoricoCulto.ObterRegistroSelecionado(out AReg: THistoricoCultoRegistro): Boolean;
var
  Idx: Integer;
begin
  Result := False;
  Idx := FlbTimeline.ItemIndex;
  if (Idx >= 0) and (Idx <= High(FListaVisivel)) then
  begin
    AReg := FListaVisivel[Idx];
    Result := True;
  end;
end;

procedure TFormHistoricoCulto.AtualizarInspetor;
var
  Reg: THistoricoCultoRegistro;
  EhAdmin: Boolean;
begin
  EhAdmin := (UpperCase(Trim(udmDados.G_Permissao)) = 'ADMIN');
  if ObterRegistroSelecionado(Reg) then
  begin
    FlblInspTitulo.Caption := Reg.TituloResumo;
    FlblInspMeta.Caption := Format('%s  '#149'  Operador: %s'#13#10'%s', [
      FormatDateTime('dd/mm/yyyy hh:nn:ss', Reg.DataHora),
      Reg.OperadorNome,
      Reg.NomeCultoRef
    ]);
    if Reg.ConteudoCompleto <> '' then
      FmmoInspConteudo.Text := Reg.ConteudoCompleto
    else if Reg.Detalhes <> '' then
      FmmoInspConteudo.Text := Reg.Detalhes
    else
      FmmoInspConteudo.Text := '(Sem conte'#250'do adicional registrado)';

    FbtnInspAbrir.Enabled := True;
    FbtnInspReprojetar.Enabled := (Reg.Modulo = 'BIBLIA') or (Reg.Modulo = 'MENSAGEM') or
      (Reg.Modulo = 'HINO') or (Reg.Modulo = 'IMAGEM') or (Reg.Modulo = 'MATERIA');
    FbtnInspCopiar.Enabled := True;
    FbtnInspExcluir.Enabled := EhAdmin;
  end
  else
  begin
    FlblInspTitulo.Caption := 'Nenhum registro selecionado';
    FlblInspMeta.Caption := 'Selecione um item na timeline central ou ajuste os filtros.';
    FmmoInspConteudo.Text := '';
    FbtnInspAbrir.Enabled := False;
    FbtnInspReprojetar.Enabled := False;
    FbtnInspCopiar.Enabled := False;
    FbtnInspExcluir.Enabled := False;
  end;
  FbtnLimparFora.Enabled := EhAdmin;
  FpbInspHeader.Invalidate;
end;

procedure TFormHistoricoCulto.lbSessoesDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Sel: Boolean;
  CardR, DotR, RText: TRect;
  Sess: THistoricoSessaoResumo;
  Tit, Sub: string;
  BrdCol, BgCol, DotCol, TxtCol: TColor;
begin
  C := FlbSessoes.Canvas;
  C.Brush.Color := clWhite;
  C.FillRect(Rect);

  Sel := (odSelected in State);
  CardR := Classes.Rect(Rect.Left + 2, Rect.Top + 2, Rect.Right - 4, Rect.Bottom - 2);

  if Index = 0 then
  begin
    Tit := Format('Todas as Sess'#245'es (%d a'#231#245'es)', [Length(FListaBruta)]);
    Sub := Format('%d sess'#227'o('#245'es) agrupadas no per'#237'odo', [Length(FSessoes)]);
    DotCol := RGB(37, 99, 235);
    if Sel then
    begin
      BgCol := RGB(239, 246, 255);
      BrdCol := RGB(37, 99, 235);
    end
    else
    begin
      BgCol := RGB(248, 250, 252);
      BrdCol := RGB(203, 213, 225);
    end;
  end
  else if (Index - 1 <= High(FSessoes)) then
  begin
    Sess := FSessoes[Index - 1];
    Tit := Sess.Titulo;
    Sub := Sess.Subtitulo;
    if Sess.DentroCulto then
      DotCol := RGB(22, 163, 74)
    else
      DotCol := RGB(100, 116, 139);
    if Sel then
    begin
      BgCol := RGB(239, 246, 255);
      BrdCol := RGB(59, 130, 246);
    end
    else if Sess.DentroCulto then
    begin
      BgCol := RGB(247, 254, 249);
      BrdCol := RGB(187, 247, 208);
    end
    else
    begin
      BgCol := RGB(248, 250, 252);
      BrdCol := RGB(226, 232, 240);
    end;
  end
  else
    Exit;

  DrawSmoothRoundRect(C, CardR, 8, BgCol, BrdCol, 1);

  DotR := Classes.Rect(CardR.Left + 4, CardR.Top + 7, CardR.Left + 8, CardR.Bottom - 7);
  DrawSmoothRoundRect(C, DotR, 2, DotCol, DotCol, 0);

  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  TxtCol := RGB(15, 23, 42);
  C.Font.Color := TxtCol;
  RText := Classes.Rect(CardR.Left + 14, CardR.Top + 6, CardR.Right - 8, CardR.Top + 24);
  DrawText(C.Handle, PChar(Tit), Length(Tit), RText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  C.Font.Style := [];
  C.Font.Color := RGB(71, 85, 105);
  RText := Classes.Rect(CardR.Left + 14, CardR.Top + 25, CardR.Right - 8, CardR.Bottom - 5);
  DrawText(C.Handle, PChar(Sub), Length(Sub), RText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TFormHistoricoCulto.lbSessoesClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FlbSessoes.ItemIndex;
  if (Idx <= 0) or (Idx - 1 > High(FSessoes)) then
    FSessaoSelecionada := ''
  else
    FSessaoSelecionada := FSessoes[Idx - 1].ChaveSessao;
  AplicarFiltroSessaoERenderizar;
end;

function CorModuloClara(const AModulo: string; out APillBg, APillFg, AAccent: TColor): string;
begin
  if AModulo = 'BIBLIA' then
  begin
    Result := 'B'#205'BLIA';
    APillBg := RGB(224, 242, 254); APillFg := RGB(3, 105, 161); AAccent := RGB(2, 132, 199);
  end
  else if AModulo = 'MENSAGEM' then
  begin
    Result := 'MENSAGEM';
    APillBg := RGB(254, 243, 199); APillFg := RGB(146, 64, 14); AAccent := RGB(217, 119, 6);
  end
  else if AModulo = 'HINO' then
  begin
    Result := 'HINO';
    APillBg := RGB(219, 234, 254); APillFg := RGB(29, 78, 216); AAccent := RGB(37, 99, 235);
  end
  else if AModulo = 'DESTAQUE' then
  begin
    Result := 'DESTAQUE';
    APillBg := RGB(243, 232, 255); APillFg := RGB(107, 33, 168); AAccent := RGB(147, 51, 234);
  end
  else
  begin
    Result := AModulo;
    APillBg := RGB(209, 250, 229); APillFg := RGB(6, 95, 70); AAccent := RGB(5, 150, 105);
  end;
end;

procedure TFormHistoricoCulto.lbTimelineDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Reg: THistoricoCultoRegistro;
  CardR, StripR, PillR, RText: TRect;
  BgCol, BrdCol, ModBg, ModFg, ModAccent, CulBg, CulFg: TColor;
  HoraStr, ModLbl, CulLbl, AcaoTag, OpStr: string;
  XCur, PillW: Integer;
begin
  if (Index < 0) or (Index > High(FListaVisivel)) then Exit;
  Reg := FListaVisivel[Index];
  C := FlbTimeline.Canvas;
  C.Brush.Color := clWhite;
  C.FillRect(Rect);

  CardR := Classes.Rect(Rect.Left + 2, Rect.Top + 3, Rect.Right - 4, Rect.Bottom - 3);
  if odSelected in State then
  begin
    BgCol := RGB(239, 246, 255);
    BrdCol := RGB(59, 130, 246);
  end
  else
  begin
    BgCol := clWhite;
    BrdCol := RGB(226, 232, 240);
  end;
  DrawSmoothRoundRect(C, CardR, 8, BgCol, BrdCol, 1);

  ModLbl := CorModuloClara(Reg.Modulo, ModBg, ModFg, ModAccent);
  StripR := Classes.Rect(CardR.Left + 4, CardR.Top + 7, CardR.Left + 8, CardR.Bottom - 7);
  DrawSmoothRoundRect(C, StripR, 2, ModAccent, ModAccent, 0);

  // Linha 1: Hora + Badge Culto + Badge Modulo + Tipo Acao + Operador
  HoraStr := FormatDateTime('dd/mm hh:nn:ss', Reg.DataHora);
  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(15, 23, 42);
  XCur := CardR.Left + 15;
  C.TextOut(XCur, CardR.Top + 7, HoraStr);
  Inc(XCur, C.TextWidth(HoraStr) + 10);

  if Reg.DentroCulto then
  begin
    CulLbl := 'EM CULTO';
    CulBg := RGB(220, 252, 231);
    CulFg := RGB(22, 101, 52);
  end
  else
  begin
    CulLbl := 'FORA HOR'#193'RIO';
    CulBg := RGB(241, 245, 249);
    CulFg := RGB(71, 85, 105);
  end;

  C.Font.Size := 7;
  PillW := C.TextWidth(CulLbl) + 14;
  PillR := Classes.Rect(XCur, CardR.Top + 6, XCur + PillW, CardR.Top + 23);
  DrawSmoothRoundRect(C, PillR, 8, CulBg, CulFg, 1);
  C.Brush.Style := bsClear;
  C.Font.Color := CulFg;
  DrawText(C.Handle, PChar(CulLbl), Length(CulLbl), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  Inc(XCur, PillW + 6);

  if Reg.TipoAcao = 'CRIOU_DESTAQUE' then
    AcaoTag := 'NOVO DESTAQUE'
  else if Reg.TipoAcao = 'EDITOU_DESTAQUE' then
    AcaoTag := 'EDITOU DESTAQUE'
  else if Reg.TipoAcao = 'ABRIU_PPT_HINO' then
    AcaoTag := 'HINO (PPT EXT.)'
  else
    AcaoTag := ModLbl;

  PillW := C.TextWidth(AcaoTag) + 14;
  PillR := Classes.Rect(XCur, CardR.Top + 6, XCur + PillW, CardR.Top + 23);
  DrawSmoothRoundRect(C, PillR, 8, ModBg, ModFg, 1);
  C.Brush.Style := bsClear;
  C.Font.Color := ModFg;
  DrawText(C.Handle, PChar(AcaoTag), Length(AcaoTag), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  OpStr := Reg.OperadorNome;
  C.Font.Style := [];
  C.Font.Color := RGB(100, 116, 139);
  RText := Classes.Rect(PillR.Right + 8, CardR.Top + 6, CardR.Right - 10, CardR.Top + 23);
  DrawText(C.Handle, PChar(OpStr), Length(OpStr), RText,
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  // Linha 2: Titulo Resumo
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(15, 23, 42);
  RText := Classes.Rect(CardR.Left + 15, CardR.Top + 26, CardR.Right - 10, CardR.Top + 44);
  DrawText(C.Handle, PChar(Reg.TituloResumo), Length(Reg.TituloResumo), RText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  // Linha 3: Detalhes / Culto
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(71, 85, 105);
  RText := Classes.Rect(CardR.Left + 15, CardR.Top + 45, CardR.Right - 10, CardR.Bottom - 5);
  if Reg.Detalhes <> '' then
    OpStr := Reg.Detalhes + '  '#149'  ' + Reg.NomeCultoRef
  else
    OpStr := Reg.NomeCultoRef;
  DrawText(C.Handle, PChar(OpStr), Length(OpStr), RText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TFormHistoricoCulto.lbTimelineClick(Sender: TObject);
begin
  AtualizarInspetor;
end;

procedure TFormHistoricoCulto.lbTimelineDblClick(Sender: TObject);
var
  Reg: THistoricoCultoRegistro;
begin
  if ObterRegistroSelecionado(Reg) then
    NavegarParaRegistro(Reg, False);
end;

procedure TFormHistoricoCulto.pbInspHeaderPaint(Sender: TObject);
var
  C: TCanvas;
  W, H: Integer;
  Reg: THistoricoCultoRegistro;
  BgCol, BrdCol, TxtCol: TColor;
  Txt: string;
  RText: TRect;
begin
  if FpbInspHeader = nil then Exit;
  W := FpbInspHeader.ClientWidth;
  H := FpbInspHeader.ClientHeight;
  if (W < 20) or (H < 10) then Exit;

  C := FpbInspHeader.Canvas;
  if ObterRegistroSelecionado(Reg) then
  begin
    if Reg.DentroCulto then
    begin
      BgCol := RGB(220, 252, 231);
      BrdCol := RGB(34, 197, 94);
      TxtCol := RGB(22, 101, 52);
      Txt := 'EM CULTO  '#149'  ' + Reg.Modulo;
    end
    else
    begin
      BgCol := RGB(241, 245, 249);
      BrdCol := RGB(148, 163, 184);
      TxtCol := RGB(51, 65, 85);
      Txt := 'FORA DE HOR'#193'RIO  '#149'  ' + Reg.Modulo;
    end;
  end
  else
  begin
    BgCol := RGB(248, 250, 252);
    BrdCol := RGB(203, 213, 225);
    TxtCol := RGB(100, 116, 139);
    Txt := 'NENHUM ITEM SELECIONADO';
  end;

  DrawSmoothRoundRect(C, Rect(0, 0, W, H), 8, BgCol, BrdCol, 1);
  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := TxtCol;
  RText := Classes.Rect(10, 0, W - 10, H);
  DrawText(C.Handle, PChar(Txt), Length(Txt), RText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormHistoricoCulto.cboPeriodoDataChange(Sender: TObject);
begin
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.btnFiltroCultoClick(Sender: TObject);
var
  Btn: TWebButton;
begin
  if not (Sender is TWebButton) then Exit;
  Btn := TWebButton(Sender);
  case Btn.Tag of
    1: FFiltroEmCulto := 'CULTO';
    2: FFiltroEmCulto := 'FORA';
  else
    FFiltroEmCulto := 'ALL';
  end;
  AtualizarEstiloBotoesFiltro;
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.btnFiltroModuloClick(Sender: TObject);
var
  Btn: TWebButton;
begin
  if not (Sender is TWebButton) then Exit;
  Btn := TWebButton(Sender);
  case Btn.Tag of
    1: FFiltroModulo := 'BIBLIA';
    2: FFiltroModulo := 'MENSAGEM';
    3: FFiltroModulo := 'HINO';
    4: FFiltroModulo := 'DESTAQUE';
    5: FFiltroModulo := 'MIDIAS';
  else
    FFiltroModulo := 'ALL';
  end;
  AtualizarEstiloBotoesFiltro;
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.edtBuscaChange(Sender: TObject);
begin
  FTimerBusca.Enabled := False;
  FTimerBusca.Enabled := True;
end;

procedure TFormHistoricoCulto.tmrBuscaTimer(Sender: TObject);
begin
  FTimerBusca.Enabled := False;
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.tmrStatusTimer(Sender: TObject);
begin
  if Visible then
    AtualizarBannerStatusAgora;
end;

procedure TFormHistoricoCulto.btnAtualizarClick(Sender: TObject);
begin
  RecarregarHistorico;
end;

procedure TFormHistoricoCulto.btnConfigHorariosClick(Sender: TObject);
var
  Frm: TForm;
begin
  GerenciadorAbas.AbrirAba(TFormConfiguracoes, 'Configura'#231#245'es', Frm);
  if Frm is TFormConfiguracoes then
    TFormConfiguracoes(Frm).AbrirAbaHorariosCulto;
end;

procedure TFormHistoricoCulto.btnReclassificarClick(Sender: TObject);
var
  Qtd: Integer;
  Erro: string;
begin
  if not WebConfirmar('Reclassificar pela Agenda Atual?',
    'Deseja recalcular os carimbos "Em Culto" / "Fora de Hor'#225'rio" de todo o hist'#243'rico conforme os hor'#225'rios cadastrados em Configura'#231#245'es?',
    'Sim, Reclassificar', 'Cancelar') then
    Exit;

  if ReclassificarHistoricoPelaAgendaAtual(Qtd, Erro) then
  begin
    RecarregarHistorico;
    WebSucesso(Format('Reclassifica'#231#227'o conclu'#237'da: %d registro(s) atualizado(s).', [Qtd]),
      'Agenda Aplicada');
  end
  else
    WebErro('Falha ao reclassificar:' + #13#10 + Erro);
end;

procedure TFormHistoricoCulto.btnExportarClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  IsHtml: Boolean;
  NomeArq, TitRel: string;
begin
  if Length(FListaVisivel) = 0 then
  begin
    WebAlerta('N'#227'o h'#225' registros vis'#237'veis na timeline para exportar.', 'Lista Vazia', wdkInfo);
    Exit;
  end;

  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := 'Exportar Relat'#243'rio do Hist'#243'rico de Cultos';
    Dlg.Filter := 'Relat'#243'rio HTML Interativo (*.html)|*.html|Arquivo de Texto (*.txt)|*.txt';
    Dlg.DefaultExt := 'html';
    Dlg.FileName := 'Historico_Culto_' + FormatDateTime('yyyy_mm_dd_hhnn', Now) + '.html';
    if not Dlg.Execute then Exit;
    NomeArq := Dlg.FileName;
  finally
    Dlg.Free;
  end;

  IsHtml := SameText(ExtractFileExt(NomeArq), '.html') or SameText(ExtractFileExt(NomeArq), '.htm');
  TitRel := 'Relat'#243'rio de Hist'#243'rico de Cultos - Letras Utility';
  if ExportarHistoricoCultoArquivo(NomeArq, FListaVisivel, TitRel, IsHtml) then
  begin
    if WebConfirmar('Relat'#243'rio Exportado',
       'Arquivo salvo com sucesso em:' + #13#10 + NomeArq + #13#10#13#10 + 'Deseja abrir agora?',
       'Abrir Relat'#243'rio', 'Fechar') then
      ShellExecute(Handle, 'open', PChar(NomeArq), nil, nil, SW_SHOWNORMAL);
  end
  else
    WebErro('N'#227'o foi poss'#237'vel salvar o arquivo em:' + #13#10 + NomeArq);
end;

procedure TFormHistoricoCulto.NavegarParaRegistro(const AReg: THistoricoCultoRegistro;
  AProjetarAgora: Boolean);
var
  Frm: TForm;
  Pres: TFormApresentadorHino;
  qr: TIB_Query;
  Cam, Num, Tit, Aut, Pas, LetraTxt, ChaveLimpa: string;
  NovoId: Integer;
  Cfg: THinoConfigGeral;
  P: Integer;
  IdMsgStr, ParStr: string;
begin
  if AReg.Modulo = 'BIBLIA' then
  begin
    GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
    if Frm is TFormBibliaMens then
      TFormBibliaMens(Frm).AbrirReferenciaBiblia(AReg.RefChave, AProjetarAgora);
  end
  else if AReg.Modulo = 'MENSAGEM' then
  begin
    GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
    if Frm is TFormBibliaMens then
    begin
      if UpperCase(Copy(AReg.RefChave, 1, 7)) = 'ESTUDO:' then
        TFormBibliaMens(Frm).AbrirEstudoPorID(AReg.RefId, AProjetarAgora)
      else if (AReg.RefId > 0) and (Pos('|', AReg.RefChave) = 0) then
      begin
        ChaveLimpa := AReg.RefChave;
        if Pos(':', ChaveLimpa) > 0 then
          ChaveLimpa := Copy(ChaveLimpa, Pos(':', ChaveLimpa) + 1, MaxInt);
        TFormBibliaMens(Frm).AbrirMensagemWmbPorID(AReg.RefId, StrToIntDef(Trim(ChaveLimpa), 1), AProjetarAgora);
      end
      else
      begin
        P := Pos('|', AReg.RefChave);
        if P > 0 then
        begin
          IdMsgStr := Copy(AReg.RefChave, 1, P - 1);
          ParStr := Copy(AReg.RefChave, P + 1, MaxInt);
          if StrToIntDef(IdMsgStr, 0) > 0 then
            TFormBibliaMens(Frm).AbrirMensagemWmbPorID(StrToIntDef(IdMsgStr, 0), StrToIntDef(ParStr, 1), AProjetarAgora);
        end
        else if AReg.RefId > 0 then
          TFormBibliaMens(Frm).AbrirEstudoPorID(AReg.RefId, AProjetarAgora);
      end;
    end;
  end
  else if AReg.Modulo = 'HINO' then
  begin
    if (dmDados <> nil) and dmDados.cnMestre.Connected and
       ((AReg.RefId > 0) or (AReg.RefChave <> '')) then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := dmDados.cnMestre;
        qr.IB_Transaction := dmDados.IB_Transaction1;
        if AReg.RefId > 0 then
          qr.SQL.Text := Format('SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE ID_HINO = %d', [AReg.RefId])
        else
        begin
          qr.SQL.Text := 'SELECT FIRST 1 ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(:CAM)';
          qr.ParamByName('CAM').AsString := AReg.RefChave;
        end;
        qr.Open;
        if not qr.IsEmpty then
        begin
          NovoId := qr.FieldByName('ID_HINO').AsInteger;
          Num := Trim(qr.FieldByName('NUMERO').AsString);
          Tit := Trim(qr.FieldByName('TITULO').AsString);
          Aut := Trim(qr.FieldByName('AUTOR').AsString);
          Pas := Trim(qr.FieldByName('PASTA').AsString);
          Cam := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
          LetraTxt := qr.FieldByName('LETRA_TEXTO').AsString;
          qr.Close;

          Cfg := LerConfigApresentacaoHinos;
          if Cfg.UsarApresentadorNativo or (AReg.TipoAcao = 'PROJETOU_HINO') then
          begin
            Pres := AbrirApresentadorHinoEmAba(NovoId, Cam, Num, Tit, Aut, Pas, LetraTxt);
            if AProjetarAgora and (Pres <> nil) then
              Pres.MiniplayerIrParaSlide(Pres.SelSlideIdx, True);
            Exit;
          end
          else
          begin
            dmDados.AbrirArquivoPowerPoint(Cam);
            Exit;
          end;
        end;
      finally
        qr.Free;
      end;
    end;
    GerenciadorAbas.AbrirAba(TFormHinos, 'Letras de Hinos', Frm);
  end
  else if AReg.Modulo = 'DESTAQUE' then
  begin
    if AReg.RefId > 0 then
    begin
      GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque,
        'Destaque: ' + AReg.TituloResumo, 'DESTAQUE_' + IntToStr(AReg.RefId), Frm);
      if Frm is TFormCadDestaque then
      begin
        if TFormCadDestaque(Frm).IdDestaque <> AReg.RefId then
        begin
          if (TFormCadDestaque(Frm).IdDestaque > 0) and (not Frm.CloseQuery) then
            Exit;
          TFormCadDestaque(Frm).CarregarDestaque(AReg.RefId);
        end;
        if AProjetarAgora then
          TFormCadDestaque(Frm).ProjetarLowerThirdOvl3;
      end;
    end
    else
      GerenciadorAbas.AbrirAba(TFormDestaques, 'Destaques do Culto', Frm);
  end
  else if AReg.Modulo = 'MATERIA' then
  begin
    GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
    if (Frm is TFormMaterias) and (AReg.RefId > 0) then
    begin
      if AProjetarAgora then
        TFormMaterias(Frm).ProjetarMateriaPorIDRemoto(AReg.RefId, False, '', 0)
      else
        TFormMaterias(Frm).SelecionarMateriaPorID(AReg.RefId);
    end;
  end
  else if AReg.Modulo = 'IMAGEM' then
  begin
    GerenciadorAbas.AbrirAba(TFormVisualizadorImagens, 'Visualizador de Imagens', Frm);
    if (Frm is TFormVisualizadorImagens) and (AReg.RefChave <> '') and FileExists(AReg.RefChave) then
      TFormVisualizadorImagens(Frm).AbrirImagemExterna(AReg.RefChave, AProjetarAgora);
  end;
end;

procedure TFormHistoricoCulto.btnInspAbrirClick(Sender: TObject);
var
  Reg: THistoricoCultoRegistro;
begin
  if ObterRegistroSelecionado(Reg) then
    NavegarParaRegistro(Reg, False);
end;

procedure TFormHistoricoCulto.btnInspReprojetarClick(Sender: TObject);
var
  Reg: THistoricoCultoRegistro;
begin
  if ObterRegistroSelecionado(Reg) then
    NavegarParaRegistro(Reg, True);
end;

procedure TFormHistoricoCulto.btnInspCopiarClick(Sender: TObject);
var
  Reg: THistoricoCultoRegistro;
  Txt: string;
begin
  if not ObterRegistroSelecionado(Reg) then Exit;
  Txt := Reg.TituloResumo + #13#10 +
         FormatDateTime('dd/mm/yyyy hh:nn:ss', Reg.DataHora) + ' | ' + Reg.NomeCultoRef;
  if Reg.ConteudoCompleto <> '' then
    Txt := Txt + #13#10#13#10 + Reg.ConteudoCompleto;
  Clipboard.AsText := Txt;
  WebSucesso('Texto do registro copiado para a '#193'rea de Transfer'#234'ncia!', 'Copiado');
end;

procedure TFormHistoricoCulto.btnInspExcluirClick(Sender: TObject);
var
  Reg: THistoricoCultoRegistro;
begin
  if UpperCase(Trim(udmDados.G_Permissao)) <> 'ADMIN' then
  begin
    WebAlerta('Apenas administradores podem excluir registros do hist'#243'rico.', 'Acesso Negado');
    Exit;
  end;
  if not ObterRegistroSelecionado(Reg) then Exit;
  if WebConfirmarExclusao('Excluir Registro?',
     'Deseja remover este item do hist'#243'rico?' + #13#10 + Reg.TituloResumo,
     'Sim, Excluir', 'Cancelar') then
  begin
    if ExcluirRegistroHistoricoCulto(Reg.IdHistorico) then
      RecarregarHistorico;
  end;
end;

procedure TFormHistoricoCulto.btnLimparForaClick(Sender: TObject);
var
  Qtd: Integer;
begin
  if UpperCase(Trim(udmDados.G_Permissao)) <> 'ADMIN' then
  begin
    WebAlerta('Apenas administradores podem limpar o hist'#243'rico fora de culto.', 'Acesso Negado');
    Exit;
  end;
  if WebConfirmarExclusao('Limpar A'#231#245'es Fora do Culto?',
     'Isso apagar'#225' apenas os registros marcados como "Fora do Hor'#225'rio de Culto", mantendo intacto tudo o que aconteceu durante os cultos.',
     'Sim, Limpar Fora do Hor'#225'rio', 'Cancelar') then
  begin
    if LimparHistoricoForaDeCulto(Qtd) then
    begin
      RecarregarHistorico;
      WebSucesso(Format('Removidos %d registro(s) fora de hor'#225'rio.', [Qtd]), 'Limpeza Conclu'#237'da');
    end;
  end;
end;

end.
