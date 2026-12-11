unit uFormExibicao;

{==============================================================================
  Letras Utility - Saida Broadcast Telao & Compositor vMix Pro
  Engine 100% Nativa na GPU (Media Foundation DXVA2/EVR + DirectShow EVR)
  Zero VLC / Zero Windows Media Player / Zero Processos Externos.
  Suporta:
    - Reproducao acelerada por hardware em Tela Cheia (Monitor 2) ou Painel Host
    - Transicoes visuais reais (Crossfade/Dissolve, Wipe Horizontal/Vertical, Cut, FTB)
    - 4 Canais de Overlay simultaneos (PIP e Lower-Third sobre video GPU)
    - Mark In / Mark Out, Slow-Motion / Velocidade (0.25x a 2.0x) e Frame Step
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Jpeg, Math, MMSystem,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebDialog,
  uDirectShowPlayer, uTransicao, uVMixContracts, uCaptureDevice, uWebBrowserEngine,
  uEspelhoCaptura;

type
  TPlayerEngine = (peAutoGPU, peMediaFoundationGPU, peDirectShowEVR);

  TFormExibicao = class(TForm)
    pnlVideo: TWebPanel;
    imgExibicao: TImage;
    pnlHud: TWebPanel;
    pbHudTimeline: TPaintBox;
    lblHudTempo: TWebLabel;
    btnHudPlayPause: TWebButton;
    btnHudStop: TWebButton;
    btnHudBack10: TWebButton;
    btnHudFwd10: TWebButton;
    btnHudFechar: TWebButton;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgExibicaoDblClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure pnlVideoResize(Sender: TObject);
    procedure pbHudTimelinePaint(Sender: TObject);
    procedure pbHudTimelineMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbHudTimelineMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure pbHudTimelineMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btnHudPlayPauseClick(Sender: TObject);
    procedure btnHudStopClick(Sender: TObject);
    procedure btnHudBack10Click(Sender: TObject);
    procedure btnHudFwd10Click(Sender: TObject);
    procedure btnHudFecharClick(Sender: TObject);
  private
    FEspelhoCaptura: TEspelhoCaptura; { captura do espelho do Program fora da thread da UI }
    FVideoAberto: Boolean;
    FModoControles: string;
    FPlayerEngine: TPlayerEngine;
    FDecks: array[0..1] of TDirectShowPlayer;
    FActiveDeckIdx: Integer;
    FPendingDestIdx: Integer;
    FTBarPreviewPreloaded: Boolean;
    FDSPlayer: TDirectShowPlayer;
    FFTBAtivo: Boolean;
    FUltimoCaminhoVideo: string;
    FLoopAtivo: Boolean;
    FCachedPosSeg: Double;
    FCachedDurSeg: Double;
    FCachedPlaying: Boolean;
    FVolumeAtual: Integer;
    FMudoAtivo: Boolean;
    FRateAtual: Double;
    FMarkInSeg: Double;
    FMarkOutSeg: Double;
    FFimDeMidiaPendente: Boolean;
    FHudDragging: Boolean;
    FMonitorRect: TRect;
    FHostPainel: TWinControl;
    FHostPainelPadrao: TWinControl;
    { Compositor GPU "docado" no monitor do Program (saida fullscreen desligada sem reabrir
      o video, como no vMix). 0 = compositor no proprio telao. }
    FStageDocadoEm: HWND;
    FPainelDocado: TWinControl;
    FPainelDocadoOldProc: TWndMethod;
    FOnKeyDownExibicao: TKeyEvent;
    FOnPedirRecolherTelao: TNotifyEvent;

    { Compositor de Transicoes e 4 Canais de Overlay vMix Pro }
    FOverlayTransicao: TOverlayPreto;
    FOverlayFTB: TOverlayPreto;
    FSlideStage: TSlideGpuStage;
    FSlideTransPreparada: Boolean;
    FUsandoSlideStage: Boolean;
    FOverlays: array[1..4] of TOverlayCanalVMix;
    FLiveSpec: string;
    FLiveCapturaAtiva: Boolean;
    tmrLiveCapture: TTimer;
    FTmrTransicao: TTimer;
    FTransAtiva: Boolean;
    FTransicaoPreparada: Boolean;
    FTransStyle: TVMixTransitionStyle;
    FTransInicioTick: Cardinal;
    FTransInicioQPC: Int64;
    FTransQPFreq: Int64;
    FTransDuracaoMs: Integer;
    FHiResTimerAtivo: Boolean;
    FTmrFTB: TTimer;
    FFTBAnimAtivo: Boolean;
    FFTBAlphaAtual: Byte;
    FFTBAlphaInicio: Byte;
    FFTBAlphaAlvo: Byte;
    FFTBInicioTick: Cardinal;
    FFTBDuracaoMs: Integer;
    FMultiViewAtivo: Boolean;
    FMultiViewLiveAtivo: Boolean;
    FMultiViewPreset: TMultiViewPreset;
    FMultiViewBmp: TBitmap;
    FMultiViewFontes: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
    FMultiViewLegendas: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of string;
    FMultiViewLayerBmps: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TBitmap;
    FMultiViewPlayers: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TDirectShowPlayer;
    FMultiViewSinks: array[0..VMIX_MULTIVIEW_MAX_LAYERS - 1] of TObject;
    FActiveProfile: TInputProProfile;
    FImgCacheKey: string;
    FImgCacheW: Integer;
    FImgCacheH: Integer;
    FImgCacheBmp: TBitmap;
    FWebBrowser: TVMixWebBrowserHost;
    FWebBrowserAtivo: Boolean;
    FWebBrowserSpec: string;
    FWebBrowserCfg: TInputBrowserCfg;
    FOnWebBrowserStateChanged: TNotifyEvent;

    procedure OnTimerLiveCapture(Sender: TObject);
    procedure OnTimerTransicao(Sender: TObject);
    procedure OnTimerFTB(Sender: TObject);
    procedure SeekPorCoordenadaHud(X: Integer);
    function ObterRectAlvoAtivo: TRect;
    procedure GarantirOverlaysCriados;
    procedure GarantirSlideStage;
    procedure GarantirWebBrowserCriado;
    procedure FecharWebBrowser;
    procedure OnWebBrowserInternalState(Sender: TObject);
    procedure SincronizarPosicaoSlideStage;
    function DocarStageNoPainel(APainel: TWinControl): Boolean;
    procedure DesdocarStage;
    procedure AjustarStageDocado;
    procedure PainelDocadoWndProc(var Msg: TMessage);
    procedure ReposicionarOverlaysAtivos;
    function AlgumOverlayCanalAtivo: Boolean;
    procedure AtualizarTimerAltaPrecisao;
    procedure CapturarImagemAtualExibicao(ADest: TBitmap; W, H: Integer);
    procedure WMStageTransDone(var Msg: TMessage); message WM_STAGE_TRANS_DONE;
    function DeckControlavel: TDirectShowPlayer;
    procedure FecharDeckSlot(ASlotIdx: Integer);
    procedure FecharTodosDecks;
    function CarregarVideoNoSlot(ASlotIdx: Integer; const ACaminho: string;
      AStartSec: Double; AStartPaused: Boolean; AVolInicial: Integer): Boolean;
    function CarregarCameraNoSlot(ASlotIdx: Integer; const ADeviceSpec: string;
      AVolInicial: Integer): Boolean;
    function ConstruirBitmapDeImagem(const ACaminho: string; W, H: Integer): TBitmap;
    procedure LimparCamadasMultiView;
  public
    procedure ConfigurarMonitor(IndiceMonitor: Integer);
    procedure ConfigurarPainelHostPadrao(APainel: TWinControl);
    procedure ConfigurarModoControles(const Modo: string);
    procedure ConfigurarPlayerEngine(Engine: Integer);
    procedure ConfigurarLoop(ALoop: Boolean);
    procedure ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);
    procedure DefinirVelocidade(ARate: Double);
    function ObterVelocidade: Double;
    procedure AvancarQuadro;

    procedure ExibirImagem(const ACaminho: string);
    procedure ExibirBitmap(ABitmap: TBitmap; AAtivarJanela: Boolean = False);
    procedure AtualizarFrameBitmapRapido(ABitmap: TBitmap);
    procedure TransicionarParaBitmap(ABitmap: TBitmap; AStyle: TVMixTransitionStyle;
      ADuracaoMs: Integer; AAtivarJanela: Boolean = False);
    function MonitorWidth: Integer;
    function MonitorHeight: Integer;
    procedure ExibirVideo(const ACaminho: string; AStartSec: Double = 0);
    procedure ExibirVideoEmPainel(const ACaminho: string; APainelDestino: TWinControl; AStartSec: Double = 0);
    procedure TransferirVideoParaTelao;
    procedure TransferirVideoParaPainel(APainelDestino: TWinControl);
    function StageDocado: Boolean;
    procedure PararExibicao(ALimparOverlays: Boolean = True);
    procedure AtualizarEstadoPlayer;
    procedure AtualizarEstadoVLC; { Mantido por compatibilidade de assinatura }

    { Transicoes Reais de Video vMix Pro }
    procedure CapturarCenaParaTransicao;
    procedure PrepararPreviewParaTransicao(const ATipo, ACaminho: string;
      ABitmapPreview: TBitmap; AStartSec: Double = 0; AMarkIn: Double = 0;
      AMarkOut: Double = 0; ARate: Double = 1.0; ALoop: Boolean = False);
    procedure AplicarTransicaoTBar(Pct0a100: Integer; AStyle: TVMixTransitionStyle);
    procedure ConfirmarTransicaoTBar(AVolumeAlvo: Integer);
    procedure CancelarTransicaoTBar;
    procedure DefinirVolumeTransicao(AVolProg0a100, AVolDest0a100: Integer);
    function TemTransicaoTBarPrecarregada: Boolean;
    function TemDeckSainteAtivo: Boolean;
    procedure ExecutarTransicaoSuave(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
    procedure ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);

    { Canais de Overlay vMix Pro (1 a 4) }
    function AlternarOverlayCanal(ACanal: Integer; const ATitulo, ATipo, ACaminho: string; AIdMateria: Integer = 0): Boolean;
    procedure ExibirTituloOverlayGT(ACanal: Integer; const APayload: TGtTitlePayload);
    procedure ConfigurarChromaOverlay(ACanal: Integer; AActive: Boolean; AColor: TColor; ATol: Integer);
    procedure DesativarOverlayCanal(ACanal: Integer);
    procedure DesativarTodosOverlays;
    function OverlayCanalAtivo(ACanal: Integer): Boolean;
    function TituloOverlayCanal(ACanal: Integer): string;
    function IdMateriaOverlayCanal(ACanal: Integer): Integer;
    function CopiarQuadroAtualProgram(ADest: TBitmap; MaxW, MaxH: Integer): Boolean;
    procedure DescartarQuadrosEspelho;

    { Captura ao Vivo (UVC / Tela / Janela) & MultiView }
    procedure ExibirCapturaLive(const ADeviceSpec: string);
    procedure ExibirCapturaEmPainel(const ADeviceSpec: string; APainelDestino: TWinControl);

    { Web Browser Input vMix Pro (Chromium WebView2) }
    procedure ExibirWebBrowserLive(const ASpec: string; const ACfg: TInputBrowserCfg);
    procedure ExibirWebBrowserEmPainel(const ASpec: string; APainelDestino: TWinControl;
      const ACfg: TInputBrowserCfg);
    procedure AdotarWebBrowserLive(var AHostOrigem: TVMixWebBrowserHost;
      const ASpec: string; const ACfg: TInputBrowserCfg);
    procedure AdotarWebBrowserEmPainel(var AHostOrigem: TVMixWebBrowserHost;
      const ASpec: string; APainelDestino: TWinControl; const ACfg: TInputBrowserCfg);
    procedure AbrirPopoutWebBrowser(const ATitulo: string);
    procedure TransferirWebBrowserParaTelao;
    procedure TransferirWebBrowserParaPainel(APainelDestino: TWinControl);
    procedure RedimensionarWebBrowser;
    procedure NavegarWebBrowser(const AUrl: string);
    procedure WebBrowserVoltar;
    procedure WebBrowserAvancar;
    procedure WebBrowserRecarregar;
    procedure WebBrowserDefinirTeclado(AAtivo: Boolean);
    procedure WebBrowserDefinirMouse(AAtivo: Boolean);
    procedure WebBrowserDefinirZoom(AZoomPct: Integer);
    procedure WebBrowserAplicarCSS(const ACss: string);
    function WebBrowserAtivo: Boolean;
    function WebBrowserUrlAtual: string;
    function WebBrowserTituloAtual: string;
    function WebBrowserTecladoAtivo: Boolean;
    function WebBrowserMouseAtivo: Boolean;
    function WebBrowserZoomAtual: Integer;
    property OnWebBrowserStateChanged: TNotifyEvent read FOnWebBrowserStateChanged write FOnWebBrowserStateChanged;
    procedure AtivarMultiViewTelao(const APreset: TMultiViewPreset; ACamadasBmp: array of TBitmap;
      const ALegendas: array of string);
    procedure AtivarMultiViewTelaoLive(const APreset: TMultiViewPreset;
      const AFontes, ALegendas: array of string);
    procedure DesativarMultiViewTelao;
    procedure AplicarDuckingVolume(const AFatorReducao: Double);
    procedure AplicarInputProProfile(const AProfile: TInputProProfile);

    procedure ReproduzirVideo;
    procedure PausarVideo;
    procedure ContinuarVideo;
    procedure PararVideo;
    procedure DefinirPosicao(Segundos: Double);
    procedure AvancarPosicao(SegundosDelta: Double);
    procedure DefinirVolume(Vol: Integer);
    procedure AlternarMudo;

    function ObterPosicaoSegundos: Double;
    function ObterDuracaoSegundos: Double;
    function ObterPosicaoTexto: string;
    function ObterDuracaoTexto: string;
    function ObterVolume: Integer;
    function EstaMudo: Boolean;
    function EstaReproduzindo: Boolean;
    function VideoAberto: Boolean;
    function DuracaoVideo: Double;
    function ConsumirFimDeMidia: Boolean;
    function GetPlayerEngine: TPlayerEngine;
    function NomeEngineAtiva: string;
    procedure ObterStatsStageGpu(out ARenderMs, AFps: Double; out AMotor: string);

    property UltimoCaminhoVideo: string read FUltimoCaminhoVideo;
    property OnKeyDownExibicao: TKeyEvent read FOnKeyDownExibicao write FOnKeyDownExibicao;
    { Se atribuido, fechar o telao (Esc, duplo clique, HUD, Alt+F4) com o Program do
      switcher de Materias no ar NAO para nada: pede ao dono para recolher a saida para o
      monitor do Program, como desligar a saida fullscreen no vMix. }
    property OnPedirRecolherTelao: TNotifyEvent read FOnPedirRecolherTelao write FOnPedirRecolherTelao;
  end;

var
  FormExibicao: TFormExibicao;

function FormatarTempoSegundos(TotalSegundos: Integer): string;

implementation

uses
  uProjectionManager, uMediaNetCache, udmDados, uNdiOmtBridge, uGtTitler;

{$R *.dfm}

type
  TMultiViewFrameSink = class
  private
    FLock: TRTLCriticalSection;
    FBmp: TBitmap;
    FDirty: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure OnFrameBGRA(ASlotIdx: Integer; Bits: Pointer; Stride, SrcW, SrcH: Integer; TopDown: Boolean);
    function CopyLatestTo(var ADest: TBitmap): Boolean;
  end;

constructor TMultiViewFrameSink.Create;
begin
  inherited Create;
  InitializeCriticalSection(FLock);
  FBmp := TBitmap.Create;
  FBmp.PixelFormat := pf32bit;
  FDirty := False;
end;

destructor TMultiViewFrameSink.Destroy;
begin
  EnterCriticalSection(FLock);
  try
    FreeAndNil(FBmp);
  finally
    LeaveCriticalSection(FLock);
  end;
  DeleteCriticalSection(FLock);
  inherited Destroy;
end;

procedure TMultiViewFrameSink.OnFrameBGRA(ASlotIdx: Integer; Bits: Pointer;
  Stride, SrcW, SrcH: Integer; TopDown: Boolean);
const
  MV_W = 640;
  MV_H = 360;
var
  BMI: TBitmapInfo;
begin
  if (Bits = nil) or (SrcW <= 0) or (SrcH <= 0) then Exit;
  if Stride <= 0 then Stride := SrcW * 4;
  EnterCriticalSection(FLock);
  try
    if FBmp = nil then Exit;
    if (FBmp.Width <> MV_W) or (FBmp.Height <> MV_H) then
    begin
      FBmp.PixelFormat := pf32bit;
      FBmp.Width := MV_W;
      FBmp.Height := MV_H;
    end;
    FillChar(BMI, SizeOf(BMI), 0);
    BMI.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
    if (Stride mod 4 = 0) and (Stride >= SrcW * 4) then
      BMI.bmiHeader.biWidth := Stride div 4
    else
      BMI.bmiHeader.biWidth := SrcW;
    if TopDown then
      BMI.bmiHeader.biHeight := -SrcH
    else
      BMI.bmiHeader.biHeight := SrcH;
    BMI.bmiHeader.biPlanes := 1;
    BMI.bmiHeader.biBitCount := 32;
    BMI.bmiHeader.biCompression := BI_RGB;
    SetStretchBltMode(FBmp.Canvas.Handle, COLORONCOLOR);
    StretchDIBits(FBmp.Canvas.Handle, 0, 0, MV_W, MV_H, 0, 0, SrcW, SrcH,
      Bits, BMI, DIB_RGB_COLORS, SRCCOPY);
    FDirty := True;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function TMultiViewFrameSink.CopyLatestTo(var ADest: TBitmap): Boolean;
