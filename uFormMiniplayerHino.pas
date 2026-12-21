unit uFormMiniplayerHino;

{==============================================================================
  Letras Utility - Miniplayer Flutuante de Hinos (Opcao 4: Spotify Studio Pro
  2-em-1: Card Spotify com Hover Auto-Hide + Modo Pilula Compacta + Faixa de
  Salto Rapido de Estrofes/Coro).

  Caracteristicas tecnicas:
    - Janela Pop-Up Always-On-Top (HWND_TOPMOST + WS_EX_TOOLWINDOW) que flutua
      sobre qualquer aplicativo do Windows (mesmo com o Letras Utility em 2o
      plano ou minimizado).
    - WS_EX_NOACTIVATE + MA_NOACTIVATE: clicar nos botoes do Miniplayer projeta
      e troca os slides no telao SEM roubar o foco de teclado do programa em
      que o operador esta trabalhando.
    - Arraste dinamico livre em qualquer monitor com encaixe magnetico (Snap)
      nas bordas da tela e persistencia em LetrasConfig.ini.
    - Hover Auto-Hide identico ao Spotify: quando o mouse sai do card, os
      controles centrais se recolhem exibindo o slide limpo; ao encostar o
      mouse, os controles circulares e a barra de progresso surgem.
    - Suporte a Roda do Mouse (Scroll Down = Proximo Slide, Scroll Up = Anterior).
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls,
  Math, IniFiles, uWebIcons, uVMixContracts, uHinoSlideEngine;

type
  TMiniplayerHitZone = (
    mhzNone,
    mhzDragArea,
    mhzToggleMode,
    mhzRestoreApp,
    mhzClose,
    mhzOverlayPrev,
    mhzOverlayPlayNext,
    mhzOverlayNext,
    mhzOverlayCoro,
    mhzOverlayBlackout,
    mhzOverlayFundo,
    mhzOverlayGc,
    mhzProgressBar,
    mhzFooterCoro,
    mhzFooterFtb,
    mhzFooterStop,
    mhzStanzaPill
  );

  TMiniplayerStanzaPill = record
    LabelStr: string;
    SlideIdx: Integer;
    IsCoro: Boolean;
    RectPx: TRect;
  end;

  TFormMiniplayerHino = class(TForm)
  private
    FPbCanvas: TPaintBox;
    FTmrHover: TTimer;
    FBackBmp: TBitmap;

    FModoPilula: Boolean;
    FMouseInside: Boolean;
    FHoverZone: TMiniplayerHitZone;
    FHoverPillIdx: Integer;

    FDragging: Boolean;
    FDragStartMouse: TPoint;
    FDragStartWin: TPoint;
    FDragMoved: Boolean;

    // Retangulos interativos calculados no ultimo Paint
    FRectToggleMode: TRect;
    FRectRestoreApp: TRect;
    FRectClose: TRect;
    FRectStage: TRect;
    FRectBtnBlackout: TRect;
    FRectBtnPrev: TRect;
    FRectBtnPlayNext: TRect;
    FRectBtnNext: TRect;
    FRectBtnFundo: TRect;
    FRectProgressBar: TRect;
    FRectFooterCoro: TRect;
    FRectFooterGc: TRect;
    FRectFooterFtb: TRect;
    FRectFooterStop: TRect;
    FHotKeysRegistrados: Boolean;
    FTopMostTick: Integer;
    FPills: array of TMiniplayerStanzaPill;

    procedure RegistrarHotKeysGlobais;
    procedure DesregistrarHotKeysGlobais;
    procedure NotificarEstadoGlobal;

    procedure pbCanvasPaint(Sender: TObject);
    procedure pbCanvasMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbCanvasDblClick(Sender: TObject);
    procedure tmrHoverTimer(Sender: TObject);

    procedure AplicarRegiaoArredondada;
    procedure AlternarModoPilula(ANovoModoPilula: Boolean);
    procedure EncaixarNasBordasMonitor;
    procedure CarregarPosicaoINI;
    procedure SalvarPosicaoINI;
    procedure ConstruirPillsEstrofes(APres: THinoPresentation);
    function HitTestPonto(X, Y: Integer; out APillIdx: Integer): TMiniplayerHitZone;
    procedure ExecutarAcaoZona(AZone: TMiniplayerHitZone; APillIdx, AX: Integer);
    procedure RestaurarJanelaPrincipal;

    procedure RenderizarModoCardSpotify(C: TCanvas; W, H: Integer);
    procedure RenderizarModoPilulaCompacta(C: TCanvas; W, H: Integer);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure WMMouseActivate(var Msg: TWMMouseActivate); message WM_MOUSEACTIVATE;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMHotKey(var Msg: TMessage); message WM_HOTKEY;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    procedure ExibirMiniplayer;
    procedure OcultarMiniplayer;
    procedure GarantirSempreNoTopo;
    procedure AtualizarVisual;
  end;

function MiniplayerHinoForm: TFormMiniplayerHino;
function MiniplayerHinoVisivel: Boolean;
function MiniplayerHinoBloqueado: Boolean;
procedure MiniplayerHinoMostrar;
procedure MiniplayerHinoOcultar;
procedure MiniplayerHinoAlternar;
procedure MiniplayerHinoSincronizar;
procedure MiniplayerHinoLiberar(ABloquearFuturos: Boolean = False);

implementation

uses
  uFormApresentadorHino, uFormPrincipal, uProjectionManager;

const
  CARD_WIDTH_PX  = 328;
  CARD_HEIGHT_PX = 352;
  PILL_WIDTH_PX  = 548;
  PILL_HEIGHT_PX = 68;
  SNAP_DIST_PX   = 18;

  HK_MINI_NEXT_PGDN  = 8101;
  HK_MINI_PREV_PGUP  = 8102;
  HK_MINI_NEXT_ARROW = 8103;
  HK_MINI_PREV_ARROW = 8104;
  HK_MINI_BLACKOUT   = 8105;
  HK_MINI_FTB        = 8106;
  HK_MINI_SO_FUNDO   = 8107;
  HK_MINI_CORO       = 8108;
  HK_MINI_FECHAR     = 8109;
  HK_MINI_FECHAR_END = 8110;
  HK_MINI_NEXT_SPACE = 8111;

var
  G_FormMiniplayerHino: TFormMiniplayerHino = nil;
  G_MiniplayerBloqueado: Boolean = False;

function MiniplayerHinoBloqueado: Boolean;
begin
  Result := G_MiniplayerBloqueado;
end;

function MiniplayerHinoForm: TFormMiniplayerHino;
begin
  if (G_FormMiniplayerHino = nil) and (not G_MiniplayerBloqueado) then
    G_FormMiniplayerHino := TFormMiniplayerHino.CreateNew(Application);
  Result := G_FormMiniplayerHino;
end;

function MiniplayerHinoVisivel: Boolean;
begin
  Result := (G_FormMiniplayerHino <> nil) and G_FormMiniplayerHino.Visible;
end;

procedure MiniplayerHinoMostrar;
begin
  if G_MiniplayerBloqueado or Application.Terminated then Exit;
  if MiniplayerHinoForm <> nil then
    MiniplayerHinoForm.ExibirMiniplayer;
end;

procedure MiniplayerHinoOcultar;
begin
  if G_FormMiniplayerHino <> nil then
    G_FormMiniplayerHino.OcultarMiniplayer;
end;

procedure MiniplayerHinoAlternar;
begin
  if MiniplayerHinoVisivel then
    MiniplayerHinoOcultar
  else
    MiniplayerHinoMostrar;
end;

procedure MiniplayerHinoSincronizar;
begin
  if G_MiniplayerBloqueado or Application.Terminated then Exit;
  if (G_FormMiniplayerHino <> nil) and G_FormMiniplayerHino.Visible then
    G_FormMiniplayerHino.AtualizarVisual;
end;

procedure MiniplayerHinoLiberar(ABloquearFuturos: Boolean);
begin
  if ABloquearFuturos then
    G_MiniplayerBloqueado := True;
  if G_FormMiniplayerHino <> nil then
  begin
    try
      if G_FormMiniplayerHino.FTmrHover <> nil then
        G_FormMiniplayerHino.FTmrHover.Enabled := False;
      if G_FormMiniplayerHino.Visible then
        G_FormMiniplayerHino.Hide;
    except
    end;
    FreeAndNil(G_FormMiniplayerHino);
  end;
end;

function NomeCurtoTransicao(AStyle: TVMixTransitionStyle; ADurMs: Integer): string;
begin
  case AStyle of
    vtsForma:        Result := Format('Forma %dms', [ADurMs]);
    vtsFormaCirculo: Result := Format('Forma C'#237'rculo %dms', [ADurMs]);
    vtsFormaLosango: Result := Format('Forma Losango %dms', [ADurMs]);
    vtsFormaCruz:    Result := Format('Forma Cruz %dms', [ADurMs]);
    vtsFade:         Result := Format('Fade %dms', [ADurMs]);
    vtsZoom:         Result := Format('Zoom %dms', [ADurMs]);
    vtsSlideH:       Result := Format('Deslizar %dms', [ADurMs]);
    vtsCut:          Result := 'Corte Seco';
  else
    Result := Format('Transi'#231#227'o %dms', [ADurMs]);
  end;
end;

{ TFormMiniplayerHino }

constructor TFormMiniplayerHino.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  BorderStyle := bsNone;
  FormStyle := fsNormal;
  Position := poDesigned;
  Color := RGB(15, 20, 32);
  DoubleBuffered := True;
  KeyPreview := True;
  ShowHint := True;

  FBackBmp := TBitmap.Create;
  FBackBmp.PixelFormat := pf24bit;

  FModoPilula := False;
  FMouseInside := False;
  FHoverZone := mhzNone;
  FHoverPillIdx := -1;
  FDragging := False;
  FHotKeysRegistrados := False;
  FTopMostTick := 0;
  Hint := 'Atalhos Globais (em qualquer janela): Ctrl+Alt + Space/PgDn/PgUp ou Setas (Slides), ' +
          'B (Blackout), F (FTB), L (So Fundo), C (Coro), X/End (Fechar Telao)';

  Width := CARD_WIDTH_PX;
  Height := CARD_HEIGHT_PX;

  FPbCanvas := TPaintBox.Create(Self);
  FPbCanvas.Parent := Self;
  FPbCanvas.Align := alClient;
  FPbCanvas.OnPaint := pbCanvasPaint;
  FPbCanvas.OnMouseDown := pbCanvasMouseDown;
  FPbCanvas.OnMouseMove := pbCanvasMouseMove;
  FPbCanvas.OnMouseUp := pbCanvasMouseUp;
  FPbCanvas.OnDblClick := pbCanvasDblClick;

  FTmrHover := TTimer.Create(Self);
  FTmrHover.Interval := 45;
  FTmrHover.Enabled := False;
  FTmrHover.OnTimer := tmrHoverTimer;

  CarregarPosicaoINI;
  AplicarRegiaoArredondada;
end;

destructor TFormMiniplayerHino.Destroy;
begin
  DesregistrarHotKeysGlobais;
  if FTmrHover <> nil then
    FTmrHover.Enabled := False;
  try
    SalvarPosicaoINI;
  except
  end;
  FreeAndNil(FBackBmp);
  if G_FormMiniplayerHino = Self then
    G_FormMiniplayerHino := nil;
  inherited Destroy;
end;

procedure TFormMiniplayerHino.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP or WS_CLIPCHILDREN or WS_CLIPSIBLINGS;
  Params.ExStyle := WS_EX_TOPMOST or WS_EX_TOOLWINDOW or WS_EX_NOACTIVATE;
  Params.WndParent := 0;
end;

procedure TFormMiniplayerHino.CreateWnd;
begin
  inherited CreateWnd;
  AplicarRegiaoArredondada;
  if Visible then
  begin
    RegistrarHotKeysGlobais;
    GarantirSempreNoTopo;
  end;
end;

procedure TFormMiniplayerHino.DestroyWnd;
begin
  DesregistrarHotKeysGlobais;
  inherited DestroyWnd;
end;

procedure TFormMiniplayerHino.WMMouseActivate(var Msg: TWMMouseActivate);
begin
  { Nao rouba o foco de teclado da janela ativa onde o operador esta digitando }
  Msg.Result := MA_NOACTIVATE;
end;

procedure TFormMiniplayerHino.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

procedure TFormMiniplayerHino.AplicarRegiaoArredondada;
var
  Rgn: HRGN;
  Radius: Integer;
begin
  if not HandleAllocated then Exit;
  if FModoPilula then
    Radius := 28
  else
    Radius := 18;
  Rgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, Radius, Radius);
  if Rgn <> 0 then
    SetWindowRgn(Handle, Rgn, True);
end;

procedure TFormMiniplayerHino.AlternarModoPilula(ANovoModoPilula: Boolean);
var
  RightEdge: Integer;
begin
  if FModoPilula = ANovoModoPilula then Exit;
  RightEdge := Left + Width;
  FModoPilula := ANovoModoPilula;
  if FModoPilula then
  begin
    Width := PILL_WIDTH_PX;
    Height := PILL_HEIGHT_PX;
  end
  else
  begin
    Width := CARD_WIDTH_PX;
    Height := CARD_HEIGHT_PX;
  end;
  Left := RightEdge - Width;
  EncaixarNasBordasMonitor;
  AplicarRegiaoArredondada;
  SalvarPosicaoINI;
  AtualizarVisual;
end;

procedure TFormMiniplayerHino.EncaixarNasBordasMonitor;
var
  Mon: TMonitor;
  WA: TRect;
begin
  Mon := Screen.MonitorFromPoint(Point(Left + Width div 2, Top + Height div 2));
  if (Mon = nil) and (Screen.MonitorCount > 0) then
    Mon := Screen.Monitors[0];
  if Mon = nil then Exit;
  WA := Mon.WorkareaRect;

  if Abs(Left - (WA.Left + 12)) <= SNAP_DIST_PX then
    Left := WA.Left + 12
  else if Abs((Left + Width) - (WA.Right - 12)) <= SNAP_DIST_PX then
    Left := WA.Right - Width - 12;

  if Abs(Top - (WA.Top + 12)) <= SNAP_DIST_PX then
    Top := WA.Top + 12
  else if Abs((Top + Height) - (WA.Bottom - 12)) <= SNAP_DIST_PX then
    Top := WA.Bottom - Height - 12;

  if Left < WA.Left + 4 then Left := WA.Left + 4;
  if Top < WA.Top + 4 then Top := WA.Top + 4;
  if Left + Width > WA.Right - 4 then Left := WA.Right - Width - 4;
  if Top + Height > WA.Bottom - 4 then Top := WA.Bottom - Height - 4;
end;

procedure TFormMiniplayerHino.CarregarPosicaoINI;
var
  IniPath: string;
  Ini: TIniFile;
  WA: TRect;
  DefX, DefY: Integer;
begin
  if Screen.MonitorCount > 0 then
    WA := Screen.Monitors[0].WorkareaRect
  else
    WA := Rect(0, 0, Screen.Width, Screen.Height - 40);

  DefX := WA.Right - CARD_WIDTH_PX - 18;
  DefY := WA.Bottom - CARD_HEIGHT_PX - 18;

  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  if not FileExists(IniPath) then
  begin
    Left := DefX;
    Top := DefY;
    Exit;
  end;

  Ini := TIniFile.Create(IniPath);
  try
    FModoPilula := Ini.ReadBool('MINIPLAYER_HINO', 'ModoPilula', False);
    if FModoPilula then
    begin
      Width := PILL_WIDTH_PX;
      Height := PILL_HEIGHT_PX;
    end
    else
    begin
      Width := CARD_WIDTH_PX;
      Height := CARD_HEIGHT_PX;
    end;
    Left := Ini.ReadInteger('MINIPLAYER_HINO', 'Left', DefX);
    Top := Ini.ReadInteger('MINIPLAYER_HINO', 'Top', DefY);
  finally
    Ini.Free;
  end;
  EncaixarNasBordasMonitor;
end;

procedure TFormMiniplayerHino.SalvarPosicaoINI;
var
  IniPath: string;
  Ini: TIniFile;
begin
  IniPath := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
  Ini := TIniFile.Create(IniPath);
  try
    Ini.WriteInteger('MINIPLAYER_HINO', 'Left', Left);
    Ini.WriteInteger('MINIPLAYER_HINO', 'Top', Top);
    Ini.WriteBool('MINIPLAYER_HINO', 'ModoPilula', FModoPilula);
  except
  end;
  Ini.Free;
end;

procedure TFormMiniplayerHino.ExibirMiniplayer;
begin
  HandleNeeded;
  AplicarRegiaoArredondada;
  EncaixarNasBordasMonitor;
  ShowWindow(Handle, SW_SHOWNOACTIVATE);
  Visible := True;
  RegistrarHotKeysGlobais;
  GarantirSempreNoTopo;
  FTmrHover.Enabled := True;
  AtualizarVisual;
end;

procedure TFormMiniplayerHino.OcultarMiniplayer;
begin
  DesregistrarHotKeysGlobais;
  FTmrHover.Enabled := False;
  SalvarPosicaoINI;
  if HandleAllocated then
    ShowWindow(Handle, SW_HIDE);
  Visible := False;
end;

procedure TFormMiniplayerHino.RegistrarHotKeysGlobais;
var
  Mods: UINT;
begin
  if not HandleAllocated then Exit;
  if FHotKeysRegistrados then
    DesregistrarHotKeysGlobais;

  Mods := MOD_CONTROL or MOD_ALT;
  RegisterHotKey(Handle, HK_MINI_NEXT_PGDN,  Mods, VK_NEXT);
  RegisterHotKey(Handle, HK_MINI_PREV_PGUP,  Mods, VK_PRIOR);
  RegisterHotKey(Handle, HK_MINI_NEXT_ARROW, Mods, VK_RIGHT);
  RegisterHotKey(Handle, HK_MINI_PREV_ARROW, Mods, VK_LEFT);
  RegisterHotKey(Handle, HK_MINI_BLACKOUT,   Mods, Ord('B'));
  RegisterHotKey(Handle, HK_MINI_FTB,        Mods, Ord('F'));
  RegisterHotKey(Handle, HK_MINI_SO_FUNDO,   Mods, Ord('L'));
  RegisterHotKey(Handle, HK_MINI_CORO,       Mods, Ord('C'));
  RegisterHotKey(Handle, HK_MINI_FECHAR,     Mods, Ord('X'));
  RegisterHotKey(Handle, HK_MINI_FECHAR_END, Mods, VK_END);
  RegisterHotKey(Handle, HK_MINI_NEXT_SPACE, Mods, VK_SPACE);
  FHotKeysRegistrados := True;
end;

procedure TFormMiniplayerHino.DesregistrarHotKeysGlobais;
begin
  if HandleAllocated and FHotKeysRegistrados then
  begin
    UnregisterHotKey(Handle, HK_MINI_NEXT_PGDN);
    UnregisterHotKey(Handle, HK_MINI_PREV_PGUP);
    UnregisterHotKey(Handle, HK_MINI_NEXT_ARROW);
    UnregisterHotKey(Handle, HK_MINI_PREV_ARROW);
    UnregisterHotKey(Handle, HK_MINI_BLACKOUT);
    UnregisterHotKey(Handle, HK_MINI_FTB);
    UnregisterHotKey(Handle, HK_MINI_SO_FUNDO);
    UnregisterHotKey(Handle, HK_MINI_CORO);
    UnregisterHotKey(Handle, HK_MINI_FECHAR);
    UnregisterHotKey(Handle, HK_MINI_FECHAR_END);
    UnregisterHotKey(Handle, HK_MINI_NEXT_SPACE);
  end;
  FHotKeysRegistrados := False;
end;

procedure TFormMiniplayerHino.NotificarEstadoGlobal;
begin
  if (FormPrincipal <> nil) and (not (csDestroying in FormPrincipal.ComponentState)) then
    FormPrincipal.PublicarEstadoTelaoGlobal;
end;

procedure TFormMiniplayerHino.WMHotKey(var Msg: TMessage);
var
  PresForm: TFormApresentadorHino;
begin
  PresForm := ObterApresentadorHinoAtivo;
  case Msg.WParam of
    HK_MINI_NEXT_PGDN, HK_MINI_NEXT_ARROW, HK_MINI_NEXT_SPACE:
      if PresForm <> nil then
      begin
        if not PresForm.EstaNoAr then
          PresForm.MiniplayerIrParaSlide(PresForm.SlideAtivoIndex, True)
        else
          PresForm.MiniplayerAvancarSlide;
      end;
    HK_MINI_PREV_PGUP, HK_MINI_PREV_ARROW:
      if PresForm <> nil then
        PresForm.MiniplayerVoltarSlide;
    HK_MINI_CORO:
      if PresForm <> nil then
        PresForm.MiniplayerPularCoro;
    HK_MINI_BLACKOUT:
      if PresForm <> nil then
        PresForm.MiniplayerAlternarBlackout;
    HK_MINI_SO_FUNDO:
      if PresForm <> nil then
        PresForm.MiniplayerAlternarSoFundo;
    HK_MINI_FTB:
      if PresForm <> nil then
        PresForm.MiniplayerAlternarFtb
      else if ProjectionManagerAtivo then
        ProjectionManager.AlternarFadeToBlack(400);
    HK_MINI_FECHAR, HK_MINI_FECHAR_END:
      if (PresForm <> nil) and PresForm.EstaNoAr then
        PresForm.MiniplayerPararTelao
      else if ProjectionManagerAtivo and ProjectionManager.TelaoVisivel then
        ProjectionManager.PararProgram(False);
  else
    inherited;
    Exit;
  end;

  NotificarEstadoGlobal;
  GarantirSempreNoTopo;
  AtualizarVisual;
  Msg.Result := 0;
end;

procedure TFormMiniplayerHino.GarantirSempreNoTopo;
begin
  if HandleAllocated and Visible then
    SetWindowPos(Handle, HWND_TOPMOST, Left, Top, Width, Height,
      SWP_NOACTIVATE or SWP_SHOWWINDOW);
end;

procedure TFormMiniplayerHino.AtualizarVisual;
begin
  if Visible and (FPbCanvas <> nil) then
    FPbCanvas.Invalidate;
end;

procedure TFormMiniplayerHino.tmrHoverTimer(Sender: TObject);
var
  Pt: TPoint;
  InsideNow: Boolean;
begin
  if not Visible then Exit;

  Inc(FTopMostTick);
  if FTopMostTick >= 40 then
  begin
    FTopMostTick := 0;
    if HandleAllocated and ((GetWindowLong(Handle, GWL_EXSTYLE) and WS_EX_TOPMOST) = 0) then
      GarantirSempreNoTopo;
  end;

  if FDragging then Exit;
  if not GetCursorPos(Pt) then Exit;

  InsideNow := PtInRect(BoundsRect, Pt);
  if InsideNow <> FMouseInside then
  begin
    FMouseInside := InsideNow;
    if not FMouseInside then
    begin
      FHoverZone := mhzNone;
      FHoverPillIdx := -1;
    end;
    FPbCanvas.Invalidate;
  end;
end;

procedure TFormMiniplayerHino.ConstruirPillsEstrofes(APres: THinoPresentation);
var
  I, N, EstSeen: Integer;
  S: THinoDeckSlide;
  CoroAdicionado: Boolean;

  procedure AddPill(const ALabel: string; ASlideIdx: Integer; AIsCoro: Boolean);
  var
    K: Integer;
  begin
    if Length(FPills) >= 8 then Exit;
    K := Length(FPills);
    SetLength(FPills, K + 1);
    FPills[K].LabelStr := ALabel;
    FPills[K].SlideIdx := ASlideIdx;
    FPills[K].IsCoro := AIsCoro;
    FPills[K].RectPx := Rect(0, 0, 0, 0);
  end;

begin
  SetLength(FPills, 0);
  if (APres = nil) or (APres.SlideCount = 0) then Exit;

  CoroAdicionado := False;
  EstSeen := 0;
  N := APres.SlideCount;

  for I := 0 to N - 1 do
  begin
    S := APres.ObterSlide(I);
    if S = nil then Continue;
    case S.Kind of
      hskCapa:
        if I = 0 then
          AddPill('Capa', 0, False);
      hskCoro:
        if not CoroAdicionado then
        begin
          AddPill(#9733' Coro', I, True);
          CoroAdicionado := True;
        end;
      hskEstrofe:
        if (S.BlocoNumero > EstSeen) and (S.BlocoNumero <= 6) then
        begin
          EstSeen := S.BlocoNumero;
          AddPill('E' + IntToStr(S.BlocoNumero), I, False);
        end;
      hskBlankFinal:
        if I = N - 1 then
          AddPill('Fim', I, False);
    end;
  end;
end;

procedure TFormMiniplayerHino.RenderizarModoCardSpotify(C: TCanvas; W, H: Integer);
var
  PresForm: TFormApresentadorHino;
  Pres: THinoPresentation;
  SlideAtivo, SlideProx: THinoDeckSlide;
  ThumbBmp: TBitmap;
  AtivoIdx, TotalSlides, I, PillX, PillW: Integer;
  NoAr, EmBlackout, EmFundoLimpo, GcAtivo: Boolean;
  TituloHino, SubHino, TextoSlide, ProxTexto, CounterStr, BadgeStr: string;
  RCard, RTop, RStage, RPeek, RPillStrip, RFooter, RProgTrack, RProgFill, RText, RPill, RDraw: TRect;
  BadgeBg, BadgeBorder, PillBg, PillBorder, BtnBg, BtnBorder: TColor;
  Cx, Cy, PctFill: Integer;
begin
  PresForm := ObterApresentadorHinoAtivo;
  Pres := nil;
  NoAr := False;
  EmBlackout := False;
  EmFundoLimpo := False;
  GcAtivo := False;
  AtivoIdx := 0;
  TotalSlides := 0;
  ThumbBmp := nil;

  if PresForm <> nil then
  begin
    Pres := PresForm.Pres;
    NoAr := PresForm.EstaNoAr;
    EmBlackout := PresForm.BlackoutAtivo;
    EmFundoLimpo := PresForm.FundoLimpoAtivo;
    GcAtivo := PresForm.OverlayGcAtivo;
    AtivoIdx := PresForm.SlideAtivoIndex;
    if Pres <> nil then
      TotalSlides := Pres.SlideCount;
    ThumbBmp := PresForm.ObterThumbnailSlide(AtivoIdx);
  end;

  RCard := Rect(0, 0, W, H);
  if NoAr then
    DrawSmoothRoundRectGdip(C, RCard, 16, RGB(14, 18, 28), RGB(34, 197, 94), 2)
  else
    DrawSmoothRoundRectGdip(C, RCard, 16, RGB(14, 18, 28), RGB(56, 189, 248), 1);

  // 1. Barra Superior (28px)
  RTop := Rect(10, 4, W - 10, 30);
  FRectClose := Rect(W - 32, 5, W - 8, 27);
  FRectRestoreApp := Rect(W - 60, 5, W - 34, 27);
  FRectToggleMode := Rect(W - 122, 5, W - 62, 27);

  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if NoAr then
    C.Font.Color := RGB(74, 222, 128)
  else
    C.Font.Color := RGB(56, 189, 248);
  C.TextOut(12, 9, 'MINIPLAYER HINO');

  // Grip central estilo Spotify (::::)
  C.Font.Color := RGB(100, 116, 139);
  C.TextOut((W div 2) - 18, 8, '::::::');

  // Botao Modo Pilula
  if FHoverZone = mhzToggleMode then
    DrawSmoothRoundRectGdip(C, FRectToggleMode, 6, RGB(30, 58, 138), RGB(96, 165, 250), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectToggleMode, 6, RGB(23, 33, 53), RGB(51, 65, 85), 1);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(226, 232, 240);
  DrawText(C.Handle, 'P'#237'lula', -1, FRectToggleMode, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Restaurar App
  if FHoverZone = mhzRestoreApp then
    DrawSmoothRoundRectGdip(C, FRectRestoreApp, 6, RGB(30, 58, 138), RGB(96, 165, 250), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectRestoreApp, 6, RGB(23, 33, 53), RGB(51, 65, 85), 1);
  DrawText(C.Handle, 'App', -1, FRectRestoreApp, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Fechar X
  if FHoverZone = mhzClose then
    DrawSmoothRoundRectGdip(C, FRectClose, 6, RGB(185, 28, 28), RGB(248, 113, 113), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectClose, 6, RGB(23, 33, 53), RGB(51, 65, 85), 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'X', -1, FRectClose, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // 2. Palco Principal do Slide (184px)
  RStage := Rect(12, 32, W - 12, 214);
  FRectStage := RStage;
  DrawSmoothRoundRectGdip(C, RStage, 10, RGB(9, 14, 26), RGB(30, 41, 59), 1);

  if (ThumbBmp <> nil) and (ThumbBmp.Width > 0) and (ThumbBmp.Height > 0) then
  begin
    SetStretchBltMode(C.Handle, HALFTONE);
    StretchBlt(C.Handle, RStage.Left + 2, RStage.Top + 2,
      (RStage.Right - RStage.Left) - 4, (RStage.Bottom - RStage.Top) - 26,
      ThumbBmp.Canvas.Handle, 0, 0, ThumbBmp.Width, ThumbBmp.Height, SRCCOPY);
  end;

  // Faixa de leitura nítida da estrofe atual sobre o palco
  RText := Rect(RStage.Left + 8, RStage.Top + 34, RStage.Right - 8, RStage.Bottom - 30);
  DrawSmoothRoundRectGdip(C, RText, 8, RGB(7, 12, 24), RGB(30, 41, 59), 1);

  SlideAtivo := nil;
  SlideProx := nil;
  if (Pres <> nil) and (TotalSlides > 0) then
  begin
    SlideAtivo := Pres.ObterSlide(AtivoIdx);
    if AtivoIdx + 1 < TotalSlides then
      SlideProx := Pres.ObterSlide(AtivoIdx + 1);
  end;

  // Badge Superior Esquerdo (NO AR / EM ESPERA)
  if NoAr then
  begin
    BadgeStr := 'NO AR NO TEL'#195'O';
    BadgeBg := RGB(6, 78, 59);
    BadgeBorder := RGB(34, 197, 94);
  end
  else
  begin
    BadgeStr := 'EM ESPERA (PREVIEW)';
    BadgeBg := RGB(30, 41, 59);
    BadgeBorder := RGB(56, 189, 248);
  end;
  DrawSmoothRoundRectGdip(C, Rect(RStage.Left + 8, RStage.Top + 7, RStage.Left + 128, RStage.Top + 27),
    10, BadgeBg, BadgeBorder, 1);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  if NoAr then
    C.Font.Color := RGB(74, 222, 128)
  else
    C.Font.Color := RGB(125, 211, 252);
  C.Brush.Style := bsClear;
  C.TextOut(RStage.Left + 16, RStage.Top + 11, BadgeStr);

  // Contador Superior Direito (Slide X / N)
  if TotalSlides > 0 then
    CounterStr := Format('Slide %d / %d', [AtivoIdx + 1, TotalSlides])
  else
    CounterStr := 'Sem Hino';
  RDraw := Rect(RStage.Right - 84, RStage.Top + 7, RStage.Right - 8, RStage.Top + 27);
  DrawSmoothRoundRectGdip(C, RDraw, 8, RGB(15, 23, 42), RGB(51, 65, 85), 1);
  C.Font.Color := RGB(226, 232, 240);
  DrawText(C.Handle, PChar(CounterStr), Length(CounterStr), RDraw,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Texto principal do slide
  if Pres = nil then
  begin
    TextoSlide := 'Abra um Hino em Letras & Hinos para controlar os slides por aqui.';
    C.Font.Color := RGB(148, 163, 184);
  end
  else if EmBlackout then
  begin
    TextoSlide := '[ TELA PRETA (BLACKOUT ATIVO) ]'#13#10'Clique em B para restaurar';
    C.Font.Color := RGB(248, 113, 113);
  end
  else if EmFundoLimpo then
  begin
    TextoSlide := '[ S'#211' FUNDO LIMPO NO TEL'#195'O ]'#13#10'Clique em F para exibir a letra';
    C.Font.Color := RGB(56, 189, 248);
  end
  else if SlideAtivo <> nil then
  begin
    if SlideAtivo.Kind = hskBlankFinal then
    begin
      TextoSlide := '[ SLIDE FINAL EM BRANCO ]';
      C.Font.Color := RGB(148, 163, 184);
    end
    else
    begin
      TextoSlide := Trim(SlideAtivo.Linhas.Text);
      if SlideAtivo.Kind = hskCoro then
        C.Font.Color := RGB(250, 204, 21)
      else
        C.Font.Color := clWhite;
    end;
  end;

  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Brush.Style := bsClear;
  InflateRect(RText, -6, -4);
  DrawText(C.Handle, PChar(TextoSlide), Length(TextoSlide), RText,
    DT_CENTER or DT_VCENTER or DT_WORDBREAK or DT_NOPREFIX);

  // Barra de Previa do Proximo Slide na base do palco
  RPeek := Rect(RStage.Left + 2, RStage.Bottom - 24, RStage.Right - 2, RStage.Bottom - 2);
  DrawSmoothRoundRectGdip(C, RPeek, 6, RGB(15, 23, 42), RGB(30, 41, 59), 1);
  if SlideProx <> nil then
  begin
    if SlideProx.Kind = hskBlankFinal then
      ProxTexto := 'Pr'#243'x: [Slide Final Limpo]'
    else
      ProxTexto := 'Pr'#243'x (' + SlideProx.RotuloCurto + '): ' + SlideProx.TextoCorrido;
  end
  else if TotalSlides > 0 then
    ProxTexto := 'Fim do Hino (Ultimo Slide)'
  else
    ProxTexto := 'Roda do Mouse: Avan'#231'a / Volta Slide';

  C.Font.Size := 7;
  C.Font.Style := [];
  C.Font.Color := RGB(148, 163, 184);
  InflateRect(RPeek, -6, 0);
  DrawText(C.Handle, PChar(ProxTexto), Length(ProxTexto), RPeek,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  // 3. OVERLAY TRANSLUCIDO ESTILO SPOTIFY (Exibido apenas quando FMouseInside = True)
  if FMouseInside and (TotalSlides > 0) then
  begin
    DrawSmoothRoundRectGdip(C, Rect(RStage.Left + 4, RStage.Top + 31, RStage.Right - 4, RStage.Bottom - 26),
      8, RGB(8, 12, 22), RGB(56, 189, 248), 1);

    Cy := RStage.Top + 88;
    Cx := (RStage.Left + RStage.Right) div 2;

    FRectBtnBlackout := Rect(Cx - 118, Cy - 16, Cx - 86, Cy + 16);
    FRectBtnPrev     := Rect(Cx - 72,  Cy - 18, Cx - 36, Cy + 18);
    FRectBtnPlayNext := Rect(Cx - 24,  Cy - 24, Cx + 24, Cy + 24);
    FRectBtnNext     := Rect(Cx + 36,  Cy - 18, Cx + 72, Cy + 18);
    FRectBtnFundo    := Rect(Cx + 86,  Cy - 16, Cx + 118, Cy + 16);

    // Botao Blackout [B]
    if EmBlackout then
      DrawCircleGdip(C, Cx - 102, Cy, 16, RGB(185, 28, 28), RGB(252, 165, 165), 1.5, 255)
    else if FHoverZone = mhzOverlayBlackout then
      DrawCircleGdip(C, Cx - 102, Cy, 16, RGB(30, 58, 138), RGB(147, 197, 253), 1.5, 255)
    else
      DrawCircleGdip(C, Cx - 102, Cy, 16, RGB(23, 33, 53), RGB(100, 116, 139), 1.2, 240);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    DrawText(C.Handle, 'B', -1, FRectBtnBlackout, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    // Botao Slide Anterior |<
    if FHoverZone = mhzOverlayPrev then
      DrawCircleGdip(C, Cx - 54, Cy, 18, RGB(30, 58, 138), clWhite, 1.5, 255)
    else
      DrawCircleGdip(C, Cx - 54, Cy, 18, RGB(23, 33, 53), RGB(148, 163, 184), 1.2, 245);
    C.Font.Size := 8;
    C.Font.Color := clWhite;
    DrawText(C.Handle, '|<', -1, FRectBtnPrev, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    // Botao Central Grande Estilo Spotify (Projetar / Proximo Slide)
    if FHoverZone = mhzOverlayPlayNext then
      DrawCircleGdip(C, Cx, Cy, 24, RGB(34, 197, 94), clWhite, 2.0, 255)
    else if NoAr then
      DrawCircleGdip(C, Cx, Cy, 23, clWhite, RGB(34, 197, 94), 2.0, 255)
    else
      DrawCircleGdip(C, Cx, Cy, 23, RGB(29, 185, 84), clWhite, 1.8, 255);
    C.Font.Size := 10;
    C.Font.Style := [fsBold];
    if (FHoverZone <> mhzOverlayPlayNext) and NoAr then
      C.Font.Color := RGB(10, 15, 28)
    else
      C.Font.Color := clWhite;
    if NoAr then
      DrawText(C.Handle, '>>', -1, FRectBtnPlayNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, 'AR', -1, FRectBtnPlayNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    // Botao Proximo Slide >|
    if FHoverZone = mhzOverlayNext then
      DrawCircleGdip(C, Cx + 54, Cy, 18, RGB(30, 58, 138), clWhite, 1.5, 255)
    else
      DrawCircleGdip(C, Cx + 54, Cy, 18, RGB(23, 33, 53), RGB(148, 163, 184), 1.2, 245);
    C.Font.Size := 8;
    C.Font.Color := clWhite;
    DrawText(C.Handle, '>|', -1, FRectBtnNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    // Botao So Fundo [F]
    if EmFundoLimpo then
      DrawCircleGdip(C, Cx + 102, Cy, 16, RGB(3, 105, 161), RGB(125, 211, 252), 1.5, 255)
    else if FHoverZone = mhzOverlayFundo then
      DrawCircleGdip(C, Cx + 102, Cy, 16, RGB(30, 58, 138), RGB(147, 197, 253), 1.5, 255)
    else
      DrawCircleGdip(C, Cx + 102, Cy, 16, RGB(23, 33, 53), RGB(100, 116, 139), 1.2, 240);
    C.Font.Size := 8;
    C.Font.Color := clWhite;
    DrawText(C.Handle, 'F', -1, FRectBtnFundo, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    // Barra de Progresso Interativa de Slides estilo Spotify (clique para saltar)
    FRectProgressBar := Rect(RStage.Left + 16, RStage.Bottom - 44, RStage.Right - 16, RStage.Bottom - 30);
    RProgTrack := Rect(FRectProgressBar.Left + 24, FRectProgressBar.Top + 5,
      FRectProgressBar.Right - 24, FRectProgressBar.Top + 9);
    DrawSmoothRoundRectGdip(C, RProgTrack, 2, RGB(51, 65, 85), RGB(51, 65, 85), 1);

    if TotalSlides > 0 then
    begin
      PctFill := Round(((AtivoIdx + 1) / TotalSlides) * (RProgTrack.Right - RProgTrack.Left));
      RProgFill := Rect(RProgTrack.Left, RProgTrack.Top, RProgTrack.Left + Max(6, PctFill), RProgTrack.Bottom);
      DrawSmoothRoundRectGdip(C, RProgFill, 2, RGB(29, 185, 84), RGB(74, 222, 128), 1);
    end;

    C.Font.Size := 7;
    C.Font.Color := RGB(203, 213, 225);
    C.TextOut(FRectProgressBar.Left, FRectProgressBar.Top + 1, Format('%.2d', [AtivoIdx + 1]));
    C.TextOut(FRectProgressBar.Right - 16, FRectProgressBar.Top + 1, Format('%.2d', [TotalSlides]));
  end
  else
  begin
    FRectBtnBlackout := Rect(0, 0, 0, 0);
    FRectBtnPrev := Rect(0, 0, 0, 0);
    FRectBtnPlayNext := Rect(0, 0, 0, 0);
    FRectBtnNext := Rect(0, 0, 0, 0);
    FRectBtnFundo := Rect(0, 0, 0, 0);
    FRectProgressBar := Rect(0, 0, 0, 0);
  end;

  // 4. Faixa Rapida de Pilulas de Estrofes / Coro (Opcao 4)
  RPillStrip := Rect(12, 220, W - 12, 254);
  DrawSmoothRoundRectGdip(C, RPillStrip, 8, RGB(9, 13, 22), RGB(30, 41, 59), 1);
  ConstruirPillsEstrofes(Pres);

  PillX := RPillStrip.Left + 6;
  for I := 0 to High(FPills) do
  begin
    PillW := Max(34, C.TextWidth(FPills[I].LabelStr) + 14);
    if PillX + PillW > RPillStrip.Right - 4 then Break;
    RPill := Rect(PillX, RPillStrip.Top + 5, PillX + PillW, RPillStrip.Bottom - 5);
    FPills[I].RectPx := RPill;

    if FPills[I].SlideIdx = AtivoIdx then
    begin
      PillBg := RGB(37, 99, 235);
      PillBorder := RGB(147, 197, 253);
      C.Font.Color := clWhite;
    end
    else if (FHoverZone = mhzStanzaPill) and (FHoverPillIdx = I) then
    begin
      PillBg := RGB(30, 58, 138);
      PillBorder := RGB(96, 165, 250);
      C.Font.Color := clWhite;
    end
    else if FPills[I].IsCoro then
    begin
      PillBg := RGB(42, 34, 12);
      PillBorder := RGB(234, 179, 8);
      C.Font.Color := RGB(250, 204, 21);
    end
    else
    begin
      PillBg := RGB(23, 33, 53);
      PillBorder := RGB(51, 65, 85);
      C.Font.Color := RGB(203, 213, 225);
    end;

    DrawSmoothRoundRectGdip(C, RPill, 6, PillBg, PillBorder, 1);
    C.Font.Size := 7;
    C.Font.Style := [fsBold];
    C.Brush.Style := bsClear;
    DrawText(C.Handle, PChar(FPills[I].LabelStr), Length(FPills[I].LabelStr),
      RPill, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    Inc(PillX, PillW + 5);
  end;

  // 5. Rodape Estilo Spotify (Titulo do Hino + Subtitulo + Botao GC Ovl 3 + Botao Rapido Coro)
  RFooter := Rect(12, 260, W - 12, H - 34);
  FRectFooterCoro := Rect(W - 88, 266, W - 14, 308);
  FRectFooterGc   := Rect(W - 146, 266, W - 92, 308);

  if Pres <> nil then
  begin
    { Medley: mostra o hino de origem do slide ativo }
    if Trim(Pres.PresDoSlide(AtivoIdx).Numero) <> '' then
      TituloHino := Pres.PresDoSlide(AtivoIdx).Numero + ' - ' + Pres.PresDoSlide(AtivoIdx).Titulo
    else
      TituloHino := Pres.PresDoSlide(AtivoIdx).Titulo;
    if SlideAtivo <> nil then
      SubHino := SlideAtivo.RotuloCurto + '  |  ' +
        NomeCurtoTransicao(PresForm.TransicaoAtiva, PresForm.DuracaoTransMs)
    else
      SubHino := NomeCurtoTransicao(PresForm.TransicaoAtiva, PresForm.DuracaoTransMs);
  end
  else
  begin
    TituloHino := 'Nenhum Hino Carregado';
    SubHino := 'Selecione um hino na aba Letras & Hinos';
  end;

  C.Font.Name := 'Segoe UI';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  RDraw := Rect(14, 264, FRectFooterGc.Left - 8, 286);
  DrawText(C.Handle, PChar(TituloHino), Length(TituloHino), RDraw,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  C.Font.Size := 8;
  C.Font.Style := [];
  C.Font.Color := RGB(148, 163, 184);
  RDraw := Rect(14, 286, FRectFooterGc.Left - 8, 308);
  DrawText(C.Handle, PChar(SubHino), Length(SubHino), RDraw,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  // Botao GC Ovl 3
  if GcAtivo then
  begin
    BtnBg := RGB(6, 95, 70);
    BtnBorder := RGB(52, 211, 153);
  end
  else if FHoverZone = mhzOverlayGc then
  begin
    BtnBg := RGB(30, 58, 138);
    BtnBorder := RGB(96, 165, 250);
  end
  else
  begin
    BtnBg := RGB(23, 33, 53);
    BtnBorder := RGB(56, 189, 248);
  end;
  DrawSmoothRoundRectGdip(C, FRectFooterGc, 14, BtnBg, BtnBorder, 1);
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'GC 3', -1, FRectFooterGc, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Destacado no Rodape (Pular p/ Coro ou Avancar)
  if FHoverZone = mhzFooterCoro then
  begin
    BtnBg := RGB(161, 98, 7);
    BtnBorder := RGB(253, 224, 71);
  end
  else
  begin
    BtnBg := RGB(66, 48, 12);
    BtnBorder := RGB(234, 179, 8);
  end;
  DrawSmoothRoundRectGdip(C, FRectFooterCoro, 14, BtnBg, BtnBorder, 1);
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(254, 240, 138);
  DrawText(C.Handle, #9733' Coro', -1, FRectFooterCoro, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // 6. Faixa inferior: dica de Atalhos Globais + Botoes FTB e Parar Slides
  FRectFooterStop := Rect(W - 62, H - 29, W - 14, H - 7);
  FRectFooterFtb  := Rect(W - 108, H - 29, W - 66, H - 7);

  C.Font.Size := 7;
  C.Font.Style := [];
  C.Font.Color := RGB(100, 116, 139);
  RDraw := Rect(14, H - 28, FRectFooterFtb.Left - 6, H - 8);
  DrawText(C.Handle, 'Ctrl+Alt: PgDn/Setas · B:Blk · F:FTB · X:Parar', -1, RDraw,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  if ProjectionManagerAtivo and ProjectionManager.FTBAtivo then
  begin
    BtnBg := RGB(180, 83, 9);
    BtnBorder := RGB(251, 191, 36);
  end
  else if FHoverZone = mhzFooterFtb then
  begin
    BtnBg := RGB(30, 58, 138);
    BtnBorder := RGB(96, 165, 250);
  end
  else
  begin
    BtnBg := RGB(23, 33, 53);
    BtnBorder := RGB(51, 65, 85);
  end;
  DrawSmoothRoundRectGdip(C, FRectFooterFtb, 7, BtnBg, BtnBorder, 1);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'FTB', -1, FRectFooterFtb, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  if NoAr then
  begin
    BtnBg := RGB(153, 27, 27);
    BtnBorder := RGB(248, 113, 113);
  end
  else if FHoverZone = mhzFooterStop then
  begin
    BtnBg := RGB(185, 28, 28);
    BtnBorder := RGB(252, 165, 165);
  end
  else
  begin
    BtnBg := RGB(30, 20, 26);
    BtnBorder := RGB(127, 29, 29);
  end;
  DrawSmoothRoundRectGdip(C, FRectFooterStop, 7, BtnBg, BtnBorder, 1);
  C.Font.Color := clWhite;
  DrawSmoothRoundRectGdip(C, FRectFooterStop, 7, BtnBg, BtnBorder, 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'Parar', -1, FRectFooterStop, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFormMiniplayerHino.RenderizarModoPilulaCompacta(C: TCanvas; W, H: Integer);
var
  PresForm: TFormApresentadorHino;
  Pres: THinoPresentation;
  SlideAtivo: THinoDeckSlide;
  AtivoIdx, TotalSlides, Cy, Rx: Integer;
  NoAr, GcAtivo: Boolean;
  TituloCurto, LinhaLetra, BadgeTxt: string;
  RCard, RBadge, RDraw: TRect;
begin
  SetLength(FPills, 0);
  FRectBtnBlackout := Rect(0, 0, 0, 0);
  FRectBtnFundo := Rect(0, 0, 0, 0);
  FRectProgressBar := Rect(0, 0, 0, 0);
  FRectRestoreApp := Rect(0, 0, 0, 0);
  FRectFooterGc := Rect(0, 0, 0, 0);

  PresForm := ObterApresentadorHinoAtivo;
  Pres := nil;
  NoAr := False;
  GcAtivo := False;
  AtivoIdx := 0;
  TotalSlides := 0;
  SlideAtivo := nil;

  if PresForm <> nil then
  begin
    Pres := PresForm.Pres;
    NoAr := PresForm.EstaNoAr;
    GcAtivo := PresForm.OverlayGcAtivo;
    AtivoIdx := PresForm.SlideAtivoIndex;
    if Pres <> nil then
    begin
      TotalSlides := Pres.SlideCount;
      SlideAtivo := Pres.ObterSlide(AtivoIdx);
    end;
  end;

  RCard := Rect(0, 0, W, H);
  if NoAr then
    DrawSmoothRoundRectGdip(C, RCard, 26, RGB(13, 19, 33), RGB(34, 197, 94), 2)
  else
    DrawSmoothRoundRectGdip(C, RCard, 26, RGB(13, 19, 33), RGB(56, 189, 248), 1);

  // Badge Esquerdo (Slide X/N + NO AR)
  RBadge := Rect(10, 10, 86, H - 10);
  if NoAr then
    DrawSmoothRoundRectGdip(C, RBadge, 18, RGB(6, 78, 59), RGB(34, 197, 94), 1)
  else
    DrawSmoothRoundRectGdip(C, RBadge, 18, RGB(23, 33, 53), RGB(56, 189, 248), 1);

  if TotalSlides > 0 then
    BadgeTxt := Format('%d / %d', [AtivoIdx + 1, TotalSlides])
  else
    BadgeTxt := '--';
  C.Brush.Style := bsClear;
  C.Font.Name := 'Segoe UI';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  RDraw := Rect(RBadge.Left, RBadge.Top + 5, RBadge.Right, RBadge.Top + 24);
  DrawText(C.Handle, PChar(BadgeTxt), Length(BadgeTxt), RDraw,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  C.Font.Size := 7;
  RDraw := Rect(RBadge.Left, RBadge.Top + 23, RBadge.Right, RBadge.Bottom - 4);
  if NoAr then
  begin
    C.Font.Color := RGB(74, 222, 128);
    DrawText(C.Handle, 'NO AR', -1, RDraw, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end
  else
  begin
    C.Font.Color := RGB(125, 211, 252);
    DrawText(C.Handle, 'ESPERA', -1, RDraw, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;

  // Botoes a Direita da Pilula
  Cy := H div 2;
  Rx := W - 12;

  FRectClose := Rect(Rx - 24, Cy - 12, Rx, Cy + 12);
  Dec(Rx, 28);

  FRectToggleMode := Rect(Rx - 42, Cy - 13, Rx, Cy + 13);
  Dec(Rx, 47);

  FRectFooterStop := Rect(Rx - 26, Cy - 14, Rx, Cy + 14);
  Dec(Rx, 30);

  FRectFooterFtb := Rect(Rx - 34, Cy - 14, Rx, Cy + 14);
  Dec(Rx, 38);

  FRectFooterCoro := Rect(Rx - 28, Cy - 15, Rx, Cy + 15);
  Dec(Rx, 33);

  FRectFooterGc := Rect(Rx - 30, Cy - 15, Rx, Cy + 15);
  Dec(Rx, 35);

  FRectBtnNext := Rect(Rx - 28, Cy - 15, Rx, Cy + 15);
  Dec(Rx, 32);

  FRectBtnPlayNext := Rect(Rx - 32, Cy - 17, Rx, Cy + 17);
  Dec(Rx, 36);

  FRectBtnPrev := Rect(Rx - 28, Cy - 15, Rx, Cy + 15);
  Dec(Rx, 8);

  // Botao |<
  DrawCircleGdip(C, (FRectBtnPrev.Left + FRectBtnPrev.Right) div 2, Cy, 15,
    RGB(23, 33, 53), RGB(148, 163, 184), 1.2, 255);
  C.Font.Size := 7;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  DrawText(C.Handle, '|<', -1, FRectBtnPrev, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Central >> / AR
  DrawCircleGdip(C, (FRectBtnPlayNext.Left + FRectBtnPlayNext.Right) div 2, Cy, 17,
    RGB(29, 185, 84), clWhite, 1.5, 255);
  C.Font.Size := 8;
  C.Font.Color := clWhite;
  if NoAr then
    DrawText(C.Handle, '>>', -1, FRectBtnPlayNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, 'AR', -1, FRectBtnPlayNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao >|
  DrawCircleGdip(C, (FRectBtnNext.Left + FRectBtnNext.Right) div 2, Cy, 15,
    RGB(23, 33, 53), RGB(148, 163, 184), 1.2, 255);
  C.Font.Size := 7;
  DrawText(C.Handle, '>|', -1, FRectBtnNext, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Coro C
  DrawCircleGdip(C, (FRectFooterCoro.Left + FRectFooterCoro.Right) div 2, Cy, 15,
    RGB(66, 48, 12), RGB(250, 204, 21), 1.2, 255);
  C.Font.Color := RGB(250, 204, 21);
  DrawText(C.Handle, 'C', -1, FRectFooterCoro, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao GC 3
  if GcAtivo then
    DrawSmoothRoundRectGdip(C, FRectFooterGc, 12, RGB(6, 95, 70), RGB(52, 211, 153), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectFooterGc, 12, RGB(23, 33, 53), RGB(56, 189, 248), 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'GC', -1, FRectFooterGc, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao FTB
  if ProjectionManagerAtivo and ProjectionManager.FTBAtivo then
    DrawSmoothRoundRectGdip(C, FRectFooterFtb, 10, RGB(180, 83, 9), RGB(251, 191, 36), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectFooterFtb, 10, RGB(23, 33, 53), RGB(100, 116, 139), 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'FTB', -1, FRectFooterFtb, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Parar Slides
  if NoAr then
    DrawSmoothRoundRectGdip(C, FRectFooterStop, 10, RGB(153, 27, 27), RGB(248, 113, 113), 1)
  else
    DrawSmoothRoundRectGdip(C, FRectFooterStop, 10, RGB(30, 20, 26), RGB(127, 29, 29), 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'Par', -1, FRectFooterStop, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Expandir para Card
  DrawSmoothRoundRectGdip(C, FRectToggleMode, 6, RGB(23, 33, 53), RGB(56, 189, 248), 1);
  C.Font.Color := RGB(226, 232, 240);
  DrawText(C.Handle, 'Card', -1, FRectToggleMode, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Botao Fechar X
  DrawSmoothRoundRectGdip(C, FRectClose, 6, RGB(23, 33, 53), RGB(100, 116, 139), 1);
  C.Font.Color := clWhite;
  DrawText(C.Handle, 'X', -1, FRectClose, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  // Texto Central (Titulo + Linha Atual)
  if Pres <> nil then
  begin
    if Trim(Pres.Numero) <> '' then
      TituloCurto := Pres.Numero + ' - ' + Pres.Titulo
    else
      TituloCurto := Pres.Titulo;
    if SlideAtivo <> nil then
    begin
      if SlideAtivo.Kind = hskBlankFinal then
        LinhaLetra := '[Slide Final em Branco]'
      else
        LinhaLetra := SlideAtivo.TextoCorrido;
    end
    else
      LinhaLetra := '';
  end
  else
  begin
    TituloCurto := 'Miniplayer de Hinos';
    LinhaLetra := 'Nenhum hino aberto';
  end;

  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(56, 189, 248);
  RDraw := Rect(94, 11, Rx - 4, 31);
  DrawText(C.Handle, PChar(TituloCurto), Length(TituloCurto), RDraw,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  if (SlideAtivo <> nil) and (SlideAtivo.Kind = hskCoro) then
    C.Font.Color := RGB(250, 204, 21)
  else
    C.Font.Color := clWhite;
  RDraw := Rect(94, 32, Rx - 4, H - 10);
  DrawText(C.Handle, PChar(LinhaLetra), Length(LinhaLetra), RDraw,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TFormMiniplayerHino.pbCanvasPaint(Sender: TObject);
var
  W, H: Integer;
begin
  W := FPbCanvas.ClientWidth;
  H := FPbCanvas.ClientHeight;
  if (W <= 10) or (H <= 10) then Exit;

  if (FBackBmp.Width <> W) or (FBackBmp.Height <> H) then
  begin
    FBackBmp.Width := W;
    FBackBmp.Height := H;
  end;

  FBackBmp.Canvas.Brush.Color := RGB(14, 18, 28);
  FBackBmp.Canvas.FillRect(Rect(0, 0, W, H));

  if FModoPilula then
    RenderizarModoPilulaCompacta(FBackBmp.Canvas, W, H)
  else
    RenderizarModoCardSpotify(FBackBmp.Canvas, W, H);

  FPbCanvas.Canvas.Draw(0, 0, FBackBmp);
end;

function TFormMiniplayerHino.HitTestPonto(X, Y: Integer; out APillIdx: Integer): TMiniplayerHitZone;
var
  Pt: TPoint;
  I: Integer;
begin
  APillIdx := -1;
  Pt := Point(X, Y);

  if PtInRect(FRectClose, Pt) then
  begin
    Result := mhzClose;
    Exit;
  end;
  if PtInRect(FRectToggleMode, Pt) then
  begin
    Result := mhzToggleMode;
    Exit;
  end;
  if PtInRect(FRectRestoreApp, Pt) then
  begin
    Result := mhzRestoreApp;
    Exit;
  end;
  if PtInRect(FRectBtnPlayNext, Pt) then
  begin
    Result := mhzOverlayPlayNext;
    Exit;
  end;
  if PtInRect(FRectBtnPrev, Pt) then
  begin
    Result := mhzOverlayPrev;
    Exit;
  end;
  if PtInRect(FRectBtnNext, Pt) then
  begin
    Result := mhzOverlayNext;
    Exit;
  end;
  if PtInRect(FRectBtnBlackout, Pt) then
  begin
    Result := mhzOverlayBlackout;
    Exit;
  end;
  if PtInRect(FRectBtnFundo, Pt) then
  begin
    Result := mhzOverlayFundo;
    Exit;
  end;
  if PtInRect(FRectProgressBar, Pt) then
  begin
    Result := mhzProgressBar;
    Exit;
  end;
  if PtInRect(FRectFooterCoro, Pt) then
  begin
    Result := mhzFooterCoro;
    Exit;
  end;
  if PtInRect(FRectFooterGc, Pt) then
  begin
    Result := mhzOverlayGc;
    Exit;
  end;
  if PtInRect(FRectFooterFtb, Pt) then
  begin
    Result := mhzFooterFtb;
    Exit;
  end;
  if PtInRect(FRectFooterStop, Pt) then
  begin
    Result := mhzFooterStop;
    Exit;
  end;

  for I := 0 to High(FPills) do
  begin
    if PtInRect(FPills[I].RectPx, Pt) then
    begin
      APillIdx := I;
      Result := mhzStanzaPill;
      Exit;
    end;
  end;

  Result := mhzDragArea;
end;

procedure TFormMiniplayerHino.RestaurarJanelaPrincipal;
begin
  if Application.MainForm <> nil then
  begin
    if IsIconic(Application.Handle) then
      Application.Restore;
    if Application.MainForm.WindowState = wsMinimized then
      Application.MainForm.WindowState := wsNormal;
    Application.MainForm.Show;
    SetForegroundWindow(Application.MainForm.Handle);
  end;
end;

procedure TFormMiniplayerHino.ExecutarAcaoZona(AZone: TMiniplayerHitZone; APillIdx, AX: Integer);
var
  PresForm: TFormApresentadorHino;
  TrackL, TrackR, TargetIdx, Total: Integer;
  Frac: Double;
begin
  case AZone of
    mhzClose:
      begin
        OcultarMiniplayer;
        Exit;
      end;
    mhzToggleMode:
      begin
        AlternarModoPilula(not FModoPilula);
        Exit;
      end;
    mhzRestoreApp:
      begin
        RestaurarJanelaPrincipal;
        GarantirSempreNoTopo;
        Exit;
      end;
    mhzFooterFtb:
      begin
        PresForm := ObterApresentadorHinoAtivo;
        if PresForm <> nil then
          PresForm.MiniplayerAlternarFtb
        else if ProjectionManagerAtivo then
          ProjectionManager.AlternarFadeToBlack(400);
        NotificarEstadoGlobal;
        GarantirSempreNoTopo;
        AtualizarVisual;
        Exit;
      end;
    mhzFooterStop:
      begin
        PresForm := ObterApresentadorHinoAtivo;
        if (PresForm <> nil) and PresForm.EstaNoAr then
          PresForm.MiniplayerPararTelao
        else if ProjectionManagerAtivo and ProjectionManager.TelaoVisivel then
          ProjectionManager.PararProgram(False);
        NotificarEstadoGlobal;
        GarantirSempreNoTopo;
        AtualizarVisual;
        Exit;
      end;
  end;

  PresForm := ObterApresentadorHinoAtivo;
  if (PresForm = nil) or (PresForm.Pres = nil) or (PresForm.Pres.SlideCount = 0) then Exit;

  case AZone of
    mhzOverlayPrev:
      PresForm.MiniplayerVoltarSlide;
    mhzOverlayPlayNext:
      begin
        if not PresForm.EstaNoAr then
          PresForm.MiniplayerIrParaSlide(PresForm.SlideAtivoIndex, True)
        else
          PresForm.MiniplayerAvancarSlide;
      end;
    mhzOverlayNext:
      PresForm.MiniplayerAvancarSlide;
    mhzOverlayBlackout:
      PresForm.MiniplayerAlternarBlackout;
    mhzOverlayFundo:
      PresForm.MiniplayerAlternarSoFundo;
    mhzOverlayGc:
      PresForm.AlternarOverlayGcRemoto;
    mhzFooterCoro, mhzOverlayCoro:
      PresForm.MiniplayerPularCoro;
    mhzStanzaPill:
      if (APillIdx >= 0) and (APillIdx <= High(FPills)) then
        PresForm.MiniplayerIrParaSlide(FPills[APillIdx].SlideIdx, True);
    mhzProgressBar:
      begin
        Total := PresForm.Pres.SlideCount;
        TrackL := FRectProgressBar.Left + 24;
        TrackR := FRectProgressBar.Right - 24;
        if (Total > 0) and (TrackR > TrackL) then
        begin
          Frac := EnsureRange((AX - TrackL) / (TrackR - TrackL), 0.0, 0.9999);
          TargetIdx := EnsureRange(Trunc(Frac * Total), 0, Total - 1);
          PresForm.MiniplayerIrParaSlide(TargetIdx, True);
        end;
      end;
  end;

  NotificarEstadoGlobal;
  GarantirSempreNoTopo;
  AtualizarVisual;
end;

procedure TFormMiniplayerHino.pbCanvasMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Zone: TMiniplayerHitZone;
  PillIdx: Integer;
begin
  if Button <> mbLeft then Exit;
  FMouseInside := True;
  Zone := HitTestPonto(X, Y, PillIdx);

  if Zone = mhzDragArea then
  begin
    FDragging := True;
    FDragMoved := False;
    GetCursorPos(FDragStartMouse);
    FDragStartWin := Point(Left, Top);
  end
  else
    ExecutarAcaoZona(Zone, PillIdx, X);
end;

procedure TFormMiniplayerHino.pbCanvasMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  CurMouse: TPoint;
  NewZone: TMiniplayerHitZone;
  NewPill: Integer;
begin
  FMouseInside := True;
  if FDragging then
  begin
    if GetCursorPos(CurMouse) then
    begin
      if (Abs(CurMouse.X - FDragStartMouse.X) > 2) or (Abs(CurMouse.Y - FDragStartMouse.Y) > 2) then
        FDragMoved := True;
      SetWindowPos(Handle, HWND_TOPMOST,
        FDragStartWin.X + (CurMouse.X - FDragStartMouse.X),
        FDragStartWin.Y + (CurMouse.Y - FDragStartMouse.Y),
        Width, Height, SWP_NOACTIVATE or SWP_NOSIZE);
    end;
    Exit;
  end;

  NewZone := HitTestPonto(X, Y, NewPill);
  if NewZone = mhzDragArea then
    FPbCanvas.Cursor := crSizeAll
  else
    FPbCanvas.Cursor := crHandPoint;

  if (NewZone <> FHoverZone) or (NewPill <> FHoverPillIdx) then
  begin
    FHoverZone := NewZone;
    FHoverPillIdx := NewPill;
    FPbCanvas.Invalidate;
  end;
end;

procedure TFormMiniplayerHino.pbCanvasMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    FDragging := False;
    if FDragMoved then
    begin
      EncaixarNasBordasMonitor;
      SalvarPosicaoINI;
    end;
  end;
end;

procedure TFormMiniplayerHino.pbCanvasDblClick(Sender: TObject);
var
  Pt: TPoint;
  Zone: TMiniplayerHitZone;
  PillIdx: Integer;
begin
  GetCursorPos(Pt);
  Pt := FPbCanvas.ScreenToClient(Pt);
  Zone := HitTestPonto(Pt.X, Pt.Y, PillIdx);
  if (Zone = mhzDragArea) and (Pt.Y <= 30) then
    AlternarModoPilula(not FModoPilula);
end;

function TFormMiniplayerHino.DoMouseWheel(Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  PresForm: TFormApresentadorHino;
begin
  Result := True;
  PresForm := ObterApresentadorHinoAtivo;
  if PresForm = nil then Exit;
  if WheelDelta < 0 then
    PresForm.MiniplayerAvancarSlide
  else if WheelDelta > 0 then
    PresForm.MiniplayerVoltarSlide;
  NotificarEstadoGlobal;
  GarantirSempreNoTopo;
  AtualizarVisual;
end;

end.
