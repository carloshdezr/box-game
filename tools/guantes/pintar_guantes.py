# Pinta las texturas de los guantes (2026-12-13) sobre los mapas horneados de modelo_guante.py: cada texel sabe su
# posición y normal 3D en el guante izquierdo (-Z nudillos, +Z muñeca, +Y pulgar, -X dorso). El derecho es el espejo.
# Uso: python pintar_guantes.py <carpeta_trabajo> [diseño ...]
# Sale en tools/lowpoly/exportar/guantes/: <diseño>_color.png (1024) y, si brilla, <diseño>_brillo.png (512);
# además rugosidad.png y metal_<diseño>.png donde hace falta.
# Diseños: base (para teñir con el color del guante: alfa 1 = se tiñe), basicos, vortice, plasma, celestiales,
# dragon, galaxia, cristal, corona, oro, corona_vip, lava (v5: plasma y lava con grietas orgánicas, 2026-12-14).
import sys, os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W = sys.argv[1]
ONLY = sys.argv[2:]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lowpoly", "exportar", "guantes")
os.makedirs(OUT, exist_ok=True)
pos = np.load(os.path.join(W, "bake", "guante_pos.npy")).astype(np.float32)
nor = np.load(os.path.join(W, "bake", "guante_nor.npy")).astype(np.float32)
used = pos[..., 3] > 0.5
P = (pos[..., :3] - 0.5) / 0.5
N = (nor[..., :3] - 0.5) / 0.5
N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-6)
X, Y, Z = P[..., 0], P[..., 1], P[..., 2]
NX, NY, NZ = N[..., 0], N[..., 1], N[..., 2]
S = P.shape[0]
rng = np.random.default_rng(7)


def C(*c): return np.array(c, np.float32) / 255
def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
def mix(a, b, t):
    t = np.asarray(t, np.float32)[..., None] if np.ndim(t) else t
    return a * (1 - t) + b * t


# ---------------------------------------------------------------- regiones
CUFF0 = 0.175
cuff = Z > CUFF0
# pulgar: cerca de su eje (de la base, junto a la muñeca, a la punta hacia los nudillos)
A0, A1 = np.array([0.12, 0.37, 0.26]), np.array([0.17, 0.27, -0.29])
d = A1 - A0
t = np.clip(((P - A0) @ d) / (d @ d), 0, 1)
dist_thumb = np.linalg.norm(P - (A0 + t[..., None] * d), axis=-1)
thumb = (dist_thumb < 0.15) & (Y > 0.25) & ~cuff
body = ~cuff & ~thumb
back = X < 0
# Ángulo alrededor de la muñequera y alrededor del perfil del puño (para punteadas)
phi = np.arctan2(Y, X)
theta = np.arctan2(Y, Z + 0.12)


def stitches(mask_line, param, freq):
    return mask_line & (np.mod(param * freq, 1.0) < 0.55)


# Ribete del costado (donde el dorso se une con la palma) y sus costuras.
rim = body & (np.abs(NX) < 0.075) & (Z < 0.1)
rim_st = body & (np.abs(np.abs(NX) - 0.13) < 0.018) & (Z < 0.08) & stitches(np.ones_like(used), theta, 34)
# Costuras de la muñequera (dos líneas punteadas cerca de cada orilla) y la línea del puño contra la muñequera.
cuff_st = cuff & ((np.abs(Z - 0.215) < 0.008) | (np.abs(Z - 0.675) < 0.008)) & stitches(np.ones_like(used), phi, 22)
cuff_rim = cuff & ((Z < 0.195) | (Z > 0.70))
thumb_seam = ~cuff & (np.abs(dist_thumb - 0.15) < 0.012) & (Y > 0.22)

# Estrella del dorso de la muñequera (lado -X del izquierdo; en el derecho queda del lado de fuera igual).
def star_mask(cy, cz, r, rot=0.0, side=back):
    ang = np.arctan2(Z - cz, Y - cy) - rot
    rad = np.hypot(Y - cy, Z - cz)
    k = np.mod(ang + math.pi / 2, 2 * math.pi / 5) - math.pi / 5
    # contorno de estrella de 5 picos: radio que oscila entre r y r*0.42
    edge = r * 0.42 / np.maximum(np.cos(k) * 0.42 + np.abs(np.sin(k)) * 0.9, 1e-3)
    edge = np.minimum(edge, r)
    return side & (rad < edge)
