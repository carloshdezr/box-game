# Cierra los huecos de las uniones del personaje A (2026-12-10). Cada pieza (malla de la herramienta de avatar) viene
# abierta donde se junta con la siguiente (cuello, hombros, codos, muñecas, cintura, cadera, rodillas, tobillos). Al
# girar una articulación o al estirar una pieza por el físico, la grieta deja ver el fondo y el contorno anime la
# dibuja como un hueco. Aquí cada borde abierto se cierra con una tapa (abanico de triángulos, un poco hundida hacia
# dentro de la pieza) que usa el color de la orilla: la textura de cada triángulo sale del borde de la isla UV, así
# la tapa es del mismo color que la tela o la piel de ese lado. La caja de la malla no cambia (mismo Size).
# Uso: python tapar_uniones.py <carpeta A>   → <A>/mesh_tapada/<Pieza>.obj (pieza con tapas) y <Pieza>_tapas.obj
# (solo las tapas, con vértices propios: exportar_glb.py las une sin soldarlas para que no cambien el sombreado del borde).
import json, os, sys
import numpy as np
from collections import defaultdict

A = sys.argv[1] if __name__ == "__main__" else None
SINK = 0.18  # hundimiento del centro de la tapa, en fracción del radio del borde


def load(path):
    vs, ts, fs = [], [], []
    for line in open(path):
        p = line.split()
        if not p:
            continue
        if p[0] == "v":
            vs.append([float(x) for x in p[1:4]])
        elif p[0] == "vt":
            ts.append([float(x) for x in p[1:3]])
        elif p[0] == "f":
            fs.append([tuple(int(i) - 1 for i in q.split("/")[:2]) for q in p[1:]])
    return np.array(vs), np.array(ts), fs


def loops_of(vs, fs):
    # Vértices soldados por posición (las costuras UV duplican vértices).
    key, weld = {}, []
    for x in np.round(vs, 4):
        weld.append(key.setdefault(tuple(x), len(key)))
    edges = defaultdict(list)  # arista soldada -> [(cara, v_a, v_b, t_a, t_b)]
    for fi, f in enumerate(fs):
        for i in range(len(f)):
            (va, ta), (vb, tb) = f[i], f[(i + 1) % len(f)]
            a, b = weld[va], weld[vb]
            edges[(min(a, b), max(a, b))].append((va, vb, ta, tb))
    # Bordes: aristas de una sola cara, con la orientación de esa cara (a -> b).
    nxt, info = {}, {}
    for _, uses in edges.items():
        if len(uses) == 1:
            va, vb, ta, tb = uses[0]
            a, b = weld[va], weld[vb]
            nxt[a] = b
            info[a] = (va, ta)
    loops, seen = [], set()
    for start in nxt:
        if start in seen:
            continue
        loop, cur = [], start
        while cur in nxt and cur not in seen:
            seen.add(cur)
            loop.append(info[cur])
            cur = nxt[cur]
        if len(loop) >= 3:
            loops.append(loop)
    return loops


def cap(vs, ts, fs, patch_uv=None):
    """patch_uv: una UV por borde (parche de color liso de paint.py); sin ella, la tapa toma el color de la orilla."""
    center_all = vs.mean(axis=0)
    loops = loops_of(vs, fs)
    new_v, new_t, new_f = list(map(list, vs)), list(map(list, ts)), [list(f) for f in fs]
    for li, loop in enumerate(loops):
        pts = np.array([vs[v] for v, _ in loop])
        c = pts.mean(axis=0)
        radius = np.linalg.norm(pts - c, axis=1).mean()
        # Normal del borde (Newell) y hacia dónde queda el interior de la pieza.
        n = np.zeros(3)
        for i in range(len(pts)):
            p, q = pts[i], pts[(i + 1) % len(pts)]
            n += np.cross(p, q)
        n = n / (np.linalg.norm(n) + 1e-9)
        if np.dot(center_all - c, n) < 0:
            n = -n
        centre = c + n * radius * SINK
        ci = len(new_v)
        new_v.append(list(centre))
        # Cara de la tapa: orientada al revés del borde (las caras de la malla recorren el borde a -> b).
        if patch_uv is not None:
            ti = len(new_t); new_t.append(list(patch_uv[li]))
        for i in range(len(loop)):
            (va, ta), (vb, tb) = loop[i], loop[(i + 1) % len(loop)]
            if patch_uv is not None:  # toda la tapa en el parche liso
                new_f.append([(vb, ti), (va, ti), (ci, ti)])
                continue
            ti_ = len(new_t)
            new_t.append(list(ts[ta]))  # el centro toma la textura de la orilla de este triángulo
            new_f.append([(vb, tb), (va, ta), (ci, ti_)])
    return np.array(new_v), np.array(new_t), new_f, len(loops)


def save(path, vs, ts, fs):
    with open(path, "w") as out:
        for v in vs:
            out.write("v %.5f %.5f %.5f\n" % tuple(v))
        for t in ts:
            out.write("vt %.6f %.6f\n" % tuple(t))
        for f in fs:
            out.write("f " + " ".join("%d/%d" % (v + 1, t + 1) for v, t in f) + "\n")


if __name__ == "__main__":
    SRC, DST = os.path.join(A, "mesh"), os.path.join(A, "mesh_tapada")
    os.makedirs(DST, exist_ok=True)
    for name in sorted(os.listdir(SRC)):
        if not name.endswith(".obj"):
            continue
        vs, ts, fs = load(os.path.join(SRC, name))
        pj = os.path.join(A, "tapas_uv", name[:-4] + ".json")
        nv, nt, nf, count = cap(vs, ts, fs, json.load(open(pj)) if os.path.exists(pj) else None)
        grow = np.abs(np.r_[nv.min(0) - vs.min(0), nv.max(0) - vs.max(0)]).max()
        save(os.path.join(DST, name), nv, nt, nf)
        # Solo tapas: cada triángulo con sus propios vértices.
        cv, ct, cf = [], [], []
        for f in nf[len(fs):]:
            idx = []
            for v, t in f:
                cv.append(nv[v]); ct.append(nt[t]); idx.append((len(cv) - 1, len(ct) - 1))
            cf.append(idx)
        save(os.path.join(DST, name[:-4] + "_tapas.obj"), np.array(cv), np.array(ct), cf)
        print(f"{name[:-4]:14s} tapas {count:2d}  triángulos {len(fs)} -> {len(nf)}  la caja cambia {grow:.4f}")
