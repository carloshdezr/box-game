-- Caminadora (Fase 3B), lado del cliente: cinta que corre, sonido, Q/E (o − y + en celular)
-- para la velocidad y aviso de "estoy corriendo" (W o joystick hacia adelante).
-- La velocidad solo se ve en el letrero de la consola. El servidor decide todo lo demás.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local Training = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Training"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TreadmillInput")
local Config = Training.Treadmill
local player = Players.LocalPlayer

---------------------------------------------------------------- máquinas visibles
local machines = {}
local function addMachine(model)
	if machines[model] or model:GetAttribute("StationType") ~= "Caminadora" then return end
	local belt = model:WaitForChild("Cinta", 10)
	if not belt then return end
	local stripes = {}
	for _, part in ipairs(model:GetChildren()) do
		if part.Name == "Raya" then table.insert(stripes, part) end
	end
	local motor = Instance.new("Sound")
	motor.SoundId, motor.Looped, motor.Volume = Config.Sounds.Motor, true, 0.35
	motor.RollOffMinDistance, motor.RollOffMaxDistance = 6, 50
	motor.Parent = belt
	local beep = Instance.new("Sound")
	beep.SoundId, beep.Volume, beep.Parent = Config.Sounds.Beep, 0.6, belt
	machines[model] = { model = model, belt = belt, stripes = stripes, offset = 0, motor = motor }
	-- Pitido al cambiar de nivel, como una caminadora de gym.
	model:GetAttributeChangedSignal("NivelCinta"):Connect(function()
		if model:GetAttribute("NivelCinta") then beep:Play() end
	end)
end
local function scan()
	local gym = workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	for _, model in ipairs(gym:GetChildren()) do
		if model:IsA("Model") then task.spawn(addMachine, model) end
	end
end
scan()
workspace.ChildAdded:Connect(function(child) if child.Name == "GymFromRepo" then task.wait(1) scan() end end)

---------------------------------------------------------------- entrada
local function onTreadmill()
	return player:GetAttribute("Caminadora") ~= nil
end
-- "Corriendo" = W o flecha arriba; en celular o mando, el joystick hacia adelante del personaje.
-- No se usa el PlayerModule: en este lugar no está en PlayerScripts.
local function forwardHeld()
	if Input:GetFocusedTextBox() then return false end
	if Input:IsKeyDown(Enum.KeyCode.W) or Input:IsKeyDown(Enum.KeyCode.Up) then return true end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local move = humanoid and humanoid.MoveDirection * Vector3.new(1, 0, 1) or Vector3.zero
	if not root or move.Magnitude < 0.4 then return false end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	return look.Magnitude > 0.01 and move.Unit:Dot(look.Unit) > 0.5
end

-- Q baja y E sube la velocidad. Espacio te baja de la cinta. Solo mientras estás en la caminadora.
ContextActionService:BindActionAtPriority("TreadmillKeys", function(_, state, input)
	if not onTreadmill() then return Enum.ContextActionResult.Pass end
	if state == Enum.UserInputState.Begin then
		if input.KeyCode == Enum.KeyCode.Q then Remote:FireServer("Level", -1)
		elseif input.KeyCode == Enum.KeyCode.E then Remote:FireServer("Level", 1)
		else Remote:FireServer("Leave") end
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.Default.Value + 60,
	Enum.KeyCode.Q, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

-- Celular: botones − y + junto a los de boxeo. ESQUIVA te baja.
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled = "TreadmillButtons", false, false
gui.Parent = player:WaitForChild("PlayerGui")
local function levelButton(name, text, x, delta)
	local button = Instance.new("TextButton")
	button.Name, button.Text = name, text
	button.AnchorPoint, button.Size, button.Position = Vector2.new(1, 1), UDim2.fromOffset(62, 62), UDim2.new(1, x, 1, -150)
	button.BackgroundColor3, button.BackgroundTransparency = Theme.Background, 0.15
	button.TextColor3, button.Font, button.TextSize = Theme.Text, Theme.TitleFont, 34
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(1, 0), button
	button.Activated:Connect(function() Remote:FireServer("Level", delta) end)
	button.Parent = gui
end
levelButton("Bajar", "−", -132, -1)
levelButton("Subir", "+", -40, 1)
task.spawn(function()
	local controlsGui = player.PlayerGui:WaitForChild("BoxerControls", 20)
	local dodge = controlsGui and controlsGui:WaitForChild("Esquivar", 5)
	if dodge then
		dodge.Activated:Connect(function()
			if onTreadmill() then Remote:FireServer("Leave") end
		end)
	end
end)

---------------------------------------------------------------- ciclo
local sentRunning, wasOn = false, false
RunService.RenderStepped:Connect(function(dt)
	-- Cintas: las rayas avanzan hacia atrás a la velocidad elegida (solo visual).
	for model, machine in pairs(machines) do
		if not model.Parent then
			machines[model] = nil
		else
			local speed = model:GetAttribute("VelocidadCinta") or 0
			if speed > 0 then
				machine.offset = (machine.offset + speed * dt) % Config.BeltLength
				local belt = machine.belt
				local count = #machine.stripes
				for i, stripe in ipairs(machine.stripes) do
					local z = ((i - 1) * Config.BeltLength / count + machine.offset) % Config.BeltLength - Config.BeltLength / 2
					stripe.CFrame = CFrame.new(belt.Position.X, stripe.Position.Y, belt.Position.Z + z)
				end
				if not machine.motor.IsPlaying then machine.motor:Play() end
				machine.motor.PlaybackSpeed = 0.7 + speed / 25
			elseif machine.motor.IsPlaying then
				machine.motor:Stop()
			end
		end
	end
	local on = onTreadmill()
	if on ~= wasOn then
		wasOn = on
		gui.Enabled = on and Input.TouchEnabled
		-- En la cinta, E sube la velocidad: se apagan los avisos de otros aparatos.
		ProximityPromptService.Enabled = not on
	end
	local running = on and forwardHeld()
	if running ~= sentRunning then
		sentRunning = running
		Remote:FireServer("Run", running)
	end
end)
