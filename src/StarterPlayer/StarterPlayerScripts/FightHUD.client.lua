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
if not workspace:WaitForChild("Ring", 60) then
	return
end
local ring = workspace.Ring
local function myRing()
	for _, candidate in ipairs(CollectionService:GetTagged("Ring")) do
		if
			candidate:GetAttribute("Jugador") == player.UserId
			or candidate:GetAttribute("Jugador2") == player.UserId
		then
			return candidate
		end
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
		pcall(function()
			ContentProvider:PreloadAsync({ bell })
		end)
		if not bell.IsLoaded then
			bell.SoundId = Config.Sounds.BellFallback
		end
	end)
	local lastBell = target:GetAttribute("Campana")
	target:GetAttributeChangedSignal("Campana"):Connect(function()
		local at = target:GetAttribute("Campana")
		if at and at ~= lastBell and workspace:GetServerTimeNow() - at < 1 then
			bell:Play()
		end
		lastBell = at
	end)
end
for _, target in ipairs(CollectionService:GetTagged("Ring")) do
	task.spawn(setupBell, target)
end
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
local Style = Config.Display
local Figure = require(ReplicatedStorage.CosmeticFigure)
local Ink, Paper, Mint, Red = Style.Ink, Style.Paper, Style.Mint, Style.Red
local U, O = UDim2.fromScale, UDim2.fromOffset
local function rect(parent, name, pos, size, color)
	local f = Instance.new("Frame")
	f.Name, f.Position, f.Size = name, pos, size
	f.BackgroundColor3, f.BorderSizePixel, f.Parent = color, 0, parent
	return f
end
local function title(parent, name, pos, size, color, align)
	local l = Instance.new("TextLabel")
	l.Name, l.Text, l.Position, l.Size = name, "", pos, size
	l.Font, l.TextColor3, l.BackgroundTransparency = Enum.Font.GothamBlack, color, 1
	l.TextScaled, l.TextXAlignment, l.Parent = true, align or Enum.TextXAlignment.Center, parent
	return l
