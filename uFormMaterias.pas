unit uFormMaterias;

{==============================================================================
  Letras Utility - Estudio vMix Pro Broadcast (Materias Separadas)
  Engine 100% Nativa na GPU:
    - Media Foundation GPU (DXVA2 / EVR in-process via mfplay.dll)
    - DirectShow Enhanced Video Renderer (EVR in-process via evr.dll)
    - Zero VLC / Zero Windows Media Player / Zero Processos Externos.
  Recursos vMix Pro Completos:
    1. Transicoes Reais de Video na GPU (Crossfade/Dissolve, Wipe H, Wipe V, Cut, T-Bar, FTB)
    2. Mark In [ / Mark Out ], Slow-Motion / Velocidade (0.25x a 2.0x) e Frame Step (+1f)
    3. Preview e Program 100% Independentes e Simultaneos em GPU (incluindo espelho local)
    4. Aba e Motor de PlayList vMix (Auto-Play Sequencial, Reordenacao, Loop da Fila, Quick Play)
    5. 4 Canais de Overlay simultaneos (1: PIP Inf.Dir, 2: PIP Sup.Dir, 3: Lower Third, 4: PIP Sup.Esq)
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Jpeg, ActiveX, Math,
  IB_Components, IB_Access, IB_Grid,
  uWebIcons, uWebButton, uWebLabel, uWebPanel, uWebInput, uWebToggle,
  uWebTrackBar, uWebGrid,
  uDirectShowPlayer, uTransicao, uVMixContracts, uWebController, uProjectionManager;

const
  WM_MATERIA_THUMB_DONE = WM_APP + 248;

type
  TDeckViewMode = (dvmCards, dvmPlaylist, dvmMixer, dvmGrade);

  TMateriaCardItem = record
    ID: Integer;
    RecNo: Integer;
    Ordem: Integer;
    Titulo: string;
    Tipo: string;
    Caminho: string;
    Volume: Integer;
    AudioAtivo: Boolean;
    LoopAtivo: Boolean;
    DuracaoSeg: Integer;
    MarkInSeg: Integer;
    MarkOutSeg: Integer;
    VelocidadePct: Integer;
    AutoNext: Boolean;
    OverlayCanal: Integer;
    FonteSubTipo: string;
    ChromaAtivo: Boolean;
    ChromaCor: TColor;
    ChromaTol: Integer;
    AfvAtivo: Boolean;
    BusDestino: string;
    GanhoDb: Double;
    ThumbBmp: TBitmap;
  end;

  TFormMaterias = class(TForm)
    pnlTop: TWebPanel;
    lblTitulo: TWebLabel;
    lblMonitor: TWebLabel;
    lblPlayer: TWebLabel;
    cboMonitores: TWebComboBox;
    cboPlayer: TWebComboBox;
    btnFullscreenTelao: TWebButton;
    btnFecharExibicao: TWebButton;
    pnlStudioDeck: TWebPanel;
    pnlMonitorPreview: TWebPanel;
    pnlHeaderPreview: TWebPanel;
    lblHeaderPreview: TWebLabel;
    lblPreviewTag: TWebLabel;
    pnlBoxPreview: TWebPanel;
    imgPreview: TImage;
    pnlFooterPreview: TWebPanel;
    lblPreview: TWebLabel;
    lblInfoItem: TWebLabel;
    btnMarkInPrev: TWebButton;
    btnMarkOutPrev: TWebButton;
    btnClearInOutPrev: TWebButton;
    btnStepPrev: TWebButton;
    btnRatePrev: TWebButton;
    lblTimePreview: TWebLabel;
    pbScrubPreview: TPaintBox;
    btnPlayPrev: TWebButton;
    btnStopPrev: TWebButton;
    btnReinicPrev: TWebButton;
    btnPrevRew5: TWebButton;
    btnPrevFwd5: TWebButton;
    tbVolPreview: TWebTrackBar;
    pnlCenterSwitcher: TWebPanel;
    btnExibir: TWebButton;
    btnCut: TWebButton;
    btnFade: TWebButton;
    btnTransStyle: TWebButton;
    btnPararLateral: TWebButton;
    pnlTBarBox: TWebPanel;
    lblTBarTitulo: TWebLabel;
    tbTBar: TWebTrackBar;
    lblFadeMs: TWebLabel;
    edtFadeMs: TWebEdit;
    lblFtbMs: TWebLabel;
    edtFtbMs: TWebEdit;
    chkFadeAudio: TWebToggle;
    chkLoopVideo: TWebToggle;
    chkAutoNext: TWebToggle;
    pnlTimecodeBox: TWebPanel;
    lblClockStudio: TWebLabel;
    lblTempoVideo: TWebLabel;
    pnlMonitorProgram: TWebPanel;
    pnlHeaderProgram: TWebPanel;
    lblHeaderProgram: TWebLabel;
    lblLiveBadge: TWebLabel;
    pnlBoxProgram: TWebPanel;
    imgProgram: TImage;
    pnlProgramVideo: TWebPanel;
    pnlFooterProgram: TWebPanel;
    lblInfoProgram: TWebLabel;
    btnStepProg: TWebButton;
    btnRateProg: TWebButton;
    lblTimeProgram: TWebLabel;
    pbScrubProgram: TPaintBox;
    btnPlayPauseVideo: TWebButton;
    btnStopVideo: TWebButton;
    btnReinicProg: TWebButton;
    btnRetroceder10: TWebButton;
    btnAvancar10: TWebButton;
    btnMudoVideo: TWebButton;
    tbVolumeVideo: TWebTrackBar;
    pnlBotoes: TWebPanel;
    btnAbaInputs: TWebButton;
    btnAbaPlaylist: TWebButton;
    btnAbaMixer: TWebButton;
    btnAbaGrade: TWebButton;
    btnAddImagem: TWebButton;
    btnAddVideo: TWebButton;
    btnRemover: TWebButton;
    btnLimparTodos: TWebButton;
    btnProjetarLateral: TWebButton;
    pnlCentral: TWebPanel;
    pnlCardsDeck: TWebPanel;
    pbCards: TPaintBox;
    pnlPlaylistDeck: TWebPanel;
    pbPlaylist: TPaintBox;
    pnlMixerDeck: TWebPanel;
    pbAudioMixer: TPaintBox;
    pnlGradeDeck: TWebPanel;
    grdMaterias: TWebGrid;
    dlgOpenImagem: TOpenDialog;
    dlgOpenVideo: TOpenDialog;
    tmrVideo: TTimer;
    tmrAudioVU: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnAtualizarMonitoresClick(Sender: TObject);
    procedure cboMonitoresChange(Sender: TObject);
    procedure cboPlayerChange(Sender: TObject);
    procedure btnAddImagemClick(Sender: TObject);
    procedure btnAddVideoClick(Sender: TObject);
    procedure btnRemoverClick(Sender: TObject);
    procedure btnLimparTodosClick(Sender: TObject);
    procedure btnExibirClick(Sender: TObject);
    procedure btnFecharExibicaoClick(Sender: TObject);
    procedure btnFullscreenTelaoClick(Sender: TObject);
    procedure grdMateriasDblClick(Sender: TObject);
    procedure grdMateriasKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnPlayPauseVideoClick(Sender: TObject);
    procedure btnStopVideoClick(Sender: TObject);
    procedure btnRetroceder10Click(Sender: TObject);
    procedure btnAvancar10Click(Sender: TObject);
    procedure tbPosicaoVideoChange(Sender: TObject);
    procedure tbVolumeVideoChange(Sender: TObject);
    procedure btnMudoVideoClick(Sender: TObject);
    procedure chkLoopVideoClick(Sender: TObject);
    procedure tmrVideoTimer(Sender: TObject);
    procedure btnCutClick(Sender: TObject);
    procedure btnFadeClick(Sender: TObject);
    procedure btnFTBClick(Sender: TObject);
    procedure tbTBarChange(Sender: TObject);
    procedure edtTransicaoExit(Sender: TObject);
    procedure edtTransicaoKeyPress(Sender: TObject; var Key: Char);
    procedure btnPlayPrevClick(Sender: TObject);
    procedure btnStopPrevClick(Sender: TObject);
    procedure btnReinicPrevClick(Sender: TObject);
    procedure btnPrevRew5Click(Sender: TObject);
    procedure btnPrevFwd5Click(Sender: TObject);
    procedure pbScrubPreviewPaint(Sender: TObject);
    procedure pbScrubPreviewMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubPreviewMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubPreviewMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tbVolPreviewChange(Sender: TObject);
    procedure pbScrubProgramPaint(Sender: TObject);
    procedure pbScrubProgramMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubProgramMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbScrubProgramMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnReinicProgClick(Sender: TObject);
    procedure btnMarkInPrevClick(Sender: TObject);
    procedure btnMarkOutPrevClick(Sender: TObject);
    procedure btnClearInOutPrevClick(Sender: TObject);
    procedure btnStepPrevClick(Sender: TObject);
    procedure btnRatePrevClick(Sender: TObject);
    procedure btnStepProgClick(Sender: TObject);
    procedure btnRateProgClick(Sender: TObject);
    procedure btnTransStyleClick(Sender: TObject);
    procedure chkAutoNextClick(Sender: TObject);
    procedure btnAbaInputsClick(Sender: TObject);
    procedure btnAbaPlaylistClick(Sender: TObject);
    procedure btnAbaMixerClick(Sender: TObject);
    procedure btnAbaGradeClick(Sender: TObject);
    procedure pbCardsPaint(Sender: TObject);
    procedure pbCardsMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbCardsDblClick(Sender: TObject);
    procedure pbPlaylistPaint(Sender: TObject);
    procedure pbPlaylistMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbPlaylistDblClick(Sender: TObject);
    procedure pbAudioMixerPaint(Sender: TObject);
    procedure pbAudioMixerMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tmrAudioVUTimer(Sender: TObject);
  private
    FCarregando: Boolean;
    FInicializado: Boolean;
    FViewMode: TDeckViewMode;
    FFTBAtivo: Boolean;
    FFadeOldVol: Integer;
    FTBarCapturado: Boolean;
    FTransitionStyle: TVMixTransitionStyle;
    FAutoNextAtivo: Boolean;

    { Estado do Preview }
    FPreviewVideoAberto: Boolean;
    FEstaTocandoPreview: Boolean;
    FPosSegPreview: Double;
    FDurSegPreview: Double;
    FMarkInPreview: Double;
    FMarkOutPreview: Double;
    FRatePreview: Double;
    FDraggingScrubPrev: Boolean;
    FTipoPreviewAtivo: string;
    FCaminhoPreviewAtivo: string;
    FTituloPreviewAtivo: string;
    FRecNoPreviewAtivo: Integer;

    { Estado do Program }
    FDraggingScrubProg: Boolean;
    FTipoProgramAtivo: string;
    FCaminhoProgramAtivo: string;
    FTituloProgramAtivo: string;
    FRecNoProgramAtivo: Integer;
    FMarkInProgram: Double;
    FMarkOutProgram: Double;
    FRateProgram: Double;

    { Medidores VU }
    FVUMaster: Double;
    FVUInput: array[0..31] of Double;

    { Players GPU Nativos (Preview independente + Espelho Local do Program) }
    FPnlPreviewVideo: TPanel;
    FDSPlayerPreview: TDirectShowPlayer;
    FDSPlayerProgramMirror: TDirectShowPlayer;

    { Cache de Entradas e Miniaturas }
    FListaCache: array of TMateriaCardItem;
    FThumbPaths: TStringList;
    FThumbBitmaps: TList;
    FDurPaths: TStringList;
    FThumbPending: TStringList;
    FThumbGen: Integer;

    { Fade de Audio Nao-Bloqueante }
    FTmrAudioFade: TTimer;
    FAudioFadeAtivo: Boolean;
    FAudioFadeInicioVol: Integer;
    FAudioFadeAlvoVol: Integer;
    FAudioFadeDuracaoMs: Integer;
    FAudioFadeInicioTick: Cardinal;

    { Barra Studio Pro (Releases 9..13) }
    pnlStudioTools: TWebPanel;
    btnNovaCaptura: TWebButton;
    btnTitulosGC: TWebButton;
    btnMultiView: TWebButton;
    btnPresetsCulto: TWebButton;
    btnStreamRec: TWebButton;
    btnPtzWebMidi: TWebButton;
    btnDuckingToggle: TWebButton;
    lblStudioStatusBar: TWebLabel;
    FWebSnapshotTick: Integer;

    procedure WMVmixWebAction(var Msg: TMessage); message WM_VMIX_WEB_ACTION;
    procedure WMMateriaThumbDone(var Msg: TMessage); message WM_MATERIA_THUMB_DONE;
    procedure FormStudioKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnNovaCapturaClick(Sender: TObject);
    procedure btnTitulosGCClick(Sender: TObject);
    procedure btnMultiViewClick(Sender: TObject);
    procedure btnPresetsCultoClick(Sender: TObject);
    procedure btnStreamRecClick(Sender: TObject);
    procedure btnPtzWebMidiClick(Sender: TObject);
    procedure btnDuckingToggleClick(Sender: TObject);
    procedure OnExecutarAcaoRemotaOuAtalho(const AAcao, AParam: string);
    procedure OnProjectionEncerrada(Sender: TObject; ANovoDono: TProgramOwner);
    procedure OnPresetCultoRecarregado(Sender: TObject);
    procedure PublicarSnapshotWeb;
    procedure AtualizarTextoDuckingStatus;

    procedure InicializarEstudioVMix;
    function ObterBackendSelecionado: TVMixPlayerBackend;
    function ProximaVelocidadeVMix(ARateAtual: Double): Double;
    function NomeEstiloTransicao(AStyle: TVMixTransitionStyle): string;
    procedure SalvarParametrosVMixNoBanco(ARecNo: Integer; AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
    procedure MoverItemPlaylist(AIdxCache, ADelta: Integer);
    procedure IrParaItemPlaylist(ADelta: Integer);
    function ObterIndiceCachePorRecNo(ARecNo: Integer): Integer;
    function ObterIndiceCachePorTitulo(const ATitulo: string): Integer;
    procedure AcionarAutoPlayProximoItem;

    procedure CarregarMonitores;
    procedure AjustarLayoutMonitores;
    procedure AtualizarPreviewItem;
    procedure ExibirItemAtual;
    procedure DataSetAfterScroll(IB_Dataset: TIB_Dataset);
    procedure SetViewMode(AMode: TDeckViewMode);
    procedure InvalidarDeckAtivo;
    procedure DesenharCardMonitor(AImage: TImage; const Titulo, Caminho: string;
      ArquivoValido, ModoProgram: Boolean);

    function FormatarTempoSegundos(TotalSeg: Double): string;
    function FormatarTempoCurto(TotalSeg: Double): string;
    function FormatarTempoTriplo(PosSeg, DurSeg: Double): string;
    function ValidarArquivoMidia(const Caminho: string; out MsgErro: string): Boolean;

    procedure GarantirContainerPreview;
    procedure IniciarPlayerPreview(const Caminho: string; StartSec: Integer = 0);
    procedure PararPlayerPreview;
    procedure PausarOuContinuarPreview;
    procedure DefinirPosicaoPreview(Segundos: Double);
    procedure DefinirVolumePreview(Vol0a100: Integer);
    procedure AtualizarEstadoPreview;

    procedure IniciarEspelhoProgramLocal(const Caminho: string; StartSec: Integer = 0);
    procedure PararEspelhoProgramLocal;
    procedure ComandoEspelhoProgramLocal(const Cmd: string);

    procedure LimparThumbsCache;
    function MontarChaveThumb(AIdMateria: Integer; const ACaminho: string): string;
    function ExtrairThumbEInfoShell(const Caminho, Tipo: string; out DurSeg: Integer): TBitmap;
    function ObterThumbCache(const Caminho, Tipo: string): TBitmap;
    function ObterThumbCachePorID(AIdMateria: Integer; const Caminho, Tipo: string; ANeedsDur: Boolean = False): TBitmap;
    function ObterDuracaoCachePorID(AIdMateria: Integer; const Caminho: string): Integer;
    function ObterDuracaoCache(const Caminho: string): Integer;
    procedure SolicitarThumbAsync(AIdMateria: Integer; const ACaminho, ATipo: string; ANeedsDur: Boolean);
    procedure IniciarFadeAudioAsync(AVolInicio, AVolAlvo, ADuracaoMs: Integer);
    procedure OnTimerAudioFade(Sender: TObject);
    procedure SincronizarCacheMaterias;
    procedure DesenharBitmapProporcional(ACanvas: TCanvas; const DestR: TRect; ABmp: TBitmap);
  protected
    procedure DestroyWindowHandle; override;
  public
    destructor Destroy; override;
    procedure SelecionarMateriaPorID(AIdMateria: Integer);
  end;

var
  FormMaterias: TFormMaterias;

implementation

uses
  udmDados, uFormExibicao, uAudioMixer, uCaptureDevice, uStreamRecorder,
  uShortcutsMidi, uNdiOmtBridge, uVMixDialogs;

{$R *.dfm}

const
  CLSID_ShellItem: TGUID = '{9AC9FBE1-E0A2-4AD6-B4EE-E212013EA917}';
  IID_IShellItemImageFactory: TGUID = '{BCC18B79-BA16-442F-80C4-8A59C30C463B}';
  SIIGBF_RESIZETOFIT = $00000000;
  SIIGBF_THUMBNAILONLY = $00000008;

type
  IShellItemImageFactory = interface(IUnknown)
    ['{BCC18B79-BA16-442F-80C4-8A59C30C463B}']
    function GetImage(size: TSize; flags: Integer; out phbm: HBITMAP): HResult; stdcall;
  end;

  TSHCreateItemFromParsingName = function(pszPath: PWideChar; const pbc: IBindCtx;
    const riid: TIID; out ppv): HResult; stdcall;

  TMateriaThumbPayload = class
  public
    IdMateria: Integer;
    Chave: string;
    Caminho: string;
    Tipo: string;
    HBmp: HBITMAP;
    DurSeg: Integer;
  end;

  TMateriaThumbThread = class(TThread)
  private
    FOwnerWnd: HWND;
    FGen: Integer;
    FIdMateria: Integer;
    FChave: string;
    FCaminho: string;
    FTipo: string;
    FNeedsDur: Boolean;
    FProbeExe: string;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwnerWnd: HWND; AGen, AIdMateria: Integer;
      const AChave, ACaminho, ATipo: string; ANeedsDur: Boolean; const AProbeExe: string);
  end;

function ProbeDuracaoFFprobeExe(const AProbeExe, ACaminho: string): Double;
var
  Cmd, OutStr, S: string;
  SA: TSecurityAttributes;
  hRead, hWrite: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buf: array[0..511] of Char;
  BytesRead: DWORD;
  WaitRes: DWORD;
  MS: TMemoryStream;
begin
  Result := 0.0;
  if (Trim(ACaminho) = '') or (not FileExists(ACaminho)) then Exit;
  if Trim(AProbeExe) = '' then Exit;
  if (ExtractFilePath(AProbeExe) <> '') and (not FileExists(AProbeExe)) then Exit;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;
  if not CreatePipe(hRead, hWrite, @SA, 0) then Exit;

  try
    SetHandleInformation(hRead, HANDLE_FLAG_INHERIT, 0);
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
    SI.wShowWindow := SW_HIDE;
    SI.hStdOutput := hWrite;
    SI.hStdError := hWrite;

    Cmd := '"' + AProbeExe + '" -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "' + ACaminho + '"';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;

      WaitRes := WaitForSingleObject(PI.hProcess, 3500);
      if WaitRes = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);

      MS := TMemoryStream.Create;
      try
        while ReadFile(hRead, Buf, SizeOf(Buf), BytesRead, nil) and (BytesRead > 0) do
          MS.WriteBuffer(Buf[0], BytesRead);
        if MS.Size > 0 then
        begin
          SetLength(OutStr, MS.Size);
          MS.Position := 0;
          MS.ReadBuffer(OutStr[1], MS.Size);
        end
        else
          OutStr := '';
      finally
        MS.Free;
      end;

      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);

      S := Trim(OutStr);
      S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
      S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
      Result := StrToFloatDef(S, 0.0);
    end;
  finally
    if hWrite <> 0 then CloseHandle(hWrite);
    if hRead <> 0 then CloseHandle(hRead);
  end;
end;

constructor TMateriaThumbThread.Create(AOwnerWnd: HWND; AGen, AIdMateria: Integer;
  const AChave, ACaminho, ATipo: string; ANeedsDur: Boolean; const AProbeExe: string);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FOwnerWnd := AOwnerWnd;
  FGen := AGen;
  FIdMateria := AIdMateria;
  FChave := AChave;
  FCaminho := ACaminho;
  FTipo := ATipo;
  FNeedsDur := ANeedsDur;
  FProbeExe := AProbeExe;
  Resume;
end;

procedure TMateriaThumbThread.Execute;
var
  Payload: TMateriaThumbPayload;
  Shell32Handle: HMODULE;
  SHCreateItem: TSHCreateItemFromParsingName;
  Factory: IShellItemImageFactory;
  WPath: WideString;
  Sz: TSize;
  HBmp: HBITMAP;
  InitHr: HResult;
begin
  if Terminated or (not IsWindow(FOwnerWnd)) then Exit;

  InitHr := CoInitialize(nil);
  Payload := TMateriaThumbPayload.Create;
  Payload.IdMateria := FIdMateria;
  Payload.Chave := FChave;
  Payload.Caminho := FCaminho;
  Payload.Tipo := FTipo;
  Payload.HBmp := 0;
  Payload.DurSeg := 0;
  try
    try
      if (not Terminated) and FileExists(FCaminho) then
      begin
        Shell32Handle := GetModuleHandle('shell32.dll');
        if Shell32Handle = 0 then
          Shell32Handle := LoadLibrary('shell32.dll');
        if Shell32Handle <> 0 then
        begin
          @SHCreateItem := GetProcAddress(Shell32Handle, 'SHCreateItemFromParsingName');
          if Assigned(SHCreateItem) then
          begin
            WPath := FCaminho;
            if Succeeded(SHCreateItem(PWideChar(WPath), nil, IID_IShellItemImageFactory, Factory)) and
               (Factory <> nil) then
            begin
              Sz.cx := 320;
              Sz.cy := 180;
              HBmp := 0;
              if Succeeded(Factory.GetImage(Sz, SIIGBF_RESIZETOFIT, HBmp)) and (HBmp <> 0) then
                Payload.HBmp := HBmp;
              Factory := nil;
            end;
          end;
        end;

        if FNeedsDur and (not Terminated) and IsWindow(FOwnerWnd) then
          Payload.DurSeg := Round(ProbeDuracaoFFprobeExe(FProbeExe, FCaminho));
      end;

      if (not IsWindow(FOwnerWnd)) or
         (not PostMessage(FOwnerWnd, WM_MATERIA_THUMB_DONE, WPARAM(FGen), LPARAM(Payload))) then
      begin
        if Payload.HBmp <> 0 then
          DeleteObject(Payload.HBmp);
        Payload.Free;
      end;
    except
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
  finally
    if Succeeded(InitHr) then
      CoUninitialize;
  end;
