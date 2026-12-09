-- Nombre y rango sobre la cabeza de cada jugador (solo visual, se dibuja en cada cliente).
-- Insignia con el color del rango (Theme.UI.RankColors). La tuya no se muestra (ya la ves en el panel).
-- Mientras peleas en el ring se ocultan todas para que no estorben; se ven hasta TagDistance studs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Theme = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Theme"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Theme.UI
local player = Players.LocalPlayer
local TagDistance = 90

local tags = {}

local function rankText(rank)
	return rank and string.upper(rank) or "NOVATO"
end

local function build(other, character)
	local head = character:WaitForChild("Head", 10)
	if not head or tags[other] and tags[other].character == character then return end
	if tags[other] then tags[other].board:Destroy() end
	local board = Instance.new("BillboardGui")
	board.Name, board.Adornee, board.AlwaysOnTop = "EtiquetaJugador", head, false
	board.Size, board.StudsOffsetWorldSpace = UDim2.fromOffset(220, 56), Vector3.new(0, 2.4, 0)
	board.MaxDistance, board.LightInfluence, board.ResetOnSpawn = TagDistance, 0, false
	local name = Instance.new("TextLabel")
	name.Name, name.BackgroundTransparency = "Nombre", 1
	name.Size, name.Text = UDim2.new(1, 0, 0, 28), other.DisplayName
	name.TextColor3, name.TextScaled = Color3.new(1, 1, 1), true
	name.Parent = board
	Kit.Title(name, nil, Color3.new(1, 1, 1))
	local badge = Instance.new("TextLabel")
	badge.Name, badge.AnchorPoint, badge.Position = "Rango", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 31)
	badge.Size, badge.AutomaticSize = UDim2.fromOffset(0, 22), Enum.AutomaticSize.X
	badge.BorderSizePixel, badge.TextColor3, badge.TextSize = 0, Color3.new(1, 1, 1), 15
	badge.Parent = board
	Kit.Title(badge, 15, Color3.new(1, 1, 1))
	Kit.Corner(badge, UDim.new(1, 0))
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.Parent = UDim.new(0, 10), UDim.new(0, 10), badge
	local function refresh()
		local rank = other:GetAttribute("Rango")
		badge.Text = rankText(rank)
		badge.BackgroundColor3 = (UI.RankColors and UI.RankColors[rank]) or UI.Muted
	end
	refresh()
	local connection = other:GetAttributeChangedSignal("Rango"):Connect(function()
		refresh()
		Kit.Pop(badge, 0.6)
	end)
	board.Destroying:Connect(function() connection:Disconnect() end)
	board.Parent = player:WaitForChild("PlayerGui")
	tags[other] = { board = board, character = character }
end

local function watch(other)
	-- La propia solo en Studio con el atributo EtiquetaPropiaDebug (para capturas de prueba).
	if other == player then
		player:GetAttributeChangedSignal("EtiquetaPropiaDebug"):Connect(function()
			if RunService:IsStudio() and player:GetAttribute("EtiquetaPropiaDebug") and player.Character then
				task.spawn(build, player, player.Character)
			end
		end)
		return
	end
	other.CharacterAdded:Connect(function(character) task.spawn(build, other, character) end)
	if other.Character then task.spawn(build, other, other.Character) end
end
for _, other in ipairs(Players:GetPlayers()) do watch(other) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(other)
	if tags[other] then tags[other].board:Destroy() tags[other] = nil end
end)

-- En la pelea propia (atributo EnPelea del jugador, lo pone el servidor) se esconden todas las etiquetas.
RunService.Heartbeat:Connect(function()
	local fighting = player:GetAttribute("EnPelea") == true
	for _, tag in pairs(tags) do
		tag.board.Enabled = tag.character.Parent ~= nil and not fighting
	end
end)
