-- Cuerda de saltar y pera: ritmo validado por el servidor. E entra, Q/E nivel, Espacio sale.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Training = require(ReplicatedStorage.Config.Training)
local Stats = require(ReplicatedStorage.Config.Stats)
local Theme = require(ReplicatedStorage.Config.Theme)
local Ranks = require(ReplicatedStorage.Ranks)
local Remotes = ReplicatedStorage.Remotes
local Config = Training.Apparatus
local Apparatus = {}
local playerData, combat
local machines, sessions, windows = {}, {}, {}

local function notify(player, message)
	if player.Parent == Players then Remotes.TrainingState:FireClient(player, "Notice", message) end
end

local function maxLevel(definition, player)
 return math.min(definition.MaxLevel,Ranks.LevelCap(player:GetAttribute("Rango")))
end

local function period(definition, level)
	return definition.PeriodBase - level * definition.PeriodPerLevel
end

local function updateSign(machine, player)
 local definition,level=machine.definition,machine.level
 machine.sign.Text=level and string.format("%s %d\n%.2f s por acción",definition.SignTitle,level,period(definition,level))
  or ((Training.DisplayNames[machine.station.Kind] or machine.station.Kind).."\nE para usar")
 machine.sign.TextColor3=Theme.Text
end

local function play(character, name, duration)
	character:SetAttribute("AparatoAnimDuracion", duration)
	character:SetAttribute("AparatoAnim", name)
	character:SetAttribute("AparatoAnimInicio", workspace:GetServerTimeNow())
end

-- Ritmo del aparato (cuerda o pera): en el personaje (para dibujar la cuerda) y en el modelo (pera).
local function publishRhythm(machine, character, start)
	local p = period(machine.definition, machine.level)
	character:SetAttribute("CuerdaInicio", start)
	character:SetAttribute("CuerdaPeriodo", p)
	machine.station.Model:SetAttribute("RitmoInicio", start)
	machine.station.Model:SetAttribute("RitmoPeriodo", p)
end

