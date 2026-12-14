-- Peleas estilo anime de pelea (2026-12-10; efectos v2 2026-12-14). Solo visual, solo cliente. Valores en
-- Config/Feel.lua → Anime (y Anime.Flipbook para las hojas dibujadas por código, ver FlipFX.lua).
--  AnimeFX.Lines(class, point, direction): líneas de aire afiladas al lanzar un golpe, en la dirección del golpe.
--  AnimeFX.Hit(point, class, attacker, victim): en el mundo (lo ven todos): destello de estrella, rayos y chispas;
--    en pesados y contragolpes además onda de choque, polvo que se levanta, grietas en la lona y distorsión del aire.
--  AnimeFX.Screen(point, class): en tu pantalla (si pegaste o te pegaron fuerte): líneas de velocidad e «impact frame».
--  AnimeFX.KO(point, mine, attacker, victim): anillo grande, polvo, grietas y líneas; impact frame si peleabas tú.
-- Sin onomatopeyas (las quitó el dueño, 2026-12-10). Gris y blanco: el color del guante va en CosmeticFX.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Feel = require(script.Parent.Config.Feel)
local FlipFX = require(script.Parent.FlipFX)
local A = Feel.Anime
local F = A.Flipbook
local AnimeFX = {}

local function scale()
	local mobile = Input.PreferredInput == Enum.PreferredInput.Touch -- celular/tableta (también en el simulador)
	return (A.Intensity or 1) * (mobile and A.MobileScale or 1)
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
local function distortion(point, size, life)
	local ball = Instance.new("Part")
	ball.Name, ball.Shape, ball.Material = "AnimeFXAire", Enum.PartType.Ball, Enum.Material.Glass
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = true, false, false, false, false
	ball.Color, ball.Transparency, ball.Reflectance = Color3.fromRGB(235, 238, 245), 0.55, 0
	ball.Size, ball.CFrame = Vector3.one * size * 0.3, CFrame.new(point)
	ball.Parent = workspace
	TweenService:Create(ball, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.one * size, Transparency = 1 }):Play()
	task.delay(life + 0.05, ball.Destroy, ball)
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
	at("chispas", function(size, life) FlipFX.Emit("chispas", point, { size = size, life = life, color = color, rot = spin + 20 }) end)
	at("onda", function(size, life) FlipFX.Emit("onda", point, { size = size, life = life, color = color, rot = spin }) end)
	at("onda2", function(size, life) FlipFX.Emit("onda", point, { size = size, life = life, color = color, rot = spin + 40 }) end)
	at("distorsion", function(size, life) distortion(point, size, life) end)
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

---------------------------------------------------------------- pantalla
local gui, lines, cc
local function ensure()
	if gui and gui.Parent and cc and cc.Parent then return end
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "AnimeFX", true, false, 49
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	lines = {}
	for i = 1, A.SpeedLines.Count do
		local f = Instance.new("Frame")
		f.AnchorPoint, f.BorderSizePixel, f.Visible = Vector2.new(0, 0.5), 0, false
		-- Borde duro: sin degradado; una de cada tres en gris.
		f.BackgroundColor3 = i % 3 == 0 and A.SpeedLines.Gray or A.SpeedLines.Color
		f.Parent = gui
		lines[i] = { frame = f }
	end
	cc = Lighting:FindFirstChild("ImpactFrame") or Instance.new("ColorCorrectionEffect")
	cc.Name, cc.Enabled, cc.Parent = "ImpactFrame", false, Lighting
end

local linesUntil, linesSeconds, center = 0, 0.3, Vector2.zero
local frameStart, frameSeconds = 0, 0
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
	-- Líneas de velocidad desde el punto de impacto hacia las orillas.
	local left = linesUntil - now
	local active = left > 0
	local view = workspace.CurrentCamera.ViewportSize
	local diag = view.Magnitude
	for _, l in ipairs(lines) do
		l.frame.Visible = active
		if active then
			local fade = left / linesSeconds
			local r = diag * (A.SpeedLines.Inner + (1 - fade) * 0.25 + l.offset)
			l.frame.Position = UDim2.fromOffset(center.X + math.cos(l.angle) * r, center.Y + math.sin(l.angle) * r)
			l.frame.Size = UDim2.fromOffset(diag * l.len, A.SpeedLines.Thickness * l.width * diag / 2200)
			l.frame.Rotation = math.deg(l.angle)
			l.frame.BackgroundTransparency = 1 - fade * 0.9
		end
	end
end)

local function startLines(point, k)
	ensure()
	local camera = workspace.CurrentCamera
	local screen, visible = camera:WorldToViewportPoint(point)
	local view = camera.ViewportSize
	center = visible and Vector2.new(screen.X, screen.Y) or view / 2
	linesSeconds = A.SpeedLines.Seconds * math.max(0.5, k)
	linesUntil = os.clock() + linesSeconds
	for _, l in ipairs(lines) do
		l.angle = math.random() * math.pi * 2
		l.offset = math.random() * 0.12
		l.len = (0.15 + math.random() * 0.25) * math.max(0.5, k)
		l.width = 0.5 + math.random()
	end
end

local function impactFrame(k)
	ensure()
	frameStart, frameSeconds = os.clock(), A.ImpactFrame.Seconds * math.min(1, k + 0.2)
end

function AnimeFX.Screen(point, class)
	local k = scale()
	if k <= 0 or not A.Strong[class] then return end
	startLines(point, k)
	impactFrame(k)
end

function AnimeFX.KO(point, mine, attacker, victim)
	local k = scale()
	if k <= 0 then return end
	if mine then
		startLines(point, k)
		impactFrame(k)
	end
	burst(F.KO, point, k, F.Colors.Golpe, { attacker, victim })
end

return AnimeFX
