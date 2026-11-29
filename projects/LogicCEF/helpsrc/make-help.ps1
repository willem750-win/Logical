<#
  Bouwt de help van Logic op uit de bronbestanden in deze map.

      helpsrc\help.css            -> Resultaat\help\help.css
      helpsrc\img\*.png           -> Resultaat\help\img\
      helpsrc\<taal>\<pagina>.html  (enkel de inhoud van <main>)
                                  -> Resultaat\help\<taal>\<pagina>.html

  Elke bronpagina begint met een regel  <!-- titel: ... -->  die als
  paginatitel gebruikt wordt. De navigatie links en de taalknoppen worden
  hier toegevoegd, zodat ze op alle pagina's gelijk blijven.

  Zoeken: per taal komt er een <taal>\zoekindex.js met de tekst van elke
  pagina, opgedeeld per kop (h2); zoek.js toont de treffers onder het
  zoekvak in de navigatie. Werkt zonder internet en zonder server.

  Gebruik:
      powershell -ExecutionPolicy Bypass -File helpsrc\make-help.ps1
#>
param([string]$Out)

$ErrorActionPreference = 'Stop'
$Src = $PSScriptRoot
if (-not $Out) { $Out = Join-Path (Split-Path $Src -Parent) 'Resultaat/help' }

$Langs = 'nl', 'en', 'fr', 'de'
$LangLabel = @{ nl = 'NL'; en = 'EN'; fr = 'FR'; de = 'DE' }
# zoekvak: tekst in het vak en tekst als er niets gevonden is
$ZoekTekst = @{
  nl = @('Zoeken in de help...', 'Niets gevonden.')
  en = @('Search the help...', 'Nothing found.')
  fr = @("Rechercher dans l'aide...", 'Aucun résultat.')
  de = @('In der Hilfe suchen...', 'Nichts gefunden.')
}

# Volgorde en groepen van de navigatie. 'group:' = tussenkop. Een naam met
# een # (pagina#anker) is een ingang naar een deel van een pagina: de drie
# niveaus van het leerpad.
$Pages = @(
  'index', 'installeren', 'werkwijze', 'leerpad',
  'leerpad#niveau-basis', 'leerpad#niveau-uitgebreid', 'leerpad#niveau-gevorderden', 'oefeningen',
  'group:scherm', 'knoppen', 'paneel', 'onderdelenbalk',
  'group:onderdelen', 'invoer', 'verwerking', 'uitvoer', 'voeding',
  'group:hardware', 'board', 'arduino-panelen', 'k8055', 'k8055-panelen',
  'group:werken', 'verbindingen', 'objecten', 'simulatie', 'logicrun', 'waarheidstabel', 'tijddiagram', 'instellingen'
)

