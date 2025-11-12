# Set script execution policy for current session
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned

# Enforce TLS 1.2 for secure connections
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 

# Install Autopilot info script silently
Install-Script -Name Get-WindowsAutoPilotInfo -Force -Confirm:$false

# Ensure working directory exists
$hwidPath = "C:\Run\HWID"
if (-not (Test-Path $hwidPath)) {
    New-Item -Path $hwidPath -ItemType Directory -Force | Out-Null
}
Set-Location -Path $hwidPath
$env:Path += ";C:\Program Files\WindowsPowerShell\Scripts"

# Install and import Microsoft Graph module silently
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Authentication)) {
    Install-Module Microsoft.Graph -Scope CurrentUser -Force -AllowClobber
}
Import-Module Microsoft.Graph.Authentication -Force
# Connect to Microsoft Graph interactively
Write-Host "Authenticating as: onboard@adapturerenewables.com" -ForegroundColor Cyan
Connect-MgGraph -Scopes "DeviceManagementServiceConfig.Read.All","Device.Read.All","DeviceManagementManagedDevices.Read.All"

# Show signed-in user info
$mgUser = Get-MgContext
Write-Host "Signed in as: $($mgUser.Account)" -ForegroundColor Green

# Ensure Autopilot script is installed
if (-not (Get-Command 'Get-WindowsAutopilotInfo' -ErrorAction SilentlyContinue)) {
    Install-Script -Name Get-WindowsAutoPilotInfo -Force -Confirm:$false
    Write-Host "Installed Get-WindowsAutopilotInfo module"
}

# Get device serial number dynamically
$serialNumber = (Get-WmiObject Win32_BIOS).SerialNumber
Write-Host "Detected Serial Number: $serialNumber" -ForegroundColor Yellow

# Run Autopilot info collection with online upload
Get-WindowsAutopilotInfo -Online
