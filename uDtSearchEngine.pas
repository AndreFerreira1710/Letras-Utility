unit uDtSearchEngine;

{==============================================================================
  Motor de Pesquisa e Ranqueamento dtSearch - Letras Utility
  ---------------------------------------------------------------------------
  Implementa semantica e pontuacao compativeis com dtSearch:
   - Tokenizacao por fronteira de palavra completa (sem substring Pos)
   - Regra booleana dtSearch: palavras adjacentes sem conector formam
     sequencia exata (frase contigua ordenada), ex.: no ceu nao entra
   - Operadores: AND, OR, NOT, AND NOT, W/N, NOT W/N, PRE/N, (...), "...",
     +obrigatorio, -excluido, campo contains (...), xfirstword, xlastword,
     pesos :N (1..5 -> boost min(N^2, 25)) e curingas * / ?
   - Opcoes: Ignorar acentos, Sinonimos biblicos, Stemming PT-BR e Fuzziness
   - Ranqueamento por relevancia (CalcTreeScore + calcScores: bonus por
     sequencia/proximidade, peso por posicao inicial, peso de campo e
     normalizacao por raiz da contagem de palavras em 1..100%)
   - Lista de palavras indexadas ao vivo filtravel por escopo de hinarios
==============================================================================}

interface

uses
  Classes, SysUtils, Math, uTextoUtils;

type
  TDtSearchMode = (
    dtmBoolean,      // 0: Booleana dtSearch (default: espaco = frase contigua)
    dtmAllWords,     // 1: Todas as Palavras (AND em qualquer ordem)
    dtmAnyWords,     // 2: Qualquer Palavra (OR / +obrigatorio / -excluido)
    dtmExactPhrase   // 3: Frase Exata contigua
  );

  TDtSortMode = (
    dtsRelevance,       // Score % DESC, Hits DESC, Numero, Titulo
    dtsHymnNumberTitle, // Numero ASC, Titulo ASC
    dtsHitsCount        // Hits DESC, Score % DESC, Numero, Titulo
  );

  TDtFieldKind = (
    dfAny,
    dfNumero,
    dfTitulo,
    dfAutor,
    dfPasta,
    dfLetra
  );

  TDtSearchOptions = record
    Mode: TDtSearchMode;
    FieldScope: TDtFieldKind;
    SemAcentos: Boolean;
    UsarSinonimos: Boolean;
    UsarStemming: Boolean;
    Fuzziness: Integer;      // 0..10 (0 = desativado)
    SortMode: TDtSortMode;
  end;

  TDtDocToken = record
    ExactLower: string;      // Minusculo preservando acentos
    Folded: string;          // Minusculo sem acentos
    Ordinal: Integer;        // Indice ordinal no documento (com gap entre campos)
    Field: TDtFieldKind;
    FieldOrdinal: Integer;
    IsFieldFirst: Boolean;
    IsFieldLast: Boolean;
  end;
  TDtDocTokenArray = array of TDtDocToken;

  TDtHitPos = record
    Ordinal: Integer;
    Field: TDtFieldKind;
    TermWeight: Integer;
  end;
  TDtHitArray = array of TDtHitPos;

  TDtSpan = record
    StartOrd: Integer;
    EndOrd: Integer;
    Field: TDtFieldKind;
  end;
  TDtSpanArray = array of TDtSpan;

  TDtSearchResult = record
    IdHino: Integer;
    Numero: string;
    Titulo: string;
    Autor: string;
    Pasta: string;
    ScorePercent: Integer;   // 1..100
    HitsCount: Integer;
    RawScore: Double;
    BestOrdinal: Integer;
    Snippet: string;
  end;
  TDtSearchResultArray = array of TDtSearchResult;

  TDtWordFreqItem = record
    Word: string;
    TotalCount: Integer;
    DocCount: Integer;
  end;
  TDtWordFreqArray = array of TDtWordFreqItem;

  TDtIndexedDoc = class
  public
    DocIndex: Integer;
    IdHino: Integer;
    Numero: string;
    NumeroInt: Integer;
    Titulo: string;
    Autor: string;
    Pasta: string;
    CaminhoArquivo: string;
    LetraTexto: string;
    Tokens: TDtDocTokenArray;
    TokenCount: Integer;
    TotalWordCount: Integer;
    procedure BuildTokens(const ANumero, ATitulo, AAutor, APasta, ALetra: string);
  end;

  TDtWordPosting = record
    DocIndex: Integer;
    Freq: Integer;
  end;

  TDtWordEntry = record
    FoldedWord: string;
    TotalCount: Integer;
    Postings: array of TDtWordPosting;
    PostingCount: Integer;
  end;

  { No da Arvore Sintatica (AST) de consulta dtSearch }
  TDtNodeKind = (
    nkMatchAll,
    nkTerm,
    nkPhrase,
    nkFirstWord,
    nkLastWord,
    nkAnd,
    nkOr,
    nkAndNot,
    nkNot,
    nkWithin,      // A W/N B
    nkPre,         // A PRE/N B
    nkNotWithin,   // A NOT W/N B
    nkFieldFilter  // campo contains (expr)
  );

  TDtQueryNode = class
  public
    Kind: TDtNodeKind;
    Text: string;
    Terms: TStringList;
    ProxDist: Integer;
    TermWeight: Integer;
    FieldFilter: TDtFieldKind;
    IsQuoted: Boolean;
    AllowPrefix: Boolean;
    TermAllowPrefix: array of Boolean;
    Left: TDtQueryNode;
    Right: TDtQueryNode;
    constructor Create(AKind: TDtNodeKind);
    destructor Destroy; override;
  end;

  TDtSearchIndex = class
  private
    FDocs: TList;                 // Lista de TDtIndexedDoc
    FWords: array of TDtWordEntry;
    FWordCount: Integer;
    FHashSlots: array of Integer; // Hash FNV-1a aberto (-1 = vazio)
    FHashMask: Integer;
    procedure RehashWords(ANewCapacityPow2: Integer);
    function FindWordSlot(const AFoldedWord: string; out ASlot: Integer): Integer;
    function AddOrGetWordEntry(const AFoldedWord: string): Integer;
    procedure AddDocWordPosting(ADocIdx: Integer; const AFoldedWord: string);
    procedure AnnotateQueryPrefixes(ARoot: TDtQueryNode; const ARawQuery: string);
    procedure CollectHighlightTerms(ANode: TDtQueryNode; AOut: TStrings);
    function EvalNode(ADoc: TDtIndexedDoc; ANode: TDtQueryNode;
      const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
      out AMatched: Boolean; out ASpans: TDtSpanArray;
      out AHits: TDtHitArray; out ATreeScore: Double): Boolean;
    function MatchSingleTermInDoc(ADoc: TDtIndexedDoc; const ARawTerm: string;
      const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
      ATermWeight: Integer; AAllowPrefix: Boolean; out ASpans: TDtSpanArray;
      out AHits: TDtHitArray; out AMatchIsExact: Boolean): Boolean;
    function MatchPhraseInDoc(ADoc: TDtIndexedDoc; ANode: TDtQueryNode;
      const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
      ATermWeight: Integer; out ASpans: TDtSpanArray;
      out AHits: TDtHitArray; out AMatchIsExact: Boolean): Boolean;
    function ComputeRawScore(ADoc: TDtIndexedDoc; var AHits: TDtHitArray;
      ABaseTreeScore: Double; AUseCluster: Boolean): Double;
    function GetDocCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AddDocument(AIdHino: Integer; const ANumero, ATitulo, AAutor,
      APasta, ACaminhoArquivo, ALetraTexto: string): TDtIndexedDoc;
    procedure Search(const AQueryText: string; const AOpts: TDtSearchOptions;
      APastasPermitidas: TStrings; out AResults: TDtSearchResultArray;
      out ATotalHitsAll: Integer; out AParseError: string);
    procedure GetWordFrequencies(APastasPermitidas: TStrings;
      const AFiltroPrefixo: string; AMaxItens: Integer;
      AIgnorarStopWordsCurtas: Boolean; out AFreqs: TDtWordFreqArray);
    procedure ExtractHighlightTokens(const AQueryText: string;
      const AOpts: TDtSearchOptions; AOutTokens: TStrings);
    property DocCount: Integer read GetDocCount;
  end;

  { Lexer / Parser publico }
  TDtTokenType = (
    tkEof,
    tkWord,
    tkPhrase,
    tkLParen,
    tkRParen,
    tkAnd,
    tkOr,
    tkNot,
    tkWithin,
    tkPre,
    tkNotWithin,
    tkContains
  );

  TDtLexToken = record
    Kind: TDtTokenType;
    Raw: string;
    ProxN: Integer;
    Weight: Integer;
    UnaryPrefix: Char; // #0, '+', '-'
    IsQuoted: Boolean;
  end;

  TDtQueryParser = class
  private
    FTokens: array of TDtLexToken;
    FPos: Integer;
    FLastError: string;
    procedure TokenizeInput(const AQuery: string; ABooleanOperators: Boolean);
    function Current: TDtLexToken;
    function Peek(AOffset: Integer): TDtLexToken;
    procedure Advance;
    function ParseOr: TDtQueryNode;
    function ParseAnd: TDtQueryNode;
    function ParseNot: TDtQueryNode;
    function ParseProximity: TDtQueryNode;
    function ParsePrimary: TDtQueryNode;
    function TryFieldPrefix(const AWord: string; out AField: TDtFieldKind): Boolean;
  public
    function Parse(const AQuery: string; AMode: TDtSearchMode;
      out AError: string): TDtQueryNode;
  end;

{ Utilitarios publicos }
function DtDefaultOptions: TDtSearchOptions;
function DtFoldWord(const S: string): string;
function DtLowerKeepAccents(const S: string): string;
function DtStemPortuguese(const AFoldedWord: string): string;
function DtGlobMatch(const APattern, AText: string): Boolean;
function DtLevenshteinMax(const A, B: string; AMaxDist: Integer): Boolean;
procedure DtExpandSynonyms(const AFoldedWord: string; AOut: TStrings);
function DtTokenMatchesHighlight(const ADocTokenExact, ADocTokenFold,
  AQueryTerm: string; const AOpts: TDtSearchOptions): Boolean;
function DtModeToName(AMode: TDtSearchMode): string;

implementation

const
  FIELD_POS_GAP = 2;

type
  TSinGrupo = array of string;

var
  G_Sinonimos: array of TSinGrupo;
  G_SinonimosPronto: Boolean = False;

procedure AddSinGroup(const AWords: array of string);
var
  Idx, I: Integer;
begin
  Idx := Length(G_Sinonimos);
  SetLength(G_Sinonimos, Idx + 1);
  SetLength(G_Sinonimos[Idx], Length(AWords));
  for I := 0 to High(AWords) do
    G_Sinonimos[Idx][I] := DtFoldWord(AWords[I]);
end;

procedure InitSinonimos;
begin
  if G_SinonimosPronto then Exit;
  AddSinGroup(['deus', 'senhor', 'jeova', 'pai', 'altissimo', 'onipotente', 'criador', 'eterno']);
  AddSinGroup(['jesus', 'cristo', 'salvador', 'redentor', 'mestre', 'cordeiro', 'messias', 'emanuel', 'nazareno']);
  AddSinGroup(['espirito', 'consolador', 'paracleto', 'pneuma']);
  AddSinGroup(['ceu', 'ceus', 'paraiso', 'gloria', 'siao', 'jerusalem', 'mansao', 'lar']);
  AddSinGroup(['cruz', 'calvario', 'madeiro', 'golgota']);
  AddSinGroup(['sangue', 'redencao', 'remissao', 'expiacao']);
  AddSinGroup(['pecado', 'pecados', 'iniquidade', 'transgressao', 'culpa', 'mal', 'trevas']);
  AddSinGroup(['amor', 'caridade', 'graca', 'misericordia', 'compaixao', 'bondade']);
  AddSinGroup(['fe', 'crenca', 'confianca', 'esperanca', 'crer']);
  AddSinGroup(['alegria', 'gozo', 'jubilo', 'regozijo', 'felicidade', 'contentamento']);
  AddSinGroup(['louvor', 'louvar', 'adoracao', 'adorar', 'cantico', 'hosana', 'aleluia', 'cantar']);
  AddSinGroup(['igreja', 'noiva', 'esposa', 'rebanho', 'santos', 'crentes', 'fieis']);
  AddSinGroup(['oracao', 'orar', 'prece', 'suplica', 'clamor', 'rogar']);
  AddSinGroup(['vencer', 'vitoria', 'triunfo', 'triunfar', 'conquistar']);
  AddSinGroup(['paz', 'descanso', 'repouso', 'calma', 'quietude']);
  AddSinGroup(['luz', 'brilho', 'resplendor', 'estrela', 'sol']);
  AddSinGroup(['morte', 'sepulcro', 'tumulo', 'luto', 'morrer']);
  AddSinGroup(['vida', 'viver', 'eterno', 'eterna', 'eternidade', 'sempre']);
  AddSinGroup(['entra', 'entrar', 'entrai', 'ingressar', 'entrou']);
  G_SinonimosPronto := True;
