unit uAtualizaRelease;

interface

uses
  Windows, SysUtils, Classes, Forms;

const
  // Versao atual do sistema / executavel
  VERSAO_SISTEMA_ATUAL  = '1.2.5';
  // Codigo numerico sequencial da ultima release implementada no codigo-fonte
  ULTIMA_RELEASE_CODIGO = 29;

{ Execucao de comandos SQL no banco de dados }
function ExecutarComandoSQL(const ASQL: string; out AErro: string): Boolean; overload;
function ExecutarComandoSQL(const ASQL: string): Boolean; overload;
function ExecutarScriptSQL(const AComandos: array of string; out AErro: string): Boolean;

{ Consultas ao catalogo de metadados do Firebird }
function TabelaExiste(const ANomeTabela: string): Boolean;
procedure LimparCacheTabelaExiste;
function CampoExiste(const ANomeTabela, ANomeCampo: string): Boolean;
function GeneratorExiste(const ANomeGenerator: string): Boolean;
function TriggerExiste(const ANomeTrigger: string): Boolean;
function IndiceExiste(const ANomeIndice: string): Boolean;

{ Operacoes DDL seguras (verificam existencia antes de executar) }
function CriarTabelaSeNaoExistir(const ANomeTabela, ADefinicaoColunas: string; out AErro: string): Boolean; overload;
function CriarTabelaSeNaoExistir(const ANomeTabela, ADefinicaoColunas: string): Boolean; overload;

function AdicionarCampoSeNaoExistir(const ANomeTabela, ANomeCampo, ATipoDefinicao: string; out AErro: string): Boolean; overload;
function AdicionarCampoSeNaoExistir(const ANomeTabela, ANomeCampo, ATipoDefinicao: string): Boolean; overload;

function AlterarTipoCampo(const ANomeTabela, ANomeCampo, ANovoTipo: string; out AErro: string): Boolean;
function RemoverCampoSeExistir(const ANomeTabela, ANomeCampo: string; out AErro: string): Boolean;

function CriarGeneratorSeNaoExistir(const ANomeGenerator: string; out AErro: string): Boolean; overload;
function CriarGeneratorSeNaoExistir(const ANomeGenerator: string): Boolean; overload;

function CriarIndiceSeNaoExistir(const ANomeIndice, ANomeTabela, ACampos: string; out AErro: string): Boolean; overload;
function CriarIndiceSeNaoExistir(const ANomeIndice, ANomeTabela, ACampos: string): Boolean; overload;
function RemoverIndiceSeExistir(const ANomeIndice: string; out AErro: string): Boolean;

function CriarTriggerSeNaoExistir(const ANomeTrigger, ADefinicaoTrigger: string; out AErro: string): Boolean;

{ Controle de Releases no Banco de Dados }
function GarantirTabelaControleReleases(out AErro: string): Boolean;
function ReleaseJaAplicada(const AIDRelease: Integer): Boolean;
function ObterUltimaReleaseAplicada: Integer;
function ObterUltimaReleaseBanco: Integer;
function GravarUltimaReleaseBanco(const AIDRelease: Integer; const AVersao: string;
  const ADescricao: string = ''): Boolean;
function RegistrarRelease(const AIDRelease: Integer; const AVersao, ADescricao, ALog: string;
  const AStatus: string = 'SUCESSO'): Boolean;

{ Log e diagnostico silencioso }
procedure GravarLogRelease(const AMensagem: string);
function ObterVersaoExecutavel: string;

{ Rotina principal de atualizacao executada na conexao }
function ProcessarAtualizacaoReleases(out ATotalAplicadas: Integer; out AMensagens: string): Boolean;
procedure ExecutarAtualizacaoReleases;
procedure ResetarCacheReleases;

implementation

uses
  udmDados, IB_Components, IB_Access, uCorrecoesBiblia;

var
  G_UltimaBancoVerificado: string = '';

procedure ResetarCacheReleases;
begin
  G_UltimaBancoVerificado := '';
end;

{ ----------------------------------------------------------------------------
  Grava registros de log em arquivo texto para auditoria silenciosa
---------------------------------------------------------------------------- }
procedure GravarLogRelease(const AMensagem: string);
var
  CaminhoLog: string;
  F: TextFile;
  Linha: string;
begin
  try
    CaminhoLog := ExtractFilePath(ParamStr(0)) + 'Releases.log';
    AssignFile(F, CaminhoLog);
    if FileExists(CaminhoLog) then
      Append(F)
    else
      Rewrite(F);
    try
      Linha := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' [' + G_UsuarioLogado + '] ' + AMensagem;
      Writeln(F, Linha);
    finally
      CloseFile(F);
    end;
  except
    // Falhas de escrita de log nao devem travar a aplicacao
  end;
end;

{ ----------------------------------------------------------------------------
  Obtem a versao do executavel a partir das informacoes de versao do arquivo
---------------------------------------------------------------------------- }
function ObterVersaoExecutavel: string;
var
  Tam, Dummy: DWORD;
  Buf: Pointer;
  FI: PVSFixedFileInfo;
  FILen: UINT;
  ExePath: string;
