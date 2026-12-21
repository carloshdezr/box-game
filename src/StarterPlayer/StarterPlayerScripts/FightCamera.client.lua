-- Cámara de pelea (PC), solo en la zona de box: fija detrás del personaje, el mouse queda centrado y la cámara gira
-- solo con moverlo. El personaje mira hacia donde apunta la cámara. Ctrl suelta el cursor
-- para usar menús (y Ctrl otra vez lo vuelve a fijar). En celular se deja la cámara normal.
-- Fuera de la zona de box vuelve la cámara normal de Roblox (girar con clic derecho).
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

-- Solo con mouse; en táctil puro se conserva la cámara estándar.
if Input.TouchEnabled and not Input.MouseEnabled then return end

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

Input.InputBegan:Connect(function(input, processed)
	if Input:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		freed = not freed
	end
end)
Input.InputChanged:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.MouseWheel and not processed and mode ~= "normal" then
		distance = math.clamp(distance - input.Position.Z * Config.ZoomStep, Config.MinDistance, Config.MaxDistance)
	end
end)

local lastPosition -- nil = recién colocado por el servidor (presentación, viaje)
local function step()
	local character = player.Character
	if player:GetAttribute("IntroCamera") then lastPosition=nil hint.Enabled=false Input.MouseBehavior=Enum.MouseBehavior.Default Input.MouseIconEnabled=true return end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- CamaraLibreDebug: solo para capturas de prueba en Studio.
	local alive = root and humanoid and humanoid.Health > 0 and not player:GetAttribute("CamaraLibreDebug")
	local wantFight = alive and player:GetAttribute("Zona") == Gym.CombatZone
	local now = os.clock()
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

-- Antes del temblor de impacto (Boxer.client lo aplica en Camera + 1).
RunService:BindToRenderStep("FightCamera", Enum.RenderPriority.Camera.Value - 1, step)
