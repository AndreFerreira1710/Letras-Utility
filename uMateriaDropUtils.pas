unit uMateriaDropUtils;

{==============================================================================
  Letras Utility - Materias Separadas: apoio ao arrastar e soltar de arquivos
  Liberacao das mensagens de drop no filtro UIPI (app elevado x Explorer), leitura
  de HDROP/IDataObject, classificacao da midia pela extensao e normalizacao do
  caminho para o banco. Sem dependencia do formulario: a classe IDropTarget
  (TMateriasDropTarget) e os metodos de drop continuam em uFormMaterias.pas.
  Extraido de uFormMaterias.pas sem mudanca de comportamento.
 ==============================================================================}

interface

uses
  Windows, Messages, SysUtils, ActiveX, ShellAPI;

const
  MSGFLT_ALLOW_W32              = 1;
  WM_COPYGLOBALDATA_W32         = $0049;
  PROCESS_QUERY_LIMITED_INFO_W32 = $1000;
  TOKEN_ELEVATION_TYPE_CLASS    = 18;
  TOKEN_INTEGRITY_LEVEL_CLASS   = 25;
  TOKEN_ELEVATION_TYPE_FULL_W32 = 2;

type
  TChangeWindowMessageFilterExProc = function(hWnd: HWND; message: UINT;
    action: DWORD; pChangeFilterStruct: Pointer): BOOL; stdcall;
  TChangeWindowMessageFilterProc = function(message: UINT; dwFlag: DWORD): BOOL; stdcall;
  TGetShellWindowProc = function: HWND; stdcall;

  TTokenMandatoryLabelW32 = record
    Sid: Pointer;
    Attributes: DWORD;
  end;

function ShellDragQueryFileW(hDrop: THandle; iFile: UINT; lpszFile: PWideChar;
  cch: UINT): UINT; stdcall; external 'shell32.dll' name 'DragQueryFileW';
function ShellDragQueryPoint(hDrop: THandle; var lppt: TPoint): BOOL; stdcall;
  external 'shell32.dll' name 'DragQueryPoint';
function KernelGetShortPathNameW(lpszLongPath, lpszShortPath: PWideChar;
  cchBuffer: DWORD): DWORD; stdcall; external 'kernel32.dll' name 'GetShortPathNameW';
function AdvGetTokenInformation(TokenHandle: THandle; TokenInformationClass: DWORD;
  TokenInformation: Pointer; TokenInformationLength: DWORD;
  var ReturnLength: DWORD): BOOL; stdcall; external 'advapi32.dll' name 'GetTokenInformation';
function AdvGetSidSubAuthorityCount(pSid: Pointer): PByte; stdcall;
  external 'advapi32.dll' name 'GetSidSubAuthorityCount';
function AdvGetSidSubAuthority(pSid: Pointer; nSubAuthority: DWORD): PDWORD; stdcall;
  external 'advapi32.dll' name 'GetSidSubAuthority';

procedure LiberarMensagensDropUIPI(AWnd: HWND);
function ObterIntegrityRidProcesso(AProcHandle: THandle; out ARid: DWORD): Boolean;
function ProcessoAcimaDoExplorerUIPI: Boolean;
function ExtrairExtensaoWideLower(const AWPath: WideString): string;
function ExtrairTituloArquivoWide(const AWPath: WideString): string;
function ClassificarExtensaoMidiaDrop(const AExtLower: string;
  out ADbTipo, ASubTipo: string): Boolean;
function NormalizarCaminhoDropParaBanco(const AWPath: WideString; out ACaminhoAnsi: string): Boolean;
function ContarItensAceitaveisEmHDrop(AhDrop: THandle): Integer;
function InspecionarDataObjectHDrop(const ADataObj: IDataObject): Integer;
procedure OrdenarWideStrings(var AArr: array of WideString; ACount: Integer);

implementation

uses
  uMediaNetCache;

procedure LiberarMensagensDropUIPI(AWnd: HWND);
var
  HUser32: HMODULE;
  FnEx: TChangeWindowMessageFilterExProc;
  FnGlobal: TChangeWindowMessageFilterProc;
