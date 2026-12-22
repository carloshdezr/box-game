-- Pantalla de resultado (2026-12-18), con el mismo estilo de la pantalla VS (docs/referencias/objetivo-vs.png):
-- fondo partido azul/rojo, letras grandes inclinadas, barritas amarillas // y el ganador festejando.
-- Muestra resultado y forma, daño, golpes, esquives y bloqueos, los stats ganados uno por uno con su barra,
-- monedas y XP del pase, y los botones REVANCHA y SALIR. Todo lo decide el servidor (FightService → ResultadoPelea).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Audio = require(ReplicatedStorage:WaitForChild("PresentationAudio"))
local Figure = require(ReplicatedStorage:WaitForChild("CosmeticFigure"))
local Cosmetics = require(ReplicatedStorage.Config:WaitForChild("Cosmetics"))
local FightConfig = require(ReplicatedStorage.Config:WaitForChild("Fight"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Avatar = require(ReplicatedStorage:WaitForChild("AvatarRetrato"))
local StatsConfig = require(ReplicatedStorage.Config:WaitForChild("Stats"))
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer

local C, U, O = Color3.fromRGB, UDim2.fromScale, UDim2.fromOffset
local GOLD, WHITE, INK = C(255, 213, 34), C(254, 253, 255), C(13, 16, 29)
local BLUE, RED = C(32, 96, 255), C(251, 41, 68)
local W, H = 1180, 660 -- lienzo de diseño; se escala para caber en PC y celular
local STAT_COLOR = { Fuerza = C(242, 74, 66), Velocidad = C(255, 196, 46), Stamina = C(64, 200, 96), Defensa = C(64, 140, 255) }
local STAT_NAME = { Fuerza = "FUERZA", Velocidad = "VELOCIDAD", Stamina = "STAMINA", Defensa = "DEFENSA" }
local STAT_ORDER = { "Fuerza", "Velocidad", "Stamina", "Defensa" } -- los 4 siempre visibles (+0 en gris)
local GRAY = C(128, 136, 152)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "ResultadoPelea", false, 45, false
-- 2026-12-19: el contenido va en la zona segura del dispositivo (en celular el encabezado quedaba bajo la muesca);
-- el fondo se estira más allá para seguir cubriendo toda la pantalla.
gui.IgnoreGuiInset, gui.ScreenInsets = true, Enum.ScreenInsets.DeviceSafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global -- la piel de los botones (UIKit) va debajo de su texto
gui.Parent = player:WaitForChild("PlayerGui")
local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Enabled = "FondoResultado", 14, false

local function box(parent, x, y, w, h, color, alpha, z)
	local f = Instance.new("Frame")
	f.Position, f.Size, f.BackgroundColor3, f.BackgroundTransparency = O(x, y), O(w, h), color, alpha or 0
	f.BorderSizePixel, f.ZIndex, f.Parent = 0, z or 2, parent
	return f
end
local function italic(weight)
	return Font.new(Font.fromEnum(Enum.Font.GothamBlack).Family, weight or Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
end
local function text(parent, value, x, y, w, h, color, align, z)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Text, l.Position, l.Size, l.TextScaled = 1, value, O(x, y), O(w, h), true
	l.FontFace, l.TextColor3, l.ZIndex = italic(), color or WHITE, z or 5
	l.TextXAlignment = align or Enum.TextXAlignment.Center
	l.Parent = parent
	Kit.TextStroke(l, INK, 2)
	return l
end
-- 2026-12-20: sin barritas // (Carlos); los textos ocupan su lugar.
local function edge(f)
	Kit.Leather(f,.09)
end

---------------------------------------------------------------- fondo partido
local back = box(gui, -300, -300, 0, 0, INK, 0.2, 1)
back.Size = UDim2.new(1, 600, 1, 600)
local halves = {}
for i = 1, 2 do
	local left = i == 1
	local tint = box(back, 0, 0, 0, 0, left and BLUE or RED, 0, 1)
	tint.Position, tint.Size = U(left and 0 or 0.5, 0), U(0.5, 1)
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = left and 0 or 180, NumberSequence.new(0.3, 1), tint
	halves[i] = tint
end
local split = box(back, 0, 0, 0, 0, INK, 0.05, 1)
split.Position, split.Size, split.Rotation = U(0.46, -0.3), U(0.08, 1.6), 20

local canvas = box(gui, 0, 0, W, H, INK, 1, 2)
canvas.AnchorPoint, canvas.Position = Vector2.new(0.5, 0.5), U(0.5, 0.5)
local zoom = Instance.new("UIScale")
zoom.Parent = canvas
local function fit()
	local size = gui.AbsoluteSize
	zoom.Scale = math.min(size.X / (W + 40), size.Y / (H + 20))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

-- Encabezado «// RING 1 / SPARRING».
local header = box(canvas, W / 2 - 230, 8, 460, 50, INK, 0.12, 3)
edge(header)
local headerText = text(header, "", 20, 8, 420, 34)
box(canvas, 60, 32, 300, 2, WHITE, 0.4, 3)
box(canvas, W - 360, 32, 300, 2, WHITE, 0.4, 3)

-- Lado del ganador: figura festejando y tarjeta con el nombre.
local winnerSide = box(canvas, 0, 66, 520, 590, INK, 1, 3)
local figureHolder = box(winnerSide, 0, 0, 520, 470, INK, 1, 3)
local nameCard = box(winnerSide, 40, 470, 440, 110, INK, 0.04, 4)
edge(nameCard)
local nameBar = box(nameCard, 6, 0, 428, 7, GOLD, 0, 5)
local winnerName = text(nameCard, "", 22, 18, 396, 44, WHITE, Enum.TextXAlignment.Left, 6)
local winnerTag = text(nameCard, "GANADOR", 22, 70, 396, 28, GOLD, Enum.TextXAlignment.Left, 6)

-- Lado del resultado.
local panel = box(canvas, 540, 66, 620, 590, INK, 1, 3)
local title = text(panel, "", 0, 0, 620, 108, GOLD, Enum.TextXAlignment.Left, 6)
local method = box(panel, 4, 110, 260, 40, INK, 0.1, 5)
edge(method)
local methodText = text(method, "", 14, 6, 232, 28, WHITE, Enum.TextXAlignment.Left, 6)

-- Números de la pelea.
local chips = {}
for i, key in ipairs({ "DAÑO HECHO", "DAÑO RECIBIDO", "GOLPES", "ESQUIVES", "BLOQUEOS" }) do
	local chip = box(panel, (i - 1) * 124, 164, 116, 82, INK, 0.12, 5)
	edge(chip)
	local value = text(chip, "0", 6, 6, 104, 44, WHITE, nil, 6)
	local label = text(chip, key, 4, 52, 108, 22, C(200, 210, 230), nil, 6)
	label.FontFace = Font.new(Font.fromEnum(Enum.Font.GothamBold).Family, Enum.FontWeight.Bold)
	chips[i] = value
end

-- Tu rango (2026-12-21, «solo pelea»): ya no hay stats ganados. Rango, victorias, racha y mejor racha.
local ROW_ICON = { "Corona", "Medalla1", "Estrella", "Medalla2" }
local ROW_COLOR = { GOLD, C(255, 196, 46), C(242, 74, 66), C(64, 140, 255) }
local statsTitle = text(panel, "TU RANGO", 4, 258, 300, 30, GOLD, Enum.TextXAlignment.Left, 6)
local rows = {}
for i = 1, 4 do
	local row = box(panel, 0, 294 + (i - 1) * 50, 612, 44, INK, 0.18, 5)
	edge(row, C(120, 132, 160))
	-- Cada renglón nace con el ícono de su stat, el mismo del panel del lobby (StatsHUD): guante, rayo, cuerda y
	-- escudo. Antes todos nacían como Fuerza y el ícono de reserva (guante) se quedaba encima al cambiarlo.
	local icon = Kit.Sprite(row, ROW_ICON[i], 40, { Position = O(6, 2), ZIndex = 7 })
	local gain = text(row, "", 52, 6, 190, 32, WHITE, Enum.TextXAlignment.Left, 7)
	local barBack = box(row, 250, 10, 250, 24, INK, 1, 6)
	local barFill = Instance.new("Frame")
	local bar = Kit.Bar(barBack, barFill, STAT_COLOR.Fuerza, { Segments = 8 })
	local value = text(row, "", 508, 8, 98, 28, C(220, 228, 240), Enum.TextXAlignment.Right, 7)
	value.FontFace = Font.new(Font.fromEnum(Enum.Font.GothamBold).Family, Enum.FontWeight.Bold)
	rows[i] = { row = row, icon = icon, gain = gain, bar = bar, value = value, barBack = barBack }
end
local note = text(panel, "", 4, 494, 612, 22, C(220, 228, 240), Enum.TextXAlignment.Left, 6)
note.FontFace = Font.new(Font.fromEnum(Enum.Font.GothamBold).Family, Enum.FontWeight.Bold)

-- Monedas y XP del pase.
local function reward(x, icon, label)
	local chip = box(panel, x, 522, 196, 58, INK, 0.1, 5)
	edge(chip, GOLD)
	if icon then Kit.Sprite(chip, icon, 42, { Position = O(8, 8), ZIndex = 7 }) end
	local value = text(chip, "+0", 56, 6, 132, 30, GOLD, Enum.TextXAlignment.Left, 7)
	local sub = text(chip, label, 56, 34, 132, 18, C(220, 228, 240), Enum.TextXAlignment.Left, 7)
	sub.FontFace = Font.new(Font.fromEnum(Enum.Font.GothamBold).Family, Enum.FontWeight.Bold)
	return value
end
local coinsText = reward(0, "Moneda", "MONEDAS")
local xpText = reward(206, "Corona", "XP DEL PASE")

-- Botones.
local function button(x, label, tone)
	local b = Instance.new("TextButton")
	b.Text, b.Position, b.Size, b.TextSize, b.ZIndex = label, O(x, 522), O(196, 58), 24, 8
	b.Parent = panel
	Kit.Button(b, tone)
	return b
end
local rematch = button(412, "REVANCHA", "Verde")
local leave = button(412, "SALIR", "Rojo")
rematch.Size, leave.Size = O(98, 58), O(98, 58)
rematch.Position, leave.Position = O(412, 522), O(514, 522)
rematch.TextSize, leave.TextSize = 17, 20

---------------------------------------------------------------- animación
local token
local stopFigure
-- Mientras la pantalla está abierta se esconde todo lo demás: HUD de pelea, botones, joystick y SONIDOS.
local hidden, touchBefore, hideLoop = {}, nil, nil
local function coverOthers(on)
	if on and not hideLoop then
		touchBefore = GuiService.TouchControlsEnabled
		GuiService.TouchControlsEnabled = false
		hideLoop = RunService.RenderStepped:Connect(function()
			for _, other in ipairs(player.PlayerGui:GetChildren()) do
				-- FightHUD se esconde solo al ver esta pantalla abierta.
				if other:IsA("ScreenGui") and other ~= gui and other.Enabled and other.Name ~= "FightHUD" then
					hidden[other] = true
					other.Enabled = false
				end
			end
		end)
	elseif not on and hideLoop then
		hideLoop:Disconnect()
		hideLoop = nil
		for other in pairs(hidden) do
			if other.Parent then other.Enabled = true end
		end
		hidden = {}
		GuiService.TouchControlsEnabled = touchBefore ~= false
	end
end

local function close()
	token = nil
	gui.Enabled = false
	coverOthers(false)
	blur.Enabled = false
	if stopFigure then stopFigure() stopFigure = nil end
	for _, child in ipairs(figureHolder:GetChildren()) do child:Destroy() end
end
leave.Activated:Connect(close)
-- Solo en Studio: la revisión automática de interfaz (tools/revisar_ui.sh) cierra la pantalla como el botón SALIR.
if RunService:IsStudio() then
	local test = Instance.new("BindableEvent")
	test.Name, test.Parent = "CerrarPrueba", gui
	test.Event:Connect(function() if gui.Enabled then close() end end)
end
rematch.Activated:Connect(function()
	if rematch:GetAttribute("Apagado") then return end
	Remotes:WaitForChild("Revancha"):FireServer()
	rematch.Text = "ESPERA…"
	Kit.Disable(rematch, true)
	-- Contra Beto la revancha empieza sola; en PvP espera al otro (el aviso llega por la pantalla de entrenamiento).
	task.delay(1.2, function() if rematch.Text == "ESPERA…" and gui.Enabled then close() end end)
end)

local function slideIn(object, from, to, delay)
	object.Position = from
	TweenService:Create(object, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, delay or 0), { Position = to }):Play()
end
local function count(label, to, prefix, seconds)
	local start = os.clock()
	while os.clock() - start < seconds do
		label.Text = (prefix or "") .. tostring(math.floor(to * (os.clock() - start) / seconds + 0.5))
		RunService.RenderStepped:Wait()
	end
	label.Text = (prefix or "") .. tostring(to)
end

local function show(data)
	local mine = {}
	token = mine
	local won = data.Resultado == "Victoria"
	local tie = data.Resultado == "Empate"
	-- Lado del ganador: a la izquierda (azul) si ganaste; a la derecha (rojo) si ganó el rival.
	local winnerLeft = won or tie
	winnerSide.Position = O(winnerLeft and 0 or W - 520, 66)
	panel.Position = O(winnerLeft and 560 or 20, 66)
	halves[1].BackgroundColor3 = BLUE
	halves[2].BackgroundColor3 = RED
	nameBar.BackgroundColor3 = winnerLeft and BLUE:Lerp(WHITE, 0.25) or RED:Lerp(WHITE, 0.25)
	headerText.Text = string.format("RING %s  ·  %s", data.VIP and "VIP" or tostring(data.Ring or 1), data.Modo == "PvP" and "PVP" or "SPARRING")
	title.Text = won and "¡GANASTE!" or tie and "EMPATE" or "PERDISTE"
	title.TextColor3 = won and GOLD or tie and WHITE or C(255, 96, 104)
	local how = data.Metodo == "KO" and "KO" or data.Metodo == "Abandono" and "ABANDONO" or "PUNTOS"
	methodText.Text = "POR " .. how
	winnerName.Text = Kit.Upper(tie and player.DisplayName or data.Ganador or "")
	winnerTag.Text = tie and "EMPATE" or (won and "GANADOR · TÚ" or "GANADOR")
	for _, v in ipairs(chips) do v.Text = "0" end
	coinsText.Text, xpText.Text = "+0", "+0"
	-- Aviso del límite diario (servidor: FightRewards).
	local today = data.Hoy
	local daily = ""
	if type(today) == "table" and today.Tope then
		daily = string.format("HOY %s: %d / %d PUNTOS", today.Modo == "PvP" and "EN PVP" or "CONTRA BETO", today.Usado or 0, today.Tope)
	end
	local parts = {}
	if data.Nota and data.Nota ~= "" then table.insert(parts, data.Nota) end
	if daily ~= "" then table.insert(parts, daily) end
	note.Text = table.concat(parts, "   ·   ")
	note.TextColor3 = (type(today) == "table" and (today.Usado or 0) >= (today.Tope or math.huge)) and C(255, 170, 70) or C(220, 228, 240)
	statsTitle.Text = "TU RANGO"
	-- 4 renglones: rango (barra hacia el siguiente), victorias PvP, racha actual (barra hacia el próximo bono) y mejor racha.
	local rank = player:GetAttribute("Rango") or StatsConfig.InitialRank
	local points = player:GetAttribute("PuntosRango") or 0
	local nextRank, need = StatsConfig.NextRank(rank)
	local base = StatsConfig.RankPoints[rank] or 0
	local streak = player:GetAttribute("RachaVictorias") or 0
	local nextBonus
	for _, at in ipairs({ 3, 5, 10 }) do if streak < at then nextBonus = at break end end
	local lines = {
		{ string.upper(rank), nextRank and (points - base) / math.max(need - base, 1) or 1,
			nextRank and string.format("%d / %d PTS", points, need) or string.format("%d PTS", points) },
		{ "VICTORIAS PVP", nil, tostring(player:GetAttribute("Victorias") or 0) },
		{ "RACHA", nextBonus and streak / nextBonus or 1, nextBonus and string.format("%d · BONO A %d", streak, nextBonus) or tostring(streak) },
		{ "MEJOR RACHA", nil, tostring(player:GetAttribute("MejorRacha") or 0) },
	}
	for i, line in ipairs(lines) do
		local r = rows[i]
		r.row.Visible = true
		r.icon.ImageTransparency = 0
		r.gain.Text = line[1]
		r.gain.TextColor3 = ROW_COLOR[i]
		r.bar.value = -1
		r.barBack.Visible = line[2] ~= nil
		Kit.SetBarColor(r.bar, ROW_COLOR[i])
		Kit.SetBar(r.bar, line[2] or 0)
		r.value.Text = line[3]
	end
	if data.SubioRango then statsTitle.Text = "¡SUBISTE A " .. string.upper(data.SubioRango) .. "!" end
	rematch.Text = "REVANCHA"
	Kit.Disable(rematch, not data.Revancha)
	-- Figura del ganador en su festejo (copia del personaje; el NPC si ganó Beto).
	for _, child in ipairs(figureHolder:GetChildren()) do child:Destroy() end
	local model = data.GanadorModelo
	if tie then model = player.Character end
	-- 2026-12-19: si ganó un jugador, festeja con su avatar real de Roblox (si no carga, con su boxeador).
	local winnerId = tie and player.UserId or data.GanadorId
	local avatar = winnerId and Avatar.Ready(winnerId)
	if model and model.Parent then
		local emote = Cosmetics.EmoteOf(model:GetAttribute("Festejo") or (model == player.Character and player:GetAttribute("FestejoEquipado")) or nil)
		-- Festejos acrobáticos (giros, mortal, breakdance: los que piden cámara lejana) se ven mal en un recuadro
		-- chico: el retrato usa Puño arriba. Siempre se encuadra la animación entera en bucle, centrada.
		if emote.CameraDistance then emote = Cosmetics.EmoteById.puno_arriba or emote end
		local ok, view, stop = pcall(Figure.Create, figureHolder, "Festejo", emote, U(1, 1),
			{ Animated = true, Character = avatar or model, Distance = 1.02, FitLoop = true })
		if ok and view then
			view.ZIndex = 4
			stopFigure = stop
		end
	end
	fit()
	blur.Parent = workspace.CurrentCamera
	blur.Enabled = true
	gui.Enabled = true
	coverOthers(true)
	-- Entrada: fondo, los dos lados deslizándose, el título que rebota.
	back.BackgroundTransparency = 1
	TweenService:Create(back, TweenInfo.new(0.25), { BackgroundTransparency = 0.2 }):Play()
	slideIn(winnerSide, O(winnerLeft and -560 or W + 40, 66), winnerSide.Position)
	slideIn(panel, O(winnerLeft and W + 40 or -640, 66), panel.Position, 0.08)
	slideIn(header, O(W / 2 - 230, -70), O(W / 2 - 230, 8), 0.12)
	Audio.Play("Intro")
	if won then Audio.Play("Ovacion") end
	task.wait(0.35)
	if token ~= mine then return end
	Kit.Pop(title, 2)
	Kit.Pop(method, 0.4)
	-- Números de la pelea.
	local values = { data.DanoHecho or 0, data.DanoRecibido or 0, data.Golpes or 0, data.Esquives or 0, data.Bloqueos or 0 }
	for i, v in ipairs(values) do
		task.spawn(count, chips[i], v, "", 0.5)
		task.wait(0.07)
	end
	task.wait(0.4)
	-- Renglones del rango uno por uno.
	for _, r in ipairs(rows) do
		if token ~= mine then break end
		Kit.Pop(r.row, 0.5)
		task.wait(0.12)
	end
	if token ~= mine then return end
	-- Monedas y XP.
	task.spawn(count, coinsText, math.floor(data.Monedas or 0), "+", 0.6)
	count(xpText, math.floor(data.XP or 0), "+", 0.6)
	-- Se cierra sola si no pulsas nada.
	task.delay(FightConfig.ResultScreenSeconds or 25, function() if token == mine then close() end end)
end

-- Espera a que termine el festejo en el ring (la cámara lo enfoca) y luego abre la pantalla.
Remotes:WaitForChild("ResultadoPelea").OnClientEvent:Connect(function(data)
	if data.RevanchaPedida then
		-- El rival quiere la revancha: el botón se vuelve «ACEPTAR».
		if gui.Enabled then
			rematch.Text = "¡ACEPTAR!"
			Kit.Disable(rematch, false)
			Kit.Pop(rematch, 0.6)
			note.Text = data.RevanchaPedida .. " quiere la revancha"
		end
		return
	end
	local model = data.GanadorModelo
	if data.GanadorId then Avatar.Preload(data.GanadorId) end
	local deadline = os.clock() + 6
	task.wait(0.3)
	while os.clock() < deadline and model and model.Parent
		and workspace:GetServerTimeNow() < (model:GetAttribute("FestejoHasta") or 0) do
		task.wait(0.1)
	end
	show(data)
end)
