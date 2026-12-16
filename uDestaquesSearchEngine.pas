unit uDestaquesSearchEngine;

{==============================================================================
  Motor de pesquisa inteligente dos Destaques do Culto.

  - Indexa em memoria (titulo, pregador, descricao) sem acentos/maiusculas.
  - Extrai do texto: leituras biblicas normalizadas (livro/capitulo/versiculos),
    hinos, clipes do Profeta ("> ..."), secoes ("## ...") e o tipo de culto.
  - Interpreta a consulta digitada "como se fala" (pregador, leitura, mes, ano,
    tipo, dia da semana) e a sintaxe campo:valor, "frase exata" e -excluir.
  - Ranking por relevancia, sinonimos, busca aproximada (1 erro de digitacao)
    e trechos com realce.

  Nao depende de banco: o form carrega os registros com AdicionarDoc.
==============================================================================}

interface

uses
  Classes, SysUtils;

type
  TDestRef = record
    Livro: Integer;        // indice em DEST_LIVROS
    Ordinal: Integer;      // 0, 1, 2, 3 (I/II/III Corintios...)
    Cap: Integer;
    V1, V2: Integer;       // 0 = capitulo inteiro
    Linha: Integer;        // linha do documento (-1 na consulta)
    PosIni, PosFim: Integer; // 1-based; PosFim exclusivo
  end;
  TDestRefArray = array of TDestRef;

  TDestLinha = record
    Texto: string;
    Folded: string;
    Secao: string;
    EhSecao: Boolean;
    EhClipe: Boolean;
  end;

  TDestDoc = class
  public
    Id: Integer;
    Titulo: string;
    Pregador: string;
    Descricao: string;
    ArquivoTxt: string;
    DataCulto: TDateTime;
    DataCad: TDateTime;
    TituloF: string;
    PregadorF: string;
    FullF: string;
    Linhas: array of TDestLinha;
    Refs: TDestRefArray;
    Tipos: string;      // ';Santa Ceia;Batismo;'
    Hinos: string;      // ';214;102;'
    Secoes: string;     // ';abertura;santa ceia;' (folded)
    SecoesExib: TStringList;
    Clipes: TStringList;
    DiaSemana: Integer; // 1 = domingo .. 7 = sabado; 0 = sem data
    Palavras: TStringList;
    constructor Create;
    destructor Destroy; override;
    function TemTipo(const ATipo: string): Boolean;
    function DataRef: TDateTime;
  end;

  TDestChipKind = (dckPregador, dckRef, dckTipo, dckAno, dckMes, dckDia,
    dckHino, dckSecao, dckFrase, dckTermo, dckExcluir);

  TDestChip = record
    Kind: TDestChipKind;
    Rotulo: string;
    Valor: string;
    Indice: Integer;
  end;
  TDestChipArray = array of TDestChip;

  TDestConsulta = class
  public
    Pregadores: TStringList;
    Tipos: TStringList;
    Anos: TStringList;
    Meses: TStringList;   // '1'..'12'
    Dias: TStringList;    // '1'..'7'
    Hinos: TStringList;
    Secoes: TStringList;  // folded
    Frases: TStringList;  // folded
    Termos: TStringList;  // folded
    Excluir: TStringList; // folded
    Refs: TDestRefArray;
    TermoParcial: string; // ultima palavra digitada sem espaco depois
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function Vazia: Boolean;
    function Chips: TDestChipArray;
    procedure RemoverChip(const AChip: TDestChip);
    function ParaTexto: string;
  end;

  TDestHit = record
    S: string;
    Fuzzy: Boolean;
    Prefixo: Boolean;  // termo ainda sendo digitado: casa inicio de palavra
  end;
  TDestHitArray = array of TDestHit;

  TDestResultado = record
    Doc: TDestDoc;
    Score: Double;
    Pct: Integer;
    Hits: TDestHitArray;
    RefsHit: TDestRefArray;
  end;
  TDestResultadoArray = array of TDestResultado;

  TDestSpanKind = (dskMark, dskFuzzy, dskRef);
  TDestSpan = record
    Ini, Len: Integer; // 1-based
    Kind: TDestSpanKind;
  end;
  TDestSpanArray = array of TDestSpan;

  TDestaquesIndex = class
  private
    FDocs: TList;
    FPregadores: TStringList; // exibicao; Objects = contagem
    FSecoes: TStringList;     // exibicao; Objects = contagem
    function GetDoc(I: Integer): TDestDoc;
    function GetCount: Integer;
    function ResolverPregador(const ANomeF: string; AExato: Boolean): string;
    procedure AplicarCampo(AConsulta: TDestConsulta; const ACampo, AValor: string);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AdicionarDoc(AId: Integer; const ATitulo, APregador, ADescricao,
      AArquivo: string; ADataCulto, ADataCad: TDateTime): TDestDoc;
    procedure Finalizar;
    procedure Interpretar(const AQuery: string; AConsulta: TDestConsulta);
    function Buscar(AConsulta: TDestConsulta; ASinonimos, AFuzzy: Boolean): TDestResultadoArray;
    function ContarDocsComLivro(ALivro: Integer): Integer;
    property Count: Integer read GetCount;
    property Docs[I: Integer]: TDestDoc read GetDoc; default;
    property Pregadores: TStringList read FPregadores;
    property Secoes: TStringList read FSecoes;
  end;

