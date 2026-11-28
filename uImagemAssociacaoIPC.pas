unit uImagemAssociacaoIPC;

{==============================================================================
  Letras Utility - IPC Single-Instance, Associacao de Arquivos de Imagem no
  Windows (HKCU sem exigir UAC Admin) e Renderizador Inteligente de Projecao
  com os 12 Recursos Avancados:
    1. Ponteiro Laser Virtual Suave (Laser Pointer com halo e rastro curto)
    2. Zoom Cinematografico Animado (Interpolacao Smooth Pan & Zoom 60 FPS)
    3. Marca-Texto Fluorescente Reto + Caneta Livre (Highlighter AlphaBlend)
    4. Legenda / Rotulo Instantaneo de Rodape (Lower-Third sobre a Imagem)
    5. Fundo Inteligente Anti-Faixa Preta (Ambient Blur Background 16:9)
    6. Modo Comparacao Lado a Lado no Telao (Split-Screen 2 Imagens)
    7. Pinos Numerados de Explicacao (1, 2, 3... Step Badges)
    8. Colar Imagem Direto da Area de Transferencia (Ctrl+V / PrintScreen)
    9. Ajuste Rapido de Imagem Escura/Antiga (Brilho, Contraste, Nitidez, Rotacao 90)
   10. Bandeja de Favoritos / Fila do Culto (Pin Tray) + Agenda / Materias
   11. Slideshow Automatico com Transicao Suave (Carrossel de Avisos/Eventos)
   12. Salvar / Exportar Imagem Anotada (.BMP/.JPG) e Presets (.luimg)
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Math, Registry, ShlObj,
  IniFiles, uWebIcons;

const
  LETRAS_IPC_MAGIC_IMAGE = $4C55494D; // 'LUIM'
  PROG_ID_LETRAS_IMAGE   = 'LetrasUtility.Image';

type
  TTipoFerramentaProjecao = (
    tfPanZoom,
    tfCircular,
    tfRetangulo,
    tfSpotlight,
    tfSeta,
    tfMarcaTexto,
    tfPinoNumero,
    tfLaser,
    tfLupa
  );

  TAnoteItem = record
    Tipo: TTipoFerramentaProjecao;
    X1, Y1, X2, Y2: Integer; // Coordenadas normalizadas 0..10000 relativas ao quadro visivel
    Cor: TColor;
    Espessura: Integer;
    SpotlightAtivo: Boolean;
    NumeroPino: Integer;     // Usado quando Tipo = tfPinoNumero (1, 2, 3...)
  end;

  TRastroLaserPt = record
    NormX: Double;
    NormY: Double;
    Ativo: Boolean;
  end;

  TEstadoAjusteProjecao = record
    // Zoom & Pan (Atual renderizado + Alvo para interpolacao suave 60fps)
    ZoomFactor: Double;        // 1.0 a 8.0 (atual interpolado)
    PanCenterX: Double;        // 0.0 a 1.0 (atual interpolado)
    PanCenterY: Double;        // 0.0 a 1.0 (atual interpolado)
    AlvoZoomFactor: Double;    // Alvo da animacao cinematografica
    AlvoPanCenterX: Double;
    AlvoPanCenterY: Double;
    ZoomAnimadoSuave: Boolean; // Recurso 2: Smooth Pan & Zoom

    // Transformacoes e Melhoria de Imagem (Recurso 9)
    RotacaoGraus: Integer;     // 0, 90, 180, 270
    FlipH: Boolean;
    FlipV: Boolean;
    BrilhoDelta: Integer;      // -100 a +100
    ContrasteDelta: Integer;   // -100 a +100
    NitidezAtiva: Boolean;     // Sharpen 3x3

    // Fundo Inteligente e Legenda Lower-Third (Recursos 4 e 5)
    AmbientBlurFundo: Boolean; // Preenche barras pretas com fundo desfocado
    LegendaRodape: string;     // Tarja Lower-Third instantanea sobre a foto
    SublegendaRodape: string;

    // Modo Comparacao Lado a Lado (Recurso 6)
    ComparacaoSplitAtiva: Boolean;
    CaminhoSegundaImagem: string;

    // Ponteiro Laser Virtual (Recurso 1)
    LaserAtivo: Boolean;
    LaserNormX: Double;
    LaserNormY: Double;
    RastroLaser: array[0..5] of TRastroLaserPt;

    // Lupa Magnifier e Spotlight
    SpotlightGlobal: Boolean;
    LupaAtiva: Boolean;
    LupaNormX: Double;         // 0.0 a 1.0
    LupaNormY: Double;         // 0.0 a 1.0
    LupaZoom: Double;          // 2.0 a 4.0
    CongelarTelao: Boolean;

    // Anotacoes Vetoriais + Pinos Numerados (Recursos 3 e 7)
    ProximoNumeroPino: Integer;
    QtdAnotacoes: Integer;
    Anotacoes: array[0..47] of TAnoteItem;
    RascunhoAtivo: Boolean;
    Rascunho: TAnoteItem;
  end;

procedure InicializarEstadoAjuste(out AEstado: TEstadoAjusteProjecao);
function InterpolarPassoZoomSuave(var AEstado: TEstadoAjusteProjecao): Boolean;
function InterpolarPassoZoomSuaveDt(var AEstado: TEstadoAjusteProjecao; ADtSeg: Double): Boolean;
procedure AtualizarPosicaoLaser(var AEstado: TEstadoAjusteProjecao; ANormX, ANormY: Double);

function EhExtensaoImagemSuportada(const AArquivo: string): Boolean;
function RegistrarLetrasUtilityPadraoImagens(out AMsgDetalhe: string): Boolean;
function DesregistrarLetrasUtilityPadraoImagens: Boolean;
function LetrasUtilityEstaRegistradoPadrao: Boolean;
function CarregarImagemMultiFormato(const ACaminho: string; ADestBmp: TBitmap): Boolean;

procedure AplicarTransformacoesImagem(AOrigemRaw, ADestProcessada: TBitmap;
  ARotacaoGraus: Integer; ABrilho, AContraste: Integer; ANitidez: Boolean);

procedure GerarMipmapReduzido(AOrigemBmp, ADestMipBmp: TBitmap; AMaxLado: Integer);
procedure PreencherFundoAmbientBlurSuave(AOrigemBmp, ADestinoBmp: TBitmap; ALargura, AAltura: Integer);

type
  TRenderCacheVisualizador = class
  private
    FBlurBmp: TBitmap;
    FBaseBmp: TBitmap;
    FBlurImgVer: Integer;
    FBlurW: Integer;
    FBlurH: Integer;
    FBaseValid: Boolean;
    FBaseImgVer: Integer;
    FBaseSegVer: Integer;
    FBaseW: Integer;
    FBaseH: Integer;
    FBaseZoom: Double;
    FBasePanX: Double;
    FBasePanY: Double;
    FBaseFlipH: Boolean;
    FBaseFlipV: Boolean;
    FBaseBlur: Boolean;
    FBaseSplit: Boolean;
    FBaseSpotlight: Boolean;
    FBaseFastMode: Boolean;
    FBaseQtdAnot: Integer;
    FBaseAnotHash: Cardinal;
    FBaseLegenda: string;
    FBaseSublegenda: string;
    FBaseFitRect: TRect;
    FBaseCropRect: TRect;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Invalidar;
    procedure InvalidarBase;
    property BlurBmp: TBitmap read FBlurBmp;
    property BaseBmp: TBitmap read FBaseBmp;
  end;

procedure RenderizarQuadroComCache(
  AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
  ASegundaFullBmp, ASegundaMip, ADestinoBmp: TBitmap;
  AImgVersion, ASegVersion: Integer;
  const AEstado: TEstadoAjusteProjecao;
  ALarguraAlvo, AAlturaAlvo: Integer;
  AModoRapido: Boolean;
  ACache: TRenderCacheVisualizador;
  out AImageFitRect: TRect);

procedure RenderizarQuadroAjusteInteligente(
  AOrigemBmp, ASegundaImagemBmp, ADestinoBmp: TBitmap;
  const AEstado: TEstadoAjusteProjecao;
  ALarguraAlvo, AAlturaAlvo: Integer;
  out AImageFitRect: TRect);

// Recurso 12: Persistencia de Presets de Marcacao (.luimg)
function CaminhoPresetParaImagem(const ACaminhoImagem: string): string;
function SalvarPresetMarcacoesImagem(const ACaminhoImagem: string; const AEstado: TEstadoAjusteProjecao): Boolean;
function CarregarPresetMarcacoesImagem(const ACaminhoImagem: string; var AEstado: TEstadoAjusteProjecao): Boolean;

implementation

const
  EXTENSOES_SUPORTADAS: array[0..9] of string = (
    '.jpg', '.jpeg', '.jpe', '.png', '.bmp', '.gif', '.webp', '.tif', '.tiff', '.ico'
  );

type
  PRGBTripleArray = ^TRGBTripleArray;
  TRGBTripleArray = array[0..32767] of TRGBTriple;
  PRGBQuadArray = ^TRGBQuadArray;
  TRGBQuadArray = array[0..32767] of TRGBQuad;

procedure InicializarEstadoAjuste(out AEstado: TEstadoAjusteProjecao);
begin
  Finalize(AEstado);
  FillChar(AEstado, SizeOf(AEstado), 0);
  AEstado.ZoomFactor := 1.0;
  AEstado.PanCenterX := 0.5;
  AEstado.PanCenterY := 0.5;
  AEstado.AlvoZoomFactor := 1.0;
  AEstado.AlvoPanCenterX := 0.5;
  AEstado.AlvoPanCenterY := 0.5;
  AEstado.ZoomAnimadoSuave := True;
  AEstado.RotacaoGraus := 0;
  AEstado.FlipH := False;
  AEstado.FlipV := False;
  AEstado.BrilhoDelta := 0;
  AEstado.ContrasteDelta := 0;
  AEstado.NitidezAtiva := False;
  AEstado.AmbientBlurFundo := True;
  AEstado.LegendaRodape := '';
  AEstado.SublegendaRodape := '';
  AEstado.ComparacaoSplitAtiva := False;
  AEstado.CaminhoSegundaImagem := '';
  AEstado.LaserAtivo := False;
  AEstado.LaserNormX := 0.5;
  AEstado.LaserNormY := 0.5;
  AEstado.SpotlightGlobal := False;
  AEstado.LupaAtiva := False;
  AEstado.LupaNormX := 0.5;
  AEstado.LupaNormY := 0.5;
  AEstado.LupaZoom := 2.8;
  AEstado.CongelarTelao := False;
  AEstado.ProximoNumeroPino := 1;
  AEstado.QtdAnotacoes := 0;
  AEstado.RascunhoAtivo := False;
end;

function InterpolarPassoZoomSuaveDt(var AEstado: TEstadoAjusteProjecao; ADtSeg: Double): Boolean;
const
  FATOR_BASE_60 = 0.28;
var
  DZ, DX, DY, Fator, Passos: Double;
begin
  if not AEstado.ZoomAnimadoSuave then
  begin
    Result := (Abs(AEstado.ZoomFactor - AEstado.AlvoZoomFactor) > 0.001) or
              (Abs(AEstado.PanCenterX - AEstado.AlvoPanCenterX) > 0.001) or
              (Abs(AEstado.PanCenterY - AEstado.AlvoPanCenterY) > 0.001);
    AEstado.ZoomFactor := AEstado.AlvoZoomFactor;
    AEstado.PanCenterX := AEstado.AlvoPanCenterX;
    AEstado.PanCenterY := AEstado.AlvoPanCenterY;
    Exit;
  end;

  DZ := AEstado.AlvoZoomFactor - AEstado.ZoomFactor;
  DX := AEstado.AlvoPanCenterX - AEstado.PanCenterX;
  DY := AEstado.AlvoPanCenterY - AEstado.PanCenterY;

  if (Abs(DZ) < 0.003) and (Abs(DX) < 0.0015) and (Abs(DY) < 0.0015) then
  begin
    Result := (Abs(DZ) > 0.0001) or (Abs(DX) > 0.0001) or (Abs(DY) > 0.0001);
    AEstado.ZoomFactor := AEstado.AlvoZoomFactor;
    AEstado.PanCenterX := AEstado.AlvoPanCenterX;
    AEstado.PanCenterY := AEstado.AlvoPanCenterY;
  end
  else
  begin
    Passos := EnsureRange(ADtSeg * 60.0, 0.15, 4.0);
    Fator := 1.0 - Power(1.0 - FATOR_BASE_60, Passos);
    AEstado.ZoomFactor := AEstado.ZoomFactor + DZ * Fator;
    AEstado.PanCenterX := AEstado.PanCenterX + DX * Fator;
    AEstado.PanCenterY := AEstado.PanCenterY + DY * Fator;
    Result := True;
  end;
end;

function InterpolarPassoZoomSuave(var AEstado: TEstadoAjusteProjecao): Boolean;
begin
  Result := InterpolarPassoZoomSuaveDt(AEstado, 1.0 / 60.0);
end;

procedure AtualizarPosicaoLaser(var AEstado: TEstadoAjusteProjecao; ANormX, ANormY: Double);
var
  I: Integer;
  NX, NY, DX, DY: Double;
begin
  NX := EnsureRange(ANormX, 0.0, 1.0);
  NY := EnsureRange(ANormY, 0.0, 1.0);
  DX := NX - AEstado.RastroLaser[0].NormX;
  DY := NY - AEstado.RastroLaser[0].NormY;
  if (not AEstado.RastroLaser[0].Ativo) or ((DX * DX + DY * DY) >= 0.00002) then
  begin
    for I := High(AEstado.RastroLaser) downto 1 do
      AEstado.RastroLaser[I] := AEstado.RastroLaser[I - 1];
    AEstado.RastroLaser[0].NormX := NX;
    AEstado.RastroLaser[0].NormY := NY;
    AEstado.RastroLaser[0].Ativo := True;
  end;
  AEstado.LaserNormX := NX;
  AEstado.LaserNormY := NY;
end;

function EhExtensaoImagemSuportada(const AArquivo: string): Boolean;
var
  Ext: string;
  I: Integer;
begin
  Result := False;
  Ext := LowerCase(ExtractFileExt(AArquivo));
  if Ext = '' then Exit;
  for I := Low(EXTENSOES_SUPORTADAS) to High(EXTENSOES_SUPORTADAS) do
    if Ext = EXTENSOES_SUPORTADAS[I] then
    begin
      Result := True;
      Exit;
    end;
end;

function ObterCaminhoExecutavelAssociacao: string;
var
  Dir, LoaderPath: string;
begin
  Dir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  LoaderPath := Dir + 'LetrasImgLoader.exe';
  if FileExists(LoaderPath) then
    Result := LoaderPath
  else
    Result := ParamStr(0);
end;

function LetrasUtilityEstaRegistradoPadrao: Boolean;
var
  Reg: TRegistry;
begin
  Result := False;
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('\Software\Classes\' + PROG_ID_LETRAS_IMAGE + '\shell\open\command') then
    begin
      Result := Trim(Reg.ReadString('')) <> '';
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

function RegistrarLetrasUtilityPadraoImagens(out AMsgDetalhe: string): Boolean;
var
  Reg: TRegistry;
  I: Integer;
  ExeAlvo, CmdOpen, IconSpec: string;
begin
  Result := False;
  AMsgDetalhe := '';
  ExeAlvo := ObterCaminhoExecutavelAssociacao;
  if SameText(ExtractFileName(ExeAlvo), 'LetrasImgLoader.exe') then
    CmdOpen := '"' + ExeAlvo + '" "%1"'
  else
    CmdOpen := '"' + ExeAlvo + '" --open-image "%1"';

  IconSpec := '"' + ParamStr(0) + '",0';

  Reg := TRegistry.Create;
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;

      if Reg.OpenKey('\Software\Classes\' + PROG_ID_LETRAS_IMAGE, True) then
      begin
        Reg.WriteString('', 'Imagem do Letras Utility');
        Reg.WriteString('FriendlyTypeName', 'Imagem do Letras Utility');
        Reg.CloseKey;
      end;

      if Reg.OpenKey('\Software\Classes\' + PROG_ID_LETRAS_IMAGE + '\DefaultIcon', True) then
      begin
        Reg.WriteString('', IconSpec);
        Reg.CloseKey;
      end;

      if Reg.OpenKey('\Software\Classes\' + PROG_ID_LETRAS_IMAGE + '\shell\open', True) then
      begin
        Reg.WriteString('', 'Abrir no Letras Utility (Visualizador de Imagens)');
        Reg.WriteString('Icon', IconSpec);
        Reg.CloseKey;
      end;

      if Reg.OpenKey('\Software\Classes\' + PROG_ID_LETRAS_IMAGE + '\shell\open\command', True) then
      begin
        Reg.WriteString('', CmdOpen);
        Reg.CloseKey;
      end;

      if Reg.OpenKey('\Software\LetrasUtility\Capabilities', True) then
      begin
        Reg.WriteString('ApplicationName', 'Letras Utility - Visualizador de Imagens');
        Reg.WriteString('ApplicationDescription',
          'Visualizador de Imagens e Projecao Inteligente com Zoom, Destaque Circular e Spotlight');
        Reg.CloseKey;
      end;

      for I := Low(EXTENSOES_SUPORTADAS) to High(EXTENSOES_SUPORTADAS) do
      begin
        if Reg.OpenKey('\Software\LetrasUtility\Capabilities\FileAssociations', True) then
        begin
          Reg.WriteString(EXTENSOES_SUPORTADAS[I], PROG_ID_LETRAS_IMAGE);
          Reg.CloseKey;
        end;

        if Reg.OpenKey('\Software\Classes\' + EXTENSOES_SUPORTADAS[I] + '\OpenWithProgids', True) then
        begin
          Reg.WriteString(PROG_ID_LETRAS_IMAGE, '');
          Reg.CloseKey;
        end;

        if Reg.OpenKey('\Software\Classes\' + EXTENSOES_SUPORTADAS[I], True) then
        begin
          Reg.WriteString('', PROG_ID_LETRAS_IMAGE);
          Reg.CloseKey;
        end;

        if Reg.OpenKey('\Software\Classes\SystemFileAssociations\' + EXTENSOES_SUPORTADAS[I] +
          '\shell\LetrasUtility', True) then
        begin
          Reg.WriteString('', 'Abrir no Letras Utility');
          Reg.WriteString('Icon', IconSpec);
          Reg.CloseKey;
        end;

        if Reg.OpenKey('\Software\Classes\SystemFileAssociations\' + EXTENSOES_SUPORTADAS[I] +
          '\shell\LetrasUtility\command', True) then
        begin
          Reg.WriteString('', CmdOpen);
          Reg.CloseKey;
        end;
      end;

      if Reg.OpenKey('\Software\RegisteredApplications', True) then
      begin
        Reg.WriteString('LetrasUtility.ImageViewer', 'Software\LetrasUtility\Capabilities');
        Reg.CloseKey;
      end;

      SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
      Result := True;
      AMsgDetalhe :=
        'Associa'#231#227'o registrada com sucesso via ' + ExtractFileName(ExeAlvo) + '!' + #13#10 +
        'Extens'#245'es vinculadas: JPG, JPEG, PNG, WEBP, BMP, GIF, TIF, ICO.' + #13#10 +
        'Ao abrir qualquer imagem no Windows, ela ser'#225' aberta direto nesta aba do Letras Utility.';
    except
      on E: Exception do
        AMsgDetalhe := 'Falha ao registrar associa'#231#227'o: ' + E.Message;
    end;
  finally
    Reg.Free;
  end;
end;

function DesregistrarLetrasUtilityPadraoImagens: Boolean;
var
  Reg: TRegistry;
  I: Integer;
begin
  Result := False;
  Reg := TRegistry.Create;
  try
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      Reg.DeleteKey('\Software\Classes\' + PROG_ID_LETRAS_IMAGE);
      Reg.DeleteKey('\Software\LetrasUtility\Capabilities');
      for I := Low(EXTENSOES_SUPORTADAS) to High(EXTENSOES_SUPORTADAS) do
        Reg.DeleteKey('\Software\Classes\SystemFileAssociations\' + EXTENSOES_SUPORTADAS[I] + '\shell\LetrasUtility');
      if Reg.OpenKey('\Software\RegisteredApplications', False) then
      begin
        Reg.DeleteValue('LetrasUtility.ImageViewer');
        Reg.CloseKey;
      end;
      SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
      Result := True;
    except
    end;
  finally
    Reg.Free;
  end;
end;

function CarregarImagemMultiFormato(const ACaminho: string; ADestBmp: TBitmap): Boolean;
var
  Pic: TPicture;
begin
  Result := False;
  if (ADestBmp = nil) or (not FileExists(ACaminho)) then Exit;

  Pic := TPicture.Create;
  try
    if LoadImageGdip(ACaminho, Pic, clBlack) and (Pic.Graphic <> nil) and
       (Pic.Width > 0) and (Pic.Height > 0) then
    begin
      ADestBmp.PixelFormat := pf24bit;
      ADestBmp.Width := Pic.Width;
      ADestBmp.Height := Pic.Height;
      ADestBmp.Canvas.Draw(0, 0, Pic.Graphic);
      Result := True;
      Exit;
    end;

    try
      Pic.LoadFromFile(ACaminho);
      if (Pic.Graphic <> nil) and (Pic.Width > 0) and (Pic.Height > 0) then
      begin
        ADestBmp.PixelFormat := pf24bit;
        ADestBmp.Width := Pic.Width;
        ADestBmp.Height := Pic.Height;
        ADestBmp.Canvas.Draw(0, 0, Pic.Graphic);
        Result := True;
      end;
    except
      Result := False;
    end;
  finally
    Pic.Free;
  end;
end;

{==============================================================================
  Recurso 9: Rotacao 90/180/270 + Brilho, Contraste e Nitidez (Sharpen 3x3)
 ==============================================================================}

procedure AplicarTransformacoesImagem(AOrigemRaw, ADestProcessada: TBitmap;
  ARotacaoGraus: Integer; ABrilho, AContraste: Integer; ANitidez: Boolean);
var
  RotMod, W, H, X, Y, Val: Integer;
  RotBmp, SharpSrc: TBitmap;
  SrcRow, DstRow, RowUp, RowMid, RowDn: PRGBTripleArray;
  LUT: array[0..255] of Byte;
  Factor, CVal: Double;
begin
  if (AOrigemRaw = nil) or (ADestProcessada = nil) or
     (AOrigemRaw.Width <= 0) or (AOrigemRaw.Height <= 0) then
    Exit;

  AOrigemRaw.PixelFormat := pf24bit;
  RotMod := ((ARotacaoGraus mod 360) + 360) mod 360;

  RotBmp := TBitmap.Create;
  try
    RotBmp.PixelFormat := pf24bit;
    if RotMod = 90 then
    begin
      RotBmp.Width := AOrigemRaw.Height;
      RotBmp.Height := AOrigemRaw.Width;
      for Y := 0 to AOrigemRaw.Height - 1 do
      begin
        SrcRow := AOrigemRaw.ScanLine[Y];
        for X := 0 to AOrigemRaw.Width - 1 do
        begin
          DstRow := RotBmp.ScanLine[X];
          DstRow[AOrigemRaw.Height - 1 - Y] := SrcRow[X];
        end;
      end;
    end
    else if RotMod = 180 then
    begin
      RotBmp.Width := AOrigemRaw.Width;
      RotBmp.Height := AOrigemRaw.Height;
      for Y := 0 to AOrigemRaw.Height - 1 do
      begin
        SrcRow := AOrigemRaw.ScanLine[Y];
        DstRow := RotBmp.ScanLine[AOrigemRaw.Height - 1 - Y];
        for X := 0 to AOrigemRaw.Width - 1 do
          DstRow[AOrigemRaw.Width - 1 - X] := SrcRow[X];
      end;
    end
    else if RotMod = 270 then
    begin
      RotBmp.Width := AOrigemRaw.Height;
      RotBmp.Height := AOrigemRaw.Width;
      for Y := 0 to AOrigemRaw.Height - 1 do
      begin
        SrcRow := AOrigemRaw.ScanLine[Y];
        for X := 0 to AOrigemRaw.Width - 1 do
        begin
          DstRow := RotBmp.ScanLine[AOrigemRaw.Width - 1 - X];
          DstRow[Y] := SrcRow[X];
        end;
      end;
    end
    else
      RotBmp.Assign(AOrigemRaw);

    W := RotBmp.Width;
    H := RotBmp.Height;

    // Aplica Brilho e Contraste via LUT 256 ultra-rapida
    if (ABrilho <> 0) or (AContraste <> 0) then
    begin
      CVal := EnsureRange(AContraste * 2.55, -240, 240);
      Factor := (259.0 * (CVal + 255.0)) / (255.0 * (259.0 - CVal));
      for X := 0 to 255 do
      begin
        Val := Round(Factor * (X - 128) + 128 + (ABrilho * 1.8));
        LUT[X] := EnsureRange(Val, 0, 255);
      end;

      for Y := 0 to H - 1 do
      begin
        DstRow := RotBmp.ScanLine[Y];
        for X := 0 to W - 1 do
        begin
          DstRow[X].rgbtRed   := LUT[DstRow[X].rgbtRed];
          DstRow[X].rgbtGreen := LUT[DstRow[X].rgbtGreen];
          DstRow[X].rgbtBlue  := LUT[DstRow[X].rgbtBlue];
        end;
      end;
    end;

    // Aplica filtro de Nitidez (Sharpen 3x3 suave) para realcar textos em documentos/mapas
    if ANitidez and (W > 4) and (H > 4) then
    begin
      SharpSrc := TBitmap.Create;
      try
        SharpSrc.Assign(RotBmp);
        for Y := 1 to H - 2 do
        begin
          RowUp  := SharpSrc.ScanLine[Y - 1];
          RowMid := SharpSrc.ScanLine[Y];
          RowDn  := SharpSrc.ScanLine[Y + 1];
          DstRow := RotBmp.ScanLine[Y];
          for X := 1 to W - 2 do
          begin
            Val := (RowMid[X].rgbtRed * 5) - RowMid[X - 1].rgbtRed - RowMid[X + 1].rgbtRed -
                   RowUp[X].rgbtRed - RowDn[X].rgbtRed;
            DstRow[X].rgbtRed := EnsureRange(Val, 0, 255);

            Val := (RowMid[X].rgbtGreen * 5) - RowMid[X - 1].rgbtGreen - RowMid[X + 1].rgbtGreen -
                   RowUp[X].rgbtGreen - RowDn[X].rgbtGreen;
            DstRow[X].rgbtGreen := EnsureRange(Val, 0, 255);

            Val := (RowMid[X].rgbtBlue * 5) - RowMid[X - 1].rgbtBlue - RowMid[X + 1].rgbtBlue -
                   RowUp[X].rgbtBlue - RowDn[X].rgbtBlue;
            DstRow[X].rgbtBlue := EnsureRange(Val, 0, 255);
          end;
        end;
      finally
        SharpSrc.Free;
      end;
    end;

    ADestProcessada.Assign(RotBmp);
    ADestProcessada.PixelFormat := pf32bit;
  finally
    RotBmp.Free;
  end;
end;

procedure GerarMipmapReduzido(AOrigemBmp, ADestMipBmp: TBitmap; AMaxLado: Integer);
var
  SrcW, SrcH, MaxDim, DstW, DstH: Integer;
  Scale: Double;
begin
  if ADestMipBmp = nil then Exit;
  if (AOrigemBmp = nil) or (AOrigemBmp.Width <= 0) or (AOrigemBmp.Height <= 0) or (AMaxLado <= 0) then
  begin
    ADestMipBmp.Width := 0;
    ADestMipBmp.Height := 0;
    Exit;
  end;

  SrcW := AOrigemBmp.Width;
  SrcH := AOrigemBmp.Height;
  MaxDim := Max(SrcW, SrcH);
  if MaxDim <= AMaxLado then
  begin
    ADestMipBmp.Width := 0;
    ADestMipBmp.Height := 0;
    Exit;
  end;

  Scale := AMaxLado / MaxDim;
  DstW := Max(2, Round(SrcW * Scale));
  DstH := Max(2, Round(SrcH * Scale));

  ADestMipBmp.PixelFormat := pf32bit;
  if (ADestMipBmp.Width <> DstW) or (ADestMipBmp.Height <> DstH) then
  begin
    ADestMipBmp.Width := DstW;
    ADestMipBmp.Height := DstH;
  end;
  SetStretchBltMode(ADestMipBmp.Canvas.Handle, HALFTONE);
  SetBrushOrgEx(ADestMipBmp.Canvas.Handle, 0, 0, nil);
  StretchBlt(
    ADestMipBmp.Canvas.Handle, 0, 0, DstW, DstH,
    AOrigemBmp.Canvas.Handle, 0, 0, SrcW, SrcH, SRCCOPY
  );
end;

{==============================================================================
  Desenho das Ferramentas Vetoriais, Marca-Texto, Pinos, Laser e Ambient Blur
 ==============================================================================}

procedure DesenharSetaDirecional(ACanvas: TCanvas; X1, Y1, X2, Y2: Integer;
  ACor: TColor; AEspessura: Integer);
var
  DX, DY, Len, UX, UY, PX, PY, HeadLen, HeadW: Double;
  Pts: array[0..2] of TPoint;
begin
  DX := X2 - X1;
  DY := Y2 - Y1;
  Len := Sqrt(DX * DX + DY * DY);
  if Len < 4 then Exit;

  UX := DX / Len;
  UY := DY / Len;
  PX := -UY;
  PY := UX;

  HeadLen := Max(14, AEspessura * 4.5);
  if HeadLen > Len * 0.65 then
    HeadLen := Len * 0.65;
  HeadW := HeadLen * 0.55;

  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := AEspessura + 2;
  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(X1 + 1, Y1 + 1);
  ACanvas.LineTo(Round(X2 - UX * (HeadLen * 0.65)) + 1, Round(Y2 - UY * (HeadLen * 0.65)) + 1);

  ACanvas.Pen.Width := AEspessura;
  ACanvas.Pen.Color := ACor;
  ACanvas.MoveTo(X1, Y1);
  ACanvas.LineTo(Round(X2 - UX * (HeadLen * 0.65)), Round(Y2 - UY * (HeadLen * 0.65)));

  Pts[0] := Point(X2, Y2);
  Pts[1] := Point(Round(X2 - UX * HeadLen + PX * HeadW), Round(Y2 - UY * HeadLen + PY * HeadW));
  Pts[2] := Point(Round(X2 - UX * HeadLen - PX * HeadW), Round(Y2 - UY * HeadLen - PY * HeadW));

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := ACor;
  ACanvas.Pen.Width := 2;
  ACanvas.Pen.Color := clBlack;
  ACanvas.Polygon(Pts);
end;

procedure DesenharMarcaTextoTransl(ADestBmp: TBitmap; const ARect: TRect; ACor: TColor);
var
  HiBmp: TBitmap;
  BF: TBlendFunction;
  W, H: Integer;
begin
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W < 4) or (H < 4) then Exit;

  HiBmp := TBitmap.Create;
  try
    HiBmp.PixelFormat := pf24bit;
    HiBmp.Width := 8;
    HiBmp.Height := 8;
    HiBmp.Canvas.Brush.Color := ACor;
    HiBmp.Canvas.FillRect(Rect(0, 0, 8, 8));

    BF.BlendOp := AC_SRC_OVER;
    BF.BlendFlags := 0;
    BF.SourceConstantAlpha := 105; // ~41% de opacidade fluorescente (texto legivel por baixo)
    BF.AlphaFormat := 0;
    Windows.AlphaBlend(
      ADestBmp.Canvas.Handle, ARect.Left, ARect.Top, W, H,
      HiBmp.Canvas.Handle, 0, 0, 8, 8, BF
    );

    ADestBmp.Canvas.Brush.Style := bsClear;
    ADestBmp.Canvas.Pen.Style := psSolid;
    ADestBmp.Canvas.Pen.Width := 1;
    ADestBmp.Canvas.Pen.Color := ACor;
    ADestBmp.Canvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom, 6, 6);
  finally
    HiBmp.Free;
  end;
end;

procedure DesenharPinoNumerado(ACanvas: TCanvas; CX, CY, ANumero: Integer;
  ACor: TColor; AEscalaRef: Integer);
var
  Raio: Integer;
  R: TRect;
  NumStr: string;
begin
  Raio := Max(13, MulDiv(16, AEscalaRef, 800));
  R := Rect(CX - Raio, CY - Raio, CX + Raio, CY + Raio);

  // Halo escuro para leitura perfeita sobre qualquer imagem
  DrawCircleGdip(ACanvas, CX + 1, CY + 2, Raio + 2, clBlack, clBlack, 1, 180);
  DrawCircleGdip(ACanvas, CX, CY, Raio, ACor, clWhite, 2.2, 255);

  NumStr := IntToStr(Max(1, ANumero));
  ACanvas.Font.Name := 'Segoe UI';
  ACanvas.Font.Size := Max(9, Raio - 4);
  ACanvas.Font.Style := [fsBold];
  if ACor = clWhite then
    ACanvas.Font.Color := clBlack
  else
    ACanvas.Font.Color := clWhite;
  ACanvas.Brush.Style := bsClear;
  DrawText(ACanvas.Handle, PChar(NumStr), Length(NumStr), R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure AplicarEscurecimentoSpotlight(ADestBmp: TBitmap; const AFocoRect: TRect; AElipse: Boolean);
var
  DarkBmp: TBitmap;
  ClipRgn: HRGN;
  BF: TBlendFunction;
  W, H: Integer;
begin
  W := ADestBmp.Width;
  H := ADestBmp.Height;
  if (W <= 0) or (H <= 0) then Exit;

  DarkBmp := TBitmap.Create;
  try
    DarkBmp.PixelFormat := pf24bit;
    DarkBmp.Width := 8;
    DarkBmp.Height := 8;
    DarkBmp.Canvas.Brush.Color := clBlack;
    DarkBmp.Canvas.FillRect(Rect(0, 0, 8, 8));

    if AElipse then
      ClipRgn := CreateEllipticRgn(AFocoRect.Left, AFocoRect.Top, AFocoRect.Right, AFocoRect.Bottom)
    else
      ClipRgn := CreateRoundRectRgn(AFocoRect.Left, AFocoRect.Top, AFocoRect.Right, AFocoRect.Bottom, 16, 16);
    try
      ExtSelectClipRgn(ADestBmp.Canvas.Handle, ClipRgn, RGN_DIFF);
      BF.BlendOp := AC_SRC_OVER;
      BF.BlendFlags := 0;
      BF.SourceConstantAlpha := 185; // Escurece 72% ao redor
      BF.AlphaFormat := 0;
      Windows.AlphaBlend(
        ADestBmp.Canvas.Handle, 0, 0, W, H,
        DarkBmp.Canvas.Handle, 0, 0, 8, 8, BF
      );
      SelectClipRgn(ADestBmp.Canvas.Handle, 0);
    finally
      DeleteObject(ClipRgn);
    end;
  finally
    DarkBmp.Free;
  end;
end;

procedure RenderizarItemAnotacao(ADestBmp: TBitmap; const ATargetRect: TRect;
  const AItem: TAnoteItem; ASpotlightForcado: Boolean);
var
  R: TRect;
  X1, Y1, X2, Y2, TW, TH, Esp: Integer;
begin
  TW := ATargetRect.Right - ATargetRect.Left;
  TH := ATargetRect.Bottom - ATargetRect.Top;
  if (TW <= 4) or (TH <= 4) then Exit;

  X1 := ATargetRect.Left + MulDiv(AItem.X1, TW, 10000);
  Y1 := ATargetRect.Top  + MulDiv(AItem.Y1, TH, 10000);
  X2 := ATargetRect.Left + MulDiv(AItem.X2, TW, 10000);
  Y2 := ATargetRect.Top  + MulDiv(AItem.Y2, TH, 10000);

  R.Left   := Min(X1, X2);
  R.Top    := Min(Y1, Y2);
  R.Right  := Max(X1, X2);
  R.Bottom := Max(Y1, Y2);

  Esp := Max(2, MulDiv(AItem.Espessura, Max(TW, TH), 900));

  if (AItem.Tipo in [tfCircular, tfRetangulo, tfSpotlight]) and
     (AItem.SpotlightAtivo or ASpotlightForcado or (AItem.Tipo = tfSpotlight)) then
  begin
    if (R.Right - R.Left > 8) and (R.Bottom - R.Top > 8) then
      AplicarEscurecimentoSpotlight(ADestBmp, R, AItem.Tipo <> tfRetangulo);
  end;

  case AItem.Tipo of
    tfCircular, tfSpotlight:
      begin
        if (R.Right - R.Left < 4) or (R.Bottom - R.Top < 4) then Exit;
        ADestBmp.Canvas.Brush.Style := bsClear;
        ADestBmp.Canvas.Pen.Style := psSolid;
        ADestBmp.Canvas.Pen.Width := Esp + 3;
        ADestBmp.Canvas.Pen.Color := clBlack;
        ADestBmp.Canvas.Ellipse(R.Left + 1, R.Top + 1, R.Right + 1, R.Bottom + 1);

        ADestBmp.Canvas.Pen.Width := Esp;
        ADestBmp.Canvas.Pen.Color := AItem.Cor;
        ADestBmp.Canvas.Ellipse(R);
      end;

    tfRetangulo:
      begin
        if (R.Right - R.Left < 4) or (R.Bottom - R.Top < 4) then Exit;
        ADestBmp.Canvas.Brush.Style := bsClear;
        ADestBmp.Canvas.Pen.Style := psSolid;
        ADestBmp.Canvas.Pen.Width := Esp + 3;
        ADestBmp.Canvas.Pen.Color := clBlack;
        ADestBmp.Canvas.RoundRect(R.Left + 1, R.Top + 1, R.Right + 1, R.Bottom + 1, 14, 14);

        ADestBmp.Canvas.Pen.Width := Esp;
        ADestBmp.Canvas.Pen.Color := AItem.Cor;
        ADestBmp.Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 14, 14);
      end;

    tfSeta:
      DesenharSetaDirecional(ADestBmp.Canvas, X1, Y1, X2, Y2, AItem.Cor, Esp);

    tfMarcaTexto:
      DesenharMarcaTextoTransl(ADestBmp, R, AItem.Cor);

    tfPinoNumero:
      DesenharPinoNumerado(ADestBmp.Canvas, X1, Y1, AItem.NumeroPino, AItem.Cor, Max(TW, TH));
  end;
end;

procedure RenderizarLupaCircularDireta(AOrigemFullBmp, ADestBmp: TBitmap;
  const ATargetRect, ACropRectFull: TRect; const AEstado: TEstadoAjusteProjecao);
var
  CX, CY, Raio, TW, TH, CropW, CropH: Integer;
  SrcCX, SrcCY, SrcHalfW, SrcHalfH: Integer;
  SrcR, DstR: TRect;
  NormX, NormY, SrcNormX, SrcNormY: Double;
  SrcFlipX, SrcFlipY, SrcFlipW, SrcFlipH: Integer;
  ClipRgn: HRGN;
begin
  if not AEstado.LupaAtiva then Exit;
  if (AOrigemFullBmp = nil) or (AOrigemFullBmp.Width <= 1) or (AOrigemFullBmp.Height <= 1) then Exit;

  TW := ATargetRect.Right - ATargetRect.Left;
  TH := ATargetRect.Bottom - ATargetRect.Top;
  if (TW <= 20) or (TH <= 20) then Exit;

  CropW := Max(1, ACropRectFull.Right - ACropRectFull.Left);
  CropH := Max(1, ACropRectFull.Bottom - ACropRectFull.Top);

  NormX := EnsureRange(AEstado.LupaNormX, 0.0, 1.0);
  NormY := EnsureRange(AEstado.LupaNormY, 0.0, 1.0);
  if AEstado.FlipH then SrcNormX := 1.0 - NormX else SrcNormX := NormX;
  if AEstado.FlipV then SrcNormY := 1.0 - NormY else SrcNormY := NormY;

  Raio := Max(48, Min(TW, TH) div 5);
  CX := ATargetRect.Left + Round(NormX * TW);
  CY := ATargetRect.Top  + Round(NormY * TH);

  SrcCX := ACropRectFull.Left + Round(SrcNormX * CropW);
  SrcCY := ACropRectFull.Top  + Round(SrcNormY * CropH);
  SrcHalfW := Max(8, Round((Raio / Max(1.5, AEstado.LupaZoom)) * (CropW / TW)));
  SrcHalfH := Max(8, Round((Raio / Max(1.5, AEstado.LupaZoom)) * (CropH / TH)));

  SrcR := Rect(
    EnsureRange(SrcCX - SrcHalfW, 0, AOrigemFullBmp.Width - 2),
    EnsureRange(SrcCY - SrcHalfH, 0, AOrigemFullBmp.Height - 2),
    EnsureRange(SrcCX + SrcHalfW, 2, AOrigemFullBmp.Width),
    EnsureRange(SrcCY + SrcHalfH, 2, AOrigemFullBmp.Height)
  );
  DstR := Rect(CX - Raio, CY - Raio, CX + Raio, CY + Raio);

  if AEstado.FlipH then
  begin
    SrcFlipX := SrcR.Right - 1;
    SrcFlipW := -Max(1, SrcR.Right - SrcR.Left);
  end
  else
  begin
    SrcFlipX := SrcR.Left;
    SrcFlipW := Max(1, SrcR.Right - SrcR.Left);
  end;

  if AEstado.FlipV then
  begin
    SrcFlipY := SrcR.Bottom - 1;
    SrcFlipH := -Max(1, SrcR.Bottom - SrcR.Top);
  end
  else
  begin
    SrcFlipY := SrcR.Top;
    SrcFlipH := Max(1, SrcR.Bottom - SrcR.Top);
  end;

  ClipRgn := CreateEllipticRgn(DstR.Left, DstR.Top, DstR.Right, DstR.Bottom);
  try
    SelectClipRgn(ADestBmp.Canvas.Handle, ClipRgn);
    SetStretchBltMode(ADestBmp.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(ADestBmp.Canvas.Handle, 0, 0, nil);
    StretchBlt(
      ADestBmp.Canvas.Handle, DstR.Left, DstR.Top, Raio * 2, Raio * 2,
      AOrigemFullBmp.Canvas.Handle,
      SrcFlipX, SrcFlipY, SrcFlipW, SrcFlipH,
      SRCCOPY
    );
    SelectClipRgn(ADestBmp.Canvas.Handle, 0);
  finally
    DeleteObject(ClipRgn);
  end;

  ADestBmp.Canvas.Brush.Style := bsClear;
  ADestBmp.Canvas.Pen.Style := psSolid;
  ADestBmp.Canvas.Pen.Width := 5;
  ADestBmp.Canvas.Pen.Color := clBlack;
  ADestBmp.Canvas.Ellipse(DstR.Left - 1, DstR.Top - 1, DstR.Right + 1, DstR.Bottom + 1);

  ADestBmp.Canvas.Pen.Width := 3;
  ADestBmp.Canvas.Pen.Color := RGB(56, 189, 248);
  ADestBmp.Canvas.Ellipse(DstR);
end;

procedure RenderizarPonteiroLaserVirtual(ADestBmp: TBitmap; const ATargetRect: TRect;
  const AEstado: TEstadoAjusteProjecao);
var
  TW, TH, CX, CY, RX, RY, I, BaseR: Integer;
begin
  if not AEstado.LaserAtivo then Exit;
  TW := ATargetRect.Right - ATargetRect.Left;
  TH := ATargetRect.Bottom - ATargetRect.Top;
  if (TW <= 10) or (TH <= 10) then Exit;

  BaseR := Max(8, MulDiv(12, Max(TW, TH), 900));

  // Desenha rastro luminoso decrescente
  for I := High(AEstado.RastroLaser) downto 1 do
    if AEstado.RastroLaser[I].Ativo then
    begin
      RX := ATargetRect.Left + Round(AEstado.RastroLaser[I].NormX * TW);
      RY := ATargetRect.Top  + Round(AEstado.RastroLaser[I].NormY * TH);
      DrawCircleGdip(ADestBmp.Canvas, RX, RY, Max(3, BaseR - I * 2),
        RGB(244, 63, 94), RGB(251, 113, 133), 0.5, Byte(Max(25, 130 - I * 20)));
    end;

  CX := ATargetRect.Left + Round(EnsureRange(AEstado.LaserNormX, 0.0, 1.0) * TW);
  CY := ATargetRect.Top  + Round(EnsureRange(AEstado.LaserNormY, 0.0, 1.0) * TH);

  // Halo externo vermelho + nucleo branco incandescente
  DrawCircleGdip(ADestBmp.Canvas, CX, CY, BaseR * 2.1, RGB(244, 63, 94), RGB(244, 63, 94), 1.0, 75);
  DrawCircleGdip(ADestBmp.Canvas, CX, CY, BaseR * 1.2, RGB(225, 29, 72), RGB(251, 191, 36), 1.8, 210);
  DrawCircleGdip(ADestBmp.Canvas, CX, CY, Max(3, BaseR div 2), clWhite, clWhite, 1.0, 255);
end;

procedure RenderizarLegendaLowerThird(ADestBmp: TBitmap; ALargura, AAltura: Integer;
  const ATitulo, ASubtitulo: string);
var
  BarH, PadX, BarY: Integer;
  BarR, AccentR, TitR, SubR: TRect;
  C: TCanvas;
begin
  if Trim(ATitulo) = '' then Exit;
  C := ADestBmp.Canvas;

  BarH := Max(52, MulDiv(74, AAltura, 1080));
  if Trim(ASubtitulo) = '' then
    BarH := Max(40, MulDiv(54, AAltura, 1080));

  PadX := Max(24, MulDiv(64, ALargura, 1920));
  BarY := AAltura - BarH - Max(18, MulDiv(36, AAltura, 1080));
  BarR := Rect(PadX, BarY, ALargura - PadX, BarY + BarH);

  DrawSmoothRoundRectGdip(C, BarR, 10, RGB(11, 17, 32), RGB(59, 130, 246), 2);
  AccentR := Rect(BarR.Left + 4, BarR.Top + 6, BarR.Left + 12, BarR.Bottom - 6);
  DrawSmoothRoundRectGdip(C, AccentR, 4, RGB(245, 158, 11), RGB(251, 191, 36), 1);

  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Style := [fsBold];
  C.Font.Size := Max(11, MulDiv(18, AAltura, 900));
  C.Font.Color := clWhite;

  if Trim(ASubtitulo) <> '' then
  begin
    TitR := Rect(BarR.Left + 24, BarR.Top + 6, BarR.Right - 16, BarR.Top + (BarH div 2) + 4);
    DrawText(C.Handle, PChar(ATitulo), Length(ATitulo), TitR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    C.Font.Style := [];
    C.Font.Size := Max(9, MulDiv(13, AAltura, 900));
    C.Font.Color := RGB(147, 197, 253);
    SubR := Rect(BarR.Left + 24, BarR.Top + (BarH div 2) + 2, BarR.Right - 16, BarR.Bottom - 6);
    DrawText(C.Handle, PChar(ASubtitulo), Length(ASubtitulo), SubR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end
  else
  begin
    TitR := Rect(BarR.Left + 24, BarR.Top, BarR.Right - 16, BarR.Bottom);
    DrawText(C.Handle, PChar(ATitulo), Length(ATitulo), TitR,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;
end;

procedure UpscaleBilinearFallback(const ABuf: array of TRGBQuad; ASrcW, ASrcH: Integer;
  ADestBmp: TBitmap; ADestW, ADestH: Integer);
var
  X, Y, SX0, SX1, SY0, SY1, FX, FY, InvFX, InvFY: Integer;
  P00, P10, P01, P11: PRGBQuad;
  RVal, GVal, BVal: Integer;
  Dst32: PRGBQuadArray;
  Dst24: PRGBTripleArray;
  Is32: Boolean;
begin
  Is32 := (ADestBmp.PixelFormat = pf32bit);
  for Y := 0 to ADestH - 1 do
  begin
    if ADestH > 1 then
      FY := MulDiv(Y, (ASrcH - 1) shl 8, ADestH - 1)
    else
      FY := 0;
    SY0 := FY shr 8;
    SY1 := Min(ASrcH - 1, SY0 + 1);
    FY := FY and $FF;
    InvFY := 256 - FY;

    if Is32 then
    begin
      Dst32 := ADestBmp.ScanLine[Y];
      Dst24 := nil;
    end
    else
    begin
      Dst24 := ADestBmp.ScanLine[Y];
      Dst32 := nil;
    end;

    for X := 0 to ADestW - 1 do
    begin
      if ADestW > 1 then
        FX := MulDiv(X, (ASrcW - 1) shl 8, ADestW - 1)
      else
        FX := 0;
      SX0 := FX shr 8;
      SX1 := Min(ASrcW - 1, SX0 + 1);
      FX := FX and $FF;
      InvFX := 256 - FX;

      P00 := @ABuf[SY0 * ASrcW + SX0];
      P10 := @ABuf[SY0 * ASrcW + SX1];
      P01 := @ABuf[SY1 * ASrcW + SX0];
      P11 := @ABuf[SY1 * ASrcW + SX1];

      BVal := ((((P00^.rgbBlue  * InvFX + P10^.rgbBlue  * FX) shr 8) * InvFY) +
               (((P01^.rgbBlue  * InvFX + P11^.rgbBlue  * FX) shr 8) * FY)) shr 8;
      GVal := ((((P00^.rgbGreen * InvFX + P10^.rgbGreen * FX) shr 8) * InvFY) +
               (((P01^.rgbGreen * InvFX + P11^.rgbGreen * FX) shr 8) * FY)) shr 8;
      RVal := ((((P00^.rgbRed   * InvFX + P10^.rgbRed   * FX) shr 8) * InvFY) +
               (((P01^.rgbRed   * InvFX + P11^.rgbRed   * FX) shr 8) * FY)) shr 8;

      if Is32 then
      begin
        Dst32[X].rgbBlue := Byte(BVal);
        Dst32[X].rgbGreen := Byte(GVal);
        Dst32[X].rgbRed := Byte(RVal);
        Dst32[X].rgbReserved := 255;
      end
      else
      begin
        Dst24[X].rgbtBlue := Byte(BVal);
        Dst24[X].rgbtGreen := Byte(GVal);
        Dst24[X].rgbtRed := Byte(RVal);
      end;
    end;
  end;
end;

procedure PreencherFundoAmbientBlurSuave(AOrigemBmp, ADestinoBmp: TBitmap; ALargura, AAltura: Integer);
var
  SmallW, SmallH, CropX, CropY, CropW, CropH, InsetX, InsetY: Integer;
  Radius, D, Pass, X, Y, K, RowOff, Idx, OutIdx, InIdx: Integer;
  SumR, SumG, SumB, RVal, GVal, BVal: Integer;
  Aspect, TargetRatio: Double;
  SmallBmp: TBitmap;
  BufA, BufB: array of TRGBQuad;
  RowPtr: PRGBQuadArray;
begin
  if (ADestinoBmp = nil) or (ALargura <= 0) or (AAltura <= 0) then Exit;
  if (ADestinoBmp.PixelFormat <> pf32bit) and (ADestinoBmp.PixelFormat <> pf24bit) then
    ADestinoBmp.PixelFormat := pf32bit;
  if (ADestinoBmp.Width <> ALargura) or (ADestinoBmp.Height <> AAltura) then
  begin
    ADestinoBmp.Width := ALargura;
    ADestinoBmp.Height := AAltura;
  end;

  if (AOrigemBmp = nil) or (AOrigemBmp.Width <= 1) or (AOrigemBmp.Height <= 1) then
  begin
    ADestinoBmp.Canvas.Brush.Style := bsSolid;
    ADestinoBmp.Canvas.Brush.Color := RGB(6, 10, 20);
    ADestinoBmp.Canvas.FillRect(Rect(0, 0, ALargura, AAltura));
    Exit;
  end;

  Aspect := ALargura / Max(1, AAltura);
  if ALargura >= AAltura then
  begin
    SmallW := 160;
    SmallH := EnsureRange(Round(160.0 / Aspect), 48, 160);
  end
  else
  begin
    SmallH := 160;
    SmallW := EnsureRange(Round(160.0 * Aspect), 48, 160);
  end;

  TargetRatio := SmallW / Max(1, SmallH);
  if (AOrigemBmp.Width / Max(1, AOrigemBmp.Height)) > TargetRatio then
  begin
    CropH := AOrigemBmp.Height;
    CropW := Max(4, Round(CropH * TargetRatio));
    CropX := (AOrigemBmp.Width - CropW) div 2;
    CropY := 0;
  end
  else
  begin
    CropW := AOrigemBmp.Width;
    CropH := Max(4, Round(CropW / TargetRatio));
    CropX := 0;
    CropY := (AOrigemBmp.Height - CropH) div 2;
  end;

  if (CropW >= 64) and (CropH >= 64) then
  begin
    InsetX := Max(1, MulDiv(CropW, 3, 100));
    InsetY := Max(1, MulDiv(CropH, 3, 100));
    Inc(CropX, InsetX);
    Inc(CropY, InsetY);
    Dec(CropW, InsetX * 2);
    Dec(CropH, InsetY * 2);
  end;

  SmallBmp := TBitmap.Create;
  try
    SmallBmp.PixelFormat := pf32bit;
    SmallBmp.Width := SmallW;
    SmallBmp.Height := SmallH;
    SetStretchBltMode(SmallBmp.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(SmallBmp.Canvas.Handle, 0, 0, nil);
    StretchBlt(
      SmallBmp.Canvas.Handle, 0, 0, SmallW, SmallH,
      AOrigemBmp.Canvas.Handle, CropX, CropY, CropW, CropH, SRCCOPY
    );

    SetLength(BufA, SmallW * SmallH);
    SetLength(BufB, SmallW * SmallH);
    for Y := 0 to SmallH - 1 do
    begin
      RowPtr := SmallBmp.ScanLine[Y];
      Move(RowPtr^, BufA[Y * SmallW], SmallW * SizeOf(TRGBQuad));
    end;
  finally
    SmallBmp.Free;
  end;

  // 3-pass separable sliding-window box blur approximates a true smooth Gaussian kernel in O(W*H)
  Radius := EnsureRange(Min(SmallW, SmallH) div 7, 7, 14);
  D := Radius * 2 + 1;

  for Pass := 0 to 2 do
  begin
    // Passagem Horizontal: BufA -> BufB
    for Y := 0 to SmallH - 1 do
    begin
      RowOff := Y * SmallW;
      SumR := 0;
      SumG := 0;
      SumB := 0;
      for K := -Radius to Radius do
      begin
        Idx := RowOff + EnsureRange(K, 0, SmallW - 1);
        Inc(SumB, BufA[Idx].rgbBlue);
        Inc(SumG, BufA[Idx].rgbGreen);
        Inc(SumR, BufA[Idx].rgbRed);
      end;

      for X := 0 to SmallW - 1 do
      begin
        BufB[RowOff + X].rgbBlue     := Byte((SumB + Radius) div D);
        BufB[RowOff + X].rgbGreen    := Byte((SumG + Radius) div D);
        BufB[RowOff + X].rgbRed      := Byte((SumR + Radius) div D);
        BufB[RowOff + X].rgbReserved := 255;

        OutIdx := RowOff + EnsureRange(X - Radius, 0, SmallW - 1);
        InIdx  := RowOff + EnsureRange(X + Radius + 1, 0, SmallW - 1);
        SumB := SumB + BufA[InIdx].rgbBlue  - BufA[OutIdx].rgbBlue;
        SumG := SumG + BufA[InIdx].rgbGreen - BufA[OutIdx].rgbGreen;
        SumR := SumR + BufA[InIdx].rgbRed   - BufA[OutIdx].rgbRed;
      end;
    end;

    // Passagem Vertical: BufB -> BufA (na ultima passagem escurece in-place sem temp bitmap)
    for X := 0 to SmallW - 1 do
    begin
      SumR := 0;
      SumG := 0;
      SumB := 0;
      for K := -Radius to Radius do
      begin
        Idx := EnsureRange(K, 0, SmallH - 1) * SmallW + X;
        Inc(SumB, BufB[Idx].rgbBlue);
        Inc(SumG, BufB[Idx].rgbGreen);
        Inc(SumR, BufB[Idx].rgbRed);
      end;

      for Y := 0 to SmallH - 1 do
      begin
        Idx := Y * SmallW + X;
        BVal := (SumB + Radius) div D;
        GVal := (SumG + Radius) div D;
        RVal := (SumR + Radius) div D;

        if Pass = 2 then
        begin
          // Ambient glow suave escurecido (~55% rumo a RGB(6, 10, 20))
          BufA[Idx].rgbBlue     := Byte((BVal * 116 + 20 * 140) shr 8);
          BufA[Idx].rgbGreen    := Byte((GVal * 116 + 10 * 140) shr 8);
          BufA[Idx].rgbRed      := Byte((RVal * 116 + 6 * 140) shr 8);
          BufA[Idx].rgbReserved := 255;
        end
        else
        begin
          BufA[Idx].rgbBlue     := Byte(BVal);
          BufA[Idx].rgbGreen    := Byte(GVal);
          BufA[Idx].rgbRed      := Byte(RVal);
          BufA[Idx].rgbReserved := 255;
        end;

        OutIdx := EnsureRange(Y - Radius, 0, SmallH - 1) * SmallW + X;
        InIdx  := EnsureRange(Y + Radius + 1, 0, SmallH - 1) * SmallW + X;
        SumB := SumB + BufB[InIdx].rgbBlue  - BufB[OutIdx].rgbBlue;
        SumG := SumG + BufB[InIdx].rgbGreen - BufB[OutIdx].rgbGreen;
        SumR := SumR + BufB[InIdx].rgbRed   - BufB[OutIdx].rgbRed;
      end;
    end;
  end;

  if not DrawScan0SmoothBicubicGdip(ADestinoBmp.Canvas.Handle, ALargura, AAltura,
           @BufA[0], SmallW, SmallH, SmallW * SizeOf(TRGBQuad)) then
    UpscaleBilinearFallback(BufA, SmallW, SmallH, ADestinoBmp, ALargura, AAltura);
end;

{ TRenderCacheVisualizador }

constructor TRenderCacheVisualizador.Create;
begin
  inherited Create;
  FBlurBmp := TBitmap.Create;
  FBlurBmp.PixelFormat := pf32bit;
  FBaseBmp := TBitmap.Create;
  FBaseBmp.PixelFormat := pf32bit;
  Invalidar;
end;

destructor TRenderCacheVisualizador.Destroy;
begin
  FreeAndNil(FBlurBmp);
  FreeAndNil(FBaseBmp);
  inherited Destroy;
end;

procedure TRenderCacheVisualizador.Invalidar;
begin
  FBlurImgVer := -1;
  FBlurW := 0;
  FBlurH := 0;
  InvalidarBase;
end;

procedure TRenderCacheVisualizador.InvalidarBase;
begin
  FBaseValid := False;
  FBaseImgVer := -1;
  FBaseSegVer := -1;
end;

function EscolherMipmapOtimo(AFullBmp, AMipHD, AMipPrev: TBitmap;
  ACropW, ACropH, AFitW, AFitH: Integer; AModoRapido: Boolean): TBitmap;
var
  FullW, FullH, NeedPrevW, NeedPrevH, NeedHDW, NeedHDH: Integer;
begin
  Result := AFullBmp;
  if (AFullBmp = nil) or (AFullBmp.Width <= 0) or (AFullBmp.Height <= 0) then Exit;

  FullW := AFullBmp.Width;
  FullH := AFullBmp.Height;
  if AModoRapido then
  begin
    NeedPrevW := Max(240, AFitW div 2);
    NeedPrevH := Max(160, AFitH div 2);
    NeedHDW   := Max(320, AFitW div 3);
    NeedHDH   := Max(180, AFitH div 3);
  end
  else
  begin
    NeedPrevW := AFitW;
    NeedPrevH := AFitH;
    NeedHDW   := AFitW;
    NeedHDH   := AFitH;
  end;

  if (AMipPrev <> nil) and (AMipPrev.Width > 0) and (AMipPrev.Height > 0) then
  begin
    if (MulDiv(ACropW, AMipPrev.Width, FullW) >= NeedPrevW) and
       (MulDiv(ACropH, AMipPrev.Height, FullH) >= NeedPrevH) then
    begin
      Result := AMipPrev;
      Exit;
    end;
  end;

  if (AMipHD <> nil) and (AMipHD.Width > 0) and (AMipHD.Height > 0) then
  begin
    if (MulDiv(ACropW, AMipHD.Width, FullW) >= NeedHDW) and
       (MulDiv(ACropH, AMipHD.Height, FullH) >= NeedHDH) then
    begin
      Result := AMipHD;
      Exit;
    end;
  end;
end;

procedure RenderizarImagemEmCaixaRapido(
  AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev, ADestinoBmp: TBitmap;
  const ABoxRect: TRect; const AEstado: TEstadoAjusteProjecao; AModoRapido: Boolean;
  out AFitRect, ACropRectFull: TRect);
var
  BoxW, BoxH, FullW, FullH, FitW, FitH, OffX, OffY: Integer;
  CropW, CropH, CropX, CropY: Integer;
  SCropX, SCropY, SCropW, SCropH: Integer;
  SrcFlipX, SrcFlipY, SrcFlipW, SrcFlipH: Integer;
  Scale, Zoom: Double;
  SrcBmp: TBitmap;
  ShadR, ShadB: TRect;
begin
  BoxW := Max(1, ABoxRect.Right - ABoxRect.Left);
  BoxH := Max(1, ABoxRect.Bottom - ABoxRect.Top);
  AFitRect := ABoxRect;
  ACropRectFull := Rect(0, 0, 1, 1);

  if (AOrigemFullBmp = nil) or (AOrigemFullBmp.Width <= 0) or (AOrigemFullBmp.Height <= 0) then
    Exit;

  FullW := AOrigemFullBmp.Width;
  FullH := AOrigemFullBmp.Height;

  Scale := Min(BoxW / FullW, BoxH / FullH);
  FitW := Max(1, Round(FullW * Scale));
  FitH := Max(1, Round(FullH * Scale));
  OffX := ABoxRect.Left + (BoxW - FitW) div 2;
  OffY := ABoxRect.Top  + (BoxH - FitH) div 2;
  AFitRect := Rect(OffX, OffY, OffX + FitW, OffY + FitH);

  Zoom := EnsureRange(AEstado.ZoomFactor, 1.0, 8.0);
  CropW := Max(16, Round(FullW / Zoom));
  CropH := Max(16, Round(FullH / Zoom));
  CropX := Round((EnsureRange(AEstado.PanCenterX, 0.0, 1.0) * FullW) - (CropW * 0.5));
  CropY := Round((EnsureRange(AEstado.PanCenterY, 0.0, 1.0) * FullH) - (CropH * 0.5));
  CropX := EnsureRange(CropX, 0, Max(0, FullW - CropW));
  CropY := EnsureRange(CropY, 0, Max(0, FullH - CropH));
  ACropRectFull := Rect(CropX, CropY, CropX + CropW, CropY + CropH);

  // Sombra discreta apenas nas 2 bordas externas visiveis (evita overdraw no interior)
  if AEstado.AmbientBlurFundo and ((FitW < BoxW - 8) or (FitH < BoxH - 8)) then
  begin
    ADestinoBmp.Canvas.Brush.Style := bsSolid;
    ADestinoBmp.Canvas.Brush.Color := clBlack;
    ShadR := Rect(OffX + FitW, OffY + 4, Min(ABoxRect.Right, OffX + FitW + 4), Min(ABoxRect.Bottom, OffY + FitH + 4));
    if (ShadR.Right > ShadR.Left) and (ShadR.Bottom > ShadR.Top) then
      ADestinoBmp.Canvas.FillRect(ShadR);
    ShadB := Rect(OffX + 4, OffY + FitH, Min(ABoxRect.Right, OffX + FitW + 4), Min(ABoxRect.Bottom, OffY + FitH + 4));
    if (ShadB.Right > ShadB.Left) and (ShadB.Bottom > ShadB.Top) then
      ADestinoBmp.Canvas.FillRect(ShadB);
  end;

  SrcBmp := EscolherMipmapOtimo(
    AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
    CropW, CropH, FitW, FitH, AModoRapido
  );

  if SrcBmp = AOrigemFullBmp then
  begin
    SCropX := CropX;
    SCropY := CropY;
    SCropW := CropW;
    SCropH := CropH;
  end
  else
  begin
    SCropX := MulDiv(CropX, SrcBmp.Width, FullW);
    SCropY := MulDiv(CropY, SrcBmp.Height, FullH);
    SCropW := Max(2, MulDiv(CropW, SrcBmp.Width, FullW));
    SCropH := Max(2, MulDiv(CropH, SrcBmp.Height, FullH));
    SCropX := EnsureRange(SCropX, 0, Max(0, SrcBmp.Width - SCropW));
    SCropY := EnsureRange(SCropY, 0, Max(0, SrcBmp.Height - SCropH));
  end;

  if AEstado.FlipH then
  begin
    SrcFlipX := SCropX + SCropW - 1;
    SrcFlipW := -SCropW;
  end
  else
  begin
    SrcFlipX := SCropX;
    SrcFlipW := SCropW;
  end;

  if AEstado.FlipV then
  begin
    SrcFlipY := SCropY + SCropH - 1;
    SrcFlipH := -SCropH;
  end
  else
  begin
    SrcFlipY := SCropY;
    SrcFlipH := SCropH;
  end;

  if AModoRapido then
    SetStretchBltMode(ADestinoBmp.Canvas.Handle, COLORONCOLOR)
  else
  begin
    SetStretchBltMode(ADestinoBmp.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(ADestinoBmp.Canvas.Handle, 0, 0, nil);
  end;

  StretchBlt(
    ADestinoBmp.Canvas.Handle, OffX, OffY, FitW, FitH,
    SrcBmp.Canvas.Handle, SrcFlipX, SrcFlipY, SrcFlipW, SrcFlipH, SRCCOPY
  );
end;

function CalcularHashAnotacoes(const AEstado: TEstadoAjusteProjecao): Cardinal;
var
  I: Integer;
begin
  Result := $811C9DC5;
  for I := 0 to AEstado.QtdAnotacoes - 1 do
  begin
    Result := (Result xor Cardinal(Ord(AEstado.Anotacoes[I].Tipo))) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].X1)) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].Y1)) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].X2)) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].Y2)) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].Cor)) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].Espessura)) * 16777619;
    Result := (Result xor Cardinal(Byte(AEstado.Anotacoes[I].SpotlightAtivo))) * 16777619;
    Result := (Result xor Cardinal(AEstado.Anotacoes[I].NumeroPino)) * 16777619;
  end;
