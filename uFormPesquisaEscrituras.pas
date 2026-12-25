unit uFormPesquisaEscrituras;

{ Pesquisa nas Escrituras: modulo separado da Projecao (uFormBibliaMens).

  - Uma caixa so entende referencia (Jo 3:16), "frase exata", palavras ou uma
    pergunta para a IA (modo Auto), com Fonte Mensagens / Biblia / Ambas.
  - Resultados de Biblia e Mensagem numa lista unica; leitor com contexto a
    direita (paragrafos/versiculos vizinhos).
  - Acoes: Enviar ao Preview e Projetar ao vivo (na Projecao), + Agenda do
    Culto, + Estudo ativo, abrir o sermao/capitulo na Projecao, selecao de
    paragrafos e copiar.
  - A aba Estudos (montagem dos estudos) veio da Projecao sem mudar a regra.
  - Pode sair da aba e virar janela solta (ex.: no segundo monitor). }

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, IB_Components, IB_Access,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput, uWebTabBar, uWebListBox,
  uEscriturasComum;

const
  TITULO_ABA_PESQUISA = 'Pesquisa nas Escrituras';

type
  TFontePesquisa = (fpMensagens, fpBiblia, fpAmbas);
  TModoPesquisa = (mpAuto, mpPalavras, mpFrase, mpIA);
  TContagens = array of Integer;

  TFormPesquisaEscrituras = class(TForm)
    pnlTopo: TWebPanel;
    lblTitulo: TWebLabel;
    lblSubtitulo: TWebLabel;
    btnJanela: TWebButton;
    btnIrProjecao: TWebButton;
    edtConsulta: TWebEdit;
    btnPesquisar: TWebButton;
    lblFonte: TWebLabel;
    btnFonteMsg: TWebButton;
    btnFonteBib: TWebButton;
    btnFonteAmbas: TWebButton;
    lblModo: TWebLabel;
    btnModoAuto: TWebButton;
    btnModoPalavras: TWebButton;
    btnModoFrase: TWebButton;
    btnModoIA: TWebButton;
    lblDica: TWebLabel;
    tabBarPesquisa: TWebTabBar;
    pgcPesquisa: TPageControl;
    tsResultados: TTabSheet;
    pnlFiltros: TWebPanel;
    lblFiltrosHeader: TWebLabel;
    lblPeriodo: TWebLabel;
    cboAnoIni: TWebComboBox;
    lblAte: TWebLabel;
    cboAnoFim: TWebComboBox;
    lblEscopoBib: TWebLabel;
    cboEscopoBib: TWebComboBox;
    lblCombinar: TWebLabel;
    btnCombTodas: TWebButton;
    btnCombQualquer: TWebButton;
    lblOrdem: TWebLabel;
    cboOrdem: TWebComboBox;
    lblEstudoHeader: TWebLabel;
    lblEstudoAtivo: TWebLabel;
    btnVerEstudos: TWebButton;
    lblRecentes: TWebLabel;
    lbRecentes: TWebListBox;
    pnlLeitor: TWebPanel;
    pnlLeitorTopo: TWebPanel;
    lblLeitorTitulo: TWebLabel;
    lblLeitorSub: TWebLabel;
    btnLeitorAnt: TWebButton;
    btnLeitorProx: TWebButton;
    lbLeitor: TWebListBox;
    pnlLeitorAcoes: TWebPanel;
    btnEnviarPreview: TWebButton;
    btnProjetarVivo: TWebButton;
    btnAddAgenda: TWebButton;
    btnAddEstudo: TWebButton;
    btnAbrirNaProjecao: TWebButton;
    btnSelecaoPar: TWebButton;
    btnCopiar: TWebButton;
    pnlCentro: TWebPanel;
    pnlResumoIA: TWebPanel;
    lblResumoIATitulo: TWebLabel;
    lblResumoIA: TWebLabel;
    pnlStatus: TWebPanel;
    lblStatus: TWebLabel;
    lbResultados: TWebListBox;
    tsEstudos: TTabSheet;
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
    btnEstudoAddAgenda: TWebButton;
    btnEstudoAddComentario: TWebButton;
    btnEstudoEditarNota: TWebButton;
    btnEstudoSubirItem: TWebButton;
    btnEstudoDescerItem: TWebButton;
    btnEstudoRemoverItem: TWebButton;
    btnEstudoExportarRTF: TWebButton;
    btnEstudoProjetarItem: TWebButton;
    lbItensEstudo: TWebListBox;
    dlgSalvarEstudo: TSaveDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure edtConsultaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtConsultaChange(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnFonteClick(Sender: TObject);
    procedure btnModoClick(Sender: TObject);
    procedure btnCombinarClick(Sender: TObject);
    procedure btnJanelaClick(Sender: TObject);
    procedure btnIrProjecaoClick(Sender: TObject);
    procedure btnVerEstudosClick(Sender: TObject);
    procedure lbRecentesClick(Sender: TObject);
    procedure lbResultadosClick(Sender: TObject);
    procedure lbResultadosDblClick(Sender: TObject);
    procedure lbResultadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lbResultadosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbResultadosMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure lbLeitorClick(Sender: TObject);
    procedure lbLeitorDblClick(Sender: TObject);
    procedure lbLeitorKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lbLeitorDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbLeitorMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure btnLeitorAntClick(Sender: TObject);
    procedure btnLeitorProxClick(Sender: TObject);
    procedure btnEnviarPreviewClick(Sender: TObject);
    procedure btnProjetarVivoClick(Sender: TObject);
    procedure btnAddAgendaClick(Sender: TObject);
    procedure btnAddEstudoClick(Sender: TObject);
    procedure btnAbrirNaProjecaoClick(Sender: TObject);
    procedure btnSelecaoParClick(Sender: TObject);
    procedure btnCopiarClick(Sender: TObject);
    procedure tabBarPesquisaTabChange(Sender: TObject);
    { Estudos (movidos da Projecao) }
    procedure lbEstudosClick(Sender: TObject);
    procedure lbEstudosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure btnNovoEstudoClick(Sender: TObject);
    procedure btnRenomearEstudoClick(Sender: TObject);
    procedure btnExcluirEstudoClick(Sender: TObject);
    procedure lbItensEstudoClick(Sender: TObject);
    procedure lbItensEstudoDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbItensEstudoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnEstudoAddAgendaClick(Sender: TObject);
    procedure btnEstudoAddComentarioClick(Sender: TObject);
    procedure btnEstudoEditarNotaClick(Sender: TObject);
    procedure btnEstudoSubirItemClick(Sender: TObject);
    procedure btnEstudoDescerItemClick(Sender: TObject);
    procedure btnEstudoRemoverItemClick(Sender: TObject);
    procedure btnEstudoExportarRTFClick(Sender: TObject);
    procedure btnEstudoProjetarItemClick(Sender: TObject);
  private
    FInicializado: Boolean;
    FResultados: TList;      { TItemBuscaBiblia / TItemParagrafoMsg / TItemGrupoPesquisa }
    FLeitor: TList;          { contexto do item escolhido }
    FLeitorFoco: Integer;    { indice, dentro do leitor, do item que veio da pesquisa }
    FLinhasLeitor: TList;    { linhas da lista: um paragrafo longo ocupa varias (limite de 255 px por linha) }
    FLarguraLinhas: Integer; { largura de texto usada ao montar FLinhasLeitor }
    FPalavras: TStringList;  { palavras marcadas nos cartoes }
    FFonte: TFontePesquisa;
    FModo: TModoPesquisa;
    FCombinarQualquer: Boolean;
    FUltimoResumoIA: string;
    FBuscaIAEmAndamento: Boolean;
    FBuscaIAGeneration: Integer;
    FTermoIA: string;        { pergunta que esta com a IA }
    FSoNoMeio: Boolean;      { a ultima busca so achou pedacos de outras palavras }
    FBiblia: TStringList;    { a Biblia toda: texto pronto para a busca e TItemBuscaBiblia }
    FJanelaIA: HWND;         { recebe a resposta da IA; nao muda ao virar janela solta }
    FTimerDica: TTimer;
    FDesacoplado: Boolean;
    FSheetOrigem: TWinControl;
    FPnlAvisoSolto: TWebPanel;
    FTabEstudosExiste: Integer;
    FListaEstudos: TList;
    FItensEstudoAtivo: TList;
    FEstudoAtivoID: Integer;
    FEstudoAtivoTitulo: string;
    procedure WndIA(var Msg: TMessage);
    procedure TimerDicaTimer(Sender: TObject);
    procedure GarantirInicializacao;
    procedure InicializarCombos;
    procedure CarregarPreferencias;
    procedure SalvarPreferencias;
    procedure AtualizarBotoesFonteModo;
    procedure AtualizarDica;
    function DetectarModo(const ATermo: string): TModoPesquisa;
    procedure ExecutarPesquisa;
    procedure LimparResultados(AManterLeitor: Boolean = False);
    procedure FinalizarListaResultados;
    procedure PesquisarPalavras(const ATermo: string; AModoIdx: Integer);
    procedure CarregarBiblia;
    procedure LimparBiblia;
    function BuscarBiblia(const ATermo: string; AModoIdx: Integer;
      var AContagens: TContagens; AComGrupo: Boolean): Integer;
    function BuscarMensagens(const ATermo: string; AModoIdx: Integer;
      var AContagens: TContagens; AComGrupo: Boolean; out AAnoIni, AAnoFim: Integer): Integer;
    function BuscarMensagensNoIndice(const ATermo: string; AModoIdx: Integer;
      var AContagens: TContagens; AAnoIni, AAnoFim: Integer): Integer;
    function BuscarMensagensNoBanco(const ATermo: string; AModoIdx: Integer;
      var AContagens: TContagens; AAnoIni, AAnoFim: Integer): Integer;
    procedure ObterPeriodo(out AAnoIni, AAnoFim: Integer);
    procedure MostrarCapitulo(ALivroID, ACapitulo, AVersiculo: Integer);
    procedure IniciarPesquisaIA(const ATermo: string);
    procedure CancelarBuscaIA;
    procedure ProcessarResultadoIA(const AJsonStr, AErroMsg: string; AParcial: Boolean);
    procedure MostrarResumoIA(const ATitulo, ATexto: string);
    procedure AjustarPainelResumo;
    procedure OcultarResumoIA;
    procedure DefinirStatus(const ATexto: string);
    function ItemResultado(AIndex: Integer): TObject;
    function ItemEmFoco: TObject;
    procedure SelecionarPrimeiroResultado;
    procedure CarregarLeitor(AItem: TObject);
    procedure CarregarContextoMensagem(AModelo: TItemParagrafoMsg; ANumPar: Integer);
    procedure CarregarContextoBiblia(AModelo: TItemBuscaBiblia; AVersiculo: Integer);
    procedure AtualizarCabecalhoLeitor;
    procedure AtualizarBotoesAcao;
    procedure RecalcularAlturas(ALista: TWebListBox);
    function AlturaResultado(AObj: TObject): Integer;
    function LarguraTextoLeitor: Integer;
    function AlturaLinhaLeitor(AIndex: Integer): Integer;
    procedure LimparLinhasLeitor;
    procedure MontarLinhasLeitor;
    function PrimeiraLinhaLeitor(AIndiceItem: Integer): Integer;
    procedure PosicionarLeitorNoFoco;
    function TrechoCard(const ATexto: string): string;
    procedure RegistrarRecente(const ATermo: string);
    procedure EnviarAoPreview(AItem: TObject; AProjetar: Boolean);
    procedure AbrirFormSelecaoParagrafos(const AMsgId: Integer;
      const ACodigo, ATitulo, AData, ALocal: string;
      const AParFoco: Integer; const AResumo: string);
    procedure VoltarParaEstaAba;
    procedure Desacoplar;
    procedure Acoplar;
    procedure SalvarPosicaoJanela;
    procedure AtualizarEstudoAtivoInfo;
    procedure NotificarAgendaAlterada;
    function TabelaEstudosExiste: Boolean;
    procedure CarregarListaEstudos;
    procedure CarregarItensEstudo(AIDEstudo: Integer);
    procedure EnviarItemEstudo(AProjetar: Boolean);
  public
    { Abre a pesquisa ja com um termo (ex.: vindo da busca rapida da Projecao). }
    procedure PesquisarTexto(const ATexto: string; AFonte: TFontePesquisa);
    procedure FocarConsulta;
    procedure MostrarEstudos;
    procedure AbrirEstudoPorID(AIdEstudo: Integer; AProjetarPrimeiro: Boolean = False);
    procedure RecarregarEstudos;
    procedure AdicionarItemAoEstudoAtivo(const ATipo, ARef, ASubtitulo, ACodOrigem: string;
      ANumPar, AIDLivro, ACap, AVers: Integer; const ATexto: string; AExibirConfirmacao: Boolean);
    property EstudoAtivoID: Integer read FEstudoAtivoID;
    property EstudoAtivoTitulo: string read FEstudoAtivoTitulo;
  end;

var
  FormPesquisaEscrituras: TFormPesquisaEscrituras = nil;

{ Abre (ou traz para frente) a Pesquisa como aba do sistema, ou a janela
  solta quando ela estiver fora da aba. }
function AbrirPesquisaEscrituras: TFormPesquisaEscrituras;
{ Devolve a Pesquisa criando a aba se preciso; com AVoltarParaProjecao o foco
  volta para a Projecao (uso pelos botoes da Projecao). }
function ObterPesquisaEscrituras(AVoltarParaProjecao: Boolean): TFormPesquisaEscrituras;

implementation

uses
  Math, StrUtils, Clipbrd, IniFiles, ShellAPI, udmDados, uAbas, uWebDialog, uTextoUtils,
  uWmbPesquisaCliente, uFormBibliaMens, uFormAgendaCulto, uFormSelecaoParagrafosMsg,
  uAtualizaRelease;

const
  { escopo da Biblia no combo: 0 = toda; 1..66 = livro; testamentos fora dessa faixa }
  ESCOPO_VT = 9001;
  ESCOPO_NT = 9002;
  FONTE_LEITOR = 10;
  LEITOR_TOPO_1A = 32;   { espaco do selo (v. / paragrafo) na primeira linha }
  LEITOR_TOPO_CONT = 0;  { continuacao: as linhas seguem no mesmo passo }
  LEITOR_BASE = 10;
  LEITOR_ALTURA_MAX = 255; { a ListBox guarda a altura num byte }

type
  { Uma linha da lista do leitor: o paragrafo (ou versiculo) inteiro ou um pedaco dele }
  TLinhaLeitor = class
    Item: TObject;
    Texto: string;
    AlturaTexto: Integer;   { medida ao quebrar o paragrafo }
    Primeira, Ultima: Boolean;
  end;

{$R *.dfm}

const
  MAX_EXIBIDOS = 600;           { por fonte, como era nas abas antigas }
  MAX_CHARS_CARD = 330;
  ALTURA_MOTIVO = 19;           { linha do cartao com o motivo dado pela IA }
  CONTEXTO_PAR = 2;             { paragrafos antes e depois no leitor }
  CONTEXTO_VERS = 3;            { versiculos antes e depois no leitor }
  MAX_RECENTES = 12;
  SECAO_INI = 'PesquisaEscrituras';
  ANO_MIN_WMB = 1947;
  ANO_MAX_WMB = 1965;

  CLR_FUNDO_LISTA = $00F9F5F1;  { RGB(241,245,249) }

type
  { Cabecalho de grupo na lista (Fonte = Ambas e respostas da IA) }
  TItemGrupoPesquisa = class
  public
    Titulo: string;
    Qtd: Integer;
    Total: Integer;
  end;

  { Paragrafo vindo da pesquisa com IA (desenhado com selo proprio) }
  TItemParagrafoIA = class(TItemParagrafoMsg)
  public
    Nota: Integer;     { 3 = responde a pergunta, 2 = trata do mesmo assunto, 0 = busca local }
    Posicao: Integer;  { numero citado no resumo, como [3]; 0 = busca local }
    Motivo: string;    { por que o trecho responde a pergunta }
  end;

function CaminhoIni: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
end;

{ Motor de pesquisa das Mensagens (Python); vazio se nao estiver instalado }
function CaminhoMotor: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'gemini_wmb_search.py';
  if not FileExists(Result) then
    Result := ExtractFilePath(ParamStr(0)) + 'SCRIPTS\gemini_wmb_search.py';
  if not FileExists(Result) then
    Result := '';
end;

function SemAcentoMaiusculo(const S: string): string;
begin
  Result := UpperCase(uTextoUtils.RemoverAcentos(S));
end;

{ ------------------------------------------------------------------ }
{ Ponte com a Projecao                                               }
{ ------------------------------------------------------------------ }

{ Devolve a Projecao; abre a aba se ainda nao existir. Com AMostrar = False a
  aba e criada em segundo plano e o foco volta para a Pesquisa. }
function ObterProjecao(AMostrar: Boolean; AVoltarPara: TFormPesquisaEscrituras): TFormBibliaMens;
var
  Frm: TForm;
begin
  Result := FormBibliaMens;
  if (Result <> nil) and (not AMostrar) then Exit;
  if GerenciadorAbas = nil then Exit;
  GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
  if Frm is TFormBibliaMens then
    Result := TFormBibliaMens(Frm);
  if AMostrar then
  begin
    if (Application.MainForm <> nil) and (AVoltarPara <> nil) and AVoltarPara.FDesacoplado then
      Application.MainForm.BringToFront;
  end
  else if AVoltarPara <> nil then
    AVoltarPara.VoltarParaEstaAba;
end;

function AbrirPesquisaEscrituras: TFormPesquisaEscrituras;
var
  Frm: TForm;
begin
  Result := FormPesquisaEscrituras;
  if (Result <> nil) and Result.FDesacoplado then
  begin
    if Result.WindowState = wsMinimized then
      Result.WindowState := wsNormal;
    Result.BringToFront;
    Exit;
  end;
  if GerenciadorAbas = nil then Exit;
  GerenciadorAbas.AbrirAba(TFormPesquisaEscrituras, TITULO_ABA_PESQUISA, Frm);
  if Frm is TFormPesquisaEscrituras then
    Result := TFormPesquisaEscrituras(Frm);
end;

function ObterPesquisaEscrituras(AVoltarParaProjecao: Boolean): TFormPesquisaEscrituras;
begin
  Result := FormPesquisaEscrituras;
  if Result <> nil then Exit;
  Result := AbrirPesquisaEscrituras;
  if (Result <> nil) and AVoltarParaProjecao then
  begin
    Result.GarantirInicializacao;
    ObterProjecao(True, nil);
  end;
end;

procedure TFormPesquisaEscrituras.VoltarParaEstaAba;
var
  Frm: TForm;
begin
  if FDesacoplado then
  begin
    BringToFront;
    Exit;
  end;
  if GerenciadorAbas <> nil then
    GerenciadorAbas.AbrirAba(TFormPesquisaEscrituras, TITULO_ABA_PESQUISA, Frm);
end;

{ ------------------------------------------------------------------ }
{ Ciclo de vida                                                      }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.FormCreate(Sender: TObject);
begin
  FormPesquisaEscrituras := Self;
  FResultados := TList.Create;
  FLeitor := TList.Create;
  FLinhasLeitor := TList.Create;
  FLeitorFoco := -1;
  FPalavras := TStringList.Create;
  FBiblia := TStringList.Create;
  FListaEstudos := TList.Create;
  FItensEstudoAtivo := TList.Create;
  FFonte := fpMensagens;
  FModo := mpAuto;
  FTabEstudosExiste := -1;
  FJanelaIA := Classes.AllocateHWnd(WndIA);
  FTimerDica := TTimer.Create(Self);
  FTimerDica.Enabled := False;
  FTimerDica.Interval := 250;
  FTimerDica.OnTimer := TimerDicaTimer;
  lbResultados.DoubleBuffered := True;
  lbLeitor.DoubleBuffered := True;
  lbRecentes.DoubleBuffered := True;
  lbEstudos.DoubleBuffered := True;
  lbItensEstudo.DoubleBuffered := True;
  pnlResumoIA.Visible := False;
  CarregarPreferencias;
  AtualizarBotoesFonteModo;
  AtualizarBotoesAcao;
end;

procedure TFormPesquisaEscrituras.FormDestroy(Sender: TObject);
begin
  CancelarBuscaIA;
  FBuscaIAGeneration := -1;
  if FTimerDica <> nil then
    FTimerDica.Enabled := False;
  if FDesacoplado then
    SalvarPosicaoJanela;
  SalvarPreferencias;
  if FJanelaIA <> 0 then
  begin
    Classes.DeallocateHWnd(FJanelaIA);
    FJanelaIA := 0;
  end;
  LimparListaObjetos(FResultados);
  FResultados.Free;
  LimparListaObjetos(FLeitor);
  FLeitor.Free;
  LimparListaObjetos(FLinhasLeitor);
  FLinhasLeitor.Free;
  FPalavras.Free;
  LimparBiblia;
  FBiblia.Free;
  LimparListaObjetos(FListaEstudos);
  FListaEstudos.Free;
  LimparListaObjetos(FItensEstudoAtivo);
  FItensEstudoAtivo.Free;
  if FormPesquisaEscrituras = Self then
    FormPesquisaEscrituras := nil;
end;

procedure TFormPesquisaEscrituras.FormShow(Sender: TObject);
begin
  GarantirInicializacao;
  if tabBarPesquisa <> nil then
    tabBarPesquisa.SyncTabs;
  FocarConsulta;
end;

procedure TFormPesquisaEscrituras.GarantirInicializacao;
begin
  if FInicializado then Exit;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  FInicializado := True;
  InicializarCombos;
  CarregarListaEstudos;
  AtualizarEstudoAtivoInfo;
  ObterWmbDaemon.Aquecer(CaminhoMotor);
end;

procedure TFormPesquisaEscrituras.InicializarCombos;
var
  qrTmp: TIB_Query;
  Y: Integer;
begin
  cboEscopoBib.Items.Clear;
  cboEscopoBib.Items.AddObject('Toda a B'#237'blia (66 livros)', TObject(0));
  { -1 seria CB_ERR: o VCL levanta erro ao copiar os itens quando o handle e
    recriado (Pesquisa solta em janela) }
  cboEscopoBib.Items.AddObject('Velho Testamento', TObject(ESCOPO_VT));
  cboEscopoBib.Items.AddObject('Novo Testamento', TObject(ESCOPO_NT));
  qrTmp := TIB_Query.Create(nil);
  try
    qrTmp.IB_Connection := dmDados.cnMestre;
    qrTmp.IB_Transaction := dmDados.IB_Transaction1;
    qrTmp.SQL.Text := 'SELECT ID_LIVRO, NOME, ABREVIACAO FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';
    qrTmp.Open;
    while not qrTmp.Eof do
    begin
      cboEscopoBib.Items.AddObject(
        Format('%s (%s)', [qrTmp.FieldByName('NOME').AsString, qrTmp.FieldByName('ABREVIACAO').AsString]),
        TObject(qrTmp.FieldByName('ID_LIVRO').AsInteger));
      qrTmp.Next;
    end;
    qrTmp.Close;
  finally
    qrTmp.Free;
  end;
  cboEscopoBib.ItemIndex := 0;

  cboAnoIni.Items.Clear;
  cboAnoFim.Items.Clear;
  for Y := ANO_MIN_WMB to ANO_MAX_WMB do
  begin
    cboAnoIni.Items.AddObject(IntToStr(Y), TObject(Y));
    cboAnoFim.Items.AddObject(IntToStr(Y), TObject(Y));
  end;
  cboAnoIni.ItemIndex := 0;
  cboAnoFim.ItemIndex := cboAnoFim.Items.Count - 1;

  cboOrdem.Items.Clear;
  cboOrdem.Items.Add('Data crescente');
  cboOrdem.Items.Add('Data decrescente');
  cboOrdem.Items.Add('T'#237'tulo A-Z');
  cboOrdem.ItemIndex := 0;
end;

procedure TFormPesquisaEscrituras.CarregarPreferencias;
var
  Ini: TIniFile;
  I: Integer;
  S: string;
begin
  Ini := TIniFile.Create(CaminhoIni);
  try
    FFonte := TFontePesquisa(EnsureRange(Ini.ReadInteger(SECAO_INI, 'Fonte', Ord(fpMensagens)),
      Ord(Low(TFontePesquisa)), Ord(High(TFontePesquisa))));
    FModo := TModoPesquisa(EnsureRange(Ini.ReadInteger(SECAO_INI, 'Modo', Ord(mpAuto)),
      Ord(Low(TModoPesquisa)), Ord(High(TModoPesquisa))));
    FCombinarQualquer := Ini.ReadBool(SECAO_INI, 'CombinarQualquer', False);
    lbRecentes.Items.Clear;
    for I := 0 to MAX_RECENTES - 1 do
    begin
      S := Trim(Ini.ReadString(SECAO_INI, 'Recente' + IntToStr(I), ''));
      if S <> '' then
        lbRecentes.Items.Add(S);
    end;
  finally
    Ini.Free;
  end;
end;

procedure TFormPesquisaEscrituras.SalvarPreferencias;
var
  Ini: TIniFile;
  I: Integer;
begin
  try
    Ini := TIniFile.Create(CaminhoIni);
    try
      Ini.WriteInteger(SECAO_INI, 'Fonte', Ord(FFonte));
      Ini.WriteInteger(SECAO_INI, 'Modo', Ord(FModo));
      Ini.WriteBool(SECAO_INI, 'CombinarQualquer', FCombinarQualquer);
      for I := 0 to MAX_RECENTES - 1 do
        if I < lbRecentes.Items.Count then
          Ini.WriteString(SECAO_INI, 'Recente' + IntToStr(I), lbRecentes.Items[I])
        else
          Ini.DeleteKey(SECAO_INI, 'Recente' + IntToStr(I));
    finally
      Ini.Free;
    end;
  except
    { preferencia nao salva nao deve impedir o fechamento }
  end;
end;

procedure TFormPesquisaEscrituras.FormResize(Sender: TObject);
var
  W: Integer;
begin
  if (pnlTopo = nil) or (edtConsulta = nil) then Exit;
  { Linha da consulta: a caixa cresce; Fonte e Modo ficam a direita }
  W := pnlTopo.ClientWidth;
  btnModoIA.Left := W - 16 - btnModoIA.Width;
  btnModoFrase.Left := btnModoIA.Left - 4 - btnModoFrase.Width;
  btnModoPalavras.Left := btnModoFrase.Left - 4 - btnModoPalavras.Width;
  btnModoAuto.Left := btnModoPalavras.Left - 4 - btnModoAuto.Width;
  lblModo.Left := btnModoAuto.Left;
  btnFonteAmbas.Left := btnModoAuto.Left - 16 - btnFonteAmbas.Width;
  btnFonteBib.Left := btnFonteAmbas.Left - 4 - btnFonteBib.Width;
  btnFonteMsg.Left := btnFonteBib.Left - 4 - btnFonteMsg.Width;
  lblFonte.Left := btnFonteMsg.Left;
  btnPesquisar.Left := btnFonteMsg.Left - 16 - btnPesquisar.Width;
  edtConsulta.Width := Max(220, btnPesquisar.Left - 10 - edtConsulta.Left);
  lblDica.Width := edtConsulta.Width;
  btnIrProjecao.Left := W - 16 - btnIrProjecao.Width;
  btnJanela.Left := btnIrProjecao.Left - 8 - btnJanela.Width;
  lblSubtitulo.Width := Max(100, btnJanela.Left - 12 - lblSubtitulo.Left);
  { Leitor ocupa ~34% em telas largas, minimo 340 }
  if tsResultados.ClientWidth > 0 then
    pnlLeitor.Width := EnsureRange(tsResultados.ClientWidth * 34 div 100, 340, 520);
  if pnlResumoIA.Visible then
    AjustarPainelResumo;
  RecalcularAlturas(lbResultados);
  RecalcularAlturas(lbLeitor);
end;

procedure TFormPesquisaEscrituras.FocarConsulta;
begin
  if (pgcPesquisa <> nil) and (pgcPesquisa.ActivePage <> tsResultados) and (tabBarPesquisa <> nil) then
    tabBarPesquisa.ActivateTab(tsResultados.PageIndex);
  if (edtConsulta <> nil) and edtConsulta.CanFocus then
  begin
    edtConsulta.SetFocus;
    edtConsulta.SelectAll;
  end;
end;

procedure TFormPesquisaEscrituras.tabBarPesquisaTabChange(Sender: TObject);
begin
  if pgcPesquisa.ActivePage = tsEstudos then
    AtualizarEstudoAtivoInfo;
end;

procedure TFormPesquisaEscrituras.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_F3) or ((ssCtrl in Shift) and (Key = Ord('L'))) then
  begin
    Key := 0;
    FocarConsulta;
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    if pgcPesquisa.ActivePage = tsEstudos then
      btnEstudoProjetarItemClick(Self)
    else
      btnProjetarVivoClick(Self);
  end
  else if (Key = VK_ESCAPE) and FBuscaIAEmAndamento then
  begin
    Key := 0;
    CancelarBuscaIA;
    OcultarResumoIA;
    if lbResultados.Items.Count > 0 then
      DefinirStatus('Consulta com IA cancelada. Os trechos abaixo vieram da busca local.')
    else
    begin
      lbResultados.EmptyTitle := 'Consulta cancelada';
      lbResultados.EmptySubtitle := 'Tecle Enter para pesquisar de novo.';
      lbResultados.Invalidate;
      DefinirStatus('Consulta com IA cancelada.');
    end;
  end;
end;

procedure TFormPesquisaEscrituras.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  { Fechar a janela solta devolve a Pesquisa para a aba }
  if FDesacoplado then
  begin
    Action := caNone;
    Acoplar;
  end;
end;

{ ------------------------------------------------------------------ }
{ Janela solta                                                       }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.btnJanelaClick(Sender: TObject);
begin
  if FDesacoplado then
    Acoplar
  else
    Desacoplar;
end;

procedure TFormPesquisaEscrituras.Desacoplar;
var
  Ini: TIniFile;
  L, T, W, H: Integer;
  R, RMon: TRect;
  Mon: TMonitor;
  Lbl: TWebLabel;
  Btn: TWebButton;
begin
  if FDesacoplado or (Parent = nil) then Exit;
  FSheetOrigem := Parent;

  { Aviso que fica na aba enquanto a Pesquisa esta solta }
  FPnlAvisoSolto := TWebPanel.Create(nil);
  FPnlAvisoSolto.Parent := FSheetOrigem;
  FPnlAvisoSolto.Align := alClient;
  FPnlAvisoSolto.PanelRole := wprBackground;
  FPnlAvisoSolto.Color := Color;
  Lbl := TWebLabel.Create(FPnlAvisoSolto);
  Lbl.Parent := FPnlAvisoSolto;
  Lbl.LabelStyle := wlsMuted;
  Lbl.Font.Size := 11;
  Lbl.Caption := 'A Pesquisa est'#225' aberta numa janela separada.';
  Lbl.SetBounds(32, 32, 600, 24);
  Btn := TWebButton.Create(FPnlAvisoSolto);
  Btn.Parent := FPnlAvisoSolto;
  Btn.ButtonStyle := wbsPrimary;
  Btn.Caption := 'Trazer de volta para a aba';
  Btn.SetBounds(32, 66, 220, 34);
  Btn.OnClick := btnJanelaClick;

  Mon := Screen.MonitorFromWindow(Handle);
  if Mon <> nil then
    RMon := Mon.WorkareaRect
  else
    RMon := Screen.WorkAreaRect;

  W := Min(1280, RMon.Right - RMon.Left - 80);
  H := Min(860, RMon.Bottom - RMon.Top - 80);
  L := RMon.Left + ((RMon.Right - RMon.Left) - W) div 2;
  T := RMon.Top + ((RMon.Bottom - RMon.Top) - H) div 2;
  { Volta onde estava da ultima vez, se aquele lugar ainda existir }
  Ini := TIniFile.Create(CaminhoIni);
  try
    R := Classes.Rect(Ini.ReadInteger(SECAO_INI, 'JanelaL', L), Ini.ReadInteger(SECAO_INI, 'JanelaT', T),
      0, 0);
    R.Right := R.Left + Ini.ReadInteger(SECAO_INI, 'JanelaW', W);
    R.Bottom := R.Top + Ini.ReadInteger(SECAO_INI, 'JanelaH', H);
  finally
    Ini.Free;
  end;
  if (Screen.MonitorFromRect(R, mdNull) <> nil) and (R.Right - R.Left >= 640) and (R.Bottom - R.Top >= 420) then
  begin
    L := R.Left; T := R.Top; W := R.Right - R.Left; H := R.Bottom - R.Top;
  end;

  try
    Visible := False;
    Parent := nil;
    Align := alNone;
    BorderStyle := bsSizeable;
    Caption := TITULO_ABA_PESQUISA + ' - Letras Utility';
    SetBounds(L, T, W, H);
  except
    { nao deixa a aba coberta pelo aviso nem o estado pela metade }
    FreeAndNil(FPnlAvisoSolto);
    if Parent = nil then
    begin
      BorderStyle := bsNone;
      Parent := FSheetOrigem;
      Align := alClient;
    end;
    Visible := True;
    raise;
  end;
  FDesacoplado := True;
  btnJanela.Caption := 'Voltar para a aba';
  btnJanela.IconKind := wikArrowLeft;
  Visible := True;
  FormResize(Self);
  FocarConsulta;
end;

procedure TFormPesquisaEscrituras.Acoplar;
begin
  if not FDesacoplado then Exit;
  SalvarPosicaoJanela;
  Visible := False;
  BorderStyle := bsNone;
  Parent := FSheetOrigem;
  Align := alClient;
  FreeAndNil(FPnlAvisoSolto);
  FDesacoplado := False;
  btnJanela.Caption := 'Abrir em janela';
  btnJanela.IconKind := wikLayers;
  Visible := True;
  VoltarParaEstaAba;
  FormResize(Self);
end;

procedure TFormPesquisaEscrituras.SalvarPosicaoJanela;
var
  Ini: TIniFile;
begin
  if (not FDesacoplado) or (Parent <> nil) or (WindowState <> wsNormal) then Exit;
  try
    Ini := TIniFile.Create(CaminhoIni);
    try
      Ini.WriteInteger(SECAO_INI, 'JanelaL', Left);
      Ini.WriteInteger(SECAO_INI, 'JanelaT', Top);
      Ini.WriteInteger(SECAO_INI, 'JanelaW', Width);
      Ini.WriteInteger(SECAO_INI, 'JanelaH', Height);
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure TFormPesquisaEscrituras.btnIrProjecaoClick(Sender: TObject);
begin
  ObterProjecao(True, Self);
end;

{ ------------------------------------------------------------------ }
{ Fonte, modo e dica                                                 }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.AtualizarBotoesFonteModo;

  procedure Marcar(ABtn: TWebButton; AAtivo: Boolean);
  begin
    if AAtivo then
      ABtn.ButtonStyle := wbsPrimary
    else
      ABtn.ButtonStyle := wbsSecondary;
  end;

begin
  Marcar(btnFonteMsg, FFonte = fpMensagens);
  Marcar(btnFonteBib, FFonte = fpBiblia);
  Marcar(btnFonteAmbas, FFonte = fpAmbas);
  Marcar(btnModoAuto, FModo = mpAuto);
  Marcar(btnModoPalavras, FModo = mpPalavras);
  Marcar(btnModoFrase, FModo = mpFrase);
  Marcar(btnModoIA, FModo = mpIA);
  Marcar(btnCombTodas, not FCombinarQualquer);
  Marcar(btnCombQualquer, FCombinarQualquer);
  lblPeriodo.Enabled := FFonte <> fpBiblia;
  cboAnoIni.Enabled := FFonte <> fpBiblia;
  cboAnoFim.Enabled := FFonte <> fpBiblia;
  cboOrdem.Enabled := FFonte <> fpBiblia;
  lblEscopoBib.Enabled := FFonte <> fpMensagens;
  cboEscopoBib.Enabled := FFonte <> fpMensagens;
  btnModoIA.Enabled := FFonte <> fpBiblia;
end;

procedure TFormPesquisaEscrituras.btnFonteClick(Sender: TObject);
begin
  if Sender = btnFonteBib then
    FFonte := fpBiblia
  else if Sender = btnFonteAmbas then
    FFonte := fpAmbas
  else
    FFonte := fpMensagens;
  if (FFonte = fpBiblia) and (FModo = mpIA) then
    FModo := mpAuto;
  AtualizarBotoesFonteModo;
  AtualizarDica;
end;

procedure TFormPesquisaEscrituras.btnModoClick(Sender: TObject);
begin
  if Sender = btnModoPalavras then
    FModo := mpPalavras
  else if Sender = btnModoFrase then
    FModo := mpFrase
  else if Sender = btnModoIA then
    FModo := mpIA
  else
    FModo := mpAuto;
  AtualizarBotoesFonteModo;
  AtualizarDica;
end;

procedure TFormPesquisaEscrituras.btnCombinarClick(Sender: TObject);
begin
  FCombinarQualquer := Sender = btnCombQualquer;
  AtualizarBotoesFonteModo;
  AtualizarDica;
end;

function TFormPesquisaEscrituras.DetectarModo(const ATermo: string): TModoPesquisa;
const
  INTERROGATIVOS: array[0..13] of string = (
    'O QUE ', 'QUE ', 'ONDE ', 'QUANDO ', 'COMO ', 'POR QUE ', 'PORQUE ',
    'QUAL ', 'QUAIS ', 'QUEM ', 'QUANTO ', 'QUANTOS ', 'QUANTAS ', 'EM QUE ');
var
  S, N: string;
  Pal: TStringList;
  I: Integer;
begin
  S := Trim(ATermo);
  Result := mpPalavras;
  if S = '' then Exit;
  if (Length(S) >= 3) and (S[1] = '"') and (S[Length(S)] = '"') then
  begin
    Result := mpFrase;
    Exit;
  end;
  if FFonte = fpBiblia then Exit;
  if S[Length(S)] = '?' then
  begin
    Result := mpIA;
    Exit;
  end;
  N := SemAcentoMaiusculo(S) + ' ';
  for I := Low(INTERROGATIVOS) to High(INTERROGATIVOS) do
    if Pos(INTERROGATIVOS[I], N) = 1 then
    begin
      Result := mpIA;
      Exit;
    end;
  { Descricao longa ("a historia do esquilo que ele caçou") rende mais na IA }
  Pal := TStringList.Create;
  try
    ExtrairPalavrasBusca(S, Pal, False);
    if Pal.Count >= 6 then
      Result := mpIA;
  finally
    Pal.Free;
  end;
end;

procedure TFormPesquisaEscrituras.edtConsultaChange(Sender: TObject);
begin
  FTimerDica.Enabled := False;
  FTimerDica.Enabled := True;
end;

procedure TFormPesquisaEscrituras.TimerDicaTimer(Sender: TObject);
begin
  FTimerDica.Enabled := False;
  AtualizarDica;
end;

procedure TFormPesquisaEscrituras.AtualizarDica;
var
  Termo, Como: string;
  LivroID, Cap, Vers: Integer;
  Modo: TModoPesquisa;
begin
  Termo := Trim(edtConsulta.Text);
  if Termo = '' then
  begin
    lblDica.Caption := 'Exemplos: Jo 3:16  '#149'  "semente da serpente"  '#149 +
      '  esquilos  '#149'  onde o irm'#227'o Branham usou II Reis 2?';
    Exit;
  end;
  if (FModo = mpAuto) and FInicializado and
     TentarInterpretarReferencia(Termo, LivroID, Cap, Vers) then
  begin
    lblDica.Caption := 'Enter: abrir a refer'#234'ncia na B'#237'blia (cap'#237'tulo inteiro, vers'#237'culo em foco)';
    Exit;
  end;
  Modo := FModo;
  if Modo = mpAuto then
    Modo := DetectarModo(Termo);
  case Modo of
    mpFrase: Como := 'frase exata';
    mpIA: Como := 'pergunta para a IA (Mensagens; leva alguns segundos)';
  else
    if FCombinarQualquer then
      Como := 'palavras (qualquer uma delas)'
    else
      Como := 'palavras (todas elas no mesmo trecho)';
  end;
  if FModo = mpAuto then
    lblDica.Caption := 'Enter: pesquisar como ' + Como + '   (modo Auto)'
  else
    lblDica.Caption := 'Enter: pesquisar como ' + Como;
end;

{ ------------------------------------------------------------------ }
{ Pesquisa                                                           }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.edtConsultaKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExecutarPesquisa;
  end
  else if (Key = VK_DOWN) and (lbResultados.Items.Count > 0) then
  begin
    Key := 0;
    lbResultados.SetFocus;
    if lbResultados.ItemIndex < 0 then
      SelecionarPrimeiroResultado;
  end;
end;

procedure TFormPesquisaEscrituras.btnPesquisarClick(Sender: TObject);
begin
  ExecutarPesquisa;
end;

procedure TFormPesquisaEscrituras.PesquisarTexto(const ATexto: string; AFonte: TFontePesquisa);
begin
  FFonte := AFonte;
  AtualizarBotoesFonteModo;
  edtConsulta.Text := ATexto;
  ExecutarPesquisa;
end;

procedure TFormPesquisaEscrituras.lbRecentesClick(Sender: TObject);
begin
  if (lbRecentes.ItemIndex < 0) or (lbRecentes.ItemIndex >= lbRecentes.Items.Count) then Exit;
  edtConsulta.Text := lbRecentes.Items[lbRecentes.ItemIndex];
  ExecutarPesquisa;
end;

procedure TFormPesquisaEscrituras.RegistrarRecente(const ATermo: string);
var
  I: Integer;
begin
  for I := lbRecentes.Items.Count - 1 downto 0 do
    if AnsiSameText(lbRecentes.Items[I], ATermo) then
      lbRecentes.Items.Delete(I);
  lbRecentes.Items.Insert(0, ATermo);
  while lbRecentes.Items.Count > MAX_RECENTES do
    lbRecentes.Items.Delete(lbRecentes.Items.Count - 1);
end;

procedure TFormPesquisaEscrituras.ExecutarPesquisa;
var
  Termo, Frase: string;
  Modo: TModoPesquisa;
  LivroID, Cap, Vers: Integer;
begin
  Termo := Trim(edtConsulta.Text);
  if Termo = '' then
  begin
    FocarConsulta;
    Exit;
  end;
  GarantirInicializacao;
  if not FInicializado then
  begin
    WebAlerta('O banco de dados n'#227'o est'#225' conectado.', TITULO_ABA_PESQUISA);
    Exit;
  end;
  if (pgcPesquisa.ActivePage <> tsResultados) and (tabBarPesquisa <> nil) then
    tabBarPesquisa.ActivateTab(tsResultados.PageIndex);
  RegistrarRecente(Termo);

  { 1. Referencia biblica: capitulo inteiro com o versiculo em foco }
  if (FModo = mpAuto) and TentarInterpretarReferencia(Termo, LivroID, Cap, Vers) then
  begin
    CancelarBuscaIA;
    OcultarResumoIA;
    MostrarCapitulo(LivroID, Cap, Vers);
    Exit;
  end;

  Modo := FModo;
  if Modo = mpAuto then
    Modo := DetectarModo(Termo);
  if (Modo = mpIA) and (FFonte = fpBiblia) then
    Modo := mpPalavras;

  { Enter repetido na mesma pergunta nao recomeca a consulta que ja esta com a IA }
  if (Modo = mpIA) and FBuscaIAEmAndamento and AnsiSameText(Termo, FTermoIA) then
    Exit;
  CancelarBuscaIA;

  case Modo of
    mpIA:
      IniciarPesquisaIA(Termo);
    mpFrase:
      begin
        Frase := Termo;
        if (Length(Frase) >= 2) and (Frase[1] = '"') and (Frase[Length(Frase)] = '"') then
          Frase := Trim(Copy(Frase, 2, Length(Frase) - 2));
        OcultarResumoIA;
        PesquisarPalavras(Frase, 1);
      end;
  else
    OcultarResumoIA;
    if FCombinarQualquer then
      PesquisarPalavras(Termo, 2)
    else
      PesquisarPalavras(Termo, 0);
  end;
end;

procedure TFormPesquisaEscrituras.LimparResultados(AManterLeitor: Boolean);
begin
  lbResultados.Items.Clear;
  LimparListaObjetos(FResultados);
  if AManterLeitor then Exit;
  LimparLinhasLeitor;
  LimparListaObjetos(FLeitor);
  FLeitorFoco := -1;
  AtualizarCabecalhoLeitor;
  AtualizarBotoesAcao;
end;

procedure TFormPesquisaEscrituras.ObterPeriodo(out AAnoIni, AAnoFim: Integer);
var
  Tmp: Integer;
begin
  AAnoIni := ANO_MIN_WMB;
  AAnoFim := ANO_MAX_WMB;
  if cboAnoIni.ItemIndex >= 0 then
    AAnoIni := Integer(cboAnoIni.Items.Objects[cboAnoIni.ItemIndex]);
  if cboAnoFim.ItemIndex >= 0 then
    AAnoFim := Integer(cboAnoFim.Items.Objects[cboAnoFim.ItemIndex]);
  if AAnoIni > AAnoFim then
  begin
    Tmp := AAnoIni;
    AAnoIni := AAnoFim;
    AAnoFim := Tmp;
  end;
end;

procedure TFormPesquisaEscrituras.PesquisarPalavras(const ATermo: string; AModoIdx: Integer);
const
  SO_NO_MEIO: array[Boolean] of string = ('', ', s'#243' como parte de outras palavras');
var
  Contagens: TContagens;
  NBib, NMsg, AnoIni, AnoFim, I: Integer;
  Resumo, Partes, AvisoBib, AvisoMsg: string;
begin
  if Trim(ATermo) = '' then Exit;
  ExtrairPalavrasBusca(ATermo, FPalavras);
  SetLength(Contagens, FPalavras.Count);
  for I := 0 to High(Contagens) do
    Contagens[I] := 0;
  NBib := 0;
  NMsg := 0;
  AnoIni := ANO_MIN_WMB;
  AnoFim := ANO_MAX_WMB;
  Screen.Cursor := crHourGlass;
  lbResultados.Items.BeginUpdate;
  try
    LimparResultados;
    if FFonte in [fpMensagens, fpAmbas] then
    begin
      NMsg := BuscarMensagens(ATermo, AModoIdx, Contagens, FFonte = fpAmbas, AnoIni, AnoFim);
      AvisoMsg := SO_NO_MEIO[FSoNoMeio];
    end;
    if FFonte in [fpBiblia, fpAmbas] then
    begin
      NBib := BuscarBiblia(ATermo, AModoIdx, Contagens, FFonte = fpAmbas);
      AvisoBib := SO_NO_MEIO[FSoNoMeio];
    end;
  finally
    lbResultados.Items.EndUpdate;
    Screen.Cursor := crDefault;
  end;
  FinalizarListaResultados;

  Partes := '';
  if FFonte in [fpMensagens, fpAmbas] then
    Partes := Format('Mensagens: %d par'#225'grafo(s) (%d-%d)', [NMsg, AnoIni, AnoFim]) + AvisoMsg;
  if FFonte in [fpBiblia, fpAmbas] then
  begin
    if Partes <> '' then Partes := Partes + '   '#149'   ';
    Partes := Partes + Format('B'#237'blia: %d vers'#237'culo(s)', [NBib]) + AvisoBib;
  end;
  Resumo := '';
  for I := 0 to FPalavras.Count - 1 do
  begin
    if Resumo <> '' then Resumo := Resumo + '  '#149'  ';
    Resumo := Resumo + Format('%s (%dx)', [FPalavras[I], Contagens[I]]);
  end;
  if AModoIdx = 1 then
    Resumo := 'frase exata';
  if NBib + NMsg = 0 then
  begin
    if AModoIdx = 0 then
      Partes := Partes + '   Dica: tente "Qualquer" nas palavras ou o modo IA.';
    DefinirStatus(Format('Nada encontrado para "%s".   %s', [ATermo, Partes]));
  end
  else
  begin
    if (NBib > MAX_EXIBIDOS) or (NMsg > MAX_EXIBIDOS) then
      Partes := Partes + Format('   (mostrando at'#233' %d por fonte)', [MAX_EXIBIDOS]);
    DefinirStatus(Partes + '   |   ' + Resumo);
    SelecionarPrimeiroResultado;
  end;
end;

{ Le a Biblia uma vez so: ela nao muda com o programa aberto, e a busca cai de meio segundo
  para centesimos }
procedure TFormPesquisaEscrituras.CarregarBiblia;
var
  qrBiblia: TIB_Query;
  Item: TItemBuscaBiblia;
begin
  if FBiblia.Count > 0 then Exit;
  qrBiblia := TIB_Query.Create(nil);
  try
    qrBiblia.IB_Connection := dmDados.cnMestre;
    qrBiblia.IB_Transaction := dmDados.IB_Transaction1;
    qrBiblia.SQL.Text :=
      'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, ' +
      'CAPITULO, VERSICULO, REFERENCIA, TEXTO FROM BIBLIA_VERSICULOS ORDER BY ID_VERSICULO';
    try
      qrBiblia.Open;
      while not qrBiblia.Eof do
      begin
        { pela posicao no SELECT: procurar pelo nome, 280 mil vezes, dobrava o tempo }
        Item := TItemBuscaBiblia.Create;
        Item.IDVersiculo := qrBiblia.Fields[0].AsInteger;
        Item.IDLivro := qrBiblia.Fields[1].AsInteger;
        Item.NomeLivro := qrBiblia.Fields[2].AsString;
        Item.Abreviacao := qrBiblia.Fields[3].AsString;
        Item.Testamento := qrBiblia.Fields[4].AsString;
        Item.Capitulo := qrBiblia.Fields[5].AsInteger;
        Item.Versiculo := qrBiblia.Fields[6].AsInteger;
        Item.Referencia := qrBiblia.Fields[7].AsString;
        Item.Texto := qrBiblia.Fields[8].AsString;
        FBiblia.AddObject(SoPalavras(Item.Texto), Item);
        qrBiblia.Next;
      end;
      qrBiblia.Close;
    except
      LimparBiblia;  { lida pela metade, as proximas buscas perderiam versiculos }
      raise;
    end;
  finally
    qrBiblia.Free;
  end;
end;

procedure TFormPesquisaEscrituras.LimparBiblia;
var
  I: Integer;
begin
  for I := 0 to FBiblia.Count - 1 do
    FBiblia.Objects[I].Free;
  FBiblia.Clear;
end;

function TFormPesquisaEscrituras.BuscarBiblia(const ATermo: string; AModoIdx: Integer;
  var AContagens: TContagens; AComGrupo: Boolean): Integer;
type
  TMarcas = array of Boolean;  { uma por versiculo }
var
  Termos: TList;               { TTermoBusca }
  Marcas: array of TMarcas;    { os versiculos de cada termo }
  Escopo, I, J: Integer;
  Pedaco, Achou: Boolean;
  Item: TItemBuscaBiblia;
  Grupo: TItemGrupoPesquisa;

  function Versiculo(AIndice: Integer): TItemBuscaBiblia;
  begin
    Result := TItemBuscaBiblia(FBiblia.Objects[AIndice]);
  end;

  function NoEscopo(AVersiculo: TItemBuscaBiblia): Boolean;
  begin
    case Escopo of
      0: Result := True;
      ESCOPO_VT: Result := AVersiculo.Testamento = 'AT';
      ESCOPO_NT: Result := AVersiculo.Testamento = 'NT';
    else
      Result := AVersiculo.IDLivro = Escopo;
    end;
  end;

  { Se ninguem escreveu com o acento digitado, ele e ignorado }
  procedure RespeitarAcento(ATermo: TTermoBusca; APedaco: Boolean; var AMarcas: TMarcas);
  var
    Iguais: TMarcas;
    K: Integer;
    Algum: Boolean;
  begin
    if not ATermo.TemAcento(APedaco) then Exit;
    SetLength(Iguais, Length(AMarcas));
    Algum := False;
    for K := 0 to High(AMarcas) do
    begin
      Iguais[K] := AMarcas[K] and ATermo.ComMesmoAcento(Versiculo(K).Texto, APedaco);
      Algum := Algum or Iguais[K];
    end;
    if Algum then
      AMarcas := Iguais;
  end;

begin
  Result := 0;
  FSoNoMeio := False;
  Grupo := nil;
  Escopo := 0;
  if cboEscopoBib.ItemIndex >= 0 then
    Escopo := Integer(cboEscopoBib.Items.Objects[cboEscopoBib.ItemIndex]);
  CarregarBiblia;
  if AComGrupo then
  begin
    Grupo := TItemGrupoPesquisa.Create;
    Grupo.Titulo := 'B'#237'blia Sagrada (ARC)';
    FResultados.Add(Grupo);
    lbResultados.Items.AddObject(Grupo.Titulo, Grupo);
  end;
  Termos := TList.Create;
  try
    if (AModoIdx = 1) or (FPalavras.Count = 0) then
      Termos.Add(TTermoBusca.Create(ATermo, True))
    else
      for J := 0 to FPalavras.Count - 1 do
        Termos.Add(TTermoBusca.Create(FPalavras[J], False));

    { a segunda volta (pedacos de palavras) so acontece se a primeira nao achar nada }
    for Pedaco := False to True do
    begin
      if Result > 0 then Break;
      Marcas := nil;
      SetLength(Marcas, Termos.Count, FBiblia.Count);
      for J := 0 to High(Marcas) do
        for I := 0 to FBiblia.Count - 1 do
          Marcas[J][I] := NoEscopo(Versiculo(I)) and
            TTermoBusca(Termos[J]).EstaEm(FBiblia[I], Pedaco);
      if AModoIdx = 2 then
      begin
        for J := 0 to High(Marcas) do
          RespeitarAcento(TTermoBusca(Termos[J]), Pedaco, Marcas[J]);
      end
      else
      begin
        { todas no mesmo versiculo }
        for J := 1 to High(Marcas) do
          for I := 0 to FBiblia.Count - 1 do
            Marcas[0][I] := Marcas[0][I] and Marcas[J][I];
        for J := 0 to High(Marcas) do
          RespeitarAcento(TTermoBusca(Termos[J]), Pedaco, Marcas[0]);
        for J := 1 to High(Marcas) do
          Marcas[J] := Marcas[0];
      end;

      for I := 0 to FBiblia.Count - 1 do
      begin
        Achou := False;
        for J := 0 to High(Marcas) do
          if Marcas[J][I] then
          begin
            Achou := True;
            if J <= High(AContagens) then
              Inc(AContagens[J]);
          end;
        if not Achou then Continue;
        Inc(Result);
        if Result <= MAX_EXIBIDOS then
        begin
          Item := Versiculo(I).Copia;
          FResultados.Add(Item);
          lbResultados.Items.AddObject(Item.Referencia, Item);
        end;
      end;
      FSoNoMeio := Pedaco and (Result > 0);
    end;
  finally
    LimparListaObjetos(Termos);
    Termos.Free;
  end;
  if Grupo <> nil then
  begin
    Grupo.Total := Result;
    Grupo.Qtd := Min(Result, MAX_EXIBIDOS);
  end;
end;

{ O indice do motor responde em centesimos de segundo. Sem ele, vale a varredura do banco,
  que leva alguns segundos. }
function TFormPesquisaEscrituras.BuscarMensagens(const ATermo: string; AModoIdx: Integer;
  var AContagens: TContagens; AComGrupo: Boolean; out AAnoIni, AAnoFim: Integer): Integer;
var
  Grupo: TItemGrupoPesquisa;
begin
  Grupo := nil;
  FSoNoMeio := False;
  ObterPeriodo(AAnoIni, AAnoFim);
  if AComGrupo then
  begin
    Grupo := TItemGrupoPesquisa.Create;
    Grupo.Titulo := 'Mensagens de W. M. Branham';
    FResultados.Add(Grupo);
    lbResultados.Items.AddObject(Grupo.Titulo, Grupo);
  end;
  Result := BuscarMensagensNoIndice(ATermo, AModoIdx, AContagens, AAnoIni, AAnoFim);
  if Result < 0 then
    Result := BuscarMensagensNoBanco(ATermo, AModoIdx, AContagens, AAnoIni, AAnoFim);
  if Grupo <> nil then
  begin
    Grupo.Total := Result;
    Grupo.Qtd := Min(Result, MAX_EXIBIDOS);
  end;
end;

{ Total de paragrafos achados (a lista recebe ate MAX_EXIBIDOS); -1 = indice indisponivel }
function TFormPesquisaEscrituras.BuscarMensagensNoIndice(const ATermo: string;
  AModoIdx: Integer; var AContagens: TContagens; AAnoIni, AAnoFim: Integer): Integer;
var
  Linhas, Sermoes: TStringList;
  Novos: TList;
  qrMsg: TIB_Query;
  Item, Sermao: TItemParagrafoMsg;
  S, TextoContagens: string;
  I, Idx, Total: Integer;
  SoPedacos: Boolean;

  { Retira de S o que vem antes do separador }
  function Campo(ASeparador: Char): string;
  var
    P: Integer;
  begin
    P := Pos(ASeparador, S);
    if P = 0 then P := Length(S) + 1;
    Result := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  end;

begin
  Result := -1;
  S := ExtractFilePath(CaminhoMotor) + 'DATA\wmb_index.db';
  { com o .novo ao lado, o indice esta sendo remontado e o motor so responde no fim }
  if (not FileExists(S)) or FileExists(S + '.novo') then Exit;
  Linhas := TStringList.Create;
  Sermoes := TStringList.Create;
  Novos := TList.Create;
  try
    if not ObterWmbDaemon.BuscarPalavras(CaminhoMotor, FPalavras, ATermo, AModoIdx, AAnoIni,
       AAnoFim, Max(cboOrdem.ItemIndex, 0), MAX_EXIBIDOS, Linhas) then Exit;

    qrMsg := TIB_Query.Create(nil);
    try
      qrMsg.IB_Connection := dmDados.cnMestre;
      qrMsg.IB_Transaction := dmDados.IB_Transaction1;
      qrMsg.SQL.Text := 'SELECT ID_MENSAGEM, CODIGO, TITULO, DATA_FORMATADA, LOCAL_SERMAO, ' +
        'ANO, TRADUCAO FROM WMB_MENSAGENS';
      qrMsg.Open;
      while not qrMsg.Eof do
      begin
        Sermao := TItemParagrafoMsg.Create;
        Sermao.IDMensagem := qrMsg.FieldByName('ID_MENSAGEM').AsInteger;
        Sermao.CodigoMensagem := qrMsg.FieldByName('CODIGO').AsString;
        Sermao.TituloMensagem := qrMsg.FieldByName('TITULO').AsString;
        Sermao.DataFormatada := qrMsg.FieldByName('DATA_FORMATADA').AsString;
        Sermao.LocalSermao := qrMsg.FieldByName('LOCAL_SERMAO').AsString;
        Sermao.Ano := qrMsg.FieldByName('ANO').AsInteger;
        Sermao.Traducao := qrMsg.FieldByName('TRADUCAO').AsString;
        Sermoes.AddObject(Sermao.CodigoMensagem, Sermao);
        qrMsg.Next;
      end;
      qrMsg.Close;
    finally
      qrMsg.Free;
    end;
    Sermoes.Sorted := True;

    S := Linhas[0];
    Total := StrToIntDef(Campo(#9), -1);
    { acervo importado depois de montado o indice: vale o banco }
    if StrToIntDef(Campo(#9), -1) <> Sermoes.Count then Exit;
    SoPedacos := Campo(#9) = '1';
    TextoContagens := S;
    for I := 1 to Linhas.Count - 1 do
    begin
      S := Linhas[I];
      if not Sermoes.Find(Campo(#9), Idx) then Exit;
      Sermao := TItemParagrafoMsg(Sermoes.Objects[Idx]);
      Item := TItemParagrafoMsg.Create;
      Novos.Add(Item);
      Item.IDMensagem := Sermao.IDMensagem;
      Item.CodigoMensagem := Sermao.CodigoMensagem;
      Item.TituloMensagem := Sermao.TituloMensagem;
      Item.DataFormatada := Sermao.DataFormatada;
      Item.LocalSermao := Sermao.LocalSermao;
      Item.Ano := Sermao.Ano;
      Item.Traducao := Sermao.Traducao;
      Item.NumParagrafo := StrToIntDef(Campo(#9), 0);
      Item.Texto := S;
    end;

    for I := 0 to Novos.Count - 1 do
    begin
      Item := TItemParagrafoMsg(Novos[I]);
      FResultados.Add(Item);
      lbResultados.Items.AddObject(Item.TituloMensagem, Item);
    end;
    Novos.Clear;
    S := TextoContagens;
    for I := 0 to High(AContagens) do
      AContagens[I] := StrToIntDef(Campo(','), 0);
    FSoNoMeio := SoPedacos;
    Result := Total;
  finally
    LimparListaObjetos(Novos);
    Novos.Free;
    for I := 0 to Sermoes.Count - 1 do
      Sermoes.Objects[I].Free;
    Sermoes.Free;
    Linhas.Free;
  end;
end;

function TFormPesquisaEscrituras.BuscarMensagensNoBanco(const ATermo: string;
  AModoIdx: Integer; var AContagens: TContagens; AAnoIni, AAnoFim: Integer): Integer;
var
  FraseNorm, TxtNorm, SQLStr, OrderClause: string;
  I, J: Integer;
  qrBusca: TIB_Query;
  Item: TItemParagrafoMsg;
begin
  Result := 0;
  FraseNorm := SemAcentoMaiusculo(ATermo);
  if cboOrdem.ItemIndex = 1 then
    OrderClause := 'ORDER BY M.DATA_SERMAO DESC, P.NUM_PARAGRAFO ASC'
  else if cboOrdem.ItemIndex = 2 then
    OrderClause := 'ORDER BY M.TITULO ASC, P.NUM_PARAGRAFO ASC'
  else
    OrderClause := 'ORDER BY M.DATA_SERMAO ASC, P.NUM_PARAGRAFO ASC';
  { Filtro inicial no SQL (CONTAINING) para nao varrer os 91 mil paragrafos no Delphi }
  SQLStr :=
    'SELECT FIRST 1500 P.ID_PARAGRAFO, P.ID_MENSAGEM, P.CODIGO_MENSAGEM, P.ANO, ' +
    'P.NUM_PARAGRAFO, P.TEXTO, M.TITULO, M.DATA_FORMATADA, M.LOCAL_SERMAO, M.TRADUCAO ' +
    'FROM WMB_PARAGRAFOS P ' +
    'JOIN WMB_MENSAGENS M ON M.ID_MENSAGEM = P.ID_MENSAGEM ' +
    Format('WHERE P.ANO BETWEEN %d AND %d ', [AAnoIni, AAnoFim]);
  if (AModoIdx = 0) and (FPalavras.Count > 0) then
  begin
    for I := 0 to FPalavras.Count - 1 do
      SQLStr := SQLStr + ' AND P.TEXTO CONTAINING ' + QuotedStr(FPalavras[I]);
  end
  else if AModoIdx = 1 then
    SQLStr := SQLStr + ' AND P.TEXTO CONTAINING ' + QuotedStr(ATermo)
  else if (AModoIdx = 2) and (FPalavras.Count > 0) then
  begin
    SQLStr := SQLStr + ' AND (';
    for I := 0 to FPalavras.Count - 1 do
    begin
      if I > 0 then SQLStr := SQLStr + ' OR ';
      SQLStr := SQLStr + 'P.TEXTO CONTAINING ' + QuotedStr(FPalavras[I]);
    end;
    SQLStr := SQLStr + ')';
  end;
  SQLStr := SQLStr + ' ' + OrderClause;
  qrBusca := TIB_Query.Create(nil);
  try
    qrBusca.IB_Connection := dmDados.cnMestre;
    qrBusca.IB_Transaction := dmDados.IB_Transaction1;
    qrBusca.SQL.Text := SQLStr;
    qrBusca.Open;
    while not qrBusca.Eof do
    begin
      TxtNorm := SemAcentoMaiusculo(qrBusca.FieldByName('TEXTO').AsString);
      if TextoCasaComBusca(TxtNorm, FPalavras, AModoIdx, FraseNorm) then
      begin
        Inc(Result);
        for J := 0 to FPalavras.Count - 1 do
          if Pos(SemAcentoMaiusculo(FPalavras[J]), TxtNorm) > 0 then
            Inc(AContagens[J]);
        if Result <= MAX_EXIBIDOS then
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
          FResultados.Add(Item);
          lbResultados.Items.AddObject(Item.TituloMensagem, Item);
        end;
      end;
      qrBusca.Next;
    end;
    qrBusca.Close;
  finally
    qrBusca.Free;
  end;
end;

procedure TFormPesquisaEscrituras.MostrarCapitulo(ALivroID, ACapitulo, AVersiculo: Integer);
var
  qr: TIB_Query;
  Item: TItemBuscaBiblia;
  IdxFoco: Integer;
  NomeLivro: string;
begin
  FPalavras.Clear;
  IdxFoco := -1;
  NomeLivro := '';
  Screen.Cursor := crHourGlass;
  lbResultados.Items.BeginUpdate;
  try
    LimparResultados;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := Format(
        'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, CAPITULO, ' +
        'VERSICULO, REFERENCIA, TEXTO FROM BIBLIA_VERSICULOS ' +
        'WHERE ID_LIVRO = %d AND CAPITULO = %d ORDER BY VERSICULO', [ALivroID, ACapitulo]);
      qr.Open;
      while not qr.Eof do
      begin
        Item := TItemBuscaBiblia.Create;
        Item.IDVersiculo := qr.FieldByName('ID_VERSICULO').AsInteger;
        Item.IDLivro := qr.FieldByName('ID_LIVRO').AsInteger;
        Item.NomeLivro := qr.FieldByName('NOME_LIVRO').AsString;
        Item.Abreviacao := qr.FieldByName('ABREVIACAO').AsString;
        Item.Testamento := qr.FieldByName('TESTAMENTO').AsString;
        Item.Capitulo := qr.FieldByName('CAPITULO').AsInteger;
        Item.Versiculo := qr.FieldByName('VERSICULO').AsInteger;
        Item.Referencia := qr.FieldByName('REFERENCIA').AsString;
        Item.Texto := qr.FieldByName('TEXTO').AsString;
        NomeLivro := Item.NomeLivro;
        if Item.Versiculo = AVersiculo then
          IdxFoco := FResultados.Count;
        FResultados.Add(Item);
        lbResultados.Items.AddObject(Item.Referencia, Item);
        qr.Next;
      end;
      qr.Close;
    finally
      qr.Free;
    end;
  finally
    lbResultados.Items.EndUpdate;
    Screen.Cursor := crDefault;
  end;
  FinalizarListaResultados;
  if FResultados.Count = 0 then
  begin
    DefinirStatus('Refer'#234'ncia reconhecida, mas o cap'#237'tulo n'#227'o foi encontrado no banco.');
    Exit;
  end;
  DefinirStatus(Format('%s %d   '#149'   %d vers'#237'culo(s)   '#149'   refer'#234'ncia reconhecida',
    [NomeLivro, ACapitulo, FResultados.Count]));
  if IdxFoco < 0 then
    IdxFoco := 0;
  lbResultados.ItemIndex := IdxFoco;
  lbResultadosClick(Self);
end;

procedure TFormPesquisaEscrituras.FinalizarListaResultados;
begin
  RecalcularAlturas(lbResultados);
  if lbResultados.Items.Count = 0 then
  begin
    lbResultados.EmptyTitle := 'Nenhum resultado';
    lbResultados.EmptySubtitle := 'Tente outras palavras, "Qualquer" ou o modo IA.';
  end;
  lbResultados.Invalidate;
end;

procedure TFormPesquisaEscrituras.SelecionarPrimeiroResultado;
var
  I: Integer;
begin
  for I := 0 to lbResultados.Items.Count - 1 do
    if not (lbResultados.Items.Objects[I] is TItemGrupoPesquisa) then
    begin
      lbResultados.ItemIndex := I;
      lbResultadosClick(Self);
      Exit;
    end;
end;

procedure TFormPesquisaEscrituras.DefinirStatus(const ATexto: string);
begin
  lblStatus.Caption := ATexto;
end;

{ ------------------------------------------------------------------ }
{ IA                                                                 }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.IniciarPesquisaIA(const ATermo: string);
var
  PyScript: string;
begin
  PyScript := CaminhoMotor;
  if PyScript = '' then
  begin
    WebErro('Script gemini_wmb_search.py n'#227'o encontrado na pasta da aplica'#231#227'o.', TITULO_ABA_PESQUISA);
    Exit;
  end;
  LimparResultados;
  OcultarResumoIA;
  FPalavras.Clear;   { o motor devolve as palavras a marcar junto com os trechos }
  FBuscaIAEmAndamento := True;
  FTermoIA := ATermo;
  Inc(FBuscaIAGeneration);
  ObterWmbDaemon.Geracao := FBuscaIAGeneration;
  lbResultados.EmptyTitle := 'Consultando a IA...';
  lbResultados.EmptySubtitle := 'Pode levar alguns segundos. Esc cancela.';
  lbResultados.Invalidate;
  DefinirStatus('Consultando a IA em segundo plano...   (Esc cancela)');
  TBuscaWmbIAThread.Create(FJanelaIA, FBuscaIAGeneration, PyScript, ATermo);
end;

procedure TFormPesquisaEscrituras.CancelarBuscaIA;
begin
  if not FBuscaIAEmAndamento then Exit;
  FBuscaIAEmAndamento := False;
  Inc(FBuscaIAGeneration);   { a resposta que chegar depois e ignorada }
  ObterWmbDaemon.Geracao := FBuscaIAGeneration;
end;

procedure TFormPesquisaEscrituras.WndIA(var Msg: TMessage);
var
  Payload: TWmbIAResultPayload;
begin
  if (Msg.Msg = WM_WMB_IA_DONE) or (Msg.Msg = WM_WMB_IA_PARCIAL) then
  begin
    Payload := TWmbIAResultPayload(Msg.LParam);
    try
      if Integer(Msg.WParam) <> FBuscaIAGeneration then
        Exit;
      if Msg.Msg = WM_WMB_IA_DONE then
        FBuscaIAEmAndamento := False;
      if Payload <> nil then
        ProcessarResultadoIA(Payload.JsonStr, Payload.ErroMsg, FBuscaIAEmAndamento);
    finally
      Payload.Free;
    end;
  end
  else
    Msg.Result := DefWindowProc(FJanelaIA, Msg.Msg, Msg.WParam, Msg.LParam);
end;

{ Recebe a busca local (AParcial, enquanto a IA ainda le os trechos) e depois a
  resposta da IA, que troca a lista sem mexer no trecho que ja estiver aberto. }
procedure TFormPesquisaEscrituras.ProcessarResultadoIA(const AJsonStr, AErroMsg: string;
  AParcial: Boolean);
var
  JsonStr, ResumoIA, Aviso, Bloco, Cod, Tit, Dt, Loc, Txt, CodAberto: string;
  P1, P2, Ano, NumP, IDMsg, I, AnoIni, AnoFim, Fora, Pos1, Qtd, NotaGrupo,
    ParAberto, IdxAberto: Integer;
  Item: TItemParagrafoIA;
  Grupo: TItemGrupoPesquisa;
  Lista: TList;
  qrMsg: TIB_Query;
  FiltrarPeriodo, ComIA, LeitorAberto: Boolean;
  Aberto: TObject;
begin
  if not AParcial then
  begin
    lbResultados.EmptyTitle := 'Nenhum resultado';
    lbResultados.EmptySubtitle := 'Tente descrever de outro jeito ou use palavras.';
  end;
  if Trim(AErroMsg) <> '' then
  begin
    OcultarResumoIA;
    DefinirStatus('Pesquisa com IA: ' + AErroMsg);
    lbResultados.Invalidate;
    WebAlerta(AErroMsg, TITULO_ABA_PESQUISA);
    Exit;
  end;
  JsonStr := AJsonStr;
  if Trim(JsonStr) = '' then
  begin
    OcultarResumoIA;
    DefinirStatus('A IA n'#227'o devolveu resultados para essa consulta.');
    lbResultados.Invalidate;
    Exit;
  end;
  ComIA := ExtrairCampoJsonVal(JsonStr, 'modo') = 'ia';
  Aviso := ExtrairCampoJsonVal(JsonStr, 'aviso');
  ResumoIA := ExtrairCampoJsonVal(JsonStr, 'resumo');
  FUltimoResumoIA := ResumoIA;
  { Palavras que o motor procurou de fato, com os sinonimos sugeridos pela IA }
  FPalavras.Text := StringReplace(ExtrairCampoJsonVal(JsonStr, 'destaques'), '|', #13#10,
    [rfReplaceAll]);

  { Trecho que o usuario abriu na lista parcial enquanto a IA lia }
  Aberto := ItemResultado(lbResultados.ItemIndex);
  LeitorAberto := Aberto is TItemParagrafoIA;
  CodAberto := '';
  ParAberto := 0;
  if LeitorAberto then
  begin
    CodAberto := TItemParagrafoIA(Aberto).CodigoMensagem;
    ParAberto := TItemParagrafoIA(Aberto).NumParagrafo;
  end;
  IdxAberto := -1;
  Pos1 := 0;
  Qtd := 0;

  Lista := TList.Create;
  try
    P1 := Pos('{"score":', JsonStr);
    if P1 = 0 then P1 := Pos('{"id_mensagem":', JsonStr);
    if P1 = 0 then P1 := Pos('{"codigo":', JsonStr);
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
      Inc(Pos1);
      if (Tit <> '') and (NumP > 0) then
      begin
        Item := TItemParagrafoIA.Create;
        if ComIA then
          Item.Posicao := Pos1;
        Item.Nota := StrToIntDef(ExtrairCampoJsonVal(Bloco, 'nota'), 0);
        Item.Motivo := ExtrairCampoJsonVal(Bloco, 'motivo');
        Item.IDMensagem := IDMsg;
        Item.CodigoMensagem := Cod;
        Item.TituloMensagem := Tit;
        Item.DataFormatada := FormatDateBrSimples(Dt);
        Item.LocalSermao := Loc;
        Item.Ano := Ano;
        Item.NumParagrafo := NumP;
        Item.Texto := Txt;
        Item.Traducao := 'Tabern'#225'culo da F'#233;
        Lista.Add(Item);
      end;
      P1 := Pos('{"score":', JsonStr);
      if P1 = 0 then P1 := Pos('{"id_mensagem":', JsonStr);
      if P1 = 0 then P1 := Pos('{"codigo":', JsonStr);
    end;

    { Completa com o que o banco sabe (id, titulo oficial, texto integral) }
    if Lista.Count > 0 then
    begin
      qrMsg := TIB_Query.Create(nil);
      try
        qrMsg.IB_Connection := dmDados.cnMestre;
        qrMsg.IB_Transaction := dmDados.IB_Transaction1;
        for I := 0 to Lista.Count - 1 do
        begin
          Item := TItemParagrafoIA(Lista[I]);
          if Item.CodigoMensagem = '' then Continue;
          qrMsg.Close;
          qrMsg.SQL.Text := 'SELECT ID_MENSAGEM, TITULO, DATA_FORMATADA, LOCAL_SERMAO, ANO, TRADUCAO ' +
            'FROM WMB_MENSAGENS WHERE CODIGO = ' + QuotedStr(Item.CodigoMensagem);
          qrMsg.Open;
          if not qrMsg.Eof then
          begin
            Item.IDMensagem := qrMsg.FieldByName('ID_MENSAGEM').AsInteger;
            if qrMsg.FieldByName('TITULO').AsString <> '' then
              Item.TituloMensagem := qrMsg.FieldByName('TITULO').AsString;
            if qrMsg.FieldByName('DATA_FORMATADA').AsString <> '' then
              Item.DataFormatada := qrMsg.FieldByName('DATA_FORMATADA').AsString;
            if qrMsg.FieldByName('LOCAL_SERMAO').AsString <> '' then
              Item.LocalSermao := qrMsg.FieldByName('LOCAL_SERMAO').AsString;
            if qrMsg.FieldByName('ANO').AsInteger > 0 then
              Item.Ano := qrMsg.FieldByName('ANO').AsInteger;
            if qrMsg.FieldByName('TRADUCAO').AsString <> '' then
              Item.Traducao := qrMsg.FieldByName('TRADUCAO').AsString;
          end;
          qrMsg.Close;
          if (Item.IDMensagem > 0) and (Item.NumParagrafo > 0) then
          begin
            qrMsg.SQL.Text := Format('SELECT ID_PARAGRAFO, TEXTO FROM WMB_PARAGRAFOS ' +
              'WHERE ID_MENSAGEM = %d AND NUM_PARAGRAFO = %d', [Item.IDMensagem, Item.NumParagrafo]);
            qrMsg.Open;
            if not qrMsg.Eof then
            begin
              Item.IDParagrafo := qrMsg.FieldByName('ID_PARAGRAFO').AsInteger;
              if Trim(qrMsg.FieldByName('TEXTO').AsString) <> '' then
                Item.Texto := qrMsg.FieldByName('TEXTO').AsString;
            end;
            qrMsg.Close;
          end;
        end;
      finally
        qrMsg.Free;
      end;
    end;

    { O periodo escolhido a esquerda tambem vale para a IA }
    ObterPeriodo(AnoIni, AnoFim);
    FiltrarPeriodo := (AnoIni > ANO_MIN_WMB) or (AnoFim < ANO_MAX_WMB);
    Fora := 0;
    Grupo := nil;
    NotaGrupo := 0;
    lbResultados.Items.BeginUpdate;
    try
      LimparResultados(LeitorAberto);
      for I := 0 to Lista.Count - 1 do
      begin
        Item := TItemParagrafoIA(Lista[I]);
        if FiltrarPeriodo and (Item.Ano > 0) and ((Item.Ano < AnoIni) or (Item.Ano > AnoFim)) then
        begin
          Inc(Fora);
          Item.Free;
          Continue;
        end;
        { A resposta vem do trecho mais util para o menos util: um cabecalho por nota }
        if ComIA and ((Grupo = nil) or (Item.Nota <> NotaGrupo)) then
        begin
          NotaGrupo := Item.Nota;
          Grupo := TItemGrupoPesquisa.Create;
          if NotaGrupo >= 3 then
            Grupo.Titulo := 'RESPONDEM '#192' PERGUNTA'
          else
            Grupo.Titulo := 'TAMB'#201'M TRATAM DO ASSUNTO';
          FResultados.Add(Grupo);
          lbResultados.Items.AddObject(Grupo.Titulo, Grupo);
        end;
        if Grupo <> nil then
        begin
          Inc(Grupo.Qtd);
          Inc(Grupo.Total);
        end;
        if (Item.CodigoMensagem = CodAberto) and (Item.NumParagrafo = ParAberto) then
          IdxAberto := lbResultados.Items.Count;
        FResultados.Add(Item);
        lbResultados.Items.AddObject(Item.TituloMensagem, Item);
        Inc(Qtd);
      end;
      Lista.Clear;
    finally
      lbResultados.Items.EndUpdate;
    end;
  finally
    LimparListaObjetos(Lista);
    Lista.Free;
  end;

  if AParcial then
    MostrarResumoIA('A IA EST'#193' LENDO OS TRECHOS...', 'Em alguns segundos ela separa os que ' +
      'respondem '#224' pergunta e escreve um resumo. Abaixo est'#225' o que a busca local j'#225' encontrou.')
  else if Aviso <> '' then
    MostrarResumoIA('AVISO DA PESQUISA', Aviso)
  else if Trim(ResumoIA) <> '' then
    MostrarResumoIA('RESUMO DA IA', ResumoIA)
  else
    OcultarResumoIA;
  { depois do painel: ao aparecer ele muda o espaco da lista }
  if AParcial then
    RecalcularAlturas(lbResultados)
  else
    FinalizarListaResultados;

  if Qtd = 0 then
  begin
    if AParcial then
      DefinirStatus('A IA est'#225' lendo os serm'#245'es...   (Esc cancela)')
    else if Fora > 0 then
      DefinirStatus(Format('%d trecho(s) encontrado(s), todos fora do per'#237'odo %d-%d.', [Fora, AnoIni, AnoFim]))
    else
      DefinirStatus('Nenhum trecho encontrado para essa consulta.');
    Exit;
  end;
  if ComIA then
    Txt := 'IA'
  else
    Txt := 'Busca local';
  Txt := Format('%s: %d trecho(s)', [Txt, Qtd]);
  if Fora > 0 then
    Txt := Txt + Format(' no per'#237'odo %d-%d (%d fora)', [AnoIni, AnoFim, Fora]);
  if AParcial then
  begin
    { sem selecao automatica: a lista ainda vai mudar, e F5 projetaria outro trecho }
    DefinirStatus(Txt + '   '#149'   a IA est'#225' lendo...   (Esc cancela)');
    Exit;
  end;
  DefinirStatus(Txt + '   |   Enter: Preview   '#149'   F5: ao vivo');
  if LeitorAberto then
    lbResultados.ItemIndex := IdxAberto
  else
    SelecionarPrimeiroResultado;
end;

procedure TFormPesquisaEscrituras.MostrarResumoIA(const ATitulo, ATexto: string);
begin
  lblResumoIATitulo.Caption := ATitulo;
  lblResumoIA.Caption := ATexto;
  pnlResumoIA.Visible := True;
  AjustarPainelResumo;
end;

{ O painel acompanha o tamanho do resumo, que varia de uma a varias linhas }
procedure TFormPesquisaEscrituras.AjustarPainelResumo;
var
  R: TRect;
begin
  lblResumoIA.Width := pnlResumoIA.ClientWidth - 2 * lblResumoIA.Left;
  lbResultados.Canvas.Font := lblResumoIA.Font;
  R := Classes.Rect(0, 0, lblResumoIA.Width, 0);
  DrawText(lbResultados.Canvas.Handle, PChar(lblResumoIA.Caption), Length(lblResumoIA.Caption), R,
    DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  lblResumoIA.Height := R.Bottom;
  pnlResumoIA.Height := lblResumoIA.Top + R.Bottom + 10;
end;

procedure TFormPesquisaEscrituras.OcultarResumoIA;
begin
  pnlResumoIA.Visible := False;
  FUltimoResumoIA := '';
end;

{ ------------------------------------------------------------------ }
{ Lista de resultados                                                }
{ ------------------------------------------------------------------ }

function TFormPesquisaEscrituras.ItemResultado(AIndex: Integer): TObject;
begin
  Result := nil;
  if (AIndex >= 0) and (AIndex < lbResultados.Items.Count) then
    Result := lbResultados.Items.Objects[AIndex];
end;

function TFormPesquisaEscrituras.TrechoCard(const ATexto: string): string;
const
  FOLGA = 90;  { letras mostradas antes da palavra encontrada }
var
  TxtNorm: string;
  Normas: array of string;
  NoMeio: array of Boolean;  { o trecho so tem a palavra dentro de outras }
  I, J, P, PMin, Ini, Q, Distintas, Melhor: Integer;
begin
  Result := StringReplace(ATexto, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  if Length(Result) <= MAX_CHARS_CARD then Exit;
  { Janela que reune mais palavras diferentes da pesquisa (empate: a primeira) }
  PMin := 0;
  Melhor := 0;
  if FPalavras.Count > 0 then
  begin
    TxtNorm := SemAcentoMaiusculo(Result);
    SetLength(Normas, FPalavras.Count);
    SetLength(NoMeio, FPalavras.Count);
    for I := 0 to High(Normas) do
    begin
      Normas[I] := SemAcentoMaiusculo(FPalavras[I]);
      NoMeio[I] := PosPalavra(Normas[I], TxtNorm, 1) = 0;
    end;
    for I := 0 to High(Normas) do
    begin
      P := PosPalavra(Normas[I], TxtNorm, 1, NoMeio[I]);
      while P > 0 do
      begin
        Distintas := 0;
        for J := 0 to High(Normas) do
        begin
          Q := PosPalavra(Normas[J], TxtNorm, P, NoMeio[J]);
          if (Q > 0) and (Q + Length(Normas[J]) <= P + MAX_CHARS_CARD - FOLGA - 6) then
            Inc(Distintas);
        end;
        if (Distintas > Melhor) or ((Distintas = Melhor) and (P < PMin)) then
        begin
          Melhor := Distintas;
          PMin := P;
        end;
        P := PosPalavra(Normas[I], TxtNorm, P + 1, NoMeio[I]);
      end;
    end;
  end;
  if PMin <= MAX_CHARS_CARD - 80 then
  begin
    Result := Copy(Result, 1, MAX_CHARS_CARD - 3) + '...';
    Exit;
  end;
  Ini := PMin - FOLGA;
  while (Ini > 1) and (Result[Ini] <> ' ') do
    Dec(Ini);
  Result := '...' + Copy(Result, Ini + 1, MAX_CHARS_CARD - 6);
  if Ini + MAX_CHARS_CARD - 6 < Length(ATexto) then
    Result := Result + '...';
end;

function TFormPesquisaEscrituras.AlturaResultado(AObj: TObject): Integer;
var
  W, LineH, HTexto: Integer;
  Txt: string;
  C: TCanvas;
begin
  if AObj is TItemGrupoPesquisa then
  begin
    Result := 32;
    Exit;
  end;
  if AObj is TItemBuscaBiblia then
    Txt := TrechoCard(TItemBuscaBiblia(AObj).Texto)
  else if AObj is TItemParagrafoMsg then
    Txt := TrechoCard(TItemParagrafoMsg(AObj).Texto)
  else
    Txt := '';
  C := lbResultados.Canvas;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  C.Font.Style := [];
  LineH := C.TextHeight('Ag') + 2;
  W := lbResultados.ClientWidth - 50;
  if W < 200 then W := 600;
  HTexto := ContarLinhas(C, Txt, W) * C.TextHeight('Ag');
  { o destaque em negrito alarga algumas palavras: uma linha de folga }
  if FPalavras.Count > 0 then
    Inc(HTexto, LineH);
  Result := 34 + HTexto + 10;
  if (AObj is TItemParagrafoIA) and (TItemParagrafoIA(AObj).Motivo <> '') then
    Inc(Result, ALTURA_MOTIVO);
  if Result < 64 then
    Result := 64;
end;

procedure TFormPesquisaEscrituras.RecalcularAlturas(ALista: TWebListBox);
var
  I, NewH, CurH: Integer;
  Mudou: Boolean;
begin
  if (ALista = nil) or (not ALista.HandleAllocated) or (ALista.Items.Count = 0) then Exit;
  if (ALista = lbLeitor) and (LarguraTextoLeitor <> FLarguraLinhas) then
  begin
    MontarLinhasLeitor;
    Exit;
  end;
  Mudou := False;
  for I := 0 to ALista.Items.Count - 1 do
  begin
    if ALista = lbResultados then
      NewH := AlturaResultado(ALista.Items.Objects[I])
    else
      NewH := AlturaLinhaLeitor(I);
    CurH := SendMessage(ALista.Handle, LB_GETITEMHEIGHT, I, 0);
    if CurH <> NewH then
    begin
      SendMessage(ALista.Handle, LB_SETITEMHEIGHT, I, NewH);
      Mudou := True;
    end;
  end;
  if Mudou then
    ALista.Invalidate;
end;

procedure TFormPesquisaEscrituras.lbResultadosMeasureItem(Control: TWinControl;
  Index: Integer; var Height: Integer);
begin
  Height := AlturaResultado(ItemResultado(Index));
end;

procedure TFormPesquisaEscrituras.lbResultadosDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Obj: TObject;
  Grupo: TItemGrupoPesquisa;
  Bib: TItemBuscaBiblia;
  Par: TItemParagrafoMsg;
  CardR, BarR, BadgeR, HeaderR, TxtR: TRect;
  Sel: Boolean;
  BadgeStr, HeaderStr, Motivo: string;
  CorBarra, CorBadge: TColor;
begin
  C := lbResultados.Canvas;
  C.Brush.Color := CLR_FUNDO_LISTA;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  Obj := ItemResultado(Index);
  if Obj = nil then Exit;

  if Obj is TItemGrupoPesquisa then
  begin
    Grupo := TItemGrupoPesquisa(Obj);
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    if Grupo.Total > Grupo.Qtd then
      HeaderStr := Format('%s   '#149'   %d (mostrando %d)', [UpperCase(Grupo.Titulo), Grupo.Total, Grupo.Qtd])
    else
      HeaderStr := Format('%s   '#149'   %d', [UpperCase(Grupo.Titulo), Grupo.Total]);
    C.TextOut(Rect.Left + 14, Rect.Top + 10, HeaderStr);
    C.Pen.Color := RGB(203, 213, 225);
    C.MoveTo(Rect.Left + 20 + C.TextWidth(HeaderStr), Rect.Top + 17);
    C.LineTo(Rect.Right - 12, Rect.Top + 17);
    Exit;
  end;

  Sel := odSelected in State;
  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 3, Rect.Right - 10, Rect.Bottom - 3);
  if Sel then
    DrawSmoothRoundRect(C, CardR, 8, RGB(239, 246, 255), RGB(37, 99, 235), 2)
  else if lbResultados.HotIndex = Index then
    DrawSmoothRoundRect(C, CardR, 8, RGB(248, 250, 252), RGB(147, 197, 253), 1)
  else
    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(226, 232, 240), 1);

  Bib := nil;
  Par := nil;
  Motivo := '';
  if Obj is TItemBuscaBiblia then
  begin
    Bib := TItemBuscaBiblia(Obj);
    CorBarra := RGB(37, 99, 235);
    CorBadge := RGB(30, 58, 138);
    BadgeStr := Bib.Referencia;
    HeaderStr := 'B'#237'blia Sagrada (ARC)';
  end
  else
  begin
    Par := TItemParagrafoMsg(Obj);
    CorBarra := RGB(217, 119, 6);
    CorBadge := RGB(33, 61, 138);
    BadgeStr := #167' ' + IntToStr(Par.NumParagrafo);
    if Par is TItemParagrafoIA then
    begin
      Motivo := TItemParagrafoIA(Par).Motivo;
      if TItemParagrafoIA(Par).Posicao > 0 then
      begin
        { o mesmo numero que o resumo cita entre colchetes }
        CorBadge := RGB(180, 83, 9);
        BadgeStr := Format('[%d]  '#149'  '#167' %d', [TItemParagrafoIA(Par).Posicao, Par.NumParagrafo]);
      end;
    end;
    HeaderStr := Par.TituloMensagem;
    if Par.DataFormatada <> '' then
      HeaderStr := HeaderStr + '  (' + Par.DataFormatada + ')';
    if Par.LocalSermao <> '' then
      HeaderStr := HeaderStr + '  '#149'  ' + Par.LocalSermao;
  end;

  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 5, CardR.Left + 6, CardR.Bottom - 5);
  C.Brush.Style := bsSolid;
  C.Brush.Color := CorBarra;
  C.FillRect(BarR);

  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  BadgeR := Classes.Rect(CardR.Left + 14, CardR.Top + 7,
    CardR.Left + 28 + C.TextWidth(BadgeStr), CardR.Top + 25);
  DrawSmoothRoundRect(C, BadgeR, 5, CorBadge, CorBadge, 1);
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  C.Font.Color := RGB(30, 41, 59);
  HeaderR := Classes.Rect(BadgeR.Right + 10, CardR.Top + 7, CardR.Right - 12, CardR.Top + 25);
  DrawText(C.Handle, PChar(HeaderStr), Length(HeaderStr), HeaderR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  TxtR := Classes.Rect(CardR.Left + 16, CardR.Top + 31, CardR.Right - 14, CardR.Bottom - 6);
  if Motivo <> '' then
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(180, 83, 9);
    HeaderR := Classes.Rect(TxtR.Left, TxtR.Top - 2, TxtR.Right, TxtR.Top + ALTURA_MOTIVO - 3);
    DrawText(C.Handle, PChar(Motivo), Length(Motivo), HeaderR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
    Inc(TxtR.Top, ALTURA_MOTIVO);
  end;
  if Bib <> nil then
    DesenharTextoComDestaque(C, TxtR, TrechoCard(Bib.Texto), FPalavras, RGB(15, 23, 42), 9)
  else
    DesenharTextoComDestaque(C, TxtR, TrechoCard(Par.Texto), FPalavras, RGB(15, 23, 42), 9);
end;

procedure TFormPesquisaEscrituras.lbResultadosClick(Sender: TObject);
var
  Obj: TObject;
begin
  Obj := ItemResultado(lbResultados.ItemIndex);
  if Obj is TItemGrupoPesquisa then
  begin
    { cabecalho nao e selecionavel: pula para o proximo item }
    if lbResultados.ItemIndex + 1 < lbResultados.Items.Count then
    begin
      lbResultados.ItemIndex := lbResultados.ItemIndex + 1;
      Obj := ItemResultado(lbResultados.ItemIndex);
    end
    else
      Exit;
  end;
  CarregarLeitor(Obj);
end;

procedure TFormPesquisaEscrituras.lbResultadosDblClick(Sender: TObject);
begin
  btnEnviarPreviewClick(Self);
end;

procedure TFormPesquisaEscrituras.lbResultadosKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if ssCtrl in Shift then
      btnProjetarVivoClick(Self)
    else
      btnEnviarPreviewClick(Self);
  end
  else if (Key = VK_UP) and (lbResultados.ItemIndex <= 0) then
  begin
    Key := 0;
    FocarConsulta;
  end
  else if (Key = VK_RIGHT) and (lbLeitor.Items.Count > 0) then
  begin
    Key := 0;
    lbLeitor.SetFocus;
  end;
end;

{ ------------------------------------------------------------------ }
{ Leitor com contexto                                                }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.CarregarLeitor(AItem: TObject);
begin
  if AItem is TItemParagrafoMsg then
    CarregarContextoMensagem(TItemParagrafoMsg(AItem), TItemParagrafoMsg(AItem).NumParagrafo)
  else if AItem is TItemBuscaBiblia then
    CarregarContextoBiblia(TItemBuscaBiblia(AItem), TItemBuscaBiblia(AItem).Versiculo)
  else
  begin
    LimparLinhasLeitor;
    LimparListaObjetos(FLeitor);
    FLeitorFoco := -1;
  end;
  AtualizarCabecalhoLeitor;
  AtualizarBotoesAcao;
end;

procedure TFormPesquisaEscrituras.CarregarContextoMensagem(AModelo: TItemParagrafoMsg;
  ANumPar: Integer);
var
  qr: TIB_Query;
  It: TItemParagrafoMsg;
  IdMsg: Integer;
begin
  IdMsg := AModelo.IDMensagem;
  lbLeitor.Items.BeginUpdate;
  try
    LimparLinhasLeitor;
    { o modelo pode ser um item do proprio leitor: copia antes de limpar }
    It := TItemParagrafoMsg.Create;
    It.IDParagrafo := AModelo.IDParagrafo;
    It.IDMensagem := AModelo.IDMensagem;
    It.CodigoMensagem := AModelo.CodigoMensagem;
    It.TituloMensagem := AModelo.TituloMensagem;
    It.DataFormatada := AModelo.DataFormatada;
    It.LocalSermao := AModelo.LocalSermao;
    It.Traducao := AModelo.Traducao;
    It.Ano := AModelo.Ano;
    It.NumParagrafo := AModelo.NumParagrafo;
    It.Texto := AModelo.Texto;
    LimparListaObjetos(FLeitor);
    FLeitorFoco := -1;
    try
      if (IdMsg > 0) and (dmDados <> nil) and dmDados.cnMestre.Connected then
      begin
        qr := TIB_Query.Create(nil);
        try
          qr.IB_Connection := dmDados.cnMestre;
          qr.IB_Transaction := dmDados.IB_Transaction1;
          qr.SQL.Text := Format('SELECT ID_PARAGRAFO, NUM_PARAGRAFO, TEXTO FROM WMB_PARAGRAFOS ' +
            'WHERE ID_MENSAGEM = %d AND NUM_PARAGRAFO BETWEEN %d AND %d ORDER BY NUM_PARAGRAFO',
            [IdMsg, ANumPar - CONTEXTO_PAR, ANumPar + CONTEXTO_PAR]);
          qr.Open;
          while not qr.Eof do
          begin
            AModelo := TItemParagrafoMsg.Create;
            AModelo.IDMensagem := It.IDMensagem;
            AModelo.CodigoMensagem := It.CodigoMensagem;
            AModelo.TituloMensagem := It.TituloMensagem;
            AModelo.DataFormatada := It.DataFormatada;
            AModelo.LocalSermao := It.LocalSermao;
            AModelo.Traducao := It.Traducao;
            AModelo.Ano := It.Ano;
            AModelo.IDParagrafo := qr.FieldByName('ID_PARAGRAFO').AsInteger;
            AModelo.NumParagrafo := qr.FieldByName('NUM_PARAGRAFO').AsInteger;
            AModelo.Texto := qr.FieldByName('TEXTO').AsString;
            if AModelo.NumParagrafo = ANumPar then
              FLeitorFoco := FLeitor.Count;
            FLeitor.Add(AModelo);
            qr.Next;
          end;
          qr.Close;
        finally
          qr.Free;
        end;
      end;
      if FLeitor.Count = 0 then
      begin
        FLeitor.Add(It);
        It := nil;
        FLeitorFoco := 0;
      end;
    finally
      It.Free;
    end;
  finally
    lbLeitor.Items.EndUpdate;
  end;
  MontarLinhasLeitor;
  PosicionarLeitorNoFoco;
end;

procedure TFormPesquisaEscrituras.CarregarContextoBiblia(AModelo: TItemBuscaBiblia;
  AVersiculo: Integer);
var
  qr: TIB_Query;
  It: TItemBuscaBiblia;
  IdLivro, Cap: Integer;
begin
  IdLivro := AModelo.IDLivro;
  Cap := AModelo.Capitulo;
  lbLeitor.Items.BeginUpdate;
  try
    LimparLinhasLeitor;
    LimparListaObjetos(FLeitor);
    FLeitorFoco := -1;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := Format(
        'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, CAPITULO, ' +
        'VERSICULO, REFERENCIA, TEXTO FROM BIBLIA_VERSICULOS ' +
        'WHERE ID_LIVRO = %d AND CAPITULO = %d AND VERSICULO BETWEEN %d AND %d ORDER BY VERSICULO',
        [IdLivro, Cap, AVersiculo - CONTEXTO_VERS, AVersiculo + CONTEXTO_VERS]);
      qr.Open;
      while not qr.Eof do
      begin
        It := TItemBuscaBiblia.Create;
        It.IDVersiculo := qr.FieldByName('ID_VERSICULO').AsInteger;
        It.IDLivro := qr.FieldByName('ID_LIVRO').AsInteger;
        It.NomeLivro := qr.FieldByName('NOME_LIVRO').AsString;
        It.Abreviacao := qr.FieldByName('ABREVIACAO').AsString;
        It.Testamento := qr.FieldByName('TESTAMENTO').AsString;
        It.Capitulo := qr.FieldByName('CAPITULO').AsInteger;
        It.Versiculo := qr.FieldByName('VERSICULO').AsInteger;
        It.Referencia := qr.FieldByName('REFERENCIA').AsString;
        It.Texto := qr.FieldByName('TEXTO').AsString;
        if It.Versiculo = AVersiculo then
          FLeitorFoco := FLeitor.Count;
        FLeitor.Add(It);
        qr.Next;
      end;
      qr.Close;
    finally
      qr.Free;
    end;
  finally
    lbLeitor.Items.EndUpdate;
  end;
  MontarLinhasLeitor;
  PosicionarLeitorNoFoco;
end;

function TFormPesquisaEscrituras.ItemEmFoco: TObject;
begin
  if (lbLeitor.ItemIndex >= 0) and (lbLeitor.ItemIndex < lbLeitor.Items.Count) then
    Result := lbLeitor.Items.Objects[lbLeitor.ItemIndex]
  else if (FLeitorFoco >= 0) and (FLeitorFoco < FLeitor.Count) then
    Result := TObject(FLeitor[FLeitorFoco])
  else
  begin
    Result := ItemResultado(lbResultados.ItemIndex);
    if Result is TItemGrupoPesquisa then
      Result := nil;
  end;
end;

procedure TFormPesquisaEscrituras.AtualizarCabecalhoLeitor;
var
  Obj: TObject;
  Par: TItemParagrafoMsg;
  Bib: TItemBuscaBiblia;
  S: string;
begin
  Obj := nil;
  if FLeitor.Count > 0 then
    Obj := TObject(FLeitor[0]);
  if Obj is TItemParagrafoMsg then
  begin
    Par := TItemParagrafoMsg(Obj);
    lblLeitorTitulo.Caption := Par.TituloMensagem;
    S := Par.DataFormatada;
    if Par.LocalSermao <> '' then
    begin
      if S <> '' then S := S + '   '#149'   ';
      S := S + Par.LocalSermao;
    end;
    if Par.Traducao <> '' then
    begin
      if S <> '' then S := S + '   '#149'   ';
      S := S + Par.Traducao;
    end;
    lblLeitorSub.Caption := S;
  end
  else if Obj is TItemBuscaBiblia then
  begin
    Bib := TItemBuscaBiblia(Obj);
    lblLeitorTitulo.Caption := Format('%s %d', [Bib.NomeLivro, Bib.Capitulo]);
    if SameText(Bib.Testamento, 'AT') then
      lblLeitorSub.Caption := 'B'#237'blia Sagrada (ARC)   '#149'   Velho Testamento'
    else
      lblLeitorSub.Caption := 'B'#237'blia Sagrada (ARC)   '#149'   Novo Testamento';
  end
  else
  begin
    lblLeitorTitulo.Caption := 'Leitor';
    lblLeitorSub.Caption := 'Escolha um resultado para ler com o contexto';
  end;
end;

procedure TFormPesquisaEscrituras.AtualizarBotoesAcao;
var
  Obj: TObject;
  TemItem, EhMsg: Boolean;
begin
  Obj := ItemEmFoco;
  TemItem := (Obj is TItemParagrafoMsg) or (Obj is TItemBuscaBiblia);
  EhMsg := Obj is TItemParagrafoMsg;
  btnEnviarPreview.Enabled := TemItem;
  btnProjetarVivo.Enabled := TemItem;
  btnAddAgenda.Enabled := TemItem and ((not EhMsg) or (TItemParagrafoMsg(Obj).IDMensagem > 0));
  btnAddEstudo.Enabled := TemItem;
  btnAbrirNaProjecao.Enabled := TemItem and ((not EhMsg) or (TItemParagrafoMsg(Obj).IDMensagem > 0));
  btnSelecaoPar.Enabled := EhMsg and (TItemParagrafoMsg(Obj).IDMensagem > 0);
  btnCopiar.Enabled := TemItem;
  btnLeitorAnt.Enabled := TemItem;
  btnLeitorProx.Enabled := TemItem;
  if EhMsg then
    btnAbrirNaProjecao.Caption := 'Abrir serm'#227'o na Proje'#231#227'o'
  else
    btnAbrirNaProjecao.Caption := 'Abrir cap'#237'tulo na Proje'#231#227'o';
end;

function TextoDoItemLeitor(AObj: TObject): string;
begin
  if AObj is TItemParagrafoMsg then
    Result := TItemParagrafoMsg(AObj).Texto
  else if AObj is TItemBuscaBiblia then
    Result := TItemBuscaBiblia(AObj).Texto
  else
    Result := '';
end;

function AlturaTextoLeitor(C: TCanvas; const ATexto: string; ALargura: Integer): Integer;
var
  R: TRect;
begin
  R := Classes.Rect(0, 0, ALargura, 0);
  DrawText(C.Handle, PChar(ATexto), Length(ATexto), R, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  Result := R.Bottom - R.Top;
end;

{ Quebra ATexto em pedacos que cabem em AMaxPrimeiro (o primeiro) e AMaxDemais (os outros)
  pixels de altura, sempre em fim de linha. A altura de cada pedaco vai em Objects.
  Cada medicao com DrawText custa uns 7 ms na fonte Inter; por isso as linhas sao calculadas
  com uma medicao so do paragrafo e o DrawText apenas confere cada pedaco. }
procedure QuebrarTextoLeitor(C: TCanvas; const ATexto: string; ALargura, AMaxPrimeiro,
  AMaxDemais: Integer; APedacos: TStrings);
var
  T, Pedaco: string;
  Larguras: array of Integer;   { largura do texto ate cada caractere }
  Fins: array of Integer;       { onde termina cada linha do pedaco atual }
  Tam: TSize;
  N, Ini, Prox, Ult, I, K, Linhas, AltLinha, Altura, Limite: Integer;
begin
  APedacos.Clear;
  AltLinha := C.TextHeight('Ag');
  T := Trim(ATexto);
  N := Length(T);
  if N = 0 then
  begin
    APedacos.AddObject('', TObject(AltLinha));
    Exit;
  end;
  SetLength(Larguras, N + 1);
  Larguras[0] := 0;
  GetTextExtentExPoint(C.Handle, PChar(T), N, 0, nil, @Larguras[1], Tam);
  Limite := AMaxPrimeiro;
  Ini := 1;
  while Ini <= N do
  begin
    Linhas := Max(1, Limite div AltLinha);
    SetLength(Fins, Linhas);
    K := 0;
    Prox := Ini;
    while (K < Linhas) and (Prox <= N) do
    begin
      { ultima palavra que cabe na linha; a que for maior que a linha fica sozinha nela }
      Ult := 0;
      for I := Prox to N do
        if (I = N) or (T[I + 1] = ' ') then
        begin
          if (Ult > 0) and (Larguras[I] - Larguras[Prox - 1] > ALargura) then Break;
          Ult := I;
        end;
      Fins[K] := Ult;
      Inc(K);
      Prox := Ult + 1;
      while (Prox <= N) and (T[Prox] = ' ') do
        Inc(Prox);
    end;
    { quem decide e a mesma medicao da pintura: se nao couber, tira uma linha }
    repeat
      Dec(K);
      Pedaco := TrimRight(Copy(T, Ini, Fins[K] - Ini + 1));
      Altura := AlturaTextoLeitor(C, Pedaco, ALargura);
    until (K = 0) or (Altura <= Limite);
    APedacos.AddObject(Pedaco, TObject(Altura));
    Ini := Fins[K] + 1;
    while (Ini <= N) and (T[Ini] = ' ') do
      Inc(Ini);
    Limite := AMaxDemais;
  end;
end;

function TFormPesquisaEscrituras.LarguraTextoLeitor: Integer;
begin
  { mede sempre como se a barra de rolagem estivesse visivel: a largura nao muda quando ela aparece }
  Result := lbLeitor.ClientWidth - 40;
  if (not lbLeitor.HandleAllocated) or
     ((GetWindowLong(lbLeitor.Handle, GWL_STYLE) and WS_VSCROLL) = 0) then
    Dec(Result, GetSystemMetrics(SM_CXVSCROLL));
  if Result < 160 then
    Result := 160;
end;

function TFormPesquisaEscrituras.AlturaLinhaLeitor(AIndex: Integer): Integer;
var
  L: TLinhaLeitor;
begin
  Result := 56;
  if (AIndex < 0) or (AIndex >= FLinhasLeitor.Count) then Exit;
  L := TLinhaLeitor(FLinhasLeitor[AIndex]);
  Result := L.AlturaTexto;
  if L.Primeira then
    Inc(Result, LEITOR_TOPO_1A)
  else
    Inc(Result, LEITOR_TOPO_CONT);
  if L.Ultima then
    Inc(Result, LEITOR_BASE);
  if L.Primeira and L.Ultima and (Result < 56) then
    Result := 56;
  if Result > LEITOR_ALTURA_MAX then
    Result := LEITOR_ALTURA_MAX;
end;

procedure TFormPesquisaEscrituras.LimparLinhasLeitor;
begin
  lbLeitor.Items.Clear;
  LimparListaObjetos(FLinhasLeitor);
end;

procedure TFormPesquisaEscrituras.MontarLinhasLeitor;
var
  SelObj, TopoObj: TObject;
  Pedacos: TStringList;
  C: TCanvas;
  I, J, MaxTexto: Integer;
  L: TLinhaLeitor;
begin
  SelObj := nil;
  TopoObj := nil;
  if (lbLeitor.ItemIndex >= 0) and (lbLeitor.ItemIndex < lbLeitor.Items.Count) then
    SelObj := lbLeitor.Items.Objects[lbLeitor.ItemIndex];
  if (lbLeitor.TopIndex >= 0) and (lbLeitor.TopIndex < lbLeitor.Items.Count) then
    TopoObj := lbLeitor.Items.Objects[lbLeitor.TopIndex];
  FLarguraLinhas := LarguraTextoLeitor;
  C := lbLeitor.Canvas;
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := FONTE_LEITOR;
  C.Font.Style := [];
  { folga de uma linha de texto para o arredondamento da medicao }
  MaxTexto := LEITOR_ALTURA_MAX - LEITOR_BASE - C.TextHeight('Ag');
  Pedacos := TStringList.Create;
  lbLeitor.Items.BeginUpdate;
  try
    LimparLinhasLeitor;
    for I := 0 to FLeitor.Count - 1 do
    begin
      QuebrarTextoLeitor(C, TextoDoItemLeitor(TObject(FLeitor[I])), FLarguraLinhas,
        MaxTexto - LEITOR_TOPO_1A, MaxTexto - LEITOR_TOPO_CONT, Pedacos);
      for J := 0 to Pedacos.Count - 1 do
      begin
        L := TLinhaLeitor.Create;
        L.Item := TObject(FLeitor[I]);
        L.Texto := Pedacos[J];
        L.AlturaTexto := Integer(Pedacos.Objects[J]);
        L.Primeira := J = 0;
        L.Ultima := J = Pedacos.Count - 1;
        { na TList antes do AddObject: o WM_MEASUREITEM chega durante o AddObject }
        FLinhasLeitor.Add(L);
        lbLeitor.Items.AddObject('', L.Item);
      end;
    end;
  finally
    lbLeitor.Items.EndUpdate;
    Pedacos.Free;
  end;
  { selecao antes do topo: rolar ja repinta as linhas, que precisam saber qual paragrafo esta selecionado }
  if SelObj <> nil then
    for I := 0 to FLinhasLeitor.Count - 1 do
      if TLinhaLeitor(FLinhasLeitor[I]).Item = SelObj then
      begin
        lbLeitor.ItemIndex := I;
        Break;
      end;
  if TopoObj <> nil then
    for I := 0 to FLinhasLeitor.Count - 1 do
      if TLinhaLeitor(FLinhasLeitor[I]).Item = TopoObj then
      begin
        lbLeitor.TopIndex := I;
        Break;
      end;
  lbLeitor.Invalidate;
end;

function TFormPesquisaEscrituras.PrimeiraLinhaLeitor(AIndiceItem: Integer): Integer;
var
  I: Integer;
  Obj: TObject;
begin
  Result := -1;
  if (AIndiceItem < 0) or (AIndiceItem >= FLeitor.Count) then Exit;
  Obj := TObject(FLeitor[AIndiceItem]);
  for I := 0 to FLinhasLeitor.Count - 1 do
    if TLinhaLeitor(FLinhasLeitor[I]).Item = Obj then
    begin
      Result := I;
      Exit;
    end;
end;

procedure TFormPesquisaEscrituras.PosicionarLeitorNoFoco;
var
  I, Foco, Topo, Altura: Integer;
begin
  if FLeitorFoco < 0 then Exit;
  Foco := PrimeiraLinhaLeitor(FLeitorFoco);
  Topo := Max(0, PrimeiraLinhaLeitor(Max(0, FLeitorFoco - 1)));
  { O paragrafo anterior da contexto, mas ocupa no maximo um terco da altura:
    se for longo, empurraria o escolhido para fora da tela }
  Altura := 0;
  for I := Topo to Foco - 1 do
    Inc(Altura, AlturaLinhaLeitor(I));
  while (Topo < Foco) and (Altura > lbLeitor.ClientHeight div 3) do
  begin
    Dec(Altura, AlturaLinhaLeitor(Topo));
    Inc(Topo);
  end;
  lbLeitor.ItemIndex := Foco;
  lbLeitor.TopIndex := Topo;
  lbLeitor.Invalidate;
end;

procedure TFormPesquisaEscrituras.lbLeitorMeasureItem(Control: TWinControl;
  Index: Integer; var Height: Integer);
begin
  Height := AlturaLinhaLeitor(Index);
end;

procedure TFormPesquisaEscrituras.lbLeitorDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  L: TLinhaLeitor;
  Obj: TObject;
  CardR, BadgeR, TxtR: TRect;
  Foco, Sel: Boolean;
  BadgeStr: string;
  Fundo, Borda: TColor;
begin
  C := lbLeitor.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);
  if (Index < 0) or (Index >= FLinhasLeitor.Count) then Exit;
  L := TLinhaLeitor(FLinhasLeitor[Index]);
  Obj := L.Item;
  if Obj = nil then Exit;
  Foco := (FLeitorFoco >= 0) and (FLeitorFoco < FLeitor.Count) and (TObject(FLeitor[FLeitorFoco]) = Obj);
  { o paragrafo inteiro aparece selecionado, mesmo ocupando varias linhas }
  Sel := (lbLeitor.ItemIndex >= 0) and (lbLeitor.ItemIndex < lbLeitor.Items.Count) and
    (lbLeitor.Items.Objects[lbLeitor.ItemIndex] = Obj);
  if Obj is TItemParagrafoMsg then
    BadgeStr := #167' ' + IntToStr(TItemParagrafoMsg(Obj).NumParagrafo)
  else
    BadgeStr := 'v. ' + IntToStr(TItemBuscaBiblia(Obj).Versiculo);
  if Foco then
    Fundo := RGB(255, 251, 235)
  else
    Fundo := clWhite;
  if Sel then
    Borda := RGB(37, 99, 235)
  else if Foco then
    Borda := RGB(252, 211, 77)
  else
    Borda := RGB(241, 245, 249);

  { o cartao continua por cima/por baixo quando o paragrafo segue na linha vizinha;
    o recorte deixa so a parte desta linha }
  CardR := Classes.Rect(Rect.Left + 6, Rect.Top + 3, Rect.Right - 6, Rect.Bottom - 3);
  if not L.Primeira then
    CardR.Top := Rect.Top - 16;
  if not L.Ultima then
    CardR.Bottom := Rect.Bottom + 16;
  IntersectClipRect(C.Handle, Rect.Left, Rect.Top, Rect.Right, Rect.Bottom);
  try
    if Sel then
      DrawSmoothRoundRect(C, CardR, 8, Fundo, Borda, 2)
    else
      DrawSmoothRoundRect(C, CardR, 8, Fundo, Borda, 1);

    C.Font.Name := ObterNomeFonte;
    if L.Primeira then
    begin
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      BadgeR := Classes.Rect(CardR.Left + 10, CardR.Top + 7, CardR.Left + 22 + C.TextWidth(BadgeStr), CardR.Top + 23);
      if Foco then
        DrawSmoothRoundRect(C, BadgeR, 4, RGB(217, 119, 6), RGB(217, 119, 6), 1)
      else
        DrawSmoothRoundRect(C, BadgeR, 4, RGB(226, 232, 240), RGB(226, 232, 240), 1);
      C.Brush.Style := bsClear;
      if Foco then
        C.Font.Color := clWhite
      else
        C.Font.Color := RGB(71, 85, 105);
      DrawText(C.Handle, PChar(BadgeStr), Length(BadgeStr), BadgeR,
        DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;

    C.Brush.Style := bsClear;
    C.Font.Size := FONTE_LEITOR;
    C.Font.Style := [];
    C.Font.Color := RGB(30, 41, 59);
    if L.Primeira then
      TxtR.Top := Rect.Top + LEITOR_TOPO_1A
    else
      TxtR.Top := Rect.Top + LEITOR_TOPO_CONT;
    TxtR.Left := Rect.Left + 18;
    TxtR.Right := TxtR.Left + FLarguraLinhas;
    TxtR.Bottom := Rect.Bottom;
    DrawText(C.Handle, PChar(L.Texto), Length(L.Texto), TxtR,
      DT_LEFT or DT_TOP or DT_WORDBREAK or DT_NOPREFIX);
  finally
    SelectClipRgn(C.Handle, 0);
  end;
  { o VCL desenha o retangulo de foco por cima (XOR): desenhar de novo o apaga }
  if odFocused in State then
    C.DrawFocusRect(Rect);
end;

procedure TFormPesquisaEscrituras.lbLeitorClick(Sender: TObject);
begin
  lbLeitor.Invalidate;   { o paragrafo selecionado pode ocupar varias linhas }
  AtualizarBotoesAcao;
end;

procedure TFormPesquisaEscrituras.lbLeitorDblClick(Sender: TObject);
begin
  btnEnviarPreviewClick(Self);
end;

procedure TFormPesquisaEscrituras.lbLeitorKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if ssCtrl in Shift then
      btnProjetarVivoClick(Self)
    else
      btnEnviarPreviewClick(Self);
  end
  else if Key = VK_LEFT then
  begin
    Key := 0;
    lbResultados.SetFocus;
  end;
end;

procedure TFormPesquisaEscrituras.btnLeitorAntClick(Sender: TObject);
var
  Obj: TObject;
begin
  Obj := ItemEmFoco;
  if Obj is TItemParagrafoMsg then
  begin
    if TItemParagrafoMsg(Obj).NumParagrafo > 1 then
      CarregarContextoMensagem(TItemParagrafoMsg(Obj), TItemParagrafoMsg(Obj).NumParagrafo - 1);
  end
  else if Obj is TItemBuscaBiblia then
  begin
    if TItemBuscaBiblia(Obj).Versiculo > 1 then
      CarregarContextoBiblia(TItemBuscaBiblia(Obj), TItemBuscaBiblia(Obj).Versiculo - 1);
  end;
  AtualizarBotoesAcao;
end;

procedure TFormPesquisaEscrituras.btnLeitorProxClick(Sender: TObject);
var
  Obj: TObject;
  Antes: Integer;
begin
  Obj := ItemEmFoco;
  Antes := FLeitor.Count;
  if Obj is TItemParagrafoMsg then
    CarregarContextoMensagem(TItemParagrafoMsg(Obj), TItemParagrafoMsg(Obj).NumParagrafo + 1)
  else if Obj is TItemBuscaBiblia then
    CarregarContextoBiblia(TItemBuscaBiblia(Obj), TItemBuscaBiblia(Obj).Versiculo + 1);
  { passou do fim: fica no ultimo que existe }
  if (FLeitorFoco < 0) and (FLeitor.Count > 0) and (Antes > 0) then
  begin
    FLeitorFoco := FLeitor.Count - 1;
    lbLeitor.ItemIndex := PrimeiraLinhaLeitor(FLeitorFoco);
    lbLeitor.Invalidate;
  end;
  AtualizarBotoesAcao;
end;

{ ------------------------------------------------------------------ }
{ Acoes                                                              }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.EnviarAoPreview(AItem: TObject; AProjetar: Boolean);
var
  P: TFormBibliaMens;
  Par: TItemParagrafoMsg;
  Bib: TItemBuscaBiblia;
begin
  if not ((AItem is TItemParagrafoMsg) or (AItem is TItemBuscaBiblia)) then Exit;
  P := ObterProjecao(False, Self);
  if P = nil then Exit;
  if AItem is TItemParagrafoMsg then
  begin
    Par := TItemParagrafoMsg(AItem);
    P.DefinirItemPreview(
      Format(#167'%d - %s (%d)', [Par.NumParagrafo, Par.TituloMensagem, Par.Ano]),
      'WMB ' + Par.Traducao, Par.TituloMensagem, Par.Ano, Par.NumParagrafo, Par.Texto,
      Par.IDMensagem);
    if AProjetar then
    begin
      P.ProjetarPreviewAtual(False);
      DefinirStatus(Format('No ar: '#167'%d - %s', [Par.NumParagrafo, Par.TituloMensagem]));
    end
    else
      DefinirStatus(Format('Enviado ao Preview da Proje'#231#227'o: '#167'%d - %s   (F5 projeta)',
        [Par.NumParagrafo, Par.TituloMensagem]));
  end
  else
  begin
    Bib := TItemBuscaBiblia(AItem);
    P.DefinirItemPreview(Bib.Referencia, Bib.Testamento, Bib.NomeLivro, Bib.Capitulo,
      Bib.Versiculo, Bib.Texto);
    if AProjetar then
    begin
      P.ProjetarPreviewAtual(False);
      DefinirStatus('No ar: ' + Bib.Referencia);
    end
    else
      DefinirStatus('Enviado ao Preview da Proje'#231#227'o: ' + Bib.Referencia + '   (F5 projeta)');
  end;
end;

procedure TFormPesquisaEscrituras.btnEnviarPreviewClick(Sender: TObject);
begin
  EnviarAoPreview(ItemEmFoco, False);
end;

procedure TFormPesquisaEscrituras.btnProjetarVivoClick(Sender: TObject);
begin
  EnviarAoPreview(ItemEmFoco, True);
end;

procedure TFormPesquisaEscrituras.NotificarAgendaAlterada;
begin
  if FormBibliaMens <> nil then
    FormBibliaMens.RecarregarFilaCulto;
end;

procedure TFormPesquisaEscrituras.btnAddAgendaClick(Sender: TObject);
var
  Obj: TObject;
  Par: TItemParagrafoMsg;
  Bib: TItemBuscaBiblia;
begin
  Obj := ItemEmFoco;
  if Obj is TItemParagrafoMsg then
  begin
    Par := TItemParagrafoMsg(Obj);
    if Par.IDMensagem <= 0 then Exit;
    if AgendaAdicionarItem('MENSAGEM', Trim(Par.TituloMensagem),
         Format(#167'%d - %s (%d) ('#167'%d)', [Par.NumParagrafo, Trim(Par.TituloMensagem), Par.Ano, Par.NumParagrafo]),
         Par.IDMensagem, IntToStr(Par.NumParagrafo)) > 0 then
    begin
      NotificarAgendaAlterada;
      DefinirStatus(Format('Adicionado '#224' Agenda do Culto: '#167'%d - %s', [Par.NumParagrafo, Par.TituloMensagem]));
    end;
  end
  else if Obj is TItemBuscaBiblia then
  begin
    Bib := TItemBuscaBiblia(Obj);
    if AgendaAdicionarItem('BIBLIA', Trim(Bib.Referencia), 'B'#237'blia Sagrada (ARC)', 0,
         Trim(Bib.Referencia)) > 0 then
    begin
      NotificarAgendaAlterada;
      DefinirStatus('Adicionado '#224' Agenda do Culto: ' + Bib.Referencia);
    end;
  end;
end;

procedure TFormPesquisaEscrituras.btnAddEstudoClick(Sender: TObject);
var
  Obj: TObject;
  Par: TItemParagrafoMsg;
  Bib: TItemBuscaBiblia;
begin
  Obj := ItemEmFoco;
  if Obj is TItemParagrafoMsg then
  begin
    Par := TItemParagrafoMsg(Obj);
    AdicionarItemAoEstudoAtivo('MENSAGEM',
      Format('%s (%s) - '#167'%d', [Par.TituloMensagem, Par.DataFormatada, Par.NumParagrafo]),
      Par.Traducao, Par.CodigoMensagem, Par.NumParagrafo, 0, Par.Ano, Par.NumParagrafo, Par.Texto, True);
  end
  else if Obj is TItemBuscaBiblia then
  begin
    Bib := TItemBuscaBiblia(Obj);
    AdicionarItemAoEstudoAtivo('BIBLIA', Bib.Referencia, Bib.NomeLivro + ' (ARC)', '', 0,
      Bib.IDLivro, Bib.Capitulo, Bib.Versiculo, Bib.Texto, True);
  end;
  AtualizarEstudoAtivoInfo;
end;

procedure TFormPesquisaEscrituras.btnAbrirNaProjecaoClick(Sender: TObject);
var
  Obj: TObject;
  P: TFormBibliaMens;
begin
  Obj := ItemEmFoco;
  if not ((Obj is TItemParagrafoMsg) or (Obj is TItemBuscaBiblia)) then Exit;
  P := ObterProjecao(True, Self);
  if P = nil then Exit;
  if Obj is TItemParagrafoMsg then
    P.AbrirMensagemNoLeitor(TItemParagrafoMsg(Obj).IDMensagem, TItemParagrafoMsg(Obj).NumParagrafo)
  else
    P.AbrirCapituloBiblia(TItemBuscaBiblia(Obj).IDLivro, TItemBuscaBiblia(Obj).Capitulo,
      TItemBuscaBiblia(Obj).Versiculo);
end;

procedure TFormPesquisaEscrituras.AbrirFormSelecaoParagrafos(const AMsgId: Integer;
  const ACodigo, ATitulo, AData, ALocal: string;
  const AParFoco: Integer; const AResumo: string);
var
  F: TFormSelecaoParagrafosMsg;
begin
  { a selecao projeta pela Projecao: garante que ela exista }
  ObterProjecao(False, Self);
  F := TFormSelecaoParagrafosMsg.Create(Self);
  try
    F.AbrirMensagemFocada(AMsgId, ACodigo, ATitulo, AData, ALocal, AParFoco, AResumo);
  finally
    FreeAndNil(F);
  end;
end;

procedure TFormPesquisaEscrituras.btnSelecaoParClick(Sender: TObject);
var
  Obj: TObject;
  Par: TItemParagrafoMsg;
begin
  Obj := ItemEmFoco;
  if not (Obj is TItemParagrafoMsg) then Exit;
  Par := TItemParagrafoMsg(Obj);
  if Par.IDMensagem <= 0 then Exit;
  AbrirFormSelecaoParagrafos(Par.IDMensagem, Par.CodigoMensagem, Par.TituloMensagem,
    Par.DataFormatada, Par.LocalSermao, Par.NumParagrafo, FUltimoResumoIA);
end;

procedure TFormPesquisaEscrituras.btnCopiarClick(Sender: TObject);
var
  Obj: TObject;
  S: string;
begin
  Obj := ItemEmFoco;
  if Obj is TItemParagrafoMsg then
    with TItemParagrafoMsg(Obj) do
      S := Format('%s (%s) - '#167'%d', [TituloMensagem, DataFormatada, NumParagrafo]) + #13#10 + Texto
  else if Obj is TItemBuscaBiblia then
    with TItemBuscaBiblia(Obj) do
      S := Referencia + ' (ARC)' + #13#10 + Texto
  else
    Exit;
  Clipboard.AsText := S;
  DefinirStatus('Copiado para a '#225'rea de transfer'#234'ncia.');
end;

{ ------------------------------------------------------------------ }
{ Estudos                                                            }
{ ------------------------------------------------------------------ }

procedure TFormPesquisaEscrituras.btnVerEstudosClick(Sender: TObject);
begin
  MostrarEstudos;
end;

procedure TFormPesquisaEscrituras.MostrarEstudos;
begin
  if (tabBarPesquisa <> nil) and (tsEstudos <> nil) then
    tabBarPesquisa.ActivateTab(tsEstudos.PageIndex)
  else if pgcPesquisa <> nil then
    pgcPesquisa.ActivePage := tsEstudos;
  AtualizarEstudoAtivoInfo;
end;

procedure TFormPesquisaEscrituras.AtualizarEstudoAtivoInfo;
begin
  if FEstudoAtivoID > 0 then
    lblEstudoAtivo.Caption := Format('%s  (%d itens)', [FEstudoAtivoTitulo, FItensEstudoAtivo.Count])
  else
    lblEstudoAtivo.Caption := 'Nenhum estudo aberto';
end;

procedure TFormPesquisaEscrituras.RecarregarEstudos;
var
  IdAtual: Integer;
begin
  if not FInicializado then Exit;
  IdAtual := FEstudoAtivoID;
  CarregarListaEstudos;
  if IdAtual > 0 then
    AbrirEstudoPorID(IdAtual, False);
  AtualizarEstudoAtivoInfo;
end;

procedure TFormPesquisaEscrituras.AbrirEstudoPorID(AIdEstudo: Integer; AProjetarPrimeiro: Boolean);
var
  I: Integer;
  Item: TItemEstudoCab;
begin
  GarantirInicializacao;
  MostrarEstudos;
  if (AIdEstudo <= 0) or (lbEstudos = nil) then Exit;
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
        if AProjetarPrimeiro then
          EnviarItemEstudo(True);
      end;
      Break;
    end;
  end;
  AtualizarEstudoAtivoInfo;
end;

procedure TFormPesquisaEscrituras.EnviarItemEstudo(AProjetar: Boolean);
var
  Item: TItemEstudoDet;
  P: TFormBibliaMens;
begin
  if (lbItensEstudo.ItemIndex < 0) or
     (lbItensEstudo.ItemIndex >= lbItensEstudo.Items.Count) then Exit;
  Item := TItemEstudoDet(lbItensEstudo.Items.Objects[lbItensEstudo.ItemIndex]);
  if Item = nil then Exit;
  P := ObterProjecao(False, Self);
  if P = nil then Exit;
  if SameText(Item.TipoItem, 'MENSAGEM') then
    P.DefinirItemPreview(Item.Referencia, 'WMB ' + Item.Subtitulo,
      Item.Subtitulo, Max(1947, Item.Capitulo), Max(1, Item.NumParagrafo), Item.Texto)
  else
    P.DefinirItemPreview(Item.Referencia, 'NT', Item.Subtitulo,
      Max(1, Item.Capitulo), Max(1, Item.Versiculo), Item.Texto);
  if AProjetar then
    P.ProjetarPreviewAtual(False);
end;

procedure TFormPesquisaEscrituras.btnEstudoAddAgendaClick(Sender: TObject);
begin
  if FEstudoAtivoID <= 0 then
  begin
    WebAlerta('Abra um estudo na lista antes de mand'#225'-lo para a Agenda do Culto.', TITULO_ABA_PESQUISA);
    Exit;
  end;
  if AgendaAdicionarItem('MENSAGEM', Trim(FEstudoAtivoTitulo), 'Estudo / Roteiro',
       FEstudoAtivoID, 'ESTUDO:' + IntToStr(FEstudoAtivoID)) > 0 then
  begin
    NotificarAgendaAlterada;
    WebSucesso('Estudo "' + Trim(FEstudoAtivoTitulo) + '" adicionado '#224' Agenda do Culto! ' +
      'Na Proje'#231#227'o, os itens dele aparecem na Fila do culto.');
  end;
end;

function TFormPesquisaEscrituras.TabelaEstudosExiste: Boolean;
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

procedure TFormPesquisaEscrituras.CarregarListaEstudos;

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



    qrEst := TIB_Query.Create(nil);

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

procedure TFormPesquisaEscrituras.lbEstudosDrawItem(Control: TWinControl; Index: Integer;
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

procedure TFormPesquisaEscrituras.lbEstudosClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.CarregarItensEstudo(AIDEstudo: Integer);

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

      qrIt := TIB_Query.Create(nil);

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

procedure TFormPesquisaEscrituras.AdicionarItemAoEstudoAtivo(const ATipo, ARef, ASubtitulo, ACodOrigem: string;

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

procedure TFormPesquisaEscrituras.btnNovoEstudoClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnRenomearEstudoClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnExcluirEstudoClick(Sender: TObject);

begin

  if FEstudoAtivoID <= 0 then Exit;

  if not WebConfirmar('Excluir Estudo?',

    Format('Deseja realmente excluir o estudo "%s" e todos os seus itens?', [FEstudoAtivoTitulo]),

    'Sim, Excluir', 'Cancelar') then Exit;



  dmDados.ExecutarComandoSQL(Format('DELETE FROM ESTUDOS_ITENS WHERE ID_ESTUDO = %d', [FEstudoAtivoID]));

  dmDados.ExecutarComandoSQL(Format('DELETE FROM ESTUDOS WHERE ID_ESTUDO = %d', [FEstudoAtivoID]));

  CarregarListaEstudos;

end;

procedure TFormPesquisaEscrituras.lbItensEstudoDrawItem(Control: TWinControl;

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

procedure TFormPesquisaEscrituras.lbItensEstudoKeyDown(Sender: TObject; var Key: Word;

  Shift: TShiftState);

begin

  if Key = VK_RETURN then

  begin

    Key := 0;

    btnEstudoProjetarItemClick(Self);

  end;

end;

procedure TFormPesquisaEscrituras.btnEstudoAddComentarioClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnEstudoEditarNotaClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnEstudoSubirItemClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnEstudoDescerItemClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnEstudoRemoverItemClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.btnEstudoExportarRTFClick(Sender: TObject);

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

procedure TFormPesquisaEscrituras.lbItensEstudoClick(Sender: TObject);
begin
  { Na Pesquisa o clique so manda ao Preview se a Projecao ja estiver aberta;
    ao vivo e pelo botao Projetar, Enter ou duplo-clique. }
  if FormBibliaMens <> nil then
    EnviarItemEstudo(False);
end;

procedure TFormPesquisaEscrituras.btnEstudoProjetarItemClick(Sender: TObject);
begin
  EnviarItemEstudo(True);
end;


end.
