unit uEspelhoCaptura;

{==============================================================================
  Captura do espelho do Program FORA da thread da interface.

  Copiar um pedaco da tela (BitBlt/StretchBlt do DC da tela) obriga o Windows a
  devolver a imagem do compositor (DWM) para a memoria. Medido em 1920x1080:
  ~33 ms por quadro, quase todo esperando o compositor, independente de
  reaproveitar bitmap ou do modo de reducao. Feito na thread da interface, isso
  travava a tela do operador 4 vezes por segundo e a CADA movimento do mouse ao
  arrastar a barra de tempo do Program.

  Aqui a interface so faz:
    - Solicitar(...)        -> anota o pedido e acorda a thread (nao espera);
    - CopiarUltimoQuadro()  -> copia o ultimo quadro pronto (~390 KB, < 1 ms).
  Pedidos que chegam enquanto uma captura esta em andamento substituem o pedido
  anterior (nao acumula fila). Descartar invalida quadros antigos, para que o
  espelho nunca mostre o conteudo que saiu do ar.

  So usa API Win32 pura na thread (sem TBitmap/TCanvas da VCL, que nao sao
  seguros fora da thread principal).
 ==============================================================================}

interface

uses
  Windows, Classes, SysUtils, Graphics;

type
  TEspelhoCaptura = class(TThread)
  private
    FCS: TRTLCriticalSection;
    FEvento: THandle;
    FGen: Integer;
    { pedido pendente }
    FTemPedido: Boolean;
    FPedidoRect: TRect;
    FPedidoW, FPedidoH, FPedidoGen: Integer;
    { ultimo quadro pronto: DIB 32 bits top-down }
    FTemQuadro: Boolean;
    FQuadro: array of Byte;
    FQuadroW, FQuadroH, FQuadroGen: Integer;
    procedure Capturar(const R: TRect; W, H, Gen: Integer);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    { Pede um quadro da regiao ARectTela (coordenadas de tela) reduzido para AW x AH }
    procedure Solicitar(const ARectTela: TRect; AW, AH: Integer);
    { Copia o ultimo quadro pronto para ADest. False se ainda nao ha quadro valido. }
    function CopiarUltimoQuadro(ADest: TBitmap): Boolean;
    { Invalida o quadro atual e os pedidos em andamento (conteudo do Program mudou) }
    procedure Descartar;
  end;

implementation

const
  CAPTUREBLT_ROP = $40000000; { inclui janelas em camadas (overlays/FTB) na captura }

procedure PreencherInfoDib(var BI: TBitmapInfo; W, H: Integer);
begin
  FillChar(BI, SizeOf(BI), 0);
  BI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
  BI.bmiHeader.biWidth := W;
  BI.bmiHeader.biHeight := -H; { top-down }
  BI.bmiHeader.biPlanes := 1;
  BI.bmiHeader.biBitCount := 32;
  BI.bmiHeader.biCompression := BI_RGB;
end;

{ TEspelhoCaptura }

constructor TEspelhoCaptura.Create;
begin
  InitializeCriticalSection(FCS);
  FEvento := CreateEvent(nil, False, False, nil); { auto-reset }
  inherited Create(True);
  FreeOnTerminate := False;
  Priority := tpLower; { o espelho e so referencia visual: nunca disputa com a saida }
  Resume;
end;

destructor TEspelhoCaptura.Destroy;
begin
  Terminate;
  if FEvento <> 0 then
    SetEvent(FEvento);
  inherited Destroy; { espera Execute terminar }
  if FEvento <> 0 then
    CloseHandle(FEvento);
  DeleteCriticalSection(FCS);
end;

procedure TEspelhoCaptura.Solicitar(const ARectTela: TRect; AW, AH: Integer);
begin
  if (AW < 1) or (AH < 1) then Exit;
  EnterCriticalSection(FCS);
  try
    FPedidoRect := ARectTela;
    FPedidoW := AW;
    FPedidoH := AH;
    FPedidoGen := FGen;
    FTemPedido := True;
  finally
    LeaveCriticalSection(FCS);
  end;
  SetEvent(FEvento);
end;

function TEspelhoCaptura.CopiarUltimoQuadro(ADest: TBitmap): Boolean;
var
  BI: TBitmapInfo;
