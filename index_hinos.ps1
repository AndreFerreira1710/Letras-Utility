param(
    [Parameter(Mandatory = $true)][string]$Pasta,
    [Parameter(Mandatory = $true)][string]$Saida
)
# Varre a pasta de hinos (.pptx), extrai autor e letra e grava um arquivo TSV (Windows-1252/ANSI, igual ao Delphi 7 do Letras Utility)
# lido pelo Letras Utility para popular a tabela HINOS.
# Colunas: NUMERO <TAB> TITULO <TAB> AUTOR <TAB> PASTA <TAB> CAMINHO_RELATIVO <TAB> LETRA (quebras = char 0x01)

$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Limpar([string]$t, [int]$max) {
    if (-not $t) { return '' }
    $t = $t -replace "[`t`r`n`0]", ' '
    if ($t.Length -gt $max) { $t = $t.Substring(0, $max) }
    return $t.Trim()
}

function LerPptx([string]$arquivo) {
    $autor = ''
    $partes = New-Object System.Collections.ArrayList
    $zip = $null
    try {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($arquivo)
        $core = $zip.GetEntry('docProps/core.xml')
        if ($core) {
            $sr = New-Object System.IO.StreamReader($core.Open(), [Text.Encoding]::UTF8)
            $xml = $sr.ReadToEnd(); $sr.Close()
            if ($xml -match '<dc:creator>([^<]+)</dc:creator>') {
                $autor = [System.Net.WebUtility]::HtmlDecode($Matches[1]).Trim()
            }
        }
        $slides = $zip.Entries | Where-Object { $_.FullName -match '^ppt/slides/slide\d+\.xml$' } |
            Sort-Object { [int]([regex]::Match($_.FullName, 'slide(\d+)\.xml').Groups[1].Value) }
        $idxSlide = 0
        foreach ($s in $slides) {
            $idxSlide++
            $sr = New-Object System.IO.StreamReader($s.Open(), [Text.Encoding]::UTF8)
            $xml = $sr.ReadToEnd(); $sr.Close()
            if ($idxSlide -eq 1 -and $slides.Count -gt 1) { continue }
            $paras = [regex]::Matches($xml, '<a:p>.*?</a:p>')
            $slideLines = New-Object System.Collections.ArrayList
            $slideIsCoro = $false
            foreach ($p in $paras) {
                $pXml = $p.Value
                $ts = ([regex]::Matches($pXml, '<a:t>([^<]+)</a:t>') | ForEach-Object {
                    [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value)
                }) -join ''
                $ts = $ts.Trim()
                if ($ts) {
                    if ($pXml -match '(?i)val="(FFFF00|FEE12B|FFE500|FFD700|FFC000|FFCC00)"') {
                        $slideIsCoro = $true
                    }
                    [void]$slideLines.Add($ts)
                }
            }
            if ($slideLines.Count -gt 0) {
                $txtSlide = ($slideLines -join ' ').Trim('*').Trim()
                if ($slideIsCoro) { $txtSlide = '*' + $txtSlide + '*' }
                [void]$partes.Add($txtSlide)
            }
        }
    } catch { }
    finally { if ($zip) { $zip.Dispose() } }
    return @($autor, ($partes -join [string][char]1))
}

$raiz = (Resolve-Path -LiteralPath $Pasta).Path.TrimEnd('\')
$linhas = New-Object System.Collections.ArrayList
$arquivos = Get-ChildItem -LiteralPath $raiz -Recurse -File -Filter *.pptx |
    Where-Object { $_.Name -notlike '~$*' } | Sort-Object FullName

foreach ($f in $arquivos) {
    $rel = $f.FullName.Substring($raiz.Length + 1)
    $dir = Split-Path $rel -Parent
    if (-not $dir) { $dir = 'Geral' }

    $nome = [IO.Path]::GetFileNameWithoutExtension($f.Name)
    if ($nome -match '^(\d{1,4})') {
        $numero = $Matches[1].PadLeft(3, '0')
    } elseif ($nome -match '^(?i)hino\s*-\s*(\d{1,4})') {
        $numero = $Matches[1].PadLeft(3, '0')
    } else {
        $numero = '000'
    }

    $titulo = $nome
    $titulo = $titulo -replace '^(?i)hino\s*-\s*', ''
    $titulo = $titulo -replace '^\d{1,4}\s*-\s*', ''
    $titulo = $titulo -replace '^(?i)hino\s*-\s*', ''
    $titulo = $titulo -replace '^(?i)hino\s+', ''
    if ($titulo.StartsWith('-')) { $titulo = $titulo.Substring(1).Trim() }
    $titulo = $titulo.Trim()
    if (-not $titulo) { $titulo = $nome }

    $r = LerPptx $f.FullName
    $autor = $r[0]; if (-not $autor) { $autor = 'Desconhecido' }
    $letra = $r[1]
    if ($letra.Length -gt 8000) { $letra = $letra.Substring(0, 8000) }
    $letra = $letra -replace "[`t`r`n`0]", ' '

    [void]$linhas.Add((@(
        (Limpar $numero 10), (Limpar $titulo 150), (Limpar $autor 150),
        (Limpar $dir 150), (Limpar $rel 300), $letra) -join "`t"))
}

[IO.File]::WriteAllText($Saida, (($linhas -join "`n") + "`n"), ([Text.Encoding]::GetEncoding(1252)))
Write-Output ("OK " + $linhas.Count)
