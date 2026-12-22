# Diseño del juego: Jab Legends

> Nombre del juego desde 2026-12-21: **Jab Legends** (logo «JAB LEGENDS»). El gimnasio sigue siendo el «Club de campeones».

> Documento vivo. Lo que no esté claro se marca como **(pendiente)** en lugar de inventarlo. Los números reales viven en `src/ReplicatedStorage/Config/`; aquí solo se explica el porqué.

## 1. Idea en una frase
Un juego de boxeo estilo caricatura donde entrenas de verdad en el club (costal, pera, cuerda y esquives) mientras tu boxeador se pone más grande, para subir tus stats y luego peleas en el ring contra otros jugadores para subir de rango, de Novato a Campeón mundial.

## 2. Jugador y por qué vuelve
- **Quién lo juega:** jugadores de Roblox a los que les gustan los simuladores de gym y los juegos de pelea. Tiene que funcionar en PC y en celular.
- **Por qué vuelve:** siempre hay un rango siguiente, sus stats se guardan, y cada pelea ganada se siente como avance. Entrenar es rápido y divertido, no solo dar clics.

## 3. Mecánica central
Combina dos tipos de juego:
- **Entrenamiento de boxeo:** entrenar sube tus stats.
- **Juego de pelea:** en el ring gana el que pega y esquiva mejor.

**Regla de oro:** los stats pesan mucho, pero entre dos jugadores de nivel parecido gana el que tiene mejor timing. Un jugador con muchos menos stats casi nunca le gana a uno mucho más fuerte; uno con stats parecidos sí puede ganar jugando mejor.

## 4. Bucle de juego
1. Entrenas en el gym con minijuegos y subes tus stats.
2. Llegas al tope de stats de tu rango (no puedes seguir subiendo hasta ascender).
3. Peleas en el ring para ganar puntos de rango.
4. Al ascender, se desbloquea un tope más alto y más dificultad de entrenamiento.
5. Vuelves al gym, ahora con más fuerza. Y así.

El tope por rango obliga a pelear: no se puede llegar a Campeón solo entrenando sin salir del gym.

## 5. Stats

| Stat | Para qué sirve en la pelea | Dónde se entrena |
|---|---|---|
| Fuerza | Cuánto daño hace cada golpe | Costal pesado |
| Velocidad | Qué tan rápido sale cada golpe y cuánto tarda en recuperarse | Pera |
| Stamina | Cuántos golpes puedes tirar antes de cansarte, y qué tan rápido te recuperas | Cuerda para saltar |
| Defensa | Cuánto daño aguantas y qué tan amplio es el momento para esquivar | Esquives y saco doble |

Todos empiezan en el mismo valor y se guardan entre sesiones.

## 6. Club de boxeo (alcance aprobado 2026-12-08)
El personaje entrena físicamente con equipo de boxeo, sin pesas, cardio de máquinas ni paneles de minijuego. Mapa generado desde el repo: 100 × 120 studs, entrada/descanso al sur y sala de boxeo con ring. Respaldo del gym anterior: etiqueta git `antes-solo-boxeo` (49d7d61).

| Equipo | Puestos | Control | Único stat |
|---|---:|---|---|
| Costal pesado | 3 | Combo que conecta | Fuerza |
| Pera | 3 | E para entrar; clic izq./der. alternados al ritmo | Velocidad |
| Cuerda para saltar | 3 | E para entrar; clic al pasar por los pies | Stamina |
| Saco doble | 2 | Golpear y esquivar el regreso | Defensa |
| Cuerda de esquive | 2 | Cruzar con A/D + Espacio avanzando por la cuerda | Defensa |

Todos se usan desde Novato. Cuerda/pera permiten Q/E para nivel y Espacio para salir; mientras se ocupan, sus controles tienen prioridad y el servidor rechaza guardia, golpes de combate y esquives. El golpe al saco doble solo inicia el regreso: no otorga un segundo stat.
Se retiran banca, mancuernas, sentadilla, dominadas, peso muerto, llanta, abdominales, caminadoras y bicicletas, sus zonas, prompts y UI exclusivos. Se conservan dos bancas de descanso y agua; no son press de banca.

**Rings y tablas (2026-12-08):** hay 3 rings. El 1 está en el gimnasio; el 2 y el 3, en una arena nueva al norte (el mapa crece a 100 × 180 studs) con gradas para ver las peleas. Cada ring tiene su pelea, un letrero LIBRE / OCUPADO y una fila; al liberarse, el primero de la fila lo tiene apartado 20 s. Sobre cada jugador se ven su nombre y su rango. La tabla de Roblox muestra Rango y Victorias, y en la pared hay un tablero con el top 10 global de victorias.

### Movimiento y energía
Entrada/descanso: velocidad 16. Boxeo: 10; con F mantenida: 6. Se conservan las excepciones existentes por cansancio/aturdimiento y la transición con histéresis en el arco. Los controles de ring, daño y animaciones de combate no cambian.
La energía se gasta y recupera en el servidor. Cansado reduce el premio a 35%; los fallos no dan premio. La ocupación se libera al salir, morir o desconectarse.

