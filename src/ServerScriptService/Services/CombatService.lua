-- Golpes en combo, esquive, guardia (bloqueo) y energía. El servidor decide todo; el cliente solo pide.
-- Un "peleador" es un jugador (Player) o un NPC (su Model, con los mismos atributos de stats). El NPC del
-- ring usa EXACTAMENTE estas mismas funciones (Punch, Dodge, Block): solo cambia quién aprieta los botones.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Combat)
local Boxer = require(ReplicatedStorage.Config.Boxer)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Building = require(ReplicatedStorage.Config.Gym)
local Remotes = ReplicatedStorage.Remotes
local Guard = Config.Guard
local Combat = {}
local sessions = {}
local impactHandlers = {}
local DODGES = { EsquiveIzq = true, EsquiveDer = true, EsquiveAtras = true, EsquiveAbajo = true }

local function stateFor(player)
	local state = sessions[player]
	if not state then
		state = { combo = 0, nextPunch = 0, lastPunchEnd = 0, energy = nil, lastSpend = 0,
			exhaustedUntil = 0, blocking = false, nextDodge = 0, lastDodge = -math.huge,
			guard = Guard.Max, lastGuardHit = 0, staggerUntil = 0, blockLockedUntil = 0 }
		sessions[player] = state
	end
	return state
end

local function maxEnergy(player)
	return Shared.MaxEnergy(player:GetAttribute("Stamina"))
end

-- Personaje del peleador: el del jugador o el propio modelo del NPC.
local function characterOf(fighter)
	if fighter:IsA("Player") then return fighter.Character end
	return fighter
end
Combat.CharacterOf = characterOf

local function present(fighter)
	if fighter:IsA("Player") then return fighter.Parent == Players end
	return fighter.Parent ~= nil
end

local function ready(player)
	local character = characterOf(player)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local ok = character and humanoid and humanoid.Health > 0 and character:GetAttribute("Boxeador")
		-- Entre rounds, en la presentación o en el KO no se puede pelear (lo marca FightService).
		and not character:GetAttribute("PeleaPausa")
	if ok and player:IsA("Player") then
		ok = player:GetAttribute("EstadoDatos") == "Listo" and player:GetAttribute("AparienciaElegida")
			and not player:GetAttribute("TrainingStation")
			-- Modo pelea solo en la zona de box (ZoneService publica la zona).
			and player:GetAttribute("Zona") == Building.CombatZone
	end
	return ok, character
end

local function publish(player, state, now)
	local maximum = maxEnergy(player)
	state.energy = math.clamp(state.energy or maximum, 0, maximum)
	state.guard = math.clamp(state.guard, 0, Guard.Max)
	local character = characterOf(player)
	local exhausted = now < state.exhaustedUntil
	local staggered = now < state.staggerUntil
	local tired = state.energy < maximum * Config.TiredFraction
	player:SetAttribute("EnergiaMax", maximum)
	player:SetAttribute("Energia", math.floor(state.energy * 10 + 0.5) / 10)
	player:SetAttribute("GuardiaMax", Guard.Max)
	player:SetAttribute("Guardia", math.floor(state.guard * 10 + 0.5) / 10)
	player:SetAttribute("GuardiaBloqueadaHasta", now < state.blockLockedUntil and state.blockLockedUntil or nil)
	if character then
		character:SetAttribute("Agotado", exhausted or nil)
		character:SetAttribute("Cansado", (tired and not exhausted) or nil)
		character:SetAttribute("Bloqueando", state.blocking or nil)
		character:SetAttribute("GuardiaRota", staggered or nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local speeds = Config.WalkSpeed
			humanoid.WalkSpeed = staggered and Guard.StaggerWalkSpeed or exhausted and speeds.Exhausted
				or state.blocking and speeds.Blocking or tired and speeds.Tired or speeds.Normal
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

-- Hora (de servidor) del último esquive aprobado: lo usan el saco doble y la cuerda de esquive.
function Combat.LastDodge(player)
	local state = sessions[player]
	return state and state.lastDodge or -math.huge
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
	if now < state.exhaustedUntil or now < state.staggerUntil or state.blocking then return false end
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
		if characterOf(player) ~= character or not character.Parent then return end
		for _, handler in ipairs(impactHandlers) do
			task.spawn(handler, player, character, name, tired)
		end
	end)
	return true
end

function Combat.Dodge(player, direction)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now < state.exhaustedUntil or now < state.staggerUntil or now < state.nextDodge - Config.ServerToleranceSeconds then return false end
	if (state.energy or maxEnergy(player)) < Config.DodgeCost then return false end
	state.nextDodge = now + Config.DodgeCooldownSeconds
	state.lastDodge = now
	-- Si mantiene el clic derecho, la guardia vuelve sola al terminar el esquive (ver el ciclo de abajo).
	state.blocking = false
	state.blockResumeAt = now + Config.DodgeBlockResumeSeconds
	spend(player, state, Config.DodgeCost, now)
	character:SetAttribute("EsquiveDir", DODGES[direction] and direction or "EsquiveAtras")
	character:SetAttribute("EsquiveInicio", now)
	return true
end

-- held = el jugador mantiene el botón de guardia. Se recuerda (wantBlock) para volver a cubrirse solo
-- en cuanto se pueda: al terminar un esquive, al salir de agotado o cuando termina la guardia rota.
local function canBlock(player, state, now)
	return (ready(player) and now >= state.exhaustedUntil and now >= state.staggerUntil
		and now >= state.blockLockedUntil and now >= (state.blockResumeAt or 0)) and true or false
end

