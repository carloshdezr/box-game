-- Cálculos compartidos de combate: el servidor decide, el cliente los usa solo para verse a tiempo.
local CollectionService = game:GetService("CollectionService")
local Config = require(script.Parent.Config.Combat)
local Boxer = require(script.Parent.Config.Boxer)
local Combat = {}

Combat.TargetTag = "BoxerTarget"

function Combat.SpeedFactor(velocidad)
	return math.max(Config.MinSpeedFactor, 1 / (1 + math.max(velocidad or 1, 0) / Config.SpeedDivisor))
end

function Combat.PunchDuration(name, velocidad, tired)
	return Boxer.PunchSeconds[name] * Combat.SpeedFactor(velocidad) * (tired and Config.TiredPunchSlowdown or 1)
end

function Combat.MaxEnergy(stamina)
	return Config.EnergyBase + math.max(stamina or 1, 0) * Config.EnergyPerStamina
end

function Combat.Regen(stamina)
	return Config.RegenPerSecond + math.max(stamina or 1, 0) * Config.RegenPerStamina
end

-- Esquive (jugador y NPC): datos del tipo de esquive y empujón con arranque rápido y frenado suave.
function Combat.DodgeSpec(name)
	local D = Config.Dodge
	if name == "EsquiveIzq" or name == "EsquiveDer" then return D.Side end
	if name == "EsquiveAbajo" then return D.Duck end
	return D.Back
end

-- Mueve `root` en `direction` (horizontal, unitario) la distancia del esquive `name`. Devuelve la duración.
-- Funciona en el cliente (jugador) y en el servidor (NPC). La velocidad baja hasta 0 al final.
function Combat.Dodge(root, direction, name)
	local spec = Combat.DodgeSpec(name)
	local attachment = root:FindFirstChild("RootAttachment")
	if not attachment or direction.Magnitude < 0.01 then return spec.Seconds end
	local ease = Config.Dodge.Ease
	local initial = spec.Distance * (ease + 1) / spec.Seconds
	local push = Instance.new("LinearVelocity")
	push.Name = "Esquive"
	push.Attachment0 = attachment
	push.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	push.MaxAxesForce = Vector3.new(1, 0, 1) * 1e7 -- fuerte: el Humanoid intenta frenar y le quitaría distancia
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VectorVelocity = direction.Unit * initial
	push.Parent = root
	local started = os.clock()
	local connection
	connection = game:GetService("RunService").Heartbeat:Connect(function()
		local t = (os.clock() - started) / spec.Seconds
		if t >= 1 or not push.Parent then
			connection:Disconnect()
			push:Destroy()
			return
		end
		push.VectorVelocity = direction.Unit * initial * (1 - t) ^ ease
	end)
	return spec.Seconds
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
