-- Cuerda y pera: clic al ritmo, Q/E nivel, Espacio salir.
-- El servidor valida el entrenamiento; este cliente anima cuerda y pera.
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
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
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

-- Celular: GOLPE hace la repetición, ESQUIVA te baja, − y + cambian ritmo.
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled = "ApparatusButtons", false, false
gui.Parent = player:WaitForChild("PlayerGui")
-- right y bottom = márgenes de la maqueta de celular; nada se encima con GOLPE, BAJAR ni las monedas.
local function levelButton(name, text, right, delta)
	local button = Instance.new("TextButton")
	button.Name, button.Text = name, ""
	button.AnchorPoint, button.Size, button.Position = Vector2.new(1, 1), UDim2.fromOffset(64, 64), UDim2.new(1, -right, 1, -232)
	Kit.Adapt(button, function(_, unit) button.Position = UDim2.new(1, -right * unit, 1, -232 * unit) end)
	button.TextSize = 36
	Kit.Button(button, "Azul", { Round = true, NoHover = true })
	Kit.Sprite(button, text, UDim2.fromScale(0.5, 0.5), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
	button.Activated:Connect(function() Remote:FireServer("Level", delta) end)
	button.Parent = gui
end
levelButton("Bajar", "Menos", 112, -1)
levelButton("Subir", "Mas", 34, 1)
-- En la pera, GOLPE es la mano izquierda y este botón la derecha.
local rightButton = Instance.new("TextButton")
rightButton.Name, rightButton.Text, rightButton.Visible = "ManoDerecha", "DER", false
rightButton.AnchorPoint, rightButton.Size = Vector2.new(1, 1), UDim2.fromOffset(96, 96)
rightButton.TextSize = 24
Kit.Adapt(rightButton, function(_, unit) rightButton.Position = UDim2.new(1, -158 * unit, 1, -126 * unit) end)
Kit.Button(rightButton, "Naranja", { Round = true, NoHover = true })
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
	part.Size = Vector3.new(thickness, thickness, math.max(length + thickness * 0.6, 0.05)) -- se traslapan un poco para no dejar huecos
	part.CFrame = CFrame.lookAt((a + b) / 2, b)
end
local RopeSegments = 16
local function build(kind)
 local set={kind=kind,parts={}}
 if kind=="Cuerda" then
  -- Cuerda real: una curva delgada de RopeSegments tramos que gira, y un mango en cada mano.
  for i=1,RopeSegments do set.parts["tramo"..i]=newPart(Theme.Gym.CuerdaSaltar) end
  for _,side in ipairs({"L","R"}) do
   set.parts["mango"..side]=newPart(Color3.fromRGB(38,38,46))
   set.parts["punta"..side]=newPart(Theme.Gym.CuerdaSaltar)
  end
 end
 return set
end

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
local bumps = {} -- pieza -> hora del último golpe (la pera se mueven un momento)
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
		playAt("Hit", part, 1.6)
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
		-- En el aparato, E cambia el ritmo: se apagan los avisos de otros aparatos.
		ProximityPromptService.Enabled = not on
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
			if kind == "Cuerda" then
				-- La cuerda gira alrededor de la línea entre las manos; pasa por los pies en cada vuelta.
				local start = character:GetAttribute("CuerdaInicio") or now
				local cycle = character:GetAttribute("CuerdaPeriodo") or 1
				local angle = now < start and 0 or (now - start) / cycle * 2 * math.pi
				local up, forward = root.CFrame.UpVector, root.CFrame.LookVector
				local radius = Config.Stations.CuerdaSaltar.RopeRadius
				-- Mangos: salen del puño hacia abajo y un poco hacia afuera; la cuerda nace en la punta.
				local tips = {}
				for side, hand in pairs({ L = a, R = b }) do
					local out = side == "L" and -across or across
					local dir = (-up * 0.85 + out * 0.45 + forward * 0.15).Unit
					local base, tip = hand + dir * 0.15, hand + dir * 0.85
					beam(set.parts["mango" .. side], base, tip, 0.2)
					beam(set.parts["punta" .. side], tip - dir * 0.08, tip + dir * 0.08, 0.26)
					tips[side] = tip + dir * 0.06
				end
				-- Arco: cada punto se aleja del eje entre los mangos según sin(πt) en la dirección que gira,
				-- y se abre un poco hacia los lados para que la cuerda pase holgada por los pies.
				local p0, p1 = tips.L, tips.R
				local swing = -up * math.cos(angle) - forward * math.sin(angle)
				local previous = p0
				for i = 1, RopeSegments do
					local t = i / RopeSegments
					local bulge = math.sin(math.pi * t)
					local point = p0:Lerp(p1, t) + swing * radius * bulge ^ 0.75 + across * (t - 0.5) * 1.2 * bulge
					beam(set.parts["tramo" .. i], previous, point, 0.07)
					previous = point
				end

			end
		end
		if character then watchHits(other, character) end
	end
	for character in pairs(props) do
		if not seen[character] then clear(character) end
	end
	-- Pera: rebota al ritmo que marca el servidor; solo hay equipo de boxeo.
	local gym = workspace:FindFirstChild("GymFromRepo")
	if gym then
		for _, model in ipairs(gym:GetChildren()) do
			local kind = model:GetAttribute("StationType")
			if kind == "Pera" then
				local part = model:FindFirstChild("Pera")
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

					end
				end
			end
		end
	end
end)
