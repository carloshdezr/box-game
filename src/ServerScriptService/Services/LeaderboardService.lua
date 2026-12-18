-- Clasificación (2026-12-17; antes Top 10 de victorias del 2026-12-08).
-- 1) Tabla de la sesión de Roblox (arriba a la derecha): leaderstats con Rango y Victorias.
-- 2) Tres tablas globales en OrderedDataStores (una entrada por jugador, clave tostring(UserId)):
--    Victorias, Rango (rango y, para desempatar, la suma de stats) y Racha (mejor racha de victorias seguidas).
--    Los datos de verdad viven en PlayerDataService; estas tablas son copias para ordenar.
-- 3) Remote «Clasificacion»: el cliente pide el top 50 de las tres (servido desde la memoria del servidor).
-- 4) Tablero físico del lobby con el estilo de la interfaz nueva; rota entre las tres tablas.
-- Límites del DataStore: lecturas = 3 GetSortedAsync cada RefreshSeconds (1 por minuto con 180 s);
-- escrituras = máximo 1 por tabla y jugador cada WriteSeconds, y solo si el valor cambió.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local Stats = require(ReplicatedStorage.Config.Stats)
local SignKit = require(ReplicatedStorage:WaitForChild("SignKit"))
local Service = {}

local Settings = {
	RefreshSeconds = 180,
	WriteSeconds = 30,
	Size = 50, -- top que se lee y se manda al cliente
	BoardRows = 10, -- filas del tablero físico
	BoardCycleSeconds = 9, -- cada cuánto cambia de tabla el tablero físico
	BoardX = 60,
	BoardY = 7.2,
	BoardZ = 56, -- en el lobby, de cara a quien entra (frente a la tienda de cajas)
	BoardWidth = 12,
	BoardHeight = 9,
}
Service.Settings = Settings

-- Orden de las pestañas. Value(player) = número que se guarda; nil = aún no hay datos.
local Boards = {
	{ Id = "Victorias", Store = "BoxVictorias_v1", Title = "VICTORIAS",
		Value = function(player) return player:GetAttribute("Victorias") end },
	{ Id = "Rango", Store = "BoxRango_v1", Title = "RANGO",
		Value = function(player)
			local rank = table.find(Stats.RankOrder, player:GetAttribute("Rango"))
			if not rank then return nil end
			local power = 0
			for _, name in ipairs(Stats.Names) do power += player:GetAttribute(name) or 0 end
			return rank * 100000 + math.floor(power)
		end },
	{ Id = "Racha", Store = "BoxRacha_v1", Title = "RACHA DE VICTORIAS",
		Value = function(player) return player:GetAttribute("MejorRacha") end },
}
local BoardById = {}
for _, board in ipairs(Boards) do BoardById[board.Id] = board end

local names = {}
local rows = {} -- rows[id] = { { UserId, Name, Value } ... } ordenado de mayor a menor
local written = {} -- written[player][id] = último valor escrito
local updated = nil

local function testMode()
	return require(script.Parent.PlayerDataService).TestMode()
end

local function nameOf(userId)
	if names[userId] then return names[userId] end
	local online = Players:GetPlayerByUserId(userId)
	if online then names[userId] = online.DisplayName return online.DisplayName end
	local ok, result = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	names[userId] = ok and result or ("Jugador " .. userId)
	return names[userId]
end

-- Texto que se ve para un valor (el de Rango guarda rango y poder juntos).
function Service.Format(id, value)
	if id == "Rango" then
		local rank = Stats.RankOrder[math.floor(value / 100000)] or "—"
		return rank, value % 100000
	end
	return tostring(value), nil
end

---------------------------------------------------------------- escritura (con tope por jugador)
local function writeBoard(player, board)
	local value = board.Value(player)
	if not board.Ordered or type(value) ~= "number" or testMode() then return end
	written[player] = written[player] or {}
	if written[player][board.Id] == value then return end
	local ok, err = pcall(function()
		board.Ordered:UpdateAsync(tostring(player.UserId), function(old)
			if old == value then return nil end
			return value
		end)
	end)
	if ok then written[player][board.Id] = value else warn("[Clasificación] " .. tostring(err)) end
end

local pending = {}
local function scheduleWrite(player)
	if pending[player] or player:GetAttribute("EstadoDatos") ~= "Listo" then return end
	pending[player] = true
	task.delay(written[player] and Settings.WriteSeconds or 0, function()
		pending[player] = nil
		if player.Parent ~= Players then return end
		for _, board in ipairs(Boards) do writeBoard(player, board) end
	end)
end

-- Escribe Victorias ya (StudioDebug lo usa tras corregir datos de prueba).
function Service.WriteScore(player)
	writeBoard(player, BoardById.Victorias)
end

