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
	-- Caminadora (Fase 3B): te subes, eliges la velocidad (Q baja, E sube; en celular − y +)
	-- y mantienes W. Si la cinta va más rápido de lo que puedes correr, te arrastra y te caes.
	Treadmill = {
		BeltLength = 8, -- largo de la cinta en studs
		StartPosition = 2.6, -- dónde te deja al subir, medido desde el frente
		FrontLimit = 1.8, -- no puedes pasar de aquí hacia el frente
		EdgePosition = 7.6, -- si llegas aquí, te caes por detrás
		PromptKey = Enum.KeyCode.F, -- tecla para subirse (E es subir velocidad)
		-- Niveles de velocidad de la cinta (como en un gym): velocidad = SpeedBase + nivel * SpeedPerLevel.
		MinLevel = 1,
		MaxLevel = 10,
		StartLevel = 1,
		SpeedBase = 4, -- studs/s
		SpeedPerLevel = 1.6, -- nivel 1 = 5.6, nivel 5 = 12, nivel 10 = 20
		LevelChangeSeconds = 0.12, -- tiempo mínimo entre cambios de nivel
		-- Lo más rápido que puedes correr depende de tu Stamina (Stamina 1 ≈ 9.1, aguanta el nivel 3;
		-- Stamina 100 ≈ 18, aguanta el nivel 8). Cansado corres un 20 % más lento.
		RunSpeedBase = 9,
		RunSpeedPerStamina = 0.09,
		RunSpeedMax = 22,
		TiredRunMultiplier = 0.8,
		-- Por segundo corriendo, por nivel: más nivel, más Stamina y más gasto de energía.
		StaminaPerLevel = 0.04, -- nivel 3 = 0.12/s, nivel 8 = 0.32/s
		EnergyPerLevel = 0.9, -- nivel 3 = 2.7/s, nivel 8 = 7.2/s
		MaxPerMinute = 10, -- Stamina máxima por minuto
		TiredRewardMultiplier = 0.35,
		TumbleSeconds = 1.3, -- duración del tropiezo al caerte
		LandingDistance = 2.5, -- dónde caes, detrás de la cinta
		Sounds = {
			Motor = "rbxassetid://131642848588419", -- treadmill-flinty
			Beep = "rbxassetid://140006631574809", -- Button beep (al cambiar de nivel)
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
