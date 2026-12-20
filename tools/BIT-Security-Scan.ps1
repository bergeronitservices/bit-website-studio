# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Security Scan - Microsoft Defender, no third-party scareware
$ErrorActionPreference='Continue'
Write-Host 'Updating Defender signatures...' -ForegroundColor Cyan
Update-MpSignature
Write-Host 'Running Defender full scan. This can take a while on a hard drive.' -ForegroundColor Yellow
Start-MpScan -ScanType FullScan
Write-Host ''
Write-Host 'Threats found:' -ForegroundColor Cyan
Get-MpThreatDetection | Format-List ThreatID,InitialDetectionTime,LastThreatStatusChangeTime,ActionSuccess
Write-Host 'Defender status:' -ForegroundColor Cyan
Get-MpComputerStatus | Select-Object AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated,FullScanEndTime,QuickScanEndTime
Write-Host 'Running Windows Malicious Software Removal Tool...' -ForegroundColor Yellow
Start-Process mrt.exe -ArgumentList '/F:Y' -Wait
Write-Host 'Security scan finished. Photo any threats before removing client files.' -ForegroundColor Green
pause
