# Escribe src/ReplicatedStorage/Config/CharacterLowPoly.lua a partir del manifiesto de Blender y de los IDs de malla.
# Uso: python tools/lowpoly/generar_config.py manifiesto.json ids.json
# ids.json: {"Head": 123, "Banda": 456, ...} (nombre de la malla sin el prefijo LP_ -> ID de la malla subida).
import json, sys

manifest = json.load(open(sys.argv[1]))
ids = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else {}
M, J = manifest["Meshes"], manifest["Joints"]
ROOT = manifest["RootCenter"]

def sub(a, b): return [round(x - y, 4) for x, y in zip(a, b)]
def mirror(p): return [-p[0], p[1], p[2]]
def fmt(v): return "{" + ",".join(("%g" % round(x, 4)) for x in v) + "}"
def mesh(name): return ids.get(name, 0)

GRIP_ROT = [1, 0, 0, 0, 0, 1, 0, -1, 0]
# Pieza R15 -> malla principal y puntos de unión (coordenadas del mundo, lado izquierdo).
parts = {
    "Head": ("Head", {"NeckRigAttachment": J["Neck"], "FaceFrontAttachment": [0, 4.2, -0.40], "FaceCenterAttachment": [0, 4.2, 0],
                      "HairAttachment": [0, 4.75, 0], "HatAttachment": [0, 4.75, 0]}),
    "UpperTorso": ("UpperTorso", {"WaistRigAttachment": J["Waist"], "NeckRigAttachment": J["Neck"], "NeckAttachment": [0, 3.88, 0],
                                  "LeftShoulderRigAttachment": J["Shoulder"], "RightShoulderRigAttachment": mirror(J["Shoulder"]),
                                  "BodyFrontAttachment": [0, 3.2, -0.29], "BodyBackAttachment": [0, 3.2, 0.29],
                                  "LeftCollarAttachment": [-0.4, 3.85, 0], "RightCollarAttachment": [0.4, 3.85, 0]}),
    "LowerTorso": ("LowerTorso", {"RootRigAttachment": J["Root"], "WaistRigAttachment": J["Waist"],
                                  "LeftHipRigAttachment": J["Hip"], "RightHipRigAttachment": mirror(J["Hip"]),
                                  "WaistCenterAttachment": [0, 2.3, 0], "WaistFrontAttachment": [0, 2.3, -0.3], "WaistBackAttachment": [0, 2.3, 0.3]}),
}
limbs = {
    "UpperArm": ("UpperArm", {"ShoulderRigAttachment": J["Shoulder"], "ElbowRigAttachment": J["Elbow"], "ShoulderAttachment": [J["Shoulder"][0], 3.9, 0]}),
    "LowerArm": ("LowerArm", {"ElbowRigAttachment": J["Elbow"], "WristRigAttachment": J["Wrist"]}),
    "Hand": ("Hand", {"WristRigAttachment": J["Wrist"], "GripAttachment": [J["Wrist"][0], 2.3, 0] + GRIP_ROT}),
    "UpperLeg": ("UpperLeg", {"HipRigAttachment": J["Hip"], "KneeRigAttachment": J["Knee"]}),
    "LowerLeg": ("LowerLeg", {"KneeRigAttachment": J["Knee"], "AnkleRigAttachment": J["Ankle"]}),
    "Foot": ("Foot", {"AnkleRigAttachment": J["Ankle"], "FootAttachment": [J["Hip"][0], 0, -0.1]}),
}
for limb, (meshName, atts) in limbs.items():
    for side in ("Left", "Right"):
        a = {}
        for k, v in atts.items():
            p = list(v) if side == "Left" else mirror(v[:3]) + list(v[3:])
            a[side + k] = p
        parts[side + limb] = (meshName, a, side)
# Piezas de color soldadas a cada pieza R15.
pieces = [("UpperTorso", "UT_Franjas"), ("LowerTorso", "LT_Cintura"), ("LowerTorso", "LT_Franjas"), ("Head", "Banda")]
for side in ("Left", "Right"):
    pieces += [(side + "UpperLeg", "UL_Short"), (side + "UpperLeg", "UL_Franja"), (side + "LowerLeg", "LL_Bota"),
               (side + "LowerLeg", "LL_Banda"), (side + "Foot", "Suela")]
for i in range(1, len(manifest["Hairs"]) + 1): pieces.append(("Head", "Cabello%d" % i))
for i in range(1, len(manifest["Faces"]) + 1): pieces += [("Head", "Cara%d_Negro" % i), ("Head", "Cara%d_Blanco" % i)]

def center_of(name, side):
    c = M[name]["Center"]
    return mirror(c) if side == "Right" else c

