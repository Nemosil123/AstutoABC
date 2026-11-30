# Astuto ABC - Aplicación educativa de lectoescritura
# Copyright (C) 2026 Jorge Maganto
#
# Este programa es software libre: puedes redistribuirlo y/o modificarlo
# bajo los términos de la Licencia Pública General de GNU publicada por
# la Free Software Foundation, versión 3 de la Licencia.
#
# Este programa se distribuye con la esperanza de que sea útil,
# pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
# para más detalles (archivo LICENSE incluido con este programa).

$ErrorActionPreference = 'Stop'
$outDir = Join-Path $PSScriptRoot 'fonts'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$ua = @{ 'User-Agent' = 'Mozilla/5.0' }

function Get-FontCss([string]$family) {
    $url = 'https://fonts.googleapis.com/css2?family=' + ($family -replace ' ', '+') + ':wght@400;700&display=swap'
    try { return (Invoke-WebRequest -Uri $url -Headers $ua -UseBasicParsing).Content }
    catch { return (Invoke-WebRequest -Uri ('https://fonts.googleapis.com/css2?family=' + ($family -replace ' ', '+') + '&display=swap') -Headers $ua -UseBasicParsing).Content }
}

function Save-Ttf([string]$css, [int]$weight, [string]$targetName) {
    $blocks = [regex]::Matches($css, '(?s)@font-face\s*\{[^}]*\}')
    $chosen = $null
    foreach ($b in $blocks) {
        $block = $b.Value
        if ($block -match 'font-style:\s*italic') { continue }
        $w = 400
        if ($block -match 'font-weight:\s*(\d+)') { $w = [int]$Matches[1] }
        if ($w -ne $weight) { continue }
        if ($block -match 'url\((https://fonts\.gstatic\.com/[^)]+?\.ttf)\)') {
            $chosen = $Matches[1]; break
        }
    }
    if (-not $chosen) {
        # fallback: primer ttf no-italic
        foreach ($b in $blocks) {
            $block = $b.Value
            if ($block -match 'font-style:\s*italic') { continue }
            if ($block -match 'url\((https://fonts\.gstatic\.com/[^)]+?\.ttf)\)') { $chosen = $Matches[1]; break }
        }
    }
    if (-not $chosen) { throw "No se encontró TTF para peso $weight en $targetName" }
    $target = Join-Path $outDir $targetName
    Invoke-WebRequest -Uri $chosen -OutFile $target -UseBasicParsing
    Write-Host "OK $targetName <- $chosen"
}

$nunito = Get-FontCss 'Nunito'
Save-Ttf $nunito 400 'Nunito-Regular.ttf'
Save-Ttf $nunito 700 'Nunito-Bold.ttf'

$fredoka = Get-FontCss 'Fredoka'
Save-Ttf $fredoka 400 'Fredoka-Regular.ttf'
Save-Ttf $fredoka 700 'Fredoka-Bold.ttf'

$playwrite = Get-FontCss 'Playwrite ES'
Save-Ttf $playwrite 400 'PlaywriteES-Regular.ttf'

Write-Host 'Fuentes descargadas.'

