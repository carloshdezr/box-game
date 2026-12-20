-- Arte de la tienda (2026-12-19): renders de Blender con fondo transparente (tools/ui/cajas_blender.py, originales en
-- docs/referencias/arte/tienda/). Mientras un id esté vacío, la tarjeta usa el ícono de siempre (UISprites CajaBasica…).
-- Subidas con OK de Carlos el 2026-12-19.
return {
	Cajas = { basica = "rbxassetid://82750470314810", campeon = "rbxassetid://116342792518830", leyenda = "rbxassetid://89000180609607" },
	-- Guante grande de cada familia (768 px, contraluz más fuerte) para las casillas del contenido de una caja.
	Guantes = {
		basicos = "rbxassetid://81990575276945", vortice = "rbxassetid://127095158213965", plasma = "rbxassetid://124819114824493",
		celestiales = "rbxassetid://90702004835542", dragon = "rbxassetid://91803369804604",
	},
	-- Color de cada caja en la tienda: luz del fondo, borde al seleccionarla y rayas del nombre.
	Tonos = { basica = Color3.fromRGB(55, 136, 255), campeon = Color3.fromRGB(255, 186, 52), leyenda = Color3.fromRGB(236, 48, 60) },
}
