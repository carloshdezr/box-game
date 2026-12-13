-- Cálculos compartidos de combate: el servidor decide, el cliente los usa solo para verse a tiempo.
local CollectionService = game:GetService("CollectionService")
local Config = require(script.Parent.Config.Combat)
local Boxer = require(script.Parent.Config.Boxer)
local Combat = {}
local RunService = game:GetService("RunService")

Combat.TargetTag = "BoxerTarget"

function Combat.SpeedFactor(velocidad)
	return math.max(Config.MinSpeedFactor, 1 / (1 + math.max(velocidad or 1, 0) / Config.SpeedDivisor))
end

function Combat.PunchDuration(name, velocidad, tired)
	return Boxer.PunchSeconds[name] * Combat.SpeedFactor(velocidad) * (tired and Config.TiredPunchSlowdown or 1)
end

-- Alcance contra un peleador para este golpe (el contragolpe de lado llega un poco más).
function Combat.ReachFor(punch)
	return Config.FighterReach + (Config.SideCounter.Punches[punch] and Config.SideCounter.ExtraReach or 0)
end

-- Qué tan de frente hay que estar (producto punto mínimo) para que conecte este golpe contra un peleador.
function Combat.FacingFor(punch, default)
	return Config.SideCounter.Punches[punch] and Config.SideCounter.FacingDot or default
end

function Combat.MaxEnergy(stamina)
	return Config.EnergyBase + math.max(stamina or 1, 0) * Config.EnergyPerStamina
end

function Combat.Regen(stamina)
	return Config.RegenPerSecond + math.max(stamina or 1, 0) * Config.RegenPerStamina
end

-- Multiplicador de recuperación (jugador y NPC): guardia rápido, sin guardia lento, en aparato sin cambios.
function Combat.RegenMultiplier(blocking, training)
	if training then return Config.RegenTrainingMultiplier end
	return blocking and Config.RegenGuardMultiplier or Config.RegenOpenMultiplier
end

-- ¿Está golpeando (o cargando el pesado) o esquivando? Entonces no recupera energía.
local longestDodge = 0
for _, spec in pairs(Config.Dodge) do
	if type(spec) == "table" then longestDodge = math.max(longestDodge, spec.Seconds) end
end
function Combat.Busy(state, now)
	if state.chargeStart then return true end
	if now < (state.lastPunchEnd or 0) then return true end
	return now - (state.lastDodge or -math.huge) < longestDodge
end

-- Esquive (jugador y NPC): datos del tipo de esquive y empujón con arranque rápido y frenado suave.
function Combat.DodgeSpec(name)
	local D = Config.Dodge
	if name == "EsquiveIzq" or name == "EsquiveDer" then return D.Side end
	if name == "EsquiveAbajo" then return D.Duck end
	return D.Back
end

-- Límites del ring de la pelea actual (atributos que pone FightService en cada peleador): centro de la lona
-- (RingCentro) y hasta dónde puede llegar el centro del cuerpo en X y Z (RingLimite). nil fuera de pelea.
function Combat.RingBounds(character)
	local center, limit = character and character:GetAttribute("RingCentro"), character and character:GetAttribute("RingLimite")
	if typeof(center) ~= "Vector3" or type(limit) ~= "number" then return nil end
	return center, limit
end

-- Cuánto puede avanzar `position` en `unit` sin pasar el límite del ring (math.huge si no hay ring).
function Combat.RingRoom(character, position, unit)
	local center, limit = Combat.RingBounds(character)
	if not center then return math.huge end
	local room = math.huge
	local offset = position - center
	for _, axis in ipairs({ "X", "Z" }) do
		local u = unit[axis]
		if math.abs(u) > 1e-3 then
			room = math.min(room, (limit - math.sign(u) * offset[axis]) / math.abs(u))
		end
	end
	return math.max(room, 0)
end

