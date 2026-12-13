-- Tienda de cajas, ruleta de apertura e inventario (2026-12-09). Solo cosméticos.
-- El servidor decide el premio ANTES de girar; esta ruleta solo lo muestra. Las casillas de relleno
-- también las sortea el servidor con las probabilidades reales de la caja.
-- Las probabilidades de cada rareza y de cada objeto se muestran antes de comprar.
-- Las cajas con Robux solo aparecen si PolicyService las permite (atributo CajasPagadasPermitidas).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Cosmetics = require(Config:WaitForChild("Cosmetics"))
local Combat = require(Config:WaitForChild("Combat"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local CratePreview=require(ReplicatedStorage:WaitForChild("CratePreview"))
local UI = Theme.UI
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CrateFunction = Remotes:WaitForChild("Cajas")
local EquipEvent = Remotes:WaitForChild("Equipar")
local CrateShown = Remotes:WaitForChild("CajaAbierta")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "Cajas", false, 30, true
gui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------------------- utilidades
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function label(parent, text, size, color, props)
	local l = new("TextLabel", { BackgroundTransparency = 1, Text = text, TextColor3 = color or Color3.new(1, 1, 1),
		Font = UI.TitleFont, TextSize = size, TextWrapped = true }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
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

local function owned()
	-- Inventario = «guantes|remates|festejos» (ids separados por comas).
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
	end
	return set
end

-- Ícono de un objeto: guante = bola del color del guante; remate = estrella del color del destello.
local function itemIcon(parent, kind, item, size)
	local holder = new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local preview=require(ReplicatedStorage.CosmeticPreview).Create(holder,item,kind,size)

	return holder
end

local function rarityOf(item) return Cosmetics.Rarities[item.Rarity] end

-- Tarjeta de un objeto con el color de su rareza en borde y fondo.
local function itemCard(parent, kind, item, width, height)
	local r = rarityOf(item)
	local card = new("Frame", { Size = UDim2.fromOffset(width, height), BackgroundColor3 = r.Color:Lerp(Color3.fromRGB(20, 22, 36), 0.55),
		BorderSizePixel = 0 }, parent)
	Kit.Corner(card, UDim.new(0, 12))
	Kit.Stroke(card, r.Color, 3, 0)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(120, 120, 120)) }, card)
	if r.Glow > 0 then
		local glow = new("Frame", { Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = r.Color,
			BackgroundTransparency = 1 - r.Glow * 0.55, BorderSizePixel = 0 }, card)
		Kit.Corner(glow, UDim.new(0, 12))
		new("UIGradient", { Rotation = -90, Transparency = NumberSequence.new(0, 1) }, glow)
	end
	-- Marco de rareza de ForgeGUI encima de la tarjeta (el borde de color queda como respaldo).
	local frame = Kit.Image(card, "Marco" .. item.Rarity, UDim2.new(1, 12, 1, 12), { AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), ScaleType = Enum.ScaleType.Stretch, ZIndex = card.ZIndex + 2 })
	if frame then
		local stroke = card:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Transparency = 1 end
	end
	local icon = itemIcon(card, kind, item, math.floor(math.min(width, height) * 0.55))
	icon.AnchorPoint, icon.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8)
	local name = label(card, item.Name, 15, Color3.new(1, 1, 1), { Size = UDim2.new(1, -8, 0, 34), Position = UDim2.new(0, 4, 1, -52), TextScaled = true })
	Kit.TextStroke(name, UI.Ink, 2)
	local rl = label(card, Cosmetics.KindInfo[kind].Label .. " · " .. r.Name, 12, r.Color, { Size = UDim2.new(1, -8, 0, 16), Position = UDim2.new(0, 4, 1, -18) })
	Kit.TextStroke(rl, UI.Ink, 2)
	return card
end

local function modal(title, width, height)
	local back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Visible = false, Active = true }, gui)
	local panel = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, height) }, back)
	Kit.Panel(panel)
	new("UIScale", { Name = "EscalaKit" }, panel)
	local function fit()
	 local v=workspace.CurrentCamera.ViewportSize
	 panel.EscalaKit.Scale=1
	 panel.Size=UDim2.fromOffset(math.min(width,v.X-32),math.min(height,v.Y-60))
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	local t = label(panel, title, 30, UI.Gold, { Size = UDim2.new(1, -120, 0, 44), Position = UDim2.fromOffset(60, 8) })
	Kit.Title(t, 30, UI.Gold)
	local close = new("TextButton", { Size = UDim2.fromOffset(44, 44), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Text = "X", TextSize = 26 }, panel)
	Kit.Button(close, UI.Red, { Round = true })
	close.Activated:Connect(function() back.Visible = false end)
	back:GetPropertyChangedSignal("Visible"):Connect(function() if back.Visible then panel.Position=UDim2.fromScale(.5,.53) TweenService:Create(panel,TweenInfo.new(.18,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(.5,.5)}):Play() end end)
	return back, panel
