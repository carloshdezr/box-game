# Diseño del juego: box-game

> Documento vivo. Lo que no esté claro se marca como **(pendiente)** en lugar de inventarlo. Los números reales viven en `src/ReplicatedStorage/Config/`; aquí solo se explica el porqué.

## 1. Idea en una frase
Un juego de boxeo estilo caricatura donde entrenas de verdad en el gym (corres, golpeas el saco, levantas pesas) mientras tu boxeador se pone más grande, para subir tus stats y luego peleas en el ring contra otros jugadores para subir de rango, de Novato a Campeón mundial.

## 2. Jugador y por qué vuelve
- **Quién lo juega:** jugadores de Roblox a los que les gustan los simuladores de gym y los juegos de pelea. Tiene que funcionar en PC y en celular.
- **Por qué vuelve:** siempre hay un rango siguiente, sus stats se guardan, y cada pelea ganada se siente como avance. Entrenar es rápido y divertido, no solo dar clics.

## 3. Mecánica central
Combina dos tipos de juego:
- **Simulador de gym:** entrenar sube tus stats.
- **Juego de pelea:** en el ring gana el que pega y esquiva mejor.

**Regla de oro:** los stats pesan mucho, pero entre dos jugadores de nivel parecido gana el que tiene mejor timing. Un jugador con muchos menos stats casi nunca le gana a uno mucho más fuerte; uno con stats parecidos sí puede ganar jugando mejor.

## 4. Bucle de juego
1. Entrenas en el gym con minijuegos y subes tus stats.
2. Llegas al tope de stats de tu rango (no puedes seguir subiendo hasta ascender).
3. Peleas en el ring para ganar puntos de rango.
4. Al ascender, se desbloquea un tope más alto y equipo de gym mejor.
5. Vuelves al gym, ahora con más fuerza. Y así.

El tope por rango obliga a pelear: no se puede llegar a Campeón solo entrenando sin salir del gym.

## 5. Stats

| Stat | Para qué sirve en la pelea | Dónde se entrena |
|---|---|---|
| Fuerza | Cuánto daño hace cada golpe | Pesas, saco |
| Velocidad | Qué tan rápido sale cada golpe y cuánto tarda en recuperarse | Saco, pera |
| Stamina | Cuántos golpes puedes tirar antes de cansarte, y qué tan rápido te recuperas | Caminadora |
| Defensa | Cuánto daño aguantas y qué tan amplio es el momento para esquivar | Pera (reflejos), pesas |

Todos empiezan en el mismo valor y se guardan entre sesiones.

## 6. Gym jugable (entrenamiento físico)
El gym no son minijuegos de "picarle al verde": tu personaje entrena de verdad y se ve. Lo que haces con las teclas es lo que hace tu boxeador.

### Energía (cansancio)
- Al entrenar aparece una barra de **Energía**. Cada golpe, cada repetición y correr rápido la gastan.
- Con la energía baja, el personaje se mueve más lento, los golpes salen débiles y lo que ganas baja mucho. Si se vacía, tiene que descansar unos segundos (animación de cansado, manos en las rodillas).
- La energía se recupera sola si dejas de entrenar.
- El stat **Stamina** sube tu energía máxima y qué tan rápido se recupera. Así entrenar caminadora te deja entrenar más tiempo lo demás.
- Lo que más rinde es entrenar con ritmo sin agotarte, no machacar el botón.

### Gym completo (decisión del dueño, 2026-11-28)
El gym tiene **14 estaciones** en **3 zonas**. **Todas se pueden usar desde Novato** (ajuste del dueño del 2026-11-28: se quitaron los candados). La columna «Rango» de la tabla queda como referencia de dificultad. El rango sube el **tope de stats** y el **peso, la intensidad o la resistencia máxima** de los aparatos (ver sección 8).

