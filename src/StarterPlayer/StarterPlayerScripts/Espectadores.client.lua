-- Zona de espectadores de los rings (2026-12-28). Config/Espectadores.lua; el servidor (EspectadorService) pone el
-- atributo Espectador = ring que miras. Mientras lo tienes y no peleas sale abajo el PANEL DE APOYO:
--   · RING N · ESPECTADORES, botón PUESTO (ofertas) y LEVANTARSE (si estás sentado);
--   · con pelea: a quién apoyas (azul / rojo, opcional) y las 3 porras con su precio en Robux;
--   · sin pelea: «Esperando la próxima pelea».
-- El PUESTO (aviso «Ver ofertas» del mostrador o el botón) abre una ventana chica con los 4 festejos, x2 Monedas y
-- el pase VIP, con compra directa. Todo cosmético o comodidad. Al sentarte la cámara voltea una vez hacia el ring.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Config = ReplicatedStorage:WaitForChild("Config")
local E = require(Config:WaitForChild("Espectadores"))
local M = require(Config:WaitForChild("Monetizacion"))
local Cosmetics = require(Config:WaitForChild("Cosmetics"))
local Tone = Kit.Tone
local White = Color3.new(1, 1, 1)
local player = Players.LocalPlayer
local Shop = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Tienda")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "EspectadoresHUD", false, 6, true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function text(parent, value, size, color, x, y, w, h, props)
	local l = Kit.Text(parent, value, size, color or White, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 4 })
	l.TextScaled = false
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, name, tone, x, y, w, h, glow)
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Position, b.Size, b.ZIndex = name, "", UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 3
	b.Parent = parent
	Kit.Button(b, tone, { Cut = math.floor(h * 0.24), Glow = glow or 0 })
	return b