function Combat.Block(player, held)
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	state.wantBlock = (held == true and ready(player)) and true or false
	state.blocking = state.wantBlock and canBlock(player, state, now)
	publish(player, state, now)
	return state.blocking
end

-- Golpe recibido (rival del ring o StudioDebug). Devuelve "Esquivado", "Bloqueado", "Roto" o "Limpio" y el
-- daño hecho. `damage` = daño de un golpe limpio ya calculado con los stats (ring); sin él, el de Config.
-- En el ring (atributo EnPelea) la vida es el atributo Vida que lleva FightService: aquí no se toca el Humanoid.
function Combat.ReceiveHit(player, punch, cleanDamage, strong)
	local ok, character = ready(player)
	if not ok or not Config.PunchDamage[punch] then return nil end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local base = cleanDamage or Config.PunchDamage[punch]
	local result, damage
	if now - state.lastDodge <= Config.DodgeWindowSeconds then
		result, damage = "Esquivado", 0
	elseif state.blocking then
		state.guard -= Guard.Damage[punch]
		state.lastGuardHit = now
		damage = base * Guard.ChipFraction
		result = "Bloqueado"
		if state.guard <= 0 then
			-- Guardia rota: tambaleo sin poder moverse bien y sin poder cubrirse un rato.
			result, state.guard, state.blocking = "Roto", 0, false
			state.staggerUntil = now + Guard.BreakStaggerSeconds
			state.blockLockedUntil = now + Guard.BreakLockoutSeconds
			character:SetAttribute("GuardiaRotaInicio", now)
		end
	else
		result, damage = "Limpio", base
	end
	if damage > 0 and not character:GetAttribute("EnPelea") then
		-- Sin KO fuera del ring hasta la Fase 4: en el gym la vida no baja de MinGymHealth.
		humanoid.Health = math.max(Config.MinGymHealth, humanoid.Health - damage)
	end
	character:SetAttribute("GolpeRecibido", punch)
	character:SetAttribute("GolpeRecibidoTipo", result)
	-- Fuerte = contragolpe justo después de que el otro esquivó (reacción grande); si no, ligera.
	character:SetAttribute("GolpeRecibidoFuerte", (strong and result == "Limpio") or nil)
	character:SetAttribute("GolpeRecibidoInicio", now)
	publish(player, state, now)
	return result, damage
end

-- NPC del ring: entra o sale del sistema de combate (energía, guardia, golpes...).
function Combat.AddFighter(fighter)
	Combat.ResetFighter(fighter)
end

function Combat.RemoveFighter(fighter)
	sessions[fighter] = nil
end

-- Energía y guardia llenas, sin agotamiento ni guardia rota (al empezar una pelea).
function Combat.ResetFighter(fighter)
	local state = stateFor(fighter)
	state.blocking, state.wantBlock, state.exhaustedUntil, state.combo = false, false, 0, 0
	state.staggerUntil, state.blockLockedUntil, state.guard = 0, 0, Guard.Max
	state.energy = maxEnergy(fighter)
	publish(fighter, state, workspace:GetServerTimeNow())
end

function Combat.IsBlocking(fighter)
	local state = sessions[fighter]
	return state ~= nil and state.blocking
end

-- Gasto de energía de otros aparatos (caminadora). Devuelve la energía restante y si quedó agotado.
function Combat.SpendEnergy(player, amount)
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if state.energy == nil then state.energy = maxEnergy(player) end
	spend(player, state, amount, now)
	return state.energy, now < state.exhaustedUntil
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
			state.staggerUntil, state.blockLockedUntil, state.guard = 0, 0, Guard.Max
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
			if present(player) and state.energy then
				local maximum = maxEnergy(player)
				local before, beforeGuard, wasBlocking = state.energy, state.guard, state.blocking
				local wasExhausted, wasStaggered, wasLocked = state.exhausted, state.staggered, state.locked
				if state.blocking and not ready(player) then state.blocking, state.wantBlock = false, false end
				-- Guardia mantenida: vuelve sola cuando ya se puede (por ejemplo, al terminar el esquive).
				if state.wantBlock and not state.blocking and canBlock(player, state, now) then state.blocking = true end
				-- Cubrirse recupera energía, pero más lento que descansar sin hacer nada.
				if now - state.lastSpend >= Config.RegenDelaySeconds and state.energy < maximum then
					local rate = Shared.Regen(player:GetAttribute("Stamina")) * (state.blocking and Guard.EnergyRegenMultiplier or 1)
					state.energy = math.min(maximum, state.energy + rate * step)
				end
				-- La guardia se rellena sola cuando no te cubres.
				if not state.blocking and now >= state.staggerUntil and now - state.lastGuardHit >= Guard.RegenDelaySeconds then
					state.guard = math.min(Guard.Max, state.guard + Guard.RegenPerSecond * step)
				end
				-- Agotado dura al menos ExhaustedSeconds y hasta recuperar un poco de energía.
				if now >= state.exhaustedUntil and state.exhaustedUntil > 0 and state.energy < maximum * Config.ExhaustedRecoverFraction
					and wasExhausted then
					state.exhaustedUntil = now + Config.TickSeconds
				end
				state.exhausted = now < state.exhaustedUntil
				state.staggered = now < state.staggerUntil
				state.locked = now < state.blockLockedUntil
				if state.energy ~= before or state.guard ~= beforeGuard or state.exhausted ~= wasExhausted
					or state.staggered ~= wasStaggered or state.locked ~= wasLocked or state.blocking ~= wasBlocking then
					publish(player, state, now)
				end
			end
		end
	end)
end

return Combat
