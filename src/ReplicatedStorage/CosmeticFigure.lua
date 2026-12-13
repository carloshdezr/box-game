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
local function build(silhouette)
	local original = source()
	if not original then return nil end
	local archivable = original.Archivable
	original.Archivable = true
	local copy = original:Clone()
	original.Archivable = archivable
	if not copy then return nil end
	-- Uniones del cuerpo (C0/C1) y piezas pegadas (guantes, cabello, banda, cinturón) con su desfase.
	local motors = {}
	for _, link in ipairs(CHAIN) do
		local part = copy:FindFirstChild(link[1])
		local motor = part and part:FindFirstChild(link[3])
		if motor and motor:IsA("Motor6D") then motors[link[3]] = { C0 = motor.C0, C1 = motor.C1 } end
	end
	local attached = {}
	local links = {}
	for _, j in ipairs(copy:GetDescendants()) do
		if (j:IsA("JointInstance") and not j:IsA("Motor6D")) or j:IsA("WeldConstraint") then
			local a, b = j.Part0, j.Part1
			if a and b then
				links[a] = links[a] or {} links[b] = links[b] or {}
				table.insert(links[a], b) table.insert(links[b], a)
			end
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
			if d.Name == "HumanoidRootPart" or d.Transparency >= 0.99 then
				d.Transparency = 1
			elseif not BODY[d.Name] then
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

---------------------------------------------------------------- efectos hechos con piezas
local function piece(parent, shape, size, cf, color, transparency, material)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CastShadow = true, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.CFrame, p.Color = size, cf, color
	p.Material = material or Enum.Material.Neon
	p.Transparency = transparency or 0
	p.Parent = parent
	return p
end
local function star(parent, cf, size, color)
	for k = 0, 2 do
		piece(parent, nil, Vector3.new(size, size * 0.22, 0.05), cf * CFrame.Angles(0, 0, k * math.pi / 3), color)
	end
end
local function lightning(parent, from, color, scale)
	local p, dir = from, Vector3.new(0, -1, 0)
	for k = 1, 4 do
		local side = (k % 2 == 0 and 1 or -1) * 0.35 * scale
		local nextP = p + Vector3.new(side, -0.45 * scale, 0)
		local mid = (p + nextP) / 2
		piece(parent, nil, Vector3.new(0.09 * scale, 0.09 * scale, (nextP - p).Magnitude), CFrame.lookAt(mid, nextP), color)
		p = nextP
	end
end
local function flame(parent, base, height, color)
	-- Lengua de fuego: rombo alargado (cuña doble) que se afila hacia arriba.
	local w = height * 0.38
	local lower = Instance.new("WedgePart")
	lower.Anchored, lower.CanCollide, lower.CastShadow = true, false, false
	lower.Material, lower.Color = Enum.Material.Neon, color
	lower.Size = Vector3.new(0.05, height * 0.35, w)
	lower.CFrame = CFrame.new(base + Vector3.new(0, height * 0.175, 0)) * CFrame.Angles(math.pi, 0, 0)
	lower.Parent = parent
	local upper = lower:Clone()
	upper.Size = Vector3.new(0.05, height * 0.65, w)
	upper.CFrame = CFrame.new(base + Vector3.new(0, height * 0.35 + height * 0.325, 0))
	upper.Parent = parent
end
local function shard(parent, cf, length, color)
	piece(parent, nil, Vector3.new(0.16, length, 0.16), cf, color, 0.05, Enum.Material.Glass)
	piece(parent, nil, Vector3.new(0.08, length * 0.9, 0.08), cf, color:Lerp(Color3.new(1, 1, 1), 0.5))
