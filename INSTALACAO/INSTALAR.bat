@echo off
chcp 65001 >nul
if exist "C:\LetrasUtility\DATA\LETRAS.FDB" goto ja_instalado
net session >nul 2>&1 || (echo Execute como ADMINISTRADOR ^(botao direito - Executar como administrador^). & pause & exit /b 1)
set "SRC=%~dp0"
echo [1/4] Copiando Firebird 2.5 para C:\Firebird\Firebird_2_5 ...
if not exist C:\Firebird mkdir C:\Firebird
xcopy "%SRC%Firebird\Firebird_2_5" "C:\Firebird\Firebird_2_5\" /E /I /Y /Q >nul
echo [2/4] Instalando servico Firebird ...
"C:\Firebird\Firebird_2_5\bin\instsvc.exe" install -auto >nul 2>&1
"C:\Firebird\Firebird_2_5\bin\instclient.exe" install gds32 >nul 2>&1
echo [3/4] Iniciando servico e liberando portas no Firewall ...
net start FirebirdServerDefaultInstance >nul 2>&1
netsh advfirewall firewall delete rule name="Firebird 3050" >nul 2>&1
netsh advfirewall firewall add rule name="Firebird 3050" dir=in action=allow protocol=TCP localport=3050 >nul
netsh advfirewall firewall delete rule name="Letras Utility Web Controller (8088)" >nul 2>&1
netsh advfirewall firewall add rule name="Letras Utility Web Controller (8088)" dir=in action=allow protocol=TCP localport=8088 >nul
netsh advfirewall firewall delete rule name="Letras Utility Mobile LAN (3001)" >nul 2>&1
netsh advfirewall firewall add rule name="Letras Utility Mobile LAN (3001)" dir=in action=allow protocol=TCP localport=3001 >nul
netsh advfirewall firewall delete rule name="Letras Utility Web LAN (3002)" >nul 2>&1
netsh advfirewall firewall add rule name="Letras Utility Web LAN (3002)" dir=in action=allow protocol=TCP localport=3002 >nul
echo [4/4] Copiando sistema para C:\LetrasUtility ...
if not exist "C:\LetrasUtility" mkdir "C:\LetrasUtility"
xcopy "%SRC%LetrasUtility" "C:\LetrasUtility\" /E /I /Y /Q >nul
if not exist "C:\LetrasUtility\HINOS" mkdir "C:\LetrasUtility\HINOS"
if not exist "C:\LetrasUtility\DESTAQUES" mkdir "C:\LetrasUtility\DESTAQUES"
if not exist "C:\LetrasUtility\MOBILE_UPLOADS" mkdir "C:\LetrasUtility\MOBILE_UPLOADS"
if not exist "C:\LetrasUtility\RECORDINGS" mkdir "C:\LetrasUtility\RECORDINGS"
if not exist "C:\LetrasUtility\REPLAY" mkdir "C:\LetrasUtility\REPLAY"
if not exist "C:\LetrasUtility\DATA\BACKUPS" mkdir "C:\LetrasUtility\DATA\BACKUPS"
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Letras Utility.lnk');$s.TargetPath='C:\LetrasUtility\LetrasUtility.exe';$s.WorkingDirectory='C:\LetrasUtility';$s.IconLocation='C:\LetrasUtility\logo.ico';$s.Save()"
echo.
echo Verificando recursos opcionais instalados neste computador:
where node >nul 2>&1 && (echo   [OK] Node.js detectado ^(API Mobile/Web LAN pronta^)) || (echo   [OPCIONAL] Node.js nao encontrado - instale Node.js 22+ LTS para usar API Mobile/Web LAN)
where py >nul 2>&1 && (echo   [OK] Python Launcher ^(py^) detectado ^(Busca IA WMB pronta^)) || (where python >nul 2>&1 && (echo   [OK] Python detectado) || (echo   [OPCIONAL] Python nao encontrado - instale Python 3.10+ para Busca IA WMB e scripts))
if exist "C:\ffmpeg\bin\ffmpeg.exe" (echo   [OK] FFmpeg detectado em C:\ffmpeg\bin\ffmpeg.exe) else (where ffmpeg >nul 2>&1 && (echo   [OK] FFmpeg detectado no PATH) || (echo   [OPCIONAL] FFmpeg nao encontrado - instale em C:\ffmpeg\bin para Streaming/Gravacao/Replay))
echo.
echo Instalacao concluida. Use o atalho "Letras Utility" na Area de Trabalho.
pause
exit /b 0

:ja_instalado
echo.
echo ATENCAO: este computador ja tem o Letras Utility em C:\LetrasUtility.
echo Instalar de novo trocaria o banco dele (hinos, materias, agenda) pelo banco limpo.
echo Nada foi alterado.
echo.
echo Para atualizar: feche o programa e extraia o pacote de atualizacao
echo (LetrasUtility_v..._Delta.zip) por cima da pasta C:\LetrasUtility.
echo.
echo Para instalar do zero: antes, renomeie a pasta C:\LetrasUtility.
echo.
pause
exit /b 1
