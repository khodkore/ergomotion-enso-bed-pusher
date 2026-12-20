# Software setup: ESP32 + ESPHome + Home Assistant

Step by step, from an empty computer to a working "Bed head" cover in Home Assistant. Build the hardware first ([BUILD.md](BUILD.md)), at least the wiring on a breadboard. Do all of this **with the servo horns and arms off the remote**.

**What you need**
- A computer (steps are for Windows; Mac/Linux notes are in section 2)
- The wired ESP32 board and a **data** USB cable (many cables are charge-only)
- Your Wi-Fi name and password. The ESP32 only supports **2.4 GHz** Wi-Fi
- Optional: Home Assistant (for voice control and automations)

---

## 1. Get the files

Download this repo as a ZIP (green **Code** button, then **Download ZIP**) and extract it, or clone it:

```powershell
git clone https://github.com/<your-account>/ergomotion-enso-bed-pusher
cd ergomotion-enso-bed-pusher
```

You work from the repo's top folder. It must contain `bed-pusher.yaml`, `setup.ps1` and `flash.bat` side by side.

## 2. Install Python

ESPHome needs **Python 3.12 or 3.13**. Do not use 3.15: its dependencies have no prebuilt packages and pip fails asking for Microsoft C++ build tools.

Windows:

```powershell
winget install Python.Python.3.13
```

Close PowerShell, open a new window, then check:

```powershell
py -3.13 --version
```

It should print `Python 3.13.x`. If `py` is not found, install Python from python.org and tick **Add python.exe to PATH** and **py launcher**.

Mac/Linux: install Python 3.12 or 3.13, then create the environment yourself:

```bash
python3 -m venv esphome-env
./esphome-env/bin/pip install --upgrade pip esphome
```

and replace `.\esphome-env\Scripts\esphome.exe` with `./esphome-env/bin/esphome` in the commands below. `setup.ps1` and `flash.bat` are Windows-only.

## 3. First flash (USB)

1. Plug the ESP32 into the computer. Open **Device Manager** > **Ports (COM & LPT)**. A new COM port should appear.
   - No port? Install the **CP210x** or **CH340** driver (the chip is printed on the board, or look for the one near the USB socket).
   - Still nothing? Try another cable. A charge-only cable shows no port.
2. In PowerShell, in the repo folder, run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   ```

3. The script:
   1. finds Python 3.13 or 3.12,
   2. creates the `esphome-env` folder and installs ESPHome (a few minutes),
   3. asks for your Wi-Fi name and password and saves them in `secrets.yaml`. **That file stays on your computer; `.gitignore` keeps it out of git**,
   4. builds the firmware and flashes it. When asked, pick the ESP32's COM port.
4. The first build takes several minutes. Red text in PowerShell (`NativeCommandError`) is just ESPHome's normal log lines shown as errors.
5. If it hangs on `Connecting...`, hold the **BOOT** button on the ESP32 until the upload starts, then release.
6. Success looks like `Successfully uploaded program`, followed by log lines showing the board joining Wi-Fi.

**At first boot both arms swing to their limits for about a second, then park and go limp.** This is the `release_all` script. Keep the horns off the remote.

## 4. Check it works before using Home Assistant

The firmware has its own web page, so you can test from any browser on your network.

1. Open `http://bed-pusher.local` in a browser. If that name does not resolve, find the board's IP address in the flash log or in your router's device list and use `http://<ip>`.
2. You should see **Bed head** (a cover), plus buttons and settings:
   - **Stop bed**, **Restart board**
   - **Test up servo**, **Test down servo**: sweep one servo fully each way, then release it
   - **Mark bed up**, **Mark bed down**: fix the remembered bed position without moving the arms
   - **Press up level**, **Press down level**: how far each arm moves when pressing
3. Press **Test up servo**. Only the up servo moves, then goes limp. Repeat with **Test down servo**.
4. Press **Open** on Bed head. Only the up servo should move and hold. Press **Stop bed**: the arm returns to rest and goes limp.
5. Press **Close**. Only the down servo should move, the other way, and the two must never press at the same time.
6. Watch live logs (optional):

   ```powershell
   .\esphome-env\Scripts\Activate.ps1
   esphome logs bed-pusher.yaml --device bed-pusher.local
   ```

If something does not move, see Troubleshooting below.

> The web page and the ESPHome API have **no password**, so anyone on your network can press the buttons. That is fine on a home network you trust. Do not expose the device to the internet. To turn the web page off, delete the `web_server:` block in `bed-pusher.yaml` and reflash.

## 5. Update later over Wi-Fi

After the first USB flash, change `bed-pusher.yaml` and double-click `flash.bat`, or run:

```powershell
.\esphome-env\Scripts\Activate.ps1
esphome run bed-pusher.yaml --device bed-pusher.local --no-logs
```

Activate the environment in each new PowerShell window before using `esphome`. If PowerShell blocks the activation script, run `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` first. If Wi-Fi flashing cannot find the board, flash over USB again.

