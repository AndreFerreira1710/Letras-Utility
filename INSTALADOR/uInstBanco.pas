unit uInstBanco;

{ O banco de dados visto pelo instalador. Tudo passa pelos programas do proprio Firebird (isql,
  gbak e fbsvcmgr), tirados do pacote para uma pasta temporaria: servem antes mesmo de existir
  Firebird no computador, e o instalador nao precisa de componentes de banco. }

interface

uses
  Windows, SysUtils, Classes, uInstPacote, uInstSistema;

type
  { Resposta do banco do computador principal }
  TBancoRemoto = record
    Respondeu: Boolean;    { a porta do Firebird atende nesse endereco, com ou sem o nosso banco }
    Achou: Boolean;
    Caminho: string;       { onde o arquivo fica, no disco dele }
    Versao: string;
    Release: Integer;
  end;

  TBanco = class
  private
    FPasta: string;
    function Roda(const AExe, AParametros: string; out ASaida: string; AEspera: DWORD): Integer;
  public
    constructor Create(APacote: TPacote);
    destructor Destroy; override;
    procedure Credencial(const AUsuario, ASenha: string);
    { Quem atende na porta do banco, neste computador }
    function Estado: TEstadoBanco;
    { Roda os comandos em ABanco (computador/porta:arquivo). Falso com o motivo em ASaida }
    function Comandos(const ABanco, ASql: string; out ASaida: string; AEspera: DWORD = 30000): Boolean;
    function Copia(const ABanco, AArq: string; out ASaida: string): Boolean;
    function Procura(const AMaquina: string): TBancoRemoto;
  end;

const
  USUARIO_PADRAO = 'SYSDBA';
  SENHA_PADRAO   = 'masterkey';
  APELIDO        = 'LETRAS';      { nome do banco no aliases.conf do computador principal }

{ "computador/porta:arquivo", como o Firebird espera }
function Endereco(const AMaquina, AArq: string): string;
{ Texto entre aspas simples para SQL }
function Aspas(const S: string): string;
{ Valor que veio em uma linha "NOME=valor" }
function Valor(const ASaida, ANome: string): string;
{ Biblioteca do Visual C++ 2005 que o Firebird pede e que o Windows novo nao traz: posta ao lado
  dos programas, vale so para eles. AArq: 'x64' ou 'x86' }
procedure PoeVC80(APacote: TPacote; const AArq, APasta: string);

implementation

function Endereco(const AMaquina, AArq: string): string;
begin
  Result := Format('%s/%d:%s', [AMaquina, PortaFirebird, AArq]);
end;

function Aspas(const S: string): string;
begin
  Result := '''' + StringReplace(S, '''', '''''', [rfReplaceAll]) + '''';
end;

function Valor(const ASaida, ANome: string): string;
var
  P: Integer;
