# Independent CAD & Engineering Audit: `esp32-fish-feeder/v2`

**Scope:** Independent review of [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad), [README.md](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/README.md), [check_v2.py](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/check_v2.py), [scad_checks.sh](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/scad_checks.sh), [print_scan.py](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/print_scan.py), exported assemblies in `asm/`, check outputs in `checks/`, and fresh print-pose STLs exported from `feeder_v2.scad` to `/tmp/audit_stl/` via `/opt/homebrew/bin/openscad` and analyzed with `~/.venvs/cad/bin/python` (`manifold3d` + `trimesh`).

**Overall Assessment:** **Not ready to print.** There are **6 Blockers**, **12 Major issues**, and **5 Minor issues** across sealing, assembly/tool access, interlocks, `straight` variant geometry, printability, nano-pellet robustness, and gaps in the verification scripts themselves (including an existing `scad_checks.sh` failure in `straight_rim`).

---

## Blockers

### B1. `V = "straight"` floor-plate hook upright is almost completely detached from the plate (`0.097 mm²` attachment)
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L59) (`PX1`), [plate2d](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L265), [floor_plate](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L318-L322)
- **What is wrong:** In `straight` mode (`SDIR = 1`), `gate_sweep2d(0.4)` swings toward `+y` (reaching `(42.99, 7.5)` at `60°`), so `PX1 = 30 + 15*sin(60°) + 9.1 = 52.09` is placed at `y = -4..+4` where the curved `plate2d()` edge falls away behind `x = 51.09`. As a result, almost the entire `1 × 8 mm` hook upright (`x = 51.09..52.09`, `y = -4..+4`) hangs in mid-air outside the plate and connects only by a microscopic corner sliver at `y = 3.37..4.0`.
- **Evidence:**
  - `manifold3d` slice overlap between `z = 1.99` and `z = 2.01` on `asm/straight_rim/A_plate.stl`: hook upright area = `8.00 mm²`, overlap with plate below = **`0.097 mm²`** (`x = 51.09..51.38`, `y = 3.37..4.00`).
  - `print_scan.py /tmp/audit_stl/floor_plate_straight.stl`: reports **`7.9 mm²` flat overhang at `z = 2.0`** (`x = 51.1..52.1`, `y = -4.0..4.0`) out of `8.0 mm²`.
- **Suggested fix:** Extend `plate2d()` cleanly under the hook (`hull()` or union a `[PX1 - 2.0, -5]..[PX1 + 0.2, 5]` pad into `plate2d()`), or place the hook at the angle of maximum sweep `(OUT + 15*sin(60°), 15 - 15*cos(60°))` / align the hook with `plate2d()`'s actual outer tangent.

### B2. `V = "straight"` hook pocket blows an open hole through `base` into the electronics pod
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L268-L270) (`plate_pocket`), [base](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L283)
- **What is wrong:** `base` builds the body around the chamber/plate pocket using `offset(2.0) plate2d()` up to `z = CH_TOP + 1.6 = 5.9`. Because `plate2d()` in `straight` does not cover `x = 49.69..53.29` for `y = -4.3..-2.11`, `plate_pocket()` cuts completely through the floor (`z = -1..2.1`) and up to `z = 5.19` with **zero roof** above `y = -4.3..-2.11`, leaving an open vertical hole directly from the gate chamber / underside into the electronics pod. Where the roof does exist (`y = -2.11..+4.3`), it is only `0.71 mm` thick (`5.9 - 5.19`).
- **Evidence:**
  - `manifold3d` boolean on `asm/straight_rim/A_base.stl` (`hook_void ^ cube([5,10,2])` at `z = 5.21..7.21`): **`47.50 mm³` open void above `z = 5.21`** (`bbox = [49.59, -5.0, 5.21, 54.59, 5.0, 6.5]`).
  - Vertical probe along `x = 50.09..53.29` above `z = 5.19`: **`0.00 mm³` roof (`NONE`)** at `y = -4.0, -3.0, -2.0`; `z = [5.19, 5.90]` (`0.71 mm`) at `y = 0, +2, +4`.
- **Suggested fix:** Add a dedicated solid boss over the entire hook pocket footprint (`[PX1 - 1.0 - SLIDE - 1.4, -5.5]` to `[PX1 + 2.4, 5.5]`, `z = 0..6.5+`) inside `base()`, and extend `check_chamber_sealed` to test the hook-pocket roof and walls directly.

