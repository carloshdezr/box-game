-- Dibuja la energía de guantes y auras a partir de las recetas de Config/Energia.lua (v5, 2026-12-14). Solo cliente.
--   Energia.Hand(guante, item, celular, antebrazo) -> raíz, paso(t, desdeElGolpe)
--   Energia.Aura(HumanoidRootPart, item, celular) -> raíz, paso(dt)
--   Energia.Flat(vista, item, tipo) -> paso(t): la misma receta en 2D detrás de un ViewportFrame (ahí no se dibujan
--     partículas ni Beams), para la tienda, el inventario y los premios.
-- Todo cuelga de Attachments de la pieza (LockedToPart): se mueve con el guante o el cuerpo. Lo que podría tapar al
-- personaje va detrás (Z negativo) o se coloca a los lados y atrás según dónde está la cámara.
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Cfg = require(script.Parent.Config.Energia)
local T = Cfg.Textures
local Energia = {}
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local V = Vector3.new
local Key = NumberSequenceKeypoint.new
local WHITE = Color3.new(1, 1, 1)

local function shape(alpha) -- aparece rápido, se sostiene y se va
	return NumberSequence.new({ Key(0, 1), Key(0.18, alpha), Key(0.6, alpha), Key(1, 1) })
end

local function emitter(layer, color, rate, parent)
	local sheet = layer[1]
	local play = Cfg.Play[sheet]
	local e = Instance.new("ParticleEmitter")
	e.Name = sheet
	e.Texture = T[sheet]
	if play then
		e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = play == "Once" and Enum.ParticleFlipbookMode.OneShot or Enum.ParticleFlipbookMode.Loop
		e.FlipbookStartRandom = play ~= "Once"
		if play ~= "Once" then e.FlipbookFramerate = NumberRange.new(play == "Pick" and 0 or play) end
	end
	local size, life, speed = layer.Size, layer.Life, layer.Speed or 0
	e.Size = NumberSequence.new(size[1], size[2])
	e.Lifetime = NumberRange.new(life[1], life[2])
	e.Rate = rate
	e.Speed = NumberRange.new(speed * 0.5, speed)
	local spread = layer.Spread or 0
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Acceleration = V(0, layer.Rise or 0, 0)
	local tilt, spin = layer.Tilt, layer.Spin or 0
	if tilt then e.Rotation = NumberRange.new(tilt[1], tilt[2]) end
	e.RotSpeed = sheet == "nebula" and NumberRange.new(spin) or NumberRange.new(-spin, spin)
	e.Orientation = layer.Floor and Enum.ParticleOrientation.VelocityPerpendicular or layer.Up and Enum.ParticleOrientation.FacingCameraWorldUp or Enum.ParticleOrientation.FacingCamera
	e.ZOffset = layer.Z or 0
	e.Color = ColorSequence.new(layer.Color or color)
	-- Las descargas no se desvanecen: prenden y apagan.
	e.Transparency = life[2] < 0.2 and NumberSequence.new(layer.Alpha or 0) or shape(layer.Alpha or 0)
	e.LightInfluence = 0
	e.LightEmission = layer.Light or 1
	e.Brightness = layer.Bright or Cfg.Bright
	e.LockedToPart = true
	e.Parent = parent
	return e
end

local function attachment(parent)
	local a = Instance.new("Attachment")
	a.Parent = parent
	return a
end

local function beam(a, b, texture, color, width, alpha, parent)
	local x = Instance.new("Beam")
	x.Attachment0, x.Attachment1 = a, b
	x.Texture, x.TextureMode, x.TextureLength, x.TextureSpeed = T[texture], Enum.TextureMode.Stretch, 1, 0
	x.Width0, x.Width1 = width, width
	x.Color = ColorSequence.new(color)
	x.Transparency = NumberSequence.new(alpha)
	x.LightEmission, x.LightInfluence, x.Brightness = 1, 0, Cfg.Bright
	x.Segments = 1
	x.FaceCamera = true
	x.Parent = parent
	return x
end

