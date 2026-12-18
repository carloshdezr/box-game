-- Tienda de cajas, contenido con probabilidades, ruleta de apertura y equipo (inventario). Solo cosméticos.
-- Diseño: maquetas aprobadas de docs/maquetas-ui (tienda e inventario, PC y celular), con las piezas de UIKit.
-- El servidor decide el premio ANTES de girar; esta ruleta solo lo muestra. Las casillas de relleno también las sortea
-- el servidor con las probabilidades reales. Las probabilidades se muestran antes de comprar.
-- Las cajas con Robux solo aparecen si PolicyService las permite (atributo CajasPagadasPermitidas).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Cosmetics = require(Config:WaitForChild("Cosmetics"))
local Combat = require(Config:WaitForChild("Combat"))
local GloveIcons = require(Config:WaitForChild("GloveIcons"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Figure = require(ReplicatedStorage:WaitForChild("CosmeticFigure"))
local Preview = require(ReplicatedStorage:WaitForChild("CosmeticPreview"))
local TiendaUI = require(ReplicatedStorage:WaitForChild("TiendaUI")) -- pestañas OFERTAS, PASES y TEMPORADA (2026-12-18)
local UI, Tone = Kit.Colors, Kit.Tone
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CrateFunction = Remotes:WaitForChild("Cajas")
local EquipEvent = Remotes:WaitForChild("Equipar")
local CrateShown = Remotes:WaitForChild("CajaAbierta")
local Center = Vector2.new(0.5, 0.5)
local White = Color3.new(1, 1, 1)

---------------------------------------------------------------- utilidades
local function screen(name, order)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset, gui.Parent = name, false, order, true, playerGui
	return gui
end
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function box(parent, x, y, w, h, props)
	local f = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, parent)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
-- Texto en una línea que se achica si no cabe.
local function text(parent, value, size, color, x, y, w, h, props)
	local l = Kit.Text(parent, value, size, color, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), TextScaled = true, ZIndex = 5 })
	new("UITextSizeConstraint", { MaxTextSize = math.max(1, math.floor(size)) }, l)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function clear(parent)
	for _, c in ipairs(parent:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
end
local function play(id, volume, pitch)
	local s = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = pitch or 1 }, SoundService)
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	task.delay(5, function() if s.Parent then s:Destroy() end end)
end
local TICK = "rbxasset://sounds/clickfast.wav"
local function pct(n)
	if n == math.floor(n) then return string.format("%d%%", n) end
	if n * 10 == math.floor(n * 10) then return string.format("%.1f%%", n) end
	return string.format("%.2f%%", n)
end
-- Inventario = «guantes|remates|festejos…» (ids separados por comas).
local function owned()
	local raw = (player:GetAttribute("Inventario") or "") .. "|"
	local set, i = {}, 0
	for part in raw:gmatch("([^|]*)|") do
		i += 1
		local info = Cosmetics.Kinds[i]
		if not info then break end
		set[info.Kind] = {}
		for id in part:gmatch("[^,]+") do set[info.Kind][id] = true end
	end
	for _, info in ipairs(Cosmetics.Kinds) do
		set[info.Kind] = set[info.Kind] or {}
		set[info.Kind][info.Default] = true
		for _, item in Cosmetics[info.Items] do if item.Free then set[info.Kind][item.Id] = true end end
	end
	return set
end
local function equippedId(kind)
	local info = Cosmetics.KindInfo[kind]
	return player:GetAttribute(info.Attr) or info.Default
end
local function rarityName(rarity) return Kit.Upper(Cosmetics.Rarities[rarity].Name) end

---------------------------------------------------------------- tarjeta de un objeto (marco y energía de su rareza)
local function energy(parent, rarity, size, position)
	if rarity == "Comun" then return end
	return Kit.Sprite(parent, "Energia" .. rarity, size, { Name = "Energia", AnchorPoint = Center, Position = position, ZIndex = 2 })
end
local KindIcon = { Aura = "StatVelocidad", Remate = "Pesado", Festejo = "Trofeo", Entrada = "Corona", Pose = "StatFuerza", Guante = "StatFuerza" }
-- options: Silhouette (aún no lo tienes), Figure = false (sin figura, para la ruleta), Glow
local function itemIcon(parent, kind, item, x, y, w, h, options)
	local holder = box(parent, x, y, w, h)
	local dark = options.Silhouette
	-- 2026-12-17: los guantes ya no usan la foto fija: la vista 3D muestra sus piezas propias (GuanteDetalle).
	local image = nil
	if image then
		if not dark then energy(holder, item.Rarity, UDim2.fromScale(1.34, 1.34), UDim2.fromScale(0.5, 0.5)) end
		new("ImageLabel", { Name = "Icono", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.22, 1.22), BackgroundTransparency = 1,
			Image = image, ScaleType = Enum.ScaleType.Fit, ZIndex = 3, ImageColor3 = dark and Color3.fromRGB(14, 16, 24) or White }, holder)
	elseif options.Figure == false then -- ruleta: ícono del tipo de premio (una figura por casilla pesaría mucho en celular)
		energy(holder, item.Rarity, UDim2.fromScale(1.34, 1.34), UDim2.fromScale(0.5, 0.5))
		Kit.Sprite(holder, KindIcon[kind], UDim2.fromScale(0.62, 0.62), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
	elseif kind ~= "Guante" then
		local view = Figure.Create(holder, kind, item, UDim2.fromScale(1, 1), { Silhouette = dark })
		view.ZIndex = 3
	else
		local view = Preview.Create(holder, item, kind, math.min(w, h))
		view.AnchorPoint, view.Position, view.ZIndex = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), 3
		if dark then view.ImageColor3, view.Ambient, view.LightColor = Color3.fromRGB(14, 16, 24), Color3.new(), Color3.new() end
	end
	return holder
