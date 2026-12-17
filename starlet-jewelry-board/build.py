#!/usr/bin/env python3
"""Fast frame export: OpenSCAD exports each primitive on its own (no slow CGAL
unions), then manifold3d unions them and cuts the slots/keyholes.
Usage: python3 build.py [extra -D args, e.g. 'name="Emma"']"""
import subprocess, sys, os, tempfile, concurrent.futures as cf
import numpy as np, trimesh, manifold3d as m3d
here = os.path.dirname(os.path.abspath(__file__)); scad = os.path.join(here, "starlet.scad")
extra = sum([["-D", a] for a in sys.argv[1:]], [])
tmp = tempfile.mkdtemp()
def export(part, piece):
    out = os.path.join(tmp, f"{part}_{piece}.stl")
    r = subprocess.run(["openscad", "-D", f'part="{part}"', "-D", f"piece={piece}", *extra, "-o", out, scad],
                       capture_output=True, text=True)
    return out if os.path.exists(out) and os.path.getsize(out) > 200 else None
def to_m(path):
    t = trimesh.load(path, force="mesh"); t.merge_vertices()
    return m3d.Manifold(m3d.Mesh(vert_properties=np.asarray(t.vertices, np.float32), tri_verts=np.asarray(t.faces, np.uint32)))
ids = list(range(0, 40)) + list(range(100, 160)) + list(range(200, 330)) + list(range(400, 450))
with cf.ThreadPoolExecutor(os.cpu_count() or 4) as ex:
    adds = [f for f in ex.map(lambda i: export("frame_add", i), ids) if f]
    cut = export("frame_cut", -1)
print(f"{len(adds)} pieces")
body = m3d.Manifold.batch_boolean([to_m(f) for f in adds], m3d.OpType.Add)
if cut: body = body - to_m(cut)
mesh = body.to_mesh()
trimesh.Trimesh(mesh.vert_properties[:, :3], mesh.tri_verts).export(os.path.join(here, "starlet_frame.stl"))
print("starlet_frame.stl written, volume %.0f cm3" % (body.volume()/1000))
