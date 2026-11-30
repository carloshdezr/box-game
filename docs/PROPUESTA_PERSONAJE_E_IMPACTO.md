# Propuesta: personaje definitivo y sensación de impacto

2026-11-30 · [claude] · **Solo propuesta. No se programó ni se construyó nada; espera el OK de Carlos.**

Leído antes de escribir: `ESTILO_BOXEADOR.md`, `CUERPOS_FASE_2.md`, `referencias/estilo-objetivo.png` y la Fase 7 de `ESTADO.md`.

![Comparación: referencia, personaje actual y cuerpos de catálogo probados en la Fase 2](referencias/propuesta-personaje/comparacion.jpg)

**Qué muestra la comparación:**
- **Referencia:** un boxeador chibi con cabeza grande, brazos y piernas redondeados con algo de músculo, camiseta sin mangas con ribete azul, vendas, guantes grandes y tenis altos.
- **Personaje actual (V2 provisional):** cuadrado y achatado, y los guantes tapan medio cuerpo.
- **Cuerpos de catálogo con más curvas (Glenn, atlético):** son realistas, no chibi.

Ninguno de los cuerpos probados se parece al objetivo.

---

## Parte A — Personaje

**Requisito de las tres formas:** que siga siendo **R15 con las mismas 15 articulaciones** (Root, Waist, Neck, hombros, codos, muñecas, caderas, rodillas, tobillos). Así las 51 animaciones (las de Mixamo convertidas y las hechas a mano) sirven sin tocarlas. Las tres cumplen.

### Forma 1 — Mejor combinación de catálogo (lo que ya se intentó, más pulido)
Buscar en el catálogo un cuerpo más redondeado y chibi, y vestirlo con ropa en capas:
- camiseta con ribete;
- shorts;
- tenis altos;
- vendas.

Todo se arma con `HumanoidDescription`, como hoy.
- **Solo con código (yo):** casi todo:
  - buscar y probar cuerpos y ropa del catálogo;
  - armar la combinación;
  - ajustar las escalas del físico;
  - limitar el tamaño de los guantes.
- **Requiere a Carlos:** aprobar (y quizá comprar con Robux) los artículos que no son gratis. Nada que subir.
- **Físico (Flaco → Bestia):** como hoy: el mismo cuerpo con 5 escalas (ancho, profundidad, alto). Se ve más ancho, no más musculoso.
- **Trabajo:** bajo, 1 o 2 sesiones.
- **Riesgo alto de quedarse corto:** ya se probó en la Fase 2. Los tenis se deformaban con las capas y ningún cuerpo de catálogo tiene la silueta chibi de la referencia. Además dependemos de artículos de terceros que pueden cambiar o desaparecer.

### Forma 2 — Avatar generado con la IA de Roblox (desde Studio)
Studio tiene una herramienta que **genera un avatar R15 completo y ya riggeado** (cuerpo, cabeza y, si se quiere, ropa) a partir de una descripción en texto. Por ejemplo: *«boxeador estilo Roblox con toque anime, cabeza grande, brazos y piernas redondeados con músculo suave, camiseta negra sin mangas con ribete azul, shorts negro y azul, tenis altos»*.

Sale como **R15 estándar**, con las mismas articulaciones, así que reutiliza las 51 animaciones.
- **Solo con código (yo):**
  - generar 2 o 3 candidatos;
  - meterlos al juego en lugar de V2;
  - conservar lo que cada jugador eligió (piel, pelo, cara, shorts) cuando se pueda.
- **Requiere a Carlos:** su **OK antes de generar**, porque cada avatar **se sube como recurso a su cuenta de Roblox**. Después, elegir el candidato que le guste.
- **Físico:**
  - Las 5 escalas de hoy funcionan igual con un cuerpo R15 generado.
  - Opcional: generar una **segunda versión musculosa** del mismo personaje para Musculoso y Bestia, y cambiar de cuerpo al llegar a ese nivel. Así crecería con músculo y no solo a lo ancho.
- **Trabajo:** medio, 2 o 3 sesiones con las pruebas.
- **Riesgo medio:**
  - La calidad y el parecido a la referencia no se pueden saber hasta generarlo.
  - Se describe con texto, no con la imagen.
  - Si la ropa sale «pegada» al cuerpo, el creador de apariencia tendría menos opciones (por ejemplo, el color de los shorts). Para evitarlo hay un modo que genera solo el cuerpo y la ropa se le pone aparte.

### Forma 3 — Modelo hecho a medida (encargo a un modelador 3D)
Un modelador hace el personaje en Blender con la plantilla R15 de Roblox, siguiendo la imagen de referencia:
- 2 o 3 versiones de musculatura (flaco, marcado, bestia);
- jaulas para que le queden la ropa en capas y los tenis.

Studio lo convierte en avatar R15 con su herramienta de rigging automático, y yo lo conecto al juego.
- **Solo con código (yo):**
  - preparar el documento de encargo (medidas R15, poses y lista de piezas);
  - riggear y probar el modelo cuando llegue;
  - conectarlo al juego y al físico;
  - probarlo con las 51 animaciones.
- **Requiere a Carlos:**
  - **conseguir al modelador y pagarle** (en la Fase 7 decía «mandado a hacer o generado en 3D»; un encargo así suele costar entre 50 y 300 dólares);
  - **subir los modelos y texturas** con su cuenta.
- **Físico:** el mejor de los tres. Cada nivel puede tener su propia musculatura, más las escalas intermedias.
- **Trabajo:** alto. De mi lado son 2 o 3 sesiones; en total, 1 a 3 semanas de espera por el modelador.
- **Riesgo bajo** de que no se parezca: el modelador trabaja con la referencia. El riesgo está en el costo y en los tiempos.