end

---------------------------------------------------------------- botones del HUD (debajo de las monedas)
local buttons = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -Theme.Margin, 0, Theme.Margin + 52),
	Size = UDim2.fromOffset(170, 48), BackgroundTransparency = 1 }, new("ScreenGui", { Name = "CajasHUD", ResetOnSpawn = false, DisplayOrder = 6 }, player.PlayerGui))
Kit.AutoScale(buttons, 1.3)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8) }, buttons)
-- Botones oscuros con borde dorado (estilo del gym objetivo). «Equipo» abre tu inventario de guantes y remates.
-- Con imágenes de ForgeGUI: botones con piel (el ícono viene en la imagen y el texto lo pone Roblox).
local shopButton = new("TextButton", { Name = "Tienda", Size = UDim2.fromOffset(92, 42), Text = "CAJAS", TextSize = 18 }, buttons)
local invButton = new("TextButton", { Name = "Inventario", Size = UDim2.fromOffset(100, 42), Text = "EQUIPO", TextSize = 18 }, buttons)
for _, pair in ipairs({ { shopButton, "BotonCajas", "Cajas" }, { invButton, "BotonEquipo", "Equipo" } }) do
	local button, image, word = pair[1], pair[2], pair[3]
	if Kit.SkinButton(button, image) then
		button.Text, button.Size, button.TextSize = word, UDim2.fromOffset(112, 44), 17
	else
		Kit.Button(button, UI.ButtonDark, { StrokeColor = UI.PanelStroke, StrokeTransparency = 0, Thickness = 2, Radius = 12 })
	end
end
buttons.Size = UDim2.fromOffset(240, 48)

---------------------------------------------------------------- tienda
local shopBack, shopPanel = modal("GUANTES DE CAJA", 1000, 600)
label(shopPanel,"Invierno 2026 · exclusivos Leyenda · 12 dic–31 ene (UTC)",13,UI.Muted,{Size=UDim2.new(1,-40,0,18),Position=UDim2.fromOffset(20,43)})
-- Contenido con desplazamiento vertical: vitrina de guantes por rareza arriba y las cajas abajo.
local shopScroll = new("ScrollingFrame", { CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollBarThickness=6, BorderSizePixel=0,
	Position = UDim2.fromOffset(16, 64), Size = UDim2.new(1, -32, 1, -92), BackgroundTransparency = 1 }, shopPanel)
new("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, shopScroll)
new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, shopScroll)
local showcase = new("ScrollingFrame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 262), BackgroundTransparency = 1, BorderSizePixel = 0,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 4, ScrollingDirection = Enum.ScrollingDirection.X }, shopScroll)
local showcaseList = new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 14), VerticalAlignment = Enum.VerticalAlignment.Center }, showcase)
-- Centrada si cabe; si no (celular), alineada a la izquierda para poder deslizar hasta la primera tarjeta.
local function alignShowcase()
	local fits = showcaseList.AbsoluteContentSize.X + 20 <= showcase.AbsoluteSize.X
	showcaseList.HorizontalAlignment = fits and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
end
showcaseList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(alignShowcase)
showcase:GetPropertyChangedSignal("AbsoluteSize"):Connect(alignShowcase)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, showcase)
local cratesRow = new("Frame", { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 440), BackgroundTransparency = 1 }, shopScroll)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 16) }, cratesRow)

