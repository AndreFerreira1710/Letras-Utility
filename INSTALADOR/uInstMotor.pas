unit uInstMotor;

{ Faz o que as telas pediram: instala, atualiza ou muda a rede e os extras. Roda em segundo plano
  e a janela so le o andamento. Tudo que muda no computador entra antes em uma lista (FDesfazer);
  se algo falhar ou a pessoa cancelar, a lista e percorrida de tras para frente. }

interface

uses
  Windows, SysUtils, Classes, SyncObjs, uInstPacote, uInstSistema, uInstBanco;

type
  TModo = (moPrincipal, moAdicional, moAtualiza, moAjusta);

  { O que a pessoa escolheu nas telas }
  TEscolhas = record
    Modo: TModo;
    DoZero: Boolean;               { guarda a instalacao encontrada com outro nome }
    PastaSistema, PastaHinos: string;
    Servidor, BancoRemoto: string; { computador adicional: onde fica o banco }
    Monitor: Integer;              { a partir de 0, como no Windows }
    Senha: string;
    Celular, Outros: Boolean;
    Extras: TRecursos;
    ChaveGemini: string;
    Atalho: Boolean;
  end;

  TResultado = (rsAndando, rsPronto, rsCancelado, rsErro);
  TMarca = (maFalta, maAtual, maFeita, maAviso);

  EMotor = class(Exception);
  ECancelado = class(Exception);

  TDownload = record
    Nome, Etapa, Url, Sha, Arquivo, Instala, Remove: string;
    MB: Integer;
  end;

  TMotor = class(TThread)
  private
    FPacote: TPacote;
    FBanco: TBanco;
    FCfg: TEscolhas;
    FSit: TSituacao;
    FTrava: TCriticalSection;
    FEtapas: TStringList;          { nome da etapa; Objects = peso }
    FMarcas: array of TMarca;
    FAtual: Integer;
    FFracao: Double;
    FAgora: string;
    FCancela: Boolean;
    FResultado: TResultado;
    FErro: string;
    FAvisos: TStringList;
    FDesfazer: TStringList;
    FTemp, FGuardados, FCopia, FSobra, FGuardada: string;
    FDesfazendo: Boolean;
    FRecurso: TRecurso;
    FFeitos, FTotal: Int64;
    procedure AoExtrair(ALidos: Cardinal);
    procedure AoBaixar(AFeito, ATotal: Cardinal);
    procedure Etapa(const ANome: string; APeso: Integer);
    procedure Planeja;
    procedure Confere;
    procedure Anota(const AVerbo, A: string; const B: string = '');
    procedure Admin(const ACmd: string; AEspera: DWORD = 60000);
    procedure CriaPasta(const APasta: string);
    function NomeGuardado(const AArq: string): string;
    procedure Guarda(const AArq: string);
    procedure GuardaCopia(const AArq: string);
    procedure PoeArquivo(AIndice: Integer; const ADestino: string);
    procedure PoePacote(ADestino: Char; const APasta: string);
    procedure PoeBiblioteca(const AArq, APasta: string);
    function Preservado(const ANome: string): Boolean;
    procedure GuardaPastaAtual;
    procedure ArquivosDoSistema;
    procedure LigaFirebird;
    procedure Firebird;
    procedure PoeApelido;
    procedure Extra(ARecurso: TRecurso);
    procedure Configura;
    procedure ConfiguraChave;
    procedure ConfiguraCelular;
    procedure Regra(const ANome: string; APorta: Integer; ALiga, ASoLocal: Boolean);
    procedure Rede;
    procedure Atalho;
    procedure CopiaDoBanco;
    procedure Desfaz;
  protected
    procedure Comeca(const AAgora: string);
    procedure Diz(const AAgora: string);
    procedure Avanca(AFracao: Double);
    procedure Termina(AMarca: TMarca = maFeita);
    procedure Execute; override;
  public
    constructor Create(APacote: TPacote; ABanco: TBanco; const ACfg: TEscolhas; const ASit: TSituacao);
    destructor Destroy; override;
    procedure Cancela;
    { Para a janela: andamento de 0 a 1000 e o que esta sendo feito }
    procedure Le(out AAndamento: Integer; out AAgora: string);
    function Marca(AEtapa: Integer): TMarca;
    property Etapas: TStringList read FEtapas;
    property Resultado: TResultado read FResultado;
    property Erro: string read FErro;
    property Avisos: TStringList read FAvisos;
    property Copia: string read FCopia;
    { Do zero: novo nome da pasta da instalacao anterior }
    property Guardada: string read FGuardada;
    { Onde ficou a instalacao anterior, se nao deu para devolver o nome dela }
    property Sobra: string read FSobra;
    property Cancelando: Boolean read FCancela;
  end;

