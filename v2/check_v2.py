#!/usr/bin/env python3
"""Fit + assembly-path checker for feeder_v2 (manifold3d booleans on the exported STLs).

usage: ~/.venvs/cad/bin/python check_v2.py asm/offset_rim  [--sdir -1 --out 73.02 --sy 15]
Static: every printed part vs every other printed part, vs every hardware piece, vs the tank.
Paths: each part moved along its real assembly path in small steps against what is already installed.
A result is a FAIL if any overlap volume > TOL mm^3.  Snap lips are reported separately (expected).
"""
import sys, json, math, argparse
import numpy as np, trimesh, manifold3d as m3

ap = argparse.ArgumentParser(); ap.add_argument("dir"); ap.add_argument("--sdir", type=float, default=-1)
ap.add_argument("--out", type=float, required=True); ap.add_argument("--sy", type=float, default=15.0); ap.add_argument("--open", type=float, default=60.0); ap.add_argument("--slide", type=float, default=1.2)
a = ap.parse_args(); D = a.dir
TOL = 0.05

def load(n):
    import os
    if not os.path.exists(f"{D}/{n}.stl"): return None
    t = trimesh.load(f"{D}/{n}.stl", force="mesh")
    if len(t.faces) == 0: return None
    return m3.Manifold(m3.Mesh(vert_properties=np.asarray(t.vertices, np.float32), tri_verts=np.asarray(t.faces, np.uint32)))

def U(*ms):
    ms = [m for m in ms if m is not None]
    out = ms[0]
    for m in ms[1:]: out = out + m
    return out

def ov(x, y):
    r = x ^ y
    v = r.volume()
    if v <= TOL: return 0.0, None
    b = r.bounding_box()
    return v, [round(c, 1) for c in b]

import re
EC = {k: float(v) for k, v in re.findall(r"(\w+) = ([-\d.e]+)", "OUT" + open(f"{D}/A_base.log").read().split("ECHO: OUT")[1].split("\n")[0])}
SL = math.radians(EC["SLOPE"]); CU, SU = math.cos(SL), math.sin(SL)   # auger axis direction (local): (cos, 0, -sin) = downhill toward the drop
P = {n: load(n) for n in ["A_shell", "A_base", "A_auger", "A_gate", "A_plate", "A_spout", "A_jar_adapter", "A_mount"]}
LID = load("A_lid")   # rim only: the removable lid (lies in the rim bracket, under the raised feeder)
P = {n: m for n, m in P.items() if m is not None}   # straight: no spout (flush outlet in the plate)
H = {n: load(n) for n in ["X_can", "X_ears", "X_box_bot", "X_lead", "X_m3", "X_shaft", "X_bossf", "X_sv_case", "X_sv_ears",
                          "X_sv_boss", "X_sv_spline", "X_sv_cable", "X_uln", "X_uln_plugs", "X_esp", "X_tact", "X_screws", "X_usb_plug"]}
TANK = load("A_tank")
motor = U(*[H[k] for k in ["X_can", "X_ears", "X_box_bot", "X_shaft", "X_bossf"]])
servo = U(*[H[k] for k in ["X_sv_case", "X_sv_ears", "X_sv_boss", "X_sv_spline", "X_sv_cable"]])
fails = []; notes = []

def rec(name, v, bb, expect=None):
    ok = v == 0.0
    line = f"{'PASS' if ok else 'FAIL'}  {name}" + ("" if ok else f"   {v:.2f} mm3 at {bb}")
    print(line)
    if not ok: fails.append(line)

# ---------- islands ----------
print("== one solid per printed part ==")
for n, m in P.items():
    k = len(m.decompose())
    rec(f"{n} is one body ({k})", 0.0 if k == 1 else 1.0, None)

# ---------- static ----------
print("== static: printed vs printed ==")
names = list(P)
for i in range(len(names)):
    for j in range(i + 1, len(names)):
        v, bb = ov(P[names[i]], P[names[j]]); rec(f"{names[i]} x {names[j]}", v, bb)
print("== static: printed vs hardware (shaft/spline sit in their sockets, screws in their holes) ==")
for n, m in P.items():
    for h, hm in H.items():
        if h == "X_usb_plug" and n not in ("A_shell", "A_base"): continue
        if n == "A_shell" and h == "X_tact":   # 0.1 mm crush ribs grip the switch body (designed press fit): nothing else may touch
            r = m ^ hm; zone = m3.Manifold.cube([0.4, 0.6, 7.3]).translate([-3.15, 41.35, 30.9])
            zone = zone + zone.translate([6.0, 0, 0]); cv = (r ^ zone).volume(); r = r - zone
            if cv > TOL: print(f"SNAP  A_shell x X_tact   crush ribs: {cv:.2f} mm3 (expected)")
            v = r.volume(); rec(f"{n} x {h} (outside the crush ribs)", v if v > TOL else 0.0, [round(c, 1) for c in r.bounding_box()] if v > TOL else None); continue
        v, bb = ov(m, hm); rec(f"{n} x {h}", v, bb)