| Rango | Estación | Zona | Control | Da |
|---|---|---|---|---|
| Novato | Saco pesado | Boxeo | Combo de golpes | Fuerza y Velocidad |
| Novato | Caminadora | Cardio | Correr (W + Q/E) | Stamina |
| Novato | Cuerda para saltar | Cardio | Repetición con ritmo (al ritmo de la cuerda) | Stamina y Velocidad |
| Novato | Press de banca | Fuerza | Repetición con ritmo | Fuerza |
| Novato | Mancuernas | Fuerza | Repetición con ritmo | Fuerza |
| Amateur | Pera de velocidad | Boxeo | Ritmo izquierda/derecha | Velocidad y Defensa |
| Amateur | Sentadilla | Fuerza | Repetición con ritmo | Fuerza y Stamina |
| Amateur | Dominadas | Fuerza | Repetición con ritmo | Fuerza y Defensa |
| Amateur | Bicicleta | Cardio | Correr (W + Q/E) | Stamina |
| Semi-pro | Peso muerto | Fuerza | Repetición con ritmo | Fuerza |
| Semi-pro | Saco doble | Boxeo | Combo de golpes + esquive cuando regresa | Velocidad y Defensa |
| Semi-pro | Cuerda de esquive | Boxeo | Esquive de lado (A/D + Espacio) por debajo de la cuerda | Defensa |
| Semi-pro | Llanta con mazo | Fuerza | Repetición con ritmo | Fuerza y Stamina |
| Semi-pro | Abdominales | Fuerza | Repetición con ritmo | Defensa |

### Edificio y zonas (cambio del dueño, 2026-11-28)
El gym es un **edificio grande generado desde el repo** (unos 260 × 200 studs; medidas en `Config/Gym.lua`):
- **Entrada y recepción** al sur: mostrador, bancas, plantas y agua. Ahí apareces.
- Tres zonas separadas por **pasillos y muros bajos** con aberturas, cada una con su **letrero grande** (sobre la entrada de la zona y en la pared del fondo) y su piso:
  - **Zona de box** (oeste, piso de madera): saco pesado ×3, pera ×3, saco doble ×2, cuerda de esquive ×2 y el **espacio del ring** (marcado en el piso con esquinas y letrero, para la Fase 4). Espejo para sombra, bancas, agua y ventiladores.
  - **Zona de cardio** (centro): caminadora ×3, cuerda para saltar ×3, bicicleta ×3, tapetes para estirar, ventiladores y agua.
  - **Zona de fuerza** (este, piso de hule): press de banca ×3, mancuernas ×3, peso muerto ×2, llanta con mazo ×2, sentadilla ×2, dominadas ×2, abdominales ×2; espejo grande, discos y agua.
- Hay 2 o 3 de cada aparato para que no haya fila.
- **Sin candados** (ajuste del dueño, 2026-11-28): todas las estaciones se usan desde Novato. Tu peso máximo en un aparato es lo menor entre lo que permite tu stat y lo que permite tu rango. En el letrero junto al aparato sale, por ejemplo, «Tu máximo: 6 (Novato)» o «Tu máximo: 4 (Fuerza)», según cuál de los dos te limite.

**Dos modos de juego según la zona:**
- **Zona de gym (fuerza, cardio, pasillos y recepción):** movimiento normal de Roblox, **Espacio = saltar**, cámara normal (girar con clic derecho). Sin golpes, sin esquive y sin bloqueo.
- **Zona de box:** al entrar se activa el **modo pelea**: combo con clic izquierdo, **Espacio = esquivar**, clic derecho = bloquear y cámara fija detrás. Sale un aviso corto «Zona de box» y el personaje se pone en guardia. Al salir vuelve todo a normal (cámara, salto, pose relajada).
- El **servidor** sabe en qué zona está cada jugador (atributo `Zona`) y rechaza golpes, esquives y bloqueo fuera de la zona de box. También quita el salto en la zona de box.
- **Cambio suave** (pedido del dueño, 2026-11-28): la zona de box es un cuarto con paredes altas y se entra solo por **arcos con letrero «ZONA DE BOX»**. Entras al pasar el arco y sales solo al alejarte un poco (zona de transición, para que la orilla no cambie de modo a cada paso). La cámara pasa de normal a fija (y de vuelta) en ~0.5 s y el mouse se fija al centro al terminar; el personaje sube o baja los guantes con una animación corta mezclada; la luz se pone un poco más cálida y sube el sonido de box (golpes al saco, cuerdas) mientras baja el murmullo del gym; el aviso aparece y desaparece con fundido.

