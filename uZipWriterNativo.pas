unit uZipWriterNativo;

{==============================================================================
  Letras Utility - Engine Nativa ZIP / Deflate / OOXML (.pptx, .docx, .lupack)
  100% Delphi 7 + ZLib em Memoria (Zero PowerShell / Zero Processos Externos)
  - Leitura, atualizacao cirurgica e criacao de pacotes ZIP (Stored & Deflate)
  - Geracao nativa ultra-rapida (< 35ms) de slides de hinos (.pptx)
  - Extracao de estrofes/coros e geracao nativa de impressos Word (.docx)
  - Varredura incremental de pastas de hinos por MTIME + Tamanho (< 180ms)
  - Compactacao streaming CRC32 + Deflate para backups Firebird (.fbk.zip)
 ==============================================================================}

interface

uses
  Windows, SysUtils, Classes, ZLib, uHinoParser, uTextoUtils;

type
  TZipMemEntry = record
    Name: string;
    NameNorm: string;
    CompMethod: Word;
    CRC32: Cardinal;
    CompSize: Cardinal;
    UncompSize: Cardinal;
    DosTime: Integer;
    RawCompData: string;
  end;

  TZipBuilderNativo = class
  private
    FEntries: array of TZipMemEntry;
    function FindEntryIndex(const AName: string): Integer;
    class function NormalizeZipName(const AName: string): string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;

    function CarregarDeStream(AStream: TStream): Boolean;
    function CarregarDeArquivo(const ACaminhoZip: string): Boolean;

    function ContemEntrada(const AName: string): Boolean;
    function ContarEntradas: Integer;
    function NomeEntrada(AIndex: Integer): string;
    function ExtrairBytesEntrada(const AName: string; out ABytes: string): Boolean;
    function ExtrairTextoUTF8(const AName: string; out ATextoAnsi: string): Boolean;
    function ExtrairParaArquivo(const AName, ADestinoDisco: string): Boolean;

    procedure RemoverEntrada(const AName: string);
    procedure RemoverPorPrefixo(const APrefixo: string);

    procedure DefinirBytesBrutos(const AName, AUncompBytes: string; AForcarStore: Boolean = False);
    procedure DefinirTextoUTF8(const AName, ATextoUtf8: string);
    procedure DefinirTextoAnsiComoUTF8(const AName, ATextoAnsi: string);
    function DefinirDeArquivoDisco(const AName, ACaminhoOrigem: string): Boolean;

    function SalvarEmStream(ADest: TStream): Boolean;
    function SalvarEmArquivo(const ACaminhoZip: string): Boolean;
  end;

  THinoScanSnapRec = record
    CamKey: string;
    MTimeInt: Integer;
    TamanhoInt: Integer;
    Numero: string;
    Titulo: string;
    Autor: string;
    Pasta: string;
    CamRaw: string;
    Letra: string;
  end;

  THinoScanSnapArray = array of THinoScanSnapRec;

function CalcCRC32Bytes(const ABuf; ALen: Integer; ASeed: Cardinal = $FFFFFFFF): Cardinal;
function CalcCRC32String(const S: string): Cardinal;
function AnsiParaUTF8Puro(const S: string): string;
function UTF8ParaAnsiPuro(const S: string): string;
function EscapeXmlUTF8(const SAnsi: string): string;
function EscapeXmlPreUTF8(const SUtf8: string): string;

function GerarPptxHinoNativo(const ATemplatePath, ANomeHino, AAutor, ALetra,
  ACaminhoSaida: string; out AErro: string): Boolean;

function ExtrairBlocosEGerarDocxHinoNativo(const AModeloDocx, ATitulo,
  APptxPath, ATextoFallback, ASaidaDocx: string; ABlocosCodificados: TStrings;
  out AErro: string): Boolean;

const
  { Incrementar sempre que a extracao da letra mudar: forca a proxima
    reindexacao a reler todos os PPTX (ignora o cache por mtime/tamanho).
    v2: slide 1 deixou de ser descartado quando contem letra (nao e capa). }
  HINO_EXTRATOR_LETRA_VERSAO = 2;

function ExtrairAutorELetraDePptxNativo(const ACaminhoPptx: string;
  out AAutor, ALetraComMarcadores: string): Boolean;

function EscanearHinosIncrementalNativo(const APastaRaiz: string;
  const AExistentes: THinoScanSnapArray; ALinhasOut: TStrings;
  out AQtdTotal, AQtdCacheHit, AQtdLidosDisco: Integer;
  out AErro: string): Boolean;

function CompactarArquivoUnicoZip(const AArqOrigem, AZipDestino: string;
  ARemoverOrigemAposSucesso: Boolean = False): Boolean;

implementation

var
  G_CRC32Table: array[0..255] of Cardinal;
  G_CRC32Ready: Boolean = False;

procedure InitCRC32Table;
var
  I, J: Cardinal;
  C: Cardinal;
begin
  if G_CRC32Ready then Exit;
  for I := 0 to 255 do
  begin
    C := I;
    for J := 0 to 7 do
    begin
      if (C and 1) <> 0 then
        C := (C shr 1) xor $EDB88320
      else
        C := C shr 1;
    end;
    G_CRC32Table[I] := C;
  end;
  G_CRC32Ready := True;
end;

function CalcCRC32Bytes(const ABuf; ALen: Integer; ASeed: Cardinal): Cardinal;
var
  P: PByte;
  I: Integer;
  C: Cardinal;
begin
  InitCRC32Table;
  C := ASeed;
  P := @ABuf;
  for I := 1 to ALen do
  begin
    C := G_CRC32Table[(C xor P^) and $FF] xor (C shr 8);
    Inc(P);
  end;
  Result := C;
end;

function CalcCRC32String(const S: string): Cardinal;
begin
  if S = '' then
    Result := 0
  else
    Result := not CalcCRC32Bytes(S[1], Length(S), $FFFFFFFF);
end;

function AnsiParaUTF8Puro(const S: string): string;
var
  WLen, ULen: Integer;
  WBuf: WideString;
begin
  Result := '';
  if S = '' then Exit;
  WLen := MultiByteToWideChar(1252, 0, PChar(S), Length(S), nil, 0);
  if WLen <= 0 then Exit;
  SetLength(WBuf, WLen);
  MultiByteToWideChar(1252, 0, PChar(S), Length(S), PWideChar(WBuf), WLen);
  ULen := WideCharToMultiByte(CP_UTF8, 0, PWideChar(WBuf), WLen, nil, 0, nil, nil);
  if ULen <= 0 then Exit;
  SetLength(Result, ULen);
  WideCharToMultiByte(CP_UTF8, 0, PWideChar(WBuf), WLen, PChar(Result), ULen, nil, nil);
end;

function UTF8ParaAnsiPuro(const S: string): string;
var
  WLen, ALen: Integer;
  WBuf: WideString;
begin
  Result := '';
  if S = '' then Exit;
  WLen := MultiByteToWideChar(CP_UTF8, 0, PChar(S), Length(S), nil, 0);
  if WLen <= 0 then
  begin
    Result := S;
    Exit;
  end;
  SetLength(WBuf, WLen);
  MultiByteToWideChar(CP_UTF8, 0, PChar(S), Length(S), PWideChar(WBuf), WLen);
  ALen := WideCharToMultiByte(1252, 0, PWideChar(WBuf), WLen, nil, 0, nil, nil);
  if ALen <= 0 then Exit;
  SetLength(Result, ALen);
  WideCharToMultiByte(1252, 0, PWideChar(WBuf), WLen, PChar(Result), ALen, nil, nil);
end;

