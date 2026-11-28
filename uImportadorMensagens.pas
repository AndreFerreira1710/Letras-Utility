unit uImportadorMensagens;

interface

uses
  Windows, SysUtils, Classes, Forms, WinInet, Registry, IB_Components, IB_Access;

type
  TProcProgressoImport = procedure(const AMensagem: string; AAtual, ATotal: Integer) of object;

function ContarMensagensCadastradas: Integer;
function ContarParagrafosCadastrados: Integer;

function ImportarMensagensJSON(const ACaminhoJSON: string;
  AProgresso: TProcProgressoImport;
  out ATotalMsgs, ATotalPars: Integer;
  out AErro: string): Boolean;

function BaixarEImportarMensagensWeb(
  AProgresso: TProcProgressoImport;
  out ATotalMsgs, ATotalPars: Integer;
  out AErro: string): Boolean;

function LocalizarISQLExe: string;

implementation

uses udmDados, uCriptografia;

type
  TStreamWriterFast = class
  private
    FStream: TFileStream;
    FBuffer: array[0..65535] of Char;
    FBufPos: Integer;
    procedure Flush;
  public
    constructor Create(const AFileName: string);
    destructor Destroy; override;
    procedure WriteStr(const S: string);
    procedure WriteLn(const S: string);
  end;

constructor TStreamWriterFast.Create(const AFileName: string);
begin
  FStream := TFileStream.Create(AFileName, fmCreate);
  FBufPos := 0;
end;

destructor TStreamWriterFast.Destroy;
begin
  Flush;
  FStream.Free;
  inherited Destroy;
end;

procedure TStreamWriterFast.Flush;
begin
  if FBufPos > 0 then
  begin
    FStream.WriteBuffer(FBuffer[0], FBufPos);
    FBufPos := 0;
  end;
end;

procedure TStreamWriterFast.WriteStr(const S: string);
var
  Len, Written, Chunk: Integer;
begin
  Len := Length(S);
  if Len = 0 then Exit;
  Written := 0;
  while Written < Len do
  begin
    Chunk := sizeof(FBuffer) - FBufPos;
    if (Len - Written) < Chunk then
      Chunk := Len - Written;
    Move(S[Written + 1], FBuffer[FBufPos], Chunk);
    Inc(FBufPos, Chunk);
    Inc(Written, Chunk);
    if FBufPos >= sizeof(FBuffer) then
      Flush;
  end;
end;

