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
  latigos   (2 sueltas 256x1024) filamentos de llama con púas, para las auras
  anillo    (suelta 1024) aro de energía para el piso
  hebras    (suelta 512x1024, se repite en vertical) rayos finos verticales
  nebula    (suelta 1024) remolino de galaxia
  halo      (suelta 256) resplandor suave
  Rareza alta (2026-12-15): lazo y escama (256x1024, se repiten a lo largo: energía que rodea el brazo y cuerpo del
  dragón), cabeza (dragón de perfil, hocico hacia arriba, y su espejo), garra (tres zarpazos), copo (runa de hielo),
  aurora (cortina 1024x512, se repite a lo ancho), estrella (destello de puntas), onda (aro filoso), fisura (grietas
  de luz en el piso), ala (ala de plumas de luz), petalo (16 pétalos)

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


def latigo(seed=3):
    """Látigo de llama para Beams (base -> punta): un filo que ondula y se afila, con hebras que se enroscan en él y se
    despegan en púas curvas, como los filamentos de aura-objetivo.png."""
    n, m = 2048, 640
    r = np.random.default_rng(seed)
    s = np.linspace(0, 1, 200)
    k = np.array([1.1, 2.3, 3.7]) * r.uniform(.85, 1.15, 3)
    ph = r.uniform(0, 6.28, 3)

    def spine(u):
        return (.085 * np.sin(u * k[0] * 3.1 + ph[0]) + .04 * np.sin(u * k[1] * 3.1 + ph[1]) + .018 * np.sin(u * k[2] * 3.1 + ph[2])) * ss(0, .25, u)

    core, body = np.zeros((m, n)), np.zeros((m, n))

    def line(u, y, w, lv, halo=False):
        nonlocal core, body
        core = np.maximum(core, stroke(np.c_[u * 2 - 1, y], w, lv, n, m))
        if halo:
            body = np.maximum(body, stroke(np.c_[u * 2 - 1, y], w * 7, .2 * lv, n, m, soft=20))

    taper = ss(0, .18, s) * (1 - s) ** .75
    line(.01 + .98 * s, spine(.01 + .98 * s), .0062 * taper + .0005, np.minimum(1, taper * 6), True)
    for j in range(5):  # hebras enroscadas en el filo
        a0, a1 = r.uniform(0, .3), r.uniform(.55, .95)
        u = a0 + (a1 - a0) * s
        prof = np.sin(math.pi * s ** .8)
        y = spine(u) + r.choice([-1, 1]) * (.06 + .06 * r.random()) * np.sin(u * r.uniform(7, 13) + j) * prof
        line(u, y, .0026 * prof + .0004, .85 * np.minimum(1, prof * 2))
    for j in range(9):  # púas: salen tangentes y se abren hacia un lado
        a0 = .08 + .78 * (j + r.uniform(0, .8)) / 9
        L = r.uniform(.14, .3) * (1.15 - .6 * a0)
        u = a0 + L * s
        side = (1 if j % 2 else -1)
        y = spine(u) * (1 - s * .25) + side * r.uniform(.08, .17) * s ** 1.9
        line(np.minimum(u, .995), y, .0042 * (1 - s) ** .9 * ss(0, .12, s) + .0005, (1 - s * .35) * ss(0, .15, s), j < 3)
    x = np.linspace(0, 1, n)
    g = np.clip(body + glowing(core, 5, 20, .5, .55), 0, 1)
    g = g * ss(1, .8, np.abs(np.linspace(-1, 1, m))[:, None]) * ss(0, .03, x) * ss(1, .99, x)
    return rgba(small(g, (1024, 320))).resize((1024, 256), Image.LANCZOS).transpose(Image.ROTATE_90)


def latigos():
    save(latigo(3), "latigo")
    save(latigo(11), "latigo_b")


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


# ---------------------------------------------------------------- rareza alta (2026-12-15)
def along(g, name, size=(1024, 256)):
    """Guarda una tira horizontal girada: en un Beam el largo corre por el eje vertical de la imagen."""
    save(rgba(small(g, size)).transpose(Image.ROTATE_90), name)


def tile3(fn, n, m, s1, s2, k1, k2):
    """Dibuja con x periódica: repite tres veces, aplica el halo y recorta el centro."""
    core, body = fn()
    g = np.hstack([core] * 3)
    b = np.hstack([body] * 3)
    return np.clip(b + glowing(g, s1, s2, k1, k2), 0, 1)[:, n:2 * n] * ss(1, .72, np.abs(np.linspace(-1, 1, m))[:, None])