begin
  Result := False;
  EnterCriticalSection(FLock);
  try
    if (not FDirty) or (FBmp = nil) or (FBmp.Width <= 0) then Exit;
    if ADest = nil then
      ADest := TBitmap.Create;
    ADest.Assign(FBmp);
    FDirty := False;
    Result := True;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function FormatarTempoSegundos(TotalSegundos: Integer): string;
var
  Horas, Minutos, Segundos: Integer;
begin
  if TotalSegundos < 0 then
    TotalSegundos := 0;
  Horas := TotalSegundos div 3600;
  Minutos := (TotalSegundos mod 3600) div 60;
  Segundos := TotalSegundos mod 60;
  if Horas > 0 then
    Result := Format('%.2d:%.2d:%.2d', [Horas, Minutos, Segundos])
  else
    Result := Format('%.2d:%.2d', [Minutos, Segundos]);
end;

procedure TFormExibicao.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  AutoScroll := False;
  FModoControles := 'none';
  FVideoAberto := False;
  FPlayerEngine := peAutoGPU;
  FDecks[0] := TDirectShowPlayer.Create;
  FDecks[1] := TDirectShowPlayer.Create;
  FActiveDeckIdx := 0;
  FPendingDestIdx := -1;
  FTBarPreviewPreloaded := False;
  FDSPlayer := FDecks[0];
  FFTBAtivo := False;
  FVolumeAtual := 100;
  FMudoAtivo := False;
  FLoopAtivo := False;
  FRateAtual := 1.0;
  FMarkInSeg := 0;
  FMarkOutSeg := 0;
  FFimDeMidiaPendente := False;
  FCachedPosSeg := 0;
  FCachedDurSeg := 0;
  FCachedPlaying := False;
  FHostPainel := nil;
  FHostPainelPadrao := nil;
  FMonitorRect := Rect(0, 0, Screen.Width, Screen.Height);

  FOverlayTransicao := nil;
  FOverlayFTB := nil;
  FSlideStage := nil;
  FSlideTransPreparada := False;
  FUsandoSlideStage := False;
  for I := 1 to 4 do
    FOverlays[I] := nil;

  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
    FMultiViewLayerBmps[I] := nil;
  FActiveProfile := DefaultInputProProfile(0);
  FImgCacheKey := '';
  FImgCacheW := 0;
  FImgCacheH := 0;
  FImgCacheBmp := nil;
  InitDefaultMultiViewPreset(FMultiViewPreset);
  FMultiViewBmp := TBitmap.Create;
  FMultiViewBmp.PixelFormat := pf32bit;
  tmrLiveCapture := TTimer.Create(Self);
  tmrLiveCapture.Interval := 33;
  tmrLiveCapture.Enabled := False;
  tmrLiveCapture.OnTimer := OnTimerLiveCapture;

  DoubleBuffered := True;
  QueryPerformanceFrequency(FTransQPFreq);
  FTransicaoPreparada := False;
  FHiResTimerAtivo := False;

  FTmrTransicao := TTimer.Create(Self);
  FTmrTransicao.Interval := 10;
  FTmrTransicao.Enabled := False;
  FTmrTransicao.OnTimer := OnTimerTransicao;
  FTransAtiva := False;

  FTmrFTB := TTimer.Create(Self);
  FTmrFTB.Interval := 10;
  FTmrFTB.Enabled := False;
  FTmrFTB.OnTimer := OnTimerFTB;
  FFTBAnimAtivo := False;
  FFTBAlphaAtual := 0;
end;

procedure TFormExibicao.GarantirOverlaysCriados;
var
  I: Integer;
begin
  if FOverlayTransicao = nil then
    FOverlayTransicao := TOverlayPreto.CriarOverlay(Handle);
  if FOverlayFTB = nil then
    FOverlayFTB := TOverlayPreto.CriarOverlay(Handle);
  for I := 1 to 4 do
  begin
    if FOverlays[I] = nil then
      FOverlays[I] := TOverlayCanalVMix.CriarCanal(Handle, I);
  end;
end;

procedure TFormExibicao.GarantirSlideStage;
begin
  if FSlideStage = nil then
  begin
    FSlideStage := TSlideGpuStage.Create(Self);
    FSlideStage.Parent := Self;
    FSlideStage.OnDblClick := imgExibicaoDblClick;
  end;
  FSlideStage.ConfigurarNotificacaoTransicao(Handle, WM_STAGE_TRANS_DONE);
  SincronizarPosicaoSlideStage;
end;

procedure TFormExibicao.SincronizarPosicaoSlideStage;
var
  HudH, W, H: Integer;
begin
  if FSlideStage = nil then Exit;
  if FStageDocadoEm <> 0 then
  begin
    { Docado no monitor do Program: o tamanho segue o painel, nao o telao }
    AjustarStageDocado;
    Exit;
  end;
  FSlideStage.DefinirMonitorRect(FMonitorRect);
  if (pnlHud <> nil) and pnlHud.Visible then
    HudH := pnlHud.Height
  else
    HudH := 0;
  W := ClientWidth;
  if W <= 0 then
    W := FMonitorRect.Right - FMonitorRect.Left;
  H := ClientHeight - HudH;
  if H <= 0 then
    H := (FMonitorRect.Bottom - FMonitorRect.Top) - HudH;
  if (W > 0) and (H > 0) then
    FSlideStage.SetBounds(0, 0, W, H);
end;

{ ---------------------------------------------------------------------------
  Compositor GPU docado no monitor do Program
  O video do telao roda no compositor GPU (TSlideGpuStage, janela filha com device
  Direct3D e thread de render propria). Para desligar a saida fullscreen SEM reabrir o
  video, a janela do compositor e movida pela API do Windows para dentro do painel do
  Program. Nao usa Parent da VCL: no Delphi 7 isso destruiria o HWND (e o device D3D).
  Toda troca de conteudo passa por FecharTodosDecks, que devolve o compositor ao telao.
  --------------------------------------------------------------------------- }

function TFormExibicao.StageDocado: Boolean;
begin
  Result := FStageDocadoEm <> 0;
end;

procedure TFormExibicao.AjustarStageDocado;
var
  R: TRect;
begin
  if (FStageDocadoEm = 0) or (FSlideStage = nil) or (not FSlideStage.HandleAllocated) then Exit;
  if not IsWindow(FStageDocadoEm) then Exit;
  if not Windows.GetClientRect(FStageDocadoEm, R) then Exit;
  if (R.Right <= 0) or (R.Bottom <= 0) then Exit;
  { WM_SIZE resultante faz o compositor marcar o reset do device no novo tamanho }
  SetWindowPos(FSlideStage.Handle, HWND_TOP, 0, 0, R.Right, R.Bottom,
    SWP_SHOWWINDOW or SWP_NOACTIVATE);
end;

procedure TFormExibicao.PainelDocadoWndProc(var Msg: TMessage);
var
  OldProc: TWndMethod;
begin
  OldProc := FPainelDocadoOldProc;
  case Msg.Msg of
    WM_DESTROY:
      { A VCL vai destruir o HWND do painel (e todas as filhas): tira o compositor antes }
      DesdocarStage;
    WM_SIZE:
      begin
        if Assigned(OldProc) then OldProc(Msg);
        AjustarStageDocado;
        Exit;
      end;
  end;
  if Assigned(OldProc) then
    OldProc(Msg);
end;

function TFormExibicao.DocarStageNoPainel(APainel: TWinControl): Boolean;
begin
  Result := False;
  if (APainel = nil) or (FSlideStage = nil) or (not FSlideStage.HandleAllocated) then Exit;
  if FStageDocadoEm <> 0 then
    DesdocarStage;
  APainel.HandleNeeded;
  if not APainel.HandleAllocated then Exit;

  FHostPainel := APainel;
  FStageDocadoEm := APainel.Handle;
  FPainelDocado := APainel;
  FPainelDocadoOldProc := APainel.WindowProc;
  APainel.WindowProc := PainelDocadoWndProc;

  { Esconde o telao primeiro: a VCL esconde junto as janelas filhas (inclusive o
    compositor). So depois o compositor e movido e mostrado dentro do painel. }
  Hide;
  Windows.SetParent(FSlideStage.Handle, FStageDocadoEm);
  AjustarStageDocado;
  ReposicionarOverlaysAtivos;
  Result := True;
end;

procedure TFormExibicao.DesdocarStage;
var
  MeuProc, ProcAtual: TWndMethod;
begin
  if FStageDocadoEm = 0 then Exit;
  FStageDocadoEm := 0;

  if FPainelDocado <> nil then
  begin
    { So devolve o WindowProc original se o gancho ainda for o nosso }
    MeuProc := PainelDocadoWndProc;
    ProcAtual := FPainelDocado.WindowProc;
    if (TMethod(ProcAtual).Code = TMethod(MeuProc).Code) and
       (TMethod(ProcAtual).Data = TMethod(MeuProc).Data) then
      FPainelDocado.WindowProc := FPainelDocadoOldProc;
    FPainelDocado := nil;
  end;
  FPainelDocadoOldProc := nil;

  if (FSlideStage <> nil) and FSlideStage.HandleAllocated and HandleAllocated then
  begin
    Windows.SetParent(FSlideStage.Handle, Handle);
    { Esconder o telao nao muda o estado "visivel" que a VCL guarda do compositor, entao
      ao mostrar o telao ela NAO reexibe a janela dele. Deixa a janela no estado que a VCL
      espera (filha de um telao oculto nao aparece na tela de qualquer forma). }
    if FSlideStage.Visible then
      ShowWindow(FSlideStage.Handle, SW_SHOWNOACTIVATE)
    else
      ShowWindow(FSlideStage.Handle, SW_HIDE);
  end;
  if FHostPainel <> nil then
    FHostPainel := nil;
  SincronizarPosicaoSlideStage;
end;

function TFormExibicao.ObterRectAlvoAtivo: TRect;
var
  PtTL, PtBR: TPoint;
  Pnl: TWinControl;
begin
  if Visible then
    Result := FMonitorRect
  else
  begin
    Pnl := nil;
    if (FHostPainel <> nil) and FHostPainel.HandleAllocated and IsWindowVisible(FHostPainel.Handle) then
      Pnl := FHostPainel
    else if (FHostPainelPadrao <> nil) and FHostPainelPadrao.HandleAllocated and IsWindowVisible(FHostPainelPadrao.Handle) then
      Pnl := FHostPainelPadrao;

    if Pnl <> nil then
    begin
      PtTL := Pnl.ClientToScreen(Point(0, 0));
      PtBR := Pnl.ClientToScreen(Point(Pnl.ClientWidth, Pnl.ClientHeight));
      Result := Rect(PtTL.X, PtTL.Y, PtBR.X, PtBR.Y);
    end
    else
      Result := FMonitorRect;
  end;
end;

procedure TFormExibicao.ConfigurarPainelHostPadrao(APainel: TWinControl);
begin
  FHostPainelPadrao := APainel;
end;

procedure TFormExibicao.ReposicionarOverlaysAtivos;
var
  I: Integer;
  R: TRect;
begin
  R := ObterRectAlvoAtivo;
  for I := 1 to 4 do
  begin
    if (FOverlays[I] <> nil) and FOverlays[I].Ativo then
      FOverlays[I].AtualizarPosicao(R);
  end;
end;

function TFormExibicao.AlgumOverlayCanalAtivo: Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to 4 do
  begin
    if (FOverlays[I] <> nil) and FOverlays[I].Ativo then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure TFormExibicao.AtualizarTimerAltaPrecisao;
var
  Precisa: Boolean;
begin
  Precisa := FTransAtiva or FFTBAnimAtivo;
  if Precisa and (not FHiResTimerAtivo) then
  begin
    timeBeginPeriod(1);
    FHiResTimerAtivo := True;
  end
  else if (not Precisa) and FHiResTimerAtivo then
  begin
    timeEndPeriod(1);
    FHiResTimerAtivo := False;
  end;
end;

procedure TFormExibicao.CapturarImagemAtualExibicao(ADest: TBitmap; W, H: Integer);
var
  G: TGraphic;
  SrcBmp: TBitmap;
  Gw, Gh, Nw, Nh, Ox, Oy: Integer;
  HudH, AreaH: Integer;
begin
  ADest.PixelFormat := pf32bit;
  ADest.Width := W;
  ADest.Height := H;
  if FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.TemImagem then
  begin
    if FSlideStage.CopiarCenaAtualParaBitmap(ADest) then
      Exit;
  end;
  G := imgExibicao.Picture.Graphic;
  if (G = nil) or G.Empty then
  begin
    ADest.Canvas.Brush.Color := clBlack;
    ADest.Canvas.FillRect(Rect(0, 0, W, H));
    Exit;
  end;

  if ((pnlHud = nil) or (not pnlHud.Visible)) and
     (G is TBitmap) and (G.Width = W) and (G.Height = H) then
  begin
    SrcBmp := TBitmap(G);
    BitBlt(ADest.Canvas.Handle, 0, 0, W, H, SrcBmp.Canvas.Handle, 0, 0, SRCCOPY);
    Exit;
  end;

  ADest.Canvas.Brush.Color := clBlack;
  ADest.Canvas.FillRect(Rect(0, 0, W, H));
  if (pnlHud <> nil) and pnlHud.Visible then
    HudH := pnlHud.Height
  else
    HudH := 0;
  AreaH := Max(1, H - HudH);
  Gw := G.Width;
  Gh := G.Height;
  if (Gw <= 0) or (Gh <= 0) then Exit;

  if (Gw / Gh) > (W / AreaH) then
  begin
    Nw := W;
    Nh := Max(1, Round(W * (Gh / Gw)));
  end
  else
  begin
    Nh := AreaH;
    Nw := Max(1, Round(AreaH * (Gw / Gh)));
  end;
  Ox := (W - Nw) div 2;
  Oy := (AreaH - Nh) div 2;
  SetStretchBltMode(ADest.Canvas.Handle, HALFTONE);
  ADest.Canvas.StretchDraw(Rect(Ox, Oy, Ox + Nw, Oy + Nh), G);
end;

procedure TFormExibicao.ConfigurarPlayerEngine(Engine: Integer);
var
  Backend: TVMixPlayerBackend;
  I: Integer;
begin
  case Engine of
    1:
      begin
        FPlayerEngine := peMediaFoundationGPU;
        Backend := vpbMediaFoundationGPU;
      end;
    2:
      begin
        FPlayerEngine := peDirectShowEVR;
        Backend := vpbDirectShowEVR;
      end;
  else
    begin
      FPlayerEngine := peAutoGPU;
      Backend := vpbAutoGPU;
    end;
  end;
  for I := 0 to 1 do
    if FDecks[I] <> nil then
      FDecks[I].BackendPreferido := Backend;
end;

function TFormExibicao.DeckControlavel: TDirectShowPlayer;
begin
  if (FPendingDestIdx >= 0) and (FPendingDestIdx <= 1) and (not FTBarPreviewPreloaded) then
    Result := FDecks[FPendingDestIdx]
  else
    Result := FDecks[FActiveDeckIdx and 1];
end;

procedure TFormExibicao.FecharDeckSlot(ASlotIdx: Integer);
var
  SIdx: Integer;
begin
  SIdx := ASlotIdx and 1;
  if FSlideStage <> nil then
    FSlideStage.DesvincularStreamSlot(SIdx);
  if FDecks[SIdx] <> nil then
    FDecks[SIdx].Fechar;
end;

procedure TFormExibicao.FecharTodosDecks;
begin
  { Qualquer troca de conteudo comeca aqui: o compositor volta para o telao antes }
  DesdocarStage;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.DesvincularStreamSlot(0);
    FSlideStage.DesvincularStreamSlot(1);
  end;
  if FDecks[0] <> nil then FDecks[0].Fechar;
  if FDecks[1] <> nil then FDecks[1].Fechar;
  FPendingDestIdx := -1;
  FTBarPreviewPreloaded := False;
  if FSlideStage <> nil then
    FActiveDeckIdx := FSlideStage.ProgSlotIndex and 1
  else
    FActiveDeckIdx := 0;
  FDSPlayer := FDecks[FActiveDeckIdx];
end;

procedure TFormExibicao.WMStageTransDone(var Msg: TMessage);
var
  OldSlot, NewSlot: Integer;