-- Dónde se coloca el personaje: acostado en el banco o en la colchoneta, colgado de la barra o de pie.
local function placeCFrame(machine, character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.HumanoidRootPart
	local model = machine.station.Model
	local mat = model:FindFirstChild("Tapete")
	local floor = mat.Position.Y + mat.Size.Y / 2
	local offset = machine.definition.StandOffset or 1
	local position = Vector3.new(mat.Position.X, floor + humanoid.HipHeight + root.Size.Y / 2, mat.Position.Z + offset)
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

local function finish(player, message)
	local session = sessions[player]
	if not session then return end
	sessions[player] = nil
	local machine, character = session.machine, session.character
	machine.owner, machine.level = nil, nil
	updateSign(machine, player)
	local model = machine.station.Model
	model:SetAttribute("Occupied", false)
	model:SetAttribute("OccupiedBy", nil)
	model:SetAttribute("RitmoInicio", nil)
	model:SetAttribute("RitmoPeriodo", nil)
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
			local whole = math.floor(total + 1e-6)
			window.fraction[stat] = math.max(0, total - whole)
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
	machine.level = math.min(definition.StartLevel, (maxLevel(definition, player)))
	sessions[player] = { machine = machine, character = character, busyUntil = 0, streak = 0, nextLevelChange = 0,
		usedIndex = 0 }
	local model = machine.station.Model
	model:SetAttribute("Occupied", true)
	model:SetAttribute("OccupiedBy", player.UserId)
	machine.station.Label.Text = (Training.DisplayNames[machine.station.Kind] or machine.station.Kind) .. "\nOCUPADA"
	machine.station.Prompt.Enabled = false
	player:SetAttribute("TrainingStation", stationId)
	player:SetAttribute("Aparato", stationId)
	combat.Block(player, false)
	root.Anchored = true
	character:PivotTo(placeCFrame(machine, character))
	character:SetAttribute("PoseAparato", definition.Pose)
	character:SetAttribute("PropAparato", definition.Prop)
	if definition.Type == "Rhythm" then
		sessions[player].ropeStart = now + definition.LeadIn
		publishRhythm(machine, character, sessions[player].ropeStart)
		character:SetAttribute("AparatoRacha", 0)
	end
	updateSign(machine, player)
	return true
end

local function softMiss(player, session, cost)
	-- Pera: fallar solo corta la racha (la pera sigue rebotando al mismo ritmo).
	if session.streak > 0 then notify(player, Config.Messages.LostRhythm) end
	session.streak, session.lastHand = 0, nil
	session.character:SetAttribute("AparatoRacha", 0)
	if cost then spendOrStop(player, cost) end
end

local function trip(player, session, now)
	local definition, character = session.machine.definition, session.character
	session.streak = 0
	character:SetAttribute("AparatoRacha", 0)
	play(character, definition.Fail, definition.FailSeconds)
	-- La cuerda vuelve a girar tras un momento; las vueltas se cuentan desde ahí.
	session.ropeStart = now + definition.LeadIn
	session.usedIndex = 0
	publishRhythm(session.machine, character, session.ropeStart)
	notify(player, Config.Messages.Tripped)
	spendOrStop(player, definition.BadCost)
end

-- Clic: una repetición (Rep), un salto o un golpe a la pera (Rhythm). En los de ritmo, el cliente manda la
-- hora de servidor en que dio clic; se acepta solo si es de hace menos de LatencySeconds. En la pera
-- también manda la mano ("Izq" o "Der"), que debe alternar.
function Apparatus.Action(player, clickTime, hand)
	local session = sessions[player]
	if not session then return false end
	local machine, character = session.machine, session.character
	local definition, level = machine.definition, machine.level
	local now = workspace:GetServerTimeNow()
	local tired = combat.IsTired(player)
	-- Cuerda para saltar y pera
	if definition.Alternate and hand ~= "Izq" and hand ~= "Der" then return false end
	if type(clickTime) ~= "number" or clickTime ~= clickTime then clickTime = now end
	clickTime = math.clamp(clickTime, now - definition.LatencySeconds, now)
	if now < session.ropeStart or now < session.busyUntil then return false end
	local p = period(definition, level)
	local index = math.floor((clickTime - session.ropeStart) / p + 0.5)
	local bottom = session.ropeStart + index * p
	local rightHand = not definition.Alternate or hand ~= session.lastHand
	if index >= 1 and index > session.usedIndex and math.abs(clickTime - bottom) <= definition.Window and rightHand then
		session.usedIndex = index
		session.streak += 1
		session.lastHand = hand
		session.busyUntil = now + definition.JumpSeconds * 0.6
		character:SetAttribute("AparatoRacha", session.streak)
		play(character, definition.Hits and definition.Hits[hand] or definition.Rep, definition.JumpSeconds)
		if spendOrStop(player, definition.EnergyPerLevel * level) then return false end
		local bonus = 1 + math.min(session.streak, definition.StreakBonusMax) * definition.StreakBonus
		reward(player, definition.Stats, p * (1 + (level - 1) * Config.LevelRewardStep) * bonus, tired)
		return true
	end
	if definition.SoftMiss then
		-- Golpe fuera de ritmo o con la misma mano: sale el golpe, pero sin ganancia y sin racha.
		if index >= 1 and math.abs(clickTime - bottom) <= p / 2 then session.usedIndex = math.max(index, session.usedIndex) end
		session.busyUntil = now + definition.JumpSeconds * 0.6
		play(character, definition.Hits[hand], definition.JumpSeconds)
		softMiss(player, session, definition.BadCost)
		return false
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
	local level = math.clamp(machine.level + delta, definition.MinLevel, maxLevel(definition, player))
	if level == machine.level then return false end
	if definition.Type == "Rhythm" then
		-- Conserva el punto de la vuelta para que la cuerda no salte al cambiar de velocidad.
		local oldPeriod, newPeriod = period(definition, machine.level), period(definition, level)
		if now > session.ropeStart then
			local phase = (now - session.ropeStart) / oldPeriod
			session.ropeStart = now - phase * newPeriod
			session.usedIndex = math.floor(phase + 0.5)
		end
		machine.level = level
		publishRhythm(machine, session.character, session.ropeStart)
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
			board.Size, board.Color, board.Material = Vector3.new(4.4, 1.8, 0.2), Theme.Gym.Navy, Enum.Material.SmoothPlastic
			board.CastShadow, board.CanQuery = false, false
			board.CFrame = CFrame.new(mat.Position + Vector3.new(-5.2, 3.2, 3))
			board.Parent = model
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
			gui.Parent = board
			local label = Instance.new("TextLabel")
			label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			label.Font, label.TextScaled, label.TextColor3 = Enum.Font.FredokaOne, true, Theme.Text
			label.Size, label.Position = UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.14)
			label.Parent = gui
			local bar = Instance.new("Frame")
			bar.BorderSizePixel, bar.BackgroundColor3, bar.Size = 0, Theme.Gym.Gold, UDim2.new(1, 0, 0.09, 0)
			bar.Parent = gui
			local machine = { station = station, definition = definition, sign = label }
			machines[id] = machine
			updateSign(machine)
			station.Prompt.ActionText = "Usar"
			station.Prompt.KeyboardKeyCode = station.Model:GetAttribute("Zone") == "Box" and Config.BoxPromptKey or Config.PromptKey
			station.Prompt.Triggered:Connect(function(player) Apparatus.Begin(player, id) end)
		end
	end
	Remotes.ApparatusInput.OnServerEvent:Connect(function(player, action, value, hand)
		if action == "Action" then Apparatus.Action(player, value, hand)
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
					if definition.SoftMiss then
						session.usedIndex = missed
						if session.streak > 0 then softMiss(player, session) end
					else
						trip(player, session, now)
					end
				end
			end
		end
	end)
end

return Apparatus
