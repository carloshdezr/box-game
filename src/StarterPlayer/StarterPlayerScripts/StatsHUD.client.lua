-- Punto de entrada del cliente. Solo muestra y pide; nunca decide resultados.
-- Panel de stats: insignia de rango, cada stat con ícono, valor y barra hasta el tope del rango.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Stats = require(Config:WaitForChild("Stats"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Theme.UI
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "StatsHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local WIDTH = 236
local panel = Instance.new("Frame")
panel.Name = "Stats"
panel.Position = UDim2.fromOffset(Theme.Margin, Theme.Margin)
panel.Size = UDim2.fromOffset(WIDTH, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Parent = gui
Kit.Panel(panel)
Kit.AutoScale(panel)
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
padding.Parent = panel
local layout = Instance.new("UIListLayout")
layout.SortOrder, layout.Padding = Enum.SortOrder.LayoutOrder, UDim.new(0, 6)
layout.Parent = panel

local function text(parent, value, size, color, font)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Text, item.TextSize, item.TextColor3 = value or "", size, color or Theme.Text
	item.Font = font or UI.BodyFont
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Parent = parent
	return item
end

-- Insignia de rango.
local header = Instance.new("Frame")
header.Name, header.LayoutOrder, header.BackgroundTransparency = "Rango", 0, 1
header.Size = UDim2.new(1, 0, 0, 34)
header.Parent = panel
local badge = Instance.new("Frame")
badge.Name = "Insignia"
badge.AnchorPoint, badge.Position, badge.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(150, 28)
badge.Parent = header
badge.BorderSizePixel = 0
Kit.Gradient(badge, Color3.fromRGB(255, 226, 120), Color3.fromRGB(230, 150, 30))
Kit.Corner(badge, UDim.new(1, 0))
Kit.Stroke(badge, UI.Shadow, 2, 0.6)
local rank = text(badge, "—", 18, Color3.new(1, 1, 1), UI.TitleFont)
rank.Name = "Rango"
rank.Size, rank.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
Kit.TextStroke(rank, UI.Ink, 2)

local divider = Instance.new("Frame")
divider.LayoutOrder, divider.BorderSizePixel = 1, 0
divider.Size, divider.BackgroundColor3, divider.BackgroundTransparency = UDim2.new(1, 0, 0, 2), UI.Gold, 0.6
divider.Parent = panel

local rows = {}
for index, name in ipairs(Stats.Names) do
	local color = UI.StatColors[name] or UI.Gold
	local row = Instance.new("Frame")
	row.Name, row.LayoutOrder, row.BackgroundTransparency = name, index + 1, 1
	row.Size = UDim2.new(1, 0, 0, 34)
	row.Parent = panel
	local icon = Instance.new("TextLabel")
	icon.Size, icon.Position = UDim2.fromOffset(30, 30), UDim2.fromOffset(0, 2)
	icon.Text, icon.TextSize, icon.Font = UI.StatIcons[name] or "", 18, UI.TitleFont
	icon.TextColor3, icon.BorderSizePixel, icon.BackgroundColor3 = Color3.new(1, 1, 1), 0, color
	Kit.TextStroke(icon, UI.Ink, 2)
	Kit.Corner(icon, UDim.new(1, 0))
	icon.Parent = row
	local label = text(row, name, 15, Theme.Text)
	label.Size, label.Position = UDim2.new(1, -40, 0, 18), UDim2.fromOffset(38, 0)
	local value = text(row, "—", 16, color, UI.TitleFont)
	value.Size, value.Position = UDim2.new(1, -40, 0, 18), UDim2.fromOffset(38, 0)
	value.TextXAlignment = Enum.TextXAlignment.Right
	Kit.TextStroke(value, UI.Ink, 1)
	local back = Instance.new("Frame")
	back.Size, back.Position = UDim2.new(1, -40, 0, 8), UDim2.fromOffset(38, 22)
	back.Parent = row
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = back
	rows[name] = { value = value, bar = Kit.Bar(back, fill, color, { Thickness = 1 }), last = nil }
end
-- Modo compacto (celular): en vez de cuatro filas con barra, una sola fila con los cuatro valores.
local compactRow = Instance.new("Frame")
compactRow.Name, compactRow.LayoutOrder, compactRow.BackgroundTransparency = "Compacto", #Stats.Names + 1, 1
compactRow.Size, compactRow.Visible = UDim2.new(1, 0, 0, 30), false
compactRow.Parent = panel
local chipLayout = Instance.new("UIListLayout")
chipLayout.FillDirection, chipLayout.HorizontalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center
chipLayout.SortOrder, chipLayout.Padding = Enum.SortOrder.LayoutOrder, UDim.new(0, 6)
chipLayout.VerticalAlignment, chipLayout.Parent = Enum.VerticalAlignment.Center, compactRow
for index, name in ipairs(Stats.Names) do
	local color = UI.StatColors[name] or UI.Gold
	local chip = Instance.new("Frame")
	chip.Name, chip.LayoutOrder, chip.Size = name, index, UDim2.fromOffset(48, 28)
	chip.BackgroundColor3, chip.BackgroundTransparency, chip.BorderSizePixel = UI.BarBack, 0.2, 0
	chip.Parent = compactRow
	Kit.Corner(chip, UDim.new(1, 0))
	Kit.Stroke(chip, color, 2, 0.45)
	local letter = text(chip, UI.StatIcons[name] or "", 15, color, UI.TitleFont)
	letter.Size, letter.Position, letter.TextXAlignment = UDim2.fromOffset(16, 28), UDim2.fromOffset(6, 0), Enum.TextXAlignment.Center
	local value = text(chip, "—", 16, Color3.new(1, 1, 1), UI.TitleFont)
	value.Size, value.Position, value.TextXAlignment = UDim2.new(1, -24, 1, 0), UDim2.fromOffset(20, 0), Enum.TextXAlignment.Center
	Kit.TextStroke(value, UI.Ink, 1)
	rows[name].chip = value
end
-- Por defecto se ve compacto (lo mínimo en pantalla); tocar o hacer clic en el panel muestra las barras.
local compact = nil
local expanded = false
local function applyLayout()
	local now = not expanded
	if now == compact then return end
	compact = now
	compactRow.Visible = now
	divider.Visible = not now
	for _, name in ipairs(Stats.Names) do
		panel[name].Visible = not now
	end
end
local function watchViewport()
	local camera = workspace.CurrentCamera
	if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout) end
	applyLayout()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchViewport)
watchViewport()
panel.Active = true
panel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		expanded = not expanded
		applyLayout()
		Kit.Pop(panel, 0.92)
	end
end)