end
local function itemCard(parent, kind, item, w, h, options)
	options = options or {}
	local card = new("Frame", { Name = item.Id, Size = UDim2.fromOffset(w, h) }, parent)
	Kit.Skin(card, "Marco" .. item.Rarity, { Cut = math.clamp(w * 0.08, 10, 22), Glow = options.Glow })
	local square = math.min(w * 0.86, h * 0.7)
	itemIcon(card, kind, item, (w - square) / 2, h * 0.06, square, square, options)
	text(card, item.Name, math.max(h * 0.094, 12), White, w * 0.06, h * 0.79, w * 0.88, h * 0.13, { Name = "Nombre" })
	return card
end

---------------------------------------------------------------- botones del HUD (debajo de las monedas)
local hud = new("ScreenGui", { Name = "CajasHUD", ResetOnSpawn = false, DisplayOrder = 6 }, playerGui)
local buttons = new("Frame", { Name = "Botones", AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1 }, hud)
local shopButton = new("TextButton", { Name = "Tienda", Text = "" }, buttons)
local invButton = new("TextButton", { Name = "Inventario", Text = "" }, buttons)
-- Clasificación y Torneos (2026-12-17): los abre Clasificacion.client.lua.
local rankButton = new("TextButton", { Name = "Clasificacion", Text = "" }, buttons)
local seasonButton = new("TextButton", { Name = "PaseTemporada", Text = "" }, buttons)
local cupButton = new("TextButton", { Name = "Torneos", Text = "" }, buttons)
Kit.Adapt(buttons, function(phone, unit)
	local w, h, gap = phone and 122 or 220, phone and 40 or 68, phone and 8 or 14
	buttons.Size = UDim2.fromOffset(w, h * 5 + gap * 4)
	buttons.Position = UDim2.new(1, -(phone and 22 or 40) * unit, 0, (phone and 46 or 78) * unit)
	for i, spec in ipairs({ { invButton, "Morado", "EQUIPO" }, { shopButton, "Naranja", "TIENDA" }, { seasonButton, "Verde", "PASE " .. require(ReplicatedStorage.Config.Monetizacion).Season.Id, "Corona" }, { rankButton, "Azul", "CLASIFICACIÓN", "Trofeo" }, { cupButton, "Rojo", "TORNEOS", "Corona" } }) do
		local b = spec[1]
		clear(b)
		b.Size, b.Position = UDim2.fromOffset(w, h), UDim2.fromOffset(0, (i - 1) * (h + gap))
		if not b:GetAttribute("AudioKit") then Kit.Button(b, spec[2]) end
		Kit.Skin(b, "Boton" .. spec[2], { Cut = h * 0.22, Glow = 0.5 })
		if spec[4] then
			Kit.Sprite(b, spec[4], h * 0.8, { Position = UDim2.fromOffset(h * 0.2, h * 0.1), ZIndex = 3 })
		elseif i == 1 then
			new("ImageLabel", { BackgroundTransparency = 1, Image = GloveIcons.plasma or "", ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(h * 1.05, h * 1.05), Position = UDim2.fromOffset(h * 0.08, -h * 0.03), ZIndex = 3 }, b)
		else
			Kit.Sprite(b, "CajaBasica", h * 0.9, { Position = UDim2.fromOffset(h * 0.16, h * 0.02), ZIndex = 3 })
		end
		text(b, spec[3], h * 0.36, White, h * 1.08, h * 0.2, w - h * 1.25, h * 0.6, { ZIndex = 4 }) -- se achica si no cabe
	end
end)

---------------------------------------------------------------- tienda
local spin, showDetail, showItem -- se definen abajo
local busy = false
local noticeLabel
local function say(message)
	noticeLabel.Text = message
	task.delay(3, function() if noticeLabel.Text == message then noticeLabel.Text = "" end end)
end
local CrateSkin = { basica = { "Acero", "Comun", "CajaBasica" }, campeon = { "Oro", "Legendario", "CajaCampeon" }, leyenda = { "Mitico", "Mitico", "CajaLeyenda" } }
local function open(crate)
	if busy then return end
	if crate.Premium and (crate.ProductId or 0) == 0 then say("Esta caja sale a la venta muy pronto") return end
	busy = true
	local ok, result = pcall(function() return CrateFunction:InvokeServer(crate.Premium and "Comprar" or "Abrir", crate.Id) end)
	busy = false
	if not ok or not result then say("No se pudo, intenta otra vez") return end
	if result.Error then say(result.Error) return end
	if result.Prompted then return end
	return result