def lazo():
    """Cordón de energía: un filo fuerte y hebras que se cruzan. Se repite a lo largo."""
    n, m = 2048, 512
    u = (np.arange(n) + .5) / n
    v = np.linspace(-1, 1, m)[:, None]

    def draw():
        r = np.random.default_rng(61)
        core, body = np.zeros((m, n)), np.zeros((m, n))
        for j in range(8):
            c = sum(r.uniform(.3, 1) / k * np.sin(2 * math.pi * k * u + r.uniform(0, 6.28)) for k in (1, 2, 3))
            c = c * (.10 if j == 0 else r.uniform(.14, .34))
            live = 1 if j == 0 else ss(-.5, .5, np.sin(2 * math.pi * u * r.integers(1, 3) + r.uniform(0, 6.28)))
            w = (.055 * (1 + .35 * np.sin(4 * math.pi * u)) if j == 0 else .014 + .012 * live)
            core = np.maximum(core, (1 if j == 0 else .75) * live * ss(1, .4, np.abs(v - c) / w))
            if j == 0:
                body = .38 * np.exp(-((v - c) / .24) ** 2)
        return core, body
    along(tile3(draw, n, m, 5, 22, .5, .5), "lazo")


def escama():
    """Cuerpo de dragón visto desde arriba: lomo con aletas, escamas en V y orilla de luz. Se repite a lo largo."""
    n, m = 2048, 512
    u = (np.arange(n) + .5) / n
    v = np.linspace(-1, 1, m)[:, None]

    def draw():
        R = .46
        a = np.abs(v)
        core = np.zeros((m, n))
        edge = np.exp(-((a - R) / .022) ** 2)
        # escamas: arcos en V que avanzan hacia la cabeza (derecha)
        q = (u * 12 + a * 2.1) % 1
        scale = np.exp(-((q - .5) / .075) ** 2) * (a < R) * (.45 + .5 * a / R)
        # lomo: línea central con aletas triangulares
        f = (u * 6) % 1
        fin = .17 * np.clip(1 - f, 0, 1) ** 1.2
        spine = ss(.03, .008, a) + .9 * (ss(fin + .012, fin, a) - .72 * ss(fin - .012, fin - .03, a))
        # púas laterales
        h = (u * 6 + .5) % 1
        spike = R + .34 * np.clip(1 - np.abs(h - .25 - (a - R) * .9) / .25, 0, 1) ** 1.5
        sp = np.exp(-((a - spike) / .02) ** 2) * (spike > R + .01)
        core = np.clip(edge + scale + spine + sp * .9, 0, 1)
        body = np.broadcast_to(.30 * (a < R), (m, n)) + .10 * np.exp(-(v / .5) ** 2)
        return core, body * np.ones((m, n))
    along(tile3(draw, n, m, 4, 20, .4, .4), "escama")


def curve(ctl, k=40):
    """Bézier de cualquier grado."""
    ctl = np.array(ctl, float)
    s, g = np.linspace(0, 1, k), len(ctl) - 1
    return np.array([math.comb(g, q) * s ** q * (1 - s) ** (g - q) for q in range(g + 1)]).T @ ctl, s


def smooth(pts, k=10):
    """Catmull-Rom por los puntos."""
    p = np.array(pts, float)
    q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for i in range(1, len(q) - 2):
        for t in np.linspace(0, 1, k, endpoint=False):
            out.append(.5 * (2 * q[i] + (q[i + 1] - q[i - 1]) * t + (2 * q[i - 1] - 5 * q[i] + 4 * q[i + 1] - q[i + 2]) * t ** 2
                             + (3 * q[i] - q[i - 1] - 3 * q[i + 1] + q[i + 2]) * t ** 3))
    return np.array(out + [p[-1]])


