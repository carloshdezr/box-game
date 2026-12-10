-- Contorno negro estilo anime (cel-shading) en los boxeadores: un Highlight solo de contorno por personaje,
-- creado en este cliente (no se replica). Valores en Config/Feel.lua → Toon.
-- Rendimiento: Roblox dibuja como máximo 31 Highlights a la vez, así que solo los más cercanos a la cámara
-- llevan contorno; los demás lo tienen apagado. Si el personaje tiene otro Highlight encendido sobre todo el
-- cuerpo (señal de apertura, destello de esquive perfecto), el contorno se apaga para no taparlo.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local T = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Feel")).Toon
if not T or not T.Enabled then return end

local boxers = {} -- [model] = Highlight
local function track(model)
	if boxers[model] or not model:IsA("Model") or not model:GetAttribute("Boxeador") then return end
	local outline = Instance.new("Highlight")
	outline.Name = "ContornoAnime"
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.OutlineColor, outline.OutlineTransparency = T.OutlineColor, T.OutlineTransparency
	outline.FillColor, outline.FillTransparency = T.FillColor, T.FillTransparency
	outline.Adornee, outline.Enabled = model, false
	outline.Parent = model
	boxers[model] = outline
end
local function scan(instance)
	if instance:IsA("Model") then
		track(instance)
		if not boxers[instance] then
			-- El atributo puede llegar después (servidor lo pone al crear el personaje).
			local connection
			connection = instance:GetAttributeChangedSignal("Boxeador"):Connect(function()
				connection:Disconnect()
				track(instance)
			end)
			task.delay(10, function() if connection.Connected then connection:Disconnect() end end)
		end
	end
end
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("Model") and d:GetAttribute("Boxeador") then track(d) end end
workspace.DescendantAdded:Connect(function(d) if d:IsA("Model") then scan(d) end end)

local function covered(model, own)
	for _, child in ipairs(model:GetChildren()) do
		if child ~= own and child:IsA("Highlight") and child.Enabled and (child.Adornee == model or child.Adornee == nil) then
			return true
		end
	end
	return false
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < T.RefreshSeconds then return end
	elapsed = 0
	local mobile = Input.PreferredInput == Enum.PreferredInput.Touch
	local limit = mobile and T.MobileMax or T.MaxOutlines
	local camera = workspace.CurrentCamera.CFrame.Position
	local list = {}
	for model, outline in pairs(boxers) do
		if not model.Parent or not outline.Parent then
			boxers[model] = nil
		else
			local root = model.PrimaryPart
			local distance = root and (root.Position - camera).Magnitude or math.huge
			if distance <= T.MaxDistance then table.insert(list, { model = model, outline = outline, distance = distance })
			else outline.Enabled = false end
		end
	end
	table.sort(list, function(a, b) return a.distance < b.distance end)
	for i, entry in ipairs(list) do
		entry.outline.Enabled = i <= limit and not covered(entry.model, entry.outline)
	end
end)
