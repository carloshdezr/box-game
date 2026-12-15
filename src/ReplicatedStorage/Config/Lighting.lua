-- Iluminación del club (revisión visual 2026-12-08). La aplica LightingService al arrancar el servidor
-- (se replica a todos). Luz de día blanca azulada (Carlos, 2026-12-15): cada color se cambió por uno frío con la
-- MISMA luminosidad que el cálido anterior, así no hay ni más ni menos luz. El ring tiene su propia estructura de focos.
-- Ambient alto a propósito: en gráficos bajos y en celular Roblox apaga muchas luces y el club
-- debe seguir viéndose claro solo con la luz ambiente.
return {
	FixtureColor = Color3.fromRGB(237, 245, 253),
	WindowRays = { Transparency = .93, Width = 7, Length = 24, MaxCount = 12 }, -- rayos suaves de las ventanas del lado del sol (2026-12-13)
	Properties = {
		ClockTime = 14.5, -- luz de día (a las 17.7 el sol teñía de naranja las paredes)
		Brightness = 1.25, -- (2026-12-14 v4 serio: antes 1.6) menos sol directo: menos brillo de plástico en la piel
		Ambient = Color3.fromRGB(146, 150, 159), -- (antes cálido 158,148,140) más bajo deja el hule negro
		OutdoorAmbient = Color3.fromRGB(115, 122, 134),
		ColorShift_Top = Color3.fromRGB(226, 236, 250), -- (antes sol de tarde 255,232,204)
		ColorShift_Bottom = Color3.fromRGB(43, 53, 69),
		EnvironmentDiffuseScale = 0.55, -- (2026-12-13: antes 0.45) luz de cielo más pareja en las caras en sombra
		EnvironmentSpecularScale = 0, -- (v4 mate: antes 0.2) sin reflejos del entorno en personajes ni piso
		GlobalShadows = true,
		ShadowSoftness = 0.2, -- (v4 luz más suave: antes 0.1; la orilla sigue definida)
		ExposureCompensation = -0.15, -- (v4 menos exposición: antes 0.12)
		FogEnd = 100000,
	},
	-- Cielo propio sin disco de sol ni luna: al atardecer el disco blanco se veía pegado en las ventanas.
	Sky = { CelestialBodiesShown = false, StarCount = 0 },
	-- Efectos de postproceso (se crean si no existen; los demás del lugar se apagan).
	-- 2026-12-13 nítido (Carlos: «vago, de plastilina»): bloom casi apagado y sin bruma; más contraste y color limpio.
	Bloom = { Intensity = 0.05, Size = 8, Threshold = 2.4 },
	-- Skill arte-roblox: contraste +0.1, saturación negativa y tinte cálido (antes saturación +0.14, se veía de juguete).
	-- v4 (2026-12-14, Carlos: «serio, de anime de pelea, no caricatura brillante»): saturación baja, tinte frío leve.
	-- Se probaron 3 ajustes (docs/capturas/vfx/v4_look_ajustes.jpg); este queda entre el A y el B.
	Color = { Brightness = 0, Contrast = 0.14, Saturation = -0.06, TintColor = Color3.fromRGB(246, 249, 255) },
	SunRays = { Intensity = 0, Spread = 0.5 },
	Atmosphere = { Density = 0.04, Offset = 0, Color = Color3.fromRGB(211, 225, 239), Decay = Color3.fromRGB(113, 135, 157), Glare = 0, Haze = 0 },
	-- Estructura de focos del ring (FightService.BuildRing).
	RingSpots = {
		Height = 13, -- sobre la lona
		Angle = 42, Range = 34, Brightness = 2.6, Shadows = true,
		OverheadAngle = 70, OverheadBrightness = 2.2,
		Color = Color3.fromRGB(247, 250, 255),
	},
}