### Balance inicial
Valores en Config/Training.lua. Objetivo orientativo: unos 20–22 segundos por punto con buen ritmo, energía disponible y pausas normales.
- Costal: jab .03, recto .035, gancho .04, uppercut .045, pesado .08 de Fuerza; siete combos completos dan 1.05. Aproximadamente 0.34–0.37 min/punto con pausas de 1 s entre combos; hacer solo jabs separados tarda más.
- Cuerda/pera: .05 puntos por segundo de ritmo validado, +10% por nivel adicional. El premio por acierto multiplica por el periodo para que una frecuencia mayor no duplique la ganancia.
- Saco doble: .1 Defensa por regreso esquivado; 10 aciertos, aproximadamente .33 min a un ciclo cada 2 s.
- Cuerda de esquive: .075 Defensa por cruce válido con avance; 14 cruces, aproximadamente .35 min a uno cada 1.5 s.
- Límite de 4 puntos por stat/minuto. Los dos ejercicios de Defensa comparten presupuesto, incluso alternándolos. Racha visual, sin premio multiplicativo.
- Primer punto de cuerda/pera, nivel 1: .36/.36 min; nivel 2: .34/.32; nivel 3: .30/.30 (incluye preparación y redondeo de aciertos). Son cálculos de Config, no tiempos garantizados: fallos, desplazamiento, fatiga y latencia alargan la práctica.
Se conserva PlayerDataService, el DataStore, su versión y todos los datos existentes. No hay migración ni reinicio de stats, rango, puntos o apariencia.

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
  - Mientras te cubres **no puedes golpear**, pero la energía se recupera más rápido (150 %); sin guardia, lento (40 %).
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
- **Ventana de contragolpe:** en el ring, solo si haces un esquive perfecto en los últimos 0.12 s del aviso de un golpe que te iba a pegar, durante **0.8 s** tus guantes brillan. Tu primer golpe que conecte en ese tiempo:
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

### Lectura del combate (2026-12-08)
NPC: aviso amarillo de .40 s antes de ligeros; rojo de .75 s antes de pesado, con sonido y preparación alargada. Guardia arriba/abajo siempre visible. Ráfagas de1–3 golpes y pausas de1.2–1.8s contadas desde fin del ataque; sin fintas automáticas mientras se ajusta esta lectura.
Perfecto en últimos .12s: destello, sonido distinto, ralentización visual .15s, contragolpe .8s y rival abierto1s. Fallar abre .65s; ruptura1.5s; sin aire2.5s. Aperturas simétricas con guardia baja y señal naranja, daño×1.3; contragolpe×1.6 sin apilar. El NPC aprovecha aperturas del jugador. Reglas y tiempos en Config/Combat.lua; [detalle y prueba](PRUEBA_LECTURA_COMBATE.md). No cambia tiempo del servidor.
### Ayudas por modo y aturdimiento (2026-12-08)
Config/Combat.Modes limita avisos, brillo, carteles y apertura visual a práctica NPC. PvP los oculta y conserva animación/reglas; el perfecto lleva destello tenue .15s y no cámara lenta. NPC conserva destello .30s y ralentización .15s. CombatMode lo publica el servidor; modo desconocido usa perfil sin ayudas.
HitStun: limpio ligero .3s, Pesado .5s, contragolpe .6s sin atacar, pero sin bloquear F/esquive por este motivo. Golpe bloqueado: sin espera añadida, responder al soltar F. El tercer limpio seguido libera y da .8s sin aturdimiento (sí recibe daño); bloquear o pasar más de1.5s sin otro limpio reinicia cadena. Jugador/NPC comparten reglas; sin aire, ruptura y apertura conservan sus restricciones independientes.
### Golpes
- **Jab** (izquierda): rápido, poco daño, gasta poca energía.
- **Recto** (derecha): un poco más de daño, gira la cadera.
- **Gancho** (izquierda): daño medio, un poco más lento.
- **Uppercut** (derecha, cierre del combo): mucho daño, lento y gasta más energía; si fallas quedas expuesto.
- **Pesado** (clic derecho): el más lento y el que más rompe la guardia; se puede fintar.
- **Esquive perfecto:** la ventana final de 0.12 s da contragolpe; el esquive normal puede evitar daño pero no da ese premio.

### Que los golpes se sientan bien
Además de la animación, cada golpe que conecta lleva: sonido de impacto, pequeño temblor de cámara, pausa de impacto muy corta (unas centésimas), partículas o destello, y reacción del objetivo (el saco se balancea, el rival se echa atrás). Esto es lo que más hace que un golpe se sienta potente.

