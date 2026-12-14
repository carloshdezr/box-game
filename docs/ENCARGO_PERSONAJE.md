# Encargo: personaje boxeador para Roblox

Cómo usarlo:
1. Copia la versión en inglés (más abajo) o la de español, según el modelador. En Fiverr casi todos piden inglés.
2. Adjunta estas imágenes:
   - `docs/referencias/personaje-a/studio_frente.jpg`: nuestro personaje actual en Studio, de frente.
   - `docs/referencias/personaje-objetivo.png`: el estilo al que queremos llegar.
   - Opcional: `docs/referencias/personaje-a/render_cabeza_banda.jpg` (cabeza con banda).
3. Opcional y recomendado: exporta nuestro rig para que lo use de molde exacto.
   - En Studio: Play, selecciona tu personaje en Workspace, clic derecho → **Export Selection…** → guarda el .fbx.
   - Mándalo junto con el brief.

Las medidas de la sección 5 son las del personaje actual dentro del juego (medidas en Studio el 2026-12-13).

---

## ENGLISH VERSION (copy from here)

**Project:** Anime-style boxer character for a Roblox fighting game (mobile + PC)

### 1. What I need
- One original boxer character in an **anime combat style**: clean silhouette, strong readable shapes, cel-shaded look.
- It must work as a **Roblox R15 character** with our existing animations.
- Style references are attached (`personaje-objetivo.png` = target style, `studio_frente.jpg` = our current character).
- Must be **100 % original work**: no ripped or traced models, no characters from existing games or anime.

### 2. Rig: Roblox R15, exactly 15 body parts
Deliver **15 separate meshes** with these exact names. Roblox uses the names.

| # | Part name | | # | Part name |
|---|---|---|---|---|
| 1 | Head | | 9 | RightHand |
| 2 | UpperTorso | | 10 | LeftUpperLeg |
| 3 | LowerTorso | | 11 | LeftLowerLeg |
| 4 | LeftUpperArm | | 12 | LeftFoot |
| 5 | LeftLowerArm | | 13 | RightUpperLeg |
| 6 | LeftHand | | 14 | RightLowerLeg |
| 7 | RightUpperArm | | 15 | RightFoot |
| 8 | RightLowerArm | | | |

- Use the official **Roblox R15 body template for Blender** (Roblox Creator Docs → "Avatar → Body → Blender templates"), or the .fbx rig we attach, so the joints line up.
- Joints must be at the positions in section 5, in the same **A-pose**.
- **Hands are NOT visible fingers**: our game puts big boxing gloves on the hands. Simple closed hands (mitten shape) are enough.
- Each part must be a **closed mesh** with caps at the joints (no holes when the arm bends).
- Left and right parts must be **mirror images** (same size).

### 3. Polygon budget (mobile)

| Part | Max triangles |
|---|---|
| Head (with hair) | 2,500 |
| UpperTorso | 1,500 |
| LowerTorso | 600 |
| Each arm part (upper, lower, hand) | 400 |
| Each leg part (upper, lower) | 500 |
| Each foot | 400 |
| **Whole character** | **≤ 9,000** |

- Clean topology with edge loops at elbows, knees, shoulders and hips, so parts can be scaled a little (our game makes characters more muscular as they level up).

### 4. Textures: color zones we can recolor
Players customize colors, so the texture must be split into **flat color zones**:

1. Skin
2. Hair
3. Eyebrows and eyes (one zone)
4. Headband
5. Tank top
6. Tank top trim
7. Shorts
8. Shorts stripe or trim
9. Socks
10. Shoes
11. Shoe laces

Deliver for each mesh (one shared atlas is fine):
- **Base color** PNG with painted **two-tone cel shading** (a light tone and a shadow tone per zone, hard edge, no soft gradients). Plus the same map in **grayscale**, so we can tint each zone.
- **Zone mask** PNG: each zone filled with one flat, distinct color, plus a list of zone → color.
- **Roughness** PNG: matte (mostly white, no plastic shine).
- **Normal map** PNG: optional, subtle (only big muscle shapes and folds).
- Resolution: 1024×1024 for Head and UpperTorso, 512×512 for the rest (or one 2048 atlas).
- **UVs** with no overlapping islands and 4–8 px padding.

### 5. Exact measurements of our rig
- Units are **Roblox studs**. In Blender use 1 unit = 1 stud, or send the scale you used.
- **Total height:** floor to top of head **5.30 studs**.
- **HipHeight:** 2.23.
- Character faces **−Z**; +Y is up; +X is the character's own right side (left arm at −X).

**Center of each part in the rest pose** (floor at Y = 0, character centered at X = 0, Z = 0):

