-- Práctica del gym (2026-12-21, «solo pelea»). El costal, la pera, el saco doble y la cuerda de esquive ya no dan
-- stats: cuentan golpes, esquives y el combo (golpes seguidos sin parar más de ComboSeconds). El cliente lo
-- muestra en el contador de práctica (Training.client). No se guarda: es solo para practicar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Practica = {}
local COMBO_SECONDS = 1.4 -- pausa máxima entre golpes para que siga el combo
local states = {}

function Practica.Hit(player, kind)
	if not player or player.Parent ~= Players then return end
	if player:GetAttribute("Area") ~= "Gym" then return end -- solo los aparatos del gym (2026-12-22)
	local now = os.clock()
	local state = states[player]
	if not state then
		state = { Golpes = 0, Esquives = 0, Combo = 0, Mejor = 0, last = 0 }
		states[player] = state
	end
	if kind == "Esquive" then state.Esquives += 1 else state.Golpes += 1 end
	state.Combo = now - state.last <= COMBO_SECONDS and state.Combo + 1 or 1
	state.last = now
	state.Mejor = math.max(state.Mejor, state.Combo)
	ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Practica",
		{ Golpes = state.Golpes, Esquives = state.Esquives, Combo = state.Combo, Mejor = state.Mejor, Tipo = kind })
end

Players.PlayerRemoving:Connect(function(player) states[player] = nil end)

return Practica