end;

function DtDefaultOptions: TDtSearchOptions;
begin
  Result.Mode := dtmBoolean;
  Result.FieldScope := dfAny;
  Result.SemAcentos := True;
  Result.UsarSinonimos := False;
  Result.UsarStemming := False;
  Result.Fuzziness := 0;
  Result.SortMode := dtsRelevance;
end;

function DtLowerKeepAccents(const S: string): string;
var
  I, L: Integer;
  B: Byte;
begin
  L := Length(S);
  if L = 0 then
  begin
    Result := '';
    Exit;
  end;
  SetLength(Result, L);
  for I := 1 to L do
  begin
    B := Byte(S[I]);
    if (B >= Ord('A')) and (B <= Ord('Z')) then
      Result[I] := Char(B + 32)
    else if ((B >= 192) and (B <= 214)) or ((B >= 216) and (B <= 222)) then
      Result[I] := Char(B + 32)
    else if B = 138 then
      Result[I] := Char(154)
    else if B = 142 then
      Result[I] := Char(158)
    else if B = 159 then
      Result[I] := Char(255)
    else
      Result[I] := S[I];
  end;
end;

function DtFoldWord(const S: string): string;
var
  I, L: Integer;
  B: Byte;
  Folded: string;
begin
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  Folded := RemoverAcentos(S);
  L := Length(Folded);
  SetLength(Result, L);
  for I := 1 to L do
  begin
    B := Byte(Folded[I]);
    if (B >= Ord('A')) and (B <= Ord('Z')) then
      Result[I] := Char(B + 32)
    else
      Result[I] := Folded[I];
  end;
end;

function IsTokenWordChar(C: Char): Boolean;
var
  B: Byte;
begin
  B := Byte(C);
  Result :=
    ((B >= Ord('a')) and (B <= Ord('z'))) or
    ((B >= Ord('A')) and (B <= Ord('Z'))) or
    ((B >= Ord('0')) and (B <= Ord('9'))) or
    ((B >= 192) and (B <> 215) and (B <> 247)) or
    (B in [138, 140, 142, 154, 156, 158, 159]);
end;

function EndsWithStr(const S, Suffix: string): Boolean;
var
  LS, LSuf: Integer;
begin
  LS := Length(S);
  LSuf := Length(Suffix);
  if LS < LSuf then
    Result := False
  else
    Result := Copy(S, LS - LSuf + 1, LSuf) = Suffix;
end;

function DtStemPortuguese(const AFoldedWord: string): string;
var
  W: string;
  L: Integer;
  function TryStrip(const Suf: string; MinStem: Integer; const Repl: string = ''): Boolean;
  begin
    Result := False;
    if (Length(W) - Length(Suf) >= MinStem) and EndsWithStr(W, Suf) then
    begin
      W := Copy(W, 1, Length(W) - Length(Suf)) + Repl;
      Result := True;
    end;
  end;
begin
  W := AFoldedWord;
  L := Length(W);
  if L <= 3 then
  begin
    Result := W;
    Exit;
  end;

  // Protege palavras curtas / nomes biblicos em -us (deus, jesus, lucas, etc.)
  if EndsWithStr(W, 'us') and (L <= 6) then
  begin
    Result := W;
    Exit;
  end;

  // Etapa 1: Plural e flexoes nominais
  if not TryStrip('oes', 3, 'ao') then
  if not TryStrip('aes', 3, 'ao') then
  if not TryStrip('aos', 3, 'ao') then
  if not TryStrip('ns', 3, 'm') then
  if not TryStrip('ais', 3, 'al') then
  if not TryStrip('eis', 3, 'el') then
  if not TryStrip('ois', 3, 'ol') then
  if not TryStrip('uis', 3, 'ul') then
  if (L >= 4) and (W[L] = 's') and not (W[L - 1] in ['s', 'u']) then
    W := Copy(W, 1, L - 1);

  // Etapa 2: Adverbio e sufixos nominais/verbais longos
  TryStrip('mente', 4);
  if not TryStrip('dora', 3) then
    TryStrip('dor', 3);

  if not TryStrip('ando', 2) then
  if not TryStrip('endo', 2) then
  if not TryStrip('indo', 2) then
  if not TryStrip('avam', 2) then
  if not TryStrip('aram', 2) then
  if not TryStrip('eram', 2) then
  if not TryStrip('iram', 2) then
  if not TryStrip('aria', 2) then
  if not TryStrip('eria', 2) then
  if not TryStrip('iria', 2) then
  if not TryStrip('arao', 2) then
  if not TryStrip('erao', 2) then
  if not TryStrip('irao', 2) then
  if not TryStrip('ava', 2) then
  if not TryStrip('iam', 3) then
  if not TryStrip('ado', 3) then
  if not TryStrip('ido', 3) then
  if not TryStrip('ou', 2) then
  if not TryStrip('eu', 2) then
  if not TryStrip('iu', 2) then
  if not TryStrip('ei', 2) then
  if not TryStrip('ar', 2) then
  if not TryStrip('er', 2) then
  if not TryStrip('ir', 2) then
  if not TryStrip('am', 2) then
  if not TryStrip('em', 3) then
  begin
    L := Length(W);
    if (L >= 5) and (W[L] in ['a', 'e', 'o']) then
      W := Copy(W, 1, L - 1);
  end;

  Result := W;
end;

function DtGlobMatch(const APattern, AText: string): Boolean;
var
  P, T, StarP, MatchT, LP, LT: Integer;
begin
  P := 1;
  T := 1;
  StarP := 0;
  MatchT := 1;
  LP := Length(APattern);
  LT := Length(AText);

  while T <= LT do
  begin
    if (P <= LP) and ((APattern[P] = '?') or (APattern[P] = AText[T])) then
    begin
      Inc(P);
      Inc(T);
    end
    else if (P <= LP) and (APattern[P] = '*') then
    begin
      StarP := P;
      MatchT := T;
      Inc(P);
    end
    else if StarP > 0 then
    begin
      P := StarP + 1;
      Inc(MatchT);
      T := MatchT;
    end
    else
    begin
      Result := False;
      Exit;
    end;
  end;

  while (P <= LP) and (APattern[P] = '*') do
    Inc(P);

  Result := P > LP;
end;

function DtLevenshteinMax(const A, B: string; AMaxDist: Integer): Boolean;
var
  LA, LB, I, J, Cost, RowMin, TransCost: Integer;
  Prev2, Prev, Cur: array of Integer;
begin
  LA := Length(A);
  LB := Length(B);
  if Abs(LA - LB) > AMaxDist then
  begin
    Result := False;
    Exit;
  end;
  if A = B then
  begin
    Result := True;
    Exit;
  end;
  if AMaxDist <= 0 then
  begin
    Result := False;
    Exit;
  end;

  SetLength(Prev2, LB + 1);
  SetLength(Prev, LB + 1);
  SetLength(Cur, LB + 1);
  for J := 0 to LB do
  begin
    Prev2[J] := J;
    Prev[J] := J;
  end;

  for I := 1 to LA do
  begin
    Cur[0] := I;
    RowMin := Cur[0];
    for J := 1 to LB do
    begin
      if A[I] = B[J] then
        Cost := 0
      else
        Cost := 1;
      Cur[J] := Min(Min(Prev[J] + 1, Cur[J - 1] + 1), Prev[J - 1] + Cost);
      if (I > 1) and (J > 1) and (A[I] = B[J - 1]) and (A[I - 1] = B[J]) then
      begin
        TransCost := Prev2[J - 2] + Cost;
        if TransCost < Cur[J] then
          Cur[J] := TransCost;
      end;
      if Cur[J] < RowMin then
        RowMin := Cur[J];
    end;
    if RowMin > AMaxDist then
    begin
      Result := False;
      Exit;
    end;
    for J := 0 to LB do
    begin
      Prev2[J] := Prev[J];
      Prev[J] := Cur[J];
    end;
  end;
  Result := Prev[LB] <= AMaxDist;
end;

procedure DtExpandSynonyms(const AFoldedWord: string; AOut: TStrings);
var
  I, J, K: Integer;
  Target: string;
begin
  InitSinonimos;
  Target := DtFoldWord(AFoldedWord);
  if Target = '' then Exit;
  if AOut.IndexOf(Target) < 0 then
    AOut.Add(Target);

  for I := 0 to High(G_Sinonimos) do
  begin
    for J := 0 to High(G_Sinonimos[I]) do
    begin
      if G_Sinonimos[I][J] = Target then
      begin
        for K := 0 to High(G_Sinonimos[I]) do
          if AOut.IndexOf(G_Sinonimos[I][K]) < 0 then
            AOut.Add(G_Sinonimos[I][K]);
        Break;
      end;
    end;
  end;
end;

function DtModeToName(AMode: TDtSearchMode): string;
begin
  case AMode of
    dtmBoolean:     Result := 'Booleana dtSearch';
    dtmAllWords:    Result := 'Todas as Palavras';
    dtmAnyWords:    Result := 'Qualquer Palavra';
    dtmExactPhrase: Result := 'Frase Exata';
  else
    Result := 'dtSearch';
  end;
end;

function EffectiveFuzzyBudget(AFuzziness, ATermLen: Integer): Integer;
begin
  if (AFuzziness <= 0) or (ATermLen < 3) then
    Result := 0
  else if ATermLen < 4 then
    Result := Min(1, AFuzziness)
  else if ATermLen < 6 then
    Result := Min(IfThen(AFuzziness >= 3, 2, 1), AFuzziness)
  else
    Result := Min(3, (AFuzziness + 1) div 2);
end;

function DtHasStrictPrefix(const AText, APrefix: string): Boolean;
var
  LP, I: Integer;
begin
  LP := Length(APrefix);
  if (LP = 0) or (Length(AText) <= LP) then
  begin
    Result := False;
    Exit;
  end;
  for I := 1 to LP do
    if AText[I] <> APrefix[I] then
    begin
      Result := False;
      Exit;
    end;
  Result := True;
end;

function MatchTokenCoreEx(const ADocExact, ADocFold, AQueryExact, AQueryFold,
  AQueryStem: string; const AOpts: TDtSearchOptions;
  ASynList: TStrings; AHasWildcard, AAllowPrefix: Boolean;
  out AIsExact: Boolean): Boolean;
var
  I, Budget: Integer;
  DocVal, QueryVal: string;
begin
  AIsExact := False;
  if AOpts.SemAcentos then
  begin
    DocVal := ADocFold;
    QueryVal := AQueryFold;
  end
  else
  begin
    DocVal := ADocExact;
    QueryVal := AQueryExact;
  end;

  if DocVal = '' then
  begin
    Result := False;
    Exit;
  end;

  if AHasWildcard then
  begin
    Result := DtGlobMatch(QueryVal, DocVal);
    if Result then
      AIsExact := True;
    Exit;
  end;

  if DocVal = QueryVal then
  begin
    AIsExact := True;
    Result := True;
    Exit;
  end;

  if AOpts.UsarSinonimos and (ASynList <> nil) then
  begin
    for I := 0 to ASynList.Count - 1 do
      if ADocFold = ASynList[I] then
      begin
        AIsExact := True;
        Result := True;
        Exit;
      end;
  end;

  if AOpts.UsarStemming and (Length(AQueryFold) >= 4) and (Length(ADocFold) >= 4) then
  begin
    if DtStemPortuguese(ADocFold) = AQueryStem then
    begin
      if AOpts.SemAcentos then
      begin
        AIsExact := True;
        Result := True;
        Exit;
      end
      else
      begin
        // Com acento estrito ativo, exige ao menos o prefixo base identico
        Result := (Length(ADocExact) >= 3) and (Length(AQueryExact) >= 3) and
                  (Copy(ADocExact, 1, 3) = Copy(AQueryExact, 1, 3));
        if Result then
        begin
          AIsExact := True;
          Exit;
        end;
      end;
    end;
  end;

  if AAllowPrefix and DtHasStrictPrefix(DocVal, QueryVal) then
  begin
    AIsExact := False;
    Result := True;
    Exit;
  end;

  Budget := EffectiveFuzzyBudget(AOpts.Fuzziness, Length(QueryVal));
  if Budget > 0 then
  begin
    if DtLevenshteinMax(QueryVal, DocVal, Budget) then
    begin
      AIsExact := False;
      Result := True;
      Exit;
    end;
  end;

  Result := False;
end;

function MatchTokenCore(const ADocExact, ADocFold, AQueryExact, AQueryFold,
  AQueryStem: string; const AOpts: TDtSearchOptions;
  ASynList: TStrings; AHasWildcard: Boolean): Boolean;
var
  DummyExact: Boolean;
