# Decisiones

## 2027-01-02 · Premios de comunidad y ajustes a la tele · [claude]
- Nada de premios por like ni favorito (Roblox lo prohíbe): solo un aviso sin premio, después de ganar, una vez por visita y desde la 3.ª pelea. Ningún texto del juego ni comentario del código nombra redes sociales.
- El grupo se revisa con `IsInGroup` en el servidor al entrar y al tocar «YA ME UNÍ» (con 8 s de espera entre toques). Si Roblox no contesta, no se entrega nada y en esa visita no se activan el título ni el +10 % (se intenta otra vez con «YA ME UNÍ»).
- La caja del grupo se guarda como entregada ANTES de darla, para que nunca salga dos veces. Si sale del grupo conserva lo que ya recibió, pero pierde el título (se esconde) y el +10 %.
- El +10 % se multiplica y se corta en x2: con pase x2 o potenciador no da más.
- El botón GRUPO va arriba junto al engrane de Ajustes (no en la columna de la derecha, que ya tiene 5 botones). CÓDIGOS va como fila dentro de Ajustes.
- Los códigos se comparan en mayúsculas y sin espacios; vencen al final del día indicado. Tope: 5 intentos por minuto y 15 códigos malos por visita.
- Tele: en PC y tablet el panel grande de porras se cambió por una barra chica abajo que se encoge a APOYAR a los 4 s sin tocarla; «¿A quién apoyas?» sale solo después de elegir la porra. En celular queda el botón APOYAR como estaba.
- «K.O.» va arriba del todo, sobre la franja negra de cine, para no tapar a los peleadores.

## 2027-01-01 · Cámara de transmisión para los espectadores · [claude]
- Solo al estar SENTADO en una banca de espectadores (de pie junto a las bancas sigue la cámara normal, para caminar al puesto o a los tapetes).
- Sin pelea en ese ring, la tele hace una vuelta lenta alrededor del ring vacío con «Esperando la próxima pelea», en vez de volver al personaje: se ve mejor, avisa que esa banca es para ver peleas y al empezar una pelea la tele ya está lista. LEVANTARSE regresa la cámara al personaje.
- Las tomas bajas (lateral, hombro, acercamientos, KO, ganador) nunca salen del cuadro del ring: así no cruzan cuerdas ni postes. La abierta y la que gira van arriba de las cuerdas y del lado contrario al letrero del ring. Si una pared se cruza, la cámara se acerca.
- La tele filma siempre del lado del público (la lateral no brinca de un lado a otro).
- Mientras miras la tele se esconden los menús del juego (rango, monedas, botones de la derecha); se quedan el panel de porras, los avisos de porras y los controles de Roblox. En la cámara lenta del KO también se esconde el panel de porras (2 s).
- Los cortes por golpe fuerte y por porra solo pasan en modo AUTO; el KO y el ganador salen en todos los modos.

## 2026-12-28 · Zona de espectadores con porras al ring que miras · [claude]
- Se usan las bancas que ya había entre el pasillo y cada ring (no se agregan gradas nuevas): 3 asientos por banca, 48 en total.
- La zona de espectadores es zona segura: ahí no hay modo pelea (Espacio salta y te levanta, nadie te pega, cámara normal), aunque esté dentro de la zona de box.
- La porra va al ring que el servidor ve que estás mirando (atributo `Espectador`), no al «más cercano». Desde la tienda normal sigue yendo al ring con pelea más cercano.
- Colores del apoyo: contra Beto el jugador es AZUL (como en su pantalla de pelea) y Beto ROJO; entre jugadores, el del tapete rojo es ROJO y el del azul AZUL.
- El puesto solo vende lo que ya existía (4 festejos, x2 Monedas 15 min y pase VIP). No se creó ningún producto.

## 2026-12-22 · Balance normal (no «chetado») y físico Flaco · [carlos-claude]
- Decisión de Carlos: Marcado todavía se veía ancho; todos usan «Flaco», el físico de un jugador nuevo, sin ensanche.
- Con 500 los golpes pegaban demasiado y se veían acelerados. Valores finales: Fuerza, Velocidad y Defensa 250 (nivel Amateur), Stamina 100 (energía 150).
- Bajar Fuerza y Defensa juntas casi no cambia el daño (se compensan), así que el daño se ajusta con `Config/Fight.lua` → `DamageScale` 0.35 → 0.22: cada golpe limpio quita el 29 % de su daño base. La velocidad se ajusta con `Config/Combat.lua` → `SpeedDivisor` 250 → 1000: con Velocidad 250 los golpes duran el 80 % de su animación (antes llegaban al tope de 60 %). Los esquives no dependen de la Velocidad y no cambian.

## 2026-12-22 · Físico normal y Stamina 100 · [carlos-claude]
- Decisión de Carlos: «Bestia» se veía muy gordo. Todos usan el físico normal. Un jugador nuevo de antes salía «Flaco» y Carlos pidió que no fuera Flaco, así que se usa «Marcado» (el de escala 1, sin estirar ni encoger). `Config/Physique.lua` → `Fijo`.
- La Stamina es 100 para todos, también Beto (`Config/Stats.lua` → `FixedByStat`). Las demás stats siguen en 500. No se tocaron los costos de los golpes: con 150 de energía se pelea en ráfagas de 5–6 combos y hay que cubrirse para recuperar, que es la idea.

## 2026-12-21 · Solo pelea: sin entrenamiento ni stats · [carlos-claude]
- Decisión de Carlos: el juego deja de tener entrenamiento y stats, como Untitled Boxing Game: gana el que juega mejor.
- Todos pelean con las stats fijas de Semi-Pro al máximo (500), también contra Beto. El físico queda en «Bestia» para todos (solo estético; se puede cambiar en `Config/Physique.lua` → `Fijo`). Las animaciones por físico siguen funcionando (usan el nivel 5).
- El rango sube por puntos de victorias PvP (números en `Config/Stats.lua` y docs/ECONOMIA.md). Beto y las victorias por abandono no cuentan. A los jugadores con datos se les respeta el rango que tengan.
- El gym es zona de práctica (cuenta golpes y combos, no da nada). El producto x2 Entrenamiento (3749080078) ahora es x2 XP del pase.

## 2026-12-21 · El juego se llama «Jab Legends» · [carlos-claude]
- Decisión de Carlos: el nombre del juego es «JAB LEGENDS». Reemplaza el logo provisional «CLUB DE BOXEO» (2026-12-08) en:
  - la lona y el faldón del ring;
  - el letrero de la entrada;
  - las puertas de vidrio;
  - el póster «GRAN PELEA».
- «Club de campeones» se queda como nombre del gimnasio.
- Pantalla de carga propia en ReplicatedFirst (`PantallaCarga.client.lua`). Usa el ícono `docs/referencias/icono_jab_legends.png`, subido con el OK de Carlos.

## 2026-12-21 · Cámara fija en pelea y portal de torneo · [carlos-claude]
- La cámara de pelea mira siempre al rival y voltea al personaje. Es lo que pidió Carlos para celular, como Untitled Boxing Game.
- Junto a las cuerdas la cámara no sale del ring y sube en lugar de alejarse. Así ni cuerdas ni postes tapan la vista.
- Cambio de Carlos (mismo día): queda APAGADA por defecto y la pelea usa la cámara de antes. Quien la quiera la activa en Ajustes. La opción se guarda en el campo Audio (CamaraFija), es opcional y los datos viejos siguen siendo válidos.
- Mientras no haya torneos, el portal y el botón TORNEOS solo avisan. La ventana «PRÓXIMAMENTE» queda para cuando Config/Torneo.Activo sea true.

## 2026-12-21 · Sala VIP y paisaje · [carlos-claude]
- Carlos eligió:
  - Cofre VIP de 150 monedas al día, sin x2 y fuera del tope por hora.
  - Guantes exclusivos con el nombre «Corona VIP».
- El VIP no da ventaja en pelea. El ring privado da los mismos premios y solo quita la espera.
- La cámara normal se aleja como máximo 28: la cámara de Roblox atraviesa el vidrio y dejaba ver el vacío.
- El paisaje usa piezas simples sin luces propias, para seguir en 120 luces.

## 2026-12-21 · Reproducción con IDs permanentes · [codex]
El cliente usa el nivel de Fisico en la precarga y la reproducción. Conserva las pistas cuyo ID no cambia al crecer, y mantiene las reglas de bucle y prioridad cuando sustituye las demás. El KO espera una duración válida antes de congelar su último cuadro. Cada operación e ID se conservan en el CSV para evitar duplicados al reanudar.

## 2026-12-21 · Animaciones por físico · [codex]

Usar cinco destinos por movimiento y compartir el ID cuando las secuencias de dos o más físicos sean idénticas. El jab de Marcado atravesó la cabeza de Flaco en 2 de 90 muestras. El ajustado a Flaco no tuvo cruces en 108. El lote propuesto baja de 240 a 196 subidas conservando las poses de cada nivel. [Detalle y límites de la medición](SUBIR_ANIMACIONES.md).

## 2026-12-21 · Seis rangos · [claude]
Carlos pidió al menos 5 rangos. Se usan los 6 que ya tenía el diseño, en el mismo orden, con el tope de stats doblándose desde Semi-pro (500, 1,000, 2,000, 4,000). Los colores siguen la escala de botones que ya existía en UISprites. Más adelante cada rango tendrá una insignia de Roblox para que Bloxlink dé el rol con el mismo nombre en Discord.

## 2026-12-20 · Cajas y recibos de Box V1 · [codex]
La tienda y el pase esperan la autorización de Roblox incluso para la Básica, porque ahora las monedas también se obtienen con Robux. El servidor sigue decidiendo el permiso. La región del emulador por sí sola no activó la restricción. La prueba de recibos usa los IDs configurados de productos y cajas, sin alterar la configuración durante la prueba.

## 2026-12-20 · El Club en las ventanas del juego · [carlos-codex]

Se mantienen el contenido, las posiciones y las dimensiones de los controles aprobados. UIKit reutiliza el cuero, las placas, la medalla y los círculos ya subidos. Los fondos se dividen en nueve zonas para conservar esquinas y tornillos. La X usa el círculo rojo dentro de la medalla. Las tarjetas conservan el color de rareza y la pelea conserva sus colores de esquina.

Las texturas se encuentran en la precarga compartida de TiendaArte. Se reutilizan las pestañas y el selector de títulos. Equipo conserva solo la última cuadrícula y la renueva cuando cambia la categoría, el inventario o la selección equipada. Se detiene la animación al ocultar el visor. El salto de Aterrizaje de superhéroe usa el encuadre de la animación completa dentro del mismo recuadro.

La tienda muestra los productos y las monedas en Ofertas, el acceso VIP en Pases y el saldo insuficiente en Cajas. El diálogo de pago es de Roblox. Se conserva su funcionamiento y no se simulan botones de cobro.

## 2026-12-20 · Tamaño y acabados del Club · [carlos-codex]

En PC se usan botones de 238 × 77 en vez de 366 × 118, con 12 unidades libres entre ellos. Stats y GYM al 75 %, energía al 87 % con barra interna más fina, monedas al 77 %. En móvil se mantiene la escala de Stats y GYM. Los botones pasan de 158 × 35 a 153 × 38 y se separan 3 unidades para facilitar el toque. Roblox conserva su zona superior.

La placa dorada ocupa por sí sola la superficie de cada control. Superponerla al fondo anterior dejaba un rectángulo visible en las esquinas transparentes. Los iconos rojos y dorados son exclusivos del HUD y no modifican los objetos del inventario.

## 2026-12-20 · HUD del Club · [codex]

Se adopta la opción 3 sin cartel central. La corona acompaña a las victorias, la placa indica el rango y el denominador usa el tope real del jugador. Se mantienen el acceso al gym y las cinco acciones en sus lados originales. En teléfono se acorta la separación vertical de las filas y se conserva el plegado.

Los 16 iconos aprobados comparten un atlas. Los acabados nuevos tienen un ID independiente en TiendaArte para permitir su revisión antes de subirlos. Mientras el ID esté vacío se usan los recursos existentes. La herramienta local solo carga píxeles en el cliente de Studio durante Play. La ruleta admite recorte horizontal en su tira en movimiento y continúa comprobándose en vertical.

Al iniciar el servicio se publica la energía si el jugador ya apareció y todavía no tiene sesión de combate. Se utiliza la misma inicialización que en cada aparición sin alterar el cálculo ni guardar datos.

## 2026-12-20 · Equipo y perfil privado de Studio · [codex]

- Un solo render por guante en tarjetas, probabilidades, tienda, ruleta, premio y pase. La carga tardía del render ya no puede dejar un segundo par por encima. El modelo del lateral de Equipo sigue en 3D.
- Se usa el atlas aprobado con dos posiciones vacías. Las propuestas de lobby y los dos iconos revisados quedan para decisión de Carlos.
- Para evitar premios reales, el servidor exige Studio, lugar 111090309292395, universo 10779249165, nombre exacto, UserId 5033842342 e interruptor activo. Si hay diagnóstico en memoria manda este último. La primera prueba copia el perfil de solo lectura. El candado, autoguardado y cierre se dirigen al almacén separado de la sesión. Se excluyen las escrituras en clasificaciones. Un fallo del almacén de prueba no abre el normal para guardar. VIP se simula en el servidor, sin registrar compras. Al volver al modo de prueba se repone el mínimo de monedas y el catálogo completo. Una sesión publicada no cumple IsStudio.

## 2026-12-20 · Interfaz, visor y mezcla local · [codex]

- La petición de música y público sustituye la decisión anterior de silenciar el ambiente. Dos canales, música al 40 % y efectos al 100 % por defecto. Fundido de 1,25 s. El servidor valida porcentajes enteros de 0 a 100 en el campo opcional Audio del perfil. No se migran perfiles ni se cambia el balance.
- Equipo mantiene un solo modelo mientras sigue abierto. Al cambiar el guante relee sus uniones. La cámara y la pose siguen cada cuadro, con efectos planos a un máximo de 24 actualizaciones/s. Se libera al cerrar.
- Se usa arte de Blender ya aprobado y una única hoja pendiente para insignias. El detector mide alfa, escala y rotación antes de intersectar con los contenedores. Si no se puede abrir el recurso informa SIN ALFA. Las capturas siguen siendo necesarias para modelos 3D, brillos, elementos decorativos y composición.

## 2026-12-20 · Los guantes siempre con su render de Blender · [claude]
- Donde salga un guante (equipo, cajas, pase, ruleta, premio) se usa su render de `Config/GloveIcons`, con el aura de su rareza detrás, igual que en la tienda. Ya no se usan los guantes 3D chiquitos de frente; quedan solo de respaldo mientras carga la imagen.
- El render se recorta con ImageRectOffset/ImageRectSize (61,110)/(390,390) porque trae margen. jade_t1 va sin recorte. Un guante nuevo se renderiza con `tools/guantes/iconos_guantes.py` y se enseña antes de subirlo.
- Los muebles que se arman dentro del gym (`GymDecor`) se colocan con `O +` como los bloques: `MueblesKit.Place` recibe coordenadas del mundo.

## 2026-12-20 · Sin barritas // y se queda el estilo actual · [claude]
- Carlos decidió quedarse con la fuente y los recuadros actuales. No se aplica ninguna propuesta de `hoja-estilos.html`.
- No se usan barritas // decorativas en ninguna parte (títulos, tienda, pase, VS, resultado, botones). Los separadores de texto van con «·». Sí se quedan:
  - la franja diagonal que parte el VS y el resultado
  - las fracciones («57 / 500»)

## 2026-12-20 · Revisión de UI antes de cada commit y tienda armada una vez · [claude]
- Toda la interfaz pasa por `tools/revisar_ui.sh` antes de un commit que toque UI, en PC, tablet y celular, y el commit va con 0 hallazgos. El detector ignora a propósito:
  - las piezas de la piel (marco, halo, sombra) y los brillos o efectos (nombres Brillo, Energia, Halo, Sombra…)
  - las capas de clic invisibles
  - lo que queda tapado por una ventana opaca
  - cualquier pieza con el atributo `Desborde = true`, para cuando algo sale del borde a propósito
- Las pantallas a pantalla completa con fondo semitransparente (VS, resultado) van en la zona segura del dispositivo (`DeviceSafeInsets`) con el fondo estirado más allá, en vez de `ScreenInsets.None`.
- La tienda se arma una vez al entrar, con una página por pestaña. Se cambia de pestaña mostrando u ocultando, y solo se redibuja la página cuyos datos cambian. La memoria extra es poca (4 páginas) y la primera apertura ya no espera.
- Las imágenes de la interfaz se precargan dibujándolas una vez a 2 px y casi transparentes: PreloadAsync solo descarga, y una imagen nunca dibujada no está lista al abrir.

## 2026-12-19 · Muebles de Blender por material de Roblox · [claude]
- Cada mueble se sube como un modelo con una MeshPart por material de Roblox (Metal, WoodPlanks, Glass…) en vez de una textura horneada: no hay imágenes extra que subir, se ve con los materiales PBR del juego y el color se cambia por código (máquinas roja y azul, asientos rojo y azul).
- Un modelo por mueble, cargado una vez y clonado en cada copia (`MueblesKit`). Sin id, se quedan los bloques de antes.
- El costal visual va soldado al saco de física: las colisiones y los golpes no cambian.
- El puesto del lobby muestra el mismo render de la caja de la tienda en un BillboardGui (siempre de frente), para que sea literalmente la misma caja.
- En celular, los controles táctiles de Roblox se esconden mientras hay una ventana abierta y el menú de la derecha mientras boxeas.

## 2026-12-19 · Pase de temporada: 5 niveles por página y celdas reusables · [claude]
- El camino muestra 5 niveles (2 filas) por página con flechas, como el objetivo de Carlos, en vez de 30 en un carrete. Las 10 celdas se crean una vez y se reúsan; los cambios de XP o de misiones actualizan en su lugar.
- El arte del pase sale de Blender con el personaje del juego (sin IA). Mientras un id esté vacío en `TiendaArte.Temporada`, se ve el ícono de siempre.

## 2026-12-19 · Estilo claro en todo el edificio · [claude]
- Carlos pidió paredes blancas, pisos oscuros, neón en rings y tableros, y luz clara con Bloom suave, tomando solo el estilo de sus referencias.
- Se hace con una pasada final, `EstiloClaroPass` (`Config/Art.Claro`), en vez de reescribir cada constructor. Así la distribución aprobada no se toca y `Enabled = false` regresa al ladrillo.
- El neón de cuerdas y bases no lleva luz: el brillo lo da el Bloom. Los tableros cambian su foco por una PointLight, así que el total de luces no sube.

