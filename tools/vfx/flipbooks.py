"""Efectos de anime de pelea dibujados por código (v2, 2026-12-14). Sin IA: solo geometría con Pillow.

Estilo: bordes duros, formas delgadas y puntiagudas, gris y blanco con contorno oscuro fino, pocos cuadros.
Hojas flipbook 4x4 (1024x1024, 16 cuadros de 256 px) con fondo transparente, para ParticleEmitter con
FlipbookLayout = Grid4x4 y FlipbookMode = OneShot. El emisor tiñe multiplicando: el blanco toma el color y el
negro se queda negro.

Hojas de una capa (gris/blanco, se usan casi sin teñir):
  lineas   líneas de aire afiladas en la dirección del golpe (+X = hacia adelante)
  impacto  destello de estrella con puntas muy afiladas y rayos radiales delgados
  onda     onda de choque delgada con borde nítido que se rompe en arcos
  chispas  agujas finas que salen disparadas
  polvo    nubes de polvo angulosas (dos tonos de gris) que se levantan y se deshacen
  grietas  grietas en la lona (se dibuja acostada sobre el piso)
Hojas de dos capas (se emiten juntas, alineadas): *_borde se tiñe del color del guante y lleva el contorno
oscuro; *_cuerpo va encima, en blanco/gris, y deja ver solo la orilla de color.
  aura     lengua de energía con picos que sube como llama
  rayo     chispa eléctrica quebrada con ramas
  destello estrella de 4 puntas muy afilada

v3 (2026-12-14, técnicas de anime de pelea):
  estallido  destello de impacto: núcleo cegador muy breve y rayos larguísimos y muy delgados en todas direcciones
  aura3      (tres tonos) llamas altas y puntiagudas: orilla de color con contorno oscuro (_borde), banda media
             blanca semitransparente que deja ver el fondo y núcleo blanco opaco (_cuerpo)
  aguja      (imagen suelta, no hoja) aguja blanca con contorno negro: líneas de velocidad en pantalla
  estela     (imagen suelta) franjas duras para la estela del brazo (Trail)

  python tools/vfx/flipbooks.py [nombres...]   -> docs/referencias/arte/vfx/vfx_<nombre>.png y contacto.png
"""
import math
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

CELL = 256
SS = 4  # supersampling: se dibuja a 1024 por cuadro y se reduce (bordes nítidos sin dientes)
GRID = 4
FRAMES = GRID * GRID
INK = (28, 26, 34)
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "referencias", "arte", "vfx")
BIG = CELL * SS


def ease_out(t, p=3.0):
    return 1 - (1 - max(0.0, min(1.0, t))) ** p


def ease_in(t, p=2.0):
    return max(0.0, min(1.0, t)) ** p


def P(x, y):
    h = BIG / 2
    return (h + x * h, h - y * h)


def polar(r, a):
    return (r * math.cos(a), r * math.sin(a))


def layer():
    img = Image.new("L", (BIG, BIG), 0)
    return img, ImageDraw.Draw(img)


def grow(mask, px):
    k = int(px * SS) * 2 + 1
    return mask.filter(ImageFilter.MaxFilter(k)) if k > 1 else mask


def shrink(mask, px):
    k = int(px * SS) * 2 + 1
    return mask.filter(ImageFilter.MinFilter(k)) if k > 1 else mask


def compose(fills, outline_px=1.6, alpha=1.0):
    """fills: lista de (máscara L, gris 0-255) de abajo hacia arriba. Devuelve cuadro RGBA 256."""
    union = Image.new("L", (BIG, BIG), 0)
    for m, _ in fills:
        union = ImageChops.lighter(union, m)
    edge = grow(union, outline_px) if outline_px > 0 else union
    out = Image.new("RGBA", (BIG, BIG), INK + (0,))
    out.putalpha(edge)
    for m, g in fills:
        out.paste(Image.new("RGBA", (BIG, BIG), (g, g, g, 255)), (0, 0), m)
    if alpha < 1:
        a = out.getchannel("A").point(lambda v: int(v * alpha))
        out.putalpha(a)
    return out.resize((CELL, CELL), Image.LANCZOS)


