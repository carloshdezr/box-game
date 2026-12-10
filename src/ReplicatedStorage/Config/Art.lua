-- Pase de arte del gym (skill arte-roblox): materiales nativos de Roblox en vez de plástico liso, colores
-- menos saturados, desgaste y equipo con mejor forma. Lo aplica GymArt.lua al terminar de armar el gym.
-- Sin texturas subidas ni imágenes generadas con IA (decisión del dueño 2026-12-09): solo lo que trae Roblox.
return {
	Zones = { "Fuerza", "Velocidad", "Stamina", "Defensa" }, -- zonas de stats con el pase
	Lobby = true, -- lobby, recepción, tienda, paredes, techo y gradas
	Rings = true,
	-- Cuánto se acercan los colores de las piezas al gris de su misma luz (0 = igual, 1 = gris).
	Desaturate = 0.22,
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
