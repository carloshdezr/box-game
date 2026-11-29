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
local notice = Instance.new("TextLabel")
notice.Name, notice.AnchorPoint = "Notice", Vector2.new(0.5, 0)
notice.Position, notice.Size = UDim2.fromScale(0.5, 0.82), UDim2.new(0.9, 0, 0, 70)
notice.BackgroundColor3, notice.BackgroundTransparency = Theme.Background, 0
notice.Font, notice.TextSize, notice.TextColor3, notice.TextWrapped = Theme.Font, Theme.TextSize, Theme.Text, true
notice.Visible, notice.Parent = false, gui
local corner = Instance.new("UICorner")
corner.CornerRadius, corner.Parent = UDim.new(0, Theme.CornerRadius), notice
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize, constraint.Parent = Vector2.new(560, 70), notice

local version = 0
State.OnClientEvent:Connect(function(kind, message)
	if kind ~= "Notice" and kind ~= "End" then return end
	if not message then return end
	version += 1
	local mine = version
	notice.Text, notice.Visible = message, true
	task.delay(Config.NoticeSeconds, function() if mine == version then notice.Visible = false end end)
end)