star = cuff & star_mask(0.0, 0.445, 0.13) & (X < -0.12)
star_ring = cuff & (X < -0.12) & (np.abs(np.hypot(Y, Z - 0.445) - 0.165) < 0.012)

# ---------------------------------------------------------------- sombreado pintado (suave; el juego pone la luz real)
L = np.array([-0.55, 0.45, -0.6]); L /= np.linalg.norm(L)
H = L + np.array([-0.6, 0.2, -0.3]); H /= np.linalg.norm(H)
ndl = np.clip(N @ L, 0, 1)
ndh = np.clip(N @ H, 0, 1)
ao = np.ones(used.shape, np.float32)
ao *= 1 - 0.38 * np.exp(-((Z - 0.17) / 0.045) ** 2) * (~cuff)        # puño contra la muñequera
ao *= 1 - 0.25 * np.exp(-((Z - 0.18) / 0.03) ** 2) * cuff
ao *= 1 - 0.35 * ss(0.22, 0.15, dist_thumb) * (~thumb) * (Y > 0.15)  # pliegue del pulgar
ao *= 1 - 0.3 * ss(0.09, 0.15, dist_thumb) * thumb * 0              # (reservado)
ao *= 1 - 0.18 * ss(0.05, 0.25, X) * np.exp(-((Z + 0.02) / 0.1) ** 2) * body  # pliegue de los dedos en la palma
ao *= 1 - 0.12 * ss(0.0, 0.3, NZ) * cuff * 0
shade = (0.78 + 0.3 * ndl) * ao


def finish(col, gloss=1.0, sheen=0.28):
    hi = sheen * gloss * ss(0.82, 0.985, ndh)
    out = col * shade[..., None] + hi[..., None]
    return np.clip(out, 0, 1)


def save(name, col, alpha=None, glow=None, metal=None):
    rgb = (np.clip(col, 0, 1) * 255).astype(np.uint8)
    if alpha is None:
        im = Image.fromarray(rgb, "RGB")
    else:
        a = (np.clip(alpha, 0, 1) * 255).astype(np.uint8)
        im = Image.fromarray(np.dstack([rgb, a]), "RGBA")
    im.save(os.path.join(OUT, f"{name}_color.png"))
    if glow is not None:
        g = Image.fromarray((np.clip(glow, 0, 1) * 255).astype(np.uint8), "L").resize((512, 512), Image.LANCZOS)
        g.save(os.path.join(OUT, f"{name}_brillo.png"))
    if metal is not None:
        Image.fromarray((np.clip(metal, 0, 1) * 255).astype(np.uint8), "L").resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, f"metal_{name}.png"))
    print("PINTADO", name)


def leather(base, dark, light=None):
    # Cuero: más claro en el dorso y los nudillos, más oscuro hacia la palma; grano fino.
    light = base if light is None else light
    k = ss(0.25, -0.35, X) * 0.6 + ss(0.0, -0.5, Z) * 0.4
    col = mix(dark, mix(base, light, ss(0.5, 1.0, k)), ss(0.0, 0.7, k))
    grain = (rng.random(used.shape).astype(np.float32) - 0.5) * 0.035
    return col + grain[..., None]


def cuff_paint(col, main, band, line=None):
    col[cuff] = main
    col[cuff_rim] = band
    col[cuff_st] = line if line is not None else band * 0.6
    return col


def common(col, piping, thread, cuffc, band, starc, thread_cuff=None):
    col = cuff_paint(col, cuffc, band, thread_cuff)
    col[rim] = piping
    col[rim_st] = thread
    col[thumb_seam] = col[thumb_seam] * 0.7
    col[star_ring] = starc
    col[star] = starc
    return col


# ---------------------------------------------------------------- dibujos 2D proyectados en el dorso
# Marco del dorso visto desde -X: u = (Y + 0.44) / 0.88 (derecha = pulgar), v = (Z + 0.6) / 0.78 (arriba = nudillos).
U = (Y + 0.44) / 0.88
V = (Z + 0.6) / 0.78
backmask = body & (X < -0.05) & (NX < -0.25)


