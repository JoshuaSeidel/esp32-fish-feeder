# Fish feeder firmware (ESPHome)

`fish-feeder.yaml` – ESP32-C3 SuperMini, 28BYJ-48 stepper on a ULN2003 board, SG90 flap servo, one feed
button. Validated and compiled with ESPHome 2026.11.1 (latest). OTA updates are encrypted with the API key (no OTA password).

## What it does
- **Feeding cycle:** open the moisture flap → turn the auger in quarter-turn steps (each runs 1/16 turn
  further, then backs 1/16 off to break up clumps) → back off ¼ turn so nothing waits at the outlet →
  1.5 s for the last pellets to fall → close the flap → motor coils off, servo unpowered.
- **3 feeding times on the feeder** (`Feeding 1/2/3 time`, `… enabled`, `… portions`). They run with Home
  Assistant or Wi-Fi down: the clock comes from SNTP and keeps running. Defaults 08:00 (on), 13:00 and
  18:00 (off).
- **More feedings in Home Assistant:** call the `esphome.fish_feeder_feed` action with `portions`
  (see `ha-extra-feedings.yaml`).
- **Feed now** button entity + the physical button (short press) feed `Feed now portions`.
- A second feed request while one is running is ignored. Portions are clamped to 0.1–5.
- Sensors: `Feeding`, `Last fed`, `Last fed by` (schedule / button / Home Assistant), `Portions dispensed`
  (running total – use it to know when the jar is getting low; reset with the config button).

## Wiring (ESP32-C3 SuperMini)
| SuperMini | Goes to |
|---|---|
| GPIO3, GPIO4, GPIO5, GPIO6 | ULN2003 IN1, IN2, IN3, IN4 |
| GPIO7 | SG90 signal (orange) |
| GPIO10 | feed button (other leg to GND) |
| 5V, GND | ULN2003 + / −, SG90 red / brown, 470 µF capacitor across 5V–GND at the ESP32 (long leg + to 5V) |
| USB-C | 5 V 2 A supply (out the back of the pod) |

The stepper's white 5-pin plug goes into the ULN2003 socket; keep the ULN2003 ON/OFF jumper fitted. The ULN2003
(IN1–IN4, +, −), servo and button wires are soldered to the underside of the SuperMini and leave out the open back
of its holder. Join the three 5V wires (and the three GND wires) into one joint on each pin. Don't use GPIO8
(status LED) or GPIO9 (BOOT button).

## Install (config pulled from GitHub)
1. Add the two `fish_feeder_*` keys from `secrets.example.yaml` to your ESPHome `secrets.yaml`. Use ESPHome 2026.11.1 or newer.
2. Copy **only** `fish-feeder-remote.yaml` into your ESPHome config folder (rename it `fish-feeder.yaml` if you like).
   It loads `firmware/fish-feeder.yaml` from `github.com/JoshuaSeidel/esp32-fish-feeder` (branch `main`, refreshed daily);
   your `!secret` values still come from the local `secrets.yaml`. To pick up a change right away, run
   `esphome clean` (or delete `.esphome/packages`) before Install.
3. First flash over USB: `esphome run fish-feeder-remote.yaml`. After that, updates go over Wi-Fi.
4. Home Assistant discovers **Fish Feeder**; adopt it with the API key.

## First-time calibration (in Home Assistant, device page → Configuration)
1. **Flap:** use *Flap test open / close* and adjust *Flap open position* / *Flap closed position* until
   the flap seals against the auger outlet when closed and swings fully clear when open.
2. **Direction:** *Prime auger* – food should move toward the spout. If it backs up, turn on
   *Reverse auger direction*.
3. **Portion size:** feed 1 portion onto a white card and adjust *Auger turns per portion*
   (default 0.5 turn).
