# Convierte de una vez el caminado y los festejos de Mixamo (FBX) a CapturedAnimations/*.lua.
# Uso: python tools/mixamo/convertir_lote.py <carpeta con los .fbx> [--blender ruta\blender.exe]
#
# Reconoce cada archivo por su nombre (el que pone Mixamo al descargar):
#   walk…                → Caminar             (fuera de pelea)
#   boxing step / shuffle → PasoBox            (zona de box y ring)
#   victory → FestejoVictoria, fist pump → FestejoPuno, flex… → FestejoMusculo, cheer… → FestejoOvacion,
#   taunt → FestejoProvocacion, hip hop / danc… → FestejoBaile
# Los festejos se cortan a lo que dura cada uno en Config/Cosmetics (máx. 4 s) y van a 15 fps; el caminado completo.
# Al final imprime la rapidez a la que cada caminado mueve los pies (para Config/Boxer → WalkCycleSpeed).
import json, math, os, re, subprocess, sys, tempfile
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(REPO, "src", "ReplicatedStorage", "CapturedAnimations")
sys.path.insert(0, HERE)
import convertir_r15 as conv  # noqa: E402

# (expresión del nombre del archivo, clip, segundos máximos o None = completo, cada N cuadros, sin retorno)
RULES = [
    (r"pasito.*adelante|boxing.?step.*forward", "PasoBoxAdelante", None, 1, False),  # paso adelante (se le quita el avance)
    (r"pasito|shuffle|boxing.?step", "PasoBox", None, 1, False),
    (r"walk|caminar", "Caminar", None, 1, False),
    (r"victor", "FestejoVictoria", 3, 2, True),
    (r"fist|puno", "FestejoPuno", 2.5, 2, True),
    (r"flex|musculo", "FestejoMusculo", 3, 2, True),
    (r"cheer|ovacion", "FestejoOvacion", 3, 2, True),
    (r"taunt|provoca", "FestejoProvocacion", 3, 2, True),
    (r"hip|danc|baile", "FestejoBaile", 4, 2, True),
]
# Zancada más larga (convertir_r15.py --zancada) para que el paso alcance la rapidez del juego (fuera de pelea 16-19).
STRIDE = {"Caminar": 1.6, "PasoBoxAdelante": 1.3}
# Clips que conservan su orientación (la postura de perfil del boxeador es a propósito, como la guardia).
KEEP_FACING = {"PasoBox", "PasoBoxAdelante"}
BLENDER = r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"


def clip_for(filename):
    low = filename.lower()
    for pattern, clip, seconds, step, keep in RULES:
        if re.search(pattern, low):
            return clip, seconds, step, keep
    return None


def foot_speed(data):
    # Rapidez del pie apoyado (el más bajo) hacia atrás respecto a la cadera, en studs/s: a esa rapidez del
    # personaje los pies no patinan. Sirve con «In Place» o sin él (se mide relativo a la cadera).
    fps = data["fps"]
    rows = []
    for frame in data["frames"]:
        hip = conv.roblox(frame["mixamorig:Hips"])[1]
        feet = [conv.roblox(frame["mixamorig:" + s + "Foot"])[1] - hip for s in ("Left", "Right")]
        rows.append(feet)
    speeds = []
    for i in range(1, len(rows)):
        for side in (0, 1):
            a, b = rows[i - 1][side], rows[i][side]
            other = rows[i][1 - side]
            if b[1] <= other[1]:  # pie más bajo = apoyado
                d = (b - a) * np.array([1, 0, 1])
                speeds.append(np.linalg.norm(d) * fps)
    return float(np.median(speeds)) * conv.HIP_SCALE if speeds else 0.0


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    folder = sys.argv[1]
    blender = sys.argv[sys.argv.index("--blender") + 1] if "--blender" in sys.argv else BLENDER
    done = []
    tmp = tempfile.mkdtemp()
    for name in sorted(os.listdir(folder)):
        if not name.lower().endswith(".fbx"):
            continue
        rule = clip_for(name)
        if not rule:
            continue
        clip, seconds, step, keep = rule
        bones = os.path.join(tmp, clip + ".json")
        subprocess.run([blender, "-b", "--factory-startup", "--python", os.path.join(HERE, "exportar_huesos.py"), "--",
                        os.path.join(folder, name), bones], check=True, capture_output=True)
        data = json.load(open(bones))
        frames = len(data["frames"])
        last = frames - 1 if not seconds else min(frames - 1, int(round(seconds * data["fps"])))
        args = [sys.executable, os.path.join(HERE, "convertir_r15.py"), bones, clip, "--hasta", str(last), "--cada", str(step)]
        if clip not in KEEP_FACING:
            args.append("--de-frente")
        if keep:
            args.append("--sin-retorno")
        if clip in STRIDE:
            args += ["--zancada", str(STRIDE[clip])]
        run = subprocess.run(args, check=True, capture_output=True, text=True, encoding="utf-8",
                             env=dict(os.environ, PYTHONIOENCODING="utf-8"))
        lua = run.stdout
        open(os.path.join(OUT, clip + ".lua"), "w", encoding="utf-8", newline="\n").write(lua)
        info = f"{clip:20s} <- {name}  ({frames} cuadros a {data['fps']:g} fps, usados 0-{last}; {run.stderr.strip()})"
        if clip in ("Caminar", "PasoBox", "PasoBoxAdelante"):
            info += f"  rapidez del paso ≈ {foot_speed(data) * STRIDE.get(clip, 1):.1f} studs/s"
        done.append(info)
    print("\n".join(done) if done else "No encontré archivos reconocibles.")


if __name__ == "__main__":
    main()