-- Tarjeta de vitrina: marco del color de la rareza con brillo, guante grande al centro y el nombre abajo.
local function rarityCard(parent, item, order)
	local r = rarityOf(item)
	local holder = new("Frame", { Size = UDim2.fromOffset(170, 236), BackgroundTransparency = 1, LayoutOrder = order }, parent)
	-- Brillo: dos halos del color de la rareza detrás de la tarjeta (más fuerte en las raras).
	for i, grow in ipairs({ 14, 6 }) do
		local halo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, grow, 1, grow),
			BackgroundColor3 = r.Color, BackgroundTransparency = 1 - (0.12 + r.Glow * 0.28) * i, BorderSizePixel = 0 }, holder)
		Kit.Corner(halo, UDim.new(0, 16 + grow / 2))
	end
	local card = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(14, 16, 28), BorderSizePixel = 0 }, holder)
	Kit.Corner(card, UDim.new(0, 14))
	Kit.Stroke(card, r.Color, 3, 0)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, r.Color:Lerp(Color3.fromRGB(14, 16, 28), 0.35)),
		ColorSequenceKeypoint.new(0.6, r.Color:Lerp(Color3.fromRGB(14, 16, 28), 0.8)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 18)) }) }, card)
	-- Rayos de luz detrás del guante
	local rays = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(150, 150),
		BackgroundColor3 = r.Color, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, card)
	Kit.Corner(rays, UDim.new(1, 0))
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }) }, rays)
	local view = require(ReplicatedStorage.CosmeticPreview).Create(card, item, "Guante", 158)
	view.AnchorPoint, view.Position, view.ZIndex = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 34), 3
	if item.Rarity == "Mitico" then
		-- Corona dorada sobre la tarjeta (con piezas: la fuente no trae el símbolo).
		local crown = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -4), Size = UDim2.fromOffset(46, 30), BackgroundTransparency = 1, ZIndex = 6 }, holder)
		local band = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = UI.Gold, ZIndex = 7 }, crown)
		Kit.Corner(band, UDim.new(0, 3))
		Kit.Stroke(band, UI.Ink, 2, 0)
		for i, x in ipairs({ 0.14, 0.5, 0.86 }) do
			local spike = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, i == 2 and 0.36 or 0.46, 0), Size = UDim2.fromOffset(i == 2 and 15 or 12, i == 2 and 15 or 12),
				Rotation = 45, BackgroundColor3 = UI.Gold, ZIndex = 6 }, crown)
			Kit.Stroke(spike, UI.Ink, 2, 0)
			local gem = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = Color3.fromRGB(255, 70, 80), ZIndex = 8 }, spike)
		end
	end
	-- Rareza arriba, como en la referencia.
	local pill = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(120, 24),
		BackgroundColor3 = r.Color, ZIndex = 4 }, card)
	Kit.Corner(pill, UDim.new(1, 0))
	local upper = string.upper(r.Name):gsub("á", "Á"):gsub("é", "É"):gsub("í", "Í"):gsub("ó", "Ó"):gsub("ú", "Ú")
	local rl = label(pill, upper, 16, Color3.new(1, 1, 1), { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	Kit.TextStroke(rl, UI.Ink, 1.5)
	local name = label(card, item.Name, 18, Color3.new(1, 1, 1), { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -12, 0, 32), TextScaled = true, ZIndex = 4 })
	Kit.TextStroke(name, UI.Ink, 2)
	return holder
end
for i, id in ipairs(Cosmetics.Showcase or {}) do
	local item = Cosmetics.GloveById[id]
	if item then rarityCard(showcase, item, i) end
end

-- Probabilidades por rareza en cápsulas del color de cada rareza (suman 100 %).
local function oddsCapsules(parent, crate)
	local box = new("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1 }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)
	for i, rarity in ipairs(Cosmetics.RarityOrder) do
		local odds = crate.Odds[rarity] or 0
		if odds > 0 then
			local r = Cosmetics.Rarities[rarity]
			local cap = new("Frame", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = r.Color:Lerp(Color3.new(0, 0, 0), 0.25), LayoutOrder = i }, box)
			Kit.Corner(cap, UDim.new(1, 0))
			Kit.Stroke(cap, r.Color:Lerp(Color3.new(1, 1, 1), 0.35), 1.5, 0.1)
			new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)) }, cap)
			new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, cap)
			local t = label(cap, r.Name .. " " .. pct(odds), 14, Color3.new(1, 1, 1), { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X })
			Kit.TextStroke(t, UI.Ink, 1.5)
		end
	end
	return box
end
local notice = label(shopPanel, "", 16, Color3.new(1, 1, 1), { Size = UDim2.new(1, -40, 0, 22), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6) })
Kit.TextStroke(notice, UI.Ink, 2)
local function say(text)
	notice.Text = text
	task.delay(3, function() if notice.Text == text then notice.Text = "" end end)
end

