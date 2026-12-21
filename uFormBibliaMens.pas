unit uFormBibliaMens;



interface



uses

  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,

  StdCtrls, ExtCtrls, ComCtrls, Grids, ShellAPI, IB_Components, IB_Access, IB_Grid,

  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput, uWebTabBar, uWebToggle, uWebListBox, uProjectionManager, uEscriturasComum;


type

  TFormBibliaMens = class(TForm)

    pnlTop: TWebPanel;

    lblTitulo: TWebLabel;

    lblSubTitulo: TWebLabel;

    lblBuscaRapida: TWebLabel;

    edtBuscaRapida: TWebEdit;

    btnBuscarRapido: TWebButton;

    btnLimparBusca: TWebButton;

    lblMonitor: TWebLabel;

    cboMonitores: TWebComboBox;

    btnEditarLayout: TWebButton;

    btnFecharExibicao: TWebButton;

    tabBarBibliaMens: TWebTabBar;

    pnlStudioDeck: TWebPanel;

    pnlMonitorPreview: TWebPanel;

    pnlHeaderPreview: TWebPanel;

    lblHeaderPreview: TWebLabel;

    pnlBoxPreview: TWebPanel;

    imgPreview: TImage;

    pnlFooterPreview: TWebPanel;

    lblInfoPreview: TWebLabel;

    pnlCenterSwitcher: TWebPanel;

    btnProjetar: TWebButton;

    btnVersAnt: TWebButton;

    btnVersProx: TWebButton;

    btnBlackout: TWebButton;

    btnFixarFila: TWebButton;

    chkSincronizarTelao: TWebToggle;

    lblAtalhosHint: TWebLabel;

    pnlMonitorProgram: TWebPanel;

    pnlHeaderProgram: TWebPanel;

    lblHeaderProgram: TWebLabel;

    pnlBoxProgram: TWebPanel;

    imgProgram: TImage;

    pnlFooterProgram: TWebPanel;

    lblInfoProgram: TWebLabel;

    pgcBibliaMens: TPageControl;

    tsBiblia: TTabSheet;

    pnlCentral: TWebPanel;

    pnlColLivros: TWebPanel;

    pnlTopoLivros: TWebPanel;

    btnTestTodos: TWebButton;

    btnTestAT: TWebButton;

    btnTestNT: TWebButton;

    lblFiltroLivro: TWebLabel;

    edtFiltroLivro: TWebEdit;

    grdLivros: TWebGrid;

    pnlColCapitulos: TWebPanel;

    pnlTopoCapitulos: TWebPanel;

    lblTituloCapitulos: TWebLabel;

    dgCapitulos: TDrawGrid;

    pnlColVersiculos: TWebPanel;

    pnlTopoVersiculos: TWebPanel;

    lblTituloVersiculos: TWebLabel;

    lblRoteiro: TWebLabel;

    cboRoteiroCulto: TWebComboBox;

    btnLimparRoteiro: TWebButton;

    grdVersiculos: TWebGrid;

    tsMensagens: TTabSheet;

    pnlMensagensWrap: TWebPanel;

    pnlColCatMensagens: TWebPanel;

    pnlTopoCatMensagens: TWebPanel;

    lblCatMsgHeader: TWebLabel;

    lblAnoCatMsg: TWebLabel;

    cboAnoMensagens: TWebComboBox;

    lblFiltroCatMsg: TWebLabel;

    edtFiltroTituloMsg: TWebEdit;

    btnLimparFiltroMsg: TWebButton;

    btnImportarMensagens: TWebButton;

    lbCatMensagens: TWebListBox;

    pnlColLeitorMensagem: TWebPanel;

    pnlTopoLeitorMensagem: TWebPanel;

    lblTituloMensagemAtiva: TWebLabel;

    lblIrParaPar: TWebLabel;

    edtIrParaPar: TWebEdit;

    btnIrParaPar: TWebButton;

    edtBuscaInternaMsg: TWebEdit;

    btnMsgProjetarPar: TWebButton;

    btnMsgAddEstudo: TWebButton;

    lbParagrafosMensagem: TWebListBox;

    btnMsgAbrirSelecao: TWebButton;

    qrLivros: TIB_Query;

    dsLivros: TIB_DataSource;

    qrVersiculos: TIB_Query;

    dsVersiculos: TIB_DataSource;

    btnEscondeProjetor: TWebButton;

    procedure FormCreate(Sender: TObject);

    procedure FormDestroy(Sender: TObject);

    procedure FormShow(Sender: TObject);

    procedure FormResize(Sender: TObject);

    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

    procedure tabBarBibliaMensTabChange(Sender: TObject);

    procedure pgcBibliaMensChange(Sender: TObject);

    procedure qrLivrosAfterScroll(IB_Dataset: TIB_Dataset);

    procedure qrVersiculosAfterScroll(IB_Dataset: TIB_Dataset);

    procedure dgCapitulosDrawCell(Sender: TObject; ACol, ARow: Integer;

      Rect: TRect; State: TGridDrawState);

    procedure dgCapitulosSelectCell(Sender: TObject; ACol, ARow: Integer;

      var CanSelect: Boolean);

    procedure btnTestTodosClick(Sender: TObject);

    procedure btnTestATClick(Sender: TObject);

    procedure btnTestNTClick(Sender: TObject);

    procedure edtFiltroLivroChange(Sender: TObject);

    procedure edtBuscaRapidaKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnBuscarRapidoClick(Sender: TObject);

    procedure btnLimparBuscaClick(Sender: TObject);

    procedure btnProjetarClick(Sender: TObject);

    procedure btnVersAntClick(Sender: TObject);

    procedure btnVersProxClick(Sender: TObject);

    procedure btnBlackoutClick(Sender: TObject);

    procedure btnEditarLayoutClick(Sender: TObject);

    procedure btnFecharExibicaoClick(Sender: TObject);

    procedure btnFixarFilaClick(Sender: TObject);
    procedure btnLowerThirdOvl3Click(Sender: TObject);
    procedure btnAddAgendaClick(Sender: TObject);

    procedure btnLimparRoteiroClick(Sender: TObject);

    procedure cboRoteiroCultoChange(Sender: TObject);

    procedure cboMonitoresChange(Sender: TObject);

    procedure grdVersiculosDblClick(Sender: TObject);

    procedure grdVersiculosKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure grdLivrosCellClick(Sender: TObject; ACol, ARow: Longint;
               AButton: TMouseButton; AShift: TShiftState);

    procedure grdLivrosKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    { Aba 2: Busca na Biblia }

    { Aba 3: Mensagens }

    procedure cboAnoMensagensChange(Sender: TObject);

    procedure edtFiltroTituloMsgChange(Sender: TObject);

    procedure btnLimparFiltroMsgClick(Sender: TObject);

    procedure btnImportarMensagensClick(Sender: TObject);

    procedure ProgressoImportacao(const AMensagem: string; AAtual, ATotal: Integer);

    procedure lbCatMensagensDrawItem(Control: TWinControl; Index: Integer;

      Rect: TRect; State: TOwnerDrawState);

    procedure lbCatMensagensClick(Sender: TObject);

    procedure edtIrParaParKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnIrParaParClick(Sender: TObject);

    procedure edtBuscaInternaMsgChange(Sender: TObject);

    procedure lbParagrafosMensagemMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure lbParagrafosMensagemDrawItem(Control: TWinControl;

      Index: Integer; Rect: TRect; State: TOwnerDrawState);

    procedure lbParagrafosMensagemClick(Sender: TObject);

    procedure lbParagrafosMensagemKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnMsgProjetarParClick(Sender: TObject);

    procedure btnMsgAddEstudoClick(Sender: TObject);

    { Aba 4: Busca nas Mensagens }

    procedure btnMsgAbrirSelecaoClick(Sender: TObject);

    { Aba 5: Estudo }

    procedure btnEscondeProjetorClick(Sender: TObject);

  private
    { Fila do culto (Agenda do Culto: Biblia, Mensagem e itens de Estudo) }
    FPnlFila: TWebPanel;
    FLblFila: TWebLabel;
    FBtnFilaAtualizar: TWebButton;
    FLbFila: TWebListBox;
    FItensFila: TList;
    FBtnAbrirPesquisa: TWebButton;
    FPnlConteudo: TPanel;
    { Leitura dos versiculos (substitui a grade; qrVersiculos continua sendo o cursor) }
    FLbVersiculos: TWebListBox;
    FItensVersiculos: TList;
    { Leitor de Mensagens: linhas da lista (paragrafo longo ocupa varias) }
    FLinhasMsg: TList;
    FLarguraMsg: Integer;
    FLinhaHMsg: Integer;

    FCarregando: Boolean;
    FInicializado: Boolean;

    FFiltroTestamento: string;

    FLivroAtualID: Integer;

    FLivroAtualNome: string;

    FLivroAtualAbrev: string;

    FLivroAtualTest: string;

    FLivroAtualQtdCap: Integer;

    FCapituloAtual: Integer;

    FModoBuscaPalavra: Boolean;



    { Estado do Preview Unificado (alimentado pela aba ativa) }

    FPreviewRef: string;

    FPreviewTestamento: string;

    FPreviewNomeLivro: string;

    FPreviewCapitulo: Integer;

    FPreviewVersiculo: Integer;

    FPreviewTexto: string;
    FPreviewMsgId: Integer;
    FBtnLowerThirdOvl3: TWebButton;
    FBtnAddAgenda: TWebButton;
    FBtnSplitDual: TWebButton;
    FDualAtivo: Boolean;
    FDualEsqRef: string;
    FDualEsqTipo: string;
    FDualEsqSub: string;
    FDualEsqTexto: string;



    { Estado ao vivo no Telao (Program) }

    FTelaoAtivo: Boolean;

    FBlackoutAtivo: Boolean;

    FProgRef: string;

    FProgTestamento: string;

    FProgNomeLivro: string;

    FProgCapitulo: Integer;

    FProgVersiculo: Integer;

    FProgTexto: string;
    FProgMsgId: Integer;
    FProgDualAtivo: Boolean;
    FProgDualEsqRef: string;
    FProgDualEsqTipo: string;
    FProgDualEsqSub: string;
    FProgDualEsqTexto: string;



    { Listas das 4 novas abas }

    FCatMensagens: TList;

    FParagrafosMsgAtiva: TList;

    FMensagemAtiva: TItemCatMensagem;

    FPalavrasBuscaInternaMsg: TStringList;



    FTabWmbExiste: Integer;
    FTimerFiltroLivro: TTimer;
    FTimerFiltroMsg: TTimer;
    FTimerFiltroIntMsg: TTimer;
    procedure TimerFiltroLivroTimer(Sender: TObject);
    procedure TimerFiltroMsgTimer(Sender: TObject);
    procedure TimerFiltroIntMsgTimer(Sender: TObject);
    function TabelaWmbMensagensExiste: Boolean;
    procedure GarantirInicializacaoBiblia;

    procedure AjustarLayoutStudio;

    procedure CarregarMonitores;

    procedure FiltrarLivros;

    procedure AtualizarGradeCapitulos;

    procedure CarregarCapitulo(ALivroID, ACapitulo: Integer; AVersiculoAlvo: Integer = 1);

    procedure SincronizarPreviewDaAbaAtiva;

    procedure AtualizarMonitorPreview;

    procedure AtualizarMonitorProgram;

    procedure RenderizarSlideBiblia(ABmp: TBitmap; AW, AH: Integer;

      const AReferencia, ATestamento, ANomeLivro: string;

      ACapitulo, AVersiculo: Integer; const ATexto: string;

      ABlackout, AModoEspera: Boolean);
    procedure RenderizarSlideDualCompare(ABmp: TBitmap; AW, AH: Integer;
      const AEsqRef, AEsqTipo, AEsqSub, AEsqTexto,
            ADirRef, ADirTipo, ADirSub, ADirTexto: string;
      ABlackout: Boolean);
    procedure btnSplitDualClick(Sender: TObject);
    procedure AtualizarBotaoSplitDual;

    procedure ExecutarBuscaRapida(AProjetarImediato: Boolean = False);

    function RemoverAcentos(const S: string): string;

        procedure OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnProjectionEncerrada(Sender: TObject; ANovoDono: TProgramOwner);

    procedure AtualizarEstiloBotoesTestamento;

    { Rotinas das novas abas }

    procedure InicializarCombosBuscaEMensagens;

    procedure CarregarCatalogoMensagens;

    procedure CarregarParagrafosMensagem(AMensagem: TItemCatMensagem; AParagrafoAlvo: Integer = 1);

    procedure ProjetarBitmapTelaoSuave(ABitmap: TBitmap; AAtivarJanelaTelao: Boolean);
    procedure AjustarSwitcherStudio;

    procedure CriarPainelFila;
    procedure AjustarCabecalhoVersiculos;
    procedure AjustarBarraLeitorMensagem;
    procedure FilaDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure FilaClick(Sender: TObject);
    procedure FilaDblClick(Sender: TObject);
    procedure FilaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AtivarItemFila(AIndex: Integer; AProjetar: Boolean);
    procedure btnFilaAtualizarClick(Sender: TObject);
    procedure btnAbrirPesquisaClick(Sender: TObject);
    procedure OnAgendaAlterada(Sender: TObject);
    procedure CriarListaVersiculos;
    procedure PreencherListaVersiculos;
    procedure SincronizarListaVersiculos;
    function AlturaVersiculo(AIndex: Integer): Integer;
    function MedirVersiculo(AIndex: Integer; out ATamFonte: Integer): Integer;
    procedure RecalcularAlturasVersiculos;
    procedure VersiculosMeasureItem(Control: TWinControl; Index: Integer; var Height: Integer);
    procedure VersiculosDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure VersiculosClick(Sender: TObject);
    procedure VersiculosDblClick(Sender: TObject);
    procedure VersiculosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function LarguraTextoMsg: Integer;
    procedure LimparLinhasMsg;
    procedure MontarLinhasMsg;
    procedure ConferirLarguraMsg;
    function AlturaLinhaMsg(AIndex: Integer): Integer;
    function LinhaDoParagrafoMsg(AItem: TObject; AUltima: Boolean): Integer;
    procedure SelecionarParagrafoMsg(AIndiceLinha: Integer);
    function MoverParagrafoMsg(ADelta: Integer): Boolean;
  public

    { Public declarations }

    procedure DefinirItemPreview(const ARef, ATest, ALivro: string;

      ACap, AVers: Integer; const ATexto: string; AMsgId: Integer = 0);

    procedure ProjetarPreviewAtual(AAtivarJanelaTelao: Boolean = False);

    procedure AbrirFormSelecaoParagrafos(const AMsgId: Integer;

      const ACodigo, ATitulo, AData, ALocal: string;

      const AParFoco: Integer; const AResumo: string = '');

    { Agenda do Culto -> estudo: abre a Fila nos itens do estudo (e projeta o primeiro) }
    procedure AbrirEstudoNaFila(AIdEstudo: Integer; AProjetarPrimeiro: Boolean = False);
    procedure AbrirReferenciaBiblia(const ARef: string; AProjetar: Boolean = False);
    procedure AbrirMensagemWmbPorID(AIdMsg: Integer; AParFoco: Integer = 1; AProjetar: Boolean = False);
    { Pontes usadas pela Pesquisa nas Escrituras (uFormPesquisaEscrituras) }
    procedure AbrirCapituloBiblia(AIdLivro, ACapitulo, AVersiculo: Integer);
    procedure AbrirMensagemNoLeitor(AIdMensagem, ANumParagrafo: Integer);
    procedure RecarregarFilaCulto;

  end;



var

  FormBibliaMens: TFormBibliaMens;



implementation



uses

  Math, SyncObjs, udmDados, uFormExibicao, uFormEditorBiblia, uWebDialog, uAtualizaRelease, uFormSelecaoParagrafosMsg,

  uFormAguarde, uImportadorMensagens, uVMixContracts, uGtTitler, uTextoUtils, uTransicao,
  uHistoricoCultoService, uFormAgendaCulto, uZipWriterNativo, uFormPesquisaEscrituras;

const
  TAM_FONTE_VERSICULO = 11;   { pt: texto dos versiculos na leitura }
  MSG_FONTE = 10;             { pt: texto dos paragrafos no leitor de Mensagens }
  MSG_TOPO_1A = 30;           { cabecalho (selo + titulo) na primeira linha do paragrafo }
  MSG_TOPO_CONT = 0;          { continuacao: as linhas seguem no mesmo passo }
  MSG_BASE = 10;
  MSG_ALTURA_MAX = 255;       { a ListBox guarda a altura num byte }

type
  { Uma linha da lista de paragrafos: o paragrafo inteiro ou um pedaco dele }
  TLinhaMsg = class
  public
    Item: TItemParagrafoMsg;
    Linhas: TStringList;
    Primeira, Ultima: Boolean;
    constructor Create;
    destructor Destroy; override;
  end;

  TTipoItemFila = (tfBiblia, tfMensagem, tfEstudo, tfEstudoItem);

  { Item da Fila do culto na coluna da direita }
  TItemFilaCulto = class
  public
    Tipo: TTipoItemFila;
    IdAgenda: Integer;
    Titulo: string;
    Subtitulo: string;
    RefId: Integer;
    RefChave: string;
    Concluido: Boolean;
    EstTipoItem: string;
    EstReferencia: string;
    EstSubtitulo: string;
    EstTexto: string;
    EstCapitulo: Integer;
    EstVersiculo: Integer;
    EstNumParagrafo: Integer;
  end;

{$R *.dfm}






function TFormBibliaMens.RemoverAcentos(const S: string): string;
begin
  Result := uTextoUtils.RemoverAcentos(S);
end;

function TFormBibliaMens.TabelaWmbMensagensExiste: Boolean;
begin
  if FTabWmbExiste = 1 then
  begin
    Result := True;
    Exit;
  end;
  Result := TabelaExiste('WMB_MENSAGENS');
  if Result then
    FTabWmbExiste := 1;
end;


procedure TFormBibliaMens.TimerFiltroLivroTimer(Sender: TObject);
begin
  if FTimerFiltroLivro <> nil then
    FTimerFiltroLivro.Enabled := False;
  if not FCarregando then
    FiltrarLivros;
end;

procedure TFormBibliaMens.TimerFiltroMsgTimer(Sender: TObject);
begin
  if FTimerFiltroMsg <> nil then
    FTimerFiltroMsg.Enabled := False;
  CarregarCatalogoMensagens;
end;

procedure TFormBibliaMens.TimerFiltroIntMsgTimer(Sender: TObject);
begin
  if FTimerFiltroIntMsg <> nil then
    FTimerFiltroIntMsg.Enabled := False;
  if FMensagemAtiva <> nil then
    CarregarParagrafosMensagem(FMensagemAtiva, 1);
end;












procedure TFormBibliaMens.FormCreate(Sender: TObject);

