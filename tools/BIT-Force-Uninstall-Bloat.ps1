param([switch]$Auto)
# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`" $(if($Auto){'-Auto'})"; exit}
# BIT Force Uninstall Bloat - Revo-style leftover cleanup, client permission
$targets='Win Tonic','Driver Tonic','OfficeSuite','ByteFence','SSOption','Adobe Flash Player','WildTangent','GoTo Opener','Malware Crusher','Avast','AVG','McAfee','Norton','Driver Booster','Advanced SystemCare','Restoro','Reimage','TotalAV','SlimCleaner','PC Cleaner','IObit','Driver Easy','Outbyte','Systweak'
$roots='HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
$apps=Get-ItemProperty $roots | Where-Object { $n=$_.DisplayName; $n -and ($targets|Where-Object{$n -like "*$_*"}) }
$apps|Select DisplayName,Publisher,InstallLocation|Format-Table -AutoSize
if(-not $Auto -and (Read-Host 'Type FORCE to remove targets and leftovers') -ne 'FORCE'){pause;exit}
foreach($t in $targets){
 Get-Process|Where-Object{$_.Path -like "*$t*" -or $_.ProcessName -like "*$t*"}|Stop-Process -Force -EA SilentlyContinue
 Get-Service|Where-Object{$_.Name -like "*$t*" -or $_.DisplayName -like "*$t*"}|ForEach-Object{Stop-Service $_.Name -Force -EA SilentlyContinue; sc.exe delete $_.Name|Out-Null}
 Get-ScheduledTask|Where-Object{$_.TaskName -like "*$t*" -or $_.TaskPath -like "*$t*"}|Unregister-ScheduledTask -Confirm:$false -EA SilentlyContinue
 if(Get-Command winget -EA SilentlyContinue){winget uninstall --name "$t" --silent --force --disable-interactivity --accept-source-agreements}
}
foreach($app in $apps){$cmd=if($app.QuietUninstallString){$app.QuietUninstallString}else{$app.UninstallString};if($cmd){Start-Process cmd.exe -ArgumentList "/c $cmd" -Wait -EA SilentlyContinue}}
foreach($t in $targets){
 @("C:\Program Files\$t","C:\Program Files (x86)\$t","$env:ProgramData\$t","$env:LOCALAPPDATA\$t","$env:APPDATA\$t")|Remove-Item -Recurse -Force -EA SilentlyContinue
 Get-ChildItem "$env:PUBLIC\Desktop","$env:USERPROFILE\Desktop" -Filter "*$t*.lnk" -EA SilentlyContinue|Remove-Item -Force
}
Write-Host 'Force removal done. Restart, then Defender scan.' -ForegroundColor Green; if(-not $Auto){pause}
# Post-reboot Defender scan
New-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce' -Name BITPostReboot -Value 'powershell -ExecutionPolicy Bypass -Command "Update-MpSignature; Start-MpScan -ScanType QuickScan"' -Force | Out-Null

# Official Avast Clear if Avast remains
if(Get-ItemProperty $roots -EA SilentlyContinue | Where-Object DisplayName -like '*Avast*'){Invoke-WebRequest 'https://files.avast.com/iavs9x/avastclear.exe' -OutFile "$env:USERPROFILE\Desktop\avastclear.exe"; Start-Process "$env:USERPROFILE\Desktop\avastclear.exe" -Verb RunAs}