begin
  Result := MatchTokenCoreEx(ADocExact, ADocFold, AQueryExact, AQueryFold,
    AQueryStem, AOpts, ASynList, AHasWildcard, False, DummyExact);
end;

function DtTokenMatchesHighlight(const ADocTokenExact, ADocTokenFold,
  AQueryTerm: string; const AOpts: TDtSearchOptions): Boolean;
var
  QExact, QFold, QStem: string;
  SynList: TStringList;
  HasWild: Boolean;
begin
  QExact := DtLowerKeepAccents(Trim(AQueryTerm));
  QFold := DtFoldWord(Trim(AQueryTerm));
  HasWild := (Pos('*', QFold) > 0) or (Pos('?', QFold) > 0);
  if QFold = '' then
  begin
    Result := False;
    Exit;
  end;
  QStem := DtStemPortuguese(QFold);
  SynList := nil;
  try
    if AOpts.UsarSinonimos and (not HasWild) then
    begin
      SynList := TStringList.Create;
      DtExpandSynonyms(QFold, SynList);
    end;
    Result := MatchTokenCore(ADocTokenExact, ADocTokenFold,
      QExact, QFold, QStem, AOpts, SynList, HasWild);
  finally
    SynList.Free;
  end;
end;

{ TDtIndexedDoc }

procedure TDtIndexedDoc.BuildTokens(const ANumero, ATitulo, AAutor, APasta, ALetra: string);
var
  Cap, Count, OrdCounter: Integer;

  procedure EnsureCap(ANeeded: Integer);
  begin
    if ANeeded <= Cap then Exit;
    if Cap = 0 then
      Cap := 128
    else
      Cap := Cap * 2;
    while Cap < ANeeded do
      Cap := Cap * 2;
    SetLength(Tokens, Cap);
  end;

  procedure ScanField(const AText: string; AField: TDtFieldKind);
  var
    I, L, StartIdx, FieldOrd, FirstIndexInArr: Integer;
    TokStr: string;
  begin
    L := Length(AText);
    I := 1;
    FieldOrd := 0;
    FirstIndexInArr := Count;
    while I <= L do
    begin
      while (I <= L) and (not IsTokenWordChar(AText[I])) do
        Inc(I);
      if I > L then Break;
      StartIdx := I;
      while (I <= L) and IsTokenWordChar(AText[I]) do
        Inc(I);
      TokStr := Copy(AText, StartIdx, I - StartIdx);
      if TokStr <> '' then
      begin
        EnsureCap(Count + 1);
        Tokens[Count].ExactLower := DtLowerKeepAccents(TokStr);
        Tokens[Count].Folded := DtFoldWord(TokStr);
        Tokens[Count].Ordinal := OrdCounter;
        Tokens[Count].Field := AField;
        Tokens[Count].FieldOrdinal := FieldOrd;
        Tokens[Count].IsFieldFirst := (FieldOrd = 0);
        Tokens[Count].IsFieldLast := False;
        Inc(Count);
        Inc(FieldOrd);
        Inc(OrdCounter);
      end;
    end;
    if Count > FirstIndexInArr then
      Tokens[Count - 1].IsFieldLast := True;
    if FieldOrd > 0 then
      Inc(OrdCounter, FIELD_POS_GAP);
  end;

begin
  Numero := Trim(ANumero);
  NumeroInt := StrToIntDef(Numero, -1);
  Titulo := Trim(ATitulo);
  Autor := Trim(AAutor);
  Pasta := Trim(APasta);
  LetraTexto := ALetra;

  Cap := 0;
  Count := 0;
  OrdCounter := 0;

  ScanField(Numero, dfNumero);
  ScanField(Titulo, dfTitulo);
  ScanField(Autor, dfAutor);
  ScanField(Pasta, dfPasta);
  ScanField(ALetra, dfLetra);

  SetLength(Tokens, Count);
  TokenCount := Count;
  TotalWordCount := Max(1, Count);
end;

{ TDtQueryNode }

constructor TDtQueryNode.Create(AKind: TDtNodeKind);
begin
  inherited Create;
  Kind := AKind;
  TermWeight := 1;
  FieldFilter := dfAny;
  if AKind = nkPhrase then
    Terms := TStringList.Create;
end;

destructor TDtQueryNode.Destroy;
begin
  Terms.Free;
  Left.Free;
  Right.Free;
  inherited Destroy;
end;

{ TDtQueryParser }

function TryParseWeightSuffix(var S: string): Integer;
var
  P, W: Integer;
  RightStr: string;
begin
  Result := 1;
  P := LastDelimiter(':', S);
  if (P > 1) and (P < Length(S)) then
  begin
    RightStr := Copy(S, P + 1, MaxInt);
    W := StrToIntDef(RightStr, -1);
    if (W >= 1) and (W <= 10) then
    begin
      Result := Min(5, W);
      S := Copy(S, 1, P - 1);
    end;
  end;
end;

procedure TDtQueryParser.TokenizeInput(const AQuery: string; ABooleanOperators: Boolean);
var
  I, L, Cap, Count, ValN, SlashPos: Integer;
  Ch, PrefixCh: Char;
  HasCloseQuote: Boolean;
  Buf, UpperBuf, NumPart: string;
  Tok: TDtLexToken;

  procedure PushTok(const ATok: TDtLexToken);
  begin
    if Count >= Cap then
    begin
      if Cap = 0 then Cap := 32 else Cap := Cap * 2;
      SetLength(FTokens, Cap);
    end;
    FTokens[Count] := ATok;
    Inc(Count);
  end;

  procedure ZeroTok(out ATok: TDtLexToken);
  begin
    ATok.Kind := tkWord;
    ATok.Raw := '';
    ATok.ProxN := 0;
    ATok.Weight := 1;
    ATok.UnaryPrefix := #0;
    ATok.IsQuoted := False;
  end;

