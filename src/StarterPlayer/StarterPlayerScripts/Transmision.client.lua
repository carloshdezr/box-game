-- Cámara de transmisión de los espectadores (2027-01-01, pedido de Carlos: «como pelea de box en la tele»).
-- Sentado en una banca de espectadores (asiento con RingEspectador), tu personaje se queda sentado (los demás lo ven
-- ahí) y TU cámara se separa: pasa a ser la cámara de la tele de ese ring. Solo en tu pantalla; no toca la pelea.
--   · Auto (director de TV): toma abierta desde arriba, lateral a la altura de los peleadores, por encima del hombro
--     de cada peleador y una que gira lento; cambia sola cada pocos segundos con paso suave.
--   · Golpe fuerte (pesado, uppercut o contragolpe): corte a un acercamiento de 1 s.
--   · KO: cámara lenta ~2 s acercándose al que cae; luego el ganador festejando.
--   · Entre rounds: toma abierta con el letrero del round. Porra de alguien: corte corto para ver el efecto.
--   · Sin pelea: vuelta lenta alrededor del ring vacío con «Esperando la próxima pelea».
-- Las tomas bajas no salen del ring (no cruzan cuerdas ni postes) y todas se acercan si una pared se cruza.
-- Arriba: marcador de tele (nombres, vida, round y tiempo). Botones CÁMARA (Auto/Abierta/Lateral/Rojo/Azul) y
-- LEVANTARSE. Los menús del juego se esconden mientras miras; el panel de porras (o APOYAR) se queda.
-- Quien pelea nunca ve esto. Medidas y tiempos: Config/Espectadores → TV.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Config = ReplicatedStorage:WaitForChild("Config")
local E = require(Config:WaitForChild("Espectadores"))
local FightConfig = require(Config:WaitForChild("Fight"))
local TV = E.TV
local player = Players.LocalPlayer
if not TV or not TV.Enabled then return end
local Tone = Kit.Tone
local White = Color3.new(1, 1, 1)
local UP = Vector3.yAxis

---------------------------------------------------------------- ring y peleadores
local ringCache = {}
local function ringModel(index)
	local cached = ringCache[index]
	if cached and cached.Parent then return cached end
	for _, model in ipairs(CollectionService:GetTagged("Ring")) do
		if model:GetAttribute("Numero") == index and not model:GetAttribute("VIP") then ringCache[index] = model return model end
	end
	return nil
end
-- Centro, media orilla y altura de la lona, a partir de los 4 postes del ring (FightService los pone en las esquinas).
local geoCache = setmetatable({}, { __mode = "k" })
local function geometry(model, seat)
	local cached = geoCache[model]
	if cached then return cached end
	local sum, posts = Vector3.zero, {}
	for _, d in ipairs(model:GetChildren()) do
		if d.Name == "Poste" and d:IsA("BasePart") then table.insert(posts, d.Position) sum += d.Position end
	end
	local g
	if #posts >= 4 then
		local center = sum / #posts
		local half = 0
		for _, p in ipairs(posts) do half = math.max(half, math.abs(p.X - center.X), math.abs(p.Z - center.Z)) end
		g = { center = Vector3.new(center.X, center.Y - 2.5, center.Z), half = half, top = center.Y - 2.5 }
	else
		local c = seat and seat:GetAttribute("RingCentro")
		if typeof(c) ~= "Vector3" then return nil end
		g = { center = c - Vector3.new(0, 2.5, 0), half = 12, top = c.Y - 2.5 }
	end
	-- Letrero del ring (arriba de una orilla): las tomas altas no se ponen de ese lado (lo tendrían enfrente).
	local sign = model:FindFirstChild("LetreroRing")
	g.signDir = sign and (Vector3.new(sign.Position.X - g.center.X, 0, sign.Position.Z - g.center.Z)).Unit or nil
	geoCache[model] = g
	return g
end
local function rootOf(character)
	return character and character.Parent and character:FindFirstChild("HumanoidRootPart")
end
-- Pelea del ring: peleador azul y rojo (los mismos lados que el panel de apoyo) con sus nombres.
local function fightOf(model)
	if not model or not model:GetAttribute("NombreJugador") or model:GetAttribute("Estado") == "Libre" then return nil end
	local first = Players:GetPlayerByUserId(model:GetAttribute("Jugador") or 0)
	local second = model:GetAttribute("Jugador2")
	local f = { State = model:GetAttribute("Estado") }
	if second then
		-- Entre jugadores: quien empezó es el rojo.
		local other = Players:GetPlayerByUserId(second)
		f.Azul, f.Rojo = other and other.Character, first and first.Character
		f.AzulName, f.RojoName = model:GetAttribute("Rival") or "Azul", model:GetAttribute("NombreJugador")
	else
		local fighters = model:FindFirstChild("Peleadores")
		f.Azul, f.Rojo = first and first.Character, fighters and fighters:FindFirstChild("Rival")
		f.AzulName, f.RojoName = model:GetAttribute("NombreJugador"), model:GetAttribute("Rival") or "Rival"
		-- Solo Studio (ensayo con un jugador): un boxeador de prueba hace de azul.
		if RunService:IsStudio() and fighters and fighters:FindFirstChild("AzulPrueba") then f.Azul = fighters.AzulPrueba end
	end
	return f
