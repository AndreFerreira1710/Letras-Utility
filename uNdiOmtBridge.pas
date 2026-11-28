unit uNdiOmtBridge;

interface

uses
  Windows, SysUtils, Classes, Graphics,
  uVMixContracts;

type
  TNdiFrameHeader = packed record
    Magic: DWORD;      // 'NDIB' = $4249444E
    Width: Integer;
    Height: Integer;
    Stride: Integer;
    FrameSeq: Cardinal;
    PixelFormat: DWORD; // 1 = BGRA32
  end;

  TVMixNdiOmtClient = class
  private
    FShmHandle: THandle;
    FShmView: Pointer;
    FShmBytes: Integer;
    FPipeHandle: THandle;
    FSidecarProcess: THandle;
    FActive: Boolean;
    FFrameSeq: Cardinal;
    FLastPublishTick: DWORD;
    FScratchBmp: TBitmap;
    FLastStatus: string;
    function GarantirSharedMemory(AW, AH: Integer): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function SidecarExecutavelDisponivel: Boolean;
    function ObterStatusBadge: string;
    function IniciarPublicacao(out AStatusMsg: string): Boolean;
    procedure PararPublicacao;
    function PublicarFrameBitmap(ABmp: TBitmap): Boolean;
    function ConsultarFontesRede(out AFontes: TStringList): Boolean;

    property Active: Boolean read FActive;
    property FrameSeq: Cardinal read FFrameSeq;
    property LastStatus: string read FLastStatus;
  end;

function NdiOmtBridge: TVMixNdiOmtClient;
function NdiOmtBridgeAtivo: Boolean;

implementation

uses
  IdTCPClient, udmDados;

const
  NDI_MAGIC = $4249444E;

var
  G_NdiOmtBridge: TVMixNdiOmtClient = nil;
  G_NdiOmtFinalized: Boolean = False;

function NdiOmtBridgeAtivo: Boolean;
begin
  Result := (G_NdiOmtBridge <> nil) and (not G_NdiOmtFinalized);
end;

function NdiOmtBridge: TVMixNdiOmtClient;
begin
  if G_NdiOmtBridge = nil then
    G_NdiOmtBridge := TVMixNdiOmtClient.Create;
  Result := G_NdiOmtBridge;
end;

{ TVMixNdiOmtClient }

constructor TVMixNdiOmtClient.Create;
begin
  inherited Create;
  FShmHandle := 0;
  FShmView := nil;
  FShmBytes := 0;
  FPipeHandle := INVALID_HANDLE_VALUE;
  FSidecarProcess := 0;
  FActive := False;
  FFrameSeq := 0;
  FLastPublishTick := 0;
  FScratchBmp := TBitmap.Create;
  FScratchBmp.PixelFormat := pf32bit;
  FLastStatus := 'Inativo';
end;

destructor TVMixNdiOmtClient.Destroy;
begin
  PararPublicacao;
  FreeAndNil(FScratchBmp);
  inherited Destroy;
end;

function TVMixNdiOmtClient.SidecarExecutavelDisponivel: Boolean;
begin
  Result := (Trim(G_VMixCfg.NdiBridgeExePath) <> '') and FileExists(G_VMixCfg.NdiBridgeExePath);
end;

function TVMixNdiOmtClient.ObterStatusBadge: string;
var
  ExitCode: DWORD;
begin
  if not FActive then
  begin
    Result := 'NDI:OFF';
    Exit;
  end;
  if (FSidecarProcess <> 0) and GetExitCodeProcess(FSidecarProcess, ExitCode) and (ExitCode = STILL_ACTIVE) then
    Result := 'NDI:LIVE'
  else if FShmView <> nil then
    Result := 'NDI:SHM'
  else
    Result := 'NDI:OFF';
end;

function TVMixNdiOmtClient.GarantirSharedMemory(AW, AH: Integer): Boolean;
var
  ReqBytes: Integer;
  MapName: string;
