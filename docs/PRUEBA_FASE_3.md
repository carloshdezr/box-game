# Prueba manual — Fase 3: gym jugable (cerrada el 2026-11-28 por el dueño)

Solo en el lugar de pruebas **placeId 111090309292395**. La IA sincroniza con Rojo; tú no corres comandos. No guardes ni publiques el lugar para esta prueba.

**Parte A (golpes, esquive, guardia, saco, energía y cámara): aprobada por el dueño el 2026-11-28.** La guía de la parte A queda abajo como referencia.

**Parte B:** caminadora. **Parte C:** press de banca, mancuernas y cuerda para saltar. **Segunda tanda:** las 9 estaciones de Amateur y Semi-pro y los candados por rango.

## Ajustes del dueño antes de cerrar la Fase 3 (2026-11-28)

1. **Sin candados:** siendo Novato puedes usar todas las estaciones (sentadilla, pera, bicicleta, saco doble, cuerda de esquive…). Ya no hay letreros «🔒».
2. **El rango sube el peso máximo:** en el letrero junto a un aparato de fuerza sale «Tu máximo: N (Fuerza)» o «Tu máximo: N (Novato)», según qué te limite. En Novato el máximo es 6 aunque tengas mucha Fuerza; en Amateur 8 y en Semi-pro 10. Igual en la resistencia de la bicicleta y la intensidad de la llanta.
3. **Guardia tras esquivar:** en la zona de box mantén el clic derecho (guardia) y pulsa Espacio para esquivar. Al terminar el esquive vuelves solo a la guardia, sin soltar el clic derecho.

### Resultado rápido de la IA — ajustes (2026-11-28)
- Peso muerto siendo Novato: se sube. Con Fuerza 38, «Tu máximo: 4 (Fuerza)». Con Fuerza 100 de prueba, «Tu máximo: 6 (Novato)». En Semi-pro, «Tu máximo: 9 (Fuerza)». La bicicleta se sube siendo Novato.
- Guardia: bloqueando, esquive, y 0.5 s después vuelve a contar como bloqueando sin soltar; al soltar, deja de bloquear.
- Stats y rango restaurados (Semi-pro, F38). No probado por la IA: la misma prueba con el clic derecho y Espacio reales.

## Segunda tanda — 9 estaciones nuevas (unos 8 minutos)

Para ver cómo cambia el peso máximo con el rango, cámbialo desde la barra de comandos de Studio (con el juego en Play, contexto **Server**):

```lua
game.ServerScriptService.StudioDebug:Invoke("SetRank", nil, "Semi-pro")  -- también "Amateur" o "Novato"
```

El rango **se guarda**. Al terminar vuelve a Novato con la misma línea y `"Novato"` (si tienes algún stat arriba de 100 se recorta a 100).

1. ~~Candado~~ (quitado por el dueño: todas las estaciones se usan desde Novato).
2. **Fuerza (F para subirte, clic por repetición, Q/E peso, Espacio te bajas):**
   - **Sentadilla** (Amateur): barra en los hombros, bajas hasta los muslos horizontales. Fuerza y Stamina.
   - **Dominadas** (Amateur): quedas colgado de la barra y subes la barbilla. Q/E = lastre. Fuerza y Defensa.
   - **Peso muerto** (Semi-pro): barra en las manos, bajas a la barra del piso con la espalda recta. Fuerza.
   - **Abdominales** (Semi-pro): acostado en la colchoneta, encogimiento con los brazos cruzados. **Tu peso máximo depende de tu Defensa.**
   - **Llanta con mazo** (Semi-pro): cada clic es un **mazazo**: subes el mazo y lo bajas contra la llanta, que da un saltito y suena. Q/E = intensidad.
   - En todas: clic antes de terminar = repetición mala; más peso que tu máximo (letrero junto al aparato) = esfuerzo fallido.
3. **Bicicleta** (Amateur, cardio): F para subirte, **mantén W para pedalear**, Q/E = resistencia (letrero junto a la bici con tu máximo, que depende de tu Stamina). Con más resistencia que tu máximo pedaleas lento, gastas más energía, no ganas nada y sale «¡Mucha resistencia! Baja con Q». Espacio te bajas.
4. **Pera de velocidad** (Amateur, zona de box): F para subirte. La pera rebota sola a un ritmo. **Clic izquierdo = mano izquierda, clic derecho = mano derecha** (solo en esta estación); pega en cada rebote alternando manos. Cada golpe a tiempo suma racha («Racha ×3» sobre tu cabeza); misma mano dos veces o fuera de ritmo = «¡Racha perdida!». Q/E = ritmo más lento o más rápido. En celular: GOLPE = izquierda y el botón DER = derecha.
5. **Saco doble** (Semi-pro, zona de box, sin F): golpéalo con el combo; el saco se va y **regresa rápido hacia tu cara**. Esquiva con Espacio justo cuando regresa: Defensa extra y sube la racha. Si te pega (sale el efecto de golpe), pierdes la racha. Mientras el saco está fuera, los golpes no cuentan.
6. **Cuerda de esquive** (Semi-pro, zona de box, sin F): una cuerda a la altura de la cabeza entre dos postes. Camina a lo largo de ella y **pásala de un lado al otro por debajo con un esquive (A/D + Espacio)**. Cada pasada buena da Defensa y racha; hay que ir avanzando (esquivar en el mismo lugar no cuenta). Si la cruzas caminando sin esquivar, la cuerda se sacude, te pega y pierdes la racha.
7. Cada estación tiene su animación; dime cuáles se ven raras.

