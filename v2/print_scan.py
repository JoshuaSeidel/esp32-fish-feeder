#!/usr/bin/env python3
"""Printability scan of print-pose STLs: bodies, bed contact, and every overhang region (>45 deg from vertical,
not on the bed), grouped into connected patches with area, z and size so each one gets a deliberate decision."""
import sys, numpy as np, trimesh
for f in sys.argv[1:]:
    t = trimesh.load(f, force="mesh"); z0 = t.bounds[0][2]
    bodies = len(t.split(only_watertight=False))
    n = t.face_normals; c = t.triangles_center
    bed = (np.abs(c[:, 2] - z0) < 0.05) & (n[:, 2] < -0.99)
    over = (n[:, 2] < -0.7072) & ~bed
    print(f"\n{f}: {bodies} body(s), size {np.round(t.extents,1).tolist()}, bed contact {t.area_faces[bed].sum():.0f} mm2, volume {t.volume/1000:.1f} cm3 (~{t.volume/1000*1.27:.0f} g solid PETG)")
    idx = np.where(over)[0]
    if not len(idx): print("  no overhangs"); continue
    adj = t.face_adjacency; m = over[adj[:, 0]] & over[adj[:, 1]]
    g = trimesh.graph.connected_components(adj[m], nodes=idx)
    rows = []
    for comp in g:
        comp = np.asarray(comp); a = t.area_faces[comp].sum()
        if a < 0.5: continue
        b0 = t.triangles[comp].reshape(-1, 3).min(0); b1 = t.triangles[comp].reshape(-1, 3).max(0)
        flat = (n[comp, 2] < -0.99).mean()
        rows.append((a, b0, b1, flat))
    for a, b0, b1, flat in sorted(rows, key=lambda r: -r[0])[:25]:
        print(f"  {a:7.1f} mm2  z {b0[2]-z0:5.1f}-{b1[2]-z0:5.1f}  x {b0[0]:6.1f}..{b1[0]:6.1f}  y {b0[1]:6.1f}..{b1[1]:6.1f}  ({'flat' if flat>0.8 else 'sloped'})")
