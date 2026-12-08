# AGGIORNA_PROFILI_WT.ps1
# Aggiunge o aggiorna i profili di Windows Terminal usati dai microprogetti ACCESS.
# Tocca solo i profili elencati in $defs (riconosciuti dal guid); gli altri restano uguali.
# Prima di scrivere crea un backup di settings.json e, se il file risultante non e' valido, lo ripristina.

$ErrorActionPreference = 'Stop'

$settingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (-not (Test-Path $settingsPath)) { throw "settings.json non trovato: $settingsPath" }

# Comando di avvio: cartella di lavoro = startingDirectory, poi Claude Code.
$cmdLine = '%SystemRoot%\System32\cmd.exe /k chcp 65001 >nul & set CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 & claude'

# Cartella MSYS e archivi TB (livello 2, sotto 03_ARCHIVI_TB). Allineata a struttura_repository.txt dell'08/12/2026.
$msys    = 'C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS'
$archivi = Join-Path $msys '03_ARCHIVI_TB'

# ---- TAVOLOZZA: colori predefiniti da usare in tabColor (es. tabColor = $colori.Verde) ----
$colori = @{
    Blu     = '#2F80ED'
    Arancio = '#F2994A'
    Viola   = '#9B51E0'
    Verde   = '#27AE60'
    Rosso   = '#EB5757'
    Giallo  = '#F2C94C'
    Grigio  = '#828282'
    Azzurro = '#56CCF2'
    Rosa    = '#F06292'
    Marrone = '#8D6E63'
}

# ---- PROFILI DA AGGIUNGERE / AGGIORNARE ------------------------------------
# Per aggiungerne uno: copia un blocco, cambia guid (formato {xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx}, univoco),
# name, tabTitle, tabColor (#RRGGBB) e startingDirectory.
$defs = @(
    [pscustomobject]@{
        guid              = '{5a7d1f20-3c4b-4e8a-9f10-7b2c3d4e5f01}'
        name              = 'ACCESS TB12'
        tabTitle          = 'ACCESS TB12'
        tabColor          = $colori.Blu
        startingDirectory = (Join-Path $archivi 'MSys_TB12_FILES\MDB')
    }
    [pscustomobject]@{
        guid              = '{5a7d1f21-3c4b-4e8a-9f10-7b2c3d4e5f02}'
        name              = 'ACCESS TB01'
        tabTitle          = 'ACCESS TB01'
        tabColor          = $colori.Arancio
        startingDirectory = (Join-Path $archivi 'MSys_TB01_PROGETTI\MDB')
    }
    [pscustomobject]@{
        guid              = '{5a7d1f22-3c4b-4e8a-9f10-7b2c3d4e5f03}'
        name              = 'ACCESS MSYS'
        tabTitle          = 'ACCESS MSYS'
        tabColor          = $colori.Viola
        startingDirectory = 'C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS'
    }
    [pscustomobject]@{
        guid              = '{5a7d1f23-3c4b-4e8a-9f10-7b2c3d4e5f04}'
        name              = 'ACCESS TB30'
        tabTitle          = 'ACCESS TB30'
        tabColor          = $colori.Verde
        startingDirectory = (Join-Path $archivi 'Msys_TB30_UTIL\MDB')
    }
    [pscustomobject]@{
        guid              = '{5a7d1f24-3c4b-4e8a-9f10-7b2c3d4e5f05}'
        name              = 'ACCESS TB40'
        tabTitle          = 'ACCESS TB40'
        tabColor          = $colori.Rosso
        startingDirectory = (Join-Path $archivi 'MSys_TB40_PROG\MDB')
    }
    [pscustomobject]@{
        guid              = '{5a7d1f25-3c4b-4e8a-9f10-7b2c3d4e5f06}'
        name              = 'ACCESS TB99'
        tabTitle          = 'ACCESS TB99'
        tabColor          = $colori.Azzurro
        startingDirectory = (Join-Path $archivi 'MSys_TB99_LINK\MDB')
    }
    [pscustomobject]@{
        guid              = '{5a7d1f26-3c4b-4e8a-9f10-7b2c3d4e5f07}'
        name              = 'ACCESS TB06'
        tabTitle          = 'ACCESS TB06'
        tabColor          = $colori.Rosa
        startingDirectory = (Join-Path $archivi 'MSys_TB06_MENU\MDB')
    }
)
# ----------------------------------------------------------------------------

# Controllo: ogni cartella di avvio deve esistere, altrimenti non si scrive nulla.
$mancanti = @($defs | Where-Object { -not (Test-Path -LiteralPath $_.startingDirectory -PathType Container) })
if ($mancanti.Count -gt 0) {
    $mancanti | ForEach-Object { Write-Host "CARTELLA NON TROVATA per $($_.name): $($_.startingDirectory)" }
    throw 'Profili non scritti: correggere i percorsi in $defs (vedi sopra).'
}

# Costruisce l'oggetto profilo completo per ciascun elemento di $defs.
$profilesToWrite = foreach ($d in $defs) {
    [pscustomobject]@{
        guid              = $d.guid
        name              = $d.name
        tabTitle          = $d.tabTitle
        tabColor          = $d.tabColor
        startingDirectory = $d.startingDirectory
        commandline       = $cmdLine
        hidden            = $false
        font              = [pscustomobject]@{ size = 14 }
    }
}

# Backup
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupPath = "$settingsPath.bak-$stamp"
Copy-Item -LiteralPath $settingsPath -Destination $backupPath
Write-Host "Backup creato: $backupPath"

# Lettura e modifica
$json = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
$defGuids = @($profilesToWrite | ForEach-Object { $_.guid })
$kept = @($json.profiles.list | Where-Object { $defGuids -notcontains $_.guid })
$json.profiles.list = @($kept) + @($profilesToWrite)

# Scrittura UTF-8 senza BOM
$out = $json | ConvertTo-Json -Depth 32
[System.IO.File]::WriteAllText($settingsPath, $out, (New-Object System.Text.UTF8Encoding($false)))

# Verifica: se il file non si rilegge, ripristina il backup
try {
    $null = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
    Write-Host 'settings.json aggiornato e valido.'
    foreach ($p in $profilesToWrite) { Write-Host "  profilo: $($p.name)  (tabColor $($p.tabColor))" }
    Write-Host 'Per usare un profilo: wt -p "NOME PROFILO"  (oppure dal menu + di Windows Terminal).'
}
catch {
    Copy-Item -LiteralPath $backupPath -Destination $settingsPath -Force
    throw "settings.json non valido: ripristinato il backup. Dettaglio: $($_.Exception.Message)"
}
