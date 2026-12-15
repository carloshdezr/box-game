"""Energía de anime (v5, 2026-12-14): texturas calculadas con ruido y curvas, sin IA y sin polígonos rectos.

Diferencia con flipbooks.py: aquí cada texel es una intensidad (alfa) con núcleo fuerte y halo suave. En el juego se
emiten en modo aditivo (LightEmission ~1, Brightness alto): donde la intensidad es alta el color se satura a blanco y
donde es baja queda el color del tema. Así una sola capa da «núcleo blanco con orilla de color».

Hojas 4x4 de 1024 (celda 256, con margen transparente) e imágenes sueltas:
  llama     bucle: lenguas de energía hechas de filamentos que suben
  zarza     bucle: llama hecha solo de líneas con ramas en pico
  sombra    bucle: lenguas densas y oscuras (humo con cuerpo), para sombra y tinta
  voluta    una vez: trazo en S que crece de la cola a la punta y se deshace
  rayo      16 descargas distintas con ramas
  esquirla  16 rombos y agujas de luz
  cristal   16 cristales de hielo facetados
  pluma     16 plumas de luz
  golpe     una vez: destello filoso con agujas largas y arcos rotos
  trazo     (suelta 256x1024) pincelada de energía para cintas curvas
  anillo    (suelta 1024) aro de energía para el piso
  hebras    (suelta 512x1024, se repite en vertical) rayos finos verticales
  nebula    (suelta 1024) remolino de galaxia
  halo      (suelta 256) resplandor suave

Uso: python tools/vfx/energia.py [nombres...]  -> docs/referencias/arte/vfx5/<nombre>.png
"""
import math
import os
import sys

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "referencias", "arte", "vfx5")
N = 512  # celda de trabajo; se reduce a 256
CELL = 256


def ss(a, b, x):
    with np.errstate(divide='ignore', invalid='ignore'):
        t = np.clip(np.nan_to_num((x - a) / (b - a)), 0, 1)
    return t * t * (3 - 2 * t)


def blur(img, sigma):
    """Gaussiana por FFT con relleno (sin vuelta de borde)."""
    h, w = img.shape
    p = int(sigma * 3) + 2
    im = np.pad(img, p)
    fy, fx = np.fft.fftfreq(im.shape[0])[:, None], np.fft.rfftfreq(im.shape[1])[None, :]
    g = np.exp(-2 * (math.pi * sigma) ** 2 * (fx ** 2 + fy ** 2))
    return np.fft.irfft2(np.fft.rfft2(im) * g, im.shape)[p:p + h, p:p + w]


class Loop:
    """Ruido periódico en x, y y t: suma de ondas con vueltas enteras por ciclo, así el bucle no salta."""

    def __init__(self, seed, kx, ky, rise, n=26, drift=1):
        r = np.random.default_rng(seed)
        self.kx = r.uniform(*kx, n) * r.choice([-1, 1], n)
        self.ky = r.uniform(*ky, n)
        self.ph = r.uniform(0, 2 * math.pi, n)
        self.a = 1 / np.sqrt(self.kx ** 2 + self.ky ** 2 + 1)
        self.a /= math.sqrt((self.a ** 2).sum() / 2)
        self.m = np.maximum(1, np.round(self.ky * rise)) + r.integers(-drift, drift + 1, n)

    def __call__(self, x, y, t):
        out = np.zeros(np.broadcast(x, y).shape)
        for kx, ky, ph, a, m in zip(self.kx, self.ky, self.ph, self.a, self.m):
            out += a * np.sin(2 * math.pi * (kx * x + ky * y - m * t) + ph)
        return out


def grid(n=N, m=None):
    m = m or n
    y, x = np.mgrid[0:m, 0:n]
    return (x + .5) / n * 2 - 1, 1 - (y + .5) / m  # x -1..1, y 0 (abajo)..1 (arriba)


def glowing(core, s1=3, s2=12, k1=.55, k2=.5):
    """Núcleo + dos halos."""
    return np.clip(core + k1 * blur(core, s1) * 2 + k2 * blur(core, s2) * 3, 0, 1)


def small(a, size):
    return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 65535).astype(np.uint32).astype(np.int32), "I").convert("F").resize(size, Image.LANCZOS)) / 65535


