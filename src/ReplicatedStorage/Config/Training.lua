-- Balance inicial aprobado el 2026-11-26. Desde la Fase 3 el saco no usa ronda ni panel.
return {
	StationOrder = { "Saco", "Caminadora", "Banca", "Pera", "Mancuernas", "CuerdaSaltar", "Bicicleta", "Sentadilla",
		"PesoMuerto", "Dominadas", "Abdominales", "Llanta", "SacoDoble", "CuerdaEsquive" },
	-- Dónde va cada estación dentro del edificio (Config/Gym.lua): fila (z) y una columna (x) por copia.
	-- Zona de box al oeste, cardio al centro y fuerza al este; recepción y entrada al sur.
	Layout = {
		Saco = { Zone = "Box", Row = -36, Cols = { -105, -85, -65 } },
		Pera = { Zone = "Box", Row = -12, Cols = { -105, -85, -65 } },
		Caminadora = { Zone = "Cardio", Row = -78, Cols = { -16, 0, 16 } },
		CuerdaSaltar = { Zone = "Cardio", Row = -50, Cols = { -16, 0, 16 } },
		Banca = { Zone = "Fuerza", Row = -78, Cols = { 54, 70, 86 } },
		Mancuernas = { Zone = "Fuerza", Row = -50, Cols = { 54, 70, 86 } },
		Bicicleta = { Zone = "Cardio", Row = -22, Cols = { -16, 0, 16 } },
		Sentadilla = { Zone = "Fuerza", Row = -22, Cols = { 54, 70 } },
		PesoMuerto = { Zone = "Fuerza", Row = -78, Cols = { 106, 122 } },
		Dominadas = { Zone = "Fuerza", Row = -22, Cols = { 106, 122 } },
		Abdominales = { Zone = "Fuerza", Row = 6, Cols = { 54, 70 } },
		Llanta = { Zone = "Fuerza", Row = -50, Cols = { 106, 122 } },
		SacoDoble = { Zone = "Box", Row = 14, Cols = { -112, -98 } },
		CuerdaEsquive = { Zone = "Box", Row = 14, Cols = { -72, -58 } },
	},
	DisplayNames = { Saco = "Saco pesado", Caminadora = "Caminadora", Banca = "Press de banca", Pera = "Pera de velocidad",
		Mancuernas = "Mancuernas", CuerdaSaltar = "Cuerda para saltar", Bicicleta = "Bicicleta", Sentadilla = "Sentadilla",
		PesoMuerto = "Peso muerto", Dominadas = "Dominadas", Abdominales = "Abdominales", Llanta = "Llanta con mazo",
		SacoDoble = "Saco doble", CuerdaEsquive = "Cuerda de esquive" },
	-- Sin candados: todas las estaciones se usan desde Novato. El rango sube el peso, la intensidad o la
	-- resistencia máxima de los aparatos (además del límite por stat de cada uno).
	RankMaxLevel = { Novato = 6, Amateur = 8, ["Semi-pro"] = 10 },
	PromptDistance = 9,
	PromptHoldSeconds = 0.25,
	NoticeSeconds = 4,
	-- Saco libre (Fase 3): cada golpe que conecta suma una fracción; al juntar 1 entero sube el stat.
	Bag = {
		Rewards = {
			Jab = { Fuerza = 0.1, Velocidad = 0.15 },
			Recto = { Fuerza = 0.13, Velocidad = 0.12 },
			Pesado = { Fuerza = 0.3, Velocidad = 0.05 },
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
		Hint = "W: correr · Q / E: velocidad de la cinta · Espacio: bajarte",
		Messages = {
			Fell = "¡Te caíste de la caminadora!",
			Tired = "Te cansaste: descansa y vuelve a subir",
			Left = "Te bajaste de la caminadora",
			Busy = "Ya estás entrenando en otro aparato",
		},
	},
	-- Bicicleta (Amateur): mismo control que la caminadora. Mantienes W para pedalear y Q/E cambian
	-- la resistencia (1-10). La resistencia máxima que mueves depende de tu Stamina; si pones más,
	-- pedaleas lento, gastas más energía y no ganas nada.
	Bike = {
		MinLevel = 1, MaxLevel = 10, StartLevel = 1,
		MaxLevelBase = 3, StaminaPerLevel = 12, -- Stamina 8 -> 3, Stamina 60 -> 8, Stamina 84 -> 10
		StaminaPerLevelSecond = 0.035, -- Stamina por segundo pedaleando, por nivel (nivel 3 = 0.105/s)
		EnergyPerLevel = 0.8, -- energía por segundo, por nivel
		HeavyEnergyMultiplier = 1.6, -- con demasiada resistencia gastas más
		CadenceBase = 0.8, CadencePerLevel = 0.06, HeavyCadence = 0.45, -- velocidad de la animación de pedaleo
		SeatHeight = 1.15, -- altura del centro del personaje sobre el asiento
		Hint = "W: pedalear · Q / E: resistencia · Espacio: bajarte",
		Messages = {
			Heavy = "¡Mucha resistencia! Baja con Q",
			Left = "Te bajaste de la bicicleta",
		},
	},
	-- Aparatos de "repetición con ritmo" (Fase 3C) y la pera. Te subes con F, clic = una repetición,
	-- Q/E = peso, intensidad o ritmo, Espacio = bajarte. Para una estación nueva: copia una entrada,
	-- cambia animaciones, valores y stats.
	-- Place: dónde queda el personaje ("Bench" acostado en el banco, "Floor" acostado en la
	-- colchoneta, "Hang" colgado de la barra; sin Place, de pie). StandOffset: studs hacia el sur del centro.
	-- LimitStat: el stat que decide tu peso máximo (MaxLevelBase + stat / PerLevel). HideParts: piezas del
	-- aparato que desaparecen mientras las tienes en las manos.
	Apparatus = {
		PromptKey = Enum.KeyCode.F,
		BoxPromptKey = Enum.KeyCode.E, -- en la zona de box la F es la guardia: ahí se sube con E (la pera)
		MaxPerMinute = 10, -- máximo por stat por minuto, sumando todos estos aparatos
		TiredRewardMultiplier = 0.35,
		NoticeSeconds = 6,
		Stations = {
			Banca = {
				Type = "Rep", -- clic = una repetición
				Pose = "BancaPose", Rep = "Banca", Fail = "BancaFallo", Prop = "Barra",
				Place = "Bench", HideParts = { "Barra", "Disco" },
				Stats = { Fuerza = 0.05 }, -- por repetición buena, por nivel de peso
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 10,
				-- Peso máximo que aguantas: 2 + Fuerza / 14 (Fuerza 26 -> 3, Fuerza 100 -> 9).
				MaxLevelBase = 2, LimitStat = "Fuerza", PerLevel = 14,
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
				MaxLevelBase = 2, LimitStat = "Fuerza", PerLevel = 14,
				RepSecondsBase = 0.8, RepSecondsPerLevel = 0.04,
				FailSeconds = 1.0,
				EnergyBase = 0.8, EnergyPerLevel = 0.5, BadCost = 2, FailCost = 3,
				SignTitle = "PESO",
			},
			-- Amateur
			Sentadilla = {
				Type = "Rep",
				Pose = "SentadillaPose", Rep = "Sentadilla", Fail = "SentadillaFallo", Prop = "Barra",
				StandOffset = 0.2, HideParts = { "Barra", "Disco" },
				Stats = { Fuerza = 0.04, Stamina = 0.03 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 15,
				MaxLevelBase = 2, LimitStat = "Fuerza", PerLevel = 14,
				RepSecondsBase = 1.0, RepSecondsPerLevel = 0.05,
				FailSeconds = 1.3,
				EnergyBase = 1.2, EnergyPerLevel = 0.6, BadCost = 2, FailCost = 3,
				SignTitle = "PESO",
			},
			Dominadas = {
				Type = "Rep",
				Pose = "DominadasPose", Rep = "Dominada", Fail = "DominadaFallo",
				Place = "Hang",
				Stats = { Fuerza = 0.04, Defensa = 0.03 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 5, -- lastre colgado del cinturón
				MaxLevelBase = 2, LimitStat = "Fuerza", PerLevel = 16,
				RepSecondsBase = 1.0, RepSecondsPerLevel = 0.06,
				FailSeconds = 1.2,
				EnergyBase = 1.2, EnergyPerLevel = 0.6, BadCost = 2, FailCost = 3,
				SignTitle = "LASTRE",
			},
			-- Semi-pro
			PesoMuerto = {
				Type = "Rep",
				Pose = "PesoMuertoPose", Rep = "PesoMuerto", Fail = "PesoMuertoFallo", Prop = "Barra",
				StandOffset = 0.4, HideParts = { "Barra", "Disco" },
				Stats = { Fuerza = 0.07 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 20,
				MaxLevelBase = 1, LimitStat = "Fuerza", PerLevel = 12,
				RepSecondsBase = 1.1, RepSecondsPerLevel = 0.06,
				FailSeconds = 1.3,
				EnergyBase = 1.5, EnergyPerLevel = 0.7, BadCost = 2, FailCost = 4,
				SignTitle = "PESO",
			},
			Abdominales = {
				Type = "Rep",
				Pose = "AbdominalesPose", Rep = "Abdominal", Fail = "AbdominalFallo",
				Place = "Floor",
				Stats = { Defensa = 0.05 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, KgPerLevel = 3, -- disco sobre el pecho
				-- El máximo depende de la Defensa: 2 + Defensa / 14.
				MaxLevelBase = 2, LimitStat = "Defensa", PerLevel = 14,
				RepSecondsBase = 0.8, RepSecondsPerLevel = 0.04,
				FailSeconds = 1.0,
				EnergyBase = 0.8, EnergyPerLevel = 0.5, BadCost = 2, FailCost = 3,
				SignTitle = "PESO",
			},
			Llanta = {
				Type = "Rep", -- cada clic es un mazazo a la llanta
				Pose = "LlantaPose", Rep = "Mazazo", Fail = "MazazoFallo", Prop = "Mazo",
				StandOffset = 2.5, HideParts = { "MazoMango", "MazoCabeza" },
				Stats = { Fuerza = 0.04, Stamina = 0.04 },
				MinLevel = 1, MaxLevel = 10, StartLevel = 1, -- intensidad del mazazo (sin kilos)
				MaxLevelBase = 2, LimitStat = "Fuerza", PerLevel = 14,
				RepSecondsBase = 0.9, RepSecondsPerLevel = 0.04,
				FailSeconds = 1.2,
				EnergyBase = 1.4, EnergyPerLevel = 0.7, BadCost = 2, FailCost = 3,
				SignTitle = "INTENSIDAD",
				HitPart = "Llanta", HitFraction = 0.56, -- momento en que el mazo pega en la llanta
				Hint = "Clic: un mazazo (espera a que termine) · Q / E: intensidad · Espacio: bajarte",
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
				Hint = "Clic cuando la cuerda pase por los pies · Q / E: velocidad · Espacio: bajarte",
			},
			-- Pera de velocidad (Amateur, zona de box): clic izquierdo = mano izquierda y clic derecho =
			-- mano derecha (solo aquí). La pera rebota a un ritmo; pega en cada rebote alternando manos.
			Pera = {
				Type = "Rhythm", Alternate = true, SoftMiss = true, -- fallar solo corta la racha
				Pose = "PeraPose", Hits = { Izq = "PeraIzq", Der = "PeraDer" },
				StandOffset = 1.2,
				Stats = { Velocidad = 0.04, Defensa = 0.03 }, -- por golpe a tiempo, por nivel
				StreakBonus = 0.05, StreakBonusMax = 10,
				MinLevel = 1, MaxLevel = 5, StartLevel = 1,
				PeriodBase = 0.62, PeriodPerLevel = 0.05, -- rebote: nivel 1 = 0.57 s, nivel 5 = 0.37 s
				Window = 0.12,
				LatencySeconds = 0.35,
				LeadIn = 1.0,
				JumpSeconds = 0.26, -- duración de cada golpe
				EnergyPerLevel = 0.3, BadCost = 1,
				SignTitle = "RITMO",
				HitPart = "Pera", HitFraction = 0.45,
				Hint = "Clic izq.: mano izquierda · Clic der.: mano derecha · alterna al ritmo · Q / E: ritmo · Espacio: bajarte",
			},
		},
		Hint = "Clic: una repetición (espera a que termine) · Q / E: peso · Espacio: bajarte",
		Messages = {
			TooFast = "¡Muy rápido! Espera a terminar la repetición",
			TooHeavy = "¡Demasiado peso! Baja con Q",
			Tripped = "¡Te enredaste con la cuerda!",
			LostRhythm = "¡Perdiste el ritmo! Alterna izquierda y derecha",
			Tired = "Te cansaste: descansa y vuelve",
			Left = "Te bajaste del aparato",
			Busy = "Ya estás entrenando en otro aparato",
		},
	},
	-- Zona de box (modo pelea, sin F): saco doble y cuerda de esquive. El servidor decide todo.
	BoxDrills = {
		MaxPerMinute = 10, -- máximo por stat por minuto, sumando los dos
		TiredRewardMultiplier = 0.35,
		NoticeSeconds = 6,
		StreakBonus = 0.1, StreakBonusMax = 10, -- +10 % por esquive seguido, hasta +100 %
		-- Saco doble: golpeas con el combo y regresa rápido hacia ti. Esquiva (Espacio) cuando regresa.
		DoubleEnd = {
			HitStats = { Velocidad = 0.12 }, -- por golpe que conecta (solo si el saco está en su lugar)
			DodgeStats = { Defensa = 0.25 }, -- por esquivar el regreso (con la racha)
			ReturnSeconds = 0.55, -- desde el golpe hasta que regresa a tu cara
			DodgeEarly = 0.3, DodgeLate = 0.12, -- el esquive cuenta si empieza en este margen alrededor del regreso
			Reach = 5, -- si te alejas más que esto, el regreso no te alcanza
			Swing = 1.6, -- cuánto se aleja y regresa el saco (solo visual)
		},
		-- Cuerda de esquive: cuerda a la altura de la cabeza. Avanzas a lo largo de ella y la pasas de
		-- un lado al otro por debajo esquivando (A/D + Espacio). Pasarla sin esquivar = te pega.
		SlipRope = {
			Stats = { Defensa = 0.15 }, -- por cada pasada buena (con la racha)
			LaneWidth = 3.2, -- distancia a los lados de la cuerda en que cuenta
			DeadZone = 0.4,
			DodgeSeconds = 0.5, -- el cruce cuenta si empezaste un esquive hace menos de esto
			MinAdvance = 1.2, -- hay que avanzar a lo largo de la cuerda entre pasadas
		},
		Messages = {
			Advance = "Avanza a lo largo de la cuerda mientras esquivas",
			RopeHit = "¡La cuerda te pegó! Esquiva por debajo (A/D + Espacio)",
			BagHit = "¡Te pegó el saco! Esquiva cuando regrese",
		},
	},
	MaxMessage = "Llegaste al máximo de tu rango, pelea para subir",
}
