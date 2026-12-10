# Arma para R15 el modelo low-poly de ChatGPT (docs/referencias/personaje-lowpoly/Boxeador_Anime.blend) SIN cambiar su
# diseño: mismas formas, grosores, colores y sombreado plano (cada pieza con su propio bisel de 1 segmento, tal cual).
# Solo hace lo técnico:
#   - gira el modelo a los ejes de Roblox y lo escala de forma uniforme (S) a la altura del personaje actual;
#   - brazos: giro rígido de brazo y antebrazo (con muñequera y guante) al ángulo de reposo del rig actual, porque las
#     animaciones son giros relativos a esa pose; las piezas no cambian de forma;
#   - agrupa sus piezas en las 15 partes R15 y separa por color (rol) para el creador, con sus colores exactos;
#   - mano: bloque oculto dentro del guante (la parte R15 tiene que existir; BoxerRig la esconde).
# Uso (sin ejecutar scripts del .blend):
#   blender -b --disable-autoexec --factory-startup --python armar_chatgpt.py -- modelo.blend carpeta_salida [render]
# Salidas: personaje_lowpoly.glb (una malla por objeto, origen en el centro de su caja), spec.json (studs, ejes de
# Roblox: Y arriba, mira a -Z, +X es su derecha) y render_original_*.png / render_armado_*.png (misma vista).
import bpy, bmesh, json, math, os, sys
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = args[0], args[1]
RENDER = "render" in args
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=SRC, load_ui=False)

S = 0.9  # escala uniforme: ~5.3 studs con pelo a escala «Marcado», como el personaje actual
# Espacio de exportación (Blender): mira a +Y, Z arriba; el glTF lo pasa a Roblox como (x, z, -y).
SRC2EXP = Matrix.Scale(S, 4) @ Matrix.Rotation(math.pi, 4, "Z")
def rbx(v): return [round(v.x, 4), round(v.z, 4), round(-v.y, 4)]
O = {o.name: o for o in bpy.data.objects}

# Colores exactos del modelo (color base lineal de cada material -> sRGB 0-255, sin ajustes).
def srgb(c): return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055
def color(mat):
    c = bpy.data.materials[mat].node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value
    return [round(srgb(x) * 255) for x in c[:3]]
ROLE_MATERIAL = {"Piel": "Piel dorada", "Camiseta": "Azul noche", "Shorts": "Azul noche", "Franjas": "Turquesa",
                 "Cintura": "Marfil", "Botas": "Azul noche", "Suela": "Marfil", "Banda": "Rojo guantes",
                 "Guantes": "Rojo guantes", "Munequera": "Marfil", "Cabello": "Cabello carbon", "Negro": "Cabello carbon",
                 "Blanco": "Ojos"}
PALETTE = {role: color(m) for role, m in ROLE_MATERIAL.items()}

def geometry(name, xform=Matrix.Identity(4)):
    """Malla de un objeto con sus propios modificadores (bisel), en espacio de exportación. Caras planas, como el original."""
    o = O[name]
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    me.transform(xform @ SRC2EXP @ o.matrix_world)
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    for f in bm.faces: f.smooth = False
    return bm

def join(names, xform=Matrix.Identity(4)):
    out = bmesh.new()
    for n in names:
        bm = geometry(n, xform); me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); bm.free()
        out.from_mesh(me); bpy.data.meshes.remove(me)
    return out

def bounds(bm):
    xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]; zs = [v.co.z for v in bm.verts]
    lo, hi = Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))
    return (lo + hi) / 2, hi - lo
def obj_bounds(name):
    mw = SRC2EXP @ O[name].matrix_world; pts = [mw @ v.co for v in O[name].data.vertices]
    return (Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))),
            Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts))))
def obj_center(name): lo, hi = obj_bounds(name); return (lo + hi) / 2
def axis_ends(name):
    mw = SRC2EXP @ O[name].matrix_world; ax = (mw.to_3x3() @ Vector((0, 0, 1))).normalized()
    pts = [mw @ v.co for v in O[name].data.vertices]; c = sum(pts, Vector()) / len(pts)
    ts = [(p - c).dot(ax) for p in pts]; a, b = c + ax * min(ts), c + ax * max(ts)
    return (a, b) if a.z > b.z else (b, a)
def about(p, R): return Matrix.Translation(p) @ R @ Matrix.Translation(-p)
def rot_to(a, b): return a.rotation_difference(b).to_matrix().to_4x4()

