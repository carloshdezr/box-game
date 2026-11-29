-- Coloca a cada jugador en la recepción del gym al aparecer. El minijuego viejo (rondas con panel) se
-- quitó el 2026-11-28: todas las estaciones usan ahora uno de los 4 controles (ver DISENO_JUEGO.md §6).
local Players = game:GetService("Players")
local Training = {}

function Training.Start(_, _, spawnCFrame)
	local function track(player)
		local function place(character)
			local root = character:WaitForChild("HumanoidRootPart", 10)
			if root and character.Parent then character:PivotTo(spawnCFrame) end
		end
		player.CharacterAdded:Connect(place)
		if player.Character then task.spawn(place, player.Character) end
	end
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do track(player) end
end

return Training
