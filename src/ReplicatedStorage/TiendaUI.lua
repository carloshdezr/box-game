-- Pestañas OFERTAS, PASES y TEMPORADA de la tienda (2026-12-18). Las dibuja Crates.client dentro de la misma
-- ventana (estilo actual: marcos, botones de metal y letra de UIKit). Solo muestra y pide: el servidor
-- (MonetizationService) decide y entrega. IDs en 0 → «PRÓXIMAMENTE».
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local M = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Monetizacion"))
local Cosmetics = require(ReplicatedStorage.Config:WaitForChild("Cosmetics"))
local UI, Tone = Kit.Colors, Kit.Tone
local White = Color3.new(1, 1, 1)
local Center = Vector2.new(0.5, 0.5)
local player = Players.LocalPlayer
local ShopFunction = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Tienda")

local T = {}

---------------------------------------------------------------- piezas
local function now() return workspace:GetServerTimeNow() end
local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	local d, h, m = math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600), math.floor(seconds % 3600 / 60)
	if d > 0 then return string.format("%d d %d h", d, h) end
	if h > 0 then return string.format("%d h %d min", h, m) end
	return string.format("%d:%02d", m, seconds % 60)
end
T.Clock = clock
local function list(attr)
	local out = {}
	for v in tostring(player:GetAttribute(attr) or ""):gmatch("[^,]+") do table.insert(out, tonumber(v)) end
	return out
end

-- Pide una compra al servidor; ctx.say muestra el motivo si no se puede.
local function ask(ctx, action, key, extra)
	local ok, result = pcall(function() return ShopFunction:InvokeServer(action, key, extra) end)
	if not ok or not result then ctx.say("No se pudo, intenta otra vez") return nil end
	if result.Error then ctx.say(result.Error) return nil end
	return result
end

-- Botón de precio en Robux. state: nil = se puede comprar; "soon" = PRÓXIMAMENTE; texto = apagado con ese texto.
local function priceButton(ctx, parent, x, y, w, h, robux, state, onClick, color)
	local b = ctx.new("TextButton", { Name = "Comprar", Text = "", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 4 }, parent)
	Kit.Button(b, color or "Verde", { Cut = h * 0.22, Glow = state and 0 or 0.55 })
	if state == "soon" then
		Kit.Disable(b, true)
		ctx.text(b, "PRÓXIMAMENTE", h * 0.32, Tone.Oro, 0, h * 0.12, w, h * 0.4, { ZIndex = 5 })
		ctx.text(b, robux .. " Robux", h * 0.24, UI.Muted, 0, h * 0.54, w, h * 0.32, { ZIndex = 5 })
	elseif state then
		Kit.Disable(b, true)
		ctx.text(b, state, h * 0.36, White, 0, 0, w, h, { ZIndex = 5 })
	else
		local icon = h * 0.6
		Kit.Sprite(b, "Robux", icon, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -w * 0.22, 0.5, 0), ZIndex = 5 })
		ctx.text(b, tostring(robux), h * 0.46, White, w * 0.5 - w * 0.22 + icon + 4, 0, w * 0.45, h, { ZIndex = 5, TextXAlignment = Enum.TextXAlignment.Left })
	end
	b.Activated:Connect(function()
		if state then
			ctx.say(state == "soon" and "Muy pronto a la venta" or state)
			Kit.Pop(b, 0.92)
		else
			onClick()
		end
	end)
	return b
end
T.PriceButton = priceButton

