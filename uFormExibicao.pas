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
  StdCtrls, ExtCtrls, Jpeg, Math,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebDialog,
  uDirectShowPlayer, uTransicao, uVMixContracts, uCaptureDevice;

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
    FVideoAberto: Boolean;
    FModoControles: string;
    FPlayerEngine: TPlayerEngine;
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
    FOnKeyDownExibicao: TKeyEvent;

    { Compositor de Transicoes e 4 Canais de Overlay vMix Pro }
    FOverlayTransicao: TOverlayPreto;
    FOverlayFTB: TOverlayPreto;
    FOverlays: array[1..4] of TOverlayCanalVMix;
    FLiveSpec: string;
    FLiveCapturaAtiva: Boolean;
    tmrLiveCapture: TTimer;
    FTmrTransicao: TTimer;
    FTransAtiva: Boolean;
    FTransStyle: TVMixTransitionStyle;
    FTransInicioTick: Cardinal;
    FTransDuracaoMs: Integer;
    FTmrFTB: TTimer;
    FFTBAnimAtivo: Boolean;
    FFTBAlphaAtual: Byte;
    FFTBAlphaInicio: Byte;
    FFTBAlphaAlvo: Byte;
    FFTBInicioTick: Cardinal;
    FFTBDuracaoMs: Integer;
    FMultiViewAtivo: Boolean;
    FMultiViewPreset: TMultiViewPreset;
    FMultiViewBmp: TBitmap;

    procedure OnTimerLiveCapture(Sender: TObject);
    procedure OnTimerTransicao(Sender: TObject);
    procedure OnTimerFTB(Sender: TObject);
    procedure SeekPorCoordenadaHud(X: Integer);
    function ObterRectAlvoAtivo: TRect;
    procedure GarantirOverlaysCriados;
    procedure ReposicionarOverlaysAtivos;
  public
    procedure ConfigurarMonitor(IndiceMonitor: Integer);
    procedure ConfigurarModoControles(const Modo: string);
    procedure ConfigurarPlayerEngine(Engine: Integer);
    procedure ConfigurarLoop(ALoop: Boolean);
    procedure ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);
    procedure DefinirVelocidade(ARate: Double);
    function ObterVelocidade: Double;
    procedure AvancarQuadro;

    procedure ExibirImagem(const ACaminho: string);
    procedure ExibirBitmap(ABitmap: TBitmap; AAtivarJanela: Boolean = False);
    function MonitorWidth: Integer;
    function MonitorHeight: Integer;
    procedure ExibirVideo(const ACaminho: string; AStartSec: Double = 0);
    procedure ExibirVideoEmPainel(const ACaminho: string; APainelDestino: TWinControl; AStartSec: Double = 0);
    procedure TransferirVideoParaTelao;
    procedure TransferirVideoParaPainel(APainelDestino: TWinControl);
    procedure PararExibicao(ALimparOverlays: Boolean = True);
    procedure AtualizarEstadoPlayer;
    procedure AtualizarEstadoVLC; { Mantido por compatibilidade de assinatura }

    { Transicoes Reais de Video vMix Pro }
    procedure CapturarCenaParaTransicao;
    procedure AplicarTransicaoTBar(Pct0a100: Integer; AStyle: TVMixTransitionStyle);
    procedure ExecutarTransicaoSuave(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
    procedure ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);

    { Canais de Overlay vMix Pro (1 a 4) }
    function AlternarOverlayCanal(ACanal: Integer; const ATitulo, ATipo, ACaminho: string): Boolean;
    procedure ExibirTituloOverlayGT(ACanal: Integer; const APayload: TGtTitlePayload);
    procedure ConfigurarChromaOverlay(ACanal: Integer; AActive: Boolean; AColor: TColor; ATol: Integer);
    procedure DesativarOverlayCanal(ACanal: Integer);
    procedure DesativarTodosOverlays;
    function OverlayCanalAtivo(ACanal: Integer): Boolean;
    function TituloOverlayCanal(ACanal: Integer): string;

    { Captura ao Vivo (UVC / Tela / Janela) & MultiView }
    procedure ExibirCapturaLive(const ADeviceSpec: string);
    procedure ExibirCapturaEmPainel(const ADeviceSpec: string; APainelDestino: TWinControl);
    procedure AtivarMultiViewTelao(const APreset: TMultiViewPreset; ACamadasBmp: array of TBitmap;
      const ALegendas: array of string);
    procedure DesativarMultiViewTelao;
    procedure AplicarDuckingVolume(const AFatorReducao: Double);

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

    property UltimoCaminhoVideo: string read FUltimoCaminhoVideo;
    property OnKeyDownExibicao: TKeyEvent read FOnKeyDownExibicao write FOnKeyDownExibicao;
  end;