$Nav = @{
  nl = @{ index = 'Start'; installeren = 'Installeren'; werkwijze = 'Aan de slag'; leerpad = 'Leerpad'; oefeningen = 'Oefeningen'; knoppen = 'Knoppenbalk'; paneel = 'Paneel &amp; raster';
          'leerpad#niveau-basis' = 'Basis'; 'leerpad#niveau-uitgebreid' = 'Uitgebreid'; 'leerpad#niveau-gevorderden' = 'Gevorderden';
          onderdelenbalk = 'Onderdelenbalk'; invoer = 'Invoer'; verwerking = 'Verwerking'; uitvoer = 'Uitvoer';
          voeding = 'Voeding &amp; voltmeter'; board = 'Arduino-board'; k8055 = 'Velleman K8055'; 'arduino-panelen' = 'Arduino-panelen'; 'k8055-panelen' = 'K8055-panelen'; 'group:hardware' = 'Echte hardware';
          verbindingen = 'Verbindingen'; objecten = 'Objecten bedienen'; simulatie = 'Simulatie'; logicrun = 'LogicRun'; waarheidstabel = 'Waarheidstabel'; tijddiagram = 'Tijddiagram';
          instellingen = 'Instellingen &amp; taal';
          'group:scherm' = 'Het scherm'; 'group:onderdelen' = 'Onderdelen'; 'group:werken' = 'Werken met Logic' }
  en = @{ index = 'Start'; installeren = 'Installing'; werkwijze = 'Getting started'; leerpad = 'Learning path'; oefeningen = 'Exercises'; knoppen = 'Button bar'; paneel = 'Panel &amp; grid';
          'leerpad#niveau-basis' = 'Basic'; 'leerpad#niveau-uitgebreid' = 'Extended'; 'leerpad#niveau-gevorderden' = 'Advanced';
          onderdelenbalk = 'Component bar'; invoer = 'Inputs'; verwerking = 'Processing'; uitvoer = 'Outputs';
          voeding = 'Power &amp; voltmeter'; board = 'Arduino board'; k8055 = 'Velleman K8055'; 'arduino-panelen' = 'Arduino panels'; 'k8055-panelen' = 'K8055 panels'; 'group:hardware' = 'Real hardware';
          verbindingen = 'Connections'; objecten = 'Working with objects'; simulatie = 'Simulation'; logicrun = 'LogicRun'; waarheidstabel = 'Truth table'; tijddiagram = 'Timing diagram';
          instellingen = 'Settings &amp; language';
          'group:scherm' = 'The window'; 'group:onderdelen' = 'Components'; 'group:werken' = 'Working with Logic' }
  fr = @{ index = 'Accueil'; installeren = 'Installation'; werkwijze = 'Premiers pas'; leerpad = 'Parcours'; oefeningen = 'Exercices'; knoppen = 'Barre de boutons'; paneel = 'Panneau &amp; grille';
          'leerpad#niveau-basis' = 'Base'; 'leerpad#niveau-uitgebreid' = 'Étendu'; 'leerpad#niveau-gevorderden' = 'Avancé';
          onderdelenbalk = 'Barre des composants'; invoer = 'Entrées'; verwerking = 'Traitement'; uitvoer = 'Sorties';
          voeding = 'Alimentation &amp; voltmètre'; board = 'Carte Arduino'; k8055 = 'Velleman K8055'; 'arduino-panelen' = 'Panneaux Arduino'; 'k8055-panelen' = 'Panneaux K8055'; 'group:hardware' = 'Vrai matériel';
          verbindingen = 'Connexions'; objecten = 'Manipuler les objets'; simulatie = 'Simulation'; logicrun = 'LogicRun'; waarheidstabel = 'Table de vérité'; tijddiagram = 'Chronogramme';
          instellingen = 'Réglages &amp; langue';
          'group:scherm' = 'La fenêtre'; 'group:onderdelen' = 'Composants'; 'group:werken' = 'Travailler avec Logic' }
  de = @{ index = 'Start'; installeren = 'Installation'; werkwijze = 'Erste Schritte'; leerpad = 'Lernpfad'; oefeningen = 'Übungen'; knoppen = 'Schaltflächenleiste'; paneel = 'Panel &amp; Raster';
          'leerpad#niveau-basis' = 'Basis'; 'leerpad#niveau-uitgebreid' = 'Erweitert'; 'leerpad#niveau-gevorderden' = 'Fortgeschritten';
          onderdelenbalk = 'Bauteilleiste'; invoer = 'Eingänge'; verwerking = 'Verarbeitung'; uitvoer = 'Ausgänge';
          voeding = 'Versorgung &amp; Voltmeter'; board = 'Arduino-Board'; k8055 = 'Velleman K8055'; 'arduino-panelen' = 'Arduino-Panels'; 'k8055-panelen' = 'K8055-Panels'; 'group:hardware' = 'Echte Hardware';
          verbindingen = 'Verbindungen'; objecten = 'Objekte bedienen'; simulatie = 'Simulation'; logicrun = 'LogicRun'; waarheidstabel = 'Wahrheitstabelle'; tijddiagram = 'Zeitdiagramm';
          instellingen = 'Einstellungen &amp; Sprache';
          'group:scherm' = 'Das Fenster'; 'group:onderdelen' = 'Bauteile'; 'group:werken' = 'Arbeiten mit Logic' }
}