end
-- Cápsulas con la probabilidad de cada rareza; la última fila queda centrada.
local function odds(parent, crate, x, y, w, h, gap, perRow)
	local list = {}
	for _, rarity in ipairs(Cosmetics.RarityOrder) do if (crate.Odds[rarity] or 0) > 0 then table.insert(list, rarity) end end
	local columns = math.min(#list, perRow)
	local cw = math.min(perRow == 5 and 104 or w, (w - gap * (columns - 1)) / columns)
	local rows = math.ceil(#list / columns)
	for i, rarity in ipairs(list) do
		local row, column = math.floor((i - 1) / columns), (i - 1) % columns
		local inRow = row == rows - 1 and #list - row * columns or columns
		local chip = box(parent, x + (w - inRow * cw - (inRow - 1) * gap) / 2 + column * (cw + gap), y + row * (h + gap), cw, h)
		Kit.Skin(chip, "Marco" .. rarity, { Cut = h * 0.2 })
		text(chip, rarityName(rarity), math.min(h * 0.26, 14), Tone[rarity], 4, h * 0.13, cw - 8, h * 0.27)
		text(chip, pct(crate.Odds[rarity]), h * 0.37, White, 4, h * 0.45, cw - 8, h * 0.39)
	end
end
local shop
-- Pestañas de la tienda (2026-12-18). CAJAS es la de siempre; las otras las dibuja ReplicatedStorage.TiendaUI.
local SHOP_TABS = { { "Cajas", "CAJAS", "Naranja" }, { "Ofertas", "OFERTAS", "Rojo" }, { "Pases", "PASES", "Oro" }, { "Temporada", "TEMPORADA", "Verde" } }
local shopTab = "Cajas"
local shopContext = { new = new, box = box, text = text, clear = clear, itemIcon = itemIcon, owned = owned, say = function(m) say(m) end,
	close = function() shop.Close() end }
local function drawShopTabs(canvas, phone)
	local W = phone and 874 or 1600
	local bw, bh, gap = phone and 150 or 250, phone and 32 or 50, phone and 8 or 16
	local left = (W - #SHOP_TABS * bw - (#SHOP_TABS - 1) * gap) / 2
	for i, info in ipairs(SHOP_TABS) do
		local on = info[1] == shopTab
		local b = new("TextButton", { Name = "Pestana" .. info[1], Text = info[2], TextSize = phone and 13 or 21, Position = UDim2.fromOffset(left + (i - 1) * (bw + gap), phone and 46 or 94),
			Size = UDim2.fromOffset(bw, bh) }, canvas)
		Kit.Button(b, info[3], { Cut = bh * 0.24, Glow = on and 0.6 or 0, NoHover = true })
		if not on then
			Kit.SetSkin(b, "VidrioAcero", 0)
			b.TextColor3 = UI.Muted
		end
		b.Activated:Connect(function()
			if shopTab ~= info[1] then
				shopTab = info[1]
				shop.Redraw()
			end
		end)
	end
end
shop = Kit.Window(screen("Cajas", 30), "TiendaCajas", "TIENDA", function(canvas, phone)
	local W = phone and 874 or 1600
	drawShopTabs(canvas, phone)
	noticeLabel = text(canvas, "", phone and 14 or 20, Tone.Oro, 0, phone and 386 or 872, W, phone and 16 or 24, { ZIndex = 30 })
	if shopTab ~= "Cajas" then
		TiendaUI[shopTab](shopContext, canvas, phone)
		return
	end
	if not phone then
		for i, id in ipairs(Cosmetics.Showcase or {}) do
			local item = Cosmetics.GloveById[id]
			if item then
				local rarity = item.Rarity
				local card = new("TextButton", { Name = id, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(50 + (i - 1) * 304, 160), Size = UDim2.fromOffset(284, 372) }, canvas)
				Kit.Skin(card, "Marco" .. rarity, { Cut = 20, Glow = rarity == "Comun" and 0.35 or 0.85 })
				energy(card, rarity, UDim2.fromOffset(320, 320), UDim2.fromOffset(142, 186))
				local view = Preview.Create(card, item, "Guante", 290)
				view.AnchorPoint, view.Position, view.ZIndex = Center, UDim2.fromOffset(142, 186), 3
				text(card, rarityName(rarity), 28, Tone[rarity], 0, 20, 284, 36)
				new("Frame", { BorderSizePixel = 0, BackgroundColor3 = White, BackgroundTransparency = 0.8, Position = UDim2.fromOffset(12, 317), Size = UDim2.fromOffset(260, 1), ZIndex = 3 }, card)
				text(card, item.Name, 16, White, 12, 322, 260, 34)
				if rarity == "Mitico" then Kit.Sprite(card, "CoronaRoja", UDim2.fromOffset(66, 44), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(142, -14), ZIndex = 6 }) end
				card.Activated:Connect(function() showItem("Guante", item, "tienda") end)
			end
		end
		text(canvas, "Temporada Invierno 2026 · objetos exclusivos en la Caja Leyenda · 12 dic – 31 ene", 16, UI.Muted, 300, 540, 1000, 22)
	end
	local list = {}
	for _, crate in ipairs(Cosmetics.Crates) do
		-- Las de Robux, solo si PolicyService las permite. La básica se oculta igual donde están prohibidas si las
		-- monedas se pueden comprar con Robux (atributo CajaBasicaPermitida, lo calcula el servidor).
		local allowed = crate.Premium and player:GetAttribute("CajasPagadasPermitidas") == true
			or not crate.Premium and player:GetAttribute("CajaBasicaPermitida") ~= false
		if allowed then table.insert(list, crate) end
	end
	if #list == 0 then
		text(canvas, "Las cajas no están disponibles en tu región. Mira OFERTAS: festejos sin azar.", phone and 16 or 26, White, 0, phone and 200 or 420, W, phone and 24 or 40)
	end
	local step, cw, ch, top = phone and 272 or 508, phone and 262 or 484, phone and 308 or 292, phone and 86 or 574
	local left = (W - (#list - 1) * step - cw) / 2
	for i, crate in ipairs(list) do
		local skin = CrateSkin[crate.Id] or CrateSkin.basica
		local card = box(canvas, left + (i - 1) * step, top, cw, ch, { Name = "Caja_" .. crate.Id })
		Kit.Skin(card, "Marco" .. skin[1], { Cut = phone and 18 or 24, Glow = crate.Premium and 0.85 or 0.35 })
		local x, y, name = 192, 78, Kit.Upper(crate.Name)
		if phone then
			text(card, name, 20, Tone[skin[2]], 10, 14, cw - 20, 26)
			Kit.Sprite(card, skin[3], UDim2.fromOffset(150, 127), { Position = UDim2.fromOffset(56, 40), ZIndex = 3 })
			odds(card, crate, 12, 172, 238, 34, 5, (crate.Odds.Comun or 0) > 0 and 3 or 2)
			x, y = 14, 256
		else
			Kit.Sprite(card, skin[3], UDim2.fromOffset(184, 156), { Position = UDim2.fromOffset(6, 22), ZIndex = 3 })
			text(card, name, 28, Tone[skin[2]], 192, 28, 276, 36)
			text(card, "Probabilidades:", 15, UI.Muted, 192, 156, 276, 20)
			odds(card, crate, 18, 192, 448, 76, 8, 5)
		end
		local vw, bw, bh, gap = phone and 78 or 118, phone and 146 or 148, phone and 48 or 58, 10
		local see = new("TextButton", { Name = "Ver", Text = "VER", TextSize = phone and 15 or 20, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(vw, bh) }, card)
		Kit.Button(see, "Acero", { Cut = phone and 10 or 12 })
		see.Activated:Connect(function() showDetail(crate) end)
		local soon = crate.Premium and (crate.ProductId or 0) == 0
		local buy = new("TextButton", { Name = "Comprar", Text = "", TextSize = 25, Position = UDim2.fromOffset(x + vw + gap, y), Size = UDim2.fromOffset(bw, bh) }, card)
		Kit.Button(buy, crate.Premium and "Verde" or "Naranja", { Cut = phone and 10 or 12, Glow = soon and 0 or 0.55 })
		local icon, lift = phone and 26 or 32, soon and -6 or 0
		Kit.Sprite(buy, crate.Premium and "Robux" or "Moneda", icon, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, bw * 0.17, 0.5, lift), ZIndex = 4 })
		text(buy, tostring(crate.Premium and (crate.RobuxPrice or "?") or crate.Price), phone and 22 or 25, White, bw * 0.17 + icon + 4, lift, bw * 0.75 - icon, bh)
		if soon then
			Kit.Disable(buy, true)
			text(buy, "PRÓXIMAMENTE", phone and 9 or 11, Tone.Oro, 0, bh * 0.68, bw, bh * 0.22)
		end
		buy.Activated:Connect(function()
			local result = open(crate)
			if result then
				shop.Back.Visible = false
				spin(result)
			end
		end)
	end
end)
player:GetAttributeChangedSignal("CajasPagadasPermitidas"):Connect(shop.Redraw)
player:GetAttributeChangedSignal("CajaBasicaPermitida"):Connect(shop.Redraw)
-- Abre la tienda en una pestaña (también lo pide el servidor: p. ej. la puerta de la sala VIP sin pase).
local function openShop(tabName)
	if tabName and tabName ~= shopTab then
		shopTab = tabName
		shop.Redraw()
	end
	shop.Open()
end
shopButton.Activated:Connect(function() openShop() end)
seasonButton.Activated:Connect(function() openShop("Temporada") end)
Remotes:WaitForChild("AbrirTienda").OnClientEvent:Connect(function(tabName) openShop(tabName) end)
-- Lo que cambia en las pestañas nuevas se vuelve a dibujar si están abiertas.
for _, attr in ipairs({ "TemporadaXP", "TemporadaPremium", "TemporadaLibre", "TemporadaPago", "MisionesProgreso", "MisionesHechas", "MisionesIds",
	"TituloDesbloqueado", "Titulo", "ColorNombre", "PaseVIP", "PaseMonedasX2", "Inventario" }) do
	player:GetAttributeChangedSignal(attr):Connect(function()
		if shop.Back.Visible and shopTab ~= "Cajas" then shop.Redraw() end
	end)
end

---------------------------------------------------------------- contenido de una caja con la probabilidad de cada objeto
local detailCrate, fillDetail
local function scroller(canvas, phone, x, y, w, h, cw, ch, gap)
	local list = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = phone and 4 or 8, ScrollBarImageColor3 = Tone.Oro, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, canvas)
	new("UIPadding", { PaddingTop = UDim.new(0, phone and 10 or 16), PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12) }, list)
	new("UIGridLayout", { CellSize = UDim2.fromOffset(cw, ch), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	return list
end
local detail = Kit.Window(screen("CajaContenido", 32), "ContenidoCaja", "PROBABILIDADES", function(canvas, phone)
	local w, h = phone and 124 or 232, phone and 120 or 206
	local list = phone and scroller(canvas, true, 34, 76, 814, 318, w, h, 9) or scroller(canvas, false, 50, 148, 1510, 730, w, h, 15)
	local name = text(canvas, "", phone and 15 or 24, Tone.Oro, 0, phone and 52 or 104, phone and 874 or 1600, phone and 20 or 32)
	fillDetail = function()
		local crate = detailCrate
		if not crate then return end
		clear(list)
		name.Text = Kit.Upper(crate.Name)
		local order = 0
		for i = #Cosmetics.RarityOrder, 1, -1 do
			local rarity = Cosmetics.RarityOrder[i]
			local total = crate.Odds[rarity] or 0
			local pool = Cosmetics.Pool(crate, rarity)
			for _, entry in ipairs(total > 0 and pool or {}) do
				local item = Cosmetics.Item(entry.Kind, entry.Id)
				local card = itemCard(list, entry.Kind, item, w, h)
				order += 1
				card.LayoutOrder = order
				text(card, pct(math.floor(total / #pool * 1000 + 0.5) / 1000), phone and 12 or 17, Tone[rarity], w * 0.08, h * 0.06, w * 0.5, h * 0.12, { TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 })
				local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 7 }, card)
				hit.Activated:Connect(function() showItem(entry.Kind, item, "contenido") end)
			end
		end
	end
	fillDetail()
end)
function showDetail(crate)
	detailCrate = crate
	fillDetail()
	shop.Back.Visible = false
	detail.Open()
end
detail.OnClose = function() shop.Open() end

---------------------------------------------------------------- ruleta
local rollGui = screen("Ruleta", 36)
local rollBack = new("Frame", { Name = "Ruleta", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(4, 6, 12), BackgroundTransparency = 0.14, BorderSizePixel = 0, Visible = false, Active = true }, rollGui)
Kit.WatchWindow(rollBack)
local rollTitle = Kit.Text(rollBack, "", 40, White, { Size = UDim2.new(1, 0, 0, 50), ZIndex = 4 })
local window = new("Frame", { Name = "Ventana", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(0.92, 0, 0, 196) }, rollBack)
Kit.Skin(window, "VidrioOro", { Cut = 18, Glow = 0.5 })
local clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 1, -12) }, window)
local strip = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, clip)
for _, side in ipairs({ 0, 1 }) do -- las casillas entran y salen en sombra
	local shade = new("Frame", { AnchorPoint = Vector2.new(side, 0), Position = UDim2.fromScale(side, 0), Size = UDim2.new(0.18, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(5, 7, 11), BorderSizePixel = 0, ZIndex = 8 }, clip)
	new("UIGradient", { Rotation = side == 0 and 0 or 180, Transparency = NumberSequence.new(0, 1) }, shade)
end
local marker = new("Frame", { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(4, 210), BackgroundColor3 = Tone.Oro, BorderSizePixel = 0, ZIndex = 9 }, rollBack)
for _, y in ipairs({ 0, 1 }) do
	Kit.Sprite(marker, "Flecha", 40, { AnchorPoint = Center, Position = UDim2.new(0.5, 0, y, y == 0 and -8 or 8), Rotation = y == 0 and 90 or -90, ImageColor3 = Tone.Oro, ZIndex = 9 })
end
local skip = new("TextButton", { Name = "Saltar", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(190, 52), Text = "SALTAR", TextSize = 20 }, rollBack)
Kit.Button(skip, "Azul")
Kit.AutoScale(skip, 1.2)
local flashFrame = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20 }, rollBack)
local result = new("Frame", { Name = "Premio3D", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.9, 0.86), BackgroundTransparency = 1, Visible = false }, rollBack)
local prizeHolder = new("Frame", { Name = "Premio", AnchorPoint = Center, BackgroundTransparency = 1 }, result)
local resultTitle = Kit.Text(result, "", 40, White, { TextScaled = true, ZIndex = 10 })
new("UITextSizeConstraint", { MaxTextSize = 54 }, resultTitle)
local resultSub = Kit.Text(result, "", 20, UI.Muted, { TextScaled = true, ZIndex = 10 })
new("UITextSizeConstraint", { MaxTextSize = 24 }, resultSub)
local equipNow = new("TextButton", { Name = "Equipar", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(230, 60), Text = "EQUIPAR", TextSize = 22, ZIndex = 10 }, result)
Kit.Button(equipNow, "Verde", { Glow = 0.5 })
local closeRoll = new("TextButton", { Name = "Cerrar", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(230, 60), Text = "CERRAR", TextSize = 22, ZIndex = 10 }, result)
Kit.Button(closeRoll, "Acero")
for _, b in { equipNow, closeRoll } do Kit.AutoScale(b, 1.2) end
rollBack:GetPropertyChangedSignal("Visible"):Connect(function() if not rollBack.Visible then clear(prizeHolder) end end)
closeRoll.Activated:Connect(function() rollBack.Visible = false end)
local skipping = false
skip.Activated:Connect(function() skipping = true end)

