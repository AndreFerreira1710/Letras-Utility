unit uLetraWebProvedores;

{ Pesquisa de letras de hinos na internet: rede, leitura de JSON/HTML e um
  "provedor" por site. Cada provedor sabe pesquisar no seu site e/ou obter a
  letra de um item. O form uFormBuscaLetraWeb so cuida da tela e das threads.

  Para incluir um site: criar uma classe derivada de TProvedorLetra e
  registra-la em RegistrarProvedores (a ordem do registro e a ordem de
  pesquisa e de tentativa da letra). }

interface

uses
  Windows, SysUtils, Classes, WinInet, StrUtils;

type
  TTipoResultadoWeb = (trWeb, trAcervo, trSugestao);

  { Outro site onde o mesmo hino foi encontrado (I3: um item, varias fontes). }
  TFonteAlternativa = record
    ProvedorId: string;
    Nome: string;
    Url: string;
    ArtistaSlug: string;
    MusicaSlug: string;
  end;

  TResultadoLetraWeb = record
    Id: Integer;
    Tipo: TTipoResultadoWeb;
    Titulo: string;
    Autor: string;
    ArtistaSlug: string;
    MusicaSlug: string;
    UrlCompleta: string;
    FonteBadge: string;
    ProvedorId: string;
    LetraBruta: string;
    LetraFormatada: string;
    FonteLetra: string;
    EstrofesReconstruidas: Boolean;
    SemLetra: Boolean;
    Carregando: Boolean;
    { Ordem em que o site devolveu o item (0 = primeiro): sinal de relevancia }
    PosicaoFonte: Integer;
    Pontuacao: Integer;
    Fontes: array of TFonteAlternativa;
    IdHinoLocal: Integer;
    TermoSugerido: string;
  end;

  { Devolve True quando a busca deve ser interrompida (form fechado, nova busca). }
  TFuncaoParar = function: Boolean of object;

  TListaResultadosWeb = class
  public
    Items: array of TResultadoLetraWeb;
    { Junta o mesmo hino (ver MesmoHino) num item so, com varias fontes. }
    procedure Adicionar(const AItem: TResultadoLetraWeb);
    function Count: Integer;
  end;

  { Um hinario conhecido (I1): como aparece no termo e no nome do artista. }
  THinarioConhecido = record
    Id: string;
    Nome: string;
    NomeBusca: string;
    ChavesArtista: string;   { chaves normalizadas separadas por '|' }
  end;

  { Termo interpretado (I1). }
  TConsultaHino = record
    Original: string;
    TermoLimpo: string;        { sem hinario, numero e "hino" }
    Numero: Integer;           { numero do hino, 0 = nenhum }
    HinarioIdx: Integer;       { indice em HinarioConhecido, -1 = nenhum }
    PareceHino: Boolean;       { tinha "hino", numero ou hinario }
    EhTrecho: Boolean;         { frase longa: provavelmente trecho da letra }
  end;

  { qlOriginal: letra com as quebras de linha e estrofes do site.
    qlAchatada: letra sem quebras (estrofes reconstruidas por heuristica). }
  TQualidadeLetra = (qlOriginal, qlAchatada);

  TProvedorLetra = class
  public
    function Id: string; virtual; abstract;
    function Nome: string; virtual; abstract;
    function Qualidade: TQualidadeLetra; virtual;
    { True se o site tem pesquisa propria (aparece na lista de resultados). }
    function FazPesquisa: Boolean; virtual;
    { True se o titulo dos hinos no site traz o numero ("Grandioso Es Tu - 526"),
      entao da para pesquisar por "harpa crista 526". }
    function IndexaNumeroHino: Boolean; virtual;
    { Peso de confianca do site no ranking (I2). }
    function PesoConfianca: Integer; virtual;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); virtual;
    { Letra de um item que este provedor trouxe na pesquisa. }
    function LetraDoProprioItem(const AItem: TResultadoLetraWeb): string; virtual;
    { Letra pelo endereco "artista/musica" no padrao do letras.mus.br. }
    function LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string; virtual;
    { Letra do mesmo hino pesquisado por titulo e artista; so devolve se ambos conferirem. }
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; virtual;
  end;

type
  { R1: leitor de JSON. Aceita qualquer formatacao (espacos, quebras), null,
    numeros, campos em qualquer ordem e JSONP ("callback(...)", usado pelo
    indice do letras.mus.br). Os textos ja saem em Windows-1252 (R2: o UTF-8
    e convertido uma unica vez, aqui).
    Os metodos de leitura aceitam objeto nil (campo ausente) e devolvem vazio,
    entao J.Caminho('response.docs').Item(0).Texto('txt') nunca da erro. }
  TJsonTipo = (jtNulo, jtTexto, jtNumero, jtLogico, jtObjeto, jtLista);

  TJsonValor = class
  private
    FTipo: TJsonTipo;
    FValor: string;
    FFilhos: TStringList;   { nomes dos campos; Objects = TJsonValor }
  public
    constructor Create(ATipo: TJsonTipo; const AValor: string = '');
    destructor Destroy; override;
    procedure AdicionarFilho(const ANome: string; AValor: TJsonValor);
    function Tipo: TJsonTipo;
    function EhObjeto: Boolean;
    function EhLista: Boolean;
    function Count: Integer;
    function Item(AIndex: Integer): TJsonValor;
    function Campo(const ANome: string): TJsonValor;
    { Caminho com pontos: 'response.docs' ou 'response.sections.0.hits' }
    function Caminho(const ACaminho: string): TJsonValor;
    { Texto do proprio valor (numeros e true/false viram texto; null = '') }
    function Texto: string; overload;
    { Texto de um campo, sem espacos nas pontas }
    function Texto(const ANome: string): string; overload;
    function Logico(const ANome: string): Boolean;
  end;

  { R3: nos testes, troca a internet por arquivos gravados (fixtures). }
  TFuncaoBaixarTeste = function(const AUrl: string; out AStatus: Integer): string;

{ R1/R3: JSON e download }
function LerJson(const AConteudoUtf8: string): TJsonValor;
function BaixarJson(const AUrl: string): TJsonValor;
procedure DefinirBaixadorParaTestes(AFuncao: TFuncaoBaixarTeste);

{ I1: interpretacao do termo }
function InterpretarConsulta(const ATermo: string): TConsultaHino;
{ Termo a mandar para um provedor; '' = esse provedor nao ajuda nessa consulta. }
function TermoParaProvedor(const AConsulta: TConsultaHino; AProv: TProvedorLetra): string;
function HinarioConhecidoCount: Integer;
function HinarioConhecido(AIndex: Integer): THinarioConhecido;
function ArtistaEhDoHinario(const AArtista: string; AHinarioIdx: Integer): Boolean;
function ArtistaEhHinarioConhecido(const AArtista: string): Boolean;
function NumeroHinoDoTitulo(const ATitulo: string): Integer;

{ I3: mesmo hino vindo de fontes diferentes }
function MesmoHino(const A, B: TResultadoLetraWeb): Boolean;
procedure MesclarHino(var ADestino: TResultadoLetraWeb; const AOrigem: TResultadoLetraWeb);
procedure AdicionarFonteAlternativa(var AItem: TResultadoLetraWeb; const AProvedorId,
  ANome, AUrl, AArtistaSlug, AMusicaSlug: string);

{ I2: pontuacao de relevancia. AFavoritos: Nome=chave do artista, Value=vezes usado. }
function PontuarItem(const AItem: TResultadoLetraWeb; const AConsulta: TConsultaHino;
  AFavoritos: TStrings): Integer;
function ChaveArtistaFavorito(const AArtista: string): string;

{ I8: termos alternativos quando a pesquisa nao acha nada }
procedure GerarSugestoesDeBusca(const AConsulta: TConsultaHino; ASugestoes: TStrings);

{ I6: cache em disco das letras ja baixadas (30 dias) }
function LerCacheLetra(const APasta: string; const AItem: TResultadoLetraWeb;
  out ALetra, AFonte: string; out AReconstruida: Boolean): Boolean;
procedure GravarCacheLetra(const APasta: string; const AItem: TResultadoLetraWeb;
  const ALetra, AFonte: string; AReconstruida: Boolean);

function ProvedoresLetraCount: Integer;
function ProvedorLetra(AIndex: Integer): TProvedorLetra;
function ProvedorLetraPorId(const AId: string): TProvedorLetra;

{ Codigo HTTP da ultima requisicao feita pela thread atual (0 = sem conexao). }
function UltimoStatusHttp: Integer;
procedure LogBuscaWeb(const AMsg: string);

function UrlEncodeUTF8(const S: string): string;
function DecodificarUTF8Seguro(const S: string): string;
function TituloSemNumeroHino(const ATitulo: string): string;
function TitulosCompativeis(const ATituloA, ATituloB: string): Boolean;
function ChaveComparacaoTitulo(const ATitulo: string): string;
function ChaveComparacaoArtista(const AArtista: string): string;
function ArtistasCompativeis(const AArtistaItem, AArtistaFonte: string): Boolean;
procedure MontarSlugsMusicaCandidatos(const AMusicaSlug, ATitulo: string; ALista: TStrings);
procedure MontarSlugsArtistaCandidatos(const AArtistaSlug: string; ALista: TStrings);

implementation

uses uTextoUtils;

function DevoParar(AParar: TFuncaoParar): Boolean;
begin
  Result := Assigned(AParar) and AParar;
end;

{ ============================================================================
  Codificacao UTF-8 / JSON / HTML para Windows-1252 (Delphi 7)
  ============================================================================ }

function UrlEncodeUTF8(const S: string): string;
var
  UTF8Str: UTF8String;
  I: Integer;
  B: Byte;
begin
  Result := '';
  UTF8Str := AnsiToUtf8(S);
  for I := 1 to Length(UTF8Str) do
  begin
    B := Byte(UTF8Str[I]);
    if Chr(B) in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.'] then
      Result := Result + Chr(B)
    else if Chr(B) = ' ' then
      Result := Result + '%20'
    else
      Result := Result + '%' + IntToHex(B, 2);
  end;
end;

{ ============================================================================
  R2: conversao unica de texto Unicode para Windows-1252
  ============================================================================ }

function FoldStringWApi(dwMapFlags: DWORD; lpSrcStr: PWideChar; cchSrc: Integer;
  lpDestStr: PWideChar; cchDest: Integer): Integer; stdcall;
  external kernel32 name 'FoldStringW';

const
  MAP_PRECOMPOSED_FLAG = $00000020;

{ Texto Unicode -> Windows-1252, preparando o texto antes:
  - espacos Unicode (U+2005, U+205F, nbsp...) viram espaco comum; sem isso
    viram '?' no 1252 (o Genius usa muito);
  - caracteres de largura zero e emojis (fora do 1252) somem;
  - aspas e travessoes tipograficos viram ' " e -, reticencias viram "...";
  - acentos decompostos ("E" + acento combinante) sao recompostos. }
function WideParaAnsiLimpo(const WS: WideString): string;
var
  WLimpa, WComposta: WideString;
  I, N, AnsiLen: Integer;

  procedure Emitir(W: WideChar);
  begin
    if N >= Length(WLimpa) then
      SetLength(WLimpa, Length(WLimpa) * 2 + 16);
    Inc(N);
    WLimpa[N] := W;
  end;

