# Blender: carga las 15 mallas del candidato A (OBJ en coordenadas de Roblox, ya colocadas respecto a la raíz) y hornea
# por pieza un mapa de posición y uno de normal (float, .exr) del tamaño de su textura.
import bpy, json, sys, os
from mathutils import Vector
A = sys.argv[sys.argv.index("--") + 1]
spec = json.load(open(os.path.join(A, "spec_A.json")))
only = sys.argv[sys.argv.index("--") + 2:] if len(sys.argv) > sys.argv.index("--") + 2 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.view_settings.view_transform = "Standard"
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 1; sc.cycles.device = "CPU"
def load(name):
    vs, ts, fs = [], [], []
    for line in open(os.path.join(A, "mesh", name + ".obj")):
        p = line.split()
        if not p: continue
        if p[0] == "v": vs.append(tuple(float(x) for x in p[1:4]))
        elif p[0] == "vt": ts.append((float(p[1]), float(p[2])))
        elif p[0] == "f": fs.append([tuple(int(i) - 1 for i in q.split("/")) for q in p[1:]])
    me = bpy.data.meshes.new(name)
    me.from_pydata(vs, [], [[a for a, _ in f] for f in fs])
    uv = me.uv_layers.new(name="UV")
    k = 0
    for poly, f in zip(me.polygons, fs):
        for li, (_, t) in zip(poly.loop_indices, f):
            uv.data[li].uv = ts[t]
    me.shade_smooth() if hasattr(me, "shade_smooth") else None
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    ob.location = Vector(spec["Parts"][name]["Position"])
    return ob
TS = json.load(open(os.path.join(A, "texsize.json")))
for name in spec["Parts"]:
    if only and name not in only: continue
    ob = load(name)
    size = TS[name]
    for kind in ("pos", "nor"):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, float_buffer=True, alpha=True); img.colorspace_settings.name = "Non-Color"
        mat = bpy.data.materials.new(f"m_{name}_{kind}"); mat.use_nodes = True
        nt = mat.node_tree; nt.nodes.clear()
        geo = nt.nodes.new("ShaderNodeNewGeometry"); em = nt.nodes.new("ShaderNodeEmission"); out = nt.nodes.new("ShaderNodeOutputMaterial")
        tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
        ma = nt.nodes.new("ShaderNodeVectorMath"); ma.operation = "MULTIPLY_ADD"
        sc_ = 0.125 if kind == "pos" else 0.5
        ma.inputs[1].default_value = (sc_, sc_, sc_); ma.inputs[2].default_value = (0.5, 0.5, 0.5)
        nt.links.new(geo.outputs["Position" if kind == "pos" else "Normal"], ma.inputs[0])
        nt.links.new(ma.outputs[0], em.inputs["Color"])
        nt.links.new(em.outputs[0], out.inputs[0])
        nt.nodes.active = tex
        ob.data.materials.clear(); ob.data.materials.append(mat)
        for o in sc.objects: o.select_set(o == ob)
        bpy.context.view_layer.objects.active = ob
        sc.render.bake.margin = 24; sc.render.bake.use_clear = True
        bpy.ops.object.bake(type="EMIT")
        import numpy as np
        arr = np.empty(size * size * 4, dtype=np.float32); img.pixels.foreach_get(arr)
        np.save(os.path.join(A, "bake", f"{name}_{kind}.npy"), arr.reshape(size, size, 4)[::-1].astype(np.float16))
    print("HORNEADO", name, size)