var
  { Enderecos oficiais dos fabricantes; as somas SHA-256 sao as publicadas por eles. A do WebView2
    fica vazia porque o arquivo muda sempre: la vale a assinatura digital da Microsoft }
  DOWNLOADS: array[TRecurso] of TDownload = (
    (Nome: 'Microsoft Edge WebView2'; Etapa: 'Microsoft Edge WebView2';
     Url: 'https://go.microsoft.com/fwlink/p/?LinkId=2124703'; Sha: ''; Arquivo: 'webview2.exe';
     Instala: '"%s" /silent /install'; Remove: ''; MB: 2),
    (Nome: 'Python'; Etapa: 'Python para a pesquisa nas Mensagens';
     Url: 'https://www.python.org/ftp/python/3.13.17/python-3.13.17-amd64.exe';
     Sha: '5da012101ba2e17113a9a1cd901e9ce1441086f2b7ecb5de06ec94163899a190'; Arquivo: 'python.exe';
     Instala: '"%s" /quiet InstallAllUsers=1 PrependPath=1 Include_test=0'; Remove: '"%s" /uninstall /quiet'; MB: 29),
    (Nome: 'Node.js'; Etapa: 'Node.js para o celular e o navegador';
     Url: 'https://nodejs.org/dist/v24.20.0/node-v24.20.0-x64.msi';
     Sha: '28b69132c35ccc033bf8f2a67cd10c9d75ef5822593363309da448f2afff2d8a'; Arquivo: 'node.msi';
     Instala: 'msiexec.exe /i "%s" /qn /norestart'; Remove: 'msiexec.exe /x "%s" /qn /norestart'; MB: 33),
    (Nome: 'FFmpeg'; Etapa: 'FFmpeg para grava'#231#227'o e transmiss'#227'o';
     Url: 'https://github.com/GyanD/codexffmpeg/releases/download/7.1.1/ffmpeg-7.1.1-essentials_build.zip';
     Sha: '04861D3339C5EBE38B56C19A15CF2C0CC97F5DE4FA8910E4D47E5E6404E4A2D4'; Arquivo: 'ffmpeg.zip';
     Instala: ''; Remove: ''; MB: 88));

const
  REGRA_BANCO = 'Firebird 3050';
  REGRA_CELULAR = 'Letras Utility Mobile LAN (3001)';
  AVISO_ATALHO = 'Atalho';   { nome em Avisos; os outros sao os dos extras }

{ A regra do Firewall com este nome existe? }
function TemRegra(const ANome: string): Boolean;
{ Banco usado por esta instalacao; vazio quando ela usa o de outro computador }
function BancoLocal(const APasta: string): string;

implementation

uses
  ActiveX, IniFiles, uCriptografia, uInstDownload;

function SetThreadExecutionState(AEstado: DWORD): DWORD; stdcall; external 'kernel32.dll';

const
  SEGREDO_BANCO = 'LETRAS_DB_SEC_KEY_2026';
  SEGREDO_GEMINI = 'LETRAS_GEMINI_SEC_2026';

function RegraAtual(const ANome: string; out ASoLocal: Boolean): Boolean;
var
  S: string;
begin
  Result := ExecutaAdmin(Sistema64('netsh.exe') + ' advfirewall firewall show rule name="' + ANome + '"', S, 20000) = 0;
  ASoLocal := Result and (Pos('localsubnet', LowerCase(S)) > 0);
end;

function TemRegra(const ANome: string): Boolean;
var
  L: Boolean;
begin
  Result := RegraAtual(ANome, L);
end;

{ Zero quando deu certo; 3010 e 1641 tambem: o Windows so pede para reiniciar depois }
function Codigo(const ACmd: string; AEspera: DWORD; out ASaida: string): Integer;
begin
  Result := ExecutaAdmin(ACmd, ASaida, AEspera);
  if (Result = 3010) or (Result = 1641) then Result := 0;
end;

{ Logo depois de fechar o programa o Windows ainda pode segurar o arquivo por um instante }
function Move(const ADe, APara: string): Boolean;
begin
  Result := MoveFileEx(PChar(ADe), PChar(APara), MOVEFILE_COPY_ALLOWED or MOVEFILE_REPLACE_EXISTING);
end;

function BancoLocal(const APasta: string): string;
var
  I: TIniFile;
  S: string;
begin
  Result := '';
  I := TIniFile.Create(APasta + '\LetrasConfig.ini');
  try
    S := LowerCase(Trim(I.ReadString('DATABASE', 'Server', '127.0.0.1')));
    if (S <> '') and (S <> '127.0.0.1') and (S <> 'localhost') and not SameText(S, GetEnvironmentVariable('COMPUTERNAME')) and
      (S <> EnderecoIP) then Exit;
    Result := I.ReadString('DATABASE', 'Database', 'DATA\LETRAS.FDB');
    if Pos(':', Result) = 0 then Result := APasta + '\' + Result;
    if not FileExists(Result) then Result := '';
  finally
    I.Free;
  end;
end;

{ ------------------------------------------------------------------ Andamento }

constructor TMotor.Create(APacote: TPacote; ABanco: TBanco; const ACfg: TEscolhas; const ASit: TSituacao);
begin
  inherited Create(True);
  FPacote := APacote;
  FBanco := ABanco;
  FCfg := ACfg;
  FSit := ASit;
  FTrava := TCriticalSection.Create;
  FEtapas := TStringList.Create;
  FAvisos := TStringList.Create;
  FDesfazer := TStringList.Create;
  FAtual := -1;
  Planeja;
  SetLength(FMarcas, FEtapas.Count);
