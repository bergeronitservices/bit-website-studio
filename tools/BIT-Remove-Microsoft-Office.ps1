# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# Remove Microsoft Office only after client confirms no licence
if((Read-Host 'Type REMOVE OFFICE') -ne 'REMOVE OFFICE'){pause;exit}
$roots='HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $roots|Where-Object DisplayName -like '*Microsoft Office*'|ForEach-Object{$cmd=if($_.QuietUninstallString){$_.QuietUninstallString}else{$_.UninstallString};if($cmd){Start-Process cmd.exe -ArgumentList "/c $cmd" -Wait}}
winget uninstall --name "Microsoft Office" --silent --force --disable-interactivity --accept-source-agreements
pause
