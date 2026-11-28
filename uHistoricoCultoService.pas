unit uHistoricoCultoService;

{==============================================================================
  Letras Utility - Servico de Agenda Semanal de Cultos & Historico de Acoes
  Classifica automaticamente toda projecao (Biblia, Mensagem, Hino, Midia)
  e criacao/edicao de Destaques como "Durante o Culto" ou "Fora do Horario"
  com base na configuracao semanal cadastrada em CULTOS_SEMANA.
 ==============================================================================}

interface

uses
  Windows, SysUtils, Classes, Math, IB_Components, IB_Access;

type
  TCultoSemanaItem = record
    IdCulto: Integer;      // 1..14 ((DiaSemana-1)*2 + Turno)
    DiaSemana: Integer;    // 1=Domingo .. 7=Sabado (DayOfWeek Delphi)
    Turno: Integer;        // 1=Principal, 2=2o Horario (ex: Manha/EBD ou Noite)
    NomeCulto: string;
    Ativo: Boolean;
    HoraInicio: string;    // 'HH:NN'
    HoraFim: string;       // 'HH:NN'
    ToleranciaMin: Integer;
  end;

  TArrayCultoSemana = array of TCultoSemanaItem;

  THistoricoCultoRegistro = record
    IdHistorico: Integer;
    DataHora: TDateTime;
    Usuario: string;
    OperadorNome: string;
    Modulo: string;           // 'BIBLIA' | 'MENSAGEM' | 'HINO' | 'DESTAQUE' | 'MATERIA' | 'IMAGEM'
    TipoAcao: string;         // 'PROJETOU_BIBLIA' | 'PROJETOU_MENSAGEM' | 'PROJETOU_HINO' | 'ABRIU_PPT_HINO' | 'CRIOU_DESTAQUE' | 'EDITOU_DESTAQUE' | 'PROJETOU_DESTAQUE' | 'PROJETOU_MATERIA' | 'PROJETOU_IMAGEM'
    TituloResumo: string;
    Detalhes: string;
    ConteudoCompleto: string;
    RefId: Integer;
    RefChave: string;
    DentroCulto: Boolean;
    IdCultoSemana: Integer;
    NomeCultoRef: string;
  end;

  THistoricoCultoArray = array of THistoricoCultoRegistro;

  THistoricoSessaoResumo = record
    ChaveSessao: string;      // '' = Todas; 'CULTO|yyyy-mm-dd|id' ou 'FORA|yyyy-mm-dd'
    Titulo: string;
    Subtitulo: string;
    DentroCulto: Boolean;
    IdCultoSemana: Integer;
    QtdAcoes: Integer;
    QtdHinos: Integer;
    QtdBiblia: Integer;
    QtdMensagens: Integer;
    QtdDestaques: Integer;
    DataRef: TDateTime;
  end;

  THistoricoSessaoArray = array of THistoricoSessaoResumo;

function NomeDiaSemanaPT(ADia1a7: Integer): string;
function NomeCurtoDiaSemanaPT(ADia1a7: Integer): string;
function ParseHoraHHNNParaMinutos(const AHoraStr: string; out AMinutos: Integer): Boolean;
function NormalizarHoraHHNN(const AStr, ADefault: string): string;
function MinutosParaHHNN(AMin: Integer): string;

function GarantirEstruturaHistoricoCulto: Boolean;
procedure InvalidarCacheCultosSemana;
function CarregarCultosSemana(out ALista: TArrayCultoSemana): Boolean;
function SalvarCultosSemana(const ALista: array of TCultoSemanaItem; out AErro: string): Boolean;

function ClassificarMomentoCulto(ADataHora: TDateTime;
  out AEmCulto: Boolean; out AIdCulto: Integer;
  out ANomeCulto, AInfoCompleta: string): Boolean;
procedure ObterStatusCultoAgora(out AEmCulto: Boolean;
  out AMensagemStatus, AProximoCultoStr: string);

procedure RegistrarHistoricoCulto(const AModulo, ATipoAcao, ATituloResumo,
  ADetalhes, AConteudoCompleto: string; ARefId: Integer = 0;
  const ARefChave: string = '');

function ListarHistoricoCulto(ADataIni, ADataFim: TDateTime;
  const AFiltroPeriodoCulto, AFiltroModulo, ABusca: string;
  out ALista: THistoricoCultoArray): Boolean;

procedure AgruparSessoesHistorico(const ALista: THistoricoCultoArray;
  out ASessoes: THistoricoSessaoArray);
function ChaveSessaoParaRegistro(const AReg: THistoricoCultoRegistro): string;

function ReclassificarHistoricoPelaAgendaAtual(out AQtdAtualizados: Integer;
  out AErro: string): Boolean;
function ExcluirRegistroHistoricoCulto(AIdHistorico: Integer): Boolean;
function LimparHistoricoForaDeCulto(out AQtdRemovidos: Integer): Boolean;

function ExportarHistoricoCultoArquivo(const ACaminhoArq: string;
  const ALista: THistoricoCultoArray; const ATituloRelatorio: string;
  AFormatoHTML: Boolean): Boolean;

implementation

uses
  udmDados, uAtualizaRelease;

procedure SafeCommit(ATrans: TIB_Transaction);
begin
  if (ATrans <> nil) and (ATrans.Started or ATrans.InTransaction or ATrans.TransactionIsActive) then
    ATrans.Commit;
end;

procedure SafeRollback(ATrans: TIB_Transaction);
begin
  if (ATrans <> nil) and (ATrans.Started or ATrans.InTransaction or ATrans.TransactionIsActive) then
    ATrans.Rollback;
end;

var
  GCacheCarregado: Boolean = False;
  GCultosCache: TArrayCultoSemana;
  GEstruturaGarantida: Boolean = False;

function NomeDiaSemanaPT(ADia1a7: Integer): string;
begin
  case ADia1a7 of
    1: Result := 'Domingo';
    2: Result := 'Segunda-feira';
    3: Result := 'Ter'#231'a-feira';
    4: Result := 'Quarta-feira';
    5: Result := 'Quinta-feira';
    6: Result := 'Sexta-feira';
    7: Result := 'S'#225'bado';
  else
    Result := 'Dia';
  end;
end;

function NomeCurtoDiaSemanaPT(ADia1a7: Integer): string;
begin
  case ADia1a7 of
    1: Result := 'Dom';
    2: Result := 'Seg';
    3: Result := 'Ter';
    4: Result := 'Qua';
    5: Result := 'Qui';
    6: Result := 'Sex';
    7: Result := 'S'#225'b';
  else
    Result := '---';
  end;
end;

function MinutosParaHHNN(AMin: Integer): string;
var
  M, H, Mn: Integer;
begin
  M := AMin mod 1440;
  if M < 0 then Inc(M, 1440);
  H := M div 60;
  Mn := M mod 60;
  Result := Format('%.2d:%.2d', [H, Mn]);
