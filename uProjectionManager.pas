unit uProjectionManager;

{==============================================================================
  Letras Utility - Coordenador Unificado de Projecao Program & Overlays
  Centraliza a posse exclusiva da saida Telao/Program (Hinos, Biblia/Mensagens
  e Materias vMix), sincronia do monitor padrao, Fade-to-Black global, canais
  independentes de Overlay (1..4) e despacho unificado de atalhos/Web/MIDI.
 ==============================================================================}

interface

uses
  Windows, SysUtils, Classes, Graphics, Controls, Forms, Math,
  uVMixContracts, uGtTitler;

type
  TProgramOwner = (poNone, poHino, poBiblia, poMensagem, poMateria, poImagem);

  TExibicaoEncerradaEvent = procedure(Sender: TObject; ANovoDono: TProgramOwner) of object;
  TStudioActionHandler = procedure(const AAcao, AParam: string) of object;

  TProjectionManager = class
  private
    FProgramOwner: TProgramOwner;
    FProgramSourceObj: TObject;
    FOnProgramEncerrado: TExibicaoEncerradaEvent;
    FMonitorProgram: Integer;
    FMonitorInicializado: Boolean;
    FFTBAtivo: Boolean;
    FEncerrandoSilencioso: Boolean;
    FStudioActionHandler: TStudioActionHandler;

    function ClampMonitorIdx(AIdx: Integer): Integer;
  public
    constructor Create;

    { Monitor de saida do Program / Telao }
    function ObterMonitorProgram: Integer;
    procedure DefinirMonitorProgram(AMonitorIdx: Integer; AReconfigurarAgora: Boolean = True);

    { Posse exclusiva de Program & handoff seguro entre modulos }
    function AssumirProgram(AOwner: TProgramOwner; ASourceObj: TObject;
      AOnEncerrado: TExibicaoEncerradaEvent; AMonitorIdx: Integer = -1): TForm;
    procedure PararProgram(AManterOverlays: Boolean = True);
    procedure NotificarUsuarioFechouTelao;
    procedure RegistrarKeyDownTelao(AOnKeyDown: TKeyEvent);
    function EstaNoArComo(AOwner: TProgramOwner; ASourceObj: TObject = nil): Boolean;
    function TelaoVisivel: Boolean;

    { Blackout / Fade-to-Black global }
    function AlternarFadeToBlack(ADuracaoMs: Integer = 400): Boolean;
    procedure DefinirFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer = 400);

    { Overlays 1..4 (independentes do dono de Program) }
    function OverlayAtivo(ACanal: Integer): Boolean;
    function TituloOverlay(ACanal: Integer): string;
    procedure ExibirTituloOverlayGT(ACanal: Integer; const APayload: TGtTitlePayload;
      AMonitorPreferido: Integer = -1);
    function AlternarTituloOverlayGT(ACanal: Integer; const APayload: TGtTitlePayload;
      AMonitorPreferido: Integer = -1): Boolean;
    procedure DesativarOverlay(ACanal: Integer);
    procedure DesativarTodosOverlays;

    { Roteamento global de atalhos / MIDI / Web Controller }
    procedure RegisterStudioHandler(AHandler: TStudioActionHandler);
    procedure UnregisterStudioHandler(AHandler: TStudioActionHandler);
    procedure DespacharAcaoRemota(const AAcao, AParam: string);

    property ProgramOwner: TProgramOwner read FProgramOwner;
    property ProgramSourceObj: TObject read FProgramSourceObj;
    property FTBAtivo: Boolean read FFTBAtivo;
    property EncerrandoSilencioso: Boolean read FEncerrandoSilencioso;
  end;

function ProjectionManager: TProjectionManager;
function ProjectionManagerAtivo: Boolean;

implementation

uses
  udmDados, uFormExibicao, uStreamRecorder;

var
  G_ProjectionManager: TProjectionManager = nil;
  G_ProjectionFinalized: Boolean = False;

function ProjectionManagerAtivo: Boolean;
begin
  Result := (G_ProjectionManager <> nil) and (not G_ProjectionFinalized);
end;

function ProjectionManager: TProjectionManager;
begin
  if G_ProjectionManager = nil then
    G_ProjectionManager := TProjectionManager.Create;
  Result := G_ProjectionManager;
end;

{ TProjectionManager }

constructor TProjectionManager.Create;
begin
  inherited Create;
  FProgramOwner := poNone;
  FProgramSourceObj := nil;
  FOnProgramEncerrado := nil;
  FMonitorProgram := 0;
  FMonitorInicializado := False;
  FFTBAtivo := False;
  FEncerrandoSilencioso := False;
  FStudioActionHandler := nil;
end;

