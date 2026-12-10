# Personaje low-poly facetado (referencia: docs/referencias/personaje-objetivo.png), modelado por script.
# Uso: blender -b --factory-startup --python personaje_lowpoly.py -- carpeta_salida [render]
# Salidas en carpeta_salida:
#   personaje_lowpoly.glb  -> solo las mallas únicas (una por objeto, origen en el centro de su caja), para subir
#   manifiesto.json        -> tamaño y centro de cada malla, piezas del personaje y articulaciones (studs, ejes Roblox)
#   render_*.png           -> vistas de frente, lado y espalda (si se pasa "render")
# Todo se escribe en coordenadas de Roblox (Y arriba, el personaje mira a -Z, +X es su derecha; suelo en Y=0)
# y se convierte a Blender (x, -z, y) al crear los vértices; el exportador glTF (Y arriba) lo devuelve igual.
import bpy, bmesh, json, math, sys, os
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["."]
OUT = args[0]
RENDER = "render" in args
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)

# ---------- utilidades de geometría (listas de vértices y caras en ejes Roblox) ----------
class Shape:
    def __init__(self): self.v, self.f = [], []
    def add(self, verts, faces):
        o = len(self.v); self.v += [tuple(p) for p in verts]; self.f += [[o + i for i in face] for face in faces]
        return self
    def extend(self, other): return self.add(other.v, other.f)
    def map(self, fn):
        s = Shape(); s.v = [tuple(fn(Vector(p))) for p in self.v]; s.f = [list(f) for f in self.f]; return s

def octagon(w, d, ch, cx=0.0, cz=0.0):
    hw, hd = w / 2, d / 2
    ch = min(ch, hw * 0.95, hd * 0.95)
    return [(cx + x, cz + z) for x, z in [(hw - ch, -hd), (hw, -hd + ch), (hw, hd - ch), (hw - ch, hd),
                                         (-hw + ch, hd), (-hw, hd - ch), (-hw, -hd + ch), (-hw + ch, -hd)]]

def loft(rings, cap=True):
    """rings: (y, w, d, chaflán[, cx, cz]) de abajo arriba -> sólido facetado cerrado."""
    s = Shape(); n = 8
    for r in rings:
        y, w, d, ch = r[:4]; cx = r[4] if len(r) > 4 else 0.0; cz = r[5] if len(r) > 5 else 0.0
        s.v += [(x, y, z) for x, z in octagon(w, d, ch, cx, cz)]
    for i in range(len(rings) - 1):
        a, b = i * n, (i + 1) * n
        for k in range(n):
            s.f.append([a + k, a + (k + 1) % n, b + (k + 1) % n, b + k])
    if cap:
        s.f.append(list(range(n))[::-1]); s.f.append([len(rings) * n - n + k for k in range(n)])
    return s

def box(x0, x1, y0, y1, z0, z1):
    v = [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1), (x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)]
    return Shape().add(v, [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]])

def prism(poly, z0, z1):
    """Polígono en XY (cara), extruido en Z: rasgos de la cara."""
    n = len(poly); v = [(x, y, z0) for x, y in poly] + [(x, y, z1) for x, y in poly]
    f = [list(range(n)), list(range(n, 2 * n))] + [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)]
    return Shape().add(v, f)

def spike(base, direction, length, a, b, roll=0.0):
    """Pico de pelo: pirámide de base rectangular (a x b) apuntando en direction."""
    d = Vector(direction).normalized(); base = Vector(base)
    hint = Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((0, 0, 1))
    u = d.cross(hint).normalized(); w = u.cross(d).normalized()
    cu, su = math.cos(roll), math.sin(roll)
    u, w = u * cu + w * su, w * cu - u * su
    pts = [base + u * a + w * b, base - u * a + w * b, base - u * a - w * b, base + u * a - w * b, base + d * length]
    return Shape().add(pts, [[0, 1, 2, 3], [0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]])

def mirror_x(s): return s.map(lambda p: Vector((-p.x, p.y, p.z)))

