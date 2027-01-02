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
-- Imagen de producto (Config/Espectadores → Icons). Sin ID, el dibujo genérico de antes.
local function productImage(parent, key, size, position, fallback, z)
	local id = E.Icons and E.Icons[key]
	if not id then
		return Kit.Sprite(parent, fallback or "Trofeo", UDim2.fromOffset(size * 0.6, size * 0.6), { AnchorPoint = Vector2.new(0.5, 0.5), Position = position, ZIndex = z or 5 })
	end
	local image = Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency, image.ScaleType = "Imagen", 1, Enum.ScaleType.Fit
	image.AnchorPoint, image.Position, image.Size, image.ZIndex = Vector2.new(0.5, 0.5), position, UDim2.fromOffset(size, size), z or 5
	image.Image = "rbxassetid://" .. id
	image.Parent = parent
	return image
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
	return result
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
	local b = button(live, side, side, 176 + (i - 1) * 204, 2, 196, 34)
	-- El color del botón dice el lado; el nombre se achica si es largo (nombres de hasta 20 letras).
	local label = text(b, side, 16, White, 8, 3, 180, 28, { Name = "Nombre", ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 16, 8, label
	sides[side] = { Button = b, Label = label }
end
local porras = {}
for i, key in ipairs(M.Porras or { "PorraAplausos", "PorraConfeti", "PorraOro" }) do
	local product = M.Products[key]
	local tone = ({ "Azul", "Morado", "Oro" })[i] or "Verde"
	local b = button(live, key, tone, 20 + (i - 1) * 196, 46, 184, 70, 0.4)
	-- Imagen del producto a la izquierda; nombre y precio a la derecha.
	productImage(b, key, 62, UDim2.fromOffset(36, 35), "Robux", 5)
	local name = text(b, product.Name, 16, White, 66, 6, 112, 30, { Name = "Nombre", ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 17, 9, name
	Kit.Medal(b, "Robux", 24, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(84, 50), ZIndex = 5 })
	text(b, tostring(product.Robux), 22, White, 112, 36, 60, 28, { Name = "Precio", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
	porras[key] = b
end
local waiting = text(panel, E.Texts.Waiting, 24, White, 20, 66, W - 40, 40, { Name = "Esperando" })
local waitingNote = text(panel, "Cuando empiece una pelea en este ring podrás mandar porras", 15, Color3.fromRGB(190, 198, 214), 20, 108, W - 40, 24, { Name = "Nota" })
-- Aviso corto (errores de compra, «Esperando…»): va suelto en la pantalla, justo encima de lo que se ve abajo.
note = text(gui, "", 16, Tone.Oro, 0, 0, 420, 28, { Name = "Aviso", Visible = false, AnchorPoint = Vector2.new(0.5, 1) })

---------------------------------------------------------------- celular: botón APOYAR compacto
-- En celular el panel grande tapaba la parte de abajo. Queda un botón chico «APOYAR» (y PUESTO); al tocarlo se
-- abre la ventanita con rojo/azul y las 3 porras, que se cierra sola después de comprar o a los 5 s.
-- Para levantarse en celular está el botón de saltar de Roblox.
local CW2, CH2 = 304, 62
local compact = Instance.new("Frame")
compact.Name, compact.AnchorPoint, compact.Size, compact.Visible = "ApoyoCompacto", Vector2.new(0.5, 1), UDim2.fromOffset(CW2, CH2), false
compact.BackgroundTransparency, compact.Position, compact.Parent = 1, UDim2.new(0.5, 0, 1, -8), gui
Kit.FitScale(compact, CW2, CH2, 1.3, 40, 200)
local cheer = button(compact, "Apoyar", "Oro", 0, 2, 188, 58, 0.5)
productImage(cheer, "PorraAplausos", 52, UDim2.fromOffset(34, 29), "Robux", 5)
local cheerText = text(cheer, "APOYAR", 22, White, 64, 12, 116, 34, { Name = "Texto", ZIndex = 5, TextScaled = true })
local cheerLimit = Instance.new("UITextSizeConstraint")
cheerLimit.MaxTextSize, cheerLimit.Parent = 22, cheerText
local compactStand = button(compact, "Puesto", "Naranja", 198, 10, 106, 44)
text(compactStand, "PUESTO", 17, White, 0, 0, 106, 44, { ZIndex = 5 })
local popup = Instance.new("Frame")
popup.Name, popup.AnchorPoint, popup.Size, popup.Visible = "ApoyoAbierto", Vector2.new(0.5, 1), UDim2.fromOffset(W, 132), false
-- Abierta va pegada abajo, en el lugar del botón (más arriba tapaba al personaje).
popup.Position, popup.Parent = UDim2.new(0.5, 0, 1, -6), gui
Kit.Skin(popup, "VidrioOro", { Cut = 16, Glow = 0.45 })
Kit.FitScale(popup, W, 132, 1.3, 40, 200)
local popupUntil = 0
local function closePopup() popup.Visible = false end
local popupClose = button(popup, "Cerrar", "Rojo", W - 42, 10, 30, 30)
popupClose.ZIndex = 6
Kit.Sprite(popupClose, "Equis", UDim2.fromScale(0.58, 0.58), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 7 })
popupClose.Activated:Connect(closePopup)
local function touchPopup() popupUntil = os.clock() + (E.PhoneAutoCloseSeconds or 5) end

---------------------------------------------------------------- transmisión (PC y tablet): barra chica de porras
-- 2027-01-02: viendo la tele (atributo TransmisionTV, lo pone Transmision.client) el panel grande tapaba a los
-- peleadores. Queda una barra chica pegada abajo con las 3 porras y su precio; a los 4 s sin tocarla se encoge al
-- botón APOYAR (+ PUESTO) y se abre otra vez al tocarlo o al pasar el mouse. «¿A quién apoyas?» sale al tocar una
-- porra, como paso antes de mandarla. En celular sigue el botón APOYAR con su ventanita.
local BW, BH = 590, 82
local tvBar = Instance.new("Frame")
tvBar.Name, tvBar.AnchorPoint, tvBar.Size, tvBar.Visible = "BarraTV", Vector2.new(0.5, 1), UDim2.fromOffset(BW, BH), false
tvBar.Position, tvBar.Parent = UDim2.new(0.5, 0, 1, -8), gui
Kit.Skin(tvBar, "VidrioOro", { Cut = 14, Glow = 0.35 })
Kit.FitScale(tvBar, BW, BH, 1.3, 40, 200)
local tvPorras = {}
for i, key in ipairs(M.Porras or { "PorraAplausos", "PorraConfeti", "PorraOro" }) do
	local product = M.Products[key]
	local b = button(tvBar, key, ({ "Azul", "Morado", "Oro" })[i] or "Verde", 14 + (i - 1) * 190, 8, 180, 66, 0.4)
	productImage(b, key, 58, UDim2.fromOffset(34, 33), "Robux", 5)
	local name = text(b, product.Name, 16, White, 64, 5, 110, 30, { Name = "Nombre", ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 17, 9, name
	Kit.Medal(b, "Robux", 24, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(80, 48), ZIndex = 5 })
	text(b, tostring(product.Robux), 22, White, 108, 34, 60, 28, { Name = "Precio", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
	tvPorras[key] = b
end
-- Paso «¿A quién apoyas?» (encima de la barra).
local AW, AH = 590, 96
local tvAsk = Instance.new("Frame")
tvAsk.Name, tvAsk.AnchorPoint, tvAsk.Size, tvAsk.Visible = "ElegirLado", Vector2.new(0.5, 1), UDim2.fromOffset(AW, AH), false
tvAsk.Position, tvAsk.Parent = UDim2.new(0.5, 0, 1, -8 - BH - 8), gui
Kit.Skin(tvAsk, "VidrioOro", { Cut = 14, Glow = 0.45 })
Kit.FitScale(tvAsk, AW, AH, 1.3, 40, 200)
local askTitle = text(tvAsk, E.Texts.Support, 17, Tone.Oro, 16, 6, AW - 32, 24, { Name = "Pregunta" })
local askSides = {}
for i, side in ipairs({ "Azul", "Rojo", "Ring" }) do
	local b = button(tvAsk, side, side == "Ring" and "Naranja" or side, 16 + (i - 1) * 190, 36, 178, 48)
	local label = text(b, side == "Ring" and E.Texts.Anyone or side, 17, White, 8, 4, 162, 40, { Name = "Nombre", ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 17, 8, label
	askSides[side] = { Button = b, Label = label }
end
local tvUntil, tvPending = 0, nil
local function tvTouch(seconds) tvUntil = math.max(tvUntil, os.clock() + (seconds or 4)) end
local function tvWatching() return player:GetAttribute("TransmisionTV") == true and not Kit.IsPhone() end
local function tvChoose(key, seconds)
	tvPending = key
	askTitle.Text = E.Texts.Support .. " · " .. Kit.Upper(M.Products[key].Name)
	tvAsk.Visible = true
	Kit.Pop(tvAsk, 0.85)
	tvTouch(seconds or 8)
end
for key, b in pairs(tvPorras) do
	b.Activated:Connect(function() tvChoose(key) end)
end
tvBar.MouseEnter:Connect(function() tvTouch(4) end)
tvAsk.MouseEnter:Connect(function() tvTouch(6) end)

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
		touchPopup()
	end)
end
for key, b in pairs(porras) do
	b.Activated:Connect(function()
		if not watching then return end
		local result = ask("Producto", key, { Ring = watching, Lado = chosen })
		-- En celular la ventanita se cierra sola al comprar.
		if result and result.Prompted then closePopup() end
	end)
end
for side, s2 in pairs(askSides) do
	s2.Button.Activated:Connect(function()
		local key = tvPending
		if not watching or not key then return end
		tvPending, tvAsk.Visible = nil, false
		local result = ask("Producto", key, { Ring = watching, Lado = side ~= "Ring" and side or nil })
		if result and result.Prompted then tvUntil = 0 end -- comprado (o en la ventana de Roblox): la barra se encoge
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
	-- Con la cámara de transmisión (Transmision.client) la cámara ya es la de la tele.
	if not E.CameraOnSit or (E.TV and E.TV.Enabled) or not camera or typeof(center) ~= "Vector3" then return end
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
local SW, SH = 660, 482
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
local CW, CH = 196, 176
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
	-- 2026-12-28: la imagen del producto (la misma de la tienda de Roblox), grande arriba.
	productImage(card, item.Product or item.Pass, 84, UDim2.fromOffset(CW / 2, 48), icon, 13)
	text(card, name, 17, White, 6, 90, CW - 12, 22, { Name = "Nombre", ZIndex = 13, TextTruncate = Enum.TextTruncate.AtEnd })
	text(card, detail, 13, Tone[rarity] or Tone.Oro, 6, 111, CW - 12, 18, { Name = "Detalle", ZIndex = 13 })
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
	standBack.Visible, panel.Visible, compact.Visible, popup.Visible = true, false, false, false
	Kit.Pop(stand, 0.9)
end
standButton.Activated:Connect(openStand)
compactStand.Activated:Connect(openStand)
local function openPopup()
	if not Kit.IsPhone() then
		-- En PC y tablet las porras están en el panel; viendo la tele, APOYAR abre la barra chica.
		if tvWatching() then tvTouch(4) end
		return
	end
	if popup.Visible then closePopup() return end
	if not watching or not fightIn(watching) then say(E.Texts.Waiting) return end
	touchPopup()
	popup.Visible = true
	Kit.Pop(popup, 0.85)
end
cheer.Activated:Connect(openPopup)
cheer.MouseEnter:Connect(function() if tvWatching() then tvTouch(4) end end)
-- Pruebas en Studio (revisar_ui y capturas): abre la ventanita de APOYAR como si la tocaras.
if RunService:IsStudio() then
	local probe = Instance.new("BindableEvent")
	probe.Name, probe.Parent = "AbrirApoyoPrueba", gui
	-- En la tele (PC y tablet) abre la barra chica; con porra (p. ej. "PorraGrito") también el paso «¿A quién apoyas?».
	probe.Event:Connect(function(seconds, porra)
		openPopup()
		popupUntil = os.clock() + (seconds or 5)
		if tvWatching() then
			tvTouch(seconds or 5)
			if porra and M.Products[porra] then tvChoose(porra, seconds) end
		end
	end)
end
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
local tvWasOn = false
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
	local tvNow = player:GetAttribute("TransmisionTV") == true
	if tvNow and not tvWasOn then tvTouch(4) end -- al sentarte se ve abierta 4 s y luego se encoge
	tvWasOn = tvNow
	if ring ~= watching then
		watching = ring
		chosen = nil
		paintSides()
		if not ring then standBack.Visible = false end
	end
	-- Con la ventana del puesto abierta el panel se esconde (en celular se enciman).
	-- En celular: botón chico APOYAR (y la ventanita de porras) en vez del panel grande.
	local phone = Kit.IsPhone()
	-- En la cámara lenta del KO de la transmisión (TransmisionCine) el panel se esconde un momento.
	local shown = ring ~= nil and not standBack.Visible and not player:GetAttribute("TransmisionCine")
	local tv = shown and tvWatching()
	local fightNow = ring ~= nil and fightIn(ring) ~= nil
	local barOpen = tv and fightNow and os.clock() < tvUntil
	if not barOpen then tvPending = nil end
	panel.Visible = shown and not phone and not tv
	tvBar.Visible = barOpen
	tvAsk.Visible = barOpen and tvPending ~= nil
	compact.Visible = shown and ((phone and not popup.Visible) or (tv and not barOpen))
	if not (shown and phone) or os.clock() > popupUntil then popup.Visible = false end
	-- Las porras viven en el panel (PC/tablet) o en la ventanita (celular); el aviso, encima de lo que se ve.
	local home = phone and popup or panel
	if live.Parent ~= home then live.Parent = home end
	live.Position = UDim2.fromOffset(0, phone and 6 or 50)
	local above = phone and (popup.Visible and popup or compact) or tv and (tvAsk.Visible and tvAsk or barOpen and tvBar or compact) or panel
	note.Position = UDim2.fromOffset(above.AbsolutePosition.X + above.AbsoluteSize.X / 2, above.AbsolutePosition.Y - 6)
	-- Al sentarte, la cámara mira al ring una vez.
	local seat = humanoid and humanoid.SeatPart
	if seat ~= lastSeat then
		lastSeat = seat
		if seat and seat:GetAttribute("RingEspectador") then faceRing(seat) end
	end
	if not ring then return end
	title.Text = "RING " .. ring .. " · ESPECTADORES"
	-- Viendo la transmisión, LEVANTARSE está arriba junto a CÁMARA (Transmision.client).
	local seated = seat ~= nil and seat:GetAttribute("RingEspectador") ~= nil and not player:GetAttribute("TransmisionTV")
	upButton.Visible = seated
	standButton.Position = UDim2.fromOffset(seated and 360 or 486, 10)
	local f = fightIn(ring)
	live.Visible = f ~= nil
	if not f then popup.Visible = false end
	cheerText.Text = f and "APOYAR" or "ESPERANDO"
	cheerText.TextColor3 = f and White or Color3.fromRGB(200, 204, 214)
	waiting.Visible, waitingNote.Visible = f == nil, f == nil
	if f then
		sides.Azul.Label.Text = f.Azul
		sides.Rojo.Label.Text = f.Rojo
		askSides.Azul.Label.Text = f.Azul
		askSides.Rojo.Label.Text = f.Rojo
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
