unit uCriptografia;

interface

uses
  Windows, SysUtils;

{ Funcoes de Hashing Criptografico FIPS 180-4 (SHA-256) e PBKDF2-HMAC-SHA256 }
function SHA256String(const AInput: string): string;
function TempoConstanteIgual(const A, B: string): Boolean;
function PBKDF2_SHA256_Hex(const ASenha, ASalt: string; AIteracoes: Integer = 100000): string;

{ Geracao de Salt Criptografico Seguro (via Windows CryptoAPI / CSPRNG) }
function GerarSalt(const ATamanhoBytes: Integer = 16): string;

{ Hashing e Verificacao de Senha com Salt Individual }
function GerarHashSenha(const ASenha: string): string;
function EhHashSenhaValido(const AHashSalvo: string): Boolean;
function VerificarSenha(const ASenhaInformada, AHashSalvo: string): Boolean;

{ Cifra Simetrica Reversivel e DPAPI (CryptProtectData) para Arquivos de Configuracao (.INI) }
function CriptografarTexto(const ATexto, AChave: string): string;
function DescriptografarTexto(const ATextoCifrado, AChave: string): string;
function ProtegerSegredoDPAPI(const ATexto, AEntropia: string): string;
function DesprotegerSegredoDPAPI(const AValor, AEntropia: string): string;
function ProtegerSegredo(const ATexto, AChave: string): string;
function ProtegerSegredoCompacto(const ATexto, AChave: string; AMaxLen: Integer): string;
function DesprotegerSegredo(const AValor, AChave: string): string;

implementation

const
  PROV_RSA_AES             = 24;
  CRYPT_VERIFYCONTEXT      = $F0000000;
  HP_HASHVAL               = 2;
  CALG_SHA_256             = $0000800C;
  CRYPTPROTECT_UI_FORBIDDEN  = $00000001;
  CRYPTPROTECT_LOCAL_MACHINE = $00000004;
  PBKDF2_ITERACOES_PADRAO    = 100000;

type
  PDATABlob = ^TDATABlob;
  TDATABlob = packed record
    cbData: DWORD;
    pbData: PByte;
  end;

  TSha256Bytes = array[0..31] of Byte;
  THmacBlock   = array[0..63] of Byte;

