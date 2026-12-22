# Recursos usados de la Creator Store

## 2026-12-21 · Ícono de Jab Legends (OK de Carlos)

`docs/propuestas-claude/jab-legends/icono_carga_512.png` (de `docs/referencias/icono_jab_legends.png`, reducido a 512 px) · `rbxassetid://70498266951458`. Se usa en la pantalla de carga (`src/ReplicatedFirst/PantallaCarga.client.lua`).

## 2026-12-21 · Guante «Corona VIP» (OK de Carlos)

Las texturas están pintadas por código en Blender y Pillow (`tools/guantes/pintar_guantes.py`, diseño `corona_vip`), sin IA. Los archivos están en `tools/lowpoly/exportar/guantes/`.

| Imagen | Archivo | ID |
|---|---|---|
| Color | corona_vip_color.png | 71539825013840 |
| Brillo | corona_vip_brillo.png | 75253341438492 |
| Metal | metal_corona_vip.png | 88162453112169 |
| Ícono de tienda | iconos/corona_vip.png | 134699199656486 |

La rugosidad es la compartida de siempre (114697644664857). Se usan en `AparienciaGuantes.corona_vip`, `Config/GloveIcons.lua` y `tools/guantes/ids.json`. La hoja aprobada es `propuestas-claude/vip-torneo-camara/hoja_guante_corona_vip.jpg`.

## 2026-12-20 · Acabados y medallas del Club

- [Club.png](propuestas-codex/hud-nuevo/Club.png) · `rbxassetid://86192474578953`. Atlas transparente de cuero, tornillos, oro, medalla, moneda, placas y botones. 1024 × 1024.
- [Medallas.png](propuestas-codex/hud-nuevo/Medallas.png) · `rbxassetid://108660028396755`. Guantes rojos de Equipo y cinturón de Torneos. 768 × 384.
- Solo se subieron estas dos hojas aprobadas. [Generación y limpieza](propuestas-codex/hud-nuevo/README.md).

## 2026-12-20 · Club

[Club16.png](referencias/arte/insignias/Club16.png) · `rbxassetid://109857684440105`. Reúne los 14 renders aprobados de Blender y las dos revisiones aprobadas de cuerda y guante. Sustituye la hoja de 14 en UIKit. [Club.png](propuestas-codex/hud-nuevo/Club.png) es una hoja transparente generada con imagegen integrado. Solo se cargó en memoria en Play. [Referencia y prompt](propuestas-codex/hud-nuevo/README.md).

## 2026-12-20 · Insignias aprobadas

[Aprobadas14.png](referencias/arte/insignias/Aprobadas14.png) · `rbxassetid://85529047055736`. Atlas 4×4 de Blender. Celdas 14 y 15 transparentes. [Nueva cuerda y puño](referencias/arte/insignias/RevisionCuerdaGuante.png) solo locales. Las tres propuestas del HUD se generaron con imagegen integrado y no se publicaron.

## 2026-12-20 · Música y ambiente de Creator Store

Biblioteca de Roblox. Se reproducen por ID en la experiencia. Sin subidas ni redistribución de audio.