begin
  if (not FUsandoSlideStage) or (FSlideStage = nil) then Exit;
  OldSlot := Integer(Msg.WParam) and 1;
  NewSlot := Integer(Msg.LParam) and 1;
  if NewSlot <> (FSlideStage.ProgSlotIndex and 1) then Exit;

  if OldSlot <> NewSlot then
    FecharDeckSlot(OldSlot);

  FActiveDeckIdx := NewSlot;
  FPendingDestIdx := -1;
  FTBarPreviewPreloaded := False;
  FDSPlayer := FDecks[FActiveDeckIdx];

  if (FDSPlayer <> nil) and FDSPlayer.Carregado then
  begin
    FVideoAberto := True;
    FDSPlayer.Mudo := FMudoAtivo;
    FDSPlayer.Volume := FVolumeAtual;
    FCachedPlaying := FDSPlayer.EstaTocando;
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
    FCachedPosSeg := FDSPlayer.GetPosicaoSeg;
  end
  else
  begin
    FVideoAberto := False;
    FCachedPlaying := False;
    FCachedDurSeg := 0;
    FCachedPosSeg := 0;
  end;
end;

function TFormExibicao.ConstruirBitmapDeImagem(const ACaminho: string; W, H: Integer): TBitmap;
var
  Pic: TPicture;
  G: TGraphic;
  Gw, Gh, Nw, Nh, Ox, Oy, Tw, Th: Integer;
  Efetivo, CacheKey: string;
begin
  Result := nil;
  Tw := Max(1, W);
  Th := Max(1, H);

  if not NetMediaCache.TentarObterLocalPronto(ACaminho, Efetivo) then
  begin
    { Espera curta: a interface nao pode congelar 8s esperando a copia de rede }
    if not NetMediaCache.GarantirLocalParaUso(ACaminho, 500, Efetivo) then
      Efetivo := ACaminho;
  end;

  CacheKey := UpperCase(Trim(Efetivo));
  if (CacheKey <> '') and (FImgCacheBmp <> nil) and (FImgCacheKey = CacheKey) and
     (FImgCacheW = Tw) and (FImgCacheH = Th) then
  begin
    Result := TBitmap.Create;
    Result.PixelFormat := pf32bit;
    Result.Width := Tw;
    Result.Height := Th;
    BitBlt(Result.Canvas.Handle, 0, 0, Tw, Th, FImgCacheBmp.Canvas.Handle, 0, 0, SRCCOPY);
    Exit;
  end;

  Pic := TPicture.Create;
  try
    if not CarregarImagemGdiPlus(Efetivo, Pic, clBlack) then Exit;
    G := Pic.Graphic;
    if (G = nil) or G.Empty then Exit;

    Result := TBitmap.Create;
    Result.PixelFormat := pf32bit;
    Result.Width := Tw;
    Result.Height := Th;
    Result.Canvas.Brush.Color := clBlack;
    Result.Canvas.FillRect(Rect(0, 0, Result.Width, Result.Height));

    Gw := Max(1, G.Width);
    Gh := Max(1, G.Height);
    if (Gw / Gh) > (Result.Width / Result.Height) then
    begin
      Nw := Result.Width;
      Nh := Max(1, Round(Result.Width * (Gh / Gw)));
    end
    else
    begin
      Nh := Result.Height;
      Nw := Max(1, Round(Result.Height * (Gw / Gh)));
    end;
    Ox := (Result.Width - Nw) div 2;
    Oy := (Result.Height - Nh) div 2;
    SetStretchBltMode(Result.Canvas.Handle, HALFTONE);
    Result.Canvas.StretchDraw(Rect(Ox, Oy, Ox + Nw, Oy + Nh), G);
    AplicarProcessamentoInputBitmap(Result, FActiveProfile.Color,
      FActiveProfile.Position, FActiveProfile.Keying);

    { Mantem copia em RAM da ultima imagem montada para transicoes instantaneas (Fade/T-Bar) }
    if FImgCacheBmp = nil then
      FImgCacheBmp := TBitmap.Create;
    FImgCacheBmp.PixelFormat := pf32bit;
    FImgCacheBmp.Width := Tw;
    FImgCacheBmp.Height := Th;
    BitBlt(FImgCacheBmp.Canvas.Handle, 0, 0, Tw, Th, Result.Canvas.Handle, 0, 0, SRCCOPY);
    FImgCacheKey := CacheKey;
    FImgCacheW := Tw;
    FImgCacheH := Th;
  finally
    Pic.Free;
  end;
end;

function TFormExibicao.CarregarVideoNoSlot(ASlotIdx: Integer; const ACaminho: string;
  AStartSec: Double; AStartPaused: Boolean; AVolInicial: Integer): Boolean;
var
  SIdx, TargW, TargH: Integer;
  Deck: TDirectShowPlayer;
  DxgiMgr, InitTex11: IUnknown;
  FirstDxgi, NeedSeekCustom, PullDxgi: Boolean;
  Backend: TVMixPlayerBackend;
  T0: Cardinal;
begin
  Result := False;
  SIdx := ASlotIdx and 1;
  GarantirSlideStage;
  FSlideStage.HandleNeeded;
  FecharDeckSlot(SIdx);

  Deck := FDecks[SIdx];
  if Deck = nil then Exit;

  case FPlayerEngine of
    peMediaFoundationGPU: Backend := vpbMediaFoundationGPU;
    peDirectShowEVR:      Backend := vpbDirectShowEVR;
  else
    Backend := vpbAutoGPU;
  end;
  Deck.BackendPreferido := Backend;
  Deck.Loop := FLoopAtivo;
  Deck.ConfigurarCorteInOut(FMarkInSeg, FMarkOutSeg);
  Deck.Rate := FRateAtual;
  Deck.Mudo := FMudoAtivo;
  Deck.Volume := EnsureRange(AVolInicial, 0, 100);

  FSlideStage.ConfigurarPerfilSlot(SIdx, FActiveProfile);
  DxgiMgr := FSlideStage.ObterDxgiDeviceManager;
  InitTex11 := FSlideStage.ObterStreamTarget11(SIdx, TargW, TargH);
  if FActiveProfile.Color.Enabled or FActiveProfile.Keying.ChromaActive or FActiveProfile.Keying.LumaKeyActive then
    InitTex11 := nil;
  NeedSeekCustom := (AStartSec > 0.05) and (Abs(AStartSec - FMarkInSeg) > 0.05);

  FirstDxgi := False;
  if not Deck.CarregarArquivoParaTextura(ACaminho, DxgiMgr, InitTex11, TargW, TargH, SIdx,
     FSlideStage.Config.PrerollTimeoutMs, FSlideStage.AtualizarFrameStreamBGRA,
     AStartPaused or NeedSeekCustom, FirstDxgi) then
    Exit;

  if NeedSeekCustom then
  begin
    Deck.SetPosicaoSeg(AStartSec);
    if not AStartPaused then
    begin
      Deck.Play;
      T0 := GetTickCount;
      PullDxgi := False;
      while (GetTickCount - T0) < 60 do
      begin
        if Deck.PuxarQuadroParaTextura(SIdx, InitTex11, TargW, TargH, PullDxgi) then
        begin
          if PullDxgi then FirstDxgi := True;
          Break;
        end;
        Sleep(4);
      end;
    end;
  end;

  FSlideStage.NotificarFrameSlotPronto(SIdx, FirstDxgi);
  Result := True;
end;

function TFormExibicao.CarregarCameraNoSlot(ASlotIdx: Integer; const ADeviceSpec: string;
  AVolInicial: Integer): Boolean;
var
  SIdx: Integer;
  Deck: TDirectShowPlayer;
begin
  Result := False;
  SIdx := ASlotIdx and 1;
  GarantirSlideStage;
  FSlideStage.HandleNeeded;
  FecharDeckSlot(SIdx);

  Deck := FDecks[SIdx];
  if Deck = nil then Exit;

  Deck.Mudo := FMudoAtivo;
  Deck.Volume := EnsureRange(AVolInicial, 0, 100);
  FSlideStage.ConfigurarPerfilSlot(SIdx, FActiveProfile);
  if not Deck.CarregarCameraParaTextura(ADeviceSpec, SIdx,
     FSlideStage.AtualizarFrameStreamBGRA, FSlideStage.Config.PrerollTimeoutMs) then
    Exit;

  FSlideStage.NotificarFrameSlotPronto(SIdx, False);
  Result := True;
end;

procedure TFormExibicao.ConfigurarLoop(ALoop: Boolean);
var
  I: Integer;
begin
  FLoopAtivo := ALoop;
  for I := 0 to 1 do
    if FDecks[I] <> nil then
      FDecks[I].Loop := ALoop;
end;

procedure TFormExibicao.ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);
begin
  FMarkInSeg := AMarkInSeg;
  FMarkOutSeg := AMarkOutSeg;
  if DeckControlavel <> nil then
    DeckControlavel.ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg);
end;

procedure TFormExibicao.DefinirVelocidade(ARate: Double);
begin
  if ARate < 0.25 then ARate := 0.25;
  if ARate > 2.0 then ARate := 2.0;
  FRateAtual := ARate;
  if DeckControlavel <> nil then
    DeckControlavel.SetRate(ARate);
end;

function TFormExibicao.ObterVelocidade: Double;
begin
  Result := FRateAtual;
end;

procedure TFormExibicao.AvancarQuadro;
var
  D: TDirectShowPlayer;
begin
  D := DeckControlavel;
  if (D <> nil) and D.Carregado then
  begin
    D.FrameStep;
    FCachedPlaying := False;
    FCachedPosSeg := D.GetPosicaoSeg;
  end;
end;

function TFormExibicao.GetPlayerEngine: TPlayerEngine;
begin
  Result := FPlayerEngine;
end;

function TFormExibicao.NomeEngineAtiva: string;
var
  D: TDirectShowPlayer;
begin
  D := DeckControlavel;
  if D <> nil then
    Result := D.NomeEngineAtiva
  else
    Result := 'Media Foundation GPU';
end;

procedure TFormExibicao.AtualizarEstadoPlayer;
var
  D: TDirectShowPlayer;
begin
  D := DeckControlavel;
  if (D <> nil) and D.Carregado then
  begin
    if D.VerificarFimDeMidia then
      FFimDeMidiaPendente := True;
    FCachedPlaying := D.EstaTocando;
    FCachedPosSeg := D.GetPosicaoSeg;
    FCachedDurSeg := D.GetDuracaoSeg;
  end
  else
  begin
    FCachedPlaying := False;
    FCachedPosSeg := 0;
    FCachedDurSeg := 0;
  end;

  if Visible and pnlHud.Visible then
  begin
    lblHudTempo.Caption := ObterPosicaoTexto + ' / ' + ObterDuracaoTexto;
    if FCachedPlaying then
    begin
      btnHudPlayPause.Caption := 'Pausar';
      btnHudPlayPause.IconKind := wikPause;
    end
    else
    begin
      btnHudPlayPause.Caption := 'Reproduzir';
      btnHudPlayPause.IconKind := wikPlayMedia;
    end;
    pbHudTimeline.Invalidate;
  end;
end;

procedure TFormExibicao.AtualizarEstadoVLC;
begin
  AtualizarEstadoPlayer;
end;

function TFormExibicao.ConsumirFimDeMidia: Boolean;
begin
  Result := FFimDeMidiaPendente;
  FFimDeMidiaPendente := False;
end;

procedure TFormExibicao.ConfigurarModoControles(const Modo: string);
begin
  FModoControles := Modo;
  if Visible and FVideoAberto then
  begin
    pnlHud.Visible := (LowerCase(Modo) <> 'none');
    FormResize(Self);
  end;
end;

procedure TFormExibicao.ConfigurarMonitor(IndiceMonitor: Integer);
var
  Mon: TMonitor;
begin
  if (IndiceMonitor >= 0) and (IndiceMonitor < Screen.MonitorCount) then
    Mon := Screen.Monitors[IndiceMonitor]
  else
    Mon := Screen.Monitors[0];

  AutoScroll := False;
  BorderStyle := bsNone;
  WindowState := wsNormal;
  FMonitorRect := Rect(Mon.Left, Mon.Top, Mon.Left + Mon.Width, Mon.Top + Mon.Height);
  SetBounds(Mon.Left, Mon.Top, Mon.Width, Mon.Height);
  if FSlideStage <> nil then
    SincronizarPosicaoSlideStage;
  ReposicionarOverlaysAtivos;
end;

procedure TFormExibicao.FormResize(Sender: TObject);
var
  HudH: Integer;
begin
  if (pnlHud <> nil) and pnlHud.Visible then
    HudH := pnlHud.Height
  else
    HudH := 0;

  if pnlVideo <> nil then
  begin
    pnlVideo.SetBounds(0, 0, ClientWidth, ClientHeight - HudH);
    if (FDSPlayer <> nil) and FDSPlayer.Carregado and Visible then
      FDSPlayer.Redimensionar(pnlVideo.ClientWidth, pnlVideo.ClientHeight);
    if FWebBrowserAtivo and (FWebBrowser <> nil) and Visible then
      FWebBrowser.UpdateBounds;
  end;
  if imgExibicao <> nil then
    imgExibicao.SetBounds(0, 0, ClientWidth, ClientHeight - HudH);
  if FSlideStage <> nil then
    SincronizarPosicaoSlideStage;
end;

procedure TFormExibicao.pnlVideoResize(Sender: TObject);
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado and Visible then
    FDSPlayer.Redimensionar(pnlVideo.ClientWidth, pnlVideo.ClientHeight);
  if FWebBrowserAtivo and (FWebBrowser <> nil) and Visible then
    FWebBrowser.UpdateBounds;
end;

procedure TFormExibicao.ExibirImagem(const ACaminho: string);
var
  Snap: TBitmap;
  W, H: Integer;
  ManterDeckOrigem: Boolean;
begin
  FecharWebBrowser;
  ManterDeckOrigem := Visible and FUsandoSlideStage and (FSlideStage <> nil) and
                      FSlideStage.Visible and FSlideStage.TemImagem and FSlideTransPreparada;

  W := Max(1, MonitorWidth);
  H := Max(1, MonitorHeight);
  Snap := ConstruirBitmapDeImagem(ACaminho, W, H);
  if Snap = nil then
  begin
    if not ManterDeckOrigem then
    begin
      FecharTodosDecks;
      FVideoAberto := False;
      Hide;
    end;
    WebErro('N'#227'o foi poss'#237'vel carregar a imagem selecionada:' + #13#10 + ACaminho);
    Exit;
  end;

  try
    tmrLiveCapture.Enabled := False;
    FLiveCapturaAtiva := False;
    FMultiViewAtivo := False;
    if not ManterDeckOrigem then
    begin
      FecharTodosDecks;
      FVideoAberto := False;
    end;
    FHostPainel := nil;
    pnlHud.Visible := False;
    pnlVideo.Visible := False;
    ExibirBitmap(Snap, not (FSlideTransPreparada or FTransicaoPreparada));
  finally
    Snap.Free;
  end;
end;

function TFormExibicao.MonitorWidth: Integer;
begin
  Result := FMonitorRect.Right - FMonitorRect.Left;
  if Result <= 0 then Result := Screen.Width;
end;

function TFormExibicao.MonitorHeight: Integer;
begin
  Result := FMonitorRect.Bottom - FMonitorRect.Top;
  if Result <= 0 then Result := Screen.Height;
end;

procedure TFormExibicao.ExibirBitmap(ABitmap: TBitmap; AAtivarJanela: Boolean);
var
  Flags: UINT;
  AlvoW, AlvoH, DestSlot: Integer;
  ManterDeckOrigem: Boolean;
begin
  if ABitmap = nil then Exit;
  FecharWebBrowser;
  ManterDeckOrigem := Visible and FUsandoSlideStage and (FSlideStage <> nil) and
                      FSlideStage.Visible and FSlideStage.TemImagem and FSlideTransPreparada and
                      (not AAtivarJanela);
  if not ManterDeckOrigem then
  begin
    FecharTodosDecks;
    FVideoAberto := False;
    FCachedPlaying := False;
    FCachedPosSeg := 0;
    FCachedDurSeg := 0;
  end;
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  if ABitmap <> FMultiViewBmp then
  begin
    FMultiViewAtivo := False;
    FMultiViewLiveAtivo := False;
    LimparCamadasMultiView;
  end;
  FHostPainel := nil;

  AlvoW := MonitorWidth;
  AlvoH := MonitorHeight;
  if (Left <> FMonitorRect.Left) or (Top <> FMonitorRect.Top) or
     (Width <> AlvoW) or (Height <> AlvoH) then
  begin
    if Visible then
      SetWindowPos(Handle, 0, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
        SWP_NOZORDER or SWP_NOACTIVATE)
    else
      SetBounds(FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH);
  end;
  GarantirSlideStage;

  DoubleBuffered := False;
  pnlHud.Visible := False;
  pnlVideo.Visible := False;
  imgExibicao.Visible := False;
  FSlideStage.Visible := True;
  FUsandoSlideStage := True;

  if Visible and FSlideTransPreparada and (not AAtivarJanela) then
  begin
    DestSlot := FSlideStage.DestSlotIndex and 1;
    FecharDeckSlot(DestSlot);
    FSlideStage.PrepararDestinoTransicao(ABitmap);
    FPendingDestIdx := DestSlot;
    FTBarPreviewPreloaded := False;
    FDSPlayer := FDecks[DestSlot];
    FVideoAberto := False;
    FCachedPlaying := False;
    FCachedPosSeg := 0;
    FCachedDurSeg := 0;
    ReposicionarOverlaysAtivos;
    Exit;
  end;

  if Visible and FTransicaoPreparada and (FOverlayTransicao <> nil) and (not AAtivarJanela) then
  begin
    FSlideStage.ExibirBitmapImediato(ABitmap);
    ReposicionarOverlaysAtivos;
    FOverlayTransicao.GarantirNoTopo;
    Exit;
  end;

  FSlideTransPreparada := False;
  FTBarPreviewPreloaded := False;
  if (FOverlayTransicao <> nil) and (not FTransAtiva) and (not FTransicaoPreparada) then
    FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));

  FSlideStage.ExibirBitmapImediato(ABitmap);
  if FFTBAtivo then
  begin
    FSlideStage.ExecutarFadeToBlack(True, 0);
    if FOverlayFTB <> nil then
      FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
  end;

  if not Visible then
    Show;

  Flags := SWP_SHOWWINDOW;
  if not AAtivarJanela then
    Flags := Flags or SWP_NOACTIVATE;

  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH, Flags);
  if AAtivarJanela then
    BringToFront;
  FSlideStage.Update;
  ReposicionarOverlaysAtivos;
  if G_VMixCfg.NdiOmtEnabled and NdiOmtBridgeAtivo and NdiOmtBridge.Active then
    NdiOmtBridge.PublicarFrameBitmap(ABitmap);
