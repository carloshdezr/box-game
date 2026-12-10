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
holder.Position, holder.Size = UDim2.new(1, -Theme.Margin, 0, Theme.Margin), UDim2.fromOffset(170, 46)
holder.Parent = gui
Kit.AutoScale(holder)
local pill = Instance.new("Frame")
pill.Name, pill.Size = "Pastilla", UDim2.fromScale(1, 1)
pill.Parent = holder
Kit.Panel(pill, { Radius = UDim.new(0, 14) })
-- Moneda de ForgeGUI (si no hay ID, la burbuja con 💰 de antes).
local coin = Kit.Image(pill, "Moneda", 42, { Position = UDim2.fromOffset(2, 2) }) or Kit.IconBubble(pill, "💰", UI.Gold, 36)
if coin:IsA("Frame") then coin.Position = UDim2.fromOffset(6, 5) end
local amount = Instance.new("TextLabel")
amount.Name, amount.BackgroundTransparency = "Cantidad", 1
amount.Position, amount.Size = UDim2.fromOffset(48, 0), UDim2.new(1, -58, 1, 0)
amount.TextXAlignment, amount.Text = Enum.TextXAlignment.Right, "0"
amount.TextColor3 = UI.Gold
amount.Parent = pill
Kit.Title(amount, 26, UI.Gold)

local shown = 0
local function format(n)
	local s = tostring(math.floor(n))
	return (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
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

-- Número flotante: «+40 💰» y el motivo, salen a la izquierda de la pastilla y suben.
local function float(value, reason)
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency, label.AnchorPoint = "MonedasGanadas", 1, Vector2.new(1, 0.5)
	label.Position, label.Size = UDim2.new(0, -10, 0.5, 0), UDim2.fromOffset(260, 30)
	label.TextXAlignment, label.Text = Enum.TextXAlignment.Right, "+" .. value .. " 💰"
	label.Parent = holder
	Kit.Title(label, 26, UI.Gold)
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
	TweenService:Create(label, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, -10, 0.5, -34) }):Play()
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
