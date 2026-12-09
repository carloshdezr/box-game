-- Club de boxeo (2026-12-09, tercera vuelta): al frente el LOBBY (entrada, spawn, tienda de cajas y Top 10),
-- detrás el GYM (franja con las estaciones agrupadas por stat) y detrás un PASILLO largo con 8 rings de cada
-- lado, con bancas en el pasillo para ver las peleas. Medidas en studs, relativas a Origin;
-- el norte es -Z (fondo) y la entrada está al sur (+Z). Todas las estaciones miran al norte.
local ringXs = { -100.75, -74.25, -47.75, -21.25, 21.25, 47.75, 74.25, 100.75 } -- hueco al centro: paso gym → pasillo
local RingRowSouth, RingRowNorth = -8, -64 -- filas de rings a los lados del pasillo
local rings = {}
for i, x in ipairs(ringXs) do -- fila sur (junto al gym): giradas, sus escalones dan al pasillo
	table.insert(rings, { Name = i == 1 and "Ring" or ("Ring" .. i), X = x, Z = RingRowSouth, Size = 28, Flip = true })
end
for i, x in ipairs(ringXs) do -- fila norte: escalones hacia el pasillo (sur)
	table.insert(rings, { Name = "Ring" .. (i + 8), X = x, Z = RingRowNorth, Size = 28 })
end
return {
	Origin = Vector3.new(0, 20, 0),
	HalfWidth = 118, -- ancho total 236 studs (ocho rings por fila con paso al centro)
	North = -94, -- pared del fondo, detrás de las gradas de la fila norte
	South = 66, -- pared de la entrada (lobby de z 35 a 66)
	WallHeight = 22,
	DoorWidth = 24,
	SpawnOffset = Vector3.new(0, 4, 56),
	-- Zonas: rectángulos en x/z. Fuera de ellas (pasillos, recepción) rigen las reglas del gym.
 Zones = {
  Box={MinX=-118,MaxX=118,MinZ=-94,MaxZ=35}, -- gym + pasillo de rings
  Recepcion={MinX=-118,MaxX=118,MinZ=35,MaxZ=66}, -- lobby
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
		Recepcion = "LOBBY",
	},
	-- Rings: 16 (8 por lado del pasillo), tamaño de siempre (28). Flip = girado 180° (escalones al norte).
	Rings = rings,
	CorridorZ = (RingRowSouth + RingRowNorth) / 2, -- centro del pasillo de los rings
	RingRowSouth = RingRowSouth,
	RingRowNorth = RingRowNorth,
	-- Tienda de cajas en el lobby (mostrador con ProximityPrompt «TiendaCajas»).
	Shop = { X = -52, Z = 50 },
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
