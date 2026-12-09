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
notice.Position, notice.Size = UDim2.new(0.5, 0, 1, -96), UDim2.fromOffset(0, 0)
-- Se ajusta al texto (hasta 480 px de ancho) para no tapar más de lo necesario.
notice.AutomaticSize = Enum.AutomaticSize.XY
local limit = Instance.new("UISizeConstraint")
limit.MaxSize, limit.Parent = Vector2.new(480, 220), notice
notice.TextSize, notice.TextColor3, notice.TextWrapped = 18, Theme.Text, true
notice.Visible, notice.Parent = false, gui
Kit.Panel(notice, { Radius = UDim.new(0, 22) })
Kit.Title(notice, 18, Theme.Text)
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 18), UDim.new(0, 18)
padding.Parent = notice
Kit.AutoScale(notice, 1.2)

local version = 0
State.OnClientEvent:Connect(function(kind, message)
	if kind ~= "Notice" and kind ~= "End" then return end
	if not message then return end
	version += 1
	local mine = version
	notice.Text, notice.Visible = message, true
	notice.TextTransparency, notice.BackgroundTransparency = 0, Kit.Colors.PanelTransparency
	local stroke = notice:FindFirstChild("UIStroke")
	if stroke then stroke.Transparency = Kit.Colors.PanelStrokeTransparency end
	Kit.Pop(notice, 0.7)
	task.delay(Config.NoticeSeconds, function()
		if mine ~= version then return end
		local fade = TweenInfo.new(0.3, Enum.EasingStyle.Quad)
		TweenService:Create(notice, fade, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		if stroke then TweenService:Create(stroke, fade, { Transparency = 1 }):Play() end
		task.delay(0.3, function() if mine == version then notice.Visible = false end end)
	end)
end)

-- Números de progreso: cada acción que suma (costal, pera, cuerda, esquive) saca «+0.5 💪 Fuerza»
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
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Text = "+" .. formatAmount(amount) .. " " .. (UI.StatIcons[stat] or "") .. " " .. stat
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