end;

{ ============================================================================
  UTILITARIOS DE FORMATACAO, VALIDACAO E SHELL THUMBNAILS
  ============================================================================ }

function TFormMaterias.FormatarTempoSegundos(TotalSeg: Double): string;
var
  Tot, H, M, S: Integer;
begin
  if TotalSeg < 0 then TotalSeg := 0;
  Tot := Round(TotalSeg);
  H := Tot div 3600;
  M := (Tot mod 3600) div 60;
  S := Tot mod 60;
  Result := Format('%.2d:%.2d:%.2d', [H, M, S]);
end;

function TFormMaterias.FormatarTempoCurto(TotalSeg: Double): string;
var
  Tot, H, M, S: Integer;
begin
  if TotalSeg < 0 then TotalSeg := 0;
  Tot := Round(TotalSeg);
  H := Tot div 3600;
  M := (Tot mod 3600) div 60;
  S := Tot mod 60;
  if H > 0 then
    Result := Format('%d:%.2d:%.2d', [H, M, S])
  else
    Result := Format('%.2d:%.2d', [M, S]);
end;

function TFormMaterias.FormatarTempoTriplo(PosSeg, DurSeg: Double): string;
var
  RemSeg: Double;
begin
  if PosSeg < 0 then PosSeg := 0;
  if DurSeg < 0 then DurSeg := 0;
  RemSeg := DurSeg - PosSeg;
  if RemSeg < 0 then RemSeg := 0;
  Result := Format('%s / %s / -%s', [
    FormatarTempoSegundos(PosSeg),
    FormatarTempoSegundos(DurSeg),
    FormatarTempoSegundos(RemSeg)
  ]);
end;

function IsLiveSourceSpec(const ACaminho: string): Boolean;
var
  U: string;
begin
  U := UpperCase(Trim(ACaminho));
  Result := (Pos('CAMERA://', U) = 1) or
            (Pos('TELA://', U) = 1) or
            (Pos('JANELA://', U) = 1) or
            (Pos('NDI://', U) = 1) or
            (Pos('OMT://', U) = 1);
end;

function BusDestinoParaMask(const ABus: string): Integer;
var
  U: string;
begin
  U := UpperCase(Trim(ABus));
  Result := VMIX_BUS_BIT_MASTER;
  if Pos('A', U) > 0 then Result := Result or VMIX_BUS_BIT_A;
  if Pos('B', U) > 0 then Result := Result or VMIX_BUS_BIT_B;
  if U = 'A' then Result := VMIX_BUS_BIT_A
  else if U = 'B' then Result := VMIX_BUS_BIT_B
  else if U = 'AB' then Result := VMIX_BUS_BIT_A or VMIX_BUS_BIT_B;
end;

function TFormMaterias.ValidarArquivoMidia(const Caminho: string; out MsgErro: string): Boolean;
var
  Attrs: DWORD;
begin
  Result := False;
  MsgErro := '';
  if Trim(Caminho) = '' then
  begin
    MsgErro := 'Caminho do arquivo vazio.';
    Exit;
  end;

  if IsLiveSourceSpec(Caminho) then
  begin
    Result := True;
    Exit;
  end;

  if not FileExists(Caminho) then
  begin
    MsgErro := 'Arquivo n'#227'o encontrado no disco: ' + Caminho;
    Exit;
  end;

  Attrs := GetFileAttributes(PChar(Caminho));
  if (Attrs <> DWORD(-1)) and ((Attrs and $00401000) <> 0) then
  begin
    MsgErro := 'O arquivo est'#225' apenas na nuvem (OneDrive/Google Drive sob demanda) e precisa ser baixado localmente: ' + Caminho;
    Exit;
  end;

  Result := True;
end;

procedure TFormMaterias.DesenharBitmapProporcional(ACanvas: TCanvas; const DestR: TRect; ABmp: TBitmap);
var
  DestW, DestH, DrawW, DrawH, OffX, OffY: Integer;
  ScaleX, ScaleY, Scale: Double;
  OldMode: Integer;
begin
  if (ACanvas = nil) or (ABmp = nil) or (ABmp.Width <= 0) or (ABmp.Height <= 0) then
    Exit;

  DestW := DestR.Right - DestR.Left;
  DestH := DestR.Bottom - DestR.Top;
  if (DestW <= 0) or (DestH <= 0) then
    Exit;

  ScaleX := DestW / ABmp.Width;
  ScaleY := DestH / ABmp.Height;
  if ScaleX < ScaleY then
    Scale := ScaleX
  else
    Scale := ScaleY;

  DrawW := Round(ABmp.Width * Scale);
  DrawH := Round(ABmp.Height * Scale);
  OffX := DestR.Left + ((DestW - DrawW) div 2);
  OffY := DestR.Top + ((DestH - DrawH) div 2);

  OldMode := SetStretchBltMode(ACanvas.Handle, HALFTONE);
  SetBrushOrgEx(ACanvas.Handle, 0, 0, nil);
  StretchBlt(ACanvas.Handle, OffX, OffY, DrawW, DrawH,
    ABmp.Canvas.Handle, 0, 0, ABmp.Width, ABmp.Height, SRCCOPY);
  SetStretchBltMode(ACanvas.Handle, OldMode);
end;

function TFormMaterias.MontarChaveThumb(AIdMateria: Integer; const ACaminho: string): string;
begin
  if AIdMateria > 0 then
    Result := 'ID:' + IntToStr(AIdMateria) + '|' + UpperCase(Trim(ACaminho))
  else
    Result := 'PATH|' + UpperCase(Trim(ACaminho));
end;

procedure TFormMaterias.LimparThumbsCache;
var
  I: Integer;
begin
  Inc(FThumbGen);
  if FThumbBitmaps <> nil then
  begin
    for I := 0 to FThumbBitmaps.Count - 1 do
      TObject(FThumbBitmaps[I]).Free;
    FThumbBitmaps.Clear;
  end;
  if FThumbPaths <> nil then
    FThumbPaths.Clear;
  if FDurPaths <> nil then
    FDurPaths.Clear;
  if FThumbPending <> nil then
    FThumbPending.Clear;
end;

function TFormMaterias.ExtrairThumbEInfoShell(const Caminho, Tipo: string; out DurSeg: Integer): TBitmap;
var
  Shell32Handle: HMODULE;
  SHCreateItem: TSHCreateItemFromParsingName;
  Factory: IShellItemImageFactory;
  HBmp: HBITMAP;
  Sz: TSize;
  WPath: WideString;
  Pic: TPicture;
  TmpBmp: TBitmap;
begin
  Result := nil;
  DurSeg := 0;
  if IsLiveSourceSpec(Caminho) then
  begin
    if (Pos('TELA://', UpperCase(Trim(Caminho))) = 1) or
       (Pos('JANELA://', UpperCase(Trim(Caminho))) = 1) then
    begin
      TmpBmp := TBitmap.Create;
      if CapturarFonteTelaOuJanela(Caminho, TmpBmp) and (TmpBmp.Width > 0) then
        Result := TmpBmp
      else
        TmpBmp.Free;
    end;
    Exit;
  end;
  if not FileExists(Caminho) then Exit;

  if SameText(Tipo, 'IMAGEM') then
  begin
    Pic := TPicture.Create;
    try
      if CarregarImagemGdiPlus(Caminho, Pic, RGB(10, 15, 28)) and
         (Pic.Graphic <> nil) and (Pic.Width > 0) then
      begin
        Result := TBitmap.Create;
        Result.Width := Pic.Width;
        Result.Height := Pic.Height;
        Result.Canvas.Draw(0, 0, Pic.Graphic);
        Exit;
      end;
    finally
      Pic.Free;
    end;
  end;

  Shell32Handle := GetModuleHandle('shell32.dll');
  if Shell32Handle = 0 then
    Shell32Handle := LoadLibrary('shell32.dll');

  if Shell32Handle <> 0 then
  begin
    @SHCreateItem := GetProcAddress(Shell32Handle, 'SHCreateItemFromParsingName');
    if Assigned(SHCreateItem) then
    begin
      WPath := Caminho;
      if Succeeded(SHCreateItem(PWideChar(WPath), nil, IID_IShellItemImageFactory, Factory)) and
         (Factory <> nil) then
      begin
        Sz.cx := 320;
        Sz.cy := 180;
        HBmp := 0;
        if Succeeded(Factory.GetImage(Sz, SIIGBF_RESIZETOFIT, HBmp)) and (HBmp <> 0) then
        begin
          Result := TBitmap.Create;
          Result.Handle := HBmp;
        end;
        Factory := nil;
      end;
    end;
  end;
end;

procedure TFormMaterias.SolicitarThumbAsync(AIdMateria: Integer;
  const ACaminho, ATipo: string; ANeedsDur: Boolean);
var
  Chave, ProbeExe: string;
begin
  if (Trim(ACaminho) = '') or IsLiveSourceSpec(ACaminho) then Exit;
  if not HandleAllocated then Exit;

  if FThumbPending = nil then
  begin
    FThumbPending := TStringList.Create;
    FThumbPending.Sorted := True;
    FThumbPending.Duplicates := dupIgnore;
  end;

  Chave := MontarChaveThumb(AIdMateria, ACaminho);
  if FThumbPending.IndexOf(Chave) >= 0 then Exit;
  FThumbPending.Add(Chave);

  ProbeExe := '';
  if ANeedsDur and (dmDados <> nil) then
    ProbeExe := dmDados.ResolverCaminhoFFprobe;

  TMateriaThumbThread.Create(Handle, FThumbGen, AIdMateria, Chave, ACaminho, ATipo,
    ANeedsDur, ProbeExe);
end;

function TFormMaterias.ObterThumbCachePorID(AIdMateria: Integer;
  const Caminho, Tipo: string; ANeedsDur: Boolean): TBitmap;
var
  Idx, DurSeg: Integer;
  Chave: string;
  Bmp: TBitmap;
begin
  Result := nil;
  if Trim(Caminho) = '' then Exit;

  if FThumbPaths = nil then
  begin
    FThumbPaths := TStringList.Create;
    FThumbBitmaps := TList.Create;
    FDurPaths := TStringList.Create;
  end;

  Chave := MontarChaveThumb(AIdMateria, Caminho);
  Idx := FThumbPaths.IndexOf(Chave);
  if (Idx < 0) and (AIdMateria <= 0) then
  begin
    for Idx := 0 to High(FListaCache) do
      if SameText(FListaCache[Idx].Caminho, Trim(Caminho)) and (FListaCache[Idx].ThumbBmp <> nil) then
      begin
        Result := FListaCache[Idx].ThumbBmp;
        Exit;
      end;
    Idx := FThumbPaths.IndexOf(MontarChaveThumb(0, Caminho));
  end;

  if Idx >= 0 then
  begin
    Result := TBitmap(FThumbBitmaps[Idx]);
    if ANeedsDur and SameText(Tipo, 'VIDEO') and (ObterDuracaoCachePorID(AIdMateria, Caminho) <= 0) then
      SolicitarThumbAsync(AIdMateria, Caminho, Tipo, True);
    Exit;
  end;

  if IsLiveSourceSpec(Caminho) then
  begin
    Bmp := ExtrairThumbEInfoShell(Caminho, Tipo, DurSeg);
    FThumbPaths.Add(Chave);
    FThumbBitmaps.Add(Bmp);
    FDurPaths.Values[Chave] := IntToStr(DurSeg);
    Result := Bmp;
    Exit;
  end;

  SolicitarThumbAsync(AIdMateria, Caminho, Tipo, ANeedsDur or SameText(Tipo, 'VIDEO'));
end;

function TFormMaterias.ObterThumbCache(const Caminho, Tipo: string): TBitmap;
begin
  Result := ObterThumbCachePorID(0, Caminho, Tipo, False);
end;

function TFormMaterias.ObterDuracaoCachePorID(AIdMateria: Integer; const Caminho: string): Integer;
var
  Chave: string;
begin
  Result := 0;
  if FDurPaths = nil then Exit;
  Chave := MontarChaveThumb(AIdMateria, Caminho);
  Result := StrToIntDef(FDurPaths.Values[Chave], 0);
  if (Result <= 0) and (AIdMateria > 0) then
    Result := StrToIntDef(FDurPaths.Values[MontarChaveThumb(0, Caminho)], 0);
end;

function TFormMaterias.ObterDuracaoCache(const Caminho: string): Integer;
begin
  Result := ObterDuracaoCachePorID(0, Caminho);
end;

procedure TFormMaterias.WMMateriaThumbDone(var Msg: TMessage);
var
  Payload: TMateriaThumbPayload;
  Idx, I, P: Integer;
  Bmp: TBitmap;
  qrUpd: TIB_Query;
  PrecisaRedrawPreview: Boolean;
begin
  Payload := TMateriaThumbPayload(Msg.LParam);
  try
    if (Payload = nil) or (FThumbGen < 0) or (Integer(Msg.WParam) <> FThumbGen) then
      Exit;

    if FThumbPending <> nil then
    begin
      P := FThumbPending.IndexOf(Payload.Chave);
      if P >= 0 then
        FThumbPending.Delete(P);
    end;

    if FThumbPaths = nil then
    begin
      FThumbPaths := TStringList.Create;
      FThumbBitmaps := TList.Create;
      FDurPaths := TStringList.Create;
    end;

    Bmp := nil;
    if Payload.HBmp <> 0 then
    begin
      Bmp := TBitmap.Create;
      Bmp.Handle := Payload.HBmp;
      Payload.HBmp := 0;
    end;

    Idx := FThumbPaths.IndexOf(Payload.Chave);
    if Idx >= 0 then
    begin
      if (Bmp <> nil) then
      begin
        TObject(FThumbBitmaps[Idx]).Free;
        FThumbBitmaps[Idx] := Bmp;
      end
      else if FThumbBitmaps[Idx] <> nil then
      begin
        Bmp := TBitmap(FThumbBitmaps[Idx]);
      end;
    end
    else
    begin
      FThumbPaths.Add(Payload.Chave);
      FThumbBitmaps.Add(Bmp);
    end;

    if Payload.DurSeg > 0 then
      FDurPaths.Values[Payload.Chave] := IntToStr(Payload.DurSeg);

    PrecisaRedrawPreview := SameText(Trim(FCaminhoPreviewAtivo), Trim(Payload.Caminho));
    for I := 0 to High(FListaCache) do
    begin
      if ((Payload.IdMateria > 0) and (FListaCache[I].ID = Payload.IdMateria)) or
         SameText(Trim(FListaCache[I].Caminho), Trim(Payload.Caminho)) then
      begin
        if Bmp <> nil then
          FListaCache[I].ThumbBmp := Bmp;
        if (Payload.DurSeg > 0) and (FListaCache[I].DuracaoSeg <= 0) then
          FListaCache[I].DuracaoSeg := Payload.DurSeg;
      end;
    end;

    if (Payload.DurSeg > 0) and (Payload.IdMateria > 0) and
       (dmDados <> nil) and dmDados.cnMestre.Connected then
    begin
      qrUpd := TIB_Query.Create(nil);
      try
        qrUpd.IB_Connection := dmDados.cnMestre;
        qrUpd.IB_Transaction := dmDados.IB_Transaction1;
        qrUpd.SQL.Text := 'UPDATE MATERIAS SET DURACAO_SEG = :P_DUR ' +
                          'WHERE ID_MATERIA = :P_ID AND COALESCE(DURACAO_SEG, 0) <= 0';
        qrUpd.ParamByName('P_DUR').AsInteger := Payload.DurSeg;
        qrUpd.ParamByName('P_ID').AsInteger := Payload.IdMateria;
        try
          qrUpd.ExecSQL;
          if dmDados.IB_Transaction1.InTransaction then
            dmDados.IB_Transaction1.CommitRetaining;
        except
        end;
      finally
        qrUpd.Free;
      end;
    end;

    if PrecisaRedrawPreview then
    begin
      if (Payload.DurSeg > 0) and (FDurSegPreview <= 0) then
      begin
        FDurSegPreview := Payload.DurSeg;
        lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
        pbScrubPreview.Invalidate;
      end;
      if (not FPreviewVideoAberto) and (Bmp <> nil) then
        DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, True, False);
    end;

    InvalidarDeckAtivo;
  finally
    if Payload <> nil then
    begin
      if Payload.HBmp <> 0 then
        DeleteObject(Payload.HBmp);
      Payload.Free;
    end;
  end;
end;

procedure TFormMaterias.SincronizarCacheMaterias;
var
  BM: string;
  Idx, DurBanco, DurCalc: Integer;
  Tipo, Caminho: string;
