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
waiting.Name, waiting.AnchorPoint, waiting.Position = "Esperando", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -118)
waiting.Size, waiting.Visible, waiting.TextScaled = UDim2.fromOffset(460, 52), false, true
Kit.Panel(waiting, { Radius = UDim.new(0, 14) })
Kit.Title(waiting, 24, Color3.new(1, 1, 1))
waiting.TextScaled = true
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 14), UDim.new(0, 14), UDim.new(0, 8), UDim.new(0, 8)
pad.Parent = waiting
waiting.Parent = gui
Kit.AutoScale(waiting, 1.2)

---------------------------------------------------------------- avisos «te espera» (uno por jugador que espera)
local list = Instance.new("Frame")
list.Name, list.AnchorPoint, list.Position = "Avisos", Vector2.new(1, 0), UDim2.new(1, -14, 0.3, 0)
list.Size, list.BackgroundTransparency = UDim2.fromOffset(380, 400), 1
list.Parent = gui
Kit.AutoScale(list, 1.1)
local layout = Instance.new("UIListLayout")
layout.Padding, layout.HorizontalAlignment, layout.SortOrder = UDim.new(0, 10), Enum.HorizontalAlignment.Right, Enum.SortOrder.LayoutOrder
layout.Parent = list

local cards = {} -- ring → tarjeta
local function makeCard(ring)
	local card = Instance.new("Frame")
	card.Name, card.Size = "Aviso" .. (ring:GetAttribute("Numero") or 0), UDim2.fromOffset(380, 84)
	card.LayoutOrder = ring:GetAttribute("Numero") or 0
	Kit.Panel(card, { Radius = UDim.new(0, 16), StrokeColor = UI.Gold })
	local text = Instance.new("TextLabel")
	text.Name, text.BackgroundTransparency, text.Position, text.Size = "Texto", 1, UDim2.fromOffset(14, 8), UDim2.new(1, -150, 1, -16)
	text.TextWrapped, text.TextXAlignment, text.TextScaled = true, Enum.TextXAlignment.Left, true
	Kit.Title(text, 20, Color3.new(1, 1, 1))
	text.TextScaled = true
	text.RichText = true
	text.Parent = card
	local button = Instance.new("TextButton")
	button.Name, button.AnchorPoint, button.Position, button.Size = "Pelear", Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0), UDim2.fromOffset(124, 56)
	button.Text, button.TextScaled = "¡PELEAR!", true
	Kit.Button(button, UI.Red or Color3.fromRGB(214, 48, 49), { Radius = UDim.new(0, 14) })
	button.TextScaled = true
	local bpad = Instance.new("UIPadding")
	bpad.PaddingTop, bpad.PaddingBottom, bpad.PaddingLeft, bpad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 8)
	bpad.Parent = button
	button.Parent = card
	button.Activated:Connect(function()
		if goPad then goPad:FireServer(ring:GetAttribute("Numero")) end
	end)
	card.Parent = list
	Kit.Pop(card, 0.7)
	return card
end

local function escape(text)
	return (tostring(text):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- Los avisos van debajo de los botones de arriba a la derecha (EQUIPO / CAJAS), en PC y en celular.
local topButtons = {}
local function placeList()
	local bottom = 0
	for _, b in ipairs(topButtons) do
		if b.Parent and b.Visible then bottom = math.max(bottom, b.AbsolutePosition.Y + b.AbsoluteSize.Y) end
	end
	local camera = workspace.CurrentCamera
	local height = camera and camera.ViewportSize.Y or 720
	list.Position = UDim2.new(1, -14, 0, math.max(height * 0.3, bottom + 12))
end
task.spawn(function()
	task.wait(3)
	for _, g in ipairs(player.PlayerGui:GetDescendants()) do
		if g:IsA("GuiButton") and g:IsA("TextButton") and (g.Text:upper() == "EQUIPO" or g.Text:upper() == "CAJAS") then table.insert(topButtons, g) end
	end
end)
local nextPlace = 0

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	if os.clock() > nextPlace then nextPlace = os.clock() + 1 placeList() end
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
			card.Texto.Text = string.format(Config.Messages.Invite, "<font color=\"#FFCB57\">" .. escape(ring:GetAttribute("EsperaNombre") or "?") .. "</font>",
				escape(ring:GetAttribute("EsperaRango") or "Novato"), number)
		end
	end
	-- Se quita el aviso en cuanto el ring se llena (o el que esperaba se baja).
	for ring, card in pairs(cards) do
		if not seen[ring] then card:Destroy() cards[ring] = nil end
	end
	count.Visible = mineCount ~= nil
	if mineCount then
		local left = math.max(1, math.ceil(mineCount.ends - now))
		local ring = mineCount.ring
		local other = ring:GetAttribute("CuentaRojo") == player.UserId and ring:GetAttribute("CuentaAzul") or ring:GetAttribute("CuentaRojo")
		local rival = Players:GetPlayerByUserId(other or 0)
		countVs.Text = rival and ("vs " .. rival.DisplayName .. " · Ring " .. (ring:GetAttribute("Numero") or 0)) or ""
		if countNumber.Text ~= tostring(left) then
			countNumber.Text = tostring(left)
			Kit.Pop(countNumber, 1.5)
		end
	end
	waiting.Visible = mineWaiting ~= nil and not mineCount
	if mineWaiting then
		waiting.Text = string.format("Esperando rival en el Ring %d… (bájate para salir)", mineWaiting)
	end
end)
