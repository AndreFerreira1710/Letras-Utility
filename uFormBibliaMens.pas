unit uFormBibliaMens;



interface



uses

  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,

  StdCtrls, ExtCtrls, ComCtrls, Grids, ShellAPI, IB_Components, IB_Access, IB_Grid,

  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput, uWebTabBar, uWebToggle, uWebListBox, uProjectionManager;

const
  WM_WMB_IA_DONE = WM_APP + 240;

type

  { Estrutura em memoria para versiculos retornados na Busca na Biblia }

  TItemBuscaBiblia = class

  public

    IDVersiculo: Integer;

    IDLivro: Integer;

    NomeLivro: string;

    Abreviacao: string;

    Testamento: string;

    Capitulo: Integer;

    Versiculo: Integer;

    Referencia: string;

    Texto: string;

  end;



  { Estrutura em memoria para o Catalogo das 415 Mensagens de W. M. Branham }

  TItemCatMensagem = class

  public

    IDMensagem: Integer;

    Codigo: string;

    Titulo: string;

    LocalSermao: string;

    DataSermao: string;

    DataFormatada: string;

    Ano: Integer;

    Traducao: string;

    QtdParagrafos: Integer;

  end;



  { Estrutura em memoria para Paragrafos (Leitura da Mensagem ou Busca nas Mensagens) }

  TItemParagrafoMsg = class

  public

    IDParagrafo: Integer;

    IDMensagem: Integer;

    CodigoMensagem: string;

    TituloMensagem: string;

    DataFormatada: string;

    LocalSermao: string;

    Traducao: string;

    Ano: Integer;

    NumParagrafo: Integer;

    Texto: string;

  end;



  { Estrutura em memoria para Estudos }

  TItemEstudoCab = class

  public

    IDEstudo: Integer;

    Titulo: string;

    Descricao: string;

    QtdItens: Integer;

  end;



  { Estrutura em memoria para Itens de um Estudo }

  TItemEstudoDet = class

  public

    IDItem: Integer;

    IDEstudo: Integer;

    Ordem: Integer;

    TipoItem: string; { 'BIBLIA', 'MENSAGEM', 'COMENTARIO' }

    Referencia: string;

    Subtitulo: string;

    CodigoOrigem: string;

    NumParagrafo: Integer;

    IDLivro: Integer;

    Capitulo: Integer;

    Versiculo: Integer;

    Texto: string;

    Nota: string;

    Etiquetas: string;

  end;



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

    tsBuscaBiblia: TTabSheet;

    pnlBuscaBibliaTop: TWebPanel;

    lblTermoBuscaBib: TWebLabel;

    edtTermoBuscaBib: TWebEdit;

    btnExecBuscaBib: TWebButton;

    lblModoBuscaBib: TWebLabel;

    btnModoBibTodas: TWebButton;

    btnModoBibExata: TWebButton;

    btnModoBibQualquer: TWebButton;

    lblEscopoBuscaBib: TWebLabel;

    cboEscopoBuscaBib: TWebComboBox;

    btnBibBuscaProjetar: TWebButton;

    btnBibBuscaAbrirCap: TWebButton;

    btnBibBuscaAddEstudo: TWebButton;

    pnlBuscaBibliaStats: TWebPanel;

    lblStatsBuscaBib: TWebLabel;

    lbResultadosBuscaBiblia: TWebListBox;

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

    tsBuscaMensagens: TTabSheet;

    pnlBuscaMsgTop: TWebPanel;

    lblTermoBuscaMsg: TWebLabel;

    edtTermoBuscaMsg: TWebEdit;

    btnExecBuscaMsg: TWebButton;
    btnAbrirSelecaoPar: TWebButton;
    btnMsgAbrirSelecao: TWebButton;

    lblModoBuscaMsg: TWebLabel;

    btnModoMsgTodas: TWebButton;

    btnModoMsgExata: TWebButton;

    btnModoMsgQualquer: TWebButton;

    lblAnosBuscaMsg: TWebLabel;

    cboAnoIniBuscaMsg: TWebComboBox;

    lblAteAnoMsg: TWebLabel;

    cboAnoFimBuscaMsg: TWebComboBox;

    lblOrdemBuscaMsg: TWebLabel;

    cboOrdemBuscaMsg: TWebComboBox;

    btnBuscaMsgProjetar: TWebButton;

    btnBuscaMsgAbrir: TWebButton;

    btnBuscaMsgAddEstudo: TWebButton;

    pnlBuscaMsgStats: TWebPanel;

    lblStatsBuscaMsg: TWebLabel;

    lbResultadosBuscaMsg: TWebListBox;

    tsEstudo: TTabSheet;
    tsPesquisaIA: TTabSheet;
    pnlPesquisaIAWrap: TWebPanel;
    pnlPesquisaIATop: TWebPanel;
    lblPromptIA: TWebLabel;
    edtPromptIA: TWebEdit;
    btnExecutarPesquisaIA: TWebButton;
    btnLimparPromptIA: TWebButton;
    pnlResumoIACard: TWebPanel;
    lblTituloResumoIA: TWebLabel;
    lblTextoResumoIA: TWebLabel;
    pnlAcoesResultadoIA: TWebPanel;
    lblStatsResultadosIA: TWebLabel;
    btnAbrirSermaoFocadoIA: TWebButton;
    btnProjetarResultadoIA: TWebButton;
    lbResultadosIA: TWebListBox;

    pnlEstudoWrap: TWebPanel;

    pnlColListaEstudos: TWebPanel;

    pnlTopoListaEstudos: TWebPanel;

    lblListaEstudosHeader: TWebLabel;

    btnNovoEstudo: TWebButton;

    btnRenomearEstudo: TWebButton;

    btnExcluirEstudo: TWebButton;

    lbEstudos: TWebListBox;

    pnlColItensEstudo: TWebPanel;

    pnlTopoItensEstudo: TWebPanel;

    lblTituloEstudoAtivo: TWebLabel;

    btnEstudoAddComentario: TWebButton;

    btnEstudoEditarNota: TWebButton;

    btnEstudoSubirItem: TWebButton;

    btnEstudoDescerItem: TWebButton;

    btnEstudoRemoverItem: TWebButton;

    btnEstudoExportarRTF: TWebButton;

    btnEstudoProjetarItem: TWebButton;

    lbItensEstudo: TWebListBox;

    qrLivros: TIB_Query;

    dsLivros: TIB_DataSource;

    qrVersiculos: TIB_Query;

    dsVersiculos: TIB_DataSource;

    dlgSalvarEstudo: TSaveDialog;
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

    procedure btnModoBibClick(Sender: TObject);

    procedure btnExecBuscaBibClick(Sender: TObject);

    procedure edtTermoBuscaBibKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure cboEscopoBuscaBibChange(Sender: TObject);

    procedure lbResultadosBuscaBibliaDrawItem(Control: TWinControl;

      Index: Integer; Rect: TRect; State: TOwnerDrawState);

    procedure lbResultadosBuscaBibliaClick(Sender: TObject);

    procedure lbResultadosBuscaBibliaKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnBibBuscaProjetarClick(Sender: TObject);

    procedure btnBibBuscaAbrirCapClick(Sender: TObject);

    procedure btnBibBuscaAddEstudoClick(Sender: TObject);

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

    procedure lbParagrafosMensagemDrawItem(Control: TWinControl;

      Index: Integer; Rect: TRect; State: TOwnerDrawState);

    procedure lbParagrafosMensagemClick(Sender: TObject);

    procedure lbParagrafosMensagemKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnMsgProjetarParClick(Sender: TObject);

    procedure btnMsgAddEstudoClick(Sender: TObject);

    { Aba 4: Busca nas Mensagens }

    procedure btnModoMsgClick(Sender: TObject);

    procedure btnExecBuscaMsgClick(Sender: TObject);
        procedure edtPromptIAKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnExecutarPesquisaIAClick(Sender: TObject);
    procedure btnLimparPromptIAClick(Sender: TObject);
    procedure btnAbrirSermaoFocadoIAClick(Sender: TObject);
    procedure btnProjetarResultadoIAClick(Sender: TObject);
    procedure lbResultadosIAClick(Sender: TObject);
    procedure lbResultadosIADrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure lbResultadosIAKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lbResultadosIAMeasureItem(Control: TWinControl; Index: Integer; var Height: Integer);
    procedure btnAbrirSelecaoParClick(Sender: TObject);
    procedure btnMsgAbrirSelecaoClick(Sender: TObject);

    procedure edtTermoBuscaMsgKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure lbResultadosBuscaMsgDrawItem(Control: TWinControl;

      Index: Integer; Rect: TRect; State: TOwnerDrawState);

    procedure lbResultadosBuscaMsgClick(Sender: TObject);

    procedure lbResultadosBuscaMsgKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnBuscaMsgProjetarClick(Sender: TObject);

    procedure btnBuscaMsgAbrirClick(Sender: TObject);

    procedure btnBuscaMsgAddEstudoClick(Sender: TObject);

    { Aba 5: Estudo }

    procedure btnNovoEstudoClick(Sender: TObject);

    procedure btnRenomearEstudoClick(Sender: TObject);

    procedure btnExcluirEstudoClick(Sender: TObject);

    procedure lbEstudosDrawItem(Control: TWinControl; Index: Integer;

      Rect: TRect; State: TOwnerDrawState);

    procedure lbEstudosClick(Sender: TObject);

    procedure lbItensEstudoDrawItem(Control: TWinControl; Index: Integer;

      Rect: TRect; State: TOwnerDrawState);

    procedure lbItensEstudoClick(Sender: TObject);

    procedure lbItensEstudoKeyDown(Sender: TObject; var Key: Word;

      Shift: TShiftState);

    procedure btnEstudoAddComentarioClick(Sender: TObject);

    procedure btnEstudoEditarNotaClick(Sender: TObject);

    procedure btnEstudoSubirItemClick(Sender: TObject);

    procedure btnEstudoDescerItemClick(Sender: TObject);

    procedure btnEstudoRemoverItemClick(Sender: TObject);

    procedure btnEstudoExportarRTFClick(Sender: TObject);

    procedure btnEstudoProjetarItemClick(Sender: TObject);
    procedure btnEscondeProjetorClick(Sender: TObject);

  private

    FCarregando: Boolean;
    FUltimoResumoIA: string;
    FResultadosIA: TList;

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

    FModoBuscaBibIdx: Integer; { 0=Todas, 1=Exata, 2=Qualquer }

    FPalavrasBuscaBib: TStringList;

    FResultadosBuscaBib: TList;



    FCatMensagens: TList;

    FParagrafosMsgAtiva: TList;

    FMensagemAtiva: TItemCatMensagem;

    FPalavrasBuscaInternaMsg: TStringList;



    FModoBuscaMsgIdx: Integer; { 0=Todas, 1=Exata, 2=Qualquer }

    FPalavrasBuscaMsg: TStringList;

    FResultadosBuscaMsg: TList;



    FListaEstudos: TList;

    FItensEstudoAtivo: TList;

    FEstudoAtivoID: Integer;

    FEstudoAtivoTitulo: string;
    FTabWmbExiste: Integer;
    FTabEstudosExiste: Integer;
    FTimerFiltroLivro: TTimer;
    FTimerFiltroMsg: TTimer;
    FTimerFiltroIntMsg: TTimer;
    FBuscaIAEmAndamento: Boolean;
    FBuscaIAGeneration: Integer;

    procedure WMWmbIADone(var Msg: TMessage); message WM_WMB_IA_DONE;
    procedure TimerFiltroLivroTimer(Sender: TObject);
    procedure TimerFiltroMsgTimer(Sender: TObject);
    procedure TimerFiltroIntMsgTimer(Sender: TObject);
    function TabelaWmbMensagensExiste: Boolean;
    function TabelaEstudosExiste: Boolean;
    procedure ProcessarResultadoPesquisaIA(const AJsonStr, AErroMsg: string);
    procedure LimparListaObjetos(ALista: TList);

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

    function TentarInterpretarReferencia(const ATexto: string;

      out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;

    function RemoverAcentos(const S: string): string;

    procedure ExtrairPalavrasBusca(const ATermo: string; AList: TStringList);

    function TextoCasaComBusca(const ATextoSemAcento: string;

      APalavras: TStringList; AModo: Integer; const AFraseSemAcento: string): Boolean;

    procedure DesenharTextoComDestaque(ACanvas: TCanvas; const ARect: TRect;

      const ATexto: string; APalavrasDestaque: TStringList;

      ACorTexto: TColor; AFonteTam: Integer);

        procedure OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnProjectionEncerrada(Sender: TObject; ANovoDono: TProgramOwner);

    procedure AtualizarEstiloBotoesTestamento;

    procedure AtualizarEstiloBotoesModoBuscaBib;

    procedure AtualizarEstiloBotoesModoBuscaMsg;



    { Rotinas das novas abas }

    procedure InicializarCombosBuscaEMensagens;

    procedure CarregarCatalogoMensagens;

    procedure CarregarParagrafosMensagem(AMensagem: TItemCatMensagem; AParagrafoAlvo: Integer = 1);

    procedure CarregarListaEstudos;

    procedure CarregarItensEstudo(AIDEstudo: Integer);

    procedure AdicionarItemAoEstudoAtivo(const ATipo, ARef, ASubtitulo, ACodOrigem: string;

      ANumPar, AIDLivro, ACap, AVers: Integer; const ATexto: string; AExibirConfirmacao: Boolean = True);

    function CalcularAlturaItemIA(const ATexto: string): Integer;
    procedure RecalcularAlturasResultadosIA;
    procedure ProjetarBitmapTelaoSuave(ABitmap: TBitmap; AAtivarJanelaTelao: Boolean);
    procedure AjustarSwitcherStudio;

  public

    { Public declarations }

    procedure DefinirItemPreview(const ARef, ATest, ALivro: string;

      ACap, AVers: Integer; const ATexto: string; AMsgId: Integer = 0);

    procedure ProjetarPreviewAtual(AAtivarJanelaTelao: Boolean = False);

    procedure AbrirFormSelecaoParagrafos(const AMsgId: Integer;

      const ACodigo, ATitulo, AData, ALocal: string;

      const AParFoco: Integer; const AResumo: string = '');

    procedure AbrirEstudoPorID(AIdEstudo: Integer; AProjetar: Boolean = False);
    procedure AbrirReferenciaBiblia(const ARef: string; AProjetar: Boolean = False);
    procedure AbrirMensagemWmbPorID(AIdMsg: Integer; AParFoco: Integer = 1; AProjetar: Boolean = False);

  end;



var

  FormBibliaMens: TFormBibliaMens;



implementation



uses

  Math, SyncObjs, udmDados, uFormExibicao, uFormEditorBiblia, uWebDialog, uAtualizaRelease, uFormSelecaoParagrafosMsg,

  uFormAguarde, uImportadorMensagens, uVMixContracts, uGtTitler, uTextoUtils, uTransicao,
  uHistoricoCultoService, uFormAgendaCulto, uZipWriterNativo;

type
  TWmbIAResultPayload = class
  public
    JsonStr: string;
    ErroMsg: string;
  end;

  { Worker Python Persistente (P-02): elimina cold-start do interpretador/SQLite e arquivo .key em disco }
  TWmbDaemonClient = class
  private
    FLock: TCriticalSection;
    FProcHandle: THandle;
    FStdinWrite: THandle;
    FStdoutRead: THandle;
    FScriptPath: string;
    function ProcessoVivo: Boolean;
    procedure EncerrarInterno;
    function GarantirIniciado(const APyScript: string): Boolean;
    function JsonEscapeUtf8(const SAnsi: string): string;
    function LerLinhaStdout(ATimeoutMs: DWORD; out ALine: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Consultar(const APyScript, ATermo, AApiKey, AOutJsonPath: string;
      ATimeoutMs: DWORD): Boolean;
    procedure Finalizar;
  end;

var
  G_WmbDaemon: TWmbDaemonClient = nil;

function ObterWmbDaemon: TWmbDaemonClient;
begin
  if G_WmbDaemon = nil then
    G_WmbDaemon := TWmbDaemonClient.Create;
  Result := G_WmbDaemon;
end;

constructor TWmbDaemonClient.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FProcHandle := 0;
  FStdinWrite := 0;
  FStdoutRead := 0;
  FScriptPath := '';
end;

destructor TWmbDaemonClient.Destroy;
begin
  Finalizar;
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TWmbDaemonClient.ProcessoVivo: Boolean;
var
  ExitCode: DWORD;
begin
  Result := (FProcHandle <> 0) and GetExitCodeProcess(FProcHandle, ExitCode) and
            (ExitCode = STILL_ACTIVE);
end;

procedure TWmbDaemonClient.EncerrarInterno;
var
  QuitMsg: string;
  Written: DWORD;
begin
  if FStdinWrite <> 0 then
  begin
    QuitMsg := '{"cmd":"quit"}' + #10;
    WriteFile(FStdinWrite, QuitMsg[1], Length(QuitMsg), Written, nil);
    CloseHandle(FStdinWrite);
    FStdinWrite := 0;
  end;
  if FStdoutRead <> 0 then
  begin
    CloseHandle(FStdoutRead);
    FStdoutRead := 0;
  end;
  if FProcHandle <> 0 then
  begin
    if WaitForSingleObject(FProcHandle, 300) = WAIT_TIMEOUT then
      TerminateProcess(FProcHandle, 0);
    CloseHandle(FProcHandle);
    FProcHandle := 0;
  end;
end;

procedure TWmbDaemonClient.Finalizar;
begin
  if FLock = nil then Exit;
  FLock.Enter;
  try
    EncerrarInterno;
  finally
    FLock.Leave;
  end;
end;

function TWmbDaemonClient.JsonEscapeUtf8(const SAnsi: string): string;
var
  U: string;
  I: Integer;
  Ch: Char;
begin
  U := AnsiParaUTF8Puro(SAnsi);
  Result := '';
  for I := 1 to Length(U) do
  begin
    Ch := U[I];
    case Ch of
      '\': Result := Result + '\\';
      '"': Result := Result + '\"';
      #10: Result := Result + '\n';
      #13: Result := Result + '\r';
      #9:  Result := Result + '\t';
    else
      if Ord(Ch) >= 32 then
        Result := Result + Ch;
    end;
  end;
end;

function TWmbDaemonClient.GarantirIniciado(const APyScript: string): Boolean;
var
  SA: TSecurityAttributes;
  hInR, hInW, hOutR, hOutW, hNullErr: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Cmd: string;
begin
  if ProcessoVivo and SameText(FScriptPath, APyScript) then
  begin
    Result := True;
    Exit;
  end;

  EncerrarInterno;
  Result := False;
  if not FileExists(APyScript) then Exit;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;

  hInR := 0; hInW := 0; hOutR := 0; hOutW := 0;
  if not CreatePipe(hInR, hInW, @SA, 0) then Exit;
  if not CreatePipe(hOutR, hOutW, @SA, 0) then
  begin
    CloseHandle(hInR); CloseHandle(hInW);
    Exit;
  end;

  SetHandleInformation(hInW, HANDLE_FLAG_INHERIT, 0);
  SetHandleInformation(hOutR, HANDLE_FLAG_INHERIT, 0);
  hNullErr := CreateFile('NUL', GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_WRITE,
    @SA, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
  SI.wShowWindow := SW_HIDE;
  SI.hStdInput := hInR;
  SI.hStdOutput := hOutW;
  if hNullErr <> INVALID_HANDLE_VALUE then
    SI.hStdError := hNullErr
  else
    SI.hStdError := hOutW;

  Cmd := Format('python.exe -u "%s" --daemon', [APyScript]);
  FillChar(PI, SizeOf(PI), 0);
  if CreateProcess(nil, PChar(Cmd), nil, nil, True,
       CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil,
       PChar(ExtractFileDir(APyScript)), SI, PI) then
  begin
    CloseHandle(hInR);
    CloseHandle(hOutW);
    if hNullErr <> INVALID_HANDLE_VALUE then CloseHandle(hNullErr);
    CloseHandle(PI.hThread);
    FProcHandle := PI.hProcess;
    FStdinWrite := hInW;
    FStdoutRead := hOutR;
    FScriptPath := APyScript;
    Result := True;
  end
  else
  begin
    CloseHandle(hInR); CloseHandle(hInW);
    CloseHandle(hOutR); CloseHandle(hOutW);
    if hNullErr <> INVALID_HANDLE_VALUE then CloseHandle(hNullErr);
  end;
end;

function TWmbDaemonClient.LerLinhaStdout(ATimeoutMs: DWORD; out ALine: string): Boolean;
var
  StartTick: DWORD;
  Avail, BytesRead: DWORD;
  Ch: Char;
begin
  Result := False;
  ALine := '';
  StartTick := GetTickCount;
  while (GetTickCount - StartTick) < ATimeoutMs do
  begin
    if not ProcessoVivo then Exit;
    Avail := 0;
    if PeekNamedPipe(FStdoutRead, nil, 0, nil, @Avail, nil) and (Avail > 0) then
    begin
      while Avail > 0 do
      begin
        BytesRead := 0;
        if not ReadFile(FStdoutRead, Ch, 1, BytesRead, nil) or (BytesRead = 0) then
          Exit;
        if Ch = #10 then
        begin
          Result := True;
          Exit;
        end
        else if Ch <> #13 then
          ALine := ALine + Ch;
        if not PeekNamedPipe(FStdoutRead, nil, 0, nil, @Avail, nil) then
          Break;
      end;
    end
    else
      Sleep(12);
  end;
end;

function TWmbDaemonClient.Consultar(const APyScript, ATermo, AApiKey,
  AOutJsonPath: string; ATimeoutMs: DWORD): Boolean;
var
  ReqLine, RespLine: string;
  Written: DWORD;
begin
  Result := False;
  FLock.Enter;
  try
    if not GarantirIniciado(APyScript) then Exit;
    ReqLine := '{"q":"' + JsonEscapeUtf8(ATermo) +
               '","api_key":"' + JsonEscapeUtf8(AApiKey) +
               '","out":"' + JsonEscapeUtf8(AOutJsonPath) + '"}' + #10;
    Written := 0;
    if (not WriteFile(FStdinWrite, ReqLine[1], Length(ReqLine), Written, nil)) or
       (Written = 0) then
    begin
      EncerrarInterno;
      Exit;
    end;
    FlushFileBuffers(FStdinWrite);

    if LerLinhaStdout(ATimeoutMs, RespLine) and
       (Pos('"ok": true', LowerCase(RespLine)) > 0) and
       FileExists(AOutJsonPath) then
      Result := True
    else
      EncerrarInterno;
  finally
    FLock.Leave;
  end;
end;

type
  TBuscaWmbIAThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGeneration: Integer;
    FPyScript: string;
    FTermo: string;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGeneration: Integer;
      const APyScript, ATermo: string);
  end;

constructor TBuscaWmbIAThread.Create(AOwnerWnd: HWND; AGeneration: Integer;
  const APyScript, ATermo: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGeneration := AGeneration;
  FPyScript := APyScript;
  FTermo := ATermo;
  Resume;
end;

procedure TBuscaWmbIAThread.Execute;
var
  TmpDir, QueryFile, OutJson, CmdLine, ApiKeyMem: string;
  SLQuery, SLOut: TStringList;
  SI: TStartupInfo;
  PI: TProcessInformation;
  WaitRes, ElapsedMs: DWORD;
  Payload: TWmbIAResultPayload;
  ProcAlive, UsouDaemon: Boolean;
begin
  Payload := TWmbIAResultPayload.Create;
  SetLength(TmpDir, MAX_PATH + 1);
  SetLength(TmpDir, GetTempPath(MAX_PATH, PChar(TmpDir)));
  TmpDir := IncludeTrailingPathDelimiter(TmpDir);
  QueryFile := TmpDir + Format('ia_wmb_q_%d_%d.txt', [GetCurrentProcessId, GetTickCount]);
  OutJson := TmpDir + Format('ia_wmb_r_%d_%d.json', [GetCurrentProcessId, GetTickCount]);
  ApiKeyMem := Trim(udmDados.G_GeminiApiKey);

  try
    try
      { 1. Caminho rapido (P-02): Worker Python persistente sem cold-start e sem gravar .key em disco }
      UsouDaemon := (not Terminated) and IsWindow(FOwnerWnd) and
        ObterWmbDaemon.Consultar(FPyScript, FTermo, ApiKeyMem, OutJson, 35000);

      if UsouDaemon and FileExists(OutJson) then
      begin
        SLOut := TStringList.Create;
        try
          SLOut.LoadFromFile(OutJson);
          Payload.JsonStr := SLOut.Text;
        finally
          SLOut.Free;
        end;
      end
      else
      begin
        { 2. Fallback resiliente CLI caso o pipe tenha sido interrompido }
        SLQuery := TStringList.Create;
        try
          SLQuery.Text := FTermo;
          SLQuery.SaveToFile(QueryFile);
        finally
          SLQuery.Free;
        end;

        { gemini_wmb_search.py descriptografa DPAPI diretamente de LetrasConfig.ini via CryptUnprotectData }
        CmdLine := Format('python.exe "%s" -q "%s" -o "%s"', [FPyScript, QueryFile, OutJson]);
        FillChar(SI, SizeOf(SI), 0);
        SI.cb := SizeOf(SI);
        SI.dwFlags := STARTF_USESHOWWINDOW;
        SI.wShowWindow := SW_HIDE;

        if not CreateProcess(nil, PChar(CmdLine), nil, nil, False,
             CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil,
             PChar(ExtractFileDir(FPyScript)), SI, PI) then
        begin
          Payload.ErroMsg := 'N'#227'o foi poss'#237'vel executar o motor Python de pesquisa com IA.';
        end
        else
        begin
          try
            ElapsedMs := 0;
            ProcAlive := True;
            while ProcAlive do
            begin
              if Terminated or (not IsWindow(FOwnerWnd)) then
              begin
                TerminateProcess(PI.hProcess, 1);
                Payload.ErroMsg := 'Pesquisa cancelada.';
                Break;
              end;
              WaitRes := WaitForSingleObject(PI.hProcess, 80);
              if WaitRes <> WAIT_TIMEOUT then
                ProcAlive := False
              else
              begin
                Inc(ElapsedMs, 80);
                if ElapsedMs >= 45000 then
                begin
                  TerminateProcess(PI.hProcess, 1);
                  Payload.ErroMsg := 'Tempo limite excedido na consulta IA.';
                  Break;
                end;
              end;
            end;
          finally
            CloseHandle(PI.hProcess);
            CloseHandle(PI.hThread);
          end;

          if Payload.ErroMsg = '' then
          begin
            if FileExists(OutJson) then
            begin
              SLOut := TStringList.Create;
              try
                SLOut.LoadFromFile(OutJson);
                Payload.JsonStr := SLOut.Text;
              finally
                SLOut.Free;
              end;
            end
            else
              Payload.ErroMsg := 'Nenhum resultado retornado pela consulta com IA.';
          end;
        end;
      end;
    except
      on E: Exception do
        Payload.ErroMsg := 'Erro na consulta IA: ' + E.Message;
    end;
  finally
    if FileExists(QueryFile) then
      SysUtils.DeleteFile(QueryFile);
    if FileExists(OutJson) then
      SysUtils.DeleteFile(OutJson);
  end;

  if IsWindow(FOwnerWnd) then
  begin
    if not PostMessage(FOwnerWnd, WM_WMB_IA_DONE, WPARAM(FGeneration), LPARAM(Payload)) then
      Payload.Free;
  end
  else
    Payload.Free;
end;



{$R *.dfm}



procedure TFormBibliaMens.LimparListaObjetos(ALista: TList);

var

  I: Integer;

begin

  if ALista = nil then Exit;

  for I := 0 to ALista.Count - 1 do

    TObject(ALista[I]).Free;

  ALista.Clear;

end;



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

function TFormBibliaMens.TabelaEstudosExiste: Boolean;
begin
  if FTabEstudosExiste = 1 then
  begin
    Result := True;
    Exit;
  end;
  Result := TabelaExiste('ESTUDOS');
  if Result then
    FTabEstudosExiste := 1;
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



procedure TFormBibliaMens.ExtrairPalavrasBusca(const ATermo: string; AList: TStringList);

var

  S, Pal: string;

  I: Integer;

begin

  AList.Clear;

  S := Trim(ATermo);

  Pal := '';

  for I := 1 to Length(S) do

  begin

    if S[I] in [' ', ',', ';', '.', ':', '!', '?', '"', '''', '(', ')', '[', ']', '-'] then

    begin

      if Length(Pal) >= 2 then

        if AList.IndexOf(Pal) < 0 then

          AList.Add(Pal);

      Pal := '';

    end

    else

      Pal := Pal + S[I];

  end;

  if Length(Pal) >= 2 then

    if AList.IndexOf(Pal) < 0 then

      AList.Add(Pal);

end;



function TFormBibliaMens.TextoCasaComBusca(const ATextoSemAcento: string;

  APalavras: TStringList; AModo: Integer; const AFraseSemAcento: string): Boolean;

var

  I: Integer;

begin

  Result := False;

  if AModo = 1 then { Frase exata }

  begin

    Result := (AFraseSemAcento <> '') and (Pos(AFraseSemAcento, ATextoSemAcento) > 0);

    Exit;

  end;



  if APalavras.Count = 0 then

  begin

    Result := (AFraseSemAcento <> '') and (Pos(AFraseSemAcento, ATextoSemAcento) > 0);

    Exit;

  end;



  if AModo = 0 then { Todas as palavras }

  begin

    Result := True;

    for I := 0 to APalavras.Count - 1 do

      if Pos(UpperCase(RemoverAcentos(APalavras[I])), ATextoSemAcento) = 0 then

      begin

        Result := False;

        Exit;

      end;

  end

  else { Qualquer palavra }

  begin

    for I := 0 to APalavras.Count - 1 do

      if Pos(UpperCase(RemoverAcentos(APalavras[I])), ATextoSemAcento) > 0 then

      begin

        Result := True;

        Exit;

      end;

  end;

end;



procedure TFormBibliaMens.DesenharTextoComDestaque(ACanvas: TCanvas; const ARect: TRect;

  const ATexto: string; APalavrasDestaque: TStringList;

  ACorTexto: TColor; AFonteTam: Integer);

var

  PalavrasTexto: TStringList;

  I, J, CurX, CurY, LineH, W, SpaceW: Integer;

  Token, TokenNorm, PalNorm, S: string;

  Destacar: Boolean;

  HlRect: TRect;

begin

  ACanvas.Font.Name := ObterNomeFonte;

  ACanvas.Font.Size := AFonteTam;

  ACanvas.Font.Style := [];

  ACanvas.Font.Color := ACorTexto;



  if (APalavrasDestaque = nil) or (APalavrasDestaque.Count = 0) then

  begin

    ACanvas.Brush.Style := bsClear;

    S := ATexto;

    if Length(S) > 340 then

      S := Copy(S, 1, 337) + '...';

    DrawText(ACanvas.Handle, PChar(S), Length(S), PRect(@ARect)^,

      DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);

    Exit;

  end;



  { Tokeniza por espacos para desenhar palavra por palavra com marca-texto amarelo (#FEF08A) }

  PalavrasTexto := TStringList.Create;

  try

    S := StringReplace(ATexto, #13#10, ' ', [rfReplaceAll]);

    S := StringReplace(S, #10, ' ', [rfReplaceAll]);

    if Length(S) > 360 then

      S := Copy(S, 1, 357) + '...';



    Token := '';

    for I := 1 to Length(S) do

    begin

      if S[I] = ' ' then

      begin

        if Token <> '' then

        begin

          PalavrasTexto.Add(Token);

          Token := '';

        end;

      end

      else

        Token := Token + S[I];

    end;

    if Token <> '' then

      PalavrasTexto.Add(Token);



    CurX := ARect.Left;

    CurY := ARect.Top;

    LineH := ACanvas.TextHeight('Ag') + 2;

    SpaceW := ACanvas.TextWidth(' ');



    for I := 0 to PalavrasTexto.Count - 1 do

    begin

      Token := PalavrasTexto[I];

      TokenNorm := UpperCase(RemoverAcentos(Token));

      Destacar := False;

      for J := 0 to APalavrasDestaque.Count - 1 do

      begin

        PalNorm := UpperCase(RemoverAcentos(APalavrasDestaque[J]));

        if (PalNorm <> '') and (Pos(PalNorm, TokenNorm) > 0) then

        begin

          Destacar := True;

          Break;

        end;

      end;



      if Destacar then

        ACanvas.Font.Style := [fsBold]

      else

        ACanvas.Font.Style := [];



      W := ACanvas.TextWidth(Token);

      if (CurX + W > ARect.Right) and (CurX > ARect.Left) then

      begin

        CurX := ARect.Left;

        Inc(CurY, LineH);

        if CurY + LineH > ARect.Bottom + 2 then

          Break;

      end;



      if Destacar then

      begin

        HlRect := Rect(CurX - 2, CurY, CurX + W + 2, CurY + LineH - 1);

        ACanvas.Brush.Color := RGB(254, 240, 138); { #FEF08A Yellow Highlight }

        ACanvas.Brush.Style := bsSolid;

        ACanvas.FillRect(HlRect);

        ACanvas.Font.Color := RGB(133, 77, 14);

      end

      else

      begin

        ACanvas.Font.Color := ACorTexto;

      end;



      ACanvas.Brush.Style := bsClear;

      ACanvas.TextOut(CurX, CurY, Token);

      Inc(CurX, W + SpaceW);

    end;

  finally

    PalavrasTexto.Free;

  end;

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



  FModoBuscaBibIdx := 0;

  FPalavrasBuscaBib := TStringList.Create;

  FResultadosBuscaBib := TList.Create;



  FCatMensagens := TList.Create;

  FParagrafosMsgAtiva := TList.Create;

  FMensagemAtiva := nil;

  FPalavrasBuscaInternaMsg := TStringList.Create;



  FModoBuscaMsgIdx := 0;

  FPalavrasBuscaMsg := TStringList.Create;

  FResultadosBuscaMsg := TList.Create;



  FListaEstudos := TList.Create;

  FItensEstudoAtivo := TList.Create;
  FResultadosIA := TList.Create;

  FEstudoAtivoID := 0;
  FEstudoAtivoTitulo := '';
  FTabWmbExiste := -1;
  FTabEstudosExiste := -1;
  FBuscaIAEmAndamento := False;
  FBuscaIAGeneration := 0;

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



  lbResultadosBuscaBiblia.DoubleBuffered := True;

  lbCatMensagens.DoubleBuffered := True;

  lbParagrafosMensagem.DoubleBuffered := True;

  lbResultadosBuscaMsg.DoubleBuffered := True;

  lbEstudos.DoubleBuffered := True;

  lbItensEstudo.DoubleBuffered := True;
  lbResultadosIA.DoubleBuffered := True;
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
  AjustarSwitcherStudio;

end;



procedure TFormBibliaMens.FormDestroy(Sender: TObject);
begin
  FBuscaIAGeneration := -1;
  FBuscaIAEmAndamento := False;
  if FTimerFiltroLivro <> nil then FTimerFiltroLivro.Enabled := False;
  if FTimerFiltroMsg <> nil then FTimerFiltroMsg.Enabled := False;
  if FTimerFiltroIntMsg <> nil then FTimerFiltroIntMsg.Enabled := False;

  if ProjectionManagerAtivo and
     (ProjectionManager.EstaNoArComo(poBiblia, Self) or
      ProjectionManager.EstaNoArComo(poMensagem, Self)) then
    ProjectionManager.PararProgram(True)
  else if FormExibicao <> nil then
    FormExibicao.OnKeyDownExibicao := nil;



  LimparListaObjetos(FResultadosBuscaBib);

  FPalavrasBuscaBib.Free;



  LimparListaObjetos(FCatMensagens);

  LimparListaObjetos(FParagrafosMsgAtiva);

  FPalavrasBuscaInternaMsg.Free;



  LimparListaObjetos(FResultadosBuscaMsg);
  LimparListaObjetos(FResultadosIA);
  FResultadosIA.Free;

  FPalavrasBuscaMsg.Free;



  LimparListaObjetos(FListaEstudos);

  LimparListaObjetos(FItensEstudoAtivo);

end;



procedure TFormBibliaMens.InicializarCombosBuscaEMensagens;

var

  qrTmp: TIB_Query;

  Y: Integer;

begin

  { Escopo de Busca na Biblia }

  cboEscopoBuscaBib.Items.Clear;

  cboEscopoBuscaBib.Items.AddObject('Todos os Livros da B'#237'blia (66)', TObject(0));

  cboEscopoBuscaBib.Items.AddObject('Velho Testamento (39 Livros)', TObject(-1));

  cboEscopoBuscaBib.Items.AddObject('Novo Testamento (27 Livros)', TObject(-2));



  qrTmp := TIB_Query.Create(Self);

  try

    qrTmp.IB_Connection := dmDados.cnMestre;

    qrTmp.IB_Transaction := dmDados.IB_Transaction1;

    qrTmp.SQL.Text := 'SELECT ID_LIVRO, NOME, ABREVIACAO FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';

    qrTmp.Open;

    while not qrTmp.Eof do

    begin

      cboEscopoBuscaBib.Items.AddObject(

        Format('%s (%s)', [qrTmp.FieldByName('NOME').AsString, qrTmp.FieldByName('ABREVIACAO').AsString]),

        TObject(qrTmp.FieldByName('ID_LIVRO').AsInteger));

      qrTmp.Next;

    end;

    qrTmp.Close;

  finally

    qrTmp.Free;

  end;

  cboEscopoBuscaBib.ItemIndex := 0;



  { Combos de Anos das Mensagens (1947 a 1965) }

  cboAnoMensagens.Items.Clear;

  cboAnoMensagens.Items.AddObject('Todos (1947-1965)', TObject(0));



  cboAnoIniBuscaMsg.Items.Clear;

  cboAnoFimBuscaMsg.Items.Clear;

  for Y := 1947 to 1965 do

    cboAnoIniBuscaMsg.Items.AddObject(IntToStr(Y), TObject(Y));

  for Y := 1965 downto 1947 do

  begin

    cboAnoMensagens.Items.AddObject(IntToStr(Y), TObject(Y));

    cboAnoFimBuscaMsg.Items.AddObject(IntToStr(Y), TObject(Y));

  end;

  cboAnoMensagens.ItemIndex := 0;

  cboAnoIniBuscaMsg.ItemIndex := 0;

  cboAnoFimBuscaMsg.ItemIndex := 0;



  cboOrdemBuscaMsg.Items.Clear;

  cboOrdemBuscaMsg.Items.Add('Data Crescente');

  cboOrdemBuscaMsg.Items.Add('Data Decrescente');

  cboOrdemBuscaMsg.Items.Add('T'#237'tulo A-Z');

  cboOrdemBuscaMsg.ItemIndex := 0;



  AtualizarEstiloBotoesModoBuscaBib;

  AtualizarEstiloBotoesModoBuscaMsg;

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

  CarregarListaEstudos;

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

  ItemBib: TItemBuscaBiblia;

  ItemPar: TItemParagrafoMsg;

  ItemEst: TItemEstudoDet;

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

  else if pgcBibliaMens.ActivePage = tsBuscaBiblia then

  begin

    if (lbResultadosBuscaBiblia.ItemIndex >= 0) and

       (lbResultadosBuscaBiblia.ItemIndex < FResultadosBuscaBib.Count) then

    begin

      ItemBib := TItemBuscaBiblia(FResultadosBuscaBib[lbResultadosBuscaBiblia.ItemIndex]);

      DefinirItemPreview(ItemBib.Referencia, ItemBib.Testamento, ItemBib.NomeLivro,

        ItemBib.Capitulo, ItemBib.Versiculo, ItemBib.Texto);

    end;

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

  end

  else if pgcBibliaMens.ActivePage = tsBuscaMensagens then

  begin

    if (lbResultadosBuscaMsg.ItemIndex >= 0) and

       (lbResultadosBuscaMsg.ItemIndex < FResultadosBuscaMsg.Count) then

    begin

      ItemPar := TItemParagrafoMsg(FResultadosBuscaMsg[lbResultadosBuscaMsg.ItemIndex]);

      DefinirItemPreview(

        Format(#167'%d - %s (%d)', [ItemPar.NumParagrafo, ItemPar.TituloMensagem, ItemPar.Ano]),

        'WMB ' + ItemPar.Traducao,

        ItemPar.TituloMensagem,

        ItemPar.Ano,

        ItemPar.NumParagrafo,

        ItemPar.Texto);

    end;

  end

  else if pgcBibliaMens.ActivePage = tsPesquisaIA then
  begin
    RecalcularAlturasResultadosIA;
    if (lbResultadosIA.ItemIndex >= 0) and
       (lbResultadosIA.ItemIndex < FResultadosIA.Count) then
    begin
      ItemPar := TItemParagrafoMsg(FResultadosIA[lbResultadosIA.ItemIndex]);
      if ItemPar <> nil then
        DefinirItemPreview(
          Format(#167'%d - %s (%d)', [ItemPar.NumParagrafo, ItemPar.TituloMensagem, ItemPar.Ano]),
          'WMB ' + ItemPar.Traducao,
          ItemPar.TituloMensagem,
          ItemPar.NumParagrafo,
          ItemPar.NumParagrafo,
          ItemPar.Texto);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsEstudo then

  begin

    if (lbItensEstudo.ItemIndex >= 0) and

       (lbItensEstudo.ItemIndex < FItensEstudoAtivo.Count) then

    begin

      ItemEst := TItemEstudoDet(FItensEstudoAtivo[lbItensEstudo.ItemIndex]);

      if SameText(ItemEst.TipoItem, 'MENSAGEM') then

        DefinirItemPreview(ItemEst.Referencia, 'WMB ' + ItemEst.Subtitulo,

          ItemEst.Subtitulo, 1963, Max(1, ItemEst.NumParagrafo), ItemEst.Texto)

      else

        DefinirItemPreview(ItemEst.Referencia, 'NT', ItemEst.Referencia,

          Max(1, ItemEst.Capitulo), Max(1, ItemEst.Versiculo), ItemEst.Texto);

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



procedure TFormBibliaMens.AtualizarEstiloBotoesModoBuscaBib;

begin

  if FModoBuscaBibIdx = 0 then

    btnModoBibTodas.ButtonStyle := wbsPrimary

  else

    btnModoBibTodas.ButtonStyle := wbsSecondary;



  if FModoBuscaBibIdx = 1 then

    btnModoBibExata.ButtonStyle := wbsPrimary

  else

    btnModoBibExata.ButtonStyle := wbsSecondary;



  if FModoBuscaBibIdx = 2 then

    btnModoBibQualquer.ButtonStyle := wbsPrimary

  else

    btnModoBibQualquer.ButtonStyle := wbsSecondary;

end;



procedure TFormBibliaMens.AtualizarEstiloBotoesModoBuscaMsg;

begin

  if FModoBuscaMsgIdx = 0 then

    btnModoMsgTodas.ButtonStyle := wbsPrimary

  else

    btnModoMsgTodas.ButtonStyle := wbsSecondary;



  if FModoBuscaMsgIdx = 1 then

    btnModoMsgExata.ButtonStyle := wbsPrimary

  else

    btnModoMsgExata.ButtonStyle := wbsSecondary;



  if FModoBuscaMsgIdx = 2 then

    btnModoMsgQualquer.ButtonStyle := wbsPrimary

  else

    btnModoMsgQualquer.ButtonStyle := wbsSecondary;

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
var
  PadX, BtnW, BtnH, GapY, NextTop, NeededDeckH: Integer;
begin
  if pnlCenterSwitcher = nil then Exit;

  // Usa a geometria ja escalada pela VCL (DPI) dos botoes do DFM para evitar sobreposicao e corte.
  if btnProjetar <> nil then
  begin
    PadX := btnProjetar.Left;
    BtnW := btnProjetar.Width;
  end
  else
  begin
    PadX := MulDiv(12, Screen.PixelsPerInch, 96);
    BtnW := MulDiv(172, Screen.PixelsPerInch, 96);
  end;
  if PadX < 8 then PadX := 8;
  GapY := Max(4, MulDiv(5, Screen.PixelsPerInch, 96));

  if chkSincronizarTelao <> nil then
  begin
    chkSincronizarTelao.Left := PadX + 2;
    chkSincronizarTelao.Width := Max(80, BtnW - 4);
    NextTop := chkSincronizarTelao.Top + chkSincronizarTelao.Height + GapY;
  end
  else if btnFixarFila <> nil then
    NextTop := btnFixarFila.Top + btnFixarFila.Height + GapY
  else
    NextTop := MulDiv(180, Screen.PixelsPerInch, 96);

  if FBtnLowerThirdOvl3 <> nil then
  begin
    BtnH := MulDiv(28, Screen.PixelsPerInch, 96);
    if (btnFixarFila <> nil) and (btnFixarFila.Height > BtnH) then
      BtnH := btnFixarFila.Height;
    FBtnLowerThirdOvl3.SetBounds(PadX, NextTop, BtnW, BtnH);
    if btnFixarFila <> nil then
      FBtnLowerThirdOvl3.Font.Assign(btnFixarFila.Font);
    NextTop := FBtnLowerThirdOvl3.Top + FBtnLowerThirdOvl3.Height + GapY;
  end;

  if FBtnAddAgenda <> nil then
  begin
    BtnH := MulDiv(28, Screen.PixelsPerInch, 96);
    if (btnFixarFila <> nil) and (btnFixarFila.Height > BtnH) then
      BtnH := btnFixarFila.Height;
    FBtnAddAgenda.SetBounds(PadX, NextTop, BtnW, BtnH);
    if btnFixarFila <> nil then
      FBtnAddAgenda.Font.Assign(btnFixarFila.Font);
    NextTop := FBtnAddAgenda.Top + FBtnAddAgenda.Height + GapY;
  end;

  if FBtnSplitDual <> nil then
  begin
    BtnH := MulDiv(28, Screen.PixelsPerInch, 96);
    if (btnFixarFila <> nil) and (btnFixarFila.Height > BtnH) then
      BtnH := btnFixarFila.Height;
    FBtnSplitDual.SetBounds(PadX, NextTop, BtnW, BtnH);
    if btnFixarFila <> nil then
      FBtnSplitDual.Font.Assign(btnFixarFila.Font);
    NextTop := FBtnSplitDual.Top + FBtnSplitDual.Height + GapY;
  end;

  if lblAtalhosHint <> nil then
  begin
    lblAtalhosHint.Left := PadX;
    lblAtalhosHint.Width := BtnW;
    lblAtalhosHint.Top := NextTop;
    NextTop := lblAtalhosHint.Top + lblAtalhosHint.Height + Max(6, MulDiv(8, Screen.PixelsPerInch, 96));
  end
  else
    NextTop := NextTop + Max(6, MulDiv(8, Screen.PixelsPerInch, 96));

  pnlCenterSwitcher.Width := PadX * 2 + BtnW;

  NeededDeckH := NextTop + 12;
  if (pnlStudioDeck <> nil) and pnlStudioDeck.Visible and (pnlStudioDeck.Height <> NeededDeckH) then
    pnlStudioDeck.Height := NeededDeckH;
end;

procedure TFormBibliaMens.AjustarLayoutStudio;

var

  AvailW, SwitcherW, MonW, DeckH, BoxH, ColW, RightLimit, RX: Integer;

begin

  { 1. Ajuste responsivo do cabecalho superior (pnlTop) }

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

      if pnlTop.ClientWidth < 1180 then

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



    if edtBuscaRapida <> nil then

    begin

      if pnlTop.ClientWidth < 1180 then

      begin

        cboMonitores.Width := 118;

        edtBuscaRapida.Width := 130;

      end

      else

      begin

        cboMonitores.Width := 138;

        edtBuscaRapida.Width := 175;

      end;

      cboMonitores.Left := RightLimit - 8 - cboMonitores.Width;

      lblMonitor.Left := cboMonitores.Left - 6 - lblMonitor.Width;



      if btnBuscarRapido <> nil then

        btnBuscarRapido.Left := edtBuscaRapida.Left + edtBuscaRapida.Width + 6;

      if (btnLimparBusca <> nil) and (btnBuscarRapido <> nil) then

        btnLimparBusca.Left := btnBuscarRapido.Left + btnBuscarRapido.Width + 6;

    end;

  end;



  { 2. Ajuste dos monitores 16:9 do Studio Deck }

  if (pnlStudioDeck <> nil) and (pnlMonitorPreview <> nil) then

  begin

    AjustarSwitcherStudio;
    SwitcherW := pnlCenterSwitcher.Width;

    DeckH := pnlStudioDeck.ClientHeight - 12;

    if DeckH < 170 then DeckH := 170;



    AvailW := pnlStudioDeck.ClientWidth - 28 - SwitcherW - 16;

    MonW := AvailW div 2;

    if MonW < 260 then MonW := 260;



    pnlMonitorPreview.SetBounds(14, 6, MonW, DeckH);

    pnlCenterSwitcher.SetBounds(14 + MonW + 8, 6, SwitcherW, DeckH);

    pnlMonitorProgram.SetBounds(14 + MonW + 8 + SwitcherW + 8, 6, MonW, DeckH);



    BoxH := DeckH - 58;

    if BoxH < 86 then BoxH := 86;



    pnlHeaderPreview.SetBounds(10, 6, MonW - 20, 22);

    pnlBoxPreview.SetBounds(10, 30, MonW - 20, BoxH);

    pnlFooterPreview.SetBounds(10, 32 + BoxH, MonW - 20, 20);



    pnlHeaderProgram.SetBounds(10, 6, MonW - 20, 22);

    pnlBoxProgram.SetBounds(10, 30, MonW - 20, BoxH);

    pnlFooterProgram.SetBounds(10, 32 + BoxH, MonW - 20, 20);

  end;



  if dgCapitulos <> nil then

  begin

    ColW := (dgCapitulos.ClientWidth - 20) div 5;

    if ColW < 32 then ColW := 32;

    dgCapitulos.DefaultColWidth := ColW;

  end;



  { 3. Ancoragem responsiva dos botoes nas 4 novas abas }

  if pnlBuscaBibliaTop <> nil then

  begin

    RX := pnlBuscaBibliaTop.ClientWidth - 14;

    btnBibBuscaAddEstudo.Left := RX - btnBibBuscaAddEstudo.Width;

    RX := btnBibBuscaAddEstudo.Left - 6;

    btnBibBuscaAbrirCap.Left := RX - btnBibBuscaAbrirCap.Width;

    RX := btnBibBuscaAbrirCap.Left - 6;

    btnBibBuscaProjetar.Left := RX - btnBibBuscaProjetar.Width;

  end;



  if pnlTopoLeitorMensagem <> nil then

  begin

    RX := pnlTopoLeitorMensagem.ClientWidth - 10;

    btnMsgAddEstudo.Left := RX - btnMsgAddEstudo.Width;

    RX := btnMsgAddEstudo.Left - 6;

    btnMsgProjetarPar.Left := RX - btnMsgProjetarPar.Width;

    RX := btnMsgProjetarPar.Left - 8;

    edtBuscaInternaMsg.Left := RX - edtBuscaInternaMsg.Width;

    RX := edtBuscaInternaMsg.Left - 6;

    btnIrParaPar.Left := RX - btnIrParaPar.Width;

    RX := btnIrParaPar.Left - 4;

    edtIrParaPar.Left := RX - edtIrParaPar.Width;

    RX := edtIrParaPar.Left - 4;

    lblIrParaPar.Left := RX - lblIrParaPar.Width;

    lblTituloMensagemAtiva.Width := Max(120, lblIrParaPar.Left - 20);

  end;



  if pnlBuscaMsgTop <> nil then

  begin

    RX := pnlBuscaMsgTop.ClientWidth - 14;

    btnBuscaMsgAddEstudo.Left := RX - btnBuscaMsgAddEstudo.Width;

    RX := btnBuscaMsgAddEstudo.Left - 6;

    btnBuscaMsgAbrir.Left := RX - btnBuscaMsgAbrir.Width;

    RX := btnBuscaMsgAbrir.Left - 6;

    btnBuscaMsgProjetar.Left := RX - btnBuscaMsgProjetar.Width;

  end;



  if pnlTopoItensEstudo <> nil then

  begin

    RX := pnlTopoItensEstudo.ClientWidth - 10;

    btnEstudoProjetarItem.Left := RX - btnEstudoProjetarItem.Width;

    RX := btnEstudoProjetarItem.Left - 6;

    btnEstudoExportarRTF.Left := RX - btnEstudoExportarRTF.Width;

    RX := btnEstudoExportarRTF.Left - 6;

    btnEstudoRemoverItem.Left := RX - btnEstudoRemoverItem.Width;

    RX := btnEstudoRemoverItem.Left - 6;

    btnEstudoDescerItem.Left := RX - btnEstudoDescerItem.Width;

    RX := btnEstudoDescerItem.Left - 4;

    btnEstudoSubirItem.Left := RX - btnEstudoSubirItem.Width;

    RX := btnEstudoSubirItem.Left - 6;

    btnEstudoEditarNota.Left := RX - btnEstudoEditarNota.Width;

    RX := btnEstudoEditarNota.Left - 6;

    btnEstudoAddComentario.Left := RX - btnEstudoAddComentario.Width;

    lblTituloEstudoAtivo.Width := Max(110, btnEstudoAddComentario.Left - 20);

  end;



  lbResultadosBuscaBiblia.Invalidate;

  lbCatMensagens.Invalidate;

  lbParagrafosMensagem.Invalidate;

  lbResultadosBuscaMsg.Invalidate;

  lbEstudos.Invalidate;

  lbItensEstudo.Invalidate;

  { 4. Ajuste responsivo da aba Pesquisa IA }
  if (pnlPesquisaIATop <> nil) and (edtPromptIA <> nil) and (btnExecutarPesquisaIA <> nil) and (btnLimparPromptIA <> nil) then
  begin
    btnLimparPromptIA.Left := pnlPesquisaIATop.ClientWidth - 14 - btnLimparPromptIA.Width;
    btnExecutarPesquisaIA.Left := btnLimparPromptIA.Left - 8 - btnExecutarPesquisaIA.Width;
    edtPromptIA.Width := Max(200, btnExecutarPesquisaIA.Left - 10 - edtPromptIA.Left);
  end;

  if (pnlResumoIACard <> nil) and (lblTextoResumoIA <> nil) then
    lblTextoResumoIA.Width := Max(200, pnlResumoIACard.ClientWidth - 28);

  if (pnlAcoesResultadoIA <> nil) and (btnProjetarResultadoIA <> nil) and (btnAbrirSermaoFocadoIA <> nil) then
  begin
    btnProjetarResultadoIA.Left := pnlAcoesResultadoIA.ClientWidth - 14 - btnProjetarResultadoIA.Width;
    btnAbrirSermaoFocadoIA.Left := btnProjetarResultadoIA.Left - 8 - btnAbrirSermaoFocadoIA.Width;
  end;

  RecalcularAlturasResultadosIA;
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

    if grdVersiculos.CanFocus then

      grdVersiculos.SetFocus;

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



    if AVersiculoAlvo >= 999 then
      qrVersiculos.Last
    else if AVersiculoAlvo > 1 then
      qrVersiculos.Locate('VERSICULO', AVersiculoAlvo, []);



    lblTituloVersiculos.Caption := Format('%s - CAP'#205'TULO %d (%d vers'#237'culos)',

      [UpperCase(FLivroAtualNome), ACapitulo, qrVersiculos.RecordCount]);

  finally

    FCarregando := False;

  end;



  if qrVersiculos.Active and (not qrVersiculos.IsEmpty) then
  begin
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
      ((pgcBibliaMens.ActivePage = tsMensagens) or
       (pgcBibliaMens.ActivePage = tsBuscaMensagens) or
       (pgcBibliaMens.ActivePage = tsEstudo))) then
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
  else if pgcBibliaMens.ActivePage = tsBuscaBiblia then
  begin
    if lbResultadosBuscaBiblia.ItemIndex > 0 then
    begin
      lbResultadosBuscaBiblia.ItemIndex := lbResultadosBuscaBiblia.ItemIndex - 1;
      lbResultadosBuscaBibliaClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsMensagens then
  begin
    if lbParagrafosMensagem.ItemIndex > 0 then
    begin
      lbParagrafosMensagem.ItemIndex := lbParagrafosMensagem.ItemIndex - 1;
      lbParagrafosMensagemClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsBuscaMensagens then
  begin
    if lbResultadosBuscaMsg.ItemIndex > 0 then
    begin
      lbResultadosBuscaMsg.ItemIndex := lbResultadosBuscaMsg.ItemIndex - 1;
      lbResultadosBuscaMsgClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsPesquisaIA then
  begin
    if lbResultadosIA.ItemIndex > 0 then
    begin
      lbResultadosIA.ItemIndex := lbResultadosIA.ItemIndex - 1;
      lbResultadosIAClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsEstudo then
  begin
    if lbItensEstudo.ItemIndex > 0 then
    begin
      lbItensEstudo.ItemIndex := lbItensEstudo.ItemIndex - 1;
      lbItensEstudoClick(Self);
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
  else if pgcBibliaMens.ActivePage = tsBuscaBiblia then
  begin
    if lbResultadosBuscaBiblia.ItemIndex < lbResultadosBuscaBiblia.Items.Count - 1 then
    begin
      lbResultadosBuscaBiblia.ItemIndex := lbResultadosBuscaBiblia.ItemIndex + 1;
      lbResultadosBuscaBibliaClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsMensagens then
  begin
    if lbParagrafosMensagem.ItemIndex < lbParagrafosMensagem.Items.Count - 1 then
    begin
      lbParagrafosMensagem.ItemIndex := lbParagrafosMensagem.ItemIndex + 1;
      lbParagrafosMensagemClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsBuscaMensagens then
  begin
    if lbResultadosBuscaMsg.ItemIndex < lbResultadosBuscaMsg.Items.Count - 1 then
    begin
      lbResultadosBuscaMsg.ItemIndex := lbResultadosBuscaMsg.ItemIndex + 1;
      lbResultadosBuscaMsgClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsPesquisaIA then
  begin
    if lbResultadosIA.ItemIndex < lbResultadosIA.Items.Count - 1 then
    begin
      lbResultadosIA.ItemIndex := lbResultadosIA.ItemIndex + 1;
      lbResultadosIAClick(Self);
      if FTelaoAtivo and (not chkSincronizarTelao.Checked) then ProjetarPreviewAtual(False);
    end;
  end
  else if pgcBibliaMens.ActivePage = tsEstudo then
  begin
    if lbItensEstudo.ItemIndex < lbItensEstudo.Items.Count - 1 then
    begin
      lbItensEstudo.ItemIndex := lbItensEstudo.ItemIndex + 1;
      lbItensEstudoClick(Self);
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



function TFormBibliaMens.TentarInterpretarReferencia(const ATexto: string;

  out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;

var

  S, ParteLivro, ParteNum, Num1, Num2, NomeCand, AbrevCand: string;

  I, PosNum, PDiv: Integer;

  qrTmp: TIB_Query;

begin

  Result := False;

  ALivroID := 0;

  ACapitulo := 1;

  AVersiculo := 1;



  S := Trim(ATexto);

  if S = '' then Exit;



  PosNum := 0;

  for I := 2 to Length(S) do

  begin

    if (S[I] in ['0'..'9']) and (S[I - 1] = ' ') then

    begin

      PosNum := I;

      Break;

    end;

  end;



  if PosNum <= 0 then Exit;



  ParteLivro := UpperCase(RemoverAcentos(Trim(Copy(S, 1, PosNum - 1))));

  ParteNum := Trim(Copy(S, PosNum, Length(S)));



  ParteNum := StringReplace(ParteNum, ',', ':', [rfReplaceAll]);

  ParteNum := StringReplace(ParteNum, '.', ':', [rfReplaceAll]);

  ParteNum := StringReplace(ParteNum, ' ', ':', [rfReplaceAll]);



  PDiv := Pos(':', ParteNum);

  if PDiv > 0 then

  begin

    Num1 := Trim(Copy(ParteNum, 1, PDiv - 1));

    Num2 := Trim(Copy(ParteNum, PDiv + 1, Length(ParteNum)));

    if Pos('-', Num2) > 0 then

      Num2 := Trim(Copy(Num2, 1, Pos('-', Num2) - 1));

    ACapitulo := StrToIntDef(Num1, -1);

    AVersiculo := StrToIntDef(Num2, 1);

  end

  else

  begin

    ACapitulo := StrToIntDef(ParteNum, -1);

    AVersiculo := 1;

  end;



  if ACapitulo <= 0 then Exit;



  qrTmp := TIB_Query.Create(Self);

  try

    qrTmp.IB_Connection := dmDados.cnMestre;

    qrTmp.IB_Transaction := dmDados.IB_Transaction1;

    qrTmp.SQL.Text := 'SELECT ID_LIVRO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';

    qrTmp.Open;

    while not qrTmp.Eof do

    begin

      NomeCand := UpperCase(RemoverAcentos(qrTmp.FieldByName('NOME').AsString));

      AbrevCand := UpperCase(RemoverAcentos(qrTmp.FieldByName('ABREVIACAO').AsString));

      if (ParteLivro = AbrevCand) or (ParteLivro = NomeCand) or

         (Pos(ParteLivro, NomeCand) = 1) then

      begin

        ALivroID := qrTmp.FieldByName('ID_LIVRO').AsInteger;

        if ACapitulo > qrTmp.FieldByName('QTD_CAPITULOS').AsInteger then

          ACapitulo := qrTmp.FieldByName('QTD_CAPITULOS').AsInteger;

        Result := True;

        Exit;

      end;

      qrTmp.Next;

    end;

  finally

    qrTmp.Free;

  end;

end;



procedure TFormBibliaMens.ExecutarBuscaRapida(AProjetarImediato: Boolean);

var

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



  { Se nao for referencia, abre direto na aba Busca na Biblia! }

  tabBarBibliaMens.ActivateTab(1);

  edtTermoBuscaBib.Text := Termo;

  btnExecBuscaBibClick(Self);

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

begin

  { Adiciona o item selecionado ao Estudo ativo E ao Roteiro rapido }

  if Pos('WMB', UpperCase(FPreviewTestamento)) = 1 then

  begin

    AdicionarItemAoEstudoAtivo('MENSAGEM', FPreviewRef, FPreviewNomeLivro,

      '', FPreviewVersiculo, 0, FPreviewCapitulo, FPreviewVersiculo, FPreviewTexto, True);

  end

  else

  begin

    if cboRoteiroCulto.Items.IndexOf(FPreviewRef) < 0 then

      cboRoteiroCulto.Items.Add(FPreviewRef);

    cboRoteiroCulto.ItemIndex := cboRoteiroCulto.Items.IndexOf(FPreviewRef);



    AdicionarItemAoEstudoAtivo('BIBLIA', FPreviewRef,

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



procedure TFormBibliaMens.btnModoBibClick(Sender: TObject);

begin

  if Sender = btnModoBibTodas then

    FModoBuscaBibIdx := 0

  else if Sender = btnModoBibExata then

    FModoBuscaBibIdx := 1

  else

    FModoBuscaBibIdx := 2;



  AtualizarEstiloBotoesModoBuscaBib;

  if Trim(edtTermoBuscaBib.Text) <> '' then

    btnExecBuscaBibClick(Self);

end;



procedure TFormBibliaMens.cboEscopoBuscaBibChange(Sender: TObject);

begin

  if Trim(edtTermoBuscaBib.Text) <> '' then

    btnExecBuscaBibClick(Self);

end;



procedure TFormBibliaMens.edtTermoBuscaBibKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnExecBuscaBibClick(Self);

  end;

end;



procedure TFormBibliaMens.btnExecBuscaBibClick(Sender: TObject);

var

  Termo, FraseNorm, TxtNorm, SQLStr, ResumoPalavras: string;

  EscopoVal, I, J, PosOcorr: Integer;

  Contagens: array of Integer;

  qrBusca: TIB_Query;

  Item: TItemBuscaBiblia;

  PalNorm: string;

begin

  Termo := Trim(edtTermoBuscaBib.Text);

  if Termo = '' then

  begin

    WebAlerta('Digite uma ou mais palavras para pesquisar na B'#237'blia.', 'Busca na B'#237'blia');

    edtTermoBuscaBib.SetFocus;

    Exit;

  end;



  ExtrairPalavrasBusca(Termo, FPalavrasBuscaBib);

  FraseNorm := UpperCase(RemoverAcentos(Termo));



  SetLength(Contagens, FPalavrasBuscaBib.Count);

  for I := 0 to High(Contagens) do

    Contagens[I] := 0;



  EscopoVal := 0;

  if cboEscopoBuscaBib.ItemIndex >= 0 then

    EscopoVal := Integer(cboEscopoBuscaBib.Items.Objects[cboEscopoBuscaBib.ItemIndex]);



  SQLStr :=

    'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, ' +

    'CAPITULO, VERSICULO, REFERENCIA, TEXTO FROM BIBLIA_VERSICULOS';

  if EscopoVal = -1 then

    SQLStr := SQLStr + ' WHERE TESTAMENTO = ''AT'''

  else if EscopoVal = -2 then

    SQLStr := SQLStr + ' WHERE TESTAMENTO = ''NT'''

  else if EscopoVal > 0 then

    SQLStr := SQLStr + Format(' WHERE ID_LIVRO = %d', [EscopoVal]);

  SQLStr := SQLStr + ' ORDER BY ID_VERSICULO';



  Screen.Cursor := crHourGlass;

  lbResultadosBuscaBiblia.Items.BeginUpdate;

  try

    lbResultadosBuscaBiblia.Items.Clear;

    LimparListaObjetos(FResultadosBuscaBib);



    qrBusca := TIB_Query.Create(Self);

    try

      qrBusca.IB_Connection := dmDados.cnMestre;

      qrBusca.IB_Transaction := dmDados.IB_Transaction1;

      qrBusca.SQL.Text := SQLStr;

      qrBusca.Open;

      while not qrBusca.Eof do

      begin

        TxtNorm := UpperCase(RemoverAcentos(qrBusca.FieldByName('TEXTO').AsString));

        if TextoCasaComBusca(TxtNorm, FPalavrasBuscaBib, FModoBuscaBibIdx, FraseNorm) then

        begin

          Item := TItemBuscaBiblia.Create;

          Item.IDVersiculo := qrBusca.FieldByName('ID_VERSICULO').AsInteger;

          Item.IDLivro := qrBusca.FieldByName('ID_LIVRO').AsInteger;

          Item.NomeLivro := qrBusca.FieldByName('NOME_LIVRO').AsString;

          Item.Abreviacao := qrBusca.FieldByName('ABREVIACAO').AsString;

          Item.Testamento := qrBusca.FieldByName('TESTAMENTO').AsString;

          Item.Capitulo := qrBusca.FieldByName('CAPITULO').AsInteger;

          Item.Versiculo := qrBusca.FieldByName('VERSICULO').AsInteger;

          Item.Referencia := qrBusca.FieldByName('REFERENCIA').AsString;

          Item.Texto := qrBusca.FieldByName('TEXTO').AsString;

          FResultadosBuscaBib.Add(Item);



          { Contabiliza ocorrencias de cada palavra }

          for J := 0 to FPalavrasBuscaBib.Count - 1 do

          begin

            PalNorm := UpperCase(RemoverAcentos(FPalavrasBuscaBib[J]));

            PosOcorr := Pos(PalNorm, TxtNorm);

            if PosOcorr > 0 then

              Inc(Contagens[J]);

          end;



          if FResultadosBuscaBib.Count <= 600 then

            lbResultadosBuscaBiblia.Items.AddObject(Item.Referencia, Item);

        end;

        qrBusca.Next;

      end;

      qrBusca.Close;

    finally

      qrBusca.Free;

    end;

  finally

    lbResultadosBuscaBiblia.Items.EndUpdate;

    Screen.Cursor := crDefault;

  end;



  ResumoPalavras := '';

  for I := 0 to FPalavrasBuscaBib.Count - 1 do

  begin

    if ResumoPalavras <> '' then

      ResumoPalavras := ResumoPalavras + '  ' + #149 + '  ';

    ResumoPalavras := ResumoPalavras + Format('%s (%dx)', [FPalavrasBuscaBib[I], Contagens[I]]);

  end;



  if FResultadosBuscaBib.Count = 0 then

    lblStatsBuscaBib.Caption := Format('Nenhum vers'#237'culo encontrado para "%s".', [Termo])

  else

  begin

    lblStatsBuscaBib.Caption := Format('Resultados: %d vers'#237'culo(s) encontrado(s)   |   Ocorr'#234'ncias: %s',

      [FResultadosBuscaBib.Count, ResumoPalavras]);

    lbResultadosBuscaBiblia.ItemIndex := 0;

    lbResultadosBuscaBibliaClick(Self);

  end;

end;



procedure TFormBibliaMens.lbResultadosBuscaBibliaDrawItem(Control: TWinControl;

  Index: Integer; Rect: TRect; State: TOwnerDrawState);

var

  C: TCanvas;

  Item: TItemBuscaBiblia;

  CardR, BarR, TxtR: TRect;

  Sel: Boolean;

  TestDesc: string;

begin

  C := lbResultadosBuscaBiblia.Canvas;

  C.Brush.Color := RGB(241, 245, 249);

  C.Brush.Style := bsSolid;

  C.FillRect(Rect);



  if (Index < 0) or (Index >= lbResultadosBuscaBiblia.Items.Count) then Exit;

  Item := TItemBuscaBiblia(lbResultadosBuscaBiblia.Items.Objects[Index]);

  if Item = nil then Exit;



  Sel := odSelected in State;

  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 3, Rect.Right - 10, Rect.Bottom - 3);



  if Sel then

    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)

  else if lbResultadosBuscaBiblia.HotIndex = Index then

    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)

  else

    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);



  { Barra vertical azul Tabernaculo da Fe }

  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 4, CardR.Left + 7, CardR.Bottom - 4);

  if Sel then

    C.Brush.Color := RGB(245, 158, 11)

  else

    C.Brush.Color := RGB(33, 61, 138);

  C.FillRect(BarR);



  C.Font.Name := ObterNomeFonte;

  C.Font.Size := 10;

  C.Font.Style := [fsBold];

  C.Font.Color := RGB(33, 61, 138);

  C.Brush.Style := bsClear;

  C.TextOut(CardR.Left + 16, CardR.Top + 6, UpperCase(Item.Referencia));



  if Item.Testamento = 'NT' then

    TestDesc := #149 + ' Novo Testamento'

  else

    TestDesc := #149 + ' Antigo Testamento';

  C.Font.Size := 8;

  C.Font.Style := [];

  C.Font.Color := RGB(100, 116, 139);

  C.TextOut(CardR.Left + 24 + C.TextWidth(UpperCase(Item.Referencia)), CardR.Top + 8, TestDesc);



  TxtR := Classes.Rect(CardR.Left + 16, CardR.Top + 25, CardR.Right - 14, CardR.Bottom - 4);

  DesenharTextoComDestaque(C, TxtR, Item.Texto, FPalavrasBuscaBib, RGB(30, 41, 59), 9);

