unit uShortcutsMidi;

interface

uses
  Windows, Messages, SysUtils, Classes, Menus, Forms;

const
  MM_MIM_DATA = $03C3;
  CALLBACK_WINDOW = $00010000;

type
  TAtalhoRegistro = record
    IdAtalho: Integer;
    Origem: string; // 'TECLADO' | 'MIDI'
    CodigoTecla: Word;
    Modificador: Byte; // 1=Alt, 2=Ctrl, 4=Shift
    CanalMidi: Byte;
    NotaMidi: Byte;
    Acao: string;
    Parametro: string;
    Descricao: string;
    Ativo: Boolean;
  end;
  TAtalhoArray = array of TAtalhoRegistro;

  TMidiInCapsA = packed record
    wMid: Word;
    wPid: Word;
    vDriverVersion: DWORD;
    szPname: array[0..31] of AnsiChar;
    dwSupport: DWORD;
  end;

  TExecutarAtalhoEvent = procedure(const AAcao, AParam: string) of object;

  TVMixShortcutsMidiManager = class
  private
    FMsgWnd: HWND;
    FMidiHandle: THandle;
    FMidiDeviceIndex: Integer;
    FItems: TAtalhoArray;
    FOnExecuteAction: TExecutarAtalhoEvent;
    FHotKeysAtivos: Boolean;
    FRegisteredCount: Integer;
    function GetMidiAberto: Boolean;
    procedure WndProcCallback(var Msg: TMessage);
    procedure ProcessarMensagemMidi(AParam1: DWORD);
    procedure LimparGlobalHotKeys;
  public
    constructor Create;
    destructor Destroy; override;

    procedure RecarregarDoBanco;
    procedure SalvarPreferenciasMidiIni;
    procedure AplicarPreferenciasMidiIni;
    function ListarDispositivosMidi(ALista: TStrings): Integer;
    function AbrirMidiDevice(ADeviceIndex: Integer; out AErro: string): Boolean;
    procedure FecharMidiDevice;
    function AtivarGlobalHotKeys(AEnable: Boolean; ASalvarIni: Boolean = True): Integer;

    function ProcessarTeclaFormulario(Key: Word; Shift: TShiftState): Boolean;
    function ObterAtalhos: TAtalhoArray;
    function AdicionarOuAtualizarAtalho(const ARec: TAtalhoRegistro): Boolean;
    function ExcluirAtalho(AIdAtalho: Integer): Boolean;

    property OnExecuteAction: TExecutarAtalhoEvent read FOnExecuteAction write FOnExecuteAction;
    property MidiAberto: Boolean read GetMidiAberto;
    property HotKeysAtivos: Boolean read FHotKeysAtivos;
  end;

function ShortcutsMidiManager: TVMixShortcutsMidiManager;
function ShortcutsMidiAtivo: Boolean;

implementation

uses
  IniFiles, IB_Components, IB_Access, udmDados;

function midiInGetNumDevs: UINT; stdcall; external 'winmm.dll';
function midiInGetDevCapsA(uDeviceID: UINT; lpCaps: Pointer; uSize: UINT): DWORD; stdcall; external 'winmm.dll';
function midiInOpen(var lphMidiIn: THandle; uDeviceID: UINT; dwCallback, dwInstance, fdwOpen: DWORD): DWORD; stdcall; external 'winmm.dll';
function midiInStart(hMidiIn: THandle): DWORD; stdcall; external 'winmm.dll';
function midiInStop(hMidiIn: THandle): DWORD; stdcall; external 'winmm.dll';
function midiInClose(hMidiIn: THandle): DWORD; stdcall; external 'winmm.dll';

var
  G_ShortcutsMidi: TVMixShortcutsMidiManager = nil;
  G_ShortcutsMidiFinalized: Boolean = False;

function ShortcutsMidiAtivo: Boolean;
begin
  Result := (G_ShortcutsMidi <> nil) and (not G_ShortcutsMidiFinalized);
end;

function ShortcutsMidiManager: TVMixShortcutsMidiManager;
begin
  if G_ShortcutsMidi = nil then
    G_ShortcutsMidi := TVMixShortcutsMidiManager.Create;
  Result := G_ShortcutsMidi;
end;

{ TVMixShortcutsMidiManager }

