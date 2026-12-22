-- Emparejamiento por tapetes (2026-12-13). El servidor (FightService) marca cada ring de jugadores con:
--   CuentaFin / CuentaRojo / CuentaAzul: cuenta regresiva con los dos tapetes ocupados.
--   EsperaJugador / EsperaNombre / EsperaRango: alguien espera solo en un tapete.
-- Aquí: la cuenta grande para los dos que van a pelear, «esperando rival» para quien está solo y, para todos los
-- demás, un aviso por cada jugador que espera, con el botón «¡PELEAR!» que te lleva al tapete libre.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Config = require(ReplicatedStorage.Config:WaitForChild("Fight"))
local UI = Kit.Colors
local player = Players.LocalPlayer
local goPad = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("IrATapete", 60)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "Emparejamiento", false, false, 6 -- mismo sistema de coordenadas que CajasHUD
gui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------------------- cuenta regresiva (los dos de los tapetes)
local count = Instance.new("Frame")
count.Name, count.AnchorPoint, count.Position = "Cuenta", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.36)
count.Size, count.BackgroundTransparency, count.Visible = UDim2.fromOffset(420, 190), 1, false
count.Parent = gui
Kit.AutoScale(count, 1.15)
local countTitle = Instance.new("TextLabel")
countTitle.BackgroundTransparency, countTitle.Size = 1, UDim2.new(1, 0, 0, 44)
countTitle.TextScaled, countTitle.Text = true, "¡RIVAL ENCONTRADO!"
Kit.Title(countTitle, 40, UI.Gold)
countTitle.TextScaled = true
countTitle.Parent = count
local countVs = countTitle:Clone()
countVs.Position, countVs.Size, countVs.Text = UDim2.fromOffset(0, 46), UDim2.new(1, 0, 0, 30), ""
countVs.TextColor3 = Color3.new(1, 1, 1)
countVs.Parent = count
local countNumber = countTitle:Clone()
countNumber.Position, countNumber.Size, countNumber.Text = UDim2.fromOffset(0, 80), UDim2.new(1, 0, 0, 100), "4"
countNumber.TextColor3 = Color3.new(1, 1, 1)
countNumber.Parent = count
local countHint = countTitle:Clone()
countHint.Position, countHint.Size = UDim2.new(0, 0, 1, 2), UDim2.new(1, 0, 0, 24)
countHint.Text, countHint.TextColor3 = "Bájate del tapete para cancelar", Color3.fromRGB(230, 225, 215)
countHint.Parent = count

-- Solo en un tapete: aviso chico abajo del centro.
local waiting = Instance.new("TextLabel")
waiting.Name, waiting.AnchorPoint, waiting.Position = "Esperando", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -150)
waiting.Size, waiting.Visible, waiting.TextScaled = UDim2.fromOffset(460, 52), false, true
Kit.Title(waiting, 24, Color3.new(1, 1, 1))
Kit.Skin(waiting, "VidrioOro", { Cut = 13 })
waiting.TextScaled = true
local waitingLimit = Instance.new("UITextSizeConstraint")
waitingLimit.MaxTextSize, waitingLimit.Parent = 20, waiting
waiting.Parent = gui
Kit.Adapt(waiting,function(phone)
	waiting.Position = phone and UDim2.fromScale(.47,.54) or UDim2.new(.5,0,1,-150)
	waiting.Size = phone and UDim2.fromOffset(340,68) or UDim2.fromOffset(460,52)
end,.62)

---------------------------------------------------------------- avisos «te espera» (uno por jugador que espera)
local list = Instance.new("ScrollingFrame")
list.BorderSizePixel, list.ScrollBarThickness = 0, 3
list.CanvasSize, list.AutomaticCanvasSize = UDim2.new(),Enum.AutomaticSize.Y
list.Name, list.AnchorPoint = "Avisos", Vector2.new(1, 0)
list.Size, list.BackgroundTransparency = UDim2.fromOffset(390, 400), 1
list.Parent = gui
-- Debajo de los botones EQUIPO y CAJAS (Crates.client).
Kit.Adapt(list, function(phone, unit)
	list.AnchorPoint = Vector2.new(.5,0)
	list.Position = phone and UDim2.new(.47,0,0,76*unit) or UDim2.new(.5,0,0,94*unit)
	list.Size = UDim2.fromOffset(416,phone and 122 or 234)
end, 0.62)
local layout = Instance.new("UIListLayout")
layout.Padding, layout.HorizontalAlignment, layout.SortOrder = UDim.new(0, 10), Enum.HorizontalAlignment.Right, Enum.SortOrder.LayoutOrder
layout.Parent = list
local pad = Instance.new("UIPadding")
pad.PaddingTop, pad.PaddingRight, pad.PaddingBottom = UDim.new(0,8),UDim.new(0,13),UDim.new(0,8)
pad.Parent = list

