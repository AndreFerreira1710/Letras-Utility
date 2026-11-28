unit uHinoParser;

interface

uses
  Windows, SysUtils, Classes, ZLib, uTextoUtils;

type
  TZipEntryHeaderRec = record
    Name: string;
    EntryLow: string;
    SlideNum: Integer;
    CompMethod: Word;
    CompSize: Cardinal;
    UncompSize: Cardinal;
    LocalHeaderOffset: Cardinal;
  end;

  TZipEntryArray = array of TZipEntryHeaderRec;

function ResolverCaminhoArquivoHino(const ACaminho: string;
  const ARaizHinos: string = ''): string;
function DescompactarDeflateRaw(const ACompBuf: Pointer;
  ACompSize, AUncompSize: Integer; out ASaida: string): Boolean;
function ZipListarEntradas(AStream: TStream; out AEntradas: TZipEntryArray): Boolean;
function ZipExtrairEntrada(AStream: TStream; const AEntry: TZipEntryHeaderRec;
  out ASaida: string): Boolean;

function ExtrairSlideNumDeNomeZip(const AEntryName: string): Integer;
function ExtrairAttrIntXML(const AXml, AAttr: string; ADefault: Integer = 0): Integer;
function EhCorAmarelaCoro(const AXmlUpper: string; out ACorHex: string): Boolean;
procedure ExtrairLinhasDeParagrafoPPTX(const ABlocoP: string; ALinhasOut: TStrings);
function EhSlide1RealCapaXML(const AXmlUTF8: string): Boolean;
procedure ExtrairTextoECoroDeSlideXML(const AXmlUTF8: string;
  out ATextoSlide: string; out AIsCoro: Boolean);
function ExtrairSlidesTextoDoPPTX(const ACaminhoArquivo: string;
  ASlidesTexto: TStringList; out ATotalSlidesReais: Integer;
  const ARaizHinos: string = ''): Boolean;

implementation

function ResolverCaminhoArquivoHino(const ACaminho: string;
  const ARaizHinos: string): string;
var
  P, PWin, Raiz: string;
