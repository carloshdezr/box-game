# Opciones para el salto visual (2026-12-13)

Nada de esto está aplicado al juego. Es para que Carlos elija.

---

## 1. VFX de anime para el combate

### Cinco opciones de la Creator Store

![Opciones](capturas/vfx/opciones-vfx.jpg)

Los cinco paquetes son de pago. La herramienta no puede insertar ni abrir un paquete de pago antes de comprarlo, así que **no pude revisar sus scripts por dentro**. Lo de la tabla sale de la descripción de cada autor.

**Licencia.** Todo lo que se compra o se toma de la Creator Store se puede usar dentro de juegos de Roblox, gratis o de pago, pero no revenderse como paquete. Las cinco opciones son obras propias de su autor y no usan personajes ni nombres de otros juegos.

| # | Paquete | Precio | Qué trae para box | Scripts | Enlace |
|---|---|---|---|---|---|
| 1 | **500+ Anime Combat VFX Asset Pack** (frchrono) | US$14.99 | 564 efectos: golpe, parada, choque, bloqueo, rotura de guardia, carrera, golpe al piso, carga y ultimates. Emisores con nombre claro, fáciles de recolorear y escalar. | El autor no dice | https://create.roblox.com/store/asset/135521585951544 |
| 2 | **Anime VFX Pack: Aura, Beam, Slash, Charge, Impact** (Lukami_th) | US$5.99 | 28 efectos: impactos, ondas de choque, cortes, auras de carga y líneas de velocidad. Un ParticleEmitter por efecto, sin personajes ni nombres de otros juegos. | **Cero scripts** (lo dice el autor) | https://create.roblox.com/store/asset/139076613971789 |
| 3 | **[1500+] Ultimate VFX Pack: Anime Combat** (Tinker_RBXL) | US$11.99 | 15 golpes, 7 impactos, 366 mallas de onda de choque, 46 cortes, anillos y destellos. 580 efectos que se animan solos. | No necesita scripts para verse | https://create.roblox.com/store/asset/80874055496400 |
| 4 | **50+ Combat VFX Asset Pack** (Vexyron_PluginDev) | US$4.99 | 50 efectos de energía, ondas de choque y rayos. | El autor no dice | https://create.roblox.com/store/asset/134835757930541 |
| 5 | **Ultimate Combat VFX Mega Pack** (Revbuilds) | US$3.99 | Partículas, flipbooks estilizados, impactos y auras. Descripción muy general. | El autor no dice | https://create.roblox.com/store/asset/81780089223264 |

**Recomendación**:
- La **opción 2** es la más segura y barata para empezar: sin scripts, sin nombres de otros juegos, y los impactos y ondas que trae son justo los cuatro momentos de la pelea.
- La **opción 1** es la más completa para box. Tiene parada, bloqueo y rotura de guardia, que encajan con la esquiva, el bloqueo y el contragolpe del juego.
- Si compras alguno, lo reviso por dentro (scripts y texturas) antes de usarlo, igual que los gratuitos.

### Paquetes gratuitos revisados

| Paquete | Resultado |
|---|---|
| 133060042063817 «Impact Punch Particles» | ❌ **Puerta trasera.** Un ModuleScript con firma falsa de Quenty decodifica valores escondidos y hace `require` de código externo. Borrado. |
| 81303707279833 «Punch VFX Combat Impact» | ❌ Trae una ventana falsa de «CoreValidation» con caja de texto y botón (patrón de estafa). Borrado. |
| 18181615152 «VFX Anime roblox pack» | ❌ No es un paquete de VFX: es una herramienta («Orb of Power») con RemoteEvent. Borrado. |
| 13295712552 «Anime VFX Pack» | ⚠️ Sin código peligroso: 29 scripts de 1 a 8 líneas que solo repiten el efecto en la vitrina. Pero es una recopilación con nombres de otros juegos y animes («Genshin pack», «Jajanken», «Diable Jambe», «Buso»), así que su origen no está claro. **No lo recomiendo** para el juego. |

Ninguno quedó en el lugar: los cuatro se insertaron en ServerStorage solo para revisarlos y se borraron.

### Prueba en el ring: efecto actual contra el paquete gratuito

Golpe ligero, pesado, contragolpe y KO, en el mismo punto y con la misma cámara.