begin
  Result := '';
  if WS = '' then Exit;
  SetLength(WLimpa, Length(WS) + 16);
  N := 0;
  for I := 1 to Length(WS) do
    case Ord(WS[I]) of
      $00A0, $2000..$200A, $202F, $205F, $3000:
        Emitir(' ');
      $200B..$200D, $2060, $FEFF, $D800..$DFFF:
        ; { largura zero e emojis (pares substitutos): descarta }
      $2018, $2019, $201A, $2032:
        Emitir('''');
      $201C, $201D, $201E, $00AB, $00BB:
        Emitir('"');
      $2013, $2014, $2212:
        Emitir('-');
      $2026:
        begin
          Emitir('.');
          Emitir('.');
          Emitir('.');
        end;
    else
      Emitir(WS[I]);
    end;
  if N = 0 then Exit;
  SetLength(WLimpa, N);

  I := FoldStringWApi(MAP_PRECOMPOSED_FLAG, PWideChar(WLimpa), N, nil, 0);
  if I > 0 then
  begin
    SetLength(WComposta, I);
    if FoldStringWApi(MAP_PRECOMPOSED_FLAG, PWideChar(WLimpa), N, PWideChar(WComposta), I) > 0 then
      WLimpa := WComposta;
  end;

  AnsiLen := WideCharToMultiByte(1252, 0, PWideChar(WLimpa), Length(WLimpa), nil, 0, nil, nil);
  if AnsiLen <= 0 then Exit;
  SetLength(Result, AnsiLen);
  WideCharToMultiByte(1252, 0, PWideChar(WLimpa), Length(WLimpa), PChar(Result), AnsiLen, nil, nil);
end;

{ Bytes UTF-8 (como chegam da internet) -> Windows-1252. Usar UMA vez por texto:
  o resultado ja e 1252 e nao deve ser convertido de novo. }
function DecodificarUTF8Seguro(const S: string): string;
begin
  if S = '' then
    Result := ''
  else
    Result := WideParaAnsiLimpo(DecodificarUTF8ParaWide(S));
end;

{ Um caractere Unicode (entidade HTML &#nnn;) -> Windows-1252 }
function ConverterCodePointParaAnsi(ACodePoint: Integer): string;
var
  W: WideString;
begin
  Result := '';
  if (ACodePoint < 0) or (ACodePoint > $FFFF) then Exit;
  if (ACodePoint < 32) and not (ACodePoint in [9, 10, 13]) then Exit;
  SetLength(W, 1);
  W[1] := WideChar(ACodePoint);
  Result := WideParaAnsiLimpo(W);
end;

{ ============================================================================
  R1: leitor de JSON
  ============================================================================ }

type
  EJsonInvalido = class(Exception);

  TLeitorJson = class
  private
    FS: string;
    FP: Integer;
    FL: Integer;
    FProfundidade: Integer;
    procedure Erro(const AMsg: string);
    procedure PularEspacos;
    function LerTexto: string;
    function LerLiteral: TJsonValor;
    function LerObjeto: TJsonValor;
    function LerLista: TJsonValor;
    function LerValor: TJsonValor;
  public
    function Ler(const AConteudo: string): TJsonValor;
  end;

const
  PROFUNDIDADE_MAXIMA_JSON = 64;

constructor TJsonValor.Create(ATipo: TJsonTipo; const AValor: string);
begin
  inherited Create;
  FTipo := ATipo;
  FValor := AValor;
  if ATipo in [jtObjeto, jtLista] then
  begin
    FFilhos := TStringList.Create;
    FFilhos.CaseSensitive := True;
  end;
end;

destructor TJsonValor.Destroy;
var
  I: Integer;
begin
  if FFilhos <> nil then
  begin
    for I := 0 to FFilhos.Count - 1 do
      FFilhos.Objects[I].Free;
    FFilhos.Free;
  end;
  inherited;
end;

procedure TJsonValor.AdicionarFilho(const ANome: string; AValor: TJsonValor);
begin
  if FFilhos <> nil then
    FFilhos.AddObject(ANome, AValor)
  else
    AValor.Free;
end;

function TJsonValor.Tipo: TJsonTipo;
begin
  if Self = nil then
    Result := jtNulo
  else
    Result := FTipo;
end;

function TJsonValor.EhObjeto: Boolean;
begin
  Result := (Self <> nil) and (FTipo = jtObjeto);
end;

function TJsonValor.EhLista: Boolean;
begin
  Result := (Self <> nil) and (FTipo = jtLista);
end;

function TJsonValor.Count: Integer;
begin
  if (Self = nil) or (FFilhos = nil) then
    Result := 0
  else
    Result := FFilhos.Count;
end;

function TJsonValor.Item(AIndex: Integer): TJsonValor;
begin
  if (AIndex >= 0) and (AIndex < Count) then
    Result := TJsonValor(FFilhos.Objects[AIndex])
  else
    Result := nil;
end;

function TJsonValor.Campo(const ANome: string): TJsonValor;
var
  I: Integer;
begin
  Result := nil;
  if not EhObjeto then Exit;
  I := FFilhos.IndexOf(ANome);
  if I >= 0 then
    Result := TJsonValor(FFilhos.Objects[I]);
end;

function TJsonValor.Caminho(const ACaminho: string): TJsonValor;
var
  Resto, Parte: string;
  P: Integer;
begin
  Result := Self;
  Resto := ACaminho;
  while (Result <> nil) and (Resto <> '') do
  begin
    P := Pos('.', Resto);
    if P > 0 then
    begin
      Parte := Copy(Resto, 1, P - 1);
      Delete(Resto, 1, P);
    end
    else
    begin
      Parte := Resto;
      Resto := '';
    end;
    if Result.EhLista then
      Result := Result.Item(StrToIntDef(Parte, -1))
    else
      Result := Result.Campo(Parte);
  end;
end;

function TJsonValor.Texto: string;
begin
  if (Self <> nil) and (FTipo in [jtTexto, jtNumero, jtLogico]) then
    Result := FValor
  else
    Result := '';
end;

function TJsonValor.Texto(const ANome: string): string;
begin
  Result := Trim(Campo(ANome).Texto);
end;

function TJsonValor.Logico(const ANome: string): Boolean;
var
  V: TJsonValor;
begin
  V := Campo(ANome);
  Result := (V <> nil) and (V.FTipo = jtLogico) and (V.FValor = 'true');
end;

procedure TLeitorJson.Erro(const AMsg: string);
begin
  raise EJsonInvalido.CreateFmt('%s (posicao %d)', [AMsg, FP]);
end;

procedure TLeitorJson.PularEspacos;
begin
  while (FP <= FL) and (FS[FP] in [' ', #9, #10, #13]) do
    Inc(FP);
end;

{ FS[FP] = '"'. Le ate a aspa de fechamento. Trechos sem escape sao bytes
  UTF-8; escapes \uXXXX ja sao Unicode (pares substitutos inclusive). Tudo vai
  para um WideString e e convertido para 1252 uma vez, no fim. }
function TLeitorJson.LerTexto: string;
var
  Buf: WideString;
  N, Inicio, Codigo: Integer;
  Hex: string;

  procedure Emitir(W: WideChar);
  begin
    if N >= Length(Buf) then
      SetLength(Buf, Length(Buf) * 2 + 64);
    Inc(N);
    Buf[N] := W;
  end;

  procedure DespejarBytes(AAte: Integer);
  var
    Seg: WideString;
    K: Integer;
  begin
    if AAte <= Inicio then Exit;
    Seg := DecodificarUTF8ParaWide(Copy(FS, Inicio, AAte - Inicio));
    for K := 1 to Length(Seg) do
      Emitir(Seg[K]);
  end;

begin
  Inc(FP);
  SetLength(Buf, 64);
  N := 0;
  Inicio := FP;
  while True do
  begin
    if FP > FL then
      Erro('texto sem aspa de fechamento');
    if FS[FP] = '"' then
    begin
      DespejarBytes(FP);
      Inc(FP);
      Break;
    end
    else if FS[FP] = '\' then
    begin
      DespejarBytes(FP);
      Inc(FP);
      if FP > FL then
        Erro('escape incompleto');
      case FS[FP] of
        'n':
          begin
            Emitir(#13);
            Emitir(#10);
          end;
        'r', 'b', 'f':
          ;
        't':
          Emitir(' ');
        'u':
          begin
            Hex := Copy(FS, FP + 1, 4);
            Codigo := StrToIntDef('$' + Hex, -1);
            if (Length(Hex) < 4) or (Codigo < 0) then
              Erro('escape \u invalido');
            Emitir(WideChar(Codigo));
            Inc(FP, 4);
          end;
      else
        Emitir(WideChar(Ord(FS[FP])));   { \" \\ \/ }
      end;
      Inc(FP);
      Inicio := FP;
    end
    else
      Inc(FP);
  end;
  SetLength(Buf, N);
  Result := WideParaAnsiLimpo(Buf);
end;

function TLeitorJson.LerLiteral: TJsonValor;
var
  Inicio: Integer;
  Lit: string;
begin
  Inicio := FP;
  while (FP <= FL) and (FS[FP] in ['a'..'z', 'A'..'Z', '0'..'9', '-', '+', '.']) do
    Inc(FP);
  Lit := Copy(FS, Inicio, FP - Inicio);
  if Lit = '' then
    Erro('valor esperado');
  if Lit = 'null' then
    Result := TJsonValor.Create(jtNulo)
  else if (Lit = 'true') or (Lit = 'false') then
    Result := TJsonValor.Create(jtLogico, Lit)
  else if Lit[1] in ['-', '0'..'9'] then
    Result := TJsonValor.Create(jtNumero, Lit)
  else
  begin
    Erro('valor desconhecido "' + Lit + '"');
    Result := nil;
  end;
end;

function TLeitorJson.LerObjeto: TJsonValor;
var
  Nome: string;
begin
  Inc(FProfundidade);
  if FProfundidade > PROFUNDIDADE_MAXIMA_JSON then
    Erro('JSON aninhado demais');
  Result := TJsonValor.Create(jtObjeto);
  try
    Inc(FP);
    PularEspacos;
    if (FP <= FL) and (FS[FP] = '}') then
      Inc(FP)
    else
      while True do
      begin
        PularEspacos;
        if (FP > FL) or (FS[FP] <> '"') then
          Erro('nome de campo esperado');
        Nome := LerTexto;
        PularEspacos;
        if (FP > FL) or (FS[FP] <> ':') then
          Erro('":" esperado');
        Inc(FP);
        Result.AdicionarFilho(Nome, LerValor);
        PularEspacos;
        if FP > FL then
          Erro('objeto sem "}"');
        if FS[FP] = '}' then
        begin
          Inc(FP);
          Break;
        end;
        if FS[FP] <> ',' then
          Erro('"," ou "}" esperado');
        Inc(FP);
        PularEspacos;
        { tolera virgula sobrando antes do fecha-chaves }
        if (FP <= FL) and (FS[FP] = '}') then
        begin
          Inc(FP);
          Break;
        end;
      end;
  except
    Result.Free;
    raise;
  end;
  Dec(FProfundidade);
end;

function TLeitorJson.LerLista: TJsonValor;
begin
  Inc(FProfundidade);
  if FProfundidade > PROFUNDIDADE_MAXIMA_JSON then
    Erro('JSON aninhado demais');
  Result := TJsonValor.Create(jtLista);
  try
    Inc(FP);
    PularEspacos;
    if (FP <= FL) and (FS[FP] = ']') then
      Inc(FP)
    else
      while True do
      begin
        Result.AdicionarFilho('', LerValor);
        PularEspacos;
        if FP > FL then
          Erro('lista sem "]"');
        if FS[FP] = ']' then
        begin
          Inc(FP);
          Break;
        end;
        if FS[FP] <> ',' then
          Erro('"," ou "]" esperado');
        Inc(FP);
        PularEspacos;
        if (FP <= FL) and (FS[FP] = ']') then
        begin
          Inc(FP);
          Break;
        end;
      end;
  except
    Result.Free;
    raise;
  end;
  Dec(FProfundidade);
end;

function TLeitorJson.LerValor: TJsonValor;
begin
  PularEspacos;
  if FP > FL then
    Erro('fim inesperado');
  case FS[FP] of
    '{': Result := LerObjeto;
    '[': Result := LerLista;
    '"': Result := TJsonValor.Create(jtTexto, LerTexto);
  else
    Result := LerLiteral;
  end;
end;

function TLeitorJson.Ler(const AConteudo: string): TJsonValor;
var
  I: Integer;
begin
  FS := AConteudo;
  FL := Length(FS);
  FP := 1;
  FProfundidade := 0;
  if Copy(FS, 1, 3) = #$EF#$BB#$BF then
    FP := 4;
  PularEspacos;
  { JSONP: "nome(" ou "(" antes do JSON; o que vem depois do valor e ignorado }
  if (FP <= FL) and not (FS[FP] in ['{', '[']) then
  begin
    I := FP;
    while (I <= FL) and (FS[I] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '$', '.']) do
      Inc(I);
    while (I <= FL) and (FS[I] in [' ', #9, #10, #13]) do
      Inc(I);
    if (I <= FL) and (FS[I] = '(') then
      FP := I + 1;
  end;
  Result := LerValor;
end;

{ Le o JSON (bytes UTF-8). Devolve nil se estiver vazio ou invalido; nunca
  levanta excecao. Quem recebe o objeto deve libera-lo (Free aceita nil). }
function LerJson(const AConteudoUtf8: string): TJsonValor;
var
  Leitor: TLeitorJson;
begin
  Result := nil;
  if Trim(AConteudoUtf8) = '' then Exit;
  Leitor := TLeitorJson.Create;
  try
    try
      Result := Leitor.Ler(AConteudoUtf8);
    except
      on E: Exception do
      begin
        Result := nil;
        LogBuscaWeb('JSON invalido: ' + E.Message);
      end;
    end;
  finally
    Leitor.Free;
  end;
end;

function LimparTagsEEntidadesHTML(const S: string): string;
var
  T, NumEnt: string;
  I, P1, P2, CodeVal, NextPos: Integer;
  InTag: Boolean;
begin
  T := StringReplace(S, '<br/>', #13#10, [rfReplaceAll, rfIgnoreCase]);
  T := StringReplace(T, '<br />', #13#10, [rfReplaceAll, rfIgnoreCase]);
  T := StringReplace(T, '<br>', #13#10, [rfReplaceAll, rfIgnoreCase]);
  T := StringReplace(T, '</p>', #13#10#13#10, [rfReplaceAll, rfIgnoreCase]);
  T := StringReplace(T, '<p>', '', [rfReplaceAll, rfIgnoreCase]);

  Result := '';
  InTag := False;
  for I := 1 to Length(T) do
  begin
    if T[I] = '<' then
      InTag := True
    else if T[I] = '>' then
      InTag := False
    else if not InTag then
      Result := Result + T[I];
  end;

  { Entidades nomeadas comuns em Portugues }
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&#39;', '''', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&nbsp;', ' ', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&ldquo;', '"', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&rdquo;', '"', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&lsquo;', '''', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&rsquo;', '''', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&ndash;', '-', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&mdash;', '-', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&aacute;', #225, [rfReplaceAll]);
  Result := StringReplace(Result, '&Aacute;', #193, [rfReplaceAll]);
  Result := StringReplace(Result, '&agrave;', #224, [rfReplaceAll]);
  Result := StringReplace(Result, '&Agrave;', #192, [rfReplaceAll]);
  Result := StringReplace(Result, '&acirc;', #226, [rfReplaceAll]);
  Result := StringReplace(Result, '&Acirc;', #194, [rfReplaceAll]);
  Result := StringReplace(Result, '&atilde;', #227, [rfReplaceAll]);
  Result := StringReplace(Result, '&Atilde;', #195, [rfReplaceAll]);
  Result := StringReplace(Result, '&eacute;', #233, [rfReplaceAll]);
  Result := StringReplace(Result, '&Eacute;', #201, [rfReplaceAll]);
  Result := StringReplace(Result, '&ecirc;', #234, [rfReplaceAll]);
  Result := StringReplace(Result, '&Ecirc;', #202, [rfReplaceAll]);
  Result := StringReplace(Result, '&iacute;', #237, [rfReplaceAll]);
  Result := StringReplace(Result, '&Iacute;', #205, [rfReplaceAll]);
  Result := StringReplace(Result, '&oacute;', #243, [rfReplaceAll]);
  Result := StringReplace(Result, '&Oacute;', #211, [rfReplaceAll]);
  Result := StringReplace(Result, '&ocirc;', #244, [rfReplaceAll]);
  Result := StringReplace(Result, '&Ocirc;', #212, [rfReplaceAll]);
  Result := StringReplace(Result, '&otilde;', #245, [rfReplaceAll]);
  Result := StringReplace(Result, '&Otilde;', #213, [rfReplaceAll]);
  Result := StringReplace(Result, '&uacute;', #250, [rfReplaceAll]);
  Result := StringReplace(Result, '&Uacute;', #218, [rfReplaceAll]);
  Result := StringReplace(Result, '&ccedil;', #231, [rfReplaceAll]);
  Result := StringReplace(Result, '&Ccedil;', #199, [rfReplaceAll]);
  Result := StringReplace(Result, '&ordf;', #170, [rfReplaceAll]);
  Result := StringReplace(Result, '&ordm;', #186, [rfReplaceAll]);

  { Entidades numericas decimais/hexadecimais como &#225; ou &#xE1; }
  P1 := Pos('&#', Result);
  while P1 > 0 do
  begin
    P2 := Pos(';', Copy(Result, P1, 12));
    if P2 > 2 then
    begin
      NumEnt := Copy(Result, P1 + 2, P2 - 3);
      if (NumEnt <> '') and (UpCase(NumEnt[1]) = 'X') then
        CodeVal := StrToIntDef('$' + Copy(NumEnt, 2, MaxInt), -1)
      else
        CodeVal := StrToIntDef(NumEnt, -1);
      if CodeVal > 0 then
      begin
        Delete(Result, P1, P2);
        Insert(ConverterCodePointParaAnsi(CodeVal), Result, P1);
      end;
    end;
    NextPos := Pos('&#', Copy(Result, P1 + 2, MaxInt));
    if NextPos > 0 then
      P1 := P1 + 1 + NextPos
    else
      P1 := 0;
  end;

end;

{ ============================================================================
  Rede, comparacao de titulos e slugs
  ============================================================================ }

{ Ultimo codigo HTTP obtido pela thread atual (0 = sem conexao / timeout).
  threadvar: cada thread de busca enxerga apenas o proprio valor. }
threadvar
  GUltimoStatusHttp: Integer;

procedure LogBuscaWeb(const AMsg: string);
begin
  OutputDebugString(PChar('[BuscaLetraWeb] ' + AMsg));
end;

function TextoSemAcentoMaiusc(const S: string): string;
begin
  Result := AnsiUpperCase(RemoverAcentos(S));
end;

{ Remove numero do hino e separadores no inicio/fim do titulo:
  "Grandioso Es Tu - 526" / "378 - Grandioso Es Tu" / "Hino 4 - X" -> "Grandioso Es Tu" }
function TituloSemNumeroHino(const ATitulo: string): string;
var
  Tokens: TStringList;
  S, Tk: string;
  P: Integer;

  function TokenDescartavel(const T: string): Boolean;
  var
    U: string;
    K: Integer;
  begin
    U := TextoSemAcentoMaiusc(T);
    while (U <> '') and (U[Length(U)] in ['.', ':', ',', ')', '-', #150, #151]) do
      Delete(U, Length(U), 1);
    while (U <> '') and (U[1] in ['(', '#', '-', #150, #151]) do
      Delete(U, 1, 1);
    Result := (U = '') or (U = 'HINO') or (U = 'N'#186) or (U = 'N'#176);
    if not Result then
    begin
      Result := True;
      for K := 1 to Length(U) do
        if not (U[K] in ['0'..'9']) then
        begin
          Result := False;
          Break;
        end;
    end;
  end;

begin
  Tokens := TStringList.Create;
  try
    S := Trim(ATitulo);
    while S <> '' do
    begin
      P := Pos(' ', S);
      if P > 0 then
      begin
        Tk := Copy(S, 1, P - 1);
        Delete(S, 1, P);
        S := TrimLeft(S);
      end
      else
      begin
        Tk := S;
        S := '';
      end;
      if Tk <> '' then
        Tokens.Add(Tk);
    end;

    while (Tokens.Count > 0) and TokenDescartavel(Tokens[0]) do
      Tokens.Delete(0);
    while (Tokens.Count > 0) and TokenDescartavel(Tokens[Tokens.Count - 1]) do
      Tokens.Delete(Tokens.Count - 1);

    Result := '';
    for P := 0 to Tokens.Count - 1 do
    begin
      if Result <> '' then
        Result := Result + ' ';
      Result := Result + Tokens[P];
    end;
    if Result = '' then
      Result := Trim(ATitulo);
  finally
    Tokens.Free;
  end;
end;

{ Chave de comparacao: sem acento, sem numero do hino, so letras e digitos. }
function ChaveComparacaoTitulo(const ATitulo: string): string;
var
  U: string;
  I: Integer;
begin
  U := TextoSemAcentoMaiusc(TituloSemNumeroHino(ATitulo));
  Result := '';
  for I := 1 to Length(U) do
    if U[I] in ['A'..'Z', '0'..'9'] then
      Result := Result + U[I];
end;

function ChaveComparacaoArtista(const AArtista: string): string;
var
  U: string;
  I: Integer;
begin
  U := TextoSemAcentoMaiusc(AArtista);
  Result := '';
  for I := 1 to Length(U) do
    if U[I] in ['A'..'Z', '0'..'9'] then
      Result := Result + U[I];
end;

function ChavesCompativeis(const A, B: string; AMinimoContido: Integer): Boolean;
begin
  Result := False;
  if (A = '') or (B = '') then Exit;
  if A = B then
  begin
    Result := True;
    Exit;
  end;
  if (Length(A) <= Length(B)) and (Length(A) >= AMinimoContido) then
    Result := Pos(A, B) > 0
  else if (Length(B) < Length(A)) and (Length(B) >= AMinimoContido) then
    Result := Pos(B, A) > 0;
end;

{ Titulo da letra encontrada confere com o titulo do item escolhido? }
function TitulosCompativeis(const ATituloA, ATituloB: string): Boolean;
begin
  Result := ChavesCompativeis(ChaveComparacaoTitulo(ATituloA),
    ChaveComparacaoTitulo(ATituloB), 6);
end;

{ Artista confere? Se o item nao tem artista, nao ha como reprovar. }
function ArtistasCompativeis(const AArtistaItem, AArtistaFonte: string): Boolean;
begin
  if ChaveComparacaoArtista(AArtistaItem) = '' then
    Result := True
  else
    Result := ChavesCompativeis(ChaveComparacaoArtista(AArtistaItem),
      ChaveComparacaoArtista(AArtistaFonte), 4);
end;

function SlugificarTexto(const S: string): string;
var
  U: string;
  I: Integer;
begin
  U := LowerCase(RemoverAcentos(S));
  Result := '';
  for I := 1 to Length(U) do
  begin
    if U[I] in ['a'..'z', '0'..'9'] then
      Result := Result + U[I]
    else if U[I] in ['''', '`', #146] then
    begin
      { apostrofo some sem virar hifen: minh'alma -> minhalma }
    end
    else if (Result <> '') and (Result[Length(Result)] <> '-') then
      Result := Result + '-';
  end;
  while (Result <> '') and (Result[Length(Result)] = '-') do
    Delete(Result, Length(Result), 1);
end;

function SlugSoNumeros(const S: string): Boolean;
var
  I: Integer;
begin
  Result := S <> '';
  for I := 1 to Length(S) do
    if not (S[I] in ['0'..'9']) then
    begin
      Result := False;
      Exit;
    end;
end;

{ Slugs de musica a tentar nos sites que usam URL "artista/musica". }
procedure MontarSlugsMusicaCandidatos(const AMusicaSlug, ATitulo: string; ALista: TStrings);

  procedure AddSlug(const S: string);
  begin
    if (S <> '') and (not SlugSoNumeros(S)) and (ALista.IndexOf(S) < 0) then
      ALista.Add(S);
  end;

var
  S: string;
  P: Integer;
begin
  ALista.Clear;
  S := LowerCase(Trim(AMusicaSlug));
  AddSlug(S);

  { "grandioso-es-tu-2" -> "grandioso-es-tu" }
  P := LastDelimiter('-', S);
  if (P > 1) and SlugSoNumeros(Copy(S, P + 1, MaxInt)) then
    AddSlug(Copy(S, 1, P - 1));

  { "378-grandioso-es-tu" / "hino-4-grandioso-es-tu" -> "grandioso-es-tu" }
  if Copy(S, 1, 5) = 'hino-' then
    Delete(S, 1, 5);
  P := Pos('-', S);
  while (P > 1) and SlugSoNumeros(Copy(S, 1, P - 1)) do
  begin
    Delete(S, 1, P);
    P := Pos('-', S);
  end;
  AddSlug(S);

  { Slug derivado do titulo (resolve slugs numericos como "450171") }
  AddSlug(SlugificarTexto(TituloSemNumeroHino(ATitulo)));
end;

{ Artistas a tentar: o slug do letras.mus.br e, quando conhecido, o nome usado
  pelo Vagalume para o mesmo hinario. }
procedure MontarSlugsArtistaCandidatos(const AArtistaSlug: string; ALista: TStrings);
var
  S: string;
begin
  ALista.Clear;
  S := LowerCase(Trim(AArtistaSlug));
  if S = '' then Exit;
  ALista.Add(S);
  if S = 'hinario-para-culto-cristao' then
    ALista.Add('hinario-para-o-culto-cristao');
end;

{ Le um trecho de HTML de letra: quebras de linha cruas do codigo-fonte nao
  valem (so <br> e <p> contam), depois limpa tags/entidades e apara cada linha. }
function HtmlLetraParaTexto(const AHtml: string): string;
var
  T: string;
  SL: TStringList;
  I: Integer;
begin
  T := StringReplace(AHtml, #13, ' ', [rfReplaceAll]);
  T := StringReplace(T, #10, ' ', [rfReplaceAll]);
  T := StringReplace(T, #9, ' ', [rfReplaceAll]);
  T := StringReplace(T, '</p><p>', '</p>', [rfReplaceAll, rfIgnoreCase]);
  T := LimparTagsEEntidadesHTML(T);
  SL := TStringList.Create;
  try
    SL.Text := T;
    for I := 0 to SL.Count - 1 do
      SL[I] := Trim(SL[I]);
    while (SL.Count > 0) and (SL[SL.Count - 1] = '') do
      SL.Delete(SL.Count - 1);
    while (SL.Count > 0) and (SL[0] = '') do
      SL.Delete(0);
    Result := SL.Text;
  finally
    SL.Free;
  end;
  Result := Trim(Result);
end;

function TentarBaixarUmaVez(hInet: HINTERNET; const AUrl: string;
  out AStatus: Integer; out AConteudo: string): Boolean;
var
  hUrl: HINTERNET;
  Buffer: array[0..32767] of Byte;
  BytesRead, Flags, StatusCode, StatusLen, Indice: DWORD;
  MS: TMemoryStream;
  RawUTF8, Headers: string;
begin
  Result := False;
  AStatus := 0;
  AConteudo := '';

  Headers := 'Accept: application/json, text/html, */*'#13#10 +
             'Accept-Language: pt-BR,pt;q=0.9,en-US;q=0.8'#13#10;
  Flags := INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE;
  if Pos('https://', LowerCase(AUrl)) = 1 then
    Flags := Flags or INTERNET_FLAG_SECURE;

  hUrl := InternetOpenUrl(hInet, PChar(AUrl), PChar(Headers), Length(Headers), Flags, 0);
  if hUrl = nil then Exit;
  try
    StatusCode := 0;
    StatusLen := SizeOf(StatusCode);
    Indice := 0;
    if HttpQueryInfo(hUrl, HTTP_QUERY_STATUS_CODE or HTTP_QUERY_FLAG_NUMBER,
      @StatusCode, StatusLen, Indice) then
      AStatus := Integer(StatusCode)
    else
      AStatus := 200; { sem cabecalho de status (nao-HTTP): trata como sucesso }

    if AStatus <> 200 then Exit;

    MS := TMemoryStream.Create;
    try
      repeat
        BytesRead := 0;
        if not InternetReadFile(hUrl, @Buffer[0], SizeOf(Buffer), BytesRead) then
          Break;
        if BytesRead > 0 then
          MS.WriteBuffer(Buffer[0], BytesRead);
      until BytesRead = 0;
      if MS.Size > 0 then
      begin
        SetString(RawUTF8, PChar(MS.Memory), MS.Size);
        AConteudo := RawUTF8;   { R2: convertido uma vez, por quem usa }
      end;
    finally
      MS.Free;
    end;
    Result := True;
  finally
    InternetCloseHandle(hUrl);
  end;
end;

var
  GBaixadorTeste: TFuncaoBaixarTeste = nil;

procedure DefinirBaixadorParaTestes(AFuncao: TFuncaoBaixarTeste);
begin
  GBaixadorTeste := AFuncao;
end;

{ Baixa a URL e devolve os bytes como vieram (UTF-8), somente se o servidor
  responder HTTP 200. 403/404 e demais erros devolvem ''. Falha de conexao,
  timeout ou 5xx ganham uma segunda tentativa. O codigo final fica em
  GUltimoStatusHttp. }
function BaixarUrlBruta(const AUrl: string): string;
var
  hInet: HINTERNET;
  TimeoutMs: DWORD;
  Status, Tentativa: Integer;
  Conteudo: string;
begin
  Result := '';
  GUltimoStatusHttp := 0;
  if Assigned(GBaixadorTeste) then
  begin
    Result := GBaixadorTeste(AUrl, Status);
    GUltimoStatusHttp := Status;
    if Status <> 200 then
      Result := '';
    Exit;
  end;
  hInet := InternetOpen('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then
  begin
    LogBuscaWeb('InternetOpen falhou: ' + AUrl);
    Exit;
  end;
  try
    TimeoutMs := 10000;
    InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @TimeoutMs, SizeOf(TimeoutMs));
    InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @TimeoutMs, SizeOf(TimeoutMs));
    InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @TimeoutMs, SizeOf(TimeoutMs));

    for Tentativa := 1 to 2 do
    begin
      if TentarBaixarUmaVez(hInet, AUrl, Status, Conteudo) then
      begin
        GUltimoStatusHttp := Status;
        Result := Conteudo;
        Exit;
      end;
      GUltimoStatusHttp := Status;
      LogBuscaWeb(Format('HTTP %d (tentativa %d): %s', [Status, Tentativa, AUrl]));
      { So repete em falha de conexao/timeout (0) ou erro do servidor (5xx) }
      if (Status <> 0) and (Status < 500) then
        Exit;
      if Tentativa = 1 then
        Sleep(400);
    end;
  finally
    InternetCloseHandle(hInet);
  end;
end;

{ Pagina HTML ja convertida para Windows-1252 (R2: a unica conversao). }
function BaixarUrlUTF8Http(const AUrl: string): string;
begin
  Result := DecodificarUTF8Seguro(BaixarUrlBruta(AUrl));
end;

{ Resposta JSON ja lida (R1). nil se falhou; liberar com Free. }
function BaixarJson(const AUrl: string): TJsonValor;
var
  Bruto: string;
begin
  Bruto := BaixarUrlBruta(AUrl);
  if Bruto = '' then
    Result := nil
  else
    Result := LerJson(Bruto);
end;

{ ============================================================================
  Extracao de HTML
  ============================================================================ }

{ Devolve o conteudo interno de uma tag (ex.: div) aberta em APosAbertura,
  respeitando tags iguais aninhadas. AFimTag recebe a posicao logo apos o
  fechamento. Devolve '' se o fechamento nao for encontrado. }
function ExtrairTagBalanceada(const AHtml, AHtmlMinusc: string; APosAbertura: Integer;
  const ATag: string; out AFimTag: Integer): string;
var
  P, Profundidade, ProxAbre, ProxFecha, InicioInterno: Integer;
begin
  Result := '';
  AFimTag := 0;
  P := PosEx('>', AHtml, APosAbertura);
  if P = 0 then Exit;
  InicioInterno := P + 1;
  Profundidade := 1;
  P := InicioInterno;
  while Profundidade > 0 do
  begin
    ProxFecha := PosEx('</' + ATag, AHtmlMinusc, P);
    if ProxFecha = 0 then Exit;
    ProxAbre := PosEx('<' + ATag, AHtmlMinusc, P);
    if (ProxAbre > 0) and (ProxAbre < ProxFecha) then
    begin
      Inc(Profundidade);
      P := ProxAbre + 1;
    end
    else
    begin
      Dec(Profundidade);
      if Profundidade = 0 then
      begin
        Result := Copy(AHtml, InicioInterno, ProxFecha - InicioInterno);
        P := PosEx('>', AHtml, ProxFecha);
        if P > 0 then
          AFimTag := P + 1
        else
          AFimTag := Length(AHtml) + 1;
      end
      else
        P := ProxFecha + 1;
    end;
  end;
end;

{ Posicao do '<div' que contem o marcador AMarcador (ex.: um atributo). }
function InicioDaDivComMarcador(const AHtml: string; APosMarcador: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := APosMarcador downto 1 do
    if (AHtml[I] = '<') and SameText(Copy(AHtml, I, 4), '<div') then
    begin
      Result := I;
      Exit;
    end;
end;

{ Procura AMarcador (minusculo) a partir de AInicio, mas so vale ocorrencia
  dentro da tag de abertura de uma <div ...> (ignora CSS e scripts da pagina).
  Devolve a posicao do '<div', ou 0. AFimBusca recebe onde continuar. }
function AcharDivComMarcador(const AHtmlMinusc, AMarcador: string; AInicio: Integer;
  out AFimBusca: Integer): Integer;
var
  P, I: Integer;
begin
  Result := 0;
  AFimBusca := 0;
  P := PosEx(AMarcador, AHtmlMinusc, AInicio);
  while P > 0 do
  begin
    AFimBusca := P + Length(AMarcador);
    { volta ate o '<' da tag; se achar '>' antes, o marcador esta fora de tag }
    I := P - 1;
    while (I >= 1) and (AHtmlMinusc[I] <> '<') and (AHtmlMinusc[I] <> '>') do
      Dec(I);
    if (I >= 1) and (AHtmlMinusc[I] = '<') and (Copy(AHtmlMinusc, I, 4) = '<div') then
    begin
      Result := I;
      Exit;
    end;
    P := PosEx(AMarcador, AHtmlMinusc, AFimBusca);
  end;
end;

{ Marca com '*' os paragrafos inteiros em italico (<p><em>...): no site da
  Harpa e o coro. A pre-visualizacao reconhece estrofe iniciada por '*' como coro. }
function MarcarParagrafosEmItalicoComoCoro(const AHtml: string): string;
var
  P, Fim: Integer;
  Minusc: string;
begin
  Result := AHtml;
  Minusc := LowerCase(Result);
  P := Pos('<p', Minusc);
  while P > 0 do
  begin
    Fim := PosEx('>', Minusc, P);
    if Fim = 0 then Break;
    if Copy(Minusc, Fim + 1, 4) = '<em>' then
    begin
      Insert('*', Result, Fim + 1);
      Insert('*', Minusc, Fim + 1);
    end;
    P := PosEx('<p', Minusc, Fim);
  end;
end;

{ ============================================================================
  Lista de resultados
  ============================================================================ }

function TListaResultadosWeb.Count: Integer;
begin
  Result := Length(Items);
end;

procedure TListaResultadosWeb.Adicionar(const AItem: TResultadoLetraWeb);
var
  I, N: Integer;
begin
  if Trim(AItem.Titulo) = '' then Exit;
  for I := 0 to High(Items) do
    if MesmoHino(Items[I], AItem) then
    begin
      MesclarHino(Items[I], AItem);
      Exit;
    end;

  N := Length(Items);
  SetLength(Items, N + 1);
  Items[N] := AItem;
  Items[N].Titulo := Trim(AItem.Titulo);
  Items[N].Autor := Trim(AItem.Autor);
  Items[N].ArtistaSlug := Trim(AItem.ArtistaSlug);
  Items[N].MusicaSlug := Trim(AItem.MusicaSlug);
  Items[N].UrlCompleta := Trim(AItem.UrlCompleta);
  Items[N].FonteBadge := Trim(AItem.FonteBadge);
  Items[N].LetraFormatada := '';
  Items[N].FonteLetra := '';
  Items[N].EstrofesReconstruidas := False;
  Items[N].SemLetra := False;
  Items[N].Carregando := False;
  Items[N].PosicaoFonte := N;
  Items[N].Fontes := nil;
  AdicionarFonteAlternativa(Items[N], AItem.ProvedorId, AItem.FonteBadge, AItem.UrlCompleta,
    AItem.ArtistaSlug, AItem.MusicaSlug);
end;

function NovoItem(const ATitulo, AAutor, AArtSlug, AMusSlug, AUrl, AFonte,
  AProvedorId, ALetra: string): TResultadoLetraWeb;
begin
  Result.Id := 0;
  Result.Tipo := trWeb;
  Result.Carregando := False;
  Result.PosicaoFonte := 0;
  Result.Pontuacao := 0;
  Result.Fontes := nil;
  Result.IdHinoLocal := 0;
  Result.TermoSugerido := '';
  Result.Titulo := ATitulo;
  Result.Autor := AAutor;
  Result.ArtistaSlug := AArtSlug;
  Result.MusicaSlug := AMusSlug;
  Result.UrlCompleta := AUrl;
  Result.FonteBadge := AFonte;
  Result.ProvedorId := AProvedorId;
  Result.LetraBruta := ALetra;
  Result.LetraFormatada := '';
  Result.FonteLetra := '';
  Result.EstrofesReconstruidas := False;
  Result.SemLetra := False;
end;

{ Ultimo segmento nao vazio de uma URL: ".../harpa-crista/grandioso-es-tu/" -> "grandioso-es-tu" }
function UltimoSegmentoUrl(const AUrl: string): string;
var
  S: string;
  P: Integer;
begin
  S := AUrl;
  P := Pos('?', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  while (S <> '') and (S[Length(S)] = '/') do
    Delete(S, Length(S), 1);
  P := LastDelimiter('/', S);
  Result := Copy(S, P + 1, MaxInt);
end;

function TermoParaConsulta(const ATermo: string): string;
begin
  Result := StringReplace(ATermo, '-', ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '/', ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '(', ' ', [rfReplaceAll]);
  Result := StringReplace(Result, ')', ' ', [rfReplaceAll]);
  Result := Trim(Result);
end;

{ ============================================================================
  I1 - Hinarios conhecidos e interpretacao do termo
  ============================================================================ }

const
  QTD_HINARIOS = 7;
  { Id, Nome, NomeBusca, Apelidos no termo ('|'), Chaves no nome do artista ('|') }
  HINARIOS_ID: array[0..QTD_HINARIOS - 1] of string =
    ('harpa', 'ccb', 'cantor', 'hcc', 'novocantico', 'adventista', 'salmoshinos');
  HINARIOS_NOME: array[0..QTD_HINARIOS - 1] of string =
    ('Harpa Crist'#227, 'CCB - Congrega'#231#227'o Crist'#227, 'Cantor Crist'#227'o',
     'HCC - Hin'#225'rio para o Culto Crist'#227'o', 'Novo C'#226'ntico',
     'Hin'#225'rio Adventista', 'Salmos e Hinos');
  HINARIOS_BUSCA: array[0..QTD_HINARIOS - 1] of string =
    ('harpa crista', 'congregacao crista', 'cantor cristao', 'hinario para o culto cristao',
     'novo cantico', 'hinario adventista', 'salmos e hinos');
  HINARIOS_APELIDOS: array[0..QTD_HINARIOS - 1] of string =
    ('HARPA CRISTA|HARPA|HC',
     'CONGREGACAO CRISTA NO BRASIL|CONGREGACAO CRISTA|CCB',
     'CANTOR CRISTAO|CC',
     'HINARIO PARA O CULTO CRISTAO|HINARIO PARA CULTO CRISTAO|HCC',
     'HINARIO NOVO CANTICO|NOVO CANTICO|NC',
     'HINARIO ADVENTISTA|ADVENTISTA|HASD',
     'SALMOS E HINOS|SH');
  HINARIOS_CHAVES: array[0..QTD_HINARIOS - 1] of string =
    ('HARPACRISTA', 'CONGREGACAOCRISTA|CCB', 'CANTORCRISTAO',
     'HINARIOPARAOCULTOCRISTAO|HINARIOPARACULTOCRISTAO|HCC', 'NOVOCANTICO',
     'ADVENTISTA', 'SALMOSEHINOS');
  { Apelidos de 2 letras so valem com numero junto ("HC 15"), para nao
    confundir com palavras comuns. }
  APELIDOS_EXIGEM_NUMERO = '|HC|CC|NC|SH|';

function HinarioConhecidoCount: Integer;
begin
  Result := QTD_HINARIOS;
end;

function HinarioConhecido(AIndex: Integer): THinarioConhecido;
begin
  Result.Id := HINARIOS_ID[AIndex];
  Result.Nome := HINARIOS_NOME[AIndex];
  Result.NomeBusca := HINARIOS_BUSCA[AIndex];
  Result.ChavesArtista := HINARIOS_CHAVES[AIndex];
end;

{ Divide S em partes separadas por ASep (sem vazias). }
procedure DividirTexto(const S: string; ASep: Char; ALista: TStrings);
var
  T, Parte: string;
  P: Integer;
begin
  ALista.Clear;
  T := S;
  while T <> '' do
  begin
    P := Pos(ASep, T);
    if P > 0 then
    begin
      Parte := Copy(T, 1, P - 1);
      Delete(T, 1, P);
    end
    else
    begin
      Parte := T;
      T := '';
    end;
    Parte := Trim(Parte);
    if Parte <> '' then
      ALista.Add(Parte);
  end;
end;

function ArtistaEhDoHinario(const AArtista: string; AHinarioIdx: Integer): Boolean;
var
  Chave: string;
  Chaves: TStringList;
  I: Integer;
begin
  Result := False;
  if (AHinarioIdx < 0) or (AHinarioIdx >= QTD_HINARIOS) then Exit;
  Chave := ChaveComparacaoArtista(AArtista);
  if Chave = '' then Exit;
  Chaves := TStringList.Create;
  try
    DividirTexto(HINARIOS_CHAVES[AHinarioIdx], '|', Chaves);
    for I := 0 to Chaves.Count - 1 do
      if Pos(Chaves[I], Chave) > 0 then
      begin
        Result := True;
        Exit;
      end;
  finally
    Chaves.Free;
  end;
end;

function ArtistaEhHinarioConhecido(const AArtista: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to QTD_HINARIOS - 1 do
    if ArtistaEhDoHinario(AArtista, I) then
    begin
      Result := True;
      Exit;
    end;
end;

function SoDigitos(const S: string): Boolean;
var
  I: Integer;
begin
  Result := S <> '';
  for I := 1 to Length(S) do
    if not (S[I] in ['0'..'9']) then
    begin
      Result := False;
      Exit;
    end;
end;

{ Palavras do texto, normalizadas (maiusculas, sem acento, so letras e digitos)
  em ANorm e originais em AOrig, na mesma ordem. }
procedure TokenizarTermo(const ATexto: string; AOrig, ANorm: TStrings);
var
  T, Tk, U, N: string;
  I, P: Integer;
begin
  AOrig.Clear;
  ANorm.Clear;
  T := ATexto;
  for I := 1 to Length(T) do
    if T[I] in ['-', '/', ',', ';', ':', '.', '(', ')', '[', ']', '#', '"', '!', '?', #9, #13, #10, #150, #151] then
      T[I] := ' ';
  T := Trim(T);
  while T <> '' do
  begin
    P := Pos(' ', T);
    if P > 0 then
    begin
      Tk := Copy(T, 1, P - 1);
      Delete(T, 1, P);
      T := TrimLeft(T);
    end
    else
    begin
      Tk := T;
      T := '';
    end;
    U := TextoSemAcentoMaiusc(Tk);
    N := '';
    for P := 1 to Length(U) do
      if U[P] in ['A'..'Z', '0'..'9'] then
        N := N + U[P];
    if N <> '' then
    begin
      AOrig.Add(Tk);
      ANorm.Add(N);
    end;
  end;
end;

function InterpretarConsulta(const ATermo: string): TConsultaHino;
var
  Orig, Norm, Apelidos, AlTok: TStringList;
  H, A, I, K, MelhorH, MelhorPos, MelhorLen: Integer;
  TemNumero, Casou, SoLigacao: Boolean;
  U: string;
begin
  Result.Original := Trim(ATermo);
  Result.TermoLimpo := '';
  Result.Numero := 0;
  Result.HinarioIdx := -1;
  Result.PareceHino := False;
  Result.EhTrecho := False;

  Orig := TStringList.Create;
  Norm := TStringList.Create;
  Apelidos := TStringList.Create;
  AlTok := TStringList.Create;
  try
    TokenizarTermo(ATermo, Orig, Norm);

    TemNumero := False;
    for I := 0 to Norm.Count - 1 do
      if SoDigitos(Norm[I]) and (Length(Norm[I]) <= 4) then
        TemNumero := True;

    { Hinario: o apelido mais longo (em palavras) que aparece no termo }
    MelhorH := -1;
    MelhorPos := -1;
    MelhorLen := 0;
    for H := 0 to QTD_HINARIOS - 1 do
    begin
      DividirTexto(HINARIOS_APELIDOS[H], '|', Apelidos);
      for A := 0 to Apelidos.Count - 1 do
      begin
        if (Pos('|' + Apelidos[A] + '|', APELIDOS_EXIGEM_NUMERO) > 0) and (not TemNumero) then
          Continue;
        DividirTexto(Apelidos[A], ' ', AlTok);
        if AlTok.Count <= MelhorLen then Continue;
        for I := 0 to Norm.Count - AlTok.Count do
        begin
          Casou := True;
          for K := 0 to AlTok.Count - 1 do
            if Norm[I + K] <> AlTok[K] then
            begin
              Casou := False;
              Break;
            end;
          if Casou then
          begin
            MelhorH := H;
            MelhorPos := I;
            MelhorLen := AlTok.Count;
            Break;
          end;
        end;
      end;
    end;
    if MelhorH >= 0 then
    begin
      Result.HinarioIdx := MelhorH;
      for K := 1 to MelhorLen do
      begin
        Orig.Delete(MelhorPos);
        Norm.Delete(MelhorPos);
      end;
    end;

    { Numero do hino e palavras "hino", "numero" }
    I := 0;
    while I < Norm.Count do
    begin
      U := Norm[I];
      if (U = 'HINO') or (U = 'HINOS') or (U = 'NUMERO') or (U = 'NUM') or (U = 'N') then
      begin
        Result.PareceHino := True;
        Orig.Delete(I);
        Norm.Delete(I);
        Continue;
      end;
      if (Result.Numero = 0) and SoDigitos(U) and (Length(U) <= 4) then
      begin
        Result.Numero := StrToIntDef(U, 0);
        Orig.Delete(I);
        Norm.Delete(I);
        Continue;
      end;
      Inc(I);
    end;

    { "hino 526 da harpa" sobra "da": palavras so de ligacao nao contam }
    SoLigacao := True;
    for I := 0 to Norm.Count - 1 do
      if (Norm[I] <> 'DA') and (Norm[I] <> 'DO') and (Norm[I] <> 'DE') and
         (Norm[I] <> 'NA') and (Norm[I] <> 'NO') and (Norm[I] <> 'E') then
      begin
        SoLigacao := False;
        Break;
      end;
    if not SoLigacao then
      for I := 0 to Orig.Count - 1 do
      begin
        if Result.TermoLimpo <> '' then
          Result.TermoLimpo := Result.TermoLimpo + ' ';
        Result.TermoLimpo := Result.TermoLimpo + Orig[I];
      end;

    if (Result.Numero > 0) or (Result.HinarioIdx >= 0) then
      Result.PareceHino := True;
    Result.EhTrecho := (Result.Numero = 0) and (Result.HinarioIdx < 0) and (Orig.Count >= 6);
  finally
    AlTok.Free;
    Apelidos.Free;
    Norm.Free;
    Orig.Free;
  end;
end;

function TermoParaProvedor(const AConsulta: TConsultaHino; AProv: TProvedorLetra): string;
var
  NomeBusca: string;
begin
  Result := '';
  if AConsulta.HinarioIdx >= 0 then
  begin
    { O site da Harpa so tem a Harpa }
    if (AProv.Id = 'harpa') and (HINARIOS_ID[AConsulta.HinarioIdx] <> 'harpa') then Exit;
    NomeBusca := HINARIOS_BUSCA[AConsulta.HinarioIdx];
    if AConsulta.Numero > 0 then
    begin
      if AProv.IndexaNumeroHino then
        Result := NomeBusca + ' ' + IntToStr(AConsulta.Numero) + ' ' + AConsulta.TermoLimpo
      else if AConsulta.TermoLimpo <> '' then
        Result := NomeBusca + ' ' + AConsulta.TermoLimpo;
    end
    else
      Result := NomeBusca + ' ' + AConsulta.TermoLimpo;
  end
  else
  begin
    { So numero, sem titulo: sites que nao indexam o numero nao ajudam }
    if (AConsulta.Numero > 0) and (AConsulta.TermoLimpo = '') and (not AProv.IndexaNumeroHino) then
      Exit;
    Result := AConsulta.Original;
  end;
  Result := Trim(Result);
end;

{ Numero do hino no inicio ou no fim do titulo: "378 - X", "Hino 4 - X", "X - 526". }
function NumeroHinoDoTitulo(const ATitulo: string): Integer;
var
  Orig, Norm: TStringList;
  I: Integer;
begin
  Result := 0;
  Orig := TStringList.Create;
  Norm := TStringList.Create;
  try
    TokenizarTermo(ATitulo, Orig, Norm);
    if Norm.Count = 0 then Exit;
    I := 0;
    if (Norm[0] = 'HINO') and (Norm.Count > 1) then
      I := 1;
    if SoDigitos(Norm[I]) and (Length(Norm[I]) <= 4) then
      Result := StrToIntDef(Norm[I], 0)
    else if SoDigitos(Norm[Norm.Count - 1]) and (Length(Norm[Norm.Count - 1]) <= 4) then
      Result := StrToIntDef(Norm[Norm.Count - 1], 0);
  finally
    Norm.Free;
    Orig.Free;
  end;
end;

{ ============================================================================
  I3 - Mesmo hino em fontes diferentes
  ============================================================================ }

procedure AdicionarFonteAlternativa(var AItem: TResultadoLetraWeb; const AProvedorId,
  ANome, AUrl, AArtistaSlug, AMusicaSlug: string);
var
  I, N: Integer;
begin
  if AProvedorId = '' then Exit;
  for I := 0 to High(AItem.Fontes) do
    if SameText(AItem.Fontes[I].ProvedorId, AProvedorId) and SameText(AItem.Fontes[I].Url, AUrl) then
      Exit;
  N := Length(AItem.Fontes);
  SetLength(AItem.Fontes, N + 1);
  AItem.Fontes[N].ProvedorId := AProvedorId;
  AItem.Fontes[N].Nome := ANome;
  AItem.Fontes[N].Url := AUrl;
  AItem.Fontes[N].ArtistaSlug := AArtistaSlug;
  AItem.Fontes[N].MusicaSlug := AMusicaSlug;
end;

{ Mesmo titulo (sem acento/numero/pontuacao), artista compativel e, se os dois
  tiverem numero de hino, o mesmo numero (a CCB tem "Grandioso Es Tu" como 4 e 378). }
function MesmoHino(const A, B: TResultadoLetraWeb): Boolean;
var
  TitA, TitB, ArtA, ArtB: string;
  NumA, NumB: Integer;
begin
  Result := False;
  if (A.Tipo <> trWeb) or (B.Tipo <> trWeb) then Exit;
  if (A.UrlCompleta <> '') and SameText(A.UrlCompleta, B.UrlCompleta) then
  begin
    Result := True;
    Exit;
  end;
  TitA := ChaveComparacaoTitulo(A.Titulo);
  TitB := ChaveComparacaoTitulo(B.Titulo);
  if (TitA = '') or (TitA <> TitB) then Exit;
  NumA := NumeroHinoDoTitulo(A.Titulo);
  NumB := NumeroHinoDoTitulo(B.Titulo);
  if (NumA > 0) and (NumB > 0) and (NumA <> NumB) then Exit;
  ArtA := ChaveComparacaoArtista(A.Autor);
  ArtB := ChaveComparacaoArtista(B.Autor);
  if (ArtA = '') and (ArtB = '') then
    Result := True
  else
    Result := ChavesCompativeis(ArtA, ArtB, 4);
end;

procedure MesclarHino(var ADestino: TResultadoLetraWeb; const AOrigem: TResultadoLetraWeb);
var
  I: Integer;
  NovaTemQuebras, AtualTemQuebras: Boolean;
begin
  if Length(AOrigem.Fontes) > 0 then
    for I := 0 to High(AOrigem.Fontes) do
      AdicionarFonteAlternativa(ADestino, AOrigem.Fontes[I].ProvedorId, AOrigem.Fontes[I].Nome,
        AOrigem.Fontes[I].Url, AOrigem.Fontes[I].ArtistaSlug, AOrigem.Fontes[I].MusicaSlug)
  else
    AdicionarFonteAlternativa(ADestino, AOrigem.ProvedorId, AOrigem.FonteBadge,
      AOrigem.UrlCompleta, AOrigem.ArtistaSlug, AOrigem.MusicaSlug);

  { Aproveita a letra da outra fonte se ela for melhor (com quebras reais) }
  NovaTemQuebras := Pos(#10, AOrigem.LetraBruta) > 0;
  AtualTemQuebras := Pos(#10, ADestino.LetraBruta) > 0;
  if (AOrigem.LetraBruta <> '') and (not ADestino.Carregando) and
     ((ADestino.LetraBruta = '') or (NovaTemQuebras and not AtualTemQuebras)) then
  begin
    ADestino.LetraBruta := AOrigem.LetraBruta;
    ADestino.SemLetra := False;
    if NovaTemQuebras then
    begin
      if AOrigem.FonteLetra <> '' then
        ADestino.FonteLetra := AOrigem.FonteLetra
      else
        ADestino.FonteLetra := AOrigem.FonteBadge;
      ADestino.EstrofesReconstruidas := False;
    end;
  end;

  if (ADestino.ArtistaSlug = '') and (AOrigem.ArtistaSlug <> '') then
  begin
    ADestino.ArtistaSlug := AOrigem.ArtistaSlug;
    ADestino.MusicaSlug := AOrigem.MusicaSlug;
  end;
  if AOrigem.PosicaoFonte < ADestino.PosicaoFonte then
    ADestino.PosicaoFonte := AOrigem.PosicaoFonte;
end;

{ ============================================================================
  I2 - Pontuacao de relevancia
  ============================================================================ }

function ChaveArtistaFavorito(const AArtista: string): string;
begin
  Result := Copy(ChaveComparacaoArtista(AArtista), 1, 60);
end;

function PontuarItem(const AItem: TResultadoLetraWeb; const AConsulta: TConsultaHino;
  AFavoritos: TStrings): Integer;
var
  TitKey, TermKey, TitNorm: string;
  Orig, Norm: TStringList;
  I, Achadas, Consideradas, NumTit, Vezes: Integer;
  Prov: TProvedorLetra;
  Melhor, Peso: Integer;
begin
  Result := 0;
  TitKey := ChaveComparacaoTitulo(AItem.Titulo);
  TermKey := ChaveComparacaoTitulo(AConsulta.TermoLimpo);

  { Titulo x termo }
  if (TermKey <> '') and (TitKey <> '') then
  begin
    if TitKey = TermKey then
      Inc(Result, 100)
    else if Pos(TermKey, TitKey) > 0 then
      Inc(Result, 60)
    else if (Length(TitKey) >= 6) and (Pos(TitKey, TermKey) > 0) then
      Inc(Result, 40)
    else
    begin
      { proporcao das palavras do termo (3+ letras) presentes no titulo }
      Orig := TStringList.Create;
      Norm := TStringList.Create;
      try
        TokenizarTermo(AConsulta.TermoLimpo, Orig, Norm);
        TitNorm := TextoSemAcentoMaiusc(AItem.Titulo);
        TitNorm := ChaveComparacaoArtista(TitNorm);
        Achadas := 0;
        Consideradas := 0;
        for I := 0 to Norm.Count - 1 do
          if Length(Norm[I]) >= 3 then
          begin
            Inc(Consideradas);
            if Pos(Norm[I], TitNorm) > 0 then
              Inc(Achadas);
          end;
        if Consideradas > 0 then
          Inc(Result, (40 * Achadas) div Consideradas);
      finally
        Norm.Free;
        Orig.Free;
      end;
    end;
  end;

  { Numero do hino }
  NumTit := NumeroHinoDoTitulo(AItem.Titulo);
  if AConsulta.Numero > 0 then
  begin
    if NumTit = AConsulta.Numero then
      Inc(Result, 90)
    else if NumTit > 0 then
      Dec(Result, 20);
  end;

  { Hinario }
  if AConsulta.HinarioIdx >= 0 then
  begin
    if ArtistaEhDoHinario(AItem.Autor, AConsulta.HinarioIdx) then
      Inc(Result, 70)
    else
      Dec(Result, 25);
  end
  else if ArtistaEhHinarioConhecido(AItem.Autor) then
  begin
    Inc(Result, 15);
    if AConsulta.PareceHino then
      Inc(Result, 15);
  end;

  { Letra ja disponivel }
  if Pos(#10, AItem.LetraBruta) > 0 then
    Inc(Result, 12)
  else if AItem.LetraBruta <> '' then
    Inc(Result, 4);
  if AItem.SemLetra then
    Dec(Result, 30);

  { Achado em mais de um site = mais confiavel; confianca do melhor site }
  if Length(AItem.Fontes) > 1 then
    Inc(Result, 5 * (Length(AItem.Fontes) - 1));
  if Length(AItem.Fontes) > 0 then
  begin
    Melhor := 0;
    for I := 0 to High(AItem.Fontes) do
    begin
      Prov := ProvedorLetraPorId(AItem.Fontes[I].ProvedorId);
      if Prov <> nil then
      begin
        Peso := Prov.PesoConfianca;
        if Peso > Melhor then
          Melhor := Peso;
      end;
    end;
    Inc(Result, Melhor);
  end;

  { Posicao no site de origem (o primeiro resultado do site vale mais) }
  if AItem.PosicaoFonte < 10 then
    Inc(Result, 20 - 2 * AItem.PosicaoFonte);

  { Versoes sem letra cantada }
  TitNorm := TextoSemAcentoMaiusc(AItem.Titulo);
  if (Pos('PLAYBACK', TitNorm) > 0) or (Pos('INSTRUMENTAL', TitNorm) > 0) or
     (Pos('KARAOKE', TitNorm) > 0) or (Pos('SAXOFONE', TitNorm) > 0) then
    Dec(Result, 40);

  { Hinario/artista que o usuario costuma importar }
  if AFavoritos <> nil then
  begin
    Vezes := StrToIntDef(AFavoritos.Values[ChaveArtistaFavorito(AItem.Autor)], 0);
    if Vezes > 0 then
    begin
      if Vezes > 5 then
        Vezes := 5;
      Inc(Result, 5 * Vezes);
    end;
  end;
end;

{ ============================================================================
  I8 - Sugestoes quando a pesquisa nao encontra nada
  ============================================================================ }

procedure GerarSugestoesDeBusca(const AConsulta: TConsultaHino; ASugestoes: TStrings);
var
  Orig, Norm: TStringList;
  I: Integer;
  S: string;

  procedure Sugerir(const ATexto: string);
  var
    T: string;
    K: Integer;
  begin
    T := Trim(ATexto);
    if (T = '') or SameText(T, AConsulta.Original) then Exit;
    for K := 0 to ASugestoes.Count - 1 do
      if SameText(ASugestoes[K], T) then Exit;
    if ASugestoes.Count < 4 then
      ASugestoes.Add(T);
  end;

  function Juntar(ADe, AAte: Integer): string;
  var
    K: Integer;
  begin
    Result := '';
    for K := ADe to AAte do
      if (K >= 0) and (K < Orig.Count) then
      begin
        if Result <> '' then
          Result := Result + ' ';
        Result := Result + Orig[K];
      end;
  end;

begin
  ASugestoes.Clear;
  Orig := TStringList.Create;
  Norm := TStringList.Create;
  try
    TokenizarTermo(AConsulta.TermoLimpo, Orig, Norm);

    { Sem hinario/numero: so o titulo }
    if (AConsulta.HinarioIdx >= 0) or (AConsulta.Numero > 0) then
      Sugerir(AConsulta.TermoLimpo);

    { Hinario + numero, sem o titulo (ou o contrario) }
    if (AConsulta.HinarioIdx >= 0) and (AConsulta.Numero > 0) then
      Sugerir(HINARIOS_BUSCA[AConsulta.HinarioIdx] + ' ' + IntToStr(AConsulta.Numero));

    { Frase longa: um pedaco menor do trecho costuma achar }
    if Orig.Count >= 5 then
    begin
      Sugerir(Juntar(0, 3));
      Sugerir(Juntar(Orig.Count - 4, Orig.Count - 1));
    end
    else if Orig.Count >= 2 then
    begin
      { Titulo curto: tira a ultima palavra (pode estar errada) }
      Sugerir(Juntar(0, Orig.Count - 2));
      { e so as palavras mais longas }
      S := '';
      for I := 0 to Orig.Count - 1 do
        if Length(Norm[I]) >= 4 then
        begin
          if S <> '' then S := S + ' ';
          S := S + Orig[I];
        end;
      Sugerir(S);
    end;
  finally
    Norm.Free;
    Orig.Free;
  end;
end;

{ ============================================================================
  I6 - Cache em disco das letras
  ============================================================================ }

const
  DIAS_VALIDADE_CACHE = 30;

function ArquivoCacheLetra(const APasta: string; const AItem: TResultadoLetraWeb): string;
var
  Nome: string;
begin
  Nome := SlugificarTexto(TituloSemNumeroHino(AItem.Titulo)) + '_' +
    IntToStr(NumeroHinoDoTitulo(AItem.Titulo)) + '_' + SlugificarTexto(AItem.Autor);
  Nome := Copy(Nome, 1, 150);
  Result := IncludeTrailingPathDelimiter(APasta) + Nome + '.txt';
end;

function LerCacheLetra(const APasta: string; const AItem: TResultadoLetraWeb;
  out ALetra, AFonte: string; out AReconstruida: Boolean): Boolean;
var
  Arq: string;
  Idade: Integer;
  SL: TStringList;
  I, N: Integer;
begin
  Result := False;
  ALetra := '';
  AFonte := '';
  AReconstruida := False;
  if (APasta = '') or (AItem.Tipo <> trWeb) then Exit;
  try
    Arq := ArquivoCacheLetra(APasta, AItem);
    if not FileExists(Arq) then Exit;
    Idade := FileAge(Arq);
    if (Idade = -1) or (Now - FileDateToDateTime(Idade) > DIAS_VALIDADE_CACHE) then Exit;
    SL := TStringList.Create;
    try
      SL.LoadFromFile(Arq);
      I := 0;
      while (I < SL.Count) and (SL[I] <> '') do
      begin
        if Copy(SL[I], 1, 6) = 'FONTE=' then
          AFonte := Copy(SL[I], 7, MaxInt)
        else if Copy(SL[I], 1, 13) = 'RECONSTRUIDA=' then
          AReconstruida := Copy(SL[I], 14, 1) = '1';
        Inc(I);
      end;
      { remove o cabecalho e a linha em branco que o separa da letra }
      N := I + 1;
      while (N > 0) and (SL.Count > 0) do
      begin
        SL.Delete(0);
        Dec(N);
      end;
      ALetra := Trim(SL.Text);
      Result := ALetra <> '';
    finally
      SL.Free;
    end;
  except
    Result := False;
  end;
end;

procedure GravarCacheLetra(const APasta: string; const AItem: TResultadoLetraWeb;
  const ALetra, AFonte: string; AReconstruida: Boolean);
var
  Arq, Tmp: string;
  SL: TStringList;
begin
  if (APasta = '') or (AItem.Tipo <> trWeb) or (Trim(ALetra) = '') then Exit;
  try
    ForceDirectories(APasta);
    Arq := ArquivoCacheLetra(APasta, AItem);
    Tmp := Arq + '.' + IntToStr(GetCurrentThreadId) + '.tmp';
    SL := TStringList.Create;
    try
      SL.Add('FONTE=' + AFonte);
      if AReconstruida then
        SL.Add('RECONSTRUIDA=1')
      else
        SL.Add('RECONSTRUIDA=0');
      SL.Add('');
      SL.Add(ALetra);
      SL.SaveToFile(Tmp);
    finally
      SL.Free;
    end;
    if FileExists(Arq) then
      DeleteFile(Arq);
    if not RenameFile(Tmp, Arq) then
      DeleteFile(Tmp);
  except
    on E: Exception do
      LogBuscaWeb('Cache de letra nao gravado: ' + E.Message);
  end;
end;

{ ============================================================================
  Provedor base
  ============================================================================ }

function TProvedorLetra.Qualidade: TQualidadeLetra;
begin
  Result := qlOriginal;
end;

function TProvedorLetra.FazPesquisa: Boolean;
begin
  Result := False;
end;

function TProvedorLetra.IndexaNumeroHino: Boolean;
begin
  Result := False;
end;

function TProvedorLetra.PesoConfianca: Integer;
begin
  Result := 0;
end;

procedure TProvedorLetra.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
begin
end;

function TProvedorLetra.LetraDoProprioItem(const AItem: TResultadoLetraWeb): string;
begin
  Result := '';
end;

function TProvedorLetra.LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string;
begin
  Result := '';
end;

function TProvedorLetra.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
begin
  Result := '';
end;

{ ============================================================================
  letras.mus.br (indice Solr publico; as paginas bloqueiam acesso automatico)
  ============================================================================ }

type
  TProvLetrasMusBr = class(TProvedorLetra)
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function IndexaNumeroHino: Boolean; override;
    function Qualidade: TQualidadeLetra; override;
    function FazPesquisa: Boolean; override;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); override;
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; override;
  end;

function TProvLetrasMusBr.PesoConfianca: Integer;
begin
  Result := 8;
end;

function TProvLetrasMusBr.IndexaNumeroHino: Boolean;
begin
  Result := True;
end;

function TProvLetrasMusBr.Id: string;
begin
  Result := 'letrasmus';
end;

function TProvLetrasMusBr.Nome: string;
begin
  Result := 'letras.mus.br';
end;

function TProvLetrasMusBr.Qualidade: TQualidadeLetra;
begin
  Result := qlAchatada;
end;

function TProvLetrasMusBr.FazPesquisa: Boolean;
begin
  Result := True;
end;

{ Le um nucleo do indice Solr do letras.mus.br. h2 usa campos curtos
  (m/a/d/u); s1 e m1 usam txt/art/dns/url, e o s1 traz a letra "achatada". }
procedure LerIndiceSolr(AProv: TProvedorLetra; const ANucleo, ATermo: string;
  ACamposCurtos: Boolean; ALista: TListaResultadosWeb; AParar: TFuncaoParar);
var
  J, Docs, D: TJsonValor;
  I: Integer;
  Tit, Aut, Dns, Slug: string;
begin
  if DevoParar(AParar) then Exit;
  J := BaixarJson('https://solr.sscdn.co/' + ANucleo + '/?q=' + UrlEncodeUTF8(ATermo));
  try
    Docs := J.Caminho('response.docs');
    for I := 0 to Docs.Count - 1 do
    begin
      if DevoParar(AParar) then Break;
      D := Docs.Item(I);
      if D.Texto('t') <> '2' then Continue;   { 2 = musica (1 = artista) }
      if ACamposCurtos then
      begin
        Tit := D.Texto('m');
        Aut := D.Texto('a');
        Dns := D.Texto('d');
        Slug := D.Texto('u');
      end
      else
      begin
        Tit := D.Texto('txt');
        Aut := D.Texto('art');
        Dns := D.Texto('dns');
        Slug := D.Texto('url');
      end;
      if (Tit <> '') and (Dns <> '') and (Slug <> '') then
        ALista.Adicionar(NovoItem(Tit, Aut, Dns, Slug,
          'https://www.letras.mus.br/' + Dns + '/' + Slug + '/', AProv.Nome, AProv.Id,
          D.Texto('letra')));
    end;
  finally
    J.Free;
  end;
end;

procedure TProvLetrasMusBr.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
var
  Termo: string;
begin
  Termo := TermoParaConsulta(ATermo);
  LerIndiceSolr(Self, 'cc/h2', Termo, True, ALista, AParar);       { sugestoes por titulo }
  LerIndiceSolr(Self, 'cc/s1', Termo, False, ALista, AParar);      { conteudo + letra achatada }
  LerIndiceSolr(Self, 'letras/m1', Termo, False, ALista, AParar);  { indice geral de musicas }
end;

{ So aceita o mesmo hino: titulo compativel E (mesmo slug de artista OU nome de
  artista compativel). Nunca devolve a letra de outra versao. }
function TProvLetrasMusBr.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
var
  J, Docs, D: TJsonValor;
  I: Integer;
  LetraCand, DnsCand, ArtCand: string;
  MesmoArtista: Boolean;
begin
  Result := '';
  J := BaixarJson('https://solr.sscdn.co/cc/s1/?q=' +
    UrlEncodeUTF8(TermoParaConsulta(TituloSemNumeroHino(ATitulo) + ' ' + AAutor)));
  try
    Docs := J.Caminho('response.docs');
    for I := 0 to Docs.Count - 1 do
    begin
      D := Docs.Item(I);
      LetraCand := D.Texto('letra');
      if LetraCand = '' then Continue;
      if not TitulosCompativeis(ATitulo, D.Texto('txt')) then Continue;

      DnsCand := D.Texto('dns');
      ArtCand := D.Texto('art');
      if AArtistaSlug <> '' then
        MesmoArtista := SameText(DnsCand, AArtistaSlug) or
          ((AAutor <> '') and ArtistasCompativeis(AAutor, ArtCand))
      else
        MesmoArtista := ArtistasCompativeis(AAutor, ArtCand);

      if MesmoArtista then
      begin
        Result := LetraCand;
        Exit;
      end;
    end;
  finally
    J.Free;
  end;
end;

{ ============================================================================
  letras.com.br (API de busca devolve a letra completa com quebras reais)
  ============================================================================ }

type
  TProvLetrasComBr = class(TProvedorLetra)
  private
    procedure LerResultadosApi(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar);
    function LetraDaPagina(const AUrl: string): string;
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function IndexaNumeroHino: Boolean; override;
    function FazPesquisa: Boolean; override;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); override;
    function LetraDoProprioItem(const AItem: TResultadoLetraWeb): string; override;
    function LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string; override;
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; override;
  end;

function TProvLetrasComBr.PesoConfianca: Integer;
begin
  Result := 8;
end;

function TProvLetrasComBr.IndexaNumeroHino: Boolean;
begin
  Result := True;
end;

function TProvLetrasComBr.Id: string;
begin
  Result := 'letrascombr';
end;

function TProvLetrasComBr.Nome: string;
begin
  Result := 'letras.com.br';
end;

function TProvLetrasComBr.FazPesquisa: Boolean;
begin
  Result := True;
end;

procedure TProvLetrasComBr.LerResultadosApi(const ATermo: string;
  ALista: TListaResultadosWeb; AParar: TFuncaoParar);
var
  J, Musicas, M, V: TJsonValor;
  I: Integer;
  Url, Tit, Letra: string;
begin
  J := BaixarJson('https://www.letras.com.br/api/search?q=' +
    UrlEncodeUTF8(TermoParaConsulta(ATermo)));
  try
    { So a lista de musicas interessa (a resposta tambem traz artistas e albuns) }
    Musicas := J.Campo('songs');
    for I := 0 to Musicas.Count - 1 do
    begin
      if DevoParar(AParar) then Break;
      M := Musicas.Item(I);
      Tit := M.Texto('titulo');
      Url := M.Texto('url');
      { "letra" vem como objeto com id_letra e outro campo "letra"; aceita texto tambem }
      V := M.Campo('letra');
      if V.EhObjeto then
        Letra := V.Texto('letra')
      else
        Letra := Trim(V.Texto);
      if (Tit <> '') and (Url <> '') then
        ALista.Adicionar(NovoItem(Tit, M.Texto('artista'), M.Texto('cod_artista'),
          UltimoSegmentoUrl(Url), Url, Nome, Id, Letra));
    end;
  finally
    J.Free;
  end;
end;

procedure TProvLetrasComBr.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
begin
  LerResultadosApi(ATermo, ALista, AParar);
end;

{ Pagina: a letra fica em <section class="lyrics-section"> com <p> por estrofe.
  Pagina inexistente redireciona para a do artista, que nao tem essa secao. }
function TProvLetrasComBr.LetraDaPagina(const AUrl: string): string;
var
  Html: string;
  P1, P2: Integer;
begin
  Result := '';
  Html := BaixarUrlUTF8Http(AUrl);
  if Html = '' then Exit;
  P1 := Pos('class="lyrics-section"', Html);
  if P1 = 0 then Exit;
  Delete(Html, 1, P1);
  P1 := Pos('>', Html);
  P2 := Pos('</section>', Html);
  if (P1 > 0) and (P2 > P1) then
    Result := HtmlLetraParaTexto(Copy(Html, P1 + 1, P2 - P1 - 1));
end;

function TProvLetrasComBr.LetraDoProprioItem(const AItem: TResultadoLetraWeb): string;
begin
  Result := '';
  if AItem.UrlCompleta <> '' then
    Result := LetraDaPagina(AItem.UrlCompleta);
end;

function TProvLetrasComBr.LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string;
begin
  Result := '';
  if (AArtistaSlug = '') or (AMusicaSlug = '') then Exit;
  Result := LetraDaPagina('https://www.letras.com.br/' + AArtistaSlug + '/' + AMusicaSlug);
end;

function TProvLetrasComBr.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
var
  Lista: TListaResultadosWeb;
  I: Integer;
begin
  Result := '';
  Lista := TListaResultadosWeb.Create;
  try
    LerResultadosApi(TituloSemNumeroHino(ATitulo) + ' ' + AAutor, Lista, nil);
    for I := 0 to High(Lista.Items) do
      if (Pos(#10, Lista.Items[I].LetraBruta) > 0) and
         TitulosCompativeis(ATitulo, Lista.Items[I].Titulo) and
         (SameText(Lista.Items[I].ArtistaSlug, AArtistaSlug) or
          ArtistasCompativeis(AAutor, Lista.Items[I].Autor)) then
      begin
        Result := Lista.Items[I].LetraBruta;
        Exit;
      end;
  finally
    Lista.Free;
  end;
end;

{ ============================================================================
  Louvores da Harpa (louvoresdaharpa.com.br): Harpa Crista completa
  ============================================================================ }

type
  TProvHarpa = class(TProvedorLetra)
  private
    procedure LerResultadosWp(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar);
    function LetraDaPagina(const AUrl: string): string;
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function IndexaNumeroHino: Boolean; override;
    function FazPesquisa: Boolean; override;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); override;
    function LetraDoProprioItem(const AItem: TResultadoLetraWeb): string; override;
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; override;
  end;

const
  ARTISTA_HARPA = 'Harpa Crist'#227;

function TProvHarpa.PesoConfianca: Integer;
begin
  Result := 10;
end;

function TProvHarpa.IndexaNumeroHino: Boolean;
begin
  Result := True;
end;

function TProvHarpa.Id: string;
begin
  Result := 'harpa';
end;

function TProvHarpa.Nome: string;
begin
  Result := 'Louvores da Harpa';
end;

function TProvHarpa.FazPesquisa: Boolean;
begin
  Result := True;
end;

{ A busca do WordPress exige todas as palavras: tira "harpa", "crista", "hino"
  do termo, que nao aparecem no titulo dos hinos. }
function TermoSemPalavrasHarpa(const ATermo: string): string;
var
  SL: TStringList;
  S, Tk, U: string;
  P: Integer;
begin
  Result := '';
  SL := TStringList.Create;
  try
    S := TermoParaConsulta(ATermo);
    while S <> '' do
    begin
      P := Pos(' ', S);
      if P > 0 then
      begin
        Tk := Copy(S, 1, P - 1);
        Delete(S, 1, P);
        S := TrimLeft(S);
      end
      else
      begin
        Tk := S;
        S := '';
      end;
      U := TextoSemAcentoMaiusc(Tk);
      if (Tk <> '') and (U <> 'HARPA') and (U <> 'CRISTA') and (U <> 'HINO') and
         (U <> 'DA') and (U <> 'HC') then
        SL.Add(Tk);
    end;
    for P := 0 to SL.Count - 1 do
    begin
      if Result <> '' then
        Result := Result + ' ';
      Result := Result + SL[P];
    end;
  finally
    SL.Free;
  end;
end;

procedure TProvHarpa.LerResultadosWp(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
var
  Termo, Tit, Url: string;
  J, R: TJsonValor;
  I: Integer;
begin
  Termo := TermoSemPalavrasHarpa(ATermo);
  if Termo = '' then Exit;
  J := BaixarJson(
    'https://louvoresdaharpa.com.br/wp-json/wp/v2/search?per_page=20&search=' +
    UrlEncodeUTF8(Termo));
  try
    for I := 0 to J.Count - 1 do
    begin
      if DevoParar(AParar) then Break;
      R := J.Item(I);
      Url := R.Texto('url');
      { So paginas de hino ("/hino-526-da-harpa-..."); ignora listas e artigos }
      if (Pos('/hino-', LowerCase(Url)) = 0) or (Pos('-da-harpa-', LowerCase(Url)) = 0) then
        Continue;
      Tit := Trim(LimparTagsEEntidadesHTML(R.Texto('title')));
      if Tit <> '' then
        ALista.Adicionar(NovoItem(Tit, ARTISTA_HARPA, '', UltimoSegmentoUrl(Url), Url, Nome, Id, ''));
    end;
  finally
    J.Free;
  end;
end;

procedure TProvHarpa.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
begin
  LerResultadosWp(ATermo, ALista, AParar);
end;

{ A letra fica em <div class="... letra-hino ...">, um <p> por estrofe; o coro
  vem em italico e e marcado com '*'. }
function TProvHarpa.LetraDaPagina(const AUrl: string): string;
var
  Html, Minusc, Interno: string;
  P, Inicio, Fim: Integer;
begin
  Result := '';
  Html := BaixarUrlUTF8Http(AUrl);
  if Html = '' then Exit;
  Minusc := LowerCase(Html);
  Inicio := AcharDivComMarcador(Minusc, 'letra-hino', 1, P);
  if Inicio = 0 then Exit;
  Interno := ExtrairTagBalanceada(Html, Minusc, Inicio, 'div', Fim);
  if Interno <> '' then
    Result := HtmlLetraParaTexto(MarcarParagrafosEmItalicoComoCoro(Interno));
end;

function TProvHarpa.LetraDoProprioItem(const AItem: TResultadoLetraWeb): string;
begin
  Result := '';
  if AItem.UrlCompleta <> '' then
    Result := LetraDaPagina(AItem.UrlCompleta);
end;

{ So para itens da Harpa Crista vindos de outras fontes. }
function TProvHarpa.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
var
  Lista: TListaResultadosWeb;
  I: Integer;
begin
  Result := '';
  if not ((Trim(AAutor) <> '') and ArtistasCompativeis(AAutor, ARTISTA_HARPA)) and
     (not SameText(AArtistaSlug, 'harpa-crista')) then
    Exit;
  Lista := TListaResultadosWeb.Create;
  try
    LerResultadosWp(TituloSemNumeroHino(ATitulo), Lista, nil);
    for I := 0 to High(Lista.Items) do
      if TitulosCompativeis(ATitulo, Lista.Items[I].Titulo) then
      begin
        Result := LetraDaPagina(Lista.Items[I].UrlCompleta);
        if Result <> '' then Exit;
      end;
  finally
    Lista.Free;
  end;
end;

{ ============================================================================
  Vagalume (pagina HTML; a API exige chave)
  ============================================================================ }

type
  TProvVagalume = class(TProvedorLetra)
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string; override;
  end;

function TProvVagalume.PesoConfianca: Integer;
begin
  Result := 6;
end;

function TProvVagalume.Id: string;
begin
  Result := 'vagalume';
end;

function TProvVagalume.Nome: string;
begin
  Result := 'Vagalume';
end;

{ A letra fica em <div id=lyrics ...> com <br>. }
function TProvVagalume.LetraPorSlug(const AArtistaSlug, AMusicaSlug: string): string;
var
  Html: string;
  P1, P2: Integer;
begin
  Result := '';
  if (AArtistaSlug = '') or (AMusicaSlug = '') then Exit;

  Html := BaixarUrlUTF8Http('https://www.vagalume.com.br/' + AArtistaSlug + '/' +
    AMusicaSlug + '.html');
  if Html = '' then Exit;

  P1 := Pos('id=lyrics', Html);
  if P1 = 0 then P1 := Pos('id="lyrics"', Html);
  if P1 > 0 then
  begin
    Delete(Html, 1, P1);
    P1 := Pos('>', Html);
    P2 := Pos('</div>', Html);
    if (P1 > 0) and (P2 > P1) then
      Result := HtmlLetraParaTexto(Copy(Html, P1 + 1, P2 - P1 - 1));
  end;
end;

{ ============================================================================
  Genius (API publica de busca + pagina da letra)
  ============================================================================ }

type
  TProvGenius = class(TProvedorLetra)
  private
    procedure LerResultadosApi(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar);
    function LetraDaPagina(const AUrl: string): string;
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function FazPesquisa: Boolean; override;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); override;
    function LetraDoProprioItem(const AItem: TResultadoLetraWeb): string; override;
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; override;
  end;

function TProvGenius.PesoConfianca: Integer;
begin
  Result := 2;
end;

function TProvGenius.Id: string;
begin
  Result := 'genius';
end;

function TProvGenius.Nome: string;
begin
  Result := 'Genius';
end;

function TProvGenius.FazPesquisa: Boolean;
begin
  Result := True;
end;

procedure TProvGenius.LerResultadosApi(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
var
  J, Secoes, Hits, R: TJsonValor;
  S, I: Integer;
  Tit, Aut, Url: string;
begin
  J := BaixarJson('https://genius.com/api/search/song?per_page=10&q=' +
    UrlEncodeUTF8(TermoParaConsulta(ATermo)));
  try
    Secoes := J.Caminho('response.sections');
    for S := 0 to Secoes.Count - 1 do
    begin
      if Secoes.Item(S).Texto('type') <> 'song' then Continue;
      Hits := Secoes.Item(S).Campo('hits');
      for I := 0 to Hits.Count - 1 do
      begin
        if DevoParar(AParar) then Exit;
        R := Hits.Item(I).Campo('result');
        Tit := R.Texto('title');
        Aut := R.Texto('artist_names');
        Url := R.Texto('url');
        { Paginas de traducao/romanizacao do proprio Genius nao sao a letra original }
        if Pos('GENIUS', UpperCase(Aut)) > 0 then Continue;
        if R.Logico('instrumental') then Continue;
        if (Tit <> '') and (Pos('https://genius.com/', Url) = 1) then
          ALista.Adicionar(NovoItem(Tit, Aut, '', '', Url, Nome, Id, ''));
      end;
    end;
  finally
    J.Free;
  end;
end;

procedure TProvGenius.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
begin
  LerResultadosApi(ATermo, ALista, AParar);
end;

{ Rotulos de secao do Genius ("[Refrao]", "[Verso 1]") saem do texto; o que
  vem depois de um rotulo de refrao/coro ganha a marca '*' de coro. }
function TratarRotulosGenius(const ATexto: string): string;
var
  SL, Saida: TStringList;
  I: Integer;
  L, U: string;
  MarcarProxima: Boolean;
begin
  SL := TStringList.Create;
  Saida := TStringList.Create;
  try
    SL.Text := ATexto;
    MarcarProxima := False;
    for I := 0 to SL.Count - 1 do
    begin
      L := Trim(SL[I]);
      if (Length(L) >= 2) and (L[1] = '[') and (L[Length(L)] = ']') then
      begin
        U := TextoSemAcentoMaiusc(L);
        MarcarProxima := (Pos('REFR', U) > 0) or (Pos('CORO', U) > 0) or (Pos('CHORUS', U) > 0);
        { Rotulo no meio de uma estrofe vira separacao de estrofe }
        if (Saida.Count > 0) and (Saida[Saida.Count - 1] <> '') then
          Saida.Add('');
        Continue;
      end;
      if MarcarProxima and (L <> '') then
      begin
        L := '*' + L;
        MarcarProxima := False;
      end;
      Saida.Add(L);
    end;
    Result := Trim(Saida.Text);
  finally
    Saida.Free;
    SL.Free;
  end;
end;

{ A letra fica em um ou mais <div data-lyrics-container="true">; dentro deles
  ha cabecalhos marcados com data-exclude-from-selection, que sao removidos. }
function TProvGenius.LetraDaPagina(const AUrl: string): string;
var
  Html, Minusc, Interno, InternoMinusc, Acumulado: string;
  P, Inicio, Fim, PExcl, IniExcl, FimExcl: Integer;
begin
  Result := '';
  Html := BaixarUrlUTF8Http(AUrl);
  if Html = '' then Exit;
  Minusc := LowerCase(Html);
  Acumulado := '';
  Inicio := AcharDivComMarcador(Minusc, 'data-lyrics-container="true"', 1, P);
  while Inicio > 0 do
  begin
    Interno := ExtrairTagBalanceada(Html, Minusc, Inicio, 'div', Fim);
    if Fim = 0 then Break;

    InternoMinusc := LowerCase(Interno);
    PExcl := Pos('data-exclude-from-selection', InternoMinusc);
    while PExcl > 0 do
    begin
      IniExcl := InicioDaDivComMarcador(Interno, PExcl);
      if IniExcl = 0 then Break;
      ExtrairTagBalanceada(Interno, InternoMinusc, IniExcl, 'div', FimExcl);
      if FimExcl = 0 then Break;
      Delete(Interno, IniExcl, FimExcl - IniExcl);
      Delete(InternoMinusc, IniExcl, FimExcl - IniExcl);
      PExcl := Pos('data-exclude-from-selection', InternoMinusc);
    end;

    if Acumulado <> '' then
      Acumulado := Acumulado + '<br/>';
    Acumulado := Acumulado + Interno;
    Inicio := AcharDivComMarcador(Minusc, 'data-lyrics-container="true"', Fim, P);
  end;
  if Acumulado <> '' then
    Result := TratarRotulosGenius(HtmlLetraParaTexto(Acumulado));
end;

function TProvGenius.LetraDoProprioItem(const AItem: TResultadoLetraWeb): string;
begin
  Result := '';
  if AItem.UrlCompleta <> '' then
    Result := LetraDaPagina(AItem.UrlCompleta);
end;

function TProvGenius.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
var
  Lista: TListaResultadosWeb;
  I: Integer;
begin
  Result := '';
  if Trim(AAutor) = '' then Exit;
  Lista := TListaResultadosWeb.Create;
  try
    LerResultadosApi(TituloSemNumeroHino(ATitulo) + ' ' + AAutor, Lista, nil);
    for I := 0 to High(Lista.Items) do
      if TitulosCompativeis(ATitulo, Lista.Items[I].Titulo) and
         ArtistasCompativeis(AAutor, Lista.Items[I].Autor) then
      begin
        Result := LetraDaPagina(Lista.Items[I].UrlCompleta);
        if Result <> '' then Exit;
      end;
  finally
    Lista.Free;
  end;
end;

{ ============================================================================
  LRCLIB (base aberta de letras; fraca para hinos, ultimo recurso)
  ============================================================================ }

type
  TProvLrcLib = class(TProvedorLetra)
  private
    procedure LerResultadosApi(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar);
  public
    function Id: string; override;
    function Nome: string; override;
    function PesoConfianca: Integer; override;
    function FazPesquisa: Boolean; override;
    procedure Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
      AParar: TFuncaoParar); override;
    function LetraPorTituloArtista(const ATitulo, AAutor, AArtistaSlug: string): string; override;
  end;

function TProvLrcLib.PesoConfianca: Integer;
begin
  Result := 0;
end;

function TProvLrcLib.Id: string;
begin
  Result := 'lrclib';
end;

function TProvLrcLib.Nome: string;
begin
  Result := 'LRCLIB';
end;

function TProvLrcLib.FazPesquisa: Boolean;
begin
  Result := True;
end;

procedure TProvLrcLib.LerResultadosApi(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
var
  J, R: TJsonValor;
  I: Integer;
  Tit, Aut, Letra: string;
begin
  J := BaixarJson('https://lrclib.net/api/search?q=' +
    UrlEncodeUTF8(TermoParaConsulta(ATermo)));
  try
    for I := 0 to J.Count - 1 do
    begin
      if DevoParar(AParar) then Break;
      R := J.Item(I);
      { Faixas instrumentais vem com plainLyrics null: ficam de fora }
      Letra := R.Texto('plainLyrics');
      if (Letra = '') or R.Logico('instrumental') then Continue;
      Tit := R.Texto('trackName');
      Aut := R.Texto('artistName');
      if Tit <> '' then
        ALista.Adicionar(NovoItem(Tit, Aut, '', '',
          'https://www.letras.mus.br/?q=' + UrlEncodeUTF8(Tit + ' ' + Aut), Nome, Id, Letra));
    end;
  finally
    J.Free;
  end;
end;

procedure TProvLrcLib.Pesquisar(const ATermo: string; ALista: TListaResultadosWeb;
  AParar: TFuncaoParar);
begin
  LerResultadosApi(ATermo, ALista, AParar);
end;

function TProvLrcLib.LetraPorTituloArtista(const ATitulo, AAutor,
  AArtistaSlug: string): string;
var
  Lista: TListaResultadosWeb;
  I: Integer;
begin
  Result := '';
  Lista := TListaResultadosWeb.Create;
  try
    LerResultadosApi(TituloSemNumeroHino(ATitulo) + ' ' + AAutor, Lista, nil);
    for I := 0 to High(Lista.Items) do
      if TitulosCompativeis(ATitulo, Lista.Items[I].Titulo) and
         ArtistasCompativeis(AAutor, Lista.Items[I].Autor) then
      begin
        Result := Lista.Items[I].LetraBruta;
        Exit;
      end;
  finally
    Lista.Free;
  end;
end;

{ ============================================================================
  Registro dos provedores (ordem = ordem de pesquisa e de tentativa da letra)
  ============================================================================ }

var
  GProvedores: TList = nil;

procedure RegistrarProvedores;
begin
  GProvedores := TList.Create;
  GProvedores.Add(TProvLetrasMusBr.Create);
  GProvedores.Add(TProvLetrasComBr.Create);
  GProvedores.Add(TProvHarpa.Create);
  GProvedores.Add(TProvVagalume.Create);
  GProvedores.Add(TProvGenius.Create);
  GProvedores.Add(TProvLrcLib.Create);
end;

procedure LiberarProvedores;
var
  I: Integer;
begin
  if GProvedores = nil then Exit;
  for I := 0 to GProvedores.Count - 1 do
    TObject(GProvedores[I]).Free;
  FreeAndNil(GProvedores);
end;

function ProvedoresLetraCount: Integer;
begin
  Result := GProvedores.Count;
end;

function ProvedorLetra(AIndex: Integer): TProvedorLetra;
begin
  Result := TProvedorLetra(GProvedores[AIndex]);
end;

function ProvedorLetraPorId(const AId: string): TProvedorLetra;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to GProvedores.Count - 1 do
    if SameText(TProvedorLetra(GProvedores[I]).Id, AId) then
    begin
      Result := TProvedorLetra(GProvedores[I]);
      Exit;
    end;
end;

function UltimoStatusHttp: Integer;
begin
  Result := GUltimoStatusHttp;
end;

initialization
  RegistrarProvedores;

finalization
  LiberarProvedores;

end.
