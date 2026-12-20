# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Remove PUPs - run as Administrator, only with client permission
# Targets scareware/PUPs and heavy duplicate antivirus. Does not delete personal files.
$ErrorActionPreference='Continue'
$targets='Win Tonic','Driver Tonic','OfficeSuite','ByteFence','SSOption','Adobe Flash Player','WildTangent','GoTo Opener','Malware Crusher','WinTonic','Avast','AVG','McAfee','Norton','PC Cleaner','Driver Booster','Advanced SystemCare','Restoro','Reimage','TotalAV','SlimCleaner'
$roots='HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
$apps=Get-ItemProperty $roots | Where-Object { $name=$_.DisplayName; $name -and ($targets | Where-Object { $name -like "*$_*" }) }
if (-not $apps) { Write-Host 'No targeted PUP or duplicate antivirus found.' -ForegroundColor Green; pause; exit }
$apps | Select-Object DisplayName,DisplayVersion,Publisher | Format-Table -AutoSize
$yes=Read-Host 'Type REMOVE to uninstall these'
if ($yes -ne 'REMOVE') { Write-Host 'Cancelled.'; pause; exit }
foreach ($app in $apps) {
  Write-Host "Removing $($app.DisplayName)" -ForegroundColor Yellow
  $cmd=if ($app.QuietUninstallString) {$app.QuietUninstallString} else {$app.UninstallString}
  if ($cmd) { Start-Process cmd.exe -ArgumentList "/c $cmd" -Wait }
}
Write-Host 'Done. Restart, then run BIT Security Scan so Defender takes over.' -ForegroundColor Green
pause
# Force-clean blocked Win Tonic uninstaller leftovers
Get-Process | Where-Object {$_.Path -like '*Win Tonic*'} | Stop-Process -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Program Files\Win Tonic','C:\Program Files (x86)\Win Tonic' -Recurse -Force -ErrorAction SilentlyContinue
Get-ScheduledTask | Where-Object {$_.TaskName -like '*Win Tonic*' -or $_.TaskPath -like '*Win Tonic*'} | Unregister-ScheduledTask -Confirm:$false -ErrorAction SilentlyContinue

# Official Avast Clear if Avast remains
if(Get-ItemProperty $roots -EA SilentlyContinue | Where-Object DisplayName -like '*Avast*'){Invoke-WebRequest 'https://files.avast.com/iavs9x/avastclear.exe' -OutFile "$env:USERPROFILE\Desktop\avastclear.exe"; Start-Process "$env:USERPROFILE\Desktop\avastclear.exe" -Verb RunAs}
