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

local function makeTrail(glove)
	local half = Feel.Trail.Width / 2
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "EstelaA", "EstelaB"
	a0.Position, a1.Position = Vector3.new(0, half, 0), Vector3.new(0, -half, 0)
	a0.Parent, a1.Parent = glove, glove
	local trail = Instance.new("Trail")
	trail.Name = "EstelaGolpe"
	trail.Attachment0, trail.Attachment1 = a0, a1
	trail.Lifetime = Feel.Trail.Lifetime
	trail.LightEmission = Feel.Trail.LightEmission
	trail.FaceCamera = true
	trail.MinLength = 0.05
	-- Escalones de transparencia (bordes duros, sin degradado): entera, media y fuera.
	local t0 = Feel.Trail.StartTransparency
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, t0), NumberSequenceKeypoint.new(0.5, t0),
		NumberSequenceKeypoint.new(0.501, 0.45), NumberSequenceKeypoint.new(0.8, 0.45), NumberSequenceKeypoint.new(0.801, 1), NumberSequenceKeypoint.new(1, 1) })
	if Feel.Trail.Texture then trail.Texture, trail.TextureMode = Feel.Trail.Texture, Enum.TextureMode.Stretch end
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Enabled = false
	trail.Parent = glove
	return trail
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
	-- Estelas: en el guante si existe, si no en la mano.
	local function gloveOf(side)
		local gloves = character:FindFirstChild("BoxingGloves")
		return gloves and gloves:FindFirstChild(side .. "Glove") or character:FindFirstChild(side .. "Hand")
	end
	body.trails = {}
	function body.trail(side)
		local glove = gloveOf(side)
		if not glove then return nil end
		local t = body.trails[side]
		if not t or t.Parent ~= glove then
			if t then t:Destroy() end
			t = makeTrail(glove)
			body.trails[side] = t
		end
		return t
	end
	-- Golpe actual (lo pasa Boxer.client cada cuadro con los datos del servidor).
	function body.punch(name, start, impactAt, class)
		local old = body.p
		if name and old and old.start == start and old.name == name then
			old.class = class
			return
		end
		body.p = name and { name = name, start = start, impactAt = impactAt, class = class, ghosts = 0 } or nil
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
			-- Trail: encendido cerca del impacto, solo en el guante que pega.
			local lead = math.min(Feel.Trail.LeadSeconds, (p.impactAt - p.start) * 0.6)
			local on = now >= p.impactAt - lead and now <= p.impactAt + Feel.Trail.TailSeconds
			local t = body.trail(m.Hand)
			if t then
				if on and not t.Enabled then
					local color = Feel.Trail.Colors[p.class] or Feel.Trail.Colors.Ligero
					t.Color = ColorSequence.new(color)
				end
				t.Enabled = on
			end
			local other = body.trails[m.Hand == "Right" and "Left" or "Right"]
			if other then other.Enabled = false end
		else
			for _, t in pairs(body.trails) do t.Enabled = false end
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
	character.Destroying:Once(function() bodies[character] = nil end)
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
-- Copias fantasma blancas del brazo que golpea (Config/Feel.lua → Smear), tomadas de la pose ya dibujada
-- (después de la simulación), en el último tramo antes del impacto. Cada copia es la misma pieza sin textura:
-- bordes duros, sin brillo. El guante fantasma se estira un poco hacia atrás del movimiento.
local TweenService = game:GetService("TweenService")
local ghostFolder
local function ghostOf(part, stretchBack)
	local g = Instance.new("Part")
	if part:IsA("MeshPart") then
		g = part:Clone()
		g:ClearAllChildren()
		g.TextureID = ""
	else
		g.Shape = part:IsA("Part") and part.Shape or Enum.PartType.Block
		g.Size = part.Size
	end
	g.Name, g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow, g.Massless = "Smear", true, false, false, false, false, true
	g.Material, g.Color, g.Reflectance = Enum.Material.SmoothPlastic, Feel.Smear.Color, 0
	g.Transparency = Feel.Smear.Transparency
	g.CFrame = part.CFrame
	if stretchBack and stretchBack.Magnitude > 0.05 then
		g.CFrame = part.CFrame - stretchBack * 0.5
	end
	if not ghostFolder or not ghostFolder.Parent then
		ghostFolder = Instance.new("Folder")
		ghostFolder.Name = "SmearBrazos"
		ghostFolder.Parent = workspace
	end
	g.Parent = ghostFolder
	-- Escalón: se queda media vida y luego desaparece rápido (sin desvanecido largo).
	task.delay(Feel.Smear.Life * 0.5, function()
		if g.Parent then TweenService:Create(g, TweenInfo.new(Feel.Smear.Life * 0.5, Enum.EasingStyle.Linear), { Transparency = 1 }):Play() end
	end)
	task.delay(Feel.Smear.Life + 0.05, g.Destroy, g)
