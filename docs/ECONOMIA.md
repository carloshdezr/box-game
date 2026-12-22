# Economía: monedas, cajas y cosméticos

## Stats por pelear · 2026-12-18 · [claude]
Al terminar cada pelea, en sparring contra Beto o en PvP, el servidor da stats según lo que hiciste. Código en `Services/FightRewards.lua`; números en `Config/Fight.lua` → `StatRewards`.

**Qué da cada cosa** (antes de multiplicar; máximo 3 por stat en una pelea):

| Lo que hiciste | Stat | Por cada uno |
|---|---|---|
| Golpe limpio conectado | Fuerza | 0.08 |
| Esquive | Velocidad | 0.25 |
| Golpe bloqueado | Defensa | 0.15 |
| Minuto peleando (solo rounds) | Stamina | 0.8 |
| Round aguantado | Stamina | 0.4 |

**Multiplicadores:**
- Resultado: ganar ×1.25, empate ×0.9, perder ×0.6. Si el rival se va, ganas por abandono y recibes los stats, pero sin monedas, XP ni victoria.
- Modo: PvP ×1 y sparring ×0.45.
- **Primeras 3 peleas del día contra Beto (2026-12-19):** dan un total fijo de **3 a 5 puntos** (`StatRewards.SparringFirst`). El total sale de lo que hiciste × resultado × 0.45 y se ajusta a ese rango: ganar da al menos 3, perder al menos 2 (×0.67), y nunca más de 5. Se reparte entre los 4 stats según lo que hiciste (golpes → Fuerza, esquives → Velocidad, minutos y rounds → Stamina, bloqueos → Defensa), redondeando por el mayor residuo.
- Desde la 4.ª pelea contra Beto del día vuelve el cálculo normal y cada pelea vale ×0.8 de la anterior (la 4.ª ×1, la 5.ª ×0.8, la 6.ª ×0.64…), hasta el tope de 12 del día. Con 3 peleas buenas ya llevas 9–15, así que la 4.ª suele llenar el día.

**Topes:**
- Por día (UTC): 12 puntos contra Beto y 60 en PvP. El de PvP evita que dos cuentas se regalen stats.
- Nunca pasa del tope del rango (Novato 100, Amateur 250 y Semi-pro 500), igual que el gym.
- Peleas de menos de 25 s no dan nada.
- Una pelea terminada siempre da al menos 1 punto mientras quede espacio en el día y en el rango.
- Los decimales se acumulan para la siguiente pelea de la misma sesión.

**Ejemplos** (puntos totales):

| Pelea | Puntos |
|---|---|
| PvP de 3 rounds, ganada (40 golpes, 8 esquives, 10 bloqueos) | ≈ 12 |
| La misma pelea, perdida | ≈ 4–5 |
| Contra Beto, ganada, 1.ª del día | ≈ 5 |
| Contra Beto, ganada, 4.ª del día | ≈ 3 |
| KO rápido a Beto (≈ 1 min) | 1–2 |

**Por qué el gym sigue siendo lo principal:**
- El gym da hasta 4 puntos por minuto en un stat (`Training.MaxPerMinute`), unos 12 en 3 minutos.
- Una pelea de PvP de 3 minutos da unos 12 repartidos en 4 stats.
- Contra Beto, como mucho 12 al día.

Pelear complementa el entrenamiento y premia jugar bien, pero no lo reemplaza.

**Monedas y XP:**
- Cada punto de stat ganado peleando da lo mismo que en el gym: 6 monedas (`Cosmetics.TrainingPerPoint`, con el multiplicador de monedas) y 4 XP del pase (`PuntoEntreno`, solo si la pelea dio XP).
- Se suman a las monedas y XP normales de la pelea, y la pantalla de resultado muestra el total.

**Dato guardado nuevo:** el campo opcional `Peleas = { Dia, Sparring, PvP, N }` lleva los puntos ganados hoy en cada modo y cuántas peleas contra Beto llevas. Se reinicia solo al cambiar el día. Los datos que ya existen no cambian.

## Monetización · 2026-12-18 · [claude]
**Regla:** todo lo que se vende con Robux es **cosmético o de comodidad**. Nada cambia daño, defensa, velocidad, energía ni el tope de stats de cada rango. Precios e IDs en `src/ReplicatedStorage/Config/Monetizacion.lua`.

