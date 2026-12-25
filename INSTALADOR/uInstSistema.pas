unit uInstSistema;

{ Conversa com o Windows: o que este computador tem e como mudar. Aqui nada decide sozinho;
  quem altera o computador e o motor (uInstMotor), e so depois do clique em Instalar. }

interface

uses
  Windows, SysUtils, Classes;

{$WARN SYMBOL_PLATFORM OFF}

type
  TRecurso = (reWebView, rePython, reNode, reFfmpeg);
  TRecursos = set of TRecurso;

  { Quem atende na porta do banco de dados }
  TEstadoBanco = (ebLivre, ebFirebird25, ebOutraSenha, ebOutro);

  { Retrato do computador, tirado antes de qualquer mudanca }
  TSituacao = record
    Windows: string;
    WindowsServe: Boolean;
    LivreMB: Integer;
    Tem: TRecursos;
    Banco: TEstadoBanco;
    PastaAtual, VersaoAtual: string;   { instalacao encontrada, ou vazio }
    Incompleta: Boolean;               { ela e uma instalacao nova que parou no meio }
  end;

  TExecuta = function(const ACmd: string; out ASaida: string; AEspera: DWORD): Integer;

{ Roda um programa sem janela. Devolve o codigo de saida, -1 se nem abriu ou -2 se passou do tempo }
function Executa(const ACmd: string; out ASaida: string; AEspera: DWORD): Integer;

var
  { Os testes trocam estes valores para nao encostar no sistema de verdade }
  PastaPadrao: string = 'C:\LetrasUtility';
  PastaFirebird: string = 'C:\Firebird\Firebird_2_5';
  PortaFirebird: Integer = 3050;
  RaizRegistro: HKEY = HKEY_LOCAL_MACHINE;
  PastaAtalho: string = '';            { vazio = Area de Trabalho de todos os usuarios }
  ServicoBanco: string = 'FirebirdServerDefaultInstance';
  ExecutaAdmin: TExecuta = Executa;    { comandos que mudam o Windows ou leem o que eles mudam }

function Sistema64(const AExe: string): string;
function NomeWindows(out AServe: Boolean): string;
function LivreEmMB(const APasta: string): Integer;
function TemRecurso(ARecurso: TRecurso; const APasta: string): Boolean;
function PortaAberta(const AMaquina: string; APorta: Integer; AEspera: Integer): Boolean;
{ Executavel do servico do Firebird, ou vazio quando ele nao esta instalado }
function ServicoFirebird(out ARodando: Boolean): string;
function VersaoArquivo(const AArq: string): string;
function ComparaVersao(const A, B: string): Integer;
function AchaInstalacao: string;
{ Arquivo que existe em APasta enquanto uma instalacao nova nao termina }
function ArquivoIncompleta(const APasta: string): string;
{ Faltou luz, por exemplo, e a instalacao nova desta pasta nao chegou ao fim }
function ParouNoMeio(const APasta: string): Boolean;
{ O que desta pasta esta aberto agora }
procedure AbertosEm(const APasta: string; out APrograma, ACelular: Boolean);
function CriaAtalho(const AArq, AAlvo, AIcone: string): Boolean;
function PastaDoAtalho: string;
function EnderecoIP: string;
{ Abre como a pessoa que esta usando o Windows, e nao como administrador }
procedure AbreComoUsuario(const AAlvo: string);
function LeRegistro(const ANome: string): string;
procedure GravaRegistro(const APasta, AVersao: string);
procedure ApagaRegistro;
function PastaTemp(const ANome: string): string;
function ApagaPasta(const APasta: string): Boolean;
function ErroWindows: string;

implementation

uses
  ActiveX, ComObj, ShlObj, ShellAPI, Registry, TlHelp32, WinSock, WinSvc, Variants;

const
  CHAVE = 'Software\LetrasUtility';