out = []
w = out.append
w("-- Personaje low-poly facetado (referencia: docs/referencias/personaje-objetivo.png). ARCHIVO GENERADO por")
w("-- tools/lowpoly/generar_config.py a partir del modelo de Blender (tools/lowpoly/personaje_lowpoly.py); no editar a mano")
w("-- las medidas. Mallas subidas: docs/AVATARES_SUBIDOS.md. Colores planos sin textura: cada pieza tiene un rol de color.")
w("-- Medidas a la escala del físico «Marcado» (alto 0.87): BaseScale y WidthScale dejan ese físico igual al modelo.")
w("return {")
w('\tName = "Boxeador LowPoly",')
w("\tFlat = true,")
w("\tBaseScale = %g, WidthScale = 0.87, HeadScale = 0.87, GloveScale = 1," % round(1 / 0.87, 4))
w("\tRootSize = {2,2,1},")
w("\tRootAttachment = %s," % fmt(sub(J["Root"], ROOT)))
w("\tHipHeight = %g," % round(ROOT[1] - 1, 4))
w("\tSoleDepth = %g, -- la suela es pieza aparte, bajo la bota" % M["Suela"]["Size"][1])
w("\tFixedScale = { Head = true },")
w("\t-- El físico crece en hombros, brazos y torso; poco en cadera y piernas; nada en la cabeza ni los pies.")
w("\tPhysiqueWeight = { UpperTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 0.85, RightLowerArm = 0.85,")
w("\t\tLeftHand = 0.6, RightHand = 0.6, LowerTorso = 0.4, LeftUpperLeg = 0.45, RightUpperLeg = 0.45,")
w("\t\tLeftLowerLeg = 0.35, RightLowerLeg = 0.35, LeftFoot = 0, RightFoot = 0 },")
w("\t-- Colores por rol (sRGB). Guantes = color del jugador. Crema, Negro y Blanco son fijos.")
w("\tPalette = {")
for role, c in manifest["Palette"].items(): w("\t\t%s = %s," % (role, fmt(c)))
w("\t},")
w("\tSkinTones = { {255,214,170}, {232,176,124}, {214,150,96}, {168,108,66}, {112,70,44} },")
w("\tHairs = { %s }," % ", ".join('"%s"' % h for h in manifest["Hairs"]))
w("\tFaces = { %s }," % ", ".join('"%s"' % f for f in manifest["Faces"]))
w("\tParts = {")
for name, spec in parts.items():
    meshName, atts = spec[0], spec[1]; side = spec[2] if len(spec) > 2 else None
    c = center_of(meshName, side)
    a = ", ".join("%s=%s" % (k, fmt(sub(v[:3], c) + list(v[3:]))) for k, v in atts.items())
    w("\t\t%s = { Mesh = %d, Role = \"%s\", Size = %s, Position = %s," % (name, mesh(meshName), M[meshName]["Role"], fmt(M[meshName]["Size"]), fmt(sub(c, ROOT))))
    w("\t\t\tAttachments = { %s } }," % a)
w("\t},")
w("\t-- Piezas de color soldadas: Offset = del centro de la pieza R15 al centro de la malla (escala 1).")
w("\t-- Group/Index: variantes elegibles (solo se ve la elegida).")
w("\tPieces = {")
for part, meshName in pieces:
    side = "Right" if part.startswith("Right") else ("Left" if part.startswith("Left") else None)
    pc = center_of(parts[part][0], side); c = center_of(meshName, side)
    extra = ""
    if meshName.startswith("Cabello"): extra = ', Group = "Cabello", Index = %s' % meshName[7:]
    if meshName.startswith("Cara"): extra = ', Group = "Cara", Index = %s' % meshName[4]
    w('\t\t{ Part = "%s", Name = "%s", Mesh = %d, Role = "%s", Size = %s, Offset = %s%s },' %
      (part, meshName, mesh(meshName), M[meshName]["Role"], fmt(M[meshName]["Size"]), fmt(sub(c, pc)), extra))
w("\t},")
w("\t-- Guante facetado en el marco del guante (-Z nudillos, +Z muñeca, +Y pulgar); Scale = ancho de mano de diseño.")
w("\tGloves = { HandWidth = %g," % M["Hand"]["Size"][0])
w("\t\tGlove = { Mesh = %d, Size = %s, Offset = %s }," % (mesh("Guante"), fmt(M["Guante"]["Size"]), fmt(M["Guante"]["Center"])))
w("\t\tCuff = { Mesh = %d, Size = %s, Offset = %s } }," % (mesh("Munequera"), fmt(M["Munequera"]["Size"]), fmt(M["Munequera"]["Center"])))
w("\tJoints = require(script.Parent.Character).Joints,")
w("}")
open("src/ReplicatedStorage/Config/CharacterLowPoly.lua", "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print("OK", len(parts), "piezas R15,", len(pieces), "piezas de color; IDs:", len(ids))