# ---------- medidas (studs, suelo en 0; el personaje mide ~5.3 con pelo, a escala «Marcado») ----------
J = {  # articulaciones (lado izquierdo en -X)
    "Root": (0, 2.45, 0), "Waist": (0, 2.72, 0), "Neck": (0, 3.86, 0),
    "Shoulder": (-0.64, 3.64, 0), "Elbow": (-0.68, 3.06, 0), "Wrist": (-0.68, 2.54, 0),
    "Hip": (-0.27, 2.22, 0), "Knee": (-0.27, 1.30, 0), "Ankle": (-0.27, 0.46, 0.02),
}
ROOT_CENTER = (0, 3.22, 0)  # centro de HumanoidRootPart (2 x 2 x 1)
FACE_Z = -0.40               # plano de la cara
L = {}  # mallas únicas: nombre -> (Shape, rol de color)

def limb(name, rings, role, x):
    L[name] = (loft([(y, w, d, ch, x, 0) for y, w, d, ch in rings]), role)

# Cabeza (con cuello y orejas): bloque facetado, mandíbula más angosta, cara plana.
head = loft([(3.74, 0.30, 0.30, 0.06), (3.97, 0.30, 0.30, 0.06)])
head.extend(loft([(3.90, 0.68, 0.74, 0.12, 0, 0.02), (3.97, 0.76, 0.80, 0.12), (4.50, 0.82, 0.80, 0.12),
                  (4.64, 0.74, 0.72, 0.16), (4.70, 0.56, 0.54, 0.16)]))
for sx in (-1, 1):
    head.extend(box(sx * 0.40, sx * 0.45, 4.12, 4.34, -0.02, 0.12))
L["Head"] = (head, "Piel")
L["Banda"] = (loft([(4.38, 0.875, 0.855, 0.13), (4.53, 0.875, 0.855, 0.13)]), "Banda")

# Torso: camiseta sin mangas (más ancha arriba), franjas verde azulado a los lados.
L["UpperTorso"] = (loft([(2.68, 0.84, 0.52, 0.10), (3.15, 0.90, 0.56, 0.10), (3.60, 1.00, 0.58, 0.12),
                         (3.80, 0.90, 0.52, 0.14), (3.88, 0.56, 0.40, 0.12)]), "Camiseta")
stripes = Shape()
for sx in (-1, 1):
    stripes.extend(loft([(2.70, 0.12, 0.545, 0.03, sx * 0.39, 0), (3.10, 0.12, 0.585, 0.03, sx * 0.42, 0),
                         (3.50, 0.10, 0.60, 0.03, sx * 0.43, 0)]))
L["UT_Franjas"] = (stripes, "Franjas")
L["LowerTorso"] = (loft([(2.12, 0.98, 0.60, 0.10), (2.56, 0.94, 0.58, 0.10)]), "Shorts")
L["LT_Cintura"] = (loft([(2.52, 0.97, 0.62, 0.11), (2.73, 0.94, 0.60, 0.11)]), "Crema")
hs = Shape()
for sx in (-1, 1):
    hs.extend(box(sx * 0.475 - 0.02, sx * 0.475 + 0.02, 2.14, 2.53, -0.09, 0.09))
L["LT_Franjas"] = (hs, "Franjas")

# Brazos (piel), mano oculta dentro del guante.
x = J["Shoulder"][0]
limb("UpperArm", [(3.03, 0.32, 0.34, 0.07), (3.28, 0.40, 0.42, 0.09), (3.52, 0.46, 0.46, 0.11), (3.76, 0.47, 0.46, 0.12), (3.90, 0.36, 0.38, 0.12)], "Piel", J["Elbow"][0])
limb("LowerArm", [(2.48, 0.28, 0.30, 0.06), (2.70, 0.35, 0.37, 0.07), (2.92, 0.37, 0.39, 0.08), (3.09, 0.33, 0.35, 0.07)], "Piel", J["Elbow"][0])
limb("Hand", [(2.16, 0.24, 0.28, 0.06), (2.54, 0.26, 0.28, 0.06)], "Piel", J["Wrist"][0])