function QueryFullProcessImageNameA(AProc: THandle; AModo: DWORD; ANome: PChar; var ATam: DWORD): BOOL; stdcall; external 'kernel32.dll';
function RtlGetVersion(var AVer: TOSVersionInfoW): Integer; stdcall; external 'ntdll.dll';
function IsWow64Process(AProc: THandle; out AWow: BOOL): BOOL; stdcall; external 'kernel32.dll';

function ErroWindows: string;
begin
  Result := Trim(SysErrorMessage(GetLastError));
end;

function Executa(const ACmd: string; out ASaida: string; AEspera: DWORD): Integer;
var
  SA: TSecurityAttributes;
  Le, Grava, Nulo: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Inicio, Cod: DWORD;
  Cmd: string;
  Acabou: Boolean;

  procedure Colhe;
  var
    Tem, Lidos: DWORD;
    Buf: array[0..4095] of Char;
    S: string;
  begin
    while PeekNamedPipe(Le, nil, 0, nil, @Tem, nil) and (Tem > 0) do
    begin
      if not ReadFile(Le, Buf, SizeOf(Buf), Lidos, nil) or (Lidos = 0) then Break;
      SetString(S, Buf, Lidos);
      ASaida := ASaida + S;
    end;
  end;

begin
  Result := -1;
  ASaida := '';
  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  if not CreatePipe(Le, Grava, @SA, 0) then Exit;
  SetHandleInformation(Le, HANDLE_FLAG_INHERIT, 0);
  Nulo := CreateFile('NUL', GENERIC_READ, FILE_SHARE_READ or FILE_SHARE_WRITE, @SA, OPEN_EXISTING, 0, 0);
  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;
  SI.hStdInput := Nulo;
  SI.hStdOutput := Grava;
  SI.hStdError := Grava;
  Cmd := ACmd;
  UniqueString(Cmd);
  Acabou := CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI);
  if not Acabou then ASaida := ErroWindows;
  CloseHandle(Grava);
  CloseHandle(Nulo);
  if Acabou then
  begin
    Inicio := GetTickCount;
    repeat
      Colhe;
      Acabou := WaitForSingleObject(PI.hProcess, 40) = WAIT_OBJECT_0;
    until Acabou or (GetTickCount - Inicio > AEspera);
    Colhe;
    if Acabou then
    begin
      GetExitCodeProcess(PI.hProcess, Cod);
      Result := Integer(Cod);
    end
    else
    begin
      TerminateProcess(PI.hProcess, 1);
      Result := -2;
    end;
    CloseHandle(PI.hThread);
    CloseHandle(PI.hProcess);
  end;
  CloseHandle(Le);
end;

{ O instalador e de 32 bits; por este caminho ele alcanca os programas de 64 bits do Windows }
function Sistema64(const AExe: string): string;
var
  B: array[0..MAX_PATH] of Char;
begin
  GetWindowsDirectory(B, MAX_PATH);
  Result := IncludeTrailingPathDelimiter(B) + 'Sysnative\' + AExe;
  if not FileExists(Result) then Result := IncludeTrailingPathDelimiter(B) + 'System32\' + AExe;
end;

function NomeWindows(out AServe: Boolean): string;
var
  V: TOSVersionInfoW;
  W: BOOL;
begin
  FillChar(V, SizeOf(V), 0);
  V.dwOSVersionInfoSize := SizeOf(V);
  RtlGetVersion(V);
  W := False;
  IsWow64Process(GetCurrentProcess, W);
  if V.dwMajorVersion < 10 then
  begin
    case V.dwMinorVersion of
      1: Result := 'Windows 7';
      2: Result := 'Windows 8';
      3: Result := 'Windows 8.1';
    else Result := 'Windows antigo';
    end;
  end
  else if V.dwBuildNumber >= 22000 then Result := 'Windows 11'
  else Result := 'Windows 10';
  if W then Result := Result + ' de 64 bits' else Result := Result + ' de 32 bits';
  AServe := W and (V.dwMajorVersion >= 10);
end;

function LivreEmMB(const APasta: string): Integer;
var
  Livre, Total: Int64;
begin
  Result := 0;
  if GetDiskFreeSpaceEx(PChar(IncludeTrailingPathDelimiter(ExtractFileDrive(APasta))), Livre, Total, nil) then
    Result := Livre div (1024 * 1024);