# ---------- articulaciones ----------
ARM_DIR = {"Left": Vector((-0.49, 0, -0.65)).normalized(), "Right": Vector((0.49, 0, -0.65)).normalized()}  # reposo del rig (C)
SIDE_SRC = {"Left": "R", "Right": "L"}  # el «R» de ChatGPT queda en -X: izquierda del personaje en Roblox
lo_t, hi_t = obj_bounds("Torso camiseta"); lo_c, hi_c = obj_bounds("Cintura marfil"); lo_h, hi_h = obj_bounds("Cabeza")
J = {"Neck": Vector((0, 0, hi_t.z)), "Waist": Vector((0, 0, (lo_t.z + hi_c.z) / 2)), "Root": Vector((0, 0, lo_c.z))}
POSE = {}
for side, suf in SIDE_SRC.items():
    top, bot = axis_ends("Brazo " + suf); ftop, fbot = axis_ends("Antebrazo " + suf)
    shoulder, elbow, wrist = top + (bot - top) * 0.22, (bot + ftop) / 2, fbot
    T_up = about(shoulder, rot_to((elbow - shoulder).normalized(), ARM_DIR[side]))
    T_low = Matrix.Translation(T_up @ elbow - elbow) @ about(elbow, rot_to((wrist - elbow).normalized(), ARM_DIR[side]))
    POSE[side] = (T_up, T_low)
    J[side + "Shoulder"], J[side + "Elbow"], J[side + "Wrist"] = shoulder, T_up @ elbow, T_low @ wrist
    lo_m, hi_m = obj_bounds("Muslo " + suf); lo_s, hi_s = obj_bounds("Espinilla " + suf); lo_b, _ = obj_bounds("Cana bota " + suf)
    x = obj_center("Muslo " + suf).x
    J[side + "Hip"] = Vector((x, 0, hi_m.z + 0.16 * S))
    J[side + "Knee"] = Vector((x, 0, (lo_m.z + hi_s.z) / 2))
    J[side + "Ankle"] = Vector((x, obj_center("Cana bota " + suf).y, lo_b.z))
ROOT_CENTER = Vector((0, 0, J["LeftHip"].z + 1))

# ---------- piezas ----------
MESHES, PARTS, PIECES = {}, {}, []
def part(name, role, bm, atts): MESHES[name] = (bm, role); PARTS[name] = {"Mesh": name, "Role": role, "Attachments": atts}
def piece(on, name, role, bm, **extra): MESHES[name] = (bm, role); PIECES.append(dict(Part=on, Name=name, Mesh=name, Role=role, **extra))

face_y = obj_bounds("Cabeza")[1].y; eye_z = obj_center("Blanco ojo L").z
part("Head", "Piel", join(["Cabeza", "Cuello"]),
     {"NeckRigAttachment": J["Neck"], "FaceFrontAttachment": Vector((0, face_y, eye_z)), "FaceCenterAttachment": Vector((0, 0, eye_z)),
      "HairAttachment": Vector((0, 0, hi_h.z)), "HatAttachment": Vector((0, 0, hi_h.z))})
piece("Head", "Banda", "Banda", join(["Cinta roja"]))
piece("Head", "Cabello1", "Cabello", join(["Base cabello"] + ["Mechon %02d" % i for i in range(15)]), Group="Cabello", Index=1)
piece("Head", "Cara1_Negro", "Negro", join(["Ceja L", "Ceja R", "Pupila L", "Pupila R", "Boca"]), Group="Cara", Index=1)
piece("Head", "Cara1_Blanco", "Blanco", join(["Blanco ojo L", "Blanco ojo R"]), Group="Cara", Index=1)
part("UpperTorso", "Camiseta", join(["Torso camiseta"]),
     {"WaistRigAttachment": J["Waist"], "NeckRigAttachment": J["Neck"], "NeckAttachment": J["Neck"],
      "LeftShoulderRigAttachment": J["LeftShoulder"], "RightShoulderRigAttachment": J["RightShoulder"],
      "BodyFrontAttachment": Vector((0, hi_t.y, (lo_t.z + hi_t.z) / 2)), "BodyBackAttachment": Vector((0, lo_t.y, (lo_t.z + hi_t.z) / 2)),
      "LeftCollarAttachment": Vector((J["LeftShoulder"].x * 0.6, 0, hi_t.z)), "RightCollarAttachment": Vector((J["RightShoulder"].x * 0.6, 0, hi_t.z))})
# Paneles turquesa: son planos de una cara. Roblox no dibuja la cara de atrás, así que se orientan hacia afuera.
panels = join(["Panel turquesa L", "Panel turquesa L.001", "Panel turquesa R", "Panel turquesa R.001"])
for f in panels.faces:
    if f.normal.dot(f.calc_center_median() - Vector((f.calc_center_median().x, 0, f.calc_center_median().z))) < 0: f.normal_flip()