end;



procedure TFormBibliaMens.lbResultadosBuscaBibliaClick(Sender: TObject);

var

  Item: TItemBuscaBiblia;

begin

  if (lbResultadosBuscaBiblia.ItemIndex < 0) or

     (lbResultadosBuscaBiblia.ItemIndex >= lbResultadosBuscaBiblia.Items.Count) then Exit;



  Item := TItemBuscaBiblia(lbResultadosBuscaBiblia.Items.Objects[lbResultadosBuscaBiblia.ItemIndex]);

  if Item = nil then Exit;



  DefinirItemPreview(Item.Referencia, Item.Testamento, Item.NomeLivro,

    Item.Capitulo, Item.Versiculo, Item.Texto);

  if chkSincronizarTelao.Checked and FTelaoAtivo then

    ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.lbResultadosBuscaBibliaKeyDown(Sender: TObject;

  var Key: Word; Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnBibBuscaProjetarClick(Self);

  end;

end;



procedure TFormBibliaMens.btnBibBuscaProjetarClick(Sender: TObject);

begin

  lbResultadosBuscaBibliaClick(Self);

  ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.btnBibBuscaAbrirCapClick(Sender: TObject);

var

  Item: TItemBuscaBiblia;

begin

  if (lbResultadosBuscaBiblia.ItemIndex < 0) or

     (lbResultadosBuscaBiblia.ItemIndex >= lbResultadosBuscaBiblia.Items.Count) then Exit;



  Item := TItemBuscaBiblia(lbResultadosBuscaBiblia.Items.Objects[lbResultadosBuscaBiblia.ItemIndex]);

  if Item = nil then Exit;



  tabBarBibliaMens.ActivateTab(0);

  FFiltroTestamento := '';

  edtFiltroLivro.Text := '';

  AtualizarEstiloBotoesTestamento;



  FCarregando := True;

  try

    qrLivros.Close;

    qrLivros.SQL.Text := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';

    qrLivros.Open;

    qrLivros.Locate('ID_LIVRO', Item.IDLivro, []);



    FLivroAtualID := Item.IDLivro;

    FLivroAtualNome := Item.NomeLivro;

    FLivroAtualAbrev := Item.Abreviacao;

    FLivroAtualTest := Item.Testamento;

    FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;

    FCapituloAtual := Item.Capitulo;

  finally

    FCarregando := False;

  end;



  AtualizarGradeCapitulos;

  CarregarCapitulo(FLivroAtualID, FCapituloAtual, Item.Versiculo);

end;



procedure TFormBibliaMens.btnBibBuscaAddEstudoClick(Sender: TObject);

var

  Item: TItemBuscaBiblia;

begin

  if (lbResultadosBuscaBiblia.ItemIndex < 0) or

     (lbResultadosBuscaBiblia.ItemIndex >= lbResultadosBuscaBiblia.Items.Count) then Exit;



  Item := TItemBuscaBiblia(lbResultadosBuscaBiblia.Items.Objects[lbResultadosBuscaBiblia.ItemIndex]);

  if Item = nil then Exit;



  AdicionarItemAoEstudoAtivo('BIBLIA', Item.Referencia,

    Item.NomeLivro + ' (ARC)', '', 0, Item.IDLivro, Item.Capitulo, Item.Versiculo, Item.Texto, True);

end;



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

    lbParagrafosMensagem.Items.Clear;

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

    lbParagrafosMensagem.Items.Clear;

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

        lbParagrafosMensagem.Items.AddObject(IntToStr(ItemP.NumParagrafo), ItemP);



        qrPar.Next;

      end;

      qrPar.Close;

    finally

      qrPar.Free;

    end;

  finally

    lbParagrafosMensagem.Items.EndUpdate;

  end;



  lblTituloMensagemAtiva.Caption := Format('%s (%s) - %d par'#225'grafos',

    [AMensagem.Titulo, AMensagem.DataFormatada, lbParagrafosMensagem.Items.Count]);



  if lbParagrafosMensagem.Items.Count > 0 then

  begin

    AlvoListIdx := 0;

    for I := 0 to lbParagrafosMensagem.Items.Count - 1 do

      if TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[I]).NumParagrafo >= AParagrafoAlvo then

      begin

        AlvoListIdx := I;

        Break;

      end;

    lbParagrafosMensagem.ItemIndex := AlvoListIdx;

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

      lbParagrafosMensagem.ItemIndex := I;

      lbParagrafosMensagemClick(Self);

      Exit;

    end;

  end;

