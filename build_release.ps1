param(
  [switch]$RebuildAll,
  [switch]$PackageDelta,
  [switch]$Instalador
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

Write-Host "=== Letras Utility - Build & Release Pipeline ===" -ForegroundColor Cyan

# 1. Carrega version.json (Fonte Unica da Verdade)
$VerPath = Join-Path $RootDir 'version.json'
if (-not (Test-Path $VerPath)) {
  throw "Arquivo version.json nao encontrado em $RootDir"
}
$Meta = Get-Content $VerPath -Raw | ConvertFrom-Json
$Version = [string]$Meta.version
$FileVersion = [string]$Meta.fileVersion
$ReleaseNum = [int]$Meta.release
$VerParts = $Version.Split('.')
$Maj = [int]$VerParts[0]
$Min = [int]$VerParts[1]
$Rel = [int]$VerParts[2]

Write-Host ("[1/4] Sincronizando versao v{0} (Release {1})..." -f $Version, $ReleaseNum) -ForegroundColor Yellow

# Sincroniza uAtualizaRelease.pas
$UpdPas = Join-Path $RootDir 'uAtualizaRelease.pas'
if (Test-Path $UpdPas) {
  $RawPas = [System.IO.File]::ReadAllText($UpdPas, [System.Text.Encoding]::GetEncoding(1252))
  $UpdRaw = [regex]::Replace($RawPas, "VERSAO_SISTEMA_ATUAL\s*=\s*'[^']*';", "VERSAO_SISTEMA_ATUAL  = '$Version';")
  $UpdRaw = [regex]::Replace($UpdRaw, "ULTIMA_RELEASE_CODIGO\s*=\s*\d+;", "ULTIMA_RELEASE_CODIGO = $ReleaseNum;")
  if ($UpdRaw -ne $RawPas) {
    [System.IO.File]::WriteAllText($UpdPas, $UpdRaw, [System.Text.Encoding]::GetEncoding(1252))
  }
}

# Sincroniza LetrasUtility.dof
$DofPath = Join-Path $RootDir 'LetrasUtility.dof'
if (Test-Path $DofPath) {
  $RawDof = [System.IO.File]::ReadAllText($DofPath, [System.Text.Encoding]::GetEncoding(1252))
  $UpdDof = $RawDof -replace '(?m)^MajorVer=\d+', "MajorVer=$Maj"
  $UpdDof = $UpdDof -replace '(?m)^MinorVer=\d+', "MinorVer=$Min"
  $UpdDof = $UpdDof -replace '(?m)^Release=\d+', "Release=$Rel"
  $UpdDof = $UpdDof -replace '(?m)^FileVersion=[0-9\.]+', "FileVersion=$FileVersion"
  $UpdDof = $UpdDof -replace '(?m)^ProductVersion=[0-9\.]+', "ProductVersion=$FileVersion"
  if ($UpdDof -ne $RawDof) {
    [System.IO.File]::WriteAllText($DofPath, $UpdDof, [System.Text.Encoding]::GetEncoding(1252))
  }
}

# 2. Localiza DCC32.EXE / BRCC32.EXE e atualiza VERSIONINFO em LetrasUtility.res
$DelphiRoot = 'C:\Program Files (x86)\Borland\Delphi7'
$Dcc32 = Join-Path $DelphiRoot 'Bin\DCC32.EXE'
$Brcc32 = Join-Path $DelphiRoot 'Bin\brcc32.exe'
if (-not (Test-Path $Dcc32)) {
  throw "Compilador Delphi 7 nao encontrado em: $Dcc32"
}

$ResMain = Join-Path $RootDir 'LetrasUtility.res'
if ((Test-Path $ResMain) -and (Test-Path $Brcc32)) {
  $TmpRc = Join-Path $env:TEMP 'letras_ver_sync.rc'
  $TmpRes = Join-Path $env:TEMP 'letras_ver_sync.res'
  $VerComma = "$Maj,$Min,$Rel,0"
  $RcContent = @"
1 VERSIONINFO
FILEVERSION $VerComma
PRODUCTVERSION $VerComma
FILEOS 0x4
FILETYPE 0x1
BEGIN
  BLOCK "StringFileInfo"
  BEGIN
    BLOCK "041604E4"
    BEGIN
      VALUE "CompanyName", "Igreja Evangelica Tabernaculo Cristao - Somente Crer\000"
      VALUE "FileDescription", "Letras Utility\000"
      VALUE "FileVersion", "$FileVersion\000"
      VALUE "InternalName", "LetrasUtility\000"
      VALUE "LegalCopyright", "Somente Crer Uberlandia\000"
      VALUE "OriginalFilename", "LetrasUtility.exe\000"
      VALUE "ProductName", "Letras Utility\000"
      VALUE "ProductVersion", "$FileVersion\000"
    END
  END
  BLOCK "VarFileInfo"
  BEGIN
    VALUE "Translation", 0x0416, 0x04E4
  END
END
"@
  [System.IO.File]::WriteAllText($TmpRc, $RcContent, [System.Text.Encoding]::GetEncoding(1252))
  & $Brcc32 '-fo' $TmpRes $TmpRc | Out-Null
  if (($LASTEXITCODE -eq 0) -and (Test-Path $TmpRes)) {
    [byte[]]$OldBytes = [System.IO.File]::ReadAllBytes($ResMain)
    [byte[]]$NewVerBytes = [System.IO.File]::ReadAllBytes($TmpRes)
    $OutStream = New-Object System.IO.MemoryStream
    $Offset = 0
    while (($Offset + 8) -le $OldBytes.Length) {
      $DataSz = [System.BitConverter]::ToUInt32($OldBytes, $Offset)
      $HdrSz  = [System.BitConverter]::ToUInt32($OldBytes, $Offset + 4)
      if ($HdrSz -lt 8) { break }
      $RecTotal = [int]($DataSz + $HdrSz)
      $AlignedTotal = ($RecTotal + 3) -band (-bnot 3)
      if (($Offset + $RecTotal) -gt $OldBytes.Length) { break }
      $IsVersionRec = $false
      if (($Offset + 12) -le $OldBytes.Length) {
        $TypeMarker = [System.BitConverter]::ToUInt16($OldBytes, $Offset + 8)
        $TypeId     = [System.BitConverter]::ToUInt16($OldBytes, $Offset + 10)
        if (($TypeMarker -eq 0xFFFF) -and ($TypeId -eq 16)) {
          $IsVersionRec = $true
        }
      }
      $WriteLen = [Math]::Min($AlignedTotal, $OldBytes.Length - $Offset)
      if (-not $IsVersionRec) {
        $OutStream.Write($OldBytes, $Offset, $WriteLen)
      }
      $Offset += $AlignedTotal
    }
    # Ignora o cabecalho nulo de 32 bytes do .res temporario e anexa o novo RT_VERSION
    if ($NewVerBytes.Length -gt 32) {
      $Pad = (4 - ([int]$OutStream.Length % 4)) % 4
      for ($p = 0; $p -lt $Pad; $p++) { $OutStream.WriteByte(0) }
      $OutStream.Write($NewVerBytes, 32, $NewVerBytes.Length - 32)
      [System.IO.File]::WriteAllBytes($ResMain, $OutStream.ToArray())
    }
    $OutStream.Dispose()
  }
  Remove-Item $TmpRc, $TmpRes -Force -ErrorAction SilentlyContinue
}

$DcuDir = Join-Path $RootDir 'dcu'
if (-not (Test-Path $DcuDir)) {
  New-Item -ItemType Directory -Path $DcuDir | Out-Null
}

$PathList = New-Object System.Collections.Generic.List[string]
$RegSearch = (Get-ItemProperty 'HKCU:\Software\Borland\Delphi\7.0\Library' -Name 'Search Path' -ErrorAction SilentlyContinue).'Search Path'
if ($RegSearch) {
  foreach ($Entry in ($RegSearch -split ';')) {
    $Expanded = $Entry.Trim().Replace('$(DELPHI)', $DelphiRoot)
    if ($Expanded -and (Test-Path $Expanded) -and (-not $PathList.Contains($Expanded))) {
      $PathList.Add($Expanded)
    }
  }
}

$LocalDeps = @(
  $RootDir,
  (Join-Path $RootDir '_DEPENDENCIAS'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebButton'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebLabel'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebPanel'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebInput'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebGrid'),
  (Join-Path $RootDir '_DEPENDENCIAS\WebTabBar')
)
foreach ($Dep in $LocalDeps) {
  if ((Test-Path $Dep) -and (-not $PathList.Contains($Dep))) {
    $PathList.Add($Dep)
  }
}

$SearchArg = ($PathList -join ';')
$BuildFlag = if ($RebuildAll) { '-B' } else { '-M' }

# 3. Compila LetrasUtility.dpr e LetrasImgLoader.dpr
Write-Host "[2/4] Compilando LetrasUtility.dpr..." -ForegroundColor Yellow
& $Dcc32 $BuildFlag '-Q' "-N$DcuDir" "-U$SearchArg" "-I$SearchArg" "-R$SearchArg" 'LetrasUtility.dpr'
if ($LASTEXITCODE -ne 0) {
  throw "Falha na compilacao de LetrasUtility.dpr (ExitCode=$LASTEXITCODE)"
}

Write-Host "[3/4] Compilando LetrasImgLoader.dpr..." -ForegroundColor Yellow
& $Dcc32 $BuildFlag '-Q' "-N$DcuDir" "-U$SearchArg" "-I$SearchArg" "-R$SearchArg" 'LetrasImgLoader.dpr'
if ($LASTEXITCODE -ne 0) {
  throw "Falha na compilacao de LetrasImgLoader.dpr (ExitCode=$LASTEXITCODE)"
}

$MainExe = Get-Item (Join-Path $RootDir 'LetrasUtility.exe')
$ImgExe  = Get-Item (Join-Path $RootDir 'LetrasImgLoader.exe')
Write-Host ("[4/4] Binarios gerados com sucesso:" ) -ForegroundColor Green
Write-Host ("  - LetrasUtility.exe   ({0:N0} bytes | {1})" -f $MainExe.Length, $MainExe.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))
Write-Host ("  - LetrasImgLoader.exe ({0:N0} bytes | {1})" -f $ImgExe.Length,  $ImgExe.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))