-- Cuadro de luz plano (aro o remolino): un Beam tan ancho como largo, acostado sobre el plano XZ de su Attachment.
local lay = CFrame.Angles(pi / 2, 0, 0) -- el ancho del Beam sigue el eje Y del Attachment: acostado
local function disc(parent, texture, color, alpha)
	local hub = attachment(parent)
	local a, b = attachment(hub), attachment(hub)
	local x = beam(a, b, texture, color, 1, alpha, hub)
	x.FaceCamera = false
	return function(cf, size)
		hub.CFrame = cf
		a.CFrame, b.CFrame = lay + V(-size / 2, 0, 0), lay + V(size / 2, 0, 0)
		x.Width0, x.Width1 = size, size
	end
end

---------------------------------------------------------------- guante
-- Borde grueso de luz: copia neón del guante un poco más grande, puesta detrás de él vista desde la cámara. El guante
-- tapa el centro y solo asoma la orilla. Va fuera del personaje para que su contorno negro no la rodee.
local shells
local function shell(g, color, scale)
	local s = g:Clone()
	s:ClearAllChildren()
	for _, tag in s:GetTags() do s:RemoveTag(tag) end
	s.Name, s.Anchored, s.Massless, s.CastShadow = "BordeLuz", false, true, false
	s.CanCollide, s.CanQuery, s.CanTouch = false, false, false
	if s:IsA("MeshPart") then s.TextureID = "" end
	s.Material, s.Color, s.Transparency = Enum.Material.Neon, color, 0
	s.Size = g.Size * Cfg.Rim.Scale
	if not shells or not shells.Parent then
		shells = Instance.new("Folder")
		shells.Name = "BordesLuz"
		shells.Parent = workspace
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.Parent = g, s, s
	s.CFrame = g.CFrame
	s.Parent = shells
	return s, function(toEye)
		weld.C0 = CFrame.new(g.CFrame:VectorToObjectSpace(-toEye * Cfg.Rim.Back * scale))
	end
end