## 2026-12-19 · Avatar real en pantallas · [claude]
- El avatar de Roblox de cada jugador (HumanoidDescription) se muestra en VS, en las barras y en el resultado. En el ring se sigue peleando con el boxeador del juego, como pidió Carlos.

## 2026-12-19 · Sparring: 3 primeras del día de 3 a 5 · [claude]
- Las 3 primeras peleas del día contra Beto dan de 3 a 5 puntos repartidos por lo hecho. Después vuelve la caída ×0.8 hasta el tope de 12 del día. Pedido por Carlos.

## 2026-12-18 · Stats por pelear · [claude]
- Cada pelea terminada da stats según lo hecho: golpes a Fuerza, esquives a Velocidad, bloqueos a Defensa, y tiempo y rounds a Stamina. Pedido por Carlos.
- Sparring contra Beto rinde ×0.45, cada pelea del día vale ×0.8 de la anterior y hay tope de 12 al día. PvP tiene tope de 60 al día para que no se regalen stats entre cuentas.
- El gym sigue siendo lo principal: hasta 4 por minuto en un stat, contra unos 12 repartidos en una pelea PvP de 3 minutos.
- Campo guardado nuevo y opcional `Peleas`. No cambia los datos que ya existen.
- Números en `Config/Fight.StatRewards`; explicación en [ECONOMIA](ECONOMIA.md).

## 2026-12-18 · Tableros en muro inclinado · [claude]
- Los 3 tableros del lobby van en un muro inclinado hacia el spawn y el spawn gira 3° (`Gym.SpawnYaw`), para que el panel de stats en PC no los tape. Inclinar cada tablero por separado hacía que se taparan entre ellos.

## 2026-12-18 · Lobby final al estilo de los simuladores populares · [claude]
- Por pedido de Carlos reemplaza la plaza M2 y la paleta cálida de «Un solo estilo para todo el edificio». La luz global vuelve a la de 8a5d19f.
- Tienda y clasificación no son cuartos: la tienda es un puesto abierto junto al spawn que se abre al acercarte, y la clasificación son 3 tableros en la pared. El spawn mira a los rings, la actividad principal.
- Color fuerte solo en letreros y luces. Nada de flechas ni caminos de color en el piso.
- Tabla nueva de Fuerza en OrderedDataStore (`BoxFuerza_v1`), solo para el tablero del lobby. No toca los datos guardados del jugador.

## 2026-12-18 · Un solo estilo para todo el edificio · [claude]
- Luz ámbar, ladrillo viejo y duela en todas las zonas, por pedido de Carlos. Reemplaza «Luz de mañana fría (opción F)» y la luz fría de «Rarezas y luz de día». `Ambiente.Cool` queda apagado.
- La paleta, los materiales, los colores de cada entrada y la lista de objetos están en [GUIA_ESTILO_MAPA](GUIA_ESTILO_MAPA.md); cualquier zona nueva debe seguirla.
- El lobby se arma en `LobbyPlaza` con medidas de `Config/Plaza.lua`. Borra al arrancar lo viejo que queda tapado y reubica el portal del gym, la puerta VIP y el tablero; esos sistemas no cambian.

## 2026-12-18 · Lobby y muestras de la tienda · [codex]
Las cinco miniaturas de Cajas usan CosmeticPreview estático, los moldes equipables y sus mapas. Se desactiva la emisión solo en las miniaturas para conservar detalle en dorados y rojos. El VS, la ruleta y el pase se conservan. Las vistas 3D de cajas, probabilidades y equipo se desmontan al cerrar. Se conservan los identificadores para reconstruirlas al volver.

La navegación pasa a franjas anchas con flechas y placas sobre puertas, tablero y mostrador. Se reutilizan las variantes DuelaMadera y LadrilloViejo. El menú táctil agrupa seis acciones en dos columnas y mantiene Festejo fuera de la zona de salto. Sin subidas de recursos ni cambios de precios o reglas.

## 2026-12-18 · Nivel en curso y recursos de presentación · [codex]
El pase muestra el nivel que se está completando. El primero va de 0 a 200 XP y el último se completa a 6000. El servidor conserva los registros de cobro, rellena los huecos gratuitos y mantiene los exclusivos premium en 10, 20 y 30. Los premios nuevos son cosméticos o moneda. Para títulos se reutiliza el desbloqueo de título y color del perfil. Si ya se desbloqueó en el perfil se dan 300 monedas. Las cajas premium del pase requieren permiso afirmativo, con alternativa de 600 monedas. Ver ECONOMIA.md.

La ruleta dibuja solo la franja visible y sus vecinas. Las flechas del pase usan el tamaño real del área desplazable después de la escala. Las rutas son visuales y los umbrales de calidad afectan únicamente a efectos del cliente. Se conserva el escenario actual, los atlas compartidos y los radios de streaming. Las mediciones breves en Studio no sustituyen la prueba manual.

## 2026-12-18 · Se conserva la identidad de la interfaz anterior · [codex]
Carlos descartó U1, U2 y la mezcla. La base es docs/maquetas-ui, con azul oscuro, oro e iconos de colores en su posición actual. Las nuevas referencias solo sustituyen la composición de VS y Cajas. El mapa espera otra decisión.
- VS usa dos clones locales del rig y una muestra de Guardia con ajuste de hombros y codos para retrato. La camiseta negra, los guantes y el cinturón de esquina solo se aplican en el visor. Beto muestra que es sparring porque no dispone de victorias ni racha. En PvP los atributos provienen de cada Player. El contador reparte 3, 2 y 1 dentro del VS existente. Se conservan las poses posteriores, el botón de saltar y los tiempos del servidor.
- Cajas conserva las pestañas y el acceso a contenido detallado. Las muestras se filtran por Cosmetics.Pool y probabilidades positivas. La interfaz usa las fechas de Monetizacion.Season para el aviso. Cosmetics.Season sigue gobernando los premios de invierno y tiene otro intervalo. Solo cambió la fecha que aparece en el aviso, sin alterar qué puede salir.
- Cuando un atlas no termina de cargar, UIKit muestra formas e iconos de respaldo con relieve y contraste. Se reutilizan imágenes del proyecto. Ninguna subida a Roblox.

## 2026-12-18 · Prioridad del primer cuadro y del VS · [codex]
El perfil de luz y el ring ya estaban en el primer cuadro observado. La espera incluía la plantilla de mallas y la generación de clips locales. Se mantiene la luz aprobada. Se piden las partes R15 en paralelo y se enfoca el club con un indicador temporal mientras llega el personaje. Materiales e imágenes se precargan sin bloquear la vista. UIKit dibuja un respaldo con contorno hasta tener el atlas.
En Studio se divide el trabajo de corregir cruces entre cuadros con un presupuesto orientativo de 6 ms por controlador. Se priorizan reposo, pose equipada y movimiento. En publicado sigue la carga de IDs. El VS precarga sus recursos y busca ambos retratos si la réplica llega tarde. Reserva al menos 1,25 s visibles mientras el servidor siga en presentación, a costa de la primera pose si hace falta. Respeta Saltar y el reloj del servidor. Ningún cambio a golpes, tiempos de pelea, XP, compras o guardado.
El acceso verde abre la misma pestaña Temporada. Los IDs pendientes afectan a la compra premium. Los mapas y estilos del índice son propuestas independientes y no se autoriza su aplicación con esta entrega.

## 2026-12-18 · Monetización solo cosmética o de comodidad · [claude]
- **Lo que se vende con Robux:** nunca cambia el daño, la defensa, la velocidad, la energía, las probabilidades de las cajas ni el tope de stats de cada rango. Todo está en `Config/Monetizacion.lua` con IDs vacíos, que se crean al publicar.
- **x2 Entrenamiento** es la única compra que acerca a la ventaja: dobla lo que sube cada golpe durante 15 min, pero el tope del rango no cambia, así que solo llegas antes al mismo límite. Se hizo porque Carlos lo pidió. Si se quiere quitar, basta con dejar su ID en 0.
- **Monedas dobles:** el boost y el pase no se suman (x2 como máximo). El tope por hora se cuenta antes de multiplicar.
- **Caja básica:** como ya hay monedas que salen de compras, en cuanto exista un ID que dé monedas la caja básica se trata como objeto aleatorio pagado y se oculta donde PolicyService lo prohíbe. En esos países, la caja del pase gratis se da en monedas.
- **Temporada 1:** del 2026-12-18 al 2027-01-22 UTC. Los exclusivos llevan `Pase="T1"` y no entran en cajas. Las recompensas se entregan solas al subir de nivel, y el premium comprado tarde entrega todo lo que ya alcanzaste.

## 2026-12-18 · La interfaz v2 parte de la actual (A), no de B · [claude]
Carlos quiere mejorar la interfaz que ya tiene el juego (maquetas de `docs/maquetas-ui/`), no cambiarla de estilo. La propuesta B de Codex (`docs/maquetas-ui-b/`) queda solo como ejemplo de lo que hay que evitar, y ya no vale la decisión del 17/12 «Estilo B limitado a combate». Las maquetas v2 usan el mismo kit y no se aplican al juego hasta que Carlos las apruebe. Sonidos de respuesta: solo los gratis que ya trae Roblox o el juego.

## 2026-12-17 · Estilo B limitado a combate · [codex]
Carlos eligió el estilo B para pelea, VS y resultado. La variante de barras queda a elección antes de la integración. Las maquetas usan el mismo caso de daño y retratos ilustrativos para comparar. Los puntos de asaltos ganados son de muestra. El resultado vigente por KO o daño acumulado se mantiene. La tienda y las interfaces ajenas al combate conservan su diseño.

## 2026-12-17 · Perfil de guantes, accesos y alternativa B · [codex]
- Se sustituye el criterio de piezas volumétricas de la revisión anterior. Comunes y raros usan exclusivamente la malla y su acabado. Los trazos a partir de Épico siguen el dorso con radios de diseño de 0,125 o 0,195 unidades de malla. Se mantienen hitbox y datos.
- El eje central une aparición y rings. Tienda y clasificación flanquean el paso. Las bancas se apartan del recorrido. Las flechas laterales llevan al portal y al podio informativo de torneos. Los prompts reutilizan las ventanas existentes.
- B se compara en HTML independiente para probar la navegación inferior y la selección de equipo en dos paneles antes de considerar cambios al HUD.

## 2026-12-17 · Clasificación con tres tablas y racha de victorias · [claude]
La racha se guarda en dos campos opcionales nuevos (`Racha`, `MejorRacha`) del registro del jugador; la tabla «Racha de victorias» ordena por la mejor racha. Cada tabla es un OrderedDataStore aparte, leído cada 3 min por el servidor; el cliente nunca lee el DataStore. Torneos queda solo como ventana informativa hasta diseñar las reglas.

## 2026-12-17 · Optimización medida con A/B · [claude]
Para comparar antes/después se cambian solo los archivos optimizados y se mide seguido en las mismas condiciones (la PC se usa para otras cosas y Studio queda detrás). Sombras solo en el ring donde estás (máx. 5). En celular, partículas al 42 %, efectos completos en 3 personajes y luces de decoración lejanas apagadas.

## 2026-12-17 · Guantes distintos con piezas 3D nativas · [claude]
Cada guante se distingue por forma y material con piezas nativas (Glass, Ice, Metal, Neon, ForceField, CrackedLava) pegadas a la malla del guante (`GuanteDetalle.lua`). Sin texturas nuevas ni IA de imágenes (siguen en pausa). Las piezas no chocan ni pesan y no cambian la hitbox. La tienda y el inventario muestran el guante en 3D porque las fotos fijas ya no reflejan el guante real.

## 2026-12-15 · Detalle de rings, público y recepción · [claude]
- Decidido por mí: el público usa el cuerpo del boxeador en vez de modelos de la tienda; no agrega descargas ni estilos ajenos. Los trofeos pasan de dorado a plata por la regla de cero amarillos.
- Se ajusta en `Config/Art.lua` → `Detalle`; con `Enabled = false` se apaga, pero las gradas quedan sin público.

## 2026-12-15 · Interfaz con las piezas de las maquetas · [claude]
Decidido por mí mientras Carlos no estaba:
- Tres hojas PNG con recortes en vez de 60 imágenes sueltas: cargan más rápido. Para cambiar una pieza, editar la maqueta y correr `tools/ui/exportar.py`.
- Letra Montserrat, la de las maquetas. Reemplaza FredokaOne.
- La caja es un dibujo, no un modelo 3D. Remates y entradas se muestran como dibujo de energía.
- Las cajas de Robux dicen «MUY PRONTO» hasta que existan sus productos.
- Las monedas se esconden al pelear. En celular, EQUIPO y CAJAS se esconden al usar un aparato.
- En el gym de PC el mouse mueve la cámara: un aviso recuerda que Ctrl libera el cursor.
- Los portales pasan de amarillo a acero con letrero azul.

## 2026-12-15 · Luz de mañana fría (opción F) · [claude]
- Elegida por mí entre seis ajustes ([comparación](capturas/v7/luz_opciones.jpg)). Se ajusta en `Config/Lighting.lua` y `Config/Art.lua` → `Ambiente`.
- El ladrillo naranja y la duela miel pasan a gris: Carlos pidió cero naranjas y amarillos. Reemplaza «ladrillo naranja» de «Ambiente cálido y maquetas». `Ambiente.Cool` convierte cualquier pieza café o dorada nueva; para exceptuar una, agregar su nombre a `Except`.

## 2026-12-15 · Recta final · [claude]
- Guante = del puño al codo; cuerpo = solo aura (pedido por Carlos). Reemplaza «Mítico aura completa» y «entrada propia» de la entrada siguiente. Se comprueba con `tools/vfx/alcance.lua`.
- Las pruebas que pelean, compran o equipan se hacen con `ServerStorage.DatosPrueba` = `nuevo` o `copia`. Fuera de Studio el atributo no hace nada.

## 2026-12-15 · Rarezas y luz de día · [claude]
- Regla de efectos (pedida por Carlos): Común nada; Raro brillo; Épico chico; Legendario envuelve mano y antebrazo; Mítico aura completa, impacto, sonido y entrada propios. Las recetas están en `Config/Energia.lua`; al agregar un guante, respetar su nivel. No cambié precios, probabilidades ni catálogo.
- Las auras Comunes sí llevan efecto (aro y arcos discretos): sin nada serían igual que no traer aura.
- Guante Mítico con otra aura equipada: se ve el aura equipada y solo queda la figura del guante (dragón, anillos o estrellas).
- Nada de humo ni manchas oscuras: todo efecto es energía que suma luz.
- Luz fría por pedido de Carlos. Reemplaza el tono ámbar de la entrada siguiente y el «tinte cálido» de la skill `arte-roblox`.

## 2026-12-15 · Ambiente cálido y maquetas · [claude]
- El mapa sigue `estilo-gym-objetivo.png`: luz ámbar, ladrillo naranja y hule oscuro. Reemplaza el tono frío y poco saturado de v4 (2026-12-14). Se apaga con `Config/Art.lua` → `Ambiente.Enabled = false`; la hora y el color general están en `Config/Lighting.lua`.
- Tope de 120 luces: hay 118. Para agregar una, quitar otra.
- Los colores del piso en `Ambiente.Parts` son más claros de lo que se ve, porque la textura de hule los oscurece; más bajos se ven negros donde no llega una lámpara.
- Interfaz: no se toca el juego hasta que Carlos apruebe las maquetas. Las piezas de `kit.js` son las que se exportarán a PNG.
- SFXMint: solo el plan gratis (3 descargas por día, 10 por mes). Sus sonidos están hechos con IA y son CC0: hay que declararlo.

## 2026-12-15 · Efectos por recetas (`Energia`) · [claude]
- Un solo motor para guantes, auras y vistas 2D. Para cambiar un tema se edita su receta en `Config/Energia.lua`; no se escribe código por guante.
- Texturas = solo intensidad (blanco con alfa), emitidas en aditivo. Así una hoja sirve para todos los colores.
- Borde de luz = copia neón detrás del guante, fuera del personaje (si va dentro, el contorno negro la rodea).
- Smear = un Beam curvo por golpe. No volver a las copias del brazo ni a Trails: con pocos cuadros se ven como placas.
- No se usó ninguna librería externa: de lo encontrado, nada MIT cubría listones, auras y flipbooks en Luau.
- Los fps se miden con la ventana de Studio enfocada; sin foco Studio se limita a 15.

## 2026-12-14 · Uniones del personaje sin subir mallas · [claude]
- Las piezas R15 son cortes irregulares de una sola malla. Regla: piezas vecinas con casi la misma escala X/Z (`PartScale` y `PhysiqueWeight`); si se separan, el corte asoma dentado.
- Cinturón = unión nativa creada al armar la plantilla (con respaldo al cilindro si falla). Hombro = esferas de piel, una con el tono de luz y otra con el de sombra.
- `BoxeadorAnimacion` (muñeco del editor de animaciones) se quita en el servidor al arrancar; no se borra del lugar.

## 2026-12-14 · Efectos por objeto · [codex]
- CosmeticPreview comparte los trazos entre Play y la vista ampliada. Play reutiliza Beams con coordenadas locales, partículas bloqueadas a la pieza y cristales soldados. La vista 3D usa geometría simplificada. Solo se anima el objeto ampliado o premiado para evitar docenas de renderizados simultáneos.
- ImpactoInicio del servidor activa el estallido en la mano correspondiente. Sin sonidos añadidos ni cambios en daño. Los efectos quedan fuera de las copias del personaje. El cliente táctil reduce segmentos y frecuencia a 30 Hz.
- Se añadieron Sombra lunar y Luz divina como opciones comunes gratuitas para no alterar probabilidades ni premios de las cajas. Se conserva Sin aura y la selección previa. Ninguna textura nueva se subió a Roblox.

## 2026-12-14 · Auras blancas en espiral · [codex]
- Los Beams siguen al personaje y giran en 3D. Se atenúan del lado de la cámara cerca de la cabeza. Las descargas reutilizan sus puntos y el anillo usa cuatro curvas con polvo ligero.
- De común a mítica hay 2–6 espirales en escritorio y 1–5 en táctil, con actualizaciones de geometría limitadas a 30 Hz en táctil. La blanca lleva 5 y 3 respectivamente.
- Espiral blanca y Brisa de plata quedan disponibles en Equipo para comparar sin gastar. Se excluyen de las cajas para conservar los premios y probabilidades. Se conserva la selección inicial Sin aura y los identificadores previos.

## 2026-12-14 · Efectos v4: pegados a su pieza y aura en anillo · [claude]
- Los efectos de guante y de aura salen de ranuras fijas pegadas a la pieza (`FlipFX.Locked`, LockedToPart), no de un emisor suelto en el mundo.
  - Una ranura solo se recoloca cuando su partícula ya terminó: moverla antes arrastraría la viva.
  - Si todas están ocupadas, esa llama no sale.
