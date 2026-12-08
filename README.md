# ESP32 fish feeder

An auger fish feeder for a rimmed aquarium. It is driven by an ESP32-C3 SuperMini running ESPHome and Home Assistant, and it feeds from the Xtreme Nano pellet jar.

| Folder | What's in it |
|---|---|
| [`v2/`](v2/) | **Current design.** It has a single OpenSCAD source (`feeder_v2.scad`), print-ready STLs in `v2/stl/`, assembly-path and collision checks (`check_v2.py`, `scad_checks.sh`), and a README with print and assembly steps. |
| [`firmware/`](firmware/) | The ESPHome config, Home Assistant extra-feedings example and wiring. `fish-feeder-remote.yaml` pulls the config straight from this repo. |
| `v2/test_print/esp_coupon/` | Fit-test coupons for the ESP32 slide-in holder. Groove #3 (1.4 mm slot) is the one used. |
| `fit-test/`, `thread-gauges/`, `measure/` | Fit-test prints and the measurements behind the jar thread, lid hole and rim. |
| `parts/`, `mockups/`, `concepts/` | Earlier design iterations (v1 to v13) and concept renders, kept for reference. |

## Wiring (ESP32-C3 SuperMini)
GPIO3–6 go to ULN2003 IN1–IN4. GPIO7 goes to the SG90 signal wire (orange). GPIO10 goes to the feed button, whose other leg goes to GND. 5V and GND feed the ULN2003 and the servo, with a 470 µF capacitor across 5V–GND. See [`firmware/README.md`](firmware/README.md).

Printed in PETG. Generated files (gcode, check renders, logs) are not tracked. Rebuild them with `v2/export.sh`, `v2/export_print.sh` and `v2/run_one.sh`.