constructor TVMixShortcutsMidiManager.Create;
begin
  inherited Create;
  FMsgWnd := Classes.AllocateHWnd(WndProcCallback);
  FMidiHandle := 0;
  FMidiDeviceIndex := -1;
  FHotKeysAtivos := False;
  FRegisteredCount := 0;
  SetLength(FItems, 0);
end;

function TVMixShortcutsMidiManager.GetMidiAberto: Boolean;
begin
  Result := FMidiHandle <> 0;
end;

destructor TVMixShortcutsMidiManager.Destroy;
begin
  LimparGlobalHotKeys;
  FecharMidiDevice;
  if FMsgWnd <> 0 then
  begin
    Classes.DeallocateHWnd(FMsgWnd);
    FMsgWnd := 0;
  end;
  inherited Destroy;
end;

procedure TVMixShortcutsMidiManager.WndProcCallback(var Msg: TMessage);
var
  Idx: Integer;
begin
  if Msg.Msg = MM_MIM_DATA then
  begin
    ProcessarMensagemMidi(DWORD(Msg.LParam));
    Exit;
  end
  else if Msg.Msg = WM_HOTKEY then
  begin
    Idx := Msg.WParam - 9000;
    if (Idx >= 0) and (Idx < Length(FItems)) and FItems[Idx].Ativo then
    begin
      if Assigned(FOnExecuteAction) then
        FOnExecuteAction(FItems[Idx].Acao, FItems[Idx].Parametro);
    end;
    Exit;
  end;
  Msg.Result := DefWindowProc(FMsgWnd, Msg.Msg, Msg.WParam, Msg.LParam);
end;

procedure TVMixShortcutsMidiManager.ProcessarMensagemMidi(AParam1: DWORD);
var
  Status, Cmd, Canal, Data1, Data2: Byte;
  I: Integer;
begin
  Status := AParam1 and $FF;
  Data1  := (AParam1 shr 8) and $FF;
  Data2  := (AParam1 shr 16) and $FF;

  Cmd   := Status and $F0;
  Canal := (Status and $0F) + 1;

  // Note On ($90) com Velocity > 0 ou Control Change ($B0) com Value >= 64
  if not (((Cmd = $90) and (Data2 > 0)) or ((Cmd = $B0) and (Data2 >= 64))) then
    Exit;

  for I := 0 to Length(FItems) - 1 do
  begin
    if FItems[I].Ativo and SameText(FItems[I].Origem, 'MIDI') then
    begin
      if ((FItems[I].CanalMidi = 0) or (FItems[I].CanalMidi = Canal)) and
         (FItems[I].NotaMidi = Data1) then
      begin
        if Assigned(FOnExecuteAction) then
          FOnExecuteAction(FItems[I].Acao, FItems[I].Parametro);
      end;
    end;
  end;
end;

procedure TVMixShortcutsMidiManager.RecarregarDoBanco;
var
  qr: TIB_Query;
  Cnt: Integer;
  WasHotKeysAtivos: Boolean;
