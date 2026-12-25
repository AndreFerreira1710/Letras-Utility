unit uEscriturasComum;

{ Tipos e rotinas compartilhados entre a Projecao (uFormBibliaMens) e a
  Pesquisa nas Escrituras (uFormPesquisaEscrituras): itens de Biblia,
  Mensagem e Estudo, extracao de palavras, casamento de busca e desenho
  de texto com destaque. Movidos de uFormBibliaMens sem mudanca. }

interface

uses
  Windows, SysUtils, Classes, Graphics;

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
    function Copia: TItemBuscaBiblia;
  end;

  { Uma palavra digitada na busca, ou a frase inteira. E a regra do motor das Mensagens
    (_termo_digitado, em gemini_wmb_search.py): mudou la, mude aqui.
    - A palavra vale no comeco das palavras; com ate 3 letras, e os numeros, so inteira ou no
      plural. Na frase, todas inteiras e na mesma ordem.
    - Letra digitada com acento tem de estar igual ou com crase, que os textos trazem por engano
      no lugar dos outros acentos; digitada sem acento, vale em qualquer forma.
    - APedaco: segunda tentativa, quando nada foi achado. A palavra vale no meio das outras,
      e a frase pode parar no meio da ultima. }
  TTermoBusca = class
  private
    FPalavras: string;    { como em SoPalavras, sem os espacos das pontas }
    FAcentos: string;     { as letras digitadas com acento, nas mesmas posicoes; '?' nas outras }
    FSequencia: Boolean;  { frase, ou mais de uma palavra }
    FComeco: Boolean;     { basta o comeco da palavra }
    FPlural: Boolean;     { inteira ou no plural }
    function Posicao(const ATexto: string; AInicio: Integer; APedaco: Boolean): Integer;
  public
    constructor Create(const ADigitado: string; AFrase: Boolean);
    { ATexto vem de SoPalavras }
    function EstaEm(const ATexto: string; APedaco: Boolean): Boolean;
    function TemAcento(APedaco: Boolean): Boolean;
    function ComMesmoAcento(const ATextoOriginal: string; APedaco: Boolean): Boolean;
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

procedure LimparListaObjetos(ALista: TList);
procedure ExtrairPalavrasBusca(const ATermo: string; AList: TStringList;
  ARemoverComuns: Boolean = True);
function TextoCasaComBusca(const ATextoSemAcento: string;
  APalavras: TStringList; AModo: Integer; const AFraseSemAcento: string): Boolean;
{ So as palavras do texto, em maiusculas e com um espaco de cada lado: ' HAJA LUZ '. As formas
  com e sem acento tem as letras nas mesmas posicoes. }
function SoPalavras(const ATexto: string; AComAcento: Boolean = False): string;
{ Onde a palavra aparece no texto (os dois sem acento e em maiusculas), pela regra da busca:
  no comeco de uma palavra; com ate 3 letras, so inteira ou no plural.
  Com ANoMeio, em qualquer lugar. }
function PosPalavra(const APalavra, ATexto: string; AInicio: Integer;
  ANoMeio: Boolean = False): Integer;
{ Em quantas linhas o texto cabe na largura dada, com quebra so nos espacos }
function ContarLinhas(ACanvas: TCanvas; const ATexto: string; ALargura: Integer): Integer;
procedure DesenharTextoComDestaque(ACanvas: TCanvas; const ARect: TRect;
  const ATexto: string; APalavrasDestaque: TStringList;
  ACorTexto: TColor; AFonteTam: Integer);