end
-- Forma del efecto (Lightning, Fire, Stars, Ice) alrededor del cuerpo, centrada en center, de alto height.
local function effectShape(parent, effect, center, height, color, spin)
	local folder = Instance.new("Model")
	folder.Name = "Efecto"
	folder.Parent = parent
	spin = spin or 0
	local radius = height * 0.42
	if effect == "Fire" then
		for k = 0, 9 do
			local a = k / 10 * math.pi * 2 + spin
			local h = height * (0.35 + 0.2 * math.abs(math.sin(k * 1.7 + spin * 3)))
			flame(folder, center + Vector3.new(math.cos(a) * radius, -height * 0.5, math.sin(a) * radius), h, color)
		end
	elseif effect == "Lightning" then
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2 + spin
			lightning(folder, center + Vector3.new(math.cos(a) * radius, height * 0.42, math.sin(a) * radius), color, height / 5)
		end
	elseif effect == "Stars" then
		for k = 0, 7 do
			local a = k / 8 * math.pi * 2 + spin
			local y = math.sin(k * 2.3 + spin * 2) * height * 0.35
			star(folder, CFrame.new(center + Vector3.new(math.cos(a) * radius, y, math.sin(a) * radius)) * CFrame.Angles(0, -a, spin * 2 + k),
				height * (0.07 + 0.03 * (k % 3)), color)
		end
	elseif effect == "Ice" then
		for k = 0, 8 do
			local a = k / 9 * math.pi * 2 + spin
			local base = center + Vector3.new(math.cos(a) * radius, -height * 0.45, math.sin(a) * radius)
			local len = height * (0.2 + 0.12 * (k % 3))
			shard(folder, CFrame.new(base + Vector3.new(0, len / 2, 0)) * CFrame.Angles(math.rad(14) * math.cos(a), 0, math.rad(14) * math.sin(a)), len, color)
		end
	else
		-- Sin efecto propio: anillo de brillo suave.
		local ring = piece(folder, Enum.PartType.Cylinder, Vector3.new(0.06, radius * 2, radius * 2),
			CFrame.new(center + Vector3.new(0, -height * 0.48, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.35)
		ring.Name = "Anillo"
	end
	return folder
end
-- Destello del remate: bola de luz en el puño y líneas de velocidad alrededor.
local function burst(parent, at, color, lines, scale, phase)
	local folder = Instance.new("Model")
	folder.Name = "Efecto"
	folder.Parent = parent
	phase = phase or 0
	local s = scale * (1 + 0.15 * math.sin(phase * 6))
	piece(folder, Enum.PartType.Ball, Vector3.one * 0.9 * s, CFrame.new(at), color, 0.1)
	piece(folder, Enum.PartType.Ball, Vector3.one * 1.5 * s, CFrame.new(at), color, 0.6)
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2 + phase
		local len = (k % 2 == 0 and 1.6 or 1.05) * s
		local dir = Vector3.new(math.cos(a), math.sin(a), 0)
		local mid = at + dir * (0.75 * s + len / 2)
		piece(folder, nil, Vector3.new(0.07 * s, 0.07 * s, len), CFrame.lookAt(mid, mid + dir) , lines)
	end
	return folder
end
-- Haz de luz de la entrada: cono translúcido desde arriba y círculo en el piso.
local function spotlight(parent, center, height, color)
	local folder = Instance.new("Model")
	folder.Name = "Haz"
	folder.Parent = parent
	piece(folder, Enum.PartType.Cylinder, Vector3.new(0.05, height * 1.05, height * 1.05),
		CFrame.new(center + Vector3.new(0, -height * 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.45)
	piece(folder, Enum.PartType.Cylinder, Vector3.new(height * 1.6, height * 0.7, height * 0.7),
		CFrame.new(center + Vector3.new(0, height * 0.3, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.85)
	return folder
end

---------------------------------------------------------------- vista
local function frame(view, model, distanceScale)
	local cf, size = model:GetBoundingBox()
	local cam = view.CurrentCamera or Instance.new("Camera")
	cam.FieldOfView = 30
	local fit = math.max(size.Y, size.X * 1.1) * 0.5 / math.tan(math.rad(15)) * (distanceScale or 1) * 0.98
	-- La figura mira a -Z: la cámara va de frente, un poco de lado y arriba.
	local dir = Vector3.new(math.sin(math.rad(22)), 0.12, -math.cos(math.rad(22))).Unit
	cam.CFrame = CFrame.lookAt(cf.Position + dir * fit, cf.Position)
	cam.Parent = view
	view.CurrentCamera = cam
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

local function decorate(fig, kind, item, phase)
	local old = fig.model:FindFirstChild("Efecto")
	if old then old:Destroy() end
	local root = fig.model:FindFirstChild("HumanoidRootPart")
	local center = root and root.Position or Vector3.zero
	local _, size = fig.model:GetBoundingBox()
	local height = math.max(size.Y, 4)
	if kind == "Remate" then
		local hand = fig.model:FindFirstChild("RightHand")
		local at = hand and hand.Position or center
		burst(fig.model, at + Vector3.new(0, 0, -0.4), item.Color or Color3.new(1, 1, 1), item.Lines or Color3.new(1, 1, 1), height / 5, phase)
	elseif kind == "Aura" and not item.Default then
		effectShape(fig.model, item.Effect, center + Vector3.new(0, height * 0.05, 0), height, item.Color, phase)
	elseif kind == "Entrada" and not item.Default then
		if not fig.model:FindFirstChild("Haz") then spotlight(fig.model, center, height, item.Color) end
		effectShape(fig.model, item.Effect, center, height * 0.75, item.Color, phase)
	elseif kind == "Entrada" then
		if not fig.model:FindFirstChild("Haz") then spotlight(fig.model, center, height, Color3.fromRGB(255, 240, 210)) end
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
	local fig = build(options.Silhouette)
	if not fig then return view, function() end end
	fig.model.Parent = world
	local clipName, at = clipFor(kind, item)
	local data = clipData(clipName) or clipData("Guardia")
	local rootCF = CFrame.new(0, 3, 0)
	local function show(fraction, phase)
		if data then pose(fig, sample(data, fraction), rootCF) end
		decorate(fig, kind, item, phase or 0)
	end
	show(at, 0)
	-- Encuadre: el boxeador (el haz de la entrada y el aura alrededor no cuentan; el destello del remate sí).
	local hidden = {}
	for _, name in ipairs(kind == "Remate" and {} or { "Haz", "Efecto" }) do
		local x = fig.model:FindFirstChild(name)
		if x then x.Parent = nil table.insert(hidden, x) end
	end
	frame(view, fig.model, (options.Distance or 1) * ((kind == "Aura" or kind == "Entrada") and 1.2 or 1))
	for _, x in ipairs(hidden) do x.Parent = fig.model end
	if not options.Animated then return view, function() end end
	-- Animada: el clip se repite a su velocidad y el efecto gira.
	local started = os.clock()
	local length = data and data.Length or 2
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not view.Parent then connection:Disconnect() return end
		if not view.Visible then return end
		local t = os.clock() - started
		show(kind == "Aura" and (t / length) or (t / length), t)
	end)
	return view, function() if connection then connection:Disconnect() end end
end

function Figure.Silhouette(view, on) paintSilhouette(view, on) end

return Figure