### Valores fáciles de ajustar (segunda tanda)
`src/ReplicatedStorage/Config/Training.lua`:
- `RequiredRank`: qué rango pide cada estación.
- `Apparatus.Stations`: peso por nivel, stat que marca el máximo (`LimitStat`, `MaxLevelBase`, `PerLevel`), stats por repetición, tiempos y energía de cada aparato de fuerza. Para la pera: ritmo (`PeriodBase`, `PeriodPerLevel`), margen (`Window`) y racha.
- `Bike`: resistencia máxima según Stamina, Stamina y energía por segundo, velocidad del pedaleo.
- `BoxDrills`: saco doble (`ReturnSeconds`, margen del esquive `DodgeEarly`/`DodgeLate`, stats por golpe y por esquive) y cuerda de esquive (ancho, cuánto hay que avanzar, stats), racha y máximo por minuto.

### Comandos de prueba para la IA (segunda tanda)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("SetRank", nil, "Semi-pro")                 -- se guarda; volver a "Novato" al terminar
debug:Invoke("Goto", nil, "Sentadilla_1")                 -- Dominadas_1, PesoMuerto_1, Abdominales_1, Llanta_1, Pera_1...
debug:Invoke("ApparatusStart", nil, "Sentadilla_1")       -- aparatos de fuerza y pera
debug:Invoke("ApparatusAction", nil, "Izq", horaDelClic)  -- pera: mano y hora de servidor del clic
debug:Invoke("TreadmillStart", nil, "Bicicleta_1")        -- bicicleta (TreadmillRun / TreadmillLevel / TreadmillLeave)
debug:Invoke("Punch") ; debug:Invoke("Dodge", nil, "EsquiveIzq")  -- saco doble y cuerda de esquive
```

### Resultado rápido de la IA — segunda tanda (2026-11-28)
- Se construyen las 14 estaciones (36 en total) sin errores; ya no quedan lugares grises de reserva.
- (Histórico, candados quitados después) Candados: como Novato, sentadilla y bicicleta rechazadas con «🔒 Se desbloquea en Amateur»; la banca sí. El aviso de F dice «🔒 Amateur» y el letrero chico «🔒 AMATEUR». Con Semi-pro, la sentadilla abre.
- Fuerza: sentadilla con repetición buena, rápida (fallo) y con peso 10 sobre máximo 4 (fallo); letrero «PESO 10 · 150 kg / Tu máximo: 4». Abdominales con máximo 2 (Defensa 2). Llanta: mazazo aceptado, el mazo del soporte se oculta al subirte y vuelve al bajarte.
- Poses congeladas y capturadas de sentadilla, peso muerto, dominadas (colgado y arriba), abdominales, llanta (preparación, impacto con el mazo apoyado en la llanta), pera y bicicleta (`estaciones-poses.jpg`).
- Pera: 5 golpes al ritmo (Izq, Der, Der, Izq, Der): racha 1, 2, se corta en la Der repetida, luego 1, 2; fuera de ritmo corta la racha. La pera oscila de 2° a 13° al ritmo.
- Bicicleta: pedaleando nivel 1 (velocidad de pedaleo 0.86); en resistencia 10 sobre máximo 3 pedalea a 0.45 y la energía baja de 103 a 84 en 1.5 s; sin W vuelve a la pose quieta; al bajarte quedas de pie y sin anclar.
- Saco doble: golpe → el saco regresa a los 0.55 s; esquive a tiempo = «Esquivado» y racha 1; sin esquivar = «Pego», racha 0 y efecto de golpe sin quitar vida. En el cliente el saco se aleja 1.6 studs, regresa 1.6 hacia ti a los 0.58 s y se calma.
- Cuerda de esquive: pasada con esquive = racha 1; volver sin avanzar no suma; cruzarla sin esquivar = racha 0 y la cuerda se sacude.
- Capturas de las zonas: `estaciones-box.jpg` y `estaciones-fuerza.jpg`. Sin errores en la consola. Rango vuelto a Novato y stats sin cambios (F30/V28/S8/D2). Studio en Edit.
- No probado por la IA: clics reales del mouse en la pera y esquives reales en el saco doble y la cuerda (se probaron con los comandos de arriba), celular y dos jugadores.

## Zonas y gym grande (unos 3 minutos)

Al dar Play apareces en la **recepción** (al sur, junto a la entrada). Delante hay tres zonas con letreros grandes: **ZONA DE BOX** (izquierda, piso de madera), **CARDIO** (centro) y **FUERZA** (derecha, piso oscuro de hule).

1. En la recepción y en los pasillos: camina con WASD, **Espacio salta**, la cámara es la normal de Roblox (**gira con clic derecho**) y el personaje está parado relajado. Clic izquierdo no golpea y clic derecho no bloquea. Abajo dice «Clic derecho: girar la cámara · Espacio: saltar · Entra a la zona de box para pelear».
2. La zona de box es un **cuarto con paredes altas**: solo se entra por los **arcos amarillos con letrero rojo «ZONA DE BOX»** (uno desde el pasillo de la recepción y otro desde el pasillo entre box y cardio). Las demás paredes no dejan pasar ni saltando.
3. Cruza el arco caminando: un poco después de pasarlo, **«Zona de box»** aparece con fundido arriba y se desvanece; el personaje **sube los guantes** a la guardia (animación corta, sin cambio de golpe); la cámara pasa **suavemente en ~0.5 s** a la fija detrás y el mouse se fija al centro **solo cuando la cámara llega**; la luz se pone **un poco más cálida** y sube el **sonido de box** (golpes al saco y cuerdas) mientras el murmullo del gym baja. Clic = combo, clic derecho = bloquear, **Espacio = esquivar** (ya no salta).
4. Sal por el arco: tienes que alejarte unos pasos (unos 3 studs) para salir. El personaje **baja los guantes**, la cámara vuelve suave a la normal, la luz y el sonido regresan poco a poco, y vuelve el salto.
5. Camina pegado a la orilla del arco (un paso adentro, un paso afuera): **no debe cambiar de modo a cada paso**.
6. Mira el gym: las 14 estaciones (2 o 3 de cada una); el espacio del ring marcado en la zona de box; las de Amateur y Semi-pro con su letrero de rango (ver «Segunda tanda»). Detalles: espejos, bancas, bebederos, ventiladores, tapetes para estirar.
7. Prueba una estación de cada zona (saco, caminadora, banca): deben funcionar igual que antes.

### Valores fáciles de ajustar (zonas)
`src/ReplicatedStorage/Config/Gym.lua`: tamaño del edificio, rectángulos de cada zona, zona de pelea, arcos y altura de las paredes del box (`BoxArches`, `BoxWallHeight`), margen para entrar y salir (`EnterMargin` 1.5, `ExitMargin` 3), aviso y su fundido, duración de la transición de la cámara (`CameraBlendSeconds` 0.5), ambiente (`Ambience`: tinte, volúmenes, sonidos y tiempo de fundido), altura del salto y ring. El rango que pide cada estación: `Config/Training.lua → RequiredRank`. Mezcla de los guantes: `Config/Boxer.lua → GuardBlendSeconds`. `Config/Training.lua → Layout`: fila y columnas (una por copia) de cada estación.

### Comandos de prueba para la IA (zonas)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("Goto", nil, "Box")        -- también "Cardio", "Fuerza", "Recepcion" o una estación: "Saco_2", "Banca_3"
debug:Invoke("Goto", nil, nil, Vector3.new(-85, 4, 40))  -- posición relativa al origen del gym
```

