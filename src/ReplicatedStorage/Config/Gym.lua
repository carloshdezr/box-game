-- Club de boxeo (2026-12-09, quinta vuelta): al frente el LOBBY (entrada, spawn, tienda de cajas y Top 10);
-- de ahí sale un PASILLO central que cruza el GYM por en medio (estaciones a los dos lados, agrupadas por
-- stat) y sigue recto entre dos columnas de 4 rings que miran al pasillo. El tramo de rings es más angosto
-- que el gym (HallHalfWidth): sus paredes van pegadas a las gradas para que no sobre espacio.
-- Medidas en studs, relativas a Origin; el norte es -Z (fondo) y la entrada está al sur (+Z).
local CorridorHalf = 10 -- pasillo de 20 de ancho (x de -10 a 10)
local RingX = 40 -- centro de cada columna (orilla interior a 26: 16 studs con dos filas de bancas)
local RingFirstZ, RingPitch = 11, 38 -- 28 de ring + 10 para una grada chica entre ring y ring
local RingCount = 8
local rings = {}
for i = 1, RingCount do
	-- Numerados por pares desde el gym: impares a la izquierda (oeste), pares a la derecha (este).
	-- Turn: grados de giro; con 90 los escalones, el letrero y la salida miran al este (al pasillo).
	local left = i % 2 == 1
	local row = math.floor((i - 1) / 2)
	table.insert(rings, { Name = i == 1 and "Ring" or ("Ring" .. i), X = left and -RingX or RingX,
		Z = RingFirstZ - row * RingPitch, Size = 28, Turn = left and 90 or -90 })
