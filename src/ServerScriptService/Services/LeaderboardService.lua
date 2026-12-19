-- Clasificación (2026-12-17; antes Top 10 de victorias del 2026-12-08).
-- 1) Tabla de la sesión de Roblox (arriba a la derecha): leaderstats con Rango y Victorias.
-- 2) Tres tablas globales en OrderedDataStores (una entrada por jugador, clave tostring(UserId)):
--    Victorias, Rango (rango y, para desempatar, la suma de stats) y Racha (mejor racha de victorias seguidas).
--    Los datos de verdad viven en PlayerDataService; estas tablas son copias para ordenar.
-- 3) Remote «Clasificacion»: el cliente pide el top 50 de las tres (servido desde la memoria del servidor).
-- 4) Tres tableros altos en la pared del lobby (2026-12-18, Config/Plaza.lua → Boards): Victorias, Rango y Fuerza,
--    cada uno fijo en su tabla, con el top 3 en oro, plata y bronce. Fuerza solo se ve en el tablero, no en el HUD.
-- Límites del DataStore: lecturas = 3 GetSortedAsync cada RefreshSeconds (1 por minuto con 180 s);
-- escrituras = máximo 1 por tabla y jugador cada WriteSeconds, y solo si el valor cambió.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = require(ReplicatedStorage.Config.Stats)
local SignKit = require(ReplicatedStorage:WaitForChild("SignKit"))
local Service = {}

