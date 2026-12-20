# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Bloat Analyze and Remove - run as Administrator, client permission
$targets='Win Tonic','Driver Tonic','OfficeSuite','ByteFence','SSOption','Adobe Flash Player','WildTangent','GoTo Opener','Malware Crusher','Avast','AVG','McAfee','Norton','Driver Booster','Advanced SystemCare','Restoro','Reimage','TotalAV','SlimCleaner','PC Cleaner','CCleaner','IObit','Driver Easy','Outbyte','Systweak'
$roots='HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
$apps=Get-ItemProperty $roots | Where-Object DisplayName | Sort-Object DisplayName
Write-Host 'Installed apps:' -ForegroundColor Cyan; $apps | Select-Object DisplayName,DisplayVersion,Publisher | Format-Table -AutoSize
Write-Host 'Startup apps:' -ForegroundColor Cyan; Get-CimInstance Win32_StartupCommand | Select-Object Name,Command | Format-Table -AutoSize
$bad=$apps | Where-Object { $n=$_.DisplayName; $targets | Where-Object {$n -like "*$_*"} }
Write-Host 'Bloat/PUP targets:' -ForegroundColor Yellow; $bad | Select-Object DisplayName,Publisher | Format-Table -AutoSize
if($bad -and (Read-Host 'Type REMOVE to uninstall targets') -eq 'REMOVE'){
 foreach($app in $bad){ $cmd=if($app.QuietUninstallString){$app.QuietUninstallString}else{$app.UninstallString}; if($cmd){Start-Process cmd.exe -ArgumentList "/c $cmd" -Wait} }
 Get-Process | Where-Object {$_.Path -like '*Win Tonic*'} | Stop-Process -Force -ErrorAction SilentlyContinue
 Remove-Item 'C:\Program Files\Win Tonic','C:\Program Files (x86)\Win Tonic' -Recurse -Force -ErrorAction SilentlyContinue
 Write-Host 'Done. Restart, then Defender scan.' -ForegroundColor Green
}
pause

# Official Avast Clear if Avast remains
if(Get-ItemProperty $roots -EA SilentlyContinue | Where-Object DisplayName -like '*Avast*'){Invoke-WebRequest 'https://files.avast.com/iavs9x/avastclear.exe' -OutFile "$env:USERPROFILE\Desktop\avastclear.exe"; Start-Process "$env:USERPROFILE\Desktop\avastclear.exe" -Verb RunAs}
