-- Aparatos de "repetición con ritmo" (Fase 3C): press de banca, mancuernas y cuerda para saltar.
-- Te subes con F, clic = una repetición (o un salto), Q/E = peso o velocidad, Espacio = bajarte.
-- El servidor ancla al personaje, decide el ritmo, si la repetición sale bien y lo que se gana.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Stats = require(ReplicatedStorage.Config.Stats)
local Theme = require(ReplicatedStorage.Config.Theme)
local Remotes = ReplicatedStorage.Remotes
local Config = Training.Apparatus
local Apparatus = {}
local playerData, combat
local machines, sessions, windows = {}, {}, {}

local function notify(player, message)
	if player.Parent == Players then Remotes.TrainingState:FireClient(player, "Notice", message) end
end

local function maxLevel(definition, player)
	if definition.Type ~= "Rep" then return definition.MaxLevel end
	local fuerza = player:GetAttribute("Fuerza") or 1
	return math.clamp(definition.MaxLevelBase + math.floor(fuerza / definition.FuerzaPerLevel), definition.MinLevel, definition.MaxLevel)
end

local function period(definition, level)
	return definition.PeriodBase - level * definition.PeriodPerLevel
end

-- Letrero junto al aparato: peso (o velocidad) elegido, como en un gym real.
local function updateSign(machine, player)
	local definition, level = machine.definition, machine.level
	if not level then
		machine.sign.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nF para usar"
		machine.sign.TextColor3 = Theme.Text
		return
	end
	if definition.Type == "Rep" then
		local limit = maxLevel(definition, player)
		machine.sign.Text = string.format("%s %d · %d kg\nTu máximo: %d", definition.SignTitle, level, level * definition.KgPerLevel, limit)
		machine.sign.TextColor3 = level > limit and Theme.Warning or Theme.Success
	else
		machine.sign.Text = string.format("%s %d\n%.2f s por vuelta", definition.SignTitle, level, period(definition, level))
		machine.sign.TextColor3 = level >= 4 and Theme.Accent or Theme.Success
	end
end

local function play(character, name, duration)
	character:SetAttribute("AparatoAnimDuracion", duration)
	character:SetAttribute("AparatoAnim", name)
	character:SetAttribute("AparatoAnimInicio", workspace:GetServerTimeNow())
end

