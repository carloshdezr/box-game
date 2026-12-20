# Blender: render de las 3 cajas de la tienda (básica plateada con estrella, Campeón dorada con corona, Leyenda roja
# con corona) con buena luz y fondo transparente, para las tarjetas de la tienda (docs/referencias/objetivo-tienda-v2.png).
# Modelo hecho aquí con piezas simples (cuerpo, tapa, cantos y esquinas de metal, asa, cerrojo y emblema que brilla).
# Uso: blender -b --factory-startup --python cajas_blender.py -- [salida]
# Salida: docs/referencias/arte/tienda/caja_<id>.png (768×768).
import bpy, sys, os, math
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = args[0] if args else os.path.join(ROOT, "docs", "referencias", "arte", "tienda")
os.makedirs(OUT, exist_ok=True)
SIZE = 768

def lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def rgb(r, g, b): return (lin(r), lin(g), lin(b), 1)

CRATES = [
    dict(id="basica", body=rgb(26, 28, 36), panel=rgb(14, 15, 20), trim=rgb(196, 202, 214), metal=0.95,
         emblem="estrella", glow=rgb(255, 255, 255), strength=3, rim=rgb(70, 140, 255)),
    dict(id="campeon", body=rgb(58, 20, 22), panel=rgb(30, 10, 12), trim=rgb(232, 170, 60), metal=1,
         emblem="corona", glow=rgb(255, 178, 40), strength=1.6, rim=rgb(255, 176, 60)),
    dict(id="leyenda", body=rgb(70, 10, 14), panel=rgb(34, 6, 8), trim=rgb(214, 30, 40), metal=0.85,
         emblem="corona", glow=rgb(255, 70, 30), strength=2.2, rim=rgb(255, 40, 50)),
]

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
sc.render.resolution_x = sc.render.resolution_y = SIZE
sc.render.film_transparent = True
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGBA"
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.16, 0.17, 0.2, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.5

