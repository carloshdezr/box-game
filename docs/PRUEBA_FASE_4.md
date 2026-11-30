# Prueba manual — Fase 4: combate contra NPC

Solo en el lugar de pruebas **placeId 111090309292395**. La IA sincroniza con Rojo; tú no corres comandos. No guardes ni publiques el lugar para esta prueba.

## Controles nuevos al estilo UBG (2026-11-30, unos 6 minutos)

Controles en la zona de box:
- **Clic izquierdo:** combo (jab, recto, gancho, uppercut).
- **Clic derecho:** golpe pesado.
- **F mantenida:** guardia.
- **F mientras un golpe se prepara:** finta.
- **Espacio + dirección:** esquivar.

Para subirte a la pera o pelear en el ring ahora se usa la **E**.

1. **Guardia en F:** en la zona de box mantén F: te cubres y caminas lento. Suelta y vuelves a la guardia normal. El clic derecho ya no cubre.
2. **Avisos en E:** acércate a la pera y al ring: el aviso dice **E**. Fuera de la zona de box (banca, caminadora…) sigue siendo **F**.
3. **Golpe pesado:** clic derecho. Es un gancho de derecha lento, con una preparación que se ve venir y suena fuerte.
   - No puedes lanzar otro enseguida (1.1 s).
   - Tras lanzarlo tampoco puedes esquivar un momento.
   - El siguiente clic izquierdo empieza en jab.
   - Contra el NPC cubriéndose, unos 3 pesados le rompen la guardia.
4. **Finta:** clic derecho (pesado) y pulsa **F enseguida**, antes de que llegue el golpe. El golpe se corta, quedas cubierto y casi no gastas energía.
   - Prueba lo mismo con un jab: ahora tienes un poco más de margen (casi hasta que el golpe llega), pero sigue siendo rápido.
   - Si pulsas F tarde, el golpe ya va y pega.
5. **Ventana de contragolpe:** en el ring, esquiva un golpe del NPC justo antes de que llegue.
   - Tus guantes brillan amarillo un instante.
   - Pega en ese momento: sale «¡CONTRAGOLPE!» y el NPC hace la reacción fuerte.
   - Si tardas más de 0.8 s, se pierde.
6. **Sin aire:** pega sin parar hasta vaciar la energía.
   - Sale «¡SIN AIRE!», la pantalla se nubla y te quedas mareado (animación de Mixamo) 2.5 s sin poder hacer nada; luego vuelves a la guardia.
   - El NPC aprovecha para atacarte.
   - Al despertar tienes algo de energía.
7. **El NPC:** fíjate que a veces lanza el pesado, a veces amaga (empieza un golpe y se cubre) y también se queda sin aire si gasta todo.

8. **Movimiento:** en la zona de box caminas más lento que en el gym (10 contra 16), y los esquives son pasos cortos (unos 2.9 studs a los lados y 2.6 atrás) que frenan suave, sin deslizarse. El NPC se mueve igual.

### Valores fáciles de ajustar (controles nuevos)
- Movimiento: `Config/Combat.lua → WalkSpeed` (Box, Gym, cansado, cubriéndote) y `Dodge` (distancia y duración de cada esquive; `Ease` = qué tan suave frena).
`src/ReplicatedStorage/Config/Combat.lua`:
- `Heavy`: daño, daño a la guardia, energía, espera y tiempo expuesto. La duración e impacto del pesado están en `Config/Boxer.lua` (`PunchSeconds.Pesado`, `ImpactFraction.Pesado`).
- `Feint`: costo, hasta dónde se puede cancelar y el límite de fintas.
- `Counter`: duración de la ventana, multiplicadores y color de los guantes.
- `Stun`: duración, velocidad, daño extra, energía al despertar e inmunidad.
- `BlockKey`: tecla de la guardia.

Las probabilidades del NPC están en `Config/Fight.lua` (`HeavyChance`, `FeintChance`).

