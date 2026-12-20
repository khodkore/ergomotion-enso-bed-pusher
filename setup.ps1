# Bed pusher: install ESPHome and flash the ESP32 over USB.
# Run: right-click this file > "Run with PowerShell"
# Or:  powershell -ExecutionPolicy Bypass -File .\setup.ps1

Set-Location $PSScriptRoot

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Write-Host "Python launcher 'py' not found. Install Python 3.13 from python.org and run this again."
    Read-Host "Press Enter to close"
    exit 1
}

# ESPHome needs an older Python than 3.15 (no prebuilt packages there yet)
$ver = $null
foreach ($v in "3.13", "3.12") {
    py "-$v" --version *> $null
    if ($LASTEXITCODE -eq 0) { $ver = $v; break }
}
if (-not $ver) {
    Write-Host "Python 3.13 or 3.12 not found. Install Python 3.13 from python.org and run this again."
    Read-Host "Press Enter to close"
    exit 1
}
Write-Host "Using Python $ver"

if (-not (Test-Path .\esphome-env)) {
    py "-$ver" -m venv esphome-env
}

& .\esphome-env\Scripts\python.exe -m pip install --upgrade pip esphome
if ($LASTEXITCODE -ne 0) {
    Write-Host "ESPHome install failed. Check the messages above."
    Read-Host "Press Enter to close"
    exit 1
}

if (-not (Test-Path .\secrets.yaml)) {
    $ssid = Read-Host "Wi-Fi name (must be 2.4 GHz)"
    $pw   = Read-Host "Wi-Fi password"
    $lines = @("wifi_ssid: `"$ssid`"", "wifi_password: `"$pw`"")
    Set-Content -Path .\secrets.yaml -Value $lines -Encoding utf8
    Write-Host "Saved secrets.yaml (keep it private)."
}

Write-Host "Plug in the ESP32 now, then pick its COM port when asked."
& .\esphome-env\Scripts\esphome.exe run bed-pusher.yaml
Read-Host "Press Enter to close"