-- Columna de secciones con tarjetas en fila. En celular la columna se desliza.
local function sections(ctx, canvas, phone, specs)
	local x, y, w, h = phone and 20 or 40, phone and 56 or 112, phone and 834 or 1520, phone and 340 or 772
	local scroll = ctx.new("ScrollingFrame", { Name = "Secciones", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = phone and 4 or 8,
		ScrollBarImageColor3 = Tone.Oro, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, canvas)
	local top = 0
	for _, section in ipairs(specs) do
		ctx.text(scroll, section.Title, phone and 14 or 22, Tone.Oro, 4, top, w - 8, phone and 18 or 28, { TextXAlignment = Enum.TextXAlignment.Left })
		if section.Note then
			ctx.text(scroll, section.Note, phone and 11 or 15, UI.Muted, 4, top + (phone and 2 or 4), w - 18, phone and 16 or 22, { TextXAlignment = Enum.TextXAlignment.Right })
		end
		top += phone and 22 or 34
		local n, gap = #section.Cards, phone and 10 or 20
		local cw, ch = (w - 16 - gap * (n - 1)) / n, phone and section.PhoneHeight or section.Height
		for i, draw in ipairs(section.Cards) do
			local card = ctx.box(scroll, 4 + (i - 1) * (cw + gap), top + 4, cw, ch)
			draw(card, cw, ch)
		end
		top += ch + (phone and 14 or 20)
	end
	ctx.box(scroll, 0, top, 1, 1) -- fondo de la columna
	return scroll
end

-- Fondo de ring (2026-12-19, mismo estilo que las tarjetas de CAJAS): luz del color de la tarjeta, cuerdas azul/roja
-- con postes, lona oscura abajo y focos en las esquinas. Va detrás de todo (ZIndex 1-2).
local function ring(ctx, frame, color, strength, ropes)
	strength = strength or 1
	-- Dentro del marco (sin recortar: el marco dibuja su brillo por fuera).
	local inner = ctx.new("Frame", { Name = "Ring", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromScale(0.035, 0.04), Size = UDim2.fromScale(0.93, 0.92), ZIndex = 2 }, frame)
	local function piece(x, y, w, h, c, t)
		return ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = c, BackgroundTransparency = t or 0, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), ZIndex = 2 }, inner)
	end
	Kit.Sprite(inner, "Radial", UDim2.fromScale(1.2, 1.3), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.34), ImageColor3 = color, ImageTransparency = 1 - 0.55 * strength, ZIndex = 2 })
	if ropes ~= false then
		for _, y in ipairs({ 0.28, 0.36, 0.44 }) do
			piece(0, y, 0.5, 0.012, Color3.fromRGB(54, 98, 190), 0.6)
			piece(0.5, y, 0.5, 0.012, Color3.fromRGB(200, 52, 60), 0.6)
		end
	end
	for _, sx in ipairs({ 0.1, 0.9 }) do
		Kit.Sprite(inner, "Radial", UDim2.fromScale(0.3, 0.34), { AnchorPoint = Center, Position = UDim2.fromScale(sx, 0.06), ImageColor3 = color:Lerp(White, 0.6), ImageTransparency = 1 - 0.4 * strength, ZIndex = 2 })
	end
end

-- Tarjeta: ícono a la izquierda, nombre y descripción, botón abajo.
local function card(ctx, frame, w, h, skin, icon, name, desc, phone)
	Kit.Skin(frame, "Marco" .. skin, { Cut = math.clamp(w * 0.06, 10, 20), Glow = 0.45 })
	ring(ctx, frame, Tone[skin] or Tone.Oro, 0.8, false)
	local s = math.min(h * 0.5, w * 0.3)
	local holder = ctx.box(frame, w * 0.05, h * 0.08, s, s)
	if type(icon) == "function" then icon(holder, s) else Kit.Sprite(holder, icon, s, { ZIndex = 3 }) end
	local tx = w * 0.05 + s + w * 0.04
	ctx.text(frame, name, phone and 14 or 24, White, tx, h * 0.08, w - tx - w * 0.04, h * 0.18, { TextXAlignment = Enum.TextXAlignment.Left })
	local d = ctx.text(frame, desc or "", phone and 12 or 18, UI.Muted, tx, h * 0.27, w - tx - w * 0.04, h * 0.22,
		{ TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true })
	return d
end

local function stateOf(product, extra)
	if (product.ProductId or 0) == 0 then return "soon" end
	return extra
end