end
local function winnerOf(model, f)
	local name = model:GetAttribute("RemateGanador")
	for _, side in ipairs({ "Azul", "Rojo" }) do
		if name and f[side] and f[side].Name == name and not f[side]:GetAttribute("KO") then return f[side] end
	end
	local result = model:GetAttribute("Ganador") -- «Jugador» (quien empezó) o «Rival»
	if result == "Jugador" then return model:GetAttribute("Jugador2") and f.Rojo or f.Azul end
	if result == "Rival" then return model:GetAttribute("Jugador2") and f.Azul or f.Rojo end
	return nil
end

---------------------------------------------------------------- pantalla de tele
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset, gui.Enabled = "TransmisionTV", false, 7, true, false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- Franjas de cine (solo en el KO).
local bars = {}
for i, anchor in ipairs({ 0, 1 }) do
	local b = Instance.new("Frame")
	b.Name, b.AnchorPoint, b.Position = i == 1 and "FranjaArriba" or "FranjaAbajo", Vector2.new(0, anchor), UDim2.fromScale(0, anchor)
	b.Size, b.BackgroundColor3, b.BorderSizePixel, b.BackgroundTransparency, b.ZIndex = UDim2.new(1, 0, 0, 0), Color3.new(0, 0, 0), 0, 0, 1
	b.Parent = gui
	bars[i] = b
end
local function letterbox(on)
	local h = on and math.floor(gui.AbsoluteSize.Y * 0.09) or 0
	for _, b in ipairs(bars) do TweenService:Create(b, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 0, h) }):Play() end
end

-- Marcador de tele (maqueta 820 × 120): azul a la izquierda, reloj al centro, rojo a la derecha y «EN VIVO».
local SW = 820
local board = Instance.new("Frame")
board.Name, board.AnchorPoint, board.BackgroundTransparency, board.Size = "Marcador", Vector2.new(0.5, 0), 1, UDim2.fromOffset(SW, 122)
board.Parent = gui
-- En celular va debajo de la barra de Roblox (sus botones quedan arriba a la izquierda).
local function placeBoard(phone, unit)
	local topbar = phone and GuiService.TopbarInset.Height or 0
	board.Position = UDim2.new(0.5, 0, 0, topbar + (phone and 2 or 10) * unit)
end
Kit.Adapt(board, placeBoard, 0.6)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function() placeBoard(Kit.IsPhone(), Kit.Unit()) end)
local function sidePanel(left)
	local frame = Instance.new("Frame")
	frame.Name, frame.Size, frame.Position, frame.Parent = left and "Azul" or "Rojo", UDim2.fromOffset(330, 78), UDim2.fromOffset(left and 0 or 490, 10), board
	Kit.Skin(frame, left and "VidrioAzul" or "VidrioRojo", { Cut = 16, Glow = 0.55 })
	local name = Kit.Text(frame, "", 21, nil, { Name = "Nombre", Position = UDim2.fromOffset(18, 8), Size = UDim2.fromOffset(294, 26),
		TextXAlignment = left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right, TextScaled = true, ZIndex = 3 })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = 21, 10, name
	-- 2027-01-02: barra lisa (la del kit, con rayas, se veía como «X» repetidas en chico): fondo oscuro, relleno del
	-- color del lado con un brillo suave arriba y una estela clara que baja despacio al recibir daño.
	local color = left and Tone.Azul or Tone.Rojo
	local back = Instance.new("Frame")
	back.Name, back.Position, back.Size, back.ZIndex, back.Parent = "Vida", UDim2.fromOffset(18, 42), UDim2.fromOffset(294, 22), 3, frame
	back.BackgroundColor3, back.BorderSizePixel, back.ClipsDescendants = Color3.fromRGB(10, 13, 22), 0, true
	Kit.Corner(back, UDim.new(0, 6))
	Kit.Stroke(back, Color3.fromRGB(200, 170, 100), 1, 0.35)
	local function lane(name, tint, z)
		local f = Instance.new("Frame")
		f.Name, f.BorderSizePixel, f.BackgroundColor3, f.ZIndex = name, 0, tint, z
		f.AnchorPoint, f.Position, f.Size = Vector2.new(left and 1 or 0, 0), UDim2.fromScale(left and 1 or 0, 0), UDim2.fromScale(1, 1)
		f.Parent = back
		Kit.Corner(f, UDim.new(0, 6))
		return f
	end
	local trail = lane("Estela", color:Lerp(White, 0.55), 4)
	trail.BackgroundTransparency = 0.35
	local fill = lane("Relleno", color, 5)
	Kit.Gradient(fill, color:Lerp(White, 0.32), color:Lerp(Color3.new(0, 0, 0), 0.25), 90)
	local shine = Instance.new("Frame")
	shine.Name, shine.BorderSizePixel, shine.BackgroundColor3, shine.BackgroundTransparency = "Brillo", 0, White, 0.78
	shine.Position, shine.Size, shine.ZIndex, shine.Parent = UDim2.new(0, 3, 0, 2), UDim2.new(1, -6, 0.32, 0), 6, fill
	Kit.Corner(shine, UDim.new(0, 4))
	return { frame = frame, name = name, bar = { fill = fill, trail = trail, value = -1 } }