end;

procedure RenderizarBaseSemOverlays(
  AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
  ASegundaFullBmp, ASegundaMip, ABlurFonteBmp, ADestBmp: TBitmap;
  const AEstado: TEstadoAjusteProjecao;
  ALarguraAlvo, AAlturaAlvo: Integer;
  AModoRapido: Boolean;
  ACache: TRenderCacheVisualizador;
  AImgVersion: Integer;
  out AFitRect, ACropRectFull: TRect);
var
  I, MidX, FitW, FitH, OffX, OffY: Integer;
  DummyFitRight, DummyCropRight, PredFit: TRect;
  BlurSrc: TBitmap;
  EhSplit: Boolean;
  ScalePred: Double;

  procedure PintarFaixaFundo(const R: TRect);
  var
    RW, RH: Integer;
  begin
    RW := R.Right - R.Left;
    RH := R.Bottom - R.Top;
    if (RW <= 0) or (RH <= 0) then Exit;
    if AEstado.AmbientBlurFundo and (ACache <> nil) and (AImgVersion >= 0) then
      BitBlt(ADestBmp.Canvas.Handle, R.Left, R.Top, RW, RH,
        ACache.FBlurBmp.Canvas.Handle, R.Left, R.Top, SRCCOPY)
    else
    begin
      ADestBmp.Canvas.Brush.Style := bsSolid;
      ADestBmp.Canvas.Brush.Color := RGB(6, 10, 19);
      ADestBmp.Canvas.FillRect(R);
    end;
  end;

  procedure GarantirBlurCachePronto;
  begin
    if (not AEstado.AmbientBlurFundo) or (ACache = nil) or (AImgVersion < 0) then Exit;
    if (ACache.FBlurImgVer <> AImgVersion) or
       (ACache.FBlurW <> ALarguraAlvo) or (ACache.FBlurH <> AAlturaAlvo) or
       (ACache.FBlurBmp.Width <> ALarguraAlvo) or (ACache.FBlurBmp.Height <> AAlturaAlvo) then
    begin
      BlurSrc := ABlurFonteBmp;
      if (BlurSrc = nil) or (BlurSrc.Width <= 0) then
        BlurSrc := AOrigemFullBmp;
      PreencherFundoAmbientBlurSuave(BlurSrc, ACache.FBlurBmp, ALarguraAlvo, AAlturaAlvo);
      ACache.FBlurImgVer := AImgVersion;
      ACache.FBlurW := ALarguraAlvo;
      ACache.FBlurH := AAlturaAlvo;
    end;
  end;
