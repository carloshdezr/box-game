# Muebles del lobby y del gym en Blender (2026-12-19): modelos de pocos polígonos con biseles, mismo estilo de las cajas.
# Cada mueble se exporta en piezas por material de Roblox (Metal, Madera, Latón, Vidrio, Neón, Cuero…): cada pieza es
# una MeshPart y se le pone el material y el color de Roblox (sin texturas que subir). El mismo modelo se reusa en
# todas las copias del mueble. Sale además un render de cada uno para la hoja de aprobación.
#   blender -b --factory-startup --python tools/ui/muebles_blender.py -- <carpeta_salida>
# Salida: <carpeta>/<mueble>.fbx (para subir), <carpeta>/<mueble>_<pieza>.obj, <carpeta>/muebles.json (centro y tamaño de cada pieza en studs, ejes de
# Roblox: +Y arriba, el frente mira a −Z) y <carpeta>/render/<mueble>.png.
import bpy, bmesh, json, math, os, sys
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "muebles"
os.makedirs(os.path.join(OUT, "render"), exist_ok=True)

def rgb(r, g, b): return (r / 255) ** 2.2, (g / 255) ** 2.2, (b / 255) ** 2.2

# Colores del lobby (Config/Plaza.Colors) para el render; en Roblox el color lo pone el código.
TONE = {
    "Cuerpo": rgb(70, 84, 78), "Hierro": rgb(43, 38, 36), "Laton": rgb(196, 150, 82), "Madera": rgb(92, 62, 44),
    "Vidrio": rgb(200, 225, 235), "Neon": rgb(255, 238, 210), "Cuero": rgb(150, 40, 34), "Marmol": rgb(36, 30, 28),
    "Botellas": rgb(180, 60, 50), "Asiento": rgb(150, 44, 40), "Cinta": rgb(30, 30, 32), "Toalla": rgb(220, 214, 200),
}
METAL = {"Cuerpo": 0.6, "Hierro": 0.85, "Laton": 1.0}

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
sc.render.resolution_x = sc.render.resolution_y = 512
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.5, 0.55, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.6

mats = {}
def mat(group):
    if group in mats: return mats[group]
    m = bpy.data.materials.new(group); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    c = TONE.get(group, (0.5, 0.5, 0.5))
    b.inputs["Base Color"].default_value = (*c, 1)
    b.inputs["Metallic"].default_value = METAL.get(group, 0)
    b.inputs["Roughness"].default_value = 0.35 if group in METAL else (0.05 if group == "Vidrio" else 0.6)
    if group == "Neon":
        b.inputs["Emission Color"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = 2
    if group == "Vidrio":
        b.inputs["Alpha"].default_value = 0.3
    mats[group] = m
    return m

parts = []  # (objeto, grupo)
def finish(o, group, bevel, segs=1):
    o.data.materials.append(mat(group))
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if bevel > 0:
        m = o.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = segs; m.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier="b")
    o.select_set(False)
    for p in o.data.polygons: p.use_smooth = False
    parts.append((o, group))
    return o

# Medidas en studs con ejes de Roblox: x a lo ancho, y arriba, z hacia atrás (el frente en −z).
def B(x, y, z): return Vector((-x, z, y))  # Roblox → Blender (y de Blender = z de Roblox; x se voltea porque el OBJ sale en espejo)
def box(group, size, at, bevel=0.06, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=B(*at), rotation=(rot[0], rot[2], rot[1]))
    o = bpy.context.object; o.scale = (size[0], size[2], size[1])
    return finish(o, group, min(bevel, min(size) * 0.45))
def cyl(group, radius, height, at, verts=16, bevel=0.04, axis="y", r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=height, location=B(*at))
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=radius, radius2=r2, depth=height, location=B(*at))
    o = bpy.context.object
    if axis == "x": o.rotation_euler = (0, math.pi / 2, 0)
    if axis == "z": o.rotation_euler = (math.pi / 2, 0, 0)
    return finish(o, group, min(bevel, radius * 0.4))