---------------------------------------------------------------- lectura
-- Junta el top leído con los valores en vivo de quienes están en el servidor (más frescos que la copia).
local function merge(board, list)
	local byUser = {}
	for _, row in ipairs(list) do byUser[row.UserId] = row end
	for _, player in ipairs(Players:GetPlayers()) do
		local value = player:GetAttribute("EstadoDatos") == "Listo" and board.Value(player)
		if type(value) == "number" and value > 0 then
			local row = byUser[player.UserId]
			if row then row.Value = value
			else table.insert(list, { UserId = player.UserId, Value = value }) end
		end
	end
	table.sort(list, function(a, b) return a.Value > b.Value end)
	while #list > Settings.Size do table.remove(list) end
	return list
end

local stored = {} -- última lectura del DataStore por tabla
local function refresh()
	for _, board in ipairs(Boards) do
		if board.Ordered then
			local ok, result = pcall(function() return board.Ordered:GetSortedAsync(false, Settings.Size):GetCurrentPage() end)
			if ok then
				local list = {}
				for _, entry in ipairs(result) do
					local userId = tonumber(entry.key)
					if userId and type(entry.value) == "number" and entry.value > 0 then
						table.insert(list, { UserId = userId, Value = entry.value })
					end
				end
				stored[board.Id] = list
			else
				warn("[Clasificación] " .. tostring(result))
			end
		end
	end
	updated = os.time()
end

local function rebuild()
	for _, board in ipairs(Boards) do
		local list = {}
		for _, row in ipairs(stored[board.Id] or {}) do table.insert(list, { UserId = row.UserId, Value = row.Value }) end
		list = merge(board, list)
		for _, row in ipairs(list) do row.Name = nameOf(row.UserId) end
		rows[board.Id] = list
	end
end

---------------------------------------------------------------- tablero físico (estilo de la interfaz nueva)
local function buildBoard()
	local origin = Building.Origin
	local model = Instance.new("Model")
	model.Name = "TableroVictorias"
	local board = Instance.new("Part")
	board.Name, board.Anchored, board.CanCollide, board.CanQuery = "Tablero", true, false, false
	board.Size = Vector3.new(Settings.BoardWidth, Settings.BoardHeight, 0.3)
	board.CFrame = CFrame.new(origin + Vector3.new(Settings.BoardX, Settings.BoardY, Settings.BoardZ))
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
	foot.CFrame = CFrame.new(origin + Vector3.new(Settings.BoardX, 0.75, Settings.BoardZ - 0.3))
	foot.Parent = model
	board.Transparency, board.CastShadow = 0, false
	board.Color, board.Material = Color3.fromRGB(28,42,50), Enum.Material.Metal
	local rim = Instance.new("Part")
	rim.Size, rim.CFrame, rim.Color = Vector3.new(Settings.BoardWidth,.16,.5), board.CFrame*CFrame.new(0,Settings.BoardHeight/2,0), Color3.fromRGB(33,172,163)
	rim.Anchored,rim.CanCollide,rim.CanTouch,rim.CanQuery,rim.CastShadow = true,false,false,false,false
	rim.Material,rim.Parent = Enum.Material.Neon,model
	local lamp = Instance.new("PointLight")
	lamp.Color,lamp.Brightness,lamp.Range,lamp.Parent = rim.Color,.7,9,rim
	board.Parent = model
	local PPS = 40
	local W, H = Settings.BoardWidth * PPS, Settings.BoardHeight * PPS -- 480 × 360
	local gui = SignKit.Surface(board, Enum.NormalId.Back, PPS)
	gui.Name = "Pantalla"
	local White = Color3.new(1, 1, 1)
	local Gold, Muted = Color3.fromRGB(255, 214, 107), Color3.fromRGB(170, 182, 204)
	local function frame(parent, x, y, w, h, skin, cut)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundTransparency = 0, 1
		f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		f.Parent = parent
		if skin then SignKit.Skin(f, skin, cut) end
		return f
	end
	local function text(parent, value, x, y, w, h, color, align, outline)
		local l = SignKit.Text(parent, "Texto", value, color, outline or 2)
		l.Position, l.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		l.TextXAlignment = align or Enum.TextXAlignment.Center
		return l
	end
	-- Marco dorado de ventana, título con líneas y tres pestañas como en la clasificación del HUD.
	local panel = frame(gui, 6, 34, W - 12, H - 40, "MarcoOro", 26)
	local plate = frame(gui, W * 0.16, 0, W * 0.68, 58)
	SignKit.Plate(plate, { Color = Color3.fromRGB(33, 172, 163), Icon = "Trofeo", Title = "CLASIFICACIÓN", Height = 58 })
	local tabs = {}
	local tw = (W - 60) / 3
	for i, info in ipairs(Boards) do
		local t = frame(panel, 18 + (i - 1) * (tw + 6), 34, tw, 30, "VidrioAcero", 9)
		tabs[i] = { Frame = t, Label = text(t, info.Id == "Racha" and "RACHA" or info.Title, 6, 3, tw - 12, 24, Muted) }
	end
	local list = {}
	local medals = { "CirculoOro", "CirculoAcero", "CirculoNaranja" }
	local rowH = 20
	for i = 1, Settings.BoardRows do
		local y = 72 + (i - 1) * (rowH + 1.6)
		local row = frame(panel, 16, y, W - 44, rowH, i <= 3 and "VidrioOro" or "VidrioAcero", 7)
		if medals[i] then SignKit.Sprite(row, medals[i], UDim2.fromOffset(25, 25), UDim2.fromOffset(18, rowH / 2), 3) end
		local place = text(row, tostring(i), 4, 2, 28, rowH - 4, White)
		place.ZIndex = 4
		list[i] = {
			Name = text(row, "—", 40, 2, W * 0.5, rowH - 4, White, Enum.TextXAlignment.Left),
			Value = text(row, "", W * 0.5, 2, W - 44 - W * 0.5 - 10, rowH - 4, Gold, Enum.TextXAlignment.Right),
		}
	end
	local footer = text(panel, "", 16, H - 40 - 22, W - 44, 13, Muted, nil, 1)
	model.Parent = workspace:FindFirstChild("GymFromRepo") or workspace
	return { Tabs = tabs, Rows = list, Footer = footer }
