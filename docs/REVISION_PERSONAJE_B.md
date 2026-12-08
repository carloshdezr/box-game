# Revisión del personaje B · 2026-12-08
Lugar: **111090309292395**. Fase 4 sigue abierta; falta aceptación manual de Carlos.

## Esquive: causa y solución
BoxerRig creaba RootRigAttachment (articulación del esqueleto), pero faltaba RootAttachment (actuador de movimiento). Tanto requestDodge del jugador como NPCBrain:dodge salían antes de mover o animar. Se añadió el attachment al construir la plantilla; jugadores y NPC lo heredan. Humanoid, HumanoidRootPart y las articulaciones R15 sí existían.

No se modificaron las distancias, tiempos ni capturas de los esquives. Se añadieron atributos **solo en Studio** StudioShoveTarget, StudioShoveDistance y StudioShoveFinished en HumanoidRootPart, para medir desde el origen interno del impulso. Leerlos en Client para el jugador y Server para NPC.

| Entrada / actor | Config | Medido (studs) |
|---|---:|---:|
| Jugador Espacio+A | 2.8 | 2.784317 |
| Jugador Espacio+D | 2.8 | 2.785416 |
| Jugador Espacio+S | 2.5 | 2.487244 |
| NPC izquierda | 2.8 | 2.785893 |
| NPC derecha | 2.8 | 2.786369 |
| NPC atrás | 2.5 | 2.490534 |

Medición durante pelea real contra el NPC, con su IA detenida para aislar la distancia. Los esquives del NPC se pidieron a su mismo NPCBrain mediante StudioDebug. El margen menor de 0.02 es la condición de parada que ya tenía Shove; no se promete igualdad decimal exacta ni atravesar obstáculos.
En la primera revisión cargaron las cuatro animaciones y Espacio+W recorrió 1.1833 (Config Duck = 1.2). En la última tanda W no generó un nuevo impulso: se conserva como evidencia la primera comprobación, no el valor anterior de S.
Un observador externo ChildAdded dio lecturas inconsistentes al no capturar siempre el origen antes del primer cuadro; no se usaron esas cifras como resultado final.

## Guardia y caminar
Antes: Guardia capturada de Mixamo sin adaptar a B; al caminar se usaba Correr ralentizado, y al bloquear Bloqueo tenía prioridad aunque el jugador se moviera.
Ahora: Guardia y Bloqueo cierran guantes frente a la cara, con codos hacia el cuerpo; ciclo de **1.25 s** con flexión, rebote, cambio de peso y pequeño movimiento de guantes. CaminarPelea tiene ciclo de **0.8 s**, pasos cortos, rodillas flexionadas y guardia cerrada. Se comprobó con teclado:
- W: WalkSpeed 10, velocidad real 10, CaminarPelea a ~0.99.
- F+A: Bloqueando=true, WalkSpeed 6, velocidad real 6, CaminarPelea a ~0.615.

BoxingMotion genera KeyframeSequence según los attachments escalados del personaje. Recalcula solo estas tres pistas cuando cambia su tamaño. Config/BoxingMotion centraliza parámetros. Correr fuera de pelea, golpes, esquives, mareo y demás animaciones conservan sus clips. No hace falta descargar otra animación para probar esta versión; Carlos decide si el acabado cumple.

## Capturas
[Galería de las 12 capturas](REVISION_PERSONAJE_B.html). Frente, lado y atrás de Guardia y CaminarPelea, en Flaco y Bestia. Son capturas reales en Play con PoseDebug para comparar el ciclo sin desplazar la cámara. El override de físico no escribe DataStore y fue retirado al terminar.

## Validación y límites
Revisiones separadas de menos de 2 minutos. Studio quedó detenido, sin guardar ni publicar el lugar. Main y StatsHUD presentes, fuentes cambiadas sincronizadas por MCP como respaldo de Rojo. Se compararon las 50 animaciones no intervenidas contra HEAD: poses, pesos y tiempos idénticos. Grafo actualizado (599 nodos, 900 aristas, 48 comunidades). Se construyeron correctamente las 53 secuencias; las tres nuevas/adaptadas tienen 17 cuadros.
Sin errores de scripts del juego en las revisiones finales. Persisten tres mensajes del asset 203785492 ajeno a este arreglo. Una orden inicial de revisión apuntó por error a ServerStorage.StudioDebug; se corrigió a ServerScriptService.StudioDebug y se detuvo esa sesión.
Snapshot preservado: Fuerza44, Velocidad36, Stamina10, Defensa5, Semi-pro, puntos0; Appearance piel2/cabello3/cara1/shorts2.
La prueba local check-data.cjs no pudo ejecutarse por faltar Fengari en el entorno temporal. La validación de esta modificación se hizo en Studio.

## Prueba manual corta
1. Play, entrar a la zona de box y comenzar pelea. Probar Espacio+A/D/S/W; comprobar que jugador y rival esquivan.
2. Quieto y con F: mirar guardia desde varios ángulos. W/A/D/S sin F y con F: comprobar pasos y transición.
3. Si se desea comparar físicos, ejecutar en consola de servidor:
   game.ServerScriptService.StudioDebug:Invoke("Physique", nil, "Flaco")
   y luego "Bestia". Retirar override con Invoke("Physique") antes de Stop.
4. Confirmar sensación del movimiento y de la guardia; no cerrar Fase4 solo por esta revisión.
