# Pule y arma para R15 el modelo low-poly de ChatGPT (docs/referencias/personaje-lowpoly/Boxeador_Anime.blend).
# Respeta sus formas: solo lo gira y escala a Roblox, pone los brazos en el ángulo de reposo del rig actual (el del C,
# para que las animaciones se vean igual), separa lo que venía junto (short en cadera y piernas), completa lo que
# faltaba (manos dentro de los guantes, tapas redondeadas en hombros, codos, cadera y rodillas) y le da bisel fino
# con normales ponderadas. Añade 3 peinados y 3 caras con su mismo estilo (el de ChatGPT es el principal).
# Uso (sin ejecutar scripts del .blend):
#   blender -b --disable-autoexec --factory-startup --python pulir_chatgpt.py -- modelo.blend carpeta_salida [render]
# Salidas: personaje_lowpoly.glb (mallas únicas, origen en el centro de su caja), spec.json (medidas en studs, ejes de
# Roblox: Y arriba, el personaje mira a -Z, +X es su derecha), render_*.png (si se pide).
# Respaldo: tools/lowpoly/personaje_lowpoly.py (modelo propio anterior, ya no se usa).
import bpy, bmesh, json, math, os, sys, colorsys
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = args[0], args[1]
RENDER = "render" in args
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=SRC, load_ui=False)

S = 0.9  # escala: ~5.3 studs con pelo a escala «Marcado», como el personaje actual
# Espacio de exportación (Blender): el personaje mira a +Y, Z arriba; el glTF lo convierte a Roblox (x, z, -y).
SRC2EXP = Matrix.Scale(S, 4) @ Matrix.Rotation(math.pi, 4, "Z")
def rbx(v): return [round(v.x, 4), round(v.z, 4), round(-v.y, 4)]
def exp(x, y, z): return Vector((x, -z, y))
SRC_OBJS = {o.name: o for o in bpy.data.objects}

# ---------- colores: los del modelo, un poco más vivos ----------
def srgb(c): return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055
def lin(c): return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def mat_color(name, boost=1.15):
    m = bpy.data.materials[name]
    c = m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value
    h, l, s = colorsys.rgb_to_hls(*(srgb(x) for x in c[:3]))
    r, g, b = colorsys.hls_to_rgb(h, l, min(1, s * boost))
    return [round(r * 255), round(g * 255), round(b * 255)]
PALETTE = {"Piel": mat_color("Piel dorada"), "Camiseta": mat_color("Azul noche"), "Shorts": mat_color("Azul noche"),
           "Franjas": mat_color("Turquesa"), "Cintura": mat_color("Marfil"), "Botas": mat_color("Azul noche"),
           "Suela": mat_color("Marfil"), "Banda": mat_color("Rojo guantes"), "Guantes": mat_color("Rojo guantes"),
           "Munequera": mat_color("Marfil"), "Cabello": mat_color("Cabello carbon", 1), "Negro": mat_color("Cabello carbon", 1),
           "Blanco": mat_color("Ojos", 1)}

# ---------- mallas del modelo original (con su bisel, sin sus normales) ----------
def mesh_of(name, pre=None, segments=None, solidify=None):
    o = SRC_OBJS[name]
    for m in o.modifiers:
        if m.type == "WEIGHTED_NORMAL": m.show_viewport = False
        if m.type == "BEVEL" and segments: m.segments = segments
    if solidify and not any(m.type == "SOLIDIFY" for m in o.modifiers):
        m = o.modifiers.new("Grosor", "SOLIDIFY"); m.thickness = solidify; m.offset = 0
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    me.transform(SRC2EXP @ (pre or Matrix.Identity(4)) @ o.matrix_world)
    return me

def bm_of(meshes, xform=None):
    bm = bmesh.new()
    for me in meshes:
        tmp = bmesh.new(); tmp.from_mesh(me)
        if xform: bmesh.ops.transform(tmp, matrix=xform, verts=tmp.verts)
        tmp_me = bpy.data.meshes.new("tmp"); tmp.to_mesh(tmp_me); tmp.free()
        bm.from_mesh(tmp_me); bpy.data.meshes.remove(tmp_me)
    return bm