end;



procedure TFormBibliaMens.lbParagrafosMensagemDrawItem(Control: TWinControl;

  Index: Integer; Rect: TRect; State: TOwnerDrawState);

var

  C: TCanvas;

  Item: TItemParagrafoMsg;

  CardR, BadgeR, TxtR: TRect;

  Sel: Boolean;

  BadgeStr: string;

begin

  C := lbParagrafosMensagem.Canvas;

  C.Brush.Color := RGB(241, 245, 249);

  C.Brush.Style := bsSolid;

  C.FillRect(Rect);



  if (Index < 0) or (Index >= lbParagrafosMensagem.Items.Count) then Exit;

  Item := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[Index]);

  if Item = nil then Exit;



  Sel := odSelected in State;

  CardR := Classes.Rect(Rect.Left + 8, Rect.Top + 3, Rect.Right - 8, Rect.Bottom - 3);

  if Sel then

    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)

  else if lbParagrafosMensagem.HotIndex = Index then

    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)

  else

    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);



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



  TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 27, CardR.Right - 12, CardR.Bottom - 4);

  DesenharTextoComDestaque(C, TxtR, Item.Texto, FPalavrasBuscaInternaMsg, RGB(15, 23, 42), 9);

end;



procedure TFormBibliaMens.lbParagrafosMensagemClick(Sender: TObject);