function FormatDateBrSimples(const ADateStr: string): string;
function ExtrairCampoJsonVal(const ABloco, AChave: string): string;
{ Reconhece 'Jo 3:16', 'Joao 3', '1 Co 13.4'... (consulta BIBLIA_LIVROS). }
function TentarInterpretarReferencia(const ATexto: string;
  out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;

implementation

uses
  StrUtils, IB_Components, IB_Access, udmDados, uTextoUtils, uWebButton;

procedure LimparListaObjetos(ALista: TList);

var

  I: Integer;

begin

  if ALista = nil then Exit;

  for I := 0 to ALista.Count - 1 do

    TObject(ALista[I]).Free;

  ALista.Clear;

end;

procedure ExtrairPalavrasBusca(const ATermo: string; AList: TStringList;
  ARemoverComuns: Boolean);
const
  { 'da', 'que', 'para'... casam dentro de quase tudo ('vinda', 'Adao') e so
    poluem a busca e o destaque }
  PALAVRAS_COMUNS = '|DA|DE|DO|DAS|DOS|EM|NA|NO|NAS|NOS|UM|UMA|UNS|UMAS|AO|AOS|AS|OS|OU|SE|' +
    'QUE|POR|PARA|PRA|COM|SEM|LHE|ME|TE|SEU|SUA|SEUS|SUAS|MAS|COMO|MAIS|JA|NAO|' +
    'ESTE|ESTA|ISSO|ISTO|ESSE|ESSA|ERA|FOI|SER|TEM|HA|';
var
  S, Pal: string;
  I, Conteudo: Integer;

  function Comum(const APal: string): Boolean;
  begin
    Result := Pos('|' + UpperCase(uTextoUtils.RemoverAcentos(APal)) + '|', PALAVRAS_COMUNS) > 0;
  end;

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

  { sai das palavras comuns so se sobrar ao menos uma de conteudo }
  if not ARemoverComuns then Exit;
  Conteudo := 0;
  for I := 0 to AList.Count - 1 do
    if not Comum(AList[I]) then
      Inc(Conteudo);
  if Conteudo = 0 then Exit;
  for I := AList.Count - 1 downto 0 do
    if Comum(AList[I]) then
      AList.Delete(I);
end;

function TextoCasaComBusca(const ATextoSemAcento: string;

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

      if Pos(UpperCase(uTextoUtils.RemoverAcentos(APalavras[I])), ATextoSemAcento) = 0 then

      begin

        Result := False;

        Exit;

      end;

  end

  else { Qualquer palavra }

  begin

    for I := 0 to APalavras.Count - 1 do

      if Pos(UpperCase(uTextoUtils.RemoverAcentos(APalavras[I])), ATextoSemAcento) > 0 then

      begin

        Result := True;

        Exit;

      end;

  end;

end;

function TItemBuscaBiblia.Copia: TItemBuscaBiblia;
begin
  Result := TItemBuscaBiblia.Create;
  Result.IDVersiculo := IDVersiculo;
  Result.IDLivro := IDLivro;
  Result.NomeLivro := NomeLivro;
  Result.Abreviacao := Abreviacao;
  Result.Testamento := Testamento;
  Result.Capitulo := Capitulo;
  Result.Versiculo := Versiculo;
  Result.Referencia := Referencia;
  Result.Texto := Texto;
end;

function SoPalavras(const ATexto: string; AComAcento: Boolean): string;
var
  SemAcento, Letras: string;
  I, N: Integer;
begin
  SemAcento := UpperCase(uTextoUtils.RemoverAcentos(ATexto));
  if AComAcento then
    Letras := AnsiUpperCase(ATexto)
  else
    Letras := SemAcento;
  SetLength(Result, Length(ATexto) + 2);
  Result[1] := ' ';
  N := 1;
  for I := 1 to Length(SemAcento) do
    if SemAcento[I] in ['A'..'Z', '0'..'9'] then
    begin
      Inc(N);
      Result[N] := Letras[I];
    end
    else if Result[N] <> ' ' then
    begin
      Inc(N);
      Result[N] := ' ';
    end;
  if Result[N] <> ' ' then
  begin
    Inc(N);
    Result[N] := ' ';
  end;
  SetLength(Result, N);
end;

constructor TTermoBusca.Create(const ADigitado: string; AFrase: Boolean);
var
  I: Integer;
  Numero: Boolean;
begin
  FPalavras := Trim(SoPalavras(ADigitado));
  FSequencia := AFrase or (Pos(' ', FPalavras) > 0);
  FAcentos := Trim(SoPalavras(ADigitado, True));
  Numero := True;
  for I := 1 to Length(FPalavras) do
  begin
    Numero := Numero and (FPalavras[I] in ['0'..'9']);
    if FAcentos[I] = FPalavras[I] then
      FAcentos[I] := '?';
  end;
  FPlural := (not FSequencia) and (not Numero) and (Length(FPalavras) <= 3);
  FComeco := (not FSequencia) and (not Numero) and (Length(FPalavras) > 3);
end;

{ Posicao da primeira letra do termo na proxima vez em que ele aparece, ou 0 }
function TTermoBusca.Posicao(const ATexto: string; AInicio: Integer; APedaco: Boolean): Integer;
var
  Procurado: string;
  Fim: Integer;
begin
  Result := 0;
  if FPalavras = '' then Exit;
  if APedaco and (not FSequencia) then
  begin
    Result := PosEx(FPalavras, ATexto, AInicio);
    Exit;
  end;
  Procurado := ' ' + FPalavras;
  Result := PosEx(Procurado, ATexto, AInicio);
  while Result > 0 do
  begin
    Fim := Result + Length(Procurado);
    if APedaco or FComeco or (ATexto[Fim] = ' ') or
       (FPlural and ((Copy(ATexto, Fim, 2) = 'S ') or (Copy(ATexto, Fim, 3) = 'ES '))) then
    begin
      Inc(Result);
      Exit;
    end;
    Result := PosEx(Procurado, ATexto, Result + 1);
  end;
end;

function TTermoBusca.EstaEm(const ATexto: string; APedaco: Boolean): Boolean;
begin
  Result := Posicao(ATexto, 1, APedaco) > 0;
end;

{ Na frase pela metade o acento nao conta }
function TTermoBusca.TemAcento(APedaco: Boolean): Boolean;
begin
  Result := (FAcentos <> StringOfChar('?', Length(FAcentos))) and not (APedaco and FSequencia);
end;

function TTermoBusca.ComMesmoAcento(const ATextoOriginal: string; APedaco: Boolean): Boolean;
var
  Texto, Escrito: string;
  P, I: Integer;

  function Aceita(ADigitada, AEscrita: Char): Boolean;
  const
    CRASES = [#192, #200, #204, #210, #217];  { o agudo e o caractere seguinte }
  begin
    Result := (ADigitada = '?') or (AEscrita = ADigitada) or (AEscrita in CRASES) or
      ((ADigitada in CRASES) and (AEscrita = Succ(ADigitada)));
  end;

begin
  Result := False;
  Texto := SoPalavras(ATextoOriginal);
  Escrito := SoPalavras(ATextoOriginal, True);
  P := Posicao(Texto, 1, APedaco);
  while (P > 0) and (not Result) do
  begin
    Result := True;
    for I := 1 to Length(FAcentos) do
      Result := Result and Aceita(FAcentos[I], Escrito[P + I - 1]);
    P := Posicao(Texto, P + 1, APedaco);
  end;
end;

function PosPalavra(const APalavra, ATexto: string; AInicio: Integer;
  ANoMeio: Boolean): Integer;

  function Letra(AIndice: Integer): Boolean;
  begin
    Result := (AIndice >= 1) and (AIndice <= Length(ATexto)) and
      (ATexto[AIndice] in ['A'..'Z', '0'..'9']);
  end;

var
  Fim: Integer;
begin
  Result := 0;
  if APalavra = '' then Exit;
  Result := PosEx(APalavra, ATexto, AInicio);
  while (Result > 0) and (not ANoMeio) do
  begin
    if not Letra(Result - 1) then
    begin
      if Length(APalavra) > 3 then Exit;
      Fim := Result + Length(APalavra);
      if Copy(ATexto, Fim, 2) = 'ES' then
        Inc(Fim, 2)
      else if Copy(ATexto, Fim, 1) = 'S' then
        Inc(Fim);
      if not Letra(Fim) then Exit;
    end;
    Result := PosEx(APalavra, ATexto, Result + 1);
  end;
end;

{ Uma chamada so ao Windows: o DrawText com DT_CALCRECT leva uns 2 ms por paragrafo, e a
  lista de resultados chega a 600 }
function ContarLinhas(ACanvas: TCanvas; const ATexto: string; ALargura: Integer): Integer;
var
  Ate: array of Integer;  { largura do inicio do texto ate cada letra }
  Tam: TSize;
  I, XLinha, XPalavra: Integer;
begin
  Result := 1;
  if ATexto = '' then Exit;
  SetLength(Ate, Length(ATexto) + 1);
  Ate[0] := 0;
  GetTextExtentExPoint(ACanvas.Handle, PChar(ATexto), Length(ATexto), 0, nil, @Ate[1], Tam);
  XLinha := 0;
  I := 1;
  while I <= Length(ATexto) do
  begin
    XPalavra := Ate[I - 1];
    while (I <= Length(ATexto)) and (ATexto[I] <> ' ') do
      Inc(I);
    if (Ate[I - 1] - XLinha > ALargura) and (XPalavra > XLinha) then
    begin
      Inc(Result);
      XLinha := XPalavra;
    end;
    while (I <= Length(ATexto)) and (ATexto[I] = ' ') do
      Inc(I);
  end;
end;

procedure DesenharTextoComDestaque(ACanvas: TCanvas; const ARect: TRect;

  const ATexto: string; APalavrasDestaque: TStringList;

  ACorTexto: TColor; AFonteTam: Integer);

var

  PalavrasTexto: TStringList;

  I, J, CurX, CurY, LineH, W, SpaceW: Integer;

  Token, TokenNorm, TextoNorm, PalNorm, S: string;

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

    TextoNorm := UpperCase(uTextoUtils.RemoverAcentos(S));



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

      TokenNorm := UpperCase(uTextoUtils.RemoverAcentos(Token));

      Destacar := False;

      for J := 0 to APalavrasDestaque.Count - 1 do

      begin

        PalNorm := UpperCase(uTextoUtils.RemoverAcentos(APalavrasDestaque[J]));

        { no meio de outra palavra, so se o trecho nao tiver a palavra propriamente dita }

        if PosPalavra(PalNorm, TokenNorm, 1, PosPalavra(PalNorm, TextoNorm, 1) = 0) > 0 then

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

function TentarInterpretarReferencia(const ATexto: string;

  out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;

var

  S, ParteLivro, ParteLivroAc, ParteNum, Num1, Num2: string;
  I, N, PosNum, PDiv, Passo, Achou: Integer;
  Casou: Boolean;
  qrTmp: TIB_Query;
  Ids, QtdCaps: array of Integer;
  Nomes, Abrevs, NomesAc, AbrevsAc: array of string;

  function Sem(const AStr: string): string;
  begin
    Result := StringReplace(AStr, ' ', '', [rfReplaceAll]);
    Result := StringReplace(Result, '.', '', [rfReplaceAll]);
  end;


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



  ParteLivro := UpperCase(uTextoUtils.RemoverAcentos(Trim(Copy(S, 1, PosNum - 1))));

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



  { Sigla exata (com acento: 'Jo' = Joao, 'J'#243' = J'#243') > nome exato > sigla ou
    nome sem acento > inicio do nome. Espacos sao ignorados ('1 Jo' = '1Jo'). }
  ParteLivroAc := Sem(AnsiUpperCase(Trim(Copy(S, 1, PosNum - 1))));
  ParteLivro := Sem(ParteLivro);
  SetLength(Ids, 0);
  qrTmp := TIB_Query.Create(nil);
  try
    qrTmp.IB_Connection := dmDados.cnMestre;
    qrTmp.IB_Transaction := dmDados.IB_Transaction1;
    qrTmp.SQL.Text := 'SELECT ID_LIVRO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';
    qrTmp.Open;
    while not qrTmp.Eof do
    begin
      N := Length(Ids);
      SetLength(Ids, N + 1);
      SetLength(QtdCaps, N + 1);
      SetLength(Nomes, N + 1);
      SetLength(Abrevs, N + 1);
      SetLength(NomesAc, N + 1);
      SetLength(AbrevsAc, N + 1);
      Ids[N] := qrTmp.FieldByName('ID_LIVRO').AsInteger;
      QtdCaps[N] := qrTmp.FieldByName('QTD_CAPITULOS').AsInteger;
      NomesAc[N] := Sem(AnsiUpperCase(Trim(qrTmp.FieldByName('NOME').AsString)));
      AbrevsAc[N] := Sem(AnsiUpperCase(Trim(qrTmp.FieldByName('ABREVIACAO').AsString)));
      Nomes[N] := Sem(UpperCase(uTextoUtils.RemoverAcentos(qrTmp.FieldByName('NOME').AsString)));
      Abrevs[N] := Sem(UpperCase(uTextoUtils.RemoverAcentos(qrTmp.FieldByName('ABREVIACAO').AsString)));
      qrTmp.Next;
    end;
    qrTmp.Close;
  finally
    qrTmp.Free;
  end;

  Achou := -1;
  for Passo := 1 to 4 do
  begin
    for I := 0 to High(Ids) do
    begin
      case Passo of
        1: Casou := (ParteLivroAc <> '') and (ParteLivroAc = AbrevsAc[I]);
        2: Casou := (ParteLivroAc <> '') and (ParteLivroAc = NomesAc[I]);
        3: Casou := (ParteLivro = Abrevs[I]) or (ParteLivro = Nomes[I]);
      else
        Casou := (ParteLivro <> '') and (Pos(ParteLivro, Nomes[I]) = 1);
      end;
      if Casou then
      begin
        Achou := I;
        Break;
      end;
    end;
    if Achou >= 0 then Break;
  end;
  if Achou < 0 then Exit;

  ALivroID := Ids[Achou];
  if ACapitulo > QtdCaps[Achou] then
    ACapitulo := QtdCaps[Achou];
  Result := True;
end;

end.
