# Análisis de Untitled Boxing Game (UBG) cuadro a cuadro

Fecha: 2026-12-09 · [claude]. Este documento sirve solo para estudiar ritmo y efectos. No se copió ningún archivo, animación, sonido ni imagen de UBG. Lo que se aplicó al juego está hecho por nosotros: animaciones de Mixamo con exageración procedural, materiales nativos y efectos de Roblox.

## Videos usados

Se descargaron con yt-dlp a una carpeta temporal fuera del repo y se borraron al terminar.

| # | Video | Para qué sirvió |
|---|---|---|
| 1 | https://www.youtube.com/watch?v=bAHGdpfkhls | Guía de Jwordz (433 s): ligero (m1), pesado (m2), contragolpe, esquive perfecto |
| 2 | https://www.youtube.com/watch?v=HwmOUgEntro | Esquives perfectos (198 s): pantalla gris |
| 3 | https://www.youtube.com/watch?v=CHkQKkaZi0Q | Todos los derribos/KO (290 s) |
| 4 | https://www.youtube.com/watch?v=UnHsmwyfKAc | Estilo básico (632 s): contexto general |

Método:
- ffmpeg a 30 fps, en tiras de 10 a 12 cuadros por fila (1 cuadro = 33 ms).
- Para hallar los momentos en gris: saturación media por cuadro (signalstats, 5 por segundo), buscando bajadas a menos del 45 % de la mediana.

**Limitación honesta:**
- Casi todos los clips usan la cámara detrás del hombro, no de lado. Los giros de torso y hombro se estimaron desde atrás.
- No encontré clips claros de bloqueo, gancho, uppercut ni esquive lateral aislados. Esos valores son estimados (se marcan como «est.»).
- Tampoco vi la pantalla al quedarse sin aire.

## Ligero (m1 / jab)

Video 1, t ≈ 66.2 s y 72–75 s.

| Fase | Cuadros (30 fps) | Qué se ve |
|---|---|---|
| Preparación | ~8 | El guante se echa atrás y el torso gira hacia el lado contrario (anticipación clara) |
| Golpe | 2–3 | El brazo sale de golpe, con una raya blanca corta detrás del guante |
| Impacto | 3–4 | Destello amarillo-blanco redondo sobre el rival; el rival se encoge |
| Regreso | ~6 | Rápido a la guardia |
| Total | ~20 (0.67 s) | Entre golpes encadenados: 20–30 cuadros |

Más:
- Giro de torso estimado en 15–20°.
- La cabeza baja un poco.
- Los pies casi no se mueven.

## Pesado (m2)

Video 1, t ≈ 109–113 s. Dos golpes medidos.

| Fase | Cuadros | Qué se ve |
|---|---|---|
| Preparación | 11–12 | Hombro muy atrás y torso girado (se ve la espalda); el guante se queda cargado |
| Golpe | 3–4 | Estela blanca grande y curva (arco del brazo) |
| Impacto | 4–5 | Explosión naranja-blanca grande que tapa al rival, y después humo/chispas unos 4 cuadros |
| Regreso | ~8 | El cuerpo vuelve a la guardia |
| Total | ~30 (1 s) | La guía lo llama «mucho más lento que m1», cierre de combo |

Más:
- Giro de torso estimado en 40–45°, con cadera.
- El rival retrocede visiblemente.

## Esquive perfecto

Video 2, t ≈ 11.6–13.6 s, y otros 30 momentos detectados por saturación.

| Fase | Cuadros | Qué se ve |
|---|---|---|
| Esquive | ~10–12 | El que esquiva se inclina o se mueve de lado; su cuerpo se pone blanco o plateado unos 6 cuadros (imagen fantasma) |
| Entrada al gris | 0 | Corte directo: la pantalla pasa a gris sin fundido |
| Gris | 18–27 (0.6–0.9 s; algunos más largos) | Casi sin color (el rival conserva un poco), más claro, el fondo lavado |
| Salida | 0–3 | Vuelve el color casi de golpe |

## Contragolpe

Video 1, t ≈ 304 s.
- Texto grande «COUNTER!».
- El golpe brilla.
- El destello es más grande que el del pesado.

## Recibir golpe

Videos 1 y 3.

| Tipo | Cuadros | Qué se ve |
|---|---|---|
| Ligero | 2–3 de sacudida y ~6 de regreso | La cabeza y el torso se van atrás un instante |
| Pesado | ~4 de sacudida y ~10 de regreso | Retroceso de un paso, cabeza muy atrás |
| Bloqueado (est.) | 2 | Los guantes tiemblan y hay un destello más chico |

## KO / derribo

Video 3, t ≈ 1.6–3 s.

| Fase | Cuadros | Qué se ve |
|---|---|---|
| Impacto final | ~10 | Explosión naranja/roja grande sobre el que cae |
| Caída | ~15 | Cae de espaldas o se dobla; la cámara se acerca |
| Texto | a los ~25 | «Down!» o «KO» estilizado, dorado |

