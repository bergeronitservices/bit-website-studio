# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT RAM Optimize - safe settings only, no fake memory cleaners
$ErrorActionPreference='SilentlyContinue'
Enable-MMAgent -MemoryCompression
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name ClearPageFileAtShutdown -Value 0
# Let Windows manage pagefile, best for mixed RAM and HDD/SSD systems
$cs=Get-CimInstance Win32_ComputerSystem
if (-not $cs.AutomaticManagedPagefile) { Set-CimInstance $cs -Property @{AutomaticManagedPagefile=$true} }
# Reduce background app pressure and visual overhead
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' -Name GlobalUserDisabled -Value 1
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name VisualFXSetting -Value 2
'DiagTrack','dmwappushservice','SysMain','XblGameSave','XboxNetApiSvc' | ForEach-Object { Stop-Service $_ -Force; Set-Service $_ -StartupType Disabled }
Get-CimInstance Win32_OperatingSystem | Select-Object @{n='RAM_GB';e={[math]::Round($_.TotalVisibleMemorySize/1MB,1)}},@{n='Free_GB';e={[math]::Round($_.FreePhysicalMemory/1MB,1)}}
Write-Host 'RAM settings applied. Restart to finish.' -ForegroundColor Green
pause
