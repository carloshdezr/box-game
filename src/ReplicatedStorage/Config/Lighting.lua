-- Iluminación del club (revisión visual 2026-12-08). La aplica LightingService al arrancar el servidor
-- (se replica a todos). Luz cálida de gimnasio; el ring tiene su propia estructura de focos.
-- Ambient alto a propósito: en gráficos bajos y en celular Roblox apaga muchas luces y el club
-- debe seguir viéndose claro solo con la luz ambiente.
return {
	Properties = {
		ClockTime = 14,
		Brightness = 1.6,
		Ambient = Color3.fromRGB(128, 112, 100),
		OutdoorAmbient = Color3.fromRGB(138, 124, 112),
		ColorShift_Top = Color3.fromRGB(255, 236, 210),
		ColorShift_Bottom = Color3.fromRGB(60, 50, 46),
		EnvironmentDiffuseScale = 0.45,
		EnvironmentSpecularScale = 0.55,
		GlobalShadows = true,
		ShadowSoftness = 0.35,
		ExposureCompensation = 0.15,
		FogEnd = 100000,
	},
	-- Efectos de postproceso (se crean si no existen; los demás del lugar se apagan).
	Bloom = { Intensity = 0.45, Size = 22, Threshold = 1.5 },
	Color = { Brightness = 0.02, Contrast = 0.1, Saturation = 0.14, TintColor = Color3.fromRGB(255, 246, 234) },
	SunRays = { Intensity = 0.02, Spread = 0.6 },
	Atmosphere = { Density = 0.22, Offset = 0, Color = Color3.fromRGB(214, 196, 176), Decay = Color3.fromRGB(120, 96, 80), Glare = 0, Haze = 0.4 },
	-- Estructura de focos del ring (FightService.BuildRing).
	RingSpots = {
		Height = 13, -- sobre la lona
		Angle = 42, Range = 34, Brightness = 2.6, Shadows = false,
		OverheadAngle = 70, OverheadBrightness = 2.2,
		Color = Color3.fromRGB(255, 244, 222),
	},
}