def cabeza():
    """Cabeza de dragón de perfil con el hocico abierto, hecha de líneas de luz con relleno tenue. Se guardan dos,
    una en espejo: un Beam no se puede reflejar y sin eso quedaría de cabeza al mirar al otro lado."""
    from PIL import ImageDraw
    n = 1024
    core = np.zeros((n, n))

    def line(pts, w, ends=(.15, .15), k=1.0):
        nonlocal core
        q = smooth(pts)
        s = np.linspace(0, 1, len(q))
        prof = np.minimum(ends[0] + (1 - ends[0]) * ss(0, .35, s), ends[1] + (1 - ends[1]) * ss(1, .65, s))
        core = np.maximum(core, stroke(q, w * prof + .0008, k * np.ones(len(q)), n))
        return q

    def fill(pts, v):
        im = Image.new("L", (n, n), 0)
        ImageDraw.Draw(im).polygon([((x + 1) * n / 2, (1 - y) * n / 2) for x, y in pts], fill=255)
        return np.asarray(im) / 255. * v
    top = line([(-.60, .16), (-.36, .34), (-.16, .42), (.04, .38), (.16, .25), (.36, .21), (.54, .27), (.68, .24), (.78, .10), (.77, -.02), (.71, -.07)], .016, (.2, .8))
    lip = line([(.71, -.07), (.58, .02), (.36, .00), (.16, -.06), (-.04, -.16)], .012, (.8, .5))
    jaw = line([(-.04, -.16), (.12, -.24), (.32, -.35), (.50, -.40), (.62, -.34), (.66, -.40), (.58, -.50), (.40, -.54), (.16, -.49), (-.06, -.42), (-.24, -.38)], .014, (.5, .3))
    neck_t, neck_b = line([(-.60, .16), (-.78, .10), (-.98, .12)], .012, (.9, .2)), line([(-.24, -.38), (-.52, -.40), (-.98, -.34)], .012, (.9, .2))
    body = np.maximum(fill(np.vstack([top, lip, [(-.04, -.16), (-.24, -.38), (-.52, -.40), (-.98, -.34), (-.98, .12), (-.78, .10)]]), .30), fill(jaw, .30))
    # colmillos
    for x, y, L, d in ((.66, -.03, .17, -1), (.54, .0, .10, -1), (.43, .0, .09, -1), (.32, -.02, .08, -1), (.20, -.05, .07, -1),
                       (.58, -.36, .15, 1), (.47, -.38, .09, 1), (.36, -.35, .08, 1), (.25, -.31, .07, 1)):
        t = [(x - .030, y), (x + .030, y), (x - .012, y + d * L)]
        core = np.maximum(core, fill(t, 1))
    # cuernos: gruesos en la base, en punta atrás
    for ctl, w in (([(-.14, .40), (-.30, .66), (-.62, .66), (-.97, .90)], .058), ([(-.30, .34), (-.46, .50), (-.70, .44), (-.95, .56)], .036)):
        q, u = curve(ctl)
        wd = w * (1 - u) ** .8
        d = np.gradient(q, axis=0)
        nn = np.c_[-d[:, 1], d[:, 0]] / np.hypot(d[:, 0], d[:, 1])[:, None]
        body = np.maximum(body, fill(np.vstack([q + nn * wd[:, None], (q - nn * wd[:, None])[::-1]]), .38))
        for e in (1, -1):
            core = np.maximum(core, stroke(q + nn * wd[:, None] * e, .008 * (1 - .5 * u), np.ones(40), n))
        for f in range(5, 34, 5):  # anillos del cuerno
            core = np.maximum(core, stroke([q[f] + nn[f] * wd[f], q[f + 1] - nn[f + 1] * wd[f + 1]], [.004, .004], [.7, .7], n))
    # melena y púas de la quijada
    for x, y, dx, dy in ((-.36, .18, -.42, .10), (-.34, .04, -.46, -.02), (-.30, -.10, -.44, -.14), (-.26, -.24, -.36, -.24), (-.12, -.40, -.20, -.26), (.10, -.50, -.10, -.18)):
        core = np.maximum(core, stroke(curve([(x + .06, y + .04), (x + dx * .4, y + dy * .2), (x + dx, y + dy)], 16)[0], .016 * (1 - np.linspace(0, 1, 16)) + .001, np.ones(16) * .95, n))
        core = np.maximum(core, stroke(curve([(x + .08, y - .06), (x + dx * .5, y - .05 + dy * .4), (x + dx, y + dy)], 16)[0], .006 * np.ones(16), np.ones(16) * .8, n))
    # ceja, ojo, nariz, pómulo, bigotes y lengua
    line([(-.14, .30), (.02, .27), (.16, .17)], .026, (.1, .3))
    core = np.maximum(core, fill([(-.07, .20), (.04, .20), (.13, .12), (.02, .12)], 1))
    line([(.60, .17), (.66, .18), (.69, .13), (.64, .11)], .011)
    line([(-.10, .06), (.08, .02), (.24, .08), (.40, .10)], .008, k=.8)
    line([(-.20, -.02), (-.14, -.16), (-.18, -.30)], .010, k=.9)
    line([(.70, .20), (.92, .38), (.74, .62), (.40, .58), (.18, .78)], .011, (.9, .02))
    line([(.64, -.06), (.88, -.14), (.94, -.44), (.70, -.66), (.80, -.86)], .010, (.9, .02))
    line([(.04, -.22), (.22, -.22), (.38, -.18), (.50, -.24)], .012, (.8, .05), .8)
    lim = ss(-1, -.72, grid(n)[0])  # el cuello se funde con el cuerpo
    g = np.clip(body + glowing(core, 4, 20, .45, .45), 0, 1) * lim
    im = rgba(small(g, (512, 512)))
    along_im = im.transpose(Image.ROTATE_90)  # hocico hacia arriba: el largo del Beam
    save(along_im, "cabeza")
    save(im.transpose(Image.FLIP_TOP_BOTTOM).transpose(Image.ROTATE_90), "cabeza_espejo")


