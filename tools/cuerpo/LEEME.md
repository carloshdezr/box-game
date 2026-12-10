# Brazos fuera del cuerpo: herramientas

- `molde.py <carpeta de mallas .obj> [salida]`: genera `src/ReplicatedStorage/Config/BodyShape.lua`, el campo de distancias (rejilla 20×20×20 por pieza) de torso, cadera, cabeza, muslos, piernas y pies, sacado de las mallas reales del personaje. Las mallas se bajan de Studio con `tools/candidatoA/dumpmesh.py` (EditableMesh → OBJ). Hay que rehacerlo si cambian las mallas del cuerpo (no si solo cambian las proporciones: el molde va en fracciones del tamaño de cada pieza). Solo usa numpy; tarda unos 3 minutos.
- `../review_body.luau`: se carga en Studio (Edit) con `python tools/studio_mcp.py luau Edit tools/review_body.luau` y deja `_G.BodyCheck`:
  - `run(nivel, {clips}, fix, desde, hasta)`: mide contra los vértices reales;
  - `pose(...)`: pone un modelo en una pose para capturas;
  - `clean()`: limpia.
- `medir.sh [true|false]`: mide las 25 animaciones de pelea en los 5 físicos (Mareo en 4 tramos). `true` = con la corrección del juego; `false` = sin ella (el «antes»).

Ajustes en `src/ReplicatedStorage/Config/BoxingMotion.lua`:
- `BodyClearance` y `ArmRadius`;
- `BodyBlendClips` y `BodyBlendWeights`;
- `Guard*` (guardia y cubrirse).

Receta del cuerpo: `tools/candidatoA/proporciones.json`; Character.lua se regenera con `generar_config.py`.