var
  FormExibicao: TFormExibicao;

function FormatarTempoSegundos(TotalSegundos: Integer): string;

implementation

uses
  uProjectionManager;

{$R *.dfm}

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
  FDSPlayer := TDirectShowPlayer.Create;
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
  FMonitorRect := Rect(0, 0, Screen.Width, Screen.Height);

  FOverlayTransicao := nil;
  FOverlayFTB := nil;
  for I := 1 to 4 do
    FOverlays[I] := nil;

  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  InitDefaultMultiViewPreset(FMultiViewPreset);
  FMultiViewBmp := TBitmap.Create;
  FMultiViewBmp.PixelFormat := pf32bit;
  tmrLiveCapture := TTimer.Create(Self);
  tmrLiveCapture.Interval := 33;
  tmrLiveCapture.Enabled := False;
  tmrLiveCapture.OnTimer := OnTimerLiveCapture;

  FTmrTransicao := TTimer.Create(Self);
  FTmrTransicao.Interval := 16;
  FTmrTransicao.Enabled := False;
  FTmrTransicao.OnTimer := OnTimerTransicao;
  FTransAtiva := False;

  FTmrFTB := TTimer.Create(Self);
  FTmrFTB.Interval := 16;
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

function TFormExibicao.ObterRectAlvoAtivo: TRect;
var
  PtTL, PtBR: TPoint;
begin
  if Visible then
    Result := FMonitorRect
  else if (FHostPainel <> nil) and FHostPainel.HandleAllocated and IsWindowVisible(FHostPainel.Handle) then
  begin
    PtTL := FHostPainel.ClientToScreen(Point(0, 0));
    PtBR := FHostPainel.ClientToScreen(Point(FHostPainel.ClientWidth, FHostPainel.ClientHeight));
    Result := Rect(PtTL.X, PtTL.Y, PtBR.X, PtBR.Y);
  end
  else
    Result := FMonitorRect;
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

procedure TFormExibicao.ConfigurarPlayerEngine(Engine: Integer);
begin
  case Engine of
    1:
      begin
        FPlayerEngine := peMediaFoundationGPU;
        if FDSPlayer <> nil then
          FDSPlayer.BackendPreferido := vpbMediaFoundationGPU;
      end;
    2:
      begin
        FPlayerEngine := peDirectShowEVR;
        if FDSPlayer <> nil then
          FDSPlayer.BackendPreferido := vpbDirectShowEVR;
      end;
  else
    begin
      FPlayerEngine := peAutoGPU;
      if FDSPlayer <> nil then
        FDSPlayer.BackendPreferido := vpbAutoGPU;
    end;
  end;
end;

procedure TFormExibicao.ConfigurarLoop(ALoop: Boolean);
begin
  FLoopAtivo := ALoop;
  if FDSPlayer <> nil then
    FDSPlayer.Loop := ALoop;
end;

procedure TFormExibicao.ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg: Double);
begin
  FMarkInSeg := AMarkInSeg;
  FMarkOutSeg := AMarkOutSeg;
  if FDSPlayer <> nil then
    FDSPlayer.ConfigurarCorteInOut(AMarkInSeg, AMarkOutSeg);
end;

procedure TFormExibicao.DefinirVelocidade(ARate: Double);
begin
  if ARate < 0.25 then ARate := 0.25;
  if ARate > 2.0 then ARate := 2.0;
  FRateAtual := ARate;
  if FDSPlayer <> nil then
    FDSPlayer.SetRate(ARate);
