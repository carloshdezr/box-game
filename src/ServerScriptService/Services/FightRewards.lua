-- Stats por pelear (2026-12-18, docs/ECONOMIA.md → «Stats por pelear»). Solo servidor.
-- Al terminar una pelea (sparring contra Beto o PvP) cada jugador gana stats según lo que hizo:
--   golpes conectados → Fuerza · esquives → Velocidad · bloqueos → Defensa · tiempo y rounds → Stamina.
-- Se multiplica por el resultado (ganar da bono) y por el modo (sparring vale bastante menos), con tope por stat,
-- tope diario y rendimientos decrecientes en sparring. Nunca pasa del tope del rango (como el gym).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Fight)
local Stats = require(ReplicatedStorage.Config.Stats)

local Rewards = {}
local carry = {} -- [player] = { Fuerza = 0.4, ... } decimales que quedan para la siguiente pelea (no se guardan)

local function today()
	return math.floor(os.time() / 86400) -- día UTC, igual que las misiones del pase
end

-- Cuánto daría cada stat antes del tope del rango. stats = { hits, dodges, blocks, seconds, rounds }.
function Rewards.Raw(stats)
	local R = Config.StatRewards
	local m = math.min
	return {
		Fuerza = m((stats.hits or 0) * R.PerHit, R.MaxPerStat),
		Velocidad = m((stats.dodges or 0) * R.PerDodge, R.MaxPerStat),
		Defensa = m((stats.blocks or 0) * R.PerBlock, R.MaxPerStat),
		Stamina = m((stats.fought or stats.seconds or 0) / 60 * R.PerMinute + (stats.rounds or 0) * R.PerRound, R.MaxPerStat),
	}
end

-- Entrega los stats y devuelve la lista para la pantalla: { { Stat, Gain, From, To, Cap }, ... }, total y aviso.
-- outcome = "Victoria" | "Derrota" | "Empate" | "Abandono"; pvp = true si fue contra otro jugador.
function Rewards.Grant(playerData, player, stats, outcome, pvp)
	local R = Config.StatRewards
	local data = playerData.GetSnapshot(player)
	local list = {}
	if not data or player:GetAttribute("EstadoDatos") ~= "Listo" then return list, 0, "Tu progreso no se está guardando" end
	if (stats.seconds or 0) < R.MinSeconds then return list, 0, "Pelea muy corta: no cuenta" end
	local cap = Stats.RankCaps[data.Rango] or 100
	-- Registro del día (se guarda): puntos ganados hoy y peleas de sparring hoy.
	local day = playerData.GetField(player, "Peleas") or {}
	if day.Dia ~= today() then day = { Dia = today(), Sparring = 0, PvP = 0, N = 0 } end
	local mode = pvp and "PvP" or "Sparring"
	local fightsToday = day.N or 0
	local multiplier = (R.Result[outcome] or 1) * R.Mode[mode]
	local first = R.SparringFirst
	local fresh = not pvp and first and fightsToday < first.Fights -- primeras peleas del día contra Beto
	if not pvp and not fresh then
		-- Después de las primeras, cada pelea vale ×SparringDecay de la anterior.
		multiplier *= R.SparringDecay ^ (fightsToday - (first and first.Fights or 0) + 1)
	end
	local room = (pvp and R.PvPDailyCap or R.SparringDailyCap) - (day[mode] or 0)
	local note
	local own = carry[player] or {}
	carry[player] = own
	local raw = Rewards.Raw(stats)
	local order = { "Fuerza", "Velocidad", "Defensa", "Stamina" }
	local amounts = {}
	if fresh then
		-- Total fijo entre Min y Max (ganar) repartido según lo que hiciste (restos mayores, sin decimales sueltos).
		local sum = 0
		for _, stat in ipairs(order) do sum += raw[stat] end
		local low = first.Min * (outcome == "Victoria" and 1 or first.LossFactor)
		local target = math.floor(math.clamp(sum * multiplier, low, first.Max) + 0.5)
		local shares, given = {}, 0
		for _, stat in ipairs(order) do
			local share = sum > 0 and raw[stat] / sum * target or (stat == "Stamina" and target or 0)
			amounts[stat] = math.floor(share)
			shares[stat] = share - amounts[stat]
			given += amounts[stat]
		end
		while given < target do
			local best
			for _, stat in ipairs(order) do
				if not best or shares[stat] > shares[best] then best = stat end
			end
			amounts[best] += 1
			shares[best] = -1
			given += 1
		end
	else
		for _, stat in ipairs(order) do
			local amount = raw[stat] * multiplier + (own[stat] or 0)
			amounts[stat] = math.floor(amount + 1e-6)
			own[stat] = math.max(0, amount - amounts[stat])
		end
	end
	local total = 0
	for _, stat in ipairs(order) do
		local current = data[stat] or Stats.InitialStat
		local whole = math.min(amounts[stat], math.max(room - total, 0), math.max(cap - math.floor(current), 0))
		if whole > 0 then
			total += whole
			table.insert(list, { Stat = stat, Gain = whole, From = current, To = math.min(current + whole, cap), Cap = cap })
		end
	end
	-- Una pelea terminada siempre deja algo: 1 punto en Stamina (o el stat más bajo que tenga espacio).
	if total < R.MinTotal and room > 0 then
		local best
		for _, stat in ipairs({ "Stamina", "Defensa", "Velocidad", "Fuerza" }) do
			if (data[stat] or 0) < cap and (not best or data[stat] < data[best]) then best = stat end
		end
		if best then
			local current = data[best]
			total = 1
			table.insert(list, { Stat = best, Gain = 1, From = current, To = math.min(current + 1, cap), Cap = cap })
		end
	end
	for _, entry in ipairs(list) do playerData.SetStat(player, entry.Stat, entry.To) end
	if room - total <= 0 then note = pvp and "Llegaste al tope de hoy en PvP" or "Llegaste al tope de hoy contra Beto: ¡entrena en el gym!"
	elseif #list == 0 then note = "Tus stats ya están al tope de tu rango" end
	day[mode] = (day[mode] or 0) + total
	if not pvp then day.N = (day.N or 0) + 1 end
	playerData.SetField(player, "Peleas", day)
	-- Para la pantalla de resultado: cuánto llevas hoy en este modo y su tope.
	return list, total, note, { Usado = day[mode], Tope = pvp and R.PvPDailyCap or R.SparringDailyCap, Modo = mode }
end

function Rewards.Forget(player)
	carry[player] = nil
end

return Rewards