def garra():
    """Zarpazo: tres tajos curvos, gruesos a la mitad y en punta en los extremos, con chispas."""
    n = 1024
    r = np.random.default_rng(45)
    core, body = np.zeros((n, n)), np.zeros((n, n))
    for j, (dx, L) in enumerate(((-.36, .78), (0, .95), (.36, .80))):
        p, s = curve([(dx + .34, L * .95), (dx + .10, L * .45), (dx - .06, -L * .2), (dx - .34, -L * .9)], 60)
        prof = np.sin(math.pi * s ** 1.25) ** 1.15
        core = np.maximum(core, stroke(p, .045 * prof + .001, np.clip(prof * 4, 0, 1), n))
        body = np.maximum(body, stroke(p + [.03, 0], .10 * prof + .001, .4 * prof, n, soft=26))
        for _ in range(7):
            k = r.integers(12, 52)
            d = r.uniform(.05, .16)
            q = np.linspace(0, 1, 8)
            core = np.maximum(core, stroke(np.c_[p[k, 0] + q * d * r.choice([-1, 1]), p[k, 1] - q * d * r.uniform(.6, 1.6)], .007 * (1 - q) + .0008, np.ones(8) * .8, n))
    save(rgba(small(np.clip(body + glowing(core, 5, 24, .5, .5), 0, 1) * ss(1, .9, np.abs(grid(n)[0])), (512, 512))), "garra")


def copo():
    """Runa de hielo para el piso: copo de seis brazos con ramas y dos aros finos."""
    n = 2048
    core = np.zeros((n, n))
    s = np.linspace(0, 1, 14)
    for k in range(6):
        a = k * math.pi / 3 + math.pi / 6
        d, q = np.array([math.cos(a), math.sin(a)]), np.array([-math.sin(a), math.cos(a)])
        core = np.maximum(core, stroke(np.outer(.06 + .80 * s, d), .010 * (1 - .75 * s), np.ones(14), n))
        for t, L in ((.22, .12), (.38, .19), (.54, .16), (.68, .10)):
            for e in (1, -1):
                core = np.maximum(core, stroke(d * t + np.outer(s * L, d * .62 + q * e * .78), .0075 * (1 - s) + .0008, np.ones(14), n))
        for e in (1, -1):  # rombo del centro
            core = np.maximum(core, stroke(d * .16 + np.outer(s * .13, d * -.5 + q * e * .6), .005 * np.ones(14), np.ones(14), n))
    x, y = grid(n)
    y = y * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x)
    for R, w, k in ((.80, .0045, 12), (.46, .0030, 6)):
        core = np.maximum(core, np.exp(-((r - R - .012 * np.abs(np.sin(a * k / 2))) / w) ** 2))
    tick = (np.abs(np.sin(a * 36)) > .93) * np.exp(-((r - .87) / .016) ** 2)
    core = np.maximum(core, tick * .8)
    save(rgba(small(np.clip(glowing(core, 4, 22, .5, .5) + .06 * ss(.85, .3, r), 0, 1) * ss(1, .95, r), (1024, 1024))), "copo")


