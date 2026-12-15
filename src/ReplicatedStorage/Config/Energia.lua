-- Energía de guantes, auras, entradas, festejos y remates (v6, 2026-12-15). Cada cosmético es una receta: qué hojas
-- usa, cómo se mueven y de qué color son. El dibujo lo hace ReplicatedStorage/Energia.lua; las hojas salen de
-- tools/vfx/energia.py. Solo visual.
--
-- ESCALA DE RAREZAS (regla para cualquier cosmético nuevo):
--   Común       sin efectos en guantes; en auras, solo el aro del piso y dos arcos bajos.
--   Raro        brillo sutil (Halo). En auras, descargas o arcos chicos.
--   Épico       efectos pequeños pegados al guante (chispas, grietas que brillan) e impacto un poco especial.
--   Legendario  energía que envuelve mano y antebrazo (Coil), estela larga, figura propia al impactar.
--   Mítico      además: criatura o figura del tema alrededor de todo el cuerpo (Body), impacto con doble onda y
--               líneas de velocidad, sonido propio (Config/Cosmetics → HitSound) y entrada especial (Rise).
-- Todas las hojas suman luz: ninguna capa es oscura ni opaca (Carlos, 2026-12-15: el humo negro no combinaba).
--
-- Capa (Layers) = { hoja, At, Rate por segundo, Size {inicio, fin} en studs (medio lado del cuadro), Life {mín, máx}, y opcionales:
--   Speed, Spread (grados), Rise (aceleración hacia arriba, negativa = cae), Spin (grados/s), Z (hacia la cámara;
--   negativo = detrás de la pieza), Alpha (transparencia en el punto más visible), Color, Bright, Up (siempre derecha:
--   llamas), Tilt (giro al nacer en grados, {mín, máx}) }
--   At en guantes: "puno", "muneca", "brazo". En auras: "suelo", "lados" (a los lados del cuerpo, según la cámara),
--   "atras", "cuerpo".
-- Guantes: Coil = cordón que rodea de verdad el antebrazo y el guante { Tex, Strands, Turns, Radius, Width {codo, puño},
--     Speed, Color, Head = tamaño de la cabeza de dragón }; Ring = aros { Count, Size, Speed, Travel };
--   Rim = contorno de luz; Halo = { tamaño, transparencia }; Wing = tamaño del ala en la muñeca.
--   Burst = lo que suelta el guante al conectar { hoja, cantidad, tamaño, velocidad, vida }.
--   Impact = pasos del impacto; Body = aura del guante Mítico; Rise = pasos de su entrada (ver Pasos).
--   Sign = figura en la tienda, detrás del guante { hoja, tamaño, giro, grados por segundo }.
-- Auras: Ring = { hoja, radio, giro, Alpha }; Streaks = rayos finos verticales { Count, Width, Height, Speed, Alpha };
--   Ribbon = remolinos { Count, Width, Radius, Rise (segundos por vuelta), Alpha, Tall, Flat }; Crown = aro sobre la cabeza;
--   Coil = criatura que rodea el cuerpo; Stars = constelación { Count, Radius, Size }; Curtain = auroras { Height, Radius };
--   Orbit = aros inclinados { { hoja, radio, altura, inclinación, giro, color } }.
-- Pasos (Impact, Rise, Entrances, Emotes, Finishers) = { hoja, N, T = retraso, ...capa, At = altura, Floor = acostada en el
--   piso, Radial = alineada a su velocidad, Squash = estirada, Spots y Radius = puntos en círculo, Side = a un lado };
--   { "lunge" } = cabeza de dragón que embiste hacia donde va el golpe; { "cometa" } = cae del cielo; { "aura", Spec }.
local C = Color3.fromRGB
local E = {}

E.Textures = {
	llama = "rbxassetid://92842233576761", voluta = "rbxassetid://108266257501857",
	rayo = "rbxassetid://71727130611115", esquirla = "rbxassetid://129160430984223", cristal = "rbxassetid://114666956139290",
	pluma = "rbxassetid://92692597976891", golpe = "rbxassetid://93594885631737", trazo = "rbxassetid://136448838381298",
	anillo = "rbxassetid://94327749275543", hebras = "rbxassetid://123092500433043", nebula = "rbxassetid://70501730271643",
	halo = "rbxassetid://133344717740725", zarza = "rbxassetid://73567658063245",
	-- Rareza alta (2026-12-15)
	lazo = "rbxassetid://77175505057056", escama = "rbxassetid://92521267242863", cabeza = "rbxassetid://121392336563446",
	cabeza_espejo = "rbxassetid://123395227487655", garra = "rbxassetid://106805915788504", copo = "rbxassetid://87235103709112",
	aurora = "rbxassetid://100807605096889", estrella = "rbxassetid://109141832795641", onda = "rbxassetid://91800267743691",
	fisura = "rbxassetid://86332503865177", ala = "rbxassetid://114380508059286", ala_espejo = "rbxassetid://110832438455782", petalo = "rbxassetid://87061806599811",
}
-- Cómo se reproduce cada hoja: número = bucle a esos cuadros por segundo; Once = una vez; Pick = un cuadro al azar.
E.Play = { llama = 16, zarza = 14, voluta = "Once", golpe = "Once", rayo = "Pick", esquirla = "Pick", cristal = "Pick", pluma = "Pick", petalo = "Pick" }

E.Bright = 1.5 -- cuánto se quema el centro
E.MobileRate = 0.55 -- partículas en celular
E.Rim = { Scale = 1.16, Back = 0.8, White = 0.2 } -- borde grueso de luz: tamaño, cuánto se aleja de la cámara, blanco
-- Estela del golpe por rareza: ancho (0 = sin estela) y cuánto tarda en apagarse (× Config/Feel → Smear).
E.Trail = { Comun = { 0, 1 }, Raro = { 0.5, 1 }, Epico = { 0.75, 1.1 }, Legendario = { 1.15, 1.9 }, Mitico = { 1.45, 2.4 } }
E.ImpactScale = { Ligero = 0.62, Pesado = 1, Contra = 1.15, Bloqueado = 0.35 } -- tamaño del impacto por tipo de golpe
E.StepHz = { 60, 30 } -- actualizaciones por segundo de listones y posiciones (PC, celular)