### Resultado rápido de la IA — transición suave entre zonas (2026-11-28 19:50)
- Margen de transición: oscilando en la orilla por fuera (un stud adentro de la pared sin pasar el margen) 8 de 8 veces siguió en «Pasillo»; entró al pasar 1.5 studs; oscilando por dentro (hasta 2 studs afuera) 8 de 8 siguió en «Box»; salió a los 3 studs. Igual en el arco este. Las paredes del box bloquean fuera de los arcos.
- Dos entradas y dos salidas seguidas: cámara a la fija y de vuelta a la normal en 0.52 s cada vez; el mouse se fijó al centro al terminar la transición (0.52 s), no al entrar; «SubirGuardia» al entrar y «BajarGuardia» al salir cada vez.
- Caminando de verdad con W a través del arco y con S de regreso: la cámara se movió como mucho 0.55 studs por cuadro, sin giros bruscos.
- Aviso: transparencia 0.38 a los 0.1 s, 0 a los 0.3 s, 0.94 a los 2.2 s (aparece y se va con fundido).
- Ambiente: tinte cálido dentro (1, 0.91, 0.80) y blanco otra vez al salir; murmullo del gym y los 6 sonidos de box cargados.
- Captura del arco: `docs/referencias/fase3-gym/arco-zona-box.jpg`. Sin errores en la consola. Studio en Edit.
- Nota: Studio estaba en Play con el código anterior (sesión abierta); se detuvo y se volvió a dar Play para cargar el nuevo. Los stats (F28/V26/S8/D2) no se tocaron.
- No probado por la IA: escuchar el ambiente (solo se comprobó que carga y que cambia el volumen), celular y dos jugadores.

