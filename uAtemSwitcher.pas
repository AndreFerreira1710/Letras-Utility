unit uAtemSwitcher;

{==============================================================================
  Letras Utility - Integracao Blackmagic ATEM Switcher (Protocolo UDP 9910)
  - Sessao UDP unica compartilhada (Singleton) em thread dedicada para nao
    bloquear a renderizacao 60fps do telao nem perder keepalives durante dialogos.
  - Suporta Downstream Key (DSK 1..4):
      * DDsA: Comando AUTO (transicao/fade suave do DSK)
      * CDsL: Comando ON AIR / OFF AIR (corte direto)
      * DskS: Leitura em tempo real de OnAir, InTransition, IsAutoTransitioning
      * _pin / _ver: Identificacao automatica do modelo do ATEM e versao
  - Persistencia em LetrasConfig.ini secao [ATEM].
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, Classes, SyncObjs, Math, IniFiles,
  Graphics, Controls, Forms, StdCtrls, Menus,
  IdUDPClient,
  uWebButton, uWebLabel, uWebInput, uWebToggle, uWebIcons;

const
  ATEM_DEFAULT_PORT = 9910;
  ATEM_MAX_DSK      = 4;
  WM_ATEM_STATE_CHANGED = WM_APP + 431;

type
  TAtemConnectionState = (
    acsDisconnected,
    acsConnecting,
    acsConnected,
    acsRejectedFull,
    acsError
  );

  TAtemDskActionMode = (
    adamAuto,
    adamOnAir
  );

  TAtemDskState = record
    Known: Boolean;
    OnAir: Boolean;
    InTransition: Boolean;
    IsAutoTransitioning: Boolean;
    FramesRemaining: Byte;
  end;

  TAtemConfig = record
    Host: string;
    Port: Integer;
    DskIndex: Byte;
    AutoConectar: Boolean;
    AcaoPadrao: TAtemDskActionMode;
  end;

  TAtemSnapshot = record
    ConnState: TAtemConnectionState;
    Host: string;
    Port: Integer;
    DskIndex: Byte;
    ProductName: string;
    ProtocolMajor: Word;
    ProtocolMinor: Word;
    LastError: string;
    Dsk: array[0..ATEM_MAX_DSK - 1] of TAtemDskState;
  end;

  TAtemCommandKind = (
    ackDskAuto,
    ackDskOnAir
  );

  TAtemQueuedCommand = record
    Kind: TAtemCommandKind;
    DskIndex: Byte;
    OnAir: Boolean;
  end;
  TAtemCommandArray = array of TAtemQueuedCommand;

  TAtemSwitcherService = class
  private
    FLock: TCriticalSection;
    FConfig: TAtemConfig;
    FSnapshot: TAtemSnapshot;
    FCommands: TAtemCommandArray;
    FListeners: TList;
    FNotifyWnd: HWND;
    FWorker: TThread;
    FSessionGen: Integer;
    FShuttingDown: Boolean;
    function ResolverIniPath: string;
    procedure NotifyWndProc(var Msg: TMessage);
    procedure DispararListeners;
    procedure PararWorker;
    procedure IniciarWorker;
    function EnfileirarComando(AKind: TAtemCommandKind; ADskIndex: Byte; AOnAir: Boolean): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    procedure CarregarConfig;
    procedure SalvarConfig(const ACfg: TAtemConfig; AReconectarSeAtivo: Boolean = True);
    function ObterConfig: TAtemConfig;
    procedure ObterSnapshot(out ASnap: TAtemSnapshot);
    function EstaConectado: Boolean;

    procedure Conectar;
    procedure ConectarSeConfigurado;
    procedure Desconectar;
    procedure Reconectar;

    function ExecutarDSKAuto(ADskIndex: Integer = -1): Boolean;
    function DefinirDSKOnAir(AOnAir: Boolean; ADskIndex: Integer = -1): Boolean;
    function AlternarDSKOnAir(ADskIndex: Integer = -1): Boolean;
    function ExecutarBotaoPrincipal(AOwnerDialog: TComponent): Boolean;

    procedure AdicionarListener(AEvent: TNotifyEvent);
    procedure RemoverListener(AEvent: TNotifyEvent);
    procedure FinalizarAoEncerrar;

    // Uso interno da thread trabalhadora
    procedure PostarMudancaEstado;
    function RetirarComandosPendentes(out ACmds: TAtemCommandArray): Integer;
    procedure AtualizarEstadoConexao(ANewState: TAtemConnectionState; const ALastErr: string;
      ALimparDsk: Boolean = False);
    procedure AtualizarMetadadosSwitcher(const AProductName: string; AMajor, AMinor: Word);
    procedure AtualizarEstadoDSK(ADskIndex: Byte; AOnAir, AInTrans, AIsAutoTrans: Boolean;
      AFramesRem: Byte);
  end;

function AtemSwitcher: TAtemSwitcherService;
function AtemSwitcherAtivo: Boolean;
procedure FinalizarAtemSwitcher;

function EditarConfigAtemModal(AOwner: TComponent): Boolean;
procedure AplicarEstadoVisualBotaoAtemDsk(ABtnAuto: TWebButton; ABtnCut: TWebButton = nil;
  ACompacto: Boolean = False; const AAtalhoAuto: string = '');
function CriarMenuPopupAtemDsk(AOwner: TComponent; AOnConfigDone: TNotifyEvent = nil): TPopupMenu;

implementation

uses
  udmDados, uWebDialog, uWebPanel;

type
  PMethod = ^TMethod;

  TAtemPendingAck = record
    Active: Boolean;
    PacketID: Word;
    Len: Integer;
    Data: array[0..23] of Byte;
    SentTick: Cardinal;
    Retries: Integer;
  end;

  TAtemWorkerThread = class(TThread)
  private
    FService: TAtemSwitcherService;
    FHost: string;
    FPort: Integer;
    FSessionID: Word;
    FLocalPacketID: Word;
    FLastAckedRemoteID: Word;
    FHasRemoteSeq: Boolean;
    FGapSinceTick: Cardinal;
    FPendingAcks: array[0..7] of TAtemPendingAck;
    procedure SafeSend(Udp: TIdUDPClient; var Buf; Len: Integer);
    procedure SendHandshake(Udp: TIdUDPClient);
    procedure SendAck(Udp: TIdUDPClient; AAckPacketID: Word);
    procedure SendDskAuto(Udp: TIdUDPClient; ADskIndex: Byte);
    procedure SendDskOnAir(Udp: TIdUDPClient; ADskIndex: Byte; AOnAir: Boolean);
    procedure RegistrarPendingAck(APacketID: Word; const Pkt: array of Byte; Len: Integer);
    procedure ConfirmarPendingAck(AAckID: Word);
    procedure RetransmitirPendingAcks(Udp: TIdUDPClient; NowTick: Cardinal);
    procedure ParseCommands(const Buf: array of Byte; Len: Integer);
    procedure ResetRemoteSeq(AInicializado: Boolean);
    function NovoSessionID(ASeed: Integer): Word;
  protected
    procedure Execute; override;
  public
    constructor Create(AService: TAtemSwitcherService; const AHost: string; APort, ASeed: Integer);
  end;

  TAtemPopupHelper = class(TComponent)
  private
    FMenu: TPopupMenu;
    FItemAuto: TMenuItem;
    FItemOnAir: TMenuItem;
    FItemOffAir: TMenuItem;
    FItemConectar: TMenuItem;
    FItemDesconectar: TMenuItem;
    FItemConfig: TMenuItem;
    FOnConfigDone: TNotifyEvent;
    procedure PopupOpening(Sender: TObject);
    procedure DoAuto(Sender: TObject);
    procedure DoOnAir(Sender: TObject);
    procedure DoOffAir(Sender: TObject);
    procedure DoConectar(Sender: TObject);
    procedure DoDesconectar(Sender: TObject);
    procedure DoConfig(Sender: TObject);
  public
    constructor CreateMenu(AOwner: TComponent; AOnConfigDone: TNotifyEvent);
    property Menu: TPopupMenu read FMenu;
  end;

var
  G_AtemSwitcher: TAtemSwitcherService = nil;
  G_AtemFinalized: Boolean = False;

function AtemSwitcher: TAtemSwitcherService;
begin
  if (G_AtemSwitcher = nil) and (not G_AtemFinalized) then
    G_AtemSwitcher := TAtemSwitcherService.Create;
  Result := G_AtemSwitcher;
end;

function AtemSwitcherAtivo: Boolean;
begin
  Result := (G_AtemSwitcher <> nil) and (not G_AtemFinalized);
end;

procedure FinalizarAtemSwitcher;
begin
  G_AtemFinalized := True;
  if G_AtemSwitcher <> nil then
  begin
    try
      G_AtemSwitcher.FinalizarAoEncerrar;
    except
    end;
    FreeAndNil(G_AtemSwitcher);
  end;
end;

function SafeTickDiff(ANow, AThen: Cardinal): Cardinal;
begin
  Result := Cardinal(ANow - AThen);
end;

{ TAtemWorkerThread }

constructor TAtemWorkerThread.Create(AService: TAtemSwitcherService;
  const AHost: string; APort, ASeed: Integer);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FService := AService;
  FHost := Trim(AHost);
  if APort <= 0 then
    FPort := ATEM_DEFAULT_PORT
  else
    FPort := APort;
  FSessionID := NovoSessionID(ASeed);
  FLocalPacketID := 0;
  ResetRemoteSeq(False);
  FillChar(FPendingAcks, SizeOf(FPendingAcks), 0);
  Resume;
end;

procedure TAtemWorkerThread.ResetRemoteSeq(AInicializado: Boolean);
begin
  FLastAckedRemoteID := 0;
  FHasRemoteSeq := AInicializado;
  FGapSinceTick := 0;
end;

function TAtemWorkerThread.NovoSessionID(ASeed: Integer): Word;
var
  V: Cardinal;
begin
  V := Cardinal($1337) + Cardinal(ASeed * 173) + (GetTickCount and $0FFF);
  Result := Word(V and $7FFF);
  if Result = 0 then
    Result := $1337;
end;

procedure TAtemWorkerThread.SafeSend(Udp: TIdUDPClient; var Buf; Len: Integer);
begin
  if (Udp = nil) or (Len <= 0) then Exit;
  try
    Udp.SendBuffer(Buf, Len);
  except
    on E: Exception do
    begin
      // Ignora erro transitorio de datagrama; o watchdog trata timeout/reconexao
    end;
  end;
end;

procedure TAtemWorkerThread.SendHandshake(Udp: TIdUDPClient);
var
  Pkt: array[0..19] of Byte;
begin
  FillChar(Pkt, SizeOf(Pkt), 0);
  Pkt[0] := $10; // Flag: Connect / Hello
  Pkt[1] := $14; // Tamanho: 20 bytes
  Pkt[2] := Hi(FSessionID);
  Pkt[3] := Lo(FSessionID);
  Pkt[12] := $01; // Opcode Hello
  SafeSend(Udp, Pkt[0], 20);
end;

procedure TAtemWorkerThread.SendAck(Udp: TIdUDPClient; AAckPacketID: Word);
var
  Pkt: array[0..11] of Byte;
begin
  FillChar(Pkt, SizeOf(Pkt), 0);
  Pkt[0] := $80; // Flag: ACK
  Pkt[1] := $0C; // Tamanho: 12 bytes
  Pkt[2] := Hi(FSessionID);
  Pkt[3] := Lo(FSessionID);
  Pkt[4] := Hi(AAckPacketID);
  Pkt[5] := Lo(AAckPacketID);
  SafeSend(Udp, Pkt[0], 12);
end;

procedure TAtemWorkerThread.RegistrarPendingAck(APacketID: Word;
  const Pkt: array of Byte; Len: Integer);
var
  I, Slot: Integer;
  OldestTick: Cardinal;
begin
  if (Len <= 0) or (Len > 24) then Exit;
  Slot := -1;
  for I := Low(FPendingAcks) to High(FPendingAcks) do
  begin
    if not FPendingAcks[I].Active then
    begin
      Slot := I;
      Break;
    end;
  end;
  if Slot < 0 then
  begin
    Slot := 0;
    OldestTick := FPendingAcks[0].SentTick;
    for I := 1 to High(FPendingAcks) do
    begin
      if FPendingAcks[I].SentTick < OldestTick then
      begin
        OldestTick := FPendingAcks[I].SentTick;
        Slot := I;
      end;
    end;
  end;

  FPendingAcks[Slot].Active := True;
  FPendingAcks[Slot].PacketID := APacketID;
  FPendingAcks[Slot].Len := Len;
  Move(Pkt[0], FPendingAcks[Slot].Data[0], Len);
  FPendingAcks[Slot].SentTick := GetTickCount;
  FPendingAcks[Slot].Retries := 0;
end;

procedure TAtemWorkerThread.ConfirmarPendingAck(AAckID: Word);
var
  I: Integer;
  Ack15, Pkt15: Word;
begin
  Ack15 := AAckID and $7FFF;
  for I := Low(FPendingAcks) to High(FPendingAcks) do
  begin
    if FPendingAcks[I].Active then
    begin
      Pkt15 := FPendingAcks[I].PacketID and $7FFF;
      if (Ack15 = Pkt15) or
         (((Ack15 - Pkt15) and $7FFF) < $4000) then
        FPendingAcks[I].Active := False;
    end;
  end;
end;

procedure TAtemWorkerThread.RetransmitirPendingAcks(Udp: TIdUDPClient; NowTick: Cardinal);
var
  I: Integer;
begin
  for I := Low(FPendingAcks) to High(FPendingAcks) do
  begin
    if FPendingAcks[I].Active then
    begin
      if SafeTickDiff(NowTick, FPendingAcks[I].SentTick) >= 200 then
      begin
        if FPendingAcks[I].Retries < 2 then
        begin
          FPendingAcks[I].Data[0] := (FPendingAcks[I].Data[0] and $07) or $28; // AckRequest + Retransmit
          SafeSend(Udp, FPendingAcks[I].Data[0], FPendingAcks[I].Len);
          Inc(FPendingAcks[I].Retries);
          FPendingAcks[I].SentTick := NowTick;
        end
        else
          FPendingAcks[I].Active := False;
      end;
    end;
  end;
end;

procedure TAtemWorkerThread.SendDskAuto(Udp: TIdUDPClient; ADskIndex: Byte);
var
  Pkt: array[0..23] of Byte;
begin
  FLocalPacketID := (FLocalPacketID + 1) and $7FFF;
  if FLocalPacketID = 0 then
    FLocalPacketID := 1;
  FillChar(Pkt, SizeOf(Pkt), 0);

  // Cabecalho UDP ATEM (12 bytes)
  Pkt[0] := $08; // Flag: ACK Request
  Pkt[1] := $18; // Tamanho Total: 24 bytes
  Pkt[2] := Hi(FSessionID);
  Pkt[3] := Lo(FSessionID);
  Pkt[10] := Hi(FLocalPacketID);
  Pkt[11] := Lo(FLocalPacketID);

  // Cabecalho do comando interno (8 bytes)
  Pkt[12] := $00;
  Pkt[13] := $0C; // Tamanho do comando: 12 bytes
  Pkt[16] := Ord('D');
  Pkt[17] := Ord('D');
  Pkt[18] := Ord('s');
  Pkt[19] := Ord('A');

  // Payload do DDsA (4 bytes)
  Pkt[20] := ADskIndex; // 0 = DSK 1, 1 = DSK 2
  SafeSend(Udp, Pkt[0], 24);
  RegistrarPendingAck(FLocalPacketID, Pkt, 24);
end;

procedure TAtemWorkerThread.SendDskOnAir(Udp: TIdUDPClient; ADskIndex: Byte; AOnAir: Boolean);
var
  Pkt: array[0..23] of Byte;
begin
  FLocalPacketID := (FLocalPacketID + 1) and $7FFF;
  if FLocalPacketID = 0 then
    FLocalPacketID := 1;
  FillChar(Pkt, SizeOf(Pkt), 0);

  // Cabecalho UDP ATEM (12 bytes)
  Pkt[0] := $08; // Flag: ACK Request
  Pkt[1] := $18; // Tamanho Total: 24 bytes
  Pkt[2] := Hi(FSessionID);
  Pkt[3] := Lo(FSessionID);
  Pkt[10] := Hi(FLocalPacketID);
  Pkt[11] := Lo(FLocalPacketID);

  // Cabecalho do comando interno (8 bytes)
  Pkt[12] := $00;
  Pkt[13] := $0C; // Tamanho do comando: 12 bytes
  Pkt[16] := Ord('C');
  Pkt[17] := Ord('D');
  Pkt[18] := Ord('s');
  Pkt[19] := Ord('L');

  // Payload do CDsL (4 bytes)
  Pkt[20] := ADskIndex; // 0 = DSK 1, 1 = DSK 2
  if AOnAir then
    Pkt[21] := $01
  else
    Pkt[21] := $00;
  SafeSend(Udp, Pkt[0], 24);
  RegistrarPendingAck(FLocalPacketID, Pkt, 24);
end;

procedure TAtemWorkerThread.ParseCommands(const Buf: array of Byte; Len: Integer);
var
  Offset, CmdLen, I: Integer;
  CmdName, ProdName: string;
  DskIdx, FramesRem: Byte;
  OnAir, InTrans, AutoTrans: Boolean;
  Maj, MinVer: Word;
begin
  Offset := 12;
  while (Offset + 8) <= Len do
  begin
    CmdLen := (Integer(Buf[Offset]) shl 8) or Integer(Buf[Offset + 1]);
    if (CmdLen < 8) or ((Offset + CmdLen) > Len) then
      Break;

    SetLength(CmdName, 4);
    CmdName[1] := Chr(Buf[Offset + 4]);
    CmdName[2] := Chr(Buf[Offset + 5]);
    CmdName[3] := Chr(Buf[Offset + 6]);
    CmdName[4] := Chr(Buf[Offset + 7]);

    if (CmdName = 'DskS') and (CmdLen >= 12) then
    begin
      DskIdx := Buf[Offset + 8];
      OnAir := Buf[Offset + 9] = 1;
      InTrans := Buf[Offset + 10] = 1;
      AutoTrans := Buf[Offset + 11] = 1;
      if CmdLen >= 13 then
        FramesRem := Buf[Offset + 12]
      else
        FramesRem := 0;
      if DskIdx < ATEM_MAX_DSK then
        FService.AtualizarEstadoDSK(DskIdx, OnAir, InTrans, AutoTrans, FramesRem);
    end
    else if (CmdName = '_pin') and (CmdLen > 8) then
    begin
      ProdName := '';
      for I := Offset + 8 to Offset + CmdLen - 1 do
      begin
        if Buf[I] = 0 then Break;
        ProdName := ProdName + Chr(Buf[I]);
      end;
      ProdName := Trim(ProdName);
      if ProdName <> '' then
        FService.AtualizarMetadadosSwitcher(ProdName, 0, 0);
    end
    else if (CmdName = '_ver') and (CmdLen >= 12) then
    begin
      Maj := (Word(Buf[Offset + 8]) shl 8) or Word(Buf[Offset + 9]);
      MinVer := (Word(Buf[Offset + 10]) shl 8) or Word(Buf[Offset + 11]);
      FService.AtualizarMetadadosSwitcher('', Maj, MinVer);
    end;

    Inc(Offset, CmdLen);
  end;
end;

procedure TAtemWorkerThread.Execute;
var
  Udp: TIdUDPClient;
  Buf: array[0..8191] of Byte;
  PeerIP: string;
  PeerPort, RecvLen, TimeoutMs, BurstCount, PktLen, EffLen, I: Integer;
  Flags: Byte;
  InSession, AckID, RemoteID, SeqDiff: Word;
  NowTick, LastPacketTick, LastHelloTick: Cardinal;
  HelloAttempts, SeedCounter: Integer;
  LocalState: TAtemConnectionState;
  Cmds: TAtemCommandArray;
  ProcessarPayload: Boolean;
begin
  if FHost = '' then
  begin
    FService.AtualizarEstadoConexao(acsError, 'IP do ATEM n'#227'o configurado.', True);
    Exit;
  end;

  SeedCounter := 1;
  LocalState := acsConnecting;
  FService.AtualizarEstadoConexao(acsConnecting, '', True);

  Udp := TIdUDPClient.Create(nil);
  try
    Udp.Host := FHost;
    Udp.Port := FPort;
    Udp.BufferSize := 8192;
    try
      Udp.Active := True;
    except
      on E: Exception do
      begin
        FService.AtualizarEstadoConexao(acsError, E.Message, True);
        Exit;
      end;
    end;

    LastHelloTick := GetTickCount;
    LastPacketTick := LastHelloTick;
    HelloAttempts := 1;
    SendHandshake(Udp);

    while not Terminated do
    begin
      BurstCount := 0;
      TimeoutMs := 25;

      while (not Terminated) and (BurstCount < 32) do
      begin
        PeerIP := '';
        PeerPort := 0;
        try
          RecvLen := Udp.ReceiveBuffer(Buf[0], SizeOf(Buf), PeerIP, PeerPort, TimeoutMs);
        except
          RecvLen := -1;
        end;

        if RecvLen < 12 then
          Break;

        Inc(BurstCount);
        TimeoutMs := 1;

        Flags := Buf[0] and $F8;
        PktLen := (Integer(Buf[0] and $07) shl 8) or Integer(Buf[1]);
        if PktLen < 12 then
          Continue;
        EffLen := Min(RecvLen, PktLen);
        if EffLen < 12 then
          Continue;

        InSession := (Word(Buf[2]) shl 8) or Word(Buf[3]);
        AckID := (Word(Buf[4]) shl 8) or Word(Buf[5]);
        RemoteID := (Word(Buf[10]) shl 8) or Word(Buf[11]);

        NowTick := GetTickCount;
        LastPacketTick := NowTick;

        if (Flags and $80) <> 0 then
          ConfirmarPendingAck(AckID);

        if (Flags and $10) <> 0 then
        begin
          // Pacote de controle Hello / SYN-ACK / Rejeicao
          if EffLen >= 13 then
          begin
            if (Buf[12] = $02) or (Buf[12] = $04) then
            begin
              FSessionID := InSession;
              ResetRemoteSeq(True);
              SendAck(Udp, 0);
              if LocalState <> acsConnected then
              begin
                LocalState := acsConnected;
                FService.AtualizarEstadoConexao(acsConnected, '', False);
              end;
            end
            else if Buf[12] = $03 then
            begin
              LocalState := acsRejectedFull;
              LastHelloTick := NowTick;
              FService.AtualizarEstadoConexao(acsRejectedFull,
                'ATEM atingiu o limite m'#225'ximo de conex'#245'es simult'#226'neas.', True);
            end;
          end;
        end
        else
        begin
          if InSession <> 0 then
            FSessionID := InSession;

          ProcessarPayload := True;

          if (Flags and $08) <> 0 then
          begin
            RemoteID := RemoteID and $7FFF;
            if RemoteID = 0 then
            begin
              SendAck(Udp, 0);
            end
            else if not FHasRemoteSeq then
            begin
              FLastAckedRemoteID := RemoteID;
              FHasRemoteSeq := True;
              FGapSinceTick := 0;
              SendAck(Udp, FLastAckedRemoteID);
            end
            else
            begin
              SeqDiff := (RemoteID - FLastAckedRemoteID) and $7FFF;
              if (SeqDiff = 1) or
                 ((FLastAckedRemoteID = $7FFF) and (RemoteID = 1)) then
              begin
                // Pacote exatamente na sequencia esperada
                FLastAckedRemoteID := RemoteID;
                FGapSinceTick := 0;
                SendAck(Udp, FLastAckedRemoteID);
              end
              else if (SeqDiff = 0) or (SeqDiff >= $4000) then
              begin
                // Pacote duplicado ou ja confirmado anteriormente
                SendAck(Udp, FLastAckedRemoteID);
                ProcessarPayload := False;
              end
              else
              begin
                // Lacuna detectada: pacote(s) anterior(es) perdido(s) em transito.
                // Nao avanca o ACK cumulativo para forcar o ATEM a retransmitir a lacuna.
                if FGapSinceTick = 0 then
                  FGapSinceTick := NowTick;

                if SafeTickDiff(NowTick, FGapSinceTick) >= 1200 then
                begin
                  // Failsafe: se o switcher nao retransmitir em 1,2s, sincroniza para evitar travamento
                  FLastAckedRemoteID := RemoteID;
                  FGapSinceTick := 0;
                  SendAck(Udp, FLastAckedRemoteID);
                end
                else
                begin
                  SendAck(Udp, FLastAckedRemoteID);
                  ProcessarPayload := False;
                end;
              end;
            end;
          end;

          if LocalState <> acsConnected then
          begin
            LocalState := acsConnected;
            FService.AtualizarEstadoConexao(acsConnected, '', False);
          end;

          if ProcessarPayload and (EffLen > 12) then
            ParseCommands(Buf, EffLen);
        end;
      end;

      if Terminated then
        Break;

      NowTick := GetTickCount;

      if LocalState = acsConnected then
      begin
        if FService.RetirarComandosPendentes(Cmds) > 0 then
        begin
          for I := 0 to High(Cmds) do
          begin
            case Cmds[I].Kind of
              ackDskAuto:
                SendDskAuto(Udp, Cmds[I].DskIndex);
              ackDskOnAir:
                SendDskOnAir(Udp, Cmds[I].DskIndex, Cmds[I].OnAir);
            end;
          end;
        end;

        RetransmitirPendingAcks(Udp, NowTick);

        if SafeTickDiff(NowTick, LastPacketTick) >= 4500 then
        begin
          Inc(SeedCounter);
          FSessionID := NovoSessionID(SeedCounter);
          FLocalPacketID := 0;
          ResetRemoteSeq(False);
          FillChar(FPendingAcks, SizeOf(FPendingAcks), 0);
          LocalState := acsConnecting;
          HelloAttempts := 1;
          LastHelloTick := NowTick;
          LastPacketTick := NowTick;
          FService.AtualizarEstadoConexao(acsConnecting, '', True);
          SendHandshake(Udp);
        end;
      end
      else if LocalState = acsRejectedFull then
      begin
        if SafeTickDiff(NowTick, LastHelloTick) >= 5000 then
        begin
          Inc(SeedCounter);
          FSessionID := NovoSessionID(SeedCounter);
          FLocalPacketID := 0;
          ResetRemoteSeq(False);
          FillChar(FPendingAcks, SizeOf(FPendingAcks), 0);
          LocalState := acsConnecting;
          HelloAttempts := 1;
          LastHelloTick := NowTick;
          FService.AtualizarEstadoConexao(acsConnecting, '', True);
          SendHandshake(Udp);
        end;
      end
      else if LocalState = acsConnecting then
      begin
        if SafeTickDiff(NowTick, LastHelloTick) >= 1000 then
        begin
          Inc(HelloAttempts);
          LastHelloTick := NowTick;
          if HelloAttempts > 5 then
          begin
            LocalState := acsError;
            FService.AtualizarEstadoConexao(acsError,
              Format('Sem resposta do ATEM em %s:%d.', [FHost, FPort]), True);
          end
          else
            SendHandshake(Udp);
        end;
      end
      else if LocalState = acsError then
      begin
        if SafeTickDiff(NowTick, LastHelloTick) >= 4000 then
        begin
          Inc(SeedCounter);
          FSessionID := NovoSessionID(SeedCounter);
          FLocalPacketID := 0;
          ResetRemoteSeq(False);
          FillChar(FPendingAcks, SizeOf(FPendingAcks), 0);
          LocalState := acsConnecting;
          HelloAttempts := 1;
          LastHelloTick := NowTick;
          SendHandshake(Udp);
        end;
      end;
    end;
  finally
    try
      Udp.Active := False;
    except
    end;
    Udp.Free;
  end;
end;

{ TAtemSwitcherService }

constructor TAtemSwitcherService.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FListeners := TList.Create;
  FNotifyWnd := Classes.AllocateHWnd(NotifyWndProc);
  FWorker := nil;
  FSessionGen := 0;
  FShuttingDown := False;
  FillChar(FSnapshot, SizeOf(FSnapshot), 0);
  FSnapshot.ConnState := acsDisconnected;
  FSnapshot.Port := ATEM_DEFAULT_PORT;
  CarregarConfig;
end;

destructor TAtemSwitcherService.Destroy;
begin
  FinalizarAoEncerrar;
  FreeAndNil(FListeners);
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TAtemSwitcherService.ResolverIniPath: string;
begin
  if (dmDados <> nil) and (Trim(dmDados.IniFileName) <> '') then
    Result := dmDados.IniFileName
  else
    Result := ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini';
end;

procedure TAtemSwitcherService.CarregarConfig;
var
  Ini: TIniFile;
  AcaoStr: string;
  DskIdx, PortaCfg: Integer;
begin
  FLock.Enter;
  try
    FConfig.Host := '';
    FConfig.Port := ATEM_DEFAULT_PORT;
    FConfig.DskIndex := 0;
    FConfig.AutoConectar := False;
    FConfig.AcaoPadrao := adamAuto;

    Ini := TIniFile.Create(ResolverIniPath);
    try
      FConfig.Host := Trim(Ini.ReadString('ATEM', 'Host', ''));
      PortaCfg := Ini.ReadInteger('ATEM', 'Port', ATEM_DEFAULT_PORT);
      if (PortaCfg > 0) and (PortaCfg <= 65535) then
        FConfig.Port := PortaCfg;
      DskIdx := Ini.ReadInteger('ATEM', 'DskIndex', 0);
      if (DskIdx >= 0) and (DskIdx < ATEM_MAX_DSK) then
        FConfig.DskIndex := Byte(DskIdx);
      FConfig.AutoConectar := Ini.ReadInteger('ATEM', 'AutoConectar', 0) <> 0;
      AcaoStr := UpperCase(Trim(Ini.ReadString('ATEM', 'AcaoPadrao', 'AUTO')));
      if AcaoStr = 'ONAIR' then
        FConfig.AcaoPadrao := adamOnAir
      else
        FConfig.AcaoPadrao := adamAuto;
    finally
      Ini.Free;
    end;

    FSnapshot.Host := FConfig.Host;
    FSnapshot.Port := FConfig.Port;
    FSnapshot.DskIndex := FConfig.DskIndex;
  finally
    FLock.Leave;
  end;
end;

procedure TAtemSwitcherService.SalvarConfig(const ACfg: TAtemConfig;
  AReconectarSeAtivo: Boolean);
var
  Ini: TIniFile;
  NormCfg: TAtemConfig;
  HostOuPortaMudou, WorkerAtivo: Boolean;
begin
  NormCfg := ACfg;
  NormCfg.Host := Trim(NormCfg.Host);
  if (NormCfg.Port <= 0) or (NormCfg.Port > 65535) then
    NormCfg.Port := ATEM_DEFAULT_PORT;
  if NormCfg.DskIndex >= ATEM_MAX_DSK then
    NormCfg.DskIndex := 0;

  FLock.Enter;
  try
    HostOuPortaMudou := (not SameText(FConfig.Host, NormCfg.Host)) or
                        (FConfig.Port <> NormCfg.Port);
    FConfig := NormCfg;
    FSnapshot.Host := FConfig.Host;
    FSnapshot.Port := FConfig.Port;
    FSnapshot.DskIndex := FConfig.DskIndex;
    WorkerAtivo := (FWorker <> nil);
  finally
    FLock.Leave;
  end;

  Ini := TIniFile.Create(ResolverIniPath);
  try
    Ini.WriteString('ATEM', 'Host', NormCfg.Host);
    Ini.WriteInteger('ATEM', 'Port', NormCfg.Port);
    Ini.WriteInteger('ATEM', 'DskIndex', NormCfg.DskIndex);
    Ini.WriteInteger('ATEM', 'AutoConectar', Ord(NormCfg.AutoConectar));
    if NormCfg.AcaoPadrao = adamOnAir then
      Ini.WriteString('ATEM', 'AcaoPadrao', 'ONAIR')
    else
      Ini.WriteString('ATEM', 'AcaoPadrao', 'AUTO');
  finally
    Ini.Free;
  end;

  if HostOuPortaMudou and WorkerAtivo then
  begin
    if (NormCfg.Host <> '') and AReconectarSeAtivo then
      Reconectar
    else
      Desconectar;
  end
  else if (not WorkerAtivo) and AReconectarSeAtivo and NormCfg.AutoConectar and (NormCfg.Host <> '') then
    Conectar
  else
    PostarMudancaEstado;
end;

function TAtemSwitcherService.ObterConfig: TAtemConfig;
begin
  FLock.Enter;
  try
    Result := FConfig;
  finally
    FLock.Leave;
  end;
end;

procedure TAtemSwitcherService.ObterSnapshot(out ASnap: TAtemSnapshot);
begin
  FLock.Enter;
  try
    ASnap := FSnapshot;
  finally
    FLock.Leave;
  end;
end;

function TAtemSwitcherService.EstaConectado: Boolean;
begin
  FLock.Enter;
  try
    Result := FSnapshot.ConnState = acsConnected;
  finally
    FLock.Leave;
  end;
end;

procedure TAtemSwitcherService.PararWorker;
var
  W: TThread;
  I: Integer;
begin
  W := FWorker;
  FWorker := nil;
  if W <> nil then
  begin
    W.Terminate;
    W.WaitFor;
    W.Free;
  end;

  FLock.Enter;
  try
    SetLength(FCommands, 0);
    FSnapshot.ConnState := acsDisconnected;
    FSnapshot.ProductName := '';
    FSnapshot.ProtocolMajor := 0;
    FSnapshot.ProtocolMinor := 0;
    FSnapshot.LastError := '';
    for I := 0 to ATEM_MAX_DSK - 1 do
      FillChar(FSnapshot.Dsk[I], SizeOf(TAtemDskState), 0);
  finally
    FLock.Leave;
  end;
end;

procedure TAtemSwitcherService.IniciarWorker;
var
  HostCopy: string;
  PortCopy, SeedCopy: Integer;
begin
  if FShuttingDown then Exit;
  if FWorker <> nil then Exit;

  FLock.Enter;
  try
    HostCopy := Trim(FConfig.Host);
    PortCopy := FConfig.Port;
    Inc(FSessionGen);
    SeedCopy := FSessionGen;
    FSnapshot.Host := HostCopy;
    FSnapshot.Port := PortCopy;
    FSnapshot.DskIndex := FConfig.DskIndex;
    if HostCopy = '' then
    begin
      FSnapshot.ConnState := acsError;
      FSnapshot.LastError := 'IP do ATEM n'#227'o configurado.';
      Exit;
    end;
    FSnapshot.ConnState := acsConnecting;
    FSnapshot.LastError := '';
  finally
    FLock.Leave;
  end;

  if HostCopy <> '' then
    FWorker := TAtemWorkerThread.Create(Self, HostCopy, PortCopy, SeedCopy);
  PostarMudancaEstado;
end;

procedure TAtemSwitcherService.Conectar;
begin
  if FShuttingDown then Exit;
  if FWorker <> nil then
  begin
    if WaitForSingleObject(FWorker.Handle, 0) = WAIT_OBJECT_0 then
      PararWorker
    else
      Exit;
  end;
  IniciarWorker;
end;

procedure TAtemSwitcherService.ConectarSeConfigurado;
var
  Cfg: TAtemConfig;
begin
  if FShuttingDown then Exit;
  if FWorker <> nil then Exit;
  Cfg := ObterConfig;
  if Cfg.AutoConectar and (Trim(Cfg.Host) <> '') then
    Conectar;
end;

procedure TAtemSwitcherService.Desconectar;
begin
  PararWorker;
  PostarMudancaEstado;
end;

procedure TAtemSwitcherService.Reconectar;
begin
  PararWorker;
  if not FShuttingDown then
    IniciarWorker
  else
    PostarMudancaEstado;
end;

function TAtemSwitcherService.EnfileirarComando(AKind: TAtemCommandKind;
  ADskIndex: Byte; AOnAir: Boolean): Boolean;
var
  N: Integer;
begin
  Result := False;
  if FShuttingDown or (ADskIndex >= ATEM_MAX_DSK) then Exit;

  FLock.Enter;
  try
    if FSnapshot.ConnState <> acsConnected then
      Exit;
    N := Length(FCommands);
    SetLength(FCommands, N + 1);
    FCommands[N].Kind := AKind;
    FCommands[N].DskIndex := ADskIndex;
    FCommands[N].OnAir := AOnAir;
    Result := True;
  finally
    FLock.Leave;
  end;
end;

function TAtemSwitcherService.ExecutarDSKAuto(ADskIndex: Integer): Boolean;
var
  Idx: Byte;
begin
  if ADskIndex < 0 then
    Idx := ObterConfig.DskIndex
  else if ADskIndex < ATEM_MAX_DSK then
    Idx := Byte(ADskIndex)
  else
  begin
    Result := False;
    Exit;
  end;
  Result := EnfileirarComando(ackDskAuto, Idx, False);
end;

function TAtemSwitcherService.DefinirDSKOnAir(AOnAir: Boolean; ADskIndex: Integer): Boolean;
var
  Idx: Byte;
begin
  if ADskIndex < 0 then
    Idx := ObterConfig.DskIndex
  else if ADskIndex < ATEM_MAX_DSK then
    Idx := Byte(ADskIndex)
  else
  begin
    Result := False;
    Exit;
  end;
  Result := EnfileirarComando(ackDskOnAir, Idx, AOnAir);
end;

function TAtemSwitcherService.AlternarDSKOnAir(ADskIndex: Integer): Boolean;
var
  Idx: Byte;
  TargetOnAir: Boolean;
begin
  Result := False;
  if FShuttingDown then Exit;

  FLock.Enter;
  try
    if ADskIndex < 0 then
      Idx := FConfig.DskIndex
    else if ADskIndex < ATEM_MAX_DSK then
      Idx := Byte(ADskIndex)
    else
      Exit;

    if FSnapshot.ConnState <> acsConnected then
      Exit;

    TargetOnAir := not FSnapshot.Dsk[Idx].OnAir;
  finally
    FLock.Leave;
  end;

  Result := DefinirDSKOnAir(TargetOnAir, Idx);
end;

function TAtemSwitcherService.ExecutarBotaoPrincipal(AOwnerDialog: TComponent): Boolean;
var
  Cfg: TAtemConfig;
  Snap: TAtemSnapshot;
begin
  Cfg := ObterConfig;
  if Trim(Cfg.Host) = '' then
  begin
    Result := EditarConfigAtemModal(AOwnerDialog);
    Exit;
  end;

  ObterSnapshot(Snap);
  case Snap.ConnState of
    acsConnected:
      begin
        if Cfg.AcaoPadrao = adamOnAir then
          Result := AlternarDSKOnAir(Cfg.DskIndex)
        else
          Result := ExecutarDSKAuto(Cfg.DskIndex);
      end;
    acsConnecting:
      Result := True;
  else
    begin
      Conectar;
      Result := True;
    end;
  end;
end;

procedure TAtemSwitcherService.PostarMudancaEstado;
begin
  if (not FShuttingDown) and (FNotifyWnd <> 0) then
    PostMessage(FNotifyWnd, WM_ATEM_STATE_CHANGED, 0, 0);
end;

function TAtemSwitcherService.RetirarComandosPendentes(out ACmds: TAtemCommandArray): Integer;
begin
  FLock.Enter;
  try
    ACmds := FCommands;
    SetLength(FCommands, 0);
    Result := Length(ACmds);
  finally
    FLock.Leave;
  end;
end;

procedure TAtemSwitcherService.AtualizarEstadoConexao(ANewState: TAtemConnectionState;
  const ALastErr: string; ALimparDsk: Boolean);
var
  Changed: Boolean;
  I: Integer;
begin
  Changed := False;
  FLock.Enter;
  try
    if (FSnapshot.ConnState <> ANewState) or (FSnapshot.LastError <> ALastErr) then
    begin
      FSnapshot.ConnState := ANewState;
      FSnapshot.LastError := ALastErr;
      Changed := True;
    end;
    if ALimparDsk then
    begin
      for I := 0 to ATEM_MAX_DSK - 1 do
      begin
        if FSnapshot.Dsk[I].Known then
          Changed := True;
        FillChar(FSnapshot.Dsk[I], SizeOf(TAtemDskState), 0);
      end;
      if ANewState = acsDisconnected then
      begin
        FSnapshot.ProductName := '';
        FSnapshot.ProtocolMajor := 0;
        FSnapshot.ProtocolMinor := 0;
      end;
    end;
  finally
    FLock.Leave;
  end;

  if Changed then
    PostarMudancaEstado;
end;

procedure TAtemSwitcherService.AtualizarMetadadosSwitcher(const AProductName: string;
  AMajor, AMinor: Word);
var
  Changed: Boolean;
begin
  Changed := False;
  FLock.Enter;
  try
    if (AProductName <> '') and (FSnapshot.ProductName <> AProductName) then
    begin
      FSnapshot.ProductName := AProductName;
      Changed := True;
    end;
    if ((AMajor <> 0) or (AMinor <> 0)) and
       ((FSnapshot.ProtocolMajor <> AMajor) or (FSnapshot.ProtocolMinor <> AMinor)) then
    begin
      FSnapshot.ProtocolMajor := AMajor;
      FSnapshot.ProtocolMinor := AMinor;
      Changed := True;
    end;
  finally
    FLock.Leave;
  end;

  if Changed then
    PostarMudancaEstado;
end;

procedure TAtemSwitcherService.AtualizarEstadoDSK(ADskIndex: Byte;
  AOnAir, AInTrans, AIsAutoTrans: Boolean; AFramesRem: Byte);
var
  Changed: Boolean;
begin
  if ADskIndex >= ATEM_MAX_DSK then Exit;
  Changed := False;

  FLock.Enter;
  try
    if (not FSnapshot.Dsk[ADskIndex].Known) or
       (FSnapshot.Dsk[ADskIndex].OnAir <> AOnAir) or
       (FSnapshot.Dsk[ADskIndex].InTransition <> AInTrans) or
       (FSnapshot.Dsk[ADskIndex].IsAutoTransitioning <> AIsAutoTrans) or
       (FSnapshot.Dsk[ADskIndex].FramesRemaining <> AFramesRem) then
    begin
      FSnapshot.Dsk[ADskIndex].Known := True;
      FSnapshot.Dsk[ADskIndex].OnAir := AOnAir;
      FSnapshot.Dsk[ADskIndex].InTransition := AInTrans;
      FSnapshot.Dsk[ADskIndex].IsAutoTransitioning := AIsAutoTrans;
      FSnapshot.Dsk[ADskIndex].FramesRemaining := AFramesRem;
      Changed := True;
    end;
  finally
    FLock.Leave;
  end;

  if Changed then
    PostarMudancaEstado;
end;

procedure TAtemSwitcherService.NotifyWndProc(var Msg: TMessage);
begin
  if Msg.Msg = WM_ATEM_STATE_CHANGED then
  begin
    DispararListeners;
    Msg.Result := 0;
  end
  else
    Msg.Result := DefWindowProc(FNotifyWnd, Msg.Msg, Msg.WParam, Msg.LParam);
end;

procedure TAtemSwitcherService.DispararListeners;
var
  SnapshotEvts: array of TNotifyEvent;
  I, Cnt: Integer;
  M: TMethod;
begin
  if FShuttingDown or (FListeners = nil) then Exit;
  Cnt := FListeners.Count;
  if Cnt = 0 then Exit;

  SetLength(SnapshotEvts, Cnt);
  for I := 0 to Cnt - 1 do
  begin
    M := PMethod(FListeners[I])^;
    SnapshotEvts[I] := TNotifyEvent(M);
  end;

  for I := 0 to Cnt - 1 do
  begin
    if FShuttingDown then Break;
    try
      if Assigned(SnapshotEvts[I]) then
        SnapshotEvts[I](Self);
    except
    end;
  end;
end;

procedure TAtemSwitcherService.AdicionarListener(AEvent: TNotifyEvent);
var
  I: Integer;
  PM: PMethod;
begin
  if FShuttingDown or (not Assigned(AEvent)) or (FListeners = nil) then Exit;
  for I := 0 to FListeners.Count - 1 do
  begin
    PM := PMethod(FListeners[I]);
    if (PM^.Code = TMethod(AEvent).Code) and (PM^.Data = TMethod(AEvent).Data) then
      Exit;
  end;
  New(PM);
  PM^ := TMethod(AEvent);
  FListeners.Add(PM);
end;

procedure TAtemSwitcherService.RemoverListener(AEvent: TNotifyEvent);
var
  I: Integer;
  PM: PMethod;
begin
  if (not Assigned(AEvent)) or (FListeners = nil) then Exit;
  for I := FListeners.Count - 1 downto 0 do
  begin
    PM := PMethod(FListeners[I]);
    if (PM^.Code = TMethod(AEvent).Code) and (PM^.Data = TMethod(AEvent).Data) then
    begin
      Dispose(PM);
      FListeners.Delete(I);
    end;
  end;
end;

procedure TAtemSwitcherService.FinalizarAoEncerrar;
var
  I: Integer;
  PM: PMethod;
begin
  if FShuttingDown then Exit;
  FShuttingDown := True;
  PararWorker;

  if FListeners <> nil then
  begin
    for I := FListeners.Count - 1 downto 0 do
    begin
      PM := PMethod(FListeners[I]);
      Dispose(PM);
    end;
    FListeners.Clear;
  end;

  if FNotifyWnd <> 0 then
  begin
    Classes.DeallocateHWnd(FNotifyWnd);
    FNotifyWnd := 0;
  end;
end;

{ Modal de Configuracao ATEM }

type
  TAtemCfgForm = class(TForm)
  private
    EdtHost: TWebEdit;
    EdtPort: TWebEdit;
    CboDsk: TWebComboBox;
    CboAcao: TWebComboBox;
    ChkAuto: TWebToggle;
    procedure BtnOkClick(Sender: TObject);
  end;

procedure TAtemCfgForm.BtnOkClick(Sender: TObject);
var
  H: string;
  P: Integer;
begin
  H := Trim(EdtHost.Text);
  if H = '' then
  begin
    WebAlerta('Informe o endere'#231'o IP ou hostname do ATEM Switcher.', 'Campo Obrigat'#243'rio', wdkWarning);
    if EdtHost.CanFocus then EdtHost.SetFocus;
    Exit;
  end;

  P := StrToIntDef(Trim(EdtPort.Text), -1);
  if (P <= 0) or (P > 65535) then
  begin
    WebAlerta('Informe uma porta UDP v'#225'lida (padr'#227'o: 9910).', 'Porta Inv'#225'lida', wdkWarning);
    if EdtPort.CanFocus then EdtPort.SetFocus;
    Exit;
  end;

  ModalResult := mrOk;
end;

function EditarConfigAtemModal(AOwner: TComponent): Boolean;
var
  Frm: TAtemCfgForm;
  PnlBody: TWebPanel;
  LblTit, LblSub, LblIp, LblPort, LblDsk, LblAcao: TWebLabel;
  BtnCancel, BtnOk: TWebButton;
  Cfg, NovoCfg: TAtemConfig;
begin
  Result := False;
  Cfg := AtemSwitcher.ObterConfig;

  Frm := TAtemCfgForm.CreateNew(nil);
  try
    Frm.Caption := 'Configurar ATEM Switcher (DSK UDP)';
    Frm.BorderStyle := bsDialog;
    Frm.Position := poScreenCenter;
    Frm.ClientWidth := 464;
    Frm.ClientHeight := 348;
    Frm.Color := CLR_APP_BG;
    Frm.Font.Name := ObterNomeFonte;
    Frm.Font.Size := 9;

    PnlBody := TWebPanel.Create(Frm);
    PnlBody.Parent := Frm;
    PnlBody.Align := alClient;
    PnlBody.PanelRole := wprSurface;
    PnlBody.Color := clWhite;

    LblTit := TWebLabel.Create(Frm);
    LblTit.Parent := PnlBody;
    LblTit.SetBounds(24, 18, 416, 22);
    LblTit.LabelStyle := wlsTitle;
    LblTit.Font.Size := 12;
    LblTit.Font.Style := [fsBold];
    LblTit.Caption := 'Blackmagic ATEM Switcher';

    LblSub := TWebLabel.Create(Frm);
    LblSub.Parent := PnlBody;
    LblSub.SetBounds(24, 42, 416, 18);
    LblSub.LabelStyle := wlsMuted;
    LblSub.Font.Size := 8;
    LblSub.Caption := 'Configure o IP na rede local para controlar o Downstream Key (UDP 9910).';

    LblIp := TWebLabel.Create(Frm);
    LblIp.Parent := PnlBody;
    LblIp.SetBounds(24, 76, 280, 16);
    LblIp.Font.Style := [fsBold];
    LblIp.Caption := 'Endere'#231'o IP do ATEM:';

    Frm.EdtHost := TWebEdit.Create(Frm);
    Frm.EdtHost.Parent := PnlBody;
    Frm.EdtHost.SetBounds(24, 96, 296, 24);
    Frm.EdtHost.Placeholder := 'Ex: 192.168.1.240';
    if Trim(Cfg.Host) <> '' then
      Frm.EdtHost.Text := Cfg.Host
    else
      Frm.EdtHost.Text := '192.168.1.240';

    LblPort := TWebLabel.Create(Frm);
    LblPort.Parent := PnlBody;
    LblPort.SetBounds(336, 76, 104, 16);
    LblPort.Font.Style := [fsBold];
    LblPort.Caption := 'Porta UDP:';

    Frm.EdtPort := TWebEdit.Create(Frm);
    Frm.EdtPort.Parent := PnlBody;
    Frm.EdtPort.SetBounds(336, 96, 104, 24);
    Frm.EdtPort.ShowClearButton := False;
    Frm.EdtPort.EditKind := wekNumber;
    Frm.EdtPort.Text := IntToStr(Cfg.Port);

    LblDsk := TWebLabel.Create(Frm);
    LblDsk.Parent := PnlBody;
    LblDsk.SetBounds(24, 138, 170, 16);
    LblDsk.Font.Style := [fsBold];
    LblDsk.Caption := 'Keyer Alvo (DSK):';

    Frm.CboDsk := TWebComboBox.Create(Frm);
    Frm.CboDsk.Parent := PnlBody;
    Frm.CboDsk.SetBounds(24, 158, 170, 26);
    Frm.CboDsk.Items.Add('DSK 1 ('#205'ndice 0)');
    Frm.CboDsk.Items.Add('DSK 2 ('#205'ndice 1)');
    if Cfg.DskIndex = 1 then
      Frm.CboDsk.ItemIndex := 1
    else
      Frm.CboDsk.ItemIndex := 0;

    LblAcao := TWebLabel.Create(Frm);
    LblAcao.Parent := PnlBody;
    LblAcao.SetBounds(206, 138, 234, 16);
    LblAcao.Font.Style := [fsBold];
    LblAcao.Caption := 'A'#231#227'o Padr'#227'o do Bot'#227'o:';

    Frm.CboAcao := TWebComboBox.Create(Frm);
    Frm.CboAcao.Parent := PnlBody;
    Frm.CboAcao.SetBounds(206, 158, 234, 26);
    Frm.CboAcao.Items.Add('AUTO - Transi'#231#227'o Suave (DDsA)');
    Frm.CboAcao.Items.Add('ON AIR - Corte Direto (CDsL)');
    if Cfg.AcaoPadrao = adamOnAir then
      Frm.CboAcao.ItemIndex := 1
    else
      Frm.CboAcao.ItemIndex := 0;

    Frm.ChkAuto := TWebToggle.Create(Frm);
    Frm.ChkAuto.Parent := PnlBody;
    Frm.ChkAuto.SetBounds(24, 204, 416, 24);
    Frm.ChkAuto.Caption := 'Conectar automaticamente ao abrir os hinos';
    Frm.ChkAuto.Checked := Cfg.AutoConectar;

    BtnCancel := TWebButton.Create(Frm);
    BtnCancel.Parent := PnlBody;
    BtnCancel.SetBounds(204, 286, 108, 38);
    BtnCancel.ButtonStyle := wbsSecondary;
    BtnCancel.Caption := 'Cancelar';
    BtnCancel.Cancel := True;
    BtnCancel.ModalResult := mrCancel;

    BtnOk := TWebButton.Create(Frm);
    BtnOk.Parent := PnlBody;
    BtnOk.SetBounds(322, 286, 118, 38);
    BtnOk.ButtonStyle := wbsPrimary;
    BtnOk.Caption := 'Salvar e Conectar';
    BtnOk.Default := True;
    BtnOk.OnClick := Frm.BtnOkClick;

    if Frm.ShowModal = mrOk then
    begin
      NovoCfg.Host := Trim(Frm.EdtHost.Text);
      NovoCfg.Port := StrToIntDef(Trim(Frm.EdtPort.Text), ATEM_DEFAULT_PORT);
      if Frm.CboDsk.ItemIndex = 1 then
        NovoCfg.DskIndex := 1
      else
        NovoCfg.DskIndex := 0;
      if Frm.CboAcao.ItemIndex = 1 then
        NovoCfg.AcaoPadrao := adamOnAir
      else
        NovoCfg.AcaoPadrao := adamAuto;
      NovoCfg.AutoConectar := Frm.ChkAuto.Checked;

      AtemSwitcher.SalvarConfig(NovoCfg, False);
      AtemSwitcher.Reconectar;
      Result := True;
    end;
  finally
    Frm.Free;
  end;
end;

{ Helpers Visuais e Popup }

procedure AplicarEstadoVisualBotaoAtemDsk(ABtnAuto: TWebButton; ABtnCut: TWebButton;
  ACompacto: Boolean; const AAtalhoAuto: string);
var
  Snap: TAtemSnapshot;
  DskNum: Integer;
  DskSt: TAtemDskState;
  ModeloStr, EstadoStr, AcaoHint, ErroLine, AtalhoSuf: string;
  AcaoPadrao: TAtemDskActionMode;
begin
  if (ABtnAuto = nil) and (ABtnCut = nil) then Exit;

  AtemSwitcher.ObterSnapshot(Snap);
  AcaoPadrao := AtemSwitcher.ObterConfig.AcaoPadrao;
  DskNum := Snap.DskIndex + 1;
  if Snap.DskIndex < ATEM_MAX_DSK then
    DskSt := Snap.Dsk[Snap.DskIndex]
  else
    FillChar(DskSt, SizeOf(DskSt), 0);

  if AAtalhoAuto <> '' then
    AtalhoSuf := ' [' + AAtalhoAuto + ']'
  else
    AtalhoSuf := '';

  if Trim(Snap.ProductName) <> '' then
    ModeloStr := Snap.ProductName
  else
    ModeloStr := 'ATEM Switcher';

  if Snap.Host <> '' then
    ModeloStr := Format('%s (%s:%d)', [ModeloStr, Snap.Host, Snap.Port])
  else
    ModeloStr := 'IP n'#227'o configurado';

  if AcaoPadrao = adamOnAir then
    AcaoHint := 'Clique esquerdo: Alternar ON AIR (corte direto CDsL)'
  else
    AcaoHint := 'Clique esquerdo: Disparar AUTO (fade DDsA)';

  case Snap.ConnState of
    acsConnected:
      begin
        if DskSt.InTransition then
        begin
          EstadoStr := Format('DSK %d em transi'#231#227'o (%d quadros)', [DskNum, DskSt.FramesRemaining]);
          if ABtnAuto <> nil then
          begin
            ABtnAuto.ButtonStyle := wbsAmber;
            if ACompacto then
              ABtnAuto.Caption := Format('DSK %d FADE...', [DskNum])
            else
              ABtnAuto.Caption := Format('DSK %d TRANSI'#199#195'O...', [DskNum]);
          end;
          if ABtnCut <> nil then
          begin
            ABtnCut.ButtonStyle := wbsAmber;
            ABtnCut.Caption := 'FADE...';
          end;
        end
        else if DskSt.Known and DskSt.OnAir then
        begin
          EstadoStr := Format('DSK %d ON AIR (NO AR)', [DskNum]);
          if ABtnAuto <> nil then
          begin
            ABtnAuto.ButtonStyle := wbsDarkDanger;
            if ACompacto then
              ABtnAuto.Caption := Format('DSK %d ON AIR', [DskNum])
            else
              ABtnAuto.Caption := Format('DSK %d ON AIR%s', [DskNum, AtalhoSuf]);
          end;
          if ABtnCut <> nil then
          begin
            ABtnCut.ButtonStyle := wbsDarkDanger;
            ABtnCut.Caption := 'OFF AIR (Corte)';
          end;
        end
        else
        begin
          if DskSt.Known then
            EstadoStr := Format('DSK %d OFF AIR', [DskNum])
          else
            EstadoStr := Format('Conectado (aguardando estado do DSK %d)', [DskNum]);

          if ABtnAuto <> nil then
          begin
            ABtnAuto.ButtonStyle := wbsSecondary;
            if ACompacto then
              ABtnAuto.Caption := Format('DSK %d OFF', [DskNum])
            else
              ABtnAuto.Caption := Format('DSK %d OFF AIR%s', [DskNum, AtalhoSuf]);
          end;
          if ABtnCut <> nil then
          begin
            ABtnCut.ButtonStyle := wbsSecondary;
            ABtnCut.Caption := 'ON AIR (Corte)';
          end;
        end;
      end;

    acsConnecting:
      begin
        EstadoStr := 'Conectando ao ATEM Switcher...';
        if ABtnAuto <> nil then
        begin
          ABtnAuto.ButtonStyle := wbsSky;
          if ACompacto then
            ABtnAuto.Caption := 'ATEM...'
          else
            ABtnAuto.Caption := 'ATEM Conectando...';
        end;
        if ABtnCut <> nil then
        begin
          ABtnCut.ButtonStyle := wbsSky;
          ABtnCut.Caption := 'Aguarde...';
        end;
      end;

    acsRejectedFull:
      begin
        EstadoStr := 'Conex'#227'o recusada (ATEM sem slots livres).';
        if ABtnAuto <> nil then
        begin
          ABtnAuto.ButtonStyle := wbsDanger;
          ABtnAuto.Caption := 'ATEM Lotado';
        end;
        if ABtnCut <> nil then
        begin
          ABtnCut.ButtonStyle := wbsOutline;
          ABtnCut.Caption := 'Config ATEM';
        end;
      end;

  else
    begin
      if Trim(Snap.Host) = '' then
      begin
        EstadoStr := 'Clique para configurar o IP do ATEM Switcher.';
        if ABtnAuto <> nil then
        begin
          ABtnAuto.ButtonStyle := wbsOutline;
          if ACompacto then
            ABtnAuto.Caption := 'ATEM DSK'
          else
            ABtnAuto.Caption := 'Config. ATEM DSK';
        end;
        if ABtnCut <> nil then
        begin
          ABtnCut.ButtonStyle := wbsOutline;
          ABtnCut.Caption := 'Config ATEM';
        end;
      end
      else
      begin
        EstadoStr := 'Desconectado - clique para conectar';
        if ABtnAuto <> nil then
        begin
          ABtnAuto.ButtonStyle := wbsDarkSlate;
          if ACompacto then
            ABtnAuto.Caption := Format('DSK %d (Off)', [DskNum])
          else
            ABtnAuto.Caption := Format('ATEM DSK %d (Off)%s', [DskNum, AtalhoSuf]);
        end;
        if ABtnCut <> nil then
        begin
          ABtnCut.ButtonStyle := wbsOutline;
          ABtnCut.Caption := 'Config ATEM';
        end;
      end;
    end;
  end;

  ErroLine := '';
  if Trim(Snap.LastError) <> '' then
    ErroLine := #13#10 + 'Aviso: ' + Snap.LastError;

  if ABtnAuto <> nil then
  begin
    ABtnAuto.ShowHint := True;
    ABtnAuto.Hint := Format('ATEM Switcher: %s'#13#10'Estado: %s'#13#10'%s'#13#10'Clique direito: op'#231#245'es AUTO / ON AIR / Config.%s',
      [ModeloStr, EstadoStr, AcaoHint, ErroLine]);
  end;

  if ABtnCut <> nil then
  begin
    ABtnCut.ShowHint := True;
    ABtnCut.Hint := Format('ATEM Switcher: %s'#13#10'Estado: %s'#13#10'Corte direto ON AIR / OFF AIR (comando CDsL) [Shift+F8].'#13#10'Clique direito: mais op'#231#245'es.%s',
      [ModeloStr, EstadoStr, ErroLine]);
  end;
end;

{ TAtemPopupHelper }

constructor TAtemPopupHelper.CreateMenu(AOwner: TComponent; AOnConfigDone: TNotifyEvent);
var
  Sep1, Sep2: TMenuItem;
begin
  inherited Create(AOwner);
  FOnConfigDone := AOnConfigDone;

  FMenu := TPopupMenu.Create(Self);
  FMenu.OnPopup := PopupOpening;

  FItemAuto := TMenuItem.Create(FMenu);
  FItemAuto.Caption := 'DSK 1: AUTO (Fade Suave - DDsA)';
  FItemAuto.OnClick := DoAuto;
  FMenu.Items.Add(FItemAuto);

  FItemOnAir := TMenuItem.Create(FMenu);
  FItemOnAir.Caption := 'DSK 1: Ligar ON AIR (Corte - CDsL)';
  FItemOnAir.OnClick := DoOnAir;
  FMenu.Items.Add(FItemOnAir);

  FItemOffAir := TMenuItem.Create(FMenu);
  FItemOffAir.Caption := 'DSK 1: Desligar OFF AIR (Corte - CDsL)';
  FItemOffAir.OnClick := DoOffAir;
  FMenu.Items.Add(FItemOffAir);

  Sep1 := TMenuItem.Create(FMenu);
  Sep1.Caption := '-';
  FMenu.Items.Add(Sep1);

  FItemConectar := TMenuItem.Create(FMenu);
  FItemConectar.Caption := 'Conectar / Reconectar ATEM';
  FItemConectar.OnClick := DoConectar;
  FMenu.Items.Add(FItemConectar);

  FItemDesconectar := TMenuItem.Create(FMenu);
  FItemDesconectar.Caption := 'Desconectar ATEM';
  FItemDesconectar.OnClick := DoDesconectar;
  FMenu.Items.Add(FItemDesconectar);

  Sep2 := TMenuItem.Create(FMenu);
  Sep2.Caption := '-';
  FMenu.Items.Add(Sep2);

  FItemConfig := TMenuItem.Create(FMenu);
  FItemConfig.Caption := 'Configurar ATEM Switcher (IP / Porta / DSK)...';
  FItemConfig.OnClick := DoConfig;
  FMenu.Items.Add(FItemConfig);
end;

procedure TAtemPopupHelper.PopupOpening(Sender: TObject);
var
  Snap: TAtemSnapshot;
  DskNum: Integer;
  Conectado, TemHost: Boolean;
begin
  AtemSwitcher.ObterSnapshot(Snap);
  DskNum := Snap.DskIndex + 1;
  Conectado := (Snap.ConnState = acsConnected);
  TemHost := (Trim(Snap.Host) <> '');

  FItemAuto.Caption := Format('DSK %d: AUTO (Fade Suave - DDsA)', [DskNum]);
  FItemOnAir.Caption := Format('DSK %d: Ligar ON AIR (Corte - CDsL)', [DskNum]);
  FItemOffAir.Caption := Format('DSK %d: Desligar OFF AIR (Corte - CDsL)', [DskNum]);

  FItemAuto.Enabled := Conectado;
  FItemOnAir.Enabled := Conectado;
  FItemOffAir.Enabled := Conectado;
  FItemConectar.Enabled := TemHost;
  FItemDesconectar.Enabled := (Snap.ConnState in [acsConnected, acsConnecting, acsRejectedFull, acsError]);
end;

procedure TAtemPopupHelper.DoAuto(Sender: TObject);
begin
  AtemSwitcher.ExecutarDSKAuto;
end;

procedure TAtemPopupHelper.DoOnAir(Sender: TObject);
begin
  AtemSwitcher.DefinirDSKOnAir(True);
end;

procedure TAtemPopupHelper.DoOffAir(Sender: TObject);
begin
  AtemSwitcher.DefinirDSKOnAir(False);
end;

procedure TAtemPopupHelper.DoConectar(Sender: TObject);
begin
  if Trim(AtemSwitcher.ObterConfig.Host) = '' then
    DoConfig(Sender)
  else
    AtemSwitcher.Reconectar;
end;

procedure TAtemPopupHelper.DoDesconectar(Sender: TObject);
begin
  AtemSwitcher.Desconectar;
end;

procedure TAtemPopupHelper.DoConfig(Sender: TObject);
begin
  if EditarConfigAtemModal(Owner) then
  begin
    if Assigned(FOnConfigDone) then
      FOnConfigDone(Self);
  end;
end;

function CriarMenuPopupAtemDsk(AOwner: TComponent; AOnConfigDone: TNotifyEvent): TPopupMenu;
var
  Helper: TAtemPopupHelper;
begin
  Helper := TAtemPopupHelper.CreateMenu(AOwner, AOnConfigDone);
  Result := Helper.Menu;
end;

initialization

finalization
  FinalizarAtemSwitcher;

end.