# Piernas: muslo de piel bajo el short, pantorrilla, bota alta azul marino con franja, suela crema.
hx = J["Hip"][0]
limb("UpperLeg", [(1.27, 0.36, 0.38, 0.08), (1.66, 0.42, 0.44, 0.09)], "Piel", hx)
limb("UL_Short", [(1.62, 0.54, 0.56, 0.10), (2.30, 0.54, 0.58, 0.10)], "Shorts", hx)
L["UL_Franja"] = (box(hx - 0.30, hx - 0.25, 1.62, 2.20, -0.08, 0.08), "Franjas")
limb("LowerLeg", [(0.84, 0.33, 0.35, 0.07), (1.06, 0.38, 0.40, 0.08), (1.33, 0.35, 0.37, 0.07)], "Piel", hx)
limb("LL_Bota", [(0.40, 0.42, 0.44, 0.08), (0.90, 0.45, 0.47, 0.09)], "Botas", hx)
limb("LL_Banda", [(0.62, 0.47, 0.49, 0.09), (0.72, 0.47, 0.49, 0.09)], "Franjas", hx)
L["Foot"] = (loft([(0.09, 0.44, 0.68, 0.08, hx, -0.10), (0.25, 0.44, 0.66, 0.08, hx, -0.10),
                    (0.35, 0.42, 0.46, 0.08, hx, 0.0), (0.48, 0.42, 0.44, 0.08, hx, 0.02)]), "Botas")
L["Suela"] = (loft([(0.0, 0.48, 0.74, 0.09, hx, -0.10), (0.10, 0.48, 0.74, 0.09, hx, -0.10)]), "Crema")

# Guante (marco del guante: -Z hacia los nudillos, +Z hacia la muñeca, +Y del lado del pulgar; centro en 0).
def along_z(s):  # loft hecho en Y -> se acuesta sobre Z (y -> -z, z -> y)
    return s.map(lambda p: Vector((p.x, p.z, -p.y)))
glove = along_z(loft([(-0.20, 0.34, 0.36, 0.08), (-0.06, 0.44, 0.48, 0.11), (0.14, 0.46, 0.50, 0.12),
                      (0.26, 0.36, 0.40, 0.12)]))
glove.extend(along_z(loft([(-0.10, 0.17, 0.15, 0.04, 0, 0.22), (0.10, 0.16, 0.13, 0.05, 0.02, 0.25)])))
glove = glove.map(lambda p: p * 1.15)
L["Guante"] = (glove, "Guantes")
L["Munequera"] = (along_z(loft([(-0.46, 0.40, 0.42, 0.10), (-0.22, 0.42, 0.44, 0.10)])), "Crema")

# ---------- peinados (negro, picos geométricos) ----------
def hair_base(back=True, sides=True, top=4.86):
    # Casquete sobre la banda (la banda queda a la vista), nuca y mechones sobre las orejas.
    s = loft([(4.50, 0.90, 0.88, 0.15), (4.70, 0.92, 0.90, 0.16), (top, 0.70, 0.70, 0.18)])
    if back: s.extend(loft([(3.98, 0.74, 0.24, 0.08, 0, 0.33), (4.30, 0.86, 0.30, 0.09, 0, 0.31), (4.56, 0.90, 0.40, 0.10, 0, 0.24)]))
    return s

def back_clumps(k=1.0, low=True):
    """Mechones de la nuca y de los lados (hacia atrás y abajo), para que ningún peinado parezca casco."""
    items = [((-0.24, 4.62, 0.36), (-0.4, 0.3, 1), 0.40 * k, 0.20, 0.13, 0.3), ((0.24, 4.62, 0.36), (0.45, 0.25, 1), 0.40 * k, 0.20, 0.13, -0.3),
             ((0.00, 4.66, 0.38), (0, 0.35, 1), 0.42 * k, 0.22, 0.14, 0.0),
             ((-0.26, 4.36, 0.40), (-0.5, -0.35, 1), 0.34 * k, 0.20, 0.12, 0.0), ((0.26, 4.36, 0.40), (0.5, -0.35, 1), 0.34 * k, 0.20, 0.12, 0.0),
             ((0.00, 4.36, 0.44), (0, -0.4, 1), 0.36 * k, 0.22, 0.12, 0.0),
             ((-0.44, 4.44, 0.16), (-0.8, -0.35, 0.3), 0.30 * k, 0.17, 0.10, 0.0), ((0.44, 4.44, 0.16), (0.8, -0.3, 0.35), 0.30 * k, 0.17, 0.10, 0.0),
             ((-0.44, 4.42, -0.08), (-0.35, -1, 0.0), 0.24 * k, 0.12, 0.06, 0.0), ((0.44, 4.42, -0.08), (0.35, -1, 0.0), 0.24 * k, 0.12, 0.06, 0.0)]
    if low:
        items += [((-0.20, 4.10, 0.40), (-0.4, -0.8, 0.6), 0.28 * k, 0.18, 0.10, 0.0), ((0.20, 4.10, 0.40), (0.4, -0.8, 0.6), 0.28 * k, 0.18, 0.10, 0.0)]
    return items