- El aura usa FacingCamera con un giro calculado por llama. VelocityParallel acuesta la textura, y FacingCameraWorldUp no se ve desde arriba.
- Adelante del cuerpo salen pocas llamas, bajas y transparentes. Atrás van con ZOffset negativo.
- Look: saturación negativa, exposición baja, tinte frío leve y sin reflejos del entorno. Así se ve serio y no de caricatura brillante.
- Los golpes (`AnimeFX`) siguen en el punto de contacto: marcan dónde pegó y duran pocos cuadros.

## 2026-12-14 · Efectos v3: el golpe se dibuja en el cliente, en el guante · [claude]
- Los efectos de golpe los crea cada cliente al llegar el cuadro de contacto de la animación, en el Attachment `PuntoGolpe` del guante. No los crea la posición que manda el servidor.
  - El servidor sigue decidiendo el daño.
  - Si la predicción falla, por ejemplo por un esquive que llegó tarde, solo se ve el efecto y el número de vida no cambia. Es un riesgo aceptado a cambio de que el efecto no salga atrasado.
- La confirmación del servidor no repite el efecto si ya hubo predicción hace menos de 0.6 s.
- Las líneas de pantalla son agujas sólidas que se retiran hacia afuera, sin degradado: así se ve más como cuadro de anime y no como niebla.
- El brazo fantasma del smear se dibuja como cilindro. Copiar las mallas del brazo no sirve porque tienen huesos y salen sin deformar.
- Las auras van detrás del cuerpo (ZOffset negativo) para no tapar al boxeador.
- Solo inspiración de técnicas de anime de pelea. No se usan dibujos, personajes, nombres ni sonidos de ninguna serie.

## 2026-12-14 · Efectos v2: filosos, en blanco y gris, con color solo en la orilla · [claude]
- Los efectos van en blanco y gris; el color del guante solo en la orilla. Para eso se usan dos hojas por efecto: una orilla teñida debajo y un cuerpo blanco encima, mismo cuadro y misma posición. Con una sola hoja teñida, todo el efecto sale del color.
- Los tiempos de vida son de 0.1 a 0.2 s para golpes y líneas (pocos cuadros, como en anime). El polvo y las grietas viven más porque se quedan en el piso.
- Las auras salen por las orillas de la silueta según la cámara, nunca enfrente del cuerpo.
- El polvo y las grietas solo salen en pesado, contragolpe y KO. En el saco nunca.
- El KO ya no lleva aros de neón ni luz: el tamaño lo da el anillo flipbook.
- Es solo inspiración de estilo de anime de pelea. No se usan imágenes, nombres ni sonidos de ninguna serie.

## 2026-12-14 · Efectos propios en flipbook y escena de 3 colores · [claude]
- Sin gastar dinero: los efectos de combate se dibujan por código (Pillow, sin IA) como hojas 4x4 en blanco con contorno oscuro. El color lo pone el ParticleEmitter: el blanco se tiñe y el contorno se queda oscuro. Carlos dio OK para subirlas (5 imágenes).
- Sin LightEmission ni bloom en los efectos: color sólido para que no se vea lechoso. Los centros van huecos y la vida es de 0.2–0.5 s para no tapar a los boxeadores.
- Solo pesados y contragolpes llevan onda y corte de aire. El ligero queda chico a propósito, para que el golpe fuerte destaque.
- La paleta se aplica con un pase al final (`ScenePass`), no pieza por pieza en cada generador. Lleva cada color fuerte al tono más cercano de 3 (rojo, pizarra, arena) y oscurece el fondo por carpeta. Los tapetes ROJO/AZUL conservan su color porque son señales de juego.
- Las sombras de los focos solo se activan en el cliente, para el ring donde estás. El servidor no cambia.

## 2026-12-13 · Estilo simple pero nítido · [claude]
- Carlos pidió dejar el look «vago, de plastilina».
- Los efectos son figuras de borde definido: glifos en BillboardGui con UIStroke, y Beams sin textura. Ya no se usan texturas de partículas difusas, humo ni luces. No hace falta subir imágenes.
- La rareza se reconoce por la forma del efecto (rayitos → estrellas que giran → llamas), no por la cantidad de resplandor.
- Post-proceso: bloom mínimo, sin Haze ni SunRays, contraste +0.16 y saturación neutra. Reemplaza la regla anterior de la skill de saturación negativa y tinte cálido.
- Personaje: no hay shader de dos tonos en Roblox. Se queda con el contorno Highlight negro, sombras definidas y poco reflejo global.
- `.model.json`: las propiedades Content (EmissiveMaskContent) van como texto, que es lo único que acepta Rojo 7.7.1.

## 2026-12-13 · Texturas PBR propias (OK de Carlos) · [claude]
- Se levanta la pausa solo para estas texturas CC0 de ambientCG. La IA de imágenes sigue pausada.
- Las MaterialVariants son contenido del lugar (Rojo: `src/MaterialService`) porque un script en juego no puede fijar BaseMaterial. En juego solo se llama a `SetBaseMaterialOverride` para cada material: cambia el material en todo el juego, incluido lo que se arma después, sin tocar cada pieza.
- Mapas de color en gris con brillo por material (hule 245, ladrillo 228, duela 180, resto 205): el color de cada pieza sigue mandando y las texturas no oscurecen el mapa.
- Remates: la figura de vista previa usa `Preview` (golpe, momento y forma) solo para el inventario y la tienda. El remate real en la pelea no cambia.

## 2026-12-13 · Emparejamiento por tapetes y PvP · [claude]
- Ring 1 queda de práctica contra el NPC (`Config/Fight.PracticeRing`). Los demás son de jugadores, sin prompt de NPC. Sus tapetes van del lado de los escalones y lejos de las bancas.
- La detección la hace el servidor cada 0.15 s con la posición del personaje sobre el tapete, no con Touched: es más estable. El que ya estaba conserva el tapete.
- Cuenta de 4 s (`Matchmaking.CountdownSeconds`), dentro del rango de 3–5 s pedido.
- El aviso «te espera» se publica como atributos del ring (EsperaJugador/Nombre/Rango). Cada cliente arma su lista; no se usan remotos por jugador. Sale después de 1.5 s, para que no aparezca al pasar caminando.
- ¡PELEAR! solo teletransporta al tapete libre. La pelea empieza por la misma cuenta regresiva, así que nadie entra a pelear sin estar parado ahí.
- PvP: el jugador A es la esquina roja y el B la azul. El servidor guarda el resultado desde el lado de A y el cliente de B lo invierte (ganador, daño y orden de las poses).
- Si alguien se sale a media pelea PvP, la pelea se cancela sin ganador ni monedas, para que salirse no regale victorias.

## 2026-12-13 · Inventario, aura y nitidez · [claude]
- Desbloquear todo es una acción de StudioDebug que exige Studio, el GameId del universo de pruebas y el UserId de zToT1x. El juego publicado no tiene ninguna forma de hacerlo.
- Silueta = ViewportFrame con color de imagen oscuro y luz negra, sobre el mismo modelo que la vista previa. No se agregaron imágenes nuevas.
- Aura de guantes: un solo bucle para todos los íconos. En celular, luz puntual solo en Mítico.
- Nitidez: se duplicó la resolución de los letreros en el cliente (SurfaceDetail), sin tocar cada constructor. Así se aplica también a los letreros nuevos.

## 2026-12-13 · Nadie sale del ring · [claude]
- `BoxerCombat.Shove` nunca supera su velocidad inicial y en pelea no avanza más allá del límite del ring (atributos RingCentro/RingLimite que pone FightService). Antes recalculaba con la distancia restante y, si una pared lo frenaba, la velocidad se disparaba y atravesaba la pared.
- El remate se acorta para terminar antes de las cuerdas y su LinearVelocity ya no tiene fuerza infinita. Las paredes invisibles miden 16 de alto y 1.2 de grueso.
- Vigilancia doble: el servidor revisa al jugador y al NPC cada Heartbeat, y el cliente su propio personaje. Si alguien queda fuera, lo regresa adentro. Margen en Config/Fight.RingMargin.

## 2026-12-13 · Efectos de guantes por nivel · [claude]
- Común y Raro comparten el diseño de malla con tinte; Raro solo agrega brillo emisivo suave. Los efectos se escalan en `Cosmetics.GloveTier`: brillo que late, halo, partículas, estela, chispazo al conectar, onda (Legendario) y explosión y aura de brazo (Mítico). En celular, la mitad de partículas.

## 2026-12-13 · Íconos renderizados y relieve en la UI · [claude]
- Íconos de guantes: render propio en Blender del modelo del juego, no IA. Se suben como imágenes y, si un guante no tiene, cae a la vista 3D en vivo.
- Relieve en todos los paneles y botones con piezas de UI nativas (degradados y UIStroke), sin imágenes. Para la textura y los íconos de botón se usarán imágenes de Carlos (Config/UIAssets).

## 2026-12-13 · Guantes de malla con apariencia por diseño · [claude]
- Un solo modelo de guante (puño, pulgar y muñequera en una malla de 2400 triángulos) para todo el catálogo. Cada guante cambia solo la SurfaceAppearance (`ReplicatedStorage.AparienciaGuantes`). Los guantes de color usan una textura «base» con máscara de tinte (`AlphaMode.TintMask` y `SurfaceAppearance.Color`): no hace falta una textura por color.
- Brillo con máscara emisiva (`EmissiveMaskContent`, `EmissiveTint` por guante) en lugar de material Neón: brillan las grietas, el fénix o las llamas, no todo el guante.
- Los dibujos (fénix, dragón, grietas, galaxia, corona) se pintan por código en 3D sobre mapas horneados. Sin IA de imágenes (sigue pausada); si Carlos trae imágenes de ChatGPT, solo se cambia la textura.
- Se agregan 4 guantes (Básicos, Vórtice, Plasma, Celestiales); «Dragón» conserva su ID (quien lo tiene no lo pierde) y pasa a llamarse «Guantes del Dragón». No se tocaron precios, probabilidades ni inventarios. Al haber más objetos por rareza, cada guante sale un poco menos.
- Partículas por rareza (Cosmetics.GloveFx) con texturas que trae Roblox. Estela solo alrededor del contacto, en Raro o más.
- El brillo del contragolpe quita la SurfaceAppearance mientras dura (si no, taparía el neón) y luego la regresa.

## 2026-12-13 · Luz natural y acabado del edificio · [claude]
- Ventanas con hueco real en el muro (no vidrio pegado encima): así el sol entra y los parteluces dejan sombra en el piso. Sin SurfaceLight en las ventanas; los rayos son Beams (máx. 12), solo del lado del sol.
- Sombras de contacto pintadas con degradados (SurfaceGui) en lugar de más luces: no cuestan sombras en tiempo real y funcionan en celular.

## 2026-12-13 · Golpe limpio más grave · [claude]
- Capa grave sintetizada propia (no otro sample de terceros), sonando en el mismo `playAt` que el impacto para que se oigan como un solo golpe. Volumen y tono por clase (LowLayer); ecualizador que corta agudos solo en golpes limpios. Sin respaldo local para la capa grave: si no carga, suena solo el impacto.

## 2026-12-13 · Rendimiento y cámara acotada
- Mantener calidad y cupos móviles existentes: perfiles de escena completa superan 45 FPS, no hay evidencia de saturación GPU que explique por sí sola 15 FPS. Registrar foco de Windows y no presentar un límite de segundo plano como defecto de partículas.
- Inclinación temporal se retira antes de actualizar la cámara base; evita acumular ángulos entre cuadros. KO comprobado a 4°.
- Rendimiento sostenido en teléfono real y aprobación manual siguen abiertos, aunque las muestras automáticas pasen.

## 2026-12-13 · Rareza por materiales y relieve
- Corona/Dragón/Galaxia dejan de ser neón completo: cuero con metal, gema y luz pequeña; Diamante usa cuerpo de cuero y cristal solo en adornos. Reduce el aspecto de juguete y preserva la lectura de la mano.
- Se mantienen IDs, rareza, probabilidades y poses guardadas. Estelas cosméticas solo en la mano activa alrededor del contacto. No se añadieron luces ni archivos externos.

## 2026-12-13 · Claridad anime sin alterar combate
- Reusar clips con poses y timing más marcados, cadera adelantada 18 ms y overshoot 35 ms. No cambiar daño, duración de ataques ni tamaño de hitboxes.
- Estela corta equivale al smear; compresión/extensión mediante postura, no deformación física del rig. Impact frame 34 ms en fuertes/KO, cámara leve con prioridad de intro y escala táctil.
- El estilo de Ippo/UBG se estudia, no se copian sus recursos. Ver INVESTIGACION_ANIMACION_ANIME.md.

## 2026-12-13 · Audio seco y contacto confirmado
- Un impacto por resultado autorizado, sin capas de cosmético ni graves añadidos. Whoosh a 100 ms del contacto, nunca al comenzar aviso ni por esquivar.
- Confirmación del servidor coloca la pose de contacto durante hitstop; no se anticipan impactos que podrían fallar. Se documenta por separado latencia de red y orden de audio.
- Sound existente se mantiene, con banco parental y comprobación AssetFetchStatus; no se migra toda la arquitectura de sonido.

## 2026-12-13 · Gym separado y viajes
- Carlos aprueba la distribución 2 con cuatro islas. Dimensiones +25 % en ambos ejes; edificio a 1600 studs, sin vista desde lobby. Lobby/rings se compactan.
- Viajar pide streaming alrededor del destino antes de mover al personaje; servidor revalida pelea/entrenamiento y personaje tras la espera. No hay cambios de persistencia.
- Luces nuevas sustituyen cuatro decorativas del extremo de recepción; tragaluz y ventanas aportan luz sin duplicar presupuesto de luces.

## 2026-12-13 01:12 · [codex] · Rendimiento medido, sin recortes a ciegas
- Al no reproducirse 15 FPS y medir ~60 con ocho personajes, conservar luces, efectos y geometría. No declarar resuelta una causa histórica desconocida. MicroProfiler mide Scene GPU ~3.14 ms; scopes inclusivos no se suman como duración de cuadro.
- Usar siempre Peleadores.Rival del ring para el retrato VS; con NPCs de carga alrededor, buscar el más cercano puede mostrar a otro.


## 2026-12-13 · [codex] · Exposición y apertura de cajas
- Geometría local de madera, metal, cuero y cristales; sin assets ni subidas nuevas. Cada caja se distingue por silueta y materiales además del color.
- Solo se anima un resultado ya decidido por el servidor. Probabilidades/precios intactos; visor de Studio no concede ni equipa premios. Se desconecta el callback de equipar anterior para evitar equipar premios antiguos en aperturas sucesivas.


## 2026-12-13 · [codex] · Solo propuestas de distribución
- Conservar mapa y 13 estaciones de producción. Comparar circuito perimetral, cuatro islas y filas en maquetas temporales retiradas tras capturar. No aplicar sin elección de Carlos.


## 2026-12-13 01:01 · [codex] · Poses de entrada
- Separar Pose (clip) de Entrada (efecto), combinarlas al enfocar cada peleador; reutilizar festejos existentes. Saludo gratuito, Retador raro, Estrella épico, Campeón legendario en cajas según probabilidades existentes. Sin precio directo nuevo.
- Servidor controla tiempos y habilitación del salto; IntroVista vive en la sesión para no escribir progreso solo por ver una cinemática. El cliente controla únicamente cámara/UI.


## 2026-12-13 00:56 · [codex] · Audio centrado en acciones
- Solo impactos, bloqueos, whoosh de golpes, KO, campana e interfaz. Retirar golpes ambientales ficticios, público, carga y pasos automáticos.
- Las capas grave/chasquido varían por ligero, pesado y contra; bloqueo conserva su golpe seco. No modificar daño ni tiempos.


## 2026-12-13 00:09 · [codex] · Jogging y apoyo por físico
- Usar el Jogging entregado por Carlos en el slot Caminar, conservar 16–19 fuera del ring y clips de boxeo durante pelea. No alterar los datos guardados ni el balance.
- Quitar el ensanchamiento artificial ×1.6 del Walking anterior. Corregir la trayectoria de la pose raíz durante apoyo, con interpolación en vuelo, antes de BodyClearance. La raíz física y el servidor conservan el movimiento.
- Renovar Caminar cuando cambia la escala en vivo: antes solo se renovaban las animaciones procedurales. Parámetros en Config/Boxer.Jogging.
- No ocultar los límites: ritmo ×4.16–4.94 y pequeños picos de transición; los cinco físicos pasan cruces, pero naturalidad y FPS móvil requieren validación manual.

## 2026-12-12 · [codex] · Cosméticos y cierre de revisión visual
- Añadir Aura/Entrada como campos opcionales compatibles, sin migrar registros. Solo el servidor concede y equipa. La revisión no compra, concede ni guarda una apariencia distinta.
- Tres exclusivos Leyenda de invierno con fechas UTC en Config; no limitar artificialmente unidades y conservar lo obtenido después de la temporada. Mantener economía y probabilidades por rareza; recalcular probabilidad individual por grupo elegible.
- Modelos de guante compuestos de nudillos/corona/cristal/cuernos/orbitas, piezas pequeñas soldadas sin colisión ni consultas. No alterar hitboxes. Presupuesto de efectos por distancia/dispositivo.
- Foto Roblox solicitada en VS; al devolver una imagen vacía en Studio, mostrar detrás un retrato 3D del boxeador como respaldo. Presentación autoritativa de 3 segundos.
- En teléfonos, paneles ajustados al espacio disponible y contenido desplazable; mantener botones a tamaño real en vez de encoger toda la interfaz.
- Carlos eligió traer Jogging de Mixamo (FBX Without Skin, sin In Place). No sustituir el clip por otro no aprobado.
- No declarar acabado artístico: el modelo rígido conserva sus límites; guantes compuestos y emblemas de efectos requieren aprobación manual. No se subieron assets nuevos a Roblox en esta sesión.

## 2026-12-12 · [codex] · Arte, UI y límites del personaje
- UI comparte GothamBlack, carbón/azul y oro; VS usa foto Roblox y retrato 3D del NPC.
- LightingStyle Realistic reemplaza el ajuste legado Future; luces neutras y postproceso tenue.
- No deformar otra vez el cuerpo A sin recalcular moldes de colisión visual. Texturas/materiales ya mejorados por Claude se conservan; quitar relleno del Highlight permite leerlos. Piezas rígidas y tapas siguen limitando hombros/codos.

## 2026-12-12 · [codex] · Intensidad
- Capas locales AudioPlayer/AudioDeviceOutput con caída por distancia, máximo 18 voces, público cada 3 s. Se conservan los impactos existentes elegidos por Carlos. Sin modificar daño, alcance ni cronología del servidor.

