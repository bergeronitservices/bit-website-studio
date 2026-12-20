# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Bloatynosy Launch - downloads official portable build and opens it
$ErrorActionPreference='Stop'
$release=Invoke-RestMethod 'https://api.github.com/repos/builtbybel/Bloatynosy/releases/latest'
$asset=$release.assets | Where-Object { $_.name -match 'net48\.zip$' } | Select-Object -First 1
if (-not $asset) { $asset=$release.assets | Where-Object { $_.name -match '\.zip$' } | Select-Object -First 1 }
$zip="$env:TEMP\$($asset.name)"; $folder="$env:USERPROFILE\Desktop\Bloatynosy"
Invoke-WebRequest $asset.browser_download_url -OutFile $zip
Expand-Archive $zip $folder -Force
$exe=Get-ChildItem $folder -Recurse -Filter 'Bloatynosy.exe' | Select-Object -First 1
Start-Process $exe.FullName -Verb RunAs