`diag.bat` runs a quick check: it requests the web page, presses both test buttons and saves a short log to `diag-result.txt` and `diag-log.txt` (both ignored by git).

## 6. Mount the arms and tune the press depth

Once the bench test passes and the holder is on the bed (see [BUILD.md](BUILD.md)), attach the horns and arms. Then tune live, with no reflash:

1. Open `http://bed-pusher.local`.
2. Press **Open** and see whether the up arm clicks the up button. If it does not click, change **Press up level** in small steps (0.05) and try again. If it presses too hard, move it back toward 0.
3. Do the same for **Press down level** and **Close**.
4. The values are saved across reboots. In this build they settled at about -0.7 (up) and 0.9 (down); yours will differ. The two arms are mirrored, so the up arm uses negative values and the down arm uses positive ones.

The `press_up` and `press_down` lines at the top of the YAML are not used by the current firmware; use the two number entities instead.

## 7. Calibrate the bed position

Bed position is a time-based estimate (0 % flat, 100 % fully up).

1. Hold the up button until the head is fully up and time it (this build: 26 s). Then time a full down (this build: 21 s).
2. Put those values in `full_up_time` and `full_down_time` at the top of `bed-pusher.yaml`, then reflash over Wi-Fi.
3. The estimate is lost when the board loses power or resets. Put the bed in a known position, then press **Mark bed up** or **Mark bed down** to resync. Neither button moves the arms.

## 8. Add to Home Assistant

1. The board should appear automatically: **Settings > Devices & services**, under **Discovered**, **ESPHome**, then **Configure** and **Submit**. No encryption key is needed (this firmware has none).
2. If it is not discovered: **Add integration > ESPHome**, host `bed-pusher.local` (or the IP address), port `6053`.
3. You get a **Bed head** cover (Open = head up, Close = head down, with a position percentage), plus the buttons and number settings listed above. Use **Bed head** in dashboards and automations.
4. Give the device a fixed IP address (a DHCP reservation in your router) if `bed-pusher.local` ever fails to resolve in Home Assistant.

## 9. Voice control with Alexa (optional, free)

This build used the community **Home-Assistant-Matter-Hub** add-on to expose Home Assistant entities to an Echo device over Matter, instead of paying for Nabu Casa. Check which fork is currently maintained before installing (the original repo was archived).

1. Install the add-on from your Home Assistant add-on store and start it.
2. Choose the entities to expose: the **Bed head** cover.
3. Add the bridge to Alexa as a Matter device (Alexa app > Devices > **+** > Matter).
4. Test with "Alexa, open the bed head" and "Alexa, close the bed head".

Matter reports cover position the opposite way to Home Assistant, so percentages may come out inverted in Alexa. The fix used here was a Home Assistant **template cover** that wraps **Bed head** and inverts the percentage, exposing the wrapper instead. Check the direction on your own setup before relying on it.

Optional "reset bed" routine: a script that presses **Mark bed up**, then **Close** for the full down time, gives a reliable way to return the bed to flat after a power loss.

---

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| `Microsoft Visual C++ 14.0 or greater is required` | Python is too new (3.15). Install Python 3.13 and rebuild `esphome-env`. |
| `Python 3.13 or 3.12 not found` | Install Python 3.13, open a new PowerShell window, check `py -3.13 --version`. |
| `No such file ... 'bed-pusher.yaml'` | The YAML is not in the same folder as `setup.ps1`. Move it there. |
| Install fails after switching Python versions | Delete the venv and rerun: `Remove-Item -Recurse -Force .\esphome-env` |
| No COM port appears | Use a data USB cable and install the CP210x or CH340 driver. |
| Flash hangs on `Connecting...` | Hold the BOOT button on the ESP32 until the upload starts. |
| Script seems stuck after pip lines | It may be waiting at the Wi-Fi prompt or building. Wait 1-2 minutes, or press Ctrl+C and run `.\esphome-env\Scripts\esphome.exe run bed-pusher.yaml`. |
| ESP32 never joins Wi-Fi | 2.4 GHz only. Check `secrets.yaml` for typos and that the network name has no odd characters. |
| `bed-pusher.local` does not load | Use the board's IP address from the log or your router. Make sure the computer is on the same network. |
| Home Assistant cannot find the device | Add it manually with the IP address, and give it a fixed IP. |
| Servo buzzes but does not move | Loose breadboard wire. Reseat the signal, 5 V and GND wires and press EN on the board. |
| Resets or Wi-Fi drops when a servo moves | Power problem. Check for a shorted or loose connector first; then add a 100-470 uF capacitor across the servo rails, then a separate 5 V supply with common GND. |
| Wrong servo moves | Signals are swapped. Up is GPIO26 and down is GPIO27, confirmed against the silkscreen labels. |
| Arm does not click the button | Adjust **Press up level** / **Press down level** on the web page. |
| Bed position is wrong after a power cut | Press **Mark bed up** or **Mark bed down** to resync. |
| Servo twitches when idle | Expected at boot only. The scripts detach each servo after releasing it. |
