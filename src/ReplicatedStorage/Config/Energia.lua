-- Energía de guantes, auras, entradas, festejos y remates (v6, 2026-12-15). Cada cosmético es una receta: qué hojas
-- usa, cómo se mueven y de qué color son. El dibujo lo hace ReplicatedStorage/Energia.lua; las hojas salen de
-- tools/vfx/energia.py. Solo visual.
--
-- ESCALA DE RAREZAS (regla para cualquier cosmético nuevo):
--   Común       sin efectos en guantes; en auras, solo el aro del piso y dos arcos bajos.
--   Raro        brillo sutil (Halo). En auras, descargas o arcos chicos.
--   Épico       efectos pequeños pegados al guante (grietas que brillan, chispas, una voluta) e impacto un poco especial.
--   Legendario  borde de luz en guante y antebrazo, cordones (Coil), volutas, figura propia al impactar.
--   Mítico      todo lo anterior más grande y con su criatura o figura; doble onda y líneas de velocidad al impactar,
--               sonido propio (Config/Cosmetics → HitSound) y encendido de los guantes al entrar al ring (Rise).
-- LÍMITE (Carlos, 2026-12-15): lo de un GUANTE vive entre el puño y el codo. Lo que rodea el cuerpo es solo del AURA.
--   E.Reach es cuánto puede separarse del eje codo-puño; lo comprueba tools/vfx/alcance.lua.
-- Todas las hojas suman luz: ninguna capa es oscura ni opaca (Carlos, 2026-12-15: el humo negro no combinaba).
--
-- Capa (Layers) = { hoja, At, Rate por segundo, Size {inicio, fin} en studs (medio lado del cuadro), Life {mín, máx}, y opcionales:
--   Speed, Spread (grados), Rise (aceleración hacia arriba, negativa = cae), Spin (grados/s), Z (hacia la cámara;
--   negativo = detrás de la pieza), Alpha (transparencia en el punto más visible), Color, Bright, Up (siempre derecha:
--   llamas), Tilt (giro al nacer en grados, {mín, máx}) }
--   At en guantes: "puno", "muneca", "brazo". En auras: "suelo", "lados" (a los lados del cuerpo, según la cámara),
--   "atras", "cuerpo".
-- Guantes: Coil = cordón que rodea de verdad el antebrazo y el guante { Tex, Strands, Turns, Radius, Width {codo, puño},
--     Speed, Color }; Ring = aros { Count, Size, Speed, Travel };
--   Rim = contorno de luz (true = guante y antebrazo, "guante" = solo guante, delgado); Halo = { tamaño, transparencia }; Wing = tamaño del ala en la muñeca.
--   Burst = lo que suelta el guante al conectar { hoja, cantidad, tamaño, velocidad, vida }.
--   Head = cabeza de dragón que asoma de la muñeca (tamaño);
--   Curl = volutas que nacen en la orilla del guante { Count, Size, Width, Life (s), Color };
--   Impact = pasos del impacto; Rise = encendido de cada guante al entrar al ring (ver Pasos).
--   Sign = figura en la tienda, detrás del guante { hoja, tamaño, giro, grados por segundo }.
-- Auras: Ring = { hoja, radio, giro, Alpha }; Streaks = rayos finos verticales { Count, Width, Height, Speed, Alpha };
--   Ribbon = remolinos { Count, Width, Radius, Rise (segundos por vuelta), Alpha, Tall, Flat }; Crown = aro sobre la cabeza;
--   Coil = criatura que rodea el cuerpo; Stars = constelación { Count, Radius, Size }; Curtain = auroras { Height, Radius };
--   Orbit = aros inclinados { { hoja, radio, altura, inclinación, giro, color } }.
-- latigos = { N, Size = largo, Life, Color, Radius = si se pone, suben en círculo desde el piso en vez de abrirse del golpe }.
-- Pasos (Impact, Rise, Entrances, Emotes, Finishers) = { hoja, N, T = retraso, ...capa, At = altura, Floor = acostada en el
--   piso, Radial = alineada a su velocidad, Squash = estirada, Spots y Radius = puntos en círculo, Side = a un lado };
--   { "lunge" } = cabeza de dragón que embiste hacia donde va el golpe; { "cometa" } = cae del cielo; { "aura", Spec }.
local C = Color3.fromRGB
local E = {}

E.Textures = {
	llama = "rbxassetid://92842233576761", voluta = "rbxassetid://108266257501857",
	rayo = "rbxassetid://71727130611115", esquirla = "rbxassetid://129160430984223", cristal = "rbxassetid://114666956139290",
	pluma = "rbxassetid://92692597976891", golpe = "rbxassetid://93594885631737", trazo = "rbxassetid://136448838381298",
	anillo = "rbxassetid://94327749275543", hebras = "rbxassetid://123092500433043", nebula = "rbxassetid://91523567460450",
	halo = "rbxassetid://133344717740725", zarza = "rbxassetid://73567658063245",
	-- Rareza alta (2026-12-15)
	lazo = "rbxassetid://77175505057056", escama = "rbxassetid://92521267242863", cabeza = "rbxassetid://121392336563446",
	cabeza_espejo = "rbxassetid://123395227487655", garra = "rbxassetid://106805915788504", copo = "rbxassetid://71325534724946",
	aurora = "rbxassetid://100807605096889", estrella = "rbxassetid://109141832795641", onda = "rbxassetid://91800267743691",
	latigo = "rbxassetid://84965787415231", latigo_b = "rbxassetid://106380356766134",
	fisura = "rbxassetid://123099531003504", ala = "rbxassetid://114380508059286", ala_espejo = "rbxassetid://110832438455782", petalo = "rbxassetid://87061806599811",
}
-- Cómo se reproduce cada hoja: número = bucle a esos cuadros por segundo; Once = una vez; Pick = un cuadro al azar.
E.Play = { llama = 16, zarza = 14, voluta = "Once", golpe = "Once", rayo = "Pick", esquirla = "Pick", cristal = "Pick", pluma = "Pick", petalo = "Pick" }

E.Bright = 1.5 -- cuánto se quema el centro
E.MobileRate = 0.42 -- partículas en celular (2026-12-17: antes 0.55)
E.Rim = { Scale = 1.16, Thin = 1.14, Arm = 1.2, Back = 0.45, White = 0.2 } -- borde de luz: tamaño en guante, en guante Épico y en antebrazo; cuánto se aleja de la cámara; blanco
-- Estela del golpe por rareza: ancho (0 = sin estela) y cuánto tarda en apagarse (× Config/Feel → Smear).
E.Trail = { Comun = { 0, 1 }, Raro = { 0.5, 1 }, Epico = { 0.75, 1.1 }, Legendario = { 1.15, 1.9 }, Mitico = { 1.45, 2.4 } }
E.ImpactScale = { Ligero = 0.62, Pesado = 1, Contra = 1.15, Bloqueado = 0.35 } -- tamaño del impacto por tipo de golpe
E.Reach = 1.35 -- studs: tope de lo que un efecto de guante se aleja del eje codo-puño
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
-- Látigos que se abren desde el golpe; con radius suben en círculo desde el piso.
local function whips(color, n, size, t, life, radius)
	return { "latigos", N = n, Size = size, T = t, Life = life or 0.34, Color = color, Radius = radius }