-- En pantallas bajas (celular) la ruleta se escala para que se vean más casillas y el título no se tape.
local rollScale = new("UIScale", {}, window)
local function layoutRoll()
	local s = math.clamp(camera.ViewportSize.Y / 720, 0.55, 1.2)
	rollScale.Scale = s
	window.Size = UDim2.new(0.92 / s, 0, 0, 196)
	rollTitle.AnchorPoint, rollTitle.Position = Vector2.new(0, 1), UDim2.new(0, 0, 0.45, -128 * s)
	rollTitle.TextSize = math.floor(40 * math.max(s, 0.7))
	marker.Size = UDim2.fromOffset(4, 210 * s)
	skip.Position = UDim2.new(0.5, 0, 0.45, 130 * s)
	return s
end

local CELL, GAP = Cosmetics.Roulette.CellWidth, 8
local current, equipConnection
-- La caja dibujada tiembla cada vez más, crece y revienta en un destello de su color.
local function opening(crate)
	window.Visible, marker.Visible, skip.Visible = false, false, false
	local skin = CrateSkin[crate.Id] or CrateSkin.basica
	local size = math.min(camera.ViewportSize.Y * 0.62, 520)
	local glow = Kit.Sprite(rollBack, "Radial", size * 1.9, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ImageColor3 = Tone[skin[2]], ImageTransparency = 0.5 })
	local art = Kit.Sprite(rollBack, skin[3], size, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ZIndex = 3 })
	local C = Cosmetics.Opening
	local started = os.clock()
	while os.clock() - started < C.ShakeSeconds do
		local k = (os.clock() - started) / C.ShakeSeconds
		art.Rotation = math.sin(os.clock() * 55) * math.deg(C.ShakeRadians) * 2 * k
		glow.ImageTransparency = 0.55 - 0.35 * k
		RunService.RenderStepped:Wait()
	end
	art.Rotation = 0
	TweenService:Create(art, TweenInfo.new(C.OpenSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.fromOffset(size * 1.35, size * 1.35) }):Play()
	task.wait(C.OpenSeconds)
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = Tone[skin[2]], 0.1
	TweenService:Create(flashFrame, TweenInfo.new(C.FlashSeconds), { BackgroundTransparency = 1 }):Play()
	play(TICK, 0.65, 0.7)
	art:Destroy()
	glow:Destroy()
	window.Visible, marker.Visible, skip.Visible = true, true, true
