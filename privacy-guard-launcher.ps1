# privacy-guard-launcher.ps1 - BaiYu_rSide starter
#
# 1. Puts the feather icon (baiyu.ico) into the app
#    data folder (%LOCALAPPDATA%\BaiYu_rSide), where
#    it stays even if this folder is moved. The copy
#    is refreshed only when the content differs
#    (SHA-256 compared).
# 2. Keeps the BaiYu_rSide shortcut in this folder
#    pointing at BaiYu_rSide.bat here, with the
#    feather icon from the data folder. It is saved
#    only when one of its values actually changed,
#    so a normal start does not rewrite it.
# 3. Starts the main script (privacy-guard.ps1 in
#    this same folder) without a console window.
#    A missing main file, a failed start, or a main
#    process that dies right away with an error is
#    written to launcher-log.txt in the data folder
#    and shown in a message box, so a silent start
#    failure cannot happen. If the windowless start
#    itself throws, a normal visible start is tried
#    instead, so the error can be seen.
# Steps 1 and 2 never block the start.

$dir = $PSScriptRoot
$dataDir = Join-Path $env:LOCALAPPDATA 'BaiYu_rSide'

function Write-LauncherLog([string]$message) {
    try {
        if (-not (Test-Path $dataDir)) { [void](New-Item -ItemType Directory -Path $dataDir -Force) }
        $line = "{0} [launcher] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $message
        Add-Content -LiteralPath (Join-Path $dataDir 'launcher-log.txt') -Value $line -Encoding UTF8
    } catch { }
}

function Show-LauncherError([string]$message) {
    Write-LauncherLog $message
    try {
        Add-Type -AssemblyName System.Windows.Forms
        [void][System.Windows.Forms.MessageBox]::Show($message, 'BaiYu_rSide')
    } catch { }
}

# --- 1+2: icon home and shortcut (best effort) ---
try {
    if (-not (Test-Path $dataDir)) { [void](New-Item -ItemType Directory -Path $dataDir -Force) }
    $iconHome = Join-Path $dataDir 'baiyu.ico'
    $iconSrc = Join-Path $dir 'baiyu.ico'
    if (Test-Path $iconSrc) {
        $needCopy = $true
        if (Test-Path $iconHome) {
            try {
                $hSrc = (Get-FileHash -LiteralPath $iconSrc -Algorithm SHA256).Hash
                $hHome = (Get-FileHash -LiteralPath $iconHome -Algorithm SHA256).Hash
                $needCopy = ($hSrc -ne $hHome)
            } catch { $needCopy = $true }
        }
        if ($needCopy) { Copy-Item $iconSrc $iconHome -Force }
    }
    $bat = Join-Path $dir 'BaiYu_rSide.bat'
    $lnkPath = Join-Path $dir 'BaiYu_rSide.lnk'
    if ((Test-Path $bat) -and (Test-Path $iconHome)) {
        $shell = New-Object -ComObject WScript.Shell
        $lnk = $shell.CreateShortcut($lnkPath)
        $savedIcon = ([string]$lnk.IconLocation -split ',')[0]
        $changed = ($lnk.TargetPath -ne $bat) -or ($lnk.WorkingDirectory -ne $dir) -or ($savedIcon -ne $iconHome)
        if ($changed) {
            $lnk.TargetPath = $bat
            $lnk.WorkingDirectory = $dir
            $lnk.IconLocation = $iconHome
            $lnk.Description = 'BaiYu_rSide'
            $lnk.Save()
        }
    }
} catch { Write-LauncherLog ("shortcut/icon step failed: " + $_.Exception.Message) }

# --- 3: start the main script, windowless ---
$main = Join-Path $dir 'privacy-guard.ps1'
if (-not (Test-Path $main)) {
    Show-LauncherError "BaiYu_rSide could not start: privacy-guard.ps1 is missing from this folder. Please download the set again."
    return
}
try {
    $argParts = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $main + '"'))
    foreach ($a in $args) {
        if ($a -match '\s') { $argParts += ('"' + $a + '"') } else { $argParts += $a }
    }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = ($argParts -join ' ')
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $proc = [System.Diagnostics.Process]::Start($psi)
    if ($null -ne $proc) {
        # A main process that dies within 2 seconds
        # with an error never reached the window:
        # say so, instead of failing silently.
        if ($proc.WaitForExit(2000) -and $proc.ExitCode -ne 0) {
            Show-LauncherError ("BaiYu_rSide stopped right after starting (code " + $proc.ExitCode + "). See launcher-log.txt in the BaiYu_rSide data folder (%LOCALAPPDATA%\BaiYu_rSide), and privacy-guard-log.txt in the same folder as BaiYu_rSide.bat.")
        }
    }
} catch {
    Write-LauncherLog ("windowless start failed: " + $_.Exception.Message)
    try {
        $fallback = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', $main) + $args
        Start-Process 'powershell.exe' -ArgumentList $fallback
    } catch { Show-LauncherError ("BaiYu_rSide could not be started. See launcher-log.txt in the BaiYu_rSide data folder (%LOCALAPPDATA%\BaiYu_rSide).") }
}
