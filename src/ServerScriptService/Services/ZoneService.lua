-- Sabe en qué zona del gym está cada jugador (Config/Gym.lua). Publica el atributo Zona del jugador
-- y ModoPelea del personaje. Solo en la zona de box hay modo pelea: CombatService rechaza golpes,
-- esquives y bloqueo fuera de ella. Fuera de la zona de box se puede saltar como en Roblox normal.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Zone = {}
local combat

function Zone.Find(position)
	local p = position - Building.Origin
	for _, name in ipairs(Building.ZoneOrder) do
		local r = Building.Zones[name]
		if p.X >= r.MinX and p.X <= r.MaxX and p.Z >= r.MinZ and p.Z <= r.MaxZ then return name end
	end
	return "Pasillo"
end

function Zone.InCombat(player)
	return player:GetAttribute("Zona") == Building.CombatZone
end

local function update(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end
	local zone = Zone.Find(root.Position)
	local before = player:GetAttribute("Zona")
	local fighting = zone == Building.CombatZone
	if zone ~= before then
		player:SetAttribute("Zona", zone)
		-- Al salir de la zona de box se suelta la guardia.
		if before == Building.CombatZone and combat then combat.Block(player, false) end
	end
	if character:GetAttribute("ModoPelea") ~= (fighting or nil) then character:SetAttribute("ModoPelea", fighting or nil) end
	local jump = fighting and 0 or Building.JumpHeight
	if humanoid.JumpHeight ~= jump then humanoid.JumpHeight = jump end
end

function Zone.Start(combatService)
	combat = combatService
	task.spawn(function()
		while true do
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(update, player)
				if not ok then warn("ZoneService:", err) end
			end
			task.wait(Building.CheckSeconds)
		end
	end)
end

return Zone
