# CleanWin - turn off ads, telemetry and bloat on Windows 10 / 11
# Run (PowerShell):  irm devaxion.github.io/cleanwin.ps1 | iex
# Source and docs:   https://github.com/DevAxion/DevAxion.github.io
# Every change is saved and can be undone from the menu (R).

function Start-CleanWin {
    $ErrorActionPreference = 'Stop'
    $Url = 'devaxion.github.io/cleanwin.ps1'
    $Dir = Join-Path $env:ProgramData 'CleanWin'
    $StateFile = Join-Path $Dir 'previous-state.json'

    # ---------- Administrator ----------
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host 'CleanWin needs administrator rights. Opening an administrator window...' -ForegroundColor Yellow
        $exe = (Get-Process -Id $PID).Path
        if ($PSCommandPath) { $arg = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" }
        else { $arg = "-NoProfile -ExecutionPolicy Bypass -Command `"[Net.ServicePointManager]::SecurityProtocol='Tls12'; irm $Url | iex`"" }
        try { Start-Process -FilePath $exe -Verb RunAs -ArgumentList $arg }
        catch { Write-Host 'Cancelled. Right-click PowerShell, choose "Run as administrator" and run the command again.' -ForegroundColor Red }
        return
    }

    $build = [Environment]::OSVersion.Version.Build
    $osName = if ($build -ge 22000) { 'Windows 11' } else { 'Windows 10' }
    $isWin11 = [Environment]::OSVersion.Version.Build -ge 22000
    # Empty Start layout (no pins). From Win11Debloat by Raphire, MIT License: github.com/Raphire/Win11Debloat
    $EmptyStartBin = '4nrhSwH8TRucAIEL3m5RhU5aX0cAW7FJilySr5CE+V6aoBj7A+HZAaADAABc9u55LN8F4borYyXEGl8Q5+RZ+qERszeqUhhZXDvcjTF6rgdprauITLqPgMVMbSZbRsLN/O5uMjSLEr6nWYIwsMJkZMnZyZrhR3PugUhUKOYDqwySCY6/CPkL/Ooz/5j2R2hwWRGqc7ZsJxDFM1DWofjUiGjDUny+Y8UjowknQVaPYao0PC4bygKEbeZqCqRvSgPalSc53OFqCh2FHydzl09fChaos385QvF40EDEgSO8U9/dntAeNULwuuZBi7BkWSIOmWN1l4e+TZbtSJXwn+EINAJhRHyCSNeku21dsw+cMoLorMKnRmhJMLvE+CCdgNKIaPo/Krizva1+bMsI8bSkV/CxaCTLXodb/NuBYCsIHY1sTvbwSBRNMPvccw43RJCUKZRkBLkCVfW24ANbLfHXofHDMLxxFNUpBPSgzGHnueHknECcf6J4HCFBqzvSH1TjQ3S6J8tq2yaQ+jFNkxGRMushdXNNiTNjDFYMJNvgRL2lu63NPE+Cxy+IKC1NdKLweFdOGZr2mvKAw7t/fxmCTieUgLkegDomZbHL6anjy4SkjSCnfTBUNtxc0X3VJiha4wq/ArRrTtVnzcUcX+CI4BNTicx+X2eXugI+EHKjgaQS7fXHqQGEUMUeHMCXlgWUZ5kE3LFTjVifyVIGqYNDuqt7T9l7DWByiuRariySa7tiN1gA2ALKYlRsjsQL7xpxHnT1hi/9b+UuyC46cYQaDUcKDc4BGReJP2gDIyZfudLpgUPc7YfH9doiMcWimSylbKFtsI3Mfo0HONxet5XjzjDoziduYk2dFoFfz19uaRcOHtASKzaGdtk6RC+Tm4BbU/7PlbvHEKJZ720AxOQkzU9U8RWAHHsPUVfWzYoQc2dN8OQ/JlUAqe8+PI05ST4m3LoUpBKB+oU0H84aet5etGpIi4CthvazGencFObWJWNRzxk9BXIX2YoAdXB8b7JFwlxVdhgzZK0zkkrzSSmX9iJcNoi6Tp+RtnljzLTAv6xh8gwytIW5F2e5sVh7aiqo4sji0aE+ToqyNPV7eE9Idi2ZNeEbnJ9LX127uOl5jB280hs0caXLUrYiR15+Y31wtlD8JVeTDxDDac6v+e3C4VX+28mg9bYQ7NGYXZc7yZANC/nWTn+/hkTZUvR0gi+PUz4o/DSdKzbvVCAlqdjArcKkWW4r/WKUSLskoOKRPxdNLPVBl2S6blje4LvBzulpeHWubXWfCW4ILuOI'
    $PinDir = 'AppData\Local\Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState'
    $CDM = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    $ADV = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'

    # ---------- What can be changed ----------
    # Each step: R = registry [path, name, value], S = service, T = task [path, name], A = app package, X = scriptblock
    $Cats = @(
        [pscustomobject]@{ Name = 'Ads and suggestions'; On = $true
            Info = 'Start menu ads and recommendations, phone panel in Start, "Learn about this picture", tips, auto-installed apps'
            Steps = @(
                @('R', $CDM, 'SubscribedContent-338387Enabled', 0), @('R', $CDM, 'SubscribedContent-338388Enabled', 0),
                @('R', $CDM, 'SubscribedContent-338389Enabled', 0), @('R', $CDM, 'SubscribedContent-338393Enabled', 0),
                @('R', $CDM, 'SubscribedContent-353694Enabled', 0), @('R', $CDM, 'SubscribedContent-353696Enabled', 0),
                @('R', $CDM, 'SubscribedContent-353698Enabled', 0), @('R', $CDM, 'SubscribedContent-310093Enabled', 0),
                @('R', $CDM, 'SubscribedContent-88000326Enabled', 0), @('R', $CDM, 'SystemPaneSuggestionsEnabled', 0),
                @('R', $CDM, 'SilentInstalledAppsEnabled', 0), @('R', $CDM, 'SoftLandingEnabled', 0),
                @('R', $CDM, 'RotatingLockScreenOverlayEnabled', 0), @('R', $CDM, 'PreInstalledAppsEnabled', 0),
                @('R', $CDM, 'PreInstalledAppsEverEnabled', 0), @('R', $CDM, 'OemPreInstalledAppsEnabled', 0),
                @('R', $CDM, 'FeatureManagementEnabled', 0),
                @('R', $ADV, 'ShowSyncProviderNotifications', 0), @('R', $ADV, 'Start_IrisRecommendations', 0),
                @('R', $ADV, 'Start_AccountNotifications', 0),
                @('R', $ADV, 'Start_TrackDocs', 0),
                @('R', $ADV, 'Start_TrackProgs', 0),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'HideRecommendedSection', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer', 'HideRecommendedSection', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer', 'HideRecentlyAddedApps', 1),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'HideRecentlyAddedApps', 1),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe', 'IsEnabled', 0),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel', '{2cc5ca98-6485-489a-920e-b3e88a6ccce3}', 1),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent', 'DisableSpotlightCollectionOnDesktop', 1),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement', 'ScoobeSystemSettingEnabled', 0),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo', 'Enabled', 0),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy', 'TailoredExperiencesWithDiagnosticDataEnabled', 0),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent', 'DisableTailoredExperiencesWithDiagnosticData', 1),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent', 'DisableWindowsSpotlightWindowsWelcomeExperience', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent', 'DisableWindowsConsumerFeatures', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent', 'DisableConsumerAccountStateContent', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent', 'DisableSoftLanding', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo', 'DisabledByGroupPolicy', 1),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested', 'Enabled', 0)
            ) }
        [pscustomobject]@{ Name = 'Reset Start pins'; On = $false
            Info = 'Windows 11: removes ALL pinned Start icons (ads like WhatsApp, LinkedIn, Adobe included) for every user and new accounts. Your own pins go too. Any edition.'
            Steps = @(, @('P', 'pins')) }
        [pscustomobject]@{ Name = 'Web results in Start search'; On = $true
            Info = 'Bing results and "search highlights" in the Start menu search'
            Steps = @(
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'DisableSearchBoxSuggestions', 1),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search', 'BingSearchEnabled', 0),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings', 'IsDynamicSearchBoxEnabled', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search', 'EnableDynamicContentInWSB', 0)
            ) }
        [pscustomobject]@{ Name = 'Widgets and news'; On = $true
            Info = 'Weather and news on the taskbar, Widgets board (removes Windows Web Experience Pack)'
            Steps = @(
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh', 'AllowNewsAndInterests', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds', 'EnableFeeds', 0),
                @('R', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds', 'ShellFeedsTaskbarViewMode', 2),
                @('R', $ADV, 'TaskbarDa', 0),
                @('A', 'MicrosoftWindows.Client.WebExperience')
            ) }
        [pscustomobject]@{ Name = 'Telemetry'; On = $true
            Info = 'Diagnostic data to the minimum, tracking services and background tasks, feedback prompts'
            Steps = @(
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'DoNotShowFeedbackNotifications', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowDeviceNameInTelemetry', 0),
                @('R', 'HKCU:\Software\Microsoft\Siuf\Rules', 'NumberOfSIUFInPeriod', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat', 'DisableInventory', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows', 'CEIPEnable', 0),
                @('S', 'DiagTrack'), @('S', 'dmwappushservice'), @('S', 'RetailDemo'), @('S', 'MapsBroker'),
                @('T', '\Microsoft\Windows\Customer Experience Improvement Program\', 'Consolidator'),
                @('T', '\Microsoft\Windows\Customer Experience Improvement Program\', 'UsbCeip'),
                @('T', '\Microsoft\Windows\Application Experience\', 'Microsoft Compatibility Appraiser'),
                @('T', '\Microsoft\Windows\Application Experience\', 'ProgramDataUpdater'),
                @('T', '\Microsoft\Windows\Application Experience\', 'MareBackup'),
                @('T', '\Microsoft\Windows\Autochk\', 'Proxy'),
                @('T', '\Microsoft\Windows\Feedback\Siuf\', 'DmClient'),
                @('T', '\Microsoft\Windows\Feedback\Siuf\', 'DmClientOnScenarioDownload'),
                @('T', '\Microsoft\Windows\Maps\', 'MapsUpdateTask')
            ) }
        [pscustomobject]@{ Name = 'Activity history and Recall'; On = $true
            Info = 'Timeline of what you did, Recall screenshots (Windows 11)'
            Steps = @(
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'EnableActivityFeed', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'PublishUserActivities', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'UploadUserActivities', 0),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI', 'DisableAIDataAnalysis', 1),
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI', 'DisableAIDataAnalysis', 1)
            ) }
        [pscustomobject]@{ Name = 'Copilot'; On = $true
            Info = 'Turns off Copilot and removes the app (reinstall later from Microsoft Store)'
            Steps = @(
                @('R', 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot', 'TurnOffWindowsCopilot', 1),
                @('R', 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot', 'TurnOffWindowsCopilot', 1),
                @('R', $ADV, 'ShowCopilotButton', 0),
                @('A', 'Microsoft.Copilot')
            ) }
        [pscustomobject]@{ Name = 'Bloatware apps'; On = $true
            Info = 'Microsoft extras: Bing News, Solitaire, Tips, Clipchamp, Skype and more. Apps you installed yourself (WhatsApp, Spotify...) are kept.'
            Steps = @(
                'Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.BingSearch', 'Microsoft.GetHelp', 'Microsoft.Getstarted',
                'Microsoft.MicrosoftSolitaireCollection', 'Microsoft.People', 'Microsoft.WindowsFeedbackHub', 'Microsoft.WindowsMaps',
                'Microsoft.MixedReality.Portal', 'Microsoft.Microsoft3DViewer', 'Microsoft.SkypeApp', 'Microsoft.MicrosoftOfficeHub',
                'Microsoft.549981C3F5F10', 'Clipchamp.Clipchamp', 'MicrosoftCorporationII.MicrosoftFamily', 'Microsoft.ZuneVideo',
                'Microsoft.WindowsCommunicationsApps', 'Microsoft.Windows.DevHome'
            ) | ForEach-Object { , @('A', $_) }
            # Third-party apps: only the copy that Windows or the PC maker pre-loaded for new accounts is removed.
            # Apps a user has installed are never touched.
            Steps2 = @(
                '*CandyCrush*', '*Spotify*', 'Disney.37853FA22FAF4', '*TikTok*', 'Facebook.Facebook', 'Facebook.Instagram',
                '*PrimeVideo*', '*WhatsApp*', '*LinkedIn*', '*AdobeExpress*', '*CreativeCloudExpress*', '*Picsart*', '*Netflix*'
            ) | ForEach-Object { , @('V', $_) } }
        [pscustomobject]@{ Name = 'Temporary files'; On = $false
            Info = 'Deletes temp files older than 1 day (user and Windows temp). Cannot be undone, nothing important is kept there.'
            Steps = @(, @('X', 'temp')) }
    )

    foreach ($c in $Cats) { if ($c.PSObject.Properties['Steps2']) { $c.Steps = @($c.Steps) + @($c.Steps2) } }

    # ---------- Helpers ----------
    $state = [System.Collections.Generic.List[object]]::new()
    $script:provCache = $null
    function Get-Provisioned {
        if ($null -eq $script:provCache) { $script:provCache = @(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue) }
        $script:provCache
    }
    # Removing an app for all users often removes its pre-loaded copy too, so the list is read again first,
    # and an error counts only if the copy is still there.
    function Remove-Provisioned($name) {
        $script:provCache = $null
        try { Get-Provisioned | Where-Object DisplayName -Like $name | Remove-AppxProvisionedPackage -Online -ErrorAction Stop | Out-Null }
        catch {
            $script:provCache = $null
            if (Get-Provisioned | Where-Object DisplayName -Like $name) { throw }
        }
        $script:provCache = $null
    }

    function Get-RegValue($path, $name) {
        if (-not (Test-Path $path)) { return @{ Exists = $false } }
        $p = Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
        if ($null -eq $p) { return @{ Exists = $false } }
        @{ Exists = $true; Value = $p.$name }
    }

    # Windows PowerShell 5.1 returns a JSON array as one object, so the entries are unrolled here.
    # Older versions could also save earlier entries nested as { value, Count }: those are unrolled too.
    function Expand-State($node) {
        foreach ($i in $node) {
            if ($null -eq $i) { continue }
            if ($i -is [array]) { Expand-State $i }
            elseif ($i.PSObject.Properties['Kind']) { $i }
            elseif ($i.PSObject.Properties['value']) { Expand-State $i.value }
        }
    }
    function Read-State {
        if (-not (Test-Path $StateFile)) { return }
        $json = Get-Content $StateFile -Raw -Encoding UTF8 | ConvertFrom-Json
        Expand-State $json
    }
    function Save-State($entries) {
        # written to a second file first, so an interrupted save never damages the existing one
        # tried again after a short wait: antivirus can lock a new file for a moment
        $json = ConvertTo-Json -InputObject @($entries) -Depth 4
        for ($try = 1; ; $try++) {
            try {
                Set-Content -Path "$StateFile.tmp" -Value $json -Encoding UTF8
                Move-Item -Path "$StateFile.tmp" -Destination $StateFile -Force
                return
            } catch { if ($try -ge 5) { throw }; Start-Sleep -Milliseconds 200 }
        }
    }

    # Checkpoint-Computer exists only in Windows PowerShell, so it always runs there (also from PowerShell 7).
    # Returns 'ok', 'limit' (Windows made one in the last 24 hours) or the error text.
    function New-RestorePoint {
        $cmd = @'
$ProgressPreference = 'SilentlyContinue'
try {
    Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description 'CleanWin' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop -WarningAction SilentlyContinue -WarningVariable w
    if ($w) { 'limit' } else { 'ok' }
} catch { $_.Exception.Message }
'@
        $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
        $exe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        try { (& $exe -NoProfile -NonInteractive -EncodedCommand $enc | Out-String).Trim() } catch { $_.Exception.Message }
    }

    function Get-PinFiles {
        $dirs = @(Get-ChildItem "$env:SystemDrive\Users\*\$PinDir" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object FullName)
        $dirs += "$env:SystemDrive\Users\Default\$PinDir"
        $dirs | Select-Object -Unique | ForEach-Object { Join-Path $_ 'start2.bin' }
    }
    function Get-EmptyHash {
        $sha = [Security.Cryptography.SHA256]::Create()
        ($sha.ComputeHash([Convert]::FromBase64String($EmptyStartBin)) | ForEach-Object { $_.ToString('X2') }) -join ''
    }

    function Get-Plan($cat) {
        # returns only the steps that would actually change something
        foreach ($s in $cat.Steps) {
            switch ($s[0]) {
                'R' {  
                      $c = Get-RegValue $s[1] $s[2]; if (-not $c.Exists -or "$($c.Value)" -ne "$($s[3])") { , $s } }
                'S' { $w = Get-CimInstance Win32_Service -Filter "Name='$($s[1])'" -ErrorAction SilentlyContinue
                      if ($w -and $w.StartMode -ne 'Disabled') { , $s } }
                'T' { $t = Get-ScheduledTask -TaskPath $s[1] -TaskName $s[2] -ErrorAction SilentlyContinue
                      if ($t -and $t.State -ne 'Disabled') { , $s } }
                'A' { if ((Get-AppxPackage -AllUsers -Name $s[1] -ErrorAction SilentlyContinue) -or
                          (Get-Provisioned | Where-Object DisplayName -Like $s[1])) { , $s } }
                'V' { if (Get-Provisioned | Where-Object DisplayName -Like $s[1]) { , $s } }
                'X' { , $s }
                'P' { if ($isWin11) { $h = Get-EmptyHash; if (Get-PinFiles | Where-Object { -not (Test-Path $_) -or (Get-FileHash $_).Hash -ne $h }) { , $s } } }
            }
        }
    }

    function Invoke-Step($s) {
        switch ($s[0]) {
            'R' {
                $c = Get-RegValue $s[1] $s[2]
                if (-not (Test-Path $s[1])) { New-Item -Path $s[1] -Force | Out-Null }
                $type = if ($s.Count -gt 4) { $s[4] } else { 'DWord' }
                New-ItemProperty -Path $s[1] -Name $s[2] -Value $s[3] -PropertyType $type -Force | Out-Null
                $state.Add([pscustomobject]@{ Kind = 'reg'; Path = $s[1]; Name = $s[2]; Existed = $c.Exists; Old = $c.Value; Type = $type })
            }
            'S' {
                $w = Get-CimInstance Win32_Service -Filter "Name='$($s[1])'"
                Stop-Service -Name $s[1] -Force -ErrorAction SilentlyContinue
                Set-Service -Name $s[1] -StartupType Disabled
                $state.Add([pscustomobject]@{ Kind = 'svc'; Name = $s[1]; Old = $w.StartMode })
            }
            'T' {
                Disable-ScheduledTask -TaskPath $s[1] -TaskName $s[2] | Out-Null
                $state.Add([pscustomobject]@{ Kind = 'task'; Path = $s[1]; Name = $s[2] })
            }
            'A' {
                Get-AppxPackage -AllUsers -Name $s[1] -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction Stop
                Remove-Provisioned $s[1]
            }
            'V' {
                Remove-Provisioned $s[1]
            }
            'P' {
                $bytes = [Convert]::FromBase64String($EmptyStartBin); $files = @()
                try {
                    foreach ($f in Get-PinFiles) {
                        $bak = "$f.cleanwin-bak"
                        if ((Test-Path $f) -and -not (Test-Path $bak)) { Copy-Item $f $bak -Force }
                        New-Item -ItemType Directory -Path (Split-Path $f) -Force | Out-Null
                        $files += $f; [IO.File]::WriteAllBytes($f, $bytes)
                    }
                } finally {
                    # also when one profile fails: the others are already changed and must stay undoable
                    if ($files) { $state.Add([pscustomobject]@{ Kind = 'pins'; Name = 'start2.bin'; Files = $files }) }
                }
                $pol = 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start'
                Remove-ItemProperty $pol -Name ConfigureStartPins, ConfigureStartPins_ProviderSet -ErrorAction SilentlyContinue
                Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue
            }
            'X' {
                $limit = (Get-Date).AddDays(-1); $freed = 0
                foreach ($d in @($env:TEMP, (Join-Path $env:SystemRoot 'Temp'))) {
                    Get-ChildItem -Path $d -Recurse -Force -File -ErrorAction SilentlyContinue | Where-Object LastWriteTime -LT $limit |
                        ForEach-Object { try { $len = $_.Length; Remove-Item $_.FullName -Force -ErrorAction Stop; $freed += $len } catch {} }
                }
                Write-Host ("      freed {0:N0} MB" -f ($freed / 1MB)) -ForegroundColor DarkGray
            }
        }
    }

    function Get-StepText($s) {
        switch ($s[0]) {
            'R' { $v = "$($s[3])"; if ($v.Length -gt 60) { $v = $v.Substring(0, 57) + '...' }; "registry  $($s[1])\$($s[2]) = $v" }
            'S' { "service   $($s[1]) -> disabled" }
            'T' { "task      $($s[1])$($s[2]) -> disabled" }
            'A' { $n = @(Get-AppxPackage -AllUsers -Name $s[1] -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name -Unique)
                  if ($n) { "remove    $($n -join ', ')" } else { "remove    $($s[1])" } }
            'V' { $n = @(Get-Provisioned | Where-Object DisplayName -Like $s[1] | Select-Object -ExpandProperty DisplayName -Unique)
                  "unload    $($n -join ', ') (pre-loaded copy for new accounts; installed apps are kept)" }
            'P' { "replace   Start pins with an empty layout ($(@(Get-PinFiles).Count) profile(s), backup kept)" }
            'X' { 'delete    temp files older than 1 day' }
        }
    }

    function Restart-Explorer {
        Write-Host '   Restarting Explorer (the taskbar will blink)...' -ForegroundColor DarkGray
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
        if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    }

    function Show-Header {
        Clear-Host
        Write-Host ''
        Write-Host '   CleanWin' -ForegroundColor Cyan -NoNewline
        Write-Host "   $osName (build $build)" -ForegroundColor DarkGray
        Write-Host '   Turn off ads, telemetry and bloat. Everything except removed apps and temp files can be undone.' -ForegroundColor DarkGray
        Write-Host ''
    }

    function Show-Menu {
        Show-Header
        for ($i = 0; $i -lt $Cats.Count; $i++) {
            $c = $Cats[$i]
            $box = if ($c.On) { '[x]' } else { '[ ]' }
            Write-Host ("   {0}  {1}  " -f ($i + 1), $box) -NoNewline -ForegroundColor $(if ($c.On) { 'Green' } else { 'DarkGray' })
            Write-Host $c.Name -ForegroundColor White
            Write-Host ("            {0}" -f $c.Info) -ForegroundColor DarkGray
        }
        Write-Host ''
        Write-Host '   1-9 select / unselect    A all    N none' -ForegroundColor Yellow
        Write-Host '   P  preview    C  CLEAN    R  restore previous state    Q  quit' -ForegroundColor Yellow
        if (Test-Path $StateFile) { Write-Host '   CleanWin was already applied here. C adds only what is still missing, R undoes everything.' -ForegroundColor DarkYellow }
        Write-Host ''
    }

    function Invoke-Preview {
        Show-Header
        $total = 0
        foreach ($c in $Cats | Where-Object On) {
            $plan = @(Get-Plan $c)
            Write-Host ("   {0}: {1} change(s)" -f $c.Name, $plan.Count) -ForegroundColor White
            foreach ($s in $plan) { Write-Host ("      {0}" -f (Get-StepText $s)) -ForegroundColor DarkGray }
            $total += $plan.Count
        }
        Write-Host ''
        Write-Host "   Total: $total change(s). Nothing was changed." -ForegroundColor Green
        Read-Host '   Press Enter to go back' | Out-Null
    }

    function Invoke-Clean {
        $sel = @($Cats | Where-Object On)
        if (-not $sel) { Read-Host '   Nothing selected. Press Enter' | Out-Null; return }
        $ok = Read-Host '   Apply the selected items? (Y/N)'
        if ($ok -notmatch '^[Yy]') { return }
        Show-Header
        New-Item -ItemType Directory -Path $Dir -Force | Out-Null
        try { $saved = @(Read-State) }
        catch { Read-Host "   The undo file $StateFile is damaged. Move or rename it, then clean again. Nothing was changed. Press Enter" | Out-Null; return }
        Write-Host '   Creating a restore point...' -ForegroundColor DarkGray
        $rp = New-RestorePoint
        if ($rp -eq 'limit') { Write-Host '   Restore point skipped: Windows already made one in the last 24 hours.' -ForegroundColor DarkYellow }
        elseif ($rp -ne 'ok') { Write-Host "   Restore point was not created: $rp" -ForegroundColor DarkYellow }
        $done = 0; $failed = 0; $skipped = 0; $noUndo = $null
        :clean foreach ($c in $sel) {
            Write-Host "   $($c.Name)" -ForegroundColor White
            foreach ($s in @(Get-Plan $c)) {
                try { Invoke-Step $s; $done++; Write-Host ("      ok    {0}" -f (Get-StepText $s)) -ForegroundColor DarkGray }
                catch {
                    if ($_.Exception -is [UnauthorizedAccessException] -or $_.Exception.Message -match 'unauthorized') {
                        $skipped++; Write-Host ("      skip  {0} (protected by Windows)" -f (Get-StepText $s)) -ForegroundColor DarkGray
                    } else { $failed++; Write-Host ("      fail  {0}: {1}" -f (Get-StepText $s), $_.Exception.Message) -ForegroundColor Yellow }
                }
                # saved after every change, so R still works if the window is closed halfway
                if ($state.Count) {
                    try { $saved += $state.ToArray(); $state.Clear(); Save-State $saved }
                    catch { $noUndo = $_.Exception.Message; break clean }
                }
            }
        }
        Restart-Explorer
        Write-Host ''
        if ($noUndo) { Write-Host "   Stopped: undo data could not be saved, so the last change above cannot be undone with R. $noUndo" -ForegroundColor Red }
        Write-Host "   Done: $done change(s), $skipped skipped (protected by Windows), $failed failed. Restart needed to finish." -ForegroundColor Green
        $r = Read-Host '   Press Enter to RESTART now (N = later)'
        if ($r -notmatch '^[Nn]') { Restart-Computer -Force }
    }

    function Invoke-Restore {
        if (-not (Test-Path $StateFile)) { Read-Host '   Nothing to restore. Press Enter' | Out-Null; return }
        $ok = Read-Host '   Put all changed settings back? (Y/N)'
        if ($ok -notmatch '^[Yy]') { return }
        Show-Header
        $items = @(Read-State)
        if (-not $items.Count) { Read-Host "   No saved settings could be read from $StateFile. Nothing was changed. Press Enter" | Out-Null; return }
        [array]::Reverse($items)
        $failed = @()
        foreach ($i in $items) {
            try {
                switch ($i.Kind) {
                    'reg' { $t = if ($i.Type) { $i.Type } else { 'DWord' }
                            if ($i.Existed) { New-ItemProperty -Path $i.Path -Name $i.Name -Value $i.Old -PropertyType $t -Force | Out-Null }
                            else { Remove-ItemProperty -Path $i.Path -Name $i.Name -ErrorAction SilentlyContinue } }
                    'svc' { $m = @{ Auto = 'Automatic'; Manual = 'Manual'; Disabled = 'Disabled' }[$i.Old]; if ($m) { Set-Service -Name $i.Name -StartupType $m } }
                    'pins' { foreach ($f in $i.Files) { if (Test-Path "$f.cleanwin-bak") { Copy-Item "$f.cleanwin-bak" $f -Force; Remove-Item "$f.cleanwin-bak" -Force } else { Remove-Item $f -Force -ErrorAction SilentlyContinue } }
                             Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue }
                    'task' { Enable-ScheduledTask -TaskPath $i.Path -TaskName $i.Name | Out-Null }
                }
                Write-Host "      restored  $($i.Kind) $($i.Name)" -ForegroundColor DarkGray
            } catch { $failed += $i; Write-Host "      fail      $($i.Kind) $($i.Name): $($_.Exception.Message)" -ForegroundColor Yellow }
        }
        Restart-Explorer
        Rename-Item $StateFile ("restored-{0:yyyyMMdd-HHmmss}.json" -f (Get-Date))
        Write-Host ''
        if ($failed.Count) {
            # keep what is still not restored, in the original order, so R can be run again
            [array]::Reverse($failed)
            Save-State $failed
            Write-Host "   $($failed.Count) of $($items.Count) setting(s) could not be restored. They are still saved: restart and press R again." -ForegroundColor Yellow
        }
        Write-Host "   Restored $($items.Count - $failed.Count) setting(s). Removed apps (and Copilot) can be reinstalled from Microsoft Store. Restart needed." -ForegroundColor Green
        $r = Read-Host '   Press Enter to RESTART now (N = later)'
        if ($r -notmatch '^[Nn]') { Restart-Computer -Force }
    }

    # ---------- Main loop ----------
    while ($true) {
        Show-Menu
        $k = (Read-Host '   Choose').Trim().ToUpper()
        if ($k -match '^[1-9]$' -and [int]$k -le $Cats.Count) { $Cats[[int]$k - 1].On = -not $Cats[[int]$k - 1].On; continue }
        switch ($k) {
            'A' { $Cats | ForEach-Object { $_.On = $true } }
            'N' { $Cats | ForEach-Object { $_.On = $false } }
            'P' { Invoke-Preview }
            'C' { Invoke-Clean }
            'R' { Invoke-Restore }
            'Q' { Clear-Host; return }
        }
    }
}

Start-CleanWin