def project(img, region=None):
    region = backmask if region is None else region
    arr = np.asarray(img.convert("RGBA"), np.float32) / 255
    h, w = arr.shape[:2]
    iu = np.clip((U * (w - 1)).astype(int), 0, w - 1)
    iv = np.clip((V * (h - 1)).astype(int), 0, h - 1)
    s = arr[iv, iu]
    s[..., 3] *= region * ss(-0.25, -0.5, NX)
    return s


def layer(col, s):
    a = s[..., 3:4]
    return col * (1 - a) + s[..., :3] * a


def phoenix(size=512, body=(236, 178, 58), line=(120, 70, 20), light=(255, 232, 140), deep=(214, 120, 30)):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    s = size
    def P(u, v): return (u * s, v * s)
    def feather(base, ang, length, width, fill):
        # pluma: hoja ancha con punta (lanceolada)
        ca, sa = math.cos(ang), math.sin(ang)
        nx, ny = -sa, ca
        pts = []
        for k in range(0, 11):
            t = k / 10
            w = width * math.sin(math.pi * min(t * 1.15, 1)) ** 0.8
            pts.append((base[0] + ca * length * t + nx * w, base[1] + sa * length * t + ny * w))
        for k in range(10, -1, -1):
            t = k / 10
            w = width * math.sin(math.pi * min(t * 1.15, 1)) ** 0.8
            pts.append((base[0] + ca * length * t - nx * w, base[1] + sa * length * t - ny * w))
        dr.polygon([P(*q) for q in pts], fill=fill + (255,), outline=line + (255,), width=4)
        dr.line([P(*base), P(base[0] + ca * length * 0.85, base[1] + sa * length * 0.85)], fill=light + (230,), width=3)
    # Cola de fuego: tres plumas anchas que caen y se abren
    for ang, L_, w in ((90, 0.42, 0.075), (110, 0.36, 0.06), (70, 0.36, 0.06), (128, 0.28, 0.05), (52, 0.28, 0.05)):
        feather((0.5, 0.52), math.radians(ang), L_, w, deep if ang != 90 else body)
    # Alas: dos capas de plumas en abanico (largas afuera, cortas y claras adentro)
    for side in (-1, 1):
        sh = (0.5 + side * 0.045, 0.36)
        for i in range(7):
            a = math.radians(-165 + i * 22) if side < 0 else math.radians(-15 - i * 22)
            feather(sh, a, 0.40 - abs(i - 2) * 0.03, 0.055, body)
        for i in range(5):
            a = math.radians(-160 + i * 24) if side < 0 else math.radians(-20 - i * 24)
            feather(sh, a, 0.2, 0.045, light)
    # Cuerpo, cuello y cabeza con cresta
    dr.ellipse([P(0.435, 0.27), P(0.565, 0.58)], fill=body + (255,), outline=line + (255,), width=4)
    dr.ellipse([P(0.452, 0.15), P(0.548, 0.27)], fill=body + (255,), outline=line + (255,), width=4)
    for k, a in enumerate((-30, -5, 20)):
        feather((0.49, 0.16), math.radians(-90 + a - 20), 0.1 - k * 0.01, 0.018, deep)
    dr.polygon([P(0.545, 0.195), P(0.61, 0.215), P(0.545, 0.235)], fill=(250, 140, 40, 255), outline=line + (255,))
    dr.ellipse([P(0.508, 0.19), P(0.53, 0.212)], fill=(200, 40, 20, 255))
    dr.line([P(0.5, 0.3), P(0.5, 0.55)], fill=light + (220,), width=5)
    return im


