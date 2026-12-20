-- Figura del boxeador para tarjetas y vistas previas de cosméticos (2026-12-13): una copia del personaje del
-- jugador (o de la plantilla) en un ViewportFrame, posada con un cuadro de una animación capturada (festejos,
-- poses, golpe del remate, guardia) y con la forma de su efecto hecha con piezas (destello del remate, aura,
-- haz de la entrada). Las piezas se mueven a mano (cinemática directa con los Motor6D), sin físicas.
-- Silueta: la misma vista con todo en negro, para los objetos que aún no tienes.
-- Nunca equipa ni concede objetos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Figure = {}

-- Articulaciones R15: pieza, pieza padre y nombre del Motor6D (dentro de la pieza hija).
local CHAIN = {
	{ "LowerTorso", "HumanoidRootPart", "Root" }, { "UpperTorso", "LowerTorso", "Waist" }, { "Head", "UpperTorso", "Neck" },
	{ "LeftUpperArm", "UpperTorso", "LeftShoulder" }, { "LeftLowerArm", "LeftUpperArm", "LeftElbow" }, { "LeftHand", "LeftLowerArm", "LeftWrist" },
	{ "RightUpperArm", "UpperTorso", "RightShoulder" }, { "RightLowerArm", "RightUpperArm", "RightElbow" }, { "RightHand", "RightLowerArm", "RightWrist" },
	{ "LeftUpperLeg", "LowerTorso", "LeftHip" }, { "LeftLowerLeg", "LeftUpperLeg", "LeftKnee" }, { "LeftFoot", "LeftLowerLeg", "LeftAnkle" },
	{ "RightUpperLeg", "LowerTorso", "RightHip" }, { "RightLowerLeg", "RightUpperLeg", "RightKnee" }, { "RightFoot", "RightLowerLeg", "RightAnkle" },
}
local BODY = { HumanoidRootPart = true }
for _, link in ipairs(CHAIN) do BODY[link[1]] = true end

-- Clip y momento (fracción) de la pose de cada tipo. Festejo y Pose usan el clip de su festejo.
Figure.Clips = { Remate = { "Pesado", 0.55 }, Aura = { "Guardia", 0 }, Entrada = { "FestejoPuno", 0.6 } }
local Emotes
local function clipFor(kind, item)
	if kind == "Festejo" then return item.Clip, item.PreviewAt or 0.5 end
	if kind == "Pose" then
		Emotes = Emotes or {}
		if not next(Emotes) then
			for _, e in ipairs(require(ReplicatedStorage.Config.Cosmetics).Emotes) do Emotes[e.Id] = e end
		end
		local e = Emotes[item.Emote]
		return e and e.Clip or "FestejoPuno", e and e.PreviewAt or 0.5
	end
	if kind == "Remate" and item.Preview then return item.Preview.Clip, item.Preview.At end
	local c = Figure.Clips[kind] or Figure.Clips.Aura
	return c[1], c[2]
end

local clipCache = {}
local function clipData(name)
	if clipCache[name] ~= nil then return clipCache[name] end
	local folder = ReplicatedStorage:FindFirstChild("CapturedAnimations")
	local module = folder and folder:FindFirstChild(name)
	local ok, data = pcall(function() return module and require(module) end)
	clipCache[name] = ok and data or false
	return clipCache[name]
end

