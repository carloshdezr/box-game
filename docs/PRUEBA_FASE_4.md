# Prueba manual — Fase 4: combate contra NPC

Solo en el lugar de pruebas **placeId 111090309292395**. La IA sincroniza con Rojo; tú no corres comandos. No guardes ni publiques el lugar para esta prueba.

## Recorrido (unos 6 minutos)

1. **El ring:** en la zona de box, al fondo, está el ring.
   - Tiene lona, tres cuerdas, cuatro esquinas con banquito (roja = la tuya, azul = la del rival) y luces arriba.
   - Se sube por los **escalones amarillos** de la esquina roja (sureste). Sube caminando: en la esquina sale **«Pelear contra NPC»** (tecla F).
2. **Presentación:** apareces en tu esquina y el rival («Beto "El Sparring"») en la suya.
   - Arriba salen tu vida (roja) y energía (verde) a la izquierda, las del rival a la derecha con su nombre, y en medio el round (R1/3) y el tiempo.
   - En medio sale «ROUND 1» y suena la **campana**.
3. **Round (60 s):** «¡PELEA!». Los controles son los de la zona de box:
   - Clic = combo.
   - Clic derecho mantenido = guardia.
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