def aurora():
    """Cortina: orilla de abajo ondulada y brillante, rayos verticales que se desvanecen hacia arriba."""
    n, m = 2048, 1024
    u, v = (np.arange(n) + .5) / n, 1 - (np.arange(m) + .5)[:, None] / m
    r = np.random.default_rng(88)

    def wave(ks, amp):
        return sum(amp / math.sqrt(k) * np.sin(2 * math.pi * k * u + r.uniform(0, 6.28)) for k in ks)
    g = np.zeros((m, n))
    for base, amp, top, k in ((.14, .05, .78, 1), (.30, .06, .60, .55)):
        lo = base + wave((1, 2, 3, 5), amp)
        ray = .5 + .5 * np.clip(wave((9, 14, 23, 31, 44, 57), .95), -1, 1)
        ray2 = .5 + .5 * np.clip(wave((2, 3, 5, 7), .9), -1, 1)
        h = np.clip((v - lo) / (top * (.45 + .55 * ray2)), 0, 2)
        veil = (v > lo) * np.exp(-2.6 * h) * (.22 + .78 * ray ** 1.5)
        rim = np.exp(-((v - lo) / .012) ** 2) * (.5 + .5 * ray)
        g = np.maximum(g, k * np.clip(veil * .9 + rim * .9 + .4 * np.exp(-((v - lo) / .05) ** 2), 0, 1))
    g = np.hstack([g] * 3)
    g = np.clip(g + .3 * blur(g, 10), 0, 1)[:, n:2 * n] * ss(0, .04, v) * ss(1, .8, v)
    along(g, "aurora", (1024, 512))


def estrella():
    """Destello de estrella: cuatro puntas largas, cuatro cortas y agujas finas."""
    n = 1024
    x, y = grid(n)
    y = y * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x)

    def star(L, p, rot):
        u, v = np.abs(x * math.cos(rot) + y * math.sin(rot)), np.abs(-x * math.sin(rot) + y * math.cos(rot))
        return ss(1.05, .85, (u / L) ** p + (v / L) ** p)
    core = np.maximum(star(.92, .40, 0), .9 * star(.46, .42, math.pi / 4))
    rng = np.random.default_rng(6)
    for _ in range(14):
        th, L = rng.uniform(0, 6.28), rng.uniform(.3, .62)
        s = np.linspace(.08, 1, 10)
        core = np.maximum(core, stroke(np.outer(s * L, [math.cos(th), math.sin(th)]), .004 * (1 - s) + .0006, .8 * np.ones(10), n))
    g = glowing(core, 4, 26, .5, .6) + np.exp(-(r / .12) ** 2)
    save(rgba(small(np.clip(g, 0, 1) * ss(1, .93, r), (512, 512))), "estrella")


def onda():
    """Aro de choque: frente filoso con muescas y estelas cortas hacia adentro."""
    n = 2048
    x, y = grid(n)
    y = y * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x)
    q = np.random.default_rng(17)
    jag = sum(.006 * np.sin(k * a + q.uniform(0, 6.28)) for k in (7, 13, 23, 37))
    R = .88 + jag
    front = np.where(r < R, np.exp(-((R - r) / .022) ** 1.3), np.exp(-((r - R) / .006) ** 2))
    thin = .6 * np.exp(-((r - .72 - jag * 2) / .004) ** 2) * ss(-.3, .4, np.sin(3 * a + 1) + .4 * np.sin(5 * a))
    streak = np.zeros((n, n))
    for _ in range(90):
        th, r0, L = q.uniform(0, 6.28), q.uniform(.50, .74), q.uniform(.08, .22)
        s = np.linspace(0, 1, 6)
        streak = np.maximum(streak, stroke(np.outer(r0 + L * s, [math.cos(th), math.sin(th)]), .0035 * s + .0004, .8 * s, n))
    haze = .26 * np.exp(-np.clip(R - r, 0, 9) / .14) * (r < R)
    save(rgba(small(np.clip(glowing(np.maximum(np.maximum(front, thin), streak), 4, 18, .35, .35) + haze, 0, 1) * ss(1, .95, r), (1024, 1024))), "onda")


def fisura():
    """Grietas de luz que salen del centro, con ramas, para el piso."""
    n = 2048
    q = np.random.default_rng(91)
    core = np.zeros((n, n))

    def crack(p, th, L, w, depth):
        nonlocal core
        k = 14
        pts = [np.array(p)]
        for _ in range(k):
            th += q.normal(0, .17)
            pts.append(pts[-1] + L / k * np.array([math.cos(th), math.sin(th)]))
        pts = np.array(pts)
        s = np.linspace(0, 1, k + 1)
        core = np.maximum(core, stroke(pts, w * (1 - s) ** .8 + .0007, 1 - .35 * s, n, soft=2))
        if depth:
            for i in q.choice(np.arange(3, k), 3, replace=False):
                crack(pts[i], th + q.choice([-1, 1]) * q.uniform(.5, 1), L * q.uniform(.25, .45), w * .5, depth - 1)
    for j in range(11):
        crack((0, 0), j / 11 * 6.283 + q.uniform(-.2, .2), q.uniform(.62, .92), .014, 2 if j % 2 else 1)
    x, y = grid(n)
    r = np.hypot(x, y * 2 - 1)
    save(rgba(small(np.clip(glowing(core, 5, 26, .5, .6) + .5 * np.exp(-(r / .16) ** 2), 0, 1) * ss(1, .9, r), (1024, 1024))), "fisura")