end;

procedure TFormExibicao.AtualizarFrameBitmapRapido(ABitmap: TBitmap);
begin
  if ABitmap = nil then Exit;
  if Visible and FUsandoSlideStage and (FSlideStage <> nil) and
     FSlideStage.Visible and (not FVideoAberto) and
     (not FSlideTransPreparada) and (not FTransicaoPreparada) and
     (not FTransAtiva) and (not FLiveCapturaAtiva) and (not FFTBAtivo) then
  begin
    FSlideStage.ExibirBitmapImediato(ABitmap);
    if G_VMixCfg.NdiOmtEnabled and NdiOmtBridgeAtivo and NdiOmtBridge.Active then
      NdiOmtBridge.PublicarFrameBitmap(ABitmap);
    Exit;
  end;
  ExibirBitmap(ABitmap, False);
end;

procedure TFormExibicao.TransicionarParaBitmap(ABitmap: TBitmap;
  AStyle: TVMixTransitionStyle; ADuracaoMs: Integer; AAtivarJanela: Boolean);
var
  AlvoW, AlvoH, DestSlot: Integer;
  Snap: TBitmap;
  PodeGpuDireto: Boolean;
begin
  if ABitmap = nil then Exit;

  { Primeira exibicao, Corte Seco ou duracao zero: exibe imediato sem flickering }
  if (not Visible) or (AStyle = vtsCut) or (ADuracaoMs <= 0) or AAtivarJanela then
  begin
    ExibirBitmap(ABitmap, AAtivarJanela);
    Exit;
  end;

  PodeGpuDireto := FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.Visible and
                   FSlideStage.TemImagem and (not FLiveCapturaAtiva);

  if not PodeGpuDireto then
  begin
    Snap := CapturarRegiao(ObterRectAlvoAtivo);
    try
      FecharTodosDecks;
      FVideoAberto := False;
      FCachedPlaying := False;
      FCachedPosSeg := 0;
      FCachedDurSeg := 0;
      tmrLiveCapture.Enabled := False;
      FLiveCapturaAtiva := False;

      AlvoW := MonitorWidth;
      AlvoH := MonitorHeight;
      SetBounds(FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH);
      GarantirSlideStage;
      DoubleBuffered := False;
      pnlHud.Visible := False;
      pnlVideo.Visible := False;
      imgExibicao.Visible := False;
      FSlideStage.Visible := True;
      FUsandoSlideStage := True;
      if Snap <> nil then
        FSlideStage.ExibirBitmapImediato(Snap);
    finally
      Snap.Free;
    end;
  end
  else
  begin
    AlvoW := MonitorWidth;
    AlvoH := MonitorHeight;
    if (Left <> FMonitorRect.Left) or (Top <> FMonitorRect.Top) or
       (Width <> AlvoW) or (Height <> AlvoH) then
      SetWindowPos(Handle, 0, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
        SWP_NOZORDER or SWP_NOACTIVATE);
    GarantirSlideStage;
    DoubleBuffered := False;
    pnlHud.Visible := False;
    pnlVideo.Visible := False;
    imgExibicao.Visible := False;
    FSlideStage.Visible := True;
    FUsandoSlideStage := True;

    { Mantem eventual deck de video em ProgSlot vivo ate WM_STAGE_TRANS_DONE }
    DestSlot := FSlideStage.DestSlotIndex and 1;
    FecharDeckSlot(DestSlot);
    FPendingDestIdx := DestSlot;
    FTBarPreviewPreloaded := False;
    FDSPlayer := FDecks[DestSlot];
    FVideoAberto := False;
    FCachedPlaying := False;
    FCachedPosSeg := 0;
    FCachedDurSeg := 0;
  end;

  if ABitmap <> FMultiViewBmp then
    FMultiViewAtivo := False;
  FHostPainel := nil;
  FSlideTransPreparada := False;

  if (FOverlayTransicao <> nil) and (not FTransAtiva) then
    FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
  if FFTBAtivo then
  begin
    FSlideStage.ExecutarFadeToBlack(True, 0);
    if FOverlayFTB <> nil then
      FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
  end;

  FSlideStage.TransicionarParaBitmap(ABitmap, AStyle, ADuracaoMs);
  ReposicionarOverlaysAtivos;
end;

procedure TFormExibicao.ExibirVideo(const ACaminho: string; AStartSec: Double);
var
  StartPos: Double;
  Snap: TBitmap;
  R: TRect;
  AlvoW, AlvoH, TargetSlot, VolInit: Integer;
  UsarStageGPU, DestEmTransicao: Boolean;
