# Build guide

Hardware build from parts to a working bed remote. Software setup (ESPHome, flashing, Home Assistant) is in [SETUP.md](SETUP.md). Anything marked **verify** is not confirmed against a finished build, so check it against your own parts.

> **Status:** the holder, remote cover and the two service covers are in `stl/`. The electronics box, its lid and the printed servo arms are **not in this repo yet**. Steps that use them are marked.

See [assembly-animation.html](assembly-animation.html) for a 3D walkthrough of the assembly order (download it and open in a browser). Its shapes are simplified, so trust the STLs and measurements over the animation.

## 1. Before you start: check your bed

This design was made for one setup. Measure yours before printing.

| Check | This build |
|---|---|
| Remote | The [Ergomotion Rio 1.0 / Quest 1.0 / Enso 1.0 wired remote](https://shop.ergomotion.com/products/ergomotion-rio-1-0-wired-remote) (Ergomotion lists it for Rio 1.0, Quest 1.0, Baselogic Bronze and Enso 1.0 bases). The pocket follows its egg-shaped outline and the arms press its head up / head down buttons. If your remote looks different, the holder will not fit |
| Mounting bar | hollow metal bar, 20 mm thick |
| Bar holes | two 8.5 mm holes, 49 mm apart, about 10 mm from the bar's edge and 43 mm below the shelf, on the bar's outer face (the side away from the shelf) |
| Fasteners | M4 bolts and nuts through the holes |

If your bar, hole spacing or remote differ, the holder needs changing. Print a small fit-test piece first (see section 3).

## 2. Parts list

| Qty | Part | Notes |
|---|---|---|
| 1 | ESP32 dev board, 30-pin | [KeeYees ESP32S (Amazon)](https://www.amazon.com/dp/B07QCP2451); the listing also offers a 38-pin version |
| 2 | MG90S micro servo | [Miuzei MG90S 4-pack (Amazon)](https://www.amazon.com/dp/B0CP98TZJ2); 22.6 x 12.2 x 32.7 mm, 27.6 mm hole spacing, 20T horn |
| 1 | Half-size breadboard, about 84 x 56 mm | holds the ESP32; no soldering |
| 6+ | Male-to-male jumper wires | 3 per servo plus power and signal jumpers; servo plugs are female 3-pin sockets |
| 1 | Crimp connector kit | optional; see the warning in section 5 |
| 2 | M4 bolts + nuts | length to suit your bar; **verify** |
| 4 | M2 screws, about 2 mm | service covers; the holder has 1.6 mm pilot holes |
| 8 | M3 x 6 mm self-tapping screws | four hold the box to the holder, four hold the lid; use 6 mm, longer ones poke into the servo bays |
| 1 | USB power supply and cable | a decent 5 V supply, not a weak charger; the servos run off the board's 5 V |

Any equivalent ESP32 board and MG90S servos should work, but check pin labels and servo size against the STLs.

## 3. Print

Printed in PLA+ on a Bambu A1 mini; print a small fit-test piece before the long print.

| Part | File | Notes |
|---|---|---|
| Holder | `stl/holder.stl` | about 4.5 h, plate-down as oriented, no supports expected (check the overhang preview) |
| Remote cover | `stl/remote_cover.stl` | print with the flat outer face on the plate; no supports |
| Service covers | `stl/service_cover_head_up_side.stl`, `stl/service_cover_head_down_side.stl` | one per servo |
| Electronics box and lid | *not in repo yet* | about 79 x 94 x 30 mm; print floor-down, no supports |
| Servo arms | *not in repo yet* | see below |

**Servo arms.** The first arms gripped the splined servo shaft directly and ground away. The redesigned arms clamp onto the servo's stock horn, so the printed part only carries the push on the button. Print flat face down with the pocket facing up. Suggested settings: 0.12 mm layers, 4 walls, 5 top and bottom layers, near-solid infill, no supports. Test the horn fit on one arm before printing the second. The pocket should press on with light force; if loose, a drop of CA glue helps.

**Tuning prints.** The service-cover plug length and servo fit were tuned by printing and trimming; confirm that a servo cannot slide back and forth once its cover is screwed on.

## 4. Wire it

Servo wire colors: brown = GND, red = +5 V, orange = signal.

| From | To |
|---|---|
| Up servo, orange | GPIO26 |
| Down servo, orange | GPIO27 |
| Both servo reds | breadboard + rail, fed by a jumper from VIN (5 V) |
| Both servo browns | breadboard - rail, fed by a jumper from GND |

On a 30-pin board, GPIO26 and GPIO27 are on the left header; confirm against the silkscreen printed beside each pin rather than counting. A capacitor across the rails was not needed in this build. If the board resets or Wi-Fi drops when a servo moves, add one.

- Keep GPIO26/27 for the servos; avoid GPIO0, 2, 5, 12 and 15, which affect boot.
- Servo plugs are female, so use male-to-male jumpers into the breadboard.

## 5. Power and wiring pitfalls

- **Intermittent short.** If you crimp your own connectors, keep the + and - crimps well apart. In this build they sat too close and shorted intermittently, which made the ESP32 reboot and even raised the bed at night. Reseat the crimps and cover them with heat-shrink.
- **Loose breadboard wires** cause "buzzes but does not move" and random resets. Reseat everything first.
- **The ESPHome web page has no password.** It is on for easy testing. Remove the `web_server:` block before reflashing if you do not want anyone on your network pressing buttons.

## 6. Flash and test on the bench

Follow [SETUP.md](SETUP.md), then test **with the servo horns off the remote**:

1. At boot both servos twitch to a rest position and go limp.
2. **Open** moves only the up servo and holds it for the hold time.
3. **Stop** returns the arm to rest and cuts power to it.
4. **Close** moves only the down servo.
5. The two servos must never press at once.

The firmware exposes live-tunable **Press up level** and **Press down level**. In this build they settled at about -0.7 (up) and 0.9 (down); yours will differ. Adjust them from the web page until each arm clicks its button without forcing it.

## 7. Assemble

1. **Bolt the holder** to the bar with two M4 bolts through the bar's holes, nuts on the inside. The nut tunnels let you reach them.
2. **Fit the servos** into their bays from the back: up servo in the left bay, down servo in the right bay. Attach the stock horns and the printed arms.
3. **Fit the service covers** (one per servo) with 2 mm screws. Each cover's plug presses the servo body against the back wall.
4. **Mount the electronics box** on the back of the holder, left of the bar, with four M3 x 6 screws. Put the breadboard and ESP32 inside, with the USB end by the cable notch. Route the servo wires through the holder into the box so nothing shows. *(box STL not in repo yet)*
5. **Fit the lid** with four more screws. The USB cable leaves through the top notch. *(lid STL not in repo yet)*
6. **Insert the remote** into its pocket, buttons facing the arms, then slide the **remote cover** down the dovetail edge until it seats.
7. **Check clearance.** Run Open and Close; each arm should press only its own button and swing clear of the holder.

## 8. Calibrate the position

1. Hold the bed's up button until fully up, timing it. Do the same for down.
2. Set `full_up_time` and `full_down_time` in `bed-pusher.yaml` (this build: 26 s up, 21 s down) and reflash.
3. The cover's position is a time-based estimate. After a power loss it forgets where the bed is, so use the **Mark bed up** / **Mark bed down** buttons to resync.

## 9. Home Assistant and Alexa

- The ESPHome device appears in Home Assistant automatically (cover **Bed head**, plus the buttons above).
- Alexa was connected for free with the community **Home-Assistant-Matter-Hub** add-on instead of Nabu Casa. **verify** the current maintained fork before installing.
- Matter's cover percentage is the opposite of Home Assistant's. If the percent comes out inverted in Alexa, wrap the cover in a Home Assistant template cover that inverts it, and expose the wrapper.
- A "reset bed" script (mark the bed up, then close for the full down time) gives a reliable way to return to flat after a power loss. **verify** timing for your bed.

## 10. Safety

- Test with the horns off the remote first.
- A servo held against a button draws current and gets warm; the firmware releases and detaches servos after each move. Do not leave the arms pressing a button.
- Keep the board's web page off the public internet.