begin

  FCarregando := True;

  FInicializado := False;

  FFiltroTestamento := '';

  FLivroAtualID := 19;

  FLivroAtualNome := 'Salmos';

  FLivroAtualAbrev := 'Sl';

  FLivroAtualTest := 'AT';

  FLivroAtualQtdCap := 150;

  FCapituloAtual := 23;

  FModoBuscaPalavra := False;

  FTelaoAtivo := False;

  FBlackoutAtivo := False;



  FPreviewRef := 'Salmos 23:1';

  FPreviewTestamento := 'AT';

  FPreviewNomeLivro := 'Salmos';

  FPreviewCapitulo := 23;

  FPreviewVersiculo := 1;

  FPreviewTexto := 'O SENHOR '#233' o meu pastor, nada me faltar'#225'.';








  FCatMensagens := TList.Create;

  FParagrafosMsgAtiva := TList.Create;

  FMensagemAtiva := nil;

  FPalavrasBuscaInternaMsg := TStringList.Create;










  FTabWmbExiste := -1;

  FTimerFiltroLivro := TTimer.Create(Self);
  FTimerFiltroLivro.Enabled := False;
  FTimerFiltroLivro.Interval := 180;
  FTimerFiltroLivro.OnTimer := TimerFiltroLivroTimer;

  FTimerFiltroMsg := TTimer.Create(Self);
  FTimerFiltroMsg.Enabled := False;
  FTimerFiltroMsg.Interval := 220;
  FTimerFiltroMsg.OnTimer := TimerFiltroMsgTimer;

  FTimerFiltroIntMsg := TTimer.Create(Self);
  FTimerFiltroIntMsg.Enabled := False;
  FTimerFiltroIntMsg.Interval := 200;
  FTimerFiltroIntMsg.OnTimer := TimerFiltroIntMsgTimer;




  lbCatMensagens.DoubleBuffered := True;

  lbParagrafosMensagem.DoubleBuffered := True;
  FLinhasMsg := TList.Create;



  if (pnlCenterSwitcher <> nil) and (FBtnLowerThirdOvl3 = nil) then
  begin
    FBtnLowerThirdOvl3 := TWebButton.Create(Self);
    FBtnLowerThirdOvl3.Name := 'btnLowerThirdOvl3';
    FBtnLowerThirdOvl3.Parent := pnlCenterSwitcher;
    FBtnLowerThirdOvl3.ButtonStyle := wbsAmber;
    FBtnLowerThirdOvl3.Caption := 'Lower-Third Ovl 3';
    FBtnLowerThirdOvl3.Hint := 'Exibe ou alterna o verso/cita??????o atual em Lower-Third no Overlay 3 (vMix)';
    FBtnLowerThirdOvl3.ShowHint := True;
    FBtnLowerThirdOvl3.OnClick := btnLowerThirdOvl3Click;
    if chkSincronizarTelao <> nil then
      FBtnLowerThirdOvl3.TabOrder := chkSincronizarTelao.TabOrder + 1;
  end;
  if (pnlCenterSwitcher <> nil) and (FBtnAddAgenda = nil) then
  begin
    FBtnAddAgenda := TWebButton.Create(Self);
    FBtnAddAgenda.Name := 'btnAddAgenda';
    FBtnAddAgenda.Parent := pnlCenterSwitcher;
    FBtnAddAgenda.ButtonStyle := wbsGhostBlue;
    FBtnAddAgenda.Caption := '+ Agenda';
    FBtnAddAgenda.Hint := 'Adiciona o vers'#237'culo, par'#225'grafo ou estudo atual '#224' Agenda do Culto';
    FBtnAddAgenda.ShowHint := True;
    FBtnAddAgenda.OnClick := btnAddAgendaClick;
  end;
  if (pnlCenterSwitcher <> nil) and (FBtnSplitDual = nil) then
  begin
    FBtnSplitDual := TWebButton.Create(Self);
    FBtnSplitDual.Name := 'btnSplitDual';
    FBtnSplitDual.Parent := pnlCenterSwitcher;
    FBtnSplitDual.ButtonStyle := wbsSky;
    FBtnSplitDual.Caption := 'Split Dual [F8]';
    FBtnSplitDual.Hint := 'Fixa a Escritura/Mensagem atual na coluna esquerda para compara'#231#227'o 16:9 lado a lado (B'#237'blia + WMB / PT-EN)';
    FBtnSplitDual.ShowHint := True;
    FBtnSplitDual.OnClick := btnSplitDualClick;
  end;
  FDualAtivo := False;
  FProgDualAtivo := False;
  FItensFila := TList.Create;
  { Layout A: monitores e Fila numa coluna a direita; 'Ocultar monitores' vai para o topo }
  pnlStudioDeck.Align := alRight;
  { abas + conteudo numa coluna propria, para a coluna da direita ir do topo ao rodape }
  FPnlConteudo := TPanel.Create(Self);
  FPnlConteudo.Parent := Self;
  FPnlConteudo.BevelOuter := bvNone;
  FPnlConteudo.Caption := '';
  FPnlConteudo.ParentBackground := False;
  FPnlConteudo.Color := pnlStudioDeck.Color;
  FPnlConteudo.Align := alClient;
  tabBarBibliaMens.Parent := FPnlConteudo;
  tabBarBibliaMens.Align := alTop;
  pgcBibliaMens.Parent := FPnlConteudo;
  pgcBibliaMens.Align := alClient;
  btnEscondeProjetor.Parent := tabBarBibliaMens;
  btnEscondeProjetor.Align := alNone;
  btnEscondeProjetor.Height := 28;
  btnEscondeProjetor.Width := 136;
  btnEscondeProjetor.Top := 13;
  btnEscondeProjetor.ButtonStyle := wbsSecondary;
  btnEscondeProjetor.Caption := 'Ocultar monitores';
  btnEscondeProjetor.IconKind := wikEyeOff;
  FBtnAbrirPesquisa := TWebButton.Create(Self);
  FBtnAbrirPesquisa.Parent := tabBarBibliaMens;
  FBtnAbrirPesquisa.ButtonStyle := wbsGhostBlue;
  FBtnAbrirPesquisa.Caption := 'Pesquisa nas Escrituras [F3]';
  FBtnAbrirPesquisa.IconKind := wikSearch;
  FBtnAbrirPesquisa.Hint := 'Abre a Pesquisa nas Escrituras (palavras, frase, refer'#234'ncia ou IA)';
  FBtnAbrirPesquisa.ShowHint := True;
  FBtnAbrirPesquisa.SetBounds(0, 6, 214, 28);
  FBtnAbrirPesquisa.OnClick := btnAbrirPesquisaClick;
  CriarPainelFila;
  CriarListaVersiculos;
  AgendaAoAlterar := OnAgendaAlterada;
  edtIrParaPar.Placeholder := #167;
  AjustarSwitcherStudio;

end;



procedure TFormBibliaMens.FormDestroy(Sender: TObject);
begin
  if TMethod(AgendaAoAlterar).Data = Pointer(Self) then
    AgendaAoAlterar := nil;
  LimparListaObjetos(FItensFila);
  FreeAndNil(FItensFila);
  LimparListaObjetos(FItensVersiculos);
  FreeAndNil(FItensVersiculos);
  LimparListaObjetos(FLinhasMsg);
  FreeAndNil(FLinhasMsg);
  if FTimerFiltroLivro <> nil then FTimerFiltroLivro.Enabled := False;
  if FTimerFiltroMsg <> nil then FTimerFiltroMsg.Enabled := False;
  if FTimerFiltroIntMsg <> nil then FTimerFiltroIntMsg.Enabled := False;

  if ProjectionManagerAtivo and
     (ProjectionManager.EstaNoArComo(poBiblia, Self) or
      ProjectionManager.EstaNoArComo(poMensagem, Self)) then
    ProjectionManager.PararProgram(True)
  else if FormExibicao <> nil then
    FormExibicao.OnKeyDownExibicao := nil;







  LimparListaObjetos(FCatMensagens);

  LimparListaObjetos(FParagrafosMsgAtiva);

  FPalavrasBuscaInternaMsg.Free;









end;



procedure TFormBibliaMens.InicializarCombosBuscaEMensagens;
var
  Y: Integer;
begin
  { Combo de anos do catalogo de Mensagens (1947 a 1965). A busca por
    palavras/IA mudou para a Pesquisa nas Escrituras. }
  cboAnoMensagens.Items.Clear;
  cboAnoMensagens.Items.AddObject('Todos (1947-1965)', TObject(0));
  for Y := 1965 downto 1947 do
    cboAnoMensagens.Items.AddObject(IntToStr(Y), TObject(Y));
  cboAnoMensagens.ItemIndex := 0;
end;



procedure TFormBibliaMens.GarantirInicializacaoBiblia;

begin

  if FInicializado then Exit;

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;



  FInicializado := True;

  FCarregando := True;

  try

    AtualizarEstiloBotoesTestamento;

    CarregarMonitores;

    InicializarCombosBuscaEMensagens;



    if cboRoteiroCulto.Items.Count = 0 then

    begin

      cboRoteiroCulto.Items.Add('Salmos 23:1');

      cboRoteiroCulto.Items.Add('Jo'#227'o 3:16');

      cboRoteiroCulto.Items.Add('Hebreus 11:1');

      cboRoteiroCulto.Items.Add('Apocalipse 3:20');

      cboRoteiroCulto.ItemIndex := 0;

    end;



    qrLivros.Close;

    qrLivros.Open;

    qrLivros.Locate('ID_LIVRO', 19, []);



    FLivroAtualID := qrLivros.FieldByName('ID_LIVRO').AsInteger;

    FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;

    FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;

    FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;

    FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;

    FCapituloAtual := 23;

  finally

    FCarregando := False;

  end;



  AtualizarGradeCapitulos;

  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);

  CarregarCatalogoMensagens;
  RecarregarFilaCulto;

end;



procedure TFormBibliaMens.FormShow(Sender: TObject);

begin

  GarantirInicializacaoBiblia;

  if tabBarBibliaMens <> nil then

    tabBarBibliaMens.SyncTabs;

  AjustarLayoutStudio;

  AtualizarMonitorPreview;

  AtualizarMonitorProgram;

end;



procedure TFormBibliaMens.tabBarBibliaMensTabChange(Sender: TObject);

begin

  AjustarLayoutStudio;

  SincronizarPreviewDaAbaAtiva;

end;



procedure TFormBibliaMens.pgcBibliaMensChange(Sender: TObject);

begin

  AjustarLayoutStudio;

  SincronizarPreviewDaAbaAtiva;

end;



procedure TFormBibliaMens.SincronizarPreviewDaAbaAtiva;
var
  ItemPar: TItemParagrafoMsg;
begin
  if pgcBibliaMens.ActivePage = tsBiblia then
  begin
    if qrVersiculos.Active and (not qrVersiculos.IsEmpty) then
      DefinirItemPreview(
        qrVersiculos.FieldByName('REFERENCIA').AsString,
        qrVersiculos.FieldByName('TESTAMENTO').AsString,
        qrVersiculos.FieldByName('NOME_LIVRO').AsString,
        qrVersiculos.FieldByName('CAPITULO').AsInteger,
        qrVersiculos.FieldByName('VERSICULO').AsInteger,
        qrVersiculos.FieldByName('TEXTO').AsString);
  end
  else if pgcBibliaMens.ActivePage = tsMensagens then
  begin
    if (lbParagrafosMensagem.ItemIndex >= 0) and
       (lbParagrafosMensagem.ItemIndex < lbParagrafosMensagem.Items.Count) then
    begin
      ItemPar := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]);
      if ItemPar <> nil then
        DefinirItemPreview(
          Format(#167'%d - %s (%d)', [ItemPar.NumParagrafo, ItemPar.TituloMensagem, ItemPar.Ano]),
          'WMB ' + ItemPar.Traducao,
          ItemPar.TituloMensagem,
          ItemPar.Ano,
          ItemPar.NumParagrafo,
          ItemPar.Texto);
    end;
  end;
end;



procedure TFormBibliaMens.DefinirItemPreview(const ARef, ATest, ALivro: string;

  ACap, AVers: Integer; const ATexto: string; AMsgId: Integer);

begin

  FPreviewRef := ARef;

  FPreviewTestamento := ATest;

  FPreviewNomeLivro := ALivro;

  FPreviewCapitulo := ACap;

  FPreviewVersiculo := AVers;

  FPreviewTexto := ATexto;
  FPreviewMsgId := AMsgId;

  AtualizarMonitorPreview;

end;



procedure TFormBibliaMens.AtualizarEstiloBotoesTestamento;

begin

  if FFiltroTestamento = '' then

  begin

    btnTestTodos.ButtonStyle := wbsPrimary;

    btnTestAT.ButtonStyle := wbsSecondary;

    btnTestNT.ButtonStyle := wbsSecondary;

  end

  else if FFiltroTestamento = 'AT' then

  begin

    btnTestTodos.ButtonStyle := wbsSecondary;

    btnTestAT.ButtonStyle := wbsPrimary;

    btnTestNT.ButtonStyle := wbsSecondary;

  end

  else

  begin

    btnTestTodos.ButtonStyle := wbsSecondary;

    btnTestAT.ButtonStyle := wbsSecondary;

    btnTestNT.ButtonStyle := wbsPrimary;

  end;

end;









procedure TFormBibliaMens.CarregarMonitores;

var

  I: Integer;

  Desc: string;

begin

  cboMonitores.Items.Clear;

  for I := 0 to Screen.MonitorCount - 1 do

  begin

    if Screen.Monitors[I].Primary then

      Desc := Format('Monitor %d (Principal %dx%d)',

        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height])

    else

      Desc := Format('Monitor %d (Tel'#227'o %dx%d)',

        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height]);

    cboMonitores.Items.Add(Desc);

  end;



  if (udmDados.G_MonitorPadrao >= 0) and (udmDados.G_MonitorPadrao < cboMonitores.Items.Count) then

    cboMonitores.ItemIndex := udmDados.G_MonitorPadrao

  else if cboMonitores.Items.Count > 1 then

    cboMonitores.ItemIndex := 1

  else if cboMonitores.Items.Count > 0 then

    cboMonitores.ItemIndex := 0;

end;



procedure TFormBibliaMens.cboMonitoresChange(Sender: TObject);

begin

    if cboMonitores.ItemIndex >= 0 then
  begin
    ProjectionManager.DefinirMonitorProgram(cboMonitores.ItemIndex, FTelaoAtivo);
    if FTelaoAtivo and (FormExibicao <> nil) and FormExibicao.Visible then
      ProjetarPreviewAtual(False);
  end;

end;



procedure TFormBibliaMens.FormResize(Sender: TObject);

begin

  GarantirInicializacaoBiblia;

  AjustarLayoutStudio;

  AtualizarMonitorPreview;

  AtualizarMonitorProgram;

end;



procedure TFormBibliaMens.AjustarSwitcherStudio;
{ Botoes do Studio numa grade de 3 colunas, na largura atual de pnlCenterSwitcher;
  a altura do painel e ajustada ao conteudo. }
var
  Pad, Gap, W, ColW, RowH, Y: Integer;

  function Esc(V: Integer): Integer;
  begin
    Result := MulDiv(V, Screen.PixelsPerInch, 96);
  end;

  procedure Celula(ABtn: TControl; ACol, ASpan: Integer);
  begin
    if ABtn = nil then Exit;
    ABtn.SetBounds(Pad + ACol * (ColW + Gap), Y, ColW * ASpan + Gap * (ASpan - 1), RowH);
  end;

begin
  if pnlCenterSwitcher = nil then Exit;
  Pad := Esc(10);
  Gap := Esc(6);
  W := pnlCenterSwitcher.ClientWidth - 2 * Pad;
  if W < Esc(180) then W := Esc(180);
  ColW := (W - 2 * Gap) div 3;
  Y := Esc(10);
  RowH := Esc(36);
  if btnProjetar <> nil then
    btnProjetar.SetBounds(Pad, Y, W, RowH);
  Inc(Y, RowH + Gap);
  RowH := Esc(30);
  if btnVersAnt <> nil then btnVersAnt.Caption := '<< Ant.';
  if btnVersProx <> nil then btnVersProx.Caption := 'Pr'#243'x. >>';
  if btnBlackout <> nil then
  begin
    btnBlackout.Caption := 'Tela preta [B]';
    btnBlackout.Hint := 'Tela preta / limpar o tel'#227'o [B]';
    btnBlackout.ShowHint := True;
  end;
  Celula(btnVersAnt, 0, 1);
  Celula(btnVersProx, 1, 1);
  Celula(btnBlackout, 2, 1);
  Inc(Y, RowH + Gap);
  if btnFixarFila <> nil then btnFixarFila.Caption := '+ Estudo';
  if FBtnAddAgenda <> nil then FBtnAddAgenda.Caption := '+ Agenda';
  if FBtnSplitDual <> nil then FBtnSplitDual.Caption := 'Split [F8]';
  Celula(FBtnAddAgenda, 0, 1);
  Celula(btnFixarFila, 1, 1);
  Celula(FBtnSplitDual, 2, 1);
  Inc(Y, RowH + Gap);
  if FBtnLowerThirdOvl3 <> nil then FBtnLowerThirdOvl3.Caption := 'Lower-3rd';
  if chkSincronizarTelao <> nil then
  begin
    chkSincronizarTelao.SetBounds(Pad + 2, Y + (RowH - chkSincronizarTelao.Height) div 2,
      ColW * 2 + Gap - 4, chkSincronizarTelao.Height);
  end;
  Celula(FBtnLowerThirdOvl3, 2, 1);
  Inc(Y, RowH + Esc(4));
  if lblAtalhosHint <> nil then
  begin
    lblAtalhosHint.Caption := 'Setas: navegar  '#149'  Enter/F5: tel'#227'o  '#149'  F3: pesquisar';
    lblAtalhosHint.SetBounds(Pad, Y, W, lblAtalhosHint.Height);
    Inc(Y, lblAtalhosHint.Height);
  end;
  Inc(Y, Esc(8));
  if pnlCenterSwitcher.Height <> Y then
    pnlCenterSwitcher.Height := Y;
end;

procedure TFormBibliaMens.AjustarLayoutStudio;
var
  RightLimit, DeckW, Pad, Gap, InnerW, SwitchH, FilaMin, DispH, BoxW, BoxH, MonH, MonW, Y: Integer;
  LadoALado: Boolean;

  function Esc(V: Integer): Integer;
  begin
    Result := MulDiv(V, Screen.PixelsPerInch, 96);
  end;

  procedure MontarMonitor(APnl, AHeader, ABox, AFooter: TWinControl; AX, AY, AW: Integer);
  begin
    APnl.SetBounds(AX, AY, AW, MonH);
    AHeader.SetBounds(10, 6, AW - 20, 22);
    ABox.SetBounds(10, 30, AW - 20, BoxH);
    AFooter.SetBounds(10, 32 + BoxH, AW - 20, 20);
  end;

