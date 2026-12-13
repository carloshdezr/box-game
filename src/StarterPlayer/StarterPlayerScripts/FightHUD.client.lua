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
local function bar(parent, y, color, height, trail)
	local back = Instance.new("Frame")
	back.Size, back.Position = UDim2.new(1, -20, 0, height), UDim2.fromOffset(10, y)
	back.Parent = parent
	local fill = Instance.new("Frame")
	fill.Size, fill.Parent = UDim2.fromScale(1, 1), back
	return back, fill, Kit.Bar(back, fill, color, { Trail = trail })
end
-- Contenedor superior: los dos paneles y el reloj se escalan juntos en celular.
local top = Instance.new("Frame")
top.Name, top.BackgroundTransparency = "Marcador", 1
top.AnchorPoint, top.Position, top.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 6), UDim2.fromOffset(680, 78)
top.Parent = gui
Kit.AutoScale(top)
-- Panel de cada peleador: nombre, vida (roja con estela) y energía (verde).
local function panel(anchorX, offsetX, align, accent)
	local frame = Instance.new("Frame")
	frame.Size, frame.AnchorPoint = UDim2.fromOffset(290, 74), Vector2.new(anchorX, 0)
	frame.Position = UDim2.new(0.5, offsetX, 0, 0)
	frame.Parent = top
	Kit.Panel(frame, { StrokeColor = accent, Thickness = 2, Relief = false })
	-- Relieve (2026-12-13): degradado teñido del color del peleador, brillo arriba, sombra interior y borde doble.
	Kit.Gradient(frame, accent:Lerp(UI.PanelBottom, 0.55), UI.PanelBottom:Lerp(Color3.new(0, 0, 0), 0.35))
	Kit.Relief(frame, { Shine = 0.74, ShineHeight = 0.42, Shadow = 0.3, ShadowHeight = 22, Inner = accent:Lerp(Color3.new(1, 1, 1), 0.35), InnerTransparency = 0.3, Inset = 3, OuterThickness = 2.5 })
	local name = label(frame, UDim2.new(1, -86, 0, 22), UDim2.fromOffset(align == Enum.TextXAlignment.Left and 10 or 76, 4), nil, "", 18, Theme.Text)
	name.TextXAlignment = align
	name.TextTruncate = Enum.TextTruncate.AtEnd
	-- Vida en número (2026-12-13): porcentaje grande del lado contrario al nombre, junto a la barra.
	local percent = label(frame, UDim2.fromOffset(70, 26), UDim2.new(align == Enum.TextXAlignment.Left and 1 or 0, align == Enum.TextXAlignment.Left and -78 or 8, 0, 2), nil, "100 %", 24, Theme.Text)
	percent.Name = "VidaPorcentaje"
	percent.TextXAlignment = align == Enum.TextXAlignment.Left and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
	local lifeBack, life, lifeBar = bar(frame, 30, accent, 18, true)
	local _, energy, energyBar = bar(frame, 54, UI.Green, 10)
	life.AnchorPoint = Vector2.new(anchorX == 1 and 1 or 0, 0)
	life.Position = UDim2.fromScale(anchorX == 1 and 1 or 0, 0)
	lifeBar.trail.AnchorPoint, lifeBar.trail.Position = life.AnchorPoint, life.Position
	energy.AnchorPoint, energy.Position = life.AnchorPoint, life.Position
	return { name = name, life = lifeBar, energy = energyBar, frame = frame, lifeBack = lifeBack, percent = percent }
end
local mine = panel(1, -50, Enum.TextXAlignment.Left, UI.Blue)
local rival = panel(0, 50, Enum.TextXAlignment.Right, UI.Red)
local roundBox = Instance.new("Frame")
roundBox.Size, roundBox.AnchorPoint, roundBox.Position = UDim2.fromOffset(92, 78), Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, -2)
roundBox.Parent = top
Kit.Panel(roundBox, { StrokeColor = UI.Gold, Thickness = 2, Relief = false })
Kit.Relief(roundBox, { Shine = 0.72, ShineHeight = 0.42, Shadow = 0.3, ShadowHeight = 22, Inner = UI.Gold, InnerTransparency = 0.35, Inset = 3, OuterThickness = 2.5 })
local roundText = label(roundBox, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 6), nil, "R1/3", 18, Theme.Accent)
local clock = label(roundBox, UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 32), nil, "1:00", 32, Theme.Text)

-- Letrero grande al centro y aviso corto.
local banner = label(gui, UDim2.fromOffset(760, 100), UDim2.fromScale(0.5, 0.32), Vector2.new(0.5, 0.5), "", 76, Theme.Accent)
Kit.TextStroke(banner, UI.Ink, 5)
Kit.AutoScale(banner)
local sub = label(gui, UDim2.fromOffset(700, 36), UDim2.fromScale(0.5, 0.41), Vector2.new(0.5, 0.5), "", 28, Theme.Text)
Kit.AutoScale(sub)
local flash = label(gui, UDim2.fromOffset(560, 50), UDim2.fromScale(0.5, 0.58), Vector2.new(0.5, 0.5), "", 40, UI.Orange)
flash.TextTransparency = 1
Kit.TextStroke(flash, UI.Ink, 3)
Kit.AutoScale(flash)