piece("UpperTorso", "UT_Franjas", "Franjas", panels)
# El short completo va en la cadera (LowerTorso), sin cortarlo: así no cambia su forma (ver decisiones).
part("LowerTorso", "Shorts", join(["Short L", "Short R"]),
     {"RootRigAttachment": J["Root"], "WaistRigAttachment": J["Waist"], "LeftHipRigAttachment": J["LeftHip"], "RightHipRigAttachment": J["RightHip"],
      "WaistCenterAttachment": Vector((0, 0, lo_c.z)), "WaistFrontAttachment": Vector((0, hi_c.y, lo_c.z)), "WaistBackAttachment": Vector((0, lo_c.y, lo_c.z))})
piece("LowerTorso", "LT_Cintura", "Cintura", join(["Cintura marfil"]))
piece("LowerTorso", "LT_Franjas", "Franjas", join(["Franja short L", "Franja short R"]))

GLOVE_FRAMES = {}
for side, suf in SIDE_SRC.items():
    T_up, T_low = POSE[side]
    sh, el, wr = J[side + "Shoulder"], J[side + "Elbow"], J[side + "Wrist"]
    part(side + "UpperArm", "Piel", join(["Brazo " + suf], T_up),
         {side + "ShoulderRigAttachment": sh, side + "ElbowRigAttachment": el, side + "ShoulderAttachment": sh + Vector((0, 0, 0.2 * S))})
    part(side + "LowerArm", "Piel", join(["Antebrazo " + suf], T_low), {side + "ElbowRigAttachment": el, side + "WristRigAttachment": wr})
    glove = join(["Guante " + suf, "Pulgar " + suf], T_low); cuff = join(["Muneca " + suf], T_low)
    gc, gsize = bounds(glove)
    hand = bmesh.new(); bmesh.ops.create_cube(hand, size=1.0)
    bmesh.ops.scale(hand, vec=gsize * 0.5, verts=hand.verts); bmesh.ops.translate(hand, vec=gc, verts=hand.verts)
    grip = Vector(rbx(gc)) + Vector((0, 0.08, -0.08))  # BoxerRig pone el centro del guante en Grip*GloveOffset
    part(side + "Hand", "Piel", hand, {side + "WristRigAttachment": wr, side + "GripAttachment": ("rbx", list(grip) + [1, 0, 0, 0, 0, 1, 0, -1, 0])})
    # Guante y muñequera en el marco del guante de BoxerRig.Gloves (de la muñeca a los nudillos; arriba = adelante).
    c, w_ = Vector(rbx(gc)), Vector(rbx(wr))
    look = (c - w_).normalized(); right = look.cross(Vector((0, 0, -1))).normalized(); upv = right.cross(look)
    A = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))
    to_frame = (A.inverted() @ Matrix((right, upv, -look)) @ A).to_4x4() @ Matrix.Translation(-gc)
    for nm, bm_, role in ((side + "Guante", glove, "Guantes"), (side + "Munequera", cuff, "Munequera")):
        MESHES[nm + "_mundo"] = (bm_.copy(), role)  # solo para el render
        bmesh.ops.transform(bm_, matrix=to_frame, verts=bm_.verts); MESHES[nm] = (bm_, role)
    hip, knee, ankle = J[side + "Hip"], J[side + "Knee"], J[side + "Ankle"]
    part(side + "UpperLeg", "Piel", join(["Muslo " + suf]), {side + "HipRigAttachment": hip, side + "KneeRigAttachment": knee})
    part(side + "LowerLeg", "Piel", join(["Espinilla " + suf]), {side + "KneeRigAttachment": knee, side + "AnkleRigAttachment": ankle})
    piece(side + "LowerLeg", side + "LL_Bota", "Botas", join(["Cana bota " + suf]))
    piece(side + "LowerLeg", side + "LL_Banda", "Franjas", join(["Banda bota " + suf]))
    part(side + "Foot", "Botas", join(["Bota " + suf]), {side + "AnkleRigAttachment": ankle, side + "FootAttachment": Vector((ankle.x, ankle.y, 0))})
    piece(side + "Foot", side + "Suela", "Suela", join(["Suela " + suf]))

# ---------- objetos de salida (sin modificadores: la geometría ya trae el bisel del original) ----------
for o in list(bpy.data.objects): o.hide_set(True)
export = bpy.data.collections.new("Exportar"); bpy.context.scene.collection.children.link(export)
mats = {}
def material(role):
    if role not in mats:
        m = bpy.data.materials[ROLE_MATERIAL[role]]  # el material original, sin cambios
        mats[role] = m
    return mats[role]