end
-- Botón con nombre arriba y medalla de Robux + precio abajo.
local function priceRow(b, robux, w, h)
	local icon = math.floor(h * 0.4)
	Kit.Medal(b, "Robux", icon, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -w * 0.2, 0, h * 0.7), ZIndex = 5 })
	text(b, tostring(robux), math.floor(h * 0.32), White, w * 0.5 - w * 0.2 + icon + 4, h * 0.5, w * 0.4, h * 0.4,
		{ Name = "Precio", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
end

---------------------------------------------------------------- aviso dentro del panel
local note
local noteVersion = 0
local function say(message)
	if not note then return end
	noteVersion += 1
	local version = noteVersion
	note.Text, note.Visible = message, true
	Kit.Pop(note, 0.85)
	task.delay(2.4, function() if version == noteVersion then note.Visible = false end end)
end
local function ask(action, key, extra)
	local ok, result = pcall(function() return Shop:InvokeServer(action, key, extra) end)
	if not ok or not result then say("No se pudo, intenta otra vez") return end
	if result.Error then say(result.Error) end
end

---------------------------------------------------------------- panel de apoyo
local W, H = 620, 172
local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint, panel.Size, panel.Visible = "PanelApoyo", Vector2.new(0.5, 1), UDim2.fromOffset(W, H), false
panel.Position = UDim2.new(0.5, 0, 1, -14)
panel.Parent = gui
Kit.Skin(panel, "VidrioOro", { Cut = 16, Glow = 0.45 })
Kit.FitScale(panel, W, H, 1.3, 40, 200)
local title = text(panel, "RING 1 · ESPECTADORES", 22, Tone.Oro, 20, 10, 330, 30, { Name = "Titulo", TextXAlignment = Enum.TextXAlignment.Left })
local standButton = button(panel, "Puesto", "Naranja", 360, 10, 116, 34)
text(standButton, "PUESTO", 17, White, 0, 0, 116, 34, { ZIndex = 5 })
local upButton = button(panel, "Levantarse", "Rojo", 486, 10, 116, 34)
text(upButton, "LEVANTARSE", 15, White, 0, 0, 116, 34, { ZIndex = 5 })

local live = Instance.new("Frame")
live.Name, live.BackgroundTransparency, live.Position, live.Size, live.Parent = "ConPelea", 1, UDim2.fromOffset(0, 50), UDim2.fromOffset(W, H - 50), panel
text(live, E.Texts.Support, 16, Color3.fromRGB(226, 232, 245), 20, 2, 150, 34, { Name = "Pregunta", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
local sides = {}
for i, side in ipairs({ "Azul", "Rojo" }) do
	local b = button(live, side, side, 176 + (i - 1) * 218, 2, 208, 34)
	-- El color del botón dice el lado; el nombre se achica si es largo (nombres de hasta 20 letras).
	local label = text(b, side, 16, White, 8, 3, 192, 28, { Name = "Nombre", ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 16, 8, label
	sides[side] = { Button = b, Label = label }
end
local porras = {}
for i, key in ipairs(M.Porras or { "PorraAplausos", "PorraConfeti", "PorraOro" }) do
	local product = M.Products[key]
	local tone = ({ "Azul", "Morado", "Oro" })[i] or "Verde"
	local b = button(live, key, tone, 20 + (i - 1) * 196, 46, 184, 70, 0.4)
	text(b, product.Name, 18, White, 0, 6, 184, 26, { Name = "Nombre", ZIndex = 5 })
	priceRow(b, product.Robux, 184, 70)
	porras[key] = b
end
local waiting = text(panel, E.Texts.Waiting, 24, White, 20, 66, W - 40, 40, { Name = "Esperando" })
local waitingNote = text(panel, "Cuando empiece una pelea en este ring podrás mandar porras", 15, Color3.fromRGB(190, 198, 214), 20, 108, W - 40, 24, { Name = "Nota" })
note = text(panel, "", 16, Tone.Oro, 20, -34, W - 40, 28, { Name = "Aviso", Visible = false })

---------------------------------------------------------------- estado
local watching, chosen = nil, nil -- ring que miras; peleador que apoyas
local ringModels = {}
local function ringModel(index)
	local cached = ringModels[index]
	if cached and cached.Parent then return cached end
	for _, model in ipairs(CollectionService:GetTagged("Ring")) do
		if model:GetAttribute("Numero") == index and not model:GetAttribute("VIP") then ringModels[index] = model return model end
	end
	return nil
end
-- Pelea en curso en ese ring: nombres del azul (quien empezó) y del rojo (rival).
local function fightIn(index)
	local model = index and ringModel(index)
	if not model then return nil end
	local blue = model:GetAttribute("NombreJugador")
	if not blue or model:GetAttribute("Estado") == "Libre" then return nil end
	local red = model:GetAttribute("Rival") or "Rival"
	-- Entre jugadores (Jugador2) quien empezó es el del tapete rojo; contra Beto el jugador es azul.
	if model:GetAttribute("Jugador2") then return { Azul = red, Rojo = blue } end
	return { Azul = blue, Rojo = red }
end
local function paintSides()
	for side, s in pairs(sides) do
		local marco = s.Button:FindFirstChild("Piel") and s.Button.Piel:FindFirstChild("Marco")
		local dim = chosen ~= nil and chosen ~= side
		if marco then marco.ImageColor3 = dim and Color3.fromRGB(110, 114, 124) or White end
		s.Label.TextColor3 = dim and Color3.fromRGB(180, 186, 198) or White
	end
end
for side, s in pairs(sides) do
	s.Button.Activated:Connect(function()
		chosen = chosen ~= side and side or nil
		paintSides()
	end)
end
for key, b in pairs(porras) do
	b.Activated:Connect(function()
		if not watching then return end
		ask("Producto", key, { Ring = watching, Lado = chosen })
	end)
end
local function humanoidOf()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end
upButton.Activated:Connect(function()
	local humanoid = humanoidOf()
	if humanoid and humanoid.SeatPart then humanoid.Sit = false humanoid.Jump = true end
end)

-- Al sentarte la cámara voltea una sola vez hacia el ring (sin seguirlo: no marea).
local lastSeat
local function faceRing(seat)
	local camera = workspace.CurrentCamera
	local center = seat:GetAttribute("RingCentro")
	if not E.CameraOnSit or not camera or typeof(center) ~= "Vector3" then return end
	task.defer(function()
		local focus = camera.Focus.Position
		local distance = math.clamp((camera.CFrame.Position - focus).Magnitude, 8, 18)
		local flat = (center - focus) * Vector3.new(1, 0, 1)
		if flat.Magnitude < 1 then return end
		local from = focus - flat.Unit * distance + Vector3.new(0, distance * 0.35, 0)
		camera.CFrame = CFrame.lookAt(from, center + Vector3.new(0, 2, 0))
	end)
end

---------------------------------------------------------------- puesto (ofertas)
local standBack = Instance.new("Frame")
standBack.Name, standBack.Size, standBack.Visible, standBack.Active = "Puesto", UDim2.fromScale(1, 1), false, true
standBack.BackgroundColor3, standBack.BackgroundTransparency, standBack.BorderSizePixel, standBack.ZIndex = Color3.fromRGB(3, 5, 10), 0.4, 0, 10
standBack.Parent = gui
Kit.WatchWindow(standBack)
local SW, SH = 660, 404
local stand = Instance.new("Frame")
stand.Name, stand.AnchorPoint, stand.Position, stand.Size, stand.ZIndex = "Ventana", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(SW, SH), 11
stand.Parent = standBack
Kit.Skin(stand, "VidrioOro", { Cut = 18, Glow = 0.6 })
Kit.FitScale(stand, SW, SH, 1.45, 60, 140)
text(stand, E.Stand.Title, 28, Tone.Oro, 0, 14, SW, 34, { Name = "Titulo", ZIndex = 12 })
text(stand, "Solo cosmético o comodidad: nada te hace pegar más fuerte", 15, Color3.fromRGB(210, 216, 230), 0, 48, SW, 22, { Name = "Nota", ZIndex = 12 })
local close = button(stand, "Cerrar", "Rojo", SW - 56, 12, 42, 42)
close.ZIndex = 12
Kit.Sprite(close, "Equis", UDim2.fromScale(0.58, 0.58), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 13 })
close.Activated:Connect(function() standBack.Visible = false end)
local standNote = text(stand, "", 16, Tone.Oro, 0, SH - 30, SW, 24, { Name = "Aviso", ZIndex = 12, Visible = false })

local function owned(kind)
	local raw = (player:GetAttribute("Inventario") or "") .. "|"
	local i, set = 0, {}
	for part in raw:gmatch("([^|]*)|") do
		i += 1
		local info = Cosmetics.Kinds[i]
		if info and info.Kind == kind then for id in part:gmatch("[^,]+") do set[id] = true end end
	end
	return set
end
local cards = {}
local items = {}
for _, key in ipairs(E.StandProducts) do table.insert(items, { Product = key }) end
for _, key in ipairs(E.StandPasses) do table.insert(items, { Pass = key }) end
local CW, CH = 196, 150
for i, item in ipairs(items) do
	local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
	local card = Instance.new("Frame")
	card.Name, card.Position, card.Size, card.ZIndex = "Oferta" .. i, UDim2.fromOffset(24 + col * (CW + 12), 82 + row * (CH + 10)), UDim2.fromOffset(CW, CH), 12
	card.Parent = stand
	local product = item.Product and M.Products[item.Product]
	local pass = item.Pass and M.Passes[item.Pass]
	local name, detail, icon, rarity, robux
	if product and product.Kind == "Festejo" then
		local cosmetic = Cosmetics.Item("Festejo", product.Item)
		name, rarity = cosmetic and cosmetic.Name or product.Name, cosmetic and cosmetic.Rarity or "Epico"
		detail, icon = "Festejo · " .. Kit.Upper(Cosmetics.Rarities[rarity] and Cosmetics.Rarities[rarity].Name or rarity), "Trofeo"
	elseif product then
		name, detail, icon, rarity = "x2 Monedas", (product.Minutes or 15) .. " minutos", "Moneda", "Oro"
	else
		name, detail, icon, rarity = "Pase VIP", "Sala VIP y extras", "Corona", "Legendario"
	end
	robux = (product or pass).Robux
	Kit.Skin(card, "Marco" .. (rarity == "Oro" and "Oro" or rarity), { Cut = 14, Glow = 0.35 })
	Kit.Sprite(card, icon, UDim2.fromOffset(42, 42), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(CW / 2, 10), ZIndex = 13 })
	text(card, name, 17, White, 6, 56, CW - 12, 22, { Name = "Nombre", ZIndex = 13, TextTruncate = Enum.TextTruncate.AtEnd })
	text(card, detail, 13, Tone[rarity] or Tone.Oro, 6, 78, CW - 12, 18, { Name = "Detalle", ZIndex = 13 })
	local buy = button(card, "Comprar", "Verde", 14, CH - 48, CW - 28, 38, 0.4)
	buy.ZIndex = 13
	local icon2 = 22
	local medal = Kit.Medal(buy, "Robux", icon2, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -40, 0.5, 0), ZIndex = 14 })
	local price = text(buy, tostring(robux), 18, White, (CW - 28) / 2 - 40 + icon2 + 4, 0, 70, 38, { Name = "Precio", ZIndex = 14, TextXAlignment = Enum.TextXAlignment.Left })
	local state = text(buy, "", 14, White, 0, 0, CW - 28, 38, { Name = "Estado", ZIndex = 14, Visible = false })
	local function blocked()
		if product and product.Kind == "Festejo" and owned("Festejo")[product.Item] then return "YA LO TIENES" end
		if product and product.Kind == "Boost" and player:GetAttribute("PaseMonedasX2") then return "x2 PARA SIEMPRE" end
		if pass and player:GetAttribute("Pase" .. item.Pass) then return "YA LO TIENES" end
		if (product and (product.ProductId or 0) == 0) or (pass and (pass.GamePassId or 0) == 0) then return "PRÓXIMAMENTE" end
		return nil
	end
	local function refresh()
		local why = blocked()
		Kit.Disable(buy, why ~= nil)
		medal.Parent.Visible, price.Visible = why == nil, why == nil
		state.Text, state.Visible = why or "", why ~= nil
	end
	buy.Activated:Connect(function()
		local why = blocked()
		if why then Kit.Pop(buy, 0.92) return end
		local ok, result = pcall(function() return Shop:InvokeServer(item.Pass and "Pase" or "Producto", item.Pass or item.Product) end)
		if not ok or not result or result.Error then
			standNote.Text, standNote.Visible = ok and result and result.Error or "No se pudo, intenta otra vez", true
			task.delay(2.4, function() standNote.Visible = false end)
		end
	end)
	table.insert(cards, refresh)
end
local function refreshStand() for _, fn in ipairs(cards) do fn() end end
for _, attr in ipairs({ "Inventario", "PaseMonedasX2", "PaseVIP" }) do player:GetAttributeChangedSignal(attr):Connect(refreshStand) end
local function openStand()
	local character = player.Character
	if player:GetAttribute("EnPelea") or (character and character:GetAttribute("EnPelea")) then return end
	refreshStand()
	standBack.Visible, panel.Visible = true, false
	Kit.Pop(stand, 0.9)
end
standButton.Activated:Connect(openStand)
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt:GetAttribute("PuestoRing") then openStand() end
end)

---------------------------------------------------------------- avisos de sentarse y del puesto
-- Quien pelea no ve los avisos de las bancas ni del puesto (el ring está a unos pasos).
local prompts = {}
local function track(prompt)
	if prompt:IsA("ProximityPrompt") and (prompt:GetAttribute("EspectadorRing") or prompt:GetAttribute("PuestoRing")) then table.insert(prompts, prompt) end
end
task.spawn(function()
	local folder = workspace:WaitForChild("Espectadores", 60)
	if not folder then return end
	for _, d in ipairs(folder:GetDescendants()) do track(d) end
	folder.DescendantAdded:Connect(track)
end)

---------------------------------------------------------------- ciclo
local fightingBefore
local function update()
	local character = player.Character
	local humanoid = humanoidOf()
	local fighting = player:GetAttribute("EnPelea") or (character and character:GetAttribute("EnPelea")) or false
	if fighting ~= fightingBefore then
		fightingBefore = fighting
		for _, prompt in ipairs(prompts) do if prompt.Parent then prompt.Enabled = not fighting end end
		if fighting then standBack.Visible = false end
	end
	local ring = not fighting and player:GetAttribute("Espectador") or nil
	if ring ~= watching then
		watching = ring
		chosen = nil
		paintSides()
		if not ring then standBack.Visible = false end
	end
	-- Con la ventana del puesto abierta el panel se esconde (en celular se enciman).
	panel.Visible = ring ~= nil and not standBack.Visible
	-- Al sentarte, la cámara mira al ring una vez.
	local seat = humanoid and humanoid.SeatPart
	if seat ~= lastSeat then
		lastSeat = seat
		if seat and seat:GetAttribute("RingEspectador") then faceRing(seat) end
	end
	if not ring then return end
	title.Text = "RING " .. ring .. " · ESPECTADORES"
	local seated = seat ~= nil and seat:GetAttribute("RingEspectador") ~= nil
	upButton.Visible = seated
	standButton.Position = UDim2.fromOffset(seated and 360 or 486, 10)
	local f = fightIn(ring)
	live.Visible = f ~= nil
	waiting.Visible, waitingNote.Visible = f == nil, f == nil
	if f then
		sides.Azul.Label.Text = f.Azul
		sides.Rojo.Label.Text = f.Rojo
	end
end
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.2 then return end
	acc = 0
	update()
end)
update()