-- Resultado.
local result = Instance.new("Frame")
result.Size, result.AnchorPoint, result.Position = UDim2.fromOffset(440, 220), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
result.Visible, result.Parent = false, gui
Kit.Panel(result, { Thickness = 4, StrokeColor = UI.Gold, Relief = false })
Kit.Relief(result, { Shine = 0.78, ShineHeight = 0.35, Shadow = 0.35, ShadowHeight = 40, Inner = UI.Gold, InnerTransparency = 0.4, Inset = 6, OuterThickness = 3 })
Kit.AutoScale(result)
local ribbon = Instance.new("Frame")
ribbon.Size, ribbon.Position, ribbon.BorderSizePixel = UDim2.new(1, 0, 0, 6), UDim2.fromOffset(0, 0), 0
ribbon.BackgroundColor3, ribbon.Parent = UI.Gold, result
Kit.Corner(ribbon, 3)
local resultTitle = label(result, UDim2.new(1, 0, 0, 60), UDim2.fromOffset(0, 16), nil, "", 52, Theme.Accent)
local resultMethod = label(result, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 80), nil, "", 22, Theme.Text)
local resultDamage = label(result, UDim2.new(1, -24, 0, 48), UDim2.fromOffset(12, 112), nil, "", 17, Theme.Text, Kit.BodyFont)
resultDamage.TextWrapped = true
local resultBack = label(result, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 176), nil, "Regresas a tu esquina con la vida llena", 15, UI.Muted, Kit.BodyFont)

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
-- Porcentaje de vida: redondeado hacia arriba (1 % hasta caer a 0), y se pinta naranja y luego rojo al bajar.
local function showPercent(entry, value, maximum)
	local ratio = math.clamp((value or 0) / math.max(maximum or 1, 1), 0, 1)
	local shown = math.ceil(ratio * 100 - 1e-6)
	entry.percent.Text = shown .. " %"
	entry.percent.TextColor3 = ratio > 0.5 and Theme.Text or (ratio > 0.25 and UI.Orange or UI.Red:Lerp(Color3.new(1, 1, 1), 0.15))
end
local function fill(meter, value, maximum)
	Kit.SetBar(meter, (value or 0) / math.max(maximum or 1, 1))
end
RunService.RenderStepped:Connect(function()
	ring = myRing() or ring
	local state = ring:GetAttribute("Estado")
	local fighting = (ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId) and state ~= "Libre"
	if gui.Enabled ~= fighting then
		-- Durante la pelea se esconde el panel de stats para que no tape las barras.
		local stats = player.PlayerGui:FindFirstChild("StatsHUD")
		if stats then stats.Enabled = not fighting end
		setSignsHidden(fighting)
		if fighting then Kit.Pop(top, 0.85) end
	end
	gui.Enabled = fighting
	if not fighting then lastState, lastLife = nil, {} return end
	local now = workspace:GetServerTimeNow()
	local character = player.Character
	local npc, rivalName, flipped = rivalView(ring)
	-- Barras
	mine.name.Text = player.DisplayName
	if character then
		fill(mine.life, character:GetAttribute("Vida"), character:GetAttribute("VidaMax"))
		showPercent(mine, character:GetAttribute("Vida"), character:GetAttribute("VidaMax"))
		shakePanel(mine, "mine", character:GetAttribute("Vida") or 0)
	end
	fill(mine.energy, player:GetAttribute("Energia"), player:GetAttribute("EnergiaMax"))
	rival.name.Text = rivalName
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
	roundText.Text = string.format("R%d/%d", round, rounds)
	local ends = ring:GetAttribute("Fin")
	local left = ends and math.max(0, math.ceil(ends - now)) or 0
	clock.Text = state == "Round" and string.format("%d:%02d", math.floor(left / 60), left % 60) or "—"
	-- Letrero central según el momento de la pelea
	if state ~= lastState then
		if state == "Round" then fightStart = now end
		lastState = state
	end
	-- Mientras el ganador festeja (cámara encima de él), solo el letrero de arriba; luego el panel.
	local celebrating = state == "Resultado" and now < (ring:GetAttribute("FestejoHasta") or 0)
	local showResult = state == "Resultado" and not celebrating
	if showResult and not result.Visible then Kit.Pop(result, 0.5) end
	result.Visible = showResult
	if state == "Presentacion" then
		banner.Text, sub.Text = "", ""
	elseif state == "Descanso" then
		banner.Text, sub.Text = "DESCANSO", string.format("Round %d en %d s · a tu esquina", round, left)
	elseif state == "Round" then
		local elapsed = fightStart and now - fightStart or 99
		banner.Text = elapsed < 1.2 and ("ROUND " .. round .. " · ¡PELEA!") or ""
		sub.Text = elapsed < 1.2 and ("Round " .. round) or ""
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
		resultTitle.TextColor3 = winner == "Jugador" and Theme.Accent or winner == "Rival" and UI.Red or Theme.Text
		resultMethod.Text = "por " .. (ring:GetAttribute("Metodo") == "KO" and "KO" or "decisión")
		resultDamage.Text = string.format("Daño que hiciste: %d · daño que recibiste: %d%s",
			ring:GetAttribute(flipped and "DanoRival" or "DanoJugador") or 0, ring:GetAttribute(flipped and "DanoJugador" or "DanoRival") or 0,
			winner == "Rival" and "\nPerder no quita stats: ¡entrena y vuelve!" or "")
	end
	bannerPop()
	-- Contraataque (esquive a tiempo + golpe que conecta).
	local counter = character and character:GetAttribute("Contraataque")
	if counter and counter ~= lastCounter then
		lastCounter = counter
		if now - counter < 1 then showFlash("¡CONTRAATAQUE!") end
	end
end)
