-- Solo boxeo. Premios iniciales ~20 s/punto con ritmo y descansos normales.
return {
 StationOrder = { "Saco", "Pera", "CuerdaSaltar", "SacoDoble", "CuerdaEsquive" },
 Layout = {
  -- A los dos lados del pasillo central, agrupadas por stat (Config/Gym → StatZones):
  -- oeste Fuerza y Velocidad, este Stamina y Defensa.
  Saco = { Zone="Box", Row=14, Cols={-94,-79.5,-65} },
  Pera = { Zone="Box", Row=14, Cols={-49,-34.5,-20} },
  CuerdaSaltar = { Zone="Box", Row=14, Cols={20,34.5,49} },
  SacoDoble = { Zone="Box", Row=14, Cols={64.25,78.75} },
  CuerdaEsquive = { Zone="Box", Row=14, Cols={93.25,107.75} },
 },
 -- Botón de usar: la acción en grande («SALTAR CUERDA») y debajo lo que suma («+ Stamina»).
 ActionNames = { Saco="Golpear costal", Pera="Pegar a la pera", CuerdaSaltar="Saltar cuerda",
  SacoDoble="Saco doble", CuerdaEsquive="Esquivar cuerda" },
 -- Ícono que flota sobre el tapete libre.
 StationIcons = { Saco="StatFuerza", Pera="StatVelocidad", CuerdaSaltar="StatStamina", SacoDoble="StatDefensa", CuerdaEsquive="Esquiva" },
 -- «Solo pelea» (2026-12-21): las estaciones son de práctica (golpes, esquives y combo), ya no dan stats.
 DisplayNames = { Saco="Costal · Práctica", Pera="Pera · Práctica",
  CuerdaSaltar="Cuerda para saltar", SacoDoble="Saco doble · Esquives", CuerdaEsquive="Cuerda · Esquives" },
 RankMaxLevel = { Novato=6, Amateur=8, ["Semi-pro"]=10, Profesional=12, ["Campeón nacional"]=14, ["Campeón mundial"]=16 },
 PromptDistance=9, PromptHoldSeconds=0.25, NoticeSeconds=4,
	Bag = {
		Rewards = {
			Jab = { Fuerza = 0.03 },
			Recto = { Fuerza = 0.035 },
			Pesado = { Fuerza = 0.08 },
			Gancho = { Fuerza = 0.04 },
			Uppercut = { Fuerza = 0.045 },
		},
		MaxPerMinute = 4, -- máximo por stat en cada minuto
		NoticeSeconds = 8,
		LimitMessage = "Llegaste al máximo por minuto: descansa o entrena otra cosa",
		MaxSwingDegrees = 35,
		MaxTwistDegrees = 25,
		DampingTorque = 900,
		Density = 0.6,
	},

 Apparatus = {
  PromptKey=Enum.KeyCode.E, BoxPromptKey=Enum.KeyCode.E,
  MaxPerMinute=4, TiredRewardMultiplier=0.35, NoticeSeconds=6,
  LevelRewardStep=0.1, -- +10% por nivel: ritmo más difícil, sin multiplicar por frecuencia
  Stations = {
			CuerdaSaltar = {
				Decorativa = true, -- 2026-12-21: solo daba Stamina; ahora es decoración (sin botón ni letrero)
				Type = "Rhythm", -- clic cuando la cuerda pasa por los pies
				Pose = "CuerdaPose", Rep = "Salto", Fail = "TropiezoCuerda", Prop = "Cuerda",
				Stats = { Stamina = 0.05 }, -- por segundo de ritmo validado
				StreakBonus = 0, StreakBonusMax = 10, -- la racha es práctica, no multiplica los stats
				MinLevel = 1, MaxLevel = 5, StartLevel = 1,
				PeriodBase = 1.1, PeriodPerLevel = 0.12, -- vuelta de la cuerda: nivel 1 = 0.98 s, nivel 5 = 0.5 s
				Window = 0.16, -- margen alrededor del momento justo
				LatencySeconds = 0.35, -- cuánto tiempo atrás se acepta la hora del clic que manda el cliente
				LeadIn = 1.2, -- segundos antes de la primera vuelta y tras un tropiezo
				JumpSeconds = 0.32, FailSeconds = 1.0,
				EnergyPerLevel = 0.5, BadCost = 2,
				RopeRadius = 2.6,
				SignTitle = "VELOCIDAD",
				Hint = "Clic al pasar la cuerda · Q / E velocidad · Espacio salir",
			},
			-- Pera de velocidad (Amateur, zona de box): clic izquierdo = mano izquierda y clic derecho =
			-- mano derecha (solo aquí). La pera rebota a un ritmo; pega en cada rebote alternando manos.
			Pera = {
				Type = "Rhythm", Alternate = true, SoftMiss = true, -- fallar solo corta la racha
				Pose = "PeraPose", Hits = { Izq = "PeraIzq", Der = "PeraDer" },
				StandOffset = 1.2,
				Stats = { Velocidad = 0.05 }, -- por segundo de ritmo validado
				StreakBonus = 0, StreakBonusMax = 10,
				MinLevel = 1, MaxLevel = 5, StartLevel = 1,
				PeriodBase = 0.62, PeriodPerLevel = 0.05, -- rebote: nivel 1 = 0.57 s, nivel 5 = 0.37 s
				Window = 0.12,
				LatencySeconds = 0.35,
				LeadIn = 1.0,
				JumpSeconds = 0.26, -- duración de cada golpe
				EnergyPerLevel = 0.3, BadCost = 1,
				SignTitle = "RITMO",
				HitPart = "Pera", HitFraction = 0.45,
				Hint = "Clic izq. / der. alternando al ritmo · Q / E ritmo · Espacio salir",
			},
		},
  Hint="Clic: ritmo · Q / E: nivel · Espacio: salir",
  Messages = { Tripped="¡Te enredaste con la cuerda!", LostRhythm="¡Perdiste el ritmo! Alterna izquierda y derecha",
   Tired="Te cansaste: descansa y vuelve", Left="Terminaste el ejercicio", Busy="Ya estás entrenando" },
 },
	BoxDrills = {
		MaxPerMinute = 4, -- máximo por stat por minuto, sumando los dos
		TiredRewardMultiplier = 0.35,
		NoticeSeconds = 6,
		StreakBonus = 0, StreakBonusMax = 10, -- racha visual; presupuesto compartido entre ambos ejercicios
		-- Saco doble: golpeas con el combo y regresa rápido hacia ti. Esquiva (Espacio) cuando regresa.
		DoubleEnd = {
			HitStats = {}, -- por golpe que conecta (solo si el saco está en su lugar)
			DodgeStats = { Defensa = 0.1 }, -- por esquivar el regreso (con la racha)
			ReturnSeconds = 0.55, -- desde el golpe hasta que regresa a tu cara
			DodgeEarly = 0.3, DodgeLate = 0.12, -- el esquive cuenta si empieza en este margen alrededor del regreso
			Reach = 5, -- si te alejas más que esto, el regreso no te alcanza
			Swing = 1.6, -- cuánto se aleja y regresa el saco (solo visual)
		},
		-- Cuerda de esquive: cuerda a la altura de la cabeza. Avanzas a lo largo de ella y la pasas de
		-- un lado al otro por debajo esquivando (A/D + Espacio). Pasarla sin esquivar = te pega.
		SlipRope = {
			Stats = { Defensa = 0.075 }, -- por cada pasada buena (con la racha)
			LaneWidth = 3.2, -- distancia a los lados de la cuerda en que cuenta
			DeadZone = 0.4,
			DodgeSeconds = 0.5, -- el cruce cuenta si empezaste un esquive hace menos de esto
			MinAdvance = 0.9, -- hay que avanzar a lo largo de la cuerda entre pasadas
			AdvanceWeight = 0.5, -- dentro del carril el esquive cruza y avanza solo (≈1.2 studs por pasada)
		},
		Messages = {
			Advance = "Avanza a lo largo de la cuerda mientras esquivas",
			RopeHit = "¡La cuerda te pegó! Para cruzar usa el esquive",
			BagHit = "¡Te pegó el saco! Esquiva cuando regrese",
		},
	},
	MaxMessage = "Llegaste al máximo de tu rango, pelea para subir",
}
