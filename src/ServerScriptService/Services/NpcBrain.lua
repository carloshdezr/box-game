-- IA del NPC del ring: solo "aprieta los botones" del mismo CombatService que usa el jugador
-- (Combat.Punch, Combat.Dodge, Combat.Block). Se mueve por el ring, ataca con combos, a veces se cubre o
-- esquiva cuando ve venir tu golpe (con reacción a veces tarde) y se cubre y se aleja con poca energía.
-- No es perfecto a propósito: tras algunos combos se queda quieto un momento y deja oportunidades.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatConfig = require(ReplicatedStorage.Config.Combat)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Brain = {}
Brain.__index = Brain

local function between(range)
	return range[1] + math.random() * (range[2] - range[1])
end

function Brain.new(npc, foe, combat, ai, ring)
	local self = setmetatable({ npc = npc, foe = foe, combat = combat, ai = ai, ring = ring, active = false,
		nextThink = 0, nextAttack = 0, combo = 0, blockUntil = 0, openingUntil = 0, retreating = false,
		circleUntil = 0, circleDir = 1 }, Brain)
	-- Siempre de frente al rival (giro suave).
	local root = npc:WaitForChild("HumanoidRootPart")
	local attachment = Instance.new("Attachment")
	attachment.Name, attachment.Parent = "IAOrientacion", root
	local align = Instance.new("AlignOrientation")
	align.Mode, align.Attachment0 = Enum.OrientationAlignmentMode.OneAttachment, attachment
	align.Responsiveness, align.MaxTorque = 30, 1e7
	align.Parent = root
	self.align = align
	return self
end

function Brain:SetActive(on)
	self.active = on
	self.combo, self.reactAt = 0, nil
	local humanoid = self.npc:FindFirstChildOfClass("Humanoid")
	if humanoid and not on then humanoid:Move(Vector3.zero) end
end

function Brain:Destroy()
	self.active = false
	if self.align then self.align:Destroy() end
end

-- Punto dentro de la lona (sin pegarse a las cuerdas).
function Brain:clamp(position)
	local c, h = self.ring.center, self.ring.half - 1.5
	return Vector3.new(math.clamp(position.X, c.X - h, c.X + h), position.Y, math.clamp(position.Z, c.Z - h, c.Z + h))
end

function Brain:block(held)
	if held ~= self.blocking then
		self.blocking = held
		self.combat.Block(self.npc, held)
	end
end

function Brain:dodge(direction)
	local npc = self.npc
	local root = npc:FindFirstChild("HumanoidRootPart")
	local attachment = root and root:FindFirstChild("RootAttachment")
	if not attachment then return end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local right = look.Magnitude > 0.01 and look.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
	local name, push = "EsquiveAtras", -look
	if direction < 0 then name, push = "EsquiveIzq", -right elseif direction > 0 then name, push = "EsquiveDer", right end
	if not self.combat.Dodge(npc, name) then return end
	-- El mismo paso de esquive que el jugador (Config/Combat.lua → Dodge).
	Shared.Dodge(root, push, name)
end

