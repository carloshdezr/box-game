# Prueba manual — Fase 3, parte A: golpes y saco

Solo en el lugar de pruebas **placeId 111090309292395**. La IA sincroniza con Rojo; tú no corres comandos. No guardes ni publiques el lugar para esta prueba.

Esta parte cubre **controles, golpes, saco y energía**. La caminadora, las pesas y la pera siguen con los minijuegos viejos (se rehacen en la parte B).

## Controles nuevos

| Acción | PC | Celular |
|---|---|---|
| Golpear (combo jab, jab, gancho, uppercut) | Clic izquierdo | Botón rojo GOLPE |
| Bloquear | Mantener clic derecho | Mantener botón BLOQUEO |
| Esquivar | Espacio | Botón ESQUIVA |
| Saltar | Ya no existe | El botón de salto desaparece |

## Recorrido (unos 5 minutos)

1. **Entrar.** Dale Play. Abajo al centro aparece la barra verde **Energía 100 / 100** y, en PC, la línea de ayuda con los controles.
2. **Sin salto.** Pulsa Espacio quieto: el boxeador da un paso rápido **hacia atrás** agachándose. Camina con W, A, S o D y pulsa Espacio: el paso va **hacia donde te mueves**. Si pulsas Espacio muy seguido, solo sale uno cada casi un segundo. Nunca salta.
3. **Combo al aire.** Lejos del saco, da clics seguidos: debe salir **jab, jab, gancho, uppercut** y volver a empezar. Si esperas más de 0.8 s entre clics, vuelve a empezar desde el jab. Se oye un silbido en cada golpe. Un clic dado al final de un golpe se guarda y sale justo después (no se pierde).
4. **Saco.** Ve a cualquiera de los dos sacos (tapete rojo). Ya **no hay que darle a E ni sale ninguna pantalla**: el letrero dice «Clic para golpear». Párate de frente al saco, pegado al tapete, y da clics. Cada golpe que conecta debe tener:
   - sonido de golpe (el gancho y el uppercut suenan más fuerte),
   - un destello amarillo con chispas donde pega el guante,
   - un temblor corto de cámara (mayor en el uppercut),
   - una pausa muy corta del golpe al pegar,
   - y el saco se **balancea** (el gancho lo empuja de lado, el uppercut hacia arriba) y luego se queda quieto solo.
5. **Stats.** Sigue golpeando el saco. Cada golpe suma una fracción; cada pocos golpes aparece arriba de la barra **«+1 Fuerza»** o **«+1 Velocidad»** y sube en el panel. Si golpeas de espaldas o lejos del saco, no da nada.
6. **Energía.** Cada golpe y cada esquive gastan energía. Cuando baja de 20 % la barra se pone amarilla: caminas más lento, pegas más lento y ganas menos. Si llega a cero: **«AGOTADO: descansa»**, barra roja, el boxeador se pone con las manos en las rodillas unos 2 s y no puede pegar ni esquivar. Deja de pegar un momento y la energía sube sola.
7. **Bloqueo.** Mantén clic derecho: sube los guantes a la cara, camina más lento y la energía baja poco a poco. Mientras bloqueas no puedes pegar. Suelta y vuelve a la guardia. (Nota: en PC el clic derecho mantenido también gira la cámara; es normal por ahora).
8. **Límites.** Si golpeas sin parar un buen rato aparece «Llegaste al máximo por minuto…»: ese minuto ya no da más. Al llegar al tope del rango (100 en Novato) aparece «Llegaste al máximo de tu rango, pelea para subir».
9. **Otros aparatos.** Caminadora, pesas y pera siguen igual que antes (E y panel). Durante esas rondas, Espacio y los clics sirven para el minijuego, no para pegar ni esquivar.
10. **Celular.** En el emulador o un teléfono: los tres botones redondos a la derecha funcionan igual (BLOQUEO hay que mantenerlo).
11. **Dos jugadores (si puedes).** Con dos clientes, cada uno ve los golpes del otro, el destello y el saco moviéndose.

Anota en `docs/ESTADO.md` (o dímelo) qué se sintió bien y qué no: fuerza del temblor, tamaño del destello, sonidos, distancia del esquive, velocidad de los golpes, cuánto dura la energía.

## Valores fáciles de ajustar

Todo está en `src/ReplicatedStorage/Config/Combat.lua` y `Config/Training.lua → Bag`:
- Reinicio del combo: `ComboResetSeconds = 0.8`.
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
```

## Resultado rápido de la IA — 2026-11-28

Revisiones de menos de 2 minutos cada una en el lugar autorizado, con Rojo conectado:
- Golpes por StudioDebug frente a Saco_1: jab, jab, gancho, uppercut en orden; 7 de 7 conectaron; el saco se desplazó ~1 stud y quedó quieto en menos de 1 s; energía 100 → 82.
- Clics reales en el visor: 4 clics → jab, jab, gancho, uppercut; 4 destellos; sonidos de golpe y fuertes cargados; Fuerza y Velocidad subieron 1.
- Espacio real: paso de esquive (12 studs, se bajó la velocidad a 34, unos 8 estimados, sin volver a medir) y el servidor lo registró. Salto desactivado.
- Energía 3 + golpe → 0, agotado, velocidad 5, golpe y esquive rechazados; a los 3 s se recupera (47.8). Bloqueo: velocidad 8 y golpe rechazado mientras bloquea.
- Captura: pose de bloqueo, barra de energía y ayuda visibles. Sin errores nuevos en la consola.
- Stats restaurados a F1/V2/S1/D2 y Studio en Edit.
- No probado por la IA: celular, dos clientes, sensación real del temblor y la pausa. Eso es tu prueba.
