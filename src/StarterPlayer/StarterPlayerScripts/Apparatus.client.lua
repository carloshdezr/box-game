-- Aparatos de repetición con ritmo (Fase 3C), lado del cliente: clic = repetición o salto,
-- Q/E = peso o velocidad, Espacio = bajarte; dibuja la barra, las mancuernas y la cuerda en las
-- manos de cada jugador. El servidor decide si la repetición sale bien y lo que se gana.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local Training = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Training"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ApparatusInput")
local Config = Training.Apparatus
local player = Players.LocalPlayer

local function onApparatus()
	return player:GetAttribute("Aparato") ~= nil
end
local function action()
	Remote:FireServer("Action", workspace:GetServerTimeNow())
end

---------------------------------------------------------------- entrada
Input.InputBegan:Connect(function(input, processed)
	if processed or not onApparatus() or Input:GetFocusedTextBox() then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then action() end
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
task.spawn(function()
	local controls = player.PlayerGui:WaitForChild("BoxerControls", 20)
	if not controls then return end
	local hit, dodge = controls:WaitForChild("Golpear", 5), controls:WaitForChild("Esquivar", 5)
	if hit then hit.Activated:Connect(function() if onApparatus() then action() end end) end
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
	end
	return set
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
			end
		end
	end
	for character in pairs(props) do
		if not seen[character] then clear(character) end
	end
end)