### B3. `straight_rim` fails `check_food_sealed` — `PS` nut pocket cuts into the funnel wall (`0.65 mm` remaining)
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L57) (`PS`), [base](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L284), [base nut pocket](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L296), [check_food_sealed](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L424-L426)
- **What is wrong:** Contrary to the README/status claim that `straight_rim` passes all checks, `checks/straight_rim/check_food_sealed.stl` (generated after the last edit at 16:39) is **non-empty**. In `straight`, `PS = [15, -12]` places the floor-plate nut pocket (`h = 20` starting at `TAB_H + 8.4 = 14.0`, reaching `z = 34.0`) far above its `d = 12` boss (`z = 17.8`), cutting directly into the 1 mm seal band around the `55°` flaring funnel wall at `z = 32.7..34.0`.
- **Evidence:**
  - `checks/straight_rim/check_food_sealed.stl` has **48 facets** (`volume = 0.685 mm³`, `bounds = [11.30, -11.07, 32.67]..[13.45, -8.62, 34.00]`).
  - Radial probe on `asm/straight_rim/A_base.stl` from the funnel bore toward the `PS` nut pocket at `z = 33.5`: minimum solid wall thickness drops to **`0.65 mm`**.
- **Suggested fix:** Cap the nut pocket height at the boss top (`h = 3.8` or `4.0`, i.e. `z = 14.0..17.8` instead of `h = 20` up to `z = 34.0`), or move `PS` outward so it clears the funnel flare.

### B4. `V = "straight"` + `MOUNT = "rim"` drops over half of the food onto the solid tank lid
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L26-L28) (`JC`, `OUT`), [lid_ctx](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L368), [check_drop_in_hole](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L438)
- **What is wrong:** `README.md` states all four `V × MOUNT` combinations are verified, and `MOUNT = "rim"` models the 75g lid with a `30 × 61 mm` square opening (`world x = 0..29`, `y = 0..61`). In `V = "straight"`, `OUT = 30` places the `d = 10` drop hole at `world [29.34, 0.51]`, so the drop circle spans `world x = 24.34..34.34`, `y = -4.49..5.51`. Over half of the drop hole sits directly above solid lid plastic (`x > 29` and `y < 0`), dumping food onto the lid instead of into the tank. Because `SPOUT_DIP = 0` in `straight`, `check_tank` does not catch this, and `check_drop_in_hole` is skipped when `V != "offset"`.
- **Evidence:**
  - `to_world([30, 0])` with `JC = [30, 30.5]`, `ANG = -91.2556°` = `[29.34, 0.51]`; `lid_ctx` square opening is `x = [0, 29]`, `y = [0, 61]`.
- **Suggested fix:** Either explicitly mark `straight + rim` unsupported for the 75g lid, or shorten/rotate `OUT` (or move `JC` inward in `x`/`y` when `V == "straight" && MOUNT == "rim"`) and add a `check_drop_in_opening` check for `straight_rim`.

### B5. Mount screws (`MSW`) are physically inaccessible in `MOUNT = "rim"` if assembled per README Step 6
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L66) (`MSW`), [mount_rim](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L351), [README.md](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/README.md#L44)
- **What is wrong:** README Step 6 instructs: *"Mount: hook it over the rim (fin into the square opening) and tighten the thumbscrews. Lift the feeder onto it and fit the 2 screws from under the fin."* Once `mount_rim` is clamped to the rim and the feeder is placed on top (`z = 3.3`), the feeder covers the entire `30 × 61` lid opening (`check_square_covered`), the tank lid surrounds the opening (`z = -4..0`), and the tank rim blocks `-x`. The two `M4×20` screw heads sit at `world x = 5.25, z = -11` pointing straight UP inside the tank—there is zero screwdriver/hex-key access without reaching upward from inside the aquarium below the lid.
- **Evidence:**
  - `MSW = [[5.25, 13], [5.25, 48]]`; `mount_rim` fin spans `world x = 0..10.5`, `z = -11..0` inside `lid_ctx` cutout `x = 0..29, y = 0..61`, which is completely covered from above by `A_base`.
- **Suggested fix:** Fasten the feeder to the mount from *above* (e.g. side tabs/ears outside the pod or through access ports before installing the cover, or keyholes/slide-on dovetail so the feeder lifts off the mounted bracket without unbolting from underneath).

### B6. Auger drive end is unsealed against `0.5 mm` nano pellets and dust (`0.625 mm` teardrop gap)
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L109-L110) (`bore_x`), [food_path](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L223), [auger](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L305)
- **What is wrong:** `bore_x` cuts a `d = 10.4` bore with a `4 mm` wide flat teardrop roof up to `z = AZ + 5.36`, open at the motor end (`TUBE_X0 = -19.1`). The auger's `d = 10.2` seal flange (`x = -17.5..-16.5`, `1.0 mm` long) is circular (`r = 5.1`), leaving a `0.625 mm` vertical gap in the upper teardrop corners (`y = ±2.0`)—**larger than a `0.5 mm` nano pellet**. Pellets and fines tumbling backward behind the `x = -6..+6` inlet window can migrate past the flange and spill straight out the open motor end onto the motor face/wires and electronics pod.
- **Evidence:**
  - `manifold3d` slice at `x = -17.1` on `asm/offset_rim/A_base.stl` and `A_auger.stl`: at `y = 2.0`, bore top = `z = 17.325`, flange top = `z = 16.700`, gap = **`0.625 mm`** (at `y = 1.0`: `0.350 mm`; at `y = 0`: `0.250 mm`).
