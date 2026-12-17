<#
Resonant: collect Windows install diagnostics (read-only).

WHAT THIS SCRIPT COLLECTS (and nothing else), into ONE zip file on your Desktop:
  1. Windows version, edition, 64-bit or not, RAM, free disk space, Smart App Control state.
  2. Whether Resonant is installed (Apps list entry: name, version, folder) and whether the key files exist
     (Resonant.exe, libmpv-2.dll, the Vulkan loader vulkan-1.dll).
  3. The last 300 lines of the installer log %TEMP%\resonant-install.log (if you made one).
  4. The last 400 lines of Resonant's own log (desktop.log) and the full self-check.txt (if they exist).
  5. Windows Event Viewer "Application" errors from the last 14 days that mention Resonant, libmpv or Windows Installer.
  6. Antivirus (Microsoft Defender) detections that mention Resonant, if Windows lets this script read them.

WHAT IT NEVER TOUCHES: your music library, settings, the registry settings of Resonant, Windows Credential
Manager (sign-in tokens and passwords), the Data and Cache folders, browser data. Nothing is changed, installed,
deleted or sent anywhere: the script only reads, and writes the one zip. Your Windows user name is replaced by
<user> in the text files, and lines that look like passwords, tokens or cookies are blanked out as an extra
precaution. Read the zip yourself before you send it if you like (it is a normal zip of plain text files).

HOW TO RUN (no administrator needed):
  Right-click the Start button > Terminal (or Windows PowerShell), then:
    powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\Downloads\collect-diagnostics.ps1"
  If Windows says the file is blocked, first run:  Unblock-File "$HOME\Downloads\collect-diagnostics.ps1"
Result: Resonant-diagnostics-<date-time>.zip on your Desktop.
#>

$ErrorActionPreference = 'Continue'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$staging = Join-Path $env:TEMP "resonant-diag-$stamp"
New-Item -ItemType Directory -Path $staging -Force | Out-Null

$desktop = [Environment]::GetFolderPath('Desktop')
if ([string]::IsNullOrWhiteSpace($desktop) -or -not (Test-Path -LiteralPath $desktop)) {
    $desktop = Join-Path $env:USERPROFILE 'Desktop'
}
$zipPath = Join-Path $desktop "Resonant-diagnostics-$stamp.zip"

# Lines that look like secrets are blanked; the user name is hidden. Applied to every text we copy.
$secretPattern = '(?i)(password|passwd|secret|token|authorization|cookie|sp_dc|sapisid|api[_-]?key|access[_-]?key|refresh[_-]?token)(["'']?\s*[:=]\s*["'']?)\S+'
$bearerPattern = '(?i)(bearer|basic)\s+\S+'
$longTokenPattern = '[A-Za-z0-9_\-+/=]{40,}'

function Protect-Text([string[]]$lines) {
    foreach ($line in $lines) {
        if ($null -eq $line) { continue }
        $safe = $line
        if ($env:USERNAME -and $env:USERNAME.Length -ge 3) {
            $safe = [regex]::Replace($safe, [regex]::Escape($env:USERNAME), '<user>', 'IgnoreCase')
        }
        $safe = [regex]::Replace($safe, $secretPattern, '$1$2[removed]')
        $safe = [regex]::Replace($safe, $bearerPattern, '$1 [removed]')
        $safe = [regex]::Replace($safe, $longTokenPattern, '[long-value-removed]')
        $safe
    }
}

function Save-Section([string]$name, [scriptblock]$body) {
    $target = Join-Path $staging $name
    try {
        $out = & $body
        $text = @($out | ForEach-Object { "$_" })
        Set-Content -LiteralPath $target -Value (Protect-Text $text) -Encoding UTF8
    } catch {
        Set-Content -LiteralPath $target -Value ("Could not collect this part: " + $_.Exception.Message) -Encoding UTF8
    }
}

function Save-LogTail([string]$name, [string]$source, [int]$tail) {
    $target = Join-Path $staging $name
    if (-not (Test-Path -LiteralPath $source)) {
        Set-Content -LiteralPath $target -Value "Not found: this file does not exist on this PC." -Encoding UTF8
        return
    }
    try {
        $lines = if ($tail -gt 0) { Get-Content -LiteralPath $source -Tail $tail -ErrorAction Stop } else { Get-Content -LiteralPath $source -ErrorAction Stop }
        Set-Content -LiteralPath $target -Value (Protect-Text @($lines)) -Encoding UTF8
    } catch {
        Set-Content -LiteralPath $target -Value ("Could not read the file: " + $_.Exception.Message) -Encoding UTF8
    }
}

Write-Host 'Resonant diagnostics: collecting (read-only)...'

