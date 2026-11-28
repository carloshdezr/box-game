# Prueba manual — Fase 3: gym jugable (parte A aprobada, parte B en curso)

Solo en el lugar de pruebas **placeId 111090309292395**. La IA sincroniza con Rojo; tú no corres comandos. No guardes ni publiques el lugar para esta prueba.

**Parte A (golpes, esquive, guardia, saco, energía y cámara): aprobada por el dueño el 2026-11-28.** La guía de la parte A queda abajo como referencia.

**Parte B:** la caminadora ya está hecha (sección siguiente). Las pesas y la pera siguen con los minijuegos viejos.

## Parte B — Caminadora (unos 3 minutos)

1. **Subirse.** Ve a una de las dos caminadoras (tapete verde agua). Párate detrás de la cinta y mantén **E** («Subirse»). No sale ninguna pantalla: el personaje queda parado sobre la cinta mirando hacia la consola, la cámara pasa a una vista fija de lado y el letrero de la consola dice el tramo (por ejemplo «LENTO 8 km/h»). Arriba aparece un panel pequeño con el tramo, «Luego RÁPIDO en 5 s» y una barra de posición: la marca blanca es dónde vas y la zona roja es el borde de atrás.
2. **Correr.** Mantén **W** (o flecha arriba; en celular, el joystick hacia adelante). El boxeador corre con la animación de correr, más rápida cuanto más rápida va la cinta. Las rayas de la cinta corren hacia atrás y se oye el motor; al cambiar de tramo suena un pitido.
3. **Tramos.** La cinta empieza en **LENTO** y luego cambia sola entre **LENTO (8)**, **RÁPIDO (13)** y **SPRINT (18)**; nunca dos sprints seguidos. Con Stamina baja corres a unos 16.5: en LENTO y RÁPIDO avanzas hasta el frente, en SPRINT la cinta te gana poco a poco (la marca se mueve hacia la zona roja) y al volver a RÁPIDO recuperas. Con más Stamina corres más rápido (Stamina 100 ≈ 18) y el sprint deja de arrastrarte.
4. **Caerse.** Si sueltas W, la cinta te arrastra hacia atrás enseguida. Al llegar al borde te caes de forma graciosa: brazos al aire, sales despedido hacia atrás y quedas sentado detrás de la cinta, con «¡Te caíste de la caminadora!». La sesión termina y la cinta se para.
5. **Energía.** Correr gasta energía (LENTO poco, SPRINT mucho), con la misma barra de la parte A. Por debajo de 20 % corres más lento. En cero te cansas, bajas de la cinta («Te cansaste: descansa y vuelve a subir») y quedas agotado unos segundos.
6. **Stamina.** Mientras corres sube la Stamina («+1 Stamina» sobre la barra): más en sprint, menos cansado. Máximo 10 por minuto y nunca pasa del tope del rango (100 en Novato).
7. **Bajarse.** **Espacio** te baja de la cinta (en celular, el botón ESQUIVA). En la caminadora no puedes pegar, esquivar ni cubrirte.
8. **Ocupada.** Mientras corres, el letrero de arriba dice «Caminadora OCUPADA» y nadie más puede subirse. No puedes subirte si estás en otro aparato.

### Valores fáciles de ajustar (caminadora)
`src/ReplicatedStorage/Config/Training.lua → Treadmill`: velocidades y duración de cada tramo, costo de energía y Stamina por segundo (`Segments`), tu velocidad corriendo (`RunSpeedBase`, `RunSpeedPerStamina`), largo y borde de la cinta, máximo por minuto, sonidos y mensajes. La cámara de lado: `Config/Camera.lua → TreadmillSide/Height/Ahead`.

### Comandos de prueba para la IA (caminadora)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("TreadmillStart", nil, "Caminadora_1") -- te sube (hay que estar cerca)
debug:Invoke("TreadmillRun", nil, true)             -- simula mantener W (false para soltar)
debug:Invoke("TreadmillLeave")
```

### Resultado rápido de la IA — caminadora (2026-11-28)
- Por el servidor: subir ancla al personaje sobre la cinta; corriendo, LENTO lo deja al frente; en SPRINT retrocede ~2 studs/s; al soltar, cae a los ~0.5 s con tropiezo, termina la sesión, se desancla y la máquina queda libre. Stamina subió con el tiempo corriendo.
- Teclado real con Studio al frente: W llega al servidor como «correr» y aguantó ~20 s en la cinta; al soltar W, se cayó. Capturas en `docs/referencias/fase3-caminadora/`: corriendo de lado con el letrero «LENTO 8 km/h», panel de tramo/posición y las tres fases del tropiezo.
- Encontrado y corregido: en este lugar el PlayerModule de Roblox no está en PlayerScripts, así que el cliente no podía leer el control; ahora lee W/flecha arriba y, en celular, la dirección del joystick respecto a la cámara. El esquive también lee WASD directo. La cámara de lado tapaba al corredor con la consola: se movió la cámara y el corredor ya no llega pegado a la consola. El sprint arrastraba demasiado: velocidad base 16.5 y sprints de 2.5–3.5 s.
- Stats: Stamina restaurada a 1 (subió en las pruebas); F22/V20/D2 sin tocar. Studio en Edit. Sin errores en la consola.
- No probado por la IA: joystick de celular real y dos jugadores en dos caminadoras.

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
