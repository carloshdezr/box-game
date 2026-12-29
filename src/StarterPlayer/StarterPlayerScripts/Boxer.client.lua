-- Controles de boxeo: solo en la zona de box (modo pelea) clic izquierdo = combo, clic derecho = golpe
-- pesado, F mantenida = guardia (F durante la preparación de un golpe = finta) y Espacio = esquivar, sin salto. En el resto del gym se camina
-- y se salta como en Roblox normal. El servidor aprueba cada acción; aquí solo se pide y se muestra.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local Animations = require(ReplicatedStorage:WaitForChild("BoxerAnimations"))
local Shared = require(ReplicatedStorage:WaitForChild("BoxerCombat"))
local FX = require(ReplicatedStorage:WaitForChild("BoxerFX")) -- sensación UBG (Config/Feel.lua)
local Feel = require(ReplicatedStorage.Config:WaitForChild("Feel"))
local AnimeFX = require(ReplicatedStorage:WaitForChild("AnimeFX")) -- estilo anime (Config/Feel.lua → Anime)
local Theme = require(ReplicatedStorage.Config.Theme)
local Combat = require(ReplicatedStorage.Config.Combat)
local Boxer = require(ReplicatedStorage.Config.Boxer)
local BoxingMotion = require(ReplicatedStorage.Config.BoxingMotion)
local Gym = require(ReplicatedStorage.Config:WaitForChild("Gym"))
local Training = require(ReplicatedStorage.Config:WaitForChild("Training"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Cosmetics = require(ReplicatedStorage.Config:WaitForChild("Cosmetics"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Punch = Remotes:WaitForChild("BoxerPunch")
local Action = Remotes:WaitForChild("BoxerAction")
local controllers = {}
local function modeProfile(character)
 return Combat.Modes[character:GetAttribute("CombatMode")] or Combat.Modes.PvP
end
local function showCues(character)
 return character:GetAttribute("EnPelea") and modeProfile(character).ShowReadabilityCues
end

---------------------------------------------------------------- sonidos
local sounds = {}
local soundBank=Instance.new("Folder") soundBank.Name="BancoGolpes" soundBank.Parent=game:GetService("SoundService")
local function template(name, id, volume)
	local sound = Instance.new("Sound")
	sound.Name, sound.SoundId, sound.Volume = name, id, volume
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 8, 80
	sound.Parent = soundBank
	sounds[name] = sound
end
template("Hit", Combat.Sounds.Hit, Combat.Sounds.HitVolume)
template("Heavy", Combat.Sounds.Heavy, Combat.Sounds.HeavyVolume)
for _, name in ipairs({ "ImpactoLigero", "ImpactoPesado", "ImpactoContra", "ImpactoBloqueado", "GolpeGrave", "GolpeConectado" }) do
	template(name, Combat.Sounds[name][1], Combat.Sounds[name][2])
end
-- Golpe limpio: impactos con más graves y sin agudos (el bloqueado queda como está).
for _, name in ipairs({ "ImpactoLigero", "ImpactoPesado", "ImpactoContra", "GolpeConectado" }) do
	local eq = Instance.new("EqualizerSoundEffect")
	eq.LowGain, eq.MidGain, eq.HighGain = Combat.Impact.CleanEQ.LowGain, Combat.Impact.CleanEQ.MidGain, Combat.Impact.CleanEQ.HighGain
	eq.Parent = sounds[name]
end
template("Whoosh", Combat.Sounds.Whoosh, Combat.Sounds.WhooshVolume)
task.spawn(function()
	local list = {}
	for _, sound in pairs(sounds) do table.insert(list, sound) end
	pcall(function() ContentProvider:PreloadAsync(list) end)
	for name, sound in pairs(sounds) do
		if ContentProvider:GetAssetFetchStatus(sound.SoundId)==Enum.AssetFetchStatus.Failure and name ~= "Whoosh" and name ~= "GolpeGrave" then sound.SoundId = Combat.Sounds.Fallback end
	end
end)

local function playAt(name, position, pitch, volume)
	local base = sounds[name]
	if not base then return end
	local holder = Instance.new("Attachment")
	holder.WorldPosition, holder.Parent = position, workspace.Terrain
	local sound = base:Clone()
	sound.Volume = math.min(1, base.Volume * (volume or 1)) -- nunca arriba de 1
	sound.PlaybackSpeed = (pitch or 1) * (1 + (math.random()*2-1)*Combat.AudioSync.PitchVariation)
	sound.Parent = holder
	if RunService:IsStudio() then sound:SetAttribute("OrdenAudioEn",workspace:GetServerTimeNow()) end
	sound:Play()
	Debris:AddItem(holder, 2)
end

---------------------------------------------------------------- efectos de impacto
local shake = { strength = 0, ends = 0, seconds = 0.15 }
-- Temblor de cámara: más suave en celular (Config/Combat.lua → Impact.ShakeMobile).
local function addShake(strength, seconds)
	strength *= (Input.PreferredInput == Enum.PreferredInput.Touch) and Combat.Impact.ShakeMobile or 1
	if os.clock() < shake.ends and strength < shake.strength then return end
	shake.strength, shake.seconds = strength, seconds or Combat.Impact.Shake.Seconds
	shake.ends = os.clock() + shake.seconds
end
RunService:BindToRenderStep("BoxerShake", Enum.RenderPriority.Camera.Value + 1, function()
	local now = os.clock()
	if now >= shake.ends then return end
	local left = (shake.ends - now) / shake.seconds
	local amount = math.rad(shake.strength * left)
	local camera = workspace.CurrentCamera
	camera.CFrame = camera.CFrame * CFrame.Angles((math.random() - 0.5) * 2 * amount, (math.random() - 0.5) * 2 * amount, 0)
end)

-- Sonidos del impacto según el tipo (provisionales hasta que Carlos elija los definitivos).
local function impactSound(class, point)
	if class == "Pesado" or class == "Contra" then
		local reaction = game:GetService("SoundService"):FindFirstChild("ReaccionPublico")
		if reaction then reaction:Fire(point) end
	end
	local Impact = Combat.Impact
	local variation = 1 + (math.random() * 2 - 1) * Impact.PitchVariation -- la misma para todas las capas
	for _, name in ipairs(Impact.Sounds[class] or { "Hit" }) do
		local layer = name == "GolpeGrave" and Impact.LowLayer[class]
		if layer then
			playAt(name, point, layer.Pitch * variation, layer.Volume)
		else
			playAt(name, point, (Impact.Pitch[class] or 1) * variation, name == "GolpeConectado" and Impact.Volume[class] or nil)
		end
	end
end
-- Anillo que se expande (contragolpe).
-- (2026-12-14: el destello de neón y las chispas con brillo se quitaron; los efectos de impacto son AnimeFX.)
local function impact(controller, name, now)
	local character = controller.character
	local feel = Combat.Feel[name]
	local root = character:FindFirstChild("HumanoidRootPart")
	local target, point = Shared.FindTarget(character)
	if not target or not root or not feel then return end
	-- Saco doble: si está fuera (regresando), el golpe no conecta.
	local away = target:GetAttribute("VueltaEn")
	local serverNow = workspace:GetServerTimeNow()
	if away and away > serverNow and serverNow - (target:GetAttribute("GolpeInicio") or 0) > 0.15 then return end
	-- Mismos efectos que contra un peleador (Config/Combat.lua → Impact).
	local Impact = Combat.Impact
	local class = Shared.ImpactClass(name, "Limpio", false)
	impactSound(class, point)
	AnimeFX.Hit(point, class, character, target, true) -- saco: sin polvo ni grietas
	if controller.isLocal then
		addShake(Shared.ShakeFor(Combat.PunchDamage[name]) * Impact.ShakeAttacker)
		controller.anim.hitstop(Impact.Hitstop[class], now)
		if class ~= "Ligero" and class ~= "Bloqueado" then FX.Screen("GolpeFuerte") end
	end
end

-- Golpe recibido (bloqueado, guardia rota, limpio o esquivado). Lo decide el servidor.
local function popup(character, text, color, seconds)
	local head = character:FindFirstChild("Head")
	if not head then return end
	local board = Instance.new("BillboardGui")
	board.Size, board.StudsOffset, board.AlwaysOnTop = UDim2.fromOffset(220, 44), Vector3.new(0, 2.6, 0), true
	board.Adornee, board.Parent = head, head
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextScaled, label.Text = Kit.TitleFont, true, text
	label.TextColor3, label.Parent = color, board
	Kit.TextStroke(label, Kit.Colors.Ink, 3)
	Kit.Pop(label, 0.4)
	TweenService:Create(board, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ StudsOffset = Vector3.new(0, 3.6, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(seconds * 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, seconds * 0.65),
		{ TextTransparency = 1 }):Play()
	Debris:AddItem(board, seconds)
end
-- Señales replicadas del servidor: el cliente no decide ventanas ni premios.
local function combatSignals(controller, now)
 local c=controller.character
 local timing=Combat.Readability
 local profile=modeProfile(c)
 local cues=showCues(c)
 local inFight=c:GetAttribute("EnPelea") and not c:GetAttribute("PeleaPausa")
 local opened=inFight and now<(c:GetAttribute("AbiertoHasta") or 0)
 local warning=inFight and now<(c:GetAttribute("AvisoHasta") or 0)
 local heavy=c:GetAttribute("Golpe")==Combat.Heavy.Name
 if not controller.readLabel then
  local head=c:FindFirstChild("Head")
  if not head then return end
  local gui=Instance.new("BillboardGui")
  gui.Name="LecturaCombate"; gui.Adornee=head; gui.Size=UDim2.fromOffset(130,18) -- chico y discreto (2026-12-10)
  gui.StudsOffset=Vector3.new(0,1.8,0); gui.AlwaysOnTop=true; gui.Parent=head
  local label=Instance.new("TextLabel")
  label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Font=Kit.TitleFont
  label.TextScaled=true; label.TextTransparency=.1; label.Parent=gui
  Kit.TextStroke(label,Kit.Colors.Ink,1.5)
  controller.readLabel=label
  local glow=Instance.new("Highlight")
  -- Sin Parent hasta que se encienda: un Highlight apagado sobre el mismo modelo tapa el contorno anime
  -- (CelShade.client.lua; Roblox dibuja uno solo por modelo, el más reciente, aunque esté apagado).
  glow.Name="SenalApertura"; glow.Adornee=c; glow.FillTransparency=.88; glow.OutlineTransparency=.35
  controller.openGlow=glow
  local glove=Instance.new("Highlight")
  glove.Name="AvisoGuante"; glove.FillTransparency=.1; glove.OutlineTransparency=0; glove.Parent=c
  controller.warningGlow=glove
 end
 local label=controller.readLabel
 -- Sin letrero de guardia (se nota por la pose). Solo «descubierto» y el aviso de golpe del NPC.
 label.Visible=cues and inFight and (opened or (warning and c:GetAttribute("NPC"))) and true or false
 label.Text=opened and "DESCUBIERTO" or heavy and "¡PESADO!" or "GOLPE"
 label.TextColor3=opened and timing.OpenColor or heavy and timing.HeavyColor or timing.LightColor
 controller.openGlow.Enabled=cues and opened or false
 controller.openGlow.Parent=controller.openGlow.Enabled and c or nil
 controller.openGlow.FillColor=timing.OpenColor; controller.openGlow.OutlineColor=timing.OpenColor
 local glove=c:FindFirstChild("BoxingGloves")
 local punchName=c:GetAttribute("Golpe")
 local side=(punchName=="Jab" or punchName=="Gancho" or punchName=="ContraIzq") and "Left" or "Right"
 controller.warningGlow.Adornee=glove and glove:FindFirstChild(side.."Glove") or c:FindFirstChild(side.."Hand")
 controller.warningGlow.Enabled=cues and warning or false
 controller.warningGlow.FillColor=heavy and timing.HeavyColor or timing.LightColor
 controller.warningGlow.OutlineColor=controller.warningGlow.FillColor
 local start=c:GetAttribute("GolpeInicio")
 if cues and warning and start~=controller.lastWarning then
  controller.lastWarning=start
  -- El aviso visual no dispara el whoosh: se programa durante el recorrido del brazo.
 end
 local openedAt=c:GetAttribute("AbiertoInicio")
 -- Descubierto ya no cancela el golpe en curso (2026-12-10): solo recibe más daño.
 if opened and openedAt~=controller.lastOpen then controller.lastOpen=openedAt end
 local perfect=c:GetAttribute("EsquivePerfectoInicio")
 if perfect and perfect~=controller.lastPerfect then
  controller.lastPerfect=perfect
  if now-perfect<timing.PerfectFlashSeconds then
   if cues then popup(c,"¡ESQUIVE PERFECTO!",timing.PerfectColor,timing.PerfectOpenSeconds) end
   local flash=Instance.new("Highlight")
   flash.Name="DestelloPerfecto"; flash.Adornee=c; flash.FillColor=timing.PerfectColor
   flash.OutlineColor=timing.PerfectColor; flash.FillTransparency=profile.PerfectFillTransparency; flash.OutlineTransparency=profile.PerfectOutlineTransparency; flash.Parent=c
   TweenService:Create(flash,TweenInfo.new(profile.PerfectFlashSeconds),{FillTransparency=1,OutlineTransparency=1}):Play()
   Debris:AddItem(flash,profile.PerfectFlashSeconds)
  end
 end
 -- Mi esquive evitó un golpe que sí me iba a pegar: cámara lenta breve y gris solo en mi pantalla
 -- (Config/Feel.lua → Evade y Screen.Evade). Esquivar al aire no hace nada especial.
 local evaded=c:GetAttribute("EsquiveEvitoInicio")
 if evaded and evaded~=controller.lastEvade then
  controller.lastEvade=evaded
  if controller.isLocal and now-evaded<Feel.Evade.SlowSeconds then
   FX.Screen("Evade")
   for _,other in pairs(controllers) do other.anim.slow(now,Feel.Evade.SlowSeconds,Feel.Evade.SlowSpeed) end
  end
 end
end

-- Quién pegó: el otro peleador más cercano al punto de impacto (para teñir la onda con el color de su guante).
local function attackerOf(character, point)
	local best, bestDistance = nil, 7
	for _, part in ipairs(workspace:GetPartBoundsInRadius(point, 7)) do
		local model = part.Name == "HumanoidRootPart" and part.Parent
		if model and model ~= character and model:FindFirstChildOfClass("Humanoid") then
			local distance = (part.Position - point).Magnitude
			if distance < bestDistance then best, bestDistance = model, distance end
		end
	end
	return best
end

---------------------------------------------------------------- sincronía de efectos (2026-12-14)
-- El efecto de un golpe nace en el cliente, en el guante, en el cuadro exacto del contacto de la animación
-- (controller.impactAt), con la misma revisión de alcance y orientación que hace el servidor. Antes salía cuando
-- llegaba el aviso del servidor, en el cuerpo del que recibe: llegaba tarde y a veces atrás del guante.
-- El aviso del servidor (received / ImpactoInicio) ya solo pone reacción y vida; si el cliente no predijo el golpe,
-- el efecto sale en el guante del que pegó.
local FightConfig = require(ReplicatedStorage.Config:WaitForChild("Fight"))
local predicted = setmetatable({}, { __mode = "k" }) -- [personaje que recibe] = { at = os.clock(), point }
local contactQueue = {}

local function predictTarget(character, punch, now)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not character:GetAttribute("EnPelea") or character:GetAttribute("PeleaPausa") then return nil end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local best, bestDistance
	for _, c in pairs(controllers) do
		local other = c.character
		local r = other ~= character and other.Parent and other:FindFirstChild("HumanoidRootPart")
		if r and other:GetAttribute("EnPelea") and not other:GetAttribute("KO") then
			local offset = (r.Position - root.Position) * Vector3.new(1, 0, 1)
			local facing = offset.Magnitude < 0.1 or look.Magnitude < 0.01 or offset.Unit:Dot(look.Unit) >= Shared.FacingFor(punch, FightConfig.FacingDot)
			local dodged = now - (other:GetAttribute("EsquiveInicio") or -10) <= Combat.DodgeWindowSeconds
			if facing and not dodged and offset.Magnitude <= Shared.ReachFor(punch) + 0.3 and (not bestDistance or offset.Magnitude < bestDistance) then
				best, bestDistance = other, offset.Magnitude
			end
		end
	end
	return best
end

local function queueContact(controller, punch, now)
	local character = controller.character
	local target = predictTarget(character, punch, now)
	if not target then return end
	local counter = now < (character:GetAttribute("VentanaContra") or 0)
	local class = Shared.ImpactClass(punch, target:GetAttribute("Bloqueando") and "Bloqueado" or "Limpio", counter)
	table.insert(contactQueue, { controller = controller, punch = punch, target = target, class = class, now = now })
end

-- Después de la simulación: la pose del brazo ya es la del cuadro del contacto.
RunService.RenderStepped:Connect(function()
	if #contactQueue == 0 then return end
	local queue = contactQueue
	contactQueue = {}
	for _, q in ipairs(queue) do
		local controller, target, class = q.controller, q.target, q.class
		local character = controller.character
		local head = target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
		local point = head and AnimeFX.GlovePoint(character, q.punch, head.Position)
		if point and character.Parent then
			predicted[target] = { at = os.clock(), point = point }
			AnimeFX.Remember(target, point)
			impactSound(class, point)
			AnimeFX.Hit(point, class, character, target)
			if controller.isLocal then
				controller.predictedAt = os.clock()
				controller.anim.hitstop(Combat.Impact.Hitstop[class] or 0, workspace:GetServerTimeNow())
				addShake(Shared.ShakeFor(Combat.PunchDamage[q.punch]) * Combat.Impact.ShakeAttacker)
				if class == "Pesado" or class == "Contra" then FX.Screen("GolpeFuerte") end
				AnimeFX.Screen(point, class, character)
			end
		end
	end
end)

local function received(controller, punch, kind)
	local character = controller.character
	local root = character:FindFirstChild("HumanoidRootPart")
	local feel = Combat.Feel[punch] or Combat.Feel.Jab
	if not root then return end
	local Impact = Combat.Impact
	-- Dirección del golpe (del que pega al que recibe): el impacto se dibuja del lado del que pega.
	local direction = character:GetAttribute("GolpeRecibidoDir")
	direction = typeof(direction) == "Vector3" and direction.Magnitude > 0.01 and direction or -root.CFrame.LookVector
	local point = root.Position - direction * 1.3 + Vector3.new(0, 0.9, 0)
	local class = character:GetAttribute("GolpeRecibidoClase") or (kind == "Bloqueado" and "Bloqueado" or "Ligero")
	-- Sincronía: si este cliente ya dibujó el golpe en el cuadro del contacto, no se repite; si no, sale en el
	-- guante del que pegó (no en el cuerpo del que recibe).
	local pred = predicted[character]
	local shown = pred ~= nil and os.clock() - pred.at < 0.6
	predicted[character] = nil
	if shown then
		point = pred.point
	else
		local attacker = attackerOf(character, point)
		local glovePoint = attacker and AnimeFX.GlovePoint(attacker, attacker:GetAttribute("Golpe") or punch, root.Position + Vector3.new(0, 0.9, 0))
		if glovePoint then point = glovePoint end
		AnimeFX.Remember(character, point)
	end
	local felt = Shared.ShakeFor(character:GetAttribute("GolpeRecibidoDano") or (Combat.PunchDamage[punch] or 5))
	if kind == "Esquivado" then
		return
	end
	if kind == "Roto" then
		impactSound("Bloqueado", point)
		AnimeFX.Hit(point, "Pesado", attackerOf(character, point), character)
		if showCues(character) or controller.isLocal then popup(character, "¡GUARDIA ROTA!", Combat.Feel.BreakColor, 1.5) end
		if controller.isLocal then addShake(Combat.Feel.BreakShake, Impact.Shake.Seconds * 2) end
	else
		if not shown then
			impactSound(class, point)
			AnimeFX.Hit(point, class, attackerOf(character, point), character)
		end
		if controller.isLocal and kind == "Limpio" then AnimeFX.Screen(point, class, attackerOf(character, point)) end
		if kind == "Limpio" then
			-- Reacción del cuerpo: grande si fue el contragolpe tras un esquive, ligera si fue normal.
			controller.anim.react(character:GetAttribute("GolpeRecibidoFuerte") and "GolpeFuerte" or "GolpeLigero", Impact.Hitstop[class])
			if controller.isLocal and (class == "Pesado" or class == "Contra") then FX.Screen("RecibidoFuerte") end
		end
		if controller.fx then controller.fx.react(class, workspace:GetServerTimeNow()) end
		if controller.isLocal then addShake(felt) end
	end
	-- Retroceso del propio jugador (el del NPC lo hace el servidor).
	if controller.isLocal and not character:GetAttribute("KO") then
		Shared.Shove(root, direction, (Impact.Push[class] or 0) * (character:GetAttribute("GolpeRecibidoEmpuje") or 1), Impact.PushSeconds)
	end
end

---------------------------------------------------------------- personajes visibles
local function track(other)
	local function added(character)
		local function disableDefault(item)
			if item.Name == "Animate" and item:IsA("LocalScript") then item.Disabled = true end
		end
		for _, item in ipairs(character:GetChildren()) do disableDefault(item) end
		local addedConnection = character.ChildAdded:Connect(disableDefault)
		character.Destroying:Once(function() addedConnection:Disconnect() end)
		task.spawn(function()
			local humanoid = character:WaitForChild("Humanoid", 10)
			if not humanoid or not character.Parent or other.Character ~= character then return end
			-- Las partes pueden llegar después de CharacterAdded en un cliente remoto.
			for _, name in ipairs({ "LeftHand", "RightHand", "LeftFoot", "RightFoot", "Head", "HumanoidRootPart" }) do
				if not character:WaitForChild(name, 10) then return end
			end
			local anim = Animations.Bind(character)
			if other.Character ~= character then anim.destroy() return end
			controllers[other] = { character = character, humanoid = humanoid, anim = anim, isLocal = other == player, fx = FX.Body(character) }
			if other == player then
				-- El salto lo controla el servidor según la zona (JumpHeight 0 en la zona de box).
				workspace.CurrentCamera.CameraSubject = humanoid
			end
		end)
	end
	other.CharacterAdded:Connect(added)
	other.CharacterRemoving:Connect(function()
		if controllers[other] then controllers[other].anim.destroy() end
		controllers[other] = nil
	end)
	if other.Character then added(other.Character) end
end
Players.PlayerAdded:Connect(track)
Players.PlayerRemoving:Connect(function(other) controllers[other] = nil end)
for _, other in ipairs(Players:GetPlayers()) do track(other) end

-- NPC del ring (Fase 4): se anima igual que cualquier boxeador, con los atributos que pone el servidor.
local function trackNpc(model)
	if controllers[model] then return end
	task.spawn(function()
		local humanoid = model:WaitForChild("Humanoid", 10)
		if not humanoid then return end
		for _, name in ipairs({ "LeftHand", "RightHand", "LeftFoot", "RightFoot", "Head", "HumanoidRootPart" }) do
			if not model:WaitForChild(name, 10) then return end
		end
		if not model.Parent then return end
		controllers[model] = { character = model, humanoid = humanoid, anim = Animations.Bind(model), isLocal = false, fx = FX.Body(model) }
	end)
	model.AncestryChanged:Connect(function(_, parent)
		if parent then return end
		local controller = controllers[model]
		if controller then controller.anim.destroy() end
		controllers[model] = nil
	end)
end
CollectionService:GetInstanceAddedSignal("BoxerNPC"):Connect(trackNpc)
for _, model in ipairs(CollectionService:GetTagged("BoxerNPC")) do trackNpc(model) end

---------------------------------------------------------------- entrada
local pending = { awaiting = false, awaitingSince = 0, queued = false, next = 0, lastStart = nil }
local blockHeld, nextDodge, localDodge = false, 0, 0

local function minigameOpen()
	local training = player.PlayerGui:FindFirstChild("TrainingHUD")
	local panel = training and training:FindFirstChild("Round")
	return panel ~= nil and panel.Visible
end
-- Modo pelea: solo dentro de la zona de box (lo decide el servidor con el atributo Zona).
local function inBox()
	-- 2026-12-28: en la zona de espectadores no hay modo pelea (Espacio salta y te levanta del asiento).
	return player:GetAttribute("Zona") == Gym.CombatZone and not player:GetAttribute("Espectador")
end
local function canAct()
	local character = player.Character
	return inBox() and player:GetAttribute("AparienciaElegida") and character and character:GetAttribute("Boxeador")
		and not minigameOpen() -- sin aire o con la guardia rota sí puedes actuar (2026-12-10; lo valida el servidor)
		and not player:GetAttribute("Aparato")
end

local function canPunch()
 local c=player.Character
 return canAct() and c and workspace:GetServerTimeNow()>=(c:GetAttribute("GolpeAturdeHasta") or 0)
end

local function sendPunch()
	pending.awaiting, pending.awaitingSince, pending.queued = true, workspace:GetServerTimeNow(), false
	Punch:FireServer("Primary")
end
-- Golpe pesado (clic derecho): solo si no hay otro golpe en curso ni en espera, y respetando su espera.
local nextHeavy = 0
local function requestHeavy()
	if not canPunch() or blockHeld or pending.awaiting then return end
	local now = workspace:GetServerTimeNow()
	if now < pending.next - Combat.ServerToleranceSeconds or now < nextHeavy then return end
	pending.awaiting, pending.awaitingSince, pending.queued = true, now, false
	Punch:FireServer("Heavy")
end
-- Carga del pesado: mantener clic derecho (o el botón PESADO) y soltar para pegar.
local charging = false
local function startHeavyCharge()
	if charging or not canPunch() or blockHeld or pending.awaiting then return end
	local now = workspace:GetServerTimeNow()
	if now < pending.next - Combat.ServerToleranceSeconds or now < nextHeavy then return end
	charging = true
	Action:FireServer("HeavyCharge", true)
end
local function releaseHeavyCharge()
	if not charging then return end
	charging = false
	requestHeavy()
	if not pending.awaiting then Action:FireServer("HeavyCharge", false) end
end
local function requestPunch()
	if not canPunch() or blockHeld or charging then return end
	local now = workspace:GetServerTimeNow()
	local character = player.Character
	local duration = character:GetAttribute("GolpeDuracion") or 0.4
	if pending.awaiting then pending.queued = true return end
	if now >= pending.next - Combat.ServerToleranceSeconds then
		sendPunch()
	elseif pending.next - now <= duration * Combat.InputBufferFraction then
		pending.queued = true
	end
end

-- blockInput = el jugador mantiene el botón; blockHeld = lo que se pidió al servidor.
-- Si la guardia está rota o estás agotado, se espera y se cubre en cuanto se pueda.
local blockInput = false
local function syncBlock()
	-- Con la guardia rota sí puedes cubrirte (2026-12-10), pero con la barra en 0 no protege.
	local held = blockInput and canAct()
	if held == blockHeld then return end
	blockHeld = held
	Action:FireServer("Block", held)
end
-- ¿Mi golpe todavía se está preparando? (entonces F = finta)
local function inWindup()
	local character = player.Character
	local punch = character and character:GetAttribute("Golpe")
	local start, duration = character and character:GetAttribute("GolpeInicio"), character and character:GetAttribute("GolpeDuracion")
	if not punch or not start or not duration or not Boxer.ImpactFraction[punch] then return false end
	if character:GetAttribute("FintaInicio") and character:GetAttribute("FintaInicio") >= start then return false end
	local now = workspace:GetServerTimeNow()
	if (character:GetAttribute("GolpeInterrumpidoInicio") or 0)>=start then return false end
	local fraction = Combat.Feint.LatestFractionByPunch[punch] or Combat.Feint.LatestFraction
	return now >= start - 0.05 and now <= start + duration * Boxer.ImpactFraction[punch] * fraction
end
local function setBlock(held)
	-- F durante la preparación de un golpe: finta (se cancela y quedas en guardia).
	-- También si el golpe está pedido y el servidor aún no lo confirma (llega justo después del golpe).
	if held and not blockInput and (inWindup() or (pending.awaiting and workspace:GetServerTimeNow() - pending.awaitingSince < 0.25)) then
		Action:FireServer("Feint")
	end
	blockInput = held
	syncBlock()
end

-- Módulo de control de Roblox, si está en PlayerScripts (en este lugar a veces no está;
-- entonces se usa MoveDirection). Nunca espera: el esquive debe salir al instante.
local function getControls()
	local scripts = player:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if not module then return nil end
	local ok, controls = pcall(function() return require(module):GetControls() end)
	return ok and controls or nil
end

-- ¿Estoy en el carril de una cuerda de esquive? Devuelve la cuerda y mi posición relativa.
local function slipLane(position)
	local gym = workspace:FindFirstChild("GymFromRepo")
	if not gym then return nil end
	for _, model in ipairs(gym:GetChildren()) do
		if model:GetAttribute("StationType") == "CuerdaEsquive" then
			local rope = model:FindFirstChild("CuerdaCabeza")
			if rope then
				local relative = rope.CFrame:PointToObjectSpace(position)
				local half = rope.Size.Z / 2
				if math.abs(relative.Z) <= half and math.abs(relative.X) <= Training.BoxDrills.SlipRope.LaneWidth then
					return { rope = rope, lateral = relative.X, along = relative.Z, half = half }
				end
			end
		end
	end
	return nil
end
local function requestDodge()
	if not canAct() or charging then return end -- cargando el pesado no se puede esquivar
	local now = workspace:GetServerTimeNow()
	if now < nextDodge or (player:GetAttribute("Energia") or 0) < Combat.DodgeCost then return end
	local character = player.Character
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local attachment = root and root:FindFirstChild("RootAttachment")
	if not root or not humanoid or not attachment then return end
	nextDodge = now + Combat.DodgeCooldownSeconds
	-- Dirección relativa a la cámara (teclado WASD o joystick en celular):
	-- A = izquierda, D = derecha, W = agachada adelante, S o quieto = atrás.
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.01 and look.Unit or root.CFrame.LookVector
	local right = look:Cross(Vector3.yAxis)
	-- El control (teclas/joystick) responde al instante; MoveDirection llega un cuadro tarde.
	local forward, side = 0, 0
	local controls = getControls()
	local vector = controls and controls:GetMoveVector()
	local keyForward = (Input:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (Input:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
	local keySide = (Input:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (Input:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
	if vector and vector.Magnitude >= 0.1 then
		forward, side = -vector.Z, vector.X
	elseif keyForward ~= 0 or keySide ~= 0 then
		forward, side = keyForward, keySide
	else
		local move = humanoid.MoveDirection * Vector3.new(1, 0, 1)
		forward, side = move:Dot(look), move:Dot(right)
	end
	local name, direction = "EsquiveAtras", -look
	if math.abs(forward) >= 0.1 or math.abs(side) >= 0.1 then
		if math.abs(side) > math.abs(forward) then
			name, direction = side < 0 and "EsquiveIzq" or "EsquiveDer", side < 0 and -right or right
		elseif forward > 0 then
			name, direction = "EsquiveAbajo", look
		end
	end
	-- Cuerda de esquive: dentro de su carril, el esquive siempre cruza por debajo al otro lado
	-- y avanza un poco a lo largo de la cuerda (sin depender de la cámara ni de A/D).
	local lane = slipLane(root.Position)
	if lane then
		local across = lane.rope.CFrame.RightVector * (lane.lateral > 0 and -1 or 1)
		local alongDir = lane.rope.CFrame.LookVector * Vector3.new(1, 0, 1)
		if alongDir:Dot(root.CFrame.LookVector) < 0 then alongDir = -alongDir end
		-- Hacia el centro de la cuerda si ya estás en la punta.
		if math.abs(lane.along) > lane.half - 1.5 then
			alongDir = lane.rope.CFrame.LookVector * Vector3.new(1, 0, 1) * (lane.along > 0 and 1 or -1)
		end
		direction = (across + alongDir.Unit * Training.BoxDrills.SlipRope.AdvanceWeight).Unit
		name = direction:Dot(root.CFrame.RightVector) < 0 and "EsquiveIzq" or "EsquiveDer"
	end
	Action:FireServer("Dodge", name)
	-- Paso de esquive (distancia y duración en Config/Combat.lua → Dodge; la animación dura lo mismo).
	Shared.Dodge(root, direction, name)
	local controller = controllers[player]
	if controller then
		controller.anim.dodge(name, 0)
		if controller.fx then controller.fx.dodge(name, now, Boxer.AnimationSeconds[name] or 0.3) end
	end
	localDodge = now
end

Input.InputBegan:Connect(function(input, processed)
	if processed or Input:GetFocusedTextBox() then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then requestPunch() end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then startHeavyCharge() end
end)
Input.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then releaseHeavyCharge() end
end)
Input.WindowFocusReleased:Connect(function() setBlock(false) releaseHeavyCharge() end)
-- Guardia: F mantenida, solo en la zona de box (fuera de ella la F queda para los aparatos).
ContextActionService:BindActionAtPriority("BoxerGuard", function(_, state)
	if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		if blockInput then setBlock(false) end
		return blockInput and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
	end
	if minigameOpen() or not inBox() or player:GetAttribute("Aparato") then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then setBlock(true) end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.Default.Value + 50, Combat.BlockKey, Enum.KeyCode.ButtonL2)
-- En la zona de box Espacio no salta: esquiva. Prioridad sobre el salto, debajo de los minijuegos.
-- Fuera de la zona de box se deja pasar y Espacio salta normal.
ContextActionService:BindActionAtPriority("BoxerDodge", function(_, state)
	if minigameOpen() or not inBox() then return Enum.ContextActionResult.Pass end
	if state == Enum.UserInputState.Begin then requestDodge() end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.Default.Value + 50, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

---------------------------------------------------------------- interfaz
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "BoxerControls", false, player:WaitForChild("PlayerGui")
local UI = Kit.Colors
-- Ayuda de teclas de los aparatos (solo PC): placa abajo al centro, unos segundos.
local hint = Instance.new("TextLabel")
hint.Name, hint.AnchorPoint, hint.TextSize, hint.Text, hint.Visible, hint.Parent = "Ayuda", Vector2.new(0.5, 1), 15, "", false, gui
Kit.Title(hint, 15, Theme.Text)
hint.Font = Kit.BodyFont
Kit.Skin(hint, "VidrioAcero", { Cut = 9 })

-- Energía (verde → amarilla al cansarse → roja sin aire) con la guardia encima (maquetas «lobby» y «pelea»).
local energyPanel = Instance.new("Frame")
energyPanel.Name, energyPanel.AnchorPoint = "PanelEnergia", Vector2.new(0.5, 1)
energyPanel.Size, energyPanel.Parent = UDim2.fromOffset(616, 54), gui
Kit.ClubSkin(energyPanel,"Placa")
Kit.Adapt(energyPanel, function(phone, unit)
	energyPanel.Position = UDim2.new(0.5, 0, 1, -(phone and 10 or 24) * unit)
	hint.Position = UDim2.new(0.5, 0, 1, -(phone and 74 or 130) * unit)
end, 0.48, 0.87)
Kit.Sprite(energyPanel, "StatVelocidad", 39, { Position = UDim2.fromOffset(35, 7),ZIndex=4 })
local function meter(parent, name, x, y, w, h, color, segments, size)
	local back, fill = Instance.new("Frame"), Instance.new("Frame")
	back.Name, back.Position, back.Size, back.Parent = name, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), parent
	return back, Kit.Bar(back, fill, color, { Segments = segments }), Kit.Text(back, "", size, nil, { ZIndex = 6 })
end
local function fightPaused()
	if not player:GetAttribute("EnPelea") then return false end
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		if ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId then
			local state = ring:GetAttribute("Estado")
			return state == "KO" or state == "Resultado"
		end
	end
	return false
end
local _, energyBar = meter(energyPanel,"Energia",80,15,365,24,Kit.Tone.Verde,12,17)
local barText=Kit.ClubText(energyPanel,"",24,UDim2.fromOffset(450,5),UDim2.fromOffset(126,44))
local guardBar, guardMeter, guardText = meter(energyPanel, "Guardia", 198, -24, 220, 15, Kit.Tone.Azul, 6, 12)

-- Teclas del combate (solo PC, en la zona de box): placas abajo a la derecha.
local keys = Instance.new("Frame")
keys.Name, keys.AnchorPoint, keys.BackgroundTransparency, keys.Size = "Teclas", Vector2.new(1, 1), 1, UDim2.fromOffset(446, 92)
keys.Visible, keys.Parent = false, gui
Kit.Adapt(keys, function(_, unit) keys.Position = UDim2.new(1, -34 * unit, 1, -18 * unit) end, 0.7)
for i, spec in ipairs({ { "GOLPE", "Clic", "StatFuerza" }, { "PESADO", "Clic der.", "Pesado" }, { "BLOQUEO", "F", "StatDefensa" }, { "ESQUIVA", "Espacio", "Esquiva" } }) do
	local tile = Instance.new("Frame")
	tile.Name, tile.Position, tile.Size, tile.Parent = spec[1], UDim2.fromOffset((i - 1) * 114, 0), UDim2.fromOffset(104, 92), keys
	Kit.Skin(tile, "VidrioAcero", { Cut = 14 })
	Kit.Medal(tile, spec[3], 38, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 9) })
	Kit.Text(tile, spec[1], 13, nil, { Position = UDim2.fromOffset(0, 49), Size = UDim2.new(1, 0, 0, 16) })
	Kit.Text(tile, spec[2], 12, Kit.Tone.Oro, { Position = UDim2.fromOffset(0, 67), Size = UDim2.new(1, 0, 0, 15) })
end

-- Aviso de zona ("Zona de box") arriba al centro.
local zoneNotice = Instance.new("TextLabel")
zoneNotice.Name, zoneNotice.AnchorPoint = "AvisoZona", Vector2.new(0.5, 0)
-- 2026-12-21: arriba al centro, justo debajo de la barra de Roblox (la gui no ignora el inset), más chico; ya no tapa
-- al personaje. Dura Gym.EnterMessageSeconds y se desvanece.
zoneNotice.Size, zoneNotice.Position = UDim2.fromOffset(340, 46), UDim2.new(0.5, 0, 0, Theme.Margin or 12)
zoneNotice.BackgroundTransparency, zoneNotice.Font, zoneNotice.TextSize = 1, Kit.TitleFont, 30
zoneNotice.TextColor3 = Theme.Accent
zoneNotice.TextTransparency = 1
zoneNotice.Visible, zoneNotice.Text, zoneNotice.Parent = false, "", gui
Kit.TextStroke(zoneNotice, UI.Ink, 3)
Kit.Caption(zoneNotice)
Kit.AutoScale(zoneNotice)
player:GetAttributeChangedSignal("EnPelea"):Connect(function()
	if player:GetAttribute("EnPelea") then zoneNotice.Visible = false end
end)
local wasBoxing, zoneVersion = false, 0
local menuButtons
local hintVersion, hintTouch = 0, nil

-- El «+1» junto a la barra se reemplazó por números flotantes sobre la cabeza en cada acción (Training.client).

-- Botones táctiles (solo celular, maqueta «pelea»): círculos con ícono y palabra. right y bottom = márgenes de la maqueta.
local function touchButton(name, icon, text, size, right, bottom, tone)
	local button = Instance.new("TextButton")
	button.Name, button.Text, button.AnchorPoint = name, "", Vector2.new(1, 1)
	button.Size, button.Visible, button.Parent = UDim2.fromOffset(size, size), Input.TouchEnabled, gui
	Kit.Button(button, tone, { Round = true, NoHover = true })
	Kit.Sprite(button, icon, UDim2.fromScale(0.48, 0.48), { Name = "Icono", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.12), ZIndex = 3 })
	Kit.Text(button, text, size * (#text > 6 and 0.125 or 0.145), nil, { Position = UDim2.fromScale(0, 0.63), Size = UDim2.fromScale(1, 0.18), ZIndex = 3 })
	Kit.Adapt(button, function(_, unit) button.Position = UDim2.new(1, -right * unit, 1, -bottom * unit) end)
	return button
end
local hitButton = touchButton("Golpear", "StatFuerza", "GOLPE", 124, 28, 34, "Rojo")
local dodgeButton = touchButton("Esquivar", "Esquiva", "ESQUIVA", 88, 162, 30, "Azul")
local blockButton = touchButton("Bloquear", "StatDefensa", "BLOQUEO", 84, 46, 168, "Morado")
local heavyButton = touchButton("Pesado", "Pesado", "PESADO", 84, 150, 130, "Naranja")
-- Mantener el botón carga el pesado; al soltar sale el golpe.
heavyButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then startHeavyCharge() end
end)
heavyButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then releaseHeavyCharge() end
end)
hitButton.Activated:Connect(requestPunch)
dodgeButton.Activated:Connect(requestDodge)
blockButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then setBlock(true) end
end)
blockButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then setBlock(false) end
end)

---------------------------------------------------------------- ciclo por cuadro
local function chargeVisual(controller, character, root, progress)
	local gloves = character:FindFirstChild("BoxingGloves")
	local glove = gloves and gloves:FindFirstChild("RightGlove")
	if progress and glove then
		if not controller.chargeLight then
			local light = Instance.new("PointLight")
			light.Name, light.Color, light.Range, light.Brightness = "CargaPesado", Combat.Heavy.Charge.GlowColor, 6, 0
			light.Parent = glove
			controller.chargeLight = light
			glove:SetAttribute("ColorCarga", glove.Color)
		end
		local charge = Combat.Heavy.Charge
		controller.chargeLight.Brightness = 0.6 + progress * 2.2
		local base = glove:GetAttribute("ColorCarga") or glove.Color
		glove.Color = base:Lerp(charge.GlowColor, 0.25 + 0.6 * progress)
	elseif controller.chargeLight then
		controller.chargeLight:Destroy()
		controller.chargeLight = nil
		if glove and glove:GetAttribute("ColorCarga") then
			glove.Color = glove:GetAttribute("ColorCarga")
			glove:SetAttribute("ColorCarga", nil)
		end
	end
end

RunService.PreSimulation:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for _, controller in pairs(controllers) do
		local character, humanoid = controller.character, controller.humanoid
		if character.Parent and humanoid.Health > 0 then
			local root = character:FindFirstChild("HumanoidRootPart")
			local velocity = root and root.AssemblyLinearVelocity or Vector3.zero
			local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1
			-- Fuera de la zona de box el personaje camina y está parado normal; dentro, en guardia.
			local fighting = character:GetAttribute("EnPelea") == true
			-- La transición Parado/Guardia se mezcla en BoxerAnimations.
			-- Entrar a box no debe reproducir la cobertura de F.
			-- Festejo (emote): el de victoria siempre; el del lobby solo mientras no te mueves.
			local festejo = character:GetAttribute("Festejo")
			local emote = festejo and now < (character:GetAttribute("FestejoHasta") or 0)
				and (character:GetAttribute("FestejoVictoria") or character:GetAttribute("PoseEntrada") or not moving) and Cosmetics.EmoteOf(festejo)
			local emoteMode = emote and (controller.anim.has(emote.Clip) and emote.Clip or "Celebrar") or nil
			-- Caminado: fuera de pelea, caminado seguro y relajado; en la zona de box y el ring, pasitos de boxeador
			-- (Mixamo, Config/Boxer → WalkClips). Si el clip no está, el caminado de antes (Correr).
			local walkMode, walkSign = Boxer.WalkClips[fighting and "Pelea" or "Fuera"], 1
			if fighting and root then
				-- En el ring: hacia adelante o atrás, el paso adelante (en reversa al retroceder); de lado, el lateral.
				local flat = Vector3.new(velocity.X, 0, velocity.Z)
				local along = flat.Magnitude > 0.01 and root.CFrame.LookVector:Dot(flat.Unit) or 0
				if math.abs(along) >= Boxer.FrontStepDot and controller.anim.has(Boxer.WalkClips.PeleaAdelante) then
					walkMode, walkSign = Boxer.WalkClips.PeleaAdelante, along >= 0 and 1 or -1
				end
			end
			if not controller.anim.has(walkMode) then walkMode, walkSign = "Correr", 1 end
			local mode = character:GetAttribute("PoseDebug")
				or (character:GetAttribute("KO") and "KO") or emoteMode or (character:GetAttribute("Celebra") and "Celebrar")
				or character:GetAttribute("PoseAparato")
				-- La guardia (guantes en la cara) solo mientras se mantiene F; si no, pose relajada también en box y ring.
				-- Va antes del tambaleo: descubierto, sin aire o con la guardia rota sí puedes cubrirte (2026-12-10).
				or (fighting and moving and character:GetAttribute("Bloqueando") and "CaminarBloqueo")
				or (character:GetAttribute("Bloqueando") and "Bloqueo")
				or (character:GetAttribute("GuardiaRota") and "Tambaleo")
				-- Sin aire: en modo pelea, mareo en bucle (Dizzy Idle de Mixamo); en el gym, manos en las rodillas.
				or (character:GetAttribute("Agotado") and (fighting and "Mareo" or "Cansado"))
				or (now < (character:GetAttribute("AbiertoHasta") or 0) and "Tambaleo")
				or (moving and walkMode or "Parado")
			local punch, start = character:GetAttribute("Golpe"), character:GetAttribute("GolpeInicio") or 0
			local duration = character:GetAttribute("GolpeDuracion") or Boxer.PunchSeconds[punch]
			local modeSpeed = 1
			-- Caminando: la animación sigue la rapidez real (en la zona de box se camina más lento).
			if mode == "Correr" then
				local range = Boxer.RunAnimationRange
				modeSpeed = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / Boxer.RunCycleSpeed, range[1], range[2])
			elseif Boxer.WalkCycleSpeed[mode] then
				-- Clips de Mixamo: la animación sigue la rapidez real para que los pies no patinen.
				local range = Boxer.WalkAnimationRange
				modeSpeed = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / Boxer.WalkCycleSpeed[mode], range[1], range[2])
				if mode == walkMode then modeSpeed *= walkSign end
			end
			if mode == "CaminarPelea" or mode == "CaminarBloqueo" then
				modeSpeed = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / BoxingMotion.WalkCycleSpeed, 0.35, 1.5)
			end
			controller.anim.apply(mode, now, punch, now - start, duration, modeSpeed)
			-- Golpe nuevo: programa el impacto y el silbido.
			if punch and start ~= controller.lastStart and now - start < (duration or 0) then
				controller.lastStart = start
				controller.impactAt = character:GetAttribute("GolpeImpactoEn") or (start + duration * (Boxer.ImpactFraction[punch] or 0.4))
				controller.impactName = punch
				controller.whooshAt = math.max(start, controller.impactAt - Combat.AudioSync.WhooshLeadSeconds)
                controller.whooshStart = start
				if controller.isLocal then
					-- Contragolpe de lado: paso hacia el rival antes del impacto (lo calcula el servidor).
					local lunge = character:GetAttribute("GolpeEmbestida")
					if root and typeof(lunge) == "Vector3" and lunge.Magnitude > 0.005 then
						root.CFrame = CFrame.lookAt(root.Position, root.Position + lunge.Unit) -- gira hacia el rival
						if lunge.Magnitude > 0.05 then
							local delayToStart = math.max(0, start - now)
							task.delay(delayToStart, function()
								Shared.Shove(root, lunge.Unit, lunge.Magnitude, math.max(0.08, controller.impactAt and controller.impactAt - start or 0.12))
							end)
						end
					end
					pending.awaiting, pending.lastStart = false, start
					local exposed = punch == "Uppercut" and Combat.UppercutExposedSeconds or punch == Combat.Heavy.Name and Combat.Heavy.ExposedSeconds or 0
					pending.next = start + duration + exposed
					if punch == Combat.Heavy.Name then nextHeavy = start + duration + Combat.Heavy.CooldownSeconds end
				end
			end
			-- Exageración del cuerpo y estela del guante (BoxerFX): mientras dura el golpe aprobado.
			if controller.fx then
				if punch and duration and now - start < duration and Boxer.ImpactFraction[punch] then
					if start ~= controller.fxStart then
						controller.fxStart = start
						controller.fxImpact = character:GetAttribute("GolpeImpactoEn") or (start + duration * Boxer.ImpactFraction[punch])
					end
					controller.fx.punch(punch, start, controller.fxImpact, Combat.Impact.HeavyPunches[punch] and "Pesado"
						or (now < (character:GetAttribute("VentanaContra") or 0) and "Contra") or "Ligero")
				else
					controller.fx.punch(nil)
				end
			end
			if controller.whooshAt and now >= controller.whooshAt then
                if punch and start==controller.whooshStart and now-controller.whooshAt<=Combat.AudioSync.WhooshMaxLateSeconds and root then
                    playAt("Whoosh",root.Position,1)
                    -- Líneas de aire (AnimeFX.Lines) en cada golpe: llegan al punto de impacto con el silbido; más en pesados y contragolpes.
                    local lineClass=Combat.Impact.HeavyPunches[punch] and "Pesado" or (now<(character:GetAttribute("VentanaContra") or 0) and "Contra") or "Ligero"
                    local look=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
                    if look.Magnitude>0.01 then AnimeFX.Lines(lineClass,root.Position+look.Unit*2.4+Vector3.new(0,0.9,0),look) end
                end
                controller.whooshAt=nil
            end
			if controller.impactAt and now >= controller.impactAt then
				controller.impactAt = nil
				impact(controller, controller.impactName, now)
				queueContact(controller, controller.impactName, now)
			end
			-- Animación de aparato (repetición, salto o esfuerzo fallido) aprobada por el servidor.
			local onceAt = character:GetAttribute("AparatoAnimInicio")
			if onceAt and onceAt ~= controller.lastOnce then
				controller.lastOnce = onceAt
				local onceDuration = character:GetAttribute("AparatoAnimDuracion") or 1
				if now - onceAt < onceDuration then
					controller.anim.playOnce(character:GetAttribute("AparatoAnim"), now - onceAt, onceDuration)
				end
			end
			local hitAt = character:GetAttribute("GolpeRecibidoInicio")
			if hitAt and hitAt ~= controller.lastHit then
				controller.lastHit = hitAt
				local kind = character:GetAttribute("GolpeRecibidoTipo")
				if now - hitAt < 0.5 and kind ~= "Roto" then
					received(controller, character:GetAttribute("GolpeRecibido"), kind)
				end
			end
			-- La ruptura tiene su propio atributo para no perderse si llegan varios golpes juntos.
			local brokenAt = character:GetAttribute("GuardiaRotaInicio")
			if brokenAt and brokenAt ~= controller.lastBreak then
				controller.lastBreak = brokenAt
				if now - brokenAt < 1 then received(controller, "Uppercut", "Roto") end
			end
			-- Ruptura de stamina: «¡SIN AIRE!» sobre la cabeza y, si eres tú, la pantalla se nubla un momento.
			local stunAt = character:GetAttribute("AturdidoInicio")
			if stunAt and stunAt ~= controller.lastStun then
				controller.lastStun = stunAt
				if now - stunAt < 0.6 then
					if showCues(character) or controller.isLocal then popup(character, "¡SIN AIRE!", Combat.Feel.BreakColor, 1.6) end
					local root = character:FindFirstChild("HumanoidRootPart")
					if controller.isLocal then
						local blur = game:GetService("Lighting"):FindFirstChild("SinAire") or Instance.new("BlurEffect")
						blur.Name, blur.Size, blur.Parent = "SinAire", 14, game:GetService("Lighting")
						TweenService:Create(blur, TweenInfo.new(Combat.Stun.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = 0 }):Play()
						FX.Screen("SinAire")
					end
				end
			end
			-- Mi golpe conectó con un peleador: pausa de impacto y temblor para el que pega (también el NPC).
			local impactAt = character:GetAttribute("ImpactoInicio")
			if impactAt and impactAt ~= controller.lastImpact then
				controller.lastImpact = impactAt
				if now - impactAt < 0.4 then
					local class = character:GetAttribute("ImpactoClase") or "Ligero"
					-- Pesado cargado: un poco más de pausa de impacto para que se sienta el golpe.
					local charged = character:GetAttribute("Golpe") == Combat.Heavy.Name and (character:GetAttribute("GolpeCarga") or 0) or 0
					-- Si este cliente ya lo dibujó en el contacto (sincronía), solo se suma el extra del pesado cargado.
					local already = controller.predictedAt and os.clock() - controller.predictedAt < 0.6
					if already then
						if charged > 0 then controller.anim.hitstop(Combat.Heavy.Charge.ImpactHitstopBonus * charged, now) end
					else
						controller.anim.hitstop((Combat.Impact.Hitstop[class] or 0) + Combat.Heavy.Charge.ImpactHitstopBonus * charged, now)
					end
					if controller.isLocal and not already then
						addShake(Shared.ShakeFor(character:GetAttribute("ImpactoDano")) * Combat.Impact.ShakeAttacker)
						if class == "Pesado" or class == "Contra" then FX.Screen("GolpeFuerte") end
						local glovePoint = AnimeFX.GlovePoint(character, character:GetAttribute("Golpe") or "Jab")
						if glovePoint then AnimeFX.Screen(glovePoint, class) end
					end
				end
			end
			-- Finta: el golpe se corta y vuelve a la guardia (sin impacto).
			local feintAt = character:GetAttribute("FintaInicio")
			if feintAt and feintAt ~= controller.lastFeint then
				controller.lastFeint = feintAt
				if now - feintAt < 0.5 then
					controller.anim.cancelPunch(Combat.Feint.BlendSeconds)
					controller.impactAt = nil
                    controller.whooshAt = nil
					if controller.isLocal then
						pending.next, pending.queued, pending.awaiting = feintAt + Combat.Feint.RecoverSeconds, false, false
						nextHeavy = math.min(nextHeavy, feintAt + Combat.Feint.RecoverSeconds)
					end
				end
			end
			-- Carga del pesado (para todos): el brazo se echa atrás, el guante derecho brilla y sube un silbido.
			local chargeAt = character:GetAttribute("CargaInicio")
			local chargeProgress = chargeAt and math.clamp((now - chargeAt) / Combat.Heavy.Charge.MaxSeconds, 0, 1) or nil
			controller.anim.charge(chargeProgress)
			chargeVisual(controller, character, root, chargeProgress)
			-- Ventana de contragolpe abierta: los guantes brillan (para todos los que lo ven).
			local window = character:GetAttribute("VentanaContra")
			local glowing = showCues(character) and window ~= nil and window > now or false
			if glowing ~= (controller.glowing or false) then
				controller.glowing = glowing
				local gloves = character:FindFirstChild("BoxingGloves")
				for _, glove in ipairs(gloves and gloves:GetChildren() or {}) do
					-- La muñequera blanca no brilla: así se sigue leyendo la forma del guante.
					if glove:IsA("BasePart") and not glove.Name:find("Munequera") then
						-- Guante de malla: su SurfaceAppearance tapa el neón; se guarda mientras brilla y luego regresa.
						local look = glove:FindFirstChildOfClass("SurfaceAppearance")
						controller.hiddenLooks = controller.hiddenLooks or {}
						if glowing and look then
							controller.hiddenLooks[glove] = look
							look.Parent = nil
						elseif not glowing and controller.hiddenLooks[glove] then
							if not glove:FindFirstChildOfClass("SurfaceAppearance") then controller.hiddenLooks[glove].Parent = glove end
							controller.hiddenLooks[glove] = nil
						end
						if glowing then
							glove:SetAttribute("ColorOriginal", glove:GetAttribute("ColorOriginal") or glove.Color)
							glove:SetAttribute("MaterialOriginal", glove:GetAttribute("MaterialOriginal") or glove.Material.Name)
							glove.Color, glove.Material = Combat.Counter.GloveGlowColor, Enum.Material.Neon
						else
							glove.Color = glove:GetAttribute("ColorOriginal") or glove.Color
							local material = glove:GetAttribute("MaterialOriginal")
							glove.Material = material and Enum.Material[material] or Enum.Material.SmoothPlastic
							glove:SetAttribute("ColorOriginal", nil)
							glove:SetAttribute("MaterialOriginal", nil)
						end
					end
				end
			end
			-- Contragolpe que conectó: aviso sobre la cabeza (en el ring lo muestra también la pantalla de pelea).
			local counterAt = character:GetAttribute("Contraataque")
			if counterAt and counterAt ~= controller.lastCounter then
				controller.lastCounter = counterAt
				if showCues(character) and now - counterAt < 0.6 then popup(character, "¡CONTRAGOLPE!", Combat.Counter.GloveGlowColor, 0.9) end
			end
			local interrupted=character:GetAttribute("GolpeInterrumpidoInicio")
   if interrupted and interrupted~=controller.lastInterrupted then
    controller.lastInterrupted=interrupted
    if interrupted >= start then
     controller.anim.cancelPunch()
     controller.impactAt=nil
     if controller.isLocal then
      pending.awaiting,pending.queued=false,false
      pending.next=character:GetAttribute("GolpeAturdeHasta") or now
     end
    end
   end
   -- Un bloqueo o el tercer golpe puede levantar antes la espera del ataque cancelado.
   if controller.isLocal and interrupted and interrupted>=start then
    pending.next=character:GetAttribute("GolpeAturdeHasta") or now
   end
   combatSignals(controller, now)
			-- Esquive de otros jugadores (el propio ya se reprodujo al pulsar).
			local dodge = character:GetAttribute("EsquiveInicio")
			if dodge and dodge ~= controller.lastDodge then
				controller.lastDodge = dodge
				local name = character:GetAttribute("EsquiveDir") or "EsquiveAtras"
				if not controller.isLocal or math.abs(dodge - localDodge) > 0.5 then
					if now - dodge < (Boxer.AnimationSeconds[name] or 0.3) then
						controller.anim.dodge(name, now - dodge)
						if controller.fx then controller.fx.dodge(name, dodge, Boxer.AnimationSeconds[name] or 0.3) end
					end
				end
			end
		end
	end
	-- Clic guardado durante el golpe anterior: sale en cuanto se pueda.
	if pending.awaiting and now - pending.awaitingSince > 0.6 then pending.awaiting = false end
	if pending.queued and not pending.awaiting and now >= pending.next - Combat.ServerToleranceSeconds then
		if canPunch() and not blockHeld then sendPunch() else pending.queued = false end
	end
	syncBlock()
	-- Barra de energía
	local energy, maximum = player:GetAttribute("Energia"), player:GetAttribute("EnergiaMax")
	if energy and maximum and maximum > 0 then
		local ratio = math.clamp(energy / maximum, 0, 1)
		Kit.SetBar(energyBar, ratio)
		local character = player.Character
		local exhausted = character and character:GetAttribute("Agotado")
		Kit.SetBarColor(energyBar, exhausted and Kit.Tone.Rojo or ratio < Combat.TiredFraction and Kit.Tone.Oro or Kit.Tone.Verde)
		barText.Text = exhausted and "¡SIN AIRE!" or (math.floor(energy) .. " / " .. math.floor(maximum))
	end
	-- Barra de guardia
	local guard, guardMax = player:GetAttribute("Guardia"), player:GetAttribute("GuardiaMax")
	if guard and guardMax and guardMax > 0 then
		Kit.SetBar(guardMeter, guard / guardMax)
		local locked = player:GetAttribute("GuardiaBloqueadaHasta")
		if locked and locked > now then
			Kit.SetBarColor(guardMeter, Combat.Feel.BreakColor)
			guardText.Text = string.format("ROTA %.1f", locked - now)
		else
			Kit.SetBarColor(guardMeter, Kit.Tone.Azul)
			guardText.Text = ""
		end
	end
	-- Presentación, conteo de KO y resultado: la pantalla queda libre (ahí no se puede golpear).
	local intro = player:GetAttribute("IntroCamera") or fightPaused()
	-- 2026-12-28: en la zona de espectadores abajo va el panel de apoyo (Espectadores.client), no la energía.
	energyPanel.Visible = not minigameOpen() and not intro and not player:GetAttribute("Espectador")
	local boxing = inBox() and not intro
	local station = player:GetAttribute("Aparato")
	guardBar.Visible = boxing and not station
	keys.Visible = boxing and not station and not Input.TouchEnabled
	hitButton.Visible = Input.TouchEnabled and (boxing or player:GetAttribute("Aparato") ~= nil)
	dodgeButton.Visible = Input.TouchEnabled and (boxing or station ~= nil)
	blockButton.Visible = Input.TouchEnabled and boxing and not station
	heavyButton.Visible = Input.TouchEnabled and boxing and not station
	-- En celular los botones de pelea ocupan la esquina del menú (EQUIPO… TORNEOS): mientras se boxea, el menú se esconde.
	local menu = menuButtons or player.PlayerGui:FindFirstChild("CajasHUD") and player.PlayerGui.CajasHUD:FindFirstChild("Botones")
	menuButtons = menu
	if menu then
		-- 2026-12-19: en la pelea (también en el VS y el conteo) el menú se esconde: se veía a través del fondo del VS.
		local free = not (Input.TouchEnabled and (boxing or station ~= nil)) and not player:GetAttribute("EnPelea")
		if menu.Visible ~= free then menu.Visible = free end
	end
	hitButton.Texto.Text = station and (station:find("Pera") and "IZQ" or "SALTAR") or "GOLPE"
	dodgeButton.Texto.Text = station and "BAJAR" or "ESQUIVA"
	-- Aviso corto al entrar a la zona de box.
	if boxing ~= wasBoxing then
		wasBoxing = boxing
		-- El aviso aparece y desaparece con fundido.
		zoneVersion += 1
		local version = zoneVersion
		local fade = TweenInfo.new(Gym.MessageFadeSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		-- 2026-12-20: al entrar por una pelea no sale «Zona de box»: ahí va «ROUND 1».
		if boxing and not player:GetAttribute("EnPelea") then
			-- 2026-12-21: el mismo letrero dice dónde entraste (gym de entrenamiento, ring VIP o zona de box).
			local area = player:GetAttribute("Area")
			zoneNotice.Text = area == "Gym" and (Gym.EnterMessageGym or Gym.EnterMessage) or area == "VIP" and (Gym.EnterMessageVIP or Gym.EnterMessage) or Gym.EnterMessage
			zoneNotice.Visible = true
			TweenService:Create(zoneNotice, fade, { TextTransparency = 0 }):Play()
			Kit.Pop(zoneNotice, 0.7)
			task.delay(Gym.MessageFadeSeconds + Gym.EnterMessageSeconds, function()
				if version ~= zoneVersion then return end
				TweenService:Create(zoneNotice, fade, { TextTransparency = 1 }):Play()
			end)
		else
			TweenService:Create(zoneNotice, fade, { TextTransparency = 1 }):Play()
		end
	end
	-- Ayuda de teclas según la estación (Config/Training.lua → Hint).
	local gymModel = workspace:FindFirstChild("GymFromRepo")
	local stationId = player:GetAttribute("Aparato")
	local stationModel = stationId and gymModel and gymModel:FindFirstChild(stationId)
	local kind = stationModel and stationModel:GetAttribute("StationType")
	local apparatusConfig = kind and Training.Apparatus.Stations[kind]
	local hintText = (apparatusConfig and (apparatusConfig.Hint or Training.Apparatus.Hint))
		or (boxing and "Mantén clic derecho para cargar el pesado · Mantén F para cubrirte")
		or "Clic derecho: girar la cámara · Entra a la zona de box para practicar"
	-- La ayuda de teclado solo en PC, y solo unos segundos cada vez que cambia (menos texto en pantalla).
	-- 2026-12-28: en la zona de espectadores abajo va el panel de apoyo: sin ayuda de teclas.
	local watching = player:GetAttribute("Espectador") ~= nil
	if intro or watching then hint.Visible, hint.Text = false, "" end
	if not intro and not watching and (hintText ~= hint.Text or Input.TouchEnabled ~= hintTouch) then
		hint.Text, hintTouch = hintText, Input.TouchEnabled
		Kit.FitText(hint, 900, 20, 9)
		hintVersion += 1
		local version = hintVersion
		if Input.TouchEnabled then
			hint.Visible = false
		else
			Kit.Show(hint, 0.25)
			task.delay(Training.HintSeconds or 7, function()
				if version == hintVersion then Kit.Hide(hint, 0.5) end
			end)
		end
	end
end)
