-- Tablas de posiciones (2026-12-08).
-- 1) Tabla de la sesión (la de Roblox, arriba a la derecha): leaderstats con Rango y Victorias.
-- 2) Top 10 global de victorias en un tablero físico del gimnasio, leído de un OrderedDataStore
--    (una entrada por jugador con la clave tostring(UserId)) y actualizado cada RefreshSeconds.
-- Las victorias viven en los datos del jugador (PlayerDataService, campo opcional Victorias);
-- el OrderedDataStore solo es una copia para ordenar.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local Service = {}

local Settings = {
	StoreName = "BoxVictorias_v1",
	RefreshSeconds = 180,
	Size = 10,
	-- Tablero en la pared del fondo de la zona de box, a la derecha de la puerta de la arena.
	BoardX = 37,
	BoardY = 12,
	BoardWidth = 15,
	BoardHeight = 10,
}
Service.Settings = Settings

local store
local names = {}
local rows = {}
local updated
local nextRefresh = 0

local function nameOf(userId)
	if names[userId] then return names[userId] end
	local online = Players:GetPlayerByUserId(userId)
	if online then names[userId] = online.DisplayName return online.DisplayName end
	local ok, result = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	names[userId] = ok and result or ("Jugador " .. userId)
	return names[userId]
end

local function writeScore(player)
	local wins = player:GetAttribute("Victorias")
	if not store or type(wins) ~= "number" then return end
	local ok, err = pcall(function()
		store:UpdateAsync(tostring(player.UserId), function(old)
			if old == wins then return nil end
			return wins
		end)
	end)
	if not ok then warn("[Tablero] " .. tostring(err)) end
end