- **Suggested fix:** Add a circular close-fitting rear bore/bush (`d = 10.4` true round for the first `3 mm` behind the inlet, printable via a `45°` cone transition or short radial step/labyrinth ring on the auger) or an O-ring/lip seal, and close the tube face around the `9.5 mm` motor boss (`m_bossf`) with a tight shaft-collar hole.

---

## Major Issues

### M1. `mount_glass` + `glass_pad` cannot fit `12–15 mm` glass and barely reaches `4 mm` glass
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L339) (`glass_pad`), [mount_glass](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L353-L363), [README.md](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/README.md#L7)
- **What is wrong:** README advertises `4–15 mm` rimless glass clamped using `2× M4×20` screws with the printed `glass_pad`. `mount_glass` has a `15.5 mm` throat (`x = -15.5..0`), while `glass_pad` is `5.0 mm` tall (`3.8 mm` socket + `1.2 mm` face). With `glass_pad` installed against the inner leg (`x = -15.5`), maximum glass thickness is **`10.5 mm`**—`12 mm` and `15 mm` glass physically cannot fit. On the thin end (`4 mm` glass, `x = -4..0`), an `M4×20` screw from the outer leg (`x = -24.5`) reaches at most `x = -4.5` (`-3.3` with the `1.2 mm` pad face), leaving only `0.7 mm` of thread travel before the head bottoms out (0 mm if a washer is used).
- **Evidence:** `GLEG = -24.5`, leg thickness `9.0 mm` (`-24.5..-15.5`), `glass_pad` height `5.0 mm` (`15.5 - 5.0 = 10.5 mm` max glass); `M4×20` tip at `-24.5 + 20 = -4.5`.
- **Suggested fix:** Widen the `mount_glass` throat to `20.5 mm` (`GLEG = -20.5 - 9 = -29.5`) and specify `M4×25` (or `M4×25` + `M4×20` depending on glass thickness), or counterbore the outer leg.

### M2. `mount_rim` has `0.00 mm` clearance on the `18.8 mm` tank rim
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L19) (`RIM_W`), [mount_rim](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L348)
- **What is wrong:** `mount_rim` cuts `RIM_W = 18.8 mm` exact from the U-channel (`x = -18.8..0`), giving `0.00 mm` clearance over the `18.8 mm` rim. In FDM PETG, inner wall contraction and surface seams on a `40 mm` tall leg will prevent the mount from sliding onto the rim without forcing or filing.
- **Evidence:** `checks/offset_rim/fit_mount_on_rim.log` reports `12 vertices, 0 facets` and `WARNING: Object may not be a valid 2-manifold` due to coplanar touching faces at `x = -18.8`, `x = 0`, `z = 0`.
- **Suggested fix:** Add `0.4–0.6 mm` clearance to the rim slot (`RIM_W + 0.5` on the `-x` face) so the thumbscrews take up the slack.