-- Dónde se coloca el personaje: acostado en el banco o de pie en el centro del tapete.
local function placeCFrame(machine, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local model = machine.station.Model
	if machine.definition.Lying then
		local bench = model:FindFirstChild("Banco")
		local position = bench.Position + Vector3.new(0, bench.Size.Y / 2 + root.Size.Z / 2 + 0.35, 0.6)
		-- Boca arriba, con la cabeza hacia la barra (frente del aparato).
		return CFrame.lookAt(position, position + Vector3.yAxis, -Vector3.zAxis)
	end
	local mat = model:FindFirstChild("Tapete")
	local floor = mat.Position.Y + mat.Size.Y / 2
	local position = Vector3.new(mat.Position.X, floor + humanoid.HipHeight + root.Size.Y / 2, mat.Position.Z + 1)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

local function standUpCFrame(machine, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local host = machine.station.Host.Position
	local mat = machine.station.Model:FindFirstChild("Tapete")
	local floor = mat.Position.Y + mat.Size.Y / 2
	local position = Vector3.new(host.X, floor + humanoid.HipHeight + root.Size.Y / 2, host.Z)
	return CFrame.lookAt(position, position - Vector3.zAxis)
end

local function setRackVisible(machine, visible)
	-- La barra del rack desaparece mientras la tienes en las manos.
	for _, name in ipairs({ "Barra", "Disco" }) do
		for _, item in ipairs(machine.station.Model:GetChildren()) do
			if item.Name == name and item:IsA("BasePart") then item.Transparency = visible and 0 or 1 end
		end
	end
end

local function finish(player, message)
	local session = sessions[player]
	if not session then return end
	sessions[player] = nil
	local machine, character = session.machine, session.character
	machine.owner, machine.level = nil, nil
	updateSign(machine, player)
	if machine.definition.Lying then setRackVisible(machine, true) end
	local model = machine.station.Model
	model:SetAttribute("Occupied", false)
	model:SetAttribute("OccupiedBy", nil)
	machine.station.Label.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nLIBRE"
	if machine.station.Prompt then machine.station.Prompt.Enabled = true end
	player:SetAttribute("TrainingStation", nil)
	player:SetAttribute("Aparato", nil)
	if character and character.Parent then
		for _, name in ipairs({ "PoseAparato", "PropAparato", "AparatoAnim", "AparatoAnimInicio", "AparatoAnimDuracion",
			"CuerdaInicio", "CuerdaPeriodo", "AparatoRacha" }) do
			character:SetAttribute(name, nil)
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			character:PivotTo(standUpCFrame(machine, character))
			root.Anchored = false
		end
	end
	if message then notify(player, message) end
end

-- Recompensa con tope por minuto (compartido entre estos aparatos) y tope del rango.
local function reward(player, stats, multiplier, tired)
	local data = playerData.GetSnapshot(player)
	if not data or player:GetAttribute("EstadoDatos") ~= "Listo" then return end
	local now = workspace:GetServerTimeNow()
	local window = windows[player]
	if not window or now - window.start >= 60 then
		window = { start = now, gained = {}, fraction = window and window.fraction or {}, nextNotice = window and window.nextNotice or 0 }
		windows[player] = window
	end
	local cap = Stats.RankCaps[data.Rango]
	local capped, limited, count = 0, false, 0
	for stat, perLevel in pairs(stats) do
		count += 1
		if data[stat] >= cap then
			capped += 1
		else
			local amount = perLevel * multiplier * (tired and Config.TiredRewardMultiplier or 1)
			local room = Config.MaxPerMinute - (window.gained[stat] or 0)
			if amount > room then amount, limited = math.max(room, 0), true end
			window.gained[stat] = (window.gained[stat] or 0) + amount
			local total = (window.fraction[stat] or 0) + amount
			local whole = math.floor(total)
			window.fraction[stat] = total - whole
			if whole >= 1 then playerData.SetStat(player, stat, math.min(data[stat] + whole, cap)) end
		end
	end
	if (capped == count or limited) and now >= window.nextNotice then
		window.nextNotice = now + Config.NoticeSeconds
		notify(player, capped == count and Training.MaxMessage or Training.Bag.LimitMessage)
	end
end

local function spendOrStop(player, amount)
	local _, exhausted = combat.SpendEnergy(player, amount)
	if exhausted then finish(player, Config.Messages.Tired) end
	return exhausted
end

function Apparatus.Begin(player, stationId)
	local machine = machines[stationId]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not machine or machine.owner or sessions[player] or not root or not humanoid or humanoid.Health <= 0 then return false end
	if player:GetAttribute("EstadoDatos") ~= "Listo" or not player:GetAttribute("AparienciaElegida") then return false end
	if player:GetAttribute("TrainingStation") then notify(player, Config.Messages.Busy) return false end
	if character:GetAttribute("Agotado") then notify(player, Config.Messages.Tired) return false end
	if (root.Position - machine.station.Host.Position).Magnitude > Training.PromptDistance + 2 then return false end
	local definition = machine.definition
	local now = workspace:GetServerTimeNow()
	machine.owner = player
	machine.level = math.min(definition.StartLevel, maxLevel(definition, player))
	sessions[player] = { machine = machine, character = character, busyUntil = 0, streak = 0, nextLevelChange = 0,
		usedIndex = 0 }
	local model = machine.station.Model
	model:SetAttribute("Occupied", true)
	model:SetAttribute("OccupiedBy", player.UserId)
	machine.station.Label.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nOCUPADA"
	machine.station.Prompt.Enabled = false
	player:SetAttribute("TrainingStation", stationId)
	player:SetAttribute("Aparato", stationId)
	root.Anchored = true
	character:PivotTo(placeCFrame(machine, character))
	character:SetAttribute("PoseAparato", definition.Pose)
	character:SetAttribute("PropAparato", definition.Prop)
	if definition.Lying then setRackVisible(machine, false) end
	if definition.Type == "Rhythm" then
		sessions[player].ropeStart = now + definition.LeadIn
		character:SetAttribute("CuerdaInicio", sessions[player].ropeStart)
		character:SetAttribute("CuerdaPeriodo", period(definition, machine.level))
		character:SetAttribute("AparatoRacha", 0)
	end
	updateSign(machine, player)
	return true
end

local function trip(player, session, now)
	local definition, character = session.machine.definition, session.character
	session.streak = 0
	character:SetAttribute("AparatoRacha", 0)
	play(character, definition.Fail, definition.FailSeconds)
	-- La cuerda vuelve a girar tras un momento; las vueltas se cuentan desde ahí.
	session.ropeStart = now + definition.LeadIn
	session.usedIndex = 0
	character:SetAttribute("CuerdaInicio", session.ropeStart)
	notify(player, Config.Messages.Tripped)
	spendOrStop(player, definition.BadCost)
end

-- Clic: una repetición (Rep) o un salto (Rhythm). En la cuerda, el cliente manda la hora de servidor
-- en que dio clic; se acepta solo si es de hace menos de LatencySeconds.
function Apparatus.Action(player, clickTime)
	local session = sessions[player]
	if not session then return false end
	local machine, character = session.machine, session.character
	local definition, level = machine.definition, machine.level
	local now = workspace:GetServerTimeNow()
	local tired = combat.IsTired(player)
	if definition.Type == "Rep" then
		if now < session.busyUntil then
			-- Clic antes de terminar la anterior: sale mal, gasta energía y no da nada.
			session.busyUntil = now + definition.FailSeconds * 0.5
			play(character, definition.Fail, definition.FailSeconds * 0.5)
			notify(player, Config.Messages.TooFast)
			spendOrStop(player, definition.BadCost)
			return false
		end
		if level > maxLevel(definition, player) then
			-- Demasiado peso: esfuerzo fallido.
			session.busyUntil = now + definition.FailSeconds
			play(character, definition.Fail, definition.FailSeconds)
			notify(player, Config.Messages.TooHeavy)
			spendOrStop(player, definition.FailCost)
			return false
		end
		local duration = (definition.RepSecondsBase + level * definition.RepSecondsPerLevel) * (tired and 1.3 or 1)
		session.busyUntil = now + duration
		play(character, definition.Rep, duration)
		if spendOrStop(player, definition.EnergyBase + definition.EnergyPerLevel * level) then return false end
		reward(player, definition.Stats, level, tired)
		return true
	end
	-- Cuerda para saltar
	if type(clickTime) ~= "number" or clickTime ~= clickTime then clickTime = now end
	clickTime = math.clamp(clickTime, now - definition.LatencySeconds, now)
	if now < session.ropeStart or now < session.busyUntil then return false end
	local p = period(definition, level)
	local index = math.floor((clickTime - session.ropeStart) / p + 0.5)
	local bottom = session.ropeStart + index * p
	if index >= 1 and index > session.usedIndex and math.abs(clickTime - bottom) <= definition.Window then
		session.usedIndex = index
		session.streak += 1
		session.busyUntil = now + definition.JumpSeconds * 0.6
		character:SetAttribute("AparatoRacha", session.streak)
		play(character, definition.Rep, definition.JumpSeconds)
		if spendOrStop(player, definition.EnergyPerLevel * level) then return false end
		local bonus = 1 + math.min(session.streak, definition.StreakBonusMax) * definition.StreakBonus
		reward(player, definition.Stats, level * bonus, tired)
		return true
	end
	trip(player, session, now)
	return false
end

function Apparatus.ChangeLevel(player, delta)
	local session = sessions[player]
	if not session or (delta ~= 1 and delta ~= -1) then return false end
	local now = workspace:GetServerTimeNow()
	if now < session.nextLevelChange then return false end
	session.nextLevelChange = now + 0.12
	local machine = session.machine
	local definition = machine.definition
	local level = math.clamp(machine.level + delta, definition.MinLevel, definition.MaxLevel)
	if level == machine.level then return false end
	if definition.Type == "Rhythm" then
		-- Conserva el punto de la vuelta para que la cuerda no salte al cambiar de velocidad.
		local oldPeriod, newPeriod = period(definition, machine.level), period(definition, level)
		if now > session.ropeStart then
			local phase = (now - session.ropeStart) / oldPeriod
			session.ropeStart = now - phase * newPeriod
			session.usedIndex = math.floor(phase + 0.5)
		end
		session.character:SetAttribute("CuerdaInicio", session.ropeStart)
		session.character:SetAttribute("CuerdaPeriodo", newPeriod)
	end
	machine.level = level
	updateSign(machine, player)
	return true
end

function Apparatus.SetLevel(player, level)
	local session = sessions[player]
	if not session or type(level) ~= "number" then return false end
	local target = math.clamp(math.floor(level), session.machine.definition.MinLevel, session.machine.definition.MaxLevel)
	while session.machine.level ~= target do
		session.nextLevelChange = 0
		Apparatus.ChangeLevel(player, target > session.machine.level and 1 or -1)
	end
	return true
end

function Apparatus.Leave(player)
	finish(player, Config.Messages.Left)
end

function Apparatus.Start(dataService, combatService, stations)
	playerData, combat = dataService, combatService
	for id, station in pairs(stations) do
		local definition = Config.Stations[station.Kind]
		if definition then
			local model = station.Model
			local mat = model:FindFirstChild("Tapete")
			-- Letrero junto al aparato con el peso o la velocidad.
			local board = Instance.new("Part")
			board.Name, board.Anchored, board.CanCollide = "Pantalla", true, false
			board.Size, board.Color, board.Material = Vector3.new(4.4, 1.8, 0.2), Theme.Gym.Dark, Enum.Material.SmoothPlastic
			board.CFrame = CFrame.new(mat.Position + Vector3.new(-5.2, 3.2, 3))
			board.Parent = model
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
			gui.Parent = board
			local label = Instance.new("TextLabel")
			label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			label.Font, label.TextScaled, label.TextColor3 = Theme.TitleFont, true, Theme.Text
			label.Parent = gui
			local machine = { station = station, definition = definition, sign = label }
			machines[id] = machine
			updateSign(machine)
			station.Prompt.ActionText = "Usar"
			station.Prompt.KeyboardKeyCode = Config.PromptKey
			station.Prompt.Triggered:Connect(function(player) Apparatus.Begin(player, id) end)
		end
	end
	Remotes.ApparatusInput.OnServerEvent:Connect(function(player, action, value)
		if action == "Action" then Apparatus.Action(player, value)
		elseif action == "Level" then Apparatus.ChangeLevel(player, value)
		elseif action == "Leave" then Apparatus.Leave(player) end
	end)
	Players.PlayerRemoving:Connect(function(player)
		finish(player)
		windows[player] = nil
	end)
	-- Vigilancia: muerte, desconexión o una vuelta de cuerda sin saltar.
	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for player, session in pairs(sessions) do
			local character = session.character
			local humanoid = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
			if player.Parent ~= Players or not humanoid or humanoid.Health <= 0 or player.Character ~= character then
				finish(player)
			elseif session.machine.definition.Type == "Rhythm" and now > session.ropeStart then
				local definition = session.machine.definition
				local p = period(definition, session.machine.level)
				local missed = session.usedIndex + 1
				if now > session.ropeStart + missed * p + definition.Window + definition.LatencySeconds then
					trip(player, session, now)
				end
			end
		end
	end)
end

return Apparatus
