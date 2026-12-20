# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Safe Mode Force Remove - auto reboot, remove, normal reboot
if((Get-CimInstance Win32_ComputerSystem).BootupState -like '*Fail-safe*'){
 try{
  Invoke-WebRequest 'https://bergeron-it-services.pages.dev/tools/BIT-Force-Uninstall-Bloat.ps1' -OutFile "$env:TEMP\force.ps1"
  & powershell -ExecutionPolicy Bypass -File "$env:TEMP\force.ps1" -Auto
 }finally{
  bcdedit /deletevalue {current} safeboot
  Restart-Computer -Force
 }
}else{
 Copy-Item $PSCommandPath "$env:ProgramData\BIT-SafeMode-Force-Remove.ps1" -Force
 New-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce' -Name '*BITSafeRemove' -Value 'powershell -ExecutionPolicy Bypass -File C:\ProgramData\BIT-SafeMode-Force-Remove.ps1' -Force|Out-Null
 bcdedit /set {current} safeboot network
 Restart-Computer -Force
}