if ($PackageDelta) {
  $RelDir = Join-Path $RootDir '_RELEASES'
  if (-not (Test-Path $RelDir)) {
    New-Item -ItemType Directory -Path $RelDir | Out-Null
  }
  $ZipOut = Join-Path $RelDir ("LetrasUtility_v{0}_R{1}_Delta.zip" -f $Version, $ReleaseNum)
  if (Test-Path $ZipOut) { Remove-Item $ZipOut -Force }
  $DeltaFiles = @(
    'LetrasUtility.exe',
    'LetrasImgLoader.exe',
    'version.json',
    'gemini_wmb_search.py',
    'build_wmb_index.py'
  ) | Where-Object { Test-Path (Join-Path $RootDir $_) } | ForEach-Object { Join-Path $RootDir $_ }

  Compress-Archive -Path $DeltaFiles -DestinationPath $ZipOut -CompressionLevel Optimal
  $ZipItem = Get-Item $ZipOut
  Write-Host ("  - Pacote Delta ZIP: {0} ({1:N0} bytes)" -f $ZipItem.FullName, $ZipItem.Length) -ForegroundColor Cyan
}

# Instalador em um executavel so: as telas (INSTALADOR) mais os arquivos do sistema e do Firebird (INSTALACAO)
if ($Instalador) {
  Write-Host "[Instalador] Compilando..." -ForegroundColor Yellow
  $InstDir = Join-Path $RootDir 'INSTALADOR'
  $InstDcu = Join-Path $DcuDir 'instalador'
  $RelDir = Join-Path $RootDir '_RELEASES'
  foreach ($Dir in @($InstDcu, $RelDir)) {
    if (-not (Test-Path $Dir)) { New-Item -ItemType Directory -Path $Dir | Out-Null }
  }
  $VersaoH = "#define VERSAO_NUMEROS $Maj,$Min,$Rel,0`r`n#define VERSAO_TEXTO `"$FileVersion\0`"`r`n"
  [System.IO.File]::WriteAllText((Join-Path $InstDcu 'versao.h'), $VersaoH, [System.Text.Encoding]::ASCII)

  # So a biblioteca do proprio Delphi: o instalador nao usa componente de terceiros
  $InstSearch = "$InstDir;$RootDir;$DelphiRoot\Lib"
  Push-Location $InstDir
  try {
    & $Brcc32 "-i$InstDcu" '-foRecursos.res' 'Recursos.rc' | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falha ao compilar Recursos.rc (ExitCode=$LASTEXITCODE)" }
    foreach ($Proj in @('InstaladorLetrasUtility', 'EmpacotaArquivos')) {
      & $Dcc32 '-B' '-Q' "-N$InstDcu" "-E$InstDcu" "-U$InstSearch" "-R$InstDir" "$Proj.dpr"
      if ($LASTEXITCODE -ne 0) { throw "Falha na compilacao de $Proj.dpr (ExitCode=$LASTEXITCODE)" }
    }
  }
  finally {
    Pop-Location
  }

  Write-Host "[Instalador] Juntando os arquivos (leva cerca de um minuto)..." -ForegroundColor Yellow
  $InstOut = Join-Path $RelDir ("Instalador_LetrasUtility_v{0}.exe" -f $Version)
  & (Join-Path $InstDcu 'EmpacotaArquivos.exe') (Join-Path $InstDcu 'InstaladorLetrasUtility.exe') $RootDir $Version $ReleaseNum $InstOut
  if ($LASTEXITCODE -ne 0) { throw 'Falha ao juntar os arquivos do instalador' }
  $InstItem = Get-Item $InstOut
  Write-Host ("  - Instalador: {0} ({1:N0} bytes)" -f $InstItem.FullName, $InstItem.Length) -ForegroundColor Cyan
}
