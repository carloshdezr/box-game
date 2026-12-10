-- Nombre de la zona de entrenamiento arriba al centro de la pantalla al entrar (unos segundos) (estilo del gym objetivo: panel oscuro
-- con borde dorado, ícono y nombre del color del stat) y los íconos que flotan sobre los tapetes libres.
-- Solo visual: las zonas salen de Config/Gym → StatZones.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Building = require(Config:WaitForChild("Gym"))
local Theme = require(Config:WaitForChild("Theme"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Theme.UI
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "NombreZona", false, 5
gui.Parent = player:WaitForChild("PlayerGui")

local banner = Instance.new("Frame")
banner.Name, banner.AnchorPoint = "Zona", Vector2.new(0.5, 0)
banner.Position, banner.Size = UDim2.new(0.5, 0, 0, Theme.Margin), UDim2.fromOffset(280, 50)
banner.Visible = false
banner.Parent = gui
Kit.Panel(banner, { Radius = UDim.new(1, 0) })
Kit.AutoScale(banner, 1.2)
local icon = Instance.new("TextLabel")
icon.Name, icon.BackgroundTransparency = "Icono", 1
icon.Position, icon.Size = UDim2.fromOffset(16, 7), UDim2.fromOffset(36, 36)
icon.TextScaled, icon.Font = true, UI.TitleFont
icon.Parent = banner
-- Ícono de ForgeGUI del stat encima del emoji (si existe la imagen, el emoji se oculta).
local iconImage = Instance.new("ImageLabel")
iconImage.Name, iconImage.BackgroundTransparency, iconImage.ScaleType = "IconoImagen", 1, Enum.ScaleType.Fit
iconImage.Position, iconImage.Size, iconImage.Visible = UDim2.fromOffset(10, 1), UDim2.fromOffset(48, 48), false
iconImage.Parent = banner
local title = Instance.new("TextLabel")
title.Name, title.BackgroundTransparency = "Nombre", 1
title.Position, title.Size = UDim2.fromOffset(60, 0), UDim2.new(1, -76, 1, 0)
title.Parent = banner
Kit.Title(title, 28, Color3.new(1, 1, 1))

local depth = Building.ZoneDepth or { MinZ = -3, MaxZ = 27 }
local function zoneAt(position)
	local p = position - Building.Origin
	if p.Z < depth.MinZ or p.Z > depth.MaxZ then return nil end
	for _, zone in ipairs(Building.StatZones or {}) do
		if math.abs(p.X - zone.X) <= zone.Width / 2 then return zone end
	end
	return nil
end

-- Aparece al entrar a la zona y se va solo a los 3 s (así no tapa el botón de usar, sobre todo en celular).
local current, shownAt, showing = nil, 0, false
local function show(zone)
	if zone == current then
		if showing and os.clock() - shownAt > 3 then
			showing = false
			Kit.Hide(banner, 0.4)
		end
		return
	end
	current = zone
	shownAt = os.clock()
	if zone then
		local color = UI.StatColors[zone.Stat] or UI.Gold
		local asset = Kit.Asset("Stat" .. zone.Stat)
		iconImage.Image, iconImage.Visible = asset or "", asset ~= nil
		icon.Text = asset and "" or (UI.StatIcons[zone.Stat] or "")
		title.Text = string.upper(zone.Stat)
		title.TextColor3 = color
		showing = true
		Kit.Show(banner, 0.2)
		Kit.Pop(banner, 0.8)
	elseif showing then
		showing = false
		Kit.Hide(banner, 0.3)
	end
end

-- Íconos flotantes de los tapetes: suben y bajan, y se esconden si alguien está parado en el tapete.
local icons = {}
local function track(part)
	if part.Name == "IconoFlotante" then
		local board = part:WaitForChild("Icono", 5)
		if board then icons[part] = { board = board, phase = #icons + math.random() * 3 } end
	end
end
local function watchGym(root)
	for _, item in ipairs(root:GetDescendants()) do track(item) end
	root.DescendantAdded:Connect(track)
end
task.spawn(function()
	watchGym(workspace:WaitForChild("GymFromRepo"))
end)
workspace.ChildAdded:Connect(function(child)
	if child.Name == "GymFromRepo" then watchGym(child) end
end)

local occupiedCheck = 0
RunService.RenderStepped:Connect(function(dt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local fighting = character and character:GetAttribute("EnPelea")
	show(root and not fighting and zoneAt(root.Position) or nil)
	local t = os.clock()
	for part, info in pairs(icons) do
		if not part.Parent then icons[part] = nil continue end
		info.board.StudsOffset = Vector3.new(0, math.sin(t * 2 + info.phase) * 0.25, 0)
	end
	occupiedCheck -= dt
	if occupiedCheck > 0 then return end
	occupiedCheck = 0.3
	local roots = {}
	for _, other in ipairs(Players:GetPlayers()) do
		local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		if otherRoot then table.insert(roots, otherRoot.Position) end
	end
	for part, info in pairs(icons) do
		local busy = false
		for _, position in ipairs(roots) do
			local d = position - part.Position
			if math.abs(d.X) < 6 and math.abs(d.Z) < 7.5 + 3 then busy = true break end
		end
		info.board.Enabled = not busy
	end
end)