| Uso | Pista | Creador |
|---|---|---|
| Lobby y gimnasio | [Lo-fi Chill A · 100 BPM](https://create.roblox.com/store/asset/9043887091) | APMOfficial |
| Pelea | [Shoot My Shot E · 131 BPM](https://create.roblox.com/store/asset/9043899316) | APMOfficial |
| Gradas | [Crowd Murmur 1](https://create.roblox.com/store/asset/9114012248) | ProSoundEffects |
| Golpe fuerte | [Crowd Reaction 2](https://create.roblox.com/store/asset/9114013034) | ProSoundEffects |
| KO | [Crowd Cheer And Applause 1](https://create.roblox.com/store/asset/9112766176) | ProSoundEffects |
| Costales | [Punching Bag Hits 22](https://create.roblox.com/store/asset/9117969420) | ProSoundEffects |
| Pesas | [Metal Clanks 2](https://create.roblox.com/store/asset/9116541944) | ProSoundEffects |

Los siete sonidos cargaron en Play. [Insignias de Blender](revision-20/ICONOS.md) en espera de aprobación, sin ID.

- **2026-12-20 · Tercera tanda con OK de Carlos (3 imágenes, propias, sin IA):**
  - Ícono de jade_t1 «Puños de jade»: rbxassetid://113698433865196 (`Config/GloveIcons.lua`).
  - Textura de color del guante jade: rbxassetid://77969086903399 (SurfaceAppearance "jade" en `AparienciaGuantes.model.json`).
  - Banner v3 del pase «Furia Esmeralda»: rbxassetid://109379605072352 (`Config/TiendaArte.lua`).
- **2026-12-20 · 8 muebles de Blender subidos como Model** (con OK de Carlos; copiados a `tools/lowpoly/exportar` solo para subirlos y borrados después; originales en `docs/referencias/arte/muebles/modelos/`). Propios, sin IA. Ids en `Config/Muebles.lua`:
  - expendedora 120188955058758, locker 106628837981431, banca 76632321253723, vitrina 133689910426300
  - mostrador 79323669529047, asiento 111047702579052, costal 81048231662854, lampara 134899023796962
- **2026-12-19 (noche) · Segunda tanda de subidas con OK de Carlos (31 imágenes, renders propios de Blender, sin IA):**
  - Corona del pase: rbxassetid://108919539090576.
  - Cajas abiertas (ruleta): básica rbxassetid://125927666272823, campeón rbxassetid://116168538708517, leyenda rbxassetid://75452639362129.
  - Íconos del HUD: trofeo rbxassetid://87922447791239, cinturón rbxassetid://111510364091045, pesa rbxassetid://87496571437701, pin rbxassetid://121058806818053.
  - 23 guantes de 512 px (todos menos jade_t1), ids en `Config/GloveIcons.lua`: azul 101944641086691, basicos 94447133403208, blanco 93308010443694, celestiales 73303644998450, clasico 115159298974958, corona 88038399551179, cromo 86448277133348, diamante 95088393411963, dragon 74262091156348, escarcha_2026 88490581515185, galaxia 129580076600386, lava 77207841623208, morado 114587752701241, naranja 105987023923283, negro 71224243637643, neon_cian 111247456710939, neon_rosa 116943914436599, oro 124794653124415, plasma 136930039245059, rosa 110214984147552, turquesa 111240376975887, verde 116056183616531, vortice 104164363039197.
  - jade_t1 y el banner v3 se subieron el 2026-12-20 (ver arriba).
- **2026-12-19 · Marcos de 9 partes para la hoja de estilos** (`tools/ui/marcos/marcos_9slice.py`, PIL, propios, sin IA): PNG en `docs/referencias/arte/marcos/`. Solo vista previa local en Studio; nada subido.
- **2026-12-19 · Fuentes de la hoja de estilos:** Bangers, Luckiest Guy, Oswald, Montserrat, Sarpanch y Titillium Web, de la biblioteca de fuentes que trae Roblox (no se descargó nada).

- **2026-12-19 · Subidas del pase con OK de Carlos:**
  - Monedas: `monedas_1` rbxassetid://90240328656362, `monedas_2` rbxassetid://117621271571976, `monedas_3` rbxassetid://90762952919209.
  - Escudo: rbxassetid://119363018652954.
  - Misiones: `pelea` (mision_ring) rbxassetid://111683593549313, `gana` (mision_cinturon) rbxassetid://97519449985345, `entreno` (mision_costal) rbxassetid://105387569593750, `esquiva` rbxassetid://80165974787843.
  - Festejos: `puno_arriba` rbxassetid://108105308107400, `musculo` rbxassetid://89364448015582, `patada` rbxassetid://85884747252084, `baile` rbxassetid://106265899970392, `shuffle` rbxassetid://132955356505378.
- **2026-12-19 · Muebles e íconos del HUD con Blender 5.3 (local, sin IA, sin subir):**
  - `tools/ui/muebles_blender.py`: 8 muebles. `tools/ui/hud_blender.py`: 4 íconos.
  - Renders en `docs/referencias/arte/muebles/` y `docs/referencias/arte/hud/`.

- **2026-12-19 · Arte del pase «Furia Esmeralda» con Blender 5.3 (local):**
  - Sale de `tools/ui/pase_blender.py`, con el personaje del juego (mallas y texturas propias) y piezas hechas por código. Sin IA.
  - 15 PNG en `docs/referencias/arte/temporada/`: banner, monedas 1–3, escudo, corona, 4 misiones y 5 festejos.
  - **Sin subir todavía** (esperan el OK de Carlos).

- **2026-12-19 · Renders de la tienda con Blender 5.3 (local, ya instalado; no se bajó nada de GitHub ni se instaló ninguna skill nueva)**:
  - Las cajas salen de `tools/ui/cajas_blender.py`: modelo hecho por código, sin IA.
  - Los guantes salen de `tools/guantes/iconos_guantes.py`.
  - Originales en `docs/referencias/arte/tienda/`.
  - Subidas con OK de Carlos el 2026-12-19:
    - Cajas: `caja_basica` rbxassetid://82750470314810, `caja_campeon` rbxassetid://116342792518830, `caja_leyenda` rbxassetid://89000180609607.
    - Guantes grandes: `basicos` rbxassetid://81990575276945, `vortice` rbxassetid://127095158213965, `plasma` rbxassetid://124819114824493, `celestiales` rbxassetid://90702004835542, `dragon` rbxassetid://91803369804604.

- **2026-12-15 · Piezas de interfaz propias** (exportadas de las maquetas con `tools/ui/exportar.py`, sin IA; subidas con OK de Carlos; originales en `docs/referencias/arte/ui/`): `HojaMarcos` rbxassetid://133079801255577, `HojaPiezas` rbxassetid://79524732033933, `HojaCajas` rbxassetid://105814861963416.

- **2026-12-15 · Texturas de efecto propias** (script `tools/vfx/energia.py`, sin IA): `latigo` rbxassetid://84965787415231, `latigo_b` rbxassetid://106380356766134.

Registro de modelos, texturas, sonidos e íconos externos usados en el juego (nombre, enlace y creador).

## 2026-12-14 · Efectos v4 · [claude]
Sin recursos nuevos. No se usaron paquetes ni repos externos: se reutilizan las hojas propias v2 y v3 (aura3, rayo, destello) con emisores pegados a la pieza.

## 2026-12-14 · Efectos v3 de anime de pelea (flipbook e imágenes, subidos con OK de Carlos) · [claude]
Dibujados por código con `tools/vfx/flipbooks.py` v3 (Python + Pillow, sin IA). Filosos, 1024 px, sin bordes blandos. Originales en `docs/referencias/arte/vfx/`.

| Efecto | Archivo | ID |
|---|---|---|
| Destello de impacto (núcleo cegador y rayos finos), hoja 4x4 | vfx_estallido.png | rbxassetid://119641577485827 |
| Aura de llamas altas (orilla), hoja 4x4 | vfx_aura3_borde.png | rbxassetid://82494825556288 |
| Aura de llamas altas (cuerpo), hoja 4x4 | vfx_aura3_cuerpo.png | rbxassetid://124627470083520 |
| Aguja para líneas de pantalla (1024x96) | vfx_aguja.png | rbxassetid://86285294702153 |
| Estela del guante (512x256) | vfx_estela.png | rbxassetid://108541263391540 |

Los golpes ya no usan la hoja v2 `impacto` (la reemplaza `estallido`).

## 2026-12-14 · Efectos de anime v2, filosos (flipbook, subidos con OK de Carlos) · [claude]
Dibujados por código con `tools/vfx/flipbooks.py` v2 (Python + Pillow, sin IA). Hojas 4x4 de 1024 px con bordes duros, formas delgadas y puntiagudas, en blanco y gris. Las hojas de dos capas (`_borde` y `_cuerpo`) llevan el color del guante solo en la orilla. Originales en `docs/referencias/arte/vfx/`. Las uso desde `Config/Feel.lua → Anime.Flipbook.Textures`.

| Efecto | Archivo | ID |
|---|---|---|
| Líneas de aire | vfx_lineas.png | rbxassetid://99790443315166 |
| Impacto (estrella de puntas afiladas y rayos) | vfx_impacto.png | rbxassetid://107598210270180 |
| Onda de choque de borde nítido | vfx_onda.png | rbxassetid://72424034883455 |
| Chispas finas | vfx_chispas.png | rbxassetid://105746726308137 |
| Polvo que se levanta | vfx_polvo.png | rbxassetid://132145374220102 |
| Grietas en la lona | vfx_grietas.png | rbxassetid://81341037173479 |
| Aura con picos (orilla) | vfx_aura_borde.png | rbxassetid://120910356775339 |
| Aura con picos (cuerpo) | vfx_aura_cuerpo.png | rbxassetid://89806124029322 |
| Rayo eléctrico (orilla) | vfx_rayo_borde.png | rbxassetid://102864808952333 |
| Rayo eléctrico (cuerpo) | vfx_rayo_cuerpo.png | rbxassetid://102888504025532 |
| Destello de 4 puntas (orilla) | vfx_destello_borde.png | rbxassetid://85739577962584 |
| Destello de 4 puntas (cuerpo) | vfx_destello_cuerpo.png | rbxassetid://124150459752286 |

Los 5 IDs v1 de abajo ya no se usan: siguen en la cuenta, pero el juego no los carga.

## 2026-12-14 · Efectos de anime propios (flipbook, subidos con OK de Carlos) · [claude]
Dibujados por código con `tools/vfx/flipbooks.py` (Python + Pillow, sin IA). Hojas 4x4 de 1024 px, en blanco con contorno oscuro y fondo transparente. Originales en `docs/referencias/arte/vfx/`.

| Efecto | Archivo | ID |
|---|---|---|
| Impacto con rayos radiales | vfx_impacto.png | rbxassetid://87030245759735 |
| Onda de choque en anillo | vfx_onda.png | rbxassetid://114360791391636 |
| Corte de aire (smear) | vfx_smear.png | rbxassetid://120161521505651 |
| Chispas | vfx_chispas.png | rbxassetid://121149737355523 |
| Destello de KO | vfx_ko.png | rbxassetid://93255438612037 |

## Texturas PBR para MaterialVariants 2026-12-13 · [claude]
De ambientCG (licencia CC0, sin atribución obligatoria), versión 1K-PNG reducida a 512 × 512. El mapa de color va en gris para que lo tiña el color de cada pieza. También se suben el normal (OpenGL) y la rugosidad. Subidas a la cuenta de Carlos con su OK del 2026-12-13. Archivos en `docs/referencias/texturas/`. Se usan desde `src/MaterialService/*.model.json` y `Config/Art.lua → Variants`.

| MaterialVariant (material base) | ambientCG | Color | Normal | Rugosidad |
|---|---|---|---|---|
| HuleGym (Rubber) | [Rubber004](https://ambientcg.com/view?id=Rubber004) | 133784709624646 | 114811387511918 | 122113859504025 |
| ConcretoPulido (Concrete) | [Concrete034](https://ambientcg.com/view?id=Concrete034) | 122444019289652 | 103025510871480 | 94990969251606 |
| LadrilloViejo (Brick) | [Bricks090](https://ambientcg.com/view?id=Bricks090) | 132178801373850 | 131296388334899 | 111552428349558 |
| DuelaMadera (WoodPlanks) | [WoodFloor041](https://ambientcg.com/view?id=WoodFloor041) | 122964684226189 | 126791137102614 | 86755927077268 |
| LonaRing (Fabric) | [Fabric026](https://ambientcg.com/view?id=Fabric026) | 103669434787072 | 81663032239803 | 95545216317780 |
| CueroCostal (Leather) | [Leather037](https://ambientcg.com/view?id=Leather037) | 125811462530420 | 72727031925050 | 139232119567645 |

Subidas y descartadas: los primeros mapas de color de hule, ladrillo y duela salieron muy oscuros o deslavados y se reemplazaron. No se usan: 92794208758691, 99477086015477 y 104561056369616.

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
- Los 12 restantes (azul, basicos, blanco, celestiales, clasico, corona, cromo, diamante, dragon, escarcha_2026, galaxia, lava) se subieron después, con el permiso de Carlos. Los 23 están en Config/GloveIcons.

## 2026-12-15 · Efectos de energía v5 (propios, por script, sin IA)
Hechos con `tools/vfx/energia.py` y `tools/guantes/pintar_guantes.py`; PNG en `docs/referencias/arte/vfx5/` y `tools/lowpoly/exportar/guantes/`. Licencia: propios.
- En uso: llama 92842233576761, zarza 73567658063245, sombra 87694417366200, voluta 108266257501857, rayo 71727130611115, esquirla 129160430984223, cristal 114666956139290, pluma 92692597976891, golpe 93594885631737, trazo 136448838381298, anillo 94327749275543, hebras 123092500433043, nebula 70501730271643, halo 133344717740725.
- Superficie de guantes: plasma color 98492672859035 y brillo 92183467679353; lava color 113126210137492 y brillo 84742244357117.
- Versiones subidas que ya no se usan: 108555731878694, 109708149055813, 108089498460622, 115405424850068, 119888340546144, 90218044951624, 120867085134890.

## 2026-12-15 · Maquetas de interfaz (solo docs, nada subido)
- Montserrat Black, licencia SIL OFL 1.1, copiada de la instalación de Roblox Studio a `docs/maquetas-ui/`.
- Energía de las tarjetas: propia, con `tools/ui/energia_tarjeta.py` (sin IA). Marcos, botones y cajas: SVG propio en `kit.js`.
- Íconos de guantes y de stats: los que ya usaba el juego.
- Sonidos de SFXMint (CC0, hechos con IA): candidatos en `SONIDOS_CANDIDATOS.md`; ninguno descargado ni usado todavía.

## 2026-12-15 · Efectos por rareza
- Texturas propias hechas con `tools/vfx/energia.py` (sin IA), PNG en `docs/referencias/arte/vfx5/`: lazo 77175505057056, escama 92521267242863, cabeza 121392336563446, cabeza_espejo 123395227487655, garra 106805915788504, copo 87235103709112, aurora 100807605096889, estrella 109141832795641, onda 91800267743691, fisura 86332503865177, ala 114380508059286, ala_espejo 110832438455782, petalo 87061806599811.
- Sonidos de impacto Mítico, Pro Sound Effects, biblioteca gratis de Roblox: dragón 9126100173, galaxia 9125646721, escarcha 9125610574.

- **2026-12-17 · Texturas de efecto a 512 px** (optimización; mismas imágenes de `docs/referencias/arte/vfx5/` reducidas con Pillow, sin IA): `nebula` rbxassetid://91523567460450, `copo` rbxassetid://71325534724946, `fisura` rbxassetid://123099531003504. Reemplazan las de 1024 px (en pantalla nunca se ven más grandes).
