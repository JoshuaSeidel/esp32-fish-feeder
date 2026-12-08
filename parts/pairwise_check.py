"""Every printed part vs every other, in the assembled position (asm/*.stl). Each pair must not overlap."""
import itertools, sys, numpy as np, trimesh, manifold3d as m3
P = ["mount","core","bay_cover","button_cap","jar_adapter","dispense_body","motor_cap","head_cap","lid_tip","flap","sleeve","auger"]
def man(n):
    t = trimesh.load(f"asm/{n}.stl"); t.merge_vertices()
    return m3.Manifold(m3.Mesh(vert_properties=np.asarray(t.vertices, np.float32), tri_verts=np.asarray(t.faces, np.uint32)))
M = {n: man(n) for n in P}
bad = 0
for n, mm in M.items():
    if mm.status() != m3.Error.NoError: print("mesh not manifold:", n, mm.status()); bad += 1
for a, b in itertools.combinations(P, 2):
    v = (M[a] ^ M[b]).volume()
    if v > 0.5:
        bb = (M[a] ^ M[b]).bounding_box(); bad += 1
        print(f"FAIL {a:14s} x {b:14s} {v:8.2f} mm3  at {np.round(bb[:3],1)}..{np.round(bb[3:],1)}")
print(f"{len(list(itertools.combinations(P,2)))} pairs checked, {bad} problems")
sys.exit(1 if bad else 0)
