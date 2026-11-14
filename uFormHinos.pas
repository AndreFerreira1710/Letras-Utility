unit uFormHinos;

interface

uses
  Windows, Messages, SysUtils, Classes, ZLib, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, IB_Components, IB_Access, IB_Grid,
  Grids, uWebButton, uWebLabel, uWebPanel, uWebGrid, uWebInput;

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

  THinoCacheItem = class
  public
    IdHino: Integer;
    Numero: string;
    NumeroLimpo: string;
    Titulo: string;
    TituloNorm: string;
    Autor: string;
    AutorNorm: string;
    Pasta: string;
    CaminhoArquivo: string;
    LetraTexto: string;
    LetraNorm: string;
    TextoBuscaGeral: string;
  end;

  TPrecompiledQuery = class
  public
    IsComplex: Boolean;
    IsExactPhrase: Boolean;
    FraseExata: string;
    Tokens: TStringList;
    SinonimosPorToken: TList;
    Modo: Integer;
    UsarSinonimos: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure Compile(const ATermoNorm: string; AModo: Integer; ASinonimos: Boolean);
    function Match(const ATextoAlvo: string): Boolean;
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
    FTodosHinosCache: TList;
    FCacheHinosCarregado: Boolean;
    FSemAcentos: Boolean;
    FUsarSinonimos: Boolean;
    FModoBuscaDtSearch: Integer;
    procedure GarantirInicializacaoDados;
    procedure TimerPreviewTimer(Sender: TObject);
    procedure TimerBuscaTimer(Sender: TObject);
    procedure LimparBlocosPreview;
    procedure ProcessarBlocosHino(const ACaminhoPPTX, ALetraFallback: string);
    function ExtrairSlidesDoPPTX(const ACaminhoArquivo: string; ASlidesTexto: TStringList;
      out ATotalSlidesReais: Integer): Boolean;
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
    function AvaliarExpressaoBooleana(const ATextoAlvo, ATermoOriginal, ATermoNorm: string;
      AModo: Integer; ASinonimos: Boolean): Boolean;
    function HinoCorrespondeBuscaPrecomp(Item: THinoCacheItem;
      CompiledQuery: TPrecompiledQuery; const ATermoOriginal, ATermoNorm: string): Boolean;
    procedure AtualizarStatusHinarios;
    procedure btnLowerThirdOvl3Click(Sender: TObject);
  private
    FBtnLowerThirdOvl3: TWebButton;
  public
  end;

var
  FormHinos: TFormHinos;

implementation

uses udmDados, uFormGeradorHino, uWebDialog, uFormImpressaoHino, uAbas,
     uFormFiltroHinariosDtSearch, uFormExibicao, uVMixContracts, uGtTitler,
     uHinoSlideEngine, uFormApresentadorHino;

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

