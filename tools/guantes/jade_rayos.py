# Rayos verdes con brillo alrededor del ícono del guante jade_t1 (2026-12-19): unos detrás del guante y dos delante,
# para que sea el guante más llamativo. Dibujado por código, sin IA.
#   python tools/guantes/jade_rayos.py entrada.png salida.png
import random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops

def bolt(draw, a, b, rnd, width, depth=0):
    pts = [a]
    n = 7
    for i in range(1, n):
        t = i / n
        x = a[0] + (b[0] - a[0]) * t + rnd.uniform(-22, 22)
        y = a[1] + (b[1] - a[1]) * t + rnd.uniform(-22, 22)
        pts.append((x, y))
        if depth == 0 and rnd.random() < 0.3:  # ramitas
            end = (x + rnd.uniform(-70, 70), y + rnd.uniform(-70, 70))
            bolt(draw, (x, y), end, rnd, max(1, width // 2), 1)
    pts.append(b)
    draw.line(pts, fill=255, width=width, joint="curve")

def layer(size, bolts, seed):
    rnd = random.Random(seed)
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    for a, b, w in bolts: bolt(d, a, b, rnd, w)
    return mask

def glow(mask, color, size):
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    for radius, alpha in ((18, 0.55), (7, 0.9)):
        g = mask.filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, int(v * alpha * 2.2)))
        out = Image.alpha_composite(out, Image.merge("RGBA", (*[Image.new("L", size, c) for c in color], g)))
    core = mask.filter(ImageFilter.GaussianBlur(1))
    return Image.alpha_composite(out, Image.merge("RGBA", (*[Image.new("L", size, c) for c in (225, 255, 235)], core)))

src = Image.open(sys.argv[1]).convert("RGBA")
S = src.size
k = S[0] / 512
sc = lambda p: (p[0] * k, p[1] * k)
back = [((40, 60), (200, 210), 5), ((480, 40), (330, 190), 5), ((30, 330), (150, 260), 4), ((490, 300), (420, 220), 4), ((250, 10), (270, 140), 4)]
front = [((60, 470), (190, 380), 4), ((470, 470), (360, 400), 4)]
back = [(sc(a), sc(b), max(2, int(w * k))) for a, b, w in back]
front = [(sc(a), sc(b), max(2, int(w * k))) for a, b, w in front]
green = (60, 255, 130)
out = glow(layer(S, back, 3), green, S)
# Halo verde suave detrás del guante.
halo = src.split()[3].filter(ImageFilter.GaussianBlur(28 * k)).point(lambda v: int(v * 0.7))
out = Image.alpha_composite(out, Image.merge("RGBA", (*[Image.new("L", S, c) for c in green], halo)))
out = Image.alpha_composite(out, src)
out = Image.alpha_composite(out, glow(layer(S, front, 9), green, S))
out.save(sys.argv[2])
print("listo")
