# Recursos usados de la Creator Store

Registro de modelos, texturas, sonidos e íconos externos usados en el juego (nombre, enlace y creador).

## Pase de arte 2026-12-09 · [claude]
Sin recursos externos: solo materiales nativos de Roblox (Rubber, Concrete, Brick, Plaster, WoodPlanks, Wood, Fabric, Leather, Metal, DiamondPlate, Glass, Cardboard, Carpet, CeramicTiles). Por decisión del dueño se descartaron las texturas CC0 de ambientCG (no se subieron) y las imágenes con IA.

## Interfaz con ForgeGUI 2026-12-09 · [claude]
Imágenes generadas con ForgeGUI (forgegui.com, cuenta del dueño, vía ForgeMCP) usando `docs/referencias/estilo-gym-objetivo.png` de referencia. Fondo transparente, recortadas y reducidas a 512 × 512, subidas como imágenes a la cuenta del dueño (con su OK). Originales en `docs/referencias/forgegui/`. Se usan desde `src/ReplicatedStorage/Config/UIAssets.lua`.

| Imagen | Archivo | ID de Roblox |
|---|---|---|
| Ícono Fuerza (guante rojo) | `stat_fuerza.png` | 122176768109892 |
| Ícono Velocidad (rayo amarillo) | `stat_velocidad.png` | 86763062242552 |
| Ícono Stamina (cuerda verde) | `stat_stamina.png` | 105302080659065 |
| Ícono Defensa (escudo azul) | `stat_defensa.png` | 91925189439253 |
| Caja básica | `caja_basica.png` | 82483719386785 |

Pendientes por falta de créditos (en UIAssets con ID 0; la interfaz usa el estilo anterior hasta que se llenen): insignias de rango (Novato, Amateur, Semi-pro), moneda, cajas Campeón y Leyenda, 5 marcos de rareza, botones (Pelear, Equipo, Cajas, Abrir, Equipar, Cerrar), marco de panel y barra de energía.

## Pulido visual final 2026-12-08 · [claude]
- **Ninguno nuevo.** Letreros, tapetes con emblema y botones de usar se dibujan por código (GymService, Prompts.client, UIKit).

## Revisión visual 2026-12-08 · [claude]
- **Ninguno nuevo.** El mapa, el ring, el público, los pósters, la iluminación y la interfaz se construyen por código desde `src/` (GymService, GymDecor, FightService, UIKit). Las únicas texturas usadas son las incluidas en Roblox (`rbxasset://textures/particles/sparkles_main.dds`) y los materiales estándar.

## Recursos anteriores (elegidos antes de esta revisión)
- Sonidos de golpes y silbido: IDs en `src/ReplicatedStorage/Config/Combat.lua` → `Sounds` (elegidos por Carlos el 2026-12-07).
- Campana del ring: `src/ReplicatedStorage/Config/Fight.lua` → `Sounds`.
- Cabello, caras y ropa del boxeador: IDs en `src/ReplicatedStorage/Config/Appearance.lua`.

