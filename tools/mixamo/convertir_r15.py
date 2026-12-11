# Convierte los huesos de Mixamo (JSON de exportar_huesos.py) a las 15 articulaciones R15 del boxeador.
# Uso: python convertir_r15.py huesos.json nombre [--analizar] [--desde N --hasta M] [--cada N] [--sin-retorno] > salida
# Para varios archivos de una vez (caminado y festejos) usa convertir_lote.py.
#
# Idea: en cada cuadro se toma la orientación en el mundo de cada hueso de Mixamo y se calcula qué
# orientación debe tener la pieza R15 correspondiente (constante K medida en la T-pose de Mixamo contra
# la T-pose equivalente de R15). Luego cada articulación = orientación del padre⁻¹ × orientación del hijo
# (las uniones del rig R15 no tienen rotación propia; se comprobó en Studio). La cadera conserva su
# movimiento pero termina donde empezó (sin deriva), para que el personaje no se deslice.
import json, math, sys
import numpy as np

# Blender (Z arriba, el personaje mira a -Y) -> Roblox (Y arriba, el personaje mira a -Z).
P = np.array([[-1.0, 0, 0], [0, 0, 1.0], [0, 1.0, 0]])
# Pieza R15 <- hueso de Mixamo.
PARTS = {
    "LowerTorso": "mixamorig:Hips", "UpperTorso": "mixamorig:Spine2", "Head": "mixamorig:Head",
    "LeftUpperArm": "mixamorig:LeftArm", "LeftLowerArm": "mixamorig:LeftForeArm", "LeftHand": "mixamorig:LeftHand",
    "RightUpperArm": "mixamorig:RightArm", "RightLowerArm": "mixamorig:RightForeArm", "RightHand": "mixamorig:RightHand",
    "LeftUpperLeg": "mixamorig:LeftUpLeg", "LeftLowerLeg": "mixamorig:LeftLeg", "LeftFoot": "mixamorig:LeftFoot",
    "RightUpperLeg": "mixamorig:RightUpLeg", "RightLowerLeg": "mixamorig:RightLeg", "RightFoot": "mixamorig:RightFoot",
}
# Articulación R15: (padre, hijo).
JOINTS = {
    "Root": ("HumanoidRootPart", "LowerTorso"), "Waist": ("LowerTorso", "UpperTorso"), "Neck": ("UpperTorso", "Head"),
    "LeftShoulder": ("UpperTorso", "LeftUpperArm"), "LeftElbow": ("LeftUpperArm", "LeftLowerArm"), "LeftWrist": ("LeftLowerArm", "LeftHand"),
    "RightShoulder": ("UpperTorso", "RightUpperArm"), "RightElbow": ("RightUpperArm", "RightLowerArm"), "RightWrist": ("RightLowerArm", "RightHand"),
    "LeftHip": ("LowerTorso", "LeftUpperLeg"), "LeftKnee": ("LeftUpperLeg", "LeftLowerLeg"), "LeftAnkle": ("LeftLowerLeg", "LeftFoot"),
    "RightHip": ("LowerTorso", "RightUpperLeg"), "RightKnee": ("RightUpperLeg", "RightLowerLeg"), "RightAnkle": ("RightLowerLeg", "RightFoot"),
}
# studs por metro: cadera-pie del boxeador / la de Mixamo (0.956 m). Era 1.84 (1.76 studs) hasta el cuerpo +20 %
# del personaje A (2026-12-10: 2.34 studs medidos en Play); las capturas anteriores se convirtieron con 1.84.
HIP_SCALE = 2.45

def quat_to_matrix(w, x, y, z):
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ])

def matrix_to_quat(m):
    t = m[0, 0] + m[1, 1] + m[2, 2]
    if t > 0:
        s = math.sqrt(t + 1) * 2
        w, x, y, z = 0.25 * s, (m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s
    elif m[0, 0] > m[1, 1] and m[0, 0] > m[2, 2]:
        s = math.sqrt(1 + m[0, 0] - m[1, 1] - m[2, 2]) * 2
        w, x, y, z = (m[2, 1] - m[1, 2]) / s, 0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s
    elif m[1, 1] > m[2, 2]:
        s = math.sqrt(1 + m[1, 1] - m[0, 0] - m[2, 2]) * 2
        w, x, y, z = (m[0, 2] - m[2, 0]) / s, (m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s
    else:
        s = math.sqrt(1 + m[2, 2] - m[0, 0] - m[1, 1]) * 2
        w, x, y, z = (m[1, 0] - m[0, 1]) / s, (m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s
    q = np.array([w, x, y, z])
    return q / np.linalg.norm(q)

def rot_z(deg):
    a = math.radians(deg)
    return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1.0]])

