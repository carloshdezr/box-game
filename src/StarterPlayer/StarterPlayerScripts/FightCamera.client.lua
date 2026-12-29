-- Cámara de pelea (PC), solo en la zona de box: fija detrás del personaje, el mouse queda centrado y la cámara gira
-- solo con moverlo. El personaje mira hacia donde apunta la cámara. Ctrl suelta el cursor
-- para usar menús (y Ctrl otra vez lo vuelve a fijar). En celular se deja la cámara normal.
-- Fuera de la zona de box vuelve la cámara normal de Roblox (girar con clic derecho).
-- 2026-12-21 · Cámara fija en pelea (PC y celular, opción en Ajustes, APAGADA por defecto por decisión de Carlos):
-- con ella, durante una pelea la cámara va detrás y un poco arriba del jugador mirando al rival y el personaje voltea
-- solo hacia él. Apagada, la pelea usa la cámara de siempre.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Input = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Camera"))
local Gym = require(ReplicatedStorage.Config:WaitForChild("Gym"))
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))

-- 2026-12-21: la cámara normal (PC y celular) no se aleja más de ExploreMaxZoom. Con 128 salía por el tragaluz y las
-- ventanas (el vidrio no frena la cámara) y se veía el edificio por fuera.
player.CameraMaxZoomDistance = Config.ExploreMaxZoom or 128

-- En táctil puro la cámara de exploración es la estándar; la fija en pelea sí aplica.
local touchOnly = Input.TouchEnabled and not Input.MouseEnabled
local Players_ = Players

local yaw, pitch, distance = 0, math.rad(Config.StartPitch), Config.Distance
local freed = false
-- normal = cámara de Roblox; entering/leaving = transición suave; fight = cámara fija detrás.
local mode, blendStart, blendFrom, rootStartYaw, normalDistance = "normal", 0, CFrame.new(), 0, 12.5
local gameSettings = UserSettings():GetService("UserGameSettings")

-- Menús que necesitan el cursor: creador de apariencia, paneles de minijuego y cualquier ventana (etiqueta «Ventana»).
local function menuOpen()
	if not player:GetAttribute("AparienciaElegida") then return true end
	local gui = player:FindFirstChild("PlayerGui")
	for _, window in ipairs(CollectionService:GetTagged("Ventana")) do
		local layer = window:FindFirstAncestorWhichIsA("ScreenGui")
		if window.Visible and layer and layer.Enabled and gui and layer:IsDescendantOf(gui) then return true end
	end
	local training = gui and gui:FindFirstChild("TrainingHUD")
	local panel = training and training:FindFirstChild("Round")
	return panel ~= nil and panel.Visible
end

