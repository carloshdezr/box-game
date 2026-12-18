-- Sensación de pelea estilo UBG (2026-12-09). Solo visual, solo cliente. Valores en Config/Feel.lua.
--  FX.Body(character): exageración procedural encima de las animaciones (giro de cadera/torso, hombro,
--    cabeza, reacción al golpe, inclinación en esquives) y estelas en los guantes.
--  FX.Screen(kind): efecto de pantalla del jugador local (gris al esquivar, golpe fuerte, sin aire, KO).
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Feel = require(script.Parent.Config.Feel)
local FX = {}

local rad = math.rad
local bodies = {}

local function joint(character, part, name)
	local p = character:FindFirstChild(part)
	local j = p and p:FindFirstChild(name)
	if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return j end
	return nil
end

-- Curva del golpe: se carga hacia atrás (negativo), gira de golpe hasta 1 en el impacto, se queda y regresa.
local function punchCurve(e, impact, P)
	if e < 0 then return 0 end
	if e < impact then
		local w = e / math.max(impact, 0.01)
		local a = P.AnticipationFraction
		if w < a then return -P.Coil * math.sin(w / a * math.pi / 2) end
		local u = (w - a) / (1 - a)
		return -P.Coil + (1 + P.Coil) * u * u
	end
	local r = e - impact - P.HoldSeconds
	if r < 0 then
        local after=e-impact
        return 1+(P.Overshoot or 0)*math.sin(math.clamp(after/(P.OvershootSeconds or .035),0,1)*math.pi)
    end
	local k = math.clamp(r / P.ReturnSeconds, 0, 1)
	return (1 - k) * (1 - k)
end

local function snapCurve(e, snap, hold, back)
	if e < 0 then return 0 end
	if e < snap then return e / snap end
	e -= snap
	if e < hold then return 1 end
	local k = math.clamp((e - hold) / back, 0, 1)
	return (1 - k) * (1 - k)
end

local function dropSmear(body)
	if body.smear then
		local s = body.smear
		for _, layer in s.beams do layer.beam.Enabled = false end
		table.clear(s.points)
		body.reserve = s
		body.smear = nil
	end
end

