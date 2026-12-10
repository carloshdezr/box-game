# Uso: python tools/cuerpo/molde.py <carpeta con las mallas .obj del personaje> [salida.lua]
# Molde de colisión del cuerpo (src/ReplicatedStorage/Config/BodyShape.lua) para que brazos y guantes no atraviesen el
# cuerpo (BodyClearance.lua) y para medirlo (tools/review_body.luau). Por cada pieza del cuerpo guarda un campo de
# distancias: una rejilla 3D (N×N×N) sobre la caja de la malla, en fracciones de su tamaño (así crece con el físico y
# con PartScale), con la distancia con signo a la superficie real en unidades de la malla (negativo = adentro).
# Las mallas salen de tools/candidatoA/dumpmesh.py (EditableMesh → OBJ). Solo numpy.
import sys, os, numpy as np
src = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../src/ReplicatedStorage/Config/BodyShape.lua")
PARTS = ["UpperTorso", "LowerTorso", "Head", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]
N, PAD, CLAMP, STEP = 20, 0.2, 0.45, 0.01  # celdas por eje, margen alrededor de la caja, tope y paso de la distancia

def load(name):
    v, f = [], []
    for line in open(os.path.join(src, name + ".obj")):
        if line.startswith("v "): v.append(list(map(float, line.split()[1:4])))
        elif line.startswith("f "):
            idx = [int(t.split("/")[0]) - 1 for t in line.split()[1:]]
            for i in range(1, len(idx) - 1): f.append([idx[0], idx[i], idx[i + 1]])
    return np.array(v), np.array(f)

def encode(values):
    # 91 niveles en caracteres imprimibles (35..126 sin la barra invertida).
    idx = np.clip(np.round((values + CLAMP) / STEP), 0, round(2 * CLAMP / STEP)).astype(int)
    codes = 35 + idx
    codes = np.where(codes >= 92, codes + 1, codes)
    return "".join(map(chr, codes))

lines = ["-- ARCHIVO GENERADO por tools/cuerpo/molde.py desde las mallas del personaje (Config/Character.lua).",
         "-- Por pieza: campo de distancias N×N×N sobre la caja de la malla ampliada Pad por lado (fracciones del tamaño),",
         "-- distancia con signo a la superficie en unidades de la malla (Size = tamaño de la malla), de -Clamp a +Clamp en",
         "-- pasos de Step, un carácter por celda (código 35..126 sin «\\\\»), x primero, luego y, luego z.",
         "return {", "\tN = %d, Pad = %g, Clamp = %g, Step = %g," % (N, PAD, CLAMP, STEP)]
for name in PARTS:
    v, f = load(name)
    lo, hi = v.min(0), v.max(0)
    size, mid = hi - lo, (hi + lo) / 2
    fn = (v - mid) / size
    # Restos sueltos de la malla (vértices aislados, invisibles) y las puntas del pelo no cuentan.
    hist, edges = np.histogram(fn[:, 1], bins=40)
    dense_bins = hist >= max(8, 0.004 * len(v))
    b = np.clip(np.digitize(fn[:, 1], edges) - 1, 0, 39)
    keep_v = dense_bins[b]
    if name == "UpperTorso": keep_v &= fn[:, 1] <= 0.08
    if name == "Head": keep_v &= fn[:, 1] <= 0.28
    tris = f[keep_v[f].all(1)]
    A, B, C = v[tris[:, 0]], v[tris[:, 1]], v[tris[:, 2]]
    # Puntos de la superficie (repartidos por área) para la distancia sin signo.
    area = np.linalg.norm(np.cross(B - A, C - A), axis=1) / 2
    count = np.maximum(1, np.round(area / area.sum() * 60000)).astype(int)
    rng = np.random.default_rng(1)
    rep = np.repeat(np.arange(len(tris)), count)
    r1, r2 = rng.random(len(rep)), rng.random(len(rep))
    s1 = np.sqrt(r1)
    pts = (1 - s1)[:, None] * A[rep] + (s1 * (1 - r2))[:, None] * B[rep] + (s1 * r2)[:, None] * C[rep]
    pts = np.vstack([pts, v[keep_v]]).astype(np.float32)
    axis = np.linspace(-0.5 - PAD, 0.5 + PAD, N)
    gz, gy, gx = np.meshgrid(axis, axis, axis, indexing="ij")
    grid = (np.stack([gx.ravel(), gy.ravel(), gz.ravel()], 1) * size + mid)
    dist = np.empty(len(grid))
    for i in range(0, len(grid), 200):
        g = grid[i:i + 200].astype(np.float32)
        d2 = ((g[:, None, :] - pts[None, :, :]) ** 2).sum(-1)
        dist[i:i + 200] = np.sqrt(d2.min(1))
    # Signo por número de vueltas (ángulo sólido): aguanta mallas abiertas (cuello, sisas).
    wind = np.empty(len(grid))
    for i in range(0, len(grid), 100):
        g = grid[i:i + 100]
        a, bb, c = A[None] - g[:, None], B[None] - g[:, None], C[None] - g[:, None]
        la, lb, lc = np.linalg.norm(a, axis=2), np.linalg.norm(bb, axis=2), np.linalg.norm(c, axis=2)
        det = (a * np.cross(bb, c)).sum(2)
        den = la * lb * lc + (a * bb).sum(2) * lc + (bb * c).sum(2) * la + (c * a).sum(2) * lb
        wind[i:i + 100] = (2 * np.arctan2(det, den)).sum(1) / (4 * np.pi)
    signed = np.where(np.abs(wind) > 0.5, -dist, dist)
    lines.append('\t%s = { Size = {%.4f,%.4f,%.4f}, Data = "%s" },' % (name, size[0], size[1], size[2], encode(signed)))
    print(name, len(tris), "triángulos; adentro", int((signed < 0).sum()), "de", len(signed))
lines.append("}")
open(out, "w", encoding="utf-8").write("\n".join(lines) + "\n")
print("ok", out)
