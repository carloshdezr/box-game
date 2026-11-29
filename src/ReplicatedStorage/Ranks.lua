-- Qué da cada rango (2026-11-28, ajuste del dueño): ya no hay candados; todas las estaciones se usan
-- desde Novato. El rango sube el tope de stats (Config/Stats.lua → RankCaps) y el peso, la intensidad o la
-- resistencia máxima de los aparatos (Config/Training.lua → RankMaxLevel), además del límite por stat.
local Stats = require(script.Parent.Config.Stats)
local Training = require(script.Parent.Config.Training)
local Ranks = {}

function Ranks.Index(rank)
	return table.find(Stats.RankOrder, rank) or 1
end

-- Nivel máximo de peso/intensidad/resistencia que permite ese rango.
function Ranks.LevelCap(rank)
	return Training.RankMaxLevel[rank] or Training.RankMaxLevel[Stats.InitialRank]
end

return Ranks
