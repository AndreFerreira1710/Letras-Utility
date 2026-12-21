unit uFormAgendaCulto;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Math,
  IB_Components, IB_Access,
  uWebIcons, uWebButton, uWebLabel, uWebPanel;

type
  TAgendaCultoItem = record
    IdAgenda: Integer;
    Ordem: Integer;
    TipoModulo: string; { HINO | BIBLIA | MENSAGEM | DESTAQUE | MATERIA }
    Titulo: string;
    Subtitulo: string;
    RefId: Integer;
    RefChave: string;
    Observacao: string;
    DuracaoSeg: Integer;
    ArquivoIntegro: Boolean;
    HoraPrevistaStr: string;
    Concluido: Boolean;
  end;

  TAgendaCultoArray = array of TAgendaCultoItem;

  TFormAgendaCulto = class(TForm)
    pnlTop: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    pnlAddBar: TWebPanel;
    btnAddHino: TWebButton;
    btnAddBiblia: TWebButton;
    btnAddMensagem: TWebButton;
    btnAddDestaque: TWebButton;
    btnAddMateria: TWebButton;
    lblResumoFila: TWebLabel;
    pnlCorpo: TWebPanel;
    lbAgenda: TListBox;
    pnlAcoes: TWebPanel;
    lblAcoesTit: TWebLabel;
    btnAbrirItem: TWebButton;
    btnProjetarItem: TWebButton;
    btnProximoItem: TWebButton;
    btnSubir: TWebButton;
    btnDescer: TWebButton;
    btnAlternarConcluido: TWebButton;
    btnEditarObs: TWebButton;
    btnRemoverItem: TWebButton;
    btnLimparConcluidos: TWebButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnAddHinoClick(Sender: TObject);
    procedure btnAddBibliaClick(Sender: TObject);
    procedure btnAddMensagemClick(Sender: TObject);
    procedure btnAddDestaqueClick(Sender: TObject);
    procedure btnAddMateriaClick(Sender: TObject);
    procedure lbAgendaClick(Sender: TObject);
    procedure lbAgendaDblClick(Sender: TObject);
    procedure lbAgendaDrawItem(Control: TWinControl; Index: Integer; Rect: TRect;
      State: TOwnerDrawState);
    procedure btnAbrirItemClick(Sender: TObject);
    procedure btnProjetarItemClick(Sender: TObject);
    procedure btnProximoItemClick(Sender: TObject);
    procedure btnSubirClick(Sender: TObject);
    procedure btnDescerClick(Sender: TObject);
    procedure btnAlternarConcluidoClick(Sender: TObject);
    procedure btnEditarObsClick(Sender: TObject);
    procedure btnRemoverItemClick(Sender: TObject);
    procedure btnLimparConcluidosClick(Sender: TObject);
  private
    FItens: TAgendaCultoArray;
    FbtnPreFlight: TWebButton;
    FbtnEditarDuracao: TWebButton;
    FbtnExportLupack: TWebButton;
    FbtnImportLupack: TWebButton;
    procedure AplicarEstilos;
    procedure AjustarLayout;
    procedure CarregarLista(ASelecionarId: Integer = 0);
    procedure AtualizarEstadoBotoes;
    function ObterItemSelecionado(out AItem: TAgendaCultoItem): Boolean;
    procedure ExecutarItem(const AItem: TAgendaCultoItem; AProjetarAgora: Boolean);
    procedure btnPreFlightClick(Sender: TObject);
    procedure btnEditarDuracaoClick(Sender: TObject);
    procedure btnExportLupackClick(Sender: TObject);
    procedure btnImportLupackClick(Sender: TObject);
  public
    procedure Recarregar;
    function EscolherRegistroTabela(const ATituloDlg, APlaceholder, ATipoModulo: string;
      out ARetId: Integer; out ARetTitulo, ARetSub, ARetChave: string): Boolean;
  end;

  TStringArray = array of string;

  TPickerRegItem = record
    Id: Integer;
    PillTag: string;
    Titulo: string;
    Subtitulo: string;
    Chave: string;
    Display: string;
    NormNumero: string;
    NormTitulo: string;
    NormCabecalho: string;
    NormCompleto: string;
  end;

  TPickerModalController = class
  private
    FCacheCarregado: Boolean;
    procedure AtualizarEstadoModal;
  public
    FRegistros: array of TPickerRegItem;
    Frm: TForm;
    EdtFiltro: TEdit;
    LbLista: TListBox;
    LblStatus: TLabel;
    BtnOk: TWebButton;
    TipoModulo: string;
    procedure ResetarCache(ACarregado: Boolean = False);
    procedure IndexarRegistro(AId: Integer; const ANum, APill, ATit, ASub, AChv, ADisplay, AExtra, ALetra: string);
    procedure CarregarRegistros;
    procedure PopularLista(const ATermo: string);
    procedure OnFiltroChange(Sender: TObject);
    procedure OnListaClick(Sender: TObject);
    procedure OnListaDblClick(Sender: TObject);
    procedure OnListaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnListaDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure OnEdtKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FormAgendaCulto: TFormAgendaCulto;
  { Chamado depois de cada mudanca na agenda (a Projecao atualiza a Fila do culto) }
  AgendaAoAlterar: TNotifyEvent;

function AgendaAdicionarItem(const ATipoModulo, ATitulo, ASubtitulo: string;
  ARefId: Integer; const ARetChave: string; const AObs: string = ''; ADuracaoSeg: Integer = 0): Integer;
procedure AgendaListarItens(out AItens: TAgendaCultoArray);
function AgendaMoverItem(AIdAgenda, ADelta: Integer): Boolean;
function AgendaAlternarConcluido(AIdAgenda: Integer; AForcarValor: Integer = -1): Boolean;
function AgendaAtualizarObs(AIdAgenda: Integer; const AObs: string): Boolean;
function AgendaAtualizarDuracao(AIdAgenda, ADuracaoSeg: Integer): Boolean;
function AgendaRemoverItem(AIdAgenda: Integer): Boolean;
function AgendaLimparConcluidos: Integer;
function ExecutarPreFlightCultoReport(const AItens: TAgendaCultoArray;
  out ATudoOk: Boolean; out ARelatorio: string): Boolean;

implementation

uses
  udmDados, uAtualizaRelease, uAbas, uWebDialog, uTextoUtils, uHinoParser,
  uZipWriterNativo, uAudioMixer, uVMixContracts,
  uFormHinos, uHinoSlideEngine, uFormApresentadorHino, uFormBibliaMens,
  uFormDestaques, uFormCadDestaque, uFormMaterias, uFormVisualizadorImagens,
  uHistoricoCultoService;

{$R *.dfm}

procedure GarantirTabelaAgenda;
var
  DummyErr: string;
begin
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then
    ExecutarAtualizacaoReleases;
  if not TabelaExiste('AGENDA_CULTO') then
  begin
    CriarTabelaSeNaoExistir('AGENDA_CULTO',
      'ID_AGENDA INTEGER NOT NULL PRIMARY KEY, ORDEM INTEGER DEFAULT 0, ' +
      'TIPO_MODULO VARCHAR(20) NOT NULL, TITULO VARCHAR(180) NOT NULL, ' +
      'SUBTITULO VARCHAR(180), REF_ID INTEGER DEFAULT 0, REF_CHAVE VARCHAR(300), ' +
      'OBSERVACAO VARCHAR(250), DURACAO_SEG INTEGER DEFAULT 240, ' +
      'CONCLUIDO CHAR(1) DEFAULT ''N'', ' +
      'DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', DummyErr);
    LimparCacheTabelaExiste;
  end
  else if not CampoExiste('AGENDA_CULTO', 'DURACAO_SEG') then
  begin
    AdicionarCampoSeNaoExistir('AGENDA_CULTO', 'DURACAO_SEG', 'INTEGER DEFAULT 240', DummyErr);
    LimparCacheTabelaExiste;
  end;
end;

function EstimarDuracaoPadraoAgenda(const ATipoModulo: string; ARefId: Integer): Integer;
var
  Tipo: string;
  qr: TIB_Query;
begin
  Tipo := UpperCase(Trim(ATipoModulo));
  if Tipo = 'HINO' then
    Result := 270
  else if Tipo = 'BIBLIA' then
    Result := 300
  else if Tipo = 'MENSAGEM' then
    Result := 2100
  else if Tipo = 'DESTAQUE' then
    Result := 90
  else if Tipo = 'MATERIA' then
  begin
    Result := 180;
    if (ARefId > 0) and (dmDados <> nil) and dmDados.cnMestre.Connected and
       TabelaExiste('MATERIAS') and CampoExiste('MATERIAS', 'DURACAO_SEGUNDOS') then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := dmDados.cnMestre;
        qr.IB_Transaction := dmDados.IB_Transaction1;
        qr.SQL.Text := 'SELECT COALESCE(DURACAO_SEGUNDOS, 0) AS D FROM MATERIAS WHERE ID_MATERIA = :ID';
        qr.ParamByName('ID').AsInteger := ARefId;
        qr.Open;
        if (not qr.IsEmpty) and (qr.FieldByName('D').AsInteger > 0) then
          Result := qr.FieldByName('D').AsInteger;
        qr.Close;
      except
      end;
      qr.Free;
    end;
  end
  else
    Result := 240;
end;

function ExpandirCaminhoAgenda(const ACaminhoBruto, ABasePreferencial: string): string;
var
  S, AppDir: string;
begin
  S := Trim(ACaminhoBruto);
  Result := S;
  if S = '' then Exit;
  if FileExists(S) then
  begin
    Result := ExpandFileName(S);
    Exit;
  end;
  if (ABasePreferencial <> '') and (not ((Length(S) >= 2) and (S[2] = ':'))) then
  begin
    Result := IncludeTrailingPathDelimiter(ABasePreferencial) + S;
    if FileExists(Result) then Exit;
  end;
  AppDir := ExtractFilePath(ParamStr(0));
  if not ((Length(S) >= 2) and (S[2] = ':')) then
  begin
    Result := ExpandFileName(AppDir + S);
    if FileExists(Result) then Exit;
  end;
  Result := S;
end;

function ResolverCaminhoFisicoAgendaItem(const AItem: TAgendaCultoItem;
  out ACaminhoResolvido: string): Boolean;
var
  qr: TIB_Query;
  CamDb: string;
begin
  ACaminhoResolvido := '';
  if (AItem.TipoModulo = 'BIBLIA') or (AItem.TipoModulo = 'MENSAGEM') or
     (AItem.TipoModulo = 'DESTAQUE') then
  begin
    Result := True;
    Exit;
  end;

  if AItem.TipoModulo = 'HINO' then
  begin
    CamDb := Trim(AItem.RefChave);
    if (CamDb = '') and (AItem.RefId > 0) and (dmDados <> nil) and dmDados.cnMestre.Connected then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := dmDados.cnMestre;
        qr.IB_Transaction := dmDados.IB_Transaction1;
        qr.SQL.Text := 'SELECT FIRST 1 CAMINHO_ARQUIVO FROM HINOS WHERE ID_HINO = :ID';
        qr.ParamByName('ID').AsInteger := AItem.RefId;
        qr.Open;
        if not qr.IsEmpty then
          CamDb := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
        qr.Close;
      finally
        qr.Free;
      end;
    end;
    ACaminhoResolvido := ExpandirCaminhoAgenda(CamDb, udmDados.G_CaminhoHinos);
    Result := (ACaminhoResolvido <> '') and FileExists(ACaminhoResolvido);
    Exit;
  end;

  CamDb := Trim(AItem.RefChave);
  if (CamDb = '') and (AItem.RefId > 0) and (AItem.TipoModulo = 'MATERIA') and
     (dmDados <> nil) and dmDados.cnMestre.Connected then
  begin
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := dmDados.IB_Transaction1;
      qr.SQL.Text := 'SELECT FIRST 1 CAMINHO_ARQUIVO FROM MATERIAS WHERE ID_MATERIA = :ID';
      qr.ParamByName('ID').AsInteger := AItem.RefId;
      qr.Open;
      if not qr.IsEmpty then
        CamDb := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
      qr.Close;
    finally
      qr.Free;
    end;
  end;
  ACaminhoResolvido := ExpandirCaminhoAgenda(CamDb, '');
  Result := (ACaminhoResolvido <> '') and FileExists(ACaminhoResolvido);
