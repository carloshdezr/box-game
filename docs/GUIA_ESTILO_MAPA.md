# Guía de estilo del mapa (un solo edificio)

**Estilo claro (2026-12-19, aprobado por Carlos).** Las referencias de estilo son [ref-graficos-lobby.png](referencias/ref-graficos-lobby.png) y [ref-graficos-pelea.png](referencias/ref-graficos-pelea.png). De ese juego solo se toma el estilo: interiores limpios y brillantes, paredes blancas, pisos oscuros que contrastan y acentos de neón. No se copia nada más. El club de ladrillo anterior queda en la historia de git (versión 05eacba) y vuelve si se pone `Config/Art.Claro.Enabled = false`.

Las reglas de la skill `arte-roblox` siguen vigentes: nada de plástico liso en superficies grandes y medir el rendimiento. Esta guía vale para **todas** las zonas (lobby, pasillo, zona de rings, gym, sala VIP y tienda), que deben sentirse como el mismo lugar.

Los valores viven en `src/ReplicatedStorage/Config/Art.lua` (`Claro` y `Ambiente`), `Config/Lighting.lua` y `Config/Plaza.lua` (lobby). Los aplica `Services/EstiloClaroPass.lua`, la última pasada al arrancar. Se cambian ahí, no a mano en Studio.

## 1. Paleta (la única)
| Uso | Color (RGB) | Material |
|---|---|---|
| Muros (todo lo que era ladrillo) | Blanco gris 232, 235, 240 | Plaster |
| Pisos de madera grandes (lobby, pasillo, rings) | Duela oscura 66, 58, 56 | WoodPlanks + `DuelaMadera` |
| Zoclos y molduras | Gris grafito 62, 68, 80 | Metal |
| Techo | Gris claro 196, 202, 212 | el suyo |
| Vigas | Gris metal 120, 128, 140 | Metal |
| Muro de los tableros | Gris oscuro 44, 48, 58 | Metal |
| Tapetes del gym | Hule 70, 66, 64 | Rubber + `HuleGym` |
| Pasillo central | Alfombra 128, 56, 48 | Rubber |

**Rings:**

| Pieza | Color (RGB) | Material |
|---|---|---|
| Lona | Coral 198, 74, 82 | Fabric |
| Círculo del logo | Azul marino 26, 34, 62 | — |
| Cuerdas lado jugador (+X/+Z) | Neón rojo 255, 60, 84 | Neon, 0.22 de grueso |
| Cuerdas lado rival (−X/−Z) | Neón azul 56, 176, 255 | Neon |
| Postes y tapas | Acero claro 206, 212, 222, reflejo 0.25 | Metal |
| Plataforma | Azul noche 34, 40, 58 | Metal |
| Franja de la base (arriba y abajo) | Neón cian 80, 200, 255 | Neon, sin luz |

**Neón y letreros.** El neón es el acento de color y nunca va en superficies grandes.

| Letrero / luz | Color |
|---|---|
| Rings | 255, 86, 70 |
| Tienda | 255, 160, 70 |
| Gym | 90, 220, 120 |
| Sala VIP | 255, 210, 110, con puertas dobles de madera oscura 40, 22, 16 y molduras doradas |
| Tableros: Victorias, Rango, Fuerza | Neón verde 70, 255, 120 · amarillo 255, 214, 60 · rojo 255, 64, 84, sobre marco grafito, con una PointLight propia del mismo color |

**Cajas:**

| Caja | Color (RGB) |
|---|---|
| Básica | Plata y negro |
| Campeón | Oro y vino |
| Leyenda | Rojo oscuro: cuerpo 56, 12, 16, filo 176, 32, 40 y color de la caja 178, 30, 40. Nada de rosa. |

## 2. Luz (la misma en todo el edificio)
- **Lámparas**: luz clara 255, 238, 218 y foco 255, 242, 226. Antes eran ámbar.
- **Focos del ring**: blanco 255, 244, 226. Solo ellos proyectan sombra.
- **Ambiente**: 170, 176, 190, y ColorShift_Top 255, 244, 232.
- **Bloom suave** (Intensity 0.55, Size 22, Threshold 1.35): hace brillar el neón sin quemar las paredes blancas.
- **ColorCorrection**: brillo +0.02, contraste +0.1, saturación +0.1 y tinte casi neutro 252, 253, 255.
- **Luces de color**: una PointLight por entrada y una por tablero, que reemplaza al foco viejo, así que el total no sube.

## 3. Formas y detalles
- **Entradas**: marco grueso de madera oscura o hierro con base de hierro, letrero con ícono encima y la luz del color de la zona. Nunca un hueco oscuro.
- **Muros**: blancos hasta el techo, zoclo grafito de 3 studs y moldura.
- **Transición entre zonas**: siempre una puerta o un arco. El piso no cambia de golpe en medio del paso.
- **Piso**: sin flechas ni caminos de colores. Como mucho, una alfombra sencilla del spawn a la entrada de los rings.

## 4. Objetos por zona
- **Lobby** ([plano final](propuestas-codex/plano-final.png)): plaza compacta, nada a más de ~25 studs del spawn.
  - El spawn mira de frente al arco de los rings.
  - Pared izquierda: 3 tableros altos de clasificación con el top 3 en oro, plata y bronce.
  - Lado derecho: puesto abierto de la tienda con toldo de lona, mostrador, las 3 cajas a la vista, tendero y repisas con guantes.
  - Gym y sala VIP: puertas a los lados, más atrás.
  - Pared sur: lockers, máquinas de bebidas, vitrina de trofeos, banca y carteles de peleas originales, con el texto completo y nada encima.
- **Pasillo y zona de rings**: piso de duela oscura, alfombra roja al centro, gradas de madera, paredes blancas, banderines y lámparas colgantes de luz clara. Los rings llevan cuerdas de neón.
- **Gym**: tapetes de hule, costales de cuero, paredes blancas y lámparas de luz clara.
- **Sala VIP**: cuero vino, nogal, mármol oscuro, alfombra roja con borde dorado y cordón de terciopelo en la puerta.

## 5. Rendimiento
- **Repetir en vez de inventar**: se usan las mismas piezas simples (maceta, locker, banca, poste) y no modelos únicos pesados.
- **Sombras**: `CastShadow = false` en todo lo pequeño. Solo los muros grandes proyectan sombra.
- **Lo que no se ve se quita**: lo que queda detrás de los muros del lobby (todo el lobby viejo fuera de la plaza) se borra al arrancar.
- **Luces**: el lobby no debe pasar de 22 y el lugar entero no debe pasar de 121 (medido el 2026-12-19).
- **Medición del 2026-12-19** (Play, en el lobby):
  - PC: 60.0 FPS y 55.8 en el 5 % peor. Antes del estilo claro: 59.8 y 55.7.
  - Celular simulado: 60.0 y 56.3.
  - 121 luces y 1,187 piezas con sombra (antes 1,283).
- **LOD**: el mapa se arma por código al arrancar, así que SLIM no aplica (necesita modelos estáticos en Edit y Team Create). Lo que se usa es Roblox mismo, que simplifica a distancia las piezas simples y sin sombra, más el streaming del lugar.
