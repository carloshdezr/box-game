# Guía de estilo del mapa (un solo edificio)

La referencia es [estilo-gym-objetivo.png](referencias/estilo-gym-objetivo.png), un club de box viejo con ladrillo, madera, hierro negro y lámparas cálidas. Las reglas de la skill `arte-roblox` siguen vigentes: nada de plástico liso en superficies grandes y colores sucios en vez de puros. Esta guía vale para **todas** las zonas: lobby, pasillo, zona de rings, gym, sala VIP y tienda. Todas deben sentirse como el mismo lugar.

Los valores viven en `src/ReplicatedStorage/Config/Art.lua` (Ambiente) y `Config/Plaza.lua` (lobby). Se cambian ahí, no a mano en Studio.

## 1. Paleta (la única)
| Uso | Color (RGB) | Material |
|---|---|---|
| Muros | Ladrillo viejo 154, 86, 62 | Brick + `LadrilloViejo` |
| Pisos de paso (lobby, pasillo, zona de rings) | Duela 139, 102, 83 | WoodPlanks + `DuelaMadera` |
| Zoclos, bancas, mostradores | Madera oscura 92, 62, 44 | Wood |
| Vigas, postes, marcos, techo | Hierro 43, 38, 36 | Metal |
| Remates, barandales, trofeos | Latón 196, 150, 82 | Metal |
| Tapetes de entrenamiento | Hule 70, 66, 64 | Rubber + `HuleGym` |
| Pasillo central | Alfombra 128, 56, 48 | Rubber |

Las piezas grandes nunca usan blanco puro ni gris frío. El blanco del ring es crema (214, 208, 196).

**Color fuerte**: solo en letreros (placa con ícono) y en la luz de cada entrada. Muros, marcos y pisos se quedan en la paleta: nada de arcos ni marcos pintados de colores. La única excepción es el marco dorado de la sala VIP (oro 214, 170, 84).

| Letrero / luz | Color |
|---|---|
| Rings | 255, 86, 70 |
| Tienda | 255, 160, 70 |
| Gym | 90, 220, 120 |
| Sala VIP | 255, 210, 110 |
| Tableros (Victorias, Rango, Fuerza) | azul 52, 102, 172 · naranja 196, 112, 50 · rojo 168, 52, 44 |

## 2. Luz (la misma en todo el edificio)
- **Lámparas colgantes y de pared**: ámbar 255, 206, 157. El foco se ve en 255, 210, 150.
- **Focos del ring**: blanco cálido 255, 244, 226, para leer la pelea sin que se vea frío.
- **Ambiente y post-proceso**: los de la versión 8a5d19f (`Config/Lighting.lua`); lo cálido lo ponen las lámparas, el ladrillo y la duela.
- **Luces de color**: solo una PointLight suave por entrada, del color de su letrero.
- **Sombras**: solo los focos del ring proyectan sombra.

## 3. Formas y detalles
- **Entradas**: marco grueso de madera oscura o hierro con base de hierro, letrero con ícono encima y la luz del color de la zona. Nunca un hueco oscuro.
- **Muros**: ladrillo hasta el techo, zoclo de madera de 3 studs y moldura de latón.
- **Transición entre zonas**: siempre una puerta o un arco. El piso no cambia de golpe en medio del paso.
- **Piso**: sin flechas ni caminos de colores. Como mucho, una alfombra sencilla del spawn a la entrada de los rings.

## 4. Objetos por zona
- **Lobby** ([plano final](propuestas-codex/plano-final.png)): plaza compacta, nada a más de ~25 studs del spawn.
  - El spawn mira de frente al arco de los rings.
  - Pared izquierda: 3 tableros altos de clasificación con el top 3 en oro, plata y bronce.
  - Lado derecho: puesto abierto de la tienda con toldo de lona, mostrador, las 3 cajas a la vista, tendero y repisas con guantes.
  - Gym y sala VIP: puertas a los lados, más atrás.
  - Pared sur: lockers, máquinas de bebidas, vitrina de trofeos, banca y carteles de peleas originales, con el texto completo y nada encima.
- **Pasillo y zona de rings**: piso de duela, alfombra roja al centro, gradas de madera, ladrillo, banderines y lámparas colgantes cálidas.
- **Gym**: tapetes de hule, costales de cuero, ladrillo y lámparas ámbar.
- **Sala VIP**: cuero vino, nogal, mármol oscuro, alfombra roja con borde dorado y cordón de terciopelo en la puerta.

## 5. Rendimiento
- **Repetir en vez de inventar**: se usan las mismas piezas simples (maceta, locker, banca, poste) y no modelos únicos pesados.
- **Sombras**: `CastShadow = false` en todo lo pequeño. Solo los muros grandes proyectan sombra.
- **Lo que no se ve se quita**: lo que queda detrás de los muros del lobby (todo el lobby viejo fuera de la plaza) se borra al arrancar.
- **Luces**: el lobby no debe pasar de 22.
- **LOD**: el mapa se arma por código al arrancar, así que SLIM no aplica (necesita modelos estáticos en Edit y Team Create). Lo que se usa es Roblox mismo, que simplifica a distancia las piezas simples y sin sombra, más el streaming del lugar.
