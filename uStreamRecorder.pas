unit uStreamRecorder;

interface

uses
  Windows, SysUtils, Classes, Forms, SyncObjs, Math,
  uVMixContracts;

type
  TStreamProfileArray = array of TStreamProfileInfo;

  TStreamReaderThread = class(TThread)
  private
    FPipeRead: THandle;
    FOwner: TObject;
  protected
    procedure Execute; override;
  public
    constructor Create(APipeRead: THandle; AOwner: TObject);
  end;

  TVMixStreamRecorder = class
  private
    FLock: TCriticalSection;
    FProcessHandle: THandle;
    FPipeStdinWrite: THandle;
    FPipeStderrRead: THandle;
    FReaderThread: TStreamReaderThread;
    FStartTick: Cardinal;
    FTelemetry: TStreamTelemetry;
    FEncoderCache: string;
    procedure ParseStderrLine(const ALine: string);
    procedure LimparHandlesProcesso;
    function BuildFFmpegArgs(const AProfile: TStreamProfileInfo;
      const ARect: TRect; const ADShowAudioDev: string;
      const ADualRecordFile: string; out AOutputDesc: string): string;
  public
    constructor Create;
    destructor Destroy; override;

    function DetectarHardwareEncoders: string;
    function IniciarGravacaoOuStream(const AProfile: TStreamProfileInfo;
      AMonitorIdx: Integer; const ADShowAudioDev: string = '';
      AGravacaoLocalSimultanea: Boolean = False): Boolean;
    function Parar: Boolean;
    function ObterTelemetria: TStreamTelemetry;
    function EstaAtivo: Boolean;

    procedure ListarPerfisDoBanco(out APerfis: TStreamProfileArray);
    function SalvarPerfilNoBanco(var APerfil: TStreamProfileInfo): Boolean;
    function ExcluirPerfilNoBanco(AIdPerfil: Integer): Boolean;
  end;

function StreamRecorderEngine: TVMixStreamRecorder;

implementation

uses
  IB_Components, IB_Access, udmDados;

var
  G_StreamRecorder: TVMixStreamRecorder = nil;

function StreamRecorderEngine: TVMixStreamRecorder;
begin
  if G_StreamRecorder = nil then
    G_StreamRecorder := TVMixStreamRecorder.Create;
  Result := G_StreamRecorder;
end;

{ TStreamReaderThread }

constructor TStreamReaderThread.Create(APipeRead: THandle; AOwner: TObject);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FPipeRead := APipeRead;
  FOwner := AOwner;
  Resume;
end;

procedure TStreamReaderThread.Execute;
var
  Buf: array[0..4095] of Char;
  BytesRead: DWORD;
  RawBuf, Line: string;
  ReadStart, WriteEnd, ScanPos, NextStart, Cap, LenRem, Need: Integer;
