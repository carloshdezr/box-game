-- Peleas estilo anime (2026-12-10). Solo visual, solo cliente. Valores en Config/Feel.lua → Anime.
--  AnimeFX.Hit(point, outward, class): en el mundo (lo ven todos): onda de choque y chispas de caricatura
--    (formas planas con contorno) y onomatopeya con rebote en el punto de impacto.
--  AnimeFX.Screen(point, class): en tu pantalla (si pegaste o te pegaron fuerte): líneas de velocidad e «impact frame».
--  AnimeFX.KO(point, mine): onomatopeya «¡K.O.!» (todos) e impact frame y líneas (si peleabas tú).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local Feel = require(script.Parent.Config.Feel)
local A = Feel.Anime
local AnimeFX = {}

local function scale()
	local mobile = Input.PreferredInput == Enum.PreferredInput.Touch -- celular/tableta (también en el simulador)
	return (A.Intensity or 1) * (mobile and A.MobileScale or 1)
end

-- Ancla invisible. Probado en Studio: un BillboardGui colgado de un Attachment en Terrain o de una Part en la cámara
-- no se dibuja, y con AlwaysOnTop = true tampoco; por eso Part en workspace (creada en el cliente: no se replica)
-- y el punto se acerca un poco a la cámara para que los cuerpos no tapen el efecto.
local function holder(point)
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = "AnimeFX", true, false, false, false
	part.CastShadow, part.Transparency, part.Size = false, 1, Vector3.new(0.1, 0.1, 0.1)
	local toCamera = workspace.CurrentCamera.CFrame.Position - point
	if toCamera.Magnitude > 0.01 then point += toCamera.Unit * math.min(1.6, toCamera.Magnitude * 0.3) end
	part.CFrame, part.Parent = CFrame.new(point), workspace
	return part
end

local function billboard(parent, size)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(size, size) -- en studs
	gui.LightInfluence, gui.MaxDistance = 0, 120
	gui.Parent = parent
	return gui
end

-- Onda de choque: aro plano con contorno grueso que crece y se desvanece.
local function shockwave(parent, class, k)
	local size = (A.Shockwave.Size[class] or 1.5) * k
	local gui = billboard(parent, size)
	local ring = Instance.new("Frame")
	ring.AnchorPoint, ring.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	ring.Size, ring.BackgroundTransparency = UDim2.fromScale(0.25, 0.25), 1
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = A.Shockwave.Stroke * k, Color3.new(1, 1, 1)
	stroke.Parent = ring
	ring.Parent = gui
	local info = TweenInfo.new(A.Shockwave.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ring, info, { Size = UDim2.fromScale(1, 1) }):Play()
	TweenService:Create(stroke, info, { Transparency = 1, Thickness = 1 }):Play()
end

-- Chispas de caricatura: picos (rombos alargados con contorno negro) que salen del centro.
local function sparks(parent, class, k)
	local count = math.max(1, math.floor((A.Sparks.Count[class] or 4) * k + 0.5))
	local length = A.Sparks.Length * k
	local gui = billboard(parent, length * 2.4)
	local color = A.Sparks.Colors[class] or Color3.new(1, 1, 1)
	for i = 1, count do
		local angle = (i / count) * 360 + math.random(-12, 12)
		local spike = Instance.new("Frame")
		spike.AnchorPoint = Vector2.new(0, 0.5)
		spike.Position = UDim2.fromScale(0.5, 0.5)
		spike.Size = UDim2.fromScale(0.22, 0.08)
		spike.Rotation = angle
		spike.BackgroundColor3, spike.BorderSizePixel = color, 0
		local s = Instance.new("UIStroke")
		s.Thickness, s.Color = 3, Color3.new(0, 0, 0)
		s.Parent = spike
		Instance.new("UICorner", spike).CornerRadius = UDim.new(1, 0)
		spike.Parent = gui
		local rad = math.rad(angle)
		local reach = 0.32 + math.random() * 0.12
		local info = TweenInfo.new(A.Sparks.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(spike, info, {
			Position = UDim2.fromScale(0.5 + math.cos(rad) * reach, 0.5 + math.sin(rad) * reach),
			Size = UDim2.fromScale(0.02, 0.02), BackgroundTransparency = 0.4,
		}):Play()
	end
end

-- Onomatopeya grande con rebote: aparece chica, crece de más, regresa y se desvanece subiendo.
local function word(parent, spec, k)
	if not spec or math.random() > spec.Chance then return end
	local size = spec.Size * k
	local gui = billboard(parent, size)
	gui.Size = UDim2.fromScale(size * 1.8, size)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 0.6, 0)
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	label.Size, label.BackgroundTransparency = UDim2.fromScale(0.2, 0.2), 1
	label.Text = spec.List[math.random(1, #spec.List)]
	label.Font, label.TextScaled = Enum.Font.LuckiestGuy, true
	label.TextColor3, label.Rotation = spec.Color, math.random(-14, 14)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = math.max(2, 4 * k), Color3.new(0, 0, 0)
	stroke.Parent = label
	label.Parent = gui
	local seconds = A.Words.Seconds
	TweenService:Create(label, TweenInfo.new(seconds * 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) }):Play()
	TweenService:Create(gui, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffsetWorldSpace = Vector3.new(0, 1.6, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(seconds * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, seconds * 0.7), { TextTransparency = 1 }):Play()
	TweenService:Create(stroke, TweenInfo.new(seconds * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, seconds * 0.7), { Transparency = 1 }):Play()
end

function AnimeFX.Hit(point, class)
	local k = scale()
	if k <= 0 then return end
	local h = holder(point)
	shockwave(h, class, k)
	sparks(h, class, k)
	word(h, A.Words[class], k)
	Debris:AddItem(h, math.max(A.Words.Seconds, A.Shockwave.Seconds) + 0.2)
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

function AnimeFX.KO(point, mine)
	local k = scale()
	if k <= 0 then return end
	if mine then
		startLines(point, k)
		impactFrame(k)
	end
	local h = holder(point)
	word(h, A.Words.KO, k)
	shockwave(h, "Contra", k * 1.3)
	sparks(h, "Contra", k * 1.2)
	Debris:AddItem(h, A.Words.Seconds + 0.3)
end

return AnimeFX
