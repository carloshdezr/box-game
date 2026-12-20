-- Mide cuánto tarda la tienda en verse completa (cliente de Play, Studio). Abre cada pestaña con el evento de prueba
-- Ruleta.PreviewVentana y cuenta desde la orden de abrir hasta que todas las imágenes visibles de la ventana cargaron
-- (IsLoaded) y no queda el indicador de carga. Úsalo en una sesión recién iniciada para medir la primera apertura.
local pg = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local ev = pg:WaitForChild("Ruleta"):WaitForChild("PreviewVentana")
local RunService = game:GetService("RunService")
local function shown(o)
	while o and o ~= pg do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("LayerCollector") and not o.Enabled then return false end
		o = o.Parent
	end
	return o == pg
end
local function pending(root)
	local n, total = 0, 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ImageLabel") or d:IsA("ImageButton") then
			if d.Image ~= "" and d.ImageTransparency < 1 and shown(d) then
				total += 1
				if not d.IsLoaded then n += 1 end
			end
		end
		if d.Name == "CargandoTienda" and d:IsA("GuiObject") and shown(d) then n += 1 end
	end
	return n, total
end
local out = {}
local uptime = math.floor(workspace.DistributedGameTime * 10) / 10
for _, tab in ipairs({ "Cajas", "Ofertas", "Pases", "Temporada" }) do
	local t0 = os.clock()
	ev:Fire("Tienda", tab)
	local back = pg:WaitForChild("Cajas"):WaitForChild("TiendaCajas")
	local n, total
	repeat
		RunService.RenderStepped:Wait()
		n, total = pending(back)
	until n == 0 or os.clock() - t0 > 20
	table.insert(out, string.format("%-10s %5.0f ms  (%d imágenes%s)", tab, (os.clock() - t0) * 1000, total, n > 0 and (", faltan " .. n) or ""))
end
ev:Fire("Nada")
return "abierta a los " .. uptime .. " s de entrar\n" .. table.concat(out, "\n")