begin
  AFitRect := Rect(0, 0, ALarguraAlvo, AAlturaAlvo);
  ACropRectFull := Rect(0, 0, Max(1, AOrigemFullBmp.Width), Max(1, AOrigemFullBmp.Height));
  EhSplit := AEstado.ComparacaoSplitAtiva and (ASegundaFullBmp <> nil) and
             (ASegundaFullBmp.Width > 0) and (ASegundaFullBmp.Height > 0);

  if (not EhSplit) and (not AEstado.AmbientBlurFundo or ((ACache <> nil) and (AImgVersion >= 0))) then
  begin
    // Pinta somente as 4 faixas externas ao redor do quadro da imagem (zero overdraw do interior)
    GarantirBlurCachePronto;
    ScalePred := Min(ALarguraAlvo / Max(1, AOrigemFullBmp.Width),
                     AAlturaAlvo / Max(1, AOrigemFullBmp.Height));
    FitW := Max(1, Round(AOrigemFullBmp.Width * ScalePred));
    FitH := Max(1, Round(AOrigemFullBmp.Height * ScalePred));
    OffX := (ALarguraAlvo - FitW) div 2;
    OffY := (AAlturaAlvo - FitH) div 2;
    PredFit := Rect(OffX, OffY, OffX + FitW, OffY + FitH);

    PintarFaixaFundo(Rect(0, 0, ALarguraAlvo, PredFit.Top));
    PintarFaixaFundo(Rect(0, PredFit.Bottom, ALarguraAlvo, AAlturaAlvo));
    PintarFaixaFundo(Rect(0, PredFit.Top, PredFit.Left, PredFit.Bottom));
    PintarFaixaFundo(Rect(PredFit.Right, PredFit.Top, ALarguraAlvo, PredFit.Bottom));
  end
  else if AEstado.AmbientBlurFundo then
  begin
    if (ACache <> nil) and (AImgVersion >= 0) then
    begin
      GarantirBlurCachePronto;
      BitBlt(ADestBmp.Canvas.Handle, 0, 0, ALarguraAlvo, AAlturaAlvo,
        ACache.FBlurBmp.Canvas.Handle, 0, 0, SRCCOPY);
    end
    else
    begin
      BlurSrc := ABlurFonteBmp;
      if (BlurSrc = nil) or (BlurSrc.Width <= 0) then
        BlurSrc := AOrigemFullBmp;
      PreencherFundoAmbientBlurSuave(BlurSrc, ADestBmp, ALarguraAlvo, AAlturaAlvo);
    end;
  end
  else
  begin
    ADestBmp.Canvas.Brush.Style := bsSolid;
    ADestBmp.Canvas.Brush.Color := RGB(6, 10, 19);
    ADestBmp.Canvas.FillRect(Rect(0, 0, ALarguraAlvo, AAlturaAlvo));
  end;

  if EhSplit then
  begin
    MidX := ALarguraAlvo div 2;
    RenderizarImagemEmCaixaRapido(
      AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev, ADestBmp,
      Rect(4, 4, MidX - 3, AAlturaAlvo - 4), AEstado, AModoRapido, AFitRect, ACropRectFull
    );
    RenderizarImagemEmCaixaRapido(
      ASegundaFullBmp, ASegundaMip, ASegundaMip, ADestBmp,
      Rect(MidX + 3, 4, ALarguraAlvo - 4, AAlturaAlvo - 4), AEstado, AModoRapido,
      DummyFitRight, DummyCropRight
    );

    ADestBmp.Canvas.Pen.Style := psSolid;
    ADestBmp.Canvas.Pen.Width := 2;
    ADestBmp.Canvas.Pen.Color := RGB(59, 130, 246);
    ADestBmp.Canvas.MoveTo(MidX, 0);
    ADestBmp.Canvas.LineTo(MidX, AAlturaAlvo);
  end
  else
  begin
    RenderizarImagemEmCaixaRapido(
      AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev, ADestBmp,
      Rect(0, 0, ALarguraAlvo, AAlturaAlvo), AEstado, AModoRapido, AFitRect, ACropRectFull
    );
  end;

  for I := 0 to AEstado.QtdAnotacoes - 1 do
    RenderizarItemAnotacao(ADestBmp, AFitRect, AEstado.Anotacoes[I], AEstado.SpotlightGlobal);

  if Trim(AEstado.LegendaRodape) <> '' then
    RenderizarLegendaLowerThird(ADestBmp, ALarguraAlvo, AAlturaAlvo,
      AEstado.LegendaRodape, AEstado.SublegendaRodape);
