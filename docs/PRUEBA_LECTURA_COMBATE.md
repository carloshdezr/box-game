# Lectura del combate: avisos y aperturas
Fecha: 2026-12-08. Solo placeId111090309292395. Fase4 sigue abierta hasta revisión manual.

## Ajuste: ayudas por modo y aturdimiento · 2026-12-08
### Decisiones
- Config/Combat.Modes.NPC: ShowReadabilityCues=true y ShowSlowMotion=true. FightService publica CombatMode=NPC en ambos personajes y lo limpia al salir.
- Modes.PvP: ambas opciones false; modo ausente/desconocido usa este perfil sin ayudas. El futuro servicio PvP debe publicar CombatMode=PvP y registrar oponentes mediante Combat.SetOpponent; esto no implementa la Fase6.
- Se ocultan avisos amarillo/rojo, sonido específico de aviso, brillo de preparación/contragolpe, carteles del rival y señal de apertura. Animaciones, preparación, tambaleo y reglas del servidor no dependen del perfil.
- Perfecto: NPC destello .30s (relleno transparente .10), PvP .15s (relleno .85, contorno .55), sin cartel de perfecto en PvP. Ralentización visual solo en NPC. Los avisos propios de sin aire/guardia rota y los efectos normales de impacto siguen siendo información de estado.
- HitStun en servidor: golpe limpio ligero .30s; Pesado (clic derecho) .50s; contragolpe .60s. Cancela el ataque pendiente y bloquea nuevos ataques, sin añadir restricciones a F ni esquive. Las restricciones independientes de sin aire/guardia rota/apertura siguen vigentes.
- Golpe bloqueado: cero aturdimiento, reinicia cadena y limpia la espera por golpe limpio previa; puedes responder al soltar F. Mantener F conserva la regla de no atacar mientras bloqueas. No elimina el cooldown de ataques propios que ya habías lanzado.
- Al tercer golpe limpio seguido se elimina el aturdimiento y empiezan .80s de inmunidad SOLO al aturdimiento. Sigues recibiendo daño, pero no se cancela tu respuesta. Una separación >1.50s entre golpes reinicia el contador; bloquear también. Sin empujón extra: funciona aunque estés contra las cuerdas. Misma función para jugador/NPC.
- Se limpian cadena, inmunidad, interrupción y espera al reiniciar peleador/reaparecer. Persistencia intacta.

### Prueba rápida
Dos revisiones Play <2min en111090309292395, fuentes exactas por MCP y Main/StatsHUD verificados. Precision mediante StudioDebug sobre los servicios reales contra NPC.
- Ligero: .283s restantes al consultar después del impacto; Punch=false, Block=true, Dodge=true.
- Pesado: .483s restantes; Punch=false y tras .55s Punch=true.
- Con guardia: Bloqueado, espera0, soltar guardia y Punch=true.
- Cadena3: primeros dos bloquean ataque; tercero libera y deja .768s de inmunidad al consultar. Cuarto golpe limpio/pesado no vuelve a aturdir; Punch=true. NPC recibió la respuesta: .250s restantes y Punch=false.
- Contragolpe real del NPC tras esquive perfecto: .583s restantes, Punch=false.
- Cliente perfil NPC: GUARDIA ARRIBA visible. Perfil PvP simulado sobre ambos personajes: ninguna ayuda visible, apertura real conservada, destello con transparencia .85, sin pistas ralentizadas.
- Salir de pelea limpia CombatMode y deja aturdimiento/inmunidad0. Snapshot44/36/10/5, Semi-pro, puntos0, Appearance2/3/1/2 intacto. Studio detenido y sin publicar/guardar; Output solo avisos previos de plugin/asset203785492.
Pendiente: sensación manual con teclado/ratón, móvil y partida PvP real cuando exista la Fase6.

## Antes y después (implementación inicial)
Existían bloqueo/ruptura, agotamiento, contragolpe .8s ×1.6 y ráfagas con pausas aleatorias. No existían avisos previos, perfecto separado ni apertura común por fallo. Cualquier esquive inmune otorgaba contragolpe; además la pausa del NPC empezaba al iniciar su último golpe y se consumía durante la animación.