# Pictogram per navigatie-item
$NavIcon = @{
  leerpad = 'knop-help'; oefeningen = 'knop-oef';
  knoppen = 'knop-simuleren'; paneel = 'knop-raster'; onderdelenbalk = 'pal-verbinding';
  invoer = 'pal-schakelaar'; verwerking = 'pal-en'; uitvoer = 'pal-lamp'; voeding = 'pal-rail-plus'; board = 'pal-board-uit'; k8055 = 'pal-k8055-uit'; 'arduino-panelen' = 'pal-board-in'; 'k8055-panelen' = 'pal-k8055-in';
  verbindingen = 'pal-verbinding'; objecten = 'knop-verwijder'; simulatie = 'knop-simuleren'; logicrun = 'knop-logicrun'; waarheidstabel = 'knop-waarheid'; tijddiagram = 'knop-tijd';
  instellingen = 'knop-instellingen'
}

$Utf8 = New-Object System.Text.UTF8Encoding($false)

New-Item -ItemType Directory -Force $Out | Out-Null
Copy-Item (Join-Path $Src 'help.css') (Join-Path $Out 'help.css') -Force
Copy-Item (Join-Path $Src 'stroom.js') (Join-Path $Out 'stroom.js') -Force
Copy-Item (Join-Path $Src 'zoek.js') (Join-Path $Out 'zoek.js') -Force
New-Item -ItemType Directory -Force (Join-Path $Out 'img') | Out-Null
Copy-Item (Join-Path $Src 'img/*') (Join-Path $Out 'img') -Force