begin
  Cap := 0;
  Count := 0;
  L := Length(AQuery);
  I := 1;

  while I <= L do
  begin
    Ch := AQuery[I];
    if Ch <= ' ' then
    begin
      Inc(I);
      Continue;
    end;

    if ABooleanOperators and (Ch = '(') then
    begin
      ZeroTok(Tok);
      Tok.Kind := tkLParen;
      Tok.Raw := '(';
      PushTok(Tok);
      Inc(I);
      Continue;
    end;

    if ABooleanOperators and (Ch = ')') then
    begin
      ZeroTok(Tok);
      Tok.Kind := tkRParen;
      Tok.Raw := ')';
      PushTok(Tok);
      Inc(I);
      Continue;
    end;

    if Ch = '"' then
    begin
      Inc(I);
      Buf := '';
      while (I <= L) and (AQuery[I] <> '"') do
      begin
        Buf := Buf + AQuery[I];
        Inc(I);
      end;
      HasCloseQuote := (I <= L) and (AQuery[I] = '"');
      if HasCloseQuote then
        Inc(I);

      ZeroTok(Tok);
      Tok.Kind := tkPhrase;
      Tok.Raw := Trim(Buf);
      Tok.IsQuoted := HasCloseQuote;
      // Peso opcional apos fechamento de aspas, ex.: "no ceu":4
      if (I <= L) and (AQuery[I] = ':') then
      begin
        Inc(I);
        NumPart := '';
        while (I <= L) and (AQuery[I] in ['0'..'9']) do
        begin
          NumPart := NumPart + AQuery[I];
          Inc(I);
        end;
        Tok.Weight := Min(5, Max(1, StrToIntDef(NumPart, 1)));
      end;
      if Tok.Raw <> '' then
        PushTok(Tok);
      Continue;
    end;

    // Operadores && / ||
    if ABooleanOperators and (Ch = '&') and (I < L) and (AQuery[I + 1] = '&') then
    begin
      ZeroTok(Tok);
      Tok.Kind := tkAnd;
      Tok.Raw := 'AND';
      PushTok(Tok);
      Inc(I, 2);
      Continue;
    end;

    if ABooleanOperators and (Ch = '|') and (I < L) and (AQuery[I + 1] = '|') then
    begin
      ZeroTok(Tok);
      Tok.Kind := tkOr;
      Tok.Raw := 'OR';
      PushTok(Tok);
      Inc(I, 2);
      Continue;
    end;

    // Prefixo + ou - em modo Any/All ou inicio de termo
    PrefixCh := #0;
    if ((Ch = '+') or (Ch = '-')) and (I < L) and (AQuery[I + 1] > ' ') then
    begin
      if (AQuery[I + 1] = '"') and ((Ch = '-') or (not ABooleanOperators)) then
      begin
        if ABooleanOperators and (Ch = '-') then
        begin
          Inc(I);
          ZeroTok(Tok);
          Tok.Kind := tkNot;
          Tok.Raw := 'NOT';
          PushTok(Tok);
          Continue;
        end
        else
        begin
          Inc(I, 2);
          Buf := '';
          while (I <= L) and (AQuery[I] <> '"') do
          begin
            Buf := Buf + AQuery[I];
            Inc(I);
          end;
          HasCloseQuote := (I <= L) and (AQuery[I] = '"');
          if HasCloseQuote then
            Inc(I);
          ZeroTok(Tok);
          Tok.Kind := tkPhrase;
          Tok.Raw := Trim(Buf);
          Tok.UnaryPrefix := Ch;
          Tok.IsQuoted := HasCloseQuote;
          if Tok.Raw <> '' then
            PushTok(Tok);
          Continue;
        end;
      end
      else if ABooleanOperators and (Ch = '-') and ((I = 1) or (AQuery[I - 1] <= ' ')) then
      begin
        PrefixCh := '-';
        Inc(I);
      end
      else if (not ABooleanOperators) then
      begin
        PrefixCh := Ch;
        Inc(I);
      end;
    end;

    // Le palavra / operador / w/N / pre/N / notw/N / termo:N / curingas * ?
    Buf := '';
    while (I <= L) and (AQuery[I] > ' ') and
          ((not ABooleanOperators) or (not (AQuery[I] in ['(', ')', '"']))) do
    begin
      Buf := Buf + AQuery[I];
      Inc(I);
    end;

    if Buf = '' then Continue;

    // Ignora pontuacao isolada solta sem caracteres nem curingas
    UpperBuf := UpperCase(Buf);

    if ABooleanOperators and (PrefixCh = #0) then
    begin
      if UpperBuf = 'AND' then
      begin
        ZeroTok(Tok);
        Tok.Kind := tkAnd;
        Tok.Raw := 'AND';
        PushTok(Tok);
        Continue;
      end;
      if UpperBuf = 'OR' then
      begin
        ZeroTok(Tok);
        Tok.Kind := tkOr;
        Tok.Raw := 'OR';
        PushTok(Tok);
        Continue;
      end;
      if UpperBuf = 'NOT' then
      begin
        ZeroTok(Tok);
        Tok.Kind := tkNot;
        Tok.Raw := 'NOT';
        PushTok(Tok);
        Continue;
      end;
      if UpperBuf = 'CONTAINS' then
      begin
        ZeroTok(Tok);
        Tok.Kind := tkContains;
        Tok.Raw := 'CONTAINS';
        PushTok(Tok);
        Continue;
      end;

      SlashPos := Pos('/', UpperBuf);
      if SlashPos > 1 then
      begin
        if Copy(UpperBuf, 1, 2) = 'W/' then
        begin
          ValN := StrToIntDef(Copy(UpperBuf, 3, MaxInt), -1);
          if ValN > 0 then
          begin
            ZeroTok(Tok);
            Tok.Kind := tkWithin;
            Tok.Raw := Buf;
            Tok.ProxN := ValN;
            PushTok(Tok);
            Continue;
          end;
        end
        else if Copy(UpperBuf, 1, 4) = 'PRE/' then
        begin
          ValN := StrToIntDef(Copy(UpperBuf, 5, MaxInt), -1);
          if ValN > 0 then
          begin
            ZeroTok(Tok);
            Tok.Kind := tkPre;
            Tok.Raw := Buf;
            Tok.ProxN := ValN;
            PushTok(Tok);
            Continue;
          end;
        end
        else if Copy(UpperBuf, 1, 5) = 'NOTW/' then
        begin
          ValN := StrToIntDef(Copy(UpperBuf, 6, MaxInt), -1);
          if ValN > 0 then
          begin
            ZeroTok(Tok);
            Tok.Kind := tkNotWithin;
            Tok.Raw := Buf;
            Tok.ProxN := ValN;
            PushTok(Tok);
            Continue;
          end;
        end;
      end;
    end;

    // Caso termo tenha pontuacao interna como 'dê-me' ou 'pecado,'
    ZeroTok(Tok);
    Tok.Kind := tkWord;
    Tok.UnaryPrefix := PrefixCh;
    Tok.Weight := TryParseWeightSuffix(Buf);
    Tok.Raw := Buf;
    PushTok(Tok);
  end;

  ZeroTok(Tok);
  Tok.Kind := tkEof;
  PushTok(Tok);
end;

function TDtQueryParser.Current: TDtLexToken;
begin
  if FPos < Length(FTokens) then
    Result := FTokens[FPos]
  else
  begin
    Result.Kind := tkEof;
    Result.Raw := '';
    Result.ProxN := 0;
    Result.Weight := 1;
    Result.UnaryPrefix := #0;
  end;
end;

function TDtQueryParser.Peek(AOffset: Integer): TDtLexToken;
var
  Idx: Integer;
begin
  Idx := FPos + AOffset;
  if (Idx >= 0) and (Idx < Length(FTokens)) then
    Result := FTokens[Idx]
  else
  begin
    Result.Kind := tkEof;
    Result.Raw := '';
    Result.ProxN := 0;
    Result.Weight := 1;
    Result.UnaryPrefix := #0;
  end;
end;

procedure TDtQueryParser.Advance;
begin
  if FPos < Length(FTokens) - 1 then
    Inc(FPos);
end;

function TDtQueryParser.TryFieldPrefix(const AWord: string; out AField: TDtFieldKind): Boolean;
var
  W: string;
begin
  W := DtFoldWord(AWord);
  Result := True;
  if (W = 'titulo') or (W = 'title') or (W = 'nome') then
    AField := dfTitulo
  else if (W = 'autor') or (W = 'author') then
    AField := dfAutor
  else if (W = 'numero') or (W = 'num') or (W = 'number') then
    AField := dfNumero
  else if (W = 'hinario') or (W = 'pasta') or (W = 'folder') or (W = 'index') then
    AField := dfPasta
  else if (W = 'letra') or (W = 'body') or (W = 'texto') then
    AField := dfLetra
  else
  begin
    AField := dfAny;
    Result := False;
  end;
end;

procedure SplitSubTokens(const ARaw: string; AOut: TStrings);
var
  I, L, StartIdx: Integer;
  Seg: string;
  function IsQueryWordChar(C: Char): Boolean;
  begin
    Result := IsTokenWordChar(C) or (C in ['*', '?']);
  end;
begin
  L := Length(ARaw);
  I := 1;
  while I <= L do
  begin
    while (I <= L) and (not IsQueryWordChar(ARaw[I])) do
      Inc(I);
    if I > L then Break;
    StartIdx := I;
    while (I <= L) and IsQueryWordChar(ARaw[I]) do
      Inc(I);
    Seg := Copy(ARaw, StartIdx, I - StartIdx);
    if Seg <> '' then
      AOut.Add(Seg);
  end;
end;

function TDtQueryParser.Parse(const AQuery: string; AMode: TDtSearchMode;
  out AError: string): TDtQueryNode;
var
  CleanQ, Inner: string;
  Node, ReqNode, OptNode, ExcNode, TermNode, CurAnd: TDtQueryNode;
  Parts: TStringList;
  I: Integer;
  Tok: TDtLexToken;

  function BuildPhraseFromText(const AText: string; AWeight: Integer): TDtQueryNode;
  var
    List: TStringList;
  begin
    List := TStringList.Create;
    try
      SplitSubTokens(AText, List);
      if List.Count = 0 then
        Result := TDtQueryNode.Create(nkMatchAll)
      else if List.Count = 1 then
      begin
        if LowerCase(List[0]) = 'xfirstword' then
          Result := TDtQueryNode.Create(nkFirstWord)
        else if LowerCase(List[0]) = 'xlastword' then
          Result := TDtQueryNode.Create(nkLastWord)
        else
        begin
          Result := TDtQueryNode.Create(nkTerm);
          Result.Text := List[0];
          Result.TermWeight := AWeight;
        end;
      end
      else
      begin
        Result := TDtQueryNode.Create(nkPhrase);
        Result.Terms.Assign(List);
        Result.TermWeight := AWeight;
      end;
    finally
      List.Free;
    end;
  end;

  function CombineAnd(A, B: TDtQueryNode): TDtQueryNode;
  begin
    if A = nil then Result := B
    else
    begin
      Result := TDtQueryNode.Create(nkAnd);
      Result.Left := A;
      Result.Right := B;
    end;
  end;

  function CombineOr(A, B: TDtQueryNode): TDtQueryNode;
  begin
    if A = nil then Result := B
    else
    begin
      Result := TDtQueryNode.Create(nkOr);
      Result.Left := A;
      Result.Right := B;
    end;
  end;

begin
  FLastError := '';
  CleanQ := Trim(AQuery);
  if CleanQ = '' then
  begin
    AError := '';
    Result := TDtQueryNode.Create(nkMatchAll);
    Exit;
  end;

  if AMode = dtmExactPhrase then
  begin
    Inner := CleanQ;
    if (Length(Inner) >= 2) and (Inner[1] = '"') and (Inner[Length(Inner)] = '"') then
    begin
      Inner := Trim(Copy(Inner, 2, Length(Inner) - 2));
      Result := BuildPhraseFromText(Inner, 1);
      Result.IsQuoted := True;
    end
    else
      Result := BuildPhraseFromText(Inner, 1);
    AError := '';
    Exit;
  end;

  if (AMode = dtmAllWords) or (AMode = dtmAnyWords) then
  begin
    TokenizeInput(CleanQ, False);
    ReqNode := nil;
    OptNode := nil;
    ExcNode := nil;
    Parts := TStringList.Create;
    try
      I := 0;
      while I < Length(FTokens) do
      begin
        Tok := FTokens[I];
        Inc(I);
        if Tok.Kind = tkEof then Break;
        if Tok.Kind = tkNot then Continue;

        if Tok.Kind = tkPhrase then
          TermNode := BuildPhraseFromText(Tok.Raw, Tok.Weight)
        else
          TermNode := BuildPhraseFromText(Tok.Raw, Tok.Weight);
        TermNode.IsQuoted := Tok.IsQuoted;

        if TermNode.Kind = nkMatchAll then
        begin
          TermNode.Free;
          Continue;
        end;

        if Tok.UnaryPrefix = '-' then
          ExcNode := CombineOr(ExcNode, TermNode)
        else if (AMode = dtmAllWords) or (Tok.UnaryPrefix = '+') then
          ReqNode := CombineAnd(ReqNode, TermNode)
        else
          OptNode := CombineOr(OptNode, TermNode);
      end;

      CurAnd := ReqNode;
      if OptNode <> nil then
        CurAnd := CombineAnd(CurAnd, OptNode);
      if CurAnd = nil then
        CurAnd := TDtQueryNode.Create(nkMatchAll);
      if ExcNode <> nil then
      begin
        Node := TDtQueryNode.Create(nkAndNot);
        Node.Left := CurAnd;
        Node.Right := ExcNode;
        Result := Node;
      end
      else
        Result := CurAnd;
    finally
      Parts.Free;
    end;
    AError := '';
    Exit;
  end;

  // Modo Booleano dtSearch completo
  TokenizeInput(CleanQ, True);
  FPos := 0;
  Result := ParseOr;
  if (Result = nil) then
    Result := TDtQueryNode.Create(nkMatchAll);
  AError := FLastError;
end;

function TDtQueryParser.ParseOr: TDtQueryNode;
var
  Node: TDtQueryNode;
begin
  Result := ParseAnd;
  while Current.Kind = tkOr do
  begin
    Advance;
    if Current.Kind = tkNot then
    begin
      Node := TDtQueryNode.Create(nkOr);
      Node.Left := Result;
      Node.Right := ParseNot;
      Result := Node;
    end
    else
    begin
      Node := TDtQueryNode.Create(nkOr);
      Node.Left := Result;
      Node.Right := ParseAnd;
      Result := Node;
    end;
  end;
end;

function TDtQueryParser.ParseAnd: TDtQueryNode;
var
  Node: TDtQueryNode;
begin
  Result := ParseNot;
  while (Current.Kind = tkAnd) or
        ((Current.Kind = tkWord) and (Current.UnaryPrefix = '-')) or
        ((Current.Kind = tkNot) and (Peek(1).Kind <> tkWithin)) do
  begin
    if Current.Kind = tkAnd then
    begin
      Advance;
      if Current.Kind = tkNot then
      begin
        Advance;
        Node := TDtQueryNode.Create(nkAndNot);
        Node.Left := Result;
        Node.Right := ParseProximity;
        Result := Node;
      end
      else
      begin
        Node := TDtQueryNode.Create(nkAnd);
        Node.Left := Result;
        Node.Right := ParseNot;
        Result := Node;
      end;
    end
    else if (Current.Kind = tkNot) then
    begin
      // Tratamento tolerante: "A NOT B" -> "A AND NOT B"
      Advance;
      Node := TDtQueryNode.Create(nkAndNot);
      Node.Left := Result;
      Node.Right := ParseProximity;
      Result := Node;
    end
    else
    begin
      // "-termo" apos expressao anterior -> AND NOT termo
      Node := TDtQueryNode.Create(nkAndNot);
      Node.Left := Result;
      Node.Right := ParseProximity;
      Result := Node;
    end;
  end;
end;

function TDtQueryParser.ParseNot: TDtQueryNode;
var
  Node: TDtQueryNode;
begin
  if Current.Kind = tkNot then
  begin
    Advance;
    Node := TDtQueryNode.Create(nkNot);
    Node.Left := ParseNot;
    Result := Node;
  end
  else
    Result := ParseProximity;
end;

function TDtQueryParser.ParseProximity: TDtQueryNode;
var
  Node: TDtQueryNode;
  DistN: Integer;
begin
  Result := ParsePrimary;
  while (Current.Kind in [tkWithin, tkPre, tkNotWithin]) or
        ((Current.Kind = tkNot) and (Peek(1).Kind = tkWithin)) do
  begin
    if (Current.Kind = tkNot) and (Peek(1).Kind = tkWithin) then
    begin
      Advance; // consome NOT
      DistN := Current.ProxN;
      Advance; // consome W/N
      Node := TDtQueryNode.Create(nkNotWithin);
      Node.Left := Result;
      Node.Right := ParsePrimary;
      Node.ProxDist := Max(1, DistN);
      Result := Node;
    end
    else if Current.Kind = tkWithin then
    begin
      DistN := Current.ProxN;
      Advance;
      Node := TDtQueryNode.Create(nkWithin);
      Node.Left := Result;
      Node.Right := ParsePrimary;
      Node.ProxDist := Max(1, DistN);
      Result := Node;
    end
    else if Current.Kind = tkPre then
    begin
      DistN := Current.ProxN;
      Advance;
      Node := TDtQueryNode.Create(nkPre);
      Node.Left := Result;
      Node.Right := ParsePrimary;
      Node.ProxDist := Max(1, DistN);
      Result := Node;
    end
    else if Current.Kind = tkNotWithin then
    begin
      DistN := Current.ProxN;
      Advance;
      Node := TDtQueryNode.Create(nkNotWithin);
      Node.Left := Result;
      Node.Right := ParsePrimary;
      Node.ProxDist := Max(1, DistN);
      Result := Node;
    end;
  end;
end;

function TDtQueryParser.ParsePrimary: TDtQueryNode;
var
  Tok: TDtLexToken;
  FieldK: TDtFieldKind;
  PhraseNode: TDtQueryNode;
  Parts: TStringList;
  MaxW: Integer;

  procedure AppendPartsFromToken(const ARaw: string);
  var
    Tmp: TStringList;
    J: Integer;
  begin
    Tmp := TStringList.Create;
    try
      SplitSubTokens(ARaw, Tmp);
      for J := 0 to Tmp.Count - 1 do
        Parts.Add(Tmp[J]);
    finally
      Tmp.Free;
    end;
  end;

begin
  Tok := Current;

  // Parenteses
  if Tok.Kind = tkLParen then
  begin
    Advance;
    Result := ParseOr;
    if Current.Kind = tkRParen then
      Advance
    else
      FLastError := 'Parentese de fechamento ausente';
    Exit;
  end;

  // Campo CONTAINS (...)
  if (Tok.Kind = tkWord) and (Peek(1).Kind = tkContains) and
     TryFieldPrefix(Tok.Raw, FieldK) then
  begin
    Advance; // nome do campo
    Advance; // contains
    Result := TDtQueryNode.Create(nkFieldFilter);
    Result.FieldFilter := FieldK;
    Result.Left := ParsePrimary;
    Exit;
  end;

  // Frase explicita entre aspas "..."
  if Tok.Kind = tkPhrase then
  begin
    Advance;
    Parts := TStringList.Create;
    try
      AppendPartsFromToken(Tok.Raw);
      if Parts.Count = 0 then
        Result := TDtQueryNode.Create(nkMatchAll)
      else if Parts.Count = 1 then
      begin
        if LowerCase(Parts[0]) = 'xfirstword' then
          Result := TDtQueryNode.Create(nkFirstWord)
        else if LowerCase(Parts[0]) = 'xlastword' then
          Result := TDtQueryNode.Create(nkLastWord)
        else
        begin
          Result := TDtQueryNode.Create(nkTerm);
          Result.Text := Parts[0];
          Result.TermWeight := Tok.Weight;
          Result.IsQuoted := Tok.IsQuoted;
        end;
      end
      else
      begin
        PhraseNode := TDtQueryNode.Create(nkPhrase);
        PhraseNode.Terms.Assign(Parts);
        PhraseNode.TermWeight := Tok.Weight;
        PhraseNode.IsQuoted := Tok.IsQuoted;
        Result := PhraseNode;
      end;
    finally
      Parts.Free;
    end;
    Exit;
  end;

  // REGRA NUCLEO DO DTSEARCH BOOLEANO:
  // Palavras nuas adjacentes (sem operador AND/OR/W/PRE/NOT) formam FRASE CONTIGUA!
  if Tok.Kind = tkWord then
  begin
    Parts := TStringList.Create;
    try
      MaxW := Tok.Weight;
      AppendPartsFromToken(Tok.Raw);
      Advance;

      // Acumula apenas palavras seguidas que nao iniciam "-negacao" nem "campo contains"
      while (Current.Kind = tkWord) and
            (Current.UnaryPrefix <> '-') and
            (Peek(1).Kind <> tkContains) do
      begin
        if Current.Weight > MaxW then
          MaxW := Current.Weight;
        AppendPartsFromToken(Current.Raw);
        Advance;
      end;

      if Parts.Count = 0 then
        Result := TDtQueryNode.Create(nkMatchAll)
      else if Parts.Count = 1 then
      begin
        if LowerCase(Parts[0]) = 'xfirstword' then
          Result := TDtQueryNode.Create(nkFirstWord)
        else if LowerCase(Parts[0]) = 'xlastword' then
          Result := TDtQueryNode.Create(nkLastWord)
        else
        begin
          Result := TDtQueryNode.Create(nkTerm);
          Result.Text := Parts[0];
          Result.TermWeight := MaxW;
        end;
      end
      else
      begin
        PhraseNode := TDtQueryNode.Create(nkPhrase);
        PhraseNode.Terms.Assign(Parts);
        PhraseNode.TermWeight := MaxW;
        Result := PhraseNode;
      end;
    finally
      Parts.Free;
    end;
    Exit;
  end;

  // Fallback para token inesperado (ex: ')' sobrando ou EOF)
  if Tok.Kind <> tkEof then
    Advance;
  Result := TDtQueryNode.Create(nkMatchAll);
end;

{ Helpers de Hash FNV-1a e arrays de hits/spans }

function Fnv1aHash(const S: string): LongWord;
var
  I: Integer;
begin
  Result := $811C9DC5;
  for I := 1 to Length(S) do
  begin
    Result := Result xor Byte(S[I]);
    Result := Result * $01000193;
  end;
end;

procedure SortAndDeduplicateHits(var AHits: TDtHitArray);
var
  I, J, OutCnt: Integer;
  Tmp: TDtHitPos;
begin
  if Length(AHits) <= 1 then Exit;
  // Insertion sort (arrays de hits por hino sao tipicamente 1..60 elementos)
  for I := 1 to High(AHits) do
  begin
    Tmp := AHits[I];
    J := I - 1;
    while (J >= 0) and (AHits[J].Ordinal > Tmp.Ordinal) do
    begin
      AHits[J + 1] := AHits[J];
      Dec(J);
    end;
    AHits[J + 1] := Tmp;
  end;

  OutCnt := 1;
  for I := 1 to High(AHits) do
  begin
    if AHits[I].Ordinal <> AHits[OutCnt - 1].Ordinal then
    begin
      AHits[OutCnt] := AHits[I];
      Inc(OutCnt);
    end
    else if AHits[I].TermWeight > AHits[OutCnt - 1].TermWeight then
      AHits[OutCnt - 1].TermWeight := AHits[I].TermWeight;
  end;
  SetLength(AHits, OutCnt);
end;

procedure AppendHits(var ADest: TDtHitArray; const ASrc: TDtHitArray);
var
  OldLen, SrcLen, I: Integer;
begin
  SrcLen := Length(ASrc);
  if SrcLen = 0 then Exit;
  OldLen := Length(ADest);
  SetLength(ADest, OldLen + SrcLen);
  for I := 0 to SrcLen - 1 do
    ADest[OldLen + I] := ASrc[I];
end;

procedure AppendSpans(var ADest: TDtSpanArray; const ASrc: TDtSpanArray);
var
  OldLen, SrcLen, I: Integer;
begin
  SrcLen := Length(ASrc);
  if SrcLen = 0 then Exit;
  OldLen := Length(ADest);
  SetLength(ADest, OldLen + SrcLen);
  for I := 0 to SrcLen - 1 do
    ADest[OldLen + I] := ASrc[I];
end;

function FieldScoreWeight(AField: TDtFieldKind): Double;
begin
  case AField of
    dfTitulo: Result := 4.0;
    dfNumero: Result := 3.0;
    dfAutor:  Result := 2.0;
    dfPasta:  Result := 1.5;
  else
    Result := 1.0;
  end;
end;

{ TDtSearchIndex }

constructor TDtSearchIndex.Create;
var
  I: Integer;
begin
  inherited Create;
  FDocs := TList.Create;
  FWordCount := 0;
  SetLength(FWords, 0);
  SetLength(FHashSlots, 1024);
  for I := 0 to High(FHashSlots) do
    FHashSlots[I] := -1;
  FHashMask := 1023;
end;

destructor TDtSearchIndex.Destroy;
begin
  Clear;
  FDocs.Free;
  inherited Destroy;
end;

procedure TDtSearchIndex.Clear;
var
  I: Integer;
begin
  for I := 0 to FDocs.Count - 1 do
    TObject(FDocs[I]).Free;
  FDocs.Clear;
  SetLength(FWords, 0);
  FWordCount := 0;
  SetLength(FHashSlots, 1024);
  for I := 0 to High(FHashSlots) do
    FHashSlots[I] := -1;
  FHashMask := 1023;
end;

function TDtSearchIndex.GetDocCount: Integer;
begin
  Result := FDocs.Count;
end;

procedure TDtSearchIndex.RehashWords(ANewCapacityPow2: Integer);
var
  I, Slot: Integer;
  H: LongWord;
begin
  SetLength(FHashSlots, ANewCapacityPow2);
  FHashMask := ANewCapacityPow2 - 1;
  for I := 0 to ANewCapacityPow2 - 1 do
    FHashSlots[I] := -1;
  for I := 0 to FWordCount - 1 do
  begin
    H := Fnv1aHash(FWords[I].FoldedWord);
    Slot := Integer(H and LongWord(FHashMask));
    while FHashSlots[Slot] <> -1 do
      Slot := (Slot + 1) and FHashMask;
    FHashSlots[Slot] := I;
  end;
end;

function TDtSearchIndex.FindWordSlot(const AFoldedWord: string; out ASlot: Integer): Integer;
var
  H: LongWord;
  Slot, Idx: Integer;
begin
  H := Fnv1aHash(AFoldedWord);
  Slot := Integer(H and LongWord(FHashMask));
  while True do
  begin
    Idx := FHashSlots[Slot];
    if Idx = -1 then
    begin
      ASlot := Slot;
      Result := -1;
      Exit;
    end;
    if FWords[Idx].FoldedWord = AFoldedWord then
    begin
      ASlot := Slot;
      Result := Idx;
      Exit;
    end;
    Slot := (Slot + 1) and FHashMask;
  end;
end;

function TDtSearchIndex.AddOrGetWordEntry(const AFoldedWord: string): Integer;
var
  Slot, NewCap: Integer;
begin
  if (FWordCount * 2) >= Length(FHashSlots) then
    RehashWords(Length(FHashSlots) * 2);

  Result := FindWordSlot(AFoldedWord, Slot);
  if Result >= 0 then Exit;

  if FWordCount >= Length(FWords) then
  begin
    if Length(FWords) = 0 then NewCap := 1024 else NewCap := Length(FWords) * 2;
    SetLength(FWords, NewCap);
  end;

  Result := FWordCount;
  Inc(FWordCount);
  FWords[Result].FoldedWord := AFoldedWord;
  FWords[Result].TotalCount := 0;
  FWords[Result].PostingCount := 0;
  SetLength(FWords[Result].Postings, 0);
  FHashSlots[Slot] := Result;
end;

procedure TDtSearchIndex.AddDocWordPosting(ADocIdx: Integer; const AFoldedWord: string);
var
  EntryIdx, PCnt, NewCap: Integer;
begin
  if AFoldedWord = '' then Exit;
  EntryIdx := AddOrGetWordEntry(AFoldedWord);
  Inc(FWords[EntryIdx].TotalCount);
  PCnt := FWords[EntryIdx].PostingCount;
  if (PCnt > 0) and (FWords[EntryIdx].Postings[PCnt - 1].DocIndex = ADocIdx) then
    Inc(FWords[EntryIdx].Postings[PCnt - 1].Freq)
  else
  begin
    if PCnt >= Length(FWords[EntryIdx].Postings) then
    begin
      if Length(FWords[EntryIdx].Postings) = 0 then NewCap := 4 else NewCap := Length(FWords[EntryIdx].Postings) * 2;
      SetLength(FWords[EntryIdx].Postings, NewCap);
    end;
    FWords[EntryIdx].Postings[PCnt].DocIndex := ADocIdx;
    FWords[EntryIdx].Postings[PCnt].Freq := 1;
    Inc(FWords[EntryIdx].PostingCount);
  end;
end;

function TDtSearchIndex.AddDocument(AIdHino: Integer; const ANumero, ATitulo, AAutor,
  APasta, ACaminhoArquivo, ALetraTexto: string): TDtIndexedDoc;
var
  Doc: TDtIndexedDoc;
  I: Integer;
begin
  Doc := TDtIndexedDoc.Create;
  Doc.IdHino := AIdHino;
  Doc.CaminhoArquivo := Trim(ACaminhoArquivo);
  Doc.BuildTokens(ANumero, ATitulo, AAutor, APasta, ALetraTexto);
  Doc.DocIndex := FDocs.Add(Doc);

  for I := 0 to Doc.TokenCount - 1 do
    AddDocWordPosting(Doc.DocIndex, Doc.Tokens[I].Folded);

  Result := Doc;
end;

procedure TDtSearchIndex.AnnotateQueryPrefixes(ARoot: TDtQueryNode;
  const ARawQuery: string);
type
  TLeafSlot = record
    Node: TDtQueryNode;
    TermIdx: Integer; // -1 para nkTerm; 0..Terms.Count-1 para nkPhrase
    RawTerm: string;
  end;
var
  Leaves: array of TLeafSlot;
  LeafCnt, LeafCap: Integer;
  EndsWithSpace, HasWild, AllDigits, WordExistsExact, IsLastLeaf, CanPref: Boolean;
  K, DummySlot, CIdx: Integer;
  QFold: string;

  procedure PushLeaf(ANode: TDtQueryNode; ATermIdx: Integer; const ARaw: string);
  begin
    if LeafCnt >= LeafCap then
    begin
      if LeafCap = 0 then LeafCap := 16 else LeafCap := LeafCap * 2;
      SetLength(Leaves, LeafCap);
    end;
    Leaves[LeafCnt].Node := ANode;
    Leaves[LeafCnt].TermIdx := ATermIdx;
    Leaves[LeafCnt].RawTerm := ARaw;
    Inc(LeafCnt);
  end;

  procedure Walk(ANode: TDtQueryNode);
  var
    J: Integer;
    LowerT: string;
  begin
    if ANode = nil then Exit;
    case ANode.Kind of
      nkTerm:
        begin
          ANode.AllowPrefix := False;
          LowerT := LowerCase(Trim(ANode.Text));
          if (LowerT <> '') and (LowerT <> 'xfirstword') and (LowerT <> 'xlastword') then
            PushLeaf(ANode, -1, ANode.Text);
        end;
      nkPhrase:
        begin
          SetLength(ANode.TermAllowPrefix, ANode.Terms.Count);
          for J := 0 to ANode.Terms.Count - 1 do
          begin
            ANode.TermAllowPrefix[J] := False;
            LowerT := LowerCase(Trim(ANode.Terms[J]));
            if (LowerT <> '') and (LowerT <> 'xfirstword') and (LowerT <> 'xlastword') then
              PushLeaf(ANode, J, ANode.Terms[J]);
          end;
        end;
      nkAnd, nkOr, nkAndNot, nkWithin, nkPre, nkNotWithin:
        begin
          Walk(ANode.Left);
          Walk(ANode.Right);
        end;
      nkNot, nkFieldFilter:
        Walk(ANode.Left);
    end;
  end;

begin
  if ARoot = nil then Exit;
  LeafCnt := 0;
  LeafCap := 0;
  Walk(ARoot);
  if LeafCnt = 0 then Exit;

  EndsWithSpace := (ARawQuery <> '') and (ARawQuery[Length(ARawQuery)] <= ' ');

  for K := 0 to LeafCnt - 1 do
  begin
    if Leaves[K].Node.IsQuoted then
      Continue;

    QFold := DtFoldWord(Trim(Leaves[K].RawTerm));
    if QFold = '' then
      Continue;

    HasWild := (Pos('*', QFold) > 0) or (Pos('?', QFold) > 0);
    if HasWild then
      Continue;

    AllDigits := True;
    for CIdx := 1 to Length(QFold) do
    begin
      if not (QFold[CIdx] in ['0'..'9']) then
      begin
        AllDigits := False;
        Break;
      end;
    end;
    if AllDigits then
      Continue;

    WordExistsExact := (FindWordSlot(QFold, DummySlot) >= 0);
    IsLastLeaf := (K = LeafCnt - 1) and (not EndsWithSpace);

    CanPref := False;
    if (Length(QFold) >= 3) and (not WordExistsExact) then
      CanPref := True
    else if IsLastLeaf then
    begin
      if LeafCnt >= 2 then
        CanPref := True
      else if (Length(QFold) >= 3) or ((Length(QFold) = 2) and (not WordExistsExact)) then
        CanPref := True;
    end;

    if CanPref then
    begin
      if Leaves[K].TermIdx < 0 then
        Leaves[K].Node.AllowPrefix := True
      else
        Leaves[K].Node.TermAllowPrefix[Leaves[K].TermIdx] := True;
    end;
  end;
end;

function TDtSearchIndex.MatchSingleTermInDoc(ADoc: TDtIndexedDoc; const ARawTerm: string;
  const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
  ATermWeight: Integer; AAllowPrefix: Boolean; out ASpans: TDtSpanArray;
  out AHits: TDtHitArray; out AMatchIsExact: Boolean): Boolean;
var
  QExact, QFold, QStem: string;
  HasWild, TermIsExact, DocHasExact: Boolean;
  SynList: TStringList;
  I, CapH, CntH, NumSearch: Integer;
  OkNumZeroTrim: Boolean;
begin
  SetLength(ASpans, 0);
  SetLength(AHits, 0);
  Result := False;
  AMatchIsExact := False;

  QExact := DtLowerKeepAccents(Trim(ARawTerm));
  QFold := DtFoldWord(Trim(ARawTerm));
  if QFold = '' then Exit;

  HasWild := (Pos('*', QFold) > 0) or (Pos('?', QFold) > 0);
  QStem := DtStemPortuguese(QFold);
  NumSearch := StrToIntDef(QFold, -1);

  SynList := nil;
  try
    if AOpts.UsarSinonimos and (not HasWild) then
    begin
      SynList := TStringList.Create;
      DtExpandSynonyms(QFold, SynList);
    end;

    CapH := 0;
    CntH := 0;
    DocHasExact := False;
    for I := 0 to ADoc.TokenCount - 1 do
    begin
      if (AScopeField <> dfAny) and (ADoc.Tokens[I].Field <> AScopeField) then
        Continue;

      OkNumZeroTrim := (AScopeField = dfNumero) and (NumSearch >= 0) and
                       (ADoc.Tokens[I].Field = dfNumero) and
                       (StrToIntDef(ADoc.Tokens[I].Folded, -2) = NumSearch);
      TermIsExact := False;

      if OkNumZeroTrim then
      begin
        TermIsExact := True;
      end
      else if not MatchTokenCoreEx(ADoc.Tokens[I].ExactLower, ADoc.Tokens[I].Folded,
        QExact, QFold, QStem, AOpts, SynList, HasWild, AAllowPrefix, TermIsExact) then
        Continue;

      if TermIsExact then
        DocHasExact := True;

      if CntH >= CapH then
      begin
        if CapH = 0 then CapH := 8 else CapH := CapH * 2;
        SetLength(ASpans, CapH);
        SetLength(AHits, CapH);
      end;
      ASpans[CntH].StartOrd := ADoc.Tokens[I].Ordinal;
      ASpans[CntH].EndOrd := ADoc.Tokens[I].Ordinal;
      ASpans[CntH].Field := ADoc.Tokens[I].Field;
      AHits[CntH].Ordinal := ADoc.Tokens[I].Ordinal;
      AHits[CntH].Field := ADoc.Tokens[I].Field;
      AHits[CntH].TermWeight := ATermWeight;
      Inc(CntH);
    end;

    SetLength(ASpans, CntH);
    SetLength(AHits, CntH);
    AMatchIsExact := DocHasExact;
    Result := CntH > 0;
  finally
    SynList.Free;
  end;
end;

function TDtSearchIndex.MatchPhraseInDoc(ADoc: TDtIndexedDoc; ANode: TDtQueryNode;
  const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
  ATermWeight: Integer; out ASpans: TDtSpanArray;
  out AHits: TDtHitArray; out AMatchIsExact: Boolean): Boolean;
var
  APhraseTerms: TStrings;
  StartIdx, EndIdx, PCount, I, J, K, CapS, CntS, CapH, CntH, ExpectedOrd: Integer;
  QExacts, QFolded, QStems: array of string;
  HasWilds, AllowPrefs: array of Boolean;
  SynLists: array of TStringList;
  AllMatch, NeedFirst, NeedLast, OccurExact, DocHasExact, TermExact: Boolean;
begin
  SetLength(ASpans, 0);
  SetLength(AHits, 0);
  Result := False;
  AMatchIsExact := False;
  if (ANode = nil) or (ANode.Terms = nil) then Exit;
  APhraseTerms := ANode.Terms;
  if APhraseTerms.Count = 0 then Exit;

  StartIdx := 0;
  EndIdx := APhraseTerms.Count - 1;
  NeedFirst := False;
  NeedLast := False;
  if LowerCase(Trim(APhraseTerms[StartIdx])) = 'xfirstword' then
  begin
    NeedFirst := True;
    Inc(StartIdx);
  end;
  if (EndIdx >= StartIdx) and (LowerCase(Trim(APhraseTerms[EndIdx])) = 'xlastword') then
  begin
    NeedLast := True;
    Dec(EndIdx);
  end;

  PCount := EndIdx - StartIdx + 1;
  if (PCount <= 0) or (ADoc.TokenCount < PCount) then Exit;

  SetLength(QExacts, PCount);
  SetLength(QFolded, PCount);
  SetLength(QStems, PCount);
  SetLength(HasWilds, PCount);
  SetLength(AllowPrefs, PCount);
  SetLength(SynLists, PCount);
  for J := 0 to PCount - 1 do
  begin
    QExacts[J] := DtLowerKeepAccents(Trim(APhraseTerms[StartIdx + J]));
    QFolded[J] := DtFoldWord(Trim(APhraseTerms[StartIdx + J]));
    HasWilds[J] := (Pos('*', QFolded[J]) > 0) or (Pos('?', QFolded[J]) > 0);
    AllowPrefs[J] := (Length(ANode.TermAllowPrefix) = APhraseTerms.Count) and
                     ANode.TermAllowPrefix[StartIdx + J];
    QStems[J] := DtStemPortuguese(QFolded[J]);
    SynLists[J] := nil;
    if AOpts.UsarSinonimos and (not HasWilds[J]) then
    begin
      SynLists[J] := TStringList.Create;
      DtExpandSynonyms(QFolded[J], SynLists[J]);
    end;
  end;

  try
    CapS := 0; CntS := 0;
    CapH := 0; CntH := 0;
    DocHasExact := False;

    for I := 0 to ADoc.TokenCount - PCount do
    begin
      if (AScopeField <> dfAny) and (ADoc.Tokens[I].Field <> AScopeField) then
        Continue;
      if NeedFirst and (not ADoc.Tokens[I].IsFieldFirst) then
        Continue;
      if NeedLast and (not ADoc.Tokens[I + PCount - 1].IsFieldLast) then
        Continue;

      AllMatch := True;
      OccurExact := True;
      for J := 0 to PCount - 1 do
      begin
        if (I + J >= ADoc.TokenCount) then
        begin
          AllMatch := False;
          Break;
        end;
        ExpectedOrd := ADoc.Tokens[I].Ordinal + J;
        // Garante contiguidade real (bloqueia salto de campo com FIELD_POS_GAP!)
        if (ADoc.Tokens[I + J].Ordinal <> ExpectedOrd) or
           ((AScopeField <> dfAny) and (ADoc.Tokens[I + J].Field <> AScopeField)) then
        begin
          AllMatch := False;
          Break;
        end;
        if not MatchTokenCoreEx(ADoc.Tokens[I + J].ExactLower, ADoc.Tokens[I + J].Folded,
          QExacts[J], QFolded[J], QStems[J], AOpts, SynLists[J], HasWilds[J],
          AllowPrefs[J], TermExact) then
        begin
          AllMatch := False;
          Break;
        end;
        if not TermExact then
          OccurExact := False;
      end;

      if AllMatch then
      begin
        if OccurExact then
          DocHasExact := True;

        if CntS >= CapS then
        begin
          if CapS = 0 then CapS := 8 else CapS := CapS * 2;
          SetLength(ASpans, CapS);
        end;
        ASpans[CntS].StartOrd := ADoc.Tokens[I].Ordinal;
        ASpans[CntS].EndOrd := ADoc.Tokens[I + PCount - 1].Ordinal;
        ASpans[CntS].Field := ADoc.Tokens[I].Field;
        Inc(CntS);

        for K := 0 to PCount - 1 do
        begin
          if CntH >= CapH then
          begin
            if CapH = 0 then CapH := 16 else CapH := CapH * 2;
            SetLength(AHits, CapH);
          end;
          AHits[CntH].Ordinal := ADoc.Tokens[I + K].Ordinal;
          AHits[CntH].Field := ADoc.Tokens[I + K].Field;
          AHits[CntH].TermWeight := ATermWeight;
          Inc(CntH);
        end;
      end;
    end;

    SetLength(ASpans, CntS);
    SetLength(AHits, CntH);
    AMatchIsExact := DocHasExact;
    Result := CntS > 0;
  finally
    for J := 0 to PCount - 1 do
      SynLists[J].Free;
  end;
end;

function TDtSearchIndex.EvalNode(ADoc: TDtIndexedDoc; ANode: TDtQueryNode;
  const AOpts: TDtSearchOptions; AScopeField: TDtFieldKind;
  out AMatched: Boolean; out ASpans: TDtSpanArray;
  out AHits: TDtHitArray; out ATreeScore: Double): Boolean;
var
  LMatched, RMatched, HasNearby: Boolean;
  LSpans, RSpans: TDtSpanArray;
  LHits, RHits: TDtHitArray;
  LScore, RScore, TermBoost: Double;
  I, J, K, CntS, CapS, CntH, CapH, Dist: Integer;
  WantFirst, MatchIsExact: Boolean;
begin
  SetLength(ASpans, 0);
  SetLength(AHits, 0);
  AMatched := False;
  ATreeScore := 0.0;

  if ANode = nil then
  begin
    AMatched := True;
    ATreeScore := 1.0;
    Result := True;
    Exit;
  end;

  case ANode.Kind of
    nkMatchAll:
      begin
        AMatched := True;
        ATreeScore := 1.0;
      end;

    nkTerm:
      begin
        AMatched := MatchSingleTermInDoc(ADoc, ANode.Text, AOpts, AScopeField,
          ANode.TermWeight, ANode.AllowPrefix, ASpans, AHits, MatchIsExact);
        if AMatched then
        begin
          if ANode.TermWeight > 1 then
            TermBoost := Min(25, ANode.TermWeight * ANode.TermWeight)
          else
            TermBoost := 1.0;
          ATreeScore := TermBoost;
          if not MatchIsExact then
            ATreeScore := ATreeScore * 0.25;
        end;
      end;

    nkPhrase:
      begin
        AMatched := MatchPhraseInDoc(ADoc, ANode, AOpts, AScopeField,
          ANode.TermWeight, ASpans, AHits, MatchIsExact);
        if AMatched then
        begin
          if ANode.TermWeight > 1 then
            TermBoost := Min(25, ANode.TermWeight * ANode.TermWeight)
          else
            TermBoost := 1.0;
          // Frases contiguas recebem multiplicador proporcional ao comprimento
          ATreeScore := TermBoost * (1.0 + 0.35 * Max(0, ANode.Terms.Count - 1));
          if not MatchIsExact then
            ATreeScore := ATreeScore * 0.25;
        end;
      end;

    nkFirstWord, nkLastWord:
      begin
        WantFirst := (ANode.Kind = nkFirstWord);
        CapS := 0; CntS := 0;
        for I := 0 to ADoc.TokenCount - 1 do
        begin
          if (AScopeField <> dfAny) and (ADoc.Tokens[I].Field <> AScopeField) then
            Continue;
          if (WantFirst and ADoc.Tokens[I].IsFieldFirst) or
             ((not WantFirst) and ADoc.Tokens[I].IsFieldLast) then
          begin
            if CntS >= CapS then
            begin
              if CapS = 0 then CapS := 8 else CapS := CapS * 2;
              SetLength(ASpans, CapS);
              SetLength(AHits, CapS);
            end;
            if WantFirst then
            begin
              ASpans[CntS].StartOrd := ADoc.Tokens[I].Ordinal - 1;
              ASpans[CntS].EndOrd := ADoc.Tokens[I].Ordinal - 1;
            end
            else
            begin
              ASpans[CntS].StartOrd := ADoc.Tokens[I].Ordinal + 1;
              ASpans[CntS].EndOrd := ADoc.Tokens[I].Ordinal + 1;
            end;
            ASpans[CntS].Field := ADoc.Tokens[I].Field;
            AHits[CntS].Ordinal := ADoc.Tokens[I].Ordinal;
            AHits[CntS].Field := ADoc.Tokens[I].Field;
            AHits[CntS].TermWeight := 1;
            Inc(CntS);
          end;
        end;
        SetLength(ASpans, CntS);
        SetLength(AHits, CntS);
        AMatched := CntS > 0;
        if AMatched then ATreeScore := 1.0;
      end;

    nkFieldFilter:
      begin
        // Se AScopeField ja restringe outro campo diferente, vazio
        if (AScopeField <> dfAny) and (AScopeField <> ANode.FieldFilter) then
          AMatched := False
        else
          EvalNode(ADoc, ANode.Left, AOpts, ANode.FieldFilter,
            AMatched, ASpans, AHits, ATreeScore);
      end;

    nkNot:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        AMatched := not LMatched;
        if AMatched then
          ATreeScore := 1.0;
      end;

    nkAnd:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        if LMatched then
        begin
          EvalNode(ADoc, ANode.Right, AOpts, AScopeField, RMatched, RSpans, RHits, RScore);
          if RMatched then
          begin
            AMatched := True;
            AppendSpans(ASpans, LSpans);
            AppendSpans(ASpans, RSpans);
            AppendHits(AHits, LHits);
            AppendHits(AHits, RHits);
            ATreeScore := LScore + RScore;
          end;
        end;
      end;

    nkAndNot:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        if LMatched then
        begin
          EvalNode(ADoc, ANode.Right, AOpts, AScopeField, RMatched, RSpans, RHits, RScore);
          if not RMatched then
          begin
            AMatched := True;
            ASpans := LSpans;
            AHits := LHits;
            ATreeScore := LScore;
          end;
        end;
      end;

    nkOr:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        EvalNode(ADoc, ANode.Right, AOpts, AScopeField, RMatched, RSpans, RHits, RScore);
        AMatched := LMatched or RMatched;
        if AMatched then
        begin
          if LMatched then
          begin
            AppendSpans(ASpans, LSpans);
            AppendHits(AHits, LHits);
            ATreeScore := ATreeScore + LScore;
          end;
          if RMatched then
          begin
            AppendSpans(ASpans, RSpans);
            AppendHits(AHits, RHits);
            ATreeScore := ATreeScore + RScore;
          end;
        end;
      end;

    nkWithin, nkPre:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        if LMatched then
        begin
          EvalNode(ADoc, ANode.Right, AOpts, AScopeField, RMatched, RSpans, RHits, RScore);
          if RMatched then
          begin
            CapS := 0; CntS := 0;
            CapH := 0; CntH := 0;
            for I := 0 to High(LSpans) do
            begin
              for J := 0 to High(RSpans) do
              begin
                if ANode.Kind = nkPre then
                begin
                  Dist := RSpans[J].StartOrd - LSpans[I].EndOrd;
                  if (Dist > 0) and (Dist <= ANode.ProxDist) then
                  begin
                    if CntS >= CapS then begin if CapS = 0 then CapS := 8 else CapS := CapS * 2; SetLength(ASpans, CapS); end;
                    ASpans[CntS].StartOrd := LSpans[I].StartOrd;
                    ASpans[CntS].EndOrd := RSpans[J].EndOrd;
                    ASpans[CntS].Field := LSpans[I].Field;
                    Inc(CntS);
                    for K := 0 to High(LHits) do
                      if (LHits[K].Ordinal >= LSpans[I].StartOrd) and (LHits[K].Ordinal <= LSpans[I].EndOrd) then
                      begin
                        if CntH >= CapH then begin if CapH = 0 then CapH := 16 else CapH := CapH * 2; SetLength(AHits, CapH); end;
                        AHits[CntH] := LHits[K];
                        Inc(CntH);
                      end;
                    for K := 0 to High(RHits) do
                      if (RHits[K].Ordinal >= RSpans[J].StartOrd) and (RHits[K].Ordinal <= RSpans[J].EndOrd) then
                      begin
                        if CntH >= CapH then begin if CapH = 0 then CapH := 16 else CapH := CapH * 2; SetLength(AHits, CapH); end;
                        AHits[CntH] := RHits[K];
                        Inc(CntH);
                      end;
                  end;
                end
                else
                begin
                  // W/N bidirecional: A antes de B ou B antes de A dentro de N palavras
                  if RSpans[J].StartOrd > LSpans[I].EndOrd then
                    Dist := RSpans[J].StartOrd - LSpans[I].EndOrd
                  else if LSpans[I].StartOrd > RSpans[J].EndOrd then
                    Dist := LSpans[I].StartOrd - RSpans[J].EndOrd
                  else
                    Dist := 0;
                  if (Dist > 0) and (Dist <= ANode.ProxDist) then
                  begin
                    if CntS >= CapS then begin if CapS = 0 then CapS := 8 else CapS := CapS * 2; SetLength(ASpans, CapS); end;
                    ASpans[CntS].StartOrd := Min(LSpans[I].StartOrd, RSpans[J].StartOrd);
                    ASpans[CntS].EndOrd := Max(LSpans[I].EndOrd, RSpans[J].EndOrd);
                    ASpans[CntS].Field := LSpans[I].Field;
                    Inc(CntS);
                    for K := 0 to High(LHits) do
                      if (LHits[K].Ordinal >= LSpans[I].StartOrd) and (LHits[K].Ordinal <= LSpans[I].EndOrd) then
                      begin
                        if CntH >= CapH then begin if CapH = 0 then CapH := 16 else CapH := CapH * 2; SetLength(AHits, CapH); end;
                        AHits[CntH] := LHits[K];
                        Inc(CntH);
                      end;
                    for K := 0 to High(RHits) do
                      if (RHits[K].Ordinal >= RSpans[J].StartOrd) and (RHits[K].Ordinal <= RSpans[J].EndOrd) then
                      begin
                        if CntH >= CapH then begin if CapH = 0 then CapH := 16 else CapH := CapH * 2; SetLength(AHits, CapH); end;
                        AHits[CntH] := RHits[K];
                        Inc(CntH);
                      end;
                  end;
                end;
              end;
            end;
            SetLength(ASpans, CntS);
            SetLength(AHits, CntH);
            AMatched := CntS > 0;
            if AMatched then
              ATreeScore := LScore + RScore;
          end;
        end;
      end;

    nkNotWithin:
      begin
        EvalNode(ADoc, ANode.Left, AOpts, AScopeField, LMatched, LSpans, LHits, LScore);
        if LMatched then
        begin
          EvalNode(ADoc, ANode.Right, AOpts, AScopeField, RMatched, RSpans, RHits, RScore);
          if not RMatched then
          begin
            AMatched := True;
            ASpans := LSpans;
            AHits := LHits;
            ATreeScore := LScore;
          end
          else
          begin
            CapS := 0; CntS := 0;
            CapH := 0; CntH := 0;
            for I := 0 to High(LSpans) do
            begin
              HasNearby := False;
              for J := 0 to High(RSpans) do
              begin
                if RSpans[J].StartOrd > LSpans[I].EndOrd then
                  Dist := RSpans[J].StartOrd - LSpans[I].EndOrd
                else if LSpans[I].StartOrd > RSpans[J].EndOrd then
                  Dist := LSpans[I].StartOrd - RSpans[J].EndOrd
                else
                  Dist := 0;
                if Dist <= ANode.ProxDist then
                begin
                  HasNearby := True;
                  Break;
                end;
              end;
              if not HasNearby then
              begin
                if CntS >= CapS then begin if CapS = 0 then CapS := 8 else CapS := CapS * 2; SetLength(ASpans, CapS); end;
                ASpans[CntS] := LSpans[I];
                Inc(CntS);
                for K := 0 to High(LHits) do
                  if (LHits[K].Ordinal >= LSpans[I].StartOrd) and (LHits[K].Ordinal <= LSpans[I].EndOrd) then
                  begin
                    if CntH >= CapH then begin if CapH = 0 then CapH := 16 else CapH := CapH * 2; SetLength(AHits, CapH); end;
                    AHits[CntH] := LHits[K];
                    Inc(CntH);
                  end;
              end;
            end;
            SetLength(ASpans, CntS);
            SetLength(AHits, CntH);
            AMatched := CntS > 0;
            if AMatched then
              ATreeScore := LScore;
          end;
        end;
      end;
  end;

  Result := AMatched;
end;

function TDtSearchIndex.ComputeRawScore(ADoc: TDtIndexedDoc; var AHits: TDtHitArray;
  ABaseTreeScore: Double; AUseCluster: Boolean): Double;
var
  I, Pos, PrevPos, Dist, PrevDist, Streak, Bonus: Integer;
  PosWeight, ClusterWeight, ClusterSum, TermBoost, FieldMult: Double;
begin
  SortAndDeduplicateHits(AHits);
  if Length(AHits) = 0 then
  begin
    Result := ABaseTreeScore / Sqrt(Max(1.0, ADoc.TotalWordCount));
    Exit;
  end;

  // Formula recuperada de CalcTreeScore / calcScore (dtengine64.dll):
  // - Peso posicional decai com distancia do inicio (0..63 => 81 - pos)
  // - Bonus por sequencia de hits proximos (dist <= 5) com streak acumulativo
  // - Normalizacao por Sqrt(DocWordCount) e multiplicadores de campo/peso
  ClusterSum := 0.0;
  Streak := 0;
  PrevPos := -1000;
  PrevDist := 0;

  for I := 0 to High(AHits) do
  begin
    Pos := AHits[I].Ordinal;
    if Pos < 64 then
      PosWeight := 81 - Pos
    else if Pos < 256 then
      PosWeight := 15 - ((Pos - 64) div 19)
    else if Pos < 1024 then
      PosWeight := 4
    else if Pos < 10000 then
      PosWeight := 2
    else
      PosWeight := 1;

    if PosWeight < 1 then
      PosWeight := 1;

    if (I > 0) and AUseCluster then
    begin
      Dist := Abs(Pos - PrevPos);
      if Dist <= 5 then
      begin
        Inc(Streak);
        if Dist = 1 then
        begin
          if PrevDist = 1 then Bonus := 12 else Bonus := 6;
        end
        else if Dist = 2 then
          Bonus := 2
        else if Dist <= 4 then
          Bonus := 1
        else
          Bonus := 0;
        PrevDist := Dist;
      end
      else
      begin
        Streak := 0;
        PrevDist := 0;
        Bonus := 1;
      end;
    end
    else
    begin
      Streak := 0;
      PrevDist := 0;
      Bonus := 1;
    end;

    FieldMult := FieldScoreWeight(AHits[I].Field);
    if AHits[I].TermWeight > 1 then
      TermBoost := Min(25, AHits[I].TermWeight * AHits[I].TermWeight)
    else
      TermBoost := 1.0;

    ClusterWeight := (Bonus + 2 * Streak) * FieldMult * Sqrt(TermBoost);
    ClusterSum := ClusterSum + ClusterWeight * PosWeight;
    PrevPos := Pos;
  end;

  Result := (ABaseTreeScore / Sqrt(Max(1.0, ADoc.TotalWordCount))) * Sqrt(Max(1.0, ClusterSum));
end;

function CompareResults(const A, B: TDtSearchResult; ASort: TDtSortMode): Integer;
begin
  case ASort of
    dtsHymnNumberTitle:
      begin
        Result := CompareText(A.Numero, B.Numero);
        if Result = 0 then
          Result := CompareText(A.Titulo, B.Titulo);
      end;
    dtsHitsCount:
      begin
        if A.HitsCount > B.HitsCount then Result := -1
        else if A.HitsCount < B.HitsCount then Result := 1
        else if A.RawScore > B.RawScore then Result := -1
        else if A.RawScore < B.RawScore then Result := 1
        else
        begin
          Result := CompareText(A.Numero, B.Numero);
          if Result = 0 then Result := CompareText(A.Titulo, B.Titulo);
        end;
      end;
  else
    // dtsRelevance (padrao dtSearch)
    if A.RawScore > B.RawScore then Result := -1
    else if A.RawScore < B.RawScore then Result := 1
    else if A.HitsCount > B.HitsCount then Result := -1
    else if A.HitsCount < B.HitsCount then Result := 1
    else
    begin
      Result := CompareText(A.Numero, B.Numero);
      if Result = 0 then Result := CompareText(A.Titulo, B.Titulo);
    end;
  end;
end;

procedure SortSearchResults(var Arr: TDtSearchResultArray; L, R: Integer; ASort: TDtSortMode);
var
  I, J: Integer;
  Pivot, Tmp: TDtSearchResult;
begin
  if L >= R then Exit;
  I := L;
  J := R;
  Pivot := Arr[(L + R) div 2];
  repeat
    while CompareResults(Arr[I], Pivot, ASort) < 0 do Inc(I);
    while CompareResults(Arr[J], Pivot, ASort) > 0 do Dec(J);
    if I <= J then
    begin
      if I <> J then
      begin
        Tmp := Arr[I];
        Arr[I] := Arr[J];
        Arr[J] := Tmp;
      end;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if L < J then SortSearchResults(Arr, L, J, ASort);
  if I < R then SortSearchResults(Arr, I, R, ASort);
end;

function BuildSnippetAroundOrdinal(ADoc: TDtIndexedDoc; ABestOrd: Integer): string;
var
  I, StartI, EndI, BestIdx: Integer;
begin
  Result := '';
  if ADoc.TokenCount = 0 then Exit;
  BestIdx := 0;
  for I := 0 to ADoc.TokenCount - 1 do
  begin
    if ADoc.Tokens[I].Ordinal >= ABestOrd then
    begin
      BestIdx := I;
      Break;
    end;
  end;
  StartI := Max(0, BestIdx - 3);
  EndI := Min(ADoc.TokenCount - 1, BestIdx + 8);
  for I := StartI to EndI do
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + ADoc.Tokens[I].ExactLower;
  end;
end;

procedure TDtSearchIndex.Search(const AQueryText: string; const AOpts: TDtSearchOptions;
  APastasPermitidas: TStrings; out AResults: TDtSearchResultArray;
  out ATotalHitsAll: Integer; out AParseError: string);
var
  Parser: TDtQueryParser;
  Root: TDtQueryNode;
  I, Cnt, Cap, Pct: Integer;
  Doc: TDtIndexedDoc;
  Matched, RestrictPastas: Boolean;
  Spans: TDtSpanArray;
  Hits: TDtHitArray;
  TreeScore, RawScore, MinRaw, MaxRaw, MinBase, Denom: Double;
begin
  SetLength(AResults, 0);
  ATotalHitsAll := 0;
  AParseError := '';

  Parser := TDtQueryParser.Create;
  try
    Root := Parser.Parse(AQueryText, AOpts.Mode, AParseError);
  finally
    Parser.Free;
  end;

  try
    AnnotateQueryPrefixes(Root, AQueryText);
    RestrictPastas := (APastasPermitidas <> nil) and (APastasPermitidas.Count > 0);
    Cap := 0;
    Cnt := 0;
    MinRaw := 0.0;
    MaxRaw := 0.0;

    for I := 0 to FDocs.Count - 1 do
    begin
      Doc := TDtIndexedDoc(FDocs[I]);
      if RestrictPastas and (APastasPermitidas.IndexOf(Doc.Pasta) < 0) then
        Continue;

      EvalNode(Doc, Root, AOpts, AOpts.FieldScope, Matched, Spans, Hits, TreeScore);
      if Matched then
      begin
        RawScore := ComputeRawScore(Doc, Hits, TreeScore, True);
        if Cnt >= Cap then
        begin
          if Cap = 0 then Cap := 64 else Cap := Cap * 2;
          SetLength(AResults, Cap);
        end;
        AResults[Cnt].IdHino := Doc.IdHino;
        AResults[Cnt].Numero := Doc.Numero;
        AResults[Cnt].Titulo := Doc.Titulo;
        AResults[Cnt].Autor := Doc.Autor;
        AResults[Cnt].Pasta := Doc.Pasta;
        AResults[Cnt].HitsCount := Length(Hits);
        AResults[Cnt].RawScore := RawScore;
        if Length(Hits) > 0 then
        begin
          AResults[Cnt].BestOrdinal := Hits[0].Ordinal;
          AResults[Cnt].Snippet := BuildSnippetAroundOrdinal(Doc, Hits[0].Ordinal);
        end
        else
        begin
          AResults[Cnt].BestOrdinal := 0;
          AResults[Cnt].Snippet := '';
        end;

        if Cnt = 0 then
        begin
          MinRaw := RawScore;
          MaxRaw := RawScore;
        end
        else
        begin
          if RawScore < MinRaw then MinRaw := RawScore;
          if RawScore > MaxRaw then MaxRaw := RawScore;
        end;

        Inc(ATotalHitsAll, AResults[Cnt].HitsCount);
        Inc(Cnt);
      end;
    end;

    SetLength(AResults, Cnt);
    if Cnt = 0 then Exit;

    // Normalizacao CSearchResults::calcScores recuperada do dtengine64.dll:
    // minBase := Min(0.0, MinRawScore); denom := MaxRaw - minBase + 1.0;
    // ScorePercent := Clamp(Trunc(((Raw - minBase + 1.0) * 100.0) / denom), 1, 100)
    MinBase := Min(0.0, MinRaw);
    Denom := MaxRaw - MinBase + 1.0;
    for I := 0 to Cnt - 1 do
    begin
      if Denom <= 0.0 then
        Pct := 100
      else
        Pct := Trunc(((AResults[I].RawScore - MinBase + 1.0) * 100.0) / Denom);
      if Pct < 1 then Pct := 1;
      if Pct > 100 then Pct := 100;
      AResults[I].ScorePercent := Pct;
    end;

    if Cnt > 1 then
      SortSearchResults(AResults, 0, Cnt - 1, AOpts.SortMode);
  finally
    Root.Free;
  end;
end;

function IsPortugueseStopWord(const W: string): Boolean;
begin
  Result :=
    (W = 'a') or (W = 'o') or (W = 'e') or (W = 'as') or (W = 'os') or
    (W = 'de') or (W = 'do') or (W = 'da') or (W = 'dos') or (W = 'das') or
    (W = 'em') or (W = 'no') or (W = 'na') or (W = 'nos') or (W = 'nas') or
    (W = 'um') or (W = 'uma') or (W = 'por') or (W = 'para') or (W = 'pra') or
    (W = 'com') or (W = 'que') or (W = 'se') or (W = 'ao') or (W = 'aos') or
    (W = 'ou') or (W = 'te') or (W = 'me') or (W = 'eu') or (W = 'tu');
end;

procedure SortWordFreqs(var Arr: TDtWordFreqArray; L, R: Integer);
var
  I, J: Integer;
  Pivot, Tmp: TDtWordFreqItem;
  function Cmp(const A, B: TDtWordFreqItem): Integer;
  begin
    if A.TotalCount > B.TotalCount then Result := -1
    else if A.TotalCount < B.TotalCount then Result := 1
    else Result := CompareText(A.Word, B.Word);
  end;
begin
  if L >= R then Exit;
  I := L;
  J := R;
  Pivot := Arr[(L + R) div 2];
  repeat
    while Cmp(Arr[I], Pivot) < 0 do Inc(I);
    while Cmp(Arr[J], Pivot) > 0 do Dec(J);
    if I <= J then
    begin
      if I <> J then begin Tmp := Arr[I]; Arr[I] := Arr[J]; Arr[J] := Tmp; end;
      Inc(I); Dec(J);
    end;
  until I > J;
  if L < J then SortWordFreqs(Arr, L, J);
  if I < R then SortWordFreqs(Arr, I, R);
end;

procedure TDtSearchIndex.GetWordFrequencies(APastasPermitidas: TStrings;
  const AFiltroPrefixo: string; AMaxItens: Integer;
  AIgnorarStopWordsCurtas: Boolean; out AFreqs: TDtWordFreqArray);
var
  DocMask: array of Boolean;
  I, J, Cnt, Cap, SumFreq, SumDocs: Integer;
  RestrictPastas, HasPrefix: Boolean;
  FoldPrefix, W: string;
begin
  SetLength(AFreqs, 0);
  if FDocs.Count = 0 then Exit;

  RestrictPastas := (APastasPermitidas <> nil) and (APastasPermitidas.Count > 0);
  SetLength(DocMask, FDocs.Count);
  for I := 0 to FDocs.Count - 1 do
    DocMask[I] := (not RestrictPastas) or (APastasPermitidas.IndexOf(TDtIndexedDoc(FDocs[I]).Pasta) >= 0);

  FoldPrefix := DtFoldWord(Trim(AFiltroPrefixo));
  HasPrefix := FoldPrefix <> '';

  Cap := 0;
  Cnt := 0;
  for I := 0 to FWordCount - 1 do
  begin
    W := FWords[I].FoldedWord;
    if W = '' then Continue;
    if HasPrefix and (Pos(FoldPrefix, W) <> 1) then Continue;
    if AIgnorarStopWordsCurtas and ((Length(W) < 2) or IsPortugueseStopWord(W)) then Continue;

    SumFreq := 0;
    SumDocs := 0;
    if not RestrictPastas then
    begin
      SumFreq := FWords[I].TotalCount;
      SumDocs := FWords[I].PostingCount;
    end
    else
    begin
      for J := 0 to FWords[I].PostingCount - 1 do
      begin
        if DocMask[FWords[I].Postings[J].DocIndex] then
        begin
          Inc(SumFreq, FWords[I].Postings[J].Freq);
          Inc(SumDocs);
        end;
      end;
    end;

    if SumFreq > 0 then
    begin
      if Cnt >= Cap then
      begin
        if Cap = 0 then Cap := 256 else Cap := Cap * 2;
        SetLength(AFreqs, Cap);
      end;
      AFreqs[Cnt].Word := W;
      AFreqs[Cnt].TotalCount := SumFreq;
      AFreqs[Cnt].DocCount := SumDocs;
      Inc(Cnt);
    end;
  end;

  SetLength(AFreqs, Cnt);
  if Cnt > 1 then
    SortWordFreqs(AFreqs, 0, Cnt - 1);
  if (AMaxItens > 0) and (Cnt > AMaxItens) then
    SetLength(AFreqs, AMaxItens);
end;

procedure TDtSearchIndex.CollectHighlightTerms(ANode: TDtQueryNode; AOut: TStrings);
var
  I, DummySlot: Integer;
  RawTerm, LowerT, QFold, EmitTok: string;
  CanPref: Boolean;

  procedure MaybeAddTerm(const ARaw: string; ACanPref: Boolean);
  begin
    RawTerm := Trim(ARaw);
    LowerT := LowerCase(RawTerm);
    if (RawTerm = '') or (LowerT = 'xfirstword') or (LowerT = 'xlastword') then
      Exit;
    QFold := DtFoldWord(RawTerm);
    if ACanPref and (Length(QFold) >= 3) and (Pos('*', QFold) = 0) and (Pos('?', QFold) = 0) and
       (FindWordSlot(QFold, DummySlot) < 0) then
      EmitTok := RawTerm + '*'
    else
      EmitTok := ARaw;
    if AOut.IndexOf(EmitTok) < 0 then
      AOut.Add(EmitTok);
  end;

begin
  if ANode = nil then Exit;
  case ANode.Kind of
    nkTerm:
      MaybeAddTerm(ANode.Text, ANode.AllowPrefix);
    nkPhrase:
      for I := 0 to ANode.Terms.Count - 1 do
      begin
        CanPref := (Length(ANode.TermAllowPrefix) = ANode.Terms.Count) and ANode.TermAllowPrefix[I];
        MaybeAddTerm(ANode.Terms[I], CanPref);
      end;
    nkAnd, nkOr, nkWithin, nkPre, nkNotWithin, nkAndNot, nkFieldFilter:
      begin
        CollectHighlightTerms(ANode.Left, AOut);
        if not (ANode.Kind in [nkAndNot, nkNotWithin, nkFieldFilter]) then
          CollectHighlightTerms(ANode.Right, AOut);
      end;
  end;
end;

procedure TDtSearchIndex.ExtractHighlightTokens(const AQueryText: string;
  const AOpts: TDtSearchOptions; AOutTokens: TStrings);
var
  Parser: TDtQueryParser;
  Root: TDtQueryNode;
  Err: string;
begin
  AOutTokens.Clear;
  if Trim(AQueryText) = '' then Exit;
  Parser := TDtQueryParser.Create;
  try
    Root := Parser.Parse(AQueryText, AOpts.Mode, Err);
    try
      AnnotateQueryPrefixes(Root, AQueryText);
      CollectHighlightTerms(Root, AOutTokens);
    finally
      Root.Free;
    end;
  finally
    Parser.Free;
  end;
end;

end.
