-- Club de boxeo (2026-12-09, segunda vuelta: más ancho y menos hondo; ocho rings al fondo y las estaciones
-- en una sola fila agrupadas por stat). Medidas en studs, relativas a Origin;
-- el norte es -Z (fondo) y la entrada está al sur (+Z). Todas las estaciones miran al norte.
return {
	Origin = Vector3.new(0, 20, 0),
	HalfWidth = 110, -- ancho total 220 studs (ocho rings en fila)
	North = -54, -- pared del fondo, detrás de las gradas de los rings
	South = 55, -- pared de la entrada
	WallHeight = 22,
	DoorWidth = 24,
	SpawnOffset = Vector3.new(0, 4, 48),
	-- Zonas: rectángulos en x/z. Fuera de ellas (pasillos, recepción) rigen las reglas del gym.
 Zones = {
  Box={MinX=-110,MaxX=110,MinZ=-54,MaxZ=35}, -- incluye la fila de rings del fondo
  Recepcion={MinX=-110,MaxX=110,MinZ=35,MaxZ=55},
 },
 ZoneOrder={"Box","Recepcion"},
	-- La zona de box es un cuarto: paredes altas y solo se entra por estos arcos (letrero "ZONA DE BOX").
	-- La pared es de ladrillo hasta BoxWallBrick y vidrio arriba, para ver los rings desde la entrada.
	BoxWallHeight = 12,
	BoxWallBrick = 4.5,
 BoxArches = { {Wall="Sur",At=0,Width=14} },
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
		Recepcion = "ENTRADA / DESCANSO",
	},
	-- Rings: fila de ocho al fondo, todos a la vista, cada uno con su pelea y su fila. Tamaño de siempre (28).
	-- Entre los rings y las estaciones queda un área con bancas para ver las peleas; detrás de cada ring, gradas.
	Rings = {
		{ Name = "Ring", X = -92.75, Z = -22, Size = 28 },
		{ Name = "Ring2", X = -66.25, Z = -22, Size = 28 },
		{ Name = "Ring3", X = -39.75, Z = -22, Size = 28 },
		{ Name = "Ring4", X = -13.25, Z = -22, Size = 28 },
		{ Name = "Ring5", X = 13.25, Z = -22, Size = 28 },
		{ Name = "Ring6", X = 39.75, Z = -22, Size = 28 },
		{ Name = "Ring7", X = 66.25, Z = -22, Size = 28 },
		{ Name = "Ring8", X = 92.75, Z = -22, Size = 28 },
	},
	StandRows = 4, -- filas de grada detrás de cada ring
	StandWidth = 24, -- ancho de cada grada (los rings van cada 26.5 studs)
	-- Zonas de entrenamiento por stat: piso de color y letrero colgado. X = centro, Width = ancho.
	StatZones = {
		{ Stat = "Fuerza", X = -82.25, Width = 45 },
		{ Stat = "Velocidad", X = -32.25, Width = 45 },
		{ Stat = "Stamina", X = 17.75, Width = 45 },
		{ Stat = "Defensa", X = 75, Width = 59.5 },
	},
	StationRow = 20, -- todas las estaciones en una fila (z del centro del tapete)
}
