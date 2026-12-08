# ESP32 fish feeder – v2 (raised pod + nose, sloped auger, servo gate in a closed chamber)

**Status (2026-12-08): v2 offset/rim is being test-printed. Base v2d (slide-in ESP32 holder) fits; the shell is printing. Water- and food-contact parts (floor plate, spout, gate, rim mount) print in aquarium-safe PETG; dry internal parts (base, shell) can use any PETG.**

Source: `feeder_v2.scad`. It is one file.

**Layout (2026-12-06 raise):** the pod does not lie on the lid.
- **Lift:** its underside sits `LIFT = 25` mm above the lid and rim top, carried by a riser on the mount. The riser stands only inside the lid's square notch.
- **Slope:** the auger runs `SLOPE = 10`° downhill from under the jar to the drop, so food and any moisture run away from the motor. The motor end is the high end.
- **Motor:** it hangs below its shaft so it clears the funnel. Its can centre is at the same height in both layouts.
- **Spout (offset):** a funnel spout runs from the gate outlet down to **4 mm above** the lid hole. It never enters the hole, so the lid can still tip and slide out.
  - Outside, it tapers from 20 mm at the pod to 16 mm at the tip. The 2 mm tip wall has a drip chamfer, so it isn't a thin edge that stays wet.
  - The bore widens from 10.6 to 12 mm toward the tip, so the 10 mm pellet stream never touches the wet tip and clogs.
  - It pushes up into the floor plate from below and twists 90° to a hard stop. That's a hidden twist-lock, removable for cleaning. A test print fitted (2026-12-06).
- **Smooth, minimal cover (2026-12-06):**
  - A low rounded body and nose at servo height.
  - A 45° shoulder that hugs the funnel up to a rounded jar collar.
  - No hull-blended wedge over the nose.
  - The funnel (50° walls) opens straight into an open trough over the auger instead of sitting on a closed tube.
  - The pod is 64 mm tall (it was 77). A source assertion keeps the funnel slot inside the bore, so there's no ledge for pellets.
- **Lid removal:** the lid stays removable with the feeder in place. It can lift straight up, or be tipped up at the far edge and pulled out (verified, see below).
- `V` selects the drop:
  - `"offset"`: a long nose puts the outlet 25 mm above the 75g lid hole.
  - `"straight"`: drops just in front of the jar through a flush outlet. **Straight needs open water under the outlet**, so an open-top tank or a hole cut in the lid there. On the 75g lid the outlet would land on solid lid, so use offset there.
- `MOUNT` selects the mount: `"rim"` is the 75g rim plus the square opening; `"glass"` clamps rimless glass 4–15 mm thick.
- `PART` selects a print part, an assembled part (`A_*`), a hardware envelope (`X_*`) or a check.

## Verification (all four V × MOUNT combinations pass)
| Script | What it proves |
|---|---|
| `./export.sh V MOUNT` | Exports every part and hardware piece in its assembled position to `asm/V_MOUNT/`. |
| `python check_v2.py asm/V_MOUNT --out <OUT> --sdir <±1>` | Static: each printed part is one solid. It checks every part against every other, against all the hardware and against the tank. Paths: it then moves each part along its real assembly motion in small steps against what is already installed. Deliberate press fits and detents (button crush ribs, ULN2003 snap bumps) are reported as SNAP; any other contact is a FAIL. Use offset `--out 73.0175 --sdir -1` and straight `--out 30 --sdir 1`. |
| `./scad_checks.sh V MOUNT` | Each check must render empty. |
| `python print_scan.py stl/*.stl` | Bodies, bed contact, and every overhang region with its size and height. |

**What the assembly paths cover:**
- The auger sliding down the 10° tube, and the motor lowered then slid down the axis onto it.
- **The lid coming out with the feeder in place (rim):** lifted straight up 20 mm; far edge tipped up 10° about its back edge (clearing the spout tip); then pulled 150 mm out while tipped. A negative control (lid lifted 27 mm, past the 25 mm gap) must hit the pod.
- The floor plate going on with the gate **closed**.
- The ULN2003 board (with its plug zone) slid in from the open front leaning back 20°, set on its ledge, swung upright past its snap bumps; a control (board tipped back 4°) must hit the bumps.
- The ESP32 set down behind its seat and slid under its end lip; the USB-C plug entering through the cover.
- The jar adapter twisting 60° clockwise to lock.
- The twist stops: the adapter can't over-turn or turn the wrong way.