-- Lista de objetos de una caja con la probabilidad de cada uno (rareza / objetos de esa rareza).
local detailBack, detailPanel = modal("Objetos y probabilidades", 760, 540)
local detailList = new("ScrollingFrame", { Position = UDim2.fromOffset(20, 62), Size = UDim2.new(1, -40, 1, -80), BackgroundTransparency = 1,
	ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, detailPanel)
new("UIGridLayout", { CellSize = UDim2.fromOffset(160, 190), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, detailList)
local function showDetail(crate)
	for _, c in ipairs(detailList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	local order = 0
	for i = #Cosmetics.RarityOrder, 1, -1 do
		local rarity = Cosmetics.RarityOrder[i]
		local odds = crate.Odds[rarity] or 0
		local pool = Cosmetics.Pool(crate, rarity)
		for _, entry in ipairs(odds > 0 and pool or {}) do
			local item = Cosmetics.Item(entry.Kind, entry.Id)
			local card = itemCard(detailList, entry.Kind, item, 160, 190)
			order += 1
			card.LayoutOrder = order
			local p = label(card, pct(math.floor(odds / #pool * 1000 + 0.5) / 1000), 14, Color3.new(1, 1, 1),
				{ Size = UDim2.fromOffset(70, 20), Position = UDim2.fromOffset(6, 4), TextXAlignment = Enum.TextXAlignment.Left })
			Kit.TextStroke(p, UI.Ink, 2)
		end
	end
	detailBack.Visible = true
end

local spin -- se define abajo
local busy = false
local function buildShop()
	for _, c in ipairs(cratesRow:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	local paidAllowed = player:GetAttribute("CajasPagadasPermitidas") == true
	for _, crate in ipairs(Cosmetics.Crates) do
		if crate.Premium and not paidAllowed then continue end
		local card = new("Frame", { Size = UDim2.fromOffset(300, 430), BackgroundColor3 = crate.Color:Lerp(Color3.fromRGB(20, 22, 36), 0.55) }, cratesRow)
		Kit.Corner(card, UDim.new(0, 16))
		Kit.Stroke(card, crate.Premium and UI.Gold or crate.Color, 3, 0)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(110, 110, 120)) }, card)
  local boxHolder=new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,140),Position=UDim2.fromOffset(0,0)},card)
  CratePreview.Create(boxHolder,crate)
		local name = label(card, crate.Name, 24, Color3.new(1, 1, 1), { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 140) })
		Kit.Title(name, 24)
		if crate.Premium then
			local tag = label(card, "PREMIUM · objetos exclusivos", 13, UI.Gold, { Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 171) })
			Kit.TextStroke(tag, UI.Ink, 2)
		end
		local capsules = oddsCapsules(card, crate)
		capsules.Position = UDim2.fromOffset(0, 196)
		capsules.Size = UDim2.new(1, 0, 0, 66)
		new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, capsules)
  local see = new("TextButton", { Size = UDim2.new(1, -28, 0, 36), Position = UDim2.fromOffset(14, 272), Text = "Ver objetos y %", TextSize = 16 }, card)
		Kit.Button(see, UI.Blue)
		see.Activated:Connect(function() showDetail(crate) end)
		local priceText = crate.Currency == "Monedas" and ("MONEDAS " .. crate.Price) or ("R$ " .. (crate.RobuxPrice or "?"))
		local buy = new("TextButton", { Size = UDim2.new(1, -28, 0, 54), Position = UDim2.fromOffset(14, 318), Text = "Abrir · " .. priceText, TextSize = 22 }, card)
		if not Kit.SkinButton(buy, "BotonAbrir") then Kit.Button(buy, crate.Premium and UI.Gold or UI.Green, { TextColor = Color3.new(1, 1, 1) }) end
		if crate.Premium and (not crate.ProductId or crate.ProductId == 0) then
			buy.Text = "Próximamente"
			buy.BackgroundColor3 = Color3.fromRGB(110, 110, 120)
			local skin = buy:FindFirstChild("Piel")
			if skin then skin.ImageColor3 = Color3.fromRGB(140, 140, 150) end
		end
		local hint = label(card, crate.Premium and "Se compra con Robux" or "Se compra con monedas del juego", 13, UI.Muted,
			{ Size = UDim2.new(1, -16, 0, 18), Position = UDim2.new(0, 8, 1, -30) })
		Kit.TextStroke(hint, UI.Ink, 2)
		buy.Activated:Connect(function()
			if busy then return end
			busy = true
			local ok, result = pcall(function() return CrateFunction:InvokeServer(crate.Premium and "Comprar" or "Abrir", crate.Id) end)
			busy = false
			if not ok or not result then say("No se pudo, intenta otra vez") return end
			if result.Error then say(result.Error) return end
			if result.Prompted then return end
			shopBack.Visible = false
			spin(result)
		end)
	end
