-- Peleas estilo anime de pelea (2026-12-10; efectos v2 2026-12-14). Solo visual, solo cliente. Valores en
-- Config/Feel.lua → Anime (y Anime.Flipbook para las hojas dibujadas por código, ver FlipFX.lua).
--  AnimeFX.Lines(class, point, direction): líneas de aire afiladas al lanzar un golpe, en la dirección del golpe.
--  AnimeFX.Hit(point, class, attacker, victim): en el mundo (lo ven todos): destello de estrella, rayos y chispas;
--    en pesados y contragolpes además onda de choque, polvo que se levanta, grietas en la lona y distorsión del aire.
--  AnimeFX.Screen(point, class): en tu pantalla (si pegaste o te pegaron fuerte): líneas de velocidad e «impact frame».
--  AnimeFX.KO(point, mine, attacker, victim): anillo grande, polvo, grietas y líneas; impact frame si peleabas tú.
--  AnimeFX.GlovePoint(character, punch, toward): punto de contacto en el guante que pega (Attachment «PuntoGolpe»).
--  AnimeFX.Remember(victim, point) / AnimeFX.LastContact(victim): último punto de contacto (para el KO).
-- Sincronía (2026-12-14): Boxer.client llama a Hit en el cuadro del contacto de la animación, en el guante, en el
-- cliente; ya no en la posición que manda el servidor (llegaba tarde y salía atrás del guante).
-- Sin onomatopeyas (las quitó el dueño, 2026-12-10). Gris y blanco: el color del guante va en CosmeticFX.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Feel = require(script.Parent.Config.Feel)
local FlipFX = require(script.Parent.FlipFX)
local Energia = require(script.Parent.Energia)
local Cosmetics = require(script.Parent.Config.Cosmetics)
local EnergiaCfg = require(script.Parent.Config.Energia)
local A = Feel.Anime
local F = A.Flipbook
local AnimeFX = {}

-- Ventanas largas y umbrales separados para evitar cambios por un cuadro lento.
local seconds, frames, reduced = 0, 0, false
RunService.Heartbeat:Connect(function(dt)
	seconds += dt
	frames += 1
	if seconds < 2 then return end
	local fps = frames / seconds
	if fps < 34 then reduced = true elseif fps > 44 then reduced = false end
	seconds, frames = 0, 0
end)

local function scale()
	local mobile = Input.PreferredInput == Enum.PreferredInput.Touch -- celular/tableta (también en el simulador)
	return (A.Intensity or 1) * (mobile and A.MobileScale * (reduced and 0.55 or 1) or 1)
end

local function later(delay, fn, ...)
	if delay and delay > 0 then task.delay(delay, fn, ...) else fn(...) end
end

-- Punto del piso debajo del impacto (la lona), sin chocar con los peleadores.
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function floorBelow(point, ignore)
	rayParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(point, Vector3.new(0, -8, 0), rayParams)
	return hit and hit.Position or nil
end

-- Distorsión breve del aire: esfera de vidrio que se abre y desaparece (Glass refracta lo de atrás).
local airPool = {}
local function distortion(point, size, life)
	if reduced and Input.PreferredInput == Enum.PreferredInput.Touch then return end
	local ball = table.remove(airPool) or Instance.new("Part")
	ball.Name, ball.Shape, ball.Material = "AnimeFXAire", Enum.PartType.Ball, Enum.Material.Glass
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = true, false, false, false, false
	ball.Color, ball.Transparency, ball.Reflectance = Color3.fromRGB(235, 238, 245), 0.88, 0
	ball.Size, ball.CFrame = Vector3.one * size * 0.3, CFrame.new(point)
	ball.Parent = workspace
	TweenService:Create(ball, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.one * size, Transparency = 1 }):Play()
	task.delay(life + 0.05, function()
		if #airPool >= 4 then ball:Destroy() return end
		ball.Parent = nil
		table.insert(airPool, ball)
	end)
end

