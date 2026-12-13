-- Pase de arte del gym (skill arte-roblox): materiales nativos de Roblox en vez de plástico liso, colores
-- menos saturados, desgaste y equipo con mejor forma. Lo aplica GymArt.lua al terminar de armar el gym.
-- Sin imágenes generadas con IA. Texturas PBR CC0 de ambientCG subidas con OK del dueño (2026-12-13), ver abajo.
return {
	Zones = { "Fuerza", "Velocidad", "Stamina", "Defensa" }, -- zonas de stats con el pase
	Lobby = true, -- lobby, recepción, tienda, paredes, techo y gradas
	Rings = true,
	-- Cuánto se acercan los colores de las piezas al gris de su misma luz (0 = igual, 1 = gris).
	Desaturate = 0.22,
	-- MaterialVariants (2026-12-13, OK de Carlos): texturas CC0 de ambientCG a 512 px (color en gris para que lo
	-- tiña el color de cada pieza, normal OpenGL y rugosidad). Reemplazan al material base en TODO el juego con
	-- MaterialService:SetBaseMaterialOverride, así también lo que se arma después. Originales en
	-- docs/referencias/texturas/ e IDs en docs/RECURSOS_USADOS.md. Con Enabled = false se vuelve al material de Roblox.
	Variants = {
		Enabled = true,
		List = {
			{ Name = "HuleGym", Base = Enum.Material.Rubber, Source = "Rubber004", StudsPerTile = 6,
				Color = 133784709624646, Normal = 114811387511918, Roughness = 122113859504025 },
			{ Name = "ConcretoPulido", Base = Enum.Material.Concrete, Source = "Concrete034", StudsPerTile = 12,
				Color = 122444019289652, Normal = 103025510871480, Roughness = 94990969251606 },
			{ Name = "LadrilloViejo", Base = Enum.Material.Brick, Source = "Bricks090", StudsPerTile = 10,
				Color = 132178801373850, Normal = 131296388334899, Roughness = 111552428349558 },
			{ Name = "DuelaMadera", Base = Enum.Material.WoodPlanks, Source = "WoodFloor041", StudsPerTile = 9,
				Color = 122964684226189, Normal = 126791137102614, Roughness = 86755927077268 },
			{ Name = "LonaRing", Base = Enum.Material.Fabric, Source = "Fabric026", StudsPerTile = 4,
				Color = 103669434787072, Normal = 81663032239803, Roughness = 95545216317780 },
			{ Name = "CueroCostal", Base = Enum.Material.Leather, Source = "Leather037", StudsPerTile = 3,
				Color = 125811462530420, Normal = 72727031925050, Roughness = 139232119567645 },
		},
	},
	-- Tonos "sucios" para cuero, madera, metal y pintura.
	Colors = {
		Pera = Color3.fromRGB(128, 52, 40), -- cuero rojo gastado
		Madera = Color3.fromRGB(112, 80, 56),
		Metal = Color3.fromRGB(64, 66, 70),
		MetalClaro = Color3.fromRGB(128, 130, 132),
		Cinta = Color3.fromRGB(58, 58, 60), -- cinta de aislar
		CintaClara = Color3.fromRGB(208, 200, 180), -- cinta de tela
		Linea = Color3.fromRGB(190, 178, 152), -- pintura crema gastada del piso
		Mancha = Color3.fromRGB(22, 22, 24),
		Hule = Color3.fromRGB(105, 103, 100), -- piso de hule gris oscuro (no negro)
		Tapete = Color3.fromRGB(78, 80, 84),
	},
}
