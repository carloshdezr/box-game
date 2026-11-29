-- Caminadora (Fase 3B): te subes con F, eliges la velocidad (Q/E, niveles 1-10) y mantienes W. Si vas más lento que la cinta te arrastra hacia atrás y al llegar al borde te caes.
-- Bicicleta (Amateur): mismo control. Mantienes W para pedalear y Q/E cambian la resistencia; si pones más
-- de la que mueves con tu Stamina, pedaleas lento, gastas más y no ganas nada.
-- El servidor mueve al personaje (anclado) sobre la cinta, decide los tramos y da la Stamina.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Stats = require(ReplicatedStorage.Config.Stats)
local Theme = require(ReplicatedStorage.Config.Theme)
local Ranks = require(ReplicatedStorage.Ranks)
local Remotes = ReplicatedStorage.Remotes
local Config = Training.Treadmill
local Bike = Training.Bike
local Treadmill = {}
local playerData, combat
local machines, sessions = {}, {}

local function notify(player, message)
	if player.Parent == Players then Remotes.TrainingState:FireClient(player, "Notice", message) end
end

local function beltSpeed(level)
	return Config.SpeedBase + level * Config.SpeedPerLevel
end

-- Resistencia máxima que mueves en la bicicleta según tu Stamina.
local function bikeMax(player)
	local stamina = player and player:GetAttribute("Stamina") or 1
	return math.clamp(Bike.MaxLevelBase + math.floor(stamina / Bike.StaminaPerLevel), Bike.MinLevel, Bike.MaxLevel)
end

-- La velocidad solo se muestra en el letrero de la consola, como en un gym real.
local function setLevel(machine, level)
	machine.level = level
	local model = machine.station.Model
	if machine.bike then
		local limit = bikeMax(machine.owner)
		model:SetAttribute("NivelCinta", level)
		machine.screen.Text = string.format("RESISTENCIA %d\nTu máximo: %d", level, limit)
		machine.screen.TextColor3 = level > limit and Theme.Warning or Theme.Success
		return
	end
	model:SetAttribute("NivelCinta", level)
	model:SetAttribute("VelocidadCinta", beltSpeed(level))
	machine.screen.Text = string.format("VELOCIDAD %d\n%.1f km/h", level, beltSpeed(level))
	machine.screen.TextColor3 = level >= 8 and Theme.Warning or level >= 5 and Theme.Accent or Theme.Success
end

local function stopBelt(machine)
	local model = machine.station.Model
	machine.level = nil
	model:SetAttribute("VelocidadCinta", 0)
	model:SetAttribute("NivelCinta", nil)
	machine.screen.Text = machine.bike and "BICICLETA\nF para subir" or "CAMINADORA\nF para subir"
	machine.screen.TextColor3 = Theme.Text
end

-- Sentado en la bicicleta, mirando al manubrio.
local function seatCFrame(machine, character)
	local seat = machine.station.Model:FindFirstChild("Asiento")
	local position = seat.Position + Vector3.new(0, seat.Size.Y / 2 + Bike.SeatHeight, 0.1)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

-- Posición del personaje parado sobre la cinta a "u" studs del frente.
local function standCFrame(machine, character, u)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local belt = machine.belt
	local height = belt.Position.Y + belt.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2
	local front = belt.Position - Vector3.new(0, 0, belt.Size.Z / 2)
	local position = Vector3.new(belt.Position.X, height, front.Z + u)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

local function landingCFrame(machine, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local belt = machine.belt
	local spot = belt.Position + Vector3.new(0, 0, belt.Size.Z / 2 + Config.LandingDistance)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(spot + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), params)
	local floor = hit and hit.Position.Y or belt.Position.Y - 0.6
	local position = Vector3.new(spot.X, floor + humanoid.HipHeight + root.Size.Y / 2, spot.Z)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

