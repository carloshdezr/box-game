# Repinta las texturas de color del candidato A con el estilo pedido (ropa del D, cara y banda de la referencia)
# usando mapas horneados de posición y normal por texel (coordenadas del modelo, studs, Y arriba, mira a -Z).
# Uso: python paint.py [pieza ...]    -> out/<pieza>_color.png
import numpy as np, json, sys, os
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
A = os.environ.get("CARPETA_A", HERE)  # carpeta de trabajo con tex/, bake/ y out/
spec = json.load(open(os.path.join(HERE, "spec_A.json")))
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

def grid3d(p, used, vox):
    """Coordenadas de vóxel (con fracción) por texel usado, para filtrar en 3D sin importar cómo
    está cortado el atlas de la textura."""
    lo = p[used].min(0) - 0.3
    f = (p[used] - lo) / vox
    shape = tuple(f.max(0).astype(int) + int(0.3 / vox) + 2)
    return f, shape

def gaussian_filter(g, sigma):
    """Gaussiana separable con numpy (sin scipy): suma de cortes desplazados por eje."""
    r = int(3 * sigma + 0.5); k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2); k /= k.sum()
    for ax in range(g.ndim):
        pad_ = [(0, 0)] * g.ndim; pad_[ax] = (r, r)
        gp = np.pad(g, pad_); acc = np.zeros_like(g)
        for i, w in enumerate(k):
            sl = [slice(None)] * g.ndim; sl[ax] = slice(i, i + g.shape[ax]); acc += w * gp[tuple(sl)]
        g = acc
    return g

