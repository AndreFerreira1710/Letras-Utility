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
    procedure AplicarEstilos;
    procedure AjustarLayout;
    procedure CarregarLista(ASelecionarId: Integer = 0);
    procedure AtualizarEstadoBotoes;
    function ObterItemSelecionado(out AItem: TAgendaCultoItem): Boolean;
    procedure ExecutarItem(const AItem: TAgendaCultoItem; AProjetarAgora: Boolean);
    function EscolherRegistroTabela(const ATituloDlg, APlaceholder, ATipoModulo: string;
      out ARetId: Integer; out ARetTitulo, ARetSub, ARetChave: string): Boolean;
  public
    procedure Recarregar;
  end;

var
  FormAgendaCulto: TFormAgendaCulto;

function AgendaAdicionarItem(const ATipoModulo, ATitulo, ASubtitulo: string;
  ARefId: Integer; const ARetChave: string; const AObs: string = ''): Integer;
procedure AgendaListarItens(out AItens: TAgendaCultoArray);
function AgendaMoverItem(AIdAgenda, ADelta: Integer): Boolean;
function AgendaAlternarConcluido(AIdAgenda: Integer; AForcarValor: Integer = -1): Boolean;
function AgendaAtualizarObs(AIdAgenda: Integer; const AObs: string): Boolean;
function AgendaRemoverItem(AIdAgenda: Integer): Boolean;
function AgendaLimparConcluidos: Integer;

implementation

uses
  udmDados, uAtualizaRelease, uAbas, uWebDialog, uTextoUtils,
  uFormHinos, uHinoSlideEngine, uFormApresentadorHino, uFormBibliaMens,
  uFormDestaques, uFormCadDestaque, uFormMaterias;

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
      'OBSERVACAO VARCHAR(250), CONCLUIDO CHAR(1) DEFAULT ''N'', ' +
      'DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP', DummyErr);
    LimparCacheTabelaExiste;
  end;
end;

function AgendaAdicionarItem(const ATipoModulo, ATitulo, ASubtitulo: string;
  ARefId: Integer; const ARetChave: string; const AObs: string): Integer;
var
  qr: TIB_Query;
  MaxOrd, NovoId: Integer;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  GarantirTabelaAgenda;

  NovoId := dmDados.ObterProximoID('GEN_AGENDA_CULTO_ID');
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT COALESCE(MAX(ORDEM), 0) AS MAX_ORD FROM AGENDA_CULTO';
    qr.Open;
    MaxOrd := qr.FieldByName('MAX_ORD').AsInteger;
    qr.Close;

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
    qr.ExecSQL;

    if dmDados.IB_Transaction1.InTransaction then
      dmDados.IB_Transaction1.CommitRetaining;
    Result := NovoId;
  finally
    qr.Free;
  end;
end;

procedure AgendaListarItens(out AItens: TAgendaCultoArray);
var
  qr: TIB_Query;
  N: Integer;