### M3. `V = "offset"` floor plate collides with closed gate during installation (and plate/spout are omitted from README)
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L318-L322), [check_v2.py](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/check_v2.py#L121-L123), [README.md](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/README.md#L18-L45)
- **What is wrong:** First, `README.md` completely omits `floor_plate` and `spout` from both the Print table and Assembly order. Second, in `V = "offset"`, `floor_plate` + `spout` cannot be pushed up `1.2 mm` short of home if the servo/gate is in its `0°` closed rest pose—the hook upright (`x = 79.92..80.92`) hits the closed gate (`x <= 80.52`). The assembler must manually back-drive the SG90 gearbox to `60°` open while holding the plate/spout in place and threading the M4 screw.
- **Evidence:**
  - `manifold3d` sweep on `asm/offset_rim`: `floorp.translate([-1.2, 0, z]) ^ A_gate` (at `0°`) = **`4.13 mm³` collision** at `z = -1.0` (only `0.00 mm³` when `A_gate` is rotated `-60°`).
- **Suggested fix:** Document `floor_plate` and `spout` in `README.md`, and either move the hook outward by `~1 mm` (clearing the `0°` gate) or install/verify the gate open via servo power before closing the chamber.

### M4. `V = "offset"` floor-plate hook overhangs curved plate edge (`2.30 mm²` unsupported)
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L265), [floor_plate](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L319-L322)
- **What is wrong:** Even in `offset` mode, `plate2d()` ends in a `r = 9.1 mm` circle centered at `(OUT, 0)`, so at `y = ±4` it curves back to `OUT + 8.17`. The `8 mm` wide hook upright (`x = OUT+8.1..OUT+9.1`) overhangs off the curved plate edge at the corners (`2.30 mm²` out of `8.00 mm²`), and the `1 × 8 mm` horizontal hook lip at `z = 4.0` (`8.0 mm²`) prints completely unsupported in mid-air.
- **Evidence:**
  - `asm/offset_rim/A_plate.stl` slice: hook cross-section = `8.00 mm²`, plate attachment at `z = 1.99` = **`5.70 mm²`** (`2.30 mm²` overhang).
  - `print_scan.py /tmp/audit_stl/floor_plate_offset.stl`: `8.0 mm²` flat overhang at `z = 4.0` and `2.2 mm²` flat overhang at `z = 2.0`.
- **Suggested fix:** Add a local flat tab/pad to `plate2d()` under the hook (`y = -4.5..+4.5`) and chamfer the underside of the `1 mm` hook lip at `45°` (with matching pocket chamfer).

### M5. `bayonet_cut` has no `60°` stop or detent — twisting to `120°` unlocks the jar
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L84-L90) (`bayonet_cut`), [shell](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L206)
- **What is wrong:** `bayonet_cut` cuts a full `360°` ring groove (`z = SZ+1.6..SZ+4.0`) with `0.7 mm` vertical and `0.6 mm` radial clearance and **no rotational stop** at `60°` and **no retention detent**. Twisting past `60°` to `120°` aligns the lugs with the next entry slots so the jar lifts right out, and stepper vibration/jar handling can back the lugs out to `0°` or forward to `120°`.
- **Evidence:**
  - `manifold3d` rotation sweep of `A_jar_adapter` (`0..120°`, lifted `+5 mm` vs `A_shell`): overlap = `0.00 mm³` at `0°`, `16.7 mm³` at `30–90°`, and **`0.00 mm³` at `120°`**.
- **Suggested fix:** Cut three `~65°` arc slots instead of a `360°` ring (leaving solid stops at `~65°`), and add a small `0.3 mm` bump/detent near the closed end of each slot.

### M6. `ULN2003` detents (`0.3 mm` high) physically wedge inside a `0.2 mm` vertical rail gap
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L239-L243) (`uln_rails`, `uln_detents`)
- **What is wrong:** `uln_rails` cuts a `z = 6.3..8.3` groove (`ULN_PCB + 0.4 = 2.0 mm`) for the `1.6 mm` PCB (`z = 6.5..8.1`), leaving only **`0.20 mm`** of vertical clearance above the PCB. `uln_detents` protrude **`0.30 mm`** above the PCB bottom (`z = 6.3..6.8`). Sliding the rigid FR4 PCB over a `0.30 mm` bump requires lifting the PCB top to `8.40 mm` inside an `8.30 mm` ceiling—physically jamming unless the rails deform. Additionally, `uln_detents` (`y = 39.8..40.4`) overhang `0.2 mm` past the rail end (`y = 40.2`), and the `1.9 mm` rail top lips (`56.7 mm²` × 2 at `z = 8.3`) print unsupported.
- **Evidence:** `audit_more.py` measured `ULN` rail slot `z = [6.30, 8.30]` (`2.0 mm` high); `ULN` PCB `z = [6.5, 8.1]`; `uln_detents` `z = [6.3, 6.8]` (`y = 39.8..40.4`).
- **Suggested fix:** Increase `uln_rails` slot height by `0.3 mm` (or move detents to the outer flexible side walls / reduce detent height to `0.15 mm` with a `45°` ramp inside a `0.5 mm` vertical clearance groove).