end;

function ParseHoraHHNNParaMinutos(const AHoraStr: string; out AMinutos: Integer): Boolean;
var
  S, HStr, MStr: string;
  P, H, M, I: Integer;
  Digs: string;
begin
  Result := False;
  AMinutos := 0;
  S := Trim(AHoraStr);
  if S = '' then Exit;

  P := Pos(':', S);
  if P = 0 then P := Pos('h', LowerCase(S));
  if P = 0 then P := Pos('.', S);
  if P = 0 then P := Pos(';', S);
  if P = 0 then P := Pos('-', S);

  if P > 0 then
  begin
    HStr := Trim(Copy(S, 1, P - 1));
    MStr := Trim(Copy(S, P + 1, 2));
    if MStr = '' then MStr := '0';
  end
  else
  begin
    Digs := '';
    for I := 1 to Length(S) do
      if S[I] in ['0'..'9'] then
        Digs := Digs + S[I];
    if Length(Digs) <= 2 then
    begin
      HStr := Digs;
      MStr := '0';
    end
    else if Length(Digs) = 3 then
    begin
      HStr := Copy(Digs, 1, 1);
      MStr := Copy(Digs, 2, 2);
    end
    else
    begin
      HStr := Copy(Digs, 1, 2);
      MStr := Copy(Digs, 3, 2);
    end;
  end;

  H := StrToIntDef(HStr, -1);
  M := StrToIntDef(MStr, -1);
  if (H >= 0) and (H <= 23) and (M >= 0) and (M <= 59) then
  begin
    AMinutos := H * 60 + M;
    Result := True;
  end;
end;

function NormalizarHoraHHNN(const AStr, ADefault: string): string;
var
  M: Integer;
begin
  if ParseHoraHHNNParaMinutos(AStr, M) then
    Result := MinutosParaHHNN(M)
  else
    Result := ADefault;
end;

procedure ConstruirDefaultsCultosSemana(out ALista: TArrayCultoSemana);
var
  D, T, Idx: Integer;
begin
  SetLength(ALista, 14);
  for D := 1 to 7 do
  begin
    for T := 1 to 2 do
    begin
      Idx := (D - 1) * 2 + (T - 1);
      ALista[Idx].IdCulto := Idx + 1;
      ALista[Idx].DiaSemana := D;
      ALista[Idx].Turno := T;
      ALista[Idx].ToleranciaMin := 15;
      if T = 1 then
      begin
        case D of
          1:
            begin
              ALista[Idx].NomeCulto := 'Culto da Noite';
              ALista[Idx].Ativo := True;
              ALista[Idx].HoraInicio := '19:00';
              ALista[Idx].HoraFim := '21:30';
            end;
          4:
            begin
              ALista[Idx].NomeCulto := 'Culto de Ora'#231#227'o e Estudo';
              ALista[Idx].Ativo := True;
              ALista[Idx].HoraInicio := '19:30';
              ALista[Idx].HoraFim := '21:15';
            end;
          7:
            begin
              ALista[Idx].NomeCulto := 'Culto de Jovens';
              ALista[Idx].Ativo := False;
              ALista[Idx].HoraInicio := '19:00';
              ALista[Idx].HoraFim := '21:30';
            end;
        else
          begin
            ALista[Idx].NomeCulto := 'Culto ' + NomeDiaSemanaPT(D);
            ALista[Idx].Ativo := False;
            ALista[Idx].HoraInicio := '19:30';
            ALista[Idx].HoraFim := '21:00';
          end;
        end;
      end
      else
      begin
        if D = 1 then
          ALista[Idx].NomeCulto := 'Escola B'#237'blica / Manh'#227
        else
          ALista[Idx].NomeCulto := '2'#186' Turno ' + NomeCurtoDiaSemanaPT(D);
        ALista[Idx].Ativo := False;
        ALista[Idx].HoraInicio := '09:00';
        ALista[Idx].HoraFim := '11:30';
      end;
    end;
  end;
end;

procedure SeedCultosSemanaPadraoBanco;
var
  Defs: TArrayCultoSemana;
  I: Integer;
  qr: TIB_Query;
  dsql: TIB_DSQL;
  Trans: TIB_Transaction;
  Cnt: Integer;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('CULTOS_SEMANA') then Exit;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;

    Cnt := 0;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text := 'SELECT COUNT(*) AS QTD FROM CULTOS_SEMANA';
      qr.Open;
      if not qr.IsEmpty then
        Cnt := qr.FieldByName('QTD').AsInteger;
      qr.Close;
    finally
      qr.Free;
    end;

    if Cnt > 0 then
    begin
      SafeCommit(Trans);
      Exit;
    end;

    ConstruirDefaultsCultosSemana(Defs);
    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;
      dsql.SQL.Text :=
        'INSERT INTO CULTOS_SEMANA ' +
        '(ID_CULTO, DIA_SEMANA, TURNO, NOME_CULTO, ATIVO, HORA_INICIO, HORA_FIM, TOLERANCIA_MIN) ' +
        'VALUES (:ID, :DIA, :TURNO, :NOME, :ATIVO, :INI, :FIM, :TOL)';
      dsql.Prepare;
      for I := 0 to High(Defs) do
      begin
        dsql.ParamByName('ID').AsInteger := Defs[I].IdCulto;
        dsql.ParamByName('DIA').AsInteger := Defs[I].DiaSemana;
        dsql.ParamByName('TURNO').AsInteger := Defs[I].Turno;
        dsql.ParamByName('NOME').AsString := Copy(Defs[I].NomeCulto, 1, 80);
        if Defs[I].Ativo then
          dsql.ParamByName('ATIVO').AsString := 'S'
        else
          dsql.ParamByName('ATIVO').AsString := 'N';
        dsql.ParamByName('INI').AsString := Defs[I].HoraInicio;
        dsql.ParamByName('FIM').AsString := Defs[I].HoraFim;
        dsql.ParamByName('TOL').AsInteger := Defs[I].ToleranciaMin;
        dsql.Execute;
      end;
      SafeCommit(Trans);
    except
      on E: Exception do
      begin
        SafeRollback(Trans);
        GravarLogRelease('Erro em SeedCultosSemanaPadraoBanco: ' + E.Message);
      end;
    end;
    dsql.Free;
  finally
    Trans.Free;
  end;
end;

