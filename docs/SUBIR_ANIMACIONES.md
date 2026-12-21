# Animaciones para publicar · Box V1

## Lote del 21 de diciembre de 2026 · pendiente de aprobación

**48 movimientos, 240 archivos locales y 196 subidas propuestas** a zToT1x (usuario 5033842342, experiencia 10779249165). No se ha enviado ninguna solicitud de creación. [Lista exacta de archivos, destinos y sumas de comprobación](LOTE_ANIMACIONES.csv).

Cada clave de la tabla corresponde a `src/ReplicatedStorage/Config/Boxer.lua` → `AnimationIds.Clave[nivel]`. Es el destino previsto al integrar los IDs. Hoy el lector espera un número y Studio usa IDs temporales. Los niveles 1 a 5 son Flaco, Atlético, Marcado, Musculoso y Bestia. El nombre para Roblox es el del archivo sin la extensión, por ejemplo `Box_Jab_Flaco`.

| Clave | Uso | Subidas | Prioridad | Bucle | Duración en s |
|---|---|---:|---|---|---:|
| `Parado` | Reposo del boxeador | 5 | Movement | Sí | 2.400 |
| `Caminar` | Trote fuera del ring (Jogging) | 5 | Movement | Sí | 2.567 |
| `Correr` | Carrera de respaldo | 5 | Movement | Sí | 0.650 |
| `PasoBox` | Desplazamiento lateral en pelea | 5 | Movement | Sí | 1.033 |
| `PasoBoxAdelante` | Avance y retroceso en pelea | 5 | Movement | Sí | 0.933 |
| `CaminarPelea` | Paso de pelea alternativo registrado | 5 | Movement | Sí | 0.800 |
| `Guardia` | Postura de pelea relajada | 5 | Movement | Sí | 1.250 |
| `SubirGuardia` | Transición al levantar los brazos | 4 | Action | No | 0.450 |
| `BajarGuardia` | Transición al bajarlos | 4 | Action | No | 0.400 |
| `Bloqueo` | Cobertura con F | 5 | Movement | Sí | 1.250 |
| `CaminarBloqueo` | Pasos mientras se cubre | 5 | Movement | Sí | 0.800 |
| `Jab` | Golpe directo adelantado | 5 | Action | No | 0.400 |
| `Recto` | Directo de la combinación | 5 | Action | No | 0.480 |
| `Gancho` | Golpe lateral | 5 | Action | No | 0.520 |
| `Uppercut` | Golpe ascendente | 5 | Action | No | 0.620 |
| `Pesado` | Golpe fuerte | 5 | Action | No | 0.850 |
| `ContraIzq` | Contragolpe izquierdo | 5 | Action | No | 0.340 |
| `ContraDer` | Contragolpe derecho | 5 | Action | No | 0.340 |
| `EsquiveIzq` | Esquiva a la izquierda | 5 | Action2 | No | 0.320 |
| `EsquiveDer` | Esquiva a la derecha | 5 | Action2 | No | 0.320 |
| `EsquiveAtras` | Retrocede el torso | 5 | Action2 | No | 0.300 |
| `EsquiveAbajo` | Se agacha | 5 | Action2 | No | 0.300 |
| `GolpeLigero` | Reacción al impacto ligero | 5 | Action | No | 0.450 |
| `GolpeFuerte` | Reacción al impacto fuerte | 5 | Action | No | 0.900 |
| `Tambaleo` | Guardia rota o descubierto | 1 | Movement | Sí | 0.750 |
| `Tropiezo` | Pérdida de equilibrio registrada | 1 | Action | No | 1.300 |
| `Mareo` | Sin aire en pelea | 3 | Movement | Sí | 4.270 |
| `KO` | Caída a la lona | 5 | Movement | No | 1.870 |
| `Celebrar` | Celebración básica del ganador | 1 | Movement | Sí | 0.800 |
| `Cansado` | Recuperar aire en el gym | 1 | Movement | Sí | 2.000 |
| `CuerdaPose` | Postura de cuerda | 1 | Movement | Sí | 1.600 |
| `Salto` | Salto con cuerda | 1 | Action | No | 0.320 |
| `TropiezoCuerda` | Fallo al saltar | 1 | Action | No | 1.000 |
| `PeraPose` | Preparación para la pera | 1 | Movement | Sí | 1.200 |
| `PeraIzq` | Golpe izquierdo a la pera | 1 | Action | No | 0.260 |
| `PeraDer` | Golpe derecho a la pera | 1 | Action | No | 0.260 |
| `FestejoVictoria` | Victoria | 5 | Movement | Sí | 3.000 |
| `FestejoPuno` | Puño arriba y pose Saludo del boxeador | 5 | Movement | Sí | 2.500 |
| `FestejoMusculo` | Músculo y pose El retador | 5 | Movement | Sí | 3.000 |
| `FestejoOvacion` | Ovación y pose La estrella | 5 | Movement | Sí | 2.900 |
| `FestejoProvocacion` | Provocación y pose El campeón | 5 | Movement | Sí | 3.000 |
| `FestejoBaile` | Baile hip hop | 5 | Movement | Sí | 4.000 |
| `FestejoShuffle` | Shuffle | 5 | Movement | Sí | 4.000 |
| `FestejoMortal` | Mortal atrás | 5 | Movement | No | 2.167 |
| `FestejoPatada` | Patada giratoria | 5 | Movement | No | 1.467 |
| `FestejoSuperheroe` | Aterrizaje de superhéroe | 5 | Movement | No | 1.867 |
| `FestejoBreakdance` | Breakdance | 5 | Movement | Sí | 4.000 |
| `FestejoGiroCabeza` | Giro de cabeza | 5 | Movement | Sí | 2.567 |

