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
