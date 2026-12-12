# Compila e roda os testes da pesquisa de letras na internet.
#   .\testar.ps1           usa as respostas gravadas em amostras\ (offline)
#   .\testar.ps1 -AoVivo   confere os sites reais (descobre mudanca de formato)
# Sai com o numero de falhas (0 = tudo certo). Detalhes em resultado.txt.
param([switch]$AoVivo)

$ErrorActionPreference = 'Stop'
$aqui = $PSScriptRoot
$projeto = (Resolve-Path (Join-Path $aqui '..\..')).Path

$chave = 'HKCU:\Software\Borland\Delphi\7.0'
$raiz = (Get-ItemProperty $chave).RootDir.TrimEnd('\')
$busca = (Get-ItemProperty "$chave\Library").'Search Path'.Replace('$(DELPHI)', $raiz)
$dcc = Join-Path $raiz 'Bin\DCC32.EXE'

$dcu = Join-Path $aqui 'dcu'
New-Item -ItemType Directory -Force $dcu | Out-Null

& $dcc -B -Q "-U$busca;$projeto" "-I$busca" "-R$busca" "-E$aqui" "-N$dcu" (Join-Path $aqui 'TesteBuscaLetraWeb.dpr')
if ($LASTEXITCODE -ne 0) { Write-Host 'Falha ao compilar os testes.'; exit 100 }

$exe = Join-Path $aqui 'TesteBuscaLetraWeb.exe'
if ($AoVivo) { & $exe --ao-vivo } else { & $exe }
exit $LASTEXITCODE
