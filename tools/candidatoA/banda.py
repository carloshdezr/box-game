# Banda roja de la frente, ajustada a la cabeza del A (coordenadas de la malla de la cabeza = Roblox, Y arriba).
import bpy, bmesh, math, os, sys, json
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
A = "C:/Users/Carlos/AppData/Local/Temp/claude/s/469310093874/scratchpad/A"
bpy.ops.wm.read_factory_settings(use_empty=True)
vs, fs = [], []
for line in open(os.path.join(A, "mesh", "Head.obj")):
    p = line.split()
    if p and p[0] == "v": vs.append(Vector([float(x) for x in p[1:4]]))
    elif p and p[0] == "f": fs.append([int(q.split("/")[0]) - 1 for q in p[1:]])
bvh = BVHTree.FromPolygons(vs, fs)
N, H, OUT, T = 96, 0.105, 0.008, 0.032   # segmentos, alto, separación de la superficie, grosor
def ring_y(th):  # th=0 al frente (-Z): abajo en la frente, más arriba atrás
    return 0.0 + 0.11 * (1 - math.cos(th)) / 2
radii = []
for i in range(N):
    th = 2 * math.pi * i / N
    d = Vector((math.sin(th), 0, -math.cos(th)))
    hs = []
    for yy in (0, H * 0.25, H * 0.5, H * 0.75, H):
        y = ring_y(th) + yy
        # desde adentro hacia afuera: la primera superficie es el cráneo/frente (no las puntas del pelo)
        hit = bvh.ray_cast(Vector((0, y, 0)) + d * 0.2, d, 3)
        if hit[0] is not None: hs.append((hit[0] - Vector((0, y, 0))).length)
    radii.append(max(hs) if hs else 0.65)
# suaviza (el pelo hace picos) sin quedar por dentro de la superficie
sm = radii[:]
for _ in range(6):
    sm = [(sm[i - 1] + 2 * sm[i] + sm[(i + 1) % N]) / 4 for i in range(N)]
bm = bmesh.new()
rings = []
for i in range(N):
    th = 2 * math.pi * i / N
    d = Vector((math.sin(th), 0, -math.cos(th)))
    r = sm[i] + OUT
    y0 = ring_y(th)
    pts = [d * (r - T * 0.4) + Vector((0, y0, 0)), d * (r + T * 0.6) + Vector((0, y0 + 0.008, 0)),
           d * (r + T * 0.6) + Vector((0, y0 + H - 0.008, 0)), d * (r - T * 0.4) + Vector((0, y0 + H, 0))]
    rings.append([bm.verts.new(p) for p in pts])
for i in range(N):
    a, b = rings[i], rings[(i + 1) % N]
    for k in range(4):
        bm.faces.new((a[k], b[k], b[(k + 1) % 4], a[(k + 1) % 4]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Banda"); bm.to_mesh(me)
for p in me.polygons: p.use_smooth = True
ob = bpy.data.objects.new("Banda", me); bpy.context.scene.collection.objects.link(ob)
lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)]); hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
c = (lo + hi) / 2
me.transform(Matrix.Translation(-c))
json.dump({"Offset": list(c), "Size": list(hi - lo), "r_front": sm[0], "r_side": sm[N // 4]}, open(os.path.join(A, "banda", "banda.json"), "w"))
# Exportar: el GLB es Y arriba; la malla ya está en ejes de Roblox (Y arriba), así que se exporta sin convertir.
# Las mallas se giran 180° porque el importador de Roblox las gira (ver armar_chatgpt.py).
NL = chr(10)
with open(os.path.join(A, "banda", "banda.obj"), "w") as f:
    for v in me.vertices: f.write("v %.5f %.5f %.5f" % tuple(v.co) + NL)
    for p in me.polygons: f.write("f " + " ".join(str(i + 1) for i in p.vertices) + NL)
ob.data.transform(Matrix.Rotation(math.pi, 4, "Y"))
ob.data.transform(Matrix.Rotation(math.pi / 2, 4, "X"))  # Y arriba (Roblox) -> Z arriba (Blender); el exportador regresa a Y
ob.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.export_scene.gltf(filepath="C:/Users/Carlos/Documents/Box/box-game/tools/lowpoly/exportar/candidatoA/banda.glb", export_format="GLB", use_selection=True, export_yup=True)
print("BANDA", c, hi - lo, sm[0], sm[N // 4], sm[N // 2])
