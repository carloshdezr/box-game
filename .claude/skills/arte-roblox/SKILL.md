---
name: arte-roblox
description: Úsala SIEMPRE que toques algo visual del juego de boxeo (mapa, decoración, estaciones, ring, iluminación, interfaz, íconos, letreros). Evita el look de "plástico/juguete genérico" y define cómo conseguir arte propio.
---

# Dirección de arte del juego de boxeo

El dueño se queja de que todo se ve "de plástico, de juguete y genérico". La causa casi siempre es: todo hecho con Parts lisas en SmoothPlastic, colores saturados planos, sin texturas, luz plana y UI hecha solo con cajas. Esta skill son reglas obligatorias para cualquier cambio visual.

## 1. Materiales (lo que más quita el look de plástico)
- PROHIBIDO usar SmoothPlastic/Plastic en superficies grandes (pisos, paredes, ring, tapetes, racks, gradas). Úsalo solo en piezas diminutas.
- Usa materiales reales de Roblox: Concrete, Brick, WoodPlanks, Wood, Fabric (lona del ring, tapetes, cuerdas), Metal/DiamondPlate/CorrodedMetal (racks, postes, barandales), Leather (costales, guantes), Rubber/Asphalt para piso de hule.
- Crea MaterialVariants propias (MaterialService) con texturas PBR (color, normal, roughness, metalness) para: piso de hule de gym, lona de ring, ladrillo viejo, madera de duela, cuero de costal. Fuente de texturas: ambientCG o Poly Haven (licencia CC0, libres). Anota cada una en docs/RECURSOS_USADOS.md.
- Colores: nada de colores puros saturados (255,0,0). Usa tonos desaturados y sucios; los colores fuertes solo como acento (neón de zonas, letreros).
- Desgaste: añade suciedad, cinta, marcas, bordes biselados (cilindros/cuñas), no cubos perfectos.

## 2. Formas
- Prefiere MeshParts sobre bloques. Opciones en orden:
  1. Modelos gratuitos de la Creator Store de buena calidad (equipo de gym, costales, ring), revisados: sin scripts, sin virus, estilo coherente. Anotar en RECURSOS_USADOS.md.
  2. Generación 3D de Roblox (Assistant `/generate` en Studio) para props.
  3. Bloques solo si el objeto es realmente simple; aun así con biseles y materiales.
- Proporciones realistas-estilizadas, no "juguete": evita grosores exagerados y piezas gigantes.

## 3. Iluminación y post-proceso
- Lighting.Technology = Future (con fallback aceptable en celular).
- Estilo SIMPLE pero NÍTIDO (Carlos, 2026-12-13): nada lechoso ni borroso. Bloom casi apagado (Intensity ≤ 0.05, Threshold alto), Atmosphere sin Haze y con densidad baja, sin SunRays, ColorCorrection con contraste +0.15 a +0.2 y saturación neutra (0 a +0.05), sin tinte de color fuerte. Sombras con orilla definida (ShadowSoftness ≈ 0.35) y poco reflejo (EnvironmentSpecularScale ≈ 0.2). Valores en Config/Lighting.lua.
- Efectos (guantes, auras, impactos): estilo anime/cartoon con figuras de borde definido, nunca humo ni destellos difusos. Glifos (★ ◆ ϟ) en BillboardGui con UIStroke oscuro y núcleo claro; llamas y picos con Beams sin textura (color sólido). Sin PointLight/SurfaceLight en efectos (hacen círculos de luz en el piso). Cada rareza se distingue por la FORMA del efecto, no por cuánto brilla. Ver CosmeticFX.client.lua.
- Pocas luces reales (≤120 en total); sombra solo en focos de ring. Usa neón y SurfaceLight con moderación.

## 4. Interfaz
- Referencia: docs/referencias/estilo-gym-objetivo.png e íconos de docs/referencias/forgegui/.
- Paneles oscuros semitransparentes con borde fino dorado, esquinas redondeadas, UIGradient sutil, sombra. Íconos en imagen (no emoji). Tipografía gruesa (GothamBlack / FredokaOne / LuckiestGuy) con UIStroke.
- Menos texto, más íconos. Nada de cajas negras rectangulares planas.
- Letreros del mapa: SurfaceGui con imagen de fondo y relieve, nunca solo texto sobre bloque negro.

## 5. Arte nuevo (imágenes)
- **Pausado por el dueño (2026-12-09):** por ahora no se usa ninguna IA de imágenes (ni Gemini, ni ForgeGUI, ni ChatGPT) y no se sube nada a su cuenta. Solo materiales nativos de Roblox, formas, color, desgaste y luz. Lo de abajo aplica solo si el dueño lo vuelve a autorizar.
- Si hace falta un ícono o imagen nueva y existe `OPENAI_API_KEY` o `GEMINI_API_KEY` en .env.txt/.env, genera la imagen con esa API usando como referencia el ícono de Fuerza de docs/referencias/forgegui/ para mantener el estilo. Nunca imprimas la key. Antes de generar más de 1, di el costo estimado.
- Quita el fondo, recorta, guarda en docs/referencias/arte/, sube a la cuenta del dueño solo si ya dio OK para subir imágenes, y anota el ID en docs/RECURSOS_USADOS.md.
- No uses ForgeGUI por API/MCP (cobró ~2,000 créditos por imagen).

## 6. Revisión obligatoria antes de dar algo por terminado
1. Captura del mismo encuadre antes y después.
2. Compárala con docs/referencias/estilo-gym-objetivo.png y responde con honestidad: ¿se ve de plástico? ¿hay superficies grandes lisas sin textura? ¿colores saturados planos? ¿letreros que son solo texto en caja?
3. Si alguna respuesta es sí, sigue iterando. No entregues "mejor que antes"; entrega "se parece a la referencia".
4. Rendimiento: medir piezas, luces y FPS en simulador de celular.
