-- Caminadora (Fase 3B): te subes con E, mantienes W para correr y la cinta cambia de velocidad
-- por tramos. Si vas más lento que la cinta te arrastra hacia atrás y al llegar al borde te caes.
-- El servidor mueve al personaje (anclado) sobre la cinta, decide los tramos y da la Stamina.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Stats = require(ReplicatedStorage.Config.Stats)
local Theme = require(ReplicatedStorage.Config.Theme)
local Remotes = ReplicatedStorage.Remotes
local Config = Training.Treadmill
local Treadmill = {}
local playerData, combat
local machines, sessions = {}, {}
local rng = Random.new()

local function notify(player, message)
	if player.Parent == Players then Remotes.TrainingState:FireClient(player, "Notice", message) end
end

local function pickNext(previous)
	local total, options = 0, {}
	for name, segment in pairs(Config.Segments) do
		-- Nunca dos sprints seguidos.
		if not (name == "Sprint" and previous == "Sprint") then
			total += segment.Weight
			table.insert(options, { name, total })
		end
	end
	local roll = rng:NextNumber(0, total)
	for _, option in ipairs(options) do
		if roll <= option[2] then return option[1] end
	end
	return options[#options][1]
end

local function setSegment(machine, name, now, duration)
	local segment = Config.Segments[name]
	machine.segment, machine.segmentEnds = name, now + duration
	machine.nextSegment = pickNext(name)
	local model = machine.station.Model
	model:SetAttribute("TramoCinta", name)
	model:SetAttribute("VelocidadCinta", segment.Speed)
	model:SetAttribute("TramoFin", machine.segmentEnds)
	model:SetAttribute("SiguienteTramo", machine.nextSegment)
	machine.screen.Text = segment.Label .. "\n" .. segment.Speed .. " km/h"
	machine.screen.TextColor3 = name == "Sprint" and Theme.Warning or name == "Rapido" and Theme.Accent or Theme.Success
end

local function stopBelt(machine)
	local model = machine.station.Model
	machine.segment = nil
	model:SetAttribute("VelocidadCinta", 0)
	model:SetAttribute("TramoCinta", nil)
	model:SetAttribute("TramoFin", nil)
	model:SetAttribute("SiguienteTramo", nil)
	machine.screen.Text = "CAMINADORA\nE para subir"
	machine.screen.TextColor3 = Theme.Text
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
	machine.station.Label.Text = "Caminadora\nLIBRE"
	if machine.station.Prompt then machine.station.Prompt.Enabled = true end
	player:SetAttribute("TrainingStation", nil)
	player:SetAttribute("Caminadora", nil)
	if character and character.Parent then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			if not keepPose then character:PivotTo(landingCFrame(machine, character)) end
			root.Anchored = false
		end
		character:SetAttribute("PoseCinta", nil)
		character:SetAttribute("CintaVel", nil)
		character:SetAttribute("CintaPos", nil)
	end
	if message then notify(player, message) end
end

local function reward(player, session, segment, step, tired)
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
	local amount = segment.Stamina * step * (tired and Config.TiredRewardMultiplier or 1)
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
	local now = workspace:GetServerTimeNow()
	machine.owner = player
	sessions[player] = { machine = machine, character = character, u = Config.StartPosition, running = false,
		fraction = 0, gained = 0, windowStart = now, nextNotice = 0 }
	local model = machine.station.Model
	model:SetAttribute("Occupied", true)
	model:SetAttribute("OccupiedBy", player.UserId)
	machine.station.Label.Text = "Caminadora\nOCUPADA"
	machine.station.Prompt.Enabled = false
	player:SetAttribute("TrainingStation", stationId)
	player:SetAttribute("Caminadora", stationId)
	root.Anchored = true
	character:PivotTo(standCFrame(machine, character, Config.StartPosition))
	character:SetAttribute("PoseCinta", "Guardia")
	setSegment(machine, Config.FirstSegment, now, Config.WarmupSeconds)
	return true
end

function Treadmill.SetRunning(player, running)
	local session = sessions[player]
	if session then session.running = running == true end
end

function Treadmill.Leave(player)
	local session = sessions[player]
	if session and not session.tumbleEnds then finish(player, Config.Messages.Left) end
end

local function step(dt)
	local now = workspace:GetServerTimeNow()
	for player, session in pairs(sessions) do
		local machine, character = session.machine, session.character
		local humanoid = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
		if player.Parent ~= Players or not humanoid or humanoid.Health <= 0 or player.Character ~= character then
			finish(player)
		elseif session.tumbleEnds then
			-- Tropiezo: sale volando hacia atrás en arco y cae sentado detrás de la cinta.
			local t = math.clamp(1 - (session.tumbleEnds - now) / Config.TumbleSeconds, 0, 1)
			local from, to = session.tumbleFrom, session.tumbleTo
			local arc = math.sin(math.min(t * 1.6, 1) * math.pi) * 1.2
			local position = from.Position:Lerp(to.Position, math.min(t * 1.6, 1)) + Vector3.new(0, arc, 0)
			character:PivotTo(CFrame.lookAt(position, position - Vector3.zAxis))
			if now >= session.tumbleEnds then finish(player, Config.Messages.Fell, true) end
		else
			if now >= machine.segmentEnds then
				local name = machine.nextSegment
				local segment = Config.Segments[name]
				setSegment(machine, name, now, rng:NextNumber(segment.Min, segment.Max))
			end
			local segment = Config.Segments[machine.segment]
			local tired = combat.IsTired(player)
			local runSpeed = 0
			if session.running then
				runSpeed = (Config.RunSpeedBase + (player:GetAttribute("Stamina") or 1) * Config.RunSpeedPerStamina)
					* (tired and Config.TiredRunMultiplier or 1)
				local _, exhausted = combat.SpendEnergy(player, segment.Cost * dt)
				if exhausted then
					finish(player, Config.Messages.Tired)
					continue
				end
				reward(player, session, segment, dt, tired)
			end
			session.u = math.max(Config.FrontLimit, session.u + (segment.Speed - runSpeed) * dt)
			character:SetAttribute("PoseCinta", session.running and "Correr" or "Guardia")
			character:SetAttribute("CintaVel", session.running and math.min(runSpeed, segment.Speed) or segment.Speed)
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
		if station.Kind == "Caminadora" then
			local belt = station.Model:FindFirstChild("Cinta")
			local console = station.Model:FindFirstChild("Consola")
			-- Pantalla sobre la consola con el tramo actual.
			local board = Instance.new("Part")
			board.Name, board.Anchored, board.CanCollide = "Pantalla", true, false
			board.Size, board.Color, board.Material = Vector3.new(5, 1.8, 0.2), Theme.Gym.Dark, Enum.Material.SmoothPlastic
			board.CFrame = console.CFrame * CFrame.new(0, 1.6, 0)
			board.Parent = station.Model
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
			gui.Parent = board
			local label = Instance.new("TextLabel")
			label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			label.Font, label.TextScaled, label.TextColor3 = Theme.TitleFont, true, Theme.Text
			label.Parent = gui
			local machine = { station = station, belt = belt, screen = label }
			machines[id] = machine
			stopBelt(machine)
			station.Prompt.ActionText = "Subirse"
			station.Prompt.Triggered:Connect(function(player) Treadmill.Begin(player, id) end)
		end
	end
	Remotes.TreadmillInput.OnServerEvent:Connect(function(player, action, value)
		if action == "Run" then Treadmill.SetRunning(player, value)
		elseif action == "Leave" then Treadmill.Leave(player) end
	end)
	Players.PlayerRemoving:Connect(function(player) finish(player) end)
	RunService.Heartbeat:Connect(step)
end

return Treadmill
