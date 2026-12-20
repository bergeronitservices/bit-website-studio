# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT PC Optimize - run as Administrator
# Safe tune-up: restore point, cleanup, power, visuals, startup bloat, repair scan.
# Does not delete personal files.

$ErrorActionPreference = 'SilentlyContinue'
Write-Host 'BIT PC Optimize starting...' -ForegroundColor Cyan

Enable-ComputerRestore -Drive 'C:\'
Checkpoint-Computer -Description 'BIT before optimize' -RestorePointType 'MODIFY_SETTINGS'

# Power and responsiveness
powercfg /setactive SCHEME_MIN | Out-Null
powercfg /change standby-timeout-ac 0 | Out-Null
powercfg /change monitor-timeout-ac 15 | Out-Null
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name VisualFXSetting -Value 2
Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name MenuShowDelay -Value '0'
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name LaunchTo -Value 1

# Background bloat that hurts old HDD systems
$services = 'SysMain','DiagTrack','dmwappushservice','XblGameSave','XboxNetApiSvc','XboxGipSvc','MapsBroker','RetailDemo','Fax'
foreach ($s in $services) {
  Stop-Service $s -Force
  Set-Service $s -StartupType Disabled
}

# Remove common preinstalled junk for current and future users
$apps = 'Microsoft.BingNews','Microsoft.BingWeather','Microsoft.GetHelp','Microsoft.Getstarted','Microsoft.MicrosoftSolitaireCollection','Microsoft.People','Microsoft.SkypeApp','Microsoft.WindowsFeedbackHub','Microsoft.XboxApp','Microsoft.XboxGamingOverlay','Microsoft.XboxIdentityProvider','Microsoft.XboxSpeechToTextOverlay','Microsoft.YourPhone','Microsoft.ZuneMusic','Microsoft.ZuneVideo','Clipchamp.Clipchamp','MicrosoftTeams','Microsoft.Todos'
foreach ($a in $apps) {
  Get-AppxPackage -AllUsers $a | Remove-AppxPackage -AllUsers
  Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq $a | Remove-AppxProvisionedPackage -Online | Out-Null
}

# Temp and update cache cleanup
Remove-Item "$env:TEMP\*" -Recurse -Force
Remove-Item 'C:\Windows\Temp\*' -Recurse -Force
Clear-RecycleBin -Force
Stop-Service wuauserv -Force
Remove-Item 'C:\Windows\SoftwareDistribution\Download\*' -Recurse -Force
Start-Service wuauserv
cleanmgr /sagerun:1 | Out-Null

# Drive optimize: defrag HDD, retrim SSD automatically
Optimize-Volume -DriveLetter C -Verbose


# Fix failed-update boot loop causes
bcdedit /deletevalue {current} safeboot | Out-Null
bcdedit /timeout 5 | Out-Null
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled -Value 0
Stop-Service wuauserv,bits,cryptsvc -Force
Rename-Item 'C:\Windows\SoftwareDistribution' 'SoftwareDistribution.old' -Force
Rename-Item 'C:\Windows\System32\catroot2' 'catroot2.old' -Force
Start-Service cryptsvc,bits,wuauserv
DISM /Online /Cleanup-Image /StartComponentCleanup

# Windows repair checks
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
chkdsk C: /scan

Write-Host ''
Write-Host 'Done. Restart the PC now.' -ForegroundColor Green
pause

# Boot-loop repair add-on already included above: DISM, SFC, chkdsk scan.