def ala():
    """Ala de plumas de luz: nace abajo a la izquierda y se abre hacia arriba a la derecha."""
    n = 1024
    core, body = np.zeros((n, n)), np.zeros((n, n))
    bone, _ = curve([(-.80, -.55), (-.62, .10), (-.35, .62), (.25, .80)], 60)
    for row, (cnt, L0, w0) in enumerate(((11, 1.08, .060), (9, .62, .050), (8, .34, .042))):
        for j in range(cnt):
            t = j / (cnt - 1)
            p0 = bone[int(8 + t * 51)]
            th = math.radians(-58 + 84 * t ** 1.1)  # las de abajo cuelgan, las de la punta se abren
            L = L0 * (.50 + .50 * math.sin(math.pi * (.25 + .6 * t)))
            d = np.array([math.cos(th), math.sin(th)])
            q = np.array([-d[1], d[0]])
            s = np.linspace(0, 1, 26)
            bend = -.16 * L * s ** 2
            mid = p0 + np.outer(s * L, d) + np.outer(bend, q)
            prof = np.sin(math.pi * (.12 + .88 * s) ** .9) ** .6
            fade = .85 - .15 * row
            body = np.maximum(body, stroke(mid, w0 * prof + .001, .26 * np.ones(26) * (1 - .5 * s), n, soft=3))
            for e in (1, -1):
                core = np.maximum(core, stroke(mid + np.outer(e * w0 * prof, q), .0045 * np.ones(26), fade * (1 - .35 * s), n))
            core = np.maximum(core, stroke(mid, .0028 * (1 - s) + .0006, .7 * fade * np.ones(26), n))
    s = np.linspace(0, 1, 60)
    core = np.maximum(core, stroke(bone, .020 * (1 - .6 * s), np.ones(60), n))
    x, y = grid(n)
    lim = ss(1, .92, np.maximum(np.abs(x), np.abs(y * 2 - 1)))
    save(rgba(small(np.clip(body + glowing(core, 3, 16, .4, .4), 0, 1) * lim, (512, 512))), "ala")
    save(Image.open(os.path.join(OUT, "ala.png")).transpose(Image.FLIP_LEFT_RIGHT), "ala_espejo")


def petalo(i):
    r = np.random.default_rng(1200 + i)
    a, sq = r.uniform(0, 6.28), r.uniform(.45, 1)
    x, y = X * 1.25, (Y * 2 - 1) * 1.25
    u, v = x * math.cos(a) + y * math.sin(a), (-x * math.sin(a) + y * math.cos(a)) / sq
    v = v - .15 * r.uniform(-1, 1) * u * u
    t = np.clip((u + .75) / 1.5, 0, 1)
    prof = .46 * np.sin(math.pi * t ** 1.35) ** .75
    cut = ss(0, .05, np.abs(v) * .9 - (u - .56))  # muesca de la punta
    ins = ss(prof, prof - .03, np.abs(v)) * cut * (prof > .02)
    edge = np.clip(ins - blur(ins, 5), 0, 1) * 1.6
    vein = np.exp(-(np.sin((np.arctan2(v, u + .9)) * 14) / .25) ** 2) * ins * .16
    return np.clip(ins * (.42 + .25 * t) + edge + vein + .25 * blur(ins, 14), 0, 1)


SHEETS = dict(llama=llama, zarza=zarza, sombra=sombra, voluta=voluta, rayo=rayo, esquirla=esquirla, cristal=cristal, pluma=pluma, golpe=golpe, petalo=petalo)
SINGLES = dict(trazo=trazo, anillo=anillo, hebras=hebras, nebula=nebula, halo=halo, lazo=lazo, escama=escama, cabeza=cabeza, garra=garra,
               copo=copo, aurora=aurora, estrella=estrella, onda=onda, fisura=fisura, ala=ala, latigos=latigos)
if __name__ == "__main__":
    for nm in sys.argv[1:] or [*SHEETS, *SINGLES]:
        if nm in SHEETS:
            sheet(SHEETS[nm], nm)
        else:
            SINGLES[nm]()
