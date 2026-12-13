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