local VIOLET, ORANGE, RED, ICE, GOLD = C(142, 44, 255), C(255, 104, 18), C(255, 50, 22), C(120, 200, 255), C(255, 176, 48)
local WHITE, STAR = C(236, 240, 255), C(224, 212, 255)

-- Piezas que se repiten en los impactos.
local function wave(color, size, t, life)
	return { "onda", N = 1, T = t, Size = { size * 0.12, size }, Life = { life or 0.26, life or 0.26 }, Color = color, Tilt = { 0, 360 }, Alpha = 0.2, Z = -1.5, Bright = 1.1 }
end
local function ground(color, size, t)
	return { "onda", N = 1, T = t, Size = { size * 0.15, size }, Life = { 0.45, 0.45 }, Color = color, Floor = true, Alpha = 0.1 }
end
local function speedlines(color, n, speed)
	return { "esquirla", N = n, Size = { 0.42, 0.2 }, Life = { 0.12, 0.2 }, Speed = speed, Spread = 180, Radial = true, Squash = 1.6, Color = color }
end
local function sparks(color, n, size)
	return { "esquirla", N = n, Size = { size, 0.02 }, Life = { 0.25, 0.5 }, Speed = 11, Spread = 180, Rise = -14, Tilt = { 0, 360 }, Color = color }
end
local function smallhit(color, n)
	return { { "golpe", N = 1, Size = { 1.15, 1.35 }, Life = { 0.2, 0.2 }, Color = color, Tilt = { 0, 360 } }, sparks(color, n or 7, 0.2) }
end

