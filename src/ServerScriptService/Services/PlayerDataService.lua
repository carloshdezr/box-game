local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Config = require(game:GetService("ReplicatedStorage").Config.Persistence)
local Stats = require(game:GetService("ReplicatedStorage").Config.Stats)
local Appearance = require(game:GetService("ReplicatedStorage").Config.Appearance)
local Schema = require(script.Parent.PlayerDataSchema)
local Musica = require(game:GetService("ReplicatedStorage").Config.Musica)

local Service = {}
local sessions = {}
local closing = false
local started = false
local store

local function status(player, value)
	player:SetAttribute("EstadoDatos", value)
end

local function publishVolume(player, audio)
	-- Jugadores nuevos: 30 % música y 60 % efectos (Config/Musica).
	player:SetAttribute("VolMusica", audio and audio.Musica or Musica.MusicaPorDefecto)
	player:SetAttribute("VolEfectos", audio and audio.Efectos or Musica.EfectosPorDefecto)
	player:SetAttribute("CamaraFija", audio ~= nil and audio.CamaraFija == true) -- No por defecto
end

local function publish(player, data)
	publishVolume(player, data.Audio)
	for _, name in ipairs(Stats.Names) do
		player:SetAttribute(name, Stats.FixedOf(name)) -- «solo pelea» (2026-12-21): todos pelean con los mismos stats
	end
	player:SetAttribute("Rango", data.Rango)
	player:SetAttribute("PuntosRango", data.PuntosRango)
	for _, field in ipairs(Appearance.Fields) do
		player:SetAttribute("Apariencia" .. field, data.Appearance and data.Appearance[field])
	end
	player:SetAttribute("AparienciaElegida", data.Appearance ~= nil)
	player:SetAttribute("Victorias", data.Victorias or 0)
	player:SetAttribute("RachaVictorias", data.Racha or 0) -- (la del personaje «Racha» es la del saco)
	player:SetAttribute("MejorRacha", data.MejorRacha or 0)
	player:SetAttribute("Monedas", data.Monedas or 0)
	local c = data.Cosmeticos
	player:SetAttribute("GuanteEquipado", c and c.Guante or nil)
	player:SetAttribute("RemateEquipado", c and c.Remate or nil)
	player:SetAttribute("FestejoEquipado", c and c.Festejo or nil)
	player:SetAttribute("AuraEquipada", c and c.Aura or nil)
	player:SetAttribute("EntradaEquipada", c and c.Entrada or nil)
	player:SetAttribute("PoseEquipada", c and c.Pose or nil)
	-- Guantes|Remates|Festejos (ids separados por comas).
	player:SetAttribute("Inventario", c and table.concat(c.Guantes or {}, ",") .. "|" .. table.concat(c.Remates or {}, ",")
		.. "|" .. table.concat(c.Festejos or {}, ",") .. "|" .. table.concat(c.Auras or {}, ",") .. "|" .. table.concat(c.Entradas or {}, ",") .. "|" .. table.concat(c.Poses or {}, ",") or "|||||")
end

-- La sesión conserva su destino hasta el último guardado, incluso al desconectarse.
local TEST_STORE = "BoxStudioOwner_v1"
function Service.IsOwnerTest(player)
	return game:GetService("RunService"):IsStudio() and game.PlaceId == 111090309292395
		and game.GameId == 10779249165 and Config.OwnerTestEnabled == true
		and player.UserId == 5033842342 and player.Name == "zToT1x"
		and Service.TestMode() == nil
end

local function prepareTest(data, catalog, season)
	data.Monedas = math.max(data.Monedas or 0,Config.OwnerTestCoins)
	local items = table.clone(data.Cosmeticos or {})
	for _,info in ipairs(catalog.Kinds) do
		local list = table.clone(items[info.List] or {})
		for _,item in ipairs(catalog[info.Items]) do
			if not table.find(list,item.Id) then table.insert(list,item.Id) end
		end
		items[info.List] = list
	end
	data.Cosmeticos = items
	data.Perfil = table.clone(data.Perfil or {})
	data.Perfil.Desbloqueado = true
	local t = data.Temporada and data.Temporada.Id == season.Id and table.clone(data.Temporada) or {Id=season.Id}
	t.Premium, t.XP, t.Libre, t.Pago = true, season.Levels * season.XPPerLevel, {}, {}
	for i=1,season.Levels do t.Libre[i], t.Pago[i] = i,i end
	data.Temporada = t
