-- Pase de arte del gym (skill arte-roblox): materiales reales en vez de plástico liso, colores menos
-- saturados, desgaste y equipo con mejor forma. Lo aplica GymArt.lua al terminar de armar el gym.
-- Se prueba zona por zona: solo las zonas de Zones reciben el pase (las demás quedan como antes).
return {
	Zones = { "Velocidad" },
	-- Cuánto se acercan los colores de las piezas al gris de su misma luz (0 = igual, 1 = gris).
	Desaturate = 0.22,
	-- MaterialVariants con texturas CC0 de ambientCG (ver docs/RECURSOS_USADOS.md). Mientras los IDs estén
	-- en 0 se usa el material base de Roblox (que ya trae textura PBR propia).
	Variants = {
		HuleGym = { Base = Enum.Material.Rubber, Color = 0, Normal = 0, Roughness = 0, StudsPerTile = 6 },
		ParedYeso = { Base = Enum.Material.Concrete, Color = 0, Normal = 0, Roughness = 0, StudsPerTile = 10 },
		CueroPera = { Base = Enum.Material.Leather, Color = 0, Normal = 0, Roughness = 0, StudsPerTile = 2 },
	},
	-- Tonos "sucios" para la pera, la madera y el metal del equipo.
	Colors = {
		Pera = Color3.fromRGB(128, 52, 40), -- cuero rojo gastado
		Madera = Color3.fromRGB(112, 80, 56),
		Metal = Color3.fromRGB(64, 66, 70),
		MetalClaro = Color3.fromRGB(128, 130, 132),
		Cinta = Color3.fromRGB(58, 58, 60), -- cinta de aislar
		CintaClara = Color3.fromRGB(208, 200, 180), -- cinta de tela
		Linea = Color3.fromRGB(190, 178, 152), -- pintura crema gastada del piso
		Mancha = Color3.fromRGB(22, 22, 24),
		Hule = Color3.fromRGB(62, 62, 64), -- piso de hule gris oscuro (no negro)
		Tapete = Color3.fromRGB(44, 46, 50),
	},
}