E.Gloves = {
	-- COMÚN: sin efectos, solo el diseño del guante.
	clasico = { Color = C(230, 234, 244) }, basicos = { Color = C(200, 206, 220) }, azul = { Color = C(50, 120, 255) },
	negro = { Color = C(150, 154, 170) }, blanco = { Color = C(224, 230, 246) }, verde = { Color = C(60, 220, 110) },

	-- RARO: brillo sutil, nada más.
	vortice = { Color = C(38, 128, 255), Halo = { 1.35, 0.86 } }, morado = { Color = C(140, 60, 235), Halo = { 1.3, 0.86 } },
	naranja = { Color = C(255, 120, 20), Halo = { 1.3, 0.88 } }, rosa = { Color = C(255, 120, 190), Halo = { 1.3, 0.88 } },
	turquesa = { Color = C(30, 214, 200), Halo = { 1.3, 0.88 } },

	-- ÉPICO: efectos pequeños pegados al guante e impacto un poco especial.
	plasma = { Color = VIOLET, Halo = { 1.4, 0.8 }, Layers = {
			{ "rayo", At = "puno", Rate = 3.5, Size = { 0.5, 0.56 }, Life = { 0.06, 0.12 }, Z = 0.12, Tilt = { 0, 360 }, Color = C(190, 90, 255) },
			{ "esquirla", At = "puno", Rate = 4, Size = { 0.14, 0.02 }, Life = { 0.4, 0.7 }, Speed = 1, Spread = 180, Rise = 1.5, Color = C(200, 120, 255) },
		}, Burst = { "rayo", 2, 0.6, 1, 0.12 }, Impact = smallhit(VIOLET) },
	lava = { Color = ORANGE, Halo = { 1.4, 0.82 }, Layers = {
			{ "esquirla", At = "puno", Rate = 2.5, Size = { 0.17, 0.09 }, Life = { 0.4, 0.6 }, Rise = -14, Color = C(255, 140, 30) }, -- gota
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.10, 0.02 }, Life = { 0.7, 1.1 }, Speed = 0.9, Spread = 60, Rise = 3.5, Tilt = { -60, 60 } }, -- brasa
		}, Burst = { "esquirla", 6, 0.2, 6, 0.35 }, Impact = smallhit(ORANGE, 10) },
	cromo = { Color = C(206, 220, 244), Halo = { 1.2, 0.9 }, Layers = {
			{ "estrella", At = "puno", Rate = 1.6, Size = { 0.34, 0.05 }, Life = { 0.25, 0.4 }, Z = 0.3, Tilt = { -15, 15 } },
		}, Burst = { "esquirla", 6, 0.22, 7, 0.3 }, Impact = smallhit(C(206, 220, 244)) },
	neon_cian = { Color = C(20, 220, 255), Halo = { 1.5, 0.8 }, Layers = {
			{ "rayo", At = "puno", Rate = 2.5, Size = { 0.5, 0.55 }, Life = { 0.06, 0.1 }, Z = 0.12, Tilt = { 0, 360 } },
		}, Burst = { "rayo", 2, 0.6, 1, 0.12 }, Impact = smallhit(C(20, 220, 255)) },
	neon_rosa = { Color = C(255, 40, 180), Halo = { 1.5, 0.8 }, Layers = {
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.14, 0.02 }, Life = { 0.4, 0.8 }, Speed = 0.8, Spread = 180, Rise = 1 },
		}, Burst = { "esquirla", 7, 0.2, 6, 0.3 }, Impact = smallhit(C(255, 40, 180)) },

	-- LEGENDARIO: la energía envuelve mano y antebrazo; figura propia al impactar.
	celestiales = { Color = GOLD, Rim = true, Halo = { 2.5, 0.78 }, Wing = 1.8, Sign = { "ala", 1.1, 0, 0 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.57, Bright = 0.95, Width = { 0.26, 0.45 }, Speed = 2.2, Color = C(255, 196, 84) },
		Layers = {
			{ "pluma", At = "brazo", Rate = 2.6, Size = { 0.36, 0.28 }, Life = { 1.2, 1.7 }, Speed = 0.5, Spread = 180, Rise = -0.9, Spin = 40, Tilt = { -70, 70 }, Alpha = 0.05 },
			{ "esquirla", At = "puno", Rate = 6, Size = { 0.16, 0.01 }, Life = { 0.5, 0.9 }, Speed = 0.5, Spread = 180, Rise = 1.4, Color = C(255, 226, 150) },
		}, Burst = { "pluma", 8, 0.4, 5, 0.5 },
		Impact = { { "estrella", N = 1, Size = { 2.6, 1.2 }, Life = { 0.2, 0.2 }, Color = C(255, 220, 140) }, wave(GOLD, 2.6), sparks(C(255, 226, 150), 12, 0.26),
			{ "pluma", N = 9, Size = { 0.42, 0.3 }, Life = { 0.6, 1 }, Speed = 7, Spread = 180, Rise = -5, Spin = 140, Tilt = { 0, 360 }, Color = C(255, 214, 130) },
			{ "ala", N = 1, Side = 1, Size = { 1.2, 2.2 }, Life = { 0.34, 0.34 }, Alpha = 0.1, Z = -3, Color = GOLD }, { "ala_espejo", N = 1, Side = -1, Size = { 1.2, 2.2 }, Life = { 0.34, 0.34 }, Alpha = 0.1, Z = -3, Color = GOLD } } },
	oro = { Color = GOLD, Rim = true, Halo = { 2.4, 0.78 }, Sign = { "estrella", 1, 0, 14 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 2, Radius = 0.55, Bright = 0.95, Width = { 0.22, 0.38 }, Speed = 3.2, Color = C(255, 186, 60) },
		Ring = { Count = 1, Size = 1.7, Speed = 1.2, Travel = 0.2 },
		Layers = {
			{ "estrella", At = "puno", Rate = 2, Size = { 0.42, 0.04 }, Life = { 0.25, 0.45 }, Z = 0.3, Color = C(255, 232, 170) },
			{ "esquirla", At = "brazo", Rate = 9, Size = { 0.17, 0.02 }, Life = { 0.5, 0.9 }, Speed = 1, Spread = 180, Rise = -4, Tilt = { 0, 360 }, Color = C(255, 214, 110) },
		}, Burst = { "esquirla", 12, 0.3, 8, 0.4 },
		Impact = { { "estrella", N = 1, Size = { 2.9, 1.2 }, Life = { 0.22, 0.22 }, Color = C(255, 220, 130) }, wave(GOLD, 2.7), wave(C(255, 226, 150), 1.7, 0.05), sparks(C(255, 206, 90), 20, 0.3) } },
	corona = { Color = C(255, 206, 96), Rim = true, Halo = { 2.4, 0.78 }, Sign = { "anillo", 1.15, 0, 20 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.57, Bright = 0.95, Width = { 0.26, 0.45 }, Speed = 2.4, Color = C(96, 150, 255) }, -- azul rey y oro
		Ring = { Count = 1, Size = 1.85, Speed = 1.4, Travel = 0.1 },
		Layers = {
			{ "estrella", At = "muneca", Rate = 1.8, Size = { 0.4, 0.04 }, Life = { 0.3, 0.5 }, Z = 0.3 },
			{ "esquirla", At = "puno", Rate = 7, Size = { 0.18, 0.01 }, Life = { 0.5, 0.9 }, Speed = 0.8, Spread = 40, Rise = 2.4 },
		}, Burst = { "esquirla", 12, 0.3, 8, 0.4 },
		Impact = { { "estrella", N = 1, Size = { 2.7, 1.2 }, Life = { 0.22, 0.22 }, Color = C(255, 224, 140) }, wave(C(96, 150, 255), 2.8), wave(GOLD, 1.9, 0.04), sparks(C(255, 214, 110), 16, 0.28),
			{ "anillo", N = 1, Size = { 0.6, 1.9 }, Life = { 0.4, 0.4 }, Spin = 200, Color = GOLD, Alpha = 0.05 } } },
	diamante = { Color = C(150, 214, 255), Rim = true, Halo = { 2.4, 0.78 }, Sign = { "estrella", 1, 0, -10 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.57, Bright = 0.95, Width = { 0.21, 0.38 }, Speed = -2.2, Color = C(176, 226, 255) },
		Layers = {
			{ "cristal", At = "brazo", Rate = 3.4, Size = { 0.14, 0.5 }, Life = { 0.6, 0.9 }, Z = -0.3, Alpha = 0.1, Tilt = { -70, 70 } },
			{ "estrella", At = "puno", Rate = 2.6, Size = { 0.4, 0.04 }, Life = { 0.2, 0.4 }, Z = 0.3, Color = WHITE },
		}, Burst = { "cristal", 6, 0.45, 6, 0.35 },
		Impact = { { "estrella", N = 1, Size = { 2.6, 1 }, Life = { 0.2, 0.2 }, Color = WHITE }, wave(C(150, 214, 255), 2.6), sparks(WHITE, 14, 0.28),
			{ "cristal", N = 9, Size = { 0.3, 0.9 }, Life = { 0.25, 0.4 }, Speed = 7, Spread = 180, Radial = true, Alpha = 0.05 } } },

	-- MÍTICO: lo más espectacular; se reconoce desde lejos.
	dragon = { Color = RED, Rim = true, Halo = { 2.6, 0.76 }, Body = "Dragon", Sign = { "cabeza", 1.35, 62, 0 },
		Coil = { Tex = "escama", Strands = 1, Turns = 1.6, Radius = 0.74, Width = { 0.3, 0.85 }, Speed = 2.6, Color = C(255, 70, 20), Solid = 0.5, Bright = 1.3 },
		Layers = {
			{ "llama", At = "brazo", Rate = 6, Size = { 0.75, 1 }, Life = { 0.45, 0.8 }, Z = -0.7, Up = true, Alpha = 0.05 },
			{ "llama", At = "puno", Rate = 3.5, Size = { 0.7, 0.9 }, Life = { 0.45, 0.7 }, Z = -0.8, Up = true, Alpha = 0.1, Color = C(255, 120, 24) },
			{ "esquirla", At = "brazo", Rate = 10, Size = { 0.14, 0.03 }, Life = { 0.6, 1.1 }, Speed = 1.6, Spread = 60, Rise = 5, Tilt = { -60, 60 }, Color = C(255, 160, 50) },
		}, Burst = { "llama", 6, 1.3, 2, 0.36 },
		Impact = { { "lunge", Size = 4.6, Life = 0.42, Color = C(255, 74, 20) }, { "garra", N = 1, T = 0.03, Size = { 2.2, 2.7 }, Life = { 0.26, 0.26 }, Color = C(255, 120, 40), Tilt = { -30, 30 }, Z = 0.6 },
			wave(RED, 4), wave(C(255, 150, 50), 2.6, 0.06), ground(C(255, 90, 24), 4.6, 0.03), speedlines(C(255, 150, 60), 22, 44), sparks(C(255, 160, 50), 22, 0.3),
			{ "llama", N = 6, Size = { 0.9, 1.7 }, Life = { 0.3, 0.5 }, Speed = 5, Spread = 180, Up = true, Color = C(255, 80, 16) } },
		Rise = { { "fisura", N = 1, Size = { 1, 5 }, Life = { 1.8, 1.8 }, Floor = true, Color = C(255, 90, 20) }, ground(RED, 8, 0), ground(C(255, 150, 50), 6, 0.2),
			{ "lunge", T = 0.1, Size = 8, Life = 1.1, Up = true, Color = C(255, 74, 20) },
			{ "llama", N = 16, Spots = 8, Radius = 2.6, Size = { 1.6, 2.7 }, Life = { 0.6, 1.1 }, Up = true, Color = C(255, 70, 14) },
			{ "esquirla", N = 40, Spots = 6, Radius = 2, Size = { 0.22, 0.03 }, Life = { 0.8, 1.6 }, Speed = 9, Spread = 35, Rise = 2, Color = C(255, 160, 50) } } },
	galaxia = { Color = C(132, 84, 255), Rim = true, Halo = { 2.8, 0.72 }, Body = "Galaxia", Sign = { "nebula", 1.25, 0, 24 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.75, Radius = 0.65, Bright = 0.95, Width = { 0.30, 0.56 }, Speed = 2, Color = C(170, 110, 255) },
		Ring = { Count = 1, Size = 2.1, Speed = 0.8, Travel = 0.16 },
		Layers = {
			{ "nebula", At = "muneca", Rate = 1.4, Size = { 1.5, 1.65 }, Life = { 1.6, 1.9 }, Spin = 80, Z = -0.7, Alpha = 0.05, Tilt = { 0, 360 } },
			{ "estrella", At = "brazo", Rate = 4, Size = { 0.36, 0.03 }, Life = { 0.3, 0.6 }, Speed = 0.3, Spread = 180, Color = STAR },
			{ "esquirla", At = "brazo", Rate = 12, Size = { 0.16, 0.01 }, Life = { 0.5, 1.2 }, Speed = 0.4, Spread = 180, Color = STAR },
		}, Burst = { "estrella", 6, 0.5, 5, 0.35 },
		Impact = { { "nebula", N = 1, Size = { 0.6, 3.7 }, Life = { 0.5, 0.5 }, Spin = 420, Color = C(150, 90, 255), Alpha = 0.1, Z = -3 }, { "estrella", N = 1, Size = { 2.4, 1 }, Life = { 0.24, 0.24 }, Color = STAR },
			wave(C(120, 90, 255), 4.2), wave(C(90, 200, 255), 2.8, 0.07), ground(C(150, 100, 255), 4.8, 0.03), speedlines(STAR, 22, 44),
			{ "estrella", N = 12, Size = { 0.6, 0.05 }, Life = { 0.4, 0.8 }, Speed = 8, Spread = 180, Color = STAR } },
		Rise = { { "nebula", N = 1, Size = { 1, 6 }, Life = { 2.2, 2.2 }, Floor = true, Spin = 160, Color = C(150, 90, 255) }, { "cometa", T = 0.1, Life = 0.8, Size = 1.8, Color = C(170, 120, 255) },
			{ "estrella", N = 1, T = 0.9, At = 3, Size = { 6, 2 }, Life = { 0.4, 0.4 }, Color = STAR, Z = -1 }, wave(C(120, 90, 255), 6, 0.9, 0.5), ground(C(90, 200, 255), 8, 0.9),
			{ "estrella", N = 36, Spots = 6, Radius = 2.4, Size = { 0.6, 0.03 }, Life = { 0.8, 1.8 }, Speed = 5, Spread = 25, Rise = 2, Color = STAR } } },
	escarcha_2026 = { Color = ICE, Rim = true, Halo = { 2.7, 0.76 }, Body = "Escarcha", Sign = { "copo", 1.15, 0, 12 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.6, Radius = 0.63, Bright = 0.95, Width = { 0.30, 0.56 }, Speed = -1.8, Color = C(150, 224, 255) },
		Layers = {
			{ "cristal", At = "brazo", Rate = 6, Size = { 0.17, 0.72 }, Life = { 0.7, 1.1 }, Z = -0.5, Alpha = 0.05, Tilt = { -80, 80 } },
			{ "estrella", At = "puno", Rate = 2.4, Size = { 0.4, 0.04 }, Life = { 0.25, 0.45 }, Z = 0.3, Color = WHITE },
			{ "esquirla", At = "brazo", Rate = 9, Size = { 0.11, 0.04 }, Life = { 0.8, 1.3 }, Speed = 0.4, Spread = 180, Rise = -2.2, Spin = 120, Tilt = { 0, 360 } },
		}, Burst = { "cristal", 8, 0.6, 6, 0.4 },
		Impact = { { "copo", N = 1, Size = { 0.6, 3 }, Life = { 0.48, 0.48 }, Spin = 70, Color = C(120, 206, 255), Alpha = 0.1, Z = -3 }, { "estrella", N = 1, Size = { 2.2, 0.9 }, Life = { 0.22, 0.22 }, Color = WHITE },
			wave(ICE, 4), wave(WHITE, 2.7, 0.06), ground(ICE, 4.6, 0.03), speedlines(C(200, 238, 255), 20, 42),
			{ "cristal", N = 9, Size = { 0.3, 0.95 }, Life = { 0.3, 0.5 }, Speed = 12, Spread = 180, Radial = true, Color = C(120, 206, 255), Alpha = 0.15, Bright = 1.1 } },
		Rise = { { "copo", N = 1, Size = { 0.5, 5 }, Life = { 2.2, 2.2 }, Floor = true, Spin = 30, Color = C(130, 214, 255) }, ground(ICE, 8, 0.1), ground(WHITE, 5.5, 0.3),
			{ "cristal", N = 20, T = 0.1, Spots = 10, Radius = 3, Size = { 0.6, 2.3 }, Life = { 1.2, 1.7 }, Up = true, Lift = 0.4, Color = C(150, 224, 255) },
			{ "esquirla", N = 40, Spots = 6, Radius = 2.4, Size = { 0.16, 0.04 }, Life = { 1, 2 }, Speed = 7, Spread = 40, Rise = -3, Spin = 120, Color = WHITE } } },
}

