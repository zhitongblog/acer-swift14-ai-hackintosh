# Read-only hardware and firmware-path collector for Acer Swift 14 AI (Windows 11 ARM)
# Does NOT copy, upload, or modify any system files or firmware binaries.
param(
    [string]$OutDir = ".\reports\win-raw"
)

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# 1. System / Board / BIOS summary
$sys = @()
$sys += "=== ComputerSystem ==="
$sys += (Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, TotalPhysicalMemory | Format-List | Out-String)
$sys += "=== BaseBoard ==="
$sys += (Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer, Product, Version | Format-List | Out-String)
$sys += "=== BIOS ==="
$sys += (Get-CimInstance Win32_BIOS | Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate | Format-List | Out-String)
$sys += "=== Processor ==="
$sys += (Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed | Format-List | Out-String)
$sys | Out-File -FilePath (Join-Path $OutDir "system_summary.txt") -Encoding utf8

# 2. PnP device inventory (Net, Bluetooth, Display, Monitor, HIDClass, Camera, Media, System)
Get-PnpDevice -PresentOnly |
    Where-Object { $_.Class -in @('Net','Bluetooth','Display','Monitor','HIDClass','Camera','Media','System') } |
    Sort-Object Class, FriendlyName |
    Select-Object Class, FriendlyName, InstanceId |
    Format-Table -AutoSize |
    Out-String -Width 240 |
    Out-File -FilePath (Join-Path $OutDir "pnp_devices.txt") -Encoding utf8

# 3. Firmware path listing only (never copies binary files)
Get-ChildItem "C:\Windows\System32\DriverStore\FileRepository" -Recurse -Include *.mbn,*.elf,*.bin,*.fw -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "qcom|qc|adsp|cdsp|slpi|mpss|wp|gpu|zap|wcn|ath" } |
    Select-Object FullName, Length |
    Sort-Object FullName |
    Format-Table -AutoSize |
    Out-String -Width 260 |
    Out-File -FilePath (Join-Path $OutDir "firmware_paths.txt") -Encoding utf8

Write-Host "Done. Review files in $OutDir and remove any serials/IDs before committing."
