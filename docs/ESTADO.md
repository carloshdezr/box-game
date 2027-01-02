# Estado actual del proyecto

## Premios de comunidad · 2027-01-02 · [claude]
- [x] Códigos en Ajustes → CÓDIGOS (Config/Codigos.lua). «LANZAMIENTO» = 500 monedas hasta el 2027-01-16.
- [x] Premio del grupo listo (caja una vez, título «Miembro del Club», +10 % con tope x2), aviso de like sin premio.
- [ ] Falta el ID del grupo en Config/Comunidad.lua (con 0 el botón GRUPO no sale) y probarlo con una cuenta del grupo.

## Zona de espectadores con porras · 2026-12-28 · [claude]
- [x] Las bancas junto a los 8 rings son zona de espectadores: 48 asientos con aviso «Sentarse», letrero «ESPECTADORES» y «PUESTO DEL RING».
- [x] Panel de apoyo solo en la zona y sin pelear: porras de 5/10/15 R$ al ring que miras, con apoyo a rojo o azul. «Esperando la próxima pelea» si no hay pelea.
- [x] Puesto con los 4 festejos, x2 Monedas y pase VIP (productos existentes). En la zona no hay modo pelea.
- [x] Celular: botón chico «APOYAR» que abre las porras y se cierra solo (5 s o al comprar). Imágenes de producto en las porras y en el puesto (íconos ya subidos de cada producto).
- [x] Cámara de transmisión (2027-01-01): sentado en las bancas tu personaje se queda ahí y tu cámara es la tele del ring (tomas automáticas, acercamiento en golpes fuertes, KO en cámara lenta, ganador, letrero de round, corte en porras), marcador de tele arriba y botones CÁMARA / LEVANTARSE. 60 FPS.
- [x] Ajustes a la tele (2027-01-02): barra chica de porras en PC/tablet, barras de vida lisas, K.O. grande arriba con destello, tomas de hombro más abiertas.
- [ ] Probar la transmisión con 2 jugadores reales (Studio «Clientes y servidores» o el juego publicado): falta una pelea real vista desde la banca.
- [ ] Falta que Carlos lo pruebe con 2 jugadores y una compra de prueba real.

## Balance normal y físico Flaco · 2026-12-22 · [carlos-claude]
- [x] Todos (jugadores y Beto) con físico «Flaco», sin ensanche extra. Animaciones de Flaco: 0 cruces con el cuerpo.
- [x] Stats 250 / 250 / 100 / 250 (Fuerza, Velocidad, Stamina, Defensa). DamageScale 0.22, SpeedDivisor 1000 (golpes al 80 % de su animación).
- [x] Un golpe limpio quita ~1.4–4 de 100 de vida; KO ≈ 10 combos limpios; pelea pareja de 2 a 3 rounds.
- [ ] En PR (rama carlos/balance-normal). Falta que Carlos juegue contra alguien y diga si se siente parejo.

## Físico normal y Stamina 100 · 2026-12-22 · [carlos-claude]
- [x] Todos (jugadores y Beto) con el físico «Marcado» (escala 1, sin ensanche por Fuerza). Animaciones del nivel 3, 0 cruces con el cuerpo.
- [x] Stamina 100 para todos (Fuerza, Velocidad y Defensa siguen en 500): barra de energía de 150 (antes 350). Costos de golpes sin cambio.
- [x] Contador de práctica solo junto al costal, la pera, el saco doble o la cuerda de esquives (se esconde al alejarte o a los 3 s sin pegar).
- [ ] En PR (rama carlos/fisico-stamina). Falta que Carlos juegue una pelea de 3 rounds y diga si la energía se siente bien.

## Solo pelea (sin entrenamiento ni stats) · 2026-12-21 · [carlos-claude]
- [x] Stats fijas para todos (500, el máximo de Semi-Pro), también Beto. Físico fijo «Bestia» (solo estético, `Physique.Fijo`).
- [x] Rango por puntos de victorias PvP: 5/15/40/100/250 y bono de racha +1/+2/+5 a las 3/5/10. Beto y abandonos no cuentan. Nadie baja de rango.
- [x] HUD del lobby: rango, puntos al siguiente, racha y mejor racha. Resultado: bloque «TU RANGO» sin stats ganadas. Clasificación por victorias con mejor racha; tablero «MEJOR RACHA» en lugar de Fuerza.
- [x] Gym = práctica: contador de golpes, combo y esquives; cuerda de saltar y máquinas como decoración.
- [x] x2 Entrenamiento → x2 XP del pase (mismo ID). Misión de stats → racha de 3.
- [x] Ctrl solo actúa en la zona de box y gana al Shift Lock mientras el cursor está suelto. Fondos de rareza precargados.
- [ ] En PR (rama carlos/solo-pelea). Falta: probar Ctrl con teclado real con y sin Shift Lock; renombrar el producto en Roblox (la ventana de compra aún dice «x2 Entrenamiento»); publicar.

## Juego publicado cargando para siempre · 2026-12-21 · [carlos-claude]
- Workspace.StreamingIntegrityMode = Disabled (antes PauseOutsideLoadedArea congelaba al jugador en el juego publicado). Hay que volver a publicar.
- Arranque protegido por servicio, tope de carga de datos (50 s), personaje de respaldo y panel de errores solo para el dueño (ErroresDueno).

