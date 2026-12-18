-- Zona de box, estaciones que se usan con el modo pelea (sin F):
--  · Saco doble: golpeas con el combo y el saco regresa rápido hacia ti. Si esquivas (Espacio) cuando
--    regresa, ganas Defensa extra y sube la racha; si te pega, pierdes la racha.
--  · Cuerda de esquive: cuerda a la altura de la cabeza. «E · Empezar» te pone en la punta del carril;
--    cada esquive (Espacio / botón ESQUIVA) te pasa por debajo al otro lado y avanzas. Da Defensa.
--    Cruzarla caminando sin esquivar = te pega.
-- El servidor decide los tiempos, si esquivaste, lo que se gana, el máximo por minuto y el tope del rango.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Stats = require(ReplicatedStorage.Config.Stats)
local CombatConfig = require(ReplicatedStorage.Config.Combat)
local Building = require(ReplicatedStorage.Config.Gym)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Config = Training.BoxDrills
local Drills = {}
local playerData, combat
local bags, ropes, states = {}, {}, {}

local function stateFor(player)
	local state = states[player]
	if not state then
		state = { fraction = {}, gained = {}, windowStart = workspace:GetServerTimeNow(), notices = {}, streak = 0 }
		states[player] = state
	end
	return state
end

-- Avisos sin repetir el mismo a cada rato.
local function notify(player, message, seconds)
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now < (state.notices[message] or 0) then return end
	state.notices[message] = now + (seconds or Config.NoticeSeconds)
	ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", message)
end

local function setStreak(player, value)
	local state = stateFor(player)
	local before = state.streak
	state.streak = value
	local character = player.Character
	if character then
		character:SetAttribute("Racha", value)
		if value == 0 and before > 0 then character:SetAttribute("RachaPerdida", workspace:GetServerTimeNow()) end
	end
end

local function bonus(streak)
	return 1 + math.min(streak, Config.StreakBonusMax) * Config.StreakBonus
end

-- Recompensa con tope por minuto (compartido entre el saco doble y la cuerda) y tope del rango.
local function reward(player, stats, multiplier, tired)
	local data = playerData.GetSnapshot(player)
	if not data or player:GetAttribute("EstadoDatos") ~= "Listo" then return end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now - state.windowStart >= 60 then state.windowStart, state.gained = now, {} end
	local cap = Stats.RankCaps[data.Rango]
	local gains, progressLeft = {}, {}
	local capped, limited, count = 0, false, 0
	for stat, amount in pairs(stats) do
		count += 1
		if data[stat] >= cap then
			capped += 1
		else
			amount *= multiplier * (tired and Config.TiredRewardMultiplier or 1)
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
	if capped == count then notify(player, Training.MaxMessage)
	elseif limited then notify(player, Training.Bag.LimitMessage) end
end

-- Efecto de "te pegó" sin quitar vida (lo muestra Boxer.client).
local function showHit(character, kind)
	character:SetAttribute("GolpeRecibido", "Jab")
	character:SetAttribute("GolpeRecibidoTipo", kind)
	character:SetAttribute("GolpeRecibidoInicio", workspace:GetServerTimeNow())
end

---------------------------------------------------------------- saco doble
local DoubleEnd = Config.DoubleEnd

local function resolveReturn(bag, version, player, character, returnAt)
	if version ~= bag.version or player.Character ~= character or not character.Parent then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local ball = bag.ball
	local now = workspace:GetServerTimeNow()
	local dodge = combat.LastDodge(player)
	local result
	if dodge >= returnAt - DoubleEnd.DodgeEarly and dodge <= returnAt + DoubleEnd.DodgeLate then
		-- Esquivaste el regreso: Defensa extra con la racha.
		result = "Esquivado"
		combat.OpenCounter(player)
		setStreak(player, stateFor(player).streak + 1)
		reward(player, DoubleEnd.DodgeStats, bonus(stateFor(player).streak), combat.IsTired(player))
	elseif ((root.Position - ball.Position) * Vector3.new(1, 0, 1)).Magnitude > DoubleEnd.Reach then
		result = "Lejos" -- te fuiste antes de que regresara: no pasa nada
	elseif character:GetAttribute("Bloqueando") then
		result = "Bloqueado"
		showHit(character, "Bloqueado")
	else
		result = "Pego"
		showHit(character, "Limpio")
		setStreak(player, 0)
		notify(player, Config.Messages.BagHit)
	end
	ball:SetAttribute("Resultado", result)
	ball:SetAttribute("ResultadoInicio", now)
end

