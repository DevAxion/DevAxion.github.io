# Apps - everyday programs - pick apps and install them with winget
# Run:  irm devaxion.github.io/apps.ps1 | iex
# Source: https://github.com/DevAxion/DevAxion.github.io (MIT License)

function Start-AppPicker {
    $Title = 'Apps - everyday programs'
    $Url = 'devaxion.github.io/apps.ps1'

    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "`n  $Title needs administrator rights. Click Yes on the Windows prompt..." -ForegroundColor Yellow
        $exe = (Get-Process -Id $PID).Path
        if ($PSCommandPath) { $arg = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" }
        else { $arg = "-NoProfile -ExecutionPolicy Bypass -Command `"[Net.ServicePointManager]::SecurityProtocol='Tls12'; irm $Url | iex`"" }
        try { Start-Process $exe -Verb RunAs -ArgumentList $arg } catch { Write-Host '  Cancelled.' -ForegroundColor Red }
        return
    }

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "`n  winget was not found. Install 'App Installer' from Microsoft Store, then run this again." -ForegroundColor Red
        Read-Host '  Press Enter' | Out-Null; return
    }

    # Group, name, winget id, short note
    $Apps = @(
        @('Browsers', 'Google Chrome', 'Google.Chrome', 'most used browser'),
        @('Browsers', 'Mozilla Firefox', 'Mozilla.Firefox', 'private, open source'),
        @('Browsers', 'Brave', 'Brave.Brave', 'blocks ads by itself'),
        @('Media', 'VLC', 'VideoLAN.VLC', 'plays any video or audio'),
        @('Media', 'Spotify', 'Spotify.Spotify', 'music'),
        @('Files and documents', '7-Zip', '7zip.7zip', 'zip, rar, 7z archives'),
        @('Files and documents', 'SumatraPDF', 'SumatraPDF.SumatraPDF', 'small, fast PDF reader'),
        @('Files and documents', 'Adobe Acrobat Reader', 'Adobe.Acrobat.Reader.64-bit', 'PDF forms and signatures'),
        @('Files and documents', 'LibreOffice', 'TheDocumentFoundation.LibreOffice', 'free Word / Excel alternative'),
        @('Files and documents', 'Notepad++', 'Notepad++.Notepad++', 'better Notepad'),
        @('Tools', 'Greenshot', 'Greenshot.Greenshot', 'screenshots with arrows and text'),
        @('Tools', 'Bitwarden', 'Bitwarden.Bitwarden', 'password manager'),
        @('Chat and meetings', 'Telegram', 'Telegram.TelegramDesktop', 'messenger'),
        @('Chat and meetings', 'Zoom', 'Zoom.Zoom', 'video meetings'),
        @('Chat and meetings', 'Microsoft Teams', 'Microsoft.Teams', 'work chat and meetings'),
        @('Chat and meetings', 'Discord', 'Discord.Discord', 'voice and chat'),
        @('Remote help', 'AnyDesk', 'AnyDesk.AnyDesk', 'let IT connect to this PC'),
        @('Remote help', 'TeamViewer', 'TeamViewer.TeamViewer', 'let IT connect to this PC')
    ) | ForEach-Object { [pscustomobject]@{ Group = $_[0]; Name = $_[1]; Id = $_[2]; Note = $_[3]; On = $false; Have = $false } }

    function Update-Installed {
        Write-Host '  Checking what is already installed...' -ForegroundColor DarkGray
        $list = (winget list --accept-source-agreements --disable-interactivity 2>$null | Out-String)
        foreach ($a in $Apps) { $a.Have = $list -match ('(?m)\s' + [regex]::Escape($a.Id) + '\s') }
    }

    function Show-Menu {
        Clear-Host
        Write-Host ''
        Write-Host "  $Title" -ForegroundColor Cyan
        Write-Host ('  ' + ('-' * 60)) -ForegroundColor DarkGray
        $g = ''
        for ($i = 0; $i -lt $Apps.Count; $i++) {
            $a = $Apps[$i]
            if ($a.Group -ne $g) { $g = $a.Group; Write-Host ''; Write-Host "  $g" -ForegroundColor Yellow }
            $box = if ($a.On) { '[x]' } else { '[ ]' }
            $col = if ($a.On) { 'Green' } else { 'Gray' }
            $tag = if ($a.Have) { ' (installed)' } else { '' }
            Write-Host ('  {0,3}  {1}  {2,-24} ' -f ($i + 1), $box, $a.Name) -NoNewline -ForegroundColor $col
            Write-Host "$($a.Note)$tag" -ForegroundColor DarkGray
        }
        Write-Host ''
        Write-Host '  Numbers select / unselect (e.g. 1 4 7)   A all   N none' -ForegroundColor DarkGray
        Write-Host '  I install selected   Q quit' -ForegroundColor DarkGray
        Write-Host ''
    }

    function Invoke-Install {
        $sel = @($Apps | Where-Object On)
        if (-not $sel) { Read-Host '  Nothing selected. Press Enter' | Out-Null; return }
        Write-Host ''
        $sel | ForEach-Object { Write-Host "    $($_.Name)" }
        $ok = Read-Host "`n  Install these $($sel.Count) app(s)? (Y/N)"
        if ($ok -notmatch '^[Yy]') { return }
        $good = 0; $bad = @(); $n = 0
        foreach ($a in $sel) {
            $n++
            Write-Host ''
            Write-Host "  [$n/$($sel.Count)] $($a.Name)" -ForegroundColor Cyan
            if ($a.Have) { Write-Host '      already installed, skipped' -ForegroundColor DarkGray; $good++; $a.On = $false; continue }
            winget install --id $a.Id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
            if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) { $good++; $a.Have = $true; $a.On = $false }
            else { $bad += $a.Name; Write-Host "      failed (code $LASTEXITCODE)" -ForegroundColor Yellow }
        }
        Write-Host ''
        Write-Host "  Done: $good ok, $($bad.Count) failed." -ForegroundColor Green
        if ($bad) { Write-Host "  Failed: $($bad -join ', '). Try again later or install by hand." -ForegroundColor Yellow }
        Read-Host '  Press Enter' | Out-Null
    }

    Update-Installed
    while ($true) {
        Show-Menu
        $k = (Read-Host '  Choose').Trim().ToUpper()
        if ($k -match '^[\d\s,]+$') {
            foreach ($x in ($k -split '[\s,]+' | Where-Object { $_ })) { $i = [int]$x - 1; if ($i -ge 0 -and $i -lt $Apps.Count) { $Apps[$i].On = -not $Apps[$i].On } }
            continue
        }
        switch ($k) {
            'A' { $Apps | Where-Object { -not $_.Have } | ForEach-Object { $_.On = $true } }
            'N' { $Apps | ForEach-Object { $_.On = $false } }
            'I' { Invoke-Install }
            'Q' { return }
        }
    }
}
Start-AppPicker