print("== static: hardware vs hardware ==")
groups = {"motor": motor, "lead": H["X_lead"], "servo": servo, "uln": U(H["X_uln"], H["X_uln_plugs"]), "esp": H["X_esp"], "tact": H["X_tact"], "screws": H["X_screws"]}
gk = list(groups)
for i in range(len(gk)):
    for j in range(i + 1, len(gk)):
        v, bb = ov(groups[gk[i]], groups[gk[j]]); rec(f"{gk[i]} x {gk[j]}", v, bb)
print("== static: tank ==")
for n in [k for k in ["A_shell", "A_base", "A_gate", "A_plate", "A_spout", "A_mount"] if k in P]:
    v, bb = ov(P[n], TANK); rec(f"{n} x tank", v, bb)

# ---------- paths ----------
def path(name, moving, obstacles, moves, allow=None):
    """allow = (label, [xmin,ymin,zmin,xmax,ymax,zmax]) : a deliberate snap/detent zone. Contact inside it is
    reported as SNAP (expected); any contact outside it is still a FAIL."""
    obs = U(*obstacles); worst = (0.0, None, None); snap = (0.0, None)
    if allow:   # one box or a list of boxes
        bxs = allow[1] if isinstance(allow[1][0], (list, tuple)) else [allow[1]]
        zone = U(*[m3.Manifold.cube([b[3 + i] - b[i] for i in range(3)]).translate(b[:3]) for b in bxs])
    for mv in moves:
        mm = mv(moving)
        hit = mm ^ obs
        if allow:
            sv = (hit ^ zone).volume()
            if sv > snap[0]: snap = (sv, mv.__doc__)
            hit = hit - zone
        v = hit.volume()
        if v > TOL and v > worst[0]: worst = (v, [round(c, 1) for c in hit.bounding_box()], mv.__doc__)
    if allow and snap[0] > TOL:
        notes.append(f"{name}: {allow[0]} engages, {snap[0]:.2f} mm3 at {snap[1]}")
        print(f"SNAP  {name}   {allow[0]}: {snap[0]:.2f} mm3 (expected)")
    rec(name + (f"  [worst at {worst[2]}]" if worst[0] else ""), worst[0], worst[1])

def T(dx, dy, dz):
    f = lambda m: m.translate([dx, dy, dz]); f.__doc__ = f"d=({dx:.2f},{dy:.2f},{dz:.2f})"; return f
def R(cx, cy, deg):
    f = lambda m: m.translate([-cx, -cy, 0]).rotate([0, 0, deg]).translate([cx, cy, 0]); f.__doc__ = f"rot {deg:.0f}"; return f
def RX(cy, cz, deg):   # tilt about a line along x
    f = lambda m: m.translate([0, -cy, -cz]).rotate([deg, 0, 0]).translate([0, cy, cz]); f.__doc__ = f"tilt {deg:.1f}"; return f
def steps(a0, a1, s): n = max(1, int(abs(a1 - a0) / s)); return [a0 + (a1 - a0) * i / n for i in range(n + 1)]

print("== assembly paths (in build order) ==")
base, shell, auger, gate, jar, mount, plate = (P[k] for k in ["A_base", "A_shell", "A_auger", "A_gate", "A_jar_adapter", "A_mount", "A_plate"])
floorp = plate
SP = P.get("A_spout")   # offset: funnel spout, pushed up into the plate from below and twisted to lock (after the plate is on)
def A(s, z=0.0):   # move s mm along the (sloped) auger axis, plus z straight up
    f = lambda m: m.translate([s * CU, 0, -s * SU + z]); f.__doc__ = f"axis {s:.2f}, up {z:.2f}"; return f
path("1 auger slides down the sloped tube from the motor end", auger, [base], [A(s) for s in steps(-95, 0, 0.5)])
# motor: set down at the back edge (22 mm behind; clears the funnel flare) its final spot (bottom wire box into the floor notch), then slid +x onto the auger
path("2 motor lowered behind its seat", motor, [base, auger], [A(-30, z) for z in steps(60, 0, 0.25)])
path("3 motor slid down the axis onto the auger (shaft into socket, ears under hooks)", motor, [base, auger], [A(s) for s in steps(-30, 0, 0.1)])
if a.sdir < 0:
    path("4 servo lowered onto its posts (spline through the floor)", servo, [base, auger, motor], [T(0, 0, z) for z in steps(60, 0, 0.25)])