### Los 4 tipos de control (el código se reutiliza)
Todas las estaciones usan uno de estos cuatro controles. Para una estación nueva solo cambian la animación, los valores y los stats en `Config/Training.lua`.
1. **Combo de golpes** (saco pesado): clic izquierdo = jab, jab, gancho, uppercut, igual que en el combate.
2. **Correr (W + Q/E)** (caminadora, bicicleta): mantienes W; Q/E cambian el nivel; si vas más lento que la máquina, te caes.
3. **Repetición con ritmo** (banca, mancuernas, sentadilla, dominadas, peso muerto, llanta, abdominales, cuerda para saltar): clic izquierdo = una repetición con su animación. Si das clic antes de terminar la anterior, sale mal y gasta energía sin dar nada. En las de pesas eliges el **peso con Q/E** (se ve en un letrero junto al aparato) y el peso máximo depende de tu Fuerza: si pones más, sale una animación de esfuerzo fallido. En la cuerda para saltar das clic al ritmo de la cuerda; si fallas, te tropiezas y pierdes la racha; Q/E cambia la velocidad de la cuerda.
4. **Ritmo izquierda/derecha** (pera): golpes alternados siguiendo el ritmo del aparato; mantener la racha da más. El saco doble y la cuerda de esquive usan los controles del **modo pelea** (combo y esquive), sin subirse con F (decisión del dueño, 2026-11-28).

En todas: te subes con **F**, **Espacio** te baja, cámara normal en tercera persona, sin barras ni pantallas arriba, la misma barra de energía, y el servidor controla el ritmo, lo que se gana, el máximo por minuto y el tope del rango.

### Detalle de las estaciones ya hechas
| Estación | Cómo se juega | Da |
|---|---|---|
| Caminadora | Te subes (tecla **F**) y **mantienes W para correr** (en celular, el joystick hacia adelante), con la cámara normal. **Tú eliges la velocidad de la cinta: Q baja y E sube** (en celular, botones − y +), en niveles del 1 al 10. La velocidad solo se ve en el letrero de la consola, como en un gym real. A más nivel, más Stamina por segundo y más gasto de energía. Lo más rápido que puedes correr depende de tu Stamina: si pones la cinta más rápida de lo que aguantas (o sueltas W), te arrastra hacia atrás y al llegar al borde te caes con un tropiezo y termina la sesión. | Stamina |
| Saco pesado | **Clic izquierdo para golpear en combo automático** (jab → jab → gancho → uppercut), los mismos golpes del combate, con sonido, temblor y reacción del saco. Cada golpe que conecta da stats y gasta energía. Mientras más Velocidad, más rápido salen los golpes. | Fuerza y Velocidad |
| Press de banca | Te acuestas en el banco (F). Clic = una repetición subiendo la barra. Q/E eligen el peso (1-10, letrero junto al banco). Tu peso máximo depende de tu Fuerza; si pones más, esfuerzo fallido. Clic antes de terminar = repetición mala. | Fuerza |
| Mancuernas | De pie con una mancuerna en cada mano (F). Clic = un curl con las dos. Mismo sistema de peso y ritmo que la banca. | Fuerza |
| Cuerda para saltar | De pie con la cuerda (F). La cuerda gira sola; clic justo cuando pasa por los pies = salto. Si saltas a destiempo o no saltas, te tropiezas y pierdes la racha. Q/E cambian la velocidad de la cuerda (más rápida, más ganancia). La racha da un extra. | Stamina y Velocidad |
| Pera de velocidad (Amateur) | Te subes (F). La pera rebota sola a un ritmo. **Clic izquierdo = mano izquierda, clic derecho = mano derecha** (solo en esta estación); pega en cada rebote alternando manos. Alternar al ritmo mantiene una racha que da más; misma mano o fuera de ritmo corta la racha. Q/E = ritmo. En celular: GOLPE = izquierda, DER = derecha. | Velocidad y Defensa |
| Sentadilla (Amateur) | Repetición con ritmo: barra en los hombros, bajas y subes. Q/E = peso; máximo según Fuerza. | Fuerza y Stamina |
| Dominadas (Amateur) | Repetición con ritmo: colgado de la barra, subes la barbilla. Q/E = lastre; máximo según Fuerza. | Fuerza y Defensa |
| Bicicleta (Amateur) | Igual que la caminadora: F para subirte, **mantén W para pedalear**, Q/E = resistencia (1-10, letrero con tu máximo). La resistencia máxima depende de tu Stamina; con más, pedaleas lento, gastas más y no ganas. | Stamina |
| Peso muerto (Semi-pro) | Repetición con ritmo: de la barra en el piso a de pie, espalda recta. Q/E = peso; máximo según Fuerza. | Fuerza |
| Abdominales (Semi-pro) | Repetición con ritmo: encogimiento acostado en la colchoneta. Q/E = peso (disco en el pecho); **máximo según Defensa**. | Defensa |
| Llanta con mazo (Semi-pro) | Repetición con ritmo: **cada clic es un mazazo** a la llanta (la llanta salta y suena). Q/E = intensidad; máximo según Fuerza. | Fuerza y Stamina |
| Saco doble (Semi-pro) | Sin F, en modo pelea: lo golpeas con el combo y **regresa rápido hacia ti**. Si esquivas con Espacio justo cuando regresa, ganas Defensa extra y sube la racha; si te pega, pierdes la racha. Mientras está fuera, los golpes no cuentan. | Velocidad (golpes) y Defensa (esquives) |
| Cuerda de esquive (Semi-pro) | Sin F, en modo pelea: una cuerda a la altura de la cabeza. Avanzas a lo largo de ella pasándola de un lado al otro **por debajo con un esquive (A/D + Espacio)**. Cada pasada buena da Defensa y racha (hay que ir avanzando); cruzarla sin esquivar = te pega y pierdes la racha. | Defensa |