### M7. `esp_seat` rail slot is far too tight for FDM PETG (`0.07 mm` Z gap under an unsupported overhang) and blocks GPIO headers
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L244-L250) (`esp_seat`)
- **What is wrong:** The `esp_seat` slot height is `ESP_PCB + 0.07 = 1.07 mm` (`z = 5.99..7.06`) for a `1.0 mm` PCB (`0.07 mm` clearance!) under an unsupported `0.75 mm` wide overhang lip (`14.6 mm²` × 2 at `z = 7.1`), with `0.15 mm`/side lateral clearance. Given FDM sag on the unsupported lip (and typical ESP32-C3 SuperMini PCBs measuring `1.0–1.6 mm` thick), the board will bind or snap the `0.64 mm` thick top lip. Moreover, the `|x| = 8.5..9.0` lips and solid `z = 3.3..6.0` pad prevent using standard 2.54 mm headers/Dupont connectors on the GPIO rows (`|x| = 7.62 ± 1.27`).
- **Evidence:** `audit_more.py` measured `ESP` rail slot gap at `x = ±8.7`: `z = [6.00, 7.05]` (`1.05 mm`); `print_scan.py` reports `14.6 mm²` flat overhang at `z = 7.1`.
- **Suggested fix:** Open the vertical slot clearance to at least `0.3–0.4 mm` (`ESP_PCB + 0.4`, or `1.6 + 0.4` if thicker PCBs may be used), chamfer the overhang at `45°`, and recess the center of the rail lip over the GPIO pin rows (`y = -41..-22`).

### M8. `V = "straight"` servo screw hole 0 (`x = 22.25`) is blocked from above by the funnel flare
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L144) (`sv_hole`), [servo_posts](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L252-L257)
- **What is wrong:** In `straight` mode, `sv_hole(0)` sits at `(22.25, 15)` directly underneath the `55°` funnel flare (`z = 43.16..56.17`), leaving only **`25.76 mm`** of vertical clearance above the servo ear (`z = 17.4`) to drive an SG90 mounting screw straight down. No standard or stubby screwdriver fits vertically in `25.8 mm`.
- **Evidence:** `audit_hardware_screws.py`: `5 × 5 mm` vertical tool column above `(22.25, 15, 17.5)` intersects `A_base` (`97.81 mm³` at `z = 43.16..56.17`).
- **Suggested fix:** Rotate the servo `90°` or offset `SY` slightly outward so both ear screws clear the funnel shadow, or use a snap-in/side-clamp servo mount.

### M9. Tact switch pocket (`btn_holder`) has zero retention, `0.05 mm` depth clearance, no pin channels, and undocumented flat overhangs
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L172-L187) (`btn_holder`)
- **What is wrong:** (1) The tact pocket (`y = 39.95..43.50`, `3.55 mm` deep) leaves `0.05 mm` clearance for a `3.5 mm` body; (2) it is open at the bottom with **no snap lip or floor support** to stop the switch from sliding down out of the holder when pressed or pulled by wires; (3) left/right/back/top are solid walls, leaving nowhere for side-protruding `6×6` tact leads (~`6.5–7.9 mm` span) to fit into the `6.3 mm` pocket; (4) `btn_holder` creates a **`50.0 mm²` flat overhang at `z = 28.0`** (plus `22.4 mm²` at `z = 38.2`), omitted from `README.md`'s support list.
- **Evidence:** `print_scan.py /tmp/audit_stl/shell_offset.stl`: `50.0 mm²` flat at `z = 28.0` (`x = -6.6..6.6, y = 38.8..44.7`) and `22.4 mm²` flat at `z = 38.2`.
- **Suggested fix:** Add side lead reliefs, increase depth clearance to `0.2–0.3 mm`, add a bottom retention clip/step (or hot-melt/screw cap), and bevel the underside of `btn_holder` at `45°` down into the shell wall so it prints support-free.

### M10. Gate hub hole (`d = 7.6` around `d = 7.0` hub) leaves an open path from the humid gate chamber to the servo/pod
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L293), [gate](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L313), [check_chamber_sealed](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L445)
- **What is wrong:** Because the gate chamber sits directly above the aquarium opening/lid hole, warm humid air and fine food dust inside the chamber have a continuous `0.30 mm` radial annulus (`7.6 - 7.0`) from `z = 4.3` up to `z = 7.1`, opening directly into the SG90 servo boss pocket (`d = 12.4`) and the electronics pod.
- **Evidence:** `base` line 293 cuts `d = 7.6` through `hub_collar`; `gate` hub is `d = 7.0`; `check_chamber_sealed` explicitly subtracts `d = 7.61` (`line 445`) so the opening passes unchecked.
- **Suggested fix:** Add a labyrinth flange/collar on the gate hub (or recessed step inside `hub_collar`) and tighter radial running clearance (`0.15–0.2 mm`) or an O-ring/felt wiper at the top of `hub_collar`.