function Energia.Hand(g, item, mobile, arm)
	local spec = Cfg.Gloves[item.Id] or Cfg.Gloves.basicos
	local color = spec.Color
	local root = attachment(g)
	root.Name, root.Archivable = "Energia", false
	local scale = g.Size.Z / 1.3194
	local k = mobile and Cfg.MobileRate or 1
	-- En el guante de malla los nudillos miran a +Z y el antebrazo queda hacia -Z.
	local spots = { puno = attachment(root), muneca = attachment(root), brazo = attachment(root) }
	local lifts = {}
	for _, layer in spec.Layers do
		local at = attachment(spots[layer.At])
		emitter(layer, color, layer.Rate * k, at)
		table.insert(lifts, { at = at, h = layer.Up and layer.Size[1] * 0.95 or 0, jitter = layer.At == "brazo" and 0.55 or 0.3, next = 0 })
	end
	if spec.Halo then
		emitter({ "halo", Size = { spec.Halo[1], spec.Halo[1] }, Life = { 1, 1 }, Z = -1, Alpha = spec.Halo[2] }, color, 2.5, spots.muneca)
		-- Segundo resplandor, más chico y fuerte, detrás del antebrazo: hace de orilla de luz del brazo.
		emitter({ "halo", Size = { spec.Halo[1] * 0.42, spec.Halo[1] * 0.42 }, Life = { 1, 1 }, Z = -0.8, Alpha = spec.Halo[2] - 0.2 }, color, 2.5, spots.brazo)
	end
	local moveShell
	if spec.Rim then
		local rim = Instance.new("Highlight")
		rim.Adornee, rim.OutlineColor = g, color:Lerp(WHITE, 0.55)
		rim.FillTransparency, rim.OutlineTransparency, rim.DepthMode = 1, 0, Enum.HighlightDepthMode.Occluded
		rim.Parent = root
		if arm then
			local edge = rim:Clone()
			edge.Adornee, edge.Parent = arm, root
		end
		local part
		part, moveShell = shell(g, color:Lerp(WHITE, Cfg.Rim.White), scale)
		root.Destroying:Once(function() part:Destroy() end)
	end
	local ribbons = {}
	local rb = spec.Ribbon
	if rb then
		for i = 1, (mobile and math.max(1, rb.Count - 1) or rb.Count) do
			local a, b = attachment(root), attachment(root)
			local x = beam(a, b, "trazo", rb.Color or color, rb.Width * scale, rb.Alpha, root)
			x.Segments = mobile and 10 or 18
			ribbons[i] = { a = a, b = b, beam = x, phase = i / rb.Count, cycle = -1 }
		end
	end
	local rings = {}
	if spec.Ring then
		for i = 1, spec.Ring.Count do rings[i] = disc(root, "anillo", color, 0.05) end
	end
	local burst = spec.Burst
	local dark = burst[1] == "sombra"
	local burstEmitter = emitter({ burst[1], Size = { burst[3], burst[3] * 0.5 }, Life = { burst[5] * 0.7, burst[5] }, Speed = burst[4],
		Spread = 180, Tilt = { 0, 360 }, Light = dark and 0 or 1, Bright = dark and 1 or nil }, color, 0, root)
	local rng = Random.new()
	local lastHit = math.huge
	local function step(t, sinceHit)
		local elbow = arm and arm.Parent and g.CFrame:PointToObjectSpace(arm.Position) or V(0, 0, -1.24 * scale)
		local up = g.CFrame:VectorToObjectSpace(Vector3.yAxis)
		local along = elbow.Magnitude > 0.05 and elbow.Unit or -Vector3.zAxis
		spots.puno.Position, spots.muneca.Position, spots.brazo.Position = V(0, 0, 0.15 * scale), elbow * 0.35, elbow * 0.62
		for _, l in lifts do
			-- Cada partícula nace en otro punto de la pieza.
			if t >= l.next then
				l.next = t + 0.12
				l.off = rng:NextUnitVector() * l.jitter * 0.55 * scale + along * rng:NextNumber(-l.jitter, l.jitter) * scale
			end
			l.at.Position = l.off + up * l.h * scale
		end
		if moveShell then moveShell((workspace.CurrentCamera.CFrame.Position - g.Position).Unit) end
		-- Listones: nacen en el guante, salen hacia afuera del cuerpo y suben en curva por el antebrazo. Se trazan en el
		-- plano de la cámara (de canto se verían como una mancha) y cada ciclo cambia la forma.
		if rb then
			local camera = workspace.CurrentCamera
			local toEye = (camera.CFrame.Position - g.Position).Unit
			local right = camera.CFrame.RightVector
			local body = arm and arm.Parent and arm.Parent:FindFirstChild("HumanoidRootPart")
			local outward = body and (g.Position - body.Position):Dot(right) < 0 and -1 or 1
			local arm3 = g.CFrame:VectorToWorldSpace(along)
			local alongW = arm3 - toEye * arm3:Dot(toEye) * 0.85
			alongW = alongW.Magnitude > 0.1 and alongW.Unit or Vector3.yAxis
			local side = alongW:Cross(toEye).Unit
			if side:Dot(right) * outward < 0 then side = -side end
			local rate = 0.55 + math.abs(rb.Speed) * 0.3
			for _, r in ribbons do
				local x = t * rate + r.phase
				local cycle, u = math.floor(x), x % 1
				if cycle ~= r.cycle then
					r.cycle = cycle
					r.start, r.reach, r.bulge, r.hook = rng:NextNumber(-0.45, 0.25), rng:NextNumber(1.1, 2), rng:NextNumber(0.75, 1.25), rng:NextNumber(-0.5, 1)
					r.s = rng:NextNumber() < 0.78 and 1 or -1 -- casi siempre por fuera, lejos del cuerpo
				end
				local sideR = side * r.s
				local p = alongW * (r.start + u * 0.25) + sideR * 0.28 - toEye * (r.s > 0 and 0.35 or 1.3) -- por dentro pasa detrás del cuerpo
				local q = p + alongW * r.reach + sideR * (0.35 + 0.35 * r.hook)
				local a0 = (sideR - alongW * 0.35).Unit
				local a1 = (alongW * 0.5 - sideR * r.hook).Unit
				r.a.Position = g.CFrame:VectorToObjectSpace(p * scale)
				r.b.Position = g.CFrame:VectorToObjectSpace(q * scale)
				r.a.Axis, r.b.Axis = g.CFrame:VectorToObjectSpace(a0), g.CFrame:VectorToObjectSpace(a1)
				r.beam.CurveSize0, r.beam.CurveSize1 = rb.Bulge * r.bulge * scale, rb.Bulge * 0.8 * scale
				local show = math.clamp(math.min(u * 5, (1 - u) * 3), 0, 1)
				r.beam.Transparency = NumberSequence.new(1 - (1 - rb.Alpha) * show)
				r.beam.Width0 = rb.Width * scale * (0.5 + 0.5 * show)
				r.beam.Width1 = r.beam.Width0
			end
		end
		for i, ring in rings do
			local s = spec.Ring
			local u = sin(t * s.Speed + (i - 1) * pi)
			ring(CFrame.new(along * (0.42 + u * s.Travel) * scale) * CFrame.Angles(pi / 2 + 0.12 * u, 0, 0) * CFrame.Angles(0, t * 1.5, 0), s.Size * scale)
		end
		if sinceHit and sinceHit >= 0 and sinceHit < lastHit and sinceHit < 0.15 then
			burstEmitter:Emit(mobile and math.ceil(burst[2] * 0.6) or burst[2])
		end
		lastHit = sinceHit or math.huge
	end
	step(0)
	return root, step