begin
  SetLength(FListaCache, 0);
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) or dmDados.qrMaterias.IsEmpty then
    Exit;

  FCarregando := True;
  try
    BM := dmDados.qrMaterias.Bookmark;
    dmDados.qrMaterias.DisableControls;
    try
      dmDados.qrMaterias.First;
      Idx := 0;
      while not dmDados.qrMaterias.Eof do
      begin
        SetLength(FListaCache, Idx + 1);
        FListaCache[Idx].ID := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
        FListaCache[Idx].RecNo := dmDados.qrMaterias.RecNo;
        FListaCache[Idx].Ordem := dmDados.qrMaterias.FieldByName('ORDEM').AsInteger;
        FListaCache[Idx].Titulo := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);
        Tipo := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
        Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
        FListaCache[Idx].Tipo := Tipo;
        FListaCache[Idx].Caminho := Caminho;

        FListaCache[Idx].Volume := 100;
        if (dmDados.qrMaterias.FindField('VOLUME') <> nil) and
           (not dmDados.qrMaterias.FieldByName('VOLUME').IsNull) then
          FListaCache[Idx].Volume := dmDados.qrMaterias.FieldByName('VOLUME').AsInteger;

        FListaCache[Idx].AudioAtivo := True;
        if (dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').IsNull) then
          FListaCache[Idx].AudioAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString)) <> 'N');

        FListaCache[Idx].LoopAtivo := False;
        if (dmDados.qrMaterias.FindField('LOOP_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('LOOP_ATIVO').IsNull) then
          FListaCache[Idx].LoopAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('LOOP_ATIVO').AsString)) = 'S');

        DurBanco := 0;
        if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('DURACAO_SEG').IsNull) then
          DurBanco := dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger;

        FListaCache[Idx].MarkInSeg := 0;
        if (dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('MARK_IN_SEG').IsNull) then
          FListaCache[Idx].MarkInSeg := dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger;

        FListaCache[Idx].MarkOutSeg := 0;
        if (dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil) and
           (not dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').IsNull) then
          FListaCache[Idx].MarkOutSeg := dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger;

        FListaCache[Idx].VelocidadePct := 100;
        if (dmDados.qrMaterias.FindField('VELOCIDADE') <> nil) and
           (not dmDados.qrMaterias.FieldByName('VELOCIDADE').IsNull) and
           (dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger > 0) then
          FListaCache[Idx].VelocidadePct := dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger;

        FListaCache[Idx].AutoNext := False;
        if (dmDados.qrMaterias.FindField('AUTO_NEXT') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AUTO_NEXT').IsNull) then
          FListaCache[Idx].AutoNext := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString)) = 'S');

        FListaCache[Idx].OverlayCanal := 0;
        if (dmDados.qrMaterias.FindField('OVERLAY_CANAL') <> nil) and
           (not dmDados.qrMaterias.FieldByName('OVERLAY_CANAL').IsNull) then
          FListaCache[Idx].OverlayCanal := dmDados.qrMaterias.FieldByName('OVERLAY_CANAL').AsInteger;

        FListaCache[Idx].FonteSubTipo := Tipo;
        if (dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').IsNull) and
           (Trim(dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString) <> '') then
          FListaCache[Idx].FonteSubTipo := UpperCase(Trim(dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString));

        FListaCache[Idx].ChromaAtivo := False;
        if (dmDados.qrMaterias.FindField('CHROMA_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_ATIVO').IsNull) then
          FListaCache[Idx].ChromaAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('CHROMA_ATIVO').AsString)) = 'S');

        FListaCache[Idx].ChromaCor := TColor(RGB(0, 177, 64));
        if (dmDados.qrMaterias.FindField('CHROMA_COR') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_COR').IsNull) then
          FListaCache[Idx].ChromaCor := TColor(dmDados.qrMaterias.FieldByName('CHROMA_COR').AsInteger);

        FListaCache[Idx].ChromaTol := 48;
        if (dmDados.qrMaterias.FindField('CHROMA_TOLERANCIA') <> nil) and
           (not dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').IsNull) and
           (dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').AsInteger > 0) then
          FListaCache[Idx].ChromaTol := dmDados.qrMaterias.FieldByName('CHROMA_TOLERANCIA').AsInteger;

        FListaCache[Idx].AfvAtivo := True;
        if (dmDados.qrMaterias.FindField('AFV_ATIVO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('AFV_ATIVO').IsNull) then
          FListaCache[Idx].AfvAtivo := (UpperCase(Trim(dmDados.qrMaterias.FieldByName('AFV_ATIVO').AsString)) <> 'N');

        FListaCache[Idx].BusDestino := 'M';
        if (dmDados.qrMaterias.FindField('BUS_DESTINO') <> nil) and
           (not dmDados.qrMaterias.FieldByName('BUS_DESTINO').IsNull) and
           (Trim(dmDados.qrMaterias.FieldByName('BUS_DESTINO').AsString) <> '') then
          FListaCache[Idx].BusDestino := UpperCase(Trim(dmDados.qrMaterias.FieldByName('BUS_DESTINO').AsString));

        FListaCache[Idx].GanhoDb := 0.0;
        if (dmDados.qrMaterias.FindField('GANHO_DB') <> nil) and
           (not dmDados.qrMaterias.FieldByName('GANHO_DB').IsNull) then
          FListaCache[Idx].GanhoDb := dmDados.qrMaterias.FieldByName('GANHO_DB').AsFloat;

        FListaCache[Idx].ThumbBmp := ObterThumbCachePorID(FListaCache[Idx].ID, Caminho, Tipo, DurBanco <= 0);
        DurCalc := ObterDuracaoCachePorID(FListaCache[Idx].ID, Caminho);
        if DurBanco > 0 then
          FListaCache[Idx].DuracaoSeg := DurBanco
        else if DurCalc > 0 then
          FListaCache[Idx].DuracaoSeg := DurCalc
        else
          FListaCache[Idx].DuracaoSeg := 0;

        Inc(Idx);
        dmDados.qrMaterias.Next;
      end;
      dmDados.qrMaterias.Bookmark := BM;
    finally
      dmDados.qrMaterias.EnableControls;
    end;
  finally
    FCarregando := False;
  end;
end;

function TFormMaterias.ObterIndiceCachePorRecNo(ARecNo: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FListaCache) do
    if FListaCache[I].RecNo = ARecNo then
    begin
      Result := I;
      Exit;
    end;
end;

function TFormMaterias.ObterIndiceCachePorTitulo(const ATitulo: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FListaCache) do
    if SameText(FListaCache[I].Titulo, ATitulo) then
    begin
      Result := I;
      Exit;
    end;
end;

procedure TFormMaterias.SalvarParametrosVMixNoBanco(ARecNo: Integer;
  AMarkIn, AMarkOut, AVelPct: Integer; AAutoNext: Boolean);
var
  Idx, OldRec: Integer;
begin
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) or (ARecNo <= 0) then
    Exit;

  Idx := ObterIndiceCachePorRecNo(ARecNo);
  if Idx >= 0 then
  begin
    FListaCache[Idx].MarkInSeg := AMarkIn;
    FListaCache[Idx].MarkOutSeg := AMarkOut;
    FListaCache[Idx].VelocidadePct := AVelPct;
    FListaCache[Idx].AutoNext := AAutoNext;
  end;

  FCarregando := True;
  try
    OldRec := dmDados.qrMaterias.RecNo;
    try
      dmDados.qrMaterias.RecNo := ARecNo;
      dmDados.qrMaterias.Edit;
      if dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil then
        dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger := AMarkIn;
      if dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil then
        dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger := AMarkOut;
      if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
        dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := AVelPct;
      if dmDados.qrMaterias.FindField('AUTO_NEXT') <> nil then
      begin
        if AAutoNext then
          dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString := 'S'
        else
          dmDados.qrMaterias.FieldByName('AUTO_NEXT').AsString := 'N';
      end;
      dmDados.qrMaterias.Post;
      dmDados.IB_Transaction1.CommitRetaining;
    except
    end;
    if (OldRec > 0) and (dmDados.qrMaterias.RecNo <> OldRec) then
      dmDados.qrMaterias.RecNo := OldRec;
  finally
    FCarregando := False;
  end;
end;

procedure TFormMaterias.MoverItemPlaylist(AIdxCache, ADelta: Integer);
var
  NovoIdx, IdA, IdB, OrdemA, OrdemB, TargetID, I: Integer;
begin
  if (AIdxCache < 0) or (AIdxCache > High(FListaCache)) then Exit;
  NovoIdx := AIdxCache + ADelta;
  if (NovoIdx < 0) or (NovoIdx > High(FListaCache)) then Exit;

  IdA := FListaCache[AIdxCache].ID;
  IdB := FListaCache[NovoIdx].ID;
  OrdemA := FListaCache[AIdxCache].Ordem;
  OrdemB := FListaCache[NovoIdx].Ordem;
  if OrdemA = OrdemB then
  begin
    OrdemA := AIdxCache + 1;
    OrdemB := NovoIdx + 1;
  end;
  TargetID := IdA;

  FCarregando := True;
  try
    dmDados.ExecutarComandoSQL(Format('UPDATE MATERIAS SET ORDEM = %d WHERE ID_MATERIA = %d', [OrdemB, IdA]));
    dmDados.ExecutarComandoSQL(Format('UPDATE MATERIAS SET ORDEM = %d WHERE ID_MATERIA = %d', [OrdemA, IdB]));
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Close;
    dmDados.qrMaterias.Open;
  finally
    FCarregando := False;
  end;

  SincronizarCacheMaterias;
  for I := 0 to High(FListaCache) do
    if FListaCache[I].ID = TargetID then
    begin
      dmDados.qrMaterias.RecNo := FListaCache[I].RecNo;
      Break;
    end;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.IrParaItemPlaylist(ADelta: Integer);
var
  IdxAtual, NovoIdx: Integer;
begin
  if Length(FListaCache) = 0 then Exit;

  IdxAtual := ObterIndiceCachePorTitulo(FTituloProgramAtivo);
  if IdxAtual < 0 then
    IdxAtual := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
  if IdxAtual < 0 then
    IdxAtual := 0;

  NovoIdx := IdxAtual + ADelta;
  if NovoIdx > High(FListaCache) then
  begin
    if chkLoopVideo.Checked then
      NovoIdx := 0
    else
      NovoIdx := High(FListaCache);
  end
  else if NovoIdx < 0 then
  begin
    if chkLoopVideo.Checked then
      NovoIdx := High(FListaCache)
    else
      NovoIdx := 0;
  end;

  if (NovoIdx >= 0) and (NovoIdx <= High(FListaCache)) then
  begin
    dmDados.qrMaterias.RecNo := FListaCache[NovoIdx].RecNo;
    AtualizarPreviewItem;
    btnFadeClick(Self);
    InvalidarDeckAtivo;
  end;
end;

{ ============================================================================
  ENGINES GPU NATIVAS: PREVIEW E ESPELHO LOCAL DO PROGRAM
  ============================================================================ }

function TFormMaterias.ObterBackendSelecionado: TVMixPlayerBackend;
begin
  if cboPlayer = nil then
  begin
    Result := vpbMediaFoundationGPU;
    Exit;
  end;

  case cboPlayer.ItemIndex of
    0: Result := vpbMediaFoundationGPU;
    1: Result := vpbDirectShowEVR;
    2: Result := vpbAutoGPU;
  else
    Result := vpbMediaFoundationGPU;
  end;
end;

procedure TFormMaterias.GarantirContainerPreview;
begin
  if FPnlPreviewVideo = nil then
  begin
    FPnlPreviewVideo := TPanel.Create(Self);
    FPnlPreviewVideo.Parent := pnlBoxPreview;
    FPnlPreviewVideo.Align := alClient;
    FPnlPreviewVideo.BevelOuter := bvNone;
    FPnlPreviewVideo.Color := clBlack;
    FPnlPreviewVideo.Visible := False;
  end;
  if FDSPlayerPreview = nil then
    FDSPlayerPreview := TDirectShowPlayer.Create;
end;

procedure TFormMaterias.IniciarPlayerPreview(const Caminho: string; StartSec: Integer);
var
  InitPos: Double;
begin
  PararPlayerPreview;
  if not FileExists(Caminho) then Exit;

  GarantirContainerPreview;
  imgPreview.Visible := False;
  FPnlPreviewVideo.Visible := True;
  FPnlPreviewVideo.BringToFront;

  FDSPlayerPreview.BackendPreferido := ObterBackendSelecionado;
  FDSPlayerPreview.Loop := False;
  FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);

  if FDSPlayerPreview.CarregarArquivo(Caminho, FPnlPreviewVideo.Handle) then
  begin
    FDSPlayerPreview.SetVolume(tbVolPreview.Position);
    FDSPlayerPreview.SetRate(FRatePreview);

    InitPos := StartSec;
    if (InitPos <= 0) and (FMarkInPreview > 0) then
      InitPos := FMarkInPreview;
    if InitPos > 0 then
      FDSPlayerPreview.SetPosicaoSeg(InitPos);

    FDSPlayerPreview.Play;
    FPreviewVideoAberto := True;
    FEstaTocandoPreview := True;
    btnPlayPrev.Caption := '|| Pause';
  end
  else
  begin
    FPnlPreviewVideo.Visible := False;
    imgPreview.Visible := True;
  end;
end;

procedure TFormMaterias.PararPlayerPreview;
begin
  FPreviewVideoAberto := False;
  FEstaTocandoPreview := False;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.Fechar;
  if FPnlPreviewVideo <> nil then
    FPnlPreviewVideo.Visible := False;
  if imgPreview <> nil then
    imgPreview.Visible := True;
  if btnPlayPrev <> nil then
    btnPlayPrev.Caption := '> Play';
end;

procedure TFormMaterias.PausarOuContinuarPreview;
begin
  if not FPreviewVideoAberto or (FDSPlayerPreview = nil) then Exit;

  if FEstaTocandoPreview then
  begin
    FDSPlayerPreview.Pause;
    FEstaTocandoPreview := False;
    btnPlayPrev.Caption := '> Play';
  end
  else
  begin
    FDSPlayerPreview.Play;
    FEstaTocandoPreview := True;
    btnPlayPrev.Caption := '|| Pause';
  end;
end;

procedure TFormMaterias.DefinirPosicaoPreview(Segundos: Double);
var
  Dur: Double;
begin
  Dur := FDurSegPreview;
  if Dur <= 0 then Dur := 36000;
  if Segundos < 0 then Segundos := 0;
  if Segundos > Dur then Segundos := Dur;
  FPosSegPreview := Segundos;

  if FPreviewVideoAberto and (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    FDSPlayerPreview.SetPosicaoSeg(Segundos);
end;

procedure TFormMaterias.DefinirVolumePreview(Vol0a100: Integer);
begin
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    FDSPlayerPreview.SetVolume(Vol0a100);
end;

procedure TFormMaterias.AtualizarEstadoPreview;
var
  D, P: Double;
begin
  if not FPreviewVideoAberto or (FDSPlayerPreview = nil) or (not FDSPlayerPreview.Carregado) then
    Exit;

  FDSPlayerPreview.VerificarFimDeMidia;
  D := FDSPlayerPreview.GetDuracaoSeg;
  P := FDSPlayerPreview.GetPosicaoSeg;
  if D > 0 then
    FDurSegPreview := D;
  FPosSegPreview := P;
  FEstaTocandoPreview := FDSPlayerPreview.EstaTocando;
  if FEstaTocandoPreview then
    btnPlayPrev.Caption := '|| Pause'
  else
    btnPlayPrev.Caption := '> Play';
end;

procedure TFormMaterias.IniciarEspelhoProgramLocal(const Caminho: string; StartSec: Integer);
begin
  PararEspelhoProgramLocal;
  if not FileExists(Caminho) then Exit;

  if FDSPlayerProgramMirror = nil then
    FDSPlayerProgramMirror := TDirectShowPlayer.Create;

  pnlProgramVideo.Visible := True;
  pnlProgramVideo.BringToFront;
  imgProgram.Visible := False;

  FDSPlayerProgramMirror.BackendPreferido := ObterBackendSelecionado;
  FDSPlayerProgramMirror.Loop := chkLoopVideo.Checked;
  FDSPlayerProgramMirror.ConfigurarCorteInOut(FMarkInProgram, FMarkOutProgram);

  if FDSPlayerProgramMirror.CarregarArquivo(Caminho, pnlProgramVideo.Handle) then
  begin
    FDSPlayerProgramMirror.SetMudo(True);
    FDSPlayerProgramMirror.SetVolume(0);
    FDSPlayerProgramMirror.SetRate(FRateProgram);
    if StartSec > 0 then
      FDSPlayerProgramMirror.SetPosicaoSeg(StartSec)
    else if FMarkInProgram > 0 then
      FDSPlayerProgramMirror.SetPosicaoSeg(FMarkInProgram);
    FDSPlayerProgramMirror.Play;
  end;
end;

procedure TFormMaterias.PararEspelhoProgramLocal;
begin
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.Fechar;
end;

procedure TFormMaterias.ComandoEspelhoProgramLocal(const Cmd: string);
var
  S: string;
  Seg: Integer;
begin
  if (FDSPlayerProgramMirror = nil) or (not FDSPlayerProgramMirror.Carregado) then
    Exit;

  S := LowerCase(Trim(Cmd));
  if S = 'pause' then
  begin
    if (FormExibicao <> nil) and FormExibicao.EstaReproduzindo then
      FDSPlayerProgramMirror.Play
    else
      FDSPlayerProgramMirror.Pause;
  end
  else if Copy(S, 1, 5) = 'seek ' then
  begin
    Seg := StrToIntDef(Trim(Copy(S, 6, 32)), 0);
    FDSPlayerProgramMirror.SetPosicaoSeg(Seg);
  end
  else if S = 'stop' then
    FDSPlayerProgramMirror.Stop;
end;

{ ============================================================================
  CONTROLES VMIX PRO (MARK IN/OUT, VELOCIDADE, STEP, TRANSICOES, AUTO-NEXT)
  ============================================================================ }

function TFormMaterias.ProximaVelocidadeVMix(ARateAtual: Double): Double;
begin
  if ARateAtual < 0.45 then Result := 0.50
  else if ARateAtual < 0.70 then Result := 0.75
  else if ARateAtual < 0.95 then Result := 1.00
  else if ARateAtual < 1.20 then Result := 1.25
  else if ARateAtual < 1.45 then Result := 1.50
  else if ARateAtual < 1.90 then Result := 2.00
  else Result := 0.25;
end;

function TFormMaterias.NomeEstiloTransicao(AStyle: TVMixTransitionStyle): string;
begin
  case AStyle of
    vtsWipeH:   Result := 'Wipe H';
    vtsWipeV:   Result := 'Wipe V';
    vtsSlideH:  Result := 'Slide H';
    vtsZoom:    Result := 'Zoom';
    vtsStinger: Result := 'Stinger';
    vtsCut:     Result := 'Corte';
  else
    Result := 'Dissolve';
  end;
end;

procedure TFormMaterias.cboPlayerChange(Sender: TObject);
begin
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.BackendPreferido := ObterBackendSelecionado;
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.BackendPreferido := ObterBackendSelecionado;
  if FormExibicao <> nil then
    FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
end;

procedure TFormMaterias.btnMarkInPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  FMarkInPreview := FPosSegPreview;
  if (FMarkOutPreview > 0) and (FMarkOutPreview <= FMarkInPreview) then
    FMarkOutPreview := 0;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);
  SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), FAutoNextAtivo);
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnMarkOutPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  if FPosSegPreview > FMarkInPreview then
    FMarkOutPreview := FPosSegPreview
  else
    FMarkOutPreview := FDurSegPreview;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(FMarkInPreview, FMarkOutPreview);
  SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), FAutoNextAtivo);
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnClearInOutPrevClick(Sender: TObject);
begin
  FMarkInPreview := 0;
  FMarkOutPreview := 0;
  if FDSPlayerPreview <> nil then
    FDSPlayerPreview.ConfigurarCorteInOut(0, 0);
  SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, 0, 0,
    Round(FRatePreview * 100), FAutoNextAtivo);
  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnStepPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo <> 'VIDEO' then Exit;
  if not FPreviewVideoAberto then
    IniciarPlayerPreview(FCaminhoPreviewAtivo, Round(FPosSegPreview));
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
  begin
    FDSPlayerPreview.FrameStep;
    FEstaTocandoPreview := False;
    btnPlayPrev.Caption := '> Play';
    AtualizarEstadoPreview;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end;
end;

procedure TFormMaterias.btnRatePrevClick(Sender: TObject);
begin
  FRatePreview := ProximaVelocidadeVMix(FRatePreview);
  if btnRatePrev <> nil then
    btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
  if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
    FDSPlayerPreview.SetRate(FRatePreview);
  SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
    Round(FRatePreview * 100), FAutoNextAtivo);
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnStepProgClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarQuadro;
    if (FDSPlayerProgramMirror <> nil) and FDSPlayerProgramMirror.Carregado then
      FDSPlayerProgramMirror.FrameStep;
    btnPlayPauseVideo.Caption := '> Reproduzir';
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnRateProgClick(Sender: TObject);
begin
  FRateProgram := ProximaVelocidadeVMix(FRateProgram);
  if btnRateProg <> nil then
    btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
    FormExibicao.DefinirVelocidade(FRateProgram);
  if (FDSPlayerProgramMirror <> nil) and FDSPlayerProgramMirror.Carregado then
    FDSPlayerProgramMirror.SetRate(FRateProgram);
  if FRecNoProgramAtivo > 0 then
    SalvarParametrosVMixNoBanco(FRecNoProgramAtivo, Round(FMarkInProgram), Round(FMarkOutProgram),
      Round(FRateProgram * 100), FAutoNextAtivo);
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnTransStyleClick(Sender: TObject);
begin
  case FTransitionStyle of
    vtsFade:
      begin
        FTransitionStyle := vtsWipeH;
        if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Wipe H';
        btnFade.Caption := 'Wipe H [Suave]';
      end;
    vtsWipeH:
      begin
        FTransitionStyle := vtsWipeV;
        if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Wipe V';
        btnFade.Caption := 'Wipe V [Suave]';
      end;
    vtsWipeV:
      begin
        FTransitionStyle := vtsSlideH;
        if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Slide H';
        btnFade.Caption := 'Slide H [Suave]';
      end;
    vtsSlideH:
      begin
        FTransitionStyle := vtsZoom;
        if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Zoom';
        btnFade.Caption := 'Zoom [Suave]';
      end;
    vtsZoom:
      begin
        FTransitionStyle := vtsStinger;
        if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Stinger';
        btnFade.Caption := 'Stinger [Vinheta]';
      end;
  else
    begin
      FTransitionStyle := vtsFade;
      if btnTransStyle <> nil then btnTransStyle.Caption := 'Efeito: Dissolve';
      btnFade.Caption := 'Fade [Suave]';
    end;
  end;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.chkAutoNextClick(Sender: TObject);
begin
  if chkAutoNext <> nil then
    FAutoNextAtivo := chkAutoNext.Checked;
  if FRecNoPreviewAtivo > 0 then
    SalvarParametrosVMixNoBanco(FRecNoPreviewAtivo, Round(FMarkInPreview), Round(FMarkOutPreview),
      Round(FRatePreview * 100), FAutoNextAtivo);
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.AcionarAutoPlayProximoItem;
begin
  IrParaItemPlaylist(1);
end;

{ ============================================================================
  CICLO DE VIDA DO FORMULARIO E LAYOUT RESPONSIVO
  ============================================================================ }

procedure TFormMaterias.DestroyWindowHandle;
begin
  FThumbGen := -1;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  PararPlayerPreview;
  PararEspelhoProgramLocal;
  inherited DestroyWindowHandle;
end;

destructor TFormMaterias.Destroy;
begin
  FThumbGen := -1;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;
  ProjectionManager.UnregisterStudioHandler(OnExecutarAcaoRemotaOuAtalho);
  if ProjectionManager.EstaNoArComo(poMateria, Self) then
    ProjectionManager.PararProgram(True);
  PararPlayerPreview;
  PararEspelhoProgramLocal;
  FreeAndNil(FDSPlayerPreview);
  FreeAndNil(FDSPlayerProgramMirror);
  LimparThumbsCache;
  FreeAndNil(FThumbPaths);
  FreeAndNil(FThumbBitmaps);
  FreeAndNil(FDurPaths);
  FreeAndNil(FThumbPending);
  inherited Destroy;
end;

procedure TFormMaterias.InicializarEstudioVMix;
  function MakeToolBtn(const ACap: string; AStyle: TWebButtonStyle; AClick: TNotifyEvent): TWebButton;
  begin
    Result := TWebButton.Create(Self);
    Result.Parent := pnlStudioTools;
    Result.Caption := ACap;
    Result.ButtonStyle := AStyle;
    Result.Font.Name := 'Inter';
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.OnClick := AClick;
  end;
var
  TargetHwnd: HWND;
