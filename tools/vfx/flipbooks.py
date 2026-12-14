"""Efectos de anime de combate dibujados por código (2026-12-14).

Genera hojas flipbook 4x4 (1024x1024, 16 cuadros de 256 px) en blanco con contorno oscuro y fondo
transparente. En Roblox se usan con ParticleEmitter.FlipbookLayout = Grid4x4 y FlipbookMode = OneShot;
el blanco toma el color del emisor (color del guante o del golpe) y el contorno se queda oscuro.

  python tools/vfx/flipbooks.py            -> docs/referencias/arte/vfx/*.png y una hoja de contacto

Cada cuadro se dibuja a 4x y se reduce (bordes nítidos sin dientes). Sin IA: solo geometría.
"""
import math
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

CELL = 256
SS = 4  # supersampling
GRID = 4
FRAMES = GRID * GRID
INK = (22, 18, 30)  # contorno: casi negro, un poco morado (no se tiñe)
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "referencias", "arte", "vfx")


def ease_out(t, p=3.0):
    return 1 - (1 - t) ** p


def ease_in(t, p=2.0):
    return t ** p


def finish(mask, outline_px):
    """mask (L, a escala SS) -> cuadro RGBA 256 con relleno blanco y contorno de tinta."""
    if outline_px > 0:
        k = int(outline_px * SS) * 2 + 1
        grown = mask.filter(ImageFilter.MaxFilter(k))
    else:
        grown = mask
    big = Image.new("RGBA", mask.size, INK + (0,))
    big.putalpha(grown)
    white = Image.new("RGBA", mask.size, (255, 255, 255, 255))
    big.paste(white, (0, 0), mask)
    return big.resize((CELL, CELL), Image.LANCZOS)


def canvas():
    img = Image.new("L", (CELL * SS, CELL * SS), 0)
    return img, ImageDraw.Draw(img)


def P(x, y):
    """coordenadas normalizadas (-1..1, centro 0) -> píxeles a escala SS."""
    h = CELL * SS / 2
    return (h + x * h, h - y * h)


def polar(r, a):
    return (r * math.cos(a), r * math.sin(a))


# ---------------------------------------------------------------- 1. impacto con rayos radiales
def impacto(i, rng_seed=7):
    rng = random.Random(rng_seed)
    t = i / (FRAMES - 1)
    img, d = canvas()
    n = 11
    rays = [(2 * math.pi * k / n + rng.uniform(-0.12, 0.12), rng.uniform(0.62, 1.0), rng.uniform(0.7, 1.3)) for k in range(n)]
    grow = ease_out(min(1, t / 0.22))  # 0-3: salen
    hollow = ease_in(max(0, (t - 0.12) / 0.88), 1.6)  # el centro se vacía hacia afuera
    for a, length, width in rays:
        tip = 0.18 + 0.78 * length * grow
        base = 0.10 + hollow * (tip - 0.04)
        if tip - base < 0.02:
            continue
        half = 0.21 * width * (1 - 0.75 * hollow) * (0.55 if length < 0.8 else 1)
        pts = [P(*polar(base, a - half)), P(*polar(tip, a)), P(*polar(base, a + half))]
        d.polygon(pts, fill=255)
    if t < 0.2:  # destello central en los primeros cuadros
        r = 0.34 * (1 - t / 0.2) + 0.08
        d.ellipse([P(-r, r), P(r, -r)], fill=255)
    return finish(img, 3.2 * (1 - 0.5 * t))