begin
  if AWnd = 0 then Exit;
  HUser32 := GetModuleHandle('user32.dll');
  if HUser32 = 0 then Exit;

  @FnEx := GetProcAddress(HUser32, 'ChangeWindowMessageFilterEx');
  if Assigned(FnEx) then
  begin
    FnEx(AWnd, WM_DROPFILES, MSGFLT_ALLOW_W32, nil);
    FnEx(AWnd, WM_COPYDATA, MSGFLT_ALLOW_W32, nil);
    FnEx(AWnd, WM_COPYGLOBALDATA_W32, MSGFLT_ALLOW_W32, nil);
    Exit;
  end;

  @FnGlobal := GetProcAddress(HUser32, 'ChangeWindowMessageFilter');
  if Assigned(FnGlobal) then
  begin
    FnGlobal(WM_DROPFILES, MSGFLT_ALLOW_W32);
    FnGlobal(WM_COPYDATA, MSGFLT_ALLOW_W32);
    FnGlobal(WM_COPYGLOBALDATA_W32, MSGFLT_ALLOW_W32);
  end;
end;

function ObterIntegrityRidProcesso(AProcHandle: THandle; out ARid: DWORD): Boolean;
var
  HTok: THandle;
  NeedLen: DWORD;
  Buf: array[0..255] of Byte;
  Lbl: ^TTokenMandatoryLabelW32;
  PCount: PByte;
  PRid: PDWORD;
begin
  Result := False;
  ARid := 0;
  HTok := 0;
  if not OpenProcessToken(AProcHandle, TOKEN_QUERY, HTok) then
    Exit;
  try
    NeedLen := 0;
    FillChar(Buf, SizeOf(Buf), 0);
    if AdvGetTokenInformation(HTok, TOKEN_INTEGRITY_LEVEL_CLASS, @Buf[0], SizeOf(Buf), NeedLen) then
    begin
      Lbl := @Buf[0];
      if Lbl^.Sid <> nil then
      begin
        PCount := AdvGetSidSubAuthorityCount(Lbl^.Sid);
        if (PCount <> nil) and (PCount^ > 0) then
        begin
          PRid := AdvGetSidSubAuthority(Lbl^.Sid, DWORD(PCount^ - 1));
          if PRid <> nil then
          begin
            ARid := PRid^;
            Result := True;
          end;
        end;
      end;
    end;
  finally
    CloseHandle(HTok);
  end;
end;

function ProcessoAcimaDoExplorerUIPI: Boolean;
var
  MyRid, ShellRid, ShellPid, ElevType, NeedLen: DWORD;
  HUser32: HMODULE;
  FnGetShellWnd: TGetShellWindowProc;
  ShellWnd: HWND;
  HShellProc, HTok: THandle;
begin
  Result := False;
  if ObterIntegrityRidProcesso(GetCurrentProcess, MyRid) then
  begin
    HUser32 := GetModuleHandle('user32.dll');
    if HUser32 <> 0 then
    begin
      @FnGetShellWnd := GetProcAddress(HUser32, 'GetShellWindow');
      if Assigned(FnGetShellWnd) then
      begin
        ShellWnd := FnGetShellWnd;
        if ShellWnd <> 0 then
        begin
          ShellPid := 0;
          GetWindowThreadProcessId(ShellWnd, @ShellPid);
          if ShellPid <> 0 then
          begin
            HShellProc := OpenProcess(PROCESS_QUERY_LIMITED_INFO_W32, False, ShellPid);
            if HShellProc = 0 then
              HShellProc := OpenProcess(PROCESS_QUERY_INFORMATION, False, ShellPid);
            if HShellProc <> 0 then
            try
              if ObterIntegrityRidProcesso(HShellProc, ShellRid) then
              begin
                Result := (MyRid > ShellRid);
                Exit;
              end;
            finally
              CloseHandle(HShellProc);
            end;
          end;
        end;
      end;
    end;
  end;

  HTok := 0;
  if OpenProcessToken(GetCurrentProcess, TOKEN_QUERY, HTok) then
  try
    ElevType := 0;
    NeedLen := 0;
    if AdvGetTokenInformation(HTok, TOKEN_ELEVATION_TYPE_CLASS, @ElevType, SizeOf(ElevType), NeedLen) then
      Result := (ElevType = TOKEN_ELEVATION_TYPE_FULL_W32);
  finally
    CloseHandle(HTok);
  end;
