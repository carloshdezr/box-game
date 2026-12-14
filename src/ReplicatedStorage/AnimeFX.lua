-- Peleas estilo anime (2026-12-10). Solo visual, solo cliente. Valores en Config/Feel.lua → Anime.
--  AnimeFX.Hit(point, class, attacker): en el mundo (lo ven todos): impacto con rayos, onda en anillo y chispas
--    dibujados en hojas flipbook (tools/vfx/flipbooks.py). Sin onomatopeyas (las quitó el dueño, 2026-12-10).
--  AnimeFX.Smear(character, class, point, direction): corte de aire al lanzar pesados y contragolpes.
--  AnimeFX.Screen(point, class): en tu pantalla (si pegaste o te pegaron fuerte): líneas de velocidad e «impact frame».
--  AnimeFX.KO(point, mine): onda y chispas (todos) e impact frame y líneas (si peleabas tú).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Feel = require(script.Parent.Config.Feel)
local A = Feel.Anime
local AnimeFX = {}

local function scale()
	local mobile = Input.PreferredInput == Enum.PreferredInput.Touch -- celular/tableta (también en el simulador)
	return (A.Intensity or 1) * (mobile and A.MobileScale or 1)
end

---------------------------------------------------------------- efectos dibujados (flipbook)
-- Un emisor por hoja en una Part invisible del cliente (no se replica). Cada efecto mueve el Attachment al punto,
-- ajusta tamaño, color, vida y giro, y suelta 1 partícula: la hoja 4x4 se reproduce una vez durante su vida.
local F = A.Flipbook
local Cosmetics = require(script.Parent.Config.Cosmetics)
local anchor, emitters
local function emitter(sheet)
	if not anchor or not anchor.Parent then
		anchor = Instance.new("Part")
		anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = "AnimeFX", true, false, false, false
		anchor.CastShadow, anchor.Transparency, anchor.Size = false, 1, Vector3.new(0.1, 0.1, 0.1)
		anchor.Parent = workspace
		emitters = {}
	end
	local e = emitters[sheet]
	if not e then
		local at = Instance.new("Attachment")
		at.Name = sheet
		at.Parent = anchor
		e = Instance.new("ParticleEmitter")
		e.Texture = F.Textures[sheet]
		e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		e.Rate, e.Speed, e.Enabled = 0, NumberRange.new(0), false
		e.LightEmission, e.LightInfluence, e.Brightness = 0, 0, 1
		e.Orientation, e.ZOffset = Enum.ParticleOrientation.FacingCamera, F.ZOffset
		e.Transparency = NumberSequence.new(0)
		e.Parent = at
		emitters[sheet] = e
	end
	return e
end

-- Precarga de las hojas al empezar (si no, el primer golpe sale sin dibujo).
task.spawn(function()
	local list = {}
	for _, id in pairs(F.Textures) do
		local decal = Instance.new("Decal")
		decal.Texture = id
		table.insert(list, decal)
	end
	pcall(game:GetService("ContentProvider").PreloadAsync, game:GetService("ContentProvider"), list)
end)

local function emit(sheet, point, size, life, color, rotation)
	local e = emitter(sheet)
	e.Parent.WorldPosition = point
	e.Size, e.Lifetime = NumberSequence.new(size), NumberRange.new(life)
	e.Color = ColorSequence.new(color)
	e.Rotation = NumberRange.new(rotation or math.random(0, 359))
	e:Emit(1)
end

-- Color del guante equipado (FxColor por rareza, si no el color del guante).
function AnimeFX.GloveColor(character)
	local style = character and Cosmetics.Item("Guante", character:GetAttribute("GuanteEstilo"))
	return style and (style.FxColor or style.Glow or style.Color) or nil
end

local function play(list, point, class, k, glove)
	local size = math.max(F.MinScale, k)
	for _, fx in ipairs(list) do
		local color = fx[4] == "Guante" and glove or F.ClassColors[class] or F.ClassColors.Ligero
		if fx[5] then
			task.delay(fx[5], emit, fx[1], point, fx[2] * size, fx[3], color)
		else
			emit(fx[1], point, fx[2] * size, fx[3], color)
		end
	end
end

-- attacker: personaje que pegó (opcional): la onda toma el color de su guante.
function AnimeFX.Hit(point, class, attacker)
	local k = scale()
	local list = F.Hit[class]
	if k <= 0 or not list then return end
	play(list, point, class, k, AnimeFX.GloveColor(attacker) or F.ClassColors[class])
end

-- Corte de aire al lanzar un golpe pesado o contragolpe: estela con la punta en el punto de impacto y la cola hacia
-- atrás, girada según cómo se ve la dirección del golpe en pantalla.
function AnimeFX.Smear(character, class, point, direction)
	local cfg = F.Smear[class]
	local k = scale()
	if not cfg or k <= 0 or direction.Magnitude < 0.01 then return end
	local size = cfg[1] * math.max(F.MinScale, k)
	local camera = workspace.CurrentCamera
	local a = camera:WorldToViewportPoint(point - direction.Unit)
	local b = camera:WorldToViewportPoint(point)
	local rotation = math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
	-- La punta de la estela está a 0.39 del tamaño a la derecha del centro de la hoja.
	emit("Smear", point - direction.Unit * size * 0.39, size, cfg[2], AnimeFX.GloveColor(character) or F.ClassColors[class], rotation)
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
		f.BackgroundColor3 = A.SpeedLines.Color
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.1), NumberSequenceKeypoint.new(1, 0.6) })
		g.Parent = f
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

function AnimeFX.KO(point, mine, attacker)
	local k = scale()
	if k <= 0 then return end
	if mine then
		startLines(point, k)
		impactFrame(k)
	end
	play(F.KO, point, "Contra", k, AnimeFX.GloveColor(attacker) or F.ClassColors.Contra)
end

return AnimeFX