const
  DEST_TIPOS: array[0..5] of string = ('Santa Ceia', 'Batismo', 'Ora'#231#227'o',
    'Jovens', 'Crian'#231'as', 'Especial');
  DEST_TIPOS_CHAVE: array[0..5] of string = ('ceia', 'batismo', 'oracao',
    'jovens', 'criancas', 'especial');
  DEST_MESES: array[1..12] of string = ('janeiro', 'fevereiro', 'marco', 'abril',
    'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro');
  DEST_MESES_EXIB: array[1..12] of string = ('Janeiro', 'Fevereiro', 'Mar'#231'o',
    'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro');
  DEST_DIAS: array[1..7] of string = ('domingo', 'segunda', 'terca', 'quarta',
    'quinta', 'sexta', 'sabado');
  DEST_DIAS_EXIB: array[1..7] of string = ('Domingo', 'Segunda', 'Ter'#231'a',
    'Quarta', 'Quinta', 'Sexta', 'S'#225'bado');
  DEST_DIAS_CURTO: array[1..7] of string = ('dom', 'seg', 'ter', 'qua', 'qui', 'sex', 's'#225'b');

  DEST_LIVROS_QTD = 56;
  DEST_LIVROS: array[0..DEST_LIVROS_QTD - 1] of string = (
    'G'#234'nesis', #202'xodo', 'Lev'#237'tico', 'N'#250'meros', 'Deuteron'#244'mio',
    'Josu'#233, 'Ju'#237'zes', 'Rute', 'Samuel', 'Reis', 'Cr'#244'nicas', 'Esdras',
    'Neemias', 'Ester', 'Salmos', 'Prov'#233'rbios', 'Eclesiastes', 'Cantares',
    'Isa'#237'as', 'Jeremias', 'Lamenta'#231#245'es', 'Ezequiel', 'Daniel', 'Os'#233'ias',
    'Joel', 'Am'#243's', 'Obadias', 'Jonas', 'Miqu'#233'ias', 'Naum', 'Habacuque',
    'Sofonias', 'Ageu', 'Zacarias', 'Malaquias', 'Mateus', 'Marcos', 'Lucas',
    'Jo'#227'o', 'Atos', 'Romanos', 'Cor'#237'ntios', 'G'#225'latas', 'Ef'#233'sios',
    'Filipenses', 'Colossenses', 'Tessalonicenses', 'Tim'#243'teo', 'Tito', 'Filemom',
    'Hebreus', 'Tiago', 'Pedro', 'Judas', 'Apocalipse', 'J'#243);

function DestFold(const S: string): string;
function DestExtrairRefs(const ALinhaF: string; AModoDoc: Boolean; ALinha: Integer): TDestRefArray;
function DestRefRotulo(const R: TDestRef): string;
function DestRefBate(const AQ, AD: TDestRef): Boolean;
function DestSpansLinha(const ALinhaF: string; ALinha: Integer; const ARes: TDestResultado): TDestSpanArray;
function DestTrechos(const ARes: TDestResultado; AMax: Integer): TList; // Integer em Pointer
function DestRotuloTipo(const AChave: string): string;

implementation

uses
  StrUtils, uTextoUtils;

{------------------------------------------------------------------------------}
{ Utilitarios                                                                  }
{------------------------------------------------------------------------------}

function DestFold(const S: string): string;
begin
  { RemoverAcentos troca 1 caractere por 1: as posicoes batem com o original. }
  Result := AnsiLowerCase(RemoverAcentos(S));
end;

function EhAlfaNum(C: Char): Boolean;
begin
  Result := C in ['a'..'z', 'A'..'Z', '0'..'9'];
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

{ Contem com fronteira de palavra para termos curtos (fe, pao, ir). }
function ContemTermo(const ATexto, ATermo: string): Boolean;
var
  P, L: Integer;
begin
  Result := False;
  L := Length(ATermo);
  if L = 0 then Exit;
  if L > 3 then
  begin
    Result := Pos(ATermo, ATexto) > 0;
    Exit;
  end;
  P := Pos(ATermo, ATexto);
  while P > 0 do
  begin
    if ((P = 1) or not EhAlfaNum(ATexto[P - 1])) and
       ((P + L > Length(ATexto)) or not EhAlfaNum(ATexto[P + L])) then
    begin
      Result := True;
      Exit;
    end;
    P := PosEx(ATermo, ATexto, P + 1);
  end;
end;

{ Inicio de palavra: "sa" casa "santa", "samuel". }
function ContemPrefixo(const ATexto, ATermo: string): Boolean;
var
  P: Integer;
begin
  Result := False;
  if ATermo = '' then Exit;
  P := Pos(ATermo, ATexto);
  while P > 0 do
  begin
    if (P = 1) or not EhAlfaNum(ATexto[P - 1]) then
    begin
      Result := True;
      Exit;
    end;
    P := PosEx(ATermo, ATexto, P + 1);
  end;
end;

function ContarOcorrencias(const ATexto, ATermo: string; AMax: Integer): Integer;
var
  P: Integer;
begin
  Result := 0;
  if ATermo = '' then Exit;
  P := Pos(ATermo, ATexto);
  while (P > 0) and (Result < AMax) do
  begin
    Inc(Result);
    P := PosEx(ATermo, ATexto, P + Length(ATermo));
  end;
end;

{ Distancia de edicao com transposicao (Damerau restrita), limitada a 2. }
function DistanciaEdicao(const A, B: string): Integer;
var
  D: array of array of Integer;
  I, J, LA, LB, Custo, V: Integer;
begin
  LA := Length(A);
  LB := Length(B);
  if Abs(LA - LB) > 1 then
  begin
    Result := 2;
    Exit;
  end;
  SetLength(D, LA + 1, LB + 1);
  for I := 0 to LA do D[I, 0] := I;
  for J := 0 to LB do D[0, J] := J;
  for I := 1 to LA do
    for J := 1 to LB do
    begin
      if A[I] = B[J] then Custo := 0 else Custo := 1;
      V := D[I - 1, J] + 1;
      if D[I, J - 1] + 1 < V then V := D[I, J - 1] + 1;
      if D[I - 1, J - 1] + Custo < V then V := D[I - 1, J - 1] + Custo;
      if (I > 1) and (J > 1) and (A[I] = B[J - 1]) and (A[I - 1] = B[J]) and
         (D[I - 2, J - 2] + 1 < V) then
        V := D[I - 2, J - 2] + 1;
      D[I, J] := V;
    end;
  Result := D[LA, LB];
end;

procedure AddUnico(AList: TStringList; const S: string);
begin
  if (S <> '') and (AList.IndexOf(S) < 0) then
    AList.Add(S);
end;

{------------------------------------------------------------------------------}
{ Tokenizador (sobre texto ja "folded": 1 char = 1 char do original)          }
{------------------------------------------------------------------------------}

type
  TDestTok = record
    T: string;
    P, E: Integer; // 1-based; E exclusivo
  end;
  TDestTokArray = array of TDestTok;

function EhSeparador(C: Char): Boolean;
begin
  Result := C in [#0..' ', ',', ';', '(', ')', '!', '?', '"', '[', ']', '/',
    '>', '<', '*', '#', '=', '|', '{', '}', #150, #151, #171, #187];
end;

function Tokenizar(const S: string): TDestTokArray;
var
  I, N, Ini, Fim: Integer;
begin
  SetLength(Result, 0);
  N := 0;
  I := 1;
  while I <= Length(S) do
  begin
    if EhSeparador(S[I]) then
    begin
      Inc(I);
      Continue;
    end;
    Ini := I;
    while (I <= Length(S)) and not EhSeparador(S[I]) do Inc(I);
    Fim := I;
    { pontuacao final: "13:12-17." / "Pr." / "Samuel:" }
    while (Fim > Ini) and (S[Fim - 1] in ['.', ':', '-', #39]) do Dec(Fim);
    if Fim > Ini then
    begin
      SetLength(Result, N + 1);
      Result[N].T := Copy(S, Ini, Fim - Ini);
      Result[N].P := Ini;
      Result[N].E := Fim;
      Inc(N);
    end;
  end;
end;

{------------------------------------------------------------------------------}
{ Livros biblicos                                                              }
{------------------------------------------------------------------------------}

var
  GAliasCompleto: TStringList = nil; // folded -> Objects = indice do livro
  GAliasAbrev: TStringList = nil;

procedure AddAlias(AList: TStringList; const AAlias: string; ALivro: Integer);
begin
  AList.AddObject(AAlias, TObject(ALivro));
end;

procedure InicializarLivros;
const
  COMPLETOS: array[0..DEST_LIVROS_QTD - 1] of string = (
    'genesis', 'exodo', 'levitico', 'numeros', 'deuteronomio', 'josue', 'juizes',
    'rute', 'samuel', 'reis', 'cronicas', 'esdras', 'neemias', 'ester', 'salmos',
    'proverbios', 'eclesiastes', 'cantares', 'isaias', 'jeremias', 'lamentacoes',
    'ezequiel', 'daniel', 'oseias', 'joel', 'amos', 'obadias', 'jonas', 'miqueias',
    'naum', 'habacuque', 'sofonias', 'ageu', 'zacarias', 'malaquias', 'mateus',
    'marcos', 'lucas', 'joao', 'atos', 'romanos', 'corintios', 'galatas', 'efesios',
    'filipenses', 'colossenses', 'tessalonicenses', 'timoteo', 'tito', 'filemom',
    'hebreus', 'tiago', 'pedro', 'judas', 'apocalipse', '');
  { abreviacoes: na consulta sempre; no texto so com versiculo ("Jo 3:16") }
  ABREV: array[0..DEST_LIVROS_QTD - 1] of string = (
    'gn', 'ex', 'lv', 'nm', 'dt', '', 'jz', 'rt', 'sm', 'rs', 'cr', 'ed', '', '',
    'sl', 'pv', 'ec', 'ct', 'is', 'jr', 'lm', 'ez', 'dn', '', 'jl', '', 'ob', 'jn',
    'mq', '', 'hc', 'sf', '', 'zc', 'ml', 'mt', 'mc', 'lc', 'jo', 'at', 'rm', 'co',
    'gl', 'ef', 'fp', 'cl', 'ts', 'tm', 'tt', 'fm', 'hb', 'tg', 'pe', 'jd', 'ap', '');
var
  I: Integer;
begin
  if GAliasCompleto <> nil then Exit;
  GAliasCompleto := TStringList.Create;
  GAliasAbrev := TStringList.Create;
  for I := 0 to DEST_LIVROS_QTD - 1 do
  begin
    if COMPLETOS[I] <> '' then AddAlias(GAliasCompleto, COMPLETOS[I], I);
    if ABREV[I] <> '' then AddAlias(GAliasAbrev, ABREV[I], I);
  end;
  AddAlias(GAliasCompleto, 'salmo', 14);
  AddAlias(GAliasCompleto, 'canticos', 17);
  AddAlias(GAliasCompleto, 'cantico', 17);
  AddAlias(GAliasAbrev, 'sal', 14);
  AddAlias(GAliasAbrev, 'cor', 41);
  AddAlias(GAliasAbrev, 'heb', 50);
  AddAlias(GAliasAbrev, 'apoc', 54);
  AddAlias(GAliasAbrev, 'rom', 40);
  AddAlias(GAliasAbrev, 'mat', 35);
  AddAlias(GAliasAbrev, 'luc', 37);
  AddAlias(GAliasAbrev, 'isa', 18);
  GAliasCompleto.Sorted := True;
  GAliasAbrev.Sorted := True;
end;

function LivroCompleto(const T: string): Integer;
var
  I: Integer;
begin
  InicializarLivros;
  I := GAliasCompleto.IndexOf(T);
  if I >= 0 then Result := Integer(GAliasCompleto.Objects[I]) else Result := -1;
end;

function LivroAbrev(const T: string): Integer;
var
  I: Integer;
begin
  InicializarLivros;
  I := GAliasAbrev.IndexOf(T);
  if I >= 0 then Result := Integer(GAliasAbrev.Objects[I]) else Result := -1;
end;

function OrdinalDe(const T: string): Integer;
begin
  if (T = 'i') or (T = '1') or (T = '1a') or (T = '1o') then Result := 1
  else if (T = 'ii') or (T = '2') or (T = '2a') or (T = '2o') then Result := 2
  else if (T = 'iii') or (T = '3') or (T = '3a') or (T = '3o') then Result := 3
  else Result := 0;
end;

function EhTituloPessoa(const T: string): Boolean;
begin
  Result := (T = 'pr') or (T = 'pra') or (T = 'pastor') or (T = 'pastora') or
    (T = 'ir') or (T = 'irmao') or (T = 'irma') or (T = 'ev') or
    (T = 'evangelista') or (T = 'missionario') or (T = 'missionaria') or
    (T = 'dc') or (T = 'diacono') or (T = 'pb') or (T = 'presbitero') or
    (T = 'bispo') or (T = 'apostolo') or (T = 'mestre');
end;

{ "13", "13:12", "13:12-17", "13.12-17" }
function ParseCapVers(const T: string; out ACap, AV1, AV2: Integer; out ATemVers: Boolean): Boolean;
var
  I, Fase: Integer;
  Num: array[0..2] of string;
begin
  Result := False;
  ATemVers := False;
  ACap := 0; AV1 := 0; AV2 := 0;
  if (T = '') or not (T[1] in ['0'..'9']) then Exit;
  Num[0] := ''; Num[1] := ''; Num[2] := '';
  Fase := 0;
  for I := 1 to Length(T) do
  begin
    if T[I] in ['0'..'9'] then
      Num[Fase] := Num[Fase] + T[I]
    else if (T[I] in [':', '.']) and (Fase = 0) then
      Fase := 1
    else if (T[I] in ['-', ',']) and (Fase = 1) then
      Fase := 2
    else
      Exit;
  end;
  if (Length(Num[0]) = 0) or (Length(Num[0]) > 3) then Exit;
  ACap := StrToIntDef(Num[0], 0);
  if (ACap < 1) or (ACap > 150) then Exit;
  if Num[1] <> '' then
  begin
    ATemVers := True;
    AV1 := StrToIntDef(Num[1], 0);
    if Num[2] <> '' then AV2 := StrToIntDef(Num[2], AV1) else AV2 := AV1;
    if AV2 < AV1 then AV2 := AV1;
  end;
  Result := True;
end;

{ Tenta reconhecer uma referencia comecando no token I. Devolve o indice do
  ultimo token consumido (ou -1). }
function TentarRef(const Toks: TDestTokArray; I: Integer; AModoDoc: Boolean;
  out ARef: TDestRef): Integer;

  function Tentar(AComOrdinal: Boolean): Integer;
  var
    J, Livro, Cap, V1, V2: Integer;
    TemVers: Boolean;
    Ordn: Integer;
  begin
    Result := -1;
    J := I;
    Ordn := 0;
    if AComOrdinal then
    begin
      Ordn := OrdinalDe(Toks[J].T);
      if Ordn = 0 then Exit;
      Inc(J);
    end;
    if J > High(Toks) then Exit;
    if (Toks[J].T = 'aos') or (Toks[J].T = 'ao') or (Toks[J].T = 'sao') or
       (Toks[J].T = 's') or (Toks[J].T = 'carta') then
      Inc(J);
    if J >= High(Toks) then Exit;
    Livro := LivroCompleto(Toks[J].T);
    if not ParseCapVers(Toks[J + 1].T, Cap, V1, V2, TemVers) then Exit;
    if Livro < 0 then
    begin
      Livro := LivroAbrev(Toks[J].T);
      if Livro < 0 then Exit;
      if AModoDoc and not TemVers then Exit;
    end;
    { "Pr. Samuel 2 ..." e nome de pessoa, nao livro }
    if (I > 0) and EhTituloPessoa(Toks[I - 1].T) then Exit;
    ARef.Livro := Livro;
    ARef.Ordinal := Ordn;
    ARef.Cap := Cap;
    ARef.V1 := V1;
    ARef.V2 := V2;
    ARef.PosIni := Toks[I].P;
    ARef.PosFim := Toks[J + 1].E;
    Result := J + 1;
  end;

begin
  Result := Tentar(True);
  if Result < 0 then
    Result := Tentar(False);
end;

function DestExtrairRefs(const ALinhaF: string; AModoDoc: Boolean; ALinha: Integer): TDestRefArray;
var
  Toks: TDestTokArray;
  I, Ult, N: Integer;
  R: TDestRef;
begin
  SetLength(Result, 0);
  Toks := Tokenizar(ALinhaF);
  N := 0;
  I := 0;
  while I <= High(Toks) do
  begin
    Ult := TentarRef(Toks, I, AModoDoc, R);
    if Ult >= 0 then
    begin
      R.Linha := ALinha;
      SetLength(Result, N + 1);
      Result[N] := R;
      Inc(N);
      I := Ult + 1;
    end
    else
      Inc(I);
  end;
end;

function DestRefRotulo(const R: TDestRef): string;
const
  ROM: array[0..3] of string = ('', 'I ', 'II ', 'III ');
begin
  Result := ROM[R.Ordinal] + DEST_LIVROS[R.Livro] + ' ' + IntToStr(R.Cap);
  if R.V1 > 0 then
  begin
    Result := Result + ':' + IntToStr(R.V1);
    if R.V2 > R.V1 then Result := Result + '-' + IntToStr(R.V2);
  end;
end;

function DestRefBate(const AQ, AD: TDestRef): Boolean;
begin
  Result := (AQ.Livro = AD.Livro) and (AQ.Cap = AD.Cap) and
    ((AQ.Ordinal = 0) or (AD.Ordinal = 0) or (AQ.Ordinal = AD.Ordinal)) and
    ((AQ.V1 = 0) or (AD.V1 = 0) or ((AQ.V1 <= AD.V2) and (AD.V1 <= AQ.V2)));
end;

{------------------------------------------------------------------------------}
{ Tipos de culto / sinonimos / stopwords                                       }
{------------------------------------------------------------------------------}

function TipoPorPalavra(const T: string): string;
begin
  if (T = 'ceia') or (T = 'ceias') or (T = 'comunhao') or (T = 'santa ceia') then Result := 'ceia'
  else if (T = 'batismo') or (T = 'batismos') then Result := 'batismo'
  else if (T = 'oracao') or (T = 'oracoes') then Result := 'oracao'
  else if (T = 'jovens') or (T = 'mocidade') then Result := 'jovens'
  else if (T = 'criancas') or (T = 'infantil') then Result := 'criancas'
  else if (T = 'especial') or (T = 'especiais') then Result := 'especial'
  else Result := '';
end;

function DestRotuloTipo(const AChave: string): string;
var
  I: Integer;
begin
  Result := AChave;
  for I := Low(DEST_TIPOS_CHAVE) to High(DEST_TIPOS_CHAVE) do
    if DEST_TIPOS_CHAVE[I] = AChave then
    begin
      Result := DEST_TIPOS[I];
      Exit;
    end;
end;

function DiaPorPalavra(const T: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 1 to 7 do
    if (T = DEST_DIAS[I]) or (T = DEST_DIAS[I] + 's') or
       (T = DEST_DIAS[I] + '-feira') or (T = DEST_DIAS[I] + 's-feiras') then
    begin
      Result := I;
      Exit;
    end;
end;

function MesPorPalavra(const T: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 1 to 12 do
    if T = DEST_MESES[I] then
    begin
      Result := I;
      Exit;
    end;
end;

function EhStopword(const T: string): Boolean;
const
  STOP = ' a o e de da do das dos em no na nos nas com por para pra que um uma os as ' +
    'sobre quando quem foi foram teve tem ou culto cultos reuniao reunioes onde quais ' +
    'qual quantos quantas quantidade leu lido lida lidos lidas leitura cantamos cantou ' +
    'cantado cantaram falou pregou ministrou mostre mostrar listar liste me ver todos ' +
    'todas ja houve teve dia vez vezes ';
begin
  Result := Pos(' ' + T + ' ', STOP) > 0;
end;

function Sinonimos(const T: string): string;
begin
  { lista separada por '|' incluindo o proprio termo }
  if (T = 'ceia') then Result := 'ceia|comunhao|lava-pes|lava pes|pao e pelo vinho'
  else if (T = 'oracao') or (T = 'orar') then Result := 'oracao|orar|orou|intercessao'
  else if (T = 'louvor') then Result := 'louvor|hino|canta|cantando|coral'
  else if (T = 'clipe') or (T = 'clipes') then Result := 'clipe|voz do profeta|rodado trecho|rodado o trecho|rodou'
  else if (T = 'enfermos') or (T = 'doentes') then Result := 'enfermos|doentes|enfermidade|cura'
  else if (T = 'oferta') or (T = 'ofertas') then Result := 'oferta|dizimo|ofertas'
  else if (T = 'batizados') then Result := 'batizados|batizado|batismo'
  else if (T = 'testemunho') or (T = 'testemunhos') then Result := 'testemunho|testemunhos'
  else if (T = 'visitantes') then Result := 'visitantes|visitas|visitante'
  else if (T = 'apelo') then Result := 'apelo|convite|altar'
  else Result := T;
end;

{------------------------------------------------------------------------------}
{ TDestDoc                                                                     }
{------------------------------------------------------------------------------}

constructor TDestDoc.Create;
begin
  inherited Create;
  SecoesExib := TStringList.Create;
  Clipes := TStringList.Create;
  Palavras := TStringList.Create;
  Palavras.Sorted := True;
  Palavras.Duplicates := dupIgnore;
end;

destructor TDestDoc.Destroy;
begin
  SecoesExib.Free;
  Clipes.Free;
  Palavras.Free;
  inherited Destroy;
end;

function TDestDoc.TemTipo(const ATipo: string): Boolean;
begin
  Result := Pos(';' + ATipo + ';', Tipos) > 0;
end;

function TDestDoc.DataRef: TDateTime;
begin
  if DataCulto > 0 then Result := DataCulto else Result := DataCad;
end;

{------------------------------------------------------------------------------}
{ TDestConsulta                                                                }
{------------------------------------------------------------------------------}

constructor TDestConsulta.Create;
begin
  inherited Create;
  Pregadores := TStringList.Create;
  Tipos := TStringList.Create;
  Anos := TStringList.Create;
  Meses := TStringList.Create;
  Dias := TStringList.Create;
  Hinos := TStringList.Create;
  Secoes := TStringList.Create;
  Frases := TStringList.Create;
  Termos := TStringList.Create;
  Excluir := TStringList.Create;
end;

destructor TDestConsulta.Destroy;
begin
  Pregadores.Free; Tipos.Free; Anos.Free; Meses.Free; Dias.Free;
  Hinos.Free; Secoes.Free; Frases.Free; Termos.Free; Excluir.Free;
  inherited Destroy;
end;

procedure TDestConsulta.Clear;
begin
  Pregadores.Clear; Tipos.Clear; Anos.Clear; Meses.Clear; Dias.Clear;
  Hinos.Clear; Secoes.Clear; Frases.Clear; Termos.Clear; Excluir.Clear;
  SetLength(Refs, 0);
  TermoParcial := '';
end;

function TDestConsulta.Vazia: Boolean;
begin
  Result := (Pregadores.Count + Tipos.Count + Anos.Count + Meses.Count +
    Dias.Count + Hinos.Count + Secoes.Count + Frases.Count + Termos.Count +
    Excluir.Count + Length(Refs)) = 0;
end;

function TDestConsulta.Chips: TDestChipArray;
var
  N: Integer;

  procedure Add(AKind: TDestChipKind; const ARot, AVal: string; AIdx: Integer);
  begin
    SetLength(Result, N + 1);
    Result[N].Kind := AKind;
    Result[N].Rotulo := ARot;
    Result[N].Valor := AVal;
    Result[N].Indice := AIdx;
    Inc(N);
  end;

var
  I: Integer;
  S: string;
begin
  N := 0;
  SetLength(Result, 0);
  for I := 0 to Pregadores.Count - 1 do Add(dckPregador, 'PREGADOR', Pregadores[I], I);
  for I := 0 to High(Refs) do Add(dckRef, 'LEITURA', DestRefRotulo(Refs[I]), I);
  for I := 0 to Tipos.Count - 1 do Add(dckTipo, 'TIPO', DestRotuloTipo(Tipos[I]), I);
  for I := 0 to Dias.Count - 1 do Add(dckDia, 'DIA', DEST_DIAS_EXIB[StrToIntDef(Dias[I], 1)], I);
  for I := 0 to Meses.Count - 1 do Add(dckMes, 'M'#202'S', DEST_MESES_EXIB[StrToIntDef(Meses[I], 1)], I);
  for I := 0 to Anos.Count - 1 do Add(dckAno, 'ANO', Anos[I], I);
  for I := 0 to Hinos.Count - 1 do Add(dckHino, 'HINO', Hinos[I], I);
  for I := 0 to Secoes.Count - 1 do Add(dckSecao, 'SE'#199#195'O', Secoes[I], I);
  for I := 0 to Frases.Count - 1 do Add(dckFrase, 'FRASE', '"' + Frases[I] + '"', I);
  for I := 0 to Termos.Count - 1 do
  begin
    S := Termos[I];
    if Sinonimos(S) <> S then S := S + ' (+sin'#244'nimos)';
    Add(dckTermo, 'TEXTO', S, I);
  end;
  for I := 0 to Excluir.Count - 1 do Add(dckExcluir, 'SEM', Excluir[I], I);
end;

procedure TDestConsulta.RemoverChip(const AChip: TDestChip);
var
  I: Integer;
begin
  case AChip.Kind of
    dckPregador: if AChip.Indice < Pregadores.Count then Pregadores.Delete(AChip.Indice);
    dckTipo: if AChip.Indice < Tipos.Count then Tipos.Delete(AChip.Indice);
    dckAno: if AChip.Indice < Anos.Count then Anos.Delete(AChip.Indice);
    dckMes: if AChip.Indice < Meses.Count then Meses.Delete(AChip.Indice);
    dckDia: if AChip.Indice < Dias.Count then Dias.Delete(AChip.Indice);
    dckHino: if AChip.Indice < Hinos.Count then Hinos.Delete(AChip.Indice);
    dckSecao: if AChip.Indice < Secoes.Count then Secoes.Delete(AChip.Indice);
    dckFrase: if AChip.Indice < Frases.Count then Frases.Delete(AChip.Indice);
    dckTermo: if AChip.Indice < Termos.Count then Termos.Delete(AChip.Indice);
    dckExcluir: if AChip.Indice < Excluir.Count then Excluir.Delete(AChip.Indice);
    dckRef:
      if AChip.Indice <= High(Refs) then
      begin
        for I := AChip.Indice to High(Refs) - 1 do
          Refs[I] := Refs[I + 1];
        SetLength(Refs, Length(Refs) - 1);
      end;
  end;
end;

{ Texto canonico que reinterpretado gera a mesma consulta. }
function TDestConsulta.ParaTexto: string;

  procedure Add(const S: string);
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + S;
  end;

var
  I: Integer;
begin
  Result := '';
  for I := 0 to Pregadores.Count - 1 do Add('pregador:"' + Pregadores[I] + '"');
  for I := 0 to High(Refs) do Add('ref:"' + DestRefRotulo(Refs[I]) + '"');
  for I := 0 to Tipos.Count - 1 do Add('tipo:' + Tipos[I]);
  for I := 0 to Dias.Count - 1 do Add('dia:' + DEST_DIAS[StrToIntDef(Dias[I], 1)]);
  for I := 0 to Meses.Count - 1 do Add('mes:' + DEST_MESES[StrToIntDef(Meses[I], 1)]);
  for I := 0 to Anos.Count - 1 do Add('ano:' + Anos[I]);
  for I := 0 to Hinos.Count - 1 do Add('hino:' + Hinos[I]);
  for I := 0 to Secoes.Count - 1 do Add('secao:"' + Secoes[I] + '"');
  for I := 0 to Frases.Count - 1 do Add('"' + Frases[I] + '"');
  for I := 0 to Termos.Count - 1 do Add(Termos[I]);
  for I := 0 to Excluir.Count - 1 do
    if Pos(' ', Excluir[I]) > 0 then Add('-"' + Excluir[I] + '"') else Add('-' + Excluir[I]);
end;

{------------------------------------------------------------------------------}
{ TDestaquesIndex                                                              }
{------------------------------------------------------------------------------}

constructor TDestaquesIndex.Create;
begin
  inherited Create;
  FDocs := TList.Create;
  FPregadores := TStringList.Create;
  FSecoes := TStringList.Create;
end;

destructor TDestaquesIndex.Destroy;
begin
  Clear;
  FDocs.Free;
  FPregadores.Free;
  FSecoes.Free;
  inherited Destroy;
end;

procedure TDestaquesIndex.Clear;
var
  I: Integer;
begin
  for I := 0 to FDocs.Count - 1 do
    TObject(FDocs[I]).Free;
  FDocs.Clear;
  FPregadores.Clear;
  FSecoes.Clear;
end;

function TDestaquesIndex.GetDoc(I: Integer): TDestDoc;
begin
  Result := TDestDoc(FDocs[I]);
end;

function TDestaquesIndex.GetCount: Integer;
begin
  Result := FDocs.Count;
end;

function NomeSecao(const ALinhaTrim: string; out ANome: string): Boolean;
var
  S: string;
  I: Integer;
  TemLetra: Boolean;
begin
  Result := False;
  ANome := '';
  S := ALinhaTrim;
  if S = '' then Exit;
  if S[1] = '#' then
  begin
    while (S <> '') and (S[1] = '#') do Delete(S, 1, 1);
    ANome := Trim(S);
    Result := ANome <> '';
    Exit;
  end;
  { ---- DESTAQUES ---- }
  if (Length(S) > 6) and (Copy(S, 1, 3) = '---') then
  begin
    while (S <> '') and (S[1] in ['-', ' ']) do Delete(S, 1, 1);
    while (S <> '') and (S[Length(S)] in ['-', ' ']) do Delete(S, Length(S), 1);
    ANome := Trim(S);
    Result := ANome <> '';
    Exit;
  end;
  { INTERVALO: }
  if (Length(S) <= 40) and (S[Length(S)] = ':') and (S = AnsiUpperCase(S)) then
  begin
    TemLetra := False;
    for I := 1 to Length(S) do
      if S[I] in ['A'..'Z'] then TemLetra := True;
    if TemLetra then
    begin
      ANome := Trim(Copy(S, 1, Length(S) - 1));
      Result := True;
    end;
  end;
end;

function TDestaquesIndex.AdicionarDoc(AId: Integer; const ATitulo, APregador,
  ADescricao, AArquivo: string; ADataCulto, ADataCad: TDateTime): TDestDoc;
var
  D: TDestDoc;
  SL: TStringList;
  I, J, N, K: Integer;
  Linha, LT, Sec, NomeSec, TF, DF, Num: string;
  LRefs: TDestRefArray;
  Toks: TDestTokArray;
begin
  D := TDestDoc.Create;
  D.Id := AId;
  D.Titulo := Trim(ATitulo);
  D.Pregador := Trim(APregador);
  D.Descricao := ADescricao;
  D.ArquivoTxt := AArquivo;
  D.DataCulto := ADataCulto;
  D.DataCad := ADataCad;
  D.TituloF := DestFold(D.Titulo);
  D.PregadorF := DestFold(D.Pregador);
  D.FullF := D.TituloF + #10 + D.PregadorF + #10 + DestFold(ADescricao);
  if D.DataRef > 0 then D.DiaSemana := DayOfWeek(D.DataRef);

  SL := TStringList.Create;
  try
    SL.Text := StringReplace(ADescricao, #13#10, #10, [rfReplaceAll]);
    { linhas em branco finais nao interessam }
    while (SL.Count > 0) and (Trim(SL[SL.Count - 1]) = '') do SL.Delete(SL.Count - 1);
    SetLength(D.Linhas, SL.Count);
    Sec := '';
    D.Secoes := ';';
    N := 0;
    for I := 0 to SL.Count - 1 do
    begin
      Linha := TrimRight(SL[I]);
      LT := Trim(Linha);
      D.Linhas[I].Texto := Linha;
      D.Linhas[I].Folded := DestFold(Linha);
      if NomeSecao(LT, NomeSec) then
      begin
        Sec := NomeSec;
        D.Linhas[I].EhSecao := True;
        if Pos(';' + DestFold(NomeSec) + ';', D.Secoes) = 0 then
        begin
          D.Secoes := D.Secoes + DestFold(NomeSec) + ';';
          D.SecoesExib.Add(NomeSec);
        end;
      end;
      D.Linhas[I].Secao := Sec;
      D.Linhas[I].EhClipe := (LT <> '') and (LT[1] = '>');
      if D.Linhas[I].EhClipe then
        D.Clipes.Add(Trim(Copy(LT, 2, MaxInt)));

      if not D.Linhas[I].EhSecao then
      begin
        LRefs := DestExtrairRefs(D.Linhas[I].Folded, True, I);
        for J := 0 to High(LRefs) do
        begin
          SetLength(D.Refs, N + 1);
          D.Refs[N] := LRefs[J];
          Inc(N);
        end;
      end;

      { hinos: "hino 214", "hino n 214", "hino no 214" }
      Toks := Tokenizar(D.Linhas[I].Folded);
      for J := 0 to High(Toks) do
        if (Toks[J].T = 'hino') or (Toks[J].T = 'hinos') then
        begin
          K := J + 1;
          if (K <= High(Toks)) and (Length(Toks[K].T) <= 6) and (Toks[K].T[1] = 'n') and
             not SoDigitos(Toks[K].T) then Inc(K);
          if (K <= High(Toks)) and SoDigitos(Toks[K].T) and (Length(Toks[K].T) <= 4) then
          begin
            Num := IntToStr(StrToIntDef(Toks[K].T, 0));
            if Pos(';' + Num + ';', D.Hinos) = 0 then
            begin
              if D.Hinos = '' then D.Hinos := ';';
              D.Hinos := D.Hinos + Num + ';';
            end;
          end;
        end;
    end;
  finally
    SL.Free;
  end;

  { tipo de culto }
  TF := D.TituloF;
  DF := D.FullF;
  D.Tipos := ';';
  if (Pos('ceia', TF) > 0) or (Pos('santa ceia', DF) > 0) or (Pos('lava-pes', DF) > 0) or
     (Pos('lava pes', DF) > 0) then
    D.Tipos := D.Tipos + 'ceia;';
  if (Pos('batismo', TF) > 0) or (Pos('batizad', DF) > 0) then
    D.Tipos := D.Tipos + 'batismo;';
  if Pos('oracao', TF) > 0 then
    D.Tipos := D.Tipos + 'oracao;';
  if (Pos('jovens', TF) > 0) or (Pos('mocidade', TF) > 0) then
    D.Tipos := D.Tipos + 'jovens;';
  if (Pos('crianca', TF) > 0) or (Pos('infantil', TF) > 0) then
    D.Tipos := D.Tipos + 'criancas;';
  if (Pos('natal', TF) > 0) or (Pos('pascoa', TF) > 0) or (Pos('aniversario', TF) > 0) or
     (Pos('especial', TF) > 0) or (Pos('casamento', TF) > 0) or (Pos('conferencia', TF) > 0) or
     (Pos('convencao', TF) > 0) or (Pos('consagracao', TF) > 0) or (Pos('vigilia', TF) > 0) then
    D.Tipos := D.Tipos + 'especial;';

  { vocabulario para busca aproximada }
  Toks := Tokenizar(D.FullF);
  for J := 0 to High(Toks) do
    if (Length(Toks[J].T) >= 4) and not (Toks[J].T[1] in ['0'..'9']) then
      D.Palavras.Add(Toks[J].T);

  FDocs.Add(D);
  Result := D;
end;

procedure TDestaquesIndex.Finalizar;
var
  I, J, K: Integer;
  Chaves, ChavesSec: TStringList;
  Chave: string;
  D: TDestDoc;
begin
  FPregadores.Clear;
  FSecoes.Clear;
  Chaves := TStringList.Create;
  ChavesSec := TStringList.Create;
  try
    for I := 0 to FDocs.Count - 1 do
    begin
      D := Docs[I];
      if D.Pregador <> '' then
      begin
        Chave := D.PregadorF;
        K := Chaves.IndexOf(Chave);
        if K < 0 then
        begin
          Chaves.Add(Chave);
          FPregadores.AddObject(D.Pregador, TObject(1));
        end
        else
          FPregadores.Objects[K] := TObject(Integer(FPregadores.Objects[K]) + 1);
      end;
      for J := 0 to D.SecoesExib.Count - 1 do
      begin
        Chave := DestFold(D.SecoesExib[J]);
        K := ChavesSec.IndexOf(Chave);
        if K < 0 then
        begin
          ChavesSec.Add(Chave);
          FSecoes.AddObject(D.SecoesExib[J], TObject(1));
        end
        else
          FSecoes.Objects[K] := TObject(Integer(FSecoes.Objects[K]) + 1);
      end;
    end;
  finally
    Chaves.Free;
    ChavesSec.Free;
  end;
end;

function TDestaquesIndex.ContarDocsComLivro(ALivro: Integer): Integer;
var
  I, J: Integer;
begin
  Result := 0;
  for I := 0 to FDocs.Count - 1 do
    for J := 0 to High(Docs[I].Refs) do
      if Docs[I].Refs[J].Livro = ALivro then
      begin
        Inc(Result);
        Break;
      end;
end;

{ Encontra o pregador cadastrado pelo nome (sem titulo). AExato: so palavra
  inteira; senao aceita 1 erro de digitacao. }
function TDestaquesIndex.ResolverPregador(const ANomeF: string; AExato: Boolean): string;
var
  I, J: Integer;
  Toks: TDestTokArray;
  PF: string;
begin
  Result := '';
  if Length(ANomeF) < 3 then Exit;
  { 1) nome completo contido }
  if Pos(' ', ANomeF) > 0 then
    for I := 0 to FPregadores.Count - 1 do
      if Pos(ANomeF, DestFold(FPregadores[I])) > 0 then
      begin
        Result := FPregadores[I];
        Exit;
      end;
  { 2) palavra exata }
  for I := 0 to FPregadores.Count - 1 do
  begin
    PF := DestFold(FPregadores[I]);
    Toks := Tokenizar(PF);
    for J := 0 to High(Toks) do
      if (Toks[J].T = ANomeF) and not EhTituloPessoa(Toks[J].T) then
      begin
        Result := FPregadores[I];
        Exit;
      end;
  end;
  if AExato or (Length(ANomeF) < 4) then Exit;
  { 3) aproximado }
  for I := 0 to FPregadores.Count - 1 do
  begin
    Toks := Tokenizar(DestFold(FPregadores[I]));
    for J := 0 to High(Toks) do
      if (Length(Toks[J].T) >= 4) and (DistanciaEdicao(Toks[J].T, ANomeF) <= 1) then
      begin
        Result := FPregadores[I];
        Exit;
      end;
  end;
end;

procedure AddRef(AConsulta: TDestConsulta; const R: TDestRef);
var
  I, N: Integer;
begin
  for I := 0 to High(AConsulta.Refs) do
    if (AConsulta.Refs[I].Livro = R.Livro) and (AConsulta.Refs[I].Cap = R.Cap) and
       (AConsulta.Refs[I].V1 = R.V1) and (AConsulta.Refs[I].V2 = R.V2) and
       (AConsulta.Refs[I].Ordinal = R.Ordinal) then Exit;
  N := Length(AConsulta.Refs);
  SetLength(AConsulta.Refs, N + 1);
  AConsulta.Refs[N] := R;
  AConsulta.Refs[N].Linha := -1;
end;

procedure TDestaquesIndex.AplicarCampo(AConsulta: TDestConsulta; const ACampo, AValor: string);
var
  V, VF, P: string;
  R: TDestRefArray;
  I, N: Integer;
begin
  V := Trim(AValor);
  VF := DestFold(V);
  if VF = '' then Exit;
  if (ACampo = 'pregador') or (ACampo = 'pr') then
  begin
    P := ResolverPregador(VF, False);
    if P = '' then P := V;
    AddUnico(AConsulta.Pregadores, P);
  end
  else if (ACampo = 'ref') or (ACampo = 'leitura') or (ACampo = 'livro') then
  begin
    { "joao13" -> "joao 13" }
    I := 1;
    while (I <= Length(VF)) and not (VF[I] in ['0'..'9']) do Inc(I);
    if (I > 2) and (I <= Length(VF)) and (VF[I - 1] <> ' ') then
      Insert(' ', VF, I);
    R := DestExtrairRefs(VF, False, -1);
    if Length(R) > 0 then
      for I := 0 to High(R) do AddRef(AConsulta, R[I])
    else
      AddUnico(AConsulta.Termos, VF);
  end
  else if ACampo = 'tipo' then
  begin
    P := TipoPorPalavra(VF);
    if P = '' then
      for I := Low(DEST_TIPOS_CHAVE) to High(DEST_TIPOS_CHAVE) do
        if VF = DEST_TIPOS_CHAVE[I] then P := VF;
    if P <> '' then AddUnico(AConsulta.Tipos, P) else AddUnico(AConsulta.Termos, VF);
  end
  else if ACampo = 'ano' then
  begin
    if SoDigitos(VF) then AddUnico(AConsulta.Anos, VF);
  end
  else if ACampo = 'mes' then
  begin
    N := MesPorPalavra(VF);
    if N = 0 then N := StrToIntDef(VF, 0);
    if (N >= 1) and (N <= 12) then AddUnico(AConsulta.Meses, IntToStr(N));
  end
  else if ACampo = 'dia' then
  begin
    N := DiaPorPalavra(VF);
    if N > 0 then AddUnico(AConsulta.Dias, IntToStr(N));
  end
  else if ACampo = 'hino' then
  begin
    if SoDigitos(VF) then AddUnico(AConsulta.Hinos, IntToStr(StrToIntDef(VF, 0)));
  end
  else if ACampo = 'secao' then
    AddUnico(AConsulta.Secoes, VF)
  else
    AddUnico(AConsulta.Termos, VF);
end;

function EhCampo(const S: string): Boolean;
begin
  Result := (S = 'pregador') or (S = 'pr') or (S = 'ref') or (S = 'leitura') or
    (S = 'livro') or (S = 'tipo') or (S = 'ano') or (S = 'mes') or (S = 'dia') or
    (S = 'hino') or (S = 'secao') or (S = 'titulo') or (S = 'texto');
end;

procedure TDestaquesIndex.Interpretar(const AQuery: string; AConsulta: TDestConsulta);
var
  Resto, Dentro, Campo, Tok, TF, P: string;
  I, J, K, Ult, Ano, Mes, Dia, AnoAtual, MesAtual: Integer;
  Usado: array of Boolean;
  Toks: TDestTokArray;
  R: TDestRef;
  Partes: TStringList;
  Y, M, DD: Word;
begin
  AConsulta.Clear;
  DecodeDate(Date, Y, M, DD);
  AnoAtual := Y;
  MesAtual := M;



  { 1) aspas: "frase", -"excluir", campo:"valor" }
  Resto := '';
  I := 1;
  while I <= Length(AQuery) do
  begin
    if AQuery[I] = '"' then
    begin
      J := PosEx('"', AQuery, I + 1);
      if J = 0 then J := Length(AQuery) + 1;
      Dentro := Trim(Copy(AQuery, I + 1, J - I - 1));
      { prefixo imediatamente antes da aspa }
      K := Length(Resto);
      while (K > 0) and not (Resto[K] in [' ', #9]) do Dec(K);
      Campo := DestFold(Copy(Resto, K + 1, MaxInt));
      if Dentro <> '' then
      begin
        if Campo = '-' then
        begin
          AddUnico(AConsulta.Excluir, DestFold(Dentro));
          Resto := Copy(Resto, 1, K);
        end
        else if (Length(Campo) > 1) and (Campo[Length(Campo)] = ':') and
                EhCampo(Copy(Campo, 1, Length(Campo) - 1)) then
        begin
          AplicarCampo(AConsulta, Copy(Campo, 1, Length(Campo) - 1), Dentro);
          Resto := Copy(Resto, 1, K);
        end
        else
          AddUnico(AConsulta.Frases, DestFold(Dentro));
      end;
      Resto := Resto + ' ';
      I := J + 1;
    end
    else
    begin
      Resto := Resto + AQuery[I];
      Inc(I);
    end;
  end;

  { 2) campo:valor sem aspas }
  Partes := TStringList.Create;
  try
    Partes.Text := StringReplace(Trim(Resto), ' ', #13#10, [rfReplaceAll]);
    Resto := '';
    for I := 0 to Partes.Count - 1 do
    begin
      Tok := Trim(Partes[I]);
      if Tok = '' then Continue;
      K := Pos(':', Tok);
      if (K > 1) and (K < Length(Tok)) and EhCampo(DestFold(Copy(Tok, 1, K - 1))) then
        AplicarCampo(AConsulta, DestFold(Copy(Tok, 1, K - 1)), Copy(Tok, K + 1, MaxInt))
      else
        Resto := Resto + ' ' + Tok;
    end;
  finally
    Partes.Free;
  end;

  { 3) texto livre }
  TF := DestFold(Resto);
  Toks := Tokenizar(TF);
  SetLength(Usado, Length(Toks));
  for I := 0 to High(Usado) do Usado[I] := False;

  { a) pregador com titulo: "pr isaias", "pastor samuel", "ir. paulo" }
  for I := 0 to High(Toks) - 1 do
    if (not Usado[I]) and EhTituloPessoa(Toks[I].T) and not SoDigitos(Toks[I + 1].T) then
    begin
      P := ResolverPregador(Toks[I + 1].T, False);
      if P = '' then P := Toks[I + 1].T;
      AddUnico(AConsulta.Pregadores, P);
      Usado[I] := True;
      Usado[I + 1] := True;
    end;

  { b) leituras biblicas }
  I := 0;
  while I <= High(Toks) do
  begin
    if not Usado[I] then
    begin
      Ult := TentarRef(Toks, I, False, R);
      if Ult >= 0 then
      begin
        AddRef(AConsulta, R);
        for J := I to Ult do Usado[J] := True;
        I := Ult + 1;
        Continue;
      end;
    end;
    Inc(I);
  end;

  { c) hino N, ano, mes, dia da semana, periodos relativos }
  for I := 0 to High(Toks) do
  begin
    if Usado[I] then Continue;
    Tok := Toks[I].T;
    if ((Tok = 'hino') or (Tok = 'hinos')) and (I < High(Toks)) and SoDigitos(Toks[I + 1].T) then
    begin
      AddUnico(AConsulta.Hinos, IntToStr(StrToIntDef(Toks[I + 1].T, 0)));
      Usado[I] := True;
      Usado[I + 1] := True;
      Continue;
    end;
    if SoDigitos(Tok) and (Length(Tok) = 4) then
    begin
      Ano := StrToIntDef(Tok, 0);
      if (Ano >= 1950) and (Ano <= 2100) then
      begin
        AddUnico(AConsulta.Anos, Tok);
        Usado[I] := True;
        Continue;
      end;
    end;
    Mes := MesPorPalavra(Tok);
    if Mes > 0 then
    begin
      AddUnico(AConsulta.Meses, IntToStr(Mes));
      Usado[I] := True;
      Continue;
    end;
    Dia := DiaPorPalavra(Tok);
    if Dia > 0 then
    begin
      AddUnico(AConsulta.Dias, IntToStr(Dia));
      Usado[I] := True;
      Continue;
    end;
    if (I < High(Toks)) and ((Tok = 'este') or (Tok = 'esse') or (Tok = 'neste') or (Tok = 'nesse')) then
    begin
      if Toks[I + 1].T = 'ano' then
      begin
        AddUnico(AConsulta.Anos, IntToStr(AnoAtual));
        Usado[I] := True; Usado[I + 1] := True;
        Continue;
      end;
      if Toks[I + 1].T = 'mes' then
      begin
        AddUnico(AConsulta.Meses, IntToStr(MesAtual));
        AddUnico(AConsulta.Anos, IntToStr(AnoAtual));
        Usado[I] := True; Usado[I + 1] := True;
        Continue;
      end;
    end;
    if (I < High(Toks)) and (Toks[I + 1].T = 'passado') then
    begin
      if Tok = 'ano' then
      begin
        AddUnico(AConsulta.Anos, IntToStr(AnoAtual - 1));
        Usado[I] := True; Usado[I + 1] := True;
        Continue;
      end;
      if Tok = 'mes' then
      begin
        if MesAtual = 1 then
        begin
          AddUnico(AConsulta.Meses, '12');
          AddUnico(AConsulta.Anos, IntToStr(AnoAtual - 1));
        end
        else
        begin
          AddUnico(AConsulta.Meses, IntToStr(MesAtual - 1));
          AddUnico(AConsulta.Anos, IntToStr(AnoAtual));
        end;
        Usado[I] := True; Usado[I + 1] := True;
        Continue;
      end;
    end;
  end;

  { d) restante: exclusao, tipo, pregador pelo nome, termos }
  for I := 0 to High(Toks) do
  begin
    if Usado[I] then Continue;
    Tok := Toks[I].T;
    if (Length(Tok) > 1) and (Tok[1] = '-') then
    begin
      AddUnico(AConsulta.Excluir, Copy(Tok, 2, MaxInt));
      Continue;
    end;
    if (Tok = 'santa') or (Tok = 'santas') then
    begin
      if (I < High(Toks)) and (TipoPorPalavra(Toks[I + 1].T) = 'ceia') then Continue;
    end;
    P := TipoPorPalavra(Tok);
    if P <> '' then
    begin
      AddUnico(AConsulta.Tipos, P);
      Continue;
    end;
    if EhStopword(Tok) or EhTituloPessoa(Tok) or (Length(Tok) < 2) then Continue;
    if (AConsulta.Pregadores.Count = 0) and (Length(Tok) >= 4) then
    begin
      P := ResolverPregador(Tok, True);
      if P <> '' then
      begin
        AddUnico(AConsulta.Pregadores, P);
        Continue;
      end;
    end;
    AddUnico(AConsulta.Termos, Tok);
    if (I = High(Toks)) and (AQuery <> '') and not (AQuery[Length(AQuery)] in [' ', #9]) then
      AConsulta.TermoParcial := Tok;
  end;
end;

{ ordena por Score desc, data desc }
procedure OrdenarResultados(var A: TDestResultadoArray; L, R: Integer);
var
  I, J: Integer;
  PScore: Double;
  PData: TDateTime;
  T: TDestResultado;

  function Antes(const X: TDestResultado): Boolean;
  begin
    Result := (X.Score > PScore) or ((X.Score = PScore) and (X.Doc.DataRef > PData));
  end;

  function Depois(const X: TDestResultado): Boolean;
  begin
    Result := (X.Score < PScore) or ((X.Score = PScore) and (X.Doc.DataRef < PData));
  end;

begin
  repeat
    I := L;
    J := R;
    PScore := A[(L + R) shr 1].Score;
    PData := A[(L + R) shr 1].Doc.DataRef;
    repeat
      while Antes(A[I]) do Inc(I);
      while Depois(A[J]) do Dec(J);
      if I <= J then
      begin
        T := A[I];
        A[I] := A[J];
        A[J] := T;
        Inc(I);
        Dec(J);
      end;
    until I > J;
    if L < J then OrdenarResultados(A, L, J);
    L := I;
  until I >= R;
end;

function TDestaquesIndex.Buscar(AConsulta: TDestConsulta; ASinonimos, AFuzzy: Boolean): TDestResultadoArray;
var
  I, J, K, N, NH, NR, Q: Integer;
  D: TDestDoc;
  Ok, Achou: Boolean;
  Score, MaxScore: Double;
  Hits: TDestHitArray;
  RefsHit: TDestRefArray;
  Vars: TStringList;
  Y, M, Dd: Word;
  T: string;

  procedure AddHit(const S: string; AFz: Boolean; APref: Boolean = False);
  begin
    SetLength(Hits, NH + 1);
    Hits[NH].S := S;
    Hits[NH].Fuzzy := AFz;
    Hits[NH].Prefixo := APref;
    Inc(NH);
  end;

begin
  SetLength(Result, 0);
  N := 0;
  Vars := TStringList.Create;
  try
    for I := 0 to FDocs.Count - 1 do
    begin
      D := Docs[I];
      Score := 0;
      NH := 0;
      SetLength(Hits, 0);
      NR := 0;
      SetLength(RefsHit, 0);

      if AConsulta.Pregadores.Count > 0 then
      begin
        Ok := False;
        for J := 0 to AConsulta.Pregadores.Count - 1 do
          if Pos(DestFold(AConsulta.Pregadores[J]), D.PregadorF) > 0 then Ok := True;
        if not Ok then Continue;
        Score := Score + 4;
      end;

      Ok := True;
      for J := 0 to AConsulta.Tipos.Count - 1 do
        if not D.TemTipo(AConsulta.Tipos[J]) then Ok := False;
      if not Ok then Continue;
      if AConsulta.Tipos.Count > 0 then Score := Score + 3;

      if (AConsulta.Anos.Count + AConsulta.Meses.Count + AConsulta.Dias.Count) > 0 then
      begin
        if D.DataRef <= 0 then Continue;
        DecodeDate(D.DataRef, Y, M, Dd);
        if (AConsulta.Anos.Count > 0) and (AConsulta.Anos.IndexOf(IntToStr(Y)) < 0) then Continue;
        if (AConsulta.Meses.Count > 0) and (AConsulta.Meses.IndexOf(IntToStr(M)) < 0) then Continue;
        if (AConsulta.Dias.Count > 0) and (AConsulta.Dias.IndexOf(IntToStr(D.DiaSemana)) < 0) then Continue;
      end;

      Ok := True;
      for J := 0 to AConsulta.Hinos.Count - 1 do
        if Pos(';' + AConsulta.Hinos[J] + ';', D.Hinos) = 0 then Ok := False;
      if not Ok then Continue;
      for J := 0 to AConsulta.Hinos.Count - 1 do AddHit('hino ' + AConsulta.Hinos[J], False);

      Ok := True;
      for J := 0 to AConsulta.Secoes.Count - 1 do
        if Pos(AConsulta.Secoes[J], D.Secoes) = 0 then Ok := False;
      if not Ok then Continue;

      Ok := True;
      for J := 0 to AConsulta.Excluir.Count - 1 do
        if ContemTermo(D.FullF, AConsulta.Excluir[J]) then Ok := False;
      if not Ok then Continue;

      Ok := True;
      for J := 0 to AConsulta.Frases.Count - 1 do
        if Pos(AConsulta.Frases[J], D.FullF) = 0 then Ok := False;
      if not Ok then Continue;
      for J := 0 to AConsulta.Frases.Count - 1 do
      begin
        AddHit(AConsulta.Frases[J], False);
        Score := Score + 6;
        if Pos(AConsulta.Frases[J], D.TituloF) > 0 then Score := Score + 4;
      end;

      Ok := True;
      for Q := 0 to High(AConsulta.Refs) do
      begin
        Achou := False;
        for J := 0 to High(D.Refs) do
          if DestRefBate(AConsulta.Refs[Q], D.Refs[J]) then
          begin
            Achou := True;
            SetLength(RefsHit, NR + 1);
            RefsHit[NR] := D.Refs[J];
            Inc(NR);
            Score := Score + 8;
          end;
        if not Achou then
        begin
          Ok := False;
          Break;
        end;
      end;
      if not Ok then Continue;

      for Q := 0 to AConsulta.Termos.Count - 1 do
      begin
        T := AConsulta.Termos[Q];
        Vars.Clear;
        if ASinonimos then
          Vars.Text := StringReplace(Sinonimos(T), '|', #13#10, [rfReplaceAll])
        else
          Vars.Add(T);
        Achou := False;
        if (T = AConsulta.TermoParcial) and (Length(T) <= 3) then
        begin
          { ainda digitando: "sa" vale como inicio de palavra }
          if ContemPrefixo(D.FullF, T) then
          begin
            Achou := True;
            AddHit(T, False, True);
            Score := Score + 1;
          end;
          Vars.Clear;
        end;
        for K := 0 to Vars.Count - 1 do
          if ContemTermo(D.FullF, Vars[K]) then
          begin
            Achou := True;
            AddHit(Vars[K], False);
            if Pos(Vars[K], D.TituloF) > 0 then Score := Score + 5;
            Score := Score + ContarOcorrencias(D.FullF, Vars[K], 4);
          end;
        if (not Achou) and AFuzzy and (Length(T) >= 4) then
          for K := 0 to D.Palavras.Count - 1 do
            if (Abs(Length(D.Palavras[K]) - Length(T)) <= 1) and
               (D.Palavras[K][1] = T[1]) and
               (DistanciaEdicao(D.Palavras[K], T) <= 1) then
            begin
              Achou := True;
              AddHit(D.Palavras[K], True);
              Score := Score + 1;
            end;
        if not Achou then
        begin
          Ok := False;
          Break;
        end;
      end;
      if not Ok then Continue;

      { leve preferencia pelos mais recentes }
      if D.DataRef > 0 then
        Score := Score + (D.DataRef - EncodeDate(2000, 1, 1)) / 100000;

      SetLength(Result, N + 1);
      Result[N].Doc := D;
      Result[N].Score := Score;
      Result[N].Hits := Hits;
      Result[N].RefsHit := RefsHit;
      Inc(N);
    end;
  finally
    Vars.Free;
  end;

  if N > 1 then OrdenarResultados(Result, 0, N - 1);
  MaxScore := 0;
  for I := 0 to N - 1 do
    if Result[I].Score > MaxScore then MaxScore := Result[I].Score;
  for I := 0 to N - 1 do
  begin
    if (MaxScore <= 0) or AConsulta.Vazia then
      Result[I].Pct := 0
    else
    begin
      Result[I].Pct := Round(100 * Result[I].Score / MaxScore);
      if Result[I].Pct < 5 then Result[I].Pct := 5;
    end;
  end;
end;

{------------------------------------------------------------------------------}
{ Realce e trechos                                                             }
{------------------------------------------------------------------------------}

function DestSpansLinha(const ALinhaF: string; ALinha: Integer; const ARes: TDestResultado): TDestSpanArray;
var
  Tmp: TDestSpanArray;
  N, I, J, P, L, M: Integer;
  T: TDestSpan;
  Ok: Boolean;

  procedure Add(AIni, ALen: Integer; AKind: TDestSpanKind);
  begin
    SetLength(Tmp, N + 1);
    Tmp[N].Ini := AIni;
    Tmp[N].Len := ALen;
    Tmp[N].Kind := AKind;
    Inc(N);
  end;

begin
  N := 0;
  SetLength(Tmp, 0);
  for I := 0 to High(ARes.Hits) do
  begin
    L := Length(ARes.Hits[I].S);
    if L = 0 then Continue;
    P := Pos(ARes.Hits[I].S, ALinhaF);
    while P > 0 do
    begin
      if ARes.Hits[I].Prefixo then
        Ok := (P = 1) or not EhAlfaNum(ALinhaF[P - 1])
      else
        Ok := (L > 3) or (((P = 1) or not EhAlfaNum(ALinhaF[P - 1])) and
          ((P + L > Length(ALinhaF)) or not EhAlfaNum(ALinhaF[P + L])));
      if Ok then
      begin
        if ARes.Hits[I].Fuzzy then Add(P, L, dskFuzzy) else Add(P, L, dskMark);
      end;
      P := PosEx(ARes.Hits[I].S, ALinhaF, P + L);
    end;
  end;
  if ALinha >= 0 then
    for I := 0 to High(ARes.RefsHit) do
      if ARes.RefsHit[I].Linha = ALinha then
        Add(ARes.RefsHit[I].PosIni, ARes.RefsHit[I].PosFim - ARes.RefsHit[I].PosIni, dskRef);

  { ordena por inicio e funde sobreposicoes }
  for I := 1 to N - 1 do
  begin
    T := Tmp[I];
    J := I - 1;
    while (J >= 0) and (Tmp[J].Ini > T.Ini) do
    begin
      Tmp[J + 1] := Tmp[J];
      Dec(J);
    end;
    Tmp[J + 1] := T;
  end;
  SetLength(Result, 0);
  M := 0;
  for I := 0 to N - 1 do
  begin
    if (M > 0) and (Tmp[I].Ini <= Result[M - 1].Ini + Result[M - 1].Len) then
    begin
      if Tmp[I].Ini + Tmp[I].Len > Result[M - 1].Ini + Result[M - 1].Len then
        Result[M - 1].Len := Tmp[I].Ini + Tmp[I].Len - Result[M - 1].Ini;
      if Tmp[I].Kind = dskRef then Result[M - 1].Kind := dskRef;
    end
    else
    begin
      SetLength(Result, M + 1);
      Result[M] := Tmp[I];
      Inc(M);
    end;
  end;
end;

function DestTrechos(const ARes: TDestResultado; AMax: Integer): TList;
var
  I: Integer;
  D: TDestDoc;
begin
  Result := TList.Create;
  D := ARes.Doc;
  for I := 0 to High(D.Linhas) do
  begin
    if Result.Count >= AMax then Break;
    if D.Linhas[I].EhSecao or (Trim(D.Linhas[I].Texto) = '') then Continue;
    if Length(DestSpansLinha(D.Linhas[I].Folded, I, ARes)) > 0 then
      Result.Add(Pointer(I));
  end;
  if Result.Count = 0 then
    for I := 0 to High(D.Linhas) do
      if not D.Linhas[I].EhSecao and (Trim(D.Linhas[I].Texto) <> '') then
      begin
        Result.Add(Pointer(I));
        if Result.Count >= AMax then Break;
      end;
end;

initialization

finalization
  GAliasCompleto.Free;
  GAliasAbrev.Free;

end.