E.Auras = {
	-- COMÚN: aro en el piso y dos arcos bajos. Discretas.
	White = { Color = C(176, 186, 255), Ring = { "anillo", 1.9, 22, 0.15 },
		Ribbon = { Count = 2, Width = 0.8, Radius = 1.7, Rise = 2.4, Alpha = 0.15, Tall = 0.6 },
		Layers = { { "esquirla", At = "suelo", Rate = 7, Size = { 0.11, 0.02 }, Life = { 0.8, 1.3 }, Speed = 1.2, Spread = 20, Rise = 2 } } },
	Silver = { Color = C(168, 190, 222), Ring = { "anillo", 1.9, 90, 0.25 },
		Ribbon = { Count = 3, Width = 1, Radius = 1.9, Rise = 1.4, Alpha = 0.2, Flat = true, Tall = 0.5 }, -- viento: giros bajos y rápidos
		Layers = { { "esquirla", At = "suelo", Rate = 5, Size = { 0.1, 0.01 }, Life = { 0.6, 1 }, Speed = 2.2, Spread = 70, Rise = 1 } } },
	Shadow = { Color = C(128, 46, 236), Ring = { "anillo", 2, -18, 0.05 }, -- sin humo: solo energía violeta, como sus arcos
		Ribbon = { Count = 2, Width = 0.95, Radius = 1.8, Rise = 2.6, Alpha = 0.12, Tall = 0.62, Color = C(150, 60, 255) },
		Layers = {
			{ "voluta", At = "lados", Rate = 1.6, Size = { 0.8, 1 }, Life = { 0.5, 0.75 }, Tilt = { -50, 50 }, Alpha = 0.1, Color = C(160, 70, 255) },
			{ "esquirla", At = "suelo", Rate = 6, Size = { 0.12, 0.02 }, Life = { 0.8, 1.3 }, Speed = 1, Spread = 25, Rise = 2, Color = C(190, 110, 255) },
		} },
	Divine = { Color = C(255, 170, 40), Ring = { "anillo", 1.9, 16, 0.1 }, Crown = { 0.75, 3.5 },
		Layers = {
			{ "pluma", At = "lados", Rate = 1.6, Size = { 0.4, 0.32 }, Life = { 1.8, 2.4 }, Speed = 0.4, Spread = 180, Rise = -0.8, Spin = 35, Tilt = { -60, 60 }, Alpha = 0.1 },
			{ "esquirla", At = "suelo", Rate = 5, Size = { 0.12, 0.01 }, Life = { 0.9, 1.4 }, Speed = 1.2, Spread = 15, Rise = 2 },
		} },

	-- RARO: arcos azules y descargas chicas que brincan cerca del cuerpo.
	Lightning = { Color = C(52, 132, 255), Ring = { "anillo", 2.1, -60, 0.05 }, Dust = 0.9,
		Ribbon = { Count = 3, Width = 1, Radius = 1.9, Rise = 2.6, Alpha = 0.05, Tall = 0.75, Color = C(60, 150, 255) },
		Layers = {
			{ "rayo", At = "lados", Z = -1, Rate = 9, Size = { 1.5, 1.6 }, Life = { 0.12, 0.24 }, Tilt = { -22, 22 } },
			{ "rayo", At = "suelo", Rate = 6, Size = { 0.8, 0.85 }, Life = { 0.1, 0.2 }, Tilt = { 60, 120 } },
			{ "esquirla", At = "cuerpo", Rate = 5, Size = { 0.12, 0.01 }, Life = { 0.2, 0.4 }, Speed = 4, Spread = 180 },
		} },

	-- ÉPICO: llamas de media altura.
	Fire = { Color = C(255, 92, 10), Ring = { "anillo", 2.2, 34, 0 }, Dust = 0.88,
		Ribbon = { Count = 2, Width = 1, Radius = 1.95, Rise = 1.6, Alpha = 0.1, Tall = 0.8, Color = C(255, 110, 16) },
		Layers = {
			{ "zarza", At = "lados", Rate = 5, Size = { 2, 2.5 }, Life = { 0.45, 0.8 }, Up = true, Alpha = 0, Color = C(255, 96, 6), Bright = 1.25 },
			{ "llama", At = "lados", Rate = 4, Size = { 1.5, 1.9 }, Life = { 0.5, 0.8 }, Up = true, Alpha = 0.3, Color = C(255, 80, 6) },
			{ "zarza", At = "atras", Rate = 2.4, Size = { 2.2, 2.8 }, Life = { 0.5, 0.9 }, Up = true, Alpha = 0.1, Color = C(255, 70, 4), Bright = 1.2 },
			{ "esquirla", At = "suelo", Rate = 14, Size = { 0.13, 0.02 }, Life = { 0.8, 1.5 }, Speed = 2, Spread = 25, Rise = 4, Tilt = { -50, 50 }, Color = C(255, 150, 50) },
		} },

	-- LEGENDARIO: constelación que gira alrededor, galaxia en el piso y columnas de luz.
	Stars = { Color = C(134, 92, 255), Ring = { "nebula", 3.5, 26, 0 }, Dust = 0.88,
		Stars = { Count = 9, Radius = 2.5, Size = 0.62, Speed = 0.35, Color = C(255, 214, 120) }, -- estrellas doradas unidas con líneas
		Streaks = { Count = 6, Width = 2.2, Height = 7.4, Speed = 0.6, Alpha = 0.2, Color = C(170, 120, 255) },
		Ribbon = { Count = 4, Width = 1.2, Radius = 2.2, Rise = 3, Alpha = 0.05, Color = C(186, 130, 255) },
		Layers = {
			{ "nebula", At = "atras", Rate = 0.9, Size = { 3.6, 3.9 }, Life = { 2, 2.4 }, Spin = 40, Alpha = 0.3, Tilt = { 0, 360 } },
			{ "estrella", At = "lados", Rate = 7, Size = { 0.5, 0.03 }, Life = { 0.4, 0.9 }, Speed = 0.2, Spread = 180, Color = STAR },
			{ "esquirla", At = "suelo", Rate = 14, Size = { 0.16, 0.01 }, Life = { 1, 1.8 }, Speed = 2, Spread = 20, Rise = 2, Color = C(255, 224, 160) },
		} },

	-- MÍTICO: cortinas de aurora, runa de hielo, corona de cristales y nieve.
	Ice = { Color = C(84, 190, 246), Ring = { "copo", 3.7, 12, 0 }, Dust = 0.84,
		Curtain = { Height = 8.5, Radius = 2.9, Colors = { C(60, 255, 170), C(70, 210, 255), C(150, 110, 255) } },
		Orbit = { { "anillo", 2.5, 2.6, 14, 1.1 } },
		Ribbon = { Count = 4, Width = 1.5, Radius = 2.3, Rise = 2.8, Alpha = 0.05, Color = C(120, 240, 235) },
		Layers = {
			{ "cristal", At = "suelo", Rate = 12, Size = { 0.35, 1.7 }, Life = { 1, 1.6 }, Up = true, Lift = 0.4, Alpha = 0.02 }, -- picos que crecen del piso
			{ "cristal", At = "atras", Rate = 2.4, Size = { 0.8, 2.6 }, Life = { 1.2, 1.8 }, Up = true, Lift = 0.4, Alpha = 0.1, Color = C(120, 226, 255) },
			{ "estrella", At = "lados", Rate = 6, Size = { 0.42, 0.03 }, Life = { 0.4, 0.9 }, Speed = 0.2, Spread = 180, Color = WHITE },
			{ "esquirla", At = "lados", Rate = 14, Size = { 0.13, 0.06 }, Life = { 1.2, 2 }, Speed = 0.5, Spread = 180, Rise = -1.6, Spin = 90, Tilt = { 0, 360 }, Color = WHITE },
		} },

	-- Auras propias de los guantes Míticos. Si el jugador trae otra aura solo queda la figura (Coil, Orbit, Stars).
	Dragon = { Color = RED, Ring = { "anillo", 3, 30, 0 }, Dust = 0.86,
		Coil = { Tex = "escama", Turns = 2.05, Radius = { 2.5, 1.9 }, From = 0.4, To = 7.2, Width = { 0.35, 1.3 }, Speed = 1.15, Color = C(255, 58, 14), Head = 2.7, Fine = 2, Solid = 0.35, Bright = 1.3 },
		Layers = {
			{ "zarza", At = "lados", Rate = 5, Size = { 2.4, 3 }, Life = { 0.45, 0.8 }, Up = true, Alpha = 0.05, Color = C(255, 60, 10), Bright = 1.25 },
			{ "llama", At = "lados", Rate = 4, Size = { 1.8, 2.3 }, Life = { 0.5, 0.8 }, Up = true, Alpha = 0.25, Color = C(255, 50, 6) },
			{ "zarza", At = "atras", Rate = 2.6, Size = { 2.7, 3.4 }, Life = { 0.5, 0.9 }, Up = true, Alpha = 0.15, Color = C(255, 46, 8), Bright = 1.2 },
			{ "esquirla", At = "suelo", Rate = 18, Size = { 0.15, 0.02 }, Life = { 0.8, 1.6 }, Speed = 2.4, Spread = 25, Rise = 4.5, Tilt = { -50, 50 }, Color = C(255, 150, 50) },
		} },
	Galaxia = { Color = C(132, 84, 255), Ring = { "nebula", 3.7, 30, 0 }, Dust = 0.86,
		Orbit = { { "anillo", 2.7, 3, 18, 0.9 }, { "anillo", 3.1, 3.2, -24, -0.6, C(90, 200, 255) } },
		Stars = { Count = 7, Radius = 2.8, Size = 0.7, Speed = -0.5, Color = C(160, 220, 255), NoLines = true },
		Ribbon = { Count = 3, Width = 1.3, Radius = 2.3, Rise = 2.6, Alpha = 0.05, Color = C(176, 110, 255) },
		Layers = {
			{ "nebula", At = "atras", Rate = 0.9, Size = { 4, 4.4 }, Life = { 2, 2.4 }, Spin = 46, Alpha = 0.2, Tilt = { 0, 360 } },
			{ "estrella", At = "lados", Rate = 8, Size = { 0.5, 0.03 }, Life = { 0.4, 1 }, Speed = 0.2, Spread = 180, Color = STAR },
		} },
	Escarcha = { Color = ICE, Ring = { "copo", 3.3, -14, 0 }, Dust = 0.86,
		Orbit = { { "anillo", 2.4, 2.8, 16, 1 } },
		Stars = { Count = 8, Radius = 2.4, Size = 0.75, Speed = 0.8, Color = C(110, 200, 255), Sheet = "cristal", NoLines = true },
		Streaks = { Count = 5, Width = 2, Height = 6.6, Speed = -0.5, Alpha = 0.25, Color = C(150, 220, 255) },
		Layers = {
			{ "cristal", At = "suelo", Rate = 10, Size = { 0.3, 1.5 }, Life = { 1, 1.6 }, Up = true, Lift = 0.4, Alpha = 0.03 },
			{ "esquirla", At = "lados", Rate = 12, Size = { 0.13, 0.06 }, Life = { 1.2, 2 }, Speed = 0.5, Spread = 180, Rise = -1.6, Spin = 90, Tilt = { 0, 360 }, Color = WHITE },
		} },
}

