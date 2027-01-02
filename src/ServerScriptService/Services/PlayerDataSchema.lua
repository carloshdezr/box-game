local Config = require(game:GetService("ReplicatedStorage").Config.Stats)
local Persistence = require(game:GetService("ReplicatedStorage").Config.Persistence)
local Appearance = require(game:GetService("ReplicatedStorage").Config.Appearance)
local Schema = {}

local function validNumber(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Schema.New()
	local data = { Version = Persistence.SchemaVersion, Rango = Config.InitialRank,
		PuntosRango = Config.InitialRankPoints }
	for _, name in ipairs(Config.Names) do
		data[name] = Config.InitialStat
	end
	return data
end

-- Invalid or newer records are rejected, never replaced with defaults.
function Schema.Validate(data)
	if type(data) ~= "table" or data.Version ~= Persistence.SchemaVersion
		or not Config.RankCaps[data.Rango] or not validNumber(data.PuntosRango)
		or data.PuntosRango < 0 or data.PuntosRango % 1 ~= 0 then
		return false
	end
	for _, name in ipairs(Config.Names) do
		if not validNumber(data[name]) or data[name] < Config.InitialStat
			or data[name] > Config.RankCaps[data.Rango] then
			return false
		end
	end
	-- Optional field keeps every v1 record compatible; invalid choices fail closed.
	if data.Appearance ~= nil and not Appearance.Validate(data.Appearance) then return false end
	-- Victorias (2026-12-08): campo opcional, entero >= 0. Los registros sin él siguen siendo válidos.
	if data.Victorias ~= nil and (not validNumber(data.Victorias) or data.Victorias < 0 or data.Victorias % 1 ~= 0) then
		return false
	end
	-- Racha y MejorRacha (2026-12-17): opcionales, enteros >= 0.
	for _, field in ipairs({ "Racha", "MejorRacha" }) do
		local value = data[field]
		if value ~= nil and (not validNumber(value) or value < 0 or value % 1 ~= 0) then return false end
	end
	-- Economía (2026-12-09): campos opcionales nuevos. Los registros sin ellos siguen siendo válidos.
	if data.Monedas ~= nil and (not validNumber(data.Monedas) or data.Monedas < 0 or data.Monedas % 1 ~= 0) then
		return false
	end
	local function stringList(list, max)
		if type(list) ~= "table" or #list > max then return false end
		for key, value in pairs(list) do
			if type(key) ~= "number" or type(value) ~= "string" or #value > 40 then return false end
		end
		return true
	end
	if data.Cosmeticos ~= nil then
		local c = data.Cosmeticos
		if type(c) ~= "table" or not stringList(c.Guantes or {}, 300) or not stringList(c.Remates or {}, 300)
			or not stringList(c.Festejos or {}, 300) or not stringList(c.Auras or {},300) or not stringList(c.Entradas or {},300) or not stringList(c.Poses or {},300)
			or (c.Guante ~= nil and type(c.Guante) ~= "string") or (c.Remate ~= nil and type(c.Remate) ~= "string")
			or (c.Festejo ~= nil and type(c.Festejo) ~= "string")
			or (c.Aura ~= nil and type(c.Aura) ~= "string") or (c.Entrada ~= nil and type(c.Entrada) ~= "string") or (c.Pose ~= nil and type(c.Pose) ~= "string") then
			return false
		end
	end
	if data.Recibos ~= nil and not stringList(data.Recibos, 200) then return false end
	-- Monetización (2026-12-18): campos opcionales Boosts, Perfil y Temporada.
	for _, field in ipairs({ "Boosts", "Perfil", "Temporada", "Peleas", "Audio", "Comunidad" }) do
		if data[field] ~= nil and not Schema.ValidField(field, data[field]) then return false end
	end
	return true
end

local function int(value, min, max)
	return validNumber(value) and value % 1 == 0 and value >= (min or 0) and value <= (max or 1e12)
end
local function intList(list, max, top)
	if type(list) ~= "table" or #list > max then return false end
	for key, value in pairs(list) do
		if type(key) ~= "number" or not int(value, 0, top) then return false end
	end
	return true
end
-- Campos de monetización. Se revisan también ANTES de guardarlos en la sesión (PlayerDataService.SetField),
-- para que un valor malo nunca deje el registro sin poder cargarse.
function Schema.ValidField(field, value)
	if type(value) ~= "table" then return false end
	if field == "Audio" then
		for key in pairs(value) do
			if key ~= "Musica" and key ~= "Efectos" and key ~= "CamaraFija" then return false end
		end
		if value.CamaraFija ~= nil and type(value.CamaraFija) ~= "boolean" then return false end
		return int(value.Musica,0,100) and int(value.Efectos,0,100)
	elseif field == "Boosts" then -- { Monedas = hasta (os.time), Entreno = hasta }
		for key, v in pairs(value) do
			if (key ~= "Monedas" and key ~= "Entreno") or not int(v, 0) then return false end
		end
		return true
	elseif field == "Perfil" then -- { Titulo = "El Rayo", Color = "rojo", Desbloqueado = true }
		for key, v in pairs(value) do
			if key == "Desbloqueado" then
				if type(v) ~= "boolean" then return false end
			elseif key == "Titulo" or key == "Color" then
				if type(v) ~= "string" or #v > 30 then return false end
			elseif key == "CofreVIP" then -- día UTC del último cofre diario VIP (2026-12-21)
				if not int(v, 0) then return false end
			else
				return false
			end
		end
		return true
	elseif field == "Comunidad" then
		-- Premios de comunidad (2027-01-02): { Grupo = true (caja del grupo ya entregada), Codigos = {"LANZAMIENTO", ...} }
		for key, v in pairs(value) do
			if key == "Grupo" then
				if type(v) ~= "boolean" then return false end
			elseif key == "Codigos" then
				if type(v) ~= "table" or #v > 200 then return false end
				for k, code in pairs(v) do
					if type(k) ~= "number" or type(code) ~= "string" or #code > 24 then return false end
				end
			else
				return false
			end
		end
		return true
	elseif field == "Peleas" then
		-- Stats por pelear (2026-12-18): { Dia = día UTC, Sparring = puntos de hoy, PvP = puntos de hoy, N = peleas de sparring hoy }
		for key, v in pairs(value) do
			if (key ~= "Dia" and key ~= "Sparring" and key ~= "PvP" and key ~= "N") or not int(v, 0) then return false end
		end
		return true
	elseif field == "Temporada" then
		-- { Id, XP, Premium, Libre = {niveles reclamados}, Pago = {...}, Dia, Mis = {progreso x3}, Hechas = {0/1 x3} }
		for key, v in pairs(value) do
			if key == "Id" then
				if type(v) ~= "string" or #v > 12 then return false end
			elseif key == "XP" or key == "Dia" then
				if not int(v, 0) then return false end
			elseif key == "Premium" then
				if type(v) ~= "boolean" then return false end
			elseif key == "Libre" or key == "Pago" then
				if not intList(v, 60, 100) then return false end
			elseif key == "Mis" or key == "Hechas" or key == "Ids" then
				if not intList(v, 5, 1e6) then return false end
			else
				return false
			end
		end
		return true
	end
	return false
end

return Schema
