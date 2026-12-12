program TesteBuscaLetraWeb;

{ Testes automaticos da pesquisa de letras na internet (uLetraWebProvedores).

  Sem parametros: usa as respostas gravadas em amostras\ (nao acessa a
  internet; resultado sempre igual). Serve para conferir mudancas no codigo.

  --ao-vivo: faz as mesmas verificacoes nos sites reais. Serve para descobrir
  quando um site mudou de formato. Se falhar ao vivo e passar com as amostras,
  o site mudou: rode atualizar_amostras.py, ajuste o provedor e teste de novo.

  Codigo de saida = quantidade de falhas (0 = tudo certo).
  Compilar e rodar: testar.ps1 (ou testar.ps1 -AoVivo). }

{$APPTYPE CONSOLE}

uses
  Windows, SysUtils, Classes, uLetraWebProvedores;

var
  Log: TStringList;
  MapaUrls, MapaArquivos: TStringList;
  PastaAmostras: string;
  AoVivo: Boolean;
  Falhas, Acertos: Integer;

procedure Escrever(const S: string);
begin
  Log.Add(S);
  Writeln(S);
end;

procedure Verificar(ACondicao: Boolean; const ANome: string; const ADetalhe: string = '');
begin
  if ACondicao then
  begin
    Inc(Acertos);
    Escrever('  OK     ' + ANome);
  end
  else
  begin
    Inc(Falhas);
    if ADetalhe <> '' then
      Escrever('  FALHA  ' + ANome + ' -> ' + ADetalhe)
    else
      Escrever('  FALHA  ' + ANome);
  end;
end;

{ ---------------------------------------------------------------------------
  Amostras: o download do app passa a ler os arquivos de amostras\mapa.txt
  --------------------------------------------------------------------------- }

function LerArquivoBinario(const ANome: string): string;
var
  FS: TFileStream;
begin
  FS := TFileStream.Create(ANome, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, FS.Size);
    if FS.Size > 0 then
      FS.ReadBuffer(Result[1], FS.Size);
  finally
    FS.Free;
  end;
end;

function BaixarDaAmostra(const AUrl: string; out AStatus: Integer): string;
var
  I: Integer;
begin
  Result := '';
  AStatus := 404;
  I := MapaUrls.IndexOf(AUrl);
  if I < 0 then
  begin
    Escrever('         (sem amostra para ' + AUrl + ' -> tratado como 404)');
    Exit;
  end;
  Result := LerArquivoBinario(PastaAmostras + MapaArquivos[I]);
  AStatus := 200;
end;

procedure CarregarMapa;
var
  SL: TStringList;
  I, P: Integer;
  L: string;
begin
  SL := TStringList.Create;
  try
    SL.LoadFromFile(PastaAmostras + 'mapa.txt');
    for I := 0 to SL.Count - 1 do
    begin
      L := Trim(SL[I]);
      if (L = '') or (L[1] = '#') then Continue;
      P := Pos('|', L);
      if P > 0 then
      begin
        { mapa.txt e "arquivo|url" (a URL pode ter "=", por isso duas listas) }
        MapaArquivos.Add(Copy(L, 1, P - 1));
        MapaUrls.Add(Copy(L, P + 1, MaxInt));
      end;
    end;
  finally
    SL.Free;
  end;
end;

{ ---------------------------------------------------------------------------
  Utilitarios
  --------------------------------------------------------------------------- }

function Utf8(const S: WideString): string;
begin
  Result := UTF8Encode(S);
end;

function ContarLinhas(const S: string): Integer;
var
  SL: TStringList;
  I: Integer;
begin
  Result := 0;
  SL := TStringList.Create;
  try
    SL.Text := S;
    for I := 0 to SL.Count - 1 do
      if Trim(SL[I]) <> '' then
        Inc(Result);
  finally
    SL.Free;
  end;
end;

function Contem(const ATexto, ATrecho: string): Boolean;
begin
  Result := Pos(AnsiUpperCase(ATrecho), AnsiUpperCase(ATexto)) > 0;
end;

{ Texto que passou por conversao dupla ou errada costuma ter '?' no lugar de
  acentos ou pares como "Ã©". }
