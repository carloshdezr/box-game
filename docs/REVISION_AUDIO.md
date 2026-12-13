# Revisión de audio de golpes · 2026-12-13

Prueba en Play contra NPC, iPhone 17 Pro simulado. Cuatro golpes solicitados mediante StudioDebug (tres ligeros y un pesado), recolocando al rival a 3 studs entre golpes. Sin terminar combate ni conceder premios.

| Medida | Antes | Después |
|---|---:|---:|
| Whoosh respecto a impacto previsto del servidor | −351/−368/−367/−718 ms | −84/−83/−83/−85 ms |
| Orden de impacto respecto al servidor | +51/+50 ms (2 conexiones) | +49/+49/+33/+49 ms (4 conexiones) |
| Orden de impacto respecto a pose de contacto confirmada | no instrumentado | +1 ms en las cuatro |

Config/Combat.AudioSync programa whoosh 100 ms antes; la cuantización de cuadros explica la diferencia. La latencia de red NO desaparece: sigue entre 33 y 49 ms. Al confirmar contacto, hitstop coloca el clip en su pose de impacto en el mismo cuadro de presentación; no se adelanta daño ni se reproduce impacto por pulsar el botón. Esta corrección puede notarse con latencias grandes y requiere valoración manual. No es una medición acústica de altavoces ni una prueba de intersección geométrica exacta del guante.

Causa adicional: plantillas Sound sin Parent y chequeo inmediato IsLoaded activaban prematuramente el fallback de aterrizaje. Ahora tienen banco en SoundService; fallback solo ante AssetFetchStatus.Failure. En Play los cinco archivos correctos dieron IsLoaded=true; duraciones 438/379/385/403/671 ms.

Un impacto por evento, sin capas Bass/Snap ni sonidos adicionales de guantes. Ruptura usa golpe bloqueado. El esquive fallido no duplica whoosh. Variación tonal reducida a ±2 % por etapa de reproducción. Falta escucha/aprobación de Carlos y medida acústica si persiste una cola o ataque incómodo.
