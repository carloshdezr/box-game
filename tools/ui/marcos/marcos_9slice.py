"""Marcos de 9 partes (2026-12-19) para la hoja de estilos de recuadros. Dibuja con PIL, a 4x y reducido (bordes
suaves), piezas de 96x96 px pensadas para ScaleType.Slice con SliceCenter (30,30,66,66):
  placa_relleno.png  relleno blanco con 2 esquinas cortadas en diagonal (arriba-izq. y abajo-der.); se tiñe con
                     ImageColor3 + UIGradient
  placa_borde.png    borde dorado de 3 px con la misma silueta y una línea fina interior
  corte_relleno.png  relleno blanco con las 4 esquinas cortadas
  corte_borde.png    borde blanco de 3 px con las 4 esquinas cortadas (se tiñe del color del elemento)
Uso: python tools/ui/marcos/marcos_9slice.py <carpeta de salida>
"""
import sys, os
from PIL import Image, ImageDraw

S, K = 96, 4  # tamaño final y sobremuestreo
CUT = 22      # corte diagonal (px finales)
R = 5         # esquinas no cortadas: casi rectas

def silhouette(cuts, inset=0):
    """Polígono (en px finales) con las esquinas indicadas cortadas: cuts = (arriba-izq, arriba-der, abajo-der, abajo-izq)."""
    a, b = inset, S - inset
    c = CUT - inset * 0.41
    pts = []
    tl, tr, br, bl = cuts
    pts += [(a, a + c), (a + c, a)] if tl else [(a, a)]
    pts += [(b - c, a), (b, a + c)] if tr else [(b, a)]
    pts += [(b, b - c), (b - c, b)] if br else [(b, b)]
    pts += [(a + c, b), (a, b - c)] if bl else [(a, b)]
    return [(x * K, y * K) for x, y in pts]

def draw(cuts, fill_color, border=None, width=3, inner=False):
    im = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if border is None:
        d.polygon(silhouette(cuts), fill=fill_color)
    else:
        d.polygon(silhouette(cuts), fill=border)
        d.polygon(silhouette(cuts, width), fill=(0, 0, 0, 0))
        if inner:  # línea fina interior a 6 px, más tenue
            line = Image.new("RGBA", im.size, (0, 0, 0, 0))
            ld = ImageDraw.Draw(line)
            ld.polygon(silhouette(cuts, 6), fill=(border[0], border[1], border[2], 110))
            ld.polygon(silhouette(cuts, 7), fill=(0, 0, 0, 0))
            im = Image.alpha_composite(im, line)
    return im.resize((S, S), Image.LANCZOS)

def main(out):
    os.makedirs(out, exist_ok=True)
    placa = (True, False, True, False)
    corte = (True, True, True, True)
    gold = (255, 205, 72, 255)
    white = (255, 255, 255, 255)
    draw(placa, white).save(os.path.join(out, "placa_relleno.png"))
    draw(placa, None, gold, 3, inner=True).save(os.path.join(out, "placa_borde.png"))
    draw(corte, white).save(os.path.join(out, "corte_relleno.png"))
    draw(corte, None, white, 3).save(os.path.join(out, "corte_borde.png"))
    print("ok", out)

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "docs/referencias/arte/marcos")