local function impact(player, character, punch, tired)
	local target = Shared.FindTarget(character, CombatConfig.ServerReachTolerance)
	local bag = target and bags[target]
	if not bag then return end
	local now = workspace:GetServerTimeNow()
	if now < bag.busyUntil then return end -- el saco está fuera: este golpe no conecta
	local root = character:FindFirstChild("HumanoidRootPart")
	local direction = ((bag.ball.Position - root.Position) * Vector3.new(1, 0, 1))
	direction = direction.Magnitude > 0.01 and direction.Unit or -Vector3.zAxis
	bag.version += 1
	local version = bag.version
	local returnAt = now + DoubleEnd.ReturnSeconds
	bag.busyUntil = returnAt + 0.1
	local ball = bag.ball
	ball:SetAttribute("Direccion", direction)
	ball:SetAttribute("VueltaEn", returnAt)
	ball:SetAttribute("GolpeInicio", now)
	ball:SetAttribute("Golpes", (ball:GetAttribute("Golpes") or 0) + 1)
	-- Contragolpe: el primer golpe tras esquivar el regreso da más.
	combat.TakeCounter(player)
	-- El golpe solo dispara el regreso; únicamente el esquive da Defensa.
	task.delay(DoubleEnd.ReturnSeconds + DoubleEnd.DodgeLate, resolveReturn, bag, version, player, character, returnAt)
end

local function setupBag(station)
	local ball = station.Model:FindFirstChild("SacoDoble")
	if not ball then return end
	CollectionService:AddTag(ball, Shared.TargetTag)
	ball:SetAttribute("SacoDoble", true)
	bags[ball] = { station = station, ball = ball, busyUntil = 0, version = 0 }
	station.Label.Text = "SACO DOBLE · DEFENSA\nGolpea y esquiva"
	if station.Prompt then station.Prompt:Destroy() station.Prompt = nil end
end

---------------------------------------------------------------- cuerda de esquive
local SlipRope = Config.SlipRope

local function setupRope(station)
	local rope = station.Model:FindFirstChild("CuerdaCabeza")
	if not rope then return end
	table.insert(ropes, { station = station, part = rope, half = rope.Size.Z / 2 })
	station.Label.Text = "ESQUIVES · DEFENSA\nEspacio para pasar por debajo"
	-- «Empezar»: te pone en la punta del carril, junto a la cuerda y mirando a lo largo de ella.
	local prompt = station.Prompt
	if prompt then
		prompt.HoldDuration = 0.2 -- el texto («ESQUIVAR CUERDA / + Defensa») lo pone GymService
		prompt.Triggered:Connect(function(player)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not root or character:GetAttribute("EnPelea") then return end
			local half = rope.Size.Z / 2
			local floorY = rope.Position.Y - 5.6 + 0.8
			local startLocal = Vector3.new(1.6, 0, half - 1)
			local start = rope.CFrame:PointToWorldSpace(startLocal)
			local ahead = rope.CFrame:PointToWorldSpace(startLocal - Vector3.new(0, 0, 4))
			start, ahead = Vector3.new(start.X, floorY + 3, start.Z), Vector3.new(ahead.X, floorY + 3, ahead.Z)
			character:PivotTo(CFrame.lookAt(start, ahead)) -- la guía en pantalla (Stations.client) explica qué presionar
		end)
	end
end

local function watchRope(player, now)
	local state = stateFor(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or player:GetAttribute("TrainingStation") or player:GetAttribute("Zona") ~= Building.CombatZone then state.rope = nil return end
	local found, along, lateral
	for _, rope in ipairs(ropes) do
		local relative = rope.part.CFrame:PointToObjectSpace(root.Position)
		if math.abs(relative.Z) <= rope.half and math.abs(relative.X) <= SlipRope.LaneWidth then
			found, along, lateral = rope, relative.Z, relative.X
			break
		end
	end
	if not found then state.rope = nil return end
	local side = lateral > SlipRope.DeadZone and 1 or lateral < -SlipRope.DeadZone and -1 or 0
	if side == 0 then return end
	if not state.rope or state.rope.rope ~= found then
		state.rope = { rope = found, side = side }
		return
	end
	if side == state.rope.side then return end
	-- Pasaste al otro lado de la cuerda.
	state.rope.side = side
	if now - combat.LastDodge(player) <= SlipRope.DodgeSeconds then
		if state.rope.along and math.abs(along - state.rope.along) < SlipRope.MinAdvance then
			notify(player, Config.Messages.Advance)
			return
		end
		state.rope.along = along
		setStreak(player, state.streak + 1)
		reward(player, SlipRope.Stats, bonus(state.streak), combat.IsTired(player))
	else
		-- Sin esquivar: la cuerda te pega en la cabeza.
		setStreak(player, 0)
		found.part:SetAttribute("GolpeInicio", now)
		found.part:SetAttribute("GolpeX", lateral)
		notify(player, Config.Messages.RopeHit)
	end
end

function Drills.Start(dataService, combatService, stations)
	playerData, combat = dataService, combatService
	for _, station in pairs(stations) do
		if station.Kind == "SacoDoble" then setupBag(station)
		elseif station.Kind == "CuerdaEsquive" then setupRope(station) end
	end
	combat.OnImpact(impact)
	Players.PlayerRemoving:Connect(function(player) states[player] = nil end)
	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for _, player in ipairs(Players:GetPlayers()) do
			local ok, err = pcall(watchRope, player, now)
			if not ok then warn("BoxDrills:", err) end
		end
	end)
end

return Drills
