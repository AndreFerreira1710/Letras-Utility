unit uPtzControl;

interface

uses
  Windows, SysUtils, Classes, Math,
  IdUDPClient, IdHTTP,
  uVMixContracts;

type
  TPtzCameraArray = array of TPtzCameraCfg;

  TPtzPresetItem = record
    IdPreset: Integer;
    IdCamera: Integer;
    SlotNumero: Integer;
    Nome: string;
  end;
  TPtzPresetArray = array of TPtzPresetItem;

  TVMixPtzController = class
  private
    FSeqCounter: Cardinal;
    function EnviarViscaUdp(const AHost: string; APort: Integer;
      const APayload: array of Byte; out AErro: string): Boolean;
    function EnviarHttpCgi(const ACfg: TPtzCameraCfg; const ACmdPath: string;
      out AErro: string): Boolean;
  public
    constructor Create;
    function EnviarComando(const ACfg: TPtzCameraCfg; ACmd: TPtzCommand;
      ASpeed: Byte; APresetSlot: Byte; out AErro: string): Boolean; overload;
    function EnviarComando(const ACfg: TPtzCameraCfg; ACmd: TPtzCommand;
      ASpeed: Byte = 7; APresetSlot: Byte = 0): Boolean; overload;

    procedure ListarCamerasDoBanco(out ACameras: TPtzCameraArray);
    function SalvarCameraNoBanco(var ACam: TPtzCameraCfg): Boolean;
    procedure ListarPresetsDaCamera(AIdCamera: Integer; out APresets: TPtzPresetArray);
    procedure ListarPresetsCamera(AIdCamera: Integer; ALista: TStrings);
    function SalvarPresetNoBanco(AIdCamera, ASlot: Integer; const ANome: string): Boolean;
  end;

function PtzController: TVMixPtzController;

implementation

uses
  IB_Components, IB_Access, udmDados, uCriptografia;

var
  G_PtzController: TVMixPtzController = nil;

function PtzController: TVMixPtzController;
begin
  if G_PtzController = nil then
    G_PtzController := TVMixPtzController.Create;
  Result := G_PtzController;
end;

{ TVMixPtzController }

constructor TVMixPtzController.Create;
begin
  inherited Create;
  FSeqCounter := 1;
end;

function TVMixPtzController.EnviarViscaUdp(const AHost: string; APort: Integer;
  const APayload: array of Byte; out AErro: string): Boolean;
var
  Udp: TIdUDPClient;
  Packet: string;
  PayLen, I: Integer;
  Seq: Cardinal;
begin
  Result := False;
  AErro := '';
  if Trim(AHost) = '' then
  begin
    AErro := 'Host/IP da camera PTZ nao informado.';
    Exit;
  end;

  PayLen := Length(APayload);
  if PayLen <= 0 then Exit;

  Inc(FSeqCounter);
  Seq := FSeqCounter;

  // Cabecalho VISCA over IP Sony (8 bytes):
  // [0..1] Payload type ($01 $00 = VISCA command)
  // [2..3] Payload length (big-endian)
  // [4..7] Sequence number (big-endian)
  SetLength(Packet, 8 + PayLen);
  Packet[1] := Chr($01);
  Packet[2] := Chr($00);
  Packet[3] := Chr((PayLen shr 8) and $FF);
  Packet[4] := Chr(PayLen and $FF);
  Packet[5] := Chr((Seq shr 24) and $FF);
  Packet[6] := Chr((Seq shr 16) and $FF);
  Packet[7] := Chr((Seq shr 8) and $FF);
  Packet[8] := Chr(Seq and $FF);
  for I := 0 to PayLen - 1 do
    Packet[9 + I] := Chr(APayload[I]);

  Udp := TIdUDPClient.Create(nil);
  try
    Udp.Host := Trim(AHost);
    if APort <= 0 then Udp.Port := 52381 else Udp.Port := APort;
    try
      Udp.Send(Packet);
      Result := True;
    except
      on E: Exception do
        AErro := E.Message;
    end;
  finally
    Udp.Free;
  end;