Los IDs van **vacíos (0)**. Mientras estén así:
- la tienda muestra «PRÓXIMAMENTE»;
- el servidor no vende nada.

El dueño los crea al publicar (ver `docs/PUBLICAR.md`).

### Compras hormiga (Developer Products, se pueden repetir)
| Producto | R$ | Qué da |
|---|---|---|
| x2 Monedas | 25 | 15 min de monedas dobles. Otra compra suma 15 min más. |
| x2 Entrenamiento | 29 | 15 min: cada golpe de entrenamiento sube el doble, y también el tope por minuto. El tope del rango no cambia. |
| Porra · Aplausos | 5 | Ovación del público sobre el ring con pelea más cercano. |
| Porra · Confeti | 10 | Confeti de colores y ovación. |
| Porra · Lluvia de oro | 15 | Confeti dorado, 3 fuegos y ovación. |
| Festejo «Patada giratoria» (Épico) | 25 | Ese festejo, sin azar. |
| Festejo «Mortal atrás» (Legendario) | 39 | Ese festejo, sin azar. |
| Festejo «Breakdance» (Legendario) | 39 | Ese festejo, sin azar. |
| Festejo «Giro de cabeza» (Mítico) | 49 | Ese festejo, sin azar. |
| Título y color | 29 | Desbloquea para siempre elegir uno de 8 títulos fijos y uno de 8 colores para el nombre. |
| Pase premium de temporada | 399 | Camino premium de la temporada actual. |

Reglas de los productos:
- **Boosts:**
  - El temporizador se ve junto a las monedas y se pone rojo en el último minuto.
  - El fin del boost se guarda como hora, así que sigue contando aunque salgas del juego.
  - x2 Monedas no se vende a quien tiene el pase x2 permanente.
- **Monedas dobles (boost o pase):** no se suman entre sí (x2 como máximo). El tope de 900/hora se cuenta sobre las monedas normales, así que con x2 llegan hasta 1 800/hora.
- **Porras:**
  - Solo se venden si hay alguna pelea en curso.
  - Todos los jugadores ven el aviso «¡X mandó CONFETI al Ring 3!».
- **Festejos sueltos:** no se venden si ya lo tienes.
- **Título y color:**
  - Los títulos son texto fijo del juego, así que no hace falta filtrarlos.
  - Se puede cambiar como mucho una vez cada 3 s.

### Pases (Game Passes, para siempre)
| Pase | R$ | Qué da |
|---|---|---|
| VIP | 199 | Título «VIP» dorado, nombre dorado con brillo, entrada a la **Sala VIP** y título y color gratis. |
| x2 Monedas permanente | 249 | Monedas dobles en peleas y entrenamiento, para siempre. |

- **Sala VIP:**
  - Es un cuarto aparte con sillones de cuero, barra, trofeos y vitrina del cinturón.
  - Se entra por un portal dorado en el lobby, junto al del gym.
  - Sin el pase, el portal abre la tienda en PASES.
  - El servidor saca de la sala a quien entre sin el pase. Excepción: los amigos de un VIP que está dentro.
  - **Cofre diario VIP (2026-12-21):** 150 monedas una vez por día UTC. El x2 no lo duplica y no cuenta para el tope por hora. Se guarda el día en Perfil.CofreVIP.
  - **Ring VIP privado:** contra Beto o contra amigos, sin fila. Da los mismos premios que cualquier ring (sin ventaja).
  - **Espejo de prueba:** cualquier guante, aura o festejo por 60 s. No cambia lo equipado ni lo guardado.
  - **Exclusivos del pase:** guantes «Corona VIP» y «Aura dorada VIP» (solo cosméticos). No salen en cajas.

### Pase de temporada
- **Temporada 1 «Furia esmeralda»:** del 18 dic 2026 00:00 UTC al 22 ene 2027 00:00 UTC (5 semanas). Tiene cuenta regresiva y una pantalla propia en TIENDA → TEMPORADA.
- **Niveles:** 30, de 200 XP cada uno (6 000 XP en total).
- **XP:**

  | Cómo se gana | XP |
  |---|---|
  | Pelea terminada (de al menos 25 s) | 20 |
  | Victoria | +15 |
  | Cada punto entero de stat entrenando | 4 |
  | Cada misión diaria | 60–80 |

