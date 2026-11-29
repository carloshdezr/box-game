-- Balance de golpes, esquive, bloqueo y energía (Fase 3). Valores provisionales.
return {
	-- Clic izquierdo: el jugador no elige el golpe, sigue esta cadena.
	Combo = { "Jab", "Recto", "Gancho", "Uppercut" }, -- izq., der., izq., der. (Mixamo, 2026-11-29)
	ComboResetSeconds = 0.8, -- si pasa más tiempo entre golpes, vuelve al jab
	UppercutExposedSeconds = 0.18, -- el cierre deja un momento sin poder pegar
	InputBufferFraction = 0.45, -- un clic en el último tramo del golpe se guarda para el siguiente
	ServerToleranceSeconds = 0.08, -- margen de red al validar el siguiente golpe

	-- Velocidad: duración = base * max(MinSpeedFactor, 1 / (1 + Velocidad / SpeedDivisor))
	SpeedDivisor = 250,
	MinSpeedFactor = 0.6,

	-- Energía
	EnergyBase = 100,
	EnergyPerStamina = 0.5, -- Stamina 100 -> 150 de energía máxima
	RegenPerSecond = 22,
	RegenPerStamina = 0.05,
	RegenDelaySeconds = 0.8, -- se recupera solo si dejas de gastar
	TiredFraction = 0.2, -- por debajo de esto estás cansado
	TiredPunchSlowdown = 1.4, -- cansado, los golpes tardan 40 % más
	TiredRewardMultiplier = 0.35,
	ExhaustedSeconds = 2, -- energía en cero: manos en las rodillas
	ExhaustedRecoverFraction = 0.3,
	PunchCost = { Jab = 4, Recto = 5, Gancho = 6, Uppercut = 10 },
	DodgeCost = 12,
	TickSeconds = 0.1,

	-- Guardia (clic derecho mantenido). La controla el servidor.
	Guard = {
		Max = 100,
		Damage = { Jab = 12, Recto = 16, Gancho = 20, Uppercut = 35 }, -- cuánto baja la barra cada golpe bloqueado
		RegenPerSecond = 25, -- se rellena sola cuando no te cubres
		RegenDelaySeconds = 1, -- espera tras el último golpe bloqueado
		EnergyRegenMultiplier = 0.4, -- cubrirse recupera energía al 40 % de lo que recupera estar quieto
		ChipFraction = 0.2, -- un golpe bloqueado hace el 20 % de su daño (chip)
		BreakStaggerSeconds = 1.5, -- guardia rota: tambaleo
		BreakLockoutSeconds = 3, -- sin poder volver a cubrirse
		StaggerWalkSpeed = 3,
	},
	-- Daño de cada golpe limpio (vida 100). Lo usarán el ring (Fase 4) y el chip de la guardia.
	PunchDamage = { Jab = 5, Recto = 6.5, Gancho = 8, Uppercut = 14 },
	MinGymHealth = 1, -- fuera del ring nadie queda KO
	DodgeWindowSeconds = 0.3, -- tras esquivar, los golpes no te tocan

	-- Esquive (Espacio)
	DodgeCooldownSeconds = 0.9,
	DodgeSeconds = 0.18,
	DodgeSpeed = 22, -- unos 5 studs en total
	DodgeBlockResumeSeconds = 0.3, -- si mantienes el clic derecho, la guardia vuelve sola al terminar el esquive

	-- Velocidad al caminar según estado
	WalkSpeed = { Normal = 16, Tired = 11, Blocking = 8, Exhausted = 5 },

	-- Alcance contra un objetivo (saco): distancia del centro del personaje a la superficie
	Reach = 3.4,
	ServerReachTolerance = 1.5,
	FacingDot = 0.35,

	-- Sensación del impacto (solo visual, cliente)
	Feel = {
		Jab = { Shake = 0.5, Hitstop = 0.045, Impulse = 7, Particles = 8, Flash = 1.6, Pitch = 1.1 },
		Recto = { Shake = 0.7, Hitstop = 0.05, Impulse = 9, Particles = 10, Flash = 1.9, Pitch = 1.0 },
		Gancho = { Shake = 0.9, Hitstop = 0.06, Impulse = 10, Particles = 12, Flash = 2.1, Pitch = 0.95 },
		Uppercut = { Shake = 1.5, Hitstop = 0.09, Impulse = 13, Particles = 18, Flash = 2.8, Pitch = 0.85 },
		ShakeSeconds = 0.16,
		FlashSeconds = 0.12,
		FlashColor = Color3.fromRGB(255, 236, 170),
		BlockColor = Color3.fromRGB(150, 200, 255),
		BreakColor = Color3.fromRGB(255, 110, 80),
		BlockShake = 0.35,
		BreakShake = 1.8,
	},
	-- Sonidos de la Creator Store (gratis). Se pueden cambiar por IDs propios.
	Sounds = {
		Hit = "rbxassetid://76331731390583", -- boxing gloves hitting a punching bag
		Heavy = "rbxassetid://82235785832022", -- Heavy punch impact
		Whoosh = "rbxassetid://123796710194563", -- Whoosh Swinging Sound
		Fallback = "rbxasset://sounds/action_jump_land.mp3",
		HitVolume = 0.9,
		HeavyVolume = 0.55,
		WhooshVolume = 0.25,
	},
}
