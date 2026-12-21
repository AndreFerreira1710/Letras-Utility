unit uFormHinos;

interface

uses
  Windows, Messages, SysUtils, Classes, ZLib, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Menus, IniFiles, IB_Components, IB_Access, IB_Grid,
  Grids, uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput, uDtSearchEngine;

type
  TCardBlocoHino = class
  public
    IsCoro: Boolean;
    IndiceEstrofe: Integer;
    SlideInicio: Integer;
    SlideFim: Integer;
    Linhas: TStringList;
    RectH: Integer;
    constructor Create;
    destructor Destroy; override;
  end;

  TFormHinos = class(TForm)
    pnlHeader: TWebPanel;
    lblTitulo: TWebLabel;
    lblSub: TWebLabel;
    btnImprimirLetra: TWebButton;
    btnGerarHino: TWebButton;
    btnAbrirPPT: TWebButton;
    pnlFiltros: TWebPanel;
    lblBusca: TWebLabel;
    edtPesquisa: TWebEdit;
    cboTipoFiltro: TWebComboBox;
    btnFiltroDtSearch: TWebButton;
    btnLimpar: TWebButton;
    btnReindexar: TWebButton;
    pnlCentral: TWebPanel;
    grdHinos: TWebGrid;
    splSplitter: TSplitter;
    pnlPreview: TWebPanel;
    pnlHeaderCard: TWebPanel;
    pbHeaderCard: TPaintBox;
    sbxCards: TScrollBox;
    pnlCardsContainer: TWebPanel;
    pbCards: TPaintBox;
    lblPreview: TWebLabel;
    mmoLetra: TWebMemo;
    pnlStatus: TWebPanel;
    lblContador: TWebLabel;
    btnDesmarcaSelec: TWebButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure PbHeaderCardPaint(Sender: TObject);
    procedure PbCardsPaint(Sender: TObject);
    procedure edtPesquisaChange(Sender: TObject);
    procedure btnFiltroDtSearchClick(Sender: TObject);
    procedure edtPesquisaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdHinosDblClick(Sender: TObject);
    procedure grdHinosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnAbrirPPTClick(Sender: TObject);
    procedure btnImprimirLetraClick(Sender: TObject);
    procedure btnGerarHinoClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnReindexarClick(Sender: TObject);
    procedure btnDesmarcaSelecClick(Sender: TObject);
  private
    FCarregando: Boolean;
    FInicializado: Boolean;
    FBlocosPreview: TList;
    FBmpCardsCache: TBitmap;
    FCacheValido: Boolean;
    FTimerPreview: TTimer;
    FTimerBusca: TTimer;
    FTotalHinariosExistentes: Integer;
    FPrevNumero: string;
    FPrevTitulo: string;
    FPrevAutor: string;
    FPrevHinario: string;
    FPrevTemCoro: Boolean;
    FPrevTotalSlides: Integer;
    FPrevVazioMsg: string;
    FPastasSelecionadas: TStringList;
    FDtIndex: TDtSearchIndex;
    FDtOptions: TDtSearchOptions;
    FHighlightTokens: TStringList;
    FMatchLookupIds: array of Integer;
    FMatchLookupScores: array of Integer;
    FMatchLookupHits: array of Integer;
    FCacheHinosCarregado: Boolean;
    procedure MarcarHinoSelecionado;
    procedure GarantirInicializacaoDados;
    procedure TimerPreviewTimer(Sender: TObject);
    procedure TimerBuscaTimer(Sender: TObject);
    procedure LimparBlocosPreview;
    procedure ProcessarBlocosHino(const ACaminhoPPTX, ALetraFallback: string);
    procedure RecalcularAlturaCards;
    procedure RenderizarCacheCards;
    procedure PreviewMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure AjustarLayoutResponsivo;
    procedure CarregarHinarios;
    procedure AtualizarPreview;
    procedure FiltrarHinos;
    procedure AbrirHinoAtual;
    procedure DataSetAfterScroll(IB_Dataset: TIB_Dataset);
    procedure CarregarCacheHinosSeNecessario(AForcarRecarga: Boolean = False);
    procedure LimparCacheHinos;
    procedure CarregarPreferenciasDtSearch;
    procedure SalvarPreferenciasDtSearch;
    procedure ConfigurarColunasGridBusca(AExibirScore: Boolean);
    procedure CalculateHinoField(Sender: TIB_Statement; ARow: TIB_Row; aField: TIB_Column);
    function LookupMatchMetrics(AIdHino: Integer; out AScorePct, AHits: Integer): Boolean;
    procedure AtualizarStatusHinarios;
    procedure btnLowerThirdOvl3Click(Sender: TObject);
    procedure btnAddAgendaClick(Sender: TObject);
    procedure FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AbrirEditorLayoutHino;
    procedure btnAtemDskClick(Sender: TObject);
    procedure OnAtemEstadoAlterado(Sender: TObject);
    procedure AtualizarBotaoAtemDsk;
  private
    FBtnLowerThirdOvl3: TWebButton;
    FBtnAddAgenda: TWebButton;
    FBtnAtemDsk: TWebButton;
    FPmnAtemDsk: TPopupMenu;
    FBtnMedley: TWebButton;
    procedure btnMedleyClick(Sender: TObject);
    procedure AtualizarBotaoMedley;
    procedure DesmarcarHinoAtual;
  public
    procedure SelecionarHinarioPorNome(const APastaRaw: string);
  end;

var
  FormHinos: TFormHinos;

implementation

uses udmDados, uFormGeradorHino, uWebDialog, uFormImpressaoHino, uAbas,
  uTextoUtils, uHinoParser, uFormEditorHino,
     uFormFiltroHinariosDtSearch, uFormExibicao, uVMixContracts, uGtTitler,
     uHinoSlideEngine, uFormApresentadorHino, uProjectionManager,
     uHistoricoCultoService, uFormAgendaCulto, uAtemSwitcher;

{$R *.dfm}

{ TCardBlocoHino }

constructor TCardBlocoHino.Create;
begin
  inherited Create;
  Linhas := TStringList.Create;
  IsCoro := False;
  IndiceEstrofe := 0;
  SlideInicio := 0;
  SlideFim := 0;
  RectH := 60;
end;

destructor TCardBlocoHino.Destroy;
begin
  Linhas.Free;
  inherited Destroy;
end;

{ Utilitarios de Extracao Nativa de XML e ZIP (.pptx) em Memoria }

function ConverterUTF8ParaAnsi(const S: string): string;
var
  W: WideString;
begin
  Result := S;
  if Result = '' then Exit;
  W := UTF8Decode(Result);
  if W <> '' then
    Result := AnsiString(W);
end;

function RemoverTagsXMLResiduais(const S: string): string;
var
  I: Integer;
  InTag: Boolean;
begin
  Result := '';
  InTag := False;
  for I := 1 to Length(S) do
  begin
    if S[I] = '<' then
      InTag := True
    else if S[I] = '>' then
      InTag := False
    else if not InTag then
      Result := Result + S[I];
  end;
end;

function FormatarVersoLegivel(const S: string): string;
var
  Limpo, LowerS: string;
begin
  Limpo := Trim(RemoverTagsXMLResiduais(S));
  if Limpo = '' then
  begin
    Result := '';
    Exit;
  end;
  LowerS := AnsiLowerCase(Limpo);
  LowerS[1] := AnsiUpperCase(Copy(LowerS, 1, 1))[1];
  Result := LowerS;
end;

{ TFormHinos }

procedure TFormHinos.FormCreate(Sender: TObject);
begin
  FBlocosPreview := TList.Create;
  FBmpCardsCache := TBitmap.Create;
  FBmpCardsCache.PixelFormat := pf24bit;
  FCacheValido := False;

  FTimerPreview := TTimer.Create(Self);
  FTimerPreview.Enabled := False;
  FTimerPreview.Interval := 60;
  FTimerPreview.OnTimer := TimerPreviewTimer;

  FTimerBusca := TTimer.Create(Self);
  FTimerBusca.Enabled := False;
  FTimerBusca.Interval := 180;
  FTimerBusca.OnTimer := TimerBuscaTimer;

  FTotalHinariosExistentes := 0;
  FInicializado := False;
  FPastasSelecionadas := TStringList.Create;
  FDtIndex := TDtSearchIndex.Create;
  FHighlightTokens := TStringList.Create;
  FCacheHinosCarregado := False;
  FDtOptions := DtDefaultOptions;
  CarregarPreferenciasDtSearch;

  lblPreview.Visible := False;
  mmoLetra.Visible := False;
  pnlPreview.DoubleBuffered := True;
  if pnlHeaderCard <> nil then
    pnlHeaderCard.DoubleBuffered := True;
  if sbxCards <> nil then
  begin
    sbxCards.DoubleBuffered := True;
    sbxCards.VertScrollBar.Tracking := True;
    sbxCards.VertScrollBar.Increment := 36;
  end;
  if pnlCardsContainer <> nil then
    pnlCardsContainer.DoubleBuffered := True;
  Self.OnMouseWheel := PreviewMouseWheel;
  Self.KeyPreview := True;
  Self.OnKeyDown := FormKeyDownHandler;
  AtemSwitcher.AdicionarListener(OnAtemEstadoAlterado);
  AtemSwitcher.ConectarSeConfigurado;
end;

procedure TFormHinos.FormDestroy(Sender: TObject);
begin
  if AtemSwitcherAtivo then
    AtemSwitcher.RemoverListener(OnAtemEstadoAlterado);
  if FTimerBusca <> nil then
  begin
    FTimerBusca.Enabled := False;
    FTimerBusca := nil;
  end;
  if FTimerPreview <> nil then
  begin
    FTimerPreview.Enabled := False;
    FTimerPreview := nil;
  end;
  if (dmDados <> nil) and (dmDados.qrHinos <> nil) then
  begin
    dmDados.qrHinos.AfterScroll := nil;
    dmDados.qrHinos.OnCalculateField := nil;
  end;
  LimparBlocosPreview;
  if FBlocosPreview <> nil then
  begin
    FBlocosPreview.Free;
    FBlocosPreview := nil;
  end;
  if FBmpCardsCache <> nil then
  begin
    FBmpCardsCache.Free;
    FBmpCardsCache := nil;
  end;
  LimparCacheHinos;
  if FDtIndex <> nil then
  begin
    FDtIndex.Free;
    FDtIndex := nil;
  end;
  if FHighlightTokens <> nil then
  begin
    FHighlightTokens.Free;
    FHighlightTokens := nil;
  end;
  if FPastasSelecionadas <> nil then
  begin
    FPastasSelecionadas.Free;
    FPastasSelecionadas := nil;
  end;
end;

procedure TFormHinos.TimerPreviewTimer(Sender: TObject);
begin
  FTimerPreview.Enabled := False;
  AtualizarPreview;
end;

procedure TFormHinos.TimerBuscaTimer(Sender: TObject);
begin
  if FTimerBusca <> nil then
    FTimerBusca.Enabled := False;
  FiltrarHinos;
end;

procedure TFormHinos.GarantirInicializacaoDados;
var
  QtdReindex: Integer;
  ErroReindex: string;