end
local blue, red = sidePanel(true), sidePanel(false)
local clockBox = Instance.new("Frame")
clockBox.Name, clockBox.Size, clockBox.Position, clockBox.Parent = "Reloj", UDim2.fromOffset(150, 98), UDim2.fromOffset(335, 0), board
Kit.Leather(clockBox, 0.24)
local roundText = Kit.Text(clockBox, "ROUND 1/3", 16, Tone.Oro, { Name = "Round", Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 20), ZIndex = 4 })
local clockText = Kit.Text(clockBox, "1:00", 38, nil, { Name = "Tiempo", Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 44), ZIndex = 4 })
local live = Instance.new("Frame")
live.Name, live.Size, live.Position, live.Parent = "EnVivo", UDim2.fromOffset(190, 26), UDim2.fromOffset(SW / 2 - 95, 96), board
Kit.Skin(live, "VidrioRojo", { Cut = 8, Glow = 0.3 })
local liveDot = Instance.new("Frame")
liveDot.Name, liveDot.Size, liveDot.Position, liveDot.AnchorPoint, liveDot.ZIndex = "Punto", UDim2.fromOffset(10, 10), UDim2.fromOffset(16, 13), Vector2.new(0, 0.5), 4
liveDot.BackgroundColor3, liveDot.BorderSizePixel, liveDot.Parent = Color3.fromRGB(255, 70, 70), 0, live
Kit.Corner(liveDot, UDim.new(1, 0))
local liveText = Kit.Text(live, TV.Texts.Live, 14, White, { Name = "Texto", Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), ZIndex = 4,
	TextXAlignment = Enum.TextXAlignment.Left })
-- Sin pelea: una placa sola en vez del marcador.
local waitPlate = Instance.new("Frame")
waitPlate.Name, waitPlate.Size, waitPlate.Position, waitPlate.Visible, waitPlate.Parent = "Esperando", UDim2.fromOffset(520, 64), UDim2.fromOffset(150, 10), false, board
Kit.Skin(waitPlate, "VidrioOro", { Cut = 14, Glow = 0.5 })
local waitTitle = Kit.Text(waitPlate, "RING 1 · EN VIVO", 15, Tone.Oro, { Name = "Titulo", Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 18), ZIndex = 3 })
Kit.Text(waitPlate, TV.Texts.Waiting, 24, White, { Name = "Texto", Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 28), ZIndex = 3 })

-- Letreros grandes al centro: «ROUND 2» entre rounds y «K.O.» en la cámara lenta.
local banner = Instance.new("Frame")
banner.Name, banner.AnchorPoint, banner.Position, banner.Size, banner.Visible = "Letrero", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42), UDim2.fromOffset(420, 120), false
banner.Parent = gui
Kit.Skin(banner, "VidrioOro", { Cut = 18, Glow = 0.7 })
Kit.FitScale(banner, 420, 120, 1, 60, 200)
local bannerTitle = Kit.Text(banner, "ROUND 2", 56, Tone.Oro, { Name = "Titulo", Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 64), ZIndex = 3 })
local bannerSub = Kit.Text(banner, "", 18, White, { Name = "Sub", Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 26), ZIndex = 3 })
-- «K.O.» grande arriba (en la cámara lenta se esconde el marcador): no tapa a los peleadores, que van al centro.
-- «K.O.» grande y arriba del todo (sobre la franja negra de cine), para no tapar a nadie. Roblox no deja letra de
-- más de 100, así que se agranda con una escala según el alto de la pantalla (≈ 21 % del alto).
local koText = Kit.Text(gui, "K.O.", 100, Tone.Oro, { Name = "KO", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.015, 0),
	Size = UDim2.fromOffset(420, 110), Visible = false, ZIndex = 5 })
Kit.TextStroke(koText, Color3.fromRGB(60, 24, 6), 5)
local koRest = 1
do
	local scale = Instance.new("UIScale")
	scale.Name, scale.Parent = "EscalaKO", koText
	local function fit()
		local v = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		koRest = math.clamp(math.min(v.Y * 0.0021, (v.X - 40) / 420), 0.6, 3)
		scale.Scale = koRest
	end
	fit()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end
-- Destello blanco rápido en el momento del golpe.
local flash = Instance.new("Frame")
flash.Name, flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency, flash.BorderSizePixel, flash.ZIndex = "Destello", UDim2.fromScale(1, 1), White, 1, 0, 8
flash.Parent = gui
local bannerVersion = 0
local function showBanner(title, sub, seconds)
	bannerVersion += 1
	local version = bannerVersion
	bannerTitle.Text, bannerSub.Text, banner.Visible = title, sub or "", true
	Kit.Pop(banner, 0.7)
	task.delay(seconds or 2.4, function() if version == bannerVersion then banner.Visible = false end end)
end

