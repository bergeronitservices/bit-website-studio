# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# ONLYOFFICE looks closest to Microsoft Office, free, no sign-in
winget install --id ONLYOFFICE.DesktopEditors --exact --silent --accept-package-agreements --accept-source-agreements
pause
