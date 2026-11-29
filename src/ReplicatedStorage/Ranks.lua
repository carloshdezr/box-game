-- Candados por rango de las estaciones (Config/Training.lua → RequiredRank). Lo usan el servidor
-- (decide) y el cliente (solo muestra el candado en el letrero y en el aviso de F).
local Stats = require(script.Parent.Config.Stats)
local Training = require(script.Parent.Config.Training)
local Ranks = {}

function Ranks.Index(rank)
	return table.find(Stats.RankOrder, rank) or 1
end

-- ¿Ese rango alcanza para lo pedido? (sin requisito = sí)
function Ranks.AtLeast(rank, required)
	return required == nil or Ranks.Index(rank) >= Ranks.Index(required)
end

function Ranks.Required(kind)
	return Training.RequiredRank[kind]
end

-- ¿El jugador puede usar ese tipo de estación?
function Ranks.CanUse(player, kind)
	return Ranks.AtLeast(player:GetAttribute("Rango"), Training.RequiredRank[kind])
end

function Ranks.LockMessage(required)
	return "🔒 Se desbloquea en " .. required
end

return Ranks