---------------------------------------------------------------- OFERTAS
local selector -- panel para elegir título y color
local function titleSelector(ctx, canvas, phone)
	if selector then selector:Destroy() end
	local W, H = phone and 874 or 1600, phone and 402 or 900
	selector = ctx.new("TextButton", { Name = "ElegirTitulo", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(3, 5, 10), BackgroundTransparency = 0.25,
		BorderSizePixel = 0, Size = UDim2.fromOffset(W, H), ZIndex = 20 }, canvas)
	local pw, ph = phone and 760 or 1100, phone and 340 or 700
	local panel = ctx.box(selector, (W - pw) / 2, (H - ph) / 2, pw, ph, { ZIndex = 21 })
	Kit.Skin(panel, "MarcoOro", { Cut = phone and 14 or 22, Glow = 0.6 })
	local k = phone and 0.5 or 1
	local chosenTitle = 0
	for i, t in ipairs(M.Titles) do if t == player:GetAttribute("Titulo") then chosenTitle = i end end
	local chosenColor = player:GetAttribute("ColorNombre") or "blanco"
	ctx.text(panel, "TÍTULO Y COLOR DEL NOMBRE", 34 * k + 4, Tone.Oro, 0, 24 * k, pw, 44 * k, { ZIndex = 22 })
	local preview = ctx.text(panel, "", 30 * k + 4, White, 0, 80 * k, pw, 40 * k, { ZIndex = 22 })
	local previewTitle = ctx.text(panel, "", 20 * k + 3, Tone.Oro, 0, 124 * k, pw, 28 * k, { ZIndex = 22 })
	local buttons, swatches = {}, {}
	local function refresh()
		local color = M.NameColors[1].Color
		for _, c in ipairs(M.NameColors) do if c.Id == chosenColor then color = c.Color end end
		preview.Text, preview.TextColor3 = player.DisplayName, player:GetAttribute("PaseVIP") and M.VIPColor or color
		previewTitle.Text = chosenTitle > 0 and Kit.Upper(M.Titles[chosenTitle]) or "(sin título)"
		for i, b in pairs(buttons) do Kit.SetSkin(b, i == chosenTitle and "BotonNaranja" or "VidrioAcero", i == chosenTitle and 0.5 or 0) end
		for id, s in pairs(swatches) do s.Size = UDim2.fromOffset((id == chosenColor and 62 or 50) * k + 8, (id == chosenColor and 62 or 50) * k + 8) end
	end
	local options = { [0] = "SIN TÍTULO" }
	for i, t in ipairs(M.Titles) do options[i] = Kit.Upper(t) end
	local cols, bw, bh = 3, phone and 230 or 330, phone and 30 or 56
	for i = 0, #M.Titles do
		local col, row = i % cols, math.floor(i / cols)
		local b = ctx.new("TextButton", { Text = options[i], TextSize = phone and 12 or 20, ZIndex = 23,
			Position = UDim2.fromOffset((pw - cols * bw - (cols - 1) * 12) / 2 + col * (bw + 12), (phone and 120 or 170) + row * (bh + (phone and 6 or 12))), Size = UDim2.fromOffset(bw, bh) }, panel)
		Kit.Button(b, "Acero", { Cut = bh * 0.2, NoHover = true })
		buttons[i] = b
		b.Activated:Connect(function() chosenTitle = i refresh() end)
	end
	local cy = phone and 236 or 400
	if player:GetAttribute("PaseVIP") then
		ctx.text(panel, "Con VIP tu nombre va en dorado", 18 * k + 4, Tone.Oro, 0, cy + 10 * k, pw, 30 * k, { ZIndex = 22 })
	else
		for i, c in ipairs(M.NameColors) do
			local s = ctx.new("TextButton", { Text = "", AnchorPoint = Center, BackgroundColor3 = c.Color, AutoButtonColor = false, ZIndex = 23,
				Position = UDim2.fromOffset(pw / 2 + (i - (#M.NameColors + 1) / 2) * (phone and 44 or 84), cy + 30 * k) }, panel)
			Kit.Corner(s, 1000)
			Kit.Stroke(s, Color3.fromRGB(20, 22, 30), 3)
			swatches[c.Id] = s
			s.Activated:Connect(function() chosenColor = c.Id refresh() end)
		end
	end
	local save = ctx.new("TextButton", { Text = "GUARDAR", TextSize = phone and 16 or 26, ZIndex = 23, Position = UDim2.fromOffset(pw / 2 + 10, ph - (phone and 54 or 100)), Size = UDim2.fromOffset(phone and 180 or 280, phone and 40 or 70) }, panel)
	Kit.Button(save, "Verde", { Cut = 12, Glow = 0.6 })
	local cancel = ctx.new("TextButton", { Text = "CERRAR", TextSize = phone and 16 or 26, ZIndex = 23, Position = UDim2.fromOffset(pw / 2 - 10 - (phone and 180 or 280), ph - (phone and 54 or 100)), Size = UDim2.fromOffset(phone and 180 or 280, phone and 40 or 70) }, panel)
	Kit.Button(cancel, "Acero", { Cut = 12 })
	cancel.Activated:Connect(function() selector:Destroy() selector = nil end)
	save.Activated:Connect(function()
		if ask(ctx, "Titulo", chosenTitle, chosenColor) then
			ctx.say("¡Guardado! Así te ven los demás")
			selector:Destroy()
			selector = nil
		end
	end)
	refresh()
	Kit.Pop(panel, 0.94)
end

function T.Ofertas(ctx, canvas, phone)
	local timers = {}
	local function boostCard(key)
		local product = M.Products[key]
		return function(frame, w, h)
			card(ctx, frame, w, h, product.Color == "Oro" and "Oro" or "Acero", product.Icon, product.Name, product.Desc, phone)
			local timer = ctx.text(frame, "", phone and 11 or 16, Tone.Verde, w * 0.05, h * 0.5, w * 0.9, h * 0.11, { TextXAlignment = Enum.TextXAlignment.Left })
			local permanent = product.Boost == "Monedas" and player:GetAttribute("PaseMonedasX2") == true
			local bh = phone and 34 or 54
			priceButton(ctx, frame, w * 0.05, h - bh - h * 0.07, w * 0.9, bh, product.Robux, stateOf(product, permanent and "x2 PARA SIEMPRE"),
				function() ask(ctx, "Producto", key) end)
			table.insert(timers, function()
				local left = (player:GetAttribute(product.Boost == "Monedas" and "BoostMonedasHasta" or "BoostEntrenoHasta") or 0) - now()
				timer.Text = left > 0 and ("ACTIVO · quedan " .. clock(left) .. (permanent and "" or " · compra otro y se suma")) or ""
			end)
		end
	end
	local function titleCard(frame, w, h)
		local product = M.Products.TituloColor
		local unlocked = player:GetAttribute("TituloDesbloqueado") == true or player:GetAttribute("PaseVIP") == true
		local current = player:GetAttribute("Titulo")
		card(ctx, frame, w, h, "Mitico", "Corona", product.Name, unlocked and ("Ahora: " .. (current and ("«" .. current .. "»") or "sin título")) or product.Desc, phone)
		local bh = phone and 34 or 54
		if unlocked then
			local b = ctx.new("TextButton", { Text = "ELEGIR", TextSize = phone and 15 or 24, Position = UDim2.fromOffset(w * 0.05, h - bh - h * 0.07), Size = UDim2.fromOffset(w * 0.9, bh), ZIndex = 4 }, frame)
			Kit.Button(b, "Naranja", { Cut = bh * 0.22, Glow = 0.55 })
			b.Activated:Connect(function() titleSelector(ctx, canvas, phone) end)
		else
			priceButton(ctx, frame, w * 0.05, h - bh - h * 0.07, w * 0.9, bh, product.Robux, stateOf(product), function() ask(ctx, "Producto", "TituloColor") end)
		end
	end
	local function porraCard(key)
		local product = M.Products[key]
		return function(frame, w, h)
			card(ctx, frame, w, h, product.Color == "Oro" and "Oro" or product.Color == "Morado" and "Epico" or "Raro", product.Icon, product.Name, product.Desc, phone)
			local bh = phone and 32 or 50
			priceButton(ctx, frame, w * 0.05, h - bh - h * 0.07, w * 0.9, bh, product.Robux, stateOf(product), function() ask(ctx, "Producto", key) end, "Azul")
		end
	end
	local function festejoCard(key)
		local product = M.Products[key]
		local item = Cosmetics.Item("Festejo", product.Item)
		return function(frame, w, h)
			Kit.Skin(frame, "Marco" .. item.Rarity, { Cut = math.clamp(w * 0.07, 10, 20), Glow = 0.5 })
			ring(ctx, frame, Tone[item.Rarity] or Tone.Oro, 0.9)
			local s = h * 0.52
			ctx.itemIcon(frame, "Festejo", item, (w - s) / 2, h * 0.03, s, s, {})
			ctx.text(frame, item.Name, phone and 12 or 19, White, w * 0.05, h * 0.56, w * 0.9, h * 0.12)
			ctx.text(frame, Kit.Upper(Cosmetics.Rarities[item.Rarity].Name), phone and 10 or 14, Tone[item.Rarity], w * 0.05, h * 0.67, w * 0.9, h * 0.08)
			local has = ctx.owned().Festejo[item.Id]
			local bh = phone and 30 or 48
			priceButton(ctx, frame, w * 0.08, h - bh - h * 0.05, w * 0.84, bh, product.Robux, has and "YA LO TIENES" or stateOf(product), function() ask(ctx, "Producto", key) end)
		end
	end
	local boostCards = {}
	for _, key in ipairs(M.Boosts) do table.insert(boostCards, boostCard(key)) end
	table.insert(boostCards, titleCard)
	local porras, festejos = {}, {}
	for _, key in ipairs(M.Porras) do table.insert(porras, porraCard(key)) end
	for _, key in ipairs(M.Festejos) do table.insert(festejos, festejoCard(key)) end
	sections(ctx, canvas, phone, {
		{ Title = "IMPULSOS Y TU NOMBRE", Note = "Cosméticos y comodidad: nada te hace pegar más fuerte", Cards = boostCards, Height = 184, PhoneHeight = 132 },
		{ Title = "PORRAS PARA EL RING", Note = "Se ven sobre la pelea más cercana", Cards = porras, Height = 150, PhoneHeight = 116 },
		{ Title = "FESTEJOS SIN AZAR", Note = "El festejo exacto que quieres", Cards = festejos, Height = 222, PhoneHeight = 156 },
	})
	local connection, last
	connection = RunService.Heartbeat:Connect(function()
		if not canvas.Parent then connection:Disconnect() return end
		if not canvas.Parent.Visible then return end
		local second = math.floor(now())
		if second == last then return end
		last = second
		for _, f in ipairs(timers) do f() end
	end)
end

---------------------------------------------------------------- PASES
function T.Pases(ctx, canvas, phone)
	local W = phone and 874 or 1600
	local cw, ch, top = phone and 392 or 620, phone and 320 or 720, phone and 62 or 128
	local gap = phone and 22 or 60
	for i, key in ipairs(M.PassOrder) do
		local pass = M.Passes[key]
		local owns = player:GetAttribute("Pase" .. key) == true
		local frame = ctx.box(canvas, (W - 2 * cw - gap) / 2 + (i - 1) * (cw + gap), top, cw, ch, { Name = "Pase_" .. key })
		Kit.Skin(frame, key == "VIP" and "MarcoOro" or "MarcoAcero", { Cut = phone and 16 or 26, Glow = key == "VIP" and 0.9 or 0.5 })
		ring(ctx, frame, key == "VIP" and Tone.Oro or Tone.Verde, 1, false)
		local k = phone and 0.5 or 1
		Kit.Sprite(frame, "Radial", 300 * k, { AnchorPoint = Center, Position = UDim2.fromOffset(cw / 2, 120 * k), ImageColor3 = key == "VIP" and Tone.Oro or Tone.Verde, ImageTransparency = 0.6 })
		if key == "VIP" then
			Kit.Sprite(frame, "Corona", 150 * k, { AnchorPoint = Center, Position = UDim2.fromOffset(cw / 2, 118 * k), ZIndex = 3 })
		else
			Kit.Sprite(frame, "Moneda", 130 * k, { AnchorPoint = Center, Position = UDim2.fromOffset(cw / 2 - 30 * k, 118 * k), ZIndex = 3 })
			ctx.text(frame, "x2", 64 * k, Tone.Verde, cw / 2 + 10 * k, 80 * k, 120 * k, 80 * k, { ZIndex = 4 })
		end
		ctx.text(frame, pass.Name, (key == "VIP" and 44 or 32) * k + 2, key == "VIP" and Tone.Oro or White, 20 * k, 210 * k, cw - 40 * k, 52 * k)
		for j, perk in ipairs(pass.Perks) do
			local y = (phone and 268 + (j - 1) * 48 or 290 + (j - 1) * 58) * k
			Kit.Sprite(frame, "Palomita", 40 * k, { Position = UDim2.fromOffset(70 * k, y), ZIndex = 3 })
			ctx.text(frame, perk, 26 * k + 3, White, 124 * k, y, cw - 160 * k, 40 * k, { TextXAlignment = Enum.TextXAlignment.Left })
		end
		local bh, bw = phone and 44 or 80, cw * 0.7
		if key == "VIP" and owns then
			local b = ctx.new("TextButton", { Text = "IR A LA SALA VIP", TextSize = phone and 15 or 26, Position = UDim2.fromOffset((cw - bw) / 2, ch - bh - 30 * k), Size = UDim2.fromOffset(bw, bh), ZIndex = 4 }, frame)
			Kit.Button(b, "Oro", { Cut = bh * 0.22, Glow = 0.7 })
			b.Activated:Connect(function()
				if ask(ctx, "SalaVIP") then ctx.close() end
			end)
		else
			priceButton(ctx, frame, (cw - bw) / 2, ch - bh - 30 * k, bw, bh, pass.Robux, (pass.GamePassId or 0) == 0 and "soon" or owns and "¡YA LO TIENES!" or nil,
				function() ask(ctx, "Pase", key) end, key == "VIP" and "Oro" or "Verde")
		end
	end
end

---------------------------------------------------------------- TEMPORADA
local function rewardView(ctx, parent, reward, w, h, phone)
	if reward.Monedas then
		Kit.Sprite(parent, "Moneda", h * 0.46, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, h * 0.1), ZIndex = 4 })
		ctx.text(parent, tostring(reward.Monedas), phone and 13 or 22, Tone.Oro, 0, h * 0.6, w, h * 0.22, { ZIndex = 4 })
	elseif reward.Titulo then
		Kit.Sprite(parent, "Corona", h * 0.46, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.1), ZIndex = 4 })
		ctx.text(parent, "TÍTULO", phone and 12 or 19, Tone.Oro, 0, h * 0.62, w, h * 0.2, { ZIndex = 4 })
	elseif reward.Caja then
		Kit.Sprite(parent, "CajaBasica", h * 0.56, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, h * 0.06), ZIndex = 4 })
		ctx.text(parent, "CAJA", phone and 12 or 19, White, 0, h * 0.62, w, h * 0.2, { ZIndex = 4 })
	elseif reward.Item then
		local item = Cosmetics.Item(reward.Item[1], reward.Item[2])
		if item then
			local s = h * 0.6
			ctx.itemIcon(parent, reward.Item[1], item, (w - s) / 2, h * 0.04, s, s, {})
			ctx.text(parent, item.Name, phone and 10 or 15, Tone[item.Rarity], w * 0.04, h * 0.64, w * 0.92, h * 0.2, { ZIndex = 4 })
		end
	end
