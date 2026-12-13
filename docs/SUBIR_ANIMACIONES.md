# Subir las cincuenta y uno animaciones del boxeador

Corrección (2026-12-08 14:58): Guardia y CaminarPelea son postura normal sin cobertura; Bloqueo y el nuevo CaminarBloqueo cubren con F. CaminarBloqueo dura0.8 s en bucle, prioridad Movement, ID pendiente igual que el resto. Exportar las54 secuencias actuales desde BoxerKeyframes; la galería anterior mostraba la postura que provocó el bug y ya no representa Guardia sin F.

Nota histórica (2026-12-08): Guardia, Bloqueo y CaminarPelea ahora se generan con BoxingMotion para el modelo B. Guardia/Bloqueo duran 1.25 s; CaminarPelea 0.8 s, las tres en bucle con prioridad Movement. En Studio se ajustan a cada físico. Antes de publicar, exportar sobre el físico elegido y revisar los demás niveles: un ID publicado es una pista fija y no conserva el ajuste por tamaño de Studio. No reutilizar el ID viejo de Guardia. Pendiente aprobación visual del dueño.

Nota histórica (2026-11-29): Guardia, Jab, Recto, Gancho, Uppercut (de derecha), los cuatro esquives, GolpeLigero, GolpeFuerte y KO ahora se arman con capturas de Mixamo convertidas a R15 (`src/ReplicatedStorage/CapturedAnimations`). Se suben igual que las demás.

Para **placeId 111090309292395**, universeId 10779249165. No hace falta subir nada para probar en Studio. La persona dueña realiza la publicación de animaciones; la IA no publicó assets ni guardó/publicó el lugar.

## Qué está preparado

La fuente está en `src/ReplicatedStorage/BoxerKeyframes.lua`: construye KeyframeSequence reales con jerarquía R15, poses, tiempos, easing y marcadores. `BoxerAnimations.lua` usa Animator/AnimationTrack; ya no escribe Transform de articulaciones en cada frame.

En Studio, cada cliente registra las secuencias con KeyframeSequenceProvider:RegisterKeyframeSequence. Esos IDs temporales **solo sirven en Studio**. En juego publicado se necesitan los cincuenta y uno IDs de `Config/Boxer.lua → AnimationIds`; actualmente son 0. No publicar el juego con esos ceros.

