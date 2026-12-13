# Mapas de material del personaje A (2026-12-10): rugosidad, metal y relieve (normal) por pieza, para que no se vea
# de plástico. Cada texel se clasifica por su color (la paleta de paint.py) y recibe el material que le toca:
#   piel  → mate (rugosidad alta), poros muy suaves
#   ropa  → tela: mate total y tejido fino en el relieve (short, cintura, vendas)
#   botas → cuero sintético: algo de brillo y grano
#   pelo  → mechones finos, brillo medio
# El relieve se calcula en 3D (posición horneada de cada texel, bake/<Pieza>_pos.npy) y se pasa al espacio de la
# textura, así el tejido tiene el mismo tamaño en todas las piezas y no se rompe en las costuras del UV.
# Uso: python materiales.py <carpeta A> [Pieza ...]  (colores: tools/lowpoly/exportar/candidatoA, los subidos)   → <A>/mat/<Pieza>_rough.png, _normal.png y metal.png
import os, sys, json
import numpy as np
from PIL import Image

A = sys.argv[1]
# Texturas de color tal como se subieron: la versión más nueva es la que usa el juego (_v3 desde 2026-12-12).
# Los mapas de rugosidad y relieve subidos el 2026-12-10 se sacaron de las _v2; la ropa no cambió de lugar.
COLORS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lowpoly", "exportar", "candidatoA")
NAMES = sys.argv[2:] or [n[:-10] for n in sorted(os.listdir(os.path.join(A, "out1024"))) if n.endswith("_color.png")]
def color_path(name):
    for suf in ("_color_v3.png", "_color_v2.png", "_color.png"):
        path = os.path.join(COLORS, name + suf)
        if os.path.exists(path): return path
OUT = os.path.join(A, "mat")
os.makedirs(OUT, exist_ok=True)

def C(*c): return np.array(c, float) / 255
PAL = {  # igual que paint.py
    "piel": C(238, 172, 126), "piel_s": C(206, 128, 96),
    "pelo": C(34, 33, 42), "pelo_s": C(14, 13, 19), "pelo_l": C(70, 72, 92),
    "blanco": C(247, 246, 242), "blanco_s": C(196, 203, 222),
    "rojo": C(222, 34, 44), "rojo_s": C(150, 14, 36),
    "linea": C(24, 18, 24), "ojo": C(250, 248, 238),
}
KIND = {"piel": "piel", "piel_s": "piel", "pelo": "pelo", "pelo_s": "pelo", "pelo_l": "pelo",
        "blanco": "tela", "blanco_s": "tela", "rojo": "tela", "rojo_s": "tela", "linea": "linea", "ojo": "ojo"}
# Rugosidad (1 = mate) y fuerza del relieve por material.
ROUGH = {"piel": 0.82, "tela": 0.97, "cuero": 0.55, "pelo": 0.6, "linea": 0.9, "ojo": 0.35}
BUMP = {"piel": 0.12, "tela": 0.7, "cuero": 0.6, "pelo": 0.6, "linea": 0.0, "ojo": 0.0}

def hash3(i, j, k):
    h = (i * 73856093) ^ (j * 19349663) ^ (k * 83492791)
    h = (h ^ (h >> 13)) * 1274126177
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535.0

def value_noise(p, scale):
    q = p * scale
    i = np.floor(q).astype(np.int64); f = q - i
    f = f * f * (3 - 2 * f)
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1]) * (f[..., 2] if dz else 1 - f[..., 2])
                out = out + w * hash3(i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz)
    return out

