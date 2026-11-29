-- Aparatos de repetición con ritmo (Fase 3C) y pera, lado del cliente: clic = repetición o salto
-- (en la pera, clic izquierdo = mano izquierda y clic derecho = mano derecha), Q/E = peso o velocidad,
-- Espacio = bajarte; dibuja la barra, las mancuernas, la cuerda y el mazo en las manos de cada jugador,
-- hace rebotar la pera y suena el golpe. El servidor decide si la repetición sale bien y lo que se gana.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local Training = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Training"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Combat = require(ReplicatedStorage.Config:WaitForChild("Combat"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ApparatusInput")
local Config = Training.Apparatus
local player = Players.LocalPlayer

local function onApparatus()
	return player:GetAttribute("Aparato") ~= nil
end
local function stationKind(stationId)
	local gym = workspace:FindFirstChild("GymFromRepo")
	local model = stationId and gym and gym:FindFirstChild(stationId)
	return model and model:GetAttribute("StationType"), model
end
local function onSpeedBag()
	return stationKind(player:GetAttribute("Aparato")) == "Pera"
end
local function action(hand)
	Remote:FireServer("Action", workspace:GetServerTimeNow(), hand)
end

---------------------------------------------------------------- entrada
Input.InputBegan:Connect(function(input, processed)
	if processed or not onApparatus() or Input:GetFocusedTextBox() then return end
	local pera = onSpeedBag()
	-- En la pera: clic izquierdo = mano izquierda, clic derecho = mano derecha (solo aquí).
	if input.UserInputType == Enum.UserInputType.MouseButton1 then action(pera and "Izq" or nil)
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 and pera then action("Der") end
end)
ContextActionService:BindActionAtPriority("ApparatusKeys", function(_, state, input)
	if not onApparatus() then return Enum.ContextActionResult.Pass end
	if state == Enum.UserInputState.Begin then
		if input.KeyCode == Enum.KeyCode.Q then Remote:FireServer("Level", -1)
		elseif input.KeyCode == Enum.KeyCode.E then Remote:FireServer("Level", 1)
		else Remote:FireServer("Leave") end
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.Default.Value + 61,
	Enum.KeyCode.Q, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

-- Celular: GOLPE hace la repetición, ESQUIVA te baja, − y + cambian peso o velocidad.
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled = "ApparatusButtons", false, false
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
-- En la pera, GOLPE es la mano izquierda y este botón la derecha.
local rightButton = Instance.new("TextButton")
rightButton.Name, rightButton.Text, rightButton.Visible = "ManoDerecha", "DER", false
rightButton.AnchorPoint, rightButton.Size, rightButton.Position = Vector2.new(1, 1), UDim2.fromOffset(96, 96), UDim2.new(1, -24, 1, -250)
rightButton.BackgroundColor3, rightButton.BackgroundTransparency = Theme.Gym.Pera, 0.15
rightButton.TextColor3, rightButton.Font, rightButton.TextSize = Theme.Text, Theme.TitleFont, 20
local rightCorner = Instance.new("UICorner")
rightCorner.CornerRadius, rightCorner.Parent = UDim.new(1, 0), rightButton
rightButton.Activated:Connect(function() if onSpeedBag() then action("Der") end end)
rightButton.Parent = gui
task.spawn(function()
	local controls = player.PlayerGui:WaitForChild("BoxerControls", 20)
	if not controls then return end
	local hit, dodge = controls:WaitForChild("Golpear", 5), controls:WaitForChild("Esquivar", 5)
	if hit then hit.Activated:Connect(function() if onApparatus() then action(onSpeedBag() and "Izq" or nil) end end) end
	if dodge then dodge.Activated:Connect(function() if onApparatus() then Remote:FireServer("Leave") end end) end
end)

---------------------------------------------------------------- objetos en las manos (solo visual)
local props = {}
local folder = Instance.new("Folder")
folder.Name = "AparatosVisuales"
folder.Parent = workspace
local function newPart(color, shape)
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material, part.Color = Enum.Material.SmoothPlastic, color
	if shape then part.Shape = shape end
	part.Parent = folder
	return part
end
local function beam(part, a, b, thickness)
	local length = (b - a).Magnitude
	part.Size = Vector3.new(thickness, thickness, math.max(length, 0.05))
	part.CFrame = CFrame.lookAt((a + b) / 2, b)
end
local function build(kind)
	local set = { kind = kind, parts = {} }
	if kind == "Barra" then
		set.parts.bar = newPart(Theme.Gym.Trim)
		set.parts.left = newPart(Theme.Gym.Banca)
		set.parts.right = newPart(Theme.Gym.Banca)
	elseif kind == "Mancuernas" then
		set.parts.left = newPart(Theme.Gym.Trim)
		set.parts.right = newPart(Theme.Gym.Trim)
	elseif kind == "Cuerda" then
		set.parts.sideL = newPart(Theme.Gym.CuerdaSaltar)
		set.parts.bottom = newPart(Theme.Gym.CuerdaSaltar)
		set.parts.sideR = newPart(Theme.Gym.CuerdaSaltar)
	elseif kind == "Mazo" then
		set.parts.handle = newPart(Theme.Gym.Trim)
		set.parts.head = newPart(Theme.Gym.Metal)
		set.parts.head.Material = Enum.Material.Metal
	end
	return set
end

---------------------------------------------------------------- golpes que suenan (pera, llanta)
local sounds = {}
for name, id in pairs({ Hit = Combat.Sounds.Hit, Heavy = Combat.Sounds.Heavy }) do
	local sound = Instance.new("Sound")
	sound.SoundId, sound.Volume = id, name == "Hit" and 0.5 or 0.7
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 6, 60
	sounds[name] = sound
end
local function playAt(name, part, pitch)
	local sound = sounds[name]:Clone()
	sound.PlaybackSpeed = pitch * (0.95 + math.random() * 0.1)
	sound.Parent = part
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
end
local bumps = {} -- pieza -> hora del último golpe (la pera o la llanta se mueven un momento)
local rest = {}
local lastAnim = {}
local function watchHits(other, character)
	local started = character:GetAttribute("AparatoAnimInicio")
	if not started or lastAnim[character] == started then return end
	lastAnim[character] = started
	local kind, model = stationKind(other:GetAttribute("Aparato"))
	local definition = kind and Config.Stations[kind]
	local anim = character:GetAttribute("AparatoAnim")
	if not definition or not definition.HitPart or not model then return end
	local isHit = anim == definition.Rep or (definition.Hits and (anim == definition.Hits.Izq or anim == definition.Hits.Der))
	if not isHit then return end
	local part = model:FindFirstChild(definition.HitPart)
	local delay = (character:GetAttribute("AparatoAnimDuracion") or 1) * definition.HitFraction
	task.delay(math.max(0, started + delay - workspace:GetServerTimeNow()), function()
		if not part or not part.Parent then return end
		bumps[part] = os.clock()
		if kind == "Llanta" then playAt("Heavy", part, 0.7) else playAt("Hit", part, 1.6) end
	end)
end
local function clear(character)
	local set = props[character]
	if set then for _, part in pairs(set.parts) do part:Destroy() end end
	props[character] = nil
end

local wasOn = false
RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	local on = onApparatus()
	if on ~= wasOn then
		wasOn = on
		gui.Enabled = on and Input.TouchEnabled
		rightButton.Visible = on and onSpeedBag()
		-- En el aparato, E cambia el peso: se apagan los avisos de otros aparatos.
		if not player:GetAttribute("Caminadora") then ProximityPromptService.Enabled = not on end
	end
	-- Personajes con objeto de aparato
	local seen = {}
	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local kind = character and character:GetAttribute("PropAparato")
		local left = character and character:FindFirstChild("LeftHand")
		local right = character and character:FindFirstChild("RightHand")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if kind and left and right and root then
			seen[character] = true
			local set = props[character]
			if not set or set.kind ~= kind then
				clear(character)
				set = build(kind)
				props[character] = set
			end
			local a, b = left.Position, right.Position
			local across = (b - a).Magnitude > 0.05 and (b - a).Unit or root.CFrame.RightVector
			if kind == "Barra" then
				local mid = (a + b) / 2
				local half = (b - a).Magnitude / 2 + 1.6
				beam(set.parts.bar, mid - across * half, mid + across * half, 0.25)
				for side, part in pairs({ [-1] = set.parts.left, [1] = set.parts.right }) do
					local at = mid + across * (half - 0.5) * side
					part.Size = Vector3.new(1.5, 1.5, 0.35)
					part.CFrame = CFrame.lookAt(at, at + across)
				end
			elseif kind == "Mancuernas" then
				for hand, part in pairs({ [left] = set.parts.left, [right] = set.parts.right }) do
					part.Size = Vector3.new(0.75, 0.75, 1.4) -- más grande que el guante para que se vea
					part.CFrame = CFrame.lookAt(hand.Position, hand.Position + across)
				end
			elseif kind == "Cuerda" then
				-- La cuerda gira alrededor de la línea entre las manos; pasa por los pies en cada vuelta.
				local start = character:GetAttribute("CuerdaInicio") or now
				local cycle = character:GetAttribute("CuerdaPeriodo") or 1
				local angle = now < start and 0 or (now - start) / cycle * 2 * math.pi
				local up, forward = root.CFrame.UpVector, root.CFrame.LookVector
				local radius = Config.Stations.CuerdaSaltar.RopeRadius
				local offset = (-up * math.cos(angle) - forward * math.sin(angle)) * radius
				local bottomL, bottomR = a + offset - across * 0.2, b + offset + across * 0.2
				beam(set.parts.sideL, a, bottomL, 0.1)
				beam(set.parts.bottom, bottomL, bottomR, 0.1)
				beam(set.parts.sideR, b, bottomR, 0.1)
			elseif kind == "Mazo" then
				-- El mango sigue la línea de los antebrazos y sale de las manos; la cabeza va al final.
				local lowerL, lowerR = character:FindFirstChild("LeftLowerArm"), character:FindFirstChild("RightLowerArm")
				local mid = (a + b) / 2
				local elbows = lowerL and lowerR and (lowerL.Position + lowerR.Position) / 2 or (mid - root.CFrame.LookVector)
				local forearm = (mid - elbows).Magnitude > 0.05 and (mid - elbows).Unit or root.CFrame.LookVector
				-- Con los brazos hacia abajo, el mazo se inclina hacia adelante (hacia la llanta).
				local direction = (forearm + root.CFrame.LookVector * 1.2 * math.max(0, -forearm.Y)).Unit
				local tip = mid + direction * 3
				-- La cabeza del mazo no atraviesa la llanta: queda apoyada encima.
				local _, model = stationKind(other:GetAttribute("Aparato"))
				local tire = model and model:FindFirstChild("Llanta")
				if tire then
					local top = tire.Position.Y + tire.Size.X / 2 + 0.42
					local flat = (tip - tire.Position) * Vector3.new(1, 0, 1)
					if flat.Magnitude < tire.Size.Y / 2 + 0.3 and tip.Y < top then tip = Vector3.new(tip.X, top, tip.Z) end
					direction = (tip - mid).Unit
				end
				beam(set.parts.handle, mid - direction * 0.4, tip, 0.3)
				set.parts.head.Size = Vector3.new(1.6, 0.85, 0.85)
				set.parts.head.CFrame = CFrame.lookAt(tip, tip + direction) -- la cabeza queda atravesada al mango
			end
		end
		if character then watchHits(other, character) end
	end
	for character in pairs(props) do
		if not seen[character] then clear(character) end
	end
	-- Pera: rebota al ritmo que marca el servidor; la llanta da un salto corto con cada mazazo.
	local gym = workspace:FindFirstChild("GymFromRepo")
	if gym then
		for _, model in ipairs(gym:GetChildren()) do
			local kind = model:GetAttribute("StationType")
			if kind == "Pera" or kind == "Llanta" then
				local part = model:FindFirstChild(kind == "Pera" and "Pera" or "Llanta")
				if part then
					rest[part] = rest[part] or part.CFrame
					local start, cycle = model:GetAttribute("RitmoInicio"), model:GetAttribute("RitmoPeriodo")
					if kind == "Pera" then
						-- Va hacia la tabla y regresa en cada rebote; más fuerte justo después de un golpe.
						local swing = 0
						if start and cycle and now > start then
							local phase = ((now - start) / cycle) % 1
							local hit = bumps[part] and math.clamp(1 - (os.clock() - bumps[part]) / 0.5, 0, 1) or 0
							swing = math.sin(phase * math.pi) * (0.25 + 0.45 * hit)
						end
						local top = part.Size.Y / 2
						part.CFrame = rest[part] * CFrame.new(0, top, 0) * CFrame.Angles(math.rad(swing * 55), 0, 0) * CFrame.new(0, -top, 0)
					else
						local lift = 0
						local t = bumps[part] and os.clock() - bumps[part]
						if t and t < 0.35 then lift = math.sin(t / 0.35 * math.pi) * 0.25 * (1 - t / 0.35) end
						part.CFrame = rest[part] + Vector3.new(0, lift, 0)
					end
				end
			end
		end
	end
end)
