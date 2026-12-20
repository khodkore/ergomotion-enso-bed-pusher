# Bed pusher: ESP32 + 2 servos + ESPHome

Two MG90S servos press the up and down buttons of an adjustable bed remote.
ESPHome exposes the bed to Home Assistant as a cover ("Bed head") plus a "Stop bed" button.

Files in this folder:

| File | Purpose |
|---|---|
| `bed-pusher.yaml` | ESPHome config (pins, servo positions, hold times) |
| `setup.ps1` | Installs ESPHome in a local venv and flashes the ESP32 |
| `secrets.yaml` | Wi-Fi name and password (created by `setup.ps1`, keep private) |
| `esphome-env/` | Local Python environment (safe to delete and rebuild) |

---

## 1. Wiring

Servo signals use **GPIO26 (up)** and **GPIO27 (down)**, both on the ESP32's left-hand header
(pin 10 = GPIO26, pin 11 = GPIO27, pin 14 = GND, pin 19 = VIN 5V).

| From | To |
|---|---|
| Up servo, orange (signal) | GPIO26 |
| Down servo, orange (signal) | GPIO27 |
| Both servo reds (+5 V) | ESP32 VIN 5V (pin 19, left header), through the breadboard + rail |
| Both servo browns (GND) | ESP32 GND, through the breadboard - rail |

Notes:
- Use male-to-male jumper wires. The servo connector is a female 3-pin socket and breadboard holes are female.
- Bench test on USB power first. For the permanent install, power the servos from a separate 5 V supply and tie its GND to the ESP32 GND. A servo holding a button for 20-26 s is a long stall.
- If you see resets or Wi-Fi drops when a servo moves, add a 100-470 uF capacitor across the servo power rails (stripe to -), then move to the separate supply.

---

## 2. One-time setup on Windows

1. Install **Python 3.13** (or 3.12). Do not use Python 3.15: ESPHome's dependencies have no prebuilt packages for it and pip fails asking for Microsoft C++ build tools.
   ```powershell
   winget install Python.Python.3.13
   ```
   Open a new PowerShell window afterward, then check:
   ```powershell
   py -3.13 --version
   ```
2. Put `bed-pusher.yaml` and `setup.ps1` in the **same folder**. The script runs from its own folder and looks for the YAML there.
3. Plug the ESP32 into the computer with a **data** USB cable. If no COM port appears, install the CP210x or CH340 driver. If flashing hangs on "Connecting...", hold the BOOT button on the board.

## 3. Install and flash

In PowerShell, from this folder:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```
The script:
1. finds Python 3.13 or 3.12,
2. creates `esphome-env` and installs ESPHome,
3. asks for your **2.4 GHz** Wi-Fi name and password and writes `secrets.yaml`,
4. runs `esphome run bed-pusher.yaml`. Pick the ESP32's COM port when asked.

The first build takes several minutes. Red text in PowerShell (`NativeCommandError`) is just ESPHome's normal log lines shown as errors.

### Running ESPHome by hand

```powershell
.\esphome-env\Scripts\Activate.ps1
```
If scripts are blocked, run `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` first. Then:
```powershell
esphome run bed-pusher.yaml                           # flash (USB the first time)
esphome run bed-pusher.yaml --device bed-pusher.local # update over Wi-Fi
esphome logs bed-pusher.yaml                          # watch logs
```
Activate the environment in every new PowerShell window before using `esphome`.

Manual `secrets.yaml`:
```powershell
Set-Content secrets.yaml -Encoding utf8 -Value 'wifi_ssid: "YourWifiName"','wifi_password: "YourPassword"'
```

---

## 4. Add to Home Assistant

The device (`bed-pusher`) should be discovered automatically under Settings > Devices & services (ESPHome).
You get:
- cover **Bed head**: Open = head up, Close = head down
- button **Stop bed**

## 5. Test

Do this before the servo horns touch the real remote.
1. At boot both servos twitch to center, then go limp (the `release_all` script).
2. **Open**: only the up servo moves (a few degrees) and holds.
3. **Stop**: it returns to rest and goes limp.
4. **Close**: only the down servo moves, the other way.
5. The two servos must never press at the same time.

## 6. Tune

Edit the `substitutions` at the top of `bed-pusher.yaml`, then re-flash over Wi-Fi.

| Setting | Meaning |
|---|---|
| `press_up`, `press_down` | How far the arm moves to press the button. `0.05` is small; try `0.1` or `0.15` if the button does not click. |
| `rest_up`, `rest_down` | Arm resting position (0.0 = center). |
| `full_up_time`, `full_down_time` | Measured hold time for full travel. Bed position is estimated from these. |

---

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| `Microsoft Visual C++ 14.0 or greater is required` | Python is too new (3.15). Install Python 3.13 and rebuild `esphome-env`. |
| `Python 3.13 or 3.12 isn't found` | Install Python 3.13, open a new PowerShell window, check `py -3.13 --version`. |
| `No such file ... 'bed-pusher.yaml'` | The YAML is not in the same folder as `setup.ps1`. Move it there. |
| Install fails after switching Python versions | Delete the venv and rerun: `Remove-Item -Recurse -Force .\esphome-env` |
| Script appears stuck after pip lines | It may be waiting for the Wi-Fi name prompt or building. Wait 1-2 minutes, or `Ctrl+C` and run `.\esphome-env\Scripts\esphome.exe run bed-pusher.yaml`. |
| ESP32 never joins Wi-Fi | It only supports 2.4 GHz networks. Check `secrets.yaml`. |
| Resets or Wi-Fi drops when a servo moves | Power problem. Add a capacitor, then a separate 5 V supply with common GND. |
| Servo twitches or jitters when idle | Expected only at boot. The scripts detach the servos after releasing. |
