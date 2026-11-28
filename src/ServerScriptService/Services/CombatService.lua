-- Golpes en combo, esquive, bloqueo y energía. El servidor decide todo; el cliente solo pide.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Combat)
local Boxer = require(ReplicatedStorage.Config.Boxer)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Remotes = ReplicatedStorage.Remotes
local Combat = {}
local sessions = {}
local impactHandlers = {}

local function stateFor(player)
	local state = sessions[player]
	if not state then
		state = { combo = 0, nextPunch = 0, lastPunchEnd = 0, energy = nil, lastSpend = 0,
			exhaustedUntil = 0, blocking = false, nextDodge = 0 }
		sessions[player] = state
	end
	return state
end

local function maxEnergy(player)
	return Shared.MaxEnergy(player:GetAttribute("Stamina"))
end

local function ready(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return character and humanoid and humanoid.Health > 0 and character:GetAttribute("Boxeador")
		and player:GetAttribute("EstadoDatos") == "Listo" and player:GetAttribute("AparienciaElegida")
		and not player:GetAttribute("TrainingStation"), character
end

local function publish(player, state, now)
	local maximum = maxEnergy(player)
	state.energy = math.clamp(state.energy or maximum, 0, maximum)
	local character = player.Character
	local exhausted = now < state.exhaustedUntil
	local tired = state.energy < maximum * Config.TiredFraction
	player:SetAttribute("EnergiaMax", maximum)
	player:SetAttribute("Energia", math.floor(state.energy * 10 + 0.5) / 10)
	if character then
		character:SetAttribute("Agotado", exhausted or nil)
		character:SetAttribute("Cansado", (tired and not exhausted) or nil)
		character:SetAttribute("Bloqueando", state.blocking or nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local speeds = Config.WalkSpeed
			humanoid.WalkSpeed = exhausted and speeds.Exhausted or state.blocking and speeds.Blocking
				or tired and speeds.Tired or speeds.Normal
		end
	end
end

-- Gasta energía; si se vacía, el boxeador queda agotado unos segundos.
local function spend(player, state, amount, now)
	state.energy = math.max(0, (state.energy or maxEnergy(player)) - amount)
	state.lastSpend = now
	if state.energy <= 0 then
		state.exhaustedUntil = now + Config.ExhaustedSeconds
		state.blocking = false
	end
	publish(player, state, now)
end

function Combat.IsTired(player)
	local state = sessions[player]
	return state ~= nil and state.energy ~= nil and state.energy < maxEnergy(player) * Config.TiredFraction
end

-- Otros servicios (saco, más adelante el ring) reciben cada impacto aquí.
function Combat.OnImpact(handler)
	table.insert(impactHandlers, handler)
end

function Combat.Punch(player)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now < state.exhaustedUntil or state.blocking then return false end
	if now < state.nextPunch - Config.ServerToleranceSeconds then return false end
	if now - state.lastPunchEnd > Config.ComboResetSeconds then state.combo = 0 end
	state.combo = state.combo % #Config.Combo + 1
	local name = Config.Combo[state.combo]
	local tired = Combat.IsTired(player)
	local duration = Shared.PunchDuration(name, player:GetAttribute("Velocidad"), tired)
	local start = math.max(now, state.nextPunch)
	state.lastPunchEnd = start + duration
	state.nextPunch = start + duration + (name == "Uppercut" and Config.UppercutExposedSeconds or 0)
	spend(player, state, Config.PunchCost[name], now)
	character:SetAttribute("GolpeDuracion", duration)
	character:SetAttribute("Golpe", name)
	character:SetAttribute("GolpeInicio", start)
	task.delay(start - now + duration * Boxer.ImpactFraction[name], function()
		if player.Character ~= character or not character.Parent then return end
		for _, handler in ipairs(impactHandlers) do
			task.spawn(handler, player, character, name, tired)
		end
	end)
	return true
end

local DODGES = { EsquiveIzq = true, EsquiveDer = true, EsquiveAtras = true, EsquiveAbajo = true }

function Combat.Dodge(player, direction)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now < state.exhaustedUntil or now < state.nextDodge - Config.ServerToleranceSeconds then return false end
	if (state.energy or maxEnergy(player)) < Config.DodgeCost then return false end
	state.nextDodge = now + Config.DodgeCooldownSeconds
	state.blocking = false
	spend(player, state, Config.DodgeCost, now)
	-- Ventana de esquive para el combate de la Fase 4.
	character:SetAttribute("EsquiveDir", DODGES[direction] and direction or "EsquiveAtras")
	character:SetAttribute("EsquiveInicio", now)
	return true
end

function Combat.Block(player, held)
	local ok = ready(player)
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	state.blocking = ok and held == true and now >= state.exhaustedUntil and (state.energy or 1) > 0
	publish(player, state, now)
	return state.blocking
end

function Combat.SetEnergy(player, value)
	local state = stateFor(player)
	state.energy = value
	state.lastSpend = workspace:GetServerTimeNow()
	if value <= 0 then state.exhaustedUntil = state.lastSpend + Config.ExhaustedSeconds end
	publish(player, state, state.lastSpend)
	return true
end

function Combat.Start()
	Remotes.BoxerPunch.OnServerEvent:Connect(function(player) Combat.Punch(player) end)
	Remotes.BoxerAction.OnServerEvent:Connect(function(player, action, value)
		if action == "Dodge" then Combat.Dodge(player, value)
		elseif action == "Block" then Combat.Block(player, value == true) end
	end)
	Players.PlayerRemoving:Connect(function(player) sessions[player] = nil end)
	local function track(player)
		player.CharacterAdded:Connect(function()
			local state = stateFor(player)
			state.blocking, state.exhaustedUntil, state.combo = false, 0, 0
			state.energy = maxEnergy(player)
			task.defer(publish, player, state, workspace:GetServerTimeNow())
		end)
		player:GetAttributeChangedSignal("Stamina"):Connect(function()
			local state = sessions[player]
			if state then publish(player, state, workspace:GetServerTimeNow()) end
		end)
	end
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do track(player) end
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < Config.TickSeconds then return end
		local step = elapsed
		elapsed = 0
		local now = workspace:GetServerTimeNow()
		for player, state in pairs(sessions) do
			if player.Parent == Players and state.energy then
				local maximum = maxEnergy(player)
				local before = state.energy
				local wasExhausted = state.exhausted
				if state.blocking then
					if not ready(player) then state.blocking = false
					else spend(player, state, Config.BlockCostPerSecond * step, now) end
				elseif now - state.lastSpend >= Config.RegenDelaySeconds and state.energy < maximum then
					state.energy = math.min(maximum, state.energy + Shared.Regen(player:GetAttribute("Stamina")) * step)
				end
				-- Agotado dura al menos ExhaustedSeconds y hasta recuperar un poco de energía.
				if now >= state.exhaustedUntil and state.exhaustedUntil > 0 and state.energy < maximum * Config.ExhaustedRecoverFraction
					and wasExhausted then
					state.exhaustedUntil = now + Config.TickSeconds
				end
				state.exhausted = now < state.exhaustedUntil
				if state.energy ~= before or state.exhausted ~= wasExhausted then publish(player, state, now) end
			end
		end
	end)
end

return Combat
