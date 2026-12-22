-- Fase 4: pantalla de la pelea en el ring (solo visual; todo lo decide FightService).
-- Arriba: vida y energía de los dos, nombre del rival, round y tiempo. En medio: «ROUND 1», «¡PELEA!»,
-- descanso, KO con conteo, contraataque y el resultado. La campana suena al empezar y terminar cada round.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Fight"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Kit.Colors
local player = Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
-- Hay varios rings (etiqueta "Ring"); el HUD sigue al ring donde peleas.
if not workspace:WaitForChild("Ring", 60) then return end
local ring = workspace.Ring
local function myRing()
	for _, candidate in ipairs(CollectionService:GetTagged("Ring")) do
		if candidate:GetAttribute("Jugador") == player.UserId or candidate:GetAttribute("Jugador2") == player.UserId then return candidate end
	end
	return nil
end
-- En PvP (2026-12-13) el segundo jugador ve la pelea desde su lado: «tú» es él y el rival es el jugador A.
local function rivalView(target)
	local second = target:GetAttribute("Jugador2")
	if second == player.UserId then
		local other = Players:GetPlayerByUserId(target:GetAttribute("Jugador") or 0)
		return other and other.Character, target:GetAttribute("NombreJugador") or "Rival", true
	elseif second then
		local other = Players:GetPlayerByUserId(second)
		return other and other.Character, target:GetAttribute("Rival") or "Rival", false
	end
	local fighters = target:FindFirstChild("Peleadores")
	return fighters and fighters:FindFirstChild("Rival"), target:GetAttribute("Rival") or "Rival", false
end

---------------------------------------------------------------- campana (una por ring, se oye cerca de él)
local function setupBell(target)
	local bell = Instance.new("Sound")
	bell.Name, bell.SoundId, bell.Volume = "Campana", Config.Sounds.Bell, 0.8
	bell.RollOffMinDistance, bell.RollOffMaxDistance = 30, 160
	bell.Parent = target:WaitForChild("Lona", 10) or target
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ bell }) end)
		if not bell.IsLoaded then bell.SoundId = Config.Sounds.BellFallback end
	end)
	local lastBell = target:GetAttribute("Campana")
	target:GetAttributeChangedSignal("Campana"):Connect(function()
		local at = target:GetAttribute("Campana")
		if at and at ~= lastBell and workspace:GetServerTimeNow() - at < 1 then bell:Play() end
		lastBell = at
	end)
end
for _, target in ipairs(CollectionService:GetTagged("Ring")) do task.spawn(setupBell, target) end
CollectionService:GetInstanceAddedSignal("Ring"):Connect(setupBell)

---------------------------------------------------------------- interfaz
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FightHUD", false, 8, false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")
local function label(parent, size, position, anchor, text, textSize, color, font)
	local l = Instance.new("TextLabel")
	l.Size, l.Position, l.AnchorPoint = size, position, anchor or Vector2.zero
	l.BackgroundTransparency, l.Text, l.TextSize = 1, text or "", textSize or 16
	l.TextColor3, l.Font = color or Theme.Text, font or Kit.TitleFont
	l.Parent = parent
	Kit.TextStroke(l, UI.Ink, math.clamp(math.floor((textSize or 16) / 12), 1, 4))
	return l
end
-- Marcador (maqueta «pelea»): dos paneles biselados azul y rojo con la vida por segmentos y el reloj dorado al centro.
local top = Instance.new("Frame")
top.Name, top.BackgroundTransparency, top.AnchorPoint = "Marcador", 1, Vector2.new(0.5, 0)
top.Size, top.Parent = UDim2.fromOffset(1080, 140), gui
Kit.Adapt(top, function(phone, unit) top.Position = UDim2.new(0.5, 0, 0, (phone and 2 or 4) * unit) end, 0.635)
local function bar(parent, x, y, width, height, color, options)
	local back, fill = Instance.new("Frame"), Instance.new("Frame")
	back.Position, back.Size, back.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height), parent
	return back, Kit.Bar(back, fill, color, options)