def dragon(size=512, body=(196, 28, 30), line=(60, 6, 10), light=(255, 110, 80)):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    s = size
    pts = []
    for i in range(80):
        t = i / 79
        u = 0.5 + 0.2 * math.sin(t * 2 * math.pi * 1.1 + 0.4) * (1 - 0.3 * t)
        v = 0.16 + 0.78 * t
        w = (0.095 * (1 - 0.7 * t) + 0.014)
        pts.append((u, v, w))
    # Alas de murciélago detrás del cuerpo (tercio de arriba)
    wing_c = (180, 30, 34)
    for side in (-1, 1):
        u0, v0, _ = pts[16]
        tips = [(u0 + side * 0.42, v0 - 0.14), (u0 + side * 0.44, v0 + 0.06), (u0 + side * 0.36, v0 + 0.2), (u0 + side * 0.2, v0 + 0.26)]
        poly = [(u0, v0 - 0.04), (u0 + side * 0.2, v0 - 0.2)] + tips + [(u0, v0 + 0.14)]
        dr.polygon([(a * s, b * s) for a, b in poly], fill=(110, 12, 18, 255), outline=line + (255,), width=5)
        for tx, ty in tips:  # dedos del ala
            dr.line([(u0 * s, (v0 - 0.02) * s), (tx * s, ty * s)], fill=wing_c + (255,), width=5)
    # Púas del lomo (lado derecho de la curva)
    for i in range(6, 76, 6):
        u, v, w = pts[i]
        u2, v2, _ = pts[i + 2]
        nx, ny = (v2 - v), -(u2 - u)
        n = math.hypot(nx, ny) or 1
        nx, ny = nx / n, ny / n
        tip = (u + nx * (w + 0.06), v + ny * (w + 0.06))
        dr.polygon([((u + nx * w * 0.8) * s, (v + ny * w * 0.8) * s), (tip[0] * s, tip[1] * s), ((u2 + nx * w * 0.8) * s, (v2 + ny * w * 0.8) * s)],
                   fill=line + (255,))
    for (u, v, w) in pts:  # contorno
        dr.ellipse([(u - w - 0.008) * s, (v - w - 0.008) * s, (u + w + 0.008) * s, (v + w + 0.008) * s], fill=line + (255,))
    for (u, v, w) in pts:
        dr.ellipse([(u - w) * s, (v - w) * s, (u + w) * s, (v + w) * s], fill=body + (255,))
    for j, (u, v, w) in enumerate(pts[::3]):  # escamas
        dr.arc([(u - w * 0.7) * s, (v - w * 0.7) * s, (u + w * 0.7) * s, (v + w * 0.7) * s], 200, 340, fill=light + (255,), width=2)
    # Cabeza con cuernos, hocico y ojo
    u, v, w = pts[0]
    head = [(u - 0.1, v + 0.02), (u - 0.05, v - 0.07), (u + 0.06, v - 0.08), (u + 0.15, v - 0.02), (u + 0.16, v + 0.03), (u + 0.04, v + 0.07), (u - 0.06, v + 0.07)]
    dr.polygon([(a * s, b * s) for a, b in head], fill=body + (255,), outline=line + (255,), width=5)
    for hx in (-0.05, 0.0):
        dr.polygon([((u + hx) * s, (v - 0.06) * s), ((u + hx - 0.05) * s, (v - 0.15) * s), ((u + hx + 0.03) * s, (v - 0.07) * s)], fill=(230, 200, 150, 255), outline=line + (255,))
    dr.ellipse([(u + 0.05) * s, (v - 0.035) * s, (u + 0.085) * s, (v - 0.005) * s], fill=(255, 220, 60, 255))
    dr.line([((u + 0.1) * s, (v + 0.04) * s), ((u + 0.16) * s, (v + 0.03) * s)], fill=line + (255,), width=3)
    return im


def noise3(freq, seed, octaves=3):
    # Ruido de valor 3D sencillo (suma de senos desfasados): basta para nubes y manchas.
    r = np.random.default_rng(seed)
    out = np.zeros(used.shape, np.float32)
    amp = 1.0
    for o in range(octaves):
        for _ in range(3):
            k = r.normal(size=3) * freq * (2 ** o)
            ph = r.random() * 6.28
            out += amp * np.sin(P @ k + ph)
        amp *= 0.5
    return out / 4


def voronoi_edges(npts, seed, scale=1.0):
    r = np.random.default_rng(seed)
    pts = r.uniform([-0.45, -0.5, -0.65], [0.45, 0.55, 0.3], size=(npts, 3)).astype(np.float32)
    flat = P[used]
    res = np.empty(len(flat), np.float32)
    for i in range(0, len(flat), 100000):
        d = np.linalg.norm(flat[i:i + 100000, None, :] - pts[None, :, :], axis=-1)
        d.sort(axis=1)
        res[i:i + 100000] = d[:, 1] - d[:, 0]
    e = np.full(used.shape, 1.0, np.float32)
    e[used] = res
    return e