## 2026-12-12 · [codex] · Movimiento por pelea
- EnPelea gobierna pasitos y velocidad de ring. ModoPelea sigue habilitando controles de box fuera del ring. Gym 17, pasillo 19; ring intacto.
- No ralentizar artificialmente Male Standard Walk: provocaría patinado. Carlos traerá Jogging de Mixamo sin In Place para medir desplazamiento y calibrar el ciclo.
- Pase de arte autorizado por etapas hoy, aunque Fase 4 permanece abierta. Subidas de recursos autorizadas; no se resetean ni migran destructivamente datos.

## 2026-12-10 · [claude] · Personaje: tapas en las uniones en vez de malla con huesos
- Los huecos venían de mallas abiertas por pieza. Se cierran con tapas del color de la orilla en lugar de rehacer el personaje como malla con huesos (skinning). Con huesos habría que pintar pesos y comprobar que funciona con el estirado por físico. Las tapas funcionan en cualquier pose y físico, no cambian UV, tamaño ni moldes, y suman unos 1,300 triángulos en total.
- **Material por color de la textura:** la ropa ya está pintada con colores planos de paleta, así que cada texel se clasifica sin pintar máscaras a mano.
- **Guantes de cuero por defecto:** los cosméticos con material propio (neón, cromo, vidrio) se respetan.
- **Pendiente:** las manchas del sombreado pintado en la textura de color (hombros y codos) son de la pintura. Se arreglan repintando, no con el material.

## 2026-12-10 · [claude] · Festejos épicos
- **Rareza** según qué tan espectacular es (Carlos: superhéroe y giro de cabeza, los más raros): Mítico superhéroe y giro de cabeza; Legendario mortal y breakdance; Épico patada y shuffle.
- **Terminan donde empezaron:** se quita la deriva de la cadera en vez de mover al personaje (la raíz no se mueve: nada de atravesar cuerdas ni salirse del ring). El salto del superhéroe se reduce a la mitad.
- **Piso al armar la animación**, por físico: las proporciones del personaje no son las del esqueleto de Mixamo; ajustarlo en el convertidor no serviría para los 5 físicos.
- **Corrector de cruces más fuerte para todos** (más vueltas, pasos e intermedios) en vez de excepciones por clip. Se volvió a medir todo: 0.

## 2026-12-10 · [claude] · Caminado normal
- Fuera del ring, Male Standard Walk (Carlos no quiso el de actitud), a la misma rapidez (16/19), con zancada larga y el ciclo acelerado.

## 2026-12-10 · [claude] · Caminado y festejos de Mixamo
- **Rapidez fuera de pelea sin cambios** (Carlos: «fuera de la pelea caminar más rápido»): el caminado real de Mixamo avanza unos 2-3 studs/s y el juego va a 16-19. Se alarga la zancada (×1.6) y se acelera el clip (≈5×) en vez de bajar la rapidez.
- **Ring:** el paso adelante (en reversa al retroceder) cubre adelante, atrás y diagonales, porque es el que mueve de verdad los pies. El lateral es «en el lugar» y a 10 studs/s resbala. Opciones si molesta: un pasito lateral de Mixamo sin «en el lugar», o una rapidez lateral más baja en el ring.
- **Pasitos sin enderezar:** conservan la postura de perfil, como la guardia de Mixamo.
- **Festejos como cosmético nuevo** («Festejo»): mismas cajas, rarezas y repetidos que guantes y remates. Solo aspecto.
- **Cámara del festejo solo para los de esa pelea:** los demás jugadores ven el festejo sin que les muevan la cámara.
- **Panel de resultado después del festejo:** si sale encima, tapa al ganador. La pantalla de resultado pasó a 8 s para que el panel siga unos 4 s.
- **Tecla G en lobby y gym, no en la zona de box:** en el box la G se confundiría con la pelea y el festejo es el premio de ganar.

## 2026-12-10 · [claude] · Energía según la guardia
- **Cubrirse es como se recupera aire** (pedido de Carlos): con guardia 150 % y sin guardia 40 % de la velocidad base. Así cubrirse tiene un premio y quedarse abierto un costo.
- **Golpear y esquivar no recuperan**: se comprueba que el golpe (o la carga del pesado) siga en curso y que el esquive no haya terminado, no solo el retraso tras gastar.
- **Aparatos del gym sin cambio:** ahí no te puedes cubrir; bajar la recuperación al 40 % haría el entrenamiento mucho más lento sin que sea parte del pedido.
- **NPC descansa cubierto** entre combos cuando le falta energía, en vez de solo cuando está casi vacío. Las oportunidades descubiertas se respetan para que el jugador siga teniendo aperturas.

## 2026-12-10 · [claude] · Personaje A: cuerpo +20 % y brazos fuera del cuerpo
- **Cuerpo +20 %:** de +10, +20 y +30 % (frente y lado), +20 % es el más grande que sigue proporcionado. +30 % hace el torso de caja y la cabeza se ve chica. La receta crece cada pieza distinto: torso de arriba ancho y hondo, cadera más angosta para la V, brazos y piernas también más largos, y la cabeza fija (`tools/candidatoA/proporciones.json`).
- **Solo escala, sin tocar mallas:** deformar las mallas obliga a subir mallas nuevas, y no hay permiso de subida (memoria «sin IA de imágenes / sin subidas»).
- **Corregir al armar, no a mano:** cada animación se arma por personaje y la corrección (`BodyClearance.Fix`) se aplica ahí. Así sirve para todos los físicos y para las animaciones capturadas (Mixamo) sin editarlas una por una.
- **Molde = campo de distancias de la malla real:** se probaron rebanadas de superelipses, pero se equivocaban hasta 0.12 studs cerca del hombro y del pecho. El campo de distancias (rejilla 20³ por pieza) se equivoca unos 0.03, y por eso se pide un colchón de 0.04.
- **Primero abrir el codo:** girar el brazo sobre la línea hombro–muñeca casi no se nota (el guante no se mueve). Mover el brazo entero desde el hombro es el último recurso. Cada cuadro prefiere el giro del anterior, para que no salte.
- **Guardia de pecho ancho:** adelantar los guantes no sirve (el brazo ya va casi estirado). Se separan un poco y suben, como un boxeador grande.
- **Mezclas con Parado:** en el juego Parado suena debajo y se mezcla al cambiar de animación. Las animaciones de pelea se revisan mezcladas con Parado al 35 y 65 %, y lo que una animación no mueve se toma de Parado.

## 2026-12-10 · [claude] · Personaje del juego: candidato A repintado
- **Cuerpo:** las mallas del A sin cambios (sólido y conectado, decisión de Carlos). Lo demás va en las texturas, más una pieza nueva: la banda.
- **Pelo:** se queda el pelo en picos del A, pintado de negro, en vez de adaptar el pelo facetado de ChatGPT. El estilo facetado choca con el cuerpo liso del A y quedaría como un casco pegado; el del A ya es de picos como la referencia. La banda roja es una pieza aparte (malla propia), como pidió Carlos.
- **Ropa estilo D:** tiene prioridad sobre los colores de la referencia, por el cambio que pidió Carlos.
- **Filtro anime:** el sombreado de dos tonos va horneado en las texturas (luz fija de arriba y adelante). Los guantes y el cinturón no llevan textura, así que el color del creador no se rompe.
- **Proporciones:** cabeza 80 % (antes 85 %), muslos +14 %, botas +10 % de alto, antebrazos 88 % de ancho y guantes 0.80, para que cabeza, cuerpo, piernas y guantes se vean como un solo diseño. La caña de la bota no se adelgaza (hacía escalón con el pie).
- **Bordes de ropa por geometría:** el borde del short y el de la bota se calculan por altura alrededor de cada pierna, no por el color original del A. El color confundía piel clara con tela y dejaba manchas.
- **Texturas a 1024:** Roblox baja las imágenes a 1024×1024 (la cabeza del A era de 4096). Se probó la cara a 1024 y se ve igual, así que no se partió la textura.
- **Configuración:** `Config/Character.lua` es generado (`tools/candidatoA/generar_config.py`). Cada personaje trae su carpeta de apariencia (`Looks`), así que la del C sigue en el repo y se puede volver a él copiando `tools/candidatoA/CharacterC_archivado.lua`.

## 2026-12-10 · [claude] · Low-poly: las piezas R15 invisibles y su malla como pieza soldada
- Dentro de un Humanoid, Roblox pinta las 15 piezas R15 con tono de piel e ignora su Color. Pasa con el personaje low-poly, que va sin textura, de color plano.
- Por eso, en el low-poly, las piezas R15 quedan invisibles (solo articulaciones y animación) y cada malla se ve como pieza soldada encima (`Cuerpo_<parte>`), igual que las demás piezas de color. No cambia el diseño ni las animaciones. El C no se toca (usa texturas).
- Las mallas se exportan giradas 180° porque el importador de Roblox las gira al subirlas; así llegan derechas.

## 2026-12-10 · [claude] · Low-poly: el modelo de ChatGPT tal cual, solo armado técnico
- Por pedido de Carlos, no se cambia nada del diseño de ChatGPT: formas, grosores, colores, materiales, pelo y sombreado plano. Se descartan el bisel extra, los colores más vivos, las tapas de articulación y los peinados y caras extra.
- Único cambio visible: el ángulo de reposo de los brazos (37°, el del rig actual). Las animaciones de golpe son giros relativos a esa pose; con el ángulo del modelo los golpes saldrían desviados.
- El short completo va en LowerTorso para no cortarlo. Si al doblar las piernas se ve el muslo atravesando el short, la alternativa (cortarlo en cadera y muslo) cambia su forma: decide Carlos.
- Diferencia inevitable: Roblox ilumina distinto que el render de Blender (otra luz y otro motor). Formas y colores son los mismos; el sombreado de pantalla no será idéntico.

## 2026-12-10 · [claude] · Personaje low-poly sobre el modelo de ChatGPT
- Se respeta el modelo de ChatGPT pieza por pieza. Solo se cambia:
  - escala;
  - la pose de reposo de los brazos (37°, como el C), porque las animaciones de golpe son giros relativos a esa pose;
  - lo necesario para R15: short partido en cadera y muslos, manos, tapas de articulación.
- Mallas separadas izquierda/derecha: varias piezas vienen giradas y el guante tiene el pulgar hacia adentro.
- Colores por rol, sin texturas: Piel, Camiseta, Franjas, Shorts, Cintura, Botas, Suela, Banda, Guantes, Munequera, Cabello, Negro y Blanco. El creador puede cambiar cada uno sin subir imágenes.
- **Sombreado de dos tonos (cel-shading):** Roblox no permite shaders propios, así que no se puede en tiempo real. Hornear luz y sombra exigiría subir una textura en escala de grises por pieza: se podría teñir con el color del creador (SurfaceAppearance.Color), pero son subidas de imágenes, que no están autorizadas, y la sombra no seguiría la luz real.
- **Brillo de borde:** tampoco existe por personaje en Roblox.
- Por eso, de momento, el filtro anime es:
  - contorno negro (Highlight) en todos los boxeadores;
  - colores 15 % más vivos;
  - biseles con normales ponderadas, para que la luz marque caras planas limpias.
- Hornear el cel-shading queda como opción si Carlos autoriza subir imágenes.

## 2026-12-10 · [claude] · Decimotercera vuelta: personaje C
- Las proporciones se ajustan por pieza en `Config/Character.PartScale` sobre la malla generada, no con mallas nuevas: no hay que subir nada y se afinan con números. Se escalan tamaño y puntos de unión juntos, así el cuerpo queda unido y las animaciones siguen sirviendo.
- La altura de cadera se calcula con la pierna ya escalada y no es un número fijo: con piernas más largas o con el físico, los pies siguen tocando el piso.
- El físico pesa distinto por pieza (`PhysiqueWeight`): crece en torso y brazos, poco en cadera y pies, nada en la cabeza. Así un Bestia se ve ancho de espalda y no ancho de cadera.
- Se eligió V3 (la variante más marcada) porque a la distancia de juego las suaves casi no se distinguen del original.
- El diseño por defecto del guante es marino con ribete azul eléctrico fijo y muñequera blanca, a juego con el pelo y la ropa del C. El ribete no cambia con el color del jugador: es parte del diseño.
- Se cambió el color 3 del creador de «Negro» a «Marino» en el mismo número de ranura, para no tocar lo que guardó cada jugador.
- La guardia sin cubrirse lleva los guantes frente a la cara (pedido de Carlos); cubrirse los junta y sube para tapar la cara.
- El contorno sigue siendo un Highlight (negro puro). Roblox no permite cambiar su grosor y un contorno por copia inflada costaría el doble de piezas.

## 2026-12-10 · [claude] · Duodécima vuelta: descubierto, onomatopeyas y candidatos anime
- Estar descubierto es solo una ventana de más daño (×1.3), nunca un bloqueo de acciones: en el box real fallar no te congela. Solo lo provocan errores grandes (pesado fallado, guardia rota, sin aire). Fallar golpes ligeros no castiga.
- Con la guardia rota se puede cubrir pero no protege, y la guardia solo se recupera sin cubrirse. Sin aire, el golpe que te vacía se cancela; luego se pega en cuanto haya energía.
- Las onomatopeyas se quitaron por completo (función y config), por pedido de Carlos; los demás efectos anime no cambian.
- Los candidatos anime se prueban vistiendo al personaje en Play (`StudioDebug → Candidato`, `Rig.Restyle`), no cambiando `Config/Character`. Así se ven con las animaciones, guantes, físico y contorno reales sin tocar el juego ni los datos.
- Se pidió pipeline «npc» (ropa incluida, cabeza estática, R15 estándar) igual que B, para conservar las 15 articulaciones. Consecuencia: piel y ropa van en la misma textura y no se puede ofrecer tono de piel por jugador sin otro método.

## 2026-12-10 · [claude] · Undécima vuelta: combate y estilo anime
- El alcance es un solo número (`Config/Combat.FighterReach`, entre centros) para jugador, NPC y la detección de esquive, para que nadie pegue desde más lejos que otro. El NPC ataca un poco más cerca (`NpcAttackMargin`) para no lanzar golpes que fallan.
- El contragolpe de lado reemplaza el clic ligero solo dentro de su ventana, y solo después de un esquive izquierdo o derecho. Tiene un paso corto hacia el rival y un alcance extra de 0.5 stud: sin eso el esquive de 2.8 studs te deja fuera de alcance. Cuenta como contragolpe solo si el esquive evitó un golpe real.
- «Esquive evitado» lo decide el servidor: el golpe del rival llegaba en ≤ 0.3 s y estabas a su alcance. La cámara lenta es visual y del cliente (animaciones a 0.25×), así en PvP no se frena el juego del otro. El esquive perfecto (ventana más corta) sigue abriendo al rival, pero ya no pone gris por su cuenta.
- Los efectos anime viven en un módulo aparte (`AnimeFX`) con todos los números en `Config/Feel → Anime`, encima de BoxerFX. No tocan daño ni tiempos. Solo el empuje de los golpes fuertes mueve al personaje (1.5 / 1.9 studs). Onda, chispas y onomatopeyas las ve todo el que mira; líneas, impact frame y acercamiento solo quien pega o recibe.
- El impact frame es blanco y negro de alto contraste en 2 cuadros (uno quemado, otro oscuro). Roblox no permite invertir colores.
- El contorno del personaje es un Highlight solo de contorno, y no una copia del modelo inflada: es lo más barato y funciona con cualquier físico y con los guantes. Por el límite de Highlights de Roblox solo lo llevan los más cercanos. Los demás Highlights del personaje no deben quedar colgados apagados, porque Roblox dibuja solo el más reciente aunque esté apagado.
- No se cambió la iluminación global para «sombreado más marcado»: desharía el pase de arte del gym. La piel usa SurfaceAppearance, que no se puede aplanar por script.
- «Más suave en celular» usa `UserInputService.PreferredInput == Touch` (recomendación actual de Roblox), que también se activa en el simulador de Studio.

## 2026-12-09 · [claude] · Décima vuelta: sensación estilo UBG
- La sensación de UBG se logra encima de las animaciones de Mixamo con una capa procedural (`BoxerFX`), no con clips nuevos. Así no hace falta subir animaciones, se ajusta todo con números en `Config/Feel.lua` y vale igual para jugador, NPC y otros jugadores.
- La capa es solo visual y del cliente: no toca daño, energía, duración de golpes ni el momento del impacto (sigue en `ImpactFraction` y lo valida el servidor). La curva de tiempo del clip respeta ese impacto.
- El gris del esquive perfecto entra de golpe, como en UBG, pero dura 0.44 s en vez de 0.6–0.9 s, por la petición de no marear. Lleva un tinte frío que compensa el tinte cálido del club; sin él, el gris se veía sepia.
- El esquive normal también tiene un gris suave y corto (UBG no lo hace; lo pidió el dueño). La cámara lenta del esquive perfecto queda solo contra el NPC, como ya estaba, para no confundir en PvP.
- La viñeta se hace con 4 Frames con degradado, sin imágenes (no se sube nada a la cuenta).
- Pausa, temblor y empuje suben un poco (`Config/Combat → Impact`). El empuje sí mueve al personaje, pero son décimas de stud y no cambian el alcance de los golpes.

## 2026-12-09 · [claude] · Novena vuelta: arte solo con lo nativo de Roblox
- El dueño pausó toda IA de imágenes (Gemini, ForgeGUI, ChatGPT) y las subidas a su cuenta. El arte usa solo materiales nativos, forma, color, desgaste y luz. Las MaterialVariants con texturas propias se descartan.
- El pase de arte es por reglas de nombre de pieza en un solo lugar (`GymArt.Rules`): cada pieza nueva con nombre conocido recibe su material sin tocar GymService, GymDecor ni FightService. Lo que no tiene regla solo pierde saturación, y si es plástico grande pasa a Concrete (o Fabric en el ring).
- Los rings se tratan después de `Fight.Start` (los arma FightService). La luz de estado del ring no se toca, porque FightService le cambia el color.
- El mural queda pintado directo sobre el ladrillo, como en la referencia, en vez de un panel crema.
- El hule del piso va gris oscuro (105,103,100) y no negro: con la luz del club, más oscuro se ve como un hueco negro y no se nota la textura.
- El ambiente no se bajó: el club debe verse claro en celular, donde Roblox apaga luces.