- **Misiones diarias:**
  - Hay 3 al día, las mismas para todos, y se renuevan a las 00:00 UTC.
  - Salen de: terminar 3 peleas, ganar 2, conectar 50 golpes, subir 3 puntos de stat y esquivar 10 golpes.
  - Quien ya tiene todos sus stats al tope de su rango recibe otra misión en lugar de la de entrenar.
- **Ritmo estimado:** ~13 días jugando a diario (misiones más unas 10 peleas) y unas 3–4 semanas para quien juega 3 días por semana.
- **Camino gratis** (para todos):

  | Nivel | Recompensa |
  |---|---|
  | 2 | 100 monedas |
  | 4 | 150 monedas |
  | 6 | 200 monedas |
  | 8 | Caja básica |
  | 10 | 250 monedas |
  | 12 | 150 monedas |
  | 14 | 200 monedas |
  | 16 | Caja básica |
  | 18 | 250 monedas |
  | 20 | 300 monedas |
  | 22 | 200 monedas |
  | 24 | Caja básica |
  | 25 | Festejo «Shuffle» (Épico) |
  | 26 | 250 monedas |
  | 28 | 300 monedas |
  | 30 | 500 monedas |

  Los niveles 5 y 15 dan Puño arriba y Rayo. Los otros doce niveles sin fila dan 75 monedas cada uno. El contador muestra el nivel en curso desde el 1 y cada recompensa se entrega al completar sus 200 XP.
- **Camino premium** (399 R$): 120 monedas por nivel salvo las siguientes sustituciones. Caja básica en 2, 12, 18 y 26. Músculo, Patada giratoria y Baile hip hop en 4, 16 y 24. Espíritu eléctrico, Sakura, Tormenta y Sol rojo en 6, 14, 22 y 28. Título y color en 8 (300 monedas si ya estaba desbloqueado en el perfil). Se conservan estos exclusivos.

  | Nivel | Exclusivo |
  |---|---|
  | 10 | Entrada «Trueno esmeralda» (Legendaria) |
  | 20 | Aura «Furia esmeralda» (Mítica) |
  | 30 | Guante «Puños de jade» (Mítico) |

  Las entregas anteriores marcadas como cobradas se respetan. La caja premium del pase se sustituye por 600 monedas si no hay permiso para objetos aleatorios pagados.
- **Exclusivos:**
  - Nunca salen en cajas (`Pase = "T1"` en Cosmetics).
  - Son recetas visuales existentes recoloreadas en verde jade, con la misma escala de rareza.
- **Entrega:**
  - Las recompensas se entregan solas al subir de nivel; no hace falta un botón de reclamar.
  - Si compras el premium tarde, recibes de golpe todo lo que ya alcanzaste.
  - Un objeto repetido da las monedas de un repetido.
- **Fin de la temporada:**
  - Ya no se gana XP ni se vende el pase.
  - La siguiente temporada usa otro `Id` y empieza de cero.
  - Los objetos se quedan para siempre.

### Reglas de Roblox
- **Objetos aleatorios pagados:** las monedas ya se pueden comprar con Robux, porque x2 Monedas, el pase x2 y el pase premium dan monedas.
  - En cuanto uno de esos productos tenga ID, la **caja básica también se oculta** donde PolicyService prohíbe los objetos aleatorios pagados (`ArePaidRandomItemsRestricted`). También se oculta si no se puede saber.
  - El servidor la rechaza aunque alguien la pida a mano (`Economy.BasicAllowed`).
  - La caja del camino gratis del pase se da en monedas (600) en esos países.
  - La alternativa sin azar en esos países son los festejos sueltos y los exclusivos del pase.
- **Probabilidades visibles:** se muestran por rareza en cada caja y por objeto en «VER», antes de comprar. Nada vendido cambia las probabilidades, porque no hay boosts de suerte.
- **Cada compra se entrega una sola vez:**
  - Hay un solo `ProcessReceipt` para cajas y productos.
  - Si el recibo ya está en `Recibos`, solo se vuelve a guardar.
  - Si no, se entrega, se anota el recibo y se confirma (`PurchaseGranted`) solo cuando quedó guardado. Si el guardado falla, Roblox reintenta y no se entrega dos veces.