def clumps(s, items):
    for b, d, l, a, c, r in items: s.extend(spike(b, d, l, a, c, r))
    return s

def hair_picos():  # como la referencia: mechones gruesos arriba, a los lados, atrás y flequillo sobre la frente
    return clumps(hair_base(), [
        # arriba
        ((0.02, 4.80, -0.08), (0.08, 1, -0.30), 0.56, 0.22, 0.15, 0.2), ((-0.24, 4.76, -0.02), (-0.55, 1, -0.15), 0.52, 0.20, 0.14, -0.3),
        ((0.26, 4.76, 0.0), (0.65, 1, -0.05), 0.50, 0.20, 0.14, 0.4), ((0.04, 4.80, 0.22), (0.12, 0.9, 0.55), 0.48, 0.22, 0.15, 0.1),
        ((-0.20, 4.78, 0.22), (-0.45, 0.9, 0.45), 0.42, 0.18, 0.13, -0.2),
        # lados hacia afuera
        ((-0.40, 4.62, 0.02), (-1, 0.55, -0.1), 0.40, 0.18, 0.12, 0.2), ((0.40, 4.62, 0.02), (1, 0.6, -0.15), 0.42, 0.18, 0.12, -0.2),
    ] + back_clumps() + [
        # flequillo: mechones que caen sobre la banda
        ((-0.26, 4.66, -0.40), (-0.3, -1, -0.2), 0.32, 0.15, 0.07, 0.0), ((0.00, 4.68, -0.42), (0.12, -1, -0.25), 0.40, 0.16, 0.07, 0.0),
        ((0.27, 4.66, -0.40), (0.35, -1, -0.15), 0.30, 0.14, 0.07, 0.0), ((-0.40, 4.62, -0.32), (-0.55, -1, -0.1), 0.34, 0.12, 0.07, 0.0),
        ((0.40, 4.62, -0.32), (0.55, -1, -0.1), 0.34, 0.12, 0.07, 0.0),
    ])

def hair_corto():  # picos cortos parejos, sin flequillo, nuca corta
    s = loft([(4.50, 0.87, 0.85, 0.14), (4.64, 0.87, 0.85, 0.15), (4.74, 0.66, 0.66, 0.18)])
    s.extend(loft([(4.20, 0.74, 0.20, 0.07, 0, 0.33), (4.56, 0.86, 0.34, 0.09, 0, 0.27)]))
    for i in range(6):
        for j in range(5):
            x = -0.36 + i * 0.144; z = -0.30 + j * 0.15
            s.extend(spike((x, 4.70, z), (x * 0.9, 1, z * 0.9 + 0.1), 0.20 + 0.04 * ((i + j) % 2), 0.09, 0.08, 0.3 * (i - j)))
    for sx in (-1, 1):
        for z in (-0.18, 0.05, 0.28):
            s.extend(spike((sx * 0.43, 4.56, z), (sx, 0.25, 0.2), 0.16, 0.10, 0.08, 0.0))
    for x in (-0.24, 0.0, 0.24):
        s.extend(spike((x, 4.40, 0.42), (x, -0.5, 1), 0.18, 0.12, 0.08, 0.0))
    return s