![Actual contra paquete gratuito](capturas/vfx/prueba-ring-actual-vs-paquete.jpg)

- **El efecto actual** dura tan poco (0.2 a 0.3 s) que hubo que repetirlo para poder capturarlo:
  - Ligero y pesado: un aro fino y chispitas.
  - Contragolpe y KO: el cuadro de impacto en blanco y negro con líneas.
  - Es limpio, pero en el golpe pesado casi no se nota.
- **El paquete gratuito** se ve más espectacular, pero:
  - Es el estilo de resplandor lechoso que se acaba de quitar (nubes blancas y luz que tapa a los personajes).
  - Viene pensado para escenas más grandes: en el pesado y el KO tapa a los dos boxeadores.
  - Con su licencia dudosa, no es el camino.
- **Conclusión**:
  - Lo que falta en lo actual es más presencia en el golpe pesado y el contragolpe: una onda más grande y un destello dibujado con borde.
  - Eso lo da un paquete con texturas dibujadas (opción 2 o 1), usado a escala de box y en los colores del juego.

---

## 2. Sala de prueba de sonidos

**Cómo usarla.**
- Dale Play en Studio y presiona **F7**.
- Las teclas **1 a 0** tocan los 10 candidatos y **R** toca el sonido actual del juego para comparar.
- Solo funciona en Studio: en el juego publicado el script no hace nada (`SalaSonidos.client.lua`).

![Sala de sonidos](capturas/vfx/sala-sonidos.jpg)

**Cómo se eligieron.**
- Busqué en la Creator Store y medí 24 candidatos con un analizador de audio de Roblox: pico de volumen y graves (menos de 250 Hz) contra agudos (más de 3 kHz).
- Quedaron los 10 más graves y fuertes.
- En la sala todos tienen el volumen igualado al mismo pico, así se comparan por cuerpo y no por volumen.
- Descarté los que parecen copiados de otros juegos («Kiryu Punch», «battle_se_yagami»).

| Tecla | Sonido | ID | Duración | Graves ÷ agudos |
|---|---|---|---|---|
| 1 | Audioheavyfist | 101185156757136 | 0.82 s | 120 |
| 2 | body_slam03 | 125838388011764 | 0.65 s | 222 |
| 3 | Punch 10 | 18363871750 | 0.84 s | 124 |
| 4 | punch1 | 113828106042161 | 0.60 s | 84 |
| 5 | H360's body hit | 86704338052173 | 0.31 s | 78 |
| 6 | hit_body01 | 96268858305059 | 0.31 s | 73 |
| 7 | THUD3 | 123087173903285 | 0.89 s | muy alto: casi solo graves (puede sonar apagado) |
| 8 | Hit 4 | 220025741 | 0.29 s | 36 |
| 9 | Body Impact 4 (Pro Sound Effects, con licencia de Roblox) | 9113525643 | 1.49 s | 2571 |
| 0 | UpperCutSuccess | 104105059797562 | 1.33 s | 125 |
| R | **Actual:** Heavy punch impact #3 | 82235785832022 | 1.00 s | 58 |

Los 11 cargan bien en el juego. Cuando elijas, dime la tecla y lo pongo en `Config/Combat.lua → GolpeConectado`.

---

## 3. Por qué la escena se ve «pesada»

![Escena actual](capturas/vfx/escena-actual-5-vistas.jpg)

**Lo que hay hoy** (medido en Play):

| Qué | Cantidad | Comentario |
|---|---|---|
| Piezas en total | 3,069 | El gym sólo tiene 2,238 |
| Gradas | 472 piezas | La pieza más grande del gym. Es fondo, pero se ve llena de cubos de colores. |
| Paredes, techo y edificio | 209 + 194 + 343 | El techo tiene 44 luces |
| Banderines | 161 piezas | Líneas de color cruzando todo el techo |
| Estaciones de entrenamiento | 15, de 41 a 50 piezas | Cada una con 3 letreros |
| Letreros (SurfaceGui) | 177 | Más 20 letreros flotantes. Texto por todos lados. |
| Luces | 91 | **40 con sombra**: 5 por ring × 8 rings |
| Piezas de neón | 121 | |
| Rings | 8 idénticos | Todos se ven a la vez desde el pasillo |
| Muñecos de personajes candidatos | 6 en workspace | C, D, E, A, B y otro para animación. Revisar si siguen haciendo falta. |
| Superficies grandes muy saturadas | 103 de 505 (20 %) | Sobre todo azul (45), magenta (25) y rojo (19) |