local Settings = {
	RefreshSeconds = 180,
	WriteSeconds = 30,
	Size = 50, -- top que se lee y se manda al cliente
	BoardRows = 10, -- filas del tablero físico
	BoardCycleSeconds = 9, -- cada cuánto se repintan los tableros con los valores en vivo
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
	{ Id = "Fuerza", Store = "BoxFuerza_v1", Title = "FUERZA",
		Value = function(player)
			local value = player:GetAttribute("Fuerza")
			return type(value) == "number" and math.floor(value) or nil
		end },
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

---------------------------------------------------------------- tableros de la pared del lobby
local Plaza = require(ReplicatedStorage.Config.Plaza)
local Podium = { Color3.fromRGB(222, 176, 72), Color3.fromRGB(176, 182, 192), Color3.fromRGB(176, 110, 62) } -- oro, plata, bronce

local function part(model, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = model
	return p
end

-- Un tablero alto: panel oscuro con marco de madera y latón, foco cálido encima y la tabla en una SurfaceGui.
local function buildWallBoard(model, info)
	local W, H = Plaza.BoardSize.X, Plaza.BoardSize.Y
	local base = CFrame.lookAt(info.Position, info.Position + info.Facing) -- -Z local = hacia la plaza
	local center = base * CFrame.new(0, Plaza.BoardLift + H / 2, 0)
	local wood, brass = Color3.fromRGB(92, 62, 44), Color3.fromRGB(196, 150, 82)
	part(model, "MarcoTablero", Vector3.new(W + 0.8, H + 0.8, 0.5), center * CFrame.new(0, 0, 0.35), wood, Enum.Material.Wood)
	part(model, "OrillaTablero", Vector3.new(W + 0.3, H + 0.3, 0.3), center * CFrame.new(0, 0, 0.12), brass, Enum.Material.Metal)
	local board = part(model, "Tablero", Vector3.new(W, H, 0.3), center, Color3.fromRGB(28, 34, 40), Enum.Material.Metal)
	part(model, "RepisaTablero", Vector3.new(W + 1.2, 0.4, 0.9), center * CFrame.new(0, -H / 2 - 0.6, -0.2), wood, Enum.Material.Wood)
	-- Foco de galería: lo único que da luz al tablero.
	local arm = part(model, "BrazoFoco", Vector3.new(0.2, 0.2, 1.6), center * CFrame.new(0, H / 2 + 0.7, -0.8), Color3.fromRGB(43, 38, 36), Enum.Material.Metal)
	local lamp = part(model, "FocoTablero", Vector3.new(W * 0.7, 0.3, 0.5), arm.CFrame * CFrame.new(0, -0.1, -0.8), Color3.fromRGB(255, 214, 160), Enum.Material.Neon)
	local spot = Instance.new("SpotLight")
	spot.Face, spot.Angle, spot.Range, spot.Brightness, spot.Color = Enum.NormalId.Bottom, 80, 18, 1.2, Color3.fromRGB(255, 214, 170)
	spot.Shadows, spot.Parent = false, lamp

	local PPS = 40
	local PW, PH = W * PPS, H * PPS
	local gui = SignKit.Surface(board, Enum.NormalId.Front, PPS)
	gui.Name = "Pantalla"
	local White, Muted = Color3.new(1, 1, 1), Color3.fromRGB(190, 196, 206)
	local function text(parent, value, x, y, w, h, color, align, outline)
		local l = SignKit.Text(parent, "Texto", value, color, outline or 2)
		l.Position, l.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		l.TextXAlignment = align or Enum.TextXAlignment.Center
		return l
	end
	local plate = Instance.new("Frame")
	plate.BackgroundTransparency, plate.Position, plate.Size = 1, UDim2.fromOffset(8, 10), UDim2.fromOffset(PW - 16, 74)
	plate.Parent = gui
	SignKit.Plate(plate, { Color = info.Color, Icon = info.Icon, Title = info.Title, Height = 74 })
	local rows = {}
	local top, gap = 104, 6
	local bigH = 58
	local smallH = math.floor((PH - top - 40 - 3 * (bigH + gap)) / 7) - gap
	local y = top
	for i = 1, Settings.BoardRows do
		local h = i <= 3 and bigH or smallH
		local row = Instance.new("Frame")
		row.BorderSizePixel, row.Position, row.Size = 0, UDim2.fromOffset(10, y), UDim2.fromOffset(PW - 20, h)
		row.BackgroundColor3 = Podium[i] or Color3.fromRGB(44, 50, 58)
		row.BackgroundTransparency = Podium[i] and 0.05 or 0.25
		row.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius, corner.Parent = UDim.new(0, 10), row
		if Podium[i] then
			local stroke = Instance.new("UIStroke")
			stroke.Color, stroke.Thickness, stroke.Parent = Podium[i]:Lerp(Color3.new(1, 1, 1), 0.45), 2, row
		end
		local ink = Podium[i] and Color3.fromRGB(30, 22, 14) or White
		local place = text(row, tostring(i), 4, 4, 36, h - 8, ink, nil, Podium[i] and 0 or 2)
		place.TextStrokeTransparency = Podium[i] and 1 or place.TextStrokeTransparency
		-- Nombre y valor en cajas separadas con aire entre ellas (TextScaled no debe juntarlos).
		local valueW = 66
		local name = text(row, "—", 42, h * 0.18, PW - 20 - 42 - valueW - 10, h * 0.64, ink, Enum.TextXAlignment.Left, Podium[i] and 0 or 2)
		local value = text(row, "", PW - 20 - valueW - 6, h * 0.18, valueW, h * 0.64, Podium[i] and ink or Color3.fromRGB(255, 214, 107), Enum.TextXAlignment.Right, Podium[i] and 0 or 2)
		if Podium[i] then name.TextStrokeTransparency, value.TextStrokeTransparency = 1, 1 end
		rows[i] = { Name = name, Value = value }
		y += h + gap
	end
	local footer = text(gui, "", 10, PH - 34, PW - 20, 24, Muted, nil, 1)
	return { Id = info.Id, Rows = rows, Footer = footer }
end

local function buildBoards()
	local model = Instance.new("Model")
	model.Name = "TablerosClasificacion"
	local screens = {}
	for _, info in ipairs(Plaza.Boards) do
		if BoardById[info.Id] then table.insert(screens, buildWallBoard(model, info)) end
	end
	model.Parent = workspace:FindFirstChild("GymFromRepo") or workspace
	return screens
end

local function showBoard(screen)
	local id = screen.Id
	local list = rows[id] or {}
	for i, line in ipairs(screen.Rows) do
		local row = list[i]
		line.Name.Text = row and row.Name or "—"
		if not row then
			line.Value.Text = ""
		elseif id == "Rango" then
			local rank = Service.Format("Rango", row.Value)
			line.Value.Text = string.upper(rank)
		elseif id == "Racha" then
			line.Value.Text = row.Value .. (row.Value == 1 and " seguida" or " seguidas")
		else
			line.Value.Text = tostring(row.Value)
		end
	end
	screen.Footer.Text = updated and ("se actualiza cada " .. math.floor(Settings.RefreshSeconds / 60) .. " min") or "sin conexión a la clasificación"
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
	local screens = buildBoards()
	task.spawn(function()
		local nextRefresh, nextRebuild = 0, 0
		while true do
			if os.clock() >= nextRefresh then
				nextRefresh = os.clock() + Settings.RefreshSeconds
				refresh()
			end
			if os.clock() >= nextRebuild then
				nextRebuild = os.clock() + 15 -- valores en vivo de quienes están en el servidor
				rebuild()
			end
			for _, screen in ipairs(screens) do showBoard(screen) end
			task.wait(Settings.BoardCycleSeconds)
		end
	end)
end

return Service
