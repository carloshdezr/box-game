# Rendimiento · 18 de diciembre de 2026

## 2026-12-18 · Segunda revisión del lobby y memoria

Studio visible, lugar 111090309292395. Versión anterior 7d2390b y revisión con duela, señalética física y guantes 3D. PC 1734 × 872 y Galaxy A06 simulado horizontal 705 × 338 en calidad 02. Las capturas se tomaron desde el spawn y con la caja básica abierta. [Comparación](propuestas-codex/comparacion.html#club).

| Perfil y escena | Cuadros antes/después | Media CPU ms antes/después | p95 CPU ms antes/después | MiB antes/después |
|---|---:|---:|---:|---:|
| PC lobby | 60 / 48 | 16.70 / 16.42 | 18.23 / 18.13 | 2107 / 2173 |
| PC cajas | 60 / 60 | 16.67 / 16.66 | 17.73 / 17.61 | 2124 / 2158 |
| Galaxy lobby | 59 / 56 | 16.50 / 16.56 | 18.23 / 19.15 | 2140 / 2116 |
| Galaxy cajas | 60 / 60 | 16.67 / 16.67 | 18.01 / 17.66 | 2139 / 2113 |

LibMP en cliente, contadores cpu_frame_time_microsec y frame_stats/basic/memory_used_bytes (id 7 en todas las muestras, dividido por 1 048 576). Hasta 60 cuadros recientes disponibles, p95 por rango más cercano y memoria de la última muestra. El contador homónimo del propio MicroProfiler (id 2, 34 MiB) se descartó. No se pudo quitar el límite de 60 FPS desde MCP. La lectura de FramerateCap falló por falta de la capacidad RobloxScript. La media incluye esperas y no equivale al coste de renderizado puro. No se modificaron ajustes externos de Studio.

| Lobby | FPS en 3 s antes/después | Piezas antes/después | Luces habilitadas antes/después |
|---|---:|---:|---:|
| PC | 60.0 / 59.7 | 3298 / 3365 | 93 / 98 |
| Galaxy | 60.0 / 60.0 | 3298 / 3365 | 83 / 88 |

Las piezas adicionales son sobre todo franjas, flechas y detalles visuales. Se eliminaron los anuncios apilados y las juntas del piso gris. Se usan los materiales existentes DuelaMadera y LadrilloViejo, con precarga específica para el lobby. La iluminación cálida cuesta cinco luces locales sin sombras adicionales. En PC la lectura del contador asset pasó de 129 a 118 MiB en el lobby. El contador shadowmap se mantuvo en 281 MiB. En el último arranque PC los guantes tardaron 3.88 s frente a 1.12 s en la pasada previa. No se atribuye esa variación a una causa única.

### Aislamiento de memoria en PC

Los 2423 MB de la revisión anterior no se repitieron de forma estable. Sin tocar el código, dos sesiones midieron 2107 y 2195 MiB. En la tabla principal, el lobby subió 66 MiB y la tienda 34 MiB. No se puede concluir que haya bajado la memoria total de PC al aparecer, ni explicar el pico histórico solo por el juego. El simulador tampoco representa el consumo de un teléfono físico.

Se repitió el recorrido Cajas → Probabilidades de Básica → Equipo (Guantes) → cerrar todo, dos veces por sesión. Mismo escenario nuevo, mismos datos en memoria. A usó Crates, StatsHUD y UIKit de 7d2390b y B los actuales, sincronizados desde el repo. Se restauró B en Studio.

| Tras cerrar | A vuelta 1 | A vuelta 2 | B vuelta 1 | B vuelta 2 |
|---|---:|---:|---:|---:|
| ViewportFrames de las tres ventanas | 73 | 73 | 0 | 0 |
| Descendientes de las tres ScreenGui | 6125 | 6125 | 233 | 233 |
| MicroProfiler MiB totales | 2041 | 2041 | 2152 | 2168 |
| Contador asset MiB | 143 | 143 | 141 | 141 |
| CPU media ms | 16.67 | 16.66 | 16.67 | 16.68 |
| CPU p95 ms | 18.04 | 17.99 | 17.97 | 18.25 |

La UI anterior conservaba 5 vistas de tienda, 43 de contenido y 25 de equipo, incluida la figura animada. Ocultar la ventana no desmontaba los modelos. Además UIKit retenía lienzos destruidos en su registro de escalas. Ahora se elimina cada referencia al redibujar, se detiene la figura y se limpian listas y vistas al cerrar. Quedan 49, 50 y 134 objetos de estructura respectivamente. Se evita construir Cajas antes de abrirla. La mejora comprobable son 5892 descendientes menos en la interfaz cerrada. No son 5892 objetos de crecimiento por vuelta. El total de Studio incluye memoria ajena a esas ventanas y el motor puede conservar recursos en caché. La prueba no demuestra una reducción del total. Para aislar la parte del motor falta repetir en cliente independiente, con el mismo nivel de calidad y sesiones largas.

## Antes · 762855c
| Perfil | Lugar | FPS | p95 ms | MB | Piezas | MeshParts | Sombras | Toque | Luces | Emisores/activos | LocalScripts |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| pc | lobby | 59.9 | 24 | 2258 | 3286 | 1038 | 1347 | 766 | 91 | 0/0 | 32 |
| pc | gym | 60.3 | 17.7 | 2317 | 2482 | 364 | 889 | 544 | 72 | 0/0 | 32 |
| pc | pelea | 60.2 | 18.6 | 2388 | 3390 | 1056 | 1415 | 819 | 91 | 6/0 | 32 |
| mov | lobby | 60.1 | 18.6 | 2469 | 3286 | 1038 | 1347 | 766 | 81 | 0/0 | 32 |
| mov | gym | 60 | 18 | 2444 | 1534 | 223 | 556 | 367 | 27 | 0/0 | 32 |
| mov | pelea | 60.1 | 18.1 | 2477 | 3390 | 1056 | 1415 | 819 | 91 | 3/0 | 32 |

Studio visible, Play con datos nuevos en memoria. PC 1734×872 y Galaxy A06 horizontal simulado 705×338, calidad 02. Muestras de 3 s de RenderStepped por zona, práctica contra NPC en Round. Memoria total del cliente en Studio. Conteos locales de Workspace según streaming (activo, radios 64/1024), luces habilitadas y scripts habilitados en jugador, Workspace y ReplicatedFirst, incluidos predeterminados. Un Script servidor. Cambia la carga al viajar, especialmente en gym. Primera observación de datos listos y guantes desde inicio simulado, PC 1.07/1.22 s, móvil 1.19/1.30 s. No mide conexión en frío.

MicroProfiler LibMP, 10 cuadros de pelea, medias inclusivas en ms que no se suman. PC/móvil Heartbeat 1.01/1.01, PreRender 0.77/0.69, física 0.42/0.42, RenderView 0.25/0.23. Para rendimiento de scripts se usaron etiquetas Script_ del perfil (55/54), sin lectura directa del panel Script Performance. Boxer 0.21/0.21, RingView 0.10/0.10, FightHUD 0.06/0.06. El simulador usa la GPU del PC. No acredita 30 FPS en un teléfono físico.

## Después · mismo recorrido

| Perfil | Lugar | FPS | p95 ms | MB | Piezas | MeshParts | Sombras | Toque | Luces | Emisores/activos | LocalScripts |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| pc | lobby | 60.3 | 19.3 | 2423 | 3298 | 1038 | 1153 | 764 | 93 | 0/0 | 32 |
| pc | gym | 60.1 | 18.9 | 2425 | 1558 | 243 | 297 | 216 | 33 | 0/0 | 32 |
| pc | pelea | 60.3 | 17.8 | 2409 | 3402 | 1056 | 1192 | 791 | 93 | 3/0 | 32 |
| mov | lobby | 60.3 | 19.4 | 2276 | 3298 | 1038 | 1153 | 764 | 83 | 0/0 | 32 |
| mov | gym | 60.3 | 17.9 | 2256 | 1558 | 243 | 297 | 216 | 29 | 0/0 | 32 |
| mov | pelea | 60.2 | 18.4 | 2254 | 3402 | 1056 | 1192 | 791 | 93 | 3/0 | 32 |

| Indicador | PC antes | PC después | Simulador antes | Simulador después |
|---|---:|---:|---:|---:|
| Datos listos (s) | 1.07 | 1.03 | 1.19 | 1.18 |
| Con guantes (s) | 1.22 | 1.13 | 1.30 | 1.29 |
| Heartbeat de juego (ms) | 1.01 | 0.94 | 1.01 | 0.99 |
| PreRender (ms) | 0.77 | 0.76 | 0.69 | 0.57 |
| Física (ms) | 0.42 | 0.39 | 0.42 | 0.36 |
| RenderView (ms) | 0.25 | 0.24 | 0.23 | 0.20 |
| Script_Boxer (ms) | 0.21 | 0.25 | 0.21 | 0.18 |
| Script_RingView (ms) | 0.10 | 0.12 | 0.10 | 0.03 |
| Script_FightHUD (ms) | 0.06 | 0.06 | 0.06 | 0.06 |
| Etiquetas Script_ | 55 | 62 | 54 | 53 |

El lobby de PC mejoró de 24 a 19.3 ms p95. El gym en PC pasó de 17.7 a 18.9 ms y la memoria subió 165 MB en el lobby de PC. No se observó una mejora general de memoria. En el simulador bajó de 2 477 a 2 254 MB durante el combate. Las ventanas de diez cuadros son demasiado breves para atribuir diferencias de centésimas de ms a un script.

## Qué cambió y qué no se puede concluir

- La carga se cronometra hasta datos listos y hasta la aparición de los guantes al aceptar la apariencia predeterminada. En un ensayo intermedio el segundo hito tardó 2.55 s en PC y 2.40 s en el simulador. El armado solicitaba la banda y las dos mallas de guante en serie. Ahora pide los moldes, la banda y el cuerpo en paralelo mientras se construye el escenario. Los moldes se comparten entre personajes. El estado de la caché de Roblox también influye.
- Escenario fijo con sombras selectivas y menos interacciones de física en adornos. Antes y después hay 1 038 MeshParts en el lobby. No se fusionaron en una malla única porque las gradas comparten mallas del R15, con poses y colores diferentes. Los espectadores llegan completos por streaming y el cliente oculta manos y pies a más de 54 studs con toque o 85 en PC. Es una reducción del detalle visible, no de la memoria de geometría.
- Las rutas y marcos añaden 12 piezas y hasta cuatro luces locales sin sombras. No se amplió el radio de streaming. El gym está a 1 600 studs del lobby. En dos pasadas de móvil después del cambio aparecieron 2 512 y 1 558 piezas en gym a igual espera. La descarga del lobby no es determinista. No atribuir la diferencia de memoria de una sola toma a una optimización.
- Se mantienen los atlas de 1 024 × 1 024 (HojaCajas, HojaMarcos, HojaPiezas) compartidos por varias vistas. La tira monta iconos cerca del área visible en vez de mantener 46 figuras vivas. No hay nueva subida de texturas ni recompresión de mapas PBR.
- FlipFX ya reutilizaba emisores. Se reciclan además hasta cuatro esferas de distorsión y una estela por boxeador, invalidada al cambiar el guante y destruida con el personaje. Por debajo de 34 FPS en ventanas de dos segundos se reduce la intensidad móvil al 55 % de su escala habitual y se omite la refracción. Se recupera sobre 44 FPS. No se forzó esa caída en el teléfono simulado.
- Consultas de cámara limitadas a 20 Hz en el mapa y 30 Hz en pelea, interpolación visual por cuadro. Los temporizadores de tienda actualizan el texto una vez por segundo mientras están visibles. Las notificaciones de atributos se agrupan y al cerrar la ruleta se libera la tira y su conexión de equipar. El envío de guardia ya compara el valor anterior, los golpes y esquives salen por acción. No se alteró ningún RemoteEvent ni se realizó una auditoría de tráfico de un servidor lleno.

### Límites de la muestra

Las etiquetas de scripts son tiempo inclusivo por cuadro, no el porcentaje de actividad de la ventana Script Performance. Los emisores de ráfaga pueden tener Enabled desactivado y emitir con Emit. Un p95 superior a 16.67 ms indica que no todos los cuadros cumplen el objetivo de 60 FPS. Faltan una sesión sostenida con más jugadores y un teléfono físico de gama baja.