-- Grupo de efectos de un golpe (Flipbook.Hit[clase] o Flipbook.KO).
local function burst(cfg, point, k, color, ignore, noFloor)
	local s = math.max(F.MinScale, k)
	local function at(name, fn)
		local c = cfg[name]
		if c then later(c[3], fn, c[1] * s, c[2]) end
	end
	local spin = math.random(0, 359)
	at("impacto", function(size, life) FlipFX.Emit("impacto", point, { size = size, life = life, color = color, rot = spin }) end)
	-- Destello de impacto (v3): núcleo cegador muy breve y rayos largos y delgados; encima de todo.
	at("estallido", function(size, life) FlipFX.Emit("estallido", point, { size = size, life = life, rot = spin, z = 0.3 }) end)
	at("chispas", function(size, life) FlipFX.Emit("chispas", point, { size = size, life = life, color = color, rot = spin + 20 }) end)
	at("onda", function(size, life) FlipFX.Emit("onda", point, { size = size, life = life, color = color, rot = spin }) end)
	at("onda2", function(size, life) FlipFX.Emit("onda", point, { size = size, life = life, color = color, rot = spin + 40 }) end)
	-- Espera a que pase el cuadro de impacto: con ese contraste el vidrio se veía como una bola blanca sólida.
	at("distorsion", function(size, life) task.delay(A.ImpactFrame.Seconds, distortion, point, size, life) end)
	if (cfg.polvo or cfg.grietas) and not noFloor then
		local floor = floorBelow(point, ignore)
		if floor then
			at("polvo", function(size, life)
				-- Dos nubes de polvo a los lados que se levantan (siempre derechas).
				local right = workspace.CurrentCamera.CFrame.RightVector * Vector3.new(1, 0, 1)
				for _, side in ipairs({ -1, 1 }) do
					FlipFX.Emit("polvo", floor + right * side * size * 0.25 + Vector3.new(0, size * 0.3, 0),
						{ size = size, life = life, orient = "up", vel = Vector3.new(0, F.DustRise, 0), z = -0.6 })
				end
			end)
			at("grietas", function(size, life)
				FlipFX.Emit("grietas", floor + Vector3.new(0, 0.06, 0), { size = size, life = life, orient = "flat", rot = spin, fade = true, z = -1.2 })
			end)
		end
	end
	if cfg.lineas then
		at("lineas", function(size, life)
			-- Líneas de velocidad alrededor, hacia afuera (en pantalla).
			local cam = workspace.CurrentCamera.CFrame
			local n = cfg.lineas.Count or 8
			for i = 1, n do
				local a = (i / n) * math.pi * 2 + math.rad(spin)
				local dir = cam.RightVector * math.cos(a) + cam.UpVector * math.sin(a)
				FlipFX.Emit("lineas", point + dir * size * 0.75, { size = size, life = life, rot = -math.deg(a) })
			end
		end)
	end
end

-- bag = true en el saco: sin polvo ni grietas.
function AnimeFX.Hit(point, class, attacker, victim, bag)
	local k = scale()
	local cfg = F.Hit[class]
	if k <= 0 or not cfg then return end
	burst(cfg, point, k, class == "Bloqueado" and F.Colors.Bloqueado or F.Colors.Golpe, { attacker, victim }, bag)
	Energia.Impact(point, attacker, class, victim) -- el del guante (Épico o más), encima del golpe de siempre
end