end
local function smallhit(color, n)
	return { whips(color, 4, 1.1), { "golpe", N = 1, Size = { 1.15, 1.35 }, Life = { 0.2, 0.2 }, Color = color, Tilt = { 0, 360 } }, sparks(color, n or 7, 0.2) }
end

E.Gloves = {
	-- COMÚN: sin efectos, solo el diseño del guante.
	clasico = { Color = C(230, 234, 244) }, basicos = { Color = C(200, 206, 220) }, azul = { Color = C(50, 120, 255) },
	negro = { Color = C(150, 154, 170) }, blanco = { Color = C(224, 230, 246) }, verde = { Color = C(60, 220, 110) },

	-- RARO: solo material y color en la malla.
	vortice = { Color = C(38, 128, 255) }, morado = { Color = C(140, 60, 235) },
	naranja = { Color = C(255, 120, 20) }, rosa = { Color = C(255, 120, 190) },
	turquesa = { Color = C(30, 214, 200) },

	-- ÉPICO: efectos pequeños pegados al guante e impacto un poco especial.
	-- 2026-12-17: más lenguas de energía envolviendo el antebrazo (referencia guante-plasma-objetivo), aún de Épico.
	plasma = { Color = VIOLET, Rim = "guante", Halo = { 1.12, 0.7 }, Curl = { Count = 3, Size = 0.9, Width = 0.48, Life = 1.7, Color = C(170, 70, 255) }, Layers = {
			{ "llama", At = "brazo", Rate = 6, Size = { 0.4, 0.56 }, Life = { 0.4, 0.7 }, Z = -0.45, Up = true, Alpha = 0.1, Color = C(150, 50, 255) }, -- lenguas en la muñeca y el antebrazo
			{ "rayo", At = "puno", Rate = 3.5, Size = { 0.42, 0.46 }, Life = { 0.06, 0.12 }, Z = 0.12, Tilt = { 0, 360 }, Color = C(190, 90, 255) },
			{ "esquirla", At = "puno", Rate = 4, Size = { 0.14, 0.02 }, Life = { 0.4, 0.7 }, Speed = 0.8, Spread = 180, Rise = 1, Color = C(200, 120, 255) },
		}, Burst = { "rayo", 2, 0.5, 1, 0.12 }, Impact = smallhit(VIOLET) },
	lava = { Color = ORANGE, Rim = "guante", Halo = { 1.1, 0.76 }, Curl = { Count = 1, Size = 0.7, Width = 0.32, Life = 1.3, Color = C(255, 110, 14) }, Layers = {
			{ "esquirla", At = "puno", Rate = 2.5, Size = { 0.17, 0.09 }, Life = { 0.25, 0.36 }, Rise = -12, Color = C(255, 140, 30) }, -- gota
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.10, 0.02 }, Life = { 0.5, 0.8 }, Speed = 0.6, Spread = 60, Rise = 1.6, Tilt = { -60, 60 } }, -- brasa
		}, Burst = { "esquirla", 6, 0.2, 4, 0.2 }, Impact = smallhit(ORANGE, 10) },
	cromo = { Color = C(206, 220, 244), Rim = "guante", Halo = { 1, 0.86 }, Layers = {
			{ "estrella", At = "puno", Rate = 2, Size = { 0.34, 0.05 }, Life = { 0.25, 0.4 }, Z = 0.3, Tilt = { -15, 15 } },
			{ "esquirla", At = "brazo", Rate = 2.5, Size = { 0.12, 0.02 }, Life = { 0.3, 0.5 }, Speed = 0.5, Spread = 180 },
		}, Burst = { "esquirla", 6, 0.22, 4, 0.2 }, Impact = smallhit(C(206, 220, 244)) },
	neon_cian = { Color = C(20, 220, 255), Rim = "guante", Halo = { 1.1, 0.76 }, Curl = { Count = 1, Size = 0.7, Width = 0.28, Life = 1.1 }, Layers = {
			{ "rayo", At = "puno", Rate = 2.5, Size = { 0.42, 0.46 }, Life = { 0.06, 0.1 }, Z = 0.12, Tilt = { 0, 360 } },
		}, Burst = { "rayo", 2, 0.5, 1, 0.12 }, Impact = smallhit(C(20, 220, 255)) },
	neon_rosa = { Color = C(255, 40, 180), Rim = "guante", Halo = { 1.1, 0.76 }, Curl = { Count = 1, Size = 0.7, Width = 0.28, Life = 1.3 }, Layers = {
			{ "esquirla", At = "puno", Rate = 5, Size = { 0.14, 0.02 }, Life = { 0.4, 0.7 }, Speed = 0.7, Spread = 180, Rise = 0.8 },
		}, Burst = { "esquirla", 7, 0.2, 4, 0.2 }, Impact = smallhit(C(255, 40, 180)) },

	-- LEGENDARIO: la energía envuelve mano y antebrazo; figura propia al impactar.
	celestiales = { Color = GOLD, Rim = true, Halo = { 1.2, 0.66 }, Wing = 1.2, Sign = { "ala", 1.1, 0, 0 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.48, Bright = 0.95, Width = { 0.2, 0.34 }, Speed = 2.2, Color = C(255, 196, 84) },
		Curl = { Count = 2, Size = 0.8, Width = 0.36, Life = 1.7, Color = C(255, 190, 70) },
		Layers = {
			{ "pluma", At = "brazo", Rate = 2.2, Size = { 0.26, 0.2 }, Life = { 0.8, 1.1 }, Speed = 0.35, Spread = 180, Rise = -0.7, Spin = 40, Tilt = { -70, 70 }, Alpha = 0.05 },
			{ "esquirla", At = "puno", Rate = 6, Size = { 0.16, 0.01 }, Life = { 0.4, 0.8 }, Speed = 0.5, Spread = 180, Rise = 0.9, Color = C(255, 226, 150) },
		}, Burst = { "pluma", 6, 0.3, 2.4, 0.3 },
		Impact = { { "estrella", N = 1, Size = { 2.2, 1 }, Life = { 0.2, 0.2 }, Color = C(255, 220, 140) }, wave(GOLD, 2.1), whips(GOLD, 7, 1.9), sparks(C(255, 226, 150), 12, 0.26),
			{ "pluma", N = 9, Size = { 0.42, 0.3 }, Life = { 0.5, 0.8 }, Speed = 6, Spread = 180, Rise = -5, Spin = 140, Tilt = { 0, 360 }, Color = C(255, 214, 130) },
			{ "ala", N = 1, Side = 1, Size = { 0.8, 1.35 }, Life = { 0.34, 0.34 }, Alpha = 0.1, Z = -2, Color = GOLD }, { "ala_espejo", N = 1, Side = -1, Size = { 0.8, 1.35 }, Life = { 0.34, 0.34 }, Alpha = 0.1, Z = -2, Color = GOLD } } },
	oro = { Color = GOLD, Rim = true, Halo = { 1.2, 0.66 }, Sign = { "estrella", 1, 0, 14 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 2, Radius = 0.47, Bright = 0.95, Width = { 0.18, 0.3 }, Speed = 3.2, Color = C(255, 186, 60) },
		Curl = { Count = 2, Size = 0.75, Width = 0.3, Life = 1.3, Color = C(255, 176, 40) },
		Ring = { Count = 1, Size = 1.3, Speed = 1.2, Travel = 0.2 },
		Layers = {
			{ "estrella", At = "puno", Rate = 2.4, Size = { 0.42, 0.04 }, Life = { 0.25, 0.45 }, Z = 0.3, Color = C(255, 232, 170) },
			{ "esquirla", At = "brazo", Rate = 9, Size = { 0.17, 0.02 }, Life = { 0.35, 0.6 }, Speed = 0.8, Spread = 180, Rise = -2.5, Tilt = { 0, 360 }, Color = C(255, 214, 110) },
		}, Burst = { "esquirla", 10, 0.26, 4, 0.2 },
		Impact = { { "estrella", N = 1, Size = { 2.4, 1 }, Life = { 0.22, 0.22 }, Color = C(255, 220, 130) }, wave(GOLD, 2.2), wave(C(255, 226, 150), 1.4, 0.05), whips(GOLD, 8, 2), sparks(C(255, 206, 90), 20, 0.3) } },
	corona = { Color = C(255, 206, 96), Rim = true, Halo = { 1.2, 0.66 }, Sign = { "anillo", 1.15, 0, 20 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.48, Bright = 0.95, Width = { 0.2, 0.34 }, Speed = 2.4, Color = C(96, 150, 255) }, -- azul rey y oro
		Curl = { Count = 2, Size = 0.78, Width = 0.34, Life = 1.6, Color = C(90, 140, 255) },
		Ring = { Count = 1, Size = 1.35, Speed = 1.4, Travel = 0.1 },
		Layers = {
			{ "estrella", At = "muneca", Rate = 2, Size = { 0.4, 0.04 }, Life = { 0.3, 0.5 }, Z = 0.3 },
			{ "esquirla", At = "puno", Rate = 7, Size = { 0.18, 0.01 }, Life = { 0.4, 0.7 }, Speed = 0.7, Spread = 40, Rise = 1.2 },
		}, Burst = { "esquirla", 10, 0.26, 4, 0.2 },
		Impact = { { "estrella", N = 1, Size = { 2.2, 1 }, Life = { 0.22, 0.22 }, Color = C(255, 224, 140) }, wave(C(96, 150, 255), 2.2), wave(GOLD, 1.5, 0.04), whips(C(96, 150, 255), 8, 1.9), sparks(C(255, 214, 110), 16, 0.28),
			{ "anillo", N = 1, Size = { 0.5, 1.5 }, Life = { 0.4, 0.4 }, Spin = 200, Color = GOLD, Alpha = 0.05 } } },
	diamante = { Color = C(150, 214, 255), Rim = true, Halo = { 1.2, 0.66 }, Sign = { "estrella", 1, 0, -10 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.5, Radius = 0.48, Bright = 0.95, Width = { 0.18, 0.3 }, Speed = -2.2, Color = C(176, 226, 255) },
		Curl = { Count = 1, Size = 0.72, Width = 0.28, Life = 1.6, Color = C(120, 200, 255) },
		Layers = {
			{ "cristal", At = "brazo", Rate = 4, Size = { 0.12, 0.38 }, Life = { 0.6, 0.9 }, Z = -0.3, Alpha = 0.1, Tilt = { -70, 70 } },
			{ "estrella", At = "puno", Rate = 3, Size = { 0.4, 0.04 }, Life = { 0.2, 0.4 }, Z = 0.3, Color = WHITE },
		}, Burst = { "cristal", 6, 0.36, 3, 0.22 },
		Impact = { { "estrella", N = 1, Size = { 2.2, 0.9 }, Life = { 0.2, 0.2 }, Color = WHITE }, wave(C(150, 214, 255), 2.1), whips(C(150, 214, 255), 6, 1.9), sparks(WHITE, 14, 0.28),
			{ "cristal", N = 9, Size = { 0.3, 0.8 }, Life = { 0.25, 0.4 }, Speed = 6, Spread = 180, Radial = true, Alpha = 0.05 } } },

	-- MÍTICO: lo más espectacular que cabe entre el puño y el codo.
	dragon = { Color = RED, Rim = true, Halo = { 1.35, 0.6 }, Sign = { "cabeza", 1.35, 62, 0 },
		Coil = { Tex = "escama", Strands = 1, Turns = 1.7, Radius = 0.56, Width = { 0.16, 0.5 }, Speed = 2.4, Color = C(255, 70, 20), Solid = 0.5, Bright = 1.3 }, Head = 1.1,
		Curl = { Count = 3, Size = 0.9, Width = 0.46, Life = 1.2, Color = C(255, 76, 10) },
		Layers = {
			{ "llama", At = "brazo", Rate = 4, Size = { 0.4, 0.52 }, Life = { 0.35, 0.6 }, Z = -0.6, Up = true, Alpha = 0.35, Color = C(255, 40, 8) },
			{ "zarza", At = "puno", Rate = 4, Size = { 0.45, 0.6 }, Life = { 0.35, 0.55 }, Z = -0.6, Up = true, Alpha = 0.05, Color = C(255, 110, 20) },
			{ "esquirla", At = "brazo", Rate = 10, Size = { 0.13, 0.03 }, Life = { 0.4, 0.7 }, Speed = 1, Spread = 60, Rise = 2, Tilt = { -60, 60 }, Color = C(255, 160, 50) },
		}, Burst = { "llama", 5, 0.7, 1.5, 0.3 },
		Impact = { { "lunge", Size = 3.6, Life = 0.42, Color = C(255, 74, 20) }, { "garra", N = 1, T = 0.03, Size = { 1.7, 2.1 }, Life = { 0.26, 0.26 }, Color = C(255, 120, 40), Tilt = { -30, 30 }, Z = 0.6 },
			wave(RED, 3), wave(C(255, 150, 50), 2, 0.06), whips(C(255, 84, 16), 11, 2.8, 0.02, 0.42), speedlines(C(255, 150, 60), 22, 40), sparks(C(255, 160, 50), 22, 0.3),
			{ "llama", N = 5, Size = { 0.7, 1.2 }, Life = { 0.3, 0.45 }, Speed = 4, Spread = 180, Up = true, Color = C(255, 80, 16) } },
		Rise = { { "estrella", N = 1, Size = { 0.5, 1.5 }, Life = { 0.4, 0.4 }, Color = C(255, 170, 90) }, wave(RED, 1.35, 0, 0.4), { "llama", N = 6, Size = { 0.6, 1 }, Life = { 0.4, 0.8 }, Speed = 1.2, Spread = 180, Up = true, Color = C(255, 80, 16) }, sparks(C(255, 160, 50), 18, 0.24) } },
	galaxia = { Color = C(132, 84, 255), Rim = true, Halo = { 1.35, 0.58 }, Sign = { "nebula", 1.25, 0, 24 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.75, Radius = 0.52, Bright = 0.95, Width = { 0.24, 0.42 }, Speed = 2, Color = C(170, 110, 255) },
		Curl = { Count = 3, Size = 0.92, Width = 0.4, Life = 1.7, Color = C(150, 90, 255) },
		Ring = { Count = 2, Size = 1.5, Speed = 0.9, Travel = 0.22, Color = C(90, 200, 255) },
		Layers = {
			{ "nebula", At = "muneca", Rate = 1.4, Size = { 0.95, 1.05 }, Life = { 1.6, 1.9 }, Spin = 80, Z = -0.6, Alpha = 0.05, Tilt = { 0, 360 } },
			{ "estrella", At = "brazo", Rate = 6, Size = { 0.34, 0.03 }, Life = { 0.3, 0.6 }, Speed = 0.3, Spread = 180, Color = STAR },
			{ "esquirla", At = "brazo", Rate = 12, Size = { 0.16, 0.01 }, Life = { 0.5, 1 }, Speed = 0.3, Spread = 180, Color = STAR },
		}, Burst = { "estrella", 6, 0.42, 2.6, 0.28 },
		Impact = { { "nebula", N = 1, Size = { 0.6, 2.8 }, Life = { 0.5, 0.5 }, Spin = 420, Color = C(150, 90, 255), Alpha = 0.1, Z = -2.5 }, { "estrella", N = 1, Size = { 2, 0.9 }, Life = { 0.24, 0.24 }, Color = STAR },
			wave(C(120, 90, 255), 3.1), wave(C(90, 200, 255), 2.1, 0.07), whips(C(160, 96, 255), 11, 2.8, 0.02, 0.42), speedlines(STAR, 22, 40),
			{ "estrella", N = 12, Size = { 0.6, 0.05 }, Life = { 0.4, 0.7 }, Speed = 7, Spread = 180, Color = STAR } },
		Rise = { { "nebula", N = 1, Size = { 0.4, 1.35 }, Life = { 0.8, 0.8 }, Spin = 300, Color = C(150, 90, 255) }, { "estrella", N = 1, Size = { 1.6, 0.5 }, Life = { 0.4, 0.4 }, Color = STAR }, wave(C(90, 200, 255), 1.35, 0, 0.4), { "estrella", N = 8, Size = { 0.36, 0.03 }, Life = { 0.4, 0.8 }, Speed = 2.4, Spread = 180, Color = STAR } } },
	escarcha_2026 = { Color = ICE, Rim = true, Halo = { 1.35, 0.6 }, Sign = { "copo", 1.15, 0, 12 },
		Coil = { Tex = "lazo", Strands = 2, Turns = 1.6, Radius = 0.52, Bright = 0.95, Width = { 0.22, 0.4 }, Speed = -1.8, Color = C(150, 224, 255) },
		Curl = { Count = 2, Size = 0.9, Width = 0.38, Life = 1.8, Color = C(90, 200, 255) },
		Ring = { Count = 1, Size = 1.9, Speed = 0.8, Travel = 0.12, Tex = "copo" },
		Layers = {
			{ "cristal", At = "brazo", Rate = 7, Size = { 0.15, 0.5 }, Life = { 0.7, 1.1 }, Z = -0.4, Alpha = 0.05, Tilt = { -80, 80 } },
			{ "estrella", At = "puno", Rate = 3, Size = { 0.4, 0.04 }, Life = { 0.25, 0.45 }, Z = 0.3, Color = WHITE },
			{ "esquirla", At = "brazo", Rate = 9, Size = { 0.11, 0.04 }, Life = { 0.5, 0.8 }, Speed = 0.3, Spread = 180, Rise = -1.4, Spin = 120, Tilt = { 0, 360 } },
		}, Burst = { "cristal", 7, 0.46, 3, 0.26 },
		Impact = { { "copo", N = 1, Size = { 0.6, 2.4 }, Life = { 0.48, 0.48 }, Spin = 70, Color = C(120, 206, 255), Alpha = 0.1, Z = -2.5 }, { "estrella", N = 1, Size = { 2, 0.8 }, Life = { 0.22, 0.22 }, Color = WHITE },
			wave(ICE, 3), wave(WHITE, 2, 0.06), whips(ICE, 10, 2.8, 0.02, 0.42), speedlines(C(200, 238, 255), 20, 40),
			{ "cristal", N = 9, Size = { 0.3, 0.9 }, Life = { 0.3, 0.45 }, Speed = 9, Spread = 180, Radial = true, Color = C(120, 206, 255), Alpha = 0.15, Bright = 1.1 } },
		Rise = { { "copo", N = 1, Size = { 0.4, 1.35 }, Life = { 0.8, 0.8 }, Spin = 80, Color = C(130, 214, 255) }, { "estrella", N = 1, Size = { 1.5, 0.5 }, Life = { 0.4, 0.4 }, Color = WHITE }, { "cristal", N = 6, Size = { 0.2, 0.7 }, Life = { 0.5, 0.8 }, Speed = 1.2, Spread = 180, Radial = true, Color = C(150, 224, 255) } } },
}

