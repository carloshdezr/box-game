-- Dibuja la energía de los cosméticos a partir de las recetas de Config/Energia.lua (v6, 2026-12-15). Solo cliente.
--   Energia.Hand(guante, item, celular, antebrazo) -> raíz, paso(t, desdeElGolpe)
--   Energia.Aura(HumanoidRootPart, item, celular, { Spec = receta }) -> raíz, paso(dt)
--   Energia.Ignite(guantes, item): encendido de los guantes Míticos al entrar al ring.
--   Energia.Play(pasos, { Pos, Ground, Dir, Root, Scale, Mobile, Life }): efectos de una sola vez en el mundo
--     (impactos, entradas, festejos y remates).
--   Energia.Impact(punto, atacante, tipo, rival): el impacto propio del guante, con su sonido si es Mítico.
--   Energia.Flat(vista, item, tipo) -> paso(t): la misma receta en 2D detrás de un ViewportFrame (ahí no se dibujan
--     partículas ni Beams), para la tienda, el inventario y los premios.
-- Todo cuelga de Attachments de la pieza (LockedToPart): se mueve con el guante o el cuerpo. Lo que podría tapar al
-- personaje va detrás (Z negativo) o se coloca a los lados y atrás según dónde está la cámara. Los cordones (Coil) son
-- hélices de verdad en 3D: pasan por delante y por detrás del brazo o del cuerpo sin atravesarlo.
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Cfg = require(script.Parent.Config.Energia)
local Cosmetics = require(script.Parent.Config.Cosmetics)
local Audio = require(script.Parent.PresentationAudio)
local T = Cfg.Textures
local Energia = {}
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local V = Vector3.new
local Key = NumberSequenceKeypoint.new
local WHITE = Color3.new(1, 1, 1)

local function shape(alpha) -- aparece rápido, se sostiene y se va
	return NumberSequence.new({ Key(0, 1), Key(0.18, alpha), Key(0.6, alpha), Key(1, 1) })
end

local function punch(alpha) -- de una sola vez: entra de golpe y se apaga al final
	return NumberSequence.new({ Key(0, alpha), Key(0.5, alpha), Key(1, 1) })
end

local function emitter(layer, color, rate, parent, once)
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
	-- Las ondas y figuras de una vez se abren rápido y frenan.
	e.Size = once and size[2] > size[1] and NumberSequence.new({ Key(0, size[1]), Key(0.35, size[1] + (size[2] - size[1]) * 0.78), Key(1, size[2]) })
		or NumberSequence.new(size[1], size[2])
	if layer.Squash then e.Squash = NumberSequence.new(layer.Squash) end
	e.Lifetime = NumberRange.new(life[1], life[2])
	e.Rate = rate
	e.Speed = NumberRange.new(speed * 0.5, speed)
	local spread = layer.Spread or 0
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Acceleration = V(0, layer.Rise or 0, 0)
	local tilt, spin = layer.Tilt, layer.Spin or 0
	if tilt then e.Rotation = NumberRange.new(tilt[1], tilt[2]) end
	e.RotSpeed = (sheet == "nebula" or once) and NumberRange.new(spin) or NumberRange.new(-spin, spin)
	e.Orientation = layer.Floor and Enum.ParticleOrientation.VelocityPerpendicular or layer.Radial and Enum.ParticleOrientation.VelocityParallel or layer.Up and Enum.ParticleOrientation.FacingCameraWorldUp or Enum.ParticleOrientation.FacingCamera
	e.ZOffset = layer.Z or 0
	e.Color = ColorSequence.new(layer.Color or color)
	-- Las descargas no se desvanecen: prenden y apagan.
	e.Transparency = life[2] < 0.2 and NumberSequence.new(layer.Alpha or 0) or (once and punch or shape)(layer.Alpha or 0)
	e.LightInfluence = 0
	e.LightEmission = 1
	e.Brightness = layer.Bright or Cfg.Bright
	e.LockedToPart = not once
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

-- Hélice alrededor del eje Y de un Attachment propio: tramos de un quinto de vuelta, cada uno una curva exacta. Para
-- girarla basta con girar ese Attachment. path(s) da la posición de 0 (cola) a 1 (cabeza).
local function helix(parent, c, color, width0, width1, turns, path, segments)
	local hub = attachment(parent)
	local n = math.max(2, math.ceil(turns * 5)) * (c.Fine or 1)
	local joints, pieces = {}, {}
	for i = 0, n do
		local s = i / n
		local a = attachment(hub)
		local d = (path(s + 0.002) - path(s - 0.002)) / 0.004
		a.Position, a.Axis = path(s), d.Unit
		joints[i] = { at = a, bend = d.Magnitude / n / 3 }
	end
	for i = 1, n do
		local s0, s1 = (i - 1) / n, i / n
		local x = beam(joints[i - 1].at, joints[i].at, c.Tex, color, 1, 0, hub)
		x.Segments, x.LightEmission = segments, c.Solid or 1
		x.Brightness, x.TextureLength = c.Bright or Cfg.Bright, 1 / (c.Fine or 1) -- Fine: más tramos, cada uno con su parte de la hoja
		x.CurveSize0, x.CurveSize1 = joints[i - 1].bend, joints[i].bend
		x.Width0, x.Width1 = width0 + (width1 - width0) * s0, width0 + (width1 - width0) * s1
		if i == 1 then x.Transparency = NumberSequence.new(1, c.Alpha or 0)
		elseif i == n then x.Transparency = NumberSequence.new(c.Alpha or 0, 1) -- se afina en punta o entra en la cabeza
		else x.Transparency = NumberSequence.new(c.Alpha or 0) end
		pieces[i] = { beam = x, mid = path((s0 + s1) / 2), first = i == 1, last = i == n }
	end
	return hub, joints[n].at, pieces