end
spin = function(data)
	clear(strip)
	clear(prizeHolder)
	local crate = Cosmetics.CrateById[data.Crate] or Cosmetics.Crates[1]
	layoutRoll()
	rollTitle.Text = Kit.Upper(crate.Name)
	result.Visible, rollBack.Visible, rollTitle.Visible = false, true, true
	skipping, current = false, data
	if equipConnection then equipConnection:Disconnect() equipConnection = nil end
	opening(crate)
	for i, entry in ipairs(data.Strip) do
		local item = Cosmetics.Item(entry.Kind, entry.Id)
		if item then
			local card = itemCard(strip, entry.Kind, item, CELL, 170, { Figure = math.abs(i - Cosmetics.Roulette.WinnerIndex) <= 5 })
			card.Position, card.Name = UDim2.fromOffset((i - 1) * (CELL + GAP), 7), "Casilla" .. i
		end
	end
	strip.Size = UDim2.new(0, #data.Strip * (CELL + GAP), 1, 0)
	local width = clip.AbsoluteSize.X / layoutRoll()
	-- Dónde queda el centro de la casilla ganadora: un poco desviado (suspenso) y luego rebota al centro.
	local winnerCenter = (Cosmetics.Roulette.WinnerIndex - 1) * (CELL + GAP) + CELL / 2
	local overshoot = (math.random() * 0.7 - 0.35) * CELL
	local finalX = width / 2 - winnerCenter
	local startX = width / 2 - 6.5 * (CELL + GAP)
	local landX = finalX - overshoot
	local t0, lastCell = os.clock(), -1
	while true do
		local t = skipping and 1 or math.min(1, (os.clock() - t0) / Cosmetics.Roulette.SpinSeconds)
		local e = 1 - (1 - t) ^ 5 -- rápido al principio y frenando poco a poco
		local x = startX + (landX - startX) * e
		strip.Position = UDim2.fromOffset(x, 0)
		local cell = math.floor((width / 2 - x) / (CELL + GAP))
		if cell ~= lastCell and not skipping then
			lastCell = cell
			play(TICK, 0.35, 1.1 + 0.3 * (1 - e))
		end
		if t >= 1 then break end
		RunService.RenderStepped:Wait()
	end
	local settle = skipping and 0.05 or 0.45
	TweenService:Create(strip, TweenInfo.new(settle, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(finalX, 0) }):Play()
	task.wait(settle)
	if current ~= data then return end
	local prize = data.Prize
	local item = Cosmetics.Item(prize.Kind, prize.Id)
	-- Destello y sonido según la rareza (más fuerte para Legendario y Mítico).
	local big = prize.Rarity == "Legendario" or prize.Rarity == "Mitico"
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = Tone[prize.Rarity], big and 0.1 or 0.5
	TweenService:Create(flashFrame, TweenInfo.new(big and 0.9 or 0.45), { BackgroundTransparency = 1 }):Play()
	local sounds = Combat.Sounds
	play(sounds.ImpactoContra[1], 0.7, big and 0.6 or 1)
	if big then
		play(sounds.Heavy, 0.9, 0.5)
		task.delay(0.15, function() play(sounds.Whoosh, 0.6, 0.7) end)
	elseif prize.Rarity == "Epico" then
		play(sounds.Heavy, 0.6, 0.8)
	end
	-- Pantalla del premio.
	window.Visible, marker.Visible, skip.Visible, rollTitle.Visible = false, false, false, false
	resultTitle.Text, resultTitle.TextColor3 = Kit.Upper(item.Name), Tone[prize.Rarity]
	resultSub.Text = Cosmetics.KindInfo[prize.Kind].Label .. " · " .. rarityName(prize.Rarity) .. (data.Duplicate and ("  ·  Repetido: +" .. data.Refund .. " monedas") or "  ·  ¡Nuevo!")
	equipNow.Visible, equipNow.Text = true, "EQUIPAR"
	local v = camera.ViewportSize
	local short = v.Y < 560
	local side = short and 0.42 or 0
	resultTitle.Position, resultTitle.Size = UDim2.fromScale(side, short and 0.16 or 0.02), UDim2.fromScale(1 - side, 0.14)
	resultSub.Position, resultSub.Size = UDim2.fromScale(side, short and 0.34 or 0.15), UDim2.fromScale(1 - side, short and 0.09 or 0.05)
	local size = math.min(v.Y * (short and 0.78 or 0.5), v.X * 0.45)
	prizeHolder.Size = UDim2.fromOffset(size, size)
	prizeHolder.Position = short and UDim2.fromScale(0.2, 0.5) or UDim2.fromScale(0.5, 0.5)
	Kit.Sprite(prizeHolder, "Radial", UDim2.fromScale(1.35, 1.35), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Tone[prize.Rarity], ImageTransparency = 0.6 })
	energy(prizeHolder, prize.Rarity, UDim2.fromScale(1.25, 1.25), UDim2.fromScale(0.5, 0.5))
	local view = prize.Kind ~= "Guante" and Figure.Create(prizeHolder, prize.Kind, item, UDim2.fromScale(1, 1), { Animated = true })
		or Preview.Create(prizeHolder, item, prize.Kind, size, true)
	view.ZIndex = 4
	for i, b in { equipNow, closeRoll } do
		b.Position = UDim2.fromScale(short and (0.56 + (i - 1) * 0.3) or (0.39 + (i - 1) * 0.22), short and 0.8 or 0.97)
	end
	result.Visible = true
	Kit.Pop(result, 0.7)
	equipConnection = equipNow.Activated:Connect(function()
		if data.Preview then return end
		EquipEvent:FireServer(prize.Kind, prize.Id)
		equipNow.Text = "¡EQUIPADO!"
	end)
