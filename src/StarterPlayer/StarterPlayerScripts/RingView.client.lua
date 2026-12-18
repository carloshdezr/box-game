-- Vista despejada en el ring (solo en esta pantalla, PC y celular):
--  · Lo que se cruza entre la cámara y el boxeador que se mira (el poste de la esquina, una cuerda) se vuelve
--    translúcido: así nunca tapa la pelea ni el festejo del ganador.
--  · Celular: al colocarte el servidor en tu esquina, la cámara gira para mirar al rival (en PC lo hace FightCamera).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local FADED, SPEED = 0.82, 6 -- transparencia de lo que estorba y cuánto cambia por segundo
local NEAR = 4 -- todo lo suelto a esta distancia de la cámara también se aclara
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local faded = {}

-- A distancia los bancos ocultan los zapatos y las manos ocupan pocos píxeles.
-- Conservamos la silueta, ropa y cabeza. El streaming trae el modelo completo.
local distant = setmetatable({}, { __mode = "k" })
local small = { LeftFoot=true, RightFoot=true, LeftHand=true, RightHand=true }
task.spawn(function()
	while script.Parent do
		local limit = UserInputService.TouchEnabled and 54 or 85
		for _, model in CollectionService:GetTagged("GradaEstatica") do
			local torso = model:FindFirstChild("UpperTorso")
			if not torso then continue end
			local far = (torso.Position - camera.CFrame.Position).Magnitude > limit
			if far == distant[model] then continue end
			distant[model] = far
			for _, p in model:GetChildren() do
				if small[p.Name] then p.LocalTransparencyModifier = far and 1 or 0 end
			end
		end
		task.wait(.5)
	end
end)

local function myRing()
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		if ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId then return ring end
	end
end

-- A quién se mira: al ganador durante su festejo; si no, a tu boxeador.
local function subject(ring)
	local own = player.Character
	if ring and ring:GetAttribute("Estado") == "Resultado" and workspace:GetServerTimeNow() < (ring:GetAttribute("FestejoHasta") or 0) then
		local fighters = ring:FindFirstChild("Peleadores")
		local list = fighters and fighters:GetChildren() or {}
		for _, other in ipairs(Players:GetPlayers()) do table.insert(list, other.Character) end
		for _, character in ipairs(list) do
			if character:GetAttribute("FestejoVictoria") then return character end
		end
	end
	return own
end

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function obstacles(character)
	local seen = {}
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return seen end
	params.FilterDescendantsInstances = { character }
	local from, to = camera.CFrame.Position, root.Position + Vector3.new(0, 1, 0)
	local length = (to - from).Magnitude - 1.2
	if length < 1 or length > 40 then return seen end
	local parts = workspace:GetPartBoundsInBox(CFrame.lookAt(from, to) * CFrame.new(0, 0, -length / 2), Vector3.new(3.4, 3.4, length), params)
	-- Y lo que queda pegado a la cámara aunque no esté justo enmedio (el foco del poste se veía enorme).
	for _, part in ipairs(workspace:GetPartBoundsInRadius(from, NEAR, params)) do table.insert(parts, part) end
	for _, part in ipairs(parts) do
		-- Ni personas ni superficies grandes (lona, piso, paredes): solo postes, cuerdas, esquineros y barandales.
		local model = part:FindFirstAncestorOfClass("Model")
		local big = math.min(math.max(part.Size.X, part.Size.Y), math.max(part.Size.Y, part.Size.Z), math.max(part.Size.X, part.Size.Z)) > 8
		if not big and not (model and model:FindFirstChildOfClass("Humanoid")) then
			seen[part] = true
			-- El esquinero se aclara completo, no solo el cojín que estorba.
			if part.Parent and part.Parent.Name == "Esquinero" then
				for _, piece in ipairs(part.Parent:GetChildren()) do seen[piece] = true end
			end
		end
	end
	return seen
end

local lastPosition
local function faceRival(root)
	local position = root.Position * Vector3.new(1, 0, 1)
	local moved = not lastPosition or (position - lastPosition).Magnitude > 5
	lastPosition = position
	if not moved or not (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) then return end
	local look = (root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
	local focus = root.Position + Vector3.new(0, 1.5, 0)
	local distance = math.clamp((camera.CFrame.Position - camera.Focus.Position).Magnitude, 8, 13)
	camera.CFrame = CFrame.lookAt(focus - look * distance + Vector3.new(0, distance * 0.32, 0), focus)
end

-- Después de la cámara normal, la de pelea (Camera - 1) y la del festejo (Camera + 20).
local seen, elapsed = {}, 0
RunService:BindToRenderStep("VistaRing", Enum.RenderPriority.Camera.Value + 25, function(dt)
	local fighting = player:GetAttribute("EnPelea")
	local ring = fighting and myRing()
	elapsed += dt
	if player:GetAttribute("IntroCamera") then
		table.clear(seen)
	elseif elapsed >= (fighting and 1/30 or 1/20) then
		elapsed = 0
		seen = obstacles(subject(ring))
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if ring and root and camera.CameraType == Enum.CameraType.Custom then faceRival(root) end
	end
	if not ring then lastPosition = nil end
	for part in pairs(seen) do faded[part] = true end
	for part in pairs(faded) do
		local goal = seen[part] and (part.Material == Enum.Material.Neon and 1 or FADED) or 0
		local now = part.LocalTransparencyModifier
		part.LocalTransparencyModifier = now + math.clamp(goal - now, -SPEED * dt, SPEED * dt)
		if not part.Parent or (goal == 0 and part.LocalTransparencyModifier <= 0) then faded[part] = nil end
	end
end)