end
-- Máscara diagonal para las alas y los retratos.
local function slant(frame, angle, cut)
	local mask = Instance.new("UIGradient")
	mask.Rotation = angle
	mask.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(cut, 1),
		NumberSequenceKeypoint.new(cut + 0.002, 0),
		NumberSequenceKeypoint.new(1 - cut - 0.002, 0),
		NumberSequenceKeypoint.new(1 - cut, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	mask.Parent = frame
end
local top = rect(gui, "Marcador", U(0.5, 0.016), O(1200, 104), Ink)
top.BackgroundTransparency = 1
top.AnchorPoint = Vector2.new(0.5, 0)
local scale = Instance.new("UIScale", top)
local function resize()
	local s = gui.AbsoluteSize
	scale.Scale = math.min(s.X / 1230, s.Y / 535, 1.55)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function bar(parent, name, x, y, w, h, tone, left)
	local bg = rect(parent, name, O(x, y), O(w, h), Color3.fromRGB(54, 59, 78))
	local function layer(key, color)
		local f = rect(bg, key, U(left and 0 or 1, 0), U(1, 1), color)
		f.AnchorPoint = Vector2.new(left and 0 or 1, 0)
		return f
	end
	local trail = name == "Vida" and layer("Estela", Paper)
	local front = layer("Valor", tone)
	if trail then
		rect(front, "Reflejo", U(0, 0), U(1, 0.17), Paper).BackgroundTransparency = 0.64
		rect(front, "Sombra", U(0, 0.83), U(1, 0.17), Ink).BackgroundTransparency = 0.8
	end
	return { front = front, trail = trail, tone = tone }
end
local function panel(left)
	local tone = left and Mint or Red
	local f = rect(top, left and "Tu" or "Rival", O(left and 0 or 645, 4), O(555, 90), Ink)
	slant(f, left and 24 or -24, 0.055)
	local portrait = rect(f, "Esquina", O(left and 7 or 467, 0), O(81, 90), tone)
	slant(portrait, left and 12 or -12, 0.14)
	local L, R = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local name = title(f, "Nombre", O(left and 96 or 115, 5), O(344, 22), Paper, left and L or R)
	local percent = title(f, "Porcentaje", O(left and 435 or 23, 1), O(94, 28), tone, left and R or L)
	local life = bar(f, "Vida", left and 94 or 32, 33, 429, 25, tone, left)
	local x = left and 96 or 247
	local z = left and 314 or 29
	local energy = bar(f, "Energia", x + 20, 67, 185, 9, Style.Energy, left)
	local guard = bar(f, "Guardia", z + 20, 67, 185, 9, Style.Guard, left)
	Kit.Sprite(f, "StatVelocidad", 17, { Position = O(x, 63) })
	Kit.Sprite(f, "StatDefensa", 17, { Position = O(z, 63) })
	local warning = title(f, "Alerta", O(left and 250 or 115, 6), O(183, 20), Red)
	warning.ZIndex = 3
	return {
		name = name,
		percent = percent,
		frame = f,
		life = life,
		energy = energy,
		guard = guard,
		portrait = portrait,
		left = left,
		tone = tone,
		warning = warning,
	}
end
local mine, rival = panel(true), panel(false)
local roundBox = rect(top, "Reloj", O(540, 0), O(120, 96), Paper)
local roundText = title(roundBox, "Round", O(6, 4), O(108, 19), Ink)
local clock = title(roundBox, "Tiempo", O(5, 21), O(110, 41), Ink)
local dots = {}
for i = 1, 4 do
	local d = rect(roundBox, "Punto" .. i, O(23 + (i - 1) * 17 + (i > 2 and 12 or 0), 72), O(11, 11), Ink)
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	dots[i] = d
end
local function meter(m, value, max, now)
	if not value or not max or max <= 0 then
		return
	end
	local ratio = math.clamp(value / max, 0, 1)
	if ratio ~= m.value then
		if m.trail then
			if m.value and ratio < m.value then
				m.trail.BackgroundColor3 = Paper
				m.start = now
				m.from = math.max(m.value, m.trail.Size.X.Scale)
			else
				m.start = nil
				m.trail.Size = U(ratio, 1)
			end
		end
		m.front.Size = U(ratio, 1)
		m.value = ratio
	end
	if m.start then
		local u = math.clamp((now - m.start - Style.TrailHold) / Style.TrailFall, 0, 1)
		m.trail.Size = U(ratio + (m.from - ratio) * (1 - u) ^ 2, 1)
		m.trail.BackgroundColor3 = Paper:Lerp(Red, u)
		if u >= 1 then
			m.start = nil
		end
	end
	return ratio
end
local function updatePanel(entry, c, owner, now)
	if not c then
		return
	end
	if c ~= entry.source then
		if entry.view then
			entry.view:Destroy()
		end
		entry.view = Figure.Portrait(entry.portrait, c, not entry.left, true)
		if entry.view then
			entry.source = c
		end
		entry.life.value = nil
	end
	local ratio = meter(entry.life, c:GetAttribute("Vida"), c:GetAttribute("VidaMax"), now)
	if ratio then
		local low = ratio > 0 and ratio <= Style.LowLife
		local color = low and Red:Lerp(
			Color3.fromRGB(163, 12, 40),
			0.5 + 0.5 * math.cos(now * 2 * math.pi / Style.PulseSeconds)
		) or entry.tone
		entry.life.front.BackgroundColor3 = color
		entry.percent.TextColor3 = low and Paper or entry.tone
		entry.percent.Text = math.ceil(ratio * 100 - 1e-6) .. "%"
	end
	meter(entry.energy, owner:GetAttribute("Energia"), owner:GetAttribute("EnergiaMax"), now)
	meter(entry.guard, owner:GetAttribute("Guardia"), owner:GetAttribute("GuardiaMax"), now)
	local lock = owner:GetAttribute("GuardiaBloqueadaHasta") or 0
	entry.warning.Text = c:GetAttribute("Agotado") and "SIN AIRE"
		or lock > now and string.format("ROTA %.1f", lock - now)
		or ""
	entry.name.Size = O(entry.warning.Text == "" and 330 or 143, 22)
	if not entry.left then
		entry.name.Position = O(entry.warning.Text == "" and 129 or 316, 5)
	end
end

local tips = rect(gui, "Atajos", U(0.025, 0.91), O(300, 31), Ink)
title(tips, "Teclas", U(0.04, 0.2), U(0.92, 0.6), Paper).Text = "F   Guardia      ESPACIO + WASD   Esquiva"

-- Letrero grande al centro y aviso corto.
local banner =
	label(gui, UDim2.fromOffset(900, 100), UDim2.fromScale(0.5, 0.32), Vector2.new(0.5, 0.5), "", 76, Theme.Accent)
Kit.TextStroke(banner, UI.Ink, 5)
Kit.AutoScale(banner)
local sub = label(gui, UDim2.fromOffset(700, 36), UDim2.fromScale(0.5, 0.41), Vector2.new(0.5, 0.5), "", 28, Theme.Text)
Kit.AutoScale(sub)
local flash =
	label(gui, UDim2.fromOffset(560, 50), UDim2.fromScale(0.5, 0.58), Vector2.new(0.5, 0.5), "", 40, UI.Orange)
flash.TextTransparency = 1
Kit.TextStroke(flash, UI.Ink, 3)
Kit.AutoScale(flash)

-- Resultado B. La elección se procesa al salir, sin volver a liquidar la pelea.
local sheet = Instance.new("ScreenGui")
sheet.Name, sheet.ResetOnSpawn, sheet.DisplayOrder = "FightResult", false, 41
sheet.ScreenInsets = Enum.ScreenInsets.None
sheet.Parent = player.PlayerGui
local result = rect(sheet, "Resultado", U(0, 0), U(1, 1), Ink)
result.Visible = false
local fog = Instance.new("UIGradient", result)
fog.Color = ColorSequence.new(Color3.new(0.48, 0.5, 0.55), Color3.new(1, 1, 1))
fog.Rotation = 90
local side = rect(result, "Esquina", U(-0.3, -0.4), U(0.7, 1.8), Red)
side.Rotation = 16
local art = rect(result, "Retrato", U(-0.055, 0), U(0.54, 1), Ink)
art.BackgroundTransparency = 1
local L = Enum.TextXAlignment.Left
local method = title(result, "Metodo", U(0.473, 0.218), U(0.47, 0.044), Mint, L)
local shadow = title(result, "Sombra", U(0.449, 0.286), U(0.52, 0.157), Red, L)
local headline = title(result, "Titular", U(0.445, 0.277), U(0.52, 0.157), Paper, L)
headline.Rotation, shadow.Rotation = 2, 2
local who = title(result, "Nombre", U(0.473, 0.465), U(0.465, 0.052), Paper, L)
local numbers = {}
for i, key in { "Golpes", "Esquives", "Monedas" } do
	local x = 0.473 + (i - 1) * 0.131
	title(result, key, U(x, 0.565), U(0.125, 0.035), Paper, L).Text = key
	numbers[key] = title(result, key .. "Valor", U(x, 0.605), U(0.126, 0.067), Mint, L)
end
local selected, photo
local buttons = {}
for i, key in { "Revancha", "Lobby" } do
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.BorderSizePixel = key, "", 0
	b.Position, b.Size = U(0.473 + 0.206 * (i - 1), 0.721), U(0.19, 0.12)
	b.BackgroundColor3, b.Parent = i == 1 and Red or Paper, result
	local caption = title(b, "Texto", U(0.07, 0.28), U(0.86, 0.44), Ink)
	caption.Text = Kit.Upper(key)
	buttons[key] = b
	b.Activated:Connect(function()
		local remote = ReplicatedStorage.Remotes:FindFirstChild("SalidaResultado")
		if not remote or not result.Visible then
			return
		end
		remote:FireServer(key)
		selected = key
		for id, button in buttons do
			button.BackgroundColor3 = id == key and Mint or (id == "Lobby" and Paper or Red)
		end
	end)
end
local hint = title(result, "Salida", U(0.473, 0.87), U(0.47, 0.04), Paper, L)
local function hideResult()
	result.Visible = false
	if photo then
		photo:Destroy()
		photo = nil
	end
	selected = nil
end
local function displayResult(w, flipped, round, left)
	if not result.Visible then
		photo = Figure.Portrait(art, player.Character, false, false)
		buttons.Lobby.BackgroundColor3, buttons.Revancha.BackgroundColor3 = Paper, Red
		result.Visible = true
		Kit.Pop(who, 0.8)
	end
	headline.Text = w == "Jugador" and "VICTORIA" or w == "Rival" and "DERROTA" or "EMPATE"
	shadow.Text = headline.Text
	method.Text = string.format(
		"RING %02d    /    %s  ·  ROUND %d",
		ring:GetAttribute("Numero") or 1,
		ring:GetAttribute("Metodo") == "KO" and "KO" or "DECISIÓN",
		round
	)
	who.Text = player.DisplayName
	local me = flipped and "Rival" or "Jugador"
	local other = flipped and "Jugador" or "Rival"
	for key, l in numbers do
		local v = ring:GetAttribute(key .. me)
		l.Text = v and (key == "Monedas" and "+" or "") .. v or "—"
	end
	local info = string.format(
		"Daño   %d  /  %d",
		ring:GetAttribute("Dano" .. me) or 0,
		ring:GetAttribute("Dano" .. other) or 0
	)
	if selected == "Lobby" then
		info = "Volverás al lobby"
	elseif selected then
		info = ring:GetAttribute("Jugador2") and "Revancha si ambos aceptan" or "Revancha solicitada"
	end
	hint.Text = info .. "    ·    " .. left .. " s"
end

-- Rebote cada vez que cambia el letrero grande.
local lastBanner = ""
local function bannerPop()
	if banner.Text ~= lastBanner then
		lastBanner = banner.Text
		if banner.Text ~= "" then
			Kit.Pop(banner, 1.6)
		end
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
	TweenService
		:Create(flash, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })
		:Play()