end
CrateShown.OnClientEvent:Connect(function(data) task.spawn(spin, data) end)
-- Solo Studio: muestra un resultado ficticio, sin compra ni concesión ni persistencia.
if RunService:IsStudio() then
	local preview = new("BindableEvent", { Name = "PreviewCaja" }, rollGui)
	preview.Event:Connect(function(id, rarity)
		local crate = Cosmetics.CrateById[id] or Cosmetics.Crates[1]
		local cells, pool = {}, Cosmetics.Pool(crate, rarity or "Legendario")
		for i = 1, Cosmetics.Roulette.Cells do cells[i] = pool[(i - 1) % #pool + 1] end
		local prize = table.clone(cells[Cosmetics.Roulette.WinnerIndex])
		prize.Rarity = rarity or "Legendario"
		task.spawn(spin, { Crate = crate.Id, Strip = cells, Prize = prize, Preview = true })
	end)
end

---------------------------------------------------------------- equipo (inventario)
local TABS = { { "Guante", "GUANTES" }, { "Aura", "AURAS" }, { "Remate", "REMATES" }, { "Pose", "POSES" }, { "Festejo", "FESTEJOS" }, { "Entrada", "ENTRADAS" } }
local RANK = { Mitico = 1, Legendario = 2, Epico = 3, Raro = 4, Comun = 5 }
local tab, selected, returnTo = "Guante", {}, nil
local fillGrid, fillSide
local inventory
inventory = Kit.Window(screen("Equipo", 34), "Equipo", "EQUIPO", function(canvas, phone)
	local sw, sh = phone and 196 or 440, phone and 324 or 720
	local k = phone and 17 or 34
	local stop
	local side = box(canvas, phone and 34 or 50, phone and 60 or 140, sw, sh, { Name = "Elegido" })
	local tabButtons = {}
	local gw, gh = phone and 140 or 247, phone and 132 or 202
	for i, info in ipairs(TABS) do
		local b = new("TextButton", { Name = info[1], Text = info[2], TextSize = phone and 11 or 17, Size = phone and UDim2.fromOffset(95, 34) or UDim2.fromOffset(164, 54),
			Position = phone and UDim2.fromOffset(244 + (i - 1) * 100, 60) or UDim2.fromOffset(520 + (i - 1) * 174, 140) }, canvas)
		Kit.Button(b, "Naranja", { Cut = phone and 8 or 12, Glow = 0.5, NoHover = true })
		tabButtons[info[1]] = b
		b.Activated:Connect(function()
			tab = info[1]
			fillGrid()
			fillSide()
		end)
	end
	local grid = phone and scroller(canvas, true, 236, 98, 618, 296, gw, gh, 10) or scroller(canvas, false, 512, 206, 1058, 676, gw, gh, 14)

	-- Panel de la izquierda: tu boxeador con el objeto elegido puesto.
	fillSide = function()
		if not inventory or not inventory.Back.Visible then return end
		if stop then stop() stop = nil end
		clear(side)
		local item = selected[tab] or Cosmetics.Item(tab, equippedId(tab))
		local rarity = item.Rarity
		Kit.Skin(side, "Marco" .. rarity, { Cut = sw * 0.06, Glow = rarity == "Comun" and 0.4 or 0.9 })
		text(side, Kit.Upper(item.Name), k * 0.8, White, sw * 0.06, sh * 0.035, sw * 0.88, k)
		text(side, rarityName(rarity), k * 0.6, Tone[rarity], 0, sh * 0.035 + k * 1.05, sw, k * 0.7)
		local stage = box(side, sw * 0.04, sh * 0.14, sw * 0.92, sh * 0.69)
		Kit.Sprite(stage, "Radial", UDim2.fromScale(1.25, 1.05), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ScaleType = Enum.ScaleType.Stretch, ImageColor3 = Tone[rarity], ImageTransparency = 0.72 })
		if tab == "Guante" then energy(stage, rarity, UDim2.fromScale(1.06, 1.06), UDim2.fromScale(0.5, 0.5)) end
		local view
		view, stop = Figure.Create(stage, tab, item, UDim2.fromScale(1, 1), { Animated = true, Distance = 1.1, Glove = tab == "Guante" and item or nil })
		view.ZIndex = 4
		local has, on = owned()[tab][item.Id], item.Id == equippedId(tab)
		if not has then
			local crate = item.OnlyCrate and Cosmetics.CrateById[item.OnlyCrate]
			text(side, item.Pase and "Del pase de temporada (premium)" or crate and "Solo en la " .. crate.Name or "Sale en las cajas", k * 0.46, UI.Muted, 0, sh * 0.795, sw, k * 0.6)
		end
		local b = new("TextButton", { Name = "Accion", Text = on and "EQUIPADO" or has and "EQUIPAR" or item.Pase and "VER PASE" or "VER CAJAS", TextSize = k * 0.8, Position = UDim2.fromOffset(sw * 0.12, sh * 0.85),
			Size = UDim2.fromOffset(sw * 0.76, sh * 0.11) }, side)
		Kit.Button(b, on and "Verde" or has and "Naranja" or "Azul", { Cut = k * 0.45, Glow = 0.6 })
		b.Activated:Connect(function()
			if not has then
				returnTo = "tienda"
				local wanted = item.Pase and "Temporada" or "Cajas"
				if shopTab ~= wanted then shopTab = wanted shop.Redraw() end
				inventory.Close()
			elseif not on then
				EquipEvent:FireServer(tab, item.Id)
			end
		end)
	end
	fillGrid = function()
		if not inventory or not inventory.Back.Visible then return end
		clear(grid)
		local mine, wearing = owned(), equippedId(tab)
		for i, item in ipairs(Cosmetics[Cosmetics.KindInfo[tab].Items]) do
			local has, on = mine[tab][item.Id], item.Id == wearing
			local card = itemCard(grid, tab, item, gw, gh, { Silhouette = not has, Glow = on and 1 or 0.2 })
			card.LayoutOrder = (on and 0 or has and 1000 or 10000) + RANK[item.Rarity] * 100 + i
			if on then
				local tag = box(card, gw * 0.18, -gh * 0.06, gw * 0.64, gh * 0.14, { ZIndex = 5 })
				Kit.Skin(tag, "BotonVerde", { Cut = phone and 5 or 7 })
				text(tag, "EQUIPADO", gh * 0.065, White, 0, 0, gw * 0.64, gh * 0.14, { ZIndex = 6 })
			elseif not has then
				Kit.Sprite(card, "Candado", gh * 0.2, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -gw * 0.06, 0, gh * 0.06), ZIndex = 6 })
			end
			local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, card)
			hit.Activated:Connect(function()
				selected[tab] = item
				fillSide()
			end)
		end
		for kind, b in pairs(tabButtons) do
			Kit.SetSkin(b, kind == tab and "BotonNaranja" or "VidrioAcero", kind == tab and 0.5 or 0)
			b.TextColor3 = kind == tab and White or UI.Muted
		end
	end
	if inventory then
		fillGrid()
		fillSide()
	end
