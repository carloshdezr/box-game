-- Solo en Studio: deja que las pruebas (MCP o barra de comandos) usen los servicios
-- que ya arrancó Main. Un require desde la barra de comandos o el MCP carga una copia
-- nueva del módulo, sin las sesiones de los jugadores, y por eso SetStat devolvía false.
-- Fuera de Studio no se crea nada.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local StudioDebug = {}

function StudioDebug.Start(playerData, training, combat, treadmill, apparatus)
	if not RunService:IsStudio() then
		return
	end
	local bridge = Instance.new("BindableFunction")
	bridge.Name = "StudioDebug"
	bridge.OnInvoke = function(action, userId, name, value)
		local player = Players:GetPlayerByUserId(userId or 0) or Players:GetPlayers()[1]
		if not player then
			return false, "SinJugador"
		end
		if action == "SetStat" then
			return playerData.SetStat(player, name, value)
		elseif action == "Snapshot" then
			return playerData.GetSnapshot(player)
		elseif action == "ChooseAppearance" then
			return playerData.SetAppearance(player, value)
		elseif action == "Punch" and combat then
			return combat.Punch(player)
		elseif action == "Dodge" and combat then
			return combat.Dodge(player, name)
		elseif action == "Block" and combat then
			return combat.Block(player, name == true)
		elseif action == "Hit" and combat then
			-- Simula un golpe recibido (jab, gancho o uppercut) para probar guardia y ruptura.
			return combat.ReceiveHit(player, name or "Jab")
		elseif action == "TreadmillStart" and treadmill then
			return treadmill.Begin(player, name or "Caminadora_1")
		elseif action == "TreadmillRun" and treadmill then
			treadmill.SetRunning(player, name == true)
			return true
		elseif action == "TreadmillLevel" and treadmill then
			return treadmill.SetLevel(player, value)
		elseif action == "TreadmillLeave" and treadmill then
			treadmill.Leave(player)
			return true
		elseif action == "ApparatusStart" and apparatus then
			return apparatus.Begin(player, name)
		elseif action == "ApparatusAction" and apparatus then
			return apparatus.Action(player, value)
		elseif action == "ApparatusLevel" and apparatus then
			return apparatus.SetLevel(player, value)
		elseif action == "ApparatusLeave" and apparatus then
			apparatus.Leave(player)
			return true
		elseif action == "Heal" and player.Character then
			player.Character.Humanoid.Health = player.Character.Humanoid.MaxHealth
			return true
		elseif action == "Energy" and combat and type(value) == "number" then
			return combat.SetEnergy(player, value)
		elseif action == "Pose" and player.Character then
			if name ~= nil and name ~= "Cansado" and name ~= "Correr" and name ~= "Parado" and name ~= "Guardia" then return false end
			player.Character:SetAttribute("PoseDebug", name)
			return true
		elseif action == "Physique" and player.Character then
			-- Visual-only override. Never raises the player's rank or saved stats.
			local config = require(game.ReplicatedStorage.Config.Physique)
			local data = playerData.GetSnapshot(player)
			if not data then return false end
			if name ~= nil then
				local chosen
				for _, level in ipairs(config.Levels) do if level.Name == name then chosen = level end end
				if not chosen then return false end
				for _, stat in ipairs(config.Stats) do data[stat] = chosen.Minimum end
			end
			require(game.ReplicatedStorage.BoxerRig).Scale(player.Character, data)
			return true
		elseif action == "Goto" and player.Character then
			-- Lleva al jugador frente a una estación (p. ej. "Saco_2") o al centro de una zona ("Box").
			local gym = workspace:FindFirstChild("GymFromRepo")
			local model = gym and gym:FindFirstChild(name or "")
			local building = require(game.ReplicatedStorage.Config.Gym)
			local zone = building.Zones[name or ""]
			local target
			if model and model:FindFirstChild("Uso") then
				target = model.Uso.Position + Vector3.new(0, 1, 3)
			elseif zone then
				target = building.Origin + Vector3.new((zone.MinX + zone.MaxX) / 2, 4, zone.MaxZ - 8)
			elseif typeof(value) == "Vector3" then
				target = building.Origin + value
			end
			if not target then return false end
			player.Character:PivotTo(CFrame.new(target))
			return true
		elseif action == "TrainingStart" and training then
			return training.Begin(player, name)
		elseif action == "TrainingFinish" and training then
			return training.Complete(player, value)
		elseif action == "TrainingCancel" and training then
			training.Cancel(player)
			return true
		end
		return false, "AccionDesconocida"
	end
	bridge.Parent = game:GetService("ServerScriptService")
end

return StudioDebug
