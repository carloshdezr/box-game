local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rig = require(ReplicatedStorage.BoxerRig)
local Config = require(ReplicatedStorage.Config.Boxer)
local Stats = require(ReplicatedStorage.Config.Stats)
local Choose = ReplicatedStorage.Remotes.ChooseAppearance
local Boxer = {}
local dataService
local sessions = {}

function Boxer.Preload()
	task.spawn(function()
		local ok, err = pcall(Rig.GloveMolds)
		if not ok then warn("BoxerService: moldes", err) end
	end)
	-- Arma la plantilla del personaje (mallas y texturas) antes de que llegue el primer jugador.
	task.spawn(function()
		local ok, err = pcall(Rig.Template)
		if not ok then warn("BoxerService: plantilla del personaje", err) end
	end)
end

function Boxer.Start(service, spawnCFrame)
	dataService = service
	Players.CharacterAutoLoads = false
	-- Muñeco del editor de animaciones guardado en el lugar (cabeza genérica, sin pelo): no debe verse en el juego.
	local dummy = workspace:FindFirstChild("BoxeadorAnimacion")
	if dummy then dummy:Destroy() end
	local function track(player)
		if sessions[player] then return end
		local state = { nextPunch = 0, connections = {} }
		sessions[player] = state
		local refresh
		local function spawn()
			if player.Parent ~= Players or state.spawning then return end
			state.spawning = true
			local old = player.Character
			local ok, character = pcall(Rig.Create, dataService.GetSnapshot(player) or {})
			state.spawning = false
			if not ok then
				warn("BoxerService: creación fallida", character)
				state.failures = (state.failures or 0) + 1
				local log = ReplicatedStorage:GetAttribute("ErroresServidor")
				ReplicatedStorage:SetAttribute("ErroresServidor", ((log and log .. "\n") or "") .. "Boxeador: " .. tostring(character))
				if state.failures >= 3 and not player.Character then
					-- 2026-12-21: tras 3 intentos, personaje normal de Roblox para que nadie se quede sin poder moverse.
					local fallbackOk, fallbackErr = pcall(function() player:LoadCharacter() end)
					if fallbackOk and player.Character then player.Character:PivotTo(spawnCFrame) return end
					warn("BoxerService: personaje de respaldo falló", fallbackErr)
				end
				task.delay(Config.RespawnSeconds, spawn)
				return
			end
			if player.Parent ~= Players then character:Destroy() return end
			if not state.streamed then
				-- 2026-12-21: en el servidor real el mapa llega por partes (streaming). Pedir la zona de aparición antes
				-- de poner al personaje, para que no caiga ni se quede esperando el piso.
				state.streamed = true
				pcall(function() player:RequestStreamAroundAsync(spawnCFrame.Position, 8) end)
				if player.Parent ~= Players then character:Destroy() return end
			end
			character.Name = player.Name
			character:PivotTo(spawnCFrame)
			character.Parent = workspace
			player.Character = character
			if old then old:Destroy() end
			character.Humanoid.Died:Once(function() task.delay(Config.RespawnSeconds, spawn) end)
			refresh()
		end
		refresh = function()
			state.dirty = true
			if state.refreshing then return end
			state.refreshing = true
			task.defer(function()
				while state.dirty and sessions[player] == state do
					state.dirty = false
					local character, snapshot = player.Character, dataService.GetSnapshot(player)
					if character and character:GetAttribute("Boxeador") and snapshot then
						local ok, err = pcall(function()
							Rig.Dress(character, snapshot.Appearance or require(ReplicatedStorage.Config.Appearance).Default, snapshot)
							Rig.Scale(character, snapshot)
						end)
						if not ok then warn("BoxerService: actualización fallida", err) end
					end
				end
				state.refreshing = false
			end)
		end
		for _, name in ipairs(Stats.Names) do
			table.insert(state.connections, player:GetAttributeChangedSignal(name):Connect(refresh))
		end
		for _, name in ipairs({ "EstadoDatos", "AparienciaElegida" }) do
			table.insert(state.connections, player:GetAttributeChangedSignal(name):Connect(refresh))
		end
		task.spawn(spawn)
	end
	Players.PlayerAdded:Connect(track)
	Players.PlayerRemoving:Connect(function(player)
		local state = sessions[player]
		if state then for _, connection in ipairs(state.connections) do connection:Disconnect() end end
		sessions[player] = nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do track(player) end
	Choose.OnServerEvent:Connect(function(player, choice)
		if dataService.SetAppearance(player, choice) then
			Choose:FireClient(player, true)
		else
			Choose:FireClient(player, false)
		end
	end)
end

return Boxer