Save-Section '01-windows.txt' {
    $os = Get-CimInstance Win32_OperatingSystem
    $cs = Get-CimInstance Win32_ComputerSystem
    "Windows: $($os.Caption)"
    "Version: $($os.Version) (build $($os.BuildNumber))"
    "64-bit Windows: $([Environment]::Is64BitOperatingSystem)"
    "Processor architecture: $env:PROCESSOR_ARCHITECTURE (native: $env:PROCESSOR_ARCHITEW6432)"
    "RAM: $([math]::Round($cs.TotalPhysicalMemory / 1GB, 1)) GB"
    "PowerShell: $($PSVersionTable.PSVersion)"
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem | Where-Object { $null -ne $_.Free })) {
        "Drive $($drive.Name): free $([math]::Round($drive.Free / 1GB, 1)) GB"
    }
    $sac = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -Name VerifiedAndReputablePolicyState -ErrorAction SilentlyContinue
    if ($sac) { "Smart App Control state (0 off, 1 on, 2 evaluation): $($sac.VerifiedAndReputablePolicyState)" } else { 'Smart App Control state: not reported' }
    "Is the user an administrator: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))"
}

Save-Section '02-installed-app.txt' {
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $found = Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like '*Resonant*' }
    if ($found) {
        foreach ($entry in $found) {
            "Apps list entry: $($entry.DisplayName) version $($entry.DisplayVersion), publisher $($entry.Publisher), folder $($entry.InstallLocation)"
        }
    } else {
        'No "Resonant" entry in the Apps list (Windows Installer did not finish an install, or it was removed).'
    }
    $appDir = Join-Path $env:LOCALAPPDATA 'ResonantApp'
    "Install folder $appDir exists: $(Test-Path -LiteralPath $appDir)"
    foreach ($relative in @('Resonant.exe', 'app\resources\libmpv-2.dll', 'runtime\bin\java.dll')) {
        $file = Join-Path $appDir $relative
        if (Test-Path -LiteralPath $file) {
            $item = Get-Item -LiteralPath $file
            "  present: $relative ($([math]::Round($item.Length / 1MB, 1)) MB)"
        } else {
            "  MISSING: $relative"
        }
    }
    $vulkan = Join-Path $env:SystemRoot 'System32\vulkan-1.dll'
    "Vulkan loader (needed by the audio engine) present: $(Test-Path -LiteralPath $vulkan)"
    $dataDir = Join-Path $env:LOCALAPPDATA 'Resonant'
    "Data folder exists: $(Test-Path -LiteralPath $dataDir) (its contents are NOT collected, except the two log files below)"
    $logsDir = Join-Path $dataDir 'Logs'
    if (Test-Path -LiteralPath $logsDir) {
        Get-ChildItem -LiteralPath $logsDir -File | ForEach-Object { "  log file: $($_.Name), $([math]::Round($_.Length / 1KB)) KB, changed $($_.LastWriteTime)" }
    }
}

Save-LogTail '03-installer-log-tail.txt' (Join-Path $env:TEMP 'resonant-install.log') 300
Save-LogTail '04-app-desktop-log-tail.txt' (Join-Path $env:LOCALAPPDATA 'Resonant\Logs\desktop.log') 400
Save-LogTail '05-self-check.txt' (Join-Path $env:LOCALAPPDATA 'Resonant\Logs\self-check.txt') 0

Save-Section '06-event-viewer-errors.txt' {
    $since = (Get-Date).AddDays(-14)
    $events = Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = $since } -MaxEvents 3000 -ErrorAction SilentlyContinue |
        Where-Object {
            (($_.LevelDisplayName -in @('Error', 'Warning', 'Critical')) -and ($_.Message -match 'Resonant|libmpv')) -or
            ($_.ProviderName -eq 'MsiInstaller' -and $_.Message -match 'Resonant')
        } | Select-Object -First 40
    if (-not $events) { 'No matching Application events in the last 14 days.' }
    foreach ($event in $events) {
        "---- $($event.TimeCreated) | $($event.ProviderName) | id $($event.Id) | $($event.LevelDisplayName)"
        $message = "$($event.Message)"
        if ($message.Length -gt 1500) { $message = $message.Substring(0, 1500) + ' ...(cut)' }
        $message
    }
}

Save-Section '07-antivirus-detections.txt' {
    $detections = Get-MpThreatDetection -ErrorAction Stop | Where-Object { "$($_.Resources)" -match 'Resonant' }
    if (-not $detections) { 'Microsoft Defender reports no detection that mentions Resonant (or this PC uses another antivirus).' }
    foreach ($detection in $detections) {
        "$($detection.InitialDetectionTime) | threat id $($detection.ThreatID) | action success: $($detection.ActionSuccess) | $($detection.Resources -join '; ')"
    }
}

Set-Content -LiteralPath (Join-Path $staging '00-README.txt') -Encoding UTF8 -Value @(
    'Resonant diagnostics, made by collect-diagnostics.ps1 on ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'),
    'Plain text only. Your Windows user name is replaced by <user>; password-like and token-like text is removed.',
    'No library, settings, sign-ins, Credential Manager entries, caches or music files are included.'
)

try {
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $zipPath -Force
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Done. Send this one file: $zipPath"
} catch {
    Write-Host "Could not make the zip ($($_.Exception.Message)). The files are in: $staging"
}