-- Si el peleador quedó fuera del ring (o cayó de la lona), lo regresa adentro, quieto y de pie.
-- Lo usan la vigilancia del servidor (FightService) y la del cliente para su propio personaje (RingGuard).
function Combat.KeepInRing(character)
	local center, limit = Combat.RingBounds(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not center or not root then return false end
	local offset = root.Position - center
	local outside = math.abs(offset.X) > limit + 0.4 or math.abs(offset.Z) > limit + 0.4 or offset.Y < -1
	if not outside then return false end
	local x = math.clamp(offset.X, -(limit - 0.5), limit - 0.5)
	local z = math.clamp(offset.Z, -(limit - 0.5), limit - 0.5)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local y = center.Y + 0.2 + (humanoid and humanoid.HipHeight or 2) + root.Size.Y / 2
	for _, v in ipairs(root:GetDescendants()) do
		if v:IsA("LinearVelocity") then v:Destroy() end -- empujones o vuelo del remate que lo sacaron
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
	local at = Vector3.new(center.X + x, math.max(y, root.Position.Y), center.Z + z)
	if offset.Y < -1 then at = Vector3.new(at.X, y, at.Z) end
	character:PivotTo(CFrame.lookAt(at, at + look))
	root.AssemblyLinearVelocity = Vector3.zero
	character:SetAttribute("RingCorrecciones", (character:GetAttribute("RingCorrecciones") or 0) + 1)
	return true
end

-- Empuja `root` en `direction` (horizontal) `distance` studs en `seconds`, con arranque rápido y frenado suave.
-- Funciona en el cliente (jugador) y en el servidor (NPC). La velocidad baja hasta 0 al final.
-- 2026-12-13: la velocidad nunca pasa la inicial (antes, si una pared lo frenaba, recalculaba con la distancia que
-- faltaba y el tiempo que quedaba, la velocidad se disparaba y el peleador atravesaba las paredes del ring), y en
-- pelea la distancia se recorta para no pasar el límite del ring.
function Combat.Shove(root, direction, distance, seconds)
	local attachment = root:FindFirstChild("RootAttachment")
	if not attachment or direction.Magnitude < 0.01 or distance <= 0 then return seconds end
	local ease = Config.Dodge.Ease
	local unit = (direction * Vector3.new(1, 0, 1))
	if unit.Magnitude < 0.01 then return seconds end
	unit = unit.Unit
	distance = math.min(distance, Combat.RingRoom(root.Parent, root.Position, unit))
	if distance <= 0.02 then return seconds end
	local maxSpeed = distance * (ease + 1) / seconds
	local push = Instance.new("LinearVelocity")
	push.Name = "Esquive"
	push.Attachment0 = attachment
	push.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	push.MaxAxesForce = Vector3.new(1, 0, 1) * 1e7 -- fuerte: el Humanoid intenta frenar y le quitaría distancia
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VectorVelocity = unit * maxSpeed
	push.Parent = root
	local started = os.clock()
	local origin = root.Position
	if RunService:IsStudio() then root:SetAttribute("StudioShoveTarget", distance) end
	local connection
	connection = game:GetService("RunService").Heartbeat:Connect(function()
		-- Cada cuadro recalcula la velocidad con lo que falta (frenado suave), sin pasar la velocidad inicial.
		local remainingTime = seconds - (os.clock() - started)
		local remaining = distance - (root.Position - origin):Dot(unit)
		local room = Combat.RingRoom(root.Parent, root.Position, unit)
		if remainingTime <= 0 or remaining <= 0.02 or room <= 0.05 or not push.Parent then
			connection:Disconnect()
			if RunService:IsStudio() then
				root:SetAttribute("StudioShoveDistance", (root.Position-origin):Dot(unit))
				root:SetAttribute("StudioShoveFinished", os.clock())
			end
			push:Destroy()
			root.AssemblyLinearVelocity = root.AssemblyLinearVelocity * Vector3.new(0, 1, 0) -- sin inercia al terminar
			return
		end
		push.VectorVelocity = unit * math.min(remaining * (ease + 1) / remainingTime, maxSpeed, room / math.max(remainingTime, 1 / 60))
	end)
	return seconds
end

-- Esquive: el empujón con la distancia y duración de Config/Combat.lua → Dodge.
function Combat.Dodge(root, direction, name)
	local spec = Combat.DodgeSpec(name)
	return Combat.Shove(root, direction, spec.Distance, spec.Seconds)
end

-- Tipo de impacto (Ligero, Pesado, Contra o Bloqueado) para los efectos de Config/Combat.lua → Impact.
function Combat.ImpactClass(punch, result, counter)
	if result == "Bloqueado" then return "Bloqueado" end
	if counter then return "Contra" end
	if result == "Roto" or Config.Impact.HeavyPunches[punch] then return "Pesado" end
	return "Ligero"
end

-- Temblor según el daño (sin multiplicar por quién pega ni por celular).
function Combat.ShakeFor(damage)
	local shake = Config.Impact.Shake
	return math.min(shake.Max, shake.Base + shake.PerDamage * (damage or 0))
end

-- Objetivo golpeable más cercano frente al personaje (por ahora, los sacos).
-- Devuelve la parte y el punto de contacto, o nil.
function Combat.FindTarget(character, extraReach)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.01 then return nil end
	look = look.Unit
	local best, bestDistance, bestPoint
	for _, part in ipairs(CollectionService:GetTagged(Combat.TargetTag)) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local offset = (part.Position - root.Position) * Vector3.new(1, 0, 1)
			local radius = math.min(part.Size.X, part.Size.Z) / 2
			local distance = offset.Magnitude - radius
			local facing = offset.Magnitude > 0.01 and offset.Unit:Dot(look) or 1
			local vertical = math.abs(part.Position.Y - root.Position.Y) <= part.Size.Y / 2 + 2
			if vertical and facing >= Config.FacingDot and distance <= Config.Reach + (extraReach or 0)
				and (not bestDistance or distance < bestDistance) then
				local toward = offset.Magnitude > 0.01 and -offset.Unit or -look
				local height = math.clamp(root.Position.Y + 0.6, part.Position.Y - part.Size.Y / 2 + 0.4, part.Position.Y + part.Size.Y / 2 - 0.4)
				best, bestDistance = part, distance
				bestPoint = Vector3.new(part.Position.X, height, part.Position.Z) + toward * radius
			end
		end
	end
	return best, bestPoint
end

return Combat
