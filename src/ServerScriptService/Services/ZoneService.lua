-- Sabe en qué zona del gym está cada jugador (Config/Gym.lua). Publica el atributo Zona del jugador
-- y ModoPelea del personaje. Solo en la zona de box hay modo pelea: CombatService rechaza golpes,
-- esquives y bloqueo fuera de ella. Fuera de la zona de box se puede saltar como en Roblox normal.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Travel=require(ReplicatedStorage.Config.Travel)
local function inGym(position,margin)
 local p=position-Travel.Origin local m=margin or 0
 return math.abs(p.X)<=Travel.Width/2-m and math.abs(p.Z)<=Travel.Depth/2-m and math.abs(p.Y)<35
end
-- Sala VIP (2026-12-21): solo el ring privado y su orilla son zona de pelea; el resto de la sala es lounge.
local Room=require(ReplicatedStorage.Config.Monetizacion).VIPRoom
local function inVIPRoom(position)
 local p=position-Room.Origin
 return math.abs(p.X)<=Room.Width/2+2 and math.abs(p.Z)<=Room.Depth/2+2 and p.Y>-5 and p.Y<Room.Height+5
end
local function inVIPRing(position,margin)
 if not Room.Ring then return false end
 local p=position-(Room.Origin+Vector3.new(Room.Ring.X,0,Room.Ring.Z)) local half=14-(margin or 0)
 return math.abs(p.X)<=half and math.abs(p.Z)<=half and p.Y>-5 and p.Y<Room.Height+5
end
local Zone = {}
local combat

function Zone.Find(position)
 if inGym(position) or inVIPRing(position) then return Building.CombatZone end
	local p = position - Building.Origin
	for _, name in ipairs(Building.ZoneOrder) do
		local r = Building.Zones[name]
		if p.X >= r.MinX and p.X <= r.MaxX and p.Z >= r.MinZ and p.Z <= r.MaxZ then return name end
	end
	return "Pasillo"
end

-- ¿Está dentro de la zona por al menos `margin` studs? (margen negativo = un poco afuera también cuenta)
function Zone.InsideBy(position, name, margin)
 if name==Building.CombatZone and (inGym(position,margin) or inVIPRing(position,margin)) then return true end
	local p = position - Building.Origin
	local r = Building.Zones[name]
	return p.X >= r.MinX + margin and p.X <= r.MaxX - margin and p.Z >= r.MinZ + margin and p.Z <= r.MaxZ - margin
end

function Zone.InCombat(player)
	return player:GetAttribute("Zona") == Building.CombatZone
end

local function update(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end
	player:SetAttribute("Area",inGym(root.Position) and "Gym" or inVIPRoom(root.Position) and "VIP" or "Principal")
	local before = player:GetAttribute("Zona")
	local zone = Zone.Find(root.Position)
	-- Zona de transición del box: entras al pasar el arco (un poco adentro) y sales solo al alejarte.
	local inside = Zone.InsideBy(root.Position, Building.CombatZone,
		before == Building.CombatZone and -Building.ExitMargin or Building.EnterMargin)
	if inside then
		zone = Building.CombatZone
	elseif zone == Building.CombatZone then
		zone = "Pasillo" -- en la orilla, todavía sin pasar el arco
	end
	-- En la zona de espectadores (EspectadorService) no hay modo pelea: se camina normal.
	local fighting = zone == Building.CombatZone and not player:GetAttribute("Espectador")
	if zone ~= before then
		player:SetAttribute("Zona", zone)
		-- Al salir de la zona de box se suelta la guardia.
		if before == Building.CombatZone and combat then combat.Block(player, false) end
	end
	if character:GetAttribute("ModoPelea") ~= (fighting or nil) then
		character:SetAttribute("ModoPelea", fighting or nil)
		-- Cambia la velocidad al caminar (más lenta en la zona de box).
		if combat and combat.Refresh then combat.Refresh(player) end
	end
	-- Pasillo central: velocidad extra al caminar (CombatService lee EnPasillo).
	local corridor = Building.Corridor
	local p = root.Position - Building.Origin
	local inCorridor = corridor and math.abs(p.X) <= corridor.HalfWidth and p.Z >= corridor.MinZ and p.Z <= corridor.MaxZ
		and p.Y < 8 and not character:GetAttribute("EnPelea") or nil
	if inGym(root.Position) and not character:GetAttribute("EnPelea") then local q=root.Position-Travel.Origin inCorridor=(math.abs(q.X)<10 or math.abs(q.Z)<8) or nil end
	if character:GetAttribute("EnPasillo") ~= inCorridor then
		character:SetAttribute("EnPasillo", inCorridor)
		if combat and combat.Refresh then combat.Refresh(player) end
	end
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
