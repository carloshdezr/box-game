-- Lobby final (2026-12-18, docs/propuestas-codex/plano-final.png). Lo arma ServerScriptService/Services/LobbyPlaza.
-- Plaza compacta como en los simuladores populares: el spawn mira de frente al arco de los rings; a la izquierda tres
-- tableros altos de clasificación, a la derecha el puesto abierto de la tienda, y el gym y la sala VIP como puertas a
-- los lados, más atrás. Nada a más de ~25 studs del spawn. Colores: los del lobby de 8a5d19f (ladrillo, duela, luz
-- cálida); el color fuerte va solo en letreros y luces.
-- Coordenadas x/z absolutas. El norte (-Z) es la zona de rings; el muro norte (z = 35) ya existe.
local rgb = Color3.fromRGB
local V2 = Vector2.new
return {
	Enabled = true,
	Floor = 20.5, -- cara de arriba del piso del lobby
	Height = 25, -- muros de la plaza hasta el techo (y 45.5)
	HalfWidth = 18, -- muros oeste y este en x = ±18
	North = 35, -- muro de la zona de box (con el hueco de los rings)
	South = 73.5, -- muro sur nuevo
	Spawn = V2(0, 61), -- Config/Gym → SpawnOffset apunta aquí

	-- Arco de los rings: enmarca el hueco que ya existe en el muro (20 × 10).
	Rings = { Width = 20, Height = 10, Glow = rgb(255, 86, 70) },
	-- Alfombra sencilla del spawn al arco, sin flechas.
	Carpet = { Width = 6, From = 36, To = 58.5, Color = rgb(128, 56, 48) },

	-- Tableros de clasificación en la pared oeste (LeaderboardService los arma y los llena).
	BoardSize = Vector2.new(4, 14),
	BoardLift = 1.4,
	-- 2026-12-18: los tableros van sobre un muro de madera apenas inclinado (MuroTableros): pegado al ladrillo junto al
	-- arco y separado 3.5 studs del lado del spawn. Así se ven completos desde el spawn y en PC el panel de stats
	-- (arriba a la izquierda) no los tapa. Girarlos hacia el spawn no sirve: se tapan entre ellos.
	BoardWall = { From = V2(-17.1, 37.7), To = V2(-13.9, 52.4), Height = 17.5 },
	Boards = {
		{ Id = "Victorias", Title = "VICTORIAS", Icon = "Trofeo", Color = rgb(34, 140, 70), Neon = rgb(70, 255, 120), Position = Vector3.new(-16.13, 20.5, 40.26), Facing = Vector3.new(0.977, 0, -0.213) },
		{ Id = "Rango", Title = "RANGO", Icon = "Corona", Color = rgb(190, 144, 26), Neon = rgb(255, 214, 60), Position = Vector3.new(-15.11, 20.5, 44.96), Facing = Vector3.new(0.977, 0, -0.213) },
		{ Id = "Racha", Title = "MEJOR RACHA", Icon = "Estrella", Color = rgb(184, 40, 54), Neon = rgb(255, 64, 84), Position = Vector3.new(-14.09, 20.5, 49.67), Facing = Vector3.new(0.977, 0, -0.213) }, -- antes Fuerza (2026-12-21)
	},

	-- Puesto de la tienda (lado este): mostrador mirando a la plaza, cajas a la vista y tendero.
	Shop = {
		CounterX = 11, From = 45, To = 57.4, -- mostrador a lo largo de z
		Keeper = V2(14.2, 55.6), -- al final del mostrador, sin cajas enfrente: se ve desde el spawn
		Trigger = V2(8, 51.2), Radius = 6.5, -- al entrar a este radio se abre la tienda
		Crates = { -- Config/Cosmetics → Crates; el color sale de ahí
			{ Id = "basica", Title = "BÁSICA", Icon = "CajaBasica", Z = 46.5, Emblem = "Estrella", Trim = rgb(206, 212, 222), Body = rgb(30, 33, 42) },
			{ Id = "campeon", Title = "CAMPEÓN", Icon = "CajaCampeon", Z = 49.7, Emblem = "Corona", Trim = rgb(214, 168, 70), Body = rgb(70, 22, 30) },
			{ Id = "leyenda", Title = "LEYENDA", Icon = "CajaLeyenda", Z = 52.9, Emblem = "CoronaRoja", Trim = rgb(176, 32, 40), Body = rgb(56, 12, 16) }, -- rojo oscuro (2026-12-19)
		},
		Glow = rgb(255, 160, 70),
	},

	-- Puertas a los lados, más atrás. Los portales (TravelService, MonetizationService) se mueven aquí.
	Gym = { Position = Vector3.new(-17.55, 20.5, 65.2), Facing = Vector3.new(1, 0, 0), Width = 11.6, Glow = rgb(90, 220, 120) },
	VIP = { Position = Vector3.new(17.55, 20.5, 65.2), Facing = Vector3.new(-1, 0, 0), Width = 9.8, Glow = rgb(255, 210, 110) },

	Colors = {
		Brick = rgb(154, 86, 62), Wood = rgb(92, 62, 44), Iron = rgb(43, 38, 36), Brass = rgb(196, 150, 82),
		Gold = rgb(214, 170, 84), Lamp = rgb(255, 206, 157), Canvas = rgb(206, 186, 156),
	},
	-- Carteles de peleas inventados (nombres originales).
	Posters = {
		{ Title = "SÁBADO DE TÍTULO", A = "RAYO MORA", B = "EL TITÁN", Foot = "RING 1 · 9 PM", Color = rgb(120, 30, 28) },
		{ Title = "NOCHE DE CAMPEONES", A = "LA PANTERA", B = "KID DINAMITA", Foot = "3 ASALTOS · ENTRADA LIBRE", Color = rgb(26, 40, 70) },
		{ Title = "COPA DEL BARRIO", A = "TORNEO", B = "ABIERTO", Foot = "INSCRÍBETE EN EL RING", Color = rgb(70, 44, 28), Plain = true },
		{ Title = "LA REVANCHA", A = "TORO VEGA", B = "EL FANTASMA", Foot = "VIERNES · RING 2", Color = rgb(26, 60, 40) },
	},
}