**What `scad_checks.sh` checks:**
- Auger socket sealed from the food.
- Auger seal flange covers the whole bore with at least 0.5 mm of overlap (a negative control shows the old flange fails).
- No hardware in the food space.
- Food path sealed by a 1 mm solid band, from the gate chamber up to the adapter.
- Gate chamber, hub groove and hook pocket sealed from the pod.
- Hardware (including the motor lead and the ULN plug zone) inside the cover; the ESP32 corners and USB-C sit in the relieved back wall.
- Square opening covered.
- Drop over the lid hole (offset), and falling food misses the rim, glass and lid.
- Screwdriver room above every servo screw and behind both motor ear screws.
- Fin in the square.
- Gate covers the drop with 2.5 mm overlap when closed and clears it when open.
- Plate covers the chamber.
- Button at rest.
- Mount on the rim.

**Assertions in the source:**
- The glass clamp really reaches 4 and 15 mm glass.
- The worst-case auger seal gap stays under the 0.5 mm pellet.

## Print (PETG, black; tests on slot 2C)
| File | Orientation | Supports |
|---|---|---|
| `shell_offset` / `shell_straight` | Upright, open bottom on the bed. | Tree, build plate only: under the body roof ring round the shoulder, the nose roof, the 3 screw bosses and the back notch. The socket ring, bayonet groove and button holder all have 45° undersides. |
| `base_offset` / `base_straight` | Floor down. | Tree, build plate only: in the mount-plate pocket and under the gate-chamber ceiling (chamber, hub groove, hook pocket). Counterbores have a 0.25 mm sacrificial membrane that the screw pierces. |
| `floor_plate_offset` / `floor_plate_straight` | Flat, top up. | None. The hook lip has a 45° underside; the counterbore has a 0.25 mm membrane. |
| `spout` (offset only) | Standing on its tip. 5 mm brim. | None. The lug undersides are 1.7 mm. |
| `auger_offset` / `auger_straight` | Standing on the seal flange. | None. |
| `gate` | Flat, labyrinth ring up. | None. |
| `mount_rim` / `mount_glass` | On its end, so the clamp's U-profile lies in every layer. The 25 mm riser's screw pockets are teardrops pointing up. | None. |
| `thumbscrew` ×2 (rim), `glass_pad` ×2 (glass) | Flat. | None. |
| `jar_adapter` | Already printed and proven. | None. |

## Buy
28BYJ-48 5 V stepper + ULN2003 board · SG90 servo (kit screws) · ESP32-C3 SuperMini · 6×6×5 mm tact switch · USB-C 5 V 2 A supply.

Screws and nuts:
- **Cover:** 3× M4×16 from underneath into nuts pushed into snug slots in the cover bosses.
- **Floor plate:** 1× M4×16 from underneath into a nut dropped into the base boss. The spout needs no screws.
- **Mount:** 2× M4×16 from under the fin, up through 37 mm deep pockets in the fin and riser (the heads seat 5 mm under the riser top), into nuts dropped into the base bosses. Use a long hex key.
- **Rim mount:** 2× M4×16 thumbscrews into nuts in the outer leg.
- **Glass mount:** 2× M4×25 with the printed glass pads (fits 4–15 mm glass).
- **Motor:** 2× M3×10 (M3×8 also works) through the ears from behind, into M3 nuts dropped into the two ear blocks from the top.
- **Total:** 8 M4 nuts, 2 M3 nuts.

