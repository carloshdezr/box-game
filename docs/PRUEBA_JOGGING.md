# Jogging fuera del ring · 2026-12-13 00:09

Fuente: Downloads/box-mixamo/Jogging.fbx, entregado por Carlos; Mixamo (Adobe), Without Skin, sin In Place, 30 fps. SHA256: AC2E0D4C699EEABD5489356490299B2A298AECFE169769D6865E487CCC96FF5D.

Conversión reproducible: ejecutar python tools/mixamo/convertir_lote.py <carpeta box-mixamo> --solo "^Jogging". Produce CapturedAnimations/Caminar.lua: 78 cuadros, 2.5667 s, zancada original (sin el ×1.6 del Walking anterior), orientación corregida 5 grados y deriva horizontal eliminada. Jogging tiene prioridad sobre Walking al convertir toda la carpeta.

Config/Boxer.Jogging fija velocidad de ciclo 3.85 studs/s y altura de contacto .15. BoxerKeyframes corrige la traslación de la pose raíz durante apoyo según el tamaño real del físico, interpolando en vuelo; no mueve la raíz física ni decide velocidad. BodyClearance sigue corrigiendo brazos/cuerpo y sus mezclas con Parado. BoxerAnimations reconstruye Caminar cuando cambia el físico en vivo. El ring conserva PasoBox/PasoBoxAdelante.

## Medido
- Cinco físicos × 310 muestras: 0 cruces, incluidos cuadros clave, intermedios, muestras a 60 Hz y mezclas con Parado. Separación mínima real por físico: Flaco .112, Atlético .119, Marcado .118, Musculoso .123, Bestia .140 studs.
- Unión del bucle: diferencia de traslación raíz entre inicio/final = 0 en los cinco físicos.
- Simulación de la secuencia interpolada a 60 Hz y avance 16/17/19: deslizamiento máximo en apoyo central .130 studs/s; medianas .014–.061. Se excluyen vuelo, cambio de apoyo y aterrizaje; no se afirma bloqueo completo de la bota en esas transiciones.
- Play Flaco: velocidad real 16/17/19; deslizamiento mediano .070/.058/.074 studs/s. Picos 4.01/4.19/4.87 studs/s en muestras de transición (no cero absoluto).
- Play Bestia con simulador móvil: velocidad real 16/17/19; medianas .107/.067/.040, picos hasta 4.92 studs/s. Verificación por movimiento controlado temporal, sin premios, compra ni cambios de stats.
- La cadencia sigue acelerada: ×4.16 a 16, ×4.42 a 17 y ×4.94 a 19. Con este cuerpo y el avance original de Jogging no se puede prometer ritmo natural a velocidad original manteniendo 16–19. Carlos debe valorar visualmente ese compromiso.
- PC: 59.98 FPS quieto y 59.98 trotando (3 s cada muestra). iPhone 17 Pro horizontal, orientación del juego Sensor: ~15 FPS en dos muestras de 5 s, aun después de confirmar Studio visible; no se da rendimiento móvil por aprobado ni se atribuye sin evidencia al clip. Controles visibles, trote activo. El visor volvió al modo normal y Play quedó detenido.
- Output: solo avisos anteriores de Assistant y asset 203785492. Snapshot inicial/final idéntico: 45/36/10/5, Semi-pro, puntos0, 8 victorias, 688 monedas, apariencia Piel2/Cabello3/Cara1/Shorts2.

## Revisión manual corta
1. En Play, correr por entrada/pasillo y fuera de la alfombra: trote, sin pasitos de pelea. Observar apoyo de botas al arrancar, parar y girar.
2. Entrar en pelea: conservar pasitos y velocidades 10/6 con guardia; al salir, vuelve Jogging.
3. Repetir en Flaco y Bestia mediante StudioDebug Physique (visual, sin SetStat); comprobar manos, codos, botas y cierre del ciclo.
4. En celular físico, comprobar cadencia y FPS. Las pruebas automáticas no cierran la fase.

Herramientas: cargar tools/review_body.luau en Edit; BodyCheck.run(nivel,{"Caminar"},true). Cargar tools/mixamo/medir_paso.luau para CheckGait(nivel,velocidad); limpiar con BodyCheck.clean(). tools/mixamo/probar_paso.luau mide en Play Client; requiere _G.start y control temporal JoggingReview preparados en un tramo despejado; limpia el control al terminar.
