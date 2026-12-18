-- Saco libre: te paras enfrente y golpeas con el combo. Sin pantallas ni rondas.
-- El servidor comprueba distancia y orientación en el momento del impacto, mueve el saco
-- y da Fuerza con tope por minuto y tope del rango.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Combat = require(ReplicatedStorage.Config.Combat)
local Stats = require(ReplicatedStorage.Config.Stats)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Config = Training.Bag
local Bag = {}
local playerData
local progress = {}

local function setupPhysics(station)
	local model = station.Model
	local bag, chain, arm = model:FindFirstChild("Saco"), model:FindFirstChild("Cadena"), model:FindFirstChild("Brazo")
	if not bag or not arm then return end
	local pivotWorld = Vector3.new(bag.Position.X, arm.Position.Y - arm.Size.Y / 2, bag.Position.Z)
	local top = Instance.new("Attachment")
	top.Name, top.Position, top.Parent = "Colgado", bag.CFrame:PointToObjectSpace(pivotWorld), bag
	local hook = Instance.new("Attachment")
	hook.Name, hook.Position, hook.Parent = "Gancho", arm.CFrame:PointToObjectSpace(pivotWorld), arm
	local socket = Instance.new("BallSocketConstraint")
	socket.Attachment0, socket.Attachment1 = hook, top
	socket.LimitsEnabled, socket.UpperAngle = true, Config.MaxSwingDegrees
	socket.TwistLimitsEnabled, socket.TwistLowerAngle, socket.TwistUpperAngle = true, -Config.MaxTwistDegrees, Config.MaxTwistDegrees
	socket.Restitution = 0.2
	socket.Parent = bag
	-- Frena el balanceo poco a poco para que el saco vuelva a quedarse quieto.
	local damper = Instance.new("AngularVelocity")
	damper.Attachment0, damper.AngularVelocity = top, Vector3.zero
	damper.MaxTorque = Config.DampingTorque
	damper.RelativeTo = Enum.ActuatorRelativeTo.World
	damper.Parent = bag
	if chain then
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = bag, chain, chain
		chain.Anchored, chain.CanCollide, chain.Massless = false, false, true
	end
	bag.CustomPhysicalProperties = PhysicalProperties.new(Config.Density, 0.3, 0.2)
	bag.CanCollide, bag.Anchored = true, false
	bag:SetNetworkOwner(nil)
	bag:SetAttribute("Golpes", 0)
	CollectionService:AddTag(bag, Shared.TargetTag)
	-- Letrero: ya no se reserva; quien quiera puede golpear.
	station.Label.Text = "COSTAL · FUERZA\nClic para golpear"
	if station.Prompt then station.Prompt:Destroy() station.Prompt = nil end
end

local function notify(player, message)
	local state = progress[player]
	local now = workspace:GetServerTimeNow()
	if state and now < (state.nextNotice or 0) then return end
	if state then state.nextNotice = now + Config.NoticeSeconds end
	ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", message)
end

local function reward(player, punch, tired)
	local data = playerData.GetSnapshot(player)
	if not data or player:GetAttribute("EstadoDatos") ~= "Listo" then
		notify(player, "Tu progreso no se está guardando")
		return
	end
	local now = workspace:GetServerTimeNow()
	local state = progress[player]
	if not state then
		state = { fraction = {}, windowStart = now, gained = {} }
		progress[player] = state
	end
	if now - state.windowStart >= 60 then state.windowStart, state.gained = now, {} end
	local cap = Stats.RankCaps[data.Rango]
	local gains, progressLeft = {}, {}
	local capped, limited = 0, false
	local rewards = Config.Rewards[punch]
	for stat, amount in pairs(rewards) do
		if data[stat] >= cap then
			capped += 1
		else
			amount *= tired and Combat.TiredRewardMultiplier or 1
			amount *= playerData.TrainingBoost(player) -- boost x2 de entrenamiento (Config/Monetizacion)
			local room = Config.MaxPerMinute * playerData.TrainingBoost(player) - (state.gained[stat] or 0)
			if amount > room then amount, limited = math.max(room, 0), true end
			state.gained[stat] = (state.gained[stat] or 0) + amount
			local total = (state.fraction[stat] or 0) + amount
			local whole = math.floor(total + 1e-6)
			state.fraction[stat] = math.max(0, total - whole)
			if whole >= 1 then playerData.SetStat(player, stat, math.min(data[stat] + whole, cap)) end
			if amount > 0 then gains[stat], progressLeft[stat] = amount, state.fraction[stat] end
		end
	end
	-- Número flotante «+0.5 Fuerza» y reacción del panel: lo que de verdad sumó esta acción.
	if next(gains) and player.Parent then ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Gain", gains, progressLeft) end
	local count = 0
	for _ in pairs(rewards) do count += 1 end
	if capped == count then notify(player, Training.MaxMessage)
	elseif limited then notify(player, Config.LimitMessage) end
end

local function impact(player, character, punch, tired)
	local bag, point = Shared.FindTarget(character, Combat.ServerReachTolerance)
	if not bag or bag.Anchored then return end
	local root = character.HumanoidRootPart
	local forward = ((bag.Position - root.Position) * Vector3.new(1, 0, 1))
	forward = forward.Magnitude > 0.01 and forward.Unit or root.CFrame.LookVector
	local direction = forward
	-- El gancho es de izquierda (Mixamo): empuja el saco hacia la derecha del que pega.
	if punch == "Gancho" then direction = (forward + root.CFrame.RightVector * 0.8).Unit
	elseif punch == "Pesado" then direction = (forward - root.CFrame.RightVector * 0.8).Unit -- gancho de derecha
	elseif punch == "Uppercut" then direction = (forward + Vector3.new(0, 0.7, 0)).Unit end
	local strength = Combat.Feel[punch].Impulse * (tired and 0.6 or 1)
	bag:ApplyImpulseAtPosition(direction * strength * bag.AssemblyMass, point)
	bag:SetAttribute("Golpes", (bag:GetAttribute("Golpes") or 0) + 1)
	reward(player, punch, tired)
end

function Bag.Start(dataService, combat, stations)
	playerData = dataService
	for _, station in pairs(stations) do
		if station.Kind == "Saco" then setupPhysics(station) end
	end
	combat.OnImpact(impact)
	Players.PlayerRemoving:Connect(function(player) progress[player] = nil end)
end

return Bag