def needle(d, x, y, ang, length, width, back=0.25):
    """Aguja de dos puntas: punta larga adelante (ang), corta atrás."""
    fx, fy = x + math.cos(ang) * length * (1 - back), y + math.sin(ang) * length * (1 - back)
    bx, by = x - math.cos(ang) * length * back, y - math.sin(ang) * length * back
    sx, sy = -math.sin(ang) * width, math.cos(ang) * width
    d.polygon([P(fx, fy), P(x + sx, y + sy), P(bx, by), P(x - sx, y - sy)], fill=255)


def star(d, x, y, n, ro, ri, rot):
    pts = []
    for k in range(n * 2):
        r = ro[k // 2 % len(ro)] if k % 2 == 0 else ri
        a = rot + k * math.pi / n
        pts.append(P(x + r * math.cos(a), y + r * math.sin(a)))
    d.polygon(pts, fill=255)


# ---------------------------------------------------------------- una capa
def lineas(i, seed=5):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    white, dw = layer()
    gray, dg = layer()
    head = 0.92
    for k in range(7):
        y = rng.uniform(-0.32, 0.32)
        L = rng.uniform(0.9, 1.75)
        w = rng.uniform(0.010, 0.026)
        delay = rng.uniform(0, 0.12)
        u = (t - delay) / (1 - delay)
        if u <= 0:
            continue
        out = ease_out(min(1, u / 0.22), 2.5)  # se estira de golpe
        eat = ease_in(max(0, (u - 0.2) / 0.8), 1.2)  # la cola se come hacia la punta
        tail = head - L * out
        start = tail + (head - tail) * eat
        if head - start < 0.02:
            continue
        x0, x1 = start, head - 0.06 * rng.random()
        mid = x0 + (x1 - x0) * 0.78
        ww = w * (1 - 0.6 * eat)
        d = dw if k % 3 else dg
        d.polygon([P(x0, y), P(mid, y + ww), P(x1, y), P(mid, y - ww)], fill=255)
    return compose([(gray, 170), (white, 255)], 1.2)


def impacto(i, seed=11):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    core, dc = layer()
    rays, dr = layer()
    gr, dgr = layer()
    # estrella: 8 puntas muy afiladas, grande en 0-3 y se encoge rápido
    s = ease_out(min(1, t / 0.12)) * (1 - ease_in(max(0, (t - 0.12) / 0.45), 1.3))
    if s > 0.02:
        ro = [0.62 * s, 0.34 * s]
        star(dc, 0, 0, 8, ro, 0.06 * s, rng.uniform(0, 1))
    # rayos delgados que salen y se adelgazan
    for k in range(18):
        a = 2 * math.pi * k / 18 + rng.uniform(-0.1, 0.1)
        r0 = 0.18 + 0.7 * ease_out(t, 2.2)
        L = (0.28 + 0.2 * rng.random()) * (1 - t) ** 0.8
        w = (0.018 + 0.012 * rng.random()) * (1 - t)
        if L < 0.02 or w < 0.002:
            continue
        cx, cy = polar(r0 + L * 0.5, a)
        needle(dgr if k % 4 == 0 else dr, cx, cy, a, L, w, 0.5)
    return compose([(gr, 160), (rays, 245), (core, 255)], 1.4)


def onda(i):
    t = i / (FRAMES - 1)
    outer, do = layer()
    inner, di = layer()
    r = 0.14 + 0.82 * ease_out(t, 3.2)
    th = 0.05 * (1 - t) ** 1.2 + 0.006
    do.ellipse([P(-r, r), P(r, -r)], fill=255)
    do.ellipse([P(-(r - th), r - th), P(r - th, -(r - th))], fill=0)
    r2 = r - th - 0.025
    th2 = th * 0.45
    if r2 > 0.05:
        di.ellipse([P(-r2, r2), P(r2, -r2)], fill=255)
        di.ellipse([P(-(r2 - th2), r2 - th2), P(r2 - th2, -(r2 - th2))], fill=0)
    if t > 0.35:  # se rompe en arcos con cortes en punta
        cut = (t - 0.35) / 0.65
        for m in (outer, inner):
            dd = ImageDraw.Draw(m)
            for k in range(9):
                a0 = 2 * math.pi * k / 9 + 0.2
                span = 0.7 * cut * (2 * math.pi / 9)
                dd.polygon([P(0, 0), P(*polar(1.3, a0)), P(*polar(1.3, a0 + span))], fill=0)
    return compose([(inner, 165), (outer, 255)], 1.3)


def chispas(i, seed=23):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    w_, dw = layer()
    g_, dg = layer()
    for k in range(14):
        a = 2 * math.pi * k / 14 + rng.uniform(-0.2, 0.2)
        life = rng.uniform(0.55, 1.0)
        u = t / life
        if u >= 1:
            continue
        dist = 0.1 + 0.8 * rng.uniform(0.6, 1.0) * ease_out(u, 2.4)
        L = 0.34 * rng.uniform(0.6, 1.0) * (1 - u) ** 0.6 + 0.03
        w = 0.016 * (1 - u) + 0.004
        cx, cy = polar(dist - L * 0.3, a)
        needle(dg if k % 3 == 0 else dw, cx, cy, a, L, w, 0.3)
    return compose([(g_, 160), (w_, 255)], 1.1)


def blob(d, cx, cy, r, seed, verts=15):
    """Nube angulosa: polígono irregular de lóbulos con puntas (no círculos)."""
    rng = random.Random(seed)
    pts = []
    for k in range(verts):
        a = 2 * math.pi * k / verts + rng.uniform(-0.15, 0.15)
        rr = r * (rng.uniform(0.9, 1.0) if k % 2 == 0 else rng.uniform(0.74, 0.82))
        pts.append(P(cx + rr * math.cos(a), cy + rr * math.sin(a) * 0.8))
    d.polygon(pts, fill=255)


def polvo(i, seed=31):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    light, dl = layer()
    shade, ds = layer()
    for k in range(10):
        side = -1 if k % 2 else 1
        x0 = side * rng.uniform(0.0, 0.25)
        spread = side * rng.uniform(0.25, 0.6)
        u = ease_out(t, 2.2)
        x = x0 + spread * u
        y = -0.55 + rng.uniform(0.0, 0.25) + 0.35 * u * rng.uniform(0.5, 1)
        r = (0.13 + 0.1 * rng.random()) * (0.5 + 0.8 * ease_out(t / 0.4)) * (1 - ease_in(max(0, (t - 0.55) / 0.45), 1.5))
        if r < 0.015:
            continue
        sd = seed * 100 + k * 7 + i // 3  # la silueta cambia cada 3 cuadros (se «hierve» como en anime)
        blob(ds, x, y, r, sd)
        blob(dl, x - r * 0.12, y + r * 0.18, r * 0.72, sd + 1)
    return compose([(shade, 150), (light, 214)], 1.2)


def grietas(i, seed=41):
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    m, d = layer()
    reach = ease_out(min(1, t / 0.18), 2)
    for k in range(7):
        a = 2 * math.pi * k / 7 + rng.uniform(-0.3, 0.3)
        r, x, y = 0.0, 0.0, 0.0
        total = rng.uniform(0.5, 0.9) * reach
        w = 0.022
        while r < total:
            step = rng.uniform(0.06, 0.12)
            a2 = a + rng.uniform(-0.45, 0.45)
            nx, ny = x + math.cos(a2) * step, y + math.sin(a2) * step
            d.line([P(x, y), P(nx, ny)], fill=255, width=max(1, int(w * BIG / 2)))
            if rng.random() < 0.25:  # rama corta
                b = a2 + rng.choice([-1, 1]) * rng.uniform(0.6, 1.0)
                d.line([P(nx, ny), P(nx + math.cos(b) * step * 0.8, ny + math.sin(b) * step * 0.8)], fill=255, width=max(1, int(w * 0.6 * BIG / 2)))
            x, y, r = nx, ny, r + step
            w *= 0.82
    alpha = 1 - ease_in(max(0, (t - 0.5) / 0.5), 1.2)
    out = Image.new("RGBA", (BIG, BIG), (34, 30, 30, 0))
    out.putalpha(m.point(lambda v: int(v * 0.9 * alpha)))
    return out.resize((CELL, CELL), Image.LANCZOS)


# ---------------------------------------------------------------- dos capas
def two_layer(shape_fn, rim_px, body_gray=255, shade_gray=215, outline_px=1.6):
    """shape_fn(i) -> máscara de la forma completa. Devuelve (borde, cuerpo) para el cuadro."""
    def frames(i):
        full = shape_fn(i)
        rim = compose([(full, 255)], outline_px)  # se tiñe; el contorno queda oscuro
        body = shrink(full, rim_px)
        lower = Image.new("L", (BIG, BIG), 0)
        ImageDraw.Draw(lower).rectangle([0, int(BIG * 0.62), BIG, BIG], fill=255)
        shade = ImageChops.multiply(body, lower)
        top = ImageChops.subtract(body, shade)
        bodyimg = Image.new("RGBA", (BIG, BIG), (0, 0, 0, 0))
        bodyimg.paste(Image.new("RGBA", (BIG, BIG), (shade_gray,) * 3 + (255,)), (0, 0), shade)
        bodyimg.paste(Image.new("RGBA", (BIG, BIG), (body_gray,) * 3 + (255,)), (0, 0), top)
        return rim, bodyimg.resize((CELL, CELL), Image.LANCZOS)
    return frames


def aura_shape(i, seed=51):
    """Lengua de energía: base ancha abajo, pico principal y picos laterales que suben; al final la punta se
    separa como esquirla y todo se adelgaza."""
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    m, d = layer()
    rise = ease_out(min(1, t / 0.35), 2)
    thin = ease_in(max(0, (t - 0.35) / 0.65), 1.2)
    base_y = -0.9 + 0.5 * thin
    h = (0.35 + 1.25 * rise) * (1 - 0.35 * thin)
    w = 0.26 * (1 - 0.75 * thin)
    lean = 0.08 * math.sin(i * 0.9)
    tip = (lean, base_y + h)
    # silueta: izquierda sube con 2 picos, punta, derecha baja con 2 picos
    left = [(-w * 0.45, base_y), (-w * 0.9, base_y + h * 0.22), (-w * 1.45, base_y + h * 0.48), (-w * 0.55, base_y + h * 0.42),
            (-w * 0.7, base_y + h * 0.66), (-w * 1.05, base_y + h * 0.84), (-w * 0.25, base_y + h * 0.7)]
    right = [(w * 0.3, base_y + h * 0.76), (w * 0.95, base_y + h * 0.95), (w * 0.62, base_y + h * 0.55),
             (w * 1.35, base_y + h * 0.6), (w * 0.8, base_y + h * 0.3), (w * 1.1, base_y + h * 0.12), (w * 0.45, base_y)]
    jitter = random.Random(seed + i // 2)
    pts = [(x + jitter.uniform(-0.02, 0.02), y) for x, y in left] + [tip] + [(x + jitter.uniform(-0.02, 0.02), y) for x, y in right]
    # base en punta hacia abajo (no redonda)
    pts.append((0, base_y - 0.2 * (1 - thin)))
    d.polygon([P(x, y) for x, y in pts], fill=255)
    if t > 0.45:  # esquirla que se separa de la punta y sube
        u = (t - 0.45) / 0.55
        sy = tip[1] + 0.1 + 0.5 * u
        sw = 0.07 * (1 - u)
        if sw > 0.008:
            d.polygon([P(tip[0], sy + 0.22 * (1 - u)), P(tip[0] + sw, sy), P(tip[0], sy - 0.12 * (1 - u)), P(tip[0] - sw, sy)], fill=255)
    return m


def rayo_shape(i, seed=61):
    rng = random.Random(seed * 100 + i)  # cada cuadro un rayo nuevo (parpadeo)
    t = i / (FRAMES - 1)
    m, d = layer()
    if i in (5, 10, 14):  # cuadros apagados: parpadeo eléctrico
        return m
    width = (0.075 * (1 - t) + 0.03) * BIG / 2

    def bolt(x, y, ang, length, w, depth):
        segs = rng.randint(5, 7)
        pts = [(x, y)]
        for k in range(segs):
            step = length / segs
            a = ang + rng.uniform(-0.7, 0.7)
            x, y = x + math.cos(a) * step, y + math.sin(a) * step
            pts.append((x, y))
        d.line([P(*p) for p in pts], fill=255, width=max(2, int(w)), joint="curve")
        if depth > 0:
            for k in range(1, len(pts) - 1):
                if rng.random() < 0.3:
                    bolt(pts[k][0], pts[k][1], ang + rng.choice([-1, 1]) * rng.uniform(0.5, 1.1), length * 0.4, w * 0.6, depth - 1)

    a0 = rng.uniform(0, 2 * math.pi)
    sx, sy = polar(0.75, a0 + math.pi)
    bolt(sx, sy, a0 + rng.uniform(-0.3, 0.3), 1.5 * (0.7 + 0.3 * (1 - t)), width, 1)
    return m


def destello_shape(i):
    t = i / (FRAMES - 1)
    m, d = layer()
    s = ease_out(min(1, t / 0.15)) * (1 - ease_in(max(0, (t - 0.25) / 0.75), 1.5))
    if s < 0.02:
        return m
    rot = 0.25 * t
    star(d, 0, 0, 4, [0.95 * s, 0.6 * s], 0.07 * s, math.pi / 2 + rot)
    star(d, 0, 0, 4, [0.38 * s], 0.05 * s, math.pi / 4 + rot)
    return m


SINGLE = {"lineas": lineas, "impacto": impacto, "onda": onda, "chispas": chispas, "polvo": polvo, "grietas": grietas}
DOUBLE = {
    "aura": two_layer(aura_shape, 4.5, shade_gray=255),
    "rayo": two_layer(rayo_shape, 2.2, body_gray=255, shade_gray=255),
    "destello": two_layer(destello_shape, 4),
}


# ---------------------------------------------------------------- v3
def estallido(i, seed=71):
    """Núcleo cegador (disco duro + cruz de destello) solo 3-4 cuadros; rayos larguísimos y muy delgados que se
    disparan hacia afuera y se adelgazan."""
    rng = random.Random(seed)
    t = i / (FRAMES - 1)
    core, dc = layer()
    rays, dr = layer()
    gr, dg = layer()
    c = 1 - ease_in(min(1, t / 0.22), 0.8)  # núcleo: entero en el cuadro 0, desaparece hacia el cuadro 3-4
    if c > 0.03:
        r = 0.2 * c + 0.02
        dc.ellipse([P(-r, r), P(r, -r)], fill=255)
        star(dc, 0, 0, 4, [0.62 * c, 0.4 * c], 0.035 * c, math.pi / 2)
        star(dc, 0, 0, 4, [0.3 * c], 0.03 * c, math.pi / 4)
    for k in range(40):
        a = 2 * math.pi * k / 40 + rng.uniform(-0.07, 0.07)
        L = rng.uniform(0.35, 0.95)
        life = rng.uniform(0.45, 0.9)
        u = t / life
        if u >= 1:
            continue
        head = 0.12 + (L + 0.05) * ease_out(min(1, u / 0.3), 2.5)  # sale disparado
        tail = 0.06 + head * ease_in(u, 1.1)  # la cola alcanza a la punta
        w = (0.0075 if k % 3 else 0.012) * (1 - u) ** 0.7 + 0.0015
        if head - tail < 0.02:
            continue
        x0, y0 = polar(tail, a)
        x1, y1 = polar(head, a)
        mx, my = polar(tail + (head - tail) * 0.3, a)
        sx, sy = -math.sin(a) * w, math.cos(a) * w
        (dg if k % 5 == 0 else dr).polygon([P(x0, y0), P(mx + sx, my + sy), P(x1, y1), P(mx - sx, my - sy)], fill=255)
    return compose([(gr, 175), (rays, 255), (core, 255)], 1.0)


def aura3_shape(i, seed=81):
    """Llamas altas, delgadas y puntiagudas, separadas entre sí, que suben y parpadean (la silueta cambia cada 2
    cuadros). La central es la más ancha (lleva el núcleo blanco)."""
    t = i / (FRAMES - 1)
    m, d = layer()
    rise = ease_out(min(1, t / 0.3), 2)
    fade = ease_in(max(0, (t - 0.45) / 0.55), 1.3)
    jit = random.Random(seed + i // 2)
    tongues = [(-0.4, 0.5, 0.055), (-0.2, 0.78, 0.075), (0.0, 1.0, 0.14), (0.21, 0.72, 0.08), (0.4, 0.48, 0.055)]
    base = -0.76 + 0.45 * fade
    for x, h, w in tongues:
        hh = (0.2 + 1.36 * h * rise) * (1 - 0.6 * fade)
        ww = w * (1 - 0.6 * fade)
        lean = 0.04 * math.sin(i * 1.3 + x * 9)
        tip = (x + lean + jit.uniform(-0.015, 0.015), base + hh)
        pts = [(x - ww * 0.8, base - 0.06), (x - ww, base + hh * 0.3), (x - ww * 1.35, base + hh * 0.46),
               (x - ww * 0.5, base + hh * 0.6), (x - ww * 0.45, base + hh * 0.82), tip,
               (x + ww * 0.35, base + hh * 0.74), (x + ww * 1.2, base + hh * 0.55), (x + ww * 0.6, base + hh * 0.42),
               (x + ww, base + hh * 0.2), (x + ww * 0.8, base - 0.06)]
        pts = [(px + jit.uniform(-0.01, 0.01), py) for px, py in pts]
        d.polygon([P(px, py) for px, py in pts], fill=255)
        if t > 0.35:  # esquirla que se separa de la punta
            u = (t - 0.35) / 0.65
            sy = tip[1] + 0.08 + 0.4 * u
            sw = 0.04 * (1 - u) * (w / 0.1)
            if sw > 0.006 and sy < 0.9:
                d.polygon([P(tip[0], sy + 0.16 * (1 - u)), P(tip[0] + sw, sy), P(tip[0], sy - 0.07), P(tip[0] - sw, sy)], fill=255)
    # base: una cuña delgada en punta que une las llamas abajo
    d.polygon([P(-0.4, base - 0.04), P(0.4, base - 0.04), P(0.0, base - 0.16 * (1 - fade))], fill=255)
    return m


def three_tone(shape_fn, rim_px, core_px, mid_alpha=0.5, outline_px=1.6):
    """(borde, cuerpo): borde = solo la orilla (se tiñe) con contorno oscuro; cuerpo = banda media blanca
    semitransparente + núcleo blanco opaco. Todo con bordes duros (escalones de transparencia, no degradados)."""
    def frames(i):
        full = shape_fn(i)
        inner = shrink(full, rim_px)
        ring = ImageChops.subtract(full, inner)
        edge = grow(full, outline_px)
        rim = Image.new("RGBA", (BIG, BIG), INK + (0,))
        rim.putalpha(ImageChops.subtract(edge, inner))
        rim.paste(Image.new("RGBA", (BIG, BIG), (255, 255, 255, 255)), (0, 0), ring)
        core = shrink(inner, core_px)
        mid = ImageChops.subtract(inner, core)
        body = Image.new("RGBA", (BIG, BIG), (255, 255, 255, 0))
        body.putalpha(ImageChops.lighter(mid.point(lambda v: int(v * mid_alpha)), core))
        return rim.resize((CELL, CELL), Image.LANCZOS), body.resize((CELL, CELL), Image.LANCZOS)
    return frames


def aguja_img():
    """Aguja horizontal 1024x96: base ancha a la izquierda, punta a la derecha. Blanca con contorno negro."""
    W, H, S = 1024, 96, 4
    m = Image.new("L", (W * S, H * S), 0)
    d = ImageDraw.Draw(m)
    h = H * S / 2
    d.polygon([(0, h - h * 0.62), (W * S * 0.18, h - h * 0.5), (W * S - 2, h), (W * S * 0.18, h + h * 0.5), (0, h + h * 0.62)], fill=255)
    edge = m.filter(ImageFilter.MaxFilter(13))
    img = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    img.putalpha(edge)
    img.paste(Image.new("RGBA", (W * S, H * S), (255, 255, 255, 255)), (0, 0), m)
    return img.resize((W, H), Image.LANCZOS)


def estela_img():
    """Textura de estela 512x256 (el largo de la estela va en X): franjas duras blancas y grises con huecos y
    contorno oscuro; se repite igual a lo largo, así sirve en cualquier sentido."""
    W, H, S = 512, 256, 4
    m_w = Image.new("L", (W * S, H * S), 0)
    m_g = Image.new("L", (W * S, H * S), 0)
    dw, dg = ImageDraw.Draw(m_w), ImageDraw.Draw(m_g)
    bands = [(0.08, 0.16, "g"), (0.22, 0.4, "w"), (0.44, 0.56, "w"), (0.6, 0.78, "w"), (0.84, 0.92, "g")]
    for a, b, kind in bands:
        (dw if kind == "w" else dg).rectangle([0, int(a * H * S), W * S, int(b * H * S)], fill=255)
    union = ImageChops.lighter(m_w, m_g)
    edge = union.filter(ImageFilter.MaxFilter(9))
    img = Image.new("RGBA", (W * S, H * S), INK + (0,))
    img.putalpha(edge)
    img.paste(Image.new("RGBA", (W * S, H * S), (170, 172, 180, 255)), (0, 0), m_g)
    img.paste(Image.new("RGBA", (W * S, H * S), (255, 255, 255, 255)), (0, 0), m_w)
    return img.resize((W, H), Image.LANCZOS)


SINGLE["estallido"] = estallido
DOUBLE["aura3"] = three_tone(aura3_shape, 3.6, 5, 0.5)
IMAGES = {"aguja": aguja_img, "estela": estela_img}


def sheet(frames):
    s = Image.new("RGBA", (CELL * GRID, CELL * GRID), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        s.paste(f, ((i % GRID) * CELL, (i // GRID) * CELL))
    return s


def tint(img, rgb):
    r, g, b, a = img.split()
    return Image.merge("RGBA", (r.point(lambda v: v * rgb[0] // 255), g.point(lambda v: v * rgb[1] // 255), b.point(lambda v: v * rgb[2] // 255), a))


def main():
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or list(SINGLE) + list(DOUBLE)
    previews = []
    for name in [n for n in names if n in IMAGES]:
        IMAGES[name]().save(os.path.join(OUT, f"vfx_{name}.png"), optimize=True)
        print("ok", name)
    names = [n for n in names if n not in IMAGES]
    for name in names:
        if name in SINGLE:
            frames = [SINGLE[name](i) for i in range(FRAMES)]
            sheet(frames).save(os.path.join(OUT, f"vfx_{name}.png"), optimize=True)
            previews.append((name, frames, None))
        else:
            pairs = [DOUBLE[name](i) for i in range(FRAMES)]
            sheet([p[0] for p in pairs]).save(os.path.join(OUT, f"vfx_{name}_borde.png"), optimize=True)
            sheet([p[1] for p in pairs]).save(os.path.join(OUT, f"vfx_{name}_cuerpo.png"), optimize=True)
            previews.append((name, pairs, (255, 120, 40) if name.startswith("aura") else (120, 170, 255) if name == "rayo" else (255, 205, 80)))
        print("ok", name)
    # hoja de contacto: 8 cuadros por efecto sobre gris medio (las de dos capas, compuestas con color de ejemplo)
    contact = Image.new("RGB", (1024, 128 * len(previews)), (92, 94, 100))
    for j, (name, frames, color) in enumerate(previews):
        for f in range(8):
            fr = frames[f * 2]
            if color:
                comp = tint(fr[0], color)
                comp.alpha_composite(fr[1])
                fr = comp
            fr = fr.resize((128, 128), Image.LANCZOS)
            contact.paste(fr, (f * 128, j * 128), fr)
    if previews:
        contact.save(os.path.join(OUT, "contacto.png" if len(previews) > 3 else "contacto_" + "_".join(n for n, _, _ in previews) + ".png"))


if __name__ == "__main__":
    main()