-- ENTRADAS al ring (Config/Cosmetics → Entrances). Origen = los pies del boxeador.
E.Entrances = {
	chispazo = { -- Raro: un chispazo corto
		{ "rayo", N = 6, At = 2.6, Size = { 1.5, 1.7 }, Life = { 0.08, 0.2 }, Tilt = { 0, 360 }, Color = C(255, 214, 90) },
		{ "esquirla", N = 14, At = 2.6, Size = { 0.18, 0.02 }, Life = { 0.3, 0.6 }, Speed = 8, Spread = 180, Rise = -8, Color = C(255, 224, 130) } },
	llamarada = { -- Épico: aro de fuego que se levanta
		ground(ORANGE, 4.4, 0), { "llama", N = 14, Spots = 8, Radius = 1.9, Size = { 1.1, 1.9 }, Life = { 0.5, 0.9 }, Up = true, Color = C(255, 90, 14) },
		{ "zarza", N = 8, T = 0.25, Spots = 8, Radius = 2, Size = { 1.6, 2.2 }, Life = { 0.5, 0.8 }, Up = true, Color = C(255, 110, 20) },
		{ "esquirla", N = 24, Spots = 6, Radius = 1.6, Size = { 0.16, 0.02 }, Life = { 0.7, 1.3 }, Speed = 6, Spread = 30, Rise = 3, Color = C(255, 160, 50) } },
	superestrella = { -- Legendario: reflector, estrella gigante y lluvia de estrellas
		{ "aura", Life = 2.4, Spec = { Color = GOLD, Ring = { "anillo", 3, 40, 0 }, Streaks = { Count = 8, Width = 2.6, Height = 11, Speed = -0.5, Alpha = 0.05, Color = C(255, 206, 96) } } },
		{ "estrella", N = 1, T = 0.35, At = 3, Size = { 1, 5 }, Life = { 0.55, 0.55 }, Color = C(255, 220, 130), Z = -1.5 }, wave(GOLD, 5, 0.4, 0.5), ground(GOLD, 7.5, 0.4), ground(C(255, 226, 150), 5, 0.6),
		{ "estrella", N = 30, T = 0.4, At = 3, Size = { 0.55, 0.04 }, Life = { 0.7, 1.5 }, Speed = 11, Spread = 180, Rise = -5, Tilt = { -20, 20 }, Color = C(255, 224, 150) },
		{ "estrella", N = 18, T = 0.9, Spots = 8, Radius = 2.8, At = 8, Size = { 0.5, 0.05 }, Life = { 1, 1.6 }, Speed = 0.3, Spread = 180, Rise = -5, Color = C(255, 206, 110) } },
	cometa_invierno = { -- Legendario: un cometa cae y estalla en cristales
		{ "cometa", Life = 0.7, Size = 2.2, Color = C(120, 214, 255) },
		{ "estrella", N = 1, T = 0.7, At = 1, Size = { 5, 1.5 }, Life = { 0.35, 0.35 }, Color = WHITE }, ground(ICE, 8, 0.7), ground(WHITE, 5.5, 0.85), wave(ICE, 4.6, 0.7, 0.4),
		{ "fisura", N = 1, T = 0.7, Size = { 1, 4.2 }, Life = { 1.5, 1.5 }, Floor = true, Color = C(110, 206, 255) },
		{ "cristal", N = 18, T = 0.75, Spots = 9, Radius = 2.7, Size = { 0.5, 2.1 }, Life = { 1, 1.5 }, Up = true, Lift = 0.4, Color = C(150, 224, 255) },
		{ "esquirla", N = 34, T = 0.7, At = 0.5, Size = { 0.2, 0.04 }, Life = { 0.7, 1.4 }, Speed = 15, Spread = 80, Rise = -14, Spin = 160, Color = WHITE } },
}

