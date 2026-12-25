unit udmDados;

interface

uses
  SysUtils, Classes, Windows, ShellAPI, IniFiles,
  IB_Components, IB_Access, IB_Session, uCriptografia, uVMixContracts;

type
  TAuthStatus = (asSucesso, asCredenciaisInvalidas, asContaBloqueada, asErroConexao);

  TdmDados = class(TDataModule)
    cnMestre: TIB_Connection;
    IB_Transaction1: TIB_Transaction;
    qrOperadores: TIB_Query;
    dsOperadores: TIB_DataSource;
    qrConfig: TIB_Query;
    dsConfig: TIB_DataSource;
    qrHinos: TIB_Query;
    dsHinos: TIB_DataSource;
    qrMaterias: TIB_Query;
    dsMaterias: TIB_DataSource;
    qrDestaques: TIB_Query;
    dsDestaques: TIB_DataSource;
    qrDedicatorias: TIB_Query;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    FIniFileName: string;
    procedure InicializarConfigPadrao;
    procedure AtualizarEstadoBloqueioOperador(const AIDOperador, ATentativas: Integer; const ABloqueadoAte: TDateTime);
  public
    function ConectarBanco: Boolean;
    procedure DesconectarBanco;
    procedure AbrirDatasetsOperacionais;
    procedure CarregarConfiguracoes;
    procedure SalvarConfiguracoes;
    function ObterHinariosSelecionados: string;
    procedure SalvarHinariosSelecionados(const AHinariosPipe: string);
    function AutenticarOperadorDetalhado(const AUsuario, ASenha: string;
      out AStatus: TAuthStatus; out AMensagem: string): Boolean;
    function AutenticarOperador(const AUsuario, ASenha: string): Boolean;
    function ExportarDestaqueTXT(const ATitulo, APregador, ADescricao: string; var ANomeArquivo: string): Boolean;
    function ImportarDestaquesTXT(out AQtdImportados, AQtdAtualizados: Integer; out AErro: string): Boolean;
    function AbrirArquivoPowerPoint(const ACaminho: string): Boolean;
    function SincronizarHinosTsvNoBanco(ALinhas: TStrings; out AQtd, AQtdIns, AQtdUpd, AQtdDel: Integer; out AErro: string): Boolean;
    function LocalizarHinoPorCaminho(const ACaminho: string; out AIdHino: Integer): Boolean;
    function ReindexarHinos(out AQtd: Integer; out AErro: string): Boolean;
    function ExtratorLetraDesatualizado: Boolean;
    procedure ExtrairDadosNomeHino(const ANomeHino: string; out ANumero, ATituloLimpo, ANomeArquivoPPTX: string);
    function GerarPowerPointHino(const ANomeHino, AAutor, ALetra, APastaDestino: string; out ACaminhoGerado: string; out AErro: string): Boolean;
    function RegistrarHinoNoBanco(const ANomeHino, AAutor, ALetra, ACaminhoArquivo: string; out AErro: string): Boolean;
    function ObterMensagemInspiradora(out ATipo, ATitulo, ARef, ATexto: string): Boolean;
    function ObterProximoID(const AGerador: string): Integer;
    procedure ExecutarComandoSQL(const ASQL: string);
    procedure GravarLogSistema(const AModulo, AAcao, ADetalhes: string);
    procedure AtualizarUltimoAcessoOperador(const AIDOperador: Integer);
    procedure ExecutarAtualizacaoSenhaOperador(const AIDOperador: Integer; const ANovoHash: string);
    procedure CarregarConfigVMixIni;
    procedure SalvarConfigVMixIni;
    function ResolverCaminhoFFmpeg: string;
    function ResolverCaminhoFFprobe: string;
    function VerificarPinWebController(const APinInformado: string): Boolean;
    procedure DefinirPinWebController(const ANovoPin: string);
    function ExecutarBackupGbakAutomatico(AForcar: Boolean; out ACaminhoBackup, AErro: string): Boolean;
    procedure IniciarBackupGbakEmBackground(AForcar: Boolean = False);
    function IniFileName: string;
    procedure criaQuery(out q: TIB_Query; tr: TIB_Transaction = nil; cn: TIB_Connection = nil);
  end;

var
  dmDados: TdmDados;
  G_VMixCfg: TVMixRuntimeConfig;
  // Variveis Globais da Sesso do Operador
  G_UsuarioLogado: string;
  G_NomeOperador: string;
  G_Permissao: string;
  G_CaminhoHinos: string;
  G_CaminhoDestaques: string;
  G_MonitorPadrao: Integer;
  { Computador adicional: usa o banco de outro computador, mas as pastas e o
    telao sao os deste, lidos so do LetrasConfig.ini ([PATHS] SomenteEsteComputador=1) }
  G_PastasDesteComputador: Boolean;
  G_ServidorFB: string;
  G_BancoFB: string;
  G_UsuarioFB: string;
  G_SenhaFB: string;
  G_TamFontDestaques : string;
  G_GeminiApiKey: string;
  G_UltimoErroConexao: string;
  G_SegundosBloqueioLogin: Integer;
  G_TentativasRestantesLogin: Integer;

implementation

uses Forms, uFormAguarde, uAtualizaRelease, uZipWriterNativo;

{$R *.dfm}

const
  FR_PRIVATE = $10;

function AddFontResourceExA(name: PAnsiChar; fl: DWORD; res: Pointer): Integer; stdcall; external 'gdi32.dll';
function RemoveFontResourceExA(name: PAnsiChar; fl: DWORD; res: Pointer): BOOL; stdcall; external 'gdi32.dll';

procedure TdmDados.DataModuleCreate(Sender: TObject);
var
  FontPath: string;
begin
  // Carrega a fonte Inter dinamicamente para toda a aplicao sem necessidade de instalao no Windows
  FontPath := ExtractFilePath(ParamStr(0)) + 'FONTS\Inter-Variable.ttf';
  if FileExists(FontPath) then
    AddFontResourceExA(PAnsiChar(FontPath), FR_PRIVATE, nil);

  FIniFileName := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  InicializarConfigPadrao;
  ConectarBanco;
end;

procedure TdmDados.DataModuleDestroy(Sender: TObject);
var
  FontPath: string;
begin
  DesconectarBanco;

  FontPath := ExtractFilePath(ParamStr(0)) + 'FONTS\Inter-Variable.ttf';
  if FileExists(FontPath) then
    RemoveFontResourceExA(PAnsiChar(FontPath), FR_PRIVATE, nil);
end;

procedure TdmDados.InicializarConfigPadrao;
var
  Ini: TIniFile;
  AppDir, RawPass, RawGem: string;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  Ini := TIniFile.Create(FIniFileName);
  try
    G_ServidorFB       := Ini.ReadString('DATABASE', 'Server', '127.0.0.1');
    G_BancoFB          := Ini.ReadString('DATABASE', 'Database', AppDir + 'DATA\LETRAS.FDB');
    G_UsuarioFB        := Ini.ReadString('DATABASE', 'User', 'SYSDBA');
    RawPass            := Ini.ReadString('DATABASE', 'Password', 'masterkey');

    // Descriptografa ou auto-protege via DPAPI a credencial no arquivo INI
    G_SenhaFB := DesprotegerSegredo(RawPass, 'LETRAS_DB_SEC_KEY_2026');
    if (Trim(RawPass) <> '') and (Copy(RawPass, 1, 6) <> 'DPAPI:') then
    begin
      try
        Ini.WriteString('DATABASE', 'Password', ProtegerSegredo(G_SenhaFB, 'LETRAS_DB_SEC_KEY_2026'));
      except
      end;
    end;

    G_CaminhoHinos     := Ini.ReadString('PATHS', 'Hinos', AppDir + 'HINOS');
    G_CaminhoDestaques := Ini.ReadString('PATHS', 'Destaques', AppDir + 'DESTAQUES');
    G_PastasDesteComputador := Ini.ReadInteger('PATHS', 'SomenteEsteComputador', 0) = 1;
    G_MonitorPadrao    := Ini.ReadInteger('PROJECTION', 'DefaultMonitor', 0);
    G_TamFontDestaques := Trim(Ini.ReadString('FONT', 'Tamanho Fonte Destaques', '11'));
    if (G_TamFontDestaques = '') or (StrToIntDef(G_TamFontDestaques, 0) <= 0) then
      G_TamFontDestaques := '11';

    RawGem := Trim(Ini.ReadString('GEMINI', 'GeminiApiKey', ''));
    if RawGem = '' then
      RawGem := Trim(Ini.ReadString('IA', 'GeminiApiKey', ''));
    if RawGem = '' then
      RawGem := Trim(Ini.ReadString('AI', 'GeminiApiKey', ''));
    if RawGem <> '' then
    begin
      G_GeminiApiKey := DesprotegerSegredo(RawGem, 'LETRAS_GEMINI_SEC_2026');
      if (Copy(RawGem, 1, 6) <> 'DPAPI:') or Ini.ValueExists('AI', 'GeminiApiKey') or Ini.ValueExists('IA', 'GeminiApiKey') then
      begin
        try
          Ini.WriteString('GEMINI', 'GeminiApiKey', ProtegerSegredo(G_GeminiApiKey, 'LETRAS_GEMINI_SEC_2026'));
          if Ini.ValueExists('IA', 'GeminiApiKey') then
            Ini.DeleteKey('IA', 'GeminiApiKey');
          if Ini.ValueExists('AI', 'GeminiApiKey') then
            Ini.DeleteKey('AI', 'GeminiApiKey');
        except
        end;
      end;
    end
    else
      G_GeminiApiKey := '';
  finally
    Ini.Free;
  end;

  // Garante que caminhos relativos do Firebird sejam expandidos com o caminho completo local
  if not ((Length(G_BancoFB) >= 2) and (G_BancoFB[2] = ':')) then
    G_BancoFB := ExpandFileName(AppDir + G_BancoFB);

  if not ((Length(G_CaminhoHinos) >= 2) and ((G_CaminhoHinos[2] = ':') or (Copy(G_CaminhoHinos, 1, 2) = '\\'))) then
    G_CaminhoHinos := ExpandFileName(AppDir + G_CaminhoHinos);

  if not ((Length(G_CaminhoDestaques) >= 2) and ((G_CaminhoDestaques[2] = ':') or (Copy(G_CaminhoDestaques, 1, 2) = '\\'))) then
    G_CaminhoDestaques := ExpandFileName(AppDir + G_CaminhoDestaques);

  CarregarConfigVMixIni;
end;

function TdmDados.ConectarBanco: Boolean;
begin
  Result := False;
  G_UltimoErroConexao := '';
  ResetarCacheReleases;
  try
    if cnMestre.Connected then
      cnMestre.Disconnect;

    cnMestre.Protocol := cpTCP_IP;
    cnMestre.Server   := G_ServidorFB;
    cnMestre.Path     := G_BancoFB;
    cnMestre.Username := G_UsuarioFB;
    cnMestre.Password := G_SenhaFB;
    // Delphi 7 trabalha com strings ANSI (Windows-1252); o Firebird converte para o charset das colunas
    cnMestre.CharSet  := 'WIN1252';

    cnMestre.Connect;
    Result := cnMestre.Connected;

    if Result then
    begin
      // Executa a verificacao e atualizacao automatica sequencial das releases no banco
      // ANTES de abrir qualquer tabela/dataset ou tentar ler configuracoes/operadores
      ExecutarAtualizacaoReleases;

      // Vincula os generators aos datasets (sem abrir tabelas pesadas antes do login)
      if qrMaterias.GeneratorLinks.Count = 0 then
        qrMaterias.GeneratorLinks.Add('MATERIAS.ID_MATERIA=GEN_MATERIAS_ID');
      if qrDestaques.GeneratorLinks.Count = 0 then
        qrDestaques.GeneratorLinks.Add('DESTAQUES.ID_DESTAQUE=GEN_DESTAQUES_ID');
      if qrOperadores.GeneratorLinks.Count = 0 then
        qrOperadores.GeneratorLinks.Add('OPERADORES.ID_OPERADOR=GEN_OPERADORES_ID');
      if qrHinos.GeneratorLinks.Count = 0 then
        qrHinos.GeneratorLinks.Add('HINOS.ID_HINO=GEN_HINOS_ID');
      if qrDedicatorias.GeneratorLinks.Count = 0 then
        qrDedicatorias.GeneratorLinks.Add('DEDICATORIAS.ID_DEDICATORIA=GEN_DEDICATORIAS_ID');

      CarregarConfiguracoes;
    end;
  except
    on E: Exception do
    begin
      G_UltimoErroConexao := E.Message;
      Result := False;
    end;
  end;
end;

procedure TdmDados.AbrirDatasetsOperacionais;
begin
  if not cnMestre.Connected then Exit;
  if not qrDedicatorias.Active then qrDedicatorias.Open;
  if not qrHinos.Active then qrHinos.Open;
  if not qrMaterias.Active then qrMaterias.Open;
  if not qrDestaques.Active then qrDestaques.Open;
  if not qrOperadores.Active then qrOperadores.Open;
  if qrOperadores.FindField('SENHA') <> nil then
    qrOperadores.FieldByName('SENHA').Visible := False;
end;