procedure TStreamWriterFast.WriteLn(const S: string);
begin
  WriteStr(S);
  WriteStr(#13#10);
end;

function LocalizarISQLExe: string;
var
  AppDir, S: string;
  Reg: TRegistry;
begin
  Result := '';
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));

  // 1. bin\isql.exe no diretorio do executavel
  if FileExists(AppDir + 'bin\isql.exe') then
  begin
    Result := AppDir + 'bin\isql.exe';
    Exit;
  end;

  // 2. isql.exe na raiz do executavel
  if FileExists(AppDir + 'isql.exe') then
  begin
    Result := AppDir + 'isql.exe';
    Exit;
  end;

  // 3. Pastas do Firebird 2.5 relativas a instalacao
  if FileExists(AppDir + '..\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := ExpandFileName(AppDir + '..\Firebird\Firebird_2_5\bin\isql.exe');
    Exit;
  end;
  if FileExists(AppDir + '..\..\INSTALACAO\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := ExpandFileName(AppDir + '..\..\INSTALACAO\Firebird\Firebird_2_5\bin\isql.exe');
    Exit;
  end;
  if FileExists(AppDir + 'INSTALACAO\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := ExpandFileName(AppDir + 'INSTALACAO\Firebird\Firebird_2_5\bin\isql.exe');
    Exit;
  end;

  // 4. Locais padrao de instalacao do Firebird 2.5 no Windows
  if FileExists('C:\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := 'C:\Firebird\Firebird_2_5\bin\isql.exe';
    Exit;
  end;
  if FileExists('C:\Program Files\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := 'C:\Program Files\Firebird\Firebird_2_5\bin\isql.exe';
    Exit;
  end;
  if FileExists('C:\Program Files (x86)\Firebird\Firebird_2_5\bin\isql.exe') then
  begin
    Result := 'C:\Program Files (x86)\Firebird\Firebird_2_5\bin\isql.exe';
    Exit;
  end;

  // 5. Registro do Windows
  try
    Reg := TRegistry.Create(KEY_READ);
    try
      Reg.RootKey := HKEY_LOCAL_MACHINE;
      if Reg.OpenKeyReadOnly('SOFTWARE\Firebird Project\Firebird Server\Instances') then
      begin
        if Reg.ValueExists('DefaultInstance') then
        begin
          S := IncludeTrailingPathDelimiter(Reg.ReadString('DefaultInstance')) + 'bin\isql.exe';
          if FileExists(S) then
          begin
            Result := S;
            Exit;
          end;
        end;
      end;
    finally
      Reg.Free;
    end;
  except
  end;
end;

function ContarMensagensCadastradas: Integer;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text := 'SELECT COUNT(*) AS QTD FROM WMB_MENSAGENS';
      qr.Open;
      if not qr.IsEmpty then
        Result := qr.FieldByName('QTD').AsInteger;
      qr.Close;
      Trans.Commit;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function ContarParagrafosCadastrados: Integer;
var
  qr: TIB_Query;
  Trans: TIB_Transaction;
begin
  Result := 0;
  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then Exit;
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;
    qr := TIB_Query.Create(nil);
    try
      qr.IB_Connection := dmDados.cnMestre;
      qr.IB_Transaction := Trans;
      qr.SQL.Text := 'SELECT COUNT(*) AS QTD FROM WMB_PARAGRAFOS';
      qr.Open;
      if not qr.IsEmpty then
        Result := qr.FieldByName('QTD').AsInteger;
      qr.Close;
      Trans.Commit;
    finally
      qr.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function FastJsonScanString(var P: PChar; PEnd: PChar): string;
var
  PStart, PScan: PChar;
  Res: string;
  Idx: Integer;
begin
  // P aponta logo apos a aspa de abertura
  PStart := P;
  while P < PEnd do
  begin
    if P^ = '"' then
      Break;
    if P^ = '\' then
    begin
      Inc(P);
      if P < PEnd then
        Inc(P);
    end
    else
      Inc(P);
  end;

  // Decodifica PStart ate P e escapa aspas simples para SQL
  SetLength(Res, (P - PStart) * 2 + 8);
  Idx := 0;
  PScan := PStart;
  while PScan < P do
  begin
    if (PScan^ = '\') and ((PScan + 1) < P) then
    begin
      Inc(PScan);
      case PScan^ of
        '"': begin Inc(Idx); Res[Idx] := '"'; end;
        '\': begin Inc(Idx); Res[Idx] := '\'; end;
        '/': begin Inc(Idx); Res[Idx] := '/'; end;
        'n', 'r', 't': begin Inc(Idx); Res[Idx] := ' '; end;
      else
        Inc(Idx); Res[Idx] := PScan^;
      end;
    end
    else if PScan^ = '''' then
    begin
      Inc(Idx); Res[Idx] := '''';
      Inc(Idx); Res[Idx] := '''';
    end
    else
    begin
      Inc(Idx); Res[Idx] := PScan^;
    end;
    Inc(PScan);
  end;

  SetLength(Res, Idx);
  Result := Utf8ToAnsi(Res);
  if Result = '' then
    Result := Res;

  // Pula a aspa de fechamento se estiver nela
  if (P < PEnd) and (P^ = '"') then
    Inc(P);
end;

function ExecutarISQLOculto(const AExe, ACmdLine: string; AProgresso: TProcProgressoImport): Boolean;
var
  SI: TStartupInfo;
  PI: TProcessInformation;
  ExitCode: DWORD;
  T0, Elapsed: DWORD;
  Pct: Integer;
begin
  Result := False;
  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;

  if not CreateProcess(nil, PChar(ACmdLine), nil, nil, False,
    CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, nil, nil, SI, PI) then
    Exit;

  try
    T0 := GetTickCount;
    repeat
      Elapsed := (GetTickCount - T0) div 1000;
      // Curva suave de progresso visual de 20% a 95%
      Pct := 20 + Round((Elapsed / 52.0) * 75.0);
      if Pct > 96 then Pct := 96;

      if Assigned(AProgresso) then
        AProgresso(Format('Gravando acervo no Firebird em lote de alta performance... (%ds)', [Elapsed]), Pct, 100);

      Application.ProcessMessages;
    until WaitForSingleObject(PI.hProcess, 300) <> WAIT_TIMEOUT;

    GetExitCodeProcess(PI.hProcess, ExitCode);
    Result := (ExitCode = 0);
  finally
    CloseHandle(PI.hThread);
    CloseHandle(PI.hProcess);
  end;
end;

function ImportarMensagensJSON(const ACaminhoJSON: string;
  AProgresso: TProcProgressoImport;
  out ATotalMsgs, ATotalPars: Integer;
  out AErro: string): Boolean;
var
  FS: TFileStream;
  Buf: string;
  P, PEnd: PChar;
  ISQLExe, TempSQL, TargetDB, Cmd, SenhaFB: string;
  CodeStr, TitStr, LocStr, DateStr, DateBR, TradStr, ParText: string;
  AnoVal, IdMsg, IdPar, NumPar, QtdParMsg: Integer;
  Writer: TStreamWriterFast;
  dsql: TIB_DSQL;
  Trans: TIB_Transaction;
begin
  Result := False;
  AErro := '';
  ATotalMsgs := 0;
  ATotalPars := 0;

  if not FileExists(ACaminhoJSON) then
  begin
    AErro := 'Arquivo JSON nao encontrado em: ' + ACaminhoJSON;
    Exit;
  end;

  if (dmDados = nil) or (not dmDados.cnMestre.Connected) then
  begin
    AErro := 'Banco de dados desconectado.';
    Exit;
  end;

  if Assigned(AProgresso) then
    AProgresso('Lendo acervo de mensagens do disco...', 5, 100);

  FS := TFileStream.Create(ACaminhoJSON, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Buf, FS.Size);
    if FS.Size > 0 then
      FS.ReadBuffer(Buf[1], FS.Size);
  finally
    FS.Free;
  end;

  if Length(Buf) < 100 then
  begin
    AErro := 'Arquivo JSON vazio ou invalido.';
    Exit;
  end;

  ISQLExe := LocalizarISQLExe;

  { ========================================================================
    MODO 1: EXECUCAO ULTRA-RAPIDA VIA ISQL BATCH (~50 SEGUNDOS)
    ======================================================================== }
  if ISQLExe <> '' then
  begin
    if Assigned(AProgresso) then
      AProgresso('Gerando lote de insercao ultra-rapido...', 12, 100);

    TempSQL := ExtractFilePath(ParamStr(0)) + 'DATA\temp_import_wmb.sql';
    Writer := TStreamWriterFast.Create(TempSQL);
    try
      P := PChar(Buf);
      PEnd := P + Length(Buf);
      IdMsg := 0;
      IdPar := 0;

      Writer.WriteLn('SET AUTODDL ON;');
      Writer.WriteLn('SET TERM ^ ;');
      Writer.WriteLn('EXECUTE BLOCK AS BEGIN');
      Writer.WriteLn('  IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = ''WMB_PARAGRAFOS'')) THEN');
      Writer.WriteLn('    EXECUTE STATEMENT ''DROP TABLE WMB_PARAGRAFOS'';');
      Writer.WriteLn('  IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = ''WMB_MENSAGENS'')) THEN');
      Writer.WriteLn('    EXECUTE STATEMENT ''DROP TABLE WMB_MENSAGENS'';');
      Writer.WriteLn('END^');
      Writer.WriteLn('SET TERM ; ^');
      Writer.WriteLn('COMMIT;');

      Writer.WriteLn('CREATE TABLE WMB_MENSAGENS (');
      Writer.WriteLn('  ID_MENSAGEM INTEGER NOT NULL PRIMARY KEY,');
      Writer.WriteLn('  CODIGO VARCHAR(30) NOT NULL,');
      Writer.WriteLn('  TITULO VARCHAR(200) NOT NULL,');
      Writer.WriteLn('  LOCAL_SERMAO VARCHAR(150),');
      Writer.WriteLn('  DATA_SERMAO VARCHAR(20),');
      Writer.WriteLn('  DATA_FORMATADA VARCHAR(15),');
      Writer.WriteLn('  ANO INTEGER NOT NULL,');
      Writer.WriteLn('  TRADUCAO VARCHAR(120),');
      Writer.WriteLn('  QTD_PARAGRAFOS INTEGER NOT NULL');
      Writer.WriteLn(');');

      Writer.WriteLn('CREATE TABLE WMB_PARAGRAFOS (');
      Writer.WriteLn('  ID_PARAGRAFO INTEGER NOT NULL PRIMARY KEY,');
      Writer.WriteLn('  ID_MENSAGEM INTEGER NOT NULL,');
      Writer.WriteLn('  CODIGO_MENSAGEM VARCHAR(30) NOT NULL,');
      Writer.WriteLn('  ANO INTEGER NOT NULL,');
      Writer.WriteLn('  NUM_PARAGRAFO INTEGER NOT NULL,');
      Writer.WriteLn('  TEXTO VARCHAR(7800) NOT NULL');
      Writer.WriteLn(');');
      Writer.WriteLn('COMMIT;');

      while P < PEnd do
      begin
        if (P^ = '{') and ((P + 1)^ = '"') and ((P + 2)^ = 'c') and
           ((P + 3)^ = 'o') and ((P + 4)^ = 'd') and ((P + 5)^ = 'e') then
        begin
          Inc(IdMsg);
          CodeStr := ''; TitStr := ''; LocStr := ''; DateStr := ''; TradStr := '';
          AnoVal := 0; QtdParMsg := 0;
          Inc(P);

          while (P < PEnd) and (P^ <> '[') do
          begin
            if (P^ = '"') and ((P + 1)^ = 'c') and ((P + 2)^ = 'o') and ((P + 3)^ = 'd') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              CodeStr := Copy(FastJsonScanString(P, PEnd), 1, 28);
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'i') and ((P + 3)^ = 't') and ((P + 4)^ = 'l') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TitStr := Copy(FastJsonScanString(P, PEnd), 1, 195);
            end
            else if (P^ = '"') and ((P + 1)^ = 'p') and ((P + 2)^ = 'l') and ((P + 3)^ = 'a') and ((P + 4)^ = 'c') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              LocStr := Copy(FastJsonScanString(P, PEnd), 1, 145);
            end
            else if (P^ = '"') and ((P + 1)^ = 'd') and ((P + 2)^ = 'a') and ((P + 3)^ = 't') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              DateStr := Copy(FastJsonScanString(P, PEnd), 1, 18);
            end
            else if (P^ = '"') and ((P + 1)^ = 'y') and ((P + 2)^ = 'e') and ((P + 3)^ = 'a') and ((P + 4)^ = 'r') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (not (P^ in ['0'..'9'])) do Inc(P);
              AnoVal := 0;
              while (P < PEnd) and (P^ in ['0'..'9']) do
              begin
                AnoVal := AnoVal * 10 + (Ord(P^) - Ord('0'));
                Inc(P);
              end;
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'r') and ((P + 3)^ = 'a') and ((P + 4)^ = 'n') and ((P + 5)^ = 's') and ((P + 6)^ = 'l') and ((P + 7)^ = 'a') and ((P + 8)^ = 't') and ((P + 9)^ = 'i') and ((P + 10)^ = 'o') and ((P + 11)^ = 'n') and ((P + 12)^ = '"') then
            begin
              Inc(P, 13);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TradStr := Copy(FastJsonScanString(P, PEnd), 1, 115);
            end
            else
              Inc(P);
          end;

          if Length(DateStr) = 8 then
            DateBR := Copy(DateStr, 7, 2) + '/' + Copy(DateStr, 5, 2) + '/' + Copy(DateStr, 1, 4)
          else
            DateBR := DateStr;

          if (P < PEnd) and (P^ = '[') then
          begin
            Inc(P);
            while (P < PEnd) and (P^ <> ']') do
            begin
              if P^ = '{' then
              begin
                NumPar := 0;
                ParText := '';
                Inc(P);

                while (P < PEnd) and (P^ <> '}') do
                begin
                  if (P^ = '"') and ((P + 1)^ = 'p') and ((P + 2)^ = 'a') and ((P + 3)^ = 'r') and ((P + 4)^ = 'a') and ((P + 5)^ = 'g') and ((P + 6)^ = 'r') and ((P + 7)^ = 'a') and ((P + 8)^ = 'p') and ((P + 9)^ = 'h') and ((P + 10)^ = '"') then
                  begin
                    Inc(P, 11);
                    while (P < PEnd) and (not (P^ in ['0'..'9'])) do Inc(P);
                    NumPar := 0;
                    while (P < PEnd) and (P^ in ['0'..'9']) do
                    begin
                      NumPar := NumPar * 10 + (Ord(P^) - Ord('0'));
                      Inc(P);
                    end;
                  end
                  else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'e') and ((P + 3)^ = 'x') and ((P + 4)^ = 't') and ((P + 5)^ = '"') then
                  begin
                    Inc(P, 6);
                    while (P < PEnd) and (P^ <> '"') do Inc(P);
                    Inc(P);
                    ParText := FastJsonScanString(P, PEnd);
                  end
                  else
                    Inc(P);
                end;

                if ParText <> '' then
                begin
                  Inc(IdPar);
                  Inc(QtdParMsg);
                  if Length(ParText) > 7750 then
                    ParText := Copy(ParText, 1, 7750);
                  Writer.WriteLn(Format('INSERT INTO WMB_PARAGRAFOS (ID_PARAGRAFO, ID_MENSAGEM, CODIGO_MENSAGEM, ANO, NUM_PARAGRAFO, TEXTO) VALUES (%d, %d, ''%s'', %d, %d, ''%s'');',
                    [IdPar, IdMsg, CodeStr, AnoVal, NumPar, ParText]));
                  if IdPar mod 3000 = 0 then
                    Writer.WriteLn('COMMIT;');
                end;
              end
              else
                Inc(P);
            end;
          end;

          Writer.WriteLn(Format('INSERT INTO WMB_MENSAGENS (ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_SERMAO, DATA_FORMATADA, ANO, TRADUCAO, QTD_PARAGRAFOS) VALUES (%d, ''%s'', ''%s'', ''%s'', ''%s'', ''%s'', %d, ''%s'', %d);',
            [IdMsg, CodeStr, TitStr, LocStr, DateStr, DateBR, AnoVal, TradStr, QtdParMsg]));
        end
        else
          Inc(P);
      end;

      Writer.WriteLn('COMMIT;');
      Writer.WriteLn('CREATE INDEX IDX_WMB_MSG_ANO ON WMB_MENSAGENS (ANO);');
      Writer.WriteLn('CREATE INDEX IDX_WMB_MSG_CODIGO ON WMB_MENSAGENS (CODIGO);');
      Writer.WriteLn('CREATE INDEX IDX_WMB_MSG_TITULO ON WMB_MENSAGENS (TITULO);');
      Writer.WriteLn('CREATE INDEX IDX_WMB_PAR_MSG ON WMB_PARAGRAFOS (ID_MENSAGEM, NUM_PARAGRAFO);');
      Writer.WriteLn('CREATE INDEX IDX_WMB_PAR_COD ON WMB_PARAGRAFOS (CODIGO_MENSAGEM, NUM_PARAGRAFO);');
      Writer.WriteLn('CREATE INDEX IDX_WMB_PAR_ANO ON WMB_PARAGRAFOS (ANO);');
      Writer.WriteLn('COMMIT;');
      Writer.WriteLn('EXIT;');
    finally
      Writer.Free;
    end;

    // Desconecta temporariamente o Delphi para liberar bloqueios de metadados
    dmDados.cnMestre.Connected := False;
    try
      TargetDB := G_BancoFB;
      if (G_ServidorFB <> '') and (G_ServidorFB <> '127.0.0.1') and (G_ServidorFB <> 'localhost') then
        TargetDB := G_ServidorFB + ':' + TargetDB
      else if (Pos(':', TargetDB) = 0) or (TargetDB[2] = ':') then
        TargetDB := '127.0.0.1:' + TargetDB;

      SenhaFB := Trim(G_SenhaFB);
      if (Trim(G_UsuarioFB) = '') or (SenhaFB = '') then
      begin
        AErro := 'Credenciais do Firebird n'#227'o configuradas em LetrasConfig.ini.';
        Exit;
      end;

      SetEnvironmentVariable('ISC_USER', PChar(Trim(G_UsuarioFB)));
      SetEnvironmentVariable('ISC_PASSWORD', PChar(SenhaFB));
      try
        Cmd := Format('"%s" "%s" -ch WIN1252 -i "%s"',
          [ISQLExe, TargetDB, TempSQL]);

        if not ExecutarISQLOculto(ISQLExe, Cmd, AProgresso) then
        begin
          AErro := 'Falha ao executar o processo de importacao em lote do Firebird (isql.exe).';
          Exit;
        end;
      finally
        SetEnvironmentVariable('ISC_USER', nil);
        SetEnvironmentVariable('ISC_PASSWORD', nil);
      end;
    finally
      // Reconecta a conexao principal do sistema
      try
        dmDados.cnMestre.Connected := True;
      except
      end;
      if FileExists(TempSQL) then
        DeleteFile(TempSQL);
    end;

    ATotalMsgs := ContarMensagensCadastradas;
    ATotalPars := ContarParagrafosCadastrados;
    Result := (ATotalMsgs > 0);
    Exit;
  end;

  { ========================================================================
    MODO 2: FALLBACK NATIVO DELPHI COM TIB_DSQL E DESCONEXAO DE INDICES
    ======================================================================== }
  Trans := TIB_Transaction.Create(nil);
  try
    Trans.IB_Connection := dmDados.cnMestre;
    Trans.Isolation := tiCommitted;

    dsql := TIB_DSQL.Create(nil);
    try
      dsql.IB_Connection  := dmDados.cnMestre;
      dsql.IB_Transaction := Trans;

      if Assigned(AProgresso) then
        AProgresso('Preparando tabelas e removendo indices...', 10, 100);

      // 1. Remove indices secundarios antes da insercao em lote
      Trans.StartTransaction;
      try
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_PAR_MSG'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_PAR_COD'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_PAR_ANO'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_MSG_ANO'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_MSG_CODIGO'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DROP INDEX IDX_WMB_MSG_TITULO'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'DELETE FROM WMB_PARAGRAFOS'; dsql.ExecSQL;
        dsql.SQL.Text := 'DELETE FROM WMB_MENSAGENS'; dsql.ExecSQL;
        Trans.Commit;
      except
        on E: Exception do
        begin
          Trans.Rollback;
          AErro := 'Falha ao limpar tabelas: ' + E.Message;
          Exit;
        end;
      end;

      Trans.StartTransaction;
      dsql.SQL.Text :=
        'INSERT INTO WMB_PARAGRAFOS (ID_PARAGRAFO, ID_MENSAGEM, CODIGO_MENSAGEM, ANO, NUM_PARAGRAFO, TEXTO) ' +
        'VALUES (:P_ID, :P_IDMSG, :P_COD, :P_ANO, :P_NUM, :P_TXT)';
      dsql.Prepare;

      P := PChar(Buf);
      PEnd := P + Length(Buf);
      IdMsg := 0;
      IdPar := 0;

      while P < PEnd do
      begin
        if (P^ = '{') and ((P + 1)^ = '"') and ((P + 2)^ = 'c') and
           ((P + 3)^ = 'o') and ((P + 4)^ = 'd') and ((P + 5)^ = 'e') then
        begin
          Inc(IdMsg);
          CodeStr := ''; TitStr := ''; LocStr := ''; DateStr := ''; TradStr := '';
          AnoVal := 0; QtdParMsg := 0;
          Inc(P);

          while (P < PEnd) and (P^ <> '[') do
          begin
            if (P^ = '"') and ((P + 1)^ = 'c') and ((P + 2)^ = 'o') and ((P + 3)^ = 'd') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              CodeStr := Copy(FastJsonScanString(P, PEnd), 1, 28);
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'i') and ((P + 3)^ = 't') and ((P + 4)^ = 'l') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TitStr := Copy(FastJsonScanString(P, PEnd), 1, 195);
            end
            else if (P^ = '"') and ((P + 1)^ = 'p') and ((P + 2)^ = 'l') and ((P + 3)^ = 'a') and ((P + 4)^ = 'c') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              LocStr := Copy(FastJsonScanString(P, PEnd), 1, 145);
            end
            else if (P^ = '"') and ((P + 1)^ = 'd') and ((P + 2)^ = 'a') and ((P + 3)^ = 't') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              DateStr := Copy(FastJsonScanString(P, PEnd), 1, 18);
            end
            else if (P^ = '"') and ((P + 1)^ = 'y') and ((P + 2)^ = 'e') and ((P + 3)^ = 'a') and ((P + 4)^ = 'r') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (not (P^ in ['0'..'9'])) do Inc(P);
              AnoVal := 0;
              while (P < PEnd) and (P^ in ['0'..'9']) do
              begin
                AnoVal := AnoVal * 10 + (Ord(P^) - Ord('0'));
                Inc(P);
              end;
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'r') and ((P + 3)^ = 'a') and ((P + 4)^ = 'n') and ((P + 5)^ = 's') and ((P + 6)^ = 'l') and ((P + 7)^ = 'a') and ((P + 8)^ = 't') and ((P + 9)^ = 'i') and ((P + 10)^ = 'o') and ((P + 11)^ = 'n') and ((P + 12)^ = '"') then
            begin
              Inc(P, 13);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TradStr := Copy(FastJsonScanString(P, PEnd), 1, 115);
            end
            else
              Inc(P);
          end;

          if Length(DateStr) = 8 then
            DateBR := Copy(DateStr, 7, 2) + '/' + Copy(DateStr, 5, 2) + '/' + Copy(DateStr, 1, 4)
          else
            DateBR := DateStr;

          if (P < PEnd) and (P^ = '[') then
          begin
            Inc(P);
            while (P < PEnd) and (P^ <> ']') do
            begin
              if P^ = '{' then
              begin
                NumPar := 0;
                ParText := '';
                Inc(P);

                while (P < PEnd) and (P^ <> '}') do
                begin
                  if (P^ = '"') and ((P + 1)^ = 'p') and ((P + 2)^ = 'a') and ((P + 3)^ = 'r') and ((P + 4)^ = 'a') and ((P + 5)^ = 'g') and ((P + 6)^ = 'r') and ((P + 7)^ = 'a') and ((P + 8)^ = 'p') and ((P + 9)^ = 'h') and ((P + 10)^ = '"') then
                  begin
                    Inc(P, 11);
                    while (P < PEnd) and (not (P^ in ['0'..'9'])) do Inc(P);
                    NumPar := 0;
                    while (P < PEnd) and (P^ in ['0'..'9']) do
                    begin
                      NumPar := NumPar * 10 + (Ord(P^) - Ord('0'));
                      Inc(P);
                    end;
                  end
                  else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'e') and ((P + 3)^ = 'x') and ((P + 4)^ = 't') and ((P + 5)^ = '"') then
                  begin
                    Inc(P, 6);
                    while (P < PEnd) and (P^ <> '"') do Inc(P);
                    Inc(P);
                    ParText := FastJsonScanString(P, PEnd);
                  end
                  else
                    Inc(P);
                end;

                if ParText <> '' then
                begin
                  Inc(IdPar);
                  Inc(QtdParMsg);
                  dsql.ParamByName('P_ID').AsInteger    := IdPar;
                  dsql.ParamByName('P_IDMSG').AsInteger := IdMsg;
                  dsql.ParamByName('P_COD').AsString    := Copy(CodeStr, 1, 30);
                  dsql.ParamByName('P_ANO').AsInteger   := AnoVal;
                  dsql.ParamByName('P_NUM').AsInteger   := NumPar;
                  dsql.ParamByName('P_TXT').AsString    := Copy(ParText, 1, 7800);
                  dsql.ExecSQL;

                  if IdPar mod 5000 = 0 then
                  begin
                    Trans.Commit;
                    Trans.StartTransaction;
                    dsql.Prepare;
                  end;
                end;
              end
              else
                Inc(P);
            end;
          end;

          if Assigned(AProgresso) and ((IdMsg mod 15 = 0) or (IdMsg = 415)) then
          begin
            AProgresso(Format('Processando Mensagem %d de 415: %s (%d '#167')...',
              [IdMsg, TitStr, QtdParMsg]), IdMsg, 415);
            Application.ProcessMessages;
          end;
        end
        else
          Inc(P);
      end;

      Trans.Commit;

      // 2. Grava cabecalhos de mensagens
      if Assigned(AProgresso) then
        AProgresso('Gravando catalogo de sermoes...', 92, 100);

      Trans.StartTransaction;
      dsql.SQL.Text :=
        'INSERT INTO WMB_MENSAGENS ' +
        '  (ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_SERMAO, DATA_FORMATADA, ANO, TRADUCAO, QTD_PARAGRAFOS) ' +
        'VALUES ' +
        '  (:P_ID, :P_COD, :P_TIT, :P_LOC, :P_DATA, :P_DATABR, :P_ANO, :P_TRAD, :P_QTD)';
      dsql.Prepare;

      P := PChar(Buf);
      IdMsg := 0;
      while P < PEnd do
      begin
        if (P^ = '{') and ((P + 1)^ = '"') and ((P + 2)^ = 'c') and
           ((P + 3)^ = 'o') and ((P + 4)^ = 'd') and ((P + 5)^ = 'e') then
        begin
          Inc(IdMsg);
          CodeStr := ''; TitStr := ''; LocStr := ''; DateStr := ''; TradStr := '';
          AnoVal := 0;
          Inc(P);

          while (P < PEnd) and (P^ <> '[') do
          begin
            if (P^ = '"') and ((P + 1)^ = 'c') and ((P + 2)^ = 'o') and ((P + 3)^ = 'd') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              CodeStr := Copy(FastJsonScanString(P, PEnd), 1, 28);
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'i') and ((P + 3)^ = 't') and ((P + 4)^ = 'l') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TitStr := Copy(FastJsonScanString(P, PEnd), 1, 195);
            end
            else if (P^ = '"') and ((P + 1)^ = 'p') and ((P + 2)^ = 'l') and ((P + 3)^ = 'a') and ((P + 4)^ = 'c') and ((P + 5)^ = 'e') and ((P + 6)^ = '"') then
            begin
              Inc(P, 7);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              LocStr := Copy(FastJsonScanString(P, PEnd), 1, 145);
            end
            else if (P^ = '"') and ((P + 1)^ = 'd') and ((P + 2)^ = 'a') and ((P + 3)^ = 't') and ((P + 4)^ = 'e') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              DateStr := Copy(FastJsonScanString(P, PEnd), 1, 18);
            end
            else if (P^ = '"') and ((P + 1)^ = 'y') and ((P + 2)^ = 'e') and ((P + 3)^ = 'a') and ((P + 4)^ = 'r') and ((P + 5)^ = '"') then
            begin
              Inc(P, 6);
              while (P < PEnd) and (not (P^ in ['0'..'9'])) do Inc(P);
              AnoVal := 0;
              while (P < PEnd) and (P^ in ['0'..'9']) do
              begin
                AnoVal := AnoVal * 10 + (Ord(P^) - Ord('0'));
                Inc(P);
              end;
            end
            else if (P^ = '"') and ((P + 1)^ = 't') and ((P + 2)^ = 'r') and ((P + 3)^ = 'a') and ((P + 4)^ = 'n') and ((P + 5)^ = 's') and ((P + 6)^ = 'l') and ((P + 7)^ = 'a') and ((P + 8)^ = 't') and ((P + 9)^ = 'i') and ((P + 10)^ = 'o') and ((P + 11)^ = 'n') and ((P + 12)^ = '"') then
            begin
              Inc(P, 13);
              while (P < PEnd) and (P^ <> '"') do Inc(P);
              Inc(P);
              TradStr := Copy(FastJsonScanString(P, PEnd), 1, 115);
            end
            else
              Inc(P);
          end;

          if Length(DateStr) = 8 then
            DateBR := Copy(DateStr, 7, 2) + '/' + Copy(DateStr, 5, 2) + '/' + Copy(DateStr, 1, 4)
          else
            DateBR := DateStr;

          dsql.ParamByName('P_ID').AsInteger     := IdMsg;
          dsql.ParamByName('P_COD').AsString     := Copy(CodeStr, 1, 30);
          dsql.ParamByName('P_TIT').AsString     := Copy(TitStr, 1, 200);
          dsql.ParamByName('P_LOC').AsString     := Copy(LocStr, 1, 150);
          dsql.ParamByName('P_DATA').AsString    := Copy(DateStr, 1, 20);
          dsql.ParamByName('P_DATABR').AsString  := Copy(DateBR, 1, 15);
          dsql.ParamByName('P_ANO').AsInteger    := AnoVal;
          dsql.ParamByName('P_TRAD').AsString    := Copy(TradStr, 1, 120);
          dsql.ParamByName('P_QTD').AsInteger    := 0;
          dsql.ExecSQL;
        end
        else
          Inc(P);
      end;
      Trans.Commit;

      // 3. Recria os indices secundários após a inserção (Firebird cria em <1s)
      if Assigned(AProgresso) then
        AProgresso('Reconstruindo indices de busca rapida...', 97, 100);

      Trans.StartTransaction;
      try
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_MSG_ANO ON WMB_MENSAGENS (ANO)'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_MSG_CODIGO ON WMB_MENSAGENS (CODIGO)'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_MSG_TITULO ON WMB_MENSAGENS (TITULO)'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_PAR_MSG ON WMB_PARAGRAFOS (ID_MENSAGEM, NUM_PARAGRAFO)'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_PAR_COD ON WMB_PARAGRAFOS (CODIGO_MENSAGEM, NUM_PARAGRAFO)'; try dsql.ExecSQL; except end;
        dsql.SQL.Text := 'CREATE INDEX IDX_WMB_PAR_ANO ON WMB_PARAGRAFOS (ANO)'; try dsql.ExecSQL; except end;
        Trans.Commit;
      except
        Trans.Rollback;
      end;

      ATotalMsgs := IdMsg;
      ATotalPars := IdPar;
      Result := (IdMsg > 0);
    finally
      dsql.Free;
    end;
  finally
    Trans.Free;
  end;
end;

function BaixarEImportarMensagensWeb(
  AProgresso: TProcProgressoImport;
  out ATotalMsgs, ATotalPars: Integer;
  out AErro: string): Boolean;
var
  hInet, hUrl: HINTERNET;
  Buffer: array[0..32767] of Char;
  BytesRead: DWORD;
  RawUTF8, Url, DestinoJSON: string;
begin
  Result := False;
  AErro := '';
  ATotalMsgs := 0;
  ATotalPars := 0;

  DestinoJSON := ExtractFilePath(ParamStr(0)) + 'DATA\mensagens_wmb_completo.json';

  if Assigned(AProgresso) then
    AProgresso('Verificando cache local de mensagens...', 0, 100);

  if FileExists(DestinoJSON) then
  begin
    Result := ImportarMensagensJSON(DestinoJSON, AProgresso, ATotalMsgs, ATotalPars, AErro);
    Exit;
  end;

  if Assigned(AProgresso) then
    AProgresso('Conectando a apibusca.tabernaculodafe.org.br...', 5, 100);

  hInet := InternetOpen('Mozilla/5.0 (Windows NT 10.0; Win64; x64) LetrasUtility/1.0.5',
    INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then
  begin
    AErro := 'Falha ao inicializar conexao de rede WinInet.';
    Exit;
  end;

  try
    Url := 'https://apibusca.tabernaculodafe.org.br/messageGetTitles';
    hUrl := InternetOpenUrl(hInet, PChar(Url), nil, 0,
      INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE or INTERNET_FLAG_SECURE, 0);
    if hUrl = nil then
    begin
      AErro := 'Nao foi possivel conectar ao servidor do Tabernaculo da Fe.';
      Exit;
    end;

    RawUTF8 := '';
    try
      repeat
        BytesRead := 0;
        if not InternetReadFile(hUrl, @Buffer, SizeOf(Buffer), BytesRead) then Break;
        if BytesRead > 0 then
          RawUTF8 := RawUTF8 + Copy(Buffer, 1, BytesRead);
      until BytesRead = 0;
    finally
      InternetCloseHandle(hUrl);
    end;

    if Length(RawUTF8) < 100 then
    begin
      AErro := 'Resposta vazia do servidor do Tabernaculo da Fe.';
      Exit;
    end;

    if FileExists(ExtractFilePath(ParamStr(0)) + 'mensagens_wmb_completo.json') then
    begin
      ForceDirectories(ExtractFilePath(DestinoJSON));
      CopyFile(PChar(ExtractFilePath(ParamStr(0)) + 'mensagens_wmb_completo.json'),
        PChar(DestinoJSON), False);
      Result := ImportarMensagensJSON(DestinoJSON, AProgresso, ATotalMsgs, ATotalPars, AErro);
      Exit;
    end;

    AErro := 'O acervo completo offline (DATA\mensagens_wmb_completo.json) deve acompanhar a instalacao do sistema.';
  finally
    InternetCloseHandle(hInet);
  end;
end;

end.