-- Cuadro del clip en una fracción (0-1), interpolado: tabla articulación → CFrame.
local function quat(q) return CFrame.new(0, 0, 0, q[2], q[3], q[4], q[1]) end
local function sample(data, fraction)
	local frames = data.Frames
	local t = (fraction % 1) * data.Length
	local a, b = frames[1], frames[#frames]
	for i = 1, #frames - 1 do
		if frames[i + 1][1] >= t then a, b = frames[i], frames[i + 1] break end
	end
	local span = b[1] - a[1]
	local k = span > 0 and math.clamp((t - a[1]) / span, 0, 1) or 0
	local out = {}
	for joint, q in pairs(a[2]) do
		if joint ~= "Offset" then
			local qb = b[2][joint] or q
			out[joint] = quat(q):Lerp(quat(qb), k)
		end
	end
	local oa, ob = a[2].Offset, b[2].Offset or a[2].Offset
	if oa and out.Root then
		local o = Vector3.new(oa[1], oa[2], oa[3]):Lerp(Vector3.new(ob[1], ob[2], ob[3]), k)
		out.Root = CFrame.new(o) * out.Root
	end
	return out
end

-- Copia limpia del personaje: solo piezas visibles, ancladas; guarda las uniones para posarla a mano.
local function source()
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	if character and character:FindFirstChild("UpperTorso") and character:FindFirstChildOfClass("Humanoid") then
		return character
	end
	local Rig = require(ReplicatedStorage.BoxerRig)
	local ok, template = pcall(Rig.Template)
	return ok and template or nil
end
local function build(silhouette, glove, character, existing)
	local original = character or source()
	if not original then return nil end
	local archivable = original.Archivable
	original.Archivable = true
	local copy = existing or original:Clone()
	original.Archivable = archivable
	if not copy then return nil end
	-- Guante elegido (Equipo): se pone antes de leer las uniones para que sus piezas propias (GuanteDetalle) sigan
	-- a la mano en cada pose.
	if glove then
		local Rig = require(ReplicatedStorage.BoxerRig)
		for _, p in ipairs(copy:GetDescendants()) do
			if p:IsA("BasePart") and (p.Name == "LeftGlove" or p.Name == "RightGlove") then
				Rig.GloveLook(p, glove, glove.Color or Color3.fromRGB(215, 35, 45))
			end
		end
	end
	-- Uniones del cuerpo (C0/C1) y piezas pegadas (guantes, cabello, banda, cinturón) con su desfase.
	local motors = {}
	for _, link in ipairs(CHAIN) do
		local part = copy:FindFirstChild(link[1])
		local motor = part and part:FindFirstChild(link[3])
		if motor and motor:IsA("Motor6D") then
			motors[link[3]] = { C0 = motor.C0, C1 = motor.C1 }
		elseif motor and motor:IsA("AnimationConstraint") and motor.Attachment0 and motor.Attachment1 then
			-- Avatares de Roblox con articulaciones nuevas (AnimationConstraint): C0/C1 salen de sus Attachments.
			local a0, a1 = motor.Attachment0, motor.Attachment1
			if a0.Parent == part then a0, a1 = a1, a0 end
			motors[link[3]] = { C0 = a0.CFrame, C1 = a1.CFrame }
		end
	end
	local attached = {}
	local links = {}
	for _, j in ipairs(copy:GetDescendants()) do
		local a, b
		if (j:IsA("JointInstance") and not j:IsA("Motor6D")) or j:IsA("WeldConstraint") then
			a, b = j.Part0, j.Part1
		elseif j:IsA("RigidConstraint") and j.Attachment0 and j.Attachment1 then
			a, b = j.Attachment0.Parent, j.Attachment1.Parent -- accesorios de avatares de Roblox
		end
		if a and b then
			links[a] = links[a] or {} links[b] = links[b] or {}
			table.insert(links[a], b) table.insert(links[b], a)
		end
	end
	-- Cada pieza suelta toma como base la pieza del cuerpo a la que llega por uniones (búsqueda a lo ancho).
	local host = {}
	local queue = {}
	for name in pairs(BODY) do
		local p = copy:FindFirstChild(name)
		if p then host[p] = p table.insert(queue, p) end
	end
	local i = 1
	while queue[i] do
		local p = queue[i]
		for _, other in ipairs(links[p] or {}) do
			if not host[other] then host[other] = host[p] table.insert(queue, other) end
		end
		i += 1
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter")
			or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Highlight") then
			d:Destroy()
		end
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CastShadow = true, false, false
			if d.Transparency >= 0.99 then d.Transparency = 1 end
			if d.Name == "HumanoidRootPart" then
				d.Transparency = 1
			elseif not BODY[d.Name] then -- también las invisibles (p. ej. el vaho del guante): si no, se quedan atrás
				local base = host[d]
				if base and base ~= d then table.insert(attached, { part = d, base = base, offset = base.CFrame:ToObjectSpace(d.CFrame) })
				elseif not base then d:Destroy() end
			end
		end
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	return { model = copy, motors = motors, attached = attached }
end

-- Pone la figura en la pose (tabla articulación → CFrame) con la raíz en rootCF.
local function pose(fig, transforms, rootCF)
	local model = fig.model
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	root.CFrame = rootCF
	for _, link in ipairs(CHAIN) do
		local part, parent, m = model:FindFirstChild(link[1]), model:FindFirstChild(link[2]), fig.motors[link[3]]
		if part and parent and m then
			part.CFrame = parent.CFrame * m.C0 * (transforms[link[3]] or CFrame.identity) * m.C1:Inverse()
		end
	end
	for _, a in ipairs(fig.attached) do
		if a.part.Parent then a.part.CFrame = a.base.CFrame * a.offset end
	end
end

---------------------------------------------------------------- vista
-- Caja del cuerpo en el mundo (la del modelo gira con él y falla cuando está de cabeza).
local function bounds(model)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local c, h = p.CFrame, p.Size / 2
			local reach = Vector3.new(math.abs(c.RightVector.X) * h.X + math.abs(c.UpVector.X) * h.Y + math.abs(c.LookVector.X) * h.Z,
				math.abs(c.RightVector.Y) * h.X + math.abs(c.UpVector.Y) * h.Y + math.abs(c.LookVector.Y) * h.Z, math.abs(c.RightVector.Z) * h.X + math.abs(c.UpVector.Z) * h.Y + math.abs(c.LookVector.Z) * h.Z)
			low, high = low:Min(c.Position - reach), high:Max(c.Position + reach)
		end
	end
	return (low + high) / 2, high - low
end
-- Esquinas de todas las piezas visibles (para encuadrar con lo que la cámara ve de verdad).
local function corners(model, into)
	into = into or {}
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local c, h = p.CFrame, p.Size / 2
			-- Las manos de algunos avatares traen una caja mucho más grande que lo que se ve (Snoopy: 2 studs de alto
			-- para una mano chica). Se cuentan como un cubo de su medida menor.
			if p.Name:sub(-4) == "Hand" then
				local m = math.min(h.X, h.Y, h.Z)
				h = Vector3.new(m, m, m)
			end
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						table.insert(into, (c * CFrame.new(h.X * sx, h.Y * sy, h.Z * sz)).Position)
					end
				end
			end
		end
	end
	return into
end
-- Encuadre exacto (2026-12-19): la cámara mira en dirección -dir y se aleja lo justo para que todos los puntos
-- quepan con un margen. Sirve para avatares de cualquier tamaño o forma (manos enormes, cabezas grandes…).
local function fitPoints(camera, points, dir, aspect, margin)
	local look = -dir.Unit
	local right = look:Cross(Vector3.yAxis).Unit
	local up = right:Cross(look).Unit
	local tanV = math.tan(math.rad(camera.FieldOfView / 2)) / (margin or 1.08)
	local tanH = tanV * aspect
	local lowX, highX, lowY, highY = math.huge, -math.huge, math.huge, -math.huge
	for _, p in ipairs(points) do
		lowX, highX = math.min(lowX, p:Dot(right)), math.max(highX, p:Dot(right))
		lowY, highY = math.min(lowY, p:Dot(up)), math.max(highY, p:Dot(up))
	end
	local sum = Vector3.zero
	for _, p in ipairs(points) do sum += p end
	local mid = sum / math.max(#points, 1)
	local aim = mid + right * ((lowX + highX) / 2 - mid:Dot(right)) + up * ((lowY + highY) / 2 - mid:Dot(up))
	local distance = 0
	for _, p in ipairs(points) do
		local d = p - aim
		local depth = d:Dot(look)
		distance = math.max(distance, depth + math.abs(d:Dot(right)) / tanH, depth + math.abs(d:Dot(up)) / tanV)
	end
	camera.CFrame = CFrame.lookAt(aim - look * distance, aim)
	return aim, distance
end
Figure.FitPoints = fitPoints

-- La figura mira a -Z: la cámara va de frente, un poco de lado y arriba.
local VIEW = Vector3.new(math.sin(math.rad(22)), 0.12, -math.cos(math.rad(22))).Unit
local SLOPE = math.tan(math.rad(15))
local function frame(view, model, distanceScale, box)
	local center, size = bounds(model)
	if box then center, size = box[1], box[2] end
	local cam = view.CurrentCamera or Instance.new("Camera")
	cam.FieldOfView = 30
	-- Tarjetas verticales: el ancho visible es menor que el alto, así que lo ancho necesita más distancia.
	local abs = view.AbsoluteSize
	local tall = (abs.X > 0 and abs.Y > 0) and abs.Y / abs.X or 1.25
	local fit = math.max(size.Y, size.X * math.max(1.1, tall * 1.05)) * 0.5 / SLOPE * (distanceScale or 1) * 0.98
	cam.CFrame = CFrame.lookAt(center + VIEW * fit, center)
	cam.Parent = view
	view.CurrentCamera = cam
	return center, fit
end

local function paintSilhouette(view, on)
	if on then
		view.ImageColor3 = Color3.fromRGB(14, 14, 22)
		view.Ambient, view.LightColor = Color3.new(0, 0, 0), Color3.new(0, 0, 0)
	else
		view.ImageColor3 = Color3.new(1, 1, 1)
		view.Ambient, view.LightColor = Color3.fromRGB(150, 155, 170), Color3.new(1, 1, 1)
		view.LightDirection = Vector3.new(-0.6, -1, 0.8)
	end
end

-- Vista de un cosmético con figura (Remate, Festejo, Aura, Entrada, Pose) dentro de parent.
-- options.Silhouette = en negro; options.Animated = se mueve (devuelve una función para detenerla).
function Figure.Create(parent, kind, item, size, options)
	options = options or {}
	local view = Instance.new("ViewportFrame")
	view.Name = "Figura"
	view.BackgroundTransparency = 1
	view.Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size, size)
	view.Parent = parent
	paintSilhouette(view, options.Silhouette)
	local world = Instance.new("WorldModel")
	world.Parent = view
	-- Guante elegido (Equipo): la copia se lo pone sin equiparlo de verdad.
	-- options.Character: copia de un personaje concreto (p. ej. el ganador en la pantalla de resultado).
	local reuse = options.Reuse
	local fig = reuse and reuse.glove == options.Glove and reuse.figure
		or build(options.Silhouette, options.Glove, options.Character, reuse and reuse.model)
	if reuse and fig then
		reuse.glove, reuse.figure, reuse.model = options.Glove, fig, fig.model
		reuse.start = reuse.start or os.clock()
	end
	if not fig then return view, function() end end
	fig.model.Parent = world
	local clipName, at = clipFor(kind, item)
	local data = clipData(clipName) or clipData("Guardia")
	local rootCF = CFrame.new(0, 3, 0)
	local energy
	local model = fig.model
	local Energia = require(ReplicatedStorage.Energia)
	if kind == "Aura" and not item.Default and not options.Silhouette then
		view.AnchorPoint, view.Position = Vector2.new(.5,.5), UDim2.fromScale(.5,.51)
		view.Size = UDim2.fromScale(.78,.78)
		energy = Energia.Flat(view, item, kind, reuse ~= nil)
	elseif kind == "Remate" or kind == "Entrada" then
		-- Centro del dibujo: el puño que golpea (el más lejos del cuerpo) o la cintura.
		energy = Energia.FlatBurst(view, item, options.Silhouette, function()
			if kind == "Entrada" then return 0.5, 0.5 end
			local hip, best, at = model.LowerTorso.Position, -1, nil
			for _, name in ipairs({ "RightHand", "LeftHand" }) do
				local hand = model:FindFirstChild(name)
				local far = hand and (hand.Position - hip).Magnitude or -1
				if far > best then best, at = far, hand.Position end
			end
			local p = view.CurrentCamera.CFrame:PointToObjectSpace(at or hip)
			local scale = 0.5 / (-p.Z * SLOPE)
			return 0.5 + p.X * scale, 0.5 - p.Y * scale
		end)
	end
	local nextFX = 0
	local function show(fraction, phase)
		if data then pose(fig, sample(data, fraction), rootCF) end
		if energy and view.CurrentCamera and phase >= nextFX then
			energy(phase)
			if reuse then nextFX = phase + 1/24 end
		end
	end
	show(at, 0)
	-- Remate, entrada y aura: más distancia para que el dibujo quepa alrededor.
	-- options.FitLoop (2026-12-19, resultado): el recuadro abarca la animación ENTERA (se recorre el clip y se junta
	-- el volumen de todas las poses), así un festejo nunca se sale y la figura queda quieta y centrada.
	local loopBox
	local center, fit = frame(view, model, (options.Distance or 1) * ((kind == "Aura" or kind == "Entrada") and 1.2 or kind == "Remate" and 1.3 or 1))
	if options.FitLoop and data then
		local points = {}
		for i = 0, 23 do
			pose(fig, sample(data, i / 24), rootCF)
			corners(model, points)
		end
		local abs = view.AbsoluteSize
		local aspect = (abs.X > 0 and abs.Y > 0) and abs.X / abs.Y or 1
		center, fit = fitPoints(view.CurrentCamera, points, VIEW, aspect, options.Distance or 1.06)
		loopBox = true
	end
	show(at, 0)
	if not options.Animated then return view, function() end end
	-- Animada: el clip se repite a su velocidad y el efecto gira.
	local started = os.clock()
	local length = data and data.Length or 2
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not view.Parent then connection:Disconnect() return end
		if not view.Visible then return end
		local t = os.clock() - started
		show(t / length, t)
		if reuse then
			local angle = .64 * math.sin((os.clock() - reuse.start)*.93)
			local direction = CFrame.Angles(0,angle,0):VectorToWorldSpace(VIEW)
			view.CurrentCamera.CFrame = CFrame.lookAt(center + direction * fit, center)
		end
		if not reuse and (kind == "Festejo" or kind == "Pose") and not loopBox then -- saltos y giros: la cámara sigue al cuerpo
			center = center:Lerp(model.LowerTorso.Position, 0.12)
			view.CurrentCamera.CFrame = CFrame.lookAt(center + VIEW * fit * 1.15, center)
		end
	end)
	return view, function() if connection then connection:Disconnect() end end