def blur3d(values, f, shape, sigma_vox):
    """Reparte los valores en la rejilla, la difumina y la lee con interpolación trilineal
    (sin escalones de vóxel en el borde de la sombra)."""
    i0 = np.floor(f).astype(int); t = f - i0
    out = np.zeros((len(f), values.shape[1]))
    n = int(np.prod(shape))
    corners = [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    def flat(o): return np.ravel_multi_index(tuple((i0 + np.array(o)).T), shape)
    def wgt(o): return np.prod(np.where(np.array(o) == 1, t, 1 - t), -1)
    for ch in range(values.shape[1]):
        g = np.zeros(n)
        for o in corners: g += np.bincount(flat(o), weights=values[:, ch] * wgt(o), minlength=n)
        g = gaussian_filter(g.reshape(shape), sigma_vox).ravel()
        for o in corners: out[:, ch] += g[flat(o)] * wgt(o)
    return out

def smooth_normals(p, n, used, sigma=0.09, vox=0.02):
    """Normal suavizada en 3D: la sombra de dos tonos sigue la forma grande del músculo y no las
    arruguitas de la malla (eso hacía las manchas claras en hombros y codos)."""
    f, shape = grid3d(p, used, vox)
    s = blur3d(n[used].astype(float), f, shape, sigma / vox)
    s /= np.maximum(np.linalg.norm(s, axis=-1, keepdims=True), 1e-6)
    out = n.copy(); out[used] = s
    return out

def smooth_labels(p, used, masks, sigma=0.03, vox=0.012):
    """Mayoría en 3D entre etiquetas (piel, ropa, ribete...): quita motas y bordes dentados."""
    f, shape = grid3d(p, used, vox)
    oh = np.stack([m[used] for m in masks], -1).astype(float)
    w = blur3d(oh, f, shape, sigma / vox)
    win = w.argmax(-1)
    res = []
    for i, m in enumerate(masks):
        r = np.zeros_like(m); r[used] = win == i; res.append(r)
    return res

def pad(img, used, iters=24):
    """Rellena fuera de las islas del atlas con el color del borde (24 px) y el resto con el promedio:
    sin costuras oscuras al filtrar la textura de lejos (mipmaps)."""
    img = img.copy(); done = used.copy()
    for _ in range(iters):
        acc = np.zeros_like(img); cnt = np.zeros(done.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            acc += np.roll(img * done[..., None], (dy, dx), (0, 1)); cnt += np.roll(done, (dy, dx), (0, 1))
        new = ~done & (cnt > 0)
        img[new] = acc[new] / cnt[new][:, None]; done |= new
    img[~done] = img[used].mean(0)
    return img

def cel(normal, base, shadow, cut=0.05):
    d = (normal * LIGHT).sum(-1)
    t = np.clip((d - cut) / 0.08 + 0.5, 0, 1)[..., None]  # borde corto, sin escalones duros que piquen
    return shadow + (base - shadow) * t

CREASE = None  # peso 0..1 por texel: zonas escondidas en reposo, en tono de sombra (ver hidden_at_rest)

def fill(out, mask, base, shadow, n):
    c = cel(n[mask], PAL[base], PAL[shadow])
    if CREASE is not None:  # junto a la unión, hacia el tono de sombra (pliegue)
        w = CREASE[mask][..., None]; c = c * (1 - w) + PAL[shadow] * w
    out[mask] = c

def winding(points, tri):
    """Número de vueltas generalizado (suma de ángulos sólidos / 4π): ~1 dentro de una malla cerrada, ~0 fuera."""
    w = np.zeros(len(points))
    for k in range(0, len(points), 256):
        q = points[k:k + 256][:, None, None, :]
        a, b, c = (tri[None, :, i_, :] - q[:, :, 0, :] for i_ in range(3))
        la, lb, lc = (np.linalg.norm(x, axis=-1) for x in (a, b, c))
        num = (a * np.cross(b, c)).sum(-1)
        den = la * lb * lc + (a * b).sum(-1) * lc + (b * c).sum(-1) * la + (c * a).sum(-1) * lb
        w[k:k + 256] = np.abs((2 * np.arctan2(num, den)).sum(1) / (4 * np.pi))
    return w

def hidden_at_rest(name, p, used, vox=0.012):
    """Texels que en la pose de pie quedan dentro de otra pieza (el hombro del torso bajo el brazo, la orilla
    del brazo metida en el torso...). La sombra pintada es la de esa pose; al mover la articulación esas zonas
    asoman claras junto a piel en sombra y se veían como manchas. En tono de sombra se leen como pliegue.
    Adentro = número de vueltas > 0.5 respecto a la malla tapada (cerrada) de otra pieza."""
    import tapar_uniones as tu
    q = p[used]
    key = np.floor(q / vox).astype(np.int64)
    uniq, inv = np.unique(key, axis=0, return_inverse=True)
    cen = (uniq + 0.5) * vox
    inside = np.zeros(len(uniq), bool)
    lo, hi = q.min(0) - 0.02, q.max(0) + 0.02
    for other in P:
        if other == name: continue
        vs, ts, fs = tu.load(os.path.join(A, "mesh_tapada", other + ".obj"))
        vs = vs + np.array(P[other]["Position"])
        if (vs.max(0) < lo).any() or (vs.min(0) > hi).any(): continue
        tri = np.array([[vs[f[k][0]] for k in range(3)] for f in fs if len(f) == 3])
        near = (cen > vs.min(0)).all(1) & (cen < vs.max(0)).all(1)
        idx = np.where(near)[0]
        if len(idx): inside[idx] |= winding(cen[idx], tri) > 0.5
    w = np.zeros(used.shape); w[used] = inside[inv.ravel()]
    print(f"  {name}: escondido en reposo {w[used].mean() * 100:.1f}%")
    return w

def body(name, col, p, n, used):
    global CREASE
    CREASE = hidden_at_rest(name, p, used)
    k = classify(col); out = np.zeros_like(col)
    for key in ("blue", "skin", "dark", "white"): k[key] = k[key] & used
    n = smooth_normals(p, n, used)
    if "UpperArm" in name:  # brazo de arriba: todo piel (las motas azules/blancas eran restos de la camiseta del A)
        k["skin"] = used.copy()
        for key in ("blue", "dark", "white"): k[key] = np.zeros_like(used)
    elif "LowerArm" in name or "Hand" in name:  # piel y vendas; las rayas oscuras de la venda se vuelven venda
        k["white"] = k["white"] | k["dark"] | k["blue"]
        k["skin"], k["white"] = smooth_labels(p, used, [k["skin"], k["white"]], sigma=0.04)
        k["dark"] = k["blue"] = np.zeros_like(used)
    elif name == "UpperTorso":
        cloth = k["dark"] | k["white"]
        k["skin"], cloth, k["blue"] = smooth_labels(p, used, [k["skin"], cloth, k["blue"]])
        k["dark"], k["white"] = cloth, np.zeros_like(used)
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

def cap_patches(name, out, used, size=24):
    """Parche de color liso por tapa de unión, en un rincón libre del atlas (2026-12-12). Antes cada triángulo de
    la tapa tomaba el color de su orilla: salía un abanico de rayas claras y oscuras que asomaba en el hombro de
    Bestia. Ahora toda la tapa usa un solo color: el promedio de su orilla, un poco oscurecido (pliegue).
    tapar_uniones.py lee tapas_uv/<pieza>.json y pone ahí las UV de la tapa."""
    import tapar_uniones as tu
    vs, ts, fs = tu.load(os.path.join(A, "mesh", name + ".obj"))
    H, W = used.shape
    free = ~used
    for _ in range(10):  # margen de 10 px alrededor de las islas
        free = free & np.roll(free, 1, 0) & np.roll(free, -1, 0) & np.roll(free, 1, 1) & np.roll(free, -1, 1)
    spots = [(r, c) for r in range(size, H - 2 * size, size) for c in range(size, W - 2 * size, size)
             if free[r:r + size, c:c + size].all()]
    res = []
    for i, loop in enumerate(tu.loops_of(vs, fs)):
        uv = np.array([ts[t] for _, t in loop])
        rr = ((1 - uv[:, 1]) * H).astype(int).clip(0, H - 1); cc = (uv[:, 0] * W).astype(int).clip(0, W - 1)
        colr = out[rr, cc].mean(0) * 0.85
        r, c = spots[i * 3]  # separados para que no se mezclen al reducir la textura
        out[r:r + size, c:c + size] = colr
        res.append([(c + size / 2) / W, 1 - (r + size / 2) / H])
    os.makedirs(os.path.join(A, "tapas_uv"), exist_ok=True)
    json.dump(res, open(os.path.join(A, "tapas_uv", name + ".json"), "w"))
    return out

def main(names):
    for name in names:
        col, p, n, used = load(name)
        out = body(name, col, p, n, used) if name != "Head" else head(col, p, n, used)
        out = pad(out, used)
        out = cap_patches(name, out, used)
        img = (np.clip(out, 0, 1) * 255).astype(np.uint8)
        Image.fromarray(img).save(os.path.join(A, "out", name + "_color.png"))
        print("pintada", name)

def head(col, p, n, used):
    import face
    return face.paint(col, p, n, used, P["Head"]["Position"], PAL, classify, cel, ns=smooth_normals(p, n, used, sigma=0.06))

if __name__ == "__main__":
    main(sys.argv[1:] or list(P))