end
local function panel(left, skin, color)
	local frame = Instance.new("Frame")
	frame.Name, frame.Size = left and "Tu" or "Rival", UDim2.fromOffset(470, 106)
	frame.Position, frame.Parent = UDim2.fromOffset(left and 0 or 610, 12), top
	Kit.Skin(frame, skin, { Cut = 20, Glow = 0.7 })
	local L, R = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local name = Kit.Text(frame, "", 24, nil, { Name = "Nombre", Position = UDim2.fromOffset(left and 22 or 122, 12), Size = UDim2.fromOffset(326, 28),
		TextXAlignment = left and L or R, TextTruncate = Enum.TextTruncate.AtEnd })
	local percent = Kit.Text(frame, "100 %", 24, nil, { Name = "VidaPorcentaje", Position = UDim2.fromOffset(left and 348 or 22, 12), Size = UDim2.fromOffset(100, 28),
		TextXAlignment = left and R or L })
	local lifeBack, life = bar(frame, 22, 45, 426, 24, color, { Flip = left, Trail = true })
	local _, energy = bar(frame, left and 90 or 22, 80, 358, 11, Kit.Tone.Verde, { Flip = left, Segments = 6 })
	return { name = name, life = life, energy = energy, frame = frame, lifeBack = lifeBack, percent = percent, tone = left and Kit.Tone.Raro or Kit.Tone.Mitico }
end
local mine = panel(true, "VidrioAzul", Kit.Tone.Azul)
local rival = panel(false, "VidrioRojo", Kit.Tone.Rojo)
-- Retratos redondos (2026-12-19): el avatar real de Roblox de cada jugador; Beto, su propio aspecto.
local Avatar = require(ReplicatedStorage:WaitForChild("AvatarRetrato"))
Avatar.Preload(player.UserId)
for _, entry in ipairs({ mine, rival }) do
	local left = entry == mine
	local holder = Instance.new("Frame")
	holder.Name, holder.Size, holder.ZIndex = "Retrato", UDim2.fromOffset(92, 92), 3
	holder.Position = UDim2.fromOffset(left and -78 or 456, 7)
	holder.BackgroundColor3, holder.ClipsDescendants, holder.Parent = Color3.fromRGB(18, 22, 36), true, entry.frame
	Kit.Corner(holder, UDim.new(1, 0))
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = left and Kit.Tone.Azul or Kit.Tone.Rojo, 4, holder
	local shine = Instance.new("UIGradient")
	shine.Rotation, shine.Parent = 90, holder
	shine.Color = ColorSequence.new(Color3.fromRGB(70, 84, 120), Color3.fromRGB(14, 16, 28))
	entry.portrait = holder
end
local portraitKey, clearPortraits = nil, {}
local function setPortraits(rivalModel, rivalId)
	local key = tostring(rivalId or rivalModel)
	if key == portraitKey then return end
	portraitKey = key
	for _, clear in ipairs(clearPortraits) do clear() end
	clearPortraits = {
		Avatar.Bust(mine.portrait, player.UserId, nil, false),
		Avatar.Bust(rival.portrait, rivalId, rivalModel, true),
	}
end
local roundBox = Instance.new("Frame")
roundBox.Name, roundBox.Size, roundBox.Position, roundBox.Parent = "Reloj", UDim2.fromOffset(156, 130), UDim2.fromOffset(462, 0), top
Kit.Leather(roundBox,.24)
local roundText = Kit.Text(roundBox, "ROUND 1/3", 18, Kit.Tone.Oro, { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 20) })
local clock = Kit.Text(roundBox, "1:00", 44, nil, { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 48) })
local dots = {}
for i = 1, Config.Rounds do
	dots[i] = Kit.Sprite(roundBox, "BarraRelleno", UDim2.fromOffset(26, 8), { Name = "Round", ScaleType = Enum.ScaleType.Stretch, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, (i - (Config.Rounds + 1) / 2) * 25, 0, 100) })
end

-- Letrero grande al centro y aviso corto.
local banner = label(gui, UDim2.fromOffset(900, 100), UDim2.fromScale(0.5, 0.32), Vector2.new(0.5, 0.5), "", 76, Theme.Accent)
Kit.TextStroke(banner, UI.Ink, 5)
Kit.Caption(banner)
local function fitBanner()
	local short = #banner.Text <= 2
	local phone = Kit.IsPhone()
	local w = short and (banner.Text=="KO" and .28 or .2) or (phone and .72 or 1)
	banner.Piel.Marco.Size=UDim2.fromScale(w,phone and .84 or 1)