end

local function update(session, callback, deadline)
	for attempt = 1, Config.Attempts do
		if deadline and os.clock() >= deadline then
			return nil, false
		end
		local ok, result = pcall(function()
			return session.destination:UpdateAsync(session.key, callback)
		end)
		if ok then
			return result, true
		end
		warn("[PlayerData] DataStore falló (intento " .. attempt .. "): " .. tostring(result))
		if attempt < Config.Attempts then
			local remaining = deadline and (deadline - os.clock()) or Config.RetrySeconds
			if remaining <= 0 then break end
			task.wait(math.min(Config.RetrySeconds, remaining))
		end
	end
	return nil, false
end

local function validLock(lock)
	return type(lock) == "table" and type(lock.Id) == "string"
		and type(lock.Expires) == "number" and lock.Expires == lock.Expires
		and math.abs(lock.Expires) < math.huge
end

local function save(player, session, release)
	while session.busy do
		task.wait(Config.PollSeconds)
	end
	if not session.loaded or session.released then
		return
	end
	session.busy = true
	local snapshot = table.clone(session.data)
	local result = update(session, function(old)
		if not Schema.Validate(old) or not validLock(old.Session)
			or old.Session.Id ~= session.id then
			return nil
		end
		local record = table.clone(snapshot)
		if not release then
			record.Session = { Id = session.id, Expires = os.time() + Config.SessionLeaseSeconds }
		end
		return record
	end)
	session.busy = false
	if result then
		session.released = release
		status(player, "Listo")
		return true
	else
		-- A failed save may be temporary. The next autosave still verifies ownership.
		status(player, "Error")
	end
end

local function finish(player, session)
	if session.finishing then
		return
	end
	session.finishing = true
	while session.loading do
		task.wait(Config.PollSeconds)
	end
	save(player, session, true)
	if sessions[player] == session then
		sessions[player] = nil
	end
end

local function load(player)
	if closing or sessions[player] then
		return
	end
	local session = { id = HttpService:GenerateGUID(false), key = "Player_" .. player.UserId,
		loading = true, loaded = false, data = Schema.New() }
	sessions[player] = session
	status(player, "Cargando")
	-- Red de seguridad (2026-12-21): si el DataStore no contesta, no dejar al jugador en «Cargando» para siempre.
	task.delay(Config.LockWaitSeconds + Config.LoadGiveUpExtraSeconds, function()
		if sessions[player] == session and session.loading then
			warn("[PlayerData] La carga no terminó a tiempo para " .. player.Name .. "; se juega sin guardar")
			status(player, "Error")
		end
	end)
	local test = Service.IsOwnerTest(player)
	local seed, catalog, season
	if test then
		-- Resolver los módulos antes del callback de UpdateAsync, que no puede ceder.
		catalog = require(game.ReplicatedStorage.Config.Cosmetics)
		season = require(game.ReplicatedStorage.Config.Monetizacion).Season
		-- No escribir en el almacén normal, ni siquiera para tomar el candado.
		local ok, destination = pcall(function()
			assert(TEST_STORE ~= Config.StoreName, "Almacenes sin aislar")
			local sandbox = DataStoreService:GetDataStore(TEST_STORE)
			if sandbox:GetAsync(session.key) == nil then
				seed = store:GetAsync(session.key)
				assert(seed and Schema.Validate(seed), "Perfil de origen no disponible")
				seed = table.clone(seed)
				seed.Session = nil
			end
			return sandbox
		end)
		if not ok then
			session.loading = false
			status(player,"Error")
			warn("[PlayerData] Prueba aislada sin acceso: "..tostring(destination))
			return
		end
		session.destination = destination
	else
		session.destination = store
	end
	local deadline = os.clock() + Config.LockWaitSeconds
	local blockedBySession = false
	local function acquire(old)
		-- UpdateAsync may invoke the callback multiple times; only its last result counts.
		blockedBySession = false
		if closing or player.Parent ~= Players or os.clock() >= deadline then
			return nil
		end
		if old == nil then
			if test and not seed then return nil end
			old = seed or Schema.New()
		elseif not Schema.Validate(old) then
			return nil
		end
		if old.Session ~= nil then
			if not validLock(old.Session) then
				return nil
			end
			if old.Session.Id ~= session.id and old.Session.Expires > os.time() then
				blockedBySession = true
				return nil
			end
		end
		local nextRecord = table.clone(old)
		if test then
			prepareTest(nextRecord,catalog,season)
			if not Schema.Validate(nextRecord) then return nil end
		end
		nextRecord.Session = { Id = session.id, Expires = os.time() + Config.SessionLeaseSeconds }
		return nextRecord
	end
	local record
	while not closing and player.Parent == Players and os.clock() < deadline do
		local requestOk
		record, requestOk = update(session, acquire, deadline)
		if record or not requestOk or not blockedBySession then break end
		local remaining = deadline - os.clock()
		if remaining <= 0 then break end
		task.wait(math.min(Config.LockRetrySeconds, remaining))
	end
	if record then
		session.data = table.clone(record)
		session.data.Session = nil
		session.loaded = true
		-- «Solo pelea» (2026-12-21): el rango sale de los puntos de rango (victorias PvP + bonos por racha).
		-- A quien ya tenía datos se le respeta su rango o se le sube; nunca se le baja.
		local data = session.data
		data.PuntosRango = math.max(data.PuntosRango or 0, data.Victorias or 0)
		data.Rango = Stats.HigherRank(data.Rango, Stats.RankFor(data.PuntosRango))
	end
	session.loading = false
	publish(player, session.data)
	status(player, session.loaded and "Listo" or "Error")
	if closing or player.Parent ~= Players then
		finish(player, session)
	end