def mat(name, color, metal=0.0, rough=0.5, emit=None, strength=0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bs = m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value = color
    bs.inputs["Metallic"].default_value = metal
    bs.inputs["Roughness"].default_value = rough
    if emit:
        bs.inputs["Emission Color"].default_value = emit
        bs.inputs["Emission Strength"].default_value = strength
    try:
        bs.inputs["Coat Weight"].default_value = 0.25 if not metal else 0
        bs.inputs["Coat Roughness"].default_value = 0.3
    except Exception: pass
    return m

def box(name, size, loc, material, bevel=0.03, segments=3):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.active_object; o.name = name
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel:
        b = o.modifiers.new("bisel", "BEVEL"); b.width = bevel; b.segments = segments
    for p in o.data.polygons: p.use_smooth = True
    o.data.materials.append(material)
    return o

def prism(name, points, depth, loc, material, rot=(math.radians(90), 0, 0)):
    """Figura plana (lista de puntos x,y) extruida `depth`, de pie mirando a -Y."""
    mesh = bpy.data.meshes.new(name)
    n = len(points)
    verts = [(x, y, 0) for x, y in points] + [(x, y, depth) for x, y in points]
    faces = [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
    mesh.from_pydata(verts, [], faces); mesh.update()
    o = bpy.data.objects.new(name, mesh); sc.collection.objects.link(o)
    o.location = loc; o.rotation_euler = rot
    b = o.modifiers.new("bisel", "BEVEL"); b.width = 0.012; b.segments = 2
    o.data.materials.append(material)
    return o

def star_points(r_out, r_in, k=4, turn=math.pi / 2):
    pts = []
    for i in range(k * 2):
        r = r_out if i % 2 == 0 else r_in
        a = turn + i * math.pi / k
        pts.append((math.cos(a) * r, math.sin(a) * r))
    return pts

def crown_points(w, h):
    # Corona de 3 picos con base.
    return [(-w / 2, 0), (w / 2, 0), (w / 2, h * 0.62), (w * 0.3, h * 0.36), (w * 0.17, h * 0.5), (0, h),
            (-w * 0.17, h * 0.5), (-w * 0.3, h * 0.36), (-w / 2, h * 0.62)]

def build(c):
    for o in list(sc.objects):
        if o.type == "MESH": bpy.data.objects.remove(o, do_unlink=True)
    body = mat("cuerpo", c["body"], 0.1, 0.42)
    panel = mat("tablero", c["panel"], 0.05, 0.55)
    trim = mat("metal", c["trim"], c["metal"], 0.22)
    glow = mat("emblema", c["glow"], 0, 0.3, c["glow"], c["strength"])
    W, D, H, LID = 1.7, 1.15, 0.9, 0.42
    # Cuerpo y tapa.
    box("cuerpo", (W, D, H), (0, 0, H / 2), body, 0.04)
    box("tapa", (W + 0.06, D + 0.06, LID), (0, 0, H + LID / 2 + 0.01), body, 0.06)
    # Tablero hundido al frente con el emblema.
    box("tablero", (W * 0.66, 0.04, H * 0.7), (0, -D / 2 - 0.005, H * 0.48), panel, 0.015)
    # Cantos de metal: verticales en las 4 esquinas y fajas arriba/abajo.
    t = 0.12
    for sx in (-1, 1):
        for sy in (-1, 1):
            box("canto", (t, t, H + LID + 0.02), (sx * (W / 2 + 0.01), sy * (D / 2 + 0.01), (H + LID) / 2 + 0.01), trim, 0.025)
            for z in (0.06, H + LID - 0.02):
                box("esquina", (0.22, 0.22, 0.18), (sx * (W / 2 + 0.02), sy * (D / 2 + 0.02), z), trim, 0.04)
    for z in (0.05, H, H + LID + 0.02):
        for sy in (-1, 1):
            box("faja", (W + 0.04, 0.09, 0.09), (0, sy * (D / 2 + 0.02), z), trim, 0.02)
        for sx in (-1, 1):
            box("faja", (0.09, D + 0.04, 0.09), (sx * (W / 2 + 0.02), 0, z), trim, 0.02)
    # Asa: dos bases y la barra curva.
    for sx in (-1, 1):
        box("baseAsa", (0.14, 0.2, 0.1), (sx * 0.36, 0, H + LID + 0.06), trim, 0.02)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.36, minor_radius=0.045, location=(0, 0, H + LID + 0.06), rotation=(math.radians(90), 0, 0))
    handle = bpy.context.active_object; handle.name = "asa"; handle.scale = (1, 0.75, 1)
    for p in handle.data.polygons: p.use_smooth = True
    handle.data.materials.append(trim)
    # Cerrojo.
    box("cerrojo", (0.26, 0.08, 0.3), (0, -D / 2 - 0.05, H + 0.02), trim, 0.03)
    box("ojo", (0.06, 0.02, 0.1), (0, -D / 2 - 0.095, H - 0.02), panel, 0.01)
    # Emblema.
    if c["emblem"] == "estrella":
        prism("emblema", star_points(0.3, 0.075), 0.05, (0, -D / 2 - 0.03, H * 0.47), glow)
    else:
        pts = crown_points(0.62, 0.44)
        prism("emblema", pts, 0.05, (0, -D / 2 - 0.03, H * 0.27), glow)

def area(name, loc, energy, size, col, aim=(0, 0, 0.6)):
    l = bpy.data.lights.new(name, "AREA"); l.energy = energy; l.size = size; l.color = col[:3]
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return l
key = area("clave", (-2.4, -3.4, 3.2), 520, 2.6, (1, 0.97, 0.93))
fill = area("relleno", (3.2, -2.6, 1.0), 160, 3, (0.85, 0.9, 1))
rim1 = area("contraluz1", (2.4, 2.6, 2.6), 700, 1.6, (1, 1, 1))
rim2 = area("contraluz2", (-2.6, 2.4, 1.4), 520, 1.6, (1, 1, 1))
top = area("arriba", (0, 0, 4), 180, 2, (1, 1, 1))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 62
target = Vector((0, 0, 0.62))
cam.location = target + Vector((1.9, -4.6, 1.9))
cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()

def open_lid(c):
    """2026-12-19: misma caja con la tapa abierta (bisagra atrás) y luz de su color saliendo de adentro (ruleta)."""
    W, D, H, LID = 1.7, 1.15, 0.9, 0.42
    hinge = bpy.data.objects.new("bisagra", None); sc.collection.objects.link(hinge); hinge.location = (0, D / 2 + 0.03, H)
    for o in list(sc.objects):
        if o.type != "MESH": continue
        z = o.location.z
        lid = o.name.startswith(("tapa", "asa", "baseAsa")) or (o.name.startswith(("faja", "esquina")) and z > H + 0.05)
        if lid:
            mw = o.matrix_world.copy(); o.parent = hinge; o.matrix_parent_inverse = hinge.matrix_world.inverted(); o.matrix_world = mw
    hinge.rotation_euler = (math.radians(float(os.environ.get("CAJA_GIRO", "-105"))), 0, 0)
    # Los cantos verticales se cortan a la altura del cuerpo.
    for o in sc.objects:
        if o.type == "MESH" and o.name.startswith("canto"):
            o.scale.z = H / (H + LID + 0.02); o.location.z = H / 2 + 0.01
    beam = mat("luz", c["rim"], 0, 1, c["rim"], 30)
    box("brillo", (W - 0.12, D - 0.12, 0.02), (0, 0, H - 0.04), beam, 0.0)
    # Rayos de luz que salen hacia arriba (conos que se desvanecen).
    fade = bpy.data.materials.new("haz"); fade.use_nodes = True
    nt = fade.node_tree; N_ = nt.nodes; L_ = nt.links
    em = N_.new("ShaderNodeEmission"); em.inputs[0].default_value = c["rim"]; em.inputs[1].default_value = 3
    tr = N_.new("ShaderNodeBsdfTransparent")
    mx = N_.new("ShaderNodeMixShader")
    tc = N_.new("ShaderNodeTexCoord"); sep = N_.new("ShaderNodeSeparateXYZ")
    L_.new(tc.outputs["Generated"], sep.inputs[0])
    pw = N_.new("ShaderNodeMath"); pw.operation = "POWER"; pw.inputs[1].default_value = 0.45
    L_.new(sep.outputs["Z"], pw.inputs[0]); L_.new(pw.outputs[0], mx.inputs[0]); L_.new(em.outputs[0], mx.inputs[1]); L_.new(tr.outputs[0], mx.inputs[2])
    out = N_["Material Output"]; L_.new(mx.outputs[0], out.inputs[0])
    try: fade.blend_method = "BLEND"
    except Exception: pass
    bpy.ops.mesh.primitive_cone_add(vertices=48, radius1=0.72, radius2=1.25, depth=1.3, location=(0, 0, H + 0.65), end_fill_type="NOTHING")
    cone = bpy.context.active_object; cone.scale = (1.15, 0.75, 1); cone.data.materials.append(fade)
    pl = bpy.data.lights.new("dentro", "POINT"); pl.energy = 400; pl.color = c["rim"][:3]
    po = bpy.data.objects.new("dentro", pl); sc.collection.objects.link(po); po.location = (0, 0, H + 0.4)

for c in CRATES:
    for o in [o for o in sc.objects if o.type in ("EMPTY", "LIGHT") and o.name in ("bisagra", "dentro")]:
        bpy.data.objects.remove(o, do_unlink=True)
    build(c)
    rim1.color = c["rim"][:3]; rim2.color = c["rim"][:3]
    sc.render.filepath = os.path.join(OUT, "caja_" + c["id"] + ".png")
    bpy.ops.render.render(write_still=True)
    print("caja", c["id"])
    open_lid(c)
    sc.render.filepath = os.path.join(OUT, "caja_" + c["id"] + "_abierta.png")
    bpy.ops.render.render(write_still=True)
    print("caja abierta", c["id"])