end;

procedure RenderizarQuadroComCache(
  AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
  ASegundaFullBmp, ASegundaMip, ADestinoBmp: TBitmap;
  AImgVersion, ASegVersion: Integer;
  const AEstado: TEstadoAjusteProjecao;
  ALarguraAlvo, AAlturaAlvo: Integer;
  AModoRapido: Boolean;
  ACache: TRenderCacheVisualizador;
  out AImageFitRect: TRect);
var
  AnotHash: Cardinal;
  BlurFonte, SecFonte: TBitmap;
  CropRectFull: TRect;
  CacheHit: Boolean;
  EffectiveSegVer: Integer;
begin
  AImageFitRect := Rect(0, 0, ALarguraAlvo, AAlturaAlvo);
  if (ADestinoBmp = nil) or (ALarguraAlvo <= 2) or (AAlturaAlvo <= 2) then Exit;

  if ADestinoBmp.PixelFormat <> pf32bit then
    ADestinoBmp.PixelFormat := pf32bit;
  if (ADestinoBmp.Width <> ALarguraAlvo) or (ADestinoBmp.Height <> AAlturaAlvo) then
  begin
    ADestinoBmp.Width := ALarguraAlvo;
    ADestinoBmp.Height := AAlturaAlvo;
  end;

  if (AOrigemFullBmp = nil) or (AOrigemFullBmp.Width <= 0) or (AOrigemFullBmp.Height <= 0) then
  begin
    ADestinoBmp.Canvas.Brush.Style := bsSolid;
    ADestinoBmp.Canvas.Brush.Color := RGB(6, 10, 19);
    ADestinoBmp.Canvas.FillRect(Rect(0, 0, ALarguraAlvo, AAlturaAlvo));
    Exit;
  end;

  if AEstado.ComparacaoSplitAtiva and (ASegundaFullBmp <> nil) and (ASegundaFullBmp.Width > 0) then
    EffectiveSegVer := ASegVersion
  else
    EffectiveSegVer := -1;

  BlurFonte := AOrigemMipPrev;
  if (BlurFonte = nil) or (BlurFonte.Width <= 0) then
    BlurFonte := AOrigemMipHD;
  if (BlurFonte = nil) or (BlurFonte.Width <= 0) then
    BlurFonte := AOrigemFullBmp;

  AnotHash := CalcularHashAnotacoes(AEstado);

  if ACache <> nil then
  begin
    CacheHit := ACache.FBaseValid and
                (ACache.FBaseBmp.Width = ALarguraAlvo) and
                (ACache.FBaseBmp.Height = AAlturaAlvo) and
                (ACache.FBaseImgVer = AImgVersion) and
                (ACache.FBaseSegVer = EffectiveSegVer) and
                (Abs(ACache.FBaseZoom - AEstado.ZoomFactor) < 1e-6) and
                (Abs(ACache.FBasePanX - AEstado.PanCenterX) < 1e-6) and
                (Abs(ACache.FBasePanY - AEstado.PanCenterY) < 1e-6) and
                (ACache.FBaseFlipH = AEstado.FlipH) and
                (ACache.FBaseFlipV = AEstado.FlipV) and
                (ACache.FBaseBlur = AEstado.AmbientBlurFundo) and
                (ACache.FBaseSplit = AEstado.ComparacaoSplitAtiva) and
                (ACache.FBaseSpotlight = AEstado.SpotlightGlobal) and
                (ACache.FBaseQtdAnot = AEstado.QtdAnotacoes) and
                (ACache.FBaseAnotHash = AnotHash) and
                (ACache.FBaseLegenda = AEstado.LegendaRodape) and
                (ACache.FBaseSublegenda = AEstado.SublegendaRodape) and
                (AModoRapido or (not ACache.FBaseFastMode));

    if CacheHit then
    begin
      BitBlt(ADestinoBmp.Canvas.Handle, 0, 0, ALarguraAlvo, AAlturaAlvo,
        ACache.FBaseBmp.Canvas.Handle, 0, 0, SRCCOPY);
      AImageFitRect := ACache.FBaseFitRect;
      CropRectFull := ACache.FBaseCropRect;
    end
    else if AModoRapido then
    begin
      // Em arraste/zoom 60fps, renderiza direto em ADestinoBmp sem copia dupla via BaseBmp
      ACache.FBaseValid := False;
      if AEstado.ComparacaoSplitAtiva then
        SecFonte := ASegundaFullBmp
      else
        SecFonte := nil;
      RenderizarBaseSemOverlays(
        AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
        SecFonte, ASegundaMip, BlurFonte, ADestinoBmp,
        AEstado, ALarguraAlvo, AAlturaAlvo, True, ACache, AImgVersion,
        AImageFitRect, CropRectFull
      );
    end
    else
    begin
      if (ACache.FBaseBmp.Width <> ALarguraAlvo) or (ACache.FBaseBmp.Height <> AAlturaAlvo) then
      begin
        ACache.FBaseBmp.PixelFormat := pf32bit;
        ACache.FBaseBmp.Width := ALarguraAlvo;
        ACache.FBaseBmp.Height := AAlturaAlvo;
      end;

      if AEstado.ComparacaoSplitAtiva then
        SecFonte := ASegundaFullBmp
      else
        SecFonte := nil;

      RenderizarBaseSemOverlays(
        AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
        SecFonte, ASegundaMip, BlurFonte, ACache.FBaseBmp,
        AEstado, ALarguraAlvo, AAlturaAlvo, False, ACache, AImgVersion,
        ACache.FBaseFitRect, ACache.FBaseCropRect
      );

      ACache.FBaseValid := True;
      ACache.FBaseImgVer := AImgVersion;
      ACache.FBaseSegVer := EffectiveSegVer;
      ACache.FBaseW := ALarguraAlvo;
      ACache.FBaseH := AAlturaAlvo;
      ACache.FBaseZoom := AEstado.ZoomFactor;
      ACache.FBasePanX := AEstado.PanCenterX;
      ACache.FBasePanY := AEstado.PanCenterY;
      ACache.FBaseFlipH := AEstado.FlipH;
      ACache.FBaseFlipV := AEstado.FlipV;
      ACache.FBaseBlur := AEstado.AmbientBlurFundo;
      ACache.FBaseSplit := AEstado.ComparacaoSplitAtiva;
      ACache.FBaseSpotlight := AEstado.SpotlightGlobal;
      ACache.FBaseFastMode := False;
      ACache.FBaseQtdAnot := AEstado.QtdAnotacoes;
      ACache.FBaseAnotHash := AnotHash;
      ACache.FBaseLegenda := AEstado.LegendaRodape;
      ACache.FBaseSublegenda := AEstado.SublegendaRodape;

      BitBlt(ADestinoBmp.Canvas.Handle, 0, 0, ALarguraAlvo, AAlturaAlvo,
        ACache.FBaseBmp.Canvas.Handle, 0, 0, SRCCOPY);
      AImageFitRect := ACache.FBaseFitRect;
      CropRectFull := ACache.FBaseCropRect;
    end;
  end
  else
  begin
    RenderizarBaseSemOverlays(
      AOrigemFullBmp, AOrigemMipHD, AOrigemMipPrev,
      ASegundaFullBmp, ASegundaMip, BlurFonte, ADestinoBmp,
      AEstado, ALarguraAlvo, AAlturaAlvo, AModoRapido, nil, -1,
      AImageFitRect, CropRectFull
    );
  end;

  // Overlays dinamicos 60fps: NUNCA invalidam o cache de imagem/blur!
  if AEstado.LupaAtiva then
    RenderizarLupaCircularDireta(AOrigemFullBmp, ADestinoBmp, AImageFitRect, CropRectFull, AEstado);

  if AEstado.RascunhoAtivo then
    RenderizarItemAnotacao(ADestinoBmp, AImageFitRect, AEstado.Rascunho, AEstado.SpotlightGlobal);

  if AEstado.LaserAtivo then
    RenderizarPonteiroLaserVirtual(ADestinoBmp, AImageFitRect, AEstado);
