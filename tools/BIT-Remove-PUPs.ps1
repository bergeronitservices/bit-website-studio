# BIT Remove PUPs - run as Administrator, only with client permission
# Targets scareware/PUPs and heavy duplicate antivirus. Does not delete personal files.
$ErrorActionPreference='Continue'
$targets='Win Tonic','WinTonic','Avast','AVG','McAfee','Norton','PC Cleaner','Driver Booster','Advanced SystemCare','Restoro','Reimage','TotalAV','SlimCleaner'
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
