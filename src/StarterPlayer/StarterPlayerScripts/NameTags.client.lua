-- Nombre y rango sobre la cabeza de cada jugador (solo visual, se dibuja en cada cliente).
-- Insignia con el color del rango (Theme.UI.RankColors). También sobre tu propio personaje.
-- Mientras peleas en el ring se ocultan todas para que no estorben; se ven hasta TagDistance studs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Monetizacion = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Monetizacion"))
local player = Players.LocalPlayer
local TagDistance = 90

local tags = {}

-- Botón de cada rango (mismos tonos que Theme.UI.RankColors).
local RankSkins = { Novato = "BotonVerde", Amateur = "BotonAzul", ["Semi-pro"] = "BotonNaranja",
	Profesional = "BotonMorado", ["Campeón nacional"] = "BotonRojo", ["Campeón mundial"] = "BotonOro" }

local function rankText(rank)
	return rank and Kit.Upper(rank) or "NOVATO"
end

local function build(other, character)
	local head = character:WaitForChild("Head", 10)
	if not head or tags[other] and tags[other].character == character then return end
	if tags[other] then tags[other].board:Destroy() end
	local board = Instance.new("BillboardGui")
	board.Name, board.Adornee, board.AlwaysOnTop = "EtiquetaJugador", head, false
	board.Size, board.StudsOffsetWorldSpace = UDim2.fromOffset(220, 78), Vector3.new(0, 2.3, 0)
	board.MaxDistance, board.LightInfluence, board.ResetOnSpawn = TagDistance, 0, false
	local name = Instance.new("TextLabel")
	name.Name, name.BackgroundTransparency = "Nombre", 1
	name.Size, name.Position, name.Text = UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, 22), other.DisplayName
	name.TextColor3, name.TextScaled = Color3.new(1, 1, 1), true
	name.Parent = board
	Kit.Title(name, nil, Color3.new(1, 1, 1))
	local badge = Instance.new("TextLabel")
	badge.Name, badge.AnchorPoint, badge.Position = "Rango", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 53)
	badge.Parent = board
	Kit.Title(badge, 13, Color3.new(1, 1, 1))
	badge.Size = UDim2.fromOffset(96, 22)
	Kit.Skin(badge, "BotonNaranja", { Cut = 6 })
	-- Título y color del nombre (2026-12-18, compra «Título y color» o pase VIP). Texto fijo del juego.
	local title = Instance.new("TextLabel")
	title.Name, title.BackgroundTransparency, title.Size = "Titulo", 1, UDim2.new(1, 0, 0, 20)
	title.Parent = board
	Kit.Title(title, 15, Kit.Tone.Oro)
	local shine = Instance.new("UIGradient")
	shine.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 160)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 50)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 236, 160)) })
	shine.Enabled, shine.Parent = false, name
	local function look()
		local vip = other:GetAttribute("PaseVIP") == true
		local color = Color3.new(1, 1, 1)
		for _, c in ipairs(Monetizacion.NameColors) do if c.Id == other:GetAttribute("ColorNombre") then color = c.Color end end
		name.TextColor3 = vip and Monetizacion.VIPColor or color
		shine.Enabled = vip
		local t = other:GetAttribute("Titulo")
		title.Text = vip and (t and ("VIP · " .. Kit.Upper(t)) or "VIP") or (t and Kit.Upper(t) or "")
		title.TextColor3 = vip and Monetizacion.VIPColor or Color3.fromRGB(220, 226, 240)
	end
	look()
	local looks = {}
	for _, attr in ipairs({ "PaseVIP", "ColorNombre", "Titulo" }) do table.insert(looks, other:GetAttributeChangedSignal(attr):Connect(look)) end
	board.Destroying:Connect(function() for _, c in ipairs(looks) do c:Disconnect() end end)
	local function refresh()
		local rank = other:GetAttribute("Rango")
		badge.Text = rankText(rank)
		Kit.SetSkin(badge, RankSkins[rank] or "BotonVerde")
	end
	refresh()
	local connection = other:GetAttributeChangedSignal("Rango"):Connect(function()
		refresh()
		Kit.Pop(badge, 0.6)
	end)
	board.Destroying:Connect(function() connection:Disconnect() end)
	-- Al entrar, Camera.ViewportSize todavía puede ser el tamaño de escritorio.
	local compact
	local function resize(phone)
		if compact == phone then return end
		compact = phone
		board.Size = phone and UDim2.fromOffset(120,40) or UDim2.fromOffset(220,78)
		board.StudsOffsetWorldSpace = Vector3.new(0,phone and 1.7 or 2.3,0)
		title.Size, title.TextSize = UDim2.new(1,0,0,phone and 10 or 20), phone and 9 or 15
		name.Position = UDim2.fromOffset(0,phone and 10 or 22)
		name.Size = UDim2.new(1,0,0,phone and 14 or 28)
		badge.Position = UDim2.new(.5,0,0,phone and 25 or 53)
		badge.Size = phone and UDim2.fromOffset(62,14) or UDim2.fromOffset(96,22)
		badge.TextSize = phone and 9 or 13
	end
	resize(Kit.IsPhone())
	board.Parent = player:WaitForChild("PlayerGui")
	tags[other] = { board = board, character = character, resize = resize }
end

local function watch(other)
	other.CharacterAdded:Connect(function(character) task.spawn(build, other, character) end)
	if other.Character then task.spawn(build, other, other.Character) end
end
for _, other in ipairs(Players:GetPlayers()) do watch(other) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(other)
	if tags[other] then tags[other].board:Destroy() tags[other] = nil end
end)

-- En la pelea propia (atributo EnPelea del jugador, lo pone el servidor) se esconden todas las etiquetas.
local tagWait = 0
RunService.Heartbeat:Connect(function(dt)
	tagWait -= dt -- 4 veces por segundo basta (antes, cada cuadro)
	if tagWait > 0 then return end
	tagWait = 0.25
	local fighting = player:GetAttribute("EnPelea") == true
	local phone = Kit.IsPhone()
	for _, tag in pairs(tags) do
		tag.resize(phone)
		tag.board.Enabled = tag.character.Parent ~= nil and not fighting
	end
end)