end)
local function openInventory()
	inventory.Open()
	fillGrid()
	fillSide()
end
-- Abre el equipo en un objeto (desde la tienda o el contenido de una caja); al cerrar se regresa a donde estaba.
function showItem(kind, item, from)
	tab, selected[kind], returnTo = kind, item, from
	shop.Back.Visible, detail.Back.Visible = false, false
	openInventory()
end
inventory.OnClose = function()
	table.clear(selected)
	local to = returnTo
	returnTo = nil
	if to == "contenido" then detail.Open() elseif to then shop.Open() end
end
for _, info in ipairs(Cosmetics.Kinds) do
	player:GetAttributeChangedSignal(info.Attr):Connect(function()
		fillGrid()
		fillSide()
	end)
end
player:GetAttributeChangedSignal("Inventario"):Connect(function()
	fillGrid()
	fillSide()
end)
invButton.Activated:Connect(openInventory)
-- Solo Studio: abre una ventana para revisarla (en el simulador de celular no llegan los clics automáticos).
if RunService:IsStudio() then
	new("BindableEvent", { Name = "PreviewVentana" }, rollGui).Event:Connect(function(name, kind)
		shop.Back.Visible, detail.Back.Visible, inventory.Back.Visible, rollBack.Visible = false, false, false, false
		if name == "Tienda" then openShop(kind or "Cajas")
		elseif name == "Contenido" then showDetail(Cosmetics.CrateById[kind] or Cosmetics.Crates[1])
		elseif name == "Equipo" then
			tab = kind or "Guante"
			openInventory()
		end
	end)
end

-- El mostrador de la tienda en el lobby abre esta misma ventana (ProximityPrompt «TiendaCajas»).
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	if prompt.Name == "TiendaCajas" then shop.Open() end
end)

-- EQUIPO y CAJAS se esconden al pelear y, en celular, al usar un aparato (ahí van sus botones).
local function showButtons()
	local character = player.Character
	local fighting = character and character:GetAttribute("EnPelea") == true
	buttons.Visible = not fighting and not (player:GetAttribute("Aparato") and game:GetService("UserInputService").TouchEnabled)
end
player:GetAttributeChangedSignal("Aparato"):Connect(showButtons)

-- Al empezar una pelea se cierran la tienda y el equipo (la ruleta en curso sigue).
local function watchFight(character)
	character:GetAttributeChangedSignal("EnPelea"):Connect(function()
		if character:GetAttribute("EnPelea") == true then
			returnTo = nil
			shop.Back.Visible, detail.Back.Visible, inventory.Back.Visible = false, false, false
		end
		showButtons()
	end)
	showButtons()
end
if player.Character then watchFight(player.Character) end
player.CharacterAdded:Connect(watchFight)
