@echo off
chcp 65001 >nul
net session >nul 2>&1 || (echo Execute como ADMINISTRADOR ^(botao direito - Executar como administrador^). & pause & exit /b 1)
set "SRC=%~dp0"
echo [1/4] Copiando Firebird 2.5 para C:\Firebird\Firebird_2_5 ...
if not exist C:\Firebird mkdir C:\Firebird
xcopy "%SRC%Firebird\Firebird_2_5" "C:\Firebird\Firebird_2_5\" /E /I /Y /Q >nul
echo [2/4] Instalando servico Firebird ...
"C:\Firebird\Firebird_2_5\bin\instsvc.exe" install -auto >nul
"C:\Firebird\Firebird_2_5\bin\instclient.exe" install gds32 >nul 2>&1
echo [3/4] Iniciando servico ...
net start FirebirdServerDefaultInstance >nul 2>&1
netsh advfirewall firewall add rule name="Firebird 3050" dir=in action=allow protocol=TCP localport=3050 >nul
echo [4/4] Copiando sistema para C:\LetrasUtility ...
xcopy "%SRC%LetrasUtility" "C:\LetrasUtility\" /E /I /Y /Q >nul
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Letras Utility.lnk');$s.TargetPath='C:\LetrasUtility\LetrasUtility.exe';$s.WorkingDirectory='C:\LetrasUtility';$s.IconLocation='C:\LetrasUtility\logo.ico';$s.Save()"
echo.
echo Instalacao concluida. Use o atalho "Letras Utility" na Area de Trabalho.
pause