$Count = 0
foreach ($L in $Langs) {
  $LangDir = Join-Path $Src $L
  if (-not (Test-Path $LangDir)) { continue }
  New-Item -ItemType Directory -Force (Join-Path $Out $L) | Out-Null
  $Zoek = New-Object System.Collections.ArrayList

  # gewone pagina's, plus de lessen van het leerpad (les*.html): die staan niet
  # apart in de navigatie, daar is 'Leerpad' actief
  $Lessons = @(Get-ChildItem $LangDir -Filter 'les*.html' | Sort-Object Name | ForEach-Object { $_.BaseName })
  foreach ($P in @($Pages | Where-Object { $_ -notlike 'group:*' -and $_ -notlike '*#*' }) + $Lessons) {
    $Active = if ($P -like 'les*') { 'leerpad' } else { $P }
    # een les hoort bij een niveau: energieblok en les 1-11 Basis, les 12-22
    # Gevorderden, magnetisme en les 23-42 Uitgebreid
    $ActiefNiveau = ''
    if ($P -match '^lesp[0-9]+$') { $ActiefNiveau = 'leerpad#niveau-basis' }
    elseif ($P -match '^lesm[0-9]+$') { $ActiefNiveau = 'leerpad#niveau-uitgebreid' }
    elseif ($P -match '^les([0-9]+)b?$') {
      $Nr = [int]$Matches[1]
      $ActiefNiveau = if ($Nr -le 11) { 'leerpad#niveau-basis' } elseif ($Nr -le 22) { 'leerpad#niveau-gevorderden' } else { 'leerpad#niveau-uitgebreid' }
    }
    $File = Join-Path $LangDir "$P.html"
    if (-not (Test-Path $File)) { continue }
    $Body = [IO.File]::ReadAllText($File, $Utf8)
    $Title = $Nav[$L][$P]
    if ($Body -match '^\s*<!--\s*titel:\s*(.*?)\s*-->') {
      $Title = $Matches[1]
      $Body = $Body.Substring($Matches[0].Length).TrimStart()
    }

    # zoekindex: de pagina per kop (h2), zonder tekeningen en scripts
    $PaginaTitel = [System.Net.WebUtility]::HtmlDecode($Title)
    foreach ($Deel in [regex]::Split($Body, '(?=<h2[\s>])')) {
      $Anker = ''; $Kop = ''
      if ($Deel -match '^<h2([^>]*)>([\s\S]*?)</h2>') {
        $Attr = $Matches[1]; $Kop = $Matches[2]
        if ($Attr -match 'id="([^"]+)"') { $Anker = $Matches[1] }
      }
      $Tekst = $Deel -replace '(?s)<svg.*?</svg>', ' ' -replace '(?s)<script.*?</script>', ' ' -replace '<[^>]+>', ' '
      $Tekst = ([System.Net.WebUtility]::HtmlDecode($Tekst) -replace '\s+', ' ').Trim()
      if ($Tekst.Length -lt 3) { continue }
      $Kop = ([System.Net.WebUtility]::HtmlDecode(($Kop -replace '<[^>]+>', '')) -replace '\s+', ' ').Trim()
      $U = "$P.html"; if ($Anker) { $U += "#$Anker" }
      $T = $PaginaTitel; if ($Kop) { $T += ' > ' + $Kop }
      [void]$Zoek.Add([ordered]@{ u = $U; t = $T; x = $Tekst })
    }

    $sb = New-Object System.Text.StringBuilder
    foreach ($N in $Pages) {
      if ($N -like 'group:*') {
        [void]$sb.AppendLine("  <div class=""group"">$($Nav[$L][$N])</div>")
        continue
      }
      if ($N -like '*#*') {
        $Deel = $N.Split('#')
        $subcls = if ($N -eq $ActiefNiveau) { 'sub active' } else { 'sub' }
        [void]$sb.AppendLine("  <a href=""$($Deel[0]).html#$($Deel[1])"" class=""$subcls"">$($Nav[$L][$N])</a>")
        continue
      }
      $cls = if ($N -eq $Active) { ' class="active"' } else { '' }
      $ico = if ($NavIcon.ContainsKey($N)) { "<img src=""../img/$($NavIcon[$N]).png"" class=""ico"" alt="""">" } else { '' }
      [void]$sb.AppendLine("  <a href=""$N.html""$cls>$ico$($Nav[$L][$N])</a>")
    }
    $LangLinks = ($Langs | ForEach-Object {
      $c = if ($_ -eq $L) { ' class="cur"' } else { '' }
      # bestaat de pagina niet in die taal (bv. een les), dan naar het leerpad
      $T = if (Test-Path (Join-Path $Src "$_/$P.html")) { $P } else { 'leerpad' }
      "<a href=""../$_/$T.html""$c>$($LangLabel[$_])</a>"
    }) -join ''

    $Html = @"
<!DOCTYPE html>
<html lang="$L">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$Title - Logic</title>
<link rel="stylesheet" href="../help.css">
</head>
<body>
<div class="layout">
<nav>
  <div class="brand"><img src="../img/logo.png" class="logo" alt="">Logic</div>
  <div class="langs">$LangLinks</div>
  <div class="zoek"><input type="search" id="zoekvak" placeholder="$($ZoekTekst[$L][0])" aria-label="$($ZoekTekst[$L][0])" autocomplete="off"><div id="zoekuit" data-geen="$($ZoekTekst[$L][1])"></div></div>
$($sb.ToString().TrimEnd())
</nav>
<main>
$($Body.TrimEnd())
</main>
</div>
<script src="zoekindex.js"></script>
<script src="../zoek.js"></script>
</body>
</html>
"@
    [IO.File]::WriteAllText((Join-Path $Out "$L/$P.html"), $Html.Replace("`r`n", "`n"), $Utf8)
    $Count++
  }
  $Json = ConvertTo-Json -InputObject @($Zoek) -Compress -Depth 3
  [IO.File]::WriteAllText((Join-Path $Out "$L/zoekindex.js"), "var ZOEKINDEX = $Json;`n", $Utf8)
}

# Startpagina zonder taal: doorsturen naar het Nederlands
$Redirect = @"
<!DOCTYPE html>
<html><head><meta charset="utf-8"><meta http-equiv="refresh" content="0; url=nl/index.html">
<title>Logic - Help</title></head>
<body><a href="nl/index.html">Help</a></body></html>
"@
[IO.File]::WriteAllText((Join-Path $Out 'index.html'), $Redirect.Replace("`r`n", "`n"), $Utf8)

Write-Host "Help klaar: $Count pagina's in $Out"