begin
  FecharWebBrowser;
  GarantirSlideStage;
  UsarStageGPU := FSlideStage.Config.VideoModoGPU;

  if UsarStageGPU then
  begin
    DestEmTransicao := Visible and FUsandoSlideStage and (FSlideStage <> nil) and
                       FSlideStage.Visible and FSlideStage.TemImagem and FSlideTransPreparada;

    if not DestEmTransicao then
    begin
      if (FSlideStage <> nil) and FSlideStage.Visible and (not FTransicaoPreparada) then
        FSlideStage.PararTransicoes(False);
      FecharTodosDecks;
      TargetSlot := FSlideStage.ProgSlotIndex and 1;
      VolInit := FVolumeAtual;
    end
    else
    begin
      TargetSlot := FSlideStage.DestSlotIndex and 1;
      if (FDecks[FActiveDeckIdx and 1] <> nil) and FDecks[FActiveDeckIdx and 1].Carregado then
        VolInit := 0
      else
        VolInit := FVolumeAtual;
    end;

    tmrLiveCapture.Enabled := False;
    FLiveCapturaAtiva := False;
    FMultiViewAtivo := False;
    FHostPainel := nil;
    FUltimoCaminhoVideo := ACaminho;
    FFimDeMidiaPendente := False;
    FTBarPreviewPreloaded := False;

    AlvoW := Max(1, MonitorWidth);
    AlvoH := Max(1, MonitorHeight);
    if (Left <> FMonitorRect.Left) or (Top <> FMonitorRect.Top) or
       (Width <> AlvoW) or (Height <> AlvoH) then
    begin
      if Visible then
        SetWindowPos(Handle, 0, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
          SWP_NOZORDER or SWP_NOACTIVATE)
      else
        SetBounds(FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH);
    end;

    DoubleBuffered := False;
    imgExibicao.Visible := False;
    pnlVideo.Visible := False;
    pnlHud.Visible := (LowerCase(FModoControles) <> 'none');
    FSlideStage.Visible := True;
    FUsandoSlideStage := True;
    SincronizarPosicaoSlideStage;

    StartPos := AStartSec;
    if (StartPos <= 0) and (FMarkInSeg > 0) then
      StartPos := FMarkInSeg;

    if CarregarVideoNoSlot(TargetSlot, ACaminho, StartPos, False, VolInit) then
    begin
      FSlideStage.VincularStreamSlot(TargetSlot, FDecks[TargetSlot].PuxarQuadroParaTextura,
        not DestEmTransicao);
      if DestEmTransicao then
      begin
        FPendingDestIdx := TargetSlot;
        FDSPlayer := FDecks[TargetSlot];
      end
      else
      begin
        FActiveDeckIdx := TargetSlot;
        FPendingDestIdx := -1;
        FDSPlayer := FDecks[TargetSlot];
        if (FOverlayTransicao <> nil) and (not FTransAtiva) and (not FTransicaoPreparada) then
          FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
      end;

      FVideoAberto := True;
      FCachedPlaying := True;
      FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
      FCachedPosSeg := StartPos;

      if FFTBAtivo then
      begin
        FSlideStage.ExecutarFadeToBlack(True, 0);
        if FOverlayFTB <> nil then
          FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
      end;

      if not Visible then
      begin
        Show;
        SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
          SWP_SHOWWINDOW or SWP_NOACTIVATE);
      end
      else if (not DestEmTransicao) and FTransicaoPreparada and (FOverlayTransicao <> nil) then
        FOverlayTransicao.GarantirNoTopo;

      ReposicionarOverlaysAtivos;
      Exit;
    end;
  end;

  if FSlideTransPreparada and (FSlideStage <> nil) and FUsandoSlideStage and FSlideStage.TemImagem then
  begin
    GarantirOverlaysCriados;
    R := ObterRectAlvoAtivo;
    Snap := TBitmap.Create;
    if FSlideStage.CopiarCenaAtualParaBitmap(Snap) then
    begin
      FOverlayTransicao.DefinirSnapshot(Snap);
      FOverlayTransicao.DefinirAlpha(255, R);
      FTransicaoPreparada := True;
    end
    else
      Snap.Free;
    FSlideTransPreparada := False;
  end;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;

  if FFTBAtivo then
  begin
    GarantirOverlaysCriados;
    FOverlayFTB.DefinirAlpha(255, ObterRectAlvoAtivo);
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FecharTodosDecks;
  FActiveDeckIdx := 0;
  FDSPlayer := FDecks[0];
  FHostPainel := nil;
  FUltimoCaminhoVideo := ACaminho;
  FFimDeMidiaPendente := False;
  DoubleBuffered := False;
  imgExibicao.Visible := False;
  pnlVideo.Visible := True;
  pnlHud.Visible := (LowerCase(FModoControles) <> 'none');

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
    SWP_SHOWWINDOW or SWP_NOACTIVATE);
  FormResize(Self);

  FDSPlayer.ConfigurarCorteInOut(FMarkInSeg, FMarkOutSeg);
  if FDSPlayer.CarregarArquivo(ACaminho, pnlVideo.Handle) then
  begin
    FDSPlayer.Loop := FLoopAtivo;
    FDSPlayer.Volume := FVolumeAtual;
    FDSPlayer.Mudo := FMudoAtivo;
    FDSPlayer.Rate := FRateAtual;
    StartPos := AStartSec;
    if (StartPos <= 0) and (FMarkInSeg > 0) then
      StartPos := FMarkInSeg;
    if StartPos > 0 then
      FDSPlayer.SetPosicaoSeg(StartPos);
    FDSPlayer.Play;
    FVideoAberto := True;
    FCachedPlaying := True;
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
    FCachedPosSeg := StartPos;
    ReposicionarOverlaysAtivos;
  end
  else
  begin
    FVideoAberto := False;
    FCachedPlaying := False;
    if not Application.Terminated then
      WebErro('N'#227'o foi poss'#237'vel decodificar o arquivo de v'#237'deo na GPU:' + #13#10 + ACaminho);
  end;
end;

procedure TFormExibicao.ExibirVideoEmPainel(const ACaminho: string; APainelDestino: TWinControl; AStartSec: Double);
var
  StartPos: Double;
begin
  FecharWebBrowser;
  FecharTodosDecks;
  if FSlideStage <> nil then
    FSlideStage.Visible := False;
  FUsandoSlideStage := False;
  Hide;
  if APainelDestino = nil then
  begin
    ExibirVideo(ACaminho, AStartSec);
    Exit;
  end;

  FActiveDeckIdx := 0;
  FDSPlayer := FDecks[0];
  FHostPainel := APainelDestino;
  FUltimoCaminhoVideo := ACaminho;
  FFimDeMidiaPendente := False;
  APainelDestino.Visible := True;
  if APainelDestino.Parent <> nil then
    APainelDestino.Parent.Realign;
  APainelDestino.HandleNeeded;
  if APainelDestino.HandleAllocated then
    UpdateWindow(APainelDestino.Handle);

  FDSPlayer.ConfigurarCorteInOut(FMarkInSeg, FMarkOutSeg);
  if FDSPlayer.CarregarArquivo(ACaminho, APainelDestino.Handle) then
  begin
    FDSPlayer.Loop := FLoopAtivo;
    FDSPlayer.Volume := FVolumeAtual;
    FDSPlayer.Mudo := FMudoAtivo;
    FDSPlayer.Rate := FRateAtual;
    StartPos := AStartSec;
    if (StartPos <= 0) and (FMarkInSeg > 0) then
      StartPos := FMarkInSeg;
    if StartPos > 0 then
      FDSPlayer.SetPosicaoSeg(StartPos);
    FDSPlayer.Play;
    FVideoAberto := True;
    FCachedPlaying := True;
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
    FCachedPosSeg := StartPos;
    ReposicionarOverlaysAtivos;
  end
  else
  begin
    FVideoAberto := False;
    FCachedPlaying := False;
    if not Application.Terminated then
      WebErro('N'#227'o foi poss'#237'vel decodificar o arquivo de v'#237'deo na GPU:' + #13#10 + ACaminho);
  end;
end;

procedure TFormExibicao.TransferirVideoParaTelao;
var
  PosAtual: Double;
  Caminho: string;
  EraTocando: Boolean;
begin
  if (not FVideoAberto) or (FUltimoCaminhoVideo = '') then Exit;

  { Compositor docado no Program: so volta para o telao, sem reabrir (video continua
    exatamente de onde esta, no mesmo estado). }
  if (FStageDocadoEm <> 0) and FUsandoSlideStage and (FSlideStage <> nil) then
  begin
    DesdocarStage;
    FHostPainel := nil;
    Show;
    SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
      Max(1, MonitorWidth), Max(1, MonitorHeight), SWP_SHOWWINDOW or SWP_NOACTIVATE);
    SincronizarPosicaoSlideStage;
    ReposicionarOverlaysAtivos;
    Exit;
  end;

  PosAtual := ObterPosicaoSegundos;
  EraTocando := EstaReproduzindo;
  Caminho := FUltimoCaminhoVideo;
  ExibirVideo(Caminho, PosAtual);
  { ExibirVideo sempre da Play: video pausado continua pausado ao trocar de saida }
  if FVideoAberto and (not EraTocando) then
    PausarVideo;
end;

procedure TFormExibicao.TransferirVideoParaPainel(APainelDestino: TWinControl);
var
  PosAtual: Double;
  Caminho: string;
  EraTocando: Boolean;
begin
  if (not FVideoAberto) or (FUltimoCaminhoVideo = '') or (APainelDestino = nil) then
  begin
    Hide;
    Exit;
  end;
  { Video no compositor GPU do telao e sem transicao em andamento: move o compositor para
    o monitor do Program em vez de reabrir o arquivo (sem piscar, como no vMix). }
  if Visible and FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.Visible and
     (not FTransAtiva) and (not FTransicaoPreparada) and (not FSlideTransPreparada) and
     (FPendingDestIdx < 0) then
  begin
    if DocarStageNoPainel(APainelDestino) then
      Exit;
  end;

  PosAtual := ObterPosicaoSegundos;
  EraTocando := EstaReproduzindo;
  Caminho := FUltimoCaminhoVideo;
  Hide;
  ExibirVideoEmPainel(Caminho, APainelDestino, PosAtual);
  if FVideoAberto and (not EraTocando) then
    PausarVideo;
end;

{ Transicoes Reais de Video vMix Pro }

procedure TFormExibicao.CapturarCenaParaTransicao;
var
  R: TRect;
  Snap: TBitmap;
  W, H: Integer;
  EraTransAtiva: Boolean;
begin
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := False;
  EraTransAtiva := FTransAtiva;
  FTransAtiva := False;
  AtualizarTimerAltaPrecisao;

  if Visible and FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.Visible and
     FSlideStage.TemImagem and (not FLiveCapturaAtiva) then
  begin
    FSlideStage.CapturarCenaAtualComoOrigem;
    FActiveDeckIdx := FSlideStage.ProgSlotIndex and 1;
    FPendingDestIdx := -1;
    FTBarPreviewPreloaded := False;
    FDSPlayer := FDecks[FActiveDeckIdx];
    FSlideTransPreparada := True;
    FTransicaoPreparada := False;
    if FOverlayTransicao <> nil then
      FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
    Exit;
  end;

  if (not Visible) and
     ((FHostPainel = nil) or (not FHostPainel.HandleAllocated) or (not IsWindowVisible(FHostPainel.Handle))) and
     ((FHostPainelPadrao = nil) or (not FHostPainelPadrao.HandleAllocated) or (not IsWindowVisible(FHostPainelPadrao.Handle))) then
  begin
    FSlideTransPreparada := False;
    FTransicaoPreparada := False;
    Exit;
  end;

  GarantirOverlaysCriados;
  FSlideTransPreparada := False;
  FTBarPreviewPreloaded := False;
  R := ObterRectAlvoAtivo;
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then Exit;

  if Visible and (not FVideoAberto) and (not FLiveCapturaAtiva) and
     (not EraTransAtiva) and (not FFTBAtivo) and (not AlgumOverlayCanalAtivo) and
     imgExibicao.Visible and (imgExibicao.Picture.Graphic <> nil) and
     (not imgExibicao.Picture.Graphic.Empty) then
  begin
    Snap := TBitmap.Create;
    CapturarImagemAtualExibicao(Snap, W, H);
  end
  else
    Snap := CapturarRegiao(R);

  FOverlayTransicao.DefinirSnapshot(Snap);
  FOverlayTransicao.DefinirAlpha(255, R);
  FTransicaoPreparada := True;
end;

procedure TFormExibicao.PrepararPreviewParaTransicao(const ATipo, ACaminho: string;
  ABitmapPreview: TBitmap; AStartSec, AMarkIn, AMarkOut, ARate: Double; ALoop: Boolean);
var
  TipoUp, Spec: string;
  DestSlot: Integer;
  BmpDest: TBitmap;
  SavedIn, SavedOut, SavedRate: Double;
  SavedLoop: Boolean;
  StartPos: Double;
  OkPreload: Boolean;
  U: string;
begin
  FTBarPreviewPreloaded := False;
  TipoUp := UpperCase(Trim(ATipo));
  Spec := Trim(ACaminho);

  if (not Visible) or (not FUsandoSlideStage) or (FSlideStage = nil) or
     (not FSlideStage.Visible) or (not FSlideStage.TemImagem) or FLiveCapturaAtiva then
  begin
    CapturarCenaParaTransicao;
    Exit;
  end;

  U := UpperCase(Spec);
  if ((Pos('TELA://', U) = 1) or (Pos('JANELA://', U) = 1) or
      (Pos('NDI://', U) = 1) or (Pos('OMT://', U) = 1)) then
  begin
    CapturarCenaParaTransicao;
    Exit;
  end;

  if (TipoUp <> 'IMAGEM') and ((not FSlideStage.Config.VideoModoGPU) or (not FSlideStage.Config.PreloadPreviewTBar)) then
  begin
    CapturarCenaParaTransicao;
    Exit;
  end;

  FSlideStage.CapturarCenaAtualComoOrigem;
  FActiveDeckIdx := FSlideStage.ProgSlotIndex and 1;
  FDSPlayer := FDecks[FActiveDeckIdx];
  DestSlot := FSlideStage.DestSlotIndex and 1;
  FecharDeckSlot(DestSlot);
  FPendingDestIdx := -1;

  OkPreload := False;
  if TipoUp = 'IMAGEM' then
  begin
    BmpDest := nil;
    if (Spec <> '') and ArquivoExisteFast(Spec) then
      BmpDest := ConstruirBitmapDeImagem(Spec, MonitorWidth, MonitorHeight);
    if (BmpDest <> nil) or (ABitmapPreview <> nil) then
    begin
      try
        if BmpDest <> nil then
          FSlideStage.PrepararDestinoTransicao(BmpDest)
        else
          FSlideStage.PrepararDestinoTransicao(ABitmapPreview);
        OkPreload := True;
      finally
        BmpDest.Free;
      end;
    end;
  end
  else if SameText(Copy(Spec, 1, 9), 'CAMERA://') then
  begin
    if CarregarCameraNoSlot(DestSlot, Spec, 0) then
    begin
      FSlideStage.VincularStreamSlot(DestSlot, FDecks[DestSlot].PuxarQuadroParaTextura, False);
      OkPreload := True;
    end;
  end
  else if SameText(TipoUp, 'VIDEO') and (Pos('CAMERA://', U) <> 1) then
  begin
    SavedIn := FMarkInSeg;
    SavedOut := FMarkOutSeg;
    SavedRate := FRateAtual;
    SavedLoop := FLoopAtivo;
    try
      FMarkInSeg := AMarkIn;
      FMarkOutSeg := AMarkOut;
      if ARate > 0 then FRateAtual := ARate else FRateAtual := 1.0;
      FLoopAtivo := ALoop;

      StartPos := AStartSec;
      if (StartPos <= 0) and (AMarkIn > 0) then
        StartPos := AMarkIn;

      if CarregarVideoNoSlot(DestSlot, Spec, StartPos, False, 0) then
      begin
        FSlideStage.VincularStreamSlot(DestSlot, FDecks[DestSlot].PuxarQuadroParaTextura, False);
        OkPreload := True;
      end;
    finally
      FMarkInSeg := SavedIn;
      FMarkOutSeg := SavedOut;
      FRateAtual := SavedRate;
      FLoopAtivo := SavedLoop;
    end;
  end;

  if OkPreload then
  begin
    FPendingDestIdx := DestSlot;
    FTBarPreviewPreloaded := True;
    FSlideTransPreparada := True;
    FTransicaoPreparada := False;
    if FOverlayTransicao <> nil then
      FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
  end
  else
    CapturarCenaParaTransicao;
end;

procedure TFormExibicao.AplicarTransicaoTBar(Pct0a100: Integer; AStyle: TVMixTransitionStyle);
var
  R: TRect;
  Snap: TBitmap;
begin
  if FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.Visible and
     FTBarPreviewPreloaded and FSlideTransPreparada then
  begin
    FSlideStage.AplicarProgressoManual(Pct0a100, AStyle);
    Exit;
  end;

  R := ObterRectAlvoAtivo;
  if FSlideTransPreparada and (FSlideStage <> nil) and FUsandoSlideStage then
  begin
    GarantirOverlaysCriados;
    Snap := TBitmap.Create;
    if FSlideStage.CopiarCenaAtualParaBitmap(Snap) then
    begin
      FOverlayTransicao.DefinirSnapshot(Snap);
      FOverlayTransicao.DefinirAlpha(255, R);
      FTransicaoPreparada := True;
    end
    else
      Snap.Free;
    FSlideTransPreparada := False;
  end;

  if FOverlayTransicao = nil then Exit;
  FOverlayTransicao.AplicarProgressoTransicao(Pct0a100, AStyle, R);
end;

procedure TFormExibicao.ConfirmarTransicaoTBar(AVolumeAlvo: Integer);
var
  OldIdx: Integer;
begin
  if (FSlideStage = nil) or (not FUsandoSlideStage) or (not FTBarPreviewPreloaded) then
  begin
    FTBarPreviewPreloaded := False;
    FSlideTransPreparada := False;
    Exit;
  end;

  OldIdx := FSlideStage.ConfirmarPromocaoSlot;
  FActiveDeckIdx := FSlideStage.ProgSlotIndex and 1;
  if (OldIdx >= 0) and (OldIdx <= 1) and (OldIdx <> FActiveDeckIdx) then
    FecharDeckSlot(OldIdx);

  FPendingDestIdx := -1;
  FTBarPreviewPreloaded := False;
  FSlideTransPreparada := False;
  FDSPlayer := FDecks[FActiveDeckIdx];
  FVolumeAtual := EnsureRange(AVolumeAlvo, 0, 100);

  if (FDSPlayer <> nil) and FDSPlayer.Carregado then
  begin
    FDSPlayer.Mudo := FMudoAtivo;
    FDSPlayer.Volume := FVolumeAtual;
    FUltimoCaminhoVideo := FDSPlayer.Caminho;
    FRateAtual := FDSPlayer.Rate;
    FMarkInSeg := FDSPlayer.MarkInSeg;
    FMarkOutSeg := FDSPlayer.MarkOutSeg;
    FLoopAtivo := FDSPlayer.Loop;
    FVideoAberto := True;
    FCachedPlaying := FDSPlayer.EstaTocando;
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
    FCachedPosSeg := FDSPlayer.GetPosicaoSeg;
  end
  else
  begin
    FVideoAberto := False;
    FCachedPlaying := False;
    FCachedDurSeg := 0;
    FCachedPosSeg := 0;
  end;
  FFimDeMidiaPendente := False;
end;

procedure TFormExibicao.CancelarTransicaoTBar;
var
  CancelIdx: Integer;
begin
  if (FSlideStage <> nil) and FUsandoSlideStage and FTBarPreviewPreloaded then
  begin
    CancelIdx := FSlideStage.CancelarSlotDestino;
    FActiveDeckIdx := FSlideStage.ProgSlotIndex and 1;
    if (CancelIdx >= 0) and (CancelIdx <= 1) and (CancelIdx <> FActiveDeckIdx) then
      FecharDeckSlot(CancelIdx);
    FDSPlayer := FDecks[FActiveDeckIdx];
    if (FDSPlayer <> nil) and FDSPlayer.Carregado and (not FMudoAtivo) then
      FDSPlayer.Volume := FVolumeAtual;
  end;
  FPendingDestIdx := -1;
  FTBarPreviewPreloaded := False;
  FSlideTransPreparada := False;
end;

procedure TFormExibicao.DefinirVolumeTransicao(AVolProg0a100, AVolDest0a100: Integer);
var
  ProgD, DestD: TDirectShowPlayer;
begin
  if FMudoAtivo then Exit;
  if (FPendingDestIdx >= 0) and (FPendingDestIdx <= 1) and (FPendingDestIdx <> FActiveDeckIdx) then
  begin
    ProgD := FDecks[FActiveDeckIdx and 1];
    DestD := FDecks[FPendingDestIdx];
    if (ProgD <> nil) and ProgD.Carregado then
      ProgD.Volume := EnsureRange(AVolProg0a100, 0, 100);
    if (DestD <> nil) and DestD.Carregado then
      DestD.Volume := EnsureRange(AVolDest0a100, 0, 100);
  end
  else
  begin
    DestD := FDecks[FActiveDeckIdx and 1];
    if (DestD <> nil) and DestD.Carregado then
    begin
      FVolumeAtual := EnsureRange(AVolDest0a100, 0, 100);
      DestD.Volume := FVolumeAtual;
    end;
  end;
end;

function TFormExibicao.TemTransicaoTBarPrecarregada: Boolean;
begin
  Result := FTBarPreviewPreloaded and FUsandoSlideStage and (FSlideStage <> nil) and
            FSlideStage.Visible and FSlideTransPreparada;
end;

function TFormExibicao.TemDeckSainteAtivo: Boolean;
var
  ProgD: TDirectShowPlayer;
begin
  ProgD := FDecks[FActiveDeckIdx and 1];
  Result := (FPendingDestIdx >= 0) and (FPendingDestIdx <= 1) and
            (FPendingDestIdx <> FActiveDeckIdx) and (ProgD <> nil) and ProgD.Carregado;
end;

procedure TFormExibicao.ExecutarTransicaoSuave(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
begin
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := False;
  FTransAtiva := False;
  FTransicaoPreparada := False;
  FTBarPreviewPreloaded := False;

  if FSlideTransPreparada and (FSlideStage <> nil) and FUsandoSlideStage and (not FLiveCapturaAtiva) then
  begin
    FSlideTransPreparada := False;
    AtualizarTimerAltaPrecisao;
    if FOverlayTransicao <> nil then
      FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
    FSlideStage.IniciarTransicaoPreparada(AStyle, ADuracaoMs);
    Exit;
  end;
  FSlideTransPreparada := False;

  if (FOverlayTransicao = nil) or (AStyle = vtsCut) or (ADuracaoMs <= 0) then
  begin
    AtualizarTimerAltaPrecisao;
    if FOverlayTransicao <> nil then
      FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
    Exit;
  end;

  FTransStyle := AStyle;
  FTransDuracaoMs := ADuracaoMs;
  if FTransQPFreq <= 0 then
    QueryPerformanceFrequency(FTransQPFreq);
  QueryPerformanceCounter(FTransInicioQPC);
  FTransInicioTick := GetTickCount;
  FTransAtiva := True;
  AtualizarTimerAltaPrecisao;

  FOverlayTransicao.AplicarProgressoFracao(0.0, FTransStyle, ObterRectAlvoAtivo);
  if FTmrTransicao <> nil then
  begin
    FTmrTransicao.Interval := 10;
    FTmrTransicao.Enabled := True;
  end;
end;

procedure TFormExibicao.OnTimerTransicao(Sender: TObject);
var
  NowQPC: Int64;
  ElapsedMs, Frac: Double;
  R: TRect;
begin
  if (not FTransAtiva) or (FOverlayTransicao = nil) then
  begin
    if FTmrTransicao <> nil then
      FTmrTransicao.Enabled := False;
    FTransAtiva := False;
    AtualizarTimerAltaPrecisao;
    Exit;
  end;

  R := ObterRectAlvoAtivo;
  if FTransQPFreq > 0 then
  begin
    QueryPerformanceCounter(NowQPC);
    ElapsedMs := ((NowQPC - FTransInicioQPC) * 1000.0) / FTransQPFreq;
  end
  else
    ElapsedMs := GetTickCount - FTransInicioTick;

  if (FTransDuracaoMs <= 0) or (ElapsedMs >= FTransDuracaoMs) then
  begin
    if FTmrTransicao <> nil then
      FTmrTransicao.Enabled := False;
    FTransAtiva := False;
    AtualizarTimerAltaPrecisao;
    FOverlayTransicao.DefinirAlpha(0, R);
    Exit;
  end;

  Frac := ElapsedMs / FTransDuracaoMs;
  if Frac < 0.0 then Frac := 0.0 else if Frac > 1.0 then Frac := 1.0;
  FOverlayTransicao.AplicarProgressoFracao(Frac, FTransStyle, R);
end;

procedure TFormExibicao.ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);
var
  R: TRect;
  Alvo: Byte;
begin
  FFTBAtivo := AAtivar;
  if AAtivar then Alvo := 255 else Alvo := 0;

  if FTmrFTB <> nil then
    FTmrFTB.Enabled := False;
  FFTBAnimAtivo := False;

  if Visible and FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.Visible and
     (not FLiveCapturaAtiva) then
  begin
    AtualizarTimerAltaPrecisao;
    FFTBAlphaAtual := Alvo;
    if FOverlayFTB <> nil then
      FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
    FSlideStage.ExecutarFadeToBlack(AAtivar, ADuracaoMs);
    Exit;
  end;

  GarantirOverlaysCriados;
  R := ObterRectAlvoAtivo;
  FOverlayFTB.LimparSnapshot;

  if ADuracaoMs <= 0 then
  begin
    AtualizarTimerAltaPrecisao;
    FFTBAlphaAtual := Alvo;
    FOverlayFTB.DefinirAlpha(Alvo, R);
    Exit;
  end;

  FFTBAlphaInicio := FFTBAlphaAtual;
  FFTBAlphaAlvo := Alvo;
  FFTBInicioTick := GetTickCount;
  FFTBDuracaoMs := ADuracaoMs;
  FFTBAnimAtivo := True;
  AtualizarTimerAltaPrecisao;
  if FTmrFTB <> nil then
  begin
    FTmrFTB.Interval := 10;
    FTmrFTB.Enabled := True;
  end;
end;

procedure TFormExibicao.OnTimerFTB(Sender: TObject);
var
  Elapsed: Cardinal;
  Frac, S: Double;
  AlphaVal: Byte;
  R: TRect;
begin
  if (not FFTBAnimAtivo) or (FOverlayFTB = nil) then
  begin
    if FTmrFTB <> nil then
      FTmrFTB.Enabled := False;
    FFTBAnimAtivo := False;
    AtualizarTimerAltaPrecisao;
    Exit;
  end;

  R := ObterRectAlvoAtivo;
  Elapsed := GetTickCount - FFTBInicioTick;
  if (FFTBDuracaoMs <= 0) or (Integer(Elapsed) >= FFTBDuracaoMs) then
  begin
    if FTmrFTB <> nil then
      FTmrFTB.Enabled := False;
    FFTBAnimAtivo := False;
    AtualizarTimerAltaPrecisao;
    FFTBAlphaAtual := FFTBAlphaAlvo;
    FOverlayFTB.DefinirAlpha(FFTBAlphaAtual, R);
    Exit;
  end;

  Frac := Elapsed / FFTBDuracaoMs;
  if Frac < 0 then Frac := 0 else if Frac > 1 then Frac := 1;
  S := CurvaEasePowerPoint(Frac, stcCosine);
  AlphaVal := Byte(Round(FFTBAlphaInicio + (FFTBAlphaAlvo - FFTBAlphaInicio) * S));
  FFTBAlphaAtual := AlphaVal;
  FOverlayFTB.DefinirAlpha(AlphaVal, R);
end;

{ Canais de Overlay vMix Pro (1 a 4) }

function TFormExibicao.AlternarOverlayCanal(ACanal: Integer; const ATitulo, ATipo, ACaminho: string; AIdMateria: Integer): Boolean;
var
  R: TRect;
  MesmoItem: Boolean;
begin
  Result := False;
  if (ACanal < 1) or (ACanal > 4) then Exit;
  GarantirOverlaysCriados;

  MesmoItem := False;
  if FOverlays[ACanal].Ativo then
  begin
    if AIdMateria > 0 then
      MesmoItem := (FOverlays[ACanal].IdMateria = AIdMateria)
    else
      MesmoItem := SameText(FOverlays[ACanal].Caminho, ACaminho) and
                   SameText(FOverlays[ACanal].Titulo, ATitulo);
  end;

  if MesmoItem then
  begin
    FOverlays[ACanal].DesativarOverlay(False);
    Result := False;
  end
  else
  begin
    R := ObterRectAlvoAtivo;
    FOverlays[ACanal].AtivarOverlay(ATitulo, ATipo, ACaminho, R, AIdMateria);
    Result := True;
  end;
end;

procedure TFormExibicao.DesativarOverlayCanal(ACanal: Integer);
begin
  if (ACanal >= 1) and (ACanal <= 4) and (FOverlays[ACanal] <> nil) then
    FOverlays[ACanal].DesativarOverlay(False);
end;

procedure TFormExibicao.DesativarTodosOverlays;
var
  I: Integer;
begin
  for I := 1 to 4 do
    if FOverlays[I] <> nil then
      FOverlays[I].DesativarOverlay(csDestroying in ComponentState);
end;

function TFormExibicao.OverlayCanalAtivo(ACanal: Integer): Boolean;
begin
  Result := (ACanal >= 1) and (ACanal <= 4) and (FOverlays[ACanal] <> nil) and FOverlays[ACanal].Ativo;
end;

function TFormExibicao.TituloOverlayCanal(ACanal: Integer): string;
begin
  if OverlayCanalAtivo(ACanal) then
    Result := FOverlays[ACanal].Titulo
  else
    Result := '';
end;

function TFormExibicao.IdMateriaOverlayCanal(ACanal: Integer): Integer;
begin
  if OverlayCanalAtivo(ACanal) then
    Result := FOverlays[ACanal].IdMateria
  else
    Result := 0;
end;

procedure TFormExibicao.DescartarQuadrosEspelho;
begin
  if FEspelhoCaptura <> nil then
    FEspelhoCaptura.Descartar;
end;

function TFormExibicao.CopiarQuadroAtualProgram(ADest: TBitmap; MaxW, MaxH: Integer): Boolean;
var
  RTela: TRect;
  TW, TH: Integer;
begin
  Result := False;
  if ADest = nil then Exit;
  TW := EnsureRange(MaxW, 96, 480);
  TH := EnsureRange(MaxH, 54, 270);

  if FUsandoSlideStage and (FSlideStage <> nil) and FSlideStage.TemImagem then
  begin
    Result := FSlideStage.CopiarCenaReduzidaParaBitmap(ADest, TW, TH);
    Exit;
  end;

  if Visible and (pnlVideo <> nil) and pnlVideo.Visible and pnlVideo.HandleAllocated then
  begin
    { Copiar a tela custa ~33 ms por quadro (espera o compositor do Windows). Isso agora
      roda na thread TEspelhoCaptura: aqui so pede o proximo quadro e devolve o ultimo
      pronto, sem travar a interface. O primeiro pedido ainda nao tem quadro (False). }
    if GetWindowRect(pnlVideo.Handle, RTela) then
    begin
      if FEspelhoCaptura = nil then
        FEspelhoCaptura := TEspelhoCaptura.Create;
      FEspelhoCaptura.Solicitar(RTela, TW, TH);
      Result := FEspelhoCaptura.CopiarUltimoQuadro(ADest);
    end;
  end
  else if Visible and (imgExibicao <> nil) and imgExibicao.Visible and
          (imgExibicao.Picture.Graphic <> nil) and (not imgExibicao.Picture.Graphic.Empty) then
  begin
    ADest.PixelFormat := pf24bit;
    ADest.Width := TW;
    ADest.Height := TH;
    ADest.Canvas.Brush.Color := clBlack;
    ADest.Canvas.FillRect(Rect(0, 0, TW, TH));
    SetStretchBltMode(ADest.Canvas.Handle, HALFTONE);
    ADest.Canvas.StretchDraw(Rect(0, 0, TW, TH), imgExibicao.Picture.Graphic);
    Result := True;
  end;
end;

procedure TFormExibicao.PararExibicao(ALimparOverlays: Boolean);
begin
  DescartarQuadrosEspelho; { o espelho nunca mostra o que acabou de sair do ar }
  FecharWebBrowser;
  tmrLiveCapture.Enabled := False;
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := False;
  FTransAtiva := False;
  FTransicaoPreparada := False;
  FSlideTransPreparada := False;
  FTBarPreviewPreloaded := False;
  FUsandoSlideStage := False;
  if FTmrFTB <> nil then
    FTmrFTB.Enabled := False;
  FFTBAnimAtivo := False;
  AtualizarTimerAltaPrecisao;
  FFTBAlphaAtual := 0;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  FLiveSpec := '';
  FFTBAtivo := False;
  FecharTodosDecks;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(True);
    FSlideStage.Visible := False;
  end;
  if FOverlayTransicao <> nil then
    FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
  if FOverlayFTB <> nil then
    FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
  if ALimparOverlays then
    DesativarTodosOverlays;

  FVideoAberto := False;
  FHostPainel := nil;
  FCachedPosSeg := 0;
  FCachedDurSeg := 0;
  FCachedPlaying := False;
  FFimDeMidiaPendente := False;

  if not (csDestroying in ComponentState) then
  begin
    imgExibicao.Picture := nil;
    pnlVideo.Visible := False;
    imgExibicao.Visible := False;
    pnlHud.Visible := False;
  end;
end;

procedure TFormExibicao.ReproduzirVideo;
begin
  if FDSPlayer <> nil then
  begin
    FDSPlayer.Play;
    FCachedPlaying := True;
  end;
end;

procedure TFormExibicao.PausarVideo;
begin
  if FDSPlayer <> nil then
  begin
    FDSPlayer.Pause;
    FCachedPlaying := False;
  end;
end;

procedure TFormExibicao.ContinuarVideo;
begin
  if FDSPlayer <> nil then
  begin
    FDSPlayer.Play;
    FCachedPlaying := True;
  end;
end;

procedure TFormExibicao.PararVideo;
begin
  if FDSPlayer <> nil then
  begin
    FDSPlayer.Stop;
    if FMarkInSeg > 0 then
      FCachedPosSeg := FMarkInSeg
    else
      FCachedPosSeg := 0;
    FCachedPlaying := False;
  end;
end;

procedure TFormExibicao.DefinirPosicao(Segundos: Double);
begin
  if Segundos < 0 then Segundos := 0;
  if (FCachedDurSeg > 0) and (Segundos > FCachedDurSeg) then
    Segundos := FCachedDurSeg;

  FCachedPosSeg := Segundos;
  if FDSPlayer <> nil then
    FDSPlayer.SetPosicaoSeg(Segundos);
end;

procedure TFormExibicao.AvancarPosicao(SegundosDelta: Double);
var
  NovaPos, Dur: Double;
begin
  NovaPos := ObterPosicaoSegundos + SegundosDelta;
  Dur := ObterDuracaoSegundos;
  if NovaPos < 0 then NovaPos := 0;
  if (Dur > 0) and (NovaPos > Dur) then NovaPos := Dur;
  DefinirPosicao(NovaPos);
end;

procedure TFormExibicao.DefinirVolume(Vol: Integer);
begin
  if Vol < 0 then Vol := 0;
  if Vol > 100 then Vol := 100;
  FVolumeAtual := Vol;

  if FDSPlayer <> nil then
    FDSPlayer.Volume := Vol;
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.SetVolumePct(Vol);
end;

procedure TFormExibicao.AlternarMudo;
var
  I: Integer;
begin
  FMudoAtivo := not FMudoAtivo;
  for I := 0 to 1 do
    if FDecks[I] <> nil then
      FDecks[I].Mudo := FMudoAtivo;
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.SetMuted(FMudoAtivo);
end;

function TFormExibicao.ObterPosicaoSegundos: Double;
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado then
    FCachedPosSeg := FDSPlayer.GetPosicaoSeg;
  Result := FCachedPosSeg;
end;

function TFormExibicao.ObterDuracaoSegundos: Double;
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado and (FCachedDurSeg <= 0) then
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
  Result := FCachedDurSeg;
end;

function TFormExibicao.ObterPosicaoTexto: string;
begin
  Result := FormatarTempoSegundos(Round(ObterPosicaoSegundos));
end;

function TFormExibicao.ObterDuracaoTexto: string;
begin
  Result := FormatarTempoSegundos(Round(ObterDuracaoSegundos));
end;

function TFormExibicao.ObterVolume: Integer;
begin
  Result := FVolumeAtual;
end;

function TFormExibicao.EstaMudo: Boolean;
begin
  Result := FMudoAtivo;
end;

function TFormExibicao.EstaReproduzindo: Boolean;
begin
  Result := FCachedPlaying;
end;

function TFormExibicao.VideoAberto: Boolean;
begin
  Result := FVideoAberto;
end;

function TFormExibicao.DuracaoVideo: Double;
begin
  Result := ObterDuracaoSegundos;
end;

{ Controles da Barra HUD no Telao }

procedure TFormExibicao.pbHudTimelinePaint(Sender: TObject);
var
  R, ProgR: TRect;
  Pct: Double;
  ThumbX: Integer;
  C: TCanvas;
  Bmp: TBitmap;
begin
  R := pbHudTimeline.ClientRect;
  if (R.Right <= 0) or (R.Bottom <= 0) then Exit;

  if FCachedDurSeg > 0 then
    Pct := FCachedPosSeg / FCachedDurSeg
  else
    Pct := 0;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf32bit;
    Bmp.Width := R.Right;
    Bmp.Height := R.Bottom;
    C := Bmp.Canvas;

    C.Brush.Color := RGB(15, 23, 42);
    C.Brush.Style := bsSolid;
    C.FillRect(R);

    DrawSmoothRoundRect(C, Rect(0, 4, R.Right, 10), 3, RGB(51, 65, 85), clNone, 0);

    ThumbX := Round(Pct * (R.Right - 14)) + 7;
    ProgR := Rect(0, 4, ThumbX, 10);
    DrawSmoothRoundRect(C, ProgR, 3, RGB(37, 99, 235), clNone, 0);
    DrawCircleGdip(C, ThumbX, 7.0, 5.5, clWhite, RGB(37, 99, 235), 2.0);

    pbHudTimeline.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormExibicao.SeekPorCoordenadaHud(X: Integer);
var
  Pct: Double;
begin
  if (pbHudTimeline.Width <= 0) or (FCachedDurSeg <= 0) then Exit;
  Pct := X / pbHudTimeline.Width;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;
  DefinirPosicao(Pct * FCachedDurSeg);
  pbHudTimeline.Invalidate;
end;

procedure TFormExibicao.pbHudTimelineMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FHudDragging := True;
    SeekPorCoordenadaHud(X);
  end;
end;

procedure TFormExibicao.pbHudTimelineMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FHudDragging then
    SeekPorCoordenadaHud(X);
end;

procedure TFormExibicao.pbHudTimelineMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FHudDragging then
  begin
    FHudDragging := False;
    SeekPorCoordenadaHud(X);
  end;
end;

procedure TFormExibicao.btnHudPlayPauseClick(Sender: TObject);
begin
  if EstaReproduzindo then
    PausarVideo
  else
    ContinuarVideo;
  AtualizarEstadoPlayer;
end;

procedure TFormExibicao.btnHudStopClick(Sender: TObject);
begin
  PararVideo;
  AtualizarEstadoPlayer;
end;

procedure TFormExibicao.btnHudBack10Click(Sender: TObject);
begin
  AvancarPosicao(-10);
  AtualizarEstadoPlayer;
end;

procedure TFormExibicao.btnHudFwd10Click(Sender: TObject);
begin
  AvancarPosicao(10);
  AtualizarEstadoPlayer;
end;

procedure TFormExibicao.btnHudFecharClick(Sender: TObject);
begin
  Close;
end;

procedure TFormExibicao.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnKeyDownExibicao) and (not FVideoAberto) then
  begin
    FOnKeyDownExibicao(Self, Key, Shift);
    if Key = 0 then Exit;
  end;

  if Key = VK_ESCAPE then
    Close
  else if Key = VK_SPACE then
  begin
    if EstaReproduzindo then
      PausarVideo
    else
      ContinuarVideo;
  end
  else if Key = VK_LEFT then
    AvancarPosicao(-10)
  else if Key = VK_RIGHT then
    AvancarPosicao(10)
  else if Key = VK_UP then
    DefinirVolume(ObterVolume + 5)
  else if Key = VK_DOWN then
    DefinirVolume(ObterVolume - 5);
