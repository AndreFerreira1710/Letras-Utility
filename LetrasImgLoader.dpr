program LetrasImgLoader;

{$APPTYPE GUI}

uses
  Windows,
  Messages,
  ShellAPI;

const
  LETRAS_IPC_MAGIC_IMAGE = $4C55494D; // 'LUIM' - Letras Utility Image Module
  MAIN_FORM_CLASS        = 'TFormPrincipal';

function ExtractDirWin32(const FilePath: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := Length(FilePath) downto 1 do
    if (FilePath[I] = '\') or (FilePath[I] = '/') then
    begin
      Result := Copy(FilePath, 1, I);
      Break;
    end;
end;

function FileExistsWin32(const FileName: string): Boolean;
var
  Attr: DWORD;
begin
  if FileName = '' then
  begin
    Result := False;
    Exit;
  end;
  Attr := GetFileAttributes(PChar(FileName));
  Result := (Attr <> $FFFFFFFF) and ((Attr and FILE_ATTRIBUTE_DIRECTORY) = 0);
end;

function SendImageToRunningInstance(const ImagePath: string): Boolean;
var
  TargetWnd: HWND;
  CDS: TCopyDataStruct;
begin
  Result := False;
  TargetWnd := FindWindow(MAIN_FORM_CLASS, nil);
  if TargetWnd = 0 then
    Exit;

  if IsIconic(TargetWnd) then
    ShowWindow(TargetWnd, SW_RESTORE);
  SetForegroundWindow(TargetWnd);

  CDS.dwData := LETRAS_IPC_MAGIC_IMAGE;
  CDS.cbData := (Length(ImagePath) + 1) * SizeOf(Char);
  CDS.lpData := PChar(ImagePath);

  Result := SendMessage(TargetWnd, WM_COPYDATA, 0, LPARAM(@CDS)) <> 0;
end;

var
  ImgPath, AppDir, MainExePath, Params: string;
  WaitStep: Integer;
begin
  if ParamCount < 1 then
    Exit;

  ImgPath := ParamStr(1);
  if not FileExistsWin32(ImgPath) then
    Exit;

  // 1. Se o LetrasUtility.exe ja estiver aberto, envia via WM_COPYDATA em < 15ms
  if SendImageToRunningInstance(ImgPath) then
    Exit;

  // 2. Caso esteja fechado, inicia o LetrasUtility.exe passando a imagem alvo
  AppDir := ExtractDirWin32(ParamStr(0));
  MainExePath := AppDir + 'LetrasUtility.exe';
  if not FileExistsWin32(MainExePath) then
    Exit;

  Params := '--open-image "' + ImgPath + '"';
  ShellExecute(0, 'open', PChar(MainExePath), PChar(Params), PChar(AppDir), SW_SHOWNORMAL);

  // 3. Aguarda a abertura da janela principal (ate 15s se passar pela tela de login)
  for WaitStep := 1 to 150 do
  begin
    Sleep(100);
    if SendImageToRunningInstance(ImgPath) then
      Break;
  end;
end.
