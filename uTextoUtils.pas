unit uTextoUtils;

interface

uses
  Windows, SysUtils, Classes;

function RemoverAcentos(const S: string): string;
function NormalizarBusca(const S: string): string;
function LimparNomeArquivoSeguro(const ANome: string): string;

function DecodificarUTF8ParaWide(const S: string): WideString;
function ConverterUTF8ParaAnsi(const S: string): string;
function DecodificarEntidadesXML(const S: string): string;
function RemoverTagsXML(const S: string): string;

implementation

var
  G_MapaAcento: array[Char] of Char;
  G_MapaPronto: Boolean = False;

procedure InicializarMapaAcento;
var
  C: Char;
begin
  if G_MapaPronto then Exit;
  for C := #0 to #255 do
    G_MapaAcento[C] := C;

  // Maiusculas Windows-1252
  G_MapaAcento[#192] := 'A'; // A grave
  G_MapaAcento[#193] := 'A'; // A acute
  G_MapaAcento[#194] := 'A'; // A circumflex
  G_MapaAcento[#195] := 'A'; // A tilde
  G_MapaAcento[#196] := 'A'; // A diaeresis
  G_MapaAcento[#197] := 'A'; // A ring
  G_MapaAcento[#199] := 'C'; // C cedilla
  G_MapaAcento[#200] := 'E'; // E grave
  G_MapaAcento[#201] := 'E'; // E acute
  G_MapaAcento[#202] := 'E'; // E circumflex
  G_MapaAcento[#203] := 'E'; // E diaeresis
  G_MapaAcento[#204] := 'I'; // I grave
  G_MapaAcento[#205] := 'I'; // I acute
  G_MapaAcento[#206] := 'I'; // I circumflex
  G_MapaAcento[#207] := 'I'; // I diaeresis
  G_MapaAcento[#209] := 'N'; // N tilde
  G_MapaAcento[#210] := 'O'; // O grave
  G_MapaAcento[#211] := 'O'; // O acute
  G_MapaAcento[#212] := 'O'; // O circumflex
  G_MapaAcento[#213] := 'O'; // O tilde
  G_MapaAcento[#214] := 'O'; // O diaeresis
  G_MapaAcento[#216] := 'O'; // O slash
  G_MapaAcento[#217] := 'U'; // U grave
  G_MapaAcento[#218] := 'U'; // U acute
  G_MapaAcento[#219] := 'U'; // U circumflex
  G_MapaAcento[#220] := 'U'; // U diaeresis
  G_MapaAcento[#221] := 'Y'; // Y acute
  G_MapaAcento[#138] := 'S'; // S caron
  G_MapaAcento[#142] := 'Z'; // Z caron
  G_MapaAcento[#159] := 'Y'; // Y diaeresis

  // Minusculas Windows-1252
  G_MapaAcento[#224] := 'a';
  G_MapaAcento[#225] := 'a';
  G_MapaAcento[#226] := 'a';
  G_MapaAcento[#227] := 'a';
  G_MapaAcento[#228] := 'a';
  G_MapaAcento[#229] := 'a';
  G_MapaAcento[#231] := 'c';
  G_MapaAcento[#232] := 'e';
  G_MapaAcento[#233] := 'e';
  G_MapaAcento[#234] := 'e';
  G_MapaAcento[#235] := 'e';
  G_MapaAcento[#236] := 'i';
  G_MapaAcento[#237] := 'i';
  G_MapaAcento[#238] := 'i';
  G_MapaAcento[#239] := 'i';
  G_MapaAcento[#241] := 'n';
  G_MapaAcento[#242] := 'o';
  G_MapaAcento[#243] := 'o';
  G_MapaAcento[#244] := 'o';
  G_MapaAcento[#245] := 'o';
  G_MapaAcento[#246] := 'o';
  G_MapaAcento[#248] := 'o';
  G_MapaAcento[#249] := 'u';
  G_MapaAcento[#250] := 'u';
  G_MapaAcento[#251] := 'u';
  G_MapaAcento[#252] := 'u';
  G_MapaAcento[#253] := 'y';
  G_MapaAcento[#255] := 'y';
  G_MapaAcento[#154] := 's';
  G_MapaAcento[#158] := 'z';

  G_MapaPronto := True;
end;

function RemoverAcentos(const S: string): string;
var
  I, L: Integer;
begin
  L := Length(S);
  if L = 0 then
  begin
    Result := '';
    Exit;
  end;
  if not G_MapaPronto then
    InicializarMapaAcento;
  SetLength(Result, L);
  for I := 1 to L do
    Result[I] := G_MapaAcento[S[I]];
end;

function NormalizarBusca(const S: string): string;
begin
  Result := AnsiUpperCase(RemoverAcentos(Trim(S)));
end;

function LimparNomeArquivoSeguro(const ANome: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(ANome) do
  begin
    Ch := ANome[I];
    if Ch in ['\', '/', ':', '*', '?', '"', '<', '>', '|', #0..#31] then
      Result := Result + '_'
    else
      Result := Result + Ch;
  end;
  Result := Trim(Result);
end;

function Cp1252ByteToWideChar(AByte: Byte): WideChar;
var
  Ch: AnsiChar;
  W: WideChar;
begin
  Ch := AnsiChar(AByte);
  if MultiByteToWideChar(1252, 0, @Ch, 1, @W, 1) = 1 then
    Result := W
  else
    Result := WideChar(AByte);
end;

function DecodificarUTF8ParaWide(const S: string): WideString;
var
  I, L, OutLen: Integer;
  B0, B1, B2, B3: Byte;
  CP: Cardinal;
  Buf: array of WideChar;

  procedure EmitWC(W: WideChar);
  begin
    if OutLen >= Length(Buf) then
      SetLength(Buf, Length(Buf) * 2 + 32);
    Buf[OutLen] := W;
    Inc(OutLen);
  end;

begin
  Result := '';
  L := Length(S);
  if L = 0 then Exit;
  SetLength(Buf, L + 16);
  OutLen := 0;
  I := 1;
  while I <= L do
  begin
    B0 := Byte(S[I]);
    if B0 < $80 then
    begin
      EmitWC(WideChar(B0));
      Inc(I);
    end
    else if ((B0 and $E0) = $C0) and (I + 1 <= L) then
    begin
      B1 := Byte(S[I + 1]);
      if ((B1 and $C0) = $80) and (B0 >= $C2) then
      begin
        CP := ((B0 and $1F) shl 6) or (B1 and $3F);
        EmitWC(WideChar(CP));
        Inc(I, 2);
      end
      else
      begin
        EmitWC(Cp1252ByteToWideChar(B0));
        Inc(I);
      end;
    end
    else if ((B0 and $F0) = $E0) and (I + 2 <= L) then
    begin
      B1 := Byte(S[I + 1]);
      B2 := Byte(S[I + 2]);
      if ((B1 and $C0) = $80) and ((B2 and $C0) = $80) and
         not ((B0 = $E0) and (B1 < $A0)) and
         not ((B0 = $ED) and (B1 >= $A0)) then
      begin
        CP := ((B0 and $0F) shl 12) or ((B1 and $3F) shl 6) or (B2 and $3F);
        EmitWC(WideChar(CP));
        Inc(I, 3);
      end
      else
      begin
        EmitWC(Cp1252ByteToWideChar(B0));
        Inc(I);
      end;
    end
    else if ((B0 and $F8) = $F0) and (B0 <= $F4) and (I + 3 <= L) then
    begin
      B1 := Byte(S[I + 1]);
      B2 := Byte(S[I + 2]);
      B3 := Byte(S[I + 3]);
      if ((B1 and $C0) = $80) and ((B2 and $C0) = $80) and ((B3 and $C0) = $80) then
      begin
        CP := ((Cardinal(B0 and $07) shl 18) or (Cardinal(B1 and $3F) shl 12) or
               (Cardinal(B2 and $3F) shl 6) or Cardinal(B3 and $3F));
        if (CP >= $10000) and (CP <= $10FFFF) then
        begin
          CP := CP - $10000;
          EmitWC(WideChar($D800 + (CP shr 10)));
          EmitWC(WideChar($DC00 + (CP and $3FF)));
        end;
        Inc(I, 4);
      end
      else
      begin
        EmitWC(Cp1252ByteToWideChar(B0));
        Inc(I);
      end;
    end
    else
    begin
      EmitWC(Cp1252ByteToWideChar(B0));
      Inc(I);
    end;
  end;

  SetLength(Result, OutLen);
  if OutLen > 0 then
    Move(Buf[0], Result[1], OutLen * SizeOf(WideChar));
end;

function ConverterUTF8ParaAnsi(const S: string): string;
var
  WS: WideString;
  AnsiLen: Integer;
begin
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  WS := DecodificarUTF8ParaWide(S);
  if WS = '' then
  begin
    Result := '';
    Exit;
  end;
  AnsiLen := WideCharToMultiByte(1252, 0, PWideChar(WS), Length(WS), nil, 0, nil, nil);
  if AnsiLen <= 0 then
  begin
    Result := S;
    Exit;
  end;
  SetLength(Result, AnsiLen);
  WideCharToMultiByte(1252, 0, PWideChar(WS), Length(WS), PAnsiChar(Result), AnsiLen, nil, nil);
end;

function CodePointParaAnsiChar(ACode: Integer): string;
var
  WC: WideChar;
  OutBuf: array[0..3] of AnsiChar;
  N: Integer;
begin
  Result := '';
  if (ACode <= 0) or (ACode > $10FFFF) then Exit;
  if ACode = $A0 then
  begin
    Result := ' ';
    Exit;
  end;
  if ACode > $FFFF then
  begin
    Result := ' ';
    Exit;
  end;
  WC := WideChar(ACode);
  N := WideCharToMultiByte(1252, 0, @WC, 1, @OutBuf[0], SizeOf(OutBuf), nil, nil);
  if N > 0 then
  begin
    SetString(Result, PAnsiChar(@OutBuf[0]), N);
  end;
end;

function DecodificarEntidadesXML(const S: string): string;
var
  I, L, Semi, Code: Integer;
  Ent, Repl: string;
begin
  if Pos('&', S) = 0 then
  begin
    Result := S;
    Exit;
  end;
  Result := '';
  I := 1;
  L := Length(S);
  while I <= L do
  begin
    if S[I] = '&' then
    begin
      Semi := I + 1;
      while (Semi <= L) and (Semi - I <= 12) and (S[Semi] <> ';') do
        Inc(Semi);
      if (Semi <= L) and (S[Semi] = ';') then
      begin
        Ent := LowerCase(Copy(S, I + 1, Semi - I - 1));
        Repl := '';
        if Ent = 'amp' then Repl := '&'
        else if Ent = 'lt' then Repl := '<'
        else if Ent = 'gt' then Repl := '>'
        else if Ent = 'quot' then Repl := '"'
        else if Ent = 'apos' then Repl := ''''
        else if Ent = 'nbsp' then Repl := ' '
        else if (Length(Ent) >= 3) and (Ent[1] = '#') and (Ent[2] = 'x') then
        begin
          Code := StrToIntDef('$' + Copy(Ent, 3, MaxInt), -1);
          if Code > 0 then
            Repl := CodePointParaAnsiChar(Code);
        end
        else if (Length(Ent) >= 2) and (Ent[1] = '#') then
        begin
          Code := StrToIntDef(Copy(Ent, 2, MaxInt), -1);
          if Code > 0 then
            Repl := CodePointParaAnsiChar(Code);
        end;

        if Repl <> '' then
        begin
          Result := Result + Repl;
          I := Semi + 1;
          Continue;
        end;
      end;
    end;
    Result := Result + S[I];
    Inc(I);
  end;
end;

function RemoverTagsXML(const S: string): string;
var
  I, L: Integer;
  InTag: Boolean;
begin
  if Pos('<', S) = 0 then
  begin
    Result := S;
    Exit;
  end;
  Result := '';
  InTag := False;
  L := Length(S);
  for I := 1 to L do
  begin
    if S[I] = '<' then
      InTag := True
    else if S[I] = '>' then
      InTag := False
    else if not InTag then
      Result := Result + S[I];
  end;
end;

initialization
  InicializarMapaAcento;

end.