end;

procedure RenderizarQuadroAjusteInteligente(
  AOrigemBmp, ASegundaImagemBmp, ADestinoBmp: TBitmap;
  const AEstado: TEstadoAjusteProjecao;
  ALarguraAlvo, AAlturaAlvo: Integer;
  out AImageFitRect: TRect);
var
  CropRectFull: TRect;
begin
  AImageFitRect := Rect(0, 0, ALarguraAlvo, AAlturaAlvo);
  if (ADestinoBmp = nil) or (ALarguraAlvo <= 2) or (AAlturaAlvo <= 2) then Exit;

  ADestinoBmp.PixelFormat := pf24bit;
  if (ADestinoBmp.Width <> ALarguraAlvo) or (ADestinoBmp.Height <> AAlturaAlvo) then
  begin
    ADestinoBmp.Width := ALarguraAlvo;
    ADestinoBmp.Height := AAlturaAlvo;
  end;

  if (AOrigemBmp = nil) or (AOrigemBmp.Width <= 0) or (AOrigemBmp.Height <= 0) then
  begin
    ADestinoBmp.Canvas.Brush.Style := bsSolid;
    ADestinoBmp.Canvas.Brush.Color := RGB(6, 10, 19);
    ADestinoBmp.Canvas.FillRect(Rect(0, 0, ALarguraAlvo, AAlturaAlvo));
    Exit;
  end;

  RenderizarBaseSemOverlays(
    AOrigemBmp, nil, nil, ASegundaImagemBmp, nil, AOrigemBmp, ADestinoBmp,
    AEstado, ALarguraAlvo, AAlturaAlvo, False, nil, -1,
    AImageFitRect, CropRectFull
  );

  if AEstado.LupaAtiva then
    RenderizarLupaCircularDireta(AOrigemBmp, ADestinoBmp, AImageFitRect, CropRectFull, AEstado);

  if AEstado.RascunhoAtivo then
    RenderizarItemAnotacao(ADestinoBmp, AImageFitRect, AEstado.Rascunho, AEstado.SpotlightGlobal);

  if AEstado.LaserAtivo then
    RenderizarPonteiroLaserVirtual(ADestinoBmp, AImageFitRect, AEstado);