end;

procedure TFormExibicao.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  if ProjectionManagerAtivo and (not ProjectionManager.EncerrandoSilencioso) then
  begin
    { Program do switcher de Materias no ar: sair do fullscreen nao tira nada do ar.
      O dono recolhe a saida para o monitor do Program (de forma assincrona, fora deste
      evento) e e ele quem esconde o telao, mantendo video/web/progresso. }
    if Assigned(FOnPedirRecolherTelao) and ProjectionManager.EstaNoArComo(poMateria, nil) then
    begin
      Action := caNone;
      FOnPedirRecolherTelao(Self);
      Exit;
    end;
    PararExibicao(True);
    ProjectionManager.NotificarUsuarioFechouTelao;
  end;
end;

procedure TFormExibicao.FormDestroy(Sender: TObject);
var
  I: Integer;
begin
  try
    PararExibicao(True);
  except
  end;
  FreeAndNil(FEspelhoCaptura); { encerra e espera a thread de captura }
  FreeAndNil(tmrLiveCapture);
  FreeAndNil(FTmrTransicao);
  FreeAndNil(FTmrFTB);
  LimparCamadasMultiView;
  FreeAndNil(FMultiViewBmp);
  FreeAndNil(FImgCacheBmp);
  for I := 1 to 4 do
    FreeAndNil(FOverlays[I]);
  FreeAndNil(FOverlayTransicao);
  FreeAndNil(FOverlayFTB);
  FreeAndNil(FSlideStage);
  FDSPlayer := nil;
  FreeAndNil(FDecks[0]);
  FreeAndNil(FDecks[1]);
  FreeAndNil(FWebBrowser);
  if FormExibicao = Self then
    FormExibicao := nil;
end;

procedure TFormExibicao.imgExibicaoDblClick(Sender: TObject);
begin
  Close;
end;

procedure TFormExibicao.ExibirTituloOverlayGT(ACanal: Integer; const APayload: TGtTitlePayload);
var
  R: TRect;
begin
  if (ACanal < 1) or (ACanal > 4) then Exit;
  GarantirOverlaysCriados;
  if FOverlays[ACanal] = nil then Exit;
  R := ObterRectAlvoAtivo;
  FOverlays[ACanal].AtivarTituloGT(APayload, R);
end;

procedure TFormExibicao.ConfigurarChromaOverlay(ACanal: Integer; AActive: Boolean;
  AColor: TColor; ATol: Integer);
begin
  if (ACanal < 1) or (ACanal > 4) then Exit;
  GarantirOverlaysCriados;
  if FOverlays[ACanal] <> nil then
    FOverlays[ACanal].ConfigurarChromaKey(AActive, AColor, ATol);
end;

procedure TFormExibicao.ExibirCapturaLive(const ADeviceSpec: string);
var
  Spec: string;
  Bmp, Snap: TBitmap;
  R: TRect;
  AlvoW, AlvoH, TargetSlot, VolInit: Integer;
  DestEmTransicao: Boolean;