begin
  Result := '';
  P := Pos(ANome + '=', ASaida);
  if P = 0 then Exit;
  Result := Copy(ASaida, P + Length(ANome) + 1, MaxInt);
  P := Pos(#10, Result);
  if P > 0 then Result := Copy(Result, 1, P - 1);
  Result := Trim(Result);
end;

procedure PoeVC80(APacote: TPacote; const AArq, APasta: string);
var
  I: Integer;
  Pre: string;
begin
  Pre := LowerCase(AArq) + '\';
  for I := 0 to APacote.Qtd - 1 do
    if (APacote[I].Destino = 'V') and (Pos(Pre, LowerCase(APacote[I].Nome)) = 1) then
      APacote.Extrai(I, APasta + '\Microsoft.VC80.CRT\' + Copy(APacote[I].Nome, Length(Pre) + 1, MaxInt));
end;

constructor TBanco.Create(APacote: TPacote);
const
  ARQS: array[0..4] of string = ('bin\isql.exe', 'bin\gbak.exe', 'bin\fbsvcmgr.exe', 'bin\fbclient.dll', 'firebird.msg');
var
  I: Integer;
begin
  inherited Create;
  FPasta := PastaTemp('banco');
  for I := 0 to High(ARQS) do
    APacote.Extrai(APacote.Acha('F', ARQS[I]), FPasta + '\' + ExtractFileName(ARQS[I]));
  PoeVC80(APacote, 'x64', FPasta);
  Credencial(USUARIO_PADRAO, SENHA_PADRAO);
end;

destructor TBanco.Destroy;
begin
  if FPasta <> '' then ApagaPasta(FPasta);
  inherited;
end;

{ Pelo ambiente, e nao na linha de comando, onde qualquer programa aberto poderia ler }
procedure TBanco.Credencial(const AUsuario, ASenha: string);
begin
  SetEnvironmentVariable('ISC_USER', PChar(AUsuario));
  SetEnvironmentVariable('ISC_PASSWORD', PChar(ASenha));
end;

function TBanco.Roda(const AExe, AParametros: string; out ASaida: string; AEspera: DWORD): Integer;
begin
  Result := Executa('"' + FPasta + '\' + AExe + '" ' + AParametros, ASaida, AEspera);
end;

function TBanco.Estado: TEstadoBanco;
var
  S, Exe: string;
  Rodando: Boolean;
begin
  if PortaAberta('127.0.0.1', PortaFirebird, 1500) then
  begin
    Roda('fbsvcmgr.exe', Endereco('127.0.0.1', 'service_mgr') + ' info_server_version', S, 40000);
    if Pos('Firebird 2.5', S) > 0 then Result := ebFirebird25
    else if Pos('password', S) > 0 then Result := ebOutraSenha
    else Result := ebOutro;
    Exit;
  end;
  { Instalado e parado: o 2.5 o motor liga; outra versao impediria instalar o servico }
  Exe := ServicoFirebird(Rodando);
  if (Exe = '') or not FileExists(Exe) or (Pos('2.5.', VersaoArquivo(Exe)) = 1) then Result := ebLivre
  else Result := ebOutro;
end;

function TBanco.Comandos(const ABanco, ASql: string; out ASaida: string; AEspera: DWORD): Boolean;
var
  Arq: string;
  L: TStringList;
begin
  Arq := FPasta + '\comandos.sql';
  L := TStringList.Create;
  try
    L.Add('SET BAIL ON;');
    L.Add('SET NAMES WIN1252;');
    L.Add('CONNECT ' + Aspas(ABanco) + ';');
    L.Add('SET HEADING OFF;');
    L.Add(ASql);
    L.Add('COMMIT;');
    L.Add('EXIT;');
    L.SaveToFile(Arq);
    Result := Roda('isql.exe', '-q -i "' + Arq + '"', ASaida, AEspera) = 0;
  finally
    SysUtils.DeleteFile(Arq);
    L.Free;
  end;
end;

function TBanco.Copia(const ABanco, AArq: string; out ASaida: string): Boolean;
begin
  Result := (Roda('gbak.exe', Format('-b -g "%s" "%s"', [ABanco, AArq]), ASaida, 15 * 60 * 1000) = 0) and FileExists(AArq);
end;

{ Procura o banco no computador principal: pelo apelido que este instalador cria la e, nas
  instalacoes antigas, pela pasta padrao }
function TBanco.Procura(const AMaquina: string): TBancoRemoto;
const
  SQL = 'SELECT ''CAMINHO='' || TRIM(MON$DATABASE_NAME) FROM MON$DATABASE;'#13#10 +
    'SELECT FIRST 1 ''RELEASE='' || ULTIMA_RELEASE || ASCII_CHAR(10) || ''VERSAO='' || VERSAO_SISTEMA FROM CONTROLE_VERSAO ORDER BY ULTIMA_RELEASE DESC;';
var
  I: Integer;
  S, Alvo: string;
begin
  Result.Achou := False;
  Result.Release := 0;
  Result.Respondeu := PortaAberta(AMaquina, PortaFirebird, 5000);
  if not Result.Respondeu then Exit;
  for I := 0 to 1 do
  begin
    if I = 0 then Alvo := APELIDO else Alvo := 'C:\LetrasUtility\DATA\LETRAS.FDB';
    if not Comandos(Endereco(AMaquina, Alvo), SQL, S, 20000) then Continue;
    Result.Caminho := Valor(S, 'CAMINHO');
    Result.Versao := Valor(S, 'VERSAO');
    Result.Release := StrToIntDef(Valor(S, 'RELEASE'), 0);
    Result.Achou := Result.Caminho <> '';
    if Result.Achou then Exit;
  end;
end;

end.