-- Controles: CÁMARA (abre la lista de tomas) y LEVANTARSE, arriba a la derecha (los menús del juego están escondidos).
local controls = Instance.new("Frame")
controls.Name, controls.AnchorPoint, controls.BackgroundTransparency, controls.Size = "ControlesTV", Vector2.new(1, 0), 1, UDim2.fromOffset(200, 100)
controls.Parent = gui
Kit.Adapt(controls, function(phone, unit) controls.Position = UDim2.new(1, -(phone and 10 or 18) * unit, 0, (phone and 8 or 18) * unit) end, 0.78)
local function button(parent, name, tone, x, y, w, h, word, size)
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Position, b.Size, b.ZIndex = name, "", UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 3
	b.Parent = parent
	Kit.Button(b, tone, { Cut = math.floor(h * 0.24), Glow = 0.3 })
	local label = Kit.Text(b, word, size or 16, White, { Name = "Texto", Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), ZIndex = 5, TextScaled = true })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.MinTextSize, limit.Parent = size or 16, 8, label
	return b, label
end
local cameraButton, cameraLabel = button(controls, "Camara", "Morado", 0, 0, 200, 44, TV.Texts.Camera .. " · AUTO", 16)
local standButton = button(controls, "Levantarse", "Rojo", 50, 54, 150, 40, TV.Texts.Stand, 15)
local menu = Instance.new("Frame")
menu.Name, menu.AnchorPoint, menu.BackgroundTransparency, menu.Visible = "Tomas", Vector2.new(1, 0), 1, false
menu.Position, menu.Size, menu.Parent = UDim2.fromOffset(200, 102), UDim2.fromOffset(190, #TV.Modes * 42), controls -- debajo, sin tapar el marcador
local modeButtons = {}
local mode = "Auto"
local menuUntil = 0
for i, key in ipairs(TV.Modes) do
	local b = button(menu, key, key == "Rojo" and "Rojo" or key == "Azul" and "Azul" or "Naranja", 0, (i - 1) * 42, 190, 38, TV.ModeNames[key], 15)
	modeButtons[key] = b
end

---------------------------------------------------------------- esconder los menús del juego mientras miras
-- Se quedan: esta pantalla, el panel de porras, los avisos del juego, el remate y los controles táctiles de Roblox.
local KEEP = { TransmisionTV = true, EspectadoresHUD = true, Remate = true, TouchGui = true, Freecam = true, BubbleChat = true, Chat = true,
	ErroresDueno = true, Ofertas = true, OfertasHUD = true, Avisos = true, Notificaciones = true, EntradaClub = true, PantallaCarga = true }
local hidden = {}
local function hideOthers()
	for _, layer in ipairs(player.PlayerGui:GetChildren()) do
		if layer:IsA("ScreenGui") and layer.Enabled and not KEEP[layer.Name] and not layer:GetAttribute("SeQuedaEnTV") then
			layer.Enabled = false
			hidden[layer] = true
		end
	end
end
local function restoreOthers()
	for layer in pairs(hidden) do if layer.Parent then layer.Enabled = true end end
	hidden = {}
end

---------------------------------------------------------------- tomas
local camera = workspace.CurrentCamera
local view = { ring = nil, seat = nil, g = nil, f = nil, model = nil }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = false
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function unitOr(v, fallback) return v.Magnitude > 0.01 and v.Unit or fallback end
-- Las tomas bajas se quedan dentro del ring; arriba de las cuerdas ya pueden salir.
local function keep(g, p)
	if p.Y - g.top >= TV.HighAbove then return p end
	local e = g.half - TV.RingInset
	return Vector3.new(math.clamp(p.X, g.center.X - e, g.center.X + e), p.Y, math.clamp(p.Z, g.center.Z - e, g.center.Z + e))
end
-- Si algo sólido se cruza entre lo que se mira y la cámara (pared, poste, foco), la cámara se acerca.
local function clear(eye, target)
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignore, p.Character) end end
	for _, npc in ipairs(CollectionService:GetTagged("BoxerNPC")) do table.insert(ignore, npc) end
	local fighters = view.model and view.model:FindFirstChild("Peleadores")
	if fighters then table.insert(ignore, fighters) end
	local offset = eye - target
	for _ = 1, 6 do
		rayParams.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(target, offset, rayParams)
		if not hit then return eye end
		local part = hit.Instance
		-- Lo invisible (muros del ring), lo que no choca ni se ve (efectos) y la gente no cuentan.
		if part.Transparency < 0.6 and (part.CanCollide or part.Name == "Cuerda" or part.Name == "Poste") then
			return target + offset.Unit * math.max(1.5, (hit.Position - target).Magnitude - 0.6)
		end
		table.insert(ignore, part)
	end
	return eye
end

local seatSide = Vector3.xAxis -- del ring hacia las bancas (la tele filma del lado del público)
local function positions(f, g)
	local a, b = rootOf(f and f.Azul), rootOf(f and f.Rojo)
	local pa = a and a.Position or g.center + Vector3.new(-3, 3, 0)
	local pb = b and b.Position or g.center + Vector3.new(3, 3, 0)
	return pa, pb
