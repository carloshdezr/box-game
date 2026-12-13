# Tres distribuciones de entrenamiento · 2026-12-13

Solo maquetas de circulación; ninguna aplicada. Conservan las 13 estaciones (3 costales, 3 peras, 3 cuerdas, 2 sacos dobles y 2 cuerdas de esquive). Rings y lobby siguen siendo destinos separados. Las capturas no representan techo, iluminación ni decoración finales. Piso de hule, ladrillo y tapetes existentes.

## 1. Circuito perimetral

Centro despejado; estaciones cerca del perímetro. Recorrido entre extremos más largo. Una cuerda secundaria ocupa el lateral derecho interior.

![Vista aérea](referencias/layout1_air.jpg)

![Nivel de jugador](referencias/layout1_walk.jpg)

## 2. Cuatro islas por stat

Fuerza al fondo izquierdo, Velocidad al fondo derecho, Stamina al frente izquierdo y Defensa al frente derecho. Pasillo central de 16 studs y cruce transversal amplio. Recomendada por ubicación fácil de aprender y menor sensación de fila interminable.

![Vista aérea](referencias/layout2_air.jpg)

![Nivel de jugador](referencias/layout2_walk.jpg)

## 3. Filas paralelas

Columnas por equipo y tres filas; Defensa en la columna exterior derecha. Ordenada y fácil de numerar, pero con pasillos secundarios más estrechos.

![Vista aérea](referencias/layout3_air.jpg)

![Nivel de jugador](referencias/layout3_walk.jpg)


## Reproducir las maquetas (IA, Edit)

Preparar las estaciones con `_G.layoutStations = require(game.ServerScriptService.Services.GymService).Build()`; ejecutar tools/preview_gym_layouts.lua con argumento 1, 2 o 3. Al terminar, retirar PreviewDistribucion y el GymFromRepo generado para la maqueta. No guardar/publicar el lugar ni editar Config.