end;

{ Numeros de uma versao "v22.13.1": Parte 0 = 22, 1 = 13... }
function ParteVersao(const S: string; AParte: Integer): Integer;
var
  I, P: Integer;
  N: string;
begin
  I := 1;
  while (I <= Length(S)) and not (S[I] in ['0'..'9']) do Inc(I);
  P := 0;
  N := '';
  while (I <= Length(S)) and (S[I] in ['0'..'9', '.']) do
  begin
    if S[I] = '.' then Inc(P)
    else if P = AParte then N := N + S[I];
    Inc(I);
  end;
  Result := StrToIntDef(N, 0);
end;

function ComparaVersao(const A, B: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to 3 do
    if Result = 0 then Result := ParteVersao(A, I) - ParteVersao(B, I);
end;

function TemWebView: Boolean;
const
  CLIENTE = 'Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';
var
  R: TRegistry;
  I: Integer;
  V: string;
begin
  Result := False;
  R := TRegistry.Create(KEY_READ);
  try
    for I := 0 to 1 do
    begin
      if I = 0 then R.RootKey := HKEY_LOCAL_MACHINE else R.RootKey := HKEY_CURRENT_USER;
      if R.OpenKeyReadOnly(CLIENTE) then
      begin
        if R.ValueExists('pv') then V := R.ReadString('pv') else V := '';
        if (V <> '') and (V <> '0.0.0.0') then Result := True;
        R.CloseKey;
      end;
    end;
  finally
    R.Free;
  end;
end;

function TemRecurso(ARecurso: TRecurso; const APasta: string): Boolean;
var
  S: string;
begin
  Result := False;
  case ARecurso of
    reWebView: Result := TemWebView;
    { So vale se abrir de verdade: o Windows traz um "python.exe" que apenas leva a loja }
    rePython:
      Result := (Executa('python.exe --version', S, 8000) = 0) and (Pos('Python 3.', S) > 0) and (ParteVersao(S, 1) >= 10);
    { O servidor do celular usa o SQLite do proprio Node.js, que existe a partir da 22.13 }
    reNode:
      Result := ((Executa('node.exe --version', S, 8000) = 0) or
        (Executa('"C:\Program Files\nodejs\node.exe" --version', S, 8000) = 0)) and
        (ParteVersao(S, 0) * 100 + ParteVersao(S, 1) >= 2213);
    reFfmpeg:
      Result := FileExists('C:\ffmpeg\bin\ffmpeg.exe') or
        ((APasta <> '') and (FileExists(APasta + '\bin\ffmpeg.exe') or FileExists(APasta + '\ffmpeg.exe')));
  end;
end;

function PortaAberta(const AMaquina: string; APorta: Integer; AEspera: Integer): Boolean;
var
  D: TWSAData;
  S: TSocket;
  A: TSockAddrIn;
  H: PHostEnt;
  U: Integer;
  F, E: TFDSet;
  T: TTimeVal;
begin
  Result := False;
  if WSAStartup($0101, D) <> 0 then Exit;
  try
    FillChar(A, SizeOf(A), 0);
    A.sin_family := AF_INET;
    A.sin_port := htons(APorta);
    A.sin_addr.S_addr := inet_addr(PChar(AMaquina));
    if A.sin_addr.S_addr = Integer(INADDR_NONE) then
    begin
      H := gethostbyname(PChar(AMaquina));
      if H = nil then Exit;
      A.sin_addr := PInAddr(H^.h_addr_list^)^;
    end;
    S := socket(AF_INET, SOCK_STREAM, 0);
    if S = INVALID_SOCKET then Exit;
    try
      U := 1;
      ioctlsocket(S, FIONBIO, U);
      connect(S, A, SizeOf(A));
      FD_ZERO(F);
      FD_SET(S, F);
      E := F;
      T.tv_sec := AEspera div 1000;
      T.tv_usec := (AEspera mod 1000) * 1000;
      Result := (select(0, nil, @F, @E, @T) > 0) and FD_ISSET(S, F);
    finally
      closesocket(S);
    end;
  finally
    WSACleanup;
  end;
end;

function ServicoFirebird(out ARodando: Boolean): string;
var
  M, S: SC_HANDLE;
  P: PQueryServiceConfig;
  T: DWORD;
  E: TServiceStatus;
  I: Integer;
begin
  Result := '';
  ARodando := False;
  M := OpenSCManager(nil, nil, SC_MANAGER_CONNECT);
  if M = 0 then Exit;
  S := OpenService(M, PChar(ServicoBanco), SERVICE_QUERY_CONFIG or SERVICE_QUERY_STATUS);
  if S <> 0 then
  begin
    T := 0;
    QueryServiceConfig(S, nil, 0, T);
    GetMem(P, T);
    if QueryServiceConfig(S, P, T, T) then Result := P^.lpBinaryPathName;
    FreeMem(P);
    if QueryServiceStatus(S, E) then ARodando := E.dwCurrentState = SERVICE_RUNNING;
    CloseServiceHandle(S);
  end;
  CloseServiceHandle(M);
  { Vem com os parametros: "C:\...\fbserver.exe" -s DefaultInstance }
  I := Pos('.exe', LowerCase(Result));
  if I > 0 then Result := Trim(StringReplace(Copy(Result, 1, I + 3), '"', '', [rfReplaceAll]));
end;

function VersaoArquivo(const AArq: string): string;
var
  T, N: DWORD;
  B: string;
  V: PVSFixedFileInfo;
begin
  Result := '';
  T := GetFileVersionInfoSize(PChar(AArq), N);
  if T = 0 then Exit;
  SetLength(B, T);
  if GetFileVersionInfo(PChar(AArq), 0, T, PChar(B)) and VerQueryValue(PChar(B), '\', Pointer(V), N) then
    Result := Format('%d.%d.%d', [HiWord(V^.dwFileVersionMS), LoWord(V^.dwFileVersionMS), HiWord(V^.dwFileVersionLS)]);
end;

function PastaEspecial(ACodigo: Integer): string;
var
  B: array[0..MAX_PATH] of Char;
begin
  Result := '';
  if SHGetSpecialFolderPath(0, B, ACodigo, False) then Result := B;
end;

function PastaDoAtalho: string;
begin
  Result := PastaAtalho;
  if Result = '' then Result := PastaEspecial($19);   { Area de Trabalho de todos }
end;

function CriaAtalho(const AArq, AAlvo, AIcone: string): Boolean;
var
  L: IShellLink;
begin
  L := CreateComObject(CLSID_ShellLink) as IShellLink;
  L.SetPath(PChar(AAlvo));
  L.SetWorkingDirectory(PChar(ExtractFileDir(AAlvo)));
  if AIcone <> '' then L.SetIconLocation(PChar(AIcone), 0);
  Result := Succeeded((L as IPersistFile).Save(PWideChar(WideString(AArq)), True));
end;

function AlvoDoAtalho(const AArq: string): string;
var
  L: IShellLink;
  B: array[0..MAX_PATH] of Char;
  D: TWin32FindData;
begin
  Result := '';
  if not FileExists(AArq) then Exit;
  try
    L := CreateComObject(CLSID_ShellLink) as IShellLink;
    if Succeeded((L as IPersistFile).Load(PWideChar(WideString(AArq)), STGM_READ)) and
      Succeeded(L.GetPath(B, MAX_PATH, D, 0)) then Result := B;
  except
    Result := '';
  end;
end;

type
  TProcesso = record Id: DWORD; Nome, Caminho: string; end;
  TProcessos = array of TProcesso;

function Processos(const ANome: string): TProcessos;
var
  F: THandle;
  E: TProcessEntry32;
  P: THandle;
  B: array[0..1023] of Char;
  T: DWORD;
begin
  Result := nil;
  F := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if F = INVALID_HANDLE_VALUE then Exit;
  E.dwSize := SizeOf(E);
  if Process32First(F, E) then
    repeat
      if SameText(E.szExeFile, ANome) then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].Id := E.th32ProcessID;
        Result[High(Result)].Nome := E.szExeFile;
        P := OpenProcess($1000, False, E.th32ProcessID);
        if P <> 0 then
        begin
          T := SizeOf(B);
          if QueryFullProcessImageNameA(P, 0, B, T) then Result[High(Result)].Caminho := B;
          CloseHandle(P);
        end;
      end;
    until not Process32Next(F, E);
  CloseHandle(F);
end;

function AchaInstalacao: string;
var
  L: TStringList;
  P: TProcessos;
  I: Integer;
begin
  Result := '';
  L := TStringList.Create;
  try
    L.Add(LeRegistro('Pasta'));
    L.Add(PastaPadrao);
    P := Processos('LetrasUtility.exe');
    for I := 0 to High(P) do L.Add(ExtractFileDir(P[I].Caminho));
    L.Add(ExtractFileDir(AlvoDoAtalho(PastaDoAtalho + '\Letras Utility.lnk')));
    L.Add(ExtractFileDir(AlvoDoAtalho(PastaEspecial(CSIDL_DESKTOPDIRECTORY) + '\Letras Utility.lnk')));
    { Vale tambem a pasta que so tem o banco (o antivirus pode ter tirado o programa). A pasta onde
      o sistema e desenvolvido tem os dois, mas nao e uma instalacao }
    for I := 0 to L.Count - 1 do
      if (L[I] <> '') and (FileExists(L[I] + '\LetrasUtility.exe') or FileExists(L[I] + '\DATA\LETRAS.FDB')) and
        not FileExists(L[I] + '\LetrasUtility.dpr') then
      begin
        Result := ExcludeTrailingPathDelimiter(L[I]);
        Exit;
      end;
  finally
    L.Free;
  end;
end;

function ArquivoIncompleta(const APasta: string): string;
begin
  Result := APasta + '\_instalador\incompleta';
end;

function ParouNoMeio(const APasta: string): Boolean;
begin
  { O registro so e gravado no fim: com ele, a instalacao terminou mesmo que o arquivo tenha sobrado }
  Result := (APasta <> '') and FileExists(ArquivoIncompleta(APasta)) and not SameText(LeRegistro('Pasta'), APasta);
end;

procedure AbertosEm(const APasta: string; out APrograma, ACelular: Boolean);
var
  P: TProcessos;
  I: Integer;
  Pasta: string;
  Lista: OleVariant;
  Enum: IEnumVariant;
  Item: OleVariant;
  N: Cardinal;
begin
  APrograma := False;
  ACelular := False;
  Pasta := LowerCase(IncludeTrailingPathDelimiter(APasta));
  P := Processos('LetrasUtility.exe');
  for I := 0 to High(P) do
    if (P[I].Caminho = '') or (Pos(Pasta, LowerCase(P[I].Caminho)) = 1) then APrograma := True;
  P := Processos('LetrasImgLoader.exe');
  for I := 0 to High(P) do
    if Pos(Pasta, LowerCase(P[I].Caminho)) = 1 then APrograma := True;
  { O Node.js e um programa so para todo o Windows; o da pasta e o que recebeu um arquivo dela }
  if Length(Processos('node.exe')) = 0 then Exit;
  try
    Lista := CreateOleObject('WbemScripting.SWbemLocator');
    Lista := Lista.ConnectServer('.', 'root\cimv2');
    Lista := Lista.ExecQuery('SELECT CommandLine FROM Win32_Process WHERE Name = ''node.exe''', 'WQL', 48);
    Enum := IUnknown(Lista._NewEnum) as IEnumVariant;
    while (Enum.Next(1, Item, N) = S_OK) and (N = 1) do
    begin
      if Pos(Pasta, LowerCase(VarToStr(Item.CommandLine))) > 0 then ACelular := True;
      Item := Unassigned;
    end;
  except
    { Sem esta consulta, vale so o programa: o servidor do celular fecha junto com ele }
  end;
end;

{ Endereco desta maquina na rede: o que o Windows usaria para sair dela. Nada e enviado }
function EnderecoIP: string;
var
  D: TWSAData;
  S: TSocket;
  A: TSockAddrIn;
  T: Integer;
  N: array[0..255] of Char;
  H: PHostEnt;
begin
  Result := '';
  if WSAStartup($0101, D) <> 0 then Exit;
  try
    S := socket(AF_INET, SOCK_DGRAM, 0);
    if S <> INVALID_SOCKET then
    begin
      FillChar(A, SizeOf(A), 0);
      A.sin_family := AF_INET;
      A.sin_port := htons(53);
      A.sin_addr.S_addr := inet_addr('8.8.8.8');
      T := SizeOf(A);
      if (connect(S, A, SizeOf(A)) = 0) and (getsockname(S, A, T) = 0) then Result := inet_ntoa(A.sin_addr);
      closesocket(S);
    end;
    if (Result = '') or (Result = '0.0.0.0') then
    begin
      Result := '';
      if gethostname(N, SizeOf(N)) <> 0 then Exit;
      H := gethostbyname(N);
      if H <> nil then Result := inet_ntoa(PInAddr(H^.h_addr_list^)^);
      if Copy(Result, 1, 4) = '127.' then Result := '';
    end;
  finally
    WSACleanup;
  end;
end;

procedure AbreComoUsuario(const AAlvo: string);
begin
  ShellExecute(0, 'open', 'explorer.exe', PChar('"' + AAlvo + '"'), nil, SW_SHOWNORMAL);
end;

function LeRegistro(const ANome: string): string;
var
  R: TRegistry;
begin
  Result := '';
  R := TRegistry.Create(KEY_READ);
  try
    R.RootKey := RaizRegistro;
    if R.OpenKeyReadOnly(CHAVE) and R.ValueExists(ANome) then Result := R.ReadString(ANome);
  finally
    R.Free;
  end;
end;

procedure GravaRegistro(const APasta, AVersao: string);
var
  R: TRegistry;
begin
  R := TRegistry.Create;
  try
    R.RootKey := RaizRegistro;
    if not R.OpenKey(CHAVE, True) then Exit;
    R.WriteString('Pasta', APasta);
    R.WriteString('Versao', AVersao);
  finally
    R.Free;
  end;
end;

procedure ApagaRegistro;
var
  R: TRegistry;
begin
  R := TRegistry.Create;
  try
    R.RootKey := RaizRegistro;
    R.DeleteKey(CHAVE);
  finally
    R.Free;
  end;
end;

function PastaTemp(const ANome: string): string;
var
  B: array[0..MAX_PATH] of Char;
  I: Integer;
begin
  GetTempPath(MAX_PATH, B);
  I := 0;
  repeat
    Result := Format('%sLetrasUtility_%s_%d_%d', [IncludeTrailingPathDelimiter(B), ANome, GetCurrentProcessId, I]);
    Inc(I);
  until not DirectoryExists(Result);
  ForceDirectories(Result);
end;

{ Apaga a pasta inteira, sem seguir atalhos de pasta (o que esta do outro lado nao e nosso) }
function ApagaPasta(const APasta: string): Boolean;
var
  R: TSearchRec;
  P: string;
begin
  P := IncludeTrailingPathDelimiter(APasta);
  if Length(P) < 4 then
  begin
    Result := False;
    Exit;
  end;
  if FindFirst(P + '*', faAnyFile, R) = 0 then
  try
    repeat
      if (R.Name = '.') or (R.Name = '..') then Continue;
      if (R.Attr and faDirectory) = 0 then
      begin
        if (R.Attr and faReadOnly) <> 0 then FileSetAttr(P + R.Name, 0);
        SysUtils.DeleteFile(P + R.Name);
      end
      else if (R.Attr and $400) <> 0 then RemoveDir(P + R.Name)
      else ApagaPasta(P + R.Name);
    until FindNext(R) <> 0;
  finally
    FindClose(R);
  end;
  Result := RemoveDir(APasta);
end;

end.