begin
  FecharWebBrowser;
  Spec := Trim(ADeviceSpec);
  if Spec = '' then Exit;

  if SameText(Copy(Spec, 1, 9), 'CAMERA://') then
  begin
    GarantirSlideStage;
    if FSlideStage.Config.VideoModoGPU then
    begin
      DestEmTransicao := Visible and FUsandoSlideStage and (FSlideStage <> nil) and
                         FSlideStage.Visible and FSlideStage.TemImagem and FSlideTransPreparada;
      if not DestEmTransicao then
      begin
        if (FSlideStage <> nil) and FSlideStage.Visible and (not FTransicaoPreparada) then
          FSlideStage.PararTransicoes(False);
        FecharTodosDecks;
        TargetSlot := FSlideStage.ProgSlotIndex and 1;
        VolInit := FVolumeAtual;
      end
      else
      begin
        TargetSlot := FSlideStage.DestSlotIndex and 1;
        if (FDecks[FActiveDeckIdx and 1] <> nil) and FDecks[FActiveDeckIdx and 1].Carregado then
          VolInit := 0
        else
          VolInit := FVolumeAtual;
      end;

      tmrLiveCapture.Enabled := False;
      FLiveCapturaAtiva := False;
      FMultiViewAtivo := False;
      FHostPainel := nil;
      FLiveSpec := Spec;
      FUltimoCaminhoVideo := Spec;
      FFimDeMidiaPendente := False;
      FTBarPreviewPreloaded := False;

      AlvoW := Max(1, MonitorWidth);
      AlvoH := Max(1, MonitorHeight);
      if (Left <> FMonitorRect.Left) or (Top <> FMonitorRect.Top) or
         (Width <> AlvoW) or (Height <> AlvoH) then
      begin
        if Visible then
          SetWindowPos(Handle, 0, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
            SWP_NOZORDER or SWP_NOACTIVATE)
        else
          SetBounds(FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH);
      end;

      DoubleBuffered := False;
      imgExibicao.Visible := False;
      pnlVideo.Visible := False;
      pnlHud.Visible := False;
      FSlideStage.Visible := True;
      FUsandoSlideStage := True;
      SincronizarPosicaoSlideStage;

      if CarregarCameraNoSlot(TargetSlot, Spec, VolInit) then
      begin
        FSlideStage.VincularStreamSlot(TargetSlot, FDecks[TargetSlot].PuxarQuadroParaTextura,
          not DestEmTransicao);
        if DestEmTransicao then
        begin
          FPendingDestIdx := TargetSlot;
          FDSPlayer := FDecks[TargetSlot];
        end
        else
        begin
          FActiveDeckIdx := TargetSlot;
          FPendingDestIdx := -1;
          FDSPlayer := FDecks[TargetSlot];
          if (FOverlayTransicao <> nil) and (not FTransAtiva) and (not FTransicaoPreparada) then
            FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
        end;
        FVideoAberto := True;
        FCachedPlaying := True;
        FCachedDurSeg := 0;
        FCachedPosSeg := 0;
        if FFTBAtivo then
        begin
          FSlideStage.ExecutarFadeToBlack(True, 0);
          if FOverlayFTB <> nil then
            FOverlayFTB.DefinirAlpha(0, Rect(0, 0, 0, 0));
        end;
        if not Visible then
        begin
          Show;
          SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top, AlvoW, AlvoH,
            SWP_SHOWWINDOW or SWP_NOACTIVATE);
        end
        else if (not DestEmTransicao) and FTransicaoPreparada and (FOverlayTransicao <> nil) then
          FOverlayTransicao.GarantirNoTopo;
        ReposicionarOverlaysAtivos;
        Exit;
      end;
    end;
  end;

  if FSlideTransPreparada and (FSlideStage <> nil) and FUsandoSlideStage and FSlideStage.TemImagem then
  begin
    GarantirOverlaysCriados;
    R := ObterRectAlvoAtivo;
    Snap := TBitmap.Create;
    if FSlideStage.CopiarCenaAtualParaBitmap(Snap) then
    begin
      FOverlayTransicao.DefinirSnapshot(Snap);
      FOverlayTransicao.DefinirAlpha(255, R);
      FTransicaoPreparada := True;
    end
    else
      Snap.Free;
    FSlideTransPreparada := False;
  end;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;

  if FFTBAtivo then
  begin
    GarantirOverlaysCriados;
    FOverlayFTB.DefinirAlpha(255, ObterRectAlvoAtivo);
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FecharTodosDecks;
  FActiveDeckIdx := 0;
  FDSPlayer := FDecks[0];

  FHostPainel := nil;
  FLiveSpec := Spec;
  FUltimoCaminhoVideo := Spec;
  FFimDeMidiaPendente := False;

  if SameText(Copy(Spec, 1, 9), 'CAMERA://') then
  begin
    DoubleBuffered := False;
    imgExibicao.Visible := False;
    pnlVideo.Visible := True;
    pnlHud.Visible := False;

    Show;
    SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
      FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
      SWP_SHOWWINDOW or SWP_NOACTIVATE);
    FormResize(Self);

    if FDSPlayer.CarregarCameraDirectShow(Spec, pnlVideo.Handle) then
    begin
      FDSPlayer.Volume := FVolumeAtual;
      FDSPlayer.Mudo := FMudoAtivo;
      FVideoAberto := True;
      FCachedPlaying := True;
      ReposicionarOverlaysAtivos;
    end
    else
    begin
      FVideoAberto := False;
      FCachedPlaying := False;
      WebErro('Nao foi possivel iniciar a camera DirectShow:' + #13#10 + Spec);
    end;
    Exit;
  end;

  // Captura de Tela (TELA://) ou Janela (JANELA://) em tempo real para o Telao
  FVideoAberto := False;
  DoubleBuffered := True;
  pnlHud.Visible := False;
  pnlVideo.Visible := False;
  imgExibicao.Visible := True;

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
    SWP_SHOWWINDOW or SWP_NOACTIVATE);
  ReposicionarOverlaysAtivos;

  Bmp := TBitmap.Create;
  try
    if CapturarFonteTelaOuJanela(Spec, Bmp) then
      imgExibicao.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;

  FLiveCapturaAtiva := True;
  tmrLiveCapture.Interval := 33;
  tmrLiveCapture.Enabled := True;
end;

procedure TFormExibicao.ExibirCapturaEmPainel(const ADeviceSpec: string; APainelDestino: TWinControl);
var
  IntervalMs: Integer;
begin
  FecharWebBrowser;
  if APainelDestino = nil then
  begin
    ExibirCapturaLive(ADeviceSpec);
    Exit;
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FecharTodosDecks;
  if FSlideStage <> nil then
    FSlideStage.Visible := False;
  FUsandoSlideStage := False;
  FActiveDeckIdx := 0;
  FDSPlayer := FDecks[0];
  Hide;

  FHostPainel := APainelDestino;
  FLiveSpec := Trim(ADeviceSpec);
  FUltimoCaminhoVideo := FLiveSpec;
  APainelDestino.Visible := True;
  APainelDestino.HandleNeeded;
  if APainelDestino.HandleAllocated then
    UpdateWindow(APainelDestino.Handle);

  if SameText(Copy(FLiveSpec, 1, 9), 'CAMERA://') then
  begin
    if FDSPlayer.CarregarCameraDirectShow(FLiveSpec, APainelDestino.Handle) then
    begin
      FDSPlayer.Volume := FVolumeAtual;
      FDSPlayer.Mudo := FMudoAtivo;
      FVideoAberto := True;
      FCachedPlaying := True;
    end;
  end
  else if SameText(Copy(FLiveSpec, 1, 7), 'TELA://') or
          SameText(Copy(FLiveSpec, 1, 9), 'JANELA://') then
  begin
    IntervalMs := EnsureRange(1000 div Max(5, G_VMixCfg.CaptureFps), 16, 200);
    FLiveCapturaAtiva := True;
    tmrLiveCapture.Interval := IntervalMs;
    tmrLiveCapture.Enabled := True;
    OnTimerLiveCapture(Self);
  end;
end;

procedure TFormExibicao.OnTimerLiveCapture(Sender: TObject);
var
  Bmp: TBitmap;
  HostDC: HDC;
  DstW, DstH, I: Integer;
  SrcU: string;
  AtualizouMv, DummyDxgi: Boolean;
begin
  if not FLiveCapturaAtiva then Exit;
  if (not Visible) and (FHostPainel = nil) then Exit;

  if FMultiViewAtivo then
  begin
    if FMultiViewLiveAtivo then
    begin
      AtualizouMv := False;
      for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
      begin
        if not FMultiViewPreset[I].Enabled then Continue;
        SrcU := UpperCase(Trim(FMultiViewFontes[I]));
        if (FMultiViewPlayers[I] <> nil) and FMultiViewPlayers[I].Carregado then
        begin
          DummyDxgi := False;
          FMultiViewPlayers[I].PuxarQuadroParaTextura(I, nil, 640, 360, DummyDxgi);
          if (FMultiViewSinks[I] <> nil) and
             TMultiViewFrameSink(FMultiViewSinks[I]).CopyLatestTo(FMultiViewLayerBmps[I]) then
            AtualizouMv := True;
        end
        else if (Pos('TELA://', SrcU) = 1) or (Pos('JANELA://', SrcU) = 1) then
        begin
          if FMultiViewLayerBmps[I] = nil then
            FMultiViewLayerBmps[I] := TBitmap.Create;
          if CapturarFonteTelaOuJanela(FMultiViewFontes[I], FMultiViewLayerBmps[I]) then
            AtualizouMv := True;
        end;
      end;
      if AtualizouMv then
      begin
        TMultiViewCompositor.RenderizarParaBitmap(FMultiViewBmp, FMultiViewPreset,
          FMultiViewLayerBmps, FMultiViewLegendas);
        if Visible and FUsandoSlideStage and (FSlideStage <> nil) and
           FSlideStage.Visible and (not FVideoAberto) and (not FFTBAtivo) then
          FSlideStage.ExibirBitmapImediato(FMultiViewBmp)
        else if Visible then
          imgExibicao.Picture.Bitmap.Assign(FMultiViewBmp);
        if G_VMixCfg.NdiOmtEnabled and NdiOmtBridgeAtivo and NdiOmtBridge.Active then
          NdiOmtBridge.PublicarFrameBitmap(FMultiViewBmp);
      end;
    end;
    Exit;
  end;

  Bmp := TBitmap.Create;
  try
    if CapturarFonteTelaOuJanela(FLiveSpec, Bmp) then
    begin
      AplicarProcessamentoInputBitmap(Bmp, FActiveProfile.Color, FActiveProfile.Position, FActiveProfile.Keying);
      if Visible then
      begin
        imgExibicao.Picture.Bitmap.Assign(Bmp);
        if G_VMixCfg.NdiOmtEnabled and NdiOmtBridgeAtivo and NdiOmtBridge.Active then
          NdiOmtBridge.PublicarFrameBitmap(Bmp);
      end
      else if (FHostPainel <> nil) and FHostPainel.HandleAllocated and IsWindowVisible(FHostPainel.Handle) then
      begin
        DstW := FHostPainel.ClientWidth;
        DstH := FHostPainel.ClientHeight;
        if (DstW > 4) and (DstH > 4) then
        begin
          HostDC := GetDC(FHostPainel.Handle);
          if HostDC <> 0 then
          try
            SetStretchBltMode(HostDC, HALFTONE);
            SetBrushOrgEx(HostDC, 0, 0, nil);
            StretchBlt(HostDC, 0, 0, DstW, DstH,
              Bmp.Canvas.Handle, 0, 0, Bmp.Width, Bmp.Height, SRCCOPY);
          finally
            ReleaseDC(FHostPainel.Handle, HostDC);
          end;
        end;
      end;
    end;
  finally
    Bmp.Free;
  end;
end;

procedure TFormExibicao.LimparCamadasMultiView;
var
  I: Integer;
begin
  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    if FMultiViewPlayers[I] <> nil then
    begin
      try
        FMultiViewPlayers[I].Stop;
      except
      end;
      FreeAndNil(FMultiViewPlayers[I]);
    end;
    FreeAndNil(FMultiViewSinks[I]);
    FreeAndNil(FMultiViewLayerBmps[I]);
    FMultiViewFontes[I] := '';
    FMultiViewLegendas[I] := '';
  end;
end;

procedure TFormExibicao.AtivarMultiViewTelao(const APreset: TMultiViewPreset;
  ACamadasBmp: array of TBitmap; const ALegendas: array of string);
var
  W, H: Integer;
begin
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  if FVideoAberto then
    PararExibicao;

  FMultiViewPreset := APreset;
  FMultiViewAtivo := True;

  W := Max(640, MonitorWidth);
  H := Max(360, MonitorHeight);
  FMultiViewBmp.Width := W;
  FMultiViewBmp.Height := H;
  TMultiViewCompositor.RenderizarParaBitmap(FMultiViewBmp, APreset, ACamadasBmp, ALegendas);
  ExibirBitmap(FMultiViewBmp, False);
end;

procedure TFormExibicao.AtivarMultiViewTelaoLive(const APreset: TMultiViewPreset;
  const AFontes, ALegendas: array of string);
var
  I, W, H, P1, P2: Integer;
  Src, SrcU, LocalPath, Ext, GtSpec, GtKind, GtHead, GtSub: string;
  TemLive, DummyDxgi: Boolean;
  Pic: TPicture;
  Sink: TMultiViewFrameSink;
  Pl: TDirectShowPlayer;
  GtPay: TGtTitlePayload;
begin
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  if FVideoAberto then
    PararExibicao;

  FMultiViewPreset := APreset;
  FMultiViewAtivo := True;
  TemLive := False;

  for I := 0 to VMIX_MULTIVIEW_MAX_LAYERS - 1 do
  begin
    if I <= High(AFontes) then
      FMultiViewFontes[I] := Trim(AFontes[I])
    else
      FMultiViewFontes[I] := '';

    if I <= High(ALegendas) then
      FMultiViewLegendas[I] := ALegendas[I]
    else
      FMultiViewLegendas[I] := Format('Camada %d', [I + 1]);

    if not FMultiViewPreset[I].Enabled then Continue;
    Src := FMultiViewFontes[I];
    if Src = '' then Continue;
    SrcU := UpperCase(Src);

    if (Pos('TELA://', SrcU) = 1) or (Pos('JANELA://', SrcU) = 1) then
    begin
      TemLive := True;
      FMultiViewLayerBmps[I] := TBitmap.Create;
      if not CapturarFonteTelaOuJanela(Src, FMultiViewLayerBmps[I]) then
        FreeAndNil(FMultiViewLayerBmps[I]);
    end
    else if Pos('CAMERA://', SrcU) = 1 then
    begin
      Sink := TMultiViewFrameSink.Create;
      Pl := TDirectShowPlayer.Create;
      Pl.Mudo := True;
      Pl.Volume := 0;
      if Pl.CarregarCameraParaTextura(Src, I, Sink.OnFrameBGRA, 1400) then
      begin
        FMultiViewSinks[I] := Sink;
        FMultiViewPlayers[I] := Pl;
        Sink.CopyLatestTo(FMultiViewLayerBmps[I]);
        TemLive := True;
      end
      else
      begin
        Pl.Free;
        Sink.Free;
      end;
    end
    else if Pos('GT://', SrcU) = 1 then
    begin
      GtSpec := Trim(Copy(Src, 6, MaxInt));
      P1 := Pos('|', GtSpec);
      if P1 > 0 then
      begin
        GtKind := UpperCase(Trim(Copy(GtSpec, 1, P1 - 1)));
        GtSub := Copy(GtSpec, P1 + 1, MaxInt);
        P2 := Pos('|', GtSub);
        if P2 > 0 then
        begin
          GtHead := Trim(Copy(GtSub, 1, P2 - 1));
          GtSub := Trim(Copy(GtSub, P2 + 1, MaxInt));
        end
        else
        begin
          GtHead := Trim(GtSub);
          GtSub := '';
        end;
      end
      else
      begin
        GtKind := UpperCase(Trim(GtSpec));
        GtHead := FMultiViewLegendas[I];
        GtSub := '';
      end;
      if GtKind = 'TIMER' then GtPay := DefaultGtTitlePayload(gtkTimer)
      else if GtKind = 'TICKER' then GtPay := DefaultGtTitlePayload(gtkTicker)
      else if GtKind = 'VERSICULO' then GtPay := DefaultGtTitlePayload(gtkVersiculo)
      else if (GtKind = 'WMB') or (GtKind = 'MENSAGEM') then GtPay := DefaultGtTitlePayload(gtkWmbCitacao)
      else if GtKind = 'HINO' then GtPay := DefaultGtTitlePayload(gtkHinoLetra)
      else if GtKind = 'CARD' then GtPay := DefaultGtTitlePayload(gtkCardAviso)
      else GtPay := DefaultGtTitlePayload(gtkLowerThird);
      if GtHead <> '' then GtPay.Headline := GtHead;
      if GtSub <> '' then GtPay.Subhead := GtSub;

      FMultiViewLayerBmps[I] := TBitmap.Create;
      FMultiViewLayerBmps[I].PixelFormat := pf32bit;
      FMultiViewLayerBmps[I].Width := 640;
      FMultiViewLayerBmps[I].Height := 360;
      FMultiViewLayerBmps[I].Canvas.Brush.Color := RGB(0, 177, 64);
      if not FMultiViewPreset[I].ChromaActive then
        FMultiViewLayerBmps[I].Canvas.Brush.Color := RGB(15, 23, 42);
      FMultiViewLayerBmps[I].Canvas.FillRect(Rect(0, 0, 640, 360));
      RenderGtTitleToCanvas(FMultiViewLayerBmps[I].Canvas, Rect(0, 0, 640, 360), GtPay, 0, GtPay.TimerTargetSec);
    end
    else
    begin
      LocalPath := Src;
      if not NetMediaCache.TentarObterLocalPronto(Src, LocalPath) then
      begin
        if not NetMediaCache.GarantirLocalParaUso(Src, 4000, LocalPath) then
          LocalPath := Src;
      end;
      Ext := LowerCase(ExtractFileExt(LocalPath));
      if ((Ext = '.png') or (Ext = '.jpg') or (Ext = '.jpeg') or (Ext = '.bmp')) and
         FileExists(LocalPath) then
      begin
        FMultiViewLayerBmps[I] := TBitmap.Create;
        Pic := TPicture.Create;
        try
          try
            if CarregarImagemGdiPlus(LocalPath, Pic, clBlack) and (Pic.Graphic <> nil) then
              FMultiViewLayerBmps[I].Assign(Pic.Graphic)
            else
              FreeAndNil(FMultiViewLayerBmps[I]);
          except
            FreeAndNil(FMultiViewLayerBmps[I]);
          end;
        finally
          Pic.Free;
        end;
      end
      else if ((Ext = '.mp4') or (Ext = '.mkv') or (Ext = '.mov') or (Ext = '.avi') or
               (Ext = '.wmv') or (Ext = '.webm') or (Ext = '.m4v')) and FileExists(LocalPath) then
      begin
        Sink := TMultiViewFrameSink.Create;
        Pl := TDirectShowPlayer.Create;
        Pl.Loop := True;
        Pl.Mudo := (I > 0) or FMudoAtivo;
        if I = 0 then Pl.Volume := FVolumeAtual else Pl.Volume := 0;
        DummyDxgi := False;
        if Pl.CarregarArquivoParaTextura(LocalPath, nil, nil, 640, 360, I, 1200,
           Sink.OnFrameBGRA, False, DummyDxgi) then
        begin
          FMultiViewSinks[I] := Sink;
          FMultiViewPlayers[I] := Pl;
          Sink.CopyLatestTo(FMultiViewLayerBmps[I]);
          TemLive := True;
        end
        else
        begin
          Pl.Free;
          Sink.Free;
        end;
      end;
    end;
  end;

  W := Max(640, MonitorWidth);
  H := Max(360, MonitorHeight);
  FMultiViewBmp.Width := W;
  FMultiViewBmp.Height := H;
  TMultiViewCompositor.RenderizarParaBitmap(FMultiViewBmp, FMultiViewPreset,
    FMultiViewLayerBmps, FMultiViewLegendas);
  ExibirBitmap(FMultiViewBmp, False);

  FMultiViewLiveAtivo := TemLive;
  if TemLive then
  begin
    FLiveCapturaAtiva := True;
    tmrLiveCapture.Interval := EnsureRange(1000 div Max(5, G_VMixCfg.CaptureFps), 16, 200);
    tmrLiveCapture.Enabled := True;
  end;
