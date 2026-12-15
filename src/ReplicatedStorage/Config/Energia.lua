-- Energía de guantes y auras (v5, 2026-12-14). Cada cosmético es una receta: qué hojas usa, cómo se mueven y de qué
-- color son. El dibujo lo hace ReplicatedStorage/Energia.lua; las hojas salen de tools/vfx/energia.py.
-- Las hojas son intensidad (alfa) y se suman a la luz: con Bright alto el centro se quema a blanco y queda la orilla
-- de color, como la energía de anime. Solo visual.
--
-- Capa (Layers) = { hoja, At, Rate por segundo, Size {inicio, fin} en studs (medio lado del cuadro), Life {mín, máx}, y opcionales:
--   Speed, Spread (grados), Rise (aceleración hacia arriba, negativa = cae), Spin (grados/s), Z (hacia la cámara;
--   negativo = detrás de la pieza), Alpha (transparencia en el punto más visible), Color, Light (0 = oscuro/opaco,
--   1 = luz), Bright, Up (siempre derecha: llamas), Tilt (giro al nacer en grados, {mín, máx}) }
--   At en guantes: "puno", "muneca", "brazo". En auras: "suelo", "lados" (a los lados del cuerpo, según la cámara),
--   "atras", "cuerpo".
-- Guantes: Ribbon = listones curvos que envuelven del puño al antebrazo { Count, Width, Bulge, Speed, Alpha };
--   Ring = aros { Count, Size, Speed, Travel }; Rim = contorno de luz; Halo = { tamaño, transparencia }.
--   Burst = lo que sale despedido al conectar { hoja, cantidad, tamaño, velocidad, vida }.
-- Auras: Ring = { hoja, radio, giro, Alpha }; Streaks = rayos finos verticales { Count, Width, Height, Speed, Alpha };
--   Ribbon = remolinos { Count, Width, Radius, Rise (segundos por vuelta), Turn, Alpha }; Crown = aro sobre la cabeza.
local C = Color3.fromRGB
local E = {}

E.Textures = {
	llama = "rbxassetid://92842233576761", sombra = "rbxassetid://87694417366200", voluta = "rbxassetid://108266257501857",
	rayo = "rbxassetid://71727130611115", esquirla = "rbxassetid://129160430984223", cristal = "rbxassetid://114666956139290",
	pluma = "rbxassetid://92692597976891", golpe = "rbxassetid://93594885631737", trazo = "rbxassetid://136448838381298",
	anillo = "rbxassetid://94327749275543", hebras = "rbxassetid://123092500433043", nebula = "rbxassetid://70501730271643",
	halo = "rbxassetid://133344717740725", zarza = "rbxassetid://73567658063245",
}
-- Cómo se reproduce cada hoja: número = bucle a esos cuadros por segundo; Once = una vez; Pick = un cuadro al azar.
E.Play = { llama = 16, zarza = 14, sombra = 12, voluta = "Once", golpe = "Once", rayo = "Pick", esquirla = "Pick", cristal = "Pick", pluma = "Pick" }

E.Bright = 1.5 -- cuánto se quema el centro
E.MobileRate = 0.55 -- partículas en celular
E.Rim = { Scale = 1.16, Back = 0.8, White = 0.2 } -- borde grueso de luz: tamaño, cuánto se aleja de la cámara, blanco
E.StepHz = { 60, 30 } -- actualizaciones por segundo de listones y posiciones (PC, celular)