end
player:GetAttributeChangedSignal("CajasPagadasPermitidas"):Connect(buildShop)
buildShop()
shopButton.Activated:Connect(function() buildShop() shopBack.Visible = true end)

---------------------------------------------------------------- ruleta
local rollBack = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 10, 20), BackgroundTransparency = 0.15, Visible = false, Active = true }, gui)
local rollTitle = label(rollBack, "", 36, UI.Gold, { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(700, 50), Position = UDim2.new(0.5, 0, 0.16, 0) })
Kit.Title(rollTitle, 36, UI.Gold)
local window = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(0.92, 0, 0, 190),
	BackgroundColor3 = Color3.fromRGB(16, 18, 32), ClipsDescendants = true }, rollBack)
Kit.Corner(window, UDim.new(0, 14))
Kit.Stroke(window, Color3.new(1, 1, 1), 2, 0.6)
local strip = new("Frame", { Size = UDim2.new(0, 0, 1, -20), Position = UDim2.fromOffset(0, 10), BackgroundTransparency = 1 }, window)
-- Bordes oscurecidos a los lados (las casillas entran y salen en sombra).
for _, side in ipairs({ 0, 1 }) do
	local shade = new("Frame", { AnchorPoint = Vector2.new(side, 0), Position = UDim2.fromScale(side, 0), Size = UDim2.new(0.18, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(8, 10, 20), BorderSizePixel = 0, ZIndex = 5 }, window)
	new("UIGradient", { Rotation = side == 0 and 0 or 180, Transparency = NumberSequence.new(0, 1) }, shade)
end
local marker = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(4, 220),
	BackgroundColor3 = UI.Gold, BorderSizePixel = 0, ZIndex = 8 }, rollBack)
Kit.Stroke(marker, UI.Ink, 2, 0.2)
for _, y in ipairs({ 0, 1 }) do
	label(marker, y == 0 and "▼" or "▲", 26, UI.Gold, { AnchorPoint = Vector2.new(0.5, y), Position = UDim2.new(0.5, 0, y, y == 0 and -4 or 4),
		Size = UDim2.fromOffset(30, 26), ZIndex = 8 })
end
local skip = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.45, 130), Size = UDim2.fromOffset(200, 50), Text = "Saltar ⏩", TextSize = 22 }, rollBack)
Kit.Button(skip, UI.Blue)
Kit.AutoScale(skip)
local flashFrame = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9 }, rollBack)
local result = new("Frame", { Name="Premio3D", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.45, 110), Size = UDim2.fromOffset(520, 150),
	BackgroundTransparency = 1, Visible = false, ZIndex = 10 }, rollBack)
-- Premio adaptable: botones a tamaño táctil real, sin escala diminuta.
local prizeView
local resultTitle = label(result, "", 30, Color3.new(1, 1, 1), { Size = UDim2.new(1, 0, 0, 38), ZIndex = 10 })
Kit.Title(resultTitle, 30)
local resultSub = label(result, "", 18, UI.Muted, { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 38), ZIndex = 10 })
Kit.TextStroke(resultSub, UI.Ink, 2)
local equipNow = new("TextButton", { Size = UDim2.fromOffset(200, 52), Position = UDim2.new(0.5, -210, 0, 80), Text = "Equipar", TextSize = 22, ZIndex = 10 }, result)
if not Kit.SkinButton(equipNow, "BotonEquipar") then Kit.Button(equipNow, UI.Green) end
local closeRoll = new("TextButton", { Size = UDim2.fromOffset(200, 52), Position = UDim2.new(0.5, 10, 0, 80), Text = "Cerrar", TextSize = 22, ZIndex = 10 }, result)
if not Kit.SkinButton(closeRoll, "BotonCerrar") then Kit.Button(closeRoll, UI.Red) end
closeRoll.Activated:Connect(function() rollBack.Visible = false end)

local skipping = false
skip.Activated:Connect(function() skipping = true end)