### Resultado rápido de la IA — controles nuevos (2026-11-30)
- **(a) Guardia y avisos:** con el teclado real, mantener F 0.8 s en la zona de box = guardia esos 0.8 s; al soltar, sin guardia. Pera y ring con E; banca y caminadora con F.
- **(b) Golpe pesado:**
  - Con el clic derecho real sale «Pesado» y el clic izquierdo siguiente es «Jab».
  - Contra el NPC: 0.74 s con tu Velocidad, 6.0 de daño (el jab 2.3) y 14 de energía. Un segundo pesado enseguida es rechazado.
  - Contra su guardia: 100 → 55 → 10 → rota.
- **(c) Contragolpe:** jab normal 2.30; esquivando el golpe del NPC y pegando dentro de la ventana, 3.70 (×1.6), «Contraataque» y reacción fuerte, y la ventana se gasta. Pegando 1.1 s después, otra vez 2.30.
- **(d) Finta:**
  - Finta del pesado a 0.12 s: aceptada, 0 de daño, solo ~3 de energía. A 0.42 s: rechazada y el golpe pega 6.0.
  - Jab → finta → siguiente clic = jab.
  - 4 fintas seguidas cuestan 3, 3, 6, 6.
  - En el cliente, la animación del pesado se corta a los ~0.2 s.
- **(e) Sin aire:**
  - Al vaciar la energía: aturdido, guardia 0, velocidad 2, sin golpear, esquivar ni cubrirse. Daño recibido 2.10 → 2.80.
  - Despierta con 42 de energía (de 105) y no se vuelve a aturdir enseguida.
  - El NPC también queda sin aire.
  - Captura con la pantalla nublada y «¡SIN AIRE! Espera…».
- **Pelea de 25 s con el NPC solo:** lanzó 3 pesados, 3 fintas, 8 guardias y 1 esquive, además de jabs, rectos y ganchos. Sin errores en la consola.
- Stats del dueño restaurados (Semi-pro, F40/V33/S10/D5). Studio en Edit.
- **No probado por la IA:**
  - La finta con mouse y teclado juntos: no se pueden apretar el clic y la F a la vez desde aquí, así que se probó con comandos.
  - El brillo de los guantes visto en pantalla (se comprobó el atributo).
  - Celular y dos jugadores.

## Recorrido (unos 6 minutos)

1. **El ring:** en la zona de box, al fondo, está el ring.
   - Tiene lona, tres cuerdas, cuatro esquinas con banquito (roja = la tuya, azul = la del rival) y luces arriba.
   - Se sube por los **escalones amarillos** de la esquina roja (sureste). Sube caminando: en la esquina sale **«Pelear contra NPC»** (tecla E).
2. **Presentación:** apareces en tu esquina y el rival («Beto "El Sparring"») en la suya.
   - Arriba salen tu vida (roja) y energía (verde) a la izquierda, las del rival a la derecha con su nombre, y en medio el round (R1/3) y el tiempo.
   - En medio sale «ROUND 1» y suena la **campana**.
3. **Round (60 s):** «¡PELEA!». Los controles son los de la zona de box:
   - Clic = combo.
   - Clic derecho = golpe pesado.
   - F mantenida = guardia (F durante la preparación de un golpe = finta).
   - Espacio = esquivar.
   - Apunta al rival con el mouse.
4. **El rival:** se mueve por el ring, ataca con combos, a veces se cubre o esquiva tu golpe y, con poca energía, se aleja cubriéndose. A veces se queda quieto tras un combo: es tu oportunidad.
5. **Contraataque:** esquiva un golpe del rival justo a tiempo y pega enseguida. Sale «¡CONTRAATAQUE!» y ese golpe hace daño extra.
6. **Descanso:** al acabar el round suena la campana, vuelven a sus esquinas y sale «DESCANSO» con la cuenta. Luego empieza el siguiente round.
7. **Final:**
   - **Por KO:** si a alguien se le acaba la vida, cae a la lona y sale el conteo del 1 al 10.
   - **Por decisión:** al terminar el round 3 gana quien hizo más daño.
   - Pantalla de resultado: «¡GANASTE!», «PERDISTE» o «EMPATE», cómo terminó y el daño de cada uno. Después regresas a tu esquina con la vida llena y puedes bajar por los escalones.
   - **Perder no quita stats.** Todavía no hay puntos de rango (Fase 5).