local cards = {} -- ring → tarjeta
local function makeCard(ring)
	local card = Instance.new("Frame")
	card.Name, card.Size = "Aviso" .. (ring:GetAttribute("Numero") or 0), UDim2.fromOffset(390, 104)
	card.LayoutOrder = ring:GetAttribute("Numero") or 0
	Kit.Skin(card, "VidrioOro", { Cut = 20, Glow = 0.5 })
	Kit.Text(card, ring:GetAttribute("VIP") and "RING VIP" or "RING " .. (ring:GetAttribute("Numero") or 0), 24, Kit.Tone.Oro, { Name = "Ring", Position = UDim2.fromOffset(22, 20), Size = UDim2.fromOffset(180, 28), TextXAlignment = Enum.TextXAlignment.Left })
	local text = Kit.Text(card, "", 14, nil, { Position = UDim2.fromOffset(22, 50), Size = UDim2.fromOffset(182, 38), TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true })
	local button = Instance.new("TextButton")
	button.Name, button.Text, button.TextSize = "Pelear", "¡PELEAR!", 24
	button.Position, button.Size, button.Parent = UDim2.fromOffset(212, 21), UDim2.fromOffset(162, 62), card
	Kit.Button(button, "Verde", { Cut = 15, Glow = 0.8 })
	button.Activated:Connect(function()
		if goPad then goPad:FireServer(ring:GetAttribute("Numero")) end
	end)
	card.Parent = list
	Kit.Pop(card, 0.7)
	return card
end


local padWait = 0
RunService.Heartbeat:Connect(function(dt)
	padWait -= dt -- 10 veces por segundo (la cuenta se ve en segundos enteros)
	if padWait > 0 then return end
	padWait = 0.1
	local now = workspace:GetServerTimeNow()
	local busy = player:GetAttribute("EnPelea") or player:GetAttribute("IntroCamera")
	local mineCount, mineWaiting
	local seen = {}
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		local number = ring:GetAttribute("Numero") or 0
		local ends = ring:GetAttribute("CuentaFin")
		if ends and (ring:GetAttribute("CuentaRojo") == player.UserId or ring:GetAttribute("CuentaAzul") == player.UserId) then
			mineCount = { ring = ring, ends = ends }
		end
		local waiter = ring:GetAttribute("EsperaJugador")
		if waiter == player.UserId then
			mineWaiting = number
		elseif waiter and not busy and not ring:GetAttribute("CuentaFin") then
			seen[ring] = true
			local card = cards[ring]
			if not card then card = makeCard(ring) cards[ring] = card end
			card.Texto.Text = string.format("%s (%s) te espera", ring:GetAttribute("EsperaNombre") or "?", ring:GetAttribute("EsperaRango") or "Novato")
		end
	end
	-- Se quita el aviso en cuanto el ring se llena (o el que esperaba se baja).
	for ring, card in pairs(cards) do
		if not seen[ring] then card:Destroy() cards[ring] = nil end
	end
	list.Visible = not mineCount and not mineWaiting and next(cards) ~= nil
	count.Visible = mineCount ~= nil
	if mineCount then
		local left = math.max(1, math.ceil(mineCount.ends - now))
		local ring = mineCount.ring
		local other = ring:GetAttribute("CuentaRojo") == player.UserId and ring:GetAttribute("CuentaAzul") or ring:GetAttribute("CuentaRojo")
		local rival = Players:GetPlayerByUserId(other or 0)
		countVs.Text = rival and ("vs " .. rival.DisplayName .. " · Ring " .. (ring:GetAttribute("VIP") and "VIP" or ring:GetAttribute("Numero") or 0)) or ""
		if countNumber.Text ~= tostring(left) then
			countNumber.Text = tostring(left)
			Kit.Pop(countNumber, 1.5)
		end
	end
	waiting.Visible = mineWaiting ~= nil and not mineCount
	if mineWaiting then
		waiting.Text = string.format(Kit.IsPhone() and "Ring %d · Esperando rival\nBájate para salir" or "Esperando rival en el Ring %d… (bájate para salir)", mineWaiting)
	end
end)