- El saco y la pera usan el **mismo sistema de golpes que el combate** (mismas animaciones y la misma velocidad según tus stats). Así entrenar también es practicar para pelear, y el código se reutiliza en el ring.
- Todo se puede jugar con teclado y mouse, y con botones en celular.
- El servidor controla todo: cuántos golpes o repeticiones caben por segundo según tu Velocidad, la distancia al aparato, la energía y el máximo que se puede ganar por minuto. El cliente nunca manda "gané X".
- Al subir de rango se desbloquea equipo mejor que da más por golpe o repetición (gym de barrio → gym amateur → gym profesional).

## 7. Combate

### Controles (decisión del dueño, 2026-11-28; actualizados el 2026-11-30 al estilo UBG / Boxing Beta)
Solo en la **zona de box** (ver sección 6 «Edificio y zonas»). En el resto del gym se camina y se salta normal.

| Acción | PC | Celular |
|---|---|---|
| Combo | Clic izquierdo | GOLPE |
| Golpe pesado | Clic derecho | PESADO |
| Guardia | **F** mantenida | BLOQUEO mantenido |
| Finta | **F** durante la preparación de un golpe | BLOQUEO durante la preparación |
| Esquivar | Espacio + dirección (A izquierda, D derecha, S atrás, W agachada) | ESQUIVA |

En la zona de box, los avisos de la pera y del ring usan la tecla **E**: la F queda solo para la guardia. Fuera de la zona de box, la F sigue siendo la de subirse a los aparatos.

- **Clic izquierdo = combo automático:** jab (izquierda) → recto (derecha) → gancho (izquierda) → uppercut (derecha), con animaciones de Mixamo. Si tardas más de 0.8 s entre clics, vuelve al jab. El uppercut deja un momento expuesto.
- **Clic derecho = golpe pesado:** fuera del combo; es el gancho de derecha con una preparación larga que se ve venir.
  - Más daño (13 contra 5 del jab) y rompe mucho más la guardia: le quita 45 de 100.
  - Gasta 14 de energía y tiene 1.1 s de espera.
  - Te deja expuesto 0.35 s (sin golpear ni esquivar).
  - El siguiente clic izquierdo empieza en jab.