end;

function FormatarDuracaoCurtaSeg(ASeg: Integer): string;
var
  M, S: Integer;
begin
  if ASeg <= 0 then ASeg := 60;
  M := ASeg div 60;
  S := ASeg mod 60;
  if (M > 0) and (S > 0) and (M < 15) then
    Result := Format('%dm%.2ds', [M, S])
  else if M >= 60 then
    Result := Format('%dh%.2dm', [M div 60, M mod 60])
  else
    Result := Format('%d min', [Max(1, (ASeg + 30) div 60)]);
end;

procedure NotificarAgendaAlterada;
begin
  if not Assigned(AgendaAoAlterar) then Exit;
  { a gravacao ja foi feita: uma falha ao redesenhar quem escuta nao deve
    parecer erro de quem alterou a agenda }
  try
    AgendaAoAlterar(nil);
  except
  end;
end;

function AgendaAdicionarItem(const ATipoModulo, ATitulo, ASubtitulo: string;
  ARefId: Integer; const ARetChave: string; const AObs: string; ADuracaoSeg: Integer): Integer;
var
  qr: TIB_Query;
  MaxOrd, NovoId, DurEfetiva: Integer;
  TemDur: Boolean;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  GarantirTabelaAgenda;

  if ADuracaoSeg > 0 then
    DurEfetiva := EnsureRange(ADuracaoSeg, 10, 14400)
  else
    DurEfetiva := EstimarDuracaoPadraoAgenda(ATipoModulo, ARefId);

  TemDur := CampoExiste('AGENDA_CULTO', 'DURACAO_SEG');
  NovoId := dmDados.ObterProximoID('GEN_AGENDA_CULTO_ID');
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT COALESCE(MAX(ORDEM), 0) AS MAX_ORD FROM AGENDA_CULTO';
    qr.Open;
    MaxOrd := qr.FieldByName('MAX_ORD').AsInteger;
    qr.Close;

    if TemDur then
      qr.SQL.Text :=
        'INSERT INTO AGENDA_CULTO (ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, ' +
        '  REF_ID, REF_CHAVE, OBSERVACAO, DURACAO_SEG, CONCLUIDO) ' +
        'VALUES (:ID, :ORD, :TIPO, :TIT, :SUB, :RID, :RCH, :OBS, :DUR, ''N'')'
    else
      qr.SQL.Text :=
        'INSERT INTO AGENDA_CULTO (ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, ' +
        '  REF_ID, REF_CHAVE, OBSERVACAO, CONCLUIDO) ' +
        'VALUES (:ID, :ORD, :TIPO, :TIT, :SUB, :RID, :RCH, :OBS, ''N'')';
    qr.ParamByName('ID').AsInteger := NovoId;
    qr.ParamByName('ORD').AsInteger := MaxOrd + 1;
    qr.ParamByName('TIPO').AsString := Copy(UpperCase(Trim(ATipoModulo)), 1, 20);
    qr.ParamByName('TIT').AsString := Copy(Trim(ATitulo), 1, 180);
    qr.ParamByName('SUB').AsString := Copy(Trim(ASubtitulo), 1, 180);
    qr.ParamByName('RID').AsInteger := ARefId;
    qr.ParamByName('RCH').AsString := Copy(Trim(ARetChave), 1, 300);
    qr.ParamByName('OBS').AsString := Copy(Trim(AObs), 1, 250);
    if TemDur then
      qr.ParamByName('DUR').AsInteger := DurEfetiva;
    qr.ExecSQL;

    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := NovoId;
    NotificarAgendaAlterada;
  finally
    qr.Free;
  end;
end;

procedure AgendaListarItens(out AItens: TAgendaCultoArray);
var
  qr: TIB_Query;
  N, I, AcumSeg: Integer;
  TemDur: Boolean;
  BaseNow: TDateTime;
  DummyPath: string;