function GarantirEstruturaHistoricoCulto: Boolean;
var
  Erro, Trig: string;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if GEstruturaGarantida then
  begin
    Result := True;
    Exit;
  end;

  if not TabelaExiste('CULTOS_SEMANA') then
  begin
    if not CriarTabelaSeNaoExistir('CULTOS_SEMANA',
      'ID_CULTO INTEGER NOT NULL PRIMARY KEY, ' +
      'DIA_SEMANA INTEGER NOT NULL, ' +
      'TURNO INTEGER DEFAULT 1 NOT NULL, ' +
      'NOME_CULTO VARCHAR(80), ' +
      'ATIVO CHAR(1) DEFAULT ''N'' NOT NULL, ' +
      'HORA_INICIO VARCHAR(5), ' +
      'HORA_FIM VARCHAR(5), ' +
      'TOLERANCIA_MIN INTEGER DEFAULT 15, ' +
      'DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', Erro) then
      Exit;
  end;

  if not TabelaExiste('HISTORICO_CULTO') then
  begin
    if not CriarTabelaSeNaoExistir('HISTORICO_CULTO',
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
      'NOME_CULTO_REF VARCHAR(100)', Erro) then
      Exit;

    CriarGeneratorSeNaoExistir('GEN_HISTORICO_CULTO_ID', Erro);
    Trig :=
      'CREATE TRIGGER BI_HISTORICO_CULTO FOR HISTORICO_CULTO ' +
      'ACTIVE BEFORE INSERT POSITION 0 ' +
      'AS BEGIN ' +
      '  IF (NEW.ID_HISTORICO IS NULL) THEN ' +
      '    NEW.ID_HISTORICO = GEN_ID(GEN_HISTORICO_CULTO_ID, 1); ' +
      'END';
    CriarTriggerSeNaoExistir('BI_HISTORICO_CULTO', Trig, Erro);
    CriarIndiceSeNaoExistir('IDX_HIST_CULTO_DT', 'HISTORICO_CULTO', 'DATA_HORA', Erro);
    CriarIndiceSeNaoExistir('IDX_HIST_CULTO_MOD', 'HISTORICO_CULTO', 'MODULO', Erro);
  end;

  SeedCultosSemanaPadraoBanco;
  GEstruturaGarantida := True;
  Result := True;
end;

procedure InvalidarCacheCultosSemana;
begin
  GCacheCarregado := False;
  SetLength(GCultosCache, 0);
end;

function CarregarCultosSemana(out ALista: TArrayCultoSemana): Boolean;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
  Defs: TArrayCultoSemana;
  I, J, Dia, Turno: Integer;
begin
  ConstruirDefaultsCultosSemana(Defs);
  ALista := Defs;

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    Result := True;
    Exit;
  end;

  if not GarantirEstruturaHistoricoCulto then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text :=
        'SELECT ID_CULTO, DIA_SEMANA, TURNO, NOME_CULTO, ATIVO, HORA_INICIO, HORA_FIM, TOLERANCIA_MIN ' +
        'FROM CULTOS_SEMANA ORDER BY DIA_SEMANA, TURNO';
      qr.Open;
      while not qr.Eof do
      begin
        Dia := qr.FieldByName('DIA_SEMANA').AsInteger;
        Turno := qr.FieldByName('TURNO').AsInteger;
        for I := 0 to High(Defs) do
        begin
          if (Defs[I].DiaSemana = Dia) and (Defs[I].Turno = Turno) then
          begin
            Defs[I].IdCulto := qr.FieldByName('ID_CULTO').AsInteger;
            Defs[I].NomeCulto := Trim(qr.FieldByName('NOME_CULTO').AsString);
            Defs[I].Ativo := (UpperCase(Trim(qr.FieldByName('ATIVO').AsString)) = 'S');
            Defs[I].HoraInicio := NormalizarHoraHHNN(qr.FieldByName('HORA_INICIO').AsString, Defs[I].HoraInicio);
            Defs[I].HoraFim := NormalizarHoraHHNN(qr.FieldByName('HORA_FIM').AsString, Defs[I].HoraFim);
            Defs[I].ToleranciaMin := EnsureRange(qr.FieldByName('TOLERANCIA_MIN').AsInteger, 0, 120);
            Break;
          end;
        end;
        qr.Next;
      end;
      qr.Close;
      SafeCommit(Trans);
      Result := True;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;

  ALista := Defs;
  SetLength(GCultosCache, Length(Defs));
  for J := 0 to High(Defs) do
    GCultosCache[J] := Defs[J];
  GCacheCarregado := True;
end;

function SalvarCultosSemana(const ALista: array of TCultoSemanaItem; out AErro: string): Boolean;
var
  I, Dia, Turno, IdSlot: Integer;
  Trans: TIB_Transaction;
  qrChk: TIB_Query;
  dsqlUpd, dsqlIns, dsqlAlvo: TIB_DSQL;
  Existe: Boolean;
  IniNorm, FimNorm, NomeLimp: string;
begin
  Result := False;
  AErro := '';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AErro := 'Banco de dados desconectado.';
    Exit;
  end;
  if not GarantirEstruturaHistoricoCulto then
  begin
    AErro := 'Nao foi possivel preparar a tabela CULTOS_SEMANA.';
    Exit;
  end;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;

    qrChk := TIB_Query.Create(nil);
    dsqlUpd := TIB_DSQL.Create(nil);
    dsqlIns := TIB_DSQL.Create(nil);
    try
      qrChk.IB_Connection := dmDados.cnMestre;
      qrChk.IB_Transaction := Trans;

      dsqlUpd.IB_Connection := dmDados.cnMestre;
      dsqlUpd.IB_Transaction := Trans;
      dsqlUpd.SQL.Text :=
        'UPDATE CULTOS_SEMANA SET DIA_SEMANA = :DIA, TURNO = :TURNO, NOME_CULTO = :NOME, ' +
        'ATIVO = :ATIVO, HORA_INICIO = :INI, HORA_FIM = :FIM, TOLERANCIA_MIN = :TOL, ' +
        'DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_CULTO = :ID';
      dsqlUpd.Prepare;

      dsqlIns.IB_Connection := dmDados.cnMestre;
      dsqlIns.IB_Transaction := Trans;
      dsqlIns.SQL.Text :=
        'INSERT INTO CULTOS_SEMANA (ID_CULTO, DIA_SEMANA, TURNO, NOME_CULTO, ATIVO, HORA_INICIO, HORA_FIM, TOLERANCIA_MIN, DATA_ATUALIZACAO) ' +
        'VALUES (:ID, :DIA, :TURNO, :NOME, :ATIVO, :INI, :FIM, :TOL, CURRENT_TIMESTAMP)';
      dsqlIns.Prepare;

      for I := 0 to High(ALista) do
      begin
        Dia := EnsureRange(ALista[I].DiaSemana, 1, 7);
        Turno := EnsureRange(ALista[I].Turno, 1, 2);
        IdSlot := ALista[I].IdCulto;
        if IdSlot <= 0 then
          IdSlot := (Dia - 1) * 2 + Turno;

        IniNorm := NormalizarHoraHHNN(ALista[I].HoraInicio, '19:00');
        FimNorm := NormalizarHoraHHNN(ALista[I].HoraFim, '21:30');
        NomeLimp := Trim(ALista[I].NomeCulto);
        if NomeLimp = '' then
          NomeLimp := 'Culto ' + NomeDiaSemanaPT(Dia);

        qrChk.Close;
        qrChk.SQL.Text := Format('SELECT ID_CULTO FROM CULTOS_SEMANA WHERE ID_CULTO = %d', [IdSlot]);
        qrChk.Open;
        Existe := not qrChk.IsEmpty;
        qrChk.Close;

        if Existe then
          dsqlAlvo := dsqlUpd
        else
          dsqlAlvo := dsqlIns;

        dsqlAlvo.ParamByName('ID').AsInteger := IdSlot;
        dsqlAlvo.ParamByName('DIA').AsInteger := Dia;
        dsqlAlvo.ParamByName('TURNO').AsInteger := Turno;
        dsqlAlvo.ParamByName('NOME').AsString := Copy(NomeLimp, 1, 80);
        if ALista[I].Ativo then
          dsqlAlvo.ParamByName('ATIVO').AsString := 'S'
        else
          dsqlAlvo.ParamByName('ATIVO').AsString := 'N';
        dsqlAlvo.ParamByName('INI').AsString := IniNorm;
        dsqlAlvo.ParamByName('FIM').AsString := FimNorm;
        dsqlAlvo.ParamByName('TOL').AsInteger := EnsureRange(ALista[I].ToleranciaMin, 0, 120);
        dsqlAlvo.Execute;
      end;

      SafeCommit(Trans);
      InvalidarCacheCultosSemana;
      Result := True;
    except
      on E: Exception do
      begin
        AErro := E.Message;
        SafeRollback(Trans);
        GravarLogRelease('Erro em SalvarCultosSemana: ' + E.Message);
      end;
    end;
    qrChk.Free;
    dsqlUpd.Free;
    dsqlIns.Free;
  finally
    Trans.Free;
  end;