end;

function ExtrairExtensaoWideLower(const AWPath: WideString): string;
var
  I, DotPos: Integer;
  Ch: WideChar;
begin
  Result := '';
  DotPos := 0;
  for I := Length(AWPath) downto 1 do
  begin
    Ch := AWPath[I];
    if (Ch = '\') or (Ch = '/') or (Ch = ':') then
      Break;
    if Ch = '.' then
    begin
      DotPos := I;
      Break;
    end;
  end;
  if (DotPos > 0) and (DotPos < Length(AWPath)) then
    Result := LowerCase(string(Copy(AWPath, DotPos, Length(AWPath) - DotPos + 1)));
end;

function ExtrairTituloArquivoWide(const AWPath: WideString): string;
var
  I, SlashPos, DotPos: Integer;
  BaseW, CleanW: WideString;
  Ch: WideChar;
  AnsiS: string;
begin
  SlashPos := 0;
  DotPos := 0;
  for I := Length(AWPath) downto 1 do
  begin
    Ch := AWPath[I];
    if (DotPos = 0) and (Ch = '.') then
      DotPos := I;
    if (Ch = '\') or (Ch = '/') then
    begin
      SlashPos := I;
      Break;
    end;
  end;

  if (DotPos > SlashPos + 1) then
    BaseW := Copy(AWPath, SlashPos + 1, DotPos - SlashPos - 1)
  else
    BaseW := Copy(AWPath, SlashPos + 1, MaxInt);

  CleanW := '';
  for I := 1 to Length(BaseW) do
  begin
    Ch := BaseW[I];
    if Ord(Ch) >= 32 then
      CleanW := CleanW + Ch;
  end;

  AnsiS := Trim(string(CleanW));
  { Remove '?' gerados por emojis fora da pagina WIN1252 preservando texto util }
  if WideString(AnsiS) <> CleanW then
  begin
    Result := '';
    for I := 1 to Length(AnsiS) do
      if AnsiS[I] <> '?' then
        Result := Result + AnsiS[I];
    Result := Trim(Result);
  end
  else
    Result := AnsiS;

  if Result = '' then
    Result := 'Midia Drop';
end;

function ClassificarExtensaoMidiaDrop(const AExtLower: string;
  out ADbTipo, ASubTipo: string): Boolean;
begin
  Result := True;
  if (AExtLower = '.mp4') or (AExtLower = '.mkv') or (AExtLower = '.mov') or
     (AExtLower = '.wmv') or (AExtLower = '.avi') or (AExtLower = '.mpeg') or
     (AExtLower = '.mpg') or (AExtLower = '.webm') or (AExtLower = '.m4v') or
     (AExtLower = '.ts') or (AExtLower = '.mts') or (AExtLower = '.m2ts') or
     (AExtLower = '.flv') or (AExtLower = '.3gp') or (AExtLower = '.vob') or
     (AExtLower = '.asf') then
  begin
    ADbTipo  := 'VIDEO';
    ASubTipo := 'VIDEO';
    Exit;
  end;

  if (AExtLower = '.jpg') or (AExtLower = '.jpeg') or (AExtLower = '.png') or
     (AExtLower = '.bmp') or (AExtLower = '.gif') or (AExtLower = '.webp') or
     (AExtLower = '.tif') or (AExtLower = '.tiff') or (AExtLower = '.jfif') or
     (AExtLower = '.ico') then
  begin
    ADbTipo  := 'IMAGEM';
    ASubTipo := 'IMAGEM';
    Exit;
  end;

  if (AExtLower = '.mp3') or (AExtLower = '.wav') or (AExtLower = '.aac') or
     (AExtLower = '.m4a') or (AExtLower = '.ogg') or (AExtLower = '.flac') or
     (AExtLower = '.wma') or (AExtLower = '.opus') then
  begin
    ADbTipo  := 'AUDIO';
    ASubTipo := 'AUDIO';
    Exit;
  end;

  ADbTipo  := '';
  ASubTipo := '';
  Result   := False;
end;

function NormalizarCaminhoDropParaBanco(const AWPath: WideString; out ACaminhoAnsi: string): Boolean;
var
  CandAnsi, MsgErro: string;
  ShortBuf: array[0..1023] of WideChar;
  ShortLen: DWORD;
begin
  Result := False;
  ACaminhoAnsi := '';
  if Length(AWPath) = 0 then Exit;

  CandAnsi := Trim(string(AWPath));
  if (CandAnsi <> '') and (Length(CandAnsi) <= 300) and
     (WideString(CandAnsi) = AWPath) then
  begin
    ACaminhoAnsi := CandAnsi;
    Result := True;
    Exit;
  end;

  FillChar(ShortBuf, SizeOf(ShortBuf), 0);
  ShortLen := KernelGetShortPathNameW(PWideChar(AWPath), @ShortBuf[0], Length(ShortBuf) - 1);
  if ShortLen > 0 then
  begin
    CandAnsi := Trim(string(WideString(PWideChar(@ShortBuf[0]))));
    if (CandAnsi <> '') and (Length(CandAnsi) <= 300) then
    begin
      ACaminhoAnsi := CandAnsi;
      Result := True;
      Exit;
    end;
  end;

  if (CandAnsi <> '') and (Length(CandAnsi) <= 300) and
     NetMediaCache.ValidarArquivoMidiaFast(CandAnsi, MsgErro, True) then
  begin
    ACaminhoAnsi := CandAnsi;
    Result := True;
  end;
end;

function ContarItensAceitaveisEmHDrop(AhDrop: THandle): Integer;
var
  Total, I, Len: UINT;
  WPath: WideString;
  Attrs: DWORD;
  DbT, SubT: string;
begin
  Result := 0;
  if AhDrop = 0 then Exit;
  Total := ShellDragQueryFileW(AhDrop, $FFFFFFFF, nil, 0);
  if Total = 0 then Exit;

  for I := 0 to Total - 1 do
  begin
    Len := ShellDragQueryFileW(AhDrop, I, nil, 0);
    if Len = 0 then Continue;
    SetLength(WPath, Len);
    ShellDragQueryFileW(AhDrop, I, PWideChar(WPath), Len + 1);
    if ClassificarExtensaoMidiaDrop(ExtrairExtensaoWideLower(WPath), DbT, SubT) then
      Inc(Result)
    else
    begin
      Attrs := GetFileAttributesW(PWideChar(WPath));
      if (Attrs <> DWORD(-1)) and ((Attrs and FILE_ATTRIBUTE_DIRECTORY) <> 0) then
        Inc(Result);
    end;
  end;
end;

function InspecionarDataObjectHDrop(const ADataObj: IDataObject): Integer;
var
  Fmt: TFormatEtc;
  Medium: TStgMedium;
begin
  Result := 0;
  if ADataObj = nil then Exit;
  Fmt.cfFormat := CF_HDROP;
  Fmt.ptd      := nil;
  Fmt.dwAspect := DVASPECT_CONTENT;
  Fmt.lindex   := -1;
  Fmt.tymed    := TYMED_HGLOBAL;
  FillChar(Medium, SizeOf(Medium), 0);
  if Succeeded(ADataObj.GetData(Fmt, Medium)) then
  try
    if Medium.hGlobal <> 0 then
      Result := ContarItensAceitaveisEmHDrop(Medium.hGlobal);
  finally
    ReleaseStgMedium(Medium);
  end;
end;

procedure OrdenarWideStrings(var AArr: array of WideString; ACount: Integer);
var
  I, J: Integer;
  Tmp: WideString;
begin
  for I := 1 to ACount - 1 do
  begin
    Tmp := AArr[I];
    J := I - 1;
    while (J >= 0) and
          (CompareStringW(LOCALE_USER_DEFAULT, NORM_IGNORECASE,
             PWideChar(AArr[J]), Length(AArr[J]),
             PWideChar(Tmp), Length(Tmp)) = CSTR_GREATER_THAN) do
    begin
      AArr[J + 1] := AArr[J];
      Dec(J);
    end;
    AArr[J + 1] := Tmp;
  end;
end;

end.