end

-- Brazo fantasma: cilindro blanco del hombro al guante. (Las partes del brazo son mallas con huesos:
-- copiadas sin sus huesos salen sin deformar, como cajas; por eso el brazo se dibuja como barra.)
local function armGhost(from, to)
	local span = to - from
	if span.Magnitude < 0.2 then return end
	local g = Instance.new("Part")
	g.Shape = Enum.PartType.Cylinder
	g.Size = Vector3.new(span.Magnitude, 0.42, 0.42)
	g.CFrame = CFrame.lookAt(from + span / 2, to) * CFrame.Angles(0, math.rad(90), 0)
	g.Name, g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow, g.Massless = "Smear", true, false, false, false, false, true
	g.Material, g.Color, g.Transparency = Enum.Material.SmoothPlastic, Feel.Smear.Color, Feel.Smear.Transparency
	if not ghostFolder or not ghostFolder.Parent then
		ghostFolder = Instance.new("Folder")
		ghostFolder.Name = "SmearBrazos"
		ghostFolder.Parent = workspace
	end
	g.Parent = ghostFolder
	local life = Feel.Smear.Life
	task.delay(life * 0.5, function()
		if g.Parent then TweenService:Create(g, TweenInfo.new(life * 0.5), { Transparency = 1 }):Play() end
	end)
	task.delay(life + 0.05, g.Destroy, g)
end

local function spawnGhost(body, side, k, total)
	local character = body.character
	local glove = body.gloveOf(side)
	if not glove then return end
	local shoulder = character:FindFirstChild(side .. "UpperArm")
	if shoulder then armGhost(shoulder.Position, glove.Position) end
	-- Movimiento del guante desde la copia anterior: el fantasma del guante se estira hacia atrás.
	local last = body.lastGhostPos
	local move = last and (glove.Position - last) or Vector3.zero
	body.lastGhostPos = glove.Position
	ghostOf(glove, move)
	if move.Magnitude > 0.15 then
		ghostOf(glove, move * 2) -- copia extra a medio camino: el puño se «estira» con el movimiento
	end
end

RunService.RenderStepped:Connect(function()
	local cfg = Feel.Smear
	if not cfg then return end
	local now = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	for character, body in pairs(bodies) do
		local p = body.p
		local move = p and Feel.Punch.Moves[p.name]
		local spec = p and cfg[p.class or "Ligero"]
		if move and spec and character.Parent and p.ghosts < spec.Ghosts then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - camera.CFrame.Position).Magnitude <= cfg.MaxDistance then
				local window = math.min(cfg.Window, (p.impactAt - p.start) * 0.7)
				local due = p.impactAt - window + window * p.ghosts / spec.Ghosts
				if now >= due and now <= p.impactAt + 0.02 then
					if p.ghosts == 0 then body.lastGhostPos = nil end
					p.ghosts += 1
					spawnGhost(body, move.Hand, p.ghosts, spec.Ghosts)
				elseif now > p.impactAt + 0.02 then
					p.ghosts = spec.Ghosts
				end
			end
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