end
-- Cada toma devuelve ojo, punto que mira y campo de visión. t = segundos desde que empezó; d = datos de la toma.
local Shots = {}
function Shots.Abierta(g, f, t, d)
	local a, b = positions(f, g)
	local mid = f and (a + b) / 2 or g.center
	local turn = math.rad(d.turn or 35)
	local dir = CFrame.Angles(0, turn, 0):VectorToWorldSpace(seatSide)
	if g.signDir and dir:Dot(g.signDir) > 0 then dir = CFrame.Angles(0, -turn, 0):VectorToWorldSpace(seatSide) end
	local eye = g.center + dir * (g.half + TV.OpenBack) + UP * TV.OpenHeight
	return eye, Vector3.new(mid.X, g.top + 1.5, mid.Z), TV.Fov
end
function Shots.Lateral(g, f, t, d)
	local a, b = positions(f, g)
	local mid = (a + b) / 2
	local axis = unitOr(flat(b - a), Vector3.zAxis)
	local perp = Vector3.new(-axis.Z, 0, axis.X)
	if perp:Dot(seatSide) < 0 then perp = -perp end -- siempre del lado del público (no brinca de lado)
	local eye = keep(g, mid + perp * TV.SideDistance + UP * TV.SideHeight)
	return eye, mid + UP * 0.5, TV.Fov
end
local function shoulder(me, other)
	return function(g, f, t, d)
		local a, b = positions(f, g)
		local from, to = me == "Azul" and a or b, me == "Azul" and b or a
		local dir = unitOr(flat(to - from), -seatSide)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local eye = keep(g, from - dir * TV.ShoulderBack + UP * TV.ShoulderUp + right * TV.ShoulderSide)
		return eye, from:Lerp(to, 0.75) + UP * 0.7, TV.Fov
	end
end
Shots.HombroAzul, Shots.HombroRojo = shoulder("Azul"), shoulder("Rojo")
function Shots.Orbita(g, f, t, d)
	local a, b = positions(f, g)
	local mid = f and (a + b) / 2 or g.center
	local angle = (d.angle or 0) + math.rad(TV.OrbitDegreesPerSecond) * t
	local r = g.half - TV.RingInset - 0.4
	local eye = g.center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * r + UP * TV.OrbitHeight
	return eye, Vector3.new(mid.X, g.top + 2, mid.Z), TV.Fov
end
function Shots.Espera(g, f, t, d)
	local angle = (d.angle or 0) + math.rad(TV.EmptyOrbitDegreesPerSecond) * t
	local eye = g.center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (g.half - TV.RingInset - 0.4) + UP * TV.OrbitHeight
	return eye, g.center + UP * 1.5, TV.Fov
end
function Shots.Golpe(g, f, t, d)
	local victim = rootOf(d.victim)
	if not victim then return Shots.Lateral(g, f, t, d) end
	local dir = unitOr(flat(d.dir or Vector3.zero), Vector3.xAxis)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	if side:Dot(seatSide) < 0 then side = -side end
	local eye = keep(g, victim.Position + side * TV.HitDistance - dir * 1.2 + UP * 1)
	return eye, victim.Position + UP * 1.1, TV.HitFov
end
function Shots.KO(g, f, t, d)
	local loser = rootOf(d.loser)
	if not loser then return Shots.Abierta(g, f, t, d) end
	local p = math.clamp(t / TV.KOSeconds, 0, 1)
	p = p * p * (3 - 2 * p)
	local dir = unitOr(flat(d.dir or Vector3.zero), Vector3.xAxis)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	if side:Dot(seatSide) < 0 then side = -side end
	local distance = TV.KOFrom + (TV.KOTo - TV.KOFrom) * p
	local eye = keep(g, loser.Position + (side * 0.85 + dir * 0.35).Unit * distance + UP * (1.8 - 0.8 * p))
	return eye, loser.Position + UP * 0.6, TV.Fov + (TV.KOFov - TV.Fov) * p
end
function Shots.Ganador(g, f, t, d)
	local winner = rootOf(d.winner)
	if not winner then return Shots.Abierta(g, f, t, d) end
	local angle = (d.angle or 0) + math.rad(TV.WinnerDegreesPerSecond) * t
	local eye = keep(g, winner.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * TV.WinnerDistance + UP * TV.WinnerHeight)
	return eye, winner.Position + UP * 1.2, TV.Fov
end
function Shots.Porra(g, f, t, d)
	-- Desde la orilla de enfrente, mirando hacia arriba al efecto, con las bancas del público detrás.
	local eye = keep(g, g.center - seatSide * (g.half - TV.RingInset) + UP * 2.2)
	local at = typeof(d.pos) == "Vector3" and d.pos + UP * 7 or g.center + UP * 8
	return eye, g.center:Lerp(at, 0.6), TV.Fov + 6
end

---------------------------------------------------------------- director
local active = false
local shot = { kind = "Abierta", started = 0, ends = 0, data = {} }
local event -- toma especial por un tiempo (golpe, KO, porra): { kind, started, ends, data }
local autoIndex = 0
local eye, look, fov -- valores suavizados
local blendFrom, blendStart, blendFov -- paso suave de una toma a otra
local lastHit, seenHits, lastRemate = 0, {}, nil
local lastRound, lastState
local savedFov = camera.FieldOfView