### M11. Multiple critical features have walls thinner than `0.8 mm` (`0.50–0.71 mm`)
- **Location:** [servo_posts](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L252-L256), [plate_pocket](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L267), [base](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L283-L284), [auger](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L306-L309)
- **What is wrong & Evidence (measured on `/tmp/audit_stl/*.stl`):**
  1. **`servo_posts` C-wall (`0.55–0.60 mm`)**: `s_case_clear` cuts to within `1.55 mm` of `sv_hole(0/1)` center (`d = 2.0` pilot hole), leaving a **`0.55 mm` nominal (`0.60 mm` measured at `z = 13.0`)** wall from `z = 11.5..14.8` around a self-tapping screw hole—likely to split when screwing in the SG90.
  2. **`PS` screw-tab pocket `-x` wall (`0.60–0.65 mm`)**: `plate_pocket` (`dx = -1.2`, `d = 10.4` -> `6.4 mm` from `PS`) inside the `d = 14` (`r = 7.0`) `offset(2.0) plate2d()` envelope leaves only **`0.65 mm` measured** wall (`z = 2.0..5.7`) into the pod cavity in both `base_offset` (`x = 37.0..37.6`) and `base_straight` (`x = 8.0..8.6`).
  3. **Hook pocket roof (`0.71 mm`)**: `z = 5.19..5.90` at `y = ±4` in `base_offset` and `y = -2.11..+4.3` in `base_straight`.
  4. **Auger socket end-cap (`0.50 mm`)**: `shaft_socket(depth = 8.5)` inside a `9.0 mm` hub leaves **`0.50 mm` measured** (`z = 8.50..9.00`) axial wall before the `d = 4.0` core; pushing the motor shaft slightly deeper breaks into the food path.
- **Suggested fix:** Widen `servo_posts` to `d = 8` (or shift ear posts `0.5 mm` outward from `s_case_clear`), increase `PS` boss diameter (`d = 15`), raise hook pocket roof to `z >= 6.5`, and lengthen the `d = 7.5` auger hub to `10.0 mm` (`1.5 mm` end cap).

### M12. `0.5 mm` nano pellets can jam in the gate chamber (`0.3 mm` top gap) and `v2/stl/` is stale/incomplete
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L53) (`GZ0`, `CH_TOP`), `v2/stl/`
- **What is wrong:**
  1. **Nano-pellet jamming:** `CH_TOP - (GZ0 + GT) = 0.30 mm` above the gate and `0.40 mm` below/around it. `0.5 mm` nano pellets resting on top of the gate inside the `d = 10` drop column sit directly across the `0.30 mm` top shear gap as the gate sweeps open/closed, risking crushed/wedged fragments jamming the SG90.
  2. **Stale & incomplete `v2/stl/`:** `floor_plate_offset.stl`, `floor_plate_straight.stl`, and `spout.stl` are missing from `v2/stl/`, while `base_offset.stl` (`3972 mm³` diff), `base_straight.stl` (`4966 mm³` diff), `shell_offset.stl` (`4755 mm³` diff), `shell_straight.stl` (`8600 mm³` diff), and `gate.stl` (`23.7 mm³` diff) are all stale relative to `feeder_v2.scad`.
- **Suggested fix:** Add a wiper/angled lead-in on the gate leading edge or reduce top clearance to `0.15–0.20 mm` with a sharp scraper edge (or add a thin flexible PTFE/PETG wiper) so `0.5 mm` pellets cannot enter the gap; re-export all `stl/*.stl` including `floor_plate_*` and `spout`.

---

## Minor Issues