function DecodificarEntidadesXML(const S: string): string;
begin
  Result := S;
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll]);
  Result := StringReplace(Result, '&#39;', '''', [rfReplaceAll]);
end;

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

function ExtrairNumeroSlideNome(const AFileName: string): Integer;
var
  P, I: Integer;
  Digs: string;
begin
  Result := 0;
  P := Pos('ppt/slides/slide', LowerCase(StringReplace(AFileName, '\', '/', [rfReplaceAll])));
  if P <> 1 then Exit;
  Digs := '';
  I := 17;
  while (I <= Length(AFileName)) and (AFileName[I] in ['0'..'9']) do
  begin
    Digs := Digs + AFileName[I];
    Inc(I);
  end;
  if (Digs <> '') and SameText(Copy(AFileName, I, 4), '.xml') then
    Result := StrToIntDef(Digs, 0);
end;

function DescompactarDeflateRaw(const ACompBuf: Pointer; ACompSize, AUncompSize: Integer;
  out AXmlUTF8: string): Boolean;
var
  InMem: TMemoryStream;
  DecStream: TDecompressionStream;
  ZHeader: array[0..1] of Byte;
  Lidos: Integer;
begin
  Result := False;
  AXmlUTF8 := '';
  if (ACompSize <= 0) or (AUncompSize <= 0) then Exit;

  InMem := TMemoryStream.Create;
  try
    { Prepend 2-byte zlib header (0x78 0x9C) para compatibilidade com TDecompressionStream do Delphi 7 }
    ZHeader[0] := $78;
    ZHeader[1] := $9C;
    InMem.WriteBuffer(ZHeader, 2);
    InMem.WriteBuffer(ACompBuf^, ACompSize);
    InMem.Position := 0;

    DecStream := TDecompressionStream.Create(InMem);
    try
      SetLength(AXmlUTF8, AUncompSize);
      try
        Lidos := DecStream.Read(AXmlUTF8[1], AUncompSize);
        if Lidos > 0 then
        begin
          SetLength(AXmlUTF8, Lidos);
          Result := True;
        end;
      except
        { Ignora erro de checksum Adler-32 no final se os bytes de texto ja foram lidos }
        if Length(AXmlUTF8) > 0 then
          Result := True;
      end;
    finally
      DecStream.Free;
    end;
  finally
    InMem.Free;
  end;
end;

procedure ExtrairTextoECoroDeSlideXML(const AXmlUTF8: string; out ATextoSlide: string; out AIsCoro: Boolean);
var
  PosCursor, P1, P2, PIniP, PFimP, PIniT, PFimT: Integer;
  SubXml, BlocoP, BlocoPUpper, TrechoT, LinhaP: string;
  LinhasSlide: TStringList;
begin
  ATextoSlide := '';
  AIsCoro := False;
  if AXmlUTF8 = '' then Exit;

  LinhasSlide := TStringList.Create;
  try
    PosCursor := 1;
    while PosCursor <= Length(AXmlUTF8) do
    begin
      SubXml := Copy(AXmlUTF8, PosCursor, MaxInt);
      P1 := Pos('<a:p>', SubXml);
      P2 := Pos('<a:p ', SubXml);
      if (P1 > 0) and ((P2 = 0) or (P1 < P2)) then
        PIniP := P1
      else
        PIniP := P2;

      if PIniP = 0 then Break;
      PIniP := PosCursor + PIniP - 1;

      PFimP := Pos('</a:p>', Copy(AXmlUTF8, PIniP, MaxInt));
      if PFimP = 0 then Break;
      PFimP := PIniP + PFimP + 5;

      BlocoP := Copy(AXmlUTF8, PIniP, PFimP - PIniP);
      PosCursor := PFimP;

      { Extrai todos os <a:t>...</a:t> dentro deste paragrafo }
      LinhaP := '';
      while BlocoP <> '' do
      begin
        P1 := Pos('<a:t>', BlocoP);
        P2 := Pos('<a:t ', BlocoP);
        if (P1 > 0) and ((P2 = 0) or (P1 < P2)) then
        begin
          Delete(BlocoP, 1, P1 + 4);
        end
        else if P2 > 0 then
        begin
          Delete(BlocoP, 1, P2 + 4);
          PIniT := Pos('>', BlocoP);
          if PIniT = 0 then Break;
          Delete(BlocoP, 1, PIniT);
        end
        else
          Break;

        PFimT := Pos('</a:t>', BlocoP);
        if PFimT = 0 then Break;

        TrechoT := Copy(BlocoP, 1, PFimT - 1);
        LinhaP := LinhaP + TrechoT;
        Delete(BlocoP, 1, PFimT + 5);
      end;

      LinhaP := Trim(RemoverTagsXMLResiduais(DecodificarEntidadesXML(ConverterUTF8ParaAnsi(LinhaP))));
      if LinhaP <> '' then
      begin
        BlocoPUpper := UpperCase(Copy(AXmlUTF8, PIniP, PFimP - PIniP));
        if (Pos('VAL="FFFF00"', BlocoPUpper) > 0) or
           (Pos('VAL="FEE12B"', BlocoPUpper) > 0) or
           (Pos('VAL="FFE500"', BlocoPUpper) > 0) or
           (Pos('VAL="FFD700"', BlocoPUpper) > 0) or
           (Pos('VAL="FFC000"', BlocoPUpper) > 0) or
           (Pos('VAL="FFCC00"', BlocoPUpper) > 0) then
          AIsCoro := True;

        LinhasSlide.Add(LinhaP);
      end;
    end;

    if LinhasSlide.Count > 0 then
    begin
      ATextoSlide := Trim(StringReplace(LinhasSlide.Text, #13#10, ' ', [rfReplaceAll]));
      if (Length(ATextoSlide) >= 2) and (ATextoSlide[1] = '*') and (ATextoSlide[Length(ATextoSlide)] = '*') then
      begin
        AIsCoro := True;
        ATextoSlide := Trim(Copy(ATextoSlide, 2, Length(ATextoSlide) - 2));
      end;
    end;
  finally
    LinhasSlide.Free;
  end;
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
  FTodosHinosCache := TList.Create;
  FCacheHinosCarregado := False;
  FSemAcentos := True;
  FUsarSinonimos := False;
  FModoBuscaDtSearch := 0;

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
end;

procedure TFormHinos.FormDestroy(Sender: TObject);
begin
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
    dmDados.qrHinos.AfterScroll := nil;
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
  if FTodosHinosCache <> nil then
  begin
    FTodosHinosCache.Free;
    FTodosHinosCache := nil;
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
begin
  if FInicializado then Exit;
  if (dmDados = nil) or (dmDados.qrHinos = nil) then Exit;

  FInicializado := True;
  FCarregando := True;
  try
    grdHinos.DataSource := dmDados.dsHinos;
    dmDados.qrHinos.AfterScroll := DataSetAfterScroll;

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

function TFormHinos.ExtrairSlidesDoPPTX(const ACaminhoArquivo: string;
  ASlidesTexto: TStringList; out ATotalSlidesReais: Integer): Boolean;
type
  TZipSlideEntry = record
    SlideNum: Integer;
    CompMethod: Word;
    CompSize: Integer;
    UncompSize: Integer;
    LocalHeaderOffset: Integer;
  end;
var
  CaminhoFinal: string;
  FS: TFileStream;
  FileSize, SearchLen, PosEOCD, CDSize, CDOffset, PosCD, EndCD: Integer;
  Buf: array of Byte;
  Sig: Cardinal;
  NameLen, ExtraLen, CommentLen, CompMethod: Word;
  CompSize, UncompSize, LocalOffset: Integer;
  EntryName, XmlUTF8, TextoSlide: string;
  SlideNum, I, J: Integer;
  Entries: array of TZipSlideEntry;
  TmpEntry: TZipSlideEntry;
  LocalNameLen, LocalExtraLen: Word;
  CompBuf: Pointer;
  EhCoro: Boolean;
begin
  Result := False;
  ATotalSlidesReais := 0;
  ASlidesTexto.Clear;

  CaminhoFinal := Trim(ACaminhoArquivo);
  if CaminhoFinal = '' then Exit;

  if not FileExists(CaminhoFinal) then
  begin
    if (udmDados.G_CaminhoHinos <> '') and
       FileExists(IncludeTrailingPathDelimiter(udmDados.G_CaminhoHinos) + CaminhoFinal) then
      CaminhoFinal := IncludeTrailingPathDelimiter(udmDados.G_CaminhoHinos) + CaminhoFinal
    else if FileExists(ExtractFilePath(ParamStr(0)) + CaminhoFinal) then
      CaminhoFinal := ExtractFilePath(ParamStr(0)) + CaminhoFinal;
  end;

  if not FileExists(CaminhoFinal) then Exit;

  try
    FS := TFileStream.Create(CaminhoFinal, fmOpenRead or fmShareDenyNone);
    try
      FileSize := FS.Size;
      if FileSize < 22 then Exit;

      SearchLen := 65557;
      if SearchLen > FileSize then SearchLen := FileSize;
      SetLength(Buf, SearchLen);
      FS.Position := FileSize - SearchLen;
      FS.ReadBuffer(Buf[0], SearchLen);

      PosEOCD := -1;
      for I := SearchLen - 22 downto 0 do
      begin
        if (Buf[I] = $50) and (Buf[I + 1] = $4B) and (Buf[I + 2] = $05) and (Buf[I + 3] = $06) then
        begin
          PosEOCD := I;
          Break;
        end;
      end;
      if PosEOCD < 0 then Exit;

      CDSize := PInteger(@Buf[PosEOCD + 12])^;
      CDOffset := PInteger(@Buf[PosEOCD + 16])^;
      if (CDOffset < 0) or (CDSize <= 0) or (CDOffset + CDSize > FileSize) then Exit;

      SetLength(Buf, CDSize);
      FS.Position := CDOffset;
      FS.ReadBuffer(Buf[0], CDSize);

      PosCD := 0;
      EndCD := CDSize;
      SetLength(Entries, 0);

      while PosCD + 46 <= EndCD do
      begin
        Sig := PCardinal(@Buf[PosCD])^;
        if Sig <> $02014B50 then Break;

        CompMethod := PWord(@Buf[PosCD + 10])^;
        CompSize   := PInteger(@Buf[PosCD + 20])^;
        UncompSize := PInteger(@Buf[PosCD + 24])^;
        NameLen    := PWord(@Buf[PosCD + 28])^;
        ExtraLen   := PWord(@Buf[PosCD + 30])^;
        CommentLen := PWord(@Buf[PosCD + 32])^;
        LocalOffset := PInteger(@Buf[PosCD + 42])^;

        if PosCD + 46 + NameLen > EndCD then Break;
        SetString(EntryName, PAnsiChar(@Buf[PosCD + 46]), NameLen);

        SlideNum := ExtrairNumeroSlideNome(EntryName);
        if SlideNum > 0 then
        begin
          I := Length(Entries);
          SetLength(Entries, I + 1);
          Entries[I].SlideNum := SlideNum;
          Entries[I].CompMethod := CompMethod;
          Entries[I].CompSize := CompSize;
          Entries[I].UncompSize := UncompSize;
          Entries[I].LocalHeaderOffset := LocalOffset;
        end;

        Inc(PosCD, 46 + NameLen + ExtraLen + CommentLen);
      end;

      if Length(Entries) = 0 then Exit;

      { Ordena os slides numericamente (slide1, slide2, slide3...) }
      for I := 0 to High(Entries) - 1 do
        for J := I + 1 to High(Entries) do
          if Entries[J].SlideNum < Entries[I].SlideNum then
          begin
            TmpEntry := Entries[I];
            Entries[I] := Entries[J];
            Entries[J] := TmpEntry;
          end;

      ATotalSlidesReais := Length(Entries);

      { Percorre slides de letra (pula slide 1 de capa se houver mais de 1 slide) }
      for I := 0 to High(Entries) do
      begin
        if (I = 0) and (Length(Entries) > 1) then
          Continue;

        if Entries[I].LocalHeaderOffset + 30 > FileSize then Continue;
        FS.Position := Entries[I].LocalHeaderOffset;
        FS.ReadBuffer(Sig, 4);
        if Sig <> $04034B50 then Continue;

        FS.Position := Entries[I].LocalHeaderOffset + 26;
        FS.ReadBuffer(LocalNameLen, 2);
        FS.ReadBuffer(LocalExtraLen, 2);

        FS.Position := Entries[I].LocalHeaderOffset + 30 + LocalNameLen + LocalExtraLen;
        if Entries[I].CompSize <= 0 then Continue;

        XmlUTF8 := '';
        if Entries[I].CompMethod = 0 then
        begin
          SetLength(XmlUTF8, Entries[I].UncompSize);
          FS.ReadBuffer(XmlUTF8[1], Entries[I].UncompSize);
        end
        else if Entries[I].CompMethod = 8 then
        begin
          GetMem(CompBuf, Entries[I].CompSize);
          try
            FS.ReadBuffer(CompBuf^, Entries[I].CompSize);
            DescompactarDeflateRaw(CompBuf, Entries[I].CompSize, Entries[I].UncompSize, XmlUTF8);
          finally
            FreeMem(CompBuf);
          end;
        end;

        if XmlUTF8 <> '' then
        begin
          ExtrairTextoECoroDeSlideXML(XmlUTF8, TextoSlide, EhCoro);
          if TextoSlide <> '' then
          begin
            if EhCoro then
              ASlidesTexto.AddObject('*' + TextoSlide + '*', TObject(Entries[I].SlideNum))
            else
              ASlidesTexto.AddObject(TextoSlide, TObject(Entries[I].SlideNum));
          end;
        end;
      end;

      Result := ASlidesTexto.Count > 0;
    finally
      FS.Free;
    end;
  except
    Result := False;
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
    if not ExtrairSlidesDoPPTX(ACaminhoPPTX, SlidesExtraidos, TotalSlidesPPT) then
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

    { Desenha os versos do bloco }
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

function RemoverAcentos(const S: string): string;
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

function ObterSinonimosPalavra(const APalavraNorm: string): string;
begin
  Result := '';
  if (APalavraNorm = 'CEU') or (APalavraNorm = 'CEUS') then
    Result := 'CEU|GLORIA|PARAISO|MANSAO|SIAO|CELESTIAL|PATRIA'
  else if (APalavraNorm = 'ORACAO') or (APalavraNorm = 'ORACOES') then
    Result := 'ORACAO|PRECE|SUPLICA|CLAMOR|INTERCESSAO'
  else if (APalavraNorm = 'LOUVOR') or (APalavraNorm = 'LOUVORES') then
    Result := 'LOUVOR|HINO|CANTICO|ADORACAO|LOUVAI|CANTAI'
  else if (APalavraNorm = 'FOGO') then
    Result := 'FOGO|AVIVAMENTO|CHAMA|LABAREDA|PODER'
  else if (APalavraNorm = 'SALVACAO') or (APalavraNorm = 'SALVO') or (APalavraNorm = 'SALVOS') then
    Result := 'SALVACAO|SALVO|SALVOS|REDENCAO|REDIMIDO|REMIDOS'
  else if (APalavraNorm = 'CRUZ') then
    Result := 'CRUZ|CALVARIO|MADEIRO'
  else if (APalavraNorm = 'GRACA') then
    Result := 'GRACA|MISERICORDIA|FAVOR|PERDAO'
  else if (APalavraNorm = 'CORDEIRO') or (APalavraNorm = 'CRISTO') or (APalavraNorm = 'JESUS') then
    Result := 'CORDEIRO|CRISTO|JESUS|MESSIAS|SALVADOR';
end;

function PalavraOuSinonimosCasam(const APalavraNorm, ATextoAlvo: string; ASinonimos: Boolean): Boolean;
var
  SinLista, SubSin: string;
  PosPipe: Integer;
begin
  Result := False;
  if APalavraNorm = '' then Exit;

  if Pos(APalavraNorm, ATextoAlvo) > 0 then
  begin
    Result := True;
    Exit;
  end;

  if ASinonimos then
  begin
    SinLista := ObterSinonimosPalavra(APalavraNorm);
    if SinLista <> '' then
    begin
      SinLista := SinLista + '|';
      while Length(SinLista) > 0 do
      begin
        PosPipe := Pos('|', SinLista);
        if PosPipe <= 0 then Break;
        SubSin := Copy(SinLista, 1, PosPipe - 1);
        Delete(SinLista, 1, PosPipe);
        if (SubSin <> '') and (Pos(SubSin, ATextoAlvo) > 0) then
        begin
          Result := True;
          Exit;
        end;
      end;
    end;
  end;
end;

procedure ExtrairTokensTexto(const S: string; ATokens: TStringList);
var
  I: Integer;
  Pal: string;
begin
  ATokens.Clear;
  Pal := '';
  for I := 1 to Length(S) do
  begin
    if S[I] in [' ', ',', ';', '.', ':', '!', '?', '"', '''', '(', ')', '[', ']', '-'] then
    begin
      if Pal <> '' then
      begin
        if ATokens.IndexOf(Pal) < 0 then
          ATokens.Add(Pal);
        Pal := '';
      end;
    end
    else
      Pal := Pal + S[I];
  end;
  if Pal <> '' then
    if ATokens.IndexOf(Pal) < 0 then
      ATokens.Add(Pal);
end;

function DistanciaEntrePalavras(const ATexto, Pal1, Pal2: string): Integer;
var
  Tokens: TStringList;
  I, Pos1, Pos2, MinDist, Dist: Integer;
begin
  Result := 9999;
  Tokens := TStringList.Create;
  try
    ExtrairTokensTexto(ATexto, Tokens);
    Pos1 := -1;
    Pos2 := -1;
    MinDist := 9999;
    for I := 0 to Tokens.Count - 1 do
    begin
      if Tokens[I] = Pal1 then Pos1 := I;
      if Tokens[I] = Pal2 then Pos2 := I;
      if (Pos1 >= 0) and (Pos2 >= 0) then
      begin
        Dist := Abs(Pos1 - Pos2);
        if Dist < MinDist then
          MinDist := Dist;
      end;
    end;
    Result := MinDist;
  finally
    Tokens.Free;
  end;
end;

{ TPrecompiledQuery }

constructor TPrecompiledQuery.Create;
begin
  inherited Create;
  Tokens := TStringList.Create;
  SinonimosPorToken := TList.Create;
  IsComplex := False;
  IsExactPhrase := False;
  FraseExata := '';
end;

destructor TPrecompiledQuery.Destroy;
var
  I: Integer;
begin
  if SinonimosPorToken <> nil then
  begin
    for I := 0 to SinonimosPorToken.Count - 1 do
      TObject(SinonimosPorToken[I]).Free;
    SinonimosPorToken.Free;
  end;
  if Tokens <> nil then
    Tokens.Free;
  inherited Destroy;
end;

procedure TPrecompiledQuery.Compile(const ATermoNorm: string; AModo: Integer; ASinonimos: Boolean);
var
  I, P: Integer;
  SinLista, SubSin: string;
  ListSin: TStringList;
  TokensBrutos: TStringList;
begin
  Modo := AModo;
  UsarSinonimos := ASinonimos;
  Tokens.Clear;
  for I := 0 to SinonimosPorToken.Count - 1 do
    TObject(SinonimosPorToken[I]).Free;
  SinonimosPorToken.Clear;

  IsComplex := False;
  IsExactPhrase := False;
  FraseExata := '';

  if ATermoNorm = '' then Exit;

  // Se contem operadores booleanos ou proximidade, delega para rotina booleana
  if (Pos(' NOT ', ATermoNorm) > 0) or
     (Pos(' OR ', ATermoNorm) > 0) or
     (Pos(' AND ', ATermoNorm) > 0) or
     (Pos(' W/', ATermoNorm) > 0) then
  begin
    IsComplex := True;
    Exit;
  end;

  // Frase exata delimitada por aspas
  if (Length(ATermoNorm) >= 2) and (ATermoNorm[1] = '"') and (ATermoNorm[Length(ATermoNorm)] = '"') then
  begin
    IsExactPhrase := True;
    FraseExata := Copy(ATermoNorm, 2, Length(ATermoNorm) - 2);
    Exit;
  end;

  if AModo = 3 then // Frase Exata selecionada no modo
  begin
    IsExactPhrase := True;
    FraseExata := ATermoNorm;
    Exit;
  end;

  TokensBrutos := TStringList.Create;
  try
    ExtrairTokensTexto(ATermoNorm, TokensBrutos);
    if TokensBrutos.Count = 0 then
    begin
      IsExactPhrase := True;
      FraseExata := ATermoNorm;
      Exit;
    end;

    for I := 0 to TokensBrutos.Count - 1 do
    begin
      Tokens.Add(TokensBrutos[I]);

      ListSin := TStringList.Create;
      if ASinonimos then
      begin
        SinLista := ObterSinonimosPalavra(TokensBrutos[I]);
        if SinLista <> '' then
        begin
          SinLista := SinLista + '|';
          while Length(SinLista) > 0 do
          begin
            P := Pos('|', SinLista);
            if P <= 0 then Break;
            SubSin := Copy(SinLista, 1, P - 1);
            Delete(SinLista, 1, P);
            if (SubSin <> '') and (SubSin <> TokensBrutos[I]) and (ListSin.IndexOf(SubSin) < 0) then
              ListSin.Add(SubSin);
          end;
        end;
      end;
      SinonimosPorToken.Add(ListSin);
    end;
  finally
    TokensBrutos.Free;
  end;
end;

function TPrecompiledQuery.Match(const ATextoAlvo: string): Boolean;
var
  I, K: Integer;
  Pal: string;
  ListSin: TStringList;
  TokenCasa, AlgumCasa, TodosCasam: Boolean;
begin
  Result := True;
  if IsExactPhrase then
  begin
    Result := (Pos(FraseExata, ATextoAlvo) > 0);
    Exit;
  end;

  if Tokens.Count = 0 then
    Exit;

  // Otimizacao expressa: 1 palavra sem sinonimos
  if (Tokens.Count = 1) and (SinonimosPorToken.Count = 1) and (TStringList(SinonimosPorToken[0]).Count = 0) then
  begin
    Result := (Pos(Tokens[0], ATextoAlvo) > 0);
    Exit;
  end;

  if Modo = 2 then // Qualquer das palavras (OR)
  begin
    AlgumCasa := False;
    for I := 0 to Tokens.Count - 1 do
    begin
      Pal := Tokens[I];
      TokenCasa := (Pos(Pal, ATextoAlvo) > 0);
      if not TokenCasa then
      begin
        ListSin := TStringList(SinonimosPorToken[I]);
        for K := 0 to ListSin.Count - 1 do
        begin
          if Pos(ListSin[K], ATextoAlvo) > 0 then
          begin
            TokenCasa := True;
            Break;
          end;
        end;
      end;

      if TokenCasa then
      begin
        AlgumCasa := True;
        Break;
      end;
    end;
    Result := AlgumCasa;
  end
  else // Todas as palavras (AND) - padrao
  begin
    TodosCasam := True;
    for I := 0 to Tokens.Count - 1 do
    begin
      Pal := Tokens[I];
      TokenCasa := (Pos(Pal, ATextoAlvo) > 0);
      if not TokenCasa then
      begin
        ListSin := TStringList(SinonimosPorToken[I]);
        for K := 0 to ListSin.Count - 1 do
        begin
          if Pos(ListSin[K], ATextoAlvo) > 0 then
          begin
            TokenCasa := True;
            Break;
          end;
        end;
      end;

      if not TokenCasa then
      begin
        TodosCasam := False;
        Break;
      end;
    end;
    Result := TodosCasam;
  end;
end;

procedure TFormHinos.LimparCacheHinos;
var
  I: Integer;
begin
  if FTodosHinosCache <> nil then
  begin
    for I := 0 to FTodosHinosCache.Count - 1 do
      THinoCacheItem(FTodosHinosCache[I]).Free;
    FTodosHinosCache.Clear;
  end;
  FCacheHinosCarregado := False;
end;

procedure TFormHinos.CarregarCacheHinosSeNecessario(AForcarRecarga: Boolean);
var
  qr: TIB_Query;
  Item: THinoCacheItem;
  ListPastas: TStringList;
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
      Item := THinoCacheItem.Create;
      Item.IdHino := qr.FieldByName('ID_HINO').AsInteger;
      Item.Numero := Trim(qr.FieldByName('NUMERO').AsString);
      Item.NumeroLimpo := Trim(RemoverAcentos(Item.Numero));
      Item.Titulo := Trim(qr.FieldByName('TITULO').AsString);
      Item.TituloNorm := AnsiUpperCase(RemoverAcentos(Item.Titulo));
      Item.Autor := Trim(qr.FieldByName('AUTOR').AsString);
      Item.AutorNorm := AnsiUpperCase(RemoverAcentos(Item.Autor));
      Item.Pasta := Trim(qr.FieldByName('PASTA').AsString);
      Item.CaminhoArquivo := Trim(qr.FieldByName('CAMINHO_ARQUIVO').AsString);
      Item.LetraTexto := qr.FieldByName('LETRA_TEXTO').AsString;
      Item.LetraNorm := AnsiUpperCase(RemoverAcentos(Item.LetraTexto));
      Item.TextoBuscaGeral := Item.NumeroLimpo + ' ' + Item.TituloNorm + ' ' + Item.AutorNorm + ' ' + Item.LetraNorm;

      if Item.Pasta <> '' then
        ListPastas.Add(Item.Pasta);

      FTodosHinosCache.Add(Item);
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

function TFormHinos.AvaliarExpressaoBooleana(const ATextoAlvo, ATermoOriginal, ATermoNorm: string;
  AModo: Integer; ASinonimos: Boolean): Boolean;
var
  P, P2, NumW: Integer;
  TermoA, TermoB: string;
  Tokens: TStringList;
  I: Integer;
  TodosCasam, AlgumCasa: Boolean;
begin
  Result := False;
  if ATermoNorm = '' then
  begin
    Result := True;
    Exit;
  end;

  { 1. Se envolto em aspas: Frase Exata }
  if (Length(ATermoNorm) >= 2) and (ATermoNorm[1] = '"') and (ATermoNorm[Length(ATermoNorm)] = '"') then
  begin
    TermoA := Copy(ATermoNorm, 2, Length(ATermoNorm) - 2);
    Result := (Pos(TermoA, ATextoAlvo) > 0);
    Exit;
  end;

  { 2. Operador NOT (ex: JESUS NOT CRUZ) }
  P := Pos(' NOT ', ATermoNorm);
  if P > 0 then
  begin
    TermoA := Trim(Copy(ATermoNorm, 1, P - 1));
    TermoB := Trim(Copy(ATermoNorm, P + 5, Length(ATermoNorm)));
    Result := AvaliarExpressaoBooleana(ATextoAlvo, '', TermoA, AModo, ASinonimos) and
              (not AvaliarExpressaoBooleana(ATextoAlvo, '', TermoB, AModo, ASinonimos));
    Exit;
  end;

  { 3. Operador OR (ex: CEU OR GLORIA) }
  P := Pos(' OR ', ATermoNorm);
  if P > 0 then
  begin
    TermoA := Trim(Copy(ATermoNorm, 1, P - 1));
    TermoB := Trim(Copy(ATermoNorm, P + 4, Length(ATermoNorm)));
    Result := AvaliarExpressaoBooleana(ATextoAlvo, '', TermoA, AModo, ASinonimos) or
              AvaliarExpressaoBooleana(ATextoAlvo, '', TermoB, AModo, ASinonimos);
    Exit;
  end;

  { 4. Operador AND (ex: CEU AND PECADO) }
  P := Pos(' AND ', ATermoNorm);
  if P > 0 then
  begin
    TermoA := Trim(Copy(ATermoNorm, 1, P - 1));
    TermoB := Trim(Copy(ATermoNorm, P + 5, Length(ATermoNorm)));
    Result := AvaliarExpressaoBooleana(ATextoAlvo, '', TermoA, AModo, ASinonimos) and
              AvaliarExpressaoBooleana(ATextoAlvo, '', TermoB, AModo, ASinonimos);
    Exit;
  end;

  { 5. Proximidade dtSearch W/n (ex: FOGO W/5 SANTO) }
  P := Pos(' W/', ATermoNorm);
  if P > 0 then
  begin
    TermoA := Trim(Copy(ATermoNorm, 1, P - 1));
    P2 := P + 3;
    NumW := 5;
    if (P2 <= Length(ATermoNorm)) and (ATermoNorm[P2] in ['0'..'9']) then
      NumW := StrToIntDef(Copy(ATermoNorm, P2, 2), 5);
    TermoB := Trim(Copy(ATermoNorm, P + 5, Length(ATermoNorm)));
    Result := (DistanciaEntrePalavras(ATextoAlvo, TermoA, TermoB) <= NumW);
    Exit;
  end;

  { 6. Sem operadores explicitos: avalia conforme o AModo }
  if (AModo = 3) then // Frase exata
  begin
    Result := (Pos(ATermoNorm, ATextoAlvo) > 0);
    Exit;
  end;

  // Primeiro teste: frase inteira casa diretamente
  if Pos(ATermoNorm, ATextoAlvo) > 0 then
  begin
    Result := True;
    Exit;
  end;

  Tokens := TStringList.Create;
  try
    ExtrairTokensTexto(ATermoNorm, Tokens);
    if Tokens.Count = 0 then
    begin
      Result := (Pos(ATermoNorm, ATextoAlvo) > 0);
      Exit;
    end;

    if AModo = 2 then // Qualquer das palavras (OR implicito)
    begin
      AlgumCasa := False;
      for I := 0 to Tokens.Count - 1 do
        if PalavraOuSinonimosCasam(Tokens[I], ATextoAlvo, ASinonimos) then
        begin
          AlgumCasa := True;
          Break;
        end;
      Result := AlgumCasa;
    end
    else // Todas as palavras (AND implicito) / Booleana padrao
    begin
      TodosCasam := True;
      for I := 0 to Tokens.Count - 1 do
        if not PalavraOuSinonimosCasam(Tokens[I], ATextoAlvo, ASinonimos) then
        begin
          TodosCasam := False;
          Break;
        end;
      Result := TodosCasam;
    end;
  finally
    Tokens.Free;
  end;
end;

function TFormHinos.HinoCorrespondeBuscaPrecomp(Item: THinoCacheItem;
  CompiledQuery: TPrecompiledQuery; const ATermoOriginal, ATermoNorm: string): Boolean;
var
  TextoAlvo: string;
begin
  Result := False;
  if Item = nil then Exit;

  case cboTipoFiltro.ItemIndex of
    1: TextoAlvo := Item.NumeroLimpo;
    2: TextoAlvo := Item.TituloNorm;
    3: TextoAlvo := Item.LetraNorm;
    4: TextoAlvo := Item.AutorNorm;
  else
    TextoAlvo := Item.TextoBuscaGeral;
  end;

  if (CompiledQuery <> nil) and (not CompiledQuery.IsComplex) then
    Result := CompiledQuery.Match(TextoAlvo)
  else
    Result := AvaliarExpressaoBooleana(TextoAlvo, ATermoOriginal, ATermoNorm, FModoBuscaDtSearch, FUsarSinonimos);
end;

procedure TFormHinos.AtualizarStatusHinarios;
begin
  if btnFiltroDtSearch = nil then Exit;

  if (FPastasSelecionadas.Count = 0) or
     ((FTotalHinariosExistentes > 0) and (FPastasSelecionadas.Count >= FTotalHinariosExistentes)) then
  begin
    btnFiltroDtSearch.Caption := 'Hin'#225'rios: Todos [F4]';
    btnFiltroDtSearch.ButtonStyle := wbsSecondary;
  end
  else if FPastasSelecionadas.Count = 1 then
  begin
    btnFiltroDtSearch.Caption := 'Hin'#225'rio: ' + Copy(FPastasSelecionadas[0], 1, 16) + '... [F4]';
    btnFiltroDtSearch.ButtonStyle := wbsPrimary;
  end
  else
  begin
    btnFiltroDtSearch.Caption := Format('Hin'#225'rios: %d Sel. [F4]', [FPastasSelecionadas.Count]);
    btnFiltroDtSearch.ButtonStyle := wbsPrimary;
  end;
end;

procedure TFormHinos.btnFiltroDtSearchClick(Sender: TObject);
var
  TextoPipe: string;
  I: Integer;
begin
  if TFormFiltroHinariosDtSearch.Executar(edtPesquisa, FPastasSelecionadas,
    FSemAcentos, FUsarSinonimos, FModoBuscaDtSearch) then
  begin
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
  MargemDir, EspacoEntre: Integer;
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
  end;

  // Posiciona rigorosamente a partir da margem direita (NUNCA VAI CORTAR)
  btnAbrirPPT.Left := pnlHeader.ClientWidth - MargemDir - btnAbrirPPT.Width;
  btnGerarHino.Left := btnAbrirPPT.Left - EspacoEntre - btnGerarHino.Width;
  btnImprimirLetra.Left := btnGerarHino.Left - EspacoEntre - btnImprimirLetra.Width;
  FBtnLowerThirdOvl3.Left := btnImprimirLetra.Left - EspacoEntre - FBtnLowerThirdOvl3.Width;

  // Evita sobreposicao do subtitulo nos botoes
  if lblSub <> nil then
  begin
    if lblSub.Left + lblSub.Width > FBtnLowerThirdOvl3.Left - 10 then
    begin
      if FBtnLowerThirdOvl3.Left - lblSub.Left - 10 > 100 then
        lblSub.Width := FBtnLowerThirdOvl3.Left - lblSub.Left - 10;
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

procedure TFormHinos.FiltrarHinos;
var
  Termo, TermoNorm, SqlBase, ClSqlIn, IdList, ClSqlPastas: string;
  I, CountMatch, TotalNoEscopo: Integer;
  MatchingIds, NonMatchingIds: TList;
  Item: THinoCacheItem;
  UsarFiltroMemoria, RestringirPastas: Boolean;
  CompiledQuery: TPrecompiledQuery;
begin
  if (FTimerBusca <> nil) and FTimerBusca.Enabled then
    FTimerBusca.Enabled := False;

  Termo := Trim(edtPesquisa.Text);
  TermoNorm := AnsiUpperCase(RemoverAcentos(Termo));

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

  // Se tem termo digitado: usa o motor ultra-rapido pre-compilado em memoria
  UsarFiltroMemoria := (Termo <> '');

  if UsarFiltroMemoria then
  begin
    MatchingIds := TList.Create;
    NonMatchingIds := TList.Create;
    CompiledQuery := TPrecompiledQuery.Create;
    try
      CompiledQuery.Compile(TermoNorm, FModoBuscaDtSearch, FUsarSinonimos);
      TotalNoEscopo := 0;

      for I := 0 to FTodosHinosCache.Count - 1 do
      begin
        Item := THinoCacheItem(FTodosHinosCache[I]);

        // Filtra por hinarios selecionados se houver restricao
        if RestringirPastas and (FPastasSelecionadas.IndexOf(Item.Pasta) < 0) then
          Continue;

        Inc(TotalNoEscopo);

        if HinoCorrespondeBuscaPrecomp(Item, CompiledQuery, Termo, TermoNorm) then
          MatchingIds.Add(TObject(Item.IdHino))
        else
          NonMatchingIds.Add(TObject(Item.IdHino));
      end;

      if MatchingIds.Count = 0 then
      begin
        SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE 1=0';
      end
      else if MatchingIds.Count = TotalNoEscopo then
      begin
        // Todos os hinos do escopo casam: dispensa clausula IN gigantesca
        SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS ';
        if RestringirPastas then
          SqlBase := SqlBase + 'WHERE PASTA IN (' + ClSqlPastas + ') ';
        SqlBase := SqlBase + 'ORDER BY NUMERO, TITULO';
      end
      else if MatchingIds.Count <= (TotalNoEscopo div 2) then
      begin
        // Menos da metade casa: usa ID_HINO IN (poucos IDs)
        SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE ';
        IdList := '';
        ClSqlIn := '';
        CountMatch := 0;
        for I := 0 to MatchingIds.Count - 1 do
        begin
          if IdList <> '' then
            IdList := IdList + ',';
          IdList := IdList + IntToStr(Integer(MatchingIds[I]));
          Inc(CountMatch);

          if (CountMatch mod 1000 = 0) or (I = MatchingIds.Count - 1) then
          begin
            if ClSqlIn <> '' then
              ClSqlIn := ClSqlIn + ' OR ';
            ClSqlIn := ClSqlIn + 'ID_HINO IN (' + IdList + ')';
            IdList := '';
          end;
        end;
        SqlBase := SqlBase + '(' + ClSqlIn + ') ORDER BY NUMERO, TITULO';
      end
      else
      begin
        // Mais da metade casa: usa ID_HINO NOT IN (poucos IDs excluidos)
        SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE ';
        if RestringirPastas then
          SqlBase := SqlBase + 'PASTA IN (' + ClSqlPastas + ') AND ';

        IdList := '';
        ClSqlIn := '';
        CountMatch := 0;
        for I := 0 to NonMatchingIds.Count - 1 do
        begin
          if IdList <> '' then
            IdList := IdList + ',';
          IdList := IdList + IntToStr(Integer(NonMatchingIds[I]));
          Inc(CountMatch);

          if (CountMatch mod 1000 = 0) or (I = NonMatchingIds.Count - 1) then
          begin
            if ClSqlIn <> '' then
              ClSqlIn := ClSqlIn + ' AND ';
            ClSqlIn := ClSqlIn + 'ID_HINO NOT IN (' + IdList + ')';
            IdList := '';
          end;
        end;
        SqlBase := SqlBase + '(' + ClSqlIn + ') ORDER BY NUMERO, TITULO';
      end;

      dmDados.qrHinos.DisableControls;
      try
        dmDados.qrHinos.Close;
        dmDados.qrHinos.SQL.Text := SqlBase;
        dmDados.qrHinos.Open;
      finally
        dmDados.qrHinos.EnableControls;
      end;
    finally
      CompiledQuery.Free;
      MatchingIds.Free;
      NonMatchingIds.Free;
    end;
  end
  else
  begin
    // Sem termo digitado: busca direta filtrando pelos hinarios selecionados
    SqlBase := 'SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO FROM HINOS WHERE 1=1 ';

    if RestringirPastas then
      SqlBase := SqlBase + ' AND PASTA IN (' + ClSqlPastas + ')';

    SqlBase := SqlBase + ' ORDER BY NUMERO, TITULO';
    dmDados.qrHinos.DisableControls;
    try
      dmDados.qrHinos.Close;
      dmDados.qrHinos.SQL.Text := SqlBase;
      dmDados.qrHinos.Open;
    finally
      dmDados.qrHinos.EnableControls;
    end;
  end;

  lblContador.Caption := Format('Total de Hinos Exibidos: %d', [dmDados.qrHinos.RecordCount]);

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
  end;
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
    // Durante a digitacao: ativa o debounce para digitação instantanea sem travar o teclado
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
  else if Key = VK_F4 then
  begin
    Key := 0;
    btnFiltroDtSearchClick(nil);
  end
  else if Key = VK_F2 then
  begin
    Key := 0;
    btnGerarHinoClick(nil);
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
  else if Key = VK_F4 then
  begin
    Key := 0;
    btnFiltroDtSearchClick(nil);
  end
  else if Key = VK_F2 then
  begin
    Key := 0;
    btnGerarHinoClick(nil);
  end
  else if (Key = Ord('P')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnImprimirLetraClick(nil);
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
  Num, Tit, Aut, Hin, Trecho: string;
  Card0: TCardBlocoHino;
  MonIdx, J: Integer;
begin
  Tit := Trim(FPrevTitulo);
  Num := Trim(FPrevNumero);
  Aut := Trim(FPrevAutor);
  Hin := Trim(FPrevHinario);

  if (Tit = '') and (dmDados <> nil) and (dmDados.qrHinos <> nil) and
     dmDados.qrHinos.Active and (not dmDados.qrHinos.IsEmpty) then
  begin
    Num := Trim(dmDados.qrHinos.FieldByName('NUMERO').AsString);
    Tit := Trim(dmDados.qrHinos.FieldByName('TITULO').AsString);
    Aut := Trim(dmDados.qrHinos.FieldByName('AUTOR').AsString);
    Hin := Trim(dmDados.qrHinos.FieldByName('PASTA').AsString);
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

  if (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(3) and
     SameText(FormExibicao.TituloOverlayCanal(3), Payload.Headline) then
  begin
    FormExibicao.DesativarOverlayCanal(3);
    Exit;
  end;

  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  MonIdx := udmDados.G_MonitorPadrao;
  if MonIdx < 0 then MonIdx := 0;
  FormExibicao.ConfigurarMonitor(MonIdx);
  FormExibicao.ExibirTituloOverlayGT(3, Payload);
end;

end.