E.Auras = {
	-- COMÚN: aro en el piso y dos arcos bajos. Discretas.
	White = { Color = C(176, 186, 255), Ring = { "anillo", 1.9, 22, 0.1 },
		Whips = { Count = 4, Height = { 1.6, 3 }, Width = 0.9, Life = 1.5, Radius = 1.8, Alpha = 0.2 },
		Ribbon = { Count = 1, Width = 0.7, Radius = 1.7, Rise = 2.4, Alpha = 0.15, Tall = 0.6 },
		Layers = { { "esquirla", At = "suelo", Rate = 7, Size = { 0.11, 0.02 }, Life = { 0.8, 1.3 }, Speed = 1.2, Spread = 20, Rise = 2 } } },
	Silver = { Color = C(168, 190, 222), Ring = { "anillo", 1.9, 90, 0.25 },
		Ribbon = { Count = 3, Width = 1, Radius = 1.9, Rise = 1.4, Alpha = 0.2, Flat = true, Tall = 0.5 }, -- viento: giros bajos y rápidos
		Layers = { { "esquirla", At = "suelo", Rate = 5, Size = { 0.1, 0.01 }, Life = { 0.6, 1 }, Speed = 2.2, Spread = 70, Rise = 1 } } },
	Shadow = { Color = C(128, 46, 236), Ring = { "anillo", 2, -18, 0.05 }, -- sin humo: solo energía violeta, como sus arcos
		Ribbon = { Count = 2, Width = 0.95, Radius = 1.8, Rise = 2.6, Alpha = 0.12, Tall = 0.62, Color = C(150, 60, 255) },
		Whips = { Count = 4, Height = { 1.8, 3.2 }, Width = 0.95, Life = 1.6, Radius = 1.85, Alpha = 0.1, Color = C(150, 60, 255) },
		Layers = {
			{ "voluta", At = "lados", Rate = 1.2, Size = { 0.8, 1 }, Life = { 0.5, 0.75 }, Tilt = { -50, 50 }, Alpha = 0.1, Color = C(160, 70, 255) },
			{ "esquirla", At = "suelo", Rate = 6, Size = { 0.12, 0.02 }, Life = { 0.8, 1.3 }, Speed = 1, Spread = 25, Rise = 2, Color = C(190, 110, 255) },
		} },
	Divine = { Color = C(255, 170, 40), Ring = { "anillo", 1.9, 16, 0.1 }, Crown = { 0.75, 3.5 },
		Layers = {
			{ "pluma", At = "lados", Rate = 1.6, Size = { 0.4, 0.32 }, Life = { 1.8, 2.4 }, Speed = 0.4, Spread = 180, Rise = -0.8, Spin = 35, Tilt = { -60, 60 }, Alpha = 0.1 },
			{ "esquirla", At = "suelo", Rate = 5, Size = { 0.12, 0.01 }, Life = { 0.9, 1.4 }, Speed = 1.2, Spread = 15, Rise = 2 },
		} },

	-- RARO: arcos azules y descargas chicas que brincan cerca del cuerpo.
	Lightning = { Color = C(52, 132, 255), Ring = { "anillo", 2.1, -60, 0.05 }, Dust = 0.9,
		Whips = { Count = 7, Height = { 2, 4.2 }, Width = 1.1, Life = 0.8, Radius = 1.95, Alpha = 0.05, Color = C(60, 150, 255) },
		Ribbon = { Count = 2, Width = 0.8, Radius = 1.9, Rise = 2.2, Alpha = 0.15, Tall = 0.75, Color = C(60, 150, 255) },
		Layers = {
			{ "rayo", At = "lados", Z = -1, Rate = 9, Size = { 1.5, 1.6 }, Life = { 0.12, 0.24 }, Tilt = { -22, 22 } },
			{ "rayo", At = "suelo", Rate = 6, Size = { 0.8, 0.85 }, Life = { 0.1, 0.2 }, Tilt = { 60, 120 } },
			{ "esquirla", At = "cuerpo", Rate = 5, Size = { 0.12, 0.01 }, Life = { 0.2, 0.4 }, Speed = 4, Spread = 180 },
		} },

	-- ÉPICO: llamas de media altura.
	Fire = { Color = C(255, 92, 10), Ring = { "anillo", 2.2, 34, 0 }, Dust = 0.88,
		Whips = { Count = 12, Height = { 3, 6.6 }, Width = 1.35, Life = 1, Radius = 2, Bright = 2.2, Color = C(255, 104, 12) },
		Streaks = { Count = 5, Width = 2, Height = 5.5, Speed = 0.9, Alpha = 0.35, Color = C(255, 120, 24) },
		Layers = {
			{ "zarza", At = "lados", Rate = 3, Size = { 1.8, 2.3 }, Life = { 0.45, 0.8 }, Up = true, Alpha = 0, Color = C(255, 96, 6), Bright = 1.25 },
			{ "llama", At = "lados", Rate = 2, Size = { 1.2, 1.6 }, Life = { 0.5, 0.8 }, Up = true, Alpha = 0.45, Color = C(255, 80, 6) },
			{ "zarza", At = "atras", Rate = 2.4, Size = { 2.2, 2.8 }, Life = { 0.5, 0.9 }, Up = true, Alpha = 0.1, Color = C(255, 70, 4), Bright = 1.2 },
			{ "esquirla", At = "suelo", Rate = 14, Size = { 0.13, 0.02 }, Life = { 0.8, 1.5 }, Speed = 2, Spread = 25, Rise = 4, Tilt = { -50, 50 }, Color = C(255, 150, 50) },
		} },

	-- LEGENDARIO: constelación que gira alrededor, galaxia en el piso y columnas de luz.
	Stars = { Color = C(134, 92, 255), Ring = { "nebula", 3.5, 26, 0 }, Dust = 0.88,
		Stars = { Count = 9, Radius = 2.5, Size = 0.62, Speed = 0.35, Color = C(255, 214, 120) }, -- estrellas doradas unidas con líneas
		Streaks = { Count = 6, Width = 2.2, Height = 7.4, Speed = 0.6, Alpha = 0.2, Color = C(170, 120, 255) },
		Whips = { Count = 10, Height = { 3.4, 7 }, Width = 1.35, Life = 1.7, Radius = 2.1, Bright = 2, Color = C(160, 104, 255) },
		Layers = {
			{ "nebula", At = "atras", Rate = 0.9, Size = { 3.6, 3.9 }, Life = { 2, 2.4 }, Spin = 40, Alpha = 0.3, Tilt = { 0, 360 } },
			{ "estrella", At = "lados", Rate = 7, Size = { 0.5, 0.03 }, Life = { 0.4, 0.9 }, Speed = 0.2, Spread = 180, Color = STAR },
			{ "esquirla", At = "suelo", Rate = 14, Size = { 0.16, 0.01 }, Life = { 1, 1.8 }, Speed = 2, Spread = 20, Rise = 2, Color = C(255, 224, 160) },
		} },

	-- MÍTICO: cortinas de aurora, runa de hielo, corona de cristales y nieve.
	Ice = { Color = C(84, 190, 246), Ring = { "copo", 3.7, 12, 0 }, Dust = 0.84,
		Curtain = { Height = 8.5, Radius = 2.9, Colors = { C(60, 255, 170), C(70, 210, 255), C(150, 110, 255) } },
		Orbit = { { "anillo", 2.5, 2.6, 14, 1.1 } },
		Whips = { Count = 14, Height = { 3.6, 8 }, Width = 1.5, Life = 1.6, Radius = 2.3, Bright = 1.8, Color = C(96, 220, 255) },
		Streaks = { Count = 7, Width = 2.4, Height = 8, Speed = 0.6, Alpha = 0.2, Color = C(120, 230, 255) },
		Layers = {
			{ "cristal", At = "suelo", Rate = 12, Size = { 0.35, 1.7 }, Life = { 1, 1.6 }, Up = true, Lift = 0.4, Alpha = 0.02 }, -- picos que crecen del piso
			{ "cristal", At = "atras", Rate = 2.4, Size = { 0.8, 2.6 }, Life = { 1.2, 1.8 }, Up = true, Lift = 0.4, Alpha = 0.1, Color = C(120, 226, 255) },
			{ "estrella", At = "lados", Rate = 6, Size = { 0.42, 0.03 }, Life = { 0.4, 0.9 }, Speed = 0.2, Spread = 180, Color = WHITE },
			{ "esquirla", At = "lados", Rate = 14, Size = { 0.13, 0.06 }, Life = { 1.2, 2 }, Speed = 0.5, Spread = 180, Rise = -1.6, Spin = 90, Tilt = { 0, 360 }, Color = WHITE },
		} },
}