-- En pantallas bajas (celular) la ruleta se escala para que se vean más casillas y el título no se tape.
local rollScale = Instance.new("UIScale")
rollScale.Parent = window
local function layoutRoll()
	local s = math.clamp(camera.ViewportSize.Y / 720, 0.55, 1)
	rollScale.Scale = s
	window.Size = UDim2.new(0.92 / s, 0, 0, 190)
	rollTitle.AnchorPoint, rollTitle.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.45, -100 * s)
	rollTitle.TextSize = math.floor(36 * math.max(s, 0.7))
	marker.Size = UDim2.fromOffset(4, 220 * s)
	skip.Position = UDim2.new(0.5, 0, 0.45, 112 * s)
	result.Position = UDim2.new(0.5, 0, 0.45, 104 * s)
	return s
end

local CELL, GAP = Cosmetics.Roulette.CellWidth, 8
local current
local equipConnection
local function opening(crate)
 window.Visible=false marker.Visible=false skip.Visible=false
 local holder=new("Frame",{Name="Apertura3D",BackgroundTransparency=1,Position=UDim2.fromScale(.15,.05),Size=UDim2.fromScale(.7,.82)},rollBack)
 local preview=CratePreview.Create(holder,crate)
 local C=Cosmetics.Opening local started=os.clock()
 while os.clock()-started<C.ShakeSeconds do
  local t=os.clock()-started preview.Set(0,math.sin(t*55)*C.ShakeRadians*(t/C.ShakeSeconds))
  RunService.RenderStepped:Wait()
 end
 started=os.clock()
 while os.clock()-started<C.OpenSeconds do
  local t=math.clamp((os.clock()-started)/C.OpenSeconds,0,1) preview.Set(1-(1-t)^3,0) RunService.RenderStepped:Wait()
 end
 flashFrame.BackgroundColor3=crate.Color flashFrame.BackgroundTransparency=.15
 TweenService:Create(flashFrame,TweenInfo.new(C.FlashSeconds),{BackgroundTransparency=1}):Play()
 play(TICK,.65,.7) holder:Destroy()
 window.Visible=true marker.Visible=true skip.Visible=true
