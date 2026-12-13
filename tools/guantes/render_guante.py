# Blender: vistas de revisión del guante (dorso, lado del pulgar, frente, tres cuartos) con una textura opcional.
# Uso: blender -b --factory-startup --python render_guante.py -- <guante.obj> <salida.png> [color.png]
import bpy, sys, math
from mathutils import Vector, Matrix
a = sys.argv[sys.argv.index("--") + 1:]
OBJ, OUT, TEX = a[0], a[1], (a[2] if len(a) > 2 else None)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
vs, ts, fs = [], [], []
for line in open(OBJ):
    p = line.split()
    if not p: continue
    if p[0] == "v": vs.append(tuple(float(x) for x in p[1:4]))
    elif p[0] == "vt": ts.append((float(p[1]), float(p[2])))
    elif p[0] == "f": fs.append([tuple(int(i) - 1 for i in q.split("/")) for q in p[1:]])
me = bpy.data.meshes.new("g"); me.from_pydata(vs, [], [[x for x, _ in f] for f in fs])
uv = me.uv_layers.new(name="UV")
for poly, f in zip(me.polygons, fs):
    for li, (_, t) in zip(poly.loop_indices, f): uv.data[li].uv = ts[t]
for p in me.polygons: p.use_smooth = True
me.transform(Matrix.Rotation(math.pi / 2, 4, "X"))  # Y arriba -> Z arriba
ob = bpy.data.objects.new("g", me); sc.collection.objects.link(ob)
mat = bpy.data.materials.new("m"); mat.use_nodes = True
bs = mat.node_tree.nodes["Principled BSDF"]; bs.inputs["Roughness"].default_value = 0.45
if TEX:
    t = mat.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(TEX)
    mat.node_tree.links.new(t.outputs["Color"], bs.inputs["Base Color"])
else:
    bs.inputs["Base Color"].default_value = (0.6, 0.6, 0.62, 1)
me.materials.append(mat)
sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE_NEXT"
sc.render.resolution_x, sc.render.resolution_y = 420, 420
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.32, 0.34, 0.38, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
sun = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); sun.data.energy = 3.2; sc.collection.objects.link(sun)
sun.rotation_euler = (math.radians(40), math.radians(-25), math.radians(30))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 1.55
# Vistas (en ejes del guante, Blender: x, -z, y): dorso (-X), pulgar (+Y), nudillos (-Z), tres cuartos.
views = [("dorso", Vector((-1, 0, 0))), ("pulgar", Vector((0, 0, 1))), ("nudillos", Vector((0, 1, 0))), ("3/4", Vector((-0.8, 0.6, 0.5)))]
import os
tiles = []
for i, (n, d) in enumerate(views):
    d = d.normalized()
    center = Vector((0, -0.13, 0))
    cam.location = center + d * 4
    cam.rotation_euler = (center - cam.location).to_track_quat("-Z", "Z" if abs(d.z) < 0.9 else "Y").to_euler()
    sun.rotation_euler = (cam.rotation_euler.x - 0.5, cam.rotation_euler.y, cam.rotation_euler.z + 0.6)
    p = OUT.replace(".png", f"_{i}.png"); sc.render.filepath = p
    bpy.ops.render.render(write_still=True); tiles.append(p)
print("RENDER", " ".join(tiles))
