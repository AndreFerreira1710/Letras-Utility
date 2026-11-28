unit uFormImpressaoHino;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Jpeg, Printers, WinSpool, ComObj, Variants,
  uWebButton, uWebLabel, uWebPanel, uWebInput;

type
  TBlocoHino = class
  public
    IsCoro: Boolean;
    Linhas: TStringList;
    constructor Create;
    destructor Destroy; override;
  end;

  TItemLinhaPagina = class
  public
    Texto: string;
    IsCoro: Boolean;
    IsSeparador: Boolean;
  end;

  TPaginaHino = class
  public
    Linhas: TList;
    constructor Create;
    destructor Destroy; override;
  end;

  TFormImpressaoHino = class(TForm)
    pnlToolbar: TWebPanel;
    btnImprimir: TWebButton;
    lblImpressora: TWebLabel;
    cboImpressoras: TWebComboBox;
    btnPropriedades: TWebButton;
    btnSalvarWord: TWebButton;
    btnAbrirWord: TWebButton;
    btnPaginaAnterior: TWebButton;
    lblStatusPagina: TWebLabel;
    btnPaginaProxima: TWebButton;
    cboZoom: TWebComboBox;
    btnFechar: TWebButton;
    sbxPreview: TScrollBox;
    pnlFolhaContainer: TWebPanel;
    pbFolha: TPaintBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure pbFolhaPaint(Sender: TObject);
    procedure btnImprimirClick(Sender: TObject);
    procedure btnPropriedadesClick(Sender: TObject);
    procedure btnSalvarWordClick(Sender: TObject);
    procedure btnAbrirWordClick(Sender: TObject);
    procedure btnPaginaAnteriorClick(Sender: TObject);
    procedure btnPaginaProximaClick(Sender: TObject);
    procedure cboZoomChange(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FIdHino: Integer;
    FNumero: string;
    FTitulo: string;
    FAutor: string;
    FCaminhoPPTX: string;
    FLetraTexto: string;
    FCaminhoDocxTemp: string;
    FBlocos: TList;
    FPaginas: TList;
    FPaginaAtual: Integer;
    FTotalPaginas: Integer;
    FZoomIndex: Integer; // 0=75%, 1=100%, 2=125%
    FLogoBmp: TBitmap;

    procedure CarregarLogo;
    procedure CarregarImpressoras;
    procedure ProcessarExtracaoDocx;
    procedure CalcularPaginacao;
    procedure AtualizarControlesNavegacao;
    procedure RedimensionarFolha;
    function ObterFatorEscala: Double;
    function AbrirPreferenciasDriver(const APrinterName: string): Boolean;
    procedure ImprimirDocumento(const APrinterName: string);
    procedure ImprimirPeloWord(const ADocxPath, APrinterName: string);
    procedure ImprimirPeloDelphiCanvas(const APrinterName: string);
  public
    procedure CarregarHino(const AIdHino: Integer; const ANumero, ATitulo, AAutor, ACaminhoPPTX, ALetraTexto: string);
    property IdHino: Integer read FIdHino;
  end;

var
  FormImpressaoHino: TFormImpressaoHino;

implementation

uses
  ShellAPI, udmDados, uFormAguarde, uWebDialog, uAbas;

{$R *.dfm}

function SanitizarArgPS(const AValor: string): string;
var
  I: Integer;
  Ch: Char;
begin
  Result := '';
  for I := 1 to Length(AValor) do
  begin
    Ch := AValor[I];
    if not (Ch in [#0, #10, #13, '"', '`', '$', ';', '|', '&']) then
      Result := Result + Ch;
  end;
  Result := Trim(Result);
end;

{ TBlocoHino }

constructor TBlocoHino.Create;
begin
  inherited Create;
  Linhas := TStringList.Create;
end;

destructor TBlocoHino.Destroy;
begin
  Linhas.Free;
  inherited Destroy;
end;

{ TPaginaHino }

constructor TPaginaHino.Create;
begin
  inherited Create;
  Linhas := TList.Create;
end;

destructor TPaginaHino.Destroy;
var
  I: Integer;
begin
  for I := 0 to Linhas.Count - 1 do
    TItemLinhaPagina(Linhas[I]).Free;
  Linhas.Free;
  inherited Destroy;
end;

{ TFormImpressaoHino }

procedure TFormImpressaoHino.FormCreate(Sender: TObject);
begin
  FBlocos := TList.Create;
  FPaginas := TList.Create;
  FPaginaAtual := 1;
  FTotalPaginas := 1;
  FZoomIndex := 1; // 100%
  FLogoBmp := TBitmap.Create;

  CarregarLogo;
  CarregarImpressoras;
  cboZoom.ItemIndex := 1;
end;

procedure TFormImpressaoHino.FormDestroy(Sender: TObject);
var
  I: Integer;
begin
  if (FCaminhoDocxTemp <> '') and FileExists(FCaminhoDocxTemp) then
    SysUtils.DeleteFile(FCaminhoDocxTemp);

  for I := 0 to FBlocos.Count - 1 do
    TBlocoHino(FBlocos[I]).Free;
  FBlocos.Free;

  for I := 0 to FPaginas.Count - 1 do
    TPaginaHino(FPaginas[I]).Free;
  FPaginas.Free;

  FLogoBmp.Free;
end;

function ResolverArquivoRecurso(const ARelPath: string): string;
var
  AppDir, Cand: string;
begin
  AppDir := ExtractFilePath(ParamStr(0));
  Cand := AppDir + ARelPath;
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;
  Cand := AppDir + 'SCRIPTS\' + ExtractFileName(ARelPath);
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;
  Cand := ExpandFileName(AppDir + '..\' + ARelPath);
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;
  Result := AppDir + ARelPath;
end;

procedure TFormImpressaoHino.CarregarLogo;
var
  CaminhoJpg: string;
  Jpg: TJpegImage;
begin
  CaminhoJpg := ResolverArquivoRecurso('HINOS_IMPRESSOS\logo_cabecalho.jpg');

  if FileExists(CaminhoJpg) then
  begin
    Jpg := TJpegImage.Create;
    try
      Jpg.LoadFromFile(CaminhoJpg);
      FLogoBmp.Assign(Jpg);
    except
    end;
    Jpg.Free;
  end;
end;

procedure TFormImpressaoHino.CarregarImpressoras;
var
  I: Integer;
begin
  cboImpressoras.Items.Clear;
  try
    for I := 0 to Printer.Printers.Count - 1 do
      cboImpressoras.Items.Add(Printer.Printers[I]);

    if Printer.Printers.Count > 0 then
    begin
      if (Printer.PrinterIndex >= 0) and (Printer.PrinterIndex < cboImpressoras.Items.Count) then
        cboImpressoras.ItemIndex := Printer.PrinterIndex
      else
        cboImpressoras.ItemIndex := 0;
    end
    else
    begin
      cboImpressoras.Items.Add('(Nenhuma impressora instalada)');
      cboImpressoras.ItemIndex := 0;
    end;
  except
    on E: Exception do
    begin
      cboImpressoras.Items.Add('Erro ao listar impressoras');
      cboImpressoras.ItemIndex := 0;
    end;
  end;
end;

procedure TFormImpressaoHino.CarregarHino(const AIdHino: Integer; const ANumero, ATitulo, AAutor, ACaminhoPPTX, ALetraTexto: string);
begin
  FIdHino := AIdHino;
  FNumero := Trim(ANumero);
  FTitulo := Trim(ATitulo);
  FAutor := Trim(AAutor);
  FCaminhoPPTX := Trim(ACaminhoPPTX);
  FLetraTexto := Trim(ALetraTexto);

  ProcessarExtracaoDocx;
  CalcularPaginacao;
  FPaginaAtual := 1;
  AtualizarControlesNavegacao;
  RedimensionarFolha;
  pbFolha.Invalidate;
end;

procedure TFormImpressaoHino.ProcessarExtracaoDocx;
var
  Script, Modelo, TmpDir, TmpTxt, TmpDocx, TmpEntrada, TituloCompleto, PptxFinal: string;
  Cmd: string;
  SI: TStartupInfo;
  PI: TProcessInformation;
  LinhasArq: TStringList;
  I: Integer;
  BlocoAtual: TBlocoHino;
  Linha: string;
  StartTick: Cardinal;
begin
  Script := ResolverArquivoRecurso('gerar_docx_hino.ps1');
  Modelo := ResolverArquivoRecurso('HINOS_IMPRESSOS\Modelo Hinos Impressos.docx');

  TituloCompleto := FNumero;
  if TituloCompleto <> '' then
    TituloCompleto := TituloCompleto + ' - ' + FTitulo
  else
    TituloCompleto := FTitulo;

  // Resolve caminho completo do PPTX
  PptxFinal := FCaminhoPPTX;
  if (PptxFinal <> '') and not FileExists(PptxFinal) then
  begin
    if (G_CaminhoHinos <> '') and FileExists(IncludeTrailingPathDelimiter(G_CaminhoHinos) + PptxFinal) then
      PptxFinal := IncludeTrailingPathDelimiter(G_CaminhoHinos) + PptxFinal
    else if FileExists(ExtractFilePath(ParamStr(0)) + PptxFinal) then
      PptxFinal := ExtractFilePath(ParamStr(0)) + PptxFinal;
  end;

  if (FCaminhoDocxTemp <> '') and FileExists(FCaminhoDocxTemp) then
    SysUtils.DeleteFile(FCaminhoDocxTemp);
  FCaminhoDocxTemp := '';

  SetLength(TmpDir, MAX_PATH + 1);
  SetLength(TmpDir, GetTempPath(MAX_PATH, PChar(TmpDir)));
  TmpDir := IncludeTrailingPathDelimiter(TmpDir);

  TmpTxt := TmpDir + Format('hino_imp_%d_%d_%d.txt', [FIdHino, GetCurrentProcessId, GetTickCount]);
  TmpDocx := TmpDir + Format('hino_imp_%d_%d_%d.docx', [FIdHino, GetCurrentProcessId, GetTickCount]);
  TmpEntrada := TmpDir + Format('hino_raw_%d_%d_%d.txt', [FIdHino, GetCurrentProcessId, GetTickCount]);

  if FileExists(Script) and FileExists(Modelo) then
  begin
    FCaminhoDocxTemp := TmpDocx;
    LinhasArq := TStringList.Create;
    try
      LinhasArq.Text := FLetraTexto;
      LinhasArq.SaveToFile(TmpEntrada);
    finally
      LinhasArq.Free;
    end;

    Cmd := 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + SanitizarArgPS(Script) + '"' +
           ' -Modelo "' + SanitizarArgPS(Modelo) + '"' +
           ' -Titulo "' + SanitizarArgPS(TituloCompleto) + '"' +
           ' -SaidaDocx "' + SanitizarArgPS(TmpDocx) + '"' +
           ' -SaidaTxt "' + SanitizarArgPS(TmpTxt) + '"';

    if (PptxFinal <> '') and FileExists(PptxFinal) then
      Cmd := Cmd + ' -Pptx "' + SanitizarArgPS(PptxFinal) + '"';
    if FileExists(TmpEntrada) then
      Cmd := Cmd + ' -TextoEntrada "' + SanitizarArgPS(TmpEntrada) + '"';

    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;

    ExibirAguarde(True, 'Formatando Letra do Hino...',
      'Montando estrofes e identificando coros para impress'#227'o...');
    try
      if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
      begin
        try
          StartTick := GetTickCount;
          while WaitForSingleObject(PI.hProcess, 35) = WAIT_TIMEOUT do
          begin
            if Application.Terminated or (csDestroying in ComponentState) or
               (GetTickCount - StartTick >= 45000) then
            begin
              TerminateProcess(PI.hProcess, 1);
              Break;
            end;
            if FormAguarde <> nil then
              FormAguarde.AvancarAnimacao
            else
              Application.ProcessMessages;
          end;
        finally
          CloseHandle(PI.hProcess);
          CloseHandle(PI.hThread);
        end;
      end;
    finally
      ExibirAguarde(False);
      if (TmpEntrada <> '') and FileExists(TmpEntrada) then
        SysUtils.DeleteFile(TmpEntrada);
    end;
  end;

  // Carrega FBlocos a partir do arquivo TmpTxt
  for I := 0 to FBlocos.Count - 1 do
    TBlocoHino(FBlocos[I]).Free;
  FBlocos.Clear;

  try
    if FileExists(TmpTxt) then
    begin
      LinhasArq := TStringList.Create;
      try
        LinhasArq.LoadFromFile(TmpTxt);
        BlocoAtual := nil;
        for I := 0 to LinhasArq.Count - 1 do
        begin
          Linha := Trim(LinhasArq[I]);
          if Linha = '' then Continue;
          if SameText(Copy(Linha, 1, 7), 'TITULO=') then
            Continue;

          if (Linha = '[CORO]') or (Linha = '[ESTROFE]') then
          begin
            BlocoAtual := TBlocoHino.Create;
            BlocoAtual.IsCoro := (Linha = '[CORO]');
            FBlocos.Add(BlocoAtual);
          end
          else if Linha = '---' then
          begin
            BlocoAtual := nil;
          end
          else if BlocoAtual <> nil then
          begin
            BlocoAtual.Linhas.Add(LinhasArq[I]);
          end;
        end;
      finally
        LinhasArq.Free;
      end;
    end;
  finally
    if (TmpTxt <> '') and FileExists(TmpTxt) then
      SysUtils.DeleteFile(TmpTxt);
  end;

  // Se nao gerou blocos, cria bloco fallback da letra
  if FBlocos.Count = 0 then
  begin
    BlocoAtual := TBlocoHino.Create;
    BlocoAtual.IsCoro := False;
    BlocoAtual.Linhas.Text := FLetraTexto;
    FBlocos.Add(BlocoAtual);
  end;
end;

procedure TFormImpressaoHino.CalcularPaginacao;
var
  I, J: Integer;
  Bloco: TBlocoHino;
  PagAtual: TPaginaHino;
  Item: TItemLinhaPagina;
  LinhasNaPag, MaxLinhas: Integer;
begin
  for I := 0 to FPaginas.Count - 1 do
    TPaginaHino(FPaginas[I]).Free;
  FPaginas.Clear;

  PagAtual := TPaginaHino.Create;
  FPaginas.Add(PagAtual);
  LinhasNaPag := 0;

  for I := 0 to FBlocos.Count - 1 do
  begin
    Bloco := TBlocoHino(FBlocos[I]);
    if FPaginas.Count = 1 then
      MaxLinhas := 26 // Na primeira pagina tem cabecalho, titulo e logo
    else
      MaxLinhas := 32; // Paginas seguintes cabem mais linhas

    // Se o bloco inteiro nao couber na pagina e a pagina ja tiver linhas, pula pagina
    if (LinhasNaPag > 0) and ((LinhasNaPag + Bloco.Linhas.Count + 1) > MaxLinhas) then
    begin
      PagAtual := TPaginaHino.Create;
      FPaginas.Add(PagAtual);
      LinhasNaPag := 0;
      MaxLinhas := 32;
    end;

    for J := 0 to Bloco.Linhas.Count - 1 do
    begin
      if (LinhasNaPag >= MaxLinhas) then
      begin
        PagAtual := TPaginaHino.Create;
        FPaginas.Add(PagAtual);
        LinhasNaPag := 0;
        MaxLinhas := 32;
      end;

      Item := TItemLinhaPagina.Create;
      Item.Texto := Bloco.Linhas[J];
      Item.IsCoro := Bloco.IsCoro;
      Item.IsSeparador := False;
      PagAtual.Linhas.Add(Item);
      Inc(LinhasNaPag);
    end;

    // Linha em branco separadora entre estrofes
    if (I < FBlocos.Count - 1) and (LinhasNaPag < MaxLinhas) then
    begin
      Item := TItemLinhaPagina.Create;
      Item.Texto := '';
      Item.IsCoro := False;
      Item.IsSeparador := True;
      PagAtual.Linhas.Add(Item);
      Inc(LinhasNaPag);
    end;
  end;

  FTotalPaginas := FPaginas.Count;
  if FTotalPaginas < 1 then FTotalPaginas := 1;
  if FPaginaAtual > FTotalPaginas then FPaginaAtual := FTotalPaginas;
end;

procedure TFormImpressaoHino.AtualizarControlesNavegacao;
begin
  lblStatusPagina.Caption := Format('P'#225'gina %d de %d', [FPaginaAtual, FTotalPaginas]);
  btnPaginaAnterior.Enabled := (FPaginaAtual > 1);
  btnPaginaProxima.Enabled := (FPaginaAtual < FTotalPaginas);
end;

function TFormImpressaoHino.ObterFatorEscala: Double;
begin
  case FZoomIndex of
    0: Result := 0.75;
    1: Result := 1.00;
    2: Result := 1.25;
  else
    Result := 1.00;
  end;
end;

procedure TFormImpressaoHino.RedimensionarFolha;
var
  Escala: Double;
  FolhaW, FolhaH: Integer;
begin
  Escala := ObterFatorEscala;
  FolhaW := Round(794 * Escala);
  FolhaH := Round(1123 * Escala);

  pnlFolhaContainer.Width := FolhaW + 16;
  pnlFolhaContainer.Height := FolhaH + 24;

  pbFolha.Width := FolhaW;
  pbFolha.Height := FolhaH;
  pbFolha.Left := 8;
  pbFolha.Top := 8;

  // Centraliza o container horizontalmente no scrollbox
  if sbxPreview.ClientWidth > pnlFolhaContainer.Width then
    pnlFolhaContainer.Left := (sbxPreview.ClientWidth - pnlFolhaContainer.Width) div 2
  else
    pnlFolhaContainer.Left := 16;

  pnlFolhaContainer.Top := 16;
end;

procedure TFormImpressaoHino.FormResize(Sender: TObject);
begin
  RedimensionarFolha;
end;

procedure TFormImpressaoHino.pbFolhaPaint(Sender: TObject);
var
  C: TCanvas;
  Escala: Double;
  PageW, PageH: Integer;
  MargemEsq, MargemDir: Integer;
  Y, LineH, LogoW, LogoH, TitW: Integer;
  I: Integer;
  Pagina: TPaginaHino;
  Item: TItemLinhaPagina;
  TitExibir, PagStr: string;
begin
  C := pbFolha.Canvas;
  Escala := ObterFatorEscala;
  PageW := pbFolha.Width;
  PageH := pbFolha.Height;
  MargemEsq := Round(70 * Escala);
  MargemDir := PageW - Round(60 * Escala);

  // 1. Fundo da Folha Branca com Sombra suave
  C.Brush.Color := clWhite;
  C.FillRect(Rect(0, 0, PageW, PageH));

  // Borda suave ao redor da folha
  C.Pen.Color := RGB(203, 213, 225); // Slate 300
  C.Pen.Width := 1;
  C.Brush.Style := bsClear;
  C.Rectangle(0, 0, PageW, PageH);

  // 2. Cabeçalho (Página 1 tem cabeçalho completo no modelo Word)
  if FPaginaAtual = 1 then
  begin
    // Faixa azul decorativa no topo
    C.Brush.Color := RGB(68, 114, 196); // #4472C4 Azul Accent1 do Word
    C.Brush.Style := bsSolid;
    C.FillRect(Rect(0, 0, PageW, Round(6 * Escala)));

    // Desenha Logotipo se disponível
    if (FLogoBmp <> nil) and (FLogoBmp.Width > 0) then
    begin
      LogoW := Round(62 * Escala);
      LogoH := Round(62 * Escala);
      C.StretchDraw(Rect(MargemEsq, Round(24 * Escala), MargemEsq + LogoW, Round(24 * Escala) + LogoH), FLogoBmp);
    end
    else
      LogoW := 0;

    // Textos Institucionais
    C.Brush.Style := bsClear;
    C.Font.Name := 'Segoe UI';
    C.Font.Size := Round(11 * Escala);
    C.Font.Style := [fsBold, fsItalic];
    C.Font.Color := RGB(68, 114, 196);
    C.TextOut(MargemEsq + LogoW + Round(12 * Escala), Round(30 * Escala), 'TABERN'#193'CULO DA F'#201' - UBERL'#194'NDIA / MG');

    C.Font.Size := Round(9 * Escala);
    C.Font.Style := [fsItalic];
    C.Font.Color := RGB(100, 116, 139);
    C.TextOut(MargemEsq + LogoW + Round(12 * Escala), Round(54 * Escala), 'Equipe Somente Crer');

    // Linha divisória horizontal sutil
    C.Pen.Color := RGB(226, 232, 240);
    C.MoveTo(MargemEsq, Round(98 * Escala));
    C.LineTo(MargemDir, Round(98 * Escala));

    // Título do Hino em destaque (Centralizado, #4472C4, Negrito)
    TitExibir := FTitulo;
    if FNumero <> '' then
      TitExibir := FNumero + ' - ' + FTitulo;

    C.Font.Name := 'Segoe UI';
    C.Font.Size := Round(19 * Escala);
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(68, 114, 196);
    TitW := C.TextWidth(TitExibir);
    C.TextOut((PageW - TitW) div 2, Round(118 * Escala), TitExibir);

    Y := Round(178 * Escala);
  end
  else
  begin
    // Cabeçalho simplificado nas páginas seguintes
    C.Brush.Color := RGB(68, 114, 196);
    C.Brush.Style := bsSolid;
    C.FillRect(Rect(0, 0, PageW, Round(4 * Escala)));

    C.Brush.Style := bsClear;
    C.Font.Name := 'Segoe UI';
    C.Font.Size := Round(10 * Escala);
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(100, 116, 139);
    C.TextOut(MargemEsq, Round(22 * Escala), FTitulo + ' (Continua'#231#227'o)');

    C.Pen.Color := RGB(226, 232, 240);
    C.MoveTo(MargemEsq, Round(44 * Escala));
    C.LineTo(MargemDir, Round(44 * Escala));

    Y := Round(62 * Escala);
  end;

  // 3. Desenho dos Versos da Página
  if (FPaginaAtual >= 1) and (FPaginaAtual <= FPaginas.Count) then
  begin
    Pagina := TPaginaHino(FPaginas[FPaginaAtual - 1]);
    C.Font.Name := 'Calibri';
    C.Font.Size := Round(14 * Escala);
    LineH := Round(24 * Escala);

    for I := 0 to Pagina.Linhas.Count - 1 do
    begin
      Item := TItemLinhaPagina(Pagina.Linhas[I]);
      if Item.IsSeparador then
      begin
        Inc(Y, Round(LineH * 0.75));
        Continue;
      end;

      if Item.IsCoro then
      begin
        C.Font.Style := [fsBold];
        C.Font.Color := RGB(15, 23, 42); // Coro em NEGRITO
      end
      else
      begin
        C.Font.Style := [];
        C.Font.Color := RGB(30, 41, 59); // Normal
      end;

      C.TextOut(MargemEsq, Y, Item.Texto);
      Inc(Y, LineH);
    end;
  end;

  // 4. Rodapé da Folha (Página X de Y)
  C.Pen.Color := RGB(241, 245, 249);
  C.MoveTo(MargemEsq, PageH - Round(36 * Escala));
  C.LineTo(MargemDir, PageH - Round(36 * Escala));

  C.Font.Name := 'Segoe UI';
  C.Font.Size := Round(9 * Escala);
  C.Font.Style := [];
  C.Font.Color := RGB(148, 163, 184);
  PagStr := Format('P'#225'gina %d de %d', [FPaginaAtual, FTotalPaginas]);
  C.TextOut((PageW - C.TextWidth(PagStr)) div 2, PageH - Round(28 * Escala), PagStr);
end;

function ApiDocumentProperties(hWnd: HWND; hPrinter: THandle; pDeviceName: PChar;
  pDevModeOutput, pDevModeInput: PDeviceMode; fMode: DWORD): Longint; stdcall;
  external 'winspool.drv' name 'DocumentPropertiesA';

function TFormImpressaoHino.AbrirPreferenciasDriver(const APrinterName: string): Boolean;
var
  hPrinter: THandle;
  DevMode: PDeviceMode;
  Needed: Integer;
  Res: Longint;
begin
  Result := False;
  if not OpenPrinter(PChar(APrinterName), hPrinter, nil) then
  begin
    WebErro('N'#227'o foi poss'#237'vel conectar com a impressora "' + APrinterName + '".', 'Impressora');
    Exit;
  end;
  try
    Needed := ApiDocumentProperties(Handle, hPrinter, PChar(APrinterName), nil, nil, 0);
    if Needed <= 0 then Exit;

    GetMem(DevMode, Needed);
    try
      ApiDocumentProperties(Handle, hPrinter, PChar(APrinterName), DevMode, nil, DM_OUT_BUFFER);
      Res := ApiDocumentProperties(Handle, hPrinter, PChar(APrinterName), DevMode, DevMode,
        DM_IN_PROMPT or DM_OUT_BUFFER or DM_IN_BUFFER);
      Result := (Res = IDOK);
    finally
      FreeMem(DevMode);
    end;
  finally
    ClosePrinter(hPrinter);
  end;
end;

procedure TFormImpressaoHino.btnPropriedadesClick(Sender: TObject);
var
  NomeImpressora: string;
begin
  if cboImpressoras.ItemIndex < 0 then
  begin
    WebAlerta('Selecione uma impressora na lista primeiro.', 'Impressora');
    Exit;
  end;

  NomeImpressora := cboImpressoras.Items[cboImpressoras.ItemIndex];
  AbrirPreferenciasDriver(NomeImpressora);
end;

procedure TFormImpressaoHino.btnImprimirClick(Sender: TObject);
var
  NomeImpressora: string;
begin
  if cboImpressoras.ItemIndex < 0 then
  begin
    WebAlerta('Selecione uma impressora na lista para imprimir.', 'Impressora');
    Exit;
  end;

  NomeImpressora := cboImpressoras.Items[cboImpressoras.ItemIndex];

  // Abre as preferências de impressão antes de imprimir, exatamente como solicitado
  AbrirPreferenciasDriver(NomeImpressora);

  // Procede com o envio para a impressora
  ImprimirDocumento(NomeImpressora);
end;

procedure TFormImpressaoHino.ImprimirDocumento(const APrinterName: string);
var
  Sucesso: Boolean;
begin
  Sucesso := False;
  ExibirAguarde(True, 'Enviando para a Impressora...',
    'Preparando p'#225'ginas do hino para "' + APrinterName + '"...');
  try
    try
      // Tenta imprimir via Microsoft Word se disponível (garante 100% de fidelidade ao modelo .docx)
      ImprimirPeloWord(FCaminhoDocxTemp, APrinterName);
      Sucesso := True;
    except
      try
        // Fallback robusto direto via Delphi Canvas do TPrinter
        ImprimirPeloDelphiCanvas(APrinterName);
        Sucesso := True;
      except
        on E: Exception do
          WebErro('Ocorreu um erro ao imprimir:' + #13#10 + E.Message, 'Falha na Impress'#227'o');
      end;
    end;
  finally
    ExibirAguarde(False);
  end;

  if Sucesso then
  begin
    WebSucesso('O hino "' + FNumero + ' - ' + FTitulo + '" foi enviado com sucesso para a impressora:' + #13#10 +
      APrinterName, 'Impress'#227'o Conclu'#237'da');
  end;
end;

procedure TFormImpressaoHino.ImprimirPeloWord(const ADocxPath, APrinterName: string);
var
  WordApp, Doc: Variant;
begin
  if not FileExists(ADocxPath) then
    raise Exception.Create('Arquivo Word tempor'#225'rio n'#227'o encontrado.');

  WordApp := Unassigned;
  Doc := Unassigned;
  WordApp := CreateOleObject('Word.Application');
  try
    WordApp.Visible := False;
    WordApp.DisplayAlerts := False;
    Doc := WordApp.Documents.Open(ADocxPath, ReadOnly := True);
    try
      if APrinterName <> '' then
        WordApp.ActivePrinter := APrinterName;
      Doc.PrintOut(Background := False);
    finally
      if not VarIsEmpty(Doc) then
      begin
        try
          Doc.Close(False);
        except
        end;
        Doc := Unassigned;
      end;
    end;
  finally
    if not VarIsEmpty(WordApp) then
    begin
      try
        WordApp.Quit(False);
      except
      end;
      WordApp := Unassigned;
    end;
  end;
end;

procedure TFormImpressaoHino.ImprimirPeloDelphiCanvas(const APrinterName: string);
var
  J, PagIndex: Integer;
  Pagina: TPaginaHino;
  Item: TItemLinhaPagina;
  Y, LineH, LogoW, LogoH, TitW, MargemEsq, MargemDir: Integer;
  TitExibir, PagStr: string;
begin
  if (APrinterName <> '') and (cboImpressoras.ItemIndex >= 0) then
    Printer.PrinterIndex := cboImpressoras.ItemIndex;

  Printer.Title := 'Letras Utility - ' + FNumero + ' - ' + FTitulo;
  Printer.BeginDoc;
  try
    for PagIndex := 0 to FPaginas.Count - 1 do
    begin
      if PagIndex > 0 then
        Printer.NewPage;

      Pagina := TPaginaHino(FPaginas[PagIndex]);
      MargemEsq := Round(Printer.PageWidth * 0.08);
      MargemDir := Round(Printer.PageWidth * 0.92);

      if PagIndex = 0 then
      begin
        // Faixa azul topo
        Printer.Canvas.Brush.Color := RGB(68, 114, 196);
        Printer.Canvas.Brush.Style := bsSolid;
        Printer.Canvas.FillRect(Rect(0, 0, Printer.PageWidth, Round(Printer.PageHeight * 0.008)));

        // Logo
        if (FLogoBmp <> nil) and (FLogoBmp.Width > 0) then
        begin
          LogoW := Round(Printer.PageWidth * 0.08);
          LogoH := LogoW;
          Printer.Canvas.StretchDraw(Rect(MargemEsq, Round(Printer.PageHeight * 0.03), MargemEsq + LogoW, Round(Printer.PageHeight * 0.03) + LogoH), FLogoBmp);
        end
        else
          LogoW := 0;

        Printer.Canvas.Brush.Style := bsClear;
        Printer.Canvas.Font.Name := 'Segoe UI';
        Printer.Canvas.Font.Size := 14;
        Printer.Canvas.Font.Style := [fsBold, fsItalic];
        Printer.Canvas.Font.Color := RGB(68, 114, 196);
        Printer.Canvas.TextOut(MargemEsq + LogoW + 40, Round(Printer.PageHeight * 0.035), 'TABERN'#193'CULO DA F'#201' - UBERL'#194'NDIA / MG');

        Printer.Canvas.Font.Size := 11;
        Printer.Canvas.Font.Style := [fsItalic];
        Printer.Canvas.Font.Color := RGB(100, 116, 139);
        Printer.Canvas.TextOut(MargemEsq + LogoW + 40, Round(Printer.PageHeight * 0.055), 'Equipe Somente Crer');

        // Linha divisória
        Printer.Canvas.Pen.Color := RGB(226, 232, 240);
        Printer.Canvas.MoveTo(MargemEsq, Round(Printer.PageHeight * 0.09));
        Printer.Canvas.LineTo(MargemDir, Round(Printer.PageHeight * 0.09));

        // Título centralizado
        TitExibir := FTitulo;
        if FNumero <> '' then
          TitExibir := FNumero + ' - ' + FTitulo;

        Printer.Canvas.Font.Name := 'Segoe UI';
        Printer.Canvas.Font.Size := 24;
        Printer.Canvas.Font.Style := [fsBold];
        Printer.Canvas.Font.Color := RGB(68, 114, 196);
        TitW := Printer.Canvas.TextWidth(TitExibir);
        Printer.Canvas.TextOut((Printer.PageWidth - TitW) div 2, Round(Printer.PageHeight * 0.11), TitExibir);

        Y := Round(Printer.PageHeight * 0.16);
      end
      else
      begin
        Printer.Canvas.Brush.Color := RGB(68, 114, 196);
        Printer.Canvas.Brush.Style := bsSolid;
        Printer.Canvas.FillRect(Rect(0, 0, Printer.PageWidth, Round(Printer.PageHeight * 0.005)));

        Printer.Canvas.Brush.Style := bsClear;
        Printer.Canvas.Font.Name := 'Segoe UI';
        Printer.Canvas.Font.Size := 12;
        Printer.Canvas.Font.Style := [fsBold];
        Printer.Canvas.Font.Color := RGB(100, 116, 139);
        Printer.Canvas.TextOut(MargemEsq, Round(Printer.PageHeight * 0.02), FTitulo + ' (Continua'#231#227'o)');

        Printer.Canvas.Pen.Color := RGB(226, 232, 240);
        Printer.Canvas.MoveTo(MargemEsq, Round(Printer.PageHeight * 0.04));
        Printer.Canvas.LineTo(MargemDir, Round(Printer.PageHeight * 0.04));

        Y := Round(Printer.PageHeight * 0.06);
      end;

      Printer.Canvas.Font.Name := 'Calibri';
      Printer.Canvas.Font.Size := 18;
      LineH := Round(Printer.Canvas.TextHeight('Wg') * 1.3);

      for J := 0 to Pagina.Linhas.Count - 1 do
      begin
        Item := TItemLinhaPagina(Pagina.Linhas[J]);
        if Item.IsSeparador then
        begin
          Inc(Y, Round(LineH * 0.8));
          Continue;
        end;

        if Item.IsCoro then
        begin
          Printer.Canvas.Font.Style := [fsBold];
          Printer.Canvas.Font.Color := clBlack;
        end
        else
        begin
          Printer.Canvas.Font.Style := [];
          Printer.Canvas.Font.Color := clBlack;
        end;

        Printer.Canvas.TextOut(MargemEsq, Y, Item.Texto);
        Inc(Y, LineH);
      end;

      // Rodapé da página impressa
      Printer.Canvas.Pen.Color := RGB(241, 245, 249);
      Printer.Canvas.MoveTo(MargemEsq, Printer.PageHeight - Round(Printer.PageHeight * 0.04));
      Printer.Canvas.LineTo(MargemDir, Printer.PageHeight - Round(Printer.PageHeight * 0.04));

      Printer.Canvas.Font.Name := 'Segoe UI';
      Printer.Canvas.Font.Size := 10;
      Printer.Canvas.Font.Style := [];
      Printer.Canvas.Font.Color := RGB(148, 163, 184);
      PagStr := Format('P'#225'gina %d de %d', [PagIndex + 1, FPaginas.Count]);
      Printer.Canvas.TextOut((Printer.PageWidth - Printer.Canvas.TextWidth(PagStr)) div 2,
        Printer.PageHeight - Round(Printer.PageHeight * 0.035), PagStr);
    end;
    Printer.EndDoc;
  except
    Printer.Abort;
    raise;
  end;
end;

procedure TFormImpressaoHino.btnSalvarWordClick(Sender: TObject);
var
  SaveDlg: TSaveDialog;
  NomeSugerido: string;
begin
  if (FCaminhoDocxTemp = '') or not FileExists(FCaminhoDocxTemp) then
  begin
    WebAlerta('O documento Word ainda n'#227'o est'#225' pronto para salvar.', 'Aviso');
    Exit;
  end;

  SaveDlg := TSaveDialog.Create(Self);
  try
    NomeSugerido := 'Hino ' + FNumero + ' - ' + FTitulo + '.docx';
    NomeSugerido := StringReplace(NomeSugerido, '/', '_', [rfReplaceAll]);
    NomeSugerido := StringReplace(NomeSugerido, '\', '_', [rfReplaceAll]);
    NomeSugerido := StringReplace(NomeSugerido, ':', '_', [rfReplaceAll]);
    NomeSugerido := StringReplace(NomeSugerido, '*', '_', [rfReplaceAll]);

    SaveDlg.FileName := NomeSugerido;
    SaveDlg.Filter := 'Documento do Microsoft Word (*.docx)|*.docx|Todos os Arquivos (*.*)|*.*';
    SaveDlg.DefaultExt := 'docx';
    SaveDlg.Options := [ofOverwritePrompt, ofEnableSizing];

    if SaveDlg.Execute then
    begin
      CopyFile(PChar(FCaminhoDocxTemp), PChar(SaveDlg.FileName), False);
      WebSucesso('O hino foi salvo no modelo Word com sucesso:' + #13#10 + SaveDlg.FileName,
        'Documento Word Salvo');
    end;
  finally
    SaveDlg.Free;
  end;
end;

procedure TFormImpressaoHino.btnAbrirWordClick(Sender: TObject);
var
  Res: Cardinal;
begin
  if (FCaminhoDocxTemp = '') or not FileExists(FCaminhoDocxTemp) then
  begin
    WebAlerta('O documento Word ainda n'#227'o est'#225' pronto para abrir.', 'Aviso');
    Exit;
  end;

  Res := ShellExecute(Handle, 'open', PChar(FCaminhoDocxTemp), nil, nil, SW_SHOWNORMAL);
  if Res <= 32 then
    WebErro('N'#227'o foi poss'#237'vel abrir o arquivo no Microsoft Word.', 'Erro ao Abrir');
end;

procedure TFormImpressaoHino.btnPaginaAnteriorClick(Sender: TObject);
begin
  if FPaginaAtual > 1 then
  begin
    Dec(FPaginaAtual);
    AtualizarControlesNavegacao;
    pbFolha.Invalidate;
  end;
end;

procedure TFormImpressaoHino.btnPaginaProximaClick(Sender: TObject);
begin
  if FPaginaAtual < FTotalPaginas then
  begin
    Inc(FPaginaAtual);
    AtualizarControlesNavegacao;
    pbFolha.Invalidate;
  end;
end;

procedure TFormImpressaoHino.cboZoomChange(Sender: TObject);
begin
  FZoomIndex := cboZoom.ItemIndex;
  RedimensionarFolha;
  pbFolha.Invalidate;
end;

procedure TFormImpressaoHino.btnFecharClick(Sender: TObject);
begin
  GerenciadorAbas.FecharAbaDoForm(Self);
end;

procedure TFormImpressaoHino.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = Ord('P')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnImprimirClick(nil);
  end
  else if (Key = Ord('S')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnSalvarWordClick(nil);
  end
  else if (Key = Ord('W')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnFecharClick(nil);
  end
  else if Key = VK_PRIOR then
  begin
    Key := 0;
    btnPaginaAnteriorClick(nil);
  end
  else if Key = VK_NEXT then
  begin
    Key := 0;
    btnPaginaProximaClick(nil);
  end;
end;

end.