-- FESTEJOS. Los que no tienen receta propia usan la de su rareza con el color del festejo. Común: sin efectos.
E.EmoteTier = {
	Raro = function(c) return { { "aura", Spec = { Color = c, Ring = { "anillo", 1.7, 20, 0.35 } } } } end,
	Epico = function(c)
		return { ground(c, 3.6, 0), { "aura", Spec = { Color = c, Ring = { "anillo", 2, 30, 0.1 },
			Layers = { { "esquirla", At = "suelo", Rate = 10, Size = { 0.15, 0.02 }, Life = { 0.8, 1.4 }, Speed = 2, Spread = 25, Rise = 3 } } } } }
	end,
	Legendario = function(c)
		local list = { ground(c, 5.5, 0), ground(WHITE, 4, 0.15), { "aura", Spec = { Color = c, Ring = { "anillo", 2.8, 40, 0 },
			Streaks = { Count = 6, Width = 2.2, Height = 7, Speed = 0.8, Alpha = 0.15 }, Ribbon = { Count = 3, Width = 1.1, Radius = 2.2, Rise = 2, Alpha = 0.05 },
			Layers = { { "estrella", At = "lados", Rate = 6, Size = { 0.45, 0.03 }, Life = { 0.4, 0.9 }, Speed = 0.2, Spread = 180 } } } } }
		for i = 0, 2 do
			table.insert(list, { "estrella", N = 16, T = 0.3 + i * 0.9, At = 5.5, Size = { 0.5, 0.04 }, Life = { 0.8, 1.4 }, Speed = 9, Spread = 180, Rise = -7, Color = i % 2 == 0 and c or WHITE })
		end
		return list
	end,
}
E.Emotes = {
	superheroe = { -- Mítico: el golpe contra el piso lo parte en luz (T = momento del aterrizaje)
		{ "fisura", N = 1, T = 1.28, Size = { 1.2, 6 }, Life = { 1.9, 1.9 }, Floor = true, Color = C(255, 60, 60) }, ground(C(255, 60, 70), 9, 1.28), ground(GOLD, 6.5, 1.38), ground(WHITE, 4.5, 1.48), wave(C(255, 80, 60), 5, 1.28, 0.4),
		{ "estrella", N = 1, T = 1.28, At = 0.8, Size = { 4.6, 1.5 }, Life = { 0.3, 0.3 }, Color = C(255, 210, 170) },
		{ "zarza", N = 18, T = 1.33, Spots = 9, Radius = 3, Size = { 1.8, 2.8 }, Life = { 0.6, 1.1 }, Up = true, Color = C(255, 56, 40) },
		{ "esquirla", N = 46, T = 1.28, At = 0.4, Size = { 0.26, 0.04 }, Life = { 0.6, 1.3 }, Speed = 17, Spread = 75, Rise = -16, Color = C(255, 170, 80) },
		{ "aura", T = 1.43, Spec = { Color = C(255, 50, 50), Ring = { "anillo", 3.4, 30, 0 }, Streaks = { Count = 7, Width = 2.4, Height = 9, Speed = 1.1, Alpha = 0.1, Color = C(255, 110, 70) },
			Ribbon = { Count = 4, Width = 1.4, Radius = 2.4, Rise = 1.6, Alpha = 0 } } } },
	giro_cabeza = { -- Mítico: tornado
		ground(C(190, 90, 255), 7, 0), ground(C(90, 200, 255), 5, 0.2), { "nebula", N = 1, Size = { 1, 5 }, Life = { 2.6, 2.6 }, Floor = true, Spin = 260, Color = C(170, 90, 255) },
		{ "aura", Spec = { Color = C(180, 90, 255), Ring = { "anillo", 3.4, 160, 0 }, Orbit = { { "anillo", 2.2, 1.4, 8, 5 }, { "anillo", 2.7, 3, -10, 6 }, { "anillo", 3.3, 4.8, 8, 7, C(90, 200, 255) } },
			Ribbon = { Count = 7, Width = 1.6, Radius = 2.5, Rise = 0.8, Alpha = 0, Flat = true },
			Layers = { { "estrella", At = "lados", Rate = 10, Size = { 0.5, 0.03 }, Life = { 0.3, 0.7 }, Speed = 3, Spread = 180, Color = STAR } } } },
		{ "estrella", N = 30, T = 1.9, At = 3, Size = { 0.6, 0.04 }, Life = { 0.6, 1.1 }, Speed = 14, Spread = 180, Color = STAR }, wave(C(180, 90, 255), 6, 1.9, 0.45) },
}