---------------------------------------------------------------- tablero físico
local function buildBoard()
	local N = Building.North
	local origin = Building.Origin
	local model = Instance.new("Model")
	model.Name = "TableroVictorias"
	local board = Instance.new("Part")
	board.Name, board.Anchored, board.CanCollide = "Tablero", true, false
	board.Size = Vector3.new(Settings.BoardWidth, Settings.BoardHeight, 0.5)
	board.CFrame = CFrame.new(origin + Vector3.new(Settings.BoardX, Settings.BoardY, N + 0.8))
	board.Color, board.Material = Color3.fromRGB(22, 26, 44), Enum.Material.SmoothPlastic
	board.Parent = model
	local frame = Instance.new("Part")
	frame.Name, frame.Anchored, frame.CanCollide = "Marco", true, false
	frame.Size = board.Size + Vector3.new(0.8, 0.8, -0.2)
	frame.CFrame = board.CFrame * CFrame.new(0, 0, -0.2)
	frame.Color, frame.Material = Theme.Gym.Gold, Enum.Material.Metal
	frame.Parent = model
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face = "Pantalla", Enum.NormalId.Back
	gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0
	gui.Parent = board
	local UI = Theme.UI
	local function label(parent, text, size, position, color, align, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Text, l.TextScaled = 1, text, true
		l.Size, l.Position, l.TextColor3 = size, position, color
		l.Font, l.TextXAlignment = font or UI.TitleFont, align or Enum.TextXAlignment.Center
		l.Parent = parent
		return l
	end
	label(gui, "TOP 10 · VICTORIAS", UDim2.fromScale(0.9, 0.11), UDim2.fromScale(0.05, 0.03), UI.Gold)
	local stripe = Instance.new("Frame")
	stripe.BorderSizePixel, stripe.BackgroundColor3 = 0, UI.Gold
	stripe.Size, stripe.Position = UDim2.fromScale(0.9, 0.006), UDim2.fromScale(0.05, 0.15)
	stripe.Parent = gui
	local list = {}
	for i = 1, Settings.Size do
		local y = 0.18 + (i - 1) * 0.074
		local row = Instance.new("Frame")
		row.BorderSizePixel, row.Size, row.Position = 0, UDim2.fromScale(0.9, 0.066), UDim2.fromScale(0.05, y)
		row.BackgroundColor3, row.BackgroundTransparency = Color3.new(1, 1, 1), i % 2 == 0 and 0.96 or 0.92
		row.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius, corner.Parent = UDim.new(0.3, 0), row
		local medal = i == 1 and UI.Gold or i == 2 and Color3.fromRGB(205, 214, 230) or i == 3 and Color3.fromRGB(222, 150, 92) or UI.Muted
		label(row, tostring(i), UDim2.fromScale(0.1, 0.9), UDim2.fromScale(0.01, 0.05), medal)
		local name = label(row, "—", UDim2.fromScale(0.66, 0.8), UDim2.fromScale(0.13, 0.1), Color3.new(1, 1, 1), Enum.TextXAlignment.Left, UI.BodyFont)
		local wins = label(row, "", UDim2.fromScale(0.2, 0.9), UDim2.fromScale(0.78, 0.05), UI.Gold, Enum.TextXAlignment.Right)
		list[i] = { name = name, wins = wins }
	end
	local foot = label(gui, "", UDim2.fromScale(0.9, 0.05), UDim2.fromScale(0.05, 0.93), UI.Muted, nil, UI.BodyFont)
	local folder = workspace:FindFirstChild("GymFromRepo") or workspace
	model.Parent = folder
	return list, foot
end

local function refreshBoard(list, foot)
	if store then
		local ok, result = pcall(function()
			return store:GetSortedAsync(false, Settings.Size):GetCurrentPage()
		end)
		if ok then
			rows = {}
			for _, entry in ipairs(result) do
				local userId = tonumber(entry.key)
				if userId and type(entry.value) == "number" and entry.value > 0 then
					table.insert(rows, { userId = userId, wins = entry.value })
				end
			end
			updated = os.time()
		else
			warn("[Tablero] " .. tostring(result))
		end
	end
	for i, line in ipairs(list) do
		local row = rows[i]
		line.name.Text = row and nameOf(row.userId) or "—"
		line.wins.Text = row and tostring(row.wins) or ""
	end
	foot.Text = store and (updated and ("Se actualiza cada " .. math.floor(Settings.RefreshSeconds / 60) .. " min") or "Sin conexión al tablero")
		or "Sin conexión al tablero"
end

---------------------------------------------------------------- tabla de la sesión
local function leaderstats(player)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	local rank = Instance.new("StringValue")
	rank.Name, rank.Parent = "Rango", folder
	local wins = Instance.new("IntValue")
	wins.Name, wins.Parent = "Victorias", folder
	local function sync()
		rank.Value = player:GetAttribute("Rango") or "—"
		wins.Value = player:GetAttribute("Victorias") or 0
	end
	sync()
	player:GetAttributeChangedSignal("Rango"):Connect(sync)
	player:GetAttributeChangedSignal("Victorias"):Connect(sync)
	folder.Parent = player
	-- Una entrada por jugador en el OrderedDataStore (con 0 si aún no gana) cuando sus datos cargan.
	local function onReady()
		if player:GetAttribute("EstadoDatos") == "Listo" and not player:GetAttribute("TableroEscrito") then
			player:SetAttribute("TableroEscrito", true)
			task.spawn(writeScore, player)
		end
	end
	player:GetAttributeChangedSignal("EstadoDatos"):Connect(onReady)
	onReady()
end

function Service.Start(playerData, fight)
	local ok, result = pcall(function() return DataStoreService:GetOrderedDataStore(Settings.StoreName) end)
	if ok then store = result else warn("[Tablero] " .. tostring(result)) end
	Players.PlayerAdded:Connect(leaderstats)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(leaderstats, player) end
	fight.OnWin = function(player)
		if playerData.AddWin(player) then
			writeScore(player)
			-- El tablero se vuelve a leer pronto para que la victoria se vea sin esperar el ciclo completo.
			nextRefresh = math.min(nextRefresh, os.clock() + 8)
		end
	end
	local list, foot = buildBoard()
	task.spawn(function()
		while true do
			if os.clock() >= nextRefresh then
				nextRefresh = os.clock() + Settings.RefreshSeconds
				refreshBoard(list, foot)
			end
			task.wait(1)
		end
	end)
end

return Service
