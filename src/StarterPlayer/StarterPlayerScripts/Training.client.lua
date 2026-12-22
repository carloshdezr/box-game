-- Avisos cortos de entrenamiento (máximo por minuto, tope del rango, candados, tropiezos...).
-- El minijuego viejo con panel se quitó el 2026-11-28; los avisos siguen llegando por TrainingState.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Training"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local State = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingState")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "TrainingHUD", false, 10
gui.Parent = player:WaitForChild("PlayerGui")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local TweenService = game:GetService("TweenService")
-- Aviso tipo «toast»: sube desde abajo con rebote y se desvanece.
local notice = Instance.new("TextLabel")
notice.Name, notice.AnchorPoint = "Notice", Vector2.new(0.5, 1)
notice.Position = UDim2.new(0.5, 0, 1, -150)
notice.TextWrapped, notice.Visible, notice.Parent = true, false, gui
Kit.Title(notice, 18, Theme.Text)
Kit.Skin(notice, "VidrioOro", { Cut = 13 })
Kit.AutoScale(notice, 1.2)

local version = 0
State.OnClientEvent:Connect(function(kind, message)
	if kind ~= "Notice" and kind ~= "End" then return end
	if not message then return end
	version += 1
	local mine = version
	notice.Text = message
	Kit.FitText(notice, 460, 22, 13) -- se ajusta al texto para no tapar más de lo necesario
	Kit.Show(notice, 0.12)
	Kit.Pop(notice, 0.7)
	task.delay(Config.NoticeSeconds, function()
		if mine ~= version then return end
		Kit.Hide(notice, 0.3)
		task.delay(0.32, function() if mine == version then notice.Visible = false end end)
	end)
end)

-- Números de progreso: cada acción que suma (costal, pera, cuerda, esquive) saca «+0.5 Fuerza» con su ícono
-- sobre la cabeza con el color del stat; sube y se desvanece. El servidor manda lo que de verdad sumó.
local UI = Theme.UI
local function formatAmount(amount)
	local text = string.format("%.2f", amount):gsub("0+$", ""):gsub("%.$", "")
	return text
end
local stack = 0
local function floatGain(stat, amount)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	stack = (stack + 1) % 3
	local board = Instance.new("BillboardGui")
	board.Name, board.Adornee, board.AlwaysOnTop, board.LightInfluence = "NumeroProgreso", head, true, 0
	board.Size, board.StudsOffsetWorldSpace = UDim2.fromOffset(240, 46), Vector3.new((stack - 1) * 0.9, 2.6, 0)
	board.MaxDistance, board.Parent = 80, player:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.Position, label.Size, label.BackgroundTransparency = UDim2.fromOffset(52, 5), UDim2.new(1, -52, 1, -10), 1
	label.Text, label.TextXAlignment = "+" .. formatAmount(amount) .. " " .. stat, Enum.TextXAlignment.Left
	local icon = Kit.Sprite(board, "Stat" .. stat, 46)
	label.Font, label.TextScaled, label.TextColor3 = Kit.TitleFont, true, UI.StatColors[stat] or Theme.Accent
	label.Parent = board
	local stroke = Kit.TextStroke(label, UI.Ink, 3)
	local scale = Instance.new("UIScale")
	scale.Scale, scale.Parent = 0.5, label
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local rise = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(board, rise, { StudsOffsetWorldSpace = board.StudsOffsetWorldSpace + Vector3.new(0, 2.4, 0) }):Play()
	task.delay(0.55, function()
		local fade = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(icon, fade, { ImageTransparency = 1 }):Play()
		TweenService:Create(label, fade, { TextTransparency = 1 }):Play()
		if stroke then TweenService:Create(stroke, fade, { Transparency = 1 }):Play() end
	end)
	task.delay(1.2, function() board:Destroy() end)
end
State.OnClientEvent:Connect(function(kind, gains)
	if kind ~= "Gain" or type(gains) ~= "table" then return end
	for stat, amount in pairs(gains) do
		if type(amount) == "number" and amount > 0 then floatGain(stat, amount) end
	end
end)