begin
  { 1. Cabecalho (pnlTop): da direita para a esquerda }
  if (pnlTop <> nil) and (btnFecharExibicao <> nil) and (cboMonitores <> nil) and (lblMonitor <> nil) then
  begin
    btnFecharExibicao.Anchors := [akTop, akLeft];
    cboMonitores.Anchors := [akTop, akLeft];
    lblMonitor.Anchors := [akTop, akLeft];
    btnFecharExibicao.Left := pnlTop.ClientWidth - 14 - btnFecharExibicao.Width;
    RightLimit := btnFecharExibicao.Left;
    if btnEditarLayout <> nil then
    begin
      btnEditarLayout.Anchors := [akTop, akLeft];
      if pnlTop.ClientWidth < 1280 then
      begin
        btnEditarLayout.Width := 102;
        btnEditarLayout.Caption := 'Layout [F4]';
      end
      else
      begin
        btnEditarLayout.Width := 128;
        btnEditarLayout.Caption := 'Editar Layout [F4]';
      end;
      btnEditarLayout.Left := RightLimit - 8 - btnEditarLayout.Width;
      RightLimit := btnEditarLayout.Left;
    end;
    if pnlTop.ClientWidth < 1280 then
      cboMonitores.Width := 118
    else
      cboMonitores.Width := 138;
    cboMonitores.Left := RightLimit - 8 - cboMonitores.Width;
    lblMonitor.Left := cboMonitores.Left - 6 - lblMonitor.Width;
    if edtBuscaRapida <> nil then
    begin
      if pnlTop.ClientWidth < 1280 then
        edtBuscaRapida.Width := 120
      else
        edtBuscaRapida.Width := 165;
      if btnBuscarRapido <> nil then
        btnBuscarRapido.Left := edtBuscaRapida.Left + edtBuscaRapida.Width + 6;
      if (btnLimparBusca <> nil) and (btnBuscarRapido <> nil) then
        btnLimparBusca.Left := btnBuscarRapido.Left + btnBuscarRapido.Width + 6;
    end;
  end;

  { 2. Coluna da direita (layout A): Preview, comandos, Programa e Fila do culto.
    Em telas baixas os dois monitores ficam lado a lado para sobrar Fila. }
  if (pnlStudioDeck <> nil) and (pnlMonitorPreview <> nil) and pnlStudioDeck.Visible then
  begin
    DeckW := EnsureRange(ClientWidth * 30 div 100, Esc(340), Esc(470));
    if pnlStudioDeck.Width <> DeckW then
      pnlStudioDeck.Width := DeckW;
    Pad := Esc(8);
    Gap := Esc(8);
    InnerW := pnlStudioDeck.ClientWidth - 2 * Pad;
    pnlCenterSwitcher.Width := InnerW;
    AjustarSwitcherStudio;
    SwitchH := pnlCenterSwitcher.Height;
    FilaMin := Esc(140);
    DispH := pnlStudioDeck.ClientHeight - 2 * Pad - SwitchH - 3 * Gap - FilaMin;
    BoxW := InnerW - 20;
    { empilhados (layout A) enquanto cada monitor tiver ao menos ~60% da altura
      16:9; a imagem e proporcional e centralizada, entao so ganha margem lateral }
    BoxH := Min(BoxW * 9 div 16, DispH div 2 - 58);
    LadoALado := BoxH < (BoxW * 9 div 16) * 6 div 10;
    if LadoALado then
    begin
      MonW := (InnerW - Gap) div 2;
      BoxH := (MonW - 20) * 9 div 16;
      if BoxH + 58 > DispH + FilaMin div 2 then
        BoxH := Max(Esc(50), DispH + FilaMin div 2 - 58);
    end
    else
      MonW := InnerW;
    MonH := BoxH + 58;
    if LadoALado then
    begin
      lblHeaderPreview.Caption := 'PREVIEW';
      lblHeaderProgram.Caption := 'NO AR';
    end
    else
    begin
      lblHeaderPreview.Caption := 'PREVIEW - ITEM SELECIONADO';
      lblHeaderProgram.Caption := 'PROGRAM - NO AR (PROJE'#199#195'O TEL'#195'O)';
    end;
    Y := Pad;
    if LadoALado then
    begin
      MontarMonitor(pnlMonitorPreview, pnlHeaderPreview, pnlBoxPreview, pnlFooterPreview, Pad, Y, MonW);
      MontarMonitor(pnlMonitorProgram, pnlHeaderProgram, pnlBoxProgram, pnlFooterProgram,
        Pad + MonW + Gap, Y, InnerW - MonW - Gap);
      Inc(Y, MonH + Gap);
      pnlCenterSwitcher.SetBounds(Pad, Y, InnerW, SwitchH);
      Inc(Y, SwitchH + Gap);
    end
    else
    begin
      MontarMonitor(pnlMonitorPreview, pnlHeaderPreview, pnlBoxPreview, pnlFooterPreview, Pad, Y, MonW);
      Inc(Y, MonH + Gap);
      pnlCenterSwitcher.SetBounds(Pad, Y, InnerW, SwitchH);
      Inc(Y, SwitchH + Gap);
      MontarMonitor(pnlMonitorProgram, pnlHeaderProgram, pnlBoxProgram, pnlFooterProgram, Pad, Y, MonW);
      Inc(Y, MonH + Gap);
    end;
    if FPnlFila <> nil then
    begin
      FPnlFila.SetBounds(Pad, Y, InnerW, Max(Esc(60), pnlStudioDeck.ClientHeight - Pad - Y));
      FLblFila.SetBounds(12, 9, FPnlFila.ClientWidth - 120, FLblFila.Height);
      FBtnFilaAtualizar.SetBounds(FPnlFila.ClientWidth - 10 - Esc(96), 5, Esc(96), Esc(26));
      FLbFila.SetBounds(6, Esc(36), FPnlFila.ClientWidth - 12, FPnlFila.ClientHeight - Esc(36) - 6);
    end;
  end;

  { 2b. Linha das abas (depois da coluna: a largura dela muda a das abas): Pesquisa e Ocultar/Mostrar monitores a direita }
  if (tabBarBibliaMens <> nil) and (btnEscondeProjetor <> nil) and (FBtnAbrirPesquisa <> nil) then
  begin
    Y := (tabBarBibliaMens.ClientHeight - 28) div 2;
    btnEscondeProjetor.SetBounds(tabBarBibliaMens.ClientWidth - 10 - btnEscondeProjetor.Width, Y,
      btnEscondeProjetor.Width, 28);
    FBtnAbrirPesquisa.SetBounds(btnEscondeProjetor.Left - 8 - FBtnAbrirPesquisa.Width, Y,
      FBtnAbrirPesquisa.Width, 28);
  end;

  { 3. Biblia: grade de capitulos, cabecalho e leitura dos versiculos; Mensagens: barra do leitor }
  AjustarCabecalhoVersiculos;
  RecalcularAlturasVersiculos;
  ConferirLarguraMsg;
  if dgCapitulos <> nil then
  begin
    MonW := (dgCapitulos.ClientWidth - 20) div 5;
    if MonW < 32 then MonW := 32;
    dgCapitulos.DefaultColWidth := MonW;
  end;
  AjustarBarraLeitorMensagem;
  lbCatMensagens.Invalidate;
  lbParagrafosMensagem.Invalidate;
  if FLbFila <> nil then
    FLbFila.Invalidate;
end;



{ ============================================================================

  ABA 1: BIBLIA SAGRADA (MANTIDA INTEGRALMENTE)

============================================================================ }



procedure TFormBibliaMens.FiltrarLivros;

var

  SQLStr, Termo: string;

  Conds: TStringList;

  I: Integer;

begin

  if not dmDados.cnMestre.Connected then Exit;



  Conds := TStringList.Create;

  try

    if FFiltroTestamento <> '' then

      Conds.Add('TESTAMENTO = ' + QuotedStr(FFiltroTestamento));



    Termo := Trim(edtFiltroLivro.Text);

    if Termo <> '' then

      Conds.Add('(UPPER(NOME) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') +

                ' OR UPPER(ABREVIACAO) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') + ')');



    SQLStr := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS';

    if Conds.Count > 0 then

    begin

      SQLStr := SQLStr + ' WHERE ' + Conds[0];

      for I := 1 to Conds.Count - 1 do

        SQLStr := SQLStr + ' AND ' + Conds[I];

    end;

    SQLStr := SQLStr + ' ORDER BY ID_LIVRO';



    FCarregando := True;

    try

      qrLivros.Close;

      qrLivros.SQL.Text := SQLStr;

      qrLivros.Open;

    finally

      FCarregando := False;

    end;



    if not qrLivros.IsEmpty then

      qrLivrosAfterScroll(qrLivros);

  finally

    Conds.Free;

  end;

end;



procedure TFormBibliaMens.btnTestTodosClick(Sender: TObject);

begin

  FFiltroTestamento := '';

  AtualizarEstiloBotoesTestamento;

  FiltrarLivros;

end;



procedure TFormBibliaMens.btnTestATClick(Sender: TObject);

begin

  FFiltroTestamento := 'AT';

  AtualizarEstiloBotoesTestamento;

  FiltrarLivros;

end;



procedure TFormBibliaMens.btnTestNTClick(Sender: TObject);

begin

  FFiltroTestamento := 'NT';

  AtualizarEstiloBotoesTestamento;

  FiltrarLivros;

end;



procedure TFormBibliaMens.edtFiltroLivroChange(Sender: TObject);
begin
  if FCarregando then Exit;
  if Trim(edtFiltroLivro.Text) = '' then
  begin
    if FTimerFiltroLivro <> nil then FTimerFiltroLivro.Enabled := False;
    FiltrarLivros;
  end
  else if FTimerFiltroLivro <> nil then
  begin
    FTimerFiltroLivro.Enabled := False;
    FTimerFiltroLivro.Enabled := True;
  end
  else
    FiltrarLivros;
end;



procedure TFormBibliaMens.qrLivrosAfterScroll(IB_Dataset: TIB_Dataset);

var

  NovoID: Integer;

begin

  if FCarregando or qrLivros.IsEmpty then Exit;



  NovoID := qrLivros.FieldByName('ID_LIVRO').AsInteger;

  if (NovoID = FLivroAtualID) and (not FModoBuscaPalavra) then Exit;



  FLivroAtualID := NovoID;

  FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;

  FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;

  FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;

  FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;

  FCapituloAtual := 1;



  AtualizarGradeCapitulos;

  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);

end;



procedure TFormBibliaMens.grdLivrosCellClick(Sender: TObject; ACol, ARow: Longint;
  AButton: TMouseButton; AShift: TShiftState);
begin
  if not qrLivros.IsEmpty then
    qrLivrosAfterScroll(qrLivros);
end;



procedure TFormBibliaMens.grdLivrosKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    if FLbVersiculos.CanFocus then

      FLbVersiculos.SetFocus;

  end;

end;



procedure TFormBibliaMens.AtualizarGradeCapitulos;

var

  Rows, Idx, C, R: Integer;

begin

  if FLivroAtualQtdCap <= 0 then FLivroAtualQtdCap := 1;

  lblTituloCapitulos.Caption := Format('CAP'#205'TULOS (%s: %d)',

    [FLivroAtualNome, FLivroAtualQtdCap]);



  Rows := (FLivroAtualQtdCap + 4) div 5;

  if Rows < 1 then Rows := 1;

  dgCapitulos.RowCount := Rows;



  Idx := FCapituloAtual - 1;

  if Idx < 0 then Idx := 0;

  R := Idx div 5;

  C := Idx mod 5;

  FCarregando := True;

  try

    if (R < dgCapitulos.RowCount) and (C < dgCapitulos.ColCount) then

    begin

      dgCapitulos.Row := R;

      dgCapitulos.Col := C;

    end;

  finally

    FCarregando := False;

  end;

  dgCapitulos.Invalidate;

end;



procedure TFormBibliaMens.dgCapitulosDrawCell(Sender: TObject; ACol, ARow: Integer;

  Rect: TRect; State: TGridDrawState);

var

  CapNum: Integer;

  C: TCanvas;

  CellR: TRect;

  BgCol, BorderCol, TxtCol: TColor;

  S: string;