end;

function CultoCasaComDataHora(const ACulto: TCultoSemanaItem; ADataHora: TDateTime;
  out AExactCore: Boolean): Boolean;
var
  H, M, S, MS: Word;
  MinDia, IniMin, FimMin, Tol: Integer;
  DiaHoje, DiaOntem, DiaAmanha: Integer;
begin
  Result := False;
  AExactCore := False;
  if not ACulto.Ativo then Exit;
  if not ParseHoraHHNNParaMinutos(ACulto.HoraInicio, IniMin) then Exit;
  if not ParseHoraHHNNParaMinutos(ACulto.HoraFim, FimMin) then Exit;
  Tol := EnsureRange(ACulto.ToleranciaMin, 0, 120);

  DecodeTime(ADataHora, H, M, S, MS);
  MinDia := H * 60 + M;

  DiaHoje := DayOfWeek(ADataHora);
  DiaOntem := DayOfWeek(ADataHora - 1.0);
  DiaAmanha := DayOfWeek(ADataHora + 1.0);

  if IniMin <= FimMin then
  begin
    { Culto dentro do mesmo dia (ex: 19:00..21:30) }
    if (DiaHoje = ACulto.DiaSemana) and (MinDia >= IniMin) and (MinDia <= FimMin) then
    begin
      AExactCore := True;
      Result := True;
      Exit;
    end;
    if (DiaHoje = ACulto.DiaSemana) and (MinDia >= IniMin - Tol) and (MinDia <= FimMin + Tol) then
    begin
      Result := True;
      Exit;
    end;
    { Cruzou meia-noite pela tolerancia final (ex: fim 23:55 + 15min) }
    if (FimMin + Tol >= 1440) and (DiaOntem = ACulto.DiaSemana) and (MinDia <= (FimMin + Tol - 1440)) then
    begin
      Result := True;
      Exit;
    end;
    { Cruzou meia-noite pela tolerancia inicial (ex: inicio 00:05 - 15min) }
    if (IniMin - Tol < 0) and (DiaAmanha = ACulto.DiaSemana) and (MinDia >= (1440 + IniMin - Tol)) then
    begin
      Result := True;
      Exit;
    end;
  end
  else
  begin
    { Culto atravessando a meia-noite (ex: vigilia 22:00..02:00) }
    if (DiaHoje = ACulto.DiaSemana) and (MinDia >= IniMin) then
    begin
      AExactCore := True;
      Result := True;
      Exit;
    end;
    if (DiaOntem = ACulto.DiaSemana) and (MinDia <= FimMin) then
    begin
      AExactCore := True;
      Result := True;
      Exit;
    end;
    if (DiaHoje = ACulto.DiaSemana) and (MinDia >= IniMin - Tol) then
    begin
      Result := True;
      Exit;
    end;
    if (DiaOntem = ACulto.DiaSemana) and (MinDia <= FimMin + Tol) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function ClassificarMomentoCulto(ADataHora: TDateTime;
  out AEmCulto: Boolean; out AIdCulto: Integer;
  out ANomeCulto, AInfoCompleta: string): Boolean;
var
  Lista: TArrayCultoSemana;
  I, BestIdx: Integer;
  CoreHit, AnyCore: Boolean;
begin
  Result := True;
  AEmCulto := False;
  AIdCulto := 0;
  ANomeCulto := 'Fora do Hor'#225'rio de Culto';
  AInfoCompleta := ANomeCulto;

  if not GCacheCarregado then
    CarregarCultosSemana(Lista)
  else
    Lista := GCultosCache;

  BestIdx := -1;
  AnyCore := False;
  for I := 0 to High(Lista) do
  begin
    if CultoCasaComDataHora(Lista[I], ADataHora, CoreHit) then
    begin
      if CoreHit or (BestIdx < 0) then
      begin
        if (not AnyCore) or CoreHit then
        begin
          BestIdx := I;
          if CoreHit then AnyCore := True;
        end;
      end;
    end;
  end;

  if BestIdx >= 0 then
  begin
    AEmCulto := True;
    AIdCulto := Lista[BestIdx].IdCulto;
    ANomeCulto := Trim(Lista[BestIdx].NomeCulto);
    if ANomeCulto = '' then
      ANomeCulto := 'Culto ' + NomeDiaSemanaPT(Lista[BestIdx].DiaSemana);
    AInfoCompleta := Format('%s - %s (%s-%s)', [
      NomeCurtoDiaSemanaPT(Lista[BestIdx].DiaSemana),
      ANomeCulto,
      Lista[BestIdx].HoraInicio,
      Lista[BestIdx].HoraFim
    ]);
  end;
end;

procedure ObterStatusCultoAgora(out AEmCulto: Boolean;
  out AMensagemStatus, AProximoCultoStr: string);
var
  Lista: TArrayCultoSemana;
  IdC: Integer;
  NomeC, InfoC: string;
  Agora: TDateTime;
  H, M, S, MS: Word;
  MinAgora, DiaAgora, BestDeltaMin, DeltaMin, IniMin, D, I, DiasFrente: Integer;
  BestIdx: Integer;