function FX.Body(character)
	local body = { character = character, applied = {} }
	local function refresh()
		body.j = {
			root = joint(character, "LowerTorso", "Root"),
			waist = joint(character, "UpperTorso", "Waist"),
			neck = joint(character, "Head", "Neck"),
			Right = joint(character, "RightUpperArm", "RightShoulder"),
			Left = joint(character, "LeftUpperArm", "LeftShoulder"),
		}
	end
	refresh()
	body.refresh = refresh
	-- Guante que golpea; si no hay, la mano.
	local function gloveOf(side)
		local gloves = character:FindFirstChild("BoxingGloves")
		return gloves and gloves:FindFirstChild(side .. "Glove") or character:FindFirstChild(side .. "Hand")
	end
	-- Golpe actual (lo pasa Boxer.client cada cuadro con los datos del servidor).
	function body.punch(name, start, impactAt, class)
		local old = body.p
		if name and old and old.start == start and old.name == name then
			old.class = class
			return
		end
		body.p = name and { name = name, start = start, impactAt = impactAt, class = class } or nil
	end
	body.gloveOf = gloveOf
	function body.react(class, now)
		body.r = { cfg = Feel.React[class] or Feel.React.Ligero, start = now, side = math.random() < 0.5 and -1 or 1 }
	end
	function body.dodge(name, now, seconds)
		body.d = Feel.Dodge[name] and { cfg = Feel.Dodge[name], start = now, seconds = seconds } or nil
	end
	-- Calcula los desplazamientos de este cuadro (CFrame por articulación).
	function body.offsets(now)
		local yawT, yawH, pitchT, neckYaw, neckPitch, rollH, rollT = 0, 0, 0, 0, 0, 0, 0
		local reach, lift, side, drop = 0, 0, nil, 0
		local p = body.p
		if p and Feel.Punch.Moves[p.name] then
			local m, P = Feel.Punch.Moves[p.name], Feel.Punch
			local v = punchCurve(now - p.start, p.impactAt - p.start, P)
			local sign = m.Hand == "Right" and 1 or -1
			yawT += m.TorsoYaw * v * sign
			local hip=punchCurve(now-p.start+(P.HipLeadSeconds or 0),p.impactAt-p.start,P)
            yawH += m.HipYaw * hip * sign
			pitchT += m.Pitch * v
			neckYaw -= m.TorsoYaw * v * sign * P.HeadCounter
			-- Ladeo y agachada (contragolpe de lado): se mantienen toda la preparación, no solo al impacto.
			local hold = math.abs(v)
			if p.impactAt > now then hold = math.max(hold, 0.6) end
			rollT += (m.Roll or 0) * hold
			drop += (m.Drop or 0) * hold
			if v > 0 then reach, lift, side = m.Reach * v, m.Lift * v, m.Hand end
		end
		local r = body.r
		if r then
			local e = now - r.start
			local v = snapCurve(e, Feel.React.SnapSeconds, r.cfg.HoldSeconds, r.cfg.ReturnSeconds)
			if e > Feel.React.SnapSeconds + r.cfg.HoldSeconds + r.cfg.ReturnSeconds then body.r = nil end
			pitchT += r.cfg.TorsoPitch * v
			neckPitch += r.cfg.NeckPitch * v
			yawT += r.cfg.Yaw * v * r.side
		end
		local d = body.d
		if d then
			local w = (now - d.start) / math.max(d.seconds, 0.05)
			if w >= 1 then body.d = nil else
				local pk = Feel.Dodge.PeakFraction
				local v = w < pk and math.sin(w / pk * math.pi / 2) or math.cos((w - pk) / (1 - pk) * math.pi / 2)
				rollH += d.cfg.Roll * 0.4 * v
				rollT += d.cfg.Roll * 0.6 * v
				pitchT += d.cfg.Pitch * v
			end
		end
		local o = {}
		if yawH ~= 0 or rollH ~= 0 or drop ~= 0 then o.root = CFrame.new(0, -drop, 0) * CFrame.Angles(0, rad(yawH), rad(rollH)) end
		if yawT ~= 0 or pitchT ~= 0 or rollT ~= 0 then o.waist = CFrame.Angles(rad(pitchT), rad(yawT - yawH), rad(rollT)) end
		if neckYaw ~= 0 or neckPitch ~= 0 then o.neck = CFrame.Angles(rad(neckPitch), rad(neckYaw), 0) end
		if side and (reach ~= 0 or lift ~= 0) then o[side] = CFrame.new(0, lift, -reach) end
		return o
	end
	bodies[character] = body
	character.Destroying:Once(function()
		dropSmear(body)
		if body.reserve then
			body.reserve.a:Destroy()
			body.reserve.b:Destroy()
			body.reserve = nil
		end
		bodies[character] = nil
	end)
	return body
end

-- Antes de animar se quita lo que pusimos el cuadro anterior (por si el Animator no reescribe esa articulación);
-- después de animar se aplica lo nuevo encima de la pose.
RunService.PreAnimation:Connect(function()
	for _, body in pairs(bodies) do
		for key, cf in pairs(body.applied) do
			local j = body.j[key]
			if j and j.Parent then j.Transform = j.Transform * cf:Inverse() end
		end
		table.clear(body.applied)
	end
end)
RunService.PreSimulation:Connect(function()
	local now = workspace:GetServerTimeNow()
	for character, body in pairs(bodies) do
		if character.Parent then
			for key, cf in pairs(body.offsets(now)) do
				local j = body.j[key]
				if j and j.Parent then
					j.Transform = j.Transform * cf
					body.applied[key] = cf
				end
			end
		end
	end
end)

---------------------------------------------------------------- smear del brazo
-- Smear del golpe (Config/Feel.lua → Smear): una sola pincelada curva de energía, del color del guante, que sigue el
-- arco real del puño en el último tramo antes del impacto y se apaga enseguida (v5, 2026-12-15; antes eran copias del
-- brazo y parecían plastilina).
-- La rareza del guante manda el ancho y lo que dura (Config/Energia → Trail): Común no lleva estela.
local Energia = require(script.Parent.Config.Energia)
local Cosmetics = require(script.Parent.Config.Cosmetics)
local function trailOf(character)
	local item = Cosmetics.GloveById[character:GetAttribute("GuanteEstilo") or Cosmetics.DefaultGlove]
	return Energia.Trail[item and item.Rarity or "Comun"]