end

-- Server-only API. Attributes are a view, never the persistence source.
function Service.GetSnapshot(player)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing then
		return nil
	end
	local snapshot = table.clone(session.data)
	for _, name in ipairs(Stats.Names) do snapshot[name] = Stats.FixedOf(name) end -- stats fijos para pelear y para el físico
	if snapshot.Appearance then snapshot.Appearance = table.clone(snapshot.Appearance) end
	return snapshot
end

function Service.SetAppearance(player, choice)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing
		or player:GetAttribute("EstadoDatos") ~= "Listo" or session.data.Appearance
		or not Appearance.Validate(choice) then return false end
	-- Copy input before yielding; selection is immutable and cannot race a second request.
	session.data.Appearance = table.clone(choice)
	publish(player, session.data)
	save(player, session, false)
	return true
end

-- «Solo pelea» (2026-12-21): los stats ya no cambian (todos pelean con Stats.Fixed). Se deja la función para que
-- nada truene si alguien la llama, pero no guarda nada.
function Service.SetStat(player, name, value)
	if true then return false end
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing
		or player:GetAttribute("EstadoDatos") ~= "Listo" then
		return false
	end
	if not table.find(Stats.Names, name) or type(value) ~= "number"
		or value ~= value or math.abs(value) == math.huge then
		return false
	end
	session.data[name] = math.clamp(value, Stats.InitialStat, Stats.RankCaps[session.data.Rango])
	publish(player, session.data)
	return true
end

-- Suma una victoria PvP (2026-12-21, «solo pelea»): victoria, racha, puntos de rango (+ bono por racha) y rango.
-- Contra Beto no se llama. Devuelve las victorias, los puntos ganados y el rango nuevo si subió.
function Service.AddWin(player)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing
		or player:GetAttribute("EstadoDatos") ~= "Listo" then
		return nil
	end
	local data = session.data
	data.Victorias = (data.Victorias or 0) + 1
	-- Racha de victorias seguidas (2026-12-17, clasificación): campos opcionales Racha y MejorRacha.
	data.Racha = (data.Racha or 0) + 1
	data.MejorRacha = math.max(data.MejorRacha or 0, data.Racha)
	local gained = Stats.PointsPerWin + (Stats.StreakBonus[data.Racha] or 0)
	data.PuntosRango = (data.PuntosRango or 0) + gained
	local before = data.Rango
	data.Rango = Stats.HigherRank(data.Rango, Stats.RankFor(data.PuntosRango))
	publish(player, data)
	return data.Victorias, gained, data.Rango ~= before and data.Rango or nil
end

-- Una pelea perdida corta la racha de victorias (la mejor racha se queda).
function Service.EndStreak(player)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing or (session.data.Racha or 0) == 0
		or player:GetAttribute("EstadoDatos") ~= "Listo" then
		return
	end
	session.data.Racha = 0
	publish(player, session.data)
end

-- Solo pruebas (StudioDebug): deja Victorias en un número (para deshacer victorias de prueba).
function Service.SetWins(player, value)
	local session = sessions[player]
	if not session or not session.loaded or type(value) ~= "number" or value < 0 then return false end
	session.data.Victorias = math.floor(value)
	publish(player, session.data)
	return true
