-- Balance inicial aprobado el 2026-11-26. Desde la Fase 3 el saco no usa ronda ni panel.
return {
	StationOrder = { "Saco", "Caminadora", "Banca", "Pera", "Mancuernas", "CuerdaSaltar" },
	-- Dónde va cada estación dentro del edificio (Config/Gym.lua): fila (z) y una columna (x) por copia.
	-- Zona de box al oeste, cardio al centro y fuerza al este; recepción y entrada al sur.
	Layout = {
		Saco = { Zone = "Box", Row = -36, Cols = { -105, -85, -65 } },
		Pera = { Zone = "Box", Row = -12, Cols = { -105, -85, -65 } },
		Caminadora = { Zone = "Cardio", Row = -78, Cols = { -16, 0, 16 } },
		CuerdaSaltar = { Zone = "Cardio", Row = -50, Cols = { -16, 0, 16 } },
		Banca = { Zone = "Fuerza", Row = -78, Cols = { 54, 70, 86 } },
		Mancuernas = { Zone = "Fuerza", Row = -50, Cols = { 54, 70, 86 } },
	},
	DisplayNames = { Saco = "Saco pesado", Caminadora = "Caminadora", Banca = "Press de banca", Pera = "Pera",
		Mancuernas = "Mancuernas", CuerdaSaltar = "Cuerda para saltar" },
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
	-- Aparatos de "repetición con ritmo" (Fase 3C). Te subes con F, clic = una repetición,
	-- Q/E = peso o velocidad, Espacio = bajarte. Para una estación nueva: copia una entrada,
	-- cambia animaciones, valores y stats.
	Apparatus = {
		PromptKey = Enum.KeyCode.F,
		MaxPerMinute = 10, -- máximo por stat por minuto, sumando todos estos aparatos
		TiredRewardMultiplier = 0.35,
		NoticeSeconds = 6,
		Stations = {
			Banca = {
				Type = "Rep", -- clic = una repetición
				Pose = "BancaPose", Rep = "Banca", Fail = "BancaFallo", Prop = "Barra",
				Lying = true, -- acostado en el banco
				Stats = { Fuerza = 0.05 }, -- por repetición buena, por nivel de peso
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 10,
				-- Peso máximo que aguantas: 2 + Fuerza / 14 (Fuerza 26 -> 3, Fuerza 100 -> 9).
				MaxLevelBase = 2, FuerzaPerLevel = 14,
				RepSecondsBase = 0.9, RepSecondsPerLevel = 0.05, -- más peso, repetición más lenta
				FailSeconds = 1.1,
				EnergyBase = 1, EnergyPerLevel = 0.6, BadCost = 2, FailCost = 3,
				SignTitle = "PESO",
			},
			Mancuernas = {
				Type = "Rep",
				Pose = "MancuernasPose", Rep = "Mancuernas", Fail = "MancuernasFallo", Prop = "Mancuernas",
				Stats = { Fuerza = 0.04 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 4,
				MaxLevelBase = 2, FuerzaPerLevel = 14,
				RepSecondsBase = 0.8, RepSecondsPerLevel = 0.04,
				FailSeconds = 1.0,
				EnergyBase = 0.8, EnergyPerLevel = 0.5, BadCost = 2, FailCost = 3,
				SignTitle = "PESO",
			},
			CuerdaSaltar = {
				Type = "Rhythm", -- clic cuando la cuerda pasa por los pies
				Pose = "CuerdaPose", Rep = "Salto", Fail = "TropiezoCuerda", Prop = "Cuerda",
				Stats = { Stamina = 0.04, Velocidad = 0.04 }, -- por salto bueno, por nivel
				StreakBonus = 0.05, StreakBonusMax = 10, -- +5 % por salto seguido, hasta +50 %
				MinLevel = 1, MaxLevel = 5, StartLevel = 1,
				PeriodBase = 1.1, PeriodPerLevel = 0.12, -- vuelta de la cuerda: nivel 1 = 0.98 s, nivel 5 = 0.5 s
				Window = 0.16, -- margen alrededor del momento justo
				LatencySeconds = 0.35, -- cuánto tiempo atrás se acepta la hora del clic que manda el cliente
				LeadIn = 1.2, -- segundos antes de la primera vuelta y tras un tropiezo
				JumpSeconds = 0.32, FailSeconds = 1.0,
				EnergyPerLevel = 0.5, BadCost = 2,
				RopeRadius = 2.6,
				SignTitle = "VELOCIDAD",
			},
		},
		Messages = {
			TooFast = "¡Muy rápido! Espera a terminar la repetición",
			TooHeavy = "¡Demasiado peso! Baja con Q",
			Tripped = "¡Te enredaste con la cuerda!",
			Tired = "Te cansaste: descansa y vuelve",
			Left = "Te bajaste del aparato",
			Busy = "Ya estás entrenando en otro aparato",
		},
	},
	-- Minijuego antiguo de la pera (Amateur): se rehace con el control izquierda/derecha.
	Stations = {
		Pera = { Duration = 20, Rewards = { Velocidad = 4, Defensa = 4 },
			BeatSeconds = 0.65, HitWindow = 0.18 },
	},
	MaxMessage = "Llegaste al máximo de tu rango, pelea para subir",
}