function TextoSemDefeitos(const S: string): Boolean;
begin
  Result := (Pos('?', S) = 0) and (Pos(#195, S) = 0) and (Pos(#194, S) = 0);
end;

function Pesquisar(const AProvId, ATermo: string; ALista: TListaResultadosWeb): Boolean;
var
  Prov: TProvedorLetra;
begin
  Result := False;
  Prov := ProvedorLetraPorId(AProvId);
  if Prov = nil then Exit;
  Prov.Pesquisar(ATermo, ALista, nil);
  Result := True;
end;

function AcharItem(ALista: TListaResultadosWeb; const ATituloContem, AAutorContem: string): Integer;
var
  I: Integer;
begin
  for I := 0 to ALista.Count - 1 do
    if Contem(ALista.Items[I].Titulo, ATituloContem) and
       ((AAutorContem = '') or Contem(ALista.Items[I].Autor, AAutorContem)) then
    begin
      Result := I;
      Exit;
    end;
  Result := -1;
end;

function ItemSoComUrl(const AUrl: string): TResultadoLetraWeb;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Tipo := trWeb;
  Result.UrlCompleta := AUrl;
end;

{ ---------------------------------------------------------------------------
  R1: leitor de JSON (nao depende da internet)
  --------------------------------------------------------------------------- }

procedure TestarLeitorJson;
var
  J: TJsonValor;
  S: string;
  I: Integer;
begin
  Escrever('');
  Escrever('[R1] Leitor de JSON');

  J := LerJson('{"a":"x","n":12,"f":-1.5e3,"v":true,"z":false,"nada":null,' +
    '"lista":[1,"dois",{"tres":3}],"obj":{"interno":{"fundo":"ok"}}}');
  try
    Verificar(J.EhObjeto, 'objeto simples');
    Verificar(J.Texto('a') = 'x', 'campo texto');
    Verificar(J.Texto('n') = '12', 'campo numero');
    Verificar(J.Texto('f') = '-1.5e3', 'numero com expoente');
    Verificar(J.Logico('v') and not J.Logico('z'), 'true/false');
    Verificar((J.Campo('nada') <> nil) and (J.Campo('nada').Tipo = jtNulo) and (J.Texto('nada') = ''), 'null vira texto vazio');
    Verificar(J.Campo('lista').Count = 3, 'lista com 3 itens');
    Verificar(J.Caminho('lista.2.tres').Texto = '3', 'caminho com indice');
    Verificar(J.Caminho('obj.interno.fundo').Texto = 'ok', 'caminho aninhado');
    Verificar(J.Caminho('nao.existe.aqui').Item(5).Texto('x') = '', 'campo ausente nao da erro');
  finally
    J.Free;
  end;

  { Formatacao livre, ordem diferente, virgula sobrando, BOM }
  J := LerJson(#$EF#$BB#$BF + '  {'#13#10'  "b" :  [ 1 , 2 , ] ,'#10#9'"a"'#10':'#10'"y" ,  }  ');
  try
    Verificar((J.Texto('a') = 'y') and (J.Campo('b').Count = 2), 'espacos, quebras, BOM e virgula sobrando');
  finally
    J.Free;
  end;

  { JSONP do indice do letras.mus.br }
  J := LerJson('suggest_callback({"response":{"docs":[{"t":"2"}]}})');
  try
    Verificar(J.Caminho('response.docs.0').Texto('t') = '2', 'JSONP com nome');
  finally
    J.Free;
  end;
  J := LerJson('({"x":"1"});');
  try
    Verificar(J.Texto('x') = '1', 'JSONP so com parenteses');
  finally
    J.Free;
  end;

  { Escapes e Unicode }
  { Escapes \uXXXX (montados com '\' + 'u' para o editor nao converte-los)
    e caracteres em UTF-8 de verdade (WideChar). }
  J := LerJson(Utf8('{"e":"linha1\nlinha2\r\n\"aspas\" barra\\ \/ ' +
    '\' + 'u00e9 f' + WideChar($00E9) + ' \' + 'u2018x\' + 'u2019 \' + 'u201cy\' + 'u201d ' +
    '\' + 'u2014 \' + 'u2026 a' + WideChar($2005) + 'b emoji\' + 'ud83d\' + 'ude00fim"}'));
  try
    S := J.Texto('e');
    Verificar(Pos('linha1'#13#10'linha2', S) = 1, '\n vira quebra de linha do Windows');
    Verificar(Pos('"aspas" barra\ /', S) > 0, 'escapes \" \\ \/');
    Verificar(Pos(#233' f'#233, S) > 0, 'acento por \u e acento em UTF-8');
    Verificar(Pos('''x'' "y" - ...', S) > 0, 'aspas, travessao e reticencias tipograficas', S);
    Verificar(Pos('a b', S) > 0, 'espaco Unicode U+2005 vira espaco');
    Verificar(Pos('emojifim', S) > 0, 'emoji descartado sem "?"', S);
  finally
    J.Free;
  end;

  { R2: texto que ja e Windows-1252 nao pode ser convertido de novo.
    "Ã©" escrito em UTF-8 tem de continuar "Ã©", e nao virar "é". }
  J := LerJson(Utf8('{"t":"' + WideChar($00C3) + WideChar($00A9) + '"}'));
  try
    Verificar(J.Texto('t') = #195#169, 'R2: sem conversao dupla de UTF-8', J.Texto('t'));
  finally
    J.Free;
  end;
  Verificar(DecodificarUTF8Seguro(Utf8('Cora' + WideChar($00E7) + WideChar($00E3) + 'o')) = 'Cora'#231#227'o', 'R2: UTF-8 -> 1252');

  { Invalidos: devolvem nil, sem excecao }
  Verificar(LerJson('') = nil, 'vazio -> nil');
  Verificar(LerJson('{"a":') = nil, 'cortado -> nil');
  Verificar(LerJson('<html>erro 403</html>') = nil, 'HTML no lugar de JSON -> nil');
  Verificar(LerJson('{"a" 1}') = nil, 'sem dois-pontos -> nil');
  S := '';
  for I := 1 to 200 do
    S := S + '[';
  Verificar(LerJson(S) = nil, 'aninhamento exagerado -> nil (sem estouro de pilha)');
end;

{ ---------------------------------------------------------------------------
  R3: provedores com as respostas reais (amostras ou ao vivo)
  --------------------------------------------------------------------------- }

procedure TestarProvedores;
var
  Lista: TListaResultadosWeb;
  I, ComLetra: Integer;
  Letra: string;
  Prov: TProvedorLetra;
begin
  { letras.mus.br (indice Solr: JSONP, tres nucleos) }
  Escrever('');
  Escrever('[letras.mus.br] pesquisa "castelo forte"');
  Lista := TListaResultadosWeb.Create;
  try
    Pesquisar('letrasmus', 'castelo forte', Lista);
    Verificar(Lista.Count >= 5, 'traz 5 ou mais hinos', IntToStr(Lista.Count));
    Verificar(AcharItem(Lista, 'Castelo Forte', 'Harpa') >= 0, 'acha Castelo Forte da Harpa Crista');
    Verificar(AcharItem(Lista, 'Castelo Forte', 'Cantor Crist') >= 0, 'acha Castelo Forte do Cantor Cristao');
    ComLetra := 0;
    for I := 0 to Lista.Count - 1 do
      if Lista.Items[I].LetraBruta <> '' then
        Inc(ComLetra);
    Verificar(ComLetra > 0, 'algum item traz a letra do nucleo s1');
    I := AcharItem(Lista, 'Castelo Forte', 'Cantor Crist');
    if I >= 0 then
      Verificar(TextoSemDefeitos(Lista.Items[I].Autor), 'acentos do artista corretos',
        Lista.Items[I].Autor);
  finally
    Lista.Free;
  end;

  { letras.com.br }
  Escrever('');
  Escrever('[letras.com.br] pesquisa e pagina');
  Lista := TListaResultadosWeb.Create;
  try
    Pesquisar('letrascombr', 'castelo forte', Lista);
    Verificar(Lista.Count >= 1, 'traz resultados', IntToStr(Lista.Count));
    I := AcharItem(Lista, 'Castelo Forte', 'Harpa');
    Verificar(I >= 0, 'acha Castelo Forte - 581 (Harpa)');
    if I >= 0 then
    begin
      Verificar(Pos(#10, Lista.Items[I].LetraBruta) > 0, 'letra da API vem com quebras de linha');
      Verificar(Contem(Lista.Items[I].LetraBruta, 'Castelo forte '#233' nosso Deus'), 'letra da API com acentos');
      Verificar(Lista.Items[I].ArtistaSlug = 'harpa-crista', 'slug do artista', Lista.Items[I].ArtistaSlug);
    end;
  finally
    Lista.Free;
  end;
  Prov := ProvedorLetraPorId('letrascombr');
  Letra := Prov.LetraPorSlug('harpa-crista', 'castelo-forte-581');
  Verificar(ContarLinhas(Letra) >= 8, 'pagina: letra com 8+ linhas', IntToStr(ContarLinhas(Letra)));
  Verificar(Contem(Letra, 'castelo forte') and TextoSemDefeitos(Letra), 'pagina: texto e acentos corretos');

  { Louvores da Harpa }
  Escrever('');
  Escrever('[Louvores da Harpa] pesquisa e pagina');
  Lista := TListaResultadosWeb.Create;
  try
    Pesquisar('harpa', 'castelo forte', Lista);
    I := AcharItem(Lista, 'Castelo Forte', '');
    Verificar(I >= 0, 'acha Castelo Forte');
    if I >= 0 then
    begin
      Verificar(Lista.Items[I].Titulo = 'Castelo Forte - 581', 'entidade &#8211; vira "-"', Lista.Items[I].Titulo);
      Letra := ProvedorLetraPorId('harpa').LetraDoProprioItem(Lista.Items[I]);
      Verificar(ContarLinhas(Letra) >= 8, 'pagina: letra com 8+ linhas (ignora o CSS)', IntToStr(ContarLinhas(Letra)));
      Verificar(Contem(Letra, 'castelo forte') and TextoSemDefeitos(Letra), 'pagina: texto e acentos corretos');
    end;
    for I := 0 to Lista.Count - 1 do
      Verificar(Pos('/hino-', Lista.Items[I].UrlCompleta) > 0, 'so paginas de hino: ' + Lista.Items[I].Titulo);
  finally
    Lista.Free;
  end;

  { Vagalume }
  Escrever('');
  Escrever('[Vagalume] pagina pelo endereco artista/musica');
  Letra := ProvedorLetraPorId('vagalume').LetraPorSlug('harpa-crista', 'castelo-forte');
  Verificar(ContarLinhas(Letra) >= 8, 'letra com 8+ linhas', IntToStr(ContarLinhas(Letra)));
  Verificar(Contem(Letra, 'castelo forte') and TextoSemDefeitos(Letra), 'texto e acentos corretos');

  { Genius }
  Escrever('');
  Escrever('[Genius] pesquisa e pagina');
  Lista := TListaResultadosWeb.Create;
  try
    Pesquisar('genius', 'castelo forte', Lista);
    Verificar(Lista.Count >= 1, 'traz resultados', IntToStr(Lista.Count));
    for I := 0 to Lista.Count - 1 do
      if Pos('https://genius.com/', Lista.Items[I].UrlCompleta) <> 1 then
        Verificar(False, 'URL do Genius: ' + Lista.Items[I].UrlCompleta);
  finally
    Lista.Free;
  end;
  Letra := ProvedorLetraPorId('genius').LetraDoProprioItem(
    ItemSoComUrl('https://genius.com/Novo-canto-castelo-forte-lyrics'));
  Verificar(ContarLinhas(Letra) >= 8, 'pagina: letra com 8+ linhas', IntToStr(ContarLinhas(Letra)));
  Verificar(Contem(Letra, 'castelo forte') and TextoSemDefeitos(Letra), 'pagina: sem "?" nem acentos quebrados');
  Verificar(Pos('[', Letra) = 0, 'pagina: rotulos [Verso]/[Refrao] removidos');

  { LRCLIB }
  Escrever('');
  Escrever('[LRCLIB] pesquisa');
  Lista := TListaResultadosWeb.Create;
  try
    Pesquisar('lrclib', 'castelo forte', Lista);
    Verificar(Lista.Count >= 1, 'traz resultados com letra', IntToStr(Lista.Count));
    ComLetra := 0;
    for I := 0 to Lista.Count - 1 do
      if Pos(#10, Lista.Items[I].LetraBruta) > 0 then
        Inc(ComLetra);
    Verificar(ComLetra = Lista.Count, 'todos os itens com letra (null e instrumental ficam de fora)');
  finally
    Lista.Free;
  end;
end;

begin
  Log := TStringList.Create;
  MapaUrls := TStringList.Create;
  MapaUrls.CaseSensitive := True;
  MapaArquivos := TStringList.Create;
  try
    try
      { aceita --ao-vivo, -ao-vivo e /ao-vivo }
      AoVivo := FindCmdLineSwitch('ao-vivo', ['-', '/'], True) or
        FindCmdLineSwitch('-ao-vivo', ['-'], True);
      PastaAmostras := ExtractFilePath(ParamStr(0)) + 'amostras\';
      if AoVivo then
        Escrever('Modo: AO VIVO (sites reais)')
      else
      begin
        Escrever('Modo: AMOSTRAS (' + PastaAmostras + ')');
        CarregarMapa;
        DefinirBaixadorParaTestes(BaixarDaAmostra);
      end;

      TestarLeitorJson;
      TestarProvedores;
    except
      on E: Exception do
      begin
        Inc(Falhas);
        Escrever('ERRO INESPERADO: ' + E.ClassName + ': ' + E.Message);
      end;
    end;
    Escrever('');
    Escrever(Format('Resultado: %d ok, %d falha(s)', [Acertos, Falhas]));
    Log.SaveToFile(ExtractFilePath(ParamStr(0)) + 'resultado.txt');
  finally
    MapaArquivos.Free;
    MapaUrls.Free;
    Log.Free;
  end;
  ExitCode := Falhas;
end.
