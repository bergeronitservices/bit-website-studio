# BIT Clone Drive - QA: uses Hasleo Disk Clone free official download page, no winget flags
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit }
Get-Disk | Format-Table Number,FriendlyName,Size,BusType,HealthStatus
Write-Host "Plug SSD in USB SATA adapter. Check health first. Clone only if used space fits 256GB."
Start-Process "https://www.easyuefi.com/disk-clone/disk-clone-home.html"
Pause