# ---------------------------------------------------------------- 2. onda de choque en anillo
def onda(i):
    t = i / (FRAMES - 1)
    img, d = canvas()
    r = 0.14 + 0.80 * ease_out(t, 2.6)
    th = 0.16 * (1 - t) ** 1.4 + 0.012
    d.ellipse([P(-r, r), P(r, -r)], fill=255)
    ri = max(0.0, r - th)
    d.ellipse([P(-ri, ri), P(ri, -ri)], fill=0)
    if t > 0.45:  # se rompe en segmentos al final
        gaps = 10
        cut = (t - 0.45) / 0.55
        for k in range(gaps):
            a0 = 2 * math.pi * k / gaps + 0.3
            span = 0.62 * cut * (2 * math.pi / gaps)
            pts = [P(0, 0)] + [P(*polar(1.2, a0 + span * s / 6)) for s in range(7)]
            d.polygon(pts, fill=0)
    # segundo anillo fino y retrasado
    t2 = (t - 0.18) / 0.82
    if 0 < t2 < 0.85:
        r2 = 0.10 + 0.62 * ease_out(t2, 2.2)
        th2 = 0.05 * (1 - t2) + 0.008
        ring = Image.new("L", img.size, 0)
        dd = ImageDraw.Draw(ring)
        dd.ellipse([P(-r2, r2), P(r2, -r2)], fill=255)
        dd.ellipse([P(-(r2 - th2), r2 - th2), P(r2 - th2, -(r2 - th2))], fill=0)
        img = ImageChops.lighter(img, ring)
    return finish(img, 2.6 * (1 - 0.6 * t))


# ---------------------------------------------------------------- 3. corte de aire (smear) al lanzar el golpe
def smear(i):
    """Estela curva: la cabeza (el puño) a la derecha; la cola se come de atrás hacia adelante."""
    t = i / (FRAMES - 1)
    img, d = canvas()
    reach = ease_out(min(1, t / 0.25))  # 0-4: se estira
    eat = ease_in(max(0, (t - 0.18) / 0.82), 1.3)  # la cola desaparece
    head = 0.78
    tail = head - 1.65 * reach
    start = tail + (head - tail) * eat
    if head - start < 0.03:
        return finish(img, 0)

    def band(offset, width, bow, frac_len):
        st = head - (head - start) * frac_len
        n = 40
        top, bot = [], []
        for s in range(n + 1):
            u = s / n
            x = st + (head - st) * u
            # grosor: cero en la cola, máximo cerca de la cabeza, redondo al frente
            w = width * (u ** 0.8) * (1 - (max(0, u - 0.9) / 0.1) ** 2) ** 0.5
            y = offset + bow * (x - head) ** 2  # curva suave
            top.append(P(x, y + w))
            bot.append(P(x, y - w))
        d.polygon(top + bot[::-1], fill=255)

    band(0.0, 0.17, -0.22, 1.0)
    band(0.27, 0.045, -0.30, 0.72)
    band(-0.25, 0.04, -0.14, 0.62)
    band(0.43, 0.022, -0.36, 0.45)
    return finish(img, 2.4)


# ---------------------------------------------------------------- 4. chispas
def chispas(i, seed=21):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    img, d = canvas()
    for k in range(11):
        a = 2 * math.pi * k / 11 + rng.uniform(-0.25, 0.25)
        speed = rng.uniform(0.55, 1.0)
        life = rng.uniform(0.65, 1.0)
        u = t / life
        if u >= 1:
            continue
        dist = 0.12 + 0.78 * speed * ease_out(u, 2.2)
        ln = (0.42 * speed) * (1 - u) ** 0.7 + 0.02
        wd = 0.06 * (1 - u) + 0.01
        c = polar(dist, a)
        back = polar(dist - ln, a)
        side = (-math.sin(a) * wd, math.cos(a) * wd)
        mid = ((c[0] + back[0]) / 2, (c[1] + back[1]) / 2)
        pts = [P(*c), P(mid[0] + side[0], mid[1] + side[1]), P(*back), P(mid[0] - side[0], mid[1] - side[1])]
        d.polygon(pts, fill=255)
    for k in range(6):  # puntitos
        a = rng.uniform(0, 2 * math.pi)
        u = t / rng.uniform(0.5, 0.9)
        if u >= 1:
            continue
        dist = 0.2 + rng.uniform(0.4, 0.75) * ease_out(u)
        r = 0.035 * (1 - u) + 0.006
        x, y = polar(dist, a)
        d.ellipse([P(x - r, y + r), P(x + r, y - r)], fill=255)
    return finish(img, 2.2)