-- Salida del ring al terminar la pelea: fundido a negro, el servidor te pone junto al ring y se aclara.
local FightConfig = require(ReplicatedStorage.Config:WaitForChild("Fight"))
local fade = Instance.new("Frame")
fade.Name, fade.Size, fade.BackgroundColor3, fade.BackgroundTransparency = "FundidoRing", UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 1
fade.BorderSizePixel, fade.ZIndex, fade.Visible, fade.Parent = 0, 50, false, gui
gui.IgnoreGuiInset = true
player:GetAttributeChangedSignal("TransicionRing"):Connect(function()
	local seconds = FightConfig.ExitFadeSeconds or 0.35
	fade.Visible, fade.BackgroundTransparency = true, 1
	TweenService:Create(fade, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0 }):Play()
	task.delay(seconds + 0.15, function()
		local out = TweenService:Create(fade, TweenInfo.new(seconds * 1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
		out:Play()
		out.Completed:Wait()
		if fade.BackgroundTransparency >= 0.99 then fade.Visible = false end
	end)
end)

-- Contador de práctica (2026-12-21, «solo pelea»): el costal, la pera, el saco doble y la cuerda de esquive ya no dan
-- stats. Abajo al centro se ven los golpes (o esquives), el combo actual y el mejor combo. Se esconde solo.
local counter = Instance.new("Frame")
counter.Name, counter.AnchorPoint, counter.Position = "Practica", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -96)
counter.Size, counter.BackgroundTransparency, counter.Visible, counter.Parent = UDim2.fromOffset(360, 74), 1, false, gui
Kit.Skin(counter, "VidrioOro", { Cut = 14 })
Kit.AutoScale(counter, 1.1)
local function label(name, x, w, size, color, align)
	local l = Instance.new("TextLabel")
	l.Name, l.BackgroundTransparency, l.Position, l.Size = name, 1, UDim2.fromOffset(x, 8), UDim2.fromOffset(w, 58)
	l.TextXAlignment, l.Parent = align or Enum.TextXAlignment.Center, counter
	Kit.Title(l, size, color)
	return l
end
local countText = label("Golpes", 14, 150, 22, Theme.Text, Enum.TextXAlignment.Left)
local comboText = label("Combo", 160, 110, 34, UI.Gold or Theme.Accent)
local bestText = label("Mejor", 266, 84, 16, Theme.Text, Enum.TextXAlignment.Right)
local lastPractice = 0
-- 2026-12-22 (Carlos): el contador solo se ve mientras usas el costal, la pera, el saco doble o la cuerda de
-- esquives. Se esconde en cuanto te alejas del aparato (más de AWAY studs de donde pegaste), sales del gym o pasan
-- unos segundos sin pegar.
local AWAY, IDLE = 10, 3
local spot
local function hideCounter()
	if not counter.Visible then return end
	lastPractice = 0
	spot = nil
	Kit.Hide(counter, 0.2)
	task.delay(0.22, function() if lastPractice == 0 then counter.Visible = false end end)
end
local function myRoot()
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end
State.OnClientEvent:Connect(function(kind, info)
	if kind ~= "Practica" or type(info) ~= "table" then return end
	local root = myRoot()
	if not root or player:GetAttribute("Area") ~= "Gym" then return end
	spot = root.Position
	local dodge = info.Tipo == "Esquive"
	countText.Text = (dodge and "ESQUIVES\n" or "GOLPES\n") .. tostring(dodge and info.Esquives or info.Golpes)
	comboText.Text = "x" .. tostring(info.Combo)
	bestText.Text = "MEJOR\nx" .. tostring(info.Mejor)
	if not counter.Visible then Kit.Show(counter, 0.15) end
	if info.Combo >= 2 then Kit.Pop(comboText, info.Combo >= 10 and 1.3 or 1.12) end
	lastPractice = os.clock()
end)
task.spawn(function()
	while true do
		task.wait(0.25)
		if counter.Visible and lastPractice > 0 then
			local root = myRoot()
			local moved = root and spot and ((root.Position - spot) * Vector3.new(1, 0, 1)).Magnitude > AWAY
			-- La cuerda de esquives avanza por el carril: ahí cuenta el último esquive, no el punto de inicio.
			if not root or moved or player:GetAttribute("Area") ~= "Gym" or os.clock() - lastPractice > IDLE then
				hideCounter()
			end
		end
	end
end)
