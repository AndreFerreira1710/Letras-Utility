param(
    [Parameter(Mandatory = $true)][string]$Entrada
)
# Gera um arquivo PowerPoint (.pptx) de hino no padrao Somente Crer (idêntico ao sc-slide-generator.vercel.app)
# Lendo arquivo de entrada ANSI (Windows-1252) gerado pelo Letras Utility (Delphi 7):
# Linha 1: Numero e Nome do Hino
# Linha 2: Autor do Hino
# Linha 3: Caminho completo do arquivo .pptx de saida
# Linha 4 em diante: Letra do hino (estrofes separadas por linha em branco; coro entre *...*)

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

if (-not (Test-Path -LiteralPath $Entrada)) {
    Write-Error "Arquivo de entrada nao encontrado: $Entrada"
    exit 1
}

$enc1252 = [System.Text.Encoding]::GetEncoding(1252)
$todasLinhas = [System.IO.File]::ReadAllLines($Entrada, $enc1252)
if ($todasLinhas.Count -lt 3) {
    Write-Error "Arquivo de entrada invalido."
    exit 2
}

$nomeHino = $todasLinhas[0].Trim()
$autorHino = $todasLinhas[1].Trim()
$caminhoSaida = $todasLinhas[2].Trim()

if (-not $nomeHino) { $nomeHino = 'HINO SEM TITULO' }
if (-not $autorHino) { $autorHino = 'Desconhecido' }

$letraBruta = ''
if ($todasLinhas.Count -gt 3) {
    $letraBruta = ($todasLinhas[3..($todasLinhas.Count - 1)] -join "`n")
}

