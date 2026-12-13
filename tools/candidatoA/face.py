# Cabeza: pelo negro limpio (sin el mechÃ³n azul), piel en dos tonos y la cara de la referencia (cejas marcadas,

# ojos simples, boca recta) proyectada de frente sobre la cara del A, borrando sus rasgos.

import numpy as np

def seg(x, y, a, b, w):

    """Distancia a un segmento (a-b) menos medio grosor: <0 adentro."""

    ax, ay = a; bx, by = b

    vx, vy = bx - ax, by - ay

    t = np.clip(((x - ax) * vx + (y - ay) * vy) / (vx * vx + vy * vy), 0, 1)

    return np.hypot(x - ax - t * vx, y - ay - t * vy) - w / 2

def box(x, y, c, half, r=0.01):

    qx, qy = np.abs(x - c[0]) - half[0] + r, np.abs(y - c[1]) - half[1] + r

    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r

def cover(d, edge=0.006):

    return np.clip(0.5 - d / edge, 0, 1)[..., None]

FACE = dict(eye_y=-0.30, eye_x=0.205, brow_in=(0.075, -0.155), brow_out=(0.33, -0.075), brow_w=0.06,

            mouth_y=-0.63, mouth_w=0.15, mouth_t=0.024)

def paint(col, p, n, used, headpos, PAL, classify, cel, ns=None):
    ns = n if ns is None else ns  # normal suavizada, solo para la sombra de la piel

    k = classify(col)

    q = p - np.array(headpos)

    x, y, z = q[..., 0], q[..., 1], q[..., 2]

    out = np.zeros_like(col)

    hair = k["dark"] | k["blue"] | (k["white"] & (y > 0.02))

    ear = k["blue"] & (np.abs(x) > 0.5) & (y < 0.1)

    hair &= ~ear

    # Borde del pelo limpio: el A lo trae dentado y con motas (nuca, sienes). Filtro de mayoría sobre la máscara.
    from PIL import Image, ImageFilter
    m = Image.fromarray((hair * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(31))
    hair = (np.asarray(m) > 127) & ~ear
    # Cuero cabelludo que asoma entre mechones (arriba de la oreja) -> pelo.
    # Nuca: borde limpio con puntas cortas (en lugar del borde dentado del A).
    back = (z > 0.15) & (np.abs(x) < 0.66)
    ang = np.arctan2(x, z)
    edge = -0.66 + 0.045 * np.abs(np.sin(ang * 9))
    hair = np.where(back, y > edge, hair)
    # Mayoría en 3D (vóxeles de 3.5 cm, vecindad 3x3x3): limpia motas y bordes dentados sin importar
    # cómo está cortado el atlas de la textura.
    def majority3d(mask, sel, vox=0.03):
        P_ = q[sel] / vox
        lo = np.floor(P_.min(0)) - 2
        g = P_ - lo                      # coordenadas en celdas, positivas
        dims = (np.floor(g.max(0)) + 3).astype(np.int64)
        cell = np.floor(g).astype(np.int64)
        lin = (cell[:, 0] * dims[1] + cell[:, 1]) * dims[2] + cell[:, 2]
        T = np.bincount(lin, minlength=dims.prod()).astype(np.float32).reshape(dims)
        H = np.bincount(lin, weights=mask[sel].astype(np.float32), minlength=dims.prod()).reshape(dims)
        Ts = np.zeros_like(T); Hs = np.zeros_like(H)
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                for dz in (-1, 0, 1):
                    Ts += np.roll(T, (dx, dy, dz), (0, 1, 2)); Hs += np.roll(H, (dx, dy, dz), (0, 1, 2))
        F = np.where(Ts > 0, Hs / np.maximum(Ts, 1), np.nan)
        # interpolación trilineal en los centros de celda (ignora celdas vacías)
        c = g - 0.5; i0 = np.floor(c).astype(np.int64); t = c - i0
        num = np.zeros(len(g)); den = np.zeros(len(g))
        for ox in (0, 1):
            for oy in (0, 1):
                for oz in (0, 1):
                    w = (t[:, 0] if ox else 1 - t[:, 0]) * (t[:, 1] if oy else 1 - t[:, 1]) * (t[:, 2] if oz else 1 - t[:, 2])
                    v = F[np.clip(i0[:, 0] + ox, 0, dims[0] - 1), np.clip(i0[:, 1] + oy, 0, dims[1] - 1), np.clip(i0[:, 2] + oz, 0, dims[2] - 1)]
                    ok = ~np.isnan(v)
                    num[ok] += w[ok] * v[ok]; den[ok] += w[ok]
        out = mask.copy(); out[sel] = (num / np.maximum(den, 1e-6)) > 0.5
        return out
    front = (n[..., 2] < -0.15) & (z < -0.35)
    sel = used & ~(front & (np.abs(x) < 0.5) & (y < 0.0)) & ~ear
    hair = majority3d(hair, sel)
    back = (z > 0.15) & (np.abs(x) < 0.66)
    hair = np.where(back, y > edge, hair)
    # Restos del ojo y la ceja del A en los costados de la cara (no son pelo).
    hair &= ~((n[..., 2] < -0.3) & (y < -0.12) & (y > -0.55) & (np.abs(x) < 0.62))
    front = (n[..., 2] < -0.15) & (z < -0.35)

    face = front & (np.abs(x) < 0.52) & (y < -0.02) & (y > -0.95)

    curl = (k["dark"] | k["blue"]) & (z < -0.665) & (y > -0.24)  # el mechón que cae sobre la frente sobresale

    face &= ~curl

    hair = (hair & ~face) | curl

    skin = ~hair

    # Piel en dos tonos (en la cara la sombra casi no entra: cara limpia, como en anime).

    out[skin] = cel(ns[skin], PAL["piel"], PAL["piel_s"], cut=-0.15)

    fc = face & skin

    out[fc] = cel(ns[fc], PAL["piel"], PAL["piel_s"], cut=-0.55)

    # Pelo en tres tonos: sombra, base y brillo arriba.

    d = (n * np.array([-0.35, 0.75, -0.55]) / np.linalg.norm([-0.35, 0.75, -0.55])).sum(-1)

    h = hair

    tone = np.where(d[h] < 0.0, 0, np.where(d[h] < 0.62, 1, 2))

    out[h] = np.stack([PAL["pelo_s"], PAL["pelo"], PAL["pelo_l"]])[tone]

    # Rasgos de la referencia, proyectados de frente.

    F = FACE

    for s in (-1, 1):

        ex = s * F["eye_x"]

        sclera = box(x, y, (ex, F["eye_y"]), (0.085, 0.048), 0.012)

        iris = box(x, y, (ex - s * 0.018, F["eye_y"] - 0.004), (0.034, 0.05), 0.008)

        lid = seg(x, y, (ex + s * 0.1, F["eye_y"] + 0.058), (ex - s * 0.095, F["eye_y"] + 0.042), 0.028)

        bi, bo = F["brow_in"], F["brow_out"]

        brow = seg(x, y, (s * bi[0], bi[1]), (s * bo[0], bo[1]), F["brow_w"])

        for d_, c_ in ((sclera, "ojo"), (iris, "linea"), (lid, "linea"), (brow, "linea")):

            a = cover(d_) * (face & (n[..., 2] < -0.45))[..., None]

            out = out * (1 - a) + PAL[c_] * a

    mouth = seg(x, y, (-F["mouth_w"] / 2, F["mouth_y"]), (F["mouth_w"] / 2, F["mouth_y"] - 0.004), F["mouth_t"])

    a = cover(mouth) * face[..., None]

    out = out * (1 - a) + PAL["linea"] * a

    return out

