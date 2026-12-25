unit uInstPacote;

{ Pacote embutido no instalador: os arquivos do sistema e do Firebird, compactados um a um
  e gravados logo depois do fim do executavel. O mesmo codigo grava (EmpacotaArquivos)
  e le (Instalador), entao os dois lados nunca divergem.

  Formato: cabecalho (TCabecalho), dados compactados em sequencia, indice no fim. }

interface

uses
  Windows, SysUtils, Classes, ZLib;

{$WARN SYMBOL_PLATFORM OFF}

type
  EPacote = class(Exception);

  { Chamado durante a leitura/gravacao; ALidos = bytes ja prontos neste arquivo }
  TAvancoArquivo = procedure(ALidos: Cardinal) of object;

  TEntradaPacote = record
    Destino: Char;       // 'S' = pasta do sistema, 'F' = pasta do Firebird, 'V' = Visual C++ 2005
    Nome: string;        // caminho relativo ao destino
    Tamanho: Cardinal;
    TamComp: Cardinal;
    Posicao: Cardinal;
    Crc: Cardinal;
    Data: Integer;       // formato FileAge/FileSetDate
  end;

  TPacote = class
  private
    FArquivo: TFileStream;
    FItens: array of TEntradaPacote;
    FVersao: string;
    FRelease: Integer;
    function GetItem(I: Integer): TEntradaPacote;
    function GetQtd: Integer;
  public
    constructor Create(const AExe: string);
    destructor Destroy; override;
    function Acha(ADestino: Char; const ANome: string): Integer;
    function TamanhoDe(ADestino: Char): Int64;
    procedure Extrai(AIndice: Integer; const AArqDestino: string; AAvanco: TAvancoArquivo = nil);
    function ExtraiTexto(AIndice: Integer): string;
    { True quando o arquivo em disco ja e identico ao do pacote }
    function Igual(AIndice: Integer; const AArq: string): Boolean;
    property Itens[I: Integer]: TEntradaPacote read GetItem; default;
    property Qtd: Integer read GetQtd;
    property Versao: string read FVersao;
    property Release: Integer read FRelease;
  end;

  TGravadorPacote = class
  private
    FSaida: TFileStream;
    FInicio: Cardinal;
    FIndice: TMemoryStream;
    FQtd: Integer;
    FVersao: string;
    FRelease: Integer;
  public
    constructor Create(const AExeModelo, AExeSaida, AVersao: string; ARelease: Integer);
    destructor Destroy; override;
    procedure Adiciona(ADestino: Char; const ANome, AArq: string);
    procedure Fecha;
    property Qtd: Integer read FQtd;
  end;

function Crc32Bloco(ACrc: Cardinal; const ABuf; ATam: Integer): Cardinal;
function Crc32Arquivo(const AArq: string): Cardinal;

implementation

type
  TMarcaPacote = array[0..7] of Char;

const
  MARCA: TMarcaPacote = 'LUPAC001';
  TAM_BLOCO = 256 * 1024;

type
  TCabecalho = packed record
    Marca: TMarcaPacote;
    IndicePos: Cardinal;
    IndiceTam: Cardinal;
    IndiceCrc: Cardinal;
    Qtd: Cardinal;
  end;

var
  Tabela: array[0..255] of Cardinal;

procedure MontaTabela;
var
  I, J: Integer;
  C: Cardinal;
begin
  for I := 0 to 255 do
  begin
    C := I;
    for J := 1 to 8 do
      if (C and 1) <> 0 then C := (C shr 1) xor $EDB88320 else C := C shr 1;
    Tabela[I] := C;
  end;
end;

function Crc32Bloco(ACrc: Cardinal; const ABuf; ATam: Integer): Cardinal;
var
  P: PByte;
begin
  Result := not ACrc;
  P := @ABuf;
  while ATam > 0 do
  begin
    Result := (Result shr 8) xor Tabela[Byte(Result) xor P^];
    Inc(P);
    Dec(ATam);
  end;
  Result := not Result;