local VIOLET, ORANGE, RED, ICE, GOLD = C(142, 44, 255), C(255, 104, 18), C(255, 50, 22), C(120, 200, 255), C(255, 176, 48)
E.Gloves = {
	plasma = { Color = VIOLET, Rim = true, Halo = { 2, 0.78 },
		Ribbon = { Count = 3, Width = 1.05, Bulge = 1.2, Speed = 1.1, Alpha = 0 },
		Layers = {
			{ "llama", At = "brazo", Rate = 9, Size = { 0.72, 0.95 }, Life = { 0.45, 0.75 }, Z = -0.7, Up = true, Alpha = 0.05 },
			{ "llama", At = "puno", Rate = 4, Size = { 0.62, 0.78 }, Life = { 0.45, 0.7 }, Z = -0.8, Up = true, Alpha = 0.15 },
			{ "voluta", At = "puno", Rate = 2.2, Size = { 0.85, 1.1 }, Life = { 0.5, 0.75 }, Z = -0.5, Tilt = { 0, 360 } },
			{ "esquirla", At = "brazo", Rate = 7, Size = { 0.26, 0.07 }, Life = { 0.5, 0.9 }, Speed = 2, Spread = 180, Rise = 1.5, Tilt = { -35, 35 }, Color = C(190, 90, 255) },
		}, Burst = { "voluta", 5, 1.3, 1.5, 0.32 } },
	lava = { Color = ORANGE, Rim = true, Halo = { 2.4, 0.8 },
		Layers = { -- pesada: llama corta pegada al guante, gotas que caen y brasas que suben
			{ "llama", At = "puno", Rate = 5.6, Size = { 0.61, 0.77 }, Life = { 0.4, 0.7 }, Z = -0.55, Up = true, Alpha = 0.1 },
			{ "llama", At = "muneca", Rate = 2.4, Size = { 0.47, 0.58 }, Life = { 0.4, 0.6 }, Z = -0.6, Up = true, Alpha = 0.25, Color = C(255, 60, 10) },
			{ "esquirla", At = "puno", Rate = 4, Size = { 0.21, 0.11 }, Life = { 0.4, 0.6 }, Rise = -14, Color = C(255, 140, 30) },
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.11, 0.02 }, Life = { 0.7, 1.2 }, Speed = 1.2, Spread = 70, Rise = 4, Tilt = { -60, 60 } },
		}, Burst = { "esquirla", 12, 0.30, 8, 0.4 } },
	dragon = { Color = RED, Rim = true, Halo = { 2.2, 0.84 },
		Ribbon = { Count = 1, Width = 2.03, Bulge = 1.45, Speed = 2.4, Alpha = 0, Color = C(255, 96, 22) }, -- cuerpo del dragón: un solo listón grueso
		Layers = {
			{ "llama", At = "brazo", Rate = 6.4, Size = { 0.85, 1.11 }, Life = { 0.5, 0.85 }, Z = -0.7, Up = true, Alpha = 0.05 },
			{ "llama", At = "puno", Rate = 4.0, Size = { 0.79, 1.00 }, Life = { 0.5, 0.8 }, Z = -0.8, Up = true, Alpha = 0.1, Color = C(255, 120, 24) },
			{ "voluta", At = "brazo", Rate = 1.8, Size = { 0.84, 1.14 }, Life = { 0.5, 0.7 }, Z = -0.4, Tilt = { 0, 360 }, Color = C(255, 130, 30) },
			{ "esquirla", At = "brazo", Rate = 8, Size = { 0.14, 0.03 }, Life = { 0.6, 1.1 }, Speed = 1.6, Spread = 60, Rise = 5, Tilt = { -60, 60 }, Color = C(255, 160, 50) },
		}, Burst = { "llama", 6, 1.44, 2, 0.36 } },
	galaxia = { Color = C(132, 84, 255), Rim = true, Halo = { 2.7, 0.72 },
		Ribbon = { Count = 2, Width = 0.74, Bulge = 1.0, Speed = 0.6, Alpha = 0.2, Color = C(190, 130, 255) },
		Layers = {
			{ "nebula", At = "muneca", Rate = 1.4, Size = { 1.65, 1.78 }, Life = { 1.6, 1.9 }, Spin = 70, Z = -0.7, Alpha = 0.1, Tilt = { 0, 360 } },
			{ "esquirla", At = "brazo", Rate = 11, Size = { 0.18, 0.01 }, Life = { 0.5, 1.2 }, Speed = 0.3, Spread = 180, Color = C(214, 200, 255) },
		}, Burst = { "nebula", 2, 1.92, 0, 0.4 } },
	celestiales = { Color = GOLD, Halo = { 2.6, 0.78 },
		Ring = { Count = 1, Size = 1.75, Speed = 0.7, Travel = 0.08 },
		Ribbon = { Count = 2, Width = 0.61, Bulge = 0.9, Speed = 0.5, Alpha = 0.15 },
		Layers = {
			{ "pluma", At = "brazo", Rate = 2.2, Size = { 0.43, 0.35 }, Life = { 1.2, 1.7 }, Speed = 0.5, Spread = 180, Rise = -0.9, Spin = 40, Tilt = { -70, 70 }, Alpha = 0.1 },
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.17, 0.01 }, Life = { 0.5, 0.9 }, Speed = 0.5, Spread = 180, Rise = 1, Color = C(255, 226, 150) },
		}, Burst = { "pluma", 8, 0.48, 4, 0.5 } },
	oro = { Color = GOLD, Ring = { Count = 2, Size = 1.6, Speed = 1.2, Travel = 0.3 },
		Layers = { { "esquirla", At = "puno", Rate = 7, Size = { 0.28, 0.01 }, Life = { 0.3, 0.6 }, Speed = 0.1, Spread = 180, Color = C(255, 224, 140) } },
		Burst = { "esquirla", 12, 0.36, 7, 0.35 } },
	corona = { Color = C(255, 206, 96), Halo = { 2.3, 0.84 }, Ring = { Count = 1, Size = 1.8, Speed = 1.4, Travel = 0.12 },
		Ribbon = { Count = 2, Width = 0.7, Bulge = 0.9, Speed = 0.8, Alpha = 0.1 },
		Layers = {
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.24, 0.01 }, Life = { 0.4, 0.8 }, Speed = 0.6, Spread = 40, Rise = 2 },
		}, Burst = { "esquirla", 12, 0.36, 7, 0.35 } },
	diamante = { Color = C(176, 224, 255),
		Layers = {
			{ "cristal", At = "muneca", Rate = 2.4, Size = { 0.14, 0.56 }, Life = { 0.7, 1 }, Z = -0.3, Alpha = 0.25, Tilt = { -70, 70 } },
			{ "esquirla", At = "puno", Rate = 8, Size = { 0.29, 0.01 }, Life = { 0.25, 0.5 }, Speed = 0.1, Spread = 180 },
		}, Burst = { "cristal", 7, 0.54, 5, 0.35 } },
	escarcha_2026 = { Color = ICE, Rim = true, Halo = { 2.6, 0.8 },
		Ribbon = { Count = 2, Width = 0.81, Bulge = 1.1, Speed = -0.6, Alpha = 0.2, Color = C(190, 232, 255) },
		Layers = {
			{ "cristal", At = "brazo", Rate = 4.5, Size = { 0.17, 0.73 }, Life = { 0.7, 1.1 }, Z = -0.5, Alpha = 0.1, Tilt = { -80, 80 } },
			{ "sombra", At = "brazo", Rate = 2, Size = { 0.66, 1.12 }, Life = { 0.9, 1.3 }, Rise = -1.4, Z = -0.7, Alpha = 0.8, Tilt = { 150, 210 }, Color = C(190, 225, 245) }, -- vaho que cae
			{ "esquirla", At = "brazo", Rate = 7, Size = { 0.11, 0.04 }, Life = { 0.8, 1.3 }, Speed = 0.4, Spread = 180, Rise = -2.2, Spin = 120, Tilt = { 0, 360 } },
		}, Burst = { "cristal", 9, 0.66, 6, 0.4 } },
	vortice = { Color = C(38, 128, 255), Halo = { 2.2, 0.84 },
		Ribbon = { Count = 3, Width = 0.81, Bulge = 1.0, Speed = 5.2, Alpha = 0.05 }, -- viento que gira rápido
		Layers = { { "voluta", At = "brazo", Rate = 4, Size = { 0.55, 0.74 }, Life = { 0.3, 0.45 }, Z = -0.4, Spin = 260, Tilt = { 0, 360 } } },
		Burst = { "voluta", 6, 1.14, 2, 0.28 } },
	cromo = { Color = C(206, 220, 244), Ring = { Count = 1, Size = 1.5, Speed = 2, Travel = 0.55 },
		Layers = { { "esquirla", At = "puno", Rate = 5, Size = { 0.35, 0.01 }, Life = { 0.2, 0.4 }, Speed = 0.1, Spread = 180 } },
		Burst = { "esquirla", 9, 0.36, 7, 0.3 } },
	neon_cian = { Color = C(20, 220, 255), Ring = { Count = 2, Size = 1.6, Speed = 1.6, Travel = 0.7 },
		Layers = { { "rayo", At = "puno", Rate = 3, Size = { 0.9, 1 }, Life = { 0.06, 0.1 }, Z = 0.2, Tilt = { 0, 360 } } },
		Burst = { "rayo", 5, 0.96, 2, 0.14 } },
	neon_rosa = { Color = C(255, 40, 180), Ribbon = { Count = 3, Width = 0.54, Bulge = 1.1, Speed = 2, Alpha = 0.1 }, Layers = {},
		Burst = { "voluta", 5, 1.02, 2, 0.28 } },
	naranja = { Color = C(255, 120, 20), Layers = { { "llama", At = "puno", Rate = 4.8, Size = { 0.47, 0.61 }, Life = { 0.35, 0.6 }, Z = -0.5, Up = true, Alpha = 0.2 } },
		Burst = { "llama", 4, 0.96, 2, 0.3 } },
	azul = { Color = C(50, 120, 255), Layers = { { "rayo", At = "puno", Rate = 5, Size = { 0.9, 1.1 }, Life = { 0.05, 0.1 }, Z = 0.15, Tilt = { 0, 360 } } },
		Burst = { "rayo", 5, 0.90, 2, 0.14 } },
	negro = { Color = C(26, 22, 34), Layers = { { "sombra", At = "puno", Rate = 5, Size = { 0.53, 0.73 }, Life = { 0.5, 0.8 }, Z = -0.4, Up = true, Alpha = 0.35, Light = 0, Bright = 1 } },
		Burst = { "sombra", 5, 0.90, 2, 0.35 } },
	morado = { Color = C(140, 60, 235), Layers = { { "voluta", At = "puno", Rate = 2.5, Size = { 0.49, 0.65 }, Life = { 0.4, 0.6 }, Z = -0.4, Tilt = { 0, 360 } } },
		Burst = { "voluta", 4, 0.90, 2, 0.28 } },
	rosa = { Color = C(255, 120, 190), Layers = { { "pluma", At = "puno", Rate = 2.5, Size = { 0.24, 0.20 }, Life = { 0.8, 1.2 }, Speed = 0.7, Spread = 180, Rise = -1, Spin = 90, Tilt = { 0, 360 } } },
		Burst = { "pluma", 6, 0.27, 4, 0.4 } },
	verde = { Color = C(60, 220, 110), Ribbon = { Count = 1, Width = 0.68, Bulge = 1, Speed = 1.4, Alpha = 0.25 }, Layers = {}, Burst = { "voluta", 4, 0.84, 2, 0.28 } },
	turquesa = { Color = C(30, 214, 200), Ribbon = { Count = 2, Width = 0.57, Bulge = 0.85, Speed = -1.6, Alpha = 0.25 }, Layers = {}, Burst = { "voluta", 4, 0.84, 2, 0.28 } },
	blanco = { Color = C(224, 230, 246), Layers = { { "esquirla", At = "puno", Rate = 3, Size = { 0.24, 0.01 }, Life = { 0.3, 0.5 }, Speed = 0.1, Spread = 180 } },
		Burst = { "esquirla", 7, 0.30, 6, 0.3 } },
	basicos = { Color = C(200, 206, 220), Layers = { { "esquirla", At = "puno", Rate = 1.2, Size = { 0.15, 0.01 }, Life = { 0.3, 0.5 }, Speed = 0.1, Spread = 180 } },
		Burst = { "esquirla", 5, 0.24, 6, 0.26 } },
	clasico = { Color = C(230, 234, 244), Layers = {}, Burst = { "esquirla", 5, 0.24, 6, 0.26 } },
}