| Part | Center (X, Y, Z) | Size (X, Y, Z) |
|---|---|---|
| Head | (0.00, 4.56, 0.02) | (1.08, 1.48, 1.20) |
| UpperTorso | (−0.01, 3.87, 0.03) | (1.72, 2.53, 1.34) |
| LowerTorso | (0.01, 2.37, −0.14) | (1.12, 0.63, 0.94) |
| LeftUpperArm | (−1.00, 3.31, 0.08) | (0.63, 1.02, 0.66) |
| LeftLowerArm | (−1.30, 2.70, 0.04) | (0.64, 0.77, 0.54) |
| LeftHand | (−1.58, 2.11, −0.10) | (0.47, 0.65, 0.58) |
| RightUpperArm | (1.03, 3.32, 0.08) | (0.63, 1.01, 0.66) |
| RightLowerArm | (1.29, 2.70, 0.04) | (0.65, 0.77, 0.54) |
| RightHand | (1.57, 2.12, −0.10) | (0.47, 0.66, 0.58) |
| LeftUpperLeg | (−0.32, 1.84, −0.08) | (0.74, 1.06, 0.81) |
| LeftLowerLeg | (−0.29, 0.85, −0.05) | (0.60, 1.06, 0.76) |
| LeftFoot | (−0.35, 0.22, −0.20) | (0.57, 0.43, 1.12) |
| RightUpperLeg | mirror of LeftUpperLeg | mirror of LeftUpperLeg (our current mesh has an error here) |
| RightLowerLeg | (0.28, 0.85, −0.05) | (0.60, 1.08, 0.75) |
| RightFoot | (0.35, 0.21, −0.20) | (0.57, 0.43, 1.11) |

**Joint pivots** (Roblox rig attachments, local to each part, in studs). Each joint has two positions: one in the parent part and one in the child part, and both must be the same point in space.

| Joint | Parent → child | In parent | In child |
|---|---|---|---|
| Root | HumanoidRootPart → LowerTorso | (0.003, −0.618, −0.093) | (−0.001, 0.075, 0.049) |
| Waist | LowerTorso → UpperTorso | (−0.001, 0.445, 0.031) | (0.013, −1.058, −0.137) |
| Neck | UpperTorso → Head | (0.007, −0.034, −0.011) | (0.001, −0.725, −0.001) |
| LeftShoulder | UpperTorso → LeftUpperArm | (−0.731, −0.342, 0.061) | (0.259, 0.219, 0.008) |
| LeftElbow | LeftUpperArm → LeftLowerArm | (−0.158, −0.388, −0.002) | (0.143, 0.220, 0.035) |
| LeftWrist | LeftLowerArm → LeftHand | (−0.186, −0.290, −0.091) | (0.090, 0.295, 0.049) |
| RightShoulder | UpperTorso → RightUpperArm | (0.749, −0.332, 0.059) | (−0.289, 0.216, 0.006) |
| RightElbow | RightUpperArm → RightLowerArm | (0.133, −0.403, −0.006) | (−0.133, 0.215, 0.032) |
| RightWrist | RightLowerArm → RightHand | (0.203, −0.295, −0.093) | (−0.077, 0.291, 0.046) |
| LeftHip | LowerTorso → LeftUpperLeg | (−0.299, −0.136, 0.041) | (0.022, 0.394, −0.025) |
| LeftKnee | LeftUpperLeg → LeftLowerLeg | (0.022, −0.520, 0.031) | (−0.006, 0.467, 0.000) |
| LeftAnkle | LeftLowerLeg → LeftFoot | (−0.006, −0.454, 0.060) | (0.054, 0.180, 0.216) |
| RightHip | LowerTorso → RightUpperLeg | (0.292, −0.140, 0.044) | (0.211, 0.942, −0.024) |
| RightKnee | RightUpperLeg → RightLowerLeg | (0.211, 0.052, 0.027) | (0.012, 0.484, 0.000) |
| RightAnkle | RightLowerLeg → RightFoot | (0.012, −0.461, 0.064) | (−0.049, 0.175, 0.217) |

HumanoidRootPart (invisible box, no mesh needed): size (1.81, 1.65, 0.90), center at Y = 3.06.

Small differences (±0.05 stud) are fine. The joint pivots are what matter most, because our animations rotate around them.

### 6. Deliverables
1. **FBX** of the full character: 15 named meshes in the A-pose, at the scale above. If you skin it to an armature, also send the version with 15 separate rigid meshes.
2. **OBJ per part**: 15 files named like the parts.
3. **Textures** (PNG): base color with cel shading, grayscale base, zone mask with its zone list, roughness, and optional normal.
4. **Source file**: .blend (or .max / .ma) with all layers, plus the texture source (.psd / .kra / Substance) if used.
5. **Turnaround render**: front, side, back and ¾, in flat lighting.
6. **Screenshot** of the model imported in Roblox Studio with the R15 rig (Avatar Setup or the Rig Builder), to prove it moves.