end
banner:GetPropertyChangedSignal("Text"):Connect(fitBanner)
Kit.AutoScale(banner)
local sub = label(gui, UDim2.fromOffset(700, 36), UDim2.fromScale(0.5, 0.41), Vector2.new(0.5, 0.5), "", 28, Theme.Text)
Kit.AutoScale(sub)
local flash = label(gui, UDim2.fromOffset(560, 50), UDim2.fromScale(0.5, 0.58), Vector2.new(0.5, 0.5), "", 40, UI.Orange)
flash.TextTransparency = 1
Kit.TextStroke(flash, UI.Ink, 3)
Kit.Caption(flash,UDim2.fromScale(1,1.17))
Kit.AutoScale(flash)

-- Resultado.
local result = Instance.new("Frame")
result.Name, result.Size, result.AnchorPoint, result.Position = "Resultado", UDim2.fromOffset(500, 250), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
result.Visible, result.Parent = false, gui
Kit.Skin(result, "MarcoOro", { Cut = 24, Glow = 0.8 })
Kit.AutoScale(result, 1.15)
local resultTitle = label(result, UDim2.new(1, 0, 0, 60), UDim2.fromOffset(0, 22), nil, "", 50, Theme.Accent)
local resultMethod = label(result, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 88), nil, "", 22, Theme.Text)
local resultDamage = label(result, UDim2.new(1, -24, 0, 48), UDim2.fromOffset(12, 126), nil, "", 17, Theme.Text, Kit.BodyFont)
resultDamage.TextWrapped = true
local resultBack = label(result, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 200), nil, "Regresas a tu esquina con la vida llena", 15, UI.Muted, Kit.BodyFont)

-- Rebote cada vez que cambia el letrero grande.
local lastBanner = ""
local function bannerPop()
	if banner.Text ~= lastBanner then
		lastBanner = banner.Text
		if banner.Text ~= "" then Kit.Pop(banner, 1.6) end
	end
end
local lastLife = {}
local function shakePanel(entry, key, value)
	if lastLife[key] and value < lastLife[key] - 0.001 then
		local frame = entry.frame
		entry.base = entry.base or frame.Position
		local base = entry.base
		task.spawn(function()
			for i = 1, 4 do
				frame.Position = base + UDim2.fromOffset((i % 2 == 0 and -1 or 1) * (5 - i), 0)
				task.wait(0.03)
			end
			frame.Position = base
		end)
	end
	lastLife[key] = value
end