procedure TdmDados.DesconectarBanco;
begin
  try
    if qrConfig <> nil then qrConfig.AfterScroll := nil;
    if qrOperadores <> nil then qrOperadores.AfterScroll := nil;
    if qrHinos <> nil then
    begin
      qrHinos.AfterScroll := nil;
      qrHinos.OnCalculateField := nil;
    end;
    if qrMaterias <> nil then qrMaterias.AfterScroll := nil;
    if qrDestaques <> nil then qrDestaques.AfterScroll := nil;
    if qrDedicatorias <> nil then qrDedicatorias.AfterScroll := nil;

    if (qrConfig <> nil) and qrConfig.Active then qrConfig.Close;
    if (qrOperadores <> nil) and qrOperadores.Active then qrOperadores.Close;
    if (qrHinos <> nil) and qrHinos.Active then qrHinos.Close;
    if (qrMaterias <> nil) and qrMaterias.Active then qrMaterias.Close;
    if (qrDestaques <> nil) and qrDestaques.Active then qrDestaques.Close;
    if (qrDedicatorias <> nil) and qrDedicatorias.Active then qrDedicatorias.Close;

    if (IB_Transaction1 <> nil) and
       (IB_Transaction1.Started or IB_Transaction1.InTransaction or IB_Transaction1.TransactionIsActive) then
    begin
      try
        IB_Transaction1.Commit;
      except
        try
          IB_Transaction1.Rollback;
        except
        end;
      end;
    end;

    if (cnMestre <> nil) and cnMestre.Connected then
      cnMestre.Disconnect;
  except
    on E: Exception do
      G_UltimoErroConexao := E.Message;
  end;
end;

procedure TdmDados.CarregarConfiguracoes;
var
  TamFontStr: string;