def hair_atras():  # peinado hacia atrás: picos largos que salen hacia la nuca
    s = hair_base(sides=True)
    for b, d, l, a in [((0, 4.82, -0.20), (0, 0.55, 1), 0.60, 0.20), ((-0.24, 4.78, -0.15), (-0.35, 0.45, 1), 0.56, 0.16),
                       ((0.24, 4.78, -0.15), (0.35, 0.45, 1), 0.56, 0.16), ((0, 4.70, 0.20), (0, 0.1, 1), 0.52, 0.20),
                       ((-0.30, 4.60, 0.20), (-0.4, 0.0, 1), 0.46, 0.15), ((0.30, 4.60, 0.20), (0.4, 0.0, 1), 0.46, 0.15),
                       ((0, 4.40, 0.40), (0, -0.4, 1), 0.38, 0.18), ((-0.36, 4.70, -0.25), (-0.6, 0.6, 0.6), 0.34, 0.12),
                       ((0.36, 4.70, -0.25), (0.6, 0.6, 0.6), 0.34, 0.12)]:
        s.extend(spike(b, d, l, a, a * 0.65, 0.0))
    return clumps(s, back_clumps(1.2))

def hair_alto():  # pico alto vertical (estilo flama), con flequillo corto
    s = hair_base()
    for b, d, l, a, r in [((0, 4.82, 0.0), (0, 1, 0.05), 0.80, 0.24, 0.0), ((-0.20, 4.80, 0.05), (-0.25, 1, 0.1), 0.66, 0.18, 0.3),
                          ((0.20, 4.80, 0.05), (0.25, 1, 0.1), 0.66, 0.18, -0.3), ((-0.10, 4.80, 0.25), (-0.1, 1, 0.4), 0.56, 0.18, 0.2),
                          ((0.12, 4.80, 0.25), (0.15, 1, 0.45), 0.56, 0.18, -0.2), ((-0.34, 4.68, 0.10), (-0.6, 1, 0.2), 0.44, 0.14, 0.0),
                          ((0.34, 4.68, 0.10), (0.6, 1, 0.2), 0.44, 0.14, 0.0), ((0, 4.62, -0.42), (0, -1, -0.35), 0.28, 0.16, 0.0),
                          ((-0.24, 4.62, -0.40), (-0.3, -1, -0.3), 0.26, 0.12, 0.0), ((0.24, 4.62, -0.40), (0.3, -1, -0.3), 0.26, 0.12, 0.0)]:
        s.extend(spike(b, d, l, a, a * 0.7, r))
    return clumps(s, back_clumps(0.9))

HAIRS = [("Picos", hair_picos), ("Corto", hair_corto), ("Atras", hair_atras), ("Alto", hair_alto)]
for i, (label, fn) in enumerate(HAIRS, 1):
    L["Cabello%d" % i] = (fn(), "Cabello")

# ---------- caras simples (rasgos en relieve plano sobre la cara) ----------
Z0, Z1 = FACE_Z - 0.012, FACE_Z + 0.03
def feat(poly): return prism(poly, Z0, Z1)
def sym(poly_left):  # devuelve el rasgo izquierdo y su espejo
    s = feat(poly_left); s.extend(feat([(-x, y) for x, y in poly_left][::-1])); return s

def face(brow, eye, pupil, mouth):
    black, white = Shape(), Shape()
    black.extend(sym(brow)); white.extend(sym(eye)); black.extend(sym(pupil))
    for m in mouth: black.extend(feat(m))
    # el negro sobresale un poco más que el blanco para que la pupila se vea encima
    black = black.map(lambda p: Vector((p.x, p.y, p.z - 0.006 if p.z < FACE_Z else p.z)))
    return black, white