begin
  if FInicializado then Exit;
  FInicializado := True;

  FCarregando := True;
  try
    if FRatePreview <= 0 then FRatePreview := 1.0;
    if FRateProgram <= 0 then FRateProgram := 1.0;
    FTransitionStyle := vtsFade;
    KeyPreview := True;
    OnKeyDown := FormStudioKeyDown;

    if FTmrAudioFade = nil then
    begin
      FTmrAudioFade := TTimer.Create(Self);
      FTmrAudioFade.Interval := 25;
      FTmrAudioFade.Enabled := False;
      FTmrAudioFade.OnTimer := OnTimerAudioFade;
      FAudioFadeAtivo := False;
    end;

    { Dock da barra Studio Pro (Releases 9..13) abaixo de pnlBotoes }
    if pnlStudioTools = nil then
    begin
      DisableAlign;
      try
        pnlStudioTools := TWebPanel.Create(Self);
        pnlStudioTools.Parent := Self;
        pnlStudioTools.Align := alTop;
        pnlStudioTools.Height := 36;
        pnlStudioTools.BevelOuter := bvNone;
        pnlStudioTools.PanelRole := wprPlain;
        pnlStudioTools.Color := RGB(15, 23, 42);
        pnlStudioTools.Top := pnlBotoes.Top + pnlBotoes.Height;

        btnNovaCaptura := MakeToolBtn('+ Captura', wbsPrimary, btnNovaCapturaClick);
        btnTitulosGC := MakeToolBtn('Titulos GC', wbsAmber, btnTitulosGCClick);
        btnMultiView := MakeToolBtn('MultiView', wbsDarkSlate, btnMultiViewClick);
        btnPresetsCulto := MakeToolBtn('Presets Culto', wbsDarkSlate, btnPresetsCultoClick);
        btnStreamRec := MakeToolBtn('Stream / Rec', wbsDarkDanger, btnStreamRecClick);
        btnPtzWebMidi := MakeToolBtn('PTZ / Web / MIDI', wbsSecondary, btnPtzWebMidiClick);
        btnDuckingToggle := MakeToolBtn('Ducking: OFF', wbsDarkSlate, btnDuckingToggleClick);

        lblStudioStatusBar := TWebLabel.Create(Self);
        lblStudioStatusBar.Parent := pnlStudioTools;
        lblStudioStatusBar.LabelStyle := wlsCustom;
        lblStudioStatusBar.Transparent := True;
        lblStudioStatusBar.AutoSize := False;
        lblStudioStatusBar.Font.Name := 'Inter';
        lblStudioStatusBar.Font.Size := 8;
        lblStudioStatusBar.Font.Color := RGB(148, 163, 184);
        lblStudioStatusBar.Caption := 'Studio Pro Pronto';
      finally
        EnableAlign;
      end;
    end;

    cboPlayer.Items.Clear;
    cboPlayer.Items.Add('Media Foundation GPU (DXVA2)');
    cboPlayer.Items.Add('DirectShow EVR (Nativo GPU)');
    cboPlayer.Items.Add('Auto Hybrid GPU (MF + EVR)');
    cboPlayer.ItemIndex := 0;
    cboPlayer.OnChange := cboPlayerChange;

    CarregarMonitores;

    AudioMixerEngine.Inicializar;
    AudioMixerEngine.CarregarBusesDoBanco;
    AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
      G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);
    AtualizarTextoDuckingStatus;

    ProjectionManager.RegisterStudioHandler(OnExecutarAcaoRemotaOuAtalho);
    TargetHwnd := Handle;
    if (Application <> nil) and (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
      TargetHwnd := Application.MainForm.Handle;
    if (TargetHwnd <> 0) and G_VMixCfg.WebCtrlEnabled and
       (Trim(G_VMixCfg.WebCtrlPinHash) <> '') and (not WebControllerServer.Running) then
    begin
      if Assigned(WebControllerServer.OnAction) then
        PublicarSnapshotWeb;
    end;

    if (dmDados <> nil) and (not dmDados.qrMaterias.Active) then
      dmDados.qrMaterias.Open;

    if dmDados <> nil then
    begin
      dmDados.qrMaterias.AfterScroll := DataSetAfterScroll;
      grdMaterias.DataSource := dmDados.dsMaterias;
    end;

    SincronizarCacheMaterias;
    SetViewMode(dvmCards);
    DesenharCardMonitor(imgProgram, 'EM ESPERA (STANDBY)', '', True, True);
  finally
    FCarregando := False;
  end;

  AjustarLayoutMonitores;
  AtualizarPreviewItem;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.FormCreate(Sender: TObject);
begin
  InicializarEstudioVMix;
end;

procedure TFormMaterias.FormShow(Sender: TObject);
begin
  if not FInicializado then
    InicializarEstudioVMix
  else
  begin
    AjustarLayoutMonitores;
    InvalidarDeckAtivo;
  end;
end;

procedure TFormMaterias.FormResize(Sender: TObject);
begin
  AjustarLayoutMonitores;
end;

procedure TFormMaterias.InvalidarDeckAtivo;
begin
  if FCarregando then Exit;
  case FViewMode of
    dvmCards:    if pbCards <> nil then pbCards.Invalidate;
    dvmPlaylist: if pbPlaylist <> nil then pbPlaylist.Invalidate;
    dvmMixer:    if pbAudioMixer <> nil then pbAudioMixer.Invalidate;
    dvmGrade:    if grdMaterias <> nil then grdMaterias.Invalidate;
  end;
end;

procedure TFormMaterias.AjustarLayoutMonitores;
var
  DeckW, DeckH, MonW, CenterW, Margin: Integer;
  DisponivelH, IdealDeckH: Integer;
begin
  if (pnlStudioDeck = nil) or (pnlMonitorPreview = nil) or
     (pnlCenterSwitcher = nil) or (pnlMonitorProgram = nil) then
    Exit;

  pnlTop.Height := 44;
  pnlBotoes.Height := 42;

  { 1. Ajuste responsivo do cabecalho superior (pnlTop) }
  if (pnlTop <> nil) and (btnFecharExibicao <> nil) and (btnFullscreenTelao <> nil) then
  begin
    btnFecharExibicao.Anchors := [akTop, akLeft];
    btnFullscreenTelao.Anchors := [akTop, akLeft];

    if pnlTop.ClientWidth < 1120 then
    begin
      btnFecharExibicao.Width := 110;
      btnFecharExibicao.Caption := 'Fechar [Esc]';
      btnFullscreenTelao.Width := 120;
      btnFullscreenTelao.Caption := 'Fullscreen';
    end
    else
    begin
      btnFecharExibicao.Width := 122;
      btnFecharExibicao.Caption := 'Fechar Tel'#227'o [Esc]';
      btnFullscreenTelao.Width := 136;
      btnFullscreenTelao.Caption := 'Fullscreen Tel'#227'o';
    end;

    btnFecharExibicao.Left := pnlTop.ClientWidth - 12 - btnFecharExibicao.Width;
    btnFullscreenTelao.Left := btnFecharExibicao.Left - 8 - btnFullscreenTelao.Width;

    if (cboMonitores <> nil) and (cboPlayer <> nil) and (lblPlayer <> nil) then
    begin
      if pnlTop.ClientWidth < 1120 then
      begin
        cboMonitores.Width := 150;
        lblPlayer.Left := cboMonitores.Left + cboMonitores.Width + 8;
        cboPlayer.Left := lblPlayer.Left + lblPlayer.Width + 6;
        cboPlayer.Width := 145;
      end
      else
      begin
        cboMonitores.Width := 200;
        lblPlayer.Left := cboMonitores.Left + cboMonitores.Width + 12;
        cboPlayer.Left := lblPlayer.Left + lblPlayer.Width + 8;
        cboPlayer.Width := 185;
      end;
    end;
  end;

  { 2. Ajuste vertical proporcional do deck dos monitores }
  DisponivelH := ClientHeight - pnlTop.Height - pnlBotoes.Height;
  if DisponivelH < 260 then
    IdealDeckH := 180
  else
  begin
    IdealDeckH := Round(DisponivelH * 0.54);
    if IdealDeckH < 200 then IdealDeckH := 200;
    if IdealDeckH > 350 then IdealDeckH := 350;
    if DisponivelH - IdealDeckH < 120 then
      IdealDeckH := DisponivelH - 120;
  end;
  if IdealDeckH < 160 then IdealDeckH := 160;
  pnlStudioDeck.Height := IdealDeckH;

  { 3. Ajuste dos monitores no deck central }
  DeckW := pnlStudioDeck.ClientWidth;
  DeckH := pnlStudioDeck.ClientHeight;
  Margin := 10;
  CenterW := 132;

  MonW := (DeckW - (Margin * 2) - CenterW - 16) div 2;
  if MonW < 180 then MonW := 180;

  pnlMonitorPreview.SetBounds(Margin, 4, MonW, DeckH - 8);
  pnlCenterSwitcher.SetBounds(Margin + MonW + 8, 4, CenterW, DeckH - 8);
  pnlMonitorProgram.SetBounds(Margin + MonW + 8 + CenterW + 8, 4, MonW, DeckH - 8);

  if lblPreviewTag <> nil then
    lblPreviewTag.Left := MonW - 76;
  if lblLiveBadge <> nil then
    lblLiveBadge.Left := MonW - 92;

  { Rodape do Preview: [ In | Out ] | Limpar | +1f | 1.00x + Timeline }
  if (btnRatePrev <> nil) and (btnStepPrev <> nil) and (btnClearInOutPrev <> nil) and
     (btnMarkOutPrev <> nil) and (btnMarkInPrev <> nil) then
  begin
    btnRatePrev.SetBounds(MonW - 56, 3, 48, 20);
    btnStepPrev.SetBounds(btnRatePrev.Left - 38, 3, 36, 20);
    btnClearInOutPrev.SetBounds(btnStepPrev.Left - 46, 3, 44, 20);
    btnMarkOutPrev.SetBounds(btnClearInOutPrev.Left - 44, 3, 42, 20);
    btnMarkInPrev.SetBounds(btnMarkOutPrev.Left - 42, 3, 40, 20);
    lblInfoItem.Width := Max(60, btnMarkInPrev.Left - lblInfoItem.Left - 6);
  end;
  if lblTimePreview <> nil then
    lblTimePreview.Width := MonW - 16;
  if pbScrubPreview <> nil then
    pbScrubPreview.Width := MonW - 16;
  if tbVolPreview <> nil then
    tbVolPreview.Width := Max(80, MonW - tbVolPreview.Left - 10);

  { Rodape do Program: +1f | 1.00x + Timeline }
  if (btnRateProg <> nil) and (btnStepProg <> nil) then
  begin
    btnRateProg.SetBounds(MonW - 58, 3, 50, 20);
    btnStepProg.SetBounds(btnRateProg.Left - 40, 3, 38, 20);
    lblInfoProgram.Width := Max(60, btnStepProg.Left - lblInfoProgram.Left - 6);
  end;
  if lblTimeProgram <> nil then
    lblTimeProgram.Width := MonW - 16;
  if pbScrubProgram <> nil then
    pbScrubProgram.Width := MonW - 16;
  if tbVolumeVideo <> nil then
    tbVolumeVideo.Width := Max(60, MonW - tbVolumeVideo.Left - 10);

  { Ajuste interno do Switcher Central }
  if DeckH < 310 then
  begin
    btnExibir.SetBounds(4, 2, CenterW - 8, 24);
    btnCut.SetBounds(4, 28, CenterW - 8, 22);
    btnFade.SetBounds(4, 52, CenterW - 8, 22);
    if btnTransStyle <> nil then btnTransStyle.SetBounds(4, 76, CenterW - 8, 18);
    btnPararLateral.SetBounds(4, 96, CenterW - 8, 22);
    pnlTBarBox.SetBounds(4, 120, CenterW - 8, 38);
    lblFadeMs.SetBounds(6, 162, 44, 14);
    edtFadeMs.SetBounds(54, 159, 64, 19);
    lblFtbMs.SetBounds(6, 183, 44, 14);
    edtFtbMs.SetBounds(54, 180, 64, 19);
    chkFadeAudio.SetBounds(6, 201, CenterW - 12, 15);
    chkLoopVideo.SetBounds(6, 217, CenterW - 12, 15);
    if chkAutoNext <> nil then chkAutoNext.SetBounds(6, 233, CenterW - 12, 15);
    pnlTimecodeBox.SetBounds(4, 250, CenterW - 8, 34);
  end
  else
  begin
    btnExibir.SetBounds(6, 4, CenterW - 12, 28);
    btnCut.SetBounds(6, 34, CenterW - 12, 24);
    btnFade.SetBounds(6, 60, CenterW - 12, 24);
    if btnTransStyle <> nil then btnTransStyle.SetBounds(6, 86, CenterW - 12, 20);
    btnPararLateral.SetBounds(6, 108, CenterW - 12, 24);
    pnlTBarBox.SetBounds(6, 134, CenterW - 12, 50);
    lblFadeMs.SetBounds(8, 188, 46, 14);
    edtFadeMs.SetBounds(60, 185, 62, 20);
    lblFtbMs.SetBounds(8, 211, 46, 14);
    edtFtbMs.SetBounds(60, 208, 62, 20);
    chkFadeAudio.SetBounds(8, 232, CenterW - 16, 16);
    chkLoopVideo.SetBounds(8, 250, CenterW - 16, 16);
    if chkAutoNext <> nil then chkAutoNext.SetBounds(8, 268, CenterW - 16, 16);
    pnlTimecodeBox.SetBounds(6, 288, CenterW - 12, 42);
  end;

  { 4. Ajuste da barra de abas e botoes (pnlBotoes) }
  if (pnlBotoes <> nil) and (btnProjetarLateral <> nil) then
  begin
    btnProjetarLateral.Anchors := [akTop, akLeft];
    if pnlBotoes.ClientWidth < 1120 then
    begin
      btnAbaInputs.SetBounds(8, 6, 118, 30);
      if btnAbaPlaylist <> nil then btnAbaPlaylist.SetBounds(130, 6, 110, 30);
      btnAbaMixer.SetBounds(244, 6, 112, 30);
      btnAbaGrade.SetBounds(360, 6, 112, 30);
      btnAddImagem.SetBounds(478, 6, 88, 30);
      btnAddVideo.SetBounds(570, 6, 84, 30);
      btnRemover.SetBounds(658, 6, 78, 30);
      btnLimparTodos.SetBounds(740, 6, 64, 30);
      btnProjetarLateral.Width := 148;
      btnProjetarLateral.Caption := 'Enviar Tel'#227'o [Enter]';
    end
    else
    begin
      btnAbaInputs.SetBounds(12, 6, 142, 30);
      if btnAbaPlaylist <> nil then btnAbaPlaylist.SetBounds(160, 6, 134, 30);
      btnAbaMixer.SetBounds(300, 6, 132, 30);
      btnAbaGrade.SetBounds(438, 6, 132, 30);
      btnAddImagem.SetBounds(580, 6, 104, 30);
      btnAddVideo.SetBounds(690, 6, 100, 30);
      btnRemover.SetBounds(796, 6, 88, 30);
      btnLimparTodos.SetBounds(890, 6, 72, 30);
      btnProjetarLateral.Width := 200;
      btnProjetarLateral.Caption := 'Enviar para Tel'#227'o [Enter]';
    end;
    btnProjetarLateral.Left := pnlBotoes.ClientWidth - 12 - btnProjetarLateral.Width;
  end;

  { 5. Ajuste da barra Studio Pro (pnlStudioTools) }
  if (pnlStudioTools <> nil) and (btnNovaCaptura <> nil) then
  begin
    if pnlStudioTools.ClientWidth < 1120 then
    begin
      btnNovaCaptura.SetBounds(8, 5, 86, 26);
      btnTitulosGC.SetBounds(98, 5, 82, 26);
      btnMultiView.SetBounds(184, 5, 78, 26);
      btnPresetsCulto.SetBounds(266, 5, 96, 26);
      btnStreamRec.SetBounds(366, 5, 92, 26);
      btnPtzWebMidi.SetBounds(462, 5, 114, 26);
      btnDuckingToggle.SetBounds(580, 5, 96, 26);
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.SetBounds(684, 9, Max(100, pnlStudioTools.ClientWidth - 694), 18);
    end
    else
    begin
      btnNovaCaptura.SetBounds(12, 5, 96, 26);
      btnTitulosGC.SetBounds(114, 5, 92, 26);
      btnMultiView.SetBounds(212, 5, 88, 26);
      btnPresetsCulto.SetBounds(306, 5, 110, 26);
      btnStreamRec.SetBounds(422, 5, 108, 26);
      btnPtzWebMidi.SetBounds(536, 5, 128, 26);
      btnDuckingToggle.SetBounds(670, 5, 112, 26);
      if lblStudioStatusBar <> nil then
        lblStudioStatusBar.SetBounds(792, 9, Max(120, pnlStudioTools.ClientWidth - 804), 18);
    end;
  end;

  InvalidarDeckAtivo;
end;

procedure TFormMaterias.CarregarMonitores;
var
  I: Integer;
  Descricao, PrimarioStr: string;
begin
  cboMonitores.Items.Clear;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[I].Primary then
      PrimarioStr := '(Principal)'
    else
      PrimarioStr := '(Secund'#225'rio / Tel'#227'o)';

    Descricao := Format('Monitor %d: %d x %d  %s',
      [I + 1, Screen.Monitors[I].Width, Screen.Monitors[I].Height, PrimarioStr]);
    cboMonitores.Items.Add(Descricao);
  end;

  if (udmDados.G_MonitorPadrao >= 0) and (udmDados.G_MonitorPadrao < Screen.MonitorCount) then
    cboMonitores.ItemIndex := udmDados.G_MonitorPadrao
  else if Screen.MonitorCount > 1 then
    cboMonitores.ItemIndex := 1
  else
    cboMonitores.ItemIndex := 0;
end;

procedure TFormMaterias.btnAtualizarMonitoresClick(Sender: TObject);
begin
  CarregarMonitores;
end;

procedure TFormMaterias.cboMonitoresChange(Sender: TObject);
begin
  ProjectionManager.DefinirMonitorProgram(cboMonitores.ItemIndex,
    ProjectionManager.EstaNoArComo(poMateria, Self));
end;

procedure TFormMaterias.DataSetAfterScroll(IB_Dataset: TIB_Dataset);
begin
  if not FCarregando then
    AtualizarPreviewItem;
end;

procedure TFormMaterias.DesenharCardMonitor(AImage: TImage;
  const Titulo, Caminho: string; ArquivoValido, ModoProgram: Boolean);
var
  Bmp: TBitmap;
  W, H, Cx, Cy: Integer;
  R: TRect;
  AccentCol: TColor;
  TagStr: string;
  Pts: array[0..2] of TPoint;
  ThumbBmp: TBitmap;
begin
  W := AImage.Width;
  H := AImage.Height;
  if (W <= 0) or (H <= 0) then Exit;

  Bmp := TBitmap.Create;
  try
    Bmp.Width := W;
    Bmp.Height := H;

    Bmp.Canvas.Brush.Color := RGB(10, 15, 28);
    Bmp.Canvas.FillRect(Rect(0, 0, W, H));

    Bmp.Canvas.Pen.Color := RGB(24, 34, 54);
    Bmp.Canvas.MoveTo(0, H div 2);
    Bmp.Canvas.LineTo(W, H div 2);
    Bmp.Canvas.MoveTo(W div 2, 0);
    Bmp.Canvas.LineTo(W div 2, H);

    Cx := W div 2;
    Cy := (H div 2) - 22;

    if Caminho = '' then
    begin
      Bmp.Canvas.Brush.Style := bsClear;
      Bmp.Canvas.Font.Name := 'Inter';
      Bmp.Canvas.Font.Size := 11;
      Bmp.Canvas.Font.Color := RGB(100, 116, 139);
      Bmp.Canvas.Font.Style := [fsBold];
      R := Rect(16, (H div 2) - 12, W - 16, (H div 2) + 20);
      DrawText(Bmp.Canvas.Handle, PChar(Titulo), -1, R, DT_CENTER or DT_SINGLELINE);
    end
    else if ArquivoValido then
    begin
      if ModoProgram then
        AccentCol := RGB(16, 185, 129)
      else
        AccentCol := RGB(245, 158, 11);

      ThumbBmp := ObterThumbCache(Caminho, '');
      if ThumbBmp <> nil then
      begin
        DesenharBitmapProporcional(Bmp.Canvas, Rect(0, 0, W, H), ThumbBmp);

        if (not ModoProgram) and (FTipoPreviewAtivo = 'VIDEO') then
        begin
          DrawSmoothRoundRect(Bmp.Canvas, Rect(12, H - 32, W - 12, H - 6),
            6, RGB(15, 23, 42), AccentCol, 1);
          Bmp.Canvas.Brush.Style := bsClear;
          Bmp.Canvas.Font.Name := 'Inter';
          Bmp.Canvas.Font.Size := 8;
          Bmp.Canvas.Font.Color := clWhite;
          Bmp.Canvas.Font.Style := [fsBold];
          R := Rect(20, H - 30, W - 20, H - 8);
          TagStr := #149' GPU PRONTA (CLIQUE EM "> PLAY" PARA REPRODUZIR NO PREVIEW)';
          DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
        end;
      end
      else
      begin
        DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 28, Cy - 24, Cx + 28, Cy + 24),
          12, AccentCol, clNone, 0);

        Bmp.Canvas.Brush.Color := clWhite;
        Bmp.Canvas.Pen.Color := clWhite;
        Pts[0] := Point(Cx - 8, Cy - 11);
        Pts[1] := Point(Cx - 8, Cy + 11);
        Pts[2] := Point(Cx + 12, Cy);
        Bmp.Canvas.Polygon(Pts);

        Bmp.Canvas.Brush.Style := bsClear;
        Bmp.Canvas.Font.Name := 'Inter';
        Bmp.Canvas.Font.Size := 10;
        Bmp.Canvas.Font.Color := AccentCol;
        Bmp.Canvas.Font.Style := [fsBold];
        R := Rect(12, Cy + 34, W - 12, Cy + 54);
        if ModoProgram then
          TagStr := 'GPU ATIVA NO TEL'#195'O (' + UpperCase(ExtractFileExt(Caminho)) + ')'
        else
          TagStr := 'PRONTO NO PREVIEW GPU (' + UpperCase(ExtractFileExt(Caminho)) + ')';
        DrawText(Bmp.Canvas.Handle, PChar(TagStr), -1, R, DT_CENTER or DT_SINGLELINE);

        Bmp.Canvas.Font.Size := 9;
        Bmp.Canvas.Font.Color := RGB(226, 232, 240);
        Bmp.Canvas.Font.Style := [];
        R := Rect(16, Cy + 58, W - 16, H - 10);
        DrawText(Bmp.Canvas.Handle, PChar(ExtractFileName(Caminho)), -1, R, DT_CENTER or DT_WORDBREAK);
      end;
    end
    else
    begin
      DrawSmoothRoundRect(Bmp.Canvas, Rect(Cx - 24, Cy - 22, Cx + 24, Cy + 22),
        10, RGB(220, 38, 38), clNone, 0);
      Bmp.Canvas.Brush.Style := bsClear;
      Bmp.Canvas.Font.Name := 'Inter';
      Bmp.Canvas.Font.Size := 16;
      Bmp.Canvas.Font.Color := clWhite;
      Bmp.Canvas.Font.Style := [fsBold];
      R := Rect(Cx - 24, Cy - 22, Cx + 24, Cy + 22);
      DrawText(Bmp.Canvas.Handle, '!', 1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

      Bmp.Canvas.Font.Size := 9;
      Bmp.Canvas.Font.Color := RGB(248, 113, 113);
      R := Rect(12, Cy + 30, W - 12, H - 10);
      DrawText(Bmp.Canvas.Handle, 'ARQUIVO INDISPON'#205'VEL / NA NUVEM', -1, R, DT_CENTER or DT_SINGLELINE);
    end;

    AImage.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TFormMaterias.AtualizarPreviewItem;
var
  Tipo, Caminho, Titulo, MsgErro: string;
  Valido: Boolean;
  DurShell, IdxCache, VelPct: Integer;
  Thumb: TBitmap;
begin
  PararPlayerPreview;

  if (dmDados = nil) or (not dmDados.qrMaterias.Active) or dmDados.qrMaterias.IsEmpty then
  begin
    FRecNoPreviewAtivo := 0;
    FTipoPreviewAtivo := '';
    FCaminhoPreviewAtivo := '';
    FTituloPreviewAtivo := '';
    lblHeaderPreview.Caption := 'PREVIEW '#149' (Vazio)';
    lblPreviewTag.Caption := 'SEM SINAL';
    lblInfoItem.Caption := '(Nenhuma mat'#233'ria cadastrada)';
    lblTimePreview.Caption := '00:00:00 / 00:00:00 / 00:00:00';
    FPosSegPreview := 0;
    FDurSegPreview := 0;
    FMarkInPreview := 0;
    FMarkOutPreview := 0;
    FRatePreview := 1.0;
    FEstaTocandoPreview := False;
    DesenharCardMonitor(imgPreview, 'NENHUMA MAT'#201'RIA SELECIONADA', '', True, False);
    pbScrubPreview.Invalidate;
    InvalidarDeckAtivo;
    Exit;
  end;

  Tipo    := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
  Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
  Titulo  := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);

  FTipoPreviewAtivo := Tipo;
  FCaminhoPreviewAtivo := Caminho;
  FTituloPreviewAtivo := Titulo;
  FRecNoPreviewAtivo := dmDados.qrMaterias.RecNo;

  FMarkInPreview := 0;
  FMarkOutPreview := 0;
  VelPct := 100;
  IdxCache := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
  if IdxCache >= 0 then
  begin
    FMarkInPreview := FListaCache[IdxCache].MarkInSeg;
    FMarkOutPreview := FListaCache[IdxCache].MarkOutSeg;
    VelPct := FListaCache[IdxCache].VelocidadePct;
  end
  else
  begin
    if (dmDados.qrMaterias.FindField('MARK_IN_SEG') <> nil) and
       (not dmDados.qrMaterias.FieldByName('MARK_IN_SEG').IsNull) then
      FMarkInPreview := dmDados.qrMaterias.FieldByName('MARK_IN_SEG').AsInteger;
    if (dmDados.qrMaterias.FindField('MARK_OUT_SEG') <> nil) and
       (not dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').IsNull) then
      FMarkOutPreview := dmDados.qrMaterias.FieldByName('MARK_OUT_SEG').AsInteger;
    if (dmDados.qrMaterias.FindField('VELOCIDADE') <> nil) and
       (not dmDados.qrMaterias.FieldByName('VELOCIDADE').IsNull) and
       (dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger > 0) then
      VelPct := dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger;
  end;
  if VelPct <= 0 then VelPct := 100;
  FRatePreview := VelPct / 100.0;
  if btnRatePrev <> nil then
    btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);

  lblHeaderPreview.Caption := 'PREVIEW '#149' [' + Tipo + '] ' + Titulo;
  lblPreviewTag.Caption := 'INPUT ' + IntToStr(FRecNoPreviewAtivo);
  lblInfoItem.Caption := Titulo + ' (' + ExtractFileName(Caminho) + ')';

  Valido := ValidarArquivoMidia(Caminho, MsgErro);

  if Tipo = 'IMAGEM' then
  begin
    FPosSegPreview := 0;
    FDurSegPreview := 0;
    FEstaTocandoPreview := False;
    lblTimePreview.Caption := 'IMAGEM EST'#193'TICA';
    if Valido then
    begin
      Thumb := ObterThumbCache(Caminho, 'IMAGEM');
      if Thumb <> nil then
        DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False)
      else
      begin
        try
          imgPreview.Picture.LoadFromFile(Caminho);
        except
          DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);
        end;
      end;
    end
    else
      DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);
  end
  else if (Tipo = 'VIDEO') or (Tipo = 'CAPTURA') or IsLiveSourceSpec(Caminho) then
  begin
    if IsLiveSourceSpec(Caminho) or (Tipo = 'CAPTURA') then
    begin
      FDurSegPreview := 0;
      FPosSegPreview := 0;
      FEstaTocandoPreview := False;
      lblTimePreview.Caption := 'CAPTURA AO VIVO';
      if SameText(Copy(Trim(Caminho), 1, 9), 'CAMERA://') then
      begin
        GarantirContainerPreview;
        imgPreview.Visible := False;
        FPnlPreviewVideo.Visible := True;
        FPnlPreviewVideo.BringToFront;
        if not FDSPlayerPreview.CarregarCameraDirectShow(Caminho, FPnlPreviewVideo.Handle) then
        begin
          FPnlPreviewVideo.Visible := False;
          imgPreview.Visible := True;
          DesenharCardMonitor(imgPreview, Titulo, Caminho, Valido, False);
        end;
      end
      else
        DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
    end
    else
    begin
      FDurSegPreview := 0;
      if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and
         (dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger > 0) then
        FDurSegPreview := dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger;

      if FDurSegPreview <= 0 then
      begin
        DurShell := ObterDuracaoCache(Caminho);
        if DurShell > 0 then
          FDurSegPreview := DurShell
        else
          FDurSegPreview := 180;
      end;

      if FMarkInPreview > 0 then
        FPosSegPreview := FMarkInPreview
      else
        FPosSegPreview := 0;

      FEstaTocandoPreview := False;
      lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
      DesenharCardMonitor(imgPreview, Titulo, Caminho, Valido, False);
    end;
  end
  else
    DesenharCardMonitor(imgPreview, Titulo, Caminho, False, False);

  pbScrubPreview.Invalidate;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.ExibirItemAtual;
