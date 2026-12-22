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
-- La tienda se arma una vez y cada pestaña es una página que se muestra u oculta (2026-12-19): los relojes solo
-- trabajan si su página y la ventana se ven.
local function onScreen(o)
	while o and not o:IsA("LayerCollector") do
		if o:IsA("GuiObject") and not o.Visible then return false end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end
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
	Kit.Button(b, state and "Morado" or "Verde", { Cut = h * 0.22, Glow = state and 0 or 0.55 })
	if state == "soon" then
		Kit.Disable(b, true)
		ctx.text(b, "PRÓXIMAMENTE", h * 0.32, Tone.Oro, 0, h * 0.12, w, h * 0.4, { ZIndex = 5 })
		ctx.text(b, robux .. " Robux", h * 0.24, UI.Muted, 0, h * 0.54, w, h * 0.32, { ZIndex = 5 })
	elseif state then
		Kit.Disable(b, true)
		ctx.text(b, state, h * 0.36, White, 0, 0, w, h, { ZIndex = 5 })
	else
		local icon = h * 0.6
		Kit.Medal(b, "Robux", icon, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -w * 0.22, 0.5, 0), ZIndex = 5 })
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
local selector, reopenSelector -- panel para elegir título y color
local function titleSelector(ctx, canvas, phone)
	if selector and selector.Parent == canvas then
		reopenSelector()
		return
	end
	if selector then selector:Destroy() end
	local W, H = phone and 874 or 1600, phone and 402 or 900
	selector = ctx.new("TextButton", { Name = "ElegirTitulo", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(3, 5, 10), BackgroundTransparency = 0.25,
		BorderSizePixel = 0, Size = UDim2.fromOffset(W, H), ZIndex = 20 }, canvas)
	local pw, ph = phone and 760 or 1100, phone and 340 or 700
	local panel = ctx.box(selector, (W - pw) / 2, (H - ph) / 2, pw, ph, { ZIndex = 21 })
	Kit.Skin(panel, "MarcoOro", { Cut = phone and 14 or 22, Glow = 0.6 })
	local k = phone and 0.5 or 1
	local chosenTitle, chosenColor
	local heading = ctx.text(panel, "TÍTULO Y COLOR DEL NOMBRE", 34 * k + 4, Tone.Oro, 0, 24 * k, pw, 44 * k, { ZIndex = 22 })
	Kit.Caption(heading, UDim2.fromScale(.78,1.32))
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
	Kit.Button(cancel, "Rojo", { Cut = 12 })
	cancel.Activated:Connect(function() selector.Visible = false end)
	save.Activated:Connect(function()
		if ask(ctx, "Titulo", chosenTitle, chosenColor) then
			ctx.say("¡Guardado! Así te ven los demás")
			selector.Visible = false
		end
	end)
	reopenSelector = function()
		chosenTitle = 0
		for i,t in ipairs(M.Titles) do if t == player:GetAttribute("Titulo") then chosenTitle = i end end
		chosenColor = player:GetAttribute("ColorNombre") or "blanco"
		refresh()
		selector.Visible = true
		Kit.Pop(panel, 0.94)
	end
	reopenSelector()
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
			Kit.Button(b, "Morado", { Cut = bh * 0.22, Glow = 0.55 })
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
			local s = h * 0.38
			ctx.itemIcon(frame, "Festejo", item, (w - s) / 2, h * 0.03, s, s, {})
			ctx.text(frame, item.Name, phone and 12 or 19, White, w * 0.05, h * 0.415, w * 0.9, h * 0.12)
			ctx.text(frame, Kit.Upper(Cosmetics.Rarities[item.Rarity].Name), phone and 10 or 14, Tone[item.Rarity], w * 0.05, h * 0.55, w * 0.9, h * 0.09)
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
	-- Cambia de página igual que las flechas (lo usan también las pruebas en Studio).
	T.Page = function(index)
		page = math.clamp(index, 0, pages - 1)
		draw()
	end
	if RunService:IsStudio() then
		local probe = Instance.new("BindableFunction")
		probe.Name, probe.Parent = "PaginaTemporada", path
		probe.OnInvoke = function(index)
			local t0 = os.clock()
			T.Page(index)
			return (os.clock() - t0) * 1000
		end
	end
	local connection, last
	connection = RunService.Heartbeat:Connect(function()
		if not canvas.Parent then connection:Disconnect() return end
		if not onScreen(canvas) then return end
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
			Kit.Button(b, "Verde", { Cut = bh * 0.22, Glow = 0.7 })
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

---------------------------------------------------------------- TEMPORADA (rehecha 2026-12-19, objetivo-pase.png)
-- Banner arriba; abajo a la izquierda el camino (5 niveles por página, 2 filas) y a la derecha las misiones.
-- Rápida: las 10 celdas se crean una vez y se reúsan al cambiar de página; T.Refresh actualiza sin rehacer nada.
local Arte = require(ReplicatedStorage.Config:WaitForChild("TiendaArte"))
local SArt = Arte.Temporada or {}
local Italic = Font.new(Font.fromEnum(Enum.Font.GothamBlack).Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local Jade = Color3.fromRGB(52, 230, 120)
local function has(id) return type(id) == "string" and id ~= "" end
-- La precarga de estas imágenes la hace ReplicatedStorage.PrecargaUI al entrar (2026-12-19).

local MissionArt = { pelea = "Pesado", gana = "Trofeo", golpes = "Pesado", racha = "Estrella", esquiva = "Esquiva" }
local function coinArt(amount) return SArt.Monedas and SArt.Monedas[amount <= 100 and 1 or amount <= 200 and 2 or 3] end

-- Imagen de Blender si ya tiene id; si no, el ícono de siempre de la hoja.
local function art(ctx, parent, id, sprite, props)
	local image
	if has(id) then
		image = ctx.new("ImageLabel", { BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Fit }, parent)
		for k, v in pairs(props) do image[k] = v end
	else
		image = Kit.Sprite(parent, sprite, UDim2.fromScale(1, 1), props)
	end
	return image
end

local function clockIcon(ctx, parent, x, y, size, color)
	local face = ctx.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), ZIndex = 6 }, parent)
	Kit.Corner(face, UDim.new(0.5, 0))
	ctx.new("UIStroke", { Color = color, Thickness = math.max(1.5, size * 0.11) }, face)
	ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.new(0, math.max(1.5, size * 0.1), 0.32, 0), ZIndex = 6 }, face)
	ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.48, 0.5), Size = UDim2.new(0.26, 0, 0, math.max(1.5, size * 0.1)), ZIndex = 6 }, face)
	return face