### Barras durante la pelea
- **Vida:** si llega a cero, KO.
- **Stamina:** cada golpe gasta. Con poca pegas más lento y más débil; en cero quedas sin aire (aturdido). Se recupera si no atacas ni esquivas: rápido cubierto (F) y lento sin guardia.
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
- Cada rango tiene un tope de stats (Novato 100, Amateur 250, Semi-pro 500, Profesional 1,000, Campeón nacional 2,000, Campeón mundial 4,000).
- Todas las estaciones están disponibles desde Novato. Cuerda y pera tienen niveles 1–5; el límite efectivo es el menor entre su máximo y RankMaxLevel (6/8/10/12/14/16). No quedan pesos ni resistencia de bicicletas.
- Desde 2026-12-21 los 6 rangos están en la configuración (Carlos pidió al menos 5). Todavía falta la lógica que sube de rango al juntar puntos.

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
- Golpes (jab, gancho, uppercut), guardia, esquive, saltar cuerda, golpes rápidos en la pera, cansado y KO.
- **Plan (cambio del 2026-11-28):** las animaciones moviendo articulaciones con código se ven genéricas, así que se reemplazan ya por animaciones de verdad (KeyframeSequence) con varios cuadros, anticipación, giro de cadera y hombro, peso y regreso a la guardia. La IA las arma en Studio y se prueban ahí mismo. Para usarlas en el juego publicado **la persona dueña tiene que subirlas** con su cuenta (Roblox solo deja usar animaciones del dueño del juego); es un paso corto por animación.
- Opción extra: grabarse a sí mismo haciendo los movimientos y usar la función de animación desde video del editor de animación de Studio, si está disponible, y que la IA la limpie.

## 10. Estilo visual
- **Estilo objetivo (2026-11-28): Roblox con toque anime.** Referencia: `docs/referencias/estilo-objetivo.png`. Cuerpo de Roblox clásico pero suavizado (orillas redondeadas, proporciones chaparritas y robustas, manos y guantes grandes), cara de caricatura expresiva, peinado anime en picos, camiseta sin mangas, shorts de box, guantes de verdad y tenis altos de bota. Colores vivos. No es realista ni de malla con anatomía detallada.
- Gráficos, interfaz e imágenes con **ForgeGUI**.
- Regla aprobada: si ForgeGUI no da modelos 3D o se acaban los créditos, los modelos del club (costal, pera, cuerdas, ring) se hacen con bloques o se toman gratis del Creator Store (sin scripts), y ForgeGUI se usa para interfaz, íconos y texturas.
- La interfaz va hasta el final (Fase 7): primero que todo funcione con una interfaz simple, luego se pone bonito. Todo el estilo sale de un solo módulo de tema, para cambiar el look en un solo lugar.

## 11. Alcance de la v1
Entra:
- Boxeador propio con elección básica de apariencia y cuerpo que crece con los stats.
- Un gym jugable con las 4 estaciones, energía y animaciones.
- Los 4 stats guardados.
- Ring con combate (5 movimientos, vida, stamina, rounds).
- 6 rangos con tope de stats.
- Peleas contra NPC para probar; PvP 1 contra 1 en el ring.
- Al publicar: rango solo por PvP y un ring de práctica contra NPC sin puntos.

No entra en la v1 (ideas para después, aquí para no perderlas):
- Modo torneo (eliminatoria de 4 u 8 jugadores cada cierto tiempo).
- Cinturones de campeón y cosméticos (guantes, shorts, entradas al ring).
- Monedas del juego y tienda.
- Monetización con Robux (solo cosméticos, nada que dé ventaja en la pelea).
- Recompensa diaria, misiones, ranking.
- Más movimientos (combinaciones, golpe al cuerpo).

## 12. Monetización
No entra en la v1. Cuando entre, la idea es solo cosmética para el boxeador (guantes, shorts, cabello, tatuajes, entradas, efectos) y quizá un boost temporal de entrenamiento. Nada que haga ganar peleas por pagar.

**Apuestas con Robux: descartadas (2026-12-08).** Las reglas de Roblox no permiten apostar Robux ni nada que se compre con Robux en resultados al azar o de peleas entre jugadores. No habrá apuestas de ningún tipo con dinero real.

## 13. Preguntas abiertas
- Número máximo de jugadores por servidor (provisional: 12).
- Nombre definitivo del juego.


### Revisión aprobada 2026-12-13: gym aparte
El gym es un edificio separado, a 1600 studs del principal. Distribución 2: Fuerza fondo izquierdo, Velocidad fondo derecho, Stamina frente izquierdo, Defensa frente derecho; pasillo central y cruce amplios. Planta 140 × 127.5 studs (+25 % por eje respecto a maqueta). El principal conserva lobby y ocho rings, sin antiguas islas.
Botón GYM y portal en lobby; dentro, destinos Lobby, Rings y cada stat. Fundido .22 s por tramo; el servidor rechaza viaje durante pelea, entrenamiento o acción reciente. Pasillo 19, islas 17; ring mantiene velocidades de pelea. No se migran ni reinician datos.
