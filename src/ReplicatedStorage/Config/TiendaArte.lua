-- Arte de la tienda (2026-12-19): renders de Blender con fondo transparente (tools/ui/cajas_blender.py, originales en
-- docs/referencias/arte/tienda/). Mientras un id esté vacío, la tarjeta usa el ícono de siempre (UISprites CajaBasica…).
-- Los ids se llenan solo después de que Carlos apruebe subir las imágenes a su cuenta.
return {
	Cajas = { basica = "", campeon = "", leyenda = "" },
	-- Color de cada caja en la tienda: luz del fondo, borde al seleccionarla y rayas del nombre.
	Tonos = { basica = Color3.fromRGB(55, 136, 255), campeon = Color3.fromRGB(255, 186, 52), leyenda = Color3.fromRGB(236, 48, 60) },
}