end

-- Retocar solo la pose congelada. Girar el brazo completo sobre el hombro y el
-- antebrazo alrededor del codo conserva las longitudes de cada físico.
local function guardPortrait(fig,red)
 local m=fig.model
 local head=m.Head
 local torso=m.UpperTorso
 local weight=torso.Size.X
 local function aim(origin,from,to)
  local a,b=(from-origin).Unit,(to-origin).Unit
  local axis=a:Cross(b)
  if axis.Magnitude<.001 then return CFrame.identity end
  return CFrame.new(origin)*CFrame.fromAxisAngle(axis.Unit,math.acos(math.clamp(a:Dot(b),-1,1)))*CFrame.new(-origin)
 end
 local face=Vector3.new(red and -.09 or .09,-.055,-1)
 head.CFrame=CFrame.lookAt(head.Position,head.Position+face)
 for _,side in {"Left","Right"} do
  local sign=side=="Left" and -1 or 1
  local upper,lower,hand=m[side.."UpperArm"],m[side.."LowerArm"],m[side.."Hand"]
  local shoulder=fig.motors[side.."Shoulder"]
  local elbow=fig.motors[side.."Elbow"]
  if not shoulder or not elbow then continue end
  local pivot=(torso.CFrame*shoulder.C0).Position
  local joint=(upper.CFrame*elbow.C0).Position
  local point=torso.Position+Vector3.new(weight*.63*sign,-.7,-.42)
  local turn=aim(pivot,joint,point)
  upper.CFrame,lower.CFrame,hand.CFrame=turn*upper.CFrame,turn*lower.CFrame,turn*hand.CFrame
  joint=turn*joint
  local target=head.Position+Vector3.new(.42*sign,-.86,-1.19)
  local bend=aim(joint,hand.Position,target)
  lower.CFrame,hand.CFrame=bend*lower.CFrame,bend*hand.CFrame
 end
 for _,a in fig.attached do
  if a.part.Parent then a.part.CFrame=a.base.CFrame*a.offset end
 end
