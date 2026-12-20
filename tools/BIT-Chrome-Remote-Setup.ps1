# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Chrome Remote Desktop Setup - client permission required
Write-Host 'Downloading Google Chrome Remote Desktop host...' -ForegroundColor Cyan
$msi="$env:TEMP\chromeremotedesktophost.msi"
Invoke-WebRequest 'https://dl.google.com/edgedl/chrome-remote-desktop/chromeremotedesktophost.msi' -OutFile $msi
Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /quiet /norestart" -Wait
Write-Host 'Opening setup. Sign in, name this PC, set PIN with client permission.' -ForegroundColor Yellow
Start-Process 'https://remotedesktop.google.com/access'
pause
