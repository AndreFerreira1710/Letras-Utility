unit uInstVisual;

{ Aparencia do instalador. As medidas e cores sao as dos layouts aprovados (858 x 566 uteis, em
  96 dpi) e aqui sao ampliadas conforme a escala do Windows. Tudo e desenhado por esta unit, sem
  componentes instalados no Delphi, para o instalador compilar em qualquer maquina. }

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls;

const
  LARGURA = 858;
  ALTURA  = 566;
  LATERAL = 248;
  RODAPE  = 68;
  MARGEM  = 36;
  ANEL    = 5;   { folga em volta de cada controle, onde aparece o contorno de foco }

  { Icones em uma grade de 24: linhas "x,y x,y" separadas por ";" e circulos "ox,y,raio" }
  T_CHECK  = '20,6 9,17 4,12';
  T_INFO   = 'o12,12,9;12,11 12,16;12,8 12.01,8';
  T_ALERTA = '10.3,4 2,18.2 2,20 3.7,21 20.3,21 22,20 22,18.2 13.7,4 12,3 10.3,4;12,9.5 12,13.5;12,17 12.01,17';
  T_SETA   = '5,12 19,12;13,6 19,12 13,18';
  T_VAZIO  = 'o12,12,8';

type
  TAlinha = (alnEsq, alnCentro, alnDir);

  TEstilo = record
    Tam, Alt, Peso: Integer;   { corpo, altura da linha e peso: 400, 500, 600 ou 700 }
    Cor: TColor;
  end;

  TTipoItem = (tiTexto, tiTraco, tiCaixa, tiRisco, tiGiro, tiBarra);

  { Um elemento desenhado (sem foco) da pagina, em medidas de layout }
  TItem = class
  private
    FPagina: TCustomControl;
  public
    Tipo: TTipoItem;
    X, Y, L, A: Integer;
    S: string;                 { texto, ou os tracos do icone }
    Est: TEstilo;
    Alin: TAlinha;
    Cor, Borda: TColor;
    Esp: Single;
    Raio: Integer;
    Valor: Integer;            { barra: 0 a 1000 }
    Visivel: Boolean;
    function Area: TRect;
    procedure Desenha(C: TCanvas);
    procedure Atualiza;
    procedure Muda(const ATexto: string);
    procedure Mostra(AVisivel: Boolean);
  end;

  TPagina = class(TCustomControl)
  private
    FItens: TList;
    FCor: TColor;
    procedure WMEraseBkgnd(var M: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
  public
    Y: Integer;                { onde entra o proximo bloco }
    Vao: Integer;              { espaco entre blocos }
    LC: Integer;               { largura do conteudo }
    constructor Create(ADono: TComponent); override;
    destructor Destroy; override;
    procedure Limpa;
    procedure Bloco;
    function Texto(AX, AY, AL: Integer; const ATexto: string; const AEst: TEstilo; AAlin: TAlinha = alnEsq): TItem;
    function Traco(AX, AY, ATam: Integer; const ATracos: string; ACor: TColor; AEsp: Single = 2): TItem;
    function Caixa(AX, AY, AL, AA, ARaio: Integer; AFundo, ABorda: TColor): TItem;
    function Risco(AX, AY, AL: Integer): TItem;
    function Pilula(ADir, AY: Integer; const ATexto: string; ACor, AFundo, ABorda: Cardinal): Integer;
    { Blocos prontos: entram em Y e avancam Y }
    procedure Topo(const ATitulo, ATexto: string);
    procedure Fim(const ATitulo, ATexto: string);
    function Paragrafo(const ATexto: string; const AEst: TEstilo): TItem;
    procedure Linha(const AIcone: string; ACor: Cardinal; const A, B: string; ACorB: Cardinal; AUltima: Boolean);
    procedure Par(ALargA: Integer; const A, B: string; AUltima: Boolean);
    function Nota(const ATexto: string; AErro: Boolean = False): Integer;
    procedure Aviso(const ATitulo, ATexto, APilula: string);
    function Giro(AX, AY, ATam: Integer): TItem;
    { Mostra ou esconde os itens criados a partir de AIni }
    procedure Faixa(AIni, AFim: Integer; AVisivel: Boolean);
    { Apaga os itens criados a partir de AIni }
    procedure Corta(AIni: Integer);
    { Proximo quadro dos icones de espera }
    procedure Gira;
    function Qtd: Integer;
    property Cor: TColor read FCor write FCor;
  end;

  { Painel azul da esquerda, com as etapas }
  TLateral = class(TCustomControl)
  private
    FEtapas: TStringList;
    FAtual: Integer;
    FVersao: string;
    procedure WMEraseBkgnd(var M: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
  public
    constructor Create(ADono: TComponent); override;
    destructor Destroy; override;
    procedure Mostra(const AEtapas: array of string; AAtual: Integer);
    property Versao: string read FVersao write FVersao;
  end;

  TInstControle = class(TCustomControl)
  private
    FSobre, FAperta: Boolean;
    FFundo: TColor;
    FAoClicar: TNotifyEvent;
    procedure CMMouseEnter(var M: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var M: TMessage); message CM_MOUSELEAVE;
    procedure CMTextChanged(var M: TMessage); message CM_TEXTCHANGED;
    procedure CMEnabledChanged(var M: TMessage); message CM_ENABLEDCHANGED;
    procedure CMFocusChanged(var M: TCMFocusChanged); message CM_FOCUSCHANGED;
    procedure WMEraseBkgnd(var M: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var M: TWMGetDlgCode); message WM_GETDLGCODE;
  protected
    function Face: TRect;
    function AreaFoco: TRect; virtual;
    function RaioFoco: Integer; virtual;
    function MostraFoco: Boolean; virtual;
    procedure Desenha(C: TCanvas; const R: TRect); virtual; abstract;
    procedure Paint; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    procedure Monta(ADono: TWinControl; AX, AY, AL, AA: Integer; const ATexto: string; AAoClicar: TNotifyEvent);
    procedure Poe(AX, AY, AL, AA: Integer);
    procedure Aciona; virtual;
    property Fundo: TColor read FFundo write FFundo;
    property AoClicar: TNotifyEvent read FAoClicar write FAoClicar;
    property Caption;
  end;

  TInstBotao = class(TInstControle)
  private
    FPrimario: Boolean;
  protected
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    constructor Cria(ADono: TWinControl; AX, AY, AL: Integer; const ATexto: string; APrimario: Boolean; AAoClicar: TNotifyEvent);
    function LarguraIdeal: Integer;
    property Primario: Boolean read FPrimario write FPrimario;
  end;

  TInstElo = class(TInstControle)
  protected
    function RaioFoco: Integer; override;
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    { ADireita: AX passa a ser o lado direito do texto }
    constructor Cria(ADono: TWinControl; AX, AY: Integer; const ATexto: string; AAoClicar: TNotifyEvent; ADireita: Boolean = False);
  end;

  { Cartao de escolha unica; os cartoes irmaos de mesmo Grupo se desmarcam sozinhos }
  TInstOpcao = class(TInstControle)
  private
    FMarcado: Boolean;
    FDescr, FPilula: string;
    procedure SetMarcado(AValor: Boolean);
    procedure Vizinho(APasso: Integer);
  protected
    function CorTitulo: TColor;
    procedure DesenhaFundo(C: TCanvas; const R: TRect; AXRadio, AYRadio: Integer);
    procedure Desenha(C: TCanvas; const R: TRect); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    Grupo: Integer;
    constructor Cria(APagina: TPagina; const ATitulo, ADescr, APilula: string; AMarcado: Boolean; AAoClicar: TNotifyEvent);
    procedure Aciona; override;
    property Marcado: Boolean read FMarcado write SetMarcado;
  end;

  TInstMonitor = class(TInstOpcao)
  protected
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    constructor CriaMonitor(APagina: TPagina; AX, AY, AL, ANumero: Integer; const ADescr: string; AMarcado: Boolean; AAoClicar: TNotifyEvent);
  end;

  TInstCaixa = class(TInstControle)
  private
    FMarcado: Boolean;
    FTam: Integer;
    procedure SetMarcado(AValor: Boolean);
  protected
    function AreaFoco: TRect; override;
    function RaioFoco: Integer; override;
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    constructor Cria(ADono: TWinControl; AX, AY, ATam: Integer; const ATexto: string; AMarcado: Boolean; AAoClicar: TNotifyEvent = nil);
    procedure Aciona; override;
    property Marcado: Boolean read FMarcado write SetMarcado;
  end;

  { Recurso extra: ja instalado (so informa) ou marcavel }
  TInstExtra = class(TInstCaixa)
  private
    FDescr: string;
    FJaTem: Boolean;
  protected
    function AreaFoco: TRect; override;
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    constructor CriaExtra(APagina: TPagina; const ATitulo, ADescr: string; AJaTem, AMarcado: Boolean; AAoClicar: TNotifyEvent);
  end;

  TInstChave = class(TInstCaixa)
  private
    FDescr: string;
    FUltima: Boolean;
  protected
    function AreaFoco: TRect; override;
    function RaioFoco: Integer; override;
    procedure Desenha(C: TCanvas; const R: TRect); override;
  public
    constructor CriaChave(APagina: TPagina; const ATitulo, ADescr: string; AMarcado, AUltima: Boolean; AAoClicar: TNotifyEvent);
  end;

  TInstCampo = class(TInstControle)
  private
    FEdit: TEdit;
    FUltimo: string;
    FAoMudar: TNotifyEvent;
    function GetTexto: string;
    procedure SetTexto(const AValor: string);
    procedure SetOculto(AValor: Boolean);
    procedure EditMudou(Sender: TObject);
    procedure EditTecla(Sender: TObject; var Key: Char);
  protected
    function MostraFoco: Boolean; override;
    procedure Desenha(C: TCanvas; const R: TRect); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Cria(ADono: TWinControl; AX, AY, AL: Integer; const ARotulo, ATexto, ADica: string; AAoMudar: TNotifyEvent);
    procedure Foca;
    property Texto: string read GetTexto write SetTexto;
    property Oculto: Boolean write SetOculto;
    property Edit: TEdit read FEdit;
  end;

var
  { Pixels reais por pixel de layout }
  Escala: Single = 1;
  { Contorno de foco so para quem navega pelo teclado }
  UsaTeclado: Boolean = False;
  { Quadro atual do icone de espera }
  AnguloGiro: Integer = 0;

function Px(AN: Integer): Integer;
function H(ARgb: Cardinal): TColor;
function Est(ATam, AAlt, APeso: Integer; ACor: Cardinal): TEstilo;
function Larga(const S: string): WideString;
function LarguraDe(const S: string; const AEst: TEstilo): Integer;
{ Texto encurtado no meio para caber em uma linha }
function CabeEm(const S: string; const AEst: TEstilo; AL: Integer): string;
function LinhasDe(const S: string; const AEst: TEstilo; AL: Integer): Integer;
procedure AjustaEscala(AForm: TForm);
{ Janela de confirmacao; True quando a pessoa escolhe ASim. Com ANao vazio, so informa }
function Pergunta(ADono: TForm; const ATitulo, ATexto, ASim, ANao: string): Boolean;
{ Numero grande em cada monitor, por alguns segundos }
procedure MostraNumeros(ADono: TForm);

implementation

uses
  ActiveX, ExtCtrls, Math;

{ ------------------------------------------------------------------ GDI+ }

type
  TGdiIni = record
    Versao: Cardinal;
    Evento: Pointer;
    SemThread, SemCodecs: BOOL;
  end;
  TPonto = record X, Y: Single; end;
  TRetF = record X, Y, L, A: Single; end;

function GdiplusStartup(out AFicha: Cardinal; const AIni: TGdiIni; ASaida: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreateFromHDC(ADC: HDC; out G: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDeleteGraphics(G: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipSetSmoothingMode(G: Pointer; AModo: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipSetPixelOffsetMode(G: Pointer; AModo: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipSetInterpolationMode(G: Pointer; AModo: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreatePath(AModo: Integer; out P: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDeletePath(P: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipClosePathFigure(P: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipAddPathArc(P: Pointer; X, Y, L, A, AIni, AVarre: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipFillPath(G, B, P: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDrawPath(G, N, P: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreateSolidFill(ACor: Cardinal; out B: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreateLineBrushFromRect(const R: TRetF; ACor1, ACor2: Cardinal; AModo, AVolta: Integer; out B: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDeleteBrush(B: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreatePen1(ACor: Cardinal; AEsp: Single; AUnid: Integer; out N: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipSetPenLineCap197819(N: Pointer; AIni, AFim, ATraco: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipSetPenLineJoin(N: Pointer; AJuncao: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipDeletePen(N: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDrawLines(G, N, APontos: Pointer; AQtd: Integer): Integer; stdcall; external 'gdiplus.dll';
function GdipDrawArc(G, N: Pointer; X, Y, L, A, AIni, AVarre: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipDrawEllipse(G, N: Pointer; X, Y, L, A: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipFillRectangle(G, B: Pointer; X, Y, L, A: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipFillEllipse(G, B: Pointer; X, Y, L, A: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipLoadImageFromStream(AFluxo: IStream; out I: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipDrawImageRect(G, I: Pointer; X, Y, L, A: Single): Integer; stdcall; external 'gdiplus.dll';
function GdipGetImageWidth(I: Pointer; out L: Cardinal): Integer; stdcall; external 'gdiplus.dll';
function GdipGetImageHeight(I: Pointer; out A: Cardinal): Integer; stdcall; external 'gdiplus.dll';
function AddFontMemResourceEx(ADados: Pointer; ATam: DWORD; ARes: Pointer; var AQtd: DWORD): THandle; stdcall; external 'gdi32.dll';

const
  REDONDO = 2;   { ponta e juncao das linhas }

function Px(AN: Integer): Integer;
begin
  Result := Round(AN * Escala);
end;

function H(ARgb: Cardinal): TColor;
begin
  Result := TColor(((ARgb and $FF) shl 16) or (ARgb and $FF00) or ((ARgb shr 16) and $FF));
end;

function Argb(ACor: TColor; AAlfa: Byte = 255): Cardinal;
begin
  Result := (Cardinal(AAlfa) shl 24) or Cardinal(H(Cardinal(ACor)));
end;

{ Borda de 1 pixel do layout em pixels reais, sempre inteira para nao borrar }
function Fio: Integer;
begin
  Result := Max(1, Round(Escala));
end;

function Graf(C: TCanvas): Pointer;
begin
  Result := nil;
  GdipCreateFromHDC(C.Handle, Result);
  GdipSetSmoothingMode(Result, 4);
  GdipSetPixelOffsetMode(Result, 4);
end;

procedure CaixaRedonda(C: TCanvas; const R: TRect; ARaio: Single; AFundo, ABorda: TColor; AEsp: Single; AFundo2: TColor = clNone);
var
  G, P, B, N: Pointer;
  M, X, Y, L, A, D: Single;
  F: TRetF;
begin
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then Exit;
  if ABorda = clNone then M := 0 else M := AEsp / 2;
  X := R.Left + M;
  Y := R.Top + M;
  L := R.Right - R.Left - AEsp * Ord(ABorda <> clNone);
  A := R.Bottom - R.Top - AEsp * Ord(ABorda <> clNone);
  D := Max(0.1, Min(2 * (ARaio - M), Min(L, A)));
  G := Graf(C);
  GdipCreatePath(0, P);
  GdipAddPathArc(P, X, Y, D, D, 180, 90);
  GdipAddPathArc(P, X + L - D, Y, D, D, 270, 90);
  GdipAddPathArc(P, X + L - D, Y + A - D, D, D, 0, 90);
  GdipAddPathArc(P, X, Y + A - D, D, D, 90, 90);
  GdipClosePathFigure(P);
  if AFundo <> clNone then
  begin
    if AFundo2 = clNone then GdipCreateSolidFill(Argb(AFundo), B)
    else
    begin
      F.X := R.Left; F.Y := R.Top; F.L := R.Right - R.Left; F.A := R.Bottom - R.Top;
      GdipCreateLineBrushFromRect(F, Argb(AFundo), Argb(AFundo2), 1, 3, B);
    end;
    GdipFillPath(G, B, P);
    GdipDeleteBrush(B);
  end;
  if ABorda <> clNone then
  begin
    GdipCreatePen1(Argb(ABorda), AEsp, 2, N);
    GdipDrawPath(G, N, P);
    GdipDeletePen(N);
  end;
  GdipDeletePath(P);
  GdipDeleteGraphics(G);
end;

procedure Circulo(C: TCanvas; ACX, ACY, ARaio: Single; AFundo, ABorda: TColor; AEsp: Single; AAlfa: Byte = 255);
var
  G, B, N: Pointer;
begin
  G := Graf(C);
  if AFundo <> clNone then
  begin
    GdipCreateSolidFill(Argb(AFundo, AAlfa), B);
    GdipFillEllipse(G, B, ACX - ARaio, ACY - ARaio, ARaio * 2, ARaio * 2);
    GdipDeleteBrush(B);
  end;
  if ABorda <> clNone then
  begin
    ARaio := ARaio - AEsp / 2;
    GdipCreatePen1(Argb(ABorda), AEsp, 2, N);
    GdipDrawEllipse(G, N, ACX - ARaio, ACY - ARaio, ARaio * 2, ARaio * 2);
    GdipDeletePen(N);
  end;
  GdipDeleteGraphics(G);
end;

{ AEsp e a espessura na grade de 24, como nos layouts }
procedure DesenhaTraco(C: TCanvas; const R: TRect; const ATracos: string; ACor: TColor; AEsp: Single);
var
  G, N: Pointer;
  K, X, Y: Single;
  Pontos: array[0..15] of TPonto;
  Qtd, P: Integer;
  Resto, Parte: string;
  Raio: Single;

  function Pega(const ASep: string): Single;
  var
    I, E: Integer;
    V: Double;
  begin
    I := 1;
    while (I <= Length(Parte)) and (Pos(Parte[I], ASep) = 0) do Inc(I);
    Val(Copy(Parte, 1, I - 1), V, E);
    Delete(Parte, 1, I);
    Result := V;
  end;

begin
  K := (R.Right - R.Left) / 24;
  G := Graf(C);
  GdipCreatePen1(Argb(ACor), AEsp * K, 2, N);
  GdipSetPenLineCap197819(N, REDONDO, REDONDO, 0);
  GdipSetPenLineJoin(N, REDONDO);
  Resto := ATracos;
  while Resto <> '' do
  begin
    P := Pos(';', Resto);
    if P = 0 then P := Length(Resto) + 1;
    Parte := Copy(Resto, 1, P - 1);
    Delete(Resto, 1, P);
    if Parte[1] = 'o' then
    begin
      Delete(Parte, 1, 1);
      X := Pega(','); Y := Pega(','); Raio := Pega(',');
      GdipDrawEllipse(G, N, R.Left + (X - Raio) * K, R.Top + (Y - Raio) * K, Raio * 2 * K, Raio * 2 * K);
      Continue;
    end;
    Qtd := 0;
    while (Parte <> '') and (Qtd <= High(Pontos)) do
    begin
      X := Pega(','); Y := Pega(' ');
      Pontos[Qtd].X := R.Left + X * K;
      Pontos[Qtd].Y := R.Top + Y * K;
      Inc(Qtd);
    end;
    GdipDrawLines(G, N, @Pontos, Qtd);
  end;
  GdipDeletePen(N);
  GdipDeleteGraphics(G);
end;

procedure DesenhaGiro(C: TCanvas; const R: TRect);
var
  G, N: Pointer;
  K, D: Single;
begin
  K := (R.Right - R.Left) / 24;
  D := 18 * K;
  G := Graf(C);
  GdipCreatePen1(Argb(H($BFDBFE)), 3 * K, 2, N);
  GdipDrawEllipse(G, N, R.Left + 3 * K, R.Top + 3 * K, D, D);
  GdipDeletePen(N);
  GdipCreatePen1(Argb(H($2563EB)), 3 * K, 2, N);
  GdipSetPenLineCap197819(N, REDONDO, REDONDO, 0);
  GdipDrawArc(G, N, R.Left + 3 * K, R.Top + 3 * K, D, D, AnguloGiro - 90, 90);
  GdipDeletePen(N);
  GdipDeleteGraphics(G);
end;

var
  Logo: Pointer = nil;

procedure DesenhaLogo(C: TCanvas; ACX, ACY, AL, AA: Single);
var
  Rec: TResourceStream;
  Mem: HGLOBAL;
  Fluxo: IStream;
  G: Pointer;
  L, A: Cardinal;
  K: Single;
begin
  if Logo = nil then
  begin
    if FindResource(HInstance, 'LOGO', RT_RCDATA) = 0 then Exit;
    Rec := TResourceStream.Create(HInstance, 'LOGO', RT_RCDATA);
    try
      { A imagem continua lendo deste fluxo depois de aberta; ele fica vivo com ela }
      Mem := GlobalAlloc(GMEM_MOVEABLE, Rec.Size);
      Move(Rec.Memory^, GlobalLock(Mem)^, Rec.Size);
      GlobalUnlock(Mem);
      CreateStreamOnHGlobal(Mem, True, Fluxo);
      GdipLoadImageFromStream(Fluxo, Logo);
    finally
      Rec.Free;
    end;
    if Logo = nil then Exit;
  end;
  GdipGetImageWidth(Logo, L);
  GdipGetImageHeight(Logo, A);
  K := Min(AL / L, AA / A);
  G := Graf(C);
  GdipSetInterpolationMode(G, 7);
  GdipDrawImageRect(G, Logo, ACX - L * K / 2, ACY - A * K / 2, L * K, A * K);
  GdipDeleteGraphics(G);
end;

{ ------------------------------------------------------------------ Texto }

type
  TFonteGuardada = record Tam, Peso: Integer; Elo: Boolean; Alca: HFONT; end;

var
  Fontes: array of TFonteGuardada;
  Tela: HDC = 0;

function Est(ATam, AAlt, APeso: Integer; ACor: Cardinal): TEstilo;
begin
  Result.Tam := ATam;
  Result.Alt := AAlt;
  Result.Peso := APeso;
  Result.Cor := H(ACor);
end;

{ Os textos do instalador sao gravados em cp1252; convertidos aqui, saem com acento certo em
  qualquer idioma do Windows }
function Larga(const S: string): WideString;
begin
  SetLength(Result, Length(S));
  if S <> '' then MultiByteToWideChar(1252, 0, PChar(S), Length(S), PWideChar(Result), Length(S));
end;

{ Nome que a Inter oferece para cada peso; sem ela (Windows antigo), a fonte do proprio Windows }
function CriaFonte(ATam, APeso: Integer; AElo: Boolean; out ANome: string; out APesoReal: Integer): HFONT;
const
  DA_INTER: array[0..3] of string = ('Inter', 'Inter Medium', 'Inter SemiBold', 'Inter');
  DA_SEGOE: array[0..3] of string = ('Segoe UI', 'Segoe UI Semibold', 'Segoe UI Semibold', 'Segoe UI');
var
  LF: TLogFont;
  Nome: array[0..LF_FACESIZE] of Char;
  Volta, I: Integer;
  Velha: HGDIOBJ;
begin
  I := Max(0, Min(3, (APeso - 400) div 100));
  for Volta := 0 to 1 do
  begin
    FillChar(LF, SizeOf(LF), 0);
    LF.lfHeight := -Px(ATam);
    LF.lfWeight := FW_NORMAL;
    if I = 3 then LF.lfWeight := FW_BOLD;
    LF.lfCharSet := DEFAULT_CHARSET;
    LF.lfQuality := 5;
    LF.lfUnderline := Ord(AElo);
    if Volta = 0 then ANome := DA_INTER[I] else ANome := DA_SEGOE[I];
    APesoReal := LF.lfWeight;
    StrPLCopy(LF.lfFaceName, ANome, LF_FACESIZE - 1);
    Result := CreateFontIndirect(LF);
    if Volta = 1 then Exit;
    Velha := SelectObject(Tela, Result);
    FillChar(Nome, SizeOf(Nome), 0);
    GetTextFace(Tela, LF_FACESIZE, Nome);
    SelectObject(Tela, Velha);
    if SameText(Nome, ANome) then Exit;
    DeleteObject(Result);
  end;
end;

function FonteDe(ATam, APeso: Integer; AElo: Boolean = False): HFONT;
var
  I, P: Integer;
  N: string;
begin
  for I := 0 to High(Fontes) do
    if (Fontes[I].Tam = ATam) and (Fontes[I].Peso = APeso) and (Fontes[I].Elo = AElo) then
    begin
      Result := Fontes[I].Alca;
      Exit;
    end;
  Result := CriaFonte(ATam, APeso, AElo, N, P);
  SetLength(Fontes, Length(Fontes) + 1);
  with Fontes[High(Fontes)] do
  begin
    Tam := ATam;
    Peso := APeso;
    Elo := AElo;
    Alca := Result;
  end;
end;

function LargTexto(DC: HDC; const S: string): Integer;
var
  T: TSize;
  W: WideString;
begin
  W := Larga(S);
  T.cx := 0;
  GetTextExtentPoint32W(DC, PWideChar(W), Length(W), T);
  Result := T.cx;
end;

{ Um pedaco sem espacos que nao cabe (caminho de pasta) perde o meio, nao o fim }
function Encurta(DC: HDC; const S: string; AL: Integer): string;
var
  N: Integer;
begin
  Result := S;
  N := Length(S);
  while (N > 4) and (LargTexto(DC, Result) > AL) do
  begin
    Dec(N);
    Result := Copy(S, 1, N div 2) + '...' + Copy(S, Length(S) - (N - N div 2) + 1, MaxInt);
  end;
end;

procedure Quebra(DC: HDC; const S: string; AL: Integer; ALinhas: TStrings);
var
  Resto, Palavra, Atual: string;
  P: Integer;
  FimDeLinha: Boolean;
begin
  ALinhas.Clear;
  Resto := S;
  Atual := '';
  while Resto <> '' do
  begin
    P := 1;
    while (P <= Length(Resto)) and not (Resto[P] in [' ', #13]) do Inc(P);
    Palavra := Copy(Resto, 1, P - 1);
    FimDeLinha := Copy(Resto, P, 1) = #13;
    Delete(Resto, 1, P);
    if FimDeLinha and (Copy(Resto, 1, 1) = #10) then Delete(Resto, 1, 1);
    if LargTexto(DC, Palavra) > AL then Palavra := Encurta(DC, Palavra, AL);
    if Atual = '' then Atual := Palavra
    else if LargTexto(DC, Atual + ' ' + Palavra) <= AL then Atual := Atual + ' ' + Palavra
    else
    begin
      ALinhas.Add(Atual);
      Atual := Palavra;
    end;
    if FimDeLinha then
    begin
      ALinhas.Add(Atual);
      Atual := '';
    end;
  end;
  if (Atual <> '') or (ALinhas.Count = 0) then ALinhas.Add(Atual);
end;

{ Em pixels de layout }
function LarguraDe(const S: string; const AEst: TEstilo): Integer;
var
  Velha: HGDIOBJ;
begin
  Velha := SelectObject(Tela, FonteDe(AEst.Tam, AEst.Peso));
  Result := Ceil(LargTexto(Tela, S) / Escala);
  SelectObject(Tela, Velha);
end;

function CabeEm(const S: string; const AEst: TEstilo; AL: Integer): string;
var
  Velha: HGDIOBJ;
begin
  Velha := SelectObject(Tela, FonteDe(AEst.Tam, AEst.Peso));
  Result := Encurta(Tela, S, Px(AL));
  SelectObject(Tela, Velha);
end;

function LinhasDe(const S: string; const AEst: TEstilo; AL: Integer): Integer;
var
  Velha: HGDIOBJ;
  T: TStringList;
begin
  T := TStringList.Create;
  Velha := SelectObject(Tela, FonteDe(AEst.Tam, AEst.Peso));
  try
    Quebra(Tela, S, Px(AL), T);
    Result := T.Count;
  finally
    SelectObject(Tela, Velha);
    T.Free;
  end;
end;

{ R em pixels reais; cada linha ocupa AEst.Alt e o texto fica no meio dela, como no layout }
procedure Escreve(C: TCanvas; const R: TRect; const S: string; const AEst: TEstilo; AAlin: TAlinha = alnEsq; AElo: Boolean = False);
var
  DC: HDC;
  Velha: HGDIOBJ;
  L: TStringList;
  M: TTextMetric;
  I, X: Integer;
  W: WideString;
begin
  if S = '' then Exit;
  DC := C.Handle;
  L := TStringList.Create;
  Velha := SelectObject(DC, FonteDe(AEst.Tam, AEst.Peso, AElo));
  try
    SetBkMode(DC, TRANSPARENT);
    SetTextColor(DC, ColorToRGB(AEst.Cor));
    GetTextMetrics(DC, M);
    Quebra(DC, S, R.Right - R.Left, L);
    for I := 0 to L.Count - 1 do
    begin
      X := R.Left;
      if AAlin <> alnEsq then
      begin
        X := R.Right - LargTexto(DC, L[I]);
        if AAlin = alnCentro then X := (R.Left + X) div 2;
      end;
      W := Larga(L[I]);
      TextOutW(DC, X, R.Top + Px(I * AEst.Alt) + (Px(AEst.Alt) - M.tmHeight) div 2, PWideChar(W), Length(W));
    end;
  finally
    SelectObject(DC, Velha);
    L.Free;
  end;
end;

{ Texto de uma linha so, centralizado na vertical dentro de R }
procedure EscreveMeio(C: TCanvas; R: TRect; const S: string; const AEst: TEstilo; AAlin: TAlinha);
begin
  R.Top := (R.Top + R.Bottom - Px(AEst.Alt)) div 2;
  Escreve(C, R, S, AEst, AAlin);
end;

function LarguraPilula(const S: string): Integer;
begin
  Result := LarguraDe(S, Est(12, 16, 600, 0)) + 22;
end;

{ Etiqueta de 24 de altura; AX e AY em pixels reais }
procedure DesenhaPilula(C: TCanvas; AX, AY: Integer; const S: string; ACor, AFundo, ABorda: Cardinal);
var
  R: TRect;
begin
  R := Rect(AX, AY, AX + Px(LarguraPilula(S)), AY + Px(24));
  CaixaRedonda(C, R, Px(12), H(AFundo), H(ABorda), Fio);
  EscreveMeio(C, R, S, Est(12, 16, 600, ACor), alnCentro);
end;

procedure AjustaEscala(AForm: TForm);
var
  T: TRect;
  DL, DA: Integer;
begin
  Escala := Screen.PixelsPerInch / 96;
  { Tela pequena com ampliacao alta: reduz ate a janela caber inteira }
  SystemParametersInfo(SPI_GETWORKAREA, 0, @T, 0);
  DL := 2 * GetSystemMetrics(SM_CXFIXEDFRAME) + 16;
  DA := GetSystemMetrics(SM_CYCAPTION) + 2 * GetSystemMetrics(SM_CYFIXEDFRAME) + 16;
  Escala := Min(Escala, Min((T.Right - T.Left - DL) / LARGURA, (T.Bottom - T.Top - DA) / ALTURA));
  AForm.ClientWidth := Px(LARGURA);
  AForm.ClientHeight := Px(ALTURA);
end;

{ ------------------------------------------------------------------ TItem }

function TItem.Area: TRect;
begin
  Result := Rect(Px(X), Px(Y), Px(X + L), Px(Y + A));
end;

procedure TItem.Atualiza;
var
  R: TRect;
begin
  if not FPagina.HandleAllocated then Exit;
  R := Area;
  InflateRect(R, 2, 2);
  InvalidateRect(FPagina.Handle, @R, False);
end;

procedure TItem.Muda(const ATexto: string);
begin
  if S = ATexto then Exit;
  Atualiza;
  S := ATexto;
  if Tipo = tiTexto then A := LinhasDe(S, Est, L) * Est.Alt;
  Atualiza;
end;

procedure TItem.Mostra(AVisivel: Boolean);
begin
  if Visivel = AVisivel then Exit;
  Visivel := AVisivel;
  Atualiza;
end;

procedure TItem.Desenha(C: TCanvas);
var
  R: TRect;
begin
  if not Visivel then Exit;
  R := Area;
  case Tipo of
    tiTexto: Escreve(C, R, S, Est, Alin);
    tiTraco: DesenhaTraco(C, R, S, Cor, Esp);
    tiCaixa: CaixaRedonda(C, R, Px(Raio), Cor, Borda, Fio);
    tiGiro: DesenhaGiro(C, R);
    tiRisco:
      begin
        R.Bottom := R.Top + Fio;
        C.Brush.Color := Cor;
        C.FillRect(R);
      end;
    tiBarra:
      begin
        CaixaRedonda(C, R, Px(5), H($E2E8F0), clNone, 0);
        if Valor > 0 then
        begin
          { Nunca mais estreita que a propria altura, para a ponta continuar redonda }
          R.Right := R.Left + Max(R.Bottom - R.Top, MulDiv(R.Right - R.Left, Min(1000, Valor), 1000));
          CaixaRedonda(C, R, Px(5), H($2563EB), clNone, 0);
        end;
      end;
  end;
end;

{ ------------------------------------------------------------------ TPagina }

constructor TPagina.Create(ADono: TComponent);
begin
  inherited Create(ADono);
  FItens := TList.Create;
  FCor := clWhite;
  DoubleBuffered := True;
  Limpa;
end;

destructor TPagina.Destroy;
begin
  DestroyComponents;
  while FItens.Count > 0 do
  begin
    TItem(FItens.Last).Free;
    FItens.Delete(FItens.Count - 1);
  end;
  FItens.Free;
  inherited;
end;

procedure TPagina.Limpa;
begin
  while ControlCount > 0 do Controls[0].Free;
  while FItens.Count > 0 do
  begin
    TItem(FItens.Last).Free;
    FItens.Delete(FItens.Count - 1);
  end;
  Y := 28;
  Vao := 20;
  LC := LARGURA - LATERAL - 2 * MARGEM;
  Invalidate;
end;

procedure TPagina.WMEraseBkgnd(var M: TWMEraseBkgnd);
begin
  M.Result := 1;
end;

procedure TPagina.Paint;
var
  I: Integer;
begin
  Canvas.Brush.Color := FCor;
  Canvas.FillRect(ClientRect);
  for I := 0 to FItens.Count - 1 do TItem(FItens[I]).Desenha(Canvas);
end;

procedure TPagina.Bloco;
begin
  if Y > 28 then Inc(Y, Vao);
end;

function NovoItem(P: TPagina; ATipo: TTipoItem; AX, AY, AL, AA: Integer): TItem;
begin
  Result := TItem.Create;
  Result.FPagina := P;
  Result.Tipo := ATipo;
  Result.X := AX;
  Result.Y := AY;
  Result.L := AL;
  Result.A := AA;
  Result.Visivel := True;
  P.FItens.Add(Result);
  { A pagina pode ja estar na tela: sem isto, so apareceria o que coubesse na area que mudou antes }
  Result.Atualiza;
end;

function TPagina.Texto(AX, AY, AL: Integer; const ATexto: string; const AEst: TEstilo; AAlin: TAlinha): TItem;
begin
  Result := NovoItem(Self, tiTexto, AX, AY, AL, LinhasDe(ATexto, AEst, AL) * AEst.Alt);
  Result.S := ATexto;
  Result.Est := AEst;
  Result.Alin := AAlin;
end;

function TPagina.Traco(AX, AY, ATam: Integer; const ATracos: string; ACor: TColor; AEsp: Single): TItem;
begin
  Result := NovoItem(Self, tiTraco, AX, AY, ATam, ATam);
  Result.S := ATracos;
  Result.Cor := ACor;
  Result.Esp := AEsp;
end;

function TPagina.Caixa(AX, AY, AL, AA, ARaio: Integer; AFundo, ABorda: TColor): TItem;
begin
  Result := NovoItem(Self, tiCaixa, AX, AY, AL, AA);
  Result.Raio := ARaio;
  Result.Cor := AFundo;
  Result.Borda := ABorda;
end;

function TPagina.Risco(AX, AY, AL: Integer): TItem;
begin
  Result := NovoItem(Self, tiRisco, AX, AY, AL, 1);
  Result.Cor := H($E2E8F0);
end;

{ ADir e o lado direito; devolve a largura }
function TPagina.Pilula(ADir, AY: Integer; const ATexto: string; ACor, AFundo, ABorda: Cardinal): Integer;
begin
  Result := LarguraPilula(ATexto);
  Caixa(ADir - Result, AY, Result, 24, 12, H(AFundo), H(ABorda));
  Texto(ADir - Result, AY + 4, Result, ATexto, Est(12, 16, 600, ACor), alnCentro);
end;

function TPagina.Paragrafo(const ATexto: string; const AEst: TEstilo): TItem;
begin
  Result := Texto(MARGEM, Y, LC, ATexto, AEst);
  Inc(Y, Result.A);
end;

procedure TPagina.Topo(const ATitulo, ATexto: string);
begin
  Bloco;
  Paragrafo(ATitulo, Est(22, 28, 700, $0F172A));
  Inc(Y, 6);
  if ATexto <> '' then Paragrafo(ATexto, Est(14, 21, 400, $64748B));
end;

procedure TPagina.Fim(const ATitulo, ATexto: string);
var
  T: TItem;
  A: Integer;
begin
  Bloco;
  A := 28 + 4 + 21 * LinhasDe(ATexto, Est(14, 21, 400, 0), LC - 64);
  Caixa(MARGEM, Y + (A - 48) div 2, 48, 48, 24, H($ECFDF5), H($A7F3D0));
  Traco(MARGEM + 12, Y + (A - 48) div 2 + 12, 24, T_CHECK, H($047857), 2.6);
  T := Texto(MARGEM + 64, Y, LC - 64, ATitulo, Est(22, 28, 700, $0F172A));
  Texto(MARGEM + 64, Y + T.A + 4, LC - 64, ATexto, Est(14, 21, 400, $475569));
  Inc(Y, A);
end;

procedure TPagina.Linha(const AIcone: string; ACor: Cardinal; const A, B: string; ACorB: Cardinal; AUltima: Boolean);
begin
  if AIcone = '' then Giro(MARGEM, Y + 13, 18)
  else Traco(MARGEM, Y + 13, 18, AIcone, H(ACor), 2.4);
  Texto(MARGEM + 30, Y + 12, LC - 30, A, Est(14, 20, 500, $0F172A));
  Texto(MARGEM + 250, Y + 12, LC - 250, B, Est(13, 20, 400, ACorB), alnDir);
  Inc(Y, 44);
  if not AUltima then
  begin
    Risco(MARGEM, Y, LC);
    Inc(Y);
  end;
end;

procedure TPagina.Par(ALargA: Integer; const A, B: string; AUltima: Boolean);
var
  T: TItem;
begin
  Texto(MARGEM, Y + 9, ALargA, A, Est(13, 20, 400, $64748B));
  T := Texto(MARGEM + ALargA + 14, Y + 9, LC - ALargA - 14, B, Est(14, 20, 500, $0F172A));
  Inc(Y, 18 + T.A);
  if not AUltima then
  begin
    Risco(MARGEM, Y, LC);
    Inc(Y);
  end;
end;

{ Devolve a posicao do primeiro item criado, para quem precisa esconder a nota }
function TPagina.Nota(const ATexto: string; AErro: Boolean): Integer;
var
  E: TEstilo;
  A: Integer;
begin
  Result := FItens.Count;
  E := Est(13, 19, 400, $334155);
  if AErro then E.Cor := H($B91C1C);
  A := 26 + 19 * LinhasDe(ATexto, E, LC - 58);
  if AErro then
  begin
    Caixa(MARGEM, Y, LC, A, 8, H($FEF2F2), H($FECACA));
    Traco(MARGEM + 15, Y + 13, 18, T_ALERTA, H($B91C1C));
  end
  else
  begin
    Caixa(MARGEM, Y, LC, A, 8, H($F8FAFC), H($E2E8F0));
    Traco(MARGEM + 15, Y + 13, 18, T_INFO, H($2563EB));
  end;
  Texto(MARGEM + 43, Y + 13, LC - 58, ATexto, E);
  Inc(Y, A);
end;

function TPagina.Giro(AX, AY, ATam: Integer): TItem;
begin
  Result := NovoItem(Self, tiGiro, AX, AY, ATam, ATam);
end;

procedure TPagina.Faixa(AIni, AFim: Integer; AVisivel: Boolean);
var
  I: Integer;
begin
  for I := AIni to AFim do TItem(FItens[I]).Mostra(AVisivel);
end;

procedure TPagina.Corta(AIni: Integer);
begin
  while FItens.Count > AIni do
  begin
    TItem(FItens.Last).Atualiza;
    TItem(FItens.Last).Free;
    FItens.Delete(FItens.Count - 1);
  end;
end;

procedure TPagina.Gira;
var
  I: Integer;
begin
  AnguloGiro := (AnguloGiro + 20) mod 360;
  for I := 0 to FItens.Count - 1 do
    if (TItem(FItens[I]).Tipo = tiGiro) and TItem(FItens[I]).Visivel then TItem(FItens[I]).Atualiza;
end;

function TPagina.Qtd: Integer;
begin
  Result := FItens.Count;
end;

{ Cartao que so informa, com a situacao a direita }
procedure TPagina.Aviso(const ATitulo, ATexto, APilula: string);
begin
  Caixa(MARGEM, Y, LC, 67, 8, clWhite, H($CBD5E1));
  Texto(MARGEM + 15, Y + 14, LC - 130, ATitulo, Est(14, 20, 600, $0F172A));
  Texto(MARGEM + 15, Y + 35, LC - 130, ATexto, Est(13, 18, 400, $475569));
  Pilula(MARGEM + LC - 15, Y + 21, APilula, $B45309, $FFFBEB, $FDE68A);
  Inc(Y, 67);
end;

{ ------------------------------------------------------------------ TLateral }

constructor TLateral.Create(ADono: TComponent);
begin
  inherited Create(ADono);
  FEtapas := TStringList.Create;
  DoubleBuffered := True;
end;

destructor TLateral.Destroy;
begin
  FEtapas.Free;
  inherited;
end;

procedure TLateral.WMEraseBkgnd(var M: TWMEraseBkgnd);
begin
  M.Result := 1;
end;

procedure TLateral.Mostra(const AEtapas: array of string; AAtual: Integer);
var
  I: Integer;
begin
  FEtapas.Clear;
  for I := 0 to High(AEtapas) do FEtapas.Add(AEtapas[I]);
  FAtual := AAtual;
  Invalidate;
end;

procedure TLateral.Paint;
var
  G, B: Pointer;
  F: TRetF;
  I, Y, CY: Integer;
  T, N: TEstilo;

  procedure Centro(AY, AL: Integer; const S: string; const E: TEstilo);
  begin
    Escreve(Canvas, Rect(Px((LATERAL - AL) div 2), Px(AY), Px((LATERAL + AL) div 2), Px(AY + E.Alt)), S, E, alnCentro);
  end;

begin
  F.X := 0; F.Y := -1; F.L := Width; F.A := Height + 2;
  G := Graf(Canvas);
  GdipCreateLineBrushFromRect(F, Argb(H($0F172A)), Argb(H($1E3A8A)), 1, 3, B);
  GdipFillRectangle(G, B, 0, 0, Width, Height);
  GdipDeleteBrush(B);
  GdipDeleteGraphics(G);
  Circulo(Canvas, Px(225), Px(41), Px(75), H($60A5FA), clNone, 0, 20);
  Circulo(Canvas, Px(27), Px(ALTURA - 23), Px(85), H($93C5FD), clNone, 0, 23);

  CaixaRedonda(Canvas, Rect(Px(85), Px(26), Px(163), Px(104)), Px(16), clWhite, H($93C5FD), Fio);
  DesenhaLogo(Canvas, Px(124), Px(65), Px(66), Px(64));
  Centro(118, LATERAL, 'LETRAS UTILITY', Est(18, 24, 700, $FFFFFF));
  Centro(144, LATERAL, 'Instalador da vers'#227'o ' + FVersao, Est(13, 18, 400, $BFDBFE));

  Y := 188;
  for I := 0 to FEtapas.Count - 1 do
  begin
    CY := Px(Y + 12);
    T := Est(13, 18, 400, $B4C2DF);
    if I < FAtual then
    begin
      T := Est(13, 18, 400, $BFDBFE);
      Circulo(Canvas, Px(38), CY, Px(12), H($93C5FD), clNone, 0, 41);
      Circulo(Canvas, Px(38), CY, Px(12), clNone, H($93C5FD), Fio);
      DesenhaTraco(Canvas, Rect(Px(38) - Px(13) div 2, CY - Px(13) div 2, Px(38) + Px(13) - Px(13) div 2, CY + Px(13) - Px(13) div 2), T_CHECK, H($BFDBFE), 3);
    end
    else
    begin
      if I = FAtual then
      begin
        T := Est(13, 18, 600, $FFFFFF);
        Circulo(Canvas, Px(38), CY, Px(12), H($2563EB), H($60A5FA), Fio);
      end
      else Circulo(Canvas, Px(38), CY, Px(12), clNone, H($6B84BC), Fio);
      N := Est(12, 16, 600, 0);
      N.Cor := T.Cor;
      EscreveMeio(Canvas, Rect(Px(26), Px(Y), Px(50), Px(Y + 24)), IntToStr(I + 1), N, alnCentro);
    end;
    EscreveMeio(Canvas, Rect(Px(61), Px(Y), Px(LATERAL - 10), Px(Y + 24)), FEtapas[I], T, alnEsq);
    Inc(Y, 37);
  end;
  Escreve(Canvas, Rect(Px(26), Px(ALTURA - 54), Px(LATERAL - 26), Px(ALTURA - 20)),
    'Igreja Evang'#233'lica Tabern'#225'culo Crist'#227'o - Somente Crer', Est(12, 17, 400, $CBD5E1), alnCentro);
end;

{ ------------------------------------------------------------------ TInstControle }

procedure TInstControle.Monta(ADono: TWinControl; AX, AY, AL, AA: Integer; const ATexto: string; AAoClicar: TNotifyEvent);
begin
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  TabStop := True;
  FFundo := clWhite;
  FAoClicar := AAoClicar;
  Poe(AX, AY, AL, AA);
  Parent := ADono;
  Caption := ATexto;
end;

procedure TInstControle.Poe(AX, AY, AL, AA: Integer);
begin
  SetBounds(Px(AX) - Px(ANEL), Px(AY) - Px(ANEL), Px(AX + AL) - Px(AX) + 2 * Px(ANEL), Px(AY + AA) - Px(AY) + 2 * Px(ANEL));
end;

function TInstControle.Face: TRect;
begin
  Result := ClientRect;
  InflateRect(Result, -Px(ANEL), -Px(ANEL));
end;

function TInstControle.AreaFoco: TRect;
begin
  Result := Face;
end;

function TInstControle.RaioFoco: Integer;
begin
  Result := 8;
end;

function TInstControle.MostraFoco: Boolean;
begin
  Result := Focused and UsaTeclado;
end;

procedure TInstControle.Paint;
var
  R: TRect;
begin
  Canvas.Brush.Color := FFundo;
  Canvas.FillRect(ClientRect);
  if MostraFoco then
  begin
    R := AreaFoco;
    InflateRect(R, Px(ANEL), Px(ANEL));
    CaixaRedonda(Canvas, R, Px(RaioFoco + ANEL), clNone, H($93C5FD), 3 * Escala);
  end;
  Desenha(Canvas, Face);
end;

procedure TInstControle.Aciona;
begin
  if Enabled and Assigned(FAoClicar) then FAoClicar(Self);
end;

procedure TInstControle.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if (Key = VK_SPACE) or ((Key = VK_RETURN) and ((Self is TInstBotao) or (Self is TInstElo))) then
  begin
    Key := 0;
    Aciona;
  end;
end;

procedure TInstControle.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if Button <> mbLeft then Exit;
  if CanFocus then SetFocus;
  FAperta := True;
  Invalidate;
end;

procedure TInstControle.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Vale: Boolean;
begin
  inherited;
  if Button <> mbLeft then Exit;
  Vale := FAperta and PtInRect(Face, Point(X, Y));
  FAperta := False;
  Invalidate;
  if Vale then Aciona;
end;

procedure TInstControle.CMMouseEnter(var M: TMessage);
begin
  inherited;
  FSobre := True;
  Invalidate;
end;

procedure TInstControle.CMMouseLeave(var M: TMessage);
begin
  inherited;
  FSobre := False;
  Invalidate;
end;

procedure TInstControle.CMTextChanged(var M: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TInstControle.CMEnabledChanged(var M: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TInstControle.CMFocusChanged(var M: TCMFocusChanged);
begin
  inherited;
  Invalidate;
end;

procedure TInstControle.WMEraseBkgnd(var M: TWMEraseBkgnd);
begin
  M.Result := 1;
end;

procedure TInstControle.WMGetDlgCode(var M: TWMGetDlgCode);
begin
  M.Result := DLGC_WANTARROWS;
end;

{ ------------------------------------------------------------------ TInstBotao }

constructor TInstBotao.Cria(ADono: TWinControl; AX, AY, AL: Integer; const ATexto: string; APrimario: Boolean; AAoClicar: TNotifyEvent);
begin
  inherited Create(ADono);
  FPrimario := APrimario;
  Monta(ADono, AX, AY, AL, 40, ATexto, AAoClicar);
end;

function TInstBotao.LarguraIdeal: Integer;
begin
  Result := Max(108, LarguraDe(Caption, Est(14, 20, 600, 0)) + 42);
end;

procedure TInstBotao.Desenha(C: TCanvas; const R: TRect);
var
  T: Cardinal;
begin
  if not Enabled then
  begin
    CaixaRedonda(C, R, Px(8), H($F1F5F9), H($E2E8F0), Fio);
    T := $64748B;
  end
  else if FPrimario then
  begin
    if FAperta then CaixaRedonda(C, R, Px(8), H($1D4ED8), H($1E40AF), Fio)
    else if FSobre then CaixaRedonda(C, R, Px(8), H($2563EB), H($1D4ED8), Fio, H($1D4ED8))
    else CaixaRedonda(C, R, Px(8), H($3B82F6), H($1D4ED8), Fio, H($2563EB));
    T := $FFFFFF;
  end
  else
  begin
    if FAperta then CaixaRedonda(C, R, Px(8), H($E2E8F0), H($94A3B8), Fio)
    else if FSobre then CaixaRedonda(C, R, Px(8), H($F1F5F9), H($94A3B8), Fio)
    else CaixaRedonda(C, R, Px(8), clWhite, H($CBD5E1), Fio);
    T := $334155;
  end;
  EscreveMeio(C, R, Caption, Est(14, 20, 600, T), alnCentro);
end;

{ ------------------------------------------------------------------ TInstElo }

constructor TInstElo.Cria(ADono: TWinControl; AX, AY: Integer; const ATexto: string; AAoClicar: TNotifyEvent; ADireita: Boolean);
var
  L: Integer;
begin
  inherited Create(ADono);
  L := LarguraDe(ATexto, Est(13, 18, 400, 0)) + 1;
  if ADireita then Dec(AX, L);
  Monta(ADono, AX, AY, L, 18, ATexto, AAoClicar);
  Cursor := crHandPoint;
end;

function TInstElo.RaioFoco: Integer;
begin
  Result := 2;
end;

procedure TInstElo.Desenha(C: TCanvas; const R: TRect);
begin
  if FSobre then Escreve(C, R, Caption, Est(13, 18, 400, $1E3A8A), alnEsq, True)
  else Escreve(C, R, Caption, Est(13, 18, 400, $1D4ED8), alnEsq, True);
end;

{ ------------------------------------------------------------------ TInstOpcao }

constructor TInstOpcao.Cria(APagina: TPagina; const ATitulo, ADescr, APilula: string; AMarcado: Boolean; AAoClicar: TNotifyEvent);
var
  A: Integer;
begin
  inherited Create(APagina);
  FDescr := ADescr;
  FPilula := APilula;
  A := 56 + 19 * LinhasDe(ADescr, Est(13, 19, 400, 0), APagina.LC - 64);
  Monta(APagina, MARGEM, APagina.Y, APagina.LC, A, ATitulo, AAoClicar);
  FMarcado := AMarcado;
  TabStop := AMarcado;
  Cursor := crHandPoint;
  Inc(APagina.Y, A);
end;

procedure TInstOpcao.SetMarcado(AValor: Boolean);
begin
  if FMarcado = AValor then Exit;
  FMarcado := AValor;
  TabStop := AValor;
  Invalidate;
end;

procedure TInstOpcao.Aciona;
var
  I: Integer;
begin
  if not Enabled then Exit;
  for I := 0 to Parent.ControlCount - 1 do
    if (Parent.Controls[I] is TInstOpcao) and (TInstOpcao(Parent.Controls[I]).Grupo = Grupo) then
      TInstOpcao(Parent.Controls[I]).Marcado := Parent.Controls[I] = Self;
  inherited;
end;

{ Setas do teclado trocam a escolha, como nos botoes de opcao do Windows }
procedure TInstOpcao.Vizinho(APasso: Integer);
var
  L: TList;
  I: Integer;
  V: TInstOpcao;
begin
  L := TList.Create;
  try
    for I := 0 to Parent.ControlCount - 1 do
      if (Parent.Controls[I] is TInstOpcao) and (TInstOpcao(Parent.Controls[I]).Grupo = Grupo) and Parent.Controls[I].Enabled then
        L.Add(Parent.Controls[I]);
    V := L[(L.IndexOf(Self) + APasso + L.Count) mod L.Count];
  finally
    L.Free;
  end;
  if V = Self then Exit;
  V.Aciona;
  V.SetFocus;
end;

procedure TInstOpcao.KeyDown(var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_UP, VK_LEFT: Vizinho(-1);
    VK_DOWN, VK_RIGHT: Vizinho(1);
  end;
  inherited;
end;

function TInstOpcao.CorTitulo: TColor;
begin
  if not Enabled then Result := H($64748B)
  else if FMarcado then Result := H($1E3A8A)
  else Result := H($0F172A);
end;

procedure TInstOpcao.DesenhaFundo(C: TCanvas; const R: TRect; AXRadio, AYRadio: Integer);
var
  X, Y: Single;
begin
  if not Enabled then CaixaRedonda(C, R, Px(8), H($F8FAFC), H($E2E8F0), Fio)
  else if FMarcado then CaixaRedonda(C, R, Px(8), H($EFF6FF), H($2563EB), Fio)
  else if FSobre then CaixaRedonda(C, R, Px(8), clWhite, H($94A3B8), Fio)
  else CaixaRedonda(C, R, Px(8), clWhite, H($CBD5E1), Fio);
  X := R.Left + Px(AXRadio);
  Y := R.Top + Px(AYRadio);
  if FMarcado then
  begin
    Circulo(C, X, Y, Px(9), clWhite, H($2563EB), 1.6 * Escala);
    Circulo(C, X, Y, 5 * Escala, H($2563EB), clNone, 0);
  end
  else Circulo(C, X, Y, Px(9), clWhite, H($64748B), Fio);
end;

procedure TInstOpcao.Desenha(C: TCanvas; const R: TRect);
var
  X: Integer;
  T: TEstilo;
begin
  DesenhaFundo(C, R, 26, 26);
  X := R.Left + Px(47);
  T := Est(15, 20, 600, 0);
  T.Cor := CorTitulo;
  Escreve(C, Rect(X, R.Top + Px(16), R.Right, R.Top + Px(36)), Caption, T);
  if FPilula <> '' then
    DesenhaPilula(C, X + Px(LarguraDe(Caption, T) + 10), R.Top + Px(14), FPilula, $047857, $ECFDF5, $A7F3D0);
  Escreve(C, Rect(X, R.Top + Px(40), R.Right - Px(17), R.Bottom), FDescr, Est(13, 19, 400, $475569));
end;

{ ------------------------------------------------------------------ TInstMonitor }

constructor TInstMonitor.CriaMonitor(APagina: TPagina; AX, AY, AL, ANumero: Integer; const ADescr: string; AMarcado: Boolean; AAoClicar: TNotifyEvent);
begin
  inherited Create(APagina);
  FDescr := ADescr;
  FMarcado := AMarcado;
  Grupo := 1;
  Tag := ANumero;
  Monta(APagina, AX, AY, AL, 62, 'Monitor ' + IntToStr(ANumero), AAoClicar);
  TabStop := AMarcado;
  Cursor := crHandPoint;
end;

procedure TInstMonitor.Desenha(C: TCanvas; const R: TRect);
var
  M: TRect;
  T: TEstilo;
  X: Integer;
begin
  DesenhaFundo(C, R, 24, 31);
  X := R.Left + Px(45);
  { No cartao estreito, de tres por linha, nao cabe o desenho do monitor }
  if R.Right - R.Left >= Px(200) then
  begin
    M := Rect(X, R.Top + Px(13), X + Px(58), R.Top + Px(49));
    CaixaRedonda(C, M, Px(4), clWhite, CorTitulo, Px(2));
    T := Est(17, 22, 700, 0);
    T.Cor := CorTitulo;
    EscreveMeio(C, M, IntToStr(Tag), T, alnCentro);
    Inc(X, Px(70));
  end;
  T := Est(14, 19, 600, 0);
  T.Cor := CorTitulo;
  Escreve(C, Rect(X, R.Top + Px(12), R.Right - Px(4), R.Bottom), Caption, T);
  Escreve(C, Rect(X, R.Top + Px(32), R.Right - Px(4), R.Bottom), FDescr, Est(12, 17, 400, $475569));
end;

{ ------------------------------------------------------------------ TInstCaixa }

procedure DesenhaMarca(C: TCanvas; const R: TRect; AMarcado, ASobre: Boolean);
var
  M: TRect;
begin
  if AMarcado then
  begin
    CaixaRedonda(C, R, Px(3), H($2563EB), clNone, 0);
    M := R;
    InflateRect(M, -Px(2), -Px(2));
    DesenhaTraco(C, M, T_CHECK, clWhite, 3.4);
  end
  else if ASobre then CaixaRedonda(C, R, Px(3), clWhite, H($334155), Fio)
  else CaixaRedonda(C, R, Px(3), clWhite, H($64748B), Fio);
end;

constructor TInstCaixa.Cria(ADono: TWinControl; AX, AY, ATam: Integer; const ATexto: string; AMarcado: Boolean; AAoClicar: TNotifyEvent);
begin
  inherited Create(ADono);
  FTam := ATam;
  FMarcado := AMarcado;
  Monta(ADono, AX, AY, ATam + 10 + LarguraDe(ATexto, Est(14, 20, 400, 0)) + 2, 20, ATexto, AAoClicar);
  Cursor := crHandPoint;
end;

procedure TInstCaixa.SetMarcado(AValor: Boolean);
begin
  if FMarcado = AValor then Exit;
  FMarcado := AValor;
  Invalidate;
end;

procedure TInstCaixa.Aciona;
begin
  if not Enabled then Exit;
  Marcado := not Marcado;
  inherited;
end;

function TInstCaixa.AreaFoco: TRect;
begin
  Result := Face;
  Inc(Result.Top, (Px(20) - Px(FTam)) div 2);
  Result.Right := Result.Left + Px(FTam);
  Result.Bottom := Result.Top + Px(FTam);
end;

function TInstCaixa.RaioFoco: Integer;
begin
  Result := 3;
end;

procedure TInstCaixa.Desenha(C: TCanvas; const R: TRect);
var
  T: TEstilo;
begin
  DesenhaMarca(C, AreaFoco, FMarcado, FSobre);
  if FTam = 17 then T := Est(13, 20, 400, $334155) else T := Est(14, 20, 400, $334155);
  Escreve(C, Rect(R.Left + Px(FTam + 10), R.Top, R.Right + Px(8), R.Bottom), Caption, T);
end;

{ ------------------------------------------------------------------ TInstExtra }

constructor TInstExtra.CriaExtra(APagina: TPagina; const ATitulo, ADescr: string; AJaTem, AMarcado: Boolean; AAoClicar: TNotifyEvent);
begin
  inherited Create(APagina);
  FTam := 18;
  FDescr := ADescr;
  FJaTem := AJaTem;
  FMarcado := AMarcado;
  Monta(APagina, MARGEM, APagina.Y, APagina.LC, 63, ATitulo, AAoClicar);
  Enabled := not AJaTem;
  TabStop := not AJaTem;
  if not AJaTem then Cursor := crHandPoint;
  Inc(APagina.Y, 63);
end;

function TInstExtra.AreaFoco: TRect;
begin
  Result := Face;
  Inc(Result.Left, Px(15));
  Result.Top := (Result.Top + Result.Bottom - Px(18)) div 2;
  Result.Right := Result.Left + Px(18);
  Result.Bottom := Result.Top + Px(18);
end;

procedure TInstExtra.Desenha(C: TCanvas; const R: TRect);
const
  TEXTOS: array[0..2] of string = ('J'#225' instalado', 'Ser'#225' instalado', 'N'#227'o instalar');
  CORES: array[0..2, 0..2] of Cardinal = (($047857, $ECFDF5, $A7F3D0), ($1D4ED8, $EFF6FF, $BFDBFE), ($475569, $F1F5F9, $E2E8F0));
var
  X, I: Integer;
begin
  if FSobre and not FJaTem then CaixaRedonda(C, R, Px(8), clWhite, H($94A3B8), Fio)
  else CaixaRedonda(C, R, Px(8), clWhite, H($CBD5E1), Fio);
  if FJaTem then
  begin
    I := 0;
    DesenhaTraco(C, AreaFoco, T_CHECK, H($047857), 2.6);
  end
  else
  begin
    if FMarcado then I := 1 else I := 2;
    DesenhaMarca(C, AreaFoco, FMarcado, FSobre);
  end;
  X := R.Left + Px(46);
  Escreve(C, Rect(X, R.Top + Px(12), R.Right, R.Bottom), Caption, Est(14, 20, 600, $0F172A));
  Escreve(C, Rect(X, R.Top + Px(33), R.Right, R.Bottom), FDescr, Est(13, 18, 400, $475569));
  DesenhaPilula(C, R.Right - Px(15) - Px(LarguraPilula(TEXTOS[I])), (R.Top + R.Bottom - Px(24)) div 2, TEXTOS[I], CORES[I, 0], CORES[I, 1], CORES[I, 2]);
end;

{ ------------------------------------------------------------------ TInstChave }

constructor TInstChave.CriaChave(APagina: TPagina; const ATitulo, ADescr: string; AMarcado, AUltima: Boolean; AAoClicar: TNotifyEvent);
begin
  inherited Create(APagina);
  FDescr := ADescr;
  FUltima := AUltima;
  FMarcado := AMarcado;
  Monta(APagina, MARGEM, APagina.Y, APagina.LC, 64, ATitulo, AAoClicar);
  Cursor := crHandPoint;
  Inc(APagina.Y, 64);
end;

function TInstChave.AreaFoco: TRect;
begin
  Result := Face;
  Result.Left := Result.Right - Px(44);
  Inc(Result.Top, Px(20));
  Result.Bottom := Result.Top + Px(24);
end;

function TInstChave.RaioFoco: Integer;
begin
  Result := 12;
end;

procedure TInstChave.Desenha(C: TCanvas; const R: TRect);
var
  T, L: TRect;
  X: Single;
begin
  Escreve(C, Rect(R.Left, R.Top + Px(11), R.Right - Px(60), R.Bottom), Caption, Est(14, 20, 600, $0F172A));
  Escreve(C, Rect(R.Left, R.Top + Px(33), R.Right - Px(60), R.Bottom), FDescr, Est(13, 19, 400, $475569));
  T := AreaFoco;
  if FMarcado then
  begin
    CaixaRedonda(C, T, Px(12), H($2563EB), H($1D4ED8), Fio);
    X := T.Right - Px(12);
  end
  else
  begin
    CaixaRedonda(C, T, Px(12), H($94A3B8), H($64748B), Fio);
    X := T.Left + Px(12);
  end;
  Circulo(C, X, (T.Top + T.Bottom) / 2, 9 * Escala, clWhite, clNone, 0);
  if FUltima then Exit;
  L := Rect(R.Left, R.Bottom - Fio, R.Right, R.Bottom);
  C.Brush.Color := H($E2E8F0);
  C.FillRect(L);
end;

{ ------------------------------------------------------------------ TInstCampo }

type
  TEditInst = class(TEdit)
  private
    FDica: string;
    FQuadro: TInstCampo;
    procedure WMSetFocus(var M: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var M: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure CreateWnd; override;
  end;

procedure TEditInst.CreateWnd;
const
  EM_SETCUEBANNER = $1501;
begin
  inherited;
  if FDica <> '' then SendMessageW(Handle, EM_SETCUEBANNER, 1, Integer(PWideChar(Larga(FDica))));
end;

procedure TEditInst.WMSetFocus(var M: TWMSetFocus);
begin
  inherited;
  FQuadro.Invalidate;
end;

procedure TEditInst.WMKillFocus(var M: TWMKillFocus);
begin
  inherited;
  FQuadro.Invalidate;
end;

constructor TInstCampo.Cria(ADono: TWinControl; AX, AY, AL: Integer; const ARotulo, ATexto, ADica: string; AAoMudar: TNotifyEvent);
var
  Nome: string;
  Peso, A: Integer;
  E: TEditInst;
begin
  inherited Create(ADono);
  Monta(ADono, AX, AY, AL, 40, ARotulo, nil);
  TabStop := False;
  E := TEditInst.Create(Self);
  FEdit := E;
  E.FQuadro := Self;
  E.FDica := ADica;
  E.AutoSize := False;
  E.BorderStyle := bsNone;
  DeleteObject(CriaFonte(14, 400, False, Nome, Peso));
  E.Font.Name := Nome;
  E.Font.Height := -Px(14);
  E.Font.Color := H($0F172A);
  A := Px(20);
  E.SetBounds(Px(ANEL) + Px(13), (Height - A) div 2, Width - 2 * (Px(ANEL) + Px(13)), A);
  E.Parent := Self;
  E.Text := ATexto;
  FUltimo := ATexto;
  E.OnChange := EditMudou;
  E.OnKeyPress := EditTecla;
  FAoMudar := AAoMudar;
end;

function TInstCampo.GetTexto: string;
begin
  Result := FEdit.Text;
end;

procedure TInstCampo.SetTexto(const AValor: string);
begin
  FEdit.Text := AValor;
end;

procedure TInstCampo.SetOculto(AValor: Boolean);
begin
  if AValor then FEdit.PasswordChar := '*' else FEdit.PasswordChar := #0;
end;

procedure TInstCampo.EditMudou(Sender: TObject);
begin
  { O Windows tambem avisa quando recria o campo, sem ninguem ter digitado }
  if FEdit.Text = FUltimo then Exit;
  FUltimo := FEdit.Text;
  if Assigned(FAoMudar) then FAoMudar(Self);
end;

{ Enter e Esc sao da janela; sem isto o Windows apita }
procedure TInstCampo.EditTecla(Sender: TObject; var Key: Char);
begin
  if (Key = #13) or (Key = #27) then Key := #0;
end;

function TInstCampo.MostraFoco: Boolean;
begin
  Result := FEdit.Focused;
end;

procedure TInstCampo.Desenha(C: TCanvas; const R: TRect);
begin
  if FEdit.Focused then CaixaRedonda(C, R, Px(8), clWhite, H($2563EB), Fio)
  else if FSobre then CaixaRedonda(C, R, Px(8), clWhite, H($64748B), Fio)
  else CaixaRedonda(C, R, Px(8), clWhite, H($94A3B8), Fio);
end;

procedure TInstCampo.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Foca;
end;

procedure TInstCampo.Foca;
begin
  if FEdit.CanFocus then FEdit.SetFocus;
end;

{ ------------------------------------------------------------------ Pergunta }

type
  TFormPergunta = class(TForm)
  private
    procedure Sim(Sender: TObject);
    procedure Nao(Sender: TObject);
    procedure Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
  protected
    procedure CreateParams(var P: TCreateParams); override;
  end;

{ Presa a janela do instalador, para nunca ficar escondida atras dela }
procedure TFormPergunta.CreateParams(var P: TCreateParams);
begin
  inherited;
  P.WndParent := TForm(Owner).Handle;
end;

procedure TFormPergunta.Sim(Sender: TObject);
begin
  ModalResult := mrYes;
end;

procedure TFormPergunta.Nao(Sender: TObject);
begin
  ModalResult := mrNo;
end;

procedure TFormPergunta.Tecla(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then ModalResult := mrNo;
end;

function Pergunta(ADono: TForm; const ATitulo, ATexto, ASim, ANao: string): Boolean;
var
  F: TFormPergunta;
  P, B: TPagina;
  BS, BN: TInstBotao;
  A, X: Integer;
begin
  F := TFormPergunta.CreateNew(ADono);
  try
    F.BorderStyle := bsDialog;
    F.Caption := ADono.Caption;
    F.Position := poOwnerFormCenter;
    F.KeyPreview := True;
    F.OnKeyDown := F.Tecla;
    P := TPagina.Create(F);
    P.Parent := F;
    P.LC := 400;
    P.Y := 24;
    P.Paragrafo(ATitulo, Est(17, 24, 700, $0F172A));
    Inc(P.Y, 6);
    P.Paragrafo(ATexto, Est(14, 21, 400, $475569));
    A := P.Y + 24;
    F.ClientWidth := Px(472);
    F.ClientHeight := Px(A + RODAPE);
    P.SetBounds(0, 0, F.ClientWidth, Px(A));
    B := TPagina.Create(F);
    B.Parent := F;
    B.Cor := H($F8FAFC);
    B.Risco(0, 0, 472);
    B.SetBounds(0, Px(A), F.ClientWidth, F.ClientHeight - Px(A));
    BS := TInstBotao.Cria(B, 0, 0, 108, ASim, True, F.Sim);
    BS.Fundo := B.Cor;
    X := 472 - MARGEM - BS.LarguraIdeal;
    BS.Poe(X, 14, BS.LarguraIdeal, 40);
    F.ActiveControl := BS;
    if ANao <> '' then
    begin
      BN := TInstBotao.Cria(B, 0, 0, 108, ANao, False, F.Nao);
      BN.Fundo := B.Cor;
      BN.Poe(X - 10 - BN.LarguraIdeal, 14, BN.LarguraIdeal, 40);
      F.ActiveControl := BN;
    end;
    Result := F.ShowModal = mrYes;
  finally
    F.Free;
  end;
end;

{ ------------------------------------------------------------------ Numero dos monitores }

type
  TFormNumero = class(TForm)
  protected
    procedure CreateParams(var P: TCreateParams); override;
    procedure Paint; override;
    procedure Fecha(Sender: TObject);
  end;

procedure TFormNumero.CreateParams(var P: TCreateParams);
begin
  inherited;
  { Aparece sem tirar o foco do instalador }
  P.ExStyle := P.ExStyle or WS_EX_TOPMOST or WS_EX_TOOLWINDOW or $08000000;
end;

procedure TFormNumero.Paint;
begin
  Canvas.Brush.Color := H($1E3A8A);
  Canvas.FillRect(ClientRect);
  EscreveMeio(Canvas, Rect(0, 0, Width, Px(200)), IntToStr(Tag), Est(120, 140, 700, $FFFFFF), alnCentro);
  EscreveMeio(Canvas, Rect(0, Px(176), Width, Px(210)), 'Monitor ' + IntToStr(Tag), Est(15, 20, 600, $BFDBFE), alnCentro);
end;

procedure TFormNumero.Fecha(Sender: TObject);
begin
  Release;
end;

procedure MostraNumeros(ADono: TForm);
var
  I, L: Integer;
  F: TFormNumero;
  R: TRect;
begin
  for I := ADono.ComponentCount - 1 downto 0 do
    if ADono.Components[I] is TFormNumero then Exit;
  L := Px(240);
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    F := TFormNumero.CreateNew(ADono);
    F.BorderStyle := bsNone;
    F.Tag := I + 1;
    R := Screen.Monitors[I].BoundsRect;
    F.SetBounds((R.Left + R.Right - L) div 2, (R.Top + R.Bottom - L) div 2, L, L);
    with TTimer.Create(F) do
    begin
      Interval := 3500;
      OnTimer := F.Fecha;
    end;
    ShowWindow(F.Handle, SW_SHOWNOACTIVATE);
    F.Visible := True;
  end;
end;

{ ------------------------------------------------------------------ Preparo }

procedure CarregaInter;
var
  R: TResourceStream;
  N: DWORD;
begin
  if FindResource(HInstance, 'INTER', RT_RCDATA) = 0 then Exit;
  R := TResourceStream.Create(HInstance, 'INTER', RT_RCDATA);
  try
    N := 0;
    AddFontMemResourceEx(R.Memory, R.Size, nil, N);
  finally
    R.Free;
  end;
end;

var
  FichaGdi: Cardinal;
  IniGdi: TGdiIni;

initialization
  FillChar(IniGdi, SizeOf(IniGdi), 0);
  IniGdi.Versao := 1;
  GdiplusStartup(FichaGdi, IniGdi, nil);
  Tela := CreateCompatibleDC(0);
  CarregaInter;
end.