local function pick(kind, data, cut)
	shot = { kind = kind, started = os.clock(), ends = os.clock() + math.random() * (TV.ShotSeconds[2] - TV.ShotSeconds[1]) + TV.ShotSeconds[1], data = data or {} }
	if cut then
		eye, blendFrom = nil, nil
	else
		blendFrom, blendStart, blendFov = camera.CFrame, os.clock(), camera.FieldOfView
	end
end
local function startEvent(kind, seconds, data)
	event = { kind = kind, started = os.clock(), ends = os.clock() + seconds, data = data or {} }
	eye, blendFrom = nil, nil -- corte al instante
end
local function nextAuto()
	autoIndex = autoIndex % #TV.AutoShots + 1
	local kind = TV.AutoShots[autoIndex]
	pick(kind, { turn = (math.random() < 0.5 and -1 or 1) * (20 + math.random() * 30), angle = math.random() * math.pi * 2 })
end
local MANUAL = { Abierta = "Abierta", Lateral = "Lateral", Rojo = "HombroRojo", Azul = "HombroAzul" }

-- Cámara lenta del KO en esta pantalla: las animaciones de los dos peleadores van lentas un momento.
local function slowMotion(f)
	local slowed = {}
	for _, character in ipairs({ f.Azul, f.Rojo }) do
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				slowed[track] = track.Speed
				track:AdjustSpeed(track.Speed * TV.KOSlowSpeed)
			end
		end
	end
	task.delay(TV.KOSeconds * 0.7, function()
		for track, speed in pairs(slowed) do if track.IsPlaying then track:AdjustSpeed(speed) end end
	end)
end
local grade = Instance.new("ColorCorrectionEffect")
grade.Name, grade.Enabled, grade.Saturation, grade.Contrast, grade.Brightness = "TransmisionKO", false, -0.85, 0.25, -0.04

-- Golpes fuertes, KO y rounds: se leen de los atributos que ya pone el servidor.
local function watchEvents(model, f, now)
	local state = f and f.State
	if f and state == "Round" and mode == "Auto" and not event then
		for _, side in ipairs({ "Azul", "Rojo" }) do
			local c = f[side]
			local at = c and c:GetAttribute("GolpeRecibidoInicio")
			if at and seenHits[c] ~= at then
				local first = seenHits[c] == nil
				seenHits[c] = at
				local class = c:GetAttribute("GolpeRecibidoClase")
				local strong = class == "Pesado" or class == "Contra"
				if not first and strong and c:GetAttribute("GolpeRecibidoTipo") ~= "Esquivado" and now - lastHit > TV.HitCooldownSeconds then
					lastHit = now
					startEvent("Golpe", TV.HitZoomSeconds, { victim = c, dir = c:GetAttribute("GolpeRecibidoDir") })
				end
			end
		end
	end
	local remate = model and model:GetAttribute("RemateInicio")
	if f and remate and remate ~= lastRemate then
		lastRemate = remate
		if workspace:GetServerTimeNow() - remate < 1.5 then
			local loser = (f.Azul and f.Azul:GetAttribute("KO")) and f.Azul or (f.Rojo and f.Rojo:GetAttribute("KO")) and f.Rojo or nil
			startEvent("KO", TV.KOSeconds, { loser = loser, dir = model:GetAttribute("RemateDir") })
			slowMotion(f)
			letterbox(true)
			grade.Parent, grade.Enabled = camera, true
			koText.Visible = true
			do -- entrada con rebote sobre su propia escala (Kit.Pop usaría la escala del kit)
				local scale = koText.EscalaKO
				scale.Scale = koRest * 0.5
				TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = koRest }):Play()
			end
			flash.BackgroundTransparency = 0.05
			TweenService:Create(flash, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
			player:SetAttribute("TransmisionCine", true) -- el panel de porras se esconde en la cámara lenta
			task.delay(TV.KOSeconds, function()
				player:SetAttribute("TransmisionCine", nil)
				letterbox(false)
				grade.Enabled = false
				koText.Visible = false
			end)
		end
	end
	-- Letrero del round al empezar el descanso o la presentación (el round que viene).
	local round = model and model:GetAttribute("Round")
	if f and (state == "Descanso" or state == "Presentacion") and (round ~= lastRound or state ~= lastState) then
		local rounds = model:GetAttribute("Rounds") or FightConfig.Rounds
		showBanner("ROUND " .. (round or 1), state == "Presentacion" and (f.AzulName .. "  vs  " .. f.RojoName) or TV.Texts.Rest, 3)
	end
	lastRound, lastState = round, state
end

local function wanted(now)
	local model, f, g = view.model, view.f, view.g
	local state = f and f.State
	if event and now > event.ends then event = nil if shot.kind ~= "Espera" then pick(shot.kind, shot.data, true) end end
	local kind, data, started
	if not f then
		if shot.kind ~= "Espera" then pick("Espera", { angle = math.random() * math.pi * 2 }) end
	elseif event then
		kind, data, started = event.kind, event.data, event.started
	elseif state == "Resultado" or state == "KO" then
		local winner = winnerOf(model, f)
		if shot.kind ~= "Ganador" and winner then pick("Ganador", { winner = winner, angle = math.random() * math.pi * 2 }, true) end
	elseif mode ~= "Auto" then
		if shot.kind ~= MANUAL[mode] then pick(MANUAL[mode], { turn = 30 }) end
	elseif state == "Descanso" or state == "Presentacion" then
		if shot.kind ~= "Abierta" then pick("Abierta", { turn = 30 }) end
	elseif now > shot.ends or shot.kind == "Espera" or shot.kind == "Ganador" or not Shots[shot.kind] then
		nextAuto()
	end
	kind, data, started = kind or shot.kind, data or shot.data, started or shot.started
	local e, l, v = (Shots[kind] or Shots.Abierta)(g, f, now - started, data)
	return clear(e, l), l, v
end

local function step(dt)
	if not active then return end
	local now = os.clock()
	local model = view.model
	view.f = fightOf(model)
	watchEvents(model, view.f, now)
	local wantEye, wantLook, wantFov = wanted(now)
	if not eye then eye, look, fov = wantEye, wantLook, wantFov end
	local k = 1 - math.exp(-TV.Follow * math.min(dt, 0.1))
	eye, look = eye:Lerp(wantEye, k), look:Lerp(wantLook, k)
	fov = fov + (wantFov - fov) * k
	local target = CFrame.lookAt(eye, look)
	local finalFov = fov
	if blendFrom then
		local t = math.clamp((now - blendStart) / TV.BlendSeconds, 0, 1)
		local s = t * t * (3 - 2 * t)
		target = blendFrom:Lerp(target, s)
		finalFov = blendFov + (fov - blendFov) * s
		if t >= 1 then blendFrom = nil end
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = target
	camera.Focus = CFrame.new(look)
	camera.FieldOfView = finalFov
end

---------------------------------------------------------------- marcador
local function clockOf(seconds)
	seconds = math.max(0, math.ceil(seconds or 0))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end
local function setLife(bar, fraction)
	fraction = math.clamp(fraction, 0, 1)
	if math.abs(fraction - bar.value) < 0.001 then return end
	local first = bar.value < 0
	bar.value = fraction
	local size = UDim2.fromScale(fraction, 1)
	if first then bar.fill.Size, bar.trail.Size = size, size return end
	TweenService:Create(bar.fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Size = size }):Play()
	TweenService:Create(bar.trail, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.3), { Size = size }):Play()
