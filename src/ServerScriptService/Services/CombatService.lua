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
			-- Zona de espectadores (EspectadorService): ahí no se pelea.
			and not player:GetAttribute("Espectador")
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
		character:SetAttribute("GolpeAturdeHasta", state.hitStunUntil or 0)
  character:SetAttribute("InmuneAturdimientoHasta", state.hitImmuneUntil or 0)
  character:SetAttribute("Agotado", exhausted or nil)
		character:SetAttribute("Cansado", (tired and not exhausted) or nil)
		character:SetAttribute("Bloqueando", state.blocking or nil)
		character:SetAttribute("GuardiaRota", staggered or nil)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- En la zona de box y el ring (modo pelea) se camina más lento que en el resto del gym.
			local speeds = Config.WalkSpeed
			local box = character:GetAttribute("EnPelea") == true
			-- En el pasillo central se camina más rápido (no aplica en pelea: EnPasillo se apaga en el ring).
			local corridor = character:GetAttribute("EnPasillo") and not character:GetAttribute("EnPelea")
			humanoid.WalkSpeed = staggered and Guard.StaggerWalkSpeed or exhausted and Config.Stun.WalkSpeed
				or state.blocking and speeds.Blocking
				or (corridor and (tired and speeds.CorridorTired or speeds.Corridor))
				or (box and (tired and speeds.BoxTired or speeds.Box) or (tired and speeds.GymTired or speeds.Gym))
		end
	end
end

-- Apertura autoritativa, compartida entre jugador y NPC.
function Combat.Open(fighter, reason, seconds)
 local character = characterOf(fighter)
 if not character or not character:GetAttribute("EnPelea") then return end
 local state, now = stateFor(fighter), workspace:GetServerTimeNow()
 -- Descubierto (2026-12-10): solo recibe más daño un momento (Readability.OpenDamageMultiplier).
 -- Nunca impide atacar, cubrirse ni esquivar, ni cancela el golpe en curso.
 state.openUntil = math.max(state.openUntil or 0, now + seconds)
 character:SetAttribute("AbiertoHasta", state.openUntil)
 character:SetAttribute("AbiertoMotivo", reason)
 character:SetAttribute("AbiertoInicio", now)
 publish(fighter, state, now)
end

function Combat.SetOpponent(fighter, opponent)
 stateFor(fighter).opponent = opponent
end

-- Registrar amenaza antes de desplazar al defensor: alejarse a tiempo cuenta.
local function recordPerfect(fighter, state, now)
 state.perfect = nil
 local opponent = state.opponent
 local attack = opponent and sessions[opponent] and sessions[opponent].current
 if not attack or attack.impacted or attack.token ~= sessions[opponent].punchToken then return end
 local left = attack.impactAt - now
 if left <= 0 or left > Config.Evade.WindowSeconds then return end
 local a, b = characterOf(opponent), characterOf(fighter)
 local ar, br = a and a:FindFirstChild("HumanoidRootPart"), b and b:FindFirstChild("HumanoidRootPart")
 if not ar or not br then return end
 local offset = (br.Position-ar.Position)*Vector3.new(1,0,1)
 local Fight = require(ReplicatedStorage.Config.Fight)
 if offset.Magnitude > Shared.ReachFor(attack.name) then return end
 if offset.Magnitude > .1 and offset.Unit:Dot(ar.CFrame.LookVector) < Shared.FacingFor(attack.name, Fight.FacingDot) then return end
 state.perfect = {opponent=opponent,token=attack.token,exact=left<=Config.Readability.PerfectWindowSeconds}
end

function Combat.ResolvePerfect(defender, attacker)
 local state, attackState = sessions[defender], sessions[attacker]
 local perfect = state and state.perfect
 if not perfect or perfect.opponent ~= attacker or not attackState or perfect.token ~= attackState.punchToken then return false end
 state.perfect = nil
 local character, now = characterOf(defender), workspace:GetServerTimeNow()
 if not character or character:GetAttribute("PeleaPausa") then return false end
 -- Evitó un golpe que sí le iba a pegar: ventana de contragolpe (y cámara lenta en su pantalla).
 character:SetAttribute("EsquiveEvitoInicio", now)
 Combat.OpenCounter(defender)
 if perfect.exact then
  character:SetAttribute("EsquivePerfectoInicio", now)
  -- Un golpe que no conecta solo deja descubierto si era el pesado.
  local attack = attackState.current
  if attack and attack.name == Config.Heavy.Name then
   Combat.Open(attacker,"Esquive perfecto",Config.Readability.PerfectOpenSeconds)
  end
 end
 return true
