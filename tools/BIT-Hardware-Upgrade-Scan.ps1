# BIT Hardware Upgrade Scan - read-only, no purchase
$cs=Get-CimInstance Win32_ComputerSystem; $cpu=Get-CimInstance Win32_Processor; $bios=Get-CimInstance Win32_BIOS
$ram=Get-CimInstance Win32_PhysicalMemory; $disk=Get-CimInstance Win32_DiskDrive; $board=Get-CimInstance Win32_BaseBoard
$report="$env:USERPROFILE\Desktop\BIT-Hardware-Upgrade-Report.txt"
@"
Computer: $($cs.Manufacturer) $($cs.Model)
CPU: $($cpu.Name)
RAM total GB: $([math]::Round($cs.TotalPhysicalMemory/1GB,1))
RAM sticks: $($ram.Count)
$($ram | ForEach-Object {"- $([math]::Round($_.Capacity/1GB))GB $($_.Speed)MHz type $($_.SMBIOSMemoryType) slot $($_.DeviceLocator)"})
Drives:
$($disk | ForEach-Object {"- $($_.Model) $([math]::Round($_.Size/1GB))GB interface $($_.InterfaceType)"})
Board: $($board.Manufacturer) $($board.Product)
BIOS: $($bios.SMBIOSBIOSVersion)
"@ | Tee-Object $report
$q=[uri]::EscapeDataString("$($cs.Manufacturer) $($cs.Model) RAM SSD upgrade")
Start-Process "https://www.crucial.com/store/systemscanner"
Start-Process "https://www.google.com/search?q=$q+site%3Aamazon.com+OR+site%3Abestbuy.com+OR+site%3Anewegg.com"
Write-Host "Report saved Desktop. Verify RAM type/slots and SSD interface before buying." -ForegroundColor Green
pause