end;

function TFormExibicao.ObterVelocidade: Double;
begin
  Result := FRateAtual;
end;

procedure TFormExibicao.AvancarQuadro;
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado then
  begin
    FDSPlayer.FrameStep;
    FCachedPlaying := False;
    FCachedPosSeg := FDSPlayer.GetPosicaoSeg;
  end;
end;

function TFormExibicao.GetPlayerEngine: TPlayerEngine;
begin
  Result := FPlayerEngine;
end;

function TFormExibicao.NomeEngineAtiva: string;
begin
  if FDSPlayer <> nil then
    Result := FDSPlayer.NomeEngineAtiva
  else
    Result := 'Media Foundation GPU';
end;

procedure TFormExibicao.AtualizarEstadoPlayer;
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado then
  begin
    if FDSPlayer.VerificarFimDeMidia then
      FFimDeMidiaPendente := True;
    FCachedPlaying := FDSPlayer.EstaTocando;
    FCachedPosSeg := FDSPlayer.GetPosicaoSeg;
    FCachedDurSeg := FDSPlayer.GetDuracaoSeg;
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
  end;
  if imgExibicao <> nil then
    imgExibicao.SetBounds(0, 0, ClientWidth, ClientHeight - HudH);
end;

procedure TFormExibicao.pnlVideoResize(Sender: TObject);
begin
  if (FDSPlayer <> nil) and FDSPlayer.Carregado and Visible then
    FDSPlayer.Redimensionar(pnlVideo.ClientWidth, pnlVideo.ClientHeight);
end;

procedure TFormExibicao.ExibirImagem(const ACaminho: string);
begin
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;
  FVideoAberto := False;
  FHostPainel := nil;
  pnlHud.Visible := False;
  pnlVideo.Visible := False;
  imgExibicao.Visible := True;

  if not CarregarImagemGdiPlus(ACaminho, imgExibicao.Picture, clBlack) then
  begin
    Hide;
    WebErro('N'#227'o foi poss'#237'vel carregar a imagem selecionada:' + #13#10 + ACaminho);
    Exit;
  end;

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
    SWP_SHOWWINDOW);
  BringToFront;
  ReposicionarOverlaysAtivos;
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
begin
  if ABitmap = nil then Exit;
  if FVideoAberto then
    PararExibicao(False);
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  if ABitmap <> FMultiViewBmp then
    FMultiViewAtivo := False;
  FHostPainel := nil;

  pnlHud.Visible := False;
  pnlVideo.Visible := False;
  imgExibicao.Visible := True;
  imgExibicao.Picture.Bitmap.Assign(ABitmap);

  if not Visible then
    Show;

  Flags := SWP_SHOWWINDOW;
  if not AAtivarJanela then
    Flags := Flags or SWP_NOACTIVATE;

  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
    Flags);
  if AAtivarJanela then
    BringToFront;
  ReposicionarOverlaysAtivos;
end;

procedure TFormExibicao.ExibirVideo(const ACaminho: string; AStartSec: Double);
var
  StartPos: Double;
