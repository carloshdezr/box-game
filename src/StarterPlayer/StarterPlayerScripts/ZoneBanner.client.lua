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
banner.Position, banner.Size = UDim2.new(0.5, 0, 0, Theme.Margin), UDim2.fromOffset(240, 44) -- 2026-12-21: más chico
banner.Visible = false
banner.Parent = gui
Kit.Skin(banner, "VidrioOro", { Cut = 14 })
Kit.AutoScale(banner, 1.2)
local icon = Kit.Sprite(banner, "StatFuerza", 40, { Name = "Icono", Position = UDim2.fromOffset(8, 2) })
local title = Instance.new("TextLabel")
title.Name, title.BackgroundTransparency = "Nombre", 1
title.Position, title.Size = UDim2.fromOffset(52, 0), UDim2.new(1, -64, 1, 0)
title.Parent = banner
Kit.Title(title, 24, Color3.new(1, 1, 1))

local Travel=require(game.ReplicatedStorage.Config.Travel)
local function zoneAt(position)
 local p=position-Travel.Origin
 for _,zone in Travel.Islands do if math.abs(p.X-zone.X)<=zone.Width/2 and math.abs(p.Z-zone.Z)<=zone.Depth/2 then return zone end end
 return nil
end

-- Aparece al entrar a la zona y se desvanece solo a los Gym.EnterMessageSeconds (~1.5 s; antes 3 s).
local current, shownAt, showing = nil, 0, false
local function show(zone)
	if zone == current then
		if showing and os.clock() - shownAt > (Building.EnterMessageSeconds or 1.5) then
			showing = false
			Kit.Hide(banner, Building.MessageFadeSeconds or 0.35)
		end
		return
	end
	current = zone
	shownAt = os.clock()
	if zone then
		local color = UI.StatColors[zone.Stat] or UI.Gold
		Kit.SetSprite(icon, "Stat" .. zone.Stat)
		title.Text = zone.Title or string.upper(zone.Stat)
		title.TextColor3 = color
		showing = true
		-- Mismo lugar que el letrero de entrada (Boxer.client → AvisoZona): el nuevo reemplaza al anterior.
		local controls = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("BoxerControls")
		local notice = controls and controls:FindFirstChild("AvisoZona")
		if notice then notice.TextTransparency = 1 end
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
	local eye = workspace.CurrentCamera.CFrame.Position
	for part, info in pairs(icons) do
		if not part.Parent then icons[part] = nil continue end
		if (part.Position - eye).Magnitude > 90 then continue end -- de lejos no se nota el vaivén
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