end

-- Economía (2026-12-09). Solo cosméticos y monedas; nunca toca stats ni rango.
local function ready(player)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing
		or player:GetAttribute("EstadoDatos") ~= "Listo" then
		return nil
	end
	return session
end

function Service.GetCoins(player)
	local session = ready(player)
	return session and (session.data.Monedas or 0) or nil
end

function Service.AddCoins(player, amount)
	local session = ready(player)
	if not session or type(amount) ~= "number" or amount ~= amount or amount <= 0 then return nil end
	session.data.Monedas = (session.data.Monedas or 0) + math.floor(amount)
	publish(player, session.data)
	return session.data.Monedas
end

function Service.SpendCoins(player, amount)
	local session = ready(player)
	if not session or type(amount) ~= "number" or amount < 0 or (session.data.Monedas or 0) < amount then return false end
	session.data.Monedas = (session.data.Monedas or 0) - math.floor(amount)
	publish(player, session.data)
	return true
end

local LISTS = { Guante = "Guantes", Remate = "Remates", Festejo = "Festejos", Aura = "Auras", Entrada = "Entradas", Pose = "Poses" }
function Service.Owns(player, kind, id)
	-- Exclusivos VIP (Config/Cosmetics → VIP): son de quien tenga el pase, mientras lo tenga.
	local item = require(game.ReplicatedStorage.Config.Cosmetics).Item(kind, id)
	if item and item.VIP then return player:GetAttribute("PaseVIP") == true end
	local session = ready(player)
	local c = session and session.data.Cosmeticos
	return c ~= nil and LISTS[kind] ~= nil and table.find(c[LISTS[kind]] or {}, id) ~= nil
end

-- Agrega un objeto. Devuelve true si es nuevo, false si ya lo tenía, nil si no se pudo.
function Service.GrantItem(player, kind, id)
	local session = ready(player)
	if not session or not LISTS[kind] or type(id) ~= "string" then return nil end
	session.data.Cosmeticos = session.data.Cosmeticos or { Guantes = {}, Remates = {}, Festejos = {} }
	local list = session.data.Cosmeticos[LISTS[kind]] or {}
	session.data.Cosmeticos[LISTS[kind]] = list
	if table.find(list, id) then return false end
	table.insert(list, id)
	publish(player, session.data)
	return true
end

-- Equipa un objeto que tienes (o el de siempre, que todos tienen: defaultId).
function Service.Equip(player, kind, id, defaultId)
	local session = ready(player)
	if not session or not LISTS[kind] then return false end
	local item = require(game.ReplicatedStorage.Config.Cosmetics).Item(kind,id)
	if id ~= defaultId and not (item and item.Free) and not Service.Owns(player, kind, id) then return false end
	session.data.Cosmeticos = session.data.Cosmeticos or { Guantes = {}, Remates = {}, Festejos = {} }
	session.data.Cosmeticos[kind] = id ~= defaultId and id or nil
	publish(player, session.data)
	return true
end

-- Compras con Robux: recibos ya entregados (se guardan los últimos 200) para no dar dos veces.
function Service.HasReceipt(player, receiptId)
	local session = ready(player)
	return session ~= nil and table.find(session.data.Recibos or {}, receiptId) ~= nil
end

function Service.AddReceipt(player, receiptId)
	local session = ready(player)
	if not session then return false end
	session.data.Recibos = session.data.Recibos or {}
	table.insert(session.data.Recibos, receiptId)
	while #session.data.Recibos > 200 do table.remove(session.data.Recibos, 1) end
	return true
end

-- Monetización (2026-12-18): Boosts, Perfil y Temporada. Devuelve una copia (nil si no hay sesión lista).
local function deepCopy(value)
	if type(value) ~= "table" then return value end
	local copy = {}
	for k, v in pairs(value) do copy[k] = deepCopy(v) end
	return copy
end
local FIELDS = { Boosts = true, Perfil = true, Temporada = true, Peleas = true, Audio = true, Comunidad = true }
function Service.GetField(player, field)
	local session = ready(player)
	if not session or not FIELDS[field] then return nil, false end
	return deepCopy(session.data[field]), true
end
-- Guarda el campo solo si es válido (si no, el registro no se podría volver a cargar).
function Service.SetField(player, field, value)
	local session = ready(player)
	if not session or not FIELDS[field] then return false end
	if value ~= nil and not Schema.ValidField(field, value) then
		warn("[PlayerData] valor no válido para " .. field)
		return false
	end
	session.data[field] = deepCopy(value)
	if field == "Audio" then publishVolume(player, value) end
	return true
