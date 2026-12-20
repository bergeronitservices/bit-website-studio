# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# ONLYOFFICE direct download, winget source bypass
$exe="$env:TEMP\ONLYOFFICE-DesktopEditors.exe"
Invoke-WebRequest 'https://download.onlyoffice.com/install/desktop/editors/windows/onlyoffice-desktopeditors.exe' -OutFile $exe
Start-Process $exe -ArgumentList '/S' -Wait
pause
