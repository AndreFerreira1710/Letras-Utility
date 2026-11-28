unit uFormEditorBiblia;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, IniFiles, Math,
  uWebButton, uWebIcons, uWebLabel, uWebPanel, uWebInput, uWebDialog,
  uWebTabBar, uWebListBox, uWebToggle, uWebTrackBar;

type
  TTipoCamadaBiblia = (tcbTexto, tcbCaixaMoldura, tcbLinhaHorizontal);

  THandleArrasto = (
    haNenhum,
    haMover,
    haSupEsq, haSupMeio, haSupDir,
    haMeioEsq, haMeioDir,
    haInfEsq, haInfMeio, haInfDir
  );

  TCamadaBiblia = class
  public
    ID: string;
    Nome: string;
    Tipo: TTipoCamadaBiblia;
    Visivel: Boolean;
    Bloqueada: Boolean;
    { Coordenadas normalizadas (0.000 a 1.000) em relacao ao slide 16:9 }
    X: Double;
    Y: Double;
    W: Double;
    H: Double;
    { Conteudo e Tipografia }
    TextoTemplate: string;
    FonteNome: string;
    FonteTamanho: Integer; { Escala base para altura 1000px }
    AutoAjustarFonte: Boolean;
    AspasAutomaticas: Boolean;
    CaixaAlta: Boolean;
    Negrito: Boolean;
    Italico: Boolean;
    Sublinhado: Boolean;
    AlinhamentoH: Integer; { 0=Esq, 1=Centro, 2=Dir }
    AlinhamentoV: Integer; { 0=Topo, 1=Centro, 2=Base }
    CorTexto: TColor;
    { Sombra do Texto }
    SombraAtiva: Boolean;
    CorSombra: TColor;
    DeslocamentoSombra: Integer;
    { Caixa / Moldura da Camada }
    FundoAtivo: Boolean;
    CorFundo: TColor;
    BordaAtiva: Boolean;
    CorBorda: TColor;
    EspessuraBorda: Integer;
    RaioCantos: Integer;
    constructor Create;
    procedure AssignFrom(AOrigem: TCamadaBiblia);
    function ObterRectPixels(AW, AH: Integer): TRect;
  end;

  TEstiloSlideBiblia = class
  private
    FCamadas: TList;
    FBmpFundoCache: TBitmap;
    FCaminhoFundoCache: string;
    procedure GarantirImagemFundoCarregada;
  public
    NomePreset: string;
    TipoFundo: Integer; { 0=Gradiente, 1=Cor Solida, 2=Imagem }
    CorFundo1: TColor;
    CorFundo2: TColor;
    CaminhoImagemFundo: string;
    EscurecerImagem: Integer; { 0 a 90 % }
    constructor Create;
    destructor Destroy; override;
    procedure LimparCamadas;
    function AdicionarCamada(const AID, ANome: string; ATipo: TTipoCamadaBiblia;
      AX, AY, AW, AH: Double): TCamadaBiblia;
    procedure AssignFrom(AOrigem: TEstiloSlideBiblia);
    procedure CarregarPreset(AIndicePreset: Integer);
    procedure CarregarDeArquivo(const ACaminhoIni: string);
    procedure SalvarEmArquivo(const ACaminhoIni: string);
    function ResolverTextoCamada(ACamada: TCamadaBiblia;
      const AReferencia, ATestamento, ANomeLivro: string;
      ACapitulo, AVersiculo: Integer; const ATexto: string): string;
    procedure RenderizarSlide(ABmp: TBitmap; AW, AH: Integer;
      const AReferencia, ATestamento, ANomeLivro: string;
      ACapitulo, AVersiculo: Integer; const ATexto: string;
      ABlackout, AModoEspera: Boolean);
    property Camadas: TList read FCamadas;
  end;

  TFormEditorBiblia = class(TForm)
    pnlTopBar: TWebPanel;
    lblTituloEditor: TWebLabel;
    lblSubEditor: TWebLabel;
    lblPreset: TWebLabel;
    cboPresets: TWebComboBox;
    btnCentralizarH: TWebButton;
    btnCentralizarV: TWebButton;
    chkGuiasSnap: TWebToggle;
    btnRestaurarPadrao: TWebButton;
    btnCancelar: TWebButton;
    btnSalvarAplicar: TWebButton;
    pnlMainArea: TWebPanel;
    pnlCanvasHost: TWebPanel;
    pbCanvas: TPaintBox;
    pnlCanvasFooter: TWebPanel;
    lblStatusCanvas: TWebLabel;
    lblDicaCanvas: TWebLabel;
    pnlRightDock: TWebPanel;
    pnlLayersBox: TWebPanel;
    lblTituloLayers: TWebLabel;
    btnNovaCamada: TWebButton;
    btnExcluirCamada: TWebButton;
    btnSubirCamada: TWebButton;
    btnDescerCamada: TWebButton;
    lbCamadas: TWebListBox;
    pnlPropsBox: TWebPanel;
    tabBarInspector: TWebTabBar;
    pgcInspector: TPageControl;
    tabCamada: TTabSheet;
    lblPropNome: TWebLabel;
    edtPropTexto: TWebEdit;
    lblTagsHint: TWebLabel;
    lblPropFonte: TWebLabel;
    cboFonteNome: TWebComboBox;
    lblPropTam: TWebLabel;
    edtFonteTam: TWebEdit;
    btnTamMenos: TWebButton;
    btnTamMais: TWebButton;
    btnNegrito: TWebButton;
    btnItalico: TWebButton;
    btnSublinhado: TWebButton;
    btnAlinEsq: TWebButton;
    btnAlinCentro: TWebButton;
    btnAlinDir: TWebButton;
    chkAutoAjustar: TWebToggle;
    chkAspasAuto: TWebToggle;
    chkCaixaAlta: TWebToggle;
    lblCorTexto: TWebLabel;
    pnlCorTextoPreview: TWebPanel;
    btnEscolherCorTexto: TWebButton;
    chkSombraTexto: TWebToggle;
    pnlCorSombraPreview: TWebPanel;
    btnEscolherCorSombra: TWebButton;
    chkFundoCaixa: TWebToggle;
    pnlCorFundoCaixaPreview: TWebPanel;
    btnEscolherCorFundoCaixa: TWebButton;
    chkBordaCaixa: TWebToggle;
    pnlCorBordaCaixaPreview: TWebPanel;
    btnEscolherCorBordaCaixa: TWebButton;
    lblRaioBorda: TWebLabel;
    edtRaioCantos: TWebEdit;
    lblEspessuraBorda: TWebLabel;
    edtEspessuraBorda: TWebEdit;
    lblPosicaoBox: TWebLabel;
    edtPosX: TWebEdit;
    edtPosY: TWebEdit;
    edtPosW: TWebEdit;
    edtPosH: TWebEdit;
    tabFundoSlide: TTabSheet;
    lblTipoFundo: TWebLabel;
    cboTipoFundo: TWebComboBox;
    lblCorFundo1: TWebLabel;
    pnlCorFundo1Preview: TWebPanel;
    btnEscolherCorFundo1: TWebButton;
    lblCorFundo2: TWebLabel;
    pnlCorFundo2Preview: TWebPanel;
    btnEscolherCorFundo2: TWebButton;
    lblImgFundo: TWebLabel;
    edtImgFundo: TWebEdit;
    btnSelecionarImgFundo: TWebButton;
    btnLimparImgFundo: TWebButton;
    lblEscurecerImg: TWebLabel;
    tbEscurecerImg: TWebTrackBar;
    lblEscurecerValor: TWebLabel;
    dlgCor: TColorDialog;
    dlgAbrirImagem: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pbCanvasPaint(Sender: TObject);
    procedure pbCanvasMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure lbCamadasDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lbCamadasClick(Sender: TObject);
    procedure lbCamadasMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure cboPresetsChange(Sender: TObject);
    procedure btnCentralizarHClick(Sender: TObject);
    procedure btnCentralizarVClick(Sender: TObject);
    procedure chkGuiasSnapClick(Sender: TObject);
    procedure btnRestaurarPadraoClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnSalvarAplicarClick(Sender: TObject);
    procedure btnNovaCamadaClick(Sender: TObject);
    procedure btnExcluirCamadaClick(Sender: TObject);
    procedure btnSubirCamadaClick(Sender: TObject);
    procedure btnDescerCamadaClick(Sender: TObject);
    procedure PropCamadaChange(Sender: TObject);
    procedure btnTamMenosClick(Sender: TObject);
    procedure btnTamMaisClick(Sender: TObject);
    procedure btnEstiloFonteClick(Sender: TObject);
    procedure btnAlinhamentoClick(Sender: TObject);
    procedure btnEscolherCorTextoClick(Sender: TObject);
    procedure btnEscolherCorSombraClick(Sender: TObject);
    procedure btnEscolherCorFundoCaixaClick(Sender: TObject);
    procedure btnEscolherCorBordaCaixaClick(Sender: TObject);
    procedure edtCoordenadasExit(Sender: TObject);
    procedure PropFundoChange(Sender: TObject);
    procedure btnEscolherCorFundo1Click(Sender: TObject);
    procedure btnEscolherCorFundo2Click(Sender: TObject);
    procedure btnSelecionarImgFundoClick(Sender: TObject);
    procedure btnLimparImgFundoClick(Sender: TObject);
    procedure tbEscurecerImgChange(Sender: TObject);
  private
    FEstilo: TEstiloSlideBiblia;
    FBmpSlideBuffer: TBitmap;
    FSlideRectNoCanvas: TRect;
    FCamadaSelecionadaIdx: Integer;
    FpopulandoProps: Boolean;

    { Estado de Arrasto / Redimensionamento Estilo Photoshop }
    FArrastando: Boolean;
    FHandleAtivo: THandleArrasto;
    FMouseDownPt: TPoint;
    FOrigX, FOrigY, FOrigW, FOrigH: Double;
    FSnapGuiaVerticalAtiva: Boolean;
    FSnapGuiaHorizontalAtiva: Boolean;

    { Dados de Exemplo para Visualizacao no Editor }
    FExemploRef: string;
    FExemploTest: string;
    FExemploLivro: string;
    FExemploCap: Integer;
    FExemploVers: Integer;
    FExemploTexto: string;

    function CamadaSelecionada: TCamadaBiblia;
    function CalcularSlideRectNoCanvas: TRect;
    procedure ObterHandlesCamada(const ARectCamada: TRect; out AHandles: array of TRect);
    function TestarHandleMouse(X, Y: Integer; const ARectCamada: TRect): THandleArrasto;
    function EncontrarCamadaEmPonto(X, Y: Integer): Integer;
    procedure AtualizarListaCamadas;
    procedure CarregarPropriedadesCamadaNaUI;
    procedure CarregarPropriedadesFundoNaUI;
    procedure AtualizarBotoesFormatacaoUI;
    procedure AtualizarStatusCoordenadas;
    procedure AjustarLayoutResponsivoEditor;
    procedure EditorMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
  public
    procedure DefinirVersiculoExemplo(const ARef, ATest, ALivro: string;
      ACap, AVers: Integer; const ATexto: string);
    property Estilo: TEstiloSlideBiblia read FEstilo;
  end;

function EstiloSlideBibliaGlobal: TEstiloSlideBiblia;
function CaminhoArquivoEstiloBiblia: string;

var
  FormEditorBiblia: TFormEditorBiblia;

implementation

{$R *.dfm}

var
  G_EstiloSlideBiblia: TEstiloSlideBiblia = nil;

function CaminhoArquivoEstiloBiblia: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'EstilosBiblia.ini';
end;

function EstiloSlideBibliaGlobal: TEstiloSlideBiblia;
begin
  if G_EstiloSlideBiblia = nil then
  begin
    G_EstiloSlideBiblia := TEstiloSlideBiblia.Create;
    if FileExists(CaminhoArquivoEstiloBiblia) then
      G_EstiloSlideBiblia.CarregarDeArquivo(CaminhoArquivoEstiloBiblia)
    else
      G_EstiloSlideBiblia.CarregarPreset(0);
  end;
  Result := G_EstiloSlideBiblia;
end;

procedure MisturarRetanguloEscuro(ABmp: TBitmap; const ARect: TRect; AOpacidadePct: Integer);
type
  PRGBTripleArray = ^TRGBTripleArray;
  TRGBTripleArray = array[0..32767] of TRGBTriple;
