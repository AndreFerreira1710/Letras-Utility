param(
    [string]$Modelo = "",
    [string]$Titulo = "",
    [string]$Pptx = "",
    [string]$TextoEntrada = "",
    [string]$SaidaDocx = "",
    [string]$SaidaTxt = ""
)

# Script de extracao de estrofes/coros e geracao de DOCX no modelo Word
# Padrao Somente Crer / Tabernaculo da Fe Uberlandia

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Escape-Xml([string]$s) {
    if (-not $s) { return '' }
    return [System.Security.SecurityElement]::Escape($s)
}

function Set-ZipEntryText($zip, [string]$entryPath, [string]$content) {
    $existing = $zip.GetEntry($entryPath)
    if ($existing) { $existing.Delete() }
    $entry = $zip.CreateEntry($entryPath, [System.IO.Compression.CompressionLevel]::Optimal)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $sw = New-Object System.IO.StreamWriter($entry.Open(), $utf8NoBom)
    $sw.Write($content)
    $sw.Flush()
    $sw.Close()
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Modelo) {
    $candidatos = @(
        (Join-Path $scriptDir "HINOS_IMPRESSOS\Modelo Hinos Impressos.docx"),
        (Join-Path (Split-Path -Parent $scriptDir) "HINOS_IMPRESSOS\Modelo Hinos Impressos.docx"),
        "D:\Projects\Letras Utility\HINOS_IMPRESSOS\Modelo Hinos Impressos.docx"
    )
    foreach ($c in $candidatos) {
        if (Test-Path -LiteralPath $c) {
            $Modelo = $c
            break
        }
    }
}

if (-not $Titulo) { $Titulo = "Hino Sem Titulo" }

$blocos = New-Object System.Collections.ArrayList

# 1. Tenta extrair a partir do arquivo PPTX
if ($Pptx -and (Test-Path -LiteralPath $Pptx)) {
    try {
        $zipPptx = [System.IO.Compression.ZipFile]::OpenRead($Pptx)
        try {
            $slides = $zipPptx.Entries | Where-Object { $_.FullName -match '^ppt/slides/slide\d+\.xml$' } |
                Sort-Object { [int]([regex]::Match($_.FullName, 'slide(\d+)\.xml').Groups[1].Value) }

            $slidesLetra = if ($slides.Count -gt 1) { $slides[1..($slides.Count - 1)] } else { @() }

            $blocoAtualLinhas = New-Object System.Collections.ArrayList
            $blocoAtualIsCoro = $false

            foreach ($s in $slidesLetra) {
                $sr = New-Object System.IO.StreamReader($s.Open(), [Text.Encoding]::UTF8)
                $xml = $sr.ReadToEnd(); $sr.Close()

                $paras = [regex]::Matches($xml, '<a:p>.*?</a:p>')
                $slideLines = New-Object System.Collections.ArrayList
                $isCoro = $false
                foreach ($p in $paras) {
                    $pXml = $p.Value
                    $ts = ([regex]::Matches($pXml, '<a:t>([^<]+)</a:t>') | ForEach-Object {
                        [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value)
                    }) -join ''
                    $ts = $ts.Trim()
                    if ($ts) {
                        if ($pXml -match '(?i)val="(FFFF00|FEE12B|FFE500|FFD700|FFC000|FFCC00)"') {
                            $isCoro = $true
                        }
                        [void]$slideLines.Add($ts)
                    }
                }
                $textoSlide = ($slideLines -join ' ').Trim()
                if (-not $textoSlide) { continue }

                if ($textoSlide.StartsWith('*') -and $textoSlide.EndsWith('*')) {
                    $isCoro = $true
                }
                $textoSlide = $textoSlide.Trim('*').Trim()

                # Separa se mudou de tipo (Normal <-> Coro) ou estrofe normal com 4 versos
                if ($blocoAtualLinhas.Count -gt 0 -and ($isCoro -ne $blocoAtualIsCoro -or (-not $isCoro -and $blocoAtualLinhas.Count -ge 4))) {
                    [void]$blocos.Add(@{ IsCoro = $blocoAtualIsCoro; Linhas = @($blocoAtualLinhas) })
                    $blocoAtualLinhas = New-Object System.Collections.ArrayList
                }

                $blocoAtualIsCoro = $isCoro
                [void]$blocoAtualLinhas.Add($textoSlide)
            }
            if ($blocoAtualLinhas.Count -gt 0) {
                [void]$blocos.Add(@{ IsCoro = $blocoAtualIsCoro; Linhas = @($blocoAtualLinhas) })
            }
        } finally {
            $zipPptx.Dispose()
        }
    } catch {
        Write-Warning "Falha ao processar PPTX: $_"
    }
}