## Nombre: Jab Legends · 2026-12-21 · [carlos-claude]
- [x] «CLUB DE BOXEO» → «JAB LEGENDS» en ring, entrada, puertas y póster. «Club de campeones» se queda para el gimnasio.
- [x] Pantalla de carga propia con el ícono de Jab Legends (rbxassetid://70498266951458).
- [x] El nombre y el ícono de la página de Roblox los cambió Carlos a «Jab Legends».

## Cámara fija, portal de torneo y sala VIP de lujo · 2026-12-21 · [carlos-claude]
- [x] Cámara fija en pelea (PC y celular) como opción en Ajustes: APAGADA por defecto por decisión de Carlos.
- [x] Portal del modo torneo apagado al fondo de la zona de box. TORNEOS da el aviso «Los torneos llegan pronto».
- [x] Puerta al lobby de la sala VIP despejada (sin pilastras delante) y con portal de nogal y oro.
- [x] Volumen en curva (10 % ya suena bajo), canciones igualadas, nada arriba de 1; por defecto música 30 % y efectos 60 %.
- [ ] Música del lobby: 3 opciones con más energía en Ajustes («MÚSICA LOBBY»), falta que Carlos elija.
- [x] Sala VIP de lujo con alfombra al ring, vitrina, cofre grande y espejo con letreros. Ventanal y letrero sobre la entrada del lobby.
- [x] Guante Corona VIP subido y activo con su diseño propio. Hay que comprobar que se vea una vez que Roblox apruebe las imágenes.

## Zonas, paisaje y sala VIP · 2026-12-21 · [carlos-claude]
- [x] Letreros de zona arriba al centro, 1,5 s con desvanecido (box, gym y VIP).
- [x] Sin huecos detrás de paredes: pared alta box/plaza, vidrio esmerilado en las alas, zoom máximo 28.
- [x] Paisaje de ciudad alrededor del box y del gym, nubes y ventanas del gym con marcos. 60 FPS, 120 luces.
- [x] Sala VIP: cofre diario de 150, ring privado (Beto o amigos), espejo de prueba, guantes «Corona VIP» y aura dorada VIP, entrada de amigos.
- [ ] En PR (rama carlos/zonas-paisaje-vip). Faltan: prueba con un amigo real, medir memoria con Studio recién abierto y render del guante Corona VIP (necesita OK para subir).

## Animaciones integradas · 2026-12-21 · [codex]
- [x] [196 IDs aprobados](LOTE_ANIMACIONES.csv) en zToT1x. [48 movimientos con cinco físicos](SUBIR_ANIMACIONES.md). Precarga y reproducción verificadas en Studio. Modo de premios de prueba desactivado.
- [ ] Carlos publica en privado el lugar 111090309292395. Falta probar y capturar desde el cliente de Roblox. La fase permanece abierta.

## Seis rangos · 2026-12-21 · [claude]
- Hay 6 rangos en la configuración: Novato, Amateur, Semi-pro, Profesional, Campeón nacional y Campeón mundial.
- Pendiente: prueba en Studio de la etiqueta con los nombres largos y la lógica que sube de rango con puntos.

## Imágenes de festejos · 2026-12-20 · [codex]
- [x] Mortal atrás, Breakdance, Giro de cabeza y Ovación en [arte de temporada](referencias/arte/temporada/). Cuatro PNG transparentes de 512 × 512 revisados sobre dos fondos. Carlos hará la carga en Roblox.

## Compras con Robux · 2026-12-20 · [codex]
- [x] [15 IDs de Box V1](IDS_ROBUX.md) configurados y verificados contra Roblox. Siete compras de prueba entregadas una vez al repetir recibos. Acceso VIP y multiplicador x2 comprobados con pases existentes.
- [x] Player Emulator con región NL y restricción activada manualmente. Las tres cajas desaparecen y el servidor rechaza su apertura.
- [ ] Siguiente prueba manual con una cuenta sin VIP ni x2 para verificar la primera compra de ambos en Studio. Sigue pendiente la declaración de cajas pagadas en [PUBLICAR.md](PUBLICAR.md).

## Interfaz del Club · 2026-12-20 · [carlos-codex]

- [x] Aplicar los acabados del HUD aprobado a las ventanas del juego, las acciones y los avisos sin cambiar contenido, precios o reglas. Igualar el tamaño de las cuatro etiquetas de stats.
- [x] Comparar las vistas de PC y del simulador móvil con el commit 22e0efd. [Galería del Club](propuestas-codex/ui-club/comparacion.html).
- [ ] Revisión manual del dueño en teléfono y PC. El criterio es que los textos se lean, las pestañas conserven la selección y se pueda jugar con los controles táctiles sin que la decoración tape acciones. El diálogo nativo de pago no se modificó ni se hizo una compra real.

## HUD del Club · 2026-12-20 · [codex]

- [x] Integrar las 16 insignias aprobadas, la distribución 3 sin rótulo central y la cabecera de las cuatro ventanas. [Comparación en Play](propuestas-codex/hud-nuevo/comparacion.html).
- [x] El dueño aprobó los acabados. Se limpió y publicó la hoja dorada y se publicaron los dos iconos nuevos. Comprobado en Play sin herramienta local.
- [x] HUD compacto en PC y controles de mayor altura en celular. [Antes, después y referencia](propuestas-codex/hud-nuevo/comparacion.html).
- **Criterio pendiente**. El dueño confirma la legibilidad del HUD completo, el acceso a los botones y el espacio táctil en su teléfono. La fase sigue abierta.

## Equipo, insignias y perfil de pruebas · 2026-12-20 · [codex]

- [x] [Comparación de Equipo con datos de zToT1x](revision-equipo/index.html). 24 tarjetas con render único. Sin visores de guante en la cuadrícula. Prueba en PC y Galaxy A06 simulado.
- [x] 14 iconos subidos y conectados. Modo de propietario activo en Studio. Desactivar antes de publicar según [PUBLICAR](PUBLICAR.md).
- [ ] Elegir entre [tres HUD locales](propuestas-codex/hud-nuevo/README.md) y revisar [cuerda y guante](referencias/arte/insignias/RevisionCuerdaGuante.png). No se aplicó ningún HUD nuevo. Pendiente revisión manual del dueño.

## Revisión de interfaz y mezcla · 2026-12-20 · [codex]
- [x] Revisión visual de [29 vistas en PC y Galaxy A06 simulado](revision-20/index.html), incluidos Equipo, Torneos, avisos, tienda, pelea y resultado. Pruebas con perfiles temporales.
- [x] Equipo conserva el personaje al cambiar de guante. Cámara y pose alrededor de 60 actualizaciones/s en Play. Detector de alfa y recorte en herramientas de revisión.
- [x] Música, ambiente y volumen separado desde Ajustes. El servidor acepta preferencias válidas y rechaza valores fuera de rango.
- [ ] Falta aprobar [la hoja de Blender](revision-20/ICONOS.md) antes de subirla. Probar la mezcla de oído y recuperar los valores tras reconectar con un perfil persistente. Falta el recorrido manual en dispositivo físico y PvP real.
- Sigue el aviso previo del asset 203785492. Ninguna fase se cierra con esta prueba.

## Muebles de Blender y guantes con render · 2026-12-20 · [claude]
- [x] 8 muebles subidos y puestos (86 en el mapa): sin girar ni flotar. Piezas −187, sombras −52, FPS igual (60).
- [x] Guantes con render de Blender y aura en equipo, cajas, pase, ruleta y premio. EQUIPADO dentro de la tarjeta.
- [x] `revisar_ui.sh pelea`: 0 hallazgos.

## Sin barritas //, jade y banner subidos · 2026-12-20 · [claude]
- [x] Ninguna barrita // en tienda, pase, VS ni resultado; los textos ocupan su lugar. Fuente y recuadros sin cambios (decisión de Carlos).
- [x] jade_t1 (ícono y textura) y banner v3 del pase subidos y en uso.
- [x] `revisar_ui.sh pelea`: 0 hallazgos.
- [x] Muebles subidos el 2026-12-20 (ver arriba).

## Revisión automática de UI, tienda precargada y hoja de estilos · 2026-12-20 · [claude]
- [x] Panel de stats, corona y botón GYM sin nada encimado ni fuera del panel.
- [x] `bash tools/revisar_ui.sh [pelea]`: 23 pantallas × PC, tablet y celular. Resultado: 0 hallazgos en 69 pantallas. Se corre antes de cada commit de UI.
- [x] Arreglados: moneda fuera de su píldora, VS y resultado bajo la muesca del celular, menú visible detrás del VS, panel de stats que no volvía tras pelear y «ROUND 1» que se quedaba en el lobby tras revancha.
- [x] Tienda precargada al entrar y armada una sola vez. Primera apertura: Cajas 385 → 104 ms, Temporada 341 → 49 ms. Indicador de carga si se abre antes.
- [x] Fuentes y recuadros: se quedan los actuales (Carlos, 2026-12-20).
- [x] OK dados: jade_t1, banner v3 y muebles (ver arriba).

## Ruleta, muebles e íconos de Blender · 2026-12-19 · [claude]
- [x] 13 imágenes del pase subidas y en uso (monedas, escudo, misiones y festejos).
- [x] Ruleta: apertura con la caja de Blender, fondo oscuro con la luz de la caja, borde de rareza y ganadora que crece.
- [x] Puesto del lobby con los mismos renders de caja de la tienda.
- [x] 0 elementos encimados en PC y celular (GYM, menú al boxear, aviso de cursor y botón de saltar).
- [x] Cuerdas rojo, blanco y azul sin neón.
- [x] Muebles (8) e íconos del HUD (4) hechos en Blender, con código listo y respaldo de bloques.
- [ ] Subir con OK la hoja `docs/referencias/hoja-ok-2026-12-19.jpg` (33 imágenes y 8 modelos) y poner los ids.

## Pase de temporada rehecho · 2026-12-19 · [claude]
- [x] TEMPORADA como `objetivo-pase.png`: banner, camino de 5 en 5 con celdas grandes y misiones en columna. Nada se corta en PC ni en celular.
- [x] Una sola moneda (estrella) en todo el juego.
- [x] Abre en 21–28 ms (antes 61–87). Las celdas se reúsan y las imágenes del pase se precargan al entrar.
- [ ] Subir los 15 renders de Blender (`docs/referencias/arte/temporada/`) cuando Carlos dé el OK, y poner sus ids en `TiendaArte.Temporada`.

## Estilo claro, avatar real y tienda v3 · 2026-12-19 · [claude]
- [x] Paredes blancas y pisos oscuros en todo el edificio. Rings de neón, tableros con neón y luz propia, y luz clara con Bloom suave. Rendimiento igual o mejor (60 FPS, 121 luces).
- [x] Avatar real de Roblox en la pantalla VS, en los retratos de las barras y en el festejo del resultado. Hay retrato de reserva.
- [x] Tienda rehecha como el objetivo v2, con el mismo estilo en Ofertas, Pases y Temporada.
- [x] Resultado sin el HUD ni el joystick, con los 4 stats y el aviso del límite del día.
- [x] Sparring: las 3 primeras peleas del día dan de 3 a 5 puntos.
- [x] Puerta VIP doble de madera y Leyenda roja oscura.
- [x] Renders de Blender subidos y en la tienda. VS con los dos de pies a cabeza; resultado con Puño arriba en festejos acrobáticos e íconos de cada stat.
- [ ] Probar PvP con dos jugadores.

## Detalles del lobby, stats por pelear y resultado · 2026-12-18 · [claude]
- [x] Detalles del lobby: cajas como las de la interfaz, guantes reales, tendero visible, puerta VIP oscura y elegante, máquinas de bebidas con botellas y tableros libres del panel de stats. [Capturas](propuestas-codex/comparacion.html#detalles).
- [x] Stats por pelear calculados en el servidor, con topes por día y por rango ([ECONOMIA](ECONOMIA.md)).
- [x] Pantalla de resultado nueva al estilo VS con REVANCHA y SALIR, probada en PC y celular.
- [x] Arreglado el final de la pelea: cámara limpia, reloj congelado y KO dentro del ring.
- [ ] Falta probar PvP con dos jugadores (revancha de los dos y abandono) y que Carlos revise los números de stats.

## Lobby final · 2026-12-18 · [claude]
- [x] Lobby con el [plano final](propuestas-codex/plano-final.png): spawn de frente al arco de los rings, 3 tableros de clasificación a la izquierda, puesto de la tienda con tendero a la derecha (se abre al acercarte), gym y sala VIP como puertas a los lados. Sin flechas ni caminos de color. Colores del lobby de 8a5d19f. [Capturas](propuestas-codex/comparacion.html#final).
- [x] Probado en Play con datos en memoria: gym ida y vuelta, sala VIP entrar y salir. 4136 piezas y 121 luces (antes 4402 y 125), 59.8 FPS en PC.
- [ ] La tabla Fuerza se llena conforme entren jugadores con datos reales. Falta que Carlos lo camine en Studio.

## Plaza M2 y estilo único · 2026-12-18 · [claude]
- [x] [Guía de estilo única](GUIA_ESTILO_MAPA.md) aplicada a lobby, rings y gym: duela, ladrillo viejo y luz ámbar. Ya no hay luz fría.
- [x] Lobby con el plano M2: plaza compacta, medallón, 5 arcos en abanico visibles desde el spawn, caminos rectos sin cruces y cuartos con interior detrás de cada arco. Decoración pegada a los muros. [Capturas de PC y celular](propuestas-codex/comparacion.html#plaza).
- [x] Menos piezas, sombras y luces que antes (4513→4402, 1356→1291, 131→125); 59.8 FPS en PC antes y después.
- [ ] Falta que Carlos lo camine en Studio: atravesar el portal del gym y la puerta VIP, volver de VIP y revisar los colores de los marcos.

## Lobby y tienda · 2026-12-18 · [codex]
- [x] [Capturas de PC y móvil](propuestas-codex/comparacion.html#club). Muestras de guantes con el modelo real, entradas con señal física, flechas y duela. Menú móvil en dos columnas, nombre y stats compactos. Festejo conserva su acción en un botón de texto.
- [x] Los 73 visores que quedaban ocultos se liberan al cerrar. Ver [mediciones de CPU y memoria](OPTIMIZACION.md).
- [ ] No se confirmó una reducción sostenida de la memoria global en PC. Siguiente paso en cliente independiente y teléfono físico. Pendientes de validación manual la navegación, los controles y la legibilidad en otras proporciones de pantalla.

## Rendimiento y revisión visual · 2026-12-18 · [codex]
- [x] Mediciones en [OPTIMIZACION](OPTIMIZACION.md) y [comparativa de Studio](propuestas-codex/comparacion.html#rendimiento). En Play corto contra Beto, 60.3 FPS en PC y 60.2 FPS en el simulador Galaxy A06. Se mantienen los radios de streaming.
- [x] Ruleta con vistas por objeto, pase con treinta premios en cada camino y navegación por páginas. Se conservan niveles completados, precios y reglas de pelea. Señales del lobby y portales sobre la distribución actual.
- [ ] Sigue abierta la validación manual. Siguiente paso en teléfono físico de gama baja con el pase, varias cajas, trayecto al gym y pelea completa. Perfilar memoria en PC y eventos de una sala llena. No hay garantía de 60 FPS constantes ni prueba de hardware móvil. Sigue el aviso 203785492.

## Interfaz original · 2026-12-18 · [codex]
- [x] VS y tienda según objetivos de Carlos. Pulido del lobby, pelea, clasificación, equipo y pestañas de la tienda con UIKit. [Comparativa de nueve pantallas en PC y celular](propuestas-codex/comparacion.html).
- [x] Play en 111090309292395 con datos temporales, VS contra Beto, regreso de cámara, selector de cajas y contenido por premio. Las restricciones regionales se comprobaron simulando los atributos de presentación del cliente. El emulador de países y las compras reales siguen pendientes.
- [ ] Revisión manual de Carlos. Criterio de aceptación visual pendiente de comparar encuadre, guardia, legibilidad y tamaño de botones en teléfono real. Las imágenes de algunas hojas de Roblox aún tardan o faltan en Studio. Se mantienen respaldos locales. No hay medición objetiva de similitud porcentual.
- Siguiente paso: probar con dos personas las tarjetas de victorias y racha, la opción Saltar y la vuelta a la cámara habitual. Mapa y mecánicas sin cambios.

## Entrada, VS y pase · 2026-12-18 · [codex]
- [x] Carga de mallas en paralelo, vista del club mientras llega el personaje, materiales en segundo plano y respaldo de paneles durante la descarga. Preparación de animaciones de Studio distribuida entre cuadros. VS con ambos retratos contra Beto. PASE T1 abre Temporada desde el lobby. Camino gratis comprobado con IDs en cero.
- [x] [Comparativa y pruebas](propuestas-codex/index.html) en PC y simulador móvil, tres mapas y dos estilos sin aplicar, [maquetas navegables](maquetas-ui-codex/index.html).
- [x] Carlos descartó U1, U2 y la mezcla. Mapa aplazado, queda la distribución actual.
- [ ] Prueba manual con cuenta habitual y caché fría. Verificar aparición de las texturas e iconos, VS y pase en teléfono real. Algunas hojas no terminaron de cargar en Studio. Sigue el aviso previo de 203785492. No se garantiza el club completo a 1 s desde Play.

## Monetización · 2026-12-18 · [claude]
- [x] Compras hormiga, pases VIP y x2, pase de temporada T1 (30 niveles, misiones diarias) y tienda con 4 pestañas. Probado en Play y en celular.
- [x] Reglas de Roblox: recibos que se entregan una sola vez, caja básica oculta por PolicyService si las monedas se pueden comprar, probabilidades visibles.
- [x] Productos, pases y prueba de restricción regional en Studio (20 dic).
- [ ] Llenar el cuestionario de madurez antes de publicar.
- [ ] Decidir si se queda x2 Entrenamiento (ver DECISIONES).

## Interfaz v2 (revisión UX y maquetas) · 2026-12-18 · [claude]
- [x] [Revisión como jugador nuevo](maquetas-ui-v2/REVISION_UX.md): 28 problemas en PC y celular.
- [x] [Maquetas v2 con antes/después](maquetas-ui-v2/index.html): 8 pantallas en PC y celular, más [respuesta al tocar](maquetas-ui-v2/interacciones.html).
- [ ] Esperar la aprobación de Carlos. No aplicar nada al juego antes.

## Vuelta a la UI y mapa anteriores · 2026-12-17 · [claude]
- [x] Revertidos con git revert el mapa (fcad5e0) y la UI de pelea B (7b14725, 9775b7f, 5004331, f5e84b1); se queda la silueta de guantes (19468fb). Probado en Play sin errores ([capturas](capturas/v7/revert_pelea.jpg)).

## Interfaz de pelea B · 2026-12-17 · [codex]
- [x] Comparativas de barras en [PC](maquetas-ui-b/barras/pc.png) y [celular](maquetas-ui-b/barras/celular.png). [Maqueta animada](maquetas-ui-b/barras/index.html).
- [ ] Esperar la elección de Carlos. Después implementar HUD de pelea, VS y resultado, probar contra el NPC y comparar en ambos formatos. Mantener la tienda A y las demás pantallas actuales.

## Recta final · 2026-12-17 · [codex]
- [x] [Guantes antes y después](REVISION_GUANTES.html). Revisados 23 de frente, perfil y durante el jab. Comunes y raros sin piezas de adorno.
- [x] [Lobby antes y después](REVISION_LOBBY.html). Tienda izquierda y tabla derecha al aparecer. Pasillo a práctica y tapetes, rutas laterales a gym y torneos. Prompts activos en Play táctil y traslado al gym confirmado. Torneos sigue en preparación.
- [x] [UI B y 16 capturas Playwright](maquetas-ui-b/LEEME.md). Solo propuesta, sin integración.
- [ ] Revisión manual pendiente. Verificar en móvil físico la lectura desde el spawn, las cuatro interacciones y los golpes en movimiento antes de elegir interfaz.

## Guantes, efectos, optimización, clasificación y torneos · 2026-12-17 · [claude]
- [x] 1. Los 23 guantes distintos en forma y material ([antes/después](capturas/v7/guantes23_antes_despues.jpg), [personaje](capturas/v7/guantes_personaje.jpg)).
- [x] 2. Guante de Plasma más cerca de la referencia ([antes/después](capturas/v7/plasma_antes_despues.jpg)); auras ya estaban.
- [x] 3. Optimización medida A/B: en PC con 5 Míticos el peor 5 % pasa de 47 a 56 fps; sombras 35 → 5; texturas 154 → 129 MB; partículas en celular −32 % (tabla en la bitácora).
- [x] 4. Clasificación con pestañas Victorias / Rango / Racha, top 50 y tu posición; tablero del lobby con el mismo estilo ([capturas](capturas/v7/clasificacion_torneos_pc.jpg)).
- [x] 5. Botón y ventana Torneos «PRÓXIMAMENTE» ([celular](capturas/v7/clasificacion_torneos_celular.jpg)).
- [ ] Falta de Carlos: revisar quién jugó con los datos reales entre el 15 y el 17/12 (ver bitácora), probar en teléfono real y activar Team Create si quiere modelos SLIM a distancia.

## Recta final antes de publicar · 2026-12-15 · [claude]
- [x] 1. Efectos de guante solo entre puño y codo ([23 guantes](capturas/v7/guantes_23.jpg), [de cerca](capturas/v7/guantes_cerca.jpg)).
- [x] 2. Efectos más cerca de las referencias ([auras](capturas/v7/vs_auras.jpg), [impactos](capturas/v7/impactos.jpg), [remates](capturas/v7/remates.jpg)).
- [x] 3. Luz de mañana fría ([opciones](capturas/v7/luz_opciones.jpg), [antes/después](capturas/v7/luz_antes_despues.jpg)). 60 fps en el simulador de celular.
- [x] 4. Interfaz según las maquetas ([PC](capturas/v7/ui_pc.jpg), [celular](capturas/v7/ui_celular.jpg), [otras pantallas](capturas/v7/ui_otras.jpg)).
- [x] 5. Gráficos más definidos ([rings y público](capturas/v7/graf_rings.jpg), [recepción](capturas/v7/graf_lobby.jpg)).
- [x] 6. Revisión final como jugador nuevo, PC y celular simulado ([capturas](capturas/v7/revision_final.jpg)). 0 errores, 60 fps.
- [ ] Falta de Carlos: probar en teléfono real, juzgar la dificultad de Beto, escuchar los sonidos Míticos y crear los productos de las cajas de Robux.

## Escala de rarezas y luz fría · 2026-12-15 · [claude]
- [x] Guantes, auras, entradas, festejos y remates suben de nivel con la rareza ([guantes](capturas/v6/rarezas_guantes.jpg), [guante y aura](capturas/v6/rarezas_guante_y_aura.jpg), [de lejos](capturas/v6/rarezas_de_lejos.jpg)).
- [x] Aura morada sin humo negro ([antes/después](capturas/v6/aura_morada_antes_despues.jpg)).
- [x] Luz de día blanca azulada, casi el mismo brillo ([antes/después](capturas/v6/luz_antes_despues.jpg)).
- [x] 60 fps en el simulador de celular con dos Míticos peleando.
- [ ] Falta que Carlos escuche los 3 sonidos de impacto Mítico y probar en un teléfono real.

## Pulido contra las referencias (5 etapas) · 2026-12-14 · [claude]
- [x] 1. Personaje: pelo comprobado, cinturón nuevo y bordes limpios ([antes/después](capturas/v5/personaje_antes_despues.jpg)).
- [x] 2. VFX de guantes, auras y golpes: motor nuevo `Energia` ([auras](capturas/v5/vs_auras.jpg), [guante](capturas/v5/vs_guante_plasma.jpg), [golpe](capturas/v5/golpe_pesado_plasma.jpg)). 60 fps en el simulador de celular.
- [ ] 3. Sonidos: panel con botones listo; los 10 nuevos [están elegidos](SONIDOS_CANDIDATOS.md), falta que Carlos conecte su cuenta gratis y elija.
- [ ] 4. Interfaz: [maquetas hechas](maquetas-ui/index.html), aprobadas y aplicadas (ver recta final 4).
- [x] 5. Gráficos generales: ambiente del mapa (cálido; la luz cambió a fría después) ([antes/después](capturas/v5/mapa_antes_despues.jpg), [contra la referencia](capturas/v5/vs_gym.jpg)). 60 fps en el simulador de celular.

## Temas de guantes y auras · 2026-12-14 · [codex]
- [x] 23 guantes y ocho auras con efecto. [Comparador de 62 capturas](REVISION_TEMAS.html). En el ring se pausó la IA para las fotos. La postura varía entre tomas.
- [x] Play en Studio. Creación de vistas 3D de todo el catálogo de guantes y auras, ejecución local de 23 impactos, práctica con Beto en simulador táctil a 750 × 381 y 60 FPS de media en 5 s.
- [ ] Revisión manual abierta. Verificar tienda, inventario e impactos en teléfono real a 45+ FPS. Las vistas ampliadas simplifican las partículas. Las grietas son trazos sobre la malla y el dragón es una silueta de fuego estilizada.

## Auras en espiral · 2026-12-14 · [codex]
- [x] Cinco rarezas y blanca neutra. Capturas de lobby y ring en [Revisión de auras](REVISION_AURAS.html). En Play se comprobó el cambio local de las seis variantes y la retirada del efecto.
- [x] Simulador táctil de Studio con dos míticas frente a Beto, 750 × 381 durante 5 s, 60 FPS de media y p95 de 17,96 ms por cuadro.
- [ ] Sigue abierta la revisión visual. Probar Equipo → Auras, girar la cámara y comprobar la fluidez en un teléfono real. Los trazos son más geométricos que la referencia.

## Efectos v4: look serio y aura alrededor · 2026-12-14 · [claude]
- **Look menos brillante y saturado**: luz un poco más fría y sin reflejos. Elegí uno de 3 ajustes probados; Carlos puede pedir otro.
- **Aura en anillo alrededor del cuerpo**: se ve de lado, de espalda, desde arriba y de frente.
- **Aura y efectos de guante pegados a su pieza**: ya no se quedan atrás al caminar, correr, golpear o esquivar.
- **Efectos de guante blanquecinos**, detrás del guante.
- 60 fps en el iPhone simulado. Datos de Carlos sin cambios: 276 monedas, 15 victorias.

## Efectos v3 de anime de pelea · 2026-12-14 · [claude]
- **Sincronía**: el efecto de golpe ahora lo crea cada cliente pegado al guante, en el cuadro exacto del contacto de la animación. Ya no sale atrás del guante.
- **Agujas de pantalla** en pesado, contragolpe y KO (más en el KO).
- **Smear del brazo**: copias blancas del guante y del brazo en los golpes.
- **Destello de impacto**: núcleo cegador con rayos largos y finos.
- **Auras de llamas altas y puntiagudas**, con núcleo blanco, orilla de color y rayitos. Los guantes Legendario y Mítico también llevan aura.
- **Sombras más duras.**
- 60 fps en el iPhone simulado. Datos de Carlos sin cambios: 276 monedas, 15 victorias.

## Efectos de anime v2 (filosos) · 2026-12-14 · [claude]
- **Golpes y KO**: 12 hojas nuevas con bordes duros, en blanco y gris.
  - Líneas de aire en cada golpe.
  - Estrella afilada, onda nítida y chispas finas al conectar.
  - Pesado y contragolpe: además polvo, grietas en la lona y una distorsión breve.
  - KO: más chico que antes y sin la bola roja; anillo grande, polvo, líneas y cuadro de impacto blanco y negro.
- **Guantes y auras** en el mismo estilo: llamas con picos, rayos finos y destellos de 4 puntas. El color del guante queda solo en la orilla; el resto es blanco.
- 60 fps en el iPhone simulado durante una pelea con todos los efectos.
- Datos de Carlos sin cambios: 276 monedas y 15 victorias. La sala de sonidos (F7) sigue esperando su número.

## Efectos de anime propios y escena menos pesada · 2026-12-14 · [claude]
- **Efectos de golpe**: dibujados por código (`tools/vfx/flipbooks.py`), en blanco con contorno y teñidos por golpe y guante:
  - impacto con rayos, onda en anillo, corte de aire al lanzar pesados y contragolpes, chispas y destello de KO.
  - Pesado y contragolpe ya se distinguen del ligero.
- **Escena**:
  - Paleta de 3 colores (rojo, pizarra, arena) y fondo más oscuro.
  - Mitad de banderines y letreros de 197 a 88.
  - Sombras solo en el ring donde estás (máx. 5 luces).
- 60 fps en el iPhone simulado, en lobby y en pelea.
- Sala de sonidos (F7) sin cambios: falta que Carlos elija la tecla.
- Datos de Carlos: 276 monedas, 15 victorias, 48/36/12/5, guante galaxia. Sin cambios: las +40 de una prueba se regresaron.

## Opciones de salto visual · 2026-12-14 · [claude]
- docs/OPCIONES_SALTO_VISUAL.md: 5 paquetes de VFX (sin aplicar), sala de sonidos (F7 en Studio), análisis de la escena pesada con propuestas.
- docs/ENCARGO_PERSONAJE.md: brief listo para contratar al modelador.
- Esperando elección de Carlos: sonido de golpe, paquete de VFX y qué simplificaciones aplicar.

## Estilo nítido · 2026-12-13 · [claude]
- **Efectos de guante estilo anime**, sin humo ni luces. Cada rareza tiene su forma:
  - Épico: rayitos.
  - Legendario: estrellas que giran.
  - Mítico: llamas en guante y brazo.
- **Post-proceso limpio**: bloom casi apagado, sin bruma, más contraste.
- 60 fps en el celular simulado.
- `rojo build` del proyecto completo ya funciona.

## Texturas PBR y remates · 2026-12-13 · [claude]
- **Texturas PBR**:
  - Seis MaterialVariants de ambientCG (CC0) reemplazan hule, concreto, ladrillo, duela, tela y cuero en todo el juego.
  - IDs en RECURSOS_USADOS.
  - 60 fps en el celular simulado.
  - Para publicar hay que incluir `src/MaterialService` (Rojo) en el lugar.
- **Remates**: silueta distinta por forma (golpe y destello propios).
- **Pendientes de la etapa anterior siguen igual**: prueba PvP con 2–3 jugadores en Team Test.
- Datos de Carlos: monedas 1,169 (cambió entre sesiones por su juego), guante celestiales.

## Físico, vida en %, inventario, aura, gráficos y emparejamiento · 2026-12-13 · [claude]
- **Físico**: crecimiento armónico de Flaco a Bestia.
- **HUD**: % de vida junto a cada barra.
- **Inventario**:
  - Siluetas con candado y vista previa animada.
  - Todo desbloqueado solo para zToT1x, en el DataStore de pruebas. Es una herramienta solo de Studio y no existe en el juego publicado.
- **Guantes**:
  - Aura que crece de Épico a Mítico; Mítico con aura de brazo.
  - Íconos animados en tienda e inventario.
- **Gráficos**:
  - Letreros nítidos y mallas con detalle completo.
  - Cables más gruesos.
  - La calidad de Studio no era la causa.
  - Faltan las MaterialVariants (necesitan subir texturas).
- **Emparejamiento**:
  - Ring 1 de práctica contra el NPC.
  - Rings 2–8 con tapetes rojo/azul, cuenta regresiva de 4 s, aviso «te espera» con ¡PELEAR! y pelea entre jugadores.
  - **Falta probar el PvP con 2–3 jugadores en Team Test.** El MCP solo abre un jugador.
- Celular simulado: 55–60 fps en todas las etapas.
- Datos de Carlos: Semi-pro, 10 victorias, 887 monedas. Stats 48/36/12/5: así estaban al empezar la sesión, antes eran 46/36/10/5.

## Ring, golpe, guantes por rareza, tienda e interfaz con relieve · 2026-12-13 · [claude]
- **Ring**:
  - Causa de que los peleadores se salieran: el empujón (golpes, esquives, contragolpe) aceleraba sin límite al chocar con la pared invisible y la atravesaba.
  - Corregido con velocidad tope y recorte al límite del ring, remate acotado y paredes más altas.
  - Vigilancia en servidor y cliente que regresa adentro a quien quede fuera.
  - Probado con 120 empujes y esquives, KOs en esquinas y vuelos del remate: nadie salió.
- **Golpe conectado**: «Heavy_punch_impact_#3» (82235785832022). Alternativas en RECURSOS_USADOS. Falta que Carlos lo escuche.
- **Guantes**:
  - Común y Raro: mismo diseño sencillo; Raro con brillo suave y sin partículas.
  - Épico, Legendario y Mítico: más efectos en cada nivel. Mítico agrega aura en el brazo.
  - 60 fps en el celular simulado.
- **Tienda**:
  - Grande y aireada como la referencia.
  - El botón GYM se oculta con cualquier ventana abierta.
  - Íconos renderizados del modelo. Faltan por subir 12: azul, basicos, blanco, celestiales, clasico, corona, cromo, diamante, dragon, escarcha_2026, galaxia y lava. Se quedan en 3D en vivo mientras tanto.
- **Interfaz con relieve**: brillo, sombra interior, borde doble y botones que se hunden en todo el juego. Tienda, inventario y HUD de pelea, reforzados.
- **Imágenes que faltan** (pedidas a Carlos para ChatGPT): ver la última respuesta de Claude y Config/UIAssets.
- Datos de Carlos: 46/36/10/5, Semi-pro, 10 victorias, 887 monedas.

## Sonido, acabado, luz natural y guantes · 2026-12-13 · [claude]
- Golpe limpio más rudo: capa grave propia (audio 115960182632216) en el mismo instante que el impacto, ecualizador sin agudos. Pesado y contragolpe más fuertes. Bloqueo y sincronía sin cambios. Falta la escucha de Carlos.
- Acabado del gym y del edificio principal: sombras de contacto, zoclo biselado y sombras más suaves.
- Luz natural en el lobby y los rings: ventanas grandes con hueco real, parteluces, tragaluz sobre el pasillo y rayos suaves. 60 fps en el iPhone simulado.
- Guantes nuevos sobre un modelo propio (Blender) con diseño por rareza, partículas y estela. Tienda con tarjetas por rareza y probabilidades en cápsulas. 60 fps en pelea en el iPhone simulado. Falta la aprobación artística de Carlos (fénix y dragón hechos por código; se pueden repintar con imágenes suyas).
- Datos de Carlos: 46/36/10/5, Semi-pro, 10 victorias, 887 monedas.

## Entrega por etapas · 2026-12-13
- Gym aparte opción 2 (+25 % por eje), viajes validados; audio seco con precarga corregida; investigación anime aplicada; cuero/relieves y navegación pulidos. Cinco etapas documentadas; no cerrar Fase 4 sin prueba manual.
- Play NPC y móvil: 55.21–59.81 FPS en perfiles con seis extras; otra muestra 13.89 FPS. Windows detectó otra aplicación al frente en 12/12 observaciones posteriores. Pendiente 45+ sostenidos con foco estable y teléfono real.
- KO visual: inclinación acotada a 4°, sin acumulación. No se modificó persistencia ni progreso.
- Siguiente paso: PRUEBA_GYM_APARTE.md; aprobar mapa, sonido y movimiento. Galería REVISION_VISUAL.html y medidas REVISION_AUDIO.md / RENDIMIENTO_MOVIL.md.

## Acabado visual · 2026-12-13
- Cuero y relieves de guantes de rareza alta, bordes UI y destinos con íconos revisados en Play móvil. Galería actualizada.
- No se alteró inventario ni balance de cajas; falta aprobación artística manual. Perfil final en curso.

## Animación anime · 2026-12-13
- Investigación con fuentes y ajustes en Feel/BoxerFX aplicados. Pose comparativa y pesado NPC revisados; falta aprobación en movimiento.
- Rendimiento final abierto: reaparecieron 15 FPS en muestra; esperando confirmación de Studio al frente.

## Audio revisado · 2026-12-13
- Corregidos whoosh temprano, capas superpuestas y fallback prematuro de precarga. Cuatro ataques NPC medidos en Play móvil; ver REVISION_AUDIO.md.
- Pendiente escucha/aprobación; latencia de red medida 33–49 ms, no prometer cero latencia acústica.

## Gym aparte · 2026-12-13
- Distribución 2 elegida por Carlos y aplicada al edificio separado; viajes y bloqueo en pelea/entrenamiento comprobados en Play PC/móvil.
- Pasillo 19, islas 17; ring conserva reglas de pelea. Datos guardados sin cambios.
- Pendiente aprobación manual del mapa. En curso: audio, investigación/animación, pulido visual y rendimiento final.

## Revisión de los cinco ajustes · 2026-12-13 01:12
- Sonido centrado en acciones, intro con poses y salto, cajas 3D: implementados y revisados en Play; falta aprobación manual.
- Distribución: Carlos eligió 2; aplicada en gym separado (revisión superior).
- Rendimiento iPhone 17 Pro en Studio con pelea + 6 extras: 59.99 FPS; p95 18.28 ms. Los 15 FPS anteriores NO se reprodujeron y su causa queda abierta. Ver RENDIMIENTO_MOVIL.md.
- No se redujo calidad para alcanzar la cifra; falta prueba en teléfono físico. Datos guardados intactos. No cerrar Fase 4 por esta revisión.


## Cajas 3D · 2026-12-13
- Tres modelos, exposición de premios, apertura y premio 3D probados en PC/iPhone horizontal. Galería antes/después. No se compraron ni concedieron objetos.
- Pendientes: aprobación manual del diseño y compras premium cuando existan ProductId.


## Distribución pendiente de elección · 2026-12-13
- Tres opciones en PROPUESTAS_DISTRIBUCION.md / REVISION_VISUAL.html. Ninguna aplicada; recomiendo 2 (cuatro islas).
- Resuelto 2026-12-13: opción 2, edificio separado y ampliación del 25 %.


## Intro con poses · 2026-12-13 01:01
- Implementada y probada en Play/iPhone: VS 2.6 s + 2 s por pose + .7 s de anuncio. Salto desde segunda presentación completa de la sesión.
- Poses en cajas y equipo; campos opcionales compatibles, sin migración ni cambios de stats/apariencia. Falta aprobación manual.


## Ajustes de presentación · 2026-12-13 00:56
- Sonido: retirados ambiente/público y efectos sin golpe; validación técnica en Play sin cambiar datos. Falta escucha manual.
- En curso: intro con poses, tres distribuciones sin aplicar, cajas y diagnóstico móvil.



## Jogging integrado · 2026-12-13 00:09 · [codex]
- FBX de Carlos convertido a Caminar (78 cuadros, 30 fps), solo fuera de pelea. Apoyo de botas corregido por físico; reconstrucción del clip al crecer en vivo.
- Cruces: 0/1550 muestras en cinco físicos. Play 16/17/19 confirmados, deslizamiento mediano en apoyo .04–.11 studs/s; quedan picos breves de transición, no se afirma cero absoluto.
- PC ~60 FPS quieto/trotando; móvil iPhone 17 Pro ~15 FPS incluso tras traer Studio al frente: rendimiento móvil pendiente de diagnóstico/manual. No cerrar fase.
- Cadencia ×4.16–4.94 para mantener 16–19 con este cuerpo; pendiente valoración manual de naturalidad. Guía y medidas: docs/PRUEBA_JOGGING.md. Capturas en REVISION_VISUAL.html.
- Datos de esta sesión intactos: 45/36/10/5, Semi-pro, 8 victorias y 688 monedas; apariencia intacta. Studio detenido, simulador restablecido.

## Revisión 2026-12-12 · [codex] · Pase solicitado por etapas
- Etapa 1: movimiento normal fuera del ring; 17 fuera de pasillo, 19 en pasillo, ring 10/6. Validación parcial en Play; Jogging integrado; ver revisión siguiente.
- Implementadas las siete etapas con los límites anotados abajo. Fase 4 sigue abierta hasta prueba manual; no se modificaron valores guardados.

## Etapa 2: intensidad · 2026-12-12 23:27
Capas grave/chasquido, público con cooldown 3 s, sonidos más presentes y giro/reacción ampliados. Hitstop .065/.12/.15/.035 s, temblor máximo 2.2°, celular ×.5. Play NPC: daño y estados operativos; audio grave/gasp IsReady=true. Ring 10 y guardia 6 medidos. Snapshot antes/después idéntico 45/36/10/5, 7 victorias y 591 monedas.
Pendiente: Escucha manual de mezcla y prueba móvil; no se afirma aprobación artística.

## Etapa 3: VS · 2026-12-12 23:29
Presentación de 3 s con tarjetas que entran, nombre/rango, solicitud de foto Roblox y retrato 3D del NPC. Usa Presentacion del servidor; después ROUND 1 · ¡PELEA!. Play: NPC visible, datos idénticos al terminar.
Pendiente: Foto del jugador aún en carga en la primera captura; revisar fallback y celular en pase de UI.

## Etapa 4: interfaz · 2026-12-12 23:30
Tema común con GothamBlack, paneles carbón/azul, borde dorado fino, radios más tensos, barras de vida por esquina; stats con imagen de guante y botones con sonido. Tienda/inventario ajustan modal al viewport y entran con desplazamiento suave. Compilación Luau sin errores.
Pendiente: Inspección móvil y capturas finales al cerrar el pase; creador hereda el tema pero falta revisar su distribución.

## Etapa 5: iluminación · 2026-12-12 23:31
Paleta de luz diurna neutra, focos blancos, bloom .16 y atmósfera .13. LightingStyle Realistic desde proyecto Rojo (sustituto actual de Future), sombras suaves .7; rayos sutiles y limitados en ventanas.
Pendiente: Validación visual y fps móvil en el pase final; no se afirma equivalencia con imagen de referencia.

## Etapa 6: personaje · 2026-12-12 23:32
Se quita el relleno cálido que aplanaba materiales del personaje. Se conservan modelo A, cuero/tela/piel mate, texturas 1024 repintadas y proporciones +20% previamente medidas sin cruces.
Pendiente: El modelo es de piezas rígidas; no obtiene deformación muscular continua mediante escala/material. Pliegue de hombro Bestia permanece; no se promete aspecto de modelo nuevo.

## Validación de UI · 2026-12-12 23:47
- iPhone 17 Pro horizontal y vertical: tienda, equipo y creador caben; listas desplazables y botones sin reducir a escala diminuta.
- VS: Roblox devuelve IsLoaded=true para una foto vacía; respaldo visible del boxeador en 3D. Se mantiene la solicitud de foto real.
- Sin compras, premios ni cambios de apariencia guardada.

## Cierre del pase · 2026-12-12 23:47
- Cosméticos: formas 3D, auras, entradas, tres exclusivos de invierno, vistas 3D y categorías opcionales compatibles. Premium aún Próximamente (ProductId=0).
- Play NPC: combate, intro y HUD operativos. iPhone 17 Pro: horizontal y vertical; media ~60 FPS, p95 de frame ~17.59 ms (~56.84 FPS), muestra de 5 s. 4049 piezas / 119 luces. No equivale a rendimiento en un teléfono físico.
- Compilación Luau sin errores. Output del juego sin errores nuevos; avisos previos del plugin Assistant y asset 203785492. La última consulta MCP se adelantó a la carga del personaje (AssistantCommand nil); repetida tras cargar, Snapshot correcto. Datos antes/después: Fuerza45 / Velocidad36 / Stamina10 / Defensa5, Semi-pro, puntos0, victorias7, monedas591, apariencia2/3/1/2.
- Ovación KO verificada por separado: AudioPlayer IsReady=true, duración 2.195 s; queda pendiente escucha manual de mezcla. Scripts sincronizados por MCP desde src, Studio detenido y simulador restablecido.
- Evidencia: docs/REVISION_VISUAL.html. Comparación de iluminación con configuración anterior re-aplicada al mismo encuadre (solo luz/postproceso), y guante clásico frente a Dragón.
- Pendientes reales: foto Roblox en dispositivo publicado, escucha manual del audio y ovación KO, aprobación del acabado visual y compra/recibo real cuando se creen productos. No se cierra la Fase 4.

## Fase actual
Fase 4: combate contra NPC (Fase 3 cerrada el 2026-11-28). Última revisión: Codex, 2026-12-08.

## Revisión más reciente · 2026-12-12 · [claude] · Texturas del personaje repintadas y fps en celular
- Texturas de color repintadas:
  - sombra de dos tonos pareja (sin manchas claras en hombros y codos);
  - sin motas ni costuras;
  - tapas de las uniones con color liso y normal de piel.
  - Comparación: `docs/referencias/personaje-a/repintado_antes_despues_*.jpg`.
- fps en el simulador de iPhone con 8 boxeadores (2 peleando, 6 en la zona), contorno y efectos: 60 de media, 56 en el 5 % peor. Las texturas se quedan en 1024.
- Pendientes:
  - en Bestia, con el brazo girado, asoma un pliegue oscuro en el hombro;
  - el pasito lateral resbala;
  - pie bajo el piso 0.19 al levantarse del aterrizaje de superhéroe (0.25 s);
  - animaciones armadas en Studio: para publicar hay que exportarlas;
  - archivar en la cuenta las subidas intermedias (lista en `AVATARES_SUBIDOS.md`).
- Datos de Carlos: 6 victorias y 495 monedas, stats sin cambios.

## Revisión anterior · 2026-12-10 · [claude] · Caminado normal, festejos épicos y personaje sin huecos
- Fuera del ring, caminado normal de Mixamo (a 16/19, el pie apoyado resbala ~2.4 studs/s). En el ring, los pasitos de siempre.
- 12 festejos: los 6 épicos nuevos (Épico a Mítico) vuelven a su lugar, no atraviesan el piso y la cámara los sigue. Tabla en `ECONOMIA.md`.
- Personaje:
  - uniones cerradas (sin grietas en ninguna pose ni físico) y contorno continuo;
  - piel mate, ropa de tela, botas y guantes de cuero.
  - Comparación: `docs/referencias/personaje-a/uniones_antes_despues_*.jpg`.
- Cruces brazo/cuerpo: 0 en todo el juego, 5 físicos.
- Pendientes:
  - el pasito lateral resbala;
  - manchas del sombreado pintado en hombros y codos (repintar texturas);
  - medir fps reales en celular con Studio al frente (esta vez daba 15 en todo por estar en segundo plano);
  - al levantarse del aterrizaje de superhéroe, un pie baja 0.19 bajo el piso durante 0.25 s;
  - animaciones armadas en Studio: para publicar hay que exportarlas.
- Datos de Carlos: 6 victorias y 495 monedas, stats sin cambios.

## Revisión anterior · 2026-12-10 · [claude] · Caminado de Mixamo y festejos de victoria
- Fuera de pelea, caminado de Mixamo (rápido, a 16-19); en la zona de box y el ring, pasitos de boxeador (adelante/atrás/diagonal y lateral). Jugador y NPC.
- Al ganar, el ganador festeja (2-4 s) y la cámara lo enfoca; el panel de resultado sale después. En el lobby y el gym, tecla G o botón 🏆.
- 6 festejos: Victoria para todos y 5 en las cajas (Común a Legendario), pestaña «Festejos» del inventario. Tabla en `ECONOMIA.md`.
- Cruces brazo/cuerpo medidos: 0 en los 5 físicos (`sh tools/cuerpo/medir.sh true mixamo`).
- Pendientes / detalles conocidos:
  - el pasito lateral resbala al moverte de lado en el ring (el clip es «en el lugar»);
  - las animaciones se arman en Studio: para publicar habrá que exportarlas (también las nuevas).
- Datos de Carlos: 6 victorias y 495 monedas (como estaban al empezar el día), stats sin cambios.

## Revisión anterior · 2026-12-10 · [claude] · Energía según la guardia
- Con guardia (F) la energía se recupera al 150 % y sin guardia al 40 % (`Config/Combat.lua`). Golpeando o esquivando no se recupera. En los aparatos del gym, igual que antes.
- El NPC usa la misma regla y descansa cubierto entre combos cuando le falta energía.
- Datos de Carlos: ya estaban en 6 victorias y 495 monedas al empezar (antes 5 y 399); no se tocaron.

## Revisión anterior · 2026-12-10 · [claude] · Personaje A: cuerpo +20 % y brazos fuera del cuerpo
- Cuerpo de boxeador +20 % (hombros y pecho más anchos, cintura más angosta, brazos y piernas más largos y fuertes, cabeza igual). Solo escala: las mallas del A no cambian.
- Brazos, antebrazos y guantes ya no atraviesan torso, cara ni piernas en ninguna animación de pelea ni en ningún físico (Flaco a Bestia), tampoco al mezclarse con Parado. Medido: antes 47 de 140, después 0 de 140 (`tools/cuerpo/medir.sh`).
- Probado contra el NPC (Flaco y Bestia) y en celular (60 fps). Datos guardados sin cambios.
- Pendientes / detalles conocidos:
  - para marcar más los músculos habría que rehacer y subir las mallas (hace falta OK de subida);
  - las animaciones del gym no se revisan mezcladas con Parado;
  - las animaciones se arman en Studio por físico. Si se publican IDs fijos (`Config/Boxer.AnimationIds`), habrá que exportar una por físico o perder la corrección;
  - siguen los detalles de la revisión anterior (línea del contorno en la cadera, borde de la bota, aviso 203785492).
- Revisión visual: `docs/REVISION_VISUAL.html` (undécima vuelta).

## Revisión anterior · 2026-12-10 · [claude] · Personaje del juego: candidato A repintado
- **El personaje del juego es el candidato A** (jugadores, NPC y vista previa del creador). Lleva la cara de la referencia, ropa estilo D, pelo negro con banda roja y sombreado de dos tonos. Config en `src/ReplicatedStorage/Config/Character.lua`, generada por `tools/candidatoA/`.
- Los guantes y el cinturón usan el color del creador; crece de Flaco a Bestia (la cabeza no crece); funcionan todas las animaciones y el contorno anime.
- Datos guardados sin cambios.
- El C quedó archivado en `tools/candidatoA/CharacterC_archivado.lua`. El low-poly no se usa: sus mallas, para archivar (`docs/AVATARES_SUBIDOS.md`).
- Pendientes / detalles conocidos:
  - donde el muslo entra en la cadera, el contorno del Highlight dibuja una línea negra quebrada sobre el short (más visible en Bestia y al agacharse); se arreglaría rehaciendo esa malla;
  - el borde de arriba de la bota sigue la orilla irregular de la malla del A;
  - el KO por golpes no se vio en la prueba (el NPC esquivaba); se revisó la caída con el atributo KO;
  - el aviso de consola 203785492 sigue igual que antes.
- Revisión visual: `docs/REVISION_VISUAL.html` (décima vuelta).

## Revisión anterior · 2026-12-10 · [claude] · Low-poly subido y en vista previa en Studio (sin conectar al juego)
- El juego sigue con el personaje C.
- Low-poly (modelo de ChatGPT sin cambios de diseño):
  - mallas subidas (v2, modelo 117923835770207, 32 mallas; IDs en `docs/AVATARES_SUBIDOS.md`);
  - config con IDs;
  - se ve en Studio con `StudioDebug` → `LowPoly` (solo Studio).
- Comparación con el original: `docs/referencias/personaje-lowpoly/comparacion_original_studio.jpg`.
- Pendiente:
  - que Carlos apruebe el resultado antes de cambiar el personaje del juego;
  - revisar golpes y guardia con el short entero en la cadera;
  - archivar la v1 del low-poly y los recursos de A, D y E.

## Revisión anterior · 2026-12-10 · [claude] · Low-poly: modelo original de ChatGPT armado para R15, sin subir
- El juego sigue con el personaje C.
- Low-poly: modelo de ChatGPT sin cambios de diseño, armado en 15 partes R15 y separado por color. Archivos:
  - `tools/lowpoly/exportar/personaje_lowpoly.glb` (32 mallas, 1,868 triángulos);
  - config generada con mallas en 0.
- Bloqueo: Roblox rechaza subir desde `tools\lowpoly\exportar` («carpeta no aprobada»).
- Pendiente: subir, IDs en `docs/AVATARES_SUBIDOS.md`, vista previa en Studio y captura comparada con el original. Decide Carlos.

## Revisión anterior · 2026-12-10 · [claude] · Decimotercera vuelta: personaje C
- El personaje del juego es el **C** (anime shōnen), con proporciones V3: cabeza 85 %, piernas más largas, cadera angosta, hombros anchos, antebrazos y tobillos delgados. El físico crece en torso y brazos.
- Guantes más chicos, marino por defecto (color 3 «Marino»), ribete azul eléctrico y muñequera blanca; el color del creador sigue cambiando guantes y cinturón.
- Guardia: guantes lado a lado frente a la cara y codos pegados. Contorno negro puro.
- D y E para archivar (`docs/AVATARES_SUBIDOS.md`). Capturas en `docs/referencias/personaje-c/`.
- Probado en Play contra el NPC y en el simulador de iPhone 17 Pro (60 fps).
- Pendiente:
  - Carlos revisa el resultado en el juego;
  - teléfono real y PvP con 2 clientes;
  - piel por jugador (no posible con la textura del C).
- Datos guardados sin cambios (45/36/10/5, Semi-pro, Victorias 5, 399 monedas). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-10 · [claude] · Duodécima vuelta: descubierto, sin onomatopeyas y candidatos anime
- «Descubierto» solo da ×1.3 de daño un momento; ya no impide pegar, cubrirse ni esquivar. Solo lo provocan: pesado fallado, guardia rota y sin aire. Antes salía hasta 36 veces/min; ahora 0–9. Igual para el NPC. Sin letrero de guardia; letreros más chicos.
- Sin onomatopeyas; el resto de efectos anime igual.
- 3 candidatos de personaje anime generados (C, D, E), **pendientes de que Carlos elija**. El juego sigue con B. Capturas en `docs/referencias/candidatos-anime/`, IDs en `docs/AVATARES_SUBIDOS.md`. Los tres usan las mismas 15 articulaciones; ninguno tiene el problema de tono de cara de B. Varios tonos de piel no son posibles con estos modelos (ropa y piel en la misma textura).
- Cuando Carlos elija: pasar el elegido a `Config/Character.lua` (con `StudioDebug.CandidateSpec` se sacan tamaños y puntos de unión), conservar Appearance de cada jugador y marcar los otros dos para archivar.
- Pendiente: teléfono real, PvP con 2 clientes y el error viejo de `BoxingMotion.Key`.
- Datos guardados sin cambios (45/36/10/5, Semi-pro, Victorias 5, 399 monedas). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-10 · [claude] · Undécima vuelta: combate y estilo anime
- Alcance realista: `Config/Combat.FighterReach` 3.7 entre centros, el mismo para jugador y NPC. Antes conectaba hasta 5.3; ahora de 2.5 a 3.6.
- Contragolpe de lado tras esquive izquierdo/derecho (`ContraIzq`/`ContraDer`, 0.34 s), con daño de contragolpe si el esquive evitó un golpe real.
- Cámara lenta (0.4 s) y gris solo cuando tu esquive evita un golpe que sí te iba a pegar. Esquivar al aire no hace nada. Solo en tu pantalla.
- Estilo anime (`AnimeFX.lua`, `Config/Feel → Anime`):
  - onda de choque, chispas y onomatopeyas con rebote;
  - líneas de velocidad, impact frame en blanco y negro y acercamiento en golpes fuertes y KO;
  - el rival se dobla y sale empujado de más.
  - Intensidad configurable; en celular al 60 %.
- Personaje: contorno negro cel-shading (`CelShade.client.lua`, `Config/Feel → Toon`) en los 10 boxeadores más cercanos (5 en celular).
- Probado en Play contra el NPC y en el simulador de iPhone 17 Pro.
- Pendiente:
  - probar en un teléfono real y en PvP con 2 clientes;
  - el error viejo «UpperTorso is not a valid member» de `BoxingMotion.Key`.
- Datos guardados sin cambios (45/36/10/5, Semi-pro, Victorias 5, 399 monedas). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Décima vuelta: sensación de pelea estilo UBG
- Análisis cuadro a cuadro de 4 videos de UBG en [ANALISIS_UBG.md](ANALISIS_UBG.md). Los videos se borraron y nada de UBG está en el juego.
- `BoxerFX.lua` y `Config/Feel.lua`:
  - giro de cadera y torso con anticipación y latigazo;
  - reacción al golpe;
  - inclinación en esquives;
  - estelas en los guantes;
  - pantalla gris al esquivar (0.44 s en el perfecto);
  - efectos de golpe fuerte, sin aire y KO.
- La animación del golpe tiene curva (prep. lenta, golpe y regreso rápidos). Pausa, temblor y empuje un poco más fuertes. Daño y balance sin cambios.
- Probado en Play contra el NPC. **Falta probar en celular** (simulador o teléfono real).
- Revisar el error «UpperTorso is not a valid member» de `BoxingMotion.Key` al rearmar el personaje (es de antes).
- Datos guardados: no se tocaron (45/36/10/5, Semi-pro, Victorias 5, 399 monedas al leerlos). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Novena vuelta: pase de arte en todo el gym
- Sin IA de imágenes ni subidas (decisión del dueño). Solo materiales nativos.
- `GymArt.lua` aplica materiales reales, colores apagados, desgaste y equipo redondeado en las 4 zonas, el lobby y los 8 rings (`Config/Art.lua`).
- Antes y después de cada zona en [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba.
- 2894 piezas, 119 luces.
- Pendiente:
  - equipo con MeshParts de la Creator Store (sigue de bloques);
  - esquinas redondeadas de tapetes;
  - FPS en el simulador de celular;
  - lo de antes (teléfono real, aviso 203785492, lo del dueño al publicar).
- Datos guardados: no se tocaron. Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Octava vuelta: skill de arte y zona de Velocidad (parcial)
- Skill `arte-roblox` en el repo y en uso.
- Gemini: no se usa (el dueño pausó la IA de imágenes). Gasto: 0 USD.
- Pase de arte (`GymArt.lua`, `Config/Art.lua`) aplicado solo a la zona de Velocidad, más la iluminación nueva para todo el gym. Antes y después en [REVISION_VISUAL.html](REVISION_VISUAL.html).
- Pendiente:
  - captura de la segunda iteración (Studio perdió el foco);
  - aprobación del dueño para extenderlo a las 4 zonas;
  - OK para subir 9 texturas CC0 (MaterialVariants);
  - mejor modelo de pera, racks y ring;
  - las 6 imágenes de Gemini.
- Datos guardados: no se tocaron. Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Séptima vuelta: interfaz con ForgeGUI (parcial)
- ForgeMCP de forgegui.com conectado con la key del dueño (`.env.txt`, ignorado por git).
- 5 imágenes generadas y subidas: íconos de los 4 stats y la caja básica, ya en el HUD, el nombre de zona y la tienda.
- Se acabaron los créditos (1,600–2,300 por imagen). Faltan 18: insignias de rango, moneda, cajas premium, marcos de rareza, botones, marco de panel y barra de energía. El código ya las usa en cuanto se llenen sus IDs en `Config/UIAssets.lua`.
- Informe: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba.
- Datos guardados: no se tocaron. Studio detenido, sin guardar ni publicar el lugar.

## Revisión anterior · 2026-12-09 · [claude] · Sexta vuelta: estilo del gym objetivo (terminado)
- Zonas con color, mural con silueta de piezas, letras doradas y subtítulo; nombre de la zona arriba al entrar.
- Tapetes con borde de neón y número, ícono flotante y rack por estación; piso oscuro con líneas, barandal, plantas y lámparas de neón.
- Interfaz de paneles oscuros con borde dorado; botón «E | SALTAR CUERDA / + Stamina».
- 119 luces (igual) y 2605 piezas (antes 2309). Misma distribución.
- Informe: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba (referencia, antes y después, celular).
- Pendiente:
  - letreros de estación con el estilo nuevo (opcional);
  - probar en un teléfono real y con varias personas;
  - el aviso 203785492;
  - lo del dueño al publicar (Developer Products de las cajas, Player Emulator, cuestionario de madurez).
- Datos guardados: esta vuelta no los tocó (Fuerza 45, Victorias 3, 203 monedas). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Quinta vuelta: mapa ajustado (terminado)
- 8 rings (4 por lado) más cerca del pasillo, que ahora mide 20.
- El edificio termina poco después del último par, con planta en T: el gym ancho y el tramo de rings angosto.
- Techo de 25 y velocidad del pasillo 19.
- Informe: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba (vista aérea y entrada del pasillo).
- Pendiente:
  - probar en un teléfono real y con varias personas;
  - el aviso 203785492;
  - lo del dueño al publicar (Developer Products de las cajas, Player Emulator, cuestionario de madurez).
- Datos guardados: esta vuelta no los tocó (Fuerza 45, Victorias 3 y 203 monedas, de cuando jugó el dueño). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Cuarta vuelta: mapa más grande con pasillo central (terminado)
- Plano nuevo:
  - lobby al frente, más amplio;
  - pasillo central de 28 de ancho hasta el fondo, donde se camina más rápido;
  - gym a los dos lados del pasillo;
  - 16 rings en dos columnas de 8 mirando al pasillo, con bancas y gradas;
  - edificio de 248 × 424 con techo de 30.
- Informe con vista aérea antes/después: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba. Decisiones en DECISIONES.md.
- Pendiente:
  - probar en un teléfono real y con varias personas;
  - el aviso del recurso 203785492;
  - lo del dueño al publicar (Developer Products de las cajas, Player Emulator, cuestionario de madurez).
- Datos guardados intactos: 44/36/10/5, Semi-pro, Victorias 1. Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-09 · [claude] · Tercera vuelta: golpe cargado, remate, monedas, cajas y mapa (terminado)
- Las 5 etapas están hechas y subidas, cada una con su commit:
  - el pesado cargado sale al instante al soltar;
  - remate anime en el KO, equipable;
  - monedas por jugar con tope por hora;
  - cajas de guantes y remates con probabilidades visibles, PolicyService, ruleta e inventario;
  - mapa nuevo: lobby, gym y pasillo con 16 rings.
- Economía propuesta en [ECONOMIA.md](ECONOMIA.md). Precios, probabilidades y montos están en Config/Cosmetics.lua.
- Informe: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba. Decisiones en DECISIONES.md.
- Pendiente del dueño al publicar:
  - crear los Developer Products (Caja Campeón y Caja Leyenda) y poner sus IDs en Config/Cosmetics;
  - probar con Player Emulator;
  - declarar las cajas en el cuestionario de madurez.
- Pendiente:
  - probar con varias personas y en un teléfono real;
  - el aviso del recurso 203785492.
- Datos guardados: 44/36/10/5, Semi-pro, Victorias 1 (también en el Top 10). Los campos nuevos son opcionales y quedaron vacíos. Studio detenido, sin guardar ni publicar; no se creó nada en la cuenta.

## Revisión anterior · 2026-12-09 · [claude] · Segunda vuelta de ajustes (terminado)
- Las 8 etapas están hechas y subidas, cada una con su commit:
  - pose relajada en box y ring, guardia solo con F;
  - números de progreso al entrenar y panel que reacciona;
  - golpe pesado cargable (+30 % máx., vulnerable al cargar; valores en Config/Combat → Heavy.Charge);
  - ring cerrado para quien no pelea;
  - salida automática del ring al terminar;
  - ejercicio de esquives arreglado, con guía en pantalla;
  - gimnasio reacomodado: zonas por stat, ocho rings, bancas para ver;
  - mochila de Roblox desactivada.
- Informe: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba. Decisiones en DECISIONES.md.
- Pendiente: probar con varias personas y en un teléfono real; aviso del recurso 203785492.
- Datos guardados intactos: 44/36/10/5, Semi-pro, Victorias 1. Studio detenido, sin guardar ni publicar.

## Revisión más reciente · 2026-12-09 · [claude] · Ajustes finales (terminado)
- Las 7 etapas están hechas y subidas, cada una con su commit:
  - brazos relajados en reposo y al caminar;
  - cara del mismo tono que el cuerpo;
  - etiqueta de rango también sobre tu personaje;
  - cuerda de saltar real con mangos;
  - interfaz estilo juegos populares (paneles translúcidos, íconos grandes, contorno grueso, botones redondos, botón de usar limpio);
  - letreros nuevos con placa de color e ícono, y tablero Top 10 renovado;
  - cinco rings en fila al fondo del gimnasio, a la vista desde la entrada, con gradas, fila y estado por ring.
- Informe con capturas antes/después: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba. Las decisiones y los patrones tomados de cada juego están en DECISIONES.md.
- Pendiente:
  - probar con varias personas (Team Test) dos peleas a la vez y la fila;
  - probar en un teléfono real;
  - el aviso del recurso 203785492.
- Combate sin cambios y datos guardados intactos: 44/36/10/5, Semi-pro, Victorias 1. Studio detenido, sin guardar ni publicar.

## Revisión más reciente · 2026-12-08 · [claude] · Personaje, interfaz suave, rango, leaderboard y tres rings (terminado)
- Las 5 etapas están hechas y subidas, cada una con su commit:
  - cabeza al 85 %;
  - interfaz suave y mínima;
  - nombre y rango sobre la cabeza;
  - leaderstats (Rango, Victorias) y tablero top 10 global con OrderedDataStore;
  - tres rings (arena nueva al norte con gradas, peleas simultáneas, letrero de estado y fila por ring).
- Informe con capturas: [REVISION_VISUAL.html](REVISION_VISUAL.html), arriba. Las decisiones están en DECISIONES.md. Las apuestas con Robux quedan descartadas en DISENO_JUEGO.md.
- Pendiente:
  - probar con varios jugadores (Team Test) las peleas simultáneas y la fila;
  - opcional: registrar BoxVictorias_v1 en Creator Hub;
  - el aviso del recurso 203785492.
- Combate sin cambios. Los datos guardados se conservan: 44/36/10/5, Semi-pro, apariencia 2/3/1/2, más el campo nuevo Victorias = 1 por la prueba de KO. Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-08 · [claude] · Pulido visual final antes de publicar (terminado)
- Hechas las 5 etapas:
  - un letrero chico y bajo por aparato, sin pantallas duplicadas;
  - pelea limpia, con los letreros grandes ocultos solo para quien pelea;
  - tapetes teñidos por stat, con orilla y emblema;
  - ProximityPrompt con el estilo UIKit y táctiles;
  - panel de stats compacto en celular, ayuda de teclado solo en PC y escala correcta de los avisos;
  - recorrido en PC y en el simulador de celular, con la consola limpia.
- Informe actualizado: [REVISION_VISUAL.html](REVISION_VISUAL.html), con el pulido arriba. Las decisiones están en DECISIONES.md. No se usaron recursos nuevos.
- Pendiente: el aviso del recurso 203785492 y la prueba en un teléfono real y con mando. La Fase 4 sigue abierta hasta la prueba manual de Carlos.
- Jugabilidad, valores y datos sin cambios: 44/36/10/5, Semi-pro, apariencia 2/3/1/2. Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-08 · [claude] · Revisión visual autónoma (terminada)
- Las 7 etapas están hechas y subidas: guantes 80 % sin mano visible ni roce con la cara; gimnasio decorado (ring completo, gradas con público, pósters, recepción y descanso); iluminación cálida con foco en el ring; interfaz con estilo común (UIKit) en PC y celular; creador nuevo con transiciones; efectos revisados; recorrido completo (cada estación, ganar y perder contra el NPC) con consola limpia.
- Informe con capturas antes/después y resumen: [REVISION_VISUAL.html](REVISION_VISUAL.html). Decisiones tomadas solo en DECISIONES.md; recursos en RECURSOS_USADOS.md (ninguno nuevo).
- Pendiente entonces: aviso del recurso externo 203785492, estilo propio para los ProximityPrompt (resuelto en el pulido final), prueba en teléfono real y con mando. Fase 4 sigue abierta hasta la prueba manual de Carlos.
- Jugabilidad, valores y datos sin cambios (44/36/10/5, Semi-pro, apariencia 2/3/1/2). Studio detenido, sin guardar ni publicar.

## Revisión anterior · 2026-12-08 16:12
- Guantes80% aplicados (Character.GloveScale1.0), comparación100/80/65% en [galería](COMPARACION_GUANTES.html):16 capturas/48 vistas, Flaco/Bestia, frente/lado, guardia/bloqueo/jab/gancho. Poses estáticas desde KeyframeSequence.
- Corregida separación frontal de guardia/bloqueo. Guardia normal despejada; bloqueoFlaco sigue justo/posible roce, NO aprobado como libre de intersección. Manos parcialmente visibles al80/65%. Elección y ajuste visual pendientes del dueño.
- Alcance Play idéntico:100/80/65% conectan a3 y5.3studs (2.3 daño), fallan a5.5; límite5.4. Datos preservados, fuentes sincronizadas, Studio detenido sin escena auxiliar.
- Detalle: COMPARACION_GUANTES.md. Fase4 abierta.

## Revisión anterior · 2026-12-08 15:55
- Ayudas por modo en Combat.Modes: NPC activadas; PvP ocultas, destello tenue y sin cámara lenta. Atributo CombatMode desde servidor; perfil preparado, no PvP implementado.
- Aturdimiento de ataques .3/.5/.6s en HitStun; F/esquive disponibles bajo sus reglas normales. Bloqueado sin espera añadida. Tercer limpio libera e inicia .8s sin nuevo aturdimiento; gap1.5s o bloqueo reinicia cadena. Jugador y NPC comparten regla.
- Dos revisiones Play <2min: limpio impide Punch y permite Block/Dodge; bloqueado permite respuesta; tercero/cuarto no encadenan bloqueo; NPC también restringido; contra .6s. Perfil PvP simulado oculta ayudas y conserva destello tenue sin ralentización. Datos preservados, Studio detenido, sin errores nuevos.
- Pendiente: Carlos valida sensación con controles reales y móvil; PvP real corresponde a Fase6. Guía PRUEBA_LECTURA_COMBATE.md. Fase4 abierta.

## Revisión anterior · 2026-12-08 15:42
- Implementada lectura de combate: avisos NPC .4/.75s, perfecto .12s, aperturas por fallo/ruptura/sin aire, señales de guardia y ráfagas con pausas. Todo en Config/Combat.Readability; daño autoritativo, sin cambios de datos.
- Play: temprano/perfecto/tarde diferenciados; daño×1.3 por apertura y×1.6 por contragolpe; apertura del jugador castigable; guante rojo, destello, ralentización visual y estado de guardia comprobados en cliente. IA activa con pausas. Tres revisiones <2min, sin errores nuevos del juego.
- Pendiente: Carlos prueba sensación con ratón/teclado y móvil. [Guía y mediciones](PRUEBA_LECTURA_COMBATE.md). Studio detenido; fase abierta.

## Revisión anterior · 2026-12-08 15:11
- Alcance solo boxeo aprobado e implementado: 13 puestos, ring y entrada/descanso; mapa 100 × 120. Respaldo remoto: etiqueta antes-solo-boxeo en 49d7d61.
- Play en placeId 111090309292395, cuatro revisiones menores de 2 minutos: cuerda Stamina +1, pera Velocidad +1, costal Fuerza +1, saco doble y cuerda de esquive Defensa +1. Pruebas controladas con StudioDebug; cruces de cuerda posicionados por diagnóstico, falta recorrido físico manual.
- Servidor rechaza F/golpes/esquive al ocupar cuerda o pera. Velocidades cliente comprobadas: entrada16 / Box10 / bloqueo6. Sin modelos ni prompts de estaciones retiradas; sin UI de caminadora. Solo avisos previos del plugin en Output.
- Datos restaurados y releídos tras reconectar: Fuerza44, Velocidad36, Stamina10, Defensa5, Semi-pro, puntos0, apariencia 2/3/1/2 (piel/cabello/cara/shorts).
- Falta aceptación manual del recorrido, controles de teclado/toque y pelea NPC con la nueva distribución; Fase4 sigue abierta. Guía: [PRUEBA_SOLO_BOXEO.md](PRUEBA_SOLO_BOXEO.md).

## Revisión anterior · 2026-12-08
- Corregido el esquive del personaje B: faltaba RootAttachment. Medido con teclado: A 2.7843 / D 2.7854 / S 2.4872; NPC laterales 2.7859 y 2.7864 / atrás 2.4905. Config conserva 2.8 / 2.5, margen de parada <0.02.
- Guardia y bloqueo cerrados, ciclo vivo de 1.25 s adaptado al físico; CaminarPelea independiente, probado a velocidad 10 y 6 con bloqueo. No se modificaron los clips de golpes ni esquives.
- [Resultados, límites y guía](REVISION_PERSONAJE_B.md) · [12 capturas Flaco/Bestia](REVISION_PERSONAJE_B.html). Fuentes sincronizadas por MCP; Studio detenido y datos preservados.
- Pendiente: Carlos confirma la guardia y la marcha en movimiento y termina la prueba manual de Fase 4. No se cierra la fase.

## Checklist de fases
Cada fase tiene su criterio de "terminado". No se pasa a la siguiente sin prueba manual de la persona dueña anotada aquí.

- [x] **Fase 0: idea y diseño.** Criterio: `DISENO_JUEGO.md` completo. Hecho el 2026-11-26.
- [x] **Fase 1: datos y stats.** Criterio: un jugador entra, ve sus 4 stats y su rango, y al salir y volver siguen igual. Cerrada el 2026-11-26: persistencia validada en Studio y dueño confirma que el panel se ve bien y autoriza cierre.
- [x] **Fase 2: boxeador provisional funcional y animaciones.** Cerrada el 2026-11-28 como provisional: funciona, pero al dueño no le gusta el aspecto del personaje ni de los golpes. El aspecto va a la Fase 7; los controles y la sensación de los golpes se rehacen en la Fase 3. Criterio: todos entran con el personaje provisional V2, apariencia elegida guardada, guantes unidos a las manos y diferencia clara Flaco/Bestia; guardia, jab, gancho, uppercut, correr y cansado son KeyframeSequence funcionales que el dueño confirma que se ven bien. No exige el modelo definitivo ni el acabado de arte.
- [x] **Fase 3: entrenamiento jugable.** Cierre histórico del dueño: 2026-11-28. Alcance sustituido el 2026-12-08 por club solo boxeo; su aceptación manual sigue pendiente. Criterio vigente: entrenar Fuerza en costal, Velocidad en pera, Stamina con cuerda y Defensa con esquives/saco doble, sin conflictos con combate, respetando energía y topes del servidor.
- [ ] **Fase 4: combate contra NPC.** Criterio: en el ring puedes pelear 3 rounds contra un NPC con jab, gancho, uppercut, bloquear y esquivar, usando los mismos golpes del saco; las barras de vida y stamina funcionan y la pelea termina con un ganador.
- [ ] **Fase 5: rangos y rivales.** Criterio: ganar peleas da puntos de rango; subes de Novato a Amateur y a Semi-pro; cada rango tiene su rival NPC, su tope de stats y equipo de gym mejor.
- [ ] **Fase 6: PvP 1 contra 1.** Criterio: dos jugadores reales pueden retarse y pelear en el ring con las mismas reglas, y el ganador recibe puntos de rango si son de rangos parecidos.
- [ ] **Fase 7: interfaz y arte (ForgeGUI).** Criterio: modelo definitivo del boxeador mandado a hacer o generado en 3D, rig compatible y ajuste de ropa/calzado/guantes según referencia; HUD, creador y pantallas con arte final; texturas de físico y animaciones definitivas subidas por el dueño; funcionando en PC y celular.
- [ ] **Fase 8: prepublicación.** Criterio: los NPC ya no dan puntos de rango (solo el ring de práctica, sin puntos), el rango se sube solo con PvP; validaciones anti-trampas en servidor; prueba con dos clientes reales y en celular; lista para publicar.

Después de publicar (fuera de la v1): torneos, más rangos, cosméticos, monedas y tienda.

## Pendientes para la Fase 7 (arte), anotados al cerrar la Fase 3
- Personaje definitivo: **candidato B elegido y conectado (2026-12-07)** para jugadores, NPC y creador (`Config/Character.lua`, `AparienciaBoxeador.model.json`). Todos con la misma ropa; el color va en guantes y cinturón. El candidato A queda para archivar (`docs/AVATARES_SUBIDOS.md`). Pendiente: revisar las estaciones del gym con el cuerpo nuevo y la guardia algo abierta en Musculoso/Bestia.
- Pera: queda a la altura de la frente en personajes bajitos; revisar la altura.
- Animaciones de todas las estaciones y del ring (solo los clips activos en BoxerKeyframes.Names; ver SUBIR_ANIMACIONES.md) y probar en celular.

## Checklist adicional de Fase 8 (prepublicación)
- [ ] Desactivar API Services, comprobar «Tu progreso no se está guardando», rechazo de premios y ausencia de sobrescritura; reactivar y recuperar progreso. Trasladada desde Fase 1 por instrucción del dueño el 2026-11-26.

## Último en trabajar
[codex] · 2026-12-08. Ayudas por modo y aturdimiento con salida de cadenas implementados; falta aceptación manual.

## Mapa actual: club de boxeo
100 × 120 studs. Ring al noroeste; costales ×3 al noreste; peras ×3 al este; sacos dobles ×2 al oeste; cuerdas para saltar ×3 y de esquive ×2 al sur. Entrada y descanso ocupan la franja final de 20 studs, con un arco hacia boxeo. 13 puestos, todos desde Novato. Config/Gym y Config/Training generan la distribución.
Premios únicos: costal→Fuerza, pera→Velocidad, cuerda→Stamina, esquives/saco doble→Defensa. Consulta DISENO_JUEGO §6 y PRUEBA_SOLO_BOXEO.
El avance histórico de Fase3 que sigue documenta el gym retirado; se recupera con antes-solo-boxeo, no representa el alcance vigente.

## Avance de Fase 4: combate contra NPC
- [x] Ring en la zona de box (Config/Gym.lua → Ring), construido por FightService: plataforma, lona, tres cuerdas, 4 esquinas con banquito (roja = jugador, azul = rival), escalones con rampa en la esquina roja y luces. Se sube por la esquina y sale «Pelear contra NPC».
- [x] NPC con el mismo sistema que el jugador: CombatService acepta «peleadores» (un jugador o el modelo del NPC); el NPC usa Punch, Dodge y Block (combo, esquive, guardia con ruptura, energía). Stats según el nivel en Config/Fight.lua (`Level`, `NPCs`).
- [x] IA (NpcBrain): se mueve por el ring y te rodea, ataca con combos de 1 a 3, a veces se cubre o esquiva al ver tu golpe con reacción a veces tarde, y con poca energía se cubre y se aleja. A veces se queda quieto tras un combo (oportunidad).
- [x] Pelea: 3 rounds de 60 s, campana, presentación, descanso de 8 s en las esquinas. Daño según Fuerza (y `DamageScale`), velocidad según Velocidad, energía según Stamina y menos daño recibido con Defensa. Esquive a tiempo = contraataque ×1.6. KO (vida a 0, caída y conteo hasta 10) o decisión por daño hecho. Pantalla de resultado y regreso a tu esquina con la vida llena. Perder no quita stats; sin puntos de rango.
- [x] HUD (FightHUD.client): vida y energía de los dos, nombre del rival, round y tiempo, letreros (ROUND, ¡PELEA!, DESCANSO, conteo, ¡CONTRAATAQUE!) y resultado. Animaciones nuevas `KO` y `Celebrar` (cuarenta y siete en total).
- [x] Validación rápida IA (PRUEBA_FASE_4.md).
- [ ] Prueba manual del dueño (pelea completa a mano, dificultad y daño).
- [x] Animaciones reales (2026-11-29): jab, recto, gancho, uppercut y esquives atrás/agachada salen de Mixamo convertido a R15 (tools/mixamo, CapturedAnimations). Combo nuevo: jab → recto → gancho → uppercut.
- [x] Guardia, pasos laterales (Espacio + A/D), golpe recibido ligero y fuerte, y KO de Mixamo (2026-11-29). Combo con manos alternadas: jab, recto, gancho izq., uppercut der.
- [ ] Bloqueo de boxeo: no hay en Mixamo; sigue el hecho a mano.
- [x] Combate al estilo UBG (2026-11-30, aprobado por el dueño): golpe pesado (clic derecho), guardia en F, finta (F durante la preparación), ventana de contragolpe general (0.8 s, ×1.6) y sin aire (aturdido 2.5 s). El NPC usa todo. Validación rápida IA hecha.
- [ ] Prueba con mouse y teclado del dueño de los controles nuevos.
- [x] Sensación de impacto (2026-11-30): pausa, temblor, chispas, anillo del contragolpe y empuje, también cuando pega el NPC. Sonidos definitivos elegidos por Carlos el 2026-12-07 (uno por tipo, en Config/Combat.lua).
- [x] Movimiento de boxeo (2026-11-30): caminar 10 en la zona de box, esquives de ~2.9 studs en 0.32 s con frenado suave y animación del mismo largo; NPC igual.
- [x] Animación de mareo para «sin aire» (Dizzy Idle de Mixamo, 2026-11-30).

## Avance de Fase 3
### Parte A: golpes y saco — CERRADA el 2026-11-28 (aprobada por el dueño: golpes, esquive, guardia con ruptura y cámara)
- [x] Clic izquierdo = combo automático jab, jab, gancho, uppercut; reinicio a los 0.8 s; un clic al final de un golpe se guarda. El uppercut deja 0.18 s expuesto.
- [x] Espacio = esquive (hacia donde te mueves o hacia atrás), espera 0.9 s, gasta energía. Salto quitado.
- [x] Clic derecho mantenido = guardia: guantes a la cara, camina lento, no se puede pegar; recupera energía (40 %). Barra de guardia que baja con golpes bloqueados (chip de daño), se rellena sola y en cero se rompe (tambaleo 1.5 s, 3 s sin cubrirse). Cambio del dueño el 2026-11-28.
- [x] Celular: botones GOLPE, ESQUIVA y BLOQUEO (mantener).
- [x] Golpes con más anticipación y velocidad; KeyframeSequence nuevas Bloqueo y Esquive. Velocidad acelera los golpes.
- [x] Al conectar: sonido, temblor de cámara, pausa de impacto, destello con chispas, saco que se balancea y se calma.
- [x] Saco libre (sin E ni pantallas): servidor valida distancia, orientación y ritmo; Fuerza/Velocidad en fracciones, máx. 10 por stat por minuto, tope del rango.
- [x] Energía en servidor: golpes/esquive gastan, cansado (<20 %) más lento y gana menos, agotado 2 s en cero, se recupera al descansar; Stamina sube máximo y recuperación.
- [x] Validación rápida IA en Studio (ver PRUEBA_FASE_3.md, resultado rápido).
- [x] Ajustes tras la primera prueba del dueño (2026-11-28): golpes con pose de impacto clara y regreso rápido; uppercut ya no lleva el brazo atrás; brazo libre cubre la cara; esquive ~5 studs con «slip»; cámara de pelea en PC (mouse centrado, Ctrl suelta el cursor), cámara normal en celular.
- [x] Esquive por dirección (2026-11-28): A izquierda, D derecha, S/quieto pull back, W duck; relativo a la cámara, joystick en celular.
- [x] Prueba manual del dueño: aprobada el 2026-11-28. Celular real y dos clientes quedan para la prueba general de la Fase 3.
- [x] Subir el lote aprobado del boxeador antes de publicar (SUBIR_ANIMACIONES.md, Fase 7).
### Parte B: caminadora, pesas y pera
- [x] Caminadora (2026-11-28, ajustada el mismo día por el dueño): F para subirse; el jugador elige el nivel 1-10 con Q/E (− y + en celular), velocidad solo en el letrero de la consola; W/joystick para correr con cámara normal; si la cinta va más rápido de lo que aguanta tu Stamina o sueltas W, te arrastra y te caes con tropiezo; Stamina y energía por segundo según el nivel (máx. 10/min, tope del rango); en energía cero te bajas. Validación rápida IA hecha.
- [ ] Prueba manual del dueño de la caminadora.
- [x] Pesas viejas quitadas (minijuego de barra) y reemplazadas por la parte C.
- [x] Pera con golpes izquierda/derecha (Amateur): clic izquierdo = mano izquierda, clic derecho = mano derecha, alternar al ritmo mantiene la racha. Minijuego viejo quitado (2ª tanda, 2026-11-28).
### Zonas y gym grande (cambio del dueño, 2026-11-28)
- [x] Zona de gym (fuerza, cardio, pasillos, recepción): movimiento normal, Espacio = saltar, cámara normal; sin golpes, esquive ni bloqueo. Animación nueva `Parado` (relajado).
- [x] Zona de box: modo pelea al entrar (combo, Espacio = esquivar, bloqueo, cámara fija), aviso «Zona de box» y guardia; al salir todo vuelve a normal.
- [x] Servidor: ZoneService publica la zona; CombatService rechaza golpes, esquives y bloqueo fuera de la zona de box; sin salto en la zona de box; la guardia se suelta al salir.
- [x] Gym grande desde el repo: recepción, 3 zonas con pasillos, muros bajos y letreros grandes, 3 copias de cada estación que funciona, ring reservado y marcado, 17 lugares con candado (reemplazados por las estaciones reales en la 2ª tanda), espejos, bancas, bebederos, ventiladores y tapetes. Las 5 estaciones nuevas y la pera movidas sin romperse.
- [x] Validación rápida IA con captura aérea (ver PRUEBA_FASE_3.md, «Zonas y gym grande»).
- [x] Cambio suave (2026-11-28, pedido del dueño): cuarto de box con arcos «ZONA DE BOX» como únicas entradas, zona de transición (entrar 1.5 studs adentro, salir 3 afuera), cámara con transición de 0.5 s y mouse fijo al terminar, animaciones SubirGuardia/BajarGuardia mezcladas, luz cálida y sonido de box con fundido, aviso con fundido. Validación rápida IA hecha.
- [ ] Prueba manual del dueño de las zonas y el gym grande.
### Parte C: repetición con ritmo y cuerda para saltar
- [x] Sistema de repetición con ritmo (ApparatusService): F para subirse, clic = repetición con animación, clic antes de terminar = repetición mala (gasta energía, no da nada), Q/E = peso (letrero junto al aparato con el peso y tu máximo), peso máximo según Fuerza (si pones más, esfuerzo fallido), Espacio para bajarte, cámara normal, misma energía; el servidor controla ritmo, ganancia, máximo por minuto y tope del rango.
- [x] Press de banca (acostado, barra en las manos) y mancuernas (curl con las dos manos): Fuerza.
- [x] Cuerda para saltar: la cuerda gira sola; clic cuando pasa por los pies = salto; a destiempo o sin saltar = tropiezo y pierdes la racha; Q/E = velocidad de la cuerda; racha da extra: Stamina y Velocidad.
- [x] Validación rápida IA (ver PRUEBA_FASE_3.md, Parte C).
- [ ] Prueba manual del dueño de la parte C.
- [x] ~~Candados por rango reales (2ª tanda)~~ — quitados por el dueño el mismo día; el rango sube el nivel máximo de los aparatos: las estaciones de Amateur y Semi-pro solo se usan con ese rango o más; si no, «🔒 Se desbloquea en Amateur». Letrero de rango por estación (🔒/✔ según tu rango) y aviso de F con candado. StudioDebug `SetRank` para probar.
- [x] Resto de estaciones del gym completo (2ª tanda, 2026-11-28): sentadilla, dominadas, peso muerto, abdominales y llanta con mazo (repetición con ritmo), bicicleta (correr con W + Q/E), pera, saco doble y cuerda de esquive (zona de box), cada una con su animación. Validación rápida IA hecha (PRUEBA_FASE_3.md, «Segunda tanda»).
- [ ] Prueba manual del dueño de la segunda tanda.

## Fase 2 provisional: Parte B
- [x] Dueño elige V2 provisional con picos; suspende búsqueda de cuerpos/caras/ropa. Decisión del 2026-11-28.
- [x] BoxerRig con HumanoidDescription, catálogo fijo y opciones propuestas en Appearance. Registros existentes conservados; no se pide elegir otra vez.
- [x] Guantes propios provisionales unidos a Left/RightGripAttachment y tamaño limitado; sin capas de catálogo para los guantes.
- [x] Misma malla con cinco escalas; Bestia aproximadamente 52 % más ancho que Flaco en torso/brazos en la revisión. StudioDebug Physique permite prueba sin modificar datos.
- [x] Seis KeyframeSequence con jerarquía R15, marcadores y reproducción Animator. Sin escrituras Transform por frame. Controlador Animate estándar desactivado.
- [x] Guía de subida y rig de exportación generado en ServerStorage.BoxerAnimationExport. No hay assets publicados.
- [ ] Prueba manual del dueño de aspecto funcional, movimiento y golpes; primera elección con jugador nuevo, dos clientes y toque real.
- [x] Completar AnimationIds según el inventario de SUBIR_ANIMACIONES.md con IDs permanentes.

## Avance de Fase 2: boxeador y animaciones
Histórico de la primera implementación: las comprobaciones siguientes no satisfacen el criterio nuevo de mallas y KeyframeSequence.
- [x] R15 propio generado desde el repo: shorts, vendas, tenis, cabello y cara de bloques; ningún avatar personal ni asset/animación subido.
- [x] Creador con vista previa y tres opciones por campo en Config/Appearance; servidor valida y PlayerDataService guarda inmediatamente y en sus guardados habituales. Registros v1 sin apariencia siguen siendo compatibles; no se sobrescriben registros inválidos.
- [x] Cinco niveles en Config/Physique: promedios 1/25/75/150/300 aprobados por el dueño; tamaño adicional de brazos/hombros por Fuerza. Cambios de tamaño en servidor replicados en vivo.
- [x] Módulo reutilizable de guardia, jab, gancho, uppercut, correr y cansado. Clic izquierdo alternado/clic derecho y botones táctiles; servidor controla frecuencia, sin daño ni premios. Cansado disponible para Fase 3 y mediante StudioDebug, todavía sin sistema de energía.
- [x] 2026-11-28: creador y selección por botones; Flaco→Marcado mediante StudioDebug; reconexión conserva apariencia y no vuelve a preguntar; W mueve/anima; golpes observados en fotogramas; cansado y reaparición correctos. Rechazo de duplicados/nombre inválido. Stats restaurados a 1, Studio en Edit.
- [x] Rojo arrancado en localhost:34872. Tras Connect confirmado, Studio seguía con fuentes antiguas; se aplicó alternativa MCP con las fuentes exactas del repo. No se guardó/publicó ni se crearon copias de lugar.
- [ ] Prueba manual del dueño: `docs/PRUEBA_FASE_2.md`; dos clientes reales y toque real. Musculoso/Bestia verificados por configuración/pruebas locales, aún sin revisión visual en sesión de jugador (Novato tiene tope 100).

## Base ya hecha (versión anterior del gym, se reutiliza en la Fase 3)
- [x] Gym generado desde src: entrada, piso, paredes, ring futuro marcado y ocho puestos (dos de cada tipo), con letreros de ocupación.
- [x] ProximityPrompts y reserva servidor: una persona por puesto, una ronda por jugador; liberación por fin/cancelación, alejamiento, muerte, salida o timeout.
- [x] Cuatro minijuegos con Espacio y botón de pantalla, Theme compartido y aviso de máximo de rango.
- [x] Balance aprobado: 20 s, 5 s de descanso y máximo +4 por stat; parámetros en Training.lua. El servidor limita score, duración, frecuencia y premio, usando PlayerDataService.
- [x] Validaciones locales y Studio: Saco/Fuerza+Velocidad, Caminadora/Stamina, Pesas/Fuerza+Defensa, Pera/Velocidad+Defensa; paneles y resultados correctos, 99→100 y aviso. Resultados simulados desde StudioDebug tras duración real; no se completaron manualmente todas las rondas.
- [x] Entrada real por prompt E, barra de Caminadora y repetición de Pesas con teclado; panel/botón en celular emulado, cancelación mantiene descanso. Stats de prueba restaurados a 1.
- [ ] Prueba manual del dueño con teclado, toque real, dos jugadores y persistencia de premios. Guía histórica: `docs/PRUEBA_GYM_ANTERIOR.md`; el nuevo entrenamiento corresponde a Fase 3.

## Avance de Fase 1
- [x] DataStore con UpdateAsync, autoguardado cada 60 segundos, salida y cierre del servidor.
- [x] Bloqueo por sesión y rechazo de registros inválidos; carga fallida nunca guarda valores iniciales sobre datos existentes.
- [x] Candado ajeno vigente: conserva Cargando, reintenta cada 2 s hasta 30 s; pruebas locales de liberación, vencimiento, timeout sin escrituras y cancelación al salir/cerrar.
- [x] Fuerza, Velocidad, Stamina y Defensa iniciales en 1; topes Novato 100, Amateur 250, Semi-pro 500 (aprobados por el dueño el 2026-11-26).
- [x] Rango y puntos persistidos; atributos del jugador publicados por el servidor.
- [x] HUD simple con tema central y aviso «Tu progreso no se está guardando».
- [x] Validación rápida local con DataStore simulado y mapeo Rojo, sin crear archivos de lugar.
- [x] 2026-11-26 17:12: Play mediante MCP en placeId `111090309292395`; atributos servidor y cliente: cuatro stats en 1, Novato, PuntosRango 0, EstadoDatos Listo.
- [x] 2026-11-26 17:22: MCP confirmó los nueve scripts idénticos al repo, StatsHUD LocalScript y Services.StudioDebug ModuleScript. En Play, StudioDebug BindableFunction funcionó.
- [x] Revisión MCP (104 s): stats iniciales 1/Novato/Listo; Fuerza 37 reflejada en HUD; espera de más de 60 s, Stop/Play y Fuerza 37 conservada; 999 limitado a 100; Fuerza restaurada a 1.
- [x] Revisión MCP de cierre (6 s): Defensa 12 conservada tras Stop inmediato antes de autoguardado; restaurada a 1 y Stop. Todos los stats terminaron en 1.
- [x] HUD inspeccionado visualmente en PC e iPhone 17 Pro emulado, horizontal y vertical: texto legible y sin superposición con los controles táctiles. Simulador devuelto al viewport normal.
- [x] Dueño confirma panel y cierre de Fase 1 el 2026-11-26; prueba del aviso sin API Services trasladada a Fase 7. Guía conservada: `docs/PRUEBA_FASE_1.md`.

## Problemas conocidos
>>>END

- Rojo (2026-11-30): si Studio se abre sin el plugin de Rojo conectado, se puede sincronizar con `python tools/mcp_sync.py <carpeta>` y ejecutar los `sync_N.lua` en el modelo Edit por MCP (copia exacta de src/). El servidor se arranca con `~/.rokit/tool-storage/rojo-rbx/rojo/7.7.1/rojo.exe serve default.project.json --port 34872` (el `rojo` de rokit falla porque el proyecto no tiene manifiesto).
- MCP de Roblox Studio para Claude Code: **configurado el 2026-11-28** para esta carpeta (alcance local, guardado en `C:\Users\Carlos\.claude.json`). Servidor `Roblox_Studio`, comando `cmd.exe /c C:\Users\Carlos\AppData\Local\Roblox\mcp.bat`. `claude mcp get Roblox_Studio` da «Connected». Toda sesión nueva de Claude Code abierta en esta carpeta ya trae las herramientas `mcp__Roblox_Studio__*`: no hay que volver a configurarlo. Si falla: Studio debe estar abierto y con el MCP activado en los ajustes del Asistente. Ojo: si se vuelve a añadir desde Git Bash, `/c` se convierte en `C:/`; usar PowerShell o editar el JSON a mano.
- En este lugar el PlayerModule de Roblox aparece en StarterPlayer y no en PlayerScripts; el código del cliente no depende de él (lee teclas y MoveDirection). No cargar otra copia: duplicaría los controles.
- Capturas de pantalla por MCP salen negras si la ventana de Studio no está al frente; en ese caso medir poses por números o pedir al dueño que traiga Studio al frente.
- Resueltos los bloqueos de las 17:12: se usa StudioDebug para acceder a la sesión activa. Studio tenía DOS objetos llamados StarterPlayerScripts (un LocalScript antiguo vacío y el contenedor correcto); se retiró por MCP el duplicado antiguo y se sincronizaron las fuentes exactas del repo. StatsHUD ahora existe y funciona.
- Asset 203785492 localizado en `Plugins/RojoManagedPlugin.rbxm`, `Sounds.Notification`. Es del plugin Rojo; no se encontró en propiedades/scripts del lugar ni en src. Plugin intacto según instrucción del dueño; sus avisos pueden seguir en Output.
- Identidad resuelta: el dueño confirmó el único lugar autorizado, placeId `111090309292395`, universeId `10779249165`. El nombre visible es irrelevante; seleccionar el studio_id cuya entrada MCP tenga ese placeId. No usar otro ID ni un Place1 sin guardar.
- Graphify resuelto el 2026-11-26: instalado temporalmente con Python nativo 3.12 (el Python MSYS causaba incompatibilidad de dependencias). Grafo automático code-only en `graphify-out/GRAPH_REPORT.md`, `graph.json` y `graph.html`; no usa modelos externos. Las tablas de configuración pueden no generar símbolos AST propios.
- Personaje B (2026-12-07): los scripts del juego no pueden escribir SurfaceAppearance; vienen en `AparienciaBoxeador.model.json` y el servidor las clona. Si falta esa carpeta en ReplicatedStorage, el personaje sale con la textura simple (manchas) y un aviso en Output. `mcp_sync.py` la copia (Rojo también, por ser plugin).
- El ejecutable `rojo` en PATH es un shim de Rokit sin manifiesto; el sourcemap pasó usando el binario instalado de Rojo 7.7.1 directamente.

## Siguiente paso
Carlos elige tamaño en COMPARACION_GUANTES.html y revisa el bloqueo/ajuste de manos; también prueba PRUEBA_LECTURA_COMBATE.md (avisos, perfecto, aperturas y pausas); luego completa el recorrido de PRUEBA_SOLO_BOXEO.md. Fase4 sigue abierta.

## Preguntas pendientes
- Jugadores por servidor (provisional 12).
- Nombre definitivo del juego.
