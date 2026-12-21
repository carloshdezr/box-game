-- Iluminación del club (revisión visual 2026-12-08). La aplica LightingService al arrancar el servidor
-- (se replica a todos). Sol cálido de mañana (Carlos, 2026-12-15; opción F de docs/capturas/v7/luz_opciones.jpg):
-- entra bajo por las ventanas y deja manchas de luz en el piso; las lámparas solo rellenan. El ring tiene su propia estructura de focos.
-- Ambient alto a propósito: en gráficos bajos y en celular Roblox apaga muchas luces y el club
-- debe seguir viéndose claro solo con la luz ambiente.
return {
	FixtureColor = Color3.fromRGB(237, 245, 253),
	WindowRays = { Transparency = .93, Width = 7, Length = 24, MaxCount = 12 }, -- rayos suaves de las ventanas del lado del sol (2026-12-13)
	Properties = {
		ClockTime = 10, -- con GeographicLatitude decide por dónde entra el sol
		GeographicLatitude = -30,
		Brightness = 5, -- manchas de sol en el piso; el interior en sombra lo lleva Ambient
		Ambient = Color3.fromRGB(170, 176, 190), -- 2026-12-19 estilo claro: un poco más de luz pareja -- alto: en celular con gráficos bajos es casi la única luz
		OutdoorAmbient = Color3.fromRGB(146, 156, 172),
		ColorShift_Top = Color3.fromRGB(255, 244, 232), -- luz clara y limpia (antes ámbar 255,227,193)
		ColorShift_Bottom = Color3.fromRGB(43, 53, 69),
		EnvironmentDiffuseScale = 0.55, -- (2026-12-13: antes 0.45) luz de cielo más pareja en las caras en sombra
		EnvironmentSpecularScale = 0, -- (v4 mate: antes 0.2) sin reflejos del entorno en personajes ni piso
		GlobalShadows = true,
		ShadowSoftness = 0.6, -- sombras suaves
		ExposureCompensation = 0.28,
		FogEnd = 100000,
	},
	-- Cielo propio sin disco de sol ni luna: al atardecer el disco blanco se veía pegado en las ventanas.
	Sky = { CelestialBodiesShown = false, StarCount = 0 },
	-- Efectos de postproceso (se crean si no existen; los demás del lugar se apagan).
	-- 2026-12-13 nítido (Carlos: «vago, de plastilina»): bloom casi apagado y sin bruma; más contraste y color limpio.
	-- 2026-12-19 (estilo claro, Carlos): Bloom suave para que brille el neón de cuerdas, bases y tableros.
	Bloom = { Intensity = 0.55, Size = 22, Threshold = 1.35 },
	-- Skill arte-roblox: contraste +0.1, saturación negativa y tinte cálido (antes saturación +0.14, se veía de juguete).
	-- v4 (2026-12-14, Carlos: «serio, de anime de pelea, no caricatura brillante»): saturación baja, tinte frío leve.
	-- Se probaron 3 ajustes (docs/capturas/vfx/v4_look_ajustes.jpg); este queda entre el A y el B.
	-- 2026-12-19: un poco más de color y tinte neutro (antes saturación 0 y tinte cálido).
	Color = { Brightness = 0.02, Contrast = 0.1, Saturation = 0.1, TintColor = Color3.fromRGB(252, 253, 255) },
	SunRays = { Intensity = 0, Spread = 0.5 },
	-- 2026-12-21: nubes de Roblox (Terrain.Clouds, sin imágenes): cielo de día con nubes en vez del degradado liso.
	Clouds = { Cover = 0.52, Density = 0.62, Color = Color3.fromRGB(255, 255, 255) },
	Atmosphere = { Density = 0.04, Offset = 0, Color = Color3.fromRGB(211, 225, 239), Decay = Color3.fromRGB(113, 135, 157), Glare = 0, Haze = 0 },
	-- Estructura de focos del ring (FightService.BuildRing).
	RingSpots = {
		Height = 13, -- sobre la lona
		Angle = 42, Range = 34, Brightness = 2.6, Shadows = true,
		OverheadAngle = 70, OverheadBrightness = 2.2,
		Color = Color3.fromRGB(247, 250, 255),
	},
}