# ---------------------------------------------------------------- diseños
def d_base():
    # Gris claro para teñir (alfa 1) con muñequera blanca, ribete, costuras y estrella sin teñir (alfa 0).
    col = leather(C(232, 232, 232), C(176, 176, 180), C(250, 250, 250))
    col = finish(col, sheen=0.16)
    tint = body | thumb
    col = cuff_paint(col, C(240, 240, 236), C(214, 214, 210), C(150, 150, 150))
    col[rim_st] = C(236, 236, 230)
    col[star] = C(40, 40, 46)
    col[star_ring] = C(40, 40, 46)
    alpha = (tint & ~rim_st).astype(np.float32)
    col[cuff] = finish(col, sheen=0.05)[cuff]
    save("base", col, alpha)


def d_basicos():
    col = leather(C(34, 34, 38), C(14, 14, 16), C(58, 58, 64))
    col = common(col, C(22, 22, 24), C(150, 150, 150), C(240, 240, 236), C(30, 30, 34), C(28, 28, 32), C(90, 90, 92))
    save("basicos", finish(col, sheen=0.32))


def d_vortice():
    col = leather(C(34, 98, 226), C(14, 36, 118), C(80, 150, 255))
    # Franja blanca en curva por el dorso (de la muñeca, lado contrario al pulgar, a los nudillos del lado del pulgar)
    tt = np.clip((Y + 0.44) / 0.88, 0, 1)
    zc = 0.08 - 0.62 * tt ** 1.25
    w = 0.025 + 0.06 * np.sin(np.pi * np.clip(tt * 1.05, 0, 1))
    dist = np.abs(Z - zc)
    sw = body & (X < 0.12) & (dist < w)
    edge = body & (X < 0.12) & (np.abs(dist - w) < 0.012)
    col[sw] = C(246, 248, 255)
    col[edge] = C(120, 200, 255)
    col = common(col, C(16, 44, 140), C(200, 225, 255), C(244, 246, 250), C(34, 98, 226), C(34, 98, 226), C(34, 98, 226))
    glow = (edge * 0.9 + star * 0.8 + star_ring * 0.8).astype(np.float32)
    save("vortice", finish(col, sheen=0.34), glow=glow)


def surface(p):
    """Texel del guante más cercano a un punto 3D (para que las grietas sigan la superficie)."""
    q = _flat[np.argmin(((_flat - p) ** 2).sum(1))]
    return q


_flat = P[used][::37]


def cracks(nodes, links, seed, wide=.0048, flare=.017, branches=2):
    """Grietas orgánicas: camino quebrado con curva entre nudos, ancho que se afina al alejarse del nudo (estrella de
    lados cóncavos en el cruce) y ramitas que mueren en punta. Devuelve la distancia con signo al borde (<0 adentro)."""
    r = np.random.default_rng(seed)
    nodes = [surface(np.array(n, np.float32)) for n in nodes]
    out = np.full(used.shape, 9.0, np.float32)

    def path(a, b, w0, w1, n=9, rough=.017):
        d = b - a
        L = float(np.linalg.norm(d))
        pts = []
        side = np.cross(d, r.normal(size=3)); side /= np.linalg.norm(side) + 1e-6
        bend = r.uniform(-.12, .12) * L
        for k in range(n + 1):
            t = k / n
            jig = r.normal(size=3) * rough * L * 1.6 * (0 < k < n)
            pts.append(surface(a + d * t + side * bend * math.sin(math.pi * t) + jig))
        for k in range(n):
            p0, p1 = pts[k], pts[k + 1]
            t0, t1 = k / n, (k + 1) / n
            w = lambda t: w0 * math.exp(-t * L / .030) + w1 * math.exp(-(1 - t) * L / .030) + wide * (1 if w1 else (1 - t)) * (.65 + .35 * math.sin(t * 17 + seed))
            lo, hi = np.minimum(p0, p1) - .07, np.maximum(p0, p1) + .07
            m = used & np.all((P > lo) & (P < hi), axis=-1)
            if not m.any():
                continue
            e = p1 - p0
            u = np.clip(((P[m] - p0) @ e) / (e @ e + 1e-9), 0, 1)
            dist = np.linalg.norm(P[m] - p0 - u[:, None] * e, axis=1)
            out[m] = np.minimum(out[m], dist - (w(t0) + (w(t1) - w(t0)) * u))
        return pts
    deg = [sum(q in l for l in links) for q in range(len(nodes))]
    for a, b in links:
        if deg[a] < 2:
            a, b = b, a
        pts = path(nodes[a], nodes[b], flare * r.uniform(.7, 1), flare * r.uniform(.7, 1) if deg[b] > 1 else 0, n=14)
        for _ in range(branches):
            k = int(r.integers(2, 8))
            d = r.normal(size=3); d -= d @ N_at(pts[k]) * N_at(pts[k]); d /= np.linalg.norm(d) + 1e-6
            path(pts[k], surface(pts[k] + d * r.uniform(.06, .15)), wide * .8, 0, n=5)
    return out


