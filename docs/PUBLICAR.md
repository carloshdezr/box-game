# Al publicar: animaciones, monetización y servidores privados

## Animaciones antes de la prueba publicada

- [x] Preparar y revisar en Studio las 240 secuencias. [Inventario y medición](SUBIR_ANIMACIONES.md) · [196 subidas previstas](LOTE_ANIMACIONES.csv).
- [ ] Obtener el OK de Carlos antes de crear assets. Registrar las operaciones y los IDs de zToT1x. No guardar llaves en el repositorio.
- [ ] Completar los 48 movimientos para los cinco físicos, verificar carga y precarga con IDs permanentes.
- [ ] Tras los controles de prueba privada de abajo, Carlos publica la versión de prueba. Validar desde Roblox fuera de Studio, con capturas de guardia, desplazamiento, golpes, esquives, gym, KO, festejos y entradas. Revisar también el cambio de físico.

## Obligatorio antes de publicar · prueba privada

- [ ] Poner `OwnerTestEnabled = false` en `src/ReplicatedStorage/Config/Persistence.lua`, sincronizar y verificar el interruptor en Studio antes de publicar.
- [ ] Confirmar que `StoreName` apunta al almacén normal y nunca a `BoxStudioOwner_v1`. No migrar la copia ni sus premios. Verificar en una sesión nueva que no se fuerza VIP ni premium.

En Studio, solo para zToT1x en el lugar de pruebas, el modo copia una vez su perfil normal en `BoxStudioOwner_v1`. Los cambios de esa copia no pasan al perfil normal al apagar el interruptor. Los modos de diagnóstico en memoria tienen prioridad.

Box V1 ya tiene los [15 IDs configurados](IDS_ROBUX.md). No volver a crearlos. Los apartados 1 y 2 son de referencia para otra experiencia. Antes de publicar Box V1, revisar el apartado 3.

## 1. Developer Products (compras que se pueden repetir)
Ruta: Creator Hub → tu experiencia → **Monetización → Developer Products → Crear**.

1. Crea cada producto con **este nombre y este precio**. Los precios que muestra la tienda están en `Config/Monetizacion.lua` y deben coincidir.

   | Nombre sugerido | R$ | Dónde va el ID |
   |---|---|---|
   | x2 Monedas (15 min) | 25 | `Products.MonedasX2.ProductId` |
   | x2 Entrenamiento (15 min) | 29 | `Products.EntrenoX2.ProductId` |
   | Porra: Aplausos | 5 | `Products.PorraAplausos.ProductId` |
   | Porra: Confeti | 10 | `Products.PorraConfeti.ProductId` |
   | Porra: Lluvia de oro | 15 | `Products.PorraOro.ProductId` |
   | Festejo Patada giratoria | 25 | `Products.FestejoPatada.ProductId` |
   | Festejo Mortal atrás | 39 | `Products.FestejoMortal.ProductId` |
   | Festejo Breakdance | 39 | `Products.FestejoBreakdance.ProductId` |
   | Festejo Giro de cabeza | 49 | `Products.FestejoGiro.ProductId` |
   | Título y color del nombre | 29 | `Products.TituloColor.ProductId` |
   | Pase de temporada premium (T1) | 399 | `Products.PaseTemporada.ProductId` |
   | Caja Campeón | 99 | `Config/Cosmetics.lua` → `Crates` → `campeon.ProductId` |
   | Caja Leyenda | 249 | `Config/Cosmetics.lua` → `Crates` → `leyenda.ProductId` |

2. Copia el **ID** de cada producto (número largo) y pásaselo a la IA, que lo pondrá en el archivo indicado.

## 2. Game Passes (para siempre)
Ruta: **Monetización → Passes → Crear un pase**. Cada pase necesita una imagen cuadrada; se puede usar una captura del juego.

| Nombre | R$ | Dónde va el ID |
|---|---|---|
| VIP | 199 | `Config/Monetizacion.lua` → `Passes.VIP.GamePassId` |
| x2 Monedas para siempre | 249 | `Passes.MonedasX2.GamePassId` |

Después de crear el pase, actívalo en **Sale → On sale** y pon el precio.

## 3. Antes de abrir la venta
- **Cuestionario de madurez** (Creator Hub → Audiencia → Cuestionario): declara que hay **objetos aleatorios pagados** (las cajas de Robux y la caja básica, porque las monedas también se consiguen con Robux).
- **Prueba de países:** en Studio, *Test → Player Emulator*.
  1. Activa el perfil de prueba, elige una región y marca ArePaidRandomItemsRestricted. Comprueba que esté activo, ya que cambiar la región puede dejarlo desmarcado.
  2. Comprueba que en TIENDA → CAJAS no aparece ninguna caja y sale el aviso «no están disponibles en tu región».
  3. Comprueba que OFERTAS, PASES y TEMPORADA siguen funcionando.
- **Prueba de compra:** en Studio las compras son de prueba y no cobran. Compra un producto de cada tipo y revisa que llegue una sola vez.

## 4. Servidores privados
Ruta: Creator Hub → tu experiencia → **Monetización → Servidores privados** (en inglés, *Private Servers*).
1. Actívalos.
2. Elige el precio mensual:
   - **Gratis (0 R$):** cualquiera puede crear uno para jugar con amigos. No deja dinero, pero ayuda a que los grupos de amigos se queden.
   - **Con precio:** por ejemplo 100 R$ al mes. Roblox lo cobra cada mes y lo puedes cambiar cuando quieras.
3. Guarda.

El juego funciona igual en un servidor privado:
- Las monedas, el pase y las compras se guardan en la misma cuenta.
- Las porras y la sala VIP también funcionan.
- La clasificación global sigue contando las victorias.

Si cambias el precio, los que ya pagaron conservan el servidor hasta que termine su mes.

## 5. Temporadas siguientes
En `Config/Monetizacion.lua` → `Season`, cambia:
- `Id`, por ejemplo `"T2"`;
- `Name` y `Theme`;
- `Starts` y `Ends`, en segundos UTC;
- las recompensas.

Además:
- Agrega los exclusivos nuevos en `Config/Cosmetics.lua` con `Pase = "T2"`.
- Crea un Developer Product nuevo para el pase premium de esa temporada, o reutiliza el mismo y cambia su nombre.

El progreso de la temporada anterior no pasa a la nueva. Los objetos que cada jugador ganó se quedan para siempre.
