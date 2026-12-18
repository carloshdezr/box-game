-- Festejos (emotes, 2026-12-10). Config/Cosmetics → Emotes.
--  · Lobby/gym: la tecla G (o el botón en celular) hace tu festejo equipado. Moverte lo corta.
--  · Victoria: al terminar una pelea el servidor marca el festejo del ganador (FestejoVictoria) y la cámara de los que
--    estaban en esa pelea lo enfoca de frente mientras dura. La animación la pone Boxer.client (modo según Festejo).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")

local Cosmetics = require(ReplicatedStorage.Config:WaitForChild("Cosmetics"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Festejo")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ¿Se puede festejar aquí? Fuera de la zona de box, sin pelea y sin aparato (el servidor lo vuelve a revisar).
local function canEmote()
	local character = player.Character
	return character ~= nil and player:GetAttribute("Zona") ~= "Box" and not player:GetAttribute("EnPelea")
		and not character:GetAttribute("EnPelea") and not player:GetAttribute("TrainingStation")
end

local function request()
	if canEmote() then Remote:FireServer("Festejar") end
end

Input.InputBegan:Connect(function(input, processed)
	if processed or input.KeyCode ~= Cosmetics.EmoteKey then return end
	request()
end)

-- Botón en celular (a la izquierda del de saltar), solo donde se puede festejar.
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Festejo", false, 5
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Name, button.Text, button.AnchorPoint = "BotonFestejo", "", Vector2.new(1, 1)
-- Reservar la columna derecha para Tienda / Torneos en pantallas cortas.
Kit.Adapt(button, function(phone, unit)
	local size = phone and 72 or 68
	button.Size = UDim2.fromOffset(size, size)
	button.Position = UDim2.new(1, -math.max(112, (phone and 158 or 270) * unit), 1, -32)
end)
button.Visible, button.Parent = false, gui
Kit.Button(button, "Oro", { Round = true, NoHover = true })
Kit.Sprite(button, "Trofeo", UDim2.fromScale(0.58, 0.58), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
button.Activated:Connect(request)

-- Moverte corta el festejo del lobby (el servidor no lo corta solo: no sabe si quieres seguir).
local wasActive = false
RunService.Heartbeat:Connect(function()
	button.Visible = Input.TouchEnabled and canEmote()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local active = not character:GetAttribute("PoseEntrada") and character:GetAttribute("Festejo") ~= nil and not character:GetAttribute("FestejoVictoria")
		and workspace:GetServerTimeNow() < (character:GetAttribute("FestejoHasta") or 0)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if active and humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
		if wasActive then Remote:FireServer("Parar") end
		active = false
	end
	wasActive = active
end)

---------------------------------------------------------------- cámara del festejo de victoria
local watching = nil
local function focus(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	local started, untilTime = character:GetAttribute("FestejoInicio"), character:GetAttribute("FestejoHasta")
	if not root or not started or not untilTime then return end
	-- Solo quien estaba en esa pelea (el ganador o su rival).
	local mine = player.Character
	if character ~= mine and not (mine and (mine:GetAttribute("EnPelea") or player:GetAttribute("EnPelea"))) then return end
	local C = Cosmetics.EmoteCamera
	local emote = Cosmetics.EmoteOf(character:GetAttribute("Festejo"))
	local distance = (emote and emote.CameraDistance) or C.Distance
	-- Sigue a la cadera (los festejos épicos saltan, giran y se mueven), suavizada para que no tiemble.
	local hips = character:FindFirstChild("LowerTorso") or root
	local followed = hips.Position
	local token = {}
	watching = token
	RunService:UnbindFromRenderStep("Festejo")
	RunService:BindToRenderStep("Festejo", Enum.RenderPriority.Camera.Value + 20, function()
		local now = workspace:GetServerTimeNow()
		if watching ~= token or not root.Parent or now >= untilTime + C.BlendSeconds then
			RunService:UnbindFromRenderStep("Festejo")
			if watching == token then watching = nil end
			return
		end
		-- Entra y sale mezclándose con la cámara normal; gira despacio alrededor del ganador, de frente.
		local t = now - started
		local w = math.clamp(math.min(t, untilTime + C.BlendSeconds - now) / C.BlendSeconds, 0, 1)
		w = w * w * (3 - 2 * w)
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		look = look.Magnitude > 0.01 and look.Unit or Vector3.zAxis
		local angle = math.rad(C.Orbit) * math.clamp(t / math.max(untilTime - started, 0.1), 0, 1) - math.rad(C.Orbit / 2)
		local dir = CFrame.Angles(0, angle, 0):VectorToWorldSpace(look)
		followed = followed:Lerp(hips.Position, 0.15)
		local lift = (followed - root.Position) * Vector3.new(1, 0.5, 1) -- la mitad del salto en vertical
		local target = root.Position + lift + Vector3.new(0, C.Height * 0.5, 0)
		local eye = root.Position + lift + dir * distance + Vector3.new(0, C.Height, 0)
		camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(eye, target), w)
	end)
end

local function track(character)
	if not character:IsA("Model") then return end
	character:GetAttributeChangedSignal("FestejoInicio"):Connect(function()
		if character:GetAttribute("FestejoVictoria") then focus(character) end
	end)
end
-- Ganadores posibles: jugadores y NPC del ring (los NPC no son personajes de Players).
for _, model in ipairs(workspace:GetDescendants()) do
	if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then track(model) end
end
workspace.DescendantAdded:Connect(function(object)
	if object:IsA("Humanoid") and object.Parent then track(object.Parent) end
end)
