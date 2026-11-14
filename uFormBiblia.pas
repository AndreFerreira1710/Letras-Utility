unit uFormBiblia;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Grids, IB_Components, IB_Access, IB_Grid,
  uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput, uWebToggle;

type
  TFormBiblia = class(TForm)
    pnlTop: TWebPanel;
    lblTitulo: TWebLabel;
    lblSubTitulo: TWebLabel;
    lblBuscaRapida: TWebLabel;
    edtBuscaRapida: TWebEdit;
    btnBuscarRapido: TWebButton;
    btnLimparBusca: TWebButton;
    lblMonitor: TWebLabel;
    cboMonitores: TWebComboBox;
    btnEditarLayout: TWebButton;
    btnFecharExibicao: TWebButton;
    pnlStudioDeck: TWebPanel;
    pnlMonitorPreview: TWebPanel;
    pnlHeaderPreview: TWebPanel;
    lblHeaderPreview: TWebLabel;
    pnlBoxPreview: TWebPanel;
    imgPreview: TImage;
    pnlFooterPreview: TWebPanel;
    lblInfoPreview: TWebLabel;
    pnlCenterSwitcher: TWebPanel;
    btnProjetar: TWebButton;
    btnVersAnt: TWebButton;
    btnVersProx: TWebButton;
    btnBlackout: TWebButton;
    btnFixarFila: TWebButton;
    chkSincronizarTelao: TWebToggle;
    lblAtalhosHint: TWebLabel;
    pnlMonitorProgram: TWebPanel;
    pnlHeaderProgram: TWebPanel;
    lblHeaderProgram: TWebLabel;
    pnlBoxProgram: TWebPanel;
    imgProgram: TImage;
    pnlFooterProgram: TWebPanel;
    lblInfoProgram: TWebLabel;
    pnlCentral: TWebPanel;
    pnlColLivros: TWebPanel;
    pnlTopoLivros: TWebPanel;
    btnTestTodos: TWebButton;
    btnTestAT: TWebButton;
    btnTestNT: TWebButton;
    lblFiltroLivro: TWebLabel;
    edtFiltroLivro: TWebEdit;
    grdLivros: TWebGrid;
    pnlColCapitulos: TWebPanel;
    pnlTopoCapitulos: TWebPanel;
    lblTituloCapitulos: TWebLabel;
    dgCapitulos: TDrawGrid;
    pnlColVersiculos: TWebPanel;
    pnlTopoVersiculos: TWebPanel;
    lblTituloVersiculos: TWebLabel;
    lblRoteiro: TWebLabel;
    cboRoteiroCulto: TWebComboBox;
    btnLimparRoteiro: TWebButton;
    grdVersiculos: TWebGrid;
    qrLivros: TIB_Query;
    dsLivros: TIB_DataSource;
    qrVersiculos: TIB_Query;
    dsVersiculos: TIB_DataSource;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure qrLivrosAfterScroll(IB_Dataset: TIB_Dataset);
    procedure qrVersiculosAfterScroll(IB_Dataset: TIB_Dataset);
    procedure dgCapitulosDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure dgCapitulosSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure btnTestTodosClick(Sender: TObject);
    procedure btnTestATClick(Sender: TObject);
    procedure btnTestNTClick(Sender: TObject);
    procedure edtFiltroLivroChange(Sender: TObject);
    procedure edtBuscaRapidaKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure btnBuscarRapidoClick(Sender: TObject);
    procedure btnLimparBuscaClick(Sender: TObject);
    procedure btnProjetarClick(Sender: TObject);
    procedure btnVersAntClick(Sender: TObject);
    procedure btnVersProxClick(Sender: TObject);
    procedure btnBlackoutClick(Sender: TObject);
    procedure btnEditarLayoutClick(Sender: TObject);
    procedure btnFecharExibicaoClick(Sender: TObject);
    procedure btnFixarFilaClick(Sender: TObject);
    procedure btnLimparRoteiroClick(Sender: TObject);
    procedure cboRoteiroCultoChange(Sender: TObject);
    procedure cboMonitoresChange(Sender: TObject);
    procedure grdVersiculosDblClick(Sender: TObject);
    procedure grdVersiculosKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grdLivrosCellClick(Sender: TObject; ACol, ARow: Integer);
    procedure grdLivrosKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    FCarregando: Boolean;
    FInicializado: Boolean;
    FFiltroTestamento: string;
    FLivroAtualID: Integer;
    FLivroAtualNome: string;
    FLivroAtualAbrev: string;
    FLivroAtualTest: string;
    FLivroAtualQtdCap: Integer;
    FCapituloAtual: Integer;
    FModoBuscaPalavra: Boolean;

    { Estado ao vivo no Telao (Program) }
    FTelaoAtivo: Boolean;
    FBlackoutAtivo: Boolean;
    FProgRef: string;
    FProgTestamento: string;
    FProgNomeLivro: string;
    FProgCapitulo: Integer;
    FProgVersiculo: Integer;
    FProgTexto: string;

    procedure GarantirInicializacaoBiblia;
    procedure AjustarLayoutStudio;
    procedure CarregarMonitores;
    procedure FiltrarLivros;
    procedure AtualizarGradeCapitulos;
    procedure CarregarCapitulo(ALivroID, ACapitulo: Integer; AVersiculoAlvo: Integer = 1);
    procedure AtualizarMonitorPreview;
    procedure AtualizarMonitorProgram;
    procedure ProjetarVersiculoAtual(AAtivarJanelaTelao: Boolean = False);
    procedure RenderizarSlideBiblia(ABmp: TBitmap; AW, AH: Integer;
      const AReferencia, ATestamento, ANomeLivro: string;
      ACapitulo, AVersiculo: Integer; const ATexto: string;
      ABlackout, AModoEspera: Boolean);
    procedure ExecutarBuscaRapida(AProjetarImediato: Boolean = False);
    function TentarInterpretarReferencia(const ATexto: string;
      out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;
    function RemoverAcentos(const S: string): string;
    procedure OnTelaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AtualizarEstiloBotoesTestamento;
  public
    { Public declarations }
  end;

var
  FormBiblia: TFormBiblia;

implementation

uses
  Math, udmDados, uFormExibicao, uFormEditorBiblia;

{$R *.dfm}

function TFormBiblia.RemoverAcentos(const S: string): string;
const
  ComAcento = #192#193#194#195#196#200#201#202#203#204#205#206#207#210#211#212#213#214#217#218#219#220#199 +
              #224#225#226#227#228#232#233#234#235#236#237#238#239#242#243#244#245#246#249#250#251#252#231;
  SemAcento = 'AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiiooooouuuuc';
var
  I, P: Integer;
begin
  Result := S;
  for I := 1 to Length(Result) do
  begin
    P := Pos(Result[I], ComAcento);
    if P > 0 then
      Result[I] := SemAcento[P];
  end;
end;

procedure TFormBiblia.FormCreate(Sender: TObject);
begin
  FCarregando := True;
  FInicializado := False;
  FFiltroTestamento := '';
  FLivroAtualID := 19;
  FLivroAtualNome := 'Salmos';
  FLivroAtualAbrev := 'Sl';
  FLivroAtualTest := 'AT';
  FLivroAtualQtdCap := 150;
  FCapituloAtual := 23;
  FModoBuscaPalavra := False;
  FTelaoAtivo := False;
  FBlackoutAtivo := False;
end;

procedure TFormBiblia.FormDestroy(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.OnKeyDownExibicao := nil;
end;

procedure TFormBiblia.GarantirInicializacaoBiblia;
begin
  if FInicializado then Exit;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  FInicializado := True;
  FCarregando := True;
  try
    AtualizarEstiloBotoesTestamento;
    CarregarMonitores;

    if cboRoteiroCulto.Items.Count = 0 then
    begin
      cboRoteiroCulto.Items.Add('Salmos 23:1');
      cboRoteiroCulto.Items.Add('Jo'#227'o 3:16');
      cboRoteiroCulto.Items.Add('Hebreus 13:8');
      cboRoteiroCulto.Items.Add('Apocalipse 3:20');
      cboRoteiroCulto.ItemIndex := 0;
    end;

    qrLivros.Close;
    qrLivros.Open;
    qrLivros.Locate('ID_LIVRO', 19, []);

    FLivroAtualID := qrLivros.FieldByName('ID_LIVRO').AsInteger;
    FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;
    FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;
    FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;
    FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;
    FCapituloAtual := 23;
  finally
    FCarregando := False;
  end;

  AtualizarGradeCapitulos;
  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
end;

procedure TFormBiblia.FormShow(Sender: TObject);
begin
  GarantirInicializacaoBiblia;
  AjustarLayoutStudio;
  AtualizarMonitorPreview;
  AtualizarMonitorProgram;
end;

procedure TFormBiblia.AtualizarEstiloBotoesTestamento;
begin
  if FFiltroTestamento = '' then
  begin
    btnTestTodos.ButtonStyle := wbsPrimary;
    btnTestAT.ButtonStyle := wbsSecondary;
    btnTestNT.ButtonStyle := wbsSecondary;
  end
  else if FFiltroTestamento = 'AT' then
  begin
    btnTestTodos.ButtonStyle := wbsSecondary;
    btnTestAT.ButtonStyle := wbsPrimary;
    btnTestNT.ButtonStyle := wbsSecondary;
  end
  else
  begin
    btnTestTodos.ButtonStyle := wbsSecondary;
    btnTestAT.ButtonStyle := wbsSecondary;
    btnTestNT.ButtonStyle := wbsPrimary;
  end;
end;

procedure TFormBiblia.CarregarMonitores;
var
  I: Integer;
  Desc: string;
begin
  cboMonitores.Items.Clear;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[I].Primary then
      Desc := Format('Monitor %d (Principal %dx%d)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height])
    else
      Desc := Format('Monitor %d (Tel'#227'o %dx%d)',
        [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height]);
    cboMonitores.Items.Add(Desc);
  end;

  if (udmDados.G_MonitorPadrao >= 0) and (udmDados.G_MonitorPadrao < cboMonitores.Items.Count) then
    cboMonitores.ItemIndex := udmDados.G_MonitorPadrao
  else if cboMonitores.Items.Count > 1 then
    cboMonitores.ItemIndex := 1
  else if cboMonitores.Items.Count > 0 then
    cboMonitores.ItemIndex := 0;
end;

procedure TFormBiblia.cboMonitoresChange(Sender: TObject);
begin
  if cboMonitores.ItemIndex >= 0 then
  begin
    udmDados.G_MonitorPadrao := cboMonitores.ItemIndex;
    if FTelaoAtivo and (FormExibicao <> nil) and FormExibicao.Visible then
      ProjetarVersiculoAtual(False);
  end;
end;

procedure TFormBiblia.FormResize(Sender: TObject);
begin
  GarantirInicializacaoBiblia;
  AjustarLayoutStudio;
  AtualizarMonitorPreview;
  AtualizarMonitorProgram;
end;

procedure TFormBiblia.AjustarLayoutStudio;
var
  AvailW, SwitcherW, MonW, DeckH, BoxH, ColW, RightLimit: Integer;
begin
  // 1. Ajuste responsivo do cabecalho superior (pnlTop)
  if (pnlTop <> nil) and (btnFecharExibicao <> nil) and (cboMonitores <> nil) and (lblMonitor <> nil) then
  begin
    btnFecharExibicao.Anchors := [akTop, akLeft];
    cboMonitores.Anchors := [akTop, akLeft];
    lblMonitor.Anchors := [akTop, akLeft];

    btnFecharExibicao.Left := pnlTop.ClientWidth - 14 - btnFecharExibicao.Width;
    RightLimit := btnFecharExibicao.Left;

    if btnEditarLayout <> nil then
    begin
      btnEditarLayout.Anchors := [akTop, akLeft];
      if pnlTop.ClientWidth < 1180 then
      begin
        btnEditarLayout.Width := 112;
        btnEditarLayout.Caption := 'Layout [F4]';
      end
      else
      begin
        btnEditarLayout.Width := 136;
        btnEditarLayout.Caption := 'Editar Layout [F4]';
      end;
      btnEditarLayout.Left := RightLimit - 8 - btnEditarLayout.Width;
      RightLimit := btnEditarLayout.Left;
    end;

    if (edtBuscaRapida <> nil) then
    begin
      if pnlTop.ClientWidth < 1180 then
      begin
        cboMonitores.Width := 120;
        edtBuscaRapida.Width := 140;
      end
      else
      begin
        cboMonitores.Width := 142;
        edtBuscaRapida.Width := 190;
      end;
      cboMonitores.Left := RightLimit - 8 - cboMonitores.Width;
      lblMonitor.Left := cboMonitores.Left - 6 - lblMonitor.Width;

      if (btnBuscarRapido <> nil) then
        btnBuscarRapido.Left := edtBuscaRapida.Left + edtBuscaRapida.Width + 8;
      if (btnLimparBusca <> nil) and (btnBuscarRapido <> nil) then
        btnLimparBusca.Left := btnBuscarRapido.Left + btnBuscarRapido.Width + 6;
    end;
  end;

  if (pnlStudioDeck = nil) or (pnlMonitorPreview = nil) then Exit;

  // 2. Ajuste dos monitores do estudio
  SwitcherW := 196;
  DeckH := pnlStudioDeck.ClientHeight - 16;
  if DeckH < 180 then DeckH := 180;

  AvailW := pnlStudioDeck.ClientWidth - 28 - SwitcherW - 16;
  MonW := AvailW div 2;
  if MonW < 260 then MonW := 260;

  pnlMonitorPreview.SetBounds(14, 8, MonW, DeckH);
  pnlCenterSwitcher.SetBounds(14 + MonW + 8, 8, SwitcherW, DeckH);
  pnlMonitorProgram.SetBounds(14 + MonW + 8 + SwitcherW + 8, 8, MonW, DeckH);

  BoxH := DeckH - 64;
  if BoxH < 90 then BoxH := 90;

  pnlHeaderPreview.SetBounds(10, 8, MonW - 20, 24);
  pnlBoxPreview.SetBounds(10, 34, MonW - 20, BoxH);
  pnlFooterPreview.SetBounds(10, 36 + BoxH, MonW - 20, 22);

  pnlHeaderProgram.SetBounds(10, 8, MonW - 20, 24);
  pnlBoxProgram.SetBounds(10, 34, MonW - 20, BoxH);
  pnlFooterProgram.SetBounds(10, 36 + BoxH, MonW - 20, 22);

  if dgCapitulos <> nil then
  begin
    ColW := (dgCapitulos.ClientWidth - 20) div 5;
    if ColW < 32 then ColW := 32;
    dgCapitulos.DefaultColWidth := ColW;
  end;
end;

procedure TFormBiblia.FiltrarLivros;
var
  SQLStr, Termo: string;
  Conds: TStringList;
  I: Integer;
begin
  if not dmDados.cnMestre.Connected then Exit;

  Conds := TStringList.Create;
  try
    if FFiltroTestamento <> '' then
      Conds.Add('TESTAMENTO = ' + QuotedStr(FFiltroTestamento));

    Termo := Trim(edtFiltroLivro.Text);
    if Termo <> '' then
      Conds.Add('(UPPER(NOME) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') +
                ' OR UPPER(ABREVIACAO) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') + ')');

    SQLStr := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS';
    if Conds.Count > 0 then
    begin
      SQLStr := SQLStr + ' WHERE ' + Conds[0];
      for I := 1 to Conds.Count - 1 do
        SQLStr := SQLStr + ' AND ' + Conds[I];
    end;
    SQLStr := SQLStr + ' ORDER BY ID_LIVRO';

    FCarregando := True;
    try
      qrLivros.Close;
      qrLivros.SQL.Text := SQLStr;
      qrLivros.Open;
    finally
      FCarregando := False;
    end;

    if not qrLivros.IsEmpty then
      qrLivrosAfterScroll(qrLivros);
  finally
    Conds.Free;
  end;
end;

procedure TFormBiblia.btnTestTodosClick(Sender: TObject);
begin
  FFiltroTestamento := '';
  AtualizarEstiloBotoesTestamento;
  FiltrarLivros;
end;

procedure TFormBiblia.btnTestATClick(Sender: TObject);
begin
  FFiltroTestamento := 'AT';
  AtualizarEstiloBotoesTestamento;
  FiltrarLivros;
end;

procedure TFormBiblia.btnTestNTClick(Sender: TObject);
begin
  FFiltroTestamento := 'NT';
  AtualizarEstiloBotoesTestamento;
  FiltrarLivros;
end;

procedure TFormBiblia.edtFiltroLivroChange(Sender: TObject);
begin
  if FCarregando then Exit;
  FiltrarLivros;
end;

procedure TFormBiblia.qrLivrosAfterScroll(IB_Dataset: TIB_Dataset);
var
  NovoID: Integer;
begin
  if FCarregando or qrLivros.IsEmpty then Exit;

  NovoID := qrLivros.FieldByName('ID_LIVRO').AsInteger;
  if (NovoID = FLivroAtualID) and (not FModoBuscaPalavra) then Exit;

  FLivroAtualID := NovoID;
  FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;
  FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;
  FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;
  FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;
  if FCapituloAtual > FLivroAtualQtdCap then
    FCapituloAtual := 1
  else
    FCapituloAtual := 1;

  AtualizarGradeCapitulos;
  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
end;

procedure TFormBiblia.grdLivrosCellClick(Sender: TObject; ACol, ARow: Integer);
begin
  if not qrLivros.IsEmpty then
    qrLivrosAfterScroll(qrLivros);
end;

procedure TFormBiblia.grdLivrosKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if grdVersiculos.CanFocus then
      grdVersiculos.SetFocus;
  end;
end;

procedure TFormBiblia.AtualizarGradeCapitulos;
var
  Rows,Idx, C, R: Integer;
  CanSel: Boolean;
begin
  if FLivroAtualQtdCap <= 0 then FLivroAtualQtdCap := 1;
  lblTituloCapitulos.Caption := Format('CAP'#205'TULOS (%s: %d)',
    [FLivroAtualNome, FLivroAtualQtdCap]);

  Rows := (FLivroAtualQtdCap + 4) div 5;
  if Rows < 1 then Rows := 1;
  dgCapitulos.RowCount := Rows;

  Idx := FCapituloAtual - 1;
  if Idx < 0 then Idx := 0;
  R := Idx div 5;
  C := Idx mod 5;
  FCarregando := True;
  try
    if (R < dgCapitulos.RowCount) and (C < dgCapitulos.ColCount) then
    begin
      CanSel := True;
      dgCapitulos.Row := R;
      dgCapitulos.Col := C;
    end;
  finally
    FCarregando := False;
  end;
  dgCapitulos.Invalidate;
end;

procedure TFormBiblia.dgCapitulosDrawCell(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
var
  CapNum: Integer;
  C: TCanvas;
  CellR: TRect;
  BgCol, BorderCol, TxtCol: TColor;
  S: string;
begin
  C := dgCapitulos.Canvas;
  C.Brush.Color := clWhite;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect);

  CapNum := (ARow * 5) + ACol + 1;
  if CapNum > FLivroAtualQtdCap then Exit;

  CellR := Classes.Rect(Rect.Left + 2, Rect.Top + 2, Rect.Right - 2, Rect.Bottom - 2);
  if (CapNum = FCapituloAtual) and (not FModoBuscaPalavra) then
  begin
    BgCol := RGB(37, 99, 235);     { #2563EB Royal Blue }
    BorderCol := RGB(29, 78, 216); { #1D4ED8 }
    TxtCol := clWhite;
  end
  else
  begin
    BgCol := RGB(248, 250, 252);   { #F8FAFC Slate 50 }
    BorderCol := RGB(226, 232, 240); { #E2E8F0 Slate 200 }
    TxtCol := RGB(51, 65, 85);     { #334155 Slate 700 }
  end;

  DrawSmoothRoundRect(C, CellR, 6, BgCol, BorderCol, 1);

  S := IntToStr(CapNum);
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 9;
  if CapNum = FCapituloAtual then
    C.Font.Style := [fsBold]
  else
    C.Font.Style := [];
  C.Font.Color := TxtCol;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(S), Length(S), CellR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormBiblia.dgCapitulosSelectCell(Sender: TObject; ACol, ARow: Integer;
  var CanSelect: Boolean);
var
  CapNum: Integer;
begin
  CapNum := (ARow * 5) + ACol + 1;
  if CapNum > FLivroAtualQtdCap then
  begin
    CanSelect := False;
    Exit;
  end;
  CanSelect := True;
  if FCarregando then Exit;

  FCapituloAtual := CapNum;
  FModoBuscaPalavra := False;
  dgCapitulos.Invalidate;
  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
end;

procedure TFormBiblia.CarregarCapitulo(ALivroID, ACapitulo: Integer; AVersiculoAlvo: Integer);
begin
  if not dmDados.cnMestre.Connected then Exit;

  FModoBuscaPalavra := False;
  FCarregando := True;
  try
    qrVersiculos.Close;
    qrVersiculos.SQL.Text :=
      'SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, ' +
      'CAPITULO, VERSICULO, REFERENCIA, TEXTO ' +
      'FROM BIBLIA_VERSICULOS ' +
      Format('WHERE ID_LIVRO = %d AND CAPITULO = %d ', [ALivroID, ACapitulo]) +
      'ORDER BY VERSICULO';
    qrVersiculos.Open;

    if AVersiculoAlvo > 1 then
      qrVersiculos.Locate('VERSICULO', AVersiculoAlvo, []);

    lblTituloVersiculos.Caption := Format('%s '#8212' CAP'#205'TULO %d (%d vers'#237'culos)',
      [UpperCase(FLivroAtualNome), ACapitulo, qrVersiculos.RecordCount]);
  finally
    FCarregando := False;
  end;

  AtualizarMonitorPreview;
end;

procedure TFormBiblia.qrVersiculosAfterScroll(IB_Dataset: TIB_Dataset);
begin
  if FCarregando or qrVersiculos.IsEmpty then Exit;
  AtualizarMonitorPreview;
  if chkSincronizarTelao.Checked and FTelaoAtivo then
    ProjetarVersiculoAtual(False);
end;

procedure TFormBiblia.RenderizarSlideBiblia(ABmp: TBitmap; AW, AH: Integer;
  const AReferencia, ATestamento, ANomeLivro: string;
  ACapitulo, AVersiculo: Integer; const ATexto: string;
  ABlackout, AModoEspera: Boolean);
begin
  EstiloSlideBibliaGlobal.RenderizarSlide(ABmp, AW, AH,
    AReferencia, ATestamento, ANomeLivro, ACapitulo, AVersiculo,
    ATexto, ABlackout, AModoEspera);
end;

procedure TFormBiblia.AtualizarMonitorPreview;
var
  Bmp: TBitmap;
  Ref, Test, Livro, Texto: string;
  Cap, Vers: Integer;
begin
  if (imgPreview = nil) or (pnlBoxPreview = nil) then Exit;

  if qrVersiculos.Active and (not qrVersiculos.IsEmpty) then
  begin
    Ref := qrVersiculos.FieldByName('REFERENCIA').AsString;
    Test := qrVersiculos.FieldByName('TESTAMENTO').AsString;
    Livro := qrVersiculos.FieldByName('NOME_LIVRO').AsString;
    Cap := qrVersiculos.FieldByName('CAPITULO').AsInteger;
    Vers := qrVersiculos.FieldByName('VERSICULO').AsInteger;
    Texto := qrVersiculos.FieldByName('TEXTO').AsString;
    lblInfoPreview.Caption := Format('Selecionado: %s (ARC)', [Ref]);
  end
  else
  begin
    Ref := 'Salmos 23:1';
    Test := 'AT';
    Livro := 'Salmos';
    Cap := 23;
    Vers := 1;
    Texto := 'Nenhum vers'#237'culo encontrado para o filtro atual.';
    lblInfoPreview.Caption := 'Nenhum vers'#237'culo selecionado';
  end;

  Bmp := TBitmap.Create;
  try
    RenderizarSlideBiblia(Bmp, Max(320, imgPreview.Width), Max(150, imgPreview.Height),
      Ref, Test, Livro, Cap, Vers, Texto, False, False);
    imgPreview.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormBiblia.AtualizarMonitorProgram;
var
  Bmp: TBitmap;
begin
  if (imgProgram = nil) or (pnlBoxProgram = nil) then Exit;

  Bmp := TBitmap.Create;
  try
    if not FTelaoAtivo then
    begin
      lblInfoProgram.Caption := 'Status: TEL'#195'O EM ESPERA (FORA DO AR)';
      lblInfoProgram.Font.Color := CLR_TXT_MUTED;
      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),
        '', '', '', 0, 0, '', False, True);
    end
    else if FBlackoutAtivo then
    begin
      lblInfoProgram.Caption := 'NO AR: TELA PRETA (BLACKOUT ATIVO) '#8212' ' + FProgRef;
      lblInfoProgram.Font.Color := CLR_AVISO;
      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),
        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
        '[TELA PRETA ATIVA NO TEL'#195'O] ' + FProgTexto, False, False);
    end
    else
    begin
      lblInfoProgram.Caption := 'NO AR NO TEL'#195'O: ' + FProgRef + ' (ARC)';
      lblInfoProgram.Font.Color := CLR_PERIGO;
      RenderizarSlideBiblia(Bmp, Max(320, imgProgram.Width), Max(150, imgProgram.Height),
        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
        FProgTexto, False, False);
    end;
    imgProgram.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormBiblia.ProjetarVersiculoAtual(AAtivarJanelaTelao: Boolean);
var
  BmpTelao: TBitmap;
  MonIdx: Integer;
begin
  if (not qrVersiculos.Active) or qrVersiculos.IsEmpty then Exit;

  FProgRef := qrVersiculos.FieldByName('REFERENCIA').AsString;
  FProgTestamento := qrVersiculos.FieldByName('TESTAMENTO').AsString;
  FProgNomeLivro := qrVersiculos.FieldByName('NOME_LIVRO').AsString;
  FProgCapitulo := qrVersiculos.FieldByName('CAPITULO').AsInteger;
  FProgVersiculo := qrVersiculos.FieldByName('VERSICULO').AsInteger;
  FProgTexto := qrVersiculos.FieldByName('TEXTO').AsString;

  FTelaoAtivo := True;
  FBlackoutAtivo := False;

  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  MonIdx := cboMonitores.ItemIndex;
  if MonIdx < 0 then MonIdx := udmDados.G_MonitorPadrao;
  FormExibicao.ConfigurarMonitor(MonIdx);
  FormExibicao.OnKeyDownExibicao := OnTelaoKeyDown;

  BmpTelao := TBitmap.Create;
  try
    RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,
      FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
      FProgTexto, False, False);
    FormExibicao.ExibirBitmap(BmpTelao, AAtivarJanelaTelao);
  finally
    BmpTelao.Free;
  end;

  AtualizarMonitorProgram;
end;

procedure TFormBiblia.btnProjetarClick(Sender: TObject);
begin
  ProjetarVersiculoAtual(False);
end;

procedure TFormBiblia.grdVersiculosDblClick(Sender: TObject);
begin
  ProjetarVersiculoAtual(False);
end;

procedure TFormBiblia.grdVersiculosKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ProjetarVersiculoAtual(False);
  end;
end;

procedure TFormBiblia.btnVersAntClick(Sender: TObject);
begin
  if not qrVersiculos.Active then Exit;
  if not qrVersiculos.Bof then
  begin
    qrVersiculos.Prior;
    if FTelaoAtivo and (not chkSincronizarTelao.Checked) then
      ProjetarVersiculoAtual(False);
  end
  else if (not FModoBuscaPalavra) and (FCapituloAtual > 1) then
  begin
    Dec(FCapituloAtual);
    AtualizarGradeCapitulos;
    CarregarCapitulo(FLivroAtualID, FCapituloAtual, 999);
    qrVersiculos.Last;
    if FTelaoAtivo then
      ProjetarVersiculoAtual(False);
  end;
end;

procedure TFormBiblia.btnVersProxClick(Sender: TObject);
begin
  if not qrVersiculos.Active then Exit;
  if not qrVersiculos.Eof then
  begin
    qrVersiculos.Next;
    if FTelaoAtivo and (not chkSincronizarTelao.Checked) then
      ProjetarVersiculoAtual(False);
  end
  else if (not FModoBuscaPalavra) and (FCapituloAtual < FLivroAtualQtdCap) then
  begin
    Inc(FCapituloAtual);
    AtualizarGradeCapitulos;
    CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
    if FTelaoAtivo then
      ProjetarVersiculoAtual(False);
  end;
end;

procedure TFormBiblia.btnBlackoutClick(Sender: TObject);
var
  BmpTelao: TBitmap;
begin
  if not FTelaoAtivo then Exit;
  FBlackoutAtivo := not FBlackoutAtivo;

  if FormExibicao <> nil then
  begin
    BmpTelao := TBitmap.Create;
    try
      RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,
        FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
        FProgTexto, FBlackoutAtivo, False);
      FormExibicao.ExibirBitmap(BmpTelao, False);
    finally
      BmpTelao.Free;
    end;
  end;
  AtualizarMonitorProgram;
end;

procedure TFormBiblia.btnEditarLayoutClick(Sender: TObject);
var
  FrmEditor: TFormEditorBiblia;
  BmpTelao: TBitmap;
begin
  FrmEditor := TFormEditorBiblia.Create(Self);
  try
    if qrVersiculos.Active and (not qrVersiculos.IsEmpty) then
    begin
      FrmEditor.DefinirVersiculoExemplo(
        qrVersiculos.FieldByName('REFERENCIA').AsString,
        qrVersiculos.FieldByName('TESTAMENTO').AsString,
        qrVersiculos.FieldByName('NOME_LIVRO').AsString,
        qrVersiculos.FieldByName('CAPITULO').AsInteger,
        qrVersiculos.FieldByName('VERSICULO').AsInteger,
        qrVersiculos.FieldByName('TEXTO').AsString);
    end;

    if FrmEditor.ShowModal = mrOk then
    begin
      AtualizarMonitorPreview;
      AtualizarMonitorProgram;

      { Se o telao estiver no ar, aplica o novo layout imediatamente ao vivo }
      if FTelaoAtivo and (FormExibicao <> nil) and FormExibicao.Visible then
      begin
        BmpTelao := TBitmap.Create;
        try
          RenderizarSlideBiblia(BmpTelao, FormExibicao.MonitorWidth, FormExibicao.MonitorHeight,
            FProgRef, FProgTestamento, FProgNomeLivro, FProgCapitulo, FProgVersiculo,
            FProgTexto, FBlackoutAtivo, False);
          FormExibicao.ExibirBitmap(BmpTelao, False);
        finally
          BmpTelao.Free;
        end;
      end;
    end;
  finally
    FrmEditor.Free;
  end;
end;

procedure TFormBiblia.btnFecharExibicaoClick(Sender: TObject);
begin
  FTelaoAtivo := False;
  FBlackoutAtivo := False;
  if (FormExibicao <> nil) and FormExibicao.Visible then
  begin
    FormExibicao.PararExibicao;
    FormExibicao.Close;
  end;
  AtualizarMonitorProgram;
end;

procedure TFormBiblia.OnTelaoKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  case Key of
    VK_RIGHT, VK_DOWN, VK_NEXT, VK_SPACE:
      begin
        Key := 0;
        btnVersProxClick(Self);
      end;
    VK_LEFT, VK_UP, VK_PRIOR:
      begin
        Key := 0;
        btnVersAntClick(Self);
      end;
    Ord('B'), Ord('b'):
      begin
        Key := 0;
        btnBlackoutClick(Self);
      end;
    VK_ESCAPE:
      begin
        Key := 0;
        btnFecharExibicaoClick(Self);
      end;
  end;
end;

procedure TFormBiblia.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F4 then
  begin
    Key := 0;
    btnEditarLayoutClick(Self);
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    ProjetarVersiculoAtual(False);
  end
  else if Key = VK_ESCAPE then
  begin
    if FTelaoAtivo then
    begin
      Key := 0;
      btnFecharExibicaoClick(Self);
    end;
  end
  else if (Key in [Ord('B'), Ord('b')]) and (not (ActiveControl is TCustomEdit)) then
  begin
    if FTelaoAtivo then
    begin
      Key := 0;
      btnBlackoutClick(Self);
    end;
  end;
end;

function TFormBiblia.TentarInterpretarReferencia(const ATexto: string;
  out ALivroID, ACapitulo, AVersiculo: Integer): Boolean;
var
  S, ParteLivro, ParteNum, Num1, Num2, NomeCand, AbrevCand: string;
  I, PosNum, PDiv: Integer;
  qrTmp: TIB_Query;
begin
  Result := False;
  ALivroID := 0;
  ACapitulo := 1;
  AVersiculo := 1;

  S := Trim(ATexto);
  if S = '' then Exit;

  { Localiza onde comeca o numero do capitulo (apos o nome/sigla do livro) }
  PosNum := 0;
  for I := 2 to Length(S) do
  begin
    if (S[I] in ['0'..'9']) and (S[I - 1] = ' ') then
    begin
      PosNum := I;
      Break;
    end;
  end;

  if PosNum <= 0 then Exit;

  ParteLivro := UpperCase(RemoverAcentos(Trim(Copy(S, 1, PosNum - 1))));
  ParteNum := Trim(Copy(S, PosNum, Length(S)));

  ParteNum := StringReplace(ParteNum, ',', ':', [rfReplaceAll]);
  ParteNum := StringReplace(ParteNum, '.', ':', [rfReplaceAll]);
  ParteNum := StringReplace(ParteNum, ' ', ':', [rfReplaceAll]);

  PDiv := Pos(':', ParteNum);
  if PDiv > 0 then
  begin
    Num1 := Trim(Copy(ParteNum, 1, PDiv - 1));
    Num2 := Trim(Copy(ParteNum, PDiv + 1, Length(ParteNum)));
    { Se tiver faixa ex: 23:1-6, pega o primeiro versiculo }
    if Pos('-', Num2) > 0 then
      Num2 := Trim(Copy(Num2, 1, Pos('-', Num2) - 1));
    ACapitulo := StrToIntDef(Num1, -1);
    AVersiculo := StrToIntDef(Num2, 1);
  end
  else
  begin
    ACapitulo := StrToIntDef(ParteNum, -1);
    AVersiculo := 1;
  end;

  if ACapitulo <= 0 then Exit;

  qrTmp := TIB_Query.Create(Self);
  try
    qrTmp.IB_Connection := dmDados.cnMestre;
    qrTmp.IB_Transaction := dmDados.IB_Transaction1;
    qrTmp.SQL.Text := 'SELECT ID_LIVRO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';
    qrTmp.Open;
    while not qrTmp.Eof do
    begin
      NomeCand := UpperCase(RemoverAcentos(qrTmp.FieldByName('NOME').AsString));
      AbrevCand := UpperCase(RemoverAcentos(qrTmp.FieldByName('ABREVIACAO').AsString));
      if (ParteLivro = AbrevCand) or (ParteLivro = NomeCand) or
         (Pos(ParteLivro, NomeCand) = 1) then
      begin
        ALivroID := qrTmp.FieldByName('ID_LIVRO').AsInteger;
        if ACapitulo > qrTmp.FieldByName('QTD_CAPITULOS').AsInteger then
          ACapitulo := qrTmp.FieldByName('QTD_CAPITULOS').AsInteger;
        Result := True;
        Exit;
      end;
      qrTmp.Next;
    end;
  finally
    qrTmp.Free;
  end;
end;

procedure TFormBiblia.ExecutarBuscaRapida(AProjetarImediato: Boolean);
var
  Termo: string;
  LivroID, Cap, Vers: Integer;
begin
  Termo := Trim(edtBuscaRapida.Text);
  if Termo = '' then
  begin
    btnLimparBuscaClick(Self);
    Exit;
  end;

  { 1. Tenta interpretar como referencia biblica (ex: Sl 23:1, Jo 3:16, 1Sm 17:45) }
  if TentarInterpretarReferencia(Termo, LivroID, Cap, Vers) then
  begin
    FFiltroTestamento := '';
    edtFiltroLivro.Text := '';
    AtualizarEstiloBotoesTestamento;

    FCarregando := True;
    try
      qrLivros.Close;
      qrLivros.SQL.Text := 'SELECT ID_LIVRO, TESTAMENTO, ABREVIACAO, NOME, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO';
      qrLivros.Open;
      qrLivros.Locate('ID_LIVRO', LivroID, []);

      FLivroAtualID := qrLivros.FieldByName('ID_LIVRO').AsInteger;
      FLivroAtualNome := qrLivros.FieldByName('NOME').AsString;
      FLivroAtualAbrev := qrLivros.FieldByName('ABREVIACAO').AsString;
      FLivroAtualTest := qrLivros.FieldByName('TESTAMENTO').AsString;
      FLivroAtualQtdCap := qrLivros.FieldByName('QTD_CAPITULOS').AsInteger;
      FCapituloAtual := Cap;
    finally
      FCarregando := False;
    end;

    AtualizarGradeCapitulos;
    CarregarCapitulo(FLivroAtualID, FCapituloAtual, Vers);
    if AProjetarImediato then
      ProjetarVersiculoAtual(False);
    Exit;
  end;

  { 2. Busca textual por palavra ou expressao em todos os 31.106 versiculos da ARC }
  FModoBuscaPalavra := True;
  dgCapitulos.Invalidate;
  FCarregando := True;
  try
    qrVersiculos.Close;
    qrVersiculos.SQL.Text :=
      'SELECT FIRST 250 ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, ' +
      'CAPITULO, VERSICULO, REFERENCIA, TEXTO ' +
      'FROM BIBLIA_VERSICULOS ' +
      'WHERE UPPER(TEXTO) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') +
      '   OR UPPER(REFERENCIA) LIKE ' + QuotedStr('%' + UpperCase(Termo) + '%') +
      ' ORDER BY ID_VERSICULO';
    qrVersiculos.Open;
    lblTituloVersiculos.Caption := Format('RESULTADO DA BUSCA POR "%s" (%d vers'#237'culos)',
      [UpperCase(Termo), qrVersiculos.RecordCount]);
  finally
    FCarregando := False;
  end;

  AtualizarMonitorPreview;
end;

procedure TFormBiblia.edtBuscaRapidaKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExecutarBuscaRapida(ssCtrl in Shift);
  end;
end;

procedure TFormBiblia.btnBuscarRapidoClick(Sender: TObject);
begin
  ExecutarBuscaRapida(False);
end;

procedure TFormBiblia.btnLimparBuscaClick(Sender: TObject);
begin
  edtBuscaRapida.Text := '';
  CarregarCapitulo(FLivroAtualID, FCapituloAtual, 1);
  dgCapitulos.Invalidate;
end;

procedure TFormBiblia.btnFixarFilaClick(Sender: TObject);
var
  Ref: string;
begin
  if (not qrVersiculos.Active) or qrVersiculos.IsEmpty then Exit;
  Ref := qrVersiculos.FieldByName('REFERENCIA').AsString;
  if cboRoteiroCulto.Items.IndexOf(Ref) < 0 then
    cboRoteiroCulto.Items.Add(Ref);
  cboRoteiroCulto.ItemIndex := cboRoteiroCulto.Items.IndexOf(Ref);
end;

procedure TFormBiblia.cboRoteiroCultoChange(Sender: TObject);
begin
  if cboRoteiroCulto.ItemIndex >= 0 then
  begin
    edtBuscaRapida.Text := cboRoteiroCulto.Text;
    ExecutarBuscaRapida(False);
  end;
end;

procedure TFormBiblia.btnLimparRoteiroClick(Sender: TObject);
begin
  cboRoteiroCulto.Items.Clear;
end;

end.