begin
  Result := False;
  if (AW <= 0) or (AH <= 0) then Exit;
  ReqBytes := SizeOf(TNdiFrameHeader) + (AW * AH * 4);

  if (FShmView <> nil) and (FShmBytes >= ReqBytes) then
  begin
    Result := True;
    Exit;
  end;

  if FShmView <> nil then
  begin
    UnmapViewOfFile(FShmView);
    FShmView := nil;
  end;
  if FShmHandle <> 0 then
  begin
    CloseHandle(FShmHandle);
    FShmHandle := 0;
  end;

  MapName := Trim(G_VMixCfg.NdiSharedMemName);
  if MapName = '' then MapName := 'Local\LetrasUtilityFramePGM';

  FShmHandle := CreateFileMappingA(INVALID_HANDLE_VALUE, nil, PAGE_READWRITE, 0, ReqBytes, PAnsiChar(MapName));
  if FShmHandle = 0 then Exit;

  FShmView := MapViewOfFile(FShmHandle, FILE_MAP_ALL_ACCESS, 0, 0, ReqBytes);
  if FShmView = nil then
  begin
    CloseHandle(FShmHandle);
    FShmHandle := 0;
    Exit;
  end;

  FShmBytes := ReqBytes;
  Result := True;
end;

function TVMixNdiOmtClient.IniciarPublicacao(out AStatusMsg: string): Boolean;
var
  SI: TStartupInfo;
  PI: TProcessInformation;
  Cmd, PipeName: string;
begin
  Result := False;
  AStatusMsg := '';

  // Garante buffer compartilhado 1920x1080 inicial
  if not GarantirSharedMemory(1920, 1080) then
  begin
    FLastStatus := 'Falha ao alocar Shared Memory IPC.';
    AStatusMsg := FLastStatus;
    Exit;
  end;

  if SidecarExecutavelDisponivel and (FSidecarProcess = 0) then
  begin
    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    Cmd := Format('"%s" --publish "%s" --shm "%s" --pipe "%s" --omt-port %d',
      [G_VMixCfg.NdiBridgeExePath, G_VMixCfg.NdiPublishName,
       G_VMixCfg.NdiSharedMemName, G_VMixCfg.NdiPipeName, G_VMixCfg.OmtPort]);
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      FSidecarProcess := PI.hProcess;
      CloseHandle(PI.hThread);
    end;
  end;

  PipeName := Trim(G_VMixCfg.NdiPipeName);
  if PipeName <> '' then
  begin
    FPipeHandle := CreateFileA(PAnsiChar(PipeName), GENERIC_WRITE, 0, nil, OPEN_EXISTING, 0, 0);
  end;

  FActive := True;
  if (FPipeHandle = INVALID_HANDLE_VALUE) and (FSidecarProcess <> 0) and
     (Trim(G_VMixCfg.NdiPipeName) <> '') then
    FPipeHandle := CreateFileA(PAnsiChar(Trim(G_VMixCfg.NdiPipeName)), GENERIC_WRITE, 0, nil, OPEN_EXISTING, 0, 0);

  if FPipeHandle <> INVALID_HANDLE_VALUE then
    FLastStatus := 'NDI/OMT Ativo (Pipe + SharedMem: ' + G_VMixCfg.NdiPublishName + ')'
  else if SidecarExecutavelDisponivel then
    FLastStatus := 'SharedMem Ativo (Aguardando Pipe do Sidecar: ' + G_VMixCfg.NdiPublishName + ')'
  else
    FLastStatus := 'Buffer SharedMem Ativo (' + G_VMixCfg.NdiSharedMemName + ') - instale LetrasNdiBridge.exe para transmitir na rede';

  AStatusMsg := FLastStatus;
  Result := True;
end;

procedure TVMixNdiOmtClient.PararPublicacao;
begin
  FActive := False;
  if (FPipeHandle = INVALID_HANDLE_VALUE) and (FSidecarProcess <> 0) and
     (Trim(G_VMixCfg.NdiPipeName) <> '') then
    FPipeHandle := CreateFileA(PAnsiChar(Trim(G_VMixCfg.NdiPipeName)), GENERIC_WRITE, 0, nil, OPEN_EXISTING, 0, 0);

  if FPipeHandle <> INVALID_HANDLE_VALUE then
  begin
    CloseHandle(FPipeHandle);
    FPipeHandle := INVALID_HANDLE_VALUE;
  end;
  if FShmView <> nil then
  begin
    UnmapViewOfFile(FShmView);
    FShmView := nil;
  end;
  if FShmHandle <> 0 then
  begin
    CloseHandle(FShmHandle);
    FShmHandle := 0;
  end;
  FShmBytes := 0;
  if FSidecarProcess <> 0 then
  begin
    TerminateProcess(FSidecarProcess, 0);
    CloseHandle(FSidecarProcess);
    FSidecarProcess := 0;
  end;
  FLastStatus := 'Inativo';