begin
  Agora := Now;
  ClassificarMomentoCulto(Agora, AEmCulto, IdC, NomeC, InfoC);
  if AEmCulto then
    AMensagemStatus := 'EM HOR'#193'RIO DE CULTO: ' + InfoC
  else
    AMensagemStatus := 'FORA DO HOR'#193'RIO DE CULTO';

  if not GCacheCarregado then
    CarregarCultosSemana(Lista)
  else
    Lista := GCultosCache;

  DecodeTime(Agora, H, M, S, MS);
  MinAgora := H * 60 + M;
  DiaAgora := DayOfWeek(Agora);

  BestDeltaMin := MaxInt;
  BestIdx := -1;
  for DiasFrente := 0 to 7 do
  begin
    D := ((DiaAgora - 1 + DiasFrente) mod 7) + 1;
    for I := 0 to High(Lista) do
    begin
      if Lista[I].Ativo and (Lista[I].DiaSemana = D) and
         ParseHoraHHNNParaMinutos(Lista[I].HoraInicio, IniMin) then
      begin
        DeltaMin := DiasFrente * 1440 + IniMin - MinAgora;
        if (DeltaMin > 0) and (DeltaMin < BestDeltaMin) then
        begin
          BestDeltaMin := DeltaMin;
          BestIdx := I;
        end;
      end;
    end;
    if BestIdx >= 0 then Break;
  end;

  if BestIdx >= 0 then
    AProximoCultoStr := Format('Pr'#243'ximo: %s %s (%s)', [
      NomeCurtoDiaSemanaPT(Lista[BestIdx].DiaSemana),
      Lista[BestIdx].HoraInicio,
      Lista[BestIdx].NomeCulto
    ])
  else
    AProximoCultoStr := 'Nenhum culto semanal ativado';
end;

procedure RegistrarHistoricoCulto(const AModulo, ATipoAcao, ATituloResumo,
  ADetalhes, AConteudoCompleto: string; ARefId: Integer;
  const ARefChave: string);
var
  Trans: TIB_Transaction;
  qrUlt: TIB_Query;
  dsql: TIB_DSQL;
  Agora: TDateTime;
  EmCulto: Boolean;
  IdCulto, UltId: Integer;
  NomeCulto, InfoCulto, UltTipo, UltTit, UltDet, UltDentro: string;
  UltData: TDateTime;
  UltRefId: Integer;
  ModNorm, TipoNorm, TitNorm, DetNorm, UserStr, OpNomeStr: string;
  AtualizarUltimo: Boolean;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not GarantirEstruturaHistoricoCulto then Exit;

  ModNorm := Copy(UpperCase(Trim(AModulo)), 1, 20);
  TipoNorm := Copy(UpperCase(Trim(ATipoAcao)), 1, 40);
  TitNorm := Copy(Trim(ATituloResumo), 1, 200);
  DetNorm := Copy(Trim(ADetalhes), 1, 250);
  if (ModNorm = '') or (TitNorm = '') then Exit;

  UserStr := Trim(udmDados.G_UsuarioLogado);
  if UserStr = '' then UserStr := 'SISTEMA';
  OpNomeStr := Trim(udmDados.G_NomeOperador);
  if OpNomeStr = '' then OpNomeStr := UserStr;

  Agora := Now;
  ClassificarMomentoCulto(Agora, EmCulto, IdCulto, NomeCulto, InfoCulto);

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;
    qrUlt := TIB_Query.Create(nil);
    dsql := TIB_DSQL.Create(nil);
    try
      qrUlt.IB_Connection := dmDados.cnMestre;
      qrUlt.IB_Transaction := Trans;
      qrUlt.SQL.Text :=
        'SELECT FIRST 1 ID_HISTORICO, DATA_HORA, TIPO_ACAO, TITULO_RESUMO, DETALHES, REF_ID, DENTRO_CULTO ' +
        'FROM HISTORICO_CULTO ORDER BY ID_HISTORICO DESC';
      qrUlt.Open;

      UltId := 0;
      UltData := 0;
      UltTipo := '';
      UltTit := '';
      UltDet := '';
      UltRefId := 0;
      UltDentro := 'N';
      if not qrUlt.IsEmpty then
      begin
        UltId := qrUlt.FieldByName('ID_HISTORICO').AsInteger;
        UltData := qrUlt.FieldByName('DATA_HORA').AsDateTime;
        UltTipo := UpperCase(Trim(qrUlt.FieldByName('TIPO_ACAO').AsString));
        UltTit := Trim(qrUlt.FieldByName('TITULO_RESUMO').AsString);
        UltDet := Trim(qrUlt.FieldByName('DETALHES').AsString);
        UltRefId := qrUlt.FieldByName('REF_ID').AsInteger;
        UltDentro := UpperCase(Trim(qrUlt.FieldByName('DENTRO_CULTO').AsString));
      end;
      qrUlt.Close;

      { Evita duplicar:
        1) Se for a MESMA referencia de Biblia/Mensagem dentro de 4s (ex: alterar blackout/fonte) -> ignora
        2) Se for o MESMO hino avancando slides nos ultimos 15min -> atualiza em vez de spammar 30 linhas
        3) Se for o MESMO destaque salvo novamente com Ctrl+S em 2min -> atualiza detalhes/conteudo }
      AtualizarUltimo := False;
      if (UltId > 0) and (UltTipo = TipoNorm) then
      begin
        if ((TipoNorm = 'PROJETOU_BIBLIA') or (TipoNorm = 'PROJETOU_MENSAGEM') or
            (TipoNorm = 'PROJETOU_DESTAQUE') or (TipoNorm = 'PROJETOU_IMAGEM')) and
           SameText(UltTit, TitNorm) and (Abs(Agora - UltData) < (4.0 / 86400.0)) then
        begin
          SafeCommit(Trans);
          Exit;
        end;

        if (TipoNorm = 'PROJETOU_HINO') and
           (((ARefId > 0) and (UltRefId = ARefId)) or SameText(UltTit, TitNorm)) and
           (Abs(Agora - UltData) < (15.0 / 1440.0)) and
           ((UltDentro = 'S') = EmCulto) then
          AtualizarUltimo := True
        else if (TipoNorm = 'EDITOU_DESTAQUE') and (ARefId > 0) and (UltRefId = ARefId) and
                (Abs(Agora - UltData) < (2.0 / 1440.0)) and
                ((UltDentro = 'S') = EmCulto) then
          AtualizarUltimo := True;
      end;

      dsql.IB_Connection := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;

      if AtualizarUltimo then
      begin
        dsql.SQL.Text :=
          'UPDATE HISTORICO_CULTO SET DATA_HORA = :DT, DETALHES = :DET, CONTEUDO_COMPLETO = :CONT ' +
          'WHERE ID_HISTORICO = :ID';
        dsql.Prepare;
        dsql.ParamByName('DT').AsDateTime := Agora;
        dsql.ParamByName('DET').AsString := DetNorm;
        dsql.ParamByName('CONT').AsString := AConteudoCompleto;
        dsql.ParamByName('ID').AsInteger := UltId;
        dsql.Execute;
      end
      else
      begin
        dsql.SQL.Text :=
          'INSERT INTO HISTORICO_CULTO ' +
          '(DATA_HORA, USUARIO, OPERADOR_NOME, MODULO, TIPO_ACAO, TITULO_RESUMO, ' +
          'DETALHES, CONTEUDO_COMPLETO, REF_ID, REF_CHAVE, DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF) ' +
          'VALUES (:DT, :USR, :OP, :MOD, :ACAO, :TIT, :DET, :CONT, :RID, :RCH, :DC, :IDC, :NCREF)';
        dsql.Prepare;
        dsql.ParamByName('DT').AsDateTime := Agora;
        dsql.ParamByName('USR').AsString := Copy(UserStr, 1, 50);
        dsql.ParamByName('OP').AsString := Copy(OpNomeStr, 1, 100);
        dsql.ParamByName('MOD').AsString := ModNorm;
        dsql.ParamByName('ACAO').AsString := TipoNorm;
        dsql.ParamByName('TIT').AsString := TitNorm;
        dsql.ParamByName('DET').AsString := DetNorm;
        dsql.ParamByName('CONT').AsString := AConteudoCompleto;
        dsql.ParamByName('RID').AsInteger := ARefId;
        dsql.ParamByName('RCH').AsString := Copy(Trim(ARefChave), 1, 250);
        if EmCulto then
          dsql.ParamByName('DC').AsString := 'S'
        else
          dsql.ParamByName('DC').AsString := 'N';
        dsql.ParamByName('IDC').AsInteger := IdCulto;
        dsql.ParamByName('NCREF').AsString := Copy(InfoCulto, 1, 100);
        dsql.Execute;
      end;

      SafeCommit(Trans);
    except
      on E: Exception do
      begin
        SafeRollback(Trans);
        GravarLogRelease('Erro ao gravar HISTORICO_CULTO: ' + E.Message);
      end;
    end;
    qrUlt.Free;
    dsql.Free;
  finally
    Trans.Free;
  end;