end
local function newSmear(character)
	local energy = Energia.Gloves[character:GetAttribute("GuanteEstilo") or ""] or Energia.Gloves.basicos
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = workspace.Terrain, workspace.Terrain
	local beams = {}
	-- Capa ancha del color y núcleo fino casi blanco.
	for i, look in { { energy.Color, 1, 0.1 }, { energy.Color:Lerp(Color3.new(1, 1, 1), Feel.Smear.White), 0.45, 0 } } do
		local x = Instance.new("Beam")
		x.Attachment0, x.Attachment1, x.FaceCamera, x.Segments = a, b, true, 24
		x.Texture, x.TextureMode, x.TextureLength, x.TextureSpeed = Energia.Textures.trazo, Enum.TextureMode.Stretch, 1, 0
		x.LightEmission, x.LightInfluence, x.Brightness = 1, 0, Energia.Bright
		x.Color, x.ZOffset, x.Parent = ColorSequence.new(look[1]), 0.1 * i, a
		beams[i] = { beam = x, width = look[2], alpha = look[3] }
	end
	return { a = a, b = b, beams = beams, points = {} }
end
RunService.RenderStepped:Connect(function()
	local cfg = Feel.Smear
	if not cfg then return end
	local now = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	for character, body in pairs(bodies) do
		local p = body.p
		local move = p and Feel.Punch.Moves[p.name]
		local trail = move and trailOf(character)
		local width = trail and trail[1] > 0 and cfg[p.class or "Ligero"] * trail[1]
		local life = trail and cfg.Life * trail[2]
		local root = character.Parent and character:FindFirstChild("HumanoidRootPart")
		local window = width and math.min(cfg.Window, (p.impactAt - p.start) * 0.7)
		local live = width and root and now >= p.impactAt - window and now <= p.impactAt + life
			and (root.Position - camera.CFrame.Position).Magnitude <= cfg.MaxDistance
		local glove = live and body.gloveOf(move.Hand)
		if not glove then
			dropSmear(body)
			continue
		end
		if body.smear and body.smear.punch ~= p.impactAt then dropSmear(body) end
		local s = body.smear
		if not s then
			s = body.reserve
			body.reserve = nil
			local style = character:GetAttribute("GuanteEstilo")
			if s and s.style ~= style then
				s.a:Destroy()
				s.b:Destroy()
				s = nil
			end
			s = s or newSmear(character)
			s.style = style
			s.punch = p.impactAt
			body.smear = s
		end
		local points = s.points
		if now <= p.impactAt + 0.02 or #points < 3 then table.insert(points, glove.Position) end
		local from, to, mid = points[1], points[#points], points[math.ceil(#points / 2)]
		local span = (to - from).Magnitude
		-- Curva que pasa por el principio, la mitad y el final del recorrido.
		local control = mid * 2 - (from + to) / 2
		local c0, c1 = (control - from) * (2 / 3), (to - control) * (2 / 3)
		s.a.WorldPosition, s.b.WorldPosition = from, to
		if c0.Magnitude > 0.01 then s.a.WorldAxis = c0.Unit end
		if c1.Magnitude > 0.01 then s.b.WorldAxis = c1.Unit end
		local fade = math.clamp((now - p.impactAt) / life, 0, 1)
		for _, x in s.beams do
			x.beam.Enabled = span > 0.4
			x.beam.CurveSize0, x.beam.CurveSize1 = c0.Magnitude, c1.Magnitude
			local w = width * x.width * (1 - fade * 0.6)
			x.beam.Width0, x.beam.Width1 = w * 0.5, w
			x.beam.Transparency = NumberSequence.new(1 - (1 - x.alpha) * (1 - fade))
		end
	end
end)

---------------------------------------------------------------- pantalla (jugador local)
local screen
local function ensureScreen()
	if screen and screen.cc.Parent and screen.gui.Parent then return screen end
	local cc = Lighting:FindFirstChild("SensacionPantalla") or Instance.new("ColorCorrectionEffect")
	cc.Name, cc.Parent = "SensacionPantalla", Lighting
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "SensacionPantalla", true, false, 50
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local flash = Instance.new("Frame")
	flash.Name, flash.Size, flash.BackgroundTransparency, flash.BorderSizePixel = "Destello", UDim2.fromScale(1, 1), 1, 0
	flash.Parent = gui
	-- Viñeta: cuatro orillas con degradado (sin imágenes).
	local edges = {}
	for i, spec in ipairs({ { UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0), 90 }, { UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0.65), -90 },
		{ UDim2.fromScale(0.3, 1), UDim2.fromScale(0, 0), 0 }, { UDim2.fromScale(0.3, 1), UDim2.fromScale(0.7, 0), 180 } }) do
		local f = Instance.new("Frame")
		f.Name, f.Size, f.Position, f.BorderSizePixel = "Orilla" .. i, spec[1], spec[2], 0
		f.BackgroundColor3, f.BackgroundTransparency = Color3.new(0, 0, 0), 0
		local g = Instance.new("UIGradient")
		g.Rotation = spec[3]
		g.Transparency = NumberSequence.new(1, 1)
		g.Parent = f
		f.Parent = gui
		edges[i] = { frame = f, gradient = g }
	end
	screen = { cc = cc, gui = gui, flash = flash, edges = edges, kind = nil, start = 0, fovApplied = 0 }
	return screen