begin
  SetLength(AItens, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;

  TemDur := CampoExiste('AGENDA_CULTO', 'DURACAO_SEG');
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    if TemDur then
      qr.SQL.Text :=
        'SELECT ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, REF_ID, REF_CHAVE, ' +
        '  OBSERVACAO, COALESCE(DURACAO_SEG, 0) AS DUR_SEG, CONCLUIDO ' +
        'FROM AGENDA_CULTO ORDER BY ORDEM, ID_AGENDA'
    else
      qr.SQL.Text :=
        'SELECT ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, REF_ID, REF_CHAVE, ' +
        '  OBSERVACAO, 0 AS DUR_SEG, CONCLUIDO ' +
        'FROM AGENDA_CULTO ORDER BY ORDEM, ID_AGENDA';
    qr.Open;
    while not qr.Eof do
    begin
      N := Length(AItens);
      SetLength(AItens, N + 1);
      AItens[N].IdAgenda := qr.FieldByName('ID_AGENDA').AsInteger;
      AItens[N].Ordem := qr.FieldByName('ORDEM').AsInteger;
      AItens[N].TipoModulo := UpperCase(Trim(qr.FieldByName('TIPO_MODULO').AsString));
      AItens[N].Titulo := Trim(qr.FieldByName('TITULO').AsString);
      AItens[N].Subtitulo := Trim(qr.FieldByName('SUBTITULO').AsString);
      AItens[N].RefId := qr.FieldByName('REF_ID').AsInteger;
      AItens[N].RefChave := Trim(qr.FieldByName('REF_CHAVE').AsString);
      AItens[N].Observacao := Trim(qr.FieldByName('OBSERVACAO').AsString);
      AItens[N].DuracaoSeg := qr.FieldByName('DUR_SEG').AsInteger;
      if AItens[N].DuracaoSeg <= 0 then
        AItens[N].DuracaoSeg := EstimarDuracaoPadraoAgenda(AItens[N].TipoModulo, AItens[N].RefId);
      AItens[N].Concluido := (UpperCase(Trim(qr.FieldByName('CONCLUIDO').AsString)) = 'S');
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;

  BaseNow := Now;
  AcumSeg := 0;
  for I := 0 to High(AItens) do
  begin
    AItens[I].ArquivoIntegro := ResolverCaminhoFisicoAgendaItem(AItens[I], DummyPath);
    if AItens[I].Concluido then
      AItens[I].HoraPrevistaStr := 'Feito'
    else
    begin
      AItens[I].HoraPrevistaStr := '~' + FormatDateTime('hh:nn', BaseNow + (AcumSeg / 86400.0));
      Inc(AcumSeg, Max(30, AItens[I].DuracaoSeg));
    end;
  end;
end;

function AgendaMoverItem(AIdAgenda, ADelta: Integer): Boolean;
var
  Itens: TAgendaCultoArray;
  I, Alvo, TargetIdx: Integer;
  Tmp: TAgendaCultoItem;
  qr: TIB_Query;
begin
  Result := False;
  if (ADelta = 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  AgendaListarItens(Itens);
  Alvo := -1;
  for I := 0 to High(Itens) do
    if Itens[I].IdAgenda = AIdAgenda then
    begin
      Alvo := I;
      Break;
    end;
  if Alvo < 0 then Exit;

  TargetIdx := Alvo + ADelta;
  if (TargetIdx < 0) or (TargetIdx > High(Itens)) then Exit;

  Tmp := Itens[Alvo];
  Itens[Alvo] := Itens[TargetIdx];
  Itens[TargetIdx] := Tmp;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'UPDATE AGENDA_CULTO SET ORDEM = :ORD WHERE ID_AGENDA = :ID';
    for I := 0 to High(Itens) do
    begin
      qr.ParamByName('ORD').AsInteger := I + 1;
      qr.ParamByName('ID').AsInteger := Itens[I].IdAgenda;
      qr.ExecSQL;
    end;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := True;
    NotificarAgendaAlterada;
  finally
    qr.Free;
  end;
end;

function AgendaAlternarConcluido(AIdAgenda: Integer; AForcarValor: Integer): Boolean;
var
  qr: TIB_Query;
  Atual, NovoChar: string;
begin
  Result := False;
  if (AIdAgenda <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    if AForcarValor = 1 then
      NovoChar := 'S'
    else if AForcarValor = 0 then
      NovoChar := 'N'
    else
    begin
      qr.SQL.Text := 'SELECT CONCLUIDO FROM AGENDA_CULTO WHERE ID_AGENDA = :ID';
      qr.ParamByName('ID').AsInteger := AIdAgenda;
      qr.Open;
      if qr.IsEmpty then Exit;
      Atual := UpperCase(Trim(qr.FieldByName('CONCLUIDO').AsString));
      qr.Close;
      if Atual = 'S' then NovoChar := 'N' else NovoChar := 'S';
    end;

    qr.SQL.Text := 'UPDATE AGENDA_CULTO SET CONCLUIDO = :C WHERE ID_AGENDA = :ID';
    qr.ParamByName('C').AsString := NovoChar;
    qr.ParamByName('ID').AsInteger := AIdAgenda;
    qr.ExecSQL;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := True;
    NotificarAgendaAlterada;
  finally
    qr.Free;
  end;
end;

function AgendaAtualizarObs(AIdAgenda: Integer; const AObs: string): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (AIdAgenda <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'UPDATE AGENDA_CULTO SET OBSERVACAO = :OBS WHERE ID_AGENDA = :ID';
    qr.ParamByName('OBS').AsString := Copy(Trim(AObs), 1, 250);
    qr.ParamByName('ID').AsInteger := AIdAgenda;
    qr.ExecSQL;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := True;
  finally
    qr.Free;
  end;
end;

function AgendaAtualizarDuracao(AIdAgenda, ADuracaoSeg: Integer): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (AIdAgenda <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  GarantirTabelaAgenda;
  if not CampoExiste('AGENDA_CULTO', 'DURACAO_SEG') then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'UPDATE AGENDA_CULTO SET DURACAO_SEG = :D WHERE ID_AGENDA = :ID';
    qr.ParamByName('D').AsInteger := EnsureRange(ADuracaoSeg, 10, 14400);
    qr.ParamByName('ID').AsInteger := AIdAgenda;
    qr.ExecSQL;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := True;
  finally
    qr.Free;
  end;
end;

function ExecutarPreFlightCultoReport(const AItens: TAgendaCultoArray;
  out ATudoOk: Boolean; out ARelatorio: string): Boolean;
var
  SL: TStringList;
  DbOk, MonOk, ArqOk, FtsOk, AudioOk, BkpOk: Boolean;
  RelDb, I, QtdAusentes, TotalPendSeg: Integer;
  AppDir, FtsPath, PastaBkp, DataHoje, BkpZip, BkpFbk, DummyPath: string;
begin
  Result := True;
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  SL := TStringList.Create;
  try
    // 1. Firebird + Release 24
    DbOk := (dmDados <> nil) and dmDados.cnMestre.Connected;
    RelDb := 0;
    if DbOk then
      RelDb := ObterUltimaReleaseAplicada;
    if DbOk and (RelDb >= ULTIMA_RELEASE_CODIGO) then
      SL.Add(Format('[OK] Banco Firebird 2.5 online (Release %d / v%s)', [RelDb, VERSAO_SISTEMA_ATUAL]))
    else if DbOk then
      SL.Add(Format('[AVISO] Banco Firebird conectado na Release %d (esperada %d)', [RelDb, ULTIMA_RELEASE_CODIGO]))
    else
      SL.Add('[FALHA] Conex'#227'o Firebird 2.5 indispon'#237'vel');

    // 2. Monitor Secundario 16:9
    MonOk := Screen.MonitorCount >= 2;
    if MonOk then
      SL.Add(Format('[OK] Sa'#237'da de Tel'#227'o detectada (%d monitores ativos - %dx%d)',
        [Screen.MonitorCount, Screen.Monitors[1].Width, Screen.Monitors[1].Height]))
    else
      SL.Add('[AVISO] Apenas 1 monitor detectado (conecte HDMI/NDI antes de projetar ao vivo)');

    // 3. Integridade de arquivos na Agenda
    QtdAusentes := 0;
    TotalPendSeg := 0;
    for I := 0 to High(AItens) do
    begin
      if not AItens[I].Concluido then
        Inc(TotalPendSeg, Max(30, AItens[I].DuracaoSeg));
      if not ResolverCaminhoFisicoAgendaItem(AItens[I], DummyPath) then
      begin
        Inc(QtdAusentes);
        SL.Add(Format('   -> [AUSENTE] #%d %s (%s)', [I + 1, AItens[I].Titulo, AItens[I].TipoModulo]));
      end;
    end;
    ArqOk := (QtdAusentes = 0);
    if ArqOk then
      SL.Add(Format('[OK] Arquivos da Agenda verificados (%d iten(s), ~%d min pendentes)',
        [Length(AItens), Max(0, (TotalPendSeg + 30) div 60)]))
    else
      SL.Insert(2, Format('[FALHA] %d arquivo(s) .pptx/m'#237'dia ausente(s) no disco:', [QtdAusentes]));

    // 4. Indice WMB FTS5
    FtsPath := AppDir + 'DATA\wmb_index.db';
    FtsOk := FileExists(FtsPath);
    if FtsOk then
      SL.Add('[OK] '#205'ndice local WMB FTS5 pronto (DATA\wmb_index.db)')
    else
      SL.Add('[AVISO] DATA\wmb_index.db n'#227'o localizado (busca offline por SQL continuar'#225' ativa)');

    // 5. Audio Master Bus
    AudioOk := not (AudioMixerEngineAtivo and AudioMixerEngine.GetBus(busMaster).Muted);
    if AudioOk then
      SL.Add('[OK] Barramento Master de '#193'udio desbloqueado (N'#227'o Mutado)')
    else
      SL.Add('[FALHA] '#193'udio Master est'#225' em MUTE no Mixer do Est'#250'dio!');

    // 6. Backup Diario (.fbk.zip)
    PastaBkp := AppDir + 'DATA\BACKUPS';
    DataHoje := FormatDateTime('yyyymmdd', Now);
    BkpZip := PastaBkp + '\LETRAS_' + DataHoje + '.fbk.zip';
    BkpFbk := PastaBkp + '\LETRAS_' + DataHoje + '.fbk';
    BkpOk := FileExists(BkpZip) or FileExists(BkpFbk);
    if BkpOk then
      SL.Add('[OK] Backup di'#225'rio Firebird validado (' + ExtractFileName(BkpZip) + ')')
    else if DbOk then
    begin
      dmDados.IniciarBackupGbakEmBackground(False);
      SL.Add('[AUTO] Backup di'#225'rio (.fbk.zip) disparado automaticamente em 2'#186' plano');
    end
    else
      SL.Add('[AVISO] Backup di'#225'rio pendente');

    ATudoOk := DbOk and ArqOk and AudioOk;
    ARelatorio := Trim(SL.Text);
  finally
    SL.Free;
  end;
end;

function AgendaRemoverItem(AIdAgenda: Integer): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (AIdAgenda <= 0) or (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'DELETE FROM AGENDA_CULTO WHERE ID_AGENDA = :ID';
    qr.ParamByName('ID').AsInteger := AIdAgenda;
    qr.ExecSQL;
    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := True;
    NotificarAgendaAlterada;
  finally
    qr.Free;
  end;
end;

function AgendaLimparConcluidos: Integer;
var
  qr: TIB_Query;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT COUNT(*) AS QTD FROM AGENDA_CULTO WHERE UPPER(CONCLUIDO) = ''S''';
    qr.Open;
    Result := qr.FieldByName('QTD').AsInteger;
    qr.Close;
    if Result > 0 then
    begin
      qr.SQL.Text := 'DELETE FROM AGENDA_CULTO WHERE UPPER(CONCLUIDO) = ''S''';
      qr.ExecSQL;
      if dmDados.IB_Transaction1.InTransaction then
        dmDados.IB_Transaction1.CommitRetaining;
      NotificarAgendaAlterada;
    end;
  finally
    qr.Free;
  end;
end;

{ Picker modal: busca completa sem corte FIRST 250 }

function ExtrairTokensBusca(const ATermoNorm: string): TStringArray;
var
  I, L, Ini, N: Integer;
  Tok: string;
begin
  SetLength(Result, 0);
  L := Length(ATermoNorm);
  Ini := 0;
  for I := 1 to L + 1 do
  begin
    if (I > L) or (ATermoNorm[I] <= ' ') then
    begin
      if Ini > 0 then
      begin
        Tok := Copy(ATermoNorm, Ini, I - Ini);
        if (Tok <> '') and (Tok <> '-') and (Tok <> '/') and (Tok <> '|') then
        begin
          N := Length(Result);
          SetLength(Result, N + 1);
          Result[N] := Tok;
        end;
        Ini := 0;
      end;
    end
    else if Ini = 0 then
      Ini := I;
  end;
end;

function ContemTodosTokens(const ATexto: string; const ATokens: TStringArray): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 0 to High(ATokens) do
  begin
    if Pos(ATokens[I], ATexto) = 0 then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

procedure TPickerModalController.AtualizarEstadoModal;
begin
  if BtnOk <> nil then
    BtnOk.Enabled := (LbLista <> nil) and (LbLista.ItemIndex >= 0);
end;

procedure TPickerModalController.ResetarCache(ACarregado: Boolean);
begin
  SetLength(FRegistros, 0);
  FCacheCarregado := ACarregado;
end;

procedure TPickerModalController.IndexarRegistro(AId: Integer;
  const ANum, APill, ATit, ASub, AChv, ADisplay, AExtra, ALetra: string);
var
  N: Integer;
  DisplayTxt: string;
begin
  DisplayTxt := ADisplay;
  if ASub <> '' then
    DisplayTxt := DisplayTxt + '   [' + ASub + ']';

  N := Length(FRegistros);
  SetLength(FRegistros, N + 1);
  FRegistros[N].Id := AId;
  FRegistros[N].PillTag := Trim(APill);
  FRegistros[N].Titulo := ATit;
  FRegistros[N].Subtitulo := ASub;
  FRegistros[N].Chave := AChv;
  FRegistros[N].Display := DisplayTxt;
  FRegistros[N].NormNumero := NormalizarBusca(ANum);
  FRegistros[N].NormTitulo := NormalizarBusca(ATit);
  FRegistros[N].NormCabecalho := NormalizarBusca(ANum + ' ' + ATit + ' ' + ASub + ' ' + AExtra);
  if ALetra <> '' then
    FRegistros[N].NormCompleto := FRegistros[N].NormCabecalho + ' ' + NormalizarBusca(ALetra)
  else
    FRegistros[N].NormCompleto := FRegistros[N].NormCabecalho;
end;

procedure TPickerModalController.CarregarRegistros;
var
  qr: TIB_Query;
  Num, Pill, Tit, Aut, Pas, Extra, Letra, DisplayTxt, SQLTxt: string;
  Sub, Chv: string;
begin
  ResetarCache(True);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;

    if TipoModulo = 'HINO' then
      SQLTxt := 'SELECT ID_HINO AS RID, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS ORDER BY TITULO, NUMERO'
    else if TipoModulo = 'MENSAGEM' then
      SQLTxt := 'SELECT ID_MENSAGEM AS RID, CODIGO, TITULO, DATA_FORMATADA, LOCAL_SERMAO FROM WMB_MENSAGENS ORDER BY ANO, CODIGO, TITULO'
    else if TipoModulo = 'DESTAQUE' then
      SQLTxt := 'SELECT ID_DESTAQUE AS RID, TITULO, PREGADOR, DATA_CULTO FROM DESTAQUES ORDER BY ID_DESTAQUE DESC'
    else
      SQLTxt := 'SELECT ID_MATERIA AS RID, TITULO, TIPO, CAMINHO_ARQUIVO FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';

    qr.SQL.Text := SQLTxt;
    qr.Open;
    while not qr.Eof do
    begin
      Num := '';
      Pill := '';
      Extra := '';
      Letra := '';

      if TipoModulo = 'HINO' then
      begin
        Num := Trim(qr.FieldByName('NUMERO').AsString);
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Pas := Trim(qr.FieldByName('PASTA').AsString);
        Aut := Trim(qr.FieldByName('AUTOR').AsString);
        Sub := Pas;
        if Aut <> '' then
          Sub := Sub + ' - ' + Aut;
        Chv := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
        Extra := ChangeFileExt(ExtractFileName(Chv), '');
        Letra := Trim(qr.FieldByName('LETRA_TEXTO').AsString);

        if (Num <> '') and (Num <> '000') then
          Pill := Num
        else
          Pill := 'HINO';

        if (Num <> '') and (Num <> '000') and
           (Pos(Num + ' ', Tit) <> 1) and (Pos(Num + '-', Tit) <> 1) then
          DisplayTxt := Num + ' - ' + Tit
        else
          DisplayTxt := Tit;
      end
      else if TipoModulo = 'MENSAGEM' then
      begin
        Num := Trim(qr.FieldByName('CODIGO').AsString);
        Pill := Num;
        if Pill = '' then
          Pill := 'WMB';
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := Num + ' - ' + Trim(qr.FieldByName('DATA_FORMATADA').AsString);
        Extra := Trim(qr.FieldByName('LOCAL_SERMAO').AsString);
        Chv := '1';
        DisplayTxt := Tit;
      end
      else if TipoModulo = 'DESTAQUE' then
      begin
        Pill := 'DEST';
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := Trim(qr.FieldByName('PREGADOR').AsString);
        Chv := '';
        DisplayTxt := Tit;
      end
      else
      begin
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := UpperCase(Trim(qr.FieldByName('TIPO').AsString));
        Pill := Copy(Sub, 1, 8);
        if Pill = '' then
          Pill := 'MIDIA';
        Chv := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
        Extra := ChangeFileExt(ExtractFileName(Chv), '');
        DisplayTxt := Tit;
      end;

      IndexarRegistro(qr.FieldByName('RID').AsInteger, Num, Pill, Tit, Sub, Chv, DisplayTxt, Extra, Letra);
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;
end;

procedure TPickerModalController.PopularLista(const ATermo: string);
var
  I, R, TotalReg, TokenCount: Integer;
  TermoNorm: string;
  Tokens: TStringArray;
  Ranks: array of Integer;
begin
  Tokens := nil;
  Ranks := nil;
  if LbLista = nil then Exit;
  if not FCacheCarregado then
    CarregarRegistros;

  TermoNorm := NormalizarBusca(ATermo);
  Tokens := ExtrairTokensBusca(TermoNorm);
  TokenCount := Length(Tokens);
  TotalReg := Length(FRegistros);

  LbLista.Items.BeginUpdate;
  try
    LbLista.Items.Clear;

    if TokenCount = 0 then
    begin
      for I := 0 to TotalReg - 1 do
        LbLista.Items.AddObject(FRegistros[I].Display, TObject(I));
    end
    else
    begin
      SetLength(Ranks, TotalReg);
      for I := 0 to TotalReg - 1 do
      begin
        Ranks[I] := -1;
        if not ContemTodosTokens(FRegistros[I].NormCompleto, Tokens) then
          Continue;

        if (Pos(TermoNorm, FRegistros[I].NormTitulo) = 1) or
           ((FRegistros[I].NormNumero <> '') and (FRegistros[I].NormNumero = TermoNorm)) then
          Ranks[I] := 0
        else if Pos(TermoNorm, FRegistros[I].NormCabecalho) > 0 then
          Ranks[I] := 1
        else if ContemTodosTokens(FRegistros[I].NormCabecalho, Tokens) then
          Ranks[I] := 2
        else if Pos(TermoNorm, FRegistros[I].NormCompleto) > 0 then
          Ranks[I] := 3
        else
          Ranks[I] := 4;
      end;

      for R := 0 to 4 do
        for I := 0 to TotalReg - 1 do
          if Ranks[I] = R then
            LbLista.Items.AddObject(FRegistros[I].Display, TObject(I));
    end;

    if LbLista.Items.Count > 0 then
      LbLista.ItemIndex := 0;
  finally
    LbLista.Items.EndUpdate;
  end;

  if LblStatus <> nil then
  begin
    if TokenCount = 0 then
      LblStatus.Caption := Format('%d registro(s) dispon'#237'vel(is)', [TotalReg])
    else if LbLista.Items.Count = 0 then
      LblStatus.Caption := Format('Nenhum resultado em %d registro(s)', [TotalReg])
    else
      LblStatus.Caption := Format('%d de %d registro(s) encontrado(s)', [LbLista.Items.Count, TotalReg]);
  end;
  LbLista.Visible := (LbLista.Items.Count > 0);
  AtualizarEstadoModal;
  if LbLista.Visible then
    LbLista.Invalidate;
  if Frm <> nil then
    Frm.Invalidate;
end;

procedure TPickerModalController.OnFiltroChange(Sender: TObject);
begin
  PopularLista(EdtFiltro.Text);
end;

procedure TPickerModalController.OnListaClick(Sender: TObject);
begin
  AtualizarEstadoModal;
  if LbLista <> nil then
    LbLista.Invalidate;
end;

procedure TPickerModalController.OnListaDblClick(Sender: TObject);
begin
  if (LbLista.ItemIndex >= 0) and (Frm <> nil) then
    Frm.ModalResult := mrOk;
end;

procedure TPickerModalController.OnListaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    if (LbLista <> nil) and (LbLista.ItemIndex >= 0) and (Frm <> nil) then
    begin
      Key := 0;
      Frm.ModalResult := mrOk;
    end;
  end
  else if (Shift = [ssCtrl]) and ((Key = Ord('F')) or (Key = Ord('L'))) then
  begin
    if (EdtFiltro <> nil) and EdtFiltro.CanFocus then
    begin
      Key := 0;
      EdtFiltro.SetFocus;
      EdtFiltro.SelectAll;
    end;
  end;
end;

procedure TPickerModalController.OnListaDrawItem(Control: TWinControl;
  Index: Integer; ARect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  RegIdx, PillW, TextLeft, TextRight: Integer;
  IsSel: Boolean;
  RowR, AccentR, PillR, EnterR, TitR, SubR: TRect;
  PillTxt, TitTxt, SubTxt: string;
  PillFill, PillBorder, PillTxtCol: TColor;
begin
  if LbLista = nil then Exit;
  C := LbLista.Canvas;
  C.Brush.Style := bsSolid;
  C.Brush.Color := CLR_PAL_BG;
  C.FillRect(ARect);

  if (Index < 0) or (Index >= LbLista.Items.Count) then Exit;
  RegIdx := Integer(LbLista.Items.Objects[Index]);
  if (RegIdx < 0) or (RegIdx >= Length(FRegistros)) then Exit;

  IsSel := (odSelected in State);
  if IsSel then
  begin
    RowR := Classes.Rect(ARect.Left + 2, ARect.Top + 2, ARect.Right - 2, ARect.Bottom - 2);
    DrawSmoothRoundRect(C, RowR, 8, CLR_PAL_SURFACE, CLR_PAL_SURFACE, 0);

    AccentR := Classes.Rect(ARect.Left + 2, ARect.Top + 8, ARect.Left + 5, ARect.Bottom - 8);
    C.Brush.Color := CLR_PAL_SKY;
    C.FillRect(AccentR);
  end
  else
  begin
    C.Pen.Style := psSolid;
    C.Pen.Width := 1;
    C.Pen.Color := CLR_PAL_SURFACE;
    C.MoveTo(ARect.Left + 10, ARect.Bottom - 1);
    C.LineTo(ARect.Right - 10, ARect.Bottom - 1);
  end;

  SetBkMode(C.Handle, TRANSPARENT);
  C.Font.Name := ObterNomeFonte;

  PillTxt := FRegistros[RegIdx].PillTag;
  if PillTxt = '' then
    PillTxt := TipoModulo;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  PillW := Min(84, Max(52, C.TextWidth(PillTxt) + 18));
  PillR := Classes.Rect(ARect.Left + 14, ARect.Top + 11, ARect.Left + 14 + PillW, ARect.Top + 37);

  if IsSel then
  begin
    PillFill := CLR_PAL_SKY_BTN;
    PillBorder := CLR_PAL_SKY_BTN;
    PillTxtCol := clWhite;
  end
  else
  begin
    PillFill := CLR_PAL_SURFACE;
    PillBorder := CLR_PAL_BORDER;
    PillTxtCol := CLR_PAL_TXT_BODY;
  end;
  DrawSmoothRoundRect(C, PillR, 6, PillFill, PillBorder, 1);
  C.Font.Color := PillTxtCol;
  DrawText(C.Handle, PChar(PillTxt), -1, PillR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  TextRight := ARect.Right - 12;
  if IsSel and ((ARect.Right - PillR.Right) > 150) then
  begin
    EnterR := Classes.Rect(ARect.Right - 58, ARect.Top + 13, ARect.Right - 10, ARect.Top + 35);
    DrawSmoothRoundRect(C, EnterR, 6, CLR_PAL_SKY_BADGE_BG, CLR_PAL_SKY_BTN, 1);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := CLR_PAL_SKY;
    DrawText(C.Handle, 'Enter', 5, EnterR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    TextRight := EnterR.Left - 10;
  end;

  TextLeft := PillR.Right + 12;
  TitTxt := FRegistros[RegIdx].Titulo;
  SubTxt := FRegistros[RegIdx].Subtitulo;

  if SubTxt <> '' then
  begin
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    if IsSel then
      C.Font.Color := clWhite
    else
      C.Font.Color := CLR_PAL_TXT_MAIN;
    TitR := Classes.Rect(TextLeft, ARect.Top + 6, TextRight, ARect.Top + 25);
    DrawText(C.Handle, PChar(TitTxt), -1, TitR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := CLR_PAL_TXT_MUTED;
    SubR := Classes.Rect(TextLeft, ARect.Top + 25, TextRight, ARect.Bottom - 5);
    DrawText(C.Handle, PChar(SubTxt), -1, SubR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end
  else
  begin
    C.Font.Size := 10;
    C.Font.Style := [fsBold];
    if IsSel then
      C.Font.Color := clWhite
    else
      C.Font.Color := CLR_PAL_TXT_MAIN;
    TitR := Classes.Rect(TextLeft, ARect.Top + 8, TextRight, ARect.Bottom - 8);
    DrawText(C.Handle, PChar(TitTxt), -1, TitR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  end;
end;

procedure TPickerModalController.OnEdtKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DOWN then
  begin
    if LbLista.Items.Count > 0 then
    begin
      if LbLista.ItemIndex < LbLista.Items.Count - 1 then
        LbLista.ItemIndex := LbLista.ItemIndex + 1;
      AtualizarEstadoModal;
      Key := 0;
    end;
  end
  else if Key = VK_UP then
  begin
    if LbLista.ItemIndex > 0 then
    begin
      LbLista.ItemIndex := LbLista.ItemIndex - 1;
      AtualizarEstadoModal;
      Key := 0;
    end;
  end
  else if Key = VK_NEXT then
  begin
    if LbLista.Items.Count > 0 then
    begin
      LbLista.ItemIndex := Min(LbLista.Items.Count - 1, Max(0, LbLista.ItemIndex) + 10);
      AtualizarEstadoModal;
      Key := 0;
    end;
  end
  else if Key = VK_PRIOR then
  begin
    if LbLista.Items.Count > 0 then
    begin
      LbLista.ItemIndex := Max(0, LbLista.ItemIndex - 10);
      AtualizarEstadoModal;
      Key := 0;
    end;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if LbLista.ItemIndex >= 0 then
      Frm.ModalResult := mrOk;
  end;
end;

{ TFormAgendaCulto }

procedure TFormAgendaCulto.AplicarEstilos;
begin
  btnAddHino.ButtonStyle := wbsPrimary;
  btnAddBiblia.ButtonStyle := wbsSuccess;
  btnAddMensagem.ButtonStyle := wbsAmber;
  btnAddDestaque.ButtonStyle := wbsSecondary;
  btnAddMateria.ButtonStyle := wbsDarkSlate;

  btnAbrirItem.ButtonStyle := wbsPrimary;
  btnProjetarItem.ButtonStyle := wbsSuccess;
  btnProximoItem.ButtonStyle := wbsAmber;
  btnSubir.ButtonStyle := wbsDarkSlate;
  btnDescer.ButtonStyle := wbsDarkSlate;
  btnAlternarConcluido.ButtonStyle := wbsSecondary;
  btnEditarObs.ButtonStyle := wbsSecondary;
  btnRemoverItem.ButtonStyle := wbsDanger;
  btnLimparConcluidos.ButtonStyle := wbsDarkSlate;
end;

procedure TFormAgendaCulto.AjustarLayout;
var
  Pad, PanelW, Rx: Integer;
begin
  if (pnlCorpo = nil) or (lbAgenda = nil) or (pnlAcoes = nil) then Exit;
  Pad := 18;
  PanelW := 248;
  if pnlCorpo.ClientWidth < 720 then
    PanelW := 210;

  if (pnlTop <> nil) and (FbtnImportLupack <> nil) then
  begin
    Rx := pnlTop.ClientWidth - 18;
    FbtnImportLupack.SetBounds(Rx - 140, 21, 140, 34);
    Rx := FbtnImportLupack.Left - 8;
    FbtnExportLupack.SetBounds(Rx - 140, 21, 140, 34);
    Rx := FbtnExportLupack.Left - 8;
    FbtnPreFlight.SetBounds(Rx - 146, 21, 146, 34);
    lblSub.Width := Max(220, FbtnPreFlight.Left - lblSub.Left - 14);
  end;

  pnlAcoes.SetBounds(pnlCorpo.ClientWidth - PanelW - Pad, 14, PanelW,
    Max(240, pnlCorpo.ClientHeight - 28));
  lbAgenda.SetBounds(Pad, 14, Max(200, pnlAcoes.Left - Pad - 16),
    Max(200, pnlCorpo.ClientHeight - 28));

  if FbtnEditarDuracao <> nil then
  begin
    FbtnEditarDuracao.SetBounds(16, 298, PanelW - 32, 32);
    btnRemoverItem.SetBounds(16, 342, PanelW - 32, 32);
    btnLimparConcluidos.SetBounds(16, 382, PanelW - 32, 32);
  end;

  if lblResumoFila <> nil then
  begin
    lblResumoFila.AutoSize := True;
    lblResumoFila.Left := Max(btnAddMateria.Left + btnAddMateria.Width + 12,
      pnlAddBar.ClientWidth - lblResumoFila.Width - 18);
  end;
end;

procedure TFormAgendaCulto.FormCreate(Sender: TObject);
begin
  FbtnPreFlight := TWebButton.Create(Self);
  FbtnPreFlight.Parent := pnlTop;
  FbtnPreFlight.Caption := 'Pre-Flight [F7]';
  FbtnPreFlight.ButtonStyle := wbsSuccess;
  FbtnPreFlight.IconKind := wikCheckCircle;
  FbtnPreFlight.IconStyle := wisDuotone;
  FbtnPreFlight.OnClick := btnPreFlightClick;

  FbtnExportLupack := TWebButton.Create(Self);
  FbtnExportLupack.Parent := pnlTop;
  FbtnExportLupack.Caption := 'Exportar .lupack';
  FbtnExportLupack.ButtonStyle := wbsPrimary;
  FbtnExportLupack.IconKind := wikCheckSave;
  FbtnExportLupack.IconStyle := wisDuotone;
  FbtnExportLupack.OnClick := btnExportLupackClick;

  FbtnImportLupack := TWebButton.Create(Self);
  FbtnImportLupack.Parent := pnlTop;
  FbtnImportLupack.Caption := 'Importar .lupack';
  FbtnImportLupack.ButtonStyle := wbsDarkSlate;
  FbtnImportLupack.IconKind := wikFolder;
  FbtnImportLupack.IconStyle := wisDuotone;
  FbtnImportLupack.OnClick := btnImportLupackClick;

  FbtnEditarDuracao := TWebButton.Create(Self);
  FbtnEditarDuracao.Parent := pnlAcoes;
  FbtnEditarDuracao.Caption := 'Dura'#231#227'o Estimada (min)';
  FbtnEditarDuracao.ButtonStyle := wbsSecondary;
  FbtnEditarDuracao.IconKind := wikCalendar;
  FbtnEditarDuracao.IconStyle := wisDuotone;
  FbtnEditarDuracao.OnClick := btnEditarDuracaoClick;

  AplicarEstilos;
end;

procedure TFormAgendaCulto.FormShow(Sender: TObject);
begin
  GarantirTabelaAgenda;
  AjustarLayout;
  CarregarLista(0);
end;

procedure TFormAgendaCulto.FormDestroy(Sender: TObject);
begin
  SetLength(FItens, 0);
end;

procedure TFormAgendaCulto.FormResize(Sender: TObject);
begin
  AjustarLayout;
  if lbAgenda <> nil then
    lbAgenda.Invalidate;
end;

procedure TFormAgendaCulto.Recarregar;
begin
  CarregarLista(0);
end;

procedure TFormAgendaCulto.CarregarLista(ASelecionarId: Integer);
var
  I, PendCount, SelIdx, TotalPendSeg, QtdAusentes: Integer;
begin
  AgendaListarItens(FItens);
  lbAgenda.Items.BeginUpdate;
  try
    lbAgenda.Items.Clear;
    PendCount := 0;
    TotalPendSeg := 0;
    QtdAusentes := 0;
    SelIdx := -1;
    for I := 0 to High(FItens) do
    begin
      lbAgenda.Items.Add(FItens[I].Titulo);
      if not FItens[I].ArquivoIntegro then
        Inc(QtdAusentes);
      if not FItens[I].Concluido then
      begin
        Inc(PendCount);
        Inc(TotalPendSeg, Max(30, FItens[I].DuracaoSeg));
        if (ASelecionarId = 0) and (SelIdx < 0) then
          SelIdx := I;
      end;
      if (ASelecionarId > 0) and (FItens[I].IdAgenda = ASelecionarId) then
        SelIdx := I;
    end;
    if (SelIdx < 0) and (lbAgenda.Items.Count > 0) then
      SelIdx := 0;
    lbAgenda.ItemIndex := SelIdx;
  finally
    lbAgenda.Items.EndUpdate;
  end;

  if PendCount > 0 then
    lblResumoFila.Caption := Format('%d iten(s) (%d pend.)  |  ~%d min  |  T'#233'rmino ~%s',
      [Length(FItens), PendCount, Max(1, (TotalPendSeg + 30) div 60),
       FormatDateTime('hh:nn', Now + (TotalPendSeg / 86400.0))])
  else
    lblResumoFila.Caption := Format('%d iten(s) na agenda (0 pendentes)', [Length(FItens)]);

  if QtdAusentes > 0 then
    lblResumoFila.Font.Color := RGB(220, 38, 38)
  else
    lblResumoFila.Font.Color := RGB(71, 85, 105);

  AjustarLayout;
  AtualizarEstadoBotoes;
end;

procedure TFormAgendaCulto.AtualizarEstadoBotoes;
var
  HasSel: Boolean;
  Idx: Integer;
begin
  Idx := lbAgenda.ItemIndex;
  HasSel := (Idx >= 0) and (Idx < Length(FItens));
  btnAbrirItem.Enabled := HasSel;
  btnProjetarItem.Enabled := HasSel;
  btnProximoItem.Enabled := Length(FItens) > 0;
  btnSubir.Enabled := HasSel and (Idx > 0);
  btnDescer.Enabled := HasSel and (Idx < Length(FItens) - 1);
  btnAlternarConcluido.Enabled := HasSel;
  btnEditarObs.Enabled := HasSel;
  if FbtnEditarDuracao <> nil then
    FbtnEditarDuracao.Enabled := HasSel;
  if FbtnExportLupack <> nil then
    FbtnExportLupack.Enabled := Length(FItens) > 0;
  btnRemoverItem.Enabled := HasSel;
  btnLimparConcluidos.Enabled := Length(FItens) > 0;
end;

function TFormAgendaCulto.ObterItemSelecionado(out AItem: TAgendaCultoItem): Boolean;
var
  Idx: Integer;
begin
  Result := False;
  Idx := lbAgenda.ItemIndex;
  if (Idx < 0) or (Idx >= Length(FItens)) then Exit;
  AItem := FItens[Idx];
  Result := True;
end;

type
  TDarkPaletteListBox = class(TListBox)
  private
    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
  end;

  TPalettePickerForm = class(TForm)
  private
    FTitulo: string;
    FSubtitulo: string;
    FIcon: TWebIconKind;
    FHeaderHeight: Integer;
    FFooterHeight: Integer;
    FSearchRect: TRect;
    FListRect: TRect;
    FEscRect: TRect;
    FClearRect: TRect;
    FEscHot: Boolean;
    FClearHot: Boolean;
    FSearchFocused: Boolean;
    FEdt: TDarkPaletteEdit;
    FLb: TDarkPaletteListBox;
    procedure EdtEnterHandler(Sender: TObject);
    procedure EdtExitHandler(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoShow; override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

procedure TDarkPaletteListBox.CNDrawItem(var Message: TWMDrawItem);
begin
  if Message.DrawItemStruct <> nil then
    Message.DrawItemStruct^.itemState := Message.DrawItemStruct^.itemState and (not ODS_FOCUS);
  inherited;
end;

constructor TPalettePickerForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  Position := poScreenCenter;
  KeyPreview := True;
  DoubleBuffered := True;
  Color := CLR_PAL_FOOTER;
  Font.Name := ObterNomeFonte;
  Font.Size := 9;
  Width := 720;
  Height := 536;
  FHeaderHeight := 58;
  FFooterHeight := 58;
  FIcon := wikMusic;
end;

procedure TPalettePickerForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WindowClass.style := Params.WindowClass.style or CS_DROPSHADOW;
end;

procedure TPalettePickerForm.DoShow;
begin
  inherited;
  AplicarRegiaoArredondadaForm(Self, 24);
  if FLb <> nil then
    AplicarScrollbarEscura(FLb.Handle);
  if (FEdt <> nil) and FEdt.CanFocus then
    FEdt.SetFocus;
end;

procedure TPalettePickerForm.EdtEnterHandler(Sender: TObject);
begin
  FSearchFocused := True;
  InvalidateRect(Handle, @FSearchRect, False);
end;

procedure TPalettePickerForm.EdtExitHandler(Sender: TObject);
begin
  FSearchFocused := False;
  InvalidateRect(Handle, @FSearchRect, False);
end;

procedure TPalettePickerForm.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TPalettePickerForm.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FEscHot or FClearHot then
  begin
    FEscHot := False;
    FClearHot := False;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TPalettePickerForm.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  EscNow, ClearNow: Boolean;
  P: TPoint;
begin
  inherited;
  P := Point(X, Y);
  EscNow := PtInRect(FEscRect, P);
  ClearNow := PtInRect(FClearRect, P);
  if (EscNow <> FEscHot) or (ClearNow <> FClearHot) then
  begin
    FEscHot := EscNow;
    FClearHot := ClearNow;
    if FEscHot or FClearHot then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TPalettePickerForm.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited;
  if Button <> mbLeft then Exit;
  P := Point(X, Y);
  if PtInRect(FEscRect, P) then
  begin
    ModalResult := mrCancel;
    Exit;
  end;
  if PtInRect(FClearRect, P) then
  begin
    if FEdt <> nil then
    begin
      FEdt.Text := '';
      if FEdt.CanFocus then
        FEdt.SetFocus;
    end;
    Exit;
  end;
  if PtInRect(FSearchRect, P) then
  begin
    if (FEdt <> nil) and FEdt.CanFocus then
      FEdt.SetFocus;
    Exit;
  end;
  if Y < Height - FFooterHeight then
  begin
    ReleaseCapture;
    Perform(WM_SYSCOMMAND, $F012, 0);
  end;
end;

procedure TPalettePickerForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end
  else if (Shift = [ssCtrl]) and ((Key = Ord('F')) or (Key = Ord('L'))) then
  begin
    if (FEdt <> nil) and FEdt.CanFocus then
    begin
      Key := 0;
      FEdt.SetFocus;
      FEdt.SelectAll;
    end;
  end;
end;

procedure TPalettePickerForm.Paint;
var
  ClearBorder, ClearTxt: TColor;
  CX, CY: Integer;
  EmptyIconR, EmptyTitR, EmptySubR: TRect;
begin
  DesenharMolduraPalette(Canvas, Width, Height, FHeaderHeight, FFooterHeight,
    FTitulo, FSubtitulo, '', FIcon, FEscHot, FEscRect);

  DesenharContainerInputPalette(Canvas, FSearchRect, FSearchFocused, wikSearch);

  if (FEdt <> nil) and (Trim(FEdt.Text) <> '') then
  begin
    FClearRect := Rect(FSearchRect.Right - 66, FSearchRect.Top + 8,
      FSearchRect.Right - 8, FSearchRect.Bottom - 8);
    if FClearHot then
    begin
      ClearBorder := CLR_PAL_SKY;
      ClearTxt := CLR_PAL_TXT_MAIN;
    end
    else
    begin
      ClearBorder := CLR_PAL_BORDER;
      ClearTxt := CLR_PAL_TXT_MUTED;
    end;
    DrawSmoothRoundRect(Canvas, FClearRect, 6, CLR_PAL_BG, ClearBorder, 1);
    SetBkMode(Canvas.Handle, TRANSPARENT);
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Font.Size := 8;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := ClearTxt;
    DrawText(Canvas.Handle, 'Limpar', 6, FClearRect,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end
  else
    FClearRect := Rect(0, 0, 0, 0);

  { Moldura da lista de resultados }
  DrawSmoothRoundRect(Canvas, FListRect, 10, CLR_PAL_BG, CLR_PAL_SURFACE, 1);

  { Estado vazio centralizado quando o filtro nao encontra resultados }
  if (FLb <> nil) and (FLb.Items.Count = 0) then
  begin
    CX := (FListRect.Left + FListRect.Right) div 2;
    CY := (FListRect.Top + FListRect.Bottom) div 2;
    EmptyIconR := Rect(CX - 18, CY - 48, CX + 18, CY - 12);
    DrawWebIcon(Canvas, EmptyIconR, wikSearch, CLR_PAL_BORDER, False, wisDuotone);

    SetBkMode(Canvas.Handle, TRANSPARENT);
    Canvas.Font.Name := ObterNomeFonte;
    Canvas.Font.Size := 10;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := CLR_PAL_TXT_BODY;
    EmptyTitR := Rect(FListRect.Left + 20, CY - 4, FListRect.Right - 20, CY + 20);
    DrawText(Canvas.Handle, 'Nenhum registro encontrado', -1, EmptyTitR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

    Canvas.Font.Size := 9;
    Canvas.Font.Style := [];
    Canvas.Font.Color := CLR_PAL_TXT_DIM;
    EmptySubR := Rect(FListRect.Left + 20, CY + 22, FListRect.Right - 20, CY + 42);
    DrawText(Canvas.Handle, 'Tente outro t'#237'tulo, n'#250'mero, letra ou autor', -1, EmptySubR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;

  DrawSmoothRoundRect(Canvas, Rect(0, 0, Width, Height), 12, clNone, CLR_PAL_BORDER, 1);
end;

function TFormAgendaCulto.EscolherRegistroTabela(const ATituloDlg, APlaceholder, ATipoModulo: string;
  out ARetId: Integer; out ARetTitulo, ARetSub, ARetChave: string): Boolean;
var
  Dlg: TPalettePickerForm;
  LblSt: TLabel;
  Edt: TDarkPaletteEdit;
  Lb: TDarkPaletteListBox;
  BtnOk, BtnCan: TWebButton;
  Ctrl: TPickerModalController;
  Idx: Integer;
  SubLimpo: string;
begin
  Result := False;
  ARetId := 0;
  ARetTitulo := '';
  ARetSub := '';
  ARetChave := '';

  SubLimpo := Trim(APlaceholder);
  if (SubLimpo <> '') and (SubLimpo[Length(SubLimpo)] = ':') then
    Delete(SubLimpo, Length(SubLimpo), 1);

  Ctrl := TPickerModalController.Create;
  Dlg := TPalettePickerForm.CreateNew(Application);
  try
    Ctrl.Frm := Dlg;
    Ctrl.TipoModulo := UpperCase(ATipoModulo);

    Dlg.FTitulo := ATituloDlg;
    Dlg.FSubtitulo := SubLimpo;
    if Ctrl.TipoModulo = 'HINO' then
      Dlg.FIcon := wikMusic
    else if Ctrl.TipoModulo = 'MENSAGEM' then
      Dlg.FIcon := wikBookOpen
    else if Ctrl.TipoModulo = 'DESTAQUE' then
      Dlg.FIcon := wikClipboardStar
    else
      Dlg.FIcon := wikFilm;

    Dlg.Caption := ATituloDlg;
    Dlg.Width := 720;
    Dlg.Height := 536;
    Dlg.FHeaderHeight := 58;
    Dlg.FFooterHeight := 58;
    Dlg.FSearchRect := Rect(18, 72, Dlg.Width - 18, 114);
    Dlg.FListRect := Rect(18, 124, Dlg.Width - 18, Dlg.Height - Dlg.FFooterHeight - 14);
    Dlg.FSearchFocused := True;

    Edt := TDarkPaletteEdit.Create(Dlg);
    Edt.Parent := Dlg;
    Edt.SetBounds(Dlg.FSearchRect.Left + 36, Dlg.FSearchRect.Top + 12,
      (Dlg.FSearchRect.Right - Dlg.FSearchRect.Left) - 110, 18);
    Edt.Placeholder := SubLimpo + '...';
    Edt.TabOrder := 0;
    Edt.OnChange := Ctrl.OnFiltroChange;
    Edt.OnKeyDown := Ctrl.OnEdtKeyDown;
    Edt.OnEnter := Dlg.EdtEnterHandler;
    Edt.OnExit := Dlg.EdtExitHandler;
    Dlg.FEdt := Edt;

    Lb := TDarkPaletteListBox.Create(Dlg);
    Lb.Parent := Dlg;
    Lb.SetBounds(Dlg.FListRect.Left + 6, Dlg.FListRect.Top + 5,
      (Dlg.FListRect.Right - Dlg.FListRect.Left) - 12,
      (Dlg.FListRect.Bottom - Dlg.FListRect.Top) - 10);
    Lb.BorderStyle := bsNone;
    Lb.Ctl3D := False;
    Lb.ParentCtl3D := False;
    Lb.ParentColor := False;
    Lb.Color := CLR_PAL_BG;
    Lb.DoubleBuffered := True;
    Lb.Style := lbOwnerDrawFixed;
    Lb.ItemHeight := 48;
    Lb.TabOrder := 1;
    Lb.OnClick := Ctrl.OnListaClick;
    Lb.OnDblClick := Ctrl.OnListaDblClick;
    Lb.OnKeyDown := Ctrl.OnListaKeyDown;
    Lb.OnDrawItem := Ctrl.OnListaDrawItem;
    Dlg.FLb := Lb;

    BtnOk := TWebButton.Create(Dlg);
    BtnOk.Parent := Dlg;
    BtnOk.SetBounds(Dlg.Width - 18 - 128, Dlg.Height - Dlg.FFooterHeight + 12, 128, 34);
    BtnOk.Caption := 'Adicionar';
    BtnOk.ButtonStyle := wbsSky;
    BtnOk.CornerRadius := 8;
    BtnOk.IconKind := wikPlusCircle;
    BtnOk.Default := True;
    BtnOk.ModalResult := mrOk;
    BtnOk.TabOrder := 2;

    BtnCan := TWebButton.Create(Dlg);
    BtnCan.Parent := Dlg;
    BtnCan.SetBounds(BtnOk.Left - 10 - 104, Dlg.Height - Dlg.FFooterHeight + 12, 104, 34);
    BtnCan.Caption := 'Cancelar';
    BtnCan.ButtonStyle := wbsDarkSlate;
    BtnCan.CornerRadius := 8;
    BtnCan.IconKind := wikNone;
    BtnCan.Cancel := True;
    BtnCan.ModalResult := mrCancel;
    BtnCan.TabOrder := 3;

    LblSt := TLabel.Create(Dlg);
    LblSt.Parent := Dlg;
    LblSt.SetBounds(18, Dlg.Height - Dlg.FFooterHeight + 21, BtnCan.Left - 28, 16);
    LblSt.AutoSize := False;
    LblSt.Transparent := True;
    LblSt.Font.Name := ObterNomeFonte;
    LblSt.Font.Size := 8;
    LblSt.Font.Color := CLR_PAL_TXT_MUTED;

    Ctrl.EdtFiltro := Edt;
    Ctrl.LbLista := Lb;
    Ctrl.LblStatus := LblSt;
    Ctrl.BtnOk := BtnOk;
    Ctrl.PopularLista('');

    if (Dlg.ShowModal = mrOk) and (Lb.ItemIndex >= 0) then
    begin
      Idx := Integer(Lb.Items.Objects[Lb.ItemIndex]);
      if (Idx >= 0) and (Idx < Length(Ctrl.FRegistros)) then
      begin
        ARetId := Ctrl.FRegistros[Idx].Id;
        ARetTitulo := Ctrl.FRegistros[Idx].Titulo;
        ARetSub := Ctrl.FRegistros[Idx].Subtitulo;
        ARetChave := Ctrl.FRegistros[Idx].Chave;
        Result := True;
      end;
    end;
  finally
    Dlg.Free;
    Ctrl.Free;
  end;
end;

procedure TFormAgendaCulto.ExecutarItem(const AItem: TAgendaCultoItem; AProjetarAgora: Boolean);
var
  Frm: TForm;
  Pres: TFormApresentadorHino;
  qr: TIB_Query;
  Num, Tit, Aut, Pas, Cam, LetraTxt, ChaveLimpa: string;
  Cfg: THinoConfigGeral;
  NovoId: Integer;
begin
  if AItem.TipoModulo = 'HINO' then
  begin
    if (dmDados <> nil) and dmDados.cnMestre.Connected then
    begin
      qr := TIB_Query.Create(nil);
      try
        qr.IB_Connection := dmDados.cnMestre;
        qr.IB_Transaction := dmDados.IB_Transaction1;
        if AItem.RefId > 0 then
        begin
          qr.SQL.Text := 'SELECT FIRST 1 ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE ID_HINO = :ID';
          qr.ParamByName('ID').AsInteger := AItem.RefId;
        end
        else
        begin
          qr.SQL.Text := 'SELECT FIRST 1 ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(:CAM)';
          qr.ParamByName('CAM').AsString := AItem.RefChave;
        end;
        qr.Open;
        if not qr.IsEmpty then
        begin
          NovoId := qr.FieldByName('ID_HINO').AsInteger;
          Num := Trim(qr.FieldByName('NUMERO').AsString);
          Tit := Trim(qr.FieldByName('TITULO').AsString);
          Aut := Trim(qr.FieldByName('AUTOR').AsString);
          Pas := Trim(qr.FieldByName('PASTA').AsString);
          Cam := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
          LetraTxt := qr.FieldByName('LETRA_TEXTO').AsString;
          qr.Close;
          Cfg := LerConfigApresentacaoHinos;
          if Cfg.UsarApresentadorNativo then
          begin
            Pres := AbrirApresentadorHinoEmAba(NovoId, Cam, Num, Tit, Aut, Pas, LetraTxt);
            if AProjetarAgora and (Pres <> nil) then
              Pres.MiniplayerIrParaSlide(Pres.SelSlideIdx, True);
            Exit;
          end
          else
          begin
            if dmDados.AbrirArquivoPowerPoint(Cam) then
              RegistrarHistoricoCulto('HINO', 'ABRIU_PPT_HINO',
                Trim(Num + ' - ' + Tit),
                'Via Agenda | PowerPoint Externo | ' + Pas,
                LetraTxt, NovoId, Cam);
            Exit;
          end;
        end;
      finally
        qr.Free;
      end;
    end;
    GerenciadorAbas.AbrirAba(TFormHinos, 'Letras de Hinos', Frm);
  end
  else if AItem.TipoModulo = 'BIBLIA' then
  begin
    GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
    if Frm is TFormBibliaMens then
      TFormBibliaMens(Frm).AbrirReferenciaBiblia(AItem.RefChave, AProjetarAgora);
  end
  else if AItem.TipoModulo = 'MENSAGEM' then
  begin
    GerenciadorAbas.AbrirAba(TFormBibliaMens, 'B'#237'blia & Mensagens', Frm);
    if Frm is TFormBibliaMens then
    begin
      if UpperCase(Copy(AItem.RefChave, 1, 7)) = 'ESTUDO:' then
        TFormBibliaMens(Frm).AbrirEstudoNaFila(AItem.RefId, AProjetarAgora)
      else
      begin
        ChaveLimpa := AItem.RefChave;
        if Pos(':', ChaveLimpa) > 0 then
          ChaveLimpa := Copy(ChaveLimpa, Pos(':', ChaveLimpa) + 1, MaxInt);
        TFormBibliaMens(Frm).AbrirMensagemWmbPorID(AItem.RefId, StrToIntDef(Trim(ChaveLimpa), 1), AProjetarAgora);
      end;
    end;
  end
  else if AItem.TipoModulo = 'DESTAQUE' then
  begin
    if AItem.RefId > 0 then
    begin
      GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque,
        'Destaque: ' + AItem.Titulo, 'DESTAQUE_' + IntToStr(AItem.RefId), Frm);
      if Frm is TFormCadDestaque then
      begin
        if TFormCadDestaque(Frm).IdDestaque <> AItem.RefId then
        begin
          if (TFormCadDestaque(Frm).IdDestaque > 0) and (not Frm.CloseQuery) then
            Exit;
          TFormCadDestaque(Frm).CarregarDestaque(AItem.RefId);
        end;
        if AProjetarAgora then
          TFormCadDestaque(Frm).ProjetarLowerThirdOvl3;
      end;
    end
    else
      GerenciadorAbas.AbrirAba(TFormDestaques, 'Destaques do Culto', Frm);
  end
  else if AItem.TipoModulo = 'MATERIA' then
  begin
    GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
    if (Frm is TFormMaterias) and (AItem.RefId > 0) then
    begin
      if AProjetarAgora then
        TFormMaterias(Frm).ProjetarMateriaPorIDRemoto(AItem.RefId, False, '', 0)
      else
        TFormMaterias(Frm).SelecionarMateriaPorID(AItem.RefId);
    end;
  end
  else if AItem.TipoModulo = 'IMAGEM' then
  begin
    GerenciadorAbas.AbrirAba(TFormVisualizadorImagens, 'Visualizador de Imagens', Frm);
    if (Frm is TFormVisualizadorImagens) and (AItem.RefChave <> '') and FileExists(AItem.RefChave) then
      TFormVisualizadorImagens(Frm).AbrirImagemExterna(AItem.RefChave, AProjetarAgora);
  end;
end;

procedure TFormAgendaCulto.lbAgendaDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Item: TAgendaCultoItem;
  BgCol, BadgeBg, BadgeFg, TxtCol, SubCol: TColor;
  BadgeR, TxtR, SubR: TRect;
  OrdStr, BadgeTxt, SubLine: string;
begin
  if (Index < 0) or (Index >= Length(FItens)) then Exit;
  Item := FItens[Index];
  C := lbAgenda.Canvas;

  if odSelected in State then
    BgCol := RGB(239, 246, 255)
  else if Item.Concluido then
    BgCol := RGB(248, 250, 252)
  else
    BgCol := clWhite;

  C.Brush.Style := bsSolid;
  C.Brush.Color := BgCol;
  C.FillRect(Rect);

  C.Pen.Color := RGB(226, 232, 240);
  C.MoveTo(Rect.Left + 8, Rect.Bottom - 1);
  C.LineTo(Rect.Right - 8, Rect.Bottom - 1);

  if Item.Concluido then
  begin
    BadgeBg := RGB(226, 232, 240); BadgeFg := RGB(71, 85, 105);
    BadgeTxt := 'FEITO';
  end
  else if Item.TipoModulo = 'HINO' then
  begin
    BadgeBg := RGB(219, 234, 254); BadgeFg := RGB(29, 78, 216);
    BadgeTxt := 'HINO';
  end
  else if Item.TipoModulo = 'BIBLIA' then
  begin
    BadgeBg := RGB(220, 252, 231); BadgeFg := RGB(22, 101, 52);
    BadgeTxt := 'B'#205'BLIA';
  end
  else if Item.TipoModulo = 'MENSAGEM' then
  begin
    BadgeBg := RGB(254, 243, 199); BadgeFg := RGB(146, 64, 14);
    BadgeTxt := 'WMB';
  end
  else if Item.TipoModulo = 'DESTAQUE' then
  begin
    BadgeBg := RGB(204, 251, 241); BadgeFg := RGB(15, 118, 110);
    BadgeTxt := 'DESTAQUE';
  end
  else
  begin
    BadgeBg := RGB(237, 233, 254); BadgeFg := RGB(109, 40, 217);
    BadgeTxt := 'M'#205'DIA';
  end;

  { Numero de ordem }
  OrdStr := Format('#%.2d', [Index + 1]);
  C.Brush.Style := bsClear;
  C.Font.Name := 'Inter';
  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(100, 116, 139);
  TxtR := Classes.Rect(Rect.Left + 10, Rect.Top + 6, Rect.Left + 44, Rect.Bottom - 6);
  DrawText(C.Handle, PChar(OrdStr), -1, TxtR, DT_LEFT or DT_VCENTER or DT_SINGLELINE);

  { Badge modulo }
  BadgeR := Classes.Rect(Rect.Left + 48, Rect.Top + 14, Rect.Left + 128, Rect.Bottom - 14);
  C.Brush.Style := bsSolid;
  C.Brush.Color := BadgeBg;
  C.Pen.Color := BadgeBg;
  C.RoundRect(BadgeR.Left, BadgeR.Top, BadgeR.Right, BadgeR.Bottom, 6, 6);
  C.Brush.Style := bsClear;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := BadgeFg;
  DrawText(C.Handle, PChar(BadgeTxt), -1, BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  if Item.Concluido then
  begin
    TxtCol := RGB(148, 163, 184);
    SubCol := RGB(148, 163, 184);
  end
  else
  begin
    TxtCol := RGB(15, 23, 42);
    SubCol := RGB(100, 116, 139);
  end;

  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  C.Font.Color := TxtCol;

  // Pills de Timeline (Duracao + Horario Previsto) e Alerta de Arquivo Ausente na direita
  OrdStr := FormatarDuracaoCurtaSeg(Item.DuracaoSeg) + '  '#149'  ' + Item.HoraPrevistaStr;
  C.Font.Size := 8;
  BadgeR := Classes.Rect(Rect.Right - Max(106, C.TextWidth(OrdStr) + 18) - 12,
    Rect.Top + 14, Rect.Right - 12, Rect.Bottom - 14);
  if Item.Concluido then
  begin
    C.Brush.Color := RGB(241, 245, 249);
    C.Pen.Color := RGB(226, 232, 240);
    BadgeFg := RGB(148, 163, 184);
  end
  else
  begin
    C.Brush.Color := RGB(240, 249, 255);
    C.Pen.Color := RGB(186, 230, 253);
    BadgeFg := RGB(3, 105, 161);
  end;
  C.Brush.Style := bsSolid;
  C.RoundRect(BadgeR.Left, BadgeR.Top, BadgeR.Right, BadgeR.Bottom, 6, 6);
  C.Brush.Style := bsClear;
  C.Font.Color := BadgeFg;
  DrawText(C.Handle, PChar(OrdStr), -1, BadgeR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  if not Item.ArquivoIntegro then
  begin
    BadgeTxt := 'ARQ AUSENTE';
    SubR := Classes.Rect(BadgeR.Left - 96, Rect.Top + 14, BadgeR.Left - 6, Rect.Bottom - 14);
    C.Brush.Style := bsSolid;
    C.Brush.Color := RGB(254, 226, 226);
    C.Pen.Color := RGB(248, 113, 113);
    C.RoundRect(SubR.Left, SubR.Top, SubR.Right, SubR.Bottom, 6, 6);
    C.Brush.Style := bsClear;
    C.Font.Color := RGB(185, 28, 28);
    DrawText(C.Handle, PChar(BadgeTxt), -1, SubR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    BadgeR.Left := SubR.Left;
  end;

  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  C.Font.Color := TxtCol;
  TxtR := Classes.Rect(Rect.Left + 140, Rect.Top + 7, Max(Rect.Left + 180, BadgeR.Left - 10), Rect.Top + 27);
  DrawText(C.Handle, PChar(Item.Titulo), -1, TxtR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  SubLine := Item.Subtitulo;
  if Item.Observacao <> '' then
  begin
    if SubLine <> '' then SubLine := SubLine + '  |  Obs: ' + Item.Observacao
    else SubLine := 'Obs: ' + Item.Observacao;
  end;
  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := SubCol;
  SubR := Classes.Rect(Rect.Left + 140, Rect.Top + 27, Max(Rect.Left + 180, BadgeR.Left - 10), Rect.Bottom - 6);
  DrawText(C.Handle, PChar(SubLine), -1, SubR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormAgendaCulto.btnAddHinoClick(Sender: TObject);
var
  Id: Integer;
  Tit, Sub, Chv: string;
  NovoId: Integer;
begin
  if EscolherRegistroTabela('Adicionar Hino '#224' Agenda',
     'Digite para filtrar por n'#250'mero, t'#237'tulo, letra, autor ou hin'#225'rio:', 'HINO',
     Id, Tit, Sub, Chv) then
  begin
    NovoId := AgendaAdicionarItem('HINO', Tit, Sub, Id, Chv);
    CarregarLista(NovoId);
  end;
end;

procedure TFormAgendaCulto.btnAddBibliaClick(Sender: TObject);
var
  RefStr: string;
  NovoId: Integer;
begin
  RefStr := 'Jo'#227'o 3:16';
  if WebInputQuery('Adicionar Passagem B'#237'blica',
     'Informe a refer'#234'ncia (ex: Jo'#227'o 3:16, Salmos 23:1, Apocalipse 10:7):',
     RefStr, wikBookOpen, 'Adicionar', '', 'Ex: Jo'#227'o 3:16') then
  begin
    RefStr := Trim(RefStr);
    if RefStr = '' then Exit;
    NovoId := AgendaAdicionarItem('BIBLIA', RefStr, 'B'#237'blia Sagrada (ARC)', 0, RefStr);
    CarregarLista(NovoId);
  end;
end;

procedure TFormAgendaCulto.btnAddMensagemClick(Sender: TObject);
var
  Id: Integer;
  Tit, Sub, Chv, ParStr: string;
  NovoId, ParNum: Integer;
begin
  if EscolherRegistroTabela('Adicionar Mensagem WMB '#224' Agenda',
     'Filtrar por t'#237'tulo, c'#243'digo ou data:', 'MENSAGEM',
     Id, Tit, Sub, Chv) then
  begin
    ParStr := '1';
    if WebInputQuery('Par'#225'grafo Inicial (Opcional)',
       'Par'#225'grafo ('#167') para focar:',
       ParStr, wikDocText, 'Aplicar', '', 'Ex: 1, 15, 42') then
      ParNum := StrToIntDef(Trim(ParStr), 1)
    else
      ParNum := 1;
    NovoId := AgendaAdicionarItem('MENSAGEM', Tit, Sub + ' ('#167 + IntToStr(Max(1, ParNum)) + ')',
      Id, IntToStr(Max(1, ParNum)));
    CarregarLista(NovoId);
  end;
end;

procedure TFormAgendaCulto.btnAddDestaqueClick(Sender: TObject);
var
  Id: Integer;
  Tit, Sub, Chv: string;
  NovoId: Integer;
begin
  if EscolherRegistroTabela('Adicionar Destaque '#224' Agenda',
     'Filtrar por t'#237'tulo ou pregador:', 'DESTAQUE',
     Id, Tit, Sub, Chv) then
  begin
    NovoId := AgendaAdicionarItem('DESTAQUE', Tit, Sub, Id, Chv);
    CarregarLista(NovoId);
  end;
end;

procedure TFormAgendaCulto.btnAddMateriaClick(Sender: TObject);
var
  Id: Integer;
  Tit, Sub, Chv: string;
  NovoId: Integer;
begin
  if EscolherRegistroTabela('Adicionar Mat'#233'ria / M'#237'dia '#224' Agenda',
     'Filtrar por t'#237'tulo ou tipo de m'#237'dia:', 'MATERIA',
     Id, Tit, Sub, Chv) then
  begin
    NovoId := AgendaAdicionarItem('MATERIA', Tit, Sub, Id, Chv);
    CarregarLista(NovoId);
  end;
end;

procedure TFormAgendaCulto.lbAgendaClick(Sender: TObject);
begin
  AtualizarEstadoBotoes;
end;

procedure TFormAgendaCulto.lbAgendaDblClick(Sender: TObject);
begin
  btnAbrirItemClick(nil);
end;

procedure TFormAgendaCulto.btnAbrirItemClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if ObterItemSelecionado(Item) then
    ExecutarItem(Item, False);
end;

procedure TFormAgendaCulto.btnProjetarItemClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if ObterItemSelecionado(Item) then
    ExecutarItem(Item, True);
end;

procedure TFormAgendaCulto.btnProximoItemClick(Sender: TObject);
var
  Item, Prox: TAgendaCultoItem;
  I, NextIdx: Integer;
begin
  if ObterItemSelecionado(Item) then
  begin
    AgendaAlternarConcluido(Item.IdAgenda, 1);
    NextIdx := -1;
    for I := lbAgenda.ItemIndex + 1 to High(FItens) do
      if not FItens[I].Concluido then
      begin
        NextIdx := FItens[I].IdAgenda;
        Prox := FItens[I];
        Break;
      end;
    CarregarLista(NextIdx);
    if NextIdx > 0 then
      ExecutarItem(Prox, False);
  end
  else if Length(FItens) > 0 then
  begin
    CarregarLista(FItens[0].IdAgenda);
    if ObterItemSelecionado(Item) then
      ExecutarItem(Item, False);
  end;
end;

procedure TFormAgendaCulto.btnSubirClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if ObterItemSelecionado(Item) and AgendaMoverItem(Item.IdAgenda, -1) then
    CarregarLista(Item.IdAgenda);
end;

procedure TFormAgendaCulto.btnDescerClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if ObterItemSelecionado(Item) and AgendaMoverItem(Item.IdAgenda, 1) then
    CarregarLista(Item.IdAgenda);
end;

procedure TFormAgendaCulto.btnAlternarConcluidoClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if ObterItemSelecionado(Item) and AgendaAlternarConcluido(Item.IdAgenda, -1) then
    CarregarLista(Item.IdAgenda);
end;

procedure TFormAgendaCulto.btnEditarObsClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
  Obs: string;
begin
  if not ObterItemSelecionado(Item) then Exit;
  Obs := Item.Observacao;
  if WebInputQuery('Observa'#231#227'o do Item',
     'Nota operacional para este item:',
     Obs, wikNotePen, 'Salvar', '', 'Digite uma observa'#231#227'o ou instru'#231#227'o...') then
  begin
    if AgendaAtualizarObs(Item.IdAgenda, Obs) then
      CarregarLista(Item.IdAgenda);
  end;
end;

procedure TFormAgendaCulto.btnRemoverItemClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
begin
  if not ObterItemSelecionado(Item) then Exit;
  if AgendaRemoverItem(Item.IdAgenda) then
    CarregarLista(0);
end;

procedure TFormAgendaCulto.btnLimparConcluidosClick(Sender: TObject);
begin
  if WebConfirmar('Limpar Conclu'#237'dos',
     'Remover todos os itens j'#225' marcados como FEITO da agenda?',
     'Limpar', 'Cancelar', wdkConfirm) then
  begin
    AgendaLimparConcluidos;
    CarregarLista(0);
  end;
end;

function SanitizarCampoLupack(const S: string): string;
begin
  Result := StringReplace(S, #9, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := Trim(Result);
end;

function ExtrairColunaTsvLupack(const ALinha: string; ACol0: Integer): string;
var
  CurCol, P: Integer;
  Rem: string;
begin
  Result := '';
  Rem := ALinha;
  CurCol := 0;
  while True do
  begin
    P := Pos(#9, Rem);
    if P = 0 then
    begin
      if CurCol = ACol0 then
        Result := Rem;
      Exit;
    end;
    if CurCol = ACol0 then
    begin
      Result := Copy(Rem, 1, P - 1);
      Exit;
    end;
    Delete(Rem, 1, P);
    Inc(CurCol);
  end;
end;

procedure TFormAgendaCulto.btnPreFlightClick(Sender: TObject);
var
  TudoOk: Boolean;
  Rel: string;
begin
  CarregarLista(0);
  ExecutarPreFlightCultoReport(FItens, TudoOk, Rel);
  if TudoOk then
    WebSucesso(Rel, 'Pre-Flight Check do Culto: PRONTO PARA O AR')
  else
    WebAlerta(Rel, 'Pre-Flight Check: Aten'#231#227'o Antes do Culto', wdkWarning);
end;

procedure TFormAgendaCulto.btnEditarDuracaoClick(Sender: TObject);
var
  Item: TAgendaCultoItem;
  MinStr: string;
  MinVal: Double;
  SegNovo: Integer;
begin
  if not ObterItemSelecionado(Item) then Exit;
  MinStr := IntToStr(Max(1, (Item.DuracaoSeg + 30) div 60));
  if WebInputQuery('Dura'#231#227'o Estimada na Timeline',
     'Informe a dura'#231#227'o estimada em minutos para "' + Item.Titulo + '":',
     MinStr, wikCalendar, 'Salvar', '', 'Ex: 4, 5, 35') then
  begin
    MinStr := StringReplace(Trim(MinStr), '.', DecimalSeparator, [rfReplaceAll]);
    MinStr := StringReplace(MinStr, ',', DecimalSeparator, [rfReplaceAll]);
    MinVal := StrToFloatDef(MinStr, 0);
    if MinVal > 0 then
    begin
      SegNovo := EnsureRange(Round(MinVal * 60), 15, 14400);
      if AgendaAtualizarDuracao(Item.IdAgenda, SegNovo) then
        CarregarLista(Item.IdAgenda);
    end;
  end;
end;

procedure TFormAgendaCulto.btnExportLupackClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  Zip: TZipBuilderNativo;
  Man: TStringList;
  I, BundledCount: Integer;
  PhysPath, BundleEntry, SafeFileName: string;
  SR: TSearchRec;
begin
  if Length(FItens) = 0 then
  begin
    WebAlerta('Adicione itens '#224' agenda antes de exportar um pacote .lupack.', 'Agenda Vazia', wdkInfo);
    Exit;
  end;

  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := 'Exportar Pacote Port'#225'til de Culto (.lupack)';
    Dlg.Filter := 'Pacote de Culto Letras Utility (*.lupack)|*.lupack';
    Dlg.DefaultExt := 'lupack';
    Dlg.FileName := 'Agenda_Culto_' + FormatDateTime('yyyy_mm_dd_hhnn', Now) + '.lupack';
    if not Dlg.Execute then Exit;

    Zip := TZipBuilderNativo.Create;
    Man := TStringList.Create;
    try
      Man.Add('#LUPACK_V1' + #9 + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now));
      BundledCount := 0;
      for I := 0 to High(FItens) do
      begin
        BundleEntry := '';
        if ResolverCaminhoFisicoAgendaItem(FItens[I], PhysPath) and
           (PhysPath <> '') and FileExists(PhysPath) then
        begin
          if FindFirst(PhysPath, faAnyFile, SR) = 0 then
          begin
            try
              // Embute .pptx, imagens e midias ate 120 MB
              if (SR.Size >= 0) and (SR.Size <= 125829120) then
              begin
                SafeFileName := Format('files/item_%.3d_%s', [I + 1, ExtractFileName(PhysPath)]);
                if Zip.DefinirDeArquivoDisco(SafeFileName, PhysPath) then
                begin
                  BundleEntry := SafeFileName;
                  Inc(BundledCount);
                end;
              end;
            finally
              SysUtils.FindClose(SR);
            end;
          end;
        end;

        Man.Add(
          IntToStr(I + 1) + #9 +
          SanitizarCampoLupack(FItens[I].TipoModulo) + #9 +
          SanitizarCampoLupack(FItens[I].Titulo) + #9 +
          SanitizarCampoLupack(FItens[I].Subtitulo) + #9 +
          IntToStr(FItens[I].RefId) + #9 +
          SanitizarCampoLupack(FItens[I].RefChave) + #9 +
          IntToStr(Max(30, FItens[I].DuracaoSeg)) + #9 +
          SanitizarCampoLupack(FItens[I].Observacao) + #9 +
          SanitizarCampoLupack(BundleEntry)
        );
      end;

      Zip.DefinirTextoAnsiComoUTF8('manifest.tsv', Man.Text);
      if Zip.SalvarEmArquivo(Dlg.FileName) then
        WebSucesso(Format('Pacote port'#225'til salvo com %d iten(s) e %d arquivo(s) embutido(s):'#13#10'%s',
          [Length(FItens), BundledCount, Dlg.FileName]), 'Pacote .lupack Exportado')
      else
        WebErro('Falha ao gravar arquivo .lupack em disco.');
    finally
      Man.Free;
      Zip.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TFormAgendaCulto.btnImportLupackClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  Zip: TZipBuilderNativo;
  ManTxt, Lin, Tipo, Tit, Sub, Chv, Obs, BundleEntry, DestDir, DestFile: string;
  AutExt, LetraExt, DummyErr: string;
  SL: TStringList;
  I, RefId, DurSeg, ImpCount, LastId: Integer;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Importar Pacote Port'#225'til de Culto (.lupack)';
    Dlg.Filter := 'Pacote de Culto Letras Utility (*.lupack)|*.lupack';
    if not Dlg.Execute then Exit;

    Zip := TZipBuilderNativo.Create;
    SL := TStringList.Create;
    try
      if (not Zip.CarregarDeArquivo(Dlg.FileName)) or
         (not Zip.ExtrairTextoUTF8('manifest.tsv', ManTxt)) then
      begin
        WebErro('O arquivo selecionado n'#227'o '#233' um pacote .lupack v'#225'lido.');
        Exit;
      end;

      SL.Text := ManTxt;
      if (SL.Count = 0) or (Pos('#LUPACK_V1', SL[0]) <> 1) then
      begin
        WebErro('Cabe'#231'alho #LUPACK_V1 n'#227'o encontrado no manifesto do pacote.');
        Exit;
      end;

      DestDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
        'DATA\LUPACK_IMPORT\' + FormatDateTime('yyyymmdd_hhnnss', Now);
      ImpCount := 0;
      LastId := 0;

      for I := 1 to SL.Count - 1 do
      begin
        Lin := Trim(SL[I]);
        if Lin = '' then Continue;
        Tipo := UpperCase(Trim(ExtrairColunaTsvLupack(Lin, 1)));
        Tit := Trim(ExtrairColunaTsvLupack(Lin, 2));
        Sub := Trim(ExtrairColunaTsvLupack(Lin, 3));
        RefId := StrToIntDef(Trim(ExtrairColunaTsvLupack(Lin, 4)), 0);
        Chv := Trim(ExtrairColunaTsvLupack(Lin, 5));
        DurSeg := StrToIntDef(Trim(ExtrairColunaTsvLupack(Lin, 6)), 240);
        Obs := Trim(ExtrairColunaTsvLupack(Lin, 7));
        BundleEntry := Trim(ExtrairColunaTsvLupack(Lin, 8));

        if (BundleEntry <> '') and Zip.ContemEntrada(BundleEntry) then
        begin
          // Se o caminho original nao existir nesta maquina, extrai do pacote .lupack
          if (Chv = '') or (not FileExists(ExpandirCaminhoAgenda(Chv, udmDados.G_CaminhoHinos))) then
          begin
            ForceDirectories(DestDir);
            DestFile := DestDir + '\' + ExtractFileName(StringReplace(BundleEntry, '/', '\', [rfReplaceAll]));
            if Zip.ExtrairParaArquivo(BundleEntry, DestFile) then
            begin
              Chv := DestFile;
              if Tipo = 'HINO' then
              begin
                AutExt := '';
                LetraExt := '';
                ExtrairAutorELetraDePptxNativo(DestFile, AutExt, LetraExt);
                dmDados.RegistrarHinoNoBanco(Tit, AutExt, LetraExt, DestFile, DummyErr);
                RefId := 0;
              end;
            end;
          end;
        end;

        if Tit <> '' then
        begin
          LastId := AgendaAdicionarItem(Tipo, Tit, Sub, RefId, Chv, Obs, DurSeg);
          if LastId > 0 then
            Inc(ImpCount);
        end;
      end;

      CarregarLista(LastId);
      WebSucesso(Format('%d iten(s) importado(s) com sucesso para a Agenda do Culto!', [ImpCount]),
        'Pacote .lupack Importado');
    finally
      SL.Free;
      Zip.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TFormAgendaCulto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ActiveControl = lbAgenda) then
  begin
    Key := 0;
    btnAbrirItemClick(nil);
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    btnProjetarItemClick(nil);
  end
  else if Key = VK_F7 then
  begin
    Key := 0;
    btnPreFlightClick(nil);
  end
  else if Key = VK_F9 then
  begin
    Key := 0;
    btnProximoItemClick(nil);
  end;
end;

end.
