-- Fase 4: ring y pelea contra NPC.
-- Ring en la zona de box (Config/Gym.lua → Ring): plataforma, lona, cuerdas, 4 esquinas con banquito,
-- escalones y luces. Se sube por la esquina del jugador (sureste) y ahí sale «Pelear contra NPC».
-- La pelea: 3 rounds (Config/Fight.lua), campana, descanso en las esquinas, KO con conteo o decisión
-- por daño hecho. El NPC usa el mismo CombatService que el jugador (NpcBrain solo aprieta los botones).
-- La vida del ring es el atributo Vida (no la del Humanoid); perder no quita stats.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Fight)
local CombatConfig = require(ReplicatedStorage.Config.Combat)
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local Rig = require(ReplicatedStorage.BoxerRig)
local Brain = require(script.Parent.NpcBrain)
local Fight = {}
local combat
local ring = {} -- piezas y posiciones del ring
local fight -- pelea en curso (o nil)

---------------------------------------------------------------- construcción del ring
local function part(parent, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cframe, true
	p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function Fight.BuildRing()
	local old = workspace:FindFirstChild("Ring")
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = "Ring"
	local info = Building.Ring
	local center = Building.Origin + Vector3.new(info.X, 0.5, info.Z) -- 0.5 = encima del piso
	local half = info.Size / 2 - 3 -- media lona (11)
	local height = 3 -- altura de la lona sobre el piso
	local palette = Theme.Gym
	local top = center.Y + height
	part(model, "Plataforma", Vector3.new(half * 2 + 2, height, half * 2 + 2), CFrame.new(center + Vector3.new(0, height / 2, 0)), palette.Dark)
	part(model, "Lona", Vector3.new(half * 2, 0.2, half * 2), CFrame.new(center.X, top + 0.1, center.Z), Color3.fromRGB(215, 222, 232), Enum.Material.Fabric)
	local logo = part(model, "LogoLona", Vector3.new(0.05, 6, 6), CFrame.new(center.X, top + 0.22, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
		palette.Saco, Enum.Material.Fabric)
	logo.Shape, logo.CanCollide = Enum.PartType.Cylinder, false
	-- Esquinas: jugador (rojo, sureste), NPC (azul, noroeste) y neutrales (blancas).
	local corners = {
		{ name = "Jugador", x = 1, z = 1, color = palette.Saco },
		{ name = "Rival", x = -1, z = -1, color = Color3.fromRGB(60, 110, 230) },
		{ name = "Neutral", x = 1, z = -1, color = Color3.fromRGB(240, 240, 240) },
		{ name = "Neutral", x = -1, z = 1, color = Color3.fromRGB(240, 240, 240) },
	}
	ring.corners = {}
	for _, c in ipairs(corners) do
		local at = Vector3.new(center.X + c.x * half, top, center.Z + c.z * half)
		part(model, "Poste", Vector3.new(0.6, 5, 0.6), CFrame.new(at + Vector3.new(0, 2.5, 0)), palette.Metal, Enum.Material.Metal)
		part(model, "Almohadilla", Vector3.new(0.9, 3.6, 0.9), CFrame.new(at + Vector3.new(0, 2.6, 0)), c.color)
		-- Banquito dentro de la esquina.
		local stoolAt = at - Vector3.new(c.x, 0, c.z) * 1.6
		local seat = part(model, "Banquito", Vector3.new(0.3, 1.5, 1.5), CFrame.new(stoolAt + Vector3.new(0, 1.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), palette.Dark)
		seat.Shape, seat.CanCollide = Enum.PartType.Cylinder, false
		local leg = part(model, "PataBanquito", Vector3.new(0.3, 1.1, 0.3), CFrame.new(stoolAt + Vector3.new(0, 0.6, 0)), palette.Metal)
		leg.CanCollide = false
		if c.name ~= "Neutral" then
			-- Dónde se para el peleador en su esquina (mirando al centro).
			local spot = at - Vector3.new(c.x, 0, c.z) * 3.4
			ring.corners[c.name] = CFrame.lookAt(spot, Vector3.new(center.X, spot.Y, center.Z))
		end
	end
	-- Cuerdas: tres alturas, de poste a poste (se puede pasar entre ellas; las paredes invisibles cierran en la pelea).
	for _, h in ipairs({ 1.4, 2.6, 3.8 }) do
		for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
			local at = Vector3.new(center.X + side[1] * half, top + h, center.Z + side[2] * half)
			local size = side[1] == 0 and Vector3.new(half * 2, 0.22, 0.22) or Vector3.new(0.22, 0.22, half * 2)
			local rope = part(model, "Cuerda", size, CFrame.new(at), h == 2.6 and palette.Saco or Color3.fromRGB(245, 245, 245))
			rope.CanCollide = false
		end
	end
	-- Paredes invisibles: solo cierran el ring durante la pelea.
	ring.walls = {}
	for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
		local at = Vector3.new(center.X + side[1] * (half + 0.3), top + 4, center.Z + side[2] * (half + 0.3))
		local size = side[1] == 0 and Vector3.new(half * 2 + 1, 8, 0.4) or Vector3.new(0.4, 8, half * 2 + 1)
		local wall = part(model, "MuroRing", size, CFrame.new(at), Color3.new(1, 1, 1))
		wall.Transparency, wall.CanCollide, wall.CanQuery = 1, false, false
		table.insert(ring.walls, wall)
	end
	-- Escalones en la esquina del jugador (bajan hacia el sur) con rampa invisible para caminar.
	local stepsX = center.X + half - 1.5
	local edge = center.Z + half + 1 -- borde sur de la plataforma
	local count = 6
	for i = 1, count do
		local h = height * (count - i + 1) / count
		local step = part(model, "Escalon", Vector3.new(3, h, 0.8), CFrame.new(stepsX, center.Y + h / 2, edge + (i - 0.5) * 0.8), palette.Trim)
		step.CanCollide = false
	end
	local run = count * 0.8
	local ramp = Instance.new("WedgePart")
	ramp.Name, ramp.Anchored, ramp.Transparency = "RampaEscalones", true, 1
	ramp.Size = Vector3.new(3, height, run)
	ramp.CFrame = CFrame.new(stepsX, center.Y + height / 2, edge + run / 2) * CFrame.Angles(0, math.rad(180), 0)
	ramp.Parent = model
	ring.outside = CFrame.lookAt(Vector3.new(stepsX, center.Y + 3, edge + run + 2), Vector3.new(stepsX, center.Y + 3, edge + run + 10))
	-- Entrada: en la esquina del jugador, arriba de los escalones.
	local entry = part(model, "EntradaRing", Vector3.new(2, 2, 2), CFrame.new(stepsX, top + 1.5, center.Z + half - 0.8), palette.Trim)
	entry.Transparency, entry.CanCollide = 1, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Pelear", "Pelear contra NPC", "Ring"
	prompt.KeyboardKeyCode, prompt.HoldDuration, prompt.MaxActivationDistance = Config.PromptKey, 0.3, 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = entry
	ring.prompt = prompt
	-- Luces sobre el ring.
	for _, c in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }) do
		local at = Vector3.new(center.X + c[1] * (half - 2), top + 14, center.Z + c[2] * (half - 2))
		local lamp = part(model, "Lampara", Vector3.new(1.6, 0.6, 1.6), CFrame.new(at), palette.Dark)
		lamp.CanCollide = false
		local glow = part(model, "Foco", Vector3.new(1.2, 0.1, 1.2), CFrame.new(at - Vector3.new(0, 0.35, 0)), Color3.fromRGB(255, 244, 214), Enum.Material.Neon)
		glow.CanCollide = false
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Bottom, 75, 28, 1.6
		light.Color = Color3.fromRGB(255, 240, 210)
		light.Parent = lamp
		part(model, "CableLampara", Vector3.new(0.15, 6, 0.15), CFrame.new(at + Vector3.new(0, 3.3, 0)), palette.Dark).CanCollide = false
	end
	-- Letrero.
	local board = part(model, "LetreroRing", Vector3.new(10, 2.4, 0.4), CFrame.new(center.X, top + 9, center.Z + half + 1), palette.Dark)
	board.CanCollide = false
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency, label.Text = UDim2.fromScale(1, 1), 1, "RING · Pelear contra NPC"
	label.Font, label.TextScaled, label.TextColor3 = Theme.TitleFont, true, Theme.Text
	label.Parent = gui
	local fighters = Instance.new("Folder")
	fighters.Name, fighters.Parent = "Peleadores", model
	ring.model, ring.center, ring.half, ring.top, ring.fighters = model, Vector3.new(center.X, top, center.Z), half, top, fighters
	model:SetAttribute("Estado", "Libre")
	model.Parent = workspace
	return model
end

---------------------------------------------------------------- pelea
local function setState(state, ends)
	ring.model:SetAttribute("Estado", state)
	ring.model:SetAttribute("Fin", ends)
end

local function bell()
	ring.model:SetAttribute("Campana", workspace:GetServerTimeNow())
end

local function walls(on)
	for _, wall in ipairs(ring.walls) do wall.CanCollide = on end
end

local function insideRing(position)
	local offset = position - ring.center
	return math.abs(offset.X) <= ring.half + 1 and math.abs(offset.Z) <= ring.half + 1 and offset.Y > -2
end

local function place(character, cframe)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return end
	local y = ring.top + 0.2 + humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(CFrame.new(cframe.Position.X, y, cframe.Position.Z) * cframe.Rotation)
end

local function pause(on)
	for _, fighter in ipairs({ fight.player, fight.npc }) do
		local character = combat.CharacterOf(fighter)
		if character then character:SetAttribute("PeleaPausa", on or nil) end
		if on then combat.Block(fighter, false) end
	end
	fight.brain:SetActive(not on)
end

-- Daño de un golpe limpio según los stats: más Fuerza del que pega, menos con la Defensa del que recibe.
local function cleanDamage(attacker, defender, punch)
	local strength = attacker:GetAttribute("Fuerza") or 1
	local defense = defender:GetAttribute("Defensa") or 1
	return CombatConfig.PunchDamage[punch] * Config.DamageScale * (1 + strength / Config.FuerzaDivisor) / (1 + defense / Config.DefensaDivisor)
end

local function vida(fighter)
	return combat.CharacterOf(fighter):GetAttribute("Vida") or 0
end

local function finish(winner, method)
	if not fight or fight.over then return end
	fight.over = true
	fight.brain:SetActive(false)
	local player, npc = fight.player, fight.npc
	local result = winner == player and "Jugador" or winner == npc and "Rival" or "Empate"
	local model = ring.model
	model:SetAttribute("Ganador", result)
	model:SetAttribute("Metodo", method)
	model:SetAttribute("DanoJugador", math.floor(fight.damage[player] + 0.5))
	model:SetAttribute("DanoRival", math.floor(fight.damage[npc] + 0.5))
	setState("Resultado", workspace:GetServerTimeNow() + Config.ResultSeconds)
	bell()
	for _, fighter in ipairs({ player, npc }) do
		local character = combat.CharacterOf(fighter)
		if character then
			character:SetAttribute("PeleaPausa", true)
			if fighter == winner then character:SetAttribute("Celebra", true) end
		end
	end
end

-- Limpia todo: el NPC se va, se abren las paredes y vuelves a tu esquina con la vida llena.
local function cleanup()
	local current = fight
	if not current then return end
	fight = nil
	current.brain:Destroy()
	combat.RemoveFighter(current.npc)
	current.npc:Destroy()
	walls(false)
	local player = current.player
	local character = player.Character
	if character and character == current.character and character.Parent then
		for _, name in ipairs({ "CombatMode", "EnPelea", "PeleaPausa", "Vida", "VidaMax", "KO", "Celebra", "Contraataque", "VentanaContra" }) do
			character:SetAttribute(name, nil)
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.Health = humanoid.MaxHealth end
		if player.Parent == Players then
			combat.ResetFighter(player)
			place(character, ring.corners.Jugador)
		end
	end
	if player.Parent == Players then player:SetAttribute("EnPelea", nil) end
	ring.model:SetAttribute("Jugador", nil)
	ring.model:SetAttribute("Rival", nil)
	setState("Libre", nil)
	ring.prompt.Enabled = true
end

local function knockout(loser)
	if fight.ko or fight.over then return end
	fight.ko = true
	local winner = loser == fight.player and fight.npc or fight.player
	pause(true)
	local character = combat.CharacterOf(loser)
	character:SetAttribute("KO", true)
	setState("KO", nil)
	task.spawn(function()
		for count = 1, 10 do
			if not fight or fight.over then return end
			ring.model:SetAttribute("Conteo", count)
			task.wait(Config.CountSeconds)
		end
		if fight and not fight.over then finish(winner, "KO") end
	end)
end

local function onImpact(attacker, character, punch)
	if not fight or fight.over or fight.ko then return end
	local defender = attacker == fight.player and fight.npc or attacker == fight.npc and fight.player
	if not defender then return end
	local defenderCharacter = combat.CharacterOf(defender)
	local a = character:FindFirstChild("HumanoidRootPart")
	local b = defenderCharacter and defenderCharacter:FindFirstChild("HumanoidRootPart")
	if not a or not b then return end
	-- ¿Llega el golpe? Distancia y que esté mirando al rival.
	local offset = (b.Position - a.Position) * Vector3.new(1, 0, 1)
	local look = a.CFrame.LookVector * Vector3.new(1, 0, 1)
	if combat.ResolvePerfect(defender,attacker) then return end
 if offset.Magnitude > CombatConfig.Reach + Config.BodyRadius + Config.ReachTolerance then
 combat.Open(attacker,"Golpe fallado",CombatConfig.Readability.MissOpenSeconds); return end
	if offset.Magnitude > 0.1 and look.Magnitude > 0.01 and offset.Unit:Dot(look.Unit) < Config.FacingDot then
 combat.Open(attacker,"Golpe fallado",CombatConfig.Readability.MissOpenSeconds); return end
	local now = workspace:GetServerTimeNow()
	local damage = cleanDamage(attacker, defender, punch)
	-- El contragolpe (esquive a tiempo → golpe más fuerte) lo decide CombatService (Config/Combat → Counter).
	local result, dealt = combat.ReceiveHit(defender, punch, damage, attacker)
	if result == "Esquivado" then combat.Open(attacker,"Golpe fallado",CombatConfig.Readability.MissOpenSeconds); return end
 if not result then return end
	if dealt and dealt > 0 then
		fight.damage[attacker] += dealt
		local left = math.max(0, vida(defender) - dealt)
		defenderCharacter:SetAttribute("Vida", math.floor(left * 10 + 0.5) / 10)
		if left <= 0 then knockout(defender) end
	end
end

local function makeNpc(level)
	local definition = Config.NPCs[level] or Config.NPCs[1]
	local data = table.clone(definition.Stats)
	data.Appearance = definition.Appearance
	local npc = Rig.Create(data)
	npc.Name = "Rival"
	for stat, value in pairs(definition.Stats) do npc:SetAttribute(stat, value) end
	npc:SetAttribute("Nombre", definition.Name)
	npc:SetAttribute("NPC", true)
	npc:SetAttribute("ModoPelea", true)
	npc.Humanoid.AutoRotate = false
	npc.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	CollectionService:AddTag(npc, "BoxerNPC")
	return npc, definition
end

function Fight.Begin(player)
	if fight then
		ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", Config.Messages.Busy)
		return false
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:GetAttribute("Boxeador") then return false end
	if player:GetAttribute("EstadoDatos") ~= "Listo" or not player:GetAttribute("AparienciaElegida") then
		ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", Config.Messages.NotReady)
		return false
	end
	if player:GetAttribute("TrainingStation") then
		ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", Config.Messages.Training)
		return false
	end
	ring.prompt.Enabled = false
	local npc, definition = makeNpc(Config.Level)
	fight = { player = player, character = character, npc = npc, round = 0, damage = { [player] = 0, [npc] = 0 } }
	npc.Parent = ring.fighters
	npc.HumanoidRootPart:SetNetworkOwner(nil)
	fight.brain = Brain.new(npc, player, combat, definition.AI, ring)
	combat.AddFighter(npc)
	combat.ResetFighter(player)
 combat.SetOpponent(player,npc)
 combat.SetOpponent(npc,player)
	for _, fighter in ipairs({ player, npc }) do
		local c = combat.CharacterOf(fighter)
		c:SetAttribute("CombatMode", "NPC")
		c:SetAttribute("EnPelea", true)
		c:SetAttribute("Vida", Config.MaxHealth)
		c:SetAttribute("VidaMax", Config.MaxHealth)
	end
	player:SetAttribute("EnPelea", true)
	-- Nadie más puede quedarse dentro del ring durante la pelea.
	for _, other in ipairs(Players:GetPlayers()) do
		local root = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		if root and insideRing(root.Position) then other.Character:PivotTo(ring.outside) end
	end
	walls(true)
	ring.model:SetAttribute("Jugador", player.UserId)
	ring.model:SetAttribute("Rival", definition.Name)
	ring.model:SetAttribute("Rounds", Config.Rounds)
	ring.model:SetAttribute("Conteo", nil)
	ring.model:SetAttribute("Ganador", nil)
	local current = fight
	task.spawn(function()
		local function alive()
			return fight == current and not current.over
		end
		-- Espera hasta el fin de la fase (atributo Fin del ring; FinRound en pruebas lo adelanta).
		local function waitPhase()
			while alive() and not current.ko and workspace:GetServerTimeNow() < (ring.model:GetAttribute("Fin") or 0) do task.wait(0.1) end
		end
		for round = 1, Config.Rounds do
			if not alive() or current.ko then break end
			current.round = round
			ring.model:SetAttribute("Round", round)
			-- Cada uno a su esquina; presentación o descanso.
			pause(true)
			place(current.character, ring.corners.Jugador)
			place(npc, ring.corners.Rival)
			local now = workspace:GetServerTimeNow()
			local waitTime = round == 1 and Config.IntroSeconds or Config.RestSeconds
			setState(round == 1 and "Presentacion" or "Descanso", now + waitTime)
			waitPhase()
			if not alive() or current.ko then break end
			bell()
			pause(false)
			now = workspace:GetServerTimeNow()
			setState("Round", now + Config.RoundSeconds)
			waitPhase()
			if not alive() or current.ko then break end
			bell()
		end
		-- Decisión: quien hizo más daño.
		while alive() and current.ko do task.wait(0.1) end -- el conteo de KO termina la pelea
		if alive() then
			local a, b = current.damage[player], current.damage[npc]
			finish(a > b and player or b > a and npc or nil, "Decisión")
		end
		if fight == current then
			task.wait(Config.ResultSeconds)
			if fight == current then cleanup() end
		end
	end)
	return true
end

function Fight.Stop()
	cleanup()
end

-- Solo pruebas (StudioDebug): estado actual y atajos.
function Fight.Debug(action, value)
	if action == "Estado" then
		if not fight then return "sin pelea" end
		return string.format("estado=%s round=%s vidaJ=%.1f vidaR=%.1f danoJ=%.1f danoR=%.1f", tostring(ring.model:GetAttribute("Estado")),
			tostring(fight.round), vida(fight.player), vida(fight.npc), fight.damage[fight.player], fight.damage[fight.npc])
	elseif action == "VidaRival" and fight then
		fight.npc:SetAttribute("Vida", value)
		return true
	elseif action == "VidaJugador" and fight then
		combat.CharacterOf(fight.player):SetAttribute("Vida", value)
		return true
	elseif action == "FinRound" and fight then
		ring.model:SetAttribute("Fin", workspace:GetServerTimeNow())
		return true
	elseif action == "IA" and fight then
		fight.brain.disabled = value == false
		return true
	elseif action == "RivalBloquea" and fight then
		return combat.Block(fight.npc, value == true)
	elseif action == "RivalEsquiva" and fight then
		fight.brain:dodge(value or 1)
		return true
	elseif action == "RivalSinAire" and fight then
		return combat.SetEnergy(fight.npc, 0)
	elseif action == "RivalFinta" and fight then
		return combat.Feint(fight.npc)
	elseif action == "RivalPesado" and fight then
		return combat.Punch(fight.npc, "Heavy")
	elseif action == "RivalGolpe" and fight then
		return combat.Punch(fight.npc)
	elseif action == "Rival" then
		return fight and fight.npc
	end
	return false
end

function Fight.Start(combatService)
	combat = combatService
	Fight.BuildRing()
	ring.prompt.Triggered:Connect(function(player) Fight.Begin(player) end)
	combat.OnImpact(onImpact)
	-- Vigilancia: si el jugador se va, muere o cambia de personaje, la pelea se cancela.
	RunService.Heartbeat:Connect(function()
		local current = fight
		if not current then return end
		local player = current.player
		local humanoid = current.character and current.character:FindFirstChildOfClass("Humanoid")
		if player.Parent ~= Players or player.Character ~= current.character or not humanoid or humanoid.Health <= 0 then
			cleanup()
			return
		end
		current.brain:Step()
	end)
end

return Fight
