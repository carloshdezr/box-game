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
	return true
end

return Schema