end
spin = function(data)
	for _, c in ipairs(strip:GetChildren()) do c:Destroy() end
	local crate = Cosmetics.CrateById[data.Crate]
	rollTitle.Text = crate and crate.Name or "Caja"
	result.Visible, skip.Visible, rollBack.Visible = false, true, true
	skipping = false
	current = data
	if equipConnection then equipConnection:Disconnect() equipConnection=nil end
	if prizeView then prizeView:Destroy() prizeView=nil end
	opening(crate or Cosmetics.Crates[1])
	for i, entry in ipairs(data.Strip) do
		local item = Cosmetics.Item(entry.Kind, entry.Id)
		if item then
			local card = itemCard(strip, entry.Kind, item, CELL, 170)
			card.Position = UDim2.fromOffset((i - 1) * (CELL + GAP), 0)
			card.Name = "Casilla" .. i
		end
	end
	strip.Size = UDim2.new(0, #data.Strip * (CELL + GAP), 1, -20)
	local width = window.AbsoluteSize.X / layoutRoll()
	-- Dónde queda el centro de la casilla ganadora: un poco desviado (suspenso) y luego rebota al centro.
	local winnerCenter = (Cosmetics.Roulette.WinnerIndex - 1) * (CELL + GAP) + CELL / 2
	local overshoot = (math.random() * 0.7 - 0.35) * CELL
	local finalX = width / 2 - winnerCenter
	local startX = width / 2 - 6.5 * (CELL + GAP)
	local landX = finalX - overshoot
	local duration = Cosmetics.Roulette.SpinSeconds
	local t0 = os.clock()
	local lastCell = -1
	while true do
		local t = math.min(1, (os.clock() - t0) / duration)
		if skipping then t = 1 end
		-- Rápido al principio y frenando poco a poco (ease out quíntico).
		local e = 1 - (1 - t) ^ 5
		local x = startX + (landX - startX) * e
		strip.Position = UDim2.fromOffset(x, 10)
		local cell = math.floor((width / 2 - x) / (CELL + GAP))
		if cell ~= lastCell and not skipping then
			lastCell = cell
			play(TICK, 0.35, 1.1 + 0.3 * (1 - e))
		end
		if t >= 1 then break end
		RunService.RenderStepped:Wait()
	end
	-- Rebote final al centro exacto de la casilla ganadora.
	TweenService:Create(strip, TweenInfo.new(skipping and 0.05 or 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(finalX, 10) }):Play()
	task.wait(skipping and 0.05 or 0.45)
	if current ~= data then return end
	local prize = data.Prize
	local item = Cosmetics.Item(prize.Kind, prize.Id)
	local r = Cosmetics.Rarities[prize.Rarity]
	-- Destello y sonido según la rareza (más fuerte para Legendario y Mítico).
	local big = prize.Rarity == "Legendario" or prize.Rarity == "Mitico"
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = r.Color, big and 0.1 or 0.5
	TweenService:Create(flashFrame, TweenInfo.new(big and 0.9 or 0.45), { BackgroundTransparency = 1 }):Play()
	local winnerCard = strip:FindFirstChild("Casilla" .. Cosmetics.Roulette.WinnerIndex)
	if winnerCard then
		Kit.Pop(winnerCard, 0.8)
		Kit.Stroke(winnerCard, UI.Gold, 5, 0)
	end
	local sounds = Combat.Sounds
	play(sounds.ImpactoContra[1], 0.7, big and 0.6 or 1)
	if big then
		play(sounds.Heavy, 0.9, 0.5)
		task.delay(0.15, function() play(sounds.Whoosh, 0.6, 0.7) end)
	elseif prize.Rarity == "Epico" then
		play(sounds.Heavy, 0.6, 0.8)
	end
	skip.Visible = false
	resultTitle.Text = "¡" .. item.Name .. "!"
	resultTitle.TextColor3 = r.Color
	resultSub.Text = Cosmetics.KindInfo[prize.Kind].Label .. " " .. r.Name
		.. (data.Duplicate and ("  ·  Repetido: +" .. data.Refund .. " 💰") or "  ·  ¡Nuevo!")
	equipNow.Visible = true
	equipNow.Text = "Equipar"
 window.Visible=false marker.Visible=false rollTitle.Text="TU PREMIO"
 result.AnchorPoint=Vector2.new(.5,.5) result.Position=UDim2.fromScale(.5,.52) result.Size=UDim2.fromScale(.9,.86)
 local short=camera.ViewportSize.Y<450
 local side=short and .4 or 0
 resultTitle.Position=UDim2.fromScale(side,.08) resultTitle.Size=UDim2.fromScale(1-side,.16) resultTitle.TextScaled=true
 resultSub.Position=UDim2.fromScale(side,.29) resultSub.Size=UDim2.fromScale(1-side,.16) resultSub.TextScaled=true
 local size=math.min(camera.ViewportSize.Y*(short and .66 or .38),camera.ViewportSize.X*.45)
 prizeView=require(ReplicatedStorage.CosmeticPreview).Create(result,item,prize.Kind,size)
 prizeView.AnchorPoint=Vector2.new(.5,.5) prizeView.Position=short and UDim2.fromScale(.2,.48) or UDim2.fromScale(.5,.55) prizeView.ZIndex=10
 for i,b in {equipNow,closeRoll} do b.AnchorPoint=Vector2.new(.5,1) b.Position=UDim2.fromScale(short and (.54+(i-1)*.3) or (.25+(i-1)*.5),.98) b.Size=UDim2.new(short and .27 or .46,0,0,44) b.TextSize=18 end
 result.Visible = true
	Kit.Pop(result, 0.7)
	equipConnection=equipNow.Activated:Connect(function()
		if data.Preview then return end
		EquipEvent:FireServer(prize.Kind, prize.Id)
		equipNow.Text = "¡Equipado!"
	end)
end
CrateShown.OnClientEvent:Connect(function(data) task.spawn(spin, data) end)
-- Solo Studio: muestra un resultado ficticio, sin compra ni concesión ni persistencia.
if RunService:IsStudio() then
 local preview=Instance.new("BindableEvent") preview.Name="PreviewCaja" preview.Parent=gui
 preview.Event:Connect(function(id)
  local crate=Cosmetics.CrateById[id] or Cosmetics.Crates[1]
  local strip={} local pool=Cosmetics.Pool(crate,"Legendario")
  for i=1,Cosmetics.Roulette.Cells do strip[i]=pool[(i-1)%#pool+1] end
  local prize=table.clone(strip[Cosmetics.Roulette.WinnerIndex]) prize.Rarity="Legendario"
  task.spawn(function() spin({Crate=crate.Id,Strip=strip,Prize=prize,Preview=true}) equipNow.Visible=false end)
 end)
end

---------------------------------------------------------------- inventario
local invBack, invPanel = modal("TU EQUIPO", 900, 560)
local tab = "Guante"
local tabs = new("ScrollingFrame", { CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.X, ScrollBarThickness=3, BorderSizePixel=0, Position = UDim2.fromOffset(20, 60), Size = UDim2.new(1, -40, 0, 44), BackgroundTransparency = 1 }, invPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, tabs)
local grid = new("ScrollingFrame", { Position = UDim2.fromOffset(20, 114), Size = UDim2.new(1, -40, 1, -132), BackgroundTransparency = 1,
	ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, invPanel)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6) }, grid)