- **F mantenida = guardia:** igual que antes, solo cambió de tecla.
  - Mientras te cubres **no puedes golpear** y la energía se recupera más lento.
  - Barra de guardia que baja con cada golpe bloqueado; un golpe bloqueado hace un poco de daño (chip).
  - En cero la guardia se rompe: tambaleo ~1.5 s y sin poder cubrirte ~3 s.
  - Si esquivas manteniendo la F, al terminar el esquive vuelves solo a la guardia.
- **Finta = pulsar F mientras un golpe se prepara:**
  - Solo hasta el 70 % del camino al impacto.
  - El golpe se cancela (no pega ni gasta su energía), quedas en guardia y gastas 3 de energía.
  - Más de 3 fintas en 4 s cuestan el doble.
  - El combo no avanza.
  - Sirve para engañar al rival: el NPC reacciona al ver empezar tu golpe.
- **Espacio = esquivar** en la dirección en la que te mueves (A/D son pasos laterales de boxeo). Gasta energía y tiene una espera corta. En la zona de box no hay salto.
- **Ventana de contragolpe:** si esquivas un golpe que te iba a pegar, durante **0.8 s** tus guantes brillan. Tu primer golpe que conecte en ese tiempo:
  - Hace ×1.6 de daño (×1.5 a la guardia si se cubre).
  - Saca «¡CONTRAGOLPE!» y el rival hace la reacción fuerte.
  - Vale en el ring, en el saco doble y en el futuro PvP.
- **Sin aire (ruptura de stamina):** si la energía llega a 0 quedas **aturdido 2.5 s**:
  - Tambaleo y casi sin moverte.
  - Sin golpear, esquivar ni cubrirte.
  - Tu guardia se vacía y recibes ×1.3 de daño.
  - Sale «¡SIN AIRE!» y tu pantalla se nubla.
  - Al despertar tienes al menos 25 % de energía y durante 4 s no te puede volver a pasar.
  - El NPC lo aprovecha y también se queda sin aire.
  - Mientras no haya animación de mareo se usa el tambaleo hecho a mano.
- El servidor controla todo; los valores están en `Config/Combat.lua` (`Heavy`, `Feint`, `Counter`, `Stun`, `Guard`).

### Golpes
- **Jab** (izquierda): rápido, poco daño, gasta poca energía.
- **Recto** (derecha): un poco más de daño, gira la cadera.
- **Gancho** (izquierda): daño medio, un poco más lento.
- **Uppercut** (derecha, cierre del combo): mucho daño, lento y gasta más energía; si fallas quedas expuesto.
- **Pesado** (clic derecho): el más lento y el que más rompe la guardia; se puede fintar.
- **Esquive a tiempo:** no te pega y abre la ventana de contragolpe. Aquí está la habilidad.

### Que los golpes se sientan bien
Además de la animación, cada golpe que conecta lleva: sonido de impacto, pequeño temblor de cámara, pausa de impacto muy corta (unas centésimas), partículas o destello, y reacción del objetivo (el saco se balancea, el rival se echa atrás). Esto es lo que más hace que un golpe se sienta potente.

### Barras durante la pelea
- **Vida:** si llega a cero, KO.
- **Stamina:** cada golpe gasta. Con poca pegas más lento y más débil; en cero quedas sin aire (aturdido). Se recupera si no atacas (también, más lento, mientras te cubres).
- **Guardia:** baja con cada golpe bloqueado; en cero se rompe (ver controles).

### Rondas
- 3 rounds de 60 segundos (provisional).
- Gana por KO, o al final por quien hizo más daño.
- Al terminar, los dos quedan con vida completa de nuevo; perder no quita stats.

### Reglas técnicas
- El servidor valida cada golpe: distancia, tiempo entre golpes, stamina y si el otro estaba bloqueando o esquivando.
- Pocos movimientos al principio a propósito: el combate entre jugadores con lag es lo más difícil de hacer bien en Roblox.