begin

  C := dgCapitulos.Canvas;

  C.Brush.Color := clWhite;

  C.Brush.Style := bsSolid;

  C.FillRect(Rect);



  CapNum := (ARow * 5) + ACol + 1;

  if CapNum > FLivroAtualQtdCap then Exit;



  CellR := Classes.Rect(Rect.Left + 2, Rect.Top + 2, Rect.Right - 2, Rect.Bottom - 2);

  if (CapNum = FCapituloAtual) and (not FModoBuscaPalavra) then

  begin

    BgCol := RGB(33, 61, 138);     { #213D8A Azul Tabernaculo da Fe }

    BorderCol := RGB(29, 78, 216);

    TxtCol := clWhite;

  end

  else

  begin

    BgCol := RGB(248, 250, 252);

    BorderCol := RGB(226, 232, 240);

    TxtCol := RGB(51, 65, 85);

  end;



  DrawSmoothRoundRect(C, CellR, 6, BgCol, BorderCol, 1);



  S := IntToStr(CapNum);

  C.Font.Name := ObterNomeFonte;

  C.Font.Size := 9;

  if CapNum = FCapituloAtual then

    C.Font.Style := [fsBold]

  else

    C.Font.Style := [];

  C.Font.Color := TxtCol;

  C.Brush.Style := bsClear;

  DrawText(C.Handle, PChar(S), Length(S), CellR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

end;



procedure TFormBibliaMens.dgCapitulosSelectCell(Sender: TObject; ACol, ARow: Integer;

  var CanSelect: Boolean);

var

  CapNum: Integer;

begin

  CapNum := (ARow * 5) + ACol + 1;

  if CapNum > FLivroAtualQtdCap then

  begin

    CanSelect := False;

    Exit;

  end;

  CanSelect := True;

  if FCarregando then Exit;



  FCapituloAtual := CapNum;

  FModoBuscaPalavra := False;

  dgCapitulos.Invalidate;

  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);

end;



procedure TFormBibliaMens.CarregarCapitulo(ALivroID, ACapitulo: Integer; AVersiculoAlvo: Integer);

begin

  if not dmDados.cnMestre.Connected then Exit;



  FModoBuscaPalavra := False;

  FCarregando := True;

  try

    qrVersiculos.Close;

    qrVersiculos.SQL.Text :=

      'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, ' +

      'CAPITULO, VERSICULO, REFERENCIA, TEXTO ' +

      'FROM BIBLIA_VERSICULOS ' +

      Format('WHERE ID_LIVRO = %d AND CAPITULO = %d ', [ALivroID, ACapitulo]) +

      'ORDER BY VERSICULO';

    qrVersiculos.Open;
    PreencherListaVersiculos;
    if AVersiculoAlvo >= 999 then
      qrVersiculos.Last
    else if AVersiculoAlvo > 1 then
      qrVersiculos.Locate('VERSICULO', AVersiculoAlvo, []);



    lblTituloVersiculos.Caption := Format('%s - CAP'#205'TULO %d (%d vers'#237'culos)',

      [UpperCase(FLivroAtualNome), ACapitulo, qrVersiculos.RecordCount]);
    AjustarCabecalhoVersiculos;
  finally
    FCarregando := False;
  end;
  if qrVersiculos.Active and (not qrVersiculos.IsEmpty) then
  begin
    SincronizarListaVersiculos;
    DefinirItemPreview(
      qrVersiculos.FieldByName('REFERENCIA').AsString,
      qrVersiculos.FieldByName('TESTAMENTO').AsString,
      qrVersiculos.FieldByName('NOME_LIVRO').AsString,
      qrVersiculos.FieldByName('CAPITULO').AsInteger,
      qrVersiculos.FieldByName('VERSICULO').AsInteger,
      qrVersiculos.FieldByName('TEXTO').AsString);
    if chkSincronizarTelao.Checked and FTelaoAtivo and (pgcBibliaMens.ActivePage = tsBiblia) then
      ProjetarPreviewAtual(False);
  end;
end;



procedure TFormBibliaMens.qrVersiculosAfterScroll(IB_Dataset: TIB_Dataset);

begin

  if FCarregando or qrVersiculos.IsEmpty then Exit;
  SincronizarListaVersiculos;
  DefinirItemPreview(
    qrVersiculos.FieldByName('REFERENCIA').AsString,

    qrVersiculos.FieldByName('TESTAMENTO').AsString,

    qrVersiculos.FieldByName('NOME_LIVRO').AsString,

    qrVersiculos.FieldByName('CAPITULO').AsInteger,

    qrVersiculos.FieldByName('VERSICULO').AsInteger,

    qrVersiculos.FieldByName('TEXTO').AsString);

  if chkSincronizarTelao.Checked and FTelaoAtivo and (pgcBibliaMens.ActivePage = tsBiblia) then

    ProjetarPreviewAtual(False);

end;



{ ============================================================================

  STUDIO DECK UNIFICADO (PREVIEW 16:9 + PROJECAO AO VIVO)

============================================================================ }



procedure TFormBibliaMens.RenderizarSlideBiblia(ABmp: TBitmap; AW, AH: Integer;

  const AReferencia, ATestamento, ANomeLivro: string;

  ACapitulo, AVersiculo: Integer; const ATexto: string;

  ABlackout, AModoEspera: Boolean);

begin

  EstiloSlideBibliaGlobal.RenderizarSlide(ABmp, AW, AH,

    AReferencia, ATestamento, ANomeLivro, ACapitulo, AVersiculo,

    ATexto, ABlackout, AModoEspera);

end;

procedure DrawWideTextAutoFit(ACanvas: TCanvas; const ARect: TRect;
  const ATextoAnsi, AFontName: string; AMaxPt, AMinPt: Integer;
  ACorTexto: TColor; AFlags: UINT; ABold: Boolean = True);
var
  WLen, Pt, BoxW, BoxH, CalcH: Integer;
  WStr: WideString;
  CalcR: TRect;
begin
  if (ACanvas = nil) or (Trim(ATextoAnsi) = '') then Exit;
  BoxW := Max(20, ARect.Right - ARect.Left);
  BoxH := Max(20, ARect.Bottom - ARect.Top);

  WLen := MultiByteToWideChar(1252, 0, PChar(ATextoAnsi), Length(ATextoAnsi), nil, 0);
  if WLen <= 0 then Exit;
  SetLength(WStr, WLen);
  MultiByteToWideChar(1252, 0, PChar(ATextoAnsi), Length(ATextoAnsi), PWideChar(WStr), WLen);

  ACanvas.Font.Name := AFontName;
  if ABold then
    ACanvas.Font.Style := [fsBold]
  else
    ACanvas.Font.Style := [];
  ACanvas.Font.Color := ACorTexto;
  ACanvas.Brush.Style := bsClear;

  Pt := AMaxPt;
  while Pt > AMinPt do
  begin
    ACanvas.Font.Height := -Pt;
    CalcR := Classes.Rect(0, 0, BoxW, 0);
    DrawTextW(ACanvas.Handle, PWideChar(WStr), WLen, CalcR,
      DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
    CalcH := CalcR.Bottom - CalcR.Top;
    if (CalcH <= BoxH) and ((CalcR.Right - CalcR.Left) <= BoxW + 4) then
      Break;
    Dec(Pt, Max(1, Pt div 14));
  end;
  if Pt < AMinPt then
    ACanvas.Font.Height := -AMinPt;

  CalcR := ARect;
  DrawTextW(ACanvas.Handle, PWideChar(WStr), WLen, CalcR,
    AFlags or DT_WORDBREAK or DT_NOPREFIX);
end;

function ExtrairTermosComunsDual(const ATexto1, ATexto2: string): string;
var
  L1, L2, Comuns: TStringList;
  N1, N2, W: string;
  I, Ini: Integer;

  procedure TokenizarNorm(const S: string; AOut: TStringList);
  var
    K: Integer;
    Tok: string;
  begin
    Ini := 0;
    for K := 1 to Length(S) + 1 do
    begin
      if (K > Length(S)) or (not (S[K] in ['a'..'z', '0'..'9'])) then
      begin
        if Ini > 0 then
        begin
          Tok := Copy(S, Ini, K - Ini);
          if (Length(Tok) >= 4) and
             (Pos('|' + Tok + '|', '|para|como|mais|pelo|pela|seus|suas|este|esta|isso|tudo|onde|quando|porque|disse|entao|sobre|entre|todos|todas|aquela|aquele|mesmo|tambem|deus|senhor|') = 0) then
            AOut.Add(Tok);
          Ini := 0;
        end;
      end
      else if Ini = 0 then
        Ini := K;
    end;
  end;

begin
  Result := '';
  L1 := TStringList.Create;
  L2 := TStringList.Create;
  Comuns := TStringList.Create;
  try
    L1.Sorted := True; L1.Duplicates := dupIgnore;
    L2.Sorted := True; L2.Duplicates := dupIgnore;
    Comuns.Sorted := True; Comuns.Duplicates := dupIgnore;

    N1 := LowerCase(uTextoUtils.RemoverAcentos(ATexto1));
    N2 := LowerCase(uTextoUtils.RemoverAcentos(ATexto2));
    TokenizarNorm(N1, L1);
    TokenizarNorm(N2, L2);

    for I := 0 to L1.Count - 1 do
    begin
      W := L1[I];
      if L2.IndexOf(W) >= 0 then
      begin
        Comuns.Add(W);
        if Comuns.Count >= 5 then Break;
      end;
    end;

    for I := 0 to Comuns.Count - 1 do
    begin
      if Result = '' then Result := Comuns[I]
      else Result := Result + '  ' + #149 + '  ' + Comuns[I];
    end;
  finally
    Comuns.Free;
    L2.Free;
    L1.Free;
  end;
end;

procedure TFormBibliaMens.RenderizarSlideDualCompare(ABmp: TBitmap; AW, AH: Integer;
  const AEsqRef, AEsqTipo, AEsqSub, AEsqTexto,
        ADirRef, ADirTipo, ADirSub, ADirTexto: string;
  ABlackout: Boolean);
var
  C: TCanvas;
  Y, R1, G1, B1, R2, G2, B2, CurR, CurG, CurB: Integer;
  PadX, PadTop, PadBot, GapX, LeftW, RightW, CardH, Rad, HdrH, FtrH, InnerPad: Integer;
  CardL, CardR, BadgeL, BadgeR, BodyL, BodyR, RefL, RefR, FooterR: TRect;
  BadgeEsqTxt, BadgeDirTxt, FontSans, Correlatos, FooterStr: string;
begin
  if ABmp = nil then Exit;
  AW := Max(320, AW);
  AH := Max(180, AH);
  ABmp.PixelFormat := pf24bit;
  ABmp.Width := AW;
  ABmp.Height := AH;
  C := ABmp.Canvas;

  if ABlackout then
  begin
    C.Brush.Color := clBlack;
    C.Brush.Style := bsSolid;
    C.FillRect(Classes.Rect(0, 0, AW, AH));
    Exit;
  end;

  R1 := 8;  G1 := 16; B1 := 32;
  R2 := 3;  G2 := 7;  B2 := 16;
  for Y := 0 to AH - 1 do
  begin
    CurR := R1 + ((R2 - R1) * Y) div Max(1, AH - 1);
    CurG := G1 + ((G2 - G1) * Y) div Max(1, AH - 1);
    CurB := B1 + ((B2 - B1) * Y) div Max(1, AH - 1);
    C.Pen.Color := RGB(CurR, CurG, CurB);
    C.MoveTo(0, Y);
    C.LineTo(AW, Y);
  end;

  FontSans := ObterNomeFonte;
  PadX := Max(10, Round(AW * 0.032));
  PadTop := Max(10, Round(AH * 0.055));
  Correlatos := ExtrairTermosComunsDual(AEsqTexto, ADirTexto);
  if Correlatos <> '' then
    PadBot := Max(18, Round(AH * 0.095))
  else
    PadBot := Max(10, Round(AH * 0.055));

  GapX := Max(8, Round(AW * 0.022));
  LeftW := Round((AW - (PadX * 2) - GapX) * 0.46);
  RightW := (AW - (PadX * 2) - GapX) - LeftW;
  CardH := AH - PadTop - PadBot;
  Rad := Max(8, Round(AH * 0.022));
  InnerPad := Max(8, Round(AW * 0.018));
  HdrH := Max(20, Round(AH * 0.062));
  FtrH := Max(22, Round(AH * 0.075));

  CardL := Classes.Rect(PadX, PadTop, PadX + LeftW, PadTop + CardH);
  CardR := Classes.Rect(CardL.Right + GapX, PadTop, CardL.Right + GapX + RightW, PadTop + CardH);

  DrawSmoothRoundRect(C, CardL, Rad, RGB(14, 25, 47), RGB(56, 189, 248), Max(1, Round(AH / 420)));
  DrawSmoothRoundRect(C, CardR, Rad, RGB(19, 24, 42), RGB(245, 158, 11), Max(1, Round(AH / 420)));

  if Pos('WMB', UpperCase(AEsqTipo)) > 0 then
    BadgeEsqTxt := 'MENSAGEM FIXADA  ' + #149 + '  ' + AEsqTipo
  else
    BadgeEsqTxt := 'ESCRITURA FIXADA (ARC)';

  if Pos('WMB', UpperCase(ADirTipo)) > 0 then
    BadgeDirTxt := 'MENSAGEM AO VIVO  ' + #149 + '  ' + ADirTipo
  else
    BadgeDirTxt := 'ESCRITURA EM COMPARA'#199#195'O (ARC)';

  BadgeL := Classes.Rect(CardL.Left + InnerPad, CardL.Top + InnerPad div 2,
    CardL.Right - InnerPad, CardL.Top + HdrH + (InnerPad div 2));
  BadgeR := Classes.Rect(CardR.Left + InnerPad, CardR.Top + InnerPad div 2,
    CardR.Right - InnerPad, CardR.Top + HdrH + (InnerPad div 2));

  DrawWideTextAutoFit(C, BadgeL, BadgeEsqTxt, FontSans,
    Max(10, Round(AH * 0.023)), 8, RGB(56, 189, 248), DT_LEFT or DT_VCENTER or DT_SINGLELINE, True);
  DrawWideTextAutoFit(C, BadgeR, BadgeDirTxt, FontSans,
    Max(10, Round(AH * 0.023)), 8, RGB(251, 191, 36), DT_LEFT or DT_VCENTER or DT_SINGLELINE, True);

  C.Pen.Color := RGB(30, 58, 95);
  C.MoveTo(CardL.Left + InnerPad, BadgeL.Bottom + 2);
  C.LineTo(CardL.Right - InnerPad, BadgeL.Bottom + 2);
  C.Pen.Color := RGB(92, 64, 18);
  C.MoveTo(CardR.Left + InnerPad, BadgeR.Bottom + 2);
  C.LineTo(CardR.Right - InnerPad, BadgeR.Bottom + 2);

  RefL := Classes.Rect(CardL.Left + InnerPad, CardL.Bottom - FtrH - (InnerPad div 2),
    CardL.Right - InnerPad, CardL.Bottom - (InnerPad div 2));
  RefR := Classes.Rect(CardR.Left + InnerPad, CardR.Bottom - FtrH - (InnerPad div 2),
    CardR.Right - InnerPad, CardR.Bottom - (InnerPad div 2));

  BodyL := Classes.Rect(CardL.Left + InnerPad, BadgeL.Bottom + Max(6, InnerPad div 2),
    CardL.Right - InnerPad, RefL.Top - Max(6, InnerPad div 2));
  BodyR := Classes.Rect(CardR.Left + InnerPad, BadgeR.Bottom + Max(6, InnerPad div 2),
    CardR.Right - InnerPad, RefR.Top - Max(6, InnerPad div 2));

  DrawWideTextAutoFit(C, BodyL, '"' + Trim(AEsqTexto) + '"', FontSans,
    Max(13, Round(AH * 0.044)), Max(9, Round(AH * 0.017)),
    RGB(248, 250, 252), DT_LEFT, True);

  DrawWideTextAutoFit(C, BodyR, '"' + Trim(ADirTexto) + '"', FontSans,
    Max(13, Round(AH * 0.044)), Max(9, Round(AH * 0.017)),
    RGB(254, 249, 195), DT_LEFT, False);

  DrawWideTextAutoFit(C, RefL, AEsqRef, FontSans,
    Max(11, Round(AH * 0.028)), 8, RGB(125, 211, 252), DT_LEFT or DT_VCENTER or DT_SINGLELINE, True);
  DrawWideTextAutoFit(C, RefR, ADirRef, FontSans,
    Max(11, Round(AH * 0.028)), 8, RGB(252, 211, 77), DT_LEFT or DT_VCENTER or DT_SINGLELINE, True);

  if Correlatos <> '' then
  begin
    FooterR := Classes.Rect(PadX, CardL.Bottom + 4, AW - PadX, AH - 4);
    FooterStr := 'CONEX'#195'O TEXTUAL:  ' + UpperCase(Correlatos);
    DrawWideTextAutoFit(C, FooterR, FooterStr, FontSans,
      Max(9, Round(AH * 0.020)), 8, RGB(148, 163, 184), DT_CENTER or DT_VCENTER or DT_SINGLELINE, True);
  end;
end;

procedure TFormBibliaMens.AtualizarBotaoSplitDual;
begin
  if FBtnSplitDual = nil then Exit;
  if FDualAtivo then
  begin
    FBtnSplitDual.ButtonStyle := wbsSuccess;
    FBtnSplitDual.Caption := 'Limpar Split [F8]';
  end
  else
  begin
    FBtnSplitDual.ButtonStyle := wbsSky;
    FBtnSplitDual.Caption := 'Split Dual [F8]';
  end;
end;

procedure TFormBibliaMens.btnSplitDualClick(Sender: TObject);
begin
  if FDualAtivo then
  begin
    FDualAtivo := False;
    FDualEsqRef := '';
    FDualEsqTipo := '';
    FDualEsqSub := '';
    FDualEsqTexto := '';
    AtualizarBotaoSplitDual;
    AtualizarMonitorPreview;
    Exit;
  end;

  if Trim(FPreviewTexto) = '' then
  begin
    WebAlerta('Selecione primeiro um vers'#237'culo ou par'#225'grafo para fixar na coluna esquerda do Split 16:9.',
      'Preview Vazio', wdkInfo);
    Exit;
  end;

  FDualAtivo := True;
  FDualEsqRef := FPreviewRef;
  FDualEsqTipo := FPreviewTestamento;
  FDualEsqSub := FPreviewNomeLivro;
  FDualEsqTexto := FPreviewTexto;
  AtualizarBotaoSplitDual;
  AtualizarMonitorPreview;
end;



procedure TFormBibliaMens.AtualizarMonitorPreview;

var

  Bmp: TBitmap;

begin

  if (imgPreview = nil) or (pnlBoxPreview = nil) then Exit;

  if FDualAtivo then
    lblInfoPreview.Caption := Format('SPLIT 16:9: [%s]  x  [%s]', [FDualEsqRef, FPreviewRef])
  else if Pos('WMB', UpperCase(FPreviewTestamento)) = 1 then
    lblInfoPreview.Caption := Format('Selecionado: %s [Mensagem WMB]', [FPreviewRef])
  else
    lblInfoPreview.Caption := Format('Selecionado: %s (ARC)', [FPreviewRef]);

  Bmp := TBitmap.Create;
  try
    if FDualAtivo then
      RenderizarSlideDualCompare(Bmp, Max(320, imgPreview.Width), Max(150, imgPreview.Height),
        FDualEsqRef, FDualEsqTipo, FDualEsqSub, FDualEsqTexto,
        FPreviewRef, FPreviewTestamento, FPreviewNomeLivro, FPreviewTexto, False)
    else
      RenderizarSlideBiblia(Bmp, Max(320, imgPreview.Width), Max(150, imgPreview.Height),
        FPreviewRef, FPreviewTestamento, FPreviewNomeLivro,
        FPreviewCapitulo, FPreviewVersiculo, FPreviewTexto, False, False);

    imgPreview.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;

end;



procedure TFormBibliaMens.AtualizarMonitorProgram;

var

  Bmp: TBitmap;

begin
  if FLbVersiculos <> nil then
    FLbVersiculos.Invalidate;

  if (imgProgram = nil) or (pnlBoxProgram = nil) then Exit;



  Bmp := TBitmap.Create;

  try

    if not FTelaoAtivo then

    begin

      lblInfoProgram.Caption := 'Status: TEL'#195'O EM ESPERA (FORA DO AR)';

      lblInfoProgram.Font.Color := CLR_TXT_MUTED;

      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),

        '', '', '', 0, 0, '', False, True);

    end

    else if FBlackoutAtivo then

    begin

      lblInfoProgram.Caption := 'NO AR: TELA PRETA (BLACKOUT ATIVO) - ' + FProgRef;

      lblInfoProgram.Font.Color := CLR_AVISO;

      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),

        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,

        '[TELA PRETA ATIVA NO TEL'#195'O] ' + FProgTexto, False, False);

    end

    else if FProgDualAtivo then
    begin
      lblInfoProgram.Caption := Format('NO AR SPLIT 16:9: %s  x  %s', [FProgDualEsqRef, FProgRef]);
      lblInfoProgram.Font.Color := CLR_PERIGO;
      RenderizarSlideDualCompare(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),
        FProgDualEsqRef, FProgDualEsqTipo, FProgDualEsqSub, FProgDualEsqTexto,
        FProgRef, FProgTestamento, FProgNomeLivro, FProgTexto, False);
    end
    else

    begin

      lblInfoProgram.Caption := 'NO AR NO TEL'#195'O: ' + FProgRef;

      lblInfoProgram.Font.Color := CLR_PERIGO;

      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),

        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,

        FProgTexto, False, False);

    end;

    imgProgram.Picture.Bitmap.Assign(Bmp);

  finally

    Bmp.Free;

  end;

end;



procedure TFormBibliaMens.OnProjectionEncerrada(Sender: TObject;
  ANovoDono: TProgramOwner);
begin
  FTelaoAtivo := False;
  FBlackoutAtivo := False;
  AtualizarMonitorProgram;
end;

procedure TFormBibliaMens.ProjetarBitmapTelaoSuave(ABitmap: TBitmap;
  AAtivarJanelaTelao: Boolean);
var
  Estilo: TVMixTransitionStyle;
  DurMs: Integer;
begin
  if (ABitmap = nil) or (FormExibicao = nil) then Exit;
  LerTransicaoModuloINI('BIBLIA_APRESENTACAO', vtsFade, 350, Estilo, DurMs);
  if FormExibicao.Visible and (not FormExibicao.VideoAberto) and
     (not AAtivarJanelaTelao) and (Estilo <> vtsCut) and (DurMs > 0) then
    FormExibicao.TransicionarParaBitmap(ABitmap, Estilo, DurMs, False)
  else
    FormExibicao.ExibirBitmap(ABitmap, AAtivarJanelaTelao);
end;

procedure TFormBibliaMens.ProjetarPreviewAtual(AAtivarJanelaTelao: Boolean);
var
  BmpTelao: TBitmap;
  MonIdx: Integer;
  Dono: TProgramOwner;
begin
  if Trim(FPreviewTexto) = '' then Exit;

  FProgRef := FPreviewRef;
  FProgTestamento := FPreviewTestamento;
  FProgNomeLivro := FPreviewNomeLivro;
  FProgCapitulo := FPreviewCapitulo;
  FProgVersiculo := FPreviewVersiculo;
  FProgTexto := FPreviewTexto;
  FProgMsgId := FPreviewMsgId;
  FProgDualAtivo := FDualAtivo;
  if FDualAtivo then
  begin
    FProgDualEsqRef := FDualEsqRef;
    FProgDualEsqTipo := FDualEsqTipo;
    FProgDualEsqSub := FDualEsqSub;
    FProgDualEsqTexto := FDualEsqTexto;
  end;

  if (Pos('WMB', UpperCase(FProgTestamento)) > 0) or
     ((pgcBibliaMens <> nil) and
      (pgcBibliaMens.ActivePage = tsMensagens)) then
    Dono := poMensagem
  else
    Dono := poBiblia;

  FTelaoAtivo := True;
  FBlackoutAtivo := False;

  MonIdx := cboMonitores.ItemIndex;
  if MonIdx < 0 then MonIdx := ProjectionManager.ObterMonitorProgram;
  ProjectionManager.AssumirProgram(Dono, Self, OnProjectionEncerrada, MonIdx);
  ProjectionManager.RegistrarKeyDownTelao(OnTelaoKeyDown);



  BmpTelao := TBitmap.Create;

  try
    if FProgDualAtivo then
      RenderizarSlideDualCompare(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,
        FProgDualEsqRef, FProgDualEsqTipo, FProgDualEsqSub, FProgDualEsqTexto,
        FProgRef, FProgTestamento, FProgNomeLivro, FProgTexto, False)
    else
      RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,
        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
        FProgTexto, False, False);

    ProjetarBitmapTelaoSuave(BmpTelao, AAtivarJanelaTelao);

  finally

    BmpTelao.Free;

  end;



  AtualizarMonitorProgram;

  if Dono = poBiblia then
    RegistrarHistoricoCulto('BIBLIA', 'PROJETOU_BIBLIA', FProgRef,
      Format('Livro: %s | Cap %d:%d (%s)', [FProgNomeLivro, FProgCapitulo, FProgVersiculo, FProgTestamento]),
      FProgTexto, 0, FProgRef)
  else
    RegistrarHistoricoCulto('MENSAGEM', 'PROJETOU_MENSAGEM', FProgRef,
      Format('Serm'#227'o: %s | Par'#225'grafo #%d (%s)', [FProgNomeLivro, FProgVersiculo, FProgTestamento]),
      FProgTexto, FProgMsgId, IntToStr(FProgVersiculo));

end;



procedure TFormBibliaMens.btnProjetarClick(Sender: TObject);

begin

  ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.grdVersiculosDblClick(Sender: TObject);

begin

  ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.grdVersiculosKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    ProjetarPreviewAtual(False);

  end;

end;



procedure TFormBibliaMens.btnVersAntClick(Sender: TObject);

begin

  if pgcBibliaMens.ActivePage = tsBiblia then

  begin

    if not qrVersiculos.Active then Exit;

    if not qrVersiculos.Bof then

    begin

      qrVersiculos.Prior;

      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then

        ProjetarPreviewAtual(False);

    end

    else if (not FModoBuscaPalavra) and (FCapituloAtual > 1) then

    begin

      Dec(FCapituloAtual);

      AtualizarGradeCapitulos;

      CarregarCapitulo(FLivroAtualID, FCapituloAtual, 999);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then
        ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsMensagens then
  begin
    if MoverParagrafoMsg(-1) then
    begin
      lbParagrafosMensagemClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end;
end;



procedure TFormBibliaMens.btnVersProxClick(Sender: TObject);

begin

  if pgcBibliaMens.ActivePage = tsBiblia then

  begin

    if not qrVersiculos.Active then Exit;

    if not qrVersiculos.Eof then

    begin

      qrVersiculos.Next;

      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then

        ProjetarPreviewAtual(False);

    end

    else if (not FModoBuscaPalavra) and (FCapituloAtual < FLivroAtualQtdCap) then

    begin

      Inc(FCapituloAtual);

      AtualizarGradeCapitulos;

      CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then
        ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsMensagens then
  begin
    if MoverParagrafoMsg(1) then
    begin
      lbParagrafosMensagemClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end;
end;



procedure TFormBibliaMens.btnBlackoutClick(Sender: TObject);

var

  BmpTelao: TBitmap;

begin

  if not FTelaoAtivo then Exit;

  FBlackoutAtivo := not FBlackoutAtivo;



  if FormExibicao <> nil then

  begin

    BmpTelao := TBitmap.Create;

    try

      RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,

        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,

        FProgTexto, FBlackoutAtivo, False);

      ProjetarBitmapTelaoSuave(BmpTelao, False);

    finally

      BmpTelao.Free;

    end;

  end;

  AtualizarMonitorProgram;

end;



procedure TFormBibliaMens.btnEditarLayoutClick(Sender: TObject);

var

  FrmEditor: TFormEditorBiblia;

  BmpTelao: TBitmap;

begin

  FrmEditor := TFormEditorBiblia.Create(Self);

  try

    FrmEditor.DefinirVersiculoExemplo(

      FPreviewRef, FPreviewTestamento, FPreviewNomeLivro,

      FPreviewCapitulo, FPreviewVersiculo, FPreviewTexto);



    if FrmEditor.ShowModal = mrOk then

    begin

      AtualizarMonitorPreview;

      AtualizarMonitorProgram;



      if FTelaoAtivo and (FormExibicao <> nil) and FormExibicao.Visible then

      begin

        BmpTelao := TBitmap.Create;

        try

          RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,

            FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,

            FProgTexto, FBlackoutAtivo, False);

          ProjetarBitmapTelaoSuave(BmpTelao, False);

        finally

          BmpTelao.Free;

        end;

      end;

    end;

  finally

    FrmEditor.Free;

  end;

end;



procedure TFormBibliaMens.btnFecharExibicaoClick(Sender: TObject);
begin
  FTelaoAtivo := False;
  FBlackoutAtivo := False;
  if ProjectionManager.EstaNoArComo(poBiblia, Self) or
     ProjectionManager.EstaNoArComo(poMensagem, Self) then
    ProjectionManager.PararProgram(True);
  AtualizarMonitorProgram;
end;



procedure TFormBibliaMens.OnTelaoKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  case Key of

    VK_RIGHT, VK_DOWN, VK_NEXT, VK_SPACE:

      begin

        Key := 0;

        btnVersProxClick(Self);

      end;

    VK_LEFT, VK_UP, VK_PRIOR:

      begin

        Key := 0;

        btnVersAntClick(Self);

      end;

    Ord('B'):

      begin

        Key := 0;

        btnBlackoutClick(Self);

      end;

    VK_ESCAPE:

      begin

        Key := 0;

        btnFecharExibicaoClick(Self);

      end;

  end;

end;