-- Líneas de aire al lanzar: la punta llega al punto de impacto y la cola va hacia atrás, giradas según cómo se ve
-- la dirección del golpe en pantalla. Pesados y contragolpes: varias, un poco separadas.
function AnimeFX.Lines(class, point, direction)
	local cfg = F.Lines[class]
	local k = scale()
	if not cfg or k <= 0 or direction.Magnitude < 0.01 then return end
	local camera = workspace.CurrentCamera
	local a = camera:WorldToViewportPoint(point - direction.Unit)
	local b = camera:WorldToViewportPoint(point)
	local rotation = math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
	local size = cfg[1] * math.max(F.MinScale, k)
	local side = direction.Unit:Cross(Vector3.yAxis)
	for i = 1, cfg.Count or 1 do
		local offset = (i == 1) and Vector3.zero or (side * ((i % 2 == 0) and 0.35 or -0.35) + Vector3.new(0, (i - 2) * 0.2, 0))
		-- La punta de la hoja está a 0.46 del tamaño a la derecha del centro.
		local s = size * (i == 1 and 1 or 0.75)
		later((i - 1) * 0.02, FlipFX.Emit, "lineas", point + offset - direction.Unit * s * 0.46,
			{ size = s, life = cfg[2], rot = rotation + (i - 1) * 3 })
	end
end

---------------------------------------------------------------- punto de contacto en el guante
local Moves = Feel.Punch.Moves
function AnimeFX.Glove(character, punch)
	local side = (Moves[punch] and Moves[punch].Hand) or "Right"
	local gloves = character and character:FindFirstChild("BoxingGloves")
	return (gloves and gloves:FindFirstChild(side .. "Glove")) or (character and character:FindFirstChild(side .. "Hand"))
end

-- Attachment «PuntoGolpe» en el guante, en la cara que mira hacia el objetivo (la punta del puño).
function AnimeFX.GlovePoint(character, punch, toward)
	local glove = AnimeFX.Glove(character, punch)
	if not glove then return nil end
	local at = glove:FindFirstChild("PuntoGolpe")
	if not at then
		at = Instance.new("Attachment")
		at.Name = "PuntoGolpe"
		at.Parent = glove
	end
	local reach = math.min(glove.Size.X, glove.Size.Y, glove.Size.Z) * 0.5
	local dir = toward and (toward - glove.Position) or Vector3.zero
	at.Position = dir.Magnitude > 0.05 and glove.CFrame:VectorToObjectSpace(dir.Unit) * reach or Vector3.zero
	return at.WorldPosition, at
end

local contacts = setmetatable({}, { __mode = "k" })
function AnimeFX.Remember(victim, point)
	if victim then contacts[victim] = { point = point, at = os.clock() } end
end
function AnimeFX.LastContact(victim, maxAge)
	local c = victim and contacts[victim]
	return c and os.clock() - c.at <= (maxAge or 1.5) and c.point or nil
end

---------------------------------------------------------------- pantalla
local gui, lines, cc
local frameStart, frameSeconds = 0, 0
local SL = A.ScreenLines
local MAXLINES = 80
local function ensure()
	if gui and gui.Parent and cc and cc.Parent then return end
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "AnimeFX", true, false, 49
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- Agujas filosas (textura dibujada por código: blanca con contorno negro; base afuera, punta hacia el impacto).
	lines = {}
	for i = 1, MAXLINES do
		local f = Instance.new("ImageLabel")
		f.AnchorPoint, f.BorderSizePixel, f.BackgroundTransparency, f.Visible = Vector2.new(0.5, 0.5), 0, 1, false
		f.Image, f.ScaleType = SL.Texture, Enum.ScaleType.Stretch
		f.Parent = gui
		lines[i] = { frame = f }
	end
	cc = Lighting:FindFirstChild("ImpactFrame") or Instance.new("ColorCorrectionEffect")
	cc.Name, cc.Enabled, cc.Parent = "ImpactFrame", false, Lighting
end

local lineTint = Color3.new(1, 1, 1)
local linesUntil, linesSeconds, center, spec, nextJitter = 0, 0.3, Vector2.zero, nil, 0
local function shuffle()
	-- Cada Jitter segundos las agujas cambian de ángulo y largo (parpadeo de las líneas de anime).
	local count = math.min(spec.Count, MAXLINES)
	for i, l in ipairs(lines) do
		l.on = i <= count
		l.angle = (i / count) * math.pi * 2 + (math.random() - 0.5) * (math.pi * 2 / count) * 1.6
		l.inner = spec.Inner + math.random() * 0.12
		l.len = 0.35 + math.random() * 0.45
		l.width = 0.45 + math.random() * 0.9
		l.black = math.random() < (spec.Black or 0)
	end