## 2026-12-09 · [claude] · Octava vuelta: pase de arte por zonas
- El pase de arte va en un módulo aparte (`GymArt.lua`) que retoca el gym ya armado, en vez de reescribir GymService y GymDecor. Se activa zona por zona con `Config/Art.Zones`, para comparar y aprobar antes de extenderlo.
- No cambia nombres, colisiones ni las piezas que mueven los scripts: la «Pera» sigue siendo la misma pieza (cambia su forma con un SpecialMesh de esfera), así que Apparatus.client la sigue balanceando.
- Los colores de la interfaz (`Theme.UI.StatColors`) no se tocan. En el mundo se usan versiones apagadas del color del stat; el neón queda solo como acento (letras, lámparas), no en cada tapete.
- MaterialVariants con texturas CC0 de ambientCG, tintables (mapas de color en gris para que el color de la pieza las tiña). Con ID 0 se usa el material base de Roblox, así que no se rompe nada si no están subidas.
- Gemini: modelo elegido `gemini-2.5-flash-image` (unos 0,039 USD por imagen según la tarifa de Google: 1,290 tokens de salida a 30 USD por millón). El costo real se calcula con los tokens que devuelve cada respuesta y se anota en una cuenta local, con tope de 3 USD.

## 2026-12-09 · [claude] · Séptima vuelta: interfaz con ForgeGUI
- ForgeGUI de forgegui.com (no forgegui.net, que es otro servicio): su ForgeMCP en `https://forgegui.com/mcp` acepta la key como Bearer. La key vive solo en `.env.txt` (ignorado por git) y se lee desde un script fuera del repo.
- Tipo `mixed` de `generation_image`: devuelve un recorte con fondo transparente real, lo que pide la interfaz.
- Botones sin texto en la imagen: el texto lo pone Roblox encima (nítido, editable, sin letras deformes de la IA).
- Imágenes recortadas al contenido y reducidas a 512 × 512 antes de subirlas (en pantalla se usan a 26–96 px).
- Cada imagen va por nombre en `Config/UIAssets.lua`; con ID 0 la interfaz cae al emoji/estilo anterior, así se pueden ir llenando de a poco sin romper nada.
- Costo real: 1,600–2,300 créditos por imagen. En adelante, generar de una en una y revisar el saldo antes de cada una.

## 2026-12-09 · [claude] · Sexta vuelta: estilo del gym objetivo
- Siluetas de los murales con piezas planas (≈14 por figura) y no con imágenes: el dueño pidió no subir nada a su cuenta.
- Todo lo que brilla nuevo (bordes de tapete, focos de mural, tapas de botella) es Neon sin PointLight: se quedan las 119 luces.
- Las piezas chicas de decoración (racks, siluetas) no chocan ni se consultan (CanCollide/CanQuery/CanTouch false) y las más pequeñas no dan sombra. Así las +296 piezas casi no cuestan física.
- Murales en el barandal entre gym y rings (no en la pared lateral): quedan de frente a quien entra al gym por el pasillo, como en la referencia. El barandal deja libres el pasillo y los murales.
- El texto del botón de usar sale de Config/Training → ActionNames y lo pone GymService. Los servicios de cada aparato ya no lo cambian, así queda un solo lugar para editarlo.
- El nombre de la zona en pantalla dura 3 s al entrar: fijo tapaba el botón de usar en celular.
- La tarjeta del botón va 6.4 studs arriba del aparato para quedar por encima del nombre del jugador.

## 2026-12-09 · [claude] · Quinta vuelta: punto medio del mapa
- 8 rings en x ±40:
  - quedan 16 studs del pasillo a la orilla del ring, con dos filas de bancas (antes 28, que se veía lejos);
  - los escalones y la salida quedan a 2 studs de la orilla del pasillo.
- Entre ring y ring, 10 studs: caben una grada chica de 2 filas (6) y su rampa sin tocar la plataforma.
- Planta en T: el gym necesita 240 de ancho para las estaciones a los lados del pasillo, pero el tramo de rings solo 152 (ring + grada de 5 filas + 5 de paso). Con un rectángulo sobraban ~50 studs de cada lado junto a los rings; con la T las paredes quedan detrás de las gradas.
- Techo de 25: los focos del ring están a 16.5 y las lámparas cuelgan a 17, así que no chocan.
- Velocidad del pasillo 19: con 160 studs del arco al último ring son unos 8 s.

## 2026-12-09 · [claude] · Cuarta vuelta: pasillo central y mapa más grande
- Medidas:
  - El ancho lo marca el gym: dos estaciones por stat a cada lado del pasillo más zonas de 45–60 dan 248 (antes 236).
  - El largo lo marcan los rings: 8 por columna cada 40 (28 de ring + 12 libres). Eso son 424 studs de punta a punta.
  - Se dejaron 40 entre rings y no 36: el pedido era «bastante espacio» y la velocidad del pasillo compensa la distancia.
- Rings:
  - Columnas en x ±56. Quedan 28 studs entre el pasillo y la orilla del ring para tres filas de bancas, y caben gradas de 5 filas antes de la pared.
  - Los rings miran al pasillo con un giro de ±90° del mismo armado de siempre (Turn). Las esquinas, la salida y las paredes invisibles se giran con él; como el ring es cuadrado, la revisión de «dentro del ring» no cambia.
  - Numerados por pares desde el gym (impares a la izquierda, pares a la derecha), para que los más cercanos tengan número bajo. El número va pintado en el piso del pasillo.
  - Las bancas van en la mitad del lado del pasillo sin escalones, así los escalones y el punto de salida quedan libres.
- Velocidad: en el pasillo se camina a 24 en vez de 10, porque la zona de box hace caminar como boxeador. Se decidió en el servidor (ZoneService → EnPasillo, CombatService), como el resto de las velocidades. No aplica en pelea, cubriéndote ni aturdido.
- Rendimiento:
  - El público de adorno es lo que más piezas suma (~6 por persona). Se bajó la densidad en las gradas grandes (0.22 → 0.09) y las gradas chicas van vacías.
  - Las lámparas del tramo de rings van solo en líneas (los rings traen sus focos) y las ventanas llevan luz una de cada dos.
  - StreamingEnabled ya estaba activo, así que el celular no carga el fondo si estás en el lobby.
- Techo de 30: las lámparas cuelgan a 22 con alcance 32, y los cables de los focos de los rings llegan hasta el techo.

## 2026-12-09 · [claude] · Tercera vuelta: pesado rápido, remate, economía, cajas y mapa
- Pesado cargado:
  - La carga reemplaza la preparación. Con carga ≥ 0.2, el impacto llega 0.13 s después de soltar y el resto del golpe es la recuperación normal.
  - El servidor manda la hora del impacto (GolpeImpactoEn) y la animación la sigue.
  - Sigue siendo esquivable porque el que carga queda vulnerable mientras carga (no puede cubrirse ni esquivar), y el aviso rojo del NPC no cambia porque el NPC no carga.
- Remate:
  - Es solo visual y dura 1.8 s (máx. 2).
  - La pelea ya está en pausa por el KO (PeleaPausa), así que no hay control que romper ni forma de repetirlo: solo se dispara una vez por KO, desde el servidor.
  - La cámara lenta es de animaciones; la física no se puede frenar por cliente en Roblox.
  - La escena completa la ve quien pelea. Los demás ven la onda y oyen el sonido para no moverles la cámara.
  - El vuelo usa LinearVelocity 0.35 s con PlatformStand, porque el Humanoid frenaba la velocidad suelta.
- Economía:
  - Las monedas no se venden por Robux. Así la caja básica no es un «objeto aleatorio pagado» y queda para todos, incluso donde las cajas pagadas están restringidas.
  - El tope por hora va en memoria del servidor, en ventana móvil. Salir y entrar a otro servidor lo reinicia; es aceptable porque el tope es generoso y las peleas cortas no pagan.
- Datos: Monedas, Cosmeticos {Guantes, Remates, Guante, Remate} y Recibos son opcionales dentro del esquema v1. Validación de tipo y tamaño: listas de hasta 300 objetos y 200 recibos.
- Cajas:
  - El servidor sortea el premio y también las casillas de relleno, con las mismas probabilidades, antes de que el cliente gire. La ruleta solo lo muestra.
  - Dentro de una rareza, todos los objetos valen lo mismo; el % por objeto es la probabilidad de la rareza entre el número de objetos.
  - Los exclusivos solo salen en cajas premium.
  - Los repetidos devuelven monedas para que abrir nunca sea perder del todo.
- Robux:
  - Developer Products con ProductId vacío (0) en Config. Con 0 la caja se ve como «Próximamente» y el servidor no la vende.
  - ProcessReceipt entrega una vez por PurchaseId, guarda el recibo y solo responde PurchaseGranted si el guardado salió bien.
  - Para comprar, el cliente lo pide al servidor y el servidor revisa PolicyService antes de mostrar la compra.
- PolicyService: si la consulta falla, se trata como restringido (se ocultan las de Robux).
- Guantes: el servidor pone GuanteEstilo en el personaje y Rig.StyleGloves cambia color y material (Neon, Foil, Glass) y añade chispas a los míticos. La muñequera blanca no cambia. No hay mallas ni texturas nuevas, porque no se sube nada a la cuenta.
- Mapa:
  - Para que quepan 8 rings por lado del tamaño de siempre (28) y quede un paso del gym al pasillo, el ancho pasó de 220 a 236 y los rings van en x ±21.25 a ±100.75 (cada 26.5), con un hueco de 14 al centro.
  - La fila sur se arma igual que siempre y se gira 180° sobre su centro, con las esquinas y la salida guardadas giradas también. Así no hubo que reescribir el armado del ring.
  - El lobby quedó en 31 de fondo; en 37 se veía vacío.
- Tienda y botones:
  - Las ventanas de cajas se cierran al empezar una pelea, y los botones Cajas/Mis cosas se esconden durante la pelea (en celular quedan junto a los de combate).
  - El número flotante de monedas sale a la izquierda de la pastilla, porque abajo lo tapaban los botones.

## 2026-12-09 · [claude] · Segunda vuelta: pose, progreso, pesado cargable, ring, esquives y plano
- Pose: la base en box y ring es la misma pose relajada de fuera ("Parado"/"Correr"); "Guardia" ya no se usa como pose de reposo. La caminata con bloqueo sigue siendo "CaminarBloqueo". Vale también para el NPC, para que en los dos se lea igual cuándo está cubierto.
- Números de progreso: los manda el servidor después de aplicar topes (por minuto y de rango), así muestran lo que de verdad sumó. Se redondean a dos decimales. El panel sigue mostrando enteros; la barrita del chip enseña la fracción hacia el siguiente punto.
- Pesado cargable: la carga la mide el servidor (desde HeavyCharge hasta el golpe), no el cliente. El daño extra se aplica en FightService y el empuje en CombatService; la ruptura de guardia no cambia. Al cargar no hay bloqueo ni esquive y un golpe limpio corta la carga; si la mantienes 1.4 s sale sola, para que no se quede cargando sin fin. Al soltar, la animación sigue desde el brazo atrás y llega al impacto en el mismo tiempo de siempre (no se acorta la ventana para esquivar).
- Ring: se usaron las paredes invisibles que ya existían, ahora siempre sólidas, en vez de grupos de colisión: los peleadores ya entran y salen por teletransporte, así que no hace falta que la pared los deje pasar.
- Salida: fundido de 0.35 s y aparición al pie de los escalones; si hay alguien ahí, se prueba a 3 y 6 studs a los lados; si no, el spawn.
- Esquives: dentro del carril de la cuerda el esquive ignora la cámara y siempre cruza al otro lado y avanza (AdvanceWeight 0.5; MinAdvance bajó de 1.2 a 0.9). Se volvió a poner un prompt para empezar en la punta del carril. La guía en pantalla reemplaza al aviso de inicio, que se encimaba en celular.
- Plano: ancho de 156 a 220 y fondo de 171 a 109 (mismo piso total, menos vacío). Ocho rings de 28 cada 26.5 studs (cabían ocho sin achicarlos). Las 13 estaciones van en una fila de oeste a este: Fuerza, Velocidad, Stamina y Defensa, cada grupo con piso de su color, orilla y letrero colgado. El hueco entre Velocidad y Stamina queda frente al arco de entrada. Bancas en dos filas frente a cada ring, a un lado de sus escalones. El Top 10 pasó a la recepción, de cara a quien entra.
- Mochila: se apaga con StarterGui:SetCoreGuiEnabled(Backpack, false) desde un script de cliente (con reintentos al arrancar).

## 2026-12-09 · [claude] · Ajustes finales: pose, cara, etiqueta propia, cuerda e interfaz de juegos populares
- Pose en reposo: el rig descansa en pose A, así que los brazos se bajan con +z en el hombro izquierdo y −z en el derecho (30°), codo a 16°. Guantes a la altura de la cadera; al caminar el brazo va de −26° a +28° hacia adelante y atrás. En la zona de pelea sigue la guardia.
- Cara: la textura horneada de la cabeza venía más clara y anaranjada que la del cuerpo (promedio de piel 117/69/48 contra ≈105/58/38). Se tiñe solo la SurfaceAppearance de la cabeza con Color = (0.9, 0.74, 0.76) (Config/Character.lua → SkinMatch), elegido comparando cuatro tintes en la luz del gimnasio. El creador solo ofrece un tono de piel desde el modelo con texturas horneadas (Piel se guarda pero está oculta en Config/Appearance.lua), así que ese es el único tono que hay que igualar. Si algún día se vuelve a elegir piel, el tinte se multiplica por el tono elegido.
- Etiqueta sobre la cabeza también en tu propio personaje; se sigue ocultando durante tu pelea. Bajó a 1.9 studs sobre la cabeza.
- Cuerda de saltar: 16 tramos delgados (0.07) que forman un arco sin(πt) desde la punta de cada mango; el arco gira alrededor del eje entre los mangos con el ritmo del servidor. Mangos oscuros con punta rosa saliendo del puño.
- Interfaz estilo juegos populares. La búsqueda web no encontró análisis detallados de estas interfaces; los patrones salen de cómo se ven esos juegos y de la guía de UI de Roblox (contraste y legibilidad):
  - Pet Simulator 99: chips de stats con burbuja redonda de color y un ícono grande, el número al lado con contorno grueso; título del menú en una cinta redonda que sobresale del panel (creador).
  - Bee Swarm Simulator: barras con un ícono grande en la punta (energía ⚡); paneles azules translúcidos con borde claro en lugar de cajas negras.
  - Blade Ball: botones de acción en celular como círculos de color con un ícono grande y la palabra chica debajo (🥊 golpe, 💨 esquiva, 🛡️ bloqueo, 💥 pesado), abajo a la derecha.
  - Untitled Boxing Game: HUD mínimo durante el juego; el botón de usar es limpio y transparente (tecla en círculo + texto con contorno, sin tarjeta).
  - Simuladores top en general: letra gruesa FredokaOne con contorno oscuro grueso (Kit.Title: grosor = tamaño / 8, entre 2 y 5), íconos emoji en vez de letras (💪 Fuerza, ⚡ Velocidad, 🏃 Stamina, 🛡️ Defensa, 🏆 rango), botones redondos con borde blanco.
- Íconos con emoji de texto: se ven en PC y celular, no hay que subir imágenes (regla: no subir nada a la cuenta) y no usan recursos de la Creator Store. Donde no cabe un emoji (pisos 3D) se usa la letra (Theme.UI.StatLetters). 🔋 se descartó para Stamina porque se veía como un signo ±.
- Botón de usar: círculo dorado con la tecla (👆 en celular) y un círculo blanco que crece mientras mantienes; el texto va sobre una píldora azul con 55 % de transparencia. Tocar en cualquier parte sigue equivaliendo a mantener la tecla.
- Letreros: módulo compartido ReplicatedStorage/SignKit. La pieza es invisible y lo que se ve es una placa redonda con degradado del color del stat, borde blanco, brillo arriba y un medallón circular con el emoji del stat. En las estaciones el título es solo el aparato (PERA, CUERDA...), porque el stat ya lo dicen el color y el ícono, y abajo va el estado o el ritmo. Son más chicos (4.9–5.6 × 1.55) y más bajos (7.2).
- Rings: cinco en fila (x −60, −30, 0, 30, 60; z −84), del tamaño de siempre (28) para no cambiar el espacio de pelea. Por eso el gimnasio pasó de 100 a 156 studs de ancho y la pared del fondo a z = −116. No caben seis de tamaño normal sin hacerlo todavía más ancho.
- Se quitaron la arena del norte, su puerta y sus paredes (Config/Gym ya no tiene Arena). Las gradas van detrás (norte) de cada ring, con 4 filas y rampa invisible; el pasillo entre las estaciones y los rings (unos 16 studs) sirve para ver de pie. No se puso barandal: en la zona de box no se salta y bloquearía el paso.
- Para verlos desde la entrada, la pared de la zona de box es de ladrillo hasta 4.5 studs y de vidrio arriba (Config/Gym → BoxWallBrick). Se quitaron los pósters de esa pared.
- «Boxeo · Entrena y pelea» cuelga del techo sobre el pasillo (en la pared del fondo lo tapaba el letrero del Ring 3). El marcador de pared va al centro, arriba de las gradas.
- Tablero Top 10: de pie, con patas, en el lado oeste (x −26, z −48), donde estaba el ring 1, mirando a la entrada. En la pared del fondo lo taparían las gradas.

## 2026-12-08 · [claude] · Personaje, interfaz suave, rango, tablero y tres rings
- Cabeza al 85 % (Character.HeadScale): sigue chibi y aleja los guantes de la cara en las 14 animaciones. 75 % ya no se veía estilo anime.
- Interfaz: paneles pizarra translúcidos (0.2) sin borde dorado, solo una sombra negra difusa; esquinas de 18; paleta pastel en Theme.UI. El panel de stats arranca compacto en todas las pantallas y se abre con clic o toque. Energía y guardia muestran solo el número. La ayuda de teclas aparece 7 s cuando cambia y se desvanece. Kit.Show/Kit.Hide sirven para aparecer y desaparecer con tween.
- Etiqueta sobre la cabeza: BillboardGui por jugador, dibujado en cada cliente, con tamaño fijo en pantalla (se lee de lejos) y hasta 90 studs. No se ve la propia (ya está en el panel) y todas se ocultan mientras peleas (atributo EnPelea). Colores en Theme.UI.RankColors.
- Victorias: campo opcional nuevo en los datos (Victorias, entero ≥ 0) dentro del mismo esquema v1. Los registros sin él siguen siendo válidos y no se toca ningún campo existente. Solo cuenta las peleas ganadas en el ring (FightService.OnWin); la pelea no cambia.
- Top global: OrderedDataStore BoxVictorias_v1 con clave tostring(UserId), como pide la guía de Roblox (borrado automático por RTBF). Se escribe al cargar los datos (con 0) y en cada victoria. El tablero se lee cada 180 s y 8 s después de una victoria. Los nombres se cachean.
- Tablero físico en la pared del fondo (x 30–45). Se quitaron dos pósters de esa pared para dejarle espacio.
- Tres rings: el gimnasio ya no tenía espacio, así que el 2 y el 3 van en una arena nueva al norte (Config/Gym.lua → Arena, zona de box hasta z = -125). Se entra por una puerta en la pared del fondo. Las gradas tienen escalones sólidos y una rampa invisible, porque en la zona de box no se salta.
- FightService ahora lleva un registro por ring (r.fight, r.queue, r.hold). Las reglas de pelea no cambiaron, solo pasan el ring como parámetro. Con un ring ocupado, el prompt pasa a «Formarse en la fila» (una fila por jugador). Al liberarse, el primero de la fila tiene el ring apartado 20 s (Config/Fight.lua → QueueHoldSeconds).
- FightHUD sigue al ring donde peleas (etiqueta Ring). Hay una campana por ring con sonido 3D y el foco de estado se oculta mientras peleas.
- Apuestas con Robux descartadas: las reglas de Roblox no lo permiten (anotado en DISENO_JUEGO.md).

