-- Resultado de pelea (2026-12-21, «solo pelea»). Las peleas ya no dan stats: solo monedas y XP del pase
-- (EconomyService y MonetizationService) y, en PvP, victorias y puntos de rango (PlayerDataService.AddWin).
-- Este módulo solo arma el aviso corto que ve la pantalla de resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = require(ReplicatedStorage.Config.Stats)

local Rewards = {}

-- Aviso para la pantalla de resultado. stats = { won, pvp, ... } (FightService). AddWin ya corrió en una victoria PvP.
function Rewards.Note(player, stats)
	if player:GetAttribute("EstadoDatos") ~= "Listo" then return "Tu progreso no se está guardando" end
	if not stats.pvp then return "Práctica contra Beto: no cuenta para el rango" end
	if stats.abandoned then return "Tu rival se fue: no cuenta para el rango" end
	if not stats.won then return "Se cortó tu racha · ¡a la revancha!" end
	local streak = player:GetAttribute("RachaVictorias") or 0
	local gained = Stats.PointsPerWin + (Stats.StreakBonus[streak] or 0)
	local text = string.format("+%d punto%s de rango · racha de %d", gained, gained == 1 and "" or "s", streak)
	if Stats.StreakBonus[streak] then text ..= " (¡bono!)" end
	return text
end

function Rewards.Forget() end

return Rewards
