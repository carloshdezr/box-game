# Junta en una hoja las vistas que deja render_guante.py (<salida>_0.png ... _3.png) y las borra.
import sys, os
from PIL import Image
out = sys.argv[1]
tiles = [out.replace(".png", f"_{i}.png") for i in range(4)]
tiles = [t for t in tiles if os.path.exists(t)]
im = Image.new("RGB", (420 * len(tiles), 420))
for i, t in enumerate(tiles): im.paste(Image.open(t).convert("RGB"), (420 * i, 0)); os.remove(t)
im.save(out)
