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
local SignKit = require(ReplicatedStorage:WaitForChild("SignKit"))
local Service = {}

local Settings = {
	StoreName = "BoxVictorias_v1",
	RefreshSeconds = 180,
	Size = 10,
	-- Tablero de pie en el lado oeste del gimnasio (donde estaba el ring 1), mirando a la entrada.
	BoardX = 60,
	BoardY = 7.2,
	BoardZ = 56, -- en el lobby, de cara a quien entra (frente a la tienda de cajas)
	BoardWidth = 12,
	BoardHeight = 9,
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
	if not store or type(wins) ~= "number" or require(script.Parent.PlayerDataService).TestMode() then return end
	local ok, err = pcall(function()
		store:UpdateAsync(tostring(player.UserId), function(old)
			if old == wins then return nil end
			return wins
		end)
	end)
	if not ok then warn("[Tablero] " .. tostring(err)) end
end

-- Escribe el valor actual de Victorias en el tablero global (StudioDebug lo usa tras corregir datos de prueba).
function Service.WriteScore(player)
	writeScore(player)
	nextRefresh = math.min(nextRefresh, os.clock() + 2)
end

---------------------------------------------------------------- tablero físico
local function buildBoard()
	local N = Building.North
	local origin = Building.Origin
	local model = Instance.new("Model")
	model.Name = "TableroVictorias"
	-- Tablero estilo juegos populares: panel azul redondo con borde blanco sobre una pieza invisible, título en
	-- placa dorada con trofeo, medallas de metal y letra gruesa con contorno (antes: caja negra con marco).
	local board = Instance.new("Part")
	board.Name, board.Anchored, board.CanCollide, board.CanQuery = "Tablero", true, false, false
	board.Size = Vector3.new(Settings.BoardWidth, Settings.BoardHeight, 0.3)
	board.CFrame = CFrame.new(origin + Vector3.new(Settings.BoardX, Settings.BoardY, Settings.BoardZ or (N + 0.8)))
	-- Dos patas de metal hasta el piso.
	for _, dx in ipairs({ -Settings.BoardWidth / 2 + 1, Settings.BoardWidth / 2 - 1 }) do
		local legHeight = Settings.BoardY - Settings.BoardHeight / 2 + 1
		local leg = Instance.new("Part")
		leg.Name, leg.Anchored, leg.CanCollide = "Pata", true, true
		leg.Size, leg.Color, leg.Material = Vector3.new(0.5, legHeight + 0.6, 0.5), Theme.Gym.Steel, Enum.Material.Metal
		leg.CFrame = board.CFrame * CFrame.new(dx, -Settings.BoardHeight / 2 - legHeight / 2 + 0.6, -0.3)
		leg.Parent = model
	end
	local foot = Instance.new("Part")
	foot.Name, foot.Anchored, foot.CanCollide = "Base", true, true
	foot.Size, foot.Color, foot.Material = Vector3.new(Settings.BoardWidth, 0.5, 2.4), Theme.Gym.Steel, Enum.Material.Metal
	foot.CFrame = CFrame.new(origin + Vector3.new(Settings.BoardX, 0.75, (Settings.BoardZ or N) - 0.3))
	foot.Parent = model
	board.Transparency, board.CastShadow = 1, false
	board.Parent = model
	local PPS = 40
	local gui = SignKit.Surface(board, Enum.NormalId.Back, PPS)
	gui.Name = "Pantalla"
	local UI = Theme.UI
	local ink = Color3.fromRGB(16, 18, 32)
	local function outline(object, thickness, contextual)
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = contextual and ink or Color3.new(1, 1, 1), thickness
		stroke.ApplyStrokeMode = contextual and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
		stroke.Parent = object
	end
	local function round(object, radius)
		local corner = Instance.new("UICorner")
		corner.CornerRadius, corner.Parent = radius or UDim.new(0, 36), object
	end
	local function label(parent, text, size, position, color, align)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Text, l.TextScaled = 1, text, true
		l.Size, l.Position, l.TextColor3 = size, position, color
		l.Font, l.TextXAlignment = UI.TitleFont, align or Enum.TextXAlignment.Center
		l.ZIndex, l.Parent = 3, parent
		outline(l, 3, true)
		return l
	end
	local panel = Instance.new("Frame")
	panel.Name, panel.BorderSizePixel = "Panel", 0
	panel.Position, panel.Size = UDim2.fromScale(0.02, 0.1), UDim2.fromScale(0.96, 0.88)
	panel.Parent = gui
	SignKit.Skin(panel, "MarcoAcero", 44)
	local header = Instance.new("Frame")
	header.Name, header.BackgroundTransparency = "Titulo", 1
	header.AnchorPoint, header.Position, header.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), UDim2.fromScale(0.78, 0.17)
	header.Parent = gui
	SignKit.Plate(header, { Color = UI.Gold, Icon = "Trofeo", Title = "TOP 10 · VICTORIAS", Height = Settings.BoardHeight * 0.17 * PPS })
	local list = {}
	local medals = { "CirculoOro", "CirculoAcero", "CirculoNaranja" }
	for i = 1, Settings.Size do
		local y = 0.13 + (i - 1) * 0.076
		local row = Instance.new("Frame")
		row.BorderSizePixel, row.Size, row.Position = 0, UDim2.fromScale(0.9, 0.068), UDim2.fromScale(0.05, y)
		row.BackgroundColor3, row.BackgroundTransparency = Color3.new(1, 1, 1), i <= 3 and 0.78 or 0.88
		row.Parent = panel
		round(row, UDim.new(1, 0))
		local place = label(row, tostring(i), UDim2.fromScale(0.1, 0.9), UDim2.fromScale(0.015, 0.05), Color3.new(1, 1, 1))
		place.Name = "Puesto"
		if medals[i] then SignKit.Sprite(row, medals[i], UDim2.fromScale(0.12, 1.3), UDim2.fromScale(0.065, 0.5), 1) end
		local name = label(row, "—", UDim2.fromScale(0.64, 0.78), UDim2.fromScale(0.14, 0.11), Color3.new(1, 1, 1), Enum.TextXAlignment.Left)
		local wins = label(row, "", UDim2.fromScale(0.2, 0.86), UDim2.fromScale(0.77, 0.07), UI.Gold, Enum.TextXAlignment.Right)
		list[i] = { name = name, wins = wins, crown = SignKit.Sprite(row, "Corona", UDim2.fromScale(0.07, 0.8), UDim2.fromScale(0.78, 0.5)) }
		list[i].crown.Visible = false
	end
	local foot = label(panel, "", UDim2.fromScale(0.9, 0.05), UDim2.fromScale(0.05, 0.9), UI.Muted)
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
		line.crown.Visible = row ~= nil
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