end
local LastZ = RingFirstZ - (RingCount / 2 - 1) * RingPitch
local North = LastZ - 14 - 10 -- 10 studs detrás del último par de rings
return {
	Origin = Vector3.new(0, 20, 0),
	HalfWidth = 76, -- ancho del lobby y el gym: 240 studs
	HallHalfWidth = 76, -- ancho del tramo de rings: 152 studs (paredes justo detrás de las gradas)
	North = North, -- pared del fondo (-168)
	South = 84, -- pared de la entrada (lobby de z 35 a 84)
	WallHeight = 25, -- techo
	DoorWidth = 24,
	SpawnOffset = Vector3.new(0, 4, 61), -- en la plaza del lobby (Config/Plaza.lua), de frente al arco de los rings
	SpawnYaw = 3, -- grados a la izquierda: así en PC el panel de stats no tapa los tableros de clasificación
	-- Zonas: rectángulos en x/z. Fuera de ellas (pasillos, recepción) rigen las reglas del gym.
 Zones = {
  Box={MinX=-76,MaxX=76,MinZ=North,MaxZ=35}, -- gym + rings
  Recepcion={MinX=-120,MaxX=120,MinZ=35,MaxZ=84}, -- lobby
 },
 ZoneOrder={"Box","Recepcion"},
	-- La zona de box es un cuarto: paredes altas y solo se entra por estos arcos (letrero "ZONA DE BOX").
	-- La pared es de ladrillo hasta BoxWallBrick y vidrio arriba, para ver los rings desde la entrada.
	BoxWallHeight = 12,
	BoxWallBrick = 4.5,
	BoxGlassClearTo = 18, -- vidrio claro solo frente a la plaza (|x| < 18); más allá, esmerilado (detrás hay bodega)
 BoxArches = { {Wall="Sur",At=0,Width=20} }, -- el pasillo central entra por aquí
	ArchHeight = 10,
	-- Zona de transición: entras al pasar el arco (EnterMargin studs adentro) y sales solo al
	-- alejarte (ExitMargin studs afuera), para que caminar por la orilla no cambie de modo.
	EnterMargin = 1.5,
	ExitMargin = 3,
	-- Solo aquí hay modo pelea: combo, esquive con Espacio, bloqueo y cámara fija.
	CombatZone = "Box",
	EnterMessage = "Zona de box",
	EnterMessageGym = "Gym de práctica", -- el mismo letrero al llegar al gym
	EnterMessageVIP = "Ring VIP", -- y al acercarte al ring privado de la sala VIP
	EnterMessageSeconds = 1.5, -- letreros de entrada a zonas (Zona de box y zonas del gym): ~1.5 s y se desvanecen
	MessageFadeSeconds = 0.35,
	-- Transiciones al entrar/salir (cámara, guantes y ambiente).
	CameraBlendSeconds = 0.5,
	-- Ambiente: luz más cálida y sonido de box dentro; murmullo del gym más bajo dentro.
	Ambience = {
		FadeSeconds = 1.2,
		WarmTint = Color3.fromRGB(248, 250, 255), -- (v4 2026-12-14: neutro frío; antes 255,246,236 cálido)
		WarmBrightness = 0,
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
	-- Rings: 8, del tamaño de siempre (28), en dos columnas a los lados del pasillo, mirando al pasillo.
	Rings = rings,
	RingX = RingX,
	RingPitch = RingPitch,
	-- Pasillo central: del arco del lobby a la pared del fondo. Al caminar en él se va más rápido
	-- (Config/Combat → WalkSpeed.Corridor) para que el último ring no quede lejos.
	Corridor = { HalfWidth = CorridorHalf, MinZ = North, MaxZ = 35 },
	CorridorZ = (RingFirstZ + LastZ) / 2, -- centro del tramo de rings (letreros y adornos)
	-- Ventanas grandes del edificio principal (2026-12-13, como las del gym): huecos reales en el muro con
	-- vidrio, para que entren el sol y sus sombras. Alto en studs sobre el piso; centros por pared.
	Windows = {
		Bottom = 12.5, Top = 22.5, Width = 16,
		Side = { -115, -93, -71, -49, -27, -5, 17, 48, 70 }, -- z de cada ventana en las dos paredes laterales
		Entrance = { -52, -30, 30, 52 }, -- x de cada ventana en la pared de la entrada (sur)
		SkylightHalf = 8, -- tragaluz sobre el pasillo central: de x -8 a 8, todo el largo
	},
	RingHallZ = RingFirstZ + 14 + 10, -- donde empieza el tramo de rings (z = -6; ahí se angosta el edificio)
	-- Tienda de cajas en el lobby (mostrador con ProximityPrompt «TiendaCajas»).
	Shop = { X = -60, Z = 56 },
	StandRows = 5, -- filas de grada detrás de cada ring (lado de la pared)
	StandWidth = 26, -- largo de cada grada
	-- Zonas de entrenamiento por stat: piso de color y letrero colgado. X = centro, Width = ancho.
	-- Mitad oeste: Fuerza y Velocidad; mitad este: Stamina y Defensa (el pasillo queda libre en medio).
	-- Cada zona tiene su mural en el barandal del fondo (silueta del ejercicio hecha con piezas, letras 3D
	-- con el nombre y un subtítulo) y su nombre aparece arriba en la pantalla al entrar (ZoneBanner.client).
	StatZones = {
		{ Stat = "Fuerza", Title = "COSTALES", X = -79.5, Width = 45, Subtitle = "GOLPEA · COMBINA · REMATA", Pose = "Costal" },
		{ Stat = "Velocidad", Title = "PERAS", X = -34.5, Width = 45, Subtitle = "RÁPIDO · PRECISO · SIN PARAR", Pose = "Pera" },
		{ Stat = "Stamina", Title = "CALENTAMIENTO", X = 34.5, Width = 45, Subtitle = "CALIENTA · ESTIRA · RESPIRA", Pose = "Cuerda" },
		{ Stat = "Defensa", Title = "ESQUIVES", X = 85.75, Width = 59.5, Subtitle = "ESQUIVA · BLOQUEA · RESISTE", Pose = "Esquive" },
	},
	ZoneDepth = { MinZ = -3, MaxZ = 27 }, -- franja de las zonas (para el nombre en pantalla)
	RailZ = -3, -- barandal entre el gym y los rings (con un hueco para el pasillo)
	StationRow = 14, -- las estaciones van en una fila a cada lado del pasillo (z del centro del tapete)
}