# Separa estrofes por linhas em branco
$blocosBrutos = [regex]::Split($letraBruta.Trim(), "(\r?\n\s*){2,}")
$estrofes = New-Object System.Collections.ArrayList
foreach ($b in $blocosBrutos) {
    $bLimpo = $b.Trim()
    if ($bLimpo -ne '') {
        [void]$estrofes.Add($bLimpo)
    }
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$templatePath = Join-Path $scriptDir 'template_hino.pptx'
if (-not (Test-Path -LiteralPath $templatePath)) {
    Write-Error "Template base nao encontrado: $templatePath"
    exit 3
}

$dirSaida = Split-Path -Parent $caminhoSaida
if ($dirSaida -and -not (Test-Path -LiteralPath $dirSaida)) {
    New-Item -ItemType Directory -Path $dirSaida -Force | Out-Null
}

Copy-Item -LiteralPath $templatePath -Destination $caminhoSaida -Force

$zip = [System.IO.Compression.ZipFile]::Open($caminhoSaida, [System.IO.Compression.ZipArchiveMode]::Update)
try {
    # 1. _rels/.rels
    $relsRoot = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>' +
        '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>' +
        '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>' +
        '</Relationships>'
    Set-ZipEntryText $zip '_rels/.rels' $relsRoot

    # 2. docProps/core.xml (inclui Titulo e Autor para indexacao automatica)
    $nowIso = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    $coreXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" ' +
        'xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" ' +
        'xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
        '<dc:title>' + (Escape-Xml $nomeHino) + '</dc:title>' +
        '<dc:creator>' + (Escape-Xml $autorHino) + '</dc:creator>' +
        '<cp:lastModifiedBy>Letras Utility - Somente Crer</cp:lastModifiedBy>' +
        '<cp:revision>1</cp:revision>' +
        '<dcterms:created xsi:type="dcterms:W3CDTF">' + $nowIso + '</dcterms:created>' +
        '<dcterms:modified xsi:type="dcterms:W3CDTF">' + $nowIso + '</dcterms:modified>' +
        '</cp:coreProperties>'
    Set-ZipEntryText $zip 'docProps/core.xml' $coreXml

    # Total de slides = 1 (capa) + N (estrofes) + 1 (slide final em branco)
    $totalSlides = $estrofes.Count + 2

    # 3. docProps/app.xml
    $appXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" ' +
        'xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">' +
        '<Application>Letras Utility - Somente Crer</Application>' +
        '<PresentationFormat>Apresentação na tela (16:9)</PresentationFormat>' +
        '<Slides>' + $totalSlides + '</Slides>' +
        '<Notes>0</Notes><HiddenSlides>0</HiddenSlides><MMClips>0</MMClips><ScaleCrop>false</ScaleCrop>' +
        '<Company>Somente Crer</Company><LinksUpToDate>false</LinksUpToDate><SharedDoc>false</SharedDoc>' +
        '<HyperlinksChanged>false</HyperlinksChanged><AppVersion>15.0000</AppVersion></Properties>'
    Set-ZipEntryText $zip 'docProps/app.xml' $appXml

    $slideLayoutRel1 = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>' +
        '</Relationships>'

    $slideLayoutRel7 = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout7.xml"/>' +
        '</Relationships>'

    # 4. Slide 1 (Capa: Numero e Nome + Autor)
    $tituloUpper = Escape-Xml ($nomeHino.ToUpper())
    $autorTexto = Escape-Xml ("(Autor: " + $autorHino + ")")

    $slide1Xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
        'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
        '<p:cSld><p:spTree>' +
        '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
        '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>' +
        '<p:sp><p:nvSpPr><p:cNvPr id="5" name="TituloCapa"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>' +
        '<p:spPr><a:xfrm><a:off x="748368" y="4114800"/><a:ext cx="8229600" cy="750000"/></a:xfrm>' +
        '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>' +
        '<p:txBody><a:bodyPr wrap="square" anchor="ctr"><a:spAutoFit/></a:bodyPr><a:lstStyle/>' +
        '<a:p><a:pPr algn="l"><a:defRPr/></a:pPr>' +
        '<a:r><a:rPr lang="pt-BR" sz="2400" b="1" dirty="0">' +
        '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
        '<a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill>' +
        '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
        '</a:rPr><a:t>' + $tituloUpper + '</a:t></a:r></a:p>' +
        '<a:p><a:pPr algn="l"><a:defRPr/></a:pPr>' +
        '<a:r><a:rPr lang="pt-BR" sz="1600" b="1" dirty="0">' +
        '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
        '<a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill>' +
        '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
        '</a:rPr><a:t>' + $autorTexto + '</a:t></a:r></a:p>' +
        '</p:txBody></p:sp></p:spTree></p:cSld>' +
        '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
        '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
        'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
        '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
        '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
        '</mc:AlternateContent></p:sld>'

    Set-ZipEntryText $zip 'ppt/slides/slide1.xml' $slide1Xml
    Set-ZipEntryText $zip 'ppt/slides/_rels/slide1.xml.rels' $slideLayoutRel1

    # 5. Slides das Estrofes e Coros (2 .. N+1)
    $slideIndex = 2
    foreach ($bloco in $estrofes) {
        $ehCoro = ($bloco.StartsWith('*') -and $bloco.EndsWith('*'))
        $corHex = if ($ehCoro) { 'FFFF00' } else { 'FFFFFF' }
        $textoLimpo = $bloco.Replace('*', '').Trim()

        $linhasEstrofe = $textoLimpo -split "\r?\n"
        $paragrafosXml = ''
        foreach ($ln in $linhasEstrofe) {
            $lnTrim = $ln.Trim()
            if ($lnTrim -ne '') {
                $lnEsc = Escape-Xml ($lnTrim.ToUpper())
                $paragrafosXml += '<a:p><a:pPr algn="ctr"><a:defRPr/></a:pPr>' +
                    '<a:r><a:rPr lang="pt-BR" sz="3200" b="1" dirty="0">' +
                    '<a:ln w="18415" cmpd="sng"><a:noFill/><a:prstDash val="solid"/></a:ln>' +
                    '<a:solidFill><a:srgbClr val="' + $corHex + '"/></a:solidFill>' +
                    '<a:latin typeface="VAGRundschriftD" pitchFamily="34" charset="0"/>' +
                    '</a:rPr><a:t>' + $lnEsc + '</a:t></a:r></a:p>'
            }
        }

        if (-not $paragrafosXml) {
            $paragrafosXml = '<a:p><a:pPr algn="ctr"/><a:endParaRPr lang="pt-BR" sz="3200" b="1"/></a:p>'
        }

        $slideEstrofeXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
            '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
            'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
            '<p:cSld><p:spTree>' +
            '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
            '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>' +
            '<p:sp><p:nvSpPr><p:cNvPr id="5" name="LetraEstrofe"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>' +
            '<p:spPr><a:xfrm><a:off x="0" y="4049452"/><a:ext cx="9144000" cy="1077218"/></a:xfrm>' +
            '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>' +
            '<p:txBody><a:bodyPr wrap="square" anchor="ctr"><a:spAutoFit/></a:bodyPr><a:lstStyle/>' +
            $paragrafosXml +
            '</p:txBody></p:sp></p:spTree></p:cSld>' +
            '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
            '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
            'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
            '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
            '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
            '</mc:AlternateContent></p:sld>'

        Set-ZipEntryText $zip ("ppt/slides/slide$slideIndex.xml") $slideEstrofeXml
        Set-ZipEntryText $zip ("ppt/slides/_rels/slide$slideIndex.xml.rels") $slideLayoutRel7
        $slideIndex++
    }

    # 6. Ultimo Slide (Em branco com background do Master Slide)
    $slideFinalXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
        'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">' +
        '<p:cSld><p:spTree>' +
        '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>' +
        '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>' +
        '</p:spTree></p:cSld>' +
        '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>' +
        '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" ' +
        'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main">' +
        '<mc:Choice Requires="p14"><p:transition p14:dur="300"><p:zoom/></p:transition></mc:Choice>' +
        '<mc:Fallback xmlns=""><p:transition><p:zoom/></p:transition></mc:Fallback>' +
        '</mc:AlternateContent></p:sld>'

    Set-ZipEntryText $zip ("ppt/slides/slide$slideIndex.xml") $slideFinalXml
    Set-ZipEntryText $zip ("ppt/slides/_rels/slide$slideIndex.xml.rels") $slideLayoutRel7

    # 7. Atualiza ppt/_rels/presentation.xml.rels
    $presRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>'
    for ($i = 1; $i -le $totalSlides; $i++) {
        $rId = $i + 1
        $presRels += '<Relationship Id="rId' + $rId + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide' + $i + '.xml"/>'
    }
    $baseExtra = $totalSlides + 2
    $presRels += '<Relationship Id="rId' + ($baseExtra) + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/presProps" Target="presProps.xml"/>' +
        '<Relationship Id="rId' + ($baseExtra + 1) + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/viewProps" Target="viewProps.xml"/>' +
        '<Relationship Id="rId' + ($baseExtra + 2) + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>' +
        '<Relationship Id="rId' + ($baseExtra + 3) + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/tableStyles" Target="tableStyles.xml"/>' +
        '</Relationships>'
    Set-ZipEntryText $zip 'ppt/_rels/presentation.xml.rels' $presRels

    # 8. Atualiza ppt/presentation.xml
    $sldIdLst = ''
    for ($i = 1; $i -le $totalSlides; $i++) {
        $sldId = 255 + $i
        $rId = $i + 1
        $sldIdLst += '<p:sldId id="' + $sldId + '" r:id="rId' + $rId + '"/>'
    }

    $presXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" ' +
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" ' +
        'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" saveSubsetFonts="1">' +
        '<p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>' +
        '<p:sldIdLst>' + $sldIdLst + '</p:sldIdLst>' +
        '<p:sldSz cx="9144000" cy="5143500" type="screen16x9"/>' +
        '<p:notesSz cx="6858000" cy="9144000"/>' +
        '</p:presentation>'
    Set-ZipEntryText $zip 'ppt/presentation.xml' $presXml

    # 9. Atualiza [Content_Types].xml
    $ctOverrides = ''
    for ($i = 1; $i -le $totalSlides; $i++) {
        $ctOverrides += '<Override PartName="/ppt/slides/slide' + $i + '.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>'
    }
    for ($i = 1; $i -le 11; $i++) {
        $ctOverrides += '<Override PartName="/ppt/slideLayouts/slideLayout' + $i + '.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>'
    }

    $contentTypesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
        '<Default Extension="png" ContentType="image/png"/>' +
        '<Default Extension="jpeg" ContentType="image/jpeg"/>' +
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
        '<Default Extension="xml" ContentType="application/xml"/>' +
        '<Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>' +
        '<Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>' +
        $ctOverrides +
        '<Override PartName="/ppt/presProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presProps+xml"/>' +
        '<Override PartName="/ppt/viewProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.viewProps+xml"/>' +
        '<Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>' +
        '<Override PartName="/ppt/theme/theme2.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>' +
        '<Override PartName="/ppt/tableStyles.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.tableStyles+xml"/>' +
        '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>' +
        '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>' +
        '</Types>'
    Set-ZipEntryText $zip '[Content_Types].xml' $contentTypesXml
}
finally {
    $zip.Dispose()
}

Write-Output ("OK " + $totalSlides)