def roblox(entry):
    w, x, y, z, tx, ty, tz = entry
    return P @ quat_to_matrix(w, x, y, z) @ P.T, P @ np.array([tx, ty, tz])

def tpose(part):
    # Orientación de cada pieza R15 en la T-pose: todas como en reposo salvo los brazos, levantados a los lados.
    if part.startswith("Left") and ("Arm" in part or "Hand" in part):
        return rot_z(-90)
    if part.startswith("Right") and ("Arm" in part or "Hand" in part):
        return rot_z(90)
    return np.eye(3)

def upright(data):
    # Algunos FBX traen el esqueleto girado (en reposo el brazo izquierdo no apunta a +X de Blender). Se gira todo
    # (reposo y cuadros) alrededor del eje vertical para dejarlo como los de Mixamo de siempre. Sin esto, la
    # constante K de cada pieza absorbe el giro y los brazos salen levantados (pasó con un Walking.fbx viejo).
    rest = data["rest"]
    a, b = np.array(rest["mixamorig:LeftArm"][4:]), np.array(rest["mixamorig:LeftForeArm"][4:])
    angle = math.atan2(b[1] - a[1], b[0] - a[0])
    if abs(angle) < math.radians(5):
        return data
    c, s = math.cos(-angle / 2), math.sin(-angle / 2)
    qz = (c, 0.0, 0.0, s)  # giro de -angle alrededor de Z
    R = rot_z(math.degrees(-angle))
    def fix(entry):
        w, x, y, z, tx, ty, tz = entry
        w1, x1, y1, z1 = qz
        q = (w1*w - x1*x - y1*y - z1*z, w1*x + x1*w + y1*z - z1*y, w1*y - x1*z + y1*w + z1*x, w1*z + x1*y - y1*x + z1*w)
        t = R @ np.array([tx, ty, tz])
        return [*q, *t.tolist()]
    data = dict(data)
    data["rest"] = {k: fix(v) for k, v in rest.items()}
    data["frames"] = [{k: fix(v) for k, v in f.items()} for f in data["frames"]]
    sys.stderr.write("esqueleto girado %.0f grados: enderezado; " % math.degrees(angle))
    return data

def convert(data):
    data = upright(data)
    rest = {name: roblox(entry) for name, entry in data["rest"].items()}
    K = {part: rest[bone][0].T @ tpose(part) for part, bone in PARTS.items()}
    hip_rest = rest["mixamorig:Hips"][1]
    out = []
    for frame in data["frames"]:
        world = {"HumanoidRootPart": np.eye(3)}
        for part, bone in PARTS.items():
            world[part] = roblox(frame[bone])[0] @ K[part]
        joints = {}
        for joint, (parent, child) in JOINTS.items():
            joints[joint] = matrix_to_quat(world[parent].T @ world[child])
        hip = roblox(frame["mixamorig:Hips"])[1]
        out.append({"joints": joints, "hip": (hip - hip_rest) * HIP_SCALE, "world": world, "hipRaw": hip})
    return out


def slerp(q1, q2, t):
    q1, q2 = np.array(q1), np.array(q2)
    d = float(np.dot(q1, q2))
    if d < 0:
        q2, d = -q2, -d
    if d > 0.9995:
        q = q1 + t * (q2 - q1)
        return q / np.linalg.norm(q)
    th = math.acos(d)
    return (math.sin((1 - t) * th) * q1 + math.sin(t * th) * q2) / math.sin(th)

