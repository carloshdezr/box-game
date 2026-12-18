-- Fase 4: pelea en el ring contra un NPC. Valores provisionales para probar y ajustar.
return {
    Display = {
        Ink=Color3.fromRGB(11,16,28), Paper=Color3.fromRGB(255,244,217),
        Mint=Color3.fromRGB(80,242,214), Red=Color3.fromRGB(255,83,73),
        Energy=Color3.fromRGB(255,206,88), Guard=Color3.fromRGB(144,186,255),
        LowLife=.25, PulseSeconds=1.1, TrailHold=.2, TrailFall=.36,
    },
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
	Finisher = { Seconds = 1.8, SlowSpeed = 0.15, SlowSeconds = 0.9, LaunchSpeed = 30, LaunchUp = 12, LaunchSeconds = 0.35, CameraDistance = 7 },
	ExitFadeSeconds = 0.35, -- fundido a negro antes de aparecer junto al ring (y otro tanto al volver)
	MaxHealth = 100,

	-- Daño: golpe limpio = PunchDamage (Config/Combat) × DamageScale × (1 + Fuerza / FuerzaDivisor) ÷ (1 + Defensa / DefensaDivisor).
	DamageScale = 0.35, -- para que un round de 60 s no se acabe en segundos (vida 100)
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
}