end;

function TVMixPtzController.EnviarHttpCgi(const ACfg: TPtzCameraCfg;
  const ACmdPath: string; out AErro: string): Boolean;
var
  Http: TIdHTTP;
  Url, PortPart: string;
begin
  Result := False;
  AErro := '';
  if Trim(ACfg.HostIp) = '' then
  begin
    AErro := 'Host/IP da camera PTZ nao informado.';
    Exit;
  end;

  if (ACfg.Porta > 0) and (ACfg.Porta <> 80) then
    PortPart := ':' + IntToStr(ACfg.Porta)
  else
    PortPart := '';

  Url := 'http://' + Trim(ACfg.HostIp) + PortPart + ACmdPath;
  Http := TIdHTTP.Create(nil);
  try
    Http.ReadTimeout := 1800;
    if Trim(ACfg.Usuario) <> '' then
    begin
      Http.Request.BasicAuthentication := True;
      Http.Request.Username := ACfg.Usuario;
      Http.Request.Password := ACfg.Senha;
    end;
    try
      Http.Get(Url);
      Result := True;
    except
      on E: Exception do
        AErro := E.Message;
    end;
  finally
    Http.Free;
  end;
end;

function TVMixPtzController.EnviarComando(const ACfg: TPtzCameraCfg; ACmd: TPtzCommand;
  ASpeed, APresetSlot: Byte): Boolean;
var
  DummyErr: string;
begin
  Result := EnviarComando(ACfg, ACmd, ASpeed, APresetSlot, DummyErr);
end;

function TVMixPtzController.EnviarComando(const ACfg: TPtzCameraCfg; ACmd: TPtzCommand;
  ASpeed, APresetSlot: Byte; out AErro: string): Boolean;
var
  Spd, ZSpd, SlotB: Byte;
  Proto, CgiCmd: string;
begin
  Result := False;
  AErro := '';
  Spd := Byte(EnsureRange(ASpeed, 1, 24));
  ZSpd := Byte(EnsureRange(ASpeed div 3, 1, 7));
  SlotB := Byte(EnsureRange(APresetSlot, 0, 127));
  Proto := UpperCase(Trim(ACfg.Protocolo));

  if Proto = 'HTTP_CGI' then
  begin
    case ACmd of
      ptzPanLeft:      CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&left&%d&%d', [Spd, Spd]);
      ptzPanRight:     CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&right&%d&%d', [Spd, Spd]);
      ptzTiltUp:       CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&up&%d&%d', [Spd, Spd]);
      ptzTiltDown:     CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&down&%d&%d', [Spd, Spd]);
      ptzZoomIn:       CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&zoomin&%d', [ZSpd]);
      ptzZoomOut:      CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&zoomout&%d', [ZSpd]);
      ptzHome:         CgiCmd := '/cgi-bin/ptzctrl.cgi?ptzcmd&home';
      ptzPresetRecall: CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&poscall&%d', [SlotB]);
      ptzPresetSave:   CgiCmd := Format('/cgi-bin/ptzctrl.cgi?ptzcmd&posset&%d', [SlotB]);
      ptzFocusAuto:    CgiCmd := '/cgi-bin/ptzctrl.cgi?ptzcmd&focusstop';
    else
      CgiCmd := '/cgi-bin/ptzctrl.cgi?ptzcmd&ptzstop';
    end;
    Result := EnviarHttpCgi(ACfg, CgiCmd, AErro);
    Exit;
  end;

  // Sony VISCA over IP UDP
  case ACmd of
    ptzStop:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $01, Spd, Spd, $03, $03, $FF], AErro);
    ptzPanLeft:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $01, Spd, Spd, $01, $03, $FF], AErro);
    ptzPanRight:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $01, Spd, Spd, $02, $03, $FF], AErro);
    ptzTiltUp:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $01, Spd, Spd, $03, $01, $FF], AErro);
    ptzTiltDown:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $01, Spd, Spd, $03, $02, $FF], AErro);
    ptzZoomIn:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $04, $07, $20 or ZSpd, $FF], AErro);
    ptzZoomOut:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $04, $07, $30 or ZSpd, $FF], AErro);
    ptzFocusAuto:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $04, $38, $02, $FF], AErro);
    ptzHome:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $06, $04, $FF], AErro);
    ptzPresetRecall:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $04, $3F, $02, SlotB, $FF], AErro);
    ptzPresetSave:
      Result := EnviarViscaUdp(ACfg.HostIp, ACfg.Porta, [$81, $01, $04, $3F, $01, SlotB, $FF], AErro);
  end;
