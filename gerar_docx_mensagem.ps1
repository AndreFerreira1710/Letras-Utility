param(
    [string]$Titulo = "",
    [string]$Subtitulo = "",
    [string]$ResumoIA = "",
    [string]$ArquivoEntrada = "",
    [string]$SaidaDocx = ""
)

# Script de geracao de documento Word (.docx) para paragrafos das Mensagens de William Branham
# Letras Utility - Tabernaculo da Fe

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
$modelo = Join-Path $scriptDir "HINOS_IMPRESSOS\Modelo Hinos Impressos.docx"
if (-not (Test-Path -LiteralPath $modelo)) {
    $modelo = Join-Path (Split-Path -Parent $scriptDir) "HINOS_IMPRESSOS\Modelo Hinos Impressos.docx"
}

if (-not (Test-Path -LiteralPath $modelo)) {
    Write-Error "Modelo DOCX base nao encontrado: $modelo"
    exit 1
}

if (-not $SaidaDocx) {
    $SaidaDocx = [System.IO.Path]::ChangeExtension($ArquivoEntrada, ".docx")
}

# Le o arquivo de texto com os paragrafos selecionados
$linhas = @()
if ($ArquivoEntrada -and (Test-Path -LiteralPath $ArquivoEntrada)) {
    $linhas = [System.IO.File]::ReadAllLines($ArquivoEntrada, [System.Text.Encoding]::GetEncoding("Windows-1252"))
}

# Monta o XML do documento Word
$bodyXml = New-Object System.Text.StringBuilder

# Cabecalho do Documento
$bodyXml.Append(@"
<w:p>
  <w:pPr>
    <w:jc w:val="center"/>
    <w:spacing w:before="120" w:after="80"/>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Segoe UI" w:hAnsi="Segoe UI"/>
      <w:b/>
      <w:sz w:val="32"/>
      <w:color w:val="213D8A"/>
    </w:rPr>
    <w:t>$([System.Security.SecurityElement]::Escape($Titulo))</w:t>
  </w:r>
</w:p>
<w:p>
  <w:pPr>
    <w:jc w:val="center"/>
    <w:spacing w:after="240"/>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Segoe UI" w:hAnsi="Segoe UI"/>
      <w:i/>
      <w:sz w:val="22"/>
      <w:color w:val="64748B"/>
    </w:rPr>
    <w:t>$([System.Security.SecurityElement]::Escape($Subtitulo))</w:t>
  </w:r>
</w:p>
"@)

# Se houver sintese da IA, inclui bloco destacado
if ($ResumoIA) {
    $bodyXml.Append(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="100" w:after="200"/>
    <w:ind w:left="400" w:right="400"/>
    <w:pBdr>
      <w:left w:val="single" w:sz="24" w:space="12" w:color="2563EB"/>
    </w:pBdr>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Segoe UI" w:hAnsi="Segoe UI"/>
      <w:b/>
      <w:sz w:val="20"/>
      <w:color w:val="1E3A8A"/>
    </w:rPr>
    <w:t>Contexto Teologico da Pesquisa (Gemini Flash): </w:t>
  </w:r>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Segoe UI" w:hAnsi="Segoe UI"/>
      <w:sz w:val="20"/>
      <w:color w:val="334155"/>
    </w:rPr>
    <w:t>$([System.Security.SecurityElement]::Escape($ResumoIA))</w:t>
  </w:r>
</w:p>
"@)
}

# Processa cada paragrafo
$parAtualNum = ""
$parAtualTexto = New-Object System.Text.StringBuilder

foreach ($linha in $linhas) {
    $l = $linha.Trim()
    if ($l -match '^\[§\s*(\d+)\]') {
        # Emite paragrafo anterior se houver
        if ($parAtualNum -and ($parAtualTexto.Length -gt 0)) {
            $txtLimpo = [System.Security.SecurityElement]::Escape($parAtualTexto.ToString().Trim())
            $bodyXml.Append(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="140" w:after="140"/>
    <w:ind w:firstLine="360"/>
    <w:jc w:val="both"/>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Georgia" w:hAnsi="Georgia"/>
      <w:b/>
      <w:sz w:val="24"/>
      <w:color w:val="B45309"/>
    </w:rPr>
    <w:t>§ $parAtualNum  </w:t>
  </w:r>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Georgia" w:hAnsi="Georgia"/>
      <w:sz w:val="23"/>
      <w:color w:val="0F172A"/>
    </w:rPr>
    <w:t>$txtLimpo</w:t>
  </w:r>
</w:p>
"@)
            $parAtualTexto.Clear()
        }
        $parAtualNum = $matches[1]
        $resto = $l.Substring($matches[0].Length).Trim()
        if ($resto) { [void]$parAtualTexto.Append($resto + " ") }
    } else {
        if ($l) {
            [void]$parAtualTexto.Append($l + " ")
        }
    }
}

# Emite o ultimo paragrafo
if ($parAtualNum -and ($parAtualTexto.Length -gt 0)) {
    $txtLimpo = [System.Security.SecurityElement]::Escape($parAtualTexto.ToString().Trim())
    $bodyXml.Append(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="140" w:after="140"/>
    <w:ind w:firstLine="360"/>
    <w:jc w:val="both"/>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Georgia" w:hAnsi="Georgia"/>
      <w:b/>
      <w:sz w:val="24"/>
      <w:color w:val="B45309"/>
    </w:rPr>
    <w:t>§ $parAtualNum  </w:t>
  </w:r>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Georgia" w:hAnsi="Georgia"/>
      <w:sz w:val="23"/>
      <w:color w:val="0F172A"/>
    </w:rPr>
    <w:t>$txtLimpo</w:t>
  </w:r>
</w:p>
"@)
}

# Rodape
$dataHoje = (Get-Date).ToString("dd/MM/yyyy HH:mm")
$bodyXml.Append(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="400"/>
    <w:pBdr>
      <w:top w:val="single" w:sz="6" w:space="8" w:color="CBD5E1"/>
    </w:pBdr>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Segoe UI" w:hAnsi="Segoe UI"/>
      <w:i/>
      <w:sz w:val="18"/>
      <w:color w:val="94A3B8"/>
    </w:rPr>
    <w:t>Letras Utility • Tabernaculo da Fe • Gerado em $dataHoje</w:t>
  </w:r>
</w:p>
"@)

# Copia modelo base e atualiza document.xml
[System.IO.File]::Copy($modelo, $SaidaDocx, $true)
$zip = [System.IO.Compression.ZipFile]::Open($SaidaDocx, [System.IO.Compression.ZipArchiveMode]::Update)
try {
    $docEntry = $zip.GetEntry("word/document.xml")
    $xmlContent = ""
    if ($docEntry) {
        $reader = New-Object System.IO.StreamReader($docEntry.Open(), [System.Text.Encoding]::UTF8)
        $xmlContent = $reader.ReadToEnd()
        $reader.Close()
    }

    # Substitui corpo do documento ou envolve
    $newXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
            xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
    $($bodyXml.ToString())
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134"/>
    </w:sectPr>
  </w:body>
</w:document>
"@
    Set-ZipEntryText $zip "word/document.xml" $newXml
} finally {
    $zip.Dispose()
}

Write-Host "[OK] Documento DOCX gerado com sucesso em: $SaidaDocx"
