-- Edificio del gym y sus zonas (cambio del dueño del 2026-11-28). Medidas en studs, relativas a Origin;
-- el norte es -Z (fondo) y la entrada está al sur (+Z). Todas las estaciones miran al norte.
return {
	Origin = Vector3.new(0, 20, 0),
	HalfWidth = 130, -- x de -130 a 130
	North = -100, -- pared del fondo
	South = 100, -- pared de la entrada
	WallHeight = 22,
	DoorWidth = 24,
	SpawnOffset = Vector3.new(0, 4, 88),
	-- Zonas: rectángulos en x/z. Fuera de ellas (pasillos, recepción) rigen las reglas del gym.
	Zones = {
		Box = { MinX = -130, MaxX = -40, MinZ = -100, MaxZ = 56 },
		Cardio = { MinX = -30, MaxX = 30, MinZ = -100, MaxZ = 56 },
		Fuerza = { MinX = 40, MaxX = 130, MinZ = -100, MaxZ = 56 },
		Recepcion = { MinX = -130, MaxX = 130, MinZ = 66, MaxZ = 100 },
	},
	ZoneOrder = { "Box", "Cardio", "Fuerza", "Recepcion" },
	-- La zona de box es un cuarto: paredes altas y solo se entra por estos arcos (letrero "ZONA DE BOX").
	BoxWallHeight = 12,
	BoxArches = {
		{ Wall = "Sur", At = -85, Width = 10 }, -- desde el pasillo de la recepción
		{ Wall = "Este", At = 1, Width = 10 }, -- desde el pasillo entre box y cardio
	},
	ArchHeight = 9,
	-- Zona de transición: entras al pasar el arco (EnterMargin studs adentro) y sales solo al
	-- alejarte (ExitMargin studs afuera), para que caminar por la orilla no cambie de modo.
	EnterMargin = 1.5,
	ExitMargin = 3,
	-- Solo aquí hay modo pelea: combo, esquive con Espacio, bloqueo y cámara fija.
	CombatZone = "Box",
	EnterMessage = "Zona de box",
	EnterMessageSeconds = 1.6,
	MessageFadeSeconds = 0.35,
	-- Transiciones al entrar/salir (cámara, guantes y ambiente).
	CameraBlendSeconds = 0.5,
	-- Ambiente: luz más cálida y sonido de box dentro; murmullo del gym más bajo dentro.
	Ambience = {
		FadeSeconds = 1.2,
		WarmTint = Color3.fromRGB(255, 232, 205),
		WarmBrightness = 0.03,
		WarmContrast = 0.06,
		GymLoop = "rbxassetid://9112820679", -- murmullo lejano de un interior grande (ProSoundEffects)
		GymVolume = 0.22, -- fuera de la zona de box
		GymVolumeInBox = 0.07,
		-- Golpes al saco y cuerdas sueltos (no hay un bucle de box en la Creator Store).
		BagHits = { "rbxassetid://9117969420", "rbxassetid://9117969314", "rbxassetid://9117968656",
			"rbxassetid://9117967965", "rbxassetid://76331731390583" },
		BagVolume = 0.35,
		RopeVolume = 0.12,
		BoxLevelOutside = 0.12, -- el box se oye bajito desde fuera
		ComboPause = { 0.6, 2.2 }, -- segundos entre series de golpes
		RopeEvery = { 6, 14 }, -- segundos entre series de cuerda
	},
	-- Fuera de la zona de box se camina y se salta como en Roblox normal.
	JumpHeight = 7.2,
	CheckSeconds = 0.1,
	Signs = {
		Box = "ZONA DE BOX",
		Cardio = "CARDIO",
		Fuerza = "FUERZA",
		Recepcion = "RECEPCIÓN",
	},
	-- Ring de la Fase 4 (espacio reservado y marcado).
	Ring = { X = -85, Z = -72, Size = 28 },
	-- Estaciones del gym completo que todavía no existen: se ven con candado y el rango que piden.
	Locked = {
		{ Name = "Saco doble", Rank = "Semi-pro", Zone = "Box", Row = 14, Cols = { -112, -98 } },
		{ Name = "Cuerda de esquive", Rank = "Semi-pro", Zone = "Box", Row = 14, Cols = { -72, -58 } },
		{ Name = "Bicicleta", Rank = "Amateur", Zone = "Cardio", Row = -22, Cols = { -16, 0, 16 } },
		{ Name = "Peso muerto", Rank = "Semi-pro", Zone = "Fuerza", Row = -78, Cols = { 106, 122 } },
		{ Name = "Llanta con mazo", Rank = "Semi-pro", Zone = "Fuerza", Row = -50, Cols = { 106, 122 } },
		{ Name = "Sentadilla", Rank = "Amateur", Zone = "Fuerza", Row = -22, Cols = { 54, 70 } },
		{ Name = "Dominadas", Rank = "Amateur", Zone = "Fuerza", Row = -22, Cols = { 106, 122 } },
		{ Name = "Abdominales", Rank = "Semi-pro", Zone = "Fuerza", Row = 6, Cols = { 54, 70 } },
	},
}
