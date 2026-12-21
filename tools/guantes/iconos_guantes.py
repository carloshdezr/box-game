# Blender: íconos de los guantes (par de guantes en tres cuartos, fondo transparente, buena luz) para la tienda,
# el inventario, la ruleta y el premio. Lee la lista de guantes de src/ReplicatedStorage/Config/Cosmetics.lua.
# Uso: blender -b --factory-startup --python iconos_guantes.py -- [ids separados por coma | todos] [prueba]
# Salida: tools/lowpoly/exportar/guantes/iconos/<id>.png (512×512).
import bpy, sys, os, re, math
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
TEX = os.path.join(ROOT, "tools", "lowpoly", "exportar", "guantes")
OUT = os.environ.get("ICONOS_SALIDA") or os.path.join(TEX, "iconos") # 2026-12-19: tarjetas grandes de la tienda
RIM_BOOST = float(os.environ.get("ICONOS_CONTRALUZ", "1"))
os.makedirs(OUT, exist_ok=True)
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
only = None if not args or args[0] == "todos" else set(args[0].split(","))
SIZE = int(os.environ.get("ICONOS_TAMANO", "512"))

# ---------------------------------------------------------------- lista de guantes (Config/Cosmetics.lua)
src = open(os.path.join(ROOT, "src", "ReplicatedStorage", "Config", "Cosmetics.lua"), encoding="utf-8").read()
def lin(c):  # sRGB → lineal (Blender trabaja en lineal)
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def color(txt, key):
    m = re.search(key + r"\s*=\s*C\((\d+),\s*(\d+),\s*(\d+)\)", txt)
    return tuple(lin(int(v)) for v in m.groups()) if m else None
gloves = []
for line in src.splitlines():
    if "Rarity" not in line or ("Design" not in line and "Color" not in line and "Default" not in line): continue
    m = re.search(r'Id\s*=\s*"([^"]+)"', line)
    if not m or "Gloves" not in src[:src.index(line)][-4000:] and "Cosmetics.Gloves" not in line: continue
    rar = re.search(r'Rarity\s*=\s*"([^"]+)"', line).group(1)
    d = re.search(r'Design\s*=\s*"([^"]+)"', line)
    gs = re.search(r'GlowStrength\s*=\s*([\d.]+)', line)
    g = dict(id=m.group(1), rarity=rar, design=d.group(1) if d else None, color=color(line, "Color") or (0.85, 0.2, 0.2),
             glow=color(line, "Glow"), strength=float(gs.group(1)) if gs else None, default="Default = true" in line)
    if rar == "Raro" and not g["design"]:
        g["design"], g["glow"], g["strength"] = "base_neon", g["glow"] or g["color"], g["strength"] or 0.35
    g["design"] = g["design"] or "base"
    gloves.append(g)
# Solo la sección de guantes: hasta la lista de remates.
cut = src.index("Cosmetics.Finishers") if "Cosmetics.Finishers" in src else len(src)
ids_in_gloves = set(re.findall(r'Id\s*=\s*"([^"]+)"', src[src.index("Cosmetics.Gloves"):cut]))
ids_in_gloves |= set(re.findall(r'table\.insert\(Cosmetics\.Gloves,\{Id="([^"]+)"', src))
gloves = [g for g in gloves if g["id"] in ids_in_gloves]
if only: gloves = [g for g in gloves if g["id"] in only]
RIM = {"Comun": (0.85, 0.88, 0.95), "Raro": (0.3, 0.6, 1), "Epico": (0.7, 0.35, 1), "Legendario": (1, 0.75, 0.25), "Mitico": (1, 0.25, 0.2)}

# ---------------------------------------------------------------- escena
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=os.path.join(TEX, "guantes.glb"))
meshes = [o for o in sc.objects if o.type == "MESH"]
left = next(o for o in meshes if "eft" in o.name)
right = next(o for o in meshes if "ight" in o.name)
for o in meshes:
    o.rotation_mode = "XYZ"
    for p in o.data.polygons: p.use_smooth = True
# Pose como la referencia: nudillos hacia arriba, puño blanco abajo; el izquierdo atrás, el derecho al frente.
# Rotación X 90°: nudillos arriba. Luego Z: el dorso (−X del izquierdo, +X del derecho, que es espejo) hacia la
# cámara (−Y). Inclinados hacia los lados como la referencia.
left.rotation_euler = (math.radians(90 - 34), math.radians(-26), math.radians(90 + 8))
left.location = (-0.32, 0.45, 0.16)
right.rotation_euler = (math.radians(90 - 30), math.radians(20), math.radians(-90 + 42))
right.location = (0.26, -0.2, -0.06)

eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in eng else "BLENDER_EEVEE"
sc.render.resolution_x = sc.render.resolution_y = SIZE
sc.render.film_transparent = True
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGBA"
sc.view_settings.view_transform = "Standard"
sc.view_settings.look = "None"
try: sc.eevee.use_bloom = True
except Exception: pass
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.18, 0.19, 0.22, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.6

def area(name, loc, energy, size, col):
    l = bpy.data.lights.new(name, "AREA"); l.energy = energy; l.size = size; l.color = col
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (Vector((0, 0, 0.2)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return l
key = area("clave", (-2.2, -3.2, 3.0), 420, 2.5, (1, 0.97, 0.92))
fill = area("relleno", (3.0, -2.5, 0.6), 120, 3, (0.85, 0.9, 1))
rim1 = area("contraluz1", (2.0, 2.8, 2.2), 380, 1.6, (1, 1, 1))
rim2 = area("contraluz2", (-2.6, 2.4, -0.4), 260, 1.6, (1, 1, 1))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 80
target = Vector((0, 0.05, 0.12))
cam.location = target + Vector((0.3, -4.9, 0.8))
cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()

def img(path, data=False):
    if not os.path.exists(path): return None
    im = bpy.data.images.load(path, check_existing=True)
    if data: im.colorspace_settings.name = "Non-Color"
    return im

def material(g):
    m = bpy.data.materials.new(g["id"]); m.use_nodes = True
    nt = m.node_tree; N, L = nt.nodes, nt.links
    bs = N["Principled BSDF"]
    d = g["design"]
    base = d.startswith("base")
    col = img(os.path.join(TEX, ("base" if base else d) + "_color.png"))
    tc = N.new("ShaderNodeTexImage"); tc.image = col
    if base:
        # TintMask: color × mezcla(blanco, tinte, alfa)
        mix = N.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MIX"
        mix.inputs[6].default_value = (1, 1, 1, 1); mix.inputs[7].default_value = (*g["color"], 1)
        L.new(tc.outputs["Alpha"], mix.inputs[0])
        mul = N.new("ShaderNodeMix"); mul.data_type = "RGBA"; mul.blend_type = "MULTIPLY"; mul.inputs[0].default_value = 1
        L.new(tc.outputs["Color"], mul.inputs[6]); L.new(mix.outputs[2], mul.inputs[7])
        L.new(mul.outputs[2], bs.inputs["Base Color"])
    else:
        L.new(tc.outputs["Color"], bs.inputs["Base Color"])
    rough = img(os.path.join(TEX, "rugosidad.png"), True)
    if rough:
        tr = N.new("ShaderNodeTexImage"); tr.image = rough
        sc_ = N.new("ShaderNodeMath"); sc_.operation = "MULTIPLY"; sc_.inputs[1].default_value = 0.8
        L.new(tr.outputs["Color"], sc_.inputs[0]); L.new(sc_.outputs[0], bs.inputs["Roughness"])
    metal = {"base_metal": "metal_oro", "oro": "metal_oro", "celestiales": "metal_celestiales", "corona": "metal_corona", "corona_vip": "metal_corona_vip"}.get(d)
    if metal:
        tm = N.new("ShaderNodeTexImage"); tm.image = img(os.path.join(TEX, metal + ".png"), True)
        L.new(tm.outputs["Color"], bs.inputs["Metallic"])
    glowmask = {"base_neon": "metal_oro"}.get(d, d + "_brillo")
    if g["glow"] and os.path.exists(os.path.join(TEX, glowmask + ".png")):
        te = N.new("ShaderNodeTexImage"); te.image = img(os.path.join(TEX, glowmask + ".png"), True)
        L.new(te.outputs["Color"], bs.inputs["Emission Strength"])
        bs.inputs["Emission Color"].default_value = (*g["glow"], 1)
        bs.inputs["Emission Strength"].default_value = 1
        # La fuerza va en el mapa: multiplicar
        mm = N.new("ShaderNodeMath"); mm.operation = "MULTIPLY"; mm.inputs[1].default_value = (0.5 if d == "base_neon" else 0.55) * (g["strength"] or 2)
        L.new(te.outputs["Color"], mm.inputs[0]); L.new(mm.outputs[0], bs.inputs["Emission Strength"])
    try: bs.inputs["Coat Weight"].default_value = 0.35; bs.inputs["Coat Roughness"].default_value = 0.25
    except Exception: pass
    return m

for g in gloves:
    m = material(g)
    for o in (left, right):
        o.data.materials.clear(); o.data.materials.append(m)
    rc = RIM[g["rarity"]]
    rim1.color = rc; rim2.color = rc
    rim1.energy, rim2.energy = 380 * RIM_BOOST, 260 * RIM_BOOST
    sc.render.filepath = os.path.join(OUT, g["id"] + ".png")
    bpy.ops.render.render(write_still=True)
    print("icono", g["id"], g["design"])