begin
  Cap := 8192;
  SetLength(RawBuf, Cap);
  ReadStart := 1;
  WriteEnd := 0;

  while (not Terminated) and (FPipeRead <> 0) do
  begin
    if not ReadFile(FPipeRead, Buf, SizeOf(Buf), BytesRead, nil) then
      Break;
    if BytesRead = 0 then
      Break;

    LenRem := WriteEnd - ReadStart + 1;
    if (ReadStart > 1) and ((WriteEnd + Integer(BytesRead) > Cap) or (ReadStart > 4096)) then
    begin
      if LenRem > 0 then
        Move(RawBuf[ReadStart], RawBuf[1], LenRem);
      ReadStart := 1;
      WriteEnd := LenRem;
    end;

    Need := WriteEnd + Integer(BytesRead);
    if Need > Cap then
    begin
      while Cap < Need do
        Cap := Cap * 2;
      SetLength(RawBuf, Cap);
    end;

    Move(Buf[0], RawBuf[WriteEnd + 1], BytesRead);
    Inc(WriteEnd, BytesRead);

    while ReadStart <= WriteEnd do
    begin
      ScanPos := ReadStart;
      while (ScanPos <= WriteEnd) and (not (RawBuf[ScanPos] in [#13, #10])) do
        Inc(ScanPos);

      if ScanPos > WriteEnd then
        Break;

      SetString(Line, PChar(@RawBuf[ReadStart]), ScanPos - ReadStart);
      Line := Trim(Line);

      NextStart := ScanPos + 1;
      if (NextStart <= WriteEnd) and (RawBuf[NextStart] in [#10, #13]) and
         (RawBuf[NextStart] <> RawBuf[ScanPos]) then
        Inc(NextStart);
      ReadStart := NextStart;

      if (Line <> '') and (FOwner <> nil) then
        TVMixStreamRecorder(FOwner).ParseStderrLine(Line);
    end;

    if ReadStart > WriteEnd then
    begin
      ReadStart := 1;
      WriteEnd := 0;
    end;
  end;

  if (ReadStart <= WriteEnd) and (FOwner <> nil) then
  begin
    SetString(Line, PChar(@RawBuf[ReadStart]), WriteEnd - ReadStart + 1);
    Line := Trim(Line);
    if Line <> '' then
      TVMixStreamRecorder(FOwner).ParseStderrLine(Line);
  end;
end;

{ TVMixStreamRecorder }

constructor TVMixStreamRecorder.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FProcessHandle := 0;
  FPipeStdinWrite := 0;
  FPipeStderrRead := 0;
  FReaderThread := nil;
  FillChar(FTelemetry, SizeOf(FTelemetry), 0);
end;

destructor TVMixStreamRecorder.Destroy;
begin
  Parar;
  FreeAndNil(FLock);
  inherited Destroy;
end;

procedure TVMixStreamRecorder.LimparHandlesProcesso;
begin
  if FReaderThread <> nil then
  begin
    FReaderThread.Terminate;
    if FPipeStderrRead <> 0 then
    begin
      CloseHandle(FPipeStderrRead);
      FPipeStderrRead := 0;
    end;
    FReaderThread.WaitFor;
    FreeAndNil(FReaderThread);
  end;

  if FPipeStdinWrite <> 0 then
  begin
    CloseHandle(FPipeStdinWrite);
    FPipeStdinWrite := 0;
  end;
  if FPipeStderrRead <> 0 then
  begin
    CloseHandle(FPipeStderrRead);
    FPipeStderrRead := 0;
  end;
  if FProcessHandle <> 0 then
  begin
    CloseHandle(FProcessHandle);
    FProcessHandle := 0;
  end;
end;

function ExtractStatToken(const ALine, AKey: string): string;
var
  P, Q: Integer;
  S: string;
begin
  Result := '';
  P := Pos(AKey, ALine);
  if P <= 0 then Exit;
  P := P + Length(AKey);
  S := TrimLeft(Copy(ALine, P, MaxInt));
  Q := 1;
  while (Q <= Length(S)) and not (S[Q] in [' ', #9]) do
    Inc(Q);
  Result := Trim(Copy(S, 1, Q - 1));
end;

function ParseFloatInvariant(const AStr: string; const ADef: Double = 0.0): Double;
var
  S: string;
begin
  S := Trim(AStr);
  S := StringReplace(S, '.', DecimalSeparator, [rfReplaceAll]);
  S := StringReplace(S, ',', DecimalSeparator, [rfReplaceAll]);
  Result := StrToFloatDef(S, ADef);
end;

procedure TVMixStreamRecorder.ParseStderrLine(const ALine: string);
var
  TokFps, TokBr, TokDrop: string;
  ValBr: Double;
begin
  FLock.Enter;
  try
    if Pos('frame=', ALine) > 0 then
    begin
      TokFps := ExtractStatToken(ALine, 'fps=');
      if TokFps <> '' then
        FTelemetry.Fps := ParseFloatInvariant(TokFps, FTelemetry.Fps);

      TokBr := ExtractStatToken(ALine, 'bitrate=');
      TokBr := StringReplace(TokBr, 'kbits/s', '', [rfReplaceAll, rfIgnoreCase]);
      if (TokBr <> '') and (TokBr <> 'N/A') then
      begin
        ValBr := ParseFloatInvariant(TokBr, FTelemetry.BitrateKbps);
        FTelemetry.BitrateKbps := ValBr;
      end;

      TokDrop := ExtractStatToken(ALine, 'drop=');
      if TokDrop <> '' then
        FTelemetry.DroppedFrames := StrToIntDef(TokDrop, FTelemetry.DroppedFrames);
    end
    else if (Pos('Error', ALine) > 0) or (Pos('failed', LowerCase(ALine)) > 0) or
            (Pos('Connection refused', ALine) > 0) then
    begin
      FTelemetry.LastError := Copy(ALine, 1, 220);
    end;
  finally
    FLock.Leave;
  end;
end;

function TVMixStreamRecorder.DetectarHardwareEncoders: string;
var
  FFExe, Cmd, OutStr, Chunk: string;
  SA: TSecurityAttributes;
  hRead, hWrite: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buf: array[0..4095] of Char;
  BytesRead: DWORD;
  MS: TMemoryStream;
begin
  if FEncoderCache <> '' then
  begin
    Result := FEncoderCache;
    Exit;
  end;

  Result := 'libx264';
  if dmDados = nil then Exit;
  FFExe := dmDados.ResolverCaminhoFFmpeg;
  if (ExtractFilePath(FFExe) <> '') and (not FileExists(FFExe)) then Exit;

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

    Cmd := '"' + FFExe + '" -hide_banner -encoders';
    FillChar(PI, SizeOf(PI), 0);
    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
    begin
      CloseHandle(hWrite);
      hWrite := 0;

      MS := TMemoryStream.Create;
      try
        while ReadFile(hRead, Buf, SizeOf(Buf), BytesRead, nil) and (BytesRead > 0) do
          MS.WriteBuffer(Buf[0], BytesRead);
        if MS.Size > 0 then
        begin
          SetLength(Chunk, MS.Size);
          MS.Position := 0;
          MS.ReadBuffer(Chunk[1], MS.Size);
          OutStr := Chunk;
        end
        else
          OutStr := '';
      finally
        MS.Free;
      end;

      if WaitForSingleObject(PI.hProcess, 4000) = WAIT_TIMEOUT then
        TerminateProcess(PI.hProcess, 1);

      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);

      Result := '';
      if Pos('h264_nvenc', OutStr) > 0 then Result := Result + 'h264_nvenc ';
      if Pos('h264_qsv', OutStr) > 0 then Result := Result + 'h264_qsv ';
      if Pos('h264_amf', OutStr) > 0 then Result := Result + 'h264_amf ';
      Result := Trim(Result + 'libx264');
      FEncoderCache := Result;
    end;
  finally
    if hWrite <> 0 then CloseHandle(hWrite);
    if hRead <> 0 then CloseHandle(hRead);
  end;
end;

function TVMixStreamRecorder.BuildFFmpegArgs(const AProfile: TStreamProfileInfo;
  const ARect: TRect; const ADShowAudioDev: string;
  const ADualRecordFile: string; out AOutputDesc: string): string;
var
  W, H, CapW, CapH, Fps, VKbps, AKbps: Integer;
  VCodec, Preset, Proto, UrlFull, RecFile, RecDir, Ext, TeeEscRec: string;
  AudioIn: string;
begin
  Fps := EnsureRange(AProfile.Fps, 15, 60);
  VKbps := EnsureRange(AProfile.VideoKbps, 400, 35000);
  AKbps := EnsureRange(AProfile.AudioKbps, 64, 320);
  W := EnsureRange(AProfile.Largura, 640, 3840);
  H := EnsureRange(AProfile.Altura, 360, 2160);
  // H.264 exige largura e altura pares
  if (W mod 2) <> 0 then Dec(W);
  if (H mod 2) <> 0 then Dec(H);

  CapW := ARect.Right - ARect.Left;
  CapH := ARect.Bottom - ARect.Top;
  if (CapW mod 2) <> 0 then Dec(CapW);
  if (CapH mod 2) <> 0 then Dec(CapH);
  if CapW < 64 then CapW := 1280;
  if CapH < 64 then CapH := 720;

  VCodec := Trim(G_VMixCfg.StreamHwEncoder);
  if (VCodec = '') or SameText(VCodec, 'auto') then
    VCodec := 'libx264';

  Preset := Trim(AProfile.PresetEncoder);
  if Preset = '' then Preset := 'veryfast';

  if Trim(ADShowAudioDev) <> '' then
    AudioIn := Format('-f dshow -i audio="%s"', [ADShowAudioDev])
  else
    AudioIn := '-f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100';

  Result := Format(
    '-y -hide_banner -loglevel warning -stats ' +
    '-f gdigrab -framerate %d -offset_x %d -offset_y %d -video_size %dx%d -i desktop ' +
    '%s ' +
    '-vf scale=%d:%d,format=yuv420p ' +
    '-c:v %s ',
    [Fps, ARect.Left, ARect.Top, CapW, CapH, AudioIn, W, H, VCodec]);

  if SameText(VCodec, 'libx264') then
    Result := Result + Format('-preset %s -tune zerolatency ', [Preset])
  else if SameText(VCodec, 'h264_nvenc') then
    Result := Result + '-preset p4 -rc cbr '
  else
    Result := Result + '-preset fast ';

  Result := Result + Format('-b:v %dk -maxrate %dk -bufsize %dk -g %d -c:a aac -b:a %dk -ar 44100 ',
    [VKbps, VKbps, VKbps * 2, Fps * 2, AKbps]);

  Proto := UpperCase(Trim(AProfile.Protocolo));
  if (Proto = 'RTMP') or (Proto = 'RTMPS') or (Proto = 'SRT') then
  begin
    UrlFull := Trim(AProfile.ServerUrl);
    if (Trim(AProfile.StreamKey) <> '') and (Pos(AProfile.StreamKey, UrlFull) = 0) then
    begin
      if (Length(UrlFull) > 0) and (UrlFull[Length(UrlFull)] <> '/') then
        UrlFull := UrlFull + '/';
      UrlFull := UrlFull + Trim(AProfile.StreamKey);
    end;

    if ADualRecordFile <> '' then
    begin
      TeeEscRec := StringReplace(ADualRecordFile, '\', '/', [rfReplaceAll]);
      TeeEscRec := StringReplace(TeeEscRec, ':', '\:', [rfReplaceAll]);
      if Proto = 'SRT' then
        Result := Result + Format('-flags +global_header -f tee "[f=mpegts]%s|[f=mp4]%s"', [UrlFull, TeeEscRec])
      else
        Result := Result + Format('-flags +global_header -f tee "[f=flv]%s|[f=mp4]%s"', [UrlFull, TeeEscRec]);
      AOutputDesc := AProfile.ServerUrl + ' + ' + ExtractFileName(ADualRecordFile);
    end
    else
    begin
      if Proto = 'SRT' then
        Result := Result + Format('-f mpegts "%s"', [UrlFull])
      else
        Result := Result + Format('-f flv "%s"', [UrlFull]);
      AOutputDesc := AProfile.ServerUrl;
    end;
  end
  else
  begin
    RecDir := Trim(AProfile.RecordFolder);
    if RecDir = '' then
      RecDir := ExtractFilePath(ParamStr(0)) + 'RECORDINGS';
    if not ((Length(RecDir) >= 2) and ((RecDir[2] = ':') or (RecDir[1] = '\'))) then
      RecDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + RecDir);
    ForceDirectories(RecDir);

    Ext := LowerCase(Trim(AProfile.RecordFormat));
    if (Ext <> 'mp4') and (Ext <> 'mkv') then Ext := 'mp4';

    RecFile := IncludeTrailingPathDelimiter(RecDir) +
      'Culto_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.' + Ext;

    if Ext = 'mp4' then
      Result := Result + Format('-movflags +frag_keyframe+empty_moov "%s"', [RecFile])
    else
      Result := Result + Format('"%s"', [RecFile]);
    AOutputDesc := RecFile;
  end;
end;

function TVMixStreamRecorder.IniciarGravacaoOuStream(const AProfile: TStreamProfileInfo;
  AMonitorIdx: Integer; const ADShowAudioDev: string;
  AGravacaoLocalSimultanea: Boolean): Boolean;
var
  FFExe, Args, Cmd, OutDesc, DualFile, RecDir: string;
  Mon: TMonitor;
  Rct: TRect;
  SA: TSecurityAttributes;
  hStdinR, hStdinW, hStderrR, hStderrW: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  Result := False;
  if EstaAtivo then Parar;
  if dmDados = nil then Exit;

  FFExe := dmDados.ResolverCaminhoFFmpeg;
  if (ExtractFilePath(FFExe) <> '') and (not FileExists(FFExe)) then
  begin
    FLock.Enter;
    try
      FTelemetry.LastError := 'Executavel ffmpeg.exe nao encontrado em: ' + FFExe;
    finally
      FLock.Leave;
    end;
    Exit;
  end;

  if (AMonitorIdx >= 0) and (AMonitorIdx < Screen.MonitorCount) then
    Mon := Screen.Monitors[AMonitorIdx]
  else
    Mon := Screen.Monitors[0];
  Rct := Rect(Mon.Left, Mon.Top, Mon.Left + Mon.Width, Mon.Top + Mon.Height);

  DualFile := '';
  if AGravacaoLocalSimultanea and (UpperCase(Trim(AProfile.Protocolo)) <> 'FILE') then
  begin
    RecDir := Trim(AProfile.RecordFolder);
    if RecDir = '' then RecDir := ExtractFilePath(ParamStr(0)) + 'RECORDINGS';
    if not ((Length(RecDir) >= 2) and ((RecDir[2] = ':') or (RecDir[1] = '\'))) then
      RecDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + RecDir);
    ForceDirectories(RecDir);
    DualFile := IncludeTrailingPathDelimiter(RecDir) +
      'LiveBackup_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.mp4';
  end;

  Args := BuildFFmpegArgs(AProfile, Rct, ADShowAudioDev, DualFile, OutDesc);
  Cmd := '"' + FFExe + '" ' + Args;

  FillChar(SA, SizeOf(SA), 0);
  SA.nLength := SizeOf(SA);
  SA.bInheritHandle := True;

  hStdinR := 0; hStdinW := 0; hStderrR := 0; hStderrW := 0;
  if not CreatePipe(hStdinR, hStdinW, @SA, 0) then Exit;
  if not CreatePipe(hStderrR, hStderrW, @SA, 0) then
  begin
    CloseHandle(hStdinR); CloseHandle(hStdinW);
    Exit;
  end;

  SetHandleInformation(hStdinW, HANDLE_FLAG_INHERIT, 0);
  SetHandleInformation(hStderrR, HANDLE_FLAG_INHERIT, 0);

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
  SI.wShowWindow := SW_HIDE;
  SI.hStdInput := hStdinR;
  SI.hStdOutput := hStderrW;
  SI.hStdError := hStderrW;

  FillChar(PI, SizeOf(PI), 0);
  if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
  begin
    CloseHandle(hStdinR);
    CloseHandle(hStderrW);
    CloseHandle(PI.hThread);

    FProcessHandle := PI.hProcess;
    FPipeStdinWrite := hStdinW;
    FPipeStderrRead := hStderrR;
    FStartTick := GetTickCount;

    FLock.Enter;
    try
      FTelemetry.Active := True;
      FTelemetry.Mode := UpperCase(Trim(AProfile.Protocolo));
      FTelemetry.ProfileName := AProfile.Nome;
      FTelemetry.ElapsedSec := 0;
      FTelemetry.Fps := 0.0;
      FTelemetry.BitrateKbps := 0.0;
      FTelemetry.DroppedFrames := 0;
      FTelemetry.OutputTarget := OutDesc;
      FTelemetry.LastError := '';
    finally
      FLock.Leave;
    end;

    FReaderThread := TStreamReaderThread.Create(FPipeStderrRead, Self);
    Result := True;
  end
  else
  begin
    CloseHandle(hStdinR);
    CloseHandle(hStdinW);
    CloseHandle(hStderrR);
    CloseHandle(hStderrW);
    FLock.Enter;
    try
      FTelemetry.LastError := 'Falha CreateProcess ao iniciar ffmpeg.exe (' + IntToStr(GetLastError) + ').';
    finally
      FLock.Leave;
    end;
  end;
end;

function TVMixStreamRecorder.Parar: Boolean;
var
  QuitCmd: string;
  Written: DWORD;
begin
  Result := True;
  if FProcessHandle <> 0 then
  begin
    // Envia comando 'q' no stdin para FFmpeg finalizar o atomo moov do MP4/MKV corretamente
    if FPipeStdinWrite <> 0 then
    begin
      QuitCmd := 'q' + #13#10;
      WriteFile(FPipeStdinWrite, QuitCmd[1], Length(QuitCmd), Written, nil);
      FlushFileBuffers(FPipeStdinWrite);
    end;

    if WaitForSingleObject(FProcessHandle, 4500) = WAIT_TIMEOUT then
      TerminateProcess(FProcessHandle, 0);
  end;

  LimparHandlesProcesso;

  FLock.Enter;
  try
    FTelemetry.Active := False;
  finally
    FLock.Leave;
  end;
end;

function TVMixStreamRecorder.EstaAtivo: Boolean;
var
  Code: DWORD;
begin
  if FProcessHandle = 0 then
  begin
    Result := False;
    Exit;
  end;

  if GetExitCodeProcess(FProcessHandle, Code) and (Code = STILL_ACTIVE) then
    Result := True
  else
  begin
    LimparHandlesProcesso;
    FLock.Enter;
    try
      FTelemetry.Active := False;
    finally
      FLock.Leave;
    end;
    Result := False;
  end;
end;

function TVMixStreamRecorder.ObterTelemetria: TStreamTelemetry;
var
  IsRun: Boolean;
begin
  IsRun := EstaAtivo;
  FLock.Enter;
  try
    FTelemetry.Active := IsRun;
    if IsRun then
      FTelemetry.ElapsedSec := (GetTickCount - FStartTick) div 1000;
    Result := FTelemetry;
  finally
    FLock.Leave;
  end;
end;

procedure TVMixStreamRecorder.ListarPerfisDoBanco(out APerfis: TStreamProfileArray);
var
  qr: TIB_Query;
  Cnt: Integer;
begin
  SetLength(APerfis, 0);
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text :=
      'SELECT ID_PERFIL, NOME, PROTOCOLO, SERVIDOR_URL, CHAVE_STREAM, VIDEO_KBPS, ' +
      '       AUDIO_KBPS, FPS, LARGURA, ALTURA, ENCODER_PRESET, PASTA_GRAVACAO, ' +
      '       FORMATO_GRAVACAO, ATIVO ' +
      'FROM STREAM_PERFIS ORDER BY ID_PERFIL';
    try
      qr.Open;
      Cnt := 0;
      while not qr.Eof do
      begin
        SetLength(APerfis, Cnt + 1);
        APerfis[Cnt].IdPerfil := qr.FieldByName('ID_PERFIL').AsInteger;
        APerfis[Cnt].Nome := qr.FieldByName('NOME').AsString;
        APerfis[Cnt].Protocolo := qr.FieldByName('PROTOCOLO').AsString;
        APerfis[Cnt].ServerUrl := qr.FieldByName('SERVIDOR_URL').AsString;
        APerfis[Cnt].StreamKey := qr.FieldByName('CHAVE_STREAM').AsString;
        APerfis[Cnt].VideoKbps := qr.FieldByName('VIDEO_KBPS').AsInteger;
        APerfis[Cnt].AudioKbps := qr.FieldByName('AUDIO_KBPS').AsInteger;
        APerfis[Cnt].Fps := qr.FieldByName('FPS').AsInteger;
        APerfis[Cnt].Largura := qr.FieldByName('LARGURA').AsInteger;
        APerfis[Cnt].Altura := qr.FieldByName('ALTURA').AsInteger;
        APerfis[Cnt].PresetEncoder := qr.FieldByName('ENCODER_PRESET').AsString;
        APerfis[Cnt].RecordFolder := qr.FieldByName('PASTA_GRAVACAO').AsString;
        APerfis[Cnt].RecordFormat := qr.FieldByName('FORMATO_GRAVACAO').AsString;
        APerfis[Cnt].Ativo := UpperCase(Trim(qr.FieldByName('ATIVO').AsString)) = 'S';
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

function TVMixStreamRecorder.SalvarPerfilNoBanco(var APerfil: TStreamProfileInfo): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;

  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    try
      if APerfil.IdPerfil <= 0 then
      begin
        APerfil.IdPerfil := dmDados.ObterProximoID('GEN_STREAM_PERFIS_ID');
        qr.SQL.Text :=
          'INSERT INTO STREAM_PERFIS (ID_PERFIL, NOME, PROTOCOLO, SERVIDOR_URL, CHAVE_STREAM, ' +
          '  VIDEO_KBPS, AUDIO_KBPS, FPS, LARGURA, ALTURA, ENCODER_PRESET, PASTA_GRAVACAO, FORMATO_GRAVACAO, ATIVO) ' +
          'VALUES (:ID, :N, :P, :U, :K, :VK, :AK, :FPS, :W, :H, :PR, :PG, :FG, ''S'')';
      end
      else
      begin
        qr.SQL.Text :=
          'UPDATE STREAM_PERFIS SET NOME = :N, PROTOCOLO = :P, SERVIDOR_URL = :U, ' +
          '  CHAVE_STREAM = :K, VIDEO_KBPS = :VK, AUDIO_KBPS = :AK, FPS = :FPS, ' +
          '  LARGURA = :W, ALTURA = :H, ENCODER_PRESET = :PR, PASTA_GRAVACAO = :PG, FORMATO_GRAVACAO = :FG ' +
          'WHERE ID_PERFIL = :ID';
      end;
      qr.ParamByName('ID').AsInteger := APerfil.IdPerfil;
      qr.ParamByName('N').AsString := Copy(Trim(APerfil.Nome), 1, 80);
      qr.ParamByName('P').AsString := Copy(UpperCase(Trim(APerfil.Protocolo)), 1, 15);
      qr.ParamByName('U').AsString := Copy(Trim(APerfil.ServerUrl), 1, 300);
      qr.ParamByName('K').AsString := Copy(Trim(APerfil.StreamKey), 1, 300);
      qr.ParamByName('VK').AsInteger := EnsureRange(APerfil.VideoKbps, 300, 50000);
      qr.ParamByName('AK').AsInteger := EnsureRange(APerfil.AudioKbps, 64, 320);
      qr.ParamByName('FPS').AsInteger := EnsureRange(APerfil.Fps, 15, 60);
      qr.ParamByName('W').AsInteger := EnsureRange(APerfil.Largura, 320, 3840);
      qr.ParamByName('H').AsInteger := EnsureRange(APerfil.Altura, 240, 2160);
      qr.ParamByName('PR').AsString := Copy(Trim(APerfil.PresetEncoder), 1, 30);
      qr.ParamByName('PG').AsString := Copy(Trim(APerfil.RecordFolder), 1, 300);
      qr.ParamByName('FG').AsString := Copy(LowerCase(Trim(APerfil.RecordFormat)), 1, 10);
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
      Result := True;
    except
    end;
  finally
    qr.Free;
  end;
end;

function TVMixStreamRecorder.ExcluirPerfilNoBanco(AIdPerfil: Integer): Boolean;
var
  qr: TIB_Query;
begin
  Result := False;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) or (AIdPerfil <= 0) then Exit;
  qr := TIB_Query.Create(nil);
  try
    qr.IB_Connection := dmDados.cnMestre;
    qr.IB_Transaction := dmDados.IB_Transaction1;
    qr.SQL.Text := 'DELETE FROM STREAM_PERFIS WHERE ID_PERFIL = :ID';
    qr.ParamByName('ID').AsInteger := AIdPerfil;
    try
      qr.ExecSQL;
      dmDados.IB_Transaction1.CommitRetaining;
      Result := True;
    except
    end;
  finally
    qr.Free;
  end;
end;

initialization

finalization
  FreeAndNil(G_StreamRecorder);

end.