var

  Item: TItemParagrafoMsg;

begin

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

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnMsgProjetarParClick(Self);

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

begin

  if (lbParagrafosMensagem.ItemIndex < 0) or

     (lbParagrafosMensagem.ItemIndex >= lbParagrafosMensagem.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbParagrafosMensagem.Items.Objects[lbParagrafosMensagem.ItemIndex]);

  if Item = nil then Exit;



  AdicionarItemAoEstudoAtivo('MENSAGEM',

    Format('%s (%s) - '#167'%d', [Item.TituloMensagem, Item.DataFormatada, Item.NumParagrafo]),

    Item.Traducao, Item.CodigoMensagem, Item.NumParagrafo, 0, Item.Ano, Item.NumParagrafo, Item.Texto, True);

end;



{ ============================================================================

  ABA 4: BUSCA NAS MENSAGENS (NOS 91.165 PARAGRAFOS DE W. M. BRANHAM)

============================================================================ }



procedure TFormBibliaMens.btnModoMsgClick(Sender: TObject);

begin

  if Sender = btnModoMsgTodas then

    FModoBuscaMsgIdx := 0

  else if Sender = btnModoMsgExata then

    FModoBuscaMsgIdx := 1

  else

    FModoBuscaMsgIdx := 2;



  AtualizarEstiloBotoesModoBuscaMsg;

  if Trim(edtTermoBuscaMsg.Text) <> '' then

    btnExecBuscaMsgClick(Self);

end;



procedure TFormBibliaMens.edtTermoBuscaMsgKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnExecBuscaMsgClick(Self);

  end;

end;



procedure TFormBibliaMens.btnExecBuscaMsgClick(Sender: TObject);

var

  Termo, FraseNorm, TxtNorm, SQLStr, OrderClause, ResumoPalavras, PalNorm: string;

  AnoIni, AnoFim, I, J, TempAno: Integer;

  Contagens: array of Integer;

  qrBusca: TIB_Query;

  Item: TItemParagrafoMsg;

begin

  Termo := Trim(edtTermoBuscaMsg.Text);

  if Termo = '' then

  begin

    WebAlerta('Digite uma ou mais palavras para buscar nas Mensagens.', 'Busca nas Mensagens');

    edtTermoBuscaMsg.SetFocus;

    Exit;

  end;



  ExtrairPalavrasBusca(Termo, FPalavrasBuscaMsg);

  FraseNorm := UpperCase(RemoverAcentos(Termo));



  SetLength(Contagens, FPalavrasBuscaMsg.Count);

  for I := 0 to High(Contagens) do

    Contagens[I] := 0;



  AnoIni := 1947;

  AnoFim := 1965;

  if cboAnoIniBuscaMsg.ItemIndex >= 0 then

    AnoIni := Integer(cboAnoIniBuscaMsg.Items.Objects[cboAnoIniBuscaMsg.ItemIndex]);

  if cboAnoFimBuscaMsg.ItemIndex >= 0 then

    AnoFim := Integer(cboAnoFimBuscaMsg.Items.Objects[cboAnoFimBuscaMsg.ItemIndex]);

  if AnoIni > AnoFim then

  begin

    TempAno := AnoIni;

    AnoIni := AnoFim;

    AnoFim := TempAno;

  end;



  if cboOrdemBuscaMsg.ItemIndex = 1 then

    OrderClause := 'ORDER BY M.DATA_SERMAO DESC, P.NUM_PARAGRAFO ASC'

  else if cboOrdemBuscaMsg.ItemIndex = 2 then

    OrderClause := 'ORDER BY M.TITULO ASC, P.NUM_PARAGRAFO ASC'

  else

    OrderClause := 'ORDER BY M.DATA_SERMAO ASC, P.NUM_PARAGRAFO ASC';



  { Usa filtro SQL inicial pela primeira palavra para acelerar a varredura nos 91.165 paragrafos }

  SQLStr :=

    'SELECT FIRST 1500 P.ID_PARAGRAFO, P.ID_MENSAGEM, P.CODIGO_MENSAGEM, P.ANO, ' +

    'P.NUM_PARAGRAFO, P.TEXTO, M.TITULO, M.DATA_FORMATADA, M.LOCAL_SERMAO, M.TRADUCAO ' +

    'FROM WMB_PARAGRAFOS P ' +

    'JOIN WMB_MENSAGENS M ON M.ID_MENSAGEM = P.ID_MENSAGEM ' +

    Format('WHERE P.ANO BETWEEN %d AND %d ', [AnoIni, AnoFim]);



  if (FModoBuscaMsgIdx = 0) and (FPalavrasBuscaMsg.Count > 0) then

  begin

    for I := 0 to FPalavrasBuscaMsg.Count - 1 do

      SQLStr := SQLStr + ' AND P.TEXTO CONTAINING ' + QuotedStr(FPalavrasBuscaMsg[I]);

  end

  else if FModoBuscaMsgIdx = 1 then

    SQLStr := SQLStr + ' AND P.TEXTO CONTAINING ' + QuotedStr(Termo)

  else if (FModoBuscaMsgIdx = 2) and (FPalavrasBuscaMsg.Count > 0) then

  begin

    SQLStr := SQLStr + ' AND (';

    for I := 0 to FPalavrasBuscaMsg.Count - 1 do

    begin

      if I > 0 then SQLStr := SQLStr + ' OR ';

      SQLStr := SQLStr + 'P.TEXTO CONTAINING ' + QuotedStr(FPalavrasBuscaMsg[I]);

    end;

    SQLStr := SQLStr + ')';

  end;



  SQLStr := SQLStr + ' ' + OrderClause;



  Screen.Cursor := crHourGlass;

  lbResultadosBuscaMsg.Items.BeginUpdate;

  try

    lbResultadosBuscaMsg.Items.Clear;

    LimparListaObjetos(FResultadosBuscaMsg);



    qrBusca := TIB_Query.Create(Self);

    try

      qrBusca.IB_Connection := dmDados.cnMestre;

      qrBusca.IB_Transaction := dmDados.IB_Transaction1;

      qrBusca.SQL.Text := SQLStr;

      qrBusca.Open;

      while not qrBusca.Eof do

      begin

        TxtNorm := UpperCase(RemoverAcentos(qrBusca.FieldByName('TEXTO').AsString));

        if TextoCasaComBusca(TxtNorm, FPalavrasBuscaMsg, FModoBuscaMsgIdx, FraseNorm) then

        begin

          Item := TItemParagrafoMsg.Create;

          Item.IDParagrafo := qrBusca.FieldByName('ID_PARAGRAFO').AsInteger;

          Item.IDMensagem := qrBusca.FieldByName('ID_MENSAGEM').AsInteger;

          Item.CodigoMensagem := qrBusca.FieldByName('CODIGO_MENSAGEM').AsString;

          Item.Ano := qrBusca.FieldByName('ANO').AsInteger;

          Item.NumParagrafo := qrBusca.FieldByName('NUM_PARAGRAFO').AsInteger;

          Item.Texto := qrBusca.FieldByName('TEXTO').AsString;

          Item.TituloMensagem := qrBusca.FieldByName('TITULO').AsString;

          Item.DataFormatada := qrBusca.FieldByName('DATA_FORMATADA').AsString;

          Item.LocalSermao := qrBusca.FieldByName('LOCAL_SERMAO').AsString;

          Item.Traducao := qrBusca.FieldByName('TRADUCAO').AsString;

          FResultadosBuscaMsg.Add(Item);



          for J := 0 to FPalavrasBuscaMsg.Count - 1 do

          begin

            PalNorm := UpperCase(RemoverAcentos(FPalavrasBuscaMsg[J]));

            if Pos(PalNorm, TxtNorm) > 0 then

              Inc(Contagens[J]);

          end;



          if FResultadosBuscaMsg.Count <= 600 then

            lbResultadosBuscaMsg.Items.AddObject(Item.TituloMensagem, Item);

        end;

        qrBusca.Next;

      end;

      qrBusca.Close;

    finally

      qrBusca.Free;

    end;

  finally

    lbResultadosBuscaMsg.Items.EndUpdate;

    Screen.Cursor := crDefault;

  end;



  ResumoPalavras := '';

  for I := 0 to FPalavrasBuscaMsg.Count - 1 do

  begin

    if ResumoPalavras <> '' then

      ResumoPalavras := ResumoPalavras + '  ' + #149 + '  ';

    ResumoPalavras := ResumoPalavras + Format('%s (%dx)', [FPalavrasBuscaMsg[I], Contagens[I]]);

  end;



  if FResultadosBuscaMsg.Count = 0 then

    lblStatsBuscaMsg.Caption := Format('Nenhum par'#225'grafo encontrado para "%s" no per'#237'odo %d-%d.',

      [Termo, AnoIni, AnoFim])

  else

  begin

    lblStatsBuscaMsg.Caption := Format('Encontrados: %d par'#225'grafo(s) (%d-%d)   |   Ocorr'#234'ncias: %s',

      [FResultadosBuscaMsg.Count, AnoIni, AnoFim, ResumoPalavras]);

    lbResultadosBuscaMsg.ItemIndex := 0;

    lbResultadosBuscaMsgClick(Self);

  end;

end;



procedure TFormBibliaMens.lbResultadosBuscaMsgDrawItem(Control: TWinControl;

  Index: Integer; Rect: TRect; State: TOwnerDrawState);

var

  C: TCanvas;

  Item: TItemParagrafoMsg;

  CardR, BarR, BadgeR, TxtR: TRect;

  Sel: Boolean;

  BadgeStr: string;

begin

  C := lbResultadosBuscaMsg.Canvas;

  C.Brush.Color := RGB(241, 245, 249);

  C.Brush.Style := bsSolid;

  C.FillRect(Rect);



  if (Index < 0) or (Index >= lbResultadosBuscaMsg.Items.Count) then Exit;

  Item := TItemParagrafoMsg(lbResultadosBuscaMsg.Items.Objects[Index]);

  if Item = nil then Exit;



  Sel := odSelected in State;

  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 3, Rect.Right - 10, Rect.Bottom - 3);

  if Sel then

    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)

  else if lbResultadosBuscaMsg.HotIndex = Index then

    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)

  else

    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);



  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 4, CardR.Left + 7, CardR.Bottom - 4);

  C.Brush.Color := RGB(217, 119, 6); { Dourado/Amber nas Mensagens }

  C.FillRect(BarR);



  BadgeStr := #167' ' + IntToStr(Item.NumParagrafo);

  C.Font.Name := ObterNomeFonte;

  C.Font.Size := 9;

  C.Font.Style := [fsBold];

  BadgeR := Classes.Rect(CardR.Left + 14, CardR.Top + 6,

    CardR.Left + 28 + C.TextWidth(BadgeStr), CardR.Top + 24);

  DrawSmoothRoundRect(C, BadgeR, 5, RGB(33, 61, 138), RGB(33, 61, 138), 1);

  C.Font.Color := clWhite;

  C.Brush.Style := bsClear;

  DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);



  C.Font.Size := 9;

  C.Font.Style := [fsBold];

  C.Font.Color := RGB(33, 61, 138);

  C.TextOut(BadgeR.Right + 10, CardR.Top + 7,

    Format('%s (%s)  ' + #149 + '  %s', [Item.TituloMensagem, Item.DataFormatada, Item.Traducao]));



  TxtR := Classes.Rect(CardR.Left + 16, CardR.Top + 27, CardR.Right - 14, CardR.Bottom - 4);

  DesenharTextoComDestaque(C, TxtR, Item.Texto, FPalavrasBuscaMsg, RGB(15, 23, 42), 9);

end;



procedure TFormBibliaMens.lbResultadosBuscaMsgClick(Sender: TObject);

var

  Item: TItemParagrafoMsg;

begin

  if (lbResultadosBuscaMsg.ItemIndex < 0) or

     (lbResultadosBuscaMsg.ItemIndex >= lbResultadosBuscaMsg.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbResultadosBuscaMsg.Items.Objects[lbResultadosBuscaMsg.ItemIndex]);

  if Item = nil then Exit;



  DefinirItemPreview(

    Format(#167'%d - %s (%d)', [Item.NumParagrafo, Item.TituloMensagem, Item.Ano]),

    'WMB ' + Item.Traducao,

    Item.TituloMensagem,

    Item.Ano,

    Item.NumParagrafo,

    Item.Texto);
  FPreviewMsgId := Item.IDMensagem;



  if chkSincronizarTelao.Checked and FTelaoAtivo and (pgcBibliaMens.ActivePage = tsBuscaMensagens) then

    ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.lbResultadosBuscaMsgKeyDown(Sender: TObject;

  var Key: Word; Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnBuscaMsgProjetarClick(Self);

  end;

end;



procedure TFormBibliaMens.btnBuscaMsgProjetarClick(Sender: TObject);

begin

  lbResultadosBuscaMsgClick(Self);

  ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.btnBuscaMsgAbrirClick(Sender: TObject);

var

  Item: TItemParagrafoMsg;

  I: Integer;

  CatItem: TItemCatMensagem;

begin

  if (lbResultadosBuscaMsg.ItemIndex < 0) or

     (lbResultadosBuscaMsg.ItemIndex >= lbResultadosBuscaMsg.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbResultadosBuscaMsg.Items.Objects[lbResultadosBuscaMsg.ItemIndex]);

  if Item = nil then Exit;



  tabBarBibliaMens.ActivateTab(2); { Aba Mensagens }

  edtFiltroTituloMsg.Text := '';

  cboAnoMensagens.ItemIndex := 0;

  edtBuscaInternaMsg.Text := '';

  CarregarCatalogoMensagens;



  for I := 0 to lbCatMensagens.Items.Count - 1 do

  begin

    CatItem := TItemCatMensagem(lbCatMensagens.Items.Objects[I]);

    if (CatItem <> nil) and (CatItem.IDMensagem = Item.IDMensagem) then

    begin

      lbCatMensagens.ItemIndex := I;

      CarregarParagrafosMensagem(CatItem, Item.NumParagrafo);

      Break;

    end;

  end;

end;



procedure TFormBibliaMens.btnBuscaMsgAddEstudoClick(Sender: TObject);

var

  Item: TItemParagrafoMsg;

begin

  if (lbResultadosBuscaMsg.ItemIndex < 0) or

     (lbResultadosBuscaMsg.ItemIndex >= lbResultadosBuscaMsg.Items.Count) then Exit;



  Item := TItemParagrafoMsg(lbResultadosBuscaMsg.Items.Objects[lbResultadosBuscaMsg.ItemIndex]);

  if Item = nil then Exit;



  AdicionarItemAoEstudoAtivo('MENSAGEM',

    Format('%s (%s) - '#167'%d', [Item.TituloMensagem, Item.DataFormatada, Item.NumParagrafo]),

    Item.Traducao, Item.CodigoMensagem, Item.NumParagrafo, 0, Item.Ano, Item.NumParagrafo, Item.Texto, True);

end;



{ ============================================================================

  ABA 5: ESTUDO (ROTEIROS DE VERSICULOS + PARAGRAFOS WMB + NOTAS)

============================================================================ }



procedure TFormBibliaMens.CarregarListaEstudos;

var

  qrEst: TIB_Query;

  Item: TItemEstudoCab;

  NovoID: Integer;

begin

  if not dmDados.cnMestre.Connected then Exit;

  if not TabelaEstudosExiste then Exit;



  lbEstudos.Items.BeginUpdate;

  try

    lbEstudos.Items.Clear;

    LimparListaObjetos(FListaEstudos);



    qrEst := TIB_Query.Create(Self);

    try

      qrEst.IB_Connection := dmDados.cnMestre;

      qrEst.IB_Transaction := dmDados.IB_Transaction1;

      qrEst.SQL.Text :=

        'SELECT E.ID_ESTUDO, E.TITULO, E.DESCRICAO, ' +

        '(SELECT COUNT(*) FROM ESTUDOS_ITENS I WHERE I.ID_ESTUDO = E.ID_ESTUDO) AS QTD_ITENS ' +

        'FROM ESTUDOS E ORDER BY E.ID_ESTUDO DESC';

      qrEst.Open;



      if qrEst.IsEmpty then

      begin

        qrEst.Close;

        NovoID := dmDados.ObterProximoID('GEN_ESTUDOS_ID');

        if NovoID <= 0 then NovoID := 1;

        dmDados.ExecutarComandoSQL(Format(

          'INSERT INTO ESTUDOS (ID_ESTUDO, TITULO, DESCRICAO) VALUES (%d, ''Estudo de Culto Principal'', ''Roteiro de Vers'#237'culos e Mensagens'')',

          [NovoID]));

        qrEst.Open;

      end;



      while not qrEst.Eof do

      begin

        Item := TItemEstudoCab.Create;

        Item.IDEstudo := qrEst.FieldByName('ID_ESTUDO').AsInteger;

        Item.Titulo := qrEst.FieldByName('TITULO').AsString;

        Item.Descricao := qrEst.FieldByName('DESCRICAO').AsString;

        Item.QtdItens := qrEst.FieldByName('QTD_ITENS').AsInteger;

        FListaEstudos.Add(Item);

        lbEstudos.Items.AddObject(Item.Titulo, Item);

        qrEst.Next;

      end;

      qrEst.Close;

    finally

      qrEst.Free;

    end;

  finally

    lbEstudos.Items.EndUpdate;

  end;



  if lbEstudos.Items.Count > 0 then

  begin

    lbEstudos.ItemIndex := 0;

    lbEstudosClick(Self);

  end

  else

  begin

    FEstudoAtivoID := 0;

    FEstudoAtivoTitulo := '';

    lbItensEstudo.Items.Clear;

  end;

end;



procedure TFormBibliaMens.lbEstudosDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TItemEstudoCab;
  Sel, IsHot: Boolean;
  PillTxt: string;
  PillR, TitleR: TRect;
  PillW: Integer;
begin
  C := lbEstudos.Canvas;
  if (Index < 0) or (Index >= lbEstudos.Items.Count) then Exit;
  Item := TItemEstudoCab(lbEstudos.Items.Objects[Index]);
  if Item = nil then Exit;

  Sel := odSelected in State;
  IsHot := (not Sel) and (lbEstudos.HotIndex = Index);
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
  if Item.QtdItens = 1 then
    PillTxt := '1 item'
  else
    PillTxt := Format('%d itens', [Item.QtdItens]);
  PillW := C.TextWidth(PillTxt) + 14;
  PillR := Classes.Rect(Rect.Right - PillW - 8, Rect.Top + 8, Rect.Right - 8, Rect.Top + 25);
  if Sel then
    DrawSmoothRoundRect(C, PillR, 5, RGB(37, 99, 235), clNone, 0)
  else
    DrawSmoothRoundRect(C, PillR, 5, RGB(241, 245, 249), clNone, 0);
  C.Brush.Style := bsClear;
  if Sel then C.Font.Color := clWhite else C.Font.Color := RGB(71, 85, 105);
  DrawText(C.Handle, PChar(PillTxt), Length(PillTxt), PillR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  if Sel then C.Font.Color := RGB(30, 58, 138) else C.Font.Color := RGB(15, 23, 42);
  TitleR := Classes.Rect(Rect.Left + 10, Rect.Top + 6, PillR.Left - 6, Rect.Top + 26);
  DrawText(C.Handle, PChar(Item.Titulo), Length(Item.Titulo), TitleR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(100, 116, 139);
  C.TextOut(Rect.Left + 10, Rect.Top + 29,
    Format('%d item(ns) no estudo', [Item.QtdItens]));
end;

procedure TFormBibliaMens.lbEstudosClick(Sender: TObject);

var

  Item: TItemEstudoCab;

begin

  if (lbEstudos.ItemIndex < 0) or (lbEstudos.ItemIndex >= lbEstudos.Items.Count) then Exit;

  Item := TItemEstudoCab(lbEstudos.Items.Objects[lbEstudos.ItemIndex]);

  if Item = nil then Exit;



  FEstudoAtivoID := Item.IDEstudo;

  FEstudoAtivoTitulo := Item.Titulo;

  CarregarItensEstudo(FEstudoAtivoID);

end;



procedure TFormBibliaMens.CarregarItensEstudo(AIDEstudo: Integer);

var

  qrIt: TIB_Query;

  Det: TItemEstudoDet;

begin

  lbItensEstudo.Items.BeginUpdate;

  try

    lbItensEstudo.Items.Clear;

    LimparListaObjetos(FItensEstudoAtivo);



    if AIDEstudo > 0 then

    begin

      qrIt := TIB_Query.Create(Self);

      try

        qrIt.IB_Connection := dmDados.cnMestre;

        qrIt.IB_Transaction := dmDados.IB_Transaction1;

        qrIt.SQL.Text :=

          'SELECT ID_ITEM, ID_ESTUDO, ORDEM, TIPO_ITEM, REFERENCIA, SUBTITULO, ' +

          'CODIGO_ORIGEM, NUM_PARAGRAFO, ID_LIVRO, CAPITULO, VERSICULO, TEXTO, NOTA, ETIQUETAS ' +

          Format('FROM ESTUDOS_ITENS WHERE ID_ESTUDO = %d ORDER BY ORDEM, ID_ITEM', [AIDEstudo]);

        qrIt.Open;

        while not qrIt.Eof do

        begin

          Det := TItemEstudoDet.Create;

          Det.IDItem := qrIt.FieldByName('ID_ITEM').AsInteger;

          Det.IDEstudo := qrIt.FieldByName('ID_ESTUDO').AsInteger;

          Det.Ordem := qrIt.FieldByName('ORDEM').AsInteger;

          Det.TipoItem := qrIt.FieldByName('TIPO_ITEM').AsString;

          Det.Referencia := qrIt.FieldByName('REFERENCIA').AsString;

          Det.Subtitulo := qrIt.FieldByName('SUBTITULO').AsString;

          Det.CodigoOrigem := qrIt.FieldByName('CODIGO_ORIGEM').AsString;

          Det.NumParagrafo := qrIt.FieldByName('NUM_PARAGRAFO').AsInteger;

          Det.IDLivro := qrIt.FieldByName('ID_LIVRO').AsInteger;

          Det.Capitulo := qrIt.FieldByName('CAPITULO').AsInteger;

          Det.Versiculo := qrIt.FieldByName('VERSICULO').AsInteger;

          Det.Texto := qrIt.FieldByName('TEXTO').AsString;

          Det.Nota := qrIt.FieldByName('NOTA').AsString;

          Det.Etiquetas := qrIt.FieldByName('ETIQUETAS').AsString;

          FItensEstudoAtivo.Add(Det);

          lbItensEstudo.Items.AddObject(Det.Referencia, Det);

          qrIt.Next;

        end;

        qrIt.Close;

      finally

        qrIt.Free;

      end;

    end;

  finally

    lbItensEstudo.Items.EndUpdate;

  end;



  lblTituloEstudoAtivo.Caption := Format('ESTUDO: %s (%d itens)',

    [FEstudoAtivoTitulo, FItensEstudoAtivo.Count]);



  if (lbEstudos.ItemIndex >= 0) and (lbEstudos.ItemIndex < FListaEstudos.Count) then

  begin

    TItemEstudoCab(FListaEstudos[lbEstudos.ItemIndex]).QtdItens := FItensEstudoAtivo.Count;

    lbEstudos.Invalidate;

  end;



  if lbItensEstudo.Items.Count > 0 then

  begin

    lbItensEstudo.ItemIndex := 0;

    lbItensEstudoClick(Self);

  end;

end;



procedure TFormBibliaMens.AdicionarItemAoEstudoAtivo(const ATipo, ARef, ASubtitulo, ACodOrigem: string;

  ANumPar, AIDLivro, ACap, AVers: Integer; const ATexto: string; AExibirConfirmacao: Boolean);

var

  NovoID, ProxOrdem: Integer;

  TxtLimpo, RefLimpa, SubLimpo: string;

begin

  if FEstudoAtivoID <= 0 then

    CarregarListaEstudos;

  if FEstudoAtivoID <= 0 then Exit;



  NovoID := dmDados.ObterProximoID('GEN_ESTUDOS_ITENS_ID');

  if NovoID <= 0 then NovoID := Random(900000) + 100;

  ProxOrdem := FItensEstudoAtivo.Count + 1;



  RefLimpa := Copy(Trim(ARef), 1, 195);

  SubLimpo := Copy(Trim(ASubtitulo), 1, 195);

  TxtLimpo := Copy(Trim(ATexto), 1, 7700);



  dmDados.ExecutarComandoSQL(Format(

    'INSERT INTO ESTUDOS_ITENS (ID_ITEM, ID_ESTUDO, ORDEM, TIPO_ITEM, REFERENCIA, SUBTITULO, ' +

    'CODIGO_ORIGEM, NUM_PARAGRAFO, ID_LIVRO, CAPITULO, VERSICULO, TEXTO) ' +

    'VALUES (%d, %d, %d, %s, %s, %s, %s, %d, %d, %d, %d, %s)',

    [NovoID, FEstudoAtivoID, ProxOrdem,

     QuotedStr(ATipo), QuotedStr(RefLimpa), QuotedStr(SubLimpo),

     QuotedStr(ACodOrigem), ANumPar, AIDLivro, ACap, AVers, QuotedStr(TxtLimpo)]));



  CarregarItensEstudo(FEstudoAtivoID);



  if AExibirConfirmacao then

    WebSucesso(Format('Item "%s" adicionado ao estudo "%s"!',

      [RefLimpa, FEstudoAtivoTitulo]), 'Adicionado ao Estudo');

end;



procedure TFormBibliaMens.btnNovoEstudoClick(Sender: TObject);

var

  NomeEstudo: string;

  NovoID: Integer;

begin

  NomeEstudo := 'Novo Estudo de Culto';

  if not WebInputQuery('Novo Estudo', 'Informe o t'#237'tulo do novo Estudo:', NomeEstudo, wikBookOpen, 'Criar Estudo') then Exit;

  NomeEstudo := Trim(NomeEstudo);

  if NomeEstudo = '' then Exit;



  NovoID := dmDados.ObterProximoID('GEN_ESTUDOS_ID');

  if NovoID <= 0 then NovoID := Random(90000) + 10;



  dmDados.ExecutarComandoSQL(Format(

    'INSERT INTO ESTUDOS (ID_ESTUDO, TITULO, DESCRICAO) VALUES (%d, %s, '''')',

    [NovoID, QuotedStr(Copy(NomeEstudo, 1, 145))]));



  CarregarListaEstudos;

end;



procedure TFormBibliaMens.btnRenomearEstudoClick(Sender: TObject);

var

  NovoNome: string;

begin

  if FEstudoAtivoID <= 0 then Exit;

  NovoNome := FEstudoAtivoTitulo;

  if not WebInputQuery('Editar Estudo', 'Novo t'#237'tulo do Estudo:', NovoNome, wikEdit, 'Salvar') then Exit;

  NovoNome := Trim(NovoNome);

  if NovoNome = '' then Exit;



  dmDados.ExecutarComandoSQL(Format(

    'UPDATE ESTUDOS SET TITULO = %s, DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ESTUDO = %d',

    [QuotedStr(Copy(NovoNome, 1, 145)), FEstudoAtivoID]));

  CarregarListaEstudos;

end;



procedure TFormBibliaMens.btnExcluirEstudoClick(Sender: TObject);

begin

  if FEstudoAtivoID <= 0 then Exit;

  if not WebConfirmar('Excluir Estudo?',

    Format('Deseja realmente excluir o estudo "%s" e todos os seus itens?', [FEstudoAtivoTitulo]),

    'Sim, Excluir', 'Cancelar') then Exit;



  dmDados.ExecutarComandoSQL(Format('DELETE FROM ESTUDOS_ITENS WHERE ID_ESTUDO = %d', [FEstudoAtivoID]));

  dmDados.ExecutarComandoSQL(Format('DELETE FROM ESTUDOS WHERE ID_ESTUDO = %d', [FEstudoAtivoID]));

  CarregarListaEstudos;

end;



procedure TFormBibliaMens.lbItensEstudoDrawItem(Control: TWinControl;

  Index: Integer; Rect: TRect; State: TOwnerDrawState);

var

  C: TCanvas;

  Item: TItemEstudoDet;

  CardR, BadgeR, TxtR: TRect;

  Sel: Boolean;

  BadgeCol: TColor;

  BadgeTxt: string;

begin

  C := lbItensEstudo.Canvas;

  C.Brush.Color := RGB(241, 245, 249);

  C.Brush.Style := bsSolid;

  C.FillRect(Rect);



  if (Index < 0) or (Index >= lbItensEstudo.Items.Count) then Exit;

  Item := TItemEstudoDet(lbItensEstudo.Items.Objects[Index]);

  if Item = nil then Exit;



  Sel := odSelected in State;

  CardR := Classes.Rect(Rect.Left + 8, Rect.Top + 3, Rect.Right - 8, Rect.Bottom - 3);

  if Sel then

    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)

  else if lbItensEstudo.HotIndex = Index then

    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)

  else

    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);



  if SameText(Item.TipoItem, 'MENSAGEM') then

  begin

    BadgeCol := RGB(217, 119, 6);

    BadgeTxt := Format('%d ' + #149 + ' MENSAGEM', [Index + 1]);

  end

  else if SameText(Item.TipoItem, 'COMENTARIO') then

  begin

    BadgeCol := RGB(5, 150, 105);

    BadgeTxt := Format('%d ' + #149 + ' COMENT'#193'RIO', [Index + 1]);

  end

  else

  begin

    BadgeCol := RGB(2, 132, 199);

    BadgeTxt := Format('%d ' + #149 + ' B'#205'BLIA', [Index + 1]);

  end;



  C.Font.Name := ObterNomeFonte;

  C.Font.Size := 8;

  C.Font.Style := [fsBold];

  BadgeR := Classes.Rect(CardR.Left + 10, CardR.Top + 6,

    CardR.Left + 24 + C.TextWidth(BadgeTxt), CardR.Top + 23);

  DrawSmoothRoundRect(C, BadgeR, 5, BadgeCol, BadgeCol, 1);

  C.Font.Color := clWhite;

  C.Brush.Style := bsClear;

  DrawText(C.Handle, PChar(BadgeTxt), Length(BadgeTxt), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);



  C.Font.Size := 9;

  C.Font.Style := [fsBold];

  C.Font.Color := RGB(15, 23, 42);

  C.TextOut(BadgeR.Right + 10, CardR.Top + 6, Item.Referencia);



  if Trim(Item.Nota) <> '' then

  begin

    TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 25, CardR.Right - 12, CardR.Bottom - 20);

    DesenharTextoComDestaque(C, TxtR, Item.Texto, nil, RGB(30, 41, 59), 9);

    C.Font.Size := 8;

    C.Font.Style := [fsItalic, fsBold];

    C.Font.Color := RGB(180, 83, 9);

    C.Brush.Style := bsClear;

    C.TextOut(CardR.Left + 12, CardR.Bottom - 18, 'Nota: ' + Item.Nota);

  end

  else

  begin

    TxtR := Classes.Rect(CardR.Left + 12, CardR.Top + 26, CardR.Right - 12, CardR.Bottom - 4);

    DesenharTextoComDestaque(C, TxtR, Item.Texto, nil, RGB(30, 41, 59), 9);

  end;

end;



procedure TFormBibliaMens.lbItensEstudoClick(Sender: TObject);

var

  Item: TItemEstudoDet;

begin

  if (lbItensEstudo.ItemIndex < 0) or

     (lbItensEstudo.ItemIndex >= lbItensEstudo.Items.Count) then Exit;



  Item := TItemEstudoDet(lbItensEstudo.Items.Objects[lbItensEstudo.ItemIndex]);

  if Item = nil then Exit;



  if SameText(Item.TipoItem, 'MENSAGEM') then

    DefinirItemPreview(Item.Referencia, 'WMB ' + Item.Subtitulo,

      Item.Subtitulo, Max(1947, Item.Capitulo), Max(1, Item.NumParagrafo), Item.Texto)

  else

    DefinirItemPreview(Item.Referencia, 'NT', Item.Subtitulo,

      Max(1, Item.Capitulo), Max(1, Item.Versiculo), Item.Texto);



  if chkSincronizarTelao.Checked and FTelaoAtivo and (pgcBibliaMens.ActivePage = tsEstudo) then

    ProjetarPreviewAtual(False);

end;



procedure TFormBibliaMens.lbItensEstudoKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnEstudoProjetarItemClick(Self);

  end;

end;



procedure TFormBibliaMens.btnEstudoAddComentarioClick(Sender: TObject);

var

  TextoCom: string;

begin

  TextoCom := '';

  if not WebInputQuery('Adicionar Coment'#225'rio ao Estudo',

    'Digite o coment'#225'rio ou t'#243'pico do pregador:', TextoCom, wikNotePen, 'Adicionar') then Exit;

  if Trim(TextoCom) = '' then Exit;



  AdicionarItemAoEstudoAtivo('COMENTARIO', 'Coment'#225'rio / Nota do Estudo',

    FEstudoAtivoTitulo, '', 0, 0, 1, 1, TextoCom, False);

end;



procedure TFormBibliaMens.btnEstudoEditarNotaClick(Sender: TObject);

var

  Item: TItemEstudoDet;

  NovaNota: string;

begin

  if (lbItensEstudo.ItemIndex < 0) or

     (lbItensEstudo.ItemIndex >= lbItensEstudo.Items.Count) then Exit;

  Item := TItemEstudoDet(lbItensEstudo.Items.Objects[lbItensEstudo.ItemIndex]);

  if Item = nil then Exit;



  NovaNota := Item.Nota;

  if not WebInputQuery('Nota do Item (' + Item.Referencia + ')',

    'Digite uma observa'#231#227'o ou nota para este item:', NovaNota, wikNotePen, 'Salvar') then Exit;



  Item.Nota := Trim(NovaNota);

  dmDados.ExecutarComandoSQL(Format(

    'UPDATE ESTUDOS_ITENS SET NOTA = %s WHERE ID_ITEM = %d',

    [QuotedStr(Copy(Item.Nota, 1, 980)), Item.IDItem]));

  lbItensEstudo.Invalidate;

end;



procedure TFormBibliaMens.btnEstudoSubirItemClick(Sender: TObject);

var

  Idx: Integer;

  ItemA, ItemB: TItemEstudoDet;

begin

  Idx := lbItensEstudo.ItemIndex;

  if Idx <= 0 then Exit;

  ItemA := TItemEstudoDet(FItensEstudoAtivo[Idx]);

  ItemB := TItemEstudoDet(FItensEstudoAtivo[Idx - 1]);



  dmDados.ExecutarComandoSQL(Format('UPDATE ESTUDOS_ITENS SET ORDEM = %d WHERE ID_ITEM = %d', [Idx, ItemA.IDItem]));

  dmDados.ExecutarComandoSQL(Format('UPDATE ESTUDOS_ITENS SET ORDEM = %d WHERE ID_ITEM = %d', [Idx + 1, ItemB.IDItem]));

  CarregarItensEstudo(FEstudoAtivoID);

  lbItensEstudo.ItemIndex := Idx - 1;

end;



procedure TFormBibliaMens.btnEstudoDescerItemClick(Sender: TObject);

var

  Idx: Integer;

  ItemA, ItemB: TItemEstudoDet;

begin

  Idx := lbItensEstudo.ItemIndex;

  if (Idx < 0) or (Idx >= FItensEstudoAtivo.Count - 1) then Exit;

  ItemA := TItemEstudoDet(FItensEstudoAtivo[Idx]);

  ItemB := TItemEstudoDet(FItensEstudoAtivo[Idx + 1]);



  dmDados.ExecutarComandoSQL(Format('UPDATE ESTUDOS_ITENS SET ORDEM = %d WHERE ID_ITEM = %d', [Idx + 2, ItemA.IDItem]));

  dmDados.ExecutarComandoSQL(Format('UPDATE ESTUDOS_ITENS SET ORDEM = %d WHERE ID_ITEM = %d', [Idx + 1, ItemB.IDItem]));

  CarregarItensEstudo(FEstudoAtivoID);

  lbItensEstudo.ItemIndex := Idx + 1;

end;



procedure TFormBibliaMens.btnEstudoRemoverItemClick(Sender: TObject);

var

  Item: TItemEstudoDet;

begin

  if (lbItensEstudo.ItemIndex < 0) or

     (lbItensEstudo.ItemIndex >= lbItensEstudo.Items.Count) then Exit;

  Item := TItemEstudoDet(lbItensEstudo.Items.Objects[lbItensEstudo.ItemIndex]);

  if Item = nil then Exit;



  dmDados.ExecutarComandoSQL(Format('DELETE FROM ESTUDOS_ITENS WHERE ID_ITEM = %d', [Item.IDItem]));

  CarregarItensEstudo(FEstudoAtivoID);

end;



procedure TFormBibliaMens.btnEstudoExportarRTFClick(Sender: TObject);

var

  SL: TStringList;

  I: Integer;

  Item: TItemEstudoDet;

  CaminhoArq: string;

begin

  if FItensEstudoAtivo.Count = 0 then

  begin

    WebAlerta('O estudo selecionado n'#227'o possui itens para exportar.', 'Exportar Estudo');

    Exit;

  end;



  dlgSalvarEstudo.FileName := StringReplace(FEstudoAtivoTitulo, ' ', '_', [rfReplaceAll]) + '.rtf';

  if not dlgSalvarEstudo.Execute then Exit;

  CaminhoArq := dlgSalvarEstudo.FileName;



  SL := TStringList.Create;

  try

    if SameText(ExtractFileExt(CaminhoArq), '.rtf') then

    begin

      SL.Add('{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\fnil\fcharset0 Georgia;}{\f1\fnil\fcharset0 Segoe UI;}}');

      SL.Add('{\colortbl ;\red33\green61\blue138;\red180\green83\blue9;\red51\green65\blue85;}');

      SL.Add('\viewkind4\uc1\pard\cf1\f1\fs32\b ' + FEstudoAtivoTitulo + '\b0\fs20\cf3\par');

      SL.Add('Gerado em ' + FormatDateTime('dd/mm/yyyy hh:nn', Now) + ' - Letras Utility (Somente Crer)\par\par');

      for I := 0 to FItensEstudoAtivo.Count - 1 do

      begin

        Item := TItemEstudoDet(FItensEstudoAtivo[I]);

        SL.Add(Format('\pard\cf1\f1\fs24\b [%d. %s] %s\b0\par', [I + 1, Item.TipoItem, Item.Referencia]));

        SL.Add('\cf0\f0\fs24 ' + Item.Texto + '\par');

        if Trim(Item.Nota) <> '' then

          SL.Add('\cf2\f1\fs20\i Nota: ' + Item.Nota + '\i0\par');

        SL.Add('\par');

      end;

      SL.Add('}');

    end

    else

    begin

      SL.Add('================================================================');

      SL.Add('ESTUDO: ' + UpperCase(FEstudoAtivoTitulo));

      SL.Add('================================================================');

      SL.Add('');

      for I := 0 to FItensEstudoAtivo.Count - 1 do

      begin

        Item := TItemEstudoDet(FItensEstudoAtivo[I]);

        SL.Add(Format('%d. [%s] %s', [I + 1, Item.TipoItem, Item.Referencia]));

        SL.Add('   ' + Item.Texto);

        if Trim(Item.Nota) <> '' then

          SL.Add('   * Nota: ' + Item.Nota);

        SL.Add('');

      end;

    end;

    SL.SaveToFile(CaminhoArq);

    WebSucesso('Arquivo de estudo gerado com sucesso em:' + #13#10 + CaminhoArq, 'Estudo Exportado');

    ShellExecute(Handle, 'open', PChar(CaminhoArq), nil, nil, SW_SHOWNORMAL);

  finally

    SL.Free;

  end;

end;



procedure TFormBibliaMens.btnEstudoProjetarItemClick(Sender: TObject);

begin

  lbItensEstudoClick(Self);

  ProjetarPreviewAtual(False);

end;




function FormatDateBrSimples(const ADateStr: string): string;
begin
  if Length(ADateStr) = 8 then
    Result := Copy(ADateStr, 7, 2) + '/' + Copy(ADateStr, 5, 2) + '/' + Copy(ADateStr, 1, 4)
  else
    Result := ADateStr;
end;

function ExtrairCampoJsonVal(const ABloco, AChave: string): string;
var
  Padrao: string;
  P, I: Integer;
  Escapado: Boolean;
begin
  Result := '';
  Padrao := '"' + AChave + '": "';
  P := Pos(Padrao, ABloco);
  if P = 0 then
  begin
    Padrao := '"' + AChave + '":"';
    P := Pos(Padrao, ABloco);
  end;
  if P > 0 then
  begin
    I := P + Length(Padrao);
    Escapado := False;
    while I <= Length(ABloco) do
    begin
      if Escapado then
      begin
        Result := Result + ABloco[I];
        Escapado := False;
      end
      else if ABloco[I] = '\' then
        Escapado := True
      else if ABloco[I] = '"' then
        Break
      else
        Result := Result + ABloco[I];
      Inc(I);
    end;
    Exit;
  end;

  Padrao := '"' + AChave + '": ';
  P := Pos(Padrao, ABloco);
  if P = 0 then
  begin
    Padrao := '"' + AChave + '":';
    P := Pos(Padrao, ABloco);
  end;
  if P > 0 then
  begin
    I := P + Length(Padrao);
    while (I <= Length(ABloco)) and (ABloco[I] in ['0'..'9', '-']) do
    begin
      Result := Result + ABloco[I];
      Inc(I);
    end;
  end;
end;

procedure TFormBibliaMens.btnAbrirSelecaoParClick(Sender: TObject);
var
  Item: TItemParagrafoMsg;
begin
  if (lbResultadosBuscaMsg.ItemIndex < 0) or
     (lbResultadosBuscaMsg.ItemIndex >= lbResultadosBuscaMsg.Items.Count) then
  begin
    WebAlerta('Selecione uma mensagem na lista de resultados para abrir no formul'#225'rio de sele'#231#227'o.', 'Sele'#231#227'o');
    Exit;
  end;

  Item := TItemParagrafoMsg(lbResultadosBuscaMsg.Items.Objects[lbResultadosBuscaMsg.ItemIndex]);
  if Item = nil then Exit;

  AbrirFormSelecaoParagrafos(Item.IDMensagem, Item.CodigoMensagem, Item.TituloMensagem,
    Item.DataFormatada, Item.LocalSermao, Item.NumParagrafo, FUltimoResumoIA);
end;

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


procedure TFormBibliaMens.edtPromptIAKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnExecutarPesquisaIAClick(Self);
  end;
end;

procedure TFormBibliaMens.btnLimparPromptIAClick(Sender: TObject);
begin
  edtPromptIA.Text := '';
  lbResultadosIA.Items.Clear;
  LimparListaObjetos(FResultadosIA);
  lblStatsResultadosIA.Caption := 'Mensagens identificadas:';
  lblTextoResumoIA.Caption := 'Digite sua pergunta acima e clique em "Consultar IA (Gemini)" para pesquisar em todos os serm'#245'es.';
  edtPromptIA.SetFocus;
end;

procedure TFormBibliaMens.WMWmbIADone(var Msg: TMessage);
var
  Payload: TWmbIAResultPayload;
begin
  Payload := TWmbIAResultPayload(Msg.LParam);
  try
    if Integer(Msg.WParam) <> FBuscaIAGeneration then
      Exit;
    FBuscaIAEmAndamento := False;
    if btnExecutarPesquisaIA <> nil then
      btnExecutarPesquisaIA.Enabled := True;
    Screen.Cursor := crDefault;
    if Payload <> nil then
      ProcessarResultadoPesquisaIA(Payload.JsonStr, Payload.ErroMsg);
  finally
    Payload.Free;
  end;
end;

procedure TFormBibliaMens.ProcessarResultadoPesquisaIA(const AJsonStr, AErroMsg: string);
var
  JsonStr, ResumoIA, Bloco, Cod, Tit, Dt, Loc, Txt: string;
  P1, P2, Ano, NumP, IDMsg, CountRes: Integer;
  Item: TItemParagrafoMsg;
  qrMsg: TIB_Query;
begin
  if Trim(AErroMsg) <> '' then
  begin
    lblStatsResultadosIA.Caption := 'Pesquisa IA: ' + AErroMsg;
    WebAlerta(AErroMsg, 'Pesquisa IA');
    Exit;
  end;

  JsonStr := AJsonStr;
  if Trim(JsonStr) = '' then
  begin
    lblStatsResultadosIA.Caption := 'Nenhum resultado retornado pela consulta com IA.';
    Exit;
  end;

  ResumoIA := ExtrairCampoJsonVal(JsonStr, 'resumo');
  FUltimoResumoIA := ResumoIA;
  if Trim(ResumoIA) <> '' then
    lblTextoResumoIA.Caption := ResumoIA
  else
    lblTextoResumoIA.Caption := 'Serm'#245'es identificados a partir do contexto pesquisado.';

  lbResultadosIA.Items.BeginUpdate;
  try
    lbResultadosIA.Items.Clear;
    LimparListaObjetos(FResultadosIA);

    P1 := Pos('{"score":', JsonStr);
    if P1 = 0 then P1 := Pos('{"id_mensagem":', JsonStr);
    if P1 = 0 then P1 := Pos('{"codigo":', JsonStr);

    CountRes := 0;
    while P1 > 0 do
    begin
      Delete(JsonStr, 1, P1 - 1);
      P2 := Pos('}', JsonStr);
      if P2 = 0 then Break;
      Bloco := Copy(JsonStr, 1, P2);
      Delete(JsonStr, 1, P2);

      Cod := ExtrairCampoJsonVal(Bloco, 'codigo');
      Tit := ExtrairCampoJsonVal(Bloco, 'titulo');
      Dt := ExtrairCampoJsonVal(Bloco, 'data');
      Loc := ExtrairCampoJsonVal(Bloco, 'local');
      Txt := ExtrairCampoJsonVal(Bloco, 'texto');
      Ano := StrToIntDef(ExtrairCampoJsonVal(Bloco, 'ano'), 0);
      NumP := StrToIntDef(ExtrairCampoJsonVal(Bloco, 'paragrafo'), 0);
      IDMsg := StrToIntDef(ExtrairCampoJsonVal(Bloco, 'id_mensagem'), 0);

      if (Tit <> '') and (NumP > 0) then
      begin
        Item := TItemParagrafoMsg.Create;
        Item.IDMensagem := IDMsg;
        Item.CodigoMensagem := Cod;
        Item.TituloMensagem := Tit;
        Item.DataFormatada := FormatDateBrSimples(Dt);
        Item.LocalSermao := Loc;
        Item.Ano := Ano;
        Item.NumParagrafo := NumP;
        Item.Texto := Txt;
        Item.Traducao := 'Tabern'#225'culo da F'#233;

        FResultadosIA.Add(Item);
        lbResultadosIA.Items.AddObject(Item.TituloMensagem, Item);
        Inc(CountRes);
      end;

      P1 := Pos('{"score":', JsonStr);
      if P1 = 0 then P1 := Pos('{"id_mensagem":', JsonStr);
      if P1 = 0 then P1 := Pos('{"codigo":', JsonStr);
    end;
  finally
    lbResultadosIA.Items.EndUpdate;
  end;

  if FResultadosIA.Count > 0 then
  begin
    qrMsg := TIB_Query.Create(Self);
    try
      qrMsg.IB_Connection := dmDados.cnMestre;
      qrMsg.IB_Transaction := dmDados.IB_Transaction1;
      for P1 := 0 to FResultadosIA.Count - 1 do
      begin
        Item := TItemParagrafoMsg(FResultadosIA[P1]);
        if (Item <> nil) and (Item.CodigoMensagem <> '') then
        begin
          qrMsg.Close;
          qrMsg.SQL.Text := 'SELECT ID_MENSAGEM, TITULO, DATA_FORMATADA, LOCAL_SERMAO FROM WMB_MENSAGENS WHERE CODIGO = ' + QuotedStr(Item.CodigoMensagem);
          qrMsg.Open;
          if not qrMsg.Eof then
          begin
            Item.IDMensagem := qrMsg.FieldByName('ID_MENSAGEM').AsInteger;
            if qrMsg.FieldByName('TITULO').AsString <> '' then
            begin
              Item.TituloMensagem := qrMsg.FieldByName('TITULO').AsString;
              lbResultadosIA.Items[P1] := Item.TituloMensagem;
            end;
            if qrMsg.FieldByName('DATA_FORMATADA').AsString <> '' then
              Item.DataFormatada := qrMsg.FieldByName('DATA_FORMATADA').AsString;
            if qrMsg.FieldByName('LOCAL_SERMAO').AsString <> '' then
              Item.LocalSermao := qrMsg.FieldByName('LOCAL_SERMAO').AsString;
          end;

          if (Item.IDMensagem > 0) and (Item.NumParagrafo > 0) then
          begin
            qrMsg.Close;
            qrMsg.SQL.Text := Format('SELECT TEXTO FROM WMB_PARAGRAFOS WHERE ID_MENSAGEM = %d AND NUM_PARAGRAFO = %d',
              [Item.IDMensagem, Item.NumParagrafo]);
            qrMsg.Open;
            if (not qrMsg.Eof) and (Trim(qrMsg.FieldByName('TEXTO').AsString) <> '') then
              Item.Texto := qrMsg.FieldByName('TEXTO').AsString;
          end;
        end;
      end;
    finally
      qrMsg.Free;
    end;

    RecalcularAlturasResultadosIA;
    lbResultadosIA.ItemIndex := 0;
    lbResultadosIAClick(Self);
    lblStatsResultadosIA.Caption := Format('%d serm'#227'o(es) identificado(s) '#149' Duplo-clique para abrir focado no '#167' alvo',
      [FResultadosIA.Count]);
  end
  else
    lblStatsResultadosIA.Caption := 'Nenhum resultado relevante encontrado para essa consulta na pesquisa com IA.';
end;

procedure TFormBibliaMens.btnExecutarPesquisaIAClick(Sender: TObject);
var
  Termo, PyScript: string;
begin
  if FBuscaIAEmAndamento then
  begin
    WebAlerta('Uma consulta com IA j'#225' est'#225' em andamento. Aguarde a conclus'#227'o.', 'Pesquisa IA');
    Exit;
  end;

  Termo := Trim(edtPromptIA.Text);
  if Termo = '' then
  begin
    WebAlerta('Digite um contexto, hist'#243'ria ou d'#250'vida para consultar com a Intelig'#234'ncia Artificial.', 'Pesquisa com IA');
    edtPromptIA.SetFocus;
    Exit;
  end;

  PyScript := ExtractFilePath(ParamStr(0)) + 'gemini_wmb_search.py';
  if not FileExists(PyScript) then
    PyScript := ExtractFilePath(ParamStr(0)) + 'SCRIPTS\gemini_wmb_search.py';
  if not FileExists(PyScript) then
  begin
    WebErro('Script gemini_wmb_search.py n'#227'o encontrado na pasta da aplica'#231#227'o.', 'Pesquisa IA');
    Exit;
  end;

  FBuscaIAEmAndamento := True;
  Inc(FBuscaIAGeneration);
  if btnExecutarPesquisaIA <> nil then
    btnExecutarPesquisaIA.Enabled := False;
  lblStatsResultadosIA.Caption := 'Consultando Gemini em segundo plano... Rastreando mensagens...';
  TBuscaWmbIAThread.Create(Handle, FBuscaIAGeneration, PyScript, Termo);
end;

procedure TFormBibliaMens.btnAbrirSermaoFocadoIAClick(Sender: TObject);
var
  Item: TItemParagrafoMsg;
begin
  if (lbResultadosIA.ItemIndex < 0) or
     (lbResultadosIA.ItemIndex >= lbResultadosIA.Items.Count) then
  begin
    WebAlerta('Selecione uma mensagem na lista para abrir o serm'#227'o focado.', 'Sele'#231#227'o');
    Exit;
  end;

  Item := TItemParagrafoMsg(lbResultadosIA.Items.Objects[lbResultadosIA.ItemIndex]);
  if Item = nil then Exit;

  AbrirFormSelecaoParagrafos(Item.IDMensagem, Item.CodigoMensagem, Item.TituloMensagem,
    Item.DataFormatada, Item.LocalSermao, Item.NumParagrafo, FUltimoResumoIA);
end;

procedure TFormBibliaMens.btnProjetarResultadoIAClick(Sender: TObject);
begin
  lbResultadosIAClick(Self);
  ProjetarPreviewAtual(False);
end;

procedure TFormBibliaMens.lbResultadosIAClick(Sender: TObject);
var
  Item: TItemParagrafoMsg;
begin
  if (lbResultadosIA.ItemIndex < 0) or (lbResultadosIA.ItemIndex >= lbResultadosIA.Items.Count) then Exit;
  Item := TItemParagrafoMsg(lbResultadosIA.Items.Objects[lbResultadosIA.ItemIndex]);
  if Item = nil then Exit;

  DefinirItemPreview(
    Format(#167'%d - %s (%d)', [Item.NumParagrafo, Item.TituloMensagem, Item.Ano]),
    'WMB ' + Item.Traducao,
    Item.TituloMensagem,
    Item.NumParagrafo,
    Item.NumParagrafo,
    Item.Texto);
  FPreviewMsgId := Item.IDMensagem;

  if chkSincronizarTelao.Checked and FTelaoAtivo then
    ProjetarPreviewAtual(False);
end;

procedure TFormBibliaMens.lbResultadosIAKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnAbrirSermaoFocadoIAClick(Self);
  end;
end;

function TFormBibliaMens.CalcularAlturaItemIA(const ATexto: string): Integer;
var
  W, HTexto: Integer;
  RCalc: TRect;
begin
  if Trim(ATexto) = '' then
  begin
    Result := 74;
    Exit;
  end;

  W := lbResultadosIA.ClientWidth - 54;
  if W < 250 then W := 800;

  lbResultadosIA.Canvas.Font.Name := 'Segoe UI';
  lbResultadosIA.Canvas.Font.Size := 9;
  lbResultadosIA.Canvas.Font.Style := [];

  RCalc := Classes.Rect(0, 0, W, 0);
  HTexto := DrawText(lbResultadosIA.Canvas.Handle, PChar(ATexto), Length(ATexto),
    RCalc, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);

  { Layout do card:
    Margem superior fora do card: 3px
    Espaco superior ate o texto (linha de badge + titulo + espacamento): 30px
    Altura do texto medido: HTexto
    Margem inferior dentro do card: 10px
    Margem inferior fora do card: 3px
    Total = HTexto + 46 }
  Result := HTexto + 46;
  if Result < 74 then
    Result := 74;
end;

procedure TFormBibliaMens.RecalcularAlturasResultadosIA;
var
  I, NewH, CurH: Integer;
  Item: TItemParagrafoMsg;
  Changed: Boolean;
begin
  if (lbResultadosIA = nil) or (not lbResultadosIA.HandleAllocated) then Exit;
  if lbResultadosIA.Items.Count = 0 then Exit;

  Changed := False;
  for I := 0 to lbResultadosIA.Items.Count - 1 do
  begin
    Item := TItemParagrafoMsg(lbResultadosIA.Items.Objects[I]);
    if (Item <> nil) and (Item.Texto <> '') then
      NewH := CalcularAlturaItemIA(Item.Texto)
    else
      NewH := 74;

    CurH := SendMessage(lbResultadosIA.Handle, LB_GETITEMHEIGHT, I, 0);
    if CurH <> NewH then
    begin
      SendMessage(lbResultadosIA.Handle, LB_SETITEMHEIGHT, I, NewH);
      Changed := True;
    end;
  end;
  if Changed then
    lbResultadosIA.Invalidate;
end;

procedure TFormBibliaMens.lbResultadosIAMeasureItem(Control: TWinControl;
  Index: Integer; var Height: Integer);
var
  Item: TItemParagrafoMsg;
begin
  if (Index >= 0) and (Index < lbResultadosIA.Items.Count) then
  begin
    Item := TItemParagrafoMsg(lbResultadosIA.Items.Objects[Index]);
    if (Item <> nil) and (Item.Texto <> '') then
    begin
      Height := CalcularAlturaItemIA(Item.Texto);
      Exit;
    end;
  end;
  Height := 74;
end;

procedure TFormBibliaMens.lbResultadosIADrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TItemParagrafoMsg;
  CardR, BarR, BadgeR, TxtR, ActionR, HeaderR: TRect;
  Sel: Boolean;
  BadgeStr, HeaderStr: string;
begin
  C := lbResultadosIA.Canvas;
  C.Brush.Color := RGB(241, 245, 249);
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  if (Index < 0) or (Index >= lbResultadosIA.Items.Count) then Exit;
  Item := TItemParagrafoMsg(lbResultadosIA.Items.Objects[Index]);
  if Item = nil then Exit;

  Sel := odSelected in State;
  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 3, Rect.Right - 10, Rect.Bottom - 3);

  if Sel then
    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)
  else if lbResultadosIA.HotIndex = Index then
    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)
  else
    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(203, 213, 225), 1);

  // Barra lateral esquerda dourada / ambar
  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 4, CardR.Left + 7, CardR.Bottom - 4);
  C.Brush.Color := RGB(217, 119, 6);
  C.FillRect(BarR);

  // Badge dourado do paragrafo alvo
  BadgeStr := #167' ' + IntToStr(Item.NumParagrafo) + ' [ALVO IA]';
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  BadgeR := Classes.Rect(CardR.Left + 14, CardR.Top + 6,
    CardR.Left + 28 + C.TextWidth(BadgeStr), CardR.Top + 24);
  DrawSmoothRoundRect(C, BadgeR, 5, RGB(217, 119, 6), RGB(217, 119, 6), 1);
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Pill no canto direito
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  ActionR := Classes.Rect(CardR.Right - 140, CardR.Top + 6, CardR.Right - 10, CardR.Top + 24);
  DrawSmoothRoundRect(C, ActionR, 4, RGB(241, 245, 249), RGB(203, 213, 225), 1);
  C.Font.Color := RGB(71, 85, 105);
  DrawText(C.Handle, PChar('Duplo-clique: abrir '#167), -1, ActionR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Titulo da mensagem delimitado para nao colidir com o pill
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(33, 61, 138);
  HeaderR := Classes.Rect(BadgeR.Right + 10, CardR.Top + 6, ActionR.Left - 8, CardR.Top + 24);
  HeaderStr := Format('%s  (%s)  '#149'  %s', [Item.TituloMensagem, Item.DataFormatada, Item.LocalSermao]);
  DrawText(C.Handle, PChar(HeaderStr), Length(HeaderStr), HeaderR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  // Texto do trecho completo - altura dinamica ajustada sem cortes
  TxtR := Classes.Rect(CardR.Left + 14, CardR.Top + 30, CardR.Right - 14, CardR.Bottom - 6);
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [];
  C.Font.Color := RGB(51, 65, 85);
  DrawText(C.Handle, PChar(Item.Texto), Length(Item.Texto), TxtR, DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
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
  if (pgcBibliaMens <> nil) and (pgcBibliaMens.ActivePage = tsEstudo) and (FEstudoAtivoID > 0) then
  begin
    if AgendaAdicionarItem('MENSAGEM', Trim(FEstudoAtivoTitulo), 'Estudo / Roteiro',
         FEstudoAtivoID, 'ESTUDO:' + IntToStr(FEstudoAtivoID)) > 0 then
      WebSucesso('Estudo "' + Trim(FEstudoAtivoTitulo) + '" adicionado '#224' Agenda do Culto!');
    Exit;
  end;

  if Trim(FPreviewTexto) = '' then
  begin
    WebAlerta('Selecione um vers'#237'culo, cita'#231#227'o ou estudo no Preview antes de adicionar '#224' Agenda do Culto.',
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

procedure TFormBibliaMens.AbrirEstudoPorID(AIdEstudo: Integer; AProjetar: Boolean);
var
  I: Integer;
  Item: TItemEstudoCab;
begin
  if (tabBarBibliaMens <> nil) and (tsEstudo <> nil) then
    tabBarBibliaMens.ActivateTab(tsEstudo.PageIndex)
  else if (pgcBibliaMens <> nil) and (tsEstudo <> nil) then
    pgcBibliaMens.ActivePage := tsEstudo;

  if AIdEstudo <= 0 then Exit;
  if lbEstudos = nil then Exit;

  for I := 0 to lbEstudos.Items.Count - 1 do
  begin
    Item := TItemEstudoCab(lbEstudos.Items.Objects[I]);
    if (Item <> nil) and (Item.IDEstudo = AIdEstudo) then
    begin
      lbEstudos.ItemIndex := I;
      lbEstudosClick(Self);
      if (lbItensEstudo <> nil) and (lbItensEstudo.Items.Count > 0) then
      begin
        if lbItensEstudo.ItemIndex < 0 then
          lbItensEstudo.ItemIndex := 0;
        SincronizarPreviewDaAbaAtiva;
        if AProjetar and (Trim(FPreviewTexto) <> '') then
          ProjetarPreviewAtual(False);
      end;
      Break;
    end;
  end;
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
procedure TFormBibliaMens.btnEscondeProjetorClick(Sender: TObject);
begin
  if pos('ESCONDER', UpperCase(btnEscondeProjetor.Caption)) > 0 then
  begin
    pnlStudioDeck.Hide;
    btnEscondeProjetor.Caption := 'Mostrar Projetor';
    btnEscondeProjetor.IconKind := wikArrowDown;
  end
  else
  begin
    pnlStudioDeck.Show;
    btnEscondeProjetor.Caption := 'Esconder Projetor';
    btnEscondeProjetor.IconKind := wikArrowUp;
    AjustarLayoutStudio;
  end;
end;

initialization

finalization
  if G_WmbDaemon <> nil then
  begin
    G_WmbDaemon.Finalizar;
    FreeAndNil(G_WmbDaemon);
  end;

end.
