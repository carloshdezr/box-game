# Personaje del juego: candidato A repintado (2026-12-10)

Flujo usado para sacar el personaje actual (ver `docs/DECISIONES.md`, 2026-12-10). Los scripts usan una carpeta de trabajo `A` (variable `A` al inicio de cada uno); cámbiala por la tuya.

1. `dump.py <assetId> <salida.png>` y `dumpmesh.py <meshId> <salida.obj>`: bajan de Studio (EditableImage/EditableMesh, por MCP) las 15 texturas de color y mallas del candidato A. Sus IDs están en `docs/AVATARES_SUBIDOS.md`; las medidas, en `spec_A.json`.
2. `bake_maps.py` (Blender): hornea por pieza la posición y la normal 3D de cada texel (`bake/<Pieza>_pos.npy`, `_nor.npy`).
3. `paint.py` (+ `face.py`): repinta en 3D. Clasifica el color original, pinta la ropa estilo D con sombreado de dos tonos, dibuja la cara de la referencia y limpia el pelo con filtro 3D. Los bordes del short y de la bota se sacan por geometría. Sale `out/<Pieza>_color.png`.
4. `banda.py` (Blender): banda de la frente ajustada al cráneo. Exporta un GLB girado 180° porque el importador de Roblox lo gira.
5. `render_prev.py` (Blender): vistas de revisión (frente, lado, espalda, cara, piernas…).
6. Subida por Open Cloud (imágenes y modelo) desde `tools/lowpoly/exportar/candidatoA/`, que es la carpeta aprobada en Studio. Las IDs van en `ids.json`.
7. `generar_config.py spec_A.json ids.json proporciones.json`: escribe `src/ReplicatedStorage/Config/Character.lua` y `AparienciaBoxeadorA.model.json`.

`CharacterC_archivado.lua` es la configuración del personaje anterior (C). Para volver a él, cópiala a `Config/Character.lua` y borra la plantilla `BoxeadorPlantilla` en Studio.

## Repintado limpio y uniones (2026-12-12)

Orden para rehacer texturas y mallas (carpeta de trabajo en la variable `CARPETA_A`):
1. `CARPETA_A=<A> PYTHONPATH=tools/candidatoA python paint.py`: la sombra de dos tonos usa la normal suavizada en 3D (sin manchas en hombros y codos), quita motas, pinta en sombra lo que en reposo queda dentro de otra pieza, rellena fuera de las islas (sin costuras al reducir) y deja un parche liso por tapa de unión (`<A>/tapas_uv/`).
2. `python tapar_uniones.py <A>`: tapas de las uniones; usan los parches de `tapas_uv`.
3. `blender -b --factory-startup --python exportar_glb.py -- <A> <salida.glb>`: une piezas y tapas; las tapas llevan la normal de la piel de su orilla.
4. Subir el GLB (modelo) y las texturas reducidas a 1024 (`<Pieza>_color_v3.png`). Las IDs van en `ids_materiales.json`.
5. `materiales.py` solo si cambia la ropa de lugar (rugosidad y relieve).