end
local function paintBoard()
	local model, f = view.model, view.f
	waitPlate.Visible = f == nil
	blue.frame.Visible, red.frame.Visible, clockBox.Visible, live.Visible = f ~= nil, f ~= nil, f ~= nil, f ~= nil
	if not f then
		waitTitle.Text = "RING " .. tostring(view.ring) .. " · " .. TV.Texts.Live
		return
	end
	liveText.Text = TV.Texts.Live .. " · RING " .. tostring(view.ring)
	liveDot.BackgroundTransparency = (os.clock() % 1.2) < 0.7 and 0 or 0.7
	blue.name.Text, red.name.Text = f.AzulName or "Azul", f.RojoName or "Rojo"
	for side, entry in pairs({ Azul = blue, Rojo = red }) do
		local c = f[side]
		local life, max = c and c:GetAttribute("Vida"), c and c:GetAttribute("VidaMax")
		setLife(entry.bar, (life and max and max > 0) and life / max or 1)
	end
	local rounds = model:GetAttribute("Rounds") or FightConfig.Rounds
	local round = model:GetAttribute("Round") or 1
	local left = (model:GetAttribute("Fin") or 0) - workspace:GetServerTimeNow()
	local state = f.State
	roundText.Text = string.format("ROUND %d/%d", round, rounds)
	if state == "Round" then
		clockText.Text = clockOf(left)
	elseif state == "Descanso" then
		roundText.Text, clockText.Text = TV.Texts.Rest, clockOf(left)
	elseif state == "Presentacion" then
		roundText.Text, clockText.Text = TV.Texts.Intro, clockOf(left)
	elseif state == "KO" then
		clockText.Text = "K.O."
	elseif state == "Resultado" then
		clockText.Text = "FINAL"
	end
end

---------------------------------------------------------------- entrar y salir
local function humanoidOf()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end
local function seatedRing()
	local character = player.Character
	local humanoid = humanoidOf()
	local seat = humanoid and humanoid.Health > 0 and humanoid.SeatPart
	if not seat or not seat:GetAttribute("RingEspectador") then return nil end
	if player:GetAttribute("EnPelea") or character:GetAttribute("EnPelea") or player:GetAttribute("IntroCamera") then return nil end
	return seat:GetAttribute("RingEspectador"), seat
end
local function enter(index, seat)
	active = true
	view.ring, view.seat, view.model = index, seat, ringModel(index)
	view.g = view.model and geometry(view.model, seat)
	if not view.g then active = false return end
	seatSide = unitOr(flat(seat.Position - view.g.center), Vector3.xAxis)
	savedFov = camera.FieldOfView
	event, lastRemate, seenHits, lastRound, lastState = nil, view.model:GetAttribute("RemateInicio"), {}, view.model:GetAttribute("Round"), nil
	local f = fightOf(view.model)
	lastState = f and f.State
	pick(f and "Abierta" or "Espera", { turn = 30, angle = math.random() * math.pi * 2 })
	eye = nil
	gui.Enabled = true
	hideOthers()
	player:SetAttribute("TransmisionTV", true)
