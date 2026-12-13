-- Vigilancia del ring en el cliente (2026-12-13): tu personaje lo mueve tu propio cliente (física local), así que
-- aquí se revisa cada cuadro que no salga del ring durante la pelea. El servidor hace lo mismo (FightService) por
-- si algo falla. Límites: atributos RingCentro/RingLimite del personaje (BoxerCombat.KeepInRing).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Combat = require(ReplicatedStorage:WaitForChild("BoxerCombat"))
local player = Players.LocalPlayer
RunService.Heartbeat:Connect(function()
	local character = player.Character
	if character and character:GetAttribute("RingCentro") then
		Combat.KeepInRing(character)
	end
end)