### Recomendación: **Forma 2**, con la Forma 3 de respaldo
- Es la única que **puede acercarse a la referencia sin gastar dinero ni esperar semanas**, y sigue siendo R15 con las mismas articulaciones.
- La Forma 1 ya se probó y se quedó corta.
- Antes de cambiar nada en el juego, generaría **2 o 3 candidatos como maqueta** y te mandaría capturas del frente, del lado y en guardia con nuestras animaciones. Tú eliges uno o los descartas.
- Si ninguno convence, se pasa a la Forma 3 con el documento de encargo ya listo, y lo generado sirve como referencia para el modelador.
- No incluyo una maqueta de las Formas 2 y 3 porque hacerla ya sería construir: generar un avatar sube un recurso a tu cuenta. Es lo primero que haría tras tu OK.

---

## Parte B — Sensación de impacto (se puede hacer ya, sin cambiar el personaje)

**Qué hay hoy:**
- **Contra el saco** sí hay pausa (hitstop), temblor de cámara, chispas y sonido.
- **Contra el NPC (o un jugador), quien pega no siente nada:**
  - Ni pausa ni temblor: esos efectos solo se activan contra el saco.
  - El que recibe sí tiene sonido, destello y su animación de golpe recibido, pero solo él siente su temblor de cámara.
  - Nadie se mueve hacia atrás.
  - El contragolpe no tiene sonido propio.

Eso explica buena parte de por qué no se siente como UBG o Boxing Beta.

**Propuesta:** un efecto de impacto común para cualquier golpe que conecte con un peleador, tanto en quien pega como en quien recibe. Todo iría en `Config/Combat.lua → Impact`, una línea por efecto. Tres tipos: **Ligero** (jab, recto, gancho), **Pesado** (uppercut y golpe pesado) y **Contra** (contragolpe). Bloqueado tiene su propia versión suave.

| # | Efecto | Valores propuestos (una línea en Config) | Qué hace | Riesgo de que se vea exagerado |
|---|---|---|---|---|
| 1 | **Pausa al conectar** | `Hitstop = { Ligero = 0.04, Pesado = 0.08, Contra = 0.11, Bloqueado = 0.02 }` (segundos) | Congela un instante la animación del que pega y la del que recibe. | **Medio.** Arriba de 0.1 s se siente trabado, y con dos jugadores reales puede sentirse como lag. Lo dejaría corto y solo en la animación, sin detener el movimiento. |
| 2 | **Temblor de cámara según el daño** | `Shake = { Base = 0.25, PorDano = 0.1, Max = 1.6, Segundos = 0.14 }` (grados; quien recibe siente el 100 %, quien pega el `ShakeAtacante = 0.5`) | El temblor crece con el daño real del golpe (pesado y contragolpe tiemblan más). | **Alto si se sube.** Marea, sobre todo en celular. Dejaría un tope (`Max`) y una opción para apagarlo más adelante. |
| 3 | **Sonidos distintos** | `Sonidos = { Ligero = "…", Pesado = "…", Contra = "…", Bloqueado = "…" }` y `VariacionTono = 0.08` | Golpe seco para el ligero, golpe grave para el pesado y un golpe más fuerte con un «remate» para el contragolpe. El tono varía un poco para que no se repita. | **Bajo.** El riesgo es que el volumen sea muy alto o que se repita; se ajusta en la misma línea. Buscaría sonidos gratis en la Creator Store y te los listaría antes. |
| 4 | **Destellos y chispas en el punto de impacto** | `Chispas = { Ligero = 8, Pesado = 18, Contra = 26 }`, `Colores = { Ligero = blanco-amarillo, Pesado = naranja, Contra = dorado }`, `Anillo = { Contra = true }` | Chispas y un destello en el guante del que pega, justo donde toca. El contragolpe agrega un anillo que se expande. | **Medio.** Demasiadas partículas tapan la animación y ensucian la pelea. Con números bajos se ve bien. |
| 5 | **El rival se mueve un poco al recibir** | `Empuje = { Ligero = 0.3, Pesado = 0.8, Contra = 1.0, Bloqueado = 0.2 }` (studs) y `EmpujeSegundos = 0.12` | Lo empuja hacia atrás, en la dirección del golpe, con arranque rápido y frenado suave (como el esquive), además de su animación de golpe recibido. | **Medio-alto.** Si es mucho, saca al rival del alcance y corta los combos; también puede pegarlo a las cuerdas. Con dos jugadores, el empuje hay que mandarlo al cliente del que recibe y puede verse con un pequeño retraso. Valores bajos y probarlo con el NPC primero. |

**Cómo se aplicaría:**
- El servidor sigue decidiendo si el golpe conecta y cuánto daño hace, y marca el tipo (ligero, pesado, contra o bloqueado).
- Cada cliente dibuja los efectos 1 a 4.
- El empuje (5) lo aplica:
  - el servidor, en el NPC;
  - el cliente del que recibe, si es un jugador (igual que el esquive).
- El saco seguiría con sus efectos actuales, leyendo los mismos valores de `Impact` para que todo se sienta igual.
- **Trabajo:** bajo, 1 sesión con pruebas contra el NPC. No toca el personaje ni las animaciones.

---

## Lo que necesito que decidas
1. **Parte A:** ¿Forma 2 (generar 2 o 3 candidatos como maqueta, que se suben a tu cuenta), Forma 1 o Forma 3?
2. **Parte B:** ¿la hago ya con estos valores? ¿Quitas o cambias alguno de los 5 efectos?
3. **Sonidos:** ¿busco y te propongo sonidos de la Creator Store, o ya tienes unos que te gusten?