Ahora el servidor programa el impacto del NPC tras un aviso fijo; el cliente alarga solo la preparación de la pista existente y mantiene la salida/recuperación del golpe. Guante amarillo para ligero, rojo para pesado, sonido diferente y texto redundante. El NPC muestra GUARDIA ARRIBA/ABAJO y reproduce Bloqueo/Guardia según el atributo real.
El perfecto exige esquive aprobado en la ventana final, rival amenazando a distancia y de frente, y el mismo golpe aún válido al llegar su impacto. Se evalúa la amenaza antes del desplazamiento: alejarse con el esquive no pierde el premio. No se aceptan horas aportadas por el cliente. Temprano/tarde no otorgan contragolpe; temprano todavía puede evitar daño con el esquive normal.
Fallar abre al atacante (también jugador); romper guardia o agotar energía también. Se cancela el ataque pendiente, baja la guardia y aparece tambaleo/señal naranja DESCUBIERTO. No permite atacar ni cubrirse durante la apertura; todavía se puede esquivar un fallo normal si energía/cooldown lo permiten. El NPC puede interrumpir una pausa una vez para castigar una apertura del jugador.
Sin fintas automáticas del NPC en este ajuste: su aviso debe ser fiable. La finta del jugador sigue disponible.

## Valores en Config/Combat.lua
| Ajuste | Valor |
|---|---:|
| Readability.LightWarningSeconds / HeavyWarningSeconds | .40 / .75 s |
| PerfectWindowSeconds | últimos .12 s antes del impacto |
| MissOpenSeconds / PerfectOpenSeconds | .65 / 1.00 s |
| BrokenOpenSeconds / ExhaustedOpenSeconds | 1.50 / 2.50 s |
| OpenDamageMultiplier | ×1.3 |
| Counter.WindowSeconds / DamageMultiplier | .8 s / ×1.6 |
| SlowSeconds / SlowAnimationSpeed | .15 s / ×.2 |
| PerfectFlashSeconds | .30 s |
| BurstMin / BurstMax | 1–3 golpes |
| PauseMin / PauseMax | 1.2–1.8 s desde fin del último golpe |

Daño extra no se apila: se usa el mayor entre contragolpe, apertura y sin aire. Cámara lenta visual sobre las animaciones de los dos peleadores, con destello y sonido; no ralentiza física, reloj, remotos ni invulnerabilidad del servidor. Guardia rota conserva el bloqueo de3s existente aunque su apertura con daño extra termine en1.5s. Los sonidos reutilizan assets existentes, diferenciados por tipo/tono; no se subió nada.

## Validación rápida en Play
Tres revisiones independientes menores de2min, sincronización exacta por MCP en Edit, Main/StatsHUD comprobados.
- Ligero .40s y pesado .75s publicados por servidor.
- Esquive .216s antes: normal, vida100, sin perfecto. .067s antes: perfecto, rival abierto1s y contragolpe disponible. .066s después: recibió daño, sin perfecto.
- Cliente confirmó Highlight rojo en RightGlove, DestelloPerfecto y pistas ralentizadas a velocidad≤.21; cartel DESCUBIERTO visible según estado. No es aprobación visual manual del dueño.
- Contraataque tras perfecto: jab hizo3.7 frente a2.3 normal (redondeo de vida a décimas), coherente con×1.6.
- Apertura por fallo: daño2.3→3.0 (×1.3 redondeado). Al fallar el jugador: castigo del NPC2.1→2.8. Un primer intento llegó fuera de la apertura y dio daño normal; se repitió dentro y confirmó el límite.
- Tres pesados recibidos con bloqueo: Bloqueado/Bloqueado/Roto y apertura1.49996s. NPC sin aire: apertura2.49996s. Comparten las reglas de CombatService.
- NPC bloqueando: atributo true, pista Bloqueo y cartel GUARDIA ARRIBA.
- IA activa18s: ráfagas1–3; pausas observadas desde fin del golpe aproximadamente1.47–1.63s, además del tiempo de acercamiento/decisión.
- Output: solo avisos previos de plugin MCP y asset203785492 del plugin Rojo. Sin errores nuevos de scripts.
- Pruebas de precisión por StudioDebug contra NPC real; falta probar sensación con teclado/ratón y latencia real. Datos intactos44/36/10/5, Semi-pro, puntos0, apariencia2/3/1/2. Studio detenido, sin guardar/publicar.

## Prueba manual
1. Iniciar pelea y observar 2–3 ráfagas sin atacar: distinguir amarillo/rojo, guardia arriba/abajo y pausas.
2. Esquivar temprano, cerca del final del aviso y tarde: solo el segundo debe dar destello/sonido/perfecto; aprovechar el contragolpe.
3. Hacer que falle el NPC y golpear durante DESCUBIERTO. Fallar tú también: comprobar que te puede castigar.
4. Romper su guardia, observar sin aire y salida de ambos estados; mantener/soltar F para asegurar que no queda pegada.
5. Confirmar que las señales se entienden jugando, no solo leyendo carteles; revisar móvil y conexión real antes de cerrar la fase.