## Gancho, uppercut, bloqueo, esquive lateral (est.)

No hay clips de lado. Valores estimados por coherencia con m1 y m2:

| Movimiento | Preparación | Golpe | Regreso | Giro torso | Notas |
|---|---|---|---|---|---|
| Gancho | ~8 | 2–3 | ~6 | 30–35° | Brazo en arco, poca extensión |
| Uppercut | ~9 | 3 | ~7 | 15–20° | El torso baja y luego sube, el hombro sube |
| Bloqueo | 2–3 al subir | — | — | — | Guantes a la cara, el torso se encorva |
| Esquive lateral | ~10 | — | — | — | Inclinación de 15–20° hacia el lado |

## Efectos de pantalla

| Momento | UBG | Nuestro (`Config/Feel.lua → Screen`) |
|---|---|---|
| Esquive perfecto | Gris de golpe (0.6–0.9 s) | Gris de golpe (−0.92 de saturación, contraste +0.22, tinte frío para quitar el sepia, viñeta) que dura 0.44 s, por la petición de 0.3–0.5 s; la cámara se acerca 2.5° |
| Esquive normal | (no hay gris) | Gris suave 0.26 s (−0.45), por la petición del dueño |
| Golpe fuerte que das | Destello grande sobre el rival | Destello mayor en el rival, más un destello leve de pantalla y la cámara se acerca 3.5° en 0.23 s |
| Golpe fuerte que recibes | Sacudida | Orillas rojizas, un poco de gris y la cámara se aleja 2° en 0.37 s |
| KO | Explosión, acercamiento, «Down!» | El remate que ya teníamos (cámara lenta, acercamiento, líneas), más un destello y gris fuerte 1.1 s |
| Sin aire | (no visto) | Desenfoque (ya estaba), más gris −0.55 y viñeta oscura 2.3 s |

## Comparación por movimiento: UBG contra nuestro

Medido en Play contra el NPC, con muestras por cuadro del giro de la articulación Waist y de la estela, y un video de Studio a 60 fps (tira en `referencias/revision-visual/r10_golpes_30fps.jpg`).

| Movimiento | UBG | Nuestro antes | Nuestro ahora |
|---|---|---|---|
| Jab | Prep. ~8, golpe 2–3, regreso ~6; giro ~15–20° | Clip lineal, sin giro extra, regreso con mezcla de 0.14 s | Se carga +7° en la prep., suelta hasta −17° de golpe (curva ^1.7), estela 0.12 s antes del impacto, regreso en ~0.1 s (curva rápida) |
| Recto | (como m1, más largo) | Lineal | Giro 26° y cadera 14°, hombro +0.42 adelante |
| Gancho | est. 30–35° | Lineal | Giro 34° y cadera 16° |
| Uppercut | est. torso abajo y arriba | Lineal | Se agacha durante la carga y se echa atrás 12°; hombro sube 0.3 |
| Pesado | Prep. 11–12, estela 3–4, explosión 4–5 | Clip con carga | Se carga −7° y suelta hasta +45° (medido), estela naranja, destello 3.2 (antes 2.6) |
| Cargado | (no visto) | Brazo atrás y brillo | Igual, más el giro del pesado al soltar |
| Esquives | Inclinación y fantasma blanco | Clip de Mixamo | Más inclinación (16° de lado, 18° atrás, 24° abajo, pico al 40 %); gris en pantalla |
| Bloqueo | est. sacudida de 2 cuadros | Clip | Sacudida de torso 6° en 0.2 s al recibir |
| Recibir | Cabeza atrás, retroceso | Clip de 0.6 s / 1.2 s | Cabeza atrás 18° (ligero) o 30° (pesado) en 35 ms; clip acortado a 0.45 s / 0.9 s; empuje 0.35 / 0.8 |
| KO | Explosión y «Down!» | Remate con cámara lenta | Más destello y gris |

Pausa, temblor y empuje (`Config/Combat.lua → Impact`, solo visual o de posición):

| Ajuste | Antes | Ahora |
|---|---|---|
| Pausa (ligero / pesado / contra / bloqueado) | 0.04 / 0.08 / 0.11 / 0.02 s | 0.05 / 0.10 / 0.13 / 0.03 s (UBG: el pesado se congela unos 3 cuadros) |
| Temblor | 0.14 s, tope 1.6 | 0.12 s, tope 1.9 (más seco) |
| Empuje | 0.3 / 0.6 / 0.8 / 0.2 | 0.35 / 0.8 / 1.0 / 0.25 |

No cambió: daño, energía, duración de cada golpe ni cuándo pega (el impacto sigue en `ImpactFraction` y lo decide el servidor), esquives ni guardia.
