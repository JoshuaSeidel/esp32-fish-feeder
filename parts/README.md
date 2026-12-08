# ESP32 fish feeder – printable parts (75g Marineland, Xtreme Nano jar)

Source: `feeder_parts.scad` (one file; `PART=` selects each part, `check_*` modes are geometry checks
that must render empty; run `bash run_checks.sh` and `python pairwise_check.py`). STLs live in `stl/`, assembled-position STLs in `asm/`, review pictures in `review/`.

## Parts to print (PETG, 14 STLs in `stl/`, previews in `preview/`)

Print settings are tiered by what each part does (Orca profiles in `slicer/`, based on the K2 Plus 0.16 mm Optimal profile):
- **load** (mount, post): 0.20 mm, 5 walls, 30 % gyroid – carries the feeder + full jar on a cantilever.
- **vis** (adapter, caps, thumbscrews): 0.16 mm, 4 walls, 20 % gyroid – smooth faces, clean threads and twist-locks.
- **body** (dispense body): 0.16 mm, 3 walls, 15 % gyroid – smooth outside; light load, so 4 walls only added 30 min.
- **core**: 0.20 mm, 3 walls, 15 % gyroid – biggest part, mostly hidden.
- **small** (auger, sleeve, flap, tip, cover, button): 0.16 mm, 3 walls, 20 % gyroid – nearly all wall anyway.
Supports: tree, build plate only, and only on the 4 parts that need them.

| Part | Profile | Layer | Walls | Infill (gyroid) | Supports | Filament | Time |
|---|---|---|---|---|---|---|---|
| `core` | core | 0.20 mm | 3 | 15% | none | 99.8 g | 3h 03m |
| `dispense_body` | body | 0.16 mm | 3 | 15% | tree, plate only | 67.0 g | 4h 03m |
| `jar_adapter` | vis | 0.16 mm | 4 | 20% | none | 34.0 g | 1h 26m |
| `motor_cap` | vis_sup | 0.16 mm | 4 | 20% | tree, plate only | 10.9 g | 0h 46m |
| `head_cap` | vis_sup | 0.16 mm | 4 | 20% | tree, plate only | 15.9 g | 0h 56m |
| `mount` (one piece: rim hook + post) | load_sup | 0.20 mm | 5 | 30% | tree | 51.1 g | 1h 45m |
| `auger` | small | 0.16 mm | 3 | 20% | none | 3.8 g | 0h 45m |
| `sleeve` | small | 0.16 mm | 3 | 20% | none | 11.9 g | 1h 16m |
| `flap` | small | 0.16 mm | 3 | 20% | none | 0.5 g | 0h 04m |
| `lid_tip` | small | 0.16 mm | 3 | 20% | none | 3.8 g | 0h 18m |
| `bay_cover` | small | 0.16 mm | 3 | 20% | none | 3.0 g | 0h 05m |
| `button_cap` | small | 0.16 mm | 3 | 20% | none | 0.5 g | 0h 03m |
| **Total** | | | | | | **310 g** | **≈16 h** |

Suggested plates (shares heat-up, cuts total time): ① core · ② dispense body · ③ jar adapter + both caps + lid tip + flap + bay cover + button · ④ mount base + carriage post · ⑤ auger + sleeve.

## Buy
28BYJ-48 5 V stepper + ULN2003 board · SG90 servo · ESP32-C3 SuperMini · 6×6 mm tact switch (5 mm) ·
2× M4 nuts + 2× M4×12-16 screws (rim) · 8-way Dupont connector pair + ~15 cm of 8 thin wires · USB-C 5 V 2 A supply · 470 µF capacitor. No gasket (dry food; the flap seals the outlet).

## Assembly order
1. **Electronics bay:** ESP32-C3 flat on its rails with USB-C in the back port; ULN2003 board slid up into
   its guide slots (parts facing the back); tact switch + button cap under the lobe top.
2. **Dispense module:** auger cartridge (sleeve + auger) in from the back of the motor ball → motor in
   behind it (shaft into the auger) → motor cap twist on. Servo into the head pocket, gear boss through
   the wall → flap pressed onto the spline from below through the chute → head cap twist on →
   lid tip twist on.
3. **Join:** feed the module's 8-wire pigtail up through the turret slot into the bay, plug it in, offer the
   arm up turned 60° counter-clockwise (seen from above), push it fully in, twist **clockwise** 60° so it
   points at the lid hole. The other direction is blocked by the electronics lobe (by design).
4. **Mount:** hook over the rim (inner leg into the square opening), press M4 nuts into the hidden pockets, tighten the 2 rim screws with a screwdriver; drop the core's tongue into the post.
5. **Jar:** screw the jar into its adapter, twist the adapter onto the core.

## Fit fixes found by the full-assembly checks (2026-12-06)
`pairwise_check.py` now tests every printed part against every other in the assembled position, and
`run_checks.sh` (41 checks) includes cap-dome twists, core vs arm through the turret twist, flap swing and servo/motor vs caps.
- Motor cap seam moved to x = -21 and the cap is now a true 2 mm sphere segment (old one had a knife-edge point and a loose island).
- Core underside relieved for the motor ball top and arm tube (they rubbed the core by up to 3.5 mm).
- Flap pocket cut in the chute for the flap's full 0-75° swing (flap hub/plate hit the chute wall); sealed from the servo pocket.
- Head-cap seam moved out 3 mm (HCAP_X = AT+15): its twist ring hit the servo's bottom ear.
- Auger placement moved 0.5 mm forward in the model (hub was 0.1 mm into the sleeve end wall). Printed auger unchanged.
Changed today: core, dispense body (arm), motor cap, head cap - none printed in this design yet, so the two TEST plates must be re-sliced. Jar adapter, sleeve, auger, mount, bay cover, button, flap and tip are unchanged.

## Confirmed by the fit test (2026-12-05)
- Lid hole centre ~42.5 mm from the square opening's edge, 0.4 mm further toward the front than first measured; hole ID 19 mm (gauge). Spout re-aimed (`HOLE`, `LID_Y0`); mount base + carriage post re-exported.
- Nano pellets feed cleanly with the 9.8 mm auger in the 10.4 mm bore - auger and sleeve unchanged.

## Still to confirm before printing everything
- **Servo spline + motor shaft fits** (sampler E, on hold until the parts arrive): `SPLINE_D`, `DSHAFT`.
- **Real board sizes** (coupon D): ULN2003 and ESP32-C3 envelopes in the bay.