-- REMATES (KO). Origen = el punto del golpe; Floor se dibuja en la lona. Lines = cuántas líneas de velocidad en pantalla.
E.Finishers = {
	golpe_final = { Lines = 14 }, -- Común: solo el golpe
	rayo = { Lines = 20, { "rayo", N = 5, Size = { 2, 2.2 }, Life = { 0.1, 0.22 }, Tilt = { 0, 360 }, Color = C(255, 226, 70) }, sparks(C(255, 230, 90), 10, 0.22) },
	sakura = { Lines = 26, wave(C(255, 130, 190), 3), { "petalo", N = 34, Size = { 0.6, 0.45 }, Life = { 1, 1.8 }, Speed = 7, Spread = 180, Rise = -2, Spin = 160, Tilt = { 0, 360 }, Color = C(255, 120, 180) },
		{ "petalo", N = 18, T = 0.5, At = 3, Size = { 0.5, 0.4 }, Life = { 1, 1.6 }, Speed = 2, Spread = 180, Rise = -2.4, Spin = 120, Tilt = { 0, 360 }, Color = C(255, 160, 206) } },
	tormenta = { Lines = 26, wave(C(60, 160, 255), 3.2), { "voluta", N = 7, Size = { 1.6, 2.2 }, Life = { 0.35, 0.6 }, Tilt = { 0, 360 }, Spin = 200, Color = C(60, 150, 255) },
		{ "rayo", N = 5, T = 0.1, Size = { 2.2, 2.4 }, Life = { 0.08, 0.2 }, Tilt = { 0, 360 }, Color = C(130, 200, 255) } },
	sol_rojo = { Lines = 34, -- Legendario: un sol detrás del rival
		{ "anillo", N = 1, Size = { 1, 4.2 }, Life = { 1.3, 1.3 }, Spin = 60, Z = -2.5, Color = C(255, 70, 30), Alpha = 0 }, { "halo", N = 1, Size = { 2, 5 }, Life = { 1.3, 1.3 }, Z = -2.6, Color = C(255, 60, 24), Alpha = 0.2 },
		{ "estrella", N = 1, Size = { 4.6, 2.4 }, Life = { 0.35, 0.35 }, Color = C(255, 170, 80) }, wave(C(255, 70, 40), 5, 0, 0.4), wave(GOLD, 3.6, 0.1, 0.4), ground(C(255, 110, 40), 7, 0.05),
		{ "zarza", N = 14, T = 0.15, Spots = 8, Radius = 2.4, Size = { 1.6, 2.6 }, Life = { 0.6, 1 }, Up = true, Grounded = true, Color = C(255, 64, 20) },
		sparks(C(255, 170, 70), 34, 0.34), speedlines(C(255, 180, 90), 20, 40) },
	supernova = { Lines = 46, -- Mítico: se contrae, estalla y deja una galaxia
		{ "estrella", N = 1, Size = { 0.6, 2.4 }, Life = { 0.3, 0.3 }, Spin = 200, Color = STAR }, { "nebula", N = 1, T = 0.22, Size = { 0.8, 6.4 }, Life = { 1.5, 1.5 }, Spin = 150, Z = -2.5, Color = C(160, 90, 255), Alpha = 0 },
		{ "estrella", N = 1, T = 0.22, Size = { 7.5, 2 }, Life = { 0.45, 0.45 }, Color = WHITE }, wave(C(190, 120, 255), 7.5, 0.22, 0.5), wave(C(90, 200, 255), 5.5, 0.32, 0.5), wave(C(255, 150, 220), 4, 0.42, 0.5),
		ground(C(190, 120, 255), 10, 0.24), ground(C(90, 200, 255), 7.5, 0.36), { "fisura", N = 1, T = 0.24, Size = { 1.5, 6 }, Life = { 1.4, 1.4 }, Floor = true, Color = C(180, 100, 255) },
		{ "esquirla", N = 34, T = 0.22, Size = { 0.6, 0.3 }, Life = { 0.14, 0.26 }, Speed = 50, Spread = 180, Radial = true, Squash = 1.6, Color = STAR },
		{ "estrella", N = 40, T = 0.24, Size = { 0.75, 0.05 }, Life = { 0.7, 1.5 }, Speed = 11, Spread = 180, Color = STAR },
		{ "anillo", N = 1, T = 0.3, Size = { 1, 4.6 }, Life = { 1.2, 1.2 }, Spin = 220, Color = C(120, 170, 255), Alpha = 0.05 } },
}
return E