### Implementación (Fase 4, 2026-11-29)
- **Ring:** en la zona de box (`Config/Gym.lua → Ring`). Se sube por los escalones de la esquina roja y ahí se elige «Pelear contra NPC».
- **Rival:** el NPC usa el mismo combate que el jugador (combo, esquive, guardia con ruptura, energía) y sus stats salen de un nivel en `Config/Fight.lua`.
- **Pelea:** 3 rounds de 60 s con campana y descanso en las esquinas. Gana el KO (vida a 0, caída y conteo) o la decisión por daño hecho. Después regresas a tu esquina con la vida llena. Valores en `Config/Fight.lua`.
- **Daño:** según Fuerza; recibes menos con Defensa. Esquive a tiempo = ventana de contragolpe (×1.6, ver controles).

## 8. Rangos

| Rango | Cómo se sube |
|---|---|
| Novato | Rango inicial |
| Amateur | Puntos de rango ganando peleas |
| Semi-pro | Puntos de rango |
| Profesional | Puntos de rango |
| Campeón nacional | Puntos de rango |
| Campeón mundial | Puntos de rango |

- Ganar da puntos de rango; perder quita unos pocos (nunca te baja del rango por debajo de cierto punto, para que no frustre).
- Cada rango tiene un tope de stats (Novato 100, Amateur 250, Semi-pro 500).
- **El rango también sube el peso, la intensidad o la resistencia máxima de los aparatos** (ajuste del dueño, 2026-11-28). No hay estaciones bloqueadas por rango.
  - Nivel máximo por rango: Novato 6, Amateur 8, Semi-pro 10. Aplica al peso de los aparatos de fuerza, a la intensidad de la llanta y a la resistencia de la bicicleta.
  - Valores en `Config/Training.lua → RankMaxLevel`.
  - Además sigue el límite por stat de cada aparato; vale lo menor de los dos.
  - Ejemplo: en Novato la banca llega como mucho al peso 6 aunque tengas mucha Fuerza; en Semi-pro, hasta el 10.
- En la v1 solo se construyen los primeros 3 rangos (Novato, Amateur, Semi-pro). Los demás se agregan después con el mismo sistema.

## 9. NPC y PvP
- **Durante el desarrollo:** se pelea contra boxeadores NPC en el ring, para que la persona dueña pueda practicar y probar solo. Cada rango tiene un rival NPC con estilo propio (uno pega duro, otro es muy rápido, otro se defiende mucho).
- **Antes de publicar:** los NPC dejan de dar puntos de rango. El rango solo se sube peleando contra jugadores reales.
- **Modo práctica (se queda al publicar):** en el juego publicado hay un ring de práctica contra un NPC que **no da puntos de rango**. Sirve para aprender a pelear y para que nadie se quede sin hacer nada en un servidor con poca gente.
- Por eso el código de pelea debe ser el mismo para NPC y jugador: el NPC solo "aprieta los botones" igual que un jugador, así al quitarlo no hay que rehacer nada.
- **PvP:** un jugador reta a otro en el ring (o entra a una fila del ring) y pelean 1 contra 1. Los puntos de rango solo cuentan si los dos son de rangos parecidos, para que nadie suba molestando a novatos.

## 9b. Personaje propio que evoluciona
- **Decisión 2026-11-28:** primero funcional. Fase 2 usa V2 con picos como personaje PROVISIONAL; guantes sujetos a manos, físico visible y KeyframeSequence. El modelo definitivo (encargado o generado en 3D), ropa/calzado y acabado pasan a Fase 7. No buscar más artículos en esta fase.
- No se usan los avatares de Roblox. Todos juegan con un **boxeador del juego** (shorts, vendas o guantes, tenis).
- Al entrar por primera vez, el jugador elige lo básico para no verse igual a todos: tono de piel, cabello, cara y color de shorts.
- **El cuerpo crece con lo que entrenas:** más ancho de hombros y brazos con Fuerza, más definido con el total de stats. Se hace por niveles de físico (por ejemplo flaco → atlético → marcado → musculoso → bestia) ligados a los stats, para que el cambio se note.
- **Aspecto:** ver estilo objetivo en la sección 10. El boxeador se arma con HumanoidDescription y artículos del catálogo de Roblox (cuerpo, cabello, cara, ropa), no con piezas de bloque sueltas.
- **Físico por niveles:** el mismo cuerpo estilo Roblox crece con escala (hombros, brazos y torso más anchos) y, si hay piezas del mismo estilo, con brazos y torso más musculosos por nivel. Debe sentirse el mismo personaje creciendo.
- Los demás jugadores ven tu físico: es la forma de presumir cuánto has entrenado.