end

-- Ruptura de stamina: aturdido unos segundos (salvo que acabe de despertar de otro aturdido).
local function stun(player, state, now)
	if now < (state.stunImmuneUntil or 0) or now < state.exhaustedUntil then return end
	local Stun = Config.Stun
	state.exhaustedUntil = now + Stun.Seconds
	state.stunImmuneUntil = state.exhaustedUntil + Stun.ImmuneSeconds
	state.stunned = true
	if Stun.BreaksGuard then state.guard, state.lastGuardHit = 0, now end
	local character = characterOf(player)
	if character then character:SetAttribute("AturdidoInicio", now) end
 Combat.Open(player,"Sin aire",Config.Readability.ExhaustedOpenSeconds)
end

-- Gasta energía; si se vacía, el boxeador queda aturdido unos segundos.
local function spend(player, state, amount, now)
	state.energy = math.max(0, (state.energy or maxEnergy(player)) - amount)
	state.lastSpend = now
	if state.energy <= 0 then stun(player, state, now) end
	publish(player, state, now)
end

-- Vuelve a aplicar la velocidad y los atributos (por ejemplo, al entrar o salir de la zona de box).
function Combat.Refresh(player)
	local state = sessions[player]
	if state then publish(player, state, workspace:GetServerTimeNow()) end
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