FACES = [
    ("Decidido", face(brow=[(-0.05, 4.29), (-0.31, 4.36), (-0.31, 4.44), (-0.05, 4.36)],
                      eye=[(-0.07, 4.12), (-0.29, 4.12), (-0.29, 4.29), (-0.07, 4.25)],
                      pupil=[(-0.08, 4.12), (-0.17, 4.12), (-0.17, 4.265), (-0.08, 4.25)],
                      mouth=[[(-0.07, 4.02), (0.07, 4.02), (0.07, 4.045), (-0.07, 4.045)]])),
    ("Tranquilo", face(brow=[(-0.08, 4.36), (-0.28, 4.36), (-0.28, 4.40), (-0.08, 4.40)],
                       eye=[(-0.09, 4.16), (-0.26, 4.16), (-0.26, 4.29), (-0.09, 4.29)],
                       pupil=[(-0.135, 4.16), (-0.21, 4.16), (-0.21, 4.27), (-0.135, 4.27)],
                       mouth=[[(-0.05, 4.03), (0.05, 4.03), (0.05, 4.05), (-0.05, 4.05)]])),
    ("Sonrisa", face(brow=[(-0.08, 4.38), (-0.18, 4.42), (-0.28, 4.39), (-0.28, 4.35), (-0.18, 4.38), (-0.08, 4.34)],
                     eye=[(-0.09, 4.17), (-0.26, 4.17), (-0.26, 4.29), (-0.09, 4.29)],
                     pupil=[(-0.13, 4.17), (-0.21, 4.17), (-0.21, 4.27), (-0.13, 4.27)],
                     mouth=[[(-0.12, 4.07), (0.12, 4.07), (0.08, 4.00), (-0.08, 4.00)]])),
    ("Feroz", face(brow=[(-0.05, 4.27), (-0.30, 4.38), (-0.30, 4.45), (-0.05, 4.33)],
                   eye=[(-0.08, 4.15), (-0.27, 4.15), (-0.27, 4.25), (-0.08, 4.21)],
                   pupil=[(-0.08, 4.15), (-0.14, 4.15), (-0.14, 4.215), (-0.08, 4.21)],
                   mouth=[[(-0.09, 4.01), (0.09, 4.01), (0.07, 4.05), (-0.07, 4.05)]])),
]
for i, (label, (black, white)) in enumerate(FACES, 1):
    L["Cara%d_Negro" % i] = (black, "Negro")
    L["Cara%d_Blanco" % i] = (white, "Blanco")

# ---------- colores por defecto (sRGB 0-255), como la referencia ----------
PALETTE = {"Piel": (214, 150, 96), "Camiseta": (24, 32, 62), "Shorts": (24, 32, 62), "Franjas": (22, 160, 140),
           "Botas": (24, 32, 62), "Banda": (196, 38, 44), "Guantes": (196, 38, 44), "Crema": (236, 226, 200),
           "Cabello": (22, 22, 26), "Negro": (18, 18, 22), "Blanco": (240, 236, 226)}

# ---------- a Blender ----------
def to_blender(p): return (p[0], -p[2], p[1])
def srgb_to_linear(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
materials = {}
def material(role):
    if role not in materials:
        m = bpy.data.materials.new(role); m.use_nodes = True
        col = [srgb_to_linear(c) for c in PALETTE[role]] + [1]
        bsdf = m.node_tree.nodes.get("Principled BSDF"); bsdf.inputs["Base Color"].default_value = col
        bsdf.inputs["Roughness"].default_value = 0.8
        m.diffuse_color = col; materials[role] = m
    return materials[role]

def make_object(name, shape, role, collection, offset=(0, 0, 0)):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    vs = [bm.verts.new(to_blender((p[0] + offset[0], p[1] + offset[1], p[2] + offset[2]))) for p in shape.v]
    for f in shape.f:
        try: bm.faces.new([vs[i] for i in f])
        except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh); bm.free()
    for poly in mesh.polygons: poly.use_smooth = False
    obj = bpy.data.objects.new(name, mesh); obj.data.materials.append(material(role))
    obj.color = [c / 255 for c in PALETTE[role]] + [1]
    collection.objects.link(obj)
    return obj

def bounds(shape):
    xs, ys, zs = zip(*shape.v)
    lo, hi = (min(xs), min(ys), min(zs)), (max(xs), max(ys), max(zs))
    return [round((a + b) / 2, 4) for a, b in zip(lo, hi)], [round(b - a, 4) for a, b in zip(lo, hi)]

export = bpy.data.collections.new("Exportar"); bpy.context.scene.collection.children.link(export)
manifest = {"Meshes": {}, "Joints": {k: list(v) for k, v in J.items()}, "RootCenter": list(ROOT_CENTER),
            "Palette": PALETTE, "Hairs": [h[0] for h in HAIRS], "Faces": [f[0] for f in FACES]}
for name, (shape, role) in L.items():
    center, size = bounds(shape)
    obj = make_object("LP_" + name, shape, role, export, offset=(-center[0], -center[1], -center[2]))
    obj.location = to_blender(center)
    manifest["Meshes"][name] = {"Center": center, "Size": size, "Role": role, "Triangles": sum(len(f) - 2 for f in shape.f)}