end;

function TVMixNdiOmtClient.PublicarFrameBitmap(ABmp: TBitmap): Boolean;
var
  SrcBmp: TBitmap;
  Hdr: ^TNdiFrameHeader;
  Y, W, H, RowBytes: Integer;
  DstPtr: PByte;
  NotifyByte: Byte;
  Written, NowTick: DWORD;
begin
  Result := False;
  if (not FActive) or (ABmp = nil) or (ABmp.Width <= 0) or (ABmp.Height <= 0) then Exit;

  NowTick := GetTickCount;
  if (FFrameSeq > 0) and (DWORD(NowTick - FLastPublishTick) < 33) then
  begin
    Result := True;
    Exit;
  end;

  W := ABmp.Width;
  H := ABmp.Height;
  if not GarantirSharedMemory(W, H) then Exit;

  if ABmp.PixelFormat = pf32bit then
    SrcBmp := ABmp
  else
  begin
    if FScratchBmp = nil then
    begin
      FScratchBmp := TBitmap.Create;
      FScratchBmp.PixelFormat := pf32bit;
    end;
    if (FScratchBmp.Width <> W) or (FScratchBmp.Height <> H) then
    begin
      FScratchBmp.PixelFormat := pf32bit;
      FScratchBmp.Width := W;
      FScratchBmp.Height := H;
    end;
    FScratchBmp.Canvas.Draw(0, 0, ABmp);
    SrcBmp := FScratchBmp;
  end;

  Inc(FFrameSeq);
  FLastPublishTick := NowTick;
  Hdr := FShmView;
  Hdr^.Magic := NDI_MAGIC;
  Hdr^.Width := W;
  Hdr^.Height := H;
  Hdr^.Stride := W * 4;
  Hdr^.FrameSeq := FFrameSeq;
  Hdr^.PixelFormat := 1;

  RowBytes := W * 4;
  DstPtr := PByte(Integer(FShmView) + SizeOf(TNdiFrameHeader));
  for Y := 0 to H - 1 do
  begin
    Move(SrcBmp.ScanLine[Y]^, DstPtr^, RowBytes);
    Inc(DstPtr, RowBytes);
  end;

  if (FPipeHandle = INVALID_HANDLE_VALUE) and (FSidecarProcess <> 0) and
     (Trim(G_VMixCfg.NdiPipeName) <> '') then
    FPipeHandle := CreateFileA(PAnsiChar(Trim(G_VMixCfg.NdiPipeName)), GENERIC_WRITE, 0, nil, OPEN_EXISTING, 0, 0);

  if FPipeHandle <> INVALID_HANDLE_VALUE then
  begin
    NotifyByte := 1;
    if not WriteFile(FPipeHandle, NotifyByte, 1, Written, nil) then
    begin
      CloseHandle(FPipeHandle);
      FPipeHandle := INVALID_HANDLE_VALUE;
    end;
  end;
  Result := True;
end;

function TVMixNdiOmtClient.ConsultarFontesRede(out AFontes: TStringList): Boolean;
var
  Tcp: TIdTCPClient;
  Resp: string;
begin
  Result := False;
  AFontes := TStringList.Create;
  // Consulta porta de discovery OMT local se sidecar estiver ouvindo
  Tcp := TIdTCPClient.Create(nil);
  try
    Tcp.Host := '127.0.0.1';
    Tcp.Port := G_VMixCfg.OmtPort;
    Tcp.ReadTimeout := G_VMixCfg.NdiDiscoveryTimeoutMs;
    try
      Tcp.Connect(G_VMixCfg.NdiDiscoveryTimeoutMs);
      Tcp.WriteLn('LIST_SOURCES');
      Resp := Tcp.ReadLn(#10, G_VMixCfg.NdiDiscoveryTimeoutMs);
      Tcp.Disconnect;
      if Trim(Resp) <> '' then
      begin
        AFontes.CommaText := Resp;
        Result := True;
      end;
    except
    end;
  finally
    Tcp.Free;
  end;
end;

initialization

finalization
  G_NdiOmtFinalized := True;
  FreeAndNil(G_NdiOmtBridge);

end.