8. **Durante la pelea** nadie más puede entrar al ring (paredes invisibles). Si te sales del juego o mueres, la pelea se cancela.

Dime si el rival te parece muy fácil o muy difícil, si el daño baja muy rápido o muy lento, y si algo se ve raro (la caída del KO, el rival moviéndose).

## Valores fáciles de ajustar
`src/ReplicatedStorage/Config/Fight.lua`:
- **Rounds:** `Rounds`, `RoundSeconds`, `RestSeconds`, la presentación, el conteo y la pantalla de resultado.
- **Daño:** `DamageScale`, `FuerzaDivisor`, `DefensaDivisor`.
- **Contraataque:** `CounterSeconds`, `CounterMultiplier`.
- **Alcance de los golpes.**
- **Rival:** `Level` (qué rival sale) y en `NPCs` el nombre, la apariencia y los stats de cada nivel. En `AI`, reacción, probabilidad de cubrirse y de esquivar, golpes por combo, pausas, oportunidades y energía para retirarse.
- **Campana:** `Sounds.Bell`.

Posición y tamaño del ring: `Config/Gym.lua → Ring`.

## Comandos de prueba para la IA (contexto Server)
```lua
local debug = game.ServerScriptService.StudioDebug
debug:Invoke("FightStart")                       -- como pulsar «Pelear contra NPC»
debug:Invoke("Fight", nil, "Estado")             -- estado, round, vida y daño de los dos
debug:Invoke("Fight", nil, "FinRound")           -- adelanta el fin del round o del descanso
debug:Invoke("Fight", nil, "IA", false)          -- el rival se queda quieto (true para reactivarlo)
debug:Invoke("Fight", nil, "RivalGolpe")         -- el rival lanza un golpe
debug:Invoke("Fight", nil, "VidaRival", 1)       -- también "VidaJugador"
debug:Invoke("FightStop")                        -- cancela la pelea
```

## Resultado rápido de la IA (2026-11-29)
- **Ring:** se construye sin errores (captura `docs/referencias/fase4-ring/ring.jpg`). Caminando desde abajo de los escalones, el personaje sube a la esquina (sube 3 studs) y queda junto a «Pelear contra NPC».
- **Pelea sin defenderte:**
  - Presentación → campana → round. El rival se acerca a ~3.8 studs y ataca.
  - Con el primer balance te tumbaba en ~9 s; con `DamageScale` 0.35 y más pausa entre combos, en 15 s te quita 39 de vida.
  - KO: conteo del 1 al 10 y gana el rival; al terminar, el rival desaparece, las paredes se abren, el aviso vuelve a aparecer, tu vida queda llena y quedas sin el estado de pelea.
- **Con el rival quieto:**
  - Tus 4 golpes le quitan 14.3.
  - Rival golpea → esquivas justo antes → tu golpe sale como «Contraataque» (×1.6).
  - Con guardia, su golpe queda «Bloqueado» (daño mínimo).
  - Adelantando los 3 rounds: «Resultado · Jugador · Decisión».
- **KO del rival:** el rival cae a la lona, sale el conteo («5 · ¡KO! El rival está en la lona») y luego «¡GANASTE! por KO» con el daño (capturas en `docs/referencias/fase4-ring/`).
- Sin errores en la consola. Stats y rango del dueño sin cambios (Semi-pro, F40/V33/S10/D5). Studio en Edit.
- **No probado por la IA:**
  - Una pelea completa jugada a mano con mouse y teclado (los golpes del jugador se probaron con StudioDebug).
  - Escuchar la campana (solo se comprobó que se marca cada vez).
  - Celular y dos jugadores (uno peleando y otro mirando).