end
-- Cabeza de dragón entre dos Attachments (cuello y hocico). Dos hojas en espejo: se prende la que queda derecha.
local function dragonHead(a, b, size, color, parent)
	local right, left = beam(a, b, "cabeza", color, size, 0, parent), beam(a, b, "cabeza_espejo", color, size, 0, parent)
	for _, x in { right, left } do x.ZOffset, x.LightEmission = 0.3, 0.6 end -- con algo de cuerpo: se lee también sobre fondos claros
	return function()
		local d = b.WorldPosition - a.WorldPosition
		local toRight = d:Dot(workspace.CurrentCamera.CFrame.RightVector) >= 0
		right.Enabled, left.Enabled = toRight, not toRight
	end, right, left
end

---------------------------------------------------------------- guante
-- Borde grueso de luz: copia neón del guante un poco más grande, puesta detrás de él vista desde la cámara. El guante
-- tapa el centro y solo asoma la orilla. Va fuera del personaje para que su contorno negro no la rodee.
local shells
local function shell(g, color, scale, grow)
	local s = g:Clone()
	s:ClearAllChildren()
	for _, tag in s:GetTags() do s:RemoveTag(tag) end
	s.Name, s.Anchored, s.Massless, s.CastShadow = "BordeLuz", false, true, false
	s.CanCollide, s.CanQuery, s.CanTouch = false, false, false
	if s:IsA("MeshPart") then s.TextureID = "" end
	s.Material, s.Color, s.Transparency = Enum.Material.Neon, color, 0
	s.Size = g.Size * (grow or Cfg.Rim.Scale)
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
	if not (spec.Layers or spec.Halo) then return nil end -- Común: sin efectos
	local color = spec.Color
	local root = attachment(g)
	root.Name, root.Archivable = "Energia", false
	local scale = g.Size.Z / 1.3194
	local k = mobile and Cfg.MobileRate or 1
	-- En el guante de malla los nudillos miran a +Z y el antebrazo queda hacia -Z.
	local spots = { puno = attachment(root), muneca = attachment(root), brazo = attachment(root) }
	local lifts = {}
	for _, layer in spec.Layers or {} do
		local at = attachment(spots[layer.At])
		emitter(layer, color, layer.Rate * k, at)
		table.insert(lifts, { at = at, h = layer.Up and layer.Size[1] * 0.95 or 0, jitter = layer.At == "brazo" and 0.55 or 0.3, next = 0 })
	end
	if spec.Halo then
		emitter({ "halo", Size = { spec.Halo[1], spec.Halo[1] }, Life = { 1, 1 }, Z = -1, Alpha = spec.Halo[2] }, color, 2.5, spots.muneca)
		-- Segundo resplandor, más chico y fuerte, detrás del antebrazo: hace de orilla de luz del brazo.
		emitter({ "halo", Size = { spec.Halo[1] * 0.42, spec.Halo[1] * 0.42 }, Life = { 1, 1 }, Z = -0.8, Alpha = spec.Halo[2] - 0.2 }, color, 2.5, spots.brazo)
	end
	local moveShell = {}
	if spec.Rim then
		local rim = Instance.new("Highlight")
		rim.Adornee, rim.OutlineColor = g, color:Lerp(WHITE, 0.55)
		rim.FillTransparency, rim.OutlineTransparency, rim.DepthMode = 1, 0, Enum.HighlightDepthMode.Occluded
		rim.Parent = root
		if arm and spec.Rim ~= "guante" then
			local edge = rim:Clone()
			edge.Adornee, edge.Parent = arm, root
		end
		local glow = color:Lerp(WHITE, Cfg.Rim.White)
		local part
		part, moveShell[1] = shell(g, glow, scale, spec.Rim == "guante" and Cfg.Rim.Thin)
		local sleeve
		if arm and spec.Rim ~= "guante" then sleeve, moveShell[2] = shell(arm, glow, scale, Cfg.Rim.Arm) end
		root.Destroying:Once(function() part:Destroy() if sleeve then sleeve:Destroy() end end)
	end
	-- Cordones que rodean el antebrazo y el guante. El eje Y de cada hélice va del codo al puño.
	local coils = {}
	local cl = spec.Coil
	if cl then
		local strands = mobile and math.max(1, cl.Strands - 1) or cl.Strands
		for i = 1, strands do
			local phase = (i - 1) / strands * 2 * pi
			local from, to = -1.35, 0.42
			local function path(x)
				-- Pegado al antebrazo en el codo, se abre para librar el guante y se cierra sobre los nudillos.
				local r = cl.Radius * (0.72 + 0.28 * sin(pi * math.clamp(x * 1.15, 0, 1) ^ 1.6))
				local a = x * cl.Turns * 2 * pi + phase
				return V(cos(a) * r, from + (to - from) * x, sin(a) * r) * scale
			end
			local hub = helix(root, cl, cl.Color or color, cl.Width[1] * scale, cl.Width[2] * scale, cl.Turns, path, mobile and 5 or 8)
			coils[i] = hub
		end
	end
	-- Cabeza de dragón que asoma de la muñeca hacia afuera.
	local head
	if spec.Head then
		local a, b = attachment(root), attachment(root)
		head = { a = a, b = b, size = spec.Head * scale, turn = dragonHead(a, b, spec.Head * scale, (cl and cl.Color) or color, root) }
	end
	local wing
	if spec.Wing then
		local a, b = attachment(root), attachment(root)
		local size = spec.Wing * scale
		wing = { a = a, b = b, size = size, beam = beam(a, b, "ala", color, size, 0.05, root) }
	end
	-- Volutas: pinceladas curvas que nacen en la orilla del guante y se enroscan hacia afuera (referencia de plasma).
	local curls, cu = {}, spec.Curl
	if cu then
		for i = 1, mobile and math.max(1, cu.Count - 1) or cu.Count do
			local a, b = attachment(root), attachment(root)
			local x = beam(a, b, "trazo", cu.Color or color, cu.Width, 1, root)
			x.Segments, x.ZOffset, x.Brightness = mobile and 8 or 14, -0.1, 1.1
			curls[i] = { a = a, b = b, beam = x, cycle = -1 }
		end
	end
	local rings = {}
	if spec.Ring then
		for i = 1, spec.Ring.Count do rings[i] = disc(root, spec.Ring.Tex or "anillo", spec.Ring.Color or color, 0.05) end
	end
	local burst = spec.Burst
	local burstEmitter = burst and emitter({ burst[1], Size = { burst[3], burst[3] * 0.5 }, Life = { burst[5] * 0.7, burst[5] }, Speed = burst[4],
		Spread = 180, Tilt = { 0, 360 } }, color, 0, root)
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
		local camera = workspace.CurrentCamera.CFrame
		local toEye = (camera.Position - g.Position).Unit
		if curls[1] or head then
			-- Lado de afuera: el que se aleja del cuerpo en pantalla. Las volutas nunca van hacia el torso.
			local torso = arm and arm.Parent and arm.Parent:FindFirstChild("HumanoidRootPart")
			local across = torso and (g.Position - torso.Position):Dot(camera.RightVector) or 1
			local out = camera.RightVector * (across < 0 and -1 or 1)
			out = (out - toEye * out:Dot(toEye)).Unit
			local high = toEye:Cross(out).Unit
			if high.Y < 0 then high = -high end
			local armW = g.CFrame:VectorToWorldSpace(along)
			if head then
				local d = (out * 0.82 + high * (0.5 + 0.1 * sin(t * 2.2))).Unit
				local neck = armW * (0.42 + 0.05 * sin(t * 1.7)) * scale + out * 0.22 * scale + high * 0.1 * scale - toEye * 0.1 * scale
				head.a.Position, head.b.Position = g.CFrame:VectorToObjectSpace(neck), g.CFrame:VectorToObjectSpace(neck + d * head.size)
				head.turn()
			end
			for i, c in curls do
				local x = t / cu.Life + (i - 1) / #curls
				local cycle, u = math.floor(x), x % 1
				if cycle ~= c.cycle then
					c.cycle = cycle
					c.from = (i % 2 == 0 and rng:NextNumber(0.4, 0.85) or rng:NextNumber(-0.3, 0.1)) -- puño o antebrazo, alternados
					c.reach, c.rise, c.lean = rng:NextNumber(0.55, 0.8), rng:NextNumber(0.7, 1.05), rng:NextNumber(0.4, 1.3)
				end
				-- Nace en la orilla del guante (escondida detrás de él), sale hacia afuera y se enrosca hacia arriba.
				local size = cu.Size * scale
				local grow = 1 - (1 - math.min(1, u * 2.2)) ^ 3
				local base = armW * c.from * scale + out * 0.28 * scale - toEye * 0.12 * scale
				local tip = base + (out * c.reach + high * c.rise) * size * (0.35 + 0.65 * grow) + high * 0.12 * u
				c.a.Position, c.b.Position = g.CFrame:VectorToObjectSpace(base), g.CFrame:VectorToObjectSpace(tip)
				c.a.Axis = g.CFrame:VectorToObjectSpace((out - high * 0.1).Unit)
				c.b.Axis = g.CFrame:VectorToObjectSpace((high * 0.55 - out * c.lean).Unit)
				c.beam.CurveSize0, c.beam.CurveSize1 = size * 0.95 * grow, size * 0.6 * grow
				local fade = math.clamp(math.min(u * 6, (1 - u) * 2.6), 0, 1)
				c.beam.Transparency = NumberSequence.new(1 - fade)
				c.beam.Width0, c.beam.Width1 = cu.Width * scale * (0.5 + 0.5 * fade), cu.Width * scale * (0.5 + 0.5 * fade)
			end
		end
		for i, hub in coils do
			local y = -along
			local x = y:Cross(math.abs(y.X) < 0.9 and Vector3.xAxis or Vector3.zAxis).Unit
			hub.CFrame = CFrame.fromMatrix(Vector3.zero, x, y) * CFrame.Angles(0, t * cl.Speed, 0)
		end
		if wing then
			-- Ala: nace en la muñeca, por fuera del cuerpo, y sube junto al antebrazo. Aletea despacio.
			local right = camera.RightVector
			local body = arm and arm.Parent and arm.Parent:FindFirstChild("HumanoidRootPart")
			local outward = body and (g.Position - body.Position):Dot(right) < 0 and -1 or 1
			local arm3 = g.CFrame:VectorToWorldSpace(along)
			local alongW = arm3 - toEye * arm3:Dot(toEye) * 0.85
			alongW = alongW.Magnitude > 0.1 and alongW.Unit or Vector3.yAxis
			local side = alongW:Cross(toEye).Unit
			if side:Dot(right) * outward < 0 then side = -side end
			local lift = (alongW + side * (0.35 + 0.12 * sin(t * 3))).Unit
			local out = lift:Cross(toEye).Unit
			if out:Dot(side) < 0 then out = -out end
			local a = side * 0.3 * scale + out * wing.size * 0.40 - toEye * 0.3 - lift * 0.1
			wing.a.Position, wing.b.Position = g.CFrame:VectorToObjectSpace(a), g.CFrame:VectorToObjectSpace(a + lift * wing.size)
			wing.beam.Texture = out:Dot(lift:Cross(toEye)) > 0 and T.ala_espejo or T.ala
		end
		for i, ring in rings do
			local s = spec.Ring
			local u = sin(t * s.Speed + (i - 1) * pi)
			ring(CFrame.new(along * (0.42 + u * s.Travel) * scale) * CFrame.Angles(pi / 2 + 0.12 * u, 0, 0) * CFrame.Angles(0, t * 1.5, 0), s.Size * scale)
		end
		if burst and sinceHit and sinceHit >= 0 and sinceHit < lastHit and sinceHit < 0.15 then
			burstEmitter:Emit(mobile and math.ceil(burst[2] * 0.6) or burst[2])
		end
		lastHit = sinceHit or math.huge
	end
	step(0)
	-- El borde va en cada cuadro: con el puño en movimiento, un cuadro de retraso lo despega del guante.
	return root, step, moveShell[1] and function()
		local toEye = (workspace.CurrentCamera.CFrame.Position - g.Position).Unit
		for _, move in moveShell do move(toEye) end
	end
