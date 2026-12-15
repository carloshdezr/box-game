"""Energía de fondo de las tarjetas (una por rareza): hebras de ruido deformado que salen de detrás del guante.
Uso: python tools/ui/energia_tarjeta.py <carpeta de salida>. Sin IA: solo numpy y Pillow."""
import sys
import numpy as np
from PIL import Image, ImageFilter

N = 640
COL = {"raro": (31, 134, 255), "epico": (165, 45, 255), "legendario": (255, 150, 18), "mitico": (255, 36, 48)}


def noise(x, y, rng):
    g = rng.random((64, 64)) * 2 * np.pi
    xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - xi, y - yi
    u, v = fx**3 * (fx * (fx * 6 - 15) + 10), fy**3 * (fy * (fy * 6 - 15) + 10)
    dot = lambda i, j: np.cos(g[(yi + j) % 64, (xi + i) % 64]) * (fx - i) + np.sin(g[(yi + j) % 64, (xi + i) % 64]) * (fy - j)
    return (dot(0, 0) * (1 - u) + dot(1, 0) * u) * (1 - v) + (dot(0, 1) * (1 - u) + dot(1, 1) * u) * v


def fbm(x, y, rng, o=4):
    return sum(noise(x * 2**i, y * 2**i, rng) / 2**i for i in range(o))


def card(seed, color):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:N, 0:N] / (N / 2) - 1.0
    r = np.hypot(x, y * 1.05)
    # flujo hacia afuera y hacia arriba: estira el ruido a lo largo de la salida
    dx, dy = x / (r + .12), y / (r + .12) - .75
    d = np.hypot(dx, dy) + 1e-6
    dx, dy = dx / d, dy / d
    w1, w2 = fbm(x * 2 + 9, y * 2 + 4, rng, 3), fbm(x * 2 + 21, y * 2 + 13, rng, 3)
    acc, tot = np.zeros_like(x), 0
    base = np.random.default_rng(seed + 50)
    tab = base.integers(1 << 30)
    for k in range(15):  # integral corta por la corriente = hebras largas con punta
        s = k * .022
        px, py = x - dx * s + w1 * .34, y - dy * s + w2 * .34
        n = 1 - np.abs(fbm(px * 3.4 + 30, py * 3.4 + 30, np.random.default_rng(tab), 3)) * 2.3
        k_w = 1 - k / 18
        acc += np.clip(n, 0, 1) ** 7 * k_w
        tot += k_w
    wisps = np.clip(acc / tot * 2.1, 0, 1.4)
    edge = .74 + .26 * fbm(x * 1.6 + 40, y * 1.6 + 40, rng, 3) * 2
    fall = np.clip((edge + .1 - r) / .42, 0, 1) ** 1.3
    core = np.exp(-(r / .52) ** 2)
    wisps *= fall
    glow = np.asarray(Image.fromarray((np.clip(wisps, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(13))) / 255
    energy = core * .62 * np.clip(1.1 - r, 0, 1) + glow * 1.25 + wisps * 1.15
    sparks = np.zeros((N, N))
    for _ in range(46):
        a, q = rng.random() * 6.283, .45 + rng.random() * .45
        cx, cy, L, W = np.cos(a) * q, np.sin(a) * q - .08, .012 + rng.random() * .03, .0028 + rng.random() * .003
        t = np.arctan2(np.sin(a) - .7, np.cos(a))
        u, v = (x - cx) * np.cos(t) + (y - cy) * np.sin(t), -(x - cx) * np.sin(t) + (y - cy) * np.cos(t)
        sparks += np.exp(-(u / L) ** 2 - (v / W) ** 2)
    hot = np.clip(wisps ** 2 * .75 + np.clip(sparks, 0, 1), 0, 1)[..., None]
    c = np.array(color, float)
    rgb = c * (1 - hot) + (c * .25 + 255 * .75) * hot
    a = np.clip(energy + sparks, 0, 1) * np.clip((1.0 - np.maximum(abs(x), abs(y))) / .12, 0, 1)
    return Image.fromarray(np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    for i, (name, color) in enumerate(COL.items()):
        card(11 + i * 7, color).save(f"{sys.argv[1]}/e_{name}.png")