begin
  if FInicializado then Exit;
  if (dmDados = nil) or (dmDados.qrHinos = nil) then Exit;

  FInicializado := True;
  FCarregando := True;
  try
    if dmDados.qrHinos.CalculatedFields.IndexOf('DT_SCORE VARCHAR(8)') < 0 then
    begin
      if dmDados.qrHinos.Active then
        dmDados.qrHinos.Close;
      dmDados.qrHinos.CalculatedFields.Clear;
      dmDados.qrHinos.CalculatedFields.Add('DT_SCORE VARCHAR(8)');
      dmDados.qrHinos.CalculatedFields.Add('DT_HITS VARCHAR(8)');
      dmDados.qrHinos.FieldsDisplayLabel.Values['DT_SCORE'] := 'Score';
      dmDados.qrHinos.FieldsDisplayLabel.Values['DT_HITS']  := 'Hits';
      dmDados.qrHinos.FieldsDisplayWidth.Values['DT_SCORE'] := '64';
      dmDados.qrHinos.FieldsDisplayWidth.Values['DT_HITS']  := '52';
      dmDados.qrHinos.FieldsAlignment.Values['DT_SCORE']    := 'CENTER';
      dmDados.qrHinos.FieldsAlignment.Values['DT_HITS']     := 'RIGHT';
      dmDados.qrHinos.FieldsIndex.Text :=
        'NUMERO' + #13#10 +
        'TITULO' + #13#10 +
        'SELECIONADO' + #13#10 +
        'DT_SCORE' + #13#10 +
        'DT_HITS' + #13#10 +
        'AUTOR' + #13#10 +
        'PASTA';
    end;
    dmDados.qrHinos.OnCalculateField := CalculateHinoField;
    ConfigurarColunasGridBusca(False);

    grdHinos.DataSource := dmDados.dsHinos;

    grdHinos.CampoDestaque := 'SELECIONADO';
    grdHinos.CorDestaqueFundo := RGB(5, 150, 105);   { #059669 Esmeralda sólido }
    grdHinos.CorDestaqueTexto := clWhite;            { #FFFFFF }

    dmDados.qrHinos.AfterScroll := DataSetAfterScroll;

    { Extracao de letra mudou desde a ultima reindexacao: regrava as letras
      uma unica vez para o indice de busca nao ficar com texto antigo. }
    if dmDados.ExtratorLetraDesatualizado then
    begin
      if dmDados.ReindexarHinos(QtdReindex, ErroReindex) then
        CarregarCacheHinosSeNecessario(True)
      else if not dmDados.qrHinos.Active then
        dmDados.qrHinos.Open;
    end;

    CarregarHinarios;
    FiltrarHinos;
    AtualizarPreview;
  finally
    FCarregando := False;
  end;
end;

procedure TFormHinos.LimparBlocosPreview;
var
  I: Integer;
begin
  if FBlocosPreview = nil then Exit;
  for I := 0 to FBlocosPreview.Count - 1 do
    TCardBlocoHino(FBlocosPreview[I]).Free;
  FBlocosPreview.Clear;
  FCacheValido := False;
end;

procedure TFormHinos.PreviewMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  PtPreview: TPoint;
  Step, NovaPos: Integer;
begin
  if (sbxCards = nil) or (not sbxCards.Showing) then Exit;
  PtPreview := pnlPreview.ScreenToClient(MousePos);
  if PtInRect(pnlPreview.ClientRect, PtPreview) then
  begin
    if WheelDelta > 0 then
      Step := -72
    else
      Step := 72;
    NovaPos := sbxCards.VertScrollBar.Position + Step;
    if NovaPos < 0 then NovaPos := 0;
    if NovaPos > sbxCards.VertScrollBar.Range - sbxCards.ClientHeight then
      NovaPos := sbxCards.VertScrollBar.Range - sbxCards.ClientHeight;
    if NovaPos < 0 then NovaPos := 0;
    sbxCards.VertScrollBar.Position := NovaPos;
    Handled := True;
  end;
end;

procedure TFormHinos.ProcessarBlocosHino(const ACaminhoPPTX, ALetraFallback: string);
var
  SlidesExtraidos, LinhasBrutas: TStringList;
  I, NumSlide, EstrofeCount, TotalSlidesPPT: Integer;
  Linha, LinhaLimpa: string;
  EhCoro, DentroCoroMulti: Boolean;
  CardAtual: TCardBlocoHino;
begin
  LimparBlocosPreview;
  FPrevTemCoro := False;
  FPrevTotalSlides := 0;

  SlidesExtraidos := TStringList.Create;
  LinhasBrutas := TStringList.Create;
  try
    { 1. Tenta ler diretamente os slides e cores do arquivo .pptx (instantaneo em memoria) }
    if not uHinoParser.ExtrairSlidesTextoDoPPTX(ACaminhoPPTX, SlidesExtraidos, TotalSlidesPPT, udmDados.G_CaminhoHinos) then
    begin
      { 2. Fallback: usa o texto LETRA_TEXTO gravado no banco Firebird }
      LinhasBrutas.Text := ALetraFallback;
      DentroCoroMulti := False;
      for I := 0 to LinhasBrutas.Count - 1 do
      begin
        Linha := Trim(LinhasBrutas[I]);
        if Linha = '' then Continue;

        { Ignora primeira linha se for duplicata da capa com (Autor...) }
        if (I = 0) and (Pos('(AUTOR', UpperCase(Linha)) > 0) then
          Continue;

        EhCoro := DentroCoroMulti;
        if (Linha <> '') and (Linha[1] = '*') then
        begin
          EhCoro := True;
          DentroCoroMulti := True;
        end;
        if (Linha <> '') and (Linha[Length(Linha)] = '*') then
        begin
          EhCoro := True;
          DentroCoroMulti := False;
        end;

        LinhaLimpa := Trim(StringReplace(Linha, '*', '', [rfReplaceAll]));
        if LinhaLimpa <> '' then
        begin
          if EhCoro then
            SlidesExtraidos.AddObject('*' + LinhaLimpa + '*', TObject(SlidesExtraidos.Count + 2))
          else
            SlidesExtraidos.AddObject(LinhaLimpa, TObject(SlidesExtraidos.Count + 2));
        end;
      end;
      if SlidesExtraidos.Count > 0 then
        TotalSlidesPPT := SlidesExtraidos.Count + 2;
    end;

    FPrevTotalSlides := TotalSlidesPPT;

    { Agrupa os slides em Cards de Estrofes (ate 4 slides/versos por estrofe) e Cards de Coro }
    CardAtual := nil;
    EstrofeCount := 0;

    for I := 0 to SlidesExtraidos.Count - 1 do
    begin
      Linha := Trim(SlidesExtraidos[I]);
      if Linha = '' then Continue;

      NumSlide := Integer(SlidesExtraidos.Objects[I]);
      if NumSlide <= 0 then NumSlide := I + 2;

      EhCoro := (Length(Linha) >= 2) and (Linha[1] = '*') and (Linha[Length(Linha)] = '*');
      LinhaLimpa := Trim(StringReplace(Linha, '*', '', [rfReplaceAll]));
      if LinhaLimpa = '' then Continue;

      if EhCoro then
        FPrevTemCoro := True;

      if (CardAtual = nil) or
         (CardAtual.IsCoro <> EhCoro) or
         ((not EhCoro) and (CardAtual.Linhas.Count >= 4)) then
      begin
        CardAtual := TCardBlocoHino.Create;
        CardAtual.IsCoro := EhCoro;
        CardAtual.SlideInicio := NumSlide;
        CardAtual.SlideFim := NumSlide;
        if not EhCoro then
        begin
          Inc(EstrofeCount);
          CardAtual.IndiceEstrofe := EstrofeCount;
        end;
        FBlocosPreview.Add(CardAtual);
      end
      else
      begin
        CardAtual.SlideFim := NumSlide;
      end;

      CardAtual.Linhas.Add(FormatarVersoLegivel(LinhaLimpa));
    end;
  finally
    LinhasBrutas.Free;
    SlidesExtraidos.Free;
  end;
end;

procedure TFormHinos.RecalcularAlturaCards;
var
  I, J, CardW, TextW, TotalH, CardH, HLinha: Integer;
  Card: TCardBlocoHino;
  RCalc: TRect;
  S: string;
begin
  if (sbxCards = nil) or (pnlCardsContainer = nil) or (pbCards = nil) or (FBlocosPreview = nil) then Exit;

  CardW := sbxCards.ClientWidth - 24;
  if CardW < 160 then CardW := 160;
  TextW := CardW - 28;

  pbCards.Canvas.Font.Name := ObterNomeFonte;
  pbCards.Canvas.Font.Size := 9;

  TotalH := 12;
  for I := 0 to FBlocosPreview.Count - 1 do
  begin
    Card := TCardBlocoHino(FBlocosPreview[I]);
    if Card.IsCoro then
      pbCards.Canvas.Font.Style := [fsBold]
    else
      pbCards.Canvas.Font.Style := [];

    CardH := 36; // Topo do card (badge da estrofe/coro) + padding inferior
    for J := 0 to Card.Linhas.Count - 1 do
    begin
      S := Card.Linhas[J];
      RCalc := Rect(0, 0, TextW, 0);
      DrawText(pbCards.Canvas.Handle, PChar(S), Length(S), RCalc,
        DT_LEFT or DT_WORDBREAK or DT_CALCRECT);
      HLinha := RCalc.Bottom - RCalc.Top;
      if HLinha < 18 then HLinha := 18;
      Inc(CardH, HLinha + 4);
    end;
    Inc(CardH, 6);
    Card.RectH := CardH;
    Inc(TotalH, CardH + 10);
  end;

  if TotalH < sbxCards.ClientHeight then
    TotalH := sbxCards.ClientHeight;

  pnlCardsContainer.Left := 0;
  pnlCardsContainer.Top := -sbxCards.VertScrollBar.Position;
  pnlCardsContainer.Width := sbxCards.ClientWidth;
  pnlCardsContainer.Height := TotalH;

  RenderizarCacheCards;
end;

procedure DrawVersoComDestaques(ACanvas: TCanvas; const AVerso: string;
  const ALineR: TRect; ATokens: TStrings; const AOpts: TDtSearchOptions);
var
  CurX, CurY, LineH, WPos, WLen, SegStart, K, SegW, SpaceW: Integer;
  TokStr, ExactTok, FoldTok, SpacePart: string;
  MatchTok, IsWordCh: Boolean;
  OrigStyle: TFontStyles;
  OrigColor: TColor;
  HiliteR: TRect;
  B: Byte;
begin
  CurX := ALineR.Left;
  CurY := ALineR.Top;
  LineH := ACanvas.TextHeight('Ag');
  if LineH < 15 then LineH := 15;
  OrigStyle := ACanvas.Font.Style;
  OrigColor := ACanvas.Font.Color;

  WPos := 1;
  WLen := Length(AVerso);
  while WPos <= WLen do
  begin
    SegStart := WPos;
    while (WPos <= WLen) and (AVerso[WPos] > ' ') do
      Inc(WPos);
    TokStr := Copy(AVerso, SegStart, WPos - SegStart);
    SpacePart := '';
    while (WPos <= WLen) and (AVerso[WPos] <= ' ') do
    begin
      SpacePart := SpacePart + ' ';
      Inc(WPos);
    end;
    if TokStr <> '' then
    begin
      ExactTok := '';
      for K := 1 to Length(TokStr) do
      begin
        B := Byte(TokStr[K]);
        IsWordCh := ((TokStr[K] >= 'a') and (TokStr[K] <= 'z')) or
                    ((TokStr[K] >= 'A') and (TokStr[K] <= 'Z')) or
                    ((TokStr[K] >= '0') and (TokStr[K] <= '9')) or
                    ((B >= 192) and (B <> 215) and (B <> 247)) or
                    (B in [138, 140, 142, 154, 156, 158, 159]);
        if IsWordCh then
          ExactTok := ExactTok + TokStr[K];
      end;

      FoldTok := DtFoldWord(ExactTok);
      ExactTok := DtLowerKeepAccents(ExactTok);
      MatchTok := False;
      if FoldTok <> '' then
        for K := 0 to ATokens.Count - 1 do
          if DtTokenMatchesHighlight(ExactTok, FoldTok, ATokens[K], AOpts) then
          begin
            MatchTok := True;
            Break;
          end;

      if MatchTok then
        ACanvas.Font.Style := OrigStyle + [fsBold]
      else
        ACanvas.Font.Style := OrigStyle;
      SegW := ACanvas.TextWidth(TokStr);

      if (CurX > ALineR.Left) and (CurX + SegW > ALineR.Right) then
      begin
        CurX := ALineR.Left;
        Inc(CurY, LineH);
      end;

      if MatchTok then
      begin
        HiliteR := Rect(CurX - 1, CurY - 1, CurX + SegW + 2, CurY + LineH + 1);
        ACanvas.Brush.Color := RGB(254, 240, 138); // Amarelo dtSearch (#FEF08A)
        ACanvas.Brush.Style := bsSolid;
        ACanvas.FillRect(HiliteR);
        ACanvas.Brush.Style := bsClear;
        ACanvas.Font.Style := OrigStyle + [fsBold];
        ACanvas.Font.Color := RGB(15, 23, 42);
        ACanvas.TextOut(CurX, CurY, TokStr);
        ACanvas.Font.Style := OrigStyle;
        ACanvas.Font.Color := OrigColor;
      end
      else
        ACanvas.TextOut(CurX, CurY, TokStr);

      SpaceW := 0;
      if SpacePart <> '' then
        SpaceW := ACanvas.TextWidth(SpacePart);
      Inc(CurX, SegW + SpaceW);
      if MatchTok and (SpacePart <> '') then
        Inc(CurX, 2);
    end;
  end;
end;

procedure TFormHinos.RenderizarCacheCards;
var
  C: TCanvas;
  R, CardR, BadgeR, LineR, BarR: TRect;
  I, J, Y, LineY, HLinha, BadgeW, W, H: Integer;
  Card: TCardBlocoHino;
  BadgeCaption, SlideCaption, Verso: string;
begin
  if (FBmpCardsCache = nil) or (pnlCardsContainer = nil) then Exit;

  W := pnlCardsContainer.Width;
  H := pnlCardsContainer.Height;
  if W < 100 then W := 320;
  if H < 100 then H := 400;
  if H > 16000 then H := 16000;

  FBmpCardsCache.Width := W;
  FBmpCardsCache.Height := H;

  C := FBmpCardsCache.Canvas;
  R := Rect(0, 0, W, H);

  { Fundo geral da coluna de cards }
  C.Brush.Color := RGB(248, 250, 252);
  C.Brush.Style := bsSolid;
  C.FillRect(R);

  { Linha divisoria lateral esquerda }
  C.Pen.Color := RGB(226, 232, 240);
  C.Pen.Width := 1;
  C.MoveTo(0, 0);
  C.LineTo(0, R.Bottom);

  if (FBlocosPreview = nil) or (FBlocosPreview.Count = 0) then
  begin
    CardR := Rect(16, 20, R.Right - 16, 110);
    DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(226, 232, 240), 1);
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 9;
    C.Font.Style := [];
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    InflateRect(CardR, -12, -12);
    DrawText(C.Handle, PChar(FPrevVazioMsg), Length(FPrevVazioMsg), CardR,
      DT_CENTER or DT_VCENTER or DT_WORDBREAK);
    FCacheValido := True;
    Exit;
  end;

  Y := 10;
  for I := 0 to FBlocosPreview.Count - 1 do
  begin
    Card := TCardBlocoHino(FBlocosPreview[I]);
    CardR := Rect(12, Y, R.Right - 10, Y + Card.RectH);

    if Card.IsCoro then
    begin
      { Card de CORO / REFRAO: Estilo 1 SaaS Ambar com barra lateral dourada }
      DrawSmoothRoundRect(C, Rect(CardR.Left, CardR.Top + 1, CardR.Right, CardR.Bottom + 1),
        8, clNone, RGB(253, 230, 138), 1);
      DrawSmoothRoundRect(C, CardR, 8, RGB(255, 251, 235), RGB(245, 158, 11), 1);

      { Barra lateral esquerda dourada de destaque }
      BarR := Rect(CardR.Left + 1, CardR.Top + 5, CardR.Left + 6, CardR.Bottom - 5);
      DrawSmoothRoundRect(C, BarR, 2, RGB(217, 119, 6), clNone, 0);

      { Badge superior: CORO / REFRAO }
      BadgeCaption := '* CORO / REFR'#195'O';
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      BadgeW := C.TextWidth(BadgeCaption) + 16;
      BadgeR := Rect(CardR.Left + 14, CardR.Top + 8, CardR.Left + 14 + BadgeW, CardR.Top + 26);
      DrawSmoothRoundRect(C, BadgeR, 5, RGB(253, 230, 138), RGB(245, 158, 11), 1);

      C.Font.Color := RGB(120, 53, 15);
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(BadgeCaption), Length(BadgeCaption), BadgeR,
        DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      { Indicador de Slides no canto superior direito do Card }
      if Card.SlideInicio > 0 then
      begin
        if Card.SlideFim > Card.SlideInicio then
          SlideCaption := Format('Slides %d a %d (Amarelo)', [Card.SlideInicio, Card.SlideFim])
        else
          SlideCaption := Format('Slide %d (Amarelo)', [Card.SlideInicio]);
        C.Font.Size := 8;
        C.Font.Style := [];
        C.Font.Color := RGB(180, 83, 9);
        C.Brush.Style := bsClear;
        C.TextOut(CardR.Right - 12 - C.TextWidth(SlideCaption), CardR.Top + 10, SlideCaption);
      end;

      { Linhas do Coro em Negrito Escuro Ambar }
      C.Font.Size := 9;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(69, 26, 3);
    end
    else
    begin
      { Card de ESTROFE: Estilo 1 SaaS Branco Clean }
      DrawSmoothRoundRect(C, Rect(CardR.Left, CardR.Top + 1, CardR.Right, CardR.Bottom + 1),
        8, clNone, RGB(241, 245, 249), 1);
      DrawSmoothRoundRect(C, CardR, 8, clWhite, RGB(226, 232, 240), 1);

      { Badge superior: Xa ESTROFE }
      BadgeCaption := Format('%d'#170' ESTROFE', [Card.IndiceEstrofe]);
      C.Font.Name := ObterNomeFonte;
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      BadgeW := C.TextWidth(BadgeCaption) + 16;
      BadgeR := Rect(CardR.Left + 12, CardR.Top + 8, CardR.Left + 12 + BadgeW, CardR.Top + 26);
      DrawSmoothRoundRect(C, BadgeR, 5, RGB(239, 246, 255), RGB(191, 219, 254), 1);

      C.Font.Color := RGB(29, 78, 216);
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(BadgeCaption), Length(BadgeCaption), BadgeR,
        DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      { Indicador de Slides no canto superior direito do Card }
      if Card.SlideInicio > 0 then
      begin
        if Card.SlideFim > Card.SlideInicio then
          SlideCaption := Format('Slides %d a %d', [Card.SlideInicio, Card.SlideFim])
        else
          SlideCaption := Format('Slide %d', [Card.SlideInicio]);
        C.Font.Size := 8;
        C.Font.Style := [];
        C.Font.Color := RGB(148, 163, 184);
        C.Brush.Style := bsClear;
        C.TextOut(CardR.Right - 12 - C.TextWidth(SlideCaption), CardR.Top + 10, SlideCaption);
      end;

      { Linhas da Estrofe em Slate-700 }
      C.Font.Size := 9;
      C.Font.Style := [];
      C.Font.Color := RGB(51, 65, 85);
    end;

    { Desenha os versos do bloco (com destaque amarelo dtSearch se houver termos ativos) }
    LineY := CardR.Top + 34;
    for J := 0 to Card.Linhas.Count - 1 do
    begin
      Verso := Card.Linhas[J];
      LineR := Rect(CardR.Left + 14, LineY, CardR.Right - 12, LineY + 100);
      DrawText(C.Handle, PChar(Verso), Length(Verso), LineR,
        DT_LEFT or DT_WORDBREAK or DT_CALCRECT);
      HLinha := LineR.Bottom - LineR.Top;
      if HLinha < 18 then HLinha := 18;

      LineR.Right := CardR.Right - 12;
      LineR.Bottom := LineY + HLinha;
      C.Brush.Style := bsClear;
      if (FHighlightTokens <> nil) and (FHighlightTokens.Count > 0) then
        DrawVersoComDestaques(C, Verso, LineR, FHighlightTokens, FDtOptions)
      else
        DrawText(C.Handle, PChar(Verso), Length(Verso), LineR, DT_LEFT or DT_WORDBREAK);
      Inc(LineY, HLinha + 4);
    end;

    Inc(Y, Card.RectH + 10);
  end;

  FCacheValido := True;
end;

procedure TFormHinos.PbHeaderCardPaint(Sender: TObject);
var
  C: TCanvas;
  R, NumR, CoroR, TitR: TRect;
  NumW, CoroW, RightLimit: Integer;
  SubInfo, SlidesInfo, BadgeTxt: string;
begin
  GarantirInicializacaoDados;
  C := pbHeaderCard.Canvas;
  R := pbHeaderCard.ClientRect;

  { Fundo Slate-50 com borda inferior e esquerda }
  C.Brush.Color := RGB(248, 250, 252);
  C.Brush.Style := bsSolid;
  C.FillRect(R);

  C.Pen.Color := RGB(226, 232, 240);
  C.Pen.Width := 1;
  C.MoveTo(0, 0);
  C.LineTo(0, R.Bottom);
  C.MoveTo(0, R.Bottom - 1);
  C.LineTo(R.Right, R.Bottom - 1);

  if FPrevTitulo = '' then
  begin
    C.Font.Name := ObterNomeFonte;
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    C.TextOut(14, 22, 'Pr'#233'-visualiza'#231#227'o do Hino');
    Exit;
  end;

  RightLimit := R.Right - 12;

  { Badge Direito: Contem Coro ou Apenas Estrofes }
  C.Font.Name := ObterNomeFonte;
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if FPrevTemCoro then
  begin
    BadgeTxt := '* CONT'#201'M CORO';
    CoroW := C.TextWidth(BadgeTxt) + 16;
    CoroR := Rect(RightLimit - CoroW, 10, RightLimit, 28);
    DrawSmoothRoundRect(C, CoroR, 9, RGB(254, 243, 199), RGB(245, 158, 11), 1);
    C.Font.Color := RGB(146, 64, 14);
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(BadgeTxt), Length(BadgeTxt), CoroR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightLimit := CoroR.Left - 8;
  end
  else
  begin
    BadgeTxt := 'SEM CORO';
    CoroW := C.TextWidth(BadgeTxt) + 14;
    CoroR := Rect(RightLimit - CoroW, 10, RightLimit, 28);
    DrawSmoothRoundRect(C, CoroR, 9, RGB(241, 245, 249), RGB(203, 213, 225), 1);
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(BadgeTxt), Length(BadgeTxt), CoroR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightLimit := CoroR.Left - 8;
  end;

  { Quantidade de slides no canto inferior direito do header }
  if FPrevTotalSlides > 0 then
  begin
    SlidesInfo := Format('%d slides', [FPrevTotalSlides]);
    C.Font.Size := 8;
    C.Font.Style := [];
    C.Font.Color := RGB(148, 163, 184);
    C.Brush.Style := bsClear;
    C.TextOut(R.Right - 12 - C.TextWidth(SlidesInfo), 38, SlidesInfo);
  end;

  { Badge Azul do Numero do Hino }
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  NumW := C.TextWidth(FPrevNumero) + 14;
  if NumW < 34 then NumW := 34;
  NumR := Rect(12, 10, 12 + NumW, 29);
  DrawSmoothRoundRect(C, NumR, 5, RGB(37, 99, 235), RGB(29, 78, 216), 1);
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(FPrevNumero), Length(FPrevNumero), NumR,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Titulo do Hino }
  C.Font.Size := 10;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(15, 23, 42);
  TitR := Rect(NumR.Right + 8, 10, RightLimit, 30);
  DrawText(C.Handle, PChar(FPrevTitulo), Length(FPrevTitulo), TitR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  { Subtitulo: Autor + Hinario }
  SubInfo := 'Autor: ' + FPrevAutor;
  if FPrevHinario <> '' then
    SubInfo := SubInfo + '  ' + #149 + '  ' + FPrevHinario;

  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(100, 116, 139);
  TitR := Rect(12, 36, R.Right - 72, 54);
  DrawText(C.Handle, PChar(SubInfo), Length(SubInfo), TitR,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

procedure TFormHinos.PbCardsPaint(Sender: TObject);
var
  ClipR: TRect;
begin
  GarantirInicializacaoDados;
  if (FBmpCardsCache = nil) then Exit;

  if (not FCacheValido) or
     (FBmpCardsCache.Width <> pbCards.Width) or
     (FBmpCardsCache.Height <> pbCards.Height) then
    RenderizarCacheCards;

  ClipR := pbCards.Canvas.ClipRect;
  if (ClipR.Right > ClipR.Left) and (ClipR.Bottom > ClipR.Top) then
  begin
    BitBlt(pbCards.Canvas.Handle, ClipR.Left, ClipR.Top,
      ClipR.Right - ClipR.Left, ClipR.Bottom - ClipR.Top,
      FBmpCardsCache.Canvas.Handle, ClipR.Left, ClipR.Top, SRCCOPY);
  end
  else
  begin
    BitBlt(pbCards.Canvas.Handle, 0, 0, pbCards.Width, pbCards.Height,
      FBmpCardsCache.Canvas.Handle, 0, 0, SRCCOPY);
  end;
end;

procedure TFormHinos.FormShow(Sender: TObject);
begin
  AjustarLayoutResponsivo;
  GarantirInicializacaoDados;
  AtualizarBotaoMedley;
  if edtPesquisa.CanFocus then
    edtPesquisa.SetFocus;
end;

procedure TFormHinos.FormResize(Sender: TObject);
begin
  AjustarLayoutResponsivo;
  GarantirInicializacaoDados;
  if FBlocosPreview <> nil then
  begin
    RecalcularAlturaCards;
    if pbHeaderCard <> nil then pbHeaderCard.Invalidate;
    if pbCards <> nil then pbCards.Invalidate;
  end;
end;

procedure TFormHinos.LimparCacheHinos;
begin
  if FDtIndex <> nil then
    FDtIndex.Clear;
  SetLength(FMatchLookupIds, 0);
  SetLength(FMatchLookupScores, 0);
  SetLength(FMatchLookupHits, 0);
  FCacheHinosCarregado := False;
end;

procedure TFormHinos.CarregarPreferenciasDtSearch;
var
  Ini: TIniFile;
  ModoInt, SortInt: Integer;
begin
  FDtOptions := DtDefaultOptions;
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  try
    Ini := TIniFile.Create(dmDados.IniFileName);
    try
      FDtOptions.SemAcentos    := Ini.ReadInteger('FILTROS_HINOS', 'SemAcentos', 1) <> 0;
      FDtOptions.UsarSinonimos := Ini.ReadInteger('FILTROS_HINOS', 'UsarSinonimos', 0) <> 0;
      FDtOptions.UsarStemming  := Ini.ReadInteger('FILTROS_HINOS', 'UsarStemming', 0) <> 0;
      ModoInt := Ini.ReadInteger('FILTROS_HINOS', 'ModoBusca', 0);
      if (ModoInt >= 0) and (ModoInt <= 3) then
        FDtOptions.Mode := TDtSearchMode(ModoInt);
      FDtOptions.Fuzziness := Ini.ReadInteger('FILTROS_HINOS', 'Fuzziness', 0);
      if (FDtOptions.Fuzziness < 0) or (FDtOptions.Fuzziness > 3) then
        FDtOptions.Fuzziness := 0;
      SortInt := Ini.ReadInteger('FILTROS_HINOS', 'SortMode', 0);
      if (SortInt >= 0) and (SortInt <= 2) then
        FDtOptions.SortMode := TDtSortMode(SortInt);
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure TFormHinos.SalvarPreferenciasDtSearch;
var
  Ini: TIniFile;
begin
  if (dmDados = nil) or (dmDados.IniFileName = '') then Exit;
  try
    Ini := TIniFile.Create(dmDados.IniFileName);
    try
      Ini.WriteInteger('FILTROS_HINOS', 'SemAcentos', Ord(FDtOptions.SemAcentos));
      Ini.WriteInteger('FILTROS_HINOS', 'UsarSinonimos', Ord(FDtOptions.UsarSinonimos));
      Ini.WriteInteger('FILTROS_HINOS', 'UsarStemming', Ord(FDtOptions.UsarStemming));
      Ini.WriteInteger('FILTROS_HINOS', 'ModoBusca', Ord(FDtOptions.Mode));
      Ini.WriteInteger('FILTROS_HINOS', 'Fuzziness', FDtOptions.Fuzziness);
      Ini.WriteInteger('FILTROS_HINOS', 'SortMode', Ord(FDtOptions.SortMode));
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure TFormHinos.ConfigurarColunasGridBusca(AExibirScore: Boolean);
begin
  if (dmDados = nil) or (dmDados.qrHinos = nil) then Exit;
  if AExibirScore then
  begin
    dmDados.qrHinos.FieldsVisible.Values['DT_SCORE'] := 'TRUE';
    dmDados.qrHinos.FieldsVisible.Values['DT_HITS']  := 'TRUE';
  end
  else
  begin
    dmDados.qrHinos.FieldsVisible.Values['DT_SCORE'] := 'FALSE';
    dmDados.qrHinos.FieldsVisible.Values['DT_HITS']  := 'FALSE';
  end;
end;

function TFormHinos.LookupMatchMetrics(AIdHino: Integer;
  out AScorePct, AHits: Integer): Boolean;
var
  Lo, Hi, Mid, MidVal: Integer;
begin
  Result := False;
  AScorePct := 0;
  AHits := 0;
  Lo := 0;
  Hi := Length(FMatchLookupIds) - 1;
  while Lo <= Hi do
  begin
    Mid := (Lo + Hi) div 2;
    MidVal := FMatchLookupIds[Mid];
    if MidVal = AIdHino then
    begin
      AScorePct := FMatchLookupScores[Mid];
      AHits := FMatchLookupHits[Mid];
      Result := True;
      Exit;
    end
    else if MidVal < AIdHino then
      Lo := Mid + 1
    else
      Hi := Mid - 1;
  end;
end;

procedure TFormHinos.CalculateHinoField(Sender: TIB_Statement;
  ARow: TIB_Row; aField: TIB_Column);
var
  ColId: TIB_Column;
  ScorePct, Hits: Integer;
begin
  if (ARow = nil) or (aField = nil) then Exit;
  if (aField.FieldName <> 'DT_SCORE') and (aField.FieldName <> 'DT_HITS') then Exit;

  ColId := nil;
  if ARow.GetByName('ID_HINO', ColId) and (ColId <> nil) and
    LookupMatchMetrics(ColId.AsInteger, ScorePct, Hits) then
  begin
    if aField.FieldName = 'DT_SCORE' then
      aField.AsString := IntToStr(ScorePct) + '%'
    else
      aField.AsString := IntToStr(Hits);
  end
  else
    aField.AsString := '';
end;

procedure TFormHinos.CarregarCacheHinosSeNecessario(AForcarRecarga: Boolean);
var
  qr: TIB_Query;
  ListPastas: TStringList;
  PastaStr: string;
begin
  if FCacheHinosCarregado and (not AForcarRecarga) then Exit;
  LimparCacheHinos;

  ListPastas := TStringList.Create;
  ListPastas.Sorted := True;
  ListPastas.Duplicates := dupIgnore;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS ORDER BY NUMERO, TITULO';
    qr.Open;
    while not qr.Eof do
    begin
      PastaStr := Trim(qr.FieldByName('PASTA').AsString);
      FDtIndex.AddDocument(
        qr.FieldByName('ID_HINO').AsInteger,
        qr.FieldByName('NUMERO').AsString,
        qr.FieldByName('TITULO').AsString,
        qr.FieldByName('AUTOR').AsString,
        PastaStr,
        qr.FieldByName('CAMINHO_ARQUIVO').AsString,
        qr.FieldByName('LETRA_TEXTO').AsString
      );

      if PastaStr <> '' then
        ListPastas.Add(PastaStr);

      qr.Next;
    end;
    qr.Close;
    FTotalHinariosExistentes := ListPastas.Count;
    FCacheHinosCarregado := True;
  finally
    qr.Free;
    ListPastas.Free;
  end;
end;

procedure TFormHinos.AtualizarStatusHinarios;
begin
  if btnFiltroDtSearch = nil then Exit;

  if (FPastasSelecionadas.Count = 0) or
     ((FTotalHinariosExistentes > 0) and (FPastasSelecionadas.Count >= FTotalHinariosExistentes)) then
  begin
    btnFiltroDtSearch.Caption := 'Hin'#225'rios: Todos [F3]';
    btnFiltroDtSearch.ButtonStyle := wbsSecondary;
  end
  else if FPastasSelecionadas.Count = 1 then
  begin
    btnFiltroDtSearch.Caption := 'Hin'#225'rio: ' + Copy(FPastasSelecionadas[0], 1, 16) + '... [F3]';
    btnFiltroDtSearch.ButtonStyle := wbsPrimary;
  end
  else
  begin
    btnFiltroDtSearch.Caption := Format('Hin'#225'rios: %d Sel. [F3]', [FPastasSelecionadas.Count]);
    btnFiltroDtSearch.ButtonStyle := wbsPrimary;
  end;
end;

procedure TFormHinos.btnFiltroDtSearchClick(Sender: TObject);
var
  TextoPipe: string;
  I, ModoInt, SortInt: Integer;
begin
  CarregarCacheHinosSeNecessario;
  ModoInt := Ord(FDtOptions.Mode);
  SortInt := Ord(FDtOptions.SortMode);
  if TFormFiltroHinariosDtSearch.Executar(edtPesquisa, FDtIndex, FPastasSelecionadas,
    FDtOptions.SemAcentos, FDtOptions.UsarSinonimos, FDtOptions.UsarStemming,
    ModoInt, FDtOptions.Fuzziness, SortInt) then
  begin
    if (ModoInt >= 0) and (ModoInt <= 3) then
      FDtOptions.Mode := TDtSearchMode(ModoInt);
    if (SortInt >= 0) and (SortInt <= 2) then
      FDtOptions.SortMode := TDtSortMode(SortInt);
    SalvarPreferenciasDtSearch;
    AtualizarStatusHinarios;

    // Se marcou todos os hinarios existentes, salva vazio para indicar "Todos os Hinarios"
    if (FTotalHinariosExistentes > 0) and (FPastasSelecionadas.Count >= FTotalHinariosExistentes) then
      TextoPipe := ''
    else
    begin
      TextoPipe := '';
      for I := 0 to FPastasSelecionadas.Count - 1 do
      begin
        if TextoPipe <> '' then TextoPipe := TextoPipe + '|';
        TextoPipe := TextoPipe + FPastasSelecionadas[I];
      end;
    end;

    if dmDados <> nil then
      dmDados.SalvarHinariosSelecionados(TextoPipe);

    FiltrarHinos;
    if edtPesquisa.CanFocus then
      edtPesquisa.SetFocus;
  end;
end;

procedure TFormHinos.AjustarLayoutResponsivo;
var
  MargemDir, EspacoEntre, AtemBtnW, Excesso, NovaPesqW: Integer;
begin
  if (pnlHeader = nil) or (btnAbrirPPT = nil) or 
     (btnGerarHino = nil) or (btnImprimirLetra = nil) then Exit;

  MargemDir := 16;
  EspacoEntre := 8;

  // Desativa akRight nativo para controle matematico pixel-perfect
  btnAbrirPPT.Anchors := [akTop, akLeft];
  btnGerarHino.Anchors := [akTop, akLeft];
  btnImprimirLetra.Anchors := [akTop, akLeft];

  if FBtnLowerThirdOvl3 = nil then
  begin
    FBtnLowerThirdOvl3 := TWebButton.Create(Self);
    FBtnLowerThirdOvl3.Parent := pnlHeader;
    FBtnLowerThirdOvl3.Top := btnImprimirLetra.Top;
    FBtnLowerThirdOvl3.Height := btnImprimirLetra.Height;
    FBtnLowerThirdOvl3.Anchors := [akTop, akLeft];
    FBtnLowerThirdOvl3.ButtonStyle := wbsAmber;
    FBtnLowerThirdOvl3.Caption := 'Lower-Third Ovl 3';
    FBtnLowerThirdOvl3.OnClick := btnLowerThirdOvl3Click;
  end;

  if FBtnAddAgenda = nil then
  begin
    FBtnAddAgenda := TWebButton.Create(Self);
    FBtnAddAgenda.Parent := pnlHeader;
    FBtnAddAgenda.Top := btnImprimirLetra.Top;
    FBtnAddAgenda.Height := btnImprimirLetra.Height;
    FBtnAddAgenda.Anchors := [akTop, akLeft];
    FBtnAddAgenda.ButtonStyle := wbsGhostBlue;
    FBtnAddAgenda.Caption := '+ Agenda';
    FBtnAddAgenda.OnClick := btnAddAgendaClick;
  end;

  // Em resolucoes menores ou janelas abaixo de 1120px, compacta legendas e larguras
  if pnlHeader.ClientWidth < 1120 then
  begin
    btnAbrirPPT.Width := 155;
    btnAbrirPPT.Caption := 'Abrir Slides [Enter]';
    btnGerarHino.Width := 150;
    btnGerarHino.Caption := '+ Criar Hino [F2]';
    btnImprimirLetra.Width := 140;
    btnImprimirLetra.Caption := 'Imprimir [Ctrl+P]';
    FBtnLowerThirdOvl3.Width := 124;
    FBtnLowerThirdOvl3.Caption := 'GC Ovl 3';
    FBtnAddAgenda.Width := 92;
    FBtnAddAgenda.Caption := '+ Agenda';
  end
  else
  begin
    btnAbrirPPT.Width := 195;
    btnAbrirPPT.Caption := 'Apresentar Hino [Enter]';
    btnGerarHino.Width := 185;
    btnGerarHino.Caption := '+ Criar Hino (.pptx) [F2]';
    btnImprimirLetra.Width := 175;
    btnImprimirLetra.Caption := 'Imprimir Letra [Ctrl+P]';
    FBtnLowerThirdOvl3.Width := 156;
    FBtnLowerThirdOvl3.Caption := 'Lower-Third Ovl 3';
    FBtnAddAgenda.Width := 106;
    FBtnAddAgenda.Caption := '+ Agenda';
  end;

  // Posiciona rigorosamente a partir da margem direita (NUNCA VAI CORTAR)
  btnAbrirPPT.Left := pnlHeader.ClientWidth - MargemDir - btnAbrirPPT.Width;
  btnGerarHino.Left := btnAbrirPPT.Left - EspacoEntre - btnGerarHino.Width;
  btnImprimirLetra.Left := btnGerarHino.Left - EspacoEntre - btnImprimirLetra.Width;
  FBtnLowerThirdOvl3.Left := btnImprimirLetra.Left - EspacoEntre - FBtnLowerThirdOvl3.Width;
  FBtnAddAgenda.Left := FBtnLowerThirdOvl3.Left - EspacoEntre - FBtnAddAgenda.Width;

  // Evita sobreposicao do subtitulo nos botoes
  if lblSub <> nil then
  begin
    if lblSub.Left + lblSub.Width > FBtnAddAgenda.Left - 10 then
    begin
      if FBtnAddAgenda.Left - lblSub.Left - 10 > 100 then
        lblSub.Width := FBtnAddAgenda.Left - lblSub.Left - 10;
    end
    else
      lblSub.Width := 520;
  end;

  // Ajuste da barra de filtros para telas menores
  if (pnlFiltros <> nil) and (edtPesquisa <> nil) and
     (cboTipoFiltro <> nil) and (btnFiltroDtSearch <> nil) and (btnLimpar <> nil) and (btnReindexar <> nil) then
  begin
    if pnlFiltros.ClientWidth < 1050 then
    begin
      edtPesquisa.Width := 220;
      cboTipoFiltro.Width := 120;
      btnFiltroDtSearch.Width := 170;
    end
    else
    begin
      edtPesquisa.Width := 300;
      cboTipoFiltro.Width := 130;
      btnFiltroDtSearch.Width := 205;
    end;

    cboTipoFiltro.Left := edtPesquisa.Left + edtPesquisa.Width + 8;
    btnFiltroDtSearch.Left := cboTipoFiltro.Left + cboTipoFiltro.Width + 10;
    btnLimpar.Left := btnFiltroDtSearch.Left + btnFiltroDtSearch.Width + 8;
    btnReindexar.Left := btnLimpar.Left + btnLimpar.Width + 6;

    { Selecao de hinos: Desmarcar + Medley logo apos o Reindexar }
    if FBtnMedley = nil then
    begin
      FBtnMedley := TWebButton.Create(Self);
      FBtnMedley.Parent := pnlFiltros;
      FBtnMedley.Top := btnDesmarcaSelec.Top;
      FBtnMedley.Height := btnDesmarcaSelec.Height;
      FBtnMedley.ButtonStyle := wbsSuccess;
      FBtnMedley.Font.Assign(btnDesmarcaSelec.Font);
      FBtnMedley.Caption := 'Medley (0)';
      FBtnMedley.ShowHint := True;
      FBtnMedley.Hint := 'Abre os hinos marcados (tecla S) em sequ'#234'ncia numa nova aba' + #13#10 +
        'S: marcar  |  Delete: desmarcar o hino  |  Ctrl+Delete: desmarcar todos';
      FBtnMedley.OnClick := btnMedleyClick;
    end;
    FBtnMedley.Width := 112;
    btnDesmarcaSelec.Left := btnReindexar.Left + btnReindexar.Width + 10;
    FBtnMedley.Left := btnDesmarcaSelec.Left + btnDesmarcaSelec.Width + 6;

    if FBtnAtemDsk = nil then
    begin
      FBtnAtemDsk := TWebButton.Create(Self);
      FBtnAtemDsk.Parent := pnlFiltros;
      FBtnAtemDsk.Top := 11;
      FBtnAtemDsk.Height := 32;
      FBtnAtemDsk.CornerRadius := 8;
      FBtnAtemDsk.IconKind := wikLayers;
      FBtnAtemDsk.IconStyle := wisDuotone;
      FBtnAtemDsk.Cursor := crHandPoint;
      FBtnAtemDsk.ShowHint := True;
      FBtnAtemDsk.OnClick := btnAtemDskClick;
      FPmnAtemDsk := CriarMenuPopupAtemDsk(Self, OnAtemEstadoAlterado);
      FBtnAtemDsk.PopupMenu := FPmnAtemDsk;
    end;

    if pnlFiltros.ClientWidth >= 1120 then
      AtemBtnW := 178
    else
      AtemBtnW := 152;
    FBtnAtemDsk.Width := AtemBtnW;
    FBtnAtemDsk.Left := pnlFiltros.ClientWidth - 16 - AtemBtnW;
    if FBtnAtemDsk.Left < FBtnMedley.Left + FBtnMedley.Width + 10 then
    begin
      Excesso := (FBtnMedley.Left + FBtnMedley.Width + 10) - FBtnAtemDsk.Left;
      NovaPesqW := edtPesquisa.Width - Excesso;
      if NovaPesqW < 110 then NovaPesqW := 110;
      edtPesquisa.Width := NovaPesqW;
      cboTipoFiltro.Left := edtPesquisa.Left + edtPesquisa.Width + 8;
      btnFiltroDtSearch.Left := cboTipoFiltro.Left + cboTipoFiltro.Width + 10;
      btnLimpar.Left := btnFiltroDtSearch.Left + btnFiltroDtSearch.Width + 8;
      btnReindexar.Left := btnLimpar.Left + btnLimpar.Width + 6;
      btnDesmarcaSelec.Left := btnReindexar.Left + btnReindexar.Width + 10;
      FBtnMedley.Left := btnDesmarcaSelec.Left + btnDesmarcaSelec.Width + 6;
    end;
    AtualizarBotaoAtemDsk;
  end;
end;

procedure TFormHinos.CarregarHinarios;
var
  Salvo, SubPasta: string;
  P: Integer;
begin
  CarregarCacheHinosSeNecessario;
  FPastasSelecionadas.Clear;
  if dmDados <> nil then
  begin
    Salvo := dmDados.ObterHinariosSelecionados;
    if Salvo <> '' then
    begin
      Salvo := Salvo + '|';
      while Length(Salvo) > 0 do
      begin
        P := Pos('|', Salvo);
        if P <= 0 then Break;
        SubPasta := Trim(Copy(Salvo, 1, P - 1));
        Delete(Salvo, 1, P);
        if (SubPasta <> '') and (FPastasSelecionadas.IndexOf(SubPasta) < 0) then
          FPastasSelecionadas.Add(SubPasta);
      end;
    end;
  end;
  AtualizarStatusHinarios;
end;

procedure TFormHinos.DataSetAfterScroll(IB_Dataset: TIB_Dataset);
begin
  if FCarregando then Exit;

  if (dmDados <> nil) and (dmDados.qrHinos <> nil) and
     dmDados.qrHinos.Active and (not dmDados.qrHinos.IsEmpty) then
  begin
    FPrevNumero  := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
    FPrevTitulo  := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
    FPrevAutor   := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
    if FPrevAutor = '' then FPrevAutor := 'Desconhecido';
    FPrevHinario := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
    if pbHeaderCard <> nil then
      pbHeaderCard.Invalidate;
  end;

  if FTimerPreview <> nil then
  begin
    FTimerPreview.Enabled := False;
    FTimerPreview.Enabled := True;
  end
  else
    AtualizarPreview;
end;

procedure TFormHinos.AtualizarPreview;
var
  TextoLetra, CaminhoArq: string;
begin
  if FBlocosPreview = nil then Exit;

  if not dmDados.qrHinos.Active or dmDados.qrHinos.IsEmpty then
  begin
    LimparBlocosPreview;
    FPrevNumero := '';
    FPrevTitulo := '';
    FPrevAutor := '';
    FPrevHinario := '';
    FPrevTemCoro := False;
    FPrevTotalSlides := 0;
    FPrevVazioMsg := '(Nenhum hino selecionado)';
    mmoLetra.Text := FPrevVazioMsg;
    RecalcularAlturaCards;
    if pbHeaderCard <> nil then pbHeaderCard.Invalidate;
    if pbCards <> nil then pbCards.Invalidate;
    Exit;
  end;

  FPrevNumero  := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
  FPrevTitulo  := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
  FPrevAutor   := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
  FPrevHinario := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
  CaminhoArq   := Trim(dmDados.qrHinos.FieldByName('CAMINHO_ARQUIVO').AsString);
  TextoLetra   := dmDados.qrHinos.FieldByName('LETRA_TEXTO').AsString;

  if FPrevAutor = '' then
    FPrevAutor := 'Desconhecido';

  if Trim(TextoLetra) = '' then
    mmoLetra.Text := '(Letra ainda n'#227'o indexada para este arquivo PowerPoint)'
  else
    mmoLetra.Text := TextoLetra;

  ProcessarBlocosHino(CaminhoArq, TextoLetra);
  if FBlocosPreview.Count = 0 then
    FPrevVazioMsg := '(Letra ainda n'#227'o indexada para este arquivo PowerPoint)';

  if sbxCards <> nil then
    sbxCards.VertScrollBar.Position := 0;

  RecalcularAlturaCards;
  if pbHeaderCard <> nil then pbHeaderCard.Invalidate;
  if pbCards <> nil then pbCards.Invalidate;
end;

procedure SortMetricsLookup(var AIds, AScores, AHits: array of Integer; L, R: Integer);
var
  I, J, Pivot, TmpId, TmpScore, TmpHits: Integer;
begin
  if L >= R then Exit;
  I := L;
  J := R;
  Pivot := AIds[(L + R) div 2];
  repeat
    while AIds[I] < Pivot do Inc(I);
    while AIds[J] > Pivot do Dec(J);
    if I <= J then
    begin
      if I <> J then
      begin
        TmpId := AIds[I];       AIds[I] := AIds[J];       AIds[J] := TmpId;
        TmpScore := AScores[I]; AScores[I] := AScores[J]; AScores[J] := TmpScore;
        TmpHits := AHits[I];    AHits[I] := AHits[J];     AHits[J] := TmpHits;
      end;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if L < J then SortMetricsLookup(AIds, AScores, AHits, L, J);
  if I < R then SortMetricsLookup(AIds, AScores, AHits, I, R);
end;

function BuildRankOrderClause(const AResults: TDtSearchResultArray; AMatchCount: Integer): string;
var
  LimitRank, StartIdx, EndIdx, I: Integer;
  ChunkWhens, CoalesceParts: string;
begin
  // Ordenacao fiel por relevancia dtSearch via COALESCE de blocos CASE planos (profundidade 1)
  LimitRank := AMatchCount;
  if LimitRank > 500 then
    LimitRank := 500;
  if LimitRank <= 0 then
  begin
    Result := 'NUMERO, TITULO';
    Exit;
  end;

  CoalesceParts := '';
  StartIdx := 0;
  while StartIdx < LimitRank do
  begin
    EndIdx := StartIdx + 124;
    if EndIdx >= LimitRank then
      EndIdx := LimitRank - 1;

    ChunkWhens := 'CASE ID_HINO ';
    for I := StartIdx to EndIdx do
      ChunkWhens := ChunkWhens + 'WHEN ' + IntToStr(AResults[I].IdHino) + ' THEN ' + IntToStr(I) + ' ';
    ChunkWhens := ChunkWhens + 'ELSE NULL END';

    if CoalesceParts <> '' then
      CoalesceParts := CoalesceParts + ', ';
    CoalesceParts := CoalesceParts + ChunkWhens;
    StartIdx := EndIdx + 1;
  end;

  Result := 'COALESCE(' + CoalesceParts + ', 999999), NUMERO, TITULO';
end;

procedure TFormHinos.FiltrarHinos;
var
  Termo, RawBusca, SqlBase, ClSqlIn, IdList, ClSqlPastas, OrderClause, ParseErr, StatusMsg: string;
  I, TotalHitsAll, MatchCount: Integer;
  RestringirPastas: Boolean;
  EscopoPastas: TStringList;
  Results: TDtSearchResultArray;
  StartTick, ElapsedMs: Cardinal;
begin
  if (FTimerBusca <> nil) and FTimerBusca.Enabled then
    FTimerBusca.Enabled := False;

  RawBusca := TrimLeft(edtPesquisa.Text);
  Termo := Trim(RawBusca);
  CarregarCacheHinosSeNecessario;

  // Se o usuario marcou todos os hinarios existentes, equivale a sem restricao
  RestringirPastas := (FPastasSelecionadas.Count > 0) and
                      ((FTotalHinariosExistentes <= 0) or (FPastasSelecionadas.Count < FTotalHinariosExistentes));

  if RestringirPastas then
  begin
    ClSqlPastas := '';
    for I := 0 to FPastasSelecionadas.Count - 1 do
    begin
      if ClSqlPastas <> '' then ClSqlPastas := ClSqlPastas + ', ';
      ClSqlPastas := ClSqlPastas + QuotedStr(FPastasSelecionadas[I]);
    end;
  end;

  if Termo <> '' then
  begin
    case cboTipoFiltro.ItemIndex of
      1: FDtOptions.FieldScope := dfNumero;
      2: FDtOptions.FieldScope := dfTitulo;
      3: FDtOptions.FieldScope := dfLetra;
      4: FDtOptions.FieldScope := dfAutor;
    else
      FDtOptions.FieldScope := dfAny;
    end;

    EscopoPastas := nil;
    if RestringirPastas then
      EscopoPastas := FPastasSelecionadas;

    StartTick := GetTickCount;
    FDtIndex.Search(RawBusca, FDtOptions, EscopoPastas, Results, TotalHitsAll, ParseErr);
    ElapsedMs := GetTickCount - StartTick;

    if FHighlightTokens <> nil then
      FDtIndex.ExtractHighlightTokens(RawBusca, FDtOptions, FHighlightTokens);

    MatchCount := Length(Results);
    SetLength(FMatchLookupIds, MatchCount);
    SetLength(FMatchLookupScores, MatchCount);
    SetLength(FMatchLookupHits, MatchCount);
    for I := 0 to MatchCount - 1 do
    begin
      FMatchLookupIds[I]    := Results[I].IdHino;
      FMatchLookupScores[I] := Results[I].ScorePercent;
      FMatchLookupHits[I]   := Results[I].HitsCount;
    end;
    if MatchCount > 1 then
      SortMetricsLookup(FMatchLookupIds, FMatchLookupScores, FMatchLookupHits, 0, MatchCount - 1);

    if MatchCount = 0 then
    begin
      SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, SELECIONADO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE 1=0';
    end
    else
    begin
      if FDtOptions.SortMode = dtsHymnNumberTitle then
        OrderClause := 'NUMERO, TITULO'
      else
        OrderClause := BuildRankOrderClause(Results, MatchCount);

      // Clusula ID_HINO IN (...) em blocos de 900 para Firebird 2.5
      SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, SELECIONADO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE ';
      IdList := '';
      ClSqlIn := '';
      for I := 0 to MatchCount - 1 do
      begin
        if IdList <> '' then
          IdList := IdList + ',';
        IdList := IdList + IntToStr(Results[I].IdHino);
        if (((I + 1) mod 900) = 0) or (I = MatchCount - 1) then
        begin
          if ClSqlIn <> '' then
            ClSqlIn := ClSqlIn + ' OR ';
          ClSqlIn := ClSqlIn + 'ID_HINO IN (' + IdList + ')';
          IdList := '';
        end;
      end;
      SqlBase := SqlBase + '(' + ClSqlIn + ') ORDER BY ' + OrderClause;
    end;

    dmDados.qrHinos.DisableControls;
    try
      dmDados.qrHinos.Close;
      ConfigurarColunasGridBusca(True);
      dmDados.qrHinos.SQL.Text := SqlBase;
      dmDados.qrHinos.Open;
    finally
      dmDados.qrHinos.EnableControls;
    end;

    StatusMsg := Format('Encontrados: %d hinos (%d hits)  ' + #149 + '  Modo: %s  ' + #149 + '  %d ms',
      [MatchCount, TotalHitsAll, DtModeToName(FDtOptions.Mode), ElapsedMs]);
    if ParseErr <> '' then
      StatusMsg := StatusMsg + '  [' + ParseErr + ']';
    lblContador.Caption := StatusMsg;
  end
  else
  begin
    if FHighlightTokens <> nil then
      FHighlightTokens.Clear;
    SetLength(FMatchLookupIds, 0);
    SetLength(FMatchLookupScores, 0);
    SetLength(FMatchLookupHits, 0);

    SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, SELECIONADO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE 1=1 ';
    if RestringirPastas then
      SqlBase := SqlBase + ' AND PASTA IN (' + ClSqlPastas + ')';
    SqlBase := SqlBase + ' ORDER BY NUMERO, TITULO';

    dmDados.qrHinos.DisableControls;
    try
      dmDados.qrHinos.Close;
      ConfigurarColunasGridBusca(False);
      dmDados.qrHinos.SQL.Text := SqlBase;
      dmDados.qrHinos.Open;
    finally
      dmDados.qrHinos.EnableControls;
    end;

    lblContador.Caption := Format('Total de Hinos Exibidos: %d', [dmDados.qrHinos.RecordCount]);
  end;

  if dmDados.qrHinos.IsEmpty then
    AtualizarPreview
  else if FTimerPreview <> nil then
  begin
    FTimerPreview.Enabled := False;
    FTimerPreview.Enabled := True;
  end;
end;

procedure TFormHinos.AbrirHinoAtual;
var
  IdHino: Integer;
  CaminhoArquivo, Numero, Titulo, Autor, Hinario, LetraTexto: string;
  Cfg: THinoConfigGeral;
begin
  if not dmDados.qrHinos.Active or dmDados.qrHinos.IsEmpty then
  begin
    WebAlerta('Nenhum hino selecionado na lista para abrir!', 'Selecione um Hino', wdkInfo);
    Exit;
  end;

  IdHino := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;
  Numero := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
  Titulo := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
  Autor := '';
  if dmDados.qrHinos.FindField('AUTOR') <> nil then
    Autor := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
  Hinario := '';
  if dmDados.qrHinos.FindField('PASTA') <> nil then
    Hinario := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
  CaminhoArquivo := Trim(dmDados.qrHinos.FieldByName('CAMINHO_ARQUIVO').AsString);
  LetraTexto := '';
  if dmDados.qrHinos.FindField('LETRA_TEXTO') <> nil then
    LetraTexto := dmDados.qrHinos.FieldByName('LETRA_TEXTO').AsString;

  Cfg := LerConfigApresentacaoHinos;
  if Cfg.UsarApresentadorNativo then
  begin
    AbrirApresentadorHinoEmAba(IdHino, CaminhoArquivo, Numero, Titulo, Autor,
      Hinario, LetraTexto);
    Exit;
  end;

  if not dmDados.AbrirArquivoPowerPoint(CaminhoArquivo) then
  begin
    WebErro('N'#227'o foi poss'#237'vel abrir o arquivo PowerPoint:' + #13#10 + CaminhoArquivo +
            #13#10#13#10 + 'Verifique se o Microsoft PowerPoint est'#225' instalado.',
            'Erro ao Abrir Hino');
  end
  else
    RegistrarHistoricoCulto('HINO', 'ABRIU_PPT_HINO',
      Trim(Numero + ' - ' + Titulo),
      'PowerPoint Externo | ' + Hinario + ' | ' + Autor,
      LetraTexto, IdHino, CaminhoArquivo);
end;

procedure TFormHinos.edtPesquisaChange(Sender: TObject);
begin
  if FCarregando then Exit;

  // Se o texto foi limpo, pesquisa imediatamente para restaurar a lista
  if Trim(edtPesquisa.Text) = '' then
  begin
    if FTimerBusca <> nil then
      FTimerBusca.Enabled := False;
    FiltrarHinos;
  end
  else
  begin
    // Durante a digitacao: ativa o debounce para digitaÃ§Ã£o instantanea sem travar o teclado
    if FTimerBusca <> nil then
    begin
      FTimerBusca.Enabled := False;
      FTimerBusca.Enabled := True;
    end
    else
      FiltrarHinos;
  end;
end;

procedure TFormHinos.edtPesquisaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if (FTimerBusca <> nil) and FTimerBusca.Enabled then
    begin
      FTimerBusca.Enabled := False;
      FiltrarHinos;
    end;
    AbrirHinoAtual;
  end
  else if Key = VK_DOWN then
  begin
    if (FTimerBusca <> nil) and FTimerBusca.Enabled then
    begin
      FTimerBusca.Enabled := False;
      FiltrarHinos;
    end;
    grdHinos.SetFocus;
  end
  else if ((Key = VK_F3) and (Shift = [])) or
          ((Key = Ord('F')) and (ssCtrl in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    btnFiltroDtSearchClick(nil);
  end
  else if (Key = VK_F4) and (Shift = []) then
  begin
    Key := 0;
    AbrirEditorLayoutHino;
  end
  else if (Key = VK_F2) and (Shift = []) then
  begin
    Key := 0;
    btnGerarHinoClick(nil);
  end
  else if (Key = VK_F8) and (Shift = []) then
  begin
    Key := 0;
    btnAtemDskClick(nil);
  end
  else if (Key = VK_F8) and (Shift = [ssShift]) then
  begin
    Key := 0;
    if AtemSwitcher.EstaConectado then
      AtemSwitcher.AlternarDSKOnAir
    else
      EditarConfigAtemModal(Self);
    AtualizarBotaoAtemDsk;
  end
  else if (Key = Ord('P')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnImprimirLetraClick(nil);
  end;
end;

procedure TFormHinos.grdHinosDblClick(Sender: TObject);
begin
  AbrirHinoAtual;
end;

procedure TFormHinos.grdHinosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    AbrirHinoAtual;
  end
  else if ((Key = VK_F3) and (Shift = [])) or
          ((Key = Ord('F')) and (ssCtrl in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    btnFiltroDtSearchClick(nil);
  end
  else if (Key = VK_F4) and (Shift = []) then
  begin
    Key := 0;
    AbrirEditorLayoutHino;
  end
  else if (Key = VK_F2) and (Shift = []) then
  begin
    Key := 0;
    btnGerarHinoClick(nil);
  end
  else if (Key = VK_F8) and (Shift = []) then
  begin
    Key := 0;
    btnAtemDskClick(nil);
  end
  else if (Key = VK_F8) and (Shift = [ssShift]) then
  begin
    Key := 0;
    if AtemSwitcher.EstaConectado then
      AtemSwitcher.AlternarDSKOnAir
    else
      EditarConfigAtemModal(Self);
    AtualizarBotaoAtemDsk;
  end
  else if (Key = Ord('P')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnImprimirLetraClick(nil);
  end
  else if (Key = Ord('S')) and not (ssCtrl in Shift) and not (ssAlt in Shift) then
  begin
    Key := 0;
    MarcarHinoSelecionado;
  end
  else if (Key = VK_DELETE) and (Shift = []) then
  begin
    Key := 0;
    DesmarcarHinoAtual;
  end
  else if (Key = VK_DELETE) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    if WebConfirmar('Desmarcar Hinos',
      'Desmarcar todos os hinos selecionados para o medley?',
      'Sim, desmarcar todos', 'Cancelar') then
      btnDesmarcaSelecClick(nil);
  end;
end;

procedure TFormHinos.FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ((Key = VK_F3) and (Shift = [])) or
     ((Key = Ord('F')) and (ssCtrl in Shift) and (ssShift in Shift)) then
  begin
    Key := 0;
    btnFiltroDtSearchClick(nil);
  end
  else if (Key = VK_F4) and (Shift = []) then
  begin
    Key := 0;
    AbrirEditorLayoutHino;
  end
  else if (Key = VK_F8) and (Shift = []) then
  begin
    Key := 0;
    btnAtemDskClick(nil);
  end
  else if (Key = VK_F8) and (Shift = [ssShift]) then
  begin
    Key := 0;
    if AtemSwitcher.EstaConectado then
      AtemSwitcher.AlternarDSKOnAir
    else
      EditarConfigAtemModal(Self);
    AtualizarBotaoAtemDsk;
  end;
end;

procedure TFormHinos.AbrirEditorLayoutHino;
var
  FrmEditor: TFormEditorHino;
  Pres: TFormApresentadorHino;
begin
  FrmEditor := TFormEditorHino.Create(Self);
  try
    if FrmEditor.ShowModal = mrOk then
    begin
      Pres := ObterApresentadorHinoAtivo;
      if Pres <> nil then
        Pres.RecarregarEstiloGlobal;
    end;
  finally
    FrmEditor.Free;
  end;
end;

procedure TFormHinos.btnAbrirPPTClick(Sender: TObject);
begin
  AbrirHinoAtual;
end;

procedure TFormHinos.btnImprimirLetraClick(Sender: TObject);
var
  IdHino: Integer;
  Numero, Titulo, Autor, CaminhoArq, LetraTexto: string;
  Frm: TForm;
begin
  if not dmDados.qrHinos.Active or dmDados.qrHinos.IsEmpty then
  begin
    WebAlerta('Selecione um hino na lista para imprimir a letra.', 'Nenhum Hino Selecionado', wdkInfo);
    Exit;
  end;

  IdHino := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;
  Numero := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
  Titulo := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
  Autor  := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
  CaminhoArq := Trim(dmDados.qrHinos.FieldByName('CAMINHO_ARQUIVO').AsString);
  LetraTexto := dmDados.qrHinos.FieldByName('LETRA_TEXTO').AsString;

  GerenciadorAbas.AbrirAbaMultipla(TFormImpressaoHino,
    'Imprimir: ' + Numero + ' - ' + Titulo,
    'IMPRIMIR_HINO_' + IntToStr(IdHino), Frm);

  if (Frm <> nil) and (Frm is TFormImpressaoHino) then
  begin
    TFormImpressaoHino(Frm).CarregarHino(IdHino, Numero, Titulo, Autor, CaminhoArq, LetraTexto);
  end;
end;

procedure TFormHinos.btnGerarHinoClick(Sender: TObject);
var
  PastaSugerida: string;
begin
  PastaSugerida := udmDados.G_CaminhoHinos;
  if (FPastasSelecionadas.Count = 1) and (not SameText(FPastasSelecionadas[0], 'Geral')) then
    PastaSugerida := IncludeTrailingPathDelimiter(udmDados.G_CaminhoHinos) + FPastasSelecionadas[0];

  if FormGeradorHino = nil then
    Application.CreateForm(TFormGeradorHino, FormGeradorHino);

  FormGeradorHino.PastaInicial := PastaSugerida;
  if FormGeradorHino.ShowModal = mrOk then
  begin
    if FormGeradorHino.HinoIndexado then
    begin
      CarregarCacheHinosSeNecessario(True);
      CarregarHinarios;
      FiltrarHinos;
    end;
  end;
end;

procedure TFormHinos.btnLimparClick(Sender: TObject);
begin
  if FTimerBusca <> nil then
    FTimerBusca.Enabled := False;
  FCarregando := True;
  try
    edtPesquisa.Text := '';
    cboTipoFiltro.ItemIndex := 0;
    FPastasSelecionadas.Clear;
    AtualizarStatusHinarios;
    if dmDados <> nil then
      dmDados.SalvarHinariosSelecionados('');
  finally
    FCarregando := False;
  end;
  FiltrarHinos;
  edtPesquisa.SetFocus;
end;

procedure TFormHinos.btnReindexarClick(Sender: TObject);
var
  Qtd: Integer;
  Erro: string;
  Ok: Boolean;
begin
  if not WebConfirmar('Sincronizar e Reindexar Hinos?',
       'Deseja reindexar os hinos da pasta "' + udmDados.G_CaminhoHinos + '"?' + #13#10 +
       'Isso atualizar'#225' letras, t'#237'tulos e novos arquivos inseridos na pasta.',
       'Sim, Reindexar Agora', 'Cancelar') then
    Exit;

  lblContador.Caption := 'Reindexando hinos da pasta... Aguarde...';
  Application.ProcessMessages;
  Ok := dmDados.ReindexarHinos(Qtd, Erro);
  CarregarCacheHinosSeNecessario(True);
  CarregarHinarios;
  FiltrarHinos;

  if Ok then
    WebSucesso(Format('Reindexa'#231#227'o conclu'#237'da com sucesso: %d hinos indexados.', [Qtd]),
      'Hinos Indexados')
  else
    WebErro('Falha ao reindexar os hinos:' + #13#10 + Erro, 'Erro na Indexa'#231#227'o');
end;

procedure TFormHinos.btnLowerThirdOvl3Click(Sender: TObject);
var
  Payload: TGtTitlePayload;
  Num, Tit, Aut, Hin, Cam, Trecho: string;
  Card0: TCardBlocoHino;
  J, IdHino: Integer;
begin
  Tit := Trim(FPrevTitulo);
  Num := Trim(FPrevNumero);
  Aut := Trim(FPrevAutor);
  Hin := Trim(FPrevHinario);
  IdHino := 0;
  Cam := '';

  if (dmDados <> nil) and (dmDados.qrHinos <> nil) and
     dmDados.qrHinos.Active and (not dmDados.qrHinos.IsEmpty) then
  begin
    IdHino := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;
    Cam := Trim(dmDados.qrHinos.FieldByName('CAMINHO_ARQUIVO').AsString);
    if Tit = '' then
    begin
      Num := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
      Tit := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
      Aut := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
      Hin := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
    end;
  end;

  if Tit = '' then
  begin
    WebAlerta('Selecione um hino na grade para exibir como Lower-Third (Overlay 3).',
      'Nenhum Hino Selecionado', wdkInfo);
    Exit;
  end;

  Payload := DefaultGtTitlePayload(gtkHinoLetra);
  if Num <> '' then
    Payload.Headline := 'Hino ' + Num + ' - ' + Tit
  else
    Payload.Headline := Tit;

  Trecho := '';
  if (FBlocosPreview <> nil) and (FBlocosPreview.Count > 0) then
  begin
    Card0 := TCardBlocoHino(FBlocosPreview[0]);
    if (Card0 <> nil) and (Card0.Linhas <> nil) then
    begin
      for J := 0 to Card0.Linhas.Count - 1 do
      begin
        if J >= 2 then Break;
        if Trecho <> '' then Trecho := Trecho + ' / ';
        Trecho := Trecho + Trim(Card0.Linhas[J]);
      end;
    end;
  end;

  if Trecho <> '' then
    Payload.Subhead := Trecho
  else if (Aut <> '') and (Hin <> '') then
    Payload.Subhead := Aut + '  |  ' + Hin
  else if Aut <> '' then
    Payload.Subhead := Aut
  else
    Payload.Subhead := Hin;

  if ProjectionManager.AlternarTituloOverlayGT(3, Payload) then
    RegistrarHistoricoCulto('HINO', 'PROJETOU_HINO', Payload.Headline,
      Trim('Lower-Third Ovl 3 | ' + Hin + ' | ' + Aut), Payload.Subhead, IdHino, Cam);
end;

procedure TFormHinos.btnAddAgendaClick(Sender: TObject);
var
  IdHino: Integer;
  Num, Tit, Hin, Cam, DisplayTit: string;
begin
  Tit := Trim(FPrevTitulo);
  Num := Trim(FPrevNumero);
  Hin := Trim(FPrevHinario);
  IdHino := 0;
  Cam := '';

  if (dmDados <> nil) and (dmDados.qrHinos <> nil) and
     dmDados.qrHinos.Active and (not dmDados.qrHinos.IsEmpty) then
  begin
    IdHino := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;
    Cam := Trim(dmDados.qrHinos.FieldByName('CAMINHO_ARQUIVO').AsString);
    if Tit = '' then
    begin
      Num := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
      Tit := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
      Hin := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
    end;
  end;

  if Tit = '' then
  begin
    WebAlerta('Selecione um hino na grade para adicionar '#224' Agenda do Culto.',
      'Nenhum Hino Selecionado', wdkInfo);
    Exit;
  end;

  if Num <> '' then
    DisplayTit := Num + ' - ' + Tit
  else
    DisplayTit := Tit;

  if AgendaAdicionarItem('HINO', DisplayTit, Hin, IdHino, Cam) > 0 then
    WebSucesso('Hino "' + DisplayTit + '" adicionado '#224' Agenda do Culto!');
end;

procedure TFormHinos.SelecionarHinarioPorNome(const APastaRaw: string);
var
  Alvo: string;
begin
  Alvo := Trim(APastaRaw);
  GarantirInicializacaoDados;
  if FPastasSelecionadas <> nil then
  begin
    FPastasSelecionadas.Clear;
    if Alvo <> '' then
      FPastasSelecionadas.Add(Alvo);
  end;
  AtualizarStatusHinarios;
  if dmDados <> nil then
    dmDados.SalvarHinariosSelecionados(Alvo);
  FiltrarHinos;
end;

procedure TFormHinos.AtualizarBotaoAtemDsk;
begin
  if FBtnAtemDsk = nil then Exit;
  AplicarEstadoVisualBotaoAtemDsk(FBtnAtemDsk, nil,
    (pnlFiltros <> nil) and (pnlFiltros.ClientWidth < 1120), 'F8');
end;

procedure TFormHinos.OnAtemEstadoAlterado(Sender: TObject);
begin
  if csDestroying in ComponentState then Exit;
  AtualizarBotaoAtemDsk;
end;

procedure TFormHinos.btnAtemDskClick(Sender: TObject);
begin
  AtemSwitcher.ExecutarBotaoPrincipal(Self);
  AtualizarBotaoAtemDsk;
end;

procedure TFormHinos.MarcarHinoSelecionado;
var
  qMaxSelecionados: TIB_Query;
  iProximo, iIDHinos: Integer;
begin
  if (dmDados.qrHinos = nil) or (not dmDados.qrHinos.Active) or
     dmDados.qrHinos.IsEmpty then Exit;
  if Trim(dmDados.qrHinos.FieldByName('SELECIONADO').AsString) <> '' then Exit;

  iIDHinos := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;

  dmDados.criaQuery(qMaxSelecionados);
  try
    { MAX+1 (e nao COUNT+1): depois de desmarcar um hino do meio,
      o proximo nao repete um numero que ainda esta em uso }
    qMaxSelecionados.SQL.Text :=
      'SELECT MAX(CAST(SUBSTRING(SELECIONADO FROM 2) AS INTEGER)) AS QTD ' +
      'FROM HINOS WHERE COALESCE(SELECIONADO, '''') <> ''''';
    qMaxSelecionados.Open;
    iProximo := qMaxSelecionados.FieldByName('QTD').AsInteger + 1;
  finally
    qMaxSelecionados.Free;
  end;

  try
    dmDados.ExecutarComandoSQL(
      'UPDATE HINOS SET SELECIONADO = ' + QuotedStr('S' + IntToStr(iProximo)) +
      ' WHERE ID_HINO = ' + IntToStr(iIDHinos));
  except
    on E: Exception do
    begin
      WebAlerta('Não foi possível marcar o hino: ' + E.Message,
        'Selecionar Hino', wdkWarning);
      Exit;
    end;
  end;

  dmDados.qrHinos.Refresh;
  dmDados.qrHinos.Locate('ID_HINO', iIDHinos, []);
  AtualizarBotaoMedley;
end;

procedure TFormHinos.DesmarcarHinoAtual;
var
  iIDHinos: Integer;
begin
  if (dmDados.qrHinos = nil) or (not dmDados.qrHinos.Active) or
     dmDados.qrHinos.IsEmpty then Exit;
  if Trim(dmDados.qrHinos.FieldByName('SELECIONADO').AsString) = '' then Exit;

  iIDHinos := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;
  try
    dmDados.ExecutarComandoSQL(
      'UPDATE HINOS SET SELECIONADO = NULL WHERE ID_HINO = ' + IntToStr(iIDHinos));
  except
    on E: Exception do
    begin
      WebAlerta('N'#227'o foi poss'#237'vel desmarcar o hino: ' + E.Message,
        'Desmarcar Hino', wdkWarning);
      Exit;
    end;
  end;

  dmDados.qrHinos.Refresh;
  dmDados.qrHinos.Locate('ID_HINO', iIDHinos, []);
  AtualizarBotaoMedley;
end;

procedure TFormHinos.AtualizarBotaoMedley;
var
  q: TIB_Query;
  Qtd: Integer;
begin
  if FBtnMedley = nil then Exit;
  Qtd := 0;
  try
    dmDados.criaQuery(q);
    try
      q.SQL.Text :=
        'SELECT COUNT(*) AS QTD FROM HINOS WHERE COALESCE(SELECIONADO, '''') <> ''''';
      q.Open;
      Qtd := q.FieldByName('QTD').AsInteger;
    finally
      q.Free;
    end;
  except
    { sem banco disponivel: mantem o contador zerado }
  end;
  FBtnMedley.Caption := Format('Medley (%d)', [Qtd]);
end;

procedure TFormHinos.btnMedleyClick(Sender: TObject);
var
  q: TIB_Query;
  Itens: THinoItensMedley;
  N: Integer;
  Cfg: THinoConfigGeral;
begin
  SetLength(Itens, 0);
  try
    dmDados.criaQuery(q);
    try
      q.SQL.Text :=
        'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO ' +
        'FROM HINOS WHERE COALESCE(SELECIONADO, '''') <> '''' ' +
        'ORDER BY CAST(SUBSTRING(SELECIONADO FROM 2) AS INTEGER), ID_HINO';
      q.Open;
      while not q.Eof do
      begin
        N := Length(Itens);
        SetLength(Itens, N + 1);
        Itens[N].IdHino := q.FieldByName('ID_HINO').AsInteger;
        Itens[N].Numero := Trim(q.FieldByName('NUMERO').AsString);
        Itens[N].Titulo := Trim(q.FieldByName('TITULO').AsString);
        Itens[N].Autor := Trim(q.FieldByName('AUTOR').AsString);
        Itens[N].Hinario := Trim(q.FieldByName('PASTA').AsString);
        Itens[N].CaminhoPPTX := Trim(q.FieldByName('CAMINHO_ARQUIVO').AsString);
        Itens[N].LetraFallback := q.FieldByName('LETRA_TEXTO').AsString;
        q.Next;
      end;
    finally
      q.Free;
    end;
  except
    on E: Exception do
    begin
      WebAlerta('N'#227'o foi poss'#237'vel ler os hinos selecionados: ' + E.Message,
        'Medley de Hinos', wdkWarning);
      Exit;
    end;
  end;

  AtualizarBotaoMedley;
  if Length(Itens) = 0 then
  begin
    WebAlerta('Nenhum hino marcado.' + #13#10 +
      'No grid, aperte S nos hinos que v'#227'o entrar no medley (na ordem desejada).',
      'Medley de Hinos', wdkInfo);
    Exit;
  end;

  Cfg := LerConfigApresentacaoHinos;
  if not Cfg.UsarApresentadorNativo then
  begin
    if not WebConfirmar('Medley de Hinos',
      'O medley s'#243' funciona no apresentador nativo (o PowerPoint externo abre um arquivo por vez).' + #13#10 +
      'Abrir o medley no apresentador nativo assim mesmo?',
      'Sim, abrir', 'Cancelar') then
      Exit;
  end;

  AbrirMedleyHinosEmAba(Itens);
end;

procedure TFormHinos.btnDesmarcaSelecClick(Sender: TObject);
var
  qValidaSelec : TIB_Query;
  iIDHinos : Integer;
begin
  iIDHinos := dmDados.qrHinos.FieldByName('ID_HINO').AsInteger;

  dmDados.criaQuery(qValidaSelec);
  try
    qValidaSelec.Close;
    qValidaSelec.SQL.Clear;
    qValidaSelec.SQL.Add(' SELECT SELECIONADO FROM HINOS WHERE COALESCE(SELECIONADO, '''') <> '''' ');
    qValidaSelec.Open;

    if qValidaSelec.IsEmpty then Exit;
  finally
    qValidaSelec.Free;
  end;

  try
    dmDados.ExecutarComandoSQL(
      'UPDATE HINOS SET SELECIONADO = NULL ' +
      ' WHERE SELECIONADO IS NOT NULL ');
  except
    on E: Exception do
    begin
      WebAlerta('Não foi possível desmarcar os hinos: ' + E.Message,
        'Desmarcar Hinos', wdkWarning);
      Exit;
    end;
  end;

  dmDados.qrHinos.Refresh;
  dmDados.qrHinos.Locate('ID_HINO', iIDHinos, []);
  AtualizarBotaoMedley;
end;

end.