begin
  Result := False;
  if ADest = nil then Exit;
  EnterCriticalSection(FCS);
  try
    if (not FTemQuadro) or (FQuadroGen <> FGen) or (FQuadroW < 1) or (FQuadroH < 1) or
       (Length(FQuadro) < FQuadroW * FQuadroH * 4) then
      Exit;
    ADest.PixelFormat := pf24bit;
    ADest.Width := FQuadroW;
    ADest.Height := FQuadroH;
    PreencherInfoDib(BI, FQuadroW, FQuadroH);
    SetDIBitsToDevice(ADest.Canvas.Handle, 0, 0, FQuadroW, FQuadroH, 0, 0, 0, FQuadroH,
      @FQuadro[0], BI, DIB_RGB_COLORS);
    Result := True;
  finally
    LeaveCriticalSection(FCS);
  end;
end;

procedure TEspelhoCaptura.Descartar;
begin
  EnterCriticalSection(FCS);
  try
    Inc(FGen);
    FTemQuadro := False;
    FTemPedido := False;
  finally
    LeaveCriticalSection(FCS);
  end;
end;

procedure TEspelhoCaptura.Capturar(const R: TRect; W, H, Gen: Integer);
var
  ScreenDC, MemDC: HDC;
  Bmp, OldBmp: HBITMAP;
  BI: TBitmapInfo;
  Bits: Pointer;
  SW, SH, Tam: Integer;
  Ok: Boolean;
begin
  SW := R.Right - R.Left;
  SH := R.Bottom - R.Top;
  if (SW < 4) or (SH < 4) then Exit;

  ScreenDC := GetDC(0);
  if ScreenDC = 0 then Exit;
  try
    MemDC := CreateCompatibleDC(ScreenDC);
    if MemDC = 0 then Exit;
    try
      PreencherInfoDib(BI, W, H);
      Bits := nil;
      Bmp := CreateDIBSection(MemDC, BI, DIB_RGB_COLORS, Bits, 0, 0);
      if Bmp = 0 then Exit;
      try
        if Bits = nil then Exit;
        OldBmp := SelectObject(MemDC, Bmp);
        try
          SetStretchBltMode(MemDC, HALFTONE);
          SetBrushOrgEx(MemDC, 0, 0, nil);
          Ok := StretchBlt(MemDC, 0, 0, W, H, ScreenDC, R.Left, R.Top, SW, SH,
            SRCCOPY or CAPTUREBLT_ROP);
          if not Ok then
            Ok := StretchBlt(MemDC, 0, 0, W, H, ScreenDC, R.Left, R.Top, SW, SH, SRCCOPY);
          GdiFlush;
        finally
          SelectObject(MemDC, OldBmp);
        end;
        if not Ok then Exit;

        Tam := W * H * 4;
        EnterCriticalSection(FCS);
        try
          { Conteudo mudou durante a captura: descarta este quadro }
          if Gen = FGen then
          begin
            if Length(FQuadro) <> Tam then
              SetLength(FQuadro, Tam);
            Move(Bits^, FQuadro[0], Tam);
            FQuadroW := W;
            FQuadroH := H;
            FQuadroGen := Gen;
            FTemQuadro := True;
          end;
        finally
          LeaveCriticalSection(FCS);
        end;
      finally
        DeleteObject(Bmp);
      end;
    finally
      DeleteDC(MemDC);
    end;
  finally
    ReleaseDC(0, ScreenDC);
  end;
end;

procedure TEspelhoCaptura.Execute;
var
  Tem: Boolean;
  R: TRect;
  W, H, Gen: Integer;
begin
  while not Terminated do
  begin
    if WaitForSingleObject(FEvento, 500) <> WAIT_OBJECT_0 then
      Continue;
    if Terminated then
      Break;

    EnterCriticalSection(FCS);
    try
      Tem := FTemPedido;
      R := FPedidoRect;
      W := FPedidoW;
      H := FPedidoH;
      Gen := FPedidoGen;
      FTemPedido := False;
    finally
      LeaveCriticalSection(FCS);
    end;

    if Tem then
    try
      Capturar(R, W, H, Gen);
    except
      { falha de GDI nunca derruba a thread: o espelho so fica sem quadro novo }
    end;
  end;
end;

end.
