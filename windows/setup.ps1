#Requires -RunAsAdministrator

$failed = @()

function Install-App($id, $source = "winget") {
    winget install --id $id -e --source $source --accept-package-agreements --accept-source-agreements
    # The negative codes mean "already installed" and "no newer version"
    if ($LASTEXITCODE -notin 0, -1978335189, -1978335135) { $script:failed += $id }
}

# Daily
Install-App "Brave.Brave"               # Brave
Install-App "VideoLAN.VLC"              # VLC
Install-App "9NCBCSZSJRSB" "msstore"    # Spotify
Install-App "qBittorrent.qBittorrent"   # qBittorrent
Install-App "OBSProject.OBSStudio"      # OBS Studio

# System Tools
Install-App "9N8G7TSCL18R" "msstore"    # NanaZip
Install-App "voidtools.Everything"      # Everything
Install-App "XP89DCGQ3K6VLD" "msstore"  # PowerToys
Install-App "WinSCP.WinSCP"             # WinSCP

# Development
Install-App "ZedIndustries.Zed"         # Zed
Install-App "Git.Git"                   # Git
Install-App "OpenJS.NodeJS.LTS"         # Node.js LTS
Install-App "Microsoft.OpenJDK.17"      # JDK 17
Install-App "9NQ7512CXL7T" "msstore"    # Python

# Auto Update (daily at 12:00, or as soon as possible if the PC was off)
$task = @{
    TaskName = "Winget Auto Update"
    Action   = New-ScheduledTaskAction -Execute "$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe" -Argument "upgrade --all --silent --accept-package-agreements --accept-source-agreements"
    Trigger  = New-ScheduledTaskTrigger -Daily -At "12:00"
    Settings = New-ScheduledTaskSettingsSet -StartWhenAvailable
    RunLevel = "Highest"
    Force    = $true
}
Register-ScheduledTask @task | Out-Null

if ($failed) { Write-Warning "Failed to install: $($failed -join ', ')" }
