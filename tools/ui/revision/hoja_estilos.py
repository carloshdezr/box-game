# Arma docs/propuestas-codex/hoja-estilos.html con recortes de las capturas de cap.sh.
import json, os, sys
from PIL import Image
N = sys.argv[1]; R = sys.argv[2]
caps = os.path.join(N, "p5", "caps"); out = os.path.join(R, "docs", "propuestas-codex", "estilos-1219"); os.makedirs(out, exist_ok=True)
bb = json.load(open(os.path.join(N, "p5", "bbox.json")))
def crop(v, shot, box, name, width):
    im = Image.open(os.path.join(caps, f"{v}_{shot}.jpg")).convert("RGB")
    if box:
        x, y, w, h = box; m = 18
        im = im.crop((max(0, x - m), max(0, y - m), min(im.width, x + w + m), min(im.height, y + h + m)))
    if im.width > width: im = im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)
    p = f"{v}_{name}.jpg"; im.save(os.path.join(out, p), quality=88); return "estilos-1219/" + p
elements = [("Panel de stats", "lobby", bb["stats"], "stats", 520), ("Botones de la derecha", "lobby", bb["botones"], "botones", 360),
            ("Tienda", "tienda", None, "tienda", 900), ("Pase (pestaña Temporada)", "pase", None, "pase", 900), ("Resultado", "resultado", None, "resultado", 900)]
fonts = [("actual", "Actual", "Gotham Black (títulos y números)"),
         ("A", "A · Cómic de pelea", "Títulos <b>Bangers</b> · números <b>Luckiest Guy</b>"),
         ("B", "B · Cartel deportivo", "Títulos <b>Oswald Bold</b> (Roblox no trae Oswald itálica) · números <b>Montserrat Black itálica</b>"),
         ("C", "C · Arena", "Títulos <b>Sarpanch Black</b> (lo más parecido a Russo One en Roblox) · números <b>Titillium Web Black</b>")]
frames = [("actual", "Actual", "Rectángulo redondeado de UIKit"),
          ("placa", "1 · Placa dorada", "2 esquinas cortadas en diagonal, borde dorado doble, degradado azul noche y // doradas arriba a la derecha"),
          ("corte", "2 · Corte de color", "4 esquinas cortadas, borde del color de cada elemento, degradado de ese color y // abajo a la izquierda")]
def table(title, intro, variants):
    h = [f"<h2>{title}</h2><p class=intro>{intro}</p>"]
    for label, shot, box, name, width in elements:
        h.append(f"<h3>{label}</h3><div class=row>")
        for v, vt, vd in variants:
            src = crop(v, shot, box, name, width)
            h.append(f"<figure><img src='{src}' loading=lazy><figcaption><b>{vt}</b><br>{vd}</figcaption></figure>")
        h.append("</div>")
    return "\n".join(h)
html = f"""<!DOCTYPE html><html lang=es><meta charset=utf-8><title>Hoja de estilos · tipografía y recuadros</title>
<style>body{{background:#0d111b;color:#e8ecf4;font:15px/1.45 system-ui,sans-serif;margin:0;padding:28px 34px}}h1{{margin:0 0 4px}}
h2{{margin:38px 0 4px;border-bottom:2px solid #ffcd48;padding-bottom:6px}}h3{{margin:22px 0 8px;color:#ffcd48}}.intro{{color:#aab4c8;max-width:1100px}}
.row{{display:flex;gap:14px;overflow-x:auto;padding-bottom:6px}}figure{{margin:0;flex:0 0 auto;max-width:520px}}figure img{{display:block;max-width:100%;border:1px solid #2a3550;border-radius:6px}}
figcaption{{font-size:13px;color:#c4cddd;margin-top:6px;max-width:460px}}.nota{{background:#18203a;border-left:4px solid #ffcd48;padding:12px 16px;max-width:1100px}}</style>
<h1>Tipografía y recuadros con personalidad</h1>
<p class=nota>Capturas del juego en Studio (PC, 1734×866), con los cambios puestos solo en pantalla: no hay nada aplicado al código.
Colores y distribución no cambian. Elige <b>una combinación de fuentes (A, B o C)</b> y <b>un recuadro (1 o 2)</b>, por ejemplo «B + 1»;
también se pueden mezclar (p. ej. títulos de A con números de C). Los recuadros son imágenes de 9 partes que haría y subiría solo con tu OK; en la versión final las barritas // se acomodan para no tocar ningún texto. En la pantalla de resultado no sale la figura del ganador porque la vista previa la abre a mano.</p>
{table("1. Tipografía", "Fuentes de la biblioteca de Roblox. Títulos y etiquetas cortas con la fuente de títulos; números (monedas, stats, precios, niveles) con la de números. Los textos largos se quedan como están para que se lean.", fonts)}
{table("2. Recuadros", "Mismos elementos con cada estilo de recuadro (con las fuentes de siempre, para comparar solo el marco).", frames)}
</html>"""
open(os.path.join(R, "docs", "propuestas-codex", "hoja-estilos.html"), "w", encoding="utf-8").write(html)
print("ok")