-- ENTRADAS al ring (Config/Cosmetics → Entrances). Origen = los pies del boxeador.
E.Entrances = {
	chispazo = { -- Raro: un chispazo corto
		{ "rayo", N = 6, At = 2.6, Size = { 1.5, 1.7 }, Life = { 0.08, 0.2 }, Tilt = { 0, 360 }, Color = C(255, 214, 90) },
		{ "esquirla", N = 14, At = 2.6, Size = { 0.18, 0.02 }, Life = { 0.3, 0.6 }, Speed = 8, Spread = 180, Rise = -8, Color = C(255, 224, 130) } },
	llamarada = { -- Épico: aro de fuego que se levanta
		ground(ORANGE, 4.4, 0), whips(C(255, 100, 14), 12, 4.6, 0, 0.9, 2), whips(C(255, 130, 30), 9, 6, 0.3, 0.9, 2.1), { "llama", N = 5, Spots = 5, Radius = 1.9, Size = { 1.1, 1.9 }, Life = { 0.5, 0.9 }, Up = true, Color = C(255, 90, 14) },
		{ "zarza", N = 5, T = 0.25, Spots = 5, Radius = 2, Size = { 1.6, 2.2 }, Life = { 0.5, 0.8 }, Up = true, Color = C(255, 110, 20) },
		{ "esquirla", N = 24, Spots = 6, Radius = 1.6, Size = { 0.16, 0.02 }, Life = { 0.7, 1.3 }, Speed = 6, Spread = 30, Rise = 3, Color = C(255, 160, 50) } },
	superestrella = { -- Legendario: reflector, estrella gigante y lluvia de estrellas
		{ "aura", Life = 2.4, Spec = { Color = GOLD, Ring = { "anillo", 3, 40, 0 }, Streaks = { Count = 8, Width = 2.6, Height = 11, Speed = -0.5, Alpha = 0.05, Color = C(255, 206, 96) },
			Whips = { Count = 10, Height = { 4, 8 }, Width = 1.5, Life = 1, Radius = 2.6, Color = C(255, 180, 60) } } }, whips(GOLD, 12, 4.5, 0.4, 0.6),
		{ "estrella", N = 1, T = 0.35, At = 3, Size = { 1, 5 }, Life = { 0.55, 0.55 }, Color = C(255, 220, 130), Z = -1.5 }, wave(GOLD, 5, 0.4, 0.5), ground(GOLD, 7.5, 0.4), ground(C(255, 226, 150), 5, 0.6),
		{ "estrella", N = 30, T = 0.4, At = 3, Size = { 0.55, 0.04 }, Life = { 0.7, 1.5 }, Speed = 11, Spread = 180, Rise = -5, Tilt = { -20, 20 }, Color = C(255, 224, 150) },
		{ "estrella", N = 18, T = 0.9, Spots = 8, Radius = 2.8, At = 8, Size = { 0.5, 0.05 }, Life = { 1, 1.6 }, Speed = 0.3, Spread = 180, Rise = -5, Color = C(255, 206, 110) } },
	cometa_invierno = { -- Legendario: un cometa cae y estalla en cristales
		{ "cometa", Life = 0.7, Size = 2.2, Color = C(120, 214, 255) },
		{ "estrella", N = 1, T = 0.7, At = 1, Size = { 5, 1.5 }, Life = { 0.35, 0.35 }, Color = WHITE }, ground(ICE, 8, 0.7), ground(WHITE, 5.5, 0.85), wave(ICE, 4.6, 0.7, 0.4),
		whips(ICE, 14, 6.5, 0.7, 1, 2.2), { "fisura", N = 1, T = 0.7, Size = { 1, 4.2 }, Life = { 1.5, 1.5 }, Floor = true, Color = C(110, 206, 255) },
		{ "cristal", N = 18, T = 0.75, Spots = 9, Radius = 2.7, Size = { 0.5, 2.1 }, Life = { 1, 1.5 }, Up = true, Lift = 0.4, Color = C(150, 224, 255) },
		{ "esquirla", N = 34, T = 0.7, At = 0.5, Size = { 0.2, 0.04 }, Life = { 0.7, 1.4 }, Speed = 15, Spread = 80, Rise = -14, Spin = 160, Color = WHITE } },
}

