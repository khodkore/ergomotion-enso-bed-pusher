# Ergomotion Enso Bed Pusher

A DIY, no-soldering way to put an Ergomotion Enso adjustable bed's wired remote (the Rio 1.0 / Quest 1.0 / Enso 1.0 wired remote, two buttons used: head up / head down) on Home Assistant and Alexa, without opening or modifying the remote. An ESP32 drives two micro servos that physically press the remote's buttons, inside a 3D-printed holder that clamps to the headboard bars.

## How it works

- **Controller:** ESP32 DevKit (30-pin) running ESPHome
- **Actuators:** 2x MG90S metal-gear micro servos, one per button
- **Integration:** ESPHome -> Home Assistant -> Alexa (via the free Matter Hub add-on)
- **Home Assistant entities:**
  - `Bed head` cover: Open = head up, Close = head down, with a time-based 0-100% position estimate
  - `Stop bed` button, which releases both arms immediately
  - Tunable `Press up level` / `Press down level` numbers, so arm angles can be adjusted live without reflashing
  - `Mark bed up` / `Mark bed down` buttons to resync the position estimate after a reset
  - `Restart board` button

Position is estimated from hold time: the up button is held about 26 s for full travel, the down button about 20-21 s. Measure your own bed and set `full_up_time` / `full_down_time`.

## Hardware

| Part | Notes |
|---|---|
| ESP32 dev board, **30-pin** | [KeeYees ESP32S dev board (Amazon)](https://www.amazon.com/dp/B07QCP2451). That listing also sells a 38-pin version; this build uses the 30-pin one, on a half-size breadboard, no soldering |
| 2x MG90S micro servos | [Miuzei MG90S 4-pack (Amazon)](https://www.amazon.com/dp/B0CP98TZJ2): metal gear, 20T horn spline, 22.6 x 12.2 x 32.7 mm body, 27.6 mm mounting-hole spacing, 4.8-6 V. One servo per button; the 4-pack leaves spares |
| Crimp connector kit | see "Lessons learned" |
| Wired remote (the one the holder is shaped for) | [Ergomotion Rio 1.0, Quest 1.0 and Enso 1.0 Wired Remote](https://shop.ergomotion.com/products/ergomotion-rio-1-0-wired-remote); per Ergomotion's page it fits Rio 1.0, Quest 1.0, Baselogic Bronze and Enso 1.0 bases. Check that yours looks exactly like the photo |
| 3D-printed holder | printed in PLA+ on a Bambu A1 mini; about 4.5 h for the main part |

Parts are listed for reference only; any equivalent ESP32 board and MG90S servos should work. Check the servo dimensions against the holder STLs if you substitute.

### Holder design (summary)

- Bolts flush to a headboard bar through two existing 8.5 mm holes (M4 bolts)
- Remote slides into a pocket shaped like its real outline; a sliding dovetail cover keeps it in, with a small back-support pad
- Removable servo service covers, one per servo side, with a plug that pins each servo body
- Separate electronics box on the back of the holder; servo wires are routed internally so nothing shows
- Print small fit-test pieces first; the design went through many fit iterations

> New here? Start with [docs/BUILD.md](docs/BUILD.md). The electronics box, lid and servo arm STLs are not in the repo yet.

## Power and wiring

- Servos share the ESP32 5 V rail and ground; a capacitor was not needed in this build.
- If the board resets or Wi-Fi drops when a servo moves, add a capacitor, then a separate 5 V supply with common GND.
- Servos are detached (powered down) after every move so they do not buzz or press.

## Quick start

1. Build the hardware: [docs/BUILD.md](docs/BUILD.md).
2. Install Python 3.13, then from the repo folder run `powershell -ExecutionPolicy Bypass -File .\setup.ps1`. It installs ESPHome, asks for your 2.4 GHz Wi-Fi details (saved in `secrets.yaml`, never committed) and flashes the ESP32 over USB.
3. Open `http://bed-pusher.local`, press the test buttons, then **Open** and **Close**, with the servo horns off the remote.
4. Add the device in Home Assistant (Settings > Devices & services > ESPHome), then tune the press depth and hold times.

Full step-by-step instructions, including Home Assistant, Alexa and troubleshooting, are in [docs/SETUP.md](docs/SETUP.md).

## Tuning

Edit the `substitutions` at the top of the YAML:

| Setting | Meaning |
|---|---|
| `press_up`, `press_down` | how far each arm travels to press its button |
| `rest_up`, `rest_down` | parked arm position (set the top rest slightly off the button to avoid an end-of-run bump) |
| `full_up_time`, `full_down_time` | measured hold time for full travel |

## Lessons learned

- A servo that "buzzes but doesn't move" was usually a loose breadboard connection.
- Random reboots, and the bed once raising itself at night, were traced to a crimped connector where the + and - crimps nearly touched and intermittently shorted. Reseat and heat-shrink them.
- At the end of a move, release only the arm that was pressing; re-powering both arms tapped the opposite button.
- Printed arms that grip the servo shaft directly can grind away (the PLA arms did, and the servo gears were fine); use a sturdier arm design.
- The ESPHome web server runs unauthenticated on the LAN for convenience. Add authentication if that matters on your network.

## Files

| Path | What it is |
|---|---|
| `bed-pusher.yaml` | ESPHome firmware (Wi-Fi comes from your own `secrets.yaml`, not committed) |
| `setup.ps1` | Windows: installs ESPHome in a venv, creates `secrets.yaml`, flashes over USB |
| `flash.bat` | Re-flash over Wi-Fi |
| `diag.bat` | Quick servo/web-server diagnostic |
| `stl/` | `holder.stl`, `remote_cover.stl`, `service_cover_head_up_side.stl`, `service_cover_head_down_side.stl` |
| `docs/assembly-animation.html` | Interactive 3D assembly animation (simplified shapes). GitHub shows it as code: download the file and open it in a browser; it loads three.js from a CDN, so it needs internet |
| `docs/BUILD.md` | Hardware build guide: parts, print, wiring, assembly, calibration |
| `docs/SETUP.md` | Software setup (ESPHome, flashing) and troubleshooting |

## License

- Code, scripts, firmware config and documentation: [MIT](LICENSE)
- 3D models in `stl/`: [CC BY 4.0](stl/LICENSE.md)

## Disclaimer

This is an unofficial hobby project. It is **not made, endorsed or supported by Ergomotion** or any bed maker. "Ergomotion" and "Enso" are used only to say which bed and remote it was built for, and belong to their owners.

Everything here is provided **as is, with no warranty**. You build, install and use it at your own risk. It adds a motor-driven mechanism to a motorized bed and an unauthenticated network device to your home, so:

- Test with the servo horns off the remote first, and never leave an arm pressing a button.
- Keep the device off the public internet. The ESPHome web page and API have no password.
- Make sure the bed can be stopped by its normal remote at any time, and keep people (especially children and anyone who could be trapped or pinched) and pets clear of the bed while it moves.
- Check that the mount does not damage your furniture, and check bolts and mounts from time to time.
- Mains-powered equipment, power supplies and your bed's own wiring are not covered here. Do not modify them.

The authors are not liable for damage, injury or loss arising from building or using this project.