end

local function showBoard(screen, index)
	local board = Boards[index]
	for i, tab in ipairs(screen.Tabs) do
		SignKit.Skin(tab.Frame, i == index and "BotonNaranja" or "VidrioAcero", 9)
		tab.Label.TextColor3 = i == index and Color3.new(1, 1, 1) or Color3.fromRGB(170, 182, 204)
	end
	local list = rows[board.Id] or {}
	for i, line in ipairs(screen.Rows) do
		local row = list[i]
		line.Name.Text = row and row.Name or "—"
		if not row then
			line.Value.Text = ""
		elseif board.Id == "Rango" then
			local rank, power = Service.Format("Rango", row.Value)
			line.Value.Text = string.upper(rank) .. " · " .. power
		elseif board.Id == "Racha" then
			line.Value.Text = row.Value .. (row.Value == 1 and " seguida" or " seguidas")
		else
			line.Value.Text = tostring(row.Value)
		end
	end
	screen.Footer.Text = updated and ("Top " .. Settings.Size .. " en el botón CLASIFICACIÓN · se actualiza cada "
		.. math.floor(Settings.RefreshSeconds / 60) .. " min") or "Sin conexión a la clasificación"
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
	-- Cuando cargan sus datos se escribe su entrada; después, solo cuando cambia algo que sale en las tablas.
	for _, attribute in ipairs({ "EstadoDatos", "Victorias", "Rango", "MejorRacha", table.unpack(Stats.Names) }) do
		player:GetAttributeChangedSignal(attribute):Connect(function() scheduleWrite(player) end)
	end
	scheduleWrite(player)
end

function Service.Start(playerData, fight)
	for _, board in ipairs(Boards) do
		local ok, result = pcall(function() return DataStoreService:GetOrderedDataStore(board.Store) end)
		if ok then board.Ordered = result else warn("[Clasificación] " .. tostring(result)) end
	end
	Players.PlayerAdded:Connect(leaderstats)
	Players.PlayerRemoving:Connect(function(player) written[player] = nil pending[player] = nil end)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(leaderstats, player) end
	fight.OnWin = function(player)
		if playerData.AddWin(player) then
			-- La victoria se escribe ya (no espera el tope) y la tabla del servidor se rehace con el valor en vivo.
			written[player] = written[player] or {}
			for _, board in ipairs(Boards) do writeBoard(player, board) end
			rebuild()
		end
	end
	-- El cliente pide las tablas al abrir el panel (servidas desde memoria, no tocan el DataStore).
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local remote = remotes:FindFirstChild("Clasificacion") or Instance.new("RemoteFunction")
	remote.Name, remote.Parent = "Clasificacion", remotes
	local lastAsk = {}
	remote.OnServerInvoke = function(player)
		if lastAsk[player] and os.clock() - lastAsk[player] < 2 then return nil end
		lastAsk[player] = os.clock()
		return { Rows = rows, Updated = updated, Refresh = Settings.RefreshSeconds, Size = Settings.Size }
	end
	Players.PlayerRemoving:Connect(function(player) lastAsk[player] = nil end)
	local screen = buildBoard()
	task.spawn(function()
		local nextRefresh, nextRebuild, index = 0, 0, 0
		while true do
			if os.clock() >= nextRefresh then
				nextRefresh = os.clock() + Settings.RefreshSeconds
				refresh()
			end
			if os.clock() >= nextRebuild then
				nextRebuild = os.clock() + 15 -- valores en vivo de quienes están en el servidor
				rebuild()
			end
			index = index % #Boards + 1
			showBoard(screen, index)
			task.wait(Settings.BoardCycleSeconds)
		end
	end)
end

return Service
