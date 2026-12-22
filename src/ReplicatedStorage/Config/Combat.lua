-- Balance de golpes, esquive, bloqueo y energía (Fase 3). Valores provisionales.
-- Golpe pesado (clic derecho): fuera del combo, preparación larga, más daño y rompe más la guardia.
-- La animación es el gancho de derecha de Mixamo (gancho_atras); su duración e impacto están en Config/Boxer.lua.
local heavy = {
	Name = "Pesado",
	Damage = 13, -- jab 5, uppercut 14 (antes de Fuerza/Defensa y del DamageScale del ring)
	GuardDamage = 45, -- con guardia 100: 2 o 3 pesados la rompen (el uppercut quita 35)
	Cost = 14, -- energía
	CooldownSeconds = 1.1, -- entre un pesado y el siguiente
	ExposedSeconds = 0.35, -- tras el pesado no puedes golpear ni esquivar
	ResetsCombo = true, -- el siguiente clic izquierdo empieza en jab
	-- Carga: mantener clic derecho (o el botón PESADO) echa el brazo atrás; al soltar sale el golpe.
	-- Más carga = más daño y empuje. Mientras cargas no puedes cubrirte ni esquivar (eres vulnerable),
	-- y un golpe limpio te corta la carga. El NPC no carga: su aviso rojo sigue igual.
	Charge = {
		MaxSeconds = 0.6, -- carga completa
		DamageBonus = 0.30, -- +30 % de daño con carga completa (proporcional a la carga)
		PushBonus = 0.30, -- +30 % de empuje con carga completa
		ExtraCost = 6, -- energía extra con carga completa (proporcional), además de Cost
		AutoReleaseSeconds = 1.4, -- si la mantienes de más, el golpe sale solo
		FastReleaseFrom = 0.2, -- desde esta carga (0 a 1) el golpe sale rápido al soltar
		ReleaseImpactSeconds = 0.13, -- del soltar al impacto (un pesado normal tarda ~0.5 s en preparar)
		ImpactHitstopBonus = 0.05, -- pausa de impacto extra con carga completa (se siente el golpe)
		WindupFraction = 0.45, -- hasta qué punto de la preparación del pesado se echa el brazo atrás
		GlowColor = Color3.fromRGB(255, 120, 40),
		SoundPitchFrom = 0.55, SoundPitchTo = 1.35, -- el silbido de carga sube de tono
	},
}
return {
 -- CombatMode lo publica el servidor. Modo desconocido usa PvP: sin ayudas.
 Modes = {
  NPC = { ShowReadabilityCues=true, ShowSlowMotion=true, PerfectFlashSeconds=.3, PerfectFillTransparency=.1, PerfectOutlineTransparency=0 },
  PvP = { ShowReadabilityCues=false, ShowSlowMotion=false, PerfectFlashSeconds=.15, PerfectFillTransparency=.85, PerfectOutlineTransparency=.55 },
 },
 HitStun = { LightSeconds=.3, HeavySeconds=.5, CounterSeconds=.6,
  ChainHits=3, ChainGapSeconds=1.5, ImmunitySeconds=.8 },
 Readability = {
  LightWarningSeconds=.4, HeavyWarningSeconds=.75, PerfectWindowSeconds=.12,
  MissOpenSeconds=.65, PerfectOpenSeconds=1, BrokenOpenSeconds=1.5, ExhaustedOpenSeconds=2.5,
  OpenDamageMultiplier=1.3, SlowSeconds=.15, SlowAnimationSpeed=.2, PerfectFlashSeconds=.3,
  BurstMin=1, BurstMax=3, PauseMin=1.2, PauseMax=1.8,
  LightColor=Color3.fromRGB(255,220,70), HeavyColor=Color3.fromRGB(255,65,65),
  OpenColor=Color3.fromRGB(255,145,40), PerfectColor=Color3.fromRGB(110,235,255),
  GuardColor=Color3.fromRGB(110,170,255),
  WarningPitch=1.4, HeavyWarningPitch=.65, PerfectPitch=1.6,
 },

	Heavy = heavy,
	-- Clic izquierdo: el jugador no elige el golpe, sigue esta cadena.
	Combo = { "Jab", "Recto", "Gancho", "Uppercut" }, -- izq., der., izq., der. (Mixamo, 2026-11-29)
	ComboResetSeconds = 0.8, -- si pasa más tiempo entre golpes, vuelve al jab
	UppercutExposedSeconds = 0.18, -- el cierre deja un momento sin poder pegar
	InputBufferFraction = 0.45, -- un clic en el último tramo del golpe se guarda para el siguiente
	ServerToleranceSeconds = 0.08, -- margen de red al validar el siguiente golpe

	-- Velocidad: duración = base * max(MinSpeedFactor, 1 / (1 + Velocidad / SpeedDivisor))
	-- 2026-12-22: 250 → 1000. Con Velocidad 250 los golpes duran el 80 % de su animación (jab 0.32 s); antes
	-- llegaban al tope de 60 % y se veían acelerados.
	SpeedDivisor = 1000,
	MinSpeedFactor = 0.6,

	-- Energía
	EnergyBase = 100,
	EnergyPerStamina = 0.5, -- Stamina 100 -> 150 de energía máxima
	RegenPerSecond = 22,
	RegenPerStamina = 0.05,
	RegenDelaySeconds = 0.8, -- se recupera solo si dejas de gastar
	-- Recuperación según la guardia (2026-12-10): cubrirse (F) es la forma de recuperar aire.
	-- Multiplican la velocidad base (RegenPerSecond + Stamina × RegenPerStamina). Mientras golpeas
	-- (incluida la carga del pesado) o esquivas no se recupera nada.
	RegenGuardMultiplier = 1.5, -- con guardia: 150 % de la base
	RegenOpenMultiplier = 0.4, -- sin guardia: 40 % de la base
	RegenTrainingMultiplier = 1, -- en un aparato del gym (no puedes cubrirte): base sin cambios
	TiredFraction = 0.2, -- por debajo de esto estás cansado
	TiredPunchSlowdown = 1.4, -- cansado, los golpes tardan 40 % más
	TiredRewardMultiplier = 0.35,
	-- Ruptura de stamina: con la energía en 0 quedas aturdido (tambaleo), sin golpear, esquivar ni cubrirte,
	-- recibes más daño y tu guardia se vacía. Al salir tienes un poco de energía.
	Stun = {
		Seconds = 2.5,
		WalkSpeed = 2,
		DamageTakenMultiplier = 1.3, -- golpes recibidos aturdido
		BreaksGuard = true, -- la barra de guardia queda en 0
		RecoverEnergyFraction = 0.25, -- energía con la que despiertas
		ImmuneSeconds = 4, -- no puede volver a aturdirte enseguida (después de despertar)
	},
	PunchCost = { Jab = 4, Recto = 5, Gancho = 6, Uppercut = 10, Pesado = heavy.Cost, ContraIzq = 6, ContraDer = 6 },
	DodgeCost = 12,
	TickSeconds = 0.1,

	-- Finta: pulsar la guardia (F) mientras un golpe se prepara lo cancela (no pega ni gasta su energía).
	Feint = {
		Cost = 3, -- energía (un jab cuesta 4)
		LatestFraction = 0.7, -- hasta qué parte del camino al impacto se puede cancelar
		-- Golpes rápidos: margen extra (casi hasta el impacto), para no tener que apretar F a la vez que el clic.
		LatestFractionByPunch = { Jab = 0.97, Recto = 0.9 },
		-- La F también cuenta si la pulsas justo antes de que el servidor confirme el golpe (golpe pedido).
		RecoverSeconds = 0.15, -- tiempo antes de poder volver a golpear
		BlendSeconds = 0.12, -- regreso visual a la guardia
		MaxPerWindow = 3, WindowSeconds = 4, -- más fintas en ese tiempo cuestan el doble
	},
	-- Guardia (tecla F mantenida; en celular, BLOQUEO). La controla el servidor.
	BlockKey = Enum.KeyCode.F,
	Guard = {
		Max = 100,
		Damage = { Jab = 12, Recto = 16, Gancho = 20, Uppercut = 35, Pesado = heavy.GuardDamage, ContraIzq = 20, ContraDer = 20 }, -- cuánto baja la barra cada golpe bloqueado
		RegenPerSecond = 25, -- se rellena sola cuando no te cubres
		RegenDelaySeconds = 1, -- espera tras el último golpe bloqueado
		ChipFraction = 0.2, -- un golpe bloqueado hace el 20 % de su daño (chip)
		BreakStaggerSeconds = 1.5, -- guardia rota: tambaleo
		BreakLockoutSeconds = 3, -- sin poder volver a cubrirse
		StaggerWalkSpeed = 3,
	},
	-- Daño de cada golpe limpio (vida 100). Lo usarán el ring (Fase 4) y el chip de la guardia.
	PunchDamage = { Jab = 5, Recto = 6.5, Gancho = 8, Uppercut = 14, Pesado = heavy.Damage, ContraIzq = 8, ContraDer = 8 }, -- el contragolpe de lado pega como un gancho
	MinGymHealth = 1, -- fuera del ring nadie queda KO
	DodgeWindowSeconds = 0.3, -- tras esquivar, los golpes no te tocan
	-- Ventana de contragolpe: tras un esquive a tiempo (te iban a pegar y no te tocó), tu primer golpe que
	-- conecte en este tiempo pega más fuerte. Vale en el ring, contra el saco doble y en el futuro PvP.
	Counter = {
		WindowSeconds = 0.8,
		DamageMultiplier = 1.6,
		GuardDamageMultiplier = 1.5, -- contra guardia también rompe más
		GloveGlowColor = Color3.fromRGB(255, 200, 90), -- tus guantes brillan mientras está abierta
	},

	-- Esquive (Espacio)
	DodgeCooldownSeconds = 0.9,
	-- Distancia (studs) y duración (s) de cada esquive. La animación dura exactamente lo mismo (Config/Boxer.lua
	-- la toma de aquí), para que los pies no patinen. Arranque rápido y frenado suave: la velocidad empieza alta
	-- y baja hasta 0 al final (velocidad = inicial × (1 − t/duración)^Ease). Igual para el jugador y el NPC.
	Dodge = {
		Side = { Distance = 2.8, Seconds = 0.32 }, -- A / D: paso lateral (antes ~4 studs en 0.18 s)
		Back = { Distance = 2.5, Seconds = 0.3 }, -- S o quieto: hacia atrás (pull back)
		Duck = { Distance = 1.2, Seconds = 0.3 }, -- W: agachada hacia adelante
		Ease = 2,
	},
	-- Contragolpe de lado (2026-12-10): tras un esquive lateral, el clic izquierdo lanza un gancho rápido desde ese
	-- lado (fuera del combo). Si el esquive evitó un golpe real, la ventana de contragolpe (Counter) ya está abierta
	-- y este golpe hace daño de contragolpe. Duración e impacto en Config/Boxer.lua (ContraIzq / ContraDer).
	SideCounter = {
		WindowSeconds = 0.4, -- después de terminar el esquive lateral
		EarliestFraction = 0.6, -- si haces clic antes, el golpe sale en este punto del esquive
		Names = { EsquiveIzq = "ContraIzq", EsquiveDer = "ContraDer" },
		Punches = { ContraIzq = true, ContraDer = true },
		-- El esquive lateral te deja fuera de alcance: el contragolpe da un paso hacia el rival antes del impacto.
		LungeStuds = 1.3, -- paso hacia el rival (studs)
		ExtraReach = 0.5, -- alcance extra solo para este golpe (el guante sale en ángulo desde el lado)
		FacingDot = -0.1, -- el gancho sale desde el lado: no hace falta estar de frente (el cuerpo gira hacia el rival)
	},
	-- Esquive que evita un golpe real: el golpe del rival iba a llegar en menos de esto y estabas a su alcance.
	-- Abre la ventana de contragolpe y en tu pantalla hay cámara lenta y gris (Config/Feel.lua → Evade).
	-- Si además fue en los últimos PerfectWindowSeconds, es «esquive perfecto» (el rival queda descubierto).
	Evade = { WindowSeconds = 0.3 },
	DodgeBlockResumeSeconds = 0.3, -- si mantienes el clic derecho, la guardia vuelve sola al terminar el esquive

	-- Velocidad al caminar según estado
	-- Velocidad al caminar (Roblox usa 16). En la zona de box y el ring se camina como boxeador, no corriendo.
	-- Vale igual para el NPC (siempre está en modo pelea).
	WalkSpeed = {
		Box = 10, BoxTired = 7, -- zona de box y ring (modo pelea)
		Corridor = 19, CorridorTired = 13, -- pasillo central (Config/Gym → Corridor): llegar rápido a los rings
		Gym = 17, GymTired = 13, -- todo fuera de una pelea; el pasillo conserva 19
		Blocking = 6, -- cubriéndote (F)
	},

	-- Alcance contra un peleador (ring, NPC y PvP): distancia máxima entre los centros de los dos a la que conecta
	-- un golpe. Medido en Play (2026-12-10): el guante del jab llega a 3.0 studs delante del centro y el cuerpo del
	-- rival mide ~0.55 de fondo, así que a 3.7 el guante casi toca. Antes conectaba hasta 5.3 (3.4 + 1.1 + 0.9).
	FighterReach = 3.7,
	NpcAttackMargin = 0.3, -- el NPC lanza su combo a FighterReach − esto (para llegar de verdad)
	-- Alcance contra un objetivo (saco): distancia del centro del personaje a la superficie
	Reach = 3.4,
	ServerReachTolerance = 1.5,
	FacingDot = 0.35,

	-- Sensación del impacto (solo visual, cliente)
	Feel = {
		Jab = { Shake = 0.5, Hitstop = 0.045, Impulse = 7, Particles = 8, Flash = 1.6, Pitch = 1.1 },
		Pesado = { Shake = 1.9, Hitstop = 0.11, Impulse = 16, Particles = 24, Flash = 3.3, Pitch = 0.75 },
		Recto = { Shake = 0.7, Hitstop = 0.05, Impulse = 9, Particles = 10, Flash = 1.9, Pitch = 1.0 },
		Gancho = { Shake = 0.9, Hitstop = 0.06, Impulse = 10, Particles = 12, Flash = 2.1, Pitch = 0.95 },
		Uppercut = { Shake = 1.5, Hitstop = 0.09, Impulse = 13, Particles = 18, Flash = 2.8, Pitch = 0.85 },
		ContraIzq = { Shake = 0.9, Hitstop = 0.06, Impulse = 10, Particles = 12, Flash = 2.1, Pitch = 1.05 },
		ContraDer = { Shake = 0.9, Hitstop = 0.06, Impulse = 10, Particles = 12, Flash = 2.1, Pitch = 1.05 },
		ShakeSeconds = 0.16,
		FlashSeconds = 0.12,
		FlashColor = Color3.fromRGB(255, 236, 170),
		BlockColor = Color3.fromRGB(150, 200, 255),
		BreakColor = Color3.fromRGB(255, 110, 80),
		BlockShake = 0.35,
		BreakShake = 1.8,
	},
	-- Sensación de impacto al conectar con un peleador (y en el saco). Cuatro tipos: Ligero (jab, recto, gancho),
	-- Pesado (uppercut y golpe pesado), Contra (contragolpe tras esquivar) y Bloqueado. Vale igual si pega el NPC.
	Impact = {
		Hitstop = { Ligero = 0.065, Pesado = 0.12, Contra = 0.15, Bloqueado = 0.035 }, -- s que se congela la animación de los dos (UBG 2026-12-09: antes 0.04/0.08/0.11/0.02)
		Shake = { Base = 0.3, PerDamage = 0.11, Max = 2.2, Seconds = 0.14 }, -- (UBG: más seco; antes 0.25/0.1/1.6/0.14) -- temblor en grados = Base + PerDamage × daño, con tope
		ShakeAttacker = 0.5, -- el que pega siente esta parte del temblor (el que recibe, todo)
		ShakeMobile = 0.5, -- en celular el temblor es más suave (se multiplica)
		-- Studs que retrocede el que recibe. Estilo anime (2026-12-10): los fuertes empujan de más (antes 0.8 y 1.0).
		Push = { Ligero = 0.35, Pesado = 1.5, Contra = 1.9, Bloqueado = 0.25 },
		PushSeconds = 0.14, -- (antes 0.1; más largo para que se vea el vuelo) con arranque rápido y frenado suave
		Sparks = { Ligero = 8, Pesado = 18, Contra = 26, Bloqueado = 5 }, -- chispas en el punto de impacto
		Flash = { Ligero = 1.6, Pesado = 3.2, Contra = 3.8, Bloqueado = 1.0 }, -- tamaño del destello (UBG: destello grande en el pesado; antes 1.5/2.6/3.2)
		Colors = { Ligero = Color3.fromRGB(255, 240, 190), Pesado = Color3.fromRGB(255, 150, 60),
			Contra = Color3.fromRGB(255, 205, 70), Bloqueado = Color3.fromRGB(150, 200, 255) },
		Ring = { Contra = 5 }, -- anillo que se expande (tamaño máximo en studs) solo en el contragolpe
		-- Sonido de cada tipo (elegidos por Carlos el 2026-12-07; IDs en Sounds, abajo); tono por tipo y variación al azar.
		-- Golpe limpio (2026-12-13, Carlos: «más rudo y pesado»): el impacto de siempre más una capa grave propia
		-- (GolpeGrave: cuerpo seco y eco corto, sin agudos), en el mismo instante: suenan como un solo golpe.
		-- El bloqueo no cambia.
		-- Golpe conectado (2026-12-13, Carlos: «más agresivo, seco, con golpe grave, tipo juegos de pelea»): un solo
		-- impacto fuerte para los tres tipos (GolpeConectado; el más grave y con más energía de 26 probados, ver
		-- RECURSOS_USADOS.md) con tono y volumen por tipo, más la capa grave. Bloqueo y sincronía sin cambios.
		Sounds = { Ligero = { "GolpeConectado", "GolpeGrave" }, Pesado = { "GolpeConectado", "GolpeGrave" },
			Contra = { "GolpeConectado", "GolpeGrave" }, Bloqueado = { "ImpactoBloqueado" } },
		Pitch = { Ligero = 1.06, Pesado = 0.92, Contra = 0.85, Bloqueado = 1 }, -- tono del impacto (más bajo = más grave)
		Volume = { Ligero = 0.8, Pesado = 1.1, Contra = 1.2 }, -- volumen del impacto principal (× el de Sounds)
		-- Capa grave por tipo: volumen (× el de Sounds.GolpeGrave) y tono. El pesado y el contragolpe, más fuertes y graves.
		LowLayer = { Ligero = { Volume = 0.7, Pitch = 1.08 }, Pesado = { Volume = 1.15, Pitch = 0.9 },
			Contra = { Volume = 1.35, Pitch = 0.82 } },
		-- Ecualizador de los impactos limpios: más graves, sin agudos (nada de chillidos). En dB.
		CleanEQ = { LowGain = 5, MidGain = 0, HighGain = -9 },
		PitchVariation = 0.02,
		HeavyPunches = { Uppercut = true, Pesado = true }, -- qué golpes cuentan como Pesado
	},
	-- Sonidos de la Creator Store (gratis). Se pueden cambiar por IDs propios.
	AudioSync = { WhooshLeadSeconds = 0.10, WhooshMaxLateSeconds = 0.045, ContactPoseOnConfirm = true, PitchVariation = 0.02 },
	Sounds = {
		Hit = "rbxassetid://76331731390583", -- boxing gloves hitting a punching bag
		Heavy = "rbxassetid://82235785832022", -- Heavy punch impact
		Whoosh = "rbxassetid://9120708843", -- Pro Sound Effects: short dull whoosh
		-- Impacto contra un peleador (NPC o jugador), uno por tipo: { ID, volumen }.
		ImpactoLigero = { "rbxassetid://100895476775645", 0.7 }, -- Light Punch 1
		ImpactoPesado = { "rbxassetid://106378230738539", 0.87 }, -- heavy Punch (antes 1.2)
		ImpactoContra = { "rbxassetid://82262046887455", 0.93 }, -- mixkit-impact-of-a-strong-punch (antes 1.25)
		-- Golpe conectado (2026-12-13): «Heavy_punch_impact_#3» (MegaBloxxy, Creator Store, gratis).
		-- Alternativas anotadas en docs/RECURSOS_USADOS.md: JunHit3 105305174628865 y s3 114583651368122.
		GolpeConectado = { "rbxassetid://82235785832022", 0.83 },
		-- Capa grave propia (tools/sonido/golpe_grave.py, subida el 2026-12-13).
		GolpeGrave = { "rbxassetid://115960182632216", 0.74 },
		ImpactoBloqueado = { "rbxassetid://76331731390583", 0.67 }, -- Punch Block
		Fallback = "rbxasset://sounds/action_jump_land.mp3",
		-- 2026-12-21: todos ÷1,5 (antes 1,05–1,4 y productos hasta 1,5) para que ningún golpe pase de volumen 1;
		-- la mezcla entre ellos es la misma. El volumen general lo da EFECTOS en Ajustes.
		HitVolume = 0.6,
		HeavyVolume = 0.37,
		WhooshVolume = 0.16,
	},
}
