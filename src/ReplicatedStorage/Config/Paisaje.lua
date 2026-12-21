-- Paisaje de afuera (2026-12-21): calle, banquetas, árboles, edificios bajos y silueta de ciudad alrededor del
-- edificio de box y del gym. Lo arma ServerScriptService/Services/Paisaje. Solo piezas simples, sin luces (el mapa ya
-- está en el tope de 120) y sin sombras en lo chico, para que no baje el rendimiento.
-- Coordenadas absolutas x/z. Min/Max = huella del edificio (de pared a pared).
local rgb = Color3.fromRGB
local V2 = Vector2.new
return {
	Enabled = true,
	GroundTop = 20, -- tapa el baseplate de Studio (y 0): el piso de los edificios está en 20.5
	StreetTop = 20.12,
	SidewalkTop = 20.45,
	GroundSize = 1400, -- piso grande de cada sitio (máximo de Roblox 2048; sin encimarse entre sitios)
	Sidewalk = 8, -- banqueta pegada al edificio
	Street = 24, -- calle (dos carriles)
	FarSidewalk = 9, -- banqueta de enfrente
	LotGap = 3, -- de la banqueta de enfrente a los edificios

	Sites = {
		{ Name = "Box", Min = V2(-76, -127.5), Max = V2(76, 85), Seed = 7, Crosswalk = { Side = "S", At = 0 } },
		{ Name = "Gym", Min = V2(1530, -63.75), Max = V2(1670, 63.75), Seed = 11 },
	},

	Colors = {
		Ground = rgb(92, 98, 84), -- terreno lejano (gris verdoso apagado)
		Street = rgb(56, 58, 62),
		Sidewalk = rgb(160, 158, 152),
		Curb = rgb(186, 184, 178),
		Line = rgb(214, 178, 74), -- doble línea amarilla
		Zebra = rgb(222, 222, 216),
		Trunk = rgb(86, 64, 48),
		Leaves = { rgb(76, 104, 60), rgb(88, 116, 66), rgb(66, 94, 56) },
		Pole = rgb(52, 56, 60),
		Facades = { rgb(178, 160, 140), rgb(150, 112, 92), rgb(196, 190, 178), rgb(128, 134, 140), rgb(170, 132, 104), rgb(208, 200, 186) },
		Window = rgb(52, 68, 84),
		Awnings = { rgb(140, 46, 42), rgb(40, 84, 120), rgb(58, 104, 70), rgb(176, 128, 48) },
		Skyline = rgb(168, 178, 192), -- se pierde en la bruma: silueta (gris azulado apagado)
	},

	Buildings = { MinWidth = 18, MaxWidth = 34, Gap = 4, MinHeight = 16, MaxHeight = 46, MinDepth = 20, MaxDepth = 28, FloorHeight = 8.5 },
	TreeEvery = 30, -- studs entre árboles de la banqueta de enfrente; cada tercer lugar es un poste (sin luz real: es de día)
	Skyline = { Count = 44, RadiusMin = 400, RadiusMax = 540, MinWidth = 30, MaxWidth = 70, MinHeight = 60, MaxHeight = 170 },
}
