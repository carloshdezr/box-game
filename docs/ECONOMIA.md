# Economía: monedas, cajas y cosméticos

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
- Las monedas **no se compran con Robux**. Así la caja básica no cuenta como "objeto aleatorio pagado".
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
  - La caja básica, con monedas que no se compran, sigue disponible para todos.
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