end;

procedure TFormExibicao.DesativarMultiViewTelao;
begin
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  FLiveCapturaAtiva := False;
  tmrLiveCapture.Enabled := False;
  LimparCamadasMultiView;
end;

procedure TFormExibicao.AplicarDuckingVolume(const AFatorReducao: Double);
var
  VolEfetivo: Integer;
  D: TDirectShowPlayer;
begin
  D := DeckControlavel;
  if (D <> nil) and FVideoAberto and (not FMudoAtivo) then
  begin
    VolEfetivo := Round(FVolumeAtual * EnsureRange(AFatorReducao, 0.15, 1.0));
    D.Volume := VolEfetivo;
  end;
end;

procedure TFormExibicao.AplicarInputProProfile(const AProfile: TInputProProfile);
begin
  FActiveProfile := AProfile;
  FImgCacheKey := '';
  if FSlideStage <> nil then
    FSlideStage.ConfigurarPerfilSlot(FSlideStage.ProgSlotIndex, AProfile);
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
  begin
    FWebBrowserCfg := AProfile.Browser;
    FWebBrowser.ApplyConfig(AProfile.Browser);
  end;
end;

procedure TFormExibicao.OnWebBrowserInternalState(Sender: TObject);
begin
  if FWebBrowser <> nil then
  begin
    FWebBrowserSpec := FWebBrowser.CurrentUrl;
    FWebBrowserCfg := FWebBrowser.Config;
  end;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.GarantirWebBrowserCriado;
begin
  if FWebBrowser = nil then
  begin
    FWebBrowser := TVMixWebBrowserHost.Create(Self);
    FWebBrowser.OnStateChanged := OnWebBrowserInternalState;
  end;
end;

procedure TFormExibicao.FecharWebBrowser;
begin
  if FWebBrowserAtivo or ((FWebBrowser <> nil) and FWebBrowser.Active) then
  begin
    FWebBrowserAtivo := False;
    FWebBrowserSpec := '';
    if FWebBrowser <> nil then
      FWebBrowser.CloseBrowser;
    if Assigned(FOnWebBrowserStateChanged) then
      FOnWebBrowserStateChanged(Self);
  end
  else
    FWebBrowserAtivo := False;
end;

procedure TFormExibicao.ExibirWebBrowserLive(const ASpec: string; const ACfg: TInputBrowserCfg);
begin
  if FFTBAtivo then
  begin
    GarantirOverlaysCriados;
    FOverlayFTB.DefinirAlpha(255, ObterRectAlvoAtivo);
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  FecharTodosDecks;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;
  FVideoAberto := False;
  FCachedPlaying := False;
  FHostPainel := nil;

  DoubleBuffered := False;
  imgExibicao.Visible := False;
  pnlHud.Visible := False;
  pnlVideo.Visible := True;
  pnlVideo.BringToFront;

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    MonitorWidth, MonitorHeight, SWP_SHOWWINDOW or SWP_NOACTIVATE);
  FormResize(Self);

  GarantirWebBrowserCriado;
  FWebBrowserSpec := Trim(ASpec);
  FWebBrowserCfg := ACfg;
  FLiveSpec := FWebBrowserSpec;
  FUltimoCaminhoVideo := FWebBrowserSpec;

  if FWebBrowser.AttachAndLoad(pnlVideo, FWebBrowserSpec, FWebBrowserCfg) then
  begin
    FWebBrowser.SetVolumePct(FVolumeAtual);
    FWebBrowser.SetMuted(FMudoAtivo);
    FWebBrowserAtivo := True;
    ReposicionarOverlaysAtivos;
  end
  else
  begin
    FWebBrowserAtivo := False;
    if not Application.Terminated then
      WebErro('N'#227'o foi poss'#237'vel iniciar o Web Browser Chromium:' + #13#10 + FWebBrowser.LastError);
  end;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.ExibirWebBrowserEmPainel(const ASpec: string; APainelDestino: TWinControl;
  const ACfg: TInputBrowserCfg);
begin
  if APainelDestino = nil then
  begin
    ExibirWebBrowserLive(ASpec, ACfg);
    Exit;
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  FecharTodosDecks;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;
  FVideoAberto := False;
  FCachedPlaying := False;
  Hide;

  FHostPainel := APainelDestino;
  APainelDestino.Visible := True;
  if APainelDestino.Parent <> nil then
    APainelDestino.Parent.Realign;
  APainelDestino.HandleNeeded;
  if APainelDestino.HandleAllocated then
    UpdateWindow(APainelDestino.Handle);

  GarantirWebBrowserCriado;
  FWebBrowserSpec := Trim(ASpec);
  FWebBrowserCfg := ACfg;
  FLiveSpec := FWebBrowserSpec;
  FUltimoCaminhoVideo := FWebBrowserSpec;

  if FWebBrowser.AttachAndLoad(APainelDestino, FWebBrowserSpec, FWebBrowserCfg) then
  begin
    FWebBrowser.SetVolumePct(FVolumeAtual);
    FWebBrowser.SetMuted(FMudoAtivo);
    FWebBrowserAtivo := True;
  end
  else
  begin
    FWebBrowserAtivo := False;
    if not Application.Terminated then
      WebErro('N'#227'o foi poss'#237'vel iniciar o Web Browser Chromium:' + #13#10 + FWebBrowser.LastError);
  end;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.AdotarWebBrowserLive(var AHostOrigem: TVMixWebBrowserHost;
  const ASpec: string; const ACfg: TInputBrowserCfg);
begin
  if (AHostOrigem = nil) or (not AHostOrigem.Active) then
  begin
    ExibirWebBrowserLive(ASpec, ACfg);
    Exit;
  end;

  if FFTBAtivo then
  begin
    GarantirOverlaysCriados;
    FOverlayFTB.DefinirAlpha(255, ObterRectAlvoAtivo);
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  FecharTodosDecks;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;
  FVideoAberto := False;
  FCachedPlaying := False;
  FHostPainel := nil;

  if FWebBrowser <> nil then
  begin
    FWebBrowser.CloseBrowser;
    FreeAndNil(FWebBrowser);
  end;
  FWebBrowser := AHostOrigem;
  AHostOrigem := nil;
  FWebBrowser.OnStateChanged := OnWebBrowserInternalState;

  DoubleBuffered := False;
  imgExibicao.Visible := False;
  pnlHud.Visible := False;
  pnlVideo.Visible := True;
  pnlVideo.BringToFront;

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    MonitorWidth, MonitorHeight, SWP_SHOWWINDOW or SWP_NOACTIVATE);
  FormResize(Self);

  FWebBrowserSpec := Trim(ASpec);
  if FWebBrowserSpec = '' then
    FWebBrowserSpec := FWebBrowser.CurrentUrl;
  FWebBrowserCfg := ACfg;
  FLiveSpec := FWebBrowserSpec;
  FUltimoCaminhoVideo := FWebBrowserSpec;

  FWebBrowser.ReparentTo(pnlVideo);
  FWebBrowser.ApplyConfig(FWebBrowserCfg);
  FWebBrowser.SetVolumePct(FVolumeAtual);
  FWebBrowser.SetMuted(FMudoAtivo);
  FWebBrowserAtivo := True;
  ReposicionarOverlaysAtivos;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.AdotarWebBrowserEmPainel(var AHostOrigem: TVMixWebBrowserHost;
  const ASpec: string; APainelDestino: TWinControl; const ACfg: TInputBrowserCfg);
begin
  if APainelDestino = nil then
  begin
    AdotarWebBrowserLive(AHostOrigem, ASpec, ACfg);
    Exit;
  end;
  if (AHostOrigem = nil) or (not AHostOrigem.Active) then
  begin
    ExibirWebBrowserEmPainel(ASpec, APainelDestino, ACfg);
    Exit;
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FMultiViewLiveAtivo := False;
  LimparCamadasMultiView;
  FecharTodosDecks;
  if FSlideStage <> nil then
  begin
    FSlideStage.PararTransicoes(False);
    FSlideStage.Visible := False;
  end;
  FUsandoSlideStage := False;
  FVideoAberto := False;
  FCachedPlaying := False;
  Hide;

  if FWebBrowser <> nil then
  begin
    FWebBrowser.CloseBrowser;
    FreeAndNil(FWebBrowser);
  end;
  FWebBrowser := AHostOrigem;
  AHostOrigem := nil;
  FWebBrowser.OnStateChanged := OnWebBrowserInternalState;

  FHostPainel := APainelDestino;
  APainelDestino.Visible := True;
  if APainelDestino.Parent <> nil then
    APainelDestino.Parent.Realign;
  APainelDestino.HandleNeeded;
  if APainelDestino.HandleAllocated then
    UpdateWindow(APainelDestino.Handle);

  FWebBrowserSpec := Trim(ASpec);
  if FWebBrowserSpec = '' then
    FWebBrowserSpec := FWebBrowser.CurrentUrl;
  FWebBrowserCfg := ACfg;
  FLiveSpec := FWebBrowserSpec;
  FUltimoCaminhoVideo := FWebBrowserSpec;

  FWebBrowser.ReparentTo(APainelDestino);
  FWebBrowser.ApplyConfig(FWebBrowserCfg);
  FWebBrowser.SetVolumePct(FVolumeAtual);
  FWebBrowser.SetMuted(FMudoAtivo);
  FWebBrowserAtivo := True;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.AbrirPopoutWebBrowser(const ATitulo: string);
begin
  if WebBrowserAtivo then
  begin
    AbrirJanelaInterativaWebBrowser(FWebBrowser, ATitulo);
    if Assigned(FOnWebBrowserStateChanged) then
      FOnWebBrowserStateChanged(Self);
  end;
end;

procedure TFormExibicao.TransferirWebBrowserParaTelao;
begin
  if (not FWebBrowserAtivo) or (FWebBrowser = nil) then Exit;
  FHostPainel := nil;
  if FSlideStage <> nil then
    FSlideStage.Visible := False;
  FUsandoSlideStage := False;
  DoubleBuffered := False;
  imgExibicao.Visible := False;
  pnlHud.Visible := False;
  pnlVideo.Visible := True;
  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    MonitorWidth, MonitorHeight, SWP_SHOWWINDOW or SWP_NOACTIVATE);
  FormResize(Self);
  FWebBrowser.ReparentTo(pnlVideo);
  ReposicionarOverlaysAtivos;
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.TransferirWebBrowserParaPainel(APainelDestino: TWinControl);
begin
  if (not FWebBrowserAtivo) or (FWebBrowser = nil) or (APainelDestino = nil) then
  begin
    Hide;
    Exit;
  end;
  Hide;
  FHostPainel := APainelDestino;
  APainelDestino.Visible := True;
  if APainelDestino.Parent <> nil then
    APainelDestino.Parent.Realign;
  APainelDestino.HandleNeeded;
  FWebBrowser.ReparentTo(APainelDestino);
  if Assigned(FOnWebBrowserStateChanged) then
    FOnWebBrowserStateChanged(Self);
end;

procedure TFormExibicao.RedimensionarWebBrowser;
begin
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.UpdateBounds;
end;

procedure TFormExibicao.NavegarWebBrowser(const AUrl: string);
begin
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.Navigate(AUrl);
end;

procedure TFormExibicao.WebBrowserVoltar;
begin
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.GoBack;
end;

procedure TFormExibicao.WebBrowserAvancar;
begin
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.GoForward;
end;

procedure TFormExibicao.WebBrowserRecarregar;
begin
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.Reload;
end;

procedure TFormExibicao.WebBrowserDefinirTeclado(AAtivo: Boolean);
begin
  FWebBrowserCfg.KeyboardEnabled := AAtivo;
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.SetKeyboardEnabled(AAtivo);
end;

procedure TFormExibicao.WebBrowserDefinirMouse(AAtivo: Boolean);
begin
  FWebBrowserCfg.MouseEnabled := AAtivo;
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.SetMouseEnabled(AAtivo);
end;

procedure TFormExibicao.WebBrowserDefinirZoom(AZoomPct: Integer);
begin
  FWebBrowserCfg.ZoomPct := EnsureRange(AZoomPct, 25, 300);
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.SetZoomPct(FWebBrowserCfg.ZoomPct);
end;

procedure TFormExibicao.WebBrowserAplicarCSS(const ACss: string);
begin
  FWebBrowserCfg.CustomCSS := ACss;
  if FWebBrowserAtivo and (FWebBrowser <> nil) then
    FWebBrowser.InjectCustomCSS(ACss);
end;

function TFormExibicao.WebBrowserAtivo: Boolean;
begin
  Result := FWebBrowserAtivo and (FWebBrowser <> nil) and FWebBrowser.Active;
end;

function TFormExibicao.WebBrowserUrlAtual: string;
begin
  if (FWebBrowser <> nil) and (FWebBrowser.CurrentUrl <> '') then
    Result := FWebBrowser.CurrentUrl
  else if FWebBrowserSpec <> '' then
    Result := ExtractWebBrowserUrl(FWebBrowserSpec)
  else
    Result := '';
end;

function TFormExibicao.WebBrowserTituloAtual: string;
begin
  if FWebBrowser <> nil then
    Result := FWebBrowser.CurrentTitle
  else
    Result := '';
end;

function TFormExibicao.WebBrowserTecladoAtivo: Boolean;
begin
  if FWebBrowser <> nil then
    Result := FWebBrowser.KeyboardEnabled
  else
    Result := FWebBrowserCfg.KeyboardEnabled;
end;

function TFormExibicao.WebBrowserMouseAtivo: Boolean;
begin
  if FWebBrowser <> nil then
    Result := FWebBrowser.MouseEnabled
  else
    Result := FWebBrowserCfg.MouseEnabled;
end;

function TFormExibicao.WebBrowserZoomAtual: Integer;
begin
  if FWebBrowser <> nil then
    Result := FWebBrowser.ZoomPct
  else
    Result := Max(25, FWebBrowserCfg.ZoomPct);
end;

procedure TFormExibicao.ObterStatsStageGpu(out ARenderMs, AFps: Double; out AMotor: string);
begin
  if FSlideStage <> nil then
  begin
    ARenderMs := FSlideStage.LastRenderMs;
    AFps := FSlideStage.CurrentFps;
    AMotor := FSlideStage.MotorAtivoNome;
  end
  else
  begin
    ARenderMs := 0.0;
    AFps := 0.0;
    AMotor := 'CPU/GDI';
  end;
end;

end.
