# Recursos usados de la Creator Store

Registro de modelos, texturas, sonidos e íconos externos usados en el juego (nombre, enlace y creador).

## Pulido visual final 2026-12-08 · [claude]
- **Ninguno nuevo.** Letreros, tapetes con emblema y botones de usar se dibujan por código (GymService, Prompts.client, UIKit).

## Revisión visual 2026-12-08 · [claude]
- **Ninguno nuevo.** El mapa, el ring, el público, los pósters, la iluminación y la interfaz se construyen por código desde `src/` (GymService, GymDecor, FightService, UIKit). Las únicas texturas usadas son las incluidas en Roblox (`rbxasset://textures/particles/sparkles_main.dds`) y los materiales estándar.

## Recursos anteriores (elegidos antes de esta revisión)
- Sonidos de golpes y silbido: IDs en `src/ReplicatedStorage/Config/Combat.lua` → `Sounds` (elegidos por Carlos el 2026-12-07).
- Campana del ring: `src/ReplicatedStorage/Config/Fight.lua` → `Sounds`.
- Cabello, caras y ropa del boxeador: IDs en `src/ReplicatedStorage/Config/Appearance.lua`.