end

local function italic(ctx, parent, value, size, color, x, y, w, h, props)
	local l = ctx.text(parent, value, size, color, x, y, w, h, props)
	l.FontFace = Italic
	return l
end

function T.Temporada(ctx, canvas, phone)
	local S = M.Season
	local W = phone and 874 or 1600
	local s = phone and 0.5 or 1
	local premium = player:GetAttribute("TemporadaPremium") == true
	local active = M.SeasonActive(now())

	---------------------------------------------------------------- banner
	local bx, by = phone and 10 or 20, phone and 46 or 96
	local bw, bh = W - bx * 2, phone and 88 or 232
	local banner = ctx.box(canvas, bx, by, bw, bh, { Name = "Banner", ClipsDescendants = true, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(6, 22, 16) })
	Kit.Corner(banner, phone and 10 or 16)
	ctx.new("UIStroke", { Color = Color3.fromRGB(60, 150, 100), Thickness = phone and 1 or 2, Transparency = 0.3 }, banner)
	ring(ctx, banner, Jade, 1)
	if has(SArt.Banner) then
		-- Render de Blender 6:1 (v3, 2026-12-19) que cubre todo el banner: personaje al 65 % del ancho y la mitad
		-- izquierda oscura para el título. Crop: en bandas más anchas o más angostas recorta parejo sin deformar.
		-- En celular la banda es más ancha que 6:1: se ajusta a la altura (sin cortar la cabeza) con el personaje al
		-- 64 % del ancho; lo que sobra a la izquierda es el mismo fondo oscuro.
		local wide = bw / bh > 6
		ctx.new("ImageLabel", { Name = "FondoBanner", BackgroundTransparency = 1, Image = SArt.Banner, ScaleType = wide and Enum.ScaleType.Stretch or Enum.ScaleType.Crop,
			Size = wide and UDim2.fromOffset(bh * 6, bh) or UDim2.fromScale(1, 1), Position = wide and UDim2.fromOffset(0.62 * (bw - bh * 6), 0) or UDim2.new(), ZIndex = 1 }, banner)
	end
	-- Sombra a los lados para leer el título y el cuadro premium.
	for _, side in ipairs({ 0, 1 }) do
		local shade = ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(3, 10, 8), AnchorPoint = Vector2.new(side, 0), Position = UDim2.fromScale(side, 0),
			Size = UDim2.fromScale(side == 0 and 0.5 or 0.32, 1), ZIndex = 2 }, banner)
		ctx.new("UIGradient", { Transparency = NumberSequence.new(side == 0 and 0.15 or 1, side == 0 and 1 or 0.2) }, shade)
	end
	-- Celular: todo más junto para que quepan título, cuenta regresiva y botón en 88 px.
	local tagY, titleY, clockY = phone and 6 or 18, phone and 26 or 64, phone and 66 or 176
	local tag = ctx.box(banner, 34 * s, tagY, 300 * s, 46 * s, { BackgroundTransparency = 0.2, BackgroundColor3 = Color3.fromRGB(30, 22, 6), Rotation = -3, ZIndex = 4 })
	ctx.new("UIStroke", { Color = Tone.Oro, Thickness = phone and 1 or 2 }, tag)
	italic(ctx, tag, S.Name, 30 * s + 2, Tone.Oro, 10 * s, 4 * s, 280 * s, 38 * s, { ZIndex = 6 })
	local first, second = S.Theme:match("^(%S+)%s+(.+)$")
	local big = phone and 40 or 96
	local firstW = game:GetService("TextService"):GetTextSize(first or S.Theme, big, Enum.Font.GothamBlack, Vector2.new(2000, 400)).X * 0.98
	italic(ctx, banner, first or S.Theme, big, White, 28 * s, titleY, firstW + 10 * s, big * 1.05, { TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, TextScaled = false })
	if second then
		italic(ctx, banner, second, big, Jade, 28 * s + firstW + 24 * s, titleY, 640 * s, big * 1.05, { TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 })
	end
	clockIcon(ctx, banner, 34 * s, clockY + (phone and 1 or 4), phone and 14 or 30, White)
	local countdown = ctx.text(banner, "", phone and 12 or 26, White, phone and 36 or 76, clockY, 560 * s, phone and 16 or 38, { TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 })
	-- Cuadro PASE PREMIUM a la derecha.
	local pw = 400 * s
	local pbox = ctx.box(banner, bw - pw - 18 * s, 12 * s, pw, bh - 24 * s, { ZIndex = 4 })
	art(ctx, pbox, SArt.Corona, "Corona", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = phone and UDim2.fromOffset(44, 22) or UDim2.fromOffset(110, 70), ZIndex = 6 })
	italic(ctx, pbox, "PASE PREMIUM", phone and 18 or 42, Tone.Oro, 0, phone and 20 or 66, pw, phone and 20 or 44, { ZIndex = 6 })
	if not phone then
		ctx.text(pbox, "Guante, aura y entrada exclusivos", 20, White, 0, 108, pw, 24, { ZIndex = 6 })
	end
	local pb = (premium and "¡PREMIUM ACTIVO!") or (not active and "TEMPORADA CERRADA") or nil
	local product = M.Products.PaseTemporada
	local buttonH = phone and 30 or 66
	priceButton(ctx, pbox, 20 * s, (bh - 24 * s) - buttonH - (phone and 0 or 2), pw - 40 * s, buttonH, product.Robux, pb or stateOf(product),
		function() ask(ctx, "Producto", "PaseTemporada") end, "Oro")

	---------------------------------------------------------------- camino
	local px, py = bx, by + bh + (phone and 6 or 10)
	local ph = (phone and 396 or 888) - py
	local rw = phone and 298 or 488
	local lw = bw - rw - (phone and 8 or 12)
	local path = ctx.box(canvas, px, py, lw, ph, { Name = "CaminoPase" })
	Kit.Skin(path, "VidrioAcero", { Cut = phone and 10 or 16 })
	local header = 84 * s
	-- Escudo con el número del nivel.
	local shield = ctx.box(path, 10 * s, 4 * s, 80 * s, 80 * s, { ZIndex = 4 })
	if has(SArt.Escudo) then
		ctx.new("ImageLabel", { BackgroundTransparency = 1, Image = SArt.Escudo, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, shield)
	else
		local plate = ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(20, 150, 80), AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.86), ZIndex = 4 }, shield)
		Kit.Corner(plate, UDim.new(0.3, 0))
		ctx.new("UIStroke", { Color = Jade, Thickness = phone and 1.5 or 3 }, plate)
	end
	local levelNumber = italic(ctx, shield, "1", 44 * s + 2, White, 0, 14 * s, 80 * s, 50 * s, { ZIndex = 6 })
	local levelText = italic(ctx, path, "NIVEL 1", 40 * s + 2, White, 98 * s, 18 * s, 190 * s, 48 * s, { TextXAlignment = Enum.TextXAlignment.Left })
	local arrow = 56 * s
	local arrowsX = lw - 14 * s - arrow * 2 - 10 * s
	local barX = 296 * s
	local barBack = ctx.box(path, barX, 22 * s, arrowsX - barX - 18 * s, 40 * s, { ZIndex = 4 })
	local barFill = Instance.new("Frame")
	local xpBar = Kit.Bar(barBack, barFill, Tone.Verde, { Segments = 1 })
	local xpText = ctx.text(barBack, "", 24 * s + 2, White, 0, 0, barBack.Size.X.Offset - 18 * s, 40 * s, { TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9 })
	ctx.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(80, 95, 120), BackgroundTransparency = 0.5, Position = UDim2.fromOffset(12 * s, header + 2 * s), Size = UDim2.new(1, -24 * s, 0, 1), ZIndex = 3 }, path)
	-- Columna de etiquetas y celdas.
	local labelW, gap = 112 * s, 12 * s
	local x0 = 12 * s + labelW + gap
	local cellW = (lw - x0 - 12 * s - gap * 4) / 5
	local y1 = header + 46 * s
	local cellH = (ph - y1 - 12 * s - gap) / 2
	for row, info in ipairs({ { "GRATIS", "Acero" }, { "PREMIUM", "Oro" } }) do
		local y = y1 + (row - 1) * (cellH + gap)
		local tagBox = ctx.box(path, 12 * s, y + cellH * 0.12, labelW, cellH * 0.76, { ZIndex = 4 })
		Kit.Skin(tagBox, "Marco" .. info[2], { Cut = phone and 8 or 14 })
		if row == 2 then Kit.Sprite(tagBox, "Corona", 42 * s, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.18, 0), ZIndex = 6 }) end
		italic(ctx, tagBox, info[1], (row == 2 and 22 or 26) * s + 2, row == 2 and Tone.Oro or White, 4 * s, row == 2 and cellH * 0.4 or cellH * 0.26, labelW - 8 * s, cellH * 0.24, { ZIndex = 6 })
	end
	-- Las 10 celdas (se crean una vez).
	local numbers, cells = {}, {}
	for col = 1, 5 do
		local x = x0 + (col - 1) * (cellW + gap)
		numbers[col] = italic(ctx, path, "", 34 * s + 2, White, x, header + 8 * s, cellW, 36 * s, { ZIndex = 5 })
		for row = 1, 2 do
			local cell = ctx.box(path, x, y1 + (row - 1) * (cellH + gap), cellW, cellH, { Name = "Celda" .. row .. "_" .. col, ZIndex = 4 })
			local c = { frame = cell, row = row }
			c.glow = Kit.Sprite(cell, "EnergiaEpico", UDim2.fromScale(1.15, 1.0), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.4), ZIndex = 5, Visible = false })
			c.coin = Kit.Sprite(cell, "Moneda", UDim2.fromOffset(cellH * 0.5, cellH * 0.5), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, cellH * 0.1), ZIndex = 5, Visible = false })
			c.crown = Kit.Sprite(cell, "Corona", UDim2.fromOffset(cellH * 0.5, cellH * 0.5), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, cellH * 0.1), ZIndex = 5, Visible = false })
			c.art = ctx.new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, cellH * 0.04),
				Size = UDim2.fromOffset(cellW * 0.9, cellH * 0.64), ZIndex = 5, Visible = false }, cell)
			c.figure = ctx.box(cell, 0, 0, cellW, cellH, { ZIndex = 5 })
			c.label = italic(ctx, cell, "", 34 * s + 2, Tone.Oro, 4 * s, cellH * 0.66, cellW - 8 * s, cellH * 0.26, { ZIndex = 7 })
			c.lock = Kit.Sprite(cell, "Candado", 34 * s, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6 * s, 0, 6 * s), ZIndex = 8, Visible = false })
			c.check = Kit.Sprite(cell, "Palomita", 40 * s, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4 * s, 0, 4 * s), ZIndex = 8, Visible = false })
			c.dim = ctx.new("Frame", { BackgroundColor3 = Color3.fromRGB(4, 6, 12), BackgroundTransparency = 0.6, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 7, Visible = false }, cell)
			Kit.Corner(c.dim, phone and 6 or 12)
			c.now = ctx.new("Frame", { Name = "Actual", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9, Visible = false }, cell)
			Kit.Corner(c.now, phone and 6 or 12)
			ctx.new("UIStroke", { Color = Jade, Thickness = phone and 2 or 4 }, c.now)
			cells[row * 10 + col] = c
		end
	end
	local page = 0
	local pages = math.ceil(S.Levels / 5)
	local shownSkin = {}
	local function fill(c, lvl, reward, done, unlocked, current, reached)
		local skin = c.row == 2 and "MarcoOro" or "MarcoAcero"
		local item = reward and reward.Item and Cosmetics.Item(reward.Item[1], reward.Item[2])
		if item and c.row == 1 then skin = "Marco" .. item.Rarity end
		local key = skin .. (reached and "1" or "0")
		if shownSkin[c] ~= key then
			shownSkin[c] = key
			Kit.Skin(c.frame, skin, { Cut = phone and 8 or 14, Glow = reached and 0.5 or 0 })
		end
		c.coin.Visible, c.crown.Visible, c.art.Visible, c.glow.Visible = false, false, false, false
		c.figure:ClearAllChildren()
		local labelColor, labelText = Tone.Oro, ""
		if reward and reward.Monedas then
			local id = coinArt(reward.Monedas)
			if has(id) then c.art.Image, c.art.Visible = id, true else c.coin.Visible = true end
			labelText = tostring(reward.Monedas)
		elseif reward and reward.Titulo then
			if has(SArt.Corona) then c.art.Image, c.art.Visible = SArt.Corona, true else c.crown.Visible = true end
			labelText = "TÍTULO"
		elseif reward and reward.Caja then
			local id = Arte.Cajas and Arte.Cajas[reward.Caja]
			if has(id) then c.art.Image, c.art.Visible = id, true else
				Kit.Sprite(c.figure, "CajaBasica", UDim2.fromOffset(cellH * 0.6, cellH * 0.6), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, cellH * 0.04), ZIndex = 5 })
			end
			labelText, labelColor = "CAJA", White
		elseif item then
			local id = reward.Item[1] == "Festejo" and SArt.Festejos and SArt.Festejos[item.Id]
			if has(id) then
				c.art.Image, c.art.Visible = id, true
			else
				local size = cellH * 0.64
				ctx.itemIcon(c.figure, reward.Item[1], item, (cellW - size) / 2, cellH * 0.03, size, size, {})
				for _, o in ipairs(c.figure:GetDescendants()) do
					if o:IsA("GuiObject") then o.ZIndex = 6 end -- encima del marco de la celda
				end
			end
			-- Los exclusivos (épicos o mejores y los premium) con brillo.
			if item.Rarity ~= "Comun" and item.Rarity ~= "Raro" or c.row == 2 then
				local energy = Kit.SetSprite and ("Energia" .. (item.Rarity == "Comun" and "Raro" or item.Rarity))
				Kit.SetSprite(c.glow, energy)
				c.glow.Visible = true
			end
			labelText, labelColor = item.Name, Tone[item.Rarity] or White
		end
		c.label.Text, c.label.TextColor3 = labelText, labelColor
		c.label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = math.floor((#labelText > 6 and 22 or 34) * s + 2)
		c.lock.Visible = reward ~= nil and not done and not unlocked
		c.check.Visible = done == true
		c.dim.Visible = reward ~= nil and not reached and not current
		c.now.Visible = current and c.row == 1
	end
	local leftArrow, rightArrow
	local function draw()
		local xp = player:GetAttribute("TemporadaXP") or 0
		local level = M.LevelOf(xp)
		local currentLevel = math.min(S.Levels, level + 1)
		levelNumber.Text, levelText.Text = tostring(currentLevel), "NIVEL " .. currentLevel
		local into = level >= S.Levels and S.XPPerLevel or xp - level * S.XPPerLevel
		Kit.SetBar(xpBar, into / S.XPPerLevel)
		xpText.Text = level >= S.Levels and "¡NIVEL MÁXIMO!" or (into .. " / " .. S.XPPerLevel .. " XP")
		local isPremium = player:GetAttribute("TemporadaPremium") == true
		local freeDone, paidDone = {}, {}
		for _, v in ipairs(list("TemporadaLibre")) do freeDone[v] = true end
		for _, v in ipairs(list("TemporadaPago")) do paidDone[v] = true end
		for col = 1, 5 do
			local lvl = page * 5 + col
			local current = lvl == currentLevel and level < S.Levels
			numbers[col].Text = lvl <= S.Levels and tostring(lvl) or ""
			numbers[col].TextColor3 = current and Jade or (lvl <= level and Tone.Oro or White)
			for row = 1, 2 do
				local reward = row == 1 and S.Free[lvl] or S.Premium[lvl]
				if reward and reward.Caja and (player:GetAttribute("CajaBasicaPermitida") ~= true
					or (row == 2 and player:GetAttribute("CajasPagadasPermitidas") ~= true)) then
					reward = { Monedas = S.CrateCoins }
				end
				local c = cells[row * 10 + col]
				c.frame.Visible = lvl <= S.Levels
				if lvl <= S.Levels then
					fill(c, lvl, reward, (row == 1 and freeDone or paidDone)[lvl], row == 1 or isPremium, current, lvl <= level)
				end
			end
		end
		Kit.Disable(leftArrow, page == 0)
		Kit.Disable(rightArrow, page >= pages - 1)
	end
	for i, direction in ipairs({ -1, 1 }) do
		local b = ctx.new("TextButton", { Name = direction < 0 and "Anterior" or "Siguiente", Text = direction < 0 and "<" or ">", TextSize = 36 * s + 4, TextColor3 = White,
			Font = Enum.Font.GothamBlack, Position = UDim2.fromOffset(arrowsX + (i - 1) * (arrow + 10 * s), 14 * s), Size = UDim2.fromOffset(arrow, arrow), ZIndex = 6 }, path)
		Kit.Button(b, "Acero", { Cut = arrow * 0.22, NoHover = true })
		b.Activated:Connect(function()
			local nextPage = math.clamp(page + direction, 0, pages - 1)
			if nextPage ~= page then page = nextPage draw() end
		end)
		if direction < 0 then leftArrow = b else rightArrow = b end
	end
	page = math.clamp(math.floor(M.LevelOf(player:GetAttribute("TemporadaXP") or 0) / 5), 0, pages - 1)

	---------------------------------------------------------------- misiones
	local mx = px + lw + (phone and 8 or 12)
	local missions = ctx.box(canvas, mx, py, rw, ph, { Name = "Misiones" })
	Kit.Skin(missions, "VidrioAcero", { Cut = phone and 10 or 16 })
	italic(ctx, missions, "MISIONES DE HOY", 36 * s + 2, Tone.Oro, 18 * s, 12 * s, rw - 36 * s, 42 * s, { TextXAlignment = Enum.TextXAlignment.Left })
	clockIcon(ctx, missions, 20 * s, 60 * s, 24 * s, UI.Muted)
	local reset = ctx.text(missions, "", 20 * s + 2, UI.Muted, 54 * s, 56 * s, rw - 70 * s, 30 * s, { TextXAlignment = Enum.TextXAlignment.Left })
	local mTop, mGap = 96 * s, 10 * s
	local mh = (ph - mTop - 12 * s - mGap * 2) / 3
	local mw = rw - 24 * s
	local missionRows = {}
	for i = 1, M.MissionsPerDay do
		local frame = ctx.box(missions, 12 * s, mTop + (i - 1) * (mh + mGap), mw, mh, { Name = "Mision" .. i, ZIndex = 4 })
		local icon = ctx.box(frame, 8 * s, 8 * s, mh - 16 * s, mh - 16 * s, { ZIndex = 5 })
		local tx = mh + 2 * s
		local xpW = phone and 52 or 100
		local r = { frame = frame, icon = icon }
		r.text = ctx.text(frame, "", 25 * s + 2, White, tx, mh * 0.08, mw - tx - xpW - 8 * s, mh * 0.5,
			{ TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = true, ZIndex = 6 })
		r.xp = ctx.text(frame, "", 24 * s + 2, Tone.Verde, mw - xpW - 10 * s, mh * 0.12, xpW, mh * 0.3, { TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6 })
		local countW = phone and 40 or 76
		r.back = ctx.box(frame, tx, mh * 0.64, mw - tx - countW - 18 * s, 22 * s, { ZIndex = 5 })
		r.fill = Instance.new("Frame")
		r.bar = Kit.Bar(r.back, r.fill, Tone.Verde, { Segments = 1 })
		r.count = ctx.text(frame, "", 22 * s + 2, White, mw - countW - 10 * s, mh * 0.56, countW, mh * 0.34, { TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6 })
		missionRows[i] = r
	end
	local shownMission = {}
	local function drawMissions()
		local ids, progress, done = list("MisionesIds"), list("MisionesProgreso"), list("MisionesHechas")
		for i, r in ipairs(missionRows) do
			local mission = M.Missions[ids[i] or 0]
			r.frame.Visible = mission ~= nil
			if mission then
				local finished = done[i] == 1
				local key = mission.Id .. (finished and "1" or "0")
				if shownMission[i] ~= key then
					shownMission[i] = key
					Kit.Skin(r.frame, finished and "MarcoOro" or "MarcoAcero", { Cut = phone and 8 or 14, Glow = finished and 0.6 or 0 })
					r.icon:ClearAllChildren()
					art(ctx, r.icon, SArt.Misiones and SArt.Misiones[mission.Id == "racha" and "gana" or mission.Id], MissionArt[mission.Id] or "Pesado",
						{ Size = UDim2.fromScale(1, 1), ZIndex = 6 })
					Kit.SetBarColor(r.bar, finished and Tone.Oro or Tone.Verde)
				end
				local p = math.min(progress[i] or 0, mission.Goal)
				r.text.Text = string.format(mission.Text, mission.Goal)
				r.xp.Text = "+" .. mission.XP .. " XP"
				Kit.SetBar(r.bar, p / mission.Goal)
				r.count.Text = finished and "¡HECHA!" or (p .. " / " .. mission.Goal)
				r.count.TextColor3 = finished and Tone.Oro or White
			end
		end
	end
	draw()
	drawMissions()
	-- Lo llama Crates.client cuando cambian la XP, las misiones o lo reclamado (sin rehacer la ventana).
	T.Refresh = function()
		if not canvas.Parent then return end
		draw()
		drawMissions()
	end
	-- Cambia de página igual que las flechas (lo usan también las pruebas en Studio).
	T.Page = function(index)
		page = math.clamp(index, 0, pages - 1)
		draw()
	end
	if RunService:IsStudio() then
		local probe = Instance.new("BindableFunction")
		probe.Name, probe.Parent = "PaginaTemporada", path
		probe.OnInvoke = function(index)
			local t0 = os.clock()
			T.Page(index)
			return (os.clock() - t0) * 1000
		end
	end
	local connection, last
	connection = RunService.Heartbeat:Connect(function()
		if not canvas.Parent then connection:Disconnect() return end
		if not onScreen(canvas) then return end
		local second = math.floor(now())
		if second == last then return end
		last = second
		local t = now()
		countdown.Text = active and ("Termina en " .. clock(S.Ends - t))
			or (t < S.Starts and ("Empieza en " .. clock(S.Starts - t)) or "La temporada terminó")
		reset.Text = "Se renuevan en " .. clock(86400 - t % 86400)
	end)
end

return T