function EscapeXmlPreUTF8(const SUtf8: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(SUtf8) do
  begin
    Ch := SUtf8[I];
    case Ch of
      '&': Result := Result + '&amp;';
      '<': Result := Result + '&lt;';
      '>': Result := Result + '&gt;';
      '"': Result := Result + '&quot;';
      '''': Result := Result + '&apos;';
    else
      if (Ord(Ch) >= 32) or (Ch in [#9, #10, #13]) then
        Result := Result + Ch;
    end;
  end;
end;

function EscapeXmlUTF8(const SAnsi: string): string;
begin
  Result := EscapeXmlPreUTF8(AnsiParaUTF8Puro(SAnsi));
end;

function DecodeXmlEntitiesAnsi(const S: string): string;
begin
  Result := S;
  if Pos('&', Result) = 0 then Exit;
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll]);
  Result := StringReplace(Result, '&#39;', '''', [rfReplaceAll]);
end;

function CompactarRawDeflate(const AInput: string; out ARawComp: string): Boolean;
var
  ZMem: TMemoryStream;
  Comp: TCompressionStream;
  RawLen: Integer;
begin
  Result := False;
  ARawComp := '';
  if AInput = '' then Exit;

  ZMem := TMemoryStream.Create;
  try
    Comp := TCompressionStream.Create(clDefault, ZMem);
    try
      Comp.WriteBuffer(AInput[1], Length(AInput));
    finally
      Comp.Free;
    end;
    { ZLib em Delphi 7 grava 2 bytes de cabecalho (0x78 0x9C) + Raw Deflate + 4 bytes Adler32 }
    RawLen := ZMem.Size - 6;
    if RawLen > 0 then
    begin
      SetLength(ARawComp, RawLen);
      Move(Pointer(Integer(ZMem.Memory) + 2)^, ARawComp[1], RawLen);
      Result := True;
    end;
  finally
    ZMem.Free;
  end;
end;

procedure WriteU16(AStream: TStream; V: Word);
begin
  AStream.WriteBuffer(V, 2);
end;

procedure WriteU32(AStream: TStream; V: Cardinal);
begin
  AStream.WriteBuffer(V, 4);
end;

{ TZipBuilderNativo }

constructor TZipBuilderNativo.Create;
begin
  inherited Create;
  SetLength(FEntries, 0);
end;

destructor TZipBuilderNativo.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure TZipBuilderNativo.Clear;
begin
  SetLength(FEntries, 0);
end;

class function TZipBuilderNativo.NormalizeZipName(const AName: string): string;
begin
  Result := StringReplace(Trim(AName), '\', '/', [rfReplaceAll]);
  while (Result <> '') and (Result[1] = '/') do
    Delete(Result, 1, 1);
end;

function TZipBuilderNativo.FindEntryIndex(const AName: string): Integer;
var
  Key: string;
  I: Integer;
begin
  Result := -1;
  Key := LowerCase(NormalizeZipName(AName));
  for I := 0 to High(FEntries) do
    if FEntries[I].NameNorm = Key then
    begin
      Result := I;
      Exit;
    end;
end;

function TZipBuilderNativo.ContemEntrada(const AName: string): Boolean;
begin
  Result := FindEntryIndex(AName) >= 0;
end;

function TZipBuilderNativo.ContarEntradas: Integer;
begin
  Result := Length(FEntries);
end;

function TZipBuilderNativo.NomeEntrada(AIndex: Integer): string;
begin
  if (AIndex >= 0) and (AIndex < Length(FEntries)) then
    Result := FEntries[AIndex].Name
  else
    Result := '';
end;

function TZipBuilderNativo.CarregarDeStream(AStream: TStream): Boolean;
var
  FileSize, SearchSize, OffsetEOCD, I, PosCD, Sig, LocalSig: Integer;
  BufTail, BufCD, EntryName, RawData: string;
  CDCount, CDSize, CDOffset: Cardinal;
  CompMethod, NameLen, ExtraLen, CommentLen, LocalNameLen, LocalExtraLen: Word;
  CRC, CompSize, UncompSize, LocalOffset: Cardinal;
  DosTime: Integer;
  DataPos: Int64;
  N: Integer;
begin
  Result := False;
  Clear;
  if AStream = nil then Exit;
  FileSize := AStream.Size;
  if FileSize < 22 then Exit;

  SearchSize := FileSize;
  if SearchSize > 65557 then SearchSize := 65557;
  AStream.Position := FileSize - SearchSize;
  SetLength(BufTail, SearchSize);
  AStream.ReadBuffer(BufTail[1], SearchSize);

  OffsetEOCD := -1;
  for I := SearchSize - 21 downto 1 do
  begin
    if (BufTail[I] = #$50) and (BufTail[I + 1] = #$4B) and
       (BufTail[I + 2] = #$05) and (BufTail[I + 3] = #$06) then
    begin
      OffsetEOCD := I;
      Break;
    end;
  end;
  if OffsetEOCD < 1 then Exit;

  CDCount := PWord(@BufTail[OffsetEOCD + 10])^;
  CDSize := PCardinal(@BufTail[OffsetEOCD + 12])^;
  CDOffset := PCardinal(@BufTail[OffsetEOCD + 16])^;
  if (CDCount = 0) or (CDSize = 0) or (Int64(CDOffset) + Int64(CDSize) > Int64(FileSize)) then Exit;

  AStream.Position := CDOffset;
  SetLength(BufCD, CDSize);
  AStream.ReadBuffer(BufCD[1], CDSize);

  PosCD := 1;
  for I := 1 to Integer(CDCount) do
  begin
    if PosCD + 45 > Length(BufCD) then Break;
    Sig := PInteger(@BufCD[PosCD])^;
    if Sig <> $02014B50 then Break;

    CompMethod := PWord(@BufCD[PosCD + 10])^;
    DosTime := PInteger(@BufCD[PosCD + 12])^;
    CRC := PCardinal(@BufCD[PosCD + 16])^;
    CompSize := PCardinal(@BufCD[PosCD + 20])^;
    UncompSize := PCardinal(@BufCD[PosCD + 24])^;
    NameLen := PWord(@BufCD[PosCD + 28])^;
    ExtraLen := PWord(@BufCD[PosCD + 30])^;
    CommentLen := PWord(@BufCD[PosCD + 32])^;
    LocalOffset := PCardinal(@BufCD[PosCD + 42])^;

    if PosCD + 45 + NameLen > Length(BufCD) then Break;
    EntryName := Copy(BufCD, PosCD + 46, NameLen);
    Inc(PosCD, 46 + NameLen + ExtraLen + CommentLen);

    { Ignora entradas de diretorio vazias }
    if (EntryName = '') or (EntryName[Length(EntryName)] = '/') then
      Continue;

    if Int64(LocalOffset) + 30 > FileSize then Continue;
    AStream.Position := LocalOffset;
    AStream.ReadBuffer(LocalSig, 4);
    if LocalSig <> $04034B50 then Continue;
    AStream.Position := LocalOffset + 26;
    AStream.ReadBuffer(LocalNameLen, 2);
    AStream.ReadBuffer(LocalExtraLen, 2);
    DataPos := Int64(LocalOffset) + 30 + LocalNameLen + LocalExtraLen;
    if DataPos + Int64(CompSize) > FileSize then Continue;

    RawData := '';
    if CompSize > 0 then
    begin
      AStream.Position := DataPos;
      SetLength(RawData, CompSize);
      AStream.ReadBuffer(RawData[1], CompSize);
    end;

    N := Length(FEntries);
    SetLength(FEntries, N + 1);
    FEntries[N].Name := NormalizeZipName(EntryName);
    FEntries[N].NameNorm := LowerCase(FEntries[N].Name);
    FEntries[N].CompMethod := CompMethod;
    FEntries[N].CRC32 := CRC;
    FEntries[N].CompSize := CompSize;
    FEntries[N].UncompSize := UncompSize;
    FEntries[N].DosTime := DosTime;
    FEntries[N].RawCompData := RawData;
  end;

  Result := Length(FEntries) > 0;
end;

function TZipBuilderNativo.CarregarDeArquivo(const ACaminhoZip: string): Boolean;
var
  FS: TFileStream;
begin
  Result := False;
  if not FileExists(ACaminhoZip) then Exit;
  FS := TFileStream.Create(ACaminhoZip, fmOpenRead or fmShareDenyNone);
  try
    Result := CarregarDeStream(FS);
  finally
    FS.Free;
  end;
end;

function TZipBuilderNativo.ExtrairBytesEntrada(const AName: string; out ABytes: string): Boolean;
var
  Idx: Integer;
begin
  Result := False;
  ABytes := '';
  Idx := FindEntryIndex(AName);
  if Idx < 0 then Exit;

  if FEntries[Idx].UncompSize = 0 then
  begin
    Result := True;
    Exit;
  end;

  if FEntries[Idx].CompMethod = 0 then
  begin
    ABytes := FEntries[Idx].RawCompData;
    Result := True;
  end
  else if (FEntries[Idx].CompMethod = 8) and (Length(FEntries[Idx].RawCompData) > 0) then
  begin
    Result := DescompactarDeflateRaw(@FEntries[Idx].RawCompData[1],
      Length(FEntries[Idx].RawCompData), FEntries[Idx].UncompSize, ABytes);
  end;
end;

function TZipBuilderNativo.ExtrairTextoUTF8(const AName: string; out ATextoAnsi: string): Boolean;
var
  RawUtf8: string;
begin
  ATextoAnsi := '';
  Result := ExtrairBytesEntrada(AName, RawUtf8);
  if Result and (RawUtf8 <> '') then
  begin
    { Remove UTF-8 BOM se presente }
    if (Length(RawUtf8) >= 3) and (RawUtf8[1] = #$EF) and
       (RawUtf8[2] = #$BB) and (RawUtf8[3] = #$BF) then
      Delete(RawUtf8, 1, 3);
    ATextoAnsi := UTF8ParaAnsiPuro(RawUtf8);
  end;
end;

function TZipBuilderNativo.ExtrairParaArquivo(const AName, ADestinoDisco: string): Boolean;
var
  Bytes, Dir: string;
  FS: TFileStream;
begin
  Result := ExtrairBytesEntrada(AName, Bytes);
  if not Result then Exit;
  Dir := ExtractFileDir(ADestinoDisco);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);
  FS := TFileStream.Create(ADestinoDisco, fmCreate);
  try
    if Length(Bytes) > 0 then
      FS.WriteBuffer(Bytes[1], Length(Bytes));
  finally
    FS.Free;
  end;
end;

procedure TZipBuilderNativo.RemoverEntrada(const AName: string);
var
  Idx, I: Integer;
begin
  Idx := FindEntryIndex(AName);
  if Idx < 0 then Exit;
  for I := Idx to High(FEntries) - 1 do
    FEntries[I] := FEntries[I + 1];
  SetLength(FEntries, Length(FEntries) - 1);
end;

procedure TZipBuilderNativo.RemoverPorPrefixo(const APrefixo: string);
var
  Pref: string;
  I, W: Integer;
begin
  Pref := LowerCase(NormalizeZipName(APrefixo));
  if Pref = '' then Exit;
  W := 0;
  for I := 0 to High(FEntries) do
  begin
    if Copy(FEntries[I].NameNorm, 1, Length(Pref)) <> Pref then
    begin
      if W <> I then
        FEntries[W] := FEntries[I];
      Inc(W);
    end;
  end;
  SetLength(FEntries, W);
end;

procedure TZipBuilderNativo.DefinirBytesBrutos(const AName, AUncompBytes: string; AForcarStore: Boolean);
var
  Norm, CompBytes: string;
  Idx: Integer;
  Method: Word;
  CRC: Cardinal;
begin
  Norm := NormalizeZipName(AName);
  if Norm = '' then Exit;
  CRC := CalcCRC32String(AUncompBytes);

  if AForcarStore or (Length(AUncompBytes) < 48) then
  begin
    Method := 0;
    CompBytes := AUncompBytes;
  end
  else if CompactarRawDeflate(AUncompBytes, CompBytes) and
          (Length(CompBytes) < Length(AUncompBytes)) then
  begin
    Method := 8;
  end
  else
  begin
    Method := 0;
    CompBytes := AUncompBytes;
  end;

  Idx := FindEntryIndex(Norm);
  if Idx < 0 then
  begin
    Idx := Length(FEntries);
    SetLength(FEntries, Idx + 1);
  end;

  FEntries[Idx].Name := Norm;
  FEntries[Idx].NameNorm := LowerCase(Norm);
  FEntries[Idx].CompMethod := Method;
  FEntries[Idx].CRC32 := CRC;
  FEntries[Idx].CompSize := Length(CompBytes);
  FEntries[Idx].UncompSize := Length(AUncompBytes);
  FEntries[Idx].DosTime := DateTimeToFileDate(Now);
  FEntries[Idx].RawCompData := CompBytes;
end;

procedure TZipBuilderNativo.DefinirTextoUTF8(const AName, ATextoUtf8: string);
begin
  DefinirBytesBrutos(AName, ATextoUtf8, False);
end;

procedure TZipBuilderNativo.DefinirTextoAnsiComoUTF8(const AName, ATextoAnsi: string);
begin
  DefinirBytesBrutos(AName, AnsiParaUTF8Puro(ATextoAnsi), False);
end;

function TZipBuilderNativo.DefinirDeArquivoDisco(const AName, ACaminhoOrigem: string): Boolean;
var
  FS: TFileStream;
  Buf, ExtLow: string;
  StoreDirect: Boolean;
begin
  Result := False;
  if not FileExists(ACaminhoOrigem) then Exit;
  ExtLow := LowerCase(ExtractFileExt(ACaminhoOrigem));
  { Formatos ja comprimidos usam Store (0) para velocidade instantanea }
  StoreDirect := (ExtLow = '.pptx') or (ExtLow = '.docx') or (ExtLow = '.jpg') or
                 (ExtLow = '.jpeg') or (ExtLow = '.png') or (ExtLow = '.mp4') or
                 (ExtLow = '.mkv') or (ExtLow = '.mp3') or (ExtLow = '.zip');

  FS := TFileStream.Create(ACaminhoOrigem, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Buf, FS.Size);
    if FS.Size > 0 then
      FS.ReadBuffer(Buf[1], FS.Size);
    DefinirBytesBrutos(AName, Buf, StoreDirect);
    Result := True;
  finally
    FS.Free;
  end;
end;

function TZipBuilderNativo.SalvarEmStream(ADest: TStream): Boolean;
var
  I: Integer;
  Offsets: array of Cardinal;
  CDStart, CDEnd, CDSize: Cardinal;
  NameBytes: string;
  DosTimeVal: Cardinal;
begin
  Result := False;
  if ADest = nil then Exit;
  SetLength(Offsets, Length(FEntries));

  for I := 0 to High(FEntries) do
  begin
    Offsets[I] := Cardinal(ADest.Position);
    NameBytes := FEntries[I].Name;
    DosTimeVal := Cardinal(FEntries[I].DosTime);

    WriteU32(ADest, $04034B50);
    WriteU16(ADest, 20);
    WriteU16(ADest, 0);
    WriteU16(ADest, FEntries[I].CompMethod);
    WriteU32(ADest, DosTimeVal);
    WriteU32(ADest, FEntries[I].CRC32);
    WriteU32(ADest, FEntries[I].CompSize);
    WriteU32(ADest, FEntries[I].UncompSize);
    WriteU16(ADest, Length(NameBytes));
    WriteU16(ADest, 0);
    if NameBytes <> '' then
      ADest.WriteBuffer(NameBytes[1], Length(NameBytes));
    if FEntries[I].CompSize > 0 then
      ADest.WriteBuffer(FEntries[I].RawCompData[1], FEntries[I].CompSize);
  end;

  CDStart := Cardinal(ADest.Position);
  for I := 0 to High(FEntries) do
  begin
    NameBytes := FEntries[I].Name;
    DosTimeVal := Cardinal(FEntries[I].DosTime);

    WriteU32(ADest, $02014B50);
    WriteU16(ADest, 20);
    WriteU16(ADest, 20);
    WriteU16(ADest, 0);
    WriteU16(ADest, FEntries[I].CompMethod);
    WriteU32(ADest, DosTimeVal);
    WriteU32(ADest, FEntries[I].CRC32);
    WriteU32(ADest, FEntries[I].CompSize);
    WriteU32(ADest, FEntries[I].UncompSize);
    WriteU16(ADest, Length(NameBytes));
    WriteU16(ADest, 0);
    WriteU16(ADest, 0);
    WriteU16(ADest, 0);
    WriteU16(ADest, 0);
    WriteU32(ADest, 0);
    WriteU32(ADest, Offsets[I]);
    if NameBytes <> '' then
      ADest.WriteBuffer(NameBytes[1], Length(NameBytes));
  end;
  CDEnd := Cardinal(ADest.Position);
  CDSize := CDEnd - CDStart;

  WriteU32(ADest, $06054B50);
  WriteU16(ADest, 0);
  WriteU16(ADest, 0);
  WriteU16(ADest, Word(Length(FEntries)));
  WriteU16(ADest, Word(Length(FEntries)));
  WriteU32(ADest, CDSize);
  WriteU32(ADest, CDStart);
  WriteU16(ADest, 0);

  Result := True;
end;

function TZipBuilderNativo.SalvarEmArquivo(const ACaminhoZip: string): Boolean;
var
  Mem: TMemoryStream;
  FS: TFileStream;
  Dir, TmpArq: string;
begin
  Result := False;
  Dir := ExtractFileDir(ACaminhoZip);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);

  TmpArq := ACaminhoZip + '.tmp_' + IntToStr(GetCurrentProcessId);
  Mem := TMemoryStream.Create;
  try
    if not SalvarEmStream(Mem) then Exit;
    FS := TFileStream.Create(TmpArq, fmCreate);
    try
      Mem.Position := 0;
      FS.CopyFrom(Mem, Mem.Size);
    finally
      FS.Free;
    end;
  finally
    Mem.Free;
  end;

  if FileExists(ACaminhoZip) then
  begin
    if not SysUtils.DeleteFile(ACaminhoZip) then
    begin
      SysUtils.DeleteFile(TmpArq);
      Exit;
    end;
  end;
  Result := RenameFile(TmpArq, ACaminhoZip);
  if not Result then
    SysUtils.DeleteFile(TmpArq);
end;

{ Separador de blocos de letra (compativel com gerar_hino.ps1 e gerar_docx_hino.ps1) }

procedure SepararBlocosPorLinhaEmBranco(const ALetraAnsi: string; ABlocos: TStringList);
var
  Linhas: TStringList;
  I: Integer;
  Ln, Acum: string;
begin
  ABlocos.Clear;
  Linhas := TStringList.Create;
  try
    Linhas.Text := ALetraAnsi;
    Acum := '';
    for I := 0 to Linhas.Count - 1 do
    begin
      Ln := Trim(Linhas[I]);
      if Ln = '' then
      begin
        if Trim(Acum) <> '' then
        begin
          ABlocos.Add(Trim(Acum));
          Acum := '';
        end;
      end
      else
      begin
        if Acum = '' then
          Acum := Ln
        else
          Acum := Acum + #13#10 + Ln;
      end;
    end;
    if Trim(Acum) <> '' then
      ABlocos.Add(Trim(Acum));
  finally
    Linhas.Free;
  end;
end;

function GerarPptxHinoNativo(const ATemplatePath, ANomeHino, AAutor, ALetra,
  ACaminhoSaida: string; out AErro: string): Boolean;
var
  Zip: TZipBuilderNativo;
  Estrofes, LinhasBloco: TStringList;
  NomeFinal, AutorFinal, NowIso: string;
  RelsRoot, CoreXml, AppXml, SlideRel1, SlideRel7: string;
  Slide1Xml, SlideEstrofeXml, SlideFinalXml, ParagrafosXml: string;
  PresRels, SldIdLst, PresXml, CtOverrides, ContentTypesXml: string;
  Bloco, TextoLimpo, CorHex, LnTrim: string;
  TotalSlides, SlideIndex, I, J, BaseExtra: Integer;
  EhCoro: Boolean;
  SysUtc: TSystemTime;
begin
  Result := False;
  AErro := '';
  if not FileExists(ATemplatePath) then
  begin
    AErro := 'Template base nao encontrado: ' + ATemplatePath;
    Exit;
  end;

  NomeFinal := Trim(ANomeHino);
  if NomeFinal = '' then NomeFinal := 'HINO SEM TITULO';
  AutorFinal := Trim(AAutor);
  if AutorFinal = '' then AutorFinal := 'Desconhecido';

  GetSystemTime(SysUtc);
  NowIso := Format('%.4d-%.2d-%.2dT%.2d:%.2d:%.2dZ',
    [SysUtc.wYear, SysUtc.wMonth, SysUtc.wDay, SysUtc.wHour, SysUtc.wMinute, SysUtc.wSecond]);

  Estrofes := TStringList.Create;
  LinhasBloco := TStringList.Create;
  Zip := TZipBuilderNativo.Create;
  try
    if not Zip.CarregarDeArquivo(ATemplatePath) then
    begin
      AErro := 'Nao foi possivel ler a estrutura ZIP do template_hino.pptx.';
      Exit;
    end;

    { Remove quaisquer slides pre-existentes do template para evitar residuos }
    Zip.RemoverPorPrefixo('ppt/slides/slide');
    Zip.RemoverPorPrefixo('ppt/slides/_rels/slide');

    SepararBlocosPorLinhaEmBranco(ALetra, Estrofes);
    TotalSlides := Estrofes.Count + 2;

    RelsRoot :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>' +
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>' +
      '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>' +
      '</Relationships>';
    Zip.DefinirTextoUTF8('_rels/.rels', RelsRoot);

    CoreXml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" ' +
      'xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" ' +
      'xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
      '<dc:title>' + EscapeXmlUTF8(NomeFinal) + '</dc:title>' +
      '<dc:creator>' + EscapeXmlUTF8(AutorFinal) + '</dc:creator>' +
      '<cp:lastModifiedBy>Letras Utility - Somente Crer</cp:lastModifiedBy>' +
      '<cp:revision>1</cp:revision>' +
      '<dcterms:created xsi:type="dcterms:W3CDTF">' + NowIso + '</dcterms:created>' +
      '<dcterms:modified xsi:type="dcterms:W3CDTF">' + NowIso + '</dcterms:modified>' +
      '</cp:coreProperties>';
    Zip.DefinirTextoUTF8('docProps/core.xml', CoreXml);

    AppXml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" ' +
      'xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">' +
      '<Application>Letras Utility - Somente Crer</Application>' +
      '<PresentationFormat>' + AnsiParaUTF8Puro('Apresenta'#231#227'o na tela (16:9)') + '</PresentationFormat>' +
      '<Slides>' + IntToStr(TotalSlides) + '</Slides>' +
      '<Notes>0</Notes><HiddenSlides>0</HiddenSlides><MMClips>0</MMClips><ScaleCrop>false</ScaleCrop>' +
      '<Company>Somente Crer</Company><LinksUpToDate>false</LinksUpToDate><SharedDoc>false</SharedDoc>' +
      '<HyperlinksChanged>false</HyperlinksChanged><AppVersion>15.0000</AppVersion></Properties>';
    Zip.DefinirTextoUTF8('docProps/app.xml', AppXml);

    SlideRel1 :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>' +
      '</Relationships>';

    SlideRel7 :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout7.xml"/>' +
      '</Relationships>';

    Slide1Xml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
      'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
      '<p:cSld><p:spTree>' +
      '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
      '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" y="0"/></a:xfrm></p:grpSpPr>' +
      '<p:sp><p:nvSpPr><p:cNvPr id="5" name="TituloCapa"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>' +
      '<p:spPr><a:xfrm><a:off x="748368" y="4114800"/><a:ext cx="8229600" cy="750000"/></a:xfrm>' +
      '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>' +
      '<p:txBody><a:bodyPr wrap="square" anchor="ctr"><a:spAutoFit/></a:bodyPr><a:lstStyle/>' +
      '<a:p><a:pPr algn="l"><a:defRPr/></a:pPr>' +
      '<a:r><a:rPr lang="pt-BR" sz="2400" b="1" dirty="0">' +
      '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
      '<a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill>' +
      '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
      '</a:rPr><a:t>' + EscapeXmlUTF8(AnsiUpperCase(NomeFinal)) + '</a:t></a:r></a:p>' +
      '<a:p><a:pPr algn="l"><a:defRPr/></a:pPr>' +
      '<a:r><a:rPr lang="pt-BR" sz="1600" b="1" dirty="0">' +
      '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
      '<a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill>' +
      '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
      '</a:rPr><a:t>' + EscapeXmlUTF8('(Autor: ' + AutorFinal + ')') + '</a:t></a:r></a:p>' +
      '</p:txBody></p:sp></p:spTree></p:cSld>' +
      '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
      '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
      'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
      '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
      '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
      '</mc:AlternateContent></p:sld>';
    { Corrige atributo chExt cy="0" identico ao gerar_hino.ps1 }
    Slide1Xml := StringReplace(Slide1Xml, '<a:chExt cx="0" y="0"/>', '<a:chExt cx="0" cy="0"/>', []);
    Zip.DefinirTextoUTF8('ppt/slides/slide1.xml', Slide1Xml);
    Zip.DefinirTextoUTF8('ppt/slides/_rels/slide1.xml.rels', SlideRel1);

    SlideIndex := 2;
    for I := 0 to Estrofes.Count - 1 do
    begin
      Bloco := Trim(Estrofes[I]);
      EhCoro := (Length(Bloco) >= 2) and (Bloco[1] = '*') and (Bloco[Length(Bloco)] = '*');
      if EhCoro then CorHex := 'FFFF00' else CorHex := 'FFFFFF';
      TextoLimpo := Trim(StringReplace(Bloco, '*', '', [rfReplaceAll]));

      LinhasBloco.Text := TextoLimpo;
      ParagrafosXml := '';
      for J := 0 to LinhasBloco.Count - 1 do
      begin
        LnTrim := Trim(LinhasBloco[J]);
        if LnTrim <> '' then
        begin
          ParagrafosXml := ParagrafosXml +
            '<a:p><a:pPr algn="ctr"><a:defRPr/></a:pPr>' +
            '<a:r><a:rPr lang="pt-BR" sz="3200" b="1" dirty="0">' +
            '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
            '<a:solidFill><a:srgbClr val="' + CorHex + '"/></a:solidFill>' +
            '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
            '</a:rPr><a:t>' + EscapeXmlUTF8(AnsiUpperCase(LnTrim)) + '</a:t></a:r></a:p>';
        end;
      end;

      if ParagrafosXml = '' then
        ParagrafosXml := '<a:p><a:pPr algn="ctr"/><a:endParaRPr lang="pt-BR" sz="3200" b="1"/></a:p>';

      SlideEstrofeXml :=
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
        'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
        '<p:cSld><p:spTree>' +
        '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
        '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>' +
        '<p:sp><p:nvSpPr><p:cNvPr id="5" name="LetraEstrofe"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>' +
        '<p:spPr><a:xfrm><a:off x="0" y="4049452"/><a:ext cx="9144000" cy="1077218"/></a:xfrm>' +
        '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>' +
        '<p:txBody><a:bodyPr wrap="square" anchor="ctr"><a:spAutoFit/></a:bodyPr><a:lstStyle/>' +
        ParagrafosXml +
        '</p:txBody></p:sp></p:spTree></p:cSld>' +
        '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
        '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
        'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
        '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
        '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
        '</mc:AlternateContent></p:sld>';

      Zip.DefinirTextoUTF8(Format('ppt/slides/slide%d.xml', [SlideIndex]), SlideEstrofeXml);
      Zip.DefinirTextoUTF8(Format('ppt/slides/_rels/slide%d.xml.rels', [SlideIndex]), SlideRel7);
      Inc(SlideIndex);
    end;

    SlideFinalXml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
      'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
      '<p:cSld><p:spTree>' +
      '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
      '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>' +
      '</p:spTree></p:cSld>' +
      '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
      '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
      'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
      '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
      '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
      '</mc:AlternateContent></p:sld>';
    Zip.DefinirTextoUTF8(Format('ppt/slides/slide%d.xml', [SlideIndex]), SlideFinalXml);
    Zip.DefinirTextoUTF8(Format('ppt/slides/_rels/slide%d.xml.rels', [SlideIndex]), SlideRel7);

    PresRels :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>';
    for I := 1 to TotalSlides do
      PresRels := PresRels + Format(
        '<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide%d.xml"/>',
        [I + 1, I]);
    BaseExtra := TotalSlides + 2;
    PresRels := PresRels +
      Format('<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/presProps" Target="presProps.xml"/>', [BaseExtra]) +
      Format('<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/viewProps" Target="viewProps.xml"/>', [BaseExtra + 1]) +
      Format('<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>', [BaseExtra + 2]) +
      Format('<Relationship Id="rId%d" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/tableStyles" Target="tableStyles.xml"/>', [BaseExtra + 3]) +
      '</Relationships>';
    Zip.DefinirTextoUTF8('ppt/_rels/presentation.xml.rels', PresRels);

    SldIdLst := '';
    for I := 1 to TotalSlides do
      SldIdLst := SldIdLst + Format('<p:sldId id="%d" r:id="rId%d"/>', [255 + I, I + 1]);

    PresXml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
      'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" saveSubsetFonts="1">' +
      '<p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>' +
      '<p:sldIdLst>' + SldIdLst + '</p:sldIdLst>' +
      '<p:sldSz cx="9144000" cy="5143500" type="screen16x9"/>' +
      '<p:notesSz cx="6858000" cy="9144000"/>' +
      '</p:presentation>';
    Zip.DefinirTextoUTF8('ppt/presentation.xml', PresXml);

    CtOverrides := '';
    for I := 1 to TotalSlides do
      CtOverrides := CtOverrides + Format(
        '<Override PartName="/ppt/slides/slide%d.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>',
        [I]);
    for I := 1 to 11 do
      CtOverrides := CtOverrides + Format(
        '<Override PartName="/ppt/slideLayouts/slideLayout%d.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>',
        [I]);

    ContentTypesXml :=
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
      '<Default Extension="png" ContentType="image/png"/>' +
      '<Default Extension="jpeg" ContentType="image/jpeg"/>' +
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
      '<Default Extension="xml" ContentType="application/xml"/>' +
      '<Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>' +
      '<Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>' +
      CtOverrides +
      '<Override PartName="/ppt/presProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presProps+xml"/>' +
      '<Override PartName="/ppt/viewProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.viewProps+xml"/>' +
      '<Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>' +
      '<Override PartName="/ppt/theme/theme2.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>' +
      '<Override PartName="/ppt/tableStyles.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.tableStyles+xml"/>' +
      '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>' +
      '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>' +
      '</Types>';
    Zip.DefinirTextoUTF8('[Content_Types].xml', ContentTypesXml);

    Result := Zip.SalvarEmArquivo(ACaminhoSaida);
    if not Result then
      AErro := 'Falha ao gravar o arquivo .pptx em disco (verifique se nao esta aberto no PowerPoint).';
  finally
    Zip.Free;
    LinhasBloco.Free;
    Estrofes.Free;
  end;
end;

function FormatarLinhaImpressaoHino(const S: string): string;
var
  T: string;
begin
  T := Trim(S);
  if T = '' then
  begin
    Result := '';
    Exit;
  end;
  { Preserva capitalizacao natural caso ja tenha minusculas; se vier CAIXA ALTA do PPTX, humaniza }
  if (T = AnsiUpperCase(T)) and (T <> AnsiLowerCase(T)) then
  begin
    T := AnsiLowerCase(T);
    T[1] := AnsiUpperCase(Copy(T, 1, 1))[1];
  end;
  Result := T;
end;

function ExtrairTagTextoSimples(const AXml, ATagOpen, ATagClose: string): string;
var
  P1, P2: Integer;
begin
  Result := '';
  P1 := Pos(ATagOpen, AXml);
  if P1 <= 0 then Exit;
  Inc(P1, Length(ATagOpen));
  P2 := Pos(ATagClose, Copy(AXml, P1, MaxInt));
  if P2 <= 0 then Exit;
  Result := Copy(AXml, P1, P2 - 1);
end;

function ExtrairBlocosEGerarDocxHinoNativo(const AModeloDocx, ATitulo,
  APptxPath, ATextoFallback, ASaidaDocx: string; ABlocosCodificados: TStrings;
  out AErro: string): Boolean;
type
  TBlocoMem = record
    IsCoro: Boolean;
    Linhas: TStringList;
  end;
var
  SlidesRaw, BlocoAtualLinhas, ParagrafosFB, LinhasFB: TStringList;
  Blocos: array of TBlocoMem;
  TotalReais, I, J, N, PSec1, PSec2: Integer;
  RawS, LimpoS, TituloLimpo, HeaderUtf8, DocUtf8, SectPrUtf8, BodyUtf8, LnEsc: string;
  SlideIsCoro, BlocoAtualIsCoro: Boolean;
  ZipDoc: TZipBuilderNativo;

  procedure FlushBlocoAtual;
  var
    K: Integer;
  begin
    if BlocoAtualLinhas.Count = 0 then Exit;
    N := Length(Blocos);
    SetLength(Blocos, N + 1);
    Blocos[N].IsCoro := BlocoAtualIsCoro;
    Blocos[N].Linhas := TStringList.Create;
    for K := 0 to BlocoAtualLinhas.Count - 1 do
      Blocos[N].Linhas.Add(BlocoAtualLinhas[K]);
    BlocoAtualLinhas.Clear;
  end;

begin
  Result := False;
  AErro := '';
  if ABlocosCodificados <> nil then
    ABlocosCodificados.Clear;

  TituloLimpo := Trim(ATitulo);
  if TituloLimpo = '' then TituloLimpo := 'Hino Sem Titulo';

  SetLength(Blocos, 0);
  SlidesRaw := TStringList.Create;
  BlocoAtualLinhas := TStringList.Create;
  ParagrafosFB := TStringList.Create;
  LinhasFB := TStringList.Create;
  try
    BlocoAtualIsCoro := False;

    { 1. Extrai diretamente em memoria do PPTX via uHinoParser }
    if (APptxPath <> '') and FileExists(APptxPath) and
       ExtrairSlidesTextoDoPPTX(APptxPath, SlidesRaw, TotalReais) then
    begin
      for I := 0 to SlidesRaw.Count - 1 do
      begin
        RawS := Trim(SlidesRaw[I]);
        if RawS = '' then Continue;
        SlideIsCoro := False;
        if Copy(RawS, 1, 3) = '[C]' then
        begin
          SlideIsCoro := True;
          Delete(RawS, 1, 3);
        end
        else if Copy(RawS, 1, 3) = '[N]' then
          Delete(RawS, 1, 3);

        RawS := Trim(StringReplace(RawS, #13#10, ' ', [rfReplaceAll]));
        RawS := Trim(StringReplace(RawS, #10, ' ', [rfReplaceAll]));
        if (Length(RawS) >= 2) and (RawS[1] = '*') and (RawS[Length(RawS)] = '*') then
        begin
          SlideIsCoro := True;
          RawS := Trim(Copy(RawS, 2, Length(RawS) - 2));
        end;
        LimpoS := FormatarLinhaImpressaoHino(DecodeXmlEntitiesAnsi(RawS));
        if LimpoS = '' then Continue;

        if (BlocoAtualLinhas.Count > 0) and
           ((SlideIsCoro <> BlocoAtualIsCoro) or ((not SlideIsCoro) and (BlocoAtualLinhas.Count >= 4))) then
          FlushBlocoAtual;

        BlocoAtualIsCoro := SlideIsCoro;
        BlocoAtualLinhas.Add(LimpoS);
      end;
      FlushBlocoAtual;
    end;

    { 2. Fallback pela letra do banco de dados caso nao haja PPTX ou esteja vazio }
    if (Length(Blocos) = 0) and (Trim(ATextoFallback) <> '') then
    begin
      SepararBlocosPorLinhaEmBranco(ATextoFallback, ParagrafosFB);
      for I := 0 to ParagrafosFB.Count - 1 do
      begin
        RawS := Trim(ParagrafosFB[I]);
        if RawS = '' then Continue;
        SlideIsCoro := (Length(RawS) >= 2) and (RawS[1] = '*') and (RawS[Length(RawS)] = '*');
        RawS := Trim(StringReplace(RawS, '*', '', [rfReplaceAll]));
        LinhasFB.Text := RawS;
        BlocoAtualIsCoro := SlideIsCoro;
        for J := 0 to LinhasFB.Count - 1 do
        begin
          LimpoS := FormatarLinhaImpressaoHino(LinhasFB[J]);
          if LimpoS <> '' then
            BlocoAtualLinhas.Add(LimpoS);
        end;
        FlushBlocoAtual;
      end;
    end;

    if Length(Blocos) = 0 then
    begin
      AErro := 'Nenhum verso encontrado para o hino.';
      Exit;
    end;

    { 3. Preenche saida em memoria para o preview de TFormImpressaoHino }
    if ABlocosCodificados <> nil then
    begin
      ABlocosCodificados.Add('TITULO=' + TituloLimpo);
      for I := 0 to High(Blocos) do
      begin
        if Blocos[I].IsCoro then
          ABlocosCodificados.Add('[CORO]')
        else
          ABlocosCodificados.Add('[ESTROFE]');
        for J := 0 to Blocos[I].Linhas.Count - 1 do
          ABlocosCodificados.Add(Blocos[I].Linhas[J]);
        ABlocosCodificados.Add('---');
      end;
    end;

    { 4. Gera o arquivo .docx nativamente a partir do Modelo Word se solicitado }
    if (ASaidaDocx <> '') and (AModeloDocx <> '') and FileExists(AModeloDocx) then
    begin
      ZipDoc := TZipBuilderNativo.Create;
      try
        if ZipDoc.CarregarDeArquivo(AModeloDocx) then
        begin
          if ZipDoc.ExtrairBytesEntrada('word/header1.xml', HeaderUtf8) then
          begin
            HeaderUtf8 := StringReplace(HeaderUtf8, '<w:t>Prece Matinal</w:t>',
              '<w:t>' + EscapeXmlUTF8(TituloLimpo) + '</w:t>', [rfReplaceAll]);
            ZipDoc.DefinirTextoUTF8('word/header1.xml', HeaderUtf8);
          end;

          SectPrUtf8 := '';
          if ZipDoc.ExtrairBytesEntrada('word/document.xml', DocUtf8) then
          begin
            PSec1 := Pos('<w:sectPr', DocUtf8);
            PSec2 := Pos('</w:sectPr>', DocUtf8);
            if (PSec1 > 0) and (PSec2 > PSec1) then
              SectPrUtf8 := Copy(DocUtf8, PSec1, (PSec2 - PSec1) + Length('</w:sectPr>'));
          end;

          BodyUtf8 := '';
          for I := 0 to High(Blocos) do
          begin
            for J := 0 to Blocos[I].Linhas.Count - 1 do
            begin
              LnEsc := EscapeXmlUTF8(Blocos[I].Linhas[J]);
              if Blocos[I].IsCoro then
                BodyUtf8 := BodyUtf8 +
                  '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:b/><w:bCs/><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr></w:pPr>' +
                  '<w:r><w:rPr><w:b/><w:bCs/><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr><w:t xml:space="preserve">' + LnEsc + '</w:t></w:r></w:p>'
              else
                BodyUtf8 := BodyUtf8 +
                  '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr></w:pPr>' +
                  '<w:r><w:rPr><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr><w:t xml:space="preserve">' + LnEsc + '</w:t></w:r></w:p>';
            end;
            if I < High(Blocos) then
              BodyUtf8 := BodyUtf8 + '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:sz w:val="36"/></w:rPr></w:pPr></w:p>';
          end;

          DocUtf8 :=
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
            '<w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas" ' +
            'xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
            'xmlns:o="urn:schemas-microsoft.com:office:office" ' +
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
            'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" ' +
            'xmlns:v="urn:schemas-microsoft-com:vml" ' +
            'xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing" ' +
            'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" ' +
            'xmlns:w10="urn:schemas-microsoft-com:office:word" ' +
            'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" ' +
            'xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml" ' +
            'xmlns:w15="http://schemas.microsoft.com/office/word/2012/wordml" ' +
            'xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup" ' +
            'xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk" ' +
            'xmlns:wne="http://schemas.microsoft.com/office/word/2006/wordml" ' +
            'xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape" mc:Ignorable="w14 w15 wp14">' +
            '<w:body>' + BodyUtf8 + SectPrUtf8 + '</w:body></w:document>';
          ZipDoc.DefinirTextoUTF8('word/document.xml', DocUtf8);
          ZipDoc.SalvarEmArquivo(ASaidaDocx);
        end;
      finally
        ZipDoc.Free;
      end;
    end;

    Result := True;
  finally
    for I := 0 to High(Blocos) do
      Blocos[I].Linhas.Free;
    LinhasFB.Free;
    ParagrafosFB.Free;
    BlocoAtualLinhas.Free;
    SlidesRaw.Free;
  end;
end;

function ExtrairAutorELetraDePptxNativo(const ACaminhoPptx: string;
  out AAutor, ALetraComMarcadores: string): Boolean;
type
  TSlideOrd = record
    Num: Integer;
    Idx: Integer;
  end;
var
  FS: TFileStream;
  Entradas: TZipEntryArray;
  Slides: array of TSlideOrd;
  TmpOrd: TSlideOrd;
  I, J, NS: Integer;
  CoreXmlUtf8, SlideXmlUtf8, CreatorUtf8, TxtSlide: string;
  Partes: TStringList;
  IsCoro: Boolean;
begin
  Result := False;
  AAutor := '';
  ALetraComMarcadores := '';
  if not FileExists(ACaminhoPptx) then Exit;

  Partes := TStringList.Create;
  try
    try
      FS := TFileStream.Create(ACaminhoPptx, fmOpenRead or fmShareDenyNone);
      try
        if not ZipListarEntradas(FS, Entradas) then Exit;

        SetLength(Slides, 0);
        for I := 0 to High(Entradas) do
        begin
          if Entradas[I].EntryLow = 'docprops/core.xml' then
          begin
            if ZipExtrairEntrada(FS, Entradas[I], CoreXmlUtf8) then
            begin
              CreatorUtf8 := ExtrairTagTextoSimples(CoreXmlUtf8, '<dc:creator>', '</dc:creator>');
              if CreatorUtf8 <> '' then
                AAutor := Trim(DecodeXmlEntitiesAnsi(UTF8ParaAnsiPuro(CreatorUtf8)));
            end;
          end
          else if Entradas[I].SlideNum > 0 then
          begin
            NS := Length(Slides);
            SetLength(Slides, NS + 1);
            Slides[NS].Num := Entradas[I].SlideNum;
            Slides[NS].Idx := I;
          end;
        end;

        for I := 0 to High(Slides) - 1 do
          for J := I + 1 to High(Slides) do
            if Slides[J].Num < Slides[I].Num then
            begin
              TmpOrd := Slides[I];
              Slides[I] := Slides[J];
              Slides[J] := TmpOrd;
            end;

        for I := 0 to High(Slides) do
        begin
          if ZipExtrairEntrada(FS, Entradas[Slides[I].Idx], SlideXmlUtf8) then
          begin
            { Slide 1 so e ignorado quando for capa de verdade (mesmo criterio do
              apresentador). Muitos hinos nao tem capa e comecam a letra no
              slide 1; pula-lo apagava a primeira frase do indice de busca. }
            if (I = 0) and (Length(Slides) > 1) and EhSlide1RealCapaXML(SlideXmlUtf8) then
              Continue;
            ExtrairTextoECoroDeSlideXML(SlideXmlUtf8, TxtSlide, IsCoro);
            TxtSlide := Trim(StringReplace(TxtSlide, #13#10, ' ', [rfReplaceAll]));
            TxtSlide := Trim(StringReplace(TxtSlide, #10, ' ', [rfReplaceAll]));
            while (TxtSlide <> '') and (TxtSlide[1] = '*') do Delete(TxtSlide, 1, 1);
            while (TxtSlide <> '') and (TxtSlide[Length(TxtSlide)] = '*') do Delete(TxtSlide, Length(TxtSlide), 1);
            TxtSlide := Trim(DecodeXmlEntitiesAnsi(TxtSlide));
            if TxtSlide <> '' then
            begin
              if IsCoro then
                TxtSlide := '*' + TxtSlide + '*';
              Partes.Add(TxtSlide);
            end;
          end;
        end;

        for I := 0 to Partes.Count - 1 do
        begin
          if I = 0 then
            ALetraComMarcadores := Partes[I]
          else
            ALetraComMarcadores := ALetraComMarcadores + #1 + Partes[I];
        end;
        Result := True;
      finally
        FS.Free;
      end;
    except
      Result := False;
    end;
  finally
    Partes.Free;
  end;
end;

function LimparCampoTsv(const S: string; AMaxLen: Integer): string;
var
  I: Integer;
begin
  Result := S;
  for I := 1 to Length(Result) do
    if Result[I] in [#0, #9, #10, #13] then
      Result[I] := ' ';
  Result := Trim(Result);
  if Length(Result) > AMaxLen then
    Result := Trim(Copy(Result, 1, AMaxLen));
end;

procedure ExtrairNumeroETituloDeArquivoHino(const ANomeSemExt: string;
  out ANumero, ATitulo: string);
var
  S, Digs: string;
  I: Integer;
begin
  S := Trim(ANomeSemExt);
  Digs := '';
  I := 1;
  while (I <= Length(S)) and (S[I] in ['0'..'9']) do
  begin
    if Length(Digs) < 4 then
      Digs := Digs + S[I];
    Inc(I);
  end;

  if Digs = '' then
  begin
    if SameText(Copy(S, 1, 4), 'hino') then
    begin
      I := 5;
      while (I <= Length(S)) and (S[I] in [' ', '-']) do Inc(I);
      while (I <= Length(S)) and (S[I] in ['0'..'9']) do
      begin
        if Length(Digs) < 4 then
          Digs := Digs + S[I];
        Inc(I);
      end;
    end;
  end;

  if Digs <> '' then
  begin
    while Length(Digs) < 3 do
      Digs := '0' + Digs;
    ANumero := Digs;
  end
  else
    ANumero := '000';

  ATitulo := S;
  if SameText(Copy(ATitulo, 1, 4), 'hino') then
  begin
    Delete(ATitulo, 1, 4);
    ATitulo := Trim(ATitulo);
    if (ATitulo <> '') and (ATitulo[1] = '-') then
      ATitulo := Trim(Copy(ATitulo, 2, MaxInt));
  end;

  I := 1;
  while (I <= Length(ATitulo)) and (ATitulo[I] in ['0'..'9']) do Inc(I);
  if I > 1 then
  begin
    ATitulo := Trim(Copy(ATitulo, I, MaxInt));
    if (ATitulo <> '') and (ATitulo[1] = '-') then
      ATitulo := Trim(Copy(ATitulo, 2, MaxInt));
  end;

  if SameText(Copy(ATitulo, 1, 4), 'hino') then
  begin
    Delete(ATitulo, 1, 4);
    ATitulo := Trim(ATitulo);
    if (ATitulo <> '') and (ATitulo[1] = '-') then
      ATitulo := Trim(Copy(ATitulo, 2, MaxInt));
  end;

  if ATitulo = '' then
    ATitulo := S;
end;

function EscanearHinosIncrementalNativo(const APastaRaiz: string;
  const AExistentes: THinoScanSnapArray; ALinhasOut: TStrings;
  out AQtdTotal, AQtdCacheHit, AQtdLidosDisco: Integer;
  out AErro: string): Boolean;
var
  RaizLimpa: string;
  MapExist: TStringList;
  Arquivos: TStringList;
  I, IdxMap, MTimeArq, TamArq: Integer;
  FullPath, RelPath, PastaDir, NomeSemExt, Numero, Titulo, Autor, LetraRaw: string;

  procedure ColetarPptxRecursivo(const ADir: string);
  var
    SR: TSearchRec;
    Sub: string;
  begin
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.*', faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Name = '.') or (SR.Name = '..') then Continue;
          if (SR.Attr and faDirectory) <> 0 then
          begin
            ColetarPptxRecursivo(IncludeTrailingPathDelimiter(ADir) + SR.Name);
          end
          else if SameText(ExtractFileExt(SR.Name), '.pptx') and (Copy(SR.Name, 1, 2) <> '~$') then
          begin
            Sub := IncludeTrailingPathDelimiter(ADir) + SR.Name;
            Arquivos.Add(Sub + '|' + IntToStr(SR.Time) + '|' + IntToStr(SR.Size));
          end;
        until FindNext(SR) <> 0;
      finally
        SysUtils.FindClose(SR);
      end;
    end;
  end;

  procedure SplitArqMeta(const AItem: string; out APath: string; out AMTime, ASize: Integer);
  var
    P1, P2: Integer;
    Resto: string;
  begin
    P1 := Pos('|', AItem);
    APath := Copy(AItem, 1, P1 - 1);
    Resto := Copy(AItem, P1 + 1, MaxInt);
    P2 := Pos('|', Resto);
    AMTime := StrToIntDef(Copy(Resto, 1, P2 - 1), 0);
    ASize := StrToIntDef(Copy(Resto, P2 + 1, MaxInt), 0);
  end;

begin
  Result := False;
  AErro := '';
  AQtdTotal := 0;
  AQtdCacheHit := 0;
  AQtdLidosDisco := 0;
  if ALinhasOut <> nil then ALinhasOut.Clear;

  RaizLimpa := ExcludeTrailingPathDelimiter(ExpandFileName(Trim(APastaRaiz)));
  if (RaizLimpa = '') or (not DirectoryExists(RaizLimpa)) then
  begin
    AErro := 'Pasta de hinos inexistente: ' + RaizLimpa;
    Exit;
  end;

  MapExist := TStringList.Create;
  Arquivos := TStringList.Create;
  try
    MapExist.Sorted := True;
    MapExist.Duplicates := dupIgnore;
    MapExist.CaseSensitive := False;
    for I := 0 to High(AExistentes) do
      if AExistentes[I].CamKey <> '' then
        MapExist.AddObject(AExistentes[I].CamKey, TObject(I));

    Arquivos.CaseSensitive := False;
    ColetarPptxRecursivo(RaizLimpa);
    Arquivos.Sort;

    for I := 0 to Arquivos.Count - 1 do
    begin
      SplitArqMeta(Arquivos[I], FullPath, MTimeArq, TamArq);
      RelPath := Copy(FullPath, Length(RaizLimpa) + 2, MaxInt);
      PastaDir := ExtractFileDir(RelPath);
      if PastaDir = '' then PastaDir := 'Geral';

      { Caminho ultra-rapido incremental: arquivo nao mudou mtime nem tamanho em bytes }
      if (MTimeArq <> 0) and (TamArq > 0) and
         MapExist.Find(UpperCase(RelPath), IdxMap) then
      begin
        IdxMap := Integer(MapExist.Objects[IdxMap]);
        if (AExistentes[IdxMap].MTimeInt = MTimeArq) and
           (AExistentes[IdxMap].TamanhoInt = TamArq) and
           (AExistentes[IdxMap].Letra <> '') then
        begin
          LetraRaw := StringReplace(AExistentes[IdxMap].Letra, #13#10, #1, [rfReplaceAll]);
          LetraRaw := StringReplace(LetraRaw, #10, #1, [rfReplaceAll]);
          LetraRaw := StringReplace(LetraRaw, #13, ' ', [rfReplaceAll]);
          LetraRaw := StringReplace(LetraRaw, #9, ' ', [rfReplaceAll]);
          ALinhasOut.Add(
            LimparCampoTsv(AExistentes[IdxMap].Numero, 10) + #9 +
            LimparCampoTsv(AExistentes[IdxMap].Titulo, 150) + #9 +
            LimparCampoTsv(AExistentes[IdxMap].Autor, 150) + #9 +
            LimparCampoTsv(PastaDir, 150) + #9 +
            LimparCampoTsv(RelPath, 300) + #9 +
            LetraRaw + #9 +
            IntToStr(MTimeArq) + #9 +
            IntToStr(TamArq)
          );
          Inc(AQtdCacheHit);
          Inc(AQtdTotal);
          Continue;
        end;
      end;

      NomeSemExt := ChangeFileExt(ExtractFileName(FullPath), '');
      ExtrairNumeroETituloDeArquivoHino(NomeSemExt, Numero, Titulo);
      Autor := '';
      LetraRaw := '';
      ExtrairAutorELetraDePptxNativo(FullPath, Autor, LetraRaw);
      if Autor = '' then Autor := 'Desconhecido';
      if Length(LetraRaw) > 8000 then
        LetraRaw := Copy(LetraRaw, 1, 8000);
      LetraRaw := StringReplace(LetraRaw, #9, ' ', [rfReplaceAll]);
      LetraRaw := StringReplace(LetraRaw, #13, ' ', [rfReplaceAll]);
      LetraRaw := StringReplace(LetraRaw, #10, ' ', [rfReplaceAll]);

      ALinhasOut.Add(
        LimparCampoTsv(Numero, 10) + #9 +
        LimparCampoTsv(Titulo, 150) + #9 +
        LimparCampoTsv(Autor, 150) + #9 +
        LimparCampoTsv(PastaDir, 150) + #9 +
        LimparCampoTsv(RelPath, 300) + #9 +
        LetraRaw + #9 +
        IntToStr(MTimeArq) + #9 +
        IntToStr(TamArq)
      );
      Inc(AQtdLidosDisco);
      Inc(AQtdTotal);
    end;

    Result := True;
  finally
    Arquivos.Free;
    MapExist.Free;
  end;
end;

function CompactarArquivoUnicoZip(const AArqOrigem, AZipDestino: string;
  ARemoverOrigemAposSucesso: Boolean): Boolean;
const
  CHUNK_SZ = 65536;
var
  InFS, OutFS: TFileStream;
  ZTemp: TMemoryStream;
  Comp: TCompressionStream;
  Buf: array[0..CHUNK_SZ - 1] of Byte;
  ReadCnt: Integer;
  CRC, UncompSz, CompSz, CDStart, CDSize, DosTimeVal: Cardinal;
  EntryName, TmpZip: string;
  Method: Word;
begin
  Result := False;
  if not FileExists(AArqOrigem) then Exit;

  EntryName := ExtractFileName(AArqOrigem);
  TmpZip := AZipDestino + '.tmp_' + IntToStr(GetCurrentProcessId);
  CRC := $FFFFFFFF;

  InFS := TFileStream.Create(AArqOrigem, fmOpenRead or fmShareDenyNone);
  ZTemp := TMemoryStream.Create;
  try
    UncompSz := Cardinal(InFS.Size);
    DosTimeVal := Cardinal(FileGetDate(InFS.Handle));
    if DosTimeVal = Cardinal(-1) then
      DosTimeVal := Cardinal(DateTimeToFileDate(Now));

    Comp := TCompressionStream.Create(clFastest, ZTemp);
    try
      repeat
        ReadCnt := InFS.Read(Buf[0], CHUNK_SZ);
        if ReadCnt > 0 then
        begin
          CRC := CalcCRC32Bytes(Buf[0], ReadCnt, CRC);
          Comp.WriteBuffer(Buf[0], ReadCnt);
        end;
      until ReadCnt <= 0;
    finally
      Comp.Free;
    end;
    CRC := not CRC;

    if ZTemp.Size > 6 then
    begin
      Method := 8;
      CompSz := Cardinal(ZTemp.Size - 6);
    end
    else
    begin
      Method := 0;
      CompSz := UncompSz;
    end;

    OutFS := TFileStream.Create(TmpZip, fmCreate);
    try
      WriteU32(OutFS, $04034B50);
      WriteU16(OutFS, 20);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, Method);
      WriteU32(OutFS, DosTimeVal);
      WriteU32(OutFS, CRC);
      WriteU32(OutFS, CompSz);
      WriteU32(OutFS, UncompSz);
      WriteU16(OutFS, Length(EntryName));
      WriteU16(OutFS, 0);
      OutFS.WriteBuffer(EntryName[1], Length(EntryName));

      if Method = 8 then
        OutFS.WriteBuffer(Pointer(Integer(ZTemp.Memory) + 2)^, CompSz)
      else if UncompSz > 0 then
      begin
        InFS.Position := 0;
        OutFS.CopyFrom(InFS, UncompSz);
      end;

      CDStart := Cardinal(OutFS.Position);
      WriteU32(OutFS, $02014B50);
      WriteU16(OutFS, 20);
      WriteU16(OutFS, 20);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, Method);
      WriteU32(OutFS, DosTimeVal);
      WriteU32(OutFS, CRC);
      WriteU32(OutFS, CompSz);
      WriteU32(OutFS, UncompSz);
      WriteU16(OutFS, Length(EntryName));
      WriteU16(OutFS, 0);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, 0);
      WriteU32(OutFS, 0);
      WriteU32(OutFS, 0);
      OutFS.WriteBuffer(EntryName[1], Length(EntryName));

      CDSize := Cardinal(OutFS.Position) - CDStart;
      WriteU32(OutFS, $06054B50);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, 0);
      WriteU16(OutFS, 1);
      WriteU16(OutFS, 1);
      WriteU32(OutFS, CDSize);
      WriteU32(OutFS, CDStart);
      WriteU16(OutFS, 0);
    finally
      OutFS.Free;
    end;
  finally
    ZTemp.Free;
    InFS.Free;
  end;

  if FileExists(AZipDestino) then
    SysUtils.DeleteFile(AZipDestino);
  Result := RenameFile(TmpZip, AZipDestino) and FileExists(AZipDestino);
  if Result and ARemoverOrigemAposSucesso then
    SysUtils.DeleteFile(AArqOrigem)
  else if not Result then
    SysUtils.DeleteFile(TmpZip);
end;

end.
