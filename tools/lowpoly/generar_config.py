# Escribe src/ReplicatedStorage/Config/CharacterLowPoly.lua a partir de spec.json (tools/lowpoly/armar_chatgpt.py)
# y de los IDs de las mallas subidas.
# Uso: python tools/lowpoly/generar_config.py tools/lowpoly/exportar/spec.json [ids.json]
# ids.json: {"Head": 123, "LeftUpperArm": 456, ...} (nombre de la malla sin el prefijo LP_ -> ID de malla).
import json, sys

spec = json.load(open(sys.argv[1]))
ids = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
ROOT = spec["RootCenter"]

def sub(a, b): return [round(x - y, 4) for x, y in zip(a, b)]
def fmt(v): return "{" + ",".join(("%g" % round(x, 4)) for x in v) + "}"
def mesh(name): return ids.get(name, 0)

parts = spec["Parts"]
foot, sole = parts["LeftFoot"], next(p for p in spec["Pieces"] if p["Name"] == "LeftSuela")
sole_depth = round((foot["Center"][1] - foot["Size"][1] / 2) - (sole["Center"][1] - sole["Size"][1] / 2), 4)

out = []; w = out.append
w("-- Personaje low-poly (base: modelo de ChatGPT, docs/referencias/personaje-lowpoly/Boxeador_Anime.blend, armado sin cambiar su diseño")
w("-- para R15 por tools/lowpoly/armar_chatgpt.py). ARCHIVO GENERADO por tools/lowpoly/generar_config.py: no editar a mano.")
w("-- Mallas subidas: docs/AVATARES_SUBIDOS.md. Colores planos sin textura: cada pieza tiene un rol de color (Rig.Paint).")
w("-- Medidas a la escala del físico «Marcado» (alto 0.87): BaseScale y WidthScale dejan ese físico igual al modelo.")
w("return {")
w('\tName = "Boxeador LowPoly",')
w("\tFlat = true,")
w("\tBaseScale = %g, WidthScale = 0.87, HeadScale = 0.87, GloveScale = 1," % round(1 / 0.87, 4))
w("\tRootSize = {2,2,1},")
w("\tRootAttachment = %s," % fmt(sub(parts["LowerTorso"]["Attachments"]["RootRigAttachment"], ROOT)))
w("\tHipHeight = %g," % round(ROOT[1] - 1, 4))
w("\tSoleDepth = %g, -- la suela (pieza aparte) asoma bajo la bota" % max(sole_depth, 0))
w("\tFixedScale = { Head = true },")
w("\t-- El físico crece en hombros, brazos y torso; poco en cadera y piernas; nada en la cabeza ni los pies.")
w("\tPhysiqueWeight = { UpperTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 0.85, RightLowerArm = 0.85,")
w("\t\tLeftHand = 0.6, RightHand = 0.6, LowerTorso = 0.4, LeftUpperLeg = 0.45, RightUpperLeg = 0.45,")
w("\t\tLeftLowerLeg = 0.35, RightLowerLeg = 0.35, LeftFoot = 0, RightFoot = 0 },")
w("\t-- Colores por rol (sRGB, exactos del modelo de ChatGPT). Guantes = color del jugador.")
w("\tPalette = {")
for role, c in spec["Palette"].items(): w("\t\t%s = %s," % (role, fmt(c)))
w("\t},")
w("\tSkinTones = { {255,214,170}, {236,180,128}, %s, {168,108,66}, {112,70,44} }," % fmt(spec["Palette"]["Piel"]))
w("\tHairs = { %s }," % ", ".join('"%s"' % h for h in spec["Hairs"]))
w("\tFaces = { %s }," % ", ".join('"%s"' % f for f in spec["Faces"]))
w("\tParts = {")
for name, p in parts.items():
    c = p["Center"]
    a = ", ".join("%s=%s" % (k, fmt(sub(v[:3], c) + list(v[3:]))) for k, v in p["Attachments"].items())
    w('\t\t%s = { Mesh = %d, Role = "%s", Size = %s, Position = %s,' % (name, mesh(p["Mesh"]), p["Role"], fmt(p["Size"]), fmt(sub(c, ROOT))))
    w("\t\t\tAttachments = { %s } }," % a)
w("\t},")
w("\t-- Piezas soldadas: Offset = del centro de la pieza R15 al centro de la malla (escala 1). Group/Index: variantes.")
w("\tPieces = {")
for p in spec["Pieces"]:
    extra = ', Group = "%s", Index = %d' % (p["Group"], p["Index"]) if p.get("Group") else ""
    w('\t\t{ Part = "%s", Name = "%s", Mesh = %d, Role = "%s", Size = %s, Offset = %s%s },' %
      (p["Part"], p["Name"], mesh(p["Mesh"]), p["Role"], fmt(p["Size"]), fmt(sub(p["Center"], parts[p["Part"]]["Center"])), extra))
w("\t},")
w("\t-- Guantes de malla por lado (el pulgar va hacia adentro), en el marco del guante de BoxerRig.Gloves.")
w("\tGloves = {")
for side, g in spec["Gloves"].items():
    w("\t\t%s = { HandWidth = %g," % (side, g["HandWidth"]))
    w("\t\t\tGlove = { Mesh = %d, Size = %s, Offset = %s }," % (mesh(g["Glove"]["Mesh"]), fmt(g["Glove"]["Size"]), fmt(g["Glove"]["Offset"])))
    w("\t\t\tCuff = { Mesh = %d, Size = %s, Offset = %s } }," % (mesh(g["Cuff"]["Mesh"]), fmt(g["Cuff"]["Size"]), fmt(g["Cuff"]["Offset"])))
w("\t},")
w("\tJoints = require(script.Parent.Character).Joints,")
w("}")
open("src/ReplicatedStorage/Config/CharacterLowPoly.lua", "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
missing = [n for n in spec["Meshes"] if n not in ids]
print("OK", len(parts), "piezas R15,", len(spec["Pieces"]), "piezas;", len(ids), "IDs; faltan", len(missing))
