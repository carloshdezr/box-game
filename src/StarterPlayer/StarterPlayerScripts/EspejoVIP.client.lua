-- Espejo de prueba de la sala VIP (2026-12-21): panel a la derecha (el personaje se sigue viendo) con los guantes,
-- auras y festejos del juego. Al tocar uno, el servidor te lo pone un rato (MonetizationService → EspejoVIP); no se
-- compra ni se guarda nada. Se quita con «QUITAR», con la X, al salir de la sala o a los Config/Monetizacion → VIPMirror.Seconds.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Cosmetics = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Cosmetics"))
local Tone = Kit.Tone
local White = Color3.new(1, 1, 1)
local player = Players.LocalPlayer
local Mirror = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("EspejoVIP")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "EspejoVIP", false, 12, false
gui.Parent = player:WaitForChild("PlayerGui")

local W, H = 340, 470
local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint, panel.Size = "Panel", Vector2.new(1, 0.5), UDim2.fromOffset(W, H)
panel.Position = UDim2.new(1, -16, 0.5, 18)
panel.Parent = gui
Kit.Panel(panel, { Skin = "VidrioOro", Cut = 18, Glow = 0.6 })
Kit.AutoScale(panel)

Kit.Text(panel, "ESPEJO VIP", 30, Tone.Oro, { Name = "Titulo", Position = UDim2.fromOffset(20, 16), Size = UDim2.fromOffset(W - 90, 36),
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })
Kit.Text(panel, "Pruébatelo antes de comprar", 16, White, { Name = "Subtitulo", Position = UDim2.fromOffset(20, 52), Size = UDim2.fromOffset(W - 40, 22),
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })

local close = Instance.new("TextButton")
close.Name, close.Text, close.TextSize, close.Size, close.Position = "Cerrar", "×", 30, UDim2.fromOffset(44, 44), UDim2.fromOffset(W - 60, 14)
close.ZIndex, close.Parent = 4, panel
Kit.Button(close, "Rojo", { Round = true, Cut = 10 })

-- Pestañas
local kinds = { { Kind = "Guante", Label = "GUANTES" }, { Kind = "Aura", Label = "AURAS" }, { Kind = "Festejo", Label = "FESTEJOS" } }
local current, tabs, chosen = "Guante", {}, nil
local tabW = (W - 40 - 2 * 8) / 3
for i, info in ipairs(kinds) do
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.TextSize = "Pestana" .. info.Kind, info.Label, 15
	b.Size, b.Position, b.ZIndex = UDim2.fromOffset(tabW, 38), UDim2.fromOffset(20 + (i - 1) * (tabW + 8), 84), 4
	b.Parent = panel
	Kit.Button(b, "Acero", { Cut = 8 })
	tabs[info.Kind] = b
end

local list = Instance.new("ScrollingFrame")
list.Name, list.BackgroundTransparency, list.BorderSizePixel = "Lista", 1, 0
list.Position, list.Size = UDim2.fromOffset(16, 132), UDim2.fromOffset(W - 32, H - 132 - 74)
list.ScrollBarThickness, list.ScrollBarImageColor3 = 6, Tone.Oro
list.AutomaticCanvasSize, list.CanvasSize = Enum.AutomaticSize.Y, UDim2.new()
list.ZIndex, list.Parent = 3, panel
local layout = Instance.new("UIListLayout")
layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, list
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.Parent = UDim.new(0, 4), UDim.new(0, 12), UDim.new(0, 2), list

local quitar = Instance.new("TextButton")
quitar.Name, quitar.Text, quitar.TextSize = "Quitar", "QUITAR PRUEBA", 18
quitar.Size, quitar.Position, quitar.ZIndex = UDim2.fromOffset(W - 80, 46), UDim2.fromOffset(40, H - 62), 4
quitar.Parent = panel
Kit.Button(quitar, "Rojo", { Cut = 10 })

