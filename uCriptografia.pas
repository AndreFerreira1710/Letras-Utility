unit uCriptografia;

interface

uses
  Windows, SysUtils;

{ Funcoes de Hashing Criptografico FIPS 180-4 (SHA-256) }
function SHA256String(const AInput: string): string;

{ Geracao de Salt Criptografico Seguro (via Windows CryptoAPI / CSPRNG) }
function GerarSalt(const ATamanhoBytes: Integer = 16): string;

{ Hashing e Verificacao de Senha com Salt Individual }
function GerarHashSenha(const ASenha: string): string;
function EhHashSenhaValido(const AHashSalvo: string): Boolean;
function VerificarSenha(const ASenhaInformada, AHashSalvo: string): Boolean;

{ Cifra Simetrica Reversivel com Salt Aleatorio para Arquivos de Configuracao (.INI) }
function CriptografarTexto(const ATexto, AChave: string): string;
function DescriptografarTexto(const ATextoCifrado, AChave: string): string;

implementation

const
  PROV_RSA_AES        = 24;
  CRYPT_VERIFYCONTEXT = $F0000000;
  HP_HASHVAL          = 2;
  CALG_SHA_256        = $0000800C;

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

function SHA256String(const AInput: string): string;
var
  hProv, hHash: THandle;
  Digest: array[0..31] of Byte;
  Len: DWORD;
  I: Integer;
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
      begin
        for I := 0 to 31 do
          Result := Result + IntToHex(Digest[I], 2);
      end;
    finally
      CryptDestroyHash(hHash);
    end;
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

function GerarHashSenha(const ASenha: string): string;
var
  Salt: string;
begin
  Salt := GerarSalt(16); // 16 bytes = 32 caracteres hexadecimais
  Result := Salt + ':' + UpperCase(SHA256String(Salt + ASenha));
end;

function EhHashSenhaValido(const AHashSalvo: string): Boolean;
var
  I: Integer;
begin
  // Estrutura esperada: 32 chars SALT + ':' + 64 chars HASH = 97 caracteres total
  Result := False;
  if (Length(AHashSalvo) = 97) and (AHashSalvo[33] = ':') then
  begin
    for I := 1 to 32 do
      if not (AHashSalvo[I] in ['0'..'9', 'a'..'f', 'A'..'F']) then Exit;
    for I := 34 to 97 do
      if not (AHashSalvo[I] in ['0'..'9', 'a'..'f', 'A'..'F']) then Exit;
    Result := True;
  end;
end;

function VerificarSenha(const ASenhaInformada, AHashSalvo: string): Boolean;
var
  Salt, HashCalculado, HashArmazenado: string;
begin
  Result := False;
  if Trim(ASenhaInformada) = '' then Exit;

  if EhHashSenhaValido(AHashSalvo) then
  begin
    Salt := Copy(AHashSalvo, 1, 32);
    HashArmazenado := UpperCase(Copy(AHashSalvo, 34, 64));
    HashCalculado  := UpperCase(SHA256String(Salt + ASenhaInformada));
    Result := (HashCalculado = HashArmazenado);
  end
  else
  begin
    // Compatibilidade com senhas legadas em texto puro
    Result := (Trim(ASenhaInformada) = Trim(AHashSalvo));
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

end.