local function showFlash(text)
	flash.Text, flash.TextTransparency = text, 0
	Kit.Pop(flash, 0.5)
	TweenService:Create(flash, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
end

---------------------------------------------------------------- pelea limpia
-- Durante la pelea se esconden (solo en esta pantalla) los letreros grandes y banderines que se ven desde
-- el ring, para que solo queden el ring, el rival y el HUD. Al terminar vuelven como estaban.
local SignNames = { LetreroRing = true, ZonaBox = true, ZonaFondo = true, Entrada = true, Descanso = true,
	Letrero = true, PataLetrero = true, Marcador = true, Estandarte = true, LuzEstado = true }
local hiddenParts, hiddenGuis = {}, {}
local function setSignsHidden(hide)
	if hide then
		local roots = CollectionService:GetTagged("Ring")
		table.insert(roots, workspace:FindFirstChild("GymFromRepo"))
		for _, root in ipairs(roots) do
			for _, item in ipairs(root and root:GetDescendants() or {}) do
				if item:IsA("BasePart") and SignNames[item.Name] and not hiddenParts[item] then
					hiddenParts[item] = item.Transparency
					item.Transparency = 1
					for _, child in ipairs(item:GetChildren()) do
						if child:IsA("SurfaceGui") and child.Enabled then
							child.Enabled = false
							table.insert(hiddenGuis, child)
						end
					end
				end
			end
		end
	else
		for item, transparency in pairs(hiddenParts) do
			if item.Parent then item.Transparency = transparency end
		end
		for _, child in ipairs(hiddenGuis) do
			if child.Parent then child.Enabled = true end
		end
		hiddenParts, hiddenGuis = {}, {}
	end
end

---------------------------------------------------------------- ciclo
local lastState, fightStart, lastCounter = nil, nil, nil
local lastClock = string.format("%d:%02d", math.floor(Config.RoundSeconds / 60), Config.RoundSeconds % 60)
-- Porcentaje de vida: redondeado hacia arriba (1 % hasta caer a 0), y se pinta naranja y luego rojo al bajar.
local function showPercent(entry, value, maximum)
	local ratio = math.clamp((value or 0) / math.max(maximum or 1, 1), 0, 1)
	local shown = math.max(0, math.ceil(ratio * 100 - 1e-6))
	entry.percent.Text = shown .. " %"
	entry.percent.TextColor3 = ratio > 0.5 and entry.tone or (ratio > 0.25 and UI.Orange or UI.Red:Lerp(Color3.new(1, 1, 1), 0.15))
end
local function fill(meter, value, maximum)
	Kit.SetBar(meter, (value or 0) / math.max(maximum or 1, 1))
end
-- 2026-12-19: el cambio se mide contra el estado anterior de la pelea, no contra gui.Enabled. Si la pelea terminaba
-- con la pantalla de resultado abierta, gui ya estaba apagado y el panel de stats nunca volvía.
local wasFighting = false
RunService.RenderStepped:Connect(function()
	ring = myRing() or ring
	local state = ring:GetAttribute("Estado")
	local fighting = (ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId) and state ~= "Libre"
	if wasFighting ~= fighting then
		wasFighting = fighting
		-- Durante la pelea se esconde el panel de stats para que no tape las barras.
		local stats = player.PlayerGui:FindFirstChild("StatsHUD")
		if stats then stats.Enabled = not fighting end
		setSignsHidden(fighting)
		if fighting then Kit.Pop(top, 0.85) end
	end
	-- La pantalla de resultado tapa todo: mientras está abierta no se ve el marcador.
	local resultScreen = player.PlayerGui:FindFirstChild("ResultadoPelea")
	gui.Enabled = fighting and not (resultScreen and resultScreen.Enabled)
	top.Visible = not player:GetAttribute("IntroCamera") and not (state == "Resultado" and Kit.IsPhone())
	if not fighting then
		lastState, lastLife = nil, {}
		if portraitKey then
			portraitKey = nil
			for _, clear in ipairs(clearPortraits) do clear() end
			clearPortraits = {}
		end
		return
	end
	local now = workspace:GetServerTimeNow()
	local character = player.Character
	local npc, rivalName, flipped = rivalView(ring)
	local rivalPlayer = npc and Players:GetPlayerFromCharacter(npc)
	if npc then setPortraits(npc, rivalPlayer and rivalPlayer.UserId or nil) end
	-- Barras
	mine.name.Text = Kit.Upper(player.DisplayName)
	if character then
		fill(mine.life, character:GetAttribute("Vida"), character:GetAttribute("VidaMax"))
		showPercent(mine, character:GetAttribute("Vida"), character:GetAttribute("VidaMax"))
		shakePanel(mine, "mine", character:GetAttribute("Vida") or 0)
	end
	fill(mine.energy, player:GetAttribute("Energia"), player:GetAttribute("EnergiaMax"))
	rival.name.Text = Kit.Upper(rivalName)
	if npc then
		fill(rival.life, npc:GetAttribute("Vida"), npc:GetAttribute("VidaMax"))
		showPercent(rival, npc:GetAttribute("Vida"), npc:GetAttribute("VidaMax"))
		shakePanel(rival, "rival", npc:GetAttribute("Vida") or 0)
		-- La energía de un jugador está en el Player; la del NPC, en su modelo.
		local owner = Players:GetPlayerFromCharacter(npc) or npc
		fill(rival.energy, owner:GetAttribute("Energia"), owner:GetAttribute("EnergiaMax"))
	end
	-- Round y tiempo
	local round, rounds = ring:GetAttribute("Round") or 1, ring:GetAttribute("Rounds") or Config.Rounds
	roundText.Text = string.format("ROUND %d/%d", round, rounds)
	for i, dot in ipairs(dots) do dot.ImageColor3 = i <= round and Kit.Tone.Oro or Color3.fromRGB(70, 78, 94) end
	local ends = ring:GetAttribute("Fin")
	local left = ends and math.max(0, math.ceil(ends - now)) or 0
	-- El reloj nunca queda en «—»: en el round cuenta hacia atrás, en el descanso muestra el descanso y al terminar
	-- (KO o resultado) se queda congelado en el tiempo en que acabó la pelea.
	if state == "Round" then
		lastClock = string.format("%d:%02d", math.floor(left / 60), left % 60)
		clock.Text = lastClock
	elseif state == "Descanso" then
		clock.Text = string.format("0:%02d", left)
	elseif state == "Presentacion" then
		lastClock = string.format("%d:%02d", math.floor(Config.RoundSeconds / 60), Config.RoundSeconds % 60)
		clock.Text = lastClock
	else
		clock.Text = lastClock
	end
	-- Letrero central según el momento de la pelea
	if state ~= lastState then
		if state == "Round" then fightStart = now end
		lastState = state
	end
	-- Mientras el ganador festeja (cámara encima de él), solo el letrero de arriba; luego el panel.
	local celebrating = state == "Resultado" and now < (ring:GetAttribute("FestejoHasta") or 0)
	-- El panel de resultado ahora es la pantalla completa de ResultadoPelea.client (2026-12-18).
	local showResult = false
	if showResult and not result.Visible then Kit.Pop(result, 0.5) end
	result.Visible = showResult
	-- En el festejo el letrero va abajo, para no tapar al que gana.
	banner.Position = UDim2.fromScale(0.5, celebrating and 0.86 or 0.32)
	if state == "Presentacion" then
		banner.Text, sub.Text = "", ""
	elseif state == "Descanso" then
		banner.Text, sub.Text = "DESCANSO", string.format("Round %d en %d s · a tu esquina", round, left)
	elseif state == "Round" then
		local elapsed = fightStart and now - fightStart or 99
		banner.TextSize = game:GetService("UserInputService").TouchEnabled and 48 or 76
		banner.Text = elapsed < 1.2 and ("ROUND " .. round .. " · ¡PELEA!") or ""
		sub.Text = ""
	elseif state == "KO" then
		local count = ring:GetAttribute("Conteo")
		banner.Text = count and tostring(count) or "KO"
		local mineKO = character and character:GetAttribute("KO")
		sub.Text = mineKO and "¡Estás en la lona!" or "¡KO! El rival está en la lona"
	elseif state == "Resultado" then
		local w = ring:GetAttribute("Ganador")
		if flipped then w = w == "Jugador" and "Rival" or w == "Rival" and "Jugador" or w end
		banner.Text = celebrating and (w == "Jugador" and "¡GANASTE!" or w == "Rival" and "PERDISTE" or "") or ""
		sub.Text = ""
		local winner = w
		resultTitle.Text = winner == "Jugador" and "¡GANASTE!" or winner == "Rival" and "PERDISTE" or "EMPATE"
		Kit.SetSkin(result, "MarcoOro", 0.8)
		resultTitle.TextColor3 = winner == "Jugador" and Kit.Tone.Oro or winner == "Rival" and UI.Red or Theme.Text
		resultMethod.Text = "por " .. (ring:GetAttribute("Metodo") == "KO" and "KO" or "decisión")
		resultDamage.Text = string.format("Daño que hiciste: %d · daño que recibiste: %d%s",
			ring:GetAttribute(flipped and "DanoRival" or "DanoJugador") or 0, ring:GetAttribute(flipped and "DanoJugador" or "DanoRival") or 0,
			winner == "Rival" and "\nPerder no quita nada: ¡practica y vuelve!" or "")
	end
	bannerPop()
	-- Contraataque (esquive a tiempo + golpe que conecta).
	local counter = character and character:GetAttribute("Contraataque")
	if counter and counter ~= lastCounter then
		lastCounter = counter
		if now - counter < 1 then showFlash("¡CONTRAATAQUE!") end
	end
end)