def cut(bm, z, keep_above):
    """Corta a la altura z (espacio de exportación) y tapa el corte."""
    geom = list(bm.verts) + list(bm.edges) + list(bm.faces)
    res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, z), plane_no=(0, 0, 1),
                                 clear_inner=keep_above, clear_outer=not keep_above)
    edges = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
    if edges: bmesh.ops.holes_fill(bm, edges=edges, sides=0)
    return bm

def scale_about(bm, sx, sz):
    c = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
    for v in bm.verts:
        v.co.x = c.x + (v.co.x - c.x) * sx; v.co.y = c.y + (v.co.y - c.y) * sz
    return bm

def rounded_block(center, size, roundness=0.35, segments=2):
    """Tapa de articulación: bloque con bisel grueso (redondeado pero facetado, mismo estilo)."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(size) * roundness, segments=segments, affect="EDGES", profile=0.5)
    bmesh.ops.translate(bm, vec=Vector(center), verts=bm.verts)
    return bm

def bounds_exp(bm):
    xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]; zs = [v.co.z for v in bm.verts]
    lo, hi = Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))
    return (lo + hi) / 2, hi - lo

def axis_ends(name):
    o = SRC_OBJS[name]; mw = SRC2EXP @ o.matrix_world
    ax = (mw.to_3x3() @ Vector((0, 0, 1))).normalized()
    pts = [mw @ v.co for v in o.data.vertices]
    c = sum(pts, Vector()) / len(pts); ts = [(p - c).dot(ax) for p in pts]
    a, b = c + ax * min(ts), c + ax * max(ts)
    return (a, b) if a.z > b.z else (b, a)

def about(pivot, R): return Matrix.Translation(pivot) @ R @ Matrix.Translation(-pivot)
def rot_to(a, b): return a.rotation_difference(b).to_matrix().to_4x4()
def obj_center(name):
    o = SRC_OBJS[name]; mw = SRC2EXP @ o.matrix_world
    pts = [mw @ v.co for v in o.data.vertices]
    return sum(pts, Vector()) / len(pts)
def obj_bounds(name):
    o = SRC_OBJS[name]; mw = SRC2EXP @ o.matrix_world
    pts = [mw @ v.co for v in o.data.vertices]
    return Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))), Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))

# ---------- esqueleto (espacio de exportación) ----------
UP = Vector((0, 0, 1))
ARM_DIR = {"Left": Vector((-0.49, 0, -0.65)).normalized(), "Right": Vector((0.49, 0, -0.65)).normalized()}  # como el C
SRC_SIDE = {"Left": "R", "Right": "L"}  # el «R» de ChatGPT queda en -X (izquierda del personaje en Roblox)
lo_t, hi_t = obj_bounds("Torso camiseta"); lo_c, hi_c = obj_bounds("Cintura marfil"); lo_h, hi_h = obj_bounds("Cabeza")
J = {"Neck": Vector((0, 0, hi_t.z + 0.02)), "Waist": Vector((0, 0, (lo_t.z + hi_c.z) / 2)),
     "Root": Vector((0, 0, lo_c.z - 0.12 * S))}
arm_pose = {}
for side, suf in SRC_SIDE.items():
    top, bot = axis_ends("Brazo " + suf); ftop, fbot = axis_ends("Antebrazo " + suf)
    shoulder = top + (bot - top) * 0.22
    elbow = (bot + ftop) / 2; wrist = fbot + (ftop - fbot) * 0.06
    d = ARM_DIR[side]
    T_up = about(shoulder, rot_to((elbow - shoulder).normalized(), d))
    new_elbow = T_up @ elbow
    T_low = Matrix.Translation(new_elbow - elbow) @ about(elbow, rot_to((wrist - elbow).normalized(), d))
    arm_pose[side] = (T_up, T_low)
    J[side + "Shoulder"], J[side + "Elbow"], J[side + "Wrist"] = shoulder, new_elbow, T_low @ wrist
    lo_m, hi_m = obj_bounds("Muslo " + suf); lo_s, hi_s = obj_bounds("Espinilla " + suf); lo_b, hi_b = obj_bounds("Cana bota " + suf)
    x = obj_center("Muslo " + suf).x
    J[side + "Hip"] = Vector((x, 0, hi_m.z + 0.16 * S))
    J[side + "Knee"] = Vector((x, 0, (lo_m.z + hi_s.z) / 2))
    J[side + "Ankle"] = Vector((x, obj_center("Cana bota " + suf).y, lo_b.z - 0.02 * S))
ROOT_CENTER = Vector((0, 0, J["LeftHip"].z + 1))  # HumanoidRootPart 2x2x1, su base a la altura de la cadera

# ---------- piezas ----------
MESHES = {}   # nombre -> (bmesh en espacio de exportación, rol, bisel fino)
PARTS, PIECES = {}, []
def add_mesh(name, bm, role, fine=0.012): MESHES[name] = (bm, role, fine)
def add_part(part, mesh, role, bm, atts, fine=0.012):
    add_mesh(mesh, bm, role, fine); PARTS[part] = {"Mesh": mesh, "Role": role, "Attachments": atts}
def add_piece(part, mesh, role, bm, fine=0.012, **extra):
    add_mesh(mesh, bm, role, fine); PIECES.append(dict(Part=part, Name=mesh, Mesh=mesh, Role=role, **extra))

head_front = obj_bounds("Cabeza")[1].y  # la cara mira a +Y en exportación
eye_z = obj_center("Blanco ojo L").z
add_part("Head", "Head", "Piel", bm_of([mesh_of("Cabeza"), mesh_of("Cuello")]),
         {"NeckRigAttachment": J["Neck"], "FaceFrontAttachment": Vector((0, head_front, eye_z)), "FaceCenterAttachment": Vector((0, 0, eye_z)),
          "HairAttachment": Vector((0, 0, hi_h.z)), "HatAttachment": Vector((0, 0, hi_h.z))})
add_piece("Head", "Banda", "Banda", bm_of([mesh_of("Cinta roja")]))
add_part("UpperTorso", "UpperTorso", "Camiseta", bm_of([mesh_of("Torso camiseta")]),
         {"WaistRigAttachment": J["Waist"], "NeckRigAttachment": J["Neck"], "NeckAttachment": J["Neck"],
          "LeftShoulderRigAttachment": J["LeftShoulder"], "RightShoulderRigAttachment": J["RightShoulder"],
          "BodyFrontAttachment": Vector((0, hi_t.y, (lo_t.z + hi_t.z) / 2)), "BodyBackAttachment": Vector((0, lo_t.y, (lo_t.z + hi_t.z) / 2)),
          "LeftCollarAttachment": Vector((J["LeftShoulder"].x * 0.6, 0, hi_t.z)), "RightCollarAttachment": Vector((J["RightShoulder"].x * 0.6, 0, hi_t.z))})
add_piece("UpperTorso", "UT_Franjas", "Franjas", bm_of([mesh_of(n, solidify=0.02) for n in
          ("Panel turquesa L", "Panel turquesa L.001", "Panel turquesa R", "Panel turquesa R.001")]), fine=0.005)
# Short: la parte de arriba va en la cadera (LowerTorso), un poco más ancha para tapar el borde de las piernas.
HIP_CUT_TOP, HIP_CUT_LEG = J["LeftHip"].z - 0.10 * S, J["LeftHip"].z
pelvis = scale_about(cut(bm_of([mesh_of("Short L"), mesh_of("Short R")]), HIP_CUT_TOP, True), 1.015, 1.015)
add_part("LowerTorso", "LowerTorso", "Shorts", pelvis,
         {"RootRigAttachment": J["Root"], "WaistRigAttachment": J["Waist"], "LeftHipRigAttachment": J["LeftHip"], "RightHipRigAttachment": J["RightHip"],
          "WaistCenterAttachment": Vector((0, 0, lo_c.z)), "WaistFrontAttachment": Vector((0, hi_c.y, lo_c.z)), "WaistBackAttachment": Vector((0, lo_c.y, lo_c.z))})
add_piece("LowerTorso", "LT_Cintura", "Cintura", bm_of([mesh_of("Cintura marfil")]))
add_piece("LowerTorso", "LT_Franjas", "Franjas", scale_about(cut(bm_of([mesh_of("Franja short L"), mesh_of("Franja short R")]), HIP_CUT_TOP, True), 1.015, 1.015), fine=0.004)

for side, suf in SRC_SIDE.items():
    T_up, T_low = arm_pose[side]
    sh, el, wr = J[side + "Shoulder"], J[side + "Elbow"], J[side + "Wrist"]
    # Brazo, antebrazo y tapas redondeadas en hombro y codo.
    up_w = min(SRC_OBJS["Brazo " + suf].dimensions[:2]) * S; low_w = min(SRC_OBJS["Antebrazo " + suf].dimensions[:2]) * S
    add_part(side + "UpperArm", side + "UpperArm", "Piel", bm_of([mesh_of("Brazo " + suf)], T_up),
             {side + "ShoulderRigAttachment": sh, side + "ElbowRigAttachment": el, side + "ShoulderAttachment": sh + Vector((0, 0, 0.2 * S))})
    add_piece(side + "UpperArm", side + "UA_Hombro", "Piel", rounded_block(sh, (up_w * 0.98,) * 3, 0.32))
    add_part(side + "LowerArm", side + "LowerArm", "Piel", bm_of([mesh_of("Antebrazo " + suf)], T_low),
             {side + "ElbowRigAttachment": el, side + "WristRigAttachment": wr})
    add_piece(side + "LowerArm", side + "LA_Codo", "Piel", rounded_block(el, (low_w * 0.98,) * 3, 0.32))
    # Mano (oculta dentro del guante) y guante en el marco del guante de BoxerRig.
    glove_bm = bm_of([mesh_of("Guante " + suf, segments=3), mesh_of("Pulgar " + suf, segments=3)], T_low)
    cuff_bm = bm_of([mesh_of("Muneca " + suf, segments=2)], T_low)
    gc, gsize = bounds_exp(glove_bm)
    hand_size = (gsize.x * 0.55, gsize.y * 0.55, gsize.z * 0.6)
    grip_rbx = Vector(rbx(gc)) + Vector((0, 0.08, -0.08))  # BoxerRig pone el centro del guante en Grip*GloveOffset
    add_part(side + "Hand", side + "Hand", "Piel", rounded_block(gc, hand_size, 0.2),
             {side + "WristRigAttachment": wr, side + "GripAttachment": ("rbx", list(grip_rbx) + [1, 0, 0, 0, 0, 1, 0, -1, 0])})
    # Marco del guante (igual que BoxerRig.Gloves): mira de la muñeca a los nudillos, arriba = adelante (-Z de Roblox).
    c, w_ = Vector(rbx(gc)), Vector(rbx(wr))
    look = (c - w_).normalized(); right = look.cross(Vector((0, 0, -1))).normalized(); upv = right.cross(look)
    F = Matrix((right, upv, -look))  # filas: ejes del marco en Roblox
    A = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))  # exportación -> Roblox
    M3 = A.inverted() @ F @ A
    to_frame = M3.to_4x4() @ Matrix.Translation(-gc)
    for nm, bm_, role, seg in ((side + "Guante", glove_bm, "Guantes", 0.01), (side + "Munequera", cuff_bm, "Munequera", 0.008)):
        world = bm_.copy()
        bmesh.ops.transform(bm_, matrix=to_frame, verts=bm_.verts)
        add_mesh(nm, bm_, role, seg)
        MESHES[nm + "_mundo"] = (world, role, seg)  # solo para el render
    # Pierna: muslo con la parte de abajo del short y su franja; espinilla con caña, banda y rodilla; bota con suela.
    hip, knee, ankle = J[side + "Hip"], J[side + "Knee"], J[side + "Ankle"]
    add_part(side + "UpperLeg", side + "UpperLeg", "Piel", bm_of([mesh_of("Muslo " + suf)]),
             {side + "HipRigAttachment": hip, side + "KneeRigAttachment": knee})
    short_side = "Short " + suf
    add_piece(side + "UpperLeg", side + "UL_Short", "Shorts", cut(bm_of([mesh_of(short_side)]), HIP_CUT_LEG, False))
    add_piece(side + "UpperLeg", side + "UL_Franja", "Franjas", cut(bm_of([mesh_of("Franja short " + suf)]), HIP_CUT_LEG, False), fine=0.004)
    leg_w = min(SRC_OBJS["Muslo " + suf].dimensions[:2]) * S
    add_piece(side + "UpperLeg", side + "UL_Cadera", "Shorts", rounded_block(hip - Vector((0, 0, 0.05 * S)), (leg_w * 1.15, leg_w * 1.15, leg_w * 0.9), 0.3))
    add_part(side + "LowerLeg", side + "LowerLeg", "Piel", bm_of([mesh_of("Espinilla " + suf)]),
             {side + "KneeRigAttachment": knee, side + "AnkleRigAttachment": ankle})
    shin_w = min(SRC_OBJS["Espinilla " + suf].dimensions[:2]) * S
    add_piece(side + "LowerLeg", side + "LL_Rodilla", "Piel", rounded_block(knee, (shin_w * 0.98,) * 3, 0.32))
    add_piece(side + "LowerLeg", side + "LL_Bota", "Botas", bm_of([mesh_of("Cana bota " + suf)]))
    add_piece(side + "LowerLeg", side + "LL_Banda", "Franjas", bm_of([mesh_of("Banda bota " + suf)]))
    add_part(side + "Foot", side + "Foot", "Botas", bm_of([mesh_of("Bota " + suf)]),
             {side + "AnkleRigAttachment": ankle, side + "FootAttachment": Vector((ankle.x, ankle.y, 0))})
    add_piece(side + "Foot", side + "Suela", "Suela", bm_of([mesh_of("Suela " + suf)]))

# ---------- peinados: 1 = el de ChatGPT; 2-4 con sus mismas piezas (casquete biselado y mechones en cuña) ----------
def wedge(base, u, a, v, c, tip, r):
    """Mechón como los de ChatGPT: base rectangular (u*a ancho, v*c grueso) y arista en la punta a lo ancho (u*r),
    en coordenadas del .blend."""
    base, u, v, tip = Vector(base), Vector(u).normalized(), Vector(v).normalized(), Vector(tip)
    pts = [base + u * a + v * c, base - u * a + v * c, base - u * a - v * c, base + u * a - v * c, tip + u * r, tip - u * r]
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts]
    for f in ([0, 3, 2, 1], [0, 1, 5, 4], [2, 3, 4, 5], [3, 0, 4], [1, 2, 5]): bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("cuña"); bm.to_mesh(me); bm.free(); me.transform(SRC2EXP); return me

def hair(clumps, base_scale=(1, 1, 1), base_shift=(0, 0, 0)):
    o = SRC_OBJS["Base cabello"]; c = obj_bounds("Base cabello")
    pre = Matrix.Translation(Vector(base_shift) + o.location) @ Matrix.Diagonal((*base_scale, 1)) @ Matrix.Translation(-o.location)
    return bm_of([mesh_of("Base cabello", pre=pre)] + clumps)

HEAD_TOP = 5.09  # coordenadas del .blend: cabeza x ±0.56, frente en y=-0.45, atrás y=+0.42, de 4.07 a 5.09
def blade(base, tip, width, thick=0.12, ridge=0.07):
    """Mechón orientado de base a punta (el ancho va de lado, perpendicular a la dirección)."""
    base, tip = Vector(base), Vector(tip); d = (tip - base).normalized()
    side = d.cross(Vector((0, 0, 1))) if abs(d.z) < 0.95 else Vector((1, 0, 0))
    up = side.cross(d)
    return wedge(base, side, width, up, thick, tip, ridge)

hair_styles = [("Picos", hair([mesh_of("Mechon %02d" % i) for i in range(15)]))]
# 2. Corto: casquete más bajo y mechones cortos parejos hacia arriba y un poco hacia afuera.
corto = []
for i, x in enumerate((-0.42, -0.21, 0.0, 0.21, 0.42)):
    for j, y in enumerate((-0.30, -0.05, 0.20, 0.42)):
        corto.append(blade((x, y, 5.22), (x * 1.35, y * 1.25 - 0.04, 5.52 + 0.05 * ((i + j) % 2)), 0.13, 0.10, 0.04))
for sx in (-1, 1):
    for y in (-0.2, 0.15):
        corto.append(blade((sx * 0.55, y, 5.02), (sx * 0.78, y, 5.16), 0.12, 0.09, 0.04))
hair_styles.append(("Corto", hair(corto, (1.0, 1.0, 0.8), (0, 0, -0.05))))
# 3. Atrás: mechones largos peinados hacia la nuca, frente despejada.
atras = [blade((x, -0.25, 5.25), (x * 1.3, 0.85, 5.45 - abs(x) * 0.4), 0.17, 0.12, 0.05) for x in (-0.36, -0.12, 0.12, 0.36)]
atras += [blade((x, 0.15, 5.20), (x * 1.25, 0.95, 5.0), 0.16, 0.12, 0.05) for x in (-0.3, 0.0, 0.3)]
atras += [blade((sx * 0.5, 0.0, 5.05), (sx * 0.72, 0.65, 4.85), 0.14, 0.10, 0.04) for sx in (-1, 1)]
atras += [blade((x, 0.42, 4.95), (x * 1.2, 0.72, 4.55), 0.16, 0.10, 0.05) for x in (-0.25, 0.0, 0.25)]
hair_styles.append(("Atras", hair(atras)))
# 4. Alto: tres mechones verticales grandes y flequillo corto.
alto = [blade((x, 0.0, 5.25), (x * 1.6, 0.05, 6.05 - abs(x) * 0.9), 0.22, 0.16, 0.06) for x in (-0.28, 0.0, 0.28)]
alto += [blade((sx * 0.5, 0.05, 5.15), (sx * 0.95, 0.1, 5.55), 0.15, 0.11, 0.05) for sx in (-1, 1)]
alto += [blade((x, -0.38, 5.05), (x * 1.1, -0.55, 4.72), 0.14, 0.06, 0.04) for x in (-0.3, 0.0, 0.3)]
alto += [blade((x, 0.42, 5.05), (x * 1.2, 0.72, 4.65), 0.16, 0.10, 0.05) for x in (-0.3, 0.0, 0.3)]
hair_styles.append(("Alto", hair(alto)))
for i, (label, bm_) in enumerate(hair_styles, 1):
    add_piece("Head", "Cabello%d" % i, "Cabello", bm_, fine=0.01, Group="Cabello", Index=i)

# ---------- caras: 1 = la de ChatGPT; 2-4 con las mismas piezas recolocadas ----------
def feature(name, dz=0.0, rot=0.0, sx=1.0, sz=1.0, dx=0.0):
    o = SRC_OBJS[name]; c = o.location
    pre = Matrix.Translation(c + Vector((dx if o.location.x > 0 else -dx, 0, dz))) @ Matrix.Rotation(math.radians(rot if o.location.x > 0 else -rot), 4, "Y") \
        @ Matrix.Diagonal((sx, 1, sz, 1)) @ Matrix.Translation(-c)
    return mesh_of(name, pre=pre)
faces = [
    ("Decidido", {}),
    ("Tranquilo", {"Ceja": dict(dz=0.04, rot=-17.2), "Pupila": dict(dx=-0.02), "Boca": dict(sx=0.7)}),
    ("Sonrisa", {"Ceja": dict(dz=0.06, rot=-25), "Blanco ojo": dict(sz=0.8, dz=0.02), "Pupila": dict(sz=0.8, dz=0.02, dx=-0.03), "Boca": dict(sx=1.1, sz=2.6, dz=-0.01)}),
    ("Feroz", {"Ceja": dict(dz=-0.05, rot=12), "Blanco ojo": dict(sz=0.62, dz=-0.04), "Pupila": dict(sz=0.55, sx=0.8, dz=-0.05, dx=0.03), "Boca": dict(sx=0.8, sz=1.6)}),
]
for i, (label, tweaks) in enumerate(faces, 1):
    black, white = [], []
    for base in ("Ceja", "Pupila"):
        for suf in ("L", "R"): black.append(feature("%s %s" % (base, suf), **tweaks.get(base, {})))
    black.append(feature("Boca", **tweaks.get("Boca", {})))
    for suf in ("L", "R"): white.append(feature("Blanco ojo " + suf, **tweaks.get("Blanco ojo", {})))
    add_piece("Head", "Cara%d_Negro" % i, "Negro", bm_of(black), fine=0, Group="Cara", Index=i)
    add_piece("Head", "Cara%d_Blanco" % i, "Blanco", bm_of(white), fine=0, Group="Cara", Index=i)

# ---------- objetos finales con bisel fino y normales ponderadas ----------
for o in list(bpy.data.objects):
    o.hide_render = True; o.hide_set(True)
export = bpy.data.collections.new("Exportar"); bpy.context.scene.collection.children.link(export)
materials = {}
def material(role):
    if role not in materials:
        m = bpy.data.materials.new("LP_" + role); col = [lin(c / 255) for c in PALETTE[role]] + [1]
        m.diffuse_color = col; m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = col
        m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.8
        materials[role] = m
    return materials[role]

def finish(name, bm_, role, fine, collection, recenter=True):
    me = bpy.data.meshes.new(name)
    bmesh.ops.remove_doubles(bm_, verts=bm_.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm_, faces=bm_.faces)
    center, _ = bounds_exp(bm_)
    if recenter: bmesh.ops.translate(bm_, vec=-center, verts=bm_.verts)
    bm_.to_mesh(me)
    for p in me.polygons: p.use_smooth = True
    obj = bpy.data.objects.new(name, me); obj.data.materials.append(material(role))
    if recenter: obj.location = center
    if fine > 0:  # piezas diminutas (rasgos de la cara) sin bisel: no se notaría y cuesta triángulos
        b = obj.modifiers.new("BiselFino", "BEVEL"); b.width = fine; b.segments = 1 if role == "Cabello" else 2
        b.limit_method = "ANGLE"; b.angle_limit = math.radians(30); b.harden_normals = True
    w = obj.modifiers.new("Normales", "WEIGHTED_NORMAL"); w.keep_sharp = True
    collection.objects.link(obj)
    return obj

objs = {}
for name, (bm_, role, fine) in MESHES.items():
    if name.endswith("_mundo"): continue
    objs[name] = finish("LP_" + name, bm_.copy(), role, fine, export)

dg = bpy.context.evaluated_depsgraph_get()
def evaluated_bounds(obj):
    ev = obj.evaluated_get(dg); me = ev.to_mesh()
    pts = [obj.matrix_world @ v.co for v in me.vertices]; ev.to_mesh_clear()
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return (lo + hi) / 2, hi - lo, sum(len(p.vertices) - 2 for p in me.polygons) if False else None

def info(name):
    c, size, _ = evaluated_bounds(objs[name])
    return rbx(c), [round(size.x, 4), round(size.z, 4), round(size.y, 4)]

spec = {"Scale": S, "Palette": PALETTE, "Hairs": [h[0] for h in hair_styles], "Faces": [f[0] for f in faces],
        "RootCenter": rbx(ROOT_CENTER), "Joints": {k: rbx(v) for k, v in J.items()}, "Parts": {}, "Pieces": [], "Gloves": {}, "Meshes": {}}
for part, p in PARTS.items():
    c, size = info(p["Mesh"])
    atts = {}
    for k, v in p["Attachments"].items():
        atts[k] = v[1] if isinstance(v, tuple) else rbx(v)
    spec["Parts"][part] = {"Mesh": p["Mesh"], "Role": p["Role"], "Center": c, "Size": size, "Attachments": atts}
for piece in PIECES:
    c, size = info(piece["Mesh"]); spec["Pieces"].append(dict(piece, Center=c, Size=size))
for side in ("Left", "Right"):
    g, gs = info(side + "Guante"); m, ms = info(side + "Munequera")
    hand = spec["Parts"][side + "Hand"]["Size"]
    spec["Gloves"][side] = {"HandWidth": hand[0], "Glove": {"Mesh": side + "Guante", "Size": gs, "Offset": g},
                            "Cuff": {"Mesh": side + "Munequera", "Size": ms, "Offset": m}}
for name, o in objs.items():
    ev = o.evaluated_get(dg); me = ev.to_mesh()
    spec["Meshes"][name] = {"Triangles": sum(len(p.vertices) - 2 for p in me.polygons)}; ev.to_mesh_clear()
json.dump(spec, open(os.path.join(OUT, "spec.json"), "w"), indent=1)

bpy.ops.object.select_all(action="DESELECT")
for o in export.objects: o.hide_set(False); o.select_set(True)
bpy.context.view_layer.objects.active = export.objects[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "personaje_lowpoly.glb"), export_format="GLB", use_selection=True,
                          export_yup=True, export_apply=True, export_normals=True)
print("EXPORTADO", len(export.objects), "mallas; triángulos", sum(m["Triangles"] for m in spec["Meshes"].values()),
      "máx", max(m["Triangles"] for m in spec["Meshes"].values()))

# ---------- render comparativo: original de ChatGPT y pulido, mismas vistas ----------
if RENDER:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
    sc.display.shading.show_cavity = False
    sc.display.shading.show_xray = False  # el .blend trae rayos X encendidos
    sc.display.shading.show_backface_culling = False
    export.hide_render = True  # las mallas de exportación (guantes en su marco, en el origen) no salen en el render
    sc.render.resolution_x, sc.render.resolution_y = 600, 900
    sc.world = sc.world or bpy.data.worlds.new("W"); sc.world.color = (0.8, 0.8, 0.82)
    sc.render.film_transparent = False
    for m in bpy.data.materials:  # Workbench usa el color de vista: se copia del color base del original
        if m.node_tree and m.node_tree.nodes.get("Principled BSDF") and not m.name.startswith("LP_"):
            m.diffuse_color = m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value
    view = bpy.data.collections.new("Vista"); sc.collection.children.link(view)
    for name, (bm_, role, fine) in MESHES.items():
        if name.endswith(("Guante", "Munequera")) and not name.endswith("_mundo"): continue
        if name.startswith(("Cabello", "Cara")) and not name.startswith(("Cabello1", "Cara1_")): continue
        finish("V_" + name, bm_.copy(), role, fine, view, recenter=False)
    cam_data = bpy.data.cameras.new("CamComp"); cam_data.type = "ORTHO"; cam_data.ortho_scale = 6.4
    cam = bpy.data.objects.new("CamComp", cam_data); sc.collection.objects.link(cam); sc.camera = cam
    originals = [o for o in bpy.data.objects if o.type == "MESH" and o.users_collection and o.users_collection[0].name not in ("Exportar", "Vista") and o.name != "Suelo estudio"]
    def shoot(label, front_y, height, scale):
        target = Vector((0, 0, height))
        for view_name, pos in (("frente", (0, front_y * 10, height)), ("lado", (10 if front_y > 0 else -10, 0, height)),
                               ("espalda", (0, -front_y * 10, height)), ("tres_cuartos", (6 if front_y > 0 else -6, front_y * 8, height + 1))):
            cam.location = Vector(pos); cam.data.ortho_scale = scale
            cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, "render_%s_%s.png" % (label, view_name))
            bpy.ops.render.render(write_still=True)
    for o in originals: o.hide_render = False
    for o in view.objects: o.hide_render = True
    shoot("original", -1, 2.95, 6.4)       # el original mira a -Y y mide ~5.9
    for o in originals: o.hide_render = True
    for o in view.objects: o.hide_render = False
    shoot("pulido", 1, 2.95 * S, 6.4 * S)  # el pulido mira a +Y, escalado por S
    print("RENDER OK")