| Nombre sugerido | Clave de Config | Duración | Loop | Prioridad | Contenido |
|---|---|---:|---|---|---|
| Box_Guardia | Guardia | 1.20 s | Sí | Movement | Rebote, flexión y cambio de peso |
| Box_Parado | Parado | 2.40 s | Sí | Movement | De pie relajado fuera de la zona de box (zonas, 2026-11-28) |
| Box_SubirGuardia | SubirGuardia | 0.45 s | No | Action | Sube los guantes a la guardia al entrar a la zona de box; solo torso y brazos (2026-11-28) |
| Box_BajarGuardia | BajarGuardia | 0.40 s | No | Action | Baja los guantes al salir de la zona de box; solo torso y brazos (2026-11-28) |
| Box_Jab | Jab | 0.40 s | No | Action | Preparación, extensión izquierda, retorno |
| Box_Recto | Recto | 0.48 s | No | Action | Recto de derecha (captura de Mixamo, 2026-11-29) |
| Box_Gancho | Gancho | 0.52 s | No | Action | Carga derecha, giro de cadera/torso y arco |
| Box_Uppercut | Uppercut | 0.62 s | No | Action | Baja el peso, empuje ascendente y recuperación |
| Box_Correr | Correr | 0.65 s | Sí | Movement | Apoyos alternos, brazos, cadera y rebote |
| Box_Cansado | Cansado | 2.00 s | Sí | Movement | Torso inclinado y respiración |
| Box_Bloqueo | Bloqueo | 1.40 s | Sí | Movement | Guantes cubriendo la cara, cabeza metida (Fase 3) |
| Box_Tambaleo | Tambaleo | 0.75 s | Sí | Movement | Guardia rota: brazos abiertos, balanceo de lado a lado (Fase 3) |
| Box_Tropiezo | Tropiezo | 1.30 s | No | Movement | Caída de la caminadora: brazos al aire, cae de espaldas y queda sentado (Fase 3) |
| Box_BancaPose | BancaPose | 1.60 s | Sí | Movement | Acostado con la barra al pecho (Fase 3C) |
| Box_Banca | Banca | 1.00 s | No | Action | Repetición de press de banca (Fase 3C) |
| Box_BancaFallo | BancaFallo | 1.10 s | No | Action | Esfuerzo fallido en la banca (Fase 3C) |
| Box_MancuernasPose | MancuernasPose | 1.60 s | Sí | Movement | De pie con las mancuernas (Fase 3C) |
| Box_Mancuernas | Mancuernas | 1.00 s | No | Action | Curl con las dos manos (Fase 3C) |
| Box_MancuernasFallo | MancuernasFallo | 1.00 s | No | Action | Esfuerzo fallido con mancuernas (Fase 3C) |
| Box_CuerdaPose | CuerdaPose | 1.60 s | Sí | Movement | De pie con las manijas de la cuerda (Fase 3C) |
| Box_Salto | Salto | 0.32 s | No | Action | Salto de cuerda (Fase 3C) |
| Box_TropiezoCuerda | TropiezoCuerda | 1.00 s | No | Action | Se enreda con la cuerda (Fase 3C) |
| Box_SentadillaPose | SentadillaPose | 1.60 s | Sí | Movement | De pie con la barra en los hombros (2ª tanda) |
| Box_Sentadilla | Sentadilla | 1.00 s | No | Action | Sentadilla hasta los muslos horizontales (2ª tanda) |
| Box_SentadillaFallo | SentadillaFallo | 1.30 s | No | Action | Se atora abajo y tiembla (2ª tanda) |
| Box_PesoMuertoPose | PesoMuertoPose | 1.60 s | Sí | Movement | De pie con la barra en los muslos (2ª tanda) |
| Box_PesoMuerto | PesoMuerto | 1.00 s | No | Action | Baja la barra al piso con la espalda recta y sube (2ª tanda) |
| Box_PesoMuertoFallo | PesoMuertoFallo | 1.30 s | No | Action | No logra levantar la barra (2ª tanda) |
| Box_DominadasPose | DominadasPose | 1.60 s | Sí | Movement | Colgado de la barra con los brazos estirados (2ª tanda) |
| Box_Dominada | Dominada | 1.00 s | No | Action | Sube la barbilla a la barra (2ª tanda) |
| Box_DominadaFallo | DominadaFallo | 1.20 s | No | Action | Se queda a medio camino y baja (2ª tanda) |
| Box_AbdominalesPose | AbdominalesPose | 1.60 s | Sí | Movement | Acostado, rodillas dobladas, brazos cruzados (2ª tanda) |
| Box_Abdominal | Abdominal | 1.00 s | No | Action | Encogimiento (2ª tanda) |
| Box_AbdominalFallo | AbdominalFallo | 1.00 s | No | Action | Encogimiento a medias que tiembla (2ª tanda) |
| Box_LlantaPose | LlantaPose | 1.60 s | Sí | Movement | De pie con el mazo en las manos (2ª tanda) |
| Box_Mazazo | Mazazo | 1.00 s | No | Action | Sube el mazo y lo baja contra la llanta (2ª tanda) |
| Box_MazazoFallo | MazazoFallo | 1.20 s | No | Action | Sube el mazo y pierde el equilibrio (2ª tanda) |
| Box_PeraPose | PeraPose | 1.20 s | Sí | Movement | Guantes arriba frente a la pera (2ª tanda) |
| Box_PeraIzq | PeraIzq | 0.26 s | No | Action | Golpe circular corto con la izquierda (2ª tanda) |
| Box_PeraDer | PeraDer | 0.26 s | No | Action | Golpe circular corto con la derecha (2ª tanda) |
| Box_BiciPose | BiciPose | 1.60 s | Sí | Movement | Sentado en la bicicleta, manos en el manubrio (2ª tanda) |
| Box_Pedalear | Pedalear | 0.80 s | Sí | Movement | Pedaleo (2ª tanda) |
| Box_KO | KO | 2.00 s | Sí | Movement | Tendido de espaldas en la lona tras un KO (Fase 4) |
| Box_Celebrar | Celebrar | 0.80 s | Sí | Movement | Brazos arriba del ganador (Fase 4) |
| Box_GolpeLigero | GolpeLigero | 0.60 s | No | Action | Reacción a un golpe normal (Mixamo, 2026-11-29) |
| Box_GolpeFuerte | GolpeFuerte | 1.20 s | No | Action | Reacción al contragolpe tras esquive (Mixamo, 2026-11-29) |
| Box_Mareo | Mareo | 4.27 s | Sí | Movement | Aturdido «¡SIN AIRE!» (Dizzy Idle de Mixamo, 2026-11-30) |
| Box_EsquiveIzq | EsquiveIzq | 0.30 s | No | Action2 | «Slip» a la izquierda con guantes en guardia (Fase 3) |
| Box_EsquiveDer | EsquiveDer | 0.30 s | No | Action2 | «Slip» a la derecha con guantes en guardia (Fase 3) |
| Box_EsquiveAtras | EsquiveAtras | 0.30 s | No | Action2 | «Pull back»: torso y cabeza atrás (Fase 3) |
| Box_EsquiveAbajo | EsquiveAbajo | 0.30 s | No | Action2 | «Duck»: agachada profunda hacia adelante (Fase 3) |

