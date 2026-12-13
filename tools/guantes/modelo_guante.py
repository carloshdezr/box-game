# Blender: modela el guante de boxeo base (2026-12-13) y hornea sus mapas de posición y normal para pintar en 3D.
# Uso: blender -b --factory-startup --python modelo_guante.py -- <carpeta_trabajo>
# Ejes del guante (los de BoxerRig.Gloves, en studs con tamaño 1 = Config/BoxerCatalog GloveSize):
#   -Z nudillos, +Z muñeca, +Y lado del pulgar, -X dorso de la mano IZQUIERDA (+X palma).
# Sale: <trabajo>/guante.obj (izquierdo, con UV), bake/guante_pos.npy y _nor.npy (1024) y
#       tools/lowpoly/exportar/guantes/guantes.glb con GuanteLeft y GuanteRight (espejo en X, mismas UV).
import bpy, bmesh, sys, os, math
import numpy as np
from mathutils import Vector, Matrix
W = sys.argv[sys.argv.index("--") + 1]
os.makedirs(os.path.join(W, "bake"), exist_ok=True)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lowpoly", "exportar", "guantes", "guantes.glb")
SIZE = 1024
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def smoothstep(a, b, x):
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)

def sphere(name, seg, rings):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, radius=1)
    ob = bpy.context.active_object; ob.name = name
    return ob

# --- Puño: frijol acolchado (dorso largo y curvo hasta la muñeca, punta llena con los dedos doblados hacia la palma).
body = sphere("Puno", 44, 28)
for v in body.data.vertices:
    x, y, z = v.co  # esfera unitaria
    hx, hy, hz = 0.38, 0.44, 0.50
    k = smoothstep(-0.2, 1.0, z)
    taper_x = 1 - 0.18 * k
    taper_y = 1 - 0.12 * k
    full = 1 + 0.06 * smoothstep(0.1, -1.0, z)
    px = x * hx * taper_x * full
    if x > 0:
        px *= 0.88  # palma más plana
        # pliegue donde las puntas de los dedos tocan la palma
        px -= 0.03 * math.exp(-((z + 0.02) / 0.14) ** 2) * smoothstep(0.35, 0.9, x)
    else:
        px *= 1.0 + 0.04 * smoothstep(-0.6, 0.3, z)  # dorso que sigue hasta la muñeca
    py = y * hy * taper_y * full
    pz = z * hz - 0.1
    # punta: los dedos doblados bajan un poco hacia la palma
    px += 0.05 * smoothstep(-0.3, -1.0, z)
    v.co = Vector((px, py, pz))

# --- Pulgar: cápsula larga pegada al costado (+Y), del lado de la palma, punta hacia los nudillos.
thumb = sphere("Pulgar", 26, 14)
for v in thumb.data.vertices:
    x, y, z = v.co
    base = 1 + 0.25 * smoothstep(-0.2, 1.0, z)  # más grueso hacia la base (muñeca)
    v.co = Vector((x * 0.13 * base, y * 0.115 * base, z * 0.3))
thumb.rotation_euler = (0, math.radians(-10), math.radians(0))
thumb.location = (0.13, 0.35, 0.0)
bpy.context.view_layer.objects.active = thumb
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
# la punta se curva hacia dentro (hacia el puño)
for v in thumb.data.vertices:
    t = smoothstep(0.0, -0.3, v.co.z)
    v.co.y -= 0.09 * t
    v.co.x += 0.03 * t

# --- Muñequera: tubo acolchado con orillas redondeadas, de z 0.16 a 0.72.
bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=1, depth=1, end_fill_type="NGON")
cuff = bpy.context.active_object; cuff.name = "Munequera"
bm = bmesh.new(); bm.from_mesh(cuff.data)
bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) > 0.5], cuts=8)
for v in bm.verts:
    t = v.co.z + 0.5  # 0 lado del puño .. 1 lado del codo
    if abs(v.co.x) + abs(v.co.y) > 0.01:
        n = Vector((v.co.x, v.co.y, 0)).normalized()
        edge = min(t, 1 - t)
        r = 1 - 0.09 * (1 - smoothstep(0, 0.14, edge)) + 0.025 * math.sin(math.pi * t)
        v.co.x, v.co.y = n.x * r * 0.33, n.y * r * 0.37
    else:
        v.co.x = v.co.y = 0
    v.co.z = 0.16 + t * 0.56
bm.to_mesh(cuff.data); bm.free()