function CryptAcquireContextA(var phProv: THandle; pszContainer: PChar; pszProvider: PChar;
  dwProvType: DWORD; dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptCreateHash(hProv: THandle; Algid: DWORD; hKey: THandle; dwFlags: DWORD;
  var phHash: THandle): BOOL; stdcall; external 'advapi32.dll';

function CryptHashData(hHash: THandle; pbData: PByte; dwDataLen: DWORD; dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptGetHashParam(hHash: THandle; dwParam: DWORD; pbData: PByte; var pdwDataLen: DWORD;
  dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptDestroyHash(hHash: THandle): BOOL; stdcall; external 'advapi32.dll';

function CryptReleaseContext(hProv: THandle; dwFlags: DWORD): BOOL; stdcall; external 'advapi32.dll';

function CryptGenRandom(hProv: THandle; dwLen: DWORD; pbBuffer: PByte): BOOL; stdcall; external 'advapi32.dll';

function CryptProtectData(pDataIn: PDATABlob; szDataDescr: PWideChar;
  pOptionalEntropy: PDATABlob; pvReserved: Pointer; pPromptStruct: Pointer;
  dwFlags: DWORD; pDataOut: PDATABlob): BOOL; stdcall; external 'crypt32.dll';

function CryptUnprotectData(pDataIn: PDATABlob; ppszDataDescr: Pointer;
  pOptionalEntropy: PDATABlob; pvReserved: Pointer; pPromptStruct: Pointer;
  dwFlags: DWORD; pDataOut: PDATABlob): BOOL; stdcall; external 'crypt32.dll';

function TempoConstanteIgual(const A, B: string): Boolean;
var
  I, MaxLen: Integer;
  Diff: Byte;
  Ca, Cb: Byte;
begin
  MaxLen := Length(A);
  if Length(B) > MaxLen then
    MaxLen := Length(B);
  Diff := Byte(Length(A) <> Length(B));
  for I := 1 to MaxLen do
  begin
    if I <= Length(A) then Ca := Byte(A[I]) else Ca := 0;
    if I <= Length(B) then Cb := Byte(B[I]) else Cb := 0;
    Diff := Diff or (Ca xor Cb);
  end;
  Result := (Diff = 0);
end;

function Sha256ComProv(hProv: THandle; Data: PByte; DataLen: DWORD; out Digest: TSha256Bytes): Boolean;
var
  hHash: THandle;
  Len: DWORD;
begin
  Result := False;
  FillChar(Digest, SizeOf(Digest), 0);
  if CryptCreateHash(hProv, CALG_SHA_256, 0, 0, hHash) then
  try
    if (DataLen > 0) and (Data <> nil) then
      if not CryptHashData(hHash, Data, DataLen, 0) then Exit;
    Len := SizeOf(Digest);
    Result := CryptGetHashParam(hHash, HP_HASHVAL, @Digest[0], Len, 0) and (Len = 32);
  finally
    CryptDestroyHash(hHash);
  end;
end;

function EhHexPuro(const S: string): Boolean;
var
  I: Integer;
begin
  Result := Length(S) > 0;
  for I := 1 to Length(S) do
    if not (S[I] in ['0'..'9', 'a'..'f', 'A'..'F']) then
    begin
      Result := False;
      Exit;
    end;
end;

function BytesParaHexUpper(const Buf: PByte; Len: Integer): string;
var
  I: Integer;
  P: PByte;
begin
  Result := '';
  if (Buf = nil) or (Len <= 0) then Exit;
  P := Buf;
  for I := 0 to Len - 1 do
  begin
    Result := Result + IntToHex(P^, 2);
    Inc(P);
  end;
end;

function HexParaBytes(const HexStr: string; Buf: PByte; MaxBytes: Integer): Integer;
var
  I, N, Val: Integer;
  P: PByte;
begin
  Result := 0;
  if (Buf = nil) or (Length(HexStr) = 0) or ((Length(HexStr) mod 2) <> 0) then Exit;
  N := Length(HexStr) div 2;
  if N > MaxBytes then Exit;
  P := Buf;
  for I := 0 to N - 1 do
  begin
    Val := StrToIntDef('$' + Copy(HexStr, 1 + (I * 2), 2), -1);
    if Val < 0 then
    begin
      Result := 0;
      Exit;
    end;
    P^ := Byte(Val);
    Inc(P);
  end;
  Result := N;
end;

function SHA256String(const AInput: string): string;
var
  hProv, hHash: THandle;
  Digest: array[0..31] of Byte;
  Len: DWORD;
begin
  Result := '';
  if not CryptAcquireContextA(hProv, nil, nil, PROV_RSA_AES, CRYPT_VERIFYCONTEXT) then
    Exit;
  try
    if CryptCreateHash(hProv, CALG_SHA_256, 0, 0, hHash) then
    try
      if Length(AInput) > 0 then
        CryptHashData(hHash, PByte(PChar(AInput)), Length(AInput), 0);

      Len := SizeOf(Digest);
      if CryptGetHashParam(hHash, HP_HASHVAL, @Digest[0], Len, 0) then
        Result := BytesParaHexUpper(@Digest[0], 32);
    finally
      CryptDestroyHash(hHash);
    end;
  finally
    CryptReleaseContext(hProv, 0);
  end;
end;

procedure PrepararPadsHmac(hProv: THandle; const ASenha: string;
  out AIpadBase, AOpadBase: THmacBlock);
var
  KeyBlock: THmacBlock;
  KeyDigest: TSha256Bytes;
  I, KeyLen: Integer;
begin
  FillChar(KeyBlock, SizeOf(KeyBlock), 0);
  KeyLen := Length(ASenha);
  if KeyLen > 64 then
  begin
    if Sha256ComProv(hProv, PByte(PChar(ASenha)), KeyLen, KeyDigest) then
      Move(KeyDigest[0], KeyBlock[0], 32);
  end
  else if KeyLen > 0 then
    Move(ASenha[1], KeyBlock[0], KeyLen);

  for I := 0 to 63 do
  begin
    AIpadBase[I] := KeyBlock[I] xor $36;
    AOpadBase[I] := KeyBlock[I] xor $5C;
  end;
  FillChar(KeyBlock, SizeOf(KeyBlock), 0);
end;

function HmacSha256ComPads(hProv: THandle; const AIpadBase, AOpadBase: THmacBlock;
  MsgData: PByte; MsgLen: DWORD; out ADigest: TSha256Bytes): Boolean;
var
  InBuf: array of Byte;
  OutBuf: array[0..95] of Byte;
  InnerDigest: TSha256Bytes;
begin
  Result := False;
  SetLength(InBuf, 64 + Integer(MsgLen));
  Move(AIpadBase[0], InBuf[0], 64);
  if (MsgLen > 0) and (MsgData <> nil) then
    Move(MsgData^, InBuf[64], MsgLen);
  if not Sha256ComProv(hProv, @InBuf[0], 64 + MsgLen, InnerDigest) then Exit;

  Move(AOpadBase[0], OutBuf[0], 64);
  Move(InnerDigest[0], OutBuf[64], 32);
  Result := Sha256ComProv(hProv, @OutBuf[0], 96, ADigest);
end;

function PBKDF2_SHA256_Hex(const ASenha, ASalt: string; AIteracoes: Integer): string;
var
  hProv: THandle;
  IpadBase, OpadBase: THmacBlock;
  InBuf96, OutBuf96: array[0..95] of Byte;
  SaltBlock: string;
  U, T, InnerDigest: TSha256Bytes;
  Iter, J: Integer;
begin
  Result := '';
  if (AIteracoes <= 0) or (ASenha = '') then Exit;
  if not CryptAcquireContextA(hProv, nil, nil, PROV_RSA_AES, CRYPT_VERIFYCONTEXT) then
    Exit;
  try
    PrepararPadsHmac(hProv, ASenha, IpadBase, OpadBase);
    // Bloco 1 (dkLen = 32 bytes): U1 = HMAC(Senha, Salt || INT_BE(1))
    SaltBlock := ASalt + #0#0#0#1;
    if not HmacSha256ComPads(hProv, IpadBase, OpadBase, PByte(PChar(SaltBlock)), Length(SaltBlock), U) then
      Exit;
    T := U;

    Move(IpadBase[0], InBuf96[0], 64);
    Move(OpadBase[0], OutBuf96[0], 64);
    for Iter := 2 to AIteracoes do
    begin
      Move(U[0], InBuf96[64], 32);
      if not Sha256ComProv(hProv, @InBuf96[0], 96, InnerDigest) then Exit;
      Move(InnerDigest[0], OutBuf96[64], 32);
      if not Sha256ComProv(hProv, @OutBuf96[0], 96, U) then Exit;
      for J := 0 to 31 do
        T[J] := T[J] xor U[J];
    end;
    Result := BytesParaHexUpper(@T[0], 32);
  finally
    CryptReleaseContext(hProv, 0);
  end;
end;

function GerarSalt(const ATamanhoBytes: Integer): string;
var
  hProv: THandle;
  Buffer: array of Byte;
  I: Integer;
begin
  Result := '';
  if ATamanhoBytes <= 0 then Exit;
  SetLength(Buffer, ATamanhoBytes);

  if CryptAcquireContextA(hProv, nil, nil, PROV_RSA_AES, CRYPT_VERIFYCONTEXT) then
  try
    if CryptGenRandom(hProv, ATamanhoBytes, @Buffer[0]) then
    begin
      for I := 0 to ATamanhoBytes - 1 do
        Result := Result + IntToHex(Buffer[I], 2);
      Exit;
    end;
  finally
    CryptReleaseContext(hProv, 0);
  end;

  // Fallback seguro caso o CSPRNG do Windows esteja inacessivel
  Randomize;
  for I := 1 to ATamanhoBytes do
    Result := Result + IntToHex(Random(256), 2);
end;

function ParseHashPBKDF2(const AHashSalvo: string; out AIteracoes: Integer;
  out ASalt, ADigestHex: string): Boolean;
var
  S, IterStr: string;
  P1, P2, P3: Integer;
begin
  Result := False;
  AIteracoes := 0;
  ASalt := '';
  ADigestHex := '';
  S := Trim(AHashSalvo);
  if Copy(S, 1, 7) <> 'PBKDF2$' then Exit;
  Delete(S, 1, 7);
  P1 := Pos('$', S);
  if P1 <= 1 then Exit;
  IterStr := Copy(S, 1, P1 - 1);
  AIteracoes := StrToIntDef(IterStr, 0);
  if (AIteracoes < 1000) or (AIteracoes > 2000000) then Exit;
  Delete(S, 1, P1);
  P2 := Pos('$', S);
  if P2 <> 33 then Exit;
  ASalt := Copy(S, 1, 32);
  ADigestHex := Copy(S, 34, MaxInt);
  P3 := Length(ADigestHex);
  if (P3 <> 64) or (not EhHexPuro(ASalt)) or (not EhHexPuro(ADigestHex)) then Exit;
  ADigestHex := UpperCase(ADigestHex);
  Result := True;
end;

function GerarHashSenha(const ASenha: string): string;
var
  Salt, DkHex: string;
begin
  Salt := UpperCase(GerarSalt(16)); // 16 bytes = 32 caracteres hexadecimais
  DkHex := PBKDF2_SHA256_Hex(ASenha, Salt, PBKDF2_ITERACOES_PADRAO);
  if DkHex <> '' then
    Result := Format('PBKDF2$%d$%s$%s', [PBKDF2_ITERACOES_PADRAO, Salt, DkHex])
  else
    Result := Salt + ':' + UpperCase(SHA256String(Salt + ASenha));
end;

function EhHashSenhaValido(const AHashSalvo: string): Boolean;
var
  Iter: Integer;
  Salt, Digest: string;
begin
  // Aceita PBKDF2$100000$<SALT32HEX>$<DK64HEX> ou formato legado <SALT32HEX>:<SHA256_64HEX>
  Result := False;
  if ParseHashPBKDF2(AHashSalvo, Iter, Salt, Digest) then
  begin
    Result := True;
    Exit;
  end;
  if (Length(AHashSalvo) = 97) and (AHashSalvo[33] = ':') then
  begin
    Result := EhHexPuro(Copy(AHashSalvo, 1, 32)) and EhHexPuro(Copy(AHashSalvo, 34, 64));
  end;
end;

function VerificarSenha(const ASenhaInformada, AHashSalvo: string): Boolean;
var
  Iter: Integer;
  Salt, HashCalculado, HashArmazenado: string;
begin
  Result := False;
  if Trim(ASenhaInformada) = '' then Exit;

  if ParseHashPBKDF2(AHashSalvo, Iter, Salt, HashArmazenado) then
  begin
    HashCalculado := PBKDF2_SHA256_Hex(ASenhaInformada, Salt, Iter);
    Result := (HashCalculado <> '') and TempoConstanteIgual(UpperCase(HashCalculado), HashArmazenado);
  end
  else if (Length(AHashSalvo) = 97) and (AHashSalvo[33] = ':') and
          EhHexPuro(Copy(AHashSalvo, 1, 32)) and EhHexPuro(Copy(AHashSalvo, 34, 64)) then
  begin
    Salt := Copy(AHashSalvo, 1, 32);
    HashArmazenado := UpperCase(Copy(AHashSalvo, 34, 64));
    HashCalculado  := UpperCase(SHA256String(Salt + ASenhaInformada));
    Result := TempoConstanteIgual(HashCalculado, HashArmazenado);
  end
  else
  begin
    // Compatibilidade com senhas legadas em texto puro
    Result := TempoConstanteIgual(Trim(ASenhaInformada), Trim(AHashSalvo));
  end;
end;

function CriptografarTexto(const ATexto, AChave: string): string;
var
  NonceHex, KeyHash: string;
  I, KeyIdx: Integer;
  B, K: Byte;
begin
  Result := '';
  if ATexto = '' then Exit;

  NonceHex := GerarSalt(4); // 4 bytes = 8 chars hex
  KeyHash := SHA256String(AChave + NonceHex);

  Result := NonceHex;
  KeyIdx := 1;
  for I := 1 to Length(ATexto) do
  begin
    B := Byte(ATexto[I]);
    K := Byte(KeyHash[KeyIdx]);
    Result := Result + IntToHex(B xor K, 2);
    Inc(KeyIdx);
    if KeyIdx > Length(KeyHash) then
      KeyIdx := 1;
  end;
end;

function DescriptografarTexto(const ATextoCifrado, AChave: string): string;
var
  NonceHex, KeyHash, ByteHex: string;
  I, KeyIdx, CipherBytes: Integer;
  B, K: Byte;
begin
  Result := '';
  // Requer no minimo 8 chars de nonce + 2 chars de dados (1 byte)
  if (Length(ATextoCifrado) < 10) or ((Length(ATextoCifrado) mod 2) <> 0) then
    Exit;

  NonceHex := Copy(ATextoCifrado, 1, 8);
  KeyHash  := SHA256String(AChave + NonceHex);

  CipherBytes := (Length(ATextoCifrado) - 8) div 2;
  KeyIdx := 1;
  for I := 0 to CipherBytes - 1 do
  begin
    ByteHex := Copy(ATextoCifrado, 9 + (I * 2), 2);
    B := StrToIntDef('$' + ByteHex, 0);
    K := Byte(KeyHash[KeyIdx]);
    Result := Result + Char(B xor K);
    Inc(KeyIdx);
    if KeyIdx > Length(KeyHash) then
      KeyIdx := 1;
  end;
end;

function ProtegerSegredoDPAPI(const ATexto, AEntropia: string): string;
var
  InBlob, EntBlob, OutBlob: TDATABlob;
  PEnt: PDATABlob;
  Flags: DWORD;
begin
  Result := '';
  if ATexto = '' then Exit;

  InBlob.cbData := Length(ATexto);
  InBlob.pbData := PByte(PChar(ATexto));
  if AEntropia <> '' then
  begin
    EntBlob.cbData := Length(AEntropia);
    EntBlob.pbData := PByte(PChar(AEntropia));
    PEnt := @EntBlob;
  end
  else
    PEnt := nil;

  FillChar(OutBlob, SizeOf(OutBlob), 0);
  Flags := CRYPTPROTECT_LOCAL_MACHINE or CRYPTPROTECT_UI_FORBIDDEN;
  if not CryptProtectData(@InBlob, nil, PEnt, nil, nil, Flags, @OutBlob) then
    CryptProtectData(@InBlob, nil, PEnt, nil, nil, CRYPTPROTECT_UI_FORBIDDEN, @OutBlob);

  if (OutBlob.pbData <> nil) and (OutBlob.cbData > 0) then
  try
    Result := 'DPAPI:' + BytesParaHexUpper(OutBlob.pbData, OutBlob.cbData);
  finally
    LocalFree(HLOCAL(OutBlob.pbData));
  end;
end;

function DesprotegerSegredoDPAPI(const AValor, AEntropia: string): string;
var
  HexPart: string;
  RawBytes: array of Byte;
  NBytes: Integer;
  InBlob, EntBlob, OutBlob: TDATABlob;
  PEnt: PDATABlob;
begin
  Result := '';
  HexPart := Trim(AValor);
  if Copy(HexPart, 1, 6) = 'DPAPI:' then
    Delete(HexPart, 1, 6);
  if (Length(HexPart) = 0) or ((Length(HexPart) mod 2) <> 0) then Exit;

  NBytes := Length(HexPart) div 2;
  SetLength(RawBytes, NBytes);
  if HexParaBytes(HexPart, @RawBytes[0], NBytes) <> NBytes then Exit;

  InBlob.cbData := NBytes;
  InBlob.pbData := @RawBytes[0];
  if AEntropia <> '' then
  begin
    EntBlob.cbData := Length(AEntropia);
    EntBlob.pbData := PByte(PChar(AEntropia));
    PEnt := @EntBlob;
  end
  else
    PEnt := nil;

  FillChar(OutBlob, SizeOf(OutBlob), 0);
  if CryptUnprotectData(@InBlob, nil, PEnt, nil, nil, CRYPTPROTECT_UI_FORBIDDEN, @OutBlob) then
  begin
    if (OutBlob.pbData <> nil) and (OutBlob.cbData > 0) then
    try
      SetLength(Result, OutBlob.cbData);
      Move(OutBlob.pbData^, Result[1], OutBlob.cbData);
    finally
      LocalFree(HLOCAL(OutBlob.pbData));
    end;
  end;
end;

function ProtegerSegredo(const ATexto, AChave: string): string;
var
  S, DpapiStr: string;
begin
  S := Trim(ATexto);
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(S, 1, 6) = 'DPAPI:' then
  begin
    Result := S;
    Exit;
  end;
  if Copy(S, 1, 4) = 'ENC:' then
    S := DescriptografarTexto(Copy(S, 5, MaxInt), AChave);

  DpapiStr := ProtegerSegredoDPAPI(S, AChave);
  if DpapiStr <> '' then
    Result := DpapiStr
  else
    Result := 'ENC:' + CriptografarTexto(S, AChave);
end;

function ProtegerSegredoCompacto(const ATexto, AChave: string; AMaxLen: Integer): string;
var
  S, DpapiStr: string;
begin
  S := Trim(ATexto);
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(S, 1, 6) = 'DPAPI:' then
  begin
    if (AMaxLen <= 0) or (Length(S) <= AMaxLen) then
    begin
      Result := S;
      Exit;
    end;
    S := DesprotegerSegredoDPAPI(S, AChave);
  end
  else if Copy(S, 1, 4) = 'ENC:' then
    S := DescriptografarTexto(Copy(S, 5, MaxInt), AChave);

  DpapiStr := ProtegerSegredoDPAPI(S, AChave);
  if (DpapiStr <> '') and ((AMaxLen <= 0) or (Length(DpapiStr) <= AMaxLen)) then
    Result := DpapiStr
  else
  begin
    Result := 'ENC:' + CriptografarTexto(S, AChave);
    if (AMaxLen > 0) and (Length(Result) > AMaxLen) then
      Result := Copy(Result, 1, AMaxLen);
  end;
end;

function DesprotegerSegredo(const AValor, AChave: string): string;
var
  S: string;
begin
  S := Trim(AValor);
  if S = '' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(S, 1, 6) = 'DPAPI:' then
    Result := DesprotegerSegredoDPAPI(S, AChave)
  else if Copy(S, 1, 4) = 'ENC:' then
    Result := DescriptografarTexto(Copy(S, 5, MaxInt), AChave)
  else
    Result := S;
end;

end.
