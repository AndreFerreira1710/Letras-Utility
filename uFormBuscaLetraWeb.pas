unit uFormBuscaLetraWeb;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ShellAPI, WinInet, uWebButton, uWebLabel, uWebPanel,
  uWebInput, uWebToggle, uWebListBox;

type
  TResultadoLetraWeb = record
    Titulo: string;
    Autor: string;
    ArtistaSlug: string;
    MusicaSlug: string;
    UrlCompleta: string;
    FonteBadge: string;
    LetraBruta: string;
    LetraFormatada: string;
  end;

  TEstrofePreviewWeb = record
    Titulo: string;
    Texto: string;
    EhCoro: Boolean;
  end;

  TFormBuscaLetraWeb = class(TForm)
    pnlHeader: TWebPanel;
    lblTituloForm: TWebLabel;
    lblSubTitulo: TWebLabel;
    pnlBarraBusca: TWebPanel;
    pnlBadgeWeb: TWebPanel;
    edtBuscaWeb: TWebEdit;
    btnPesquisarWeb: TWebButton;
    chkLetrasMusBr: TWebToggle;
    chkBuscaComplementar: TWebToggle;
    chkBuscaConteudo: TWebToggle;
    pnlCorpo: TWebPanel;
    pnlEsquerda: TWebPanel;
    pnlHeaderResultados: TWebPanel;
    lblTotalResultados: TLabel;
    lstResultados: TWebListBox;
    pnlDireita: TWebPanel;
    pnlHeaderPreview: TWebPanel;
    lblTituloSelecionado: TLabel;
    lblMetaSelecionado: TLabel;
    btnAlternarEdicao: TWebButton;
    pnlOpcoesPreview: TWebPanel;
    chkDetectarCoro: TWebToggle;
    chkDuasLinhasSlide: TWebToggle;
    lstPreviewEstrofes: TWebListBox;
    mmoEdicaoManual: TWebMemo;
    pnlRodape: TWebPanel;
    lblDicaRodape: TWebLabel;
    btnAbrirNavegador: TWebButton;
    btnUsarLetra: TWebButton;
    btnFechar: TWebButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtBuscaWebKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnPesquisarWebClick(Sender: TObject);
    procedure chkLetrasMusBrClick(Sender: TObject);
    procedure lstResultadosDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure lstResultadosClick(Sender: TObject);
    procedure lstResultadosDblClick(Sender: TObject);
    procedure lstResultadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure lstPreviewEstrofesMeasureItem(Control: TWinControl; Index: Integer;
      var Height: Integer);
    procedure lstPreviewEstrofesDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure OpcoesFormatacaoClick(Sender: TObject);
    procedure btnAlternarEdicaoClick(Sender: TObject);
    procedure btnAbrirNavegadorClick(Sender: TObject);
    procedure btnUsarLetraClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    FResultados: array of TResultadoLetraWeb;
    FEstrofesPreview: array of TEstrofePreviewWeb;
    FTermoInicial: string;
    FTituloEscolhido: string;
    FAutorEscolhido: string;
    FLetraEscolhida: string;
    FFormatarDuasLinhas: Boolean;
    procedure ExecutarPesquisaWeb;
    procedure CarregarLetraDoItem(AIndex: Integer);
    procedure MontarEstrofesPreview(const ALetraBase: string);
    function GerarTextoFinalParaGerador: string;
    function BaixarUrlUTF8(const AUrl: string): string;
    function BuscarLetraNoLetrasSolr(const ATitulo, AAutor, AArtistaSlug, AMusicaSlug: string): string;
    function BuscarLetraNoVagalume(const AArtistaSlug, AMusicaSlug: string): string;
    function BuscarLetraNoLrcLib(const ATitulo, AAutor: string): string;
    function ReconstruirEstrofesLetrasMusBr(const ALetraSolr: string): string;
    procedure AdicionarResultadoUnico(const ATitulo, AAutor, AArtSlug, AMusSlug,
      AUrl, AFonte, ALetra: string);
  public
    property TermoInicial: string read FTermoInicial write FTermoInicial;
    property TituloEscolhido: string read FTituloEscolhido;
    property AutorEscolhido: string read FAutorEscolhido;
    property LetraEscolhida: string read FLetraEscolhida;
    property FormatarDuasLinhas: Boolean read FFormatarDuasLinhas;
  end;

var
  FormBuscaLetraWeb: TFormBuscaLetraWeb;

implementation

uses uWebDialog, uFormAguarde;

{$R *.dfm}