### Resultado rápido de la IA — zonas y gym grande (2026-11-28)
- Gym nuevo sin errores al cargar: 308 piezas, 18 estaciones que funcionan (3 de cada una) y 17 lugares con candado. Apareces en la recepción (zona «Recepcion», salto 7.2).
- Servidor: en cardio, golpe, esquive y bloqueo rechazados; en la zona de box, 4 de 4 golpes y bloqueo aceptados, salto 0; al pasar a fuerza la guardia se soltó sola y volvió el salto.
- Teclado real: en cardio Espacio saltó (subió unos 7 studs), cámara normal y mouse libre; en la zona de box Espacio esquivó, cámara fija con mouse centrado, aviso «Zona de box» visible y ayuda de pelea.
- Estaciones en su lugar nuevo: el saco se balancea al golpearlo; caminadora, banca, mancuernas y cuerda se suben y responden; la pera abre su minijuego viejo.
- Capturas en `docs/referencias/fase3-gym/`: vista aérea, zona de box en perspectiva y modo pelea en guardia.
- Stats sin cambios (F27/V25/S7/D2). Studio en Edit. Sin errores en la consola.
- No probado por la IA: cruzar a la zona caminando y ver el aviso en pantalla (se comprobó por atributos), celular y dos jugadores.

## Parte C — Press de banca, mancuernas y cuerda para saltar (unos 5 minutos)

Las tres usan el mismo sistema: te subes con **F** («Usar»), **Espacio** te baja, cámara normal en tercera persona (gira con el mouse), sin barras arriba y con la misma barra de energía. En celular: GOLPE = repetición o salto, − y + = peso o velocidad, ESQUIVA = bajarte. La línea de ayuda de abajo explica los controles del aparato. Mientras estás en un aparato, E y Q no activan otros aparatos.

**Press de banca** (zona de fuerza, fila del fondo)
1. Mantén F junto al banco: el boxeador se acuesta boca arriba con la barra en las manos (la barra del rack desaparece mientras la tienes). Junto al banco hay un letrero: **«PESO 1 · 10 kg / Tu máximo: N»**.
2. **Clic** = una repetición: sube la barra hasta estirar los brazos y la baja al pecho. Cada repetición buena gasta un poco de energía y suma Fuerza (más con más peso).
3. Da **clic antes de que termine** la repetición: sale mal («¡Muy rápido!…»), gasta energía y no da nada.
4. **E sube y Q baja el peso** (1 a 10). Tu máximo depende de tu Fuerza (Fuerza 26 → 3; Fuerza 100 → 9). Si pones más que tu máximo, el letrero se pone rojo y al dar clic sale el **esfuerzo fallido** (la barra se queda a medio camino temblando y cae) con «¡Demasiado peso!…».
5. **Espacio** te levanta del banco y la barra vuelve al rack.

**Mancuernas** (zona de fuerza, segunda fila)
6. Igual que la banca, pero de pie frente al rack y el espejo: clic = un curl con las dos mancuernas (amarillas, en las manos). Mismo peso con Q/E, mismo máximo según Fuerza, mismo esfuerzo fallido.

**Cuerda para saltar** (zona de cardio, segunda fila)
7. Mantén F en la colchoneta: el boxeador toma la cuerda y, tras un momento, la cuerda empieza a girar sola (pasa por encima de la cabeza y por debajo de los pies). Letrero: **«VELOCIDAD 1 · 0.98 s por vuelta»**.
8. **Clic justo cuando la cuerda pasa por los pies** = salto. Cada salto bueno suma Stamina y Velocidad, y la racha da un extra.
9. Si das clic a destiempo, o no saltas cuando pasa la cuerda, **te enredas** (tropiezo, «¡Te enredaste con la cuerda!»), pierdes la racha y la cuerda vuelve a empezar tras un momento.
10. **E/Q** cambian la velocidad de la cuerda (1 a 5): más rápida, más difícil y más ganancia.

**En todas:** máximo 10 por stat por minuto (sumando los tres aparatos) y nunca pasa del tope del rango. Si te quedas sin energía, te bajas cansado.

### Valores fáciles de ajustar (parte C)
`src/ReplicatedStorage/Config/Training.lua → Apparatus`: por estación, stats por repetición, niveles, kg por nivel, máximo según Fuerza, duración de la repetición, energía, margen de la cuerda (`Window`), velocidad de la cuerda (`PeriodBase`, `PeriodPerLevel`), extra por racha y mensajes. Para una estación nueva se copia una entrada y se cambian animación, valores y stats.

