# Recursos usados de la Creator Store

Registro de modelos, texturas, sonidos e íconos externos usados en el juego (nombre, enlace y creador).

## Texturas CC0 para MaterialVariants 2026-12-09 · [claude]
De ambientCG (licencia CC0, sin atribución obligatoria), preparadas a 512 × 512: mapa de color en gris para teñirlo, normal OpenGL y rugosidad. **Aún sin subir** (falta el OK del dueño); en `Config/Art.lua` con ID 0, el juego usa el material base de Roblox.

| MaterialVariant | Material de ambientCG | Enlace | ID de Roblox |
|---|---|---|---|
| HuleGym (piso y tapetes) | Rubber 004 | https://ambientcg.com/view?id=Rubber004 | pendiente |
| ParedYeso (murales) | Painted Plaster 017 | https://ambientcg.com/view?id=PaintedPlaster017 | pendiente |
| CueroPera (pera) | Leather 037 | https://ambientcg.com/view?id=Leather037 | pendiente |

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