### Animaciones
- Golpes (jab, gancho, uppercut), guardia, esquive, correr en la caminadora, levantar pesas, golpes rápidos en la pera, cansado y KO.
- **Plan (cambio del 2026-11-28):** las animaciones moviendo articulaciones con código se ven genéricas, así que se reemplazan ya por animaciones de verdad (KeyframeSequence) con varios cuadros, anticipación, giro de cadera y hombro, peso y regreso a la guardia. La IA las arma en Studio y se prueban ahí mismo. Para usarlas en el juego publicado **la persona dueña tiene que subirlas** con su cuenta (Roblox solo deja usar animaciones del dueño del juego); es un paso corto por animación.
- Opción extra: grabarse a sí mismo haciendo los movimientos y usar la función de animación desde video del editor de animación de Studio, si está disponible, y que la IA la limpie.

## 10. Estilo visual
- **Estilo objetivo (2026-11-28): Roblox con toque anime.** Referencia: `docs/referencias/estilo-objetivo.png`. Cuerpo de Roblox clásico pero suavizado (orillas redondeadas, proporciones chaparritas y robustas, manos y guantes grandes), cara de caricatura expresiva, peinado anime en picos, camiseta sin mangas, shorts de box, guantes de verdad y tenis altos de bota. Colores vivos. No es realista ni de malla con anatomía detallada.
- Gráficos, interfaz e imágenes con **ForgeGUI**.
- Regla aprobada: si ForgeGUI no da modelos 3D o se acaban los créditos, los modelos del gym (saco, caminadora, pesas, ring) se hacen con bloques o se toman gratis del Creator Store (sin scripts), y ForgeGUI se usa para interfaz, íconos y texturas.
- La interfaz va hasta el final (Fase 7): primero que todo funcione con una interfaz simple, luego se pone bonito. Todo el estilo sale de un solo módulo de tema, para cambiar el look en un solo lugar.

## 11. Alcance de la v1
Entra:
- Boxeador propio con elección básica de apariencia y cuerpo que crece con los stats.
- Un gym jugable con las 4 estaciones, energía y animaciones.
- Los 4 stats guardados.
- Ring con combate (5 movimientos, vida, stamina, rounds).
- 3 rangos con tope de stats.
- Peleas contra NPC para probar; PvP 1 contra 1 en el ring.
- Al publicar: rango solo por PvP y un ring de práctica contra NPC sin puntos.

No entra en la v1 (ideas para después, aquí para no perderlas):
- Modo torneo (eliminatoria de 4 u 8 jugadores cada cierto tiempo).
- Rangos Profesional, Campeón nacional y Campeón mundial.
- Cinturones de campeón y cosméticos (guantes, shorts, entradas al ring).
- Monedas del juego y tienda.
- Monetización con Robux (solo cosméticos, nada que dé ventaja en la pelea).
- Recompensa diaria, misiones, ranking.
- Más movimientos (combinaciones, golpe al cuerpo).

## 12. Monetización
No entra en la v1. Cuando entre, la idea es solo cosmética para el boxeador (guantes, shorts, cabello, tatuajes, entradas, efectos) y quizá un boost temporal de entrenamiento. Nada que haga ganar peleas por pagar.

## 13. Preguntas abiertas
- Número máximo de jugadores por servidor (provisional: 12).
- Nombre definitivo del juego.
