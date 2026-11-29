-- Estaciones, lado del cliente (solo visual):
--  · Candados: el letrero chico de rango y el aviso de F muestran «🔒 Amateur» si tu rango no alcanza.
--  · Saco doble: se aleja con el golpe y regresa rápido hacia ti (a la hora que marca el servidor).
--  · Cuerda de esquive: se sacude cuando te pega.
--  · Rachas: «Racha ×n» y «¡Racha perdida!» sobre tu personaje.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Training"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Combat = require(ReplicatedStorage.Config:WaitForChild("Combat"))
local Ranks = require(ReplicatedStorage:WaitForChild("Ranks"))
local DoubleEnd = Training.BoxDrills.DoubleEnd
local player = Players.LocalPlayer

---------------------------------------------------------------- candados por rango
local prompts = {} -- prompt -> texto original
local function refreshLocks()
	local gym = workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	local rank = player:GetAttribute("Rango")
	for _, model in ipairs(gym:GetChildren()) do
		local required = model:GetAttribute("RangoRequerido")
		if required then
			local open = Ranks.AtLeast(rank, required)
			local badge = model:FindFirstChild("Rango")
			local label = badge and badge:FindFirstChild("Label", true)
			if label then
				label.Text = (open and "✔ " or "🔒 ") .. string.upper(required)
				label.TextColor3 = open and Theme.Success or Theme.Text
			end
			local host = model:FindFirstChild("Uso")
			local prompt = host and host:FindFirstChildOfClass("ProximityPrompt")
			if prompt then
				if not prompts[prompt] then prompts[prompt] = prompt.ActionText end
				prompt.ActionText = open and prompts[prompt] or ("🔒 " .. required)
			end
		end
	end
end
player:GetAttributeChangedSignal("Rango"):Connect(refreshLocks)
task.spawn(function()
	while true do
		refreshLocks()
		task.wait(2)
	end
end)

---------------------------------------------------------------- sonido y avisos
local whoosh = Instance.new("Sound")
whoosh.SoundId, whoosh.Volume = Combat.Sounds.Whoosh, 0.4
local function playAt(sound, position, pitch)
	local holder = Instance.new("Attachment")
	holder.WorldPosition, holder.Parent = position, workspace.Terrain
	local copy = sound:Clone()
	copy.PlaybackSpeed = pitch
	copy.Parent = holder
	copy:Play()
	Debris:AddItem(holder, 2)
end
local function popup(character, text, color)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local board = Instance.new("BillboardGui")
	board.Size, board.StudsOffset, board.AlwaysOnTop = UDim2.fromOffset(200, 36), Vector3.new(0, 2.4, 0), true
	board.Adornee, board.Parent = head, head
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextScaled, label.Text = Enum.Font.GothamBlack, true, text
	label.TextColor3, label.TextStrokeTransparency, label.Parent = color, 0, board
	TweenService:Create(board, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ StudsOffset = Vector3.new(0, 3.4, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(board, 1)
end

-- Rachas del personaje propio: saco doble y cuerda de esquive (Racha) y aparatos de ritmo (AparatoRacha).
local function watchCharacter(character)
	for _, name in ipairs({ "Racha", "AparatoRacha" }) do
		local last = character:GetAttribute(name) or 0
		character:GetAttributeChangedSignal(name):Connect(function()
			local value = character:GetAttribute(name) or 0
			if value > last and value >= 2 then
				popup(character, "Racha ×" .. value, Theme.Accent)
			elseif value == 0 and last >= 2 then
				popup(character, "¡Racha perdida!", Theme.Warning)
			end
			if name == "Racha" and value > last then
				local root = character:FindFirstChild("HumanoidRootPart")
				if root then playAt(whoosh, root.Position, 1.25) end
			end
			last = value
		end)
	end
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end

---------------------------------------------------------------- saco doble y cuerda de esquive
local bags, ropes = {}, {}
local function scan()
	local gym = workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	for _, model in ipairs(gym:GetChildren()) do
		local kind = model:GetAttribute("StationType")
		if kind == "SacoDoble" and not bags[model] then
			local ball, top, bottom = model:FindFirstChild("SacoDoble"), model:FindFirstChild("AnclaArriba"), model:FindFirstChild("AnclaPiso")
			if ball and top and bottom then
				bags[model] = { ball = ball, rest = ball.CFrame, top = top.Position - Vector3.new(0, top.Size.Y / 2, 0),
					bottom = bottom.Position + Vector3.new(0, bottom.Size.Y / 2, 0),
					upper = model:FindFirstChild("CuerdaArriba"), lower = model:FindFirstChild("CuerdaAbajo") }
			end
		elseif kind == "CuerdaEsquive" and not ropes[model] then
			local rope = model:FindFirstChild("CuerdaCabeza")
			if rope then ropes[model] = { rope = rope, rest = rope.CFrame } end
		end
	end
end
-- Las estaciones pueden llegar poco a poco (streaming): se vuelve a buscar cada 2 s.
task.spawn(function()
	while true do
		scan()
		task.wait(2)
	end
end)

local function cord(part, a, b)
	if not part then return end
	part.Size = Vector3.new(0.12, 0.12, math.max((b - a).Magnitude, 0.05))
	part.CFrame = CFrame.lookAt((a + b) / 2, b)
end

-- Cuánto se aleja (+) o se acerca (−) el saco doble t segundos después del golpe.
local function swing(t, back)
	local out = 0.18
	local size = DoubleEnd.Swing
	if t < 0 then return 0 end
	if t < out then return size * math.sin(t / out * math.pi / 2) end
	if t < back then return size * math.cos((t - out) / (back - out) * math.pi) end
	local after = t - back
	if after < 0.9 then return -size * math.cos(after / 0.3 * math.pi) * math.exp(-after * 4) end
	return 0
end

RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	for model, bag in pairs(bags) do
		if not model.Parent then
			bags[model] = nil
		else
			local hit, back = bag.ball:GetAttribute("GolpeInicio"), bag.ball:GetAttribute("VueltaEn")
			local direction = bag.ball:GetAttribute("Direccion")
			local position = bag.rest.Position
			if hit and back and typeof(direction) == "Vector3" then
				position += direction * swing(now - hit, back - hit)
			end
			bag.ball.CFrame = CFrame.new(position)
			cord(bag.upper, bag.top, position + Vector3.new(0, bag.ball.Size.Y / 2, 0))
			cord(bag.lower, position - Vector3.new(0, bag.ball.Size.Y / 2, 0), bag.bottom)
			local result = bag.ball:GetAttribute("ResultadoInicio")
			if result and result ~= bag.lastResult then
				bag.lastResult = result
				if bag.ball:GetAttribute("Resultado") == "Esquivado" and now - result < 0.5 then playAt(whoosh, position, 1.4) end
			end
		end
	end
	for model, rope in pairs(ropes) do
		if not model.Parent then
			ropes[model] = nil
		else
			local hitAt = rope.rope:GetAttribute("GolpeInicio")
			local t = hitAt and now - hitAt or math.huge
			local shake = t < 0.9 and math.sin(t * 22) * 0.35 * math.exp(-t * 4) or 0
			rope.rope.CFrame = rope.rest + rope.rest.RightVector * shake + Vector3.new(0, math.abs(shake) * 0.4, 0)
		end
	end
end)
