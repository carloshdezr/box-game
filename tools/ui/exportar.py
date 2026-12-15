"""Exporta las piezas de docs/maquetas-ui/piezas.html a PNG.

Uso: python tools/ui/exportar.py  y abrir http://127.0.0.1:8932/piezas.html
Guarda en docs/referencias/arte/ui/ las piezas sueltas (piezas/), las 3 hojas y mapa.json.
Con «lua» como argumento escribe los recortes en Config/UISprites.lua.
"""
import json, os, re, sys
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "docs", "referencias", "arte", "ui")


class H(SimpleHTTPRequestHandler):
    def do_POST(self):
        name = self.path.removeprefix("/guardar/")
        if not re.fullmatch(r"(piezas/)?\w+\.(png|json)", name):
            return self.send_error(400)
        data = self.rfile.read(int(self.headers["Content-Length"]))
        path = os.path.join(OUT, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(data)
        self.send_response(204)
        self.end_headers()

    def translate_path(self, path):
        if path.startswith("/ui/"):
            return os.path.join(OUT, os.path.basename(path))
        return super().translate_path(path)


def lua():
    with open(os.path.join(OUT, "mapa.json"), encoding="utf-8") as f:
        m = json.load(f)
    lines = ["-- Recortes de las hojas de piezas de la interfaz. Lo escribe tools/ui/exportar.py lua: no editar a mano.",
             "-- nombre = { hoja, x, y, ancho, alto, tipo } (px de la hoja; 2 px = 1 px de maqueta).", "return {"]
    for sheet, items in m.items():
        for n, (x, y, w, h, t) in items.items():
            lines.append(f'\t{n} = {{ "{sheet}", {x}, {y}, {w}, {h}, "{t}" }},')
    with open(os.path.join(ROOT, "src", "ReplicatedStorage", "Config", "UISprites.lua"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines + ["}", ""]))


if sys.argv[1:] == ["lua"]:
    lua()
else:
    ThreadingHTTPServer(("127.0.0.1", 8932), partial(H, directory=os.path.join(ROOT, "docs", "maquetas-ui"))).serve_forever()
