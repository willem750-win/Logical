<#
  Maakt het lesmateriaal voor de leerkracht als PDF:
    Logic-leerkracht-<taal>.pdf  handleiding: lesdoelen, voorbereiding, verloop, oplossingen
    Logic-werkbladen-<taal>.pdf  werkbladen voor de leerling: zonder oplossingen, met lijnen

  Bron: helpsrc\leerkracht\<taal>\*.html, een bestand per les (op naam gesorteerd).
  In een lesbestand:
    <!-- titel: ... -->                  eerste regel, titel in de inhoudsopgave
    <div class="alleen-lk"> ... </div>   alleen in de handleiding (geen andere div erin)
    <div class="alleen-wb"> ... </div>   alleen op het werkblad (geen andere div erin)
    <div class="vraag" data-lijnen="3">  vraag; de <div class="antw"> erin wordt op het werkblad 3 lege lijnen
    <span class="antw-in">..</span>      antwoord in een invultabel; leeg op het werkblad
    <!-- schema: les40#arduino -->       de eerste figuur met een svg na id="arduino" in helpsrc\<taal>\les40.html

  Gebruik (na make-help.ps1, want de afbeeldingen komen uit de help-map):
      powershell -ExecutionPolicy Bypass -File helpsrc\make-leerkracht.ps1 [-Out <help-map>] [-Langs nl] [-PdfDir <map>]
#>
param(
  [string]$Out,
  [string[]]$Langs = @('nl'),
  [string]$PdfDir,
  [string]$Version
)

$ErrorActionPreference = 'Stop'
$Src = $PSScriptRoot
$Proj = Split-Path $Src -Parent
if (-not $Out) { $Out = Join-Path $Proj 'Resultaat/help' }
if (-not $PdfDir) { $PdfDir = $Out }
if (-not (Test-Path (Join-Path $Out 'help.css'))) { throw "Eerst make-help.ps1 uitvoeren: $Out bevat geen help." }
if (-not $Version) {
  $m = Select-String -Path (Join-Path $Proj 'uabout.pas') -Pattern "AppVersion\s*=\s*'([^']+)'" | Select-Object -First 1
  if ($m) { $Version = $m.Matches[0].Groups[1].Value }
}
$Edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
          "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Edge) { throw 'Microsoft Edge niet gevonden: nodig om de PDF te maken.' }

$Txt = @{
  nl = @{ sub = 'Simulator voor digitale schakelingen'; lk = 'Handleiding voor de leerkracht'; wb = 'Werkbladen';
          deel = 'Lessen met echte hardware: Arduino en Velleman K8055'; toc = 'Inhoud'; ver = 'Versie';
          naam = 'Naam'; klas = 'Klas'; datum = 'Datum' }
}

$Utf8 = New-Object System.Text.UTF8Encoding($false)