else:   # straight: servo sits under the funnel flare -> set down beside the nose (+y), slid in sideways at 8 mm (between the two screw posts), pressed down
    path("4a servo set down beside the nose", servo, [base, auger, motor], [T(0, 25, z) for z in steps(60, 8, 0.25)])
    path("4b servo slid in sideways under the funnel flare", servo, [base, auger, motor], [T(0, y, 8) for y in steps(25, 0, 0.1)])
    path("4c servo pressed down onto its posts", servo, [base, auger, motor], [T(0, 0, z) for z in steps(8, 0, 0.1)])
path("5 gate pressed up onto the spline from underneath", gate, [base, motor], [T(0, 0, z) for z in steps(-20, 0, 0.1)])
path("5b floor plate + spout pushed up (1.2 mm short of home), gate CLOSED", floorp, [base, motor, gate], [T(-a.slide, 0, z) for z in steps(-30, 0, 0.25)])
path("5c floor plate slid onto its hook ledge", floorp, [base, motor, gate], [T(x, 0, 0) for x in steps(-a.slide, 0, 0.05)])
if SP is not None:
    path("5d spout funnel pushed up from below (lugs in the notches)", R(a.out, 0, -90)(SP), [base, plate, gate], [T(0, 0, z) for z in steps(-40, 0, 0.25)])
    path("5e spout twisted 90 deg to lock", SP, [base, plate, gate], [R(a.out, 0, d) for d in steps(-90, 0, 1)])
    v, bb = ov(R(a.out, 0, 8)(SP), plate); rec("5f spout lock has a hard stop (8 deg past lock must hit the plate)", 0.0 if v > 0.3 else 1.0, bb)
    v, bb = ov(T(0, 0, -0.5)(R(a.out, 0, -45)(SP)), plate); rec("5g locked lugs hold the spout (half-twisted spout pulled 0.5 down must hit)", 0.0 if v > 0.3 else 1.0, bb)
path(f"6 gate swings 0-{a.open:.0f} deg inside the closed chamber", gate, [base, floorp, TANK], [R(a.out, a.sy, a.sdir * d) for d in steps(0, a.open, 1)])
# boards (shell not on yet): ULN dropped straight down into its end slots; ESP set down 2.2 mm back, then slid under its end lip
UX0, UY, UZ0, UW, UH = EC["UX0"], EC["UY"], EC["UZ0"], EC["ULNW"], EC["ULNH"]
PIV = (UY + 1.6, UZ0)   # ULN bottom-back edge on the ledge; the board leans back (top out over the front edge) and swings in
def lean(d, z=0.0):
    r = RX(*PIV, -d); f = lambda m: r(m).translate([0, 0, z]); f.__doc__ = f"lean back {d:.0f}, up {z:.1f}"; return f
BUMPS = ("0.5 mm snap bumps", [[UX0 - 0.6, UY + 1.5, UZ0 + 3.5, UX0 + 0.6, UY + 4.9, UZ0 + 13], [UX0 + UW - 0.6, UY + 1.5, UZ0 + 3.5, UX0 + UW + 0.6, UY + 4.9, UZ0 + 13]])
ULNP = U(H["X_uln"], H["X_uln_plugs"])   # plugs may already be on: check with the plug zone too
def slide_in(y):
    r = lean(20, 4); f = lambda m: r(m).translate([0, y, 0]); f.__doc__ = f"lean back 20, up 4, out {y:.1f}"; return f
path("7a ULN2003 (plugged) slid in from the open front, leaning back 20 deg, 4 mm up", ULNP, [base, motor, servo, auger], [slide_in(y) for y in steps(40, 0, 0.25)], allow=BUMPS)
path("7a2 ... set down onto its ledge", ULNP, [base, motor, servo, auger], [lean(20, z) for z in steps(4, 0, 0.1)], allow=BUMPS)
path("7b ULN2003 swung upright (top corners click past the bumps)", ULNP, [base, motor, servo, auger], [lean(d) for d in steps(20, 0, 0.25)],
     allow=("0.5 mm snap bumps", [[UX0 - 0.6, UY + 1.5, UZ0 + 3.5, UX0 + 0.6, UY + 4.9, UZ0 + 13], [UX0 + UW - 0.6, UY + 1.5, UZ0 + 3.5, UX0 + UW + 0.6, UY + 4.9, UZ0 + 13]]))