end;

destructor TMotor.Destroy;
begin
  inherited;
  FEtapas.Free;
  FAvisos.Free;
  FDesfazer.Free;
  FTrava.Free;
end;

procedure TMotor.Etapa(const ANome: string; APeso: Integer);
begin
  FEtapas.AddObject(ANome, TObject(APeso));
end;

procedure TMotor.Planeja;
var
  R: TRecurso;
begin
  case FCfg.Modo of
    moAtualiza:
      begin
        if BancoLocal(FCfg.PastaSistema) <> '' then Etapa('C'#243'pia do banco de dados', 30);
        Etapa('Arquivos do programa', 60);
        Etapa('Registro da nova vers'#227'o', 5);
        Exit;
      end;
    moPrincipal, moAdicional: Etapa('Arquivos do sistema', 45);
  end;
  if FCfg.Modo = moPrincipal then Etapa('Banco de dados Firebird 2.5', 12);
  for R := Low(TRecurso) to High(TRecurso) do
    if R in FCfg.Extras then Etapa(DOWNLOADS[R].Etapa, 12 + DOWNLOADS[R].MB div 4);
  case FCfg.Modo of
    moPrincipal: Etapa('Pastas, tel'#227'o e senha', 8);
    moAdicional: Etapa('Pastas e tel'#227'o', 5);
    moAjusta: if FCfg.ChaveGemini <> '' then Etapa('Chave do Gemini', 2);
  end;
  if (FCfg.Modo <> moAdicional) or (reNode in FCfg.Extras) then Etapa('Acesso pela rede', 5);
  if FCfg.Atalho then Etapa('Atalho na '#193'rea de Trabalho', 2);
end;

procedure TMotor.Le(out AAndamento: Integer; out AAgora: string);
var
  I, Soma, Total: Integer;
  F: Double;
begin
  FTrava.Enter;
  try
    Soma := 0;
    Total := 0;
    for I := 0 to FEtapas.Count - 1 do
    begin
      Inc(Total, Integer(FEtapas.Objects[I]));
      if FMarcas[I] in [maFeita, maAviso] then Inc(Soma, Integer(FEtapas.Objects[I]));
    end;
    F := Soma;
    if (FAtual >= 0) and (FAtual < FEtapas.Count) and (FMarcas[FAtual] = maAtual) then
      F := F + FFracao * Integer(FEtapas.Objects[FAtual]);
    AAndamento := Trunc(1000 * F / Total);
    if FCancela and not FDesfazendo and (FResultado = rsAndando) then AAgora := 'Cancelando assim que este passo terminar'
    else AAgora := FAgora;
    UniqueString(AAgora);
  finally
    FTrava.Leave;
  end;
end;

function TMotor.Marca(AEtapa: Integer): TMarca;
begin
  Result := FMarcas[AEtapa];
end;

procedure TMotor.Comeca(const AAgora: string);
begin
  Confere;
  FTrava.Enter;
  try
    Inc(FAtual);
    FMarcas[FAtual] := maAtual;
    FFracao := 0;
    FAgora := AAgora;
  finally
    FTrava.Leave;
  end;
end;

procedure TMotor.Diz(const AAgora: string);
begin
  FTrava.Enter;
  FAgora := AAgora;
  FTrava.Leave;
end;

procedure TMotor.Avanca(AFracao: Double);
begin
  FTrava.Enter;
  if AFracao > 1 then AFracao := 1;
  FFracao := AFracao;
  FTrava.Leave;
end;

procedure TMotor.Termina(AMarca: TMarca);
begin
  FTrava.Enter;
  FMarcas[FAtual] := AMarca;
  FTrava.Leave;
end;

procedure TMotor.Cancela;
begin
  FCancela := True;
end;

procedure TMotor.Confere;
begin
  if FCancela then raise ECancelado.Create('');
end;

procedure TMotor.AoExtrair(ALidos: Cardinal);
begin
  Confere;
  if FTotal > 0 then Avanca((FFeitos + ALidos) / FTotal);
end;

procedure TMotor.AoBaixar(AFeito, ATotal: Cardinal);
begin
  if ATotal = 0 then ATotal := DOWNLOADS[FRecurso].MB * 1024 * 1024;
  Avanca(0.75 * AFeito / ATotal);
  Diz(Format('Baixando o %s (%d de %d MB)', [DOWNLOADS[FRecurso].Nome, AFeito div (1024 * 1024), (ATotal + 1024 * 1024 - 1) div (1024 * 1024)]));
end;

{ ------------------------------------------------------------------ Mudar o computador, anotando como voltar }

procedure TMotor.Anota(const AVerbo, A, B: string);
begin
  FDesfazer.Add(AVerbo + #9 + A + #9 + B);
end;

procedure TMotor.Admin(const ACmd: string; AEspera: DWORD);
var
  C: Integer;
  S: string;
begin
  C := Codigo(ACmd, AEspera, S);
  if C = 0 then Exit;
  { Os programas de linha de comando do Windows escrevem com os acentos do DOS }
  UniqueString(S);
  if S <> '' then OemToChar(PChar(S), PChar(S));
  raise EMotor.CreateFmt('Este comando n'#227'o funcionou (c'#243'digo %d): %s'#13#10'%s', [C, ACmd, Trim(S)]);
end;

procedure TMotor.CriaPasta(const APasta: string);
begin
  if DirectoryExists(APasta) then Exit;
  if Copy(APasta, 1, 2) = '\\' then raise EMotor.CreateFmt('N'#227'o encontrei na rede a pasta %s.', [APasta]);
  if (APasta = '') or (ExtractFileDir(APasta) = APasta) then raise EMotor.CreateFmt('A unidade %s n'#227'o existe.', [APasta]);
  CriaPasta(ExtractFileDir(APasta));
  if not CreateDir(APasta) then raise EMotor.CreateFmt('N'#227'o consegui criar a pasta %s: %s', [APasta, ErroWindows]);
  Anota('PASTA', APasta);
end;

function TMotor.NomeGuardado(const AArq: string): string;
begin
  CriaPasta(FGuardados);
  Result := Format('%s\%d_%s', [FGuardados, FDesfazer.Count, ExtractFileName(AArq)]);
end;

{ Para mudar so uma parte do arquivo: ele fica no lugar e a copia volta no desfazer }
procedure TMotor.GuardaCopia(const AArq: string);
var
  D: string;
begin
  D := NomeGuardado(AArq);
  if not CopyFile(PChar(AArq), PChar(D), False) then raise EMotor.CreateFmt('N'#227'o consegui guardar uma c'#243'pia de %s: %s', [AArq, ErroWindows]);
  Anota('VOLTA', D, AArq);
end;

{ Tira do caminho um arquivo que sera trocado, sem perder: volta no desfazer }
procedure TMotor.Guarda(const AArq: string);
var
  D: string;
  I: Integer;
begin
  D := NomeGuardado(AArq);
  I := 0;
  while not Move(AArq, D) do
  begin
    Inc(I);
    if I > 40 then raise EMotor.CreateFmt('O arquivo %s est'#225' em uso por outro programa.', [AArq]);
    Sleep(250);
    Confere;
  end;
  Anota('VOLTA', D, AArq);
end;

procedure TMotor.PoeArquivo(AIndice: Integer; const ADestino: string);
begin
  if FileExists(ADestino) then
  begin
    if FPacote.Igual(AIndice, ADestino) then Exit;
    Guarda(ADestino);
  end;
  CriaPasta(ExtractFileDir(ADestino));
  Anota('ARQUIVO', ADestino);
  FPacote.Extrai(AIndice, ADestino, AoExtrair);
end;

{ O que e da igreja a atualizacao nunca troca; so poe o que estiver faltando. Em DATA ficam o banco
  e o acervo das mensagens, que o proprio programa atualiza }
function TMotor.Preservado(const ANome: string): Boolean;
const
  DELA: array[0..13] of string = ('data\', 'hinos\', 'destaques\', 'hinos_impressos\', 'mobile_uploads\', 'recordings\',
    'replay\', 'estilosbiblia.ini', 'estiloshino.ini', 'template_hino.pptx', 'background_hino.png', 'logo.png', 'logo.ico',
    'logo.bmp');
var
  N: string;
  I: Integer;
begin
  N := LowerCase(ANome);
  Result := N = 'data\letras.fdb';
  if Result or not FileExists(FCfg.PastaSistema + '\' + ANome) then Exit;
  for I := 0 to High(DELA) do
    if Pos(DELA[I], N) = 1 then Result := True;
end;

procedure TMotor.PoePacote(ADestino: Char; const APasta: string);
var
  I: Integer;

  function Entra: Boolean;
  begin
    Result := FPacote[I].Destino = ADestino;
    if not Result or (ADestino <> 'S') then Exit;
    if FCfg.Modo = moAtualiza then Result := not Preservado(FPacote[I].Nome)
    else if FCfg.Modo = moAdicional then Result := not SameText(FPacote[I].Nome, 'DATA\LETRAS.FDB');
  end;

begin
  FFeitos := 0;
  FTotal := 0;
  for I := 0 to FPacote.Qtd - 1 do
    if Entra then Inc(FTotal, FPacote[I].Tamanho);
  for I := 0 to FPacote.Qtd - 1 do
  begin
    if not Entra then Continue;
    Confere;
    PoeArquivo(I, APasta + '\' + FPacote[I].Nome);
    Inc(FFeitos, FPacote[I].Tamanho);
    if FTotal > 0 then Avanca(FFeitos / FTotal);
  end;
end;

{ Ver PoeVC80, em uInstBanco; aqui os arquivos entram no desfazer }
procedure TMotor.PoeBiblioteca(const AArq, APasta: string);
var
  I: Integer;
begin
  for I := 0 to FPacote.Qtd - 1 do
    if (FPacote[I].Destino = 'V') and (Pos(AArq + '\', FPacote[I].Nome) = 1) then
      PoeArquivo(I, APasta + '\Microsoft.VC80.CRT\' + ExtractFileName(FPacote[I].Nome));
end;

procedure TMotor.Desfaz;
var
  I, P, N: Integer;
  Verbo, A, B, S: string;
begin
  FDesfazendo := True;
  Diz('Desfazendo o que j'#225' tinha sido feito');
  for I := FDesfazer.Count - 1 downto 0 do
  begin
    S := FDesfazer[I];
    P := Pos(#9, S);
    Verbo := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    P := Pos(#9, S);
    A := Copy(S, 1, P - 1);
    B := Copy(S, P + 1, MaxInt);
    try
      if Verbo = 'ARQUIVO' then
      begin
        N := 0;
        while FileExists(A) and not SysUtils.DeleteFile(A) and (N < 20) do
        begin
          Inc(N);
          Sleep(250);
        end;
      end
      else if Verbo = 'PASTA' then RemoveDir(A)
      else if Verbo = 'VOLTA' then
      begin
        N := 0;
        while not Move(A, B) and (N < 20) do
        begin
          Inc(N);
          Sleep(250);
        end;
      end
      else if Verbo = 'RENOMEIA' then
      begin
        if not RenameFile(A, B) then FSobra := A;
      end
      else if Verbo = 'COMANDO' then ExecutaAdmin(A, S, 5 * 60 * 1000)
      else if Verbo = 'REGISTRO' then
        if A = '' then ApagaRegistro else GravaRegistro(A, B);
    except
      { O que nao voltar nao pode impedir o resto de voltar }
    end;
  end;
end;

{ ------------------------------------------------------------------ Etapas }

procedure TMotor.GuardaPastaAtual;
var
  Nova: string;
begin
  if not FCfg.DoZero or (FSit.PastaAtual = '') then Exit;
  Diz('Guardando a pasta atual com outro nome');
  Nova := FSit.PastaAtual + FormatDateTime('"_antes_"yyyymmdd"_"hhnn', Now);
  if not RenameFile(FSit.PastaAtual, Nova) then
    raise EMotor.CreateFmt('N'#227'o consegui guardar a pasta %s porque ela est'#225' em uso. Feche o que estiver aberto nela, e o Letras Utility nos outros computadores, e tente de novo.', [FSit.PastaAtual]);
  Anota('RENOMEIA', Nova, FSit.PastaAtual);
  FGuardada := Nova;
end;

procedure TMotor.ArquivosDoSistema;
const
  PASTAS: array[0..5] of string = ('HINOS', 'DESTAQUES', 'MOBILE_UPLOADS', 'RECORDINGS', 'REPLAY', 'DATA\BACKUPS');
var
  I: Integer;
  S: string;
begin
  if FCfg.Modo = moAtualiza then Comeca('Trocando os arquivos do programa') else Comeca('Copiando os arquivos do sistema');
  GuardaPastaAtual;
  CriaPasta(FCfg.PastaSistema);
  { Quem abre o programa nao e administrador, e ele grava na propria pasta }
  if FCfg.Modo <> moAtualiza then
  begin
    { Ate o fim, nada pode dar esta instalacao como pronta: ver ParouNoMeio }
    if LeRegistro('Pasta') <> '' then
    begin
      Anota('REGISTRO', LeRegistro('Pasta'), LeRegistro('Versao'));
      ApagaRegistro;
    end;
    CriaPasta(FGuardados);
    Anota('ARQUIVO', ArquivoIncompleta(FCfg.PastaSistema));
    TFileStream.Create(ArquivoIncompleta(FCfg.PastaSistema), fmCreate).Free;
    Codigo(Sistema64('icacls.exe') + ' "' + FCfg.PastaSistema + '" /grant *S-1-5-32-545:(OI)(CI)M /Q', 60000, S);
  end;
  Diz('Copiando os arquivos do sistema');
  PoePacote('S', FCfg.PastaSistema);
  PoeBiblioteca('x86', FCfg.PastaSistema);
  PoeBiblioteca('x64', FCfg.PastaSistema + '\bin');
  for I := 0 to High(PASTAS) do CriaPasta(FCfg.PastaSistema + '\' + PASTAS[I]);
  Termina;
end;

procedure TMotor.LigaFirebird;
var
  Inicio: DWORD;
begin
  Diz('Ligando o Firebird');
  Anota('COMANDO', Sistema64('net.exe') + ' stop ' + ServicoBanco);
  Admin(Sistema64('net.exe') + ' start ' + ServicoBanco);
  Inicio := GetTickCount;
  while not PortaAberta('127.0.0.1', PortaFirebird, 1000) do
  begin
    Confere;
    if GetTickCount - Inicio > 30000 then raise EMotor.Create('O Firebird est'#225' instalado, mas n'#227'o respondeu.');
    Sleep(300);
  end;
end;

procedure TMotor.Firebird;
var
  Exe: string;
  Rodando: Boolean;
begin
  Comeca('Preparando o banco de dados');
  if FSit.Banco <> ebFirebird25 then
  begin
    Exe := ServicoFirebird(Rodando);
    if (Exe = '') or not FileExists(Exe) then
    begin
      Diz('Instalando o Firebird 2.5');
      PoePacote('F', PastaFirebird);
      PoeBiblioteca('x64', PastaFirebird + '\bin');
      { O proprio Firebird cria este depois }
      if not FileExists(PastaFirebird + '\firebird.log') then Anota('ARQUIVO', PastaFirebird + '\firebird.log');
      { Servico que sobrou de uma pasta apagada }
      if Exe <> '' then Admin('"' + PastaFirebird + '\bin\instsvc.exe" remove');
      Anota('COMANDO', '"' + PastaFirebird + '\bin\instsvc.exe" remove');
      Admin('"' + PastaFirebird + '\bin\instsvc.exe" install -auto');
    end;
    LigaFirebird;
  end;
  Termina;
end;

{ Nome curto do banco no Firebird: os outros computadores chegam a ele sem saber a pasta }
procedure TMotor.PoeApelido;
var
  Arq, Exe: string;
  L: TStringList;
  I: Integer;
  Rodando: Boolean;
begin
  Exe := ServicoFirebird(Rodando);
  if Exe = '' then Exe := PastaFirebird + '\bin\fbserver.exe';
  Arq := ExtractFileDir(ExtractFileDir(Exe)) + '\aliases.conf';
  L := TStringList.Create;
  try
    if FileExists(Arq) then L.LoadFromFile(Arq);
    for I := L.Count - 1 downto 0 do
      if SameText(Trim(L.Names[I]), APELIDO) then L.Delete(I);
    L.Add(APELIDO + ' = ' + BancoLocal(FCfg.PastaSistema));
    if FileExists(Arq) then Guarda(Arq);
    Anota('ARQUIVO', Arq);
    L.SaveToFile(Arq);
  finally
    L.Free;
  end;
end;

{ Um extra que nao entra nao desfaz a instalacao: vira aviso no final }
procedure TMotor.Extra(ARecurso: TRecurso);
var
  Arq, Bin, S: string;
  I: Integer;
const
  EXES: array[0..1] of string = ('ffmpeg.exe', 'ffprobe.exe');
begin
  FRecurso := ARecurso;
  with DOWNLOADS[ARecurso] do
  try
    Comeca('Baixando o ' + Nome);
    if FTemp = '' then FTemp := PastaTemp('extras');
    Arq := FTemp + '\' + Arquivo;
    Baixa(Url, Arq, Sha, AoBaixar, @FCancela);
    Confere;
    Diz('Instalando o ' + Nome);
    if ARecurso = reFfmpeg then
    begin
      Bin := FCfg.PastaSistema + '\bin';
      CriaPasta(Bin);
      Codigo(Format('%s -xf "%s" -C "%s" --strip-components=2 */bin/ffmpeg.exe */bin/ffprobe.exe', [Sistema64('tar.exe'), Arq, FTemp]), 5 * 60 * 1000, S);
      for I := 0 to High(EXES) do
      begin
        if FileExists(Bin + '\' + EXES[I]) then Guarda(Bin + '\' + EXES[I]);
        Anota('ARQUIVO', Bin + '\' + EXES[I]);
        if not Move(FTemp + '\' + EXES[I], Bin + '\' + EXES[I]) then raise EMotor.Create('O arquivo baixado n'#227'o abriu.');
      end;
    end
    else
    begin
      if Remove <> '' then Anota('COMANDO', Format(Remove, [Arq]));
      I := Codigo(Format(Instala, [Arq]), 15 * 60 * 1000, S);
      if I <> 0 then raise EMotor.CreateFmt('O instalador dele parou com o c'#243'digo %d.', [I]);
    end;
    Termina;
  except
    on E: ECancelado do raise;
    on E: Exception do
    begin
      S := E.Message;
      I := Pos(#13, S);
      if I > 0 then S := Copy(S, 1, I - 1);
      FAvisos.Add(DOWNLOADS[ARecurso].Nome + '=' + S);
      Termina(maAviso);
    end;
  end;
end;

procedure TMotor.ConfiguraChave;
var
  I: TIniFile;
begin
  if FCfg.ChaveGemini = '' then Exit;
  if FileExists(FCfg.PastaSistema + '\LetrasConfig.ini') then GuardaCopia(FCfg.PastaSistema + '\LetrasConfig.ini');
  I := TIniFile.Create(FCfg.PastaSistema + '\LetrasConfig.ini');
  try
    I.WriteString('GEMINI', 'GeminiApiKey', ProtegerSegredo(FCfg.ChaveGemini, SEGREDO_GEMINI));
  finally
    I.Free;
  end;
end;

{ Configuracao do servidor do celular: parte do modelo que vem no pacote e troca so o preciso }
procedure TMotor.ConfiguraCelular;
var
  L: TStringList;
  Arq: string;

  procedure Poe(const ANome, AValor: string);
  var
    I: Integer;
  begin
    for I := 0 to L.Count - 1 do
      if (Pos(ANome + '=', L[I]) = 1) or (Pos('# ' + ANome + '=', L[I]) = 1) then
      begin
        L[I] := ANome + '=' + AnsiToUtf8(AValor);
        Exit;
      end;
    L.Add(ANome + '=' + AnsiToUtf8(AValor));
  end;

begin
  Arq := FCfg.PastaSistema + '\mobile\server\.env';
  L := TStringList.Create;
  try
    L.LoadFromFile(Arq + '.example');
    if not SameText(FCfg.PastaHinos, FCfg.PastaSistema + '\HINOS') then Poe('HINOS_DIR', FCfg.PastaHinos);
    if FCfg.Modo = moAdicional then
    begin
      Poe('FIREBIRD_HOST', FCfg.Servidor);
      Poe('FIREBIRD_DATABASE', FCfg.BancoRemoto);
    end;
    if FileExists(Arq) then Guarda(Arq);
    Anota('ARQUIVO', Arq);
    L.SaveToFile(Arq);
  finally
    L.Free;
  end;
end;

procedure TMotor.Configura;
var
  I: TIniFile;
  Arq, Hinos, S: string;
begin
  if FCfg.Modo = moPrincipal then Comeca('Gravando pastas, tel'#227'o e senha') else Comeca('Gravando pastas e tel'#227'o');
  CriaPasta(FCfg.PastaHinos);
  Hinos := FCfg.PastaHinos;
  if SameText(Hinos, FCfg.PastaSistema + '\HINOS') then Hinos := 'HINOS';
  Arq := FCfg.PastaSistema + '\LetrasConfig.ini';
  if FileExists(Arq) then Guarda(Arq);
  Anota('ARQUIVO', Arq);
  I := TIniFile.Create(Arq);
  try
    if FCfg.Modo = moAdicional then
    begin
      I.WriteString('DATABASE', 'Server', FCfg.Servidor);
      I.WriteString('DATABASE', 'Database', FCfg.BancoRemoto);
    end
    else
    begin
      I.WriteString('DATABASE', 'Server', '127.0.0.1');
      I.WriteString('DATABASE', 'Database', 'DATA\LETRAS.FDB');
    end;
    I.WriteString('DATABASE', 'User', USUARIO_PADRAO);
    I.WriteString('DATABASE', 'Password', ProtegerSegredo(SENHA_PADRAO, SEGREDO_BANCO));
    I.WriteString('PATHS', 'Hinos', Hinos);
    I.WriteString('PATHS', 'Destaques', 'DESTAQUES');
    { Pasta dos hinos e telao ficam no banco; no computador adicional valem os do ini }
    if FCfg.Modo = moAdicional then I.WriteInteger('PATHS', 'SomenteEsteComputador', 1);
    I.WriteInteger('PROJECTION', 'DefaultMonitor', FCfg.Monitor);
  finally
    I.Free;
  end;
  ConfiguraChave;
  ConfiguraCelular;
  if FCfg.Modo = moPrincipal then
  begin
    { O banco acabou de sair do pacote: nao ha o que desfazer nele, ele e apagado inteiro }
    if not FBanco.Comandos(Endereco('127.0.0.1', BancoLocal(FCfg.PastaSistema)),
      'UPDATE OPERADORES SET SENHA = ' + Aspas(GerarHashSenha(FCfg.Senha)) + ' WHERE UPPER(USUARIO) = ''ADMIN'';'#13#10 +
      'UPDATE OPERADORES SET SENHA = ' + Aspas(GerarHashSenha(FCfg.Senha)) + ' WHERE UPPER(USUARIO) = ''ESTUDIO'';'#13#10 +
      'UPDATE CONFIGURACOES SET CAMINHO_HINOS = ' + Aspas(Hinos) + ', MONITOR_PADRAO = ' + IntToStr(FCfg.Monitor) + ';'#13#10 +
      'COMMIT;'#13#10 +
      'SELECT ''PRONTOS='' || COUNT(*) FROM OPERADORES WHERE UPPER(USUARIO) IN (''ADMIN'', ''ESTUDIO'') AND ATIVO = ''S'' AND CHAR_LENGTH(SENHA) > 80;', S)
      or (Valor(S, 'PRONTOS') <> '2') then
      raise EMotor.Create('N'#227'o consegui gravar a senha no banco de dados.'#13#10 + Trim(S));
  end;
  Termina;
end;

procedure TMotor.Regra(const ANome: string; APorta: Integer; ALiga, ASoLocal: Boolean);
const
  SO_LOCAL: array[Boolean] of string = ('', ' remoteip=localsubnet');
var
  Apaga, Cria: string;
  Tem, EraLocal: Boolean;
begin
  Tem := RegraAtual(ANome, EraLocal);
  if (Tem = ALiga) and (not Tem or (EraLocal = ASoLocal)) then Exit;
  Apaga := Sistema64('netsh.exe') + ' advfirewall firewall delete rule name="' + ANome + '"';
  Cria := Sistema64('netsh.exe') + Format(' advfirewall firewall add rule name="%s" dir=in action=allow protocol=TCP localport=%d', [ANome, APorta]);
  if Tem then
  begin
    Anota('COMANDO', Cria + SO_LOCAL[EraLocal]);
    Admin(Apaga);
  end;
  if not ALiga then Exit;
  Anota('COMANDO', Apaga);
  Admin(Cria + SO_LOCAL[ASoLocal]);
end;

procedure TMotor.Rede;
var
  Celular: Boolean;
begin
  Comeca('Liberando o acesso pela rede');
  { No computador adicional esta etapa so existe para quem marcou o celular nos extras }
  Celular := FCfg.Celular or (FCfg.Modo = moAdicional);
  if FCfg.Modo <> moAdicional then
  begin
    Regra(REGRA_BANCO, PortaFirebird, FCfg.Outros, True);
    if FCfg.Outros and (BancoLocal(FCfg.PastaSistema) <> '') then PoeApelido;
  end;
  Avanca(0.4);
  Regra('Letras Utility Web Controller (8088)', 8088, Celular, False);
  Regra(REGRA_CELULAR, 3001, Celular, False);
  Regra('Letras Utility Web LAN (3002)', 3002, Celular, False);
  Termina;
end;

procedure TMotor.Atalho;
var
  Arq: string;
begin
  Comeca('Criando o atalho');
  Arq := PastaDoAtalho + '\Letras Utility.lnk';
  if FileExists(Arq) then Guarda(Arq);
  Anota('ARQUIVO', Arq);
  if not CriaAtalho(Arq, FCfg.PastaSistema + '\LetrasUtility.exe', FCfg.PastaSistema + '\logo.ico') then
  begin
    FAvisos.Add(AVISO_ATALHO + '=' + Arq);
    Termina(maAviso);
  end
  else Termina;
end;

{ Copia feita pelo proprio Firebird: serve mesmo com outro computador usando o banco }
procedure TMotor.CopiaDoBanco;
var
  Banco, S: string;
  I: TIniFile;
begin
  Banco := BancoLocal(FCfg.PastaSistema);
  if Banco = '' then Exit;
  Comeca('Guardando uma c'#243'pia do banco');
  if not PortaAberta('127.0.0.1', PortaFirebird, 1500) then
  begin
    LigaFirebird;
    Diz('Guardando uma c'#243'pia do banco');
  end;
  I := TIniFile.Create(FCfg.PastaSistema + '\LetrasConfig.ini');
  try
    FBanco.Credencial(I.ReadString('DATABASE', 'User', USUARIO_PADRAO),
      DesprotegerSegredo(I.ReadString('DATABASE', 'Password', SENHA_PADRAO), SEGREDO_BANCO));
  finally
    I.Free;
  end;
  CriaPasta(FCfg.PastaSistema + '\DATA\BACKUPS');
  FCopia := FCfg.PastaSistema + FormatDateTime('"\DATA\BACKUPS\ANTES_DA_ATUALIZACAO_"yyyymmdd"_"hhnn".fbk"', Now);
  Anota('ARQUIVO', FCopia);
  if not FBanco.Copia(Endereco('127.0.0.1', Banco), FCopia, S) then
    raise EMotor.Create('N'#227'o consegui guardar a c'#243'pia do banco, por isso nada foi trocado.'#13#10 + Trim(S));
  Termina;
end;

procedure TMotor.Execute;
var
  R: TRecurso;
  Precisa: Int64;
begin
  CoInitialize(nil);
  { O computador nao pode dormir no meio }
  SetThreadExecutionState($80000001);
  try
    try
      FGuardados := FCfg.PastaSistema + '\_instalador';
      Precisa := (FPacote.TamanhoDe('S') + FPacote.TamanhoDe('F')) div (1024 * 1024) + 300;
      if (FCfg.Modo <> moAjusta) and (LivreEmMB(FCfg.PastaSistema) < Precisa) then
        raise EMotor.CreateFmt('Falta espa'#231'o no disco %s. Libere pelo menos %d MB.', [ExtractFileDrive(FCfg.PastaSistema), Precisa]);
      if FCfg.Modo = moAtualiza then
      begin
        CopiaDoBanco;
        ArquivosDoSistema;
        Comeca('Registrando a nova vers'#227'o');
      end
      else
      begin
        if FCfg.Modo <> moAjusta then ArquivosDoSistema;
        if FCfg.Modo = moPrincipal then Firebird;
        for R := Low(TRecurso) to High(TRecurso) do
          if R in FCfg.Extras then Extra(R);
        if FCfg.Modo <> moAjusta then Configura
        else if FCfg.ChaveGemini <> '' then
        begin
          Comeca('Gravando a chave do Gemini');
          ConfiguraChave;
          Termina;
        end;
        if (FCfg.Modo <> moAdicional) or (reNode in FCfg.Extras) then Rede;
        if FCfg.Atalho then Atalho;
      end;
      Confere;
      if FCfg.Modo <> moAjusta then
      begin
        Anota('REGISTRO', LeRegistro('Pasta'), LeRegistro('Versao'));
        GravaRegistro(FCfg.PastaSistema, FPacote.Versao);
      end;
      if FCfg.Modo = moAtualiza then Termina;
      if DirectoryExists(FGuardados) then ApagaPasta(FGuardados);
      Diz('Tudo pronto');
      FResultado := rsPronto;
    except
      on E: ECancelado do
      begin
        Desfaz;
        FResultado := rsCancelado;
      end;
      on E: Exception do
      begin
        FErro := E.Message;
        Desfaz;
        FResultado := rsErro;
      end;
    end;
    if FTemp <> '' then ApagaPasta(FTemp);
  finally
    CoUninitialize;
  end;
end;

end.