def option(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default

def hand_reach(data, side):
    # Qué tan adelante (hacia -Z, a donde mira) está la mano respecto al pecho, en metros.
    values = []
    for frame in data["frames"]:
        hand = roblox(frame["mixamorig:" + side + "Hand"])[1]
        chest = roblox(frame["mixamorig:Spine2"])[1]
        values.append(float(-(hand - chest)[2]))
    return values

def hand_height(data, side):
    values = []
    for frame in data["frames"]:
        hand = roblox(frame["mixamorig:" + side + "Hand"])[1]
        chest = roblox(frame["mixamorig:Spine2"])[1]
        values.append(float((hand - chest)[1]))
    return values

if __name__ == "__main__":
    data = json.load(open(sys.argv[1]))
    name = sys.argv[2]
    frames = convert(data)
    # --guardia huesos.json: el principio y el final se mezclan con la postura de la guardia (primer cuadro de
    # esa animación), para que todo arranque y termine en la misma postura. --mezcla N = cuadros de mezcla.
    # --sin-retorno: la cadera no vuelve al punto de partida y el final no se mezcla (caída del KO).
    guard = convert(json.load(open(option("--guardia"))))[0]["joints"] if "--guardia" in sys.argv else None
    blend = int(option("--mezcla", "5"))
    keep_end = "--sin-retorno" in sys.argv
    if "--analizar" in sys.argv:
        left, right = hand_reach(data, "Left"), hand_reach(data, "Right")
        lh, rh = hand_height(data, "Left"), hand_height(data, "Right")
        for i, f in enumerate(frames):
            h = f["hip"]
            print(f"{i:3d} t={i / data['fps']:.2f} izq={left[i]:+.2f}/{lh[i]:+.2f} der={right[i]:+.2f}/{rh[i]:+.2f} cadera=({h[0]:+.2f},{h[1]:+.2f},{h[2]:+.2f})")
        sys.exit()
    a = int(sys.argv[sys.argv.index("--desde") + 1]) if "--desde" in sys.argv else 0
    b = int(sys.argv[sys.argv.index("--hasta") + 1]) if "--hasta" in sys.argv else len(frames) - 1
    fps = data["fps"]
    # --cada N: guarda uno de cada N cuadros (y siempre el último), para clips largos (festejos, caminado).
    step = int(option("--cada", "1"))
    picks = list(range(a, b + 1, step))
    if picks[-1] != b:
        picks.append(b)
    lines = [f"-- {name}: capturada de Mixamo (Adobe) y convertida a R15 con tools/mixamo/convertir_r15.py.",
             f"-- Cuadros {a}-{b} del original a {fps:g} fps. Cada cuadro: tiempo (s) y, por articulación, cuaternión",
             "-- {w, x, y, z}; Offset = movimiento de la cadera en studs (vuelve a 0 al final). No editar a mano.",
             "return {", f'\tName = "{name}",', f"\tLength = {(b - a) / fps:.4f},", "\tFrames = {"]
    # Cadera: se conserva el movimiento (el cuerpo acompaña el golpe), relativo al primer cuadro y con la
    # deriva quitada para que el último cuadro vuelva al punto de partida (así no se desliza).
    # --de-frente: gira todo el clip para que la cadera mire, en promedio, hacia adelante (caminado y festejos;
    # algunos FBX de Mixamo vienen girados). La guardia de box no lo usa: su postura de perfil es a propósito.
    # --de-frente-inicio: igual, pero según el primer cuadro del archivo (en giros y mortales el promedio no dice nada).
    if "--de-frente" in sys.argv or "--de-frente-inicio" in sys.argv:
        sx = sz = 0.0
        for i in (range(a, b + 1) if "--de-frente" in sys.argv else [0]):
            fwd = frames[i]["world"]["LowerTorso"] @ np.array([0, 0, -1.0])
            ang = math.atan2(-fwd[0], -fwd[2])
            sx, sz = sx + math.sin(ang), sz + math.cos(ang)
        mean = math.atan2(sx, sz)
        c, s_ = math.cos(-mean), math.sin(-mean)
        turn = np.array([[c, 0, s_], [0, 1, 0], [-s_, 0, c]])
        qturn = matrix_to_quat(turn)
        def qmul(p, q):
            w1, x1, y1, z1 = p; w2, x2, y2, z2 = q
            return np.array([w1*w2 - x1*x2 - y1*y2 - z1*z2, w1*x2 + x1*w2 + y1*z2 - z1*y2,
                             w1*y2 - x1*z2 + y1*w2 + z1*x2, w1*z2 + x1*y2 - y1*x2 + z1*w2])
        for f in frames:
            f["joints"]["Root"] = qmul(qturn, f["joints"]["Root"])
            f["hip"] = turn @ f["hip"]
        sys.stderr.write("de frente: giro de %.0f grados\n" % math.degrees(-mean))
    # --zancada K: abre más (K > 1) las caderas, rodillas y tobillos respecto al primer cuadro promedio, para que el
    # paso sea más largo y el caminado alcance la rapidez del juego sin que los pies patinen tanto.
    stride = float(option("--zancada", "1"))
    if stride != 1:
        legs = ["LeftHip", "RightHip", "LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle"]
        for joint in legs:
            qs = np.array([frames[i]["joints"][joint] for i in range(a, b + 1)])
            qs = qs * np.sign(qs @ qs[0])[:, None]
            mean = qs.mean(axis=0); mean /= np.linalg.norm(mean)
            for i in range(a, b + 1):
                q = np.array(frames[i]["joints"][joint])
                if np.dot(q, mean) < 0: q = -q
                # q = mean · d  →  d^K
                inv = mean * np.array([1, -1, -1, -1])
                w1, x1, y1, z1 = inv; w2, x2, y2, z2 = q
                d = np.array([w1*w2 - x1*x2 - y1*y2 - z1*z2, w1*x2 + x1*w2 + y1*z2 - z1*y2,
                              w1*y2 - x1*z2 + y1*w2 + z1*x2, w1*z2 + x1*y2 - y1*x2 + z1*w2])
                d = slerp([1, 0, 0, 0], d, stride)
                w1, x1, y1, z1 = mean; w2, x2, y2, z2 = d
                frames[i]["joints"][joint] = np.array([w1*w2 - x1*x2 - y1*y2 - z1*z2, w1*x2 + x1*w2 + y1*z2 - z1*y2,
                                                       w1*y2 - x1*z2 + y1*w2 + z1*x2, w1*z2 + x1*y2 - y1*x2 + z1*w2])
    start_hip, end_hip = frames[a]["hip"], frames[b]["hip"]
    # --altura-real: la altura de la cadera se toma respecto al reposo (al piso), no al primer cuadro; para festejos
    # que empiezan en el aire o de cabeza. Lo horizontal sigue volviendo al punto de partida.
    real_height = "--altura-real" in sys.argv
    # --entrada S: el movimiento de la cadera entra suave en S segundos (si el clip empieza lejos del reposo).
    ease_in = float(option("--entrada", "0")) * fps
    # --horizontal K: escala el desplazamiento horizontal (saltos largos que se saldrían del ring).
    horizontal = float(option("--horizontal", "1"))
    tab = chr(9)
    worst = 0.0
    for i in picks:
        f = frames[i]
        k = (i - a) / max(b - a, 1)
        offset = f["hip"] - start_hip - (0 if keep_end else 1) * (end_hip - start_hip) * k
        offset = np.array([offset[0] * horizontal, offset[1], offset[2] * horizontal])
        if real_height:
            offset[1] = f["hip"][1]
        if ease_in > 0 and (i - a) < ease_in:
            x = (i - a) / ease_in
            offset = offset * (x * x * (3 - 2 * x))
        worst = max(worst, math.hypot(offset[0], offset[2]))
        # Peso de la guardia: 1 en el primer/último cuadro y 0 a partir de `blend` cuadros (curva suave).
        weight = 0.0
        if guard is not None:
            from_start = (i - a) / blend
            from_end = (b - i) / blend if not keep_end else 99
            x = min(from_start, from_end)
            if x < 1:
                weight = 1 - x * x * (3 - 2 * x)
        parts = []
        for joint in JOINTS:
            q = f["joints"][joint]
            if weight > 0:
                q = slerp(q, guard[joint], weight)
            parts.append(f"{joint}={{{q[0]:.4f},{q[1]:.4f},{q[2]:.4f},{q[3]:.4f}}}")
        parts.append(f"Offset={{{offset[0]:.3f},{offset[1]:.3f},{offset[2]:.3f}}}")
        lines.append(tab * 2 + "{" + f"{(i - a) / fps:.4f}," + "{" + ",".join(parts) + "}},")
    lines += [tab + "},", "}"]
    sys.stderr.write("cadera: se aleja hasta %.1f studs en horizontal\n" % worst)
    sys.stdout.write("\n".join(lines) + "\n")