end;

{==============================================================================
  Recurso 12: Salvar / Carregar Presets de Marcacao (.luimg)
 ==============================================================================}

function CaminhoPresetParaImagem(const ACaminhoImagem: string): string;
begin
  if Trim(ACaminhoImagem) = '' then
    Result := ''
  else
    Result := ChangeFileExt(ACaminhoImagem, '.luimg');
end;

function SalvarPresetMarcacoesImagem(const ACaminhoImagem: string;
  const AEstado: TEstadoAjusteProjecao): Boolean;
var
  IniPath, Sec: string;
  Ini: TIniFile;
  I: Integer;
begin
  Result := False;
  IniPath := CaminhoPresetParaImagem(ACaminhoImagem);
  if IniPath = '' then Exit;

  Ini := TIniFile.Create(IniPath);
  try
    try
      Ini.WriteFloat('VIEW', 'ZoomFactor', AEstado.AlvoZoomFactor);
      Ini.WriteFloat('VIEW', 'PanCenterX', AEstado.AlvoPanCenterX);
      Ini.WriteFloat('VIEW', 'PanCenterY', AEstado.AlvoPanCenterY);
      Ini.WriteInteger('VIEW', 'RotacaoGraus', AEstado.RotacaoGraus);
      Ini.WriteBool('VIEW', 'FlipH', AEstado.FlipH);
      Ini.WriteBool('VIEW', 'FlipV', AEstado.FlipV);
      Ini.WriteInteger('VIEW', 'BrilhoDelta', AEstado.BrilhoDelta);
      Ini.WriteInteger('VIEW', 'ContrasteDelta', AEstado.ContrasteDelta);
      Ini.WriteBool('VIEW', 'NitidezAtiva', AEstado.NitidezAtiva);
      Ini.WriteBool('VIEW', 'AmbientBlurFundo', AEstado.AmbientBlurFundo);
      Ini.WriteString('VIEW', 'LegendaRodape', AEstado.LegendaRodape);
      Ini.WriteString('VIEW', 'SublegendaRodape', AEstado.SublegendaRodape);
      Ini.WriteInteger('VIEW', 'ProximoNumeroPino', AEstado.ProximoNumeroPino);
      Ini.WriteInteger('ANNOTATIONS', 'Count', AEstado.QtdAnotacoes);

      for I := 0 to AEstado.QtdAnotacoes - 1 do
      begin
        Sec := 'ITEM_' + IntToStr(I);
        Ini.WriteInteger(Sec, 'Tipo', Ord(AEstado.Anotacoes[I].Tipo));
        Ini.WriteInteger(Sec, 'X1', AEstado.Anotacoes[I].X1);
        Ini.WriteInteger(Sec, 'Y1', AEstado.Anotacoes[I].Y1);
        Ini.WriteInteger(Sec, 'X2', AEstado.Anotacoes[I].X2);
        Ini.WriteInteger(Sec, 'Y2', AEstado.Anotacoes[I].Y2);
        Ini.WriteInteger(Sec, 'Cor', Integer(AEstado.Anotacoes[I].Cor));
        Ini.WriteInteger(Sec, 'Espessura', AEstado.Anotacoes[I].Espessura);
        Ini.WriteBool(Sec, 'Spotlight', AEstado.Anotacoes[I].SpotlightAtivo);
        Ini.WriteInteger(Sec, 'NumeroPino', AEstado.Anotacoes[I].NumeroPino);
      end;
      Result := True;
    except
      Result := False;
    end;
  finally
    Ini.Free;
  end;