def make(name, bm, role, coll, recenter=True):
    bm = bm.copy(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces) if not name.endswith("UT_Franjas") else None
    center, size = bounds(bm)
    # El importador de Roblox gira cada malla 180° en vertical (subida de prueba 100118317800288): se exporta ya
    # girada 180° (malla y posición) para que en Roblox quede tal cual, con las piezas alineadas al cuerpo.
    flip = Matrix.Rotation(math.pi, 4, "Z")
    if recenter:
        bmesh.ops.translate(bm, vec=-center, verts=bm.verts)
        bmesh.ops.transform(bm, matrix=flip, verts=bm.verts)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    obj = bpy.data.objects.new(name, me); obj.data.materials.append(material(role))
    if recenter: obj.location = flip @ center
    coll.objects.link(obj)
    return obj, center, size

spec = {"Scale": S, "Palette": PALETTE, "Hairs": ["Picos"], "Faces": ["Decidido"], "RootCenter": rbx(ROOT_CENTER),
        "Joints": {k: rbx(v) for k, v in J.items()}, "Parts": {}, "Pieces": [], "Gloves": {}, "Meshes": {}}
info = {}
for name, (bm, role) in MESHES.items():
    if name.endswith("_mundo"): continue
    obj, c, size = make("LP_" + name, bm, role, export)
    info[name] = (rbx(c), [round(size.x, 4), round(size.z, 4), round(size.y, 4)])
    spec["Meshes"][name] = {"Triangles": sum(len(p.vertices) - 2 for p in obj.data.polygons)}
for name, p in PARTS.items():
    c, size = info[p["Mesh"]]
    spec["Parts"][name] = {"Mesh": p["Mesh"], "Role": p["Role"], "Center": c, "Size": size,
                           "Attachments": {k: (v[1] if isinstance(v, tuple) else rbx(v)) for k, v in p["Attachments"].items()}}
for p in PIECES:
    c, size = info[p["Mesh"]]; spec["Pieces"].append(dict(p, Center=c, Size=size))
for side in ("Left", "Right"):
    spec["Gloves"][side] = {"HandWidth": info[side + "Hand"][1][0],
                            "Glove": {"Mesh": side + "Guante", "Size": info[side + "Guante"][1], "Offset": info[side + "Guante"][0]},
                            "Cuff": {"Mesh": side + "Munequera", "Size": info[side + "Munequera"][1], "Offset": info[side + "Munequera"][0]}}
json.dump(spec, open(os.path.join(OUT, "spec.json"), "w"), indent=1)
bpy.ops.object.select_all(action="DESELECT")
for o in export.objects: o.hide_set(False); o.select_set(True)
bpy.context.view_layer.objects.active = export.objects[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "personaje_lowpoly.glb"), export_format="GLB", use_selection=True,
                          export_yup=True, export_apply=True, export_normals=True)
print("EXPORTADO", len(export.objects), "mallas; triángulos", sum(m["Triangles"] for m in spec["Meshes"].values()))

if RENDER:  # mismo encuadre para el original y el armado (Workbench, color del material)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading
    sh.light = "STUDIO"; sh.color_type = "MATERIAL"; sh.show_cavity = False; sh.show_xray = False
    sc.render.resolution_x, sc.render.resolution_y = 600, 900
    for m in bpy.data.materials:
        n = m.node_tree.nodes.get("Principled BSDF") if m.node_tree else None
        if n: m.diffuse_color = n.inputs["Base Color"].default_value
    export.hide_render = True
    view = bpy.data.collections.new("Vista"); sc.collection.children.link(view)
    for name, (bm, role) in MESHES.items():
        if name.endswith(("Guante", "Munequera")): continue
        make("V_" + name, bm, role, view, recenter=False)
    originals = [o for o in O.values() if o.type == "MESH" and o.name != "Suelo estudio"]
    cam = bpy.data.objects.new("CamComp", bpy.data.cameras.new("CamComp")); cam.data.type = "ORTHO"
    sc.collection.objects.link(cam); sc.camera = cam
    def shoot(label, front, h, scale):
        for v, pos in (("frente", (0, front * 10, h)), ("lado", (front * 10, 0, h)), ("espalda", (0, -front * 10, h)),
                       ("tres_cuartos", (front * 6, front * 8, h + 1))):
            cam.location = Vector(pos); cam.data.ortho_scale = scale
            cam.rotation_euler = (Vector((0, 0, h)) - cam.location).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, "render_%s_%s.png" % (label, v)); bpy.ops.render.render(write_still=True)
    for o in originals: o.hide_render = False
    view.hide_render = True
    shoot("original", -1, 2.95, 6.4)
    for o in originals: o.hide_render = True
    view.hide_render = False
    shoot("armado", 1, 2.95 * S, 6.4 * S)
    print("RENDER OK")