### Comandos de prueba para la IA (parte C)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("ApparatusStart", nil, "Banca_1")   -- también Mancuernas_1, CuerdaSaltar_1 (hay que estar cerca)
debug:Invoke("ApparatusAction")                  -- una repetición; en la cuerda: ("ApparatusAction", nil, nil, horaDelClic)
debug:Invoke("ApparatusLevel", nil, nil, 3)      -- peso o velocidad
debug:Invoke("ApparatusLeave")
```

### Resultado rápido de la IA — parte C (2026-11-28)
- Gym con las estaciones nuevas en sus zonas (Banca, Mancuernas, CuerdaSaltar) y sin errores al cargar.
- Banca y mancuernas por el servidor: subir con tecla F, anclado y pose correcta; repetición buena gasta energía; clic inmediato → repetición mala; peso 9 con máximo 3 → esfuerzo fallido; 6 de 6 repeticiones al ritmo con peso 3; al bajar se desancla, la máquina queda libre y la barra vuelve al rack. La Fuerza subió.
- Cuerda: 5 de 5 saltos a tiempo (racha 5); salto a mitad de vuelta → tropiezo y racha 0; sin saltar → tropiezo a los 1.5 s (justo después de la primera vuelta); nivel 4 → 0.62 s por vuelta.
- Mouse y teclado reales en la banca: los clics llegan como repetición y E subió el peso de 1 a 3, visible en el letrero.
- Capturas en `docs/referencias/fase3-aparatos/`: acostado en la banca con la barra, mancuernas y cuerda con la cámara normal, curl y banca arriba. Se movió el letrero (lo tapaba el soporte) y se agrandaron las mancuernas (los guantes las tapaban); el último ajuste de tamaño no se volvió a capturar.
- Stats restaurados a F26/V23/S5/D2. Studio en Edit. Sin errores en la consola.
- No probado por la IA: saltar la cuerda a mano a tiempo con el mouse real, celular y dos jugadores.

## Parte B — Caminadora (unos 3 minutos)

1. **Subirse.** Ve a una de las dos caminadoras (tapete verde agua), párate detrás de la cinta y mantén **F** («Subirse»). Ya no es E, porque E ahora sube la velocidad. No sale ninguna pantalla: el personaje queda sobre la cinta mirando a la consola y la cámara sigue siendo la normal en tercera persona (gira con el mouse). El letrero de la consola dice **«VELOCIDAD 1 · 5.6 km/h»**. No hay panel arriba.
2. **Velocidad.** **E sube y Q baja** un nivel (del 1 al 10); en celular, botones **+** y **−**. Cada cambio suena un pitido y se ve solo en el letrero de la consola: verde hasta el 4, amarillo del 5 al 7, rojo del 8 al 10. Las rayas de la cinta y el motor van más rápido cuanto más alto el nivel. Mientras estás en la cinta, E y Q no activan otros aparatos.
3. **Correr.** Mantén **W** (o flecha arriba; en celular, el joystick hacia adelante). El boxeador corre con la animación de correr al ritmo de la cinta.
4. **Tu límite.** Lo más rápido que puedes correr depende de tu Stamina: con Stamina 1–3 aguantas hasta el **nivel 3**; con Stamina 100, hasta el **nivel 8**. Si pones un nivel más alto, la cinta te gana poco a poco y te caes. Si sueltas W, te arrastra enseguida.
5. **Caerse.** Al llegar al borde de atrás: brazos al aire, sales despedido hacia atrás y quedas sentado detrás de la cinta, con «¡Te caíste de la caminadora!». La sesión termina y la cinta se para.
6. **Energía y Stamina.** Corriendo gastas energía y ganas Stamina por segundo, ambas más altas cuanto más alto el nivel (nivel 3: 2.7 de energía y 0.12 de Stamina por segundo). Máximo 10 de Stamina por minuto y nunca pasa del tope del rango. Por debajo de 20 % de energía corres más lento y ganas menos; en cero te bajas cansado.
7. **Bajarse.** **Espacio** te baja (en celular, ESQUIVA). La línea de ayuda de abajo cambia a «W: correr · Q / E: velocidad de la cinta · Espacio: bajarte». En la cinta no puedes pegar, esquivar ni cubrirte.
8. **Ocupada.** El letrero de arriba dice «Caminadora OCUPADA» y nadie más puede subirse. No puedes subirte si estás en otro aparato.

### Valores fáciles de ajustar (caminadora)
`src/ReplicatedStorage/Config/Training.lua → Treadmill`: niveles y velocidad por nivel (`MinLevel`, `MaxLevel`, `SpeedBase`, `SpeedPerLevel`), tu velocidad máxima según Stamina (`RunSpeedBase`, `RunSpeedPerStamina`, `RunSpeedMax`), Stamina y energía por nivel (`StaminaPerLevel`, `EnergyPerLevel`), máximo por minuto, tecla para subirse (`PromptKey`), sonidos y mensajes.

### Comandos de prueba para la IA (caminadora)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("TreadmillStart", nil, "Caminadora_1") -- te sube (hay que estar cerca)
debug:Invoke("TreadmillLevel", nil, nil, 5)         -- fija el nivel (1-10)
debug:Invoke("TreadmillRun", nil, true)             -- simula mantener W (false para soltar)
debug:Invoke("TreadmillLeave")
```