var
  Tipo, Caminho, Titulo, MsgErro: string;
  VolMat, StartSec, IdxCache: Integer;
  UsarTelaoExterno: Boolean;
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
  begin
    ShowMessage('Nenhuma mat'#233'ria selecionada para exibir.');
    Exit;
  end;

  Tipo    := UpperCase(Trim(dmDados.qrMaterias.FieldByName('TIPO').AsString));
  Caminho := Trim(dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString);
  Titulo  := Trim(dmDados.qrMaterias.FieldByName('TITULO').AsString);

  VolMat := 100;
  if dmDados.qrMaterias.FindField('VOLUME') <> nil then
  begin
    if not dmDados.qrMaterias.FieldByName('VOLUME').IsNull then
      VolMat := dmDados.qrMaterias.FieldByName('VOLUME').AsInteger;
  end;

  if not ValidarArquivoMidia(Caminho, MsgErro) then
  begin
    ShowMessage(MsgErro);
    Exit;
  end;

  FRecNoProgramAtivo := dmDados.qrMaterias.RecNo;
  IdxCache := ObterIndiceCachePorRecNo(FRecNoProgramAtivo);
  if IdxCache >= 0 then
  begin
    FMarkInProgram := FListaCache[IdxCache].MarkInSeg;
    FMarkOutProgram := FListaCache[IdxCache].MarkOutSeg;
    FRateProgram := FListaCache[IdxCache].VelocidadePct / 100.0;
  end
  else
  begin
    FMarkInProgram := FMarkInPreview;
    FMarkOutProgram := FMarkOutPreview;
    FRateProgram := FRatePreview;
  end;
  if FRateProgram <= 0 then FRateProgram := 1.0;
  if btnRateProg <> nil then
    btnRateProg.Caption := Format('%.2fx', [FRateProgram]);

  StartSec := Round(FPosSegPreview);
  if (StartSec <= 0) and (FMarkInProgram > 0) then
    StartSec := Round(FMarkInProgram);

  if FPreviewVideoAberto then
  begin
    PararPlayerPreview;
    DesenharCardMonitor(imgPreview, Titulo, Caminho, True, False);
  end;

  PararEspelhoProgramLocal;

  ProjectionManager.AssumirProgram(poMateria, Self, OnProjectionEncerrada, cboMonitores.ItemIndex);
  FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
  FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  FormExibicao.ConfigurarCorteInOut(FMarkInProgram, FMarkOutProgram);
  FormExibicao.DefinirVelocidade(FRateProgram);
  FormExibicao.ConfigurarModoControles('none');

  FTipoProgramAtivo := Tipo;
  FCaminhoProgramAtivo := Caminho;
  FTituloProgramAtivo := Titulo;
  lblHeaderProgram.Caption := 'PROGRAM (AO VIVO) '#149' [' + Tipo + '] ' + Titulo;

  if IdxCache >= 0 then
    AudioMixerEngine.ConfigurarMidiaAtual(BusDestinoParaMask(FListaCache[IdxCache].BusDestino),
      FListaCache[IdxCache].AfvAtivo, FListaCache[IdxCache].GanhoDb)
  else
    AudioMixerEngine.ConfigurarMidiaAtual(VMIX_BUS_BIT_MASTER, True, 0.0);

  UsarTelaoExterno := (cboMonitores.ItemIndex > 0) and (Screen.MonitorCount > 1);

  if (Tipo = 'CAPTURA') or IsLiveSourceSpec(Caminho) then
  begin
    FormExibicao.DesativarMultiViewTelao;
    if UsarTelaoExterno then
    begin
      pnlProgramVideo.Visible := False;
      imgProgram.Visible := True;
      DesenharCardMonitor(imgProgram, Titulo, Caminho, True, True);
      FormExibicao.ExibirCapturaLive(Caminho);
      lblInfoProgram.Caption := 'AO VIVO CAPTURA [TELAO]: ' + Titulo;
    end
    else
    begin
      imgProgram.Visible := False;
      pnlProgramVideo.Visible := True;
      pnlProgramVideo.BringToFront;
      FormExibicao.ExibirCapturaEmPainel(Caminho, pnlProgramVideo);
      lblInfoProgram.Caption := 'AO VIVO CAPTURA [PROGRAM]: ' + Titulo;
    end;
    lblTimeProgram.Caption := 'CAPTURA AO VIVO';
  end
  else if Tipo = 'IMAGEM' then
  begin
    pnlProgramVideo.Visible := False;
    imgProgram.Visible := True;
    DesenharCardMonitor(imgProgram, Titulo, Caminho, True, True);
    if UsarTelaoExterno then
    begin
      FormExibicao.ExibirImagem(Caminho);
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O E PROGRAM: ' + Titulo;
    end
    else
      lblInfoProgram.Caption := 'AO VIVO NO PROGRAM: ' + Titulo;
    lblTimeProgram.Caption := 'IMAGEM NO AR';
  end
  else if Tipo = 'VIDEO' then
  begin
    imgProgram.Visible := False;
    pnlProgramVideo.Visible := True;
    pnlProgramVideo.BringToFront;

    if UsarTelaoExterno then
    begin
      FormExibicao.ExibirVideo(Caminho, StartSec);
      IniciarEspelhoProgramLocal(Caminho, StartSec);
      lblInfoProgram.Caption := 'AO VIVO GPU [' + FormExibicao.NomeEngineAtiva + ']: ' + Titulo;
    end
    else
    begin
      FormExibicao.ExibirVideoEmPainel(Caminho, pnlProgramVideo, StartSec);
      lblInfoProgram.Caption := 'AO VIVO GPU [' + FormExibicao.NomeEngineAtiva + ']: ' + Titulo;
    end;

    FormExibicao.DefinirVolume(VolMat);
    tbVolumeVideo.Position := VolMat;
    btnPlayPauseVideo.Caption := '|| Pausar';
  end
  else
    ShowMessage('Tipo de mat'#233'ria n'#227'o reconhecido: ' + Tipo);

  pbScrubProgram.Invalidate;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnFullscreenTelaoClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  FormExibicao.ConfigurarPlayerEngine(cboPlayer.ItemIndex);
  FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  FormExibicao.ConfigurarCorteInOut(FMarkInProgram, FMarkOutProgram);
  FormExibicao.DefinirVelocidade(FRateProgram);
  FormExibicao.ConfigurarModoControles('none');

  if FormExibicao.Visible then
  begin
    PararEspelhoProgramLocal;
    if FormExibicao.VideoAberto then
    begin
      imgProgram.Visible := False;
      pnlProgramVideo.Visible := True;
      FormExibicao.TransferirVideoParaPainel(pnlProgramVideo);
      lblInfoProgram.Caption := 'AO VIVO NO PROGRAM: [V'#205'DEO] ' + FTituloProgramAtivo;
    end
    else
      FormExibicao.Hide;
  end
  else
  begin
    if (FTipoProgramAtivo = 'VIDEO') and FormExibicao.VideoAberto then
    begin
      FormExibicao.TransferirVideoParaTelao;
      IniciarEspelhoProgramLocal(FCaminhoProgramAtivo, Round(FormExibicao.ObterPosicaoSegundos));
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [V'#205'DEO] ' + FTituloProgramAtivo;
    end
    else if (FTipoProgramAtivo = 'IMAGEM') and (FCaminhoProgramAtivo <> '') then
    begin
      FormExibicao.ExibirImagem(FCaminhoProgramAtivo);
      lblInfoProgram.Caption := 'AO VIVO NO TEL'#195'O: [IMAGEM] ' + FTituloProgramAtivo;
    end
    else
      ExibirItemAtual;
  end;
end;

procedure TFormMaterias.OnProjectionEncerrada(Sender: TObject;
  ANovoDono: TProgramOwner);
begin
  PararEspelhoProgramLocal;
  FTipoProgramAtivo := '';
  FCaminhoProgramAtivo := '';
  FTituloProgramAtivo := '';
  FRecNoProgramAtivo := 0;
  FFTBAtivo := False;
  pnlProgramVideo.Visible := False;
  imgProgram.Visible := True;
  lblHeaderProgram.Caption := 'PROGRAM (AO VIVO) '#149' EM ESPERA';
  lblInfoProgram.Caption := 'Nenhum sinal ativo no Program / Tel'#227'o';
  lblTimeProgram.Caption := '00:00:00 / 00:00:00 / 00:00:00';
  DesenharCardMonitor(imgProgram, 'EM ESPERA (STANDBY)', '', True, True);
  if btnPararLateral <> nil then
  begin
    btnPararLateral.Caption := 'FTB [Blackout]';
    btnPararLateral.ButtonStyle := wbsSecondary;
  end;
  btnPlayPauseVideo.Caption := '> Reproduzir';
  pbScrubProgram.Invalidate;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnFecharExibicaoClick(Sender: TObject);
begin
  if ProjectionManager.EstaNoArComo(poMateria, Self) then
    ProjectionManager.PararProgram(False)
  else
  begin
    PararEspelhoProgramLocal;
    if FormExibicao <> nil then
    begin
      FormExibicao.DesativarTodosOverlays;
      FormExibicao.PararExibicao(True);
      FormExibicao.Hide;
    end;
    OnProjectionEncerrada(Self, poNone);
  end;
end;

{ ============================================================================
  SWITCHER CENTRAL: QUICK PLAY, CUT, FADE/WIPE GPU, T-BAR E FTB
  ============================================================================ }

procedure TFormMaterias.btnExibirClick(Sender: TObject);
begin
  btnFadeClick(Sender);
end;

procedure TFormMaterias.btnCutClick(Sender: TObject);
begin
  ExibirItemAtual;
end;

procedure TFormMaterias.IniciarFadeAudioAsync(AVolInicio, AVolAlvo, ADuracaoMs: Integer);
begin
  if FormExibicao = nil then Exit;
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := False;
  FAudioFadeAtivo := False;

  if ADuracaoMs <= 0 then
  begin
    FormExibicao.DefinirVolume(AVolAlvo);
    Exit;
  end;

  FAudioFadeInicioVol := AVolInicio;
  FAudioFadeAlvoVol := AVolAlvo;
  FAudioFadeDuracaoMs := ADuracaoMs;
  FAudioFadeInicioTick := GetTickCount;
  FAudioFadeAtivo := True;
  FormExibicao.DefinirVolume(AVolInicio);
  if FTmrAudioFade <> nil then
    FTmrAudioFade.Enabled := True;
end;

procedure TFormMaterias.OnTimerAudioFade(Sender: TObject);
var
  Elapsed: Cardinal;
  Frac: Double;
  VolAtual: Integer;
begin
  if (not FAudioFadeAtivo) or (FormExibicao = nil) or (not FormExibicao.VideoAberto) then
  begin
    if FTmrAudioFade <> nil then
      FTmrAudioFade.Enabled := False;
    FAudioFadeAtivo := False;
    Exit;
  end;

  Elapsed := GetTickCount - FAudioFadeInicioTick;
  if (FAudioFadeDuracaoMs <= 0) or (Integer(Elapsed) >= FAudioFadeDuracaoMs) then
  begin
    if FTmrAudioFade <> nil then
      FTmrAudioFade.Enabled := False;
    FAudioFadeAtivo := False;
    FormExibicao.DefinirVolume(FAudioFadeAlvoVol);
    Exit;
  end;

  Frac := Elapsed / FAudioFadeDuracaoMs;
  if Frac < 0 then Frac := 0 else if Frac > 1 then Frac := 1;
  VolAtual := Round(FAudioFadeInicioVol + (FAudioFadeAlvoVol - FAudioFadeInicioVol) * Frac);
  FormExibicao.DefinirVolume(VolAtual);
end;

procedure TFormMaterias.btnFadeClick(Sender: TObject);
var
  FadeDuration, TargetVol: Integer;
  TinhaCenaAtiva: Boolean;
begin
  FadeDuration := StrToIntDef(edtFadeMs.Text, 500);
  if FadeDuration < 80 then FadeDuration := 80;

  TinhaCenaAtiva := (FormExibicao <> nil) and (FTituloProgramAtivo <> '');

  if TinhaCenaAtiva then
    FormExibicao.CapturarCenaParaTransicao;

  ExibirItemAtual;

  if TinhaCenaAtiva and (FormExibicao <> nil) then
    FormExibicao.ExecutarTransicaoSuave(FTransitionStyle, FadeDuration);

  if chkFadeAudio.Checked and (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    TargetVol := tbVolumeVideo.Position;
    IniciarFadeAudioAsync(0, TargetVol, FadeDuration);
  end;
end;

procedure TFormMaterias.btnFTBClick(Sender: TObject);
var
  FtbDuration: Integer;
begin
  FFTBAtivo := not FFTBAtivo;
  FtbDuration := StrToIntDef(edtFtbMs.Text, 800);

  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  if FFTBAtivo then
  begin
    btnPararLateral.Caption := 'FTB ATIVO';
    btnPararLateral.ButtonStyle := wbsDanger;

    if FormExibicao.VideoAberto then
    begin
      FFadeOldVol := tbVolumeVideo.Position;
      IniciarFadeAudioAsync(FFadeOldVol, 0, FtbDuration);
    end;
    FormExibicao.ExecutarFadeToBlack(True, FtbDuration);
  end
  else
  begin
    btnPararLateral.Caption := 'FTB [Blackout]';
    btnPararLateral.ButtonStyle := wbsSecondary;

    FormExibicao.ExecutarFadeToBlack(False, FtbDuration);
    if FormExibicao.VideoAberto and (FFadeOldVol > 0) then
      IniciarFadeAudioAsync(0, FFadeOldVol, FtbDuration);
  end;
end;

procedure TFormMaterias.tbTBarChange(Sender: TObject);
var
  PosPercent: Integer;
begin
  PosPercent := tbTBar.Position;
  lblTBarTitulo.Caption := Format('T-BAR [%d%%]', [PosPercent]);

  if FormExibicao <> nil then
  begin
    if (PosPercent > 0) and (not FTBarCapturado) and (FTituloProgramAtivo <> '') then
    begin
      FormExibicao.CapturarCenaParaTransicao;
      FTBarCapturado := True;
    end;

    if FTBarCapturado then
      FormExibicao.AplicarTransicaoTBar(PosPercent, FTransitionStyle);

    if FormExibicao.VideoAberto then
      FormExibicao.DefinirVolume(Round(tbVolumeVideo.Position * ((100 - PosPercent) / 100.0)));
  end;

  if PosPercent >= 95 then
  begin
    FTBarCapturado := False;
    tbTBar.Position := 0;
    lblTBarTitulo.Caption := 'T-BAR [0%]';
    if FormExibicao <> nil then
      FormExibicao.AplicarTransicaoTBar(100, FTransitionStyle);
    ExibirItemAtual;
  end
  else if PosPercent = 0 then
    FTBarCapturado := False;
end;

procedure TFormMaterias.edtTransicaoExit(Sender: TObject);
begin
end;

procedure TFormMaterias.edtTransicaoKeyPress(Sender: TObject; var Key: Char);
begin
  if not (Key in ['0'..'9', #8]) then
    Key := #0;
end;

procedure TFormMaterias.chkLoopVideoClick(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.ConfigurarLoop(chkLoopVideo.Checked);
  if FDSPlayerProgramMirror <> nil then
    FDSPlayerProgramMirror.Loop := chkLoopVideo.Checked;
  InvalidarDeckAtivo;
end;

{ ============================================================================
  GERENCIAMENTO DE ENTRADAS (ADD IMAGEM, ADD VIDEO, REMOVER, LIMPAR)
  ============================================================================ }

procedure TFormMaterias.btnAddImagemClick(Sender: TObject);
var
  Titulo, Caminho: string;
  Ordem: Integer;
begin
  if dlgOpenImagem.Execute then
  begin
    Caminho := dlgOpenImagem.FileName;
    Titulo  := ChangeFileExt(ExtractFileName(Caminho), '');
    Ordem   := dmDados.qrMaterias.RecordCount + 1;

    dmDados.qrMaterias.Insert;
    if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
      dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
    dmDados.qrMaterias.FieldByName('TITULO').AsString := Titulo;
    dmDados.qrMaterias.FieldByName('TIPO').AsString := 'IMAGEM';
    dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Caminho;
    dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
    dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
    if dmDados.qrMaterias.FindField('VOLUME') <> nil then
      dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
    if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
      dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'N';
    if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
      dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
    dmDados.qrMaterias.Post;
    dmDados.IB_Transaction1.CommitRetaining;

    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.btnAddVideoClick(Sender: TObject);
var
  Titulo, Caminho, MsgErro: string;
  Ordem, DurSeg: Integer;
begin
  if dlgOpenVideo.Execute then
  begin
    Caminho := dlgOpenVideo.FileName;
    Titulo  := ChangeFileExt(ExtractFileName(Caminho), '');
    Ordem   := dmDados.qrMaterias.RecordCount + 1;

    if not ValidarArquivoMidia(Caminho, MsgErro) then
    begin
      if MessageDlg(MsgErro + #13#10#13#10 +
                    'Deseja adicionar o v'#237'deo '#224' lista mesmo assim para quando for baixado?',
                    mtWarning, [mbYes, mbNo], 0) <> mrYes then
        Exit;
    end;

    dmDados.qrMaterias.Insert;
    if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
      dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
    DurSeg := ObterDuracaoCachePorID(dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger, Caminho);
    dmDados.qrMaterias.FieldByName('TITULO').AsString := Titulo;
    dmDados.qrMaterias.FieldByName('TIPO').AsString := 'VIDEO';
    dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Caminho;
    dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
    dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
    if dmDados.qrMaterias.FindField('VOLUME') <> nil then
      dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
    if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
      dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
    if (dmDados.qrMaterias.FindField('DURACAO_SEG') <> nil) and (DurSeg > 0) then
      dmDados.qrMaterias.FieldByName('DURACAO_SEG').AsInteger := DurSeg;
    if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
      dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
    dmDados.qrMaterias.Post;
    dmDados.IB_Transaction1.CommitRetaining;

    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.btnRemoverClick(Sender: TObject);
var
  ID: Integer;
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
    Exit;

  if MessageDlg('Deseja remover a mat'#233'ria "' + dmDados.qrMaterias.FieldByName('TITULO').AsString + '" da lista?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    ID := dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger;
    try
      dmDados.qrMaterias.Delete;
    except
      dmDados.ExecutarComandoSQL('DELETE FROM MATERIAS WHERE ID_MATERIA = ' + IntToStr(ID));
      dmDados.qrMaterias.Close;
      dmDados.qrMaterias.Open;
    end;
    dmDados.IB_Transaction1.CommitRetaining;
    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.btnLimparTodosClick(Sender: TObject);
begin
  if not dmDados.qrMaterias.Active or dmDados.qrMaterias.IsEmpty then
    Exit;

  if MessageDlg('Tem certeza que deseja limpar TODAS as mat'#233'rias da lista?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    dmDados.ExecutarComandoSQL('DELETE FROM MATERIAS');
    dmDados.IB_Transaction1.CommitRetaining;
    dmDados.qrMaterias.Close;
    dmDados.qrMaterias.Open;
    SincronizarCacheMaterias;
    AtualizarPreviewItem;
  end;
end;

procedure TFormMaterias.grdMateriasDblClick(Sender: TObject);
begin
  ExibirItemAtual;
end;

procedure TFormMaterias.grdMateriasKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    ExibirItemAtual;
  end;
end;

{ ============================================================================
  CONTROLES DE TRANSPORTE DO PREVIEW (COM MARK IN / MARK OUT VISUAL)
  ============================================================================ }

procedure TFormMaterias.btnPlayPrevClick(Sender: TObject);
begin
  if FTipoPreviewAtivo = 'VIDEO' then
  begin
    if not FPreviewVideoAberto then
      IniciarPlayerPreview(FCaminhoPreviewAtivo, Round(FPosSegPreview))
    else
      PausarOuContinuarPreview;
  end;
end;

procedure TFormMaterias.btnStopPrevClick(Sender: TObject);
begin
  PararPlayerPreview;
  if FMarkInPreview > 0 then
    FPosSegPreview := FMarkInPreview
  else
    FPosSegPreview := 0;
  if FTipoPreviewAtivo = 'VIDEO' then
  begin
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    DesenharCardMonitor(imgPreview, FTituloPreviewAtivo, FCaminhoPreviewAtivo, True, False);
  end;
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnReinicPrevClick(Sender: TObject);
begin
  if FMarkInPreview > 0 then
    DefinirPosicaoPreview(FMarkInPreview)
  else
    DefinirPosicaoPreview(0);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnPrevRew5Click(Sender: TObject);
begin
  DefinirPosicaoPreview(FPosSegPreview - 5);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.btnPrevFwd5Click(Sender: TObject);
begin
  DefinirPosicaoPreview(FPosSegPreview + 5);
  lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
  pbScrubPreview.Invalidate;
end;

procedure TFormMaterias.pbScrubPreviewPaint(Sender: TObject);
var
  C: TCanvas;
  R, ProgR: TRect;
  Pct: Double;
  ThumbX, InX, OutX: Integer;
begin
  C := pbScrubPreview.Canvas;
  R := pbScrubPreview.ClientRect;

  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(R);

  DrawSmoothRoundRect(C, Rect(0, 3, R.Right, R.Bottom - 3), 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);

  if (FDurSegPreview > 0) and ((FMarkInPreview > 0) or (FMarkOutPreview > 0)) then
  begin
    InX := 0;
    OutX := R.Right;
    if FMarkInPreview > 0 then
      InX := Round((FMarkInPreview / FDurSegPreview) * R.Right);
    if (FMarkOutPreview > 0) and (FMarkOutPreview <= FDurSegPreview) then
      OutX := Round((FMarkOutPreview / FDurSegPreview) * R.Right);
    if OutX > InX then
      DrawSmoothRoundRect(C, Rect(InX, 2, OutX, R.Bottom - 2), 3, RGB(14, 116, 144), RGB(56, 189, 248), 1);
  end;

  Pct := 0;
  if FDurSegPreview > 0 then
    Pct := FPosSegPreview / FDurSegPreview;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;

  ThumbX := Round(Pct * (R.Right - 12)) + 6;
  if Pct > 0 then
  begin
    ProgR := Rect(0, 3, ThumbX, R.Bottom - 3);
    DrawSmoothRoundRect(C, ProgR, 4, RGB(217, 119, 6), clNone, 0);
  end;

  if (FDurSegPreview > 0) and (FMarkInPreview > 0) then
  begin
    InX := Round((FMarkInPreview / FDurSegPreview) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(InX - 1, 0, InX + 2, R.Bottom));
    C.FillRect(Rect(InX, 0, InX + 5, 2));
    C.FillRect(Rect(InX, R.Bottom - 2, InX + 5, R.Bottom));
  end;
  if (FDurSegPreview > 0) and (FMarkOutPreview > 0) then
  begin
    OutX := Round((FMarkOutPreview / FDurSegPreview) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(OutX - 1, 0, OutX + 2, R.Bottom));
    C.FillRect(Rect(OutX - 4, 0, OutX + 1, 2));
    C.FillRect(Rect(OutX - 4, R.Bottom - 2, OutX + 1, R.Bottom));
  end;

  DrawSmoothRoundRect(C, Rect(ThumbX - 6, 1, ThumbX + 6, R.Bottom - 1), 6, clWhite, RGB(217, 119, 6), 1);
end;

procedure TFormMaterias.pbScrubPreviewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDraggingScrubPrev := True;
    if (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
    begin
      DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
      lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
      pbScrubPreview.Invalidate;
    end;
  end
  else if (Button = mbRight) and (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
  begin
    if ssShift in Shift then
    begin
      FMarkOutPreview := (X / pbScrubPreview.Width) * FDurSegPreview;
      btnMarkOutPrevClick(Self);
    end
    else
    begin
      FPosSegPreview := (X / pbScrubPreview.Width) * FDurSegPreview;
      btnMarkInPrevClick(Self);
    end;
  end;
end;

procedure TFormMaterias.pbScrubPreviewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FDraggingScrubPrev and (FDurSegPreview > 0) and (pbScrubPreview.Width > 0) then
  begin
    DefinirPosicaoPreview((X / pbScrubPreview.Width) * FDurSegPreview);
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end;
end;

procedure TFormMaterias.pbScrubPreviewMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FDraggingScrubPrev := False;
end;

procedure TFormMaterias.tbVolPreviewChange(Sender: TObject);
begin
  DefinirVolumePreview(tbVolPreview.Position);
end;

{ ============================================================================
  CONTROLES DE TRANSPORTE DO PROGRAM (SINCRONIZADOS COM TELAO E ESPELHO GPU)
  ============================================================================ }

procedure TFormMaterias.pbScrubProgramPaint(Sender: TObject);
var
  C: TCanvas;
  R, ProgR: TRect;
  Pct, DurSeg, PosSeg: Double;
  ThumbX, InX, OutX: Integer;
begin
  C := pbScrubProgram.Canvas;
  R := pbScrubProgram.ClientRect;

  C.Brush.Color := RGB(15, 23, 42);
  C.FillRect(R);

  DrawSmoothRoundRect(C, Rect(0, 3, R.Right, R.Bottom - 3), 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);

  DurSeg := 0;
  PosSeg := 0;
  Pct := 0;
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    PosSeg := FormExibicao.ObterPosicaoSegundos;
    if DurSeg > 0 then
      Pct := PosSeg / DurSeg;
  end;
  if Pct < 0 then Pct := 0;
  if Pct > 1 then Pct := 1;

  if (DurSeg > 0) and ((FMarkInProgram > 0) or (FMarkOutProgram > 0)) then
  begin
    InX := 0;
    OutX := R.Right;
    if FMarkInProgram > 0 then
      InX := Round((FMarkInProgram / DurSeg) * R.Right);
    if (FMarkOutProgram > 0) and (FMarkOutProgram <= DurSeg) then
      OutX := Round((FMarkOutProgram / DurSeg) * R.Right);
    if OutX > InX then
      DrawSmoothRoundRect(C, Rect(InX, 2, OutX, R.Bottom - 2), 3, RGB(6, 78, 59), RGB(52, 211, 153), 1);
  end;

  ThumbX := Round(Pct * (R.Right - 12)) + 6;
  if Pct > 0 then
  begin
    ProgR := Rect(0, 3, ThumbX, R.Bottom - 3);
    DrawSmoothRoundRect(C, ProgR, 4, RGB(5, 150, 105), clNone, 0);
  end;

  if (DurSeg > 0) and (FMarkInProgram > 0) then
  begin
    InX := Round((FMarkInProgram / DurSeg) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(InX - 1, 0, InX + 2, R.Bottom));
  end;
  if (DurSeg > 0) and (FMarkOutProgram > 0) then
  begin
    OutX := Round((FMarkOutProgram / DurSeg) * (R.Right - 4)) + 2;
    C.Brush.Color := RGB(56, 189, 248);
    C.FillRect(Rect(OutX - 1, 0, OutX + 2, R.Bottom));
  end;

  DrawSmoothRoundRect(C, Rect(ThumbX - 6, 1, ThumbX + 6, R.Bottom - 1), 6, clWhite, RGB(5, 150, 105), 1);
end;

procedure TFormMaterias.pbScrubProgramMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DurSeg, NovaPos: Double;
begin
  if (Button = mbLeft) and (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FDraggingScrubProg := True;
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    if (DurSeg > 0) and (pbScrubProgram.Width > 0) then
    begin
      NovaPos := (X / pbScrubProgram.Width) * DurSeg;
      FormExibicao.DefinirPosicao(NovaPos);
      ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(NovaPos)));
      pbScrubProgram.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.pbScrubProgramMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  DurSeg, NovaPos: Double;
begin
  if FDraggingScrubProg and (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    DurSeg := FormExibicao.ObterDuracaoSegundos;
    if (DurSeg > 0) and (pbScrubProgram.Width > 0) then
    begin
      NovaPos := (X / pbScrubProgram.Width) * DurSeg;
      FormExibicao.DefinirPosicao(NovaPos);
      ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(NovaPos)));
      pbScrubProgram.Invalidate;
    end;
  end;
end;

procedure TFormMaterias.pbScrubProgramMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FDraggingScrubProg := False;
end;

procedure TFormMaterias.btnPlayPauseVideoClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    if FormExibicao.EstaReproduzindo then
    begin
      FormExibicao.PausarVideo;
      ComandoEspelhoProgramLocal('pause');
      btnPlayPauseVideo.Caption := '> Reproduzir';
    end
    else
    begin
      FormExibicao.ContinuarVideo;
      ComandoEspelhoProgramLocal('pause');
      btnPlayPauseVideo.Caption := '|| Pausar';
    end;
    pbScrubProgram.Invalidate;
  end
  else
    ExibirItemAtual;
end;

procedure TFormMaterias.btnStopVideoClick(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.PararVideo;
    ComandoEspelhoProgramLocal('seek 0');
    ComandoEspelhoProgramLocal('pause');
    btnPlayPauseVideo.Caption := '> Reproduzir';
    lblTimeProgram.Caption := '00:00:00 / ' + FormExibicao.ObterDuracaoTexto + ' / 00:00:00';
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnReinicProgClick(Sender: TObject);
var
  InitPos: Double;
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    if FMarkInProgram > 0 then
      InitPos := FMarkInProgram
    else
      InitPos := 0;
    FormExibicao.DefinirPosicao(InitPos);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(InitPos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnRetroceder10Click(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarPosicao(-10);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(FormExibicao.ObterPosicaoSegundos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.btnAvancar10Click(Sender: TObject);
begin
  if (FormExibicao <> nil) and FormExibicao.VideoAberto then
  begin
    FormExibicao.AvancarPosicao(10);
    ComandoEspelhoProgramLocal('seek ' + IntToStr(Round(FormExibicao.ObterPosicaoSegundos)));
    pbScrubProgram.Invalidate;
  end;
end;

procedure TFormMaterias.tbVolumeVideoChange(Sender: TObject);
begin
  if FormExibicao <> nil then
    FormExibicao.DefinirVolume(tbVolumeVideo.Position);
end;

procedure TFormMaterias.btnMudoVideoClick(Sender: TObject);
begin
  if FormExibicao <> nil then
  begin
    FormExibicao.AlternarMudo;
    if FormExibicao.EstaMudo then
      btnMudoVideo.Caption := 'Mudo'
    else
      btnMudoVideo.Caption := 'Som';
  end;
end;

procedure TFormMaterias.tbPosicaoVideoChange(Sender: TObject);
begin
end;

{ ============================================================================
  DECK MULTIFUNCAO (CARDS DE ENTRADAS, PLAYLIST VMIX, MIXER DE AUDIO, GRADE)
  ============================================================================ }

procedure TFormMaterias.SetViewMode(AMode: TDeckViewMode);
begin
  FViewMode := AMode;
  pnlCardsDeck.Visible := (AMode = dvmCards);
  if pnlPlaylistDeck <> nil then
    pnlPlaylistDeck.Visible := (AMode = dvmPlaylist);
  pnlMixerDeck.Visible := (AMode = dvmMixer);
  pnlGradeDeck.Visible := (AMode = dvmGrade);

  btnAbaInputs.ButtonStyle := wbsSecondary;
  if btnAbaPlaylist <> nil then
    btnAbaPlaylist.ButtonStyle := wbsAmber;
  btnAbaMixer.ButtonStyle := wbsSecondary;
  btnAbaGrade.ButtonStyle := wbsSecondary;

  case AMode of
    dvmCards:
      begin
        btnAbaInputs.ButtonStyle := wbsPrimary;
        pbCards.Invalidate;
      end;
    dvmPlaylist:
      begin
        if btnAbaPlaylist <> nil then
          btnAbaPlaylist.ButtonStyle := wbsPrimary;
        if pbPlaylist <> nil then
          pbPlaylist.Invalidate;
      end;
    dvmMixer:
      begin
        btnAbaMixer.ButtonStyle := wbsPrimary;
        pbAudioMixer.Invalidate;
      end;
    dvmGrade:
      begin
        btnAbaGrade.ButtonStyle := wbsPrimary;
        grdMaterias.Invalidate;
      end;
  end;
end;

procedure TFormMaterias.btnAbaInputsClick(Sender: TObject);
begin
  SetViewMode(dvmCards);
end;

procedure TFormMaterias.btnAbaPlaylistClick(Sender: TObject);
begin
  SetViewMode(dvmPlaylist);
end;

procedure TFormMaterias.btnAbaMixerClick(Sender: TObject);
begin
  SetViewMode(dvmMixer);
end;

procedure TFormMaterias.btnAbaGradeClick(Sender: TObject);
begin
  SetViewMode(dvmGrade);
end;

procedure TFormMaterias.pbCardsPaint(Sender: TObject);
var
  C: TCanvas;
  R, CardR, ThumbR, BtnR, TempR: TRect;
  I, Ch, CardW, CardH, Gap, CurX, CurY, OvlX: Integer;
  Titulo, Tipo, BadgeStr, RateStr: string;
  IsPreview, IsProgram, OvlAtivo, AutoItem: Boolean;
  BorderCol, BadgeCol, OvlBg, OvlBorder: TColor;
begin
  C := pbCards.Canvas;
  R := pbCards.ClientRect;

  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  if Length(FListaCache) = 0 then
  begin
    C.Font.Name := 'Inter';
    C.Font.Size := 10;
    C.Font.Color := RGB(100, 116, 139);
    C.Brush.Style := bsClear;
    TempR := R;
    DrawText(C.Handle, 'NENHUMA ENTRADA CADASTRADA. CLIQUE EM "+ IMAGEM" OU "+ V'#205'DEO" ACIMA.',
      -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    Exit;
  end;

  CardW := 224;
  CardH := 152;
  Gap := 12;
  CurX := 12;
  CurY := 10;

  for I := 0 to High(FListaCache) do
  begin
    Titulo := FListaCache[I].Titulo;
    Tipo := FListaCache[I].Tipo;

    IsProgram := (FTituloProgramAtivo <> '') and (FTituloProgramAtivo = Titulo);
    IsPreview := (FRecNoPreviewAtivo = FListaCache[I].RecNo);
    AutoItem  := FListaCache[I].AutoNext or FAutoNextAtivo;

    CardR := Rect(CurX, CurY, CurX + CardW, CurY + CardH);

    if IsProgram then
    begin
      BorderCol := RGB(5, 150, 105);
      BadgeCol  := RGB(5, 150, 105);
    end
    else if IsPreview then
    begin
      BorderCol := RGB(217, 119, 6);
      BadgeCol  := RGB(217, 119, 6);
    end
    else
    begin
      BorderCol := RGB(39, 51, 74);
      BadgeCol  := RGB(30, 41, 59);
    end;

    DrawSmoothRoundRect(C, CardR, 8, RGB(15, 23, 42), BorderCol, 2);

    DrawSmoothRoundRect(C, Rect(CardR.Left + 2, CardR.Top + 2, CardR.Right - 2, CardR.Top + 22),
      6, BadgeCol, clNone, 0);

    C.Font.Name := 'Inter';
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    TempR := Rect(CardR.Left + 6, CardR.Top + 4, CardR.Right - 48, CardR.Top + 20);
    DrawText(C.Handle, PChar(Format('%d '#149' %s', [I + 1, Titulo])), -1,
      TempR, DT_LEFT or DT_SINGLELINE or DT_END_ELLIPSIS);

    TempR := Rect(CardR.Right - 44, CardR.Top + 4, CardR.Right - 6, CardR.Top + 20);
    if IsProgram then
      DrawText(C.Handle, 'LIVE', -1, TempR, DT_RIGHT or DT_SINGLELINE)
    else if IsPreview then
      DrawText(C.Handle, 'PRV', -1, TempR, DT_RIGHT or DT_SINGLELINE);

    { Thumbnail Box }
    ThumbR := Rect(CardR.Left + 8, CardR.Top + 26, CardR.Right - 8, CardR.Bottom - 50);
    DrawSmoothRoundRect(C, ThumbR, 4, RGB(10, 15, 28), RGB(30, 41, 59), 1);

    if (FListaCache[I].ThumbBmp <> nil) and (FListaCache[I].ThumbBmp.Width > 0) then
    begin
      DesenharBitmapProporcional(C, Rect(ThumbR.Left + 2, ThumbR.Top + 2, ThumbR.Right - 2, ThumbR.Bottom - 2),
        FListaCache[I].ThumbBmp);

      TempR := Rect(ThumbR.Right - 58, ThumbR.Bottom - 16, ThumbR.Right - 3, ThumbR.Bottom - 2);
      DrawSmoothRoundRect(C, TempR, 3, RGB(15, 23, 42), RGB(51, 65, 85), 1);
      C.Font.Size := 7;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(248, 250, 252);
      C.Brush.Style := bsClear;
      if Tipo = 'VIDEO' then
        DrawText(C.Handle, PChar(FormatarTempoSegundos(FListaCache[I].DuracaoSeg)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
      else
        DrawText(C.Handle, 'IMAGEM', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end
    else
    begin
      C.Font.Size := 8;
      C.Font.Style := [fsBold];
      C.Font.Color := RGB(100, 116, 139);
      TempR := ThumbR;
      if Tipo = 'VIDEO' then
        DrawText(C.Handle, PChar('[ V'#205'DEO GPU '#149' ' + FormatarTempoCurto(FListaCache[I].DuracaoSeg) + ' ]'), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
      else
        DrawText(C.Handle, '[ IMAGEM ]', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    { Badge de Mark In/Out no canto inferior esquerdo da miniatura }
    if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
    begin
      BadgeStr := Format('IN:%s OUT:%s', [
        FormatarTempoCurto(FListaCache[I].MarkInSeg),
        FormatarTempoCurto(FListaCache[I].MarkOutSeg)
      ]);
      TempR := Rect(ThumbR.Left + 3, ThumbR.Bottom - 16, ThumbR.Left + 104, ThumbR.Bottom - 2);
      DrawSmoothRoundRect(C, TempR, 3, RGB(14, 116, 144), RGB(56, 189, 248), 1);
      C.Font.Size := 7;
      C.Font.Style := [fsBold];
      C.Font.Color := clWhite;
      C.Brush.Style := bsClear;
      DrawText(C.Handle, PChar(BadgeStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    { LINHA 1 DE BOTOES DO CARD: [Quick] [Cut] [Velocidade] [Auto-Play] }
    BtnR := Rect(CardR.Left + 6, CardR.Bottom - 46, CardR.Left + 58, CardR.Bottom - 27);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(5, 150, 105), clNone, 0);
    C.Font.Size := 7;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    TempR := BtnR;
    DrawText(C.Handle, 'Quick', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    BtnR := Rect(CardR.Left + 61, CardR.Bottom - 46, CardR.Left + 101, CardR.Bottom - 27);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'Cut', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    RateStr := Format('%.2fx', [FListaCache[I].VelocidadePct / 100.0]);
    BtnR := Rect(CardR.Left + 104, CardR.Bottom - 46, CardR.Left + 154, CardR.Bottom - 27);
    if FListaCache[I].VelocidadePct <> 100 then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(217, 119, 6), RGB(245, 158, 11), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, PChar(RateStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    BtnR := Rect(CardR.Left + 157, CardR.Bottom - 46, CardR.Right - 6, CardR.Bottom - 27);
    if AutoItem then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    if AutoItem then
      DrawText(C.Handle, 'Auto:ON', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, 'Auto', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    { LINHA 2 DE BOTOES DO CARD: Canais de Overlay [OVL 1] [OVL 2] [OVL 3] [OVL 4] }
    for Ch := 1 to 4 do
    begin
      OvlX := CardR.Left + 6 + ((Ch - 1) * 54);
      BtnR := Rect(OvlX, CardR.Bottom - 24, OvlX + 50, CardR.Bottom - 5);

      OvlAtivo := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Ch) and
                  SameText(FormExibicao.TituloOverlayCanal(Ch), Titulo);
      if OvlAtivo then
      begin
        OvlBg := RGB(37, 99, 235);
        OvlBorder := RGB(96, 165, 250);
      end
      else
      begin
        OvlBg := RGB(23, 33, 53);
        OvlBorder := RGB(51, 65, 85);
      end;

      DrawSmoothRoundRect(C, BtnR, 4, OvlBg, OvlBorder, 1);
      TempR := BtnR;
      DrawText(C.Handle, PChar('OVL ' + IntToStr(Ch)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;

    Inc(CurX, CardW + Gap);
    if CurX + CardW > R.Right - 10 then
    begin
      CurX := 12;
      Inc(CurY, CardH + Gap);
    end;
  end;
end;

function ResolverTipoOverlay(const AItem: TMateriaCardItem): string;
begin
  Result := AItem.Tipo;
  if (AItem.FonteSubTipo = 'CAMERA') or
     (AItem.FonteSubTipo = 'TELA') or
     (AItem.FonteSubTipo = 'JANELA') then
    Result := AItem.FonteSubTipo;
end;

procedure TFormMaterias.pbCardsMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  CardW, CardH, Gap, CurX, CurY, I, Ch, OvlX, TargetRec, NewVelPct: Integer;
  R, CardR, BtnQuickR, BtnCutR, BtnRateR, BtnAutoR, BtnOvlR: TRect;
  NovaVel: Double;
  NovoAuto: Boolean;
begin
  if Length(FListaCache) = 0 then Exit;

  CardW := 224;
  CardH := 152;
  Gap := 12;
  CurX := 12;
  CurY := 10;
  R := pbCards.ClientRect;

  for I := 0 to High(FListaCache) do
  begin
    TargetRec := FListaCache[I].RecNo;
    CardR := Rect(CurX, CurY, CurX + CardW, CurY + CardH);
    if PtInRect(CardR, Point(X, Y)) then
    begin
      { 1. Canais de Overlay [OVL 1..4] }
      for Ch := 1 to 4 do
      begin
        OvlX := CardR.Left + 6 + ((Ch - 1) * 54);
        BtnOvlR := Rect(OvlX, CardR.Bottom - 24, OvlX + 50, CardR.Bottom - 5);
        if PtInRect(BtnOvlR, Point(X, Y)) then
        begin
          if FormExibicao = nil then
            Application.CreateForm(TFormExibicao, FormExibicao);
          if ProjectionManager.ProgramOwner = poNone then
            FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
          FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[I].ChromaAtivo,
            FListaCache[I].ChromaCor, FListaCache[I].ChromaTol);
          FormExibicao.AlternarOverlayCanal(Ch, FListaCache[I].Titulo,
            ResolverTipoOverlay(FListaCache[I]), FListaCache[I].Caminho);
          pbCards.Invalidate;
          Exit;
        end;
      end;

      { 2. Botao de Velocidade no Card [1.00x] }
      BtnRateR := Rect(CardR.Left + 104, CardR.Bottom - 46, CardR.Left + 154, CardR.Bottom - 27);
      if PtInRect(BtnRateR, Point(X, Y)) then
      begin
        NovaVel := ProximaVelocidadeVMix(FListaCache[I].VelocidadePct / 100.0);
        NewVelPct := Round(NovaVel * 100);
        SalvarParametrosVMixNoBanco(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, NewVelPct, FListaCache[I].AutoNext);
        if FRecNoPreviewAtivo = TargetRec then
        begin
          FRatePreview := NovaVel;
          if btnRatePrev <> nil then btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
          if (FDSPlayerPreview <> nil) and FDSPlayerPreview.Carregado then
            FDSPlayerPreview.SetRate(FRatePreview);
        end;
        if FRecNoProgramAtivo = TargetRec then
        begin
          FRateProgram := NovaVel;
          if btnRateProg <> nil then btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
          if (FormExibicao <> nil) and FormExibicao.VideoAberto then
            FormExibicao.DefinirVelocidade(FRateProgram);
        end;
        pbCards.Invalidate;
        Exit;
      end;

      { 3. Botao Auto-Play no Card [Auto] }
      BtnAutoR := Rect(CardR.Left + 157, CardR.Bottom - 46, CardR.Right - 6, CardR.Bottom - 27);
      if PtInRect(BtnAutoR, Point(X, Y)) then
      begin
        NovoAuto := not FListaCache[I].AutoNext;
        FAutoNextAtivo := NovoAuto;
        if chkAutoNext <> nil then chkAutoNext.Checked := NovoAuto;
        SalvarParametrosVMixNoBanco(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, FListaCache[I].VelocidadePct, NovoAuto);
        pbCards.Invalidate;
        Exit;
      end;

      if dmDados.qrMaterias.RecNo <> TargetRec then
        dmDados.qrMaterias.RecNo := TargetRec
      else
        AtualizarPreviewItem;

      { 4. Botao Quick Play do Card }
      BtnQuickR := Rect(CardR.Left + 6, CardR.Bottom - 46, CardR.Left + 58, CardR.Bottom - 27);
      if PtInRect(BtnQuickR, Point(X, Y)) then
      begin
        btnFadeClick(Self);
        pbCards.Invalidate;
        Exit;
      end;

      { 5. Botao Cut do Card }
      BtnCutR := Rect(CardR.Left + 61, CardR.Bottom - 46, CardR.Left + 101, CardR.Bottom - 27);
      if PtInRect(BtnCutR, Point(X, Y)) then
      begin
        ExibirItemAtual;
        pbCards.Invalidate;
        Exit;
      end;

      pbCards.Invalidate;
      Exit;
    end;

    Inc(CurX, CardW + Gap);
    if CurX + CardW > R.Right - 10 then
    begin
      CurX := 12;
      Inc(CurY, CardH + Gap);
    end;
  end;
end;

procedure TFormMaterias.pbCardsDblClick(Sender: TObject);
begin
  ExibirItemAtual;
end;

{ ============================================================================
  ABA PLAYLIST VMIX PRO (SEQUENCIA AUTOMATICA, REORDENACAO, CORTE, VELOCIDADE)
  ============================================================================ }

procedure TFormMaterias.pbPlaylistPaint(Sender: TObject);
var
  C: TCanvas;
  R, TopBarR, BtnR, RowR, TempR, ThumbR: TRect;
  I, Ch, RowY, RowH, RightX, OvlX: Integer;
  Titulo, Tipo, InfoStr, CorteStr, RateStr: string;
  IsProgram, IsPreview, AutoItem, OvlAtivo: Boolean;
  RowBg, RowBorder, StatusCol, OvlBg, OvlBorder: TColor;
begin
  C := pbPlaylist.Canvas;
  R := pbPlaylist.ClientRect;

  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  { 1. Barra de Controle Master da PlayList vMix (Topo) }
  TopBarR := Rect(12, 8, R.Right - 12, 44);
  DrawSmoothRoundRect(C, TopBarR, 8, RGB(15, 23, 42), RGB(39, 51, 74), 1);

  C.Font.Name := 'Inter';
  C.Font.Size := 8;
  C.Font.Style := [fsBold];
  C.Brush.Style := bsClear;

  { Botao 1: [> INICIAR PLAYLIST] }
  BtnR := Rect(20, 13, 162, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(5, 150, 105), RGB(16, 185, 129), 1);
  C.Font.Color := clWhite;
  TempR := BtnR;
  DrawText(C.Handle, '> INICIAR PLAYLIST', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 2: [<< ANTERIOR] }
  BtnR := Rect(168, 13, 266, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  DrawText(C.Handle, '<< ANTERIOR', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 3: [PROXIMA >>] }
  BtnR := Rect(272, 13, 376, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(37, 99, 235), RGB(59, 130, 246), 1);
  TempR := BtnR;
  DrawText(C.Handle, 'PR'#211'XIMA >>', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 4: [AUTO-PLAY SEQUENCIAL: ON/OFF] }
  BtnR := Rect(384, 13, 566, 39);
  if FAutoNextAtivo then
    DrawSmoothRoundRect(C, BtnR, 5, RGB(14, 116, 144), RGB(56, 189, 248), 1)
  else
    DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  if FAutoNextAtivo then
    DrawText(C.Handle, 'AUTO-PLAY FILA: ATIVO', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, 'AUTO-PLAY FILA: OFF', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 5: [LOOP DA FILA: ON/OFF] }
  BtnR := Rect(572, 13, 712, 39);
  if chkLoopVideo.Checked then
    DrawSmoothRoundRect(C, BtnR, 5, RGB(217, 119, 6), RGB(245, 158, 11), 1)
  else
    DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(51, 65, 85), 1);
  TempR := BtnR;
  if chkLoopVideo.Checked then
    DrawText(C.Handle, 'LOOP FILA: ATIVO', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, 'LOOP FILA: OFF', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 6: [EFEITO TRANSICAO] }
  BtnR := Rect(718, 13, 874, 39);
  DrawSmoothRoundRect(C, BtnR, 5, RGB(30, 41, 59), RGB(96, 165, 250), 1);
  TempR := BtnR;
  DrawText(C.Handle, PChar('TRANSI'#199#195'O: ' + UpperCase(NomeEstiloTransicao(FTransitionStyle))),
    -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  { Botao 7: [LIMPAR OVERLAYS] }
  if R.Right > 1030 then
  begin
    BtnR := Rect(880, 13, Min(R.Right - 20, 1036), 39);
    DrawSmoothRoundRect(C, BtnR, 5, RGB(127, 29, 29), RGB(185, 28, 28), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'LIMPAR OVERLAYS', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;

  if Length(FListaCache) = 0 then
  begin
    C.Font.Size := 10;
    C.Font.Color := RGB(100, 116, 139);
    TempR := Rect(12, 54, R.Right - 12, R.Bottom - 12);
    DrawText(C.Handle, 'PLAYLIST VAZIA. ADICIONE IMAGENS OU V'#205'DEOS PARA MONTAR O ROTEIRO DO CULTO.',
      -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    Exit;
  end;

  { 2. Linhas Interativas da Fila da PlayList }
  RowY := 52;
  RowH := 40;

  for I := 0 to High(FListaCache) do
  begin
    if RowY + RowH > R.Bottom - 4 then Break;

    Titulo := FListaCache[I].Titulo;
    Tipo := FListaCache[I].Tipo;
    IsProgram := (FTituloProgramAtivo <> '') and (FTituloProgramAtivo = Titulo);
    IsPreview := (FRecNoPreviewAtivo = FListaCache[I].RecNo);
    AutoItem  := FListaCache[I].AutoNext or FAutoNextAtivo;

    RowR := Rect(12, RowY, R.Right - 12, RowY + RowH - 4);

    if IsProgram then
    begin
      RowBg := RGB(6, 46, 36);
      RowBorder := RGB(16, 185, 129);
      StatusCol := RGB(5, 150, 105);
    end
    else if IsPreview then
    begin
      RowBg := RGB(45, 28, 12);
      RowBorder := RGB(245, 158, 11);
      StatusCol := RGB(217, 119, 6);
    end
    else
    begin
      RowBg := RGB(15, 23, 42);
      RowBorder := RGB(39, 51, 74);
      StatusCol := RGB(51, 65, 85);
    end;

    DrawSmoothRoundRect(C, RowR, 6, RowBg, RowBorder, 1);

    { Badge #Ordem + Status }
    BtnR := Rect(RowR.Left + 6, RowR.Top + 6, RowR.Left + 92, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, StatusCol, clNone, 0);
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    C.Brush.Style := bsClear;
    TempR := BtnR;
    if IsProgram then
      DrawText(C.Handle, PChar(Format('#%d '#149' NO AR', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else if IsPreview then
      DrawText(C.Handle, PChar(Format('#%d '#149' PREVIEW', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, PChar(Format('#%d '#149' NA FILA', [I + 1])), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    { Miniatura }
    ThumbR := Rect(RowR.Left + 98, RowR.Top + 4, RowR.Left + 148, RowR.Bottom - 4);
    DrawSmoothRoundRect(C, ThumbR, 3, RGB(10, 15, 28), RGB(51, 65, 85), 1);
    if (FListaCache[I].ThumbBmp <> nil) and (FListaCache[I].ThumbBmp.Width > 0) then
      DesenharBitmapProporcional(C, Rect(ThumbR.Left + 1, ThumbR.Top + 1, ThumbR.Right - 1, ThumbR.Bottom - 1),
        FListaCache[I].ThumbBmp);

    { Botoes do lado direito da linha }
    RightX := RowR.Right - 8;

    { Canais de Overlay [OVL 1..4] }
    for Ch := 4 downto 1 do
    begin
      OvlX := RightX - 38;
      BtnR := Rect(OvlX, RowR.Top + 6, RightX, RowR.Bottom - 6);
      OvlAtivo := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(Ch) and
                  SameText(FormExibicao.TituloOverlayCanal(Ch), Titulo);
      if OvlAtivo then
      begin
        OvlBg := RGB(37, 99, 235);
        OvlBorder := RGB(96, 165, 250);
      end
      else
      begin
        OvlBg := RGB(23, 33, 53);
        OvlBorder := RGB(51, 65, 85);
      end;
      DrawSmoothRoundRect(C, BtnR, 4, OvlBg, OvlBorder, 1);
      TempR := BtnR;
      DrawText(C.Handle, PChar('OV' + IntToStr(Ch)), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      RightX := OvlX - 4;
    end;

    { Botao Auto-Next Individual }
    BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if AutoItem then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    if AutoItem then
      DrawText(C.Handle, 'Auto: SIM', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE)
    else
      DrawText(C.Handle, 'Auto: N'#195'O', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Botao Velocidade }
    RateStr := Format('Vel %.2fx', [FListaCache[I].VelocidadePct / 100.0]);
    BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if FListaCache[I].VelocidadePct <> 100 then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(217, 119, 6), RGB(245, 158, 11), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, PChar(RateStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Badge Corte Mark In / Mark Out }
    if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
      CorteStr := Format('[%s .. %s]', [FormatarTempoCurto(FListaCache[I].MarkInSeg), FormatarTempoCurto(FListaCache[I].MarkOutSeg)])
    else
      CorteStr := '[Sem Corte]';
    BtnR := Rect(RightX - 96, RowR.Top + 6, RightX, RowR.Bottom - 6);
    if (FListaCache[I].MarkInSeg > 0) or (FListaCache[I].MarkOutSeg > 0) then
      DrawSmoothRoundRect(C, BtnR, 4, RGB(14, 116, 144), RGB(56, 189, 248), 1)
    else
      DrawSmoothRoundRect(C, BtnR, 4, RGB(23, 33, 53), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, PChar(CorteStr), -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 6;

    { Botoes de Reordenar [Subir] [Descer] e [> Tocar] }
    BtnR := Rect(RightX - 64, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(5, 150, 105), clNone, 0);
    TempR := BtnR;
    DrawText(C.Handle, '> No Ar', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 4;

    BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'Descer', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 4;

    BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    TempR := BtnR;
    DrawText(C.Handle, 'Subir', -1, TempR, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    RightX := BtnR.Left - 8;

    { Titulo e Duracao da Materia na Linha }
    C.Font.Size := 9;
    C.Font.Style := [fsBold];
    C.Font.Color := clWhite;
    if Tipo = 'VIDEO' then
      InfoStr := Format('%s   [%s '#149' %s]', [Titulo, Tipo, FormatarTempoSegundos(FListaCache[I].DuracaoSeg)])
    else
      InfoStr := Format('%s   [IMAGEM FIXA]', [Titulo]);
    TempR := Rect(RowR.Left + 156, RowR.Top + 4, RightX, RowR.Bottom - 4);
    DrawText(C.Handle, PChar(InfoStr), -1, TempR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    Inc(RowY, RowH);
  end;
end;

procedure TFormMaterias.pbPlaylistMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  R, RowR, BtnR: TRect;
  I, Ch, RowY, RowH, RightX, OvlX, TargetRec, NewVelPct: Integer;
  NovaVel: Double;
  NovoAuto: Boolean;
begin
  R := pbPlaylist.ClientRect;

  { 1. Cliques na Barra Superior da PlayList (Y = 8..44) }
  if (Y >= 8) and (Y <= 44) then
  begin
    { [> INICIAR PLAYLIST] }
    if PtInRect(Rect(20, 13, 162, 39), Point(X, Y)) then
    begin
      if Length(FListaCache) = 0 then Exit;
      FAutoNextAtivo := True;
      if chkAutoNext <> nil then chkAutoNext.Checked := True;
      if FRecNoPreviewAtivo <= 0 then
      begin
        dmDados.qrMaterias.RecNo := FListaCache[0].RecNo;
        AtualizarPreviewItem;
      end;
      btnFadeClick(Self);
      pbPlaylist.Invalidate;
      Exit;
    end;

    { [<< ANTERIOR] }
    if PtInRect(Rect(168, 13, 266, 39), Point(X, Y)) then
    begin
      IrParaItemPlaylist(-1);
      Exit;
    end;

    { [PROXIMA >>] }
    if PtInRect(Rect(272, 13, 376, 39), Point(X, Y)) then
    begin
      IrParaItemPlaylist(1);
      Exit;
    end;

    { [AUTO-PLAY FILA] }
    if PtInRect(Rect(384, 13, 566, 39), Point(X, Y)) then
    begin
      FAutoNextAtivo := not FAutoNextAtivo;
      if chkAutoNext <> nil then chkAutoNext.Checked := FAutoNextAtivo;
      chkAutoNextClick(Self);
      Exit;
    end;

    { [LOOP FILA] }
    if PtInRect(Rect(572, 13, 712, 39), Point(X, Y)) then
    begin
      chkLoopVideo.Checked := not chkLoopVideo.Checked;
      chkLoopVideoClick(Self);
      Exit;
    end;

    { [EFEITO TRANSICAO] }
    if PtInRect(Rect(718, 13, 874, 39), Point(X, Y)) then
    begin
      btnTransStyleClick(Self);
      Exit;
    end;

    { [LIMPAR OVERLAYS] }
    if (R.Right > 1030) and PtInRect(Rect(880, 13, Min(R.Right - 20, 1036), 39), Point(X, Y)) then
    begin
      if FormExibicao <> nil then
        FormExibicao.DesativarTodosOverlays;
      pbPlaylist.Invalidate;
      Exit;
    end;

    Exit;
  end;

  { 2. Cliques nas Linhas da Fila }
  if Length(FListaCache) = 0 then Exit;
  RowY := 52;
  RowH := 40;

  for I := 0 to High(FListaCache) do
  begin
    if RowY + RowH > R.Bottom - 4 then Break;
    RowR := Rect(12, RowY, R.Right - 12, RowY + RowH - 4);
    TargetRec := FListaCache[I].RecNo;

    if PtInRect(RowR, Point(X, Y)) then
    begin
      RightX := RowR.Right - 8;

      { Overlays 4..1 }
      for Ch := 4 downto 1 do
      begin
        OvlX := RightX - 38;
        BtnR := Rect(OvlX, RowR.Top + 6, RightX, RowR.Bottom - 6);
        if PtInRect(BtnR, Point(X, Y)) then
        begin
          if FormExibicao = nil then
            Application.CreateForm(TFormExibicao, FormExibicao);
          if ProjectionManager.ProgramOwner = poNone then
            FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
          FormExibicao.ConfigurarChromaOverlay(Ch, FListaCache[I].ChromaAtivo,
            FListaCache[I].ChromaCor, FListaCache[I].ChromaTol);
          FormExibicao.AlternarOverlayCanal(Ch, FListaCache[I].Titulo,
            ResolverTipoOverlay(FListaCache[I]), FListaCache[I].Caminho);
          pbPlaylist.Invalidate;
          Exit;
        end;
        RightX := OvlX - 4;
      end;

      { Botao Auto-Next }
      BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        NovoAuto := not FListaCache[I].AutoNext;
        FAutoNextAtivo := NovoAuto;
        if chkAutoNext <> nil then chkAutoNext.Checked := NovoAuto;
        SalvarParametrosVMixNoBanco(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, FListaCache[I].VelocidadePct, NovoAuto);
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 6;

      { Botao Velocidade }
      BtnR := Rect(RightX - 72, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        NovaVel := ProximaVelocidadeVMix(FListaCache[I].VelocidadePct / 100.0);
        NewVelPct := Round(NovaVel * 100);
        SalvarParametrosVMixNoBanco(TargetRec, FListaCache[I].MarkInSeg,
          FListaCache[I].MarkOutSeg, NewVelPct, FListaCache[I].AutoNext);
        if FRecNoPreviewAtivo = TargetRec then
        begin
          FRatePreview := NovaVel;
          if btnRatePrev <> nil then btnRatePrev.Caption := Format('%.2fx', [FRatePreview]);
        end;
        if FRecNoProgramAtivo = TargetRec then
        begin
          FRateProgram := NovaVel;
          if btnRateProg <> nil then btnRateProg.Caption := Format('%.2fx', [FRateProgram]);
          if (FormExibicao <> nil) and FormExibicao.VideoAberto then
            FormExibicao.DefinirVelocidade(FRateProgram);
        end;
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 6;

      { Badge Corte In/Out (seleciona no Preview) }
      BtnR := Rect(RightX - 96, RowR.Top + 6, RightX, RowR.Bottom - 6);
      RightX := BtnR.Left - 6;

      { Botao [> No Ar] }
      BtnR := Rect(RightX - 64, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        dmDados.qrMaterias.RecNo := TargetRec;
        AtualizarPreviewItem;
        btnFadeClick(Self);
        pbPlaylist.Invalidate;
        Exit;
      end;
      RightX := BtnR.Left - 4;

      { Botao [Descer] }
      BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        MoverItemPlaylist(I, 1);
        Exit;
      end;
      RightX := BtnR.Left - 4;

      { Botao [Subir] }
      BtnR := Rect(RightX - 34, RowR.Top + 6, RightX, RowR.Bottom - 6);
      if PtInRect(BtnR, Point(X, Y)) then
      begin
        MoverItemPlaylist(I, -1);
        Exit;
      end;

      { Clique normal na linha: carrega no Preview }
      if dmDados.qrMaterias.RecNo <> TargetRec then
        dmDados.qrMaterias.RecNo := TargetRec
      else
        AtualizarPreviewItem;
      pbPlaylist.Invalidate;
      Exit;
    end;

    Inc(RowY, RowH);
  end;
end;

procedure TFormMaterias.pbPlaylistDblClick(Sender: TObject);
begin
  btnFadeClick(Self);
end;

{ ============================================================================
  MIXER DE AUDIO MULTICANAL COM VU METERS
  ============================================================================ }

procedure TFormMaterias.pbAudioMixerPaint(Sender: TObject);
var
  C: TCanvas;
  R, StripR, VuR, FaderR, BtnR, TempR: TRect;
  I, StripW, StripH, Gap, CurX: Integer;
  Titulo: string;
  VolVal: Integer;
  VuLevel, FaderPct: Double;
  VuH, VuSegs, S: Integer;
  SegR: TRect;
  SegCol: TColor;
begin
  C := pbAudioMixer.Canvas;
  R := pbAudioMixer.ClientRect;

  C.Brush.Color := RGB(11, 15, 25);
  C.FillRect(R);

  StripW := 115;
  StripH := R.Bottom - 16;
  Gap := 10;
  CurX := 12;

  { 1. CANAL MASTER (TELAO) }
  StripR := Rect(CurX, 8, CurX + StripW, 8 + StripH);
  DrawSmoothRoundRect(C, StripR, 8, RGB(15, 23, 42), RGB(5, 150, 105), 2);

  DrawSmoothRoundRect(C, Rect(StripR.Left + 2, StripR.Top + 2, StripR.Right - 2, StripR.Top + 24),
    6, RGB(5, 150, 105), clNone, 0);

  C.Font.Name := 'Inter';
  C.Font.Size := 9;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  TempR := Rect(StripR.Left, StripR.Top + 5, StripR.Right, StripR.Top + 22);
  DrawText(C.Handle, 'MASTER', -1, TempR, DT_CENTER or DT_SINGLELINE);

  VuR := Rect(StripR.Left + 16, StripR.Top + 32, StripR.Left + 30, StripR.Bottom - 44);
  DrawSmoothRoundRect(C, VuR, 4, RGB(10, 15, 28), RGB(30, 41, 59), 1);

  VuLevel := FVUMaster;
  if VuLevel > 1 then VuLevel := 1;
  VuH := VuR.Bottom - VuR.Top - 4;
  VuSegs := 18;
  for S := 0 to VuSegs - 1 do
  begin
    if (S / VuSegs) <= VuLevel then
    begin
      if S >= 15 then SegCol := RGB(220, 38, 38)
      else if S >= 11 then SegCol := RGB(245, 158, 11)
      else SegCol := RGB(16, 185, 129);

      SegR := Rect(VuR.Left + 2, VuR.Bottom - 2 - Round((S + 1) * (VuH / VuSegs)),
                   VuR.Right - 2, VuR.Bottom - 2 - Round(S * (VuH / VuSegs)) - 1);
      C.Brush.Color := SegCol;
      C.FillRect(SegR);
    end;
  end;

  FaderR := Rect(StripR.Right - 42, StripR.Top + 32, StripR.Right - 16, StripR.Bottom - 44);
  DrawSmoothRoundRect(C, Rect(FaderR.Left + 10, FaderR.Top, FaderR.Left + 16, FaderR.Bottom),
    3, RGB(30, 41, 59), clNone, 0);

  FaderPct := tbVolumeVideo.Position / 100.0;
  VuH := FaderR.Bottom - FaderR.Top - 12;
  DrawSmoothRoundRect(C, Rect(FaderR.Left, FaderR.Bottom - 12 - Round(FaderPct * VuH),
    FaderR.Right, FaderR.Bottom - Round(FaderPct * VuH)), 4, clWhite, RGB(5, 150, 105), 2);

  BtnR := Rect(StripR.Left + 12, StripR.Bottom - 36, StripR.Right - 12, StripR.Bottom - 12);
  if AudioMixerEngine.ObterFatorReducaoDucking < 0.99 then
    DrawSmoothRoundRect(C, BtnR, 4, RGB(217, 119, 6), clNone, 0)
  else
    DrawSmoothRoundRect(C, BtnR, 4, RGB(5, 150, 105), clNone, 0);
  C.Font.Size := 8;
  C.Font.Color := clWhite;
  TempR := BtnR;
  if AudioMixerEngine.ObterFatorReducaoDucking < 0.99 then
    DrawText(C.Handle, PChar(Format('%d%% DUCK', [tbVolumeVideo.Position])), -1, TempR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE)
  else
    DrawText(C.Handle, PChar(Format('%d%% ON AIR', [tbVolumeVideo.Position])), -1, TempR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);

  Inc(CurX, StripW + Gap + 6);

  { 2. CANAIS INDIVIDUAIS DOS INPUTS }
  for I := 0 to High(FListaCache) do
  begin
    if CurX + StripW > R.Right - 10 then Break;

    Titulo := FListaCache[I].Titulo;
    VolVal := FListaCache[I].Volume;

    StripR := Rect(CurX, 8, CurX + StripW, 8 + StripH);
    DrawSmoothRoundRect(C, StripR, 8, RGB(15, 23, 42), RGB(39, 51, 74), 1);

    DrawSmoothRoundRect(C, Rect(StripR.Left + 2, StripR.Top + 2, StripR.Right - 2, StripR.Top + 24),
      6, RGB(30, 41, 59), clNone, 0);

    C.Font.Name := 'Inter';
    C.Font.Size := 8;
    C.Font.Style := [fsBold];
    C.Font.Color := RGB(226, 232, 240);
    TempR := Rect(StripR.Left + 4, StripR.Top + 5, StripR.Right - 4, StripR.Top + 22);
    DrawText(C.Handle, PChar(Format('CH %d '#149' %s', [I + 1, Titulo])), -1,
      TempR, DT_CENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    VuR := Rect(StripR.Left + 16, StripR.Top + 32, StripR.Left + 30, StripR.Bottom - 44);
    DrawSmoothRoundRect(C, VuR, 4, RGB(10, 15, 28), RGB(30, 41, 59), 1);

    VuLevel := FVUInput[(I + 1) mod 32];
    if VuLevel > 1 then VuLevel := 1;
    VuH := VuR.Bottom - VuR.Top - 4;
    for S := 0 to VuSegs - 1 do
    begin
      if (S / VuSegs) <= VuLevel then
      begin
        if S >= 15 then SegCol := RGB(220, 38, 38)
        else if S >= 11 then SegCol := RGB(245, 158, 11)
        else SegCol := RGB(37, 99, 235);

        SegR := Rect(VuR.Left + 2, VuR.Bottom - 2 - Round((S + 1) * (VuH / VuSegs)),
                     VuR.Right - 2, VuR.Bottom - 2 - Round(S * (VuH / VuSegs)) - 1);
        C.Brush.Color := SegCol;
        C.FillRect(SegR);
      end;
    end;

    FaderR := Rect(StripR.Right - 42, StripR.Top + 32, StripR.Right - 16, StripR.Bottom - 44);
    DrawSmoothRoundRect(C, Rect(FaderR.Left + 10, FaderR.Top, FaderR.Left + 16, FaderR.Bottom),
      3, RGB(30, 41, 59), clNone, 0);

    FaderPct := VolVal / 100.0;
    VuH := FaderR.Bottom - FaderR.Top - 12;
    DrawSmoothRoundRect(C, Rect(FaderR.Left, FaderR.Bottom - 12 - Round(FaderPct * VuH),
      FaderR.Right, FaderR.Bottom - Round(FaderPct * VuH)), 4, clWhite, RGB(37, 99, 235), 2);

    BtnR := Rect(StripR.Left + 12, StripR.Bottom - 36, StripR.Right - 12, StripR.Bottom - 12);
    DrawSmoothRoundRect(C, BtnR, 4, RGB(30, 41, 59), RGB(51, 65, 85), 1);
    C.Font.Size := 8;
    C.Font.Color := RGB(148, 163, 184);
    TempR := BtnR;
    DrawText(C.Handle, PChar(Format('%d%% Vol', [VolVal])), -1, TempR,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);

    Inc(CurX, StripW + Gap);
  end;
end;

procedure TFormMaterias.pbAudioMixerMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  StripW, StripH, Gap, CurX, I, TargetRec, NewVol: Integer;
  R, StripR, FaderR: TRect;
  Pct: Double;
begin
  R := pbAudioMixer.ClientRect;
  StripW := 115;
  StripH := R.Bottom - 16;
  Gap := 10;
  CurX := 12;

  StripR := Rect(CurX, 8, CurX + StripW, 8 + StripH);
  if PtInRect(StripR, Point(X, Y)) then
  begin
    FaderR := Rect(StripR.Right - 42, StripR.Top + 32, StripR.Right - 16, StripR.Bottom - 44);
    if (Y >= FaderR.Top) and (Y <= FaderR.Bottom) then
    begin
      Pct := 1.0 - ((Y - FaderR.Top) / (FaderR.Bottom - FaderR.Top));
      if Pct < 0 then Pct := 0;
      if Pct > 1 then Pct := 1;
      tbVolumeVideo.Position := Round(Pct * 100);
      pbAudioMixer.Invalidate;
      Exit;
    end;
  end;

  Inc(CurX, StripW + Gap + 6);

  for I := 0 to High(FListaCache) do
  begin
    TargetRec := FListaCache[I].RecNo;
    StripR := Rect(CurX, 8, CurX + StripW, 8 + StripH);
    if PtInRect(StripR, Point(X, Y)) then
    begin
      FaderR := Rect(StripR.Right - 42, StripR.Top + 32, StripR.Right - 16, StripR.Bottom - 44);
      if (Y >= FaderR.Top) and (Y <= FaderR.Bottom) then
      begin
        Pct := 1.0 - ((Y - FaderR.Top) / (FaderR.Bottom - FaderR.Top));
        if Pct < 0 then Pct := 0;
        if Pct > 1 then Pct := 1;
        NewVol := Round(Pct * 100);
        FListaCache[I].Volume := NewVol;

        FCarregando := True;
        try
          dmDados.qrMaterias.RecNo := TargetRec;
          dmDados.qrMaterias.Edit;
          if dmDados.qrMaterias.FindField('VOLUME') <> nil then
            dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := NewVol;
          dmDados.qrMaterias.Post;
          dmDados.IB_Transaction1.CommitRetaining;
        except
        end;
        FCarregando := False;

        if (FTituloProgramAtivo = FListaCache[I].Titulo) and (FormExibicao <> nil) then
          FormExibicao.DefinirVolume(NewVol);

        pbAudioMixer.Invalidate;
        Exit;
      end;
    end;
    Inc(CurX, StripW + Gap);
  end;
end;

procedure TFormMaterias.tmrAudioVUTimer(Sender: TObject);
var
  I: Integer;
  Reprod, Mudo: Boolean;
  Snap: TVMixAudioSnapshot;
  PrevMaster: Double;
  Tel: TStreamTelemetry;
  StatusTxt: string;
begin
  Reprod := (FormExibicao <> nil) and FormExibicao.VideoAberto and FormExibicao.EstaReproduzindo;
  Mudo := (FormExibicao <> nil) and FormExibicao.EstaMudo;
  PrevMaster := FVUMaster;

  Snap := AudioMixerEngine.AmostraVU(tbVolumeVideo.Position, Reprod, Mudo);
  FVUMaster := Max(Snap.MasterPeakL, Snap.MasterPeakR);
  if Reprod then
  begin
    for I := 0 to 31 do
      if I <= High(FListaCache) then
        FVUInput[I] := EnsureRange(FVUMaster * (FListaCache[I].Volume / 100.0), 0.0, 1.0)
      else
        FVUInput[I] := 0.0;
  end
  else
  begin
    for I := 0 to 31 do
      FVUInput[I] := FVUInput[I] * 0.70;
  end;

  if (FormExibicao <> nil) and Reprod then
    FormExibicao.AplicarDuckingVolume(AudioMixerEngine.ObterFatorReducaoDucking);

  if (FViewMode = dvmMixer) and ((FVUMaster > 0.01) or (Abs(FVUMaster - PrevMaster) > 0.01)) then
    pbAudioMixer.Invalidate;

  Inc(FWebSnapshotTick);
  if (FWebSnapshotTick mod 4) = 0 then
  begin
    if lblStudioStatusBar <> nil then
    begin
      Tel := StreamRecorderEngine.ObterTelemetria;
      StatusTxt := '';
      if Tel.Active then
        StatusTxt := Format('[NO AR %s: %.0f kbps %.1ffps] ', [Tel.Mode, Tel.BitrateKbps, Tel.Fps]);
      if WebControllerServer.Running then
        StatusTxt := StatusTxt + Format('Web:%d | ', [WebControllerServer.Port]);
      if NdiOmtBridge.Active then
        StatusTxt := StatusTxt + 'NDI:ON | ';
      StatusTxt := StatusTxt + 'Audio: ' + Copy(AudioMixerEngine.RenderEndpointName, 1, 32);
      if AudioMixerEngine.ObterFatorReducaoDucking < 0.99 then
        StatusTxt := StatusTxt + ' [DUCK]';
      lblStudioStatusBar.Caption := StatusTxt;
    end;
    if WebControllerServer.Running then
      PublicarSnapshotWeb;
  end;
end;

procedure TFormMaterias.tmrVideoTimer(Sender: TObject);
var
  PosSeg, DurSeg: Double;
  Ch, ActiveOvls, IdxProg: Integer;
  DeveAutoAvancar: Boolean;
begin
  lblClockStudio.Caption := FormatDateTime('hh:nn:ss', Now);

  ActiveOvls := 0;
  if FormExibicao <> nil then
    for Ch := 1 to 4 do
      if FormExibicao.OverlayCanalAtivo(Ch) then
        Inc(ActiveOvls);
  if ActiveOvls > 0 then
    lblTempoVideo.Caption := Format('vMix GPU [OVL:%d]', [ActiveOvls])
  else
    lblTempoVideo.Caption := 'vMix GPU LIVE';

  if FPreviewVideoAberto and (not FDraggingScrubPrev) then
  begin
    AtualizarEstadoPreview;
    lblTimePreview.Caption := FormatarTempoTriplo(FPosSegPreview, FDurSegPreview);
    pbScrubPreview.Invalidate;
  end;

  if (FDSPlayerProgramMirror <> nil) and FDSPlayerProgramMirror.Carregado then
    FDSPlayerProgramMirror.VerificarFimDeMidia;

  if (FormExibicao = nil) or (not FormExibicao.VideoAberto) then
    Exit;

  if FDraggingScrubProg then
    Exit;

  FormExibicao.AtualizarEstadoPlayer;

  if FormExibicao.EstaReproduzindo then
    btnPlayPauseVideo.Caption := '|| Pausar'
  else
    btnPlayPauseVideo.Caption := '> Reproduzir';

  DurSeg := FormExibicao.ObterDuracaoSegundos;
  PosSeg := FormExibicao.ObterPosicaoSegundos;

  lblTimeProgram.Caption := FormatarTempoTriplo(PosSeg, DurSeg);
  pbScrubProgram.Invalidate;

  { Playlist Automatica (Auto-Play Next ao atingir fim do video ou Mark Out) }
  if FormExibicao.ConsumirFimDeMidia and (not chkLoopVideo.Checked) then
  begin
    DeveAutoAvancar := FAutoNextAtivo;
    if not DeveAutoAvancar then
    begin
      IdxProg := ObterIndiceCachePorTitulo(FTituloProgramAtivo);
      if (IdxProg >= 0) and FListaCache[IdxProg].AutoNext then
        DeveAutoAvancar := True;
    end;
    if DeveAutoAvancar then
      AcionarAutoPlayProximoItem;
  end;
end;

{ ============================================================================
  ACOES STUDIO PRO (RELEASES 9..13): CAPTURA / GC / MULTIVIEW / STREAM / WEB
  ============================================================================ }

procedure TFormMaterias.WMVmixWebAction(var Msg: TMessage);
begin
  WebControllerServer.ProcessarFilaAcoes;
end;

procedure TFormMaterias.FormStudioKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ShortcutsMidiManager.ProcessarTeclaFormulario(Key, Shift) then
    Key := 0;
end;

procedure TFormMaterias.AtualizarTextoDuckingStatus;
begin
  if btnDuckingToggle = nil then Exit;
  if G_VMixCfg.DuckingEnabled then
  begin
    btnDuckingToggle.Caption := 'Ducking: ON';
    btnDuckingToggle.ButtonStyle := wbsAmber;
  end
  else
  begin
    btnDuckingToggle.Caption := 'Ducking: OFF';
    btnDuckingToggle.ButtonStyle := wbsDarkSlate;
  end;
end;

procedure TFormMaterias.btnNovaCapturaClick(Sender: TObject);
var
  SubTipo, Spec, Titulo: string;
  Ordem: Integer;
begin
  if not ExecutarDialogoNovaCaptura(SubTipo, Spec, Titulo) then Exit;
  if (dmDados = nil) or (not dmDados.qrMaterias.Active) then Exit;

  Ordem := dmDados.qrMaterias.RecordCount + 1;
  dmDados.qrMaterias.Insert;
  if dmDados.qrMaterias.FieldByName('ID_MATERIA').IsNull then
    dmDados.qrMaterias.FieldByName('ID_MATERIA').AsInteger := dmDados.ObterProximoID('GEN_MATERIAS_ID');
  dmDados.qrMaterias.FieldByName('TITULO').AsString := Copy(Titulo, 1, 100);
  dmDados.qrMaterias.FieldByName('TIPO').AsString := 'CAPTURA';
  dmDados.qrMaterias.FieldByName('CAMINHO_ARQUIVO').AsString := Copy(Spec, 1, 300);
  dmDados.qrMaterias.FieldByName('ORDEM').AsInteger := Ordem;
  dmDados.qrMaterias.FieldByName('DATA_CADASTRO').AsDateTime := Now;
  if dmDados.qrMaterias.FindField('FONTE_SUBTIPO') <> nil then
    dmDados.qrMaterias.FieldByName('FONTE_SUBTIPO').AsString := SubTipo;
  if dmDados.qrMaterias.FindField('DISPOSITIVO_ID') <> nil then
    dmDados.qrMaterias.FieldByName('DISPOSITIVO_ID').AsString := Copy(Spec, 1, 300);
  if dmDados.qrMaterias.FindField('VOLUME') <> nil then
    dmDados.qrMaterias.FieldByName('VOLUME').AsInteger := 100;
  if dmDados.qrMaterias.FindField('AUDIO_ATIVO') <> nil then
    dmDados.qrMaterias.FieldByName('AUDIO_ATIVO').AsString := 'S';
  if dmDados.qrMaterias.FindField('VELOCIDADE') <> nil then
    dmDados.qrMaterias.FieldByName('VELOCIDADE').AsInteger := 100;
  dmDados.qrMaterias.Post;
  dmDados.IB_Transaction1.CommitRetaining;

  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
end;

procedure TFormMaterias.btnTitulosGCClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if ProjectionManager.ProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  ExecutarDialogoTitulosGC;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnMultiViewClick(Sender: TObject);
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if ProjectionManager.ProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
  ExecutarDialogoMultiView;
end;

procedure TFormMaterias.OnPresetCultoRecarregado(Sender: TObject);
begin
  SincronizarCacheMaterias;
  AtualizarPreviewItem;
  InvalidarDeckAtivo;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnPresetsCultoClick(Sender: TObject);
begin
  ExecutarDialogoPresetsCulto(OnPresetCultoRecarregado);
end;

procedure TFormMaterias.btnStreamRecClick(Sender: TObject);
begin
  ExecutarDialogoStreamRec(cboMonitores.ItemIndex);
end;

procedure TFormMaterias.btnPtzWebMidiClick(Sender: TObject);
var
  NotifyHwnd: HWND;
begin
  NotifyHwnd := Handle;
  if (Application <> nil) and (Application.MainForm <> nil) and Application.MainForm.HandleAllocated then
    NotifyHwnd := Application.MainForm.Handle;
  ExecutarDialogoPtzEControle(NotifyHwnd);
  ShortcutsMidiManager.RecarregarDoBanco;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.btnDuckingToggleClick(Sender: TObject);
begin
  G_VMixCfg.DuckingEnabled := not G_VMixCfg.DuckingEnabled;
  AudioMixerEngine.SetDucking(G_VMixCfg.DuckingEnabled,
    G_VMixCfg.DuckingThresholdDb, G_VMixCfg.DuckingReductionDb);
  if dmDados <> nil then
    dmDados.SalvarConfigVMixIni;
  AtualizarTextoDuckingStatus;
end;

procedure TFormMaterias.OnExecutarAcaoRemotaOuAtalho(const AAcao, AParam: string);
var
  Acao: string;
  Idx, Canal, TargetId: Integer;
begin
  Acao := UpperCase(Trim(AAcao));
  if Acao = 'TAKE_FADE' then
    btnFadeClick(Self)
  else if Acao = 'CUT' then
    btnCutClick(Self)
  else if Acao = 'FTB' then
    btnFTBClick(Self)
  else if Acao = 'OVERLAY_TOGGLE' then
  begin
    Canal := EnsureRange(StrToIntDef(AParam, 3), 1, 4);
    if FormExibicao = nil then
      Application.CreateForm(TFormExibicao, FormExibicao);
    FormExibicao.ConfigurarMonitor(cboMonitores.ItemIndex);
    if FormExibicao.OverlayCanalAtivo(Canal) then
      FormExibicao.DesativarOverlayCanal(Canal)
    else
    begin
      Idx := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
      if Idx >= 0 then
      begin
        FormExibicao.ConfigurarChromaOverlay(Canal, FListaCache[Idx].ChromaAtivo,
          FListaCache[Idx].ChromaCor, FListaCache[Idx].ChromaTol);
        FormExibicao.AlternarOverlayCanal(Canal, FListaCache[Idx].Titulo,
          ResolverTipoOverlay(FListaCache[Idx]), FListaCache[Idx].Caminho);
      end;
    end;
    InvalidarDeckAtivo;
  end
  else if Acao = 'REC_TOGGLE' then
  begin
    if StreamRecorderEngine.EstaAtivo then
      StreamRecorderEngine.Parar
    else
      btnStreamRecClick(Self);
  end
  else if Acao = 'SELECT_PREVIEW' then
  begin
    TargetId := StrToIntDef(AParam, 0);
    if TargetId > 0 then
    begin
      for Idx := 0 to High(FListaCache) do
        if FListaCache[Idx].ID = TargetId then
        begin
          if (dmDados <> nil) and dmDados.qrMaterias.Active then
          begin
            dmDados.qrMaterias.RecNo := FListaCache[Idx].RecNo;
            AtualizarPreviewItem;
          end;
          Break;
        end;
    end;
  end;
  PublicarSnapshotWeb;
end;

procedure TFormMaterias.PublicarSnapshotWeb;
var
  Snap: TVMixStatusSnapshot;
  Tel: TStreamTelemetry;
  I, ProgIdx: Integer;
begin
  FillChar(Snap, SizeOf(Snap), 0);
  ProgIdx := ObterIndiceCachePorRecNo(FRecNoProgramAtivo);
  if ProgIdx >= 0 then
    Snap.ProgramMateriaId := FListaCache[ProgIdx].ID;
  Snap.ProgramTitle := FTituloProgramAtivo;

  if (FRecNoPreviewAtivo > 0) then
  begin
    I := ObterIndiceCachePorRecNo(FRecNoPreviewAtivo);
    if I >= 0 then Snap.PreviewMateriaId := FListaCache[I].ID;
  end;
  Snap.PreviewTitle := FTituloPreviewAtivo;
  Snap.TransitionStyle := NomeEstiloTransicao(FTransitionStyle);
  Snap.FadeToBlack := FFTBAtivo;

  Tel := StreamRecorderEngine.ObterTelemetria;
  Snap.RecordingActive := Tel.Active and SameText(Tel.Mode, 'FILE');
  Snap.StreamingActive := Tel.Active and (not SameText(Tel.Mode, 'FILE'));
  Snap.StreamFps := Tel.Fps;
  Snap.StreamKbps := Tel.BitrateKbps;

  if FormExibicao <> nil then
  begin
    Snap.Overlay1Active := FormExibicao.OverlayCanalAtivo(1);
    Snap.Overlay2Active := FormExibicao.OverlayCanalAtivo(2);
    Snap.Overlay3Active := FormExibicao.OverlayCanalAtivo(3);
    Snap.Overlay4Active := FormExibicao.OverlayCanalAtivo(4);
  end;

  Snap.MasterPeakL := FVUMaster;
  Snap.MasterPeakR := FVUMaster;

  SetLength(Snap.Inputs, Length(FListaCache));
  for I := 0 to High(FListaCache) do
  begin
    Snap.Inputs[I].IdMateria := FListaCache[I].ID;
    Snap.Inputs[I].Titulo := FListaCache[I].Titulo;
    Snap.Inputs[I].SubTipo := FListaCache[I].FonteSubTipo;
    Snap.Inputs[I].IsPreview := (FListaCache[I].RecNo = FRecNoPreviewAtivo);
    Snap.Inputs[I].IsProgram := (FTituloProgramAtivo <> '') and (FTituloProgramAtivo = FListaCache[I].Titulo);
    Snap.Inputs[I].OverlayCanal := FListaCache[I].OverlayCanal;
    Snap.Inputs[I].ChromaAtivo := FListaCache[I].ChromaAtivo;
    Snap.Inputs[I].AudioMuted := not FListaCache[I].AudioAtivo;
  end;

  WebControllerServer.AtualizarSnapshot(Snap);
end;

procedure TFormMaterias.SelecionarMateriaPorID(AIdMateria: Integer);
begin
  if AIdMateria <= 0 then Exit;
  if not dmDados.qrMaterias.Active then
    dmDados.AbrirDatasetsOperacionais;
  if dmDados.qrMaterias.Active and dmDados.qrMaterias.Locate('ID_MATERIA', AIdMateria, []) then
  begin
    AtualizarPreviewItem;
    if pbCards <> nil then pbCards.Invalidate;
    if pbPlaylist <> nil then pbPlaylist.Invalidate;
  end;
end;

initialization
  RegisterClass(TFormMaterias);

end.
