# Interfaz B · Box

[Probar las ocho pantallas](index.html) · [Abrir la propuesta A](../maquetas-ui/index.html)

Usa las flechas izquierda y derecha para avanzar por las ocho vistas. También puedes tocar la barra inferior, cambiar de guante en Equipo o seguir Práctica → VS → Saltar. Es una propuesta HTML independiente. Las cifras son ilustrativas y los botones de compra y combate no ejecutan acciones en Roblox.

| Pantalla | 1440 × 810 | 844 × 390 horizontal |
| --- | --- | --- |
| Lobby | [PC](lobby_pc.png) | [Celular](lobby_celular.png) |
| Tienda | [PC](tienda_pc.png) | [Celular](tienda_celular.png) |
| Equipo | [PC](equipo_pc.png) | [Celular](equipo_celular.png) |
| Clasificación | [PC](clasificacion_pc.png) | [Celular](clasificacion_celular.png) |
| Torneos | [PC](torneos_pc.png) | [Celular](torneos_celular.png) |
| Pelea | [PC](pelea_pc.png) | [Celular](pelea_celular.png) |
| VS | [PC](vs_pc.png) | [Celular](vs_celular.png) |
| Resultado | [PC](resultado_pc.png) | [Celular](resultado_celular.png) |

## Qué cambia respecto de A

- **Identidad.** Los marcos dorados y botones redondos dejan paso a paneles de tinta con cortes diagonales. El marfil identifica texto y acciones secundarias. El turquesa marca tu lado y la selección. El rojo destaca al rival y los botones principales. Cada acción conserva una etiqueta para poder distinguirla por algo más que el color.
- **Lobby y navegación.** La fila inferior reúne las cinco secciones, siempre en el mismo orden. Pasar de tienda a equipo toma un toque en la propuesta. Si hoy hay que cerrar la tienda y abrir equipo, ahorra uno. El acceso directo a práctica también evita buscar el ring. Implementarlo exigiría respetar los controles de viaje y disponibilidad del servidor.
- **Tienda.** Tres columnas muestran caja, probabilidades, ejemplos y precio juntos. Se puede comparar el coste sin abrir tres fichas. Una versión funcional mantendría las confirmaciones de compra y el detalle completo de premios.
- **Equipo.** Tocar un guante cambia la vista ampliada en el mismo panel. Es posible comparar dos objetos con dos toques, sin cerrar la ventana entre ambos. Equipar queda separado para evitar cambios accidentales.
- **Clasificación y torneos.** La posición propia se destaca a la derecha y queda visible incluso fuera de los primeros puestos. Torneos comunica que aún no está disponible y da una salida hacia práctica.
- **Combate.** Vida y guardia comparten un borde superior con reloj central. La energía se separa de los controles. En PC se muestran teclas. En móvil el pulgar izquierdo mueve al personaje y el derecho alcanza cuatro acciones de al menos 46 px de alto. VS y resultado repiten las diagonales y reservan una acción directa para saltar o pedir revancha.

## Qué validar antes de elegir

La barra ocupa espacio en pantallas bajas y las probabilidades son el texto más pequeño. Conviene probar su lectura en teléfono real y contar toques y errores antes de adoptar la propuesta. La maqueta reutiliza escenarios, guantes, retrato y fuente de A para comparar el diseño. El lobby de fondo corresponde a esa maqueta. El rival de VS es una variante del mismo retrato.

Para reproducir las capturas con Playwright y Chrome instalados, ejecutar `node render.cjs` desde esta carpeta. El script recorre las rutas, espera fuentes e imágenes y comprueba los límites de títulos, botones y navegación.