begin
  Result := '';
  P := Trim(ACaminho);
  if P = '' then Exit;
  PWin := StringReplace(P, '/', '\', [rfReplaceAll]);

  if FileExists(P) then
  begin
    Result := P;
    Exit;
  end;
  if (PWin <> P) and FileExists(PWin) then
  begin
    Result := PWin;
    Exit;
  end;

  Raiz := Trim(ARaizHinos);
  if Raiz <> '' then
  begin
    Raiz := IncludeTrailingPathDelimiter(Raiz);
    if FileExists(Raiz + PWin) then
    begin
      Result := Raiz + PWin;
      Exit;
    end;
  end;

  Raiz := ExtractFilePath(ParamStr(0));
  if (Raiz <> '') and FileExists(Raiz + PWin) then
  begin
    Result := Raiz + PWin;
    Exit;
  end;
end;

function DescompactarDeflateRaw(const ACompBuf: Pointer;
  ACompSize, AUncompSize: Integer; out ASaida: string): Boolean;
var
  InMem: TMemoryStream;
  DecStream: TDecompressionStream;
  ZHeader: array[0..1] of Byte;
  Lidos: Integer;
begin
  Result := False;
  ASaida := '';
  if (ACompBuf = nil) or (ACompSize <= 0) or (AUncompSize <= 0) then Exit;

  InMem := TMemoryStream.Create;
  try
    { Prepend 2-byte zlib header (0x78 0x9C) para compatibilidade com TDecompressionStream do Delphi 7 }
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
        { Ignora erro de checksum Adler-32 no final somente se bytes reais foram lidos }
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

function ExtrairSlideNumDeNomeZip(const AEntryName: string): Integer;
var
  Norm: string;
  P, I: Integer;
  Digs: string;
begin
  Result := 0;
  Norm := LowerCase(StringReplace(AEntryName, '\', '/', [rfReplaceAll]));
  P := Pos('ppt/slides/slide', Norm);
  if P <> 1 then Exit;
  I := 17;
  Digs := '';
  while (I <= Length(Norm)) and (Norm[I] in ['0'..'9']) do
  begin
    Digs := Digs + Norm[I];
    Inc(I);
  end;
  if (Digs <> '') and SameText(Copy(Norm, I, 4), '.xml') and (Length(Norm) = I + 3) then
    Result := StrToIntDef(Digs, 0);
end;

function ZipListarEntradas(AStream: TStream; out AEntradas: TZipEntryArray): Boolean;
var
  FileSize, SearchSize, OffsetEOCD, I, PosCD, Sig: Integer;
  BufTail, BufCD: string;
  CDCount, CDSize, CDOffset: Cardinal;
  CompMethod, NameLen, ExtraLen, CommentLen: Word;
  CompSize, UncompSize, LocalOffset: Cardinal;
  EntryName: string;
  Idx: Integer;
begin
  Result := False;
  SetLength(AEntradas, 0);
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
    CompSize := PCardinal(@BufCD[PosCD + 20])^;
    UncompSize := PCardinal(@BufCD[PosCD + 24])^;
    NameLen := PWord(@BufCD[PosCD + 28])^;
    ExtraLen := PWord(@BufCD[PosCD + 30])^;
    CommentLen := PWord(@BufCD[PosCD + 32])^;
    LocalOffset := PCardinal(@BufCD[PosCD + 42])^;

    if PosCD + 45 + NameLen > Length(BufCD) then Break;
    EntryName := Copy(BufCD, PosCD + 46, NameLen);

    Idx := Length(AEntradas);
    SetLength(AEntradas, Idx + 1);
    AEntradas[Idx].Name := EntryName;
    AEntradas[Idx].EntryLow := LowerCase(StringReplace(EntryName, '\', '/', [rfReplaceAll]));
    AEntradas[Idx].SlideNum := ExtrairSlideNumDeNomeZip(AEntradas[Idx].EntryLow);
    AEntradas[Idx].CompMethod := CompMethod;
    AEntradas[Idx].CompSize := CompSize;
    AEntradas[Idx].UncompSize := UncompSize;
    AEntradas[Idx].LocalHeaderOffset := LocalOffset;

    Inc(PosCD, 46 + NameLen + ExtraLen + CommentLen);
  end;

  Result := Length(AEntradas) > 0;
end;

function ZipExtrairEntrada(AStream: TStream; const AEntry: TZipEntryHeaderRec;
  out ASaida: string): Boolean;
var
  Sig: Integer;
  LocalNameLen, LocalExtraLen: Word;
  DataOffset, FileSize: Int64;
  CompBuf: Pointer;
begin
  Result := False;
  ASaida := '';
  if AStream = nil then Exit;

  FileSize := AStream.Size;
  if (AEntry.LocalHeaderOffset + 30 > Cardinal(FileSize)) then Exit;

  AStream.Position := AEntry.LocalHeaderOffset;
  AStream.ReadBuffer(Sig, 4);
  if Sig <> $04034B50 then Exit;

  AStream.Position := AEntry.LocalHeaderOffset + 26;
  AStream.ReadBuffer(LocalNameLen, 2);
  AStream.ReadBuffer(LocalExtraLen, 2);
  DataOffset := Int64(AEntry.LocalHeaderOffset) + 30 + LocalNameLen + LocalExtraLen;
  if DataOffset + Int64(AEntry.CompSize) > FileSize then Exit;

  if AEntry.UncompSize = 0 then
  begin
    ASaida := '';
    Result := True;
    Exit;
  end;

  AStream.Position := DataOffset;
  if AEntry.CompMethod = 0 then
  begin
    if DataOffset + Int64(AEntry.UncompSize) > FileSize then Exit;
    SetLength(ASaida, AEntry.UncompSize);
    AStream.ReadBuffer(ASaida[1], AEntry.UncompSize);
    Result := True;
  end
  else if (AEntry.CompMethod = 8) and (AEntry.CompSize > 0) then
  begin
    GetMem(CompBuf, AEntry.CompSize);
    try
      AStream.ReadBuffer(CompBuf^, AEntry.CompSize);
      Result := DescompactarDeflateRaw(CompBuf, AEntry.CompSize, AEntry.UncompSize, ASaida);
    finally
      FreeMem(CompBuf);
    end;
  end;
end;

function ExtrairAttrIntXML(const AXml, AAttr: string; ADefault: Integer): Integer;
var
  Padrao, Digs: string;
  P, I: Integer;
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

function EhCorAmarelaCoro(const AXmlUpper: string; out ACorHex: string): Boolean;
const
  C_CORO: array[0..5] of string = ('FFFF00', 'FEE12B', 'FFE500', 'FFD700', 'FFC000', 'FFCC00');
var
  I: Integer;
begin
  Result := False;
  ACorHex := '';
  for I := Low(C_CORO) to High(C_CORO) do
  begin
    if Pos('VAL="' + C_CORO[I] + '"', AXmlUpper) > 0 then
    begin
      Result := True;
      ACorHex := C_CORO[I];
      Exit;
    end;
  end;
end;

procedure ExtrairLinhasDeParagrafoPPTX(const ABlocoP: string; ALinhasOut: TStrings);
var
  Resto, LinhaCur, Trecho: string;
  PBr, PT1, PT2, PFimT, GT: Integer;
begin
  Resto := StringReplace(ABlocoP, '<a:br/>', #13#10'<BR_MARK>', [rfReplaceAll]);
  Resto := StringReplace(Resto, '<a:br ', #13#10'<BR_MARK ', [rfReplaceAll]);

  LinhaCur := '';
  while Resto <> '' do
  begin
    PBr := Pos('<BR_MARK', Resto);
    PT1 := Pos('<a:t>', Resto);
    PT2 := Pos('<a:t ', Resto);
    if (PT2 > 0) and ((PT1 = 0) or (PT2 < PT1)) then
      PT1 := PT2;

    if (PBr > 0) and ((PT1 = 0) or (PBr < PT1)) then
    begin
      LinhaCur := Trim(RemoverTagsXML(DecodificarEntidadesXML(ConverterUTF8ParaAnsi(LinhaCur))));
      if LinhaCur <> '' then
        ALinhasOut.Add(LinhaCur);
      LinhaCur := '';
      GT := Pos('>', Copy(Resto, PBr, MaxInt));
      if GT <= 0 then Break;
      Delete(Resto, 1, PBr + GT - 1);
      Continue;
    end;

    if PT1 = 0 then Break;
    Delete(Resto, 1, PT1 + 3);
    if Resto = '' then Break;
    if Resto[1] = '/' then
    begin
      GT := Pos('>', Resto);
      if GT <= 0 then Break;
      Delete(Resto, 1, GT);
      Continue;
    end;
    if Resto[1] <> '>' then
    begin
      GT := Pos('>', Resto);
      if GT <= 0 then Break;
      Delete(Resto, 1, GT);
    end
    else
      Delete(Resto, 1, 1);

    PFimT := Pos('</a:t>', Resto);
    if PFimT = 0 then Break;

    Trecho := Copy(Resto, 1, PFimT - 1);
    LinhaCur := LinhaCur + Trecho;
    Delete(Resto, 1, PFimT + 5);
  end;

  LinhaCur := Trim(RemoverTagsXML(DecodificarEntidadesXML(ConverterUTF8ParaAnsi(LinhaCur))));
  if LinhaCur <> '' then
    ALinhasOut.Add(LinhaCur);
end;

function EhSlide1RealCapaXML(const AXmlUTF8: string): Boolean;
var
  PosC, P1, P2, PIniP, PFimP, J: Integer;
  Sub, BlocoP, L0, LU: string;
  ParagP: TStringList;
  TemTexto, AllCentered, HasMeta, StartsNum: Boolean;
begin
  Result := False;
  TemTexto := False;
  AllCentered := True;
  HasMeta := False;
  StartsNum := False;

  ParagP := TStringList.Create;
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

      ParagP.Clear;
      ExtrairLinhasDeParagrafoPPTX(BlocoP, ParagP);
      if ParagP.Count = 0 then Continue;

      if not TemTexto then
      begin
        L0 := Trim(ParagP[0]);
        J := 1;
        while (J <= Length(L0)) and (L0[J] in ['0'..'9']) do Inc(J);
        while (J <= Length(L0)) and (L0[J] = ' ') do Inc(J);
        if (J > 1) and (J <= Length(L0)) and ((L0[J] = '-') or (L0[J] = #150)) then
          StartsNum := True;
      end;
      TemTexto := True;

      if Pos('algn="ctr"', BlocoP) = 0 then
        AllCentered := False;

      for J := 0 to ParagP.Count - 1 do
      begin
        LU := UpperCase(Trim(ParagP[J]));
        if (Pos('(AUTOR', LU) > 0) or (Pos('AUTOR:', LU) > 0) or
           (Pos('CANTOR CRIST', LU) > 0) or (Pos('HARPA CRIST', LU) > 0) or
           (Pos('SALMOS E HINOS', LU) > 0) then
          HasMeta := True;
      end;
    end;
  finally
    ParagP.Free;
  end;

  if not TemTexto then
    Result := True
  else if HasMeta or StartsNum then
    Result := True
  else if not AllCentered then
    Result := True
  else
    Result := False;
end;

procedure ExtrairTextoECoroDeSlideXML(const AXmlUTF8: string;
  out ATextoSlide: string; out AIsCoro: Boolean);
var
  PosCursor, P1, P2, PIniP, PFimP: Integer;
  SubXml, BlocoP, BlocoPUpper, CorHex: string;
  LinhasSlide, ParagLinhas: TStringList;
  I: Integer;
begin
  ATextoSlide := '';
  AIsCoro := False;
  if AXmlUTF8 = '' then Exit;

  LinhasSlide := TStringList.Create;
  ParagLinhas := TStringList.Create;
  try
    PosCursor := 1;
    while PosCursor <= Length(AXmlUTF8) do
    begin
      SubXml := Copy(AXmlUTF8, PosCursor, MaxInt);
      P1 := Pos('<a:p>', SubXml);
      P2 := Pos('<a:p ', SubXml);
      if (P1 > 0) and ((P2 = 0) or (P1 < P2)) then
        PIniP := P1
      else
        PIniP := P2;
      if PIniP = 0 then Break;
      PIniP := PosCursor + PIniP - 1;

      PFimP := Pos('</a:p>', Copy(AXmlUTF8, PIniP, MaxInt));
      if PFimP = 0 then Break;
      PFimP := PIniP + PFimP + 5;

      BlocoP := Copy(AXmlUTF8, PIniP, PFimP - PIniP);
      PosCursor := PFimP;

      ParagLinhas.Clear;
      ExtrairLinhasDeParagrafoPPTX(BlocoP, ParagLinhas);
      if ParagLinhas.Count > 0 then
      begin
        BlocoPUpper := UpperCase(BlocoP);
        if EhCorAmarelaCoro(BlocoPUpper, CorHex) then
          AIsCoro := True;
        for I := 0 to ParagLinhas.Count - 1 do
          LinhasSlide.Add(ParagLinhas[I]);
      end;
    end;

    if LinhasSlide.Count > 0 then
    begin
      ATextoSlide := Trim(StringReplace(LinhasSlide.Text, #13#10, ' ', [rfReplaceAll]));
      if (Length(ATextoSlide) >= 2) and (ATextoSlide[1] = '*') and
         (ATextoSlide[Length(ATextoSlide)] = '*') then
      begin
        AIsCoro := True;
        ATextoSlide := Trim(Copy(ATextoSlide, 2, Length(ATextoSlide) - 2));
      end;
    end;
  finally
    ParagLinhas.Free;
    LinhasSlide.Free;
  end;
end;

function ExtrairSlidesTextoDoPPTX(const ACaminhoArquivo: string;
  ASlidesTexto: TStringList; out ATotalSlidesReais: Integer;
  const ARaizHinos: string): Boolean;
var
  CaminhoFinal, XmlUTF8, TextoSlide: string;
  FS: TFileStream;
  AllEntries, SlideEntries: TZipEntryArray;
  TmpRec: TZipEntryHeaderRec;
  I, J: Integer;
  EhCoro: Boolean;
begin
  Result := False;
  ATotalSlidesReais := 0;
  if ASlidesTexto = nil then Exit;
  ASlidesTexto.Clear;

  CaminhoFinal := ResolverCaminhoArquivoHino(ACaminhoArquivo, ARaizHinos);
  if (CaminhoFinal = '') or (not FileExists(CaminhoFinal)) then Exit;

  try
    FS := TFileStream.Create(CaminhoFinal, fmOpenRead or fmShareDenyNone);
    try
      if not ZipListarEntradas(FS, AllEntries) then Exit;

      SetLength(SlideEntries, 0);
      for I := 0 to High(AllEntries) do
      begin
        if AllEntries[I].SlideNum > 0 then
        begin
          J := Length(SlideEntries);
          SetLength(SlideEntries, J + 1);
          SlideEntries[J] := AllEntries[I];
        end;
      end;

      if Length(SlideEntries) = 0 then Exit;

      for I := 0 to High(SlideEntries) - 1 do
        for J := I + 1 to High(SlideEntries) do
          if SlideEntries[J].SlideNum < SlideEntries[I].SlideNum then
          begin
            TmpRec := SlideEntries[I];
            SlideEntries[I] := SlideEntries[J];
            SlideEntries[J] := TmpRec;
          end;

      ATotalSlidesReais := Length(SlideEntries);

      for I := 0 to High(SlideEntries) do
      begin
        if not ZipExtrairEntrada(FS, SlideEntries[I], XmlUTF8) then Continue;
        { Pula slide 1 se for capa ou titulo do hino }
        if (I = 0) and (Length(SlideEntries) > 1) and EhSlide1RealCapaXML(XmlUTF8) then
          Continue;
        ExtrairTextoECoroDeSlideXML(XmlUTF8, TextoSlide, EhCoro);
        if Trim(TextoSlide) <> '' then
        begin
          if EhCoro then
            ASlidesTexto.AddObject('*' + TextoSlide + '*', TObject(SlideEntries[I].SlideNum))
          else
            ASlidesTexto.AddObject(TextoSlide, TObject(SlideEntries[I].SlideNum));
        end;
      end;

      Result := ASlidesTexto.Count > 0;
    finally
      FS.Free;
    end;
  except
    Result := False;
  end;
end;

end.