$Css = @'
body { background: #fff; }
.doc { max-width: none; padding: 0; }
.page { break-before: page; }
.cover { text-align: center; padding-top: 180px; }
.cover img { width: 96px; height: 96px; }
.cover h1 { font-size: 40px; margin: 18px 0 6px; }
.cover p { color: var(--muted); font-size: 18px; margin: 4px 0; }
ol.toc { font-size: 14px; }
ol.toc li { margin-bottom: 4px; }
ol.toc a { color: var(--text); text-decoration: none; }
table, figure, .tip, .goal, .vraag { break-inside: avoid; }
h1, h2, h3 { break-after: avoid; }
a { text-decoration: none; color: inherit; }
.kop { color: var(--muted); margin-top: -6px; }
.naam { display: flex; gap: 18px; margin: 0 0 14px; font-size: 14px; }
.naam span { flex: 1; border-bottom: 1px solid #555; padding-bottom: 2px; }
.vraag { margin: 10px 0 14px; }
.vraag p { margin-bottom: 4px; }
.antw { background: #eef7ee; border-left: 4px solid #2a9d3a; padding: 6px 10px; margin: 4px 0; }
.antw-in { color: #1f7a2e; font-style: italic; }
.lijnen { background: repeating-linear-gradient(to bottom, transparent 0, transparent 8.6mm, #999 8.6mm, #999 calc(8.6mm + 1px)); }
table.invul td { height: 9mm; }
td:first-child { white-space: nowrap; }
table.invul td:first-child { white-space: normal; }
table.invul td:first-child { width: 40%; }
@page { size: A4; margin: 15mm 14mm; }
'@

function Get-Schema([string]$LangDir, [string]$Spec) {
  $Page, $Anchor = $Spec.Split('#')
  $File = Join-Path $LangDir "$Page.html"
  if (-not (Test-Path $File)) { throw "Schema niet gevonden: $File" }
  $H = [IO.File]::ReadAllText($File, $Utf8)
  $Start = 0
  if ($Anchor) {
    $Start = $H.IndexOf("id=""$Anchor""")
    if ($Start -lt 0) { throw "Anker $Anchor niet gevonden in $File" }
  }
  $M = [regex]::new('(?s)<figure>\s*<svg.*?</figure>').Match($H, $Start)
  if (-not $M.Success) { throw "Geen schema na $Spec" }
  return $M.Value
}

function Write-Pdf([string]$Html, [string]$Tmp, [string]$Pdf) {
  [IO.File]::WriteAllText($Tmp, $Html, $Utf8)
  if (Test-Path $Pdf) { Remove-Item $Pdf -Force }
  $Uri = ([Uri](Resolve-Path $Tmp).Path).AbsoluteUri
  $UserDir = Join-Path $env:TEMP 'logic-help-pdf-edge'
  $A = @('--headless=new', '--disable-gpu', '--no-first-run', '--no-pdf-header-footer',
         "--user-data-dir=`"$UserDir`"", "--print-to-pdf=`"$Pdf`"", $Uri)
  Start-Process -FilePath $Edge -ArgumentList $A -Wait -WindowStyle Hidden
  Remove-Item $Tmp -Force
  if (-not (Test-Path $Pdf)) { throw "PDF niet gemaakt: $Pdf" }
  $kb = [math]::Round((Get-Item $Pdf).Length / 1KB)
  Write-Host "PDF klaar: $Pdf ($kb KB)"
}

function New-Doc([string]$L, [string]$Title, [string]$Body) {
  return @"
<!DOCTYPE html>
<html lang="$L">
<head>
<meta charset="utf-8">
<title>$Title</title>
<link rel="stylesheet" href="../help.css">
<style>
$Css
</style>
</head>
<body>
<main class="doc">
$Body
</main>
</body>
</html>
"@
}

foreach ($L in $Langs) {
  $LkDir = Join-Path $Src "leerkracht/$L"
  if (-not (Test-Path $LkDir)) { continue }
  $LangDir = Join-Path $Src $L
  $T = $Txt[$L]
  $Toc = New-Object System.Text.StringBuilder
  $LkBody = New-Object System.Text.StringBuilder
  $WbBody = New-Object System.Text.StringBuilder
  foreach ($F in (Get-ChildItem $LkDir -Filter '*.html' | Sort-Object Name)) {
    $P = $F.BaseName
    $H = [IO.File]::ReadAllText($F.FullName, $Utf8)
    $Title = $P
    if ($H -match '^\s*<!--\s*titel:\s*(.*?)\s*-->') { $Title = $Matches[1] }
    $H = [regex]::Replace($H, '<!--\s*schema:\s*(\S+)\s*-->', { param($m) Get-Schema $LangDir $m.Groups[1].Value })
    $Geen = $H -match '<!--\s*geen-werkblad\s*-->'
    $H = [regex]::Replace($H, '(?s)<!--.*?-->\s*', '')

    # handleiding: alles behalve het werkbladdeel
    $Lk = [regex]::Replace($H, '(?s)<div class="alleen-wb[^"]*">.*?</div>\s*', '')
    # werkblad: geen leerkrachtdeel, antwoorden worden lijnen
    $Wb = [regex]::Replace($H, '(?s)<div class="alleen-lk[^"]*">.*?</div>\s*', '')
    $Wb = [regex]::Replace($Wb, '(?s)<div class="vraag" data-lijnen="(\d+)">(.*?)<div class="antw">.*?</div>', {
      param($m) $n = [int]$m.Groups[1].Value
      '<div class="vraag">' + $m.Groups[2].Value + '<div class="lijnen" style="height:' + (9 * $n) + 'mm"></div>' })
    $Wb = [regex]::Replace($Wb, '(?s)<span class="antw-in">.*?</span>', '')
    $Naam = "<p class=""naam""><span>$($T.naam):</span><span>$($T.klas):</span><span>$($T.datum):</span></p>"
    $Wb = [regex]::Replace($Wb, '(?s)(</h1>)', "`$1`n  $Naam", 1)

    $Esc = $Title.Replace('&', '&amp;')
    [void]$Toc.AppendLine("    <li><a href=""#$P"">$Esc</a></li>")
    [void]$LkBody.AppendLine("<section class=""page"" id=""$P"">`n$($Lk.Trim())`n</section>")
    if (-not $Geen) { [void]$WbBody.AppendLine("<section class=""page"">`n$($Wb.Trim())`n</section>") }
  }

  $Cover = @"
<section class="cover">
  <img src="../img/logo.png" alt="">
  <h1>Logic</h1>
  <p>$($T.sub)</p>
  <p><b>$($T.lk)</b></p>
  <p>$($T.deel)</p>
  <p>$($T.ver) $Version</p>
</section>
<section class="page">
  <h1>$($T.toc)</h1>
  <ol class="toc">
$($Toc.ToString().TrimEnd())
  </ol>
</section>
"@
  $Tmp = Join-Path $Out "$L/_lk.html"
  Write-Pdf (New-Doc $L "Logic - $($T.lk)" ($Cover + $LkBody.ToString())) $Tmp (Join-Path $PdfDir "Logic-leerkracht-$L.pdf")
  # werkbladen: geen titelblad, de eerste les mag op de eerste pagina
  $WbHtml = $WbBody.ToString() -replace '^<section class="page">', '<section>'
  Write-Pdf (New-Doc $L "Logic - $($T.wb)" $WbHtml) $Tmp (Join-Path $PdfDir "Logic-werkbladen-$L.pdf")
}