def N_at(p):
    m = np.argmin(((_flat - p) ** 2).sum(1))
    return N[used][::37][m]


def cuff_star4(col, band, core):
    """Muñequera de la referencia: dos bandas claras y estrella de 4 puntas dentro de un círculo."""
    b = cuff & ((np.abs(Z - .235) < .026) | (np.abs(Z - .655) < .026))
    col[b] = band
    y, z = np.abs(Y), np.abs(Z - .445)
    rad = np.hypot(y, z)
    st = cuff & (X < -.1) & (np.sqrt(y / .135) + np.sqrt(z / .135) < 1)
    ring = cuff & (X < -.1) & (np.abs(rad - .158) < .007)
    halo = (cuff & (X < -.1)) * np.exp(-(rad / .085) ** 2)
    col[:] = mix(col, band * .75, halo * .35)
    col[ring] = band
    col[st] = core
    return np.clip(b * .55 + st * 1.0 + ring * .7 + halo * .05, 0, 1)


# Nudos de las grietas sobre el dorso (-X), nudillos (-Z) y costados.
NODES = [(-.42, .02, -.12), (-.40, .20, -.22), (-.36, -.22, -.20), (-.30, .04, -.42), (-.38, -.10, .08), (-.30, .34, -.05),
         (-.10, -.12, -.56), (-.08, .24, -.50), (-.22, -.40, -.06), (.22, -.20, -.40), (.26, .10, -.46), (.30, -.28, -.05),
         (-.08, .45, -.22), (-.10, -.44, .06), (.12, -.46, -.16), (.36, .02, -.20), (.34, -.12, .04)]
