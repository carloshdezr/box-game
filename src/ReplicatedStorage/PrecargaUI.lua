-- Precarga de imágenes de la interfaz al entrar al juego (2026-12-19).
-- Junta todas las imágenes de tienda, pase, ruleta, cajas, monedas e íconos (Config/UIAssets con las hojas de piezas,
-- TiendaArte, Monetizacion, GloveIcons y Cosmetics), crea un ImageLabel oculto por cada una en la gui «PrecargaUI» y las
-- pide con ContentProvider:PreloadAsync. PreloadAsync solo descarga: para que la tienda las dibuje al instante, cada
-- imagen se dibuja una vez de 2 px y casi transparente en la esquina, detrás de todo (ImageTransparency 0.99; con 1
-- Roblox no la prepara). Los ImageLabel se quedan: así las texturas siguen en memoria.
--   Precarga.Iniciar()      (lo llama Crates.client una vez)
--   Precarga.Listo          true al terminar (o al pasar el tiempo máximo)
--   Precarga.Termino        señal (BindableEvent.Event) que se dispara al terminar
--   Precarga.Cargadas / Precarga.Total / Precarga.Segundos
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")

local Precarga = { Listo = false, Cargadas = 0, Total = 0, Segundos = 0 }
local done = Instance.new("BindableEvent")
Precarga.Termino = done.Event
local MAX_SECONDS = 12 -- en una conexión muy lenta la tienda no espera más que esto para quitar el indicador

-- Junta los textos «rbxassetid://…» de una tabla de configuración, en orden y sin repetir.
-- numbers = true: los números grandes también son ids de imagen (así los guarda Config/UIAssets).
local function collect(value, out, seen, visited, numbers)
	if numbers and type(value) == "number" and value > 1000000 then value = "rbxassetid://" .. string.format("%d", value) end
	if type(value) == "string" then
		if value:match("^rbxassetid://%d+$") and not seen[value] then
			seen[value] = true
			table.insert(out, value)
		end
	elseif type(value) == "table" and not visited[value] then
		visited[value] = true
		local keys = {}
		for k in pairs(value) do table.insert(keys, k) end
		table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
		for _, k in ipairs(keys) do collect(value[k], out, seen, visited, numbers) end
	end
end

local started = false
function Precarga.Iniciar()
	if started then return end
	started = true
	local t0 = os.clock()
	local Config = ReplicatedStorage:WaitForChild("Config")
	local ids, seen, visited = {}, {}, {}
	-- Primero lo que se ve al abrir la tienda (sprites de la interfaz y arte de la tienda y el pase), luego los guantes.
	for _, name in ipairs({ "UIAssets", "TiendaArte", "Monetizacion", "GloveIcons", "Cosmetics" }) do
		local module = Config:FindFirstChild(name)
		if module then
			local ok, data = pcall(require, module)
			if ok then collect(data, ids, seen, visited, name == "UIAssets") end
		end
	end
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "PrecargaUI", false, -100, true
	local list = {}
	for i, id in ipairs(ids) do
		local image = Instance.new("ImageLabel")
		image.Name, image.Image, image.Size, image.BackgroundTransparency = "Imagen" .. i, id, UDim2.fromOffset(2, 2), 1
		image.ImageTransparency, image.Active, image.Interactable = 0.99, false, false
		image.Parent = gui
		table.insert(list, image)
	end
	-- 2026-12-21 (bug de un amigo: en Equipo y la tienda los fondos de rareza salían negros al principio): además de la
	-- hoja completa, dibujar una vez cada RECORTE que usan las tarjetas (marcos y energías de cada rareza, halo), igual
	-- de chico y casi transparente. Así Roblox ya tiene esas texturas listas antes de abrir cualquier ventana.
	local okKit, Kit = pcall(require, ReplicatedStorage:WaitForChild("UIKit"))
	if okKit then
		local warm = Instance.new("Frame")
		warm.Name, warm.Size, warm.BackgroundTransparency, warm.Parent = "Recortes", UDim2.fromOffset(2, 2), 1, gui
		for _, rarity in ipairs({ "Comun", "Raro", "Epico", "Legendario", "Mitico" }) do
			for _, name in ipairs(rarity == "Comun" and { "MarcoComun" } or { "Marco" .. rarity, "Energia" .. rarity }) do
				local okSprite, sprite = pcall(Kit.Sprite, warm, name, 2, { ImageTransparency = 0.99 })
				if okSprite and sprite then table.insert(list, 1, sprite) end
			end
		end
		for _, name in ipairs({ "Halo", "MarcoOro", "MarcoAcero", "VidrioOro", "VidrioAzul", "VidrioAcero" }) do
			local okSprite, sprite = pcall(Kit.Sprite, warm, name, 2, { ImageTransparency = 0.99 })
			if okSprite and sprite then table.insert(list, 1, sprite) end
		end
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	Precarga.Total = #list
	local function finish()
		if Precarga.Listo then return end
		Precarga.Listo = true
		Precarga.Segundos = os.clock() - t0
		done:Fire()
	end
	task.delay(MAX_SECONDS, finish)
	-- En tandas, para que lo primero (la tienda) termine pronto aunque los guantes sigan llegando.
	local batch = 40
	for first = 1, #list, batch do
		local part = table.move(list, first, math.min(first + batch - 1, #list), 1, {})
		pcall(ContentProvider.PreloadAsync, ContentProvider, part, function()
			Precarga.Cargadas += 1
		end)
	end
	-- Que cada imagen ya se haya dibujado una vez (IsLoaded), con tope.
	local deadline = os.clock() + 4
	repeat
		local missing = false
		for _, image in ipairs(list) do
			if not image.IsLoaded then missing = true break end
		end
		if missing then task.wait(0.05) end
	until not missing or os.clock() > deadline
	finish()
end

-- Espera a que termine (o al tiempo máximo). Devuelve enseguida si ya terminó.
function Precarga.Esperar()
	if not Precarga.Listo then done.Event:Wait() end
end

return Precarga
