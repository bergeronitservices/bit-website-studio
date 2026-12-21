# BIT Create Micah + Backup Media - QA 2026-12-21
# Creates local Micah no password, admin, copies Pictures/Videos from neskr. Does not delete old account.
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit }
if (-not (Get-LocalUser Micah -ErrorAction SilentlyContinue)) { New-LocalUser -Name Micah -NoPassword -FullName Micah }
Add-LocalGroupMember -Group Administrators -Member Micah -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force C:\Users\Micah\Pictures,C:\Users\Micah\Videos | Out-Null
robocopy C:\Users\neskr\Pictures C:\Users\Micah\Pictures /E /R:1 /W:1
robocopy C:\Users\neskr\Videos C:\Users\Micah\Videos /E /R:1 /W:1
Get-ChildItem C:\Users\Micah\Pictures,C:\Users\Micah\Videos -Recurse | Measure-Object
Write-Host "Verify photos/videos open in Micah before deleting old account."
Pause