end;

procedure TVMixPtzController.ListarCamerasDoBanco(out ACameras: TPtzCameraArray);
var
  qr: TIB_Query;
  Cnt: Integer;
begin
  SetLength(ACameras, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_CAMERA, NOME, PROTOCOLO, HOST_IP, PORTA, USUARIO, SENHA, ATIVO FROM PTZ_CAMERAS ORDER BY ID_CAMERA';
    try
      qr.Open;
      Cnt := 0;
      while not qr.Eof do
      begin
        SetLength(ACameras, Cnt + 1);
        ACameras[Cnt].IdCamera := qr.FieldByName('ID_CAMERA').AsInteger;
        ACameras[Cnt].Nome     := qr.FieldByName('NOME').AsString;
        ACameras[Cnt].Protocolo:= qr.FieldByName('PROTOCOLO').AsString;
        ACameras[Cnt].HostIp   := qr.FieldByName('HOST_IP').AsString;
        ACameras[Cnt].Porta    := qr.FieldByName('PORTA').AsInteger;
        ACameras[Cnt].Usuario  := qr.FieldByName('USUARIO').AsString;
        ACameras[Cnt].Senha    := DesprotegerSegredo(qr.FieldByName('SENHA').AsString, 'LETRAS_PTZ_SEC_2026');
        ACameras[Cnt].Ativo    := UpperCase(Trim(qr.FieldByName('ATIVO').AsString)) = 'S';
        Inc(Cnt);
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

function TVMixPtzController.SalvarCameraNoBanco(var ACam: TPtzCameraCfg): Boolean;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      try
        if ACam.IdCamera <= 0 then
        begin
          ACam.IdCamera := dmDados.ObterProximoID('GEN_PTZ_CAMERAS_ID');
          qr.SQL.Text :=
            'INSERT INTO PTZ_CAMERAS (ID_CAMERA, NOME, PROTOCOLO, HOST_IP, PORTA, USUARIO, SENHA, ATIVO) ' +
            'VALUES (:ID, :N, :PR, :IP, :PT, :US, :SN, ''S'')';
        end
        else
        begin
          qr.SQL.Text :=
            'UPDATE PTZ_CAMERAS SET NOME = :N, PROTOCOLO = :PR, HOST_IP = :IP, ' +
            '  PORTA = :PT, USUARIO = :US, SENHA = :SN WHERE ID_CAMERA = :ID';
        end;
        qr.ParamByName('ID').AsInteger := ACam.IdCamera;
        qr.ParamByName('N').AsString := Copy(Trim(ACam.Nome), 1, 60);
        qr.ParamByName('PR').AsString := Copy(UpperCase(Trim(ACam.Protocolo)), 1, 20);
        qr.ParamByName('IP').AsString := Copy(Trim(ACam.HostIp), 1, 120);
        qr.ParamByName('PT').AsInteger := ACam.Porta;
        qr.ParamByName('US').AsString := Copy(Trim(ACam.Usuario), 1, 60);
        qr.ParamByName('SN').AsString := ProtegerSegredoCompacto(ACam.Senha, 'LETRAS_PTZ_SEC_2026', 120);
        qr.ExecSQL;
        Trans.Commit;
        Result := True;
      except
        if Trans.InTransaction then
          Trans.Rollback;
      end;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;
end;

procedure TVMixPtzController.ListarPresetsDaCamera(AIdCamera: Integer; out APresets: TPtzPresetArray);
var
  qr: TIB_Query;
  Cnt: Integer;
begin
  SetLength(APresets, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'SELECT ID_PRESET, ID_CAMERA, SLOT_NUMERO, NOME FROM PTZ_PRESETS WHERE ID_CAMERA = :ID ORDER BY SLOT_NUMERO';
    qr.ParamByName('ID').AsInteger := AIdCamera;
    try
      qr.Open;
      Cnt := 0;
      while not qr.Eof do
      begin
        SetLength(APresets, Cnt + 1);
        APresets[Cnt].IdPreset := qr.FieldByName('ID_PRESET').AsInteger;
        APresets[Cnt].IdCamera := qr.FieldByName('ID_CAMERA').AsInteger;
        APresets[Cnt].SlotNumero := qr.FieldByName('SLOT_NUMERO').AsInteger;
        APresets[Cnt].Nome := qr.FieldByName('NOME').AsString;
        Inc(Cnt);
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;
end;

procedure TVMixPtzController.ListarPresetsCamera(AIdCamera: Integer; ALista: TStrings);
var
  Presets: TPtzPresetArray;
  Nomes: array[1..9] of string;
  I: Integer;
begin
  if ALista = nil then Exit;
  for I := 1 to 9 do
    Nomes[I] := Format('%d - Preset %d', [I, I]);
  if AIdCamera > 0 then
  begin
    ListarPresetsDaCamera(AIdCamera, Presets);
    for I := 0 to High(Presets) do
      if (Presets[I].SlotNumero >= 1) and (Presets[I].SlotNumero <= 9) and
         (Trim(Presets[I].Nome) <> '') then
        Nomes[Presets[I].SlotNumero] := Format('%d - %s', [Presets[I].SlotNumero, Trim(Presets[I].Nome)]);
  end;
  ALista.BeginUpdate;
  try
    ALista.Clear;
    for I := 1 to 9 do
      ALista.Add(Nomes[I]);
  finally
    ALista.EndUpdate;
  end;
end;

function TVMixPtzController.SalvarPresetNoBanco(AIdCamera, ASlot: Integer; const ANome: string): Boolean;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
  Existente: Boolean;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) or (AIdCamera <= 0) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      try
        qr.SQL.Text := 'SELECT ID_PRESET FROM PTZ_PRESETS WHERE ID_CAMERA = :C AND SLOT_NUMERO = :S';
        qr.ParamByName('C').AsInteger := AIdCamera;
        qr.ParamByName('S').AsInteger := ASlot;
        qr.Open;
        Existente := not qr.IsEmpty;
        qr.Close;

        if Existente then
        begin
          qr.SQL.Text := 'UPDATE PTZ_PRESETS SET NOME = :N WHERE ID_CAMERA = :C AND SLOT_NUMERO = :S';
          qr.ParamByName('C').AsInteger := AIdCamera;
          qr.ParamByName('S').AsInteger := ASlot;
          qr.ParamByName('N').AsString := Copy(Trim(ANome), 1, 60);
        end
        else
        begin
          qr.SQL.Text := 'INSERT INTO PTZ_PRESETS (ID_PRESET, ID_CAMERA, SLOT_NUMERO, NOME) VALUES (:ID, :C, :S, :N)';
          qr.ParamByName('ID').AsInteger := dmDados.ObterProximoID('GEN_PTZ_PRESETS_ID');
          qr.ParamByName('C').AsInteger := AIdCamera;
          qr.ParamByName('S').AsInteger := ASlot;
          qr.ParamByName('N').AsString := Copy(Trim(ANome), 1, 60);
        end;
        qr.ExecSQL;
        Trans.Commit;
        Result := True;
      except
        if Trans.InTransaction then
          Trans.Rollback;
      end;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;
end;

initialization

finalization
  FreeAndNil(G_PtzController);

end.
