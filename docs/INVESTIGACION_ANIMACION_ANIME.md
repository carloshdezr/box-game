# Animación de pelea anime: investigación y aplicación

2026-12-13 · [codex]. Fuentes consultadas en internet; no se copiaron clips, imágenes ni sonidos de los juegos/anime. Las cifras de implementación son nuestras, no datos internos de UBG o Madhouse.

## Lo que ayuda a leer el golpe

Mariel Cartwright explica cómo una silueta clara, una preparación breve, poses sostenidas, smear y seguimiento pueden dar fuerza incluso con pocos cuadros. Distingue al enemigo, que debe avisar, del jugador, que necesita respuesta rápida. El hit stop mantiene a ambos personajes en el contacto; añadir interpolaciones uniformes no equivale a mejorar la animación. [GDC 2014, charla](https://gdcvault.com/play/1020575/) y [diapositivas, pp. 6–15, 21–27](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf).

Para Hajime no Ippo, Daniel Villa Gracia analiza líneas cinéticas que indican trayectoria y combinaciones de fases de movimiento. En el anime describe cómo planos más cercanos combinan esas líneas con deformaciones de miembros que se desplazan o reciben un impacto. Es análisis visual de la obra, no documentación de su producción. [Representación del movimiento en el manga y el anime, pp. 74–75](https://dialnet.unirioja.es/descarga/libro/735825.pdf#page=74).

La guía de la Universidad de Washington relaciona anticipación con movimiento previo opuesto, ease in/out con aceleración y frenado, y follow-through con partes del cuerpo que terminan en momentos distintos. Squash/stretch puede representarse mediante una pose comprimida y otra extendida; no obliga a deformar la malla. [Animation Principles](https://courses.cs.washington.edu/courses/cse458/24au/content/exercises/animation_principles.html).

UBG separa ligero, pesado, bloqueo, dash y finta en sus controles oficiales. Nuestro estudio previo de videos está en ANALISIS_UBG.md, con sus limitaciones y estimaciones. No se conocen sus algoritmos internos, ni se toman las cifras de ese estudio como reglas universales. [Página oficial de UBG](https://www.roblox.com/games/13621938427/untitled-boxing-game). Como material complementario queda [Eight Hit Stop Techniques, Masahiro Sakurai](https://www.youtube.com/watch?v=tycbMSjDDLg); el acceso web no proporcionó transcripción completa, por lo que no se atribuyen aquí ocho técnicas concretas al video.

## Traducción al juego

| Recurso | Ya existía | Ajuste aplicado |
|---|---|---|
| Poses fuertes | Clips de Mixamo + giro procedural | Jab torso 21°/cadera 10°, gancho 38°/20°, pesado 50°/28° |
| Anticipación | Curva ^1.7, carga .45 | Curva ^2.05, carga .56 y 60 % de preparación sostenida |
| Peso / seguimiento | Cadera y torso simultáneos | Cadera adelanta 18 ms; overshoot 10 % durante 35 ms; retorno 190 ms |
| Smear | Trail nativa por mano | Estela más ancha .65 studs y más corta .11 s; solo cerca del contacto |
| Impact frame | 70 ms, contraste 2.5 | 34 ms, contraste 1.8; dos tonos breves sin tapar tanto la acción |
| Hit stop | 65/120/150/35 ms | Se conserva por ligero/pesado/contra/bloqueado; pose de contacto confirmada en etapa audio |
| Cámara | Zoom y temblor | Pesado: roll 2.2°/pitch −1.1°; KO: roll 4°/pitch −2.5°, salida suave |

Todo en Config/Feel.lua; hit stop y sonido en Config/Combat.lua. Las mejoras se aplican encima de los clips existentes; no se generaron/subieron animaciones nuevas. Las duraciones de ataque, daño, alcance y ahorro de progreso no cambian.

## Límites de esta adaptación

Un plano de anime puede ocultar distancia, cambiar lente o sostener un instante durante segundos. En juego eso perjudicaría la defensa: no cortamos la cámara a otro lugar durante golpes normales, no ralentizamos el servidor y no ampliamos hitboxes con smears. Usamos compresión de postura y giro, no cambio de tamaño del cuerpo que altere colisiones. El enfoque de cámara es leve y se reduce en táctil mediante MobileScale; la cámara de intro y la de revisión tienen prioridad.

No se sumaron más partículas ni luces. Las estelas cosméticas deben acompañar al brazo activo, no encender ambas manos toda la preparación. Validación: compilar, revisar pose pesada antes/después con mismo encuadre, Play NPC y prueba móvil conjunta. Queda pendiente valoración manual de fluidez y fuerza; una captura fija no demuestra timing.