local rarityOrder = {}
for i, r in ipairs(Cosmetics.RarityOrder) do rarityOrder[r] = i end
local function items(kind)
	local info = Cosmetics.KindInfo[kind]
	local out = {}
	for _, item in ipairs(Cosmetics[info.Items]) do
		if not item.Default then table.insert(out, item) end
	end
	table.sort(out, function(a, b)
		if rarityOrder[a.Rarity] ~= rarityOrder[b.Rarity] then return rarityOrder[a.Rarity] < rarityOrder[b.Rarity] end
		return a.Name < b.Name
	end)
	return out
end

local rows = {}
local function refreshRows()
	for id, row in pairs(rows) do
		row.Borde.Enabled = chosen == current .. ":" .. id
	end
end
local function fill()
	for _, child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
	rows = {}
	for kind, b in pairs(tabs) do Kit.SetSkin(b, kind == current and "BotonOro" or "BotonAcero") end
	for i, item in ipairs(items(current)) do
		local rarity = Cosmetics.Rarities[item.Rarity]
		local row = Instance.new("TextButton")
		row.Name, row.Text, row.AutoButtonColor, row.LayoutOrder = item.Id, "", false, i
		row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.ZIndex = UDim2.new(1, 0, 0, 44), Color3.fromRGB(14, 16, 24), 0.25, 3
		row.Parent = list
		Kit.Corner(row, UDim.new(0, 8))
		local stripe = Instance.new("Frame")
		stripe.Name, stripe.Size, stripe.BackgroundColor3, stripe.BorderSizePixel, stripe.ZIndex = "Rareza", UDim2.new(0, 6, 1, -10), rarity.Color, 0, 4
		stripe.Position, stripe.Parent = UDim2.fromOffset(6, 5), row
		Kit.Corner(stripe, UDim.new(0, 3))
		Kit.Text(row, item.Name, 17, White, { Name = "Nombre", Position = UDim2.fromOffset(20, 2), Size = UDim2.new(1, -24, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left, TextScaled = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 })
		Kit.Text(row, Kit.Upper(rarity.Name) .. (item.VIP and "  ·  VIP" or ""), 12, rarity.Color, { Name = "Etiqueta", Position = UDim2.fromOffset(20, 24),
			Size = UDim2.new(1, -24, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
		local edge = Instance.new("UIStroke")
		edge.Name, edge.Color, edge.Thickness, edge.Parent = "Borde", Tone.Oro, 2, row
		rows[item.Id] = row
		row.Activated:Connect(function()
			chosen = current .. ":" .. item.Id
			refreshRows()
			Mirror:FireServer("Probar", current, item.Id)
		end)
	end
	list.CanvasPosition = Vector2.zero
	refreshRows()
end
for kind, b in pairs(tabs) do
	b.Activated:Connect(function()
		if current == kind then return end
		current = kind
		fill()
	end)
end

-- Los botones de la derecha (EQUIPO, TIENDA…) quedan detrás del panel: se esconden mientras está abierto.
local SIDE = { "CajasHUD", "OfertasHUD" }
local hiddenSide = {}
local function side(show)
	if show then
		for _, g in ipairs(hiddenSide) do g.Enabled = true end
		hiddenSide = {}
	else
		for _, name in ipairs(SIDE) do
			local g = player.PlayerGui:FindFirstChild(name)
			if g and g.Enabled then g.Enabled = false table.insert(hiddenSide, g) end
		end
	end
end
local function hide(tell)
	if not gui.Enabled then return end
	gui.Enabled, chosen = false, nil
	side(true)
	if tell then Mirror:FireServer("Quitar") end
end
close.Activated:Connect(function() hide(true) end)
quitar.Activated:Connect(function() hide(true) end)

-- Pruebas en Studio (tools/revisar_ui.sh): PlayerGui.EspejoVIP.PruebaAbrir:Fire(true|false).
local probe = Instance.new("BindableEvent")
probe.Name, probe.Parent = "PruebaAbrir", gui

local function open()
	current, chosen = "Guante", nil
	fill()
	side(false)
	gui.Enabled = true
	Kit.Pop(panel, 0.95)
end
probe.Event:Connect(function(on) if on then open() else hide(false) end end)
Mirror.OnClientEvent:Connect(function(action)
	if action == "Abrir" then open() elseif action == "Cerrar" then hide(false) end
end)