end

---------------------------------------------------------------- aura
function Energia.Aura(hrp, item, mobile)
	local spec = Cfg.Auras[item.Effect] or Cfg.Auras.White
	local color = spec.Color
	local base = attachment(hrp)
	base.Name, base.Archivable = "EnergiaAura", false
	local k = mobile and Cfg.MobileRate or 1
	local light = spec.RingColor or color
	local ring = disc(base, spec.Ring[1], light, spec.Ring[4])
	local crown = spec.Crown and disc(base, "anillo", color, 0)
	-- Anclas: a los lados y atrás (siguen a la cámara), seis en el piso y una en el pecho.
	local anchors = { lados = {}, atras = {}, suelo = {}, cuerpo = { attachment(base) } }
	local moving = {}
	for name, spec2 in { lados = { 1.55, 78, -78, 112, -112 }, atras = { 1.15, 150, -150, 180 } } do
		for i = 2, #spec2 do
			local at = attachment(base)
			table.insert(anchors[name], at)
			table.insert(moving, { at = at, a = rad(spec2[i]), r = spec2[1] })
		end
	end
	for i = 1, 6 do
		anchors.suelo[i] = attachment(base)
		anchors.suelo[i].Position = V(cos(i * pi / 3) * 1.75, 0.1, sin(i * pi / 3) * 1.75)
	end
	anchors.cuerpo[1].Position = V(0, 3, 0)
	local lifts = {}
	for _, layer in spec.Layers do
		local group = anchors[layer.At]
		for _, x in group do
			local at = attachment(x)
			emitter(layer, color, layer.Rate * k / #group, at)
			-- Llamas: la base de la hoja toca el piso. Lo demás flota y se reparte a lo alto del cuerpo.
			local grounded = layer.At == "suelo" or layer.At == "cuerpo"
			table.insert(lifts, { at = at, h = layer.Up and layer.Size[2] * (layer.Lift or 0.9) or layer.At == "suelo" and 0.2 or 0,
				free = not layer.Up and not grounded, wide = grounded and 0.5 or 0.35, next = 0 })
		end
	end
	if spec.Dust then
		for i = 1, 6, mobile and 2 or 1 do
			emitter({ "halo", Size = { 1.4, 2.8 }, Life = { 0.7, 1.2 }, Speed = 0.05, Floor = true, Alpha = spec.Dust }, light, mobile and 1.2 or 2, anchors.suelo[i])
		end
	end
	local streaks = {}
	local st = spec.Streaks
	if st then
		local n = mobile and math.max(2, st.Count - 2) or st.Count
		for i = 1, n do
			local a, b = attachment(base), attachment(base)
			local x = beam(a, b, "hebras", st.Color or color, st.Width, 0, base)
			x.Transparency = NumberSequence.new({ Key(0, 0.5), Key(0.2, st.Alpha), Key(0.55, st.Alpha + 0.15), Key(1, 1) })
			x.TextureSpeed = st.Speed * (0.8 + 0.4 * ((i * 0.618) % 1))
			x.Width1 = st.Width * 1.25
			-- De 62° a 298° respecto a la cámara: nunca enfrente del cuerpo.
			streaks[i] = { a = a, b = b, ang = rad(62 + 236 * (i - 1) / (n - 1)), h = st.Height * (0.78 + 0.22 * sin(i * 2.4)) }
		end
	end
	local ribbons = {}
	local rb = spec.Ribbon
	if rb then
		for i = 1, (mobile and math.max(2, rb.Count - 2) or rb.Count) do
			local a, b = attachment(base), attachment(base)
			local x = beam(a, b, "trazo", rb.Color or color, rb.Width, 1, base)
			x.Segments = mobile and 12 or 20
			ribbons[i] = { a = a, b = b, beam = x, side = i % 2 == 0 and 1 or -1, phase = i / rb.Count, cycle = -1 }
		end
	end
	local rng = Random.new()
	local t, acc, hum = rng:NextNumber(0, 10), 1, hrp.Parent:FindFirstChildOfClass("Humanoid")
	local hz = Cfg.StepHz[mobile and 2 or 1]
	local function step(dt)
		t += dt
		acc += dt
		if acc < 1 / hz - 0.002 then return end
		acc = 0
		local floor = (hum and hum.HipHeight or 2) + hrp.Size.Y * 0.5
		base.CFrame = CFrame.new(0, -floor, 0)
		local camera = workspace.CurrentCamera
		local eye = camera and hrp.CFrame:PointToObjectSpace(camera.CFrame.Position) or -Vector3.zAxis
		local face = math.atan2(eye.Z, eye.X)
		local function at(angle, r, h) return V(cos(face + angle) * r, h, sin(face + angle) * r) end
		ring(CFrame.new(0, 0.07, 0) * CFrame.Angles(0, t * rad(spec.Ring[3]), 0), spec.Ring[2] * 2 * (1 + 0.025 * sin(t * 5)))
		if crown then crown(CFrame.new(0, floor + spec.Crown[2] - 0.6 + 0.05 * sin(t * 2), 0) * CFrame.Angles(0.1, t, 0), spec.Crown[1] * 2) end
		for _, m in moving do m.at.Position = at(m.a, m.r, 0) end
		for _, l in lifts do
			if t >= l.next then
				l.next = t + rng:NextNumber(0.1, 0.2)
				local a, r = rng:NextNumber(0, 2 * pi), rng:NextNumber(0, l.wide)
				l.at.Position = V(cos(a) * r, l.free and rng:NextNumber(0.6, 5.2) or l.h, sin(a) * r)
			end
		end
		for _, s in streaks do
			local a = s.ang + 0.12 * sin(t * 0.7 + s.ang)
			s.a.Position, s.b.Position = at(a, 1.7, 0.05), at(a, 1.95, s.h)
		end
		-- Remolinos, trazados según la cámara (de canto se verían como una mancha). Normales: arcos grandes a los
		-- costados, ( ), que nacen junto a los pies y suben hasta el hombro o más. Flat (viento): arcos acostados, por
		-- enfrente solo a la altura de las piernas y por atrás a cualquier altura.
		local rx, rz = -sin(face), cos(face) -- derecha de la cámara en el piso
		local function plane(x, y, depth) return V(rx * x - cos(face) * depth, y, rz * x - sin(face) * depth) end
		for i, r in ribbons do
			local x = t / rb.Rise + r.phase
			local cycle, u = math.floor(x), x % 1
			if cycle ~= r.cycle then
				r.cycle = cycle
				r.x0, r.x1 = rng:NextNumber(0.7, 1.7), rng:NextNumber(0.9, 2.1)
				r.y0, r.h = rng:NextNumber(0.1, 1.5), rng:NextNumber(2.4, 4.3)
				r.bulge, r.depth, r.lean = rng:NextNumber(0.8, 1.5), rng:NextNumber(-0.3, 1.2), rng:NextNumber(-0.7, 0.9)
			end
			if rb.Flat then
				local front = r.side > 0
				local mid = (front and 0 or pi) + (u - 0.5) * 1.6
				local half, radius = rad(62), rb.Radius * (0.85 + 0.3 * r.bulge / 1.5)
				local y = front and 0.15 + r.y0 * 0.75 or 0.4 + r.h * 0.8
				r.a.Position, r.b.Position = at(mid - half, radius, y), at(mid + half, radius, y + 0.5 * r.lean)
				r.a.Axis, r.b.Axis = V(-sin(face + mid - half), 0, cos(face + mid - half)), V(-sin(face + mid + half), 0, cos(face + mid + half))
				local bend = 4 / 3 * math.tan(half / 2) * radius
				r.beam.CurveSize0, r.beam.CurveSize1 = bend, bend
			else
				local s, grow = r.side, rb.Radius / 2.1
				r.a.Position = plane(s * r.x0 * grow, r.y0 + u * 0.7, r.depth - 0.5)
				r.b.Position = plane(s * r.x1 * grow, r.y0 + r.h + u * 1.1, r.depth)
				r.a.Axis = plane(s * 0.9, 0.45, 0).Unit
				r.b.Axis = plane(-s * r.lean, 0.8, 0).Unit
				r.beam.CurveSize0, r.beam.CurveSize1 = rb.Radius * r.bulge, r.h * 0.45
			end
			local fade = math.clamp(math.min(u * 5, (1 - u) * 3), 0, 1)
			r.beam.Transparency = NumberSequence.new(1 - (1 - rb.Alpha) * fade)
			r.beam.Width0 = rb.Width * (0.55 + 0.45 * fade)
			r.beam.Width1 = r.beam.Width0
		end
	end
	return base, step
end

---------------------------------------------------------------- 2D para la interfaz
local function image(parent, texture, color, z)
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency, i.Image, i.ImageColor3 = 1, T[texture], color
	i.AnchorPoint, i.ZIndex = Vector2.new(0.5, 0.5), z or 1
	i.Parent = parent
	return i
end
-- Dos capas: color fuerte y núcleo claro semitransparente (la interfaz no suma luz).
local function pair(parent, texture, color, dark)
	local a = image(parent, texture, color, 1)
	local b = image(parent, texture, color:Lerp(WHITE, dark and 0.12 or 0.72), 2)
	b.ImageTransparency = 0.45
	return { a, b }
end
local function frameOf(p, n, flip) -- cuadro n (0-15) de una hoja 4x4
	for _, i in p do
		i.ImageRectSize = Vector2.new(flip and -256 or 256, 256)
		i.ImageRectOffset = Vector2.new(n % 4 * 256 + (flip and 256 or 0), math.floor(n / 4) * 256)
	end
end
local function place(p, x, y, w, h, rot)
	for _, i in p do
		i.Position, i.Size, i.Rotation = UDim2.fromScale(x, y), UDim2.fromScale(w, h), rot or 0
	end
end
local function fade(p, v)
	p[1].ImageTransparency, p[2].ImageTransparency = v, 0.45 + 0.55 * v
end
local TALL = { llama = true, sombra = true, rayo = true }
local SIZE = { esquirla = 0.07, pluma = 0.13, voluta = 0.4 }

function Energia.Flat(view, item, kind)
	local aura = kind == "Aura"
	local spec = aura and (Cfg.Auras[item.Effect] or Cfg.Auras.White) or not aura and (Cfg.Gloves[item.Id] or Cfg.Gloves.basicos)
	-- Marco hermano del ViewportFrame, una capa atrás; copia su posición y tamaño.
	local back = Instance.new("Frame")
	back.Name, back.BackgroundTransparency = "Energia2D", 1
	for _, prop in { "Position", "Size", "AnchorPoint", "Visible", "ZIndex" } do
		local function sync() back[prop] = prop == "ZIndex" and view.ZIndex - 1 or view[prop] end
		sync()
		view:GetPropertyChangedSignal(prop):Connect(sync)
	end
	back.Parent = view.Parent
	view.Destroying:Once(function() back:Destroy() end)
	local stage = Instance.new("Frame")
	stage.BackgroundTransparency, stage.AnchorPoint = 1, Vector2.new(0.5, 0.5)
	stage.Position, stage.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	Instance.new("UIAspectRatioConstraint").Parent = stage -- el dibujo no se estira con el marco
	stage.Parent = back
	local parts, ribbons = {}, {}
	for c, p in aura and { { 0.5, 0.5 } } or { { 0.3, 0.5 }, { 0.7, 0.5 } } do
		local glow = image(stage, "halo", spec.RingColor or spec.Color, 0)
		glow.ImageTransparency, glow.Position = 0.55, UDim2.fromScale(p[1], p[2])
		glow.Size = aura and UDim2.fromScale(1, 1.15) or UDim2.fromScale(0.72, 0.9)
		for j, layer in spec.Layers do
			local sheet = layer[1]
			local n = TALL[sheet] and (aura and 3 or 2) or sheet == "nebula" and 1 or aura and 6 or 3
			for i = 1, n do
				table.insert(parts, { pair = pair(stage, sheet, layer.Color or spec.Color, layer.Light == 0), sheet = sheet, layer = layer, i = i,
					side = n > 1 and (i - 1) / (n - 1) - 0.5 or 0, c = p, seed = (i * 0.618 + j * 0.37 + c * 0.21) % 1 })
			end
		end
		if spec.Ribbon then
			for i = 1, math.min(3, spec.Ribbon.Count) do
				table.insert(ribbons, { pair = pair(stage, "voluta", spec.Ribbon.Color or spec.Color), i = i, c = p, flip = (i + c) % 2 == 0 })
			end
		end
	end
	if aura then
		place(pair(stage, spec.Ring[1], spec.RingColor or spec.Color), 0.5, 0.88, 0.9, 0.26)
	end
	return function(t)
		for _, x in parts do
			local layer, sheet, seed = x.layer, x.sheet, x.seed
			local u = (t / (layer.Life[2] * 1.6) + seed) % 1
			local px, py = x.c[1], x.c[2]
			local play = Cfg.Play[sheet]
			if play == "Once" then frameOf(x.pair, math.floor(u * 16))
			elseif play == "Pick" then frameOf(x.pair, math.floor(seed * 97 + (sheet == "rayo" and t * 14 or 0)) % 16)
			elseif play then frameOf(x.pair, math.floor(t * play + seed * 16) % 16) end
			if sheet == "nebula" then
				place(x.pair, px, py, aura and 1 or 0.62, aura and 1 or 0.62, t * 30)
			elseif TALL[sheet] then
				place(x.pair, px + x.side * (aura and 0.66 or 0.2), aura and (x.i == 2 and 0.5 or 0.56) or py - 0.12, aura and 0.62 or 0.46, aura and 0.86 or 0.66)
				fade(x.pair, layer.Alpha or 0)
			elseif sheet == "cristal" and aura then
				place(x.pair, px + x.side * 0.84, 0.82, 0.3, 0.3 * (0.6 + 0.4 * sin(u * pi)), x.side * 24)
				fade(x.pair, 1 - sin(u * pi))
			else
				local a, r = seed * 2 * pi + x.i, aura and 0.40 or 0.22
				local drift = (layer.Rise or 0) >= 0 and -0.22 or 0.22
				local s = SIZE[sheet] or 0.2
				place(x.pair, px + cos(a) * r, py + sin(a) * r * 0.9 + drift * (u - 0.5), s, s, sheet == "voluta" and seed * 360 or (seed - 0.5) * 60 + (layer.Spin or 0) * u)
				fade(x.pair, 1 - sin(u * pi))
			end
		end
		for _, r in ribbons do
			local u = (t * 0.7 + r.i / 3) % 1
			frameOf(r.pair, math.floor(u * 14), r.flip)
			local s = aura and 0.62 or 0.5
			place(r.pair, r.c[1] + (r.flip and -1 or 1) * (aura and 0.2 or 0.06), r.c[2] + (aura and 0.12 - 0.12 * r.i or 0), s, s, aura and 0 or r.i * 50)
		end
	end
end

-- Precarga: sin esto la primera aura aparece sin dibujo.
if RunService:IsClient() then
	task.spawn(function()
		local list = {}
		for _, id in T do
			local d = Instance.new("Decal")
			d.Texture = id
			table.insert(list, d)
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end)
end
return Energia
