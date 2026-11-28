-- Balance inicial aprobado el 2026-11-26. Desde la Fase 3 el saco no usa ronda ni panel.
return {
	StationOrder = { "Saco", "Caminadora", "Pesas", "Pera" },
	Copies = 2,
	CooldownSeconds = 5,
	ResultGraceSeconds = 5,
	PromptDistance = 9,
	MaxRoundDistance = 14,
	CheckSeconds = 0.5,
	PromptHoldSeconds = 0.25,
	NoticeSeconds = 4,
	-- Saco libre (Fase 3): cada golpe que conecta suma una fracción; al juntar 1 entero sube el stat.
	Bag = {
		Rewards = {
			Jab = { Fuerza = 0.1, Velocidad = 0.15 },
			Gancho = { Fuerza = 0.15, Velocidad = 0.1 },
			Uppercut = { Fuerza = 0.3, Velocidad = 0.1 },
		},
		MaxPerMinute = 10, -- máximo por stat en cada minuto
		NoticeSeconds = 8,
		LimitMessage = "Llegaste al máximo por minuto: descansa o entrena otra cosa",
		MaxSwingDegrees = 35,
		MaxTwistDegrees = 25,
		DampingTorque = 900,
		Density = 0.6,
	},
	-- Minijuegos antiguos: se rehacen en la Fase 3, parte B.
	Stations = {
		Caminadora = { Duration = 20, Rewards = { Stamina = 4 },
			RisePerSecond = 0.65, FallPerSecond = 0.4, ZoneMin = 0.4, ZoneMax = 0.65, InitialLevel = 0.3 },
		Pesas = { Duration = 20, Rewards = { Fuerza = 4, Defensa = 4 },
			FirstRepSeconds = 2.4, RepAcceleration = 0.12, MinRepSeconds = 1, Target = 0.75, Window = 0.2 },
		Pera = { Duration = 20, Rewards = { Velocidad = 4, Defensa = 4 },
			BeatSeconds = 0.65, HitWindow = 0.18 },
	},
	MaxMessage = "Llegaste al máximo de tu rango, pelea para subir",
}