## 2026-12-08 · [claude] · Pulido visual final
- Un letrero por estación, chico y bajo sobre patas al fondo del tapete. En la pera, el costal y la cuerda de esquive va corrido a la derecha del poste central; en la cuerda de saltar, a la izquierda (el gancho está a la derecha); en el saco doble, al centro. En los aparatos de ritmo el mismo letrero muestra el ritmo mientras se usan, en lugar de una pantalla aparte.
- Texto libre de aparatos: «Acércate para usar», no «E para usar», para que también sirva en celular.
- Pelea limpia solo en el cliente del que pelea (FightHUD): se ocultan LetreroRing, ZonaBox, ZonaFondo, Entrada, Descanso, Marcador, Estandarte, Letrero y PataLetrero, y se restauran al terminar. El servidor no cambia y los demás jugadores siguen viendo todo.
- Tapetes con el color del stat (Theme.Gym.StationStat y Theme.UI.StatColors), no con el del aparato: enseña qué entrena cada estación y coincide con el panel de stats. En la cuerda de esquive el piso lleva solo el emblema, para que las marcas amarillas no crucen la palabra.
- ProximityPrompt con Style = Custom en el servidor; los dibuja Prompts.client.lua con UIKit. Tocar o hacer clic en la tarjeta equivale a mantener la tecla. «TOCA» solo aparece si hay pantalla táctil. En celular la tarjeta se reduce con la escala de UIKit.
- Panel de stats en celular (Kit.IsCompact): una fila con el rango y los cuatro valores en vez de cuatro filas con barras, para no tapar el juego.
- UIKit: Pop y la reacción de los botones vuelven a la escala automática del objeto, no a 1. Antes los avisos crecían de más en celular después de aparecer.

## 2026-12-08 · [claude] · Interfaz y creador (etapas 4–5)
- Estilo único en ReplicatedStorage/UIKit (colores en Theme.UI): paneles azul marino con borde dorado, títulos FredokaOne con contorno, barras con brillo y estela de daño, botones con rebote. Toda pantalla nueva debe usar UIKit.
- UIGradient tiñe también el texto: en objetos con texto se usa color liso o un sombreado blanco→gris; los degradados de color van solo en marcos sin texto.
- Íconos de stats con letras (F/V/S/D) en círculos de color: los emoji se veían grises o como cuadros en Roblox.
- Celular: escala automática por altura de pantalla (mínimo 0.62) y refuerzo para textos que deben leerse (energía ×1.35, marcador de pelea ×1.15, avisos ×1.2). Botones táctiles 108/76 px con colores por acción (golpe rojo, esquiva azul, pesado naranja, bloqueo morado).
- Las barras de stats muestran el avance hacia el tope del rango actual (Stats.RankCaps); solo es visual.
- El letrero «RING · Pelear contra NPC» sube por encima de la estructura de focos y deja de bloquear la cámara de pelea.
- Creador: muestras de color redondas (el único campo visible hoy es el color), vista previa que gira y reintenta si la plantilla tarda, consejo de cómo subir de rango, entrada con rebote y salida encogiéndose.

## 2026-12-08 · [claude] · Revisión visual autónoma (etapas 1–3)
- Trabajo autónomo pedido por el dueño: las decisiones se toman sin consultar y se anotan aquí. No se cambian valores de combate, stats, ganancias, tiempos, controles ni datos guardados.
- ForgeGUI no está disponible como herramienta en esta sesión: la interfaz se rediseña con UI nativa de Roblox (UICorner, UIStroke, UIGradient, FredokaOne) siguiendo estilo-objetivo.png. Se puede pasar a ForgeGUI después sin tocar lógica.
- Mapa 100 % procedural desde el repo (GymService + GymDecor nuevo), sin modelos de la Creator Store: evita scripts ajenos, estilos mezclados y dependencias. RECURSOS_USADOS.md queda vacío salvo que se agregue algo después.
- Logo provisional del juego: «CLUB DE BOXEO» con guante 🥊 sobre círculo rojo con borde dorado (lona, alfombra, faldón del ring y letreros). Paleta: ladrillo, zoclo oscuro, franjas roja/dorada, azul marino para letreros.
- Manos ocultas dentro del guante (no se recortan mallas) y corrección automática ClearFace: el brazo gira desde el hombro hasta separar el guante de la cara; ningún golpe cambia de alcance porque el alcance usa la raíz.
- Público de fondo: espectadores de bloques fijos sin scripts ni física (gradas oeste y norte del ring). Puertas de la entrada son decorativas y cerradas.
- Iluminación en Config/Lighting y LightingService: tarde cálida, ambiente más claro para que se lea en gráficos bajos/celular, foco fuerte sobre el ring (estructura con 4 focos + luz cenital con sombra), DepthOfField apagado (emborronaba letreros), bloom moderado. Lámparas del techo con SpotLight sin sombra para no cargar celulares.

## 2026-12-08 · [codex] · Guantes provisionales al80%
- Pedido del dueño: comparar100/80/65% y dejar80%. Character.GloveScale1.25→1.0; alternativa65%=.8125. No cambiar alcance/daño/cooldowns ni mallas de mano.
- Separación de guardia/bloqueo hacia delante: BoxingMotion.GloveForward y ReadyGloveForward -.25→+.55; corregir signo del objetivo que entraba en la cara. El bloqueo en Flaco sigue justo: no se declara libre de intersección; queda para ajuste visual tras elegir tamaño.
- Comparaciones con misma pose/cámara y separación ajustada en los tres tamaños. Capturas estáticas de KeyframeSequence del juego, no fotogramas de combate. Mano visible fuera de guante80/65% documentada.
- Alcance probado idéntico en Play,9 golpes a3/5.3/5.5studs. Guantes decorativos, sin colisión/consulta. Galería COMPARACION_GUANTES.html; Fase4 abierta.


## 2026-12-08 · [codex] · Ayudas de práctica y salida del aturdimiento
- El dueño limita las ayudas a NPC: perfiles Combat.Modes.NPC/PvP, atributo CombatMode publicado por servidor. Modo desconocido sin ayudas. PvP conserva mecánica/animación; destello .15s tenue, sin cámara lenta ni carteles del rival. NPC mantiene ayudas y destello .30s.
- Aturdimiento solo de ataques tras golpe limpio: ligero .3s, pesado .5s, contra .6s. Interrumpe el golpe pendiente; F/esquive conservan reglas independientes. Bloquear no añade aturdimiento y limpia la cadena; responder al soltar F, sin eliminar cooldowns normales.
- Elegida inmunidad al aturdimiento .8s desde el tercer golpe limpio (no inmunidad al daño), en vez de empujón que fallaría contra cuerdas. Gap1.5s o bloqueo reinicia cadena. Misma función jugador/NPC; se limpia al reiniciar/reaparecer.
- No adelantar PvP: solo perfil preparado y probado con atributos temporales contra NPC. Guía/evidencia PRUEBA_LECTURA_COMBATE.md; Fase4 sigue pendiente de aceptación manual.


## 2026-12-08 · [codex] · Avisos, perfecto y rival descubierto
- Pedido del dueño: hacer legibles los tiempos del NPC. Avisos .4/.75s; perfecto últimos .12s; aperturas simétricas por fallo/ruptura/agotamiento. Los valores y colores nuevos viven en Combat.Readability.
- El servidor valida la amenaza antes de mover el esquive y liga el perfecto al token del ataque; al impacto confirma premio. Esto evita perder el perfecto al salir del alcance y evita premiar ataques cancelados.
- Apertura baja guardia/cancela ataque; daño×1.3, contragolpe×1.6, usando el mayor sin apilar. El esquive normal ya no da contragolpe en el ring; saco doble conserva su regla de entrenamiento.
- Se retima la preparación de las pistas existentes sin subir assets; ralentización .15s solo visual para no desincronizar física y validación. Guante rojo/amarillo y texto, apertura naranja y estado explícito de guardia.
- Pausas obligatorias desde el fin del último golpe, también después de fallar;1–3 ataques. Se suspenden fintas automáticas del NPC para mantener avisos fiables; puede aprovechar una apertura del jugador una vez. Finta del jugador intacta.
- Guía/evidencia: PRUEBA_LECTURA_COMBATE.md. Ajuste de sensación pendiente del dueño; Fase4 no se cierra.


## 2026-12-08 · [codex] · Alcance aprobado: solo boxeo
- El dueño aprueba PROPUESTA_SOLO_BOXEO: conservar ring, 13 puestos de cinco tipos y entrada/descanso mínima; retirar nueve clases de equipo no boxístico. Antes de editar se creó y subió antes-solo-boxeo sobre 49d7d61.
- Mapa100×120 generado desde Config/Gym y GymService; cuerda de saltar pasa a Box. Se mantienen velocidades16/10/6 y excepciones de cansancio/aturdimiento; no cambia combate.
- Una fuente clara por stat: costal Fuerza, pera Velocidad, cuerda Stamina, saco doble/esquives Defensa. Objetivo inicial ~20–22 s por punto con práctica correcta; el tiempo real incluye pausas/fallos. Cuerda/pera pagan por periodo validado, con +10% por nivel, evitando que multiplicar frecuencia y nivel dispare el premio. Rachas sin multiplicador; máximo4/stat/minuto; Defensa comparte presupuesto entre ambos ejercicios.
- Quitar servicios, remoto, UI, geometría y carga de clips exclusivos de máquinas. Definiciones antiguas de algunos clips siguen inertes para no tocar las animaciones de combate; no están en BoxerKeyframes.Names ni se reproducen/exportan por esa lista.
- Al empezar cuerda/pera se limpia el bloqueo servidor, incluso si F venía mantenida. Prioridad a controles de entrenamiento; servidor rechaza Punch/Block/Dodge durante ocupación.
- No migrar datos: mismo DataStore, esquema, stats/rango/puntos/apariencia. Los aumentos de prueba se restauran antes de cerrar Play.
- La aceptación manual sigue pendiente; las pruebas automáticas controladas no cierran Fase4. Detalles y tiempos en PRUEBA_SOLO_BOXEO.md.

## 2026-12-08 · [codex] · Corrección: postura preparada y bloqueo son distintos
- La animación Guardia es la postura normal de pelea sin cobertura; Bloqueo cubre mientras el servidor publica Bloqueando. CaminarPelea y CaminarBloqueo siguen esa misma separación. Al soltar F se cambia de pista, no se mantiene la cobertura.
- El estado servidor ya se limpiaba correctamente: el fallo fue usar el mismo objetivo de brazos en los dos estados visuales. No cambiar reglas de bloqueo, finta, ruptura o agotamiento para ocultar un error de animación. La entrada a Box mezcla la postura normal, sin activar SubirGuardia.
- Esta decisión trata solo del bug. La propuesta de retirar gym no está aprobada ni implementada.

## 2026-12-08 · [codex] · Compatibilidad del rig B y postura de pelea
- RootAttachment vuelve a formar parte del contrato del rig, separado de RootRigAttachment: el primero mueve al jugador/NPC y el segundo articula el torso. No se cambian las distancias de Config/Combat.
- Guardia, Bloqueo y CaminarPelea se generan como KeyframeSequence ajustadas a las medidas reales del modelo B. Se resuelven brazos al generar cuadros, con objetivos frente a la cara, para mantener codos cerrados en Flaco y Bestia; Animator reproduce el ciclo. Parámetros en Config/BoxingMotion.
- Al moverse en pelea se elige CaminarPelea también al bloquear. Correr, golpes y esquives conservan sus animaciones. La publicación de estas tres pistas adaptadas queda pendiente de aprobación visual y exportación para el rig; no se sube nada automáticamente.

## 2026-12-07 · [claude] · Personaje B: cómo se arma, ropa única y sonidos
- **Qué:**
  - Carlos eligió el candidato B. Todos usan la misma ropa y el color de cada jugador va en guantes y cinturón (decisión de Carlos).
  - El cuerpo se arma desde código al arrancar el servidor:
    - mallas con `AssetService:CreateMeshPartAsync`;
    - Motor6D R15 estándar;
    - SurfaceAppearance clonadas de `ReplicatedStorage.AparienciaBoxeador`, que viene de un `.model.json` del repo.
  - Las elecciones de piel, cabello y cara se conservan en los datos aunque hoy no se vean.
  - Sonidos de impacto: opción 1 de cada tipo (elección de Carlos).
- **Por qué así:**
  - El lugar no se guarda, así que el personaje no puede vivir como modelo en el lugar: tiene que salir del repo.
  - Los scripts del juego no pueden escribir SurfaceAppearance, y la textura simple (`TextureID`) se ve con manchas; clonar SurfaceAppearance ya hechas sí está permitido.
  - Motor6D en vez de AnimationConstraint, igual que el personaje anterior, para que las 51 animaciones y el resto del código funcionen sin cambios.
  - Conservar piel, cabello y cara permite volver a usarlas si más adelante hay variantes del personaje.

## 2026-12-07 · [claude] · Candidatos de personaje y registro de recursos subidos
- **Qué:** con el OK de Carlos (máximo 2 candidatos) se generaron dos avatares R15 estándar con la herramienta de Studio, con la ropa incluida y sin guantes (los guantes los pone el juego). Cada recurso subido a la cuenta de Carlos queda anotado en `AVATARES_SUBIDOS.md` para archivarlo si no se usa.
- **Por qué así:** la ropa incluida da la imagen más parecida a la referencia para elegir. Al conectar el elegido habrá que decidir cómo se cambia el color de los shorts del creador, porque la ropa viene pegada al cuerpo.

## 2026-11-30 · [claude] · Sensación de impacto y movimiento exacto
- **Qué:** Parte B de `PROPUESTA_PERSONAJE_E_IMPACTO.md`, aprobada por Carlos con su empuje (0.3 / 0.6 / 0.8 / 0.2 studs) y temblor con tope y más suave en celular. Valores en `Config/Combat.lua → Impact`. El servidor decide el tipo de impacto (ligero, pesado, contragolpe o bloqueado) y el empuje del NPC; cada cliente dibuja los efectos y mueve a su propio jugador.
- **Movimiento exacto:** el empuje y los esquives corrigen su velocidad cada cuadro para llegar a la distancia de Config justo al terminar su tiempo. Así el número de Config es lo que se mueve y dura lo mismo que la animación, sin importar el freno del Humanoid.
- **Personaje:** Carlos eligió la forma 2 (avatar generado con la herramienta de Studio). OK para 2 candidatos como máximo; cada recurso subido se anota en `AVATARES_SUBIDOS.md`. El personaje del juego no cambia hasta que elija.

## 2026-11-30 · [claude] · Movimiento de boxeo, no de correr
- **Qué:** en la zona de box y el ring se camina a 10 studs/s (16 fuera). Los esquives son pasos cortos con arranque rápido y frenado suave: lateral ~2.8, atrás ~2.5, agachada 1.2 studs, en 0.3–0.32 s. Cada animación de esquive dura lo mismo que su movimiento y la de caminar sigue la rapidez real. Lo pidió el dueño: los peleadores se movían demasiado rápido.
- **Dónde:** `Config/Combat.lua` (`WalkSpeed`, `Dodge`) y `Config/Boxer.lua` (`RunCycleSpeed`). El NPC usa los mismos valores con la misma función (`BoxerCombat.Dodge`).

## 2026-11-30 · [claude] · Combate al estilo UBG / Boxing Beta (aprobado por el dueño)
- **Qué:**
  - **Golpe pesado con clic derecho:** es el gancho de derecha de Mixamo con una preparación larga. Más daño, rompe la guardia, tiene espera y te deja expuesto.
  - **Guardia en F (mantener):** en la zona de box, los avisos de la pera y del ring pasan a la E.
  - **Finta:** pulsar F durante la preparación de un golpe lo cancela, gasta poca energía y el combo no avanza.
  - **Sin aire:** la energía en 0 te deja aturdido 2.5 s (tambaleo, guardia vacía, ×1.3 de daño recibido, inmune 4 s después). Reemplaza al «agotado».
  - **Ventana de contragolpe:** pasa del ring al combate general (0.8 s, ×1.6 de daño, ×1.5 a la guardia, guantes que brillan, solo el primer golpe).
  - El NPC usa las cuatro piezas con los mismos botones: pesado y finta según su nivel; aprovecha cuando estás sin aire.
  - Valores en `Config/Combat.lua` (`Heavy`, `Feint`, `Counter`, `Stun`) y en `Config/Fight.lua` (`HeavyChance`, `FeintChance`).
- **Por qué:** acercar el combate a los boxeos más populares de Roblox. Lo pidió el dueño; la propuesta se aprobó tal cual.
- **Cómo se sincronizó:** esta sesión de Studio no tenía el plugin de Rojo conectado. Las fuentes del repo se copiaron exactas con `tools/mcp_sync.py` (alternativa ya usada en la Fase 2). No se editó código en Studio.

## 2026-11-29 · [claude] · Todo arranca en la guardia de Mixamo; combo con manos alternadas
- **Qué:**
  - La guardia es la de Mixamo. Cada animación capturada se mezcla con esa postura al principio y al final, así el torso ya no gira de golpe al empezar un golpe.
  - Combo: jab (izq.), recto (der.), gancho (izq.), uppercut (der.), la combinación clásica 1-2-3-6. El gancho y el uppercut de derecha se ven más fuertes que los de izquierda; el gancho de derecha queda disponible (`GanchoDer`).
  - Golpe recibido: reacción ligera con un golpe normal y fuerte con el contragolpe tras esquivar.
  - El KO se queda en el último cuadro de la caída.
  - Espacio + A/D = pasos laterales de Mixamo, porque Mixamo no tiene «slip» de cabeza.

## 2026-11-29 · [claude] · Animaciones reales de Mixamo convertidas a R15 en el repo
- **Qué:** los golpes y esquives salen de animaciones de Mixamo (Adobe) bajadas por Carlos. Blender, sin ventana, lee el FBX y un script de Python convierte cada cuadro a las 15 articulaciones R15 del boxeador. El resultado se guarda en el repo como datos (`src/ReplicatedStorage/CapturedAnimations`), y `BoxerKeyframes` lo arma como KeyframeSequence igual que las hechas a mano. Así sirven para el modelo definitivo, que es R15 con las mismas articulaciones, y se pueden volver a convertir si cambia el rig.
- **Qué (combo):** jab (izquierda), recto (derecha), gancho (izquierda), uppercut (izquierda). Antes era jab, jab, gancho y uppercut de derecha. Lo pidió Carlos con esas cuatro animaciones.
- **Por qué no Live Animation Creator:** con Mixamo el movimiento es limpio, no depende de la toma (de perfil, con contraluz) y no hay que hacer nada a mano en Blender.
- **Limpieza:**
  - Se recorta a un golpe: preparación → impacto → guardia.
  - Se estira a la duración del juego.
  - La cadera acompaña el golpe, pero sin deriva: termina donde empezó.
  - El marcador «Impacto» se pone donde la mano llega más adelante.

## 2026-11-29 · [claude] · Fase 4: pelea contra NPC con el mismo sistema que el jugador
- **Qué:** `CombatService` trabaja con «peleadores»: un jugador o el modelo del NPC, que lleva los mismos atributos de stats, energía y guardia. El NPC usa `Punch`, `Dodge` y `Block`, y `NpcBrain` solo decide cuándo apretarlos. Así, al quitar los NPC o al hacer PvP (Fase 6) no hay que rehacer el combate. El esquive del NPC usa el mismo empujón que el cliente le da al jugador.
- **Qué (ring):** `FightService` construye el ring y lleva la pelea. La vida del ring es el atributo `Vida` (100), no la del Humanoid, para que el KO no mate al personaje (no hay muerte ni reaparición). Mientras dura la pelea, unas paredes invisibles cierran el ring y nadie más entra. Entre rounds, en la presentación y en el KO, el atributo `PeleaPausa` impide pelear.
- **Por qué (daño):**
  - Golpe limpio = daño base × 0.35 × (1 + Fuerza/100) ÷ (1 + Defensa/150).
  - Con el daño base sin escalar, el NPC tumbaba en 9 s a un jugador que no se defendía; con 0.35, ese jugador aguanta ~40 s.
  - El contraataque (×1.6) vale para el primer golpe que conecte hasta 1.2 s después de esquivar a tiempo.
- **Decisiones propias:**
  - El KO no se levanta: el conteo llega a 10 y termina.
  - Empate si los dos hicieron el mismo daño.
  - Al terminar, el rival desaparece y tú quedas en tu esquina.
  - Durante la pelea se esconde el panel de stats para que no tape las barras.
  - El NPC de nivel 2 («Rocco "Mazo" Díaz») ya está en Config para la Fase 5, sin usarse.

## 2026-11-28 · [claude] · Sin candados por rango; guardia que vuelve tras esquivar
- **Qué (rango):** se quitan los candados. Todas las estaciones se usan desde Novato y se quitan los letreros «🔒». El rango sube el tope de stats y el nivel máximo de peso, intensidad o resistencia de los aparatos: Novato 6, Amateur 8, Semi-pro 10 (`Config/Training.lua → RankMaxLevel`, módulo `Ranks`). Aplica a los aparatos de fuerza, la llanta y la bicicleta. Vale lo menor entre ese tope y el límite por stat, y el letrero dice cuál te limita. Ajuste del dueño. Reemplaza los candados de la segunda tanda.
- **Qué (guardia):** si mantienes el clic derecho y esquivas, al terminar el esquive (0.3 s, `Config/Combat.lua → DodgeBlockResumeSeconds`) vuelves solo a la guardia, sin soltar y volver a apretar. El servidor recuerda que el botón sigue apretado y vuelve a contarte como bloqueando. Lo mismo al salir de agotado o al terminar la guardia rota, si sigues apretando. Ajuste del dueño.

## 2026-11-28 · [claude] · Segunda tanda: 9 estaciones y candados por rango
- **Qué:** se construyen las 9 estaciones de Amateur y Semi-pro en sus lugares reservados, reutilizando los controles: sentadilla, dominadas, peso muerto, abdominales y llanta con mazo con «repetición con ritmo» (`ApparatusService`); bicicleta con «correr» (`TreadmillService`); pera con «ritmo izquierda/derecha» (`ApparatusService`, clic izquierdo y derecho); saco doble y cuerda de esquive con el combo y el esquive del modo pelea (nuevo `BoxDrillsService`). Cada una con su KeyframeSequence (veinte nuevas; la cuerda de esquive usa los esquives). Se quita el minijuego viejo de la pera y su sistema de rondas (`TrainingService` solo coloca al jugador en la recepción; se borran los remotos `TrainingResult` y `TrainingCancel` y `tools/check-training.lua`).
- **Qué (candados):** `Config/Training.lua → RequiredRank` dice qué rango pide cada estación; el módulo compartido `Ranks` lo usan el servidor (rechaza y avisa «🔒 Se desbloquea en Amateur») y el cliente (letrero chico 🔒/✔ y aviso de F). `StudioDebug SetRank` cambia el rango y **se guarda**; al bajar de rango los stats se recortan al tope del nuevo rango para que el guardado siga siendo válido.
- **Por qué (decisiones propias):** el peso máximo de las abdominales depende de la **Defensa** (el stat que entrenan) y la resistencia máxima de la bicicleta de la **Stamina**; en la bici, con resistencia de más no te caes (no hay cinta), solo pedaleas lento, gastas más y no ganas. En la pera, fallar solo corta la racha (no hay tropiezo). El saco doble no recibe golpes mientras está fuera, para que el ritmo sea golpear → esquivar. En la cuerda de esquive hay que avanzar al menos 1.2 studs entre pasadas para que esquivar en el mismo lugar no cuente. El saco doble y la cuerda de esquive no usan F: son de la zona de box y usan los controles de pelea, como el saco pesado.

## 2026-11-28 · [claude] · Cambio suave entre zonas
- **Qué:** la zona de box es un cuarto de paredes altas con dos arcos de entrada. Zona de transición en el servidor (entrar 1.5 studs adentro, salir 3 studs afuera). Cámara con transición de 0.5 s (el mouse se fija al terminar). Animaciones cortas `SubirGuardia` y `BajarGuardia` que solo mueven torso y brazos (las piernas siguen caminando) y mezcla de 0.4 s entre `Parado` y `Guardia`. Luz más cálida y ambiente de box en el cliente, con fundido. Pedido del dueño: el cambio se sentía muy brusco.
- **Por qué (sonido):** en la Creator Store no hay un bucle de ambiente de box usable, así que el box se arma con golpes de saco sueltos (ProSoundEffects) y siseos de cuerda en series al azar; el gym usa un murmullo de interior en bucle.

## 2026-11-28 · [claude] · Zonas separadas (gym / box) y gym grande
- **Qué:** el modo pelea (combo, esquive con Espacio, bloqueo, cámara fija) solo existe en la **zona de box**. En la zona de gym (fuerza, cardio, pasillos, recepción) el movimiento es el normal de Roblox, con salto y cámara normal. Al entrar a la zona de box sale «Zona de box» y el personaje se pone en guardia; fuera de ella está parado relajado (nueva animación `Parado`). Pedido del dueño.
- **Qué (servidor):** `ZoneService` calcula la zona de cada jugador con rectángulos de `Config/Gym.lua` y publica `Zona` (jugador) y `ModoPelea` (personaje); quita el salto (JumpHeight 0) en la zona de box y suelta la guardia al salir. `CombatService` rechaza golpes, esquives y bloqueo fuera de la zona de box.
- **Qué (gym):** edificio grande generado desde el repo con recepción, tres zonas separadas por pasillos y muros bajos, letreros grandes, pisos distintos (madera en box, hule en fuerza), 2 o 3 copias por aparato (`Config/Training.lua → Layout`: fila y columnas), ring reservado y marcado, y lugares reservados con candado para las estaciones que faltan (`Config/Gym.lua → Locked`). Todas las estaciones siguen mirando al norte, así los servicios de la caminadora, aparatos y saco no cambian.
- **Por qué:** que el gym se sienta como un gym (caminar, saltar, mirar) y que pelear sea algo que eliges al entrar al área de box; que no haya filas; y que se vea desde ya lo que se desbloquea con los rangos.

## 2026-11-28 · [claude] · Gym completo: 14 estaciones, 3 zonas, 4 tipos de control
- **Qué:** el gym tiene 14 estaciones desbloqueadas por rango. Novato: saco pesado, caminadora, cuerda para saltar, press de banca, mancuernas. Amateur: pera de velocidad, sentadilla, dominadas, bicicleta. Semi-pro: peso muerto, saco doble, cuerda de esquive, llanta con mazo, abdominales. Zonas de boxeo, cardio y fuerza; las bloqueadas se ven con candado y el rango que piden. Pedido del dueño.
- **Qué (stats):** banca, mancuernas y peso muerto = Fuerza; sentadilla y llanta = Fuerza y Stamina; dominadas = Fuerza y Defensa; abdominales y cuerda de esquive = Defensa; pera y saco doble = Velocidad y Defensa; cuerda para saltar = Stamina y Velocidad; bicicleta = Stamina; saco pesado = Fuerza y Velocidad; caminadora = Stamina.
- **Qué (código):** solo hay 4 tipos de control (combo de golpes, correr W + Q/E, repetición con ritmo, ritmo izquierda/derecha). Cada estación nueva reutiliza el código de su tipo; cambian animación, valores y stats en `Config/Training.lua`.
- **Por qué:** variedad de aparatos para que entrenar no aburra y que subir de rango se note en el gym, sin multiplicar el código.
- **Qué (parte C):** la repetición con ritmo y la cuerda para saltar comparten un servicio (`ApparatusService`). En la cuerda, el cliente manda la hora (de servidor) en que dio clic y el servidor la acepta solo si llegó hace poco (margen de latencia), para que el ritmo sea justo con lag sin confiar del todo en el cliente.

## 2026-11-28 · [claude] · Caminadora: el jugador elige la velocidad
- **Qué:** se quitan los tramos automáticos, el panel de arriba y la cámara fija de lado. El jugador elige el nivel de la cinta (1 a 10) con Q/E o − y +, y la velocidad solo se ve en el letrero de la consola. Para subirse se usa F (E es subir velocidad) y, mientras estás en la cinta, los demás avisos de E se apagan. Pedido del dueño.
- **Por qué:** se parece más a una caminadora de gym y deja que el jugador decida el reto. Para que no convenga poner el máximo de inmediato, tu velocidad máxima depende de la Stamina (9 + 0.09 por punto; Stamina 100 aguanta el nivel 8): si te pasas, la cinta te tira.
- **Qué:** Stamina y energía por segundo proporcionales al nivel (0.04 y 0.9 por nivel), máximo 10 de Stamina por minuto. El servidor valida el nivel (1-10), cada cuánto se cambia y lo que se gana.

## 2026-11-28 · [claude] · Caminadora: el servidor mueve al corredor
- **Qué:** al subirte, el servidor ancla al personaje y lo coloca cada cuadro sobre la cinta según su posición (`u`), que avanza con la velocidad de la cinta menos tu velocidad corriendo. El cliente solo avisa «corriendo sí/no» (W, flecha arriba o joystick hacia adelante). El servidor decide tramos, caída, energía y Stamina.
- **Por qué:** así la caída, lo que se gana y el tope por minuto no dependen del cliente, y no hay física rara del personaje contra una cinta en movimiento. La cinta es solo visual (rayas que mueve cada cliente).
- **Qué:** tu velocidad corriendo depende de la Stamina (16.5 + 0.015 por punto, ~18 con Stamina 100) y el sprint va a 18: con Stamina baja el sprint te arrastra, pero se aguanta si no sueltas W. Stamina por segundo según el tramo (0.1/0.18/0.35), máximo 10 por minuto.
- **Qué:** el cliente no usa el PlayerModule de Roblox para leer el control, porque en este lugar no está dentro de PlayerScripts (está en StarterPlayer). Se leen las teclas directamente y, en celular, MoveDirection respecto a la cámara.

## 2026-11-28 · [claude] · Guardia con barra propia y ruptura
- **Qué:** cubrirse ya no gasta energía: la recupera, al 40 % del ritmo de estar quieto. Mientras te cubres no puedes golpear. Hay una barra de guardia aparte (100) que baja con cada golpe bloqueado (jab 12, gancho 20, uppercut 35) y se rellena sola (25/s, tras 1 s) cuando no te cubres. Los golpes bloqueados hacen el 20 % de su daño (chip). En cero se rompe: tambaleo 1.5 s a velocidad 3 y 3 s sin poder cubrirse. Pedido del dueño.
- **Por qué:** cubrirse debe servir para descansar, pero no para ser invencible: el chip y la ruptura castigan a quien solo se cubre y premian a quien rompe la guardia con golpes fuertes.
- **Qué:** el servidor decide el resultado de cada golpe recibido (Esquivado, Bloqueado, Roto o Limpio) en `CombatService.ReceiveHit`, que se reutiliza en el ring de la Fase 4. En el gym la vida no baja de 1 (sin KO fuera del ring). StudioDebug «Hit» simula golpes recibidos.
- **Qué:** daño por golpe provisional (jab 5, gancho 8, uppercut 14 sobre vida 100) y ventana de esquive de 0.3 s, para la Fase 4.

## 2026-11-28 · [claude] · Cámara de pelea en PC
- **Qué:** en PC la cámara es propia (Scriptable): fija detrás del personaje, mouse centrado, gira con solo mover el mouse, el personaje mira hacia la cámara; Ctrl suelta el cursor. En celular se deja la cámara estándar de Roblox. Pedido del dueño.
- **Por qué:** con la cámara estándar, el clic derecho mantenido giraba la cámara y chocaba con el bloqueo. Hacer la cámara propia (en vez de forzar el shift-lock de Roblox) deja control total de distancia, altura y colisión con paredes, y servirá para el ring.
- **Qué:** las poses de golpe se revisan midiendo dónde queda cada guante respecto al cuerpo, además de capturas.
- **Por qué:** las capturas fallan si Studio no está al frente; los números permiten comprobar «brazo extendido al centro» y «guante cubriendo la cara» sin depender de la imagen.

## 2026-11-28 · [claude] · Fase 3A: combate y saco
- **Qué:** bloqueo con clic derecho mantenido implementado (lo pidió el dueño en la orden de la Fase 3A; deja de ser propuesta).
- **Qué:** el servidor decide el combo (qué golpe toca), su duración según Velocidad y cansancio, la energía y si el golpe conecta. El cliente solo pide y anima a partir de los atributos del personaje.
- **Por qué:** la lógica de golpes se reutilizará en el ring (Fase 4) y no debe poder trucarse desde el cliente.
- **Qué:** los efectos (sonido, destello, temblor, pausa de impacto) los calcula cada cliente en el mismo instante que la animación, con la misma prueba de alcance que el servidor. El premio y el empuje al saco solo los da el servidor.
- **Por qué:** sin esperar una respuesta del servidor, el impacto se siente a tiempo; si cliente y servidor no coinciden, solo cambia el efecto visual.
- **Qué:** el esquive lo mueve el propio cliente (su personaje es suyo en física); el servidor cobra la energía, aplica la espera y guarda el momento del esquive para la Fase 4.
- **Qué:** el saco da stats en fracciones por golpe (jab más Velocidad, uppercut más Fuerza), máximo 10 por stat por minuto, tope del rango. Ya no se reserva ni tiene rondas; varios pueden pegarle.
- **Por qué:** el diseño pide que entrenar sea golpear de verdad, sin barras; las fracciones evitan subir un stat entero por golpe.
- **Qué:** sonidos provisionales gratis de la Creator Store (IDs en Config/Combat), con respaldo a un sonido interno de Roblox si no cargan.

## 2026-11-28 · [claude] · Controles en combo, esquive y cambio a Claude Code
- **Qué:** clic izquierdo es el único botón de golpe y encadena un combo automático (jab, jab, gancho, uppercut); Espacio es esquivar y se quita el salto. Clic derecho mantenido para bloquear queda como propuesta.
- **Por qué:** la persona dueña no quiere que el jugador elija el golpe; quiere algo más directo y de acción.
- **Qué:** cada golpe que conecta lleva sonido, temblor de cámara, pausa de impacto y reacción del objetivo.
- **Por qué:** al dueño no le gustan los golpes; la sensación de impacto pesa más que la animación sola.
- **Qué:** Fase 2 cerrada como provisional; aspecto del personaje y animaciones definitivas en la Fase 7.
- **Qué:** desde ahora trabaja Claude Code (Codex se quedó sin tokens). Las reglas de AGENTS.md no cambian.

## 2026-11-28 · [codex] · V2 provisional funcional; modelo final en Fase 7
- Decisión del dueño: usar V2 con picos como provisional y avanzar Parte B; no buscar más cuerpos, caras ni ropa. Modelo definitivo mandado a hacer o generado en 3D y acabado final pasan a Fase 7. El criterio de Fase 2 es funcionalidad y animaciones que el dueño vea bien.
- Guantes: formas redondeadas propias, unidas mediante Weld al GripAttachment de cada mano y con escala limitada. Se evita la deformación de los guantes por capas y se garantiza que siguen los golpes. Ropa actual provisional; tenis problemáticos omitidos, pendientes de arte.
- Físico: mismo cuerpo Short Round Blocky y escala del motor; umbrales 1/25/75/150/300 conservados. Anchura Flaco 0.82 a Bestia 1.20 más bonus de Fuerza hasta 0.08; cabeza fija. Se elimina escala manual de articulaciones.
- Animación: seis KeyframeSequence con poses/tiempos y anticipación, impacto y recuperación; Animator interpola. Cada cliente anima los personajes visibles con Animator local a partir de estados de golpe aprobados por servidor, evitando doble replicación. No son animaciones procedurales por frame. IDs temporales en Studio, permanentes pendientes en Config/Boxer para publicación. Dos clientes aún requieren prueba manual.
- Apariencia: mismos índices persistidos, sin borrar ni reabrir elección. Los dibujos viejos se sustituyen por las opciones propuestas: cabello 3 conserva picos; shorts 1 rojo y 2 azul; antiguo verde (3) se representa negro. Las caras y pelo rapado pasan a sus equivalentes provisionales del catálogo según índice. No se cambia el registro guardado. Si Create falla, se intenta descripción de respaldo Roblox; nunca se sobrescribe la selección persistida por fallo visual.
- Exportación: herramienta reproducible tools/prepare-animation-editor.lua genera rig y seis secuencias con AnimSaves en ServerStorage del mismo lugar; no publica ni guarda el lugar.

## 2026-11-28 · [codex] · Comparación del estilo definitivo, sin Parte B
- Qué: se descartan A–D y se comparan Smooth Blocky 1.0 y Short Round Blocky con HumanoidDescription. Propuesta de físico con una sola malla y escala creciente, no cuerpos distintos. Catálogo y capturas en ESTILO_BOXEADOR.md. Ninguna propuesta se considera aprobada.
- Por qué: acercar la silueta a la referencia del dueño conservando identidad al crecer. Cabeza clásica explícita 746767604: Head=0 produjo cabeza dinámica sin la cara clásica deseada.
- Limitaciones: las capas deformaron los tenis; el intento de ajuste rígido también falló. No incorporar ese montaje a producción. Faltan ropa/acentos y ajuste de guantes. No prolongar revisiones indefinidamente.
- Respaldo propuesto: alternativa por categoría con pcall y base propia si falla; no alterar selección persistida por una caída de catálogo. Identificar Roblox/terceros y distinguir ficha verificada de ajuste probado. No implementado todavía.

## 2026-11-28 · [claude] · Estilo final del boxeador: Roblox con toque anime
- **Qué:** el estilo objetivo es el de `docs/referencias/estilo-objetivo.png`: cuerpo de Roblox clásico suavizado y robusto, cara de caricatura expresiva, peinado anime en picos, camiseta sin mangas, shorts, guantes grandes y tenis altos. Reemplaza las opciones de cuerpos realistas (A–D) de `CUERPOS_FASE_2.md`.
- **Por qué:** la persona dueña vio las capturas y prefiere la mezcla Roblox + anime que se ve en los juegos de Roblox, no anatomía realista.

## 2026-11-28 · [codex] · Fase 2 dividida y comparación de catálogo
- **Qué:** por instrucción del dueño, Parte A solo compara cuerpos; no cambia BoxerRig ni animaciones. Parte B exige su elección previa. Se proponen cuatro opciones con capturas reales: Glenn (984), Athletic Muscle Man (594501), Athletic Muscle Body de adidas (98889867899884), Superhero (299). Cabeza/cabello Glenn comunes para comparar silueta, shorts rojos de catálogo y vendas provisionales.
- **Por qué:** la primera implementación fue rechazada visualmente; una captura concreta permite elegir antes de rehacer código. Oliver se descartó por chaqueta integrada, Action Figure por shorts deformados y Man por forma demasiado cuadrada. Las escalas y quinto candidato Bestia en CUERPOS_FASE_2 son propuestas, no decisiones aprobadas ni Config implementada.
- **Qué:** mantener intacta la apariencia persistida durante la comparación. Las previews se generaron temporalmente por MCP en el placeId autorizado y se retiraron al capturarlas; solo documentos/capturas quedan en el repo. No se subió, compró ni publicó ningún asset.
- **Rojo:** log con ConnectFail a localhost:34872; servidor actual accesible. Tras reconectar con 127.0.0.1 se verificó sincronización de ida mediante creación y retirada de una sonda StringValue temporal. No hay evidencia suficiente para atribuir el fallo anterior específicamente a IPv6; sí queda comprobada la conexión funcional actual.
- **Compatibilidad:** los rigs de catálogo actuales usan AnimationConstraint; Parte B debe usar Animator/KeyframeSequence sobre esos joints. La ropa clásica de vendas no aparece igual en todos los cuerpos; su ajuste final y las opciones de catálogo deben validarse después de la elección.

## 2026-11-28 · [claude] · Personaje de malla y animaciones de verdad
- **Qué:** el boxeador deja de armarse con piezas de bloque y pasa a ser un avatar moderno de Roblox (cuerpo de malla redondeado, cabeza con cara) armado con HumanoidDescription y artículos del catálogo. El físico por niveles cambia de cuerpo del catálogo además de la escala.
- **Por qué:** la persona dueña probó la Fase 2 y lo vio genérico; quiere que parezca personaje de Roblox, con curvas, no cuadrado.
- **Qué:** las animaciones con código se reemplazan por KeyframeSequence con más cuadros y peso; la persona dueña las sube para el juego publicado.
- **Por qué:** pidió golpes con más animación; con código no se logra ese nivel. Roblox exige que las animaciones sean del dueño del juego.

## 2026-11-28 · [codex] · Implementación del boxeador (Fase 2)
- **Qué:** cinco físicos por promedio de los cuatro stats: Flaco 1, Atlético 25, Marcado 75, Musculoso 150, Bestia 300. Umbrales aprobados explícitamente por el dueño en esta sesión. Physique.lua concentra umbrales y tamaños; Fuerza agrega hasta 0.2 a los multiplicadores de anchura del torso/brazos para reflejar su entrenamiento específico.
- **Qué:** R15 propio de 15 piezas y HumanoidRootPart generado por BoxerRig, con Motor6D y escala manual de tamaños/anclajes en el servidor. Shorts por color de cintura/muslos, vendas, tenis, cabello y cara con piezas; tres opciones por campo en Appearance. No se consulta el avatar del usuario ni se requieren assets subidos. Arte provisional de bloques; texturas musculares y arte final siguen en Fase 7.
- **Qué:** Appearance opcional en el registro v1 existente, con índices validados por lista permitida. Un registro sin campo conserva sus stats y abre el creador; datos inválidos fallan sin sobrescribir. Elección única, copiada defensivamente y guardada inmediatamente con el mismo candado/UpdateAsync, además de autoguardado/salida/cierre. No se cambia StoreName ni se reinicia progreso.
- **Qué:** BoxerAnimations.Sample/Bind calcula poses y transforma articulaciones en PreSimulation en cada cliente, para todos los personajes. El servidor elige alternancia y publica nombre/hora de golpe, con frecuencia configurable; nunca acepta transformaciones del cliente. Los tamaños se replican desde servidor. Motivo: [Motor6D.Transform no se replica](https://create.roblox.com/docs/reference/engine/classes/Motor6D/Transform); replicar la acción evita enviar cada articulación por frame.
- **Alcance:** golpes solo visuales y velocidad fija provisional en Config/Boxer; energía, cansancio automático y velocidad según stats pertenecen a Fase 3. Cansado disponible en el módulo y StudioDebug. Los minijuegos no se tocaron; su guía anterior se conserva en PRUEBA_GYM_ANTERIOR.md.
- **Sincronización:** Rojo arrancado oculto, Connect confirmado por dueño; MCP comprobó que seguían las fuentes antiguas. Se sincronizaron las fuentes exactas del repo mediante la alternativa MCP. Lugar único por ID; sin guardar/publicar.

## 2026-11-28 · [claude] · Gym jugable y boxeador propio
- **Qué:** los minijuegos de barra ("picarle al verde") se reemplazan por entrenamiento físico: caminadora con W, saco con clic y golpes animados, pesas por repetición y pera izquierda/derecha, con una barra de Energía que se gasta y se recupera. Pedido por la persona dueña.
- **Por qué:** se siente más a juego y menos a menú; además el saco usa el mismo sistema de golpes que el combate.
- **Qué:** no se usan avatares de Roblox; todos usan un boxeador del juego con elección básica (piel, cabello, cara, shorts) y un cuerpo que crece por niveles según los stats. Pedido por la persona dueña; la elección básica la propuso Claude para que no todos se vean igual.
- **Por qué:** el físico se vuelve la forma de presumir el progreso y abre cosméticos para el boxeador.
- **Qué:** animaciones primero con código; las definitivas las sube la persona dueña en la fase de arte.
- **Por qué:** Roblox solo deja usar animaciones que pertenezcan al dueño del juego; con código se puede probar ya sin subir nada.
- **Qué:** se agrega la Fase 2 (boxeador y animaciones) y las demás se recorren un número. El gym, la ocupación de puestos y el control de premios ya hechos se reutilizan en la Fase 3.

## 2026-11-26 · [codex] · Fase 1 cerrada y gym de Fase 2
- **Qué:** el dueño confirma el panel y autoriza cerrar Fase 1 hoy; la prueba con API Services deshabilitado pasa a la checklist de Fase 7. La Fase 2 queda abierta hasta su recorrido manual.
- **Qué:** balance aprobado en esta sesión: rondas de 20 s, descanso de 5 s y máximo +4 por cada stat asociado. Configuración en `Config/Training.lua`; premio entero redondeado según resultado limitado a [0,1]. Un resultado 0 da 0. No hay progreso de rango ni combate todavía.
- **Por qué:** permite comparar fácilmente las cuatro estaciones y fija un límite verificable de ganancias. Cancelar no elimina el descanso; entrar a un servidor exige también 5 s antes de la primera ronda, para que reconectarse no permita ganar más rápido.
- **Qué:** mapa de bloques creado por `GymService` al arrancar, en `Workspace.GymFromRepo`, con entrada, paredes, piso, espacio marcado para el futuro ring y dos puestos de cada tipo. Personajes aparecen en la entrada elevada, separada de la baseplate preexistente. No se crean lugares ni modelos externos.
- **Qué:** el servidor usa ProximityPrompt.Triggered, comprueba distancia, vida, sesión cargada, ocupación y descanso; abre la ronda y acepta solo un número finito al terminar. Rechaza anticipos y duplicados, limita resultado/premio y cancela al morir, salir, alejarse o vencer la ventana de entrega. Los tres RemoteEvents están definidos en `src/ReplicatedStorage/Remotes/`.
- **Límite deliberado:** el resultado cliente no prueba su habilidad; un cliente alterado puede declarar 1, pero no cobrar más de +4 por stat cada 25 s ni superar el rango. Es el contrato solicitado para esta fase; endurecimiento adicional queda para Fase 7. Referencia: [validación de entradas cliente en Roblox](https://create.roblox.com/docs/scripting/security/client-server-boundary).
- **Qué:** minijuegos simples con Espacio y botón de pantalla: ritmo normal/rápido para Saco/Pera, sostener/soltar para Caminadora/Pesas. Fuente, colores y tamaños base desde Theme. El HUD de stats se oculta durante la ronda para no superponerse en celular.
- **Asset 203785492:** encontrado dentro de `C:/Users/Carlos/AppData/Local/Roblox/Plugins/RojoManagedPlugin.rbxm`, tabla `Sounds.Notification`. Es del plugin Rojo, no del lugar ni del repo. Se deja intacto según instrucción del dueño. Búsqueda reproducible en `tools/find-plugin-asset.py`; también se revisaron propiedades y scripts del lugar sin coincidencias.
- **Grafo:** Graphify 0.9.121 instalado con Python nativo temporal (MSYS no tenía ruedas compatibles). Generación local sin LLM: `graphify extract . --code-only --max-workers 1 --no-cluster` y `graphify cluster-only . --no-label`. Se versionan reporte/JSON/HTML; cachés y manifest local ignorados.

## 2026-11-26 · [claude] · Fase 1: HUD y pruebas desde MCP
- **Qué:** el script del cliente pasó de `init.client.lua` a `StatsHUD.client.lua` y `default.project.json` declara `StarterPlayerScripts` con su clase.
- **Por qué:** con `init.client.lua` dentro de la carpeta, Rojo intentaba convertir el propio `StarterPlayerScripts` en un LocalScript, chocaba con la clase real y el HUD nunca llegaba al juego.
- **Qué:** `Services/StudioDebug` crea, solo en Studio, una BindableFunction `ServerScriptService.StudioDebug` para cambiar stats y ver la sesión desde el MCP o la barra de comandos.
- **Por qué:** un `require` hecho desde el MCP carga una copia aparte del módulo, sin sesiones; por eso `SetStat` devolvía `false` y `GetSnapshot` `nil` aunque el guardado funcionaba. Lo mismo pasó en oaxacos. Fuera de Studio no existe.
- **Asset 203785492:** no aparece en el repo; viene de algo del lugar o de un plugin, no del código del juego. No bloquea la fase.

## 2026-11-26 · [codex] · Espera por candado de otra sesión
- **Qué:** la carga mantiene `EstadoDatos = "Cargando"` mientras encuentra un candado ajeno vigente. Reintenta cada `LockRetrySeconds = 2`, dentro de un plazo total `LockWaitSeconds = 30` desde el inicio de la carga; ambos valores están en `Config/Persistence.lua`. Si se libera o vence a tiempo, carga el progreso original. Si sigue ocupado al agotar el plazo, marca `Error` sin escribir datos.
- **Por qué:** una reconexión rápida puede llegar antes de que el servidor anterior termine de guardar y libere el candado. No debe fallar inmediatamente ni robar la sesión anterior.
- **Detalles:** los rechazos por datos inválidos y los errores de API conservan su tratamiento propio; solo el candado ajeno válido activa esta espera. Se cancelan reintentos al salir el jugador o cerrar el servidor. El plazo limita nuevas peticiones y esperas; una llamada UpdateAsync ya en curso depende del tiempo de respuesta de Roblox. Sustituye la necesidad inmediata de reconectar descrita en la entrada anterior.

## 2026-11-26 · [codex] · Datos y stats de Fase 1
- **Qué:** los 4 stats empiezan en 1; topes Novato 100, Amateur 250 y Semi-pro 500. El dueño eligió estos números explícitamente en esta sesión. Rango inicial Novato y puntos iniciales 0, sin ascensos implementados hasta Fase 4.
- **Por qué:** concretar el balance inicial solicitado, manteniendo valores en `Config/Stats.lua`.
- **Qué:** un registro versionado por UserId en `BoxPlayerData_v1`; adquisición y renovación de bloqueo de sesión dentro de UpdateAsync. Autoguardado cada 60 s, lease de 180 s, hasta 3 intentos separados por 2 s; cierre paralelo con espera máxima de 25 s. Parámetros en `Config/Persistence.lua`.
- **Por qué:** evitar que una sesión anterior sobrescriba otra y mantener acotados los reintentos. Si falla la carga o el registro es incompatible, la sesión solo muestra valores iniciales y nunca los guarda. Una sesión ocupada requiere reconectar; un cierre abrupto puede requerir esperar a que venza el bloqueo.
- **Qué:** los datos autoritativos viven en memoria del servidor; `SetStat` valida y limita valores; `GetSnapshot` devuelve una copia. Atributos `Fuerza`, `Velocidad`, `Stamina`, `Defensa`, `Rango`, `PuntosRango` y `EstadoDatos` son solo la vista replicada. No hay remotos para cambiar progreso.
- **Por qué:** impedir que atributos alterados por un cliente decidan datos guardados. El HUD escucha cambios y todo el estilo está en `Config/Theme.lua`. Los errores de guardado también muestran el aviso hasta recuperarse.
- **Referencia técnica:** bloqueo de sesión y UpdateAsync según [Roblox Creator Hub](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).
- **Validación:** simulación local aislada de servicios y scheduler con Fengari; no reemplaza Luau, API real ni prueba manual en Studio.

## 2026-11-26 · [claude] · Modo práctica y ForgeGUI
- **Qué:** al publicar se queda un ring de práctica contra NPC que no da puntos de rango. El rango solo se sube con PvP. Aprobado por la persona dueña.
- **Por qué:** con pocos jugadores conectados nadie se queda sin pelear, y el rango sigue siendo contra gente real.
- **Qué:** si ForgeGUI no da modelos 3D o no hay créditos, los modelos se hacen con bloques o del Creator Store gratis (sin scripts); ForgeGUI queda para interfaz, íconos y texturas. Aprobado.
- **Por qué:** en el proyecto anterior el plan de ForgeGUI no incluía modelos 3D y eso frenó el arte.

## 2026-11-26 · [claude] · Estructura del repo
- **Qué:** repo en Git con Rojo para sincronizar `src/` a Studio. El código vive en el repo; Studio solo sirve para probar.
- **Por qué:** en el proyecto de oaxacos, lo que se editaba directo en Studio se perdía o se desfasaba. Con el repo como fuente única, cualquier IA puede retomar el trabajo leyendo los archivos.
- **Qué:** una sola persona dueña del proyecto, con varias IAs posibles. Se conservan las reglas de bitácora, estado y ramas por fase, pero sin la división entre frontend y backend, porque no hay dos personas.
- **Por qué:** el protocolo de oaxacos evitó que las IAs se pisaran. Para un proyecto individual, lo que más se pierde es el hilo entre sesiones, así que eso se protege.
- **Qué:** cada fase tiene un criterio de "terminado" en una frase, y no pasa a la siguiente sin prueba manual anotada.
- **Por qué:** en oaxacos la mayoría de las fases quedaron con pendientes de prueba manual ("faltan dos clientes, celular y API"). Un criterio claro evita arrastrar pendientes.
- **Qué:** no se guardan archivos `.rbxl`/`.rbxlx` en el repo (ver `.gitignore`).
- **Por qué:** cada copia de lugar aparece en la lista de experiencias y confunde.

## 2026-11-26 · [claude] · Diseño del juego
- **Qué:** juego de boxeo que mezcla simulador de gym y juego de pelea. Los stats pesan mucho, pero entre niveles parecidos gana el mejor timing (esquivar justo da contraataque).
- **Por qué:** si solo cuentan los stats las peleas aburren; si solo cuenta la habilidad, entrenar no sirve.
- **Qué:** cada estación del gym es un minijuego; el resultado lo valida el servidor.
- **Por qué:** evita el autoclicker y hace que entrenar sea divertido.
- **Qué:** tope de stats por rango.
- **Por qué:** obliga a pelear para avanzar y conecta las dos mitades del juego.
- **Qué:** NPC solo durante el desarrollo; antes de publicar se quitan y queda solo PvP (decisión de la persona dueña). El NPC usa el mismo código de pelea que un jugador.
- **Por qué:** permite practicar solo mientras se construye, y quitar los NPC no obliga a rehacer el combate.
- **Qué:** estilo caricatura, gráficos e interfaz con ForgeGUI; la interfaz bonita va en la Fase 6.
- **Por qué:** primero que funcione. Si ForgeGUI no da modelos 3D, se usan bloques o Creator Store gratis.
- **Qué:** v1 con 3 rangos y 5 movimientos; torneos, cosméticos y monedas después de publicar.
- **Por qué:** alcance chico para terminarlo.

## 2026-11-26 · [claude] · Commits directos a main
- **Qué:** se trabaja directo en `main`, sin ramas por fase ni Pull Requests. Cada commit debe dejar el juego sin romper.
- **Por qué:** la persona dueña del proyecto lo trabaja sola y prefiere avanzar sin pasos de Git extra. El control de calidad sigue en las validaciones rápidas y en la prueba manual anotada en `ESTADO.md`.