var
  X, Y, XIni, XFim, YIni, YFim, FatorInv: Integer;
  Row: PRGBTripleArray;
begin
  if (ABmp = nil) or (AOpacidadePct <= 0) then Exit;
  ABmp.PixelFormat := pf24bit;
  if AOpacidadePct > 95 then AOpacidadePct := 95;
  FatorInv := 100 - AOpacidadePct;

  XIni := Max(0, ARect.Left);
  XFim := Min(ABmp.Width - 1, ARect.Right - 1);
  YIni := Max(0, ARect.Top);
  YFim := Min(ABmp.Height - 1, ARect.Bottom - 1);

  for Y := YIni to YFim do
  begin
    Row := ABmp.ScanLine[Y];
    for X := XIni to XFim do
    begin
      Row[X].rgbtRed   := (Row[X].rgbtRed * FatorInv) div 100;
      Row[X].rgbtGreen := (Row[X].rgbtGreen * FatorInv) div 100;
      Row[X].rgbtBlue  := (Row[X].rgbtBlue * FatorInv) div 100;
    end;
  end;
end;

{ TCamadaBiblia }

constructor TCamadaBiblia.Create;
begin
  inherited Create;
  ID := 'CAMADA';
  Nome := 'Camada';
  Tipo := tcbTexto;
  Visivel := True;
  Bloqueada := False;
  X := 0.10;
  Y := 0.10;
  W := 0.80;
  H := 0.15;
  TextoTemplate := '{TEXTO}';
  FonteNome := 'Georgia';
  FonteTamanho := 48;
  AutoAjustarFonte := False;
  AspasAutomaticas := False;
  CaixaAlta := False;
  Negrito := True;
  Italico := False;
  Sublinhado := False;
  AlinhamentoH := 1;
  AlinhamentoV := 1;
  CorTexto := clWhite;
  SombraAtiva := True;
  CorSombra := RGB(2, 6, 18);
  DeslocamentoSombra := 3;
  FundoAtivo := False;
  CorFundo := RGB(26, 36, 64);
  BordaAtiva := False;
  CorBorda := RGB(217, 119, 6);
  EspessuraBorda := 1;
  RaioCantos := 8;
end;

procedure TCamadaBiblia.AssignFrom(AOrigem: TCamadaBiblia);
begin
  if AOrigem = nil then Exit;
  ID := AOrigem.ID;
  Nome := AOrigem.Nome;
  Tipo := AOrigem.Tipo;
  Visivel := AOrigem.Visivel;
  Bloqueada := AOrigem.Bloqueada;
  X := AOrigem.X;
  Y := AOrigem.Y;
  W := AOrigem.W;
  H := AOrigem.H;
  TextoTemplate := AOrigem.TextoTemplate;
  FonteNome := AOrigem.FonteNome;
  FonteTamanho := AOrigem.FonteTamanho;
  AutoAjustarFonte := AOrigem.AutoAjustarFonte;
  AspasAutomaticas := AOrigem.AspasAutomaticas;
  CaixaAlta := AOrigem.CaixaAlta;
  Negrito := AOrigem.Negrito;
  Italico := AOrigem.Italico;
  Sublinhado := AOrigem.Sublinhado;
  AlinhamentoH := AOrigem.AlinhamentoH;
  AlinhamentoV := AOrigem.AlinhamentoV;
  CorTexto := AOrigem.CorTexto;
  SombraAtiva := AOrigem.SombraAtiva;
  CorSombra := AOrigem.CorSombra;
  DeslocamentoSombra := AOrigem.DeslocamentoSombra;
  FundoAtivo := AOrigem.FundoAtivo;
  CorFundo := AOrigem.CorFundo;
  BordaAtiva := AOrigem.BordaAtiva;
  CorBorda := AOrigem.CorBorda;
  EspessuraBorda := AOrigem.EspessuraBorda;
  RaioCantos := AOrigem.RaioCantos;
end;

function TCamadaBiblia.ObterRectPixels(AW, AH: Integer): TRect;
begin
  Result.Left := Round(X * AW);
  Result.Top := Round(Y * AH);
  Result.Right := Result.Left + Max(16, Round(W * AW));
  Result.Bottom := Result.Top + Max(10, Round(H * AH));
end;

{ TEstiloSlideBiblia }

constructor TEstiloSlideBiblia.Create;
begin
  inherited Create;
  FCamadas := TList.Create;
  FBmpFundoCache := TBitmap.Create;
  FCaminhoFundoCache := '';
  CarregarPreset(0);
end;

destructor TEstiloSlideBiblia.Destroy;
begin
  LimparCamadas;
  FCamadas.Free;
  FBmpFundoCache.Free;
  inherited Destroy;
end;

procedure TEstiloSlideBiblia.LimparCamadas;
var
  I: Integer;
begin
  for I := 0 to FCamadas.Count - 1 do
    TCamadaBiblia(FCamadas[I]).Free;
  FCamadas.Clear;
end;

function TEstiloSlideBiblia.AdicionarCamada(const AID, ANome: string;
  ATipo: TTipoCamadaBiblia; AX, AY, AW, AH: Double): TCamadaBiblia;
begin
  Result := TCamadaBiblia.Create;
  Result.ID := AID;
  Result.Nome := ANome;
  Result.Tipo := ATipo;
  Result.X := AX;
  Result.Y := AY;
  Result.W := AW;
  Result.H := AH;
  FCamadas.Add(Result);
end;

procedure TEstiloSlideBiblia.AssignFrom(AOrigem: TEstiloSlideBiblia);
var
  I: Integer;
  Nova: TCamadaBiblia;
begin
  if AOrigem = nil then Exit;
  NomePreset := AOrigem.NomePreset;
  TipoFundo := AOrigem.TipoFundo;
  CorFundo1 := AOrigem.CorFundo1;
  CorFundo2 := AOrigem.CorFundo2;
  CaminhoImagemFundo := AOrigem.CaminhoImagemFundo;
  EscurecerImagem := AOrigem.EscurecerImagem;
  FCaminhoFundoCache := '';

  LimparCamadas;
  for I := 0 to AOrigem.Camadas.Count - 1 do
  begin
    Nova := TCamadaBiblia.Create;
    Nova.AssignFrom(TCamadaBiblia(AOrigem.Camadas[I]));
    FCamadas.Add(Nova);
  end;
end;

procedure TEstiloSlideBiblia.CarregarPreset(AIndicePreset: Integer);
var
  L: TCamadaBiblia;
  SansFont, SerifFont: string;