end;

function ListarHistoricoCulto(ADataIni, ADataFim: TDateTime;
  const AFiltroPeriodoCulto, AFiltroModulo, ABusca: string;
  out ALista: THistoricoCultoArray): Boolean;
var
  Trans: TIB_Transaction;
  qr: TIB_Query;
  SQL: string;
  WhereList: TStringList;
  N: Integer;
  Rec: THistoricoCultoRegistro;
  QNorm, ModUp, PerUp, Hay: string;
begin
  Result := False;
  SetLength(ALista, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not GarantirEstruturaHistoricoCulto then Exit;

  PerUp := UpperCase(Trim(AFiltroPeriodoCulto));
  ModUp := UpperCase(Trim(AFiltroModulo));
  QNorm := UpperCase(Trim(ABusca));

  WhereList := TStringList.Create;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;

      if ADataIni > 0 then
        WhereList.Add('DATA_HORA >= :DT_INI');
      if ADataFim > 0 then
        WhereList.Add('DATA_HORA <= :DT_FIM');
      if PerUp = 'CULTO' then
        WhereList.Add('DENTRO_CULTO = ''S''')
      else if PerUp = 'FORA' then
        WhereList.Add('DENTRO_CULTO = ''N''');
      if (ModUp <> '') and (ModUp <> 'ALL') and (ModUp <> 'TODOS') then
      begin
        if ModUp = 'MIDIAS' then
          WhereList.Add('(MODULO = ''MATERIA'' OR MODULO = ''IMAGEM'')')
        else
          WhereList.Add('MODULO = :MOD');
      end;

      SQL := 'SELECT FIRST 1000 ID_HISTORICO, DATA_HORA, USUARIO, OPERADOR_NOME, ' +
             'MODULO, TIPO_ACAO, TITULO_RESUMO, DETALHES, CONTEUDO_COMPLETO, ' +
             'REF_ID, REF_CHAVE, DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF ' +
             'FROM HISTORICO_CULTO';
      if WhereList.Count > 0 then
        SQL := SQL + ' WHERE ' + StringReplace(Trim(WhereList.Text), #13#10, ' AND ', [rfReplaceAll]);
      SQL := SQL + ' ORDER BY DATA_HORA DESC, ID_HISTORICO DESC';

      qr.SQL.Text := SQL;
      if ADataIni > 0 then
        qr.ParamByName('DT_INI').AsDateTime := Trunc(ADataIni);
      if ADataFim > 0 then
        qr.ParamByName('DT_FIM').AsDateTime := Trunc(ADataFim) + EncodeTime(23, 59, 59, 999);
      if (ModUp <> '') and (ModUp <> 'ALL') and (ModUp <> 'TODOS') and (ModUp <> 'MIDIAS') then
        qr.ParamByName('MOD').AsString := ModUp;

      qr.Open;
      while not qr.Eof do
      begin
        Rec.IdHistorico := qr.FieldByName('ID_HISTORICO').AsInteger;
        Rec.DataHora := qr.FieldByName('DATA_HORA').AsDateTime;
        Rec.Usuario := Trim(qr.FieldByName('USUARIO').AsString);
        Rec.OperadorNome := Trim(qr.FieldByName('OPERADOR_NOME').AsString);
        Rec.Modulo := UpperCase(Trim(qr.FieldByName('MODULO').AsString));
        Rec.TipoAcao := UpperCase(Trim(qr.FieldByName('TIPO_ACAO').AsString));
        Rec.TituloResumo := Trim(qr.FieldByName('TITULO_RESUMO').AsString);
        Rec.Detalhes := Trim(qr.FieldByName('DETALHES').AsString);
        Rec.ConteudoCompleto := Trim(qr.FieldByName('CONTEUDO_COMPLETO').AsString);
        Rec.RefId := qr.FieldByName('REF_ID').AsInteger;
        Rec.RefChave := Trim(qr.FieldByName('REF_CHAVE').AsString);
        Rec.DentroCulto := (UpperCase(Trim(qr.FieldByName('DENTRO_CULTO').AsString)) = 'S');
        Rec.IdCultoSemana := qr.FieldByName('ID_CULTO_SEMANA').AsInteger;
        Rec.NomeCultoRef := Trim(qr.FieldByName('NOME_CULTO_REF').AsString);
        if Rec.NomeCultoRef = '' then
        begin
          if Rec.DentroCulto then
            Rec.NomeCultoRef := 'Hor'#225'rio de Culto'
          else
            Rec.NomeCultoRef := 'Fora do Hor'#225'rio de Culto';
        end;

        if QNorm <> '' then
        begin
          Hay := UpperCase(Rec.TituloResumo + ' ' + Rec.Detalhes + ' ' + Rec.ConteudoCompleto + ' ' +
            Rec.NomeCultoRef + ' ' + Rec.Usuario + ' ' + Rec.OperadorNome);
          if Pos(QNorm, Hay) = 0 then
          begin
            qr.Next;
            Continue;
          end;
        end;

        N := Length(ALista);
        SetLength(ALista, N + 1);
        ALista[N] := Rec;
        qr.Next;
      end;
      qr.Close;
      SafeCommit(Trans);
      Result := True;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
    WhereList.Free;
  end;
end;

function ChaveSessaoParaRegistro(const AReg: THistoricoCultoRegistro): string;
var
  DataStr: string;
begin
  DataStr := FormatDateTime('yyyy-mm-dd', AReg.DataHora);
  if AReg.DentroCulto then
    Result := Format('CULTO|%s|%d', [DataStr, AReg.IdCultoSemana])
  else
    Result := Format('FORA|%s', [DataStr]);
end;

procedure AgruparSessoesHistorico(const ALista: THistoricoCultoArray;
  out ASessoes: THistoricoSessaoArray);
var
  I, J, FoundIdx, N: Integer;
  Key, DataLbl: string;
begin
  SetLength(ASessoes, 0);
  for I := 0 to High(ALista) do
  begin
    Key := ChaveSessaoParaRegistro(ALista[I]);
    FoundIdx := -1;
    for J := 0 to High(ASessoes) do
    begin
      if ASessoes[J].ChaveSessao = Key then
      begin
        FoundIdx := J;
        Break;
      end;
    end;

    if FoundIdx < 0 then
    begin
      N := Length(ASessoes);
      SetLength(ASessoes, N + 1);
      FoundIdx := N;
      Finalize(ASessoes[FoundIdx]);
      FillChar(ASessoes[FoundIdx], SizeOf(THistoricoSessaoResumo), 0);
      ASessoes[FoundIdx].ChaveSessao := Key;
      ASessoes[FoundIdx].DentroCulto := ALista[I].DentroCulto;
      ASessoes[FoundIdx].IdCultoSemana := ALista[I].IdCultoSemana;
      ASessoes[FoundIdx].DataRef := Trunc(ALista[I].DataHora);

      DataLbl := FormatDateTime('dd/mm/yyyy', ALista[I].DataHora);
      if ALista[I].DentroCulto then
        ASessoes[FoundIdx].Titulo := DataLbl + ' - ' + ALista[I].NomeCultoRef
      else
        ASessoes[FoundIdx].Titulo := DataLbl + ' (' + NomeCurtoDiaSemanaPT(DayOfWeek(ALista[I].DataHora)) + ') - Fora de Hor'#225'rio';
    end;

    Inc(ASessoes[FoundIdx].QtdAcoes);
    if ALista[I].Modulo = 'HINO' then
      Inc(ASessoes[FoundIdx].QtdHinos)
    else if ALista[I].Modulo = 'BIBLIA' then
      Inc(ASessoes[FoundIdx].QtdBiblia)
    else if ALista[I].Modulo = 'MENSAGEM' then
      Inc(ASessoes[FoundIdx].QtdMensagens)
    else if ALista[I].Modulo = 'DESTAQUE' then
      Inc(ASessoes[FoundIdx].QtdDestaques);

    ASessoes[FoundIdx].Subtitulo := Format('%d a'#231#245'es (%dH / %dB / %dM / %dD)', [
      ASessoes[FoundIdx].QtdAcoes,
      ASessoes[FoundIdx].QtdHinos,
      ASessoes[FoundIdx].QtdBiblia,
      ASessoes[FoundIdx].QtdMensagens,
      ASessoes[FoundIdx].QtdDestaques
    ]);
  end;
end;

function ReclassificarHistoricoPelaAgendaAtual(out AQtdAtualizados: Integer;
  out AErro: string): Boolean;
var
  ListaCultos: TArrayCultoSemana;
  Trans: TIB_Transaction;
  qr: TIB_Query;
  dsql: TIB_DSQL;
  IdHist, NovoIdCulto, OldIdCulto: Integer;
  Dt: TDateTime;
  EmCulto, OldEmCulto: Boolean;
  NomeC, InfoC, OldNome: string;
begin
  Result := False;
  AQtdAtualizados := 0;
  AErro := '';
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AErro := 'Banco de dados desconectado.';
    Exit;
  end;
  if not GarantirEstruturaHistoricoCulto then Exit;
  CarregarCultosSemana(ListaCultos);

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;
    qr := TIB_Query.Create(nil);
    dsql := TIB_DSQL.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      dsql.IB_Connection := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;

      qr.SQL.Text := 'SELECT ID_HISTORICO, DATA_HORA, DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF FROM HISTORICO_CULTO';
      qr.Open;
      dsql.SQL.Text :=
        'UPDATE HISTORICO_CULTO SET DENTRO_CULTO = :DC, ID_CULTO_SEMANA = :IDC, NOME_CULTO_REF = :NCREF ' +
        'WHERE ID_HISTORICO = :ID';
      dsql.Prepare;

      while not qr.Eof do
      begin
        IdHist := qr.FieldByName('ID_HISTORICO').AsInteger;
        Dt := qr.FieldByName('DATA_HORA').AsDateTime;
        OldEmCulto := (UpperCase(Trim(qr.FieldByName('DENTRO_CULTO').AsString)) = 'S');
        OldIdCulto := qr.FieldByName('ID_CULTO_SEMANA').AsInteger;
        OldNome := Trim(qr.FieldByName('NOME_CULTO_REF').AsString);

        ClassificarMomentoCulto(Dt, EmCulto, NovoIdCulto, NomeC, InfoC);
        InfoC := Copy(InfoC, 1, 100);

        if (EmCulto <> OldEmCulto) or (NovoIdCulto <> OldIdCulto) or (not SameText(InfoC, OldNome)) then
        begin
          if EmCulto then
            dsql.ParamByName('DC').AsString := 'S'
          else
            dsql.ParamByName('DC').AsString := 'N';
          dsql.ParamByName('IDC').AsInteger := NovoIdCulto;
          dsql.ParamByName('NCREF').AsString := InfoC;
          dsql.ParamByName('ID').AsInteger := IdHist;
          dsql.Execute;
          Inc(AQtdAtualizados);
        end;
        qr.Next;
      end;
      qr.Close;
      SafeCommit(Trans);
      Result := True;
    except
      on E: Exception do
      begin
        AErro := E.Message;
        SafeRollback(Trans);
      end;
    end;
    qr.Free;
    dsql.Free;
  finally
    Trans.Free;
  end;
end;

function ExcluirRegistroHistoricoCulto(AIdHistorico: Integer): Boolean;
var
  Trans: TIB_Transaction;
  dsql: TIB_DSQL;
begin
  Result := False;
  if (AIdHistorico <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;
    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;
      dsql.SQL.Text := Format('DELETE FROM HISTORICO_CULTO WHERE ID_HISTORICO = %d', [AIdHistorico]);
      dsql.Execute;
      SafeCommit(Trans);
      Result := True;
    except
      SafeRollback(Trans);
    end;
    dsql.Free;
  finally
    Trans.Free;
  end;
end;

function LimparHistoricoForaDeCulto(out AQtdRemovidos: Integer): Boolean;
var
  Trans: TIB_Transaction;
  qr: TIB_Query;
  dsql: TIB_DSQL;
begin
  Result := False;
  AQtdRemovidos := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not GarantirEstruturaHistoricoCulto then Exit;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    Trans.LockWait := True;
    Trans.StartTransaction;
    qr := TIB_Query.Create(nil);
    dsql := TIB_DSQL.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text := 'SELECT COUNT(*) AS QTD FROM HISTORICO_CULTO WHERE DENTRO_CULTO = ''N''';
      qr.Open;
      if not qr.IsEmpty then
        AQtdRemovidos := qr.FieldByName('QTD').AsInteger;
      qr.Close;

      dsql.IB_Connection := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;
      dsql.SQL.Text := 'DELETE FROM HISTORICO_CULTO WHERE DENTRO_CULTO = ''N''';
      dsql.Execute;
      SafeCommit(Trans);
      Result := True;
    except
      SafeRollback(Trans);
    end;
    qr.Free;
    dsql.Free;
  finally
    Trans.Free;
  end;
end;

function EscHtml(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, '<br>', [rfReplaceAll]);
end;

function ExportarHistoricoCultoArquivo(const ACaminhoArq: string;
  const ALista: THistoricoCultoArray; const ATituloRelatorio: string;
  AFormatoHTML: Boolean): Boolean;
var
  SL: TStringList;
  I, CntCulto, CntFora: Integer;
  PerStr: string;
begin
  Result := False;
  SL := TStringList.Create;
  try
    CntCulto := 0;
    CntFora := 0;
    for I := 0 to High(ALista) do
      if ALista[I].DentroCulto then Inc(CntCulto) else Inc(CntFora);

    if AFormatoHTML then
    begin
      SL.Add('<!DOCTYPE html><html lang="pt-BR"><head><meta charset="windows-1252">');
      SL.Add('<title>' + EscHtml(ATituloRelatorio) + '</title>');
      SL.Add('<style>');
      SL.Add('body{font-family:Segoe UI,Arial,sans-serif;background:#f8fafc;color:#0f172a;padding:28px;max-width:1100px;margin:0 auto;}');
      SL.Add('.hdr{background:#0f172a;color:#fff;padding:18px 22px;border-radius:12px;margin-bottom:18px;}');
      SL.Add('.meta{font-size:12.5px;color:#94a3b8;margin-top:4px;}');
      SL.Add('.card{background:#fff;border:1px solid #cbd5e1;border-radius:10px;padding:14px 16px;margin-bottom:10px;}');
      SL.Add('.b{display:inline-block;padding:2px 8px;border-radius:99px;font-size:11px;font-weight:700;margin-right:6px;}');
      SL.Add('.bc{background:#dcfce7;color:#166534;border:1px solid #86efac;}');
      SL.Add('.bf{background:#f1f5f9;color:#475569;border:1px solid #cbd5e1;}');
      SL.Add('.bm{background:#dbeafe;color:#1d4ed8;border:1px solid #93c5fd;}');
      SL.Add('.txt{margin-top:8px;padding:8px 10px;background:#f8fafc;border-left:3px solid #3b82f6;font-size:12.5px;color:#334155;}');
      SL.Add('</style></head><body>');
      SL.Add('<div class="hdr"><h2 style="margin:0;">' + EscHtml(ATituloRelatorio) + '</h2>');
      SL.Add(Format('<div class="meta">Gerado em %s | Total: %d registro(s) (%d durante cultos, %d fora do hor'#225'rio)</div></div>',
        [FormatDateTime('dd/mm/yyyy hh:nn:ss', Now), Length(ALista), CntCulto, CntFora]));
      for I := 0 to High(ALista) do
      begin
        SL.Add('<div class="card">');
        if ALista[I].DentroCulto then
          PerStr := '<span class="b bc">EM CULTO: ' + EscHtml(ALista[I].NomeCultoRef) + '</span>'
        else
          PerStr := '<span class="b bf">FORA DO HOR'#193'RIO</span>';
        SL.Add(Format('<div><b>%s</b> &nbsp; %s <span class="b bm">%s</span> <small style="color:#64748b;">Operador: %s</small></div>',
          [FormatDateTime('dd/mm/yyyy hh:nn:ss', ALista[I].DataHora), PerStr,
           EscHtml(ALista[I].Modulo), EscHtml(ALista[I].OperadorNome)]));
        SL.Add('<div style="font-size:14px;font-weight:700;margin-top:6px;">' + EscHtml(ALista[I].TituloResumo) + '</div>');
        if ALista[I].Detalhes <> '' then
          SL.Add('<div style="font-size:12px;color:#64748b;">' + EscHtml(ALista[I].Detalhes) + '</div>');
        if ALista[I].ConteudoCompleto <> '' then
          SL.Add('<div class="txt">' + EscHtml(ALista[I].ConteudoCompleto) + '</div>');
        SL.Add('</div>');
      end;
      SL.Add('</body></html>');
    end
    else
    begin
      SL.Add('==============================================================================');
      SL.Add(' ' + ATituloRelatorio);
      SL.Add(Format(' Gerado em: %s | Registros: %d (%d em culto, %d fora)',
        [FormatDateTime('dd/mm/yyyy hh:nn:ss', Now), Length(ALista), CntCulto, CntFora]));
      SL.Add('==============================================================================');
      SL.Add('');
      for I := 0 to High(ALista) do
      begin
        if ALista[I].DentroCulto then
          PerStr := '[EM CULTO: ' + ALista[I].NomeCultoRef + ']'
        else
          PerStr := '[FORA DO HORARIO]';
        SL.Add(Format('%s | %s | %s | %s (Op: %s)', [
          FormatDateTime('dd/mm/yyyy hh:nn:ss', ALista[I].DataHora),
          PerStr,
          ALista[I].Modulo,
          ALista[I].TituloResumo,
          ALista[I].OperadorNome
        ]));
        if ALista[I].Detalhes <> '' then
          SL.Add('   Detalhes: ' + ALista[I].Detalhes);
        if ALista[I].ConteudoCompleto <> '' then
          SL.Add('   Conteudo: ' + StringReplace(ALista[I].ConteudoCompleto, #13#10, ' / ', [rfReplaceAll]));
        SL.Add('------------------------------------------------------------------------------');
      end;
    end;

    SL.SaveToFile(ACaminhoArq);
    Result := True;
  finally
    SL.Free;
  end;
end;

end.