end
-- Solo el clon del VS usa la equipación de esquina. El modelo vivo conserva su inventario.
-- options.Avatar = avatar real de Roblox (sin guantes ni camiseta del club); options.Bust = solo cabeza y hombros.
function Figure.Corner(parent, character, red, options)
 options=options or {}
 if not character or not character:FindFirstChild("Head") then return end
 if not options.Avatar and not character:FindFirstChild("BoxingGloves") then return end
 local color=red and Color3.fromRGB(232,34,55) or Color3.fromRGB(34,95,249)
 local fig=build(false,{Color=color},character)
 if not fig then return end
 local view=Instance.new("ViewportFrame")
 view.Name="Retrato"
 view.BackgroundTransparency=1
 view.Size=UDim2.fromScale(1,1)
 view.Ambient=Color3.fromRGB(162,160,177)
 view.LightColor=Color3.fromRGB(255,239,222)
 view.LightDirection=Vector3.new(red and .6 or -.6,-.7,1)
 local world=Instance.new("WorldModel",view)
 fig.model.Parent=world
 local shirt=fig.model:FindFirstChild("UpperTorso")
 if shirt and red and not options.Avatar then
  local surface=shirt:FindFirstChildOfClass("SurfaceAppearance")
  if surface then surface.Color=Color3.fromRGB(32,29,38) end
  shirt.Color=Color3.fromRGB(32,29,38)
 end
 local belt=fig.model:FindFirstChild("Cinturon",true)
 if belt and not options.Avatar then belt.Color=color end
 local guard=clipData("Guardia")
 pose(fig,guard and sample(guard,.12) or {},CFrame.new(0,3,0))
 guardPortrait(fig,red)
 local camera=Instance.new("Camera",view)
 local head=fig.model.Head
 local aim=head.Position-Vector3.yAxis*.77+Vector3.new(0,0,-.4)
 camera.FieldOfView=28
 local dir=Vector3.new(red and -1 or 1,.07,-1).Unit
 local distance=6.58
 if not options.Bust then
  -- VS (2026-12-19): cuerpo completo, de pies a cabeza, con el tamaño real del modelo (avatares de cualquier
  -- tamaño o forma y Beto igual): la figura ocupa el mismo alto del recuadro sin importar cuánto mida.
  local abs=parent.AbsoluteSize
  local aspect=(abs.X>0 and abs.Y>0) and abs.X/abs.Y or .8
  fitPoints(camera,corners(fig.model),dir,aspect,1.06)
  view.CurrentCamera=camera
  view.Parent=parent
  return view
 elseif options.Avatar then
  -- Cabezas de avatar de todos los tamaños: el encuadre sale del tamaño real de la cabeza.
  local size=head.Size
  aim=head.Position-Vector3.yAxis*size.Y*.25
  distance=math.max(size.Y,size.X)*3.4
 elseif options.Bust then
  aim=head.Position-Vector3.yAxis*.3
  distance=4.2
 end
 camera.CFrame=CFrame.lookAt(aim+dir*distance,aim)
 view.CurrentCamera=camera
 view.Parent=parent
 return view
end

function Figure.Silhouette(view, on) paintSilhouette(view, on) end

return Figure