**Qué la hace pesada**, de más a menos:
1. **Demasiados colores fuertes a la vez.** Azul de gradas y cuerdas, rojo de tapetes y alfombra, amarillo de logos, magenta de letreros, público en camisas primarias. El ojo no sabe dónde mirar y los personajes no resaltan.
2. **Texto en todas partes.** 177 letreros, 3 por estación, carteles y pósters. Visto de lejos es ruido.
3. **Repetición.** 8 rings iguales, 15 estaciones iguales y gradas llenas de cubos. Mucho detalle del mismo tamaño compitiendo.
4. **Fondo tan brillante como el primer plano.** Gradas, banderines y techo tienen el mismo contraste que los boxeadores.
5. **Rendimiento.** 40 luces con sombra y 3,000 piezas: el celular da 60 fps, pero con poco margen si se suman efectos.

**Cómo simplificar sin perder estilo** (no aplicado):

| # | Cambio | Efecto esperado | Esfuerzo |
|---|---|---|---|
| A | **Paleta de 3 colores más neutros.** Ladrillo, madera y concreto en tonos medios. Rojo como único acento: rings y botones. Dorado solo en la interfaz. Gradas y público en tonos apagados y más oscuros. | Los personajes y los rings resaltan. Es el cambio que más se nota. | Bajo (colores en Config/Gym) |
| B | **Fondo más oscuro y sin detalle.** Bajar brillo y saturación de gradas, techo y banderines. Quitar la mitad de los banderines. | Primer plano claro y fondo que «se va» | Bajo |
| C | **Menos letreros.** De 177 a unos 40: uno por estación (ícono más nombre corto), número de ring y destinos. Quitar los letreros repetidos. | Menos ruido visual, lectura más rápida | Medio |
| D | **Sombras solo en el ring donde estás.** Encender las sombras del ring en uso (5 luces) en vez de las 40. | Mismo look de cerca, más fps en celular | Bajo |
| E | **Rings lejanos más simples.** Esconder detalles (escalones, cuerdas extra, letreros) de los rings a más de 60 studs, o separar la sala con muros bajos para no ver los 8 juntos. | Menos repetición y menos piezas en pantalla | Medio |
| F | **Un material por zona en el piso.** Quitar o volver oscura la alfombra roja del pasillo. | Piso tranquilo, los tapetes de rings y estaciones resaltan | Bajo |
| G | **Archivar los 6 muñecos candidatos** del workspace si ya no se usan (ver memoria del proyecto: C archivado; low-poly, D y E para archivar). | Menos piezas y nada raro a la vista | Bajo |

Orden sugerido: **A + B + D** primero (rápidos y los más notables), luego C y E. Antes de cada uno tomaría capturas antes y después.

---

## 4. Personaje

El brief para contratar a un modelador está en [ENCARGO_PERSONAJE.md](ENCARGO_PERSONAJE.md), listo para copiar y mandar.

---

## Aplicado el 2026-12-14 (sin gastar dinero)

**Efectos propios** (en lugar de los paquetes de pago): 5 hojas flipbook dibujadas por código (`tools/vfx/flipbooks.py`), en blanco con contorno, teñidas por golpe y por color del guante.

![Hojas](capturas/vfx/vfx-propios-hojas.jpg)

![Antes y después](capturas/vfx/vfx-propios-antes-despues.jpg)

- Ligero: rayos y chispas chicos.
- Pesado: rayos, onda del color del guante, chispas y corte de aire al lanzar.
- Contragolpe: lo mismo con doble onda.
- KO: estrella, onda y chispas.

La cámara de estas capturas está muy cerca (FOV 45). En la cámara normal de pelea los efectos se ven más chicos que aquí.

**Escena**: se aplicaron **A** (paleta de 3 colores), **B** (fondo oscuro y mitad de banderines), **C** (de 197 a 88 letreros) y **D** (sombras solo en tu ring: máximo 5 luces). E, F y G siguen sin aplicar.

![Escena antes y después](capturas/vfx/escena-antes-despues.jpg)

iPhone 17 Pro simulado: 60 fps en lobby y en pelea.