LINKS = [(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (1, 7), (3, 6), (3, 7), (2, 8), (2, 6), (6, 9), (7, 10), (9, 10), (8, 11), (9, 11), (5, 12), (7, 12), (8, 13), (13, 14), (14, 9), (14, 11), (10, 15), (9, 15), (15, 16), (11, 16)]


def d_plasma():
    col = leather(C(40, 30, 56), C(20, 15, 30), C(66, 52, 88))
    d = cracks(NODES, LINKS, 3)
    d[cuff] = 9
    halo = np.exp(-np.maximum(d, 0) / .030)
    rim_ = np.exp(-np.maximum(d, 0) / .008)
    core = ss(.0015, -.0025, d)
    col = cuff_paint(col, C(20, 15, 28), C(30, 22, 42), C(60, 44, 84))
    col[rim_st] = C(74, 48, 104)
    col[thumb_seam] = col[thumb_seam] * .5
    g = cuff_star4(col, C(196, 150, 255), C(252, 244, 255))
    out = finish(col, sheen=.34)
    out = mix(out, C(112, 22, 214), halo * .62)
    out = mix(out, C(190, 84, 255), rim_ * .85)
    out = mix(out, C(255, 244, 255), core)
    save("plasma", out, glow=np.clip(core + rim_ * .4 + halo * .10 + g, 0, 1))


def d_lava():
    """Roca negra partida en placas con lava entre ellas (celdas anchas, no red fina como el plasma)."""
    e = voronoi_edges(34, 19) + .030 * noise3(11, 5) + .014 * noise3(26, 6)
    e[~body & ~thumb] = 9
    e = e + .018 * ss(.0, .5, noise3(3.4, 9)) + .004  # unas placas más cerradas que otras
    col = leather(C(62, 48, 45), C(30, 22, 21), C(92, 74, 68)) + (noise3(40, 8) * .035)[..., None]
    col = cuff_paint(col, C(34, 26, 25), C(56, 38, 32), C(120, 60, 30))
    heat = np.exp(-np.maximum(e, 0) / .050)
    g = cuff_star4(col, C(226, 98, 34), C(255, 226, 150))
    out = finish(col, sheen=.12)
    out = mix(out, C(140, 24, 6), heat * .8)
    out = mix(out, C(246, 92, 14), ss(.032, .012, e))
    out = mix(out, C(255, 206, 92), ss(.014, .0, e))
    save("lava", out, glow=np.clip(ss(.036, .004, e) + heat * .25 + g * .9, 0, 1))


def d_celestiales():
    col = leather(C(240, 236, 228), C(196, 188, 176), C(255, 252, 246))
    gold = C(214, 170, 72)
    img = phoenix()
    halo = img.split()[3].filter(ImageFilter.GaussianBlur(10))
    hal = Image.new("RGBA", img.size, (255, 214, 120, 0)); hal.putalpha(halo.point(lambda a: int(a * 0.55)))
    col = layer(col, project(hal))
    s = project(img)
    col = layer(col, s)
    col = common(col, gold, C(255, 236, 170), C(250, 246, 236), gold, gold, gold)
    goldmask = (s[..., 3] > 0.5) | rim | cuff_rim | star | star_ring
    glow = np.clip(s[..., 3] * 0.55 + star * 0.8 + star_ring * 0.8, 0, 1)
    out = finish(col, sheen=0.3)
    save("celestiales", out, glow=glow, metal=goldmask.astype(np.float32))


def d_dragon():
    col = leather(C(34, 24, 26), C(12, 8, 9), C(70, 34, 34))
    # Llamas que suben desde la muñequera alrededor de todo el puño
    n = noise3(9, 21) * 0.08 + 0.05 * np.sin(phi * 9 + Z * 6)
    hgt = (CUFF0 - Z)  # 0 en la muñequera, crece hacia los nudillos
    f = 0.32 + n - hgt
    flame = body & (f > 0)
    t = np.clip(f / 0.25, 0, 1)
    fc = mix(C(150, 10, 10), mix(C(255, 90, 20), C(255, 214, 90), ss(0.5, 1.0, t)), ss(0.0, 0.5, t))
    col[flame] = fc[flame]
    img = dragon()
    s = project(img)
    col = layer(col, s)
    col = common(col, C(150, 18, 22), C(255, 120, 90), C(22, 16, 18), C(176, 22, 26), C(200, 30, 34), C(176, 22, 26))
    glow = np.clip(flame * (0.35 + 0.65 * t) * (1 - s[..., 3]) + star * 0.8 + star_ring * 0.8 + s[..., 3] * 0.25, 0, 1)
    save("dragon", finish(col, sheen=0.3), glow=glow)


def d_galaxia():
    n1, n2 = noise3(5, 31), noise3(8, 32)
    col = mix(C(20, 14, 46), C(70, 40, 130), ss(-0.2, 0.6, n1))
    col = mix(col, C(200, 80, 170), ss(0.35, 0.8, n2) * 0.6)
    stars_ = used & (rng.random(used.shape) > 0.9965)
    big = Image.fromarray((stars_ * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))
    sm = np.asarray(big, np.float32) / 255 * body
    col = mix(col, C(255, 255, 255), sm)
    col = common(col, C(30, 20, 60), C(200, 180, 255), C(36, 24, 70), C(170, 140, 240), C(220, 200, 255), C(170, 140, 240))
    glow = np.clip(sm + star * 0.9 + star_ring * 0.9, 0, 1)
    save("galaxia", finish(col, sheen=0.25), glow=glow)


def d_cristal():
    e = voronoi_edges(46, 41)
    col = mix(C(120, 190, 225), C(225, 245, 255), ss(0.0, 0.06, e))
    col = mix(col, C(255, 255, 255), (e < 0.006) * 1.0)
    col = common(col, C(80, 150, 200), C(240, 250, 255), C(236, 246, 252), C(120, 190, 225), C(90, 160, 210), C(120, 190, 225))
    glow = np.clip((body & (e < 0.006)) * 0.5 + star * 0.6, 0, 1)
    save("cristal", finish(col, sheen=0.45), glow=glow)


def corona_img(size=512, fill=(222, 182, 82), line=(110, 70, 20)):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im); s = size
    pts = [(0.22, 0.62), (0.22, 0.38), (0.33, 0.5), (0.41, 0.3), (0.5, 0.46), (0.59, 0.3), (0.67, 0.5), (0.78, 0.38), (0.78, 0.62)]
    dr.polygon([(a * s, b * s) for a, b in pts], fill=fill + (255,), outline=line + (255,), width=6)
    dr.rectangle([0.22 * s, 0.6 * s, 0.78 * s, 0.68 * s], fill=fill + (255,), outline=line + (255,), width=6)
    for u, v, c in ((0.41, 0.3, (220, 40, 60)), (0.59, 0.3, (40, 120, 230)), (0.22, 0.38, (255, 250, 230)), (0.78, 0.38, (255, 250, 230))):
        dr.ellipse([(u - 0.025) * s, (v - 0.025) * s, (u + 0.025) * s, (v + 0.025) * s], fill=c + (255,), outline=line + (255,), width=3)
    dr.ellipse([0.47 * s, 0.6 * s, 0.53 * s, 0.67 * s], fill=(220, 40, 60, 255))
    return im