### Resultado rápido de la IA — niveles elegidos por el jugador (2026-11-28)
- Prompt con tecla F; al subir, letrero «VELOCIDAD 1 · 5.6 km/h».
- Con Stamina 3, corriendo: nivel 3 (8.8) se sostiene al frente y gasta 2.7 de energía por segundo; nivel 8 (16.8) arrastra y se cae en unos 2 s, la cinta se para y el letrero vuelve a «CAMINADORA · F para subir».
- Teclado real con Studio al frente: E, E, E, Q → nivel 3 y letrero «VELOCIDAD 3 · 8.8 km/h»; Espacio → se baja. Mientras estás en la cinta, los avisos de otros aparatos se apagan y vuelven al bajarte. Cámara de pelea normal (mouse centrado), sin panel arriba. Captura: `docs/referencias/fase3-caminadora/niveles-camara.jpg`.
- Stats: Stamina subió con las pruebas y se dejó en 3; F26/V23/D2 sin tocar, y quedaron guardados. Hubo errores 502 temporales del DataStore de Roblox (el guardado reintenta solo). Studio en Edit.

### Historial: primera versión con tramos automáticos (reemplazada)
- Tenía tramos lento/rápido/sprint, panel arriba y cámara fija de lado; el dueño pidió quitarlos el 2026-11-28. Capturas viejas en `docs/referencias/fase3-caminadora/` (corriendo, hud-tramo, tropiezo; el tropiezo sigue igual).

## Parte A — Controles

| Acción | PC | Celular |
|---|---|---|
| Golpear (combo jab, jab, gancho, uppercut) | Clic izquierdo | Botón rojo GOLPE |
| Bloquear | Mantener clic derecho | Mantener botón BLOQUEO |
| Esquivar | Espacio | Botón ESQUIVA |
| Mirar / girar | Mover el mouse (sin clic) | Arrastrar el dedo, como siempre |
| Soltar el cursor para menús | Ctrl (otra vez Ctrl para volver) | — |
| Saltar | Ya no existe | El botón de salto desaparece |

## Recorrido (unos 5 minutos)

1. **Entrar.** Dale Play y haz clic una vez en el visor. Abajo al centro aparece la barra verde **Energía 100 / 100** y, en PC, la línea de ayuda con los controles.
2. **Cámara (cambio del 2026-11-28).** El cursor desaparece y queda un puntito blanco al centro. La cámara va **fija detrás del personaje** y gira con solo mover el mouse, sin clic derecho; el personaje siempre mira hacia donde apunta la cámara. Mover el mouse a la derecha gira a la derecha. La rueda acerca o aleja un poco. Pulsa **Ctrl**: aparece el cursor y el aviso «Cursor libre · Ctrl para volver a la cámara»; la cámara deja de girar. Ctrl otra vez y vuelve. Con el creador de apariencia o el panel de un minijuego abierto, el cursor se suelta solo. En celular la cámara sigue como antes.
3. **Esquive según la dirección (cambio).** La dirección es **relativa a la cámara** (en celular, la del joystick). El paso del cuerpo (unos 5 studs) va hacia el mismo lado que la inclinación, y al terminar vuelve a la guardia. Los guantes siempre quedan frente a la cara.
   - **A + Espacio:** se agacha e inclina a la **izquierda** y da el paso a la izquierda.
   - **D + Espacio:** lo mismo hacia la **derecha**.
   - **S + Espacio, o quieto + Espacio:** **pull back**, se echa hacia atrás con la cabeza atrás y da el paso atrás.
   - **W + Espacio:** **duck**, agachada profunda hacia adelante bajando la cabeza, con paso adelante.
   - En diagonal (por ejemplo W + A) gana el lado que más pesa; si es exacto, gana el lateral. Si pulsas Espacio muy seguido, solo sale uno cada casi un segundo. Nunca salta.