def rgba(a):
    a = (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)
    return Image.fromarray(np.dstack([np.full_like(a, 255)] * 3 + [a]), "RGBA")


def vignette(n=N, m=0.06):
    x, y = grid(n)
    return ss(0, m, 1 - np.abs(x)) * ss(0, m, y) * ss(0, m, 1 - y)


def sheet(fn, name):
    out = Image.new("RGBA", (1024, 1024), (255, 255, 255, 0))
    v = vignette()
    for i in range(16):
        out.paste(rgba(small(fn(i) * v, (CELL, CELL))), ((i % 4) * CELL, (i // 4) * CELL))
    save(out, name)


def save(img, name):
    os.makedirs(OUT, exist_ok=True)
    img.save(os.path.join(OUT, name + ".png"))
    print("hecho", name, img.size)


# ---------------------------------------------------------------- llama
X, Y = grid()
W1, W2 = Loop(3, (.4, 1.4), (.5, 1.6), 1.4), Loop(4, (1.2, 3), (1, 3), 1.6)
R1, R2 = Loop(8, (1.0, 2.2), (.35, .9), 2.2), Loop(9, (2.2, 4.2), (.8, 1.9), 1.7)
H1 = Loop(12, (.8, 2.4), (.0, .4), 2, n=14)


def tongues(i, spread=1.0):
    t = i / 16
    x = X + (.16 * W1(X, Y, t) + .05 * W2(X, Y, t)) * ss(0, .8, Y)
    x = x * (1 + .55 * Y)  # se juntan hacia arriba
    h = np.clip(1 - np.abs(x / .86) ** 2.4, 0, 1) ** .8 * (.66 + .2 * H1(x, Y * .3, t))
    return t, x, h


def llama(i):
    """Haz de filamentos curvos que nacen abajo, se estiran y se afinan en punta. Cada uno tiene su fase: bucle."""
    t = i / 16
    r = np.random.default_rng(21)
    core, body = np.zeros((N, N)), np.zeros((N, N))
    s = np.linspace(0, 1, 34)
    for j in range(17):
        bx, amp, k, ph0, bend = r.uniform(-.56, .56), r.uniform(.07, .2), r.uniform(.7, 1.5), r.uniform(0, 6.28), r.uniform(-.3, .3)
        top = (1.0 - .9 * abs(bx) ** 1.3) * r.uniform(.7, 1.0)
        wide = r.uniform(.007, .021)
        u = (t + j / 17 * 3.0 + r.uniform(0, .1)) % 1
        head = .12 + (top - .12) * (1 - (1 - min(1, u / .62)) ** 2)
        tail = (head - .05) * ss(.35, 1.0, u)
        fade = ss(0, .12, u) * ss(1.0, .8, u)
        yy = tail + (head - tail) * s
        xx = bx * (1 - .35 * yy) + bend * yy ** 2 + amp * np.sin(6.28 * k * yy + ph0 - 6.28 * t) * yy ** .6
        prof = np.sin(math.pi * np.clip(s, 0, 1) ** .62) ** 1.1
        pts = np.c_[xx, yy * 1.84 - .92]
        core = np.maximum(core, stroke(pts, wide * .55 * prof * fade + .0006, fade * np.clip(prof * 1.6, 0, 1)))
        body = np.maximum(body, stroke(pts, wide * 4 * prof * fade + .001, .2 * fade * prof, soft=9))
        if j % 2 == 0:  # rama que se abre y termina en punta
            m = int(r.integers(10, 20)); v = np.linspace(0, 1, 16); L = (head - tail) * r.uniform(.3, .5); d = r.choice([-1, 1])
            bxs = xx[m] + d * L * .5 * v ** .8 + d * .05 * np.sin(3 * v)
            bys = yy[m] + L * v ** 1.35
            core = np.maximum(core, stroke(np.c_[bxs, bys * 1.84 - .92], wide * .4 * (1 - v) * fade + .0005, fade * (1 - .6 * v)))
    return np.clip(body + glowing(core, 2.5, 12, .5, .5), 0, 1) * ss(0, .10, Y)


def sombra(i):
    t, x, h = tongues(i)
    d = h - Y
    inside = ss(-.03, .16, d)
    n = .5 + .5 * np.clip(R1(x, Y, t) * .6 + R2(x, Y, t) * .4, -1, 1)
    return np.clip(inside * (.45 + .55 * n) + .12 * blur(inside, 12), 0, 1) * ss(.05, .42, Y) * ss(1, .6, np.abs(X))


# ---------------------------------------------------------------- curvas
def stroke(pts, widths, inten, n=N, m=None, soft=1.6):
    """Cinta a lo largo de pts (coordenadas -1..1, y arriba) con ancho e intensidad variables: máximo por segmento."""
    m = m or n
    out = np.zeros((m, n))
    asp = m / n
    q = np.array(pts) * [n / 2, n / 2] + [n / 2, 0]
    q[:, 1] = m / 2 - np.array(pts)[:, 1] * n / 2
    for k in range(len(q) - 1):
        p0, p1 = q[k], q[k + 1]
        w = max(widths[k], widths[k + 1]) * n / 2
        pad = w + 6
        x0, x1 = int(max(0, min(p0[0], p1[0]) - pad)), int(min(n, max(p0[0], p1[0]) + pad + 1))
        y0, y1 = int(max(0, min(p0[1], p1[1]) - pad)), int(min(m, max(p0[1], p1[1]) + pad + 1))
        if x1 <= x0 or y1 <= y0:
            continue
        yy, xx = np.mgrid[y0:y1, x0:x1] + .5
        d = p1 - p0
        L = d @ d + 1e-9
        u = np.clip(((xx - p0[0]) * d[0] + (yy - p0[1]) * d[1]) / L, 0, 1)
        dist = np.hypot(xx - p0[0] - u * d[0], yy - p0[1] - u * d[1])
        ww = (widths[k] + (widths[k + 1] - widths[k]) * u) * n / 2
        ii = inten[k] + (inten[k + 1] - inten[k]) * u
        v = ii * ss(ww + soft, np.maximum(ww - soft, 0) * .3, dist)
        out[y0:y1, x0:x1] = np.maximum(out[y0:y1, x0:x1], v)
    return out


# ---------------------------------------------------------------- zarza
Z1, Z2 = Loop(31, (.5, 1.3), (.6, 1.5), 1.2), Loop(32, (1.6, 3.2), (1.4, 3), 1.2)
Z3 = Loop(33, (.6, 1.8), (1.2, 2.6), 1.4)


Z1, Z2 = Loop(31, (.5, 1.3), (.6, 1.5), 1.2), Loop(32, (1.6, 3.2), (1.4, 3), 1.2)
Z3 = Loop(33, (.6, 1.8), (1.2, 2.6), 1.4)


def zarza(i):
    """Llama hecha solo de su contorno, como en los dibujos: varias capas de cúspides cóncavas con pico afilado y
    valles en V. La línea es gruesa en los valles y se vuelve aguja en los picos. Sin relleno. Bucle."""
    t = i / 16
    core = np.zeros((N, N))
    x0 = X + (.075 * Z1(X, Y, t) + .012 * Z2(X, Y, t)) * ss(0, .6, Y)
    for k in range(3):
        r = np.random.default_rng(100 + k)
        n = (5, 4, 5)[k]
        h = np.full((N, N), -.2)
        peak = np.full((N, N), .3)
        for j in range(n):
            c = -.68 + 1.36 * (j + r.uniform(.2, .8)) / n
            u = (t + j * .381966 + k * .27) % 1
            live = np.sin(math.pi * u) ** .7
            top = (1.0 - .75 * abs(c) ** 1.5) * r.uniform(.5, .97) * (1, .8, .5)[k] * (.35 + .65 * live)
            lean = c * r.uniform(.1, .45) + r.uniform(-.1, .1)
            wide = r.uniform(.3, .46)
            d = np.abs(x0 - c - lean * Y ** 1.4) / wide
            hj = top * np.clip(1 - d, 0, 1) ** 2.6 - .25 * np.clip(d - 1, 0, 9)
            peak = np.where(hj > h, top, peak)
            h = np.maximum(h, hj)
        f = h - (Y - .03)
        gy, gx = np.gradient(f, 1.0 / N, 2.0 / N)
        g1 = np.abs(np.diff(f, axis=1, append=f[:, -1:])) * N / 2  # lado derecho; en el pico la derivada central da 0
        gx = np.maximum(np.abs(gx), np.maximum(g1, np.roll(g1, 1, 1)))
        dist = np.abs(f) / np.sqrt(gx ** 2 + (gy * .5) ** 2 + .05) * .5
        q = np.clip(Y / np.maximum(peak, .1), 0, 1)
        w = .0085 * (1 - q) ** .8 + .0012
        broken = ss(-.75, .1, Z3(X, Y, t) + .3)
        core = np.maximum(core, ss(w + .004, w * .35, dist) * broken * (1 - .13 * k) * ss(0, .04, h))
    core *= ss(1, .82, np.abs(X))
    return np.clip(core + .5 * blur(core, 3) + .65 * blur(core, 12), 0, 1) * ss(.01, .09, Y)


def voluta(i):
    """Listón en S: cola larga y fina, panza con borde brillante y punta enroscada. Crece rápido y se come desde la cola."""
    t = i / 15
    head, tail = 1 - (1 - min(1, t / .4)) ** 2.2, ss(.32, 1.0, t) * 1.05
    s = np.linspace(0, 1, 120)
    # S: entra larga desde abajo a la izquierda, panza a la derecha y sale enroscada arriba.
    ctl = np.array([(-.88, -.50), (-.35, -.78), (.62, -.62), (.66, .02), (.60, .50), (-.10, .40), (-.22, .72), (-.20, .86)])
    B = np.array([math.comb(7, q) * s ** q * (1 - s) ** (7 - q) for q in range(8)])
    cx, cy = B.T @ ctl[:, 0] * 1.25 + .02 * np.sin(s * 6 + t * 3), B.T @ ctl[:, 1] * 1.12
    nx, ny = np.gradient(cy), -np.gradient(cx)
    ln = np.hypot(nx, ny); nx, ny = nx / ln, ny / ln
    live = ss(tail - .15, tail + .15, s) * ss(head + .002, head - .25, s)
    prof = np.sin(math.pi * s ** .75) ** 1.5 * live
    core, body = np.zeros((N, N)), np.zeros((N, N))
    body = stroke(np.c_[cx, cy], .062 * prof + .0006, .42 * np.clip(prof * 2.5, 0, 1), soft=5)
    for off, w, it in ((1, .011, 1), (-.8, .006, .7), (.25, .005, .6), (1.9, .004, .55), (-1.9, .003, .45)):
        px, py = cx + nx * .062 * prof * off, cy + ny * .062 * prof * off
        core = np.maximum(core, stroke(np.c_[px, py], w * prof + .0005, it * np.clip(prof * 3, 0, 1)))
    return np.clip(body + glowing(core, 2.5, 13, .5, .55), 0, 1)


def trazo():
    """Pincelada para Beams: un filo brillante con hebras que se separan y puntas muy finas."""
    n, m = 2048, 512
    r = np.random.default_rng(5)
    s = np.linspace(0, 1, 160)
    core, body = np.zeros((m, n)), np.zeros((m, n))
    for j in range(11):
        a0, a1 = (.01, .99) if j == 0 else ((.06, .9) if j == 1 else np.sort(r.uniform(.02, .98, 2)))
        if a1 - a0 < .3:
            a0, a1 = max(.02, a0 - .2), min(.98, a1 + .25)
        u = a0 + (a1 - a0) * s
        prof = np.sin(math.pi * s ** .8) ** 1.3
        c = (0, .045, -.05, .075, -.085, .03, -.028, .11, -.12, .06, -.065)[j]
        py = c * np.sin(math.pi * u) * (.7 + .5 * np.sin(u * 5 + j)) + .02 * np.sin(u * 6.5) * np.sin(math.pi * u)
        w = (.013 if j == 0 else r.uniform(.002, .006)) * prof + .0004
        core = np.maximum(core, stroke(np.c_[u * 2 - 1, py], w, (1 if j == 0 else r.uniform(.45, .9)) * np.minimum(1, prof * 2), n, m))
        if j < 5:
            body = np.maximum(body, stroke(np.c_[u * 2 - 1, py], w * 4, .22 * prof, n, m, soft=14))
    x = np.linspace(0, 1, n)
    g = np.clip(body + glowing(core, 5, 22, .5, .55), 0, 1) * ss(1, .75, np.abs(np.linspace(-1, 1, m))[:, None]) * ss(0, .01, x) * ss(1, .99, x)
    save(rgba(small(g, (1024, 256))).transpose(Image.ROTATE_90), "trazo")  # en un Beam el largo corre por el eje vertical


def anillo():
    n = 2048
    x, y = grid(n)
    y = y * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x) / (2 * math.pi)
    rng = np.random.default_rng(2)

    def ang(seed, lo, hi, c=7):
        q = np.random.default_rng(seed)
        o = 0
        for k in q.integers(lo, hi, c):
            o = o + np.sin(2 * math.pi * k * a + q.uniform(0, 6.28) + r * q.uniform(-9, 9))
        return o / math.sqrt(c / 2)
    core = np.zeros((n, n))
    for j in range(9):
        r0 = .70 + .012 * ang(20 + j, 2, 6) + rng.normal(0, .03) * (j > 1)
        w = (.0034 if j < 2 else .0016) * (1 + .8 * ang(40 + j, 1, 5))
        k = (1 if j < 2 else .75) * ss(-.7, .9, ang(60 + j, 1, 4) + (1.1 if j < 2 else 0))
        core = np.maximum(core, k * np.exp(-((r - r0) / np.maximum(w, .0009)) ** 2))
    # lenguas tangenciales hacia afuera
    for j in range(26):
        th = rng.uniform(0, 2 * math.pi)
        L = rng.uniform(.25, .7)
        s = np.linspace(0, 1, 30)
        rr = .70 + rng.uniform(.05, .2) * s ** 1.8 * rng.choice([1, 1, 1, -.6])
        an = th + L * s
        core = np.maximum(core, stroke(np.c_[rr * np.cos(an), rr * np.sin(an)], .0035 * np.sin(math.pi * s ** .6) + .0003, .9 * (1 - s * .7), n))
    haze = np.exp(-((r - .70) / .10) ** 2) * (.16 + .05 * ang(90, 2, 9))
    fill = .05 * ss(.75, .2, r)
    g = np.clip(glowing(core, 5, 26, .45, .45) + haze + fill, 0, 1) * ss(1, .9, r)
    save(rgba(small(g, (1024, 1024))), "anillo")


def hebras():
    """Rayos verticales finos; se repite en vertical para subir sin costura."""
    n, m = 1024, 2048
    x, y = np.linspace(0, 1, n), np.linspace(0, 1, m, endpoint=False)
    out = np.zeros((m, n))
    r = np.random.default_rng(31)
    for j in range(34):
        cx, cy, L = r.uniform(.05, .95), r.uniform(0, 1), r.uniform(.12, .42)
        w = r.uniform(.0011, .0034)
        d = (y - cy + .5) % 1 - .5
        u = np.clip(d / L + .5, 0, 1)
        prof = np.sin(math.pi * u) ** 1.2
        bend = cx + .008 * np.sin(u * 4 + j)
        out = np.maximum(out, r.uniform(.5, 1) * prof[:, None] * np.exp(-((x[None, :] - bend[:, None]) / w) ** 2))
    g = np.vstack([out] * 3)
    g = glowing(g, 4, 16, .6, .55)[m:2 * m]
    save(rgba(small(g, (512, 1024))), "hebras")


def rayo(i):
    r = np.random.default_rng(100 + i)

    def bolt(p0, p1, rough, lv):
        pts = [np.array(p0), np.array(p1)]
        for _ in range(lv):
            new = [pts[0]]
            for a, b in zip(pts, pts[1:]):
                d = b - a
                mid = (a + b) / 2 + np.array([-d[1], d[0]]) * r.normal(0, rough)
                new += [mid, b]
            pts = new
        return np.array(pts)
    main = bolt((r.uniform(-.25, .25), -.9), (r.uniform(-.3, .3), .9), .19, 6)
    s = np.linspace(0, 1, len(main))
    core = stroke(main, .013 * np.sin(math.pi * s) ** .5 + .002, np.full(len(main), 1.0))
    for _ in range(r.integers(3, 6)):
        k = r.integers(8, len(main) - 10)
        d = main[min(k + 6, len(main) - 1)] - main[k]
        a = math.atan2(d[1], d[0]) + r.choice([-1, 1]) * r.uniform(.5, 1.1)
        L = r.uniform(.2, .55)
        br = bolt(main[k], main[k] + L * np.array([math.cos(a), math.sin(a)]), .2, 4)
        u = np.linspace(0, 1, len(br))
        core = np.maximum(core, stroke(br, .007 * (1 - u) + .001, .9 * (1 - u * .75)))
    return glowing(core, 3, 14, .55, .6)


def esquirla(i):
    r = np.random.default_rng(300 + i)
    a = math.pi / 2 + r.uniform(-.35, .35)
    L, w = r.uniform(.5, .85), r.uniform(.04, .13)
    x, y = X, Y * 2 - 1
    u, v = x * math.cos(a) + y * math.sin(a), -x * math.sin(a) + y * math.cos(a)
    u = u - r.uniform(-.1, .1)
    v = v - .10 * r.uniform(-1, 1) * (u ** 2)
    prof = np.clip(1 - np.abs(u) / L, 0, 1) ** 1.5
    d = np.abs(v) / (w * prof + 1e-4)
    core = ss(1.0, .55, d) * (prof > 0)
    return np.clip(glowing(core * .95, 3, 15, .5, .6), 0, 1)


def cristal(i):
    """Racimo de agujas de hielo con facetas: cara clara, cara media y filo blanco."""
    r = np.random.default_rng(500 + i)
    x, y = X, Y * 2 - 1
    out = np.zeros((N, N))
    for j in range(r.integers(2, 5)):
        a = math.pi / 2 + (0 if j == 0 else r.uniform(-.75, .75))
        L, w = (1.55 if j == 0 else r.uniform(.6, 1.1)), (.17 if j == 0 else r.uniform(.07, .12))
        bx, by = 0, -.82
        u = (x - bx) * math.cos(a) + (y - by) * math.sin(a)
        v = -(x - bx) * math.sin(a) + (y - by) * math.cos(a)
        t = u / L
        prof = w * np.minimum(np.clip(t / .16, 0, 1) * .4 + .6, np.clip((1 - t) / .34, 0, 1))
        ins = (t > 0) & (t < 1) & (np.abs(v) < prof)
        ridge = w * .22 * (1 if j % 2 else -1)
        face = np.where(v > ridge, .26, .10) + .10 * t
        edge = .8 * np.exp(-((np.abs(v) - prof) / .012) ** 2) + .55 * np.exp(-((v - ridge) / .008) ** 2)
        s = np.where(ins, np.clip(face + edge, 0, 1), 0)
        out = np.where(ins, np.maximum(s, out * .4), out)
    return np.clip(blur(out, .9) + .35 * blur(out, 12), 0, 1)


def pluma(i):
    r = np.random.default_rng(700 + i)
    a = math.pi / 2 + r.uniform(-.5, .5)
    bend = r.uniform(-.35, .35)
    x, y = X, Y * 2 - 1
    u = x * math.cos(a) + y * math.sin(a)
    v = -x * math.sin(a) + y * math.cos(a) - bend * (u ** 2 - .3)
    t = (u + .78) / 1.5
    prof = .17 * np.clip(np.sin(math.pi * np.clip(t, 0, 1) ** .75), 0, 1) ** .7 * (t > 0) * (t < 1)
    barb = .5 + .5 * np.sin((t * 46 - np.abs(v) * 38))
    notch = ss(.7, .95, np.sin(t * 17 + np.sign(v) * 1.3))
    ins = ss(prof, prof * .86, np.abs(v) * (1 + .3 * notch)) * (prof > .01)
    sh = np.exp(-(v / .011) ** 2) * (t > -.12) * (t < .96)
    body = ins * (.10 + .30 * barb)
    edge = np.exp(-((np.abs(v) - prof) / .012) ** 2) * (prof > .02) * .7
    return np.clip(body + edge + sh + .5 * blur(body + sh, 12), 0, 1)


def golpe(i):
    """Impacto: agujas largas y delgadas, arcos rotos y núcleo que dura 3 cuadros."""
    r = np.random.default_rng(900)
    t = i / 15
    out = np.zeros((N, N))
    grow = 1 - (1 - min(1, t / .3)) ** 3
    eat = ss(.12, 1, t)
    for j in range(30):
        a = j / 30 * 2 * math.pi + r.normal(0, .07)
        L, w = (r.uniform(.72, .96) if j % 3 == 0 else r.uniform(.35, .7)), r.uniform(.003, .010)
        r0, r1 = .10 + (L - .05) * eat, .08 + (L - .08) * grow
        if r1 - r0 < .02:
            continue
        s = np.linspace(0, 1, 12)
        rr = r0 + (r1 - r0) * s
        aa = a + .05 * s * r.choice([-1, 1])
        out = np.maximum(out, stroke(np.c_[rr * np.cos(aa), rr * np.sin(aa)], w * (1 - .5 * eat) * np.sin(math.pi * s ** .55) + .0008, np.ones(12)))
    R = .18 + .62 * grow * (.75 + .25 * t)
    for j in range(7):
        a0, L = r.uniform(0, 6.28), r.uniform(.5, 1.2) * (1 - eat * .8)
        s = np.linspace(0, 1, 26)
        rr = R * (1 + r.uniform(-.06, .06) + .05 * s)
        out = np.maximum(out, stroke(np.c_[rr * np.cos(a0 + L * s), rr * np.sin(a0 + L * s)], .013 * (1 - t) * np.sin(math.pi * s) + .0005, .9 * np.ones(26) * (1 - eat)))
    rad = np.hypot(X, Y * 2 - 1)
    # Núcleo: estrella de lados cóncavos (no un disco), girada y más grande al nacer.
    k = (1 - t) ** 1.6
    ca, sa = math.cos(.35), math.sin(.35)
    u, v = np.abs(X * ca + (Y * 2 - 1) * sa), np.abs(-X * sa + (Y * 2 - 1) * ca)
    d = (u / (.78 * k + .02)) ** .52 + (v / (.46 * k + .02)) ** .52
    core = (ss(1.06, .86, d) + .5 * np.exp(-(rad / (.05 + .16 * k)) ** 2)) * ss(.5, .2, t)
    return np.clip(glowing(out, 2, 9, .35, .3) + core, 0, 1)


def halo():
    """Brillo redondo suave con un poco de textura: resplandor detrás del guante y del cuerpo."""
    x, y = grid(512)
    r = np.hypot(x, y * 2 - 1)
    save(rgba(small(np.exp(-(r / .42) ** 2) * ss(1, .7, r), (256, 256))), "halo")


def nebula():
    n = 2048
    x, y = grid(n)
    y = y * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x)
    sp = a + 3.4 * np.log(r + .06)
    q = np.random.default_rng(77)
    n1 = sum(np.sin(k * sp + q.uniform(0, 6.28) + r * q.uniform(-14, 14)) / math.sqrt(k) for k in (2, 2, 4, 5, 6, 8, 11, 14))
    n2 = sum(np.sin(k * sp + q.uniform(0, 6.28) + r * q.uniform(-30, 30)) for k in (2, 6, 9, 12, 16))
    arms = ss(-.2, 1.6, np.cos(2 * sp) * 1.1 + .35 * n1)
    fil = np.exp(-(np.abs(n2) / .35) ** 1.2) * arms
    g = (.42 * arms + .5 * fil) * np.exp(-(r / .52) ** 2.4) + np.exp(-(r / .075) ** 1.5)
    star = np.zeros((n, n))
    for _ in range(170):
        rr, th = q.uniform(.1, .92) ** .8, q.uniform(0, 6.28)
        cx, cy = int((rr * math.cos(th) + 1) * n / 2), int((rr * math.sin(th) + 1) * n / 2)
        b = q.uniform(.4, 1)
        star[max(0, cy - 2):cy + 3, max(0, cx - 2):cx + 3] = b
    g = g + glowing(star, 3, 10, .7, .5)
    save(rgba(small(np.clip(g, 0, 1) * ss(1, .85, r), (1024, 1024))), "nebula")


SHEETS = dict(llama=llama, zarza=zarza, sombra=sombra, voluta=voluta, rayo=rayo, esquirla=esquirla, cristal=cristal, pluma=pluma, golpe=golpe)
SINGLES = dict(trazo=trazo, anillo=anillo, hebras=hebras, nebula=nebula, halo=halo)
if __name__ == "__main__":
    for nm in sys.argv[1:] or [*SHEETS, *SINGLES]:
        if nm in SHEETS:
            sheet(SHEETS[nm], nm)
        else:
            SINGLES[nm]()