function TProjectionManager.ClampMonitorIdx(AIdx: Integer): Integer;
begin
  if Screen.MonitorCount <= 0 then
    Result := 0
  else if (AIdx < 0) or (AIdx >= Screen.MonitorCount) then
    Result := 0
  else
    Result := AIdx;
end;

function TProjectionManager.ObterMonitorProgram: Integer;
begin
  if not FMonitorInicializado then
  begin
    FMonitorProgram := ClampMonitorIdx(udmDados.G_MonitorPadrao);
    FMonitorInicializado := True;
  end
  else
    FMonitorProgram := ClampMonitorIdx(FMonitorProgram);
  Result := FMonitorProgram;
end;

procedure TProjectionManager.DefinirMonitorProgram(AMonitorIdx: Integer;
  AReconfigurarAgora: Boolean);
var
  ValidIdx: Integer;
begin
  ValidIdx := ClampMonitorIdx(AMonitorIdx);
  FMonitorProgram := ValidIdx;
  FMonitorInicializado := True;
  udmDados.G_MonitorPadrao := ValidIdx;

  if AReconfigurarAgora and (FormExibicao <> nil) then
    FormExibicao.ConfigurarMonitor(ValidIdx);
end;

function TProjectionManager.AssumirProgram(AOwner: TProgramOwner; ASourceObj: TObject;
  AOnEncerrado: TExibicaoEncerradaEvent; AMonitorIdx: Integer): TForm;
var
  OldOwner: TProgramOwner;
  OldSource: TObject;
  OldCallback: TExibicaoEncerradaEvent;
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  OldOwner := FProgramOwner;
  OldSource := FProgramSourceObj;
  OldCallback := FOnProgramEncerrado;

  if (OldOwner <> poNone) and ((OldOwner <> AOwner) or (OldSource <> ASourceObj)) then
  begin
    { Limpa estado atual antes do callback para evitar reentrancia }
    FProgramOwner := poNone;
    FProgramSourceObj := nil;
    FOnProgramEncerrado := nil;
    FormExibicao.OnKeyDownExibicao := nil;

    FEncerrandoSilencioso := True;
    try
      if Assigned(OldCallback) then
        OldCallback(Self, AOwner);
      if FormExibicao.VideoAberto then
        FormExibicao.PararExibicao(True);
    finally
      FEncerrandoSilencioso := False;
    end;
  end;

  FProgramOwner := AOwner;
  FProgramSourceObj := ASourceObj;
  FOnProgramEncerrado := AOnEncerrado;

  if AMonitorIdx >= 0 then
    DefinirMonitorProgram(AMonitorIdx, True)
  else
    FormExibicao.ConfigurarMonitor(ObterMonitorProgram);

  Result := FormExibicao;
end;

procedure TProjectionManager.PararProgram(AManterOverlays: Boolean);
var
  OldCallback: TExibicaoEncerradaEvent;
begin
  if FEncerrandoSilencioso then Exit;

  FEncerrandoSilencioso := True;
  try
    OldCallback := FOnProgramEncerrado;
    FProgramOwner := poNone;
    FProgramSourceObj := nil;
    FOnProgramEncerrado := nil;
    FFTBAtivo := False;

    if Assigned(OldCallback) then
      OldCallback(Self, poNone);

    if FormExibicao <> nil then
    begin
      FormExibicao.OnKeyDownExibicao := nil;
      FormExibicao.PararExibicao(not AManterOverlays);
      if (not (csDestroying in FormExibicao.ComponentState)) and FormExibicao.Visible then
        FormExibicao.Hide;
    end;
  finally
    FEncerrandoSilencioso := False;
  end;
end;

procedure TProjectionManager.NotificarUsuarioFechouTelao;
var
  OldCallback: TExibicaoEncerradaEvent;
begin
  if FEncerrandoSilencioso then Exit;

  FEncerrandoSilencioso := True;
  try
    OldCallback := FOnProgramEncerrado;
    FProgramOwner := poNone;
    FProgramSourceObj := nil;
    FOnProgramEncerrado := nil;
    FFTBAtivo := False;

    if FormExibicao <> nil then
      FormExibicao.OnKeyDownExibicao := nil;

    if Assigned(OldCallback) then
      OldCallback(Self, poNone);
  finally
    FEncerrandoSilencioso := False;
  end;
end;

procedure TProjectionManager.RegistrarKeyDownTelao(AOnKeyDown: TKeyEvent);
begin
  if FormExibicao <> nil then
    FormExibicao.OnKeyDownExibicao := AOnKeyDown;
end;

function TProjectionManager.EstaNoArComo(AOwner: TProgramOwner;
  ASourceObj: TObject): Boolean;