begin
  SansFont := ObterNomeFonte;
  if (Screen <> nil) and (Screen.Fonts.IndexOf('Georgia') >= 0) then
    SerifFont := 'Georgia'
  else
    SerifFont := 'Times New Roman';

  LimparCamadas;
  CaminhoImagemFundo := '';
  EscurecerImagem := 45;
  FCaminhoFundoCache := '';

  case AIndicePreset of
    1: { Preset 1: Cinema Escuro Minimalista (Modern Dark) }
    begin
      NomePreset := 'Cinema Escuro Minimalista';
      TipoFundo := 0;
      CorFundo1 := RGB(15, 23, 42);
      CorFundo2 := RGB(2, 6, 23);

      L := AdicionarCamada('DESTAQUE_VERSICULO', 'Referencia no Topo', tcbTexto, 0.08, 0.10, 0.84, 0.08);
      L.TextoTemplate := '{LIVRO} {CAPITULO}:{VERSICULO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 34;
      L.CaixaAlta := True;
      L.CorTexto := RGB(56, 189, 248);
      L.SombraAtiva := False;

      L := AdicionarCamada('CORPO_VERSICULO', 'Texto do Versiculo (Corpo)', tcbTexto, 0.07, 0.22, 0.86, 0.58);
      L.TextoTemplate := '{TEXTO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 56;
      L.AutoAjustarFonte := True;
      L.AspasAutomaticas := True;
      L.CorTexto := clWhite;
      L.SombraAtiva := True;

      L := AdicionarCamada('IGREJA_RODAPE', 'Rodape / Igreja', tcbTexto, 0.10, 0.86, 0.80, 0.06);
      L.TextoTemplate := 'B'#237'blia Sagrada ARC  ' + #149 + '  Igreja Evang'#233'lica Tabern'#225'culo Crist'#227'o';
      L.FonteNome := SansFont;
      L.FonteTamanho := 21;
      L.Negrito := False;
      L.CorTexto := RGB(100, 116, 139);
      L.SombraAtiva := False;
    end;

    2: { Preset 2: Pergaminho Classico Claro }
    begin
      NomePreset := 'Pergaminho Cl'#225'ssico Claro';
      TipoFundo := 0;
      CorFundo1 := RGB(254, 252, 232);
      CorFundo2 := RGB(254, 243, 199);

      L := AdicionarCamada('MOLDURA_EXTERNA', 'Moldura Classica', tcbCaixaMoldura, 0.035, 0.045, 0.93, 0.91);
      L.FundoAtivo := True;
      L.CorFundo := RGB(255, 253, 245);
      L.BordaAtiva := True;
      L.CorBorda := RGB(180, 83, 9);
      L.EspessuraBorda := 2;
      L.RaioCantos := 14;

      L := AdicionarCamada('DESTAQUE_VERSICULO', 'Titulo do Livro & Capitulo', tcbTexto, 0.08, 0.10, 0.84, 0.08);
      L.TextoTemplate := '-  {LIVRO} {CAPITULO}  ' + #149 + '  VERS'#205'CULO {VERSICULO}  -';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 30;
      L.CaixaAlta := True;
      L.CorTexto := RGB(146, 64, 14);
      L.SombraAtiva := False;

      L := AdicionarCamada('CORPO_VERSICULO', 'Texto do Versiculo (Corpo)', tcbTexto, 0.08, 0.21, 0.84, 0.58);
      L.TextoTemplate := '{TEXTO}';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 54;
      L.AutoAjustarFonte := True;
      L.AspasAutomaticas := True;
      L.CorTexto := RGB(28, 25, 23);
      L.SombraAtiva := False;

      L := AdicionarCamada('LINHA_RODAPE', 'Linha Divisoria Rodape', tcbLinhaHorizontal, 0.08, 0.83, 0.84, 0.01);
      L.BordaAtiva := True;
      L.CorBorda := RGB(217, 119, 6);
      L.EspessuraBorda := 1;

      L := AdicionarCamada('REF_RODAPE', 'Referencia Rodape', tcbTexto, 0.08, 0.85, 0.84, 0.07);
      L.TextoTemplate := '{REFERENCIA}  -  Almeida Revista e Corrigida';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 26;
      L.CorTexto := RGB(120, 53, 15);
      L.SombraAtiva := False;
    end;

    3: { Preset 3: Esmeralda & Ouro Real }
    begin
      NomePreset := 'Esmeralda & Ouro Real';
      TipoFundo := 0;
      CorFundo1 := RGB(6, 55, 42);
      CorFundo2 := RGB(2, 24, 19);

      L := AdicionarCamada('MOLDURA_EXTERNA', 'Moldura Dourada', tcbCaixaMoldura, 0.032, 0.042, 0.936, 0.916);
      L.FundoAtivo := False;
      L.BordaAtiva := True;
      L.CorBorda := RGB(212, 175, 55);
      L.EspessuraBorda := 2;
      L.RaioCantos := 16;

      L := AdicionarCamada('BADGE_TOPO', 'Selo Topo Central', tcbTexto, 0.25, 0.08, 0.50, 0.06);
      L.TextoTemplate := 'B'#205'BLIA SAGRADA ' + #149 + ' {TESTAMENTO_EXTENSO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 22;
      L.CaixaAlta := True;
      L.CorTexto := RGB(253, 224, 71);
      L.FundoAtivo := True;
      L.CorFundo := RGB(6, 78, 59);
      L.BordaAtiva := True;
      L.CorBorda := RGB(212, 175, 55);
      L.RaioCantos := 16;
      L.SombraAtiva := False;

      L := AdicionarCamada('CORPO_VERSICULO', 'Texto do Versiculo (Corpo)', tcbTexto, 0.08, 0.20, 0.84, 0.56);
      L.TextoTemplate := '{TEXTO}';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 54;
      L.AutoAjustarFonte := True;
      L.AspasAutomaticas := True;
      L.CorTexto := clWhite;
      L.SombraAtiva := True;

      L := AdicionarCamada('REF_RODAPE', 'Referencia Centralizada', tcbTexto, 0.15, 0.80, 0.70, 0.09);
      L.TextoTemplate := '{LIVRO} {CAPITULO}:{VERSICULO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 36;
      L.CaixaAlta := True;
      L.CorTexto := RGB(251, 191, 36);
      L.SombraAtiva := True;
    end;

    4: { Preset 4: Editorial Moderno (Card Lateral) }
    begin
      NomePreset := 'Editorial Moderno (Barra Lateral)';
      TipoFundo := 0;
      CorFundo1 := RGB(17, 24, 39);
      CorFundo2 := RGB(9, 13, 22);

      L := AdicionarCamada('MOLDURA_EXTERNA', 'Barra Dourada Esquerda', tcbCaixaMoldura, 0.05, 0.10, 0.012, 0.80);
      L.FundoAtivo := True;
      L.CorFundo := RGB(245, 158, 11);
      L.BordaAtiva := False;
      L.RaioCantos := 4;

      L := AdicionarCamada('DESTAQUE_VERSICULO', 'Cabe'#231'alho da Referencia', tcbTexto, 0.085, 0.10, 0.85, 0.09);
      L.TextoTemplate := '{LIVRO} {CAPITULO}:{VERSICULO}   ' + #149 + '   {TESTAMENTO_EXTENSO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 30;
      L.CaixaAlta := True;
      L.AlinhamentoH := 0;
      L.CorTexto := RGB(251, 191, 36);
      L.SombraAtiva := False;

      L := AdicionarCamada('CORPO_VERSICULO', 'Texto do Versiculo (Alinhado Esq)', tcbTexto, 0.085, 0.22, 0.85, 0.58);
      L.TextoTemplate := '{TEXTO}';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 52;
      L.AutoAjustarFonte := True;
      L.AspasAutomaticas := True;
      L.AlinhamentoH := 0;
      L.CorTexto := clWhite;
      L.SombraAtiva := True;

      L := AdicionarCamada('IGREJA_RODAPE', 'Assinatura Rodape', tcbTexto, 0.085, 0.83, 0.85, 0.06);
      L.TextoTemplate := 'Jo'#227'o Ferreira de Almeida Revista e Corrigida (ARC)  -  Somente Crer';
      L.FonteNome := SansFont;
      L.FonteTamanho := 22;
      L.Negrito := False;
      L.AlinhamentoH := 0;
      L.CorTexto := RGB(148, 163, 184);
      L.SombraAtiva := False;
    end;

  else
    { Preset 0 (Padrao): Solene Dourado & Azul-Noite }
    begin
      NomePreset := 'Solene Dourado & Azul-Noite (Padr'#227'o)';
      TipoFundo := 0;
      CorFundo1 := RGB(19, 33, 68);
      CorFundo2 := RGB(7, 11, 22);

      L := AdicionarCamada('MOLDURA_EXTERNA', '1. Moldura Externa Dourada', tcbCaixaMoldura, 0.032, 0.042, 0.936, 0.916);
      L.FundoAtivo := False;
      L.BordaAtiva := True;
      L.CorBorda := RGB(180, 125, 38);
      L.EspessuraBorda := 2;
      L.RaioCantos := 16;

      L := AdicionarCamada('MOLDURA_INTERNA', '2. Moldura Interna Fina', tcbCaixaMoldura, 0.038, 0.052, 0.924, 0.896);
      L.FundoAtivo := False;
      L.BordaAtiva := True;
      L.CorBorda := RGB(88, 66, 28);
      L.EspessuraBorda := 1;
      L.RaioCantos := 12;

      L := AdicionarCamada('BADGE_TOPO', '3. Selo da B'#237'blia (Topo Esq)', tcbTexto, 0.058, 0.076, 0.44, 0.054);
      L.TextoTemplate := 'B'#205'BLIA SAGRADA ' + #149 + ' ALMEIDA REVISTA E CORRIGIDA';
      L.FonteNome := SansFont;
      L.FonteTamanho := 22;
      L.CaixaAlta := True;
      L.CorTexto := RGB(251, 191, 36);
      L.SombraAtiva := False;
      L.FundoAtivo := True;
      L.CorFundo := RGB(26, 36, 64);
      L.BordaAtiva := True;
      L.CorBorda := RGB(217, 119, 6);
      L.EspessuraBorda := 1;
      L.RaioCantos := 20;

      L := AdicionarCamada('TESTAMENTO_TOPO', '4. Indicador de Testamento (Topo Dir)', tcbTexto, 0.55, 0.076, 0.39, 0.054);
      L.TextoTemplate := '{TESTAMENTO_EXTENSO}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 22;
      L.CaixaAlta := True;
      L.AlinhamentoH := 2;
      L.CorTexto := RGB(148, 163, 184);
      L.SombraAtiva := False;

      L := AdicionarCamada('DESTAQUE_VERSICULO', '5. Destaque Livro & Vers'#237'culo', tcbTexto, 0.08, 0.16, 0.84, 0.06);
      L.TextoTemplate := '-  {LIVRO} {CAPITULO}  ' + #149 + '  VERS'#205'CULO {VERSICULO}  -';
      L.FonteNome := SansFont;
      L.FonteTamanho := 27;
      L.CaixaAlta := True;
      L.CorTexto := RGB(251, 191, 36);
      L.SombraAtiva := False;

      L := AdicionarCamada('CORPO_VERSICULO', '6. Texto do Vers'#237'culo (Corpo Central)', tcbTexto, 0.08, 0.23, 0.84, 0.56);
      L.TextoTemplate := '{TEXTO}';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 54;
      L.AutoAjustarFonte := True;
      L.AspasAutomaticas := True;
      L.CorTexto := clWhite;
      L.SombraAtiva := True;
      L.CorSombra := RGB(2, 6, 18);

      L := AdicionarCamada('LINHA_RODAPE', '7. Linha Divis'#243'ria do Rodap'#233, tcbLinhaHorizontal, 0.06, 0.825, 0.88, 0.01);
      L.BordaAtiva := True;
      L.CorBorda := RGB(95, 72, 32);
      L.EspessuraBorda := 1;

      L := AdicionarCamada('REF_RODAPE', '8. Refer'#234'ncia B'#237'blica (Rodap'#233' Esq)', tcbTexto, 0.06, 0.845, 0.42, 0.08);
      L.TextoTemplate := '{REFERENCIA}';
      L.FonteNome := SansFont;
      L.FonteTamanho := 34;
      L.CaixaAlta := True;
      L.AlinhamentoH := 0;
      L.CorTexto := RGB(251, 191, 36);
      L.SombraAtiva := False;

      L := AdicionarCamada('IGREJA_RODAPE', '9. Nome da Igreja (Rodap'#233' Dir)', tcbTexto, 0.48, 0.845, 0.46, 0.08);
      L.TextoTemplate := 'Igreja Evang'#233'lica Tabern'#225'culo Crist'#227'o - Somente Crer';
      L.FonteNome := SerifFont;
      L.FonteTamanho := 23;
      L.Negrito := False;
      L.Italico := True;
      L.AlinhamentoH := 2;
      L.CorTexto := RGB(148, 163, 184);
      L.SombraAtiva := False;
    end;
  end;
end;

procedure TEstiloSlideBiblia.CarregarDeArquivo(const ACaminhoIni: string);
var
  Ini: TIniFile;
  Qtd, I: Integer;
  Sec: string;
  L: TCamadaBiblia;
begin
  if not FileExists(ACaminhoIni) then Exit;
  Ini := TIniFile.Create(ACaminhoIni);
  try
    NomePreset := Ini.ReadString('SLIDE_FUNDO', 'NomePreset', NomePreset);
    TipoFundo := Ini.ReadInteger('SLIDE_FUNDO', 'TipoFundo', 0);
    CorFundo1 := Ini.ReadInteger('SLIDE_FUNDO', 'CorFundo1', RGB(19, 33, 68));
    CorFundo2 := Ini.ReadInteger('SLIDE_FUNDO', 'CorFundo2', RGB(7, 11, 22));
    CaminhoImagemFundo := Ini.ReadString('SLIDE_FUNDO', 'CaminhoImagemFundo', '');
    EscurecerImagem := Ini.ReadInteger('SLIDE_FUNDO', 'EscurecerImagem', 45);
    FCaminhoFundoCache := '';

    Qtd := Ini.ReadInteger('SLIDE_FUNDO', 'QtdCamadas', 0);
    if Qtd <= 0 then Exit;

    LimparCamadas;
    for I := 0 to Qtd - 1 do
    begin
      Sec := 'CAMADA_' + IntToStr(I);
      L := TCamadaBiblia.Create;
      L.ID := Ini.ReadString(Sec, 'ID', 'CAMADA_' + IntToStr(I));
      L.Nome := Ini.ReadString(Sec, 'Nome', 'Camada ' + IntToStr(I + 1));
      L.Tipo := TTipoCamadaBiblia(Ini.ReadInteger(Sec, 'Tipo', 0));
      L.Visivel := Ini.ReadBool(Sec, 'Visivel', True);
      L.Bloqueada := Ini.ReadBool(Sec, 'Bloqueada', False);
      L.X := Ini.ReadInteger(Sec, 'X_Mille', 100) / 1000.0;
      L.Y := Ini.ReadInteger(Sec, 'Y_Mille', 100) / 1000.0;
      L.W := Ini.ReadInteger(Sec, 'W_Mille', 800) / 1000.0;
      L.H := Ini.ReadInteger(Sec, 'H_Mille', 150) / 1000.0;
      L.TextoTemplate := Ini.ReadString(Sec, 'TextoTemplate', '{TEXTO}');
      L.TextoTemplate := StringReplace(L.TextoTemplate, #20, '-', [rfReplaceAll]);
      L.TextoTemplate := StringReplace(L.TextoTemplate, ' " ', ' ' + #149 + ' ', [rfReplaceAll]);
      L.FonteNome := Ini.ReadString(Sec, 'FonteNome', 'Georgia');
      L.FonteTamanho := Ini.ReadInteger(Sec, 'FonteTamanho', 40);
      L.AutoAjustarFonte := Ini.ReadBool(Sec, 'AutoAjustarFonte', False);
      L.AspasAutomaticas := Ini.ReadBool(Sec, 'AspasAutomaticas', False);
      L.CaixaAlta := Ini.ReadBool(Sec, 'CaixaAlta', False);
      L.Negrito := Ini.ReadBool(Sec, 'Negrito', True);
      L.Italico := Ini.ReadBool(Sec, 'Italico', False);
      L.Sublinhado := Ini.ReadBool(Sec, 'Sublinhado', False);
      L.AlinhamentoH := Ini.ReadInteger(Sec, 'AlinhamentoH', 1);
      L.AlinhamentoV := Ini.ReadInteger(Sec, 'AlinhamentoV', 1);
      L.CorTexto := Ini.ReadInteger(Sec, 'CorTexto', clWhite);
      L.SombraAtiva := Ini.ReadBool(Sec, 'SombraAtiva', False);
      L.CorSombra := Ini.ReadInteger(Sec, 'CorSombra', RGB(2, 6, 18));
      L.DeslocamentoSombra := Ini.ReadInteger(Sec, 'DeslocamentoSombra', 3);
      L.FundoAtivo := Ini.ReadBool(Sec, 'FundoAtivo', False);
      L.CorFundo := Ini.ReadInteger(Sec, 'CorFundo', RGB(26, 36, 64));
      L.BordaAtiva := Ini.ReadBool(Sec, 'BordaAtiva', False);
      L.CorBorda := Ini.ReadInteger(Sec, 'CorBorda', RGB(217, 119, 6));
      L.EspessuraBorda := Ini.ReadInteger(Sec, 'EspessuraBorda', 1);
      L.RaioCantos := Ini.ReadInteger(Sec, 'RaioCantos', 8);
      FCamadas.Add(L);
    end;
  finally
    Ini.Free;
  end;
end;

procedure TEstiloSlideBiblia.SalvarEmArquivo(const ACaminhoIni: string);
var
  Ini: TIniFile;
  I: Integer;
  Sec: string;
  L: TCamadaBiblia;
begin
  Ini := TIniFile.Create(ACaminhoIni);
  try
    Ini.WriteString('SLIDE_FUNDO', 'NomePreset', NomePreset);
    Ini.WriteInteger('SLIDE_FUNDO', 'TipoFundo', TipoFundo);
    Ini.WriteInteger('SLIDE_FUNDO', 'CorFundo1', CorFundo1);
    Ini.WriteInteger('SLIDE_FUNDO', 'CorFundo2', CorFundo2);
    Ini.WriteString('SLIDE_FUNDO', 'CaminhoImagemFundo', CaminhoImagemFundo);
    Ini.WriteInteger('SLIDE_FUNDO', 'EscurecerImagem', EscurecerImagem);
    Ini.WriteInteger('SLIDE_FUNDO', 'QtdCamadas', FCamadas.Count);

    for I := 0 to FCamadas.Count - 1 do
    begin
      Sec := 'CAMADA_' + IntToStr(I);
      L := TCamadaBiblia(FCamadas[I]);
      Ini.WriteString(Sec, 'ID', L.ID);
      Ini.WriteString(Sec, 'Nome', L.Nome);
      Ini.WriteInteger(Sec, 'Tipo', Ord(L.Tipo));
      Ini.WriteBool(Sec, 'Visivel', L.Visivel);
      Ini.WriteBool(Sec, 'Bloqueada', L.Bloqueada);
      Ini.WriteInteger(Sec, 'X_Mille', Round(L.X * 1000));
      Ini.WriteInteger(Sec, 'Y_Mille', Round(L.Y * 1000));
      Ini.WriteInteger(Sec, 'W_Mille', Round(L.W * 1000));
      Ini.WriteInteger(Sec, 'H_Mille', Round(L.H * 1000));
      Ini.WriteString(Sec, 'TextoTemplate', L.TextoTemplate);
      Ini.WriteString(Sec, 'FonteNome', L.FonteNome);
      Ini.WriteInteger(Sec, 'FonteTamanho', L.FonteTamanho);
      Ini.WriteBool(Sec, 'AutoAjustarFonte', L.AutoAjustarFonte);
      Ini.WriteBool(Sec, 'AspasAutomaticas', L.AspasAutomaticas);
      Ini.WriteBool(Sec, 'CaixaAlta', L.CaixaAlta);
      Ini.WriteBool(Sec, 'Negrito', L.Negrito);
      Ini.WriteBool(Sec, 'Italico', L.Italico);
      Ini.WriteBool(Sec, 'Sublinhado', L.Sublinhado);
      Ini.WriteInteger(Sec, 'AlinhamentoH', L.AlinhamentoH);
      Ini.WriteInteger(Sec, 'AlinhamentoV', L.AlinhamentoV);
      Ini.WriteInteger(Sec, 'CorTexto', L.CorTexto);
      Ini.WriteBool(Sec, 'SombraAtiva', L.SombraAtiva);
      Ini.WriteInteger(Sec, 'CorSombra', L.CorSombra);
      Ini.WriteInteger(Sec, 'DeslocamentoSombra', L.DeslocamentoSombra);
      Ini.WriteBool(Sec, 'FundoAtivo', L.FundoAtivo);
      Ini.WriteInteger(Sec, 'CorFundo', L.CorFundo);
      Ini.WriteBool(Sec, 'BordaAtiva', L.BordaAtiva);
      Ini.WriteInteger(Sec, 'CorBorda', L.CorBorda);
      Ini.WriteInteger(Sec, 'EspessuraBorda', L.EspessuraBorda);
      Ini.WriteInteger(Sec, 'RaioCantos', L.RaioCantos);
    end;
  finally
    Ini.Free;
  end;
end;

function TEstiloSlideBiblia.ResolverTextoCamada(ACamada: TCamadaBiblia;
  const AReferencia, ATestamento, ANomeLivro: string;
  ACapitulo, AVersiculo: Integer; const ATexto: string): string;
var
  TestExt, CorpoTxt: string;
  IsMensagemWMB: Boolean;
begin
  IsMensagemWMB := (Pos('WMB', UpperCase(Trim(ATestamento))) = 1);
  if UpperCase(Trim(ATestamento)) = 'NT' then
    TestExt := 'Novo Testamento'
  else if UpperCase(Trim(ATestamento)) = 'AT' then
    TestExt := 'Antigo Testamento'
  else if IsMensagemWMB then
  begin
    if Length(Trim(ATestamento)) > 4 then
      TestExt := Trim(Copy(Trim(ATestamento), 5, MaxInt))
    else
      TestExt := 'William M. Branham';
  end
  else
    TestExt := Trim(ATestamento);

  CorpoTxt := Trim(ATexto);
  if ACamada.AspasAutomaticas and (CorpoTxt <> '') then
    CorpoTxt := #147 + CorpoTxt + #148;

  Result := ACamada.TextoTemplate;
  if IsMensagemWMB then
  begin
    Result := StringReplace(Result, 'B'#205'BLIA SAGRADA ' + #149 + ' ALMEIDA REVISTA E CORRIGIDA',
      'MENSAGEM DO PROFETA ' + #149 + ' WILLIAM M. BRANHAM', [rfReplaceAll, rfIgnoreCase]);
    Result := StringReplace(Result, 'VERS'#205'CULO {VERSICULO}',
      'PAR'#193'GRAFO ' + #167 + '{VERSICULO}', [rfReplaceAll, rfIgnoreCase]);
    Result := StringReplace(Result, '{LIVRO} {CAPITULO}',
      '{LIVRO} ({CAPITULO})', [rfReplaceAll, rfIgnoreCase]);
  end;

  Result := StringReplace(Result, '{TEXTO}', CorpoTxt, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{REFERENCIA}', AReferencia, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{LIVRO}', ANomeLivro, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{CAPITULO}', IntToStr(ACapitulo), [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{VERSICULO}', IntToStr(AVersiculo), [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{TESTAMENTO}', ATestamento, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{TESTAMENTO_EXTENSO}', TestExt, [rfReplaceAll, rfIgnoreCase]);

  if ACamada.CaixaAlta then
    Result := AnsiUpperCase(Result);
end;

procedure TEstiloSlideBiblia.GarantirImagemFundoCarregada;
var
  Pic: TPicture;
begin
  if (CaminhoImagemFundo = '') or (not FileExists(CaminhoImagemFundo)) then
  begin
    FCaminhoFundoCache := '';
    FBmpFundoCache.Width := 0;
    FBmpFundoCache.Height := 0;
    Exit;
  end;

  if SameText(FCaminhoFundoCache, CaminhoImagemFundo) and (FBmpFundoCache.Width > 0) then
    Exit;

  Pic := TPicture.Create;
  try
    if CarregarImagemGdiPlus(CaminhoImagemFundo, Pic, clBlack) and
       (Pic.Graphic <> nil) and (Pic.Width > 0) then
    begin
      FBmpFundoCache.PixelFormat := pf24bit;
      FBmpFundoCache.Width := Pic.Width;
      FBmpFundoCache.Height := Pic.Height;
      FBmpFundoCache.Canvas.Draw(0, 0, Pic.Graphic);
      FCaminhoFundoCache := CaminhoImagemFundo;
    end;
  finally
    Pic.Free;
  end;
end;

procedure TEstiloSlideBiblia.RenderizarSlide(ABmp: TBitmap; AW, AH: Integer;
  const AReferencia, ATestamento, ANomeLivro: string;
  ACapitulo, AVersiculo: Integer; const ATexto: string;
  ABlackout, AModoEspera: Boolean);
var
  C: TCanvas;
  Y, I, R1, G1, B1, R2, G2, B2, GradR, GradG, GradB: Integer;
  C1, C2, FillCol, BorderCol: TColor;
  DistCenter, EscalaH: Double;
  OuterFrame, LayerR, TextR, CalcR, ShadowR: TRect;
  SansFont, TxtRender: string;
  L: TCamadaBiblia;
  FSize, MinFSize, TextH, DrawFlags, OffY, ShadowOff, RaioEsc, EspEsc, PadX, PadY: Integer;
  FStyles: TFontStyles;
begin
  if (ABmp = nil) or (AW <= 10) or (AH <= 10) then Exit;

  ABmp.Width := AW;
  ABmp.Height := AH;
  ABmp.PixelFormat := pf24bit;
  C := ABmp.Canvas;
  SansFont := ObterNomeFonte;

  { 1. Modo Blackout }
  if ABlackout then
  begin
    C.Brush.Color := clBlack;
    C.Brush.Style := bsSolid;
    C.FillRect(Rect(0, 0, AW, AH));
    Exit;
  end;

  { 2. Modo Espera (Monitor Program desligado) }
  if AModoEspera then
  begin
    C.Brush.Color := RGB(10, 15, 29);
    C.Brush.Style := bsSolid;
    C.FillRect(Rect(0, 0, AW, AH));

    OuterFrame := Rect(12, 12, AW - 12, AH - 12);
    DrawSmoothRoundRect(C, OuterFrame, 8, clNone, RGB(51, 65, 85), 1);

    C.Font.Name := SansFont;
    C.Font.Size := Max(9, Round(AH * 0.065));
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(148, 163, 184);
    C.Brush.Style := bsClear;
    TextR := Rect(20, (AH div 2) - 24, AW - 20, (AH div 2));
    TxtRender := 'TEL'#195'O FORA DO AR (EM ESPERA)';
    DrawText(C.Handle, PChar(TxtRender), Length(TxtRender), TextR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    C.Font.Size := Max(8, Round(AH * 0.048));
    C.Font.Style := [];
    C.Font.Color := RGB(100, 116, 139);
    TextR := Rect(20, (AH div 2) + 4, AW - 20, (AH div 2) + 28);
    TxtRender := 'Clique em PROJETAR [F5] ou duplo clique no vers'#237'culo';
    DrawText(C.Handle, PChar(TxtRender), Length(TxtRender), TextR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    Exit;
  end;

  { 3. Renderizacao do Plano de Fundo (Gradiente, Solido ou Imagem) }
  if (TipoFundo = 2) and (CaminhoImagemFundo <> '') then
  begin
    GarantirImagemFundoCarregada;
    if FBmpFundoCache.Width > 0 then
    begin
      C.StretchDraw(Rect(0, 0, AW, AH), FBmpFundoCache);
      if EscurecerImagem > 0 then
        MisturarRetanguloEscuro(ABmp, Rect(0, 0, AW, AH), EscurecerImagem);
    end
    else
    begin
      C.Brush.Color := CorFundo1;
      C.Brush.Style := bsSolid;
      C.FillRect(Rect(0, 0, AW, AH));
    end;
  end
  else if TipoFundo = 1 then
  begin
    C.Brush.Color := CorFundo1;
    C.Brush.Style := bsSolid;
    C.FillRect(Rect(0, 0, AW, AH));
  end
  else
  begin
    C1 := ColorToRGB(CorFundo1);
    C2 := ColorToRGB(CorFundo2);
    R1 := GetRValue(C1); G1 := GetGValue(C1); B1 := GetBValue(C1);
    R2 := GetRValue(C2); G2 := GetGValue(C2); B2 := GetBValue(C2);

    for Y := 0 to AH - 1 do
    begin
      DistCenter := Abs((Y / AH) - 0.45) * 1.85;
      if DistCenter > 1.0 then DistCenter := 1.0;
      GradR := Round(R1 + ((R2 - R1) * DistCenter));
      GradG := Round(G1 + ((G2 - G1) * DistCenter));
      GradB := Round(B1 + ((B2 - B1) * DistCenter));
      C.Pen.Color := RGB(GradR, GradG, GradB);
      C.MoveTo(0, Y);
      C.LineTo(AW, Y);
    end;
  end;

  { 4. Renderizacao das Camadas na Ordem do Stack (0 = Base -> Count-1 = Topo) }
  EscalaH := AH / 1000.0;

  for I := 0 to FCamadas.Count - 1 do
  begin
    L := TCamadaBiblia(FCamadas[I]);
    if not L.Visivel then Continue;

    LayerR := L.ObterRectPixels(AW, AH);

    if L.Tipo = tcbLinhaHorizontal then
    begin
      if L.BordaAtiva then
      begin
        C.Pen.Color := L.CorBorda;
        C.Pen.Width := Max(1, Round(L.EspessuraBorda * EscalaH * 1.4));
        OffY := (LayerR.Top + LayerR.Bottom) div 2;
        C.MoveTo(LayerR.Left, OffY);
        C.LineTo(LayerR.Right, OffY);
      end;
      Continue;
    end;

    { Desenha Caixa / Moldura da Camada se ativa }
    if L.FundoAtivo or L.BordaAtiva then
    begin
      if L.FundoAtivo then FillCol := L.CorFundo else FillCol := clNone;
      if L.BordaAtiva then BorderCol := L.CorBorda else BorderCol := clNone;
      RaioEsc := Max(0, Round(L.RaioCantos * EscalaH * 1.4));
      EspEsc := Max(1, Round(L.EspessuraBorda * EscalaH * 1.3));
      DrawSmoothRoundRect(C, LayerR, RaioEsc, FillCol, BorderCol, EspEsc);
    end;

    if L.Tipo = tcbCaixaMoldura then
      Continue;

    { Renderiza o Texto da Camada }
    TxtRender := ResolverTextoCamada(L, AReferencia, ATestamento, ANomeLivro,
      ACapitulo, AVersiculo, ATexto);
    if Trim(TxtRender) = '' then Continue;

    FStyles := [];
    if L.Negrito then Include(FStyles, fsBold);
    if L.Italico then Include(FStyles, fsItalic);
    if L.Sublinhado then Include(FStyles, fsUnderline);

    FSize := Max(6, Round(L.FonteTamanho * EscalaH));
    MinFSize := Max(6, Round(16 * EscalaH));

    PadX := Max(4, Round(8 * EscalaH));
    PadY := Max(2, Round(4 * EscalaH));
    TextR := Rect(LayerR.Left + PadX, LayerR.Top + PadY,
                  LayerR.Right - PadX, LayerR.Bottom - PadY);
    if TextR.Right <= TextR.Left + 10 then TextR := LayerR;

    case L.AlinhamentoH of
      0: DrawFlags := DT_LEFT or DT_WORDBREAK;
      2: DrawFlags := DT_RIGHT or DT_WORDBREAK;
    else
      DrawFlags := DT_CENTER or DT_WORDBREAK;
    end;

    C.Font.Name := L.FonteNome;
    C.Font.Style := FStyles;

    repeat
      C.Font.Size := FSize;
      CalcR := Rect(TextR.Left, 0, TextR.Right, 0);
      DrawText(C.Handle, PChar(TxtRender), Length(TxtRender), CalcR, DrawFlags or DT_CALCRECT);
      TextH := CalcR.Bottom - CalcR.Top;
      if (not L.AutoAjustarFonte) or (TextH <= (TextR.Bottom - TextR.Top)) or (FSize <= MinFSize) then
        Break;
      Dec(FSize);
    until False;

    if L.AlinhamentoV = 1 then
    begin
      OffY := ((TextR.Bottom - TextR.Top) - TextH) div 2;
      if OffY > 0 then
        OffsetRect(TextR, 0, OffY);
    end
    else if L.AlinhamentoV = 2 then
    begin
      OffY := (TextR.Bottom - TextR.Top) - TextH;
      if OffY > 0 then
        OffsetRect(TextR, 0, OffY);
    end;

    C.Brush.Style := bsClear;
    if L.SombraAtiva then
    begin
      ShadowOff := Max(1, Round(L.DeslocamentoSombra * EscalaH));
      ShadowR := TextR;
      OffsetRect(ShadowR, ShadowOff, ShadowOff);
      C.Font.Color := L.CorSombra;
      DrawText(C.Handle, PChar(TxtRender), Length(TxtRender), ShadowR, DrawFlags);
    end;

    C.Font.Color := L.CorTexto;
    DrawText(C.Handle, PChar(TxtRender), Length(TxtRender), TextR, DrawFlags);
  end;
end;

{ TFormEditorBiblia }

procedure TFormEditorBiblia.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  FEstilo := TEstiloSlideBiblia.Create;
  FEstilo.AssignFrom(EstiloSlideBibliaGlobal);

  FBmpSlideBuffer := TBitmap.Create;
  FBmpSlideBuffer.PixelFormat := pf24bit;

  FCamadaSelecionadaIdx := 5; { Corpo do Versiculo por padrao }
  FpopulandoProps := False;
  FArrastando := False;
  FHandleAtivo := haNenhum;

  FExemploRef := 'Salmos 23:1';
  FExemploTest := 'AT';
  FExemploLivro := 'Salmos';
  FExemploCap := 23;
  FExemploVers := 1;
  FExemploTexto := 'O SENHOR '#233' o meu pastor; nada me faltar'#225'. Deitar-me faz em verdes pastos, guia-me mansamente a '#225'guas tranq'#252'ilas.';

  pnlCanvasHost.DoubleBuffered := True;
  pnlRightDock.DoubleBuffered := True;
  lbCamadas.DoubleBuffered := True;

  { Popula lista de fontes com as principais no topo + fontes do Windows }
  cboFonteNome.Items.Clear;
  cboFonteNome.Items.Add('Georgia');
  cboFonteNome.Items.Add('Inter');
  cboFonteNome.Items.Add('Segoe UI');
  cboFonteNome.Items.Add('Times New Roman');
  cboFonteNome.Items.Add('Arial');
  cboFonteNome.Items.Add('Trebuchet MS');
  cboFonteNome.Items.Add('Verdana');
  cboFonteNome.Items.Add('Tahoma');
  cboFonteNome.Items.Add('Palatino Linotype');
  cboFonteNome.Items.Add('Garamond');
  cboFonteNome.Items.Add('Impact');
  for I := 0 to Screen.Fonts.Count - 1 do
    if cboFonteNome.Items.IndexOf(Screen.Fonts[I]) < 0 then
      cboFonteNome.Items.Add(Screen.Fonts[I]);

  Self.OnMouseWheel := EditorMouseWheel;
  AjustarLayoutResponsivoEditor;
end;

procedure TFormEditorBiblia.FormDestroy(Sender: TObject);
begin
  FBmpSlideBuffer.Free;
  FEstilo.Free;
end;

procedure TFormEditorBiblia.DefinirVersiculoExemplo(const ARef, ATest, ALivro: string;
  ACap, AVers: Integer; const ATexto: string);
begin
  if Trim(ATexto) = '' then Exit;
  FExemploRef := ARef;
  FExemploTest := ATest;
  FExemploLivro := ALivro;
  FExemploCap := ACap;
  FExemploVers := AVers;
  FExemploTexto := ATexto;
end;

procedure TFormEditorBiblia.AjustarLayoutResponsivoEditor;
var
  RightX, FooterW, DicaW: Integer;
begin
  if (pnlTopBar = nil) or (btnSalvarAplicar = nil) then Exit;

  { Garante que os botoes da direita na barra superior NUNCA fiquem cortados }
  RightX := pnlTopBar.ClientWidth - 12;

  btnSalvarAplicar.Width := 130;
  btnSalvarAplicar.Left := RightX - btnSalvarAplicar.Width;
  RightX := btnSalvarAplicar.Left - 6;

  btnCancelar.Width := 82;
  btnCancelar.Left := RightX - btnCancelar.Width;
  RightX := btnCancelar.Left - 6;

  btnRestaurarPadrao.Width := 82;
  btnRestaurarPadrao.Left := RightX - btnRestaurarPadrao.Width;
  RightX := btnRestaurarPadrao.Left - 10;

  chkGuiasSnap.Width := 126;
  chkGuiasSnap.Left := RightX - chkGuiasSnap.Width;
  RightX := chkGuiasSnap.Left - 8;

  btnCentralizarV.Width := 88;
  btnCentralizarV.Left := RightX - btnCentralizarV.Width;
  RightX := btnCentralizarV.Left - 6;

  btnCentralizarH.Width := 92;
  btnCentralizarH.Left := RightX - btnCentralizarH.Width;
  RightX := btnCentralizarH.Left - 10;

  if RightX > 365 then
  begin
    lblPreset.Visible := True;
    cboPresets.Visible := True;
    lblPreset.Left := 252;
    cboPresets.Left := 300;
    cboPresets.Width := Min(215, Max(110, RightX - 300));
  end
  else
  begin
    lblPreset.Visible := False;
    cboPresets.Visible := False;
  end;

  { Garante que o rodape do palco nunca sobreponha as dicas e coordenadas }
  if (pnlCanvasFooter <> nil) and (lblStatusCanvas <> nil) and (lblDicaCanvas <> nil) then
  begin
    FooterW := pnlCanvasFooter.ClientWidth;
    DicaW := lblDicaCanvas.Width;
    if FooterW > 650 then
    begin
      lblDicaCanvas.Visible := True;
      lblDicaCanvas.Left := FooterW - DicaW - 12;
      lblStatusCanvas.Left := 12;
      lblStatusCanvas.Width := Max(200, lblDicaCanvas.Left - 24);
    end
    else
    begin
      lblDicaCanvas.Visible := False;
      lblStatusCanvas.Left := 12;
      lblStatusCanvas.Width := Max(200, FooterW - 24);
    end;
  end;
end;

procedure TFormEditorBiblia.FormShow(Sender: TObject);
var
  I: Integer;
begin
  AjustarLayoutResponsivoEditor;
  FEstilo.AssignFrom(EstiloSlideBibliaGlobal);
  FCamadaSelecionadaIdx := -1;

  { Seleciona por padrao a camada de texto do versiculo (CORPO_VERSICULO) }
  for I := 0 to FEstilo.Camadas.Count - 1 do
    if SameText(TCamadaBiblia(FEstilo.Camadas[I]).ID, 'CORPO_VERSICULO') then
    begin
      FCamadaSelecionadaIdx := I;
      Break;
    end;

  if (FCamadaSelecionadaIdx < 0) and (FEstilo.Camadas.Count > 0) then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;

  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  CarregarPropriedadesFundoNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.FormResize(Sender: TObject);
begin
  AjustarLayoutResponsivoEditor;
  pbCanvas.Invalidate;
end;

function TFormEditorBiblia.CamadaSelecionada: TCamadaBiblia;
begin
  if (FCamadaSelecionadaIdx >= 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count) then
    Result := TCamadaBiblia(FEstilo.Camadas[FCamadaSelecionadaIdx])
  else
    Result := nil;
end;

function TFormEditorBiblia.CalcularSlideRectNoCanvas: TRect;
var
  AvailW, AvailH, SlideW, SlideH, LeftX, TopY: Integer;
begin
  AvailW := pbCanvas.Width - 40;
  AvailH := pbCanvas.Height - 40;
  if AvailW < 160 then AvailW := 160;
  if AvailH < 90 then AvailH := 90;

  { Mantem proporcao Widescreen 16:9 exata }
  SlideW := AvailW;
  SlideH := (SlideW * 9) div 16;
  if SlideH > AvailH then
  begin
    SlideH := AvailH;
    SlideW := (SlideH * 16) div 9;
  end;

  LeftX := (pbCanvas.Width - SlideW) div 2;
  TopY := (pbCanvas.Height - SlideH) div 2;
  Result := Rect(LeftX, TopY, LeftX + SlideW, TopY + SlideH);
end;

procedure TFormEditorBiblia.ObterHandlesCamada(const ARectCamada: TRect;
  out AHandles: array of TRect);
const
  HS = 5;
var
  MX, MY: Integer;
begin
  MX := (ARectCamada.Left + ARectCamada.Right) div 2;
  MY := (ARectCamada.Top + ARectCamada.Bottom) div 2;

  AHandles[0] := Rect(ARectCamada.Left - HS, ARectCamada.Top - HS, ARectCamada.Left + HS, ARectCamada.Top + HS);       { haSupEsq }
  AHandles[1] := Rect(MX - HS, ARectCamada.Top - HS, MX + HS, ARectCamada.Top + HS);                                   { haSupMeio }
  AHandles[2] := Rect(ARectCamada.Right - HS, ARectCamada.Top - HS, ARectCamada.Right + HS, ARectCamada.Top + HS);     { haSupDir }
  AHandles[3] := Rect(ARectCamada.Left - HS, MY - HS, ARectCamada.Left + HS, MY + HS);                                 { haMeioEsq }
  AHandles[4] := Rect(ARectCamada.Right - HS, MY - HS, ARectCamada.Right + HS, MY + HS);                               { haMeioDir }
  AHandles[5] := Rect(ARectCamada.Left - HS, ARectCamada.Bottom - HS, ARectCamada.Left + HS, ARectCamada.Bottom + HS); { haInfEsq }
  AHandles[6] := Rect(MX - HS, ARectCamada.Bottom - HS, MX + HS, ARectCamada.Bottom + HS);                             { haInfMeio }
  AHandles[7] := Rect(ARectCamada.Right - HS, ARectCamada.Bottom - HS, ARectCamada.Right + HS, ARectCamada.Bottom + HS); { haInfDir }
end;

function TFormEditorBiblia.TestarHandleMouse(X, Y: Integer; const ARectCamada: TRect): THandleArrasto;
var
  Handles: array[0..7] of TRect;
  Pt: TPoint;
begin
  Result := haNenhum;
  Pt := Point(X, Y);
  ObterHandlesCamada(ARectCamada, Handles);

  if PtInRect(Handles[0], Pt) then Result := haSupEsq
  else if PtInRect(Handles[1], Pt) then Result := haSupMeio
  else if PtInRect(Handles[2], Pt) then Result := haSupDir
  else if PtInRect(Handles[3], Pt) then Result := haMeioEsq
  else if PtInRect(Handles[4], Pt) then Result := haMeioDir
  else if PtInRect(Handles[5], Pt) then Result := haInfEsq
  else if PtInRect(Handles[6], Pt) then Result := haInfMeio
  else if PtInRect(Handles[7], Pt) then Result := haInfDir
  else if PtInRect(ARectCamada, Pt) then Result := haMover;
end;

function TFormEditorBiblia.EncontrarCamadaEmPonto(X, Y: Integer): Integer;
var
  I, SlideW, SlideH: Integer;
  L: TCamadaBiblia;
  RLocal, RCanvas: TRect;
  Pt: TPoint;
begin
  Result := -1;
  Pt := Point(X, Y);
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  { Procura do topo (ultima camada desenhada) para a base, priorizando camadas menores/texto antes de molduras de tela inteira }
  for I := FEstilo.Camadas.Count - 1 downto 0 do
  begin
    L := TCamadaBiblia(FEstilo.Camadas[I]);
    if (not L.Visivel) or L.Bloqueada then Continue;
    if L.Tipo = tcbCaixaMoldura then Continue;

    RLocal := L.ObterRectPixels(SlideW, SlideH);
    RCanvas := RLocal;
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    InflateRect(RCanvas, 4, 4);
    if PtInRect(RCanvas, Pt) then
    begin
      Result := I;
      Exit;
    end;
  end;

  { Se nao clicou em texto/linha, verifica molduras }
  for I := FEstilo.Camadas.Count - 1 downto 0 do
  begin
    L := TCamadaBiblia(FEstilo.Camadas[I]);
    if (not L.Visivel) or L.Bloqueada then Continue;

    RLocal := L.ObterRectPixels(SlideW, SlideH);
    RCanvas := RLocal;
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    if PtInRect(RCanvas, Pt) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure TFormEditorBiblia.pbCanvasPaint(Sender: TObject);
var
  C: TCanvas;
  SlideW, SlideH, I, MidX, MidY: Integer;
  L: TCamadaBiblia;
  RLocal, RCanvas, TagR: TRect;
  Handles: array[0..7] of TRect;
  TagTxt: string;
begin
  C := pbCanvas.Canvas;

  { Fundo cinza-chumbo escuro estilo Adobe Photoshop Workspace }
  C.Brush.Color := RGB(30, 34, 42);
  C.Brush.Style := bsSolid;
  C.FillRect(pbCanvas.ClientRect);

  FSlideRectNoCanvas := CalcularSlideRectNoCanvas;
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;

  { Sombra projetada do palco 16:9 }
  C.Brush.Color := RGB(15, 18, 24);
  C.FillRect(Rect(FSlideRectNoCanvas.Left + 6, FSlideRectNoCanvas.Top + 6,
                  FSlideRectNoCanvas.Right + 6, FSlideRectNoCanvas.Bottom + 6));

  { Renderiza o Slide no Buffer Offscreen e desenha no Palco }
  FEstilo.RenderizarSlide(FBmpSlideBuffer, SlideW, SlideH,
    FExemploRef, FExemploTest, FExemploLivro, FExemploCap, FExemploVers,
    FExemploTexto, False, False);
  C.Draw(FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top, FBmpSlideBuffer);

  { Borda externa sutil do palco }
  C.Brush.Style := bsClear;
  C.Pen.Color := RGB(71, 85, 105);
  C.Pen.Style := psSolid;
  C.Pen.Width := 1;
  C.Rectangle(FSlideRectNoCanvas.Left - 1, FSlideRectNoCanvas.Top - 1,
              FSlideRectNoCanvas.Right + 1, FSlideRectNoCanvas.Bottom + 1);

  { Guias de Grade / Alinhamento (Estilo Photoshop / Canva) }
  if chkGuiasSnap.Checked then
  begin
    MidX := (FSlideRectNoCanvas.Left + FSlideRectNoCanvas.Right) div 2;
    MidY := (FSlideRectNoCanvas.Top + FSlideRectNoCanvas.Bottom) div 2;

    C.Pen.Style := psDot;
    C.Pen.Width := 1;
    if FSnapGuiaVerticalAtiva then
      C.Pen.Color := RGB(244, 63, 94) { Magenta/Rosa quando alinhado no centro exato }
    else
      C.Pen.Color := RGB(56, 189, 248);
    C.MoveTo(MidX, FSlideRectNoCanvas.Top);
    C.LineTo(MidX, FSlideRectNoCanvas.Bottom);

    if FSnapGuiaHorizontalAtiva then
      C.Pen.Color := RGB(244, 63, 94)
    else
      C.Pen.Color := RGB(56, 189, 248);
    C.MoveTo(FSlideRectNoCanvas.Left, MidY);
    C.LineTo(FSlideRectNoCanvas.Right, MidY);
    C.Pen.Style := psSolid;
  end;

  { Desenha Bounding Box + 8 Alcas (Handles) da Camada Selecionada }
  L := CamadaSelecionada;
  if (L <> nil) and L.Visivel then
  begin
    RLocal := L.ObterRectPixels(SlideW, SlideH);
    RCanvas := RLocal;
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);

    C.Brush.Style := bsClear;
    if L.Bloqueada then
      C.Pen.Color := RGB(245, 158, 11)
    else
      C.Pen.Color := RGB(0, 229, 255); { Ciano Photoshop }
    C.Pen.Width := 2;
    C.Rectangle(RCanvas);
    C.Pen.Width := 1;

    { Etiqueta com o nome da camada selecionada no topo esquerdo da caixa }
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    TagTxt := L.Nome;
    if L.Bloqueada then TagTxt := TagTxt + ' [BLOQUEADA]';
    TagR := Rect(RCanvas.Left, RCanvas.Top - 19,
                 RCanvas.Left + C.TextWidth(TagTxt) + 12, RCanvas.Top - 1);
    if TagR.Top < 2 then
      OffsetRect(TagR, 0, 20);
    C.Brush.Color := RGB(14, 116, 144);
    C.Brush.Style := bsSolid;
    C.FillRect(TagR);
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(TagTxt), Length(TagTxt), TagR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    { 8 Alcas quadradas de redimensionamento }
    if not L.Bloqueada then
    begin
      ObterHandlesCamada(RCanvas, Handles);
      C.Brush.Color := clWhite;
      C.Brush.Style := bsSolid;
      C.Pen.Color := RGB(2, 132, 199);
      C.Pen.Width := 1;
      for I := 0 to 7 do
        C.Rectangle(Handles[I]);
    end;
  end;
end;

procedure TFormEditorBiblia.pbCanvasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  L: TCamadaBiblia;
  SlideW, SlideH, NovoIdx: Integer;
  RCanvas: TRect;
  H: THandleArrasto;
begin
  if Button <> mbLeft then Exit;

  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  L := CamadaSelecionada;
  if (L <> nil) and L.Visivel and (not L.Bloqueada) then
  begin
    RCanvas := L.ObterRectPixels(SlideW, SlideH);
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    H := TestarHandleMouse(X, Y, RCanvas);
    if H <> haNenhum then
    begin
      { Se clicou em cima de outra camada que esta por cima da atual, verifica }
      if H = haMover then
      begin
        NovoIdx := EncontrarCamadaEmPonto(X, Y);
        if (NovoIdx >= 0) and (NovoIdx <> FCamadaSelecionadaIdx) then
        begin
          FCamadaSelecionadaIdx := NovoIdx;
          L := CamadaSelecionada;
          AtualizarListaCamadas;
          CarregarPropriedadesCamadaNaUI;
        end;
      end;

      if (L <> nil) and (not L.Bloqueada) then
      begin
        FArrastando := True;
        FHandleAtivo := H;
        FMouseDownPt := Point(X, Y);
        FOrigX := L.X;
        FOrigY := L.Y;
        FOrigW := L.W;
        FOrigH := L.H;
        pbCanvas.Invalidate;
        Exit;
      end;
    end;
  end;

  { Caso contrario, procura qual camada foi clicada }
  NovoIdx := EncontrarCamadaEmPonto(X, Y);
  if NovoIdx >= 0 then
  begin
    FCamadaSelecionadaIdx := NovoIdx;
    L := CamadaSelecionada;
    AtualizarListaCamadas;
    CarregarPropriedadesCamadaNaUI;
    AtualizarStatusCoordenadas;
    if (L <> nil) and (not L.Bloqueada) then
    begin
      FArrastando := True;
      FHandleAtivo := haMover;
      FMouseDownPt := Point(X, Y);
      FOrigX := L.X;
      FOrigY := L.Y;
      FOrigW := L.W;
      FOrigH := L.H;
    end;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.pbCanvasMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  L: TCamadaBiblia;
  SlideW, SlideH: Integer;
  DX, DY, CentroX, CentroY: Double;
  RCanvas: TRect;
  H: THandleArrasto;
begin
  SlideW := FSlideRectNoCanvas.Right - FSlideRectNoCanvas.Left;
  SlideH := FSlideRectNoCanvas.Bottom - FSlideRectNoCanvas.Top;
  if (SlideW <= 10) or (SlideH <= 10) then Exit;

  L := CamadaSelecionada;

  if FArrastando and (L <> nil) and (not L.Bloqueada) then
  begin
    DX := (X - FMouseDownPt.X) / SlideW;
    DY := (Y - FMouseDownPt.Y) / SlideH;
    FSnapGuiaVerticalAtiva := False;
    FSnapGuiaHorizontalAtiva := False;

    case FHandleAtivo of
      haMover:
      begin
        L.X := FOrigX + DX;
        L.Y := FOrigY + DY;

        { Snap magnetico no centro se Guias estiverem ativas }
        if chkGuiasSnap.Checked then
        begin
          CentroX := L.X + (L.W * 0.5);
          if Abs(CentroX - 0.50) < 0.012 then
          begin
            L.X := 0.50 - (L.W * 0.5);
            FSnapGuiaVerticalAtiva := True;
          end;
          CentroY := L.Y + (L.H * 0.5);
          if Abs(CentroY - 0.50) < 0.012 then
          begin
            L.Y := 0.50 - (L.H * 0.5);
            FSnapGuiaHorizontalAtiva := True;
          end;
        end;
      end;

      haSupEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;

      haSupMeio:
      begin
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;

      haSupDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
        L.Y := Min(FOrigY + FOrigH - 0.02, FOrigY + DY);
        L.H := Max(0.02, FOrigH - DY);
      end;

      haMeioEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
      end;

      haMeioDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
      end;

      haInfEsq:
      begin
        L.X := Min(FOrigX + FOrigW - 0.03, FOrigX + DX);
        L.W := Max(0.03, FOrigW - DX);
        L.H := Max(0.02, FOrigH + DY);
      end;

      haInfMeio:
      begin
        L.H := Max(0.02, FOrigH + DY);
      end;

      haInfDir:
      begin
        L.W := Max(0.03, FOrigW + DX);
        L.H := Max(0.02, FOrigH + DY);
      end;
    end;

    AtualizarStatusCoordenadas;
    FpopulandoProps := True;
    try
      edtPosX.Text := IntToStr(Round(L.X * 100));
      edtPosY.Text := IntToStr(Round(L.Y * 100));
      edtPosW.Text := IntToStr(Round(L.W * 100));
      edtPosH.Text := IntToStr(Round(L.H * 100));
    finally
      FpopulandoProps := False;
    end;
    pbCanvas.Invalidate;
    Exit;
  end;

  { Atualiza cursor conforme o handle sob o mouse }
  if (L <> nil) and L.Visivel and (not L.Bloqueada) then
  begin
    RCanvas := L.ObterRectPixels(SlideW, SlideH);
    OffsetRect(RCanvas, FSlideRectNoCanvas.Left, FSlideRectNoCanvas.Top);
    H := TestarHandleMouse(X, Y, RCanvas);
    case H of
      haSupEsq, haInfDir: pbCanvas.Cursor := crSizeNWSE;
      haSupDir, haInfEsq: pbCanvas.Cursor := crSizeNESW;
      haSupMeio, haInfMeio: pbCanvas.Cursor := crSizeNS;
      haMeioEsq, haMeioDir: pbCanvas.Cursor := crSizeWE;
      haMover: pbCanvas.Cursor := crSizeAll;
    else
      if EncontrarCamadaEmPonto(X, Y) >= 0 then
        pbCanvas.Cursor := crHandPoint
      else
        pbCanvas.Cursor := crDefault;
    end;
  end
  else
    pbCanvas.Cursor := crDefault;
end;

procedure TFormEditorBiblia.pbCanvasMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FArrastando then
  begin
    FArrastando := False;
    FHandleAtivo := haNenhum;
    FSnapGuiaVerticalAtiva := False;
    FSnapGuiaHorizontalAtiva := False;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.EditorMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  Pt: TPoint;
  L: TCamadaBiblia;
begin
  Pt := pbCanvas.ScreenToClient(MousePos);
  if PtInRect(pbCanvas.ClientRect, Pt) then
  begin
    L := CamadaSelecionada;
    if (L <> nil) and (L.Tipo = tcbTexto) and (not L.Bloqueada) then
    begin
      if WheelDelta > 0 then
        L.FonteTamanho := Min(140, L.FonteTamanho + 2)
      else
        L.FonteTamanho := Max(10, L.FonteTamanho - 2);
      CarregarPropriedadesCamadaNaUI;
      pbCanvas.Invalidate;
      Handled := True;
    end;
  end;
end;

procedure TFormEditorBiblia.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  L: TCamadaBiblia;
  Passo: Double;
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
    Exit;
  end;
  if (ssCtrl in Shift) and (Key = Ord('S')) then
  begin
    Key := 0;
    btnSalvarAplicarClick(nil);
    Exit;
  end;

  if (ActiveControl is TCustomEdit) or (ActiveControl is TCustomComboBox) or
     (ActiveControl is TCustomListBox) then
    Exit;

  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;

  if ssShift in Shift then
    Passo := 0.010
  else
    Passo := 0.002;

  case Key of
    VK_LEFT:
      begin
        L.X := L.X - Passo;
        Key := 0;
      end;
    VK_RIGHT:
      begin
        L.X := L.X + Passo;
        Key := 0;
      end;
    VK_UP:
      begin
        L.Y := L.Y - Passo;
        Key := 0;
      end;
    VK_DOWN:
      begin
        L.Y := L.Y + Passo;
        Key := 0;
      end;
  else
    Exit;
  end;

  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.AtualizarStatusCoordenadas;
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then
    lblStatusCanvas.Caption := 'Nenhuma camada selecionada'
  else
    lblStatusCanvas.Caption := Format(
      'Camada: %s  |  X: %.1f%%  Y: %.1f%%  |  L: %.1f%%  A: %.1f%%  |  %s (%dpt)',
      [L.Nome, L.X * 100, L.Y * 100, L.W * 100, L.H * 100, L.FonteNome, L.FonteTamanho]);
end;

procedure TFormEditorBiblia.AtualizarListaCamadas;
var
  I, ListIdx: Integer;
  L: TCamadaBiblia;
begin
  lbCamadas.Items.BeginUpdate;
  try
    lbCamadas.Items.Clear;
    { Exibe no topo da lista a camada que esta mais a frente (igual ao Photoshop) }
    for I := FEstilo.Camadas.Count - 1 downto 0 do
    begin
      L := TCamadaBiblia(FEstilo.Camadas[I]);
      lbCamadas.Items.AddObject(L.Nome, TObject(I));
    end;

    for ListIdx := 0 to lbCamadas.Items.Count - 1 do
    begin
      if Integer(lbCamadas.Items.Objects[ListIdx]) = FCamadaSelecionadaIdx then
      begin
        lbCamadas.ItemIndex := ListIdx;
        Break;
      end;
    end;
  finally
    lbCamadas.Items.EndUpdate;
  end;
end;

procedure TFormEditorBiblia.lbCamadasDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CamadaIdx, MidY: Integer;
  L: TCamadaBiblia;
  EyeR, LockR, TxtR, PillR, IconR: TRect;
  Selecionado, IsHot: Boolean;
  TipoBadge: string;
  PillBg, PillFg, EyeCol: TColor;
begin
  C := lbCamadas.Canvas;
  if (Index < 0) or (Index >= lbCamadas.Items.Count) then Exit;

  CamadaIdx := Integer(lbCamadas.Items.Objects[Index]);
  if (CamadaIdx < 0) or (CamadaIdx >= FEstilo.Camadas.Count) then Exit;
  L := TCamadaBiblia(FEstilo.Camadas[CamadaIdx]);

  Selecionado := (CamadaIdx = FCamadaSelecionadaIdx);
  IsHot := (not Selecionado) and (lbCamadas.HotIndex = Index);
  MidY := (Rect.Top + Rect.Bottom) div 2;

  if Selecionado then
    C.Brush.Color := RGB(219, 234, 254)
  else if IsHot then
    C.Brush.Color := RGB(239, 246, 255)
  else if Odd(Index) then
    C.Brush.Color := RGB(248, 250, 252)
  else
    C.Brush.Color := clWhite;

  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  if Selecionado then
  begin
    C.Brush.Color := RGB(37, 99, 235);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top, Rect.Left + 3, Rect.Bottom - 1));
  end
  else if IsHot then
  begin
    C.Brush.Color := RGB(147, 197, 253);
    C.FillRect(Classes.Rect(Rect.Left, Rect.Top + 3, Rect.Left + 2, Rect.Bottom - 4));
  end;

  { Linha inferior divisoria }
  C.Pen.Color := RGB(226, 232, 240);
  C.MoveTo(Rect.Left, Rect.Bottom - 1);
  C.LineTo(Rect.Right, Rect.Bottom - 1);

  { Botao Olho (Visibilidade): 4..26px }
  EyeR := Classes.Rect(Rect.Left + 4, MidY - 10, Rect.Left + 26, MidY + 10);
  if L.Visivel then
  begin
    DrawSmoothRoundRect(C, EyeR, 5, RGB(37, 99, 235), RGB(29, 78, 216), 1);
    EyeCol := clWhite;
    IconR := Classes.Rect((EyeR.Left + EyeR.Right) div 2 - 6, MidY - 6,
      (EyeR.Left + EyeR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikEye, EyeCol, False, wisDuotone);
  end
  else
  begin
    DrawSmoothRoundRect(C, EyeR, 5, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    EyeCol := RGB(148, 163, 184);
    IconR := Classes.Rect((EyeR.Left + EyeR.Right) div 2 - 6, MidY - 6,
      (EyeR.Left + EyeR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikEyeOff, EyeCol, False, wisDuotone);
  end;

  { Botao Cadeado (Bloqueio): 30..52px }
  LockR := Classes.Rect(Rect.Left + 30, MidY - 10, Rect.Left + 52, MidY + 10);
  if L.Bloqueada then
  begin
    DrawSmoothRoundRect(C, LockR, 5, RGB(254, 243, 199), RGB(245, 158, 11), 1);
    IconR := Classes.Rect((LockR.Left + LockR.Right) div 2 - 6, MidY - 6,
      (LockR.Left + LockR.Right) div 2 + 6, MidY + 6);
    DrawWebIcon(C, IconR, wikLock, RGB(180, 83, 9), False, wisDuotone);
  end
  else
  begin
    DrawSmoothRoundRect(C, LockR, 5, RGB(248, 250, 252), RGB(226, 232, 240), 1);
    DrawCircleGdip(C, (LockR.Left + LockR.Right) / 2, MidY, 3.0,
      clNone, RGB(148, 163, 184), 1.3, 255);
  end;

  { Nome da Camada }
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  if Selecionado then
  begin
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(30, 58, 138);
  end
  else if not L.Visivel then
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(148, 163, 184);
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := RGB(30, 41, 59);
  end;

  TxtR := Classes.Rect(Rect.Left + 58, Rect.Top, Rect.Right - 46, Rect.Bottom);
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(L.Nome), Length(L.Nome), TxtR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  { Pill do Tipo da Camada a direita }
  case L.Tipo of
    tcbTexto:
      begin
        TipoBadge := 'TXT';
        PillBg := RGB(239, 246, 255);
        PillFg := RGB(37, 99, 235);
      end;
    tcbCaixaMoldura:
      begin
        TipoBadge := 'BOX';
        PillBg := RGB(238, 242, 255);
        PillFg := RGB(79, 70, 229);
      end;
  else
    begin
      TipoBadge := 'LIN';
      PillBg := RGB(241, 245, 249);
      PillFg := RGB(71, 85, 105);
    end;
  end;
  PillR := Classes.Rect(Rect.Right - 42, MidY - 9, Rect.Right - 6, MidY + 9);
  DrawSmoothRoundRect(C, PillR, 5, PillBg, clNone, 0);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := PillFg;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(TipoBadge), Length(TipoBadge), PillR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormEditorBiblia.lbCamadasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ItemIdx, CamadaIdx: Integer;
  L: TCamadaBiblia;
begin
  ItemIdx := lbCamadas.ItemAtPos(Point(X, Y), True);
  if (ItemIdx < 0) or (ItemIdx >= lbCamadas.Items.Count) then Exit;

  CamadaIdx := Integer(lbCamadas.Items.Objects[ItemIdx]);
  if (CamadaIdx < 0) or (CamadaIdx >= FEstilo.Camadas.Count) then Exit;
  L := TCamadaBiblia(FEstilo.Camadas[CamadaIdx]);

  { Clique no botao Olho (ON/OFF) }
  if (X >= 4) and (X <= 26) then
  begin
    L.Visivel := not L.Visivel;
    lbCamadas.Invalidate;
    pbCanvas.Invalidate;
    Exit;
  end;

  { Clique no botao Cadeado (FIX/LIV) }
  if (X >= 30) and (X <= 52) then
  begin
    L.Bloqueada := not L.Bloqueada;
    lbCamadas.Invalidate;
    pbCanvas.Invalidate;
    Exit;
  end;

  FCamadaSelecionadaIdx := CamadaIdx;
  lbCamadas.ItemIndex := ItemIdx;
  lbCamadas.Invalidate;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.lbCamadasClick(Sender: TObject);
begin
  if (lbCamadas.ItemIndex >= 0) and (lbCamadas.ItemIndex < lbCamadas.Items.Count) then
  begin
    FCamadaSelecionadaIdx := Integer(lbCamadas.Items.Objects[lbCamadas.ItemIndex]);
    lbCamadas.Invalidate;
    CarregarPropriedadesCamadaNaUI;
    AtualizarStatusCoordenadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.CarregarPropriedadesCamadaNaUI;
var
  L: TCamadaBiblia;
  IdxF: Integer;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;

  FpopulandoProps := True;
  try
    lblPropNome.Caption := 'CAMADA: ' + AnsiUpperCase(L.Nome);
    edtPropTexto.Text := L.TextoTemplate;
    edtPropTexto.Enabled := (L.Tipo = tcbTexto);

    IdxF := cboFonteNome.Items.IndexOf(L.FonteNome);
    if IdxF >= 0 then
      cboFonteNome.ItemIndex := IdxF
    else
      cboFonteNome.ItemIndex := 0;

    edtFonteTam.Text := IntToStr(L.FonteTamanho);
    chkAutoAjustar.Checked := L.AutoAjustarFonte;
    chkAspasAuto.Checked := L.AspasAutomaticas;
    chkCaixaAlta.Checked := L.CaixaAlta;

    pnlCorTextoPreview.Color := L.CorTexto;
    chkSombraTexto.Checked := L.SombraAtiva;
    pnlCorSombraPreview.Color := L.CorSombra;

    chkFundoCaixa.Checked := L.FundoAtivo;
    pnlCorFundoCaixaPreview.Color := L.CorFundo;
    chkBordaCaixa.Checked := L.BordaAtiva;
    pnlCorBordaCaixaPreview.Color := L.CorBorda;
    edtRaioCantos.Text := IntToStr(L.RaioCantos);
    edtEspessuraBorda.Text := IntToStr(L.EspessuraBorda);

    edtPosX.Text := IntToStr(Round(L.X * 100));
    edtPosY.Text := IntToStr(Round(L.Y * 100));
    edtPosW.Text := IntToStr(Round(L.W * 100));
    edtPosH.Text := IntToStr(Round(L.H * 100));

    AtualizarBotoesFormatacaoUI;
  finally
    FpopulandoProps := False;
  end;
end;

procedure TFormEditorBiblia.AtualizarBotoesFormatacaoUI;
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;

  if L.Negrito then btnNegrito.ButtonStyle := wbsPrimary else btnNegrito.ButtonStyle := wbsSecondary;
  if L.Italico then btnItalico.ButtonStyle := wbsPrimary else btnItalico.ButtonStyle := wbsSecondary;
  if L.Sublinhado then btnSublinhado.ButtonStyle := wbsPrimary else btnSublinhado.ButtonStyle := wbsSecondary;

  if L.AlinhamentoH = 0 then btnAlinEsq.ButtonStyle := wbsPrimary else btnAlinEsq.ButtonStyle := wbsSecondary;
  if L.AlinhamentoH = 1 then btnAlinCentro.ButtonStyle := wbsPrimary else btnAlinCentro.ButtonStyle := wbsSecondary;
  if L.AlinhamentoH = 2 then btnAlinDir.ButtonStyle := wbsPrimary else btnAlinDir.ButtonStyle := wbsSecondary;
end;

procedure TFormEditorBiblia.CarregarPropriedadesFundoNaUI;
begin
  FpopulandoProps := True;
  try
    cboTipoFundo.ItemIndex := FEstilo.TipoFundo;
    pnlCorFundo1Preview.Color := FEstilo.CorFundo1;
    pnlCorFundo2Preview.Color := FEstilo.CorFundo2;
    edtImgFundo.Text := FEstilo.CaminhoImagemFundo;
    tbEscurecerImg.Position := FEstilo.EscurecerImagem;
    lblEscurecerValor.Caption := IntToStr(FEstilo.EscurecerImagem) + '%';
  finally
    FpopulandoProps := False;
  end;
end;

procedure TFormEditorBiblia.PropCamadaChange(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  if FpopulandoProps then Exit;
  L := CamadaSelecionada;
  if L = nil then Exit;

  L.TextoTemplate := edtPropTexto.Text;
  if cboFonteNome.ItemIndex >= 0 then
    L.FonteNome := cboFonteNome.Items[cboFonteNome.ItemIndex];
  L.FonteTamanho := Max(8, Min(160, StrToIntDef(edtFonteTam.Text, L.FonteTamanho)));
  L.AutoAjustarFonte := chkAutoAjustar.Checked;
  L.AspasAutomaticas := chkAspasAuto.Checked;
  L.CaixaAlta := chkCaixaAlta.Checked;
  L.SombraAtiva := chkSombraTexto.Checked;
  L.FundoAtivo := chkFundoCaixa.Checked;
  L.BordaAtiva := chkBordaCaixa.Checked;
  L.RaioCantos := Max(0, Min(60, StrToIntDef(edtRaioCantos.Text, L.RaioCantos)));
  L.EspessuraBorda := Max(1, Min(12, StrToIntDef(edtEspessuraBorda.Text, L.EspessuraBorda)));

  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnTamMenosClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  L.FonteTamanho := Max(8, L.FonteTamanho - 2);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnTamMaisClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  L.FonteTamanho := Min(160, L.FonteTamanho + 2);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnEstiloFonteClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  if Sender = btnNegrito then L.Negrito := not L.Negrito
  else if Sender = btnItalico then L.Italico := not L.Italico
  else if Sender = btnSublinhado then L.Sublinhado := not L.Sublinhado;
  AtualizarBotoesFormatacaoUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnAlinhamentoClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  if Sender = btnAlinEsq then L.AlinhamentoH := 0
  else if Sender = btnAlinCentro then L.AlinhamentoH := 1
  else if Sender = btnAlinDir then L.AlinhamentoH := 2;
  AtualizarBotoesFormatacaoUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnEscolherCorTextoClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorTexto;
  if dlgCor.Execute then
  begin
    L.CorTexto := dlgCor.Color;
    pnlCorTextoPreview.Color := L.CorTexto;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnEscolherCorSombraClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorSombra;
  if dlgCor.Execute then
  begin
    L.CorSombra := dlgCor.Color;
    L.SombraAtiva := True;
    chkSombraTexto.Checked := True;
    pnlCorSombraPreview.Color := L.CorSombra;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnEscolherCorFundoCaixaClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorFundo;
  if dlgCor.Execute then
  begin
    L.CorFundo := dlgCor.Color;
    L.FundoAtivo := True;
    chkFundoCaixa.Checked := True;
    pnlCorFundoCaixaPreview.Color := L.CorFundo;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnEscolherCorBordaCaixaClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if L = nil then Exit;
  dlgCor.Color := L.CorBorda;
  if dlgCor.Execute then
  begin
    L.CorBorda := dlgCor.Color;
    L.BordaAtiva := True;
    chkBordaCaixa.Checked := True;
    pnlCorBordaCaixaPreview.Color := L.CorBorda;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.edtCoordenadasExit(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  if FpopulandoProps then Exit;
  L := CamadaSelecionada;
  if L = nil then Exit;

  L.X := StrToIntDef(edtPosX.Text, Round(L.X * 100)) / 100.0;
  L.Y := StrToIntDef(edtPosY.Text, Round(L.Y * 100)) / 100.0;
  L.W := Max(3, StrToIntDef(edtPosW.Text, Round(L.W * 100))) / 100.0;
  L.H := Max(2, StrToIntDef(edtPosH.Text, Round(L.H * 100))) / 100.0;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.PropFundoChange(Sender: TObject);
begin
  if FpopulandoProps then Exit;
  if cboTipoFundo.ItemIndex >= 0 then
    FEstilo.TipoFundo := cboTipoFundo.ItemIndex;
  FEstilo.CaminhoImagemFundo := Trim(edtImgFundo.Text);
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnEscolherCorFundo1Click(Sender: TObject);
begin
  dlgCor.Color := FEstilo.CorFundo1;
  if dlgCor.Execute then
  begin
    FEstilo.CorFundo1 := dlgCor.Color;
    pnlCorFundo1Preview.Color := FEstilo.CorFundo1;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnEscolherCorFundo2Click(Sender: TObject);
begin
  dlgCor.Color := FEstilo.CorFundo2;
  if dlgCor.Execute then
  begin
    FEstilo.CorFundo2 := dlgCor.Color;
    pnlCorFundo2Preview.Color := FEstilo.CorFundo2;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnSelecionarImgFundoClick(Sender: TObject);
begin
  if dlgAbrirImagem.Execute then
  begin
    FEstilo.CaminhoImagemFundo := dlgAbrirImagem.FileName;
    FEstilo.TipoFundo := 2;
    CarregarPropriedadesFundoNaUI;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnLimparImgFundoClick(Sender: TObject);
begin
  FEstilo.CaminhoImagemFundo := '';
  if FEstilo.TipoFundo = 2 then
    FEstilo.TipoFundo := 0;
  CarregarPropriedadesFundoNaUI;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.tbEscurecerImgChange(Sender: TObject);
begin
  if FpopulandoProps then Exit;
  FEstilo.EscurecerImagem := tbEscurecerImg.Position;
  lblEscurecerValor.Caption := IntToStr(FEstilo.EscurecerImagem) + '%';
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.cboPresetsChange(Sender: TObject);
begin
  if cboPresets.ItemIndex < 0 then Exit;
  FEstilo.CarregarPreset(cboPresets.ItemIndex);
  if FEstilo.Camadas.Count > 0 then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1
  else
    FCamadaSelecionadaIdx := -1;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  CarregarPropriedadesFundoNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnCentralizarHClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;
  L.X := 0.50 - (L.W * 0.5);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnCentralizarVClick(Sender: TObject);
var
  L: TCamadaBiblia;
begin
  L := CamadaSelecionada;
  if (L = nil) or L.Bloqueada then Exit;
  L.Y := 0.50 - (L.H * 0.5);
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.chkGuiasSnapClick(Sender: TObject);
begin
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnNovaCamadaClick(Sender: TObject);
var
  Nova: TCamadaBiblia;
  Num: Integer;
begin
  Num := FEstilo.Camadas.Count + 1;
  Nova := FEstilo.AdicionarCamada('CUSTOM_' + IntToStr(Num),
    Format('%d. Texto Personalizado', [Num]), tcbTexto, 0.25, 0.12, 0.50, 0.08);
  Nova.TextoTemplate := 'Texto Personalizado - {REFERENCIA}';
  Nova.FonteNome := ObterNomeFonte;
  Nova.FonteTamanho := 28;
  Nova.CorTexto := RGB(251, 191, 36);
  FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;
  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnExcluirCamadaClick(Sender: TObject);
begin
  if (FCamadaSelecionadaIdx < 0) or (FCamadaSelecionadaIdx >= FEstilo.Camadas.Count) then Exit;
  if FEstilo.Camadas.Count <= 1 then
  begin
    WebAlerta('O slide precisa manter pelo menos uma camada ativa.', 'Aten'#231#227'o', wdkInfo);
    Exit;
  end;

  TCamadaBiblia(FEstilo.Camadas[FCamadaSelecionadaIdx]).Free;
  FEstilo.Camadas.Delete(FCamadaSelecionadaIdx);
  if FCamadaSelecionadaIdx >= FEstilo.Camadas.Count then
    FCamadaSelecionadaIdx := FEstilo.Camadas.Count - 1;

  AtualizarListaCamadas;
  CarregarPropriedadesCamadaNaUI;
  AtualizarStatusCoordenadas;
  pbCanvas.Invalidate;
end;

procedure TFormEditorBiblia.btnSubirCamadaClick(Sender: TObject);
begin
  { Subir na lista visual = trazer para frente (aumentar indice em FEstilo.Camadas) }
  if (FCamadaSelecionadaIdx >= 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count - 1) then
  begin
    FEstilo.Camadas.Exchange(FCamadaSelecionadaIdx, FCamadaSelecionadaIdx + 1);
    Inc(FCamadaSelecionadaIdx);
    AtualizarListaCamadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnDescerCamadaClick(Sender: TObject);
begin
  { Descer na lista visual = enviar para tras (diminuir indice em FEstilo.Camadas) }
  if (FCamadaSelecionadaIdx > 0) and (FCamadaSelecionadaIdx < FEstilo.Camadas.Count) then
  begin
    FEstilo.Camadas.Exchange(FCamadaSelecionadaIdx, FCamadaSelecionadaIdx - 1);
    Dec(FCamadaSelecionadaIdx);
    AtualizarListaCamadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnRestaurarPadraoClick(Sender: TObject);
begin
  if WebConfirmar('Restaurar Layout Padr'#227'o?',
       'Deseja restaurar todas as camadas e posi'#231#245'es para o modelo Solene Dourado Padr'#227'o?',
       'Sim, Restaurar', 'Cancelar') then
  begin
    cboPresets.ItemIndex := 0;
    FEstilo.CarregarPreset(0);
    FCamadaSelecionadaIdx := 5;
    AtualizarListaCamadas;
    CarregarPropriedadesCamadaNaUI;
    CarregarPropriedadesFundoNaUI;
    AtualizarStatusCoordenadas;
    pbCanvas.Invalidate;
  end;
end;

procedure TFormEditorBiblia.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFormEditorBiblia.btnSalvarAplicarClick(Sender: TObject);
begin
  EstiloSlideBibliaGlobal.AssignFrom(FEstilo);
  EstiloSlideBibliaGlobal.SalvarEmArquivo(CaminhoArquivoEstiloBiblia);
  ModalResult := mrOk;
end;

initialization

finalization
  if G_EstiloSlideBiblia <> nil then
    FreeAndNil(G_EstiloSlideBiblia);

end.