end;

function CarregarPresetMarcacoesImagem(const ACaminhoImagem: string;
  var AEstado: TEstadoAjusteProjecao): Boolean;
var
  IniPath, Sec: string;
  Ini: TIniFile;
  I, Cnt: Integer;
begin
  Result := False;
  IniPath := CaminhoPresetParaImagem(ACaminhoImagem);
  if (IniPath = '') or (not FileExists(IniPath)) then Exit;

  Ini := TIniFile.Create(IniPath);
  try
    try
      AEstado.AlvoZoomFactor := EnsureRange(Ini.ReadFloat('VIEW', 'ZoomFactor', 1.0), 1.0, 8.0);
      AEstado.ZoomFactor := AEstado.AlvoZoomFactor;
      AEstado.AlvoPanCenterX := EnsureRange(Ini.ReadFloat('VIEW', 'PanCenterX', 0.5), 0.0, 1.0);
      AEstado.PanCenterX := AEstado.AlvoPanCenterX;
      AEstado.AlvoPanCenterY := EnsureRange(Ini.ReadFloat('VIEW', 'PanCenterY', 0.5), 0.0, 1.0);
      AEstado.PanCenterY := AEstado.AlvoPanCenterY;
      AEstado.RotacaoGraus := Ini.ReadInteger('VIEW', 'RotacaoGraus', 0);
      AEstado.FlipH := Ini.ReadBool('VIEW', 'FlipH', False);
      AEstado.FlipV := Ini.ReadBool('VIEW', 'FlipV', False);
      AEstado.BrilhoDelta := EnsureRange(Ini.ReadInteger('VIEW', 'BrilhoDelta', 0), -100, 100);
      AEstado.ContrasteDelta := EnsureRange(Ini.ReadInteger('VIEW', 'ContrasteDelta', 0), -100, 100);
      AEstado.NitidezAtiva := Ini.ReadBool('VIEW', 'NitidezAtiva', False);
      AEstado.AmbientBlurFundo := Ini.ReadBool('VIEW', 'AmbientBlurFundo', True);
      AEstado.LegendaRodape := Ini.ReadString('VIEW', 'LegendaRodape', '');
      AEstado.SublegendaRodape := Ini.ReadString('VIEW', 'SublegendaRodape', '');
      AEstado.ProximoNumeroPino := Max(1, Ini.ReadInteger('VIEW', 'ProximoNumeroPino', 1));

      Cnt := EnsureRange(Ini.ReadInteger('ANNOTATIONS', 'Count', 0), 0, High(AEstado.Anotacoes) + 1);
      AEstado.QtdAnotacoes := Cnt;
      for I := 0 to Cnt - 1 do
      begin
        Sec := 'ITEM_' + IntToStr(I);
        AEstado.Anotacoes[I].Tipo := TTipoFerramentaProjecao(
          EnsureRange(Ini.ReadInteger(Sec, 'Tipo', Ord(tfCircular)), 0, Ord(High(TTipoFerramentaProjecao)))
        );
        AEstado.Anotacoes[I].X1 := Ini.ReadInteger(Sec, 'X1', 0);
        AEstado.Anotacoes[I].Y1 := Ini.ReadInteger(Sec, 'Y1', 0);
        AEstado.Anotacoes[I].X2 := Ini.ReadInteger(Sec, 'X2', 0);
        AEstado.Anotacoes[I].Y2 := Ini.ReadInteger(Sec, 'Y2', 0);
        AEstado.Anotacoes[I].Cor := TColor(Ini.ReadInteger(Sec, 'Cor', $005E3FF4));
        AEstado.Anotacoes[I].Espessura := Ini.ReadInteger(Sec, 'Espessura', 4);
        AEstado.Anotacoes[I].SpotlightAtivo := Ini.ReadBool(Sec, 'Spotlight', False);
        AEstado.Anotacoes[I].NumeroPino := Ini.ReadInteger(Sec, 'NumeroPino', I + 1);
      end;
      Result := True;
    except
      Result := False;
    end;
  finally
    Ini.Free;
  end;
end;

end.
