# Vista previa del A repintado en Blender (mismas mallas y UV que en Roblox). Uso: -- carpeta_texturas prefijo [vistas]
import bpy, json, sys, os, math
from mathutils import Vector, Matrix
A = "C:/Users/Carlos/AppData/Local/Temp/claude/s/469310093874/scratchpad/A"
args = sys.argv[sys.argv.index("--") + 1:]
texdir, prefix = args[0], args[1]
views = args[2:] or ["frente", "lado", "espalda", "tres_cuartos", "cara"]
spec = json.load(open(os.path.join(A, "spec_A.json")))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE_NEXT"
sc.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("w"); world.use_nodes = True; sc.world = world
world.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.78, 0.82, 1); world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
root = bpy.data.objects.new("root", None); sc.collection.objects.link(root)
root.matrix_world = Matrix.Rotation(math.pi / 2, 4, "X")  # Roblox Y arriba -> Blender Z arriba; mira a +Y de Blender
for name, info in spec["Parts"].items():
    vs, ts, fs = [], [], []
    for line in open(os.path.join(A, "mesh", name + ".obj")):
        p = line.split()
        if not p: continue
        if p[0] == "v": vs.append(tuple(float(x) for x in p[1:4]))
        elif p[0] == "vt": ts.append((float(p[1]), float(p[2])))
        elif p[0] == "f": fs.append([tuple(int(i) - 1 for i in q.split("/")) for q in p[1:]])
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], [[a for a, _ in f] for f in fs])
    uv = me.uv_layers.new(name="UV")
    for poly, f in zip(me.polygons, fs):
        poly.use_smooth = True
        for li, (_, t) in zip(poly.loop_indices, f): uv.data[li].uv = ts[t]
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); ob.parent = root
    ob.location = Vector(info["Position"])
    path = os.path.join(texdir, name + "_color.png")
    if not os.path.exists(path): path = os.path.join(A, "tex", name + "_color.png")
    mat = bpy.data.materials.new(name); mat.use_nodes = True; nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]; tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(path)
    nt.links.new(tex.outputs[0], bsdf.inputs["Base Color"]); bsdf.inputs["Roughness"].default_value = 0.8
    me.materials.append(mat)
# Banda (pieza aparte), si existe
bj = os.path.join(A, "banda", "banda.json")
if os.path.exists(bj):
    info = json.load(open(bj)); vs, fs = [], []
    for line in open(os.path.join(A, "banda", "banda.obj")):
        p = line.split()
        if p and p[0] == "v": vs.append(tuple(float(x) for x in p[1:4]))
        elif p and p[0] == "f": fs.append([int(q.split("/")[0]) - 1 for q in p[1:]])
    me = bpy.data.meshes.new("Banda"); me.from_pydata(vs, [], fs)
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new("Banda", me); sc.collection.objects.link(ob); ob.parent = root
    hp = spec["Parts"]["Head"]["Position"]
    ob.location = Vector((hp[0] + info["Offset"][0], hp[1] + info["Offset"][1], hp[2] + info["Offset"][2]))
    mat = bpy.data.materials.new("banda"); mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.72, 0.016, 0.026, 1)
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.8
    me.materials.append(mat)
sun = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 3.0; sun.rotation_euler = (math.radians(50), 0, math.radians(-30))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
sc.render.resolution_x, sc.render.resolution_y = 700, 1000
VIEWS = {"frente": ((0, 12, 0.6), 7.6, 0.6), "lado": ((12, 0, 0.6), 7.6, 0.6), "espalda": ((0, -12, 0.6), 7.6, 0.6),
         "tres_cuartos": ((7.5, 9.5, 2.2), 7.6, 0.6), "cara": ((0, 12, 1.62), 1.7, 1.62), "piernas": ((1.2, 12, -2.2), 3.0, -2.2), "cabeza_lado": ((12, 0, 1.8), 2.2, 1.8), "cabeza_atras": ((0, -12, 1.8), 2.2, 1.8)}
for v in views:
    pos, scale, h = VIEWS[v]
    cam.location = Vector(pos); cam.data.ortho_scale = scale
    cam.rotation_euler = (Vector((0, 0, h)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    if v in ("cara", "cabeza_lado", "cabeza_atras"): sc.render.resolution_x, sc.render.resolution_y = 900, 900
    sc.render.filepath = os.path.join(A, "prev", f"{prefix}_{v}.png"); bpy.ops.render.render(write_still=True)
print("RENDER OK")