## Assembly order (exactly the motions the checker verifies)
1. **Auger.** Slide the auger down into the sloped tube from the motor end until its seal flange stops at the step. The flange covers the whole bore, so pellets can't reach the motor side.
2. **Motor.**
   - Drop an M3 nut into each ear block (slot open at the top).
   - Set the motor down about 30 mm up the axis behind its seat (that clears the funnel flare), can underneath, blue wire box pointing down into the open floor notch. Slide it down the 10° axis: the shaft enters the auger socket and both ears land flat on the blocks.
   - Fit the 2 M3×10 from behind each ear (head beside the can, screwdriver along the axis from the back, cover off).
   - Lead: it leaves the box straight down (6 mm to the floor), then runs forward along the floor channel on the button side of the tube. Coil the spare length on the open floor in front of the motor.
3. **Servo.**
   - **Offset:** lower it shaft-down onto its two posts, with the spline through the floor, and fit both SG90 kit screws.
   - **Straight:** set it down in front of the nose, slide it in sideways about 8 mm up, then press it down. The ear under the funnel drops onto a printed peg; fit the one kit screw in the other ear.
4. **Gate.** With the servo at its closed position, press the gate up onto the spline from underneath. Its ring enters the groove in the chamber ceiling.
5. **Floor plate.**
   - Push it up about 1.2 mm short of home, with the gate closed.
   - Slide it toward the nose so its hook goes over the ledge.
   - Fit the M4×16 from underneath.
   - **Offset:** push the funnel spout up into the plate's round hole with its two lugs in the notches. Viewed from underneath, twist it clockwise a quarter turn to the stop.
6. **ULN2003 (stands upright against the front wall, parts facing the middle).** The funnel flare is above it, so it goes in from the open front (cover off):
   - Plug the motor lead and the dupont jumpers in first (there is an 11.5 mm clear zone in front of the board for them).
   - Hold it with its top leaning out about 20° over the front edge and set its bottom edge on the floor ledge, against the low sill.
   - Swing the top in until the board meets the two front stops; its ends click past the two small bumps on the side posts.
7. **ESP32.**
   - Solder its wires (ULN jumpers, servo, button). Joints underneath get 3.5 mm of air; the board only rests on its two ends and a centre rib between the pin rows.
   - Route the wires from the ULN/servo/button side through the window under the auger tube.
   - Set it down 2 mm behind its seat with the USB-C at the back, then slide it forward under the lip at the far end. The USB-C mouth ends 0.8 mm inside the cover's outer skin.
8. **Cover.**
   - Push the 3 nuts into the cover's slots (a snug 7.4 mm fit, like the base's hex pockets) until they stop over the screw holes.
   - Push the tact switch up into its holder; the legs pass through the back-plate slots and crush ribs hold it.
   - Lower the cover onto the base. Its back wall is relieved round the ESP32's rear corners (holding them down) and round the USB-C; the base closes the wall under the plug slot. A rib behind the motor stops it backing out.
   - Fit the 3 cover screws from underneath.
9. **Mount, on the bench.** Put the mount under the feeder and fit the 2 M4×16 from under the fin. Do this **before** it goes on the tank: once it's on, the fin is inside the lid opening and those screws can't be reached.
10. **On the tank.** With the thumbscrews backed out, lower the whole feeder straight down over the rim (fin into the square opening; on offset the spout tip ends up 4 mm over the lid hole). Then tighten the thumbscrews from outside the tank.
    - **Lid:** it stays free. Lift it straight up, or tip its far edge up and pull it out; the riser sits in the lid's notch and the pod is 25 mm above.
11. **Jar.** Screw the jar into the adapter. Push the adapter into the cover socket and twist it 60° **clockwise** until it hits the stop. That is also the jar's tightening direction.

Firmware note: open the gate, run the auger, wait for the food to fall, then close the gate. The chamber gap above the gate is 0.3 mm, so the gate should not close on pellets.

## Fixes from the independent (Gemini/Antigravity) audit, 2026-12-06
Report: `audit/gemini_audit.md`.