-- kind = nil (clic izquierdo, sigue el combo) o "Heavy" (clic derecho, golpe pesado).
function Combat.Punch(player, kind)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	local tolerance = Config.ServerToleranceSeconds
	-- Sin aire, guardia rota o descubierto no impiden pegar (2026-12-10); sin energía no alcanza para el golpe.
	if state.blocking then return false end
	if now < (state.hitStunUntil or 0) then return false end
	if now < state.nextPunch - tolerance then return false end
	local heavy = kind == "Heavy"
	if heavy and now < (state.nextHeavy or 0) - tolerance then return false end
	-- Sin aire y sin energía para el siguiente golpe: no sale (antes de tocar combo y tiempos).
	if now < state.exhaustedUntil then
		local nextName = heavy and Config.Heavy.Name or Config.Combo[state.combo % #Config.Combo + 1]
		if (state.energy or 0) < Config.PunchCost[nextName] then return false end
	end
	-- Carga del pesado (0 a 1): la mide el servidor desde que empezó a cargar.
	local charge = 0
	if heavy and state.chargeStart then
		charge = math.clamp((now - state.chargeStart) / Config.Heavy.Charge.MaxSeconds, 0, 1)
	end
	Combat.StopCharge(player)
	if now - state.lastPunchEnd > Config.ComboResetSeconds then state.combo = 0 end
	local comboBefore = state.combo
	local name
	if heavy then
		name = Config.Heavy.Name
		if Config.Heavy.ResetsCombo then state.combo = 0 end
	else
		state.combo = state.combo % #Config.Combo + 1
		name = Config.Combo[state.combo]
	end
	-- Contragolpe de lado: clic izquierdo poco después de un esquive lateral (Config/Combat → SideCounter).
	local side = state.side
	state.side = nil
	character:SetAttribute("VentanaLado", nil)
	if side and not heavy and now <= side.untilTime + tolerance then
		name, state.combo = side.name, 0
	else
		side = nil
	end
	local tired = Combat.IsTired(player)
	local duration = Shared.PunchDuration(name, player:GetAttribute("Velocidad"), tired)
	local impactDelay = duration * Boxer.ImpactFraction[name]
 local warning = character:GetAttribute("NPC") and (heavy and Config.Readability.HeavyWarningSeconds or Config.Readability.LightWarningSeconds)
	-- Pesado cargado: la carga ya fue la preparación; al soltar el guante sale de golpe (más rápido que un
	-- pesado normal) y luego se recupera igual que siempre.
	local release = Config.Heavy.Charge
	if heavy and not warning and charge >= release.FastReleaseFrom then
		duration = release.ReleaseImpactSeconds + duration * (1 - Boxer.ImpactFraction[name])
		impactDelay = release.ReleaseImpactSeconds
	end
 if warning then duration = duration - impactDelay + warning; impactDelay = warning end
 local start = math.max(now, state.nextPunch, side and side.from or 0)
	local exposed = heavy and Config.Heavy.ExposedSeconds or (name == "Uppercut" and Config.UppercutExposedSeconds or 0)
	state.lastPunchEnd = start + duration
	state.nextPunch = start + duration + exposed
	if heavy then
		state.nextHeavy = start + duration + Config.Heavy.CooldownSeconds
		-- Expuesto: tampoco puede esquivar hasta que pase.
		state.nextDodge = math.max(state.nextDodge, start + duration + exposed)
	end
	local cost = Config.PunchCost[name] + (heavy and Config.Heavy.Charge.ExtraCost * charge or 0)
	-- Sin aire (2026-12-10): puedes pegar en cuanto recuperes energía para el golpe; no por estar descubierto.
	local wasExhausted = now < state.exhaustedUntil
	if wasExhausted and (state.energy or 0) < cost then return false end
	spend(player, state, cost, now)
	-- El golpe que te deja sin aire no sale.
	if not wasExhausted and now < state.exhaustedUntil then return false end
	character:SetAttribute("GolpeCarga", heavy and charge > 0 and charge or nil)
	-- Golpe en curso (la finta puede cancelarlo antes del impacto).
	state.punchToken = (state.punchToken or 0) + 1
	local token = state.punchToken
	state.current = { name = name, start = start, duration = duration, token = token, combo = comboBefore, heavy = heavy, charge = charge, impactAt = start + impactDelay }
	character:SetAttribute("GolpeImpactoEn", start + impactDelay)
 character:SetAttribute("AvisoHasta", warning and start + warning or nil)
 character:SetAttribute("AvisoDuracion", warning)
 character:SetAttribute("GolpeDuracion", duration)
	character:SetAttribute("Golpe", name)
	character:SetAttribute("GolpeInicio", start)
	-- Contragolpe de lado: paso hacia el rival antes del impacto. Al NPC lo mueve el servidor; al jugador, su cliente
	-- (atributo GolpeEmbestida = dirección × studs, como el esquive).
	local lunge
	if side then
		local opponent = state.opponent and characterOf(state.opponent)
		local a, o = character:FindFirstChild("HumanoidRootPart"), opponent and opponent:FindFirstChild("HumanoidRootPart")
		local toward = (a and o) and (o.Position - a.Position) * Vector3.new(1, 0, 1) or Vector3.zero
		if a and toward.Magnitude > 0.1 then
			local studs = math.clamp(toward.Magnitude - Config.FighterReach * 0.8, 0, Config.SideCounter.LungeStuds)
			lunge = toward.Unit * math.max(studs, 0.01) -- la dirección también sirve para girar hacia el rival
			if not player:IsA("Player") then
				a.CFrame = CFrame.lookAt(a.Position, a.Position + toward.Unit) -- gira hacia el rival
				if studs > 0 then
					task.delay(math.max(0, start - now), function() Shared.Shove(a, toward.Unit, studs, impactDelay) end)
				end
			end
		end
	end
	character:SetAttribute("GolpeEmbestida", lunge)
	task.delay(start - now + impactDelay, function()
		if state.punchToken ~= token then return end -- se canceló (finta)
		if state.current and state.current.token == token then state.current.impacted = true end
		if characterOf(player) ~= character or not character.Parent or character:GetAttribute("PeleaPausa") or character:GetAttribute("KO") then return end
		for _, handler in ipairs(impactHandlers) do
			task.spawn(handler, player, character, name, tired)
		end
	end)
	return true
end

-- Carga del golpe pesado (mantener clic derecho). Mismas condiciones que para golpear.
function Combat.StartCharge(player)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	local tolerance = Config.ServerToleranceSeconds
	if state.chargeStart or state.blocking then return false end
	if now < (state.hitStunUntil or 0) or now < state.nextPunch - tolerance or now < (state.nextHeavy or 0) - tolerance then return false end
	state.chargeStart = now
	state.chargeToken = (state.chargeToken or 0) + 1
	local token = state.chargeToken
	character:SetAttribute("CargaInicio", now)
	-- Si la mantiene de más, el golpe sale solo.
	task.delay(Config.Heavy.Charge.AutoReleaseSeconds, function()
		if state.chargeToken == token and state.chargeStart then Combat.Punch(player, "Heavy") Combat.StopCharge(player) end
	end)
	return true
end

function Combat.StopCharge(player)
	local state = sessions[player]
	if not state or not state.chargeStart then return end
	state.chargeStart = nil
	state.chargeToken = (state.chargeToken or 0) + 1
	local character = characterOf(player)
	if character then character:SetAttribute("CargaInicio", nil) end
end

function Combat.IsCharging(player)
	local state = sessions[player]
	return state ~= nil and state.chargeStart ~= nil
end

-- Finta: cancela el golpe en curso si todavía se está preparando. Devuelve true si se canceló.
function Combat.Feint(player)
	local state = sessions[player]
	local current = state and state.current
	if not current or current.token ~= state.punchToken then return false end
	local now = workspace:GetServerTimeNow()
	local Feint = Config.Feint
	if current.impacted then return false end -- el golpe ya pegó
	local fraction = Feint.LatestFractionByPunch and Feint.LatestFractionByPunch[current.name] or Feint.LatestFraction
	if now > current.start + (current.impactAt-current.start) * fraction + Config.ServerToleranceSeconds then
		return false -- el golpe ya va
	end
	state.punchToken += 1 -- el impacto programado ya no ocurre
	state.current = nil
	-- No gasta lo del golpe; gasta la finta (el doble si se abusa).
	state.feints = state.feints or {}
	for i = #state.feints, 1, -1 do
		if now - state.feints[i] > Feint.WindowSeconds then table.remove(state.feints, i) end
	end
	table.insert(state.feints, now)
	local cost = #state.feints > Feint.MaxPerWindow and Feint.Cost * 2 or Feint.Cost
	state.energy = math.min(maxEnergy(player), (state.energy or maxEnergy(player)) + Config.PunchCost[current.name])
	if not current.heavy then state.combo = current.combo end -- el combo no avanza
	state.nextPunch = now + Feint.RecoverSeconds
	state.lastPunchEnd = now
	if current.heavy then state.nextHeavy, state.nextDodge = now + Feint.RecoverSeconds, now end
	spend(player, state, cost, now)
	local character = characterOf(player)
	if character then character:SetAttribute("FintaInicio", now); character:SetAttribute("AvisoHasta", nil) end
	return true
end

function Combat.Dodge(player, direction)
	local ok, character = ready(player)
	if not ok then return false end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	if now < state.nextDodge - Config.ServerToleranceSeconds then return false end
	if state.chargeStart then return false end -- cargando el pesado: vulnerable, sin esquive
	if (state.energy or maxEnergy(player)) < Config.DodgeCost then return false end
	state.nextDodge = now + Config.DodgeCooldownSeconds
	state.lastDodge = now
 recordPerfect(player,state,now)
	-- Esquive lateral: abre el contragolpe de lado (Config/Combat → SideCounter).
	local sideName = Config.SideCounter.Names[direction]
	if sideName then
		local seconds = Config.Dodge.Side.Seconds
		state.side = { name = sideName, from = now + seconds * Config.SideCounter.EarliestFraction,
			untilTime = now + seconds + Config.SideCounter.WindowSeconds }
	else
		state.side = nil
	end
	character:SetAttribute("VentanaLado", state.side and state.side.untilTime or nil)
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
	-- Descubierto, sin aire o guardia rota no impiden cubrirse (2026-12-10). Con la barra de guardia en 0
	-- la guardia no protege (ReceiveHit) y solo se rellena sin cubrirse.
	return (ready(player) and now >= (state.blockResumeAt or 0)) and true or false
end

function Combat.Block(player, held)
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	state.wantBlock = (held == true and ready(player) and not state.chargeStart) and true or false
	state.blocking = state.wantBlock and canBlock(player, state, now)
	publish(player, state, now)
	return state.blocking
end

-- Ventana de contragolpe (Config.Counter): se abre con un esquive a tiempo y se gasta con el primer golpe
-- que conecte. Los clientes ven el atributo VentanaContra (los guantes brillan).
function Combat.OpenCounter(fighter)
	local state = stateFor(fighter)
	state.counterUntil = workspace:GetServerTimeNow() + Config.Counter.WindowSeconds
	local character = characterOf(fighter)
	if character then character:SetAttribute("VentanaContra", state.counterUntil) end
end

function Combat.HasCounter(fighter)
	local state = sessions[fighter]
	return state ~= nil and workspace:GetServerTimeNow() <= (state.counterUntil or 0)
end

-- Gasta la ventana si estaba abierta. Devuelve true si este golpe es un contragolpe.
function Combat.TakeCounter(fighter)
	if not Combat.HasCounter(fighter) then return false end
	local state = sessions[fighter]
	state.counterUntil = nil
	local character = characterOf(fighter)
	if character then
		character:SetAttribute("VentanaContra", nil)
		character:SetAttribute("Contraataque", workspace:GetServerTimeNow())
	end
	return true
end

-- Solo interrumpe ataques. Bloqueo y esquive conservan sus validaciones propias.
local function hitStun(fighter, state, character, punch, counter, now)
 local settings = Config.HitStun
 if now < (state.hitImmuneUntil or 0) then return end
 if now - (state.lastCleanHit or -math.huge) > settings.ChainGapSeconds then state.cleanChain=0 end
 state.lastCleanHit=now
 state.cleanChain=(state.cleanChain or 0)+1
 if state.cleanChain >= settings.ChainHits then
  state.cleanChain=0
  state.hitStunUntil=0
  state.hitImmuneUntil=now+settings.ImmunitySeconds
  return -- el tercer golpe ya libera; los siguientes dañan pero no interrumpen
 end
 local seconds=counter and settings.CounterSeconds
  or punch==Config.Heavy.Name and settings.HeavySeconds or settings.LightSeconds
 state.hitStunUntil=math.max(state.hitStunUntil or 0,now+seconds)
 local current=state.current
 if current and current.heavy and state.nextDodge==current.start+current.duration+Config.Heavy.ExposedSeconds then
  state.nextDodge=now -- cancelar el pesado no debe impedir el esquive de salida
 end
 state.punchToken=(state.punchToken or 0)+1
 state.current=nil
 state.nextPunch=now -- la espera restante es hitStun, no la del ataque cancelado
 character:SetAttribute("AvisoHasta",nil)
 character:SetAttribute("GolpeInterrumpidoInicio",now)
end

-- Golpe recibido (rival del ring o StudioDebug). Devuelve "Esquivado", "Bloqueado", "Roto" o "Limpio" y el
-- daño hecho. `cleanDamage` = daño de un golpe limpio ya calculado con los stats (ring); sin él, el de Config.
-- `attacker` = quien pega: si tiene la ventana de contragolpe abierta, pega más fuerte (y la gasta); si el
-- golpe se esquiva, se le abre la ventana al que esquivó.
-- En el ring (atributo EnPelea) la vida es el atributo Vida que lleva FightService: aquí no se toca el Humanoid.
function Combat.ReceiveHit(player, punch, cleanDamage, attacker)
	local ok, character = ready(player)
	if not ok or not Config.PunchDamage[punch] then return nil end
	local state = stateFor(player)
	local now = workspace:GetServerTimeNow()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local base = cleanDamage or Config.PunchDamage[punch]
	local result, damage
	local dodged = now - state.lastDodge <= Config.DodgeWindowSeconds
	local counter = not dodged and attacker ~= nil and Combat.TakeCounter(attacker)
	local multiplier = math.max(counter and Config.Counter.DamageMultiplier or 1,
  now < (state.openUntil or 0) and Config.Readability.OpenDamageMultiplier or 1,
  now < state.exhaustedUntil and Config.Stun.DamageTakenMultiplier or 1)
 base *= multiplier -- no apilar los tres premios
	-- Aturdido (sin aire): recibe más daño.
	-- Sin aire incluido en el multiplicador anterior.
	if dodged then
		result, damage = "Esquivado", 0
	elseif state.blocking and state.guard > 0 then
  state.cleanChain, state.hitStunUntil = 0, 0
  state.guard -= Guard.Damage[punch] * (counter and Config.Counter.GuardDamageMultiplier or 1)
		state.lastGuardHit = now
		damage = base * Guard.ChipFraction
		result = "Bloqueado"
		if state.guard <= 0 then
			-- Guardia rota: tambaleo sin poder moverse bien y sin poder cubrirse un rato.
			result, state.guard, state.blocking = "Roto", 0, false
			state.staggerUntil = now + Guard.BreakStaggerSeconds
			state.blockLockedUntil = now + Guard.BreakLockoutSeconds
			character:SetAttribute("GuardiaRotaInicio", now)
 Combat.Open(player,"Guardia rota",Config.Readability.BrokenOpenSeconds)
		end
	else
		result, damage = "Limpio", base
  hitStun(player,state,character,punch,counter,now)
		Combat.StopCharge(player) -- un golpe limpio corta la carga
	end
	if damage > 0 and not character:GetAttribute("EnPelea") then
		-- Sin KO fuera del ring hasta la Fase 4: en el gym la vida no baja de MinGymHealth.
		humanoid.Health = math.max(Config.MinGymHealth, humanoid.Health - damage)
	end
	character:SetAttribute("GolpeRecibido", punch)
	character:SetAttribute("GolpeRecibidoTipo", result)
	-- Fuerte = contragolpe justo después de que el otro esquivó (reacción grande); si no, ligera.
	character:SetAttribute("GolpeRecibidoFuerte", (counter and result == "Limpio") or nil)
	-- Datos para la sensación de impacto (Config.Impact): tipo, daño base y dirección del golpe.
	local class = Shared.ImpactClass(punch, result, counter)
	local feltDamage = (Config.PunchDamage[punch] or 0) * (counter and Config.Counter.DamageMultiplier or 1)
	local chargeOf = punch == Config.Heavy.Name and attacker and characterOf(attacker)
	if chargeOf then feltDamage *= 1 + Config.Heavy.Charge.DamageBonus * (chargeOf:GetAttribute("GolpeCarga") or 0) end
	local attackerCharacter = attacker and characterOf(attacker)
	local attackerRoot = attackerCharacter and attackerCharacter:FindFirstChild("HumanoidRootPart")
	local root = character:FindFirstChild("HumanoidRootPart")
	local direction = (attackerRoot and root) and ((root.Position - attackerRoot.Position) * Vector3.new(1, 0, 1)) or Vector3.zero
	direction = direction.Magnitude > 0.01 and direction.Unit or (root and -root.CFrame.LookVector or Vector3.zero)
	-- Pesado cargado: más empuje (Config.Heavy.Charge.PushBonus).
	local attackerCharge = (punch == Config.Heavy.Name and attackerCharacter) and (attackerCharacter:GetAttribute("GolpeCarga") or 0) or 0
	local pushScale = 1 + Config.Heavy.Charge.PushBonus * attackerCharge
	character:SetAttribute("GolpeRecibidoEmpuje", pushScale ~= 1 and pushScale or nil)
	if result ~= "Esquivado" then
		character:SetAttribute("GolpeRecibidoClase", class)
		character:SetAttribute("GolpeRecibidoDano", feltDamage)
		character:SetAttribute("GolpeRecibidoDir", direction)
		-- Retroceso: el NPC lo mueve el servidor; un jugador se mueve en su propio cliente (como el esquive).
		if not player:IsA("Player") and root and not character:GetAttribute("KO") then
			Shared.Shove(root, direction, (Config.Impact.Push[class] or 0) * pushScale, Config.Impact.PushSeconds)
		end
		if attackerCharacter then
			attackerCharacter:SetAttribute("ImpactoClase", class)
			attackerCharacter:SetAttribute("ImpactoDano", feltDamage)
			attackerCharacter:SetAttribute("ImpactoInicio", now)
		end
	end
	character:SetAttribute("GolpeRecibidoInicio", now)
	publish(player, state, now)
	return result, damage, counter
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
	Combat.StopCharge(fighter)
	state.blocking, state.wantBlock, state.exhaustedUntil, state.combo = false, false, 0, 0
	state.staggerUntil, state.blockLockedUntil, state.guard = 0, 0, Guard.Max
	state.stunned, state.stunImmuneUntil, state.counterUntil = false, 0, nil
	state.energy = maxEnergy(fighter)
 state.openUntil, state.perfect, state.opponent = 0,nil,nil
 state.hitStunUntil, state.hitImmuneUntil, state.cleanChain, state.lastCleanHit = 0,0,0,nil
 state.punchToken = (state.punchToken or 0)+1
 state.current, state.nextPunch, state.nextDodge, state.nextHeavy = nil,0,0,0
 state.lastDodge, state.blockResumeAt = -math.huge,0
 local character = characterOf(fighter)
 if character then
  for _,name in ipairs({"GolpeInterrumpidoInicio","AbiertoHasta","AbiertoInicio","AbiertoMotivo","AvisoHasta","AvisoDuracion","EsquivePerfectoInicio","VentanaContra"}) do character:SetAttribute(name,nil) end
 end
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
	if value <= 0 then stun(player, state, state.lastSpend) end
	publish(player, state, state.lastSpend)
	return true
end

function Combat.Start()
	Remotes.BoxerPunch.OnServerEvent:Connect(function(player, kind)
		Combat.Punch(player, kind == "Heavy" and "Heavy" or nil)
		if kind == "Heavy" then Combat.StopCharge(player) end -- si no pudo salir, la carga igual se suelta
	end)
	Remotes.BoxerAction.OnServerEvent:Connect(function(player, action, value)
		if action == "Dodge" then Combat.Dodge(player, value)
		elseif action == "Feint" then Combat.Feint(player)
		elseif action == "Block" then Combat.Block(player, value == true)
		elseif action == "HeavyCharge" then
			if value == true then Combat.StartCharge(player) else Combat.StopCharge(player) end
		end
	end)
	Players.PlayerRemoving:Connect(function(player) sessions[player] = nil end)
	local function track(player)
		local function onSpawn(character)
			if player.Character ~= character then return end
			Combat.ResetFighter(player)
			local state = stateFor(player)
			state.blocking, state.exhaustedUntil, state.combo = false, 0, 0
			state.staggerUntil, state.blockLockedUntil, state.guard = 0, 0, Guard.Max
			state.energy = maxEnergy(player)
			task.defer(publish, player, state, workspace:GetServerTimeNow())
		end
		player.CharacterAdded:Connect(onSpawn)
		-- El mapa puede terminar de cargar después de la primera aparición.
		if player.Character and not sessions[player] then onSpawn(player.Character) end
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
				-- Con guardia se recupera rápido y sin guardia lento; golpeando o esquivando, nada.
				if now - state.lastSpend >= Config.RegenDelaySeconds and state.energy < maximum
					and not Shared.Busy(state, now) then
					local rate = Shared.Regen(player:GetAttribute("Stamina")) * Shared.RegenMultiplier(state.blocking, player:GetAttribute("TrainingStation") ~= nil)
					state.energy = math.min(maximum, state.energy + rate * step)
				end
				-- La guardia se rellena sola cuando no te cubres.
				if not state.blocking and now >= state.staggerUntil and now >= state.exhaustedUntil and now - state.lastGuardHit >= Guard.RegenDelaySeconds then
					state.guard = math.min(Guard.Max, state.guard + Guard.RegenPerSecond * step)
				end
				-- Al despertar del aturdido, quedas con un poco de energía.
				if state.stunned and now >= state.exhaustedUntil then
					state.stunned = false
					state.energy = math.max(state.energy, maximum * Config.Stun.RecoverEnergyFraction)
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
