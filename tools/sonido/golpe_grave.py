# Capa grave del golpe limpio (2026-12-13): "cuerpo" seco de guante contra torso + eco corto de sala.
# Se reproduce en el mismo instante que el impacto de la Creator Store, así que suenan como un solo golpe.
# Sin agudos: todo pasa por un pasa-bajos (~1.8 kHz) y la cola del eco más abajo todavía.
# Uso: python golpe_grave.py tools/lowpoly/exportar/sonido/golpe_grave.wav  (carpeta de subidas aprobada en Studio)
import sys, wave
import numpy as np

SR = 44100
rng = np.random.default_rng(7)

def lowpass(x, cutoff):
    # un polo, aplicado tres veces (pendiente suave, sin resonancia que chille)
    a = np.exp(-2 * np.pi * cutoff / SR)
    for _ in range(3):
        y = np.zeros_like(x); acc = 0.0
        for i, v in enumerate(x):
            acc = (1 - a) * v + a * acc; y[i] = acc
        x = y
    return x

n = int(SR * 0.55)
t = np.arange(n) / SR
# 1) golpe de cuero: ruido muy corto, filtrado grave
crack = lowpass(rng.standard_normal(n), 1800) * np.exp(-t / 0.006) * 2.2
# 2) cuerpo: barrido de 180 a 70 Hz (se oye en bocinas de celular) con caída rápida (pecho / costillas)
freq = 70 + 110 * np.exp(-t / 0.03)
phase = 2 * np.pi * np.cumsum(freq) / SR
body = np.sin(phase) * np.exp(-t / 0.11)
# 3) "carne": ruido grave medio que da peso
flesh = lowpass(rng.standard_normal(n), 750) * np.exp(-t / 0.04) * 2.4
dry = crack * 1.3 + body * 0.5 + flesh * 1.5
dry = np.tanh(dry * 1.6) / np.tanh(1.6)  # saturación suave: más cuerpo, sin picos
# 4) eco corto de sala (gym): dos reflexiones apagadas y una cola corta
wet = np.zeros(n)
for delay, gain in ((0.031, 0.32), (0.067, 0.2), (0.105, 0.12)):
    d = int(delay * SR); wet[d:] += dry[:n - d] * gain
wet = lowpass(wet, 900)
tail = lowpass(rng.standard_normal(n), 500) * np.exp(-t / 0.12) * 0.05 * (t > 0.02)
out = dry + wet + tail
out *= np.clip(1 - (t - 0.45) / 0.1, 0, 1)  # termina limpio
out /= np.abs(out).max() * 1.05
pcm = (out * 32767).astype(np.int16)
with wave.open(sys.argv[1], "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
spec = np.abs(np.fft.rfft(out)); f = np.fft.rfftfreq(n, 1 / SR)
e = spec ** 2
print("energía <200 Hz %.0f%%, 200-2k %.0f%%, >2k %.2f%%" % (100 * e[f < 200].sum() / e.sum(), 100 * e[(f >= 200) & (f < 2000)].sum() / e.sum(), 100 * e[f >= 2000].sum() / e.sum()))