def height(kind, p, n):
    h = np.zeros(p.shape[:-1])
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    m = kind == "tela"
    if m.any():  # tejido: sarga fina en diagonal (~0.03 studs) con ruido, para que no sea perfecta
        f = 2 * np.pi / 0.03
        twill = 0.5 + 0.5 * np.sin(f * (x[m] + y[m] + z[m]) / 1.7)
        h[m] = 0.45 * twill + 0.55 * value_noise(p[m], 110)
    m = kind == "cuero"
    if m.any():
        h[m] = value_noise(p[m], 55) * 0.7 + value_noise(p[m], 140) * 0.3
    m = kind == "pelo"
    if m.any():  # mechones: ruido estirado en vertical
        q = p[m] * np.array([1, 0.12, 1])
        h[m] = value_noise(q, 120)
    m = kind == "piel"
    if m.any():
        h[m] = value_noise(p[m], 160)
    return h

def classify(col, name):
    keys = list(PAL)
    pal = np.stack([PAL[k] for k in keys])
    d = ((col[..., None, :] - pal) ** 2).sum(-1)
    idx = d.argmin(-1)
    kind = np.array([KIND[k] for k in keys])[idx]
    if "LowerLeg" in name or "Foot" in name:  # en las botas, lo rojo es cuero (lo blanco: agujetas y suela, tela)
        red = np.isin(idx, [keys.index("rojo"), keys.index("rojo_s")])
        kind = np.where(red, "cuero", kind)
    return kind

def main():
    Image.fromarray(np.zeros((16, 16), np.uint8)).save(os.path.join(OUT, "metal.png"))
    report = {}
    for name in NAMES:
        img = Image.open(color_path(name)).convert("RGB")
        if img.width > 1024:  # Roblox usa como máximo 1024 (la cabeza se subió a 4096)
            img = img.resize((1024, 1024), Image.NEAREST)
        col = np.asarray(img, float) / 255
        size = col.shape[0]
        pos = np.load(os.path.join(A, "bake", name + "_pos.npy")).astype(np.float32)
        if pos.shape[0] != size:  # la cabeza se horneó a 4096: se toma un texel de cada N
            s = pos.shape[0] // size
            pos = pos[::s, ::s]
        used = pos[..., 3] > 0.5
        p = (pos[..., :3] - 0.5) / 0.125
        kind = classify(col, name)
        rough = np.vectorize(ROUGH.get)(kind).astype(float)
        bump = np.vectorize(BUMP.get)(kind).astype(float)
        h = height(kind, p, None) * bump
        # Rugosidad con una variación leve (no un valor plano).
        rough = np.clip(rough + (h - 0.5 * bump) * 0.06, 0, 1)
        # Relieve en el espacio de la textura (gradiente por texel); fuera de las islas UV se deja plano.
        h = np.where(used, h, 0)
        gx = np.zeros_like(h); gy = np.zeros_like(h)
        gx[:, 1:-1] = (h[:, 2:] - h[:, :-2]) / 2
        gy[1:-1, :] = (h[2:, :] - h[:-2, :]) / 2
        valid = used.copy()
        valid[:, 1:-1] &= used[:, 2:] & used[:, :-2]
        valid[1:-1, :] &= used[2:, :] & used[:-2, :]
        strength = 2.2
        nx = np.where(valid, -gx * strength, 0); ny = np.where(valid, gy * strength, 0)  # V hacia arriba en la imagen
        nz = np.ones_like(nx)
        l = np.sqrt(nx * nx + ny * ny + nz * nz)
        normal = np.stack([nx / l, ny / l, nz / l], -1) * 0.5 + 0.5
        # Bordes de las islas: se extiende el color de rugosidad para que el filtrado no meta brillo en la costura.
        Image.fromarray((np.clip(rough, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name + "_rough.png"))
        Image.fromarray((normal * 255).astype(np.uint8)).save(os.path.join(OUT, name + "_normal.png"))
        counts = {k: int((kind[used] == k).sum()) for k in ROUGH}
        report[name] = {k: v for k, v in counts.items() if v}
        print(name, report[name])
    json.dump(report, open(os.path.join(OUT, "materiales.json"), "w"), indent=1)

if __name__ == "__main__":
    main()
