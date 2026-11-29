-- Cámara de pelea (PC), solo en la zona de box: fija detrás del personaje, el mouse queda centrado y la cámara gira
-- solo con moverlo. El personaje mira hacia donde apunta la cámara. Ctrl suelta el cursor
-- para usar menús (y Ctrl otra vez lo vuelve a fijar). En celular se deja la cámara normal.
-- Fuera de la zona de box vuelve la cámara normal de Roblox (girar con clic derecho).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Camera"))
local Gym = require(ReplicatedStorage.Config:WaitForChild("Gym"))
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Solo con mouse; en táctil puro se conserva la cámara estándar.
if Input.TouchEnabled and not Input.MouseEnabled then return end

local yaw, pitch, distance = 0, math.rad(Config.StartPitch), Config.Distance
local freed, active = false, false
local gameSettings = UserSettings():GetService("UserGameSettings")

-- Menús que necesitan el cursor: creador de apariencia y paneles de minijuego.
local function menuOpen()
	if not player:GetAttribute("AparienciaElegida") then return true end
	local gui = player:FindFirstChild("PlayerGui")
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
local label = Instance.new("TextLabel")
label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(320, 24)
label.BackgroundTransparency, label.TextColor3, label.TextStrokeTransparency = 1, Color3.new(1, 1, 1), 0.4
label.Font, label.TextSize, label.Text = Enum.Font.GothamBold, 14, "Cursor libre · Ctrl para volver a la cámara"
label.Parent = hint
hint.Parent = player:WaitForChild("PlayerGui")

Input.InputBegan:Connect(function(input, processed)
	if Input:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		freed = not freed
	end
end)
Input.InputChanged:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.MouseWheel and not processed and active then
		distance = math.clamp(distance - input.Position.Z * Config.ZoomStep, Config.MinDistance, Config.MaxDistance)
	end
end)

local function step()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- CamaraLibreDebug: solo para capturas de prueba en Studio.
	local alive = root and humanoid and humanoid.Health > 0 and not player:GetAttribute("CamaraLibreDebug")
		and player:GetAttribute("Zona") == Gym.CombatZone
	local locked = alive and not freed and not menuOpen()
	if not alive then
		if active then
			active = false
			camera.CameraType = Enum.CameraType.Custom
			if humanoid then humanoid.AutoRotate = true end
			Input.MouseBehavior, Input.MouseIconEnabled = Enum.MouseBehavior.Default, true
		end
		hint.Enabled = false
		return
	end
	if not active then
		active = true
		local look = camera.CFrame.LookVector
		yaw = math.atan2(-look.X, -look.Z)
		camera.CameraType = Enum.CameraType.Scriptable
	end
	Input.MouseBehavior = locked and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	Input.MouseIconEnabled = not locked
	hint.Enabled = true
	dot.Visible, label.Visible = locked, not locked and freed and not menuOpen()
	if locked then
		local delta = Input:GetMouseDelta()
		local sensitivity = math.rad(Config.DegreesPerPixel) * gameSettings.MouseSensitivity
		yaw -= delta.X * sensitivity
		pitch = math.clamp(pitch + delta.Y * sensitivity, math.rad(Config.MinPitch), math.rad(Config.MaxPitch))
	end
	-- El personaje mira hacia donde apunta la cámara, salvo en la caminadora:
	-- ahí lo coloca el servidor sobre la cinta y la cámara solo gira alrededor.
	humanoid.AutoRotate = false
	local position = root.Position
	if not player:GetAttribute("Caminadora") and not player:GetAttribute("Aparato") then
		root.CFrame = CFrame.new(position) * CFrame.Angles(0, yaw, 0)
	end
	-- Cámara detrás, un poco arriba, sin atravesar paredes.
	local focus = position + Vector3.new(0, Config.Height, 0)
	local rotation = CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0)
	local offset = rotation * Vector3.new(Config.Shoulder, 0, distance)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(focus, offset, params)
	local length = hit and math.max(0.5, (hit.Position - focus).Magnitude - 0.4) or offset.Magnitude
	camera.CFrame = CFrame.new(focus + offset.Unit * length) * rotation
	camera.Focus = CFrame.new(focus)
end

-- Antes del temblor de impacto (Boxer.client lo aplica en Camera + 1).
RunService:BindToRenderStep("FightCamera", Enum.RenderPriority.Camera.Value - 1, step)