v, bb = ov(lean(4)(H["X_uln"]), base); rec("7c snaps hold it (ULN leaning back 4 deg must hit the bumps)", 0.0 if v > 0.05 else 1.0, bb)
path("8 ESP32 slid in flat along its grooves from outside the wall (before the shell and mount)", H["X_esp"], [base, motor, servo, H["X_uln"], plate], [T(0, y, 0) for y in steps(-30, 0, 0.1)])
v, bb = ov(T(0, 0, 0.5)(H["X_esp"]), base); rec("8c grooves hold it (ESP32 lifted 0.5 must hit the lips)", 0.0 if v > 0.05 else 1.0, bb)
path("9 tact switch pushed up into the cover's holder", H["X_tact"], [shell], [T(0, 0, z) for z in steps(-30, 0, 0.1)],
     allow=("0.1 mm crush ribs", [-3.4, 41.35, 20.0, 3.4, 41.95, 39.0]))
path("10 cover lowered onto the base (everything installed)", U(shell, H["X_tact"]), [base, motor, servo, H["X_uln"], H["X_uln_plugs"], H["X_esp"], auger, gate], [T(0, 0, z) for z in steps(90, 0, 0.25)])
path("11 mount brought up under the base", mount, [base, shell, gate, floorp], [T(0, 0, z) for z in steps(-40, 0, 0.25)])
feeder = U(base, shell, gate, floorp, mount, SP)
path("12 whole feeder lowered onto the tank", feeder, [TANK], [T(0, 0, z) for z in steps(80, 0, 0.25)])
path("13 jar adapter pushed into the socket (lugs in the slots)", jar, [shell, base], [T(0, 0, z) for z in steps(30, 0, 0.1)])
path("14 jar adapter twisted 60 deg clockwise to lock", jar, [shell, base], [R(0, 0, d) for d in steps(0, -60, 1)])
v, bb = ov(R(0, 0, -68)(jar), U(shell, base)); rec("14b bayonet has a hard stop (8 deg past lock must hit)", 0.0 if v > 1.0 else 1.0, bb)
v, bb = ov(R(0, 0, 15)(jar), U(shell, base)); rec("14c wrong-way twist is blocked (15 deg anticlockwise must hit)", 0.0 if v > 1.0 else 1.0, bb)
v, bb = ov(H["X_usb_plug"], U(shell, base)); rec("15 USB-C plug goes in through the cover", v, bb)

# ---------- the lid must come out with the feeder in place (it lies in the rim bracket under the raised pod) ----------
if LID is not None:
    ca, sa = math.cos(math.radians(EC["ANG"])), math.sin(math.radians(EC["ANG"]))
    Lw = np.array([[ca, sa, 0, 0], [-sa, ca, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) @ np.array([[1, 0, 0, -EC["JCX"]], [0, 1, 0, -EC["JCY"]], [0, 0, 1, -EC["LIFT"]], [0, 0, 0, 1]])   # world -> local
    def W(M, doc):   # a world-frame motion applied to a local-frame part
        K = Lw @ M @ np.linalg.inv(Lw); f = lambda m: m.transform(K[:3, :]); f.__doc__ = doc; return f
    def Wt(dx, dz): return np.array([[1, 0, 0, dx], [0, 1, 0, 0], [0, 0, 1, dz], [0, 0, 0, 1]], float)
    def Wy(deg):     # lift the far (+x) edge: rotate about the lid's back top edge (world x = 0, z = 0, along y)
        t = math.radians(deg); return np.array([[math.cos(t), 0, -math.sin(t), 0], [0, 1, 0, 0], [math.sin(t), 0, math.cos(t), 0], [0, 0, 0, 1]])
    feeder_all = U(base, shell, gate, floorp, mount, jar, SP)
    path("16 lid lifts straight up 20 mm under the feeder", LID, [feeder_all], [W(Wt(0, z), f"lift {z:.1f}") for z in steps(0, 20, 0.25)])
    path("17 lid front tilted up 10 deg about its back edge (spout tip 4 mm above the lid)", LID, [feeder_all], [W(Wy(d), f"tilt {d:.1f}") for d in steps(0, 10, 0.25)])
    path("18 lid pulled out forward while tilted", LID, [feeder_all], [W(Wt(x, 0) @ Wy(10), f"tilt 10, pull {x:.0f}") for x in steps(0, 150, 1)])
    v, bb = ov(LID, U(base, shell, gate, floorp, mount)); rec("19 lid in place clears the feeder", v, bb)
    v, bb = ov(W(Wt(0, 27), "x")(LID), U(base, shell, gate, floorp)); rec("19b negative control: lid lifted 27 mm (past the 25 mm gap) must hit the pod", 0.0 if v > 1.0 else 1.0, bb)

print("\nSUMMARY:", "ALL PASS" if not fails else f"{len(fails)} FAIL")
for n in notes: print("note:", n)
json.dump({"fails": fails, "notes": notes}, open(f"{D}/check_result.json", "w"), indent=1)
sys.exit(1 if fails else 0)