-- FESTEJOS. Los que no tienen receta propia usan la de su rareza con el color del festejo. Común: sin efectos.
E.EmoteTier = {
	Raro = function(c) return { { "aura", Spec = { Color = c, Ring = { "anillo", 1.7, 20, 0.35 } } } } end,
	Epico = function(c)
		return { ground(c, 3.6, 0), { "aura", Spec = { Color = c, Ring = { "anillo", 2, 30, 0.1 }, Whips = { Count = 5, Height = { 1.8, 3.4 }, Width = 1, Life = 1.1, Radius = 1.9 },
			Layers = { { "esquirla", At = "suelo", Rate = 10, Size = { 0.15, 0.02 }, Life = { 0.8, 1.4 }, Speed = 2, Spread = 25, Rise = 3 } } } } }
	end,
	Legendario = function(c)
		local list = { ground(c, 5.5, 0), ground(WHITE, 4, 0.15), { "aura", Spec = { Color = c, Ring = { "anillo", 2.8, 40, 0 },
			Streaks = { Count = 6, Width = 2.2, Height = 7, Speed = 0.8, Alpha = 0.15 }, Whips = { Count = 9, Height = { 3, 6 }, Width = 1.3, Life = 1.2, Radius = 2.3 },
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
		{ "zarza", N = 9, T = 1.33, Spots = 9, Radius = 3, Size = { 1.8, 2.8 }, Life = { 0.6, 1.1 }, Up = true, Color = C(255, 56, 40) },
		{ "esquirla", N = 46, T = 1.28, At = 0.4, Size = { 0.26, 0.04 }, Life = { 0.6, 1.3 }, Speed = 17, Spread = 75, Rise = -16, Color = C(255, 170, 80) },
		{ "aura", T = 1.43, Spec = { Color = C(255, 50, 50), Ring = { "anillo", 3.4, 30, 0 }, Streaks = { Count = 7, Width = 2.4, Height = 9, Speed = 1.1, Alpha = 0.1, Color = C(255, 110, 70) },
			Whips = { Count = 14, Height = { 3.5, 8 }, Width = 1.5, Life = 0.9, Radius = 2.6, Color = C(255, 70, 30) } } }, whips(C(255, 80, 40), 16, 6, 1.3, 0.8, 2.4) },
	giro_cabeza = { -- Mítico: tornado
		ground(C(190, 90, 255), 7, 0), ground(C(90, 200, 255), 5, 0.2), { "nebula", N = 1, Size = { 1, 5 }, Life = { 2.6, 2.6 }, Floor = true, Spin = 260, Color = C(170, 90, 255) },
		{ "aura", Spec = { Color = C(180, 90, 255), Ring = { "anillo", 3.4, 160, 0 }, Orbit = { { "anillo", 2.2, 1.4, 8, 5 }, { "anillo", 2.7, 3, -10, 6 }, { "anillo", 3.3, 4.8, 8, 7, C(90, 200, 255) } },
			Ribbon = { Count = 7, Width = 1.6, Radius = 2.5, Rise = 0.8, Alpha = 0, Flat = true },
			Layers = { { "estrella", At = "lados", Rate = 10, Size = { 0.5, 0.03 }, Life = { 0.3, 0.7 }, Speed = 3, Spread = 180, Color = STAR } } } },
		{ "estrella", N = 30, T = 1.9, At = 3, Size = { 0.6, 0.04 }, Life = { 0.6, 1.1 }, Speed = 14, Spread = 180, Color = STAR }, wave(C(180, 90, 255), 6, 1.9, 0.45), whips(C(180, 90, 255), 16, 5.5, 1.9, 0.7) },
}

-- REMATES (KO). Origen = el punto del golpe; Floor se dibuja en la lona. Lines = cuántas líneas de velocidad en pantalla.
E.Finishers = {
	golpe_final = { Lines = 14 }, -- Común: solo el golpe
	rayo = { Lines = 20, { "rayo", N = 5, Size = { 2, 2.2 }, Life = { 0.1, 0.22 }, Tilt = { 0, 360 }, Color = C(255, 226, 70) }, whips(C(255, 214, 60), 6, 2.2), sparks(C(255, 230, 90), 10, 0.22) },
	sakura = { Lines = 26, wave(C(255, 130, 190), 3), whips(C(255, 110, 180), 8, 3, 0, 0.5), { "petalo", N = 34, Size = { 0.6, 0.45 }, Life = { 1, 1.8 }, Speed = 7, Spread = 180, Rise = -2, Spin = 160, Tilt = { 0, 360 }, Color = C(255, 120, 180) },
		{ "petalo", N = 18, T = 0.5, At = 3, Size = { 0.5, 0.4 }, Life = { 1, 1.6 }, Speed = 2, Spread = 180, Rise = -2.4, Spin = 120, Tilt = { 0, 360 }, Color = C(255, 160, 206) } },
	tormenta = { Lines = 26, wave(C(60, 160, 255), 3.2), whips(C(60, 150, 255), 10, 3.6, 0, 0.5), { "voluta", N = 7, Size = { 1.6, 2.2 }, Life = { 0.35, 0.6 }, Tilt = { 0, 360 }, Spin = 200, Color = C(60, 150, 255) },
		{ "rayo", N = 5, T = 0.1, Size = { 2.2, 2.4 }, Life = { 0.08, 0.2 }, Tilt = { 0, 360 }, Color = C(130, 200, 255) } },
	sol_rojo = { Lines = 34, -- Legendario: un sol detrás del rival
		{ "anillo", N = 1, Size = { 1, 4.2 }, Life = { 1.3, 1.3 }, Spin = 60, Z = -2.5, Color = C(255, 70, 30), Alpha = 0 }, { "halo", N = 1, Size = { 2, 5 }, Life = { 1.3, 1.3 }, Z = -2.6, Color = C(255, 60, 24), Alpha = 0.2 },
		{ "estrella", N = 1, Size = { 4.6, 2.4 }, Life = { 0.35, 0.35 }, Color = C(255, 170, 80) }, wave(C(255, 70, 40), 5, 0, 0.4), wave(GOLD, 3.6, 0.1, 0.4), ground(C(255, 110, 40), 7, 0.05), whips(C(255, 80, 20), 14, 5, 0, 0.6), whips(C(255, 90, 24), 14, 6, 0.15, 1, 2.6),
		{ "zarza", N = 7, T = 0.15, Spots = 7, Radius = 2.4, Size = { 1.6, 2.6 }, Life = { 0.6, 1 }, Up = true, Grounded = true, Color = C(255, 64, 20) },
		sparks(C(255, 170, 70), 34, 0.34), speedlines(C(255, 180, 90), 20, 40) },
	supernova = { Lines = 46, -- Mítico: se contrae, estalla y deja una galaxia
		{ "estrella", N = 1, Size = { 0.6, 2.4 }, Life = { 0.3, 0.3 }, Spin = 200, Color = STAR }, { "nebula", N = 1, T = 0.22, Size = { 0.8, 6.4 }, Life = { 1.5, 1.5 }, Spin = 150, Z = -2.5, Color = C(160, 90, 255), Alpha = 0 },
		{ "estrella", N = 1, T = 0.22, Size = { 7.5, 2 }, Life = { 0.45, 0.45 }, Color = WHITE }, wave(C(190, 120, 255), 7.5, 0.22, 0.5), wave(C(90, 200, 255), 5.5, 0.32, 0.5), wave(C(255, 150, 220), 4, 0.42, 0.5),
		ground(C(190, 120, 255), 10, 0.24), ground(C(90, 200, 255), 7.5, 0.36), whips(C(170, 96, 255), 18, 7.5, 0.22, 0.8), whips(C(90, 190, 255), 14, 7, 0.4, 1.1, 3), { "fisura", N = 1, T = 0.24, Size = { 1.5, 6 }, Life = { 1.4, 1.4 }, Floor = true, Color = C(180, 100, 255) },
		{ "esquirla", N = 34, T = 0.22, Size = { 0.6, 0.3 }, Life = { 0.14, 0.26 }, Speed = 50, Spread = 180, Radial = true, Squash = 1.6, Color = STAR },
		{ "estrella", N = 40, T = 0.24, Size = { 0.75, 0.05 }, Life = { 0.7, 1.5 }, Speed = 11, Spread = 180, Color = STAR },
		{ "anillo", N = 1, T = 0.3, Size = { 1, 4.6 }, Life = { 1.2, 1.2 }, Spin = 220, Color = C(120, 170, 255), Alpha = 0.05 } },
}
-- VISTA 2D (tarjetas de la tienda y del equipo) de remates y entradas. Cada renglón es un dibujo:
-- { hoja, X, Y, Ancho, Alto, Giro, Color, Alpha, Frame = cuadro, Spin = grados/s, N y R = repetir en círculo, Front = delante }.
-- X, Y y tamaños van en fracción del alto de la tarjeta; el origen es el puño (remate) o la cintura (entrada).
E.Flat = {
	golpe_final = { { "golpe", 0, 0, 0.62, 0.62, 0, WHITE, 0.05, Frame = 5 }, { "estrella", 0, 0, 0.34, 0.34, 0, WHITE, 0, Front = true } },
	rayo = { { "halo", 0, 0, 0.8, 0.8, 0, C(255, 206, 60), 0.5 }, { "rayo", 0, 0, 0.5, 0.75, 35, C(255, 226, 70), 0, N = 5, R = 0.2 }, { "estrella", 0, 0, 0.36, 0.36, 0, C(255, 240, 150), 0, Front = true } },
	sakura = { { "halo", 0, 0, 0.8, 0.8, 0, C(255, 110, 180), 0.5 }, { "onda", 0, 0, 0.6, 0.6, 0, C(255, 130, 190), 0.15 }, { "petalo", 0, 0, 0.15, 0.15, 0, C(255, 130, 188), 0, N = 8, R = 0.28, Spin = 30 },
		{ "petalo", 0, 0.1, 0.11, 0.11, 60, C(255, 180, 214), 0, N = 6, R = 0.42, Spin = -20, Front = true }, { "estrella", 0, 0, 0.28, 0.28, 0, WHITE, 0, Front = true } },
	tormenta = { { "halo", 0, 0, 0.9, 0.9, 0, C(40, 120, 255), 0.5 }, { "voluta", 0, 0, 0.5, 0.5, 0, C(60, 150, 255), 0, N = 5, R = 0.16, Spin = 120, Frame = 7 },
		{ "rayo", 0, 0, 0.45, 0.6, 20, C(140, 206, 255), 0, N = 3, R = 0.2 }, { "estrella", 0, 0, 0.28, 0.28, 0, WHITE, 0, Front = true } },
	sol_rojo = { { "halo", 0, 0, 1.2, 1.2, 0, C(255, 60, 24), 0.2 }, { "anillo", 0, 0, 0.82, 0.82, 0, C(255, 76, 30), 0, Spin = 40 }, { "latigo", 0, 0, 0.34, 0.6, 0, C(255, 96, 24), 0.05, N = 8, R = 0.34, Out = true, Spin = 12 },
		{ "estrella", 0, 0, 0.62, 0.62, 0, C(255, 190, 90), 0 }, { "esquirla", 0, 0, 0.09, 0.09, 0, C(255, 190, 80), 0, N = 9, R = 0.42, Spin = -18, Front = true } },
	supernova = { { "nebula", 0, 0, 1.25, 1.25, 0, C(160, 84, 255), 0, Spin = 40 }, { "onda", 0, 0, 0.95, 0.95, 0, C(90, 200, 255), 0.1, Spin = -20 }, { "anillo", 0, 0, 0.66, 0.66, 0, C(255, 150, 220), 0.1, Spin = -70 },
		{ "estrella", 0, 0, 0.85, 0.85, 0, WHITE, 0, Spin = 12 }, { "estrella", 0, 0, 0.14, 0.14, 0, C(214, 190, 255), 0, N = 8, R = 0.46, Spin = 24, Front = true } },
	sin_entrada = { { "halo", 0, 0.44, 0.8, 0.2, 0, WHITE, 0.45 } },
	chispazo = { { "anillo", 0, 0.42, 0.8, 0.22, 0, C(255, 214, 90), 0.1 }, { "halo", 0, 0, 0.9, 1, 0, C(255, 200, 70), 0.6 }, { "rayo", 0, 0, 0.46, 0.7, 0, C(255, 222, 90), 0, N = 4, R = 0.3 },
		{ "esquirla", 0, 0, 0.08, 0.08, 0, C(255, 230, 140), 0, N = 7, R = 0.4, Front = true } },
	llamarada = { { "halo", 0, 0.1, 1, 1.1, 0, C(255, 80, 14), 0.4 }, { "anillo", 0, 0.42, 0.95, 0.26, 0, C(255, 120, 30), 0 }, { "zarza", -0.26, 0.06, 0.6, 0.86, 0, C(255, 96, 16), 0 }, { "zarza", 0.26, 0.06, 0.6, 0.86, 0, C(255, 96, 16), 0 },
		{ "llama", 0, 0, 0.7, 1, 0, C(255, 150, 40), 0.1 }, { "llama", -0.24, 0.34, 0.26, 0.34, 0, C(255, 130, 30), 0, Front = true }, { "llama", 0.24, 0.34, 0.26, 0.34, 0, C(255, 130, 30), 0, Front = true } },
	superestrella = { { "halo", 0, -0.05, 1.1, 1.2, 0, GOLD, 0.35 }, { "estrella", 0, -0.12, 1.15, 1.15, 0, C(255, 214, 120), 0.05 }, { "anillo", 0, 0.42, 0.95, 0.26, 0, GOLD, 0 },
		{ "latigo", 0, 0.1, 0.3, 0.8, 0, C(255, 190, 70), 0.1, N = 6, R = 0.34, Out = true }, { "estrella", 0, 0, 0.15, 0.15, 0, C(255, 232, 170), 0, N = 8, R = 0.43, Spin = 14, Front = true } },
	cometa_invierno = { { "halo", 0, 0, 1.1, 1.2, 0, C(70, 180, 255), 0.4 }, { "copo", 0, -0.1, 0.95, 0.95, 0, ICE, 0.1, Spin = 14 }, { "anillo", 0, 0.42, 0.95, 0.26, 0, ICE, 0 },
		{ "cristal", -0.3, 0.3, 0.3, 0.42, -14, C(150, 224, 255), 0, Frame = 2 }, { "cristal", 0.3, 0.3, 0.3, 0.42, 14, C(150, 224, 255), 0, Frame = 5 }, { "cristal", -0.17, 0.37, 0.2, 0.26, -6, C(190, 236, 255), 0, Frame = 8, Front = true },
		{ "cristal", 0.19, 0.38, 0.2, 0.26, 8, C(190, 236, 255), 0, Frame = 11, Front = true }, { "esquirla", 0, 0, 0.08, 0.08, 0, WHITE, 0, N = 8, R = 0.42, Spin = 16, Front = true } },
}
-- Pase de temporada T1 «Furia esmeralda» (2026-12-18): exclusivos del camino premium. Son recetas existentes
-- con el tono cambiado a verde jade (mismo brillo y saturación de cada capa, así respetan la escala de rarezas).
local function retint(value, hue)
	if typeof(value) == "Color3" then
		local _, sat, val = value:ToHSV()
		return Color3.fromHSV(hue, sat, val)
	elseif type(value) == "table" then
		local copy = {}
		for k, v in pairs(value) do copy[k] = retint(v, hue) end
		return copy
	end
	return value
end
local JADE = 0.39
E.Gloves.jade_t1 = retint(E.Gloves.escarcha_2026, JADE)
E.Auras.Jade = retint(E.Auras.Lightning, JADE)
E.Entrances.trueno_jade = retint(E.Entrances.superestrella, JADE)
E.Flat.trueno_jade = retint(E.Flat.superestrella, JADE)
-- 2026-12-21: exclusivos del pase VIP (Config/Cosmetics → VIP = true). El guante usa la energía de la corona; el aura
-- es dorada y suave (como Luz divina, más lenta y con menos chispas).
E.Gloves.corona_vip = E.Gloves.corona
E.Auras.VIP = { Color = C(255, 196, 70), Ring = { "anillo", 2, 10, 0.2 }, Crown = { 0.6, 3.4 },
	Ribbon = { Count = 2, Width = 0.8, Radius = 1.85, Rise = 2, Alpha = 0.3, Tall = 0.5, Color = C(255, 208, 96) },
	Layers = {
		{ "pluma", At = "lados", Rate = 1, Size = { 0.36, 0.3 }, Life = { 1.8, 2.4 }, Speed = 0.3, Spread = 180, Rise = -0.6, Spin = 30, Tilt = { -60, 60 }, Alpha = 0.15 },
		{ "esquirla", At = "suelo", Rate = 3.5, Size = { 0.1, 0.01 }, Life = { 0.9, 1.4 }, Speed = 1, Spread = 15, Rise = 1.8 },
	} }
return E