end

function T.Temporada(ctx, canvas, phone)
	local S = M.Season
	local W = phone and 874 or 1600
	local k = phone and 0.52 or 1
	local xp = player:GetAttribute("TemporadaXP") or 0
	local level = M.LevelOf(xp)
	local premium = player:GetAttribute("TemporadaPremium") == true
	local active = M.SeasonActive(now())
	-- Encabezado: nombre, cuenta regresiva, nivel y barra de XP, botón premium.
	local head = ctx.box(canvas, phone and 20 or 40, phone and 58 or 116, W - (phone and 40 or 80), phone and 54 or 104)
	Kit.Skin(head, "VidrioOro", { Cut = phone and 10 or 16, Glow = 0.4 })
	local hw = W - (phone and 40 or 80)
	ctx.text(head, S.Name .. " · " .. S.Theme, phone and 15 or 30, Tone.Oro, 16 * k, 8 * k, 640 * k, 40 * k, { TextXAlignment = Enum.TextXAlignment.Left })
	local countdown = ctx.text(head, "", phone and 13 or 18, UI.Muted, 16 * k, 52 * k, 640 * k, 26 * k, { TextXAlignment = Enum.TextXAlignment.Left })
	local badge = ctx.box(head, 690 * k, 10 * k, 120 * k, 84 * k)
	Kit.Skin(badge, "MarcoLegendario", { Cut = 12 * k, Glow = 0.6 })
	ctx.text(badge, "NIVEL", 16 * k + 3, UI.Muted, 0, 6 * k, 120 * k, 20 * k)
	ctx.text(badge, tostring(math.min(S.Levels, level + 1)), 44 * k + 4, White, 0, 26 * k, 120 * k, 50 * k)
	local into = level >= S.Levels and S.XPPerLevel or xp - level * S.XPPerLevel
	local back = ctx.box(head, 840 * k, 26 * k, 300 * k, 28 * k)
	local fill = Instance.new("Frame")
	local bar = Kit.Bar(back, fill, Tone.Verde, { Segments = 8 })
	Kit.SetBar(bar, into / S.XPPerLevel)
	ctx.text(head, level >= S.Levels and "¡NIVEL MÁXIMO!" or (into .. " / " .. S.XPPerLevel .. " XP"), 16 * k + 3, White, 840 * k, 58 * k, 300 * k, 26 * k)
	local bh = 58 * k
	local pb = (premium and "¡PREMIUM ACTIVO!") or (not active and "TEMPORADA CERRADA") or nil
	local premiumProduct = M.Products.PaseTemporada
	priceButton(ctx, head, hw - 300 * k - 16 * k, 34 * k, 300 * k, bh, premiumProduct.Robux, pb or stateOf(premiumProduct),
		function() ask(ctx, "Producto", "PaseTemporada") end, "Oro")
	ctx.text(head, "PASE PREMIUM: guante, aura y entrada exclusivos", 12 * k + 3, Tone.Oro, hw - 316 * k - 60 * k, 8 * k, 360 * k, 22 * k)

	-- Camino de 30 niveles: arriba gratis, abajo premium.
	local trackTop = phone and 120 or 240 -- 2026-12-19: las pestañas ya van en la fila del título
	local cellW, cellH, labelW = phone and 74 or 134, phone and 74 or 150, phone and 62 or 120
	local trackH = cellH * 2 + (phone and 30 or 50)
	for row, label in ipairs({ { "GRATIS", "Acero" }, { "PREMIUM", "Oro" } }) do
		local y = trackTop + (phone and 22 or 38) + (row - 1) * (cellH + (phone and 6 or 10))
		local tag = ctx.box(canvas, phone and 20 or 40, y, labelW, cellH)
		Kit.Skin(tag, "Marco" .. label[2], { Cut = phone and 8 or 14 })
		ctx.text(tag, label[1], phone and 12 or 21, label[2] == "Oro" and Tone.Oro or White, 2, cellH * 0.38, labelW - 4, cellH * 0.24)
	end
	local sx = (phone and 20 or 40) + labelW + (phone and 6 or 12)
	local gap = phone and 6 or 10
	local arrow = phone and 30 or 48
	local page = W - sx - (phone and 20 or 40) - arrow * 2
	cellW = (page + gap) / 10 - gap
	local stride = cellW + gap
	local track = ctx.new("ScrollingFrame", { Name = "Camino", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = phone and 4 or 8, ScrollBarImageColor3 = Tone.Oro,
		ScrollingDirection = Enum.ScrollingDirection.X, Position = UDim2.fromOffset(sx + arrow, trackTop), Size = UDim2.fromOffset(page, trackH + (phone and 8 or 14)),
		CanvasSize = UDim2.fromOffset(S.Levels * stride - gap, 0) }, canvas)
	local freeDone, paidDone = {}, {}
	for _, v in ipairs(list("TemporadaLibre")) do freeDone[v] = true end
	for _, v in ipairs(list("TemporadaPago")) do paidDone[v] = true end
	for lvl = 1, S.Levels do
		local x = (lvl - 1) * (cellW + (phone and 6 or 10))
		local reached = lvl <= level
		ctx.text(track, tostring(lvl), phone and 13 or 22, reached and Tone.Oro or UI.Muted, x, 0, cellW, phone and 18 or 30)
		for row, spec in ipairs({ { S.Free[lvl], freeDone[lvl], true }, { S.Premium[lvl], paidDone[lvl], premium } }) do
			local y = (phone and 22 or 38) + (row - 1) * (cellH + (phone and 6 or 10))
			local cell = ctx.box(track, x, y, cellW, cellH)
			local reward = spec[1]
			if reward and reward.Caja and (player:GetAttribute("CajaBasicaPermitida") == false
				or (row == 2 and player:GetAttribute("CajasPagadasPermitidas") ~= true)) then
				reward = { Monedas = S.CrateCoins }
			end
			local rarity = reward and reward.Item and Cosmetics.Item(reward.Item[1], reward.Item[2])
			Kit.Skin(cell, reward and (rarity and "Marco" .. rarity.Rarity or (row == 2 and "MarcoOro" or "MarcoAcero")) or "VidrioAcero",
				{ Cut = phone and 8 or 12, Glow = reached and reward and 0.6 or 0 })
			if reward then
				rewardView(ctx, cell, reward, cellW, cellH, phone)
				if spec[2] then
					Kit.Sprite(cell, "Palomita", cellH * 0.32, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), ZIndex = 6 })
				elseif not spec[3] then
					Kit.Sprite(cell, "Candado", cellH * 0.28, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), ZIndex = 6 })
				end
				if not reached then
					ctx.new("Frame", { BackgroundColor3 = Color3.fromRGB(4, 6, 12), BackgroundTransparency = 0.66, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, cell)
				end
			end
		end
	end
	-- Muestra el nivel actual al abrir.
	-- CanvasPosition usa píxeles de pantalla, no las unidades del lienzo con UIScale.
	local function pixels()
		return math.max(1, (track.AbsoluteCanvasSize.X - track.AbsoluteWindowSize.X) / (S.Levels - 10))
	end
	local function jump(index)
		track.CanvasPosition = Vector2.new(math.round(math.clamp(index, 0, S.Levels - 10) * pixels()), 0)
	end
	local initial = math.floor(level / 10) * 10
	if initial > 0 then
		task.defer(function() if track.Parent then jump(initial) end end)
		task.delay(.32, function()
			if track.Parent then jump(initial) end
		end)
	end
	for _, direction in { -1, 1 } do
		local button = ctx.new("TextButton", {
			Text = direction == 1 and "▶" or "◀", TextSize = phone and 18 or 28,
			BackgroundTransparency = 1, TextColor3 = Tone.Oro,
			Position = UDim2.fromOffset(direction == 1 and sx + arrow + page or sx, trackTop),
			Size = UDim2.fromOffset(arrow, trackH),
		}, canvas)
		button.Activated:Connect(function()
			jump(math.round(track.CanvasPosition.X / (pixels() * 10)) * 10 + direction * 10)
		end)
	end

	-- Misiones de hoy.
	local mTop = trackTop + trackH + (phone and 10 or 24)
	ctx.text(canvas, "MISIONES DE HOY", phone and 13 or 22, Tone.Oro, phone and 22 or 44, mTop, 400 * k + 60, phone and 16 or 28, { TextXAlignment = Enum.TextXAlignment.Left })
	local reset = ctx.text(canvas, "", phone and 11 or 16, UI.Muted, W / 2, mTop, W / 2 - (phone and 24 or 44), phone and 16 or 28, { TextXAlignment = Enum.TextXAlignment.Right })
	local ids, progress, done = list("MisionesIds"), list("MisionesProgreso"), list("MisionesHechas")
	local mh = phone and (402 - mTop - 24) or (890 - mTop - 40)
	local mw = ((W - (phone and 40 or 80)) - 2 * (phone and 10 or 20)) / 3
	for i = 1, M.MissionsPerDay do
		local mission = M.Missions[ids[i] or 0]
		local frame = ctx.box(canvas, (phone and 20 or 40) + (i - 1) * (mw + (phone and 10 or 20)), mTop + (phone and 20 or 34), mw, mh)
		Kit.Skin(frame, done[i] == 1 and "MarcoOro" or "MarcoAcero", { Cut = phone and 8 or 14, Glow = done[i] == 1 and 0.6 or 0.2 })
		if mission then
			local p = math.min(progress[i] or 0, mission.Goal)
			ctx.text(frame, string.format(mission.Text, mission.Goal), phone and 13 or 21, White, mw * 0.05, mh * 0.08, mw * 0.68, mh * 0.36,
				{ TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
			ctx.text(frame, "+" .. mission.XP .. " XP", phone and 12 or 20, Tone.Verde, mw * 0.72, mh * 0.08, mw * 0.24, mh * 0.3, { TextXAlignment = Enum.TextXAlignment.Right })
			local bback = ctx.box(frame, mw * 0.05, mh * 0.56, mw * 0.62, phone and 12 or 22)
			local bfill = Instance.new("Frame")
			Kit.SetBar(Kit.Bar(bback, bfill, done[i] == 1 and Tone.Oro or Tone.Azul, { Segments = math.min(mission.Goal, 10) }), p / mission.Goal)
			ctx.text(frame, done[i] == 1 and "¡HECHA!" or (p .. " / " .. mission.Goal), phone and 11 or 18, done[i] == 1 and Tone.Oro or White, mw * 0.7, mh * 0.5, mw * 0.26, mh * 0.3,
				{ TextXAlignment = Enum.TextXAlignment.Right })
		end
	end
	local connection, last
	connection = RunService.Heartbeat:Connect(function()
		if not canvas.Parent then connection:Disconnect() return end
		if not canvas.Parent.Visible then return end
		local second = math.floor(now())
		if second == last then return end
		last = second
		local t = now()
		countdown.Text = active and ("Termina en " .. clock(S.Ends - t) .. (phone and " · Gana XP en misiones" or " · sube de nivel peleando, ganando, entrenando y con misiones"))
			or (t < S.Starts and ("Empieza en " .. clock(S.Starts - t)) or "La temporada terminó · pronto llega la siguiente")
		reset.Text = "Nuevas misiones en " .. clock(86400 - t % 86400)
	end)
end

return T