**Blockers:**
- **Straight floor plate (B1, B2):** the plate now has a solid pad under its hook, which was hanging almost unattached. A closed 1.6 mm boss covers the hook pocket, which had opened into the pod. The chamber-seal check now covers the hook pocket too.
- **Funnel wall (B3):** the straight variant's plate-screw nut pocket cut into the funnel wall; it now stops at the boss top.
- **Straight drop on the 75g lid (B4):** straight is defined as an open-water drop, and a new check proves the falling food misses the rim, glass and lid.
- **Mount screws (B5):** the mount is screwed on at the bench before the feeder goes on the tank (assembly steps 9–10).
- **Auger seal (B6):** the old 10.2 mm flange left 0.6 mm gaps in the bore's top corners. A 12.6 mm flange now runs 0.15 mm off a step, so the worst-case gap is 0.35 mm. The step also stops the auger walking forward.

**Major:**
- **Glass clamp (M1):** the throat was 15.5 mm, which with the pad only fitted glass up to 10.5 mm. It is now 20.5 mm with M4×25 screws, for 4–15 mm glass.
- **Rim slot (M2):** the 18.8 mm slot is kept because it is copied from the v11 mount that already fits. The check is now robust to touching faces.
- **Plate vs. closed gate (M3):** the plate hit the closed gate on the way in. The hook moved 1 mm out (the offset nose is 1 mm longer), and the checker now fits the plate with the gate closed.
- **Hook lip (M4):** 45° underside, with a matching ledge chamfer.
- **Jar twist-lock (M5):** the bayonet was a full 360° ring with no stop. It is now three 73° arcs with a hard stop and a 45° ceiling.
- **ULN2003 detent (M6):** it was 0.3 mm high inside a 0.2 mm gap. Now the detent is 0.2 mm with 0.3 mm of room and a ramped entry side. The rail lips are 0.7 mm flat then 45°.
- **ESP32 slot (M7):** 0.07 mm of play became 0.3 mm, and the pad has pin-row channels.
- **Straight servo screw (M8):** the screw under the funnel had no screwdriver room, so that ear now sits on a printed peg.
- **Button (M9):** crush ribs, leg slots, 45° holder underside, and a 0.8 mm flexure slot.
- **Gate hub (M10):** a labyrinth ring and groove block the damp-air path from the chamber, round the hub, into the pod.
- **Thin walls (M11):** servo-post walls 0.8 mm; walls round the screw tab and the hook-pocket roof 1.6 mm; auger end cap 1.5 mm.

**Minor:**
- **Spline (m1):** 0.3 mm clear under the spline tip.
- **Shell top ring (m2):** 45° underside all round.
- **Nut retention (m3):** the cover nut slots are a snug 7.4 mm, the proven hex-pocket fit.

**Found while fixing:** the cover nut slots ended *at* the screw, so a nut could never centre on it and the cover screws would have missed. The slots now run 4.4 mm past the screw.

## Still open
- **v2c (after the v2b fit test, 2026-12-07):**
  - The ULN2003 was loose. Its posts are now 0.1 mm off the board ends (was 0.3). The front stops, sill and snap bumps are about 0.05 mm off the board faces.
  - The motor cradle's bottom bar is removed. The floor notch under the can is now ±9 mm wide and runs out through the front of the cradle, so nothing under the can stops the motor sliding fully home.
  - The ESP32 had nothing holding it. It now has full-length side walls 0.15 mm off the PCB edges and a full-width brace at the far end, with a 0.9 mm lip over the PCB end. It still drops in 2.2 mm toward the USB wall, then slides forward under the lip.
- **v2d ESP32 holder (2026-12-08):** the v2c side walls and snap coupons all failed. The holder is now the slide-in groove from fit-test coupon #3 (`test_print/esp_coupon/esp_slide_coupon.scad`): 1.4 mm slot, 0.5 mm ledge and lip on each long edge, 0.15 mm side gap. The board slides in flat from the USB end before the shell and mount go on. Only two corner stops close the far end, so wires from under the board run straight out the back. The board length is corrected to 22.52 mm.
- Which side of the 28BYJ-48 the blue wire box is on. Room is reserved top and bottom.
- Jar body size. The renders show an approximate jar; only the 68.5 mm neck is measured.
- Lid height relative to the rim (assumed flush with the rim top; the 25 mm lift is measured from there).
- Real ESP32-C3 SuperMini PCB thickness. The model uses 1.0 mm; the slot takes up to 1.3 mm.