### m1. Blind gate-spline press-fit has `0.00 mm` axial bottom clearance and no positive retention
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L43) (`ZC`), [s_spline](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L141), [gate](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L314)
- **What is wrong & Evidence:** `s_spline` tip is at `ZC - 8.4 = 3.40 mm`, and the blind spline socket in `gate` ends at `GZ0 + 1.0 = 3.40 mm` (`0.00 mm` clearance; `audit_checks.py` confirms shifting `s_spline` by `-0.1 mm` creates `1.81 mm³` overlap). Pressing the gate up relies on friction without the SG90 center screw and transmits axial force into the SG90 gearbox and `0.55 mm` servo post walls; in operation, slipping down `0.4 mm` drags on the floor plate. Also the top chamfer (`d2 = 6.1` in `d = 7.0` hub) leaves a `0.45 mm` rim at the hub tip.
- **Suggested fix:** Lower `GZ0` or raise `ZC` by `0.4 mm` (or shorten spline depth inside `gate` by extending hub `0.4 mm` if `s_boss` allows) to give `0.3–0.5 mm` spline-tip clearance, and consider a small collar/step on `floor_plate` directly under the hub (`0.2 mm` gap) to act as an axial stop if the gate ever creeps down.

### m2. `shell` has an internal annular void (`z = 56.4..59`) and difficult-to-remove internal overhangs
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L167-L169) (`ring_solid`), [bayonet_cut](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L206)
- **What is wrong & Evidence:** In `/tmp/audit_stl/shell_offset.stl`: (1) `ring_solid` stops at `r = 46.5`, leaving a hollow annular pocket (`r = 46.44..52.71` at `z = 56.5..58.5`) and a `53.7 mm²` flat overhang at `z = 50.9` where `pod3d` blends into the nose; (2) `bayonet_cut` creates three `107.2 mm²` flat overhangs at `z = 60.4` inside a `1.4 mm` deep undercut groove (`r = 40.5..41.9`) that build-plate tree supports cannot cleanly support without marring the bayonet ceiling.
- **Suggested fix:** Increase `ring_solid` outer radius (or intersect with `outer()` using a `45°` upper chamfer inside `bayonet_cut` at `z = SZ+4.0`), and ensure `ring_solid` overlaps `inner()` cleanly into the nose hull.

### m3. Cover M4 nut slots (`shell_bosses`) have no nut retention during inverted/upright assembly
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L208)
- **What is wrong & Evidence:** Each `7.8 × 4.0 mm` nut slot extends `20 mm` inward toward `(0,0)` at `z = 10.5..14.5` (`0.4 mm` Z clearance over a `3.6 mm` nut) with an open inner mouth (`audit_hardware_screws.py` confirms solid boss ends at `d = -2.5 mm` inward, completely open for `d > 0`). When flipping `shell` right-side-up in Step 5, nuts can slide inward and fall out before the screws engage.
- **Suggested fix:** Add a small `0.3 mm` crush rib or capture pocket (`7.5 mm` width at the slot end) so M4 nuts press-fit lightly into place before inverting the shell.

### m4. Auger has no axial retention in the bore
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L35) (`BORE_X1`), [auger](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L303) (`AUG1`)
- **What is wrong & Evidence:** `AUG1 = OUT + 3`, `BORE_X1 = OUT + 5.5` (`2.5 mm` axial play forward), and the auger slides loosely onto `m_shaft` (`-0.4 mm` to `m_bossf`). Auger rotation/pellets can walk the auger `+2.5 mm` forward, reducing shaft engagement from `7.7 mm` to `5.2 mm` and pulling the seal flange away from the motor end.
- **Suggested fix:** Add a light D-shaft friction rib inside `shaft_socket` or shorten `BORE_X1` to `AUG1 + 0.5` with a small thrust boss at the nose end.

### m5. `btn_tab_thin` (`0.8 mm` wall) and `btn_tab_cut` (`0.6 mm` slot) risk stringing/fusing in PETG
- **Location:** [feeder_v2.scad](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L188-L190)
- **What is wrong:** A `0.6 mm` slot around a `0.8 mm` (2-perimeter) curved flexure tab in PETG frequently bridges with strings on a `0.4 mm` nozzle, requiring knife cleanup without snapping the `0.8 mm` tab.
- **Suggested fix:** Widen the U-slot in `btn_tab_cut` from `0.6 mm` to `0.8–1.0 mm`.

---

## Gaps in the Verification Checks (`scad_checks.sh`, `check_v2.py`, `print_scan.py`)

Even when `check_v2.py` and `scad_checks.sh` report `PASS`, they miss real design failures for the following reasons:

1. **`check_food_sealed` ([feeder_v2.scad:424-426](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L424-L426)) clips out critical regions:**
   - Clips Z to `[CH_TOP + 1.5, FTOP - 1.0]` (`z = 5.8..55.17`), completely skipping the drop-tube collar (`z = 4.3..5.8`) and top 1 mm of the funnel.
   - Subtracts `x < XF + 2.5` (`x = -24.5..-17.0`), hiding the unsealed `0.625 mm` teardrop gap at the auger drive end (`x = -19.1..-17.0`).
   - Still fails in `checks/straight_rim/check_food_sealed.stl` (`48 facets`) despite the README claiming all checks pass.
