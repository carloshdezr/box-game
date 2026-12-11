# Blender: arma el GLB con las 15 piezas del personaje A con las uniones tapadas (tapar_uniones.py) para subirlo a
# Roblox como modelo (Open Cloud) y sacar de ahí las mallas nuevas. Las UV no cambian: sirven las mismas texturas.
# Uso: blender -b --factory-startup --python exportar_glb.py -- <carpeta A> <salida.glb>
# Ejes: Roblox (x, y, z) -> Blender (x, -z, y); el exportador glTF (Y arriba) lo regresa. El importador de Roblox gira
# cada malla 180° en vertical (ver tools/lowpoly/armar_chatgpt.py), así que se exporta ya girada 180°.
import bpy, bmesh, json, math, os, sys
from mathutils import Matrix, Vector

A, OUT = sys.argv[sys.argv.index("--") + 1:][:2]
spec = json.load(open(os.path.join(A, "spec_A.json")))
bpy.ops.wm.read_factory_settings(use_empty=True)
FLIP = Matrix.Rotation(math.pi, 4, "Z")


def read_obj(path):
    vs, ts, fs = [], [], []
    for line in open(path):
        p = line.split()
        if not p:
            continue
        if p[0] == "v":
            x, y, z = (float(v) for v in p[1:4])
            vs.append(Vector((x, -z, y)))
        elif p[0] == "vt":
            ts.append((float(p[1]), float(p[2])))
        elif p[0] == "f":
            fs.append([tuple(int(i) - 1 for i in q.split("/")[:2]) for q in p[1:]])
    return vs, ts, fs


def build(name, path, smooth, merge):
    vs, ts, fs = read_obj(path)
    me = bpy.data.meshes.new(name)
    me.from_pydata([FLIP @ v for v in vs], [], [[v for v, _ in f] for f in fs])
    uv = me.uv_layers.new(name="UVMap")
    for poly, f in zip(me.polygons, fs):
        poly.use_smooth = smooth
        for li, (_, t) in zip(poly.loop_indices, f):
            uv.data[li].uv = ts[t]
    if merge:  # suelda las costuras de UV para que el sombreado sea continuo (las UV quedan por esquina)
        bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


mat = bpy.data.materials.new("Piel")
for name in spec["Parts"]:
    shell = build(name, os.path.join(A, "mesh", name + ".obj"), True, True)
    caps = build(name + "_tapas", os.path.join(A, "mesh_tapada", name + "_tapas.obj"), False, False)
    bpy.ops.object.select_all(action="DESELECT")
    shell.select_set(True); caps.select_set(True)
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.join()
    shell.data.materials.append(mat)
    x, y, z = spec["Parts"][name]["Position"]
    shell.location = FLIP @ Vector((x, -z, y))
    print("pieza", name, len(shell.data.polygons), "caras")
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_yup=True,
                          export_apply=True, export_normals=True, export_materials="PLACEHOLDER")
print("EXPORTADO", OUT)
