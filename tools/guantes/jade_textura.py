# Textura «jade» del guante de la Temporada 1 (2026-12-19): sale de la de cristal, pasada a verde jade intenso
# (más oscuro y saturado) con las vetas en esmeralda brillante. La muñeca blanca se queda blanca con la estrella dorada.
#   python tools/guantes/jade_textura.py  → tools/lowpoly/exportar/guantes/jade_color.png y jade_brillo.png
import colorsys, os
from PIL import Image
T = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lowpoly", "exportar", "guantes")
src = Image.open(os.path.join(T, "cristal_color.png")).convert("RGB")
glow = Image.open(os.path.join(T, "cristal_brillo.png")).convert("L").resize(src.size)
out = Image.new("RGB", src.size)
sp, gp, op = src.load(), glow.load(), out.load()
W, H = src.size
for y in range(H):
    for x in range(W):
        r, g, b = (c / 255 for c in sp[x, y])
        h, s, v = colorsys.rgb_to_hsv(r, g, b)
        cuff = (y > H * 0.77 and x < W * 0.8) or (x > W * 0.8 and H * 0.2 < y < H * 0.5)  # muñecas (abajo y el bloque de arriba a la derecha)
        if cuff and s < 0.15:  # muñeca blanca: se queda
            nr, ng, nb = r, g, b
        elif cuff:  # estrella y aro de la muñeca: dorados
            nr, ng, nb = 0.95, 0.74, 0.28
        else:
            # Todo el cuero → jade: verde esmeralda profundo; lo claro del cristal queda jade medio con brillo.
            nv = 0.07 + 0.42 * v ** 2.2
            nr, ng, nb = colorsys.hsv_to_rgb(0.405, 0.88 - 0.25 * v ** 3, nv)
        k = gp[x, y] / 255  # vetas: esmeralda brillante
        if k > 0:
            nr, ng, nb = nr + (0.45 - nr) * k, ng + (1.0 - ng) * k, nb + (0.62 - nb) * k
        op[x, y] = tuple(int(max(0, min(1, c)) * 255) for c in (nr, ng, nb))
out.save(os.path.join(T, "jade_color.png"))
Image.open(os.path.join(T, "cristal_brillo.png")).save(os.path.join(T, "jade_brillo.png"))
print("listo")
