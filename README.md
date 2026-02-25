
Run this on powershell to clone this repo and create a scheduled task to run the server on every boot.

```shell
# Define script path
$rootDir = "C:\ROOT"
$scriptPath = "C:\ROOT\wol_listener\wol_listener.ps1"

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as an Administrator."
    exit 1
}


# Create directory if it does not exist
if (-NOT (Test-Path -Path $rootDir)) {
    New-Item -ItemType Directory -Path $rootDir | Out-Null
}

Set-Location $rootDir
git -b main --depth 1 https://github.com/unai-ndz/wol_listener


$trigger = New-ScheduledTaskTrigger -AtStartup

# Create task action (runs script hidden)
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -File `"$scriptPath`" -domain `"$domain`" -token `"$token`""

# Register the task
Register-ScheduledTask -TaskName "wol_listener" -Trigger $trigger -Action $action -RunLevel Highest -User "NT AUTHORITY\SYSTEM"
```