4. **Combo al aire (golpes rehechos).** Lejos del saco, da clics seguidos: debe salir **jab, jab, gancho, uppercut** y volver a empezar. Cada golpe tiene una pose de impacto clara (brazo extendido, hombro adelante, cadera girada) y vuelve rápido a la guardia. El brazo que no pega se queda cubriendo la cara. El uppercut ya **no lleva el brazo hacia atrás** antes de subir: carga con el guante bajo, por delante. Si esperas más de 0.8 s entre clics, vuelve a empezar desde el jab. Se oye un silbido en cada golpe. Un clic dado al final de un golpe se guarda y sale justo después (no se pierde).
5. **Saco.** Ve a cualquiera de los dos sacos (tapete rojo). Ya **no hay que darle a E ni sale ninguna pantalla**: el letrero dice «Clic para golpear». Párate de frente al saco, pegado al tapete, y da clics. Cada golpe que conecta debe tener:
   - sonido de golpe (el gancho y el uppercut suenan más fuerte),
   - un destello amarillo con chispas donde pega el guante,
   - un temblor corto de cámara (mayor en el uppercut),
   - una pausa muy corta del golpe al pegar,
   - y el saco se **balancea** (el gancho lo empuja de lado, el uppercut hacia arriba) y luego se queda quieto solo.
6. **Stats.** Sigue golpeando el saco. Cada golpe suma una fracción; cada pocos golpes aparece arriba de la barra **«+1 Fuerza»** o **«+1 Velocidad»** y sube en el panel. Si golpeas de espaldas o lejos del saco, no da nada.
7. **Energía.** Cada golpe y cada esquive gastan energía. Cuando baja de 20 % la barra se pone amarilla: caminas más lento, pegas más lento y ganas menos. Si llega a cero: **«AGOTADO: descansa»**, barra roja, el boxeador se pone con las manos en las rodillas unos 2 s y no puede pegar ni esquivar. Deja de pegar un momento y la energía sube sola.
8. **Guardia (cambio).** Mantén clic derecho: sube los guantes a la cara y camina más lento. Mientras te cubres **no puedes pegar** y la energía **se recupera**, pero más lento que quieto. Encima de la barra de energía hay una **barra azul de Guardia**. Como en el gym nadie te pega, pide a la IA que simule golpes (comandos abajo); en la Fase 4 lo hará el rival:
   - cada golpe bloqueado baja la barra (el uppercut mucho más que el jab), suena un golpe agudo con chispas azules y quita un poco de vida;
   - al soltar el clic, la barra se rellena sola;
   - si llega a cero: **«¡GUARDIA ROTA!»** sobre la cabeza, sonido fuerte, destello naranja, el boxeador se tambalea con los brazos abiertos (~1.5 s, casi sin moverse ni pegar) y la barra se pone roja con la cuenta «GUARDIA ROTA 2.3 s». Durante ~3 s no puedes cubrirte; si mantienes el clic derecho, te cubres solo al terminar.
9. **Límites.** Si golpeas sin parar un buen rato aparece «Llegaste al máximo por minuto…»: ese minuto ya no da más. Al llegar al tope del rango (100 en Novato) aparece «Llegaste al máximo de tu rango, pelea para subir».
10. **Otros aparatos.** Caminadora, pesas y pera siguen igual que antes (E y panel). Durante esas rondas, Espacio y los clics sirven para el minijuego, no para pegar ni esquivar.
11. **Celular.** En el emulador o un teléfono: los tres botones redondos a la derecha funcionan igual (BLOQUEO hay que mantenerlo).
12. **Dos jugadores (si puedes).** Con dos clientes, cada uno ve los golpes del otro, el destello y el saco moviéndose.

Anota en `docs/ESTADO.md` (o dímelo) qué se sintió bien y qué no: fuerza del temblor, tamaño del destello, sonidos, distancia del esquive, velocidad de los golpes, cuánto dura la energía.

## Valores fáciles de ajustar

Todo está en `src/ReplicatedStorage/Config/Combat.lua` y `Config/Training.lua → Bag`:
- Reinicio del combo: `ComboResetSeconds = 0.8`.
- Cámara de PC: `Config/Camera.lua` (distancia, altura, sensibilidad, límites para mirar arriba/abajo).
- Poses de los golpes: `src/ReplicatedStorage/BoxerKeyframes.lua`.
- Esquive: `DodgeSpeed`, `DodgeSeconds`, `DodgeCooldownSeconds`, `DodgeCost`.
- Energía: `EnergyBase`, `EnergyPerStamina`, `RegenPerSecond`, costos por golpe.
- Sensación: `Feel` (temblor, pausa, empuje al saco, chispas, destello) y `Sounds` (IDs de sonido de la Creator Store; se pueden cambiar por otros).
- Saco: `Rewards` por golpe, `MaxPerMinute`, balanceo (`MaxSwingDegrees`, `DampingTorque`).

## Comandos de prueba para la IA (MCP, contexto Server)

```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("Punch")               -- siguiente golpe del combo
debug:Invoke("Dodge")
debug:Invoke("Block", nil, true)    -- false para soltar
debug:Invoke("Energy", nil, nil, 3) -- fija la energía (0 = agotado)
debug:Invoke("Hit", nil, "Uppercut") -- simula un golpe recibido: "Jab", "Gancho" o "Uppercut"
debug:Invoke("Heal")                -- vida al máximo
```