json.dump(manifest, open(os.path.join(OUT, "manifiesto.json"), "w"), indent=1)

bpy.ops.object.select_all(action="DESELECT")
for o in export.objects: o.select_set(True)
bpy.context.view_layer.objects.active = export.objects[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "personaje_lowpoly.glb"), export_format="GLB",
                          use_selection=True, export_yup=True, export_apply=True, export_normals=True)
print("EXPORTADO", len(export.objects), "mallas")

if RENDER:
    # Personaje armado para revisar: lado izquierdo tal cual, derecho en espejo; guantes en la mano (colgando).
    view = bpy.data.collections.new("Vista"); bpy.context.scene.collection.children.link(view)
    export.hide_render = True
    skip = {n for n in L if n.startswith(("Cabello", "Cara")) or n in ("Guante", "Munequera")}
    sided = {"UpperArm", "LowerArm", "Hand", "UpperLeg", "UL_Short", "UL_Franja", "LowerLeg", "LL_Bota", "LL_Banda", "Foot", "Suela"}
    for name, (shape, role) in L.items():
        if name in skip: continue
        make_object("V_" + name, shape, role, view)
        if name in sided: make_object("V_R_" + name, mirror_x(shape), role, view)
    make_object("V_Cabello", L["Cabello%d" % int(os.environ.get("LP_HAIR", "1"))][0], "Cabello", view)
    fi = int(os.environ.get("LP_FACE", "1"))
    make_object("V_CaraN", L["Cara%d_Negro" % fi][0], "Negro", view); make_object("V_CaraB", L["Cara%d_Blanco" % fi][0], "Blanco", view)
    for sx in (-1, 1):  # guante colgando: nudillos hacia abajo (-Z del guante -> -Y), pulgar hacia adelante
        for n, role in (("Guante", "Guantes"), ("Munequera", "Crema")):
            make_object("V_%s%d" % (n, sx), L[n][0].map(lambda p, sx=sx: Vector((sx * 0.68 + p.x, 2.24 + p.z, -p.y))), role, view)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "OBJECT"
    sc.display.shading.show_cavity = False
    sc.render.resolution_x, sc.render.resolution_y = 600, 900
    sc.world = bpy.data.worlds.new("W"); sc.world.color = (0.8, 0.8, 0.82)
    cam_data = bpy.data.cameras.new("Cam"); cam_data.type = "ORTHO"; cam_data.ortho_scale = 6.2
    cam = bpy.data.objects.new("Cam", cam_data); sc.collection.objects.link(cam); sc.camera = cam
    target = Vector(to_blender((0, 2.65, 0)))
    for label, pos in (("frente", (0, 2.65, -10)), ("lado", (-10, 2.65, 0)), ("espalda", (0, 2.65, 10)), ("tres_cuartos", (-6, 3.6, -8))):
        cam.location = Vector(to_blender(pos))
        cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(OUT, "render_%s.png" % label)
        bpy.ops.render.render(write_still=True)
    if "variantes" in args:  # primer plano de cada peinado (con la cara del mismo número), de 3/4 y de espalda
        cam_data.ortho_scale = 1.9; sc.render.resolution_x, sc.render.resolution_y = 500, 500
        old = [o for o in view.objects if o.name.startswith(("V_Cabello", "V_Cara"))]
        for o in old: o.hide_render = True
        head_t = Vector(to_blender((0, 4.4, 0)))
        for i in range(1, len(HAIRS) + 1):
            made = [make_object("H%d" % i, L["Cabello%d" % i][0], "Cabello", view),
                    make_object("FN%d" % i, L["Cara%d_Negro" % i][0], "Negro", view),
                    make_object("FB%d" % i, L["Cara%d_Blanco" % i][0], "Blanco", view)]
            for label, pos in (("frente", (-1.5, 4.6, -4)), ("espalda", (1.5, 4.7, 4))):
                cam.location = Vector(to_blender(pos))
                cam.rotation_euler = (head_t - cam.location).to_track_quat("-Z", "Y").to_euler()
                sc.render.filepath = os.path.join(OUT, "variante%d_%s.png" % (i, label))
                bpy.ops.render.render(write_still=True)
            for o in made: o.hide_render = True
    print("RENDER OK")