Los golpes incluyen marcadores Anticipacion, Impacto y Guardia. Desde la Fase 3 gastan energía y dan stats en el saco; el juego acelera su reproducción según Velocidad, así que se suben con la duración base de esta tabla.

## Pasos en Studio, sin terminal

1. Detén Play. La IA dejó `ServerStorage → BoxerAnimationExport` con el rig `BoxerAnimationPreview` y `BoxerAnimationSequences`. El rig contiene un ObjectValue `AnimSaves` que apunta a las secuencias. Si cerraste Studio sin guardar y ya no está, pide a la IA que ejecute **tools/prepare-animation-editor.lua** por MCP; se reconstruye desde el repo, sin subir nada.
2. Arrastra **solo BoxerAnimationPreview** desde esa carpeta a Workspace. Selecciónalo y abre **Avatar → Animation Editor**. No lo conviertas en StarterCharacter.
3. Abre el menú **⋯** del editor y carga una de las animaciones guardadas del rig (Guardia, Jab, etc.). Comprueba que aparecen los keyframes. Si el editor no reconoce AnimSaves en tu versión de Studio, detente y pide a la IA adaptar el enlace; no recrees la animación a mano ni subas una vacía.
4. Reproduce y revisa el movimiento. Conserva Loop y prioridad de la tabla. El dueño debe aprobar el aspecto antes de dar la fase por cerrada.
5. En **⋯ → Publish to Roblox**, usa el nombre sugerido. En **Creator** elige al propietario de la experiencia; si la experiencia es de un grupo, elige ese grupo. Publica la animación y copia su asset ID.
6. Repite para las cincuenta y uno y pásame los IDs con sus nombres. La IA los escribe en `Config/Boxer.lua`, sincroniza con Rojo y comprueba la carga. No necesitas editar archivos ni ejecutar comandos.
7. Retira el rig de exportación de Workspace al terminar. La carpeta de ServerStorage es material de edición generado, no contenido del juego. La IA también puede limpiar/regenerar esos objetos.

Subir una animación no publica el lugar. No cambies el propietario ni permisos del juego para este paso. Las secuencias deben estar disponibles para esta experiencia bajo su propietario/permisos de Roblox.

## Estado de esta entrega

- Las seis secuencias se crearon y reprodujeron en Studio; estructura de 16 poses R15 por keyframe comprobada.
- Exportación preparada en ServerStorage con seis secuencias y enlace AnimSaves.
- **No se han subido animaciones ni validado el flujo final del editor hasta publicar.** Los IDs permanentes y la prueba en juego publicado siguen pendientes.
- Creador y rig son provisionales. El modelo definitivo de Fase 7 deberá conservar un rig compatible o requerirá adaptar las animaciones.

Referencias oficiales consultadas: [KeyframeSequenceProvider y IDs temporales](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider), [guardar/exportar desde Animation Editor](https://create.roblox.com/docs/animation/editor#export-an-animation).

## Actualización Jogging · 2026-12-12
El slot Caminar ahora usa Jogging de Mixamo (78 cuadros a 30 fps), con corrección de apoyo al construir la secuencia para el físico. Al publicar, exportar de nuevo Caminar siguiendo esta guía; no reutilizar la exportación anterior de Male Standard Walk. Esta sesión solo prueba secuencias locales en Studio; no sube ni publica animaciones.