function Brain:Step()
	local npc, ai = self.npc, self.ai
	local root = npc:FindFirstChild("HumanoidRootPart")
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	local foeCharacter = self.foe.Character
	local foeRoot = foeCharacter and foeCharacter:FindFirstChild("HumanoidRootPart")
	if not root or not humanoid or not foeRoot then return end
	local offset = (foeRoot.Position - root.Position) * Vector3.new(1, 0, 1)
	local distance = offset.Magnitude
	local direction = distance > 0.01 and offset.Unit or root.CFrame.LookVector
	self.align.CFrame = CFrame.lookAt(Vector3.zero, direction)
	if not self.active or self.disabled or npc:GetAttribute("PeleaPausa") then
		humanoid:Move(Vector3.zero)
		if self.blocking then self:block(false) end
		return
	end
	local now = workspace:GetServerTimeNow()
 local timing = CombatConfig.Readability
 -- Mismas reglas que el jugador: estar descubierto no lo congela (2026-12-10).
	-- Mismo alcance que el jugador (Config/Combat → FighterReach); ataca un poco antes del límite.
	local reach = CombatConfig.FighterReach - CombatConfig.NpcAttackMargin

	-- Reacción a tu golpe: la decide al verlo venir y la hace con retraso (a veces tarde).
	local foePunch = foeCharacter:GetAttribute("GolpeInicio")
	if foePunch and foePunch ~= self.lastFoePunch then
		self.lastFoePunch = foePunch
		if distance <= reach + 2 and not self.reactAt then
			local roll = math.random()
			self.reaction = roll < ai.DodgeChance and "dodge" or roll < ai.DodgeChance + ai.BlockChance and "block" or nil
			if self.reaction then self.reactAt = now + between({ ai.ReactionMin, ai.ReactionMax }) end
		end
	end
	if self.reactAt and now >= self.reactAt then
		self.reactAt = nil
		if self.reaction == "dodge" and (npc:GetAttribute("Energia") or 0) >= CombatConfig.DodgeCost then
			self:dodge(math.random() < 0.5 and -1 or 1)
		elseif self.reaction then
			self.blockUntil = now + between(ai.BlockHold)
			self.combo = 0
		end
	end

	if now < self.nextThink then return end
	self.nextThink = now + ai.ThinkSeconds
	-- Si el rival está sin aire (aturdido), aprovecha: ataca ya.
	if (foeCharacter:GetAttribute("AbiertoHasta") or 0)>now and self.lastPunish ~= foeCharacter:GetAttribute("AbiertoInicio") then
  self.lastPunish=foeCharacter:GetAttribute("AbiertoInicio")
		self.nextAttack, self.openingUntil, self.blockUntil = math.min(self.nextAttack, now), 0, 0
	end
	local energy, maximum = npc:GetAttribute("Energia") or 0, npc:GetAttribute("EnergiaMax") or 100
	local fraction = energy / math.max(maximum, 1)
	if fraction < ai.LowEnergy then self.retreating = true elseif fraction > ai.RecoverEnergy then self.retreating = false end

	-- Guardia: cuando reaccionó con bloqueo, mientras se recupera de energía (alejándose) y, entre combos,
	-- si le falta energía: cubierto recupera rápido y descubierto lento (mismas reglas que el jugador).
	local resting = self.combo == 0 and now < self.nextAttack and now >= self.openingUntil
		and fraction < (ai.GuardRestEnergy or 0)
	self:block(now < self.blockUntil or self.retreating or resting)

	-- Movimiento.
	local target
	if self.retreating then
		target = root.Position - direction * 4 + direction:Cross(Vector3.yAxis) * self.circleDir * 2
	elseif now < self.openingUntil then
		target = nil -- se queda quieto: oportunidad para el jugador
	elseif distance > ai.Distance + 0.6 or (distance > reach - 0.05 and now >= self.nextAttack - 0.3) then
		-- Se acerca hasta quedar a su distancia. MoveTo da por hecho cualquier paso de menos de 1 stud: si el
		-- destino queda más cerca que eso, el NPC se quedaba quieto justo fuera de alcance sin atacar.
		target = root.Position + direction * math.max(distance - ai.Distance, 1.5)
	elseif distance < ai.Distance - 1.2 then
		target = root.Position - direction * 1.5
	elseif now < self.circleUntil then
		target = root.Position + direction:Cross(Vector3.yAxis) * self.circleDir * 2
	elseif math.random() < ai.CircleChance * ai.ThinkSeconds then
		self.circleUntil, self.circleDir = now + 0.8 + math.random(), math.random() < 0.5 and -1 or 1
	end
	if target then humanoid:MoveTo(self:clamp(target)) else humanoid:Move(Vector3.zero) end

	-- Ataque: combos de 1 a N golpes cuando está a distancia y no se está cubriendo.
	if self.blocking or self.retreating or now < self.openingUntil then return end
	if self.combo == 0 and now >= self.nextAttack and distance <= reach then
		-- A veces, en vez del combo, el golpe pesado (mismo botón que el jugador: clic derecho).
		if math.random() < (ai.HeavyChance or 0) and self.combat.Punch(npc, "Heavy") then
			self.nextAttack = now + (npc:GetAttribute("GolpeDuracion") or 0) + between({timing.PauseMin,timing.PauseMax})
			if math.random() < ai.OpeningChance then self.openingUntil = now + ai.OpeningSeconds end
			return
		end
		self.combo = math.random(timing.BurstMin,timing.BurstMax)
	end
	if self.combo > 0 then
		if distance > CombatConfig.FighterReach + 0.2 then
			self.combo = 0
		elseif self.combat.Punch(npc) then
			self.combo -= 1
			-- Sin fintas automáticas: cada aviso debe conducir a un ataque legible.
			if self.combo == 0 then
				self.nextAttack = now + (npc:GetAttribute("GolpeDuracion") or 0) + between({timing.PauseMin,timing.PauseMax})
				if math.random() < ai.OpeningChance then self.openingUntil = now + ai.OpeningSeconds end
			end
		end
	end
end

return Brain