- **Sin intercambio:** no hay tradeo de objetos ni de monedas entre jugadores.
- **Datos guardados:** los campos nuevos `Boosts`, `Perfil` y `Temporada` son opcionales; los registros viejos siguen siendo válidos. Cada valor se revisa con `PlayerDataSchema.ValidField` antes de guardarlo.


## Poses de entrada · 2026-12-13 01:01
Nueva categoría Pose independiente del efecto Entrada, reunida en Entradas/Poses del inventario. Saludo gratis; Retador raro, Estrella épico y Campeón legendario salen en cajas elegibles. Se usan los clips Puño arriba, Músculo, Ovación y Provocación. Sin ventajas, precios directos nuevos ni migración de datos. Las probabilidades por rareza se mantienen; el detalle de cada caja calcula el porcentaje individual incluyendo poses. Premium continúa Próximamente hasta configurar ProductId.


Propuesta del 2026-12-09. Todos los números se ajustan en `src/ReplicatedStorage/Config/Cosmetics.lua`.

**Regla de oro:** guantes, remates, festejos, auras y entradas son **solo cosméticos**. No cambian daño, velocidad, energía ni stats. Nadie puede pagar para pegar más fuerte.

## 1. Monedas por jugar

| Acción | Monedas | Notas |
|---|---|---|
| Terminar una pelea (aunque pierdas) | 40 | Solo si duró al menos 25 s |
| Extra por ganar | +35 | |
| Golpe limpio conectado en el ring | +1 c/u | Máximo 30 por pelea |
| Esquive que evita un golpe en el ring | +2 c/u | Máximo 15 por pelea |
| Entrenar (costal, pera, cuerda, esquives…) | +6 por cada punto entero de stat | El entrenamiento suma en decimales; las monedas llegan al completar cada punto |

- Una pelea normal deja de **~60 monedas (perdiendo)** a **~135 (ganando con muchos golpes)**.
- **Anti-farmeo:**
  - Tope de **900 monedas por hora**, en ventana móvil de 60 minutos y por servidor.
  - Las peleas de menos de 25 s, como un abandono al instante, no dan nada.
  - Golpes y esquives tienen tope por pelea.
- ~~Las monedas no se compran con Robux.~~ Desde el 2026-12-18 sí (boost x2, pase x2, pase premium): ver «Reglas de Roblox» arriba; la caja básica se oculta donde PolicyService prohíbe objetos aleatorios pagados.
- Se guardan en el campo nuevo `Monedas` del registro del jugador. Los registros viejos siguen siendo válidos.

## 2. Cajas

| Caja | Precio | Común | Raro | Épico | Legendario | Mítico |
|---|---|---|---|---|---|---|
| **Caja básica** | 💰 600 monedas | 70 % | 22 % | 6.5 % | 1.3 % | 0.2 % |
| **Caja Campeón** (premium) | R$ 99 (Developer Product) | 0 % | 55 % | 32 % | 10.5 % | 2.5 % |
| **Caja Leyenda** (premium) | R$ 249 (Developer Product) | 0 % | 0 % | 60 % | 32 % | 8 % |

Cuánto cuesta en tiempo:
- Una caja básica equivale a unas 5–10 peleas, o a 40–60 minutos de juego normal.
- El tope por hora permite como mucho 1.5 cajas por hora.

Dentro de una rareza, cada objeto tiene la misma probabilidad. La tienda muestra:
- el porcentaje de cada rareza en la tarjeta de la caja;
- el porcentaje exacto de cada objeto en «Ver objetos y %», calculado como la probabilidad de la rareza entre el número de objetos de esa rareza.

Las cajas premium incluyen objetos **exclusivos**: Corona del campeón, Galaxia y Supernova.

**Repetidos:** si sale algo que ya tienes, recibes monedas en su lugar:

| Común | Raro | Épico | Legendario | Mítico |
|---|---|---|---|---|
| 60 | 150 | 350 | 900 | 2000 |

### Reglas de Roblox que se cumplen
- **Probabilidades visibles antes de comprar**, por rareza y por objeto, y suman 100 %.
- **PolicyService:**
  - El servidor consulta `GetPolicyInfoForPlayerAsync` al entrar el jugador.
  - Si `ArePaidRandomItemsRestricted` es verdadero, o no se puede saber, las cajas de Robux **no aparecen**.
  - El servidor también rechaza la compra aunque alguien la pida a mano.
  - La caja básica sigue disponible para todos mientras ningún producto que da monedas tenga ID; después, se oculta igual (ver «Monetización · 2026-12-18»).
