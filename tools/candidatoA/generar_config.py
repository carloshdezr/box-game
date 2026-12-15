# Genera src/ReplicatedStorage/Config/Character.lua (personaje del juego) y src/ReplicatedStorage/AparienciaBoxeadorA.model.json a partir de
# las medidas del candidato A (spec_A.json, sacado del modelo en Studio) y de las IDs subidas (texturas repintadas, banda).
# Uso: python tools/candidatoA/generar_config.py spec_A.json ids.json
import json, re, sys
spec = json.load(open(sys.argv[1])); ids = json.load(open(sys.argv[2]))
P = spec["Parts"]
ORDER = ["LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
         "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"]
def L(t): return "{" + ",".join(f"{v:.4f}".rstrip("0").rstrip(".") if isinstance(v, float) else str(v) for v in t) + "}"
# Alto del C (sin contar la escala de la cabeza) para igualar el alto en pantalla.
c = open("tools/candidatoA/CharacterC_archivado.lua", encoding="utf-8").read()
def height(parts, head):
    lo = min(p[1] - s[1] / 2 for p, s in parts); hi = max(p[1] + s[1] / 2 * (head if i == 0 else 1) for i, (p, s) in enumerate(parts))
    return hi - lo
cparts = [(list(map(float, m.group(2).split(","))), list(map(float, m.group(1).split(","))))
          for m in re.finditer(r"Size = \{([^}]*)\}, Position = \{([^}]*)\}", c)]
cfg = json.load(open(sys.argv[3])) if len(sys.argv) > 3 else {}
HEAD = cfg.get("HeadScale", 0.85)
hc = max(p[1] + s[1] / 2 for p, s in cparts) - min(p[1] - s[1] / 2 for p, s in cparts)
pa = [(P[n]["Position"], P[n]["Size"]) for n in ORDER]
ha = max(p[1] + s[1] / 2 for p, s in pa) - min(p[1] - s[1] / 2 for p, s in pa)
base = cfg.get("BaseScale", round(0.96 * hc / ha, 4))
out = ["-- Personaje del juego: «Boxeador A», el primer candidato generado con la herramienta de avatar de Studio",
       "-- (2026-11-30), elegido por Carlos el 2026-12-10 como cuerpo base, con texturas repintadas (ropa estilo del",
       "-- candidato D, cara de la referencia, sombreado de dos tonos) y banda roja aparte. ARCHIVO GENERADO por",
       "-- tools/candidatoA/generar_config.py. Recursos en docs/AVATARES_SUBIDOS.md.",
       "return {",
       '\tName = "Boxeador A",',
       '\tLooks = "AparienciaBoxeadorA",',
       f"\tBaseScale = {base},",
       f"\tGloveScale = {cfg.get('GloveScale', 0.88)},",
       f"\tBelt = {cfg.get('Belt', '{ Rounded = { 1.47, 0.32, 1.12, 0.42 }, Height = 0.235, Y = 0.327, Width = 0.806, Depth = 0.747, Z = -0.05, Plate = { 0.3, 1.1, 0.09 } }')},",
       f"\tRootSize = {L(spec['RootSize'])},",
       f"\tRootAttachment = {L(spec['RootAttachment'])},",
       f"\tHipHeight = {spec['HipHeight']:.4f},",
       "\tShoulder = { Size = {1.06,0.62,0.86}, Offset = {0.08,-0.03,0.04}, Color = {238,172,126}, Shade = {206,128,96} }, -- relleno de piel (frente en luz, espalda en sombra): el brazo al colgar abría un hueco arriba",
       "\tFixedScale = { Head = true },",
       f"\tHeadScale = {HEAD},"]
if cfg.get("PartScale"):
    out.append("\tPartScale = {")
    for k, v in cfg["PartScale"].items(): out.append(f"\t\t{k} = {L(v)},")
    out.append("\t},")
out += ["\tPhysiqueWeight = {",
        "\t\t-- 2026-12-13: pecho 0.9 y antebrazo 0.75 (antes 1 y 0.9) y piernas un poco más, para que Bestia crezca en proporción.",
        "\t\tUpperTorso = 0.9, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 0.9, RightLowerArm = 0.9,",
        "\t\tLeftHand = 0.5, RightHand = 0.5, LowerTorso = 0.7,",
        "\t\tLeftUpperLeg = 0.7, RightUpperLeg = 0.7, LeftLowerLeg = 0.55, RightLowerLeg = 0.55, LeftFoot = 0.25, RightFoot = 0.25,",
        "\t},",
        "\tParts = {"]
for n in ORDER:
    p = P[n]
    atts = ", ".join(f"{k}={L(v)}" for k, v in sorted(p["Attachments"].items()))
    out.append(f"\t\t{n} = {{ Mesh = {p['Mesh']}, Color = {ids[n]}, Roughness = {p['Roughness']}, Metalness = {p['Metalness']},")
    out.append(f"\t\t\tSize = {L(p['Size'])}, Position = {L(p['Position'])},")
    out.append(f"\t\t\tAttachments = {{ {atts} }} }},")
out.append("\t},")
b = ids["BandaPieza"]
out += ["\t-- Banda roja de la frente: pieza aparte soldada a la cabeza (crece con ella).",
        "\tPieces = {",
        f"\t\t{{ Part = \"Head\", Name = \"Banda\", Mesh = {b['Mesh']}, Role = \"Banda\", Size = {L(b['Size'])}, Offset = {L(b['Offset'])},",
        f"\t\t\tColor = {L(cfg.get('BandaColor', [214, 30, 40]))}, Material = \"SmoothPlastic\" }},",
        "\t},",
        "\tJoints = {"]
for line in c[c.index("Joints = {") + len("Joints = {"):].splitlines()[1:]:
    if line.strip().startswith("},"): break
    out.append(line)
out += ["\t},", "}", ""]
open("src/ReplicatedStorage/Config/Character.lua", "w", encoding="utf-8", newline="\n").write("\n".join(out))
children = [{"Name": n, "ClassName": "SurfaceAppearance", "Properties": {"ColorMap": f"rbxassetid://{ids[n]}",
             "RoughnessMap": f"rbxassetid://{P[n]['Roughness']}", "MetalnessMap": f"rbxassetid://{P[n]['Metalness']}",
             "AlphaMode": "Overlay"}} for n in ORDER]
json.dump({"ClassName": "Folder", "Children": children}, open("src/ReplicatedStorage/AparienciaBoxeadorA.model.json", "w"), indent=2)
print("OK BaseScale", base, "alto C", round(hc, 3), "alto A", round(ha, 3))