local hint = Instance.new("ScreenGui")
hint.Name, hint.ResetOnSpawn, hint.DisplayOrder = "FightCameraHint", false, 5
local dot = Instance.new("Frame")
dot.AnchorPoint, dot.Position, dot.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(6, 6)
dot.BackgroundColor3, dot.BackgroundTransparency, dot.BorderSizePixel = Color3.new(1, 1, 1), 0.3, 0
local round = Instance.new("UICorner")
round.CornerRadius, round.Parent = UDim.new(1, 0), dot
dot.Parent = hint
-- Cómo soltar el cursor: placa bajo el botón de destinos (en la pelea se esconde).
local tip = Instance.new("Frame")
tip.Name, tip.Size, tip.Parent = "Cursor", UDim2.fromOffset(220, 44), hint
Kit.Skin(tip, "VidrioAcero", { Cut = 10 })
-- 2026-12-21: abajo a la izquierda (libre en PC); antes chocaba con el botón GYM / DESTINOS según el tamaño de pantalla.
tip.AnchorPoint = Vector2.new(0, 1)
Kit.Adapt(tip, function(_, unit) tip.Position = UDim2.new(0, 24 * unit, 1, -24 * unit) end)
local tipKey = Kit.Text(tip, "Ctrl", 15, Kit.Tone.Oro, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 44, 1, 0) })
local label = Kit.Text(tip, "", 14, nil, { Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -68, 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
tipKey.Name = "Tecla"
hint.Parent = player:WaitForChild("PlayerGui")

-- 2026-12-21 (bug de un amigo en el juego publicado): Ctrl solo cuenta con esta cámara activa (zona de box o cámara
-- fija). Antes cambiaba en cualquier lado y al llegar a la zona la cámara ya venía «suelta».
Input.InputBegan:Connect(function(input, processed)
	if Input:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		if mode == "fight" or mode == "entering" or mode == "lock" then freed = not freed end
	end
end)
Input.InputChanged:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.MouseWheel and not processed and mode ~= "normal" then
		distance = math.clamp(distance - input.Position.Z * Config.ZoomStep, Config.MinDistance, Config.MaxDistance)
	end
end)

-- Ring y rival de la pelea actual (Beto o el otro jugador en PvP).
local function myRing()
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		if ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId then return ring end
	end
	return nil
end
local function rivalOf(ring)
	if not ring then return nil end
	local second = ring:GetAttribute("Jugador2")
	if second == player.UserId then
		local other = Players_:GetPlayerByUserId(ring:GetAttribute("Jugador") or 0)
		return other and other.Character
	elseif second then
		local other = Players_:GetPlayerByUserId(second)
		return other and other.Character
	end
	local fighters = ring:FindFirstChild("Peleadores")
	return fighters and fighters:FindFirstChild("Rival")
end
local lockPosition, lockLook, lockDir -- cámara fija suavizada
local lockParams = RaycastParams.new()
lockParams.FilterType = Enum.RaycastFilterType.Exclude
lockParams.RespectCanCollide = true
local function lockTarget(character)
	if player:GetAttribute("CamaraFija") ~= true or not player:GetAttribute("EnPelea") then return nil end
	if not character:GetAttribute("EnPelea") then return nil end
	local ring = myRing()
	if not ring or ring:GetAttribute("Estado") == "Resultado" then return nil end
	local rival = rivalOf(ring)
	local root = rival and rival.Parent and rival:FindFirstChild("HumanoidRootPart")
	return root, ring
end

local lockClock = 0
local lastPosition -- nil = recién colocado por el servidor (presentación, viaje)
local function step()
	local character = player.Character
	if player:GetAttribute("IntroCamera") then if mode == "lock" then mode = "normal" end lastPosition=nil hint.Enabled=false Input.MouseBehavior=Enum.MouseBehavior.Default Input.MouseIconEnabled=true return end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- CamaraLibreDebug: solo para capturas de prueba en Studio.
	local alive = root and humanoid and humanoid.Health > 0 and not player:GetAttribute("CamaraLibreDebug")
	-- 2026-12-28: en la zona de espectadores la cámara es la normal (para ver la pelea sin cámara de pelea).
	local wantFight = alive and not touchOnly and player:GetAttribute("Zona") == Gym.CombatZone and not player:GetAttribute("Espectador")
	local now = os.clock()
	local rivalRoot, lockRing = nil, nil
	if alive then rivalRoot, lockRing = lockTarget(character) end
	-- El servidor te acaba de colocar (esquina al empezar un round, viaje): la cámara mira hacia donde él te puso.
	if root then
		local position = root.Position * Vector3.new(1, 0, 1)
		if not lastPosition or (position - lastPosition).Magnitude > 5 then
			local look = root.CFrame.LookVector
			yaw, pitch = math.atan2(-look.X, -look.Z), math.rad(Config.StartPitch)
		end
		lastPosition = position
	end
	if not alive then
		-- Muerto o captura de prueba: vuelve la cámara normal al instante.
		if mode ~= "normal" then
			mode = "normal"
			camera.CameraType = Enum.CameraType.Custom
			if humanoid then humanoid.AutoRotate = true end
			Input.MouseBehavior, Input.MouseIconEnabled = Enum.MouseBehavior.Default, true
		end
		hint.Enabled = false
		return
	end
	if rivalRoot then
		-- Cámara fija en pelea: detrás y arriba del jugador, mirando al rival; el cuerpo voltea solo hacia él.
		local dt = math.min(now - lockClock, 0.1)
		lockClock = now
		if mode ~= "lock" then
			mode, blendStart, blendFrom = "lock", now, camera.CFrame
			lockPosition, lockLook = camera.CFrame.Position, camera.CFrame.Position + camera.CFrame.LookVector * 10
			dt = 0
		end
		camera.CameraType = Enum.CameraType.Scriptable
		humanoid.AutoRotate = false
		hint.Enabled = not touchOnly
		dot.Visible, tip.Visible = false, false
		local locked = not touchOnly and not freed and not menuOpen()
		Input.MouseBehavior = locked and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
		Input.MouseIconEnabled = not locked
		local position, other = root.Position, rivalRoot.Position
		local flat = (other - position) * Vector3.new(1, 0, 1)
		if flat.Magnitude > 0.3 then lockDir = flat.Unit end
		lockDir = lockDir or (root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
		local turn = math.atan2(-lockDir.X, -lockDir.Z)
		local lunge, punchStart, punchSeconds = character:GetAttribute("GolpeEmbestida"), character:GetAttribute("GolpeInicio"), character:GetAttribute("GolpeDuracion")
		if typeof(lunge) == "Vector3" and lunge.Magnitude > 0.005 and punchStart and punchSeconds
			and workspace:GetServerTimeNow() < punchStart + punchSeconds then
			turn = math.atan2(-lunge.X, -lunge.Z)
		end
		root.CFrame = CFrame.new(position) * CFrame.Angles(0, turn, 0)
		local right = Vector3.new(-lockDir.Z, 0, lockDir.X)
		local focus = position + Vector3.new(0, Config.LockFocusHeight, 0)
		local wanted = focus - lockDir * Config.LockDistance + Vector3.new(0, Config.LockHeight, 0) + right * Config.LockShoulder
		-- Junto a las cuerdas la cámara no sale del ring: se queda dentro y sube un poco para ver por encima.
		local center, limit = character:GetAttribute("RingCentro"), character:GetAttribute("RingLimite")
		if typeof(center) == "Vector3" and type(limit) == "number" then
			local edge = limit + Config.LockRingMargin
			local x = math.clamp(wanted.X, center.X - edge, center.X + edge)
			local z = math.clamp(wanted.Z, center.Z - edge, center.Z + edge)
			local pulled = Vector2.new(wanted.X - x, wanted.Z - z).Magnitude
			wanted = Vector3.new(x, wanted.Y + pulled * Config.LockRiseNearRopes, z)
		end
		-- Paredes y gradas sí acercan la cámara; el ring (cuerdas, postes, lona) y las personas no: RingView los aclara.
		local ignore = { character, rivalRoot.Parent }
		if lockRing then table.insert(ignore, lockRing) end
		lockParams.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(focus, wanted - focus, lockParams)
		if hit and hit.Instance.Transparency < 0.6 then
			wanted = focus + (wanted - focus).Unit * math.max(2, (hit.Position - focus).Magnitude - 0.6)
		end
		local lookAt = position:Lerp(other, Config.LockLookBias) + Vector3.new(0, Config.LockLookHeight, 0)
		local k = 1 - math.exp(-Config.LockFollow * dt)
		lockPosition = lockPosition:Lerp(wanted, k)
		lockLook = lockLook:Lerp(lookAt, k)
		local target = CFrame.lookAt(lockPosition, lockLook)
		local t = math.clamp((now - blendStart) / Gym.CameraBlendSeconds, 0, 1)
		camera.CFrame = t < 1 and blendFrom:Lerp(target, t * t * (3 - 2 * t)) or target
		camera.Focus = CFrame.new(focus)
		return
	elseif mode == "lock" then
		-- Terminó la pelea: de la fija a la normal (en PC, la de la zona de box sigue desde aquí).
		local look = camera.CFrame.LookVector
		yaw = math.atan2(-look.X, -look.Z)
		pitch = math.clamp(math.asin(math.clamp(-look.Y, -1, 1)), math.rad(Config.MinPitch), math.rad(Config.MaxPitch))
		normalDistance = 12.5
		mode, blendStart, blendFrom = "leaving", now, camera.CFrame
		humanoid.AutoRotate = true
	end
	if wantFight and (mode == "normal" or mode == "leaving") then
		-- Entrar: de la cámara normal a la fija en CameraBlendSeconds, sin brincos.
		local look = camera.CFrame.LookVector
		if mode == "normal" then
			normalDistance = math.clamp((camera.CFrame.Position - camera.Focus.Position).Magnitude, 6, 30)
			yaw = math.atan2(-look.X, -look.Z)
			pitch = math.clamp(math.asin(math.clamp(-look.Y, -1, 1)), math.rad(Config.MinPitch), math.rad(Config.MaxPitch))
		end
		local rootLook = root.CFrame.LookVector
		rootStartYaw = math.atan2(-rootLook.X, -rootLook.Z)
		mode, blendStart, blendFrom = "entering", now, camera.CFrame
		camera.CameraType = Enum.CameraType.Scriptable
	elseif not wantFight and (mode == "fight" or mode == "entering") then
		-- Salir: de la fija a una cámara normal detrás, luego la cámara de Roblox sigue desde ahí.
		mode, blendStart, blendFrom = "leaving", now, camera.CFrame
		humanoid.AutoRotate = true
	end
	if mode == "normal" then
		hint.Enabled = false
		return
	end
	local t = math.clamp((now - blendStart) / Gym.CameraBlendSeconds, 0, 1)
	local eased = t * t * (3 - 2 * t)
	if mode == "entering" and t >= 1 then mode = "fight" end
	-- El mouse se fija al centro solo cuando la cámara ya llegó (sin centrarlo de golpe al entrar).
	local locked = mode == "fight" and not freed and not menuOpen()
	Input.MouseBehavior = locked and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	Input.MouseIconEnabled = not locked
	hint.Enabled = mode ~= "leaving"
	dot.Visible = locked
	-- La tecla Ctrl solo existe con teclado; en celular la placa quedaba fuera de la pantalla.
	tip.Visible = mode == "fight" and not player:GetAttribute("EnPelea") and not menuOpen() and Input.KeyboardEnabled and not Input.TouchEnabled
	label.Text = freed and "Volver a la cámara" or "Usar el cursor"
	if locked then
		local delta = Input:GetMouseDelta()
		local sensitivity = math.rad(Config.DegreesPerPixel) * gameSettings.MouseSensitivity
		yaw -= delta.X * sensitivity
		pitch = math.clamp(pitch + delta.Y * sensitivity, math.rad(Config.MinPitch), math.rad(Config.MaxPitch))
	end
	local position = root.Position
	-- El personaje mira hacia donde apunta la cámara (al entrar gira poco a poco), salvo en la
	-- caminadora o un aparato: ahí lo coloca el servidor.
	if mode ~= "leaving" then
		humanoid.AutoRotate = false
		if not player:GetAttribute("Aparato") then
			local turn = mode == "entering" and rootStartYaw + math.atan2(math.sin(yaw - rootStartYaw), math.cos(yaw - rootStartYaw)) * eased or yaw
			-- Contragolpe de lado: mientras dura, el cuerpo mira al rival (GolpeEmbestida lo pone el servidor), no a la cámara.
			local lunge, punchStart, punchSeconds = character:GetAttribute("GolpeEmbestida"), character:GetAttribute("GolpeInicio"), character:GetAttribute("GolpeDuracion")
			if typeof(lunge) == "Vector3" and lunge.Magnitude > 0.005 and punchStart and punchSeconds
				and workspace:GetServerTimeNow() < punchStart + punchSeconds then
				turn = math.atan2(-lunge.X, -lunge.Z)
			end
			root.CFrame = CFrame.new(position) * CFrame.Angles(0, turn, 0)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local rotation = CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0)
	local function behind(focus, offset)
		-- Cámara detrás del foco, sin atravesar paredes.
		-- Cuerdas, muros invisibles del ring y piezas sin colisión no empujan la cámara contra la cabeza.
		local ignored = { character }
		params.RespectCanCollide = true
		local hit = workspace:Raycast(focus, offset, params)
		for _ = 1, 6 do
			if not hit or (hit.Instance.Transparency < 0.6 and hit.Instance.Name ~= "Cuerda") then break end
			table.insert(ignored, hit.Instance)
			params.FilterDescendantsInstances = ignored
			hit = workspace:Raycast(focus, offset, params)
		end
		params.FilterDescendantsInstances = { character }
		local length = hit and math.max(0.5, (hit.Position - focus).Magnitude - 0.4) or offset.Magnitude
		return CFrame.new(focus + offset.Unit * length) * rotation, CFrame.new(focus)
	end
	local target, focus
	if mode == "leaving" then
		-- Destino: como la cámara normal de Roblox (detrás, a la distancia que tenías antes de entrar).
		target, focus = behind(position + Vector3.new(0, 1.5, 0), rotation * Vector3.new(0, 0, normalDistance))
	else
		target, focus = behind(position + Vector3.new(0, Config.Height, 0), rotation * Vector3.new(Config.Shoulder, 0, distance))
	end
	camera.CFrame = mode == "fight" and target or blendFrom:Lerp(target, eased)
	camera.Focus = focus
	if mode == "leaving" and t >= 1 then
		mode = "normal"
		camera.CameraType = Enum.CameraType.Custom
		hint.Enabled = false
	end
end

-- Después de la cámara de Roblox (2026-12-21): con Shift Lock activado, su cámara vuelve a fijar el mouse en cada
-- cuadro y Ctrl no lograba soltarlo (la cámara «brincaba»). Mientras esta cámara manda, el cursor lo decide Ctrl;
-- en la cámara normal no se toca nada (el Shift Lock funciona igual que siempre) y Ctrl se reinicia.
local function mouseAfterRoblox()
	if mode == "normal" or player:GetAttribute("IntroCamera") then
		freed = false
		return
	end
	if freed then
		Input.MouseBehavior, Input.MouseIconEnabled = Enum.MouseBehavior.Default, true
	end
end

-- Antes del temblor de impacto (Boxer.client lo aplica en Camera + 1).
RunService:BindToRenderStep("FightCamera", Enum.RenderPriority.Camera.Value - 1, step)
RunService:BindToRenderStep("FightCameraCursor", Enum.RenderPriority.Camera.Value + 2, mouseAfterRoblox)