end
RunService:BindToRenderStep("AnimeFX", Enum.RenderPriority.Camera.Value + 4, function()
	if not gui then return end
	local now = os.clock()
	-- Impact frame: primera mitad quemada en blanco, segunda oscura (alto contraste, sin color).
	local e = now - frameStart
	if e < frameSeconds then
		local F = A.ImpactFrame
		cc.Enabled, cc.Saturation, cc.Contrast = true, -1, F.Contrast
		cc.Brightness = e < frameSeconds / 2 and F.BrightLift or F.DarkDrop
	elseif cc.Enabled then
		cc.Enabled = false
	end
	-- Agujas desde el punto de impacto hacia las orillas (la base queda fuera de la pantalla).
	local left = linesUntil - now
	local active = left > 0 and spec ~= nil
	if active and now >= nextJitter then
		nextJitter = now + SL.Jitter
		shuffle()
	end
	local view = workspace.CurrentCamera.ViewportSize
	local diag = view.Magnitude
	local px = diag / 2203 -- 1080p = 1
	for _, l in ipairs(lines) do
		local show = active and l.on
		l.frame.Visible = show
		if show then
			-- En el último tercio se recogen hacia afuera (no se desvanecen: borde duro).
			local out = math.max(0, 1 - left / (linesSeconds * 0.35))
			local r0 = diag * (l.inner + out * 0.25)
			local len = diag * l.len
			local mid = r0 + len / 2
			l.frame.Position = UDim2.fromOffset(center.X + math.cos(l.angle) * mid, center.Y + math.sin(l.angle) * mid)
			l.frame.Size = UDim2.fromOffset(len, spec.Width * l.width * px)
			l.frame.Rotation = math.deg(l.angle) + 180 -- la punta (derecha de la textura) apunta al impacto
			l.frame.ImageColor3 = l.black and Color3.new(0, 0, 0) or lineTint
			l.frame.ImageTransparency = 0
		end
	end
end)

local function startLines(point, kind, k, attacker)
	ensure()
	-- Míticos: las líneas de velocidad se tiñen del color del guante.
	local item = attacker and Cosmetics.GloveById[attacker:GetAttribute("GuanteEstilo") or ""]
	lineTint = item and item.Rarity == "Mitico" and EnergiaCfg.Gloves[item.Id].Color:Lerp(Color3.new(1, 1, 1), 0.35) or Color3.new(1, 1, 1)
	local camera = workspace.CurrentCamera
	local screen, visible = camera:WorldToViewportPoint(point)
	local view = camera.ViewportSize
	center = visible and Vector2.new(screen.X, screen.Y) or view / 2
	spec = SL[kind] or SL.Pesado
	linesSeconds = spec.Seconds * math.clamp(k, 0.7, 1)
	linesUntil = os.clock() + linesSeconds
	nextJitter = 0
end

local function impactFrame(k)
	ensure()
	frameStart, frameSeconds = os.clock(), A.ImpactFrame.Seconds * math.min(1, k + 0.2)
end

function AnimeFX.Screen(point, class, attacker)
	local k = scale()
	if k <= 0 or not A.Strong[class] then return end
	startLines(point, class, k, attacker)
	impactFrame(k)
end

function AnimeFX.KO(point, mine, attacker, victim)
	local k = scale()
	if k <= 0 then return end
	-- El KO nace donde conectó el golpe (el guante), no donde lo dice el servidor más tarde.
	point = AnimeFX.LastContact(victim) or point
	if mine then
		startLines(point, "KO", k, attacker)
		impactFrame(k)
	end
	burst(F.KO, point, k, F.Colors.Golpe, { attacker, victim })
end

return AnimeFX
