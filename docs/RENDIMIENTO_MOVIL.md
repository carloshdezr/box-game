# Rendimiento móvil · 2026-12-13

Los 15 FPS históricos no se reprodujeron en esta revisión. No se atribuye una causa sin una captura de ese estado; tampoco se presenta como una optimización de 15 a 60.

| Medición | Escena | FPS medios | p95 de cuadro |
|---|---|---:|---:|
| Antes, sesión Jogging | iPhone 17 Pro, quieto/trotando | ~15 | no registrado |
| Revisión actual, calentamiento | Pelea + 6 boxeadores extra | 53.30 | 17.76 ms |
| Revisión actual, estable | Pelea activa + 6 extra | 59.99 | 18.28 ms |
| Verificación, plano con 8 personajes | Ring + 6 extra visibles | 60.00 | 18.01 ms |

Muestras RenderStepped de 5 segundos (300 cuadros en estable). Calentamiento incluye picos iniciales; no mezclarlo con el régimen estable. Son tiempos en Studio, no un benchmark de hardware iPhone real. Mismo preset iPhone 17 Pro horizontal, sin reducir resolución ni desactivar luces, partículas, contornos o postproceso para forzar el resultado.

## MicroProfiler

Snapshot mediante LibMP, límite 128; retuvo 23 cuadros, IDs **1–23**, absolutos **1749616–1749638**. Duración CPU media **16.748 ms**. Scopes inclusivos por cuadro: Scene GPU **3.136 ms**, Shadows GPU **1.460 ms**, Perform Main **4.782 ms**, Present Main **2.112 ms**. No sumar scopes anidados ni Sleep de varios workers: eso no es duración crítica de un cuadro.

Cliente: **3127 BaseParts cargadas / 119 luces** en esa muestra; streaming puede cambiar el conteo con la cámara. Seis clones de NPC, con pose Bloqueo animada, más jugador/rival. NPC conectado al CombatService: primer muestreo registró daño 5.5 al jugador. No se llevó la pelea al premio; stats/monedas/victorias intactos. Segundo encuadre usado para que se vean los seis extras; no produjo daño en esa muestra.

No hay evidencia de una carga que obligue a 15 FPS en el estado medido: se cumple 45+ en estas muestras. La causa histórica sigue pendiente de reproducción, no se afirma que fuera background throttling. Si vuelve a ocurrir, capturar con tools/profile_quick.lua antes de reiniciar/cambiar calidad.

## Repetir

1. Play en 111090309292395, dispositivo iPhone 17 Pro horizontal, Studio al frente.
2. Abrir pelea con StudioDebug FightStart; colocar seis clones temporales del rival cerca, sin lógica de recompensas.
3. Ejecutar tools/profile_quick.lua por MCP en Client después de estabilizar la carga.
4. Stop antes de completar la pelea, restablecer el simulador. Nunca cambiar datos guardados para esta revisión.

![Ocho personajes en el ring](referencias/performance_mobile_8.jpg)