# Unir todo en una sola superficie (remallado) y bajar triángulos para celular.
for o in (body, thumb, cuff): o.select_set(True)
bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
g = bpy.context.active_object; g.name = "GuanteLeft"
rm = g.modifiers.new("remesh", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = 0.012; rm.adaptivity = 0
bpy.ops.object.modifier_apply(modifier="remesh")
sm = g.modifiers.new("suave", "SMOOTH"); sm.factor = 0.5; sm.iterations = 4
bpy.ops.object.modifier_apply(modifier="suave")
dc = g.modifiers.new("dec", "DECIMATE"); dc.ratio = 2400 / max(len(g.data.polygons) * 2, 1)
bpy.ops.object.modifier_apply(modifier="dec")
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.quads_convert_to_tris()
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.012, area_weight=0.6)
bpy.ops.object.mode_set(mode="OBJECT")
for p in g.data.polygons: p.use_smooth = True
print("TRIANGULOS", len(g.data.polygons))
lo = Vector([min(v.co[i] for v in g.data.vertices) for i in range(3)])
hi = Vector([max(v.co[i] for v in g.data.vertices) for i in range(3)])
print("CAJA", tuple(round(c, 4) for c in lo), tuple(round(c, 4) for c in hi))

# OBJ para revisar.
with open(os.path.join(W, "guante.obj"), "w") as f:
    me = g.data; uv = me.uv_layers.active.data
    for v in me.vertices: f.write("v %.5f %.5f %.5f\n" % tuple(v.co))
    k = 1
    for p in me.polygons:
        for li in p.loop_indices: f.write("vt %.5f %.5f\n" % tuple(uv[li].uv))
    for p in me.polygons:
        f.write("f " + " ".join("%d/%d" % (me.loops[li].vertex_index + 1, k + i) for i, li in enumerate(p.loop_indices)) + "\n")
        k += len(p.loop_indices)

# Hornear posición y normal por texel (escala: pos*0.5+0.5 y nor*0.5+0.5).
sc.render.engine = "CYCLES"; sc.cycles.samples = 1; sc.cycles.device = "CPU"
for kind in ("pos", "nor"):
    img = bpy.data.images.new(f"g_{kind}", SIZE, SIZE, float_buffer=True, alpha=True); img.colorspace_settings.name = "Non-Color"
    mat = bpy.data.materials.new(f"m_{kind}"); mat.use_nodes = True
    nt = mat.node_tree; nt.nodes.clear()
    geo = nt.nodes.new("ShaderNodeNewGeometry"); em = nt.nodes.new("ShaderNodeEmission"); out = nt.nodes.new("ShaderNodeOutputMaterial")
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
    ma = nt.nodes.new("ShaderNodeVectorMath"); ma.operation = "MULTIPLY_ADD"
    ma.inputs[1].default_value = (0.5, 0.5, 0.5); ma.inputs[2].default_value = (0.5, 0.5, 0.5)
    nt.links.new(geo.outputs["Position" if kind == "pos" else "Normal"], ma.inputs[0])
    nt.links.new(ma.outputs[0], em.inputs["Color"]); nt.links.new(em.outputs[0], out.inputs[0])
    nt.nodes.active = tex
    g.data.materials.clear(); g.data.materials.append(mat)
    sc.render.bake.margin = 16; sc.render.bake.use_clear = True
    bpy.ops.object.bake(type="EMIT")
    arr = np.empty(SIZE * SIZE * 4, dtype=np.float32); img.pixels.foreach_get(arr)
    np.save(os.path.join(W, "bake", f"guante_{kind}.npy"), arr.reshape(SIZE, SIZE, 4)[::-1].astype(np.float16))
    print("HORNEADO", kind)

# Exportar: izquierdo y derecho (espejo en X, caras volteadas para que la normal siga hacia fuera).
g.data.materials.clear()
r = g.copy(); r.data = g.data.copy(); r.name = "GuanteRight"; sc.collection.objects.link(r)
r.data.transform(Matrix.Scale(-1, 4, Vector((1, 0, 0))))
r.data.flip_normals()
for ob in (g, r):
    # Ejes de Roblox (Y arriba) -> Blender (Z arriba); el exportador con export_yup regresa a Y arriba.
    ob.data.transform(Matrix.Rotation(math.pi / 2, 4, "X"))
bpy.ops.object.select_all(action="DESELECT"); g.select_set(True); r.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_yup=True,
                          export_apply=True, export_normals=True, export_materials="NONE")
print("EXPORTADO", OUT)
