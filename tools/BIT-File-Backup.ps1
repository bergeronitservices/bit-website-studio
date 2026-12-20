# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT File Backup - run as Administrator
# Copies personal files from every Windows user profile to a chosen external drive.
# Does not delete anything.

$ErrorActionPreference='Continue'
Write-Host 'BIT File Backup' -ForegroundColor Cyan
Get-Volume | Where-Object DriveLetter | Format-Table DriveLetter,FileSystemLabel,@{n='FreeGB';e={[math]::Round($_.SizeRemaining/1GB,1)}},@{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}} -AutoSize
$letter=Read-Host 'External drive letter for backup, example E'
$letter=$letter.Trim().TrimEnd(':').ToUpper()
if (-not (Test-Path "$letter`:\")) { Write-Host 'Drive not found.' -ForegroundColor Red; pause; exit }
$stamp=Get-Date -Format 'yyyy-MM-dd-HHmm'
$dest="$letter`:\BIT-Backup-$env:COMPUTERNAME-$stamp"
New-Item -ItemType Directory -Force $dest | Out-Null
Get-ChildItem 'C:\Users' -Directory | Where-Object Name -notin @('Public','Default','Default User','All Users') | ForEach-Object {
  $src=$_.FullName
  $out=Join-Path $dest $_.Name
  Write-Host "Backing up $src" -ForegroundColor Yellow
  robocopy $src $out /E /COPY:DAT /R:1 /W:1 /XJ /XD AppData 'Local Settings' /XF *.tmp pagefile.sys hiberfil.sys /TEE /LOG+:"$dest\backup-log.txt"
}
systeminfo > "$dest\system-info.txt"
Write-Host ''
Write-Host "Backup finished: $dest" -ForegroundColor Green
Write-Host 'Verify photos and documents open before repair, reset, or drive replacement.'
pause