### 7. Rights
- Full commercial rights transferred to me: use in a published Roblox game, modify and recolor.
- Original work only; no assets from other games.
- Please confirm both in your offer.

### 8. Please reply with
- Price and delivery time.
- One or two examples of anime-style or Roblox characters you made.
- Any question about the rig before starting.

---

## VERSIÓN EN ESPAÑOL (copia desde aquí)

**Proyecto:** personaje boxeador estilo anime para un juego de pelea en Roblox (celular y PC)

### 1. Qué necesito
- Un boxeador original en **estilo anime de combate**: silueta limpia, formas fuertes y fáciles de leer, sombreado tipo cel.
- Debe funcionar como **personaje R15 de Roblox** con nuestras animaciones.
- Adjunto referencias: `personaje-objetivo.png` es el estilo objetivo y `studio_frente.jpg` es nuestro personaje actual.
- **100 % obra original**: nada copiado ni calcado, ningún personaje de otros juegos o animes.

### 2. Rig: R15 de Roblox, exactamente 15 partes
- **15 mallas separadas** con estos nombres exactos: Head, UpperTorso, LowerTorso, LeftUpperArm, LeftLowerArm, LeftHand, RightUpperArm, RightLowerArm, RightHand, LeftUpperLeg, LeftLowerLeg, LeftFoot, RightUpperLeg, RightLowerLeg, RightFoot.
- Usa la plantilla oficial de cuerpo R15 de Roblox para Blender, o el .fbx de nuestro rig que te mando.
- Las uniones deben quedar en las posiciones de la sección 5, en la misma **pose A**.
- **Manos sin dedos visibles**: el juego les pone guantes de box grandes. Basta una mano cerrada sencilla.
- Cada parte es una **malla cerrada** con tapas en las uniones (sin huecos al doblar).
- Las partes izquierda y derecha son **espejo** (mismo tamaño).

### 3. Límite de polígonos (celular)
- Cabeza con pelo: 2,500 triángulos.
- Torso superior: 1,500.
- Torso inferior: 600.
- Cada parte de brazo (incluida la mano): 400.
- Cada parte de pierna: 500.
- Cada pie: 400.
- **Total: máximo 9,000.**
- Topología limpia, con loops en codos, rodillas, hombros y cadera: el juego escala un poco las partes al subir de nivel (más musculoso).

### 4. Texturas por zonas para cambiar colores
- **Zonas**: piel, pelo, cejas y ojos, banda de la cabeza, camiseta sin mangas, ribete de la camiseta, short, franja del short, calcetas, zapatos, agujetas.
- **Color base** con **sombreado de dos tonos** pintado (tono claro y tono sombra por zona, borde duro, sin degradados suaves), más la misma versión en **escala de grises** para teñir cada zona.
- **Máscara de zonas**: cada zona de un color plano distinto, con la lista zona → color.
- **Rugosidad** mate, sin brillo de plástico.
- **Normal** opcional y suave.
- Resolución: 1024 para cabeza y torso superior, 512 para el resto (o un atlas de 2048).
- UV sin traslapes y con 4 a 8 px de margen.

### 5. Medidas exactas de nuestro rig
- Iguales a la tabla de la versión en inglés (sección 5): **altura total 5.30 studs**, HipHeight 2.23.
- El personaje mira hacia −Z.
- Centros y tamaños por parte, y los pivotes de las 15 uniones en las dos piezas que unen.
- Tolerancia de ±0.05 stud. Lo que más importa son los pivotes de las uniones.

### 6. Entregables
1. **FBX** del personaje completo: 15 mallas con nombre, en pose A y a la escala de arriba. Si lo amarras a un esqueleto, manda también la versión de 15 mallas rígidas.
2. **OBJ por parte**: 15 archivos.
3. **Texturas PNG**: color con sombreado, versión en grises, máscara de zonas con su lista, rugosidad y normal opcional.
4. **Archivo fuente**: .blend u otro, y el archivo fuente de las texturas.
5. **Render de vueltas**: frente, lado, espalda y ¾.
6. **Captura** del modelo importado en Roblox Studio con rig R15 funcionando.

### 7. Derechos
- Cesión total de derechos comerciales: usarlo en un juego publicado en Roblox, modificarlo y recolorearlo.
- Solo obra original.

### 8. Responde con
- Precio y tiempo de entrega.
- Uno o dos ejemplos de personajes anime o de Roblox que hayas hecho.
- Dudas del rig antes de empezar.