{ ============================================================================
  Utilitarios de Codificacao UTF-8 / JSON / HTML para Windows-1252 (Delphi 7)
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

function ConverterCodePointParaAnsi(ACodePoint: Integer): string;
var
  WChar: WideString;
begin
  case ACodePoint of
    0..31:
      if ACodePoint in [9, 10, 13] then
        Result := Chr(ACodePoint)
      else
        Result := '';
    32..170, 172..186, 188..255:
      Result := Chr(ACodePoint);
    $2018, $2019, $201A, $2032:
      Result := '''';
    $201C, $201D, $201E, $00AB, $00BB:
      Result := '"';
    $2013, $2014, $2212:
      Result := '-';
    $2026:
      Result := '...';
    $2022:
      Result := #149;
  else
    SetLength(WChar, 1);
    WChar[1] := WideChar(ACodePoint);
    Result := WideCharToString(PWideChar(WChar));
  end;
end;

{ Conversor UTF-8 byte a byte tolerante a falhas: nunca aborta se houver bytes
  Windows-1252 misturados no HTML (problema que fazia Utf8ToAnsi do Delphi 7 retornar vazio) }
function DecodificarUTF8Seguro(const S: string): string;
var
  I, Len, CodePoint: Integer;
  B1, B2, B3, B4: Byte;
begin
  Result := '';
  Len := Length(S);
  I := 1;
  while I <= Len do
  begin
    B1 := Byte(S[I]);
    if B1 < $80 then
    begin
      Result := Result + S[I];
      Inc(I);
    end
    else if (B1 in [$C2..$DF]) and (I + 1 <= Len) and (Byte(S[I + 1]) in [$80..$BF]) then
    begin
      B2 := Byte(S[I + 1]);
      CodePoint := ((B1 and $1F) shl 6) or (B2 and $3F);
      Result := Result + ConverterCodePointParaAnsi(CodePoint);
      Inc(I, 2);
    end
    else if (B1 in [$E0..$EF]) and (I + 2 <= Len) and
            (Byte(S[I + 1]) in [$80..$BF]) and (Byte(S[I + 2]) in [$80..$BF]) then
    begin
      B2 := Byte(S[I + 1]);
      B3 := Byte(S[I + 2]);
      CodePoint := ((B1 and $0F) shl 12) or ((B2 and $3F) shl 6) or (B3 and $3F);
      Result := Result + ConverterCodePointParaAnsi(CodePoint);
      Inc(I, 3);
    end
    else if (B1 in [$F0..$F4]) and (I + 3 <= Len) and
            (Byte(S[I + 1]) in [$80..$BF]) and (Byte(S[I + 2]) in [$80..$BF]) and
            (Byte(S[I + 3]) in [$80..$BF]) then
    begin
      B4 := Byte(S[I + 3]);
      if B4 > 0 then ;
      Inc(I, 4);
    end
    else
    begin
      { Byte ja em Windows-1252 / Latin-1 isolado: preserva intacto }
      Result := Result + S[I];
      Inc(I);
    end;
  end;
end;

function DecodificarJsonString(const S: string): string;
var
  I, CodeVal: Integer;
  Hex4: string;
begin
  Result := '';
  I := 1;
  while I <= Length(S) do
  begin
    if (S[I] = '\') and (I < Length(S)) then
    begin
      Inc(I);
      case S[I] of
        '"': Result := Result + '"';
        '\': Result := Result + '\';
        '/': Result := Result + '/';
        'n': Result := Result + #13#10;
        'r': ;
        't': Result := Result + ' ';
        'u':
          if I + 4 <= Length(S) then
          begin
            Hex4 := '$' + Copy(S, I + 1, 4);
            CodeVal := StrToIntDef(Hex4, 32);
            Result := Result + ConverterCodePointParaAnsi(CodeVal);
            Inc(I, 4);
          end;
      else
        Result := Result + S[I];
      end;
    end
    else
      Result := Result + S[I];
    Inc(I);
  end;
  Result := DecodificarUTF8Seguro(Result);
end;

function LimparTagsEEntidadesHTML(const S: string): string;
var
  T, NumEnt: string;
  I, P1, P2, CodeVal: Integer;
  InTag: Boolean;
begin
  T := DecodificarUTF8Seguro(S);
  T := StringReplace(T, '<br/>', #13#10, [rfReplaceAll, rfIgnoreCase]);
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
    P1 := Pos('&#', Copy(Result, P1 + 2, MaxInt));
    if P1 > 0 then
      Inc(P1, 1);
  end;

  Result := DecodificarUTF8Seguro(Result);
end;

function ExtrairCampoJson(const ABloco, AChave: string): string;
var
  Padrao: string;
  P, I: Integer;
  Escapado: Boolean;
begin
  Result := '';
  Padrao := '"' + AChave + '":"';
  P := Pos(Padrao, ABloco);
  if P = 0 then
  begin
    Padrao := '"' + AChave + '": "';
    P := Pos(Padrao, ABloco);
  end;
  if P = 0 then Exit;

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
    begin
      Result := Result + '\';
      Escapado := True;
    end
    else if ABloco[I] = '"' then
      Break
    else
      Result := Result + ABloco[I];
    Inc(I);
  end;
  Result := Trim(DecodificarJsonString(Result));
end;

function NormalizarParaComparacao(const S: string): string;
var
  I: Integer;
  C: Char;
begin
  Result := '';
  for I := 1 to Length(S) do
  begin
    C := UpCase(S[I]);
    if C in ['A'..'Z', '0'..'9', #192..#255] then
      Result := Result + C;
  end;
end;

function PalavraMeioDeLinhaSagrada(const APalavra: string): Boolean;
var
  P: string;
  I: Integer;
begin
  P := '';
  for I := 1 to Length(APalavra) do
    if not (APalavra[I] in ['"', '''', '(', ')', '!', '?', ',', ';', ':', '.']) then
      P := P + APalavra[I];

  P := AnsiUpperCase(P);
  Result :=
    (P = 'ELE') or (P = 'SEU') or (P = 'SUA') or (P = 'SEUS') or (P = 'SUAS') or
    (P = 'TU') or (P = 'TUA') or (P = 'TEU') or (P = 'TEUS') or (P = 'TUAS') or
    (P = 'TI') or (P = 'DEUS') or (P = 'JESUS') or (P = 'SENHOR') or (P = 'CRISTO') or
    (P = 'PAI') or (P = 'SALVADOR') or (P = 'ESP'#205'RITO') or (P = 'ESPIRITO') or
    (P = 'LUZ') or (P = 'GL'#211'RIA') or (P = 'GLORIA') or (P = 'SANTA') or
    (P = 'SANTO') or (P = 'FACE') or (P = 'FILHO') or (P = 'ISRAEL') or
    (P = 'SI'#195'O') or (P = 'REI') or (P = 'CORDEIRO') or (P = 'CRIADOR');
end;

function EhLetraMaiusculaPT(C: Char): Boolean;
begin
  Result := (C in ['A'..'Z']) or (C in [#192..#221]);
end;

{ ============================================================================
  Implementacao de TFormBuscaLetraWeb
  ============================================================================ }

procedure TFormBuscaLetraWeb.FormCreate(Sender: TObject);
begin
  DoubleBuffered := True;
  pnlEsquerda.DoubleBuffered := True;
  pnlDireita.DoubleBuffered := True;
  lstResultados.DoubleBuffered := True;
  lstPreviewEstrofes.DoubleBuffered := True;
  SetLength(FResultados, 0);
  SetLength(FEstrofesPreview, 0);
  FTituloEscolhido := '';
  FAutorEscolhido := '';
  FLetraEscolhida := '';
  FFormatarDuasLinhas := True;
end;

procedure TFormBuscaLetraWeb.FormDestroy(Sender: TObject);
begin
  SetLength(FResultados, 0);
  SetLength(FEstrofesPreview, 0);
end;

procedure TFormBuscaLetraWeb.FormShow(Sender: TObject);
var
  TermoLimpo: string;
  P: Integer;
begin
  chkLetrasMusBrClick(nil);
  if Trim(FTermoInicial) <> '' then
  begin
    TermoLimpo := Trim(FTermoInicial);
    { Remove prefixo numerico como "015 - " para melhorar a busca na internet }
    P := Pos('-', TermoLimpo);
    if (P > 1) and (P <= 6) and (StrToIntDef(Trim(Copy(TermoLimpo, 1, P - 1)), -1) >= 0) then
      TermoLimpo := Trim(Copy(TermoLimpo, P + 1, MaxInt));
    edtBuscaWeb.Text := TermoLimpo;
    edtBuscaWeb.SelectAll;
    if Trim(edtBuscaWeb.Text) <> '' then
      ExecutarPesquisaWeb;
  end;
  edtBuscaWeb.SetFocus;
end;

procedure TFormBuscaLetraWeb.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

procedure TFormBuscaLetraWeb.edtBuscaWebKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExecutarPesquisaWeb;
  end
  else if (Key = VK_DOWN) and (lstResultados.Items.Count > 0) then
  begin
    Key := 0;
    lstResultados.SetFocus;
  end;
end;

procedure TFormBuscaLetraWeb.btnPesquisarWebClick(Sender: TObject);
begin
  ExecutarPesquisaWeb;
end;

procedure TFormBuscaLetraWeb.chkLetrasMusBrClick(Sender: TObject);
begin
  if chkLetrasMusBr.Checked then
  begin
    pnlBadgeWeb.Caption := 'WEB: letras.mus.br (Ativo)';
    pnlBadgeWeb.Color := $00F5FDEC;
    pnlBadgeWeb.Font.Color := $00465F06;
  end
  else
  begin
    pnlBadgeWeb.Caption := 'WEB: Fontes Gerais';
    pnlBadgeWeb.Color := $00F1F5F9;
    pnlBadgeWeb.Font.Color := $00475569;
  end;
  pnlBadgeWeb.Invalidate;
end;

function TFormBuscaLetraWeb.BaixarUrlUTF8(const AUrl: string): string;
var
  hInet, hUrl: HINTERNET;
  Buffer: array[0..32767] of Char;
  BytesRead: DWORD;
  RawUTF8: string;
  Headers: string;
  Flags: DWORD;
begin
  Result := '';
  RawUTF8 := '';
  hInet := InternetOpen('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then Exit;
  try
    Headers := 'Accept: application/json, text/html, */*'#13#10 +
               'Accept-Language: pt-BR,pt;q=0.9,en-US;q=0.8'#13#10;
    Flags := INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE;
    if Pos('https://', LowerCase(AUrl)) = 1 then
      Flags := Flags or INTERNET_FLAG_SECURE or INTERNET_FLAG_IGNORE_CERT_CN_INVALID or INTERNET_FLAG_IGNORE_CERT_DATE_INVALID;

    hUrl := InternetOpenUrl(hInet, PChar(AUrl), PChar(Headers), Length(Headers), Flags, 0);
    if hUrl <> nil then
    try
      repeat
        BytesRead := 0;
        if not InternetReadFile(hUrl, @Buffer, SizeOf(Buffer), BytesRead) then
          Break;
        if BytesRead > 0 then
          RawUTF8 := RawUTF8 + Copy(Buffer, 1, BytesRead);
      until BytesRead = 0;
    finally
      InternetCloseHandle(hUrl);
    end;
  finally
    InternetCloseHandle(hInet);
  end;

  if RawUTF8 <> '' then
    Result := DecodificarUTF8Seguro(RawUTF8);
end;

function TFormBuscaLetraWeb.ReconstruirEstrofesLetrasMusBr(const ALetraSolr: string): string;
var
  S, Parte, EstrofeAcum, PrimPalavra, PalavraLimpa, PalavraAnt, LinhaAtualStr: string;
  Partes, EstrofesBrutas, Tokens, LinhasEstrofe, TodasEstrofes: TStringList;
  P, I, J: Integer;
  EhMaiusc, AntVirgula, AntPontuacaoForte: Boolean;
begin
  Result := '';
  S := Trim(DecodificarUTF8Seguro(ALetraSolr));
  if S = '' then Exit;

  { Se ja vier com quebras de linha reais (ex: Vagalume ou LRCLIB), apenas retorna }
  if Pos(#10, S) > 0 then
  begin
    S := StringReplace(S, #13#10, #10, [rfReplaceAll]);
    S := StringReplace(S, #13, #10, [rfReplaceAll]);
    Result := StringReplace(S, #10, #13#10, [rfReplaceAll]);
    Exit;
  end;

  Partes := TStringList.Create;
  EstrofesBrutas := TStringList.Create;
  Tokens := TStringList.Create;
  LinhasEstrofe := TStringList.Create;
  TodasEstrofes := TStringList.Create;
  try
    { 1. Divide nos espacos duplos '  ' que no Solr do letras.mus.br representam virgula ou quebra de estrofe <p> }
    while S <> '' do
    begin
      P := Pos('  ', S);
      if P > 0 then
      begin
        Parte := Trim(Copy(S, 1, P - 1));
        if Parte <> '' then Partes.Add(Parte);
        Delete(S, 1, P + 1);
        S := TrimLeft(S);
      end
      else
      begin
        Parte := Trim(S);
        if Parte <> '' then Partes.Add(Parte);
        Break;
      end;
    end;

    EstrofeAcum := '';
    for I := 0 to Partes.Count - 1 do
    begin
      Parte := Partes[I];
      if EstrofeAcum = '' then
      begin
        EstrofeAcum := Parte;
        Continue;
      end;

      P := Pos(' ', Parte);
      if P > 0 then
        PrimPalavra := Copy(Parte, 1, P - 1)
      else
        PrimPalavra := Parte;

      while (PrimPalavra <> '') and (PrimPalavra[1] in ['"', '''', '(', '[']) do
        Delete(PrimPalavra, 1, 1);

      EhMaiusc := (PrimPalavra <> '') and EhLetraMaiusculaPT(PrimPalavra[1]);
      AntPontuacaoForte := (EstrofeAcum <> '') and
        (EstrofeAcum[Length(EstrofeAcum)] in ['!', '.', '?']);

      if EhMaiusc and (Length(EstrofeAcum) >= 55) and
         ((not PalavraMeioDeLinhaSagrada(PrimPalavra)) or AntPontuacaoForte) then
      begin
        EstrofesBrutas.Add(EstrofeAcum);
        EstrofeAcum := Parte;
      end
      else
        EstrofeAcum := EstrofeAcum + ', ' + Parte;
    end;
    if EstrofeAcum <> '' then
      EstrofesBrutas.Add(EstrofeAcum);

    { 2. Dentro de cada estrofe, reconstrói as quebras de linha <br> nas palavras iniciadas com maiuscula }
    for I := 0 to EstrofesBrutas.Count - 1 do
    begin
      Tokens.Clear;
      S := EstrofesBrutas[I];
      while S <> '' do
      begin
        P := Pos(' ', S);
        if P > 0 then
        begin
          Tokens.Add(Copy(S, 1, P - 1));
          Delete(S, 1, P);
          S := TrimLeft(S);
        end
        else
        begin
          Tokens.Add(S);
          Break;
        end;
      end;

      LinhasEstrofe.Clear;
      LinhaAtualStr := '';
      for J := 0 to Tokens.Count - 1 do
      begin
        if J = 0 then
        begin
          LinhaAtualStr := Tokens[0];
          Continue;
        end;

        PalavraLimpa := Tokens[J];
        while (PalavraLimpa <> '') and (PalavraLimpa[1] in ['"', '''', '(', '[']) do
          Delete(PalavraLimpa, 1, 1);

        PalavraAnt := Tokens[J - 1];
        EhMaiusc := (PalavraLimpa <> '') and EhLetraMaiusculaPT(PalavraLimpa[1]);
        AntVirgula := (PalavraAnt <> '') and (PalavraAnt[Length(PalavraAnt)] = ',');
        AntPontuacaoForte := (PalavraAnt <> '') and (PalavraAnt[Length(PalavraAnt)] in ['!', '.', '?']);

        if EhMaiusc and (not AntVirgula) and (Length(LinhaAtualStr) >= 10) then
        begin
          if (not PalavraMeioDeLinhaSagrada(PalavraLimpa)) or
             (AntPontuacaoForte and (Length(LinhaAtualStr) >= 16)) then
          begin
            LinhasEstrofe.Add(LinhaAtualStr);
            LinhaAtualStr := Tokens[J];
            Continue;
          end;
        end;

        LinhaAtualStr := LinhaAtualStr + ' ' + Tokens[J];
      end;
      if LinhaAtualStr <> '' then
        LinhasEstrofe.Add(LinhaAtualStr);

      if TodasEstrofes.Count > 0 then
        TodasEstrofes.Add('');
      for J := 0 to LinhasEstrofe.Count - 1 do
        TodasEstrofes.Add(LinhasEstrofe[J]);
    end;

    Result := Trim(TodasEstrofes.Text);
  finally
    TodasEstrofes.Free;
    LinhasEstrofe.Free;
    Tokens.Free;
    EstrofesBrutas.Free;
    Partes.Free;
  end;
end;

procedure TFormBuscaLetraWeb.AdicionarResultadoUnico(const ATitulo, AAutor,
  AArtSlug, AMusSlug, AUrl, AFonte, ALetra: string);
var
  I, N: Integer;
  ChaveNova, ChaveExistente: string;
begin
  if Trim(ATitulo) = '' then Exit;
  ChaveNova := AnsiUpperCase(Trim(ATitulo) + '|' + Trim(AAutor));
  for I := 0 to High(FResultados) do
  begin
    ChaveExistente := AnsiUpperCase(Trim(FResultados[I].Titulo) + '|' + Trim(FResultados[I].Autor));
    if (ChaveExistente = ChaveNova) or
       ((AUrl <> '') and (SameText(FResultados[I].UrlCompleta, AUrl))) then
    begin
      if (FResultados[I].LetraBruta = '') and (ALetra <> '') then
        FResultados[I].LetraBruta := ALetra;
      Exit;
    end;
  end;

  N := Length(FResultados);
  SetLength(FResultados, N + 1);
  FResultados[N].Titulo := Trim(ATitulo);
  FResultados[N].Autor := Trim(AAutor);
  FResultados[N].ArtistaSlug := Trim(AArtSlug);
  FResultados[N].MusicaSlug := Trim(AMusSlug);
  FResultados[N].UrlCompleta := Trim(AUrl);
  FResultados[N].FonteBadge := Trim(AFonte);
  FResultados[N].LetraBruta := ALetra;
  FResultados[N].LetraFormatada := '';
end;

procedure TFormBuscaLetraWeb.ExecutarPesquisaWeb;
var
  Termo, TermoLimpoSolr, JsonResp, Resto, Bloco: string;
  Tit, Aut, Dns, Slug, Letra, UrlItem: string;
  P1, P2: Integer;
begin
  Termo := Trim(edtBuscaWeb.Text);
  if Termo = '' then
  begin
    WebAlerta('Digite o t'#237'tulo do hino, o nome do cantor/hin'#225'rio ou um trecho da letra para pesquisar.',
      'Pesquisa na Internet', wdkInfo);
    edtBuscaWeb.SetFocus;
    Exit;
  end;

  if not chkLetrasMusBr.Checked and not chkBuscaComplementar.Checked then
    chkLetrasMusBr.Checked := True;

  Screen.Cursor := crHourGlass;
  ExibirAguarde(True, 'Pesquisando hinos na internet (' + Termo + ')...');
  try
    SetLength(FResultados, 0);
    SetLength(FEstrofesPreview, 0);
    lstResultados.Items.Clear;
    lstPreviewEstrofes.Items.Clear;

    TermoLimpoSolr := StringReplace(Termo, '-', ' ', [rfReplaceAll]);
    TermoLimpoSolr := StringReplace(TermoLimpoSolr, '/', ' ', [rfReplaceAll]);

    if chkLetrasMusBr.Checked then
    begin
      { 1. Motor Solr h2 do Letras.mus.br (busca tanto por Titulo quanto pelo Conteudo da Letra) }
      JsonResp := BaixarUrlUTF8('https://solr.sscdn.co/cc/h2/?q=' + UrlEncodeUTF8(TermoLimpoSolr));
      Resto := JsonResp;
      while True do
      begin
        P1 := Pos('{', Resto);
        if P1 = 0 then Break;
        P2 := Pos('}', Copy(Resto, P1, MaxInt));
        if P2 = 0 then Break;
        Bloco := Copy(Resto, P1, P2);
        Delete(Resto, 1, P1 + P2 - 1);

        if ExtrairCampoJson(Bloco, 't') = '2' then
        begin
          Tit := ExtrairCampoJson(Bloco, 'm');
          Aut := ExtrairCampoJson(Bloco, 'a');
          Dns := ExtrairCampoJson(Bloco, 'd');
          Slug := ExtrairCampoJson(Bloco, 'u');
          if (Tit <> '') and (Dns <> '') and (Slug <> '') then
          begin
            UrlItem := 'https://www.letras.mus.br/' + Dns + '/' + Slug + '/';
            AdicionarResultadoUnico(Tit, Aut, Dns, Slug, UrlItem, 'letras.mus.br', '');
          end;
        end;
      end;

      { 2. Motor Solr s1 do Letras.mus.br (ja traz a letra embutida no JSON) }
      JsonResp := BaixarUrlUTF8('https://solr.sscdn.co/cc/s1/?q=' + UrlEncodeUTF8(TermoLimpoSolr));
      Resto := JsonResp;
      while True do
      begin
        P1 := Pos('{"id":', Resto);
        if P1 = 0 then P1 := Pos('{'#10'        "id":', Resto);
        if P1 = 0 then Break;
        Delete(Resto, 1, P1 - 1);
        P2 := Pos('},', Resto);
        if P2 = 0 then P2 := Pos('}]', Resto);
        if P2 = 0 then Break;
        Bloco := Copy(Resto, 1, P2);
        Delete(Resto, 1, P2);

        if ExtrairCampoJson(Bloco, 't') = '2' then
        begin
          Tit := ExtrairCampoJson(Bloco, 'txt');
          Aut := ExtrairCampoJson(Bloco, 'art');
          Dns := ExtrairCampoJson(Bloco, 'dns');
          Slug := ExtrairCampoJson(Bloco, 'url');
          Letra := ExtrairCampoJson(Bloco, 'letra');
          if (Tit <> '') and (Dns <> '') and (Slug <> '') then
          begin
            UrlItem := 'https://www.letras.mus.br/' + Dns + '/' + Slug + '/';
            AdicionarResultadoUnico(Tit, Aut, Dns, Slug, UrlItem, 'letras.mus.br', Letra);
          end;
        end;
      end;

      { 3. Motor LetrasSug m1 do Letras.mus.br para ampliar cobertura de hinos }
      JsonResp := BaixarUrlUTF8('https://solr.sscdn.co/letras/m1/?q=' + UrlEncodeUTF8(TermoLimpoSolr));
      Resto := JsonResp;
      while True do
      begin
        P1 := Pos('{"art":', Resto);
        if P1 = 0 then Break;
        Delete(Resto, 1, P1 - 1);
        P2 := Pos('},', Resto);
        if P2 = 0 then P2 := Pos('}]', Resto);
        if P2 = 0 then Break;
        Bloco := Copy(Resto, 1, P2);
        Delete(Resto, 1, P2);

        if ExtrairCampoJson(Bloco, 't') = '2' then
        begin
          Tit := ExtrairCampoJson(Bloco, 'txt');
          Aut := ExtrairCampoJson(Bloco, 'art');
          Dns := ExtrairCampoJson(Bloco, 'dns');
          Slug := ExtrairCampoJson(Bloco, 'url');
          if (Tit <> '') and (Dns <> '') and (Slug <> '') then
          begin
            UrlItem := 'https://www.letras.mus.br/' + Dns + '/' + Slug + '/';
            AdicionarResultadoUnico(Tit, Aut, Dns, Slug, UrlItem, 'letras.mus.br', '');
          end;
        end;
      end;
    end;

    { 4. Busca complementar (LRCLIB API) }
    if chkBuscaComplementar.Checked then
    begin
      JsonResp := BaixarUrlUTF8('https://lrclib.net/api/search?q=' + UrlEncodeUTF8(Termo));
      Resto := JsonResp;
      while True do
      begin
        P1 := Pos('{"id":', Resto);
        if P1 = 0 then Break;
        Delete(Resto, 1, P1 - 1);
        P2 := Pos(',"syncedLyrics":', Resto);
        if P2 = 0 then Break;
        Bloco := Copy(Resto, 1, P2 + 20);
        Delete(Resto, 1, P2 + 15);

        Tit := ExtrairCampoJson(Bloco, 'trackName');
        Aut := ExtrairCampoJson(Bloco, 'artistName');
        Letra := ExtrairCampoJson(Bloco, 'plainLyrics');
        if (Tit <> '') and (Letra <> '') then
        begin
          AdicionarResultadoUnico(Tit, Aut, '', '',
            'https://www.letras.mus.br/?q=' + UrlEncodeUTF8(Tit + ' ' + Aut),
            'Cat'#225'logo Web', Letra);
        end;
      end;
    end;

    lblTotalResultados.Caption := Format('HINOS ENCONTRADOS NA INTERNET (%d resultados)', [Length(FResultados)]);

    lstResultados.Items.BeginUpdate;
    try
      for P1 := 0 to High(FResultados) do
        lstResultados.Items.Add(FResultados[P1].Titulo);
    finally
      lstResultados.Items.EndUpdate;
    end;

    if lstResultados.Items.Count > 0 then
    begin
      lstResultados.ItemIndex := 0;
      CarregarLetraDoItem(0);
    end
    else
    begin
      lblTituloSelecionado.Caption := 'NENHUM HINO ENCONTRADO';
      lblMetaSelecionado.Caption := 'Tente pesquisar por outro trecho da letra ou apenas pelo nome principal do hino.';
    end;
  finally
    ExibirAguarde(False);
    Screen.Cursor := crDefault;
  end;
end;

function TFormBuscaLetraWeb.BuscarLetraNoLetrasSolr(const ATitulo, AAutor,
  AArtistaSlug, AMusicaSlug: string): string;
var
  Consulta, JsonResp, Resto, Bloco, LetraCand, DnsCand: string;
  P1, P2: Integer;
begin
  Result := '';
  Consulta := StringReplace(ATitulo + ' ' + AAutor, '-', ' ', [rfReplaceAll]);
  Consulta := StringReplace(Consulta, '/', ' ', [rfReplaceAll]);
  Consulta := StringReplace(Consulta, '(', ' ', [rfReplaceAll]);
  Consulta := StringReplace(Consulta, ')', ' ', [rfReplaceAll]);

  JsonResp := BaixarUrlUTF8('https://solr.sscdn.co/cc/s1/?q=' + UrlEncodeUTF8(Consulta));
  Resto := JsonResp;
  while True do
  begin
    P1 := Pos('"t":', Resto);
    if P1 = 0 then Break;
    P2 := Pos('},', Copy(Resto, P1, MaxInt));
    if P2 = 0 then P2 := Pos('}]', Copy(Resto, P1, MaxInt));
    if P2 = 0 then Break;
    Bloco := Copy(Resto, P1, P2);
    Delete(Resto, 1, P1 + P2 - 1);

    LetraCand := ExtrairCampoJson(Bloco, 'letra');
    DnsCand := ExtrairCampoJson(Bloco, 'dns');
    if LetraCand <> '' then
    begin
      if (AArtistaSlug <> '') and SameText(DnsCand, AArtistaSlug) then
      begin
        Result := LetraCand;
        Exit;
      end;
      if Result = '' then
        Result := LetraCand;
    end;
  end;
end;

function TFormBuscaLetraWeb.BuscarLetraNoVagalume(const AArtistaSlug,
  AMusicaSlug: string): string;
var
  UrlVag, Html, SlugSemNum: string;
  P1, P2, HifenPos: Integer;
begin
  Result := '';
  if (AArtistaSlug = '') or (AMusicaSlug = '') then Exit;

  UrlVag := 'https://www.vagalume.com.br/' + AArtistaSlug + '/' + AMusicaSlug + '.html';
  Html := BaixarUrlUTF8(UrlVag);
  if (Html = '') or (Pos('lyrics', Html) = 0) then
  begin
    { Tenta sem sufixo numerico caso exista }
    HifenPos := LastDelimiter('-', AMusicaSlug);
    if (HifenPos > 1) and (StrToIntDef(Copy(AMusicaSlug, HifenPos + 1, MaxInt), -1) >= 0) then
    begin
      SlugSemNum := Copy(AMusicaSlug, 1, HifenPos - 1);
      UrlVag := 'https://www.vagalume.com.br/' + AArtistaSlug + '/' + SlugSemNum + '.html';
      Html := BaixarUrlUTF8(UrlVag);
    end;
  end;

  P1 := Pos('id=lyrics', Html);
  if P1 = 0 then P1 := Pos('id="lyrics"', Html);
  if P1 > 0 then
  begin
    Delete(Html, 1, P1);
    P1 := Pos('>', Html);
    P2 := Pos('</div>', Html);
    if (P1 > 0) and (P2 > P1) then
      Result := Trim(LimparTagsEEntidadesHTML(Copy(Html, P1 + 1, P2 - P1 - 1)));
  end;
end;

function TFormBuscaLetraWeb.BuscarLetraNoLrcLib(const ATitulo, AAutor: string): string;
var
  Consulta, JsonResp, Resto, Bloco, LetraCand: string;
  P1, P2: Integer;
begin
  Result := '';
  Consulta := StringReplace(ATitulo, '-', ' ', [rfReplaceAll]) + ' ' + AAutor;
  JsonResp := BaixarUrlUTF8('https://lrclib.net/api/search?q=' + UrlEncodeUTF8(Consulta));
  Resto := JsonResp;
  P1 := Pos('"plainLyrics":', Resto);
  if P1 > 0 then
  begin
    Bloco := Copy(Resto, P1 - 2, 16000);
    P2 := Pos(',"syncedLyrics":', Bloco);
    if P2 > 0 then
      Bloco := Copy(Bloco, 1, P2);
    LetraCand := ExtrairCampoJson(Bloco, 'plainLyrics');
    if LetraCand <> '' then
      Result := LetraCand;
  end;
end;

procedure TFormBuscaLetraWeb.CarregarLetraDoItem(AIndex: Integer);
var
  LetraObtida: string;
begin
  if (AIndex < 0) or (AIndex > High(FResultados)) then Exit;

  Screen.Cursor := crHourGlass;
  try
    LetraObtida := FResultados[AIndex].LetraBruta;

    { 1. Se ainda nao tiver letra em cache ou se vier sem quebras de linha, tenta fontes com quebra exata }
    if (LetraObtida = '') or (Pos(#10, LetraObtida) = 0) then
    begin
      if FResultados[AIndex].ArtistaSlug <> '' then
      begin
        { Tenta obter versao com <br> exato do Vagalume para o mesmo slug artist/song }
        LetraObtida := BuscarLetraNoVagalume(FResultados[AIndex].ArtistaSlug, FResultados[AIndex].MusicaSlug);
      end;

      if LetraObtida = '' then
      begin
        { Tenta no Solr s1 oficial do letras.mus.br }
        LetraObtida := BuscarLetraNoLetrasSolr(
          FResultados[AIndex].Titulo,
          FResultados[AIndex].Autor,
          FResultados[AIndex].ArtistaSlug,
          FResultados[AIndex].MusicaSlug);
      end;

      if LetraObtida = '' then
      begin
        { Fallback no LRCLIB }
        LetraObtida := BuscarLetraNoLrcLib(FResultados[AIndex].Titulo, FResultados[AIndex].Autor);
      end;

      if (LetraObtida = '') and (FResultados[AIndex].LetraBruta <> '') then
        LetraObtida := FResultados[AIndex].LetraBruta;

      FResultados[AIndex].LetraBruta := LetraObtida;
    end;

    FResultados[AIndex].LetraFormatada := ReconstruirEstrofesLetrasMusBr(LetraObtida);
    mmoEdicaoManual.Lines.Text := FResultados[AIndex].LetraFormatada;

    lblTituloSelecionado.Caption := 'PR'#201'-VISUALIZA'#199#195'O: ' + FResultados[AIndex].Titulo;
    MontarEstrofesPreview(FResultados[AIndex].LetraFormatada);
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TFormBuscaLetraWeb.MontarEstrofesPreview(const ALetraBase: string);
var
  Linhas, BlocosTexto, BlocosNorm, LinhasBloco: TStringList;
  I, J, K, ContagemRepeticao, RepInterna, NumEstrofe, QtdCoros: Integer;
  L, BlocoAtual, NormAtual, LinhaNorm1, LinhaNorm2: string;
  EhCoroDetectado, TemVersoRepetidoInterno: Boolean;
begin
  SetLength(FEstrofesPreview, 0);
  lstPreviewEstrofes.Items.Clear;

  if Trim(ALetraBase) = '' then
  begin
    lblMetaSelecionado.Caption := 'N'#227'o foi poss'#237'vel extrair o texto automaticamente deste item. Clique em "Abrir no Navegador" ou "Editar Texto".';
    Exit;
  end;

  Linhas := TStringList.Create;
  BlocosTexto := TStringList.Create;
  BlocosNorm := TStringList.Create;
  LinhasBloco := TStringList.Create;
  try
    Linhas.Text := DecodificarUTF8Seguro(ALetraBase);
    BlocoAtual := '';
    for I := 0 to Linhas.Count - 1 do
    begin
      L := Trim(Linhas[I]);
      if L <> '' then
      begin
        if BlocoAtual = '' then
          BlocoAtual := L
        else
          BlocoAtual := BlocoAtual + #13#10 + L;
      end
      else if BlocoAtual <> '' then
      begin
        BlocosTexto.Add(BlocoAtual);
        BlocosNorm.Add(NormalizarParaComparacao(BlocoAtual));
        BlocoAtual := '';
      end;
    end;
    if BlocoAtual <> '' then
    begin
      BlocosTexto.Add(BlocoAtual);
      BlocosNorm.Add(NormalizarParaComparacao(BlocoAtual));
    end;

    SetLength(FEstrofesPreview, BlocosTexto.Count);
    NumEstrofe := 0;
    QtdCoros := 0;

    for I := 0 to BlocosTexto.Count - 1 do
    begin
      NormAtual := BlocosNorm[I];
      ContagemRepeticao := 0;
      for J := 0 to BlocosNorm.Count - 1 do
        if (NormAtual <> '') and (BlocosNorm[J] = NormAtual) then
          Inc(ContagemRepeticao);

      { Verifica tambem se e a 2a estrofe (tipico coro da Harpa/Hinario quando escrito so 1 vez)
        com versos identicos repetidos dentro do proprio bloco (ex: "Jamais se contou ao mortal!") }
      TemVersoRepetidoInterno := False;
      if (I = 1) and (BlocosTexto.Count >= 3) then
      begin
        LinhasBloco.Text := BlocosTexto[I];
        if (LinhasBloco.Count >= 2) and (LinhasBloco.Count <= 6) then
        begin
          for J := 0 to LinhasBloco.Count - 1 do
          begin
            LinhaNorm1 := NormalizarParaComparacao(LinhasBloco[J]);
            if Length(LinhaNorm1) >= 10 then
            begin
              RepInterna := 0;
              for K := 0 to LinhasBloco.Count - 1 do
              begin
                LinhaNorm2 := NormalizarParaComparacao(LinhasBloco[K]);
                if LinhaNorm1 = LinhaNorm2 then
                  Inc(RepInterna);
              end;
              if RepInterna >= 2 then
              begin
                TemVersoRepetidoInterno := True;
                Break;
              end;
            end;
          end;
        end;
      end;

      EhCoroDetectado := chkDetectarCoro.Checked and (
        (ContagemRepeticao >= 2) or
        TemVersoRepetidoInterno or
        (Pos('[CORO', AnsiUpperCase(BlocosTexto[I])) > 0) or
        (Pos('[REFR', AnsiUpperCase(BlocosTexto[I])) > 0) or
        ((BlocosTexto[I] <> '') and (BlocosTexto[I][1] = '*'))
      );

      FEstrofesPreview[I].EhCoro := EhCoroDetectado;
      if EhCoroDetectado then
      begin
        Inc(QtdCoros);
        FEstrofesPreview[I].Titulo := '* CORO / REFR'#195'O DETECTADO (Amarelo no Slide) *';
        FEstrofesPreview[I].Texto := '*' + StringReplace(BlocosTexto[I], '*', '', [rfReplaceAll]) + '*';
      end
      else
      begin
        Inc(NumEstrofe);
        FEstrofesPreview[I].Titulo := Format('%d'#170' ESTROFE', [NumEstrofe]);
        FEstrofesPreview[I].Texto := BlocosTexto[I];
      end;
    end;

    if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
      lblMetaSelecionado.Caption := Format('Autor: %s  '#149'  Fonte: %s  '#149'  %d Estrofe(s) + %d Coro(s)',
        [FResultados[lstResultados.ItemIndex].Autor,
         FResultados[lstResultados.ItemIndex].UrlCompleta,
         NumEstrofe, QtdCoros]);

    lstPreviewEstrofes.Items.BeginUpdate;
    try
      for I := 0 to High(FEstrofesPreview) do
        lstPreviewEstrofes.Items.Add(FEstrofesPreview[I].Titulo);
    finally
      lstPreviewEstrofes.Items.EndUpdate;
    end;
  finally
    LinhasBloco.Free;
    BlocosNorm.Free;
    BlocosTexto.Free;
    Linhas.Free;
  end;
end;

procedure TFormBuscaLetraWeb.lstResultadosDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, BadgeR, BarR: TRect;
  Sel, IsHot: Boolean;
  BadgeW: Integer;
  CardBg, CardBorder, PillBg, PillFg: TColor;
begin
  if (Index < 0) or (Index > High(FResultados)) then Exit;
  C := lstResultados.Canvas;
  Sel := odSelected in State;
  IsHot := (not Sel) and (lstResultados.HotIndex = Index);

  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  CardR := Classes.Rect(Rect.Left + 10, Rect.Top + 4, Rect.Right - 10, Rect.Bottom - 4);
  if Sel then
  begin
    CardBg := $00FFF6EF;
    CardBorder := $00EB6325;
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 2);
  end
  else if IsHot then
  begin
    CardBg := RGB(248, 250, 252);
    CardBorder := RGB(147, 197, 253);
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);
  end
  else
  begin
    CardBg := clWhite;
    CardBorder := RGB(226, 232, 240);
    DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);
  end;

  if Sel then
  begin
    BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 6, CardR.Left + 6, CardR.Bottom - 6);
    DrawSmoothRoundRect(C, BarR, 2, $00EB6325, clNone, 0);
  end
  else if IsHot then
  begin
    BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 8, CardR.Left + 5, CardR.Bottom - 8);
    DrawSmoothRoundRect(C, BarR, 2, RGB(147, 197, 253), clNone, 0);
  end;

  { Badge Fonte }
  C.Font.Name := 'Inter';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  BadgeW := C.TextWidth(FResultados[Index].FonteBadge) + 16;
  BadgeR := Classes.Rect(CardR.Right - BadgeW - 8, CardR.Top + 6, CardR.Right - 8, CardR.Top + 24);
  if Sel then
  begin
    PillBg := RGB(219, 234, 254);
    PillFg := RGB(29, 78, 216);
  end
  else
  begin
    PillBg := RGB(241, 245, 249);
    PillFg := RGB(71, 85, 105);
  end;
  DrawSmoothRoundRect(C, BadgeR, 6, PillBg, clNone, 0);
  C.Brush.Style := bsClear;
  C.Font.Color := PillFg;
  DrawText(C.Handle, PChar(FResultados[Index].FonteBadge), Length(FResultados[Index].FonteBadge),
    BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  { Titulo do Hino }
  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  if Sel then C.Font.Color := $008A3A1E else C.Font.Color := $002A170F;
  C.TextOut(CardR.Left + 14, CardR.Top + 6, FResultados[Index].Titulo);

  { Autor / Hinario }
  C.Font.Size := 9;
  C.Font.Style := [];
  C.Font.Color := $00695547;
  C.TextOut(CardR.Left + 14, CardR.Top + 25, 'Autor / Hin'#225'rio: ' + FResultados[Index].Autor);

  { Link }
  C.Font.Size := 8;
  C.Font.Color := $00C78402;
  C.TextOut(CardR.Left + 14, CardR.Top + 42, FResultados[Index].UrlCompleta);
  C.Brush.Style := bsSolid;
end;

procedure TFormBuscaLetraWeb.lstResultadosClick(Sender: TObject);
begin
  if lstResultados.ItemIndex >= 0 then
    CarregarLetraDoItem(lstResultados.ItemIndex);
end;

procedure TFormBuscaLetraWeb.lstResultadosDblClick(Sender: TObject);
begin
  if lstResultados.ItemIndex >= 0 then
    btnUsarLetraClick(nil);
end;

procedure TFormBuscaLetraWeb.lstResultadosKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    btnUsarLetraClick(nil);
  end;
end;

procedure TFormBuscaLetraWeb.lstPreviewEstrofesMeasureItem(
  Control: TWinControl; Index: Integer; var Height: Integer);
var
  R: TRect;
  W, HTexto: Integer;
begin
  if (Index < 0) or (Index > High(FEstrofesPreview)) then
  begin
    Height := 70;
    Exit;
  end;

  W := lstPreviewEstrofes.ClientWidth - 48;
  if W < 200 then W := 560;

  lstPreviewEstrofes.Canvas.Font.Name := 'Inter';
  lstPreviewEstrofes.Canvas.Font.Size := 10;
  if FEstrofesPreview[Index].EhCoro then
    lstPreviewEstrofes.Canvas.Font.Style := [fsBold]
  else
    lstPreviewEstrofes.Canvas.Font.Style := [];

  R := Classes.Rect(0, 0, W, 2000);
  HTexto := DrawText(lstPreviewEstrofes.Canvas.Handle,
    PChar(FEstrofesPreview[Index].Texto), -1, R, DT_CALCRECT or DT_WORDBREAK);

  Height := HTexto + 44;
  if Height < 68 then Height := 68;
end;

procedure TFormBuscaLetraWeb.lstPreviewEstrofesDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  CardR, TextR, BarR: TRect;
  IsHot: Boolean;
  CardBg, CardBorder, BarCol: TColor;
begin
  if (Index < 0) or (Index > High(FEstrofesPreview)) then Exit;
  C := lstPreviewEstrofes.Canvas;
  IsHot := (lstPreviewEstrofes.HotIndex = Index);

  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  CardR := Classes.Rect(Rect.Left + 14, Rect.Top + 5, Rect.Right - 14, Rect.Bottom - 5);
  if FEstrofesPreview[Index].EhCoro then
  begin
    CardBg := $00E8FCFE;
    if IsHot then
      CardBorder := RGB(217, 119, 6)
    else
      CardBorder := $000B9EF5;
    BarCol := RGB(217, 119, 6);
  end
  else
  begin
    if IsHot then
    begin
      CardBg := RGB(248, 250, 252);
      CardBorder := RGB(147, 197, 253);
    end
    else
    begin
      CardBg := $00FCF8F8;
      CardBorder := RGB(226, 232, 240);
    end;
    BarCol := RGB(37, 99, 235);
  end;
  DrawSmoothRoundRect(C, CardR, 8, CardBg, CardBorder, 1);

  BarR := Classes.Rect(CardR.Left + 2, CardR.Top + 6, CardR.Left + 6, CardR.Bottom - 6);
  DrawSmoothRoundRect(C, BarR, 2, BarCol, clNone, 0);

  { Cabecalho da Estrofe / Coro }
  C.Brush.Style := bsClear;
  C.Font.Name := 'Inter';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if FEstrofesPreview[Index].EhCoro then
    C.Font.Color := $000953B4
  else
    C.Font.Color := $00695547;
  C.TextOut(CardR.Left + 14, CardR.Top + 7, FEstrofesPreview[Index].Titulo);

  { Corpo da Estrofe }
  C.Font.Size := 10;
  if FEstrofesPreview[Index].EhCoro then
  begin
    C.Font.Style := [fsBold];
    C.Font.Color := $000E4092;
  end
  else
  begin
    C.Font.Style := [];
    C.Font.Color := $003B291E;
  end;

  TextR := Classes.Rect(CardR.Left + 14, CardR.Top + 26, CardR.Right - 12, CardR.Bottom - 8);
  DrawText(C.Handle, PChar(FEstrofesPreview[Index].Texto), -1, TextR, DT_WORDBREAK or DT_NOPREFIX);
  C.Brush.Style := bsSolid;
end;

procedure TFormBuscaLetraWeb.OpcoesFormatacaoClick(Sender: TObject);
begin
  if mmoEdicaoManual.Visible then
    MontarEstrofesPreview(mmoEdicaoManual.Lines.Text)
  else if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
    MontarEstrofesPreview(FResultados[lstResultados.ItemIndex].LetraFormatada);
end;

procedure TFormBuscaLetraWeb.btnAlternarEdicaoClick(Sender: TObject);
begin
  if not mmoEdicaoManual.Visible then
  begin
    mmoEdicaoManual.Lines.Text := GerarTextoFinalParaGerador;
    mmoEdicaoManual.Visible := True;
    lstPreviewEstrofes.Visible := False;
    btnAlternarEdicao.Caption := 'Ver em Cards';
    pnlDireita.Invalidate;
    mmoEdicaoManual.SetFocus;
  end
  else
  begin
    MontarEstrofesPreview(mmoEdicaoManual.Lines.Text);
    mmoEdicaoManual.Visible := False;
    lstPreviewEstrofes.Visible := True;
    btnAlternarEdicao.Caption := 'Editar Texto';
    pnlDireita.Invalidate;
  end;
end;

function TFormBuscaLetraWeb.GerarTextoFinalParaGerador: string;
var
  I: Integer;
  SL: TStringList;
begin
  if mmoEdicaoManual.Visible then
  begin
    Result := Trim(mmoEdicaoManual.Lines.Text);
    Exit;
  end;

  SL := TStringList.Create;
  try
    for I := 0 to High(FEstrofesPreview) do
    begin
      if SL.Count > 0 then
        SL.Add('');
      SL.Add(FEstrofesPreview[I].Texto);
    end;
    Result := Trim(SL.Text);
  finally
    SL.Free;
  end;
end;

procedure TFormBuscaLetraWeb.btnAbrirNavegadorClick(Sender: TObject);
var
  UrlAbrir: string;
begin
  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) and
     (FResultados[lstResultados.ItemIndex].UrlCompleta <> '') then
    UrlAbrir := FResultados[lstResultados.ItemIndex].UrlCompleta
  else if Trim(edtBuscaWeb.Text) <> '' then
    UrlAbrir := 'https://www.letras.mus.br/?q=' + UrlEncodeUTF8(Trim(edtBuscaWeb.Text))
  else
    UrlAbrir := 'https://www.letras.mus.br/';

  ShellExecute(Handle, 'open', PChar(UrlAbrir), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormBuscaLetraWeb.btnUsarLetraClick(Sender: TObject);
var
  TextoFinal: string;
begin
  TextoFinal := GerarTextoFinalParaGerador;
  if Trim(TextoFinal) = '' then
  begin
    WebAlerta('Selecione um hino com letra carregada antes de importar para o Gerador de Slides.',
      'Importar Letra', wdkWarning);
    Exit;
  end;

  if (lstResultados.ItemIndex >= 0) and (lstResultados.ItemIndex <= High(FResultados)) then
  begin
    FTituloEscolhido := FResultados[lstResultados.ItemIndex].Titulo;
    FAutorEscolhido  := FResultados[lstResultados.ItemIndex].Autor;
  end;

  FLetraEscolhida := TextoFinal;
  FFormatarDuasLinhas := chkDuasLinhasSlide.Checked;
  ModalResult := mrOk;
end;

procedure TFormBuscaLetraWeb.btnFecharClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