end

-- Peso del efecto en el tiempo e (0 a 1): entra, se queda y regresa suave.
local function weight(s, e)
	if e < s.In then return e / math.max(s.In, 0.001) end
	e -= s.In
	if e < s.Hold then return 1 end
	local k = math.clamp((e - s.Hold) / math.max(s.Out, 0.001), 0, 1)
	return 1 - k * k * (3 - 2 * k)
end

function FX.Screen(kind)
	local s = Feel.Screen[kind]
	if not s then return end
	local sc = ensureScreen()
	-- Uno más fuerte no se tapa con uno más débil que llegue encima.
	if sc.kind and os.clock() - sc.start < (Feel.Screen[sc.kind].In + Feel.Screen[sc.kind].Hold)
		and math.abs(Feel.Screen[sc.kind].Saturation) > math.abs(s.Saturation) + 0.2 then return end
	sc.kind, sc.start = kind, os.clock()
end

-- Retirar el offset antes de que la cámara base se actualice; evita acumulación cuando no se reescribe.
RunService:BindToRenderStep("RestaurarAnguloPantalla", Enum.RenderPriority.Camera.Value - 2, function()
 if screen and screen.cameraApplied then
  if workspace.CurrentCamera==screen.cameraObject then workspace.CurrentCamera.CFrame *= screen.cameraApplied:Inverse() end
  screen.cameraApplied=nil
 end
end)

RunService:BindToRenderStep("SensacionPantalla", Enum.RenderPriority.Camera.Value + 3, function()
	if not screen then return end
	local sc = screen
	local camera = workspace.CurrentCamera
	local s = sc.kind and Feel.Screen[sc.kind]
	local w = 0
	if s then
		local e = os.clock() - sc.start
		w = weight(s, e)
		if e > s.In + s.Hold + s.Out then sc.kind, s, w = nil, nil, 0 end
	end
	if Input.PreferredInput == Enum.PreferredInput.Touch then w *= Feel.Screen.MobileScale end
	s = s or {}
	sc.cc.Saturation = (s.Saturation or 0) * w
	sc.cc.Contrast = (s.Contrast or 0) * w
	sc.cc.Brightness = (s.Brightness or 0) * w
	sc.cc.TintColor = Color3.new(1, 1, 1):Lerp(s.Tint or Color3.new(1, 1, 1), w)
	sc.cc.Enabled = w > 0.001
	sc.flash.BackgroundColor3 = s.FlashColor or Color3.new(1, 1, 1)
	sc.flash.BackgroundTransparency = 1 - (s.Flash or 0) * math.clamp(w * 2 - 1, 0, 1) -- el destello se va antes
	local vig = (s.Vignette or 0) * w
	for _, edge in ipairs(sc.edges) do
		edge.frame.BackgroundColor3 = s.VignetteColor or Color3.new(0, 0, 0)
		edge.gradient.Transparency = NumberSequence.new(1 - vig, 1)
	end
	-- Acercamiento de la cámara: se quita lo del cuadro anterior y se pone lo nuevo.
	local fov = (s.Fov or 0) * w
	camera.FieldOfView = math.clamp(camera.FieldOfView + sc.fovApplied - fov, 20, 110)
	sc.fovApplied = fov
    local player=Players.LocalPlayer
    if player:GetAttribute("EnPelea") and not player:GetAttribute("IntroCamera") and not player:GetAttribute("CamaraLibreDebug") then
        sc.cameraApplied=CFrame.Angles(rad((s.CameraPitch or 0)*w),0,rad((s.CameraRoll or 0)*w))
        sc.cameraObject=camera
        camera.CFrame *= sc.cameraApplied
    end
end)

return FX