end
-- Boost activo (x2 monedas o x2 entrenamiento comprado por 15 min).
function Service.BoostActive(player, name)
	local session = sessions[player]
	local boosts = session and session.loaded and session.data.Boosts
	return boosts ~= nil and (boosts[name] or 0) > os.time()
end

-- Multiplicador de entrenamiento (boost x2 de 15 min). No cambia el tope de stats del rango.
function Service.TrainingBoost(player)
	if not Service.BoostActive(player, "Entreno") then return 1 end
	return require(game:GetService("ReplicatedStorage").Config.Monetizacion).TrainingMultiplier
end

-- Solo pruebas en Studio: borra los campos de economía (el registro queda como antes de existir).
function Service.ResetEconomy(player)
	local session = ready(player)
	if not session then return false end
	session.data.Monedas, session.data.Cosmeticos, session.data.Recibos = nil, nil, nil
	session.data.Boosts, session.data.Perfil, session.data.Temporada = nil, nil, nil
	publish(player, session.data)
	return true
end

-- Guarda ya (las compras con Robux solo se confirman cuando quedaron guardadas).
function Service.SaveNow(player)
	local session = ready(player)
	if not session then return false end
	return save(player, session, false) == true
end

-- Cambia el rango (por ahora solo lo usa StudioDebug para probar los candados; en la Fase 5 lo usarán
-- las peleas). Si bajas de rango, los stats se recortan al tope del nuevo rango para que el guardado
-- siga siendo válido.
function Service.SetRank(player, rank)
	local session = sessions[player]
	if not session or not session.loaded or session.finishing or closing
		or player:GetAttribute("EstadoDatos") ~= "Listo" or not Stats.RankCaps[rank] then
		return false
	end
	session.data.Rango = rank
	for _, name in ipairs(Stats.Names) do
		session.data[name] = math.min(session.data[name], Stats.RankCaps[rank])
	end
	publish(player, session.data)
	return true
end

-- Solo Studio: con el atributo ServerStorage.DatosPrueba puesto antes de Play, los datos viven en memoria y
-- NADA se escribe en el DataStore. "nuevo" = jugador nuevo; "copia" = empieza con una copia de los datos reales.
function Service.TestMode()
	local mode = game:GetService("RunService"):IsStudio() and game:GetService("ServerStorage"):GetAttribute("DatosPrueba")
	return (mode == "nuevo" or mode == "copia") and mode or nil
end

local function memoryStore(real, mode)
	local records = {}
	return { UpdateAsync = function(_, key, callback)
		if records[key] == nil and mode == "copia" and real then
			local record = real:GetAsync(key)
			if record then record.Session = nil end
			records[key] = record
		end
		local result = callback(records[key])
		if result ~= nil then records[key] = result end
		return result
	end }
end

function Service.Start()
	if started then return end
	started = true
	-- GetDataStore can fail in an unpublished place; load then fails safely too.
	assert(Config.StoreName ~= TEST_STORE, "El almacén de pruebas no puede usarse en producción")
	local ok, result = pcall(function() return DataStoreService:GetDataStore(Config.StoreName) end)
	if ok then store = result else warn("[PlayerData] " .. tostring(result)) end
	local mode = Service.TestMode()
	if mode then
		store = memoryStore(store, mode)
		print("[PlayerData] Datos de prueba en memoria (" .. mode .. "): no se guarda nada")
	end
	Players.PlayerAdded:Connect(load)
	Players.PlayerRemoving:Connect(function(player)
		local session = sessions[player]
		if session then finish(player, session) end
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(load, player)
	end
	task.spawn(function()
		while not closing do
			task.wait(Config.AutosaveSeconds)
			if closing then break end
			for player, session in pairs(sessions) do
				if session.loaded and not session.finishing and not session.busy then
					task.spawn(save, player, session, false)
				end
			end
		end
	end)
	game:BindToClose(function()
		closing = true
		local deadline = os.clock() + Config.CloseWaitSeconds
		for player, session in pairs(sessions) do
			task.spawn(finish, player, session)
		end
		while next(sessions) and os.clock() < deadline do
			task.wait(Config.PollSeconds)
		end
		if next(sessions) then warn("[PlayerData] Cierre con guardados pendientes") end
	end)
end

return Service
