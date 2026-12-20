-- Arte de la tienda (2026-12-19): renders de Blender con fondo transparente (tools/ui/cajas_blender.py, originales en
-- docs/referencias/arte/tienda/). Mientras un id esté vacío, la tarjeta usa el ícono de siempre (UISprites CajaBasica…).
-- Subidas con OK de Carlos el 2026-12-19.
return {
	Cajas = { basica = "rbxassetid://82750470314810", campeon = "rbxassetid://116342792518830", leyenda = "rbxassetid://89000180609607" },
	-- Misma caja con la tapa abierta y luz de su color (apertura de la ruleta). Vacío = sin subir (esperan OK).
	CajasAbiertas = { basica = "rbxassetid://125927666272823", campeon = "rbxassetid://116168538708517", leyenda = "rbxassetid://75452639362129" },
	-- Íconos del HUD en Blender (tools/ui/hud_blender.py, originales en docs/referencias/arte/hud/). Vacío = sprite plano de siempre.
	Insignias = "rbxassetid://109857684440105", -- Club16, incluidos cuerda y puño
	MedallasClub = "rbxassetid://108660028396755",
	Club = "rbxassetid://86192474578953", -- hoja de cuero, esmalte y oro
	HUD = { Trofeo = "rbxassetid://87922447791239", Cinturon = "rbxassetid://111510364091045", Pesa = "rbxassetid://87496571437701", Pin = "rbxassetid://121058806818053" },
	-- Guante grande de cada familia (768 px, contraluz más fuerte) para las casillas del contenido de una caja.
	Guantes = {
		basicos = "rbxassetid://81990575276945", vortice = "rbxassetid://127095158213965", plasma = "rbxassetid://124819114824493",
		celestiales = "rbxassetid://90702004835542", dragon = "rbxassetid://91803369804604",
	},
	-- Pase de temporada «Furia Esmeralda» (2026-12-19, tools/ui/pase_blender.py, originales en docs/referencias/arte/temporada/).
	-- Vacío = todavía sin subir (se ven los íconos de siempre). Se suben solo con OK de Carlos.
	Temporada = {
		-- Subidas con OK de Carlos el 2026-12-19 (13), la corona después y el banner v3 el 2026-12-20.
		Banner = "rbxassetid://109379605072352", Corona = "rbxassetid://108919539090576", Escudo = "rbxassetid://119363018652954",
		Monedas = { "rbxassetid://90240328656362", "rbxassetid://117621271571976", "rbxassetid://90762952919209" }, -- ≤100, ≤200 y más
		Misiones = { pelea = "rbxassetid://111683593549313", gana = "rbxassetid://97519449985345", golpes = "rbxassetid://81990575276945",
			entreno = "rbxassetid://105387569593750", esquiva = "rbxassetid://80165974787843" },
		Festejos = { puno_arriba = "rbxassetid://108105308107400", musculo = "rbxassetid://89364448015582", patada = "rbxassetid://85884747252084",
			baile = "rbxassetid://106265899970392", shuffle = "rbxassetid://132955356505378" },
	},
	-- Color de cada caja en la tienda: luz del fondo, borde al seleccionarla y rayas del nombre.
	Tonos = { basica = Color3.fromRGB(55, 136, 255), campeon = Color3.fromRGB(255, 186, 52), leyenda = Color3.fromRGB(236, 48, 60) },
}