def sphere(group, radius, at, scale=(1, 1, 1), segs=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=segs // 2, radius=radius, location=B(*at))
    o = bpy.context.object; o.scale = (scale[0], scale[2], scale[1])
    return finish(o, group, 0)

# ------------------------------------------------------------------ muebles (mismas medidas que LobbyPlaza)
def expendedora():
    # Cuerpo con la vitrina hundida, techo y zoclo de hierro, columna de botones y bandeja.
    box("Cuerpo", (3.4, 7.4, 1.5), (0, 3.7, 0.45), 0.08)
    box("Cuerpo", (0.18, 7.4, 0.9), (-1.61, 3.7, -0.75), 0.05)
    box("Cuerpo", (1.02, 7.4, 0.9), (1.19, 3.7, -0.75), 0.06)
    box("Cuerpo", (2.2, 1.45, 0.9), (-0.42, 6.675, -0.75), 0.05)
    box("Cuerpo", (2.2, 1.55, 0.9), (-0.42, 0.775, -0.75), 0.05)
    box("Hierro", (3.6, 0.3, 2.6), (0, 7.45, 0), 0.1)
    box("Hierro", (3.5, 0.5, 2.5), (0, 0.25, 0), 0.08)
    for y in (6.0, 1.5): box("Hierro", (2.4, 0.2, 0.12), (-0.42, y, -1.24), 0.04)
    box("Hierro", (0.7, 3.2, 0.08), (1.18, 4.2, -1.23), 0.02)
    box("Hierro", (2.2, 0.8, 0.12), (-0.2, 0.95, -1.24), 0.03)
    box("Laton", (2.3, 0.1, 0.14), (-0.2, 1.38, -1.25), 0.02)
    box("Laton", (0.3, 0.5, 0.1), (1.18, 2.9, -1.28), 0.03)
    box("Neon", (2.1, 4.3, 0.1), (-0.42, 3.75, -0.45), 0)
    for i in range(5): box("Neon", (0.4, 0.3, 0.08), (1.18, 5.4 - i * 0.45, -1.28), 0.03)
    for row in range(3):
        box("Hierro", (2.1, 0.08, 0.5), (-0.42, 2.05 + row * 1.4, -0.8), 0.01)
        for col in range(4):
            x, y = -1.2 + col * 0.52, 2.1 + row * 1.4
            cyl("Botellas", 0.17, 0.72, (x, y + 0.36, -0.8), 8, 0.05)
            cyl("Botellas", 0.08, 0.28, (x, y + 0.86, -0.8), 6, 0)
    box("Vidrio", (2.2, 4.4, 0.06), (-0.42, 3.75, -1.24), 0)

def locker():
    box("Cuerpo", (1.6, 7, 1.6), (0, 3.5, 0), 0.07)
    box("Cuerpo", (1.45, 6.6, 0.06), (0, 3.55, -0.81), 0.02)  # puerta en relieve
    for y in (5.8, 5.5, 5.2, 4.9): box("Hierro", (1.0, 0.09, 0.05), (0, y, -0.85), 0.02)
    box("Laton", (0.12, 0.6, 0.14), (0.55, 3.6, -0.88), 0.04)
    box("Hierro", (1.62, 0.25, 1.62), (0, 0.12, 0), 0.03)

def banca():
    box("Madera", (6, 0.22, 0.85), (0, 1.75, -0.45), 0.06)
    box("Madera", (6, 0.22, 0.85), (0, 1.75, 0.45), 0.06)
    for x in (-2.4, 2.4):
        box("Hierro", (0.25, 1.5, 0.2), (x, 0.8, -0.65), 0.05)
        box("Hierro", (0.25, 1.5, 0.2), (x, 0.8, 0.65), 0.05)
        box("Hierro", (0.25, 0.18, 1.6), (x, 1.55, 0), 0.04)
        box("Hierro", (0.25, 0.14, 1.6), (x, 0.35, 0), 0.04)
    box("Toalla", (1.4, 0.12, 1.2), (-1.2, 1.92, 0.1), 0.05)

def vitrina():
    box("Madera", (8, 1, 2), (0, 0.5, 0), 0.08)
    box("Madera", (8.2, 0.3, 2.2), (0, 6.15, 0), 0.08)
    for x in (-3.95, 3.95):
        for z in (-0.95, 0.95): box("Madera", (0.14, 5, 0.14), (x, 3.5, z), 0.03)
    box("Vidrio", (7.8, 5, 1.8), (0, 3.5, 0), 0)
    for i, x in enumerate((-2.8, -0.9, 0.9, 2.8)):
        h = 1.2 + (i % 2) * 0.5
        cyl("Laton", 0.35, 0.18, (x, 1.09, 0), 12, 0.04)
        cyl("Laton", 0.12, h, (x, 1 + h / 2, 0), 10, 0.02)
        cyl("Laton", 0.45, 0.7, (x, 1 + h + 0.35, 0), 14, 0.05, r2=0.22)
        for s in (-1, 1): bpy.ops.mesh.primitive_torus_add(major_segments=10, minor_segments=5, major_radius=0.18, minor_radius=0.04, location=B(x + s * 0.45, 1 + h + 0.45, 0), rotation=(math.pi / 2, 0, 0)); finish(bpy.context.object, "Laton", 0)
    box("Cuero", (3, 0.7, 0.2), (0, 4.6, 0.6), 0.05)
    box("Laton", (1, 0.9, 0.25), (0, 4.6, 0.55), 0.08)

def mostrador():
    # Largo 12.4 (Plaza.Shop: de z 45 a 57.4). Frente con cuatro tableros hundidos y faja de latón.
    L = 12.4
    box("Madera", (L, 3.4, 2), (0, 1.7, 0), 0.08)
    box("Marmol", (L + 0.4, 0.3, 2.4), (0, 3.55, 0), 0.1)
    box("Laton", (L - 0.4, 0.2, 0.1), (0, 2.7, -1.02), 0.03)
    box("Hierro", (L + 0.1, 0.3, 2.05), (0, 0.15, 0), 0.04)
    for i in range(4):
        box("Madera", (L / 4 - 0.6, 1.6, 0.08), (-L / 2 + L / 8 + i * L / 4, 1.5, -1.02), 0.03)

def asiento():
    # Asiento de grada: tabla redondeada con labio al frente. Se estira a lo largo (x) con el tamaño de la MeshPart.
    box("Asiento", (4, 0.22, 2.2), (0, 0.11, 0), 0.08)
    box("Asiento", (4, 0.32, 0.18), (0, 0.05, -1.05), 0.07)
    box("Asiento", (4, 0.5, 0.14), (0, 0.37, 1.05), 0.06)

def costal():
    # Costal de cuero alto con tapas redondas, costuras, cinta y cadenas. Centro abajo en y=0; alto 4.6.
    cyl("Cuero", 1.32, 4.0, (0, 2.3, 0), 20, 0.0)
    sphere("Cuero", 1.32, (0, 0.3, 0), (1, 0.28, 1), 20)
    sphere("Cuero", 1.32, (0, 4.3, 0), (1, 0.22, 1), 20)
    for y in (1.2, 3.4): cyl("Cinta", 1.35, 0.08, (0, y, 0), 20, 0.0)
    cyl("Cinta", 1.36, 0.5, (0, 3.85, 0), 20, 0.0)
    cyl("Hierro", 0.3, 0.2, (0, 4.6, 0), 10, 0.05)
    for a in range(4):
        ang = a * math.pi / 2 + math.pi / 4
        x, z = math.cos(ang) * 0.9, math.sin(ang) * 0.9
        cyl("Hierro", 0.05, 1.2, (x * 0.5, 5.0, z * 0.5), 6, 0.0)

def lampara():
    # Campana industrial de dos pisos con borde enrollado y foco (el foco aparte, en neón).
    cyl("Hierro", 1.8, 0.7, (0, 0.55, 0), 24, 0.05, r2=0.9)
    cyl("Hierro", 0.9, 0.55, (0, 1.15, 0), 20, 0.04, r2=0.45)
    cyl("Hierro", 0.2, 0.5, (0, 1.6, 0), 10, 0.03)
    bpy.ops.mesh.primitive_torus_add(major_segments=24, minor_segments=6, major_radius=1.8, minor_radius=0.07, location=B(0, 0.2, 0)); finish(bpy.context.object, "Hierro", 0)
    sphere("Neon", 0.6, (0, 0.25, 0), (1, 0.85, 1), 14)

MODELS = {"expendedora": expendedora, "locker": locker, "banca": banca, "vitrina": vitrina, "mostrador": mostrador,
          "asiento": asiento, "costal": costal, "lampara": lampara}

def clear():
    for o in list(bpy.data.objects):
        if o.type == "MESH": bpy.data.objects.remove(o, do_unlink=True)
    parts.clear()

def setup_render(objs):
    for o in list(bpy.data.objects):
        if o.type in ("CAMERA", "LIGHT"): bpy.data.objects.remove(o, do_unlink=True)
    lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
    for o in objs:
        for v in o.bound_box:
            p = o.matrix_world @ Vector(v)
            lo = Vector(map(min, lo, p)); hi = Vector(map(max, hi, p))
    c = (lo + hi) / 2; r = (hi - lo).length / 2
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.lens = 50
    d = r / math.tan(cam.data.angle / 2) * 1.05
    direction = Vector((0.55, -1, 0.45)).normalized()  # el frente en Blender mira a −y
    cam.location = c + direction * d
    cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
    for name, at, power in (("key", (2, -3, 3), 800), ("fill", (-3, -1, 1), 250), ("rim", (0, 3, 2.5), 600)):
        l = bpy.data.objects.new(name, bpy.data.lights.new(name, "AREA")); sc.collection.objects.link(l)
        l.data.size = r * 1.5; l.data.energy = power * r * r * 0.3
        l.location = c + Vector(at) * r
        l.rotation_euler = (c - l.location).to_track_quat("-Z", "Y").to_euler()

manifest = {}
for name, build in MODELS.items():
    clear()
    build()
    groups = {}
    for o, g in parts: groups.setdefault(g, []).append(o)
    joined = []
    manifest[name] = {}
    for g, objs in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs: o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1: bpy.ops.object.join()
        o = bpy.context.view_layer.objects.active
        o.name = f"{name}_{g}"
        # Centro y tamaño en ejes de Roblox (la MeshPart se centra en su caja).
        pts = [o.matrix_world @ Vector(v) for v in o.bound_box]
        lo = Vector(map(min, *pts)); hi = Vector(map(max, *pts))
        c, s = (lo + hi) / 2, hi - lo
        manifest[name][g] = {"centro": [round(-c.x, 3), round(c.z, 3), round(c.y, 3)], "tam": [round(s.x, 3), round(s.z, 3), round(s.y, 3)],
                             "tris": sum(len(p.vertices) - 2 for p in o.data.polygons)}
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True)
        # Blender +y (atrás) → Roblox +z; arriba z → y.
        bpy.ops.wm.obj_export(filepath=os.path.join(OUT, f"{name}_{g}.obj"), export_selected_objects=True, export_materials=False,
                              forward_axis="Y", up_axis="Y", apply_modifiers=True, export_uv=True, export_normals=True)
        joined.append(o)
    # Un FBX por mueble con sus piezas (<mueble>_<pieza>): se sube como un solo modelo y el código acomoda cada pieza.
    bpy.ops.object.select_all(action="DESELECT")
    for o in joined: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, f"{name}.fbx"), use_selection=True, object_types={"MESH"},
                             axis_forward="-Z", axis_up="Y", apply_unit_scale=True, mesh_smooth_type="FACE")
    setup_render(joined)
    sc.render.filepath = os.path.join(OUT, "render", f"{name}.png")
    bpy.ops.render.render(write_still=True)

with open(os.path.join(OUT, "muebles.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, indent=1, ensure_ascii=False)
print("listo", {k: sum(p["tris"] for p in v.values()) for k, v in manifest.items()})