## Qué se comparte

- 35 movimientos tienen cinco versiones. En SubirGuardia y BajarGuardia, Musculoso y Bestia comparten una. En Mareo, los tres primeros comparten una. Los diez movimientos de una sola subida sirven para todos. El CSV indica cada asignación.
- Las cuatro poses de entrada usan los festejos indicados arriba. Los efectos de entrada, auras y remates no registran secuencias nuevas. Las tarjetas de remate leen poses locales de Pesado, Uppercut, GanchoDer, Gancho, GolpeFuerte y UppercutDer. Las dos variantes Der de esas vistas se dibujan localmente sin requerir ID. Costal y práctica de esquives reutilizan el combate.
- El inventario incluye los respaldos que carga `BoxerKeyframes.Names`, aunque no se disparen en cada partida. Omite las 23 claves antiguas de banca, mancuernas, sentadilla, peso muerto, dominadas, abdominales, llanta y bicicleta retiradas del juego. Hay que añadir 15 claves al integrar los IDs (Caminar, los dos PasoBox y los doce festejos).

## Por qué se separan los físicos

En Studio, `tools/cuerpo/medir.sh true comparar` midió Guardia, Bloqueo, Jab, Pesado y EsquiveIzq. Se probaron los cinco físicos al inicio de cada nivel (1, 25, 75, 150 y 300 en cada stat). Se revisaron poses clave, puntos intermedios, pasos de 1/60 s y mezclas con Parado contra los vértices del personaje.

| Versión aplicada | Muestras con cruce / total | Jab de Flaco | Distancia mínima en ese jab |
|---|---:|---:|---:|
| Misma de Marcado en todos | 2 / 2550 | 2 / 90 | −0,017 studs, guante izquierdo en la cabeza |
| Propia del nivel | 0 / 2570 | 0 / 108 | +0,035 studs |

La corrección agrega cuadros cuando hace falta. La medición cubre esas cinco acciones. Falta probar el resto en movimiento y la variación de anchura por Fuerza dentro de cada nivel, incluido 500 o más. No se garantiza ausencia de cruces en todas las mezclas.

## Procedimiento para la IA

1. En el único Studio autorizado (111090309292395), Edit, verificar sincronización. Cargar `python tools/studio_mcp.py luau Edit tools/review_body.luau`, medir con Git Bash y ejecutar `python tools/studio_mcp.py export-animations`. Al terminar, ejecutar `_G.BodyCheck.clean()` en Edit. El antiguo prepare-animation-editor.lua exporta sin un físico y no sirve para este lote.
2. Studio crea cada KeyframeSequence con el cuerpo elegido y la serializa en binario. La vuelve a abrir y compara los tiempos, las poses, la interpolación, los marcadores, el bucle y la prioridad. Los .rbxm y lote.json quedan solo en tools/cuerpo/rbxm/ (ignorados por Git). Si se regeneran, revisar el nuevo CSV antes de subir.
3. **Esperar OK de Carlos**. Comprobar usuario y permisos asset:write y asset:read en Studio. No se necesita llave mientras funcione esta conexión. Verificar el hash de cada archivo. Usar open_cloud_invoke, POST /assets/v1/assets, campo request con el JSON de cada trabajo, fileContent de tipo model/x-rbxm, assetType Animation. Empezar con una sola animación del lote. Anotar el identificador de operación antes de seguir, consultar su resultado y registrar el ID definitivo. Ante una respuesta incierta, comprobar la operación antes de reintentar para evitar duplicados.
4. Con los IDs confirmados, adaptar BoxerAnimations para cargar el nivel de Fisico y cambiar todas las pistas que correspondan al crecer. Ajustar la precarga de FightIntro y validar que ninguna clave activa se quede en cero. Mantener la vista local de cosméticos.
5. El dueño publica la versión privada de prueba. En el cliente de Roblox comprobar el movimiento, bloqueo, golpes, esquives, gym, KO, festejos, entradas, rival y cambios de físico. Guardar capturas y anotar resultados. No se ha hecho esta prueba.

Referencias de Roblox: [Assets API y formato Animation](https://create.roblox.com/docs/cloud/guides/usage-assets) y [registro temporal](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider).
