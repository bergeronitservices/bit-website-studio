# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT MEGA Backup Setup
# Client creates and owns the account. Client enters email/password and saves recovery key.
Write-Host 'Opening MEGA signup. Use client email. Client sets password.' -ForegroundColor Cyan
Start-Process 'https://mega.nz/register'
Write-Host 'After email verification, install MEGAsync and sign in as client.' -ForegroundColor Yellow
Start-Process 'https://mega.nz/desktop'
Write-Host 'Back up Desktop, Documents, Pictures. Save recovery key with client, not BIT.'
pause
