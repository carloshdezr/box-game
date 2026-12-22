-- Fase 4: pelea en el ring contra un NPC. Valores provisionales para probar y ajustar.
return {
	-- Rounds
	Rounds = 3,
	RoundSeconds = 60,
	RestSeconds = 8, -- descanso entre rounds, cada uno en su esquina
	Intro = { VSSeconds=2.6, PoseSeconds=2, FightSeconds=.7, CameraDistance=9, CameraHeight=1.1, CameraSide=1.3 },
	-- Cuánto antes de las cuerdas se detiene el centro del cuerpo (empujones, esquives, remate y vigilancia).
	RingMargin = 0.9,
	CountSeconds = 0.5, -- cada número del conteo de KO (1 a 10)
	ResultSeconds = 8, -- festejo del ganador (hasta 4 s) y luego el panel de resultado, antes de salir del ring
	-- Remate anime del KO (solo visual, máx. 2 s). El NPC sale volando a esta velocidad.
	Finisher = { Seconds = 1.8, SlowSpeed = 0.15, SlowSeconds = 0.9, LaunchSpeed = 30, LaunchUp = 12, LaunchSeconds = 0.35, CameraDistance = 7,
		KOClearance = 5.5 }, -- espacio libre detrás del noqueado: cae de espaldas y debe quedar dentro del ring
	ExitFadeSeconds = 0.35, -- fundido a negro antes de aparecer junto al ring (y otro tanto al volver)
	MaxHealth = 100,

	-- Daño: golpe limpio = PunchDamage (Config/Combat) × DamageScale × (1 + Fuerza / FuerzaDivisor) ÷ (1 + Defensa / DefensaDivisor).
	-- 2026-12-22: 0.35 → 0.22 con todos en Fuerza y Defensa 250. Un golpe limpio quita ~29 % de su PunchDamage
	-- (jab 1.4, recto 1.9, gancho 2.3, uppercut 4 de 100 de vida): un combo limpio completo ≈ 10, KO ≈ 10 combos
	-- limpios. Entre dos jugadores parejos la pelea dura unos 2 a 3 rounds (la vida no se recupera entre rounds).
	DamageScale = 0.22,
	-- La Velocidad ya acelera los golpes y la Stamina sube la energía (el mismo sistema del gym).
	FuerzaDivisor = 100, -- Fuerza 50 -> +50 % de daño
	DefensaDivisor = 150, -- Defensa 75 -> recibes 2/3 del daño
	-- La ventana de contragolpe (esquive a tiempo → golpe más fuerte) está en Config/Combat.lua → Counter.
	-- Alcance en el ring: Config/Combat.lua → FighterReach (mismo para jugador y NPC).
	FacingDot = 0.3,

	PromptKey = Enum.KeyCode.E, -- «Pelear contra NPC» (la F es la guardia en la zona de box)

	-- NPC del ring. Level = qué rival sale al pulsar «Pelear contra NPC».
	Level = 1,
	NPCs = {
		{
			Name = "Beto «El Sparring»",
			Appearance = { Piel = 1, Cabello = 2, Cara = 2, Shorts = 2 },
			Stats = { Fuerza = 25, Velocidad = 20, Stamina = 25, Defensa = 15 },
			AI = {
				ThinkSeconds = 0.12, -- cada cuánto decide
				ReactionMin = 0.12, ReactionMax = 0.5, -- tarda en reaccionar a tu golpe (a veces tarde)
				BlockChance = 0.3, -- al ver venir tu golpe: se cubre…
				DodgeChance = 0.18, -- …o esquiva (si no, recibe)
				BlockHold = { 0.5, 1.1 }, -- segundos que se queda cubierto
				ComboMin = 1, ComboMax = 3, -- golpes seguidos al atacar
				AttackPause = { 1.0, 2.2 }, -- descanso entre combos
				OpeningChance = 0.25, -- al acabar un combo, a veces se queda quieto (te deja una oportunidad)
				OpeningSeconds = 0.9,
				LowEnergy = 0.3, -- con menos energía se cubre y se aleja…
				RecoverEnergy = 0.6, -- …hasta recuperar esto
				-- Con guardia recupera energía rápido (Config/Combat → RegenGuardMultiplier): entre combos, si le
				-- falta energía, descansa cubierto en vez de quedarse abierto (salvo cuando te deja una oportunidad).
				GuardRestEnergy = 0.65,
				Distance = 3.2, -- distancia a la que le gusta pelear
				CircleChance = 0.35, -- a veces se mueve de lado alrededor de ti
				HeavyChance = 0.2, -- al atacar, a veces lanza el golpe pesado en vez del combo
				FeintChance = 0.1, -- a veces amaga un golpe (finta) y se cubre
			},
		},
		{
			Name = "Rocco «Mazo» Díaz", -- pega duro (Amateur, para la Fase 5)
			Appearance = { Piel = 3, Cabello = 1, Cara = 4, Shorts = 3 },
			Stats = { Fuerza = 120, Velocidad = 60, Stamina = 80, Defensa = 70 },
			AI = {
				ThinkSeconds = 0.1, ReactionMin = 0.1, ReactionMax = 0.4, BlockChance = 0.35, DodgeChance = 0.2,
				BlockHold = { 0.5, 1 }, ComboMin = 2, ComboMax = 4, AttackPause = { 0.5, 1.4 }, OpeningChance = 0.18,
				OpeningSeconds = 0.7, LowEnergy = 0.25, RecoverEnergy = 0.55, GuardRestEnergy = 0.7, Distance = 3, CircleChance = 0.3, HeavyChance = 0.3, FeintChance = 0.2,
			},
		},
	},

	-- Sonido y ring
	Sounds = {
		Bell = "rbxassetid://135309651997361", -- Boxing Bell (Creator Store)
		BellFallback = "rbxassetid://1093200386",
	},
	-- Segundos que el ring queda apartado para el primero de la fila cuando se libera.
	QueueHoldSeconds = 20,
	-- Emparejamiento (2026-12-13, como los juegos de box populares): el Ring 1 es de práctica contra el NPC; los
	-- demás tienen dos tapetes enfrente (rojo = esquina del jugador A, azul = B). Con un jugador en cada tapete hay
	-- cuenta regresiva (si alguien se baja se cancela) y los dos suben a pelear. Quien espera solo un rato aparece
	-- en un aviso para los demás con el botón «¡PELEAR!», que lleva al tapete libre.
	PracticeRing = 1,
	Matchmaking = {
		CountdownSeconds = 4,
		PadSize = Vector3.new(5, 0.25, 5),
		Forward = 26.5, -- del centro del ring hacia el pasillo (studs), lejos de donde sales del ring
		Sides = { 2.5, 9.5 }, -- a lo largo del ring: tapete rojo y tapete azul
		WaitBeforeInvite = 1.5, -- segundos solo en el tapete antes de avisar a los demás (no por pasar caminando)
		Red = Color3.fromRGB(200, 45, 45), Blue = Color3.fromRGB(45, 95, 210),
	},
	Messages = {
		PadBusy = "Ese tapete ya está ocupado",
		Invite = "%s (%s) te espera en el Ring %d",
		Busy = "Todos los rings están ocupados",
		Queued = "Estás en la fila del Ring %d (puesto %d)",
		YourTurn = "¡Ring %d libre! Es tu turno (%d s)",
		NotReady = "Espera a que cargue tu progreso",
		Training = "Bájate del aparato primero",
	},

	-- Stats por pelear (2026-12-18, docs/ECONOMIA.md → «Stats por pelear»). Lo calcula FightRewards en el servidor.
	-- Cada stat sale de lo que hiciste en la pelea, se multiplica por el resultado y el modo, y nunca pasa del tope
	-- del rango. El gym sigue siendo la forma principal: una pelea completa da menos que el mismo tiempo en el gym.
	StatRewards = {
		PerHit = 0.08, -- Fuerza por golpe limpio conectado
		PerDodge = 0.25, -- Velocidad por esquive
		PerBlock = 0.15, -- Defensa por golpe bloqueado
		PerMinute = 0.8, -- Stamina por minuto peleando (rounds, sin contar la presentación)
		PerRound = 0.4, -- Stamina por round aguantado
		MaxPerStat = 3, -- máximo por stat en una pelea (antes de multiplicar)
		Result = { Victoria = 1.25, Derrota = 0.6, Empate = 0.9, Abandono = 0.6 }, -- ganar da bono; perder da menos, pero algo
		Mode = { PvP = 1, Sparring = 0.45 }, -- contra Beto se gana bastante menos
		-- Sparring (2026-12-19, pedido de Carlos): las primeras 3 peleas del día contra Beto dan de 3 a 5 puntos
		-- repartidos según lo que hiciste (perdiendo, de 2 a 5). Después cada pelea vale ×0.8 de la anterior,
		-- hasta el tope diario de 12.
		SparringFirst = { Fights = 3, Min = 3, Max = 5, LossFactor = 0.67 },
		SparringDecay = 0.8,
		SparringDailyCap = 12,
		PvPDailyCap = 60, -- también tope en PvP, para que dos cuentas no se regalen stats
		MinTotal = 1, -- una pelea terminada siempre da al menos 1 punto (si queda espacio bajo el tope)
		MinSeconds = 25, -- peleas más cortas no dan nada (igual que las monedas)
	},
	ResultScreenSeconds = 25, -- la pantalla de resultado se cierra sola si no pulsas nada
	RematchSeconds = 15, -- tiempo para pedir la revancha después de salir del ring
}