begin
  WasHotKeysAtivos := FHotKeysAtivos;
  if WasHotKeysAtivos then
    LimparGlobalHotKeys;

  SetLength(FItems, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ' +
      '       ACAO, PARAMETRO, DESCRICAO, ATIVO ' +
      'FROM ATALHOS_MAPEAMENTO ORDER BY ID_ATALHO';
    try
      qr.Open;
      Cnt := 0;
      while not qr.Eof do
      begin
        SetLength(FItems, Cnt + 1);
        FItems[Cnt].IdAtalho    := qr.FieldByName('ID_ATALHO').AsInteger;
        FItems[Cnt].Origem      := UpperCase(Trim(qr.FieldByName('ORIGEM').AsString));
        FItems[Cnt].CodigoTecla := Word(qr.FieldByName('CODIGO_TECLA').AsInteger);
        FItems[Cnt].Modificador := Byte(qr.FieldByName('MODIFICADOR').AsInteger);
        FItems[Cnt].CanalMidi   := Byte(qr.FieldByName('CANAL_MIDI').AsInteger);
        FItems[Cnt].NotaMidi    := Byte(qr.FieldByName('NOTA_MIDI').AsInteger);
        FItems[Cnt].Acao        := UpperCase(Trim(qr.FieldByName('ACAO').AsString));
        FItems[Cnt].Parametro   := Trim(qr.FieldByName('PARAMETRO').AsString);
        FItems[Cnt].Descricao   := Trim(qr.FieldByName('DESCRICAO').AsString);
        FItems[Cnt].Ativo       := UpperCase(Trim(qr.FieldByName('ATIVO').AsString)) = 'S';
        Inc(Cnt);
        qr.Next;
      end;
      qr.Close;
    except
    end;
  finally
    qr.Free;
  end;

  if WasHotKeysAtivos then
    AtivarGlobalHotKeys(True);
end;

function TVMixShortcutsMidiManager.ListarDispositivosMidi(ALista: TStrings): Integer;
var
  Cnt, I: UINT;
  Caps: TMidiInCapsA;
begin
  ALista.Clear;
  Cnt := midiInGetNumDevs;
  Result := Cnt;
  if Cnt = 0 then Exit;

  for I := 0 to Cnt - 1 do
  begin
    FillChar(Caps, SizeOf(Caps), 0);
    if midiInGetDevCapsA(I, @Caps, SizeOf(Caps)) = 0 then
      ALista.Add(Format('%d: %s', [I, Trim(StrPas(Caps.szPname))]))
    else
      ALista.Add(Format('Dispositivo MIDI %d', [I]));
  end;
end;

function TVMixShortcutsMidiManager.AbrirMidiDevice(ADeviceIndex: Integer; out AErro: string): Boolean;
var
  Res: DWORD;
begin
  Result := False;
  AErro := '';
  FecharMidiDevice;
  if (ADeviceIndex < 0) or (UINT(ADeviceIndex) >= midiInGetNumDevs) then
  begin
    AErro := 'Dispositivo MIDI nao disponivel.';
    Exit;
  end;

  Res := midiInOpen(FMidiHandle, UINT(ADeviceIndex), DWORD(FMsgWnd), 0, CALLBACK_WINDOW);
  if Res <> 0 then
  begin
    FMidiHandle := 0;
    AErro := 'Falha winmm midiInOpen codigo ' + IntToStr(Res);
    Exit;
  end;

  midiInStart(FMidiHandle);
  FMidiDeviceIndex := ADeviceIndex;
  SalvarPreferenciasMidiIni;
  Result := True;
end;

procedure TVMixShortcutsMidiManager.FecharMidiDevice;
begin
  if FMidiHandle <> 0 then
  begin
    try
      midiInStop(FMidiHandle);
      midiInClose(FMidiHandle);
    except
    end;
    FMidiHandle := 0;
  end;
  FMidiDeviceIndex := -1;
end;

procedure TVMixShortcutsMidiManager.LimparGlobalHotKeys;
var
  I: Integer;
begin
  if (FMsgWnd <> 0) and (FRegisteredCount > 0) then
  begin
    for I := 0 to FRegisteredCount - 1 do
      UnregisterHotKey(FMsgWnd, 9000 + I);
  end;
  FRegisteredCount := 0;
  FHotKeysAtivos := False;
end;

function TVMixShortcutsMidiManager.AtivarGlobalHotKeys(AEnable: Boolean; ASalvarIni: Boolean): Integer;
var
  I: Integer;
begin
  Result := 0;
  LimparGlobalHotKeys;
  if not AEnable then
  begin
    if ASalvarIni then
      SalvarPreferenciasMidiIni;
    Exit;
  end;

  FRegisteredCount := Length(FItems);
  for I := 0 to Length(FItems) - 1 do
  begin
    if FItems[I].Ativo and SameText(FItems[I].Origem, 'TECLADO') and (FItems[I].CodigoTecla > 0) then
    begin
      if RegisterHotKey(FMsgWnd, 9000 + I, FItems[I].Modificador, FItems[I].CodigoTecla) then
        Inc(Result);
    end;
  end;
  FHotKeysAtivos := Result > 0;
  if ASalvarIni then
    SalvarPreferenciasMidiIni;
end;

procedure TVMixShortcutsMidiManager.SalvarPreferenciasMidiIni;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini');
  try
    Ini.WriteBool('SHORTCUTS_MIDI', 'GlobalHotKeys', FHotKeysAtivos);
    Ini.WriteInteger('SHORTCUTS_MIDI', 'MidiDeviceIndex', FMidiDeviceIndex);
  finally
    Ini.Free;
  end;
end;

procedure TVMixShortcutsMidiManager.AplicarPreferenciasMidiIni;
var
  Ini: TIniFile;
  DevIdx: Integer;
  HkAtivo: Boolean;
  Err: string;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'LetrasConfig.ini');
  try
    HkAtivo := Ini.ReadBool('SHORTCUTS_MIDI', 'GlobalHotKeys', False);
    DevIdx := Ini.ReadInteger('SHORTCUTS_MIDI', 'MidiDeviceIndex', -1);
  finally
    Ini.Free;
  end;
  if HkAtivo then
    AtivarGlobalHotKeys(True);
  if DevIdx >= 0 then
    AbrirMidiDevice(DevIdx, Err);