begin
  try
    if not cnMestre.Connected then Exit;

    qrConfig.Close;
    qrConfig.Open;
    if not qrConfig.IsEmpty then
    begin
      if not G_PastasDesteComputador then
      begin
        if Trim(qrConfig.FieldByName('CAMINHO_HINOS').AsString) <> '' then
          G_CaminhoHinos := qrConfig.FieldByName('CAMINHO_HINOS').AsString;
        if Trim(qrConfig.FieldByName('CAMINHO_DESTAQUES').AsString) <> '' then
          G_CaminhoDestaques := qrConfig.FieldByName('CAMINHO_DESTAQUES').AsString;
        G_MonitorPadrao := qrConfig.FieldByName('MONITOR_PADRAO').AsInteger;
      end;
      // Caminhos relativos sao resolvidos a partir da pasta do executavel
      if not ((Length(G_CaminhoHinos) >= 2) and ((G_CaminhoHinos[2] = ':') or (G_CaminhoHinos[1] = '\'))) then
        G_CaminhoHinos := ExpandFileName(ExtractFilePath(ParamStr(0)) + G_CaminhoHinos);
      if not ((Length(G_CaminhoDestaques) >= 2) and ((G_CaminhoDestaques[2] = ':') or (G_CaminhoDestaques[1] = '\'))) then
        G_CaminhoDestaques := ExpandFileName(ExtractFilePath(ParamStr(0)) + G_CaminhoDestaques);

      if qrConfig.FindField('TAM_FONT_DESTAQUES') <> nil then
      begin
        TamFontStr := Trim(qrConfig.FieldByName('TAM_FONT_DESTAQUES').AsString);
        if (TamFontStr <> '') and (StrToIntDef(TamFontStr, 0) > 0) then
          G_TamFontDestaques := TamFontStr;
      end;
      if (Trim(G_TamFontDestaques) = '') or (StrToIntDef(Trim(G_TamFontDestaques), 0) <= 0) then
        G_TamFontDestaques := '11';
    end;
  except
    on E: Exception do
      GravarLogSistema('CONFIGURACOES', 'ERRO_CARREGAR', E.Message);
  end;
end;

procedure TdmDados.SalvarConfiguracoes;
var
  Ini: TIniFile;
begin
  try
    Ini := TIniFile.Create(FIniFileName);
    try
      Ini.WriteString('DATABASE', 'Server', G_ServidorFB);
      Ini.WriteString('DATABASE', 'Database', G_BancoFB);
      Ini.WriteString('PATHS', 'Hinos', G_CaminhoHinos);
      Ini.WriteString('PATHS', 'Destaques', G_CaminhoDestaques);
      Ini.WriteInteger('PROJECTION', 'DefaultMonitor', G_MonitorPadrao);
      Ini.WriteString('FONT', 'Tamanho Fonte Destaques', G_TamFontDestaques);
      if Trim(G_GeminiApiKey) <> '' then
        Ini.WriteString('GEMINI', 'GeminiApiKey', ProtegerSegredo(G_GeminiApiKey, 'LETRAS_GEMINI_SEC_2026'))
      else
        Ini.WriteString('GEMINI', 'GeminiApiKey', '');
    finally
      Ini.Free;
    end;

    if cnMestre.Connected then
    begin
      qrConfig.Close;
      qrConfig.Open;
      if qrConfig.IsEmpty then
      begin
        qrConfig.Insert;
        qrConfig.FieldByName('ID_CONFIG').AsInteger := 1;
      end
      else
        qrConfig.Edit;

      { No computador adicional estes tres ficam so no .ini: gravar no banco
        trocaria a pasta e o telao do computador principal }
      if not G_PastasDesteComputador then
      begin
        qrConfig.FieldByName('CAMINHO_HINOS').AsString := G_CaminhoHinos;
        qrConfig.FieldByName('CAMINHO_DESTAQUES').AsString := G_CaminhoDestaques;
        qrConfig.FieldByName('MONITOR_PADRAO').AsInteger := G_MonitorPadrao;
      end;
      qrConfig.FieldByName('TAM_FONT_DESTAQUES').AsString := G_TamFontDestaques;
      qrConfig.Post;
      IB_Transaction1.CommitRetaining;
    end;
    SalvarConfigVMixIni;
  except
  end;
end;

function TdmDados.ObterHinariosSelecionados: string;
var
  qr: TIB_Query;
  Ini: TIniFile;
begin
  Result := '';
  try
    if cnMestre.Connected then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := cnMestre;
        qr.IB_Transaction := IB_Transaction1;
        qr.SQL.Text := 'SELECT HINARIOS_SELECIONADOS FROM CONFIGURACOES WHERE ID_CONFIG = 1';
        try
          qr.Open;
          if not qr.IsEmpty then
            Result := Trim(qr.FieldByName('HINARIOS_SELECIONADOS').AsString);
          qr.Close;
        except
        end;
      finally
        qr.Free;
      end;
    end;
  except
  end;

  if Result = '' then
  begin
    try
      Ini := TIniFile.Create(FIniFileName);
      try
        Result := Trim(Ini.ReadString('FILTROS_HINOS', 'HinariosSelecionados', ''));
      finally
        Ini.Free;
      end;
    except
    end;
  end;
end;

procedure TdmDados.SalvarHinariosSelecionados(const AHinariosPipe: string);
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
  Ini: TIniFile;
begin
  try
    Ini := TIniFile.Create(FIniFileName);
    try
      Ini.WriteString('FILTROS_HINOS', 'HinariosSelecionados', AHinariosPipe);
    finally
      Ini.Free;
    end;
  except
  end;

  try
    if cnMestre.Connected then
    begin
      Trans := TIB_Transaction.Create(nil);
      try
        Trans.IB_Connection := cnMestre;
        Trans.Isolation := tiCommitted;
        qr := TIB_Query.Create(nil);
        try
          qr.IB_Connection := cnMestre;
          qr.IB_Transaction := Trans;
          qr.SQL.Text := 'UPDATE CONFIGURACOES SET HINARIOS_SELECIONADOS = :H WHERE ID_CONFIG = 1';
          qr.ParamByName('H').AsString := AHinariosPipe;
          qr.ExecSQL;
          Trans.Commit;
        finally
          qr.Free;
        end;
      finally
        Trans.Free;
      end;
    end;
  except
  end;
end;

procedure TdmDados.AtualizarEstadoBloqueioOperador(const AIDOperador, ATentativas: Integer;
  const ABloqueadoAte: TDateTime);
var
  dsql: TIB_DSQL;
  Trans: TIB_Transaction;
begin
  if (not cnMestre.Connected) or (AIDOperador <= 0) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection := cnMestre;
      dsql.IB_Transaction := Trans;
      if ABloqueadoAte > 0 then
        dsql.SQL.Text :=
          'UPDATE OPERADORES SET TENTATIVAS_FALHAS = :P_TENT, BLOQUEADO_ATE = :P_BLOQ WHERE ID_OPERADOR = :P_ID'
      else
        dsql.SQL.Text :=
          'UPDATE OPERADORES SET TENTATIVAS_FALHAS = :P_TENT, BLOQUEADO_ATE = NULL WHERE ID_OPERADOR = :P_ID';
      try
        dsql.Prepare;
        dsql.ParamByName('P_TENT').AsInteger := ATentativas;
        dsql.ParamByName('P_ID').AsInteger := AIDOperador;
        if ABloqueadoAte > 0 then
          dsql.ParamByName('P_BLOQ').AsDateTime := ABloqueadoAte;
        dsql.Execute;
        Trans.Commit;
      except
        on E: Exception do
        begin
          if Trans.InTransaction then Trans.Rollback;
          GravarLogSistema('AUTENTICACAO', 'ERRO_BLOQUEIO', E.Message);
        end;
      end;
    finally
      dsql.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function TdmDados.AutenticarOperadorDetalhado(const AUsuario, ASenha: string;
  out AStatus: TAuthStatus; out AMensagem: string): Boolean;
var
  qrAuth: TIB_Query;
  TransAuth: TIB_Transaction;
  SenhaArmazenada, NovoHash: string;
  IDOp, Tentativas: Integer;
  BloqueadoAte: TDateTime;
  TemColBloqueio: Boolean;
begin
  Result := False;
  AStatus := asCredenciaisInvalidas;
  AMensagem := 'Usu'#225'rio ou senha inv'#225'lidos!';
  G_SegundosBloqueioLogin := 0;
  G_TentativasRestantesLogin := 0;

  if not cnMestre.Connected then
  begin
    if not ConectarBanco then
    begin
      AStatus := asErroConexao;
      if Trim(G_UltimoErroConexao) <> '' then
        AMensagem := 'Erro ao conectar ao banco Firebird: ' + G_UltimoErroConexao
      else
        AMensagem := 'Banco de dados desconectado. Verifique as configura'#231#245'es do servidor/caminho.';
      Exit;
    end;
  end;

  TransAuth := TIB_Transaction.Create(nil);
  try
    TransAuth.IB_Connection := cnMestre;
    TransAuth.Isolation := tiCommitted;
    qrAuth := TIB_Query.Create(nil);
    try
      qrAuth.IB_Connection := cnMestre;
      qrAuth.IB_Transaction := TransAuth;
      qrAuth.SQL.Text := 'SELECT * FROM OPERADORES ' +
                         'WHERE UPPER(USUARIO) = :P_USER AND ATIVO = ''S''';
      qrAuth.ParamByName('P_USER').AsString := UpperCase(Trim(AUsuario));
      try
        qrAuth.Open;
      except
        on E: Exception do
        begin
          AStatus := asErroConexao;
          AMensagem := 'Falha ao consultar operador: ' + E.Message;
          Exit;
        end;
      end;

    if not qrAuth.IsEmpty then
    begin
      IDOp := qrAuth.FieldByName('ID_OPERADOR').AsInteger;
      SenhaArmazenada := qrAuth.FieldByName('SENHA').AsString;
      TemColBloqueio := (qrAuth.FindField('TENTATIVAS_FALHAS') <> nil) and
                        (qrAuth.FindField('BLOQUEADO_ATE') <> nil);
      Tentativas := 0;
      BloqueadoAte := 0;
      if TemColBloqueio then
      begin
        Tentativas := qrAuth.FieldByName('TENTATIVAS_FALHAS').AsInteger;
        if not qrAuth.FieldByName('BLOQUEADO_ATE').IsNull then
          BloqueadoAte := qrAuth.FieldByName('BLOQUEADO_ATE').AsDateTime;
      end;

      if (BloqueadoAte > 0) and (Now < BloqueadoAte) then
      begin
        G_SegundosBloqueioLogin := Round((BloqueadoAte - Now) * 86400);
        if G_SegundosBloqueioLogin <= 0 then G_SegundosBloqueioLogin := 1;
        AStatus := asContaBloqueada;
        AMensagem := Format('Conta temporariamente bloqueada. Aguarde %d segundo(s).', [G_SegundosBloqueioLogin]);
        GravarLogSistema('AUTENTICACAO', 'LOGIN_BLOQUEADO',
          Format('Tentativa durante bloqueio persistente para operador: %s (%ds restantes)',
            [UpperCase(Trim(AUsuario)), G_SegundosBloqueioLogin]));
        qrAuth.Close;
        Exit;
      end;

      // Bloqueio anterior expirado reseta contador antes da nova checagem
      if (BloqueadoAte > 0) and (Now >= BloqueadoAte) then
        Tentativas := 0;

      if VerificarSenha(ASenha, SenhaArmazenada) then
      begin
        G_UsuarioLogado := qrAuth.FieldByName('USUARIO').AsString;
        G_NomeOperador  := qrAuth.FieldByName('NOME').AsString;
        G_Permissao     := qrAuth.FieldByName('PERMISSAO').AsString;
        Result := True;
        AStatus := asSucesso;
        AMensagem := '';

        // Migracao transparente: se for senha em texto claro legado, calcula o hash com salt individual e persiste
        if not EhHashSenhaValido(SenhaArmazenada) then
        begin
          NovoHash := GerarHashSenha(Trim(ASenha));
          ExecutarAtualizacaoSenhaOperador(IDOp, NovoHash);
          GravarLogSistema('SEGURANCA', 'UPGRADE_HASH_SENHA',
            'Senha legada do operador ' + G_UsuarioLogado + ' migrada para SHA-256 com Salt individual.');
        end;

        if TemColBloqueio and ((Tentativas > 0) or (BloqueadoAte > 0)) then
          AtualizarEstadoBloqueioOperador(IDOp, 0, 0);

        AtualizarUltimoAcessoOperador(IDOp);
        GravarLogSistema('AUTENTICACAO', 'LOGIN_SUCESSO',
          'Operador autenticado com sucesso: ' + G_UsuarioLogado + ' (Perfil: ' + G_Permissao + ')');
      end
      else
      begin
        Inc(Tentativas);
        if TemColBloqueio then
        begin
          if Tentativas >= 5 then
          begin
            BloqueadoAte := Now + (60.0 / 86400.0);
            AtualizarEstadoBloqueioOperador(IDOp, 0, BloqueadoAte);
            G_SegundosBloqueioLogin := 60;
            AStatus := asContaBloqueada;
            AMensagem := 'Muitas tentativas falhas. Bloqueado por 60 segundos.';
          end
          else
          begin
            AtualizarEstadoBloqueioOperador(IDOp, Tentativas, 0);
            G_TentativasRestantesLogin := 5 - Tentativas;
            if Tentativas >= 3 then
              AMensagem := Format('Usu'#225'rio ou senha inv'#225'lidos! (%d/5 tentativas)', [Tentativas]);
          end;
        end;
        GravarLogSistema('AUTENTICACAO', 'LOGIN_FALHA',
          'Senha incorreta para operador: ' + UpperCase(Trim(AUsuario)));
      end;
    end
    else
    begin
      GravarLogSistema('AUTENTICACAO', 'LOGIN_FALHA',
        'Tentativa de login para usuario inexistente ou inativo: ' + UpperCase(Trim(AUsuario)));
    end;
    qrAuth.Close;
    if TransAuth.InTransaction then
      TransAuth.Commit;
  finally
    qrAuth.Free;
  end;
  finally
    TransAuth.Free;
  end;
end;

function TdmDados.AutenticarOperador(const AUsuario, ASenha: string): Boolean;
var
  Status: TAuthStatus;
  Msg: string;
begin
  Result := AutenticarOperadorDetalhado(AUsuario, ASenha, Status, Msg);
end;

procedure TdmDados.GravarLogSistema(const AModulo, AAcao, ADetalhes: string);
var
  qrLog: TIB_DSQL;
  TransLog: TIB_Transaction;
  Usuario: string;
begin
  if not cnMestre.Connected then Exit;

  Usuario := Trim(G_UsuarioLogado);
  if Usuario = '' then
    Usuario := 'SISTEMA';

  TransLog := TIB_Transaction.Create(nil);
  try
    TransLog.IB_Connection := cnMestre;
    TransLog.Isolation := tiCommitted;

    qrLog := TIB_DSQL.Create(nil);
    try
      qrLog.IB_Connection := cnMestre;
      qrLog.IB_Transaction := TransLog;
      qrLog.SQL.Text :=
        'INSERT INTO LOG_SISTEMA (DATA_HORA, USUARIO, MODULO, ACAO, DETALHES) ' +
        'VALUES (CURRENT_TIMESTAMP, :P_USER, :P_MODULO, :P_ACAO, :P_DETALHES)';
      qrLog.ParamByName('P_USER').AsString := Copy(Usuario, 1, 50);
      qrLog.ParamByName('P_MODULO').AsString := Copy(AModulo, 1, 50);
      qrLog.ParamByName('P_ACAO').AsString := Copy(AAcao, 1, 100);
      qrLog.ParamByName('P_DETALHES').AsString := ADetalhes;

      try
        qrLog.Execute;
        TransLog.Commit;
      except
        if TransLog.InTransaction then
          TransLog.Rollback;
      end;
    finally
      qrLog.Free;
    end;
  finally
    TransLog.Free;
  end;
end;

procedure TdmDados.AtualizarUltimoAcessoOperador(const AIDOperador: Integer);
var
  dsql: TIB_DSQL;
  Trans: TIB_Transaction;
begin
  if (not cnMestre.Connected) or (AIDOperador <= 0) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection := cnMestre;
      dsql.IB_Transaction := Trans;
      dsql.SQL.Text := 'UPDATE OPERADORES SET ULTIMO_ACESSO = CURRENT_TIMESTAMP WHERE ID_OPERADOR = :P_ID';
      dsql.ParamByName('P_ID').AsInteger := AIDOperador;
      try
        dsql.Execute;
        Trans.Commit;
      except
        if Trans.InTransaction then Trans.Rollback;
      end;
    finally
      dsql.Free;
    end;
  finally
    Trans.Free;
  end;
end;

procedure TdmDados.ExecutarAtualizacaoSenhaOperador(const AIDOperador: Integer; const ANovoHash: string);
var
  dsql: TIB_DSQL;
  Trans: TIB_Transaction;
begin
  if (not cnMestre.Connected) or (AIDOperador <= 0) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection := cnMestre;
      dsql.IB_Transaction := Trans;
      dsql.SQL.Text := 'UPDATE OPERADORES SET SENHA = :P_SENHA WHERE ID_OPERADOR = :P_ID';
      dsql.ParamByName('P_SENHA').AsString := ANovoHash;
      dsql.ParamByName('P_ID').AsInteger := AIDOperador;
      try
        dsql.Execute;
        Trans.Commit;
      except
        if Trans.InTransaction then Trans.Rollback;
      end;
    finally
      dsql.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function TdmDados.ExportarDestaqueTXT(const ATitulo, APregador, ADescricao: string; var ANomeArquivo: string): Boolean;
var
  Texto: TStringList;
  CaminhoPasta, NomeArquivoLimpo, CaminhoCompleto: string;
  I: Integer;
begin
  Result := False;
  CaminhoPasta := G_CaminhoDestaques;
  if Trim(CaminhoPasta) = '' then
    CaminhoPasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';

  if not DirectoryExists(CaminhoPasta) then
    ForceDirectories(CaminhoPasta);

  // Se ja possui um arquivo TXT vinculado, reutiliza o mesmo arquivo e apenas grava as alteracoes
  if Trim(ANomeArquivo) <> '' then
  begin
    ANomeArquivo := ExtractFileName(Trim(ANomeArquivo));
    if ExtractFileExt(ANomeArquivo) = '' then
      ANomeArquivo := ANomeArquivo + '.txt';
  end
  else
  begin
    // Primeiro salvamento: gera o nome inicial unico baseado no timestamp e titulo
    //NomeArquivoLimpo := FormatDateTime('yyyy-mm-dd_hhnn', Now) + ' - ' + ATitulo;
    NomeArquivoLimpo := ATitulo;
    // Substitui caracteres invalidos para nome de arquivo
    for I := 1 to Length(NomeArquivoLimpo) do
    begin
      if NomeArquivoLimpo[I] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
        NomeArquivoLimpo[I] := '_';
    end;
    ANomeArquivo := NomeArquivoLimpo + '.txt';
  end;

  CaminhoCompleto := IncludeTrailingPathDelimiter(CaminhoPasta) + ANomeArquivo;

  Texto := TStringList.Create;
  try
    Texto.Add('================================================================================');
    Texto.Add('  IGREJA EVANG'#201'LICA TABERN'#193'CULO CRIST'#195'O - UBERL'#194'NDIA/MG');
    Texto.Add('  LETRAS UTILITY - DESTAQUES DO CULTO');
    Texto.Add('================================================================================');
    Texto.Add('T'#237'tulo: ' + ATitulo);
    Texto.Add('Data de Registro: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
    Texto.Add('Pregador / Obreiro: ' + APregador);
    Texto.Add('Operador de Letras: ' + G_NomeOperador + ' (' + G_UsuarioLogado + ')');
    Texto.Add('--------------------------------------------------------------------------------');
    Texto.Add('DESTAQUES E RESUMO DO CULTO:');
    Texto.Add('--------------------------------------------------------------------------------');
    Texto.Add(ADescricao);
    Texto.Add('');
    Texto.Add('================================================================================');
    Texto.SaveToFile(CaminhoCompleto);
    Result := FileExists(CaminhoCompleto);
  finally
    Texto.Free;
  end;
end;

function NormalizarTextoUTF8OuAnsi(const S: string): string;
var
  W: WideString;
  TemUTF8, InvalidoUTF8: Boolean;
  I, Len, Extra: Integer;
  B: Byte;
begin
  Result := S;
  if Result = '' then Exit;

  // Remove BOM UTF-8 se presente
  if (Length(Result) >= 3) and (Result[1] = #$EF) and (Result[2] = #$BB) and (Result[3] = #$BF) then
    Delete(Result, 1, 3);

  TemUTF8 := False;
  InvalidoUTF8 := False;
  Extra := 0;
  I := 1;
  Len := Length(Result);
  while I <= Len do
  begin
    B := Byte(Result[I]);
    if B >= $80 then
    begin
      if (B and $E0) = $C0 then
        Extra := 1
      else if (B and $F0) = $E0 then
        Extra := 2
      else if (B and $F8) = $F0 then
        Extra := 3
      else
      begin
        InvalidoUTF8 := True;
        Break;
      end;

      if I + Extra > Len then
      begin
        InvalidoUTF8 := True;
        Break;
      end;

      while Extra > 0 do
      begin
        Inc(I);
        if (Byte(Result[I]) and $C0) <> $80 then
        begin
          InvalidoUTF8 := True;
          Break;
        end;
        Dec(Extra);
      end;
      if InvalidoUTF8 then Break;
      TemUTF8 := True;
    end;
    Inc(I);
  end;

  if TemUTF8 and (not InvalidoUTF8) then
  begin
    W := UTF8Decode(Result);
    if W <> '' then
      Result := AnsiString(W);
  end;
end;

function ExtrairDataDoArquivoOuTexto(const ADataTexto, ANomeArquivo: string; AFallbackDate: TDateTime): TDateTime;
var
  Ano, Mes, Dia: Word;
  S: string;
begin
  Result := Trunc(AFallbackDate);
  S := Trim(ADataTexto);
  // Tenta formato dd/mm/yyyy
  if (Length(S) >= 10) and (S[3] in ['/', '.', '-']) and (S[6] in ['/', '.', '-']) then
  begin
    Dia := StrToIntDef(Copy(S, 1, 2), 0);
    Mes := StrToIntDef(Copy(S, 4, 2), 0);
    Ano := StrToIntDef(Copy(S, 7, 4), 0);
    if (Ano >= 1990) and (Mes in [1..12]) and (Dia in [1..31]) then
    begin
      try
        Result := EncodeDate(Ano, Mes, Dia);
        Exit;
      except
      end;
    end;
  end;

  // Tenta formato yyyy-mm-dd no inicio do nome do arquivo (Ex: 2026-11-04_1957 - ...)
  S := Trim(ANomeArquivo);
  if (Length(S) >= 10) and (S[5] in ['-', '.', '_']) and (S[8] in ['-', '.', '_']) then
  begin
    Ano := StrToIntDef(Copy(S, 1, 4), 0);
    Mes := StrToIntDef(Copy(S, 6, 2), 0);
    Dia := StrToIntDef(Copy(S, 9, 2), 0);
    if (Ano >= 1990) and (Mes in [1..12]) and (Dia in [1..31]) then
    begin
      try
        Result := EncodeDate(Ano, Mes, Dia);
        Exit;
      except
      end;
    end;
  end;
end;

function TdmDados.ImportarDestaquesTXT(out AQtdImportados, AQtdAtualizados: Integer; out AErro: string): Boolean;
var
  Pasta, NomeArq, CaminhoArq, Linha, LinhaTrim: string;
  TitExtraido, PregExtraido, DataTxtExtraida, CorpoExtraido: string;
  DataCulto: TDateTime;
  SR: TSearchRec;
  Linhas, CorpoLinhas: TStringList;
  I, IdxInicioCorpo, IdxFimCorpo, IdExistente, NovoId: Integer;
  TemCabecalhoSistema: Boolean;
  qrBusca, qrWrite: TIB_Query;
begin
  Result := False;
  AQtdImportados := 0;
  AQtdAtualizados := 0;
  AErro := '';

  Pasta := ExcludeTrailingPathDelimiter(Trim(G_CaminhoDestaques));
  if Pasta = '' then
    Pasta := ExtractFilePath(ParamStr(0)) + 'DESTAQUES';

  if not DirectoryExists(Pasta) then
  begin
    AErro := 'A pasta configurada para os Destaques n'#227'o existe:' + #13#10 + Pasta;
    Exit;
  end;

  if not cnMestre.Connected then
  begin
    AErro := 'Sem conex'#227'o com o banco de dados Firebird.';
    Exit;
  end;

  ExibirAguarde(True, 'Importando Destaques em TXT...',
    'Lendo arquivos de anota'#231#245'es da pasta "' + Pasta + '"...');
  Linhas := TStringList.Create;
  CorpoLinhas := TStringList.Create;
  qrBusca := TIB_Query.Create(nil);
  qrWrite := TIB_Query.Create(nil);
  try
    qrBusca.IB_Connection := cnMestre;
    qrBusca.IB_Transaction := IB_Transaction1;
    qrWrite.IB_Connection := cnMestre;
    qrWrite.IB_Transaction := IB_Transaction1;

    if FindFirst(IncludeTrailingPathDelimiter(Pasta) + '*.txt', faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Attr and faDirectory) <> 0 then
            Continue;

          NomeArq := SR.Name;
          CaminhoArq := IncludeTrailingPathDelimiter(Pasta) + NomeArq;
          AtualizarAguarde('Importando Destaques em TXT...', 'Processando arquivo: ' + NomeArq);

          Linhas.Clear;
          CorpoLinhas.Clear;
          Linhas.LoadFromFile(CaminhoArq);
          Linhas.Text := NormalizarTextoUTF8OuAnsi(Linhas.Text);

          TitExtraido := '';
          PregExtraido := '';
          DataTxtExtraida := '';
          TemCabecalhoSistema := False;
          IdxInicioCorpo := 0;

          for I := 0 to Linhas.Count - 1 do
          begin
            Linha := Linhas[I];
            LinhaTrim := Trim(Linha);

            if (Pos('T'#237'tulo:', LinhaTrim) = 1) or (Pos('Titulo:', LinhaTrim) = 1) or (Pos('Ttulo:', LinhaTrim) = 1) then
              TitExtraido := Trim(Copy(LinhaTrim, Pos(':', LinhaTrim) + 1, MaxInt))
            else if Pos('Data de Registro:', LinhaTrim) = 1 then
              DataTxtExtraida := Trim(Copy(LinhaTrim, Pos(':', LinhaTrim) + 1, MaxInt))
            else if Pos('Pregador / Obreiro:', LinhaTrim) = 1 then
              PregExtraido := Trim(Copy(LinhaTrim, Pos(':', LinhaTrim) + 1, MaxInt))
            else if Pos('DESTAQUES E RESUMO DO CULTO:', UpperCase(LinhaTrim)) > 0 then
            begin
              TemCabecalhoSistema := True;
              IdxInicioCorpo := I + 1;
              if (IdxInicioCorpo < Linhas.Count) and (Pos('---', Trim(Linhas[IdxInicioCorpo])) = 1) then
                Inc(IdxInicioCorpo);
              Break;
            end;
          end;

          if TemCabecalhoSistema then
          begin
            IdxFimCorpo := Linhas.Count - 1;
            while (IdxFimCorpo >= IdxInicioCorpo) and
                  ((Trim(Linhas[IdxFimCorpo]) = '') or (Pos('========', Trim(Linhas[IdxFimCorpo])) = 1)) do
              Dec(IdxFimCorpo);

            for I := IdxInicioCorpo to IdxFimCorpo do
              CorpoLinhas.Add(Linhas[I]);
            CorpoExtraido := CorpoLinhas.Text;
          end
          else
          begin
            CorpoExtraido := Linhas.Text;
          end;

          // Se nao tinha titulo no cabecalho, extrai do nome do arquivo
          if Trim(TitExtraido) = '' then
          begin
            TitExtraido := ChangeFileExt(NomeArq, '');
            // Remove prefixo yyyy-mm-dd_hhnn - se existir
            if (Length(TitExtraido) > 18) and (TitExtraido[5] = '-') and (TitExtraido[8] = '-') and
               (Pos(' - ', TitExtraido) in [14..20]) then
              TitExtraido := Trim(Copy(TitExtraido, Pos(' - ', TitExtraido) + 3, MaxInt));
          end;

          if Trim(TitExtraido) = '' then
            TitExtraido := ChangeFileExt(NomeArq, '');

          DataCulto := ExtrairDataDoArquivoOuTexto(DataTxtExtraida, NomeArq, FileDateToDateTime(SR.Time));

          // Verifica se ja existe pelo nome do arquivo TXT ou pelo mesmo Titulo
          IdExistente := 0;
          qrBusca.Close;
          qrBusca.SQL.Text := 'SELECT FIRST 1 ID_DESTAQUE FROM DESTAQUES WHERE UPPER(ARQUIVO_TXT) = :P_ARQ OR UPPER(TITULO) = :P_TIT';
          qrBusca.ParamByName('P_ARQ').AsString := UpperCase(Copy(NomeArq, 1, 255));
          qrBusca.ParamByName('P_TIT').AsString := UpperCase(Copy(TitExtraido, 1, 150));
          qrBusca.Open;
          if not qrBusca.IsEmpty then
            IdExistente := qrBusca.FieldByName('ID_DESTAQUE').AsInteger;
          qrBusca.Close;

          if IdExistente > 0 then
          begin
            qrWrite.SQL.Text :=
              'UPDATE DESTAQUES SET TITULO = :P_TIT, PREGADOR = :P_PREG, DESCRICAO = :P_DESC, ' +
              'DATA_CULTO = :P_DATA, ARQUIVO_TXT = :P_ARQ WHERE ID_DESTAQUE = :P_ID';
            qrWrite.ParamByName('P_ID').AsInteger := IdExistente;
            qrWrite.ParamByName('P_TIT').AsString := Copy(TitExtraido, 1, 150);
            qrWrite.ParamByName('P_PREG').AsString := Copy(PregExtraido, 1, 150);
            qrWrite.ParamByName('P_DESC').AsString := TrimRight(CorpoExtraido);
            qrWrite.ParamByName('P_DATA').AsDateTime := DataCulto;
            qrWrite.ParamByName('P_ARQ').AsString := Copy(NomeArq, 1, 255);
            qrWrite.ExecSQL;
            Inc(AQtdAtualizados);
          end
          else
          begin
            NovoId := ObterProximoID('GEN_DESTAQUES_ID');
            qrWrite.SQL.Text :=
              'INSERT INTO DESTAQUES (ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT) ' +
              'VALUES (:P_ID, :P_TIT, :P_PREG, :P_DESC, :P_DATA, CURRENT_TIMESTAMP, :P_ARQ)';
            qrWrite.ParamByName('P_ID').AsInteger := NovoId;
            qrWrite.ParamByName('P_TIT').AsString := Copy(TitExtraido, 1, 150);
            qrWrite.ParamByName('P_PREG').AsString := Copy(PregExtraido, 1, 150);
            qrWrite.ParamByName('P_DESC').AsString := TrimRight(CorpoExtraido);
            qrWrite.ParamByName('P_DATA').AsDateTime := DataCulto;
            qrWrite.ParamByName('P_ARQ').AsString := Copy(NomeArq, 1, 255);
            qrWrite.ExecSQL;
            Inc(AQtdImportados);
          end;
        until FindNext(SR) <> 0;
      finally
        SysUtils.FindClose(SR);
      end;
    end;

    IB_Transaction1.CommitRetaining;
    if qrDestaques.Active then
    begin
      qrDestaques.Close;
      qrDestaques.Open;
    end
    else
      qrDestaques.Open;

    Result := True;
  except
    on E: Exception do
    begin
      AErro := E.Message;
      Result := False;
    end;
  end;

  qrWrite.Free;
  qrBusca.Free;
  CorpoLinhas.Free;
  Linhas.Free;
  ExibirAguarde(False);
end;

function TdmDados.AbrirArquivoPowerPoint(const ACaminho: string): Boolean;
var
  CaminhoFinal: string;
  Res: Cardinal;
begin
  Result := False;
  if FileExists(ACaminho) then
    CaminhoFinal := ACaminho
  else if FileExists(IncludeTrailingPathDelimiter(G_CaminhoHinos) + ACaminho) then
    CaminhoFinal := IncludeTrailingPathDelimiter(G_CaminhoHinos) + ACaminho
  else
  begin
    // Tenta caminho relativo com base no diretorio da aplicacao
    CaminhoFinal := ExtractFilePath(ParamStr(0)) + ACaminho;
    if not FileExists(CaminhoFinal) then
    begin
      // Tenta com base na pasta configurada de Hinos
      CaminhoFinal := IncludeTrailingPathDelimiter(G_CaminhoHinos) + ExtractFileName(ACaminho);
    end;
  end;

  if FileExists(CaminhoFinal) then
  begin
    Res := ShellExecute(0, 'open', PChar(CaminhoFinal), nil, nil, SW_SHOWNORMAL);
    Result := (Res > 32);
  end;
end;

function TdmDados.SincronizarHinosTsvNoBanco(ALinhas: TStrings;
  out AQtd, AQtdIns, AQtdUpd, AQtdDel: Integer; out AErro: string): Boolean;
type
  THinoSnap = record
    IdHino: Integer;
    CamKey: string;
    CamRaw: string;
    Numero: string;
    Titulo: string;
    Autor: string;
    Pasta: string;
    Letra: string;
    MTimeInt: Integer;
    TamanhoInt: Integer;
    Seen: Boolean;
  end;
var
  Snaps: array of THinoSnap;
  KeyIndex: TStringList;
  DupIds: TList;
  qrRead, qrUpd, qrIns, qrDel: TIB_Query;
  I, J, K, N, IdxPos, NovoMTime, NovoTam: Integer;
  Linha, CamKey, LetraNorm: string;
  Campos: array[0..7] of string;
  Alterado, TemColsInc: Boolean;
begin
  Result := False;
  AQtd := 0;
  AQtdIns := 0;
  AQtdUpd := 0;
  AQtdDel := 0;
  AErro := '';
  if (not cnMestre.Connected) or (ALinhas = nil) then Exit;

  if qrHinos.Active then
    qrHinos.Close;
  if IB_Transaction1.InTransaction then
    IB_Transaction1.Commit;

  KeyIndex := TStringList.Create;
  DupIds := TList.Create;
  qrRead := TIB_Query.Create(nil);
  qrUpd := TIB_Query.Create(nil);
  qrIns := TIB_Query.Create(nil);
  qrDel := TIB_Query.Create(nil);
  try
    KeyIndex.Sorted := True;
    KeyIndex.Duplicates := dupIgnore;
    KeyIndex.CaseSensitive := False;

    qrRead.IB_Connection := cnMestre;
    qrRead.IB_Transaction := IB_Transaction1;
    qrUpd.IB_Connection := cnMestre;
    qrUpd.IB_Transaction := IB_Transaction1;
    qrIns.IB_Connection := cnMestre;
    qrIns.IB_Transaction := IB_Transaction1;
    qrDel.IB_Connection := cnMestre;
    qrDel.IB_Transaction := IB_Transaction1;

    try
      TemColsInc := CampoExiste('HINOS', 'ARQ_MTIME') and CampoExiste('HINOS', 'ARQ_TAMANHO');
      if TemColsInc then
        qrRead.SQL.Text := 'SELECT ID_HINO, CAMINHO_ARQUIVO, NUMERO, TITULO, AUTOR, PASTA, LETRA_TEXTO, ' +
                           'COALESCE(ARQ_MTIME, 0) AS ARQ_MTIME, COALESCE(ARQ_TAMANHO, 0) AS ARQ_TAMANHO ' +
                           'FROM HINOS ORDER BY ID_HINO'
      else
        qrRead.SQL.Text := 'SELECT ID_HINO, CAMINHO_ARQUIVO, NUMERO, TITULO, AUTOR, PASTA, LETRA_TEXTO FROM HINOS ORDER BY ID_HINO';
      qrRead.Open;
      while not qrRead.Eof do
      begin
        CamKey := UpperCase(Trim(qrRead.FieldByName('CAMINHO_ARQUIVO').AsString));
        if (CamKey <> '') and KeyIndex.Find(CamKey, IdxPos) then
          DupIds.Add(Pointer(qrRead.FieldByName('ID_HINO').AsInteger))
        else
        begin
          N := Length(Snaps);
          SetLength(Snaps, N + 1);
          Snaps[N].IdHino := qrRead.FieldByName('ID_HINO').AsInteger;
          Snaps[N].CamKey := CamKey;
          Snaps[N].CamRaw := Trim(qrRead.FieldByName('CAMINHO_ARQUIVO').AsString);
          Snaps[N].Numero := Trim(qrRead.FieldByName('NUMERO').AsString);
          Snaps[N].Titulo := Trim(qrRead.FieldByName('TITULO').AsString);
          Snaps[N].Autor := Trim(qrRead.FieldByName('AUTOR').AsString);
          Snaps[N].Pasta := Trim(qrRead.FieldByName('PASTA').AsString);
          Snaps[N].Letra := qrRead.FieldByName('LETRA_TEXTO').AsString;
          if TemColsInc then
          begin
            Snaps[N].MTimeInt := qrRead.FieldByName('ARQ_MTIME').AsInteger;
            Snaps[N].TamanhoInt := qrRead.FieldByName('ARQ_TAMANHO').AsInteger;
          end
          else
          begin
            Snaps[N].MTimeInt := 0;
            Snaps[N].TamanhoInt := 0;
          end;
          Snaps[N].Seen := False;
          if CamKey <> '' then
            KeyIndex.AddObject(CamKey, TObject(N));
        end;
        qrRead.Next;
      end;
      qrRead.Close;

      if TemColsInc then
      begin
        qrUpd.SQL.Text := 'UPDATE HINOS SET NUMERO = :P_NUM, TITULO = :P_TIT, AUTOR = :P_AUT, ' +
                          'PASTA = :P_PASTA, CAMINHO_ARQUIVO = :P_CAM, LETRA_TEXTO = :P_LETRA, ' +
                          'ARQ_MTIME = :P_MTIME, ARQ_TAMANHO = :P_TAM ' +
                          'WHERE ID_HINO = :P_ID';
        qrIns.SQL.Text := 'INSERT INTO HINOS (NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO, ARQ_MTIME, ARQ_TAMANHO) ' +
                          'VALUES (:P_NUM, :P_TIT, :P_AUT, :P_PASTA, :P_CAM, :P_LETRA, :P_MTIME, :P_TAM)';
      end
      else
      begin
        qrUpd.SQL.Text := 'UPDATE HINOS SET NUMERO = :P_NUM, TITULO = :P_TIT, AUTOR = :P_AUT, ' +
                          'PASTA = :P_PASTA, CAMINHO_ARQUIVO = :P_CAM, LETRA_TEXTO = :P_LETRA ' +
                          'WHERE ID_HINO = :P_ID';
        qrIns.SQL.Text := 'INSERT INTO HINOS (NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO) ' +
                          'VALUES (:P_NUM, :P_TIT, :P_AUT, :P_PASTA, :P_CAM, :P_LETRA)';
      end;
      qrDel.SQL.Text := 'DELETE FROM HINOS WHERE ID_HINO = :P_ID';

      for I := 0 to ALinhas.Count - 1 do
      begin
        if (I mod 50 = 0) and (FormAguarde <> nil) then
          AtualizarAguarde('Gravando Hinos no Banco de Dados...',
            Format('Sincronizando hino %d de %d...', [I + 1, ALinhas.Count]));

        Linha := ALinhas[I];
        if Trim(Linha) = '' then
          Continue;
        for J := 0 to 7 do
          Campos[J] := '';
        N := 0;
        K := 1;
        for J := 1 to Length(Linha) do
          if Linha[J] = #9 then
          begin
            if N < 7 then
              Campos[N] := Copy(Linha, K, J - K);
            Inc(N);
            K := J + 1;
          end;
        if (N <> 5) and (N <> 7) then
          Continue;
        Campos[N] := Copy(Linha, K, MaxInt);

        CamKey := UpperCase(Trim(Campos[4]));
        if CamKey = '' then
          Continue;
        LetraNorm := StringReplace(Campos[5], #1, #13#10, [rfReplaceAll]);
        NovoMTime := StrToIntDef(Trim(Campos[6]), 0);
        NovoTam := StrToIntDef(Trim(Campos[7]), 0);

        if KeyIndex.Find(CamKey, IdxPos) then
        begin
          K := Integer(KeyIndex.Objects[IdxPos]);
          Snaps[K].Seen := True;
          Alterado := (Snaps[K].Numero <> Trim(Campos[0])) or
                      (Snaps[K].Titulo <> Trim(Campos[1])) or
                      (Snaps[K].Autor <> Trim(Campos[2])) or
                      (Snaps[K].Pasta <> Trim(Campos[3])) or
                      (Snaps[K].CamRaw <> Trim(Campos[4])) or
                      (Snaps[K].Letra <> LetraNorm) or
                      (TemColsInc and (NovoTam > 0) and
                       ((Snaps[K].MTimeInt <> NovoMTime) or (Snaps[K].TamanhoInt <> NovoTam)));
          if Alterado then
          begin
            qrUpd.ParamByName('P_ID').AsInteger := Snaps[K].IdHino;
            qrUpd.ParamByName('P_NUM').AsString := Copy(Trim(Campos[0]), 1, 10);
            qrUpd.ParamByName('P_TIT').AsString := Copy(Trim(Campos[1]), 1, 150);
            qrUpd.ParamByName('P_AUT').AsString := Copy(Trim(Campos[2]), 1, 150);
            qrUpd.ParamByName('P_PASTA').AsString := Copy(Trim(Campos[3]), 1, 150);
            qrUpd.ParamByName('P_CAM').AsString := Copy(Trim(Campos[4]), 1, 300);
            qrUpd.ParamByName('P_LETRA').AsString := LetraNorm;
            if TemColsInc then
            begin
              qrUpd.ParamByName('P_MTIME').AsInteger := NovoMTime;
              qrUpd.ParamByName('P_TAM').AsInteger := NovoTam;
            end;
            qrUpd.ExecSQL;
            Inc(AQtdUpd);
          end;
        end
        else
        begin
          qrIns.ParamByName('P_NUM').AsString := Copy(Trim(Campos[0]), 1, 10);
          qrIns.ParamByName('P_TIT').AsString := Copy(Trim(Campos[1]), 1, 150);
          qrIns.ParamByName('P_AUT').AsString := Copy(Trim(Campos[2]), 1, 150);
          qrIns.ParamByName('P_PASTA').AsString := Copy(Trim(Campos[3]), 1, 150);
          qrIns.ParamByName('P_CAM').AsString := Copy(Trim(Campos[4]), 1, 300);
          qrIns.ParamByName('P_LETRA').AsString := LetraNorm;
          if TemColsInc then
          begin
            qrIns.ParamByName('P_MTIME').AsInteger := NovoMTime;
            qrIns.ParamByName('P_TAM').AsInteger := NovoTam;
          end;
          qrIns.ExecSQL;
          Inc(AQtdIns);
        end;
        Inc(AQtd);
      end;

      for I := 0 to DupIds.Count - 1 do
      begin
        qrDel.ParamByName('P_ID').AsInteger := Integer(DupIds[I]);
        qrDel.ExecSQL;
        Inc(AQtdDel);
      end;

      { O computador adicional so acrescenta e atualiza: um hino que falta na pasta
        dele continua existindo no computador principal, entao nao sai do banco }
      if not G_PastasDesteComputador then
      for I := 0 to High(Snaps) do
      begin
        if not Snaps[I].Seen then
        begin
          { Preserva apenas arquivos externos explicitos fora de G_CaminhoHinos que ainda existam em disco }
          if ((Pos(':\', Snaps[I].CamRaw) > 0) or (Copy(Snaps[I].CamRaw, 1, 2) = '\\')) and
             FileExists(Snaps[I].CamRaw) then
            Continue;
          qrDel.ParamByName('P_ID').AsInteger := Snaps[I].IdHino;
          qrDel.ExecSQL;
          Inc(AQtdDel);
        end;
      end;

      IB_Transaction1.Commit;
      Result := True;
    except
      on E: Exception do
      begin
        AErro := E.Message;
        if IB_Transaction1.InTransaction then
          IB_Transaction1.Rollback;
      end;
    end;
  finally
    qrDel.Free;
    qrIns.Free;
    qrUpd.Free;
    qrRead.Free;
    DupIds.Free;
    KeyIndex.Free;
  end;
end;

function TdmDados.LocalizarHinoPorCaminho(const ACaminho: string; out AIdHino: Integer): Boolean;
var
  CamNorm, CamRel, Raiz: string;
  qr: TIB_Query;
begin
  Result := False;
  AIdHino := 0;
  CamNorm := StringReplace(Trim(ACaminho), '/', '\', [rfReplaceAll]);
  if CamNorm = '' then Exit;

  CamRel := CamNorm;
  Raiz := ExcludeTrailingPathDelimiter(Trim(G_CaminhoHinos));
  if (Raiz <> '') and SameText(Copy(CamNorm, 1, Length(Raiz)), Raiz) and
     (Length(CamNorm) > Length(Raiz) + 1) then
    CamRel := Copy(CamNorm, Length(Raiz) + 2, MaxInt);

  if cnMestre.Connected then
  begin
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := cnMestre;
      qr.IB_Transaction := IB_Transaction1;
      qr.SQL.Text := 'SELECT FIRST 1 ID_HINO FROM HINOS ' +
                     'WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(:P1) ' +
                     '   OR UPPER(CAMINHO_ARQUIVO) = UPPER(:P2)';
      qr.ParamByName('P1').AsString := Copy(CamRel, 1, 300);
      qr.ParamByName('P2').AsString := Copy(CamNorm, 1, 300);
      qr.Open;
      if not qr.IsEmpty then
      begin
        AIdHino := qr.FieldByName('ID_HINO').AsInteger;
        Result := AIdHino > 0;
      end;
    finally
      qr.Free;
    end;
  end;

  if Result and qrHinos.Active then
    qrHinos.Locate('ID_HINO', AIdHino, []);
end;

function TdmDados.ExtratorLetraDesatualizado: Boolean;
var
  Ini: TIniFile;
begin
  { No computador adicional as letras ja vem prontas do banco: quem regrava e o principal }
  Result := False;
  if G_PastasDesteComputador then Exit;
  Ini := TIniFile.Create(FIniFileName);
  try
    Result := Ini.ReadInteger('HINOS', 'ExtratorLetraVersao', 1) < HINO_EXTRATOR_LETRA_VERSAO;
  finally
    Ini.Free;
  end;
end;

function TdmDados.ReindexarHinos(out AQtd: Integer; out AErro: string): Boolean;
var
  Pasta: string;
  Linhas: TStringList;
  Existentes: THinoScanSnapArray;
  qrSnap: TIB_Query;
  N, QtdCache, QtdLidos, QtdIns, QtdUpd, QtdDel: Integer;
  TemColsInc, ForcarReleitura: Boolean;
  Ini: TIniFile;
begin
  Result := False;
  AQtd := 0;
  AErro := '';

  { Se a extracao de letra mudou desde a ultima reindexacao, ignora o cache
    incremental para que todos os PPTX sejam relidos uma vez. }
  ForcarReleitura := ExtratorLetraDesatualizado;

  Pasta := ExcludeTrailingPathDelimiter(Trim(G_CaminhoHinos));
  if (Pasta = '') or not DirectoryExists(Pasta) then
  begin
    AErro := 'A pasta dos hinos nao existe: ' + Pasta;
    Exit;
  end;
  if not cnMestre.Connected then
  begin
    AErro := 'Sem conexao com o banco de dados.';
    Exit;
  end;

  ExibirAguarde(True, 'Sincronizando Hinos Incrementalmente...',
    'Verificando altera'#231#245'es em mem'#243'ria (Engine ZIP Nativa)...');
  SetLength(Existentes, 0);
  Linhas := TStringList.Create;
  qrSnap := TIB_Query.Create(nil);
  try
    qrSnap.IB_Connection := cnMestre;
    qrSnap.IB_Transaction := IB_Transaction1;
    TemColsInc := CampoExiste('HINOS', 'ARQ_MTIME') and CampoExiste('HINOS', 'ARQ_TAMANHO');
    if TemColsInc then
    begin
      qrSnap.SQL.Text :=
        'SELECT CAMINHO_ARQUIVO, NUMERO, TITULO, AUTOR, PASTA, LETRA_TEXTO, ' +
        'COALESCE(ARQ_MTIME, 0) AS ARQ_MTIME, COALESCE(ARQ_TAMANHO, 0) AS ARQ_TAMANHO ' +
        'FROM HINOS';
      qrSnap.Open;
      while not qrSnap.Eof do
      begin
        N := Length(Existentes);
        SetLength(Existentes, N + 1);
        Existentes[N].CamRaw := Trim(qrSnap.FieldByName('CAMINHO_ARQUIVO').AsString);
        Existentes[N].CamKey := UpperCase(Existentes[N].CamRaw);
        Existentes[N].Numero := Trim(qrSnap.FieldByName('NUMERO').AsString);
        Existentes[N].Titulo := Trim(qrSnap.FieldByName('TITULO').AsString);
        Existentes[N].Autor := Trim(qrSnap.FieldByName('AUTOR').AsString);
        Existentes[N].Pasta := Trim(qrSnap.FieldByName('PASTA').AsString);
        Existentes[N].Letra := qrSnap.FieldByName('LETRA_TEXTO').AsString;
        Existentes[N].MTimeInt := qrSnap.FieldByName('ARQ_MTIME').AsInteger;
        Existentes[N].TamanhoInt := qrSnap.FieldByName('ARQ_TAMANHO').AsInteger;
        if ForcarReleitura then
          Existentes[N].MTimeInt := 0; // nunca bate com o mtime do arquivo
        qrSnap.Next;
      end;
      qrSnap.Close;
    end;

    if not EscanearHinosIncrementalNativo(Pasta, Existentes, Linhas,
         AQtd, QtdCache, QtdLidos, AErro) then
      Exit;

    AtualizarAguarde('Atualizando Banco Firebird...',
      Format('%d em cache instant'#226'neo | %d lido(s) do disco...', [QtdCache, QtdLidos]));

    Result := SincronizarHinosTsvNoBanco(Linhas, AQtd, QtdIns, QtdUpd, QtdDel, AErro);
    if Result and ForcarReleitura then
    begin
      Ini := TIniFile.Create(FIniFileName);
      try
        Ini.WriteInteger('HINOS', 'ExtratorLetraVersao', HINO_EXTRATOR_LETRA_VERSAO);
      finally
        Ini.Free;
      end;
    end;
    qrHinos.Open;
  finally
    qrSnap.Free;
    Linhas.Free;
    SetLength(Existentes, 0);
    ExibirAguarde(False);
  end;
end;

procedure TdmDados.ExtrairDadosNomeHino(const ANomeHino: string; out ANumero, ATituloLimpo, ANomeArquivoPPTX: string);
var
  S, Digitos: string;
  I: Integer;
begin
  S := Trim(ANomeHino);
  Digitos := '';
  I := 1;
  while (I <= Length(S)) and (S[I] in ['0'..'9']) do
  begin
    Digitos := Digitos + S[I];
    Inc(I);
  end;

  if Digitos <> '' then
  begin
    while Length(Digitos) < 3 do
      Digitos := '0' + Digitos;
    ANumero := Copy(Digitos, 1, 10);
    ATituloLimpo := Trim(Copy(S, I, MaxInt));
    if (ATituloLimpo <> '') and (ATituloLimpo[1] = '-') then
      ATituloLimpo := Trim(Copy(ATituloLimpo, 2, MaxInt));
    if SameText(Copy(ATituloLimpo, 1, 6), 'Hino -') then
      ATituloLimpo := Trim(Copy(ATituloLimpo, 7, MaxInt));
    if ATituloLimpo = '' then
      ATituloLimpo := S;
    ANomeArquivoPPTX := ANumero + ' - Hino - ' + ATituloLimpo;
  end
  else
  begin
    ANumero := '000';
    ATituloLimpo := S;
    if SameText(Copy(ATituloLimpo, 1, 6), 'Hino -') then
      ATituloLimpo := Trim(Copy(ATituloLimpo, 7, MaxInt));
    if ATituloLimpo = '' then
      ATituloLimpo := 'NOMEAR';
    ANomeArquivoPPTX := 'Hino - ' + ATituloLimpo;
  end;

  for I := 1 to Length(ANomeArquivoPPTX) do
  begin
    if ANomeArquivoPPTX[I] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      ANomeArquivoPPTX[I] := '_';
  end;

  ANomeArquivoPPTX := ANomeArquivoPPTX + '.pptx';
end;

function TdmDados.GerarPowerPointHino(const ANomeHino, AAutor, ALetra, APastaDestino: string;
  out ACaminhoGerado: string; out AErro: string): Boolean;
var
  Template, PastaFinal, Num, TitLimpo, NomeArq, AutorFinal: string;
begin
  Result := False;
  ACaminhoGerado := '';
  AErro := '';

  Template := ExtractFilePath(ParamStr(0)) + 'template_hino.pptx';
  if not FileExists(Template) then
  begin
    AErro := 'Arquivo template_hino.pptx n'#227'o encontrado na pasta do sistema.';
    Exit;
  end;

  PastaFinal := ExcludeTrailingPathDelimiter(Trim(APastaDestino));
  if PastaFinal = '' then
    PastaFinal := ExcludeTrailingPathDelimiter(Trim(G_CaminhoHinos));
  if PastaFinal = '' then
    PastaFinal := ExtractFilePath(ParamStr(0)) + 'HINOS';

  if not DirectoryExists(PastaFinal) then
  begin
    if not ForceDirectories(PastaFinal) then
    begin
      AErro := 'N'#227'o foi poss'#237'vel criar a pasta de destino: ' + PastaFinal;
      Exit;
    end;
  end;

  ExtrairDadosNomeHino(ANomeHino, Num, TitLimpo, NomeArq);
  ACaminhoGerado := IncludeTrailingPathDelimiter(PastaFinal) + NomeArq;

  AutorFinal := Trim(AAutor);
  if AutorFinal = '' then
    AutorFinal := 'Desconhecido';

  Result := GerarPptxHinoNativo(Template, Trim(ANomeHino), AutorFinal, ALetra,
    ACaminhoGerado, AErro) and FileExists(ACaminhoGerado);
end;

function TdmDados.RegistrarHinoNoBanco(const ANomeHino, AAutor, ALetra, ACaminhoArquivo: string;
  out AErro: string): Boolean;
var
  Num, TitLimpo, NomeArq, AutorFinal, PastaNome, CaminhoRel, RaizHinos, LetraLimpa: string;
  qr: TIB_Query;
  SR: TSearchRec;
  MTimeVal, TamVal: Integer;
  TemColsInc: Boolean;
begin
  Result := False;
  AErro := '';
  if not cnMestre.Connected then
  begin
    AErro := 'Sem conex'#227'o com o banco de dados Firebird.';
    Exit;
  end;

  ExtrairDadosNomeHino(ANomeHino, Num, TitLimpo, NomeArq);
  AutorFinal := Trim(AAutor);
  if AutorFinal = '' then
    AutorFinal := 'Desconhecido';

  RaizHinos := ExcludeTrailingPathDelimiter(Trim(G_CaminhoHinos));
  if (RaizHinos <> '') and SameText(Copy(ACaminhoArquivo, 1, Length(RaizHinos)), RaizHinos) and
     (Length(ACaminhoArquivo) > Length(RaizHinos) + 1) then
  begin
    CaminhoRel := Copy(ACaminhoArquivo, Length(RaizHinos) + 2, MaxInt);
    PastaNome := ExtractFileDir(CaminhoRel);
    if PastaNome = '' then
      PastaNome := 'Geral';
  end
  else
  begin
    CaminhoRel := ACaminhoArquivo;
    PastaNome := ExtractFileName(ExcludeTrailingPathDelimiter(ExtractFileDir(ACaminhoArquivo)));
    if PastaNome = '' then
      PastaNome := 'Geral';
  end;

  LetraLimpa := Trim(ALetra);
  if Length(LetraLimpa) > 8000 then
    LetraLimpa := Copy(LetraLimpa, 1, 8000);

  MTimeVal := 0;
  TamVal := 0;
  if (ACaminhoArquivo <> '') and (FindFirst(ACaminhoArquivo, faAnyFile, SR) = 0) then
  begin
    MTimeVal := SR.Time;
    TamVal := SR.Size;
    SysUtils.FindClose(SR);
  end;
  TemColsInc := CampoExiste('HINOS', 'ARQ_MTIME') and CampoExiste('HINOS', 'ARQ_TAMANHO');

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := cnMestre;
    qr.IB_Transaction := IB_Transaction1;
    try
      qr.SQL.Text := 'SELECT FIRST 1 ID_HINO FROM HINOS WHERE UPPER(CAMINHO_ARQUIVO) = :P_CAM';
      qr.ParamByName('P_CAM').AsString := UpperCase(Copy(CaminhoRel, 1, 300));
      qr.Open;
      if not qr.IsEmpty then
      begin
        qr.Close;
        if TemColsInc then
          qr.SQL.Text := 'UPDATE HINOS SET NUMERO = :P_NUM, TITULO = :P_TIT, AUTOR = :P_AUT, ' +
                         'PASTA = :P_PASTA, CAMINHO_ARQUIVO = :P_CAM, LETRA_TEXTO = :P_LETRA, ' +
                         'ARQ_MTIME = :P_MTIME, ARQ_TAMANHO = :P_TAM ' +
                         'WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(:P_CAM)'
        else
          qr.SQL.Text := 'UPDATE HINOS SET NUMERO = :P_NUM, TITULO = :P_TIT, AUTOR = :P_AUT, ' +
                         'PASTA = :P_PASTA, CAMINHO_ARQUIVO = :P_CAM, LETRA_TEXTO = :P_LETRA ' +
                         'WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(:P_CAM)';
      end
      else
      begin
        qr.Close;
        if TemColsInc then
          qr.SQL.Text := 'INSERT INTO HINOS (NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO, ARQ_MTIME, ARQ_TAMANHO) ' +
                         'VALUES (:P_NUM, :P_TIT, :P_AUT, :P_PASTA, :P_CAM, :P_LETRA, :P_MTIME, :P_TAM)'
        else
          qr.SQL.Text := 'INSERT INTO HINOS (NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO) ' +
                         'VALUES (:P_NUM, :P_TIT, :P_AUT, :P_PASTA, :P_CAM, :P_LETRA)';
      end;
      qr.ParamByName('P_NUM').AsString := Copy(Num, 1, 10);
      qr.ParamByName('P_TIT').AsString := Copy(TitLimpo, 1, 150);
      qr.ParamByName('P_AUT').AsString := Copy(AutorFinal, 1, 150);
      qr.ParamByName('P_PASTA').AsString := Copy(PastaNome, 1, 150);
      qr.ParamByName('P_CAM').AsString := Copy(CaminhoRel, 1, 300);
      qr.ParamByName('P_LETRA').AsString := LetraLimpa;
      if TemColsInc then
      begin
        qr.ParamByName('P_MTIME').AsInteger := MTimeVal;
        qr.ParamByName('P_TAM').AsInteger := TamVal;
      end;
      qr.ExecSQL;

      IB_Transaction1.CommitRetaining;
      Result := True;
    except
      on E: Exception do
      begin
        AErro := E.Message;
      end;
    end;
  finally
    qr.Free;
  end;
end;

function TdmDados.ObterMensagemInspiradora(out ATipo, ATitulo, ARef, ATexto: string): Boolean;
var
  Qtd, IndiceAleatorio: Integer;
  qrFast: TIB_Query;
begin
  Result := False;
  ATipo := 'VERSICULO';
  ATitulo := 'Versiculo do Dia';
  ARef := 'Salmos 23:1 (ARC)';
  ATexto := 'O SENHOR e o meu pastor; nada me faltara.';

  if (not cnMestre.Connected) or (not TabelaExiste('DEDICATORIAS')) then
    Exit;

  qrFast := TIB_Query.Create(nil);
  try
    qrFast.IB_Connection := cnMestre;
    qrFast.IB_Transaction := IB_Transaction1;
    try
      qrFast.SQL.Text := 'SELECT COUNT(*) AS QTD FROM DEDICATORIAS';
      qrFast.Open;
      Qtd := qrFast.FieldByName('QTD').AsInteger;
      qrFast.Close;

      if Qtd > 0 then
      begin
        Randomize;
        IndiceAleatorio := Random(Qtd);
        qrFast.SQL.Text := Format(
          'SELECT FIRST 1 SKIP %d TIPO, TITULO, REFERENCIA, TEXTO FROM DEDICATORIAS',
          [IndiceAleatorio]);
        qrFast.Open;
        if not qrFast.IsEmpty then
        begin
          ATipo   := qrFast.FieldByName('TIPO').AsString;
          ATitulo := qrFast.FieldByName('TITULO').AsString;
          ARef    := qrFast.FieldByName('REFERENCIA').AsString;
          ATexto  := qrFast.FieldByName('TEXTO').AsString;
          Result  := True;
        end;
        qrFast.Close;
      end;
    except
    end;
  finally
    qrFast.Free;
  end;
end;

function EhIdentificadorSQLValido(const ANome: string): Boolean;
var
  I: Integer;
  S: string;
begin
  S := Trim(ANome);
  Result := (S <> '') and (S[1] in ['A'..'Z', 'a'..'z', '_']);
  if not Result then Exit;
  for I := 2 to Length(S) do
    if not (S[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
    begin
      Result := False;
      Exit;
    end;
end;

function TdmDados.ObterProximoID(const AGerador: string): Integer;
var
  qrAux: TIB_Query;
  GeradorLimpo: string;
begin
  Result := 0;
  GeradorLimpo := UpperCase(Trim(AGerador));
  if not EhIdentificadorSQLValido(GeradorLimpo) then
    raise Exception.CreateFmt('Nome de gerador inv'#225'lido: "%s"', [AGerador]);

  qrAux := TIB_Query.Create(Self);
  try
    qrAux.IB_Connection := cnMestre;
    qrAux.IB_Transaction := IB_Transaction1;
    qrAux.SQL.Text := 'SELECT GEN_ID(' + GeradorLimpo + ', 1) AS NOVO_ID FROM RDB$DATABASE';
    qrAux.Open;
    if qrAux.IsEmpty then
      raise Exception.CreateFmt('Falha ao obter ID do gerador "%s".', [GeradorLimpo]);
    Result := qrAux.FieldByName('NOVO_ID').AsInteger;
    qrAux.Close;
  finally
    qrAux.Free;
  end;
end;

procedure TdmDados.ExecutarComandoSQL(const ASQL: string);
var
  qrAux: TIB_Query;
  TransCmd: TIB_Transaction;
begin
  TransCmd := TIB_Transaction.Create(nil);
  try
    TransCmd.IB_Connection := cnMestre;
    TransCmd.Isolation := tiCommitted;
    TransCmd.LockWait := True;
    qrAux := TIB_Query.Create(nil);
    try
      qrAux.IB_Connection := cnMestre;
      qrAux.IB_Transaction := TransCmd;
      qrAux.SQL.Text := ASQL;
      TransCmd.StartTransaction;
      try
        qrAux.ExecSQL;
        TransCmd.Commit;
      except
        if TransCmd.InTransaction then
          TransCmd.Rollback;
        raise;
      end;
    finally
      qrAux.Free;
    end;
  finally
    TransCmd.Free;
  end;
end;

function IniFloatRead(Ini: TIniFile; const Sec, Key: string; const Def: Double): Double;
var
  S: string;
begin
  S := Trim(Ini.ReadString(Sec, Key, ''));
  if S = '' then
  begin
    Result := Def;
    Exit;
  end;
  S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
  S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
  Result := StrToFloatDef(S, Def);
end;

procedure IniFloatWrite(Ini: TIniFile; const Sec, Key: string; const Val: Double);
var
  S: string;
begin
  S := FormatFloat('0.00', Val);
  S := StringReplace(S, ',', '.', [rfReplaceAll]);
  Ini.WriteString(Sec, Key, S);
end;

function TdmDados.IniFileName: string;
begin
  Result := FIniFileName;
end;

procedure TdmDados.CarregarConfigVMixIni;
const
  SEC_KEY_VMIX = 'LETRAS_VMIX_SEC_KEY_2026';
var
  Ini: TIniFile;
  AppDir, RawStr: string;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  Finalize(G_VMixCfg);
  FillChar(G_VMixCfg, SizeOf(G_VMixCfg), 0);

  Ini := TIniFile.Create(FIniFileName);
  try
    // [MEDIA_ENGINE]
    G_VMixCfg.FFmpegPath        := Ini.ReadString('MEDIA_ENGINE', 'FFmpegPath', '');
    G_VMixCfg.FFprobePath       := Ini.ReadString('MEDIA_ENGINE', 'FFprobePath', '');
    G_VMixCfg.HwDecodePreferred := Ini.ReadInteger('MEDIA_ENGINE', 'HwDecode', 1) <> 0;
    G_VMixCfg.GpuMode           := Ini.ReadString('MEDIA_ENGINE', 'GpuMode', 'D3D9_EVR');
    G_VMixCfg.StingerPath       := Ini.ReadString('MEDIA_ENGINE', 'StingerPath', '');
    G_VMixCfg.StingerCutMs      := Ini.ReadInteger('MEDIA_ENGINE', 'StingerCutMs', 280);

    // [AUDIO_MIXER]
    G_VMixCfg.DuckingEnabled     := Ini.ReadInteger('AUDIO_MIXER', 'DuckingEnabled', 0) <> 0;
    G_VMixCfg.DuckingThresholdDb := IniFloatRead(Ini, 'AUDIO_MIXER', 'DuckingThresholdDb', -28.0);
    G_VMixCfg.DuckingReductionDb := IniFloatRead(Ini, 'AUDIO_MIXER', 'DuckingReductionDb', -10.0);
    G_VMixCfg.VuDecayFactor      := IniFloatRead(Ini, 'AUDIO_MIXER', 'VuDecayFactor', 0.82);
    G_VMixCfg.CaptureDeviceId    := Ini.ReadString('AUDIO_MIXER', 'CaptureDeviceId', '');

    // [CAPTURE]
    G_VMixCfg.DefaultCameraId    := Ini.ReadString('CAPTURE', 'DefaultCameraId', '');
    G_VMixCfg.CaptureFps         := Ini.ReadInteger('CAPTURE', 'CaptureFps', 30);
    G_VMixCfg.WindowCaptureMode  := Ini.ReadString('CAPTURE', 'WindowCaptureMode', 'PRINTWINDOW');

    // [NDI_OMT]
    G_VMixCfg.NdiOmtEnabled         := Ini.ReadInteger('NDI_OMT', 'Enabled', 0) <> 0;
    G_VMixCfg.NdiBridgeExePath      := Ini.ReadString('NDI_OMT', 'BridgeExePath', AppDir + 'bin\LetrasNdiBridge.exe');
    G_VMixCfg.NdiPublishName        := Ini.ReadString('NDI_OMT', 'PublishName', 'LetrasUtility-PGM');
    G_VMixCfg.NdiPipeName           := Ini.ReadString('NDI_OMT', 'PipeName', '\\.\pipe\LetrasUtilityNDI');
    G_VMixCfg.NdiSharedMemName      := Ini.ReadString('NDI_OMT', 'SharedMemName', 'Local\LetrasUtilityFramePGM');
    G_VMixCfg.OmtPort               := Ini.ReadInteger('NDI_OMT', 'OmtPort', 6400);
    G_VMixCfg.NdiDiscoveryTimeoutMs := Ini.ReadInteger('NDI_OMT', 'DiscoveryTimeoutMs', 1200);

    // [STREAMING]
    G_VMixCfg.StreamProfileName   := Ini.ReadString('STREAMING', 'ActiveProfileName', 'Gravacao Local HD (MP4)');
    G_VMixCfg.StreamProtocol      := Ini.ReadString('STREAMING', 'Protocol', 'FILE');
    G_VMixCfg.StreamServerUrl     := Ini.ReadString('STREAMING', 'RtmpUrl', '');
    RawStr                        := Ini.ReadString('STREAMING', 'StreamKey', '');
    G_VMixCfg.StreamKey           := DesprotegerSegredo(RawStr, SEC_KEY_VMIX);

    G_VMixCfg.StreamVideoKbps    := Ini.ReadInteger('STREAMING', 'VideoBitrateKbps', 4500);
    G_VMixCfg.StreamAudioKbps    := Ini.ReadInteger('STREAMING', 'AudioBitrateKbps', 160);
    G_VMixCfg.StreamFps          := Ini.ReadInteger('STREAMING', 'Fps', 30);
    G_VMixCfg.StreamWidth        := Ini.ReadInteger('STREAMING', 'Width', 1920);
    G_VMixCfg.StreamHeight       := Ini.ReadInteger('STREAMING', 'Height', 1080);
    G_VMixCfg.StreamPresetEncoder:= Ini.ReadString('STREAMING', 'EncoderPreset', 'veryfast');
    G_VMixCfg.StreamHwEncoder    := Ini.ReadString('STREAMING', 'HwEncoder', 'auto');
    G_VMixCfg.StreamAudioDevice  := Ini.ReadString('STREAMING', 'AudioDevice', '');
    G_VMixCfg.RecordFolder       := Ini.ReadString('STREAMING', 'RecordFolder', AppDir + 'RECORDINGS');
    G_VMixCfg.RecordFormat       := Ini.ReadString('STREAMING', 'RecordFormat', 'mp4');

    // [WEB_CONTROLLER]
    G_VMixCfg.WebCtrlEnabled     := Ini.ReadInteger('WEB_CONTROLLER', 'Enabled', 0) <> 0;
    G_VMixCfg.WebCtrlPort        := Ini.ReadInteger('WEB_CONTROLLER', 'Port', 8088);
    G_VMixCfg.WebCtrlPinHash     := Ini.ReadString('WEB_CONTROLLER', 'PinHash', '');
    G_VMixCfg.WebCtrlBindHost    := Ini.ReadString('WEB_CONTROLLER', 'BindHost', '0.0.0.0');
    G_VMixCfg.WebCtrlTallyEnabled:= Ini.ReadInteger('WEB_CONTROLLER', 'TallyEnabled', 1) <> 0;

    // [PTZ]
    G_VMixCfg.PtzActiveCameraId  := Ini.ReadInteger('PTZ', 'ActiveCameraId', 1);
    G_VMixCfg.PtzProtocol        := Ini.ReadString('PTZ', 'Protocol', 'VISCA_UDP');
    G_VMixCfg.PtzHost            := Ini.ReadString('PTZ', 'Host', '');
    G_VMixCfg.PtzPort            := Ini.ReadInteger('PTZ', 'Port', 52381);
    G_VMixCfg.PtzUsername        := Ini.ReadString('PTZ', 'Username', '');
    RawStr                       := Ini.ReadString('PTZ', 'Password', '');
    G_VMixCfg.PtzPassword        := DesprotegerSegredo(RawStr, SEC_KEY_VMIX);

    // [VMIX_PRO]
    G_VMixCfg.TransSlots[1].Style      := StrToVMixTransitionStyle(Ini.ReadString('VMIX_PRO', 'TransSlot1Style', 'Fade'));
    G_VMixCfg.TransSlots[1].DurationMs := Ini.ReadInteger('VMIX_PRO', 'TransSlot1Ms', 500);
    G_VMixCfg.TransSlots[2].Style      := StrToVMixTransitionStyle(Ini.ReadString('VMIX_PRO', 'TransSlot2Style', 'Merge'));
    G_VMixCfg.TransSlots[2].DurationMs := Ini.ReadInteger('VMIX_PRO', 'TransSlot2Ms', 650);
    G_VMixCfg.TransSlots[3].Style      := StrToVMixTransitionStyle(Ini.ReadString('VMIX_PRO', 'TransSlot3Style', 'WipeH'));
    G_VMixCfg.TransSlots[3].DurationMs := Ini.ReadInteger('VMIX_PRO', 'TransSlot3Ms', 450);
    G_VMixCfg.TransSlots[4].Style      := StrToVMixTransitionStyle(Ini.ReadString('VMIX_PRO', 'TransSlot4Style', 'Zoom'));
    G_VMixCfg.TransSlots[4].DurationMs := Ini.ReadInteger('VMIX_PRO', 'TransSlot4Ms', 600);
    G_VMixCfg.QuickPlayStyle           := Ini.ReadString('VMIX_PRO', 'QuickPlayStyle', 'Fade');
    G_VMixCfg.QuickPlayMs              := Ini.ReadInteger('VMIX_PRO', 'QuickPlayMs', 400);
    G_VMixCfg.ShowTBar                 := Ini.ReadInteger('VMIX_PRO', 'ShowTBar', 1) <> 0;
    G_VMixCfg.AudioDockVisible         := Ini.ReadInteger('VMIX_PRO', 'AudioDockVisible', 1) <> 0;
    G_VMixCfg.AudioDockWidth           := Ini.ReadInteger('VMIX_PRO', 'AudioDockWidth', 248);
    if G_VMixCfg.AudioDockWidth < 180 then
      G_VMixCfg.AudioDockWidth := 180
    else if G_VMixCfg.AudioDockWidth > 420 then
      G_VMixCfg.AudioDockWidth := 420;
    G_VMixCfg.ReplayBufferSec          := Ini.ReadInteger('VMIX_PRO', 'ReplayBufferSec', 20);
    G_VMixCfg.ReplayFolder             := Ini.ReadString('VMIX_PRO', 'ReplayFolder', AppDir + 'REPLAY');
    G_VMixCfg.ReplayDefaultSpeedPct    := Ini.ReadInteger('VMIX_PRO', 'ReplayDefaultSpeedPct', 50);
    G_VMixCfg.ProductionClockMin       := Ini.ReadInteger('VMIX_PRO', 'ProductionClockMin', 90);
    G_VMixCfg.SoloPflMode              := Ini.ReadInteger('VMIX_PRO', 'SoloPflMode', 1) <> 0;
    G_VMixCfg.BusCName                 := Ini.ReadString('VMIX_PRO', 'BusCName', 'Bus C (Gravacao)');
    G_VMixCfg.BusDName                 := Ini.ReadString('VMIX_PRO', 'BusDName', 'Bus D (Auxiliar)');
  finally
    Ini.Free;
  end;
end;

procedure TdmDados.SalvarConfigVMixIni;
const
  SEC_KEY_VMIX = 'LETRAS_VMIX_SEC_KEY_2026';
var
  Ini: TIniFile;
begin
  try
    Ini := TIniFile.Create(FIniFileName);
    try
      // [MEDIA_ENGINE]
      Ini.WriteString('MEDIA_ENGINE', 'FFmpegPath', G_VMixCfg.FFmpegPath);
      Ini.WriteString('MEDIA_ENGINE', 'FFprobePath', G_VMixCfg.FFprobePath);
      Ini.WriteInteger('MEDIA_ENGINE', 'HwDecode', Ord(G_VMixCfg.HwDecodePreferred));
      Ini.WriteString('MEDIA_ENGINE', 'GpuMode', G_VMixCfg.GpuMode);
      Ini.WriteString('MEDIA_ENGINE', 'StingerPath', G_VMixCfg.StingerPath);
      Ini.WriteInteger('MEDIA_ENGINE', 'StingerCutMs', G_VMixCfg.StingerCutMs);

      // [AUDIO_MIXER]
      Ini.WriteInteger('AUDIO_MIXER', 'DuckingEnabled', Ord(G_VMixCfg.DuckingEnabled));
      IniFloatWrite(Ini, 'AUDIO_MIXER', 'DuckingThresholdDb', G_VMixCfg.DuckingThresholdDb);
      IniFloatWrite(Ini, 'AUDIO_MIXER', 'DuckingReductionDb', G_VMixCfg.DuckingReductionDb);
      IniFloatWrite(Ini, 'AUDIO_MIXER', 'VuDecayFactor', G_VMixCfg.VuDecayFactor);
      Ini.WriteString('AUDIO_MIXER', 'CaptureDeviceId', G_VMixCfg.CaptureDeviceId);

      // [CAPTURE]
      Ini.WriteString('CAPTURE', 'DefaultCameraId', G_VMixCfg.DefaultCameraId);
      Ini.WriteInteger('CAPTURE', 'CaptureFps', G_VMixCfg.CaptureFps);
      Ini.WriteString('CAPTURE', 'WindowCaptureMode', G_VMixCfg.WindowCaptureMode);

      // [NDI_OMT]
      Ini.WriteInteger('NDI_OMT', 'Enabled', Ord(G_VMixCfg.NdiOmtEnabled));
      Ini.WriteString('NDI_OMT', 'BridgeExePath', G_VMixCfg.NdiBridgeExePath);
      Ini.WriteString('NDI_OMT', 'PublishName', G_VMixCfg.NdiPublishName);
      Ini.WriteString('NDI_OMT', 'PipeName', G_VMixCfg.NdiPipeName);
      Ini.WriteString('NDI_OMT', 'SharedMemName', G_VMixCfg.NdiSharedMemName);
      Ini.WriteInteger('NDI_OMT', 'OmtPort', G_VMixCfg.OmtPort);
      Ini.WriteInteger('NDI_OMT', 'DiscoveryTimeoutMs', G_VMixCfg.NdiDiscoveryTimeoutMs);

      // [STREAMING]
      Ini.WriteString('STREAMING', 'ActiveProfileName', G_VMixCfg.StreamProfileName);
      Ini.WriteString('STREAMING', 'Protocol', G_VMixCfg.StreamProtocol);
      Ini.WriteString('STREAMING', 'RtmpUrl', G_VMixCfg.StreamServerUrl);
      if Trim(G_VMixCfg.StreamKey) <> '' then
        Ini.WriteString('STREAMING', 'StreamKey', ProtegerSegredo(G_VMixCfg.StreamKey, SEC_KEY_VMIX))
      else
        Ini.WriteString('STREAMING', 'StreamKey', '');
      Ini.WriteInteger('STREAMING', 'VideoBitrateKbps', G_VMixCfg.StreamVideoKbps);
      Ini.WriteInteger('STREAMING', 'AudioBitrateKbps', G_VMixCfg.StreamAudioKbps);
      Ini.WriteInteger('STREAMING', 'Fps', G_VMixCfg.StreamFps);
      Ini.WriteInteger('STREAMING', 'Width', G_VMixCfg.StreamWidth);
      Ini.WriteInteger('STREAMING', 'Height', G_VMixCfg.StreamHeight);
      Ini.WriteString('STREAMING', 'EncoderPreset', G_VMixCfg.StreamPresetEncoder);
      Ini.WriteString('STREAMING', 'HwEncoder', G_VMixCfg.StreamHwEncoder);
      Ini.WriteString('STREAMING', 'AudioDevice', G_VMixCfg.StreamAudioDevice);
      Ini.WriteString('STREAMING', 'RecordFolder', G_VMixCfg.RecordFolder);
      Ini.WriteString('STREAMING', 'RecordFormat', G_VMixCfg.RecordFormat);

      // [WEB_CONTROLLER]
      Ini.WriteInteger('WEB_CONTROLLER', 'Enabled', Ord(G_VMixCfg.WebCtrlEnabled));
      Ini.WriteInteger('WEB_CONTROLLER', 'Port', G_VMixCfg.WebCtrlPort);
      Ini.WriteString('WEB_CONTROLLER', 'PinHash', G_VMixCfg.WebCtrlPinHash);
      Ini.WriteString('WEB_CONTROLLER', 'BindHost', G_VMixCfg.WebCtrlBindHost);
      Ini.WriteInteger('WEB_CONTROLLER', 'TallyEnabled', Ord(G_VMixCfg.WebCtrlTallyEnabled));

      // [PTZ]
      Ini.WriteInteger('PTZ', 'ActiveCameraId', G_VMixCfg.PtzActiveCameraId);
      Ini.WriteString('PTZ', 'Protocol', G_VMixCfg.PtzProtocol);
      Ini.WriteString('PTZ', 'Host', G_VMixCfg.PtzHost);
      Ini.WriteInteger('PTZ', 'Port', G_VMixCfg.PtzPort);
      Ini.WriteString('PTZ', 'Username', G_VMixCfg.PtzUsername);
      if Trim(G_VMixCfg.PtzPassword) <> '' then
        Ini.WriteString('PTZ', 'Password', ProtegerSegredo(G_VMixCfg.PtzPassword, SEC_KEY_VMIX))
      else
        Ini.WriteString('PTZ', 'Password', '');

      // [VMIX_PRO]
      Ini.WriteString('VMIX_PRO', 'TransSlot1Style', VMixTransitionStyleToStr(G_VMixCfg.TransSlots[1].Style));
      Ini.WriteInteger('VMIX_PRO', 'TransSlot1Ms', G_VMixCfg.TransSlots[1].DurationMs);
      Ini.WriteString('VMIX_PRO', 'TransSlot2Style', VMixTransitionStyleToStr(G_VMixCfg.TransSlots[2].Style));
      Ini.WriteInteger('VMIX_PRO', 'TransSlot2Ms', G_VMixCfg.TransSlots[2].DurationMs);
      Ini.WriteString('VMIX_PRO', 'TransSlot3Style', VMixTransitionStyleToStr(G_VMixCfg.TransSlots[3].Style));
      Ini.WriteInteger('VMIX_PRO', 'TransSlot3Ms', G_VMixCfg.TransSlots[3].DurationMs);
      Ini.WriteString('VMIX_PRO', 'TransSlot4Style', VMixTransitionStyleToStr(G_VMixCfg.TransSlots[4].Style));
      Ini.WriteInteger('VMIX_PRO', 'TransSlot4Ms', G_VMixCfg.TransSlots[4].DurationMs);
      Ini.WriteString('VMIX_PRO', 'QuickPlayStyle', G_VMixCfg.QuickPlayStyle);
      Ini.WriteInteger('VMIX_PRO', 'QuickPlayMs', G_VMixCfg.QuickPlayMs);
      Ini.WriteInteger('VMIX_PRO', 'ShowTBar', Ord(G_VMixCfg.ShowTBar));
      Ini.WriteInteger('VMIX_PRO', 'AudioDockVisible', Ord(G_VMixCfg.AudioDockVisible));
      Ini.WriteInteger('VMIX_PRO', 'AudioDockWidth', G_VMixCfg.AudioDockWidth);
      Ini.WriteInteger('VMIX_PRO', 'ReplayBufferSec', G_VMixCfg.ReplayBufferSec);
      Ini.WriteString('VMIX_PRO', 'ReplayFolder', G_VMixCfg.ReplayFolder);
      Ini.WriteInteger('VMIX_PRO', 'ReplayDefaultSpeedPct', G_VMixCfg.ReplayDefaultSpeedPct);
      Ini.WriteInteger('VMIX_PRO', 'ProductionClockMin', G_VMixCfg.ProductionClockMin);
      Ini.WriteInteger('VMIX_PRO', 'SoloPflMode', Ord(G_VMixCfg.SoloPflMode));
      Ini.WriteString('VMIX_PRO', 'BusCName', G_VMixCfg.BusCName);
      Ini.WriteString('VMIX_PRO', 'BusDName', G_VMixCfg.BusDName);
    finally
      Ini.Free;
    end;
  except
  end;
end;

function TdmDados.ResolverCaminhoFFmpeg: string;
var
  AppDir: string;
begin
  Result := Trim(G_VMixCfg.FFmpegPath);
  if (Result <> '') and FileExists(Result) then Exit;

  AppDir := ExtractFilePath(ParamStr(0));
  if FileExists(AppDir + 'bin\ffmpeg.exe') then
    Result := AppDir + 'bin\ffmpeg.exe'
  else if FileExists(AppDir + 'ffmpeg.exe') then
    Result := AppDir + 'ffmpeg.exe'
  else if FileExists('C:\ffmpeg\bin\ffmpeg.exe') then
    Result := 'C:\ffmpeg\bin\ffmpeg.exe'
  else
    Result := 'ffmpeg.exe';
end;

function TdmDados.ResolverCaminhoFFprobe: string;
var
  AppDir, FFDir: string;
begin
  Result := Trim(G_VMixCfg.FFprobePath);
  if (Result <> '') and FileExists(Result) then Exit;

  FFDir := ExtractFilePath(ResolverCaminhoFFmpeg);
  if (FFDir <> '') and FileExists(FFDir + 'ffprobe.exe') then
  begin
    Result := FFDir + 'ffprobe.exe';
    Exit;
  end;

  AppDir := ExtractFilePath(ParamStr(0));
  if FileExists(AppDir + 'bin\ffprobe.exe') then
    Result := AppDir + 'bin\ffprobe.exe'
  else if FileExists(AppDir + 'ffprobe.exe') then
    Result := AppDir + 'ffprobe.exe'
  else if FileExists('C:\ffmpeg\bin\ffprobe.exe') then
    Result := 'C:\ffmpeg\bin\ffprobe.exe'
  else
    Result := 'ffprobe.exe';
end;

function TdmDados.VerificarPinWebController(const APinInformado: string): Boolean;
begin
  if Trim(G_VMixCfg.WebCtrlPinHash) = '' then
  begin
    // Se nenhum PIN foi definido pelo operador, exige configuracao ou PIN vazio nao autentica remotos
    Result := False;
    Exit;
  end;
  Result := VerificarSenha(Trim(APinInformado), G_VMixCfg.WebCtrlPinHash);
end;

procedure TdmDados.DefinirPinWebController(const ANovoPin: string);
begin
  if Trim(ANovoPin) = '' then
    G_VMixCfg.WebCtrlPinHash := ''
  else
    G_VMixCfg.WebCtrlPinHash := GerarHashSenha(Trim(ANovoPin));
end;

function TdmDados.ExecutarBackupGbakAutomatico(AForcar: Boolean; out ACaminhoBackup, AErro: string): Boolean;
var
  GbakExe, PastaBkp, DataHoje, Cmd, DbAlvo, ArqFbk, ArqZip: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
  ExitCode: DWORD;
  SR: TSearchRec;
  Arqs: TStringList;
  I: Integer;
begin
  Result := False;
  ACaminhoBackup := '';
  AErro := '';

  GbakExe := 'C:\Firebird\Firebird_2_5\bin\gbak.exe';
  if not FileExists(GbakExe) then
    GbakExe := ExtractFilePath(ParamStr(0)) + 'bin\gbak.exe';
  if not FileExists(GbakExe) then
  begin
    AErro := 'gbak.exe nao encontrado.';
    Exit;
  end;

  PastaBkp := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'DATA\BACKUPS';
  if not DirectoryExists(PastaBkp) then
    ForceDirectories(PastaBkp);

  DataHoje := FormatDateTime('yyyymmdd', Now);
  ArqFbk := PastaBkp + '\LETRAS_' + DataHoje + '.fbk';
  ArqZip := ArqFbk + '.zip';
  if (not AForcar) and (FileExists(ArqZip) or FileExists(ArqFbk)) then
  begin
    if FileExists(ArqZip) then
      ACaminhoBackup := ArqZip
    else
      ACaminhoBackup := ArqFbk;
    Result := True;
    Exit;
  end;

  if Trim(G_ServidorFB) <> '' then
    DbAlvo := Trim(G_ServidorFB) + ':' + Trim(G_BancoFB)
  else
    DbAlvo := '127.0.0.1:' + Trim(G_BancoFB);

  Cmd := Format('"%s" -b -g -user "%s" -password "%s" "%s" "%s"',
    [GbakExe, Trim(G_UsuarioFB), Trim(G_SenhaFB), DbAlvo, ArqFbk]);

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;

  if not CreateProcess(nil, PChar(Cmd), nil, nil, False, $08000000 {CREATE_NO_WINDOW}, nil, nil, SI, PI) then
  begin
    AErro := 'Falha ao iniciar processo gbak.exe.';
    Exit;
  end;

  try
    if WaitForSingleObject(PI.hProcess, 45000) = WAIT_TIMEOUT then
    begin
      TerminateProcess(PI.hProcess, 1);
      AErro := 'Tempo limite excedido no backup gbak.';
      Exit;
    end;
    ExitCode := 1;
    GetExitCodeProcess(PI.hProcess, ExitCode);
    Result := (ExitCode = 0) and FileExists(ArqFbk);
    if not Result then
      AErro := Format('gbak retornou codigo %d.', [ExitCode]);
  finally
    CloseHandle(PI.hThread);
    CloseHandle(PI.hProcess);
  end;

  if Result then
  begin
    if CompactarArquivoUnicoZip(ArqFbk, ArqZip, True) and FileExists(ArqZip) then
      ACaminhoBackup := ArqZip
    else
      ACaminhoBackup := ArqFbk;

    Arqs := TStringList.Create;
    try
      Arqs.Sorted := True;
      if FindFirst(PastaBkp + '\LETRAS_*.fbk*', faAnyFile, SR) = 0 then
      begin
        try
          repeat
            if (SR.Attr and faDirectory) = 0 then
              Arqs.Add(PastaBkp + '\' + SR.Name);
          until FindNext(SR) <> 0;
        finally
          SysUtils.FindClose(SR);
        end;
      end;
      for I := 0 to Arqs.Count - 8 do
        SysUtils.DeleteFile(Arqs[I]);
    finally
      Arqs.Free;
    end;
  end;
end;

var
  G_BkpBgRunning: Integer = 0;

type
  TBkpGbakBgThread = class(TThread)
  private
    FGbakExe: string;
    FDbAlvo: string;
    FUser: string;
    FPass: string;
    FPastaBkp: string;
    FArqFbk: string;
    FArqZip: string;
  protected
    procedure Execute; override;
  public
    constructor Create(const AGbakExe, ADbAlvo, AUser, APass, APastaBkp, AArqFbk, AArqZip: string);
  end;

constructor TBkpGbakBgThread.Create(const AGbakExe, ADbAlvo, AUser, APass,
  APastaBkp, AArqFbk, AArqZip: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FGbakExe := AGbakExe;
  FDbAlvo := ADbAlvo;
  FUser := AUser;
  FPass := APass;
  FPastaBkp := APastaBkp;
  FArqFbk := AArqFbk;
  FArqZip := AArqZip;
  Resume;
end;

procedure TBkpGbakBgThread.Execute;
var
  Cmd: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
  ExitCode: DWORD;
  SR: TSearchRec;
  Arqs: TStringList;
  I: Integer;
begin
  try
    Cmd := Format('"%s" -b -g -user "%s" -password "%s" "%s" "%s"',
      [FGbakExe, FUser, FPass, FDbAlvo, FArqFbk]);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    if CreateProcess(nil, PChar(Cmd), nil, nil, False, $08000000, nil, nil, SI, PI) then
    begin
      try
        if WaitForSingleObject(PI.hProcess, 60000) = WAIT_TIMEOUT then
          TerminateProcess(PI.hProcess, 1)
        else
        begin
          ExitCode := 1;
          GetExitCodeProcess(PI.hProcess, ExitCode);
          if (ExitCode = 0) and FileExists(FArqFbk) then
          begin
            CompactarArquivoUnicoZip(FArqFbk, FArqZip, True);
            Arqs := TStringList.Create;
            try
              Arqs.Sorted := True;
              if FindFirst(FPastaBkp + '\LETRAS_*.fbk*', faAnyFile, SR) = 0 then
              begin
                try
                  repeat
                    if (SR.Attr and faDirectory) = 0 then
                      Arqs.Add(FPastaBkp + '\' + SR.Name);
                  until FindNext(SR) <> 0;
                finally
                  SysUtils.FindClose(SR);
                end;
              end;
              for I := 0 to Arqs.Count - 8 do
                SysUtils.DeleteFile(Arqs[I]);
            finally
              Arqs.Free;
            end;
          end;
        end;
      finally
        CloseHandle(PI.hThread);
        CloseHandle(PI.hProcess);
      end;
    end;
  finally
    InterlockedExchange(G_BkpBgRunning, 0);
  end;
end;

procedure TdmDados.IniciarBackupGbakEmBackground(AForcar: Boolean);
var
  GbakExe, PastaBkp, DataHoje, DbAlvo, ArqFbk, ArqZip: string;
begin
  if InterlockedExchange(G_BkpBgRunning, 1) <> 0 then Exit;
  try
    GbakExe := 'C:\Firebird\Firebird_2_5\bin\gbak.exe';
    if not FileExists(GbakExe) then
      GbakExe := ExtractFilePath(ParamStr(0)) + 'bin\gbak.exe';
    if not FileExists(GbakExe) then
    begin
      InterlockedExchange(G_BkpBgRunning, 0);
      Exit;
    end;

    PastaBkp := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'DATA\BACKUPS';
    if not DirectoryExists(PastaBkp) then
      ForceDirectories(PastaBkp);

    DataHoje := FormatDateTime('yyyymmdd', Now);
    ArqFbk := PastaBkp + '\LETRAS_' + DataHoje + '.fbk';
    ArqZip := ArqFbk + '.zip';
    if (not AForcar) and (FileExists(ArqZip) or FileExists(ArqFbk)) then
    begin
      InterlockedExchange(G_BkpBgRunning, 0);
      Exit;
    end;

    if Trim(G_ServidorFB) <> '' then
      DbAlvo := Trim(G_ServidorFB) + ':' + Trim(G_BancoFB)
    else
      DbAlvo := '127.0.0.1:' + Trim(G_BancoFB);

    TBkpGbakBgThread.Create(GbakExe, DbAlvo, Trim(G_UsuarioFB), Trim(G_SenhaFB),
      PastaBkp, ArqFbk, ArqZip);
  except
    InterlockedExchange(G_BkpBgRunning, 0);
  end;
end;

procedure TdmDados.criaQuery(out q: TIB_Query; tr: TIB_Transaction = nil; cn: TIB_Connection = nil);
begin
  q := TIB_Query.Create(nil);

  if cn = nil then
    q.IB_Connection := dmDados.cnMestre
  else
    q.IB_Connection := cn;

  if tr = nil then
    q.IB_Transaction := dmDados.IB_Transaction1
  else
    q.IB_Transaction := tr;
    
end;

end.