- **Sin apuestas ni intercambio** entre jugadores: no hay tradeo ni forma de pasar objetos o monedas a otro jugador.
- El **resultado lo decide el servidor antes de girar**. La ruleta solo lo muestra, y las casillas de relleno también las sortea el servidor con las mismas probabilidades.
- **Compras con Robux:**
  - Cada recibo se entrega una sola vez; los IDs se guardan en `Recibos`.
  - Solo se confirma a Roblox (`PurchaseGranted`) cuando el premio ya quedó guardado.
- Pendiente del dueño al publicar:
  - Probar las cajas con *Test → Player Emulator* cambiando el país.
  - Declarar las cajas pagadas en el cuestionario de madurez.

### Developer Products (los crea el dueño al publicar)
En `Config/Cosmetics.lua` → `Crates`, `ProductId = 0` en las dos cajas premium. Con 0, la caja se ve con el botón «Próximamente» y no se vende.

Al crear los productos en el Creator Hub, por ejemplo «Caja Campeón» a R$ 99 y «Caja Leyenda» a R$ 249, se pone su ID ahí. No se creó nada en la cuenta.

## 3. Guantes (18)

| # | Guante | Rareza | Aspecto |
|---|---|---|---|
| 1 | Clásico | Común | El de siempre (todos lo tienen) |
| 2 | Azul eléctrico | Común | Azul |
| 3 | Negro mate | Común | Negro |
| 4 | Blanco | Común | Blanco |
| 5 | Verde | Común | Verde |
| 6 | Morado | Raro | Morado |
| 7 | Naranja fuego | Raro | Naranja |
| 8 | Rosa | Raro | Rosa |
| 9 | Turquesa | Raro | Turquesa |
| 10 | Cromo | Épico | Metálico brillante |
| 11 | Neón cian | Épico | Brilla (neón) |
| 12 | Neón rosa | Épico | Brilla (neón) |
| 13 | Lava | Épico | Naranja que brilla |
| 14 | Oro 24k | Legendario | Dorado metálico |
| 15 | Diamante | Legendario | Cristal semitransparente |
| 16 | Corona del campeón | Legendario | Dorado neón, **exclusivo premium** |
| 17 | Dragón | Mítico | Rojo neón con chispas de fuego |
| 18 | Galaxia | Mítico | Morado neón con chispas de estrellas, **exclusivo premium** |

Los demás jugadores ven tus guantes: el servidor pone el estilo en el personaje.

## 4. Remates (6)

El remate es la escena del KO final, de 1.8 s:
- cámara lenta;
- acercamiento;
- líneas de velocidad;
- destello;
- onda de choque;
- sonido;
- el rival sale volando.

El estilo cambia el color del destello, la onda y las líneas, y el tono del sonido.

| # | Remate | Rareza | Color |
|---|---|---|---|
| 1 | Golpe final | Común | Blanco (todos lo tienen) |
| 2 | Rayo | Raro | Amarillo |
| 3 | Sakura | Épico | Rosa |
| 4 | Tormenta | Épico | Azul |
| 5 | Sol rojo | Legendario | Rojo y naranja |
| 6 | Supernova | Mítico | Morado, **exclusivo premium** |

## 5. Festejos (12), 2026-12-10

El festejo es el emote del ganador al terminar una pelea (de 2 a 4 s) mientras la cámara lo enfoca de frente. También se hace en el lobby y el gym con la tecla **G** (en celular, el botón 🏆); moverte lo corta. En la zona de box y el ring no se puede (solo al ganar). Animaciones de Mixamo convertidas a R15 (`tools/mixamo/`). Se equipa en el inventario (pestaña «Festejos»). El NPC usa el de siempre.

Salen en las cajas como los guantes y remates: la rareza decide la probabilidad (tabla de la sección 2) y luego se elige al azar entre los objetos de esa rareza (guantes, remates y festejos juntos). Repetido = monedas.

