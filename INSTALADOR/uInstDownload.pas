unit uInstDownload;

{ Baixa os programas gratuitos dos recursos extras, sempre do site do fabricante, e so entrega o
  arquivo quando ele e exatamente o esperado (soma SHA-256) ou tem assinatura digital valida. }

interface

uses
  Windows, SysUtils, Classes;

type
  EBaixa = class(Exception);
  TAvancoBaixa = procedure(AFeito, ATotal: Cardinal) of object;

{ ASha256 vazia: em vez da soma, exige a assinatura digital do fabricante. O download para, sem
  erro, quando ACancela^ vira True }
procedure Baixa(const AUrl, AArq, ASha256: string; AAvanco: TAvancoBaixa; ACancela: PBoolean);
function Sha256Arquivo(const AArq: string): string;
function AssinaturaValida(const AArq: string): Boolean;

implementation

uses
  WinInet;

const
  SEM_REDE = 'Sem internet, ou o site n'#227'o respondeu.';

function CryptAcquireContextA(out AProv: THandle; AConteudo, ANome: PChar; ATipo, AOpcoes: DWORD): BOOL; stdcall; external 'advapi32.dll';
function CryptReleaseContext(AProv: THandle; AOpcoes: DWORD): BOOL; stdcall; external 'advapi32.dll';
function CryptCreateHash(AProv: THandle; AAlg: DWORD; AChave: THandle; AOpcoes: DWORD; out AHash: THandle): BOOL; stdcall; external 'advapi32.dll';
function CryptHashData(AHash: THandle; ADados: Pointer; ATam, AOpcoes: DWORD): BOOL; stdcall; external 'advapi32.dll';
function CryptGetHashParam(AHash: THandle; AQual: DWORD; ADados: Pointer; var ATam: DWORD; AOpcoes: DWORD): BOOL; stdcall; external 'advapi32.dll';
function CryptDestroyHash(AHash: THandle): BOOL; stdcall; external 'advapi32.dll';
function WinVerifyTrust(AJanela: HWND; const AAcao: TGUID; ADados: Pointer): Longint; stdcall; external 'wintrust.dll';

function Sha256Arquivo(const AArq: string): string;
var
  P, S: THandle;
  F: TFileStream;
  Buf: array[0..65535] of Byte;
  Res: array[0..31] of Byte;
  N: Integer;
  T: DWORD;
begin
  Result := '';
  if not CryptAcquireContextA(P, nil, nil, 24, $F0000000) then Exit;
  try
    if not CryptCreateHash(P, $800C, 0, 0, S) then Exit;
    try
      F := TFileStream.Create(AArq, fmOpenRead or fmShareDenyWrite);
      try
        repeat
          N := F.Read(Buf, SizeOf(Buf));
          if N > 0 then CryptHashData(S, @Buf, N, 0);
        until N <= 0;
      finally
        F.Free;
      end;
      T := SizeOf(Res);
      if CryptGetHashParam(S, 2, @Res, T, 0) then
        for N := 0 to 31 do Result := Result + IntToHex(Res[N], 2);
    finally
      CryptDestroyHash(S);
    end;
  finally
    CryptReleaseContext(P, 0);
  end;
end;

function AssinaturaValida(const AArq: string): Boolean;
const
  GENERICA: TGUID = '{00AAC56B-CD44-11D0-8CC2-00C04FC295EE}';
type
  TArquivo = record
    Tam: DWORD;
    Caminho: PWideChar;
    Alca: THandle;
    Assunto: PGUID;
  end;
  TDados = record
    Tam: DWORD;
    Regra, Sip: Pointer;
    Tela, Revogacao, Escolha: DWORD;
    Arquivo: ^TArquivo;
    Acao: DWORD;
    Estado: THandle;
    Url: PWideChar;
    Opcoes, Contexto: DWORD;
    Config: Pointer;
  end;
var
  A: TArquivo;
  D: TDados;
  W: WideString;
begin
  W := AArq;
  FillChar(A, SizeOf(A), 0);
  A.Tam := SizeOf(A);
  A.Caminho := PWideChar(W);
  FillChar(D, SizeOf(D), 0);
  D.Tam := SizeOf(D);
  D.Tela := 2;       { sem janela }
  D.Escolha := 1;    { um arquivo }
  D.Arquivo := @A;
  D.Acao := 1;
  Result := WinVerifyTrust(INVALID_HANDLE_VALUE, GENERICA, @D) = 0;
  D.Acao := 2;       { solta o que a conferencia prendeu }
  WinVerifyTrust(INVALID_HANDLE_VALUE, GENERICA, @D);
end;

procedure Baixa(const AUrl, AArq, ASha256: string; AAvanco: TAvancoBaixa; ACancela: PBoolean);
var
  Net, Url: HINTERNET;
  F: TFileStream;
  Buf: array[0..65535] of Byte;
  Lidos, Feito, Total, T, N, Tempo: DWORD;
begin
  Feito := 0;
  Total := 0;
  Net := InternetOpen('LetrasUtility-Instalador', INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if Net = nil then raise EBaixa.Create(SEM_REDE);
  try
    Tempo := 30000;
    InternetSetOption(Net, INTERNET_OPTION_CONNECT_TIMEOUT, @Tempo, 4);
    InternetSetOption(Net, INTERNET_OPTION_RECEIVE_TIMEOUT, @Tempo, 4);
    Url := InternetOpenUrl(Net, PChar(AUrl), nil, 0, INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE or INTERNET_FLAG_NO_UI, 0);
    if Url = nil then raise EBaixa.Create(SEM_REDE);
    try
      T := 4;
      N := 0;
      Lidos := 0;
      if not HttpQueryInfo(Url, HTTP_QUERY_STATUS_CODE or HTTP_QUERY_FLAG_NUMBER, @Lidos, T, N) or (Lidos <> 200) then
        raise EBaixa.CreateFmt('O site respondeu com o erro %d.', [Lidos]);
      T := 4;
      N := 0;
      HttpQueryInfo(Url, HTTP_QUERY_CONTENT_LENGTH or HTTP_QUERY_FLAG_NUMBER, @Total, T, N);
      F := TFileStream.Create(AArq, fmCreate);
      try
        repeat
          if ACancela^ then Exit;
          if not InternetReadFile(Url, @Buf, SizeOf(Buf), Lidos) then raise EBaixa.Create('A internet caiu durante o download.');
          if Lidos > 0 then F.WriteBuffer(Buf, Lidos);
          Inc(Feito, Lidos);
          if Assigned(AAvanco) then AAvanco(Feito, Total);
        until Lidos = 0;
      finally
        F.Free;
      end;
    finally
      InternetCloseHandle(Url);
    end;
  finally
    InternetCloseHandle(Net);
  end;
  if (Total > 0) and (Feito < Total) then raise EBaixa.Create('A internet caiu durante o download.');
  if ASha256 = '' then
  begin
    if not AssinaturaValida(AArq) then raise EBaixa.Create('O arquivo baixado n'#227'o tem a assinatura do fabricante e n'#227'o foi usado.');
  end
  else if not SameText(Sha256Arquivo(AArq), ASha256) then
    raise EBaixa.Create('O arquivo baixado n'#227'o confere com o do fabricante e n'#227'o foi usado.');
end;

end.
