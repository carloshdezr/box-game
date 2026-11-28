-- Caminadora (Fase 3B), lado del cliente: cinta que corre, sonido, HUD de tramo y posición,
-- y envío de "estoy corriendo" (W o joystick hacia adelante). El servidor decide todo lo demás.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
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
	machines[model] = { model = model, belt = belt, stripes = stripes, offset = 0, motor = motor, beep = beep }
	model:GetAttributeChangedSignal("TramoCinta"):Connect(function()
		if model:GetAttribute("TramoCinta") then beep:Play() end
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

---------------------------------------------------------------- HUD del corredor
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled = "TreadmillHUD", false, false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 44), UDim2.fromOffset(340, 92)
panel.BackgroundColor3, panel.BackgroundTransparency, panel.BorderSizePixel = Theme.Background, 0.15, 0
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius, corner.Parent = UDim.new(0, Theme.CornerRadius), panel
local title = Instance.new("TextLabel")
title.Position, title.Size, title.BackgroundTransparency = UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 28), 1
title.Font, title.TextSize, title.TextColor3, title.TextXAlignment = Theme.TitleFont, 22, Theme.Accent, Enum.TextXAlignment.Left
title.Parent = panel
local nextLabel = Instance.new("TextLabel")
nextLabel.Position, nextLabel.Size, nextLabel.BackgroundTransparency = UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 28), 1
nextLabel.Font, nextLabel.TextSize, nextLabel.TextColor3, nextLabel.TextXAlignment = Theme.Font, 14, Theme.Text, Enum.TextXAlignment.Right
nextLabel.Parent = panel
-- Barra de posición: izquierda = frente de la cinta, derecha = borde (rojo).
local track = Instance.new("Frame")
track.Position, track.Size, track.BorderSizePixel = UDim2.fromOffset(12, 40), UDim2.new(1, -24, 0, 14), 0
track.BackgroundColor3, track.Parent = Theme.Muted, panel
local danger = Instance.new("Frame")
danger.AnchorPoint, danger.Position, danger.Size = Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.22, 1)
danger.BackgroundColor3, danger.BorderSizePixel, danger.Parent = Theme.Warning, 0, track
local marker = Instance.new("Frame")
marker.AnchorPoint, marker.Size, marker.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.fromOffset(10, 22), 0
marker.BackgroundColor3, marker.Parent = Theme.Text, track
local help = Instance.new("TextLabel")
help.Position, help.Size, help.BackgroundTransparency = UDim2.fromOffset(12, 62), UDim2.new(1, -24, 0, 24), 1
help.Font, help.TextSize, help.TextColor3 = Theme.Font, 14, Theme.Text
help.Text = Input.TouchEnabled and "Joystick adelante: correr · ESQUIVA: bajarte" or "Mantén W para correr · Espacio: bajarte"
help.Parent = panel

---------------------------------------------------------------- entrada
-- "Corriendo" = W o flecha arriba; en celular o mando, empujar el joystick hacia adelante
-- (respecto a la cámara). No se usa el PlayerModule: en este lugar no está en PlayerScripts.
local function forwardHeld()
	if Input:GetFocusedTextBox() then return false end
	if Input:IsKeyDown(Enum.KeyCode.W) or Input:IsKeyDown(Enum.KeyCode.Up) then return true end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local move = humanoid and humanoid.MoveDirection * Vector3.new(1, 0, 1) or Vector3.zero
	if move.Magnitude < 0.4 then return false end
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	return look.Magnitude > 0.01 and move.Unit:Dot(look.Unit) > 0.5
end
local sentRunning = false
-- En la caminadora, Espacio (o ESQUIVA en celular, que también usa Espacio/ButtonA) te baja.
ContextActionService:BindActionAtPriority("TreadmillLeave", function(_, state)
	if not player:GetAttribute("Caminadora") then return Enum.ContextActionResult.Pass end
	if state == Enum.UserInputState.Begin then Remote:FireServer("Leave") end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.Default.Value + 60, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
-- El botón táctil ESQUIVA no pasa por Espacio: también baja de la caminadora.
task.spawn(function()
	local controlsGui = player.PlayerGui:WaitForChild("BoxerControls", 20)
	local dodge = controlsGui and controlsGui:WaitForChild("Esquivar", 5)
	if dodge then
		dodge.Activated:Connect(function()
			if player:GetAttribute("Caminadora") then Remote:FireServer("Leave") end
		end)
	end
end)

---------------------------------------------------------------- ciclo
RunService.RenderStepped:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	-- Cintas: las rayas avanzan hacia atrás a la velocidad del tramo (solo visual).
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
	-- Corredor local
	local stationId = player:GetAttribute("Caminadora")
	local gym = workspace:FindFirstChild("GymFromRepo")
	local model = stationId and gym and gym:FindFirstChild(stationId)
	gui.Enabled = model ~= nil
	local running = false
	if model then
		running = forwardHeld()
		local segment = Config.Segments[model:GetAttribute("TramoCinta") or ""]
		local nextSegment = Config.Segments[model:GetAttribute("SiguienteTramo") or ""]
		local ends = model:GetAttribute("TramoFin")
		title.Text = segment and segment.Label or "¡CUIDADO!"
		title.TextColor3 = model:GetAttribute("TramoCinta") == "Sprint" and Theme.Warning or Theme.Accent
		nextLabel.Text = (nextSegment and ends) and string.format("Luego %s en %d s", nextSegment.Label, math.max(0, math.ceil(ends - now))) or ""
		local character = player.Character
		local u = character and character:GetAttribute("CintaPos") or Config.StartPosition
		marker.Position = UDim2.fromScale(math.clamp(u / Config.EdgePosition, 0, 1), 0.5)
		danger.Size = UDim2.fromScale(1 - (Config.EdgePosition - 1.6) / Config.EdgePosition, 1)
	end
	if running ~= sentRunning then
		sentRunning = running
		Remote:FireServer("Run", running)
	end
end)