begin
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;
  FHostPainel := nil;
  FUltimoCaminhoVideo := ACaminho;
  FFimDeMidiaPendente := False;
  imgExibicao.Visible := False;
  pnlVideo.Visible := True;
  pnlHud.Visible := (LowerCase(FModoControles) <> 'none');

  Show;
  SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
    FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
    SWP_SHOWWINDOW);
  BringToFront;
  FormResize(Self);
  Application.ProcessMessages;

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
    WebErro('N'#227'o foi poss'#237'vel decodificar o arquivo de v'#237'deo na GPU:' + #13#10 + ACaminho);
  end;
end;

procedure TFormExibicao.ExibirVideoEmPainel(const ACaminho: string; APainelDestino: TWinControl; AStartSec: Double);
var
  StartPos: Double;
begin
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;
  Hide;
  if APainelDestino = nil then
  begin
    ExibirVideo(ACaminho, AStartSec);
    Exit;
  end;

  FHostPainel := APainelDestino;
  FUltimoCaminhoVideo := ACaminho;
  FFimDeMidiaPendente := False;
  APainelDestino.Visible := True;
  Application.ProcessMessages;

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
    WebErro('N'#227'o foi poss'#237'vel decodificar o arquivo de v'#237'deo na GPU:' + #13#10 + ACaminho);
  end;
end;

procedure TFormExibicao.TransferirVideoParaTelao;
var
  PosAtual: Double;
  Caminho: string;
begin
  if (not FVideoAberto) or (FUltimoCaminhoVideo = '') then Exit;
  PosAtual := ObterPosicaoSegundos;
  Caminho := FUltimoCaminhoVideo;
  ExibirVideo(Caminho, PosAtual);
end;

procedure TFormExibicao.TransferirVideoParaPainel(APainelDestino: TWinControl);
var
  PosAtual: Double;
  Caminho: string;
begin
  if (not FVideoAberto) or (FUltimoCaminhoVideo = '') or (APainelDestino = nil) then
  begin
    Hide;
    Exit;
  end;
  PosAtual := ObterPosicaoSegundos;
  Caminho := FUltimoCaminhoVideo;
  Hide;
  ExibirVideoEmPainel(Caminho, APainelDestino, PosAtual);
end;

{ Transicoes Reais de Video vMix Pro }

procedure TFormExibicao.CapturarCenaParaTransicao;
var
  R: TRect;
  Snap: TBitmap;
begin
  GarantirOverlaysCriados;
  R := ObterRectAlvoAtivo;
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then Exit;

  Snap := CapturarRegiao(R);
  FOverlayTransicao.DefinirSnapshot(Snap);
  FOverlayTransicao.DefinirAlpha(255, R);
end;

procedure TFormExibicao.AplicarTransicaoTBar(Pct0a100: Integer; AStyle: TVMixTransitionStyle);
var
  R: TRect;
begin
  if FOverlayTransicao = nil then Exit;
  R := ObterRectAlvoAtivo;
  FOverlayTransicao.AplicarProgressoTransicao(Pct0a100, AStyle, R);
end;

procedure TFormExibicao.ExecutarTransicaoSuave(AStyle: TVMixTransitionStyle; ADuracaoMs: Integer);
begin
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := False;
  FTransAtiva := False;

  if (FOverlayTransicao = nil) or (AStyle = vtsCut) or (ADuracaoMs <= 0) then
  begin
    if FOverlayTransicao <> nil then
      FOverlayTransicao.DefinirAlpha(0, Rect(0, 0, 0, 0));
    Exit;
  end;

  FTransStyle := AStyle;
  FTransDuracaoMs := ADuracaoMs;
  FTransInicioTick := GetTickCount;
  FTransAtiva := True;
  FOverlayTransicao.AplicarProgressoTransicao(0, FTransStyle, ObterRectAlvoAtivo);
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := True;
end;

procedure TFormExibicao.OnTimerTransicao(Sender: TObject);
var
  Elapsed: Cardinal;
  Pct: Integer;
  R: TRect;
begin
  if (not FTransAtiva) or (FOverlayTransicao = nil) then
  begin
    if FTmrTransicao <> nil then
      FTmrTransicao.Enabled := False;
    FTransAtiva := False;
    Exit;
  end;

  R := ObterRectAlvoAtivo;
  Elapsed := GetTickCount - FTransInicioTick;
  if (FTransDuracaoMs <= 0) or (Integer(Elapsed) >= FTransDuracaoMs) then
  begin
    if FTmrTransicao <> nil then
      FTmrTransicao.Enabled := False;
    FTransAtiva := False;
    FOverlayTransicao.DefinirAlpha(0, R);
    Exit;
  end;

  Pct := Round((Elapsed / FTransDuracaoMs) * 100.0);
  if Pct < 0 then Pct := 0 else if Pct > 100 then Pct := 100;
  FOverlayTransicao.AplicarProgressoTransicao(Pct, FTransStyle, R);
end;

procedure TFormExibicao.ExecutarFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);
var
  R: TRect;
  Alvo: Byte;
begin
  GarantirOverlaysCriados;
  FFTBAtivo := AAtivar;
  R := ObterRectAlvoAtivo;
  FOverlayFTB.LimparSnapshot;

  if FTmrFTB <> nil then
    FTmrFTB.Enabled := False;
  FFTBAnimAtivo := False;

  if AAtivar then Alvo := 255 else Alvo := 0;

  if ADuracaoMs <= 0 then
  begin
    FFTBAlphaAtual := Alvo;
    FOverlayFTB.DefinirAlpha(Alvo, R);
    Exit;
  end;

  FFTBAlphaInicio := FFTBAlphaAtual;
  FFTBAlphaAlvo := Alvo;
  FFTBInicioTick := GetTickCount;
  FFTBDuracaoMs := ADuracaoMs;
  FFTBAnimAtivo := True;
  if FTmrFTB <> nil then
    FTmrFTB.Enabled := True;
end;

procedure TFormExibicao.OnTimerFTB(Sender: TObject);
var
  Elapsed: Cardinal;
  Frac: Double;
  AlphaVal: Byte;
  R: TRect;
begin
  if (not FFTBAnimAtivo) or (FOverlayFTB = nil) then
  begin
    if FTmrFTB <> nil then
      FTmrFTB.Enabled := False;
    FFTBAnimAtivo := False;
    Exit;
  end;

  R := ObterRectAlvoAtivo;
  Elapsed := GetTickCount - FFTBInicioTick;
  if (FFTBDuracaoMs <= 0) or (Integer(Elapsed) >= FFTBDuracaoMs) then
  begin
    if FTmrFTB <> nil then
      FTmrFTB.Enabled := False;
    FFTBAnimAtivo := False;
    FFTBAlphaAtual := FFTBAlphaAlvo;
    FOverlayFTB.DefinirAlpha(FFTBAlphaAtual, R);
    Exit;
  end;

  Frac := Elapsed / FFTBDuracaoMs;
  if Frac < 0 then Frac := 0 else if Frac > 1 then Frac := 1;
  AlphaVal := Byte(Round(FFTBAlphaInicio + (FFTBAlphaAlvo - FFTBAlphaInicio) * Frac));
  FFTBAlphaAtual := AlphaVal;
  FOverlayFTB.DefinirAlpha(AlphaVal, R);
end;

{ Canais de Overlay vMix Pro (1 a 4) }

function TFormExibicao.AlternarOverlayCanal(ACanal: Integer; const ATitulo, ATipo, ACaminho: string): Boolean;
var
  R: TRect;
begin
  Result := False;
  if (ACanal < 1) or (ACanal > 4) then Exit;
  GarantirOverlaysCriados;

  if FOverlays[ACanal].Ativo and SameText(FOverlays[ACanal].Caminho, ACaminho) then
  begin
    FOverlays[ACanal].DesativarOverlay;
    Result := False;
  end
  else
  begin
    R := ObterRectAlvoAtivo;
    FOverlays[ACanal].AtivarOverlay(ATitulo, ATipo, ACaminho, R);
    Result := True;
  end;
end;

procedure TFormExibicao.DesativarOverlayCanal(ACanal: Integer);
begin
  if (ACanal >= 1) and (ACanal <= 4) and (FOverlays[ACanal] <> nil) then
    FOverlays[ACanal].DesativarOverlay;
end;

procedure TFormExibicao.DesativarTodosOverlays;
var
  I: Integer;
begin
  for I := 1 to 4 do
    if FOverlays[I] <> nil then
      FOverlays[I].DesativarOverlay;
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

procedure TFormExibicao.PararExibicao(ALimparOverlays: Boolean);
begin
  tmrLiveCapture.Enabled := False;
  if FTmrTransicao <> nil then
    FTmrTransicao.Enabled := False;
  FTransAtiva := False;
  if FTmrFTB <> nil then
    FTmrFTB.Enabled := False;
  FFTBAnimAtivo := False;
  FFTBAlphaAtual := 0;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  FLiveSpec := '';
  FFTBAtivo := False;
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;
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

  imgExibicao.Picture := nil;
  pnlVideo.Visible := False;
  imgExibicao.Visible := False;
  pnlHud.Visible := False;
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
end;

procedure TFormExibicao.AlternarMudo;
begin
  FMudoAtivo := not FMudoAtivo;
  if FDSPlayer <> nil then
    FDSPlayer.Mudo := FMudoAtivo;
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
  if not ProjectionManager.EncerrandoSilencioso then
  begin
    PararExibicao(True);
    ProjectionManager.NotificarUsuarioFechouTelao;
  end;
end;

procedure TFormExibicao.FormDestroy(Sender: TObject);
var
  I: Integer;
begin
  PararExibicao(True);
  FreeAndNil(tmrLiveCapture);
  FreeAndNil(FMultiViewBmp);
  for I := 1 to 4 do
    FreeAndNil(FOverlays[I]);
  FreeAndNil(FOverlayTransicao);
  FreeAndNil(FOverlayFTB);
  FreeAndNil(FDSPlayer);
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
  Bmp: TBitmap;
begin
  Spec := Trim(ADeviceSpec);
  if Spec = '' then Exit;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  FMultiViewAtivo := False;
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;

  FHostPainel := nil;
  FLiveSpec := Spec;
  FUltimoCaminhoVideo := Spec;
  FFimDeMidiaPendente := False;

  if SameText(Copy(Spec, 1, 9), 'CAMERA://') then
  begin
    imgExibicao.Visible := False;
    pnlVideo.Visible := True;
    pnlHud.Visible := False;

    Show;
    SetWindowPos(Handle, HWND_TOP, FMonitorRect.Left, FMonitorRect.Top,
      FMonitorRect.Right - FMonitorRect.Left, FMonitorRect.Bottom - FMonitorRect.Top,
      SWP_SHOWWINDOW);
    BringToFront;
    FormResize(Self);
    Application.ProcessMessages;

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
begin
  if APainelDestino = nil then
  begin
    ExibirCapturaLive(ADeviceSpec);
    Exit;
  end;

  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
  if FDSPlayer <> nil then
    FDSPlayer.Fechar;
  Hide;

  FHostPainel := APainelDestino;
  FUltimoCaminhoVideo := ADeviceSpec;
  APainelDestino.Visible := True;
  Application.ProcessMessages;

  if SameText(Copy(Trim(ADeviceSpec), 1, 9), 'CAMERA://') then
  begin
    if FDSPlayer.CarregarCameraDirectShow(ADeviceSpec, APainelDestino.Handle) then
    begin
      FDSPlayer.Volume := FVolumeAtual;
      FDSPlayer.Mudo := FMudoAtivo;
      FVideoAberto := True;
      FCachedPlaying := True;
    end;
  end;
end;

procedure TFormExibicao.OnTimerLiveCapture(Sender: TObject);
var
  Bmp: TBitmap;
begin
  if not FLiveCapturaAtiva then Exit;
  if not Visible then Exit;

  if FMultiViewAtivo then
  begin
    // Atualiza camadas TELA/JANELA do MultiView se necessario
    Exit;
  end;

  Bmp := TBitmap.Create;
  try
    if CapturarFonteTelaOuJanela(FLiveSpec, Bmp) then
      imgExibicao.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormExibicao.AtivarMultiViewTelao(const APreset: TMultiViewPreset;
  ACamadasBmp: array of TBitmap; const ALegendas: array of string);
var
  W, H: Integer;
begin
  tmrLiveCapture.Enabled := False;
  FLiveCapturaAtiva := False;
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

procedure TFormExibicao.DesativarMultiViewTelao;
begin
  FMultiViewAtivo := False;
end;

procedure TFormExibicao.AplicarDuckingVolume(const AFatorReducao: Double);
var
  VolEfetivo: Integer;
begin
  if (FDSPlayer <> nil) and FVideoAberto and (not FMudoAtivo) then
  begin
    VolEfetivo := Round(FVolumeAtual * EnsureRange(AFatorReducao, 0.15, 1.0));
    FDSPlayer.Volume := VolEfetivo;
  end;
end;

end.
