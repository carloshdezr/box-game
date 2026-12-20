-- Monedas en el HUD (arriba a la derecha) con número flotante al ganarlas.
-- Solo muestra: las monedas las decide el servidor (EconomyService).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Theme.UI
local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "MonedasHUD", false, 7
gui.Parent = player:WaitForChild("PlayerGui")

local holder = Instance.new("Frame")
holder.Name, holder.AnchorPoint, holder.BackgroundTransparency = "Monedas", Vector2.new(1, 0), 1
holder.Size, holder.Parent = UDim2.fromOffset(268, 73), gui
Kit.Adapt(holder, function(phone, unit)
	holder.Position = UDim2.new(1, -(phone and 12 or 21) * unit, 0, (phone and 6 or 9) * unit)
end, 0.49)
local pill, amount = Kit.Money(holder, 1.41)

-- En la pelea no estorban (maqueta «pelea»).
player:GetAttributeChangedSignal("EnPelea"):Connect(function() holder.Visible = not player:GetAttribute("EnPelea") end)
local shown = 0
local format = Kit.Number
local function refresh()
	local target = player:GetAttribute("Monedas") or 0
	if target == shown then return end
	-- El número sube contando (o baja al gastar) en 0.5 s.
	local from, started = shown, os.clock()
	shown = target
	task.spawn(function()
		while os.clock() - started < 0.5 and shown == target do
			local t = (os.clock() - started) / 0.5
			amount.Text = format(from + (target - from) * (1 - (1 - t) ^ 3))
			task.wait()
		end
		if shown == target then amount.Text = format(target) end
	end)
end
player:GetAttributeChangedSignal("Monedas"):Connect(refresh)
shown = player:GetAttribute("Monedas") or 0
amount.Text = format(shown)

-- Número flotante: «+40» con la moneda y el motivo, salen a la izquierda de la pastilla y suben.
local function float(value, reason)
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency, label.AnchorPoint = "MonedasGanadas", 1, Vector2.new(1, 0.5)
	label.Position, label.Size = UDim2.new(0, -24, 0.5, 0), UDim2.fromOffset(260, 30)
	label.TextXAlignment, label.Text = Enum.TextXAlignment.Right, "+" .. value
	label.Parent = holder
	Kit.Title(label, 26, Kit.Tone.Oro)
	local coin = Kit.Sprite(label, "Moneda", 30, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -game:GetService("TextService"):GetTextSize(label.Text, 26, label.Font, Vector2.new(400, 60)).X - 8, 0.5, 0) })
	TweenService:Create(coin, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.1), { ImageTransparency = 1 }):Play()
	if reason then
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency, sub.Position, sub.Size = 1, UDim2.fromOffset(0, 26), UDim2.new(1, 0, 0, 18)
		sub.TextXAlignment, sub.Text, sub.TextColor3 = Enum.TextXAlignment.Right, reason, Color3.new(1, 1, 1)
		sub.Font, sub.TextSize = UI.BodyFont, 14
		sub.TextStrokeTransparency = 0.3
		sub.Parent = label
		TweenService:Create(sub, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.1), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end
	Kit.Pop(label, 0.4)
	Kit.Pop(pill, 0.85)
	TweenService:Create(label, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, -24, 0.5, -20) }):Play()
	local stroke = label:FindFirstChildOfClass("UIStroke")
	TweenService:Create(label, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.1), { TextTransparency = 1 }):Play()
	if stroke then TweenService:Create(stroke, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.1), { Transparency = 1 }):Play() end
	task.delay(1.8, function() label:Destroy() end)
end

-- Varias ganancias seguidas se juntan en un solo número (no se enciman).
local pending, pendingReason = 0, nil
Remotes:WaitForChild("Monedas").OnClientEvent:Connect(function(value, reason)
	if type(value) ~= "number" or value <= 0 then return end
	if pending == 0 then
		task.delay(0.2, function()
			float(pending, pendingReason)
			pending, pendingReason = 0, nil
		end)
	end
	pending += value
	pendingReason = pendingReason and pendingReason ~= reason and "Monedas ganadas" or reason
end)
