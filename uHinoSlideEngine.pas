unit uHinoSlideEngine;

{==============================================================================
  Letras Utility - Motor Nativo de Apresentacao de Hinos (.pptx -> GDI+ 16:9)
  Substitui a dependencia do Microsoft PowerPoint externo reproduzindo
  fielmente o padrao visual da igreja (background_hino.png, Capa, Estrofes
  #FFFFFF, Coro #FFFF00, Slide Final em Branco e Transicao Zoom 300ms).
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Forms, Controls, ZLib,
  IniFiles, ActiveX, Math, uVMixContracts;

type
  THinoSlideKind = (
    hskCapa,        // Slide 1: Titulo + (Autor: ...)
    hskEstrofe,     // Estrofe padrao (#FFFFFF)
    hskCoro,        // Coro / Refrao (#FFFF00)
    hskBlankFinal   // Slide final sem texto: apenas fundo limpo
  );

  THinoPresentation = class;

  THinoDeckSlide = class
  public
    SlideIndex: Integer;        // 1..N+2
    Kind: THinoSlideKind;
    BlocoNumero: Integer;       // Numero da estrofe (1..K) ou 0
    Linhas: TStringList;        // Linhas reais (<a:p> / <a:br/> preservados)
    TextoCorrido: string;       // Resumo em linha unica para cards
    FonteSugeridaPt: Integer;   // Escala normalizada para 9144000x5143500 (0 = padrao)
    CorHexCustom: string;
    TituloCapa: string;
    AutorCapa: string;
    HasCustomBox: Boolean;
    BoxX, BoxY, BoxW, BoxH: Double;
    { Medley: hino de onde o slide veio (nil = a propria apresentacao) }
    Origem: THinoPresentation;
    constructor Create;
    destructor Destroy; override;
    function RotuloCurto: string;
  end;

  TTipoCamadaHino = (tchTexto, tchCaixaMoldura, tchLinhaHorizontal);
  TEscopoSlideHino = (eshTodos, eshCapa, eshLetras);

  TCamadaHino = class
  public
    ID: string;
    Nome: string;
    Tipo: TTipoCamadaHino;
    Escopo: TEscopoSlideHino;
    Visivel: Boolean;
    Bloqueada: Boolean;
    { Coordenadas normalizadas (0.000 a 1.000) em relacao ao slide 16:9 }
    X: Double;
    Y: Double;
    W: Double;
    H: Double;
    { Conteudo e Tipografia (Escala em pt base 960x540 PPT) }
    TextoTemplate: string;
    FonteNome: string;
    FonteFallback: string;
    FonteTamanho: Integer;
    AutoAjustarFonte: Boolean;
    CaixaAlta: Boolean;
    Negrito: Boolean;
    Italico: Boolean;
    Sublinhado: Boolean;
    ContornoAtivo: Boolean;
    AlinhamentoH: Integer;      // 0 = Esquerda, 1 = Centro, 2 = Direita
    AlinhamentoV: Integer;      // 0 = Topo, 1 = Centro, 2 = Base
    CorTexto: TColor;
    CorCoro: TColor;            // Cor usada quando o slide e hskCoro (#FFFF00)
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
    procedure AssignFrom(AOrigem: TCamadaHino);
    function ObterRectPixels(AW, AH: Integer): TRect;
  end;

  TEstiloSlideHino = class
  private
    FCamadas: TList;
  public
    IdPreset: Integer;          // 0 = Classico PPT Fiel (padrao), 1..4 = outros presets
    NomePreset: string;
    TipoFundo: Integer;         // 0 = Gradiente, 1 = Cor Solida, 2 = Imagem/PPTX
    UsarImagemFundo: Boolean;   // mantido em sincronia com TipoFundo = 2
    UsarFundoEmbutidoPPTX: Boolean;
    CaminhoImagemFundo: string; // Ex: background_hino.png
    EscurecerFundoPct: Integer; // 0..90
    CorFundoTop: TColor;
    CorFundoBottom: TColor;
    FontePrincipal: string;     // Ex: VAGRundschriftD
    FonteFallback: string;      // CSV: Rounded Mplus 1c ExtraBold,Arial Rounded MT Bold,Arial,Inter,Segoe UI
    FonteCapaPt: Integer;       // Escala base PPT 720p/540pt (24pt por padrao)
    FonteAutorPt: Integer;      // 16pt por padrao
    FonteLetraPt: Integer;      // 32pt no Classico PPT; 52..58pt em presets tela cheia
    RespectFontePPTX: Boolean;  // True no Classico PPT; False em layouts customizados
    CorEstrofe: TColor;         // #FFFFFF
    CorCoro: TColor;            // #FFFF00
    SombraAtiva: Boolean;
    ContornoAtivo: Boolean;
    CaixaAlta: Boolean;
    LinhaDouradaCapa: Boolean;
    CapaHAlign: Integer;        // 0 = Esquerda, 1 = Centro
    LetraHAlign: Integer;       // 1 = Centro
    LetraVAlign: Integer;       // 1 = Meio
    CapaX, CapaY, CapaW, CapaH: Double;
    LetraX, LetraY, LetraW, LetraH: Double;
    TransicaoEstilo: TVMixTransitionStyle;
    TransicaoDuracaoMs: Integer;
    AutoSlideFinalEmBranco: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure LimparCamadas;
    function AdicionarCamada(const AID, ANome: string; ATipo: TTipoCamadaHino;
      AEscopo: TEscopoSlideHino; AX, AY, AW, AH: Double): TCamadaHino;
    function EncontrarCamada(const AID: string): TCamadaHino;
    procedure AssignFrom(AOrigem: TEstiloSlideHino);
    procedure SincronizarCamposLegado;
    procedure CarregarPreset(AIdPreset: Integer; const ARootPath: string = '');
    procedure CarregarDeArquivo(const ACaminhoIni: string);
    procedure SalvarEmArquivo(const ACaminhoIni: string);
    procedure CarregarConfigGlobal;
    function ResolverTextoCamada(ACamada: TCamadaHino; const APres: THinoPresentation;
      ASlide: THinoDeckSlide): string;
    property Camadas: TList read FCamadas;
  end;

  THinoConfigGeral = record
    UsarApresentadorNativo: Boolean;
    PermitirBotaoPPTExterno: Boolean;
    EstiloAtivo: Integer;
    ImagemFundoPadrao: string;
    UsarFundoEmbutidoPPTX: Boolean;
    FontePrincipal: string;
    FonteFallback: string;
    TransicaoPadrao: TVMixTransitionStyle;
    TransicaoDuracaoMs: Integer;
    AutoSlideFinalEmBranco: Boolean;
    PularParaSegundoSlideAoAbrir: Boolean;
    MonitorHinos: Integer;
  end;

  { Item de um medley (sequencia dinamica de hinos) }
  THinoItemMedley = record
    IdHino: Integer;
    CaminhoPPTX: string;
    Numero: string;
    Titulo: string;
    Autor: string;
    Hinario: string;
    LetraFallback: string;
  end;
  THinoItensMedley = array of THinoItemMedley;

  THinoPresentation = class
  private
    FIdHino: Integer;
    FNumero: string;
    FTitulo: string;
    FAutor: string;
    FHinario: string;
    FCaminhoPPTX: string;
    FCaminhoPPTXResolvido: string;
    FCarregadoDePPTX: Boolean;
    FSrcSlideWidthEmu: Integer;
    FSrcSlideHeightEmu: Integer;
    FSlides: TList;
    FFundoPPTXStream: TMemoryStream;
    FFundoPPTXSig: string;
    FTransicaoPPTXDetectada: Boolean;
    FTransicaoPPTXEstilo: TVMixTransitionStyle;
    FTransicaoPPTXDuracaoMs: Integer;
    FEhMedley: Boolean;
    FFilhos: TList;
    procedure LimparSlides;
    procedure LimparFilhos;
    function ResolverCaminhoPPTX(const ACaminho: string): string;
    procedure ParseTransicaoSlideXML(const AXmlUTF8: string);
    procedure ParseSlideCapaXML(const AXmlUTF8: string; ASlide: THinoDeckSlide);
    procedure ParseSlideLetraXML(const AXmlUTF8: string; ASlide: THinoDeckSlide);
    procedure NumerarEstrofesSequenciais;
    procedure ConstruirFallbackTexto(const ANumero, ATitulo, AAutor, ALetraTexto: string);
    procedure GarantirSlideFinalEmBranco;
  public
    constructor Create;
    destructor Destroy; override;
    function Carregar(AIdHino: Integer; const ACaminhoPPTX, ANumero, ATitulo,
      AAutor, AHinario, ALetraFallback: string): Boolean;
    function CarregarMedley(const AItens: THinoItensMedley): Boolean;
    function QtdHinos: Integer;
    function HinoDoMedley(AIdxHino: Integer): THinoPresentation;
    function PresDoSlide(AIndex0: Integer): THinoPresentation;
    function IndiceHinoDoSlide(AIndex0: Integer): Integer;
    function InicioDoHino(AIdxHino: Integer): Integer;
    function EncontrarInicioEstrofeNoHino(ANumEstrofe, AIndiceRef0: Integer): Integer;
    function SlideCount: Integer;
    function ObterSlide(AIndex0: Integer): THinoDeckSlide;
    function EncontrarProximoCoro(APartirDe0: Integer): Integer;
    function EncontrarInicioEstrofe(ANumEstrofe: Integer): Integer;

    property EhMedley: Boolean read FEhMedley;
    property IdHino: Integer read FIdHino;
    property Numero: string read FNumero;
    property Titulo: string read FTitulo;
    property Autor: string read FAutor;
    property Hinario: string read FHinario;
    property CaminhoPPTX: string read FCaminhoPPTX;
    property CaminhoPPTXResolvido: string read FCaminhoPPTXResolvido;
    property CarregadoDePPTX: Boolean read FCarregadoDePPTX;
    property SrcSlideWidthEmu: Integer read FSrcSlideWidthEmu;
    property SrcSlideHeightEmu: Integer read FSrcSlideHeightEmu;
    property FundoPPTXStream: TMemoryStream read FFundoPPTXStream;
    property FundoPPTXSig: string read FFundoPPTXSig;
    property TransicaoPPTXDetectada: Boolean read FTransicaoPPTXDetectada;
    property TransicaoPPTXEstilo: TVMixTransitionStyle read FTransicaoPPTXEstilo;
    property TransicaoPPTXDuracaoMs: Integer read FTransicaoPPTXDuracaoMs;
  end;

  THinoSlideRenderer = class
  public
    class procedure RenderizarSlide(const APres: THinoPresentation;
      ASlideIdx0: Integer; const AEstilo: TEstiloSlideHino;
      ABitmapDestino: TBitmap; ALargura, AAltura: Integer;
      ABlackout: Boolean = False; AFundoLimpo: Boolean = False);
    class procedure LimparCacheFundo;
  end;

const
  HINO_PRESET_MIN = 0;
  HINO_PRESET_MAX = 4;

function ObterQtdPresetsHino: Integer;
function ObterNomePresetHino(AIdPreset: Integer): string;
function ObterNomeCurtoPresetHino(AIdPreset: Integer): string;
function ObterDescricaoPresetHino(AIdPreset: Integer): string;
function EstiloSlideHinoGlobal: TEstiloSlideHino;
function CaminhoArquivoEstiloHino: string;
procedure ResetEstiloSlideHinoGlobalCache;
function LerConfigApresentacaoHinos: THinoConfigGeral;
procedure SalvarConfigApresentacaoHinos(const ACfg: THinoConfigGeral);
function TransStyleToStr(AStyle: TVMixTransitionStyle): string;
function StrToTransStyle(const AStr: string): TVMixTransitionStyle;
function DescompactarDeflateRawHino(const ACompBuf: Pointer;
  ACompSize, AUncompSize: Integer; out ASaida: string): Boolean;
procedure RegistrarFontesPrivadasPasta(const APastaFontes: string);
function ResolverNomeFonteAtiva(const AEstilo: TEstiloSlideHino): string;

implementation

uses
  udmDados, uTextoUtils, uHinoParser;

const
  FR_PRIVATE = $10;

type
  TGdipInput = packed record
    GdiplusVersion: Cardinal;
    DebugEventCallback: Pointer;
    SuppressBackgroundThread: BOOL;
    SuppressExternalCodecs: BOOL;
  end;

  TGpRectF = packed record
    X, Y, Width, Height: Single;
  end;
  PGpRectF = ^TGpRectF;

  TFondoCacheEntry = record
    Sig: string;
    Largura: Integer;
    Altura: Integer;
    Bmp: TBitmap;
  end;

function AddFontResourceExA(name: PAnsiChar; fl: DWORD; res: Pointer): Integer; stdcall; external 'gdi32.dll';
function RemoveFontResourceExA(name: PAnsiChar; fl: DWORD; res: Pointer): BOOL; stdcall; external 'gdi32.dll';

var
  G_GdipLib: HMODULE = 0;
  G_GdipToken: Cardinal = 0;
  G_GdipReady: Boolean = False;
  G_GdipFinalized: Boolean = False;
  G_PrivFontColl: Pointer = nil;
  G_InstFontColl: Pointer = nil;
  G_LoadedFonts: TStringList = nil;
  G_BgCache: array[0..7] of TFondoCacheEntry;
  G_BgCacheNext: Integer = 0;
  G_EstiloSlideHino: TEstiloSlideHino = nil;

  fnGdiplusStartup: function(out Token: Cardinal; const Input: TGdipInput; Output: Pointer): Integer; stdcall;
  fnGdiplusShutdown: procedure(Token: Cardinal); stdcall;
  fnGdipCreateFromHDC: function(hdc: HDC; out graphics: Pointer): Integer; stdcall;
  fnGdipDeleteGraphics: function(graphics: Pointer): Integer; stdcall;
  fnGdipSetSmoothingMode: function(graphics: Pointer; mode: Integer): Integer; stdcall;
  fnGdipSetInterpolationMode: function(graphics: Pointer; mode: Integer): Integer; stdcall;
  fnGdipSetTextRenderingHint: function(graphics: Pointer; hint: Integer): Integer; stdcall;
  fnGdipTranslateWorldTransform: function(graphics: Pointer; dx, dy: Single; order: Integer): Integer; stdcall;
  fnGdipScaleWorldTransform: function(graphics: Pointer; sx, sy: Single; order: Integer): Integer; stdcall;
  fnGdipResetWorldTransform: function(graphics: Pointer): Integer; stdcall;
  fnGdipCreateBitmapFromFile: function(filename: PWideChar; out bitmap: Pointer): Integer; stdcall;
  fnGdipCreateBitmapFromStream: function(stream: IStream; out bitmap: Pointer): Integer; stdcall;
  fnGdipDisposeImage: function(image: Pointer): Integer; stdcall;
  fnGdipDrawImageRectI: function(graphics, image: Pointer; x, y, width, height: Integer): Integer; stdcall;
  fnGdipCreateSolidFill: function(color: DWORD; out brush: Pointer): Integer; stdcall;
  fnGdipCreateLineBrushFromRect: function(rect: PGpRectF; c1, c2: DWORD; mode, wrap: Integer; out brush: Pointer): Integer; stdcall;
  fnGdipDeleteBrush: function(brush: Pointer): Integer; stdcall;
  fnGdipFillRectangle: function(graphics, brush: Pointer; x, y, w, h: Single): Integer; stdcall;
  fnGdipCreatePen1: function(color: DWORD; width: Single; unitType: Integer; out pen: Pointer): Integer; stdcall;
  fnGdipDeletePen: function(pen: Pointer): Integer; stdcall;
  fnGdipSetPenLineJoin: function(pen: Pointer; lineJoin: Integer): Integer; stdcall;
  fnGdipCreatePath: function(brushMode: Integer; out path: Pointer): Integer; stdcall;
  fnGdipDeletePath: function(path: Pointer): Integer; stdcall;
  fnGdipAddPathLine: function(path: Pointer; x1, y1, x2, y2: Single): Integer; stdcall;
  fnGdipAddPathArc: function(path: Pointer; x, y, width, height, startAngle, sweepAngle: Single): Integer; stdcall;
  fnGdipClosePathFigure: function(path: Pointer): Integer; stdcall;
  fnGdipAddPathString: function(path: Pointer; text: PWideChar; len: Integer;
    fontFamily: Pointer; style: Integer; emSize: Single; layoutRect: PGpRectF;
    strFormat: Pointer): Integer; stdcall;
  fnGdipFillPath: function(graphics, brush, path: Pointer): Integer; stdcall;
  fnGdipDrawPath: function(graphics, pen, path: Pointer): Integer; stdcall;
  fnGdipCreateFontFamilyFromName: function(name: PWideChar; fontCollection: Pointer; out fontFamily: Pointer): Integer; stdcall;
  fnGdipDeleteFontFamily: function(fontFamily: Pointer): Integer; stdcall;
  fnGdipCloneFontFamily: function(fontFamily: Pointer; out clonedFontFamily: Pointer): Integer; stdcall;
  fnGdipGetFamilyName: function(family: Pointer; name: PWideChar; language: Word): Integer; stdcall;
  fnGdipGetFontCollectionFamilyCount: function(fontCollection: Pointer; out numFound: Integer): Integer; stdcall;
  fnGdipGetFontCollectionFamilyList: function(fontCollection: Pointer; numSought: Integer; gpfamilies: Pointer; out numFound: Integer): Integer; stdcall;
  fnGdipNewInstalledFontCollection: function(out fontCollection: Pointer): Integer; stdcall;
  fnGdipIsStyleAvailable: function(fontFamily: Pointer; style: Integer; out isAvailable: BOOL): Integer; stdcall;
  fnGdipCreateFont: function(fontFamily: Pointer; emSize: Single; style, unitType: Integer; out font: Pointer): Integer; stdcall;
  fnGdipDeleteFont: function(font: Pointer): Integer; stdcall;
  fnGdipCreateStringFormat: function(formatAttributes: Integer; language: Word; out format: Pointer): Integer; stdcall;
  fnGdipDeleteStringFormat: function(format: Pointer): Integer; stdcall;
  fnGdipSetStringFormatAlign: function(format: Pointer; align: Integer): Integer; stdcall;
  fnGdipSetStringFormatLineAlign: function(format: Pointer; align: Integer): Integer; stdcall;
  fnGdipMeasureString: function(graphics: Pointer; text: PWideChar; len: Integer;
    font: Pointer; layoutRect: PGpRectF; strFormat: Pointer; boundingBox: PGpRectF;
    codepointsFitted, linesFilled: PInteger): Integer; stdcall;
  fnGdipDrawString: function(graphics: Pointer; text: PWideChar; len: Integer;
    font: Pointer; layoutRect: PGpRectF; strFormat, brush: Pointer): Integer; stdcall;
  fnGdipNewPrivateFontCollection: function(out fontCollection: Pointer): Integer; stdcall;
  fnGdipDeletePrivateFontCollection: function(var fontCollection: Pointer): Integer; stdcall;
  fnGdipPrivateAddFontFile: function(fontCollection: Pointer; filename: PWideChar): Integer; stdcall;

function GarantirGdipMotor: Boolean;
var
  Input: TGdipInput;
  FontsDir: string;
begin
  if G_GdipFinalized then
  begin
    Result := False;
    Exit;
  end;
  if G_GdipLib = 0 then
  begin
    G_GdipLib := LoadLibrary('gdiplus.dll');
    if G_GdipLib <> 0 then
    begin
      @fnGdiplusStartup := GetProcAddress(G_GdipLib, 'GdiplusStartup');
      @fnGdiplusShutdown := GetProcAddress(G_GdipLib, 'GdiplusShutdown');
      @fnGdipCreateFromHDC := GetProcAddress(G_GdipLib, 'GdipCreateFromHDC');
      @fnGdipDeleteGraphics := GetProcAddress(G_GdipLib, 'GdipDeleteGraphics');
      @fnGdipSetSmoothingMode := GetProcAddress(G_GdipLib, 'GdipSetSmoothingMode');
      @fnGdipSetInterpolationMode := GetProcAddress(G_GdipLib, 'GdipSetInterpolationMode');
      @fnGdipSetTextRenderingHint := GetProcAddress(G_GdipLib, 'GdipSetTextRenderingHint');
      @fnGdipTranslateWorldTransform := GetProcAddress(G_GdipLib, 'GdipTranslateWorldTransform');
      @fnGdipScaleWorldTransform := GetProcAddress(G_GdipLib, 'GdipScaleWorldTransform');
      @fnGdipResetWorldTransform := GetProcAddress(G_GdipLib, 'GdipResetWorldTransform');
      @fnGdipCreateBitmapFromFile := GetProcAddress(G_GdipLib, 'GdipCreateBitmapFromFile');
      @fnGdipCreateBitmapFromStream := GetProcAddress(G_GdipLib, 'GdipCreateBitmapFromStream');
      @fnGdipDisposeImage := GetProcAddress(G_GdipLib, 'GdipDisposeImage');
      @fnGdipDrawImageRectI := GetProcAddress(G_GdipLib, 'GdipDrawImageRectI');
      @fnGdipCreateSolidFill := GetProcAddress(G_GdipLib, 'GdipCreateSolidFill');
      @fnGdipCreateLineBrushFromRect := GetProcAddress(G_GdipLib, 'GdipCreateLineBrushFromRect');
      @fnGdipDeleteBrush := GetProcAddress(G_GdipLib, 'GdipDeleteBrush');
      @fnGdipFillRectangle := GetProcAddress(G_GdipLib, 'GdipFillRectangle');
      @fnGdipCreatePen1 := GetProcAddress(G_GdipLib, 'GdipCreatePen1');
      @fnGdipDeletePen := GetProcAddress(G_GdipLib, 'GdipDeletePen');
      @fnGdipSetPenLineJoin := GetProcAddress(G_GdipLib, 'GdipSetPenLineJoin');
      @fnGdipCreatePath := GetProcAddress(G_GdipLib, 'GdipCreatePath');
      @fnGdipDeletePath := GetProcAddress(G_GdipLib, 'GdipDeletePath');
      @fnGdipAddPathLine := GetProcAddress(G_GdipLib, 'GdipAddPathLine');
      @fnGdipAddPathArc := GetProcAddress(G_GdipLib, 'GdipAddPathArc');
      @fnGdipClosePathFigure := GetProcAddress(G_GdipLib, 'GdipClosePathFigure');
      @fnGdipAddPathString := GetProcAddress(G_GdipLib, 'GdipAddPathString');
      @fnGdipFillPath := GetProcAddress(G_GdipLib, 'GdipFillPath');
      @fnGdipDrawPath := GetProcAddress(G_GdipLib, 'GdipDrawPath');
      @fnGdipCreateFontFamilyFromName := GetProcAddress(G_GdipLib, 'GdipCreateFontFamilyFromName');
      @fnGdipDeleteFontFamily := GetProcAddress(G_GdipLib, 'GdipDeleteFontFamily');
      @fnGdipCloneFontFamily := GetProcAddress(G_GdipLib, 'GdipCloneFontFamily');
      @fnGdipGetFamilyName := GetProcAddress(G_GdipLib, 'GdipGetFamilyName');
      @fnGdipGetFontCollectionFamilyCount := GetProcAddress(G_GdipLib, 'GdipGetFontCollectionFamilyCount');
      @fnGdipGetFontCollectionFamilyList := GetProcAddress(G_GdipLib, 'GdipGetFontCollectionFamilyList');
      @fnGdipNewInstalledFontCollection := GetProcAddress(G_GdipLib, 'GdipNewInstalledFontCollection');
      @fnGdipIsStyleAvailable := GetProcAddress(G_GdipLib, 'GdipIsStyleAvailable');
      @fnGdipCreateFont := GetProcAddress(G_GdipLib, 'GdipCreateFont');
      @fnGdipDeleteFont := GetProcAddress(G_GdipLib, 'GdipDeleteFont');
      @fnGdipCreateStringFormat := GetProcAddress(G_GdipLib, 'GdipCreateStringFormat');
      @fnGdipDeleteStringFormat := GetProcAddress(G_GdipLib, 'GdipDeleteStringFormat');
      @fnGdipSetStringFormatAlign := GetProcAddress(G_GdipLib, 'GdipSetStringFormatAlign');
      @fnGdipSetStringFormatLineAlign := GetProcAddress(G_GdipLib, 'GdipSetStringFormatLineAlign');
      @fnGdipMeasureString := GetProcAddress(G_GdipLib, 'GdipMeasureString');
      @fnGdipDrawString := GetProcAddress(G_GdipLib, 'GdipDrawString');
      @fnGdipNewPrivateFontCollection := GetProcAddress(G_GdipLib, 'GdipNewPrivateFontCollection');
      @fnGdipDeletePrivateFontCollection := GetProcAddress(G_GdipLib, 'GdipDeletePrivateFontCollection');
      @fnGdipPrivateAddFontFile := GetProcAddress(G_GdipLib, 'GdipPrivateAddFontFile');

      if Assigned(fnGdiplusStartup) and Assigned(fnGdipCreateFromHDC) and
         Assigned(fnGdipCreateFontFamilyFromName) then
      begin
        FillChar(Input, SizeOf(Input), 0);
        Input.GdiplusVersion := 1;
        if fnGdiplusStartup(G_GdipToken, Input, nil) = 0 then
        begin
          G_GdipReady := True;
          FontsDir := ExtractFilePath(ParamStr(0)) + 'FONTS\';
          if DirectoryExists(FontsDir) then
            RegistrarFontesPrivadasPasta(FontsDir);
        end;
      end;
    end;
  end;
  Result := G_GdipReady;
end;

procedure RegistrarArquivoFontePrivado(const AArquivo: string);
var
  Nm: string;
begin
  if not FileExists(AArquivo) then Exit;
  if G_LoadedFonts = nil then
    G_LoadedFonts := TStringList.Create;
  if G_GdipReady and (G_PrivFontColl = nil) and Assigned(fnGdipNewPrivateFontCollection) then
    fnGdipNewPrivateFontCollection(G_PrivFontColl);

  if G_LoadedFonts.IndexOf(AArquivo) >= 0 then Exit;
  Nm := ExtractFileName(AArquivo);
  if not SameText(Nm, 'Inter-Variable.ttf') then
    AddFontResourceExA(PAnsiChar(AArquivo), FR_PRIVATE, nil);
  if G_GdipReady and (G_PrivFontColl <> nil) and Assigned(fnGdipPrivateAddFontFile) then
    fnGdipPrivateAddFontFile(G_PrivFontColl, PWideChar(WideString(AArquivo)));
  G_LoadedFonts.Add(AArquivo);
end;

procedure VarrerFontesRecursivo(const APasta: string);
var
  SR: TSearchRec;
  Pasta, Arq: string;
begin
  Pasta := IncludeTrailingPathDelimiter(APasta);
  if not DirectoryExists(Pasta) then Exit;

  if FindFirst(Pasta + '*.*', faAnyFile, SR) = 0 then
  try
    repeat
      if (SR.Name = '.') or (SR.Name = '..') then Continue;
      if (SR.Attr and faDirectory) <> 0 then
        VarrerFontesRecursivo(Pasta + SR.Name)
      else if SameText(ExtractFileExt(SR.Name), '.ttf') or
              SameText(ExtractFileExt(SR.Name), '.otf') then
      begin
        Arq := Pasta + SR.Name;
        RegistrarArquivoFontePrivado(Arq);
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

procedure RegistrarFontesPrivadasPasta(const APastaFontes: string);
var
  AppDir, UName: string;
  SR: TSearchRec;
begin
  VarrerFontesRecursivo(APastaFontes);

  { Tambem aceita arquivos VAG*/RUND* colocados diretamente na raiz ao lado do .exe }
  AppDir := ExtractFilePath(ParamStr(0));
  if DirectoryExists(AppDir) and (FindFirst(AppDir + '*.*', faAnyFile, SR) = 0) then
  try
    repeat
      if (SR.Attr and faDirectory) = 0 then
      begin
        if SameText(ExtractFileExt(SR.Name), '.ttf') or
           SameText(ExtractFileExt(SR.Name), '.otf') then
        begin
          UName := UpperCase(SR.Name);
          if (Pos('VAG', UName) > 0) or (Pos('RUND', UName) > 0) then
            RegistrarArquivoFontePrivado(AppDir + SR.Name);
        end;
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

function MakeARGB(AColor: TColor; AAlpha: Byte = 255): DWORD;
var
  RGBVal: Longint;
begin
  RGBVal := ColorToRGB(AColor);
  Result := (DWORD(AAlpha) shl 24) or
            (DWORD(GetRValue(RGBVal)) shl 16) or
            (DWORD(GetGValue(RGBVal)) shl 8) or
            DWORD(GetBValue(RGBVal));
end;

function HexToTColor(const AHex: string; ADefault: TColor): TColor;
var
  H: string;
  R, G, B: Integer;
begin
  Result := ADefault;
  H := Trim(StringReplace(AHex, '#', '', [rfReplaceAll]));
  if Length(H) <> 6 then Exit;
  try
    R := StrToInt('$' + Copy(H, 1, 2));
    G := StrToInt('$' + Copy(H, 3, 2));
    B := StrToInt('$' + Copy(H, 5, 2));
    Result := RGB(R, G, B);
  except
    Result := ADefault;
  end;
end;

function TransStyleToStr(AStyle: TVMixTransitionStyle): string;
begin
  case AStyle of
    vtsFade: Result := 'Fade';
    vtsWipeH: Result := 'WipeH';
    vtsWipeV: Result := 'WipeV';
    vtsCut: Result := 'Cut';
    vtsSlideH: Result := 'SlideH';
    vtsZoom: Result := 'Zoom';
    vtsStinger: Result := 'Stinger';
    vtsForma: Result := 'Forma';
    vtsFormaCirculo: Result := 'FormaCirculo';
    vtsFormaLosango: Result := 'FormaLosango';
    vtsFormaCruz: Result := 'FormaCruz';
  else
    Result := 'Forma';
  end;
end;

function StrToTransStyle(const AStr: string): TVMixTransitionStyle;
var
  U: string;
begin
  U := UpperCase(Trim(AStr));
  if (U = 'FADE') or (U = 'DISSOLVE') then
    Result := vtsFade
  else if (U = 'CUT') or (U = 'CORTE') then
    Result := vtsCut
  else if (U = 'SLIDE') or (U = 'SLIDEH') then
    Result := vtsSlideH
  else if U = 'WIPEH' then
    Result := vtsWipeH
  else if U = 'WIPEV' then
    Result := vtsWipeV
  else if U = 'STINGER' then
    Result := vtsStinger
  else if U = 'ZOOM' then
    Result := vtsZoom
  else if (U = 'FORMA') or (U = 'FORMACAIXA') or (U = 'SHAPE') or (U = 'BOXOUT') or (U = 'CAIXA') or (U = '') then
    Result := vtsForma
  else if (U = 'FORMACIRCULO') or (U = 'FORMA CIRCULO') or (U = 'CIRCLE') or (U = 'CIRCLEOUT') or (U = 'CIRCULO') then
    Result := vtsFormaCirculo
  else if (U = 'FORMALOSANGO') or (U = 'FORMA LOSANGO') or (U = 'DIAMOND') or (U = 'DIAMONDOUT') or (U = 'LOSANGO') then
    Result := vtsFormaLosango
  else if (U = 'FORMACRUZ') or (U = 'FORMA CRUZ') or (U = 'PLUS') or (U = 'PLUSOUT') or (U = 'CRUZ') then
    Result := vtsFormaCruz
  else
    Result := vtsForma;
end;

function LerConfigApresentacaoHinos: THinoConfigGeral;
var
  IniPath, AppDir: string;
  Ini: TIniFile;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  IniPath := AppDir + 'LetrasConfig.ini';

  Result.UsarApresentadorNativo := True;
  Result.PermitirBotaoPPTExterno := True;
  Result.EstiloAtivo := 0;
  Result.ImagemFundoPadrao := AppDir + 'background_hino.png';
  Result.UsarFundoEmbutidoPPTX := True;
  Result.FontePrincipal := 'VAGRundschriftD';
  Result.FonteFallback := 'Rounded Mplus 1c ExtraBold,Rounded Mplus 1c Bold,Arial Rounded MT Bold,Arial,Inter,Segoe UI';
  Result.TransicaoPadrao := vtsForma;
  Result.TransicaoDuracaoMs := 300;
  Result.AutoSlideFinalEmBranco := True;
  Result.PularParaSegundoSlideAoAbrir := False;
  Result.MonitorHinos := -1;

  if not FileExists(IniPath) then Exit;

  Ini := TIniFile.Create(IniPath);
  try
    Result.UsarApresentadorNativo := Ini.ReadBool('HINOS_APRESENTACAO', 'UsarApresentadorNativo', True);
    Result.PermitirBotaoPPTExterno := Ini.ReadBool('HINOS_APRESENTACAO', 'PermitirBotaoPPTExterno', True);
    Result.EstiloAtivo := Ini.ReadInteger('HINOS_APRESENTACAO', 'EstiloAtivo', 0);
    Result.ImagemFundoPadrao := Ini.ReadString('HINOS_APRESENTACAO', 'ImagemFundoPadrao', 'background_hino.png');
    if (Result.ImagemFundoPadrao <> '') and
       not ((Length(Result.ImagemFundoPadrao) >= 2) and (Result.ImagemFundoPadrao[2] = ':')) then
      Result.ImagemFundoPadrao := AppDir + Result.ImagemFundoPadrao;
    Result.UsarFundoEmbutidoPPTX := Ini.ReadBool('HINOS_APRESENTACAO', 'UsarFundoEmbutidoPPTX', True);
    Result.FontePrincipal := Ini.ReadString('HINOS_APRESENTACAO', 'FontePrincipal', 'VAGRundschriftD');
    Result.FonteFallback := Ini.ReadString('HINOS_APRESENTACAO', 'FonteFallback',
      'Rounded Mplus 1c ExtraBold,Rounded Mplus 1c Bold,Arial Rounded MT Bold,Arial,Inter,Segoe UI');
    Result.TransicaoPadrao := StrToTransStyle(Ini.ReadString('HINOS_APRESENTACAO', 'TransicaoPadrao', 'Forma'));
    Result.TransicaoDuracaoMs := Ini.ReadInteger('HINOS_APRESENTACAO', 'TransicaoDuracaoMs', 300);
    Result.AutoSlideFinalEmBranco := Ini.ReadBool('HINOS_APRESENTACAO', 'AutoSlideFinalEmBranco', True);
    Result.PularParaSegundoSlideAoAbrir := Ini.ReadBool('HINOS_APRESENTACAO', 'PularParaSegundoSlideAoAbrir', False);
    Result.MonitorHinos := Ini.ReadInteger('HINOS_APRESENTACAO', 'MonitorHinos', -1);
  finally
    Ini.Free;
  end;
end;

procedure SalvarConfigApresentacaoHinos(const ACfg: THinoConfigGeral);
var
  IniPath, AppDir, RelBg: string;
  Ini: TIniFile;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  IniPath := AppDir + 'LetrasConfig.ini';
  RelBg := ACfg.ImagemFundoPadrao;
  if SameText(Copy(RelBg, 1, Length(AppDir)), AppDir) then
    RelBg := Copy(RelBg, Length(AppDir) + 1, MaxInt);

  Ini := TIniFile.Create(IniPath);
  try
    Ini.WriteBool('HINOS_APRESENTACAO', 'UsarApresentadorNativo', ACfg.UsarApresentadorNativo);
    Ini.WriteBool('HINOS_APRESENTACAO', 'PermitirBotaoPPTExterno', ACfg.PermitirBotaoPPTExterno);
    Ini.WriteInteger('HINOS_APRESENTACAO', 'EstiloAtivo', ACfg.EstiloAtivo);
    Ini.WriteString('HINOS_APRESENTACAO', 'ImagemFundoPadrao', RelBg);
    Ini.WriteBool('HINOS_APRESENTACAO', 'UsarFundoEmbutidoPPTX', ACfg.UsarFundoEmbutidoPPTX);
    Ini.WriteString('HINOS_APRESENTACAO', 'FontePrincipal', ACfg.FontePrincipal);
    Ini.WriteString('HINOS_APRESENTACAO', 'FonteFallback', ACfg.FonteFallback);
    Ini.WriteString('HINOS_APRESENTACAO', 'TransicaoPadrao', TransStyleToStr(ACfg.TransicaoPadrao));
    Ini.WriteInteger('HINOS_APRESENTACAO', 'TransicaoDuracaoMs', ACfg.TransicaoDuracaoMs);
    Ini.WriteBool('HINOS_APRESENTACAO', 'AutoSlideFinalEmBranco', ACfg.AutoSlideFinalEmBranco);
    Ini.WriteBool('HINOS_APRESENTACAO', 'PularParaSegundoSlideAoAbrir', ACfg.PularParaSegundoSlideAoAbrir);
    Ini.WriteInteger('HINOS_APRESENTACAO', 'MonitorHinos', ACfg.MonitorHinos);
  finally
    Ini.Free;
  end;
end;

{ Utilitarios XML / ZIP }

function DecodificarEntidadesXML(const S: string): string;
begin
  Result := S;
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll]);
  Result := StringReplace(Result, '&#39;', '''', [rfReplaceAll]);
end;

function ConverterUTF8ParaAnsi(const S: string): string;
var
  W: WideString;
begin
  Result := S;
  if Result = '' then Exit;
  W := UTF8Decode(Result);
  if W <> '' then
    Result := AnsiString(W);
end;

function RemoverTagsXML(const S: string): string;
var
  I: Integer;
  InTag: Boolean;
begin
  Result := '';
  InTag := False;
  for I := 1 to Length(S) do
  begin
    if S[I] = '<' then
      InTag := True
    else if S[I] = '>' then
      InTag := False
    else if not InTag then
      Result := Result + S[I];
  end;
end;

function DescompactarDeflateRawHino(const ACompBuf: Pointer;
  ACompSize, AUncompSize: Integer; out ASaida: string): Boolean;
var
  InMem: TMemoryStream;
  DecStream: TDecompressionStream;
  ZHeader: array[0..1] of Byte;
  Lidos: Integer;
begin
  Result := False;
  ASaida := '';
  if (ACompSize <= 0) or (AUncompSize <= 0) then Exit;

  InMem := TMemoryStream.Create;
  try
    ZHeader[0] := $78;
    ZHeader[1] := $9C;
    InMem.WriteBuffer(ZHeader, 2);
    InMem.WriteBuffer(ACompBuf^, ACompSize);
    InMem.Position := 0;

    DecStream := TDecompressionStream.Create(InMem);
    try
      SetLength(ASaida, AUncompSize);
      FillChar(ASaida[1], AUncompSize, 0);
      Lidos := 0;
      try
        Lidos := DecStream.Read(ASaida[1], AUncompSize);
        if Lidos > 0 then
        begin
          SetLength(ASaida, Lidos);
          Result := True;
        end
        else
          ASaida := '';
      except
        if Lidos > 0 then
        begin
          SetLength(ASaida, Lidos);
          Result := True;
        end
        else
        begin
          Lidos := AUncompSize;
          while (Lidos > 0) and (ASaida[Lidos] = #0) do
            Dec(Lidos);
          if Lidos > 0 then
          begin
            SetLength(ASaida, Lidos);
            Result := True;
          end
          else
            ASaida := '';
        end;
      end;
    finally
      DecStream.Free;
    end;
  finally
    InMem.Free;
  end;
end;

function ExtrairAttrInt(const AXml, AAttr: string; ADefault: Integer): Integer;
var
  P, I: Integer;
  Padrao, Digs: string;
begin
  Result := ADefault;
  Padrao := AAttr + '="';
  P := Pos(Padrao, AXml);
  if P <= 0 then Exit;
  I := P + Length(Padrao);
  Digs := '';
  while (I <= Length(AXml)) and (AXml[I] in ['0'..'9', '-']) do
  begin
    Digs := Digs + AXml[I];
    Inc(I);
  end;
  if Digs <> '' then
    Result := StrToIntDef(Digs, ADefault);
end;

function ExtrairSlideNum(const AEntryName: string): Integer;
begin
  Result := ExtrairSlideNumDeNomeZip(AEntryName);
end;

function EhCorAmarelaCoro(const AXmlUpper: string; out ACorHex: string): Boolean;
begin
  Result := uHinoParser.EhCorAmarelaCoro(AXmlUpper, ACorHex);
end;

procedure ExtrairLinhasDeParagrafo(const ABlocoP: string; ALinhasOut: TStrings);
begin
  ExtrairLinhasDeParagrafoPPTX(ABlocoP, ALinhasOut);
end;

function EhSlide1RealCapa(const AXmlUTF8: string): Boolean;
begin
  Result := EhSlide1RealCapaXML(AXmlUTF8);
end;

function LerZipEntryOffset(AStream: TStream; ACompMethod: Word;
  ACompSize, AUncompSize, ALocalOffset: Cardinal; out ASaida: string): Boolean;
var
  Entry: TZipEntryHeaderRec;
begin
  Entry.Name := '';
  Entry.EntryLow := '';
  Entry.SlideNum := 0;
  Entry.CompMethod := ACompMethod;
  Entry.CompSize := ACompSize;
  Entry.UncompSize := AUncompSize;
  Entry.LocalHeaderOffset := ALocalOffset;
  Result := ZipExtrairEntrada(AStream, Entry, ASaida);
end;

{ THinoDeckSlide }

constructor THinoDeckSlide.Create;
begin
  inherited Create;
  Linhas := TStringList.Create;
  Kind := hskEstrofe;
  BlocoNumero := 0;
  FonteSugeridaPt := 0;
  HasCustomBox := False;
  Origem := nil;
end;

destructor THinoDeckSlide.Destroy;
begin
  Linhas.Free;
  inherited Destroy;
end;

function THinoDeckSlide.RotuloCurto: string;
begin
  case Kind of
    hskCapa: Result := Format('Slide %d  |  Capa', [SlideIndex]);
    hskCoro: Result := Format('Slide %d  |  * Coro / Refrao', [SlideIndex]);
    hskBlankFinal: Result := Format('Slide %d  |  Final (Vazio)', [SlideIndex]);
  else
    if BlocoNumero > 0 then
      Result := Format('Slide %d  |  %da Estrofe', [SlideIndex, BlocoNumero])
    else
      Result := Format('Slide %d  |  Estrofe', [SlideIndex]);
  end;
end;

function NormalizarPresetHino(AIdPreset: Integer): Integer;
begin
  if (AIdPreset < HINO_PRESET_MIN) or (AIdPreset > HINO_PRESET_MAX) then
    Result := 0
  else
    Result := AIdPreset;
end;

function ObterQtdPresetsHino: Integer;
begin
  Result := HINO_PRESET_MAX - HINO_PRESET_MIN + 1;
end;

function ObterNomePresetHino(AIdPreset: Integer): string;
begin
  case NormalizarPresetHino(AIdPreset) of
    0: Result := 'Cl'#225'ssico PPT (Rodap'#233' Fiel)';
    1: Result := 'Palco Centralizado (Pauta Suave)';
    2: Result := 'Solene Dourado (Azul-Noite)';
    3: Result := 'Esmeralda e Ouro Real';
    4: Result := 'Minimalista Preto (Alto Contraste)';
  else
    Result := 'Cl'#225'ssico PPT (Rodap'#233' Fiel)';
  end;
end;

function ObterNomeCurtoPresetHino(AIdPreset: Integer): string;
begin
  case NormalizarPresetHino(AIdPreset) of
    0: Result := 'Cl'#225'ssico PPT';
    1: Result := 'Central';
    2: Result := 'Dourado';
    3: Result := 'Esmeralda';
    4: Result := 'Preto';
  else
    Result := 'Cl'#225'ssico PPT';
  end;
end;

function ObterDescricaoPresetHino(AIdPreset: Integer): string;
begin
  case NormalizarPresetHino(AIdPreset) of
    0: Result := 'Pauta musical no rodap'#233', texto VAGRundschriftD 32pt (padr'#227'o PowerPoint fiel)';
    1: Result := 'Fundo cl'#225'ssico suavizado com cart'#227'o centralizado e pauta decorativa';
    2: Result := 'Gradiente azul-noite profundo com cart'#227'o dourado e etiqueta do hino';
    3: Result := 'Gradiente esmeralda real com filete e rodap'#233' em ouro';
    4: Result := 'Fundo preto absoluto e alto contraste em tela cheia';
  else
    Result := 'Pauta musical no rodap'#233', texto 32pt';
  end;
end;

function CaminhoArquivoEstiloHino: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'EstilosHino.ini';
end;

function EstiloSlideHinoGlobal: TEstiloSlideHino;
begin
  if G_EstiloSlideHino = nil then
  begin
    G_EstiloSlideHino := TEstiloSlideHino.Create;
    if FileExists(CaminhoArquivoEstiloHino) then
      G_EstiloSlideHino.CarregarDeArquivo(CaminhoArquivoEstiloHino)
    else
    begin
      G_EstiloSlideHino.CarregarPreset(0, ExtractFilePath(ParamStr(0)));
      G_EstiloSlideHino.CarregarConfigGlobal;
    end;
  end;
  Result := G_EstiloSlideHino;
end;

procedure ResetEstiloSlideHinoGlobalCache;
begin
  FreeAndNil(G_EstiloSlideHino);
end;

{ TCamadaHino }

constructor TCamadaHino.Create;
begin
  inherited Create;
  ID := 'CAMADA';
  Nome := 'Camada';
  Tipo := tchTexto;
  Escopo := eshTodos;
  Visivel := True;
  Bloqueada := False;
  X := 0.06;
  Y := 0.15;
  W := 0.88;
  H := 0.70;
  TextoTemplate := '{TEXTO}';
  FonteNome := 'VAGRundschriftD';
  FonteFallback := 'Rounded Mplus 1c ExtraBold,Rounded Mplus 1c Bold,Arial Rounded MT Bold,Arial,Inter,Segoe UI';
  FonteTamanho := 32;
  AutoAjustarFonte := True;
  CaixaAlta := True;
  Negrito := True;
  Italico := False;
  Sublinhado := False;
  ContornoAtivo := True;
  AlinhamentoH := 1;
  AlinhamentoV := 1;
  CorTexto := clWhite;
  CorCoro := RGB(255, 255, 0); { #FFFF00 }
  SombraAtiva := True;
  CorSombra := clBlack;
  DeslocamentoSombra := 2;
  FundoAtivo := False;
  CorFundo := RGB(15, 23, 42);
  BordaAtiva := False;
  CorBorda := RGB(217, 158, 38);
  EspessuraBorda := 2;
  RaioCantos := 12;
end;

procedure TCamadaHino.AssignFrom(AOrigem: TCamadaHino);
begin
  if AOrigem = nil then Exit;
  ID := AOrigem.ID;
  Nome := AOrigem.Nome;
  Tipo := AOrigem.Tipo;
  Escopo := AOrigem.Escopo;
  Visivel := AOrigem.Visivel;
  Bloqueada := AOrigem.Bloqueada;
  X := AOrigem.X;
  Y := AOrigem.Y;
  W := AOrigem.W;
  H := AOrigem.H;
  TextoTemplate := AOrigem.TextoTemplate;
  FonteNome := AOrigem.FonteNome;
  FonteFallback := AOrigem.FonteFallback;
  FonteTamanho := AOrigem.FonteTamanho;
  AutoAjustarFonte := AOrigem.AutoAjustarFonte;
  CaixaAlta := AOrigem.CaixaAlta;
  Negrito := AOrigem.Negrito;
  Italico := AOrigem.Italico;
  Sublinhado := AOrigem.Sublinhado;
  ContornoAtivo := AOrigem.ContornoAtivo;
  AlinhamentoH := AOrigem.AlinhamentoH;
  AlinhamentoV := AOrigem.AlinhamentoV;
  CorTexto := AOrigem.CorTexto;
  CorCoro := AOrigem.CorCoro;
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

function TCamadaHino.ObterRectPixels(AW, AH: Integer): TRect;
begin
  Result.Left := Round(X * AW);
  Result.Top := Round(Y * AH);
  Result.Right := Round((X + W) * AW);
  Result.Bottom := Round((Y + H) * AH);
end;

{ TEstiloSlideHino }

constructor TEstiloSlideHino.Create;
begin
  inherited Create;
  FCamadas := TList.Create;
  CarregarPreset(0, ExtractFilePath(ParamStr(0)));
  CarregarConfigGlobal;
end;

destructor TEstiloSlideHino.Destroy;
begin
  LimparCamadas;
  FCamadas.Free;
  inherited Destroy;
end;

procedure TEstiloSlideHino.LimparCamadas;
var
  I: Integer;
begin
  for I := 0 to FCamadas.Count - 1 do
    TCamadaHino(FCamadas[I]).Free;
  FCamadas.Clear;
end;

function TEstiloSlideHino.AdicionarCamada(const AID, ANome: string;
  ATipo: TTipoCamadaHino; AEscopo: TEscopoSlideHino;
  AX, AY, AW, AH: Double): TCamadaHino;
begin
  Result := TCamadaHino.Create;
  Result.ID := AID;
  Result.Nome := ANome;
  Result.Tipo := ATipo;
  Result.Escopo := AEscopo;
  Result.X := AX;
  Result.Y := AY;
  Result.W := AW;
  Result.H := AH;
  Result.FonteNome := FontePrincipal;
  Result.FonteFallback := FonteFallback;
  FCamadas.Add(Result);
end;

function TEstiloSlideHino.EncontrarCamada(const AID: string): TCamadaHino;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FCamadas.Count - 1 do
    if SameText(TCamadaHino(FCamadas[I]).ID, AID) then
    begin
      Result := TCamadaHino(FCamadas[I]);
      Exit;
    end;
end;

procedure TEstiloSlideHino.AssignFrom(AOrigem: TEstiloSlideHino);
var
  I: Integer;
  C: TCamadaHino;
begin
  if (AOrigem = nil) or (AOrigem = Self) then Exit;
  IdPreset := AOrigem.IdPreset;
  NomePreset := AOrigem.NomePreset;
  TipoFundo := AOrigem.TipoFundo;
  UsarImagemFundo := AOrigem.UsarImagemFundo;
  UsarFundoEmbutidoPPTX := AOrigem.UsarFundoEmbutidoPPTX;
  CaminhoImagemFundo := AOrigem.CaminhoImagemFundo;
  EscurecerFundoPct := AOrigem.EscurecerFundoPct;
  CorFundoTop := AOrigem.CorFundoTop;
  CorFundoBottom := AOrigem.CorFundoBottom;
  FontePrincipal := AOrigem.FontePrincipal;
  FonteFallback := AOrigem.FonteFallback;
  FonteCapaPt := AOrigem.FonteCapaPt;
  FonteAutorPt := AOrigem.FonteAutorPt;
  FonteLetraPt := AOrigem.FonteLetraPt;
  RespectFontePPTX := AOrigem.RespectFontePPTX;
  CorEstrofe := AOrigem.CorEstrofe;
  CorCoro := AOrigem.CorCoro;
  SombraAtiva := AOrigem.SombraAtiva;
  ContornoAtivo := AOrigem.ContornoAtivo;
  CaixaAlta := AOrigem.CaixaAlta;
  LinhaDouradaCapa := AOrigem.LinhaDouradaCapa;
  CapaHAlign := AOrigem.CapaHAlign;
  LetraHAlign := AOrigem.LetraHAlign;
  LetraVAlign := AOrigem.LetraVAlign;
  CapaX := AOrigem.CapaX;
  CapaY := AOrigem.CapaY;
  CapaW := AOrigem.CapaW;
  CapaH := AOrigem.CapaH;
  LetraX := AOrigem.LetraX;
  LetraY := AOrigem.LetraY;
  LetraW := AOrigem.LetraW;
  LetraH := AOrigem.LetraH;
  TransicaoEstilo := AOrigem.TransicaoEstilo;
  TransicaoDuracaoMs := AOrigem.TransicaoDuracaoMs;
  AutoSlideFinalEmBranco := AOrigem.AutoSlideFinalEmBranco;

  LimparCamadas;
  for I := 0 to AOrigem.Camadas.Count - 1 do
  begin
    C := TCamadaHino.Create;
    C.AssignFrom(TCamadaHino(AOrigem.Camadas[I]));
    FCamadas.Add(C);
  end;
  SincronizarCamposLegado;
end;

procedure TEstiloSlideHino.SincronizarCamposLegado;
var
  LTit, LAut, LCorpo: TCamadaHino;
begin
  UsarImagemFundo := (TipoFundo = 2);
  LTit := EncontrarCamada('CAPA_TITULO');
  LAut := EncontrarCamada('CAPA_AUTOR');
  LCorpo := EncontrarCamada('CORPO_LETRA');

  if LTit <> nil then
  begin
    FonteCapaPt := LTit.FonteTamanho;
    CapaHAlign := LTit.AlinhamentoH;
    CapaX := LTit.X;
    CapaY := LTit.Y;
    CapaW := LTit.W;
    if LAut <> nil then
      CapaH := Max(LTit.H, (LAut.Y + LAut.H) - LTit.Y)
    else
      CapaH := LTit.H;
  end;
  if LAut <> nil then
    FonteAutorPt := LAut.FonteTamanho;

  if LCorpo <> nil then
  begin
    FontePrincipal := LCorpo.FonteNome;
    FonteLetraPt := LCorpo.FonteTamanho;
    CorEstrofe := LCorpo.CorTexto;
    CorCoro := LCorpo.CorCoro;
    SombraAtiva := LCorpo.SombraAtiva;
    ContornoAtivo := LCorpo.ContornoAtivo;
    CaixaAlta := LCorpo.CaixaAlta;
    LetraHAlign := LCorpo.AlinhamentoH;
    LetraVAlign := LCorpo.AlinhamentoV;
    LetraX := LCorpo.X;
    LetraY := LCorpo.Y;
    LetraW := LCorpo.W;
    LetraH := LCorpo.H;
  end;
end;

procedure TEstiloSlideHino.CarregarPreset(AIdPreset: Integer; const ARootPath: string);
var
  Pid: Integer;
  Root: string;
  L: TCamadaHino;
begin
  Pid := NormalizarPresetHino(AIdPreset);
  if Trim(ARootPath) <> '' then
    Root := IncludeTrailingPathDelimiter(ARootPath)
  else
    Root := ExtractFilePath(ParamStr(0));

  IdPreset := Pid;
  NomePreset := ObterNomePresetHino(Pid);
  TipoFundo := 2;
  UsarImagemFundo := True;
  UsarFundoEmbutidoPPTX := True;
  CaminhoImagemFundo := Root + 'background_hino.png';
  EscurecerFundoPct := 0;
  CorFundoTop := clBlack;
  CorFundoBottom := RGB(12, 34, 92);
  FontePrincipal := 'VAGRundschriftD';
  FonteFallback := 'Rounded Mplus 1c ExtraBold,Rounded Mplus 1c Bold,Arial Rounded MT Bold,Arial,Inter,Segoe UI';
  CorEstrofe := clWhite;
  CorCoro := RGB(255, 255, 0);
  SombraAtiva := True;
  ContornoAtivo := True;
  CaixaAlta := True;
  RespectFontePPTX := (Pid = 0);
  LinhaDouradaCapa := False;
  CapaHAlign := 0;
  LetraHAlign := 1;
  LetraVAlign := 1;
  TransicaoEstilo := vtsForma;
  TransicaoDuracaoMs := 300;
  AutoSlideFinalEmBranco := True;

  LimparCamadas;
  case Pid of
    1:
      begin
        { Preset 1: Palco Centralizado sobre fundo classico suavizado }
        TipoFundo := 2;
        UsarImagemFundo := True;
        UsarFundoEmbutidoPPTX := True;
        EscurecerFundoPct := 35;

        L := AdicionarCamada('CORPO_MOLDURA', '1. Cart'#227'o Transl'#250'cido', tchCaixaMoldura, eshLetras, 0.050, 0.080, 0.900, 0.620);
        L.FundoAtivo := True;
        L.CorFundo := RGB(8, 18, 42);
        L.BordaAtiva := True;
        L.CorBorda := RGB(56, 189, 248);
        L.EspessuraBorda := 2;
        L.RaioCantos := 18;

        L := AdicionarCamada('CAPA_TITULO', '2. T'#237'tulo da Capa', tchTexto, eshCapa, 0.070, 0.160, 0.860, 0.240);
        L.TextoTemplate := '{TITULO}';
        L.FonteTamanho := 44;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 2;

        L := AdicionarCamada('CAPA_LINHA', '3. Linha Decorativa da Capa', tchLinhaHorizontal, eshCapa, 0.360, 0.425, 0.280, 0.008);
        L.CorTexto := RGB(56, 189, 248);
        L.CorFundo := RGB(56, 189, 248);
        L.FundoAtivo := True;
        L.ContornoAtivo := False;

        L := AdicionarCamada('CAPA_AUTOR', '4. Autor / Subt'#237'tulo da Capa', tchTexto, eshCapa, 0.070, 0.455, 0.860, 0.160);
        L.TextoTemplate := '{AUTOR}';
        L.FonteTamanho := 22;
        L.CaixaAlta := False;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 0;
        L.CorTexto := RGB(226, 232, 240);

        L := AdicionarCamada('CORPO_LETRA', '5. Corpo da Letra / Estrofe e Coro', tchTexto, eshLetras, 0.075, 0.105, 0.850, 0.570);
        L.TextoTemplate := '{TEXTO}';
        L.FonteTamanho := 52;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
      end;
    2:
      begin
        { Preset 2: Solene Dourado & Azul-Noite }
        TipoFundo := 0;
        UsarImagemFundo := False;
        UsarFundoEmbutidoPPTX := False;
        CorFundoTop := RGB(14, 28, 66);
        CorFundoBottom := RGB(5, 9, 22);
        LinhaDouradaCapa := True;

        L := AdicionarCamada('CORPO_MOLDURA', '1. Cart'#227'o Central Dourado', tchCaixaMoldura, eshLetras, 0.060, 0.145, 0.880, 0.710);
        L.FundoAtivo := True;
        L.CorFundo := RGB(10, 18, 40);
        L.BordaAtiva := True;
        L.CorBorda := RGB(217, 158, 38);
        L.EspessuraBorda := 2;
        L.RaioCantos := 16;

        L := AdicionarCamada('HEADER_BADGE', '2. Cabe'#231'alho do Hino', tchTexto, eshLetras, 0.160, 0.055, 0.680, 0.065);
        L.TextoTemplate := '{NUMERO} - {TITULO}';
        L.FonteTamanho := 20;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
        L.CorTexto := RGB(250, 204, 21);
        L.CorCoro := RGB(250, 204, 21);
        L.ContornoAtivo := False;

        L := AdicionarCamada('CAPA_TITULO', '3. T'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.220, 0.850, 0.240);
        L.TextoTemplate := '{TITULO}';
        L.FonteTamanho := 46;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 2;

        L := AdicionarCamada('CAPA_LINHA', '4. Linha Dourada da Capa', tchLinhaHorizontal, eshCapa, 0.340, 0.490, 0.320, 0.008);
        L.CorTexto := RGB(250, 204, 21);
        L.CorFundo := RGB(250, 204, 21);
        L.FundoAtivo := True;
        L.ContornoAtivo := False;

        L := AdicionarCamada('CAPA_AUTOR', '5. Autor / Subt'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.525, 0.850, 0.160);
        L.TextoTemplate := '{AUTOR}';
        L.FonteTamanho := 22;
        L.CaixaAlta := False;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 0;
        L.CorTexto := RGB(254, 240, 138);

        L := AdicionarCamada('CORPO_LETRA', '6. Corpo da Letra / Estrofe e Coro', tchTexto, eshLetras, 0.085, 0.175, 0.830, 0.650);
        L.TextoTemplate := '{TEXTO}';
        L.FonteTamanho := 54;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
      end;
    3:
      begin
        { Preset 3: Esmeralda & Ouro Real }
        TipoFundo := 0;
        UsarImagemFundo := False;
        UsarFundoEmbutidoPPTX := False;
        CorFundoTop := RGB(6, 44, 38);
        CorFundoBottom := RGB(4, 18, 22);
        LinhaDouradaCapa := True;

        L := AdicionarCamada('CAPA_LINHA', '1. Filete Esmeralda Dourado', tchLinhaHorizontal, eshTodos, 0.080, 0.880, 0.840, 0.006);
        L.CorTexto := RGB(250, 204, 21);
        L.CorFundo := RGB(250, 204, 21);
        L.FundoAtivo := True;
        L.ContornoAtivo := False;

        L := AdicionarCamada('HEADER_BADGE', '2. Rodap'#233' / Hin'#225'rio', tchTexto, eshLetras, 0.080, 0.900, 0.840, 0.065);
        L.TextoTemplate := '{HINARIO}  |  {TITULO}';
        L.FonteTamanho := 17;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
        L.CorTexto := RGB(167, 243, 208);
        L.CorCoro := RGB(253, 224, 71);
        L.ContornoAtivo := False;

        L := AdicionarCamada('CAPA_TITULO', '3. T'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.220, 0.850, 0.260);
        L.TextoTemplate := '{TITULO}';
        L.FonteTamanho := 48;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 2;

        L := AdicionarCamada('CAPA_AUTOR', '4. Autor / Subt'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.510, 0.850, 0.160);
        L.TextoTemplate := '{AUTOR}';
        L.FonteTamanho := 22;
        L.CaixaAlta := False;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 0;
        L.CorTexto := RGB(253, 224, 71);

        L := AdicionarCamada('CORPO_LETRA', '5. Corpo da Letra / Estrofe e Coro', tchTexto, eshLetras, 0.065, 0.090, 0.870, 0.760);
        L.TextoTemplate := '{TEXTO}';
        L.FonteTamanho := 56;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
      end;
    4:
      begin
        { Preset 4: Minimalista Preto absoluto de alto contraste }
        TipoFundo := 1;
        UsarImagemFundo := False;
        UsarFundoEmbutidoPPTX := False;
        CorFundoTop := clBlack;
        CorFundoBottom := clBlack;

        L := AdicionarCamada('CAPA_TITULO', '1. T'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.240, 0.850, 0.250);
        L.TextoTemplate := '{TITULO}';
        L.FonteTamanho := 48;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 2;
        L.ContornoAtivo := False;

        L := AdicionarCamada('CAPA_AUTOR', '2. Autor / Subt'#237'tulo da Capa', tchTexto, eshCapa, 0.075, 0.520, 0.850, 0.150);
        L.TextoTemplate := '{AUTOR}';
        L.FonteTamanho := 23;
        L.CaixaAlta := False;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 0;
        L.CorTexto := RGB(203, 213, 225);
        L.ContornoAtivo := False;

        L := AdicionarCamada('CORPO_LETRA', '3. Corpo da Letra / Estrofe e Coro', tchTexto, eshLetras, 0.060, 0.090, 0.880, 0.820);
        L.TextoTemplate := '{TEXTO}';
        L.FonteTamanho := 58;
        L.AlinhamentoH := 1;
        L.AlinhamentoV := 1;
        L.ContornoAtivo := False;
      end;
  else
    begin
      { Preset 0: Classico PowerPoint Fiel (padrao exato de gerar_hino.ps1) }
      L := AdicionarCamada('CAPA_TITULO', '1. T'#237'tulo da Capa', tchTexto, eshCapa, 0.0818, 0.7850, 0.9000, 0.0986);
      L.TextoTemplate := '{TITULO}';
      L.FonteTamanho := 24;
      L.AlinhamentoH := 0;
      L.AlinhamentoV := 2;

      L := AdicionarCamada('CAPA_AUTOR', '2. Autor / Subt'#237'tulo da Capa', tchTexto, eshCapa, 0.0818, 0.8836, 0.9000, 0.0714);
      L.TextoTemplate := '{AUTOR}';
      L.FonteTamanho := 16;
      L.CaixaAlta := False;
      L.AlinhamentoH := 0;
      L.AlinhamentoV := 0;

      L := AdicionarCamada('CORPO_LETRA', '3. Corpo da Letra / Estrofe e Coro', tchTexto, eshLetras, 0.0250, 0.7820, 0.9500, 0.2140);
      L.TextoTemplate := '{TEXTO}';
      L.FonteTamanho := 32;
      L.AlinhamentoH := 1;
      L.AlinhamentoV := 1;
    end;
  end;

  SincronizarCamposLegado;
end;

procedure TEstiloSlideHino.CarregarDeArquivo(const ACaminhoIni: string);
var
  Ini: TIniFile;
  Qtd, I: Integer;
  Sec, AppDir, Img: string;
  L: TCamadaHino;
begin
  if not FileExists(ACaminhoIni) then Exit;
  AppDir := ExtractFilePath(ParamStr(0));
  Ini := TIniFile.Create(ACaminhoIni);
  try
    IdPreset := NormalizarPresetHino(Ini.ReadInteger('SLIDE_FUNDO', 'IdPreset', 0));
    NomePreset := Ini.ReadString('SLIDE_FUNDO', 'NomePreset', ObterNomePresetHino(IdPreset));
    TipoFundo := Ini.ReadInteger('SLIDE_FUNDO', 'TipoFundo', 2);
    UsarImagemFundo := (TipoFundo = 2);
    UsarFundoEmbutidoPPTX := Ini.ReadBool('SLIDE_FUNDO', 'UsarFundoEmbutidoPPTX', True);
    Img := Ini.ReadString('SLIDE_FUNDO', 'CaminhoImagemFundo', 'background_hino.png');
    if (Img <> '') and not ((Length(Img) >= 2) and (Img[2] = ':')) and (Img[1] <> '\') then
      Img := AppDir + Img;
    CaminhoImagemFundo := Img;
    EscurecerFundoPct := Ini.ReadInteger('SLIDE_FUNDO', 'EscurecerFundoPct', 0);
    CorFundoTop := Ini.ReadInteger('SLIDE_FUNDO', 'CorFundoTop', clBlack);
    CorFundoBottom := Ini.ReadInteger('SLIDE_FUNDO', 'CorFundoBottom', RGB(12, 34, 92));
    RespectFontePPTX := Ini.ReadBool('SLIDE_FUNDO', 'RespectFontePPTX', IdPreset = 0);

    Qtd := Ini.ReadInteger('SLIDE_FUNDO', 'QtdCamadas', 0);
    if Qtd <= 0 then
    begin
      CarregarPreset(IdPreset, AppDir);
      Exit;
    end;

    LimparCamadas;
    for I := 0 to Qtd - 1 do
    begin
      Sec := 'CAMADA_' + IntToStr(I);
      L := TCamadaHino.Create;
      L.ID := Ini.ReadString(Sec, 'ID', 'CAMADA_' + IntToStr(I));
      L.Nome := Ini.ReadString(Sec, 'Nome', 'Camada ' + IntToStr(I + 1));
      L.Tipo := TTipoCamadaHino(Ini.ReadInteger(Sec, 'Tipo', 0));
      L.Escopo := TEscopoSlideHino(Ini.ReadInteger(Sec, 'Escopo', 0));
      L.Visivel := Ini.ReadBool(Sec, 'Visivel', True);
      L.Bloqueada := Ini.ReadBool(Sec, 'Bloqueada', False);
      L.X := Ini.ReadInteger(Sec, 'X_Mille', 100) / 1000.0;
      L.Y := Ini.ReadInteger(Sec, 'Y_Mille', 100) / 1000.0;
      L.W := Ini.ReadInteger(Sec, 'W_Mille', 800) / 1000.0;
      L.H := Ini.ReadInteger(Sec, 'H_Mille', 150) / 1000.0;
      L.TextoTemplate := Ini.ReadString(Sec, 'TextoTemplate', '{TEXTO}');
      L.FonteNome := Ini.ReadString(Sec, 'FonteNome', 'VAGRundschriftD');
      L.FonteFallback := Ini.ReadString(Sec, 'FonteFallback', FonteFallback);
      L.FonteTamanho := Ini.ReadInteger(Sec, 'FonteTamanho', 32);
      L.AutoAjustarFonte := Ini.ReadBool(Sec, 'AutoAjustarFonte', True);
      L.CaixaAlta := Ini.ReadBool(Sec, 'CaixaAlta', True);
      L.Negrito := Ini.ReadBool(Sec, 'Negrito', True);
      L.Italico := Ini.ReadBool(Sec, 'Italico', False);
      L.Sublinhado := Ini.ReadBool(Sec, 'Sublinhado', False);
      L.ContornoAtivo := Ini.ReadBool(Sec, 'ContornoAtivo', True);
      L.AlinhamentoH := Ini.ReadInteger(Sec, 'AlinhamentoH', 1);
      L.AlinhamentoV := Ini.ReadInteger(Sec, 'AlinhamentoV', 1);
      L.CorTexto := Ini.ReadInteger(Sec, 'CorTexto', clWhite);
      L.CorCoro := Ini.ReadInteger(Sec, 'CorCoro', RGB(255, 255, 0));
      L.SombraAtiva := Ini.ReadBool(Sec, 'SombraAtiva', True);
      L.CorSombra := Ini.ReadInteger(Sec, 'CorSombra', clBlack);
      L.DeslocamentoSombra := Ini.ReadInteger(Sec, 'DeslocamentoSombra', 2);
      L.FundoAtivo := Ini.ReadBool(Sec, 'FundoAtivo', False);
      L.CorFundo := Ini.ReadInteger(Sec, 'CorFundo', RGB(15, 23, 42));
      L.BordaAtiva := Ini.ReadBool(Sec, 'BordaAtiva', False);
      L.CorBorda := Ini.ReadInteger(Sec, 'CorBorda', RGB(217, 158, 38));
      L.EspessuraBorda := Ini.ReadInteger(Sec, 'EspessuraBorda', 2);
      L.RaioCantos := Ini.ReadInteger(Sec, 'RaioCantos', 12);
      FCamadas.Add(L);
    end;
    SincronizarCamposLegado;
  finally
    Ini.Free;
  end;
end;

procedure TEstiloSlideHino.SalvarEmArquivo(const ACaminhoIni: string);
var
  Ini: TIniFile;
  I: Integer;
  Sec, AppDir, RelImg: string;
  L: TCamadaHino;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  RelImg := CaminhoImagemFundo;
  if SameText(Copy(RelImg, 1, Length(AppDir)), AppDir) then
    RelImg := Copy(RelImg, Length(AppDir) + 1, MaxInt);

  Ini := TIniFile.Create(ACaminhoIni);
  try
    Ini.WriteInteger('SLIDE_FUNDO', 'IdPreset', IdPreset);
    Ini.WriteString('SLIDE_FUNDO', 'NomePreset', NomePreset);
    Ini.WriteInteger('SLIDE_FUNDO', 'TipoFundo', TipoFundo);
    Ini.WriteBool('SLIDE_FUNDO', 'UsarFundoEmbutidoPPTX', UsarFundoEmbutidoPPTX);
    Ini.WriteString('SLIDE_FUNDO', 'CaminhoImagemFundo', RelImg);
    Ini.WriteInteger('SLIDE_FUNDO', 'EscurecerFundoPct', EscurecerFundoPct);
    Ini.WriteInteger('SLIDE_FUNDO', 'CorFundoTop', CorFundoTop);
    Ini.WriteInteger('SLIDE_FUNDO', 'CorFundoBottom', CorFundoBottom);
    Ini.WriteBool('SLIDE_FUNDO', 'RespectFontePPTX', RespectFontePPTX);
    Ini.WriteInteger('SLIDE_FUNDO', 'QtdCamadas', FCamadas.Count);

    for I := 0 to FCamadas.Count - 1 do
    begin
      Sec := 'CAMADA_' + IntToStr(I);
      L := TCamadaHino(FCamadas[I]);
      Ini.WriteString(Sec, 'ID', L.ID);
      Ini.WriteString(Sec, 'Nome', L.Nome);
      Ini.WriteInteger(Sec, 'Tipo', Ord(L.Tipo));
      Ini.WriteInteger(Sec, 'Escopo', Ord(L.Escopo));
      Ini.WriteBool(Sec, 'Visivel', L.Visivel);
      Ini.WriteBool(Sec, 'Bloqueada', L.Bloqueada);
      Ini.WriteInteger(Sec, 'X_Mille', Round(L.X * 1000));
      Ini.WriteInteger(Sec, 'Y_Mille', Round(L.Y * 1000));
      Ini.WriteInteger(Sec, 'W_Mille', Round(L.W * 1000));
      Ini.WriteInteger(Sec, 'H_Mille', Round(L.H * 1000));
      Ini.WriteString(Sec, 'TextoTemplate', L.TextoTemplate);
      Ini.WriteString(Sec, 'FonteNome', L.FonteNome);
      Ini.WriteString(Sec, 'FonteFallback', L.FonteFallback);
      Ini.WriteInteger(Sec, 'FonteTamanho', L.FonteTamanho);
      Ini.WriteBool(Sec, 'AutoAjustarFonte', L.AutoAjustarFonte);
      Ini.WriteBool(Sec, 'CaixaAlta', L.CaixaAlta);
      Ini.WriteBool(Sec, 'Negrito', L.Negrito);
      Ini.WriteBool(Sec, 'Italico', L.Italico);
      Ini.WriteBool(Sec, 'Sublinhado', L.Sublinhado);
      Ini.WriteBool(Sec, 'ContornoAtivo', L.ContornoAtivo);
      Ini.WriteInteger(Sec, 'AlinhamentoH', L.AlinhamentoH);
      Ini.WriteInteger(Sec, 'AlinhamentoV', L.AlinhamentoV);
      Ini.WriteInteger(Sec, 'CorTexto', L.CorTexto);
      Ini.WriteInteger(Sec, 'CorCoro', L.CorCoro);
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

    for I := FCamadas.Count to 20 do
      Ini.EraseSection('CAMADA_' + IntToStr(I));
  finally
    Ini.Free;
  end;
end;

function TEstiloSlideHino.ResolverTextoCamada(ACamada: TCamadaHino;
  const APres: THinoPresentation; ASlide: THinoDeckSlide): string;
var
  TitStr, AutStr, NumStr, HinStr, CorpoStr: string;
begin
  Result := '';
  if ACamada = nil then Exit;

  TitStr := '';
  AutStr := '';
  NumStr := '';
  HinStr := '';
  CorpoStr := '';

  if APres <> nil then
  begin
    TitStr := Trim(APres.Titulo);
    AutStr := Trim(APres.Autor);
    NumStr := Trim(APres.Numero);
    HinStr := Trim(APres.Hinario);
  end;
  if ASlide <> nil then
  begin
    if (ASlide.Kind = hskCapa) and (Trim(ASlide.TituloCapa) <> '') then
      TitStr := Trim(ASlide.TituloCapa);
    if (ASlide.Kind = hskCapa) and (Trim(ASlide.AutorCapa) <> '') then
      AutStr := Trim(ASlide.AutorCapa)
    else if (AutStr <> '') and (ASlide.Kind = hskCapa) then
      AutStr := '(Autor: ' + AutStr + ')';
    CorpoStr := Trim(ASlide.Linhas.Text);
  end;
  if HinStr = '' then
    HinStr := 'HINOS';

  Result := ACamada.TextoTemplate;
  Result := StringReplace(Result, '{TITULO}', TitStr, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{AUTOR}', AutStr, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{NUMERO}', NumStr, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{HINARIO}', HinStr, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '{TEXTO}', CorpoStr, [rfReplaceAll, rfIgnoreCase]);
  Result := Trim(Result);

  if ACamada.CaixaAlta and (Result <> '') then
    Result := AnsiUpperCase(Result);
end;

procedure TEstiloSlideHino.CarregarConfigGlobal;
var
  Cfg: THinoConfigGeral;
  L: TCamadaHino;
begin
  Cfg := LerConfigApresentacaoHinos;
  UsarFundoEmbutidoPPTX := Cfg.UsarFundoEmbutidoPPTX;
  if (TipoFundo = 2) and (Cfg.ImagemFundoPadrao <> '') and
     ((CaminhoImagemFundo = '') or not FileExists(CaminhoImagemFundo)) then
    CaminhoImagemFundo := Cfg.ImagemFundoPadrao;
  if Trim(Cfg.FontePrincipal) <> '' then
    FontePrincipal := Cfg.FontePrincipal;
  if Trim(Cfg.FonteFallback) <> '' then
    FonteFallback := Cfg.FonteFallback;
  if (IdPreset = 0) and (Camadas.Count > 0) then
  begin
    L := EncontrarCamada('CORPO_LETRA');
    if (L <> nil) and (Trim(FontePrincipal) <> '') then
      L.FonteNome := FontePrincipal;
  end;
  TransicaoEstilo := Cfg.TransicaoPadrao;
  TransicaoDuracaoMs := Cfg.TransicaoDuracaoMs;
  AutoSlideFinalEmBranco := Cfg.AutoSlideFinalEmBranco;
  SincronizarCamposLegado;
end;

{ THinoPresentation }

constructor THinoPresentation.Create;
begin
  inherited Create;
  FSlides := TList.Create;
  FFilhos := TList.Create;
  FEhMedley := False;
  FSrcSlideWidthEmu := 9144000;
  FSrcSlideHeightEmu := 5143500;
  FFundoPPTXStream := nil;
  FFundoPPTXSig := '';
end;

destructor THinoPresentation.Destroy;
begin
  LimparSlides;
  FSlides.Free;
  LimparFilhos;
  FFilhos.Free;
  FreeAndNil(FFundoPPTXStream);
  inherited Destroy;
end;

procedure THinoPresentation.LimparFilhos;
var
  I: Integer;
begin
  if FFilhos = nil then Exit;
  for I := 0 to FFilhos.Count - 1 do
    THinoPresentation(FFilhos[I]).Free;
  FFilhos.Clear;
end;

function THinoPresentation.CarregarMedley(const AItens: THinoItensMedley): Boolean;
var
  I, J: Integer;
  Filho: THinoPresentation;
  S: THinoDeckSlide;
  Cfg: THinoConfigGeral;
begin
  LimparSlides;
  LimparFilhos;
  FreeAndNil(FFundoPPTXStream);
  FFundoPPTXSig := '';
  FEhMedley := True;
  FIdHino := 0;
  FNumero := '';
  FTitulo := Format('Medley (%d hinos)', [Length(AItens)]);
  FAutor := '';
  FHinario := '';
  FCaminhoPPTX := '';
  FCaminhoPPTXResolvido := '';
  FCarregadoDePPTX := False;
  FSrcSlideWidthEmu := 9144000;
  FSrcSlideHeightEmu := 5143500;
  FTransicaoPPTXDetectada := False;
  FTransicaoPPTXEstilo := vtsForma;
  FTransicaoPPTXDuracaoMs := 300;
  Cfg := LerConfigApresentacaoHinos;

  for I := 0 to Length(AItens) - 1 do
  begin
    Filho := THinoPresentation.Create;
    Filho.Carregar(AItens[I].IdHino, AItens[I].CaminhoPPTX, AItens[I].Numero,
      AItens[I].Titulo, AItens[I].Autor, AItens[I].Hinario, AItens[I].LetraFallback);
    if Filho.SlideCount = 0 then
    begin
      Filho.Free;
      Continue;
    end;
    FFilhos.Add(Filho);

    { Os slides passam a pertencer ao medley: do 1o hino entra tudo (capa
      inclusive); dos demais, so as letras. Os slides finais em branco
      de cada hino saem; o medley ganha um unico no fim. }
    for J := 0 to Filho.FSlides.Count - 1 do
    begin
      S := THinoDeckSlide(Filho.FSlides[J]);
      if (S.Kind = hskBlankFinal) or ((S.Kind = hskCapa) and (FFilhos.Count > 1)) then
        S.Free
      else
      begin
        S.Origem := Filho;
        FSlides.Add(S);
      end;
    end;
    Filho.FSlides.Clear;
  end;

  if (FSlides.Count > 0) and Cfg.AutoSlideFinalEmBranco then
  begin
    GarantirSlideFinalEmBranco;
    S := THinoDeckSlide(FSlides[FSlides.Count - 1]);
    if (S.Kind = hskBlankFinal) and (S.Origem = nil) then
      S.Origem := THinoPresentation(FFilhos[FFilhos.Count - 1]);
  end;

  Result := FSlides.Count > 0;
end;

function THinoPresentation.QtdHinos: Integer;
begin
  if FEhMedley then
    Result := FFilhos.Count
  else
    Result := 1;
end;

function THinoPresentation.HinoDoMedley(AIdxHino: Integer): THinoPresentation;
begin
  Result := nil;
  if FEhMedley then
  begin
    if (AIdxHino >= 0) and (AIdxHino < FFilhos.Count) then
      Result := THinoPresentation(FFilhos[AIdxHino]);
  end
  else if AIdxHino = 0 then
    Result := Self;
end;

function THinoPresentation.PresDoSlide(AIndex0: Integer): THinoPresentation;
var
  S: THinoDeckSlide;
begin
  Result := Self;
  S := ObterSlide(AIndex0);
  if (S <> nil) and (S.Origem <> nil) then
    Result := S.Origem;
end;

function THinoPresentation.IndiceHinoDoSlide(AIndex0: Integer): Integer;
begin
  if FEhMedley then
    Result := FFilhos.IndexOf(PresDoSlide(AIndex0))
  else
    Result := 0;
end;

function THinoPresentation.InicioDoHino(AIdxHino: Integer): Integer;
var
  I: Integer;
  Alvo: THinoPresentation;
begin
  Result := -1;
  Alvo := HinoDoMedley(AIdxHino);
  if Alvo = nil then Exit;
  if not FEhMedley then
  begin
    if FSlides.Count > 0 then
      Result := 0;
    Exit;
  end;
  for I := 0 to FSlides.Count - 1 do
    if PresDoSlide(I) = Alvo then
    begin
      Result := I;
      Exit;
    end;
end;

function THinoPresentation.EncontrarInicioEstrofeNoHino(ANumEstrofe,
  AIndiceRef0: Integer): Integer;
var
  I: Integer;
  S: THinoDeckSlide;
  Alvo: THinoPresentation;
begin
  if not FEhMedley then
  begin
    Result := EncontrarInicioEstrofe(ANumEstrofe);
    Exit;
  end;
  Result := -1;
  Alvo := PresDoSlide(AIndiceRef0);
  for I := 0 to FSlides.Count - 1 do
  begin
    S := THinoDeckSlide(FSlides[I]);
    if (PresDoSlide(I) = Alvo) and (S.Kind = hskEstrofe) and
       (S.BlocoNumero = ANumEstrofe) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure THinoPresentation.LimparSlides;
var
  I: Integer;
begin
  for I := 0 to FSlides.Count - 1 do
    THinoDeckSlide(FSlides[I]).Free;
  FSlides.Clear;
end;

function THinoPresentation.SlideCount: Integer;
begin
  Result := FSlides.Count;
end;

function THinoPresentation.ObterSlide(AIndex0: Integer): THinoDeckSlide;
begin
  if (AIndex0 >= 0) and (AIndex0 < FSlides.Count) then
    Result := THinoDeckSlide(FSlides[AIndex0])
  else
    Result := nil;
end;

function THinoPresentation.ResolverCaminhoPPTX(const ACaminho: string): string;
begin
  Result := ResolverCaminhoArquivoHino(ACaminho, udmDados.G_CaminhoHinos);
end;

procedure THinoPresentation.ParseTransicaoSlideXML(const AXmlUTF8: string);
var
  PIni, PFim, DurVal: Integer;
  BlocoTrans: string;
begin
  PIni := Pos('<p:transition', AXmlUTF8);
  if PIni <= 0 then Exit;
  PFim := Pos('</p:transition>', Copy(AXmlUTF8, PIni, 600));
  if PFim > 0 then
    BlocoTrans := Copy(AXmlUTF8, PIni, PFim + 14)
  else
    BlocoTrans := Copy(AXmlUTF8, PIni, 300);

  DurVal := ExtrairAttrIntXML(BlocoTrans, 'p14:dur', 0);
  if DurVal <= 0 then
    DurVal := ExtrairAttrIntXML(BlocoTrans, 'dur', 300);
  FTransicaoPPTXDuracaoMs := EnsureRange(DurVal, 0, 5000);

  if (Pos('<p:zoom', BlocoTrans) > 0) then
  begin
    { No OOXML do PowerPoint (POWERPNT.EXE), <p:zoom/> eh a transicao "Forma: Caixa" (ppEffectBoxOut = 3073) }
    FTransicaoPPTXEstilo := vtsForma;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:circle', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsFormaCirculo;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:diamond', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsFormaLosango;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:plus', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsFormaCruz;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p14:warp', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsZoom;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:fade', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsFade;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:push', BlocoTrans) > 0) or (Pos('<p:pull', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsSlideH;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:wipe', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsWipeH;
    FTransicaoPPTXDetectada := True;
  end
  else if (Pos('<p:cut', BlocoTrans) > 0) then
  begin
    FTransicaoPPTXEstilo := vtsCut;
    FTransicaoPPTXDuracaoMs := 0;
    FTransicaoPPTXDetectada := True;
  end;
end;

procedure THinoPresentation.ParseSlideCapaXML(const AXmlUTF8: string; ASlide: THinoDeckSlide);
var
  PosC, P1, P2, PIniP, PFimP: Integer;
  Sub, BlocoP, Linha: string;
  Paragrafos: TStringList;
  I: Integer;
begin
  ASlide.Kind := hskCapa;
  ASlide.Linhas.Clear;

  Paragrafos := TStringList.Create;
  try
    PosC := 1;
    while PosC <= Length(AXmlUTF8) do
    begin
      Sub := Copy(AXmlUTF8, PosC, MaxInt);
      P1 := Pos('<a:p>', Sub);
      P2 := Pos('<a:p ', Sub);
      if (P1 > 0) and ((P2 = 0) or (P1 < P2)) then
        PIniP := P1
      else
        PIniP := P2;
      if PIniP = 0 then Break;
      PIniP := PosC + PIniP - 1;
      PFimP := Pos('</a:p>', Copy(AXmlUTF8, PIniP, MaxInt));
      if PFimP = 0 then Break;
      PFimP := PIniP + PFimP + 5;
      BlocoP := Copy(AXmlUTF8, PIniP, PFimP - PIniP);
      PosC := PFimP;
      ExtrairLinhasDeParagrafo(BlocoP, Paragrafos);
    end;

    if Paragrafos.Count > 0 then
    begin
      ASlide.Linhas.Assign(Paragrafos);
      ASlide.TextoCorrido := StringReplace(Trim(Paragrafos.Text), #13#10, '  |  ', [rfReplaceAll]);
      ASlide.TituloCapa := Paragrafos[0];
      ASlide.AutorCapa := '';
      for I := 1 to Paragrafos.Count - 1 do
      begin
        Linha := Trim(Paragrafos[I]);
        if (Pos('AUTOR', UpperCase(Linha)) > 0) or (I = Paragrafos.Count - 1) then
        begin
          if ASlide.AutorCapa <> '' then
            ASlide.AutorCapa := ASlide.AutorCapa + ' ' + Linha
          else
            ASlide.AutorCapa := Linha;
        end
        else
          ASlide.TituloCapa := ASlide.TituloCapa + #13#10 + Linha;
      end;
    end;
  finally
    Paragrafos.Free;
  end;

  if Trim(ASlide.TituloCapa) = '' then
  begin
    ASlide.TituloCapa := AnsiUpperCase(Trim(FTitulo));
    if Trim(FAutor) <> '' then
      ASlide.AutorCapa := '(Autor: ' + Trim(FAutor) + ')'
    else
      ASlide.AutorCapa := '(Autor: Desconhecido)';
    ASlide.Linhas.Clear;
    ASlide.Linhas.Add(ASlide.TituloCapa);
    ASlide.Linhas.Add(ASlide.AutorCapa);
    ASlide.TextoCorrido := ASlide.TituloCapa + '  |  ' + ASlide.AutorCapa;
  end;
end;

procedure THinoPresentation.ParseSlideLetraXML(const AXmlUTF8: string; ASlide: THinoDeckSlide);
var
  PosC, P1, P2, PIniP, PFimP, SzCentiPt: Integer;
  Sub, BlocoP, BlocoUpper, CorHex: string;
  LinhasTemp: TStringList;
  IsCoro: Boolean;
begin
  ASlide.Linhas.Clear;
  ASlide.CorHexCustom := '';
  IsCoro := False;

  SzCentiPt := ExtrairAttrIntXML(AXmlUTF8, 'sz', 0);
  if SzCentiPt > 0 then
  begin
    if FSrcSlideHeightEmu > 0 then
      ASlide.FonteSugeridaPt := Round((SzCentiPt / 100.0) * (5143500.0 / FSrcSlideHeightEmu))
    else
      ASlide.FonteSugeridaPt := Round(SzCentiPt / 100.0);
  end;

  LinhasTemp := TStringList.Create;
  try
    PosC := 1;
    while PosC <= Length(AXmlUTF8) do
    begin
      Sub := Copy(AXmlUTF8, PosC, MaxInt);
      P1 := Pos('<a:p>', Sub);
      P2 := Pos('<a:p ', Sub);
      if (P1 > 0) and ((P2 = 0) or (P1 < P2)) then
        PIniP := P1
      else
        PIniP := P2;
      if PIniP = 0 then Break;
      PIniP := PosC + PIniP - 1;
      PFimP := Pos('</a:p>', Copy(AXmlUTF8, PIniP, MaxInt));
      if PFimP = 0 then Break;
      PFimP := PIniP + PFimP + 5;
      BlocoP := Copy(AXmlUTF8, PIniP, PFimP - PIniP);
      PosC := PFimP;

      BlocoUpper := UpperCase(BlocoP);
      if EhCorAmarelaCoro(BlocoUpper, CorHex) then
      begin
        IsCoro := True;
        ASlide.CorHexCustom := CorHex;
      end;

      ExtrairLinhasDeParagrafo(BlocoP, LinhasTemp);
    end;

    if LinhasTemp.Count = 0 then
    begin
      ASlide.Kind := hskBlankFinal;
      ASlide.TextoCorrido := '';
    end
    else
    begin
      ASlide.Linhas.Assign(LinhasTemp);
      ASlide.TextoCorrido := Trim(StringReplace(LinhasTemp.Text, #13#10, ' ', [rfReplaceAll]));
      if (Length(ASlide.TextoCorrido) >= 2) and
         (ASlide.TextoCorrido[1] = '*') and
         (ASlide.TextoCorrido[Length(ASlide.TextoCorrido)] = '*') then
      begin
        IsCoro := True;
        ASlide.TextoCorrido := Trim(Copy(ASlide.TextoCorrido, 2, Length(ASlide.TextoCorrido) - 2));
      end;
      if IsCoro then
        ASlide.Kind := hskCoro
      else
        ASlide.Kind := hskEstrofe;
    end;
  finally
    LinhasTemp.Free;
  end;
end;

procedure THinoPresentation.NumerarEstrofesSequenciais;
var
  I, EstrofeAtual: Integer;
  S: THinoDeckSlide;
  EmCoro: Boolean;
begin
  EstrofeAtual := 0;
  EmCoro := True;
  for I := 0 to FSlides.Count - 1 do
  begin
    S := THinoDeckSlide(FSlides[I]);
    if S.Kind = hskEstrofe then
    begin
      if EmCoro or (EstrofeAtual = 0) then
      begin
        Inc(EstrofeAtual);
        EmCoro := False;
      end;
      S.BlocoNumero := EstrofeAtual;
    end
    else if S.Kind = hskCoro then
    begin
      S.BlocoNumero := 0;
      EmCoro := True;
    end
    else
      S.BlocoNumero := 0;
  end;
end;

procedure QuebrarLinhaLongaFallback(const ATexto: string; AOut: TStrings);
var
  T, Parte1, Parte2: string;
  Meio, I, BestSplit: Integer;
begin
  T := Trim(ATexto);
  if T = '' then Exit;
  if Length(T) <= 46 then
  begin
    AOut.Add(T);
    Exit;
  end;

  Meio := Length(T) div 2;
  BestSplit := 0;
  for I := Meio downto Max(10, Meio - 18) do
    if T[I] in [',', ';', ':', '.', '!', '?'] then
    begin
      BestSplit := I;
      Break;
    end;
  if BestSplit = 0 then
    for I := Meio to Min(Length(T) - 8, Meio + 18) do
      if T[I] in [',', ';', ':', '.', '!', '?'] then
      begin
        BestSplit := I;
        Break;
      end;
  if BestSplit = 0 then
    for I := Meio downto 8 do
      if T[I] = ' ' then
      begin
        BestSplit := I;
        Break;
      end;

  if BestSplit > 0 then
  begin
    Parte1 := Trim(Copy(T, 1, BestSplit));
    Parte2 := Trim(Copy(T, BestSplit + 1, MaxInt));
    if Parte1 <> '' then AOut.Add(Parte1);
    if Parte2 <> '' then AOut.Add(Parte2);
  end
  else
    AOut.Add(T);
end;

procedure THinoPresentation.ConstruirFallbackTexto(const ANumero, ATitulo,
  AAutor, ALetraTexto: string);
var
  SL, BlocoLinhas: TStringList;
  I: Integer;
  S: THinoDeckSlide;
  Raw: string;
  UsarDelim01, TodosCoro: Boolean;

  procedure EmitirBlocoFallback(ABloco: TStringList; ATodosCoro: Boolean);
  var
    K: Integer;
    L, CleanL: string;
    SlideOut: THinoDeckSlide;
  begin
    if ABloco.Count = 0 then Exit;
    SlideOut := THinoDeckSlide.Create;
    SlideOut.SlideIndex := FSlides.Count + 1;
    if ATodosCoro then
      SlideOut.Kind := hskCoro
    else
      SlideOut.Kind := hskEstrofe;

    for K := 0 to ABloco.Count - 1 do
    begin
      L := Trim(ABloco[K]);
      if (Length(L) >= 2) and (L[1] = '*') and (L[Length(L)] = '*') then
      begin
        SlideOut.Kind := hskCoro;
        CleanL := Trim(Copy(L, 2, Length(L) - 2));
      end
      else
        CleanL := L;
      if CleanL <> '' then
      begin
        if SlideOut.Linhas.Count < 4 then
          QuebrarLinhaLongaFallback(CleanL, SlideOut.Linhas)
        else
          SlideOut.Linhas.Add(CleanL);
      end;
    end;

    SlideOut.TextoCorrido := Trim(StringReplace(SlideOut.Linhas.Text, #13#10, ' ', [rfReplaceAll]));
    if SlideOut.Linhas.Count > 0 then
      FSlides.Add(SlideOut)
    else
      SlideOut.Free;
  end;

begin
  LimparSlides;

  S := THinoDeckSlide.Create;
  S.SlideIndex := 1;
  S.Kind := hskCapa;
  S.TituloCapa := AnsiUpperCase(Trim(ATitulo));
  if Trim(AAutor) <> '' then
    S.AutorCapa := '(Autor: ' + Trim(AAutor) + ')'
  else
    S.AutorCapa := '(Autor: Desconhecido)';
  S.Linhas.Add(S.TituloCapa);
  S.Linhas.Add(S.AutorCapa);
  S.TextoCorrido := S.TituloCapa + '  |  ' + S.AutorCapa;
  FSlides.Add(S);

  UsarDelim01 := Pos(#1, ALetraTexto) > 0;
  SL := TStringList.Create;
  BlocoLinhas := TStringList.Create;
  try
    if UsarDelim01 then
    begin
      SL.Text := StringReplace(ALetraTexto, #1, #13#10, [rfReplaceAll]);
      for I := 0 to SL.Count - 1 do
      begin
        Raw := Trim(SL[I]);
        if Raw = '' then Continue;
        BlocoLinhas.Clear;
        BlocoLinhas.Add(Raw);
        TodosCoro := (Length(Raw) >= 2) and (Raw[1] = '*') and (Raw[Length(Raw)] = '*');
        EmitirBlocoFallback(BlocoLinhas, TodosCoro);
      end;
    end
    else
    begin
      SL.Text := ALetraTexto;
      TodosCoro := True;
      for I := 0 to SL.Count - 1 do
      begin
        Raw := Trim(SL[I]);
        if Raw = '' then
        begin
          if BlocoLinhas.Count > 0 then
          begin
            EmitirBlocoFallback(BlocoLinhas, TodosCoro);
            BlocoLinhas.Clear;
            TodosCoro := True;
          end;
          Continue;
        end;
        if not ((Length(Raw) >= 2) and (Raw[1] = '*') and (Raw[Length(Raw)] = '*')) then
          TodosCoro := False;
        BlocoLinhas.Add(Raw);
      end;
      if BlocoLinhas.Count > 0 then
        EmitirBlocoFallback(BlocoLinhas, TodosCoro);
    end;
  finally
    BlocoLinhas.Free;
    SL.Free;
  end;

  NumerarEstrofesSequenciais;
  GarantirSlideFinalEmBranco;
end;

procedure THinoPresentation.GarantirSlideFinalEmBranco;
var
  S: THinoDeckSlide;
begin
  if FSlides.Count = 0 then Exit;
  if THinoDeckSlide(FSlides[FSlides.Count - 1]).Kind <> hskBlankFinal then
  begin
    S := THinoDeckSlide.Create;
    S.SlideIndex := FSlides.Count + 1;
    S.Kind := hskBlankFinal;
    S.TextoCorrido := '';
    FSlides.Add(S);
  end;
end;

function THinoPresentation.Carregar(AIdHino: Integer; const ACaminhoPPTX,
  ANumero, ATitulo, AAutor, AHinario, ALetraFallback: string): Boolean;
type
  TZipEntryRec = record
    SlideNum: Integer;
    CompMethod: Word;
    CompSize: Integer;
    UncompSize: Integer;
    LocalHeaderOffset: Integer;
    Name: string;
  end;
var
  CaminhoFinal, EntryName, EntryLow, XmlUTF8, PresXml: string;
  FS: TFileStream;
  FileSize, SearchLen, PosEOCD, CDSize, CDOffset, PosCD, EndCD, I, J: Integer;
  Buf: array of Byte;
  Sig: Cardinal;
  NameLen, ExtraLen, CommentLen, CompMethod: Word;
  CompSize, UncompSize, LocalOffset: Integer;
  SlideEntries: array of TZipEntryRec;
  TmpRec, PresEntry, MediaEntry: TZipEntryRec;
  HasPresEntry, HasMediaEntry: Boolean;
  RawStr: string;
  SlideObj: THinoDeckSlide;
  Cfg: THinoConfigGeral;
begin
  Result := False;
  FIdHino := AIdHino;
  FNumero := Trim(ANumero);
  FTitulo := Trim(ATitulo);
  FAutor := Trim(AAutor);
  FHinario := Trim(AHinario);
  FCaminhoPPTX := Trim(ACaminhoPPTX);
  FCaminhoPPTXResolvido := '';
  FCarregadoDePPTX := False;
  FSrcSlideWidthEmu := 9144000;
  FSrcSlideHeightEmu := 5143500;
  FTransicaoPPTXDetectada := False;
  FTransicaoPPTXEstilo := vtsForma;
  FTransicaoPPTXDuracaoMs := 300;
  LimparSlides;
  LimparFilhos;
  FEhMedley := False;
  FreeAndNil(FFundoPPTXStream);
  FFundoPPTXSig := '';

  Cfg := LerConfigApresentacaoHinos;
  CaminhoFinal := ResolverCaminhoPPTX(FCaminhoPPTX);
  FCaminhoPPTXResolvido := CaminhoFinal;

  if CaminhoFinal <> '' then
  try
    FS := TFileStream.Create(CaminhoFinal, fmOpenRead or fmShareDenyNone);
    try
      FileSize := FS.Size;
      if FileSize >= 22 then
      begin
        SearchLen := 65557;
        if SearchLen > FileSize then SearchLen := FileSize;
        SetLength(Buf, SearchLen);
        FS.Position := FileSize - SearchLen;
        FS.ReadBuffer(Buf[0], SearchLen);

        PosEOCD := -1;
        for I := SearchLen - 22 downto 0 do
          if (Buf[I] = $50) and (Buf[I + 1] = $4B) and (Buf[I + 2] = $05) and (Buf[I + 3] = $06) then
          begin
            PosEOCD := I;
            Break;
          end;

        if PosEOCD >= 0 then
        begin
          CDSize := PInteger(@Buf[PosEOCD + 12])^;
          CDOffset := PInteger(@Buf[PosEOCD + 16])^;
          if (CDOffset >= 0) and (CDSize > 0) and (CDOffset + CDSize <= FileSize) then
          begin
            SetLength(Buf, CDSize);
            FS.Position := CDOffset;
            FS.ReadBuffer(Buf[0], CDSize);

            PosCD := 0;
            EndCD := CDSize;
            SetLength(SlideEntries, 0);
            HasPresEntry := False;
            HasMediaEntry := False;

            while PosCD + 46 <= EndCD do
            begin
              Sig := PCardinal(@Buf[PosCD])^;
              if Sig <> $02014B50 then Break;

              CompMethod := PWord(@Buf[PosCD + 10])^;
              CompSize   := PInteger(@Buf[PosCD + 20])^;
              UncompSize := PInteger(@Buf[PosCD + 24])^;
              NameLen    := PWord(@Buf[PosCD + 28])^;
              ExtraLen   := PWord(@Buf[PosCD + 30])^;
              CommentLen := PWord(@Buf[PosCD + 32])^;
              LocalOffset := PInteger(@Buf[PosCD + 42])^;
              if PosCD + 46 + NameLen > EndCD then Break;
              SetString(EntryName, PAnsiChar(@Buf[PosCD + 46]), NameLen);
              EntryLow := LowerCase(StringReplace(EntryName, '\', '/', [rfReplaceAll]));

              if EntryLow = 'ppt/presentation.xml' then
              begin
                PresEntry.CompMethod := CompMethod;
                PresEntry.CompSize := CompSize;
                PresEntry.UncompSize := UncompSize;
                PresEntry.LocalHeaderOffset := LocalOffset;
                HasPresEntry := True;
              end
              else if (EntryLow = 'ppt/media/image1.png') or
                      (EntryLow = 'ppt/media/image1.jpg') or
                      (EntryLow = 'ppt/media/image1.jpeg') or
                      (EntryLow = 'ppt/media/image1.bmp') then
              begin
                MediaEntry.CompMethod := CompMethod;
                MediaEntry.CompSize := CompSize;
                MediaEntry.UncompSize := UncompSize;
                MediaEntry.LocalHeaderOffset := LocalOffset;
                MediaEntry.Name := EntryLow;
                HasMediaEntry := True;
              end
              else
              begin
                I := ExtrairSlideNum(EntryLow);
                if I > 0 then
                begin
                  J := Length(SlideEntries);
                  SetLength(SlideEntries, J + 1);
                  SlideEntries[J].SlideNum := I;
                  SlideEntries[J].CompMethod := CompMethod;
                  SlideEntries[J].CompSize := CompSize;
                  SlideEntries[J].UncompSize := UncompSize;
                  SlideEntries[J].LocalHeaderOffset := LocalOffset;
                end;
              end;

              Inc(PosCD, 46 + NameLen + ExtraLen + CommentLen);
            end;

            { Extrai dimensao logica do presentation.xml }
            if HasPresEntry and (PresEntry.CompSize > 0) and
               LerZipEntryOffset(FS, PresEntry.CompMethod, PresEntry.CompSize,
                 PresEntry.UncompSize, PresEntry.LocalHeaderOffset, PresXml) and
               (PresXml <> '') then
            begin
              I := Pos('<p:sldSz', PresXml);
              if I > 0 then
              begin
                J := ExtrairAttrIntXML(Copy(PresXml, I, 120), 'cx', FSrcSlideWidthEmu);
                if J > 0 then FSrcSlideWidthEmu := J;
                J := ExtrairAttrIntXML(Copy(PresXml, I, 120), 'cy', FSrcSlideHeightEmu);
                if J > 0 then FSrcSlideHeightEmu := J;
              end;
            end;

            { Extrai fundo embutido image1.* se existir }
            if HasMediaEntry and (MediaEntry.CompSize > 0) and
               LerZipEntryOffset(FS, MediaEntry.CompMethod, MediaEntry.CompSize,
                 MediaEntry.UncompSize, MediaEntry.LocalHeaderOffset, RawStr) and
               (RawStr <> '') then
            begin
              FFundoPPTXStream := TMemoryStream.Create;
              FFundoPPTXStream.WriteBuffer(RawStr[1], Length(RawStr));
              FFundoPPTXStream.Position := 0;
              FFundoPPTXSig := Format('MEM_%s_%d_%d', [MediaEntry.Name, Length(RawStr), MediaEntry.CompSize]);
            end;

            { Ordena e extrai todos os slides }
            if Length(SlideEntries) > 0 then
            begin
              for I := 0 to High(SlideEntries) - 1 do
                for J := I + 1 to High(SlideEntries) do
                  if SlideEntries[J].SlideNum < SlideEntries[I].SlideNum then
                  begin
                    TmpRec := SlideEntries[I];
                    SlideEntries[I] := SlideEntries[J];
                    SlideEntries[J] := TmpRec;
                  end;

              for I := 0 to High(SlideEntries) do
              begin
                if SlideEntries[I].CompSize <= 0 then Continue;
                if not LerZipEntryOffset(FS, SlideEntries[I].CompMethod, SlideEntries[I].CompSize,
                   SlideEntries[I].UncompSize, SlideEntries[I].LocalHeaderOffset, XmlUTF8) then Continue;

                SlideObj := THinoDeckSlide.Create;
                SlideObj.SlideIndex := SlideEntries[I].SlideNum;
                if not FTransicaoPPTXDetectada then
                  ParseTransicaoSlideXML(XmlUTF8);
                if (I = 0) and (Length(SlideEntries) > 1) and EhSlide1RealCapaXML(XmlUTF8) then
                  ParseSlideCapaXML(XmlUTF8, SlideObj)
                else
                  ParseSlideLetraXML(XmlUTF8, SlideObj);
                FSlides.Add(SlideObj);
              end;
            end;
          end;
        end;
      end;
    finally
      FS.Free;
    end;
  except
  end;

  if FSlides.Count = 0 then
  begin
    FCarregadoDePPTX := False;
    ConstruirFallbackTexto(FNumero, FTitulo, FAutor, ALetraFallback);
  end
  else
  begin
    FCarregadoDePPTX := True;
    NumerarEstrofesSequenciais;
    if Cfg.AutoSlideFinalEmBranco then
      GarantirSlideFinalEmBranco;
  end;

  Result := FSlides.Count > 0;
end;

function THinoPresentation.EncontrarProximoCoro(APartirDe0: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  if FSlides.Count = 0 then Exit;
  for I := APartirDe0 + 1 to FSlides.Count - 1 do
    if THinoDeckSlide(FSlides[I]).Kind = hskCoro then
    begin
      Result := I;
      Exit;
    end;
  for I := 0 to Min(APartirDe0, FSlides.Count - 1) do
    if THinoDeckSlide(FSlides[I]).Kind = hskCoro then
    begin
      Result := I;
      Exit;
    end;
end;

function THinoPresentation.EncontrarInicioEstrofe(ANumEstrofe: Integer): Integer;
var
  I: Integer;
  S: THinoDeckSlide;
begin
  Result := -1;
  for I := 0 to FSlides.Count - 1 do
  begin
    S := THinoDeckSlide(FSlides[I]);
    if (S.Kind = hskEstrofe) and (S.BlocoNumero = ANumEstrofe) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

{ THinoSlideRenderer }

class procedure THinoSlideRenderer.LimparCacheFundo;
var
  I: Integer;
begin
  for I := Low(G_BgCache) to High(G_BgCache) do
  begin
    G_BgCache[I].Sig := '';
    G_BgCache[I].Largura := 0;
    G_BgCache[I].Altura := 0;
    FreeAndNil(G_BgCache[I].Bmp);
  end;
end;

function CriarIStreamDeMemoryStream(AMem: TMemoryStream; out AStm: IStream): HGLOBAL;
var
  P: Pointer;
begin
  Result := 0;
  AStm := nil;
  if (AMem = nil) or (AMem.Size <= 0) then Exit;
  Result := GlobalAlloc(GMEM_MOVEABLE, AMem.Size);
  if Result = 0 then Exit;
  P := GlobalLock(Result);
  if P <> nil then
  begin
    Move(AMem.Memory^, P^, AMem.Size);
    GlobalUnlock(Result);
    if CreateStreamOnHGlobal(Result, True, AStm) <> S_OK then
    begin
      GlobalFree(Result);
      Result := 0;
      AStm := nil;
    end;
  end
  else
  begin
    GlobalFree(Result);
    Result := 0;
  end;
end;

function ObterBitmapFundoEscalado(const APres: THinoPresentation;
  const AEstilo: TEstiloSlideHino; ALargura, AAltura: Integer): TBitmap;
var
  I, DimPct, DimAlpha: Integer;
  SigAtual: string;
  Gp, GpImg, BrushBg: Pointer;
  RF: TGpRectF;
  Stm: IStream;
  OkImg, UseImg: Boolean;
  ColTop, ColBot: TColor;
  TipoF: Integer;
begin
  Result := nil;
  if (ALargura <= 0) or (AAltura <= 0) then Exit;

  TipoF := 2;
  DimPct := 0;
  ColTop := clBlack;
  ColBot := RGB(12, 34, 92);
  if AEstilo <> nil then
  begin
    if (AEstilo.TipoFundo in [0..2]) then
      TipoF := AEstilo.TipoFundo
    else if not AEstilo.UsarImagemFundo then
      TipoF := 0;
    DimPct := EnsureRange(AEstilo.EscurecerFundoPct, 0, 95);
    ColTop := AEstilo.CorFundoTop;
    ColBot := AEstilo.CorFundoBottom;
  end;
  UseImg := (TipoF = 2);

  if TipoF = 2 then
  begin
    if (AEstilo <> nil) and AEstilo.UsarFundoEmbutidoPPTX and
       (APres <> nil) and (APres.FundoPPTXStream <> nil) and (APres.FundoPPTXStream.Size > 0) then
      SigAtual := 'PPTX_' + APres.FundoPPTXSig
    else if (AEstilo <> nil) and (AEstilo.CaminhoImagemFundo <> '') and FileExists(AEstilo.CaminhoImagemFundo) then
      SigAtual := 'DISK_' + UpperCase(AEstilo.CaminhoImagemFundo)
    else
      SigAtual := 'FALLBACK_GRAD';
  end
  else if TipoF = 1 then
  begin
    ColBot := ColTop;
    SigAtual := 'SOLID_' + IntToHex(ColorToRGB(ColTop), 6);
  end
  else
    SigAtual := 'GRAD_' + IntToHex(ColorToRGB(ColTop), 6) + '_' + IntToHex(ColorToRGB(ColBot), 6);

  if AEstilo <> nil then
    SigAtual := SigAtual + '|TF' + IntToStr(TipoF) + '|P' + IntToStr(AEstilo.IdPreset) + '|DIM' + IntToStr(DimPct);

  for I := Low(G_BgCache) to High(G_BgCache) do
    if (G_BgCache[I].Bmp <> nil) and
       (G_BgCache[I].Largura = ALargura) and
       (G_BgCache[I].Altura = AAltura) and
       (G_BgCache[I].Sig = SigAtual) then
    begin
      Result := G_BgCache[I].Bmp;
      Exit;
    end;

  I := G_BgCacheNext;
  G_BgCacheNext := (G_BgCacheNext + 1) mod Length(G_BgCache);
  FreeAndNil(G_BgCache[I].Bmp);

  G_BgCache[I].Bmp := TBitmap.Create;
  G_BgCache[I].Bmp.PixelFormat := pf32bit;
  G_BgCache[I].Bmp.Width := ALargura;
  G_BgCache[I].Bmp.Height := AAltura;
  G_BgCache[I].Largura := ALargura;
  G_BgCache[I].Altura := AAltura;
  G_BgCache[I].Sig := SigAtual;

  G_BgCache[I].Bmp.Canvas.Brush.Color := clBlack;
  G_BgCache[I].Bmp.Canvas.FillRect(Rect(0, 0, ALargura, AAltura));

  if GarantirGdipMotor and (fnGdipCreateFromHDC(G_BgCache[I].Bmp.Canvas.Handle, Gp) = 0) then
  try
    if Assigned(fnGdipSetInterpolationMode) then
      fnGdipSetInterpolationMode(Gp, 7);

    if UseImg then
    begin
      GpImg := nil;
      OkImg := False;

      if (AEstilo <> nil) and AEstilo.UsarFundoEmbutidoPPTX and
         (APres <> nil) and (APres.FundoPPTXStream <> nil) and
         Assigned(fnGdipCreateBitmapFromStream) then
      begin
        CriarIStreamDeMemoryStream(APres.FundoPPTXStream, Stm);
        if Stm <> nil then
        begin
          if (fnGdipCreateBitmapFromStream(Stm, GpImg) = 0) and (GpImg <> nil) then
            OkImg := True;
          Stm := nil;
        end;
      end;

      if (not OkImg) and (AEstilo <> nil) and FileExists(AEstilo.CaminhoImagemFundo) and
         Assigned(fnGdipCreateBitmapFromFile) then
      begin
        if (fnGdipCreateBitmapFromFile(PWideChar(WideString(AEstilo.CaminhoImagemFundo)), GpImg) = 0) and
           (GpImg <> nil) then
          OkImg := True;
      end;

      if OkImg and (GpImg <> nil) then
      begin
        fnGdipDrawImageRectI(Gp, GpImg, 0, 0, ALargura, AAltura);
        fnGdipDisposeImage(GpImg);
      end
      else
      begin
        { Fallback elegante se imagem PNG nao existir no disco nem no PPTX }
        RF.X := 0;
        RF.Y := AAltura * 0.72;
        RF.Width := ALargura;
        RF.Height := (AAltura * 0.28) + 2;
        if fnGdipCreateLineBrushFromRect(@RF, MakeARGB(clBlack, 255),
             MakeARGB(RGB(14, 42, 118), 255), 1, 3, BrushBg) = 0 then
        begin
          fnGdipFillRectangle(Gp, BrushBg, 0, RF.Y, ALargura, AAltura - RF.Y);
          fnGdipDeleteBrush(BrushBg);
        end;
      end;

      if (DimPct > 0) and Assigned(fnGdipCreateSolidFill) and Assigned(fnGdipFillRectangle) then
      begin
        DimAlpha := EnsureRange(Round(DimPct * 2.55), 1, 245);
        if fnGdipCreateSolidFill(MakeARGB(clBlack, DimAlpha), BrushBg) = 0 then
        begin
          fnGdipFillRectangle(Gp, BrushBg, 0, 0, ALargura, AAltura);
          fnGdipDeleteBrush(BrushBg);
        end;
      end;
    end
    else
    begin
      if ColorToRGB(ColTop) = ColorToRGB(ColBot) then
      begin
        if Assigned(fnGdipCreateSolidFill) and Assigned(fnGdipFillRectangle) and
           (fnGdipCreateSolidFill(MakeARGB(ColTop, 255), BrushBg) = 0) then
        begin
          fnGdipFillRectangle(Gp, BrushBg, 0, 0, ALargura, AAltura);
          fnGdipDeleteBrush(BrushBg);
        end;
      end
      else
      begin
        RF.X := 0;
        RF.Y := 0;
        RF.Width := ALargura;
        RF.Height := AAltura + 2;
        if Assigned(fnGdipCreateLineBrushFromRect) and Assigned(fnGdipFillRectangle) and
           (fnGdipCreateLineBrushFromRect(@RF, MakeARGB(ColTop, 255),
             MakeARGB(ColBot, 255), 1, 3, BrushBg) = 0) then
        begin
          fnGdipFillRectangle(Gp, BrushBg, 0, 0, ALargura, AAltura);
          fnGdipDeleteBrush(BrushBg);
        end;
      end;
    end;
  finally
    fnGdipDeleteGraphics(Gp);
  end;

  Result := G_BgCache[I].Bmp;
end;

function BuscarFamiliaVagEmColecao(AColl: Pointer; out AFamily: Pointer;
  out ANomeResolvido: string): Boolean;
var
  Total, Found, I, Score, BestScore: Integer;
  Fams: array of Pointer;
  NameBuf: array[0..31] of WideChar;
  CandName, U, BestName: string;
  BestRawFam: Pointer;
  BestWName: WideString;
begin
  Result := False;
  AFamily := nil;
  ANomeResolvido := '';
  if (AColl = nil) or not Assigned(fnGdipGetFontCollectionFamilyCount) or
     not Assigned(fnGdipGetFontCollectionFamilyList) or
     not Assigned(fnGdipGetFamilyName) then
    Exit;

  Total := 0;
  if (fnGdipGetFontCollectionFamilyCount(AColl, Total) <> 0) or (Total <= 0) then Exit;

  SetLength(Fams, Total);
  Found := 0;
  if (fnGdipGetFontCollectionFamilyList(AColl, Total, @Fams[0], Found) <> 0) or (Found <= 0) then
    Exit;

  BestScore := -1000;
  BestName := '';
  BestRawFam := nil;
  for I := 0 to Found - 1 do
  begin
    if Fams[I] = nil then Continue;
    FillChar(NameBuf, SizeOf(NameBuf), 0);
    if fnGdipGetFamilyName(Fams[I], @NameBuf[0], 0) <> 0 then Continue;
    CandName := Trim(string(WideString(PWideChar(@NameBuf[0]))));
    if CandName = '' then Continue;
    U := UpperCase(CandName);

    if (Pos('VAG', U) = 0) and (Pos('RUND', U) = 0) then Continue;

    Score := 10;
    if Pos('RUNDSCHRIFT', U) > 0 then Score := Score + 30;
    if Pos('VAGRUND', U) > 0 then Score := Score + 25;
    if Pos('VAG ROUND', U) > 0 then Score := Score + 15;
    if (Pos('BOLD', U) > 0) or (Pos('DBOL', U) > 0) then Score := Score + 8;
    if (Pos('LIGHT', U) > 0) or (Pos('THIN', U) > 0) then Score := Score - 15;

    if Score > BestScore then
    begin
      BestScore := Score;
      BestName := CandName;
      BestRawFam := Fams[I];
    end;
  end;

  if (BestName = '') or (BestRawFam = nil) then Exit;

  if Assigned(fnGdipCloneFontFamily) and (fnGdipCloneFontFamily(BestRawFam, AFamily) = 0) and
     (AFamily <> nil) then
  begin
    ANomeResolvido := BestName;
    Result := True;
    Exit;
  end;

  if Assigned(fnGdipCreateFontFamilyFromName) then
  begin
    BestWName := WideString(BestName);
    if (fnGdipCreateFontFamilyFromName(PWideChar(BestWName), AColl, AFamily) = 0) and
       (AFamily <> nil) then
    begin
      ANomeResolvido := BestName;
      Result := True;
    end;
  end;
end;

function AbrirFontFamilyGdip(const AFavorita, AFallbackCSV: string;
  out AFamily: Pointer; out ANomeResolvido: string): Boolean;
  procedure AdicionarSeNovo(SL: TStringList; const ANome: string);
  var
    S: string;
  begin
    S := Trim(ANome);
    if (S <> '') and (SL.IndexOf(S) < 0) then
      SL.Add(S);
  end;
  function TentarListaNomes(ALista: TStringList): Boolean;
  var
    I: Integer;
    Nome: string;
    WName: WideString;
  begin
    Result := False;
    for I := 0 to ALista.Count - 1 do
    begin
      Nome := Trim(ALista[I]);
      if Nome = '' then Continue;
      WName := WideString(Nome);
      if (G_PrivFontColl <> nil) and
         (fnGdipCreateFontFamilyFromName(PWideChar(WName), G_PrivFontColl, AFamily) = 0) and
         (AFamily <> nil) then
      begin
        ANomeResolvido := Nome;
        Result := True;
        Exit;
      end;
      if (fnGdipCreateFontFamilyFromName(PWideChar(WName), nil, AFamily) = 0) and
         (AFamily <> nil) then
      begin
        ANomeResolvido := Nome;
        Result := True;
        Exit;
      end;
    end;
  end;
var
  SLPrim, SLFb: TStringList;
  P: Integer;
  Resto, Item, UFav: string;
  BuscaVag: Boolean;
begin
  Result := False;
  AFamily := nil;
  ANomeResolvido := '';
  if not Assigned(fnGdipCreateFontFamilyFromName) then Exit;

  UFav := UpperCase(Trim(AFavorita));
  BuscaVag := (UFav = '') or (Pos('VAG', UFav) > 0) or (Pos('RUND', UFav) > 0);

  SLPrim := TStringList.Create;
  SLFb := TStringList.Create;
  try
    AdicionarSeNovo(SLPrim, AFavorita);
    if BuscaVag then
    begin
      AdicionarSeNovo(SLPrim, 'VAGRundschriftD');
      AdicionarSeNovo(SLPrim, 'VAG Rundschrift D');
      AdicionarSeNovo(SLPrim, 'VAGRundschrift D');
      AdicionarSeNovo(SLPrim, 'VAGRundschriftDBol');
      AdicionarSeNovo(SLPrim, 'VAGRundschrift');
      AdicionarSeNovo(SLPrim, 'VAG Rounded');
      AdicionarSeNovo(SLPrim, 'VAG Rounded Bold');
      AdicionarSeNovo(SLPrim, 'VAG Rounded BT');
      AdicionarSeNovo(SLPrim, 'VAG Rounded Std');
      AdicionarSeNovo(SLPrim, 'VAGRounded');
    end;

    { 1. Tenta nomes exatos prioritarios antes de partir para fallback }
    if TentarListaNomes(SLPrim) then
    begin
      Result := True;
      Exit;
    end;

    { 2. Varredura automatica por curinga (*VAG* / *RUND*) em FONTS\ e Windows }
    if BuscaVag then
    begin
      if (G_PrivFontColl <> nil) and
         BuscarFamiliaVagEmColecao(G_PrivFontColl, AFamily, ANomeResolvido) then
      begin
        Result := True;
        Exit;
      end;
      if (G_InstFontColl = nil) and Assigned(fnGdipNewInstalledFontCollection) then
        fnGdipNewInstalledFontCollection(G_InstFontColl);
      if (G_InstFontColl <> nil) and
         BuscarFamiliaVagEmColecao(G_InstFontColl, AFamily, ANomeResolvido) then
      begin
        Result := True;
        Exit;
      end;
    end;

    { 3. Lista de fallback geometrico arredondado }
    Resto := StringReplace(AFallbackCSV, ';', ',', [rfReplaceAll]);
    while Resto <> '' do
    begin
      P := Pos(',', Resto);
      if P > 0 then
      begin
        Item := Trim(Copy(Resto, 1, P - 1));
        Delete(Resto, 1, P);
      end
      else
      begin
        Item := Trim(Resto);
        Resto := '';
      end;
      AdicionarSeNovo(SLFb, Item);
    end;
    AdicionarSeNovo(SLFb, 'Rounded Mplus 1c ExtraBold');
    AdicionarSeNovo(SLFb, 'Rounded Mplus 1c Bold');
    AdicionarSeNovo(SLFb, 'Arial Rounded MT Bold');
    AdicionarSeNovo(SLFb, 'Arial');
    AdicionarSeNovo(SLFb, 'Segoe UI');

    Result := TentarListaNomes(SLFb);
  finally
    SLFb.Free;
    SLPrim.Free;
  end;
end;

function ResolverNomeFonteAtiva(const AEstilo: TEstiloSlideHino): string;
var
  Fam: Pointer;
  Fav, Fb, Nome: string;
begin
  Result := '';
  if not GarantirGdipMotor then Exit;
  Fav := 'VAGRundschriftD';
  Fb := 'Rounded Mplus 1c ExtraBold,Rounded Mplus 1c Bold,Arial Rounded MT Bold,Arial,Segoe UI';
  if AEstilo <> nil then
  begin
    if Trim(AEstilo.FontePrincipal) <> '' then Fav := AEstilo.FontePrincipal;
    if Trim(AEstilo.FonteFallback) <> '' then Fb := AEstilo.FonteFallback;
  end;
  Fam := nil;
  if AbrirFontFamilyGdip(Fav, Fb, Fam, Nome) then
  begin
    Result := Nome;
    if (Fam <> nil) and Assigned(fnGdipDeleteFontFamily) then
      fnGdipDeleteFontFamily(Fam);
  end;
end;

function ResolverEstiloFonteGdip(AFam: Pointer; const ANomeResolvido: string;
  ANegrito, AItalico, ASublinhado: Boolean): Integer;
var
  U: string;
  Avail: BOOL;
  BaseBold: Boolean;
begin
  Result := 0;
  U := UpperCase(ANomeResolvido);
  BaseBold := (Pos('BOLD', U) > 0) or (Pos('DBOL', U) > 0) or (Pos('BLACK', U) > 0) or (Pos('HEAVY', U) > 0);

  if ANegrito and (not BaseBold) then
  begin
    if (AFam <> nil) and Assigned(fnGdipIsStyleAvailable) then
    begin
      Avail := False;
      if (fnGdipIsStyleAvailable(AFam, 1, Avail) = 0) and Avail then
        Result := Result or 1;
    end
    else
      Result := Result or 1;
  end;

  if AItalico then
  begin
    if (AFam <> nil) and Assigned(fnGdipIsStyleAvailable) then
    begin
      Avail := False;
      if (fnGdipIsStyleAvailable(AFam, Result or 2, Avail) = 0) and Avail then
        Result := Result or 2;
    end
    else
      Result := Result or 2;
  end;

  if ASublinhado then
    Result := Result or 4;
end;

function EscalaHorizontalFonteGdip(const ANomeResolvido: string): Single;
var
  U: string;
begin
  U := UpperCase(ANomeResolvido);
  if (Pos('VAG', U) > 0) or (Pos('RUND', U) > 0) then
    Result := 1.00
  else if Pos('ROUNDED MPLUS', U) > 0 then
    Result := 0.92
  else if Pos('ARIAL ROUNDED', U) > 0 then
    Result := 0.88
  else
    Result := 0.96;
end;

procedure DesenharCaixaGdip(Gp: Pointer; const ABox: TGpRectF; ARaio: Single;
  AFundoAtivo: Boolean; ACorFundo: TColor; AAlphaFundo: Byte;
  ABordaAtiva: Boolean; ACorBorda: TColor; AEspBorda: Single);
var
  Path, Brush, Pen: Pointer;
  D, Esp: Single;
begin
  if (Gp = nil) or ((not AFundoAtivo) and (not ABordaAtiva)) then Exit;
  if (ABox.Width < 2) or (ABox.Height < 2) then Exit;

  Esp := Max(1.0, AEspBorda);
  D := Max(0.0, Min(ARaio * 2.0, Min(ABox.Width - 1.0, ABox.Height - 1.0)));

  if (D >= 2.0) and Assigned(fnGdipCreatePath) and Assigned(fnGdipAddPathArc) and
     Assigned(fnGdipClosePathFigure) then
  begin
    if fnGdipCreatePath(0, Path) = 0 then
    try
      fnGdipAddPathArc(Path, ABox.X, ABox.Y, D, D, 180, 90);
      fnGdipAddPathArc(Path, ABox.X + ABox.Width - D, ABox.Y, D, D, 270, 90);
      fnGdipAddPathArc(Path, ABox.X + ABox.Width - D, ABox.Y + ABox.Height - D, D, D, 0, 90);
      fnGdipAddPathArc(Path, ABox.X, ABox.Y + ABox.Height - D, D, D, 90, 90);
      fnGdipClosePathFigure(Path);

      if AFundoAtivo and Assigned(fnGdipFillPath) and Assigned(fnGdipCreateSolidFill) then
      begin
        if fnGdipCreateSolidFill(MakeARGB(ACorFundo, AAlphaFundo), Brush) = 0 then
        begin
          fnGdipFillPath(Gp, Brush, Path);
          fnGdipDeleteBrush(Brush);
        end;
      end;

      if ABordaAtiva and Assigned(fnGdipDrawPath) and Assigned(fnGdipCreatePen1) then
      begin
        if fnGdipCreatePen1(MakeARGB(ACorBorda, 235), Esp, 2, Pen) = 0 then
        begin
          if Assigned(fnGdipSetPenLineJoin) then
            fnGdipSetPenLineJoin(Pen, 2);
          fnGdipDrawPath(Gp, Pen, Path);
          fnGdipDeletePen(Pen);
        end;
      end;
      Exit;
    finally
      fnGdipDeletePath(Path);
    end;
  end;

  if AFundoAtivo and Assigned(fnGdipCreateSolidFill) and Assigned(fnGdipFillRectangle) then
  begin
    if fnGdipCreateSolidFill(MakeARGB(ACorFundo, AAlphaFundo), Brush) = 0 then
    begin
      fnGdipFillRectangle(Gp, Brush, ABox.X, ABox.Y, ABox.Width, ABox.Height);
      fnGdipDeleteBrush(Brush);
    end;
  end;
  if ABordaAtiva and Assigned(fnGdipCreatePath) and Assigned(fnGdipAddPathLine) and
     Assigned(fnGdipClosePathFigure) and Assigned(fnGdipDrawPath) and Assigned(fnGdipCreatePen1) then
  begin
    if fnGdipCreatePath(0, Path) = 0 then
    try
      fnGdipAddPathLine(Path, ABox.X, ABox.Y, ABox.X + ABox.Width, ABox.Y);
      fnGdipAddPathLine(Path, ABox.X + ABox.Width, ABox.Y, ABox.X + ABox.Width, ABox.Y + ABox.Height);
      fnGdipAddPathLine(Path, ABox.X + ABox.Width, ABox.Y + ABox.Height, ABox.X, ABox.Y + ABox.Height);
      fnGdipClosePathFigure(Path);
      if fnGdipCreatePen1(MakeARGB(ACorBorda, 235), Esp, 2, Pen) = 0 then
      begin
        fnGdipDrawPath(Gp, Pen, Path);
        fnGdipDeletePen(Pen);
      end;
    finally
      fnGdipDeletePath(Path);
    end;
  end;
end;

procedure DesenharTextoGdipAjustado(Gp, AFam: Pointer; const ANomeFonte, ATexto: string;
  const ABox: TGpRectF; AEmSizeInicial: Single; ACorTexto: TColor;
  AHAlign, AVAlign: Integer; ASombra: Boolean; ACorSombra: TColor;
  ADeslocSombra: Integer; AContorno, AAutoFit, ANegrito, AItalico, ASublinhado: Boolean);
var
  Fmt, Fnt, BrushTxt, BrushShd, PenOut, Path: Pointer;
  EmSz, MinSz, OutW, ScaleX, AnchorX, AnchorY, ShdOff: Single;
  FntStyle: Integer;
  WText: WideString;
  WorkBox, MeasureBox, BoundBox, ShdBox: TGpRectF;
  Fitted, Lines: Integer;
begin
  if (Gp = nil) or (AFam = nil) or (Trim(ATexto) = '') then Exit;
  WText := WideString(ATexto);

  if fnGdipCreateStringFormat(0, 0, Fmt) <> 0 then Exit;
  try
    fnGdipSetStringFormatAlign(Fmt, AHAlign);
    fnGdipSetStringFormatLineAlign(Fmt, AVAlign);

    FntStyle := ResolverEstiloFonteGdip(AFam, ANomeFonte, ANegrito, AItalico, ASublinhado);
    ScaleX := EscalaHorizontalFonteGdip(ANomeFonte);
    if ScaleX <= 0.1 then ScaleX := 1.0;

    if AHAlign = 0 then
      AnchorX := ABox.X
    else if AHAlign = 2 then
      AnchorX := ABox.X + ABox.Width
    else
      AnchorX := ABox.X + (ABox.Width * 0.5);
    AnchorY := ABox.Y + (ABox.Height * 0.5);

    WorkBox := ABox;
    if Abs(ScaleX - 1.0) > 0.005 then
    begin
      WorkBox.Width := ABox.Width / ScaleX;
      if AHAlign = 0 then
        WorkBox.X := AnchorX
      else if AHAlign = 2 then
        WorkBox.X := AnchorX - WorkBox.Width
      else
        WorkBox.X := AnchorX - (WorkBox.Width * 0.5);
    end;

    EmSz := AEmSizeInicial;
    if EmSz < 5.0 then EmSz := 5.0;
    MinSz := Max(4.5, AEmSizeInicial * 0.45);

    if AAutoFit and Assigned(fnGdipMeasureString) then
    begin
      MeasureBox.X := WorkBox.X;
      MeasureBox.Y := WorkBox.Y;
      MeasureBox.Width := WorkBox.Width;
      MeasureBox.Height := WorkBox.Height * 4.0;
      while EmSz > MinSz do
      begin
        Fnt := nil;
        if (fnGdipCreateFont(AFam, EmSz, FntStyle, 2, Fnt) = 0) and (Fnt <> nil) then
        begin
          FillChar(BoundBox, SizeOf(BoundBox), 0);
          fnGdipMeasureString(Gp, PWideChar(WText), Length(WText), Fnt, @MeasureBox, Fmt, @BoundBox, @Fitted, @Lines);
          fnGdipDeleteFont(Fnt);
          if (BoundBox.Height <= WorkBox.Height * 1.04) and (BoundBox.Width <= WorkBox.Width * 0.98) then
            Break;
        end;
        EmSz := EmSz * 0.90;
      end;
    end;

    { Caminho vetorial com sombra suave + contorno garante nitidez estilo VAGRundschriftD }
    if Assigned(fnGdipCreatePath) and Assigned(fnGdipAddPathString) and Assigned(fnGdipFillPath) then
    begin
      if fnGdipCreatePath(0, Path) = 0 then
      try
        if fnGdipAddPathString(Path, PWideChar(WText), Length(WText), AFam, FntStyle, EmSz, @WorkBox, Fmt) = 0 then
        begin
          try
            if ASombra and Assigned(fnGdipTranslateWorldTransform) then
            begin
              ShdOff := Max(0.9, EmSz * 0.045) * Max(0.5, ADeslocSombra / 2.0);
              if Assigned(fnGdipResetWorldTransform) then fnGdipResetWorldTransform(Gp);
              fnGdipTranslateWorldTransform(Gp, AnchorX + ShdOff, AnchorY + ShdOff, 0);
              if Assigned(fnGdipScaleWorldTransform) and (Abs(ScaleX - 1.0) > 0.005) then
                fnGdipScaleWorldTransform(Gp, ScaleX, 1.0, 0);
              fnGdipTranslateWorldTransform(Gp, -AnchorX, -AnchorY, 0);
              if fnGdipCreateSolidFill(MakeARGB(ACorSombra, 165), BrushShd) = 0 then
              begin
                fnGdipFillPath(Gp, BrushShd, Path);
                fnGdipDeleteBrush(BrushShd);
              end;
            end;

            if Assigned(fnGdipResetWorldTransform) then fnGdipResetWorldTransform(Gp);
            if Assigned(fnGdipTranslateWorldTransform) and Assigned(fnGdipScaleWorldTransform) and
               (Abs(ScaleX - 1.0) > 0.005) then
            begin
              fnGdipTranslateWorldTransform(Gp, AnchorX, AnchorY, 0);
              fnGdipScaleWorldTransform(Gp, ScaleX, 1.0, 0);
              fnGdipTranslateWorldTransform(Gp, -AnchorX, -AnchorY, 0);
            end;

            if AContorno and Assigned(fnGdipDrawPath) and Assigned(fnGdipCreatePen1) then
            begin
              OutW := Max(0.9, EmSz * 0.055);
              if fnGdipCreatePen1(MakeARGB(clBlack, 155), OutW, 2, PenOut) = 0 then
              begin
                if Assigned(fnGdipSetPenLineJoin) then
                  fnGdipSetPenLineJoin(PenOut, 2);
                fnGdipDrawPath(Gp, PenOut, Path);
                fnGdipDeletePen(PenOut);
              end;
            end;

            if fnGdipCreateSolidFill(MakeARGB(ACorTexto, 255), BrushTxt) = 0 then
            begin
              fnGdipFillPath(Gp, BrushTxt, Path);
              fnGdipDeleteBrush(BrushTxt);
            end;
          finally
            if Assigned(fnGdipResetWorldTransform) then
              fnGdipResetWorldTransform(Gp);
          end;
          Exit;
        end;
      finally
        fnGdipDeletePath(Path);
      end;
    end;

    { Fallback direto com DrawString + Sombra }
    if fnGdipCreateFont(AFam, EmSz, FntStyle, 2, Fnt) = 0 then
    try
      if ASombra then
      begin
        ShdOff := Max(1.0, EmSz * 0.045) * Max(0.5, ADeslocSombra / 2.0);
        ShdBox := WorkBox;
        ShdBox.X := ShdBox.X + ShdOff;
        ShdBox.Y := ShdBox.Y + ShdOff;
        if fnGdipCreateSolidFill(MakeARGB(ACorSombra, 180), BrushShd) = 0 then
        begin
          fnGdipDrawString(Gp, PWideChar(WText), Length(WText), Fnt, @ShdBox, Fmt, BrushShd);
          fnGdipDeleteBrush(BrushShd);
        end;
      end;
      if fnGdipCreateSolidFill(MakeARGB(ACorTexto, 255), BrushTxt) = 0 then
      begin
        fnGdipDrawString(Gp, PWideChar(WText), Length(WText), Fnt, @WorkBox, Fmt, BrushTxt);
        fnGdipDeleteBrush(BrushTxt);
      end;
    finally
      fnGdipDeleteFont(Fnt);
    end;
  finally
    fnGdipDeleteStringFormat(Fmt);
  end;
end;

class procedure THinoSlideRenderer.RenderizarSlide(const APres: THinoPresentation;
  ASlideIdx0: Integer; const AEstilo: TEstiloSlideHino;
  ABitmapDestino: TBitmap; ALargura, AAltura: Integer;
  ABlackout: Boolean = False; AFundoLimpo: Boolean = False);
var
  FundoBmp: TBitmap;
  SlideObj: THinoDeckSlide;
  Gp, Fam, BrushLine: Pointer;
  CurFontReq, NomeFonteUsada: string;
  ScaleY, EmSize, LineH, LineY, PadX, PadY: Single;
  Box, TxtBox: TGpRectF;
  TxtRender: string;
  CorSlide: TColor;
  FontBasePt, I: Integer;
  L: TCamadaHino;
  PresEf: THinoPresentation;
begin
  if (ABitmapDestino = nil) or (ALargura <= 0) or (AAltura <= 0) then Exit;

  ABitmapDestino.PixelFormat := pf32bit;
  ABitmapDestino.Width := ALargura;
  ABitmapDestino.Height := AAltura;

  if ABlackout then
  begin
    ABitmapDestino.Canvas.Brush.Color := clBlack;
    ABitmapDestino.Canvas.FillRect(Rect(0, 0, ALargura, AAltura));
    Exit;
  end;

  { Medley: fundo e textos vem do hino de origem do slide }
  PresEf := APres;
  SlideObj := nil;
  if APres <> nil then
  begin
    SlideObj := APres.ObterSlide(ASlideIdx0);
    if (SlideObj <> nil) and (SlideObj.Origem <> nil) then
      PresEf := SlideObj.Origem;
  end;

  { 1. Copia bitmap do fundo cacheado em alta velocidade }
  FundoBmp := ObterBitmapFundoEscalado(PresEf, AEstilo, ALargura, AAltura);
  if FundoBmp <> nil then
    ABitmapDestino.Canvas.Draw(0, 0, FundoBmp)
  else
  begin
    ABitmapDestino.Canvas.Brush.Color := clBlack;
    ABitmapDestino.Canvas.FillRect(Rect(0, 0, ALargura, AAltura));
  end;

  if AFundoLimpo or (APres = nil) or (AEstilo = nil) then Exit;
  if (SlideObj = nil) or (SlideObj.Kind = hskBlankFinal) then Exit;

  if not GarantirGdipMotor then Exit;
  if fnGdipCreateFromHDC(ABitmapDestino.Canvas.Handle, Gp) <> 0 then Exit;
  Fam := nil;
  CurFontReq := '';
  NomeFonteUsada := '';
  try
    if Assigned(fnGdipSetSmoothingMode) then
      fnGdipSetSmoothingMode(Gp, 4);
    if Assigned(fnGdipSetTextRenderingHint) then
      fnGdipSetTextRenderingHint(Gp, 4);

    ScaleY := AAltura / 540.0; { PowerPoint 9144000x5143500 EMU equivale a 960x540 pt }

    for I := 0 to AEstilo.Camadas.Count - 1 do
    begin
      L := TCamadaHino(AEstilo.Camadas[I]);
      if not L.Visivel then Continue;
      if (L.Escopo = eshCapa) and (SlideObj.Kind <> hskCapa) then Continue;
      if (L.Escopo = eshLetras) and (SlideObj.Kind = hskCapa) then Continue;

      Box.X := ALargura * L.X;
      Box.Y := AAltura * L.Y;
      Box.Width := Max(4.0, ALargura * L.W);
      Box.Height := Max(4.0, AAltura * L.H);

      if L.Tipo = tchLinhaHorizontal then
      begin
        if Assigned(fnGdipCreateSolidFill) and Assigned(fnGdipFillRectangle) then
        begin
          LineH := Max(1.5, Min(Box.Height, Max(2.0, AAltura * 0.004)));
          LineY := Box.Y + ((Box.Height - LineH) * 0.5);
          if fnGdipCreateSolidFill(MakeARGB(L.CorTexto, 235), BrushLine) = 0 then
          begin
            fnGdipFillRectangle(Gp, BrushLine, Box.X, LineY, Box.Width, LineH);
            fnGdipDeleteBrush(BrushLine);
          end;
        end;
        Continue;
      end;

      if L.FundoAtivo or L.BordaAtiva then
        DesenharCaixaGdip(Gp, Box, L.RaioCantos * ScaleY,
          L.FundoAtivo, L.CorFundo, 215,
          L.BordaAtiva, L.CorBorda, L.EspessuraBorda * ScaleY);

      if L.Tipo = tchCaixaMoldura then Continue;

      TxtRender := AEstilo.ResolverTextoCamada(L, PresEf, SlideObj);
      if Trim(TxtRender) = '' then Continue;

      if not SameText(L.FonteNome + '|' + L.FonteFallback, CurFontReq) or (Fam = nil) then
      begin
        if (Fam <> nil) and Assigned(fnGdipDeleteFontFamily) then
        begin
          fnGdipDeleteFontFamily(Fam);
          Fam := nil;
        end;
        CurFontReq := L.FonteNome + '|' + L.FonteFallback;
        if not AbrirFontFamilyGdip(L.FonteNome, L.FonteFallback, Fam, NomeFonteUsada) then
          Fam := nil;
      end;
      if Fam = nil then Continue;

      if SlideObj.Kind = hskCoro then
        CorSlide := L.CorCoro
      else
        CorSlide := L.CorTexto;

      FontBasePt := L.FonteTamanho;
      if AEstilo.RespectFontePPTX and SameText(L.ID, 'CORPO_LETRA') and
         (L.FonteTamanho = 32) and
         (SlideObj.FonteSugeridaPt >= 20) and (SlideObj.FonteSugeridaPt <= 48) then
        FontBasePt := SlideObj.FonteSugeridaPt;

      TxtBox := Box;
      if L.FundoAtivo or L.BordaAtiva then
      begin
        PadX := Max(4.0, Box.Width * 0.025);
        PadY := Max(3.0, Box.Height * 0.04);
        TxtBox.X := Box.X + PadX;
        TxtBox.Y := Box.Y + PadY;
        TxtBox.Width := Max(8.0, Box.Width - (PadX * 2.0));
        TxtBox.Height := Max(8.0, Box.Height - (PadY * 2.0));
      end;

      EmSize := (FontBasePt * 1.333) * ScaleY;
      DesenharTextoGdipAjustado(Gp, Fam, NomeFonteUsada, TxtRender, TxtBox, EmSize,
        CorSlide, L.AlinhamentoH, L.AlinhamentoV,
        L.SombraAtiva, L.CorSombra, L.DeslocamentoSombra,
        L.ContornoAtivo, L.AutoAjustarFonte, L.Negrito, L.Italico, L.Sublinhado);
    end;
  finally
    if (Fam <> nil) and Assigned(fnGdipDeleteFontFamily) then
      fnGdipDeleteFontFamily(Fam);
    fnGdipDeleteGraphics(Gp);
  end;
end;

initialization

finalization
  G_GdipFinalized := True;
  ResetEstiloSlideHinoGlobalCache;
  THinoSlideRenderer.LimparCacheFundo;
  if G_LoadedFonts <> nil then
  begin
    while G_LoadedFonts.Count > 0 do
    begin
      if not SameText(ExtractFileName(G_LoadedFonts[0]), 'Inter-Variable.ttf') then
        RemoveFontResourceExA(PAnsiChar(G_LoadedFonts[0]), FR_PRIVATE, nil);
      G_LoadedFonts.Delete(0);
    end;
    FreeAndNil(G_LoadedFonts);
  end;
  G_InstFontColl := nil;
  if (G_PrivFontColl <> nil) and Assigned(fnGdipDeletePrivateFontCollection) then
  try
    fnGdipDeletePrivateFontCollection(G_PrivFontColl);
  except
  end;
  G_PrivFontColl := nil;
  if G_GdipReady and Assigned(fnGdiplusShutdown) and (G_GdipToken <> 0) then
  try
    fnGdiplusShutdown(G_GdipToken);
  except
  end;
  G_GdipToken := 0;
  G_GdipReady := False;
  if G_GdipLib <> 0 then
  begin
    FreeLibrary(G_GdipLib);
    G_GdipLib := 0;
  end;

end.