procedure TFormBibliaMens.FormKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin
  if (Key = VK_F3) and (Shift = []) then
  begin
    Key := 0;
    btnAbrirPesquisaClick(Self);
    Exit;
  end;

  if (Key = VK_F4) and (not (ssAlt in Shift)) and (not (ssCtrl in Shift)) then

  begin

    Key := 0;

    btnEditarLayoutClick(Self);

  end

  else if Key = VK_F5 then

  begin

    Key := 0;

    ProjetarPreviewAtual(False);

  end
  else if (Key = VK_F8) or ((ssCtrl in Shift) and (Key = Ord('D'))) then
  begin
    Key := 0;
    btnSplitDualClick(Self);
  end

  else if Key = VK_ESCAPE then

  begin

    if FTelaoAtivo then

    begin

      Key := 0;

      btnFecharExibicaoClick(Self);

    end;

  end

  else if (Key = Ord('B')) and (Shift = []) and (not (ActiveControl is TCustomEdit)) then

  begin

    if FTelaoAtivo then

    begin

      Key := 0;

      btnBlackoutClick(Self);

    end;

  end;

end;






procedure TFormBibliaMens.ExecutarBuscaRapida(AProjetarImediato: Boolean);

var
  P: TFormPesquisaEscrituras;

  Termo: string;

  LivroID, Cap, Vers: Integer;

begin

  Termo := Trim(edtBuscaRapida.Text);

  if Termo = '' then

  begin

    btnLimparBuscaClick(Self);

    Exit;

  end;



  if TentarInterpretarReferencia(Termo, LivroID, Cap, Vers) then

  begin

    if pgcBibliaMens.ActivePage <> tsBiblia then

      tabBarBibliaMens.ActivateTab(0);



    FFiltroTestamento := '';

    edtFiltroLivro.Text := '';

    AtualizarEstiloBotoesTestamento;



    FCarregando := True;

    try

      qrLivros.Close;

      qrLivros.SQL.Text := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';

      qrLivros.Open;

      qrLivros.Locate('ID_LIVRO', LivroID, []);



      FLivroAtualID := qrLivros.FieldByName('ID_LIVRO').AsInteger;

      FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;

      FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;

      FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;

      FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;

      FCapituloAtual := Cap;

    finally

      FCarregando := False;

    end;



    AtualizarGradeCapitulos;

    CarregarCapitulo(FLivroAtualID, FCapituloAtual, Vers);

    if AProjetarImediato then

      ProjetarPreviewAtual(False);

    Exit;

  end;



  { Nao e referencia: pesquisa por palavras/frase/IA na Pesquisa nas Escrituras }
  P := AbrirPesquisaEscrituras;
  if P <> nil then
    P.PesquisarTexto(Termo, fpAmbas);

end;



procedure TFormBibliaMens.edtBuscaRapidaKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    ExecutarBuscaRapida(ssCtrl in Shift);

  end;

end;



procedure TFormBibliaMens.btnBuscarRapidoClick(Sender: TObject);

begin

  ExecutarBuscaRapida(False);

end;



procedure TFormBibliaMens.btnLimparBuscaClick(Sender: TObject);

begin

  edtBuscaRapida.Text := '';

  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);

  dgCapitulos.Invalidate;

end;



procedure TFormBibliaMens.btnFixarFilaClick(Sender: TObject);
var
  P: TFormPesquisaEscrituras;
begin
  { Adiciona o item do Preview ao Estudo ativo (montado na Pesquisa) e ao Roteiro rapido }
  if Trim(FPreviewTexto) = '' then Exit;
  P := ObterPesquisaEscrituras(True);
  if P = nil then Exit;
  if Pos('WMB', UpperCase(FPreviewTestamento)) = 1 then
    P.AdicionarItemAoEstudoAtivo('MENSAGEM', FPreviewRef, FPreviewNomeLivro,
      '', FPreviewVersiculo, 0, FPreviewCapitulo, FPreviewVersiculo, FPreviewTexto, True)
  else
  begin
    if cboRoteiroCulto.Items.IndexOf(FPreviewRef) < 0 then
      cboRoteiroCulto.Items.Add(FPreviewRef);
    cboRoteiroCulto.ItemIndex := cboRoteiroCulto.Items.IndexOf(FPreviewRef);
    P.AdicionarItemAoEstudoAtivo('BIBLIA', FPreviewRef,
      FPreviewNomeLivro + ' (ARC)', '', 0, FLivroAtualID,
      FPreviewCapitulo, FPreviewVersiculo, FPreviewTexto, True);
  end;
end;



procedure TFormBibliaMens.cboRoteiroCultoChange(Sender: TObject);

begin

  if cboRoteiroCulto.ItemIndex >= 0 then

  begin

    edtBuscaRapida.Text := cboRoteiroCulto.Text;

    ExecutarBuscaRapida(False);

  end;

end;



procedure TFormBibliaMens.btnLimparRoteiroClick(Sender: TObject);

begin

  cboRoteiroCulto.Items.Clear;

end;



{ ============================================================================

  ABA 2: BUSCA NA BIBLIA (ESTILO TABERNACULO DA FE)

============================================================================ }

































{ ============================================================================

  ABA 3: MENSAGENS DE WILLIAM MARRION BRANHAM (415 SERMOES)

============================================================================ }



procedure TFormBibliaMens.CarregarCatalogoMensagens;

var

  qrMsg: TIB_Query;

  AnoFiltro: Integer;

  FiltroTxt, TitNorm, LocNorm, DataNorm: string;

  Item: TItemCatMensagem;

begin

  if not dmDados.cnMestre.Connected then Exit;

  if not TabelaWmbMensagensExiste then Exit;



  AnoFiltro := 0;

  if (cboAnoMensagens <> nil) and (cboAnoMensagens.ItemIndex > 0) then

    AnoFiltro := Integer(cboAnoMensagens.Items.Objects[cboAnoMensagens.ItemIndex]);



  FiltroTxt := UpperCase(RemoverAcentos(Trim(edtFiltroTituloMsg.Text)));



  lbCatMensagens.Items.BeginUpdate;

  try

    lbCatMensagens.Items.Clear;

    LimparListaObjetos(FCatMensagens);

    FMensagemAtiva := nil;



    qrMsg := TIB_Query.Create(Self);

    try

      qrMsg.IB_Connection := dmDados.cnMestre;

      qrMsg.IB_Transaction := dmDados.IB_Transaction1;

      qrMsg.SQL.Text :=

        'SELECT ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_SERMAO, ' +

        'DATA_FORMATADA, ANO, TRADUCAO, QTD_PARAGRAFOS ' +

        'FROM WMB_MENSAGENS ORDER BY TITULO, DATA_SERMAO';

      qrMsg.Open;

      while not qrMsg.Eof do

      begin

        if (AnoFiltro > 0) and (qrMsg.FieldByName('ANO').AsInteger <> AnoFiltro) then

        begin

          qrMsg.Next;

          Continue;

        end;



        if FiltroTxt <> '' then

        begin

          TitNorm := UpperCase(RemoverAcentos(qrMsg.FieldByName('TITULO').AsString));

          LocNorm := UpperCase(RemoverAcentos(qrMsg.FieldByName('LOCAL_SERMAO').AsString));

          DataNorm := UpperCase(qrMsg.FieldByName('DATA_FORMATADA').AsString);

          if (Pos(FiltroTxt, TitNorm) = 0) and (Pos(FiltroTxt, LocNorm) = 0) and

             (Pos(FiltroTxt, DataNorm) = 0) then

          begin

            qrMsg.Next;

            Continue;

          end;

        end;



        Item := TItemCatMensagem.Create;

        Item.IDMensagem := qrMsg.FieldByName('ID_MENSAGEM').AsInteger;

        Item.Codigo := qrMsg.FieldByName('CODIGO').AsString;

        Item.Titulo := qrMsg.FieldByName('TITULO').AsString;

        Item.LocalSermao := qrMsg.FieldByName('LOCAL_SERMAO').AsString;

        Item.DataSermao := qrMsg.FieldByName('DATA_SERMAO').AsString;

        Item.DataFormatada := qrMsg.FieldByName('DATA_FORMATADA').AsString;

        Item.Ano := qrMsg.FieldByName('ANO').AsInteger;

        Item.Traducao := qrMsg.FieldByName('TRADUCAO').AsString;

        Item.QtdParagrafos := qrMsg.FieldByName('QTD_PARAGRAFOS').AsInteger;

        FCatMensagens.Add(Item);

        lbCatMensagens.Items.AddObject(Item.Titulo, Item);



        qrMsg.Next;

      end;

      qrMsg.Close;

    finally

      qrMsg.Free;

    end;

  finally

    lbCatMensagens.Items.EndUpdate;

  end;



  lblCatMsgHeader.Caption := Format('CAT'#193'LOGO (%d)', [FCatMensagens.Count]);

  if lbCatMensagens.Items.Count > 0 then

  begin

    lbCatMensagens.ItemIndex := 0;

    lbCatMensagensClick(Self);

  end

  else

  begin

    LimparLinhasMsg;

    if FCatMensagens.Count = 0 then

      lblTituloMensagemAtiva.Caption := 'Acervo vazio. Clique em "Importar / Atualizar Mensagens" ao lado para carregar os 415 sermoes.'

    else

      lblTituloMensagemAtiva.Caption := 'Nenhuma mensagem corresponde ao filtro.';

  end;

end;



procedure TFormBibliaMens.cboAnoMensagensChange(Sender: TObject);

begin

  CarregarCatalogoMensagens;

end;



procedure TFormBibliaMens.edtFiltroTituloMsgChange(Sender: TObject);
begin
  if Trim(edtFiltroTituloMsg.Text) = '' then
  begin
    if FTimerFiltroMsg <> nil then FTimerFiltroMsg.Enabled := False;
    CarregarCatalogoMensagens;
  end
  else if FTimerFiltroMsg <> nil then
  begin
    FTimerFiltroMsg.Enabled := False;
    FTimerFiltroMsg.Enabled := True;
  end
  else
    CarregarCatalogoMensagens;
end;



procedure TFormBibliaMens.btnLimparFiltroMsgClick(Sender: TObject);

begin

  edtFiltroTituloMsg.Text := '';

  cboAnoMensagens.ItemIndex := 0;

  CarregarCatalogoMensagens;

end;



procedure TFormBibliaMens.ProgressoImportacao(const AMensagem: string; AAtual, ATotal: Integer);

begin

  if ATotal > 0 then

    AtualizarAguarde('Importando Mensagens de W. M. Branham (' + IntToStr((AAtual * 100) div ATotal) + '%)', AMensagem)

  else

    AtualizarAguarde('Importando Mensagens de W. M. Branham...', AMensagem);

  Application.ProcessMessages;

end;



procedure TFormBibliaMens.btnImportarMensagensClick(Sender: TObject);

var

  CaminhoCache, CaminhoEscolhido, Erro: string;

  TotalM, TotalP, Cadastradas: Integer;

  DlgOpen: TOpenDialog;

  MsgConfirmacao: string;

begin

  Cadastradas := ContarMensagensCadastradas;

  CaminhoCache := ExtractFilePath(ParamStr(0)) + 'DATA\mensagens_wmb_completo.json';

  if not FileExists(CaminhoCache) then

    CaminhoCache := ExtractFilePath(ParamStr(0)) + 'mensagens_wmb_completo.json';



  if FileExists(CaminhoCache) then

  begin

    if Cadastradas > 0 then

      MsgConfirmacao := Format('O banco de dados ja possui %d mensagens cadastradas.'#13#10#13#10 +

        'Deseja reimportar/atualizar todo o acervo a partir do arquivo local?'#13#10 +

        '(%s)', [Cadastradas, CaminhoCache])

    else

      MsgConfirmacao := 'Foi localizado o arquivo completo com as 415 mensagens e 91.165 paragrafos de William M. Branham (Tabernaculo da Fe):'#13#10#13#10 +

        CaminhoCache + #13#10#13#10 +

        'Deseja importar todas as mensagens para este computador agora?';



    if not WebConfirmar('Importador de Mensagens - Tabernaculo da Fe',

      MsgConfirmacao, 'Sim, Importar Agora', 'Cancelar') then

      Exit;



    CaminhoEscolhido := CaminhoCache;

  end

  else

  begin

    if not WebConfirmar('Importador de Mensagens - Tabernaculo da Fe',

      'O arquivo local de mensagens nao foi encontrado em DATA\mensagens_wmb_completo.json.'#13#10#13#10 +

      'Deseja selecionar manualmente um arquivo .JSON para importar?',

      'Selecionar Arquivo .JSON', 'Cancelar') then

      Exit;



    DlgOpen := TOpenDialog.Create(Self);

    try

      DlgOpen.Title := 'Selecione o arquivo de mensagens (.json):';

      DlgOpen.Filter := 'Arquivo JSON de Mensagens (*.json)|*.json|Todos os Arquivos (*.*)|*.*';

      DlgOpen.InitialDir := ExtractFilePath(ParamStr(0)) + 'DATA';

      if not DlgOpen.Execute then Exit;

      CaminhoEscolhido := DlgOpen.FileName;

    finally

      DlgOpen.Free;

    end;

  end;



  ExibirAguarde(True, 'Importando Mensagens de W. M. Branham...',

    'Por favor, aguarde enquanto o acervo completo e gravado no banco de dados...');

  try

    if ImportarMensagensJSON(CaminhoEscolhido, ProgressoImportacao, TotalM, TotalP, Erro) then

    begin

      ExibirAguarde(False);

      WebSucesso(Format('Acervo importado com sucesso!'#13#10#13#10 +

        'Total de Serm???es gravados: %d'#13#10 +

        'Total de Par???grafos gravados: %d', [TotalM, TotalP]),

        'Importa??????o Conclu???da');

      CarregarCatalogoMensagens;

    end

    else

    begin

      ExibirAguarde(False);

      WebErro('Falha ao importar mensagens:'#13#10 + Erro, 'Erro na Importacao');

    end;

  finally

    ExibirAguarde(False);

  end;

end;



procedure TFormBibliaMens.lbCatMensagensDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TItemCatMensagem;
  Sel, IsHot: Boolean;
  Meta1, Meta2, PillTxt: string;
  TitleR, PillR: TRect;
  PillW: Integer;
begin
  C := lbCatMensagens.Canvas;
  if (Index < 0) or (Index >= lbCatMensagens.Items.Count) then Exit;
  Item := TItemCatMensagem(lbCatMensagens.Items.Objects[Index]);
  if Item = nil then Exit;

  Sel := odSelected in State;
  IsHot := (not Sel) and (lbCatMensagens.HotIndex = Index);
  if Sel then
    C.Brush.Color := RGB(219, 234, 254)
  else if IsHot then
    C.Brush.Color := RGB(239, 246, 255)
  else if Odd(Index) then
    C.Brush.Color := RGB(248, 250, 252)
  else
    C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  if Sel then
  begin
    C.Brush.Color := RGB(37, 99, 235);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top, Rect.Left + 4, Rect.Bottom - 1));
  end
  else if IsHot then
  begin
    C.Brush.Color := RGB(147, 197, 253);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top + 3, Rect.Left + 3, Rect.Bottom - 4));
  end;

  C.Pen.Color := RGB(226, 232, 240);
  C.MoveTo(Rect.Left, Rect.Bottom - 1);
  C.LineTo(Rect.Right, Rect.Bottom - 1);

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  PillTxt := Format('%d '#167, [Item.QtdParagrafos]);
  PillW := C.TextWidth(PillTxt) + 14;
  if PillW < 36 then PillW := 36;
  PillR := Classes.Rect(Rect.Right - PillW - 8, Rect.Top + 5, Rect.Right - 8, Rect.Top + 21);
  if Sel then
    DrawSmoothRoundRect(C, PillR, 5, RGB(37, 99, 235), clNone, 0)
  else
    DrawSmoothRoundRect(C, PillR, 5, RGB(238, 242, 255), clNone, 0);
  C.Brush.Style := bsClear;
  if Sel then C.Font.Color := clWhite else C.Font.Color := RGB(67, 56, 202);
  DrawText(C.Handle, PChar(PillTxt), Length(PillTxt), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  if Sel then
    C.Font.Color := RGB(30, 58, 138)
  else
    C.Font.Color := RGB(15, 23, 42);
  TitleR := Classes.Rect(Rect.Left + 10, Rect.Top + 4, PillR.Left - 6, Rect.Top + 22);
  DrawText(C.Handle, PChar(Item.Titulo), Length(Item.Titulo), TitleR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  Meta1 := Format('%s  ' + #149 + '  %s', [Item.DataFormatada, Item.LocalSermao]);
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(71, 85, 105);
  C.TextOut(Rect.Left + 10, Rect.Top + 23, Meta1);

  Meta2 := 'Tradu'#231#227'o: ' + Item.Traducao;
  C.Font.Color := RGB(180, 83, 9);
  C.TextOut(Rect.Left + 10, Rect.Top + 39, Meta2);
end;

procedure TFormBibliaMens.lbCatMensagensClick(Sender: TObject);

var

  Item: TItemCatMensagem;

begin

  if (lbCatMensagens.ItemIndex < 0) or

     (lbCatMensagens.ItemIndex >= lbCatMensagens.Items.Count) then Exit;



  Item := TItemCatMensagem(lbCatMensagens.Items.Objects[lbCatMensagens.ItemIndex]);

  if (Item = nil) or (Item = FMensagemAtiva) then Exit;



  CarregarParagrafosMensagem(Item, 1);

end;



procedure TFormBibliaMens.CarregarParagrafosMensagem(AMensagem: TItemCatMensagem;

  AParagrafoAlvo: Integer);

var

  qrPar: TIB_Query;

  ItemP: TItemParagrafoMsg;

  FiltroInt, TxtNorm: string;

  AlvoListIdx, I: Integer;

begin

  if AMensagem = nil then Exit;

  FMensagemAtiva := AMensagem;



  FiltroInt := UpperCase(RemoverAcentos(Trim(edtBuscaInternaMsg.Text)));

  ExtrairPalavrasBusca(edtBuscaInternaMsg.Text, FPalavrasBuscaInternaMsg);



  lbParagrafosMensagem.Items.BeginUpdate;

  try

    LimparLinhasMsg;

    LimparListaObjetos(FParagrafosMsgAtiva);



    qrPar := TIB_Query.Create(Self);

    try

      qrPar.IB_Connection := dmDados.cnMestre;

      qrPar.IB_Transaction := dmDados.IB_Transaction1;

      qrPar.SQL.Text :=

        'SELECT ID_PARAGRAFO, NUM_PARAGRAFO, TEXTO FROM WMB_PARAGRAFOS ' +

        Format('WHERE ID_MENSAGEM = %d ORDER BY NUM_PARAGRAFO', [AMensagem.IDMensagem]);

      qrPar.Open;

      while not qrPar.Eof do

      begin

        if FiltroInt <> '' then

        begin

          TxtNorm := UpperCase(RemoverAcentos(qrPar.FieldByName('TEXTO').AsString));

          if Pos(FiltroInt, TxtNorm) = 0 then

          begin

            qrPar.Next;

            Continue;

          end;

        end;



        ItemP := TItemParagrafoMsg.Create;

        ItemP.IDParagrafo := qrPar.FieldByName('ID_PARAGRAFO').AsInteger;

        ItemP.IDMensagem := AMensagem.IDMensagem;

        ItemP.CodigoMensagem := AMensagem.Codigo;

        ItemP.TituloMensagem := AMensagem.Titulo;

        ItemP.DataFormatada := AMensagem.DataFormatada;

        ItemP.LocalSermao := AMensagem.LocalSermao;

        ItemP.Traducao := AMensagem.Traducao;

        ItemP.Ano := AMensagem.Ano;

        ItemP.NumParagrafo := qrPar.FieldByName('NUM_PARAGRAFO').AsInteger;

        ItemP.Texto := qrPar.FieldByName('TEXTO').AsString;

        FParagrafosMsgAtiva.Add(ItemP);




        qrPar.Next;

      end;

      qrPar.Close;

    finally

      qrPar.Free;

    end;

  finally

    lbParagrafosMensagem.Items.EndUpdate;

  end;



  MontarLinhasMsg;
  lblTituloMensagemAtiva.Caption := Format('%s (%s) - %d par'#225'grafos',

    [AMensagem.Titulo, AMensagem.DataFormatada, FParagrafosMsgAtiva.Count]);



  if lbParagrafosMensagem.Items.Count > 0 then

  begin

    AlvoListIdx := 0;

    for I := 0 to lbParagrafosMensagem.Items.Count - 1 do

      if TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[I]).NumParagrafo >= AParagrafoAlvo then

      begin

        AlvoListIdx := I;

        Break;

      end;

    SelecionarParagrafoMsg(AlvoListIdx);

    lbParagrafosMensagemClick(Self);

  end;

end;



procedure TFormBibliaMens.edtBuscaInternaMsgChange(Sender: TObject);
begin
  if FMensagemAtiva = nil then Exit;
  if Trim(edtBuscaInternaMsg.Text) = '' then
  begin
    if FTimerFiltroIntMsg <> nil then FTimerFiltroIntMsg.Enabled := False;
    CarregarParagrafosMensagem(FMensagemAtiva, 1);
  end
  else if FTimerFiltroIntMsg <> nil then
  begin
    FTimerFiltroIntMsg.Enabled := False;
    FTimerFiltroIntMsg.Enabled := True;
  end
  else
    CarregarParagrafosMensagem(FMensagemAtiva, 1);
end;



procedure TFormBibliaMens.edtIrParaParKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnIrParaParClick(Self);

  end;

end;



procedure TFormBibliaMens.btnIrParaParClick(Sender: TObject);

var

  Alvo, I: Integer;

begin

  Alvo := StrToIntDef(Trim(edtIrParaPar.Text), 1);

  for I := 0 to lbParagrafosMensagem.Items.Count - 1 do

  begin

    if TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[I]).NumParagrafo >= Alvo then

    begin

      SelecionarParagrafoMsg(I);
      lbParagrafosMensagemClick(Self);

      Exit;

    end;

  end;

end;



{ ---------------------------------------------------------------------------
  Leitor de Mensagens: cada paragrafo mostra o texto inteiro. A ListBox guarda a
  altura de cada linha num byte (max. 255 px); paragrafo maior que isso continua
  na linha seguinte (TLinhaMsg), desenhado como um cartao so.
  --------------------------------------------------------------------------- }

constructor TLinhaMsg.Create;
begin
  inherited Create;
  Linhas := TStringList.Create;
end;

destructor TLinhaMsg.Destroy;
begin
  Linhas.Free;
  inherited Destroy;
end;

function TokenComDestaqueMsg(const AToken: string; APalavras: TStringList): Boolean;
var
  J: Integer;
  TokNorm, PalNorm: string;
begin
  Result := False;
  if (APalavras = nil) or (APalavras.Count = 0) or (AToken = '') then Exit;
  TokNorm := UpperCase(RemoverAcentos(AToken));
  for J := 0 to APalavras.Count - 1 do
  begin
    PalNorm := UpperCase(RemoverAcentos(APalavras[J]));
    if (PalNorm <> '') and (Pos(PalNorm, TokNorm) > 0) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

{ Quebra o texto em linhas de no maximo ALargura px (palavra destacada mede em negrito,
  como e desenhada). }
procedure QuebrarLinhasMsg(C: TCanvas; const ATexto: string; ALargura: Integer;
  APalavras: TStringList; ALinhas: TStrings);
var
  S, Tok, Linha: string;
  I, Ini, LarguraLinha, W, EspW: Integer;
begin
  ALinhas.Clear;
  C.Font.Style := [];
  EspW := C.TextWidth(' ');
  S := ATexto;
  for I := 1 to Length(S) do
    if S[I] in [#9, #10, #13] then
      S[I] := ' ';
  Linha := '';
  LarguraLinha := 0;
  I := 1;
  while I <= Length(S) do
  begin
    while (I <= Length(S)) and (S[I] = ' ') do
      Inc(I);
    if I > Length(S) then Break;
    Ini := I;
    while (I <= Length(S)) and (S[I] <> ' ') do
      Inc(I);
    Tok := Copy(S, Ini, I - Ini);
    if TokenComDestaqueMsg(Tok, APalavras) then
      C.Font.Style := [fsBold]
    else
      C.Font.Style := [];
    W := C.TextWidth(Tok);
    C.Font.Style := [];
    if (Linha <> '') and (LarguraLinha + EspW + W > ALargura) then
    begin
      ALinhas.Add(Linha);
      Linha := '';
      LarguraLinha := 0;
    end;
    if Linha = '' then
    begin
      Linha := Tok;
      LarguraLinha := W;
    end
    else
    begin
      Linha := Linha + ' ' + Tok;
      Inc(LarguraLinha, EspW + W);
    end;
  end;
  if Linha <> '' then
    ALinhas.Add(Linha);
end;

procedure DesenharLinhaMsg(C: TCanvas; X, Y, ALinhaH: Integer; const ALinha: string;
  APalavras: TStringList; ACor: TColor);
var
  I, Ini, W, EspW: Integer;
  Tok: string;
  Hl: Boolean;
begin
  C.Brush.Style := bsClear;
  C.Font.Style := [];
  C.Font.Color := ACor;
  if (APalavras = nil) or (APalavras.Count = 0) then
  begin
    C.TextOut(X, Y, ALinha);
    Exit;
  end;
  EspW := C.TextWidth(' ');
  I := 1;
  while I <= Length(ALinha) do
  begin
    while (I <= Length(ALinha)) and (ALinha[I] = ' ') do
      Inc(I);
    if I > Length(ALinha) then Break;
    Ini := I;
    while (I <= Length(ALinha)) and (ALinha[I] <> ' ') do
      Inc(I);
    Tok := Copy(ALinha, Ini, I - Ini);
    Hl := TokenComDestaqueMsg(Tok, APalavras);
    if Hl then
      C.Font.Style := [fsBold]
    else
      C.Font.Style := [];
    W := C.TextWidth(Tok);
    if Hl then
    begin
      C.Brush.Style := bsSolid;
      C.Brush.Color := RGB(254, 240, 138);
      C.FillRect(Classes.Rect(X - 2, Y, X + W + 2, Y + ALinhaH - 1));
      C.Brush.Style := bsClear;
      C.Font.Color := RGB(133, 77, 14);
    end
    else
      C.Font.Color := ACor;
    C.TextOut(X, Y, Tok);
    Inc(X, W + EspW);
  end;
  C.Font.Style := [];
end;

function TFormBibliaMens.LarguraTextoMsg: Integer;
begin
  { mede sempre como se a barra de rolagem estivesse visivel: a largura nao muda quando ela aparece }
  Result := lbParagrafosMensagem.ClientWidth - 40;
  if (not lbParagrafosMensagem.HandleAllocated) or
     ((GetWindowLong(lbParagrafosMensagem.Handle, GWL_STYLE) and WS_VSCROLL) = 0) then
    Dec(Result, GetSystemMetrics(SM_CXVSCROLL));
  if Result < 200 then
    Result := 200;
end;

procedure TFormBibliaMens.LimparLinhasMsg;
begin
  lbParagrafosMensagem.Items.Clear;
  if FLinhasMsg <> nil then
    LimparListaObjetos(FLinhasMsg);
end;

procedure TFormBibliaMens.MontarLinhasMsg;
var
  SelObj, TopoObj: TObject;
  Linhas: TStringList;
  C: TCanvas;
  I, J, K, Lim, Max1, MaxN: Integer;
  L: TLinhaMsg;
  Item: TItemParagrafoMsg;
begin
  if FLinhasMsg = nil then Exit;
  SelObj := nil;
  TopoObj := nil;
  if (lbParagrafosMensagem.ItemIndex >= 0) and (lbParagrafosMensagem.ItemIndex < lbParagrafosMensagem.Items.Count) then
    SelObj := lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex];
  if (lbParagrafosMensagem.TopIndex >= 0) and (lbParagrafosMensagem.TopIndex < lbParagrafosMensagem.Items.Count) then
    TopoObj := lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.TopIndex];
  FLarguraMsg := LarguraTextoMsg;
  C := lbParagrafosMensagem.Canvas;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := MSG_FONTE;
  C.Font.Style := [];
  FLinhaHMsg := C.TextHeight('Ag') + 3;
  Max1 := Max(1, (MSG_ALTURA_MAX - MSG_TOPO_1A - MSG_BASE) div FLinhaHMsg);
  MaxN := Max(1, (MSG_ALTURA_MAX - MSG_TOPO_CONT - MSG_BASE) div FLinhaHMsg);
  Linhas := TStringList.Create;
  lbParagrafosMensagem.Items.BeginUpdate;
  try
    LimparLinhasMsg;
    for I := 0 to FParagrafosMsgAtiva.Count - 1 do
    begin
      Item := TItemParagrafoMsg(FParagrafosMsgAtiva[I]);
      QuebrarLinhasMsg(C, Item.Texto, FLarguraMsg, FPalavrasBuscaInternaMsg, Linhas);
      if Linhas.Count = 0 then
        Linhas.Add('');
      J := 0;
      repeat
        L := TLinhaMsg.Create;
        L.Item := Item;
        L.Primeira := J = 0;
        if J = 0 then Lim := Max1 else Lim := MaxN;
        K := 0;
        while (K < Lim) and (J < Linhas.Count) do
        begin
          L.Linhas.Add(Linhas[J]);
          Inc(J);
          Inc(K);
        end;
        L.Ultima := J >= Linhas.Count;
        { na TList antes do AddObject: o WM_MEASUREITEM chega durante o AddObject }
        FLinhasMsg.Add(L);
        lbParagrafosMensagem.Items.AddObject(IntToStr(Item.NumParagrafo), Item);
      until J >= Linhas.Count;
    end;
  finally
    lbParagrafosMensagem.Items.EndUpdate;
    Linhas.Free;
  end;
  { selecao antes do topo: rolar ja repinta as linhas, que precisam saber qual paragrafo esta selecionado }
  if SelObj <> nil then
  begin
    I := LinhaDoParagrafoMsg(SelObj, False);
    if I >= 0 then
      lbParagrafosMensagem.ItemIndex := I;
  end;
  if TopoObj <> nil then
  begin
    I := LinhaDoParagrafoMsg(TopoObj, False);
    if I >= 0 then
      lbParagrafosMensagem.TopIndex := I;
  end;
  lbParagrafosMensagem.Invalidate;
end;

procedure TFormBibliaMens.ConferirLarguraMsg;
begin
  if (FLinhasMsg <> nil) and (FLinhasMsg.Count > 0) and lbParagrafosMensagem.HandleAllocated and
     (LarguraTextoMsg <> FLarguraMsg) then
    MontarLinhasMsg;
end;

function TFormBibliaMens.AlturaLinhaMsg(AIndex: Integer): Integer;
var
  L: TLinhaMsg;
begin
  Result := 60;
  if (FLinhasMsg = nil) or (AIndex < 0) or (AIndex >= FLinhasMsg.Count) or (FLinhaHMsg <= 0) then Exit;
  L := TLinhaMsg(FLinhasMsg[AIndex]);
  Result := L.Linhas.Count * FLinhaHMsg;
  if L.Primeira then
    Inc(Result, MSG_TOPO_1A)
  else
    Inc(Result, MSG_TOPO_CONT);
  if L.Ultima then
    Inc(Result, MSG_BASE);
  if L.Primeira and L.Ultima and (Result < 60) then
    Result := 60;
  if Result > MSG_ALTURA_MAX then
    Result := MSG_ALTURA_MAX;
end;

function TFormBibliaMens.LinhaDoParagrafoMsg(AItem: TObject; AUltima: Boolean): Integer;
var
  I: Integer;
begin
  Result := -1;
  if (FLinhasMsg = nil) or (AItem = nil) then Exit;
  for I := 0 to FLinhasMsg.Count - 1 do
    if TLinhaMsg(FLinhasMsg[I]).Item = AItem then
    begin
      Result := I;
      if not AUltima then Exit;
    end;
end;

procedure TFormBibliaMens.SelecionarParagrafoMsg(AIndiceLinha: Integer);
var
  Item: TObject;
  P, U, T, H, K: Integer;
begin
  if (AIndiceLinha < 0) or (AIndiceLinha >= lbParagrafosMensagem.Items.Count) then Exit;
  Item := lbParagrafosMensagem.Items.Objects[AIndiceLinha];
  P := LinhaDoParagrafoMsg(Item, False);
  U := LinhaDoParagrafoMsg(Item, True);
  if P < 0 then Exit;
  lbParagrafosMensagem.ItemIndex := P;
  { mostra o paragrafo inteiro quando cabe; se nao cabe, o comeco fica no topo }
  if lbParagrafosMensagem.HandleAllocated and (U >= P) then
  begin
    T := lbParagrafosMensagem.TopIndex;
    if T > P then T := P;
    H := 0;
    for K := T to U do
      Inc(H, SendMessage(lbParagrafosMensagem.Handle, LB_GETITEMHEIGHT, K, 0));
    while (H > lbParagrafosMensagem.ClientHeight) and (T < P) do
    begin
      Dec(H, SendMessage(lbParagrafosMensagem.Handle, LB_GETITEMHEIGHT, T, 0));
      Inc(T);
    end;
    if T <> lbParagrafosMensagem.TopIndex then
      lbParagrafosMensagem.TopIndex := T;
  end;
  lbParagrafosMensagem.Invalidate;
end;

function TFormBibliaMens.MoverParagrafoMsg(ADelta: Integer): Boolean;
var
  Idx: Integer;
begin
  Result := False;
  if (lbParagrafosMensagem.ItemIndex < 0) or
     (lbParagrafosMensagem.ItemIndex >= lbParagrafosMensagem.Items.Count) then Exit;
  Idx := FParagrafosMsgAtiva.IndexOf(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]) + ADelta;
  if (Idx < 0) or (Idx >= FParagrafosMsgAtiva.Count) then Exit;
  SelecionarParagrafoMsg(LinhaDoParagrafoMsg(TObject(FParagrafosMsgAtiva[Idx]), False));
  Result := True;
