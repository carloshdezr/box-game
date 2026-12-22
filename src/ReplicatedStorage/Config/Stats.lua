-- Stats y rango (2026-12-21, «solo pelea»): ya no se entrena ni se ganan stats. Todos pelean con los mismos
-- valores (el tope de Semi-pro) y gana el que juega mejor. El rango sube por PUNTOS DE RANGO, que se ganan
-- solo con victorias en PvP (contra Beto no cuenta) y con bonos por racha.
local Stats = {
	Names = { "Fuerza", "Velocidad", "Stamina", "Defensa" },
	-- Valor con el que pelean todos (jugadores y Beto). 2026-12-22 (Carlos): 250, nivel medio (Amateur); con 500
	-- todo se sentía «chetado». El daño y la velocidad finales se ajustan en Config/Fight (DamageScale) y
	-- Config/Combat (SpeedDivisor).
	Fixed = 250,
	-- 2026-12-22 (Carlos): la Stamina es 100 para todos (barra de energía de 150 en vez de 350). Las demás, Fixed.
	FixedByStat = { Stamina = 100 },
	InitialStat = 1,
	InitialRank = "Novato",
	InitialRankPoints = 0,
	RankOrder = { "Novato", "Amateur", "Semi-pro", "Profesional", "Campeón nacional", "Campeón mundial" }, -- de menor a mayor
	-- Tope de stats guardados por rango: ya no se usa para pelear; se queda para que los datos viejos sigan siendo válidos.
	RankCaps = { Novato = 100, Amateur = 250, ["Semi-pro"] = 500, Profesional = 1000, ["Campeón nacional"] = 2000, ["Campeón mundial"] = 4000 },
	-- Puntos de rango que hacen falta para cada rango. 1 victoria PvP = 1 punto.
	RankPoints = { Novato = 0, Amateur = 5, ["Semi-pro"] = 15, Profesional = 40, ["Campeón nacional"] = 100, ["Campeón mundial"] = 250 },
	PointsPerWin = 1,
	-- Bono extra al llegar a esa racha de victorias PvP seguidas (se suma una sola vez por racha).
	StreakBonus = { [3] = 1, [5] = 2, [10] = 5 },
}

-- Rango que corresponde a esos puntos.
function Stats.RankFor(points)
	local best = Stats.InitialRank
	for _, rank in ipairs(Stats.RankOrder) do
		if (points or 0) >= Stats.RankPoints[rank] then best = rank end
	end
	return best
end

-- El más alto de dos rangos (nunca bajar a nadie).
function Stats.HigherRank(a, b)
	local ia, ib = table.find(Stats.RankOrder, a) or 1, table.find(Stats.RankOrder, b) or 1
	return ia >= ib and a or b
end

-- Siguiente rango y cuántos puntos pide (nil si ya es el último).
function Stats.NextRank(rank)
	local i = table.find(Stats.RankOrder, rank) or 1
	local nextRank = Stats.RankOrder[i + 1]
	return nextRank, nextRank and Stats.RankPoints[nextRank]
end

-- Valor fijo de un stat (jugadores y Beto).
function Stats.FixedOf(name)
	return Stats.FixedByStat[name] or Stats.Fixed
end

return Stats