-- Al bajarte de la bicicleta quedas de pie detrás de ella.
local function besideCFrame(machine, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local host = machine.station.Host.Position
	local mat = machine.station.Model:FindFirstChild("Tapete")
	local position = Vector3.new(host.X, mat.Position.Y + mat.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2, host.Z)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

local function finish(player, message, keepPose)
	local session = sessions[player]
	if not session then return end
	sessions[player] = nil
	local machine, character = session.machine, session.character
	machine.owner = nil
	stopBelt(machine)
	local model = machine.station.Model
	model:SetAttribute("Occupied", false)
	model:SetAttribute("OccupiedBy", nil)
	machine.station.Label.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nLIBRE"
	if machine.station.Prompt then machine.station.Prompt.Enabled = true end
	player:SetAttribute("TrainingStation", nil)
	player:SetAttribute("Caminadora", nil)
	if character and character.Parent then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			if not keepPose then character:PivotTo(machine.bike and besideCFrame(machine, character) or landingCFrame(machine, character)) end
			root.Anchored = false
		end
		character:SetAttribute("PoseCinta", nil)
		character:SetAttribute("CintaVel", nil)
		character:SetAttribute("CintaPos", nil)
		character:SetAttribute("PedaleoVel", nil)
	end
	if message then notify(player, message) end
end

local function reward(player, session, level, step, tired, perLevel)
	local data = playerData.GetSnapshot(player)
	if not data or player:GetAttribute("EstadoDatos") ~= "Listo" then return end
	local now = workspace:GetServerTimeNow()
	if now - session.windowStart >= 60 then session.windowStart, session.gained = now, 0 end
	local cap = Stats.RankCaps[data.Rango]
	if data.Stamina >= cap then
		if now >= session.nextNotice then
			session.nextNotice = now + Training.Bag.NoticeSeconds
			notify(player, Training.MaxMessage)
		end
		return
	end
	local amount = (perLevel or Config.StaminaPerLevel) * level * step * (tired and Config.TiredRewardMultiplier or 1)
	local room = Config.MaxPerMinute - session.gained
	if amount > room then
		amount = math.max(room, 0)
		if now >= session.nextNotice then
			session.nextNotice = now + Training.Bag.NoticeSeconds
			notify(player, Training.Bag.LimitMessage)
		end
	end
	session.gained += amount
	session.fraction += amount
	local whole = math.floor(session.fraction)
	if whole >= 1 then
		session.fraction -= whole
		playerData.SetStat(player, "Stamina", math.min(data.Stamina + whole, cap))
	end
end

function Treadmill.Begin(player, stationId)
	local machine = machines[stationId]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not machine or machine.owner or sessions[player] or not root or not humanoid or humanoid.Health <= 0 then return false end
	if player:GetAttribute("EstadoDatos") ~= "Listo" or not player:GetAttribute("AparienciaElegida") then return false end
	if player:GetAttribute("TrainingStation") then notify(player, Config.Messages.Busy) return false end
	if character:GetAttribute("Agotado") then notify(player, Config.Messages.Tired) return false end
	if (root.Position - machine.station.Host.Position).Magnitude > Training.PromptDistance + 2 then return false end
	-- Candado por rango.
	local required = Ranks.Required(machine.station.Kind)
	if not Ranks.AtLeast(player:GetAttribute("Rango"), required) then notify(player, Ranks.LockMessage(required)) return false end
	local now = workspace:GetServerTimeNow()
	machine.owner = player
	sessions[player] = { machine = machine, character = character, u = Config.StartPosition, running = false,
		fraction = 0, gained = 0, windowStart = now, nextNotice = 0, nextLevelChange = 0 }
	local model = machine.station.Model
	model:SetAttribute("Occupied", true)
	model:SetAttribute("OccupiedBy", player.UserId)
	machine.station.Label.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nOCUPADA"
	machine.station.Prompt.Enabled = false
	player:SetAttribute("TrainingStation", stationId)
	player:SetAttribute("Caminadora", stationId)
	root.Anchored = true
	if machine.bike then
		character:PivotTo(seatCFrame(machine, character))
		character:SetAttribute("PoseCinta", "BiciPose")
		setLevel(machine, math.min(Bike.StartLevel, bikeMax(player)))
		return true
	end
	character:PivotTo(standCFrame(machine, character, Config.StartPosition))
	character:SetAttribute("PoseCinta", "Guardia")
	setLevel(machine, Config.StartLevel)
	return true
end

function Treadmill.SetRunning(player, running)
	local session = sessions[player]
	if session then session.running = running == true end
end

-- Q baja y E sube (en celular, − y +). El servidor limita el nivel y la frecuencia.
function Treadmill.ChangeLevel(player, delta)
	local session = sessions[player]
	if not session or session.tumbleEnds or (delta ~= 1 and delta ~= -1) then return false end
	local now = workspace:GetServerTimeNow()
	if now < session.nextLevelChange then return false end
	session.nextLevelChange = now + Config.LevelChangeSeconds
	local machine = session.machine
	local range = machine.bike and Bike or Config
	local level = math.clamp(machine.level + delta, range.MinLevel, range.MaxLevel)
	if level == machine.level then return false end
	setLevel(machine, level)
	return true
end

function Treadmill.SetLevel(player, level)
	local session = sessions[player]
	if not session or type(level) ~= "number" then return false end
	local range = session.machine.bike and Bike or Config
	setLevel(session.machine, math.clamp(math.floor(level), range.MinLevel, range.MaxLevel))
	return true
end

function Treadmill.Leave(player)
	local session = sessions[player]
	if session and not session.tumbleEnds then
		finish(player, session.machine.bike and Bike.Messages.Left or Config.Messages.Left)
	end
end

-- Bicicleta: no se mueve; con W pedaleas. Si la resistencia es más de tu máximo, pedaleas lento y no ganas.
local function bikeStep(player, session, dt, now)
	local machine, character = session.machine, session.character
	local level = machine.level
	local heavy = level > bikeMax(player)
	if session.running then
		local tired = combat.IsTired(player)
		local _, exhausted = combat.SpendEnergy(player, Bike.EnergyPerLevel * level * dt * (heavy and Bike.HeavyEnergyMultiplier or 1))
		if exhausted then
			finish(player, Config.Messages.Tired)
			return
		end
		if heavy then
			if now >= session.nextNotice then
				session.nextNotice = now + Training.Bag.NoticeSeconds
				notify(player, Bike.Messages.Heavy)
			end
		else
			reward(player, session, level, dt, tired, Bike.StaminaPerLevelSecond)
		end
		character:SetAttribute("PoseCinta", "Pedalear")
		local cadence = heavy and Bike.HeavyCadence or (Bike.CadenceBase + level * Bike.CadencePerLevel)
		character:SetAttribute("PedaleoVel", math.floor(cadence * (tired and 0.8 or 1) * 100) / 100)
	else
		character:SetAttribute("PoseCinta", "BiciPose")
	end
end

local function step(dt)
	local now = workspace:GetServerTimeNow()
	for player, session in pairs(sessions) do
		local machine, character = session.machine, session.character
		local humanoid = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
		if player.Parent ~= Players or not humanoid or humanoid.Health <= 0 or player.Character ~= character then
			finish(player)
		elseif machine.bike then
			bikeStep(player, session, dt, now)
		elseif session.tumbleEnds then
			-- Tropiezo: sale volando hacia atrás en arco y cae sentado detrás de la cinta.
			local t = math.clamp(1 - (session.tumbleEnds - now) / Config.TumbleSeconds, 0, 1)
			local from, to = session.tumbleFrom, session.tumbleTo
			local arc = math.sin(math.min(t * 1.6, 1) * math.pi) * 1.2
			local position = from.Position:Lerp(to.Position, math.min(t * 1.6, 1)) + Vector3.new(0, arc, 0)
			character:PivotTo(CFrame.lookAt(position, position - Vector3.zAxis))
			if now >= session.tumbleEnds then finish(player, Config.Messages.Fell, true) end
		else
			local level = machine.level
			local speed = beltSpeed(level)
			local tired = combat.IsTired(player)
			local runSpeed = 0
			if session.running then
				runSpeed = math.min(Config.RunSpeedMax, Config.RunSpeedBase + (player:GetAttribute("Stamina") or 1) * Config.RunSpeedPerStamina)
					* (tired and Config.TiredRunMultiplier or 1)
				local _, exhausted = combat.SpendEnergy(player, Config.EnergyPerLevel * level * dt)
				if exhausted then
					finish(player, Config.Messages.Tired)
					continue
				end
				reward(player, session, level, dt, tired)
			end
			session.u = math.max(Config.FrontLimit, session.u + (speed - runSpeed) * dt)
			character:SetAttribute("PoseCinta", session.running and "Correr" or "Guardia")
			character:SetAttribute("CintaVel", session.running and math.min(runSpeed, speed) or speed)
			character:SetAttribute("CintaPos", math.floor(session.u * 100) / 100)
			if session.u >= Config.EdgePosition then
				session.tumbleEnds = now + Config.TumbleSeconds
				session.tumbleFrom = standCFrame(machine, character, Config.BeltLength)
				session.tumbleTo = landingCFrame(machine, character)
				character:SetAttribute("PoseCinta", "Tropiezo")
				character:SetAttribute("TropiezoInicio", now)
				stopBelt(machine)
			else
				character:PivotTo(standCFrame(machine, character, session.u))
			end
		end
	end
end

function Treadmill.Start(dataService, combatService, stations)
	playerData, combat = dataService, combatService
	for id, station in pairs(stations) do
		if station.Kind == "Caminadora" or station.Kind == "Bicicleta" then
			local bike = station.Kind == "Bicicleta"
			local belt = station.Model:FindFirstChild("Cinta")
			local console = station.Model:FindFirstChild("Consola")
			-- Pantalla sobre la consola con el tramo actual (en la bici, a un lado para no tapar la vista).
			local board = Instance.new("Part")
			board.Name, board.Anchored, board.CanCollide = "Pantalla", true, false
			board.Size, board.Color, board.Material = Vector3.new(5, 1.8, 0.2), Theme.Gym.Dark, Enum.Material.SmoothPlastic
			board.CFrame = bike and CFrame.new(station.Model.Tapete.Position + Vector3.new(-5.2, 3.2, 3)) or console.CFrame * CFrame.new(0, 1.6, 0)
			board.Parent = station.Model
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
			gui.Parent = board
			local label = Instance.new("TextLabel")
			label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			label.Font, label.TextScaled, label.TextColor3 = Theme.TitleFont, true, Theme.Text
			label.Parent = gui
			local machine = { station = station, belt = belt, screen = label, bike = bike }
			machines[id] = machine
			stopBelt(machine)
			station.Prompt.ActionText = "Subirse"
			station.Prompt.KeyboardKeyCode = Config.PromptKey
			station.Prompt.Triggered:Connect(function(player) Treadmill.Begin(player, id) end)
		end
	end
	Remotes.TreadmillInput.OnServerEvent:Connect(function(player, action, value)
		if action == "Run" then Treadmill.SetRunning(player, value)
		elseif action == "Level" then Treadmill.ChangeLevel(player, value)
		elseif action == "Leave" then Treadmill.Leave(player) end
	end)
	Players.PlayerRemoving:Connect(function(player) finish(player) end)
	RunService.Heartbeat:Connect(step)
end

return Treadmill