## Resultado rápido de la IA — guardia con barra y ruptura (2026-11-28)

- Energía: quieto recupera 22/s; cubriéndose, 8.6/s. Golpear cubriéndose: rechazado.
- Golpes simulados con StudioDebug: jab bloqueado → guardia 100 → 88, vida 100 → 99 (chip); uppercut → 53; uppercut + gancho → **Roto**: guardia 0, tambaleo, velocidad 3; cubrirse y golpear rechazados. A 1.7 s sigue sin poder cubrirse; a 3.2 s ya puede. Golpe sin cubrirse: Limpio, 8 de vida. La guardia se rellena de 43 a 95 en 2 s.
- Aviso «¡GUARDIA ROTA!» comprobado en el cliente. Se corrigió que se perdiera si llegaban varios golpes en el mismo instante (ahora tiene su propio atributo).
- Capturas en `docs/referencias/fase3-guardia/`: barra azul, barra roja «GUARDIA ROTA» y pose de tambaleo. Sin errores en la consola. Stats sin tocar (F14/V13/S1/D2). Studio en Edit.

## Resultado rápido de la IA — esquive por dirección (2026-11-28)

- Teclas reales con Studio al frente: A → EsquiveIzq (5.1–5.2 studs a la izquierda), D → EsquiveDer (5.5–5.6 a la derecha), S → EsquiveAtras (5.1 atrás), W → EsquiveAbajo (5.2 adelante), quieto → EsquiveAtras (4.7 atrás). 7 de 7 pruebas correctas; el servidor guardó la dirección en cada una.
- Primer intento: a veces A daba «atrás» porque se leía el movimiento del personaje, que llega un cuadro tarde. Ahora se lee directamente el control (teclas o joystick).
- Capturas de cada dirección: `docs/referencias/fase3-esquive/cuatro-direcciones.jpg` (fila de arriba, de frente: izquierda, derecha, atrás; abajo: agachada de frente, atrás de lado, agachada de lado) y `atras-lado.jpg` (pull back con un poco más de inclinación). Sin errores en la consola. Stats sin tocar (F11/V11/S1/D2). Studio en Edit.

## Resultado rápido de la IA — ajustes del 2026-11-28 (tarde)

- Golpe raro encontrado: la **carga del uppercut** llevaba el brazo derecho detrás de la cadera (hombro en −18°). Además, en jab y gancho el torso giraba hacia el lado contrario, así que el jab salía en diagonal hacia afuera. Corregido.
- Posición de los guantes medida en Studio en cada pose de impacto (respecto al cuerpo): el jab sale recto al centro, 2.3 studs adelante; el gancho cruza al frente a la altura de la cabeza; el uppercut termina frente a la barbilla; el guante que no pega queda frente a la cara en los tres (casi igual que en guardia). Las capturas salieron negras (Studio no estaba al frente), por eso se midió con números.
- Esquive medido dos veces con Espacio real: 4.75 studs. La cabeza baja de 1.2 a 0.4 y los guantes quedan a la altura de la cara.
- Cámara: Scriptable a ~11 studs, mouse centrado, personaje sin giro automático. Ctrl suelta y vuelve a fijar el cursor. El movimiento simulado del mouse no sirve para confirmar el sentido del giro: **confírmalo tú**.
- Clics reales frente al saco con las poses nuevas: 4 de 4 golpes conectaron. Sin errores en la consola.
- Stats dejados en F5/V6/S1/D2 (como estaban al empezar) y Studio en Edit.

## Resultado rápido de la IA — 2026-11-28 (primera versión)

Revisiones de menos de 2 minutos cada una en el lugar autorizado, con Rojo conectado:
- Golpes por StudioDebug frente a Saco_1: jab, jab, gancho, uppercut en orden; 7 de 7 conectaron; el saco se desplazó ~1 stud y quedó quieto en menos de 1 s; energía 100 → 82.
- Clics reales en el visor: 4 clics → jab, jab, gancho, uppercut; 4 destellos; sonidos de golpe y fuertes cargados; Fuerza y Velocidad subieron 1.
- Espacio real: paso de esquive (12 studs, se bajó la velocidad a 34, unos 8 estimados, sin volver a medir) y el servidor lo registró. Salto desactivado.
- Energía 3 + golpe → 0, agotado, velocidad 5, golpe y esquive rechazados; a los 3 s se recupera (47.8). Bloqueo: velocidad 8 y golpe rechazado mientras bloquea.
- Captura: pose de bloqueo, barra de energía y ayuda visibles. Sin errores nuevos en la consola.
- Stats restaurados a F1/V2/S1/D2 y Studio en Edit.
- No probado por la IA: celular, dos clientes, sensación real del temblor y la pausa. Eso es tu prueba.
