-- Recorrido de pantallas del cliente (va después de detector.lua). Solo en Studio: usa los BindableEvent de prueba
-- (Ruleta.PreviewVentana y Ruleta.PreviewCaja). No toca datos guardados ni compra nada.
-- Pantallas: lobby, gym, tienda (Cajas, Ofertas, Pases, Temporada = pase), contenido de las 3 cajas, equipo (6),
-- clasificación, torneos y la ruleta (apertura, tira y premio).
local player = Players.LocalPlayer
local rollGui = pg:WaitForChild("Ruleta")
local window, roll = rollGui:WaitForChild("PreviewVentana"), rollGui:WaitForChild("PreviewCaja")
local results = {}
local function scan(label, wait)
	task.wait(wait or 1.2)
	table.insert(results, revisar(label))
end
local function close()
	window:Fire("Nada")
	for _, d in ipairs(pg:GetDescendants()) do
		if d.Name == "TiendaCajas" or d.Name == "Back" then pcall(function() d.Visible = false end) end
	end
end
local function backs(name)
	for _, d in ipairs(pg:GetDescendants()) do
		if d.Name == name and d:IsA("Frame") and d:FindFirstChild("Lienzo") then return d end
	end
end
local function go(cf)
	local c = player.Character
	if c then c:PivotTo(cf) end
end

close()
go(CFrame.new(0, 24, 61)) scan("Lobby", 2.5)
close()
local mixer = pg:FindFirstChild("Mezclador")
if mixer then
	mixer.Volumen.Visible = true
	scan("Audio",.4)
	mixer.Volumen.Visible = false
end
go(CFrame.new(1600, 24, 54)) scan("Gym", 3)
local destinations = pg:FindFirstChild("Destinos", true)
if destinations then
	destinations.Visible = true
	scan("Destinos",.4)
	destinations.Visible = false
end
go(CFrame.new(0, 24, 61)) task.wait(2)
for _, tab in ipairs({ "Cajas", "Ofertas", "Pases", "Temporada" }) do
	window:Fire("Tienda", tab)
	if tab == "Cajas" then task.wait(2) end
	scan("Tienda " .. tab .. (tab == "Temporada" and " (pase)" or ""))
end
for _, crate in ipairs({ "basica", "campeon", "leyenda" }) do
	window:Fire("Contenido", crate)
	scan("Contenido " .. crate)
end
for _, kind in ipairs({ "Guante", "Aura", "Festejo", "Remate", "Entrada", "Pose" }) do
	window:Fire("Equipo", kind)
	scan("Equipo " .. kind)
end
close()
for _, name in ipairs({ "Clasificacion", "Torneos" }) do
	local b = backs(name)
	if b then b.Visible = true scan(name) b.Visible = false end
end
-- Ruleta: apertura (caja temblando), tira girando y premio.
roll:Fire("campeon", "Epico")
scan("Ruleta apertura", 0.9)
scan("Ruleta tira", 2.6)
scan("Ruleta premio", 5.5)
close()
for _, d in ipairs(pg:GetDescendants()) do
	if d.Name == "Ruleta" and d:IsA("Frame") then d.Visible = false end
end
return table.concat(results, "\n")
