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

-- En celular el festejo ocupa el sexto hueco del menú, fuera de la zona de salto.
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Festejo", false, 5
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Name, button.Text, button.AnchorPoint = "BotonFestejo", "FESTEJO", Vector2.new(1, 0)
button.Visible, button.Parent = false, gui
Kit.Button(button, "Azul")
Kit.Adapt(button, function(phone, unit)
	button.Size = UDim2.fromOffset(119,52)
	button.Position = UDim2.new(1,-147*unit,0,167*unit)
	button.TextSize = 16
end)
button.Activated:Connect(request)

-- Moverte corta el festejo del lobby (el servidor no lo corta solo: no sabe si quieres seguir).
local wasActive = false
RunService.Heartbeat:Connect(function()
	button.Visible = Kit.IsPhone() and Input.TouchEnabled and canEmote() and not player:GetAttribute("Aparato")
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

---------------------------------------------------------------- toma final de la pelea (2026-12-18)
-- Desde que termina el remate del KO (o suena la campana final) hasta que abre la pantalla de resultado, la cámara de
-- los dos peleadores hace una toma limpia del ganador: de frente, a la altura del pecho, sin inclinarse (antes quedaba
-- vista desde arriba y chueca). Se mezclan posiciones, no rotaciones, así nunca rueda. Gira despacio durante el festejo.
local CollectionService = game:GetService("CollectionService")
local Finisher = require(ReplicatedStorage.Config:WaitForChild("Fight")).Finisher
local function myRing()
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		if ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId then return ring end
	end
end
local function fighters(ring)
	local list = {}
	local folder = ring:FindFirstChild("Peleadores")
	for _, model in ipairs(folder and folder:GetChildren() or {}) do table.insert(list, model) end
	for _, id in ipairs({ ring:GetAttribute("Jugador"), ring:GetAttribute("Jugador2") }) do
		local other = Players:GetPlayerByUserId(id or 0)
		if other and other.Character then table.insert(list, other.Character) end
	end
	return list
end
-- Ganador: en el KO, el que sigue de pie; en el resultado, el que festeja.
local function winnerOf(ring, state)
	for _, model in ipairs(fighters(ring)) do
		if model:FindFirstChild("HumanoidRootPart") then
			if state == "KO" and not model:GetAttribute("KO") then return model end
			if state == "Resultado" and model:GetAttribute("FestejoVictoria") then return model end
		end
	end
end
local shot -- { eye, target, started }
RunService:BindToRenderStep("TomaFinal", Enum.RenderPriority.Camera.Value + 20, function(dt)
	local ring = myRing()
	local state = ring and ring:GetAttribute("Estado")
	local now = workspace:GetServerTimeNow()
	local active = ring and (state == "KO" or state == "Resultado")
		and now >= (ring:GetAttribute("RemateInicio") or 0) + Finisher.Seconds -- el remate tiene su propia cámara
		and not (player.PlayerGui:FindFirstChild("ResultadoPelea") and player.PlayerGui.ResultadoPelea.Enabled)
	local winner = active and winnerOf(ring, state)
	local root = winner and winner:FindFirstChild("HumanoidRootPart")
	if not root then shot = nil return end
	local C = Cosmetics.EmoteCamera
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.01 and look.Unit or Vector3.zAxis
	-- Festejo: gira despacio alrededor del ganador; antes (conteo del KO) queda fija de frente.
	local started, untilTime = winner:GetAttribute("FestejoInicio"), winner:GetAttribute("FestejoHasta")
	local angle = 0
	if state == "Resultado" and started and untilTime then
		angle = math.rad(C.Orbit) * (math.clamp((now - started) / math.max(untilTime - started, 0.1), 0, 1) - 0.5)
	end
	-- Si de frente la cámara saldría del ring (el ganador mira a las cuerdas), usa el lado con más espacio.
	local center, limit = winner:GetAttribute("RingCentro"), winner:GetAttribute("RingLimite")
	if typeof(center) == "Vector3" and type(limit) == "number" then
		local function room(v)
			local p = (root.Position + v * (C.Distance + 4)) - center
			return limit + 3 - math.max(math.abs(p.X), math.abs(p.Z))
		end
		if room(look) < 0 then
			local best, bestRoom = look, room(look)
			for _, turn in ipairs({ 45, -45, 90, -90, 135, -135, 180 }) do
				local v = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
				if room(v) > bestRoom then best, bestRoom = v, room(v) end
			end
			look = best
		end
	end
	local dir = CFrame.Angles(0, angle, 0):VectorToWorldSpace(look)
	-- Encuadre abierto y fijo en el ganador (no sigue la cadera): saltos y mortales caben completos.
	local base = root.Position
	local goalTarget = base + Vector3.new(0, 0.8, 0)
	local goalEye = base + dir * (C.Distance + 4) + Vector3.new(0, C.Height + 1.2, 0)
	if not shot then
		-- Arranca desde donde estaba la cámara y llega en BlendSeconds.
		shot = { eye = camera.CFrame.Position, target = camera.CFrame.Position + camera.CFrame.LookVector * 10 }
	end
	local k = 1 - math.exp(-dt / math.max(C.BlendSeconds * 0.35, 0.05))
	shot.eye = shot.eye:Lerp(goalEye, k)
	shot.target = shot.target:Lerp(goalTarget, k)
	camera.CFrame = CFrame.lookAt(shot.eye, shot.target)
	camera.Focus = CFrame.new(shot.target)
end)
