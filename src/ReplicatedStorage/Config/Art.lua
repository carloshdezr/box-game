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
	-- Escena menos pesada (2026-12-14, ServerScriptService/Services/ScenePass.lua; docs/OPCIONES_SALTO_VISUAL.md A, B y C).
	Scene = {
		Enabled = true,
		-- A. Paleta de 3 colores: cada color fuerte se lleva al de tono más cercano (con su saturación como tope).
		Palette = {
			Rojo = Color3.fromRGB(164, 52, 44), -- acento: rings, cuerdas, botones
			Pizarra = Color3.fromRGB(54, 66, 84), -- fríos (azules, verdes azulados, morados)
			Arena = Color3.fromRGB(168, 134, 96), -- cálidos (madera, dorados, amarillos, verdes)
		},
		NeutralSaturation = 0.16, -- por debajo de esto es gris/crema/negro: no cambia de tono
		NeutralKeep = 0.7, -- y pierde un poco de color
		MaxValue = 0.85, -- tope de brillo para los colores fuertes
		-- B. Fondo más oscuro: multiplicador de brillo por carpeta de GymFromRepo (también quita color).
		Background = { Gradas = 0.58, AreaEspectadores = 0.62, Techo = 0.68, Banderines = 0.7, Paredes = 0.8,
			EdificioGym = 0.85, Edificio = 0.88, Posters = 0.7, Pasillo = 0.7 },
		GuiTone = { "Lona" }, -- letreros pintados que también pasan a la paleta (logo del centro del ring)
		KeepNames = { "TapeteRojo", "TapeteAzul", "LuzEstado" }, -- piezas que conservan su color (señales de juego)
		-- C. Letreros: solo los necesarios (nombre de estación e ícono, número de ring, tapetes rojo/azul, zonas,
		-- destinos, tienda y tablero). Se quitan pintas de piso repetidas, cenefas del ring y textos de adorno.
		Signs = {
			Parts = { "EmblemaPiso", "NumeroTapete", "MarcaRings", "Subtitulo" }, -- la pieza solo era el letrero
			Guis = { "PisoBox", "Alfombra", "Inscripciones", "Vitrina", "Plataforma" }, -- SurfaceGui sobre estas piezas
			KeepPosters = 4, -- los 4 de la pared del fondo
		},
	},
	-- Ambiente del club (2026-12-15, AmbientePass.lua): se acerca a docs/referencias/estilo-gym-objetivo.png.
	-- Con Enabled = false se vuelve a la escena anterior.
	Ambiente = {
		Enabled = true,
		-- 2026-12-19 (docs/GUIA_ESTILO_MAPA.md, Carlos: «que todo parezca el mismo lugar»): una sola paleta cálida
		-- para lobby, rings y gym. Antes ladrillo gris 164,157,157 y luz fría 214,222,240.
		Brick = Color3.fromRGB(154, 86, 62), BrickVariant = "LadrilloViejo",
		LampColor = Color3.fromRGB(255, 238, 218), -- 2026-12-19 estilo claro (antes ámbar 255,206,157)
		BulbColor = Color3.fromRGB(255, 242, 226),
		RingLight = Color3.fromRGB(255, 244, 226), RingBoost = 0.8, -- focos del ring: blanco cálido, se lee la pelea
		LightBoost = 0.75, LightRange = 36, LightAngle = 120, -- las luces que ya había en el lobby y el pasillo: más brillo y alcance
		WashBrightness = 0.9,
		Pendant = { Height = 15.5, Angle = 125, Range = 34, Brightness = 1.1, Bulb = 1.9, Shade = Color3.fromRGB(30, 30, 33),
			Steps = { { 0.5, 3.6, 0.25 }, { 0.6, 2.7, 0.75 }, { 0.6, 1.5, 1.3 } } },
		Plant = { Leaves = 12, Length = 3.4, Colors = { Color3.fromRGB(62, 112, 48), Color3.fromRGB(84, 136, 56), Color3.fromRGB(46, 92, 44) } },
		Zone = { Thickness = 0.14, Colors = { Fuerza = Color3.fromRGB(190, 52, 42), Velocidad = Color3.fromRGB(205, 142, 40),
			Stamina = Color3.fromRGB(48, 168, 96), Defensa = Color3.fromRGB(50, 112, 200) } },
		Tile = { Size = 8, Width = 0.07, Color = Color3.fromRGB(20, 21, 24) }, -- juntas de las losetas de hule
		BrickNames = { "Pared", "Dintel", "Zocalo" }, -- muros (el resto de piezas de ladrillo conserva su color)
		-- Todo lo café, naranja o dorado pasa a gris azulado con la misma claridad. Se quedan los trofeos.
		Cool = { Enabled = false, Hue = { 0.02, 0.18 }, MinSaturation = 0.08, Tone = 0.6, Keep = 0.12, Except = { "Copa", "Trofeo", "Asa", "Banderita", "Planta", "Tapete", "Franja" } },
		Parts = { -- pieza → color (y material)
			Piso = { Color = Color3.fromRGB(139, 102, 83), Material = Enum.Material.WoodPlanks, Variant = "DuelaMadera" },
			PisoGym = { Color = Color3.fromRGB(139, 102, 83), Material = Enum.Material.WoodPlanks, Variant = "DuelaMadera" },
			IslaFuerza = { Color = Color3.fromRGB(70, 66, 64) }, IslaVelocidad = { Color = Color3.fromRGB(70, 66, 64) },
			IslaStamina = { Color = Color3.fromRGB(70, 66, 64) }, IslaDefensa = { Color = Color3.fromRGB(70, 66, 64) },
			Pasillo = { Color = Color3.fromRGB(128, 56, 48) }, Cruce = { Color = Color3.fromRGB(128, 56, 48) },
			PisoRings = { Color = Color3.fromRGB(139, 102, 83), Material = Enum.Material.WoodPlanks, Variant = "DuelaMadera" }, -- la misma duela del lobby
			Techo = { Color = Color3.fromRGB(58, 48, 42) }, TechoRings = { Color = Color3.fromRGB(58, 48, 42) },
			Viga = { Color = Color3.fromRGB(43, 38, 36) }, Travesano = { Color = Color3.fromRGB(43, 38, 36) },
			Zoclo = { Color = Color3.fromRGB(92, 62, 44), Material = Enum.Material.Wood }, ZocloBisel = { Color = Color3.fromRGB(196, 150, 82) }, EscalonArena = { Color = Color3.fromRGB(92, 62, 44) },
			Maceta = { Color = Color3.fromRGB(150, 120, 96) },
		},
	},
	-- Último pase (DetallePass): público y ring.
	Detalle = {
		Enabled = true,
		Publico = {
			SeatHeight = 0.8, SeatBack = 0.35, Cheer = 0.35,
			Shirts = { Color3.fromRGB(140, 72, 70), Color3.fromRGB(76, 98, 136), Color3.fromRGB(84, 108, 96), Color3.fromRGB(196, 200, 208),
				Color3.fromRGB(88, 70, 120), Color3.fromRGB(52, 56, 66), Color3.fromRGB(120, 132, 150) },
			Pants = { Color3.fromRGB(46, 54, 74), Color3.fromRGB(58, 60, 66), Color3.fromRGB(82, 88, 100) },
		},
		Ring = {
			PadWidth = 1.05, PadSaturation = 0.78, PadValue = 0.56, White = Color3.fromRGB(214, 208, 196),
			Skirt = Color3.fromRGB(38, 48, 76), Metal = Color3.fromRGB(150, 146, 140), Base = Color3.fromRGB(50, 44, 40),
			Rail = Color3.fromRGB(176, 140, 84), Lamp = 0.7,
		},
		Lobby = { ChestBody = Color3.fromRGB(44, 48, 60), ChestTrim = Color3.fromRGB(150, 157, 170), Trophy = Color3.fromRGB(142, 149, 161) },
		Parts = { -- bancas: madera clara en vez de negra
			FranjaDorada = { Color = Color3.fromRGB(196, 150, 82) }, BaseTrofeo = { Color = Color3.fromRGB(43, 38, 36) },
			Foco = { Color = Color3.fromRGB(255, 210, 150) }, FocoPared = { Color = Color3.fromRGB(255, 210, 150) }, -- focos cálidos como el resto
			BancaEspectador = { Color = Color3.fromRGB(150, 110, 74), Material = Enum.Material.Wood },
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
	-- Estilo claro (2026-12-19, Carlos; referencias docs/referencias/ref-graficos-*.png, solo el estilo):
	-- paredes blancas/gris claro en todo el edificio, pisos oscuros que contrastan, rings con cuerdas de neón
	-- azul/rojo por esquina, lona de color, postes metálicos y base que brilla. Lo aplica EstiloClaroPass al final
	-- (después de LobbyPlaza). Con Enabled = false vuelve el club de ladrillo. Paleta en docs/GUIA_ESTILO_MAPA.md.
	Claro = {
		Enabled = true,
		Wall = Color3.fromRGB(232, 235, 240), WallMaterial = Enum.Material.Plaster, -- todo lo que era ladrillo
		Trim = Color3.fromRGB(62, 68, 80), -- zoclos y molduras de madera
		Floor = Color3.fromRGB(66, 58, 56), FloorVariant = "DuelaMadera", -- duela oscura (pisos de madera grandes)
		Ceiling = Color3.fromRGB(196, 202, 212), Beam = Color3.fromRGB(120, 128, 140),
		FloorMinArea = 150, -- piezas de madera planas más grandes que esto (studs²) son piso
		Ring = {
			Canvas = Color3.fromRGB(198, 74, 82), -- lona coral
			Logo = Color3.fromRGB(26, 34, 62), -- círculo del centro (antes rojo, no se veía sobre la lona)
			RopeRed = Color3.fromRGB(255, 60, 84), RopeBlue = Color3.fromRGB(56, 176, 255), RopeThickness = 0.22,
			Post = Color3.fromRGB(206, 212, 222), PostReflectance = 0.25,
			Platform = Color3.fromRGB(34, 40, 58), Skirt = Color3.fromRGB(34, 40, 58),
			Glow = Color3.fromRGB(80, 200, 255), GlowHeight = 0.18, -- franja de neón en la base
		},
		BoardWall = Color3.fromRGB(44, 48, 58), -- muro de los tableros: gris oscuro para que resalte el neón
	},
}