local notice = text(panel, "", 13, Theme.Warning)
notice.Name, notice.LayoutOrder = "EstadoDatos", #Stats.Names + 3
notice.Size, notice.TextWrapped = UDim2.new(1, 0, 0, 36), true

local function refresh()
	local rankName = player:GetAttribute("Rango")
	rank.Text = rankName and string.upper(rankName) or "—"
	local cap = Stats.RankCaps[rankName or Stats.InitialRank] or 100
	for name, row in pairs(rows) do
		local value = player:GetAttribute(name)
		row.value.Text = value and tostring(value) or "—"
		row.chip.Text = row.value.Text
		Kit.SetBar(row.bar, (value or 0) / cap)
		if type(value) == "number" and type(row.last) == "number" and value > row.last then Kit.Pop(compact and row.chip or row.value, 1.4) end
		row.last = value
	end
	local state = player:GetAttribute("EstadoDatos")
	notice.Visible = state ~= "Listo"
	notice.Text = state == "Error" and "Tu progreso no se está guardando" or "Cargando progreso…"
end

for _, name in ipairs(Stats.Names) do
	player:GetAttributeChangedSignal(name):Connect(refresh)
end
player:GetAttributeChangedSignal("Rango"):Connect(function()
	refresh()
	Kit.Pop(badge, 0.7)
end)
player:GetAttributeChangedSignal("EstadoDatos"):Connect(refresh)
refresh()