# ---------------------------------------------------------------- 5. destello de KO
def ko(i, seed=3):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    img, d = canvas()
    spin = 0.35 * t
    pop = ease_out(min(1, t / 0.15))
    fade = ease_in(max(0, (t - 0.35) / 0.65), 1.4)
    # estrella de 4 puntas («kira») grande + 4 puntas cortas en diagonal
    for k, (L, W) in enumerate([(0.96, 0.15), (0.52, 0.10)]):
        L = L * pop * (1 - 0.85 * fade)
        W = W * (1 - 0.8 * fade)
        if L < 0.03:
            continue
        for q in range(4):
            a = spin + q * math.pi / 2 + (math.pi / 4 if k else 0)
            pts = [P(*polar(L, a)), P(*polar(W, a + math.pi / 2)), P(0, 0), P(*polar(W, a - math.pi / 2))]
            d.polygon(pts, fill=255)
    if t < 0.25:
        r = 0.30 * pop * (1 - t / 0.25) + 0.05
        d.ellipse([P(-r, r), P(r, -r)], fill=255)
    # corona de rayos finos que se aleja
    if t > 0.08:
        u = (t - 0.08) / 0.92
        for k in range(22):
            a = 2 * math.pi * k / 22 + rng.uniform(-0.06, 0.06)
            r0 = 0.32 + 0.6 * ease_out(u, 2)
            r1 = r0 + (0.22 * rng.uniform(0.6, 1.2)) * (1 - u)
            w = 0.022 * (1 - u) + 0.004
            if r1 - r0 < 0.01:
                continue
            pts = [P(*polar(r0, a - w)), P(*polar(r1, a)), P(*polar(r0, a + w))]
            d.polygon(pts, fill=255)
    # anillo
    rr = 0.2 + 0.75 * ease_out(t, 2.4)
    th = 0.07 * (1 - t) + 0.006
    ring = Image.new("L", img.size, 0)
    dd = ImageDraw.Draw(ring)
    dd.ellipse([P(-rr, rr), P(rr, -rr)], fill=255)
    dd.ellipse([P(-(rr - th), rr - th), P(rr - th, -(rr - th))], fill=0)
    img = ImageChops.lighter(img, ring)
    return finish(img, 3.0 * (1 - 0.5 * t))


SHEETS = {"impacto": impacto, "onda": onda, "smear": smear, "chispas": chispas, "ko": ko}


def build(name, fn):
    sheet = Image.new("RGBA", (CELL * GRID, CELL * GRID), (0, 0, 0, 0))
    for i in range(FRAMES):
        sheet.paste(fn(i), ((i % GRID) * CELL, (i // GRID) * CELL))
    return sheet


def main():
    os.makedirs(OUT, exist_ok=True)
    only = sys.argv[1:] or list(SHEETS)
    sheets = {}
    for name in only:
        s = build(name, SHEETS[name])
        s.save(os.path.join(OUT, f"vfx_{name}.png"), optimize=True)
        sheets[name] = s
        print("ok", name)
    # hoja de contacto sobre gris y teñida, para revisar
    tints = [(255, 255, 255), (255, 170, 60), (90, 200, 255), (255, 90, 120), (190, 120, 255)]
    rows = []
    for j, (name, s) in enumerate(sheets.items()):
        row = Image.new("RGB", (CELL * 8 // 2, CELL // 2), (70, 72, 78))
        small = s.resize((512, 512), Image.LANCZOS)
        tint = tints[j % len(tints)]
        for f in range(8):
            fr = small.crop(((f * 2 % 4) * 128, (f * 2 // 4) * 128, (f * 2 % 4) * 128 + 128, (f * 2 // 4) * 128 + 128))
            r, g, b, a = fr.split()
            fr = Image.merge("RGBA", (r.point(lambda v, c=tint[0]: v * c // 255), g.point(lambda v, c=tint[1]: v * c // 255),
                                      b.point(lambda v, c=tint[2]: v * c // 255), a))
            row.paste(fr, (f * 128, 0), fr)
        rows.append(row)
    if rows:
        contact = Image.new("RGB", (1024, 128 * len(rows)), (70, 72, 78))
        for j, r in enumerate(rows):
            contact.paste(r, (0, j * 128))
        contact.save(os.path.join(OUT, "contacto.png"))


if __name__ == "__main__":
    main()
