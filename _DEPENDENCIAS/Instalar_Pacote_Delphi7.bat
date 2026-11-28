@echo off
chcp 1252 >nul
echo ============================================================================
echo   INSTALADOR DO PACOTE VISUAL "Letras Web SaaS" PARA DELPHI 7
echo ============================================================================
echo.

set "DEP_DIR=%~dp0"
if "%DEP_DIR:~-1%"=="\" set "DEP_DIR=%DEP_DIR:~0,-1%"
set "DELPHI_DIR=C:\Program Files (x86)\Borland\Delphi7"
set "BPL_DIR=%DELPHI_DIR%\Projects\Bpl"
set "IBO_DIR=C:\ibo5_12_5_3125_Source\lib\d7\Win32\Release"

echo [1/3] Compilando pacote LetrasWebSaaS.dpk...
pushd "%DEP_DIR%"
"%DELPHI_DIR%\Bin\dcc32.exe" -U"%DELPHI_DIR%\Lib;%IBO_DIR%;WebButton;WebLabel;WebPanel;WebInput;WebGrid;WebTabBar" -LE"." -LN"." LetrasWebSaaS.dpk
if errorlevel 1 (
    echo [ERRO] Falha ao compilar LetrasWebSaaS.dpk.
    popd
    pause
    exit /b 1
)
popd

echo.
echo [2/3] Copiando LetrasWebSaaS.bpl e LetrasWebSaaS.dcp para a pasta padrao do Delphi 7...
if exist "%BPL_DIR%" (
    copy /Y "%DEP_DIR%\LetrasWebSaaS.bpl" "%BPL_DIR%\LetrasWebSaaS.bpl" >nul
    copy /Y "%DEP_DIR%\LetrasWebSaaS.dcp" "%BPL_DIR%\LetrasWebSaaS.dcp" >nul
    set "BPL_TARGET=%BPL_DIR%\LetrasWebSaaS.bpl"
) else (
    set "BPL_TARGET=%DEP_DIR%\LetrasWebSaaS.bpl"
)

echo.
echo [3/3] Registrando na paleta superior do Delphi 7 (aba "Letras Web SaaS")...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$dep = '%DEP_DIR%'; " ^
  "$bpl = '%BPL_TARGET%'; " ^
  "$kpPath = 'HKCU:\Software\Borland\Delphi\7.0\Known Packages'; " ^
  "$dpPath = 'HKCU:\Software\Borland\Delphi\7.0\Disabled Packages'; " ^
  "if (-not (Test-Path $kpPath)) { New-Item -Path $kpPath -Force | Out-Null }; " ^
  "if (-not (Test-Path $dpPath)) { New-Item -Path $dpPath -Force | Out-Null }; " ^
  "$props = (Get-ItemProperty -Path $kpPath).PSObject.Properties | Where-Object { $_.Name -like '*dclwbm70.bpl' }; " ^
  "foreach ($p in $props) { Set-ItemProperty -Path $dpPath -Name $p.Name -Value $p.Value; Remove-ItemProperty -Path $kpPath -Name $p.Name -ErrorAction SilentlyContinue }; " ^
  "Set-ItemProperty -Path $kpPath -Name $bpl -Value 'Letras Utility - Componentes Visuais Modern SaaS Clean'; " ^
  "$libPath = 'HKCU:\Software\Borland\Delphi\7.0\Library'; " ^
  "if (Test-Path $libPath) { " ^
  "  $sp = (Get-ItemProperty -Path $libPath -Name 'Search Path' -ErrorAction SilentlyContinue).'Search Path'; " ^
  "  $folders = @(\"$dep\", \"$dep\WebButton\", \"$dep\WebLabel\", \"$dep\WebPanel\", \"$dep\WebInput\", \"$dep\WebGrid\", \"$dep\WebTabBar\"); " ^
  "  foreach ($f in $folders) { if ($sp -notlike \"*$f*\") { $sp = \"$sp;$f\" } }; " ^
  "  Set-ItemProperty -Path $libPath -Name 'Search Path' -Value $sp; " ^
  "}"

echo.
echo ============================================================================
echo   SUCESSO! O pacote LetrasWebSaaS foi compilado e registrado no Delphi 7!
echo   Abra (ou reinicie) o Delphi 7 e veja a aba "Letras Web SaaS" na barra
echo   superior de componentes com:
echo     - TWebPanel, TWebButton, TWebLabel
echo     - TWebEdit, TWebMemo, TWebComboBox, TWebIBEdit, TWebIBMemo, TWebIBDate
echo     - TWebToggle, TWebTrackBar
echo     - TWebGrid, TWebListBox, TWebCheckListBox, TWebTabBar
echo ============================================================================
pause
