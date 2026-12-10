# Repinta las texturas de color del candidato A con el estilo pedido (ropa del D, cara y banda de la referencia)
# usando mapas horneados de posición y normal por texel (coordenadas del modelo, studs, Y arriba, mira a -Z).
# Uso: python paint.py [pieza ...]    -> out/<pieza>_color.png
import numpy as np, json, sys, os
from PIL import Image, ImageFilter
A = os.path.dirname(os.path.abspath(__file__))
spec = json.load(open(os.path.join(A, "spec_A.json")))
P = spec["Parts"]

def C(*c): return np.array(c, float) / 255
PAL = {
    "piel": C(238, 172, 126), "piel_s": C(206, 128, 96),
    "pelo": C(34, 33, 42), "pelo_s": C(14, 13, 19), "pelo_l": C(70, 72, 92),
    "blanco": C(247, 246, 242), "blanco_s": C(196, 203, 222),
    "rojo": C(222, 34, 44), "rojo_s": C(150, 14, 36),
    "linea": C(24, 18, 24),
    "ojo": C(250, 248, 238),
}
LIGHT = np.array([-0.35, 0.75, -0.55]); LIGHT /= np.linalg.norm(LIGHT)

def load(name):
    col = np.asarray(Image.open(os.path.join(A, "tex", name + "_color.png")).convert("RGB"), float) / 255
    pos = np.load(os.path.join(A, "bake", name + "_pos.npy")).astype(np.float32)
    nor = np.load(os.path.join(A, "bake", name + "_nor.npy")).astype(np.float32)
    used = pos[..., 3] > 0.5
    p = (pos[..., :3] - 0.5) / 0.125
    n = (nor[..., :3] - 0.5) / 0.5
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
    return col, p, n, used

def classify(col):
    r, g, b = col[..., 0], col[..., 1], col[..., 2]
    mx, mn = col.max(-1), col.min(-1); sat = (mx - mn) / np.maximum(mx, 1e-6)
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    blue = (b > r + 0.12) & (b > g + 0.1)
    skin = (r > b + 0.12) & (r > 0.45) & ~blue
    dark = (lum < 0.3) & ~blue & ~skin
    white = ~blue & ~skin & ~dark
    return dict(blue=blue, skin=skin, dark=dark, white=white, lum=lum)

def cel(normal, base, shadow, cut=0.05):
    d = (normal * LIGHT).sum(-1)
    t = np.clip((d - cut) / 0.08 + 0.5, 0, 1)[..., None]  # borde corto, sin escalones duros que piquen
    return shadow + (base - shadow) * t

def fill(out, mask, base, shadow, n):
    out[mask] = cel(n[mask], PAL[base], PAL[shadow])

def body(name, col, p, n, used):
    k = classify(col); out = np.zeros_like(col)
    for key in ("blue", "skin", "dark", "white"): k[key] = k[key] & used
    fill(out, k["skin"], "piel", "piel_s", n)
    if name == "UpperTorso":  # camiseta blanca con ribete rojo (donde el A tenía ribete azul)
        fill(out, k["dark"] | k["white"], "blanco", "blanco_s", n)
        fill(out, k["blue"], "rojo", "rojo_s", n)
    elif name in ("LowerTorso", "LeftUpperLeg", "RightUpperLeg"):  # shorts rojos, cintura blanca, franja lateral blanca
        cloth = k["dark"] | k["blue"] | k["white"]
        if name != "LowerTorso":
            cloth = region_line(p, k["dark"] | k["blue"], used, True) & used
            fill(out, used & ~cloth, "piel", "piel_s", n)
        if name == "LowerTorso":
            waist = cloth & (p[..., 1] > WAIST_Y)
        else:
            waist = np.zeros_like(cloth)
        red = cloth & ~waist
        fill(out, red, "rojo", "rojo_s", n)
        fill(out, waist, "blanco", "blanco_s", n)
        fill(out, red & side_stripe(name, p, cloth), "blanco", "blanco_s", n)
    elif "LowerLeg" in name or "Foot" in name:  # botas rojas: cuello, agujetas y suela blancos
        boot = k["dark"] | k["blue"] | k["white"]
        if "LowerLeg" in name:
            boot = region_line(p, k["dark"] | k["blue"] | k["white"], used, False) & used
            fill(out, used & ~boot, "piel", "piel_s", n)
        fill(out, boot, "rojo", "rojo_s", n)
        cx, cz = float(np.median(p[..., 0][boot])), float(np.median(p[..., 2][boot]))
        laces = k["white"] & (n[..., 2] < -0.35) & (np.abs(p[..., 0] - cx) < 0.13) & (p[..., 1] > SOLE_Y + 0.05)
        white = laces
        if "LowerLeg" in name:
            white = white | (boot & collar(p, boot, cx, cz))
        else:
            white = white | (boot & (p[..., 1] < SOLE_Y))
        fill(out, white, "blanco", "blanco_s", n)
    else:  # brazos y manos: piel y vendas blancas; las rayas oscuras de las vendas quedan como línea
        fill(out, k["white"] | k["blue"], "blanco", "blanco_s", n)
        out[k["dark"]] = PAL["linea"]
    return out