end;

function Crc32Arquivo(const AArq: string): Cardinal;
var
  F: TFileStream;
  Buf: string;
  N: Integer;
begin
  Result := 0;
  SetLength(Buf, TAM_BLOCO);
  F := TFileStream.Create(AArq, fmOpenRead or fmShareDenyNone);
  try
    repeat
      N := F.Read(Buf[1], TAM_BLOCO);
      if N > 0 then Result := Crc32Bloco(Result, Buf[1], N);
    until N <= 0;
  finally
    F.Free;
  end;
end;

{ Onde termina o executavel de verdade: fim da ultima secao do PE. Assim o pacote e achado
  mesmo que um dia o arquivo receba assinatura digital, que e gravada depois dele. }
function FimDoExecutavel(F: TStream): Cardinal;
var
  Dos: TImageDosHeader;
  Pe: TImageNtHeaders;
  Sec: TImageSectionHeader;
  I: Integer;
  Fim: Cardinal;
begin
  F.Position := 0;
  F.ReadBuffer(Dos, SizeOf(Dos));
  if Dos.e_magic <> IMAGE_DOS_SIGNATURE then raise EPacote.Create('Arquivo do instalador inv'#225'lido.');
  F.Position := Dos._lfanew;
  F.ReadBuffer(Pe, SizeOf(Pe));
  F.Position := Cardinal(Dos._lfanew) + 4 + SizeOf(TImageFileHeader) + Pe.FileHeader.SizeOfOptionalHeader;
  Result := 0;
  for I := 1 to Pe.FileHeader.NumberOfSections do
  begin
    F.ReadBuffer(Sec, SizeOf(Sec));
    Fim := Sec.PointerToRawData + Sec.SizeOfRawData;
    if (Sec.SizeOfRawData > 0) and (Fim > Result) then Result := Fim;
  end;
end;

procedure GravaTexto(S: TStream; const ATexto: string);
var
  N: Word;
begin
  N := Length(ATexto);
  S.WriteBuffer(N, 2);
  if N > 0 then S.WriteBuffer(ATexto[1], N);
end;

function LeTexto(S: TStream): string;
var
  N: Word;
begin
  S.ReadBuffer(N, 2);
  SetLength(Result, N);
  if N > 0 then S.ReadBuffer(Result[1], N);
end;

{ TPacote }

constructor TPacote.Create(const AExe: string);
var
  Cab: TCabecalho;
  Ini: Cardinal;
  Ind: TMemoryStream;
  I: Integer;
  Soma: Cardinal;
begin
  inherited Create;
  FArquivo := TFileStream.Create(AExe, fmOpenRead or fmShareDenyWrite);
  Ini := FimDoExecutavel(FArquivo);
  if Ini + SizeOf(Cab) > Cardinal(FArquivo.Size) then
    raise EPacote.Create('Este instalador est'#225' sem os arquivos do sistema.');
  FArquivo.Position := Ini;
  FArquivo.ReadBuffer(Cab, SizeOf(Cab));
  { Copia ou download interrompido: o indice fica no fim, entao falta dele denuncia o corte }
  if (Cab.Marca <> MARCA) or (Cab.IndicePos < Ini) or
     (Cab.IndicePos + Cab.IndiceTam > Cardinal(FArquivo.Size)) then
    raise EPacote.Create('Este instalador est'#225' incompleto. Copie o arquivo de novo.');
  Ind := TMemoryStream.Create;
  try
    FArquivo.Position := Cab.IndicePos;
    Ind.CopyFrom(FArquivo, Cab.IndiceTam);
    Soma := Crc32Bloco(0, Ind.Memory^, Ind.Size);
    if Soma <> Cab.IndiceCrc then
      raise EPacote.Create('Este instalador est'#225' danificado. Copie o arquivo de novo.');
    Ind.Position := 0;
    FVersao := LeTexto(Ind);
    Ind.ReadBuffer(FRelease, 4);
    SetLength(FItens, Cab.Qtd);
    for I := 0 to High(FItens) do
      with FItens[I] do
      begin
        Ind.ReadBuffer(Destino, 1);
        Nome := LeTexto(Ind);
        Ind.ReadBuffer(Tamanho, 4);
        Ind.ReadBuffer(TamComp, 4);
        Ind.ReadBuffer(Posicao, 4);
        Ind.ReadBuffer(Crc, 4);
        Ind.ReadBuffer(Data, 4);
      end;
  finally
    Ind.Free;
  end;
end;

destructor TPacote.Destroy;
begin
  FArquivo.Free;
  inherited;
end;

function TPacote.GetItem(I: Integer): TEntradaPacote;
begin
  Result := FItens[I];
end;

function TPacote.GetQtd: Integer;
begin
  Result := Length(FItens);
end;

function TPacote.Acha(ADestino: Char; const ANome: string): Integer;
begin
  for Result := 0 to High(FItens) do
    if (FItens[Result].Destino = ADestino) and SameText(FItens[Result].Nome, ANome) then Exit;
  Result := -1;
end;

function TPacote.TamanhoDe(ADestino: Char): Int64;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FItens) do
    if FItens[I].Destino = ADestino then Inc(Result, FItens[I].Tamanho);
end;

procedure TPacote.Extrai(AIndice: Integer; const AArqDestino: string; AAvanco: TAvancoArquivo);
var
  It: TEntradaPacote;
  Z: TDecompressionStream;
  S: TFileStream;
  Buf: string;
  Falta, Feito, Crc: Cardinal;
  N, Quer: Integer;
begin
  It := FItens[AIndice];
  ForceDirectories(ExtractFilePath(AArqDestino));
  { O modo fmCreate nao abre arquivo marcado como somente leitura }
  if FileExists(AArqDestino) then FileSetAttr(AArqDestino, 0);
  S := TFileStream.Create(AArqDestino, fmCreate);
  try
    Crc := 0;
    Feito := 0;
    Falta := It.Tamanho;
    if Falta > 0 then
    begin
      SetLength(Buf, TAM_BLOCO);
      FArquivo.Position := It.Posicao;
      Z := TDecompressionStream.Create(FArquivo);
      try
        while Falta > 0 do
        begin
          if Falta > TAM_BLOCO then Quer := TAM_BLOCO else Quer := Falta;
          N := 0;
          try
            N := Z.Read(Buf[1], Quer);
          except
            { A leitura usa a classe de erro da compressao; a de base pega as duas }
            on E: EZlibError do;
          end;
          if N <= 0 then
            raise EPacote.CreateFmt('O arquivo %s est'#225' danificado dentro do instalador. Copie o instalador de novo.', [It.Nome]);
          S.WriteBuffer(Buf[1], N);
          Crc := Crc32Bloco(Crc, Buf[1], N);
          Dec(Falta, N);
          Inc(Feito, N);
          if Assigned(AAvanco) then AAvanco(Feito);
        end;
      finally
        Z.Free;
      end;
    end;
    if Crc <> It.Crc then
      raise EPacote.CreateFmt('O arquivo %s est'#225' danificado dentro do instalador. Copie o instalador de novo.', [It.Nome]);
    FileSetDate(S.Handle, It.Data);
  finally
    S.Free;
  end;
end;

function TPacote.ExtraiTexto(AIndice: Integer): string;
var
  Z: TDecompressionStream;
begin
  SetLength(Result, FItens[AIndice].Tamanho);
  if Result = '' then Exit;
  FArquivo.Position := FItens[AIndice].Posicao;
  Z := TDecompressionStream.Create(FArquivo);
  try
    Z.ReadBuffer(Result[1], Length(Result));
  finally
    Z.Free;
  end;
end;

function TPacote.Igual(AIndice: Integer; const AArq: string): Boolean;
var
  R: TSearchRec;
begin
  Result := False;
  if FindFirst(AArq, faAnyFile, R) <> 0 then Exit;
  try
    if ((R.Attr and faDirectory) <> 0) or (Cardinal(R.Size) <> FItens[AIndice].Tamanho) then Exit;
  finally
    FindClose(R);
  end;
  try
    Result := Crc32Arquivo(AArq) = FItens[AIndice].Crc;
  except
    Result := False;
  end;
end;

{ TGravadorPacote }

constructor TGravadorPacote.Create(const AExeModelo, AExeSaida, AVersao: string; ARelease: Integer);
var
  M: TFileStream;
  Cab: TCabecalho;
begin
  inherited Create;
  FVersao := AVersao;
  FRelease := ARelease;
  FIndice := TMemoryStream.Create;
  FSaida := TFileStream.Create(AExeSaida, fmCreate);
  M := TFileStream.Create(AExeModelo, fmOpenRead or fmShareDenyWrite);
  try
    FInicio := FimDoExecutavel(M);
    if FInicio <> Cardinal(M.Size) then
      raise EPacote.Create('O execut'#225'vel do instalador j'#225' tem dados no fim; compile de novo.');
    FSaida.CopyFrom(M, 0);
  finally
    M.Free;
  end;
  FillChar(Cab, SizeOf(Cab), 0);
  FSaida.WriteBuffer(Cab, SizeOf(Cab));
end;

destructor TGravadorPacote.Destroy;
begin
  FIndice.Free;
  FSaida.Free;
  inherited;
end;

procedure TGravadorPacote.Adiciona(ADestino: Char; const ANome, AArq: string);
var
  It: TEntradaPacote;
  O: TFileStream;
  Z: TCompressionStream;
  Buf: string;
  N: Integer;
begin
  It.Destino := ADestino;
  It.Nome := ANome;
  It.Crc := 0;
  It.Posicao := FSaida.Position;
  O := TFileStream.Create(AArq, fmOpenRead or fmShareDenyNone);
  try
    It.Tamanho := O.Size;
    It.Data := FileGetDate(O.Handle);
    SetLength(Buf, TAM_BLOCO);
    Z := TCompressionStream.Create(clMax, FSaida);
    try
      repeat
        N := O.Read(Buf[1], TAM_BLOCO);
        if N > 0 then
        begin
          It.Crc := Crc32Bloco(It.Crc, Buf[1], N);
          Z.WriteBuffer(Buf[1], N);
        end;
      until N <= 0;
    finally
      Z.Free;
    end;
  finally
    O.Free;
  end;
  It.TamComp := Cardinal(FSaida.Position) - It.Posicao;
  with It do
  begin
    FIndice.WriteBuffer(Destino, 1);
    GravaTexto(FIndice, Nome);
    FIndice.WriteBuffer(Tamanho, 4);
    FIndice.WriteBuffer(TamComp, 4);
    FIndice.WriteBuffer(Posicao, 4);
    FIndice.WriteBuffer(Crc, 4);
    FIndice.WriteBuffer(Data, 4);
  end;
  Inc(FQtd);
end;

procedure TGravadorPacote.Fecha;
var
  Cab: TCabecalho;
  Ind: TMemoryStream;
begin
  Ind := TMemoryStream.Create;
  try
    GravaTexto(Ind, FVersao);
    Ind.WriteBuffer(FRelease, 4);
    Ind.CopyFrom(FIndice, 0);
    Cab.Marca := MARCA;
    Cab.IndicePos := FSaida.Position;
    Cab.IndiceTam := Ind.Size;
    Cab.IndiceCrc := Crc32Bloco(0, Ind.Memory^, Ind.Size);
    Cab.Qtd := FQtd;
    FSaida.CopyFrom(Ind, 0);
  finally
    Ind.Free;
  end;
  FSaida.Position := FInicio;
  FSaida.WriteBuffer(Cab, SizeOf(Cab));
end;

initialization
  MontaTabela;
end.
