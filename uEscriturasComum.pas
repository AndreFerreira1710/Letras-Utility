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
  IB_Components, IB_Access, udmDados, uTextoUtils, uWebButton;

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

procedure DesenharTextoComDestaque(ACanvas: TCanvas; const ARect: TRect;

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

      TokenNorm := UpperCase(uTextoUtils.RemoverAcentos(Token));

      Destacar := False;

      for J := 0 to APalavrasDestaque.Count - 1 do

      begin

        PalNorm := UpperCase(uTextoUtils.RemoverAcentos(APalavrasDestaque[J]));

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