E.Auras = {
	White = { Color = C(176, 186, 255), Ring = { "anillo", 2.3, 22, 0 }, Dust = 0.86,
		Streaks = { Count = 5, Width = 2.1, Height = 6.4, Speed = 0.75, Alpha = 0.15 },
		Ribbon = { Count = 4, Width = 1.1, Radius = 2.1, Rise = 2.2, Turn = 0.5, Alpha = 0 },
		Layers = {
			{ "zarza", At = "lados", Rate = 2.6, Size = { 2.3, 2.9 }, Life = { 0.45, 0.8 }, Up = true, Alpha = 0, Bright = 1.2 },
			{ "zarza", At = "atras", Rate = 1.8, Size = { 3, 3.6 }, Life = { 0.5, 0.9 }, Up = true, Alpha = 0.2, Bright = 1.1 },
			{ "voluta", At = "lados", Rate = 1.4, Size = { 1.19, 1.54 }, Life = { 0.5, 0.75 }, Tilt = { -50, 50 }, Alpha = 0.35 },
			{ "esquirla", At = "suelo", Rate = 14, Size = { 0.14, 0.03 }, Life = { 0.8, 1.5 }, Speed = 1.4, Spread = 20, Rise = 3 },
		} },
	Fire = { Color = C(255, 92, 10), Ring = { "anillo", 2.3, 34, 0 }, Dust = 0.86,
		Streaks = { Count = 3, Width = 1.9, Height = 5.6, Speed = 1, Alpha = 0.35, Color = C(255, 150, 40) },
		Ribbon = { Count = 2, Width = 1.1, Radius = 2, Rise = 1.6, Turn = 0.7, Alpha = 0.1, Color = C(255, 110, 16) },
		Layers = {
			{ "zarza", At = "lados", Rate = 4, Size = { 2.3, 2.9 }, Life = { 0.45, 0.8 }, Up = true, Alpha = 0, Color = C(255, 96, 6), Bright = 1.25 },
			{ "zarza", At = "atras", Rate = 2.6, Size = { 3.1, 3.8 }, Life = { 0.5, 0.9 }, Up = true, Alpha = 0.1, Color = C(255, 70, 4), Bright = 1.2 },
			{ "llama", At = "atras", Rate = 2, Size = { 3.2, 3.8 }, Life = { 0.7, 1.1 }, Up = true, Alpha = 0.72, Color = C(255, 50, 4), Bright = 1 },
			{ "esquirla", At = "suelo", Rate = 18, Size = { 0.14, 0.02 }, Life = { 0.8, 1.6 }, Speed = 2, Spread = 25, Rise = 4.5, Tilt = { -50, 50 }, Color = C(255, 150, 50) },
		} },
	Lightning = { Color = C(52, 132, 255), Ring = { "anillo", 2.2, -60, 0.1 }, Dust = 0.9,
		Streaks = { Count = 2, Width = 1.6, Height = 5.5, Speed = 2, Alpha = 0.45 },
		Layers = { -- descargas que brincan: nada de listones suaves
			{ "rayo", At = "lados", Z = -1, Rate = 9, Size = { 2.44, 2.55 }, Life = { 0.06, 0.13 }, Tilt = { -22, 22 } },
			{ "rayo", At = "atras", Z = -1.5, Rate = 6, Size = { 3.13, 3.25 }, Life = { 0.06, 0.14 }, Tilt = { -40, 40 } },
			{ "rayo", At = "suelo", Rate = 8, Size = { 0.93, 0.99 }, Life = { 0.05, 0.1 }, Tilt = { 60, 120 } },
			{ "esquirla", At = "cuerpo", Rate = 9, Size = { 0.15, 0.01 }, Life = { 0.2, 0.4 }, Speed = 5, Spread = 180 },
		} },
	Stars = { Color = C(134, 92, 255), Ring = { "nebula", 3, 26, 0 }, Dust = 0.9,
		Ribbon = { Count = 3, Width = 1.08, Radius = 2, Rise = 3.4, Turn = 0.9, Alpha = 0.1, Color = C(196, 150, 255) },
		Layers = {
			{ "nebula", At = "atras", Rate = 0.9, Size = { 3.48, 3.77 }, Life = { 2, 2.4 }, Spin = 40, Alpha = 0.35, Tilt = { 0, 360 } },
			{ "esquirla", At = "lados", Rate = 16, Size = { 0.29, 0.01 }, Life = { 0.5, 1.4 }, Speed = 0.2, Spread = 180, Color = C(224, 212, 255) },
		} },
	Ice = { Color = C(84, 190, 246), Ring = { "anillo", 2.2, 10, 0.1 }, Dust = 0.8,
		Ribbon = { Count = 2, Width = 1.62, Radius = 2.1, Rise = 3, Turn = -0.4, Alpha = 0.1, Color = C(150, 226, 255) },
		Layers = {
			{ "cristal", At = "suelo", Rate = 9, Size = { 0.29, 1.28 }, Life = { 1, 1.6 }, Up = true, Lift = 0.4, Alpha = 0.05 }, -- picos que crecen del piso
			{ "esquirla", At = "lados", Rate = 14, Size = { 0.14, 0.07 }, Life = { 1.2, 2 }, Speed = 0.5, Spread = 180, Rise = -1.6, Spin = 90, Tilt = { 0, 360 } },
			{ "sombra", At = "suelo", Rate = 4, Size = { 1.24, 1.86 }, Life = { 1, 1.6 }, Up = true, Alpha = 0.86, Color = C(190, 230, 250) },
		} },
	Divine = { Color = C(255, 170, 40), Ring = { "anillo", 2.3, 16, 0 }, Dust = 0.86, Crown = { 1.05, 3.6 },
		Streaks = { Count = 6, Width = 2.2, Height = 7.6, Speed = -0.35, Alpha = 0.1, Color = C(255, 196, 84) }, -- columna de luz que baja
		Layers = {
			{ "pluma", At = "lados", Rate = 4.5, Size = { 0.55, 0.46 }, Life = { 1.8, 2.6 }, Speed = 0.4, Spread = 180, Rise = -0.8, Spin = 35, Tilt = { -60, 60 }, Alpha = 0.05 },
			{ "esquirla", At = "suelo", Rate = 8, Size = { 0.15, 0.01 }, Life = { 1, 1.6 }, Speed = 1.4, Spread = 15, Rise = 2 },
		} },
	Shadow = { Color = C(26, 10, 48), Ring = { "anillo", 2.4, -18, 0.05 }, RingColor = C(118, 40, 220), Dust = 0.9,
		Ribbon = { Count = 2, Width = 1.49, Radius = 2, Rise = 3, Turn = -0.6, Alpha = 0.1, Color = C(126, 44, 232) },
		Layers = { -- lenguas densas y oscuras, con filo violeta
			{ "llama", At = "atras", Rate = 4, Size = { 2.98, 3.47 }, Life = { 0.9, 1.4 }, Up = true, Alpha = 0.2, Color = C(120, 36, 226) },
			{ "sombra", At = "lados", Rate = 6, Size = { 1.74, 2.36 }, Life = { 0.8, 1.4 }, Up = true, Alpha = 0.2, Light = 0, Bright = 1 },
			{ "sombra", At = "atras", Rate = 5, Size = { 2.60, 3.22 }, Life = { 0.9, 1.4 }, Up = true, Alpha = 0.12, Light = 0, Bright = 1 },
		} },
	Silver = { Color = C(168, 190, 222), Ring = { "anillo", 2.2, 90, 0.25 }, Dust = 0.84,
		Ribbon = { Count = 6, Width = 1.35, Radius = 2.1, Rise = 1.3, Turn = 2.6, Alpha = 0.1, Flat = true }, -- viento: giros bajos y rápidos
		Layers = {
			{ "voluta", At = "lados", Rate = 3.5, Size = { 1.26, 1.82 }, Life = { 0.35, 0.55 }, Spin = 160, Tilt = { 0, 360 }, Alpha = 0.2 },
			{ "esquirla", At = "suelo", Rate = 6, Size = { 0.11, 0.01 }, Life = { 0.6, 1 }, Speed = 2.5, Spread = 70, Rise = 1 },
		} },
}
return E