end;

function TVMixShortcutsMidiManager.ProcessarTeclaFormulario(Key: Word; Shift: TShiftState): Boolean;
var
  ModMask: Byte;
  I: Integer;
begin
  Result := False;
  if Key = 0 then Exit;

  ModMask := 0;
  if ssAlt in Shift then ModMask := ModMask or 1;
  if ssCtrl in Shift then ModMask := ModMask or 2;
  if ssShift in Shift then ModMask := ModMask or 4;

  for I := 0 to Length(FItems) - 1 do
  begin
    if FItems[I].Ativo and SameText(FItems[I].Origem, 'TECLADO') and
       (FItems[I].CodigoTecla = Key) and (FItems[I].Modificador = ModMask) then
    begin
      if Assigned(FOnExecuteAction) then
        FOnExecuteAction(FItems[I].Acao, FItems[I].Parametro);
      Result := True;
      Exit;
    end;
  end;
end;

function TVMixShortcutsMidiManager.ObterAtalhos: TAtalhoArray;
begin
  Result := FItems;
end;

function TVMixShortcutsMidiManager.AdicionarOuAtualizarAtalho(const ARec: TAtalhoRegistro): Boolean;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
  IdUse: Integer;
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
        IdUse := ARec.IdAtalho;
        if IdUse <= 0 then
        begin
          IdUse := dmDados.ObterProximoID('GEN_ATALHOS_MAPEAMENTO_ID');
          qr.SQL.Text :=
            'INSERT INTO ATALHOS_MAPEAMENTO (ID_ATALHO, ORIGEM, CODIGO_TECLA, MODIFICADOR, CANAL_MIDI, NOTA_MIDI, ACAO, PARAMETRO, DESCRICAO, ATIVO) ' +
            'VALUES (:ID, :OR, :KT, :MD, :CM, :NM, :AC, :PA, :DS, :AT)';
        end
        else
        begin
          qr.SQL.Text :=
            'UPDATE ATALHOS_MAPEAMENTO SET ORIGEM = :OR, CODIGO_TECLA = :KT, MODIFICADOR = :MD, ' +
            '  CANAL_MIDI = :CM, NOTA_MIDI = :NM, ACAO = :AC, PARAMETRO = :PA, DESCRICAO = :DS, ATIVO = :AT ' +
            'WHERE ID_ATALHO = :ID';
        end;
        qr.ParamByName('ID').AsInteger := IdUse;
        qr.ParamByName('OR').AsString := Copy(UpperCase(Trim(ARec.Origem)), 1, 15);
        qr.ParamByName('KT').AsInteger := ARec.CodigoTecla;
        qr.ParamByName('MD').AsInteger := ARec.Modificador;
        qr.ParamByName('CM').AsInteger := ARec.CanalMidi;
        qr.ParamByName('NM').AsInteger := ARec.NotaMidi;
        qr.ParamByName('AC').AsString := Copy(UpperCase(Trim(ARec.Acao)), 1, 60);
        qr.ParamByName('PA').AsString := Copy(Trim(ARec.Parametro), 1, 120);
        qr.ParamByName('DS').AsString := Copy(Trim(ARec.Descricao), 1, 120);
        if ARec.Ativo then qr.ParamByName('AT').AsString := 'S' else qr.ParamByName('AT').AsString := 'N';
        qr.ExecSQL;
        Trans.Commit;
        RecarregarDoBanco;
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

function TVMixShortcutsMidiManager.ExcluirAtalho(AIdAtalho: Integer): Boolean;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) or (AIdAtalho <= 0) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text := 'DELETE FROM ATALHOS_MAPEAMENTO WHERE ID_ATALHO = :ID';
      qr.ParamByName('ID').AsInteger := AIdAtalho;
      try
        qr.ExecSQL;
        Trans.Commit;
        RecarregarDoBanco;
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
  G_ShortcutsMidiFinalized := True;
  FreeAndNil(G_ShortcutsMidi);

end.
