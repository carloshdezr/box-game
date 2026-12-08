# Propuesta: solo boxeo — aprobada el 2026-12-08
Fecha: 2026-12-08. Inventario comprobado en Config/Training y en Play: 14 tipos, 35 estaciones físicas, más el ring. Inventario previo al cambio. Implementación y balance vigente en DISENO_JUEGO §6; respaldo antes-solo-boxeo.

## Inventario y destino propuesto
| Zona actual | Estaciones existentes | Propuesta |
|---|---|---|
| Boxeo | Saco pesado ×3; pera ×3; saco doble ×2; cuerda de esquive ×2; ring ×1 | Conservar todo |
| Cardio | Caminadora ×3; cuerda para saltar ×3; bicicleta ×3 | Conservar y mover las cuerdas a boxeo; quitar caminadoras y bicicletas |
| Fuerza | Banca ×3; mancuernas ×3; sentadilla ×2; dominadas ×2; peso muerto ×2; llanta con mazo ×2; abdominales ×2 | Quitar las siete clases |
| Entrada/recepción y pasillos | Spawn, mostrador, bancas de descanso, agua, plantas; accesos entre zonas | Conservar una entrada pequeña y segura; compactar recorridos |

Eliminar Cardio y Fuerza como zonas de entrenamiento y su decoración específica (discos, racks, letreros y tapetes). Quedarían 5 tipos de equipo, 13 puestos de entrenamiento y 1 ring. Las bancas de descanso no son press de banca.
Mantener saco doble como práctica adicional de esquive: es equipo de boxeo y ya está hecho.

## Entrenamiento propuesto
| Stat | Equipo | Acción premiada |
|---|---|---|
| Fuerza | Costal pesado | Golpes válidos que conectan |
| Velocidad | Pera | Alternancia izquierda/derecha a tiempo |
| Stamina | Cuerda para saltar | Saltos con ritmo y racha |
| Defensa | Cuerda de esquive y saco doble | Esquivar a tiempo; en saco doble, golpear dispara el retorno pero solo esquivarlo da Defensa |

Cambiar los premios actuales que mezclan stats: costal dejaría de dar Velocidad, pera dejaría de dar Defensa, cuerda dejaría de dar Velocidad y saco doble dejaría de dar Velocidad por impacto. Mantener energía, topes por rango, validación del servidor y límites de entrenamiento. Revisar ganancias por minuto antes de fijar números: quitar fuentes secundarias cambia el tiempo de progresión. Evitar que alternar los dos ejercicios de Defensa duplique el límite acordado.
No modificar daño, efectos de los stats ni progreso guardado por esta reorganización. Reemplazar progresión de pesos/resistencia de aparatos retirados por dificultad/ritmo del equipo de boxeo, con valores en Config y propuesta de balance revisable.

## Dependencias y riesgos
- **Velocidad y zonas:** hoy Box=10, con F=6; fuera Box (Gym)=16, cansado=11. Propongo conservar ese movimiento libre solo en entrada/descanso; entrenamiento y ring siguen a10. Retirar Cardio/Fuerza, reajustar Box y spawn, conservar Zona/ModoPelea y sus transiciones. Si solo se borran paredes, quedan áreas invisibles que activan cámara/salto/combate donde no corresponde.
- **Controles de cuerda y pera:** comparten ApparatusService/Apparatus.client con las pesas. No borrar ese sistema entero. Al ocuparlas deben seguir teniendo prioridad su clic/ritmo, Q/E y Espacio para salir, y suspender golpes/esquive/F del modo pelea. Mover cuerda de Cardio a Box exige probar esa prioridad en teclado y toque.
- **Mapa y ring:** GymService también genera piso, entrada, spawn y referencias usadas por todos los servicios; no se puede borrar el módulo por su nombre. FightService usa Config/Gym.Ring y el combate exige la zona Box. Ajustar ambos junto al mapa para no dejar NPC, esquinas o spawn fuera del edificio.
- **Datos guardados:** conservar los cuatro stats, Rango, PuntosRango y Appearance con el mismo DataStore y esquema. No hay progreso persistido por máquina que haya que borrar; ocupación, peso/nivel seleccionado y rachas son de la sesión. No reiniciar stats ni compensarlos sin una decisión expresa.
- **UI:** retirar instrucciones, botones y remotos exclusivos de caminadora/bici y pesas; conservar HUD de stats, vida, energía, guardia y ring. Actualizar letreros de premios y ayuda, sonidos de ambiente y referencias a zonas. Mantener UI compartida de cuerda/pera y controles móviles.
- **Servicios:** quitar el arranque de TreadmillService, su cliente y entradas de depuración cuando ya no haya bici/cinta; recortar ramas exclusivas de pesas de Apparatus, construcción y props. Conservar BagService, BoxDrillsService, Apparatus (cuerda/pera), TrainingService (spawn), ZoneService y FightService. Revisar referencias antes de retirar animaciones o remotos.
- **Qué se pierde:** correr en cinta y pedalear, siete ejercicios de fuerza, pesos seleccionables y sus animaciones, variedad visual del gym y entrenamiento de dos stats a la vez. Se gana un recorrido menor y una relación clara equipo→stat.

## Orden, solo después del OK
1. Registrar el alcance aprobado en DISENO_JUEGO y DECISIONES.
2. Reorganizar Config/Gym y Layout, trasladar cuerdas, conservar ring y entrada.
3. Cambiar premios y limpiar dependencias de equipos retirados en cambios completos.
4. Sincronizar y hacer revisiones de menos de2 minutos: cada equipo da su stat, topes, controles al entrar/salir, spawn y pelea NPC. Carlos hace el recorrido completo.
5. Bitácora, ESTADO, grafo y commits.
