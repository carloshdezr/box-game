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
	-- Caminadora (Fase 3B): te subes, mantienes W y la cinta cambia de velocidad por tramos.
	Treadmill = {
		BeltLength = 8, -- largo de la cinta en studs
		StartPosition = 2.6, -- dónde te deja al subir, medido desde el frente
		FrontLimit = 1.8, -- no puedes pasar de aquí hacia el frente (deja ver al corredor)
		EdgePosition = 7.6, -- si llegas aquí, te caes por detrás
		RunSpeedBase = 16.5, -- tu velocidad máxima corriendo, studs/s
		RunSpeedPerStamina = 0.015, -- Stamina 100 -> 18, igual que el sprint
		TiredRunMultiplier = 0.8,
		Segments = {
			Lento = { Label = "LENTO", Speed = 8, Min = 5, Max = 8, Cost = 2, Stamina = 0.1, Weight = 30 },
			Rapido = { Label = "RÁPIDO", Speed = 13, Min = 4, Max = 7, Cost = 4, Stamina = 0.18, Weight = 45 },
			Sprint = { Label = "SPRINT", Speed = 18, Min = 2.5, Max = 3.5, Cost = 9, Stamina = 0.35, Weight = 25 },
		},
		FirstSegment = "Lento",
		WarmupSeconds = 4, -- primer tramo
		MaxPerMinute = 10, -- Stamina máxima por minuto
		TiredRewardMultiplier = 0.35,
		TumbleSeconds = 1.3, -- duración del tropiezo al caerte
		LandingDistance = 2.5, -- dónde caes, detrás de la cinta
		Sounds = {
			Motor = "rbxassetid://131642848588419", -- treadmill-flinty
			Beep = "rbxassetid://140006631574809", -- Button beep
			Trip = "rbxasset://sounds/ouch.ogg",
		},
		Messages = {
			Fell = "¡Te caíste de la caminadora!",
			Tired = "Te cansaste: descansa y vuelve a subir",
			Left = "Te bajaste de la caminadora",
			Busy = "Ya estás entrenando en otro aparato",
		},
	},
	-- Minijuegos antiguos: pesas y pera se rehacen en la Fase 3, parte B.
	Stations = {
		Pesas = { Duration = 20, Rewards = { Fuerza = 4, Defensa = 4 },
			FirstRepSeconds = 2.4, RepAcceleration = 0.12, MinRepSeconds = 1, Target = 0.75, Window = 0.2 },
		Pera = { Duration = 20, Rewards = { Velocidad = 4, Defensa = 4 },
			BeatSeconds = 0.65, HitWindow = 0.18 },
	},
	MaxMessage = "Llegaste al máximo de tu rango, pelea para subir",
}
