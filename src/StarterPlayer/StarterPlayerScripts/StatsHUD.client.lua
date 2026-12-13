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

local WIDTH = 290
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

-- Insignia de rango: cinturón de campeón dorado (hebilla con guante) y el rango en grande al lado.
local header = Instance.new("Frame")
header.Name, header.LayoutOrder, header.BackgroundTransparency = "Rango", 0, 1
header.Size = UDim2.new(1, 0, 0, 34)
header.Parent = panel
local badge = Instance.new("Frame")
badge.Name = "Insignia"
badge.AnchorPoint, badge.Position, badge.Size = Vector2.new(0, 0.5), UDim2.new(0, 0, 0.5, 0), UDim2.fromOffset(78, 26)
badge.Parent = header
badge.BorderSizePixel = 0
Kit.Gradient(badge, Color3.fromRGB(255, 220, 110), Color3.fromRGB(196, 128, 26))
Kit.Corner(badge, UDim.new(0, 6))
Kit.Stroke(badge, Color3.fromRGB(110, 70, 10), 2, 0)
local buckle = Instance.new("TextLabel")
buckle.Name, buckle.AnchorPoint, buckle.Position = "Hebilla", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
buckle.Size, buckle.BorderSizePixel, buckle.Text = UDim2.fromOffset(34, 34), 0, "🥊"
buckle.TextScaled, buckle.Font = true, UI.TitleFont
buckle.Parent = badge
if Kit.Image(buckle, "StatFuerza", UDim2.fromScale(1,1)) then buckle.Text="" end
Kit.Gradient(buckle, Color3.fromRGB(255, 236, 160), Color3.fromRGB(214, 150, 40))
Kit.Corner(buckle, UDim.new(1, 0))
Kit.Stroke(buckle, Color3.fromRGB(110, 70, 10), 2, 0)
local buckPad = Instance.new("UIPadding")
buckPad.PaddingTop, buckPad.PaddingBottom, buckPad.PaddingLeft, buckPad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
buckPad.Parent = buckle
-- Insignia de ForgeGUI: cinturón del color del rango (Novato verde, Amateur azul, Semi-pro dorado).
local RankImages = { Novato = "RangoNovato", Amateur = "RangoAmateur", ["Semi-pro"] = "RangoSemipro" }
local beltImage = Kit.Image(header, "RangoNovato", UDim2.fromOffset(96, 40), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -6, 0.5, 0) })
if beltImage then badge.Visible = false end
local rank = text(header, "—", 24, Color3.new(1, 1, 1), UI.TitleFont)
rank.Name = "Rango"
rank.Size, rank.Position, rank.TextXAlignment = UDim2.new(1, -90, 1, 0), UDim2.fromOffset(90, 0), Enum.TextXAlignment.Center
Kit.TextStroke(rank, UI.Ink, 3)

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
	local icon = Kit.Image(row, "Stat" .. name, 34, { Position = UDim2.fromOffset(-1, 0) }) or Kit.IconBubble(row, UI.StatIcons[name] or "", color, 32)
	if icon:IsA("Frame") then icon.Position = UDim2.fromOffset(0, 1) end
	local label = text(row, name, 15, Theme.Text, UI.TitleFont)
	Kit.TextStroke(label, UI.Ink, 2)
	label.Size, label.Position = UDim2.new(1, -40, 0, 18), UDim2.fromOffset(38, 0)
	local value = text(row, "—", 16, color, UI.TitleFont)
	value.Size, value.Position = UDim2.new(1, -40, 0, 18), UDim2.fromOffset(38, 0)
	value.TextXAlignment = Enum.TextXAlignment.Right
	Kit.TextStroke(value, UI.Ink, 2)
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
	-- Chip oscuro con borde fino del color del stat: el ícono a la izquierda y el número blanco al lado.
	local chip = Instance.new("Frame")
	chip.Name, chip.LayoutOrder, chip.Size = name, index, UDim2.fromOffset(62, 30)
	chip.BackgroundColor3, chip.BackgroundTransparency, chip.BorderSizePixel = UI.Ink, 0.15, 0
	chip.Parent = compactRow
	Kit.Corner(chip, UDim.new(0, 8))
	Kit.Stroke(chip, color, 1.5, 0.35)
	Kit.Icon(chip, "Stat" .. name, UI.StatIcons[name], 26, { Position = UDim2.fromOffset(3, 2) })
	local value = text(chip, "—", 18, Color3.new(1, 1, 1), UI.TitleFont)
	value.Size, value.Position, value.TextXAlignment = UDim2.new(1, -30, 1, 0), UDim2.fromOffset(28, 0), Enum.TextXAlignment.Center
	Kit.TextStroke(value, UI.Ink, 2)
	rows[name].chip = value
	-- Barrita de progreso hacia el siguiente punto (los entrenamientos suman en decimales).
	local track = Instance.new("Frame")
	track.Name, track.AnchorPoint, track.Position = "Progreso", Vector2.new(0, 1), UDim2.new(0, 30, 1, -3)
	track.Size, track.BackgroundColor3, track.BackgroundTransparency, track.BorderSizePixel = UDim2.new(1, -38, 0, 4), UI.Ink, 0.5, 0
	track.Parent = chip
	Kit.Corner(track, UDim.new(1, 0))
	local fill = Instance.new("Frame")
	fill.Name, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = "Relleno", UDim2.fromScale(0, 1), Color3.new(1, 1, 1), 0
	fill.Parent = track
	Kit.Corner(fill, UDim.new(1, 0))
	rows[name].chipFrame, rows[name].progress = chip, fill
end
-- Cada acción de entrenamiento: el chip del stat rebota, brilla y su barrita avanza.
local TweenService = game:GetService("TweenService")
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingState").OnClientEvent:Connect(function(kind, gains, left)
	if kind ~= "Gain" or type(gains) ~= "table" then return end
	for stat in pairs(gains) do
		local row = rows[stat]
		if row and row.chipFrame then
			Kit.Pop(row.chipFrame, 1.12)
			local stroke = row.chipFrame:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Transparency, stroke.Thickness = 0, 3
				TweenService:Create(stroke, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { Transparency = 0.35, Thickness = 1.5 }):Play()
			end
			local fraction = type(left) == "table" and tonumber(left[stat]) or 0
			TweenService:Create(row.progress, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1) }):Play()
		end
	end
end)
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
	if beltImage then beltImage.Image = Kit.Asset(RankImages[rankName or Stats.InitialRank] or "RangoNovato") or beltImage.Image end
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
	Kit.Pop(beltImage or badge, 0.7)
end)
player:GetAttributeChangedSignal("EstadoDatos"):Connect(refresh)
refresh()