end;

procedure TFormBibliaMens.lbParagrafosMensagemMeasureItem(Control: TWinControl;
  Index: Integer; var Height: Integer);
begin
  Height := AlturaLinhaMsg(Index);
end;

procedure TFormBibliaMens.lbParagrafosMensagemDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  L: TLinhaMsg;
  Item: TItemParagrafoMsg;
  CardR, BadgeR: TRect;
  Sel, Hot: Boolean;
  BadgeStr: string;
  K, X, Y: Integer;
begin
  C := lbParagrafosMensagem.Canvas;
  C.Brush.Color := RGB(241, 245, 249);
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  if (FLinhasMsg = nil) or (Index < 0) or (Index >= FLinhasMsg.Count) then Exit;
  L := TLinhaMsg(FLinhasMsg[Index]);
  Item := L.Item;
  if Item = nil then Exit;
  { o paragrafo inteiro aparece selecionado, mesmo ocupando varias linhas }
  Sel := (lbParagrafosMensagem.ItemIndex >= 0) and
    (lbParagrafosMensagem.ItemIndex < lbParagrafosMensagem.Items.Count) and
    (lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex] = Item);
  { a ListBox so repinta a linha sob o mouse: realce so em paragrafo de uma linha }
  Hot := (not Sel) and L.Primeira and L.Ultima and (lbParagrafosMensagem.HotIndex = Index);

  CardR := Classes.Rect(Rect.Left + 8, Rect.Top + 3, Rect.Right - 8, Rect.Bottom - 3);
  if not L.Primeira then
    CardR.Top := Rect.Top - 16;
  if not L.Ultima then
    CardR.Bottom := Rect.Bottom + 16;
  IntersectClipRect(C.Handle, Rect.Left, Rect.Top, Rect.Right, Rect.Bottom);
  try
    if Sel then
      DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)
    else if Hot then
      DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)
    else
      DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);

    if L.Primeira then
    begin
      BadgeStr := #167' ' + IntToStr(Item.NumParagrafo);
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 9;
      C.Font.Style := [fsBold];
      BadgeR := Classes.Rect(CardR.Left + 10, CardR.Top + 6,
        CardR.Left + 24 + C.TextWidth(BadgeStr), CardR.Top + 24);
      DrawSmoothRoundRect(C, BadgeR, 5, RGB(33, 61, 138), RGB(33, 61, 138), 1);
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(100, 116, 139);
      C.TextOut(BadgeR.Right + 10, CardR.Top + 8,
        Format('%s (%s)  ' + #149 + '  %s', [Item.TituloMensagem, Item.DataFormatada, Item.Traducao]));
      Y := Rect.Top + MSG_TOPO_1A;
    end
    else
      Y := Rect.Top + MSG_TOPO_CONT;

    C.Font.Name := ObterNomeFonte;
    C.Font.Size := MSG_FONTE;
    X := Rect.Left + 20;
    for K := 0 to L.Linhas.Count - 1 do
    begin
      DesenharLinhaMsg(C, X, Y, FLinhaHMsg, L.Linhas[K], FPalavrasBuscaInternaMsg, RGB(15, 23, 42));
      Inc(Y, FLinhaHMsg);
    end;
  finally
    SelectClipRgn(C.Handle, 0);
  end;
  { o VCL desenha o retangulo de foco por cima (XOR): desenhar de novo o apaga }
  if odFocused in State then
    C.DrawFocusRect(Rect);
end;

procedure TFormBibliaMens.lbParagrafosMensagemClick(Sender: TObject);

var

  Item: TItemParagrafoMsg;

begin
  lbParagrafosMensagem.Invalidate;   { o paragrafo selecionado pode ocupar varias linhas }

  if (lbParagrafosMensagem.ItemIndex < 0) or

     (lbParagrafosMensagem.ItemIndex >= lbParagrafosMensagem.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]);

  if Item = nil then Exit;



  DefinirItemPreview(

    Format(#167'%d - %s (%d)', [Item.NumParagrafo, Item.TituloMensagem, Item.Ano]),

    'WMB ' + Item.Traducao,

    Item.TituloMensagem,

    Item.Ano,

    Item.NumParagrafo,

    Item.Texto);
  FPreviewMsgId := Item.IDMensagem;



  if chkSincronizarTelao.Checked and FTelaoAtivo and (pgcBibliaMens.ActivePage = tsMensagens) then

    ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.lbParagrafosMensagemKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
var
  Passo: Integer;
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnMsgProjetarParClick(Self);
  end
  else if ((Key = VK_DOWN) or (Key = VK_UP)) and (Shift = []) then
  begin
    { anda de paragrafo em paragrafo, mesmo quando um ocupa varias linhas da lista }
    if Key = VK_DOWN then Passo := 1 else Passo := -1;
    Key := 0;
    if MoverParagrafoMsg(Passo) then
      lbParagrafosMensagemClick(Self);
  end;
end;



procedure TFormBibliaMens.btnMsgProjetarParClick(Sender: TObject);

begin

  lbParagrafosMensagemClick(Self);

  ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.btnMsgAddEstudoClick(Sender: TObject);
var
  Item: TItemParagrafoMsg;
  P: TFormPesquisaEscrituras;

begin

  if (lbParagrafosMensagem.ItemIndex < 0) or

     (lbParagrafosMensagem.ItemIndex >= lbParagrafosMensagem.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]);

  if Item = nil then Exit;

  P := ObterPesquisaEscrituras(True);
  if P = nil then Exit;
  P.AdicionarItemAoEstudoAtivo('MENSAGEM',

    Format('%s (%s) - '#167'%d', [Item.TituloMensagem, Item.DataFormatada, Item.NumParagrafo]),

    Item.Traducao, Item.CodigoMensagem, Item.NumParagrafo, 0, Item.Ano, Item.NumParagrafo, Item.Texto, True);

end;



{ ============================================================================

  ABA 4: BUSCA NAS MENSAGENS (NOS 91.165 PARAGRAFOS DE W. M. BRANHAM)

============================================================================ }






























{ ============================================================================

  ABA 5: ESTUDO (ROTEIROS DE VERSICULOS + PARAGRAFOS WMB + NOTAS)

============================================================================ }



























































procedure TFormBibliaMens.btnMsgAbrirSelecaoClick(Sender: TObject);
var
  ParFoco: Integer;
  ItemP: TItemParagrafoMsg;
begin
  if FMensagemAtiva = nil then
  begin
    WebAlerta('Selecione uma mensagem no cat'#225'logo para abrir a tela de sele'#231#227'o.', 'Sele'#231#227'o');
    Exit;
  end;

  ParFoco := 1;
  if (lbParagrafosMensagem.ItemIndex >= 0) and (lbParagrafosMensagem.ItemIndex < lbParagrafosMensagem.Items.Count) then
  begin
    ItemP := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]);
    if ItemP <> nil then
      ParFoco := ItemP.NumParagrafo;
  end;

  AbrirFormSelecaoParagrafos(FMensagemAtiva.IDMensagem, FMensagemAtiva.Codigo,
    FMensagemAtiva.Titulo, FMensagemAtiva.DataFormatada, FMensagemAtiva.LocalSermao, ParFoco, '');
end;















procedure TFormBibliaMens.AbrirFormSelecaoParagrafos(const AMsgId: Integer;
  const ACodigo, ATitulo, AData, ALocal: string;
  const AParFoco: Integer; const AResumo: string);
var
  F: TFormSelecaoParagrafosMsg;
begin
  F := TFormSelecaoParagrafosMsg.Create(Self);
  try
    F.AbrirMensagemFocada(AMsgId, ACodigo, ATitulo, AData, ALocal, AParFoco, AResumo);
  finally
    FreeAndNil(F);
  end;
end;

procedure TFormBibliaMens.btnLowerThirdOvl3Click(Sender: TObject);
var
  Payload: TGtTitlePayload;
  MonIdx: Integer;
  Kind: TGtTitleKind;
begin
  if Trim(FPreviewTexto) = '' then
  begin
    WebAlerta('Selecione um vers'#237'culo ou cita'#231#227'o no Preview antes de enviar para o Overlay 3.',
      'Preview Vazio', wdkInfo);
    Exit;
  end;

  if Pos('WMB', UpperCase(FPreviewTestamento)) > 0 then
    Kind := gtkWmbCitacao
  else
    Kind := gtkVersiculo;

  Payload := DefaultGtTitlePayload(Kind);
  if FDualAtivo and (Trim(FDualEsqRef) <> '') then
  begin
    Payload.Headline := Trim(FDualEsqRef) + '   |   ' + Trim(FPreviewRef);
    Payload.Subhead := Copy(StringReplace(Trim(FDualEsqTexto), #13#10, ' ', [rfReplaceAll]), 1, 120) +
      '  //  ' + Copy(StringReplace(Trim(FPreviewTexto), #13#10, ' ', [rfReplaceAll]), 1, 120);
  end
  else
  begin
    if Trim(FPreviewRef) <> '' then
      Payload.Headline := Trim(FPreviewRef)
    else
      Payload.Headline := Trim(FPreviewNomeLivro);
    Payload.Subhead := StringReplace(Trim(FPreviewTexto), #13#10, ' ', [rfReplaceAll]);
  end;

  MonIdx := cboMonitores.ItemIndex;
  if MonIdx < 0 then MonIdx := ProjectionManager.ObterMonitorProgram;
  if ProjectionManager.AlternarTituloOverlayGT(3, Payload, MonIdx) then
  begin
    if Kind = gtkWmbCitacao then
      RegistrarHistoricoCulto('MENSAGEM', 'PROJETOU_MENSAGEM', Payload.Headline,
        Format('Lower-Third Ovl 3 | Serm'#227'o: %s | Par'#225'grafo #%d', [FPreviewNomeLivro, FPreviewVersiculo]),
        FPreviewTexto, FPreviewMsgId, IntToStr(FPreviewVersiculo))
    else
      RegistrarHistoricoCulto('BIBLIA', 'PROJETOU_BIBLIA', Payload.Headline,
        Format('Lower-Third Ovl 3 | %s %d:%d', [FPreviewNomeLivro, FPreviewCapitulo, FPreviewVersiculo]),
        FPreviewTexto, 0, FPreviewRef);
  end;
end;

procedure TFormBibliaMens.btnAddAgendaClick(Sender: TObject);
var
  ParNum: Integer;
begin

  if Trim(FPreviewTexto) = '' then
  begin
    WebAlerta('Selecione um vers'#237'culo ou par'#225'grafo no Preview antes de adicionar '#224' Agenda do Culto.',
      'Preview Vazio', wdkInfo);
    Exit;
  end;

  if Pos('WMB', UpperCase(FPreviewTestamento)) > 0 then
  begin
    ParNum := Max(1, FPreviewVersiculo);
    if AgendaAdicionarItem('MENSAGEM', Trim(FPreviewNomeLivro),
         Trim(FPreviewRef) + ' ('#167 + IntToStr(ParNum) + ')',
         FPreviewMsgId, IntToStr(ParNum)) > 0 then
      WebSucesso('Par'#225'grafo WMB adicionado '#224' Agenda do Culto!');
  end
  else
  begin
    if AgendaAdicionarItem('BIBLIA', Trim(FPreviewRef), 'B'#237'blia Sagrada (ARC)', 0, Trim(FPreviewRef)) > 0 then
      WebSucesso('Refer'#234'ncia "' + Trim(FPreviewRef) + '" adicionada '#224' Agenda do Culto!');
  end;
end;

procedure TFormBibliaMens.AbrirEstudoNaFila(AIdEstudo: Integer; AProjetarPrimeiro: Boolean);
var
  I: Integer;
  It: TItemFilaCulto;
  P: TFormPesquisaEscrituras;
begin
  GarantirInicializacaoBiblia;
  RecarregarFilaCulto;
  if (FLbFila = nil) or (AIdEstudo <= 0) then Exit;
  if not pnlStudioDeck.Visible then
    btnEscondeProjetorClick(Self);
  for I := 0 to FLbFila.Items.Count - 1 do
  begin
    It := TItemFilaCulto(FLbFila.Items.Objects[I]);
    if (It <> nil) and (It.Tipo = tfEstudoItem) and (It.RefId = AIdEstudo) then
    begin
      FLbFila.ItemIndex := I;
      AtivarItemFila(I, AProjetarPrimeiro);
      Exit;
    end;
  end;
  { O estudo nao esta na Agenda de hoje: abre na Pesquisa (aba Estudos) }
  P := AbrirPesquisaEscrituras;
  if P <> nil then
    P.AbrirEstudoPorID(AIdEstudo, AProjetarPrimeiro);
end;

procedure TFormBibliaMens.AbrirReferenciaBiblia(const ARef: string; AProjetar: Boolean);
begin
  if (tabBarBibliaMens <> nil) and (tsBiblia <> nil) then
    tabBarBibliaMens.ActivateTab(0)
  else if (pgcBibliaMens <> nil) and (tsBiblia <> nil) then
    pgcBibliaMens.ActivePage := tsBiblia;

  if Trim(ARef) = '' then Exit;
  if edtBuscaRapida <> nil then
  begin
    edtBuscaRapida.Text := Trim(ARef);
    ExecutarBuscaRapida(AProjetar);
  end;
end;

procedure TFormBibliaMens.AbrirMensagemWmbPorID(AIdMsg: Integer; AParFoco: Integer; AProjetar: Boolean);
var
  qrMsg: TIB_Query;
  Cod, Tit, DataF, Loc, TextoPar: string;
  AnoMsg, ParAlvo: Integer;
begin
  if (AIdMsg <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  ParAlvo := Max(1, AParFoco);
  qrMsg := TIB_Query.Create(nil);
  try
    qrMsg.IB_Connection := dmDados.cnMestre;
    qrMsg.IB_Transaction := dmDados.IB_Transaction1;
    qrMsg.SQL.Text := Format(
      'SELECT CODIGO, TITULO, DATA_FORMATADA, LOCAL_SERMAO, ANO FROM WMB_MENSAGENS WHERE ID_MENSAGEM = %d',
      [AIdMsg]);
    qrMsg.Open;
    if qrMsg.IsEmpty then Exit;
    Cod := Trim(qrMsg.FieldByName('CODIGO').AsString);
    Tit := Trim(qrMsg.FieldByName('TITULO').AsString);
    DataF := Trim(qrMsg.FieldByName('DATA_FORMATADA').AsString);
    Loc := Trim(qrMsg.FieldByName('LOCAL_SERMAO').AsString);
    AnoMsg := qrMsg.FieldByName('ANO').AsInteger;
    if AnoMsg <= 0 then
      AnoMsg := StrToIntDef(Copy(DataF, 1, 4), 0);
    qrMsg.Close;

    if AProjetar then
    begin
      qrMsg.SQL.Text := Format(
        'SELECT FIRST 1 TEXTO FROM WMB_PARAGRAFOS WHERE ID_MENSAGEM = %d AND NUM_PARAGRAFO = %d',
        [AIdMsg, ParAlvo]);
      qrMsg.Open;
      if not qrMsg.IsEmpty then
      begin
        TextoPar := Trim(qrMsg.FieldByName('TEXTO').AsString);
        qrMsg.Close;
        DefinirItemPreview(
          Format('%s (%s) - '#167'%d', [Tit, DataF, ParAlvo]),
          'WMB ' + #149 + ' ' + Cod,
          Tit,
          AnoMsg,
          ParAlvo,
          TextoPar,
          AIdMsg);
        ProjetarPreviewAtual(False);
        Exit;
      end;
      qrMsg.Close;
    end;
  finally
    qrMsg.Free;
  end;
  AbrirFormSelecaoParagrafos(AIdMsg, Cod, Tit, DataF, Loc, ParAlvo);
end;
procedure TFormBibliaMens.AbrirCapituloBiblia(AIdLivro, ACapitulo, AVersiculo: Integer);
begin
  GarantirInicializacaoBiblia;
  if not FInicializado then Exit;
  if (tabBarBibliaMens <> nil) and (tsBiblia <> nil) then
    tabBarBibliaMens.ActivateTab(tsBiblia.PageIndex);
  FFiltroTestamento := '';
  edtFiltroLivro.Text := '';
  AtualizarEstiloBotoesTestamento;
  FCarregando := True;
  try
    qrLivros.Close;
    qrLivros.SQL.Text := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';
    qrLivros.Open;
    if not qrLivros.Locate('ID_LIVRO', AIdLivro, []) then Exit;
    FLivroAtualID := qrLivros.FieldByName('ID_LIVRO').AsInteger;
    FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;
    FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;
    FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;
    FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;
    FCapituloAtual := Max(1, Min(ACapitulo, FLivroAtualQtdCap));
  finally
    FCarregando := False;
  end;
  AtualizarGradeCapitulos;
  CarregarCapitulo(FLivroAtualID, FCapituloAtual, Max(1, AVersiculo));
end;

procedure TFormBibliaMens.AbrirMensagemNoLeitor(AIdMensagem, ANumParagrafo: Integer);
var
  I: Integer;
  CatItem: TItemCatMensagem;
begin
  GarantirInicializacaoBiblia;
  if (not FInicializado) or (AIdMensagem <= 0) then Exit;
  if (tabBarBibliaMens <> nil) and (tsMensagens <> nil) then
    tabBarBibliaMens.ActivateTab(tsMensagens.PageIndex);
  edtFiltroTituloMsg.Text := '';
  cboAnoMensagens.ItemIndex := 0;
  edtBuscaInternaMsg.Text := '';
  CarregarCatalogoMensagens;
  for I := 0 to lbCatMensagens.Items.Count - 1 do
  begin
    CatItem := TItemCatMensagem(lbCatMensagens.Items.Objects[I]);
    if (CatItem <> nil) and (CatItem.IDMensagem = AIdMensagem) then
    begin
      lbCatMensagens.ItemIndex := I;
      CarregarParagrafosMensagem(CatItem, Max(1, ANumParagrafo));
      Break;
    end;
  end;
end;

procedure TFormBibliaMens.AjustarCabecalhoVersiculos;
{ Titulo do capitulo a esquerda; Roteiro (rotulo, combo, limpar) a direita.
  Com a coluna estreita some o rotulo 'Roteiro:' e o combo encolhe. }
var
  W, FimTitulo, X: Integer;
begin
  if (pnlTopoVersiculos = nil) or (lblTituloVersiculos = nil) or (cboRoteiroCulto = nil) or
     (btnLimparRoteiro = nil) or (lblRoteiro = nil) then Exit;
  W := pnlTopoVersiculos.ClientWidth;
  lblTituloVersiculos.Visible := True;
  FimTitulo := lblTituloVersiculos.Left + lblTituloVersiculos.Width + 10;
  btnLimparRoteiro.Left := W - 10 - btnLimparRoteiro.Width;
  cboRoteiroCulto.Width := 196;
  cboRoteiroCulto.Left := btnLimparRoteiro.Left - 6 - cboRoteiroCulto.Width;
  lblRoteiro.Left := cboRoteiroCulto.Left - 6 - lblRoteiro.Width;
  lblRoteiro.Visible := lblRoteiro.Left >= FimTitulo;
  if lblRoteiro.Visible then Exit;
  X := Max(FimTitulo, btnLimparRoteiro.Left - 6 - 196);
  if btnLimparRoteiro.Left - 6 - X < 120 then
  begin
    { nem assim cabe: o titulo do capitulo ja aparece na grade e no Preview }
    lblTituloVersiculos.Visible := False;
    X := Max(lblTituloVersiculos.Left, btnLimparRoteiro.Left - 6 - 196);
  end;
  cboRoteiroCulto.Left := X;
  cboRoteiroCulto.Width := btnLimparRoteiro.Left - 6 - X;
end;

procedure TFormBibliaMens.AjustarBarraLeitorMensagem;
{ Da direita para a esquerda: + Estudo, Projetar, localizar, Ir p/ par.; o titulo
  fica com o que sobra. Com a coluna estreita some o rotulo 'Ir p/' e, se
  preciso, o titulo (o sermao ja aparece no catalogo e em cada paragrafo). }
var
  RX, Modo: Integer;
begin
  if pnlTopoLeitorMensagem = nil then Exit;
  for Modo := 0 to 2 do
  begin
    RX := pnlTopoLeitorMensagem.ClientWidth - 10;
    btnMsgAddEstudo.Left := RX - btnMsgAddEstudo.Width;
    RX := btnMsgAddEstudo.Left - 6;
    btnMsgProjetarPar.Left := RX - btnMsgProjetarPar.Width;
    RX := btnMsgProjetarPar.Left - 8;
    if Modo = 0 then
      edtBuscaInternaMsg.Width := 140
    else
      edtBuscaInternaMsg.Width := 110;
    edtBuscaInternaMsg.Left := RX - edtBuscaInternaMsg.Width;
    RX := edtBuscaInternaMsg.Left - 6;
    btnIrParaPar.Left := RX - btnIrParaPar.Width;
    RX := btnIrParaPar.Left - 4;
    edtIrParaPar.Left := RX - edtIrParaPar.Width;
    RX := edtIrParaPar.Left - 4;
    lblIrParaPar.Visible := Modo = 0;
    if lblIrParaPar.Visible then
    begin
      lblIrParaPar.Left := RX - lblIrParaPar.Width;
      RX := lblIrParaPar.Left;
    end;
    lblTituloMensagemAtiva.Visible := (Modo < 2) or (RX - 20 - lblTituloMensagemAtiva.Left >= 60);
    lblTituloMensagemAtiva.Width := Max(60, RX - 12 - lblTituloMensagemAtiva.Left);
    if RX - 12 - lblTituloMensagemAtiva.Left >= 140 then Break;
  end;
end;

procedure TFormBibliaMens.CriarListaVersiculos;
begin
  if (FLbVersiculos <> nil) or (grdVersiculos = nil) then Exit;
  FItensVersiculos := TList.Create;
  FLbVersiculos := TWebListBox.Create(Self);
  FLbVersiculos.Parent := grdVersiculos.Parent;
  FLbVersiculos.Align := alClient;
  FLbVersiculos.BorderStyle := bsNone;
  FLbVersiculos.Style := lbOwnerDrawVariable;
  FLbVersiculos.Color := clWhite;
  FLbVersiculos.ShowIndexPills := False;
  FLbVersiculos.EmptyTitle := 'Nenhum vers'#237'culo';
  FLbVersiculos.EmptySubtitle := 'Escolha um livro e um cap'#237'tulo.';
  FLbVersiculos.TabOrder := grdVersiculos.TabOrder;
  FLbVersiculos.OnMeasureItem := VersiculosMeasureItem;
  FLbVersiculos.OnDrawItem := VersiculosDrawItem;
  FLbVersiculos.OnClick := VersiculosClick;
  FLbVersiculos.OnDblClick := VersiculosDblClick;
  FLbVersiculos.OnKeyDown := VersiculosKeyDown;
  { a grade sai de cena; o dataset continua sendo o versiculo atual }
  grdVersiculos.DataSource := nil;
  grdVersiculos.Visible := False;
end;

procedure TFormBibliaMens.PreencherListaVersiculos;
var
  It: TItemBuscaBiblia;
begin
  if FLbVersiculos = nil then Exit;
  FLbVersiculos.Items.BeginUpdate;
  try
    FLbVersiculos.Items.Clear;
    LimparListaObjetos(FItensVersiculos);
    if qrVersiculos.Active then
    begin
      qrVersiculos.First;
      while not qrVersiculos.Eof do
      begin
        It := TItemBuscaBiblia.Create;
        It.IDVersiculo := qrVersiculos.FieldByName('ID_VERSICULO').AsInteger;
        It.IDLivro := qrVersiculos.FieldByName('ID_LIVRO').AsInteger;
        It.NomeLivro := qrVersiculos.FieldByName('NOME_LIVRO').AsString;
        It.Abreviacao := qrVersiculos.FieldByName('ABREVIACAO').AsString;
        It.Testamento := qrVersiculos.FieldByName('TESTAMENTO').AsString;
        It.Capitulo := qrVersiculos.FieldByName('CAPITULO').AsInteger;
        It.Versiculo := qrVersiculos.FieldByName('VERSICULO').AsInteger;
        It.Referencia := qrVersiculos.FieldByName('REFERENCIA').AsString;
        It.Texto := Trim(qrVersiculos.FieldByName('TEXTO').AsString);
        { na TList antes do AddObject: o WM_MEASUREITEM chega durante o AddObject }
        FItensVersiculos.Add(It);
        FLbVersiculos.Items.AddObject(IntToStr(It.Versiculo), It);
        qrVersiculos.Next;
      end;
      qrVersiculos.First;
    end;
  finally
    FLbVersiculos.Items.EndUpdate;
  end;
  RecalcularAlturasVersiculos;
end;

procedure TFormBibliaMens.SincronizarListaVersiculos;
var
  I, V: Integer;
begin
  if (FLbVersiculos = nil) or (not qrVersiculos.Active) or qrVersiculos.IsEmpty then Exit;
  V := qrVersiculos.FieldByName('VERSICULO').AsInteger;
  for I := 0 to FItensVersiculos.Count - 1 do
    if TItemBuscaBiblia(FItensVersiculos[I]).Versiculo = V then
    begin
      if FLbVersiculos.ItemIndex <> I then
        FLbVersiculos.ItemIndex := I;
      Exit;
    end;
end;

function TFormBibliaMens.MedirVersiculo(AIndex: Integer; out ATamFonte: Integer): Integer;
{ A lista guarda a altura de cada item num byte: acima de 255 px ela "da a volta"
  (352 vira 96). Versiculo longo em coluna estreita desce a fonte ate caber. }
var
  It: TItemBuscaBiblia;
  R: TRect;
  W, T: Integer;
  C: TCanvas;
begin
  Result := 44;
  ATamFonte := TAM_FONTE_VERSICULO;
  if (FLbVersiculos = nil) or (AIndex < 0) or (AIndex >= FItensVersiculos.Count) then Exit;
  It := TItemBuscaBiblia(FItensVersiculos[AIndex]);
  W := FLbVersiculos.ClientWidth - 56 - 20;
  if W < 120 then W := 120;
  C := FLbVersiculos.Canvas;
  C.Font.Name := ObterNomeFonte;
  C.Font.Style := [];
  for T := TAM_FONTE_VERSICULO downto 8 do
  begin
    ATamFonte := T;
    C.Font.Size := T;
    R := Classes.Rect(0, 0, W, 0);
    DrawText(C.Handle, PChar(It.Texto), Length(It.Texto), R,
      DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX or DT_EDITCONTROL);
    Result := Max(44, R.Bottom + 22);
    if Result <= 255 then Exit;
  end;
  ATamFonte := 8;
  Result := 255;
end;

function TFormBibliaMens.AlturaVersiculo(AIndex: Integer): Integer;
var
  T: Integer;
begin
  Result := MedirVersiculo(AIndex, T);
end;

procedure TFormBibliaMens.RecalcularAlturasVersiculos;
var
  I, H: Integer;
  Mudou: Boolean;
begin
  if (FLbVersiculos = nil) or (not FLbVersiculos.HandleAllocated) or (FLbVersiculos.Items.Count = 0) then Exit;
  Mudou := False;
  for I := 0 to FLbVersiculos.Items.Count - 1 do
  begin
    H := AlturaVersiculo(I);
    if SendMessage(FLbVersiculos.Handle, LB_GETITEMHEIGHT, I, 0) <> H then
    begin
      SendMessage(FLbVersiculos.Handle, LB_SETITEMHEIGHT, I, H);
      Mudou := True;
    end;
  end;
  if Mudou then
  begin
    FLbVersiculos.Invalidate;
    if FLbVersiculos.ItemIndex >= 0 then
      FLbVersiculos.ItemIndex := FLbVersiculos.ItemIndex;   { mantem o atual visivel }
  end;
end;

procedure TFormBibliaMens.VersiculosMeasureItem(Control: TWinControl; Index: Integer;
  var Height: Integer);
begin
  Height := AlturaVersiculo(Index);
end;

procedure TFormBibliaMens.VersiculosDrawItem(Control: TWinControl; Index: Integer; Rect: TRect;
  State: TOwnerDrawState);
var
  C: TCanvas;
  It: TItemBuscaBiblia;
  Sel, NoAr: Boolean;
  Fundo: TColor;
  PillR, TxtR, BarR: TRect;
  Num: string;
  TamFonte: Integer;
begin
  C := FLbVersiculos.Canvas;
  if (Index < 0) or (Index >= FItensVersiculos.Count) then
  begin
    C.Brush.Color := clWhite;
    C.FillRect(Rect);
    Exit;
  end;
  It := TItemBuscaBiblia(FItensVersiculos[Index]);
  Sel := odSelected in State;
  NoAr := FTelaoAtivo and (Pos('WMB', UpperCase(FProgTestamento)) = 0) and
    SameText(FProgNomeLivro, It.NomeLivro) and (FProgCapitulo = It.Capitulo) and
    (FProgVersiculo = It.Versiculo);
  if Sel then
    Fundo := RGB(239, 246, 255)
  else if NoAr then
    Fundo := RGB(254, 242, 242)
  else if FLbVersiculos.HotIndex = Index then
    Fundo := RGB(248, 250, 252)
  else
    Fundo := clWhite;
  C.Brush.Style := bsSolid;
  C.Brush.Color := Fundo;
  C.FillRect(Rect);

  { divisoria fina entre versiculos }
  C.Pen.Color := RGB(241, 245, 249);
  C.MoveTo(Rect.Left + 56, Rect.Bottom - 1);
  C.LineTo(Rect.Right, Rect.Bottom - 1);

  { barra a esquerda: azul = selecionado, vermelho = no ar }
  if Sel or NoAr then
  begin
    BarR := Classes.Rect(Rect.Left, Rect.Top, Rect.Left + 4, Rect.Bottom);
    if NoAr then
      C.Brush.Color := RGB(220, 38, 38)
    else
      C.Brush.Color := RGB(37, 99, 235);
    C.FillRect(BarR);
  end;

  { numero do versiculo }
  Num := IntToStr(It.Versiculo);
  PillR := Classes.Rect(Rect.Left + 14, Rect.Top + 10, Rect.Left + 46, Rect.Top + 32);
  if Sel then
    DrawSmoothRoundRect(C, PillR, 6, RGB(37, 99, 235), RGB(37, 99, 235), 1)
  else
    DrawSmoothRoundRect(C, PillR, 6, RGB(226, 232, 240), RGB(226, 232, 240), 1);
  C.Brush.Style := bsClear;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  if Sel then
    C.Font.Color := clWhite
  else
    C.Font.Color := RGB(51, 65, 85);
  DrawText(C.Handle, PChar(Num), Length(Num), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  if NoAr and (Rect.Bottom - Rect.Top >= 52) then
  begin
    C.Font.Size := 7;
    C.Font.Color := RGB(220, 38, 38);
    TxtR := Classes.Rect(Rect.Left + 8, PillR.Bottom + 3, Rect.Left + 52, PillR.Bottom + 16);
    DrawText(C.Handle, 'NO AR', 5, TxtR, DT_CENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  { texto completo, com quebra de linha }
  MedirVersiculo(Index, TamFonte);
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := TamFonte;
  C.Font.Style := [];
  C.Font.Color := RGB(15, 23, 42);
  TxtR := Classes.Rect(Rect.Left + 56, Rect.Top + 11, Rect.Right - 20, Rect.Bottom - 8);
  DrawText(C.Handle, PChar(It.Texto), Length(It.Texto), TxtR,
    DT_WORDBREAK or DT_NOPREFIX or DT_EDITCONTROL or DT_END_ELLIPSIS);

  { o VCL desenha o retangulo de foco por cima (XOR): desenhar de novo o apaga }
  if odFocused in State then
    C.DrawFocusRect(Rect);
end;

procedure TFormBibliaMens.VersiculosClick(Sender: TObject);
var
  I: Integer;
begin
  I := FLbVersiculos.ItemIndex;
  if (I < 0) or (I >= FItensVersiculos.Count) or (not qrVersiculos.Active) then Exit;
  if qrVersiculos.FieldByName('VERSICULO').AsInteger <> TItemBuscaBiblia(FItensVersiculos[I]).Versiculo then
    qrVersiculos.Locate('VERSICULO', TItemBuscaBiblia(FItensVersiculos[I]).Versiculo, []);
end;

procedure TFormBibliaMens.VersiculosDblClick(Sender: TObject);
begin
  ProjetarPreviewAtual(False);
end;

procedure TFormBibliaMens.VersiculosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ProjetarPreviewAtual(False);
  end;
end;

procedure TFormBibliaMens.CriarPainelFila;
begin
  if (FPnlFila <> nil) or (pnlStudioDeck = nil) then Exit;
  FPnlFila := TWebPanel.Create(Self);
  FPnlFila.Parent := pnlStudioDeck;
  FPnlFila.PanelRole := wprCard;
  FPnlFila.Color := clWhite;
  FPnlFila.SetBounds(8, 400, 340, 200);
  FLblFila := TWebLabel.Create(Self);
  FLblFila.Parent := FPnlFila;
  FLblFila.LabelStyle := wlsCustom;
  FLblFila.Font.Size := 9;
  FLblFila.Font.Style := [fsBold];
  FLblFila.Font.Color := RGB(15, 23, 42);
  FLblFila.Caption := 'FILA DO CULTO';
  FLblFila.SetBounds(12, 9, 200, 15);
  FBtnFilaAtualizar := TWebButton.Create(Self);
  FBtnFilaAtualizar.Parent := FPnlFila;
  FBtnFilaAtualizar.ButtonStyle := wbsSecondary;
  FBtnFilaAtualizar.Caption := 'Atualizar';
  FBtnFilaAtualizar.IconKind := wikRefresh;
  FBtnFilaAtualizar.Hint := 'Rel'#234' a Agenda do Culto (B'#237'blia, Mensagem e Estudos)';
  FBtnFilaAtualizar.ShowHint := True;
  FBtnFilaAtualizar.SetBounds(240, 5, 96, 26);
  FBtnFilaAtualizar.OnClick := btnFilaAtualizarClick;
  FLbFila := TWebListBox.Create(Self);
  FLbFila.Parent := FPnlFila;
  FLbFila.BorderStyle := bsNone;
  FLbFila.Style := lbOwnerDrawFixed;
  FLbFila.ItemHeight := MulDiv(42, Screen.PixelsPerInch, 96);
  FLbFila.Color := clWhite;
  FLbFila.ShowIndexPills := False;
  FLbFila.EmptyTitle := 'Fila vazia';
  FLbFila.EmptySubtitle := 'Use + Agenda aqui ou na Pesquisa (F3).';
  FLbFila.DoubleBuffered := True;
  FLbFila.OnDrawItem := FilaDrawItem;
  FLbFila.OnClick := FilaClick;
  FLbFila.OnDblClick := FilaDblClick;
  FLbFila.OnKeyDown := FilaKeyDown;
  FLbFila.SetBounds(6, 36, 328, 160);
end;

procedure TFormBibliaMens.RecarregarFilaCulto;
var
  Itens: TAgendaCultoArray;
  I, IdxAntes, IdEst: Integer;
  It: TItemFilaCulto;
  qr: TIB_Query;
  TipoMod, RefCh: string;
  TemEstudos: Boolean;
begin
  if (FLbFila = nil) or (FItensFila = nil) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  IdxAntes := FLbFila.ItemIndex;
  TemEstudos := TabelaExiste('ESTUDOS_ITENS');
  FLbFila.Items.BeginUpdate;
  try
    FLbFila.Items.Clear;
    LimparListaObjetos(FItensFila);
    AgendaListarItens(Itens);
    for I := 0 to High(Itens) do
    begin
      TipoMod := UpperCase(Trim(Itens[I].TipoModulo));
      RefCh := Trim(Itens[I].RefChave);
      if (TipoMod <> 'BIBLIA') and (TipoMod <> 'MENSAGEM') then Continue;
      It := TItemFilaCulto.Create;
      It.IdAgenda := Itens[I].IdAgenda;
      It.Titulo := Trim(Itens[I].Titulo);
      It.Subtitulo := Trim(Itens[I].Subtitulo);
      It.RefId := Itens[I].RefId;
      It.RefChave := RefCh;
      It.Concluido := Itens[I].Concluido;
      if TipoMod = 'BIBLIA' then
        It.Tipo := tfBiblia
      else if UpperCase(Copy(RefCh, 1, 7)) = 'ESTUDO:' then
        It.Tipo := tfEstudo
      else
        It.Tipo := tfMensagem;
      FItensFila.Add(It);
      FLbFila.Items.AddObject(It.Titulo, It);
      { Estudo: os itens dele entram logo abaixo }
      if (It.Tipo = tfEstudo) and TemEstudos then
      begin
        IdEst := It.RefId;
        if IdEst <= 0 then
          IdEst := StrToIntDef(Copy(RefCh, 8, 20), 0);
        qr := TIB_Query.Create(nil);
        try
          qr.IB_Connection := dmDados.cnMestre;
          qr.IB_Transaction := dmDados.IB_Transaction1;
          qr.SQL.Text := Format('SELECT TIPO_ITEM, REFERENCIA, SUBTITULO, CAPITULO, VERSICULO, ' +
            'NUM_PARAGRAFO, TEXTO FROM ESTUDOS_ITENS WHERE ID_ESTUDO = %d ORDER BY ORDEM', [IdEst]);
          qr.Open;
          while not qr.Eof do
          begin
            if Pos(UpperCase(Trim(qr.FieldByName('TIPO_ITEM').AsString)), 'BIBLIA|MENSAGEM') > 0 then
            begin
              It := TItemFilaCulto.Create;
              It.Tipo := tfEstudoItem;
              It.IdAgenda := Itens[I].IdAgenda;
              It.RefId := IdEst;
              It.Concluido := Itens[I].Concluido;
              It.EstTipoItem := UpperCase(Trim(qr.FieldByName('TIPO_ITEM').AsString));
              It.EstReferencia := qr.FieldByName('REFERENCIA').AsString;
              It.EstSubtitulo := qr.FieldByName('SUBTITULO').AsString;
              It.EstCapitulo := qr.FieldByName('CAPITULO').AsInteger;
              It.EstVersiculo := qr.FieldByName('VERSICULO').AsInteger;
              It.EstNumParagrafo := qr.FieldByName('NUM_PARAGRAFO').AsInteger;
              It.EstTexto := qr.FieldByName('TEXTO').AsString;
              It.Titulo := It.EstReferencia;
              It.Subtitulo := It.EstSubtitulo;
              FItensFila.Add(It);
              FLbFila.Items.AddObject(It.Titulo, It);
            end;
            qr.Next;
          end;
          qr.Close;
        finally
          qr.Free;
        end;
      end;
    end;
  finally
    FLbFila.Items.EndUpdate;
  end;
  if (IdxAntes >= 0) and (IdxAntes < FLbFila.Items.Count) then
    FLbFila.ItemIndex := IdxAntes;
  if FLbFila.Items.Count > 0 then
    FLblFila.Caption := Format('FILA DO CULTO  (%d)', [FLbFila.Items.Count])
  else
    FLblFila.Caption := 'FILA DO CULTO';
  FLbFila.Invalidate;
end;

procedure TFormBibliaMens.OnAgendaAlterada(Sender: TObject);
begin
  RecarregarFilaCulto;
end;

procedure TFormBibliaMens.btnFilaAtualizarClick(Sender: TObject);
begin
  RecarregarFilaCulto;
end;

procedure TFormBibliaMens.btnAbrirPesquisaClick(Sender: TObject);
var
  P: TFormPesquisaEscrituras;
begin
  P := AbrirPesquisaEscrituras;
  if P <> nil then
    P.FocarConsulta;
end;

procedure TFormBibliaMens.FilaDrawItem(Control: TWinControl; Index: Integer; Rect: TRect;
  State: TOwnerDrawState);
var
  C: TCanvas;
  It: TItemFilaCulto;
  CardR, BarR, TxtR: TRect;
  Sel: Boolean;
  Cor: TColor;
  Tit, Sub: string;
  Recuo: Integer;
begin
  C := FLbFila.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  if (Index < 0) or (Index >= FLbFila.Items.Count) then Exit;
  It := TItemFilaCulto(FLbFila.Items.Objects[Index]);
  if It = nil then Exit;
  Sel := odSelected in State;
  C.Font.Name := ObterNomeFonte;
  if It.Tipo = tfEstudo then
  begin
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(180, 83, 9);
    C.Brush.Style := bsClear;
    TxtR := Classes.Rect(Rect.Left + 8, Rect.Top + 4, Rect.Right - 8, Rect.Bottom - 4);
    Tit := 'ESTUDO:  ' + UpperCase(It.Titulo);
    DrawText(C.Handle, PChar(Tit), Length(Tit), TxtR,
      DT_LEFT or DT_BOTTOM or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    Exit;
  end;
  if It.Tipo = tfEstudoItem then
    Recuo := 14
  else
    Recuo := 0;
  CardR := Classes.Rect(Rect.Left + 2 + Recuo, Rect.Top + 2, Rect.Right - 2, Rect.Bottom - 2);
  if Sel then
    DrawSmoothRoundRect(C, CardR, 6, RGB(239, 246, 255), RGB(37, 99, 235), 2)
  else if FLbFila.HotIndex = Index then
    DrawSmoothRoundRect(C, CardR, 6, RGB(248, 250, 252), RGB(147, 197, 253), 1)
  else
    DrawSmoothRoundRect(C, CardR, 6, clWhite, RGB(226, 232, 240), 1);
  if (It.Tipo = tfBiblia) or ((It.Tipo = tfEstudoItem) and (It.EstTipoItem = 'BIBLIA')) then
    Cor := RGB(37, 99, 235)
  else
    Cor := RGB(217, 119, 6);
  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 5, CardR.Left + 6, CardR.Bottom - 5);
  C.Brush.Style := bsSolid;
  C.Brush.Color := Cor;
  C.FillRect(BarR);
  C.Brush.Style := bsClear;
  Tit := It.Titulo;
  Sub := It.Subtitulo;
  C.Font.Size := 9;
  if It.Concluido then
    C.Font.Style := [fsBold, fsStrikeOut]
  else
    C.Font.Style := [fsBold];
  if It.Concluido then
    C.Font.Color := RGB(148, 163, 184)
  else
    C.Font.Color := RGB(15, 23, 42);
  TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 3, CardR.Right - 8, CardR.Top + 19);
  DrawText(C.Handle, PChar(Tit), Length(Tit), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(100, 116, 139);
  TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 19, CardR.Right - 8, CardR.Bottom - 3);
  DrawText(C.Handle, PChar(Sub), Length(Sub), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TFormBibliaMens.AtivarItemFila(AIndex: Integer; AProjetar: Boolean);
var
  It: TItemFilaCulto;
  NumPar: Integer;
begin
  if (FLbFila = nil) or (AIndex < 0) or (AIndex >= FLbFila.Items.Count) then Exit;
  It := TItemFilaCulto(FLbFila.Items.Objects[AIndex]);
  if It = nil then Exit;
  case It.Tipo of
    tfEstudo:
      { cabecalho: vai para o primeiro item do estudo }
      if AIndex + 1 < FLbFila.Items.Count then
      begin
        FLbFila.ItemIndex := AIndex + 1;
        AtivarItemFila(AIndex + 1, AProjetar);
      end;
    tfBiblia:
      AbrirReferenciaBiblia(It.RefChave, AProjetar);
    tfMensagem:
      begin
        if Pos(':', It.RefChave) > 0 then
          NumPar := StrToIntDef(Copy(It.RefChave, Pos(':', It.RefChave) + 1, 10), 1)
        else
          NumPar := StrToIntDef(It.RefChave, 1);
        AbrirMensagemNoLeitor(It.RefId, NumPar);
        if AProjetar then
          ProjetarPreviewAtual(False);
      end;
    tfEstudoItem:
      begin
        if It.EstTipoItem = 'MENSAGEM' then
          DefinirItemPreview(It.EstReferencia, 'WMB ' + It.EstSubtitulo,
            It.EstSubtitulo, Max(1947, It.EstCapitulo), Max(1, It.EstNumParagrafo), It.EstTexto)
        else
          DefinirItemPreview(It.EstReferencia, 'NT', It.EstSubtitulo,
            Max(1, It.EstCapitulo), Max(1, It.EstVersiculo), It.EstTexto);
        if AProjetar or (chkSincronizarTelao.Checked and FTelaoAtivo) then
          ProjetarPreviewAtual(False);
      end;
  end;
  if FLbFila.CanFocus then
    FLbFila.SetFocus;
end;

procedure TFormBibliaMens.FilaClick(Sender: TObject);
begin
  AtivarItemFila(FLbFila.ItemIndex, False);
end;

procedure TFormBibliaMens.FilaDblClick(Sender: TObject);
begin
  AtivarItemFila(FLbFila.ItemIndex, True);
end;

procedure TFormBibliaMens.FilaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    AtivarItemFila(FLbFila.ItemIndex, True);
  end;
end;

procedure TFormBibliaMens.btnEscondeProjetorClick(Sender: TObject);
begin
  if pnlStudioDeck.Visible then
  begin
    pnlStudioDeck.Hide;
    btnEscondeProjetor.Caption := 'Mostrar monitores';
    btnEscondeProjetor.IconKind := wikEye;
  end
  else
  begin
    pnlStudioDeck.Show;
    btnEscondeProjetor.Caption := 'Ocultar monitores';
    btnEscondeProjetor.IconKind := wikEyeOff;
  end;
  { a coluna central muda de largura: linha das abas e alturas dos versiculos }
  AjustarLayoutStudio;
end;

initialization

finalization
end.