WAIST_Y = -0.62     # arriba de esta altura, la cintura blanca del short (medido en el A)
SOLE_Y = -3.115     # abajo, la suela blanca
LEG_CENTER = {"Left": (-0.40, -0.17), "Right": (0.40, -0.17)}

def collar(p, boot, cx, cz, band=0.075, sectors=48):
    """Cuello blanco de la bota: franja bajo el borde superior real de la bota, sector por sector alrededor de la pierna."""
    ang = np.arctan2(p[..., 2] - cz, p[..., 0] - cx)
    sec = ((ang + np.pi) / (2 * np.pi) * sectors).astype(int) % sectors
    y = p[..., 1]
    top = np.full(sectors, -9.0)
    for s_ in range(sectors):
        m = boot & (sec == s_)
        if m.sum() > 50: top[s_] = np.percentile(y[m], 99)
    ok = top > -9
    top[~ok] = np.median(top[ok])
    top = (np.roll(top, 1) + top + np.roll(top, -1)) / 3  # suaviza
    return y > top[sec] - band

def region_line(p, cloth, used, from_top, sectors=36, step=0.02):
    """Línea de corte limpia (dobladillo del short o borde de la bota) por sector alrededor de la pierna:
    desde un extremo se avanza mientras la tela original domina; devuelve la máscara de la región de tela."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    cx, cz = float(np.median(x[used])), float(np.median(z[used]))
    sec = ((np.arctan2(z - cz, x - cx) + np.pi) / (2 * np.pi) * sectors).astype(int) % sectors
    lo, hi = float(y[used].min()), float(y[used].max())
    nb = int((hi - lo) / step) + 1
    b = np.clip(((y - lo) / step).astype(int), 0, nb - 1)
    line = np.zeros(sectors)
    for s_ in range(sectors):
        m = used & (sec == s_)
        tot = np.bincount(b[m], minlength=nb); cl = np.bincount(b[m & cloth], minlength=nb)
        frac = np.where(tot > 0, cl / np.maximum(tot, 1), np.nan)
        order = range(nb - 1, -1, -1) if from_top else range(nb)
        cut = None; miss = 0
        for i in order:
            if np.isnan(frac[i]): continue
            if frac[i] < 0.5:
                miss += 1
                if miss >= 2: break
            else:
                miss = 0; cut = i
        line[s_] = lo + (cut if cut is not None else (nb if from_top else 0)) * step
    med = float(np.median(line)); line = np.clip(line, med - 0.05, med + 0.05)  # sectores raros (lado interno)
    for _ in range(3): line = (np.roll(line, 1) + 2 * line + np.roll(line, -1)) / 4
    print("  linea", "arriba" if from_top else "abajo", round(med, 3), np.round(line.min(), 3), np.round(line.max(), 3))
    return (y >= line[sec]) if from_top else (y <= line[sec] + step)

def side_stripe(name, p, cloth, half=0.17):
    """Franja lateral blanca: ángulo alrededor del eje de cada pierna (o de la cadera), del lado de afuera."""
    x, z = p[..., 0], p[..., 2]
    if name == "LowerTorso":
        cx, cz = 0.0, float(np.median(z[cloth]))
        ang = np.arctan2(z - cz, np.abs(x - cx))
        return (np.abs(ang) < 0.12) & (np.abs(x) > 0.35)
    cx, cz = float(np.median(x[cloth])), float(np.median(z[cloth]))
    side = 1 if name.startswith("Right") else -1
    ang = np.arctan2(z - cz, (x - cx) * side)
    return np.abs(ang) < half

def main(names):
    for name in names:
        col, p, n, used = load(name)
        out = body(name, col, p, n, used) if name != "Head" else head(col, p, n, used)
        img = (np.clip(out, 0, 1) * 255).astype(np.uint8)
        Image.fromarray(img).save(os.path.join(A, "out", name + "_color.png"))
        print("pintada", name)

def head(col, p, n, used):
    import face
    return face.paint(col, p, n, used, P["Head"]["Position"], PAL, classify, cel)

if __name__ == "__main__":
    main(sys.argv[1:] or list(P))
