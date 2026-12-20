# Íconos del HUD en Blender (2026-12-19), mismo estilo metálico de las monedas y las cajas: trofeo (Clasificación),
# cinturón (Torneos), pesa (GYM) y pin (Destinos). PNG 512 con fondo transparente.
#   blender -b --factory-startup --python tools/ui/hud_blender.py -- <carpeta_salida>
import bpy, math, os, sys
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "hud"
os.makedirs(OUT, exist_ok=True)
def lin(c): return (c / 255) ** 2.2
def rgb(r, g, b): return (lin(r), lin(g), lin(b), 1)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.35, 0.3, 0.25, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    return sc

def mat(name, color, metal, rough, emit=0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = color; b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    if emit: b.inputs["Emission Color"].default_value = color; b.inputs["Emission Strength"].default_value = emit
    return m

def put(o, m, bevel=0.03, smooth=True):
    o.data.materials.append(m)
    if bevel:
        mod = o.modifiers.new("b", "BEVEL"); mod.width = bevel; mod.segments = 3; mod.limit_method = "ANGLE"
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
    return o

def lights(sc, r=1.6):
    for name, at, e, col in (("key", (2.5, -4, 4), 900, (1, 0.95, 0.85)), ("fill", (-4, -2, 1), 260, (0.85, 0.9, 1)), ("rim", (0, 4, 3), 700, (1, 0.9, 0.7))):
        l = bpy.data.objects.new(name, bpy.data.lights.new(name, "AREA")); sc.collection.objects.link(l)
        l.data.energy, l.data.size, l.data.color = e, 3, col
        l.location = Vector(at)
        l.rotation_euler = (-l.location).to_track_quat("-Z", "Y").to_euler()
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = r * 2
    cam.location = Vector((1.2, -6, 1.6)); cam.rotation_euler = (Vector((0, 0, 0)) - cam.location).to_track_quat("-Z", "Y").to_euler()

def render(sc, name):
    sc.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True)

GOLD = lambda: mat("oro", rgb(255, 190, 70), 1, 0.22)
DARK = lambda: mat("oscuro", rgb(40, 34, 30), 0.3, 0.45)
RED = lambda: mat("rojo", rgb(200, 36, 40), 0.2, 0.35)

def trofeo():
    sc = reset(); g = GOLD(); d = DARK()
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, -1.15)); o = bpy.context.object; o.scale = (1.2, 0.9, 0.35); put(o, d, 0.06)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, -0.85)); o = bpy.context.object; o.scale = (0.85, 0.65, 0.25); put(o, g, 0.05)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.12, depth=0.55, location=(0, 0, -0.5)); put(bpy.context.object, g, 0.02)
    bpy.ops.mesh.primitive_cone_add(radius1=0.2, radius2=0.35, depth=0.2, location=(0, 0, -0.18)); put(bpy.context.object, g, 0.02)
    # Copa: media esfera alargada abierta arriba.
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=20, radius=0.75, location=(0, 0, 0.55)); o = bpy.context.object
    o.scale = (1, 1, 1.05)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="DESELECT"); bpy.ops.object.mode_set(mode="OBJECT")
    for v in o.data.vertices: v.select = v.co.z > 0.05
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.delete(type="VERT"); bpy.ops.object.mode_set(mode="OBJECT")
    s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = 0.06
    put(o, g, 0)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.75, minor_radius=0.06, location=(0, 0, 0.6)); put(bpy.context.object, g, 0)
    for side in (-1, 1):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.3, minor_radius=0.07, location=(side * 0.8, 0, 0.35), rotation=(math.pi / 2, 0, 0)); put(bpy.context.object, g, 0)
    # Estrella al frente.
    bpy.ops.mesh.primitive_circle_add(vertices=10, radius=0.25, fill_type="NGON", location=(0, -0.72, 0.2), rotation=(math.pi / 2, 0, 0)); o = bpy.context.object
    for i, v in enumerate(o.data.vertices):
        if i % 2: v.co *= 0.45
    sol = o.modifiers.new("s", "SOLIDIFY"); sol.thickness = 0.08
    put(o, RED(), 0)
    lights(sc, 1.55); render(sc, "trofeo")

def cinturon():
    sc = reset(); g = GOLD(); d = DARK(); r = RED()
    # Correa curva (anillo cortado) y placa central dorada con gema.
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0.25, 0)); o = bpy.context.object; o.scale = (3.0, 0.12, 0.62)
    for v in o.data.vertices: pass
    bend = o.modifiers.new("d", "SIMPLE_DEFORM"); bend.deform_method = "BEND"; bend.angle = math.radians(-70); bend.deform_axis = "Z"
    sub = o.modifiers.new("s", "SUBSURF"); sub.levels = 0
    o.data.materials.append(mat("cuero", rgb(26, 24, 30), 0.1, 0.5))
    bpy.ops.object.modifier_add(type="BEVEL"); o.modifiers[-1].width = 0.03
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.subdivide(number_cuts=16); bpy.ops.object.mode_set(mode="OBJECT")
    for x in (-1.3, 1.3):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.07, location=(x, 0.02 + abs(x) * 0.25, 0.2)); put(bpy.context.object, g, 0)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.07, location=(x, 0.02 + abs(x) * 0.25, -0.2)); put(bpy.context.object, g, 0)
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.78, depth=0.18, location=(0, -0.05, 0), rotation=(math.pi / 2, 0, math.pi / 8)); put(bpy.context.object, g, 0.05)
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.62, depth=0.1, location=(0, -0.15, 0), rotation=(math.pi / 2, 0, math.pi / 8)); put(bpy.context.object, d, 0.02)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.3, location=(0, -0.22, 0)); o = bpy.context.object; o.scale = (1, 0.5, 1); put(o, r, 0, False)
    for side in (-1, 1):
        bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.32, depth=0.12, location=(side * 1.1, 0.1, 0), rotation=(math.pi / 2, 0, 0)); put(bpy.context.object, g, 0.03)
    lights(sc, 2.05); render(sc, "cinturon")

def pesa():
    sc = reset(); g = mat("acero", rgb(190, 196, 206), 1, 0.25); d = DARK(); r = RED()
    bpy.ops.mesh.primitive_cylinder_add(radius=0.1, depth=2.6, rotation=(0, math.pi / 2, 0)); put(bpy.context.object, g, 0.01)
    for side in (-1, 1):
        for k, (rad, w, m) in enumerate(((0.85, 0.22, r), (0.65, 0.18, d))):
            bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=rad, depth=w, location=(side * (0.55 + k * 0.22), 0, 0), rotation=(0, math.pi / 2, 0)); put(bpy.context.object, m, 0.04)
        bpy.ops.mesh.primitive_cylinder_add(radius=0.16, depth=0.12, location=(side * 0.95, 0, 0), rotation=(0, math.pi / 2, 0)); put(bpy.context.object, g, 0.02)
    lights(sc, 1.5); render(sc, "pesa")

def pin():
    sc = reset(); r = RED(); g = GOLD()
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=20, radius=0.75, location=(0, 0, 0.45)); put(bpy.context.object, r, 0)
    bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=0.68, radius2=0, depth=1.25, location=(0, 0, -0.45), rotation=(math.pi, 0, 0)); put(bpy.context.object, r, 0)
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.32, depth=0.25, location=(0, -0.62, 0.45), rotation=(math.pi / 2, 0, 0)); put(bpy.context.object, g, 0.04)
    lights(sc, 1.45); render(sc, "pin")

for f in (trofeo, cinturon, pesa, pin): f()
print("listo")
