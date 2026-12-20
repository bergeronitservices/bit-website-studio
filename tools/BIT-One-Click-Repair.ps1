# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT One Click Repair - client permission required
$ErrorActionPreference='Continue'; $base='https://bergeron-it-services.pages.dev/tools'
function Run-Tool($name){$f="$env:TEMP\$name";Invoke-WebRequest "$base/$name" -OutFile $f;& powershell -ExecutionPolicy Bypass -File $f}
Write-Host 'BIT One Click Repair' -ForegroundColor Cyan
Run-Tool 'BIT-File-Backup.ps1'; Write-Host 'Verify backup opens.' -ForegroundColor Yellow; pause
Run-Tool 'BIT-Create-Restore-Point.ps1'
Run-Tool 'BIT-Bloat-Analyze-Remove.ps1'
Update-MpSignature; Start-MpScan -ScanType QuickScan; Get-MpThreatDetection
Run-Tool 'BIT-PC-Optimize.ps1'; Run-Tool 'BIT-RAM-Optimize.ps1'; Run-Tool 'BIT-Hardware-Upgrade-Scan.ps1'
cmd /c "echo Y|chkdsk C: /f /r"
if((Read-Host 'Type RESTART for chkdsk') -eq 'RESTART'){Restart-Computer -Force}
pause
