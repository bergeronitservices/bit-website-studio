# Self-elevate
if(-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""; exit}
# BIT Hardware Upgrade Scan - Crucial-style, read-only, no purchase
$cs=Get-CimInstance Win32_ComputerSystem; $cpu=Get-CimInstance Win32_Processor; $ram=@(Get-CimInstance Win32_PhysicalMemory); $disk=@(Get-CimInstance Win32_DiskDrive); $slots=(Get-CimInstance Win32_PhysicalMemoryArray).MemoryDevices
$total=[math]::Round($cs.TotalPhysicalMemory/1GB); $type=switch($ram[0].SMBIOSMemoryType){26{'DDR4'}34{'DDR5'}24{'DDR3'}default{"Type $($ram[0].SMBIOSMemoryType)"}}
$form=if($ram[0].FormFactor -eq 12){'SO-DIMM'}else{'DIMM'}
$report="$env:USERPROFILE\Desktop\BIT-Hardware-Upgrade-Report.txt"
$text=@"
BIT Hardware Upgrade Report
Computer: $($cs.Manufacturer) $($cs.Model)
CPU: $($cpu.Name)
RAM: ${total}GB $type $form $($ram[0].Speed)MHz, $($ram.Count) stick(s), $slots slot(s)
$($ram | ForEach-Object {"- $([math]::Round($_.Capacity/1GB))GB slot $($_.DeviceLocator)"})
Drives:
$($disk | ForEach-Object {"- $($_.Model) $([math]::Round($_.Size/1GB))GB $($_.InterfaceType)"})
Recommendation: SSD first if hard drive. RAM upgrade to 16GB minimum, 32GB if slots/type allow.
Verify exact RAM voltage/timings and SSD interface before buying.
"@
$text | Tee-Object $report
$ramQ=[uri]::EscapeDataString("$type $form $($ram[0].Speed)MHz 16GB RAM cheapest")
$ssdQ=[uri]::EscapeDataString("512GB SATA SSD cheapest")
Start-Process "https://www.google.com/search?q=$ramQ+site%3Aamazon.com+OR+site%3Abestbuy.com+OR+site%3Anewegg.com"
Start-Process "https://www.google.com/search?q=$ssdQ+site%3Aamazon.com+OR+site%3Abestbuy.com+OR+site%3Anewegg.com"
pause
