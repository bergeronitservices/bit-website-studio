# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Repair All - run as Administrator, client permission required
# Efficient order: backup, restore point, PUP removal, Defender quick scan, schedule chkdsk
$ErrorActionPreference='Continue'
$base='https://bergeron-it-services.pages.dev/tools'
function Run-Tool($name){ $f="$env:TEMP\$name"; Invoke-WebRequest "$base/$name" -OutFile $f; & powershell -ExecutionPolicy Bypass -File $f }
Write-Host '1 Backup to C' -ForegroundColor Cyan; Run-Tool 'BIT-File-Backup.ps1'
Write-Host 'Verify backup files open before continuing.' -ForegroundColor Yellow; pause
Write-Host '2 Restore point' -ForegroundColor Cyan; Run-Tool 'BIT-Create-Restore-Point.ps1'
Write-Host '3 Remove PUPs' -ForegroundColor Cyan; Run-Tool 'BIT-Remove-PUPs.ps1'
Write-Host '4 Defender quick scan' -ForegroundColor Cyan; Update-MpSignature; Start-MpScan -ScanType QuickScan; Get-MpThreatDetection
Write-Host '5 Schedule disk repair' -ForegroundColor Cyan; cmd /c "echo Y|chkdsk C: /f /r"
$restart=Read-Host 'Type RESTART to restart now for chkdsk'
if($restart -eq 'RESTART'){ Restart-Computer -Force }