# 2. Fallback pelo TextoEntrada
if ($blocos.Count -eq 0 -and $TextoEntrada) {
    $conteudoTexto = ""
    if (Test-Path -LiteralPath $TextoEntrada) {
        $conteudoTexto = [System.IO.File]::ReadAllText($TextoEntrada, [System.Text.Encoding]::GetEncoding(1252))
    } else {
        $conteudoTexto = $TextoEntrada
    }

    $paragrafos = [regex]::Split($conteudoTexto.Trim(), "(\r?\n\s*){2,}")
    foreach ($p in $paragrafos) {
        $pTrim = $p.Trim()
        if (-not $pTrim) { continue }
        $isCoro = ($pTrim.StartsWith('*') -and $pTrim.EndsWith('*'))
        $linhas = ($pTrim.Trim('*').Trim() -split "\r?\n") | ForEach-Object { $_.Trim() } | Where-Object { $_ }
        if ($linhas.Count -gt 0) {
            [void]$blocos.Add(@{ IsCoro = $isCoro; Linhas = @($linhas) })
        }
    }
}

if ($blocos.Count -eq 0) {
    Write-Error "Nenhum verso encontrado para o hino."
    exit 1
}

# 3. Gera SaidaTxt para o Delphi ler diretamente
if ($SaidaTxt) {
    $txtLines = New-Object System.Collections.ArrayList
    [void]$txtLines.Add("TITULO=" + $Titulo)
    foreach ($b in $blocos) {
        $tag = if ($b.IsCoro) { "[CORO]" } else { "[ESTROFE]" }
        [void]$txtLines.Add($tag)
        foreach ($ln in $b.Linhas) {
            [void]$txtLines.Add($ln)
        }
        [void]$txtLines.Add("---")
    }
    [System.IO.File]::WriteAllLines($SaidaTxt, $txtLines, [System.Text.Encoding]::GetEncoding(1252))
}

# 4. Gera documento DOCX se solicitado e modelo existir
if ($SaidaDocx -and $Modelo -and (Test-Path -LiteralPath $Modelo)) {
    $dirSaida = Split-Path -Parent $SaidaDocx
    if ($dirSaida -and -not (Test-Path -LiteralPath $dirSaida)) {
        New-Item -ItemType Directory -Path $dirSaida -Force | Out-Null
    }
    Copy-Item -LiteralPath $Modelo -Destination $SaidaDocx -Force
    $zip = [System.IO.Compression.ZipFile]::Open($SaidaDocx, [System.IO.Compression.ZipArchiveMode]::Update)
    try {
        # Atualiza o cabeçalho (header1.xml)
        $hEntry = $zip.GetEntry("word/header1.xml")
        if ($hEntry) {
            $sr = New-Object System.IO.StreamReader($hEntry.Open(), [Text.Encoding]::UTF8)
            $hXml = $sr.ReadToEnd(); $sr.Close()
            $hXml = $hXml -replace "<w:t>Prece Matinal</w:t>", ("<w:t>" + (Escape-Xml $Titulo) + "</w:t>")
            Set-ZipEntryText $zip "word/header1.xml" $hXml
        }

        # Atualiza o corpo (document.xml)
        $dEntry = $zip.GetEntry("word/document.xml")
        $sr = New-Object System.IO.StreamReader($dEntry.Open(), [Text.Encoding]::UTF8)
        $dXml = $sr.ReadToEnd(); $sr.Close()
        $sectMatch = [regex]::Match($dXml, "<w:sectPr.*?</w:sectPr>")
        $sectPr = if ($sectMatch.Success) { $sectMatch.Value } else { "" }

        $body = ""
        for ($i = 0; $i -lt $blocos.Count; $i++) {
            $b = $blocos[$i]
            $isCoro = $b.IsCoro
            foreach ($ln in $b.Linhas) {
                $lnEsc = Escape-Xml $ln
                if ($isCoro) {
                    $body += '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:b/><w:bCs/><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr></w:pPr>' +
                             '<w:r><w:rPr><w:b/><w:bCs/><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr><w:t xml:space="preserve">' + $lnEsc + '</w:t></w:r></w:p>'
                } else {
                    $body += '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr></w:pPr>' +
                             '<w:r><w:rPr><w:sz w:val="36"/><w:szCs w:val="36"/></w:rPr><w:t xml:space="preserve">' + $lnEsc + '</w:t></w:r></w:p>'
                }
            }
            if ($i -lt ($blocos.Count - 1)) {
                $body += '<w:p><w:pPr><w:spacing w:after="0"/><w:rPr><w:sz w:val="36"/></w:rPr></w:pPr></w:p>'
            }
        }

        $novoDocXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
            '<w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas" xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" xmlns:v="urn:schemas-microsoft-com:vml" xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:w10="urn:schemas-microsoft-com:office:word" xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml" xmlns:w15="http://schemas.microsoft.com/office/word/2012/wordml" xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup" xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk" xmlns:wne="http://schemas.microsoft.com/office/word/2006/wordml" xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape" mc:Ignorable="w14 w15 wp14">' +
            '<w:body>' + $body + $sectPr + '</w:body></w:document>'

        Set-ZipEntryText $zip "word/document.xml" $novoDocXml
    } finally {
        $zip.Dispose()
    }
}
Write-Output "OK $($blocos.Count)"
