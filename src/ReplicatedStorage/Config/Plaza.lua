-- Lobby con el plano M2 (docs/propuestas-codex/plano2.png, 2026-12-19): plaza compacta con el spawn abajo,
-- medallón al centro y 5 entradas en abanico (Gym, Tienda, Rings, Clasificación, Sala VIP), todas visibles
-- desde el spawn. Lo arma ServerScriptService/Services/LobbyPlaza.lua al final del arranque.
-- Coordenadas x/z absolutas (el lobby va de z 35 a 84). El norte (-Z) es la zona de rings.
-- Estilo: docs/GUIA_ESTILO_MAPA.md.
local rgb = Color3.fromRGB
return {
	Enabled = true,
	Floor = 20.5, -- cara de arriba del piso del lobby
	Height = 24.5, -- muros de la plaza hasta el techo
	Medallion = Vector2.new(0, 57),
	HalfWidth = 30, -- muros laterales de la plaza (x = ±30)
	Spawn = Vector2.new(0, 77),
	-- Muro poligonal de la plaza: vértices de oeste a este. Cada tramo entre dos vértices es una «cara».
	-- Las caras con Door llevan un arco; las demás son muro liso.
	Vertices = {
		Vector2.new(-30, 84), Vector2.new(-30, 58), Vector2.new(-22, 45), Vector2.new(-11, 36.2),
		Vector2.new(11, 36.2), Vector2.new(22, 45), Vector2.new(30, 58), Vector2.new(30, 84),
	},
	-- Una entrada por cara (índice del primer vértice). Width/Height = hueco del arco.
	Doors = {
		{ Face = 2, Name = "GYM", Icon = "StatFuerza", Kind = "Gym", Width = 9, Height = 13,
			Frame = rgb(58, 108, 68), Glow = rgb(90, 220, 120) },
		{ Face = 3, Name = "TIENDA", Icon = "CajaBasica", Kind = "Tienda", Width = 9, Height = 13,
			Frame = rgb(172, 100, 50), Glow = rgb(255, 160, 70) },
		-- El hueco de los rings ya existe en el muro de la zona de box (20 × 10): el arco lo enmarca.
		{ Face = 4, Name = "RINGS", Icon = "Pesado", Kind = "Rings", Width = 20, Height = 10,
			Frame = rgb(148, 48, 40), Glow = rgb(255, 80, 70) },
		{ Face = 5, Name = "CLASIFICACIÓN", Icon = "Trofeo", Kind = "Clasificacion", Width = 9, Height = 13,
			Frame = rgb(50, 88, 146), Glow = rgb(90, 160, 255) },
		{ Face = 6, Name = "SALA VIP", Icon = "Corona", Kind = "VIP", Width = 9, Height = 13,
			Frame = rgb(176, 140, 70), Glow = rgb(255, 210, 110) },
	},
	AlcoveDepth = 12, -- fondo del cuarto que se ve tras cada arco (menos el de rings, que da al pasillo)
	Colors = {
		Brick = rgb(154, 86, 62), Wood = rgb(92, 62, 44), Floor = rgb(139, 102, 83), Iron = rgb(43, 38, 36),
		Brass = rgb(196, 150, 82), Rubber = rgb(70, 66, 64), Lamp = rgb(255, 206, 157), Cream = rgb(246, 226, 178),
		Path = rgb(52, 46, 44),
	},
	-- Carteles de peleas (nombres inventados para este juego).
	Posters = {
		{ Title = "SÁBADO DE TÍTULO", A = "RAYO MORA", B = "EL TITÁN", Foot = "RING 1 · 9 PM", Color = rgb(150, 44, 38) },
		{ Title = "NOCHE DE CAMPEONES", A = "LA PANTERA", B = "KID DINAMITA", Foot = "3 ASALTOS · ENTRADA LIBRE", Color = rgb(36, 62, 110) },
		{ Title = "COPA DEL BARRIO", A = "TORNEO", B = "ABIERTO", Foot = "INSCRÍBETE EN EL RING", Color = rgb(150, 104, 36), Plain = true },
		{ Title = "LA REVANCHA", A = "TORO VEGA", B = "EL FANTASMA", Foot = "VIERNES · RING 2", Color = rgb(40, 96, 70) },
	},
}