end
local function leave()
	if not active then return end
	active = false
	gui.Enabled, menu.Visible, koText.Visible, banner.Visible = false, false, false, false
	grade.Enabled = false
	letterbox(false)
	restoreOthers()
	player:SetAttribute("TransmisionTV", nil)
	player:SetAttribute("TransmisionCine", nil)
	-- La cámara vuelve a tu personaje, detrás de él y mirando al ring.
	local humanoid = humanoidOf()
	local root = rootOf(player.Character)
	camera.FieldOfView = savedFov
	if root and view.g then
		local toRing = unitOr(flat(view.g.center - root.Position), root.CFrame.LookVector)
		local focus = root.Position + UP * 1.5
		camera.CFrame = CFrame.lookAt(focus - toRing * 11 + UP * 4, focus + toRing * 4)
		camera.Focus = CFrame.new(focus)
	end
	if humanoid then camera.CameraSubject = humanoid end
	camera.CameraType = Enum.CameraType.Custom
end

local function setMode(key)
	mode = key
	cameraLabel.Text = TV.Texts.Camera .. " · " .. (TV.ModeNames[key] or key)
	for k, b in pairs(modeButtons) do
		local marco = b:FindFirstChild("Piel") and b.Piel:FindFirstChild("Marco")
		if marco then marco.ImageColor3 = k == key and White or Color3.fromRGB(150, 154, 166) end
	end
	menu.Visible = false
	if active then
		event = nil
		if key == "Auto" then nextAuto() end
	end
end
for key, b in pairs(modeButtons) do b.Activated:Connect(function() setMode(key) end) end
setMode("Auto")
cameraButton.Activated:Connect(function()
	menu.Visible = not menu.Visible
	menuUntil = os.clock() + 6
end)
standButton.Activated:Connect(function()
	local humanoid = humanoidOf()
	if humanoid and humanoid.SeatPart then humanoid.Sit = false humanoid.Jump = true end
end)
-- PC: la tecla C cambia de toma (Auto → Abierta → Lateral → Rojo → Azul).
Input.InputBegan:Connect(function(input, processed)
	if processed or not active or Input:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.C then
		local i = table.find(TV.Modes, mode) or 1
		setMode(TV.Modes[i % #TV.Modes + 1])
	end
end)

-- Porra de alguien a este ring: corte corto para que se vea el efecto (solo en Auto y con pelea).
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Porra").OnClientEvent:Connect(function(kind, position)
	if not active or mode ~= "Auto" or not view.f or view.f.State ~= "Round" or (event and event.kind == "KO") then return end
	if typeof(position) ~= "Vector3" or not view.g then return end
	if (flat(position) - flat(view.g.center)).Magnitude > view.g.half + 8 then return end
	startEvent("Porra", TV.PorraSeconds, { pos = position })
end)

-- Pruebas en Studio (capturas): forzar una toma o preguntar cuál va.
if RunService:IsStudio() then
	local probe = Instance.new("BindableFunction")
	probe.Name, probe.Parent = "TransmisionPrueba", gui
	probe.OnInvoke = function(action, value, seconds)
		if action == "Toma" and active then
			local f = view.f or fightOf(view.model)
			local data = { turn = 30, angle = 0.6 }
			if value == "Golpe" and f then data = { victim = f.Rojo, dir = Vector3.new(1, 0, 0) } end
			if value == "KO" and f then data = { loser = f.Rojo, dir = Vector3.new(1, 0, 0) } end
			if value == "Ganador" and f then data = { winner = f.Azul, angle = 0.6 } end
			if value == "Porra" and view.g then data = { pos = view.g.center } end
			startEvent(value, seconds or 3, data)
		elseif action == "Modo" then
			setMode(value)
		elseif action == "Menu" then
			menu.Visible, menuUntil = true, os.clock() + (value or 6)
		end
		return { Activa = active, Toma = event and event.kind or shot.kind, Modo = mode }
	end
end

---------------------------------------------------------------- ciclo
RunService:BindToRenderStep("Transmision", Enum.RenderPriority.Camera.Value + 12, step)
local acc, hideAcc = 0, 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.1 then return end
	hideAcc += acc
	acc = 0
	local index, seat = seatedRing()
	if index and (not active or index ~= view.ring) then
		if active then leave() end
		enter(index, seat)
	elseif not index and active then
		leave()
	end
	if not active then return end
	paintBoard()
	if menu.Visible and os.clock() > menuUntil then menu.Visible = false end
	-- Con la ventana del puesto abierta el marcador y los controles de la tele se esconden (en celular se enciman).
	local hud = player.PlayerGui:FindFirstChild("EspectadoresHUD")
	local standOpen = hud and hud:FindFirstChild("Puesto") and hud.Puesto.Visible
	local cine = player:GetAttribute("TransmisionCine") == true -- cámara lenta del KO: pantalla limpia
	controls.Visible, board.Visible = not standOpen and not cine, not standOpen and not cine
	if standOpen then menu.Visible = false end
	if hideAcc > 0.5 then hideAcc = 0 hideOthers() end
end)