| # | Festejo | Rareza | Mixamo | Duración |
|---|---|---|---|---|
| 1 | Victoria | Común (todos lo tienen) | Victory | 3 s |
| 2 | Puño arriba | Común | Fist Pump | 2.5 s |
| 3 | Músculo | Raro | Flexing | 3 s |
| 4 | Ovación | Raro | Cheering | 3 s |
| 5 | Provocación | Épico | Taunt | 3 s |
| 6 | Baile hip hop | Legendario | Hip Hop Dancing | 4 s |
| 7 | Shuffle | Épico | Shuffling | 4 s |
| 8 | Patada giratoria | Épico | Spinning kick | 2.5 s |
| 9 | Mortal atrás | Legendario | Backflip | 2.8 s |
| 10 | Breakdance | Legendario | Breakdance freeze | 4 s |
| 11 | Aterrizaje de superhéroe | Mítico | Superhero landing | 2.8 s |
| 12 | Giro de cabeza | Mítico | Headspin | 2.6 s |

Los épicos (7-12) se eligieron por lo espectaculares que son: el aterrizaje de superhéroe y el giro de cabeza son los más raros (Mítico). Los que se desplazan (mortal, patada, aterrizaje, breakdance) terminan donde empezaron, no atraviesan el piso y no salen del ring; la cámara de victoria los sigue y se aleja un poco más (9 studs).

Efecto en las cajas: en la básica, cada rareza tiene ahora más objetos para repartir (sin exclusivos: Común 4→5, Raro 5→7, Épico 6→9, Legendario 3→6, Mítico 1→3), así que la probabilidad de un guante o remate concreto baja; las probabilidades por rareza no cambian. En la Caja Campeón (con exclusivos) el Mítico pasa de 3 a 5 objetos. Con los épicos, un festejo Mítico en la caja básica sale con 0.2 % × 2/3 ≈ 0.13 % por caja.

## 6. Ideas para después (no hechas)
- Más guantes con texturas propias. Hoy son color, material, neón y chispas.
- Una caja gratis diaria por entrar al juego.
- Una forma de comprar directamente un guante concreto con monedas, como alternativa sin azar para quien tenga las cajas restringidas.

## Ampliación visual · 2026-12-12 · [codex]
- Auras: Espíritu eléctrico (Raro), Corazón de fuego (Épico), Constelación (Legendario), Aurora de invierno (Mítico). Sin aura es el valor por defecto.
- Entradas: Chispazo (Raro), Llamarada (Épico), Superestrella (Legendario), Cometa invernal (Legendario). Entrada clásica es el valor por defecto.
- Leyenda tiene tres exclusivos de temporada: Puños de escarcha (guante Mítico), Aurora de invierno (aura Mítica), Cometa invernal (entrada Legendaria). Ventana configurable: 12 diciembre 2026 00:00 UTC hasta 1 febrero 2027 00:00 UTC (fin excluido). Al terminar dejan de salir; quien los obtuvo conserva uso y propiedad. No hay cupo artificial de unidades.
- Se mantienen precios, reembolsos y porcentajes por rareza. Dentro de cada rareza se reparte uniformemente entre objetos elegibles de las cinco categorías; por eso cambia la probabilidad individual. «Ver objetos y %» muestra el cálculo vigente antes de comprar. Se verificó suma 100% y grupos elegibles no vacíos.
- Auras/Entradas son listas opcionales en Cosmeticos. Los registros anteriores se aceptan tal cual; no hay migración, borrado ni concesión de objetos por entrar. Las listas se crean solo al ganar/equipar mediante los servicios existentes.
- Guantes Legendarios/Míticos tienen adornos 3D sin colisión, partículas, estela al lanzar y una capa de audio propia por familia. Son formas compuestas del repo, todavía no mallas esculpidas premium. Vista 3D de la silueta en tienda/equipo; los emblemas de aura/entrada representan el efecto, no una simulación exacta de partículas en el ViewportFrame.
- Rendimiento: hasta 8 personajes con efectos a 65 studs; móvil hasta 4 a 40 studs. Tasas y estelas en Config/Cosmetics.Visual. No afecta daño, alcance, defensa ni velocidad.
- ProductId sigue en 0: las cajas premium dicen Próximamente. No se han habilitado cobros ni realizado compras durante esta revisión.


### Acabado visual 2026-12-13
Guantes legendarios/míticos conservan identificadores, rarezas y probabilidades. Cuerpo de cuero, escudo/gema y relieves propios; estela de la mano activa. No conceden ventaja de alcance ni daño. Se retira audio extra del cosmético para preservar un golpe seco único (decisión de audio del dueño). Auras, entradas y poses mantienen reglas de adquisición/equipo.