## 2026-12-12 · Capas de combate (Creator Store, gratuitos)
- [SciFi Bass Punch Impact](https://create.roblox.com/store/asset/78514784290894), Starztwilightz: grave.
- [Crowd GaspShock](https://create.roblox.com/store/asset/88495424108255), Hydn411: reacción fuerte.
- [Crowd Cheering](https://create.roblox.com/store/asset/126615573673174), HalfBaKon: ovación KO.
- Impacto, chasquido y whoosh reutilizan los IDs ya registrados 90934857711965, 127429272097426, 100216677561626 y 123796710194563. No son recursos de UBG.

## Cosméticos 2026-12-12 · [codex]
- ExclusiveGloves.lua: geometría propia por código (nudillos, corona, cristal, cuernos, órbitas), sin assets externos ni subida. No son MeshParts esculpidos.
- Partículas nativas Roblox: fire_main.dds y sparkles_main.dds; materiales nativos Leather/Fabric/Metal/Glass/Neon.
- Audio exclusivo: variaciones de volumen/tono de las capas Creator Store ya listadas arriba; no grabaciones nuevas ni sonidos tomados de UBG.
- Imágenes de UI: se reutilizan las cuatro stats y CajaBasica existentes. No se generaron ni subieron imágenes, mallas o sonidos nuevos a la cuenta.

## Jogging · 2026-12-13 00:09 · [codex]
- Mixamo (Adobe), Jogging.fbx proporcionado por Carlos, Without Skin, sin In Place, 30 fps. Convertido localmente con Blender y tools/mixamo a CapturedAnimations/Caminar.lua. Sin subir nuevos assets. SHA256 y reproducción en PRUEBA_JOGGING.md.


## 2026-12-13 · Golpes secos (Creator Store, gratis)
| Uso | Artículo | Creador |
|---|---|---|
| Ligero | [punch_boxing_facehit1](https://create.roblox.com/store/asset/100895476775645) | saffinb, tercero |
| Pesado | [punch_boxing_facehit3](https://create.roblox.com/store/asset/106378230738539) | saffinb, tercero |
| Contra | [punch_boxing_facehit5](https://create.roblox.com/store/asset/82262046887455) | saffinb, tercero |
| Bloqueo | [boxing gloves hitting a punching bag](https://create.roblox.com/store/asset/76331731390583) | Sasha_YTOR, tercero |
| Whoosh | [Whoosh Fast Short Dull Several Versions 3](https://create.roblox.com/store/asset/9120708843) | ProSoundEffects, tercero |
Todos cargan en el lugar autorizado; no se subieron archivos ni se usó el resultado Wii Sports. Fallback local Roblox solo ante fallo de carga. Sustituyen sonidos previos de golpes, no suponen transferencia de derechos sobre los archivos. Escucha artística pendiente.


## 2026-12-13 · [claude] · Audio y guantes propios (subidos a la cuenta de Carlos con su OK)
- Capa grave del golpe limpio: audio 115960182632216, sintetizado con `tools/sonido/golpe_grave.py` (sin samples de terceros).
- Guante de boxeo (modelo 74375127963289) y 21 texturas propias (dibujos de fénix, dragón, grietas, galaxia, cristal, corona hechos por código, sin IA de imágenes). IDs en `docs/AVATARES_SUBIDOS.md` y `tools/guantes/ids.json`.
- Partículas con texturas que trae Roblox (`rbxasset://textures/particles/...`).

## 2026-12-13 · Sonido de golpe conectado (Creator Store, gratis)
Medí 26 candidatos en Studio con AudioAnalyzer: pico, energía, % de graves (<250 Hz), sub-grave (<120 Hz), % de agudos (>4.5 kHz, chillidos) y ataque.
- **Elegido**: «Heavy_punch_impact_#3», audio 82235785832022, de MegaBloxxy: https://create.roblox.com/store/asset/82235785832022
  - Energía 6.2, 96 % graves, 95 % sub-grave, 2 % agudos, ataque instantáneo.
  - Se usa en `Config/Combat` → `Sounds.GolpeConectado`.
- **Alternativa 1**: «JunHit3», audio 105305174628865, de roboloc2200: https://create.roblox.com/store/asset/105305174628865
  - Energía 6.4, 86 % graves, 3 % agudos, un poco más largo.
- **Alternativa 2**: «s3», audio 114583651368122, de Robloxiana8o0e9j3t: https://create.roblox.com/store/asset/114583651368122
  - Energía 4.0, 87 % graves, 5 % agudos.
- Para cambiarlo, reemplaza el ID de `Sounds.GolpeConectado`.
- Descartados:
  - bayonetta_hit01: 8 % de agudos.
  - Los «punch7 / punch3» y «tpunch»: 13–16 % de agudos, chasquido.
  - Pro Sound Effects «Boxing Hits»: muy suaves, energía menor a 0.2.

## 2026-12-13 · Íconos de guantes (render propio, sin IA)
Render del modelo propio en Blender con `tools/guantes/iconos_guantes.py`: un par de guantes en tres cuartos, fondo transparente y luz de tres puntos con contraluz del color de la rareza. PNG en `tools/lowpoly/exportar/guantes/iconos/`.
- Subidos a la cuenta (IDs en `src/ReplicatedStorage/Config/GloveIcons.lua`): verde, neon_cian, oro, neon_rosa, negro, naranja, vortice, rosa, plasma, turquesa, morado.
- Pendientes de subir: azul, basicos, blanco, celestiales, clasico, corona, cromo, diamante, dragon, escarcha_2026, galaxia, lava. La subida quedó bloqueada por un permiso. Mientras no estén, esos guantes se muestran con la vista 3D en vivo.
