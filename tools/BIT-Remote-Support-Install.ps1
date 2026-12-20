# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Remote Support Install - RustDesk, run as Administrator
# Install only with client permission. Save the ID and password shown at the end.
$ErrorActionPreference='Stop'
$release=Invoke-RestMethod 'https://api.github.com/repos/rustdesk/rustdesk/releases/latest'
$asset=$release.assets | Where-Object { $_.name -match 'x86_64\.exe$' } | Select-Object -First 1
$installer="$env:TEMP\$($asset.name)"
Invoke-WebRequest $asset.browser_download_url -OutFile $installer
Start-Process $installer -ArgumentList '--silent-install' -Wait
Start-Sleep 15
$exe='C:\Program Files\RustDesk\rustdesk.exe'
$password=-join ((65..90)+(97..122)+(48..57) | Get-Random -Count 16 | ForEach-Object {[char]$_})
& $exe --password $password
Start-Sleep 3
$id=& $exe --get-id
Write-Host ''
Write-Host 'BIT REMOTE SUPPORT READY' -ForegroundColor Green
Write-Host "RustDesk ID: $id"
Write-Host "Permanent password: $password"
Write-Host 'Save both in BIT client record. Client can uninstall RustDesk any time to revoke access.'
pause