begin
  SetLength(AItens, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  if not TabelaExiste('AGENDA_CULTO') then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, REF_ID, REF_CHAVE, ' +
      '  OBSERVACAO, CONCLUIDO ' +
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
      AItens[N].Concluido := (UpperCase(Trim(qr.FieldByName('CONCLUIDO').AsString)) = 'S');
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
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
    end;
  finally
    qr.Free;
  end;
end;

{ Picker modal reutilizavel para Hinos, Mensagens WMB, Destaques e Materias }
type
  TPickerRegItem = class
  public
    Id: Integer;
    Titulo: string;
    Subtitulo: string;
    Chave: string;
  end;

  TPickerModalController = class
  public
    Frm: TForm;
    EdtFiltro: TEdit;
    LbLista: TListBox;
    TipoModulo: string;
    procedure PopularLista(const ATermo: string);
    procedure OnFiltroChange(Sender: TObject);
    procedure OnListaDblClick(Sender: TObject);
    procedure OnEdtKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

procedure TPickerModalController.PopularLista(const ATermo: string);
var
  I: Integer;
  qr: TIB_Query;
  TermoNorm, Tit, Sub, Chv, SQLTxt: string;
  Item: TPickerRegItem;
begin
  if LbLista = nil then Exit;
  for I := 0 to LbLista.Items.Count - 1 do
    LbLista.Items.Objects[I].Free;
  LbLista.Items.Clear;

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  TermoNorm := UpperCase(RemoverAcentos(Trim(ATermo)));

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;

    if TipoModulo = 'HINO' then
      SQLTxt := 'SELECT FIRST 250 ID_HINO AS RID, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO FROM HINOS ORDER BY TITULO'
    else if TipoModulo = 'MENSAGEM' then
      SQLTxt := 'SELECT FIRST 250 ID_MENSAGEM AS RID, CODIGO, TITULO, DATA_FORMATADA, LOCAL_SERMAO FROM WMB_MENSAGENS ORDER BY ANO, CODIGO'
    else if TipoModulo = 'DESTAQUE' then
      SQLTxt := 'SELECT FIRST 250 ID_DESTAQUE AS RID, TITULO, PREGADOR, DATA_MODIFICACAO FROM DESTAQUES ORDER BY ID_DESTAQUE DESC'
    else
      SQLTxt := 'SELECT FIRST 250 ID_MATERIA AS RID, TITULO, TIPO, CAMINHO_ARQUIVO FROM MATERIAS ORDER BY ORDEM, ID_MATERIA';

    qr.SQL.Text := SQLTxt;
    qr.Open;
    while not qr.Eof do
    begin
      if TipoModulo = 'HINO' then
      begin
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := Trim(qr.FieldByName('PASTA').AsString);
        if Trim(qr.FieldByName('AUTOR').AsString) <> '' then
          Sub := Sub + ' - ' + Trim(qr.FieldByName('AUTOR').AsString);
        Chv := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
      end
      else if TipoModulo = 'MENSAGEM' then
      begin
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := Trim(qr.FieldByName('CODIGO').AsString) + ' - ' +
               Trim(qr.FieldByName('DATA_FORMATADA').AsString);
        Chv := '1';
      end
      else if TipoModulo = 'DESTAQUE' then
      begin
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := Trim(qr.FieldByName('PREGADOR').AsString);
        Chv := '';
      end
      else
      begin
        Tit := Trim(qr.FieldByName('TITULO').AsString);
        Sub := UpperCase(Trim(qr.FieldByName('TIPO').AsString));
        Chv := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
      end;

      if (TermoNorm = '') or
         (Pos(TermoNorm, UpperCase(RemoverAcentos(Tit + ' ' + Sub))) > 0) then
      begin
        Item := TPickerRegItem.Create;
        Item.Id := qr.FieldByName('RID').AsInteger;
        Item.Titulo := Tit;
        Item.Subtitulo := Sub;
        Item.Chave := Chv;
        if Sub <> '' then
          LbLista.Items.AddObject(Tit + '   [' + Sub + ']', Item)
        else
          LbLista.Items.AddObject(Tit, Item);
      end;
      qr.Next;
    end;
    qr.Close;
  finally
    qr.Free;
  end;

  if LbLista.Items.Count > 0 then
    LbLista.ItemIndex := 0;
end;

procedure TPickerModalController.OnFiltroChange(Sender: TObject);
begin
  PopularLista(EdtFiltro.Text);
end;

procedure TPickerModalController.OnListaDblClick(Sender: TObject);
begin
  if (LbLista.ItemIndex >= 0) and (Frm <> nil) then
    Frm.ModalResult := mrOk;
end;

procedure TPickerModalController.OnEdtKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DOWN then
  begin
    if LbLista.Items.Count > 0 then
    begin
      if LbLista.ItemIndex < LbLista.Items.Count - 1 then
        LbLista.ItemIndex := LbLista.ItemIndex + 1;
      Key := 0;
    end;
  end
  else if Key = VK_UP then
  begin
    if LbLista.ItemIndex > 0 then
    begin
      LbLista.ItemIndex := LbLista.ItemIndex - 1;
      Key := 0;
    end;
  end
  else if Key = VK_RETURN then
  begin
    if LbLista.ItemIndex >= 0 then
    begin
      Key := 0;
      Frm.ModalResult := mrOk;
    end;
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
  Pad, PanelW: Integer;
begin
  if (pnlCorpo = nil) or (lbAgenda = nil) or (pnlAcoes = nil) then Exit;
  Pad := 18;
  PanelW := 248;
  if pnlCorpo.ClientWidth < 720 then
    PanelW := 210;

  pnlAcoes.SetBounds(pnlCorpo.ClientWidth - PanelW - Pad, 14, PanelW,
    Max(240, pnlCorpo.ClientHeight - 28));
  lbAgenda.SetBounds(Pad, 14, Max(200, pnlAcoes.Left - Pad - 16),
    Max(200, pnlCorpo.ClientHeight - 28));

  if lblResumoFila <> nil then
    lblResumoFila.Left := Max(btnAddMateria.Left + btnAddMateria.Width + 12,
      pnlAddBar.ClientWidth - lblResumoFila.Width - 18);
end;

procedure TFormAgendaCulto.FormCreate(Sender: TObject);
begin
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
  I, PendCount, SelIdx: Integer;
begin
  AgendaListarItens(FItens);
  lbAgenda.Items.BeginUpdate;
  try
    lbAgenda.Items.Clear;
    PendCount := 0;
    SelIdx := -1;
    for I := 0 to High(FItens) do
    begin
      lbAgenda.Items.Add(FItens[I].Titulo);
      if not FItens[I].Concluido then
      begin
        Inc(PendCount);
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

  lblResumoFila.Caption := Format('%d iten(s) na agenda (%d pendentes)',
    [Length(FItens), PendCount]);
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

function TFormAgendaCulto.EscolherRegistroTabela(const ATituloDlg, APlaceholder, ATipoModulo: string;
  out ARetId: Integer; out ARetTitulo, ARetSub, ARetChave: string): Boolean;
var
  Dlg: TForm;
  Lbl: TLabel;
  Edt: TEdit;
  Lb: TListBox;
  BtnOk, BtnCan: TButton;
  Ctrl: TPickerModalController;
  I: Integer;
  Sel: TPickerRegItem;
begin
  Result := False;
  ARetId := 0;
  ARetTitulo := '';
  ARetSub := '';
  ARetChave := '';

  Ctrl := TPickerModalController.Create;
  Dlg := TForm.Create(Self);
  try
    Ctrl.Frm := Dlg;
    Ctrl.TipoModulo := UpperCase(ATipoModulo);

    Dlg.Caption := ATituloDlg;
    Dlg.Width := 680;
    Dlg.Height := 480;
    Dlg.Position := poScreenCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.Font.Name := 'Inter';
    Dlg.Font.Size := 10;

    Lbl := TLabel.Create(Dlg);
    Lbl.Parent := Dlg;
    Lbl.SetBounds(16, 12, 640, 18);
    Lbl.Caption := APlaceholder;

    Edt := TEdit.Create(Dlg);
    Edt.Parent := Dlg;
    Edt.SetBounds(16, 34, 640, 26);
    Edt.OnChange := Ctrl.OnFiltroChange;
    Edt.OnKeyDown := Ctrl.OnEdtKeyDown;

    Lb := TListBox.Create(Dlg);
    Lb.Parent := Dlg;
    Lb.SetBounds(16, 68, 640, 326);
    Lb.ItemHeight := 22;
    Lb.OnDblClick := Ctrl.OnListaDblClick;

    BtnOk := TButton.Create(Dlg);
    BtnOk.Parent := Dlg;
    BtnOk.SetBounds(440, 404, 104, 32);
    BtnOk.Caption := 'Adicionar';
    BtnOk.Default := True;
    BtnOk.ModalResult := mrOk;

    BtnCan := TButton.Create(Dlg);
    BtnCan.Parent := Dlg;
    BtnCan.SetBounds(552, 404, 104, 32);
    BtnCan.Caption := 'Cancelar';
    BtnCan.Cancel := True;
    BtnCan.ModalResult := mrCancel;

    Ctrl.EdtFiltro := Edt;
    Ctrl.LbLista := Lb;
    Ctrl.PopularLista('');

    Dlg.ActiveControl := Edt;
    if (Dlg.ShowModal = mrOk) and (Lb.ItemIndex >= 0) then
    begin
      Sel := TPickerRegItem(Lb.Items.Objects[Lb.ItemIndex]);
      if Sel <> nil then
      begin
        ARetId := Sel.Id;
        ARetTitulo := Sel.Titulo;
        ARetSub := Sel.Subtitulo;
        ARetChave := Sel.Chave;
        Result := True;
      end;
    end;

    for I := 0 to Lb.Items.Count - 1 do
      Lb.Items.Objects[I].Free;
  finally
    Dlg.Free;
    Ctrl.Free;
  end;
end;

procedure TFormAgendaCulto.ExecutarItem(const AItem: TAgendaCultoItem; AProjetarAgora: Boolean);
var
  Frm: TForm;
  qr: TIB_Query;
  Num, Tit, Aut, Pas, Cam, LetraTxt: string;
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
            AbrirApresentadorHinoEmAba(NovoId, Cam, Num, Tit, Aut, Pas, LetraTxt);
            Exit;
          end
          else
          begin
            dmDados.AbrirArquivoPowerPoint(Cam);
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
        TFormBibliaMens(Frm).AbrirEstudoPorID(AItem.RefId)
      else
        TFormBibliaMens(Frm).AbrirMensagemWmbPorID(AItem.RefId, StrToIntDef(AItem.RefChave, 1));
    end;
  end
  else if AItem.TipoModulo = 'DESTAQUE' then
  begin
    if AItem.RefId > 0 then
    begin
      GerenciadorAbas.AbrirAbaMultipla(TFormCadDestaque,
        'Destaque: ' + AItem.Titulo, 'DESTAQUE_' + IntToStr(AItem.RefId), Frm);
      if (Frm is TFormCadDestaque) and (TFormCadDestaque(Frm).IdDestaque <> AItem.RefId) then
        TFormCadDestaque(Frm).CarregarDestaque(AItem.RefId);
    end
    else
      GerenciadorAbas.AbrirAba(TFormDestaques, 'Destaques do Culto', Frm);
  end
  else if AItem.TipoModulo = 'MATERIA' then
  begin
    GerenciadorAbas.AbrirAba(TFormMaterias, 'Mat'#233'rias Separadas', Frm);
    if (Frm is TFormMaterias) and (AItem.RefId > 0) then
      TFormMaterias(Frm).SelecionarMateriaPorID(AItem.RefId);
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
  TxtR := Classes.Rect(Rect.Left + 140, Rect.Top + 7, Rect.Right - 14, Rect.Top + 27);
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
  SubR := Classes.Rect(Rect.Left + 140, Rect.Top + 27, Rect.Right - 14, Rect.Bottom - 6);
  DrawText(C.Handle, PChar(SubLine), -1, SubR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormAgendaCulto.btnAddHinoClick(Sender: TObject);
var
  Id: Integer;
  Tit, Sub, Chv: string;
  NovoId: Integer;
begin
  if EscolherRegistroTabela('Adicionar Hino '#224' Agenda',
     'Digite para filtrar por t'#237'tulo, autor ou hin'#225'rio:', 'HINO',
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
  if InputQuery('Adicionar Passagem B'#237'blica',
     'Informe a refer'#234'ncia (ex: Jo'#227'o 3:16, Salmos 23:1, Apocalipse 10:7):', RefStr) then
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
    if InputQuery('Par'#225'grafo Inicial (Opcional)', 'Par'#225'grafo ('#167') para focar:', ParStr) then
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
  if InputQuery('Observa'#231#227'o do Item', 'Nota operacional para este item:', Obs) then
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
  else if Key = VK_F9 then
  begin
    Key := 0;
    btnProximoItemClick(nil);
  end;
end;

end.
