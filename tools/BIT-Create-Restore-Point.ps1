# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Create Restore Point - run as Administrator
Enable-ComputerRestore -Drive 'C:\'
Checkpoint-Computer -Description 'BIT before repair' -RestorePointType MODIFY_SETTINGS
Get-ComputerRestorePoint | Select-Object -Last 3 SequenceNumber,Description,CreationTime
pause