def d_corona():
    col = leather(C(34, 48, 82), C(12, 18, 34), C(58, 80, 130))
    s = project(corona_img())
    col = layer(col, s)
    gold = C(214, 170, 72)
    col = common(col, gold, C(255, 230, 160), C(30, 42, 72), gold, gold, gold)
    save("corona", finish(col, sheen=0.32), glow=np.clip(s[..., 3] * 0.3 + star * 0.6, 0, 1), metal=((s[..., 3] > 0.5) | rim | cuff_rim | star).astype(np.float32))


def d_corona_vip():
    # 2026-12-21 · Corona VIP (exclusivo del pase): cuero negro, ribetes dorados y muñequera dorada con una corona negra.
    col = leather(C(30, 28, 26), C(8, 8, 8), C(58, 54, 48))
    gold = C(222, 180, 80)
    col = common(col, gold, C(255, 230, 160), gold, C(20, 18, 16), gold, C(120, 84, 24))
    # Corona en el dorso de la muñequera (lado de fuera), en lugar de la estrella.
    zone = cuff & (X < -0.08)
    uu = (Y + 0.12) / 0.24
    vv = (Z - 0.24) / 0.38
    im = corona_img(fill=(24, 22, 20), line=(255, 226, 140))
    arr = np.asarray(im.convert("RGBA"), np.float32) / 255
    h, w = arr.shape[:2]
    ok = zone & (uu > 0) & (uu < 1) & (vv > 0) & (vv < 1)
    iu = np.clip((uu * (w - 1)).astype(int), 0, w - 1)
    iv = np.clip((vv * (h - 1)).astype(int), 0, h - 1)
    s = arr[iv, iu]
    s[..., 3] *= ok
    col[star | star_ring] = gold
    col = layer(col, s)
    # Corona dorada grande en el dorso negro, como el guante «Corona del campeón».
    back_crown = project(corona_img())
    col = layer(col, back_crown)
    crown = s[..., 3] > 0.5
    metal = ((cuff & ~crown) | rim | rim_st | (back_crown[..., 3] > 0.5)).astype(np.float32)
    glow = np.clip(rim * 0.6 + back_crown[..., 3] * 0.45 + (cuff & ~crown & ~cuff_rim) * 0.2, 0, 1)
    save("corona_vip", finish(col, sheen=0.4), glow=glow, metal=metal)


def d_oro():
    col = leather(C(222, 176, 70), C(140, 96, 30), C(255, 222, 130))
    col = common(col, C(150, 104, 34), C(255, 236, 170), C(246, 240, 226), C(200, 156, 60), C(200, 156, 60), C(200, 156, 60))
    save("oro", finish(col, sheen=0.45), metal=(body | thumb | rim | cuff_rim | star).astype(np.float32))


DESIGNS = {"base": d_base, "basicos": d_basicos, "vortice": d_vortice, "plasma": d_plasma, "lava": d_lava, "celestiales": d_celestiales,
           "dragon": d_dragon, "galaxia": d_galaxia, "cristal": d_cristal, "corona": d_corona, "oro": d_oro, "corona_vip": d_corona_vip}
for name, fn in DESIGNS.items():
    if not ONLY or name in ONLY:
        fn()
# Rugosidad compartida: cuero brillante, muñequera de tela opaca, ribete y estrella intermedios.
if not ONLY or "rugosidad" in ONLY:
    r = np.full(used.shape, 0.38, np.float32)
    r[cuff] = 0.78
    r[rim] = 0.5
    r[star | star_ring] = 0.45
    Image.fromarray((r * 255).astype(np.uint8), "L").resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "rugosidad.png"))
    print("PINTADO rugosidad")