begin
  Result := (FProgramOwner = AOwner);
  if Result and (ASourceObj <> nil) then
    Result := (FProgramSourceObj = ASourceObj);
end;

function TProjectionManager.TelaoVisivel: Boolean;
begin
  Result := (FormExibicao <> nil) and FormExibicao.Visible;
end;

function TProjectionManager.AlternarFadeToBlack(ADuracaoMs: Integer): Boolean;
begin
  DefinirFadeToBlack(not FFTBAtivo, ADuracaoMs);
  Result := FFTBAtivo;
end;

procedure TProjectionManager.DefinirFadeToBlack(AAtivar: Boolean; ADuracaoMs: Integer);
begin
  FFTBAtivo := AAtivar;
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);
  if FProgramOwner = poNone then
    FormExibicao.ConfigurarMonitor(ObterMonitorProgram);
  FormExibicao.ExecutarFadeToBlack(AAtivar, Max(0, ADuracaoMs));
end;

function TProjectionManager.OverlayAtivo(ACanal: Integer): Boolean;
begin
  Result := (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(ACanal);
end;

function TProjectionManager.TituloOverlay(ACanal: Integer): string;
begin
  if FormExibicao <> nil then
    Result := FormExibicao.TituloOverlayCanal(ACanal)
  else
    Result := '';
end;

procedure TProjectionManager.ExibirTituloOverlayGT(ACanal: Integer;
  const APayload: TGtTitlePayload; AMonitorPreferido: Integer);
var
  MonAlvo: Integer;
begin
  if FormExibicao = nil then
    Application.CreateForm(TFormExibicao, FormExibicao);

  { Nao desloca o monitor enquanto houver outro dono ativo no Program; caso contrario adota o monitor escolhido }
  if FProgramOwner = poNone then
  begin
    if AMonitorPreferido >= 0 then
      MonAlvo := ClampMonitorIdx(AMonitorPreferido)
    else
      MonAlvo := ObterMonitorProgram;
    FormExibicao.ConfigurarMonitor(MonAlvo);
  end;

  FormExibicao.ExibirTituloOverlayGT(ACanal, APayload);
end;

function TProjectionManager.AlternarTituloOverlayGT(ACanal: Integer;
  const APayload: TGtTitlePayload; AMonitorPreferido: Integer): Boolean;
begin
  Result := False;
  if (FormExibicao <> nil) and FormExibicao.OverlayCanalAtivo(ACanal) and
     SameText(FormExibicao.TituloOverlayCanal(ACanal), APayload.Headline) then
  begin
    FormExibicao.DesativarOverlayCanal(ACanal);
    Exit;
  end;

  ExibirTituloOverlayGT(ACanal, APayload, AMonitorPreferido);
  Result := True;
end;

procedure TProjectionManager.DesativarOverlay(ACanal: Integer);
begin
  if FormExibicao <> nil then
    FormExibicao.DesativarOverlayCanal(ACanal);
end;

procedure TProjectionManager.DesativarTodosOverlays;
begin
  if FormExibicao <> nil then
    FormExibicao.DesativarTodosOverlays;
end;

procedure TProjectionManager.RegisterStudioHandler(AHandler: TStudioActionHandler);
begin
  FStudioActionHandler := AHandler;
end;

procedure TProjectionManager.UnregisterStudioHandler(AHandler: TStudioActionHandler);
begin
  if (TMethod(AHandler).Code = nil) or
     ((TMethod(FStudioActionHandler).Code = TMethod(AHandler).Code) and
      (TMethod(FStudioActionHandler).Data = TMethod(AHandler).Data)) then
    FStudioActionHandler := nil;
end;

procedure TProjectionManager.DespacharAcaoRemota(const AAcao, AParam: string);
var
  Acao: string;
  Canal: Integer;
begin
  if Assigned(FStudioActionHandler) then
  begin
    FStudioActionHandler(AAcao, AParam);
    Exit;
  end;

  { Fallback global quando a aba Materias Separadas (vMix Studio) nao esta aberta }
  Acao := UpperCase(Trim(AAcao));
  if Acao = 'FTB' then
    AlternarFadeToBlack(400)
  else if Acao = 'OVERLAY_TOGGLE' then
  begin
    Canal := EnsureRange(StrToIntDef(AParam, 3), 1, 4);
    DesativarOverlay(Canal);
  end
  else if Acao = 'REC_TOGGLE' then
  begin
    if StreamRecorderAtivo and StreamRecorderEngine.EstaAtivo then
      StreamRecorderEngine.Parar;
  end;
end;

initialization

finalization
  G_ProjectionFinalized := True;
  FreeAndNil(G_ProjectionManager);

end.