2. **`check_food_vs_hw` ([feeder_v2.scad:423](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L423)) clips everything behind `AUG0 + 1.0 = -16.5`**, so food leaking past the auger seal flange onto the motor shaft/face/wires is ignored.
3. **`check_chamber_sealed` ([feeder_v2.scad:442-446](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L442-L446)) only tests a `1 mm` band around `gate_sweep2d(0.4)`**, missing the **`47.50 mm³` open hole** where the `straight` hook pocket blows straight through `base` into the electronics pod.
4. **`check_drop_in_hole` ([feeder_v2.scad:438](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L438)) is conditional on `V == "offset"`**, failing to catch that `straight_rim` drops food onto the solid tank lid (`world [29.34, 0.51]`).
5. **`fit_mount_on_rim` ([feeder_v2.scad:449](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/feeder_v2.scad#L449) & [scad_checks.sh:12](file:///Users/joshuaseidel/aquarium-3d-prints/esp32-fish-feeder/v2/scad_checks.sh#L12))** counts `facet` lines in the STL; coplanar `0.00 mm` clearance produces `12 vertices, 0 facets` with a non-2-manifold warning, falsely reporting `PASS`.
6. **`check_v2.py` misses physical assembly and tolerance constraints:**
   - Never checks `X_screws` insertion paths or screwdriver clearance (`MSW` under the fin, `sv_hole(0)` under the funnel).
   - Never tests `X_usb_plug` vs `A_mount`/`A_tank` or `A_jar_adapter` vs `A_tank`.
   - Rigidly translates `X_uln` through the `allow` detent zone without checking whether flexing `+0.3 mm` upward collides with the `+0.2 mm` rail ceiling.
   - Masks the `offset` floor-plate vs closed-gate collision by rotating `gate_ins` to `60°` open during `5b/5c`.
   - Only tests `GLASS_T = 10` without `glass_pad` or clamp screws, missing the `4 mm` / `15 mm` failures.
   - Neither `check_v2.py` nor `print_scan.py` checks for `< 0.8 mm` thin walls, and `print_scan.py` is documented against `stl/*.stl` (which are stale and missing `floor_plate` and `spout`).

---

## Verified OK

The following aspects were independently verified and pass:
- **Spout-to-lid clearance (`offset_rim`):** `A_spout` (`d = 13`, dipping `8 mm` to `z = -8.0`) lands cleanly inside the `d = 19` lid hole (`3.0 mm` radial clearance, `0.00 mm³` overlap with `A_tank`).
- **Gate swing in `offset_glass` and `straight_rim`:** `A_gate` clears `A_base`, `A_plate`, `A_spout`, and `A_tank` (`0.4 mm` bottom, `0.3 mm` top, `0.4 mm` radial clearance), covers the `d = 10` drop at `0°`, and clears it at `60°`.
- **Pod hardware envelope fits (`offset_glass`, `offset_rim`, `straight_rim`):** `motor28`, `sg90`, `uln`, `esp`, `tact`, and `usb_plug` all fit inside `X_inner` without static overlap with `A_base`, `A_shell`, `A_tank`, `A_jar_adapter`, or each other (`usb_plug` vs all parts = `0.00 mm³`).
- **ESP32 keeper ribs & motor stop (`offset_glass`, `straight_rim`):** `esp_keepers` catch the rear edge of `X_esp` with `0.3–0.4 mm` play (`dy = -0.4 mm` hits shell `0.15 mm³`; `dy = +0.3 mm` hits base end-stop `1.20 mm³`), and `motor_stop` blocks the motor from backing out (`dx = -1.0 mm` hits `motor_stop` `109.6 mm³`).
- **Shell-to-base perimeter clearance:** `SC = 0.30 mm` (`dx = 0.20 mm` gives `0.00 mm³` overlap; `dx = 0.35 mm` gives `6.49 mm³` overlap).
- **Jar adapter geometry:** `parts/stl/jar_adapter.stl` matches `v2/stl/jar_adapter.stl` (`41,937.0 mm³`, `[-40.0, -40.0, 0.0]..[41.3, 40.0, 26.0]`).
- **Single-body manifold integrity:** All freshly exported print-pose STLs in `/tmp/audit_stl/` are single closed manifold bodies (`1 body` in `print_scan.py`).
