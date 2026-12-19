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

**Acentos**: solo en marcos de entradas, señales y orillas de neón, siempre desaturados.

| Entrada | Color de marco | Neón |
|---|---|---|
| Gym | Verde 58, 108, 68 | 90, 220, 120 |
| Tienda | Naranja 172, 100, 50 | 255, 160, 70 |
| Rings | Rojo 148, 48, 40 | 255, 80, 70 |
| Clasificación | Azul 50, 88, 146 | 90, 160, 255 |
| Sala VIP | Oro 176, 140, 70 | 255, 210, 110 |

## 2. Luz (la misma en todo el edificio)
- **Lámparas colgantes y de pared**: ámbar 255, 206, 157. El foco se ve en 255, 210, 150.
- **Focos del ring**: blanco cálido 255, 244, 226, para leer la pelea sin que se vea frío.
- **Ambiente y post-proceso**: Ambient algo cálido, tinte de ColorCorrection 255, 246, 234 y atmósfera beige.
- **Luces de color**: solo una PointLight suave por entrada, del color de su acento.
- **Sombras**: solo los focos del ring proyectan sombra.

## 3. Formas y detalles
- **Entradas**: arco grueso de metal pintado con base de hierro, letrero con ícono encima, orilla de neón por dentro, luz del color de la zona y un interior que se ve desde fuera. Nunca un hueco oscuro.
- **Muros**: ladrillo hasta el techo, zoclo de madera de 3 studs y moldura de latón.
- **Transición entre zonas**: siempre una puerta o un arco. El piso no cambia de golpe en medio del paso.
- **Caminos de color**: van rectos del medallón a cada puerta, no se cruzan y llevan flechas crema.

## 4. Objetos por zona
- **Lobby (plaza M2)**:
  - Al centro, el medallón con los guantes.
  - Plantas en macetas a los lados de cada arco.
  - Lockers y máquinas de bebidas pegados a los muros.
  - Bancas mirando al centro, gradas chicas y vitrina de trofeos.
  - Carteles de peleas originales, con el texto completo y nada encima.
- **Pasillo y zona de rings**: piso de duela, alfombra roja al centro, gradas de madera, ladrillo, banderines y lámparas colgantes cálidas.
- **Gym**: tapetes de hule, costales de cuero, ladrillo y lámparas ámbar.
- **Tienda**: estantes de madera con guantes, cofres sobre el mostrador y letrero naranja.
- **Clasificación**: tablero de victorias, podio 1-2-3 y trofeos de latón.
- **Sala VIP**: cuero vino, nogal, mármol oscuro, alfombra roja con borde dorado y cordón de terciopelo en la puerta.

## 5. Rendimiento
- **Repetir en vez de inventar**: se usan las mismas piezas simples (maceta, locker, banca, poste) y no modelos únicos pesados.
- **Sombras**: `CastShadow = false` en todo lo pequeño. Solo los muros grandes proyectan sombra.
- **Lo que no se ve se quita**: lo que queda detrás de los muros del lobby (la recepción vieja, la tienda vieja, los lockers y lámparas de las alas) se borra al arrancar.
- **Luces**: el lobby no debe pasar de 22.
- **LOD**: el mapa se arma por código al arrancar, así que SLIM no aplica (necesita modelos estáticos en Edit y Team Create). Lo que se usa es Roblox mismo, que simplifica a distancia las piezas simples y sin sombra, más el streaming del lugar.