end

-- Encendido: al entrar al ring los dos guantes Míticos prenden su energía (solo en las manos).
function Energia.Ignite(gloves, item)
	local spec = Cfg.Gloves[item.Id]
	if not spec or not spec.Rise then return end
	for _, name in { "LeftGlove", "RightGlove" } do
		local g = gloves:FindFirstChild(name)
		if g then Energia.Play(spec.Rise, { Pos = g.Position, Scale = g.Size.Z / 1.3194 }) end
	end
end

---------------------------------------------------------------- aura
function Energia.Aura(hrp, item, mobile, o)
	local spec = o and o.Spec or Cfg.Auras[item.Effect] or Cfg.Auras.White
	local color = spec.Color
	local base = attachment(hrp)
	base.Name, base.Archivable = "EnergiaAura", false
	local k = mobile and Cfg.MobileRate or 1
	local light = spec.RingColor or color
	local ring = spec.Ring and disc(base, spec.Ring[1], light, spec.Ring[4])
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
	for _, layer in spec.Layers or {} do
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
	-- Látigos: filamentos con púas que nacen en el aro del piso, se abren a los lados y rematan en punta arriba.
	local whips = {}
	local wh = spec.Whips
	if wh then
		for i = 1, mobile and math.ceil(wh.Count * 0.65) or wh.Count do
			local a, b = attachment(base), attachment(base)
			local x = beam(b, a, i % 2 == 0 and "latigo" or "latigo_b", wh.Color or color, wh.Width, 1, base)
			x.Segments, x.Brightness = mobile and 8 or 12, wh.Bright or Cfg.Bright
			whips[i] = { a = a, b = b, beam = x, phase = (i * 0.618) % 1, cycle = -1 }
		end
	end
	local rng = Random.new()
	-- Criatura que rodea el cuerpo, de los pies a la cabeza.
	local coilHub, turnHead, pieces
	local cl = spec.Coil
	if cl then
		local function path(x)
			local a = x * cl.Turns * 2 * pi
			local r = cl.Radius[1] + (cl.Radius[2] - cl.Radius[1]) * x + 0.14 * sin(x * 17)
			return V(cos(a) * r, cl.From + (cl.To - cl.From) * x ^ 1.15 + 0.12 * sin(x * 23), -sin(a) * r)
		end
		local tip
		coilHub, tip, pieces = helix(base, cl, cl.Color or color, cl.Width[1], cl.Width[2], cl.Turns, function(x) return path(math.max(x, 0)) end, mobile and 6 or 12)
		-- El cuello de la hoja se encima con el final del cuerpo.
		local neck, snout = attachment(coilHub), attachment(coilHub)
		local d = (tip.Axis + V(0, 0.08, 0)).Unit
		neck.Position = tip.Position - d * cl.Head * 0.2
		snout.Position = neck.Position + d * cl.Head
		turnHead = dragonHead(neck, snout, cl.Head, cl.Color or color, coilHub)
	end
	-- Aros inclinados que giran alrededor del cuerpo.
	local orbits = {}
	for i, x in spec.Orbit or {} do orbits[i] = disc(base, x[1], x[6] or color, 0.25) end
	-- Constelación: estrellas fijas en un aro que gira, unidas con líneas finas.
	local starHub
	local lines, stars = {}, {}
	local ss = spec.Stars
	if ss then
		starHub = attachment(base)
		local last
		for i = 1, ss.Count do
			local a = (i + 0.25 * sin(i * 5)) / ss.Count * 2 * pi
			local at = attachment(starHub)
			at.Position = V(cos(a) * ss.Radius, 3 + 2.1 * sin(i * 2.4), sin(a) * ss.Radius)
			local size = ss.Size * (i % 3 == 0 and 1.3 or 0.85)
			stars[i] = { at = at, e = emitter({ ss.Sheet or "estrella", Size = { size, size * 0.8 }, Life = { 0.9, 1.1 }, Alpha = 0, Tilt = ss.Sheet and { -25, 25 } or { 0, 0 } }, ss.Color or color, mobile and 1.8 or 2.4, at) }
			if last and not ss.NoLines and i % 5 ~= 0 then
				local line = beam(last, at, "trazo", ss.Color or color, 0.07, 0.2, starHub)
				line.Texture = ""
				table.insert(lines, { beam = line, mid = (last.Position + at.Position) / 2 })
			end
			last = at
		end
	end
	-- Cortinas de aurora detrás del cuerpo: dos mitades de un arco vertical.
	local curtain = {}
	local cu = spec.Curtain
	if cu then
		for i = 1, 2 do
			local a, b = attachment(base), attachment(base)
			local x = beam(a, b, "aurora", color, cu.Height, 0.15, base)
			x.FaceCamera, x.Segments, x.TextureSpeed, x.Brightness = false, mobile and 10 or 18, i == 1 and 0.06 or 0.06, 1.2
			local k1, k2, k3 = cu.Colors[1], cu.Colors[2], cu.Colors[3]
			if i == 2 then k1, k3 = k3, k1 end
			x.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, k1), ColorSequenceKeypoint.new(0.5, k2), ColorSequenceKeypoint.new(1, i == 1 and k3 or k3) })
			x.Transparency = i == 1 and NumberSequence.new({ Key(0, 1), Key(0.35, 0.15), Key(1, 0.15) }) or NumberSequence.new({ Key(0, 0.15), Key(0.65, 0.15), Key(1, 1) })
			curtain[i] = { a = a, b = b, beam = x }
		end
	end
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
		if ring then ring(CFrame.new(0, 0.07, 0) * CFrame.Angles(0, t * rad(spec.Ring[3]), 0), spec.Ring[2] * 2 * (1 + 0.025 * sin(t * 5))) end
		if coilHub then
			coilHub.CFrame = CFrame.new(0, 0.12 * sin(t * 1.7), 0) * CFrame.Angles(0, t * cl.Speed, 0)
			turnHead()
			-- Los tramos que pasan por enfrente del cuerpo se aclaran para no taparlo.
			local toEye = V(eye.X, 0, eye.Z).Unit
			for _, p in pieces do
				local front = (coilHub.CFrame * (p.mid * V(1, 0, 1))):Dot(toEye) / cl.Radius[1]
				local alpha = 0.6 * math.clamp(front * 2, 0, 1)
				p.beam.Transparency = p.first and NumberSequence.new(1, alpha) or p.last and NumberSequence.new(alpha, 1) or NumberSequence.new(alpha)
			end
		end
		for i, orbit in orbits do
			local x = spec.Orbit[i]
			orbit(CFrame.new(0, x[3] + 0.1 * sin(t * 1.4 + i), 0) * CFrame.Angles(rad(x[4]), 0, rad(x[4] * 0.6)) * CFrame.Angles(0, t * x[5], 0), x[2] * 2)
		end
		if starHub then
			starHub.CFrame = CFrame.Angles(0, t * ss.Speed, 0)
			-- Las líneas que pasan por enfrente del cuerpo se apagan: no lo cruzan.
			local toEye = V(eye.X, 0, eye.Z).Unit
			for _, x in stars do x.e.Enabled = (starHub.CFrame * x.at.Position):Dot(toEye) / ss.Radius < 0.3 end
			for _, l in lines do
				local front = (starHub.CFrame * l.mid):Dot(toEye) / ss.Radius
				l.beam.Transparency = NumberSequence.new(0.15 + 0.85 * math.clamp(front * 2.2 + 0.3, 0, 1))
			end
		end
		for i, x in curtain do
			local a0 = i == 1 and rad(100) or pi
			local a1 = i == 1 and pi or rad(260)
			local r, h = cu.Radius, cu.Height * 0.46
			x.a.Position, x.b.Position = at(a0, r, h), at(a1, r, h)
			x.a.Axis, x.b.Axis = V(-sin(face + a0), 0, cos(face + a0)), V(-sin(face + a1), 0, cos(face + a1))
			x.a.SecondaryAxis, x.b.SecondaryAxis = Vector3.yAxis, Vector3.yAxis
			local bend = 4 / 3 * math.tan((a1 - a0) / 4) * r
			x.beam.CurveSize0, x.beam.CurveSize1 = bend, bend
		end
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
		for i, w in whips do
			local x = t / wh.Life + w.phase
			local cycle, u = math.floor(x), x % 1
			if cycle ~= w.cycle then
				w.cycle = cycle
				-- Repartidos de un costado al otro por atrás: nunca enfrente del cuerpo.
				w.ang = rad(58 + 244 * ((i + rng:NextNumber(0, 0.9)) / #whips % 1))
				w.h = rng:NextNumber(wh.Height[1], wh.Height[2])
				w.out, w.turn = rng:NextNumber(0.1, 0.75), rng:NextNumber(0.1, 0.5) * (rng:NextNumber() < 0.5 and -1 or 1)
				w.wide = wh.Width * rng:NextNumber(0.75, 1.2)
			end
			local grow = 1 - (1 - math.min(1, u * 2.4)) ^ 3
			local r, h = wh.Radius, w.h * (0.3 + 0.7 * grow) + 0.5 * u
			w.a.Position, w.b.Position = at(w.ang, r, 0.1 + 0.7 * math.max(0, u - 0.4)), at(w.ang + w.turn, r * (0.92 + 0.2 * w.out), h)
			w.a.Axis = (at(w.ang, 1, 0) * (0.3 + w.out) + V(0, 1, 0)).Unit
			w.b.Axis = (at(w.ang, 1, 0) * -(0.5 - w.out) + V(0, 1, 0)).Unit
			w.beam.CurveSize0, w.beam.CurveSize1 = -h * 0.34, -h * 0.38 -- el Beam va de la punta a la base
			w.beam.Transparency = NumberSequence.new(1 - (1 - (wh.Alpha or 0)) * math.clamp(math.min(u * 7, (1 - u) * 2.8), 0, 1))
			w.beam.Width0, w.beam.Width1 = w.wide * 0.85, w.wide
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
				local tall = rb.Tall or 1
				r.y0, r.h = rng:NextNumber(0.1, 1.5) * tall, rng:NextNumber(2.4, 4.3) * tall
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

---------------------------------------------------------------- efectos de una sola vez
local world
local function ground()
	if not world or not world.Parent then
		world = Instance.new("Part")
		world.Name, world.Anchored, world.CanCollide, world.CanQuery, world.CanTouch = "EnergiaMundo", true, false, false, false
		world.CastShadow, world.Transparency, world.Size = false, 1, V(0.1, 0.1, 0.1)
		world.CFrame = CFrame.identity
		world.Parent = workspace
	end
	return world
end
local function animate(seconds, fn, done)
	local started, connection = os.clock(), nil
	connection = RunService.RenderStepped:Connect(function(dt)
		local u = (os.clock() - started) / seconds
		if u >= 1 or fn(u, dt) == false then
			connection:Disconnect()
			done()
		end
	end)
end

local special = {}
-- Ángulo i de n alrededor de un punto, dejando libre el frente (hacia la cámara) para no tapar al boxeador.
local function around(origin, i, n, jitter)
	local eye = workspace.CurrentCamera.CFrame.Position - origin
	return math.atan2(eye.Z, eye.X) + rad(60 + 240 * (n > 1 and (i - 1 + (jitter or 0)) / (n - 1 + (jitter and 1 or 0)) or 0.5))
end
-- Cabeza de dragón que embiste en la dirección del golpe (o sale del piso con Up), con su cuerpo detrás.
function special.lunge(s, o)
	local dir = s.Up and Vector3.yAxis or o.Dir or -Vector3.zAxis
	local size = s.Size * o.Scale
	local hub = attachment(ground())
	local tail, neck, snout = attachment(hub), attachment(hub), attachment(hub)
	local turn, right, left = dragonHead(neck, snout, size * 0.55, s.Color, hub)
	local body = beam(tail, neck, "escama", s.Color, size * 0.3, 0, hub)
	body.Segments, body.Width0 = 14, size * 0.08
	local side = workspace.CurrentCamera.CFrame.RightVector
	if math.abs(side:Dot(dir)) > 0.7 then side = Vector3.yAxis end
	animate(s.Life, function(u)
		local go = 1 - (1 - math.min(1, u / 0.6)) ^ 3
		local k = 0.6 + 0.4 * go
		local front = o.Pos + dir * size * (-0.35 + 0.75 * go)
		neck.Position = front - dir * size * 0.55 * k
		snout.Position = front
		tail.Position = neck.Position - dir * size * 0.95 * go - (s.Up and Vector3.zero or side * size * 0.22)
		tail.Axis, neck.Axis = (dir + side * 1.2).Unit, (dir - side * 0.5).Unit
		body.CurveSize0, body.CurveSize1 = size * 0.4 * go, size * 0.4 * go
		local fade = math.clamp((u - 0.55) / 0.45, 0, 1)
		for _, x in { right, left } do x.Width0, x.Width1, x.Transparency = size * 0.55 * k, size * 0.55 * k, NumberSequence.new(fade) end
		body.Transparency = NumberSequence.new(1, fade)
		turn()
	end, function() hub:Destroy() end)
end
-- Cometa: cae en diagonal hasta los pies.
function special.cometa(s, o)
	local hub = attachment(ground())
	local head, tail = attachment(hub), attachment(hub)
	local from = o.Pos + workspace.CurrentCamera.CFrame.RightVector * 7 + V(0, 20, 0)
	local core = emitter({ "estrella", Size = { s.Size, s.Size }, Life = { 0.3, 0.3 }, Spin = 200 }, s.Color, 16, head)
	local dust = emitter({ "esquirla", Size = { 0.35, 0.03 }, Life = { 0.4, 0.8 }, Speed = 2, Spread = 180 }, s.Color, 60, head, true)
	core.Parent, dust.Parent = head, head
	for i, w in { 1.6, 0.7 } do
		local x = beam(tail, head, "trazo", i == 1 and s.Color or s.Color:Lerp(WHITE, 0.6), s.Size * w, 0, hub)
		x.Width0 = s.Size * w * 0.2
	end
	animate(s.Life, function(u)
		local p = u * u
		head.Position, tail.Position = from:Lerp(o.Pos, p), from:Lerp(o.Pos, math.max(0, p - 0.45))
	end, function()
		core.Enabled, dust.Enabled = false, false
		for _, x in hub:GetChildren() do if x:IsA("Beam") then x:Destroy() end end
		task.delay(1, hub.Destroy, hub)
	end)
end
-- Látigos: filamentos curvos que salen del golpe hacia afuera, o con Radius suben en círculo desde el piso.
function special.latigos(s, o)
	local origin = s.Radius and (o.Ground or o.Pos) or o.Pos
	local hub = attachment(ground())
	local camera = workspace.CurrentCamera.CFrame
	local list = {}
	local n = math.max(2, math.ceil(s.N * (o.Mobile and 0.6 or 1)))
	local turn = math.random() * 2 * pi
	for i = 1, n do
		local ang = turn + (i + math.random() * 0.7) / n * 2 * pi
		local dir, side
		if s.Radius then
			ang = around(origin, i, n, math.random())
			dir, side = Vector3.yAxis, V(cos(ang), 0, sin(ang))
		else
			dir = camera.RightVector * cos(ang) + camera.UpVector * sin(ang)
			side = camera.RightVector * -sin(ang) + camera.UpVector * cos(ang)
		end
		local a, b = attachment(hub), attachment(hub)
		local x = beam(b, a, i % 2 == 0 and "latigo" or "latigo_b", s.Color, 1, 1, hub)
		x.Segments, x.ZOffset = o.Mobile and 8 or 12, s.Z or -0.5
		list[i] = { a = a, b = b, beam = x, dir = dir, side = side, bend = s.Radius and 0.25 or (math.random() < 0.5 and -1 or 1) * (0.2 + 0.35 * math.random()),
			size = s.Size * o.Scale * (0.65 + 0.45 * math.random()), root = s.Radius and side * s.Radius * o.Scale or dir * s.Size * o.Scale * 0.18 }
	end
	animate(s.Life, function(u)
		local grow = 1 - (1 - math.min(1, u * 2.2)) ^ 3
		local alive = math.clamp((1 - u) * 1.9, 0, 1)
		for _, w in list do
			local long = w.size * grow
			w.a.Position = origin + w.root + w.dir * w.size * 0.45 * math.max(0, u - 0.35) -- la base se suelta al final
			w.b.Position = origin + w.root + (w.dir + w.side * w.bend).Unit * long
			w.a.Axis, w.b.Axis = (w.dir - w.side * w.bend * 0.8).Unit, (w.dir * 0.7 + w.side * w.bend * 2.2).Unit
			w.beam.CurveSize0, w.beam.CurveSize1 = -long * 0.36, -long * 0.36
			w.beam.Width0, w.beam.Width1 = w.size * 0.26 * alive, w.size * 0.3 * alive
			w.beam.Transparency = NumberSequence.new(1 - alive)
		end
	end, function() hub:Destroy() end)
end
-- Aura temporal en el boxeador (entradas y festejos).
function special.aura(s, o)
	if not o.Root or not o.Root.Parent then return end
	local base, step = Energia.Aura(o.Root, {}, o.Mobile, { Spec = s.Spec })
	animate(math.max(0.3, (s.Life or o.Life or 2) - (s.T or 0)), function(_, dt)
		if not o.Root.Parent or o.Alive and not o.Alive() then return false end
		step(dt)
	end, function() base:Destroy() end)
end

local function play(s, o)
	if special[s[1]] then return special[s[1]](s, o) end
	local origin = (s.Floor or s.Grounded) and o.Ground or not s.Floor and o.Pos
	if not origin then return end
	local k = o.Scale
	local layer = table.clone(s)
	layer.Size = { s.Size[1] * k, s.Size[2] * k }
	layer.Speed = s.Floor and 0.05 or (s.Speed or 0) * (0.5 + 0.5 * k)
	origin += V(0, s.At or 0, 0)
	if s.Floor then origin += V(0, 0.08, 0) end
	if s.Side then origin += workspace.CurrentCamera.CFrame.RightVector * s.Side * layer.Size[2] * 0.95 end
	local spots = s.Spots or 1
	local count = math.max(1, math.ceil(s.N * (o.Mobile and s.N > 2 and Cfg.MobileRate or 1) / spots))
	for i = 1, spots do
		local at = attachment(ground())
		local a, r = around(origin, i, spots), spots > 1 and s.Radius * k or 0
		-- Llamas y cristales en círculo: la base de la hoja toca el piso.
		at.Position = origin + V(cos(a) * r, spots > 1 and s.Up and layer.Size[2] * (s.Lift or 0.9) or 0, sin(a) * r)
		emitter(layer, s.Color, 0, at, true):Emit(count)
		task.delay(s.Life[2] + 0.2, at.Destroy, at)
	end
end
function Energia.Play(steps, o)
	o.Scale = o.Scale or 1
	if o.Mobile == nil then o.Mobile = game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch end
	for _, s in ipairs(steps) do
		if s.T and s.T > 0 then task.delay(s.T, play, s, o) else play(s, o) end
	end
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
function Energia.FloorBelow(point, ignore)
	rayParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(point, V(0, -9, 0), rayParams)
	return hit and hit.Position or nil
end

function Energia.Impact(point, attacker, class, victim)
	local item = attacker and Cosmetics.Item("Guante", attacker:GetAttribute("GuanteEstilo") or "")
	local spec = item and Cfg.Gloves[item.Id]
	if not spec or not spec.Impact then return end
	local scale = Cfg.ImpactScale[class] or 1
	local dir = victim and attacker and (victim:GetPivot().Position - attacker:GetPivot().Position) * V(1, 0, 1)
	local strong = class == "Pesado" or class == "Contra"
	local steps = spec.Impact
	if class == "Bloqueado" then -- el bloqueo no lleva la figura, solo ondas y chispas
		steps = {}
		for _, s in spec.Impact do if s[1] == "onda" or s[1] == "esquirla" or s[1] == "golpe" then table.insert(steps, s) end end
	end
	Energia.Play(steps, { Pos = point, Ground = strong and Energia.FloorBelow(point, { attacker, victim }) or nil, Scale = scale,
		Dir = dir and dir.Magnitude > 0.1 and dir.Unit or attacker:GetPivot().LookVector })
	if item.Rarity == "Mitico" and item.HitSound then Audio.Play(item.HitSound, point, strong and 1 or class == "Bloqueado" and 0.25 or 0.55) end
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
local function pair(parent, texture, color)
	local a = image(parent, texture, color, 1)
	local b = image(parent, texture, color:Lerp(WHITE, 0.72), 2)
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
local TALL = { llama = true, zarza = true, rayo = true }
local SIZE = { esquirla = 0.07, pluma = 0.13, voluta = 0.4, estrella = 0.13, cristal = 0.2 }

-- Marco hermano del ViewportFrame, una capa atrás; copia su posición y tamaño.
local function behind(view)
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
	return stage
end

-- Remate o entrada en una tarjeta: dibujos fijos de Config/Energia → Flat. anchor(): centro en fracción del cuadro.
local FIT = 0.86 -- cabe en la tarjeta sin salirse del marco
function Energia.FlatBurst(view, item, silhouette, anchor)
	local stage = behind(view)
	stage.UIAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
	stage.UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	local pieces = {}
	for k, spec in Cfg.Flat[item.Id] or {} do
		for i = 1, spec.N or 1 do
			local p = pair(stage, spec[1], silhouette and Color3.fromRGB(14, 16, 24) or spec[7])
			fade(p, silhouette and math.max(spec[8], 0.1) or spec[8])
			if silhouette then p[2].Visible = false end
			if spec.Front then
				local function sync() p[1].ZIndex, p[2].ZIndex = view.ZIndex + 1, view.ZIndex + 1 end
				sync()
				view:GetPropertyChangedSignal("ZIndex"):Connect(sync)
			end
			if silhouette and spec[1] == "halo" then p[1].Visible = false end
			table.insert(pieces, { pair = p, spec = spec, i = i, seed = (i * 0.618 + k * 0.37) % 1 })
		end
	end
	return function(t)
		local x, y = anchor()
		for _, e in pieces do
			local spec, play = e.spec, Cfg.Play[e.spec[1]]
			if play then
				frameOf(e.pair, spec.Frame or type(play) == "number" and math.floor(t * play + e.seed * 16) % 16 or math.floor(e.seed * 97 + (spec[1] == "rayo" and t * 12 or 0)) % 16)
			end
			local beat = 1 + 0.05 * sin(t * 5 + e.seed * 6)
			local turn, px, py = spec[6] + (spec.Spin or 0) * t, spec[2], spec[3]
			if spec.N then -- repetido en círculo
				local a = (e.i - 1) / spec.N * 2 * pi + math.rad(turn)
				local r = spec.R * (spec.Out and 1 or 0.75 + 0.5 * e.seed)
				px, py = px + sin(a) * r, py - cos(a) * r
				turn = math.deg(a)
			end
			place(e.pair, x + px * FIT, y + py * FIT, spec[4] * beat * FIT, spec[5] * beat * FIT, turn)
		end
	end
end

function Energia.Flat(view, item, kind, light)
	local aura = kind == "Aura"
	local spec = aura and (Cfg.Auras[item.Effect] or Cfg.Auras.White) or not aura and (Cfg.Gloves[item.Id] or Cfg.Gloves.basicos)
	local stage = behind(view)
	local parts, ribbons = {}, {}
	if not (spec.Layers or spec.Halo or aura) then return function() end end -- Común: solo el guante
	local strong = spec.Coil or spec.Stars or spec.Curtain -- Legendario y Mítico
	-- Figura del tema detrás de todo (dragón, copo, galaxia…).
	local sign = spec.Sign or spec.Coil and spec.Coil.Head and { "cabeza", 1.3, 62, 0 }
	local signPair = sign and pair(stage, sign[1], spec.Color)
	local curtain = spec.Curtain and pair(stage, "aurora", spec.Curtain.Colors[1])
	if curtain then place(curtain, 0.5, 0.42, 0.85, 1.05, -90) end
	for c, p in aura and { { 0.5, 0.5 } } or { { 0.3, 0.5 }, { 0.7, 0.5 } } do
		local glow = image(stage, "halo", spec.RingColor or spec.Color, 0)
		glow.ImageTransparency, glow.Position = (strong or aura) and 0.55 or 0.75, UDim2.fromScale(p[1], p[2])
		glow.Size = aura and UDim2.fromScale(1, 1.15) or UDim2.fromScale(0.72, 0.9)
		for j, layer in spec.Layers or {} do
			local sheet = layer[1]
			local n = TALL[sheet] and (aura and 3 or 2) or sheet == "nebula" and 1 or aura and 6 or 3
			if light then n = math.min(n, 2) end
			for i = 1, n do
				table.insert(parts, { pair = pair(stage, sheet, layer.Color or spec.Color), sheet = sheet, layer = layer, i = i,
					side = n > 1 and (i - 1) / (n - 1) - 0.5 or 0, c = p, seed = (i * 0.618 + j * 0.37 + c * 0.21) % 1 })
			end
		end
		local around = spec.Ribbon or spec.Coil
		if around then
			for i = 1, math.min(3, around.Count or 3) do
				table.insert(ribbons, { pair = pair(stage, "voluta", around.Color or spec.Color), i = i, c = p, flip = (i + c) % 2 == 0 })
			end
		end
	end
	if aura and spec.Ring then
		place(pair(stage, spec.Ring[1], spec.RingColor or spec.Color), 0.5, 0.88, 0.9, 0.26)
	end
	return function(t)
		if signPair then place(signPair, 0.5, 0.42, sign[2] * (1 + 0.03 * sin(t * 2)), sign[2] * (1 + 0.03 * sin(t * 2)), sign[3] + sign[4] * t) end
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