new("UIGridLayout", { CellSize = UDim2.fromOffset(150, 186), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
local tabButtons = {}
local function buildInventory()
	for _, c in ipairs(grid:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	local mine = owned()
	local info = Cosmetics.KindInfo[tab]
	local list = {}
	for _,item in Cosmetics[info.Items] do table.insert(list,{item=item,kind=tab}) end
	if tab=="Entrada" then for _,item in Cosmetics.Poses do table.insert(list,{item=item,kind="Pose"}) end end
	local equipped = player:GetAttribute(info.Attr) or info.Default
	local count, total = 0, 0
	for i, entry in ipairs(list) do
		local item,kind=entry.item,entry.kind
		local equipped=player:GetAttribute(Cosmetics.KindInfo[kind].Attr) or Cosmetics.KindInfo[kind].Default
		total += 1
		local has = mine[kind][item.Id]
		if has then count += 1 end
		local card = itemCard(grid, kind, item, 150, 186)
		card.LayoutOrder = (has and 0 or 1000) + i
		if not has then
			new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 4 }, card)
			label(card, "BLOQUEADO", 12, nil, { Size = UDim2.fromScale(1, 0.6), ZIndex = 5 })
		else
			local isOn = item.Id == equipped
			local b = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6 }, card)
			if isOn then
				local tag = label(card, "EQUIPADO", 13, Color3.new(1, 1, 1), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
					Size = UDim2.fromOffset(90, 20), BackgroundTransparency = 0, BackgroundColor3 = UI.Green, ZIndex = 5 })
				Kit.Corner(tag, UDim.new(1, 0))
			end
			b.Activated:Connect(function()
				EquipEvent:FireServer(kind, item.Id)
			end)
		end
	end
	for kind, button in pairs(tabButtons) do
		button.BackgroundColor3 = kind == tab and UI.Gold or UI.Blue
	end
	tabButtons[tab].Text = (tab=="Entrada" and "Entradas/Poses" or info.Label) .. " " .. count .. "/" .. total
end
for _, kindInfo in ipairs(Cosmetics.Kinds) do
	if kindInfo.Kind=="Pose" then continue end
	local kind = kindInfo.Kind
	local b = new("TextButton", { Size = UDim2.fromOffset(kind=="Entrada" and 210 or 158, 44), Text = kind=="Entrada" and "Entradas/Poses" or kindInfo.Label, TextSize = 17 }, tabs)
	Kit.Button(b, UI.Blue)
	tabButtons[kind] = b
	b.Activated:Connect(function() tab = kind buildInventory() end)
end
local hintInv = label(invPanel, "Solo cambian el aspecto: no dan daño, velocidad ni stats. Festejo: al ganar y con la tecla G en el lobby.", 14, UI.Muted,
	{ Size = UDim2.new(1, -40, 0, 20), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4) })
Kit.TextStroke(hintInv, UI.Ink, 2)
for _, attr in ipairs({ "Inventario", "GuanteEquipado", "RemateEquipado", "FestejoEquipado", "AuraEquipada", "EntradaEquipada", "PoseEquipada" }) do
	player:GetAttributeChangedSignal(attr):Connect(buildInventory)
end
invButton.Activated:Connect(function() buildInventory() invBack.Visible = true end)
buildInventory()

-- El mostrador de la tienda en el lobby abre esta misma ventana (ProximityPrompt «TiendaCajas»).
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	if prompt.Name == "TiendaCajas" then buildShop() shopBack.Visible = true end
end)

-- Al empezar una pelea se cierran la tienda y el inventario (la ruleta en curso sigue).
local function watchFight(character)
	character:GetAttributeChangedSignal("EnPelea"):Connect(function()
		local fighting = character:GetAttribute("EnPelea") == true
		if fighting then
			shopBack.Visible, detailBack.Visible, invBack.Visible = false, false, false
		end
		-- En pelea se esconden los botones de cajas (en celular quedan junto a los de combate).
		buttons.Visible = not fighting
	end)
end
if player.Character then watchFight(player.Character) end
player.CharacterAdded:Connect(watchFight)
