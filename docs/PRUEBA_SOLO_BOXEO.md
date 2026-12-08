# Prueba rápida: club solo boxeo
Fecha: 2026-12-08. Lugar único: placeId 111090309292395. Respaldo previo: etiqueta remota antes-solo-boxeo (49d7d61).

## Resultado automático
Fuentes exactas del repo sincronizadas por MCP en Edit, comprobados Main y StatsHUD; retirados también los tres objetos Treadmill. Cuatro revisiones Play independientes, cada una menor de 120 s; Studio quedó detenido, sin guardar ni publicar.
- Cuerda: 22 aciertos, Stamina 10→11. Pera: 37 alternancias, Velocidad 36→37. StudioDebug llamó a los servicios reales respetando el periodo del servidor.
- Costal: 36 golpes conectados, Fuerza 44→45 (~34 s con clics espaciados .95 s, no combo óptimo).
- Saco doble: 10 regresos Esquivado, Defensa 5→6 (~20 s). Esquive solicitado mediante StudioDebug, sin medir desplazamiento físico.
- Cuerda de esquive: 14 cruces con avance, Defensa 5→6 (~21 s). Posiciones dirigidas por diagnóstico; verifica validación y premio, NO sustituye hacer el recorrido con A/D.
- Durante cuerda/pera: Block, Punch y Dodge devolvieron false. Teclado F real activó bloqueo antes de ocupar cuerda; al comenzar se limpió. Soltar F + Espacio salió de la cuerda, desancló el personaje y reactivó prompts.
- Cliente: entrada16, Box10, F6. 13 modelos de estaciones; solo seis prompts de pera/cuerda (costales y esquives se usan directamente). Sin modelos de equipos retirados ni HUD de cinta/bici; el generador reemplaza por completo GymFromRepo, incluidas sus colisiones.
- Reconexión confirmó originales: Fuerza44, Velocidad36, Stamina10, Defensa5, Semi-pro, PuntosRango0, Appearance={Piel2,Cabello3,Cara1,Shorts2}. Cada premio de prueba se restauró antes de Stop. Ningún cambio al esquema/DataStore/PlayerDataService.
- Output: sin errores de scripts del juego; persisten avisos conocidos del plugin MCP y asset203785492 del plugin Rojo.

## Tiempos iniciales calculados
Energía disponible, aciertos correctos, sin desplazamientos. El tiempo real depende del ritmo; no es una medición de un jugador nuevo.

| Stat | Equipo | Minutos por primer punto |
|---|---|---:|
| Fuerza | Costal, combos completos y pausas de ~1 s entre series | ~0.34–0.37 |
| Velocidad | Pera, nivel 1 | 0.36 |
| Stamina | Cuerda, nivel 1 | 0.36 |
| Defensa | Saco doble / cuerda de esquive | ~0.33 / ~0.35 |

Cuerda/pera niveles 2: .34/.32 min; niveles 3: .30/.30 min. Fórmula: aciertos=ceil(1/(.05×periodo×(1+.1×(nivel−1)))); tiempo=preparación+aciertos×periodo. Costal: siete combos suman 1.05; saco doble: diez aciertos de .1; esquives: catorce de .075. Límite4/stat/minuto, compartido entre los dos ejercicios de Defensa. Cansado da35%; fallos no dan premio.

## Recorrido manual de Carlos
1. Play: entrada pequeña, ring y 13 puestos. Camina por bordes y pasillos; no debe haber máquinas, letreros, prompts ni paredes invisibles del antiguo cardio/fuerza.
2. Entrada→Box: 16→10; mantener F→6; soltar→10. Pelear contra NPC y terminar/salir del ring para confirmar accesos con la nueva distribución.
3. Costal: conecta combos; solo aumenta Fuerza. Pera: E, alternar clics; solo Velocidad. Cuerda: E, clic al pasar por los pies; solo Stamina.
4. En cuerda y pera, prueba F y Espacio: no debe dispararse un golpe ni esquive accidental; Espacio debe salir y permitir moverse. Q/E cambia nivel. Repite con controles táctiles.
5. Saco doble: golpear no da stat; esquivar el regreso da Defensa. En cuerda de esquive, A/D+Espacio cruzando y avanzando; cruzar sin esquive no da premio. Alternar ambos no duplica el límite.
6. Verifica topes de rango y límite por minuto jugando, sin cambiar tus stats para probarlo. Reconecta y confirma tu progreso y apariencia.

Pendientes: recorrido físico completo, móvil, aceptación visual y regresión manual de NPC. No se cierra Fase4.