end

---------------------------------------------------------------- pelea limpia
-- Durante la pelea se esconden (solo en esta pantalla) los letreros grandes y banderines que se ven desde
-- el ring, para que solo queden el ring, el rival y el HUD. Al terminar vuelven como estaban.
local SignNames = {
	LetreroRing = true,
	ZonaBox = true,
	ZonaFondo = true,
	Entrada = true,
	Descanso = true,
	Letrero = true,
	PataLetrero = true,
	Marcador = true,
	Estandarte = true,
	LuzEstado = true,
}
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
			if item.Parent then
				item.Transparency = transparency
			end
		end
		for _, child in ipairs(hiddenGuis) do
			if child.Parent then
				child.Enabled = true
			end
		end
		hiddenParts, hiddenGuis = {}, {}
	end
end

---------------------------------------------------------------- ciclo
local lastState, fightStart, lastCounter = nil, nil, nil
RunService.RenderStepped:Connect(function()
	ring = myRing() or ring
	local state = ring:GetAttribute("Estado")
	local fighting = (ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId)
		and state ~= "Libre"
	if gui.Enabled ~= fighting then
		-- Durante la pelea se esconde el panel de stats para que no tape las barras.
		local stats = player.PlayerGui:FindFirstChild("StatsHUD")
		if stats then
			stats.Enabled = not fighting
		end
		setSignsHidden(fighting)
		if not fighting then
			for _, entry in { mine, rival } do
				if entry.view then
					entry.view:Destroy()
				end
				entry.source, entry.view = nil, nil
			end
			hideResult()
		end
	end
	gui.Enabled = fighting
	top.Visible = not player:GetAttribute("IntroCamera")
	if not fighting then
		lastState, lastLife = nil, {}
		return
	end
	local now = workspace:GetServerTimeNow()
	local character = player.Character
	local npc, rivalName, flipped = rivalView(ring)
	tips.Visible = state == "Round" and not game:GetService("UserInputService").TouchEnabled
	mine.name.Text = Kit.Upper(player.DisplayName)
	rival.name.Text = Kit.Upper(rivalName)
	updatePanel(mine, character, player, now)
	if character then
		shakePanel(mine, "mine", character:GetAttribute("Vida") or 0)
	end
	if npc then
		updatePanel(rival, npc, Players:GetPlayerFromCharacter(npc) or npc, now)
		shakePanel(rival, "rival", npc:GetAttribute("Vida") or 0)
	end
	local round, rounds = ring:GetAttribute("Round") or 1, ring:GetAttribute("Rounds") or Config.Rounds
	roundText.Text = string.format("R%d / %d", round, rounds)
	for i, d in dots do
		local left = i <= 2
		local points = ring:GetAttribute(left ~= (flipped == true) and "PuntosJugador" or "PuntosRival") or 0
		d.BackgroundColor3 = (i - 1) % 2 < points and (left and Mint or Red) or Ink
	end
	local ends = ring:GetAttribute("Fin")
	local left = ends and math.max(0, math.ceil(ends - now)) or 0
	clock.Text = state == "Round" and string.format("%d:%02d", math.floor(left / 60), left % 60) or "—"
	-- Letrero central según el momento de la pelea
	if state ~= lastState then
		if state == "Round" then
			fightStart = now
		end
		lastState = state
	end
	-- Mientras el ganador festeja (cámara encima de él), solo el letrero de arriba; luego el panel.
	local celebrating = state == "Resultado" and now < (ring:GetAttribute("FestejoHasta") or 0)
	local showResult = state == "Resultado" and not celebrating
	if not showResult and result.Visible then
		hideResult()
	end
	top.Visible = top.Visible and not showResult
	-- En el festejo el letrero va abajo, para no tapar al que gana.
	banner.Position = UDim2.fromScale(0.5, celebrating and 0.86 or 0.32)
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
		if flipped then
			w = w == "Jugador" and "Rival" or w == "Rival" and "Jugador" or w
		end
		banner.Text = celebrating and (w == "Jugador" and "¡GANASTE!" or w == "Rival" and "PERDISTE" or "") or ""
		sub.Text = ""
		if showResult then
			displayResult(w, flipped, round, left)
		end
	end
	bannerPop()
	-- Contraataque (esquive a tiempo + golpe que conecta).
	local counter = character and character:GetAttribute("Contraataque")
	if counter and counter ~= lastCounter then
		lastCounter = counter
		if now - counter < 1 then
			showFlash("¡CONTRAATAQUE!")
		end
	end
end)