begin
  Result := VERSAO_SISTEMA_ATUAL;
  ExePath := ParamStr(0);
  Tam := GetFileVersionInfoSize(PChar(ExePath), Dummy);
  if Tam > 0 then
  begin
    GetMem(Buf, Tam);
    try
      if GetFileVersionInfo(PChar(ExePath), 0, Tam, Buf) then
      begin
        if VerQueryValue(Buf, '\', Pointer(FI), FILen) and (FILen >= SizeOf(TVSFixedFileInfo)) then
        begin
          Result := Format('%d.%d.%d.%d', [
            HiWord(FI^.dwFileVersionMS),
            LoWord(FI^.dwFileVersionMS),
            HiWord(FI^.dwFileVersionLS),
            LoWord(FI^.dwFileVersionLS)
          ]);
        end;
      end;
    finally
      FreeMem(Buf);
    end;
  end;
end;

{ ----------------------------------------------------------------------------
  Executa comando DDL/DML via TIB_DSQL com transacao dedicada e commit imediato.
  Remove ponto-e-virgula terminal pois a API Firebird rejeita esse caractere.
---------------------------------------------------------------------------- }
function ExecutarComandoSQL(const ASQL: string; out AErro: string): Boolean;
var
  DSQL: TIB_DSQL;
  Trans: TIB_Transaction;
  ComandoLimpo: string;
begin
  Result := False;
  AErro := '';

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AErro := 'Conexao com o banco de dados nao estabelecida.';
    Exit;
  end;

  ComandoLimpo := Trim(ASQL);
  if ComandoLimpo = '' then
  begin
    Result := True;
    Exit;
  end;

  // No Firebird API, comandos DDL/DML nao podem terminar com ';'
  while (Length(ComandoLimpo) > 0) and (ComandoLimpo[Length(ComandoLimpo)] = ';') do
    Delete(ComandoLimpo, Length(ComandoLimpo), 1);
  ComandoLimpo := Trim(ComandoLimpo);

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    DSQL := TIB_DSQL.Create(nil);
    try
      DSQL.IB_Connection  := dmDados.cnMestre;
      DSQL.IB_Transaction := Trans;
      DSQL.SQL.Text       := ComandoLimpo;

      try
        DSQL.Execute;
        Trans.Commit;
        Result := True;
      except
        on E: Exception do
        begin
          AErro := E.Message;
          if Trans.InTransaction then
            Trans.Rollback;
        end;
      end;
    finally
      DSQL.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function ExecutarComandoSQL(const ASQL: string): Boolean;
var
  Erro: string;
begin
  Result := ExecutarComandoSQL(ASQL, Erro);
  if not Result then
    GravarLogRelease('Erro ao executar SQL: ' + Erro + ' | Comando: ' + ASQL);
end;

{ ----------------------------------------------------------------------------
  Executa um conjunto sequencial de comandos SQL
---------------------------------------------------------------------------- }
function ExecutarScriptSQL(const AComandos: array of string; out AErro: string): Boolean;
var
  I: Integer;
begin
  Result := True;
  AErro := '';
  for I := Low(AComandos) to High(AComandos) do
  begin
    if Trim(AComandos[I]) <> '' then
    begin
      if not ExecutarComandoSQL(AComandos[I], AErro) then
      begin
        Result := False;
        GravarLogRelease('Falha ao executar script passo ' + IntToStr(I) + ': ' + AErro);
        Break;
      end;
    end;
  end;
end;

{ ----------------------------------------------------------------------------
  Verifica a existencia de uma tabela nos metadados do Firebird
---------------------------------------------------------------------------- }
var
  G_TabExisteCache: TStringList = nil;
  G_CampoExisteCache: TStringList = nil;
  G_CampoCacheDbKey: string = '';
  G_GenExisteCache: TStringList = nil;
  G_GenCacheDbKey: string = '';
  G_TrigExisteCache: TStringList = nil;
  G_TrigCacheDbKey: string = '';
  G_IdxExisteCache: TStringList = nil;
  G_IdxCacheDbKey: string = '';

function ObterDbMetaCacheKey: string;
begin
  if (dmDados <> nil) and dmDados.cnMestre.Connected then
    Result := UpperCase(Trim(dmDados.cnMestre.Server) + ':' + Trim(dmDados.cnMestre.Path))
  else
    Result := '';
end;

procedure LimparCacheTabelaExiste;
begin
  if G_TabExisteCache <> nil then G_TabExisteCache.Clear;
  if G_CampoExisteCache <> nil then G_CampoExisteCache.Clear;
  if G_GenExisteCache <> nil then G_GenExisteCache.Clear;
  if G_TrigExisteCache <> nil then G_TrigExisteCache.Clear;
  if G_IdxExisteCache <> nil then G_IdxExisteCache.Clear;
  G_CampoCacheDbKey := '';
  G_GenCacheDbKey := '';
  G_TrigCacheDbKey := '';
  G_IdxCacheDbKey := '';
end;

function TabelaExiste(const ANomeTabela: string): Boolean;
var
  qrMeta: TIB_Query;
  Trans: TIB_Transaction;
  CacheKey, ValStr: string;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  if G_TabExisteCache = nil then
  begin
    G_TabExisteCache := TStringList.Create;
    G_TabExisteCache.CaseSensitive := False;
    G_TabExisteCache.Duplicates := dupIgnore;
  end;

  CacheKey := UpperCase(Trim(dmDados.cnMestre.Server) + ':' + Trim(dmDados.cnMestre.Path)) +
              '|' + UpperCase(Trim(ANomeTabela));
  ValStr := G_TabExisteCache.Values[CacheKey];
  if ValStr <> '' then
  begin
    Result := (ValStr = '1');
    Exit;
  end;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    qrMeta := TIB_Query.Create(nil);
    try
      qrMeta.IB_Connection  := dmDados.cnMestre;
      qrMeta.IB_Transaction := Trans;
      qrMeta.SQL.Text :=
        'SELECT 1 FROM RDB$RELATIONS ' +
        'WHERE TRIM(RDB$RELATION_NAME) = :P_TABELA ' +
        '  AND (RDB$SYSTEM_FLAG = 0 OR RDB$SYSTEM_FLAG IS NULL)';
      qrMeta.ParamByName('P_TABELA').AsString := UpperCase(Trim(ANomeTabela));
      qrMeta.Open;
      Result := not qrMeta.IsEmpty;
      qrMeta.Close;
      Trans.Commit;
      if Result then
        G_TabExisteCache.Values[CacheKey] := '1'
      else
        G_TabExisteCache.Values[CacheKey] := '0';
    finally
      qrMeta.Free;
    end;
  finally
    Trans.Free;
  end;
end;

{ ----------------------------------------------------------------------------
  Verifica a existencia de um campo numa tabela nos metadados do Firebird
---------------------------------------------------------------------------- }
function CampoExiste(const ANomeTabela, ANomeCampo: string): Boolean;
var
  qrMeta: TIB_Query;
  Trans: TIB_Transaction;
  DbKey, LookupKey: string;
  DummyIdx: Integer;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  DbKey := ObterDbMetaCacheKey;
  if G_CampoExisteCache = nil then
  begin
    G_CampoExisteCache := TStringList.Create;
    G_CampoExisteCache.CaseSensitive := False;
    G_CampoExisteCache.Sorted := True;
    G_CampoExisteCache.Duplicates := dupIgnore;
  end;

  if G_CampoCacheDbKey <> DbKey then
  begin
    G_CampoExisteCache.Clear;
    Trans := TIB_Transaction.Create(nil);
    try
      Trans.IB_Connection := dmDados.cnMestre;
      Trans.Isolation := tiCommitted;
      qrMeta := TIB_Query.Create(nil);
      try
        qrMeta.IB_Connection  := dmDados.cnMestre;
        qrMeta.IB_Transaction := Trans;
        qrMeta.SQL.Text :=
          'SELECT TRIM(RDB$RELATION_NAME) AS REL_N, TRIM(RDB$FIELD_NAME) AS FLD_N ' +
          'FROM RDB$RELATION_FIELDS ' +
          'WHERE (RDB$SYSTEM_FLAG = 0 OR RDB$SYSTEM_FLAG IS NULL)';
        qrMeta.Open;
        G_CampoExisteCache.Sorted := False;
        while not qrMeta.Eof do
        begin
          G_CampoExisteCache.Add(
            UpperCase(Trim(qrMeta.FieldByName('REL_N').AsString)) + '.' +
            UpperCase(Trim(qrMeta.FieldByName('FLD_N').AsString)));
          qrMeta.Next;
        end;
        G_CampoExisteCache.Sorted := True;
        qrMeta.Close;
        Trans.Commit;
        G_CampoCacheDbKey := DbKey;
      finally
        qrMeta.Free;
      end;
    finally
      Trans.Free;
    end;
  end;

  LookupKey := UpperCase(Trim(ANomeTabela)) + '.' + UpperCase(Trim(ANomeCampo));
  Result := G_CampoExisteCache.Find(LookupKey, DummyIdx);
end;

{ ----------------------------------------------------------------------------
  Verifica a existencia de um Generator nos metadados do Firebird
---------------------------------------------------------------------------- }
function GeneratorExiste(const ANomeGenerator: string): Boolean;
var
  qrMeta: TIB_Query;
  Trans: TIB_Transaction;
  DbKey: string;
  DummyIdx: Integer;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  DbKey := ObterDbMetaCacheKey;
  if G_GenExisteCache = nil then
  begin
    G_GenExisteCache := TStringList.Create;
    G_GenExisteCache.CaseSensitive := False;
    G_GenExisteCache.Sorted := True;
    G_GenExisteCache.Duplicates := dupIgnore;
  end;

  if G_GenCacheDbKey <> DbKey then
  begin
    G_GenExisteCache.Clear;
    Trans := TIB_Transaction.Create(nil);
    try
      Trans.IB_Connection := dmDados.cnMestre;
      Trans.Isolation := tiCommitted;
      qrMeta := TIB_Query.Create(nil);
      try
        qrMeta.IB_Connection  := dmDados.cnMestre;
        qrMeta.IB_Transaction := Trans;
        qrMeta.SQL.Text :=
          'SELECT TRIM(RDB$GENERATOR_NAME) AS GEN_N FROM RDB$GENERATORS ' +
          'WHERE (RDB$SYSTEM_FLAG = 0 OR RDB$SYSTEM_FLAG IS NULL)';
        qrMeta.Open;
        G_GenExisteCache.Sorted := False;
        while not qrMeta.Eof do
        begin
          G_GenExisteCache.Add(UpperCase(Trim(qrMeta.FieldByName('GEN_N').AsString)));
          qrMeta.Next;
        end;
        G_GenExisteCache.Sorted := True;
        qrMeta.Close;
        Trans.Commit;
        G_GenCacheDbKey := DbKey;
      finally
        qrMeta.Free;
      end;
    finally
      Trans.Free;
    end;
  end;

  Result := G_GenExisteCache.Find(UpperCase(Trim(ANomeGenerator)), DummyIdx);
end;

{ ----------------------------------------------------------------------------
  Verifica a existencia de uma Trigger nos metadados do Firebird
---------------------------------------------------------------------------- }
function TriggerExiste(const ANomeTrigger: string): Boolean;
var
  qrMeta: TIB_Query;
  Trans: TIB_Transaction;
  DbKey: string;
  DummyIdx: Integer;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  DbKey := ObterDbMetaCacheKey;
  if G_TrigExisteCache = nil then
  begin
    G_TrigExisteCache := TStringList.Create;
    G_TrigExisteCache.CaseSensitive := False;
    G_TrigExisteCache.Sorted := True;
    G_TrigExisteCache.Duplicates := dupIgnore;
  end;

  if G_TrigCacheDbKey <> DbKey then
  begin
    G_TrigExisteCache.Clear;
    Trans := TIB_Transaction.Create(nil);
    try
      Trans.IB_Connection := dmDados.cnMestre;
      Trans.Isolation := tiCommitted;
      qrMeta := TIB_Query.Create(nil);
      try
        qrMeta.IB_Connection  := dmDados.cnMestre;
        qrMeta.IB_Transaction := Trans;
        qrMeta.SQL.Text :=
          'SELECT TRIM(RDB$TRIGGER_NAME) AS TRG_N FROM RDB$TRIGGERS ' +
          'WHERE (RDB$SYSTEM_FLAG = 0 OR RDB$SYSTEM_FLAG IS NULL)';
        qrMeta.Open;
        G_TrigExisteCache.Sorted := False;
        while not qrMeta.Eof do
        begin
          G_TrigExisteCache.Add(UpperCase(Trim(qrMeta.FieldByName('TRG_N').AsString)));
          qrMeta.Next;
        end;
        G_TrigExisteCache.Sorted := True;
        qrMeta.Close;
        Trans.Commit;
        G_TrigCacheDbKey := DbKey;
      finally
        qrMeta.Free;
      end;
    finally
      Trans.Free;
    end;
  end;

  Result := G_TrigExisteCache.Find(UpperCase(Trim(ANomeTrigger)), DummyIdx);
end;

{ ----------------------------------------------------------------------------
  Verifica a existencia de um Indice nos metadados do Firebird
---------------------------------------------------------------------------- }
function IndiceExiste(const ANomeIndice: string): Boolean;
var
  qrMeta: TIB_Query;
  Trans: TIB_Transaction;
  DbKey: string;
  DummyIdx: Integer;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  DbKey := ObterDbMetaCacheKey;
  if G_IdxExisteCache = nil then
  begin
    G_IdxExisteCache := TStringList.Create;
    G_IdxExisteCache.CaseSensitive := False;
    G_IdxExisteCache.Sorted := True;
    G_IdxExisteCache.Duplicates := dupIgnore;
  end;

  if G_IdxCacheDbKey <> DbKey then
  begin
    G_IdxExisteCache.Clear;
    Trans := TIB_Transaction.Create(nil);
    try
      Trans.IB_Connection := dmDados.cnMestre;
      Trans.Isolation := tiCommitted;
      qrMeta := TIB_Query.Create(nil);
      try
        qrMeta.IB_Connection  := dmDados.cnMestre;
        qrMeta.IB_Transaction := Trans;
        qrMeta.SQL.Text :=
          'SELECT TRIM(RDB$INDEX_NAME) AS IDX_N FROM RDB$INDICES ' +
          'WHERE (RDB$SYSTEM_FLAG = 0 OR RDB$SYSTEM_FLAG IS NULL)';
        qrMeta.Open;
        G_IdxExisteCache.Sorted := False;
        while not qrMeta.Eof do
        begin
          G_IdxExisteCache.Add(UpperCase(Trim(qrMeta.FieldByName('IDX_N').AsString)));
          qrMeta.Next;
        end;
        G_IdxExisteCache.Sorted := True;
        qrMeta.Close;
        Trans.Commit;
        G_IdxCacheDbKey := DbKey;
      finally
        qrMeta.Free;
      end;
    finally
      Trans.Free;
    end;
  end;

  Result := G_IdxExisteCache.Find(UpperCase(Trim(ANomeIndice)), DummyIdx);
end;

{ ----------------------------------------------------------------------------
  Cria uma tabela caso ela ainda nao exista
---------------------------------------------------------------------------- }
function CriarTabelaSeNaoExistir(const ANomeTabela, ADefinicaoColunas: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if TabelaExiste(ANomeTabela) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'CREATE TABLE ' + Trim(ANomeTabela) + ' (' + ADefinicaoColunas + ')';
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
  begin
    LimparCacheTabelaExiste;
    GravarLogRelease('Tabela criada com sucesso: ' + UpperCase(ANomeTabela));
  end
  else
    GravarLogRelease('Falha ao criar tabela ' + UpperCase(ANomeTabela) + ': ' + AErro);
end;

function CriarTabelaSeNaoExistir(const ANomeTabela, ADefinicaoColunas: string): Boolean;
var
  Erro: string;
begin
  Result := CriarTabelaSeNaoExistir(ANomeTabela, ADefinicaoColunas, Erro);
end;

{ ----------------------------------------------------------------------------
  Adiciona uma coluna a uma tabela existente caso ainda nao exista
---------------------------------------------------------------------------- }
function AdicionarCampoSeNaoExistir(const ANomeTabela, ANomeCampo, ATipoDefinicao: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if CampoExiste(ANomeTabela, ANomeCampo) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'ALTER TABLE ' + Trim(ANomeTabela) + ' ADD ' + Trim(ANomeCampo) + ' ' + Trim(ATipoDefinicao);
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
  begin
    if G_CampoExisteCache <> nil then
      G_CampoExisteCache.Add(UpperCase(Trim(ANomeTabela)) + '.' + UpperCase(Trim(ANomeCampo)));
    GravarLogRelease('Campo adicionado com sucesso: ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo));
  end
  else
    GravarLogRelease('Falha ao adicionar campo ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo) + ': ' + AErro);
end;

function AdicionarCampoSeNaoExistir(const ANomeTabela, ANomeCampo, ATipoDefinicao: string): Boolean;
var
  Erro: string;
begin
  Result := AdicionarCampoSeNaoExistir(ANomeTabela, ANomeCampo, ATipoDefinicao, Erro);
end;

{ ----------------------------------------------------------------------------
  Altera o tipo de uma coluna no Firebird
---------------------------------------------------------------------------- }
function AlterarTipoCampo(const ANomeTabela, ANomeCampo, ANovoTipo: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if not CampoExiste(ANomeTabela, ANomeCampo) then
  begin
    // Se o campo ainda nao existe, adiciona com o tipo desejado
    Result := AdicionarCampoSeNaoExistir(ANomeTabela, ANomeCampo, ANovoTipo, AErro);
    Exit;
  end;

  SQL := 'ALTER TABLE ' + Trim(ANomeTabela) + ' ALTER COLUMN ' + Trim(ANomeCampo) + ' TYPE ' + Trim(ANovoTipo);
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
    GravarLogRelease('Tipo de coluna alterado: ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo) + ' -> ' + ANovoTipo)
  else
    GravarLogRelease('Falha ao alterar tipo da coluna ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo) + ': ' + AErro);
end;

{ ----------------------------------------------------------------------------
  Remove um campo caso ele exista
---------------------------------------------------------------------------- }
function RemoverCampoSeExistir(const ANomeTabela, ANomeCampo: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if not CampoExiste(ANomeTabela, ANomeCampo) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'ALTER TABLE ' + Trim(ANomeTabela) + ' DROP ' + Trim(ANomeCampo);
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
    GravarLogRelease('Campo removido: ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo))
  else
    GravarLogRelease('Falha ao remover campo ' + UpperCase(ANomeTabela) + '.' + UpperCase(ANomeCampo) + ': ' + AErro);
end;

{ ----------------------------------------------------------------------------
  Cria um Generator caso ainda nao exista
---------------------------------------------------------------------------- }
function CriarGeneratorSeNaoExistir(const ANomeGenerator: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if GeneratorExiste(ANomeGenerator) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'CREATE GENERATOR ' + UpperCase(Trim(ANomeGenerator));
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
    GravarLogRelease('Generator criado com sucesso: ' + UpperCase(ANomeGenerator))
  else
    GravarLogRelease('Falha ao criar Generator ' + UpperCase(ANomeGenerator) + ': ' + AErro);
end;

function CriarGeneratorSeNaoExistir(const ANomeGenerator: string): Boolean;
var
  Erro: string;
begin
  Result := CriarGeneratorSeNaoExistir(ANomeGenerator, Erro);
end;

{ ----------------------------------------------------------------------------
  Cria um Indice caso ainda nao exista
---------------------------------------------------------------------------- }
function CriarIndiceSeNaoExistir(const ANomeIndice, ANomeTabela, ACampos: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if IndiceExiste(ANomeIndice) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'CREATE INDEX ' + UpperCase(Trim(ANomeIndice)) + ' ON ' + UpperCase(Trim(ANomeTabela)) + ' (' + ACampos + ')';
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
    GravarLogRelease('Indice criado com sucesso: ' + UpperCase(ANomeIndice))
  else
    GravarLogRelease('Falha ao criar indice ' + UpperCase(ANomeIndice) + ': ' + AErro);
end;

function CriarIndiceSeNaoExistir(const ANomeIndice, ANomeTabela, ACampos: string): Boolean;
var
  Erro: string;
begin
  Result := CriarIndiceSeNaoExistir(ANomeIndice, ANomeTabela, ACampos, Erro);
end;

function RemoverIndiceSeExistir(const ANomeIndice: string; out AErro: string): Boolean;
var
  SQL: string;
begin
  AErro := '';
  if not IndiceExiste(ANomeIndice) then
  begin
    Result := True;
    Exit;
  end;

  SQL := 'DROP INDEX ' + UpperCase(Trim(ANomeIndice));
  Result := ExecutarComandoSQL(SQL, AErro);
  if Result then
    GravarLogRelease('Indice removido com sucesso: ' + UpperCase(ANomeIndice))
  else
    GravarLogRelease('Falha ao remover indice ' + UpperCase(ANomeIndice) + ': ' + AErro);
end;

{ ----------------------------------------------------------------------------
  Cria uma Trigger caso ainda nao exista
---------------------------------------------------------------------------- }
function CriarTriggerSeNaoExistir(const ANomeTrigger, ADefinicaoTrigger: string; out AErro: string): Boolean;
begin
  AErro := '';
  if TriggerExiste(ANomeTrigger) then
  begin
    Result := True;
    Exit;
  end;

  Result := ExecutarComandoSQL(ADefinicaoTrigger, AErro);
  if Result then
    GravarLogRelease('Trigger criada com sucesso: ' + UpperCase(ANomeTrigger))
  else
    GravarLogRelease('Falha ao criar Trigger ' + UpperCase(ANomeTrigger) + ': ' + AErro);
end;

{ ----------------------------------------------------------------------------
  Garante que a tabela de controle de versoes e releases exista no banco
---------------------------------------------------------------------------- }
function GarantirTabelaControleReleases(out AErro: string): Boolean;
var
  DefinicaoColunas: string;
begin
  AErro := '';
  // 1. Tabela com historico detalhado de cada release executada
  DefinicaoColunas :=
    'ID_RELEASE INTEGER NOT NULL PRIMARY KEY, ' +
    'VERSAO VARCHAR(20) NOT NULL, ' +
    'DESCRICAO VARCHAR(255), ' +
    'DATA_APLICACAO TIMESTAMP NOT NULL, ' +
    'USUARIO_APLICOU VARCHAR(50), ' +
    'STATUS VARCHAR(20) DEFAULT ''SUCESSO'', ' +
    'LOG_EXECUCAO BLOB SUB_TYPE TEXT';

  Result := CriarTabelaSeNaoExistir('CONTROLE_RELEASES', DefinicaoColunas, AErro);
  if not Result then Exit;

  // 2. Tabela especifica para gravar a ultima release atualizada no banco
  DefinicaoColunas :=
    'ID_CONTROLE INTEGER NOT NULL PRIMARY KEY, ' +
    'ULTIMA_RELEASE INTEGER NOT NULL, ' +
    'VERSAO_SISTEMA VARCHAR(20), ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP';

  Result := CriarTabelaSeNaoExistir('CONTROLE_VERSAO', DefinicaoColunas, AErro);
end;

{ ----------------------------------------------------------------------------
  Obtem o numero da ultima release registrada no banco de dados.
  Consulta prioritariamente a tabela CONTROLE_VERSAO. Se ainda nao estiver
  populada, busca o MAX(ID_RELEASE) da tabela historica CONTROLE_RELEASES.
---------------------------------------------------------------------------- }
function ObterUltimaReleaseBanco: Integer;
var
  qrRel: TIB_Query;
  Trans: TIB_Transaction;
  Erro: string;
  MaxHistorico: Integer;
begin
  Result := 0;
  MaxHistorico := 0;
  if not GarantirTabelaControleReleases(Erro) then Exit;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    qrRel := TIB_Query.Create(nil);
    try
      qrRel.IB_Connection  := dmDados.cnMestre;
      qrRel.IB_Transaction := Trans;

      // 1. Tenta obter da tabela dedicada CONTROLE_VERSAO (registro unico ID_CONTROLE = 1)
      qrRel.SQL.Text := 'SELECT ULTIMA_RELEASE FROM CONTROLE_VERSAO WHERE ID_CONTROLE = 1';
      qrRel.Open;
      if not qrRel.IsEmpty then
      begin
        Result := qrRel.FieldByName('ULTIMA_RELEASE').AsInteger;
        qrRel.Close;
      end
      else
      begin
        qrRel.Close;
        // 2. Se CONTROLE_VERSAO ainda nao foi inicializada, verifica se ha dados em CONTROLE_RELEASES
        qrRel.SQL.Text :=
          'SELECT COALESCE(MAX(ID_RELEASE), 0) AS ULTIMA ' +
          'FROM CONTROLE_RELEASES WHERE UPPER(STATUS) = ''SUCESSO''';
        qrRel.Open;
        if not qrRel.IsEmpty then
          MaxHistorico := qrRel.FieldByName('ULTIMA').AsInteger;
        qrRel.Close;

        Result := MaxHistorico;
      end;
      if Trans.InTransaction then
        Trans.Commit;
    finally
      qrRel.Free;
    end;
  finally
    Trans.Free;
  end;

  // Se encontrou releases no historico, sincroniza CONTROLE_VERSAO fora da transacao de leitura
  if MaxHistorico > 0 then
    GravarUltimaReleaseBanco(MaxHistorico, VERSAO_SISTEMA_ATUAL, 'Sincronizacao automatica inicial');
end;

{ Retorna a ultima release aplicada para compatibilidade com rotinas legadas }
function ObterUltimaReleaseAplicada: Integer;
begin
  Result := ObterUltimaReleaseBanco;
end;

{ ----------------------------------------------------------------------------
  Verifica se uma determinada release ja foi aplicada com sucesso
---------------------------------------------------------------------------- }
function ReleaseJaAplicada(const AIDRelease: Integer): Boolean;
begin
  Result := (AIDRelease <= ObterUltimaReleaseBanco);
end;

{ ----------------------------------------------------------------------------
  Grava a ultima release atualizada com sucesso na tabela CONTROLE_VERSAO
---------------------------------------------------------------------------- }
function GravarUltimaReleaseBanco(const AIDRelease: Integer; const AVersao: string;
  const ADescricao: string): Boolean;
var
  qrUpd: TIB_Query;
  Trans: TIB_Transaction;
  DescricaoInfo: string;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    qrUpd := TIB_Query.Create(nil);
    try
      qrUpd.IB_Connection  := dmDados.cnMestre;
      qrUpd.IB_Transaction := Trans;
      qrUpd.SQL.Text :=
        'UPDATE OR INSERT INTO CONTROLE_VERSAO (ID_CONTROLE, ULTIMA_RELEASE, VERSAO_SISTEMA, DATA_ATUALIZACAO) ' +
        'VALUES (1, :P_RELEASE, :P_VERSAO, CURRENT_TIMESTAMP) ' +
        'MATCHING (ID_CONTROLE)';
      qrUpd.ParamByName('P_RELEASE').AsInteger := AIDRelease;
      qrUpd.ParamByName('P_VERSAO').AsString   := AVersao;

      try
        qrUpd.ExecSQL;
        Trans.Commit;
        Result := True;
        if Trim(ADescricao) <> '' then
          DescricaoInfo := ' - ' + Trim(ADescricao)
        else
          DescricaoInfo := '';
        GravarLogRelease(Format('CONTROLE_VERSAO gravado no banco com sucesso: Release %d (Versao %s)%s',
          [AIDRelease, AVersao, DescricaoInfo]));
      except
        on E: Exception do
        begin
          GravarLogRelease('Erro ao gravar ultima release em CONTROLE_VERSAO: ' + E.Message);
          if Trans.InTransaction then
            Trans.Rollback;
        end;
      end;
    finally
      qrUpd.Free;
    end;
  finally
    Trans.Free;
  end;
end;

{ ----------------------------------------------------------------------------
  Registra a aplicacao de uma release na tabela historica CONTROLE_RELEASES
---------------------------------------------------------------------------- }
function RegistrarRelease(const AIDRelease: Integer; const AVersao, ADescricao, ALog: string;
  const AStatus: string): Boolean;
var
  qrReg: TIB_Query;
  Trans: TIB_Transaction;
  Operador: string;
begin
  Result := False;
  Operador := Trim(G_UsuarioLogado);
  if Operador = '' then
    Operador := 'SISTEMA';

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    qrReg := TIB_Query.Create(nil);
    try
      qrReg.IB_Connection  := dmDados.cnMestre;
      qrReg.IB_Transaction := Trans;
      qrReg.SQL.Text :=
        'UPDATE OR INSERT INTO CONTROLE_RELEASES ' +
        '  (ID_RELEASE, VERSAO, DESCRICAO, DATA_APLICACAO, USUARIO_APLICOU, STATUS, LOG_EXECUCAO) ' +
        'VALUES ' +
        '  (:P_ID, :P_VERSAO, :P_DESC, CURRENT_TIMESTAMP, :P_USER, :P_STATUS, :P_LOG) ' +
        'MATCHING (ID_RELEASE)';

      qrReg.ParamByName('P_ID').AsInteger     := AIDRelease;
      qrReg.ParamByName('P_VERSAO').AsString  := AVersao;
      qrReg.ParamByName('P_DESC').AsString    := ADescricao;
      qrReg.ParamByName('P_USER').AsString    := Operador;
      qrReg.ParamByName('P_STATUS').AsString  := UpperCase(AStatus);
      qrReg.ParamByName('P_LOG').AsString     := ALog;

      try
        qrReg.ExecSQL;
        Trans.Commit;
        Result := True;
        GravarLogRelease(Format('Release %d (%s) registrada com status [%s]. Operador responsavel: %s',
          [AIDRelease, AVersao, AStatus, Operador]));
      except
        on E: Exception do
        begin
          GravarLogRelease('Erro ao registrar release no banco: ' + E.Message);
          if Trans.InTransaction then
            Trans.Rollback;
        end;
      end;
    finally
      qrReg.Free;
    end;
  finally
    Trans.Free;
  end;
end;

{ ============================================================================
  DEFINICAO DAS RELEASES ESPECIFICAS DO SISTEMA
  Para adicionar uma nova release:
  1) Crie uma procedure AplicarRelease_XXX com os comandos necessarios;
  2) Adicione a chamada sequencial no bloco de ProcessarAtualizacaoReleases;
  3) Atualize a constante ULTIMA_RELEASE_CODIGO.
============================================================================ }

{ Release 1: Marco Zero / Estrutura Inicial do Sistema }
function AplicarRelease_001(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 001: Marco Zero do Banco de Dados.'#13#10;

  // Garante geradores fundamentais
  CriarGeneratorSeNaoExistir('GEN_CONFIGURACOES_ID');
  CriarGeneratorSeNaoExistir('GEN_DEDICATORIAS_ID');
  CriarGeneratorSeNaoExistir('GEN_DESTAQUES_ID');
  CriarGeneratorSeNaoExistir('GEN_HINOS_ID');
  CriarGeneratorSeNaoExistir('GEN_MATERIAS_ID');
  CriarGeneratorSeNaoExistir('GEN_OPERADORES_ID');
  CriarGeneratorSeNaoExistir('GEN_SNIPPETS_CULTOS_ID');

  // Garante indices essenciais para performance
  CriarIndiceSeNaoExistir('IDX_HINOS_NUMERO', 'HINOS', 'NUMERO');
  CriarIndiceSeNaoExistir('IDX_HINOS_TITULO', 'HINOS', 'TITULO');
  CriarIndiceSeNaoExistir('IDX_HINOS_AUTOR', 'HINOS', 'AUTOR');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 001 concluida com sucesso.'#13#10;
end;

{ Release 2: Evolucao do Banco - Novos Campos, Correcoes e Tabela de Log }
function AplicarRelease_002(var ALog: string; out AErro: string): Boolean;
var
  TriggerDef: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 002: Insercao de novos campos e tabela de log.'#13#10;

  // 1. Novos campos na tabela CONFIGURACOES
  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'VERSAO_SISTEMA', 'VARCHAR(20)', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'DATA_ULTIMA_ATUALIZACAO', 'TIMESTAMP', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'TEMA_INTERFACE', 'VARCHAR(30) DEFAULT ''PADRAO''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'TAM_FONT_DESTAQUES', 'CHAR(2)', AErro) then begin Result := False; Exit; end;

  // 2. Novos campos na tabela OPERADORES
  if not AdicionarCampoSeNaoExistir('OPERADORES', 'ULTIMO_ACESSO', 'TIMESTAMP', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('OPERADORES', 'EMAIL', 'VARCHAR(100)', AErro) then begin Result := False; Exit; end;

  // 3. Novos campos na tabela HINOS (ex: observacoes de culto, categoria, atualizacao)
  if not AdicionarCampoSeNaoExistir('HINOS', 'OBSERVACOES', 'BLOB SUB_TYPE TEXT', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('HINOS', 'CATEGORIA', 'VARCHAR(50)', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('HINOS', 'DATA_ATUALIZACAO', 'TIMESTAMP', AErro) then begin Result := False; Exit; end;

  // 4. Nova tabela: LOG_SISTEMA (auditoria e historico de operacoes)
  if not TabelaExiste('LOG_SISTEMA') then
  begin
    if not CriarTabelaSeNaoExistir('LOG_SISTEMA',
      'ID_LOG INTEGER NOT NULL PRIMARY KEY, ' +
      'DATA_HORA TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ' +
      'USUARIO VARCHAR(50), ' +
      'MODULO VARCHAR(50), ' +
      'ACAO VARCHAR(100), ' +
      'DETALHES BLOB SUB_TYPE TEXT', AErro) then
    begin
      Result := False;
      ALog := ALog + 'Erro ao criar LOG_SISTEMA: ' + AErro + #13#10;
      Exit;
    end;

    if not CriarGeneratorSeNaoExistir('GEN_LOG_SISTEMA_ID', AErro) then
    begin
      Result := False;
      ALog := ALog + 'Erro ao criar GEN_LOG_SISTEMA_ID: ' + AErro + #13#10;
      Exit;
    end;

    TriggerDef :=
      'CREATE TRIGGER BI_LOG_SISTEMA FOR LOG_SISTEMA ' +
      'ACTIVE BEFORE INSERT POSITION 0 ' +
      'AS ' +
      'BEGIN ' +
      '  IF (NEW.ID_LOG IS NULL) THEN ' +
      '    NEW.ID_LOG = GEN_ID(GEN_LOG_SISTEMA_ID, 1); ' +
      'END';
    if not CriarTriggerSeNaoExistir('BI_LOG_SISTEMA', TriggerDef, AErro) then
    begin
      Result := False;
      ALog := ALog + 'Erro ao criar BI_LOG_SISTEMA: ' + AErro + #13#10;
      Exit;
    end;
  end;

  // 5. Atualiza a versao registrada na tabela de configuracoes
  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 002 concluida com sucesso.'#13#10;
end;

{ Release 3: vMix Studio Pro - Audio Mixer, Loop e Midia para Materias }
function AplicarRelease_003(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 003: Campos de Audio e Midia para vMix Studio (Materias).'#13#10;

  // 1. Novos campos na tabela MATERIAS para controle de audio individual, loop e duracao
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'VOLUME', 'INTEGER DEFAULT 100', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'AUDIO_ATIVO', 'CHAR(1) DEFAULT ''S''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'LOOP_ATIVO', 'CHAR(1) DEFAULT ''N''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'DURACAO_SEG', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 003 concluida com sucesso.'#13#10;
end;

{ Release 4: Seguranca - Hash Criptografico com Salt, Protecao contra Forca Bruta e Auditoria }
function AplicarRelease_004(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 004: Seguranca de Senhas (VARCHAR 128) e Auditoria.'#13#10;

  // 1. Amplia o campo SENHA para suportar hashes seguros (SHA-256 com Salt individual)
  if not AlterarTipoCampo('OPERADORES', 'SENHA', 'VARCHAR(128)', AErro) then begin Result := False; Exit; end;

  // 2. Novos campos para controle de tentativas e bloqueio temporario
  if not AdicionarCampoSeNaoExistir('OPERADORES', 'TENTATIVAS_FALHAS', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('OPERADORES', 'BLOQUEADO_ATE', 'TIMESTAMP', AErro) then begin Result := False; Exit; end;

  // 3. Atualiza versao do sistema
  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 004 concluida com sucesso.'#13#10;
end;

{ Release 5: Acervo de Mensagens W. M. Branham (Tabernaculo da Fe) e Estudos }
function AplicarRelease_005(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 005: Tabelas WMB_MENSAGENS, WMB_PARAGRAFOS, ESTUDOS e ESTUDOS_ITENS.'#13#10;

  if not TabelaExiste('WMB_MENSAGENS') then
    if not CriarTabelaSeNaoExistir('WMB_MENSAGENS',
      'ID_MENSAGEM INTEGER NOT NULL PRIMARY KEY, ' +
      'CODIGO VARCHAR(30) NOT NULL, ' +
      'TITULO VARCHAR(200) NOT NULL, ' +
      'LOCAL_SERMAO VARCHAR(150), ' +
      'DATA_SERMAO VARCHAR(20), ' +
      'DATA_FORMATADA VARCHAR(15), ' +
      'ANO INTEGER NOT NULL, ' +
      'TRADUCAO VARCHAR(120), ' +
      'QTD_PARAGRAFOS INTEGER NOT NULL', AErro) then begin Result := False; Exit; end;

  if not TabelaExiste('WMB_PARAGRAFOS') then
    if not CriarTabelaSeNaoExistir('WMB_PARAGRAFOS',
      'ID_PARAGRAFO INTEGER NOT NULL PRIMARY KEY, ' +
      'ID_MENSAGEM INTEGER NOT NULL, ' +
      'CODIGO_MENSAGEM VARCHAR(30) NOT NULL, ' +
      'ANO INTEGER NOT NULL, ' +
      'NUM_PARAGRAFO INTEGER NOT NULL, ' +
      'TEXTO VARCHAR(7800) NOT NULL', AErro) then begin Result := False; Exit; end;

  if not TabelaExiste('ESTUDOS') then
    if not CriarTabelaSeNaoExistir('ESTUDOS',
      'ID_ESTUDO INTEGER NOT NULL PRIMARY KEY, ' +
      'TITULO VARCHAR(150) NOT NULL, ' +
      'DESCRICAO VARCHAR(500), ' +
      'DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ' +
      'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', AErro) then begin Result := False; Exit; end;

  if not TabelaExiste('ESTUDOS_ITENS') then
    if not CriarTabelaSeNaoExistir('ESTUDOS_ITENS',
      'ID_ITEM INTEGER NOT NULL PRIMARY KEY, ' +
      'ID_ESTUDO INTEGER NOT NULL, ' +
      'ORDEM INTEGER NOT NULL, ' +
      'TIPO_ITEM VARCHAR(20) NOT NULL, ' +
      'REFERENCIA VARCHAR(200) NOT NULL, ' +
      'SUBTITULO VARCHAR(200), ' +
      'CODIGO_ORIGEM VARCHAR(40), ' +
      'NUM_PARAGRAFO INTEGER DEFAULT 0, ' +
      'ID_LIVRO INTEGER DEFAULT 0, ' +
      'CAPITULO INTEGER DEFAULT 0, ' +
      'VERSICULO INTEGER DEFAULT 0, ' +
      'TEXTO VARCHAR(7800), ' +
      'NOTA VARCHAR(1000), ' +
      'ETIQUETAS VARCHAR(300), ' +
      'COR_DESTAQUE INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;

  if not CriarGeneratorSeNaoExistir('GEN_ESTUDOS_ID', AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_ESTUDOS_ITENS_ID', AErro) then begin Result := False; Exit; end;

  if not CriarIndiceSeNaoExistir('IDX_WMB_MSG_ANO', 'WMB_MENSAGENS', 'ANO', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_WMB_MSG_CODIGO', 'WMB_MENSAGENS', 'CODIGO', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_WMB_MSG_TITULO', 'WMB_MENSAGENS', 'TITULO', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_WMB_PAR_MSG', 'WMB_PARAGRAFOS', 'ID_MENSAGEM, NUM_PARAGRAFO', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_WMB_PAR_COD', 'WMB_PARAGRAFOS', 'CODIGO_MENSAGEM, NUM_PARAGRAFO', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_WMB_PAR_ANO', 'WMB_PARAGRAFOS', 'ANO', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 005 concluida com sucesso.'#13#10;
end;

{ Release 6: Integracao Web - Pesquisador de Letras na Internet e Facilitador de Slides }
function AplicarRelease_006(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 006: Pesquisador de Letras na Internet (letras.mus.br) e Facilitador de Slides.'#13#10;

  // Atualiza versao do sistema na tabela de configuracoes
  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 006 concluida com sucesso.'#13#10;
end;

{ Release 7: Persistencia dos Hinarios Selecionados na Busca }
function AplicarRelease_007(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 007: Campo HINARIOS_SELECIONADOS na tabela CONFIGURACOES.'#13#10;

  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'HINARIOS_SELECIONADOS', 'VARCHAR(2000)', AErro) then begin Result := False; Exit; end;

  // Atualiza versao do sistema na tabela de configuracoes
  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 007 concluida com sucesso.'#13#10;
end;

{ Release 8: vMix Broadcast GPU Engine - Mark In/Out, Velocidade, Auto-Next e Overlays 1..4 }
function AplicarRelease_008(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 008: Campos vMix Broadcast GPU na tabela MATERIAS.'#13#10;

  if not AdicionarCampoSeNaoExistir('MATERIAS', 'MARK_IN_SEG', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'MARK_OUT_SEG', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'VELOCIDADE', 'INTEGER DEFAULT 100', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'AUTO_NEXT', 'CHAR(1) DEFAULT ''N''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'OVERLAY_CANAL', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 008 concluida com sucesso.'#13#10;
end;

function ExecutarSeedSeNaoExiste(const ASqlCheck, ASqlInsert: string; out AErro: string): Boolean;
var
  qrChk: TIB_Query;
  Trans: TIB_Transaction;
  PrecisaInserir: Boolean;
begin
  Result := False;
  AErro := '';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  PrecisaInserir := False;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qrChk := TIB_Query.Create(nil);
    try
      qrChk.IB_Connection := dmDados.cnMestre;
      qrChk.IB_Transaction := Trans;
      qrChk.SQL.Text := ASqlCheck;
      qrChk.Open;
      PrecisaInserir := qrChk.IsEmpty;
      qrChk.Close;
      Trans.Commit;
    finally
      qrChk.Free;
    end;
  finally
    Trans.Free;
  end;

  if PrecisaInserir then
    Result := ExecutarComandoSQL(ASqlInsert, AErro)
  else
    Result := True;
end;

{ Release 9: Audio Mixer Profissional (Master/Bus A/B, AFV, Ducking) + Chroma/Captura em MATERIAS + Presets de Culto }
function AplicarRelease_009(var ALog: string; out AErro: string): Boolean;
var
  Def: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 009: Audio Mixer WASAPI, Buses e Presets de Culto.'#13#10;

  if not AdicionarCampoSeNaoExistir('MATERIAS', 'FONTE_SUBTIPO', 'VARCHAR(20) DEFAULT ''VIDEO''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'DISPOSITIVO_ID', 'VARCHAR(300)', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CHROMA_ATIVO', 'CHAR(1) DEFAULT ''N''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CHROMA_COR', 'INTEGER DEFAULT 4239616', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CHROMA_TOLERANCIA', 'INTEGER DEFAULT 48', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'AFV_ATIVO', 'CHAR(1) DEFAULT ''S''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'BUS_DESTINO', 'VARCHAR(15) DEFAULT ''M''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'GANHO_DB', 'NUMERIC(6,2) DEFAULT 0.00', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL('UPDATE MATERIAS SET FONTE_SUBTIPO = ''VIDEO'' WHERE FONTE_SUBTIPO IS NULL AND UPPER(TIPO) = ''VIDEO''', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET FONTE_SUBTIPO = ''IMAGEM'' WHERE FONTE_SUBTIPO IS NULL AND UPPER(TIPO) <> ''VIDEO''', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CHROMA_ATIVO = ''N'' WHERE CHROMA_ATIVO IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CHROMA_COR = 4239616 WHERE CHROMA_COR IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CHROMA_TOLERANCIA = 48 WHERE CHROMA_TOLERANCIA IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET AFV_ATIVO = ''S'' WHERE AFV_ATIVO IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET BUS_DESTINO = ''M'' WHERE BUS_DESTINO IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET GANHO_DB = 0.00 WHERE GANHO_DB IS NULL', AErro);

  Def :=
    'ID_BUS INTEGER NOT NULL PRIMARY KEY, ' +
    'CODIGO VARCHAR(10) NOT NULL, ' +
    'NOME VARCHAR(40) NOT NULL, ' +
    'GANHO_DB NUMERIC(6,2) DEFAULT 0.00, ' +
    'MUDO CHAR(1) DEFAULT ''N'', ' +
    'SOLO CHAR(1) DEFAULT ''N'', ' +
    'DUCKING_ATIVO CHAR(1) DEFAULT ''N'', ' +
    'DUCKING_THRESHOLD_DB NUMERIC(6,2) DEFAULT -28.00, ' +
    'DUCKING_REDUCAO_DB NUMERIC(6,2) DEFAULT -10.00';
  if not CriarTabelaSeNaoExistir('AUDIO_BUSES', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_AUDIO_BUSES_ID', AErro) then begin Result := False; Exit; end;

  ExecutarSeedSeNaoExiste('SELECT 1 FROM AUDIO_BUSES WHERE CODIGO = ''M''',
    'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
    'VALUES (1, ''M'', ''Master (Telao + Saida)'', 0.00, ''N'', ''N'', ''S'', -28.00, -10.00)', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM AUDIO_BUSES WHERE CODIGO = ''A''',
    'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
    'VALUES (2, ''A'', ''Bus A (Transmissao)'', 0.00, ''N'', ''N'', ''N'', -28.00, -10.00)', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM AUDIO_BUSES WHERE CODIGO = ''B''',
    'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
    'VALUES (3, ''B'', ''Bus B (Retorno / Pulpito)'', 0.00, ''N'', ''N'', ''N'', -28.00, -10.00)', AErro);
  ExecutarComandoSQL('SET GENERATOR GEN_AUDIO_BUSES_ID TO 10', AErro);

  Def :=
    'ID_PRESET INTEGER NOT NULL PRIMARY KEY, ' +
    'NOME VARCHAR(100) NOT NULL, ' +
    'DESCRICAO VARCHAR(250), ' +
    'DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ' +
    'ULTIMO_USO TIMESTAMP, ' +
    'ATIVO CHAR(1) DEFAULT ''S''';
  if not CriarTabelaSeNaoExistir('CULTOS_PRESETS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_CULTOS_PRESETS_ID', AErro) then begin Result := False; Exit; end;

  Def :=
    'ID_ITEM INTEGER NOT NULL PRIMARY KEY, ' +
    'ID_PRESET INTEGER NOT NULL, ' +
    'ID_MATERIA INTEGER, ' +
    'TITULO VARCHAR(120) NOT NULL, ' +
    'TIPO VARCHAR(20) NOT NULL, ' +
    'FONTE_SUBTIPO VARCHAR(20) DEFAULT ''VIDEO'', ' +
    'CAMINHO_ARQUIVO VARCHAR(300) NOT NULL, ' +
    'ORDEM INTEGER DEFAULT 0, ' +
    'OVERLAY_CANAL INTEGER DEFAULT 0, ' +
    'CHROMA_ATIVO CHAR(1) DEFAULT ''N'', ' +
    'CHROMA_COR INTEGER DEFAULT 4239616, ' +
    'AFV_ATIVO CHAR(1) DEFAULT ''S'', ' +
    'BUS_DESTINO VARCHAR(15) DEFAULT ''M'', ' +
    'GANHO_DB NUMERIC(6,2) DEFAULT 0.00';
  if not CriarTabelaSeNaoExistir('CULTOS_PRESETS_ITENS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_CULTOS_PRESETS_ITENS_ID', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_PRESETS_ITENS_PAI', 'CULTOS_PRESETS_ITENS', 'ID_PRESET, ORDEM', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 009 concluida com sucesso.'#13#10;
end;

{ Release 10: Captura ao Vivo (Camera DirectShow, Janela, Tela), Crop e Hardware Decode }
function AplicarRelease_010(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 010: Campos de Crop e Decodificacao de Hardware.'#13#10;

  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CROP_LEFT', 'NUMERIC(6,4) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CROP_TOP', 'NUMERIC(6,4) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CROP_RIGHT', 'NUMERIC(6,4) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'CROP_BOTTOM', 'NUMERIC(6,4) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('MATERIAS', 'HW_DECODE', 'CHAR(1) DEFAULT ''S''', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL('UPDATE MATERIAS SET CROP_LEFT = 0 WHERE CROP_LEFT IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CROP_TOP = 0 WHERE CROP_TOP IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CROP_RIGHT = 0 WHERE CROP_RIGHT IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET CROP_BOTTOM = 0 WHERE CROP_BOTTOM IS NULL', AErro);
  ExecutarComandoSQL('UPDATE MATERIAS SET HW_DECODE = ''S'' WHERE HW_DECODE IS NULL', AErro);

  if not CriarIndiceSeNaoExistir('IDX_MATERIAS_SUBTIPO', 'MATERIAS', 'FONTE_SUBTIPO, ORDEM', AErro) then begin Result := False; Exit; end;
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 010 concluida com sucesso.'#13#10;
end;

{ Release 11: Titulos Dinamicos GC (Lower-Thirds, Timer, Ticker), DataSources, MultiView e Stinger }
function AplicarRelease_011(var ALog: string; out AErro: string): Boolean;
var
  Def: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 011: Engine de Titulos GC, DataSources, MultiView e Stinger.'#13#10;

  Def :=
    'ID_TEMPLATE INTEGER NOT NULL PRIMARY KEY, ' +
    'NOME VARCHAR(80) NOT NULL, ' +
    'CATEGORIA VARCHAR(30) NOT NULL, ' +
    'ANIMACAO VARCHAR(20) DEFAULT ''SLIDE_LEFT'', ' +
    'COR_DESTAQUE INTEGER DEFAULT 8439568, ' +
    'COR_FUNDO INTEGER DEFAULT 2758415, ' +
    'COR_TEXTO INTEGER DEFAULT 16579832, ' +
    'OPACIDADE INTEGER DEFAULT 232, ' +
    'POS_X NUMERIC(6,4) DEFAULT 0.04, ' +
    'POS_Y NUMERIC(6,4) DEFAULT 0.77, ' +
    'LARGURA NUMERIC(6,4) DEFAULT 0.56, ' +
    'ALTURA NUMERIC(6,4) DEFAULT 0.16, ' +
    'DURACAO_MS INTEGER DEFAULT 320, ' +
    'LAYOUT_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'PADRAO_SISTEMA CHAR(1) DEFAULT ''S'', ' +
    'ATIVO CHAR(1) DEFAULT ''S''';
  if not CriarTabelaSeNaoExistir('TITULOS_TEMPLATES', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_TITULOS_TEMPLATES_ID', AErro) then begin Result := False; Exit; end;

  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''LOWER_THIRD''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (1, ''Lower-Third Pregador / Orador'', ''LOWER_THIRD'', ''SLIDE_LEFT'', 0.04, 0.77, 0.56, 0.16, 320, ''S'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''VERSICULO''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (2, ''Rodape Versiculo Biblico'', ''VERSICULO'', ''FADE'', 0.05, 0.72, 0.90, 0.22, 320, ''S'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''WMB_CITACAO''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (3, ''Citacao da Mensagem WMB'', ''WMB_CITACAO'', ''FADE'', 0.05, 0.70, 0.90, 0.24, 340, ''S'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''HINO_LETRA''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (4, ''Legenda de Hino / Louvor'', ''HINO_LETRA'', ''SLIDE_UP'', 0.06, 0.74, 0.88, 0.20, 280, ''S'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''TIMER''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (5, ''Cronometro Regressivo Culto'', ''TIMER'', ''FADE'', 0.76, 0.05, 0.20, 0.13, 250, ''S'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM TITULOS_TEMPLATES WHERE CATEGORIA = ''TICKER''',
    'INSERT INTO TITULOS_TEMPLATES (ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO, POS_X, POS_Y, LARGURA, ALTURA, DURACAO_MS, PADRAO_SISTEMA, ATIVO) ' +
    'VALUES (6, ''Faixa Ticker de Avisos'', ''TICKER'', ''SLIDE_UP'', 0.00, 0.91, 1.00, 0.07, 250, ''S'', ''S'')', AErro);
  ExecutarComandoSQL('SET GENERATOR GEN_TITULOS_TEMPLATES_ID TO 20', AErro);

  Def :=
    'ID_BINDING INTEGER NOT NULL PRIMARY KEY, ' +
    'ID_TEMPLATE INTEGER NOT NULL, ' +
    'FONTE_TIPO VARCHAR(20) NOT NULL, ' +
    'CAMINHO_OU_URL VARCHAR(500), ' +
    'CAMPO_CHAVE VARCHAR(80), ' +
    'CAMPO_TITULO VARCHAR(80), ' +
    'CAMPO_SUBTITULO VARCHAR(80), ' +
    'INTERVALO_MS INTEGER DEFAULT 5000, ' +
    'ATIVO CHAR(1) DEFAULT ''N'', ' +
    'ULTIMO_VALOR VARCHAR(500)';
  if not CriarTabelaSeNaoExistir('TITULOS_DATA_BINDING', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_TITULOS_DATA_BINDING_ID', AErro) then begin Result := False; Exit; end;

  Def :=
    'ID_CAMADA INTEGER NOT NULL PRIMARY KEY, ' +
    'ID_PRESET_MV INTEGER DEFAULT 1, ' +
    'NOME_PRESET VARCHAR(80) NOT NULL, ' +
    'SLOT_INDICE INTEGER NOT NULL, ' +
    'ID_MATERIA INTEGER DEFAULT 0, ' +
    'VISIVEL CHAR(1) DEFAULT ''N'', ' +
    'POS_X NUMERIC(6,4) DEFAULT 0, ' +
    'POS_Y NUMERIC(6,4) DEFAULT 0, ' +
    'LARGURA NUMERIC(6,4) DEFAULT 0.25, ' +
    'ALTURA NUMERIC(6,4) DEFAULT 0.25, ' +
    'CROP_L NUMERIC(6,4) DEFAULT 0, ' +
    'CROP_T NUMERIC(6,4) DEFAULT 0, ' +
    'CROP_R NUMERIC(6,4) DEFAULT 0, ' +
    'CROP_B NUMERIC(6,4) DEFAULT 0, ' +
    'BORDA_COR INTEGER DEFAULT 16300344, ' +
    'BORDA_LARGURA INTEGER DEFAULT 2, ' +
    'CHROMA_ATIVO CHAR(1) DEFAULT ''N'', ' +
    'CHROMA_COR INTEGER DEFAULT 4239616, ' +
    'CHROMA_TOLERANCIA INTEGER DEFAULT 48, ' +
    'ORDEM_Z INTEGER DEFAULT 1';
  if not CriarTabelaSeNaoExistir('MULTIVIEW_CAMADAS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_MULTIVIEW_CAMADAS_ID', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_MULTIVIEW_PRESET', 'MULTIVIEW_CAMADAS', 'ID_PRESET_MV, SLOT_INDICE', AErro) then begin Result := False; Exit; end;

  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'STINGER_PATH', 'VARCHAR(300)', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'STINGER_CUT_MS', 'INTEGER DEFAULT 280', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 011 concluida com sucesso.'#13#10;
end;

{ Release 12: Perfis de Streaming RTMP/RTMPS/SRT, Gravacao MP4/MKV e NDI/OMT }
function AplicarRelease_012(var ALog: string; out AErro: string): Boolean;
var
  Def: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 012: Perfis de Streaming e Gravacao.'#13#10;

  Def :=
    'ID_PERFIL INTEGER NOT NULL PRIMARY KEY, ' +
    'NOME VARCHAR(80) NOT NULL, ' +
    'PROTOCOLO VARCHAR(15) DEFAULT ''FILE'', ' +
    'SERVIDOR_URL VARCHAR(300), ' +
    'CHAVE_STREAM VARCHAR(300), ' +
    'VIDEO_KBPS INTEGER DEFAULT 4500, ' +
    'AUDIO_KBPS INTEGER DEFAULT 160, ' +
    'FPS INTEGER DEFAULT 30, ' +
    'LARGURA INTEGER DEFAULT 1920, ' +
    'ALTURA INTEGER DEFAULT 1080, ' +
    'ENCODER_PRESET VARCHAR(30) DEFAULT ''veryfast'', ' +
    'HW_ENCODER VARCHAR(20) DEFAULT ''auto'', ' +
    'PASTA_GRAVACAO VARCHAR(300), ' +
    'FORMATO_GRAVACAO VARCHAR(10) DEFAULT ''mp4'', ' +
    'ATIVO CHAR(1) DEFAULT ''S'', ' +
    'ULTIMO_USO TIMESTAMP';
  if not CriarTabelaSeNaoExistir('STREAM_PERFIS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_STREAM_PERFIS_ID', AErro) then begin Result := False; Exit; end;

  ExecutarSeedSeNaoExiste('SELECT 1 FROM STREAM_PERFIS WHERE ID_PERFIL = 1',
    'INSERT INTO STREAM_PERFIS (ID_PERFIL, NOME, PROTOCOLO, SERVIDOR_URL, CHAVE_STREAM, VIDEO_KBPS, AUDIO_KBPS, FPS, LARGURA, ALTURA, ENCODER_PRESET, HW_ENCODER, PASTA_GRAVACAO, FORMATO_GRAVACAO, ATIVO) ' +
    'VALUES (1, ''Gravacao Local HD (MP4)'', ''FILE'', '''', '''', 6000, 192, 30, 1920, 1080, ''veryfast'', ''auto'', ''RECORDINGS'', ''mp4'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM STREAM_PERFIS WHERE ID_PERFIL = 2',
    'INSERT INTO STREAM_PERFIS (ID_PERFIL, NOME, PROTOCOLO, SERVIDOR_URL, CHAVE_STREAM, VIDEO_KBPS, AUDIO_KBPS, FPS, LARGURA, ALTURA, ENCODER_PRESET, HW_ENCODER, PASTA_GRAVACAO, FORMATO_GRAVACAO, ATIVO) ' +
    'VALUES (2, ''YouTube Live RTMPS 1080p30'', ''RTMPS'', ''rtmps://a.rtmps.youtube.com/live2'', '''', 4500, 160, 30, 1920, 1080, ''veryfast'', ''auto'', ''RECORDINGS'', ''mp4'', ''S'')', AErro);
  ExecutarComandoSQL('SET GENERATOR GEN_STREAM_PERFIS_ID TO 10', AErro);

  if not AdicionarCampoSeNaoExistir('CONFIGURACOES', 'GRAVACAO_PASTA', 'VARCHAR(300)', AErro) then begin Result := False; Exit; end;
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 012 concluida com sucesso.'#13#10;
end;

{ Release 13: Web Controller Remoto, Atalhos/MIDI e Cameras PTZ }
function AplicarRelease_013(var ALog: string; out AErro: string): Boolean;
var
  Def: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 013: Atalhos/MIDI, Web Controller e PTZ VISCA.'#13#10;

  Def :=
    'ID_ATALHO INTEGER NOT NULL PRIMARY KEY, ' +
    'ORIGEM VARCHAR(15) NOT NULL, ' +
    'CODIGO_TECLA INTEGER DEFAULT 0, ' +
    'MODIFICADOR INTEGER DEFAULT 0, ' +
    'CANAL_MIDI INTEGER DEFAULT 0, ' +
    'NOTA_MIDI INTEGER DEFAULT 0, ' +
    'ACAO VARCHAR(60) NOT NULL, ' +
    'PARAMETRO VARCHAR(120), ' +
    'DESCRICAO VARCHAR(120), ' +
    'ATIVO CHAR(1) DEFAULT ''S''';
  if not CriarTabelaSeNaoExistir('ATALHOS_MAPEAMENTO', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_ATALHOS_MAPEAMENTO_ID', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_ATALHOS_TECLA', 'ATALHOS_MAPEAMENTO', 'ORIGEM, CODIGO_TECLA, MODIFICADOR', AErro) then begin Result := False; Exit; end;

  ExecutarSeedSeNaoExiste('SELECT 1 FROM ATALHOS_MAPEAMENTO WHERE ACAO = ''TAKE_FADE''',
    'INSERT INTO ATALHOS_MAPEAMENTO (ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ACAO, PARAMETRO, DESCRICAO, ATIVO) ' +
    'VALUES (1, ''TECLADO'', 112, 0, 0, 0, ''TAKE_FADE'', '''', ''F1 - Transicao Fade para O Ar'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM ATALHOS_MAPEAMENTO WHERE ACAO = ''CUT''',
    'INSERT INTO ATALHOS_MAPEAMENTO (ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ACAO, PARAMETRO, DESCRICAO, ATIVO) ' +
    'VALUES (2, ''TECLADO'', 113, 0, 0, 0, ''CUT'', '''', ''F2 - Corte Seco (Cut)'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM ATALHOS_MAPEAMENTO WHERE ACAO = ''FTB''',
    'INSERT INTO ATALHOS_MAPEAMENTO (ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ACAO, PARAMETRO, DESCRICAO, ATIVO) ' +
    'VALUES (3, ''TECLADO'', 115, 0, 0, 0, ''FTB'', '''', ''F4 - Fade To Black'', ''S'')', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM ATALHOS_MAPEAMENTO WHERE ACAO = ''OVERLAY_TOGGLE'' AND PARAMETRO = ''3''',
    'INSERT INTO ATALHOS_MAPEAMENTO (ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ACAO, PARAMETRO, DESCRICAO, ATIVO) ' +
    'VALUES (4, ''TECLADO'', 114, 0, 0, 0, ''OVERLAY_TOGGLE'', ''3'', ''F3 - Alternar Lower-Third Overlay 3'', ''S'')', AErro);
  ExecutarComandoSQL('SET GENERATOR GEN_ATALHOS_MAPEAMENTO_ID TO 20', AErro);

  Def :=
    'ID_CAMERA INTEGER NOT NULL PRIMARY KEY, ' +
    'NOME VARCHAR(60) NOT NULL, ' +
    'PROTOCOLO VARCHAR(20) DEFAULT ''VISCA_UDP'', ' +
    'HOST_IP VARCHAR(120) NOT NULL, ' +
    'PORTA INTEGER DEFAULT 52381, ' +
    'USUARIO VARCHAR(60), ' +
    'SENHA VARCHAR(120), ' +
    'ATIVO CHAR(1) DEFAULT ''S''';
  if not CriarTabelaSeNaoExistir('PTZ_CAMERAS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_PTZ_CAMERAS_ID', AErro) then begin Result := False; Exit; end;

  Def :=
    'ID_PRESET INTEGER NOT NULL PRIMARY KEY, ' +
    'ID_CAMERA INTEGER NOT NULL, ' +
    'SLOT_NUMERO INTEGER NOT NULL, ' +
    'NOME VARCHAR(60) NOT NULL, ' +
    'POS_PAN INTEGER DEFAULT 0, ' +
    'POS_TILT INTEGER DEFAULT 0, ' +
    'POS_ZOOM INTEGER DEFAULT 0';
  if not CriarTabelaSeNaoExistir('PTZ_PRESETS', Def, AErro) then begin Result := False; Exit; end;
  if not CriarGeneratorSeNaoExistir('GEN_PTZ_PRESETS_ID', AErro) then begin Result := False; Exit; end;
  if not CriarIndiceSeNaoExistir('IDX_PTZ_PRESETS_CAM', 'PTZ_PRESETS', 'ID_CAMERA, SLOT_NUMERO', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 013 concluida com sucesso.'#13#10;
end;

{ Release 14: Bloqueio persistente de tentativas de login em OPERADORES }
function AplicarRelease_014(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 014: Bloqueio persistente de login em OPERADORES.'#13#10;

  if not AdicionarCampoSeNaoExistir('OPERADORES', 'TENTATIVAS_FALHAS', 'INTEGER DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('OPERADORES', 'BLOQUEADO_ATE', 'TIMESTAMP', AErro) then begin Result := False; Exit; end;
  ExecutarComandoSQL('UPDATE OPERADORES SET TENTATIVAS_FALHAS = 0 WHERE TENTATIVAS_FALHAS IS NULL', AErro);

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 014 concluida com sucesso.'#13#10;
end;

{ Release 15: Migra atalhos padrao F1..F4 para Ctrl+Shift+F1..F4 evitando conflito com acoes locais }
function AplicarRelease_015(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 015: Migrando atalhos padrao F1..F4 para Ctrl+Shift.'#13#10;

  if TabelaExiste('ATALHOS_MAPEAMENTO') then
  begin
    if not ExecutarComandoSQL(
      'UPDATE ATALHOS_MAPEAMENTO SET MODIFICADOR = 6, DESCRICAO = ''Ctrl+Shift+F1 - Transicao Fade para O Ar'' ' +
      'WHERE ID_ATALHO = 1 AND UPPER(ORIGEM) = ''TECLADO'' AND CODIGO_TECLA = 112 AND MODIFICADOR = 0 AND UPPER(ACAO) = ''TAKE_FADE''', AErro) then
    begin
      Result := False;
      Exit;
    end;
    if not ExecutarComandoSQL(
      'UPDATE ATALHOS_MAPEAMENTO SET MODIFICADOR = 6, DESCRICAO = ''Ctrl+Shift+F2 - Corte Seco (Cut)'' ' +
      'WHERE ID_ATALHO = 2 AND UPPER(ORIGEM) = ''TECLADO'' AND CODIGO_TECLA = 113 AND MODIFICADOR = 0 AND UPPER(ACAO) = ''CUT''', AErro) then
    begin
      Result := False;
      Exit;
    end;
    if not ExecutarComandoSQL(
      'UPDATE ATALHOS_MAPEAMENTO SET MODIFICADOR = 6, DESCRICAO = ''Ctrl+Shift+F4 - Fade To Black'' ' +
      'WHERE ID_ATALHO = 3 AND UPPER(ORIGEM) = ''TECLADO'' AND CODIGO_TECLA = 115 AND MODIFICADOR = 0 AND UPPER(ACAO) = ''FTB''', AErro) then
    begin
      Result := False;
      Exit;
    end;
    if not ExecutarComandoSQL(
      'UPDATE ATALHOS_MAPEAMENTO SET MODIFICADOR = 6, DESCRICAO = ''Ctrl+Shift+F3 - Alternar Lower-Third Overlay 3'' ' +
      'WHERE ID_ATALHO = 4 AND UPPER(ORIGEM) = ''TECLADO'' AND CODIGO_TECLA = 114 AND MODIFICADOR = 0 AND UPPER(ACAO) = ''OVERLAY_TOGGLE''', AErro) then
    begin
      Result := False;
      Exit;
    end;
  end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 015 concluida com sucesso.'#13#10;
end;

{ Release 16: Tabela AGENDA_CULTO para fila unificada heterogenea do culto }
function AplicarRelease_016(var ALog: string; out AErro: string): Boolean;
var
  Def: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 016: Criando tabela AGENDA_CULTO.'#13#10;

  Def :=
    'ID_AGENDA INTEGER NOT NULL PRIMARY KEY, ' +
    'ORDEM INTEGER DEFAULT 0, ' +
    'TIPO_MODULO VARCHAR(20) NOT NULL, ' +
    'TITULO VARCHAR(180) NOT NULL, ' +
    'SUBTITULO VARCHAR(180), ' +
    'REF_ID INTEGER DEFAULT 0, ' +
    'REF_CHAVE VARCHAR(300), ' +
    'OBSERVACAO VARCHAR(250), ' +
    'CONCLUIDO CHAR(1) DEFAULT ''N'', ' +
    'DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP';
  if not CriarTabelaSeNaoExistir('AGENDA_CULTO', Def, AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarGeneratorSeNaoExistir('GEN_AGENDA_CULTO_ID', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarIndiceSeNaoExistir('IDX_AGENDA_CULTO_ORD', 'AGENDA_CULTO', 'ORDEM, ID_AGENDA', AErro) then
  begin
    Result := False;
    Exit;
  end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 016 concluida com sucesso.'#13#10;
end;

{ Release 17: Agenda Semanal de Cultos (CULTOS_SEMANA) & Historico de Cultos (HISTORICO_CULTO) }
function AplicarRelease_017(var ALog: string; out AErro: string): Boolean;
var
  Def, Trig: string;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 017: Tabelas CULTOS_SEMANA e HISTORICO_CULTO.'#13#10;

  Def :=
    'ID_CULTO INTEGER NOT NULL PRIMARY KEY, ' +
    'DIA_SEMANA INTEGER NOT NULL, ' +
    'TURNO INTEGER DEFAULT 1 NOT NULL, ' +
    'NOME_CULTO VARCHAR(80), ' +
    'ATIVO CHAR(1) DEFAULT ''N'' NOT NULL, ' +
    'HORA_INICIO VARCHAR(5), ' +
    'HORA_FIM VARCHAR(5), ' +
    'TOLERANCIA_MIN INTEGER DEFAULT 15, ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP';
  if not CriarTabelaSeNaoExistir('CULTOS_SEMANA', Def, AErro) then
  begin
    Result := False;
    Exit;
  end;

  Def :=
    'ID_HISTORICO INTEGER NOT NULL PRIMARY KEY, ' +
    'DATA_HORA TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL, ' +
    'USUARIO VARCHAR(50), ' +
    'OPERADOR_NOME VARCHAR(100), ' +
    'MODULO VARCHAR(20) NOT NULL, ' +
    'TIPO_ACAO VARCHAR(40) NOT NULL, ' +
    'TITULO_RESUMO VARCHAR(200) NOT NULL, ' +
    'DETALHES VARCHAR(250), ' +
    'CONTEUDO_COMPLETO BLOB SUB_TYPE TEXT, ' +
    'REF_ID INTEGER DEFAULT 0, ' +
    'REF_CHAVE VARCHAR(250), ' +
    'DENTRO_CULTO CHAR(1) DEFAULT ''N'' NOT NULL, ' +
    'ID_CULTO_SEMANA INTEGER DEFAULT 0, ' +
    'NOME_CULTO_REF VARCHAR(100)';
  if not CriarTabelaSeNaoExistir('HISTORICO_CULTO', Def, AErro) then
  begin
    Result := False;
    Exit;
  end;

  if not CriarGeneratorSeNaoExistir('GEN_HISTORICO_CULTO_ID', AErro) then
  begin
    Result := False;
    Exit;
  end;

  Trig :=
    'CREATE TRIGGER BI_HISTORICO_CULTO FOR HISTORICO_CULTO ' +
    'ACTIVE BEFORE INSERT POSITION 0 ' +
    'AS BEGIN ' +
    '  IF (NEW.ID_HISTORICO IS NULL) THEN ' +
    '    NEW.ID_HISTORICO = GEN_ID(GEN_HISTORICO_CULTO_ID, 1); ' +
    'END';
  CriarTriggerSeNaoExistir('BI_HISTORICO_CULTO', Trig, AErro);
  CriarIndiceSeNaoExistir('IDX_HIST_CULTO_DT', 'HISTORICO_CULTO', 'DATA_HORA', AErro);
  CriarIndiceSeNaoExistir('IDX_HIST_CULTO_MOD', 'HISTORICO_CULTO', 'MODULO', AErro);

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 017 concluida com sucesso.'#13#10;
end;

{ Release 18: Indices de Performance, Buses C/D, Snapshot Completo de Presets e HW Encoder }
function AplicarRelease_018(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 018: Indices, Audio Buses C/D, Presets Completos e HW Encoder.'#13#10;

  // 1. 5 Indices de performance e consulta operacional
  CriarIndiceSeNaoExistir('IDX_DESTAQUES_DATA', 'DESTAQUES', 'DATA_CADASTRO', AErro);
  CriarIndiceSeNaoExistir('IDX_AGENDA_ORDEM', 'AGENDA_CULTO', 'ORDEM, ID_AGENDA', AErro);
  CriarIndiceSeNaoExistir('IDX_HISTORICO_DATA', 'HISTORICO_CULTO', 'DATA_HORA', AErro);
  CriarIndiceSeNaoExistir('IDX_HINOS_PASTA_NUM', 'HINOS', 'PASTA, NUMERO', AErro);
  CriarIndiceSeNaoExistir('IDX_STREAM_PERFIS_ATIVO', 'STREAM_PERFIS', 'ATIVO, ID_PERFIL', AErro);

  // 2. Seeds dos barramentos AUDIO_BUSES C e D (vMix 29 Pro)
  ExecutarSeedSeNaoExiste('SELECT 1 FROM AUDIO_BUSES WHERE CODIGO = ''C''',
    'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
    'VALUES (4, ''C'', ''Bus C (Gravacao)'', 0.00, ''N'', ''N'', ''N'', -28.00, -10.00)', AErro);
  ExecutarSeedSeNaoExiste('SELECT 1 FROM AUDIO_BUSES WHERE CODIGO = ''D''',
    'INSERT INTO AUDIO_BUSES (ID_BUS, CODIGO, NOME, GANHO_DB, MUDO, SOLO, DUCKING_ATIVO, DUCKING_THRESHOLD_DB, DUCKING_REDUCAO_DB) ' +
    'VALUES (5, ''D'', ''Bus D (Auxiliar)'', 0.00, ''N'', ''N'', ''N'', -28.00, -10.00)', AErro);

  // 3. Campos completos de snapshot em CULTOS_PRESETS_ITENS e HW_ENCODER em STREAM_PERFIS
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'CHROMA_TOLERANCIA', 'INTEGER DEFAULT 48', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'VOLUME', 'INTEGER DEFAULT 100', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'AUDIO_ATIVO', 'CHAR(1) DEFAULT ''S''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'LOOP_ATIVO', 'CHAR(1) DEFAULT ''N''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'MARK_IN_SEG', 'NUMERIC(10,2) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'MARK_OUT_SEG', 'NUMERIC(10,2) DEFAULT 0', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'VELOCIDADE', 'NUMERIC(6,2) DEFAULT 1.00', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'AUTO_NEXT', 'CHAR(1) DEFAULT ''N''', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('CULTOS_PRESETS_ITENS', 'DISPOSITIVO_ID', 'VARCHAR(300)', AErro) then begin Result := False; Exit; end;
  if not AdicionarCampoSeNaoExistir('STREAM_PERFIS', 'HW_ENCODER', 'VARCHAR(30) DEFAULT ''auto''', AErro) then begin Result := False; Exit; end;

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 018 concluida com sucesso.'#13#10;
end;

{ Release 19: Remocao de indices duplicados, versao biblica e versionamento otimista (VERSAO_DOC) }
function AplicarRelease_019(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 019: Limpeza de indices duplicados e colunas VERSAO / VERSAO_DOC.'#13#10;

  if not RemoverIndiceSeExistir('IDX_AGENDA_ORDEM', AErro) then begin Result := False; Exit; end;
  if not RemoverIndiceSeExistir('IDX_HISTORICO_DATA', AErro) then begin Result := False; Exit; end;

  if TabelaExiste('BIBLIA_VERSICULOS') then
    if not AdicionarCampoSeNaoExistir('BIBLIA_VERSICULOS', 'VERSAO', 'VARCHAR(20) DEFAULT ''ARC''', AErro) then begin Result := False; Exit; end;

  if TabelaExiste('DESTAQUES') then
    if not AdicionarCampoSeNaoExistir('DESTAQUES', 'VERSAO_DOC', 'INTEGER DEFAULT 1', AErro) then begin Result := False; Exit; end;

  if TabelaExiste('AGENDA_CULTO') then
    if not AdicionarCampoSeNaoExistir('AGENDA_CULTO', 'VERSAO_DOC', 'INTEGER DEFAULT 1', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 019 concluida com sucesso.'#13#10;
end;

{ Release 20: Indices compostos de alta velocidade para Biblia e Itens de Estudos + Arquitetura Unificada }
function AplicarRelease_020(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 020: Indices compostos BIBLIA_VERSICULOS e ESTUDOS_ITENS.'#13#10;

  if TabelaExiste('BIBLIA_VERSICULOS') then
    if not CriarIndiceSeNaoExistir('IDX_BIBLIA_VERS_LIV_CAP', 'BIBLIA_VERSICULOS', 'ID_LIVRO, CAPITULO, VERSICULO', AErro) then begin Result := False; Exit; end;

  if TabelaExiste('ESTUDOS_ITENS') then
    if not CriarIndiceSeNaoExistir('IDX_ESTUDOS_ITENS_EST_ORD', 'ESTUDOS_ITENS', 'ID_ESTUDO, ORDEM', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 020 concluida com sucesso.'#13#10;
end;

{ Release 21: Stage Display (/palco), Modo Congregacao (/igreja), Tally Light e Presenca Multi-Operador }
function AplicarRelease_021(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 021: Stage Display, Modo Congregacao, Tally Light e Presenca.'#13#10;

  if TabelaExiste('BIBLIA_VERSICULOS') then
    if not CriarIndiceSeNaoExistir('IDX_BIBLIA_VERS_VERSAO', 'BIBLIA_VERSICULOS', 'VERSAO, ID_LIVRO, CAPITULO', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 021 concluida com sucesso.'#13#10;
end;

{ Release 22: Broadcast Studio Pro, Monitor SVG/JPEG Ao Vivo, Audio Mixer Remoto, PTZ Contínuo e Telestrator }
function AplicarRelease_022(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 022: Broadcast Studio Pro, Audio Mixer Remoto, PTZ e Telestrator.'#13#10;

  if TabelaExiste('PTZ_PRESETS') then
    if not CriarIndiceSeNaoExistir('IDX_PTZ_PRESETS_CAM_SLOT', 'PTZ_PRESETS', 'ID_CAMERA, SLOT_NUMERO', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 022 concluida com sucesso.'#13#10;
end;

{ Release 23: Edicao Persistente de Letras de Hinos, Relatorio CCLI de Cultos e Retencao Automatica }
function AplicarRelease_023(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Aplicando Release 023: Edicao Persistente de Hinos, Relatorio CCLI e Governanca.'#13#10;

  if TabelaExiste('HISTORICO_CULTO') then
    if not CriarIndiceSeNaoExistir('IDX_HIST_CULTO_MOD_DATA', 'HISTORICO_CULTO', 'MODULO, DENTRO_CULTO, DATA_HORA', AErro) then begin Result := False; Exit; end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 023 concluida com sucesso.'#13#10;
end;

{ Release 24: Motor ZIP/OOXML Nativo + Indexacao Incremental de Hinos + Smart Agenda Timeline }
function AplicarRelease_024(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 024: Indexacao Incremental de Hinos (MTIME/Tamanho), Smart Agenda Timeline e Boot Lazy-Open.'#13#10;

  if TabelaExiste('HINOS') then
  begin
    if not AdicionarCampoSeNaoExistir('HINOS', 'ARQ_MTIME', 'INTEGER DEFAULT 0', AErro) then
    begin
      Result := False;
      Exit;
    end;
    if not AdicionarCampoSeNaoExistir('HINOS', 'ARQ_TAMANHO', 'INTEGER DEFAULT 0', AErro) then
    begin
      Result := False;
      Exit;
    end;
    if not CriarIndiceSeNaoExistir('IDX_HINOS_CAMINHO_ARQ', 'HINOS', 'CAMINHO_ARQUIVO', AErro) then
    begin
      Result := False;
      Exit;
    end;
  end;

  if TabelaExiste('AGENDA_CULTO') then
  begin
    if not AdicionarCampoSeNaoExistir('AGENDA_CULTO', 'DURACAO_SEG', 'INTEGER DEFAULT 240', AErro) then
    begin
      Result := False;
      Exit;
    end;
    ExecutarComandoSQL('UPDATE AGENDA_CULTO SET DURACAO_SEG = 240 WHERE DURACAO_SEG IS NULL OR DURACAO_SEG <= 0');
  end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 024 concluida com sucesso.'#13#10;
end;

{ Release 25: Modulo Documentos da Igreja (Tabela de Passes, Tabela Diaconos e Envelopes) }
function AplicarRelease_025(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 025: Modulo Documentos da Igreja (DOC_PASSES_TABELA, DOC_DIACONOS_ESCALA, DOC_ENVELOPES, DOC_IGREJA_CONFIG).'#13#10;

  if not CriarTabelaSeNaoExistir('DOC_PASSES_TABELA',
    'ID_TABELA INTEGER NOT NULL PRIMARY KEY, ' +
    'MES_REF VARCHAR(30), ' +
    'ANO_REF INTEGER DEFAULT 2026, ' +
    'TITULO VARCHAR(200), ' +
    'ENTRADA NUMERIC(15,2) DEFAULT 0, ' +
    'SAIDA NUMERIC(15,2) DEFAULT 0, ' +
    'VALOR_UNIT NUMERIC(15,2) DEFAULT 4.50, ' +
    'AUTO_SAIDA CHAR(1) DEFAULT ''S'', ' +
    'DADOS_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'SINCRONIZADO CHAR(1) DEFAULT ''S'', ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarGeneratorSeNaoExistir('GEN_DOC_PASSES_ID', AErro) then
  begin
    Result := False;
    Exit;
  end;

  if not CriarTabelaSeNaoExistir('DOC_DIACONOS_ESCALA',
    'ID_ESCALA INTEGER NOT NULL PRIMARY KEY, ' +
    'TITULO VARCHAR(200), ' +
    'MES_REF VARCHAR(30), ' +
    'ANO_REF INTEGER DEFAULT 2026, ' +
    'DIACONOS_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'LINHAS_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'ORIGEM VARCHAR(30) DEFAULT ''EXCEL'', ' +
    'LINHA_EXCEL INTEGER DEFAULT 0, ' +
    'SINCRONIZADO CHAR(1) DEFAULT ''S'', ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarGeneratorSeNaoExistir('GEN_DOC_DIACONOS_ID', AErro) then
  begin
    Result := False;
    Exit;
  end;

  if not CriarTabelaSeNaoExistir('DOC_ENVELOPES',
    'ID_ENVELOPE INTEGER NOT NULL PRIMARY KEY, ' +
    'NOME VARCHAR(200) NOT NULL, ' +
    'ENDERECO VARCHAR(250), ' +
    'BAIRRO VARCHAR(120), ' +
    'TELEFONE VARCHAR(120), ' +
    'IMPRIMIR VARCHAR(2) DEFAULT '''', ' +
    'ORIGEM VARCHAR(20) DEFAULT ''BOTH'', ' +
    'DIFF_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'IMPRESSO CHAR(1) DEFAULT ''N'', ' +
    'DATA_IMPRESSAO VARCHAR(30), ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarGeneratorSeNaoExistir('GEN_DOC_ENVELOPES_ID', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarIndiceSeNaoExistir('IDX_DOC_ENV_NOME', 'DOC_ENVELOPES', 'NOME', AErro) then
  begin
    Result := False;
    Exit;
  end;
  if not CriarIndiceSeNaoExistir('IDX_DOC_ENV_BAIRRO', 'DOC_ENVELOPES', 'BAIRRO', AErro) then
  begin
    Result := False;
    Exit;
  end;

  if not CriarTabelaSeNaoExistir('DOC_IGREJA_CONFIG',
    'CHAVE VARCHAR(60) NOT NULL PRIMARY KEY, ' +
    'VALOR_JSON BLOB SUB_TYPE 1 SEGMENT SIZE 80, ' +
    'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', AErro) then
  begin
    Result := False;
    Exit;
  end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 025 concluida com sucesso.'#13#10;
end;

{ Release 26: Estabilidade do modulo Materias (sem alteracao de estrutura no banco) }
function AplicarRelease_026(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 026: Correcoes de estabilidade do modulo Materias (somente executavel).'#13#10;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 026 concluida com sucesso.'#13#10;
end;

{ Release 27: Medley de hinos dinamico (campo HINOS.SELECIONADO) e
  separacao da Pesquisa de Escrituras }
function AplicarRelease_027(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 027: Campo SELECIONADO na tabela HINOS (medley de hinos).'#13#10;

  if not AdicionarCampoSeNaoExistir('HINOS', 'SELECIONADO', 'VARCHAR(5)', AErro) then
  begin
    Result := False;
    Exit;
  end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 027 concluida com sucesso.'#13#10;
end;

{ Release 28: Correcoes de digitacao no texto da Biblia (lista em uCorrecoesBiblia) }
function AplicarRelease_028(var ALog: string; out AErro: string): Boolean;
var
  Trechos: Integer;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 028: Correcoes de digitacao no texto da Biblia.'#13#10;

  if TabelaExiste('BIBLIA_VERSICULOS') then
  begin
    if not CorrigirTextoBiblia(dmDados.cnMestre, Trechos, AErro) then
    begin
      Result := False;
      Exit;
    end;
    ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Trechos corrigidos: ' + IntToStr(Trechos) + #13#10;
  end;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 028 concluida com sucesso.'#13#10;
end;

{ Release 29: Travamento de video de rede no modulo Materias (sem alteracao de estrutura no banco) }
function AplicarRelease_029(var ALog: string; out AErro: string): Boolean;
begin
  Result := True;
  AErro := '';
  ALog := ALog + FormatDateTime('hh:nn:ss', Now) +
    ' - Aplicando Release 029: Correcao do travamento de video de rede no modulo Materias (somente executavel).'#13#10;

  ExecutarComandoSQL(
    'UPDATE CONFIGURACOES SET ' +
    '  VERSAO_SISTEMA = ''' + VERSAO_SISTEMA_ATUAL + ''', ' +
    '  DATA_ULTIMA_ATUALIZACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID_CONFIG = 1');

  ALog := ALog + FormatDateTime('hh:nn:ss', Now) + ' - Release 029 concluida com sucesso.'#13#10;
end;


{ ----------------------------------------------------------------------------
  Rotina orquestradora: executa todas as releases pendentes em sequencia
---------------------------------------------------------------------------- }
function ProcessarAtualizacaoReleases(out ATotalAplicadas: Integer; out AMensagens: string): Boolean;
var
  iReleaseBanco: Integer;
  LogRelease: string;
  Erro: string;
  SucessoRelease: Boolean;
  DatasetsAbertos: Boolean;
  ChaveBanco: string;
begin
  Result := True;
  ATotalAplicadas := 0;
  AMensagens := '';

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AMensagens := 'Banco de dados desconectado. Impossivel verificar releases.';
    Result := False;
    Exit;
  end;

  ChaveBanco := UpperCase(Trim(dmDados.cnMestre.Server) + '|' + Trim(dmDados.cnMestre.Path));
  if (ChaveBanco <> '') and (G_UltimaBancoVerificado = ChaveBanco) then
    Exit;

  // 1. Caminho rapido: se CONTROLE_VERSAO ja existe e esta na ultima release, nao fecha datasets nem escreve log repetido
  if TabelaExiste('CONTROLE_VERSAO') then
  begin
    iReleaseBanco := ObterUltimaReleaseBanco;
    if iReleaseBanco >= ULTIMA_RELEASE_CODIGO then
    begin
      G_UltimaBancoVerificado := ChaveBanco;
      Exit;
    end;
  end;

  // 2. Fecha temporariamente datasets para liberar locks de metadados no Firebird (somente quando ha release pendente)
  DatasetsAbertos := False;
  try
    if dmDados.qrDedicatorias.Active then begin dmDados.qrDedicatorias.Close; DatasetsAbertos := True; end;
    if dmDados.qrHinos.Active        then begin dmDados.qrHinos.Close;        DatasetsAbertos := True; end;
    if dmDados.qrMaterias.Active     then begin dmDados.qrMaterias.Close;     DatasetsAbertos := True; end;
    if dmDados.qrDestaques.Active    then begin dmDados.qrDestaques.Close;    DatasetsAbertos := True; end;
    if dmDados.qrOperadores.Active   then begin dmDados.qrOperadores.Close;   DatasetsAbertos := True; end;
    if dmDados.qrConfig.Active       then begin dmDados.qrConfig.Close;       DatasetsAbertos := True; end;

    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.Commit;
  except
    on E: Exception do
      GravarLogRelease('Aviso ao fechar datasets para release: ' + E.Message);
  end;

  try
    // 3. Garante as tabelas de controle de versoes e releases no banco
    if not GarantirTabelaControleReleases(Erro) then
    begin
      AMensagens := 'Falha ao preparar tabelas de controle de releases: ' + Erro;
      Result := False;
      Exit;
    end;

    // 4. Busca no banco a ultima release gravada
    iReleaseBanco := ObterUltimaReleaseBanco;
    GravarLogRelease(Format('Verificacao de releases: Ultima gravada no banco = %d | Ultima do executavel = %d',
      [iReleaseBanco, ULTIMA_RELEASE_CODIGO]));

    // Se o banco ja esta na ultima release (ou superior), nada a fazer
    if iReleaseBanco >= ULTIMA_RELEASE_CODIGO then
    begin
      G_UltimaBancoVerificado := ChaveBanco;
      Exit;
    end;

    // 4. Vai passando por cada funcao para atualizar cada release sequencialmente ate a ultima do momento

    // --- RELEASE 1 ---
    if (iReleaseBanco < 1) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_001(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(1, '1.0.0', 'Marco Zero - Estrutura inicial e indices', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(1, '1.0.0', 'Marco Zero');
        iReleaseBanco := 1;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(1, '1.0.0', 'Marco Zero - Estrutura inicial e indices', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 001: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 2 ---
    if (iReleaseBanco < 2) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_002(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(2, '1.0.1', 'Novos campos em configuracoes, operadores, hinos e tabela log_sistema', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(2, '1.0.1', 'Novos campos e auditoria');
        iReleaseBanco := 2;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(2, '1.0.1', 'Novos campos em configuracoes, operadores, hinos e tabela log_sistema', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 002: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 3 ---
    if (iReleaseBanco < 3) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_003(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(3, '1.0.2', 'vMix Studio Pro: Campos de Audio, Loop e Duracao na tabela MATERIAS', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(3, '1.0.2', 'vMix Studio Pro midias');
        iReleaseBanco := 3;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(3, '1.0.2', 'vMix Studio Pro: Campos de Audio, Loop e Duracao na tabela MATERIAS', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 003: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 4 ---
    if (iReleaseBanco < 4) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_004(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(4, '1.0.3', 'Seguranca: Hash SHA-256 com Salt, Bloqueio contra Forca Bruta e Auditoria', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(4, '1.0.3', 'Seguranca e senhas');
        iReleaseBanco := 4;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(4, '1.0.3', 'Seguranca: Hash SHA-256 com Salt, Bloqueio contra Forca Bruta e Auditoria', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 004: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 5 ---
    if (iReleaseBanco < 5) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_005(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(5, '1.0.4', 'Acervo completo Mensagens W. M. Branham (Tabernaculo da Fe) e Modulo de Estudos', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(5, '1.0.4', 'Acervo Mensagens e Estudos');
        iReleaseBanco := 5;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(5, '1.0.4', 'Acervo completo Mensagens W. M. Branham (Tabernaculo da Fe) e Modulo de Estudos', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 005: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 6 ---
    if (iReleaseBanco < 6) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_006(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(6, '1.0.5', 'Pesquisador de Letras na Internet (letras.mus.br) e Facilitador de Slides', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(6, '1.0.5', 'Pesquisador de Letras');
        iReleaseBanco := 6;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(6, '1.0.5', 'Pesquisador de Letras na Internet (letras.mus.br) e Facilitador de Slides', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 006: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 7 ---
    if (iReleaseBanco < 7) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_007(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(7, '1.0.6', 'Persistencia dos Hinarios Selecionados na tabela CONFIGURACOES', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(7, '1.0.6', 'Persistencia de Hinarios');
        iReleaseBanco := 7;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(7, '1.0.6', 'Persistencia dos Hinarios Selecionados na tabela CONFIGURACOES', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 007: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 8 ---
    if (iReleaseBanco < 8) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_008(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(8, '1.0.7', 'vMix Broadcast GPU: Mark In/Out, Velocidade, Auto-Next e Overlays 1..4', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(8, '1.0.7', 'vMix Broadcast GPU');
        iReleaseBanco := 8;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(8, '1.0.7', 'vMix Broadcast GPU: Mark In/Out, Velocidade, Auto-Next e Overlays 1..4', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 008: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 9 ---
    if (iReleaseBanco < 9) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_009(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(9, '1.0.8', 'Audio Mixer WASAPI, Buses Master/A/B, Chroma Key e Presets de Culto', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(9, '1.0.8', 'Audio Mixer e Chroma');
        iReleaseBanco := 9;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(9, '1.0.8', 'Audio Mixer WASAPI, Buses Master/A/B, Chroma Key e Presets de Culto', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 009: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 10 ---
    if (iReleaseBanco < 10) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_010(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(10, '1.0.9', 'Captura ao Vivo DirectShow/Janela/Tela, Crop e Hardware Decode', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(10, '1.0.9', 'Captura e Crop');
        iReleaseBanco := 10;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(10, '1.0.9', 'Captura ao Vivo DirectShow/Janela/Tela, Crop e Hardware Decode', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 010: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 11 ---
    if (iReleaseBanco < 11) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_011(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(11, '1.1.0', 'Engine de Titulos GC Dinamicos, DataSources, MultiView e Stinger', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(11, '1.1.0', 'Titulos GC e MultiView');
        iReleaseBanco := 11;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(11, '1.1.0', 'Engine de Titulos GC Dinamicos, DataSources, MultiView e Stinger', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 011: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 12 ---
    if (iReleaseBanco < 12) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_012(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(12, '1.1.1', 'Streaming RTMP/RTMPS/SRT, Gravacao MP4/MKV e Bridge NDI/OMT', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(12, '1.1.1', 'Streaming e Gravacao');
        iReleaseBanco := 12;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(12, '1.1.1', 'Streaming RTMP/RTMPS/SRT, Gravacao MP4/MKV e Bridge NDI/OMT', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 012: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 13 ---
    if (iReleaseBanco < 13) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_013(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(13, '1.1.2', 'Web Controller HTTP, Atalhos/MIDI e Controle PTZ VISCA', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(13, '1.1.2', 'Web Controller, MIDI e PTZ');
        iReleaseBanco := 13;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(13, '1.1.2', 'Web Controller HTTP, Atalhos/MIDI e Controle PTZ VISCA', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 013: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 14 ---
    if (iReleaseBanco < 14) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_014(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(14, '1.1.2', 'Bloqueio persistente de tentativas de login em OPERADORES', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(14, '1.1.2', 'Seguranca de login persistente');
        iReleaseBanco := 14;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(14, '1.1.2', 'Bloqueio persistente de tentativas de login em OPERADORES', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 014: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 15 ---
    if (iReleaseBanco < 15) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_015(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(15, '1.1.2', 'Migracao de atalhos F1..F4 para Ctrl+Shift evitando conflitos locais', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(15, '1.1.2', 'Atalhos Ctrl+Shift+F1..F4');
        iReleaseBanco := 15;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(15, '1.1.2', 'Migracao de atalhos F1..F4 para Ctrl+Shift evitando conflitos locais', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 015: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 16 ---
    if (iReleaseBanco < 16) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_016(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(16, '1.1.2', 'Agenda unificada heterogenea / Fila do Culto (AGENDA_CULTO)', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(16, '1.1.2', 'Agenda unificada heterogenea do culto');
        iReleaseBanco := 16;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(16, '1.1.2', 'Agenda unificada heterogenea / Fila do Culto (AGENDA_CULTO)', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 016: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 17 ---
    if (iReleaseBanco < 17) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_017(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(17, '1.1.2', 'Configuracao semanal de cultos (CULTOS_SEMANA) e Historico do Culto (HISTORICO_CULTO)', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(17, '1.1.2', 'Horarios de Culto e Historico');
        iReleaseBanco := 17;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(17, '1.1.2', 'Configuracao semanal de cultos (CULTOS_SEMANA) e Historico do Culto (HISTORICO_CULTO)', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 017: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 18 ---
    if (iReleaseBanco < 18) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_018(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(18, '1.1.3', 'Indices de Performance, Buses C/D, Snapshot Completo de Presets e HW Encoder', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(18, '1.1.3', 'Indices, Buses C/D e Presets Completos');
        iReleaseBanco := 18;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(18, '1.1.3', 'Indices de Performance, Buses C/D, Snapshot Completo de Presets e HW Encoder', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 018: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 19 ---
    if (iReleaseBanco < 19) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_019(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(19, '1.1.4', 'Limpeza de indices duplicados, suporte multiversao biblica e VERSAO_DOC', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(19, '1.1.4', 'Indices limpos, Biblica VERSAO e VERSAO_DOC');
        iReleaseBanco := 19;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(19, '1.1.4', 'Limpeza de indices duplicados, suporte multiversao biblica e VERSAO_DOC', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 019: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 20 ---
    if (iReleaseBanco < 20) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_020(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(20, '1.1.5', 'Indices compostos Biblia/Estudos, Busca FTS5 local, Backup gbak e Crash Recovery', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(20, '1.1.5', 'Arquitetura Unificada, FTS5 Local e Backup gbak');
        iReleaseBanco := 20;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(20, '1.1.5', 'Indices compostos Biblia/Estudos, Busca FTS5 local, Backup gbak e Crash Recovery', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 020: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 21 ---
    if (iReleaseBanco < 21) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_021(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(21, '1.1.6', 'Stage Display (/palco), Modo Congregacao (/igreja), Tally Light e Presenca Multi-Operador', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(21, '1.1.6', 'Stage Display, Congregacao, Tally e Presenca');
        iReleaseBanco := 21;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(21, '1.1.6', 'Stage Display (/palco), Modo Congregacao (/igreja), Tally Light e Presenca Multi-Operador', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 021: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 22 ---
    if (iReleaseBanco < 22) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_022(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(22, '1.1.7', 'Broadcast Studio Pro, Monitor Ao Vivo, Audio Mixer Remoto, PTZ Continuo e Telestrator', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(22, '1.1.7', 'Broadcast Studio Pro, Audio Mixer e Telestrator');
        iReleaseBanco := 22;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(22, '1.1.7', 'Broadcast Studio Pro, Monitor Ao Vivo, Audio Mixer Remoto, PTZ Continuo e Telestrator', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 022: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 23 ---
    if (iReleaseBanco < 23) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_023(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(23, '1.1.8', 'Edicao Persistente de Letras de Hinos, Relatorio CCLI de Cultos e Retencao Automatica', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(23, '1.1.8', 'Edicao de Hinos, Relatorio CCLI e Governanca');
        iReleaseBanco := 23;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(23, '1.1.8', 'Edicao Persistente de Letras de Hinos, Relatorio CCLI de Cultos e Retencao Automatica', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 023: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 24 ---
    if (iReleaseBanco < 24) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_024(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(24, '1.2.0', 'Motor ZIP Nativo, Indexacao Incremental Hinos, Smart Agenda Timeline e Pos-Culto', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(24, '1.2.0', 'Engine ZIP Nativa, Smart Agenda e Pos-Culto');
        iReleaseBanco := 24;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(24, '1.2.0', 'Motor ZIP Nativo, Indexacao Incremental Hinos, Smart Agenda Timeline e Pos-Culto', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 024: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 25 ---
    if (iReleaseBanco < 25) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_025(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(25, '1.2.1', 'Modulo Documentos da Igreja: Tabela de Passes, Escala Diaconos e Envelopes', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(25, '1.2.1', 'Documentos da Igreja (Passes, Diaconos e Envelopes)');
        iReleaseBanco := 25;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(25, '1.2.1', 'Modulo Documentos da Igreja: Tabela de Passes, Escala Diaconos e Envelopes', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 025: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 26 ---
    if (iReleaseBanco < 26) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_026(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(26, '1.2.2', 'Estabilidade do modulo Materias (Take, miniaturas, arrastar arquivos, espelho de captura)', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(26, '1.2.2', 'Estabilidade do modulo Materias');
        iReleaseBanco := 26;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(26, '1.2.2', 'Estabilidade do modulo Materias (Take, miniaturas, arrastar arquivos, espelho de captura)', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 026: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 27 ---
    if (iReleaseBanco < 27) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_027(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(27, '1.2.3', 'Medley de hinos dinamico (HINOS.SELECIONADO) e Pesquisa de Escrituras', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(27, '1.2.3', 'Medley de hinos dinamico');
        iReleaseBanco := 27;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(27, '1.2.3', 'Medley de hinos dinamico (HINOS.SELECIONADO) e Pesquisa de Escrituras', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 027: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 28 ---
    if (iReleaseBanco < 28) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_028(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(28, '1.2.4', 'Correcoes de digitacao no texto da Biblia', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(28, '1.2.4', 'Correcoes no texto da Biblia');
        iReleaseBanco := 28;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(28, '1.2.4', 'Correcoes de digitacao no texto da Biblia', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 028: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASE 29 ---
    if (iReleaseBanco < 29) then
    begin
      LogRelease := '';
      SucessoRelease := AplicarRelease_029(LogRelease, Erro);
      if SucessoRelease then
      begin
        RegistrarRelease(29, '1.2.5', 'Correcao do travamento de video de rede em Materias Separadas', LogRelease, 'SUCESSO');
        GravarUltimaReleaseBanco(29, '1.2.5', 'Travamento de video de rede em Materias');
        iReleaseBanco := 29;
        Inc(ATotalAplicadas);
      end
      else
      begin
        RegistrarRelease(29, '1.2.5', 'Correcao do travamento de video de rede em Materias Separadas', LogRelease + ' ERRO: ' + Erro, 'ERRO');
        AMensagens := 'Falha na Release 029: ' + Erro;
        Result := False;
        Exit;
      end;
    end;

    // --- RELEASES FUTURAS: Adicionar aqui no mesmo padrao ---
    // if (iReleaseBanco < 17) then begin ... end;

    // 5. No fim de tudo, grava a ultima release atualizada com sucesso no banco
    GravarUltimaReleaseBanco(iReleaseBanco, VERSAO_SISTEMA_ATUAL, 'Processo de atualizacao concluido');
    G_UltimaBancoVerificado := ChaveBanco;

  finally
    // 6. Restaura e reabre os datasets e configuracoes necessarias (se ja estavam abertos)
    try
      dmDados.CarregarConfiguracoes;
      if DatasetsAbertos then
      begin
        dmDados.qrDedicatorias.Open;
        dmDados.qrHinos.Open;
        dmDados.qrMaterias.Open;
        dmDados.qrDestaques.Open;
        dmDados.qrOperadores.Open;
      end;
    except
      on E: Exception do
        GravarLogRelease('Aviso ao reabrir datasets apos releases: ' + E.Message);
    end;
  end;
end;

procedure ExecutarAtualizacaoReleases;
var
  Total: Integer;
  Msg: string;
begin
  try
    if ProcessarAtualizacaoReleases(Total, Msg) then
    begin
      if Total > 0 then
        GravarLogRelease(Format('Atualizacao de releases concluida: %d release(s) aplicada(s). Versao: %s',
          [Total, VERSAO_SISTEMA_ATUAL]))
      else
        GravarLogRelease('Verificacao de releases: banco de dados ja esta na versao mais recente.');
    end
    else
    begin
      GravarLogRelease('ALERTA: Ocorreu uma inconsistencia ao atualizar as releases do banco: ' + Msg);
    end;
  except
    on E: Exception do
      GravarLogRelease('Excecao fatal em ExecutarAtualizacaoReleases: ' + E.Message);
  end;
end;

initialization

finalization
  FreeAndNil(G_TabExisteCache);
  FreeAndNil(G_CampoExisteCache);
  FreeAndNil(G_GenExisteCache);
  FreeAndNil(G_TrigExisteCache);
  FreeAndNil(G_IdxExisteCache);

end.
