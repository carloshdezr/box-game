-- Acabado visual del club (revisión visual 2026-12-08): techo con vigas y lámparas, paredes de ladrillo con
-- zoclo, ventanas, puerta de entrada, pósters de peleas, banderines, gradas con público, recepción con lockers
-- y trofeos, y equipo de box de adorno. Solo decoración: no toca estaciones, zonas ni el ring (FightService).
-- Todo se arma con piezas desde el repo (sin modelos externos). Las piezas de adorno no chocan ni se
-- detectan con rayos, salvo las que forman paredes, techo, mostrador, gradas y lockers.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local SignKit = require(ReplicatedStorage.SignKit)
local Decor = {}
local LightConfig = require(ReplicatedStorage.Config.Lighting)

local C = Theme.Gym
local O = Building.Origin
local W, N, S, H = Building.HalfWidth, Building.North, Building.South, Building.WallHeight
local FLOOR = 0.5 -- altura del piso sobre Origin
local BOX = Building.Zones.Box
-- Planta en T: el tramo de rings (de HALLZ al fondo) es más angosto que el lobby y el gym.
local HW = Building.HallHalfWidth or W
local HALLZ = Building.RingHallZ or N
local function halfWidthAt(z) return z < HALLZ and HW or W end

local function part(parent, name, size, cframe, color, material, solid)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, CFrame.new(O) * cframe
	p.Anchored, p.Color = true, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanQuery, p.CanTouch = solid == true, solid == true, false
	if not solid and size.Magnitude < 3 then p.CastShadow = false end
	p.Parent = parent
	return p
end
local function at(x, y, z) return CFrame.new(x, y, z) end
local function shaped(p, shape)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = shape, p
	return p
end
local function cylinderY(parent, name, diameter, height, cframe, color, material, solid)
	-- Cilindro de pie (los cilindros de Roblox van a lo largo de X).
	local p = part(parent, name, Vector3.new(height, diameter, diameter), cframe * CFrame.Angles(0, 0, math.pi / 2), color, material, solid)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function ball(parent, name, diameter, cframe, color, material)
	local p = part(parent, name, Vector3.one * diameter, cframe, color, material)
	p.Shape = Enum.PartType.Ball
	return p
end
-- Interfaz sobre una cara de una pieza. build(frame) dibuja dentro. light=true: no le afecta la luz (brilla).
local function surface(p, face, pixels, build, light)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, pixels or 40
	gui.LightInfluence = light and 0 or 1
	gui.Brightness = light and 1.4 or 1
	gui.Parent = p
	build(gui)
	return gui
end
local function text(parent, value, props)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Text, label.TextScaled = 1, value, true
	label.Font, label.TextColor3 = Enum.Font.MontserratBlack, Color3.new(1, 1, 1)
	label.Size, label.Position = UDim2.fromScale(1, 1), UDim2.new()
	for k, v in pairs(props or {}) do label[k] = v end
	label.Parent = parent
	return label
end
local function stroke(label, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Parent = color or Color3.new(0, 0, 0), thickness or 3, label
	return s
end
local function gradient(parent, a, b, rotation)
	local g = Instance.new("UIGradient")
	g.Color, g.Rotation, g.Parent = ColorSequence.new(a, b), rotation or 90, parent
	return g
end
local function frame(parent, color, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel, f.BackgroundColor3 = 0, color
	f.Size = UDim2.fromScale(1, 1)
	for k, v in pairs(props or {}) do f[k] = v end
	f.Parent = parent
	return f
end

---------------------------------------------------------------- techo, vigas y lámparas
local function ceiling(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Techo", root
	-- Techo en dos mitades con un tragaluz sobre el pasillo central (2026-12-13, como el gym): entra el sol.
	local sky = Building.Windows and Building.Windows.SkylightHalf or 0
	local function roof(name, half, z0, z1)
		local len = z1 - z0 + 2
		if sky <= 0 then
			part(folder, name, Vector3.new(half * 2 + 2, 1, len), at(0, H + 0.5, (z0 + z1) / 2), C.Ceiling, Enum.Material.Concrete, true)
			return
		end
		local w = half + 1 - sky
		for _, side in ipairs({ -1, 1 }) do
			part(folder, name, Vector3.new(w, 1, len), at(side * (sky + w / 2), H + 0.5, (z0 + z1) / 2), C.Ceiling, Enum.Material.Concrete, true)
			-- Bisel de la orilla del tragaluz (sin canto recto).
			local bevel = Instance.new("WedgePart")
			bevel.Name, bevel.Anchored, bevel.CanCollide, bevel.CanQuery, bevel.CanTouch = "BiselTragaluz", true, false, false, false
			bevel.Size, bevel.Color, bevel.Material = Vector3.new(len, 0.6, 0.6), C.Steel, Enum.Material.Metal
			bevel.CFrame = CFrame.new(O + Vector3.new(side * (sky + 0.3), H - 0.3, (z0 + z1) / 2)) * CFrame.Angles(0, side > 0 and math.pi / 2 or -math.pi / 2, 0) * CFrame.Angles(0, 0, 0)
			bevel.Parent = folder
		end
		local glass = part(folder, "Tragaluz", Vector3.new(sky * 2, 0.2, len), at(0, H + 0.9, (z0 + z1) / 2), Color3.fromRGB(208, 225, 231), Enum.Material.Glass, true)
		glass.Transparency, glass.CastShadow = 0.8, false
		for z = z0 + 6, z1 - 2, 12 do -- costillas del tragaluz: dejan sombras rayadas en el pasillo
			part(folder, "CostillaTragaluz", Vector3.new(sky * 2, 0.5, 0.5), at(0, H + 0.6, z), C.Steel, Enum.Material.Metal)
		end
	end
	roof("Techo", W, HALLZ, S)
	if HALLZ > N then roof("TechoRings", HW, N, HALLZ) end
	for x = -W + 4, W - 4, 12 do
		local from = math.abs(x) < HW - 1 and N or HALLZ
		part(folder, "Viga", Vector3.new(0.9, 1.4, S - from), at(x, H - 0.7, (from + S) / 2), C.Steel, Enum.Material.DiamondPlate)
	end
	for z = N + 10, S - 5, 20 do
		part(folder, "Travesano", Vector3.new(halfWidthAt(z) * 2, 0.8, 0.7), at(0, H - 1.8, z), C.Steel, Enum.Material.Metal)
	end
	-- Lámparas colgantes industriales. Sobre los rings no: ahí van los focos de cada ring.
	local function overRing(x, z)
		for _, ring in ipairs(Building.Rings) do
			if math.abs(x - ring.X) < ring.Size / 2 + 2 and math.abs(z - ring.Z) < ring.Size / 2 + 2 then return true end
		end
		return false
	end
	-- Lobby y gym: cuadrícula completa. Tramo de rings: dos líneas entre el pasillo y las bancas (cada 20)
	-- y una más tenue detrás de las gradas (cada 40); los rings ya traen sus focos.
	local spots = {}
	for x = -W + 12, W - 12, 22 do
		for _, z in ipairs({ 72, 50, 26, 4 }) do
			table.insert(spots, { x, z, 1.15 })
		end
	end
	local hall = Building.RingHallZ
	local lane = (Building.Corridor and Building.Corridor.HalfWidth or 10) + 6
	for z = hall - 12, N + 8, -19 do
		for _, x in ipairs({ -lane, lane }) do
			if not overRing(x, z) then table.insert(spots, { x, z, 1.15 }) end
		end
	end
	for z = hall - 24, N + 8, -38 do
		for _, x in ipairs({ -(HW - 8), HW - 8 }) do table.insert(spots, { x, z, 0.9 }) end
	end
	for _, s in ipairs(spots) do
		local x, z = s[1], s[2]
		local y = H - 8
		part(folder, "Cable", Vector3.new(0.2, H - y, 0.2), at(x, y + (H - y) / 2, z), C.Wainscot)
		local shade = cylinderY(folder, "Pantalla", 2.6, 1, at(x, y, z), C.Wainscot, Enum.Material.Metal)
		shade.CastShadow = false
		local bulb = part(folder, "Foco", Vector3.new(2.1, 0.12, 2.1), at(x, y - 0.55, z), Color3.fromRGB(255, 236, 200), Enum.Material.Neon)
		bulb.Shape = Enum.PartType.Cylinder
		bulb.CFrame = CFrame.new(O + Vector3.new(x, y - 0.55, z)) * CFrame.Angles(0, 0, math.pi / 2)
		local light = Instance.new("SpotLight")
		light.Name, light.Face, light.Angle, light.Range = "Luz", Enum.NormalId.Left, 95, 26
		light.Brightness, light.Color, light.Shadows = s[3], LightConfig.FixtureColor, false
		light.Parent = bulb
	end
end

---------------------------------------------------------------- paredes: zoclo, franjas, ventanas
local function walls(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Paredes", root
	local band, stripe = 4.5, 0.45
	-- Cara interior de cada pared: { centro, largo, normal hacia dentro }
	local faces = {
		-- Pared del fondo (detrás de la fila de rings) y paredes laterales.
		{ Vector3.new(0, 0, N + 0.5), HW * 2, Vector3.new(0, 0, 1) },
		{ Vector3.new(-W + 0.5, 0, (HALLZ + S) / 2), S - HALLZ, Vector3.new(1, 0, 0) },
		{ Vector3.new(W - 0.5, 0, (HALLZ + S) / 2), S - HALLZ, Vector3.new(-1, 0, 0) },
		{ Vector3.new(-HW + 0.5, 0, (N + HALLZ) / 2), HALLZ - N, Vector3.new(1, 0, 0) },
		{ Vector3.new(HW - 0.5, 0, (N + HALLZ) / 2), HALLZ - N, Vector3.new(-1, 0, 0) },
	}
	if W > HW then
		-- Paredes de la esquina de la T (miran al gym, hacia el sur).
		for _, side in ipairs({ -1, 1 }) do
			table.insert(faces, { Vector3.new(side * (HW + W) / 2, 0, HALLZ + 0.5), W - HW, Vector3.new(0, 0, 1) })
		end
	end
	local door = Building.DoorWidth / 2
	for _, side in ipairs({ -1, 1 }) do
		table.insert(faces, { Vector3.new(side * (door + (W - door) / 2), 0, S - 0.5), W - door, Vector3.new(0, 0, -1) })
	end
	-- Pared de la zona de box (las dos caras), sin el arco.
	local arch = Building.BoxArches[1].Width / 2
	for _, side in ipairs({ -1, 1 }) do
		for _, normal in ipairs({ -1, 1 }) do
			table.insert(faces, { Vector3.new(side * (arch + (W - arch) / 2), 0, BOX.MaxZ + normal * 0.5), W - arch, Vector3.new(0, 0, normal) })
		end
	end
	for _, f in ipairs(faces) do
		local center, length, normal = f[1], f[2], f[3]
		local along = normal.Z ~= 0 and Vector3.new(length, 0, 0) or Vector3.new(0, 0, length)
		local function strip(name, height, y, depth, color, material)
			local size = Vector3.new(math.max(along.X, depth), height, math.max(along.Z, depth))
			part(folder, name, size, CFrame.new(center + normal * depth / 2 + Vector3.new(0, y, 0)), color, material, true)
		end
		strip("Zoclo", band, FLOOR + band / 2, 0.25, C.Wainscot, Enum.Material.Concrete)
		strip("FranjaRoja", stripe, FLOOR + band + stripe / 2, 0.3, C.AccentRed)
		strip("FranjaDorada", 0.15, FLOOR + band + stripe + 0.1, 0.3, C.Gold, Enum.Material.Metal)
	end
	-- Ventanas grandes (huecos reales, Config/Gym → Windows; los muros los arma GymService): marco con bisel,
	-- parteluces que dejan sombras en el piso, repisa y un rayo de luz suave en las del lado del sol.
	local Win = Building.Windows
	local sun = game:GetService("Lighting"):GetSunDirection()
	local rays = 0
	local function trim(cf, inward, sunny)
		-- cf: centro del hueco mirando hacia dentro del edificio.
		local w, h = Win.Width, Win.Top - Win.Bottom
		for _, dx in ipairs({ -1, 1 }) do
			part(folder, "MarcoVentana", Vector3.new(0.5, h, 1.3), cf * CFrame.new(dx * (w / 2 - 0.25), 0, 0), C.Wainscot, Enum.Material.Metal)
		end
		part(folder, "MarcoVentana", Vector3.new(w, 0.5, 1.3), cf * CFrame.new(0, h / 2 - 0.25, 0), C.Wainscot, Enum.Material.Metal)
		for i = 1, 3 do -- parteluces
			part(folder, "Parteluz", Vector3.new(0.25, h, 0.3), cf * CFrame.new(-w / 2 + i * w / 4, 0, 0), C.Wainscot, Enum.Material.Metal)
		end
		part(folder, "Travesano", Vector3.new(w, 0.25, 0.3), cf * CFrame.new(0, h * 0.18, 0), C.Wainscot, Enum.Material.Metal)
		-- Repisa biselada (cuña): canto suave hacia dentro.
		local sill = Instance.new("WedgePart")
		sill.Name, sill.Anchored, sill.CanCollide, sill.CanQuery, sill.CanTouch = "Repisa", true, false, false, false
		sill.Size, sill.Color, sill.Material = Vector3.new(w + 1, 0.45, 1), C.Cream, Enum.Material.Concrete
		sill.CFrame = CFrame.new(O) * cf * CFrame.new(0, -h / 2 - 0.22, -0.9) * CFrame.Angles(0, math.pi, 0)
		sill.Parent = folder
		if sunny and rays < (LightConfig.WindowRays.MaxCount or 8) then
			rays += 1
			-- Rayo suave en la dirección del sol (Beam: no es luz real, solo el polvo iluminado).
			local cfg = LightConfig.WindowRays
			local glassPos = (CFrame.new(O) * cf).Position
			local a = Instance.new("Attachment") a.WorldPosition = glassPos a.Parent = workspace.Terrain
			local b = Instance.new("Attachment") b.WorldPosition = glassPos - sun * cfg.Length a.Name, b.Name = "RayoA", "RayoB" b.Parent = workspace.Terrain
			local beam = Instance.new("Beam") beam.Name = "RayoVentana" beam.Attachment0 = a beam.Attachment1 = b beam.FaceCamera = true
			beam.Width0, beam.Width1, beam.LightEmission, beam.LightInfluence = cfg.Width, cfg.Width * 1.5, 0.25, 1
			beam.Segments = 2
			beam.Color = ColorSequence.new(Color3.fromRGB(255, 240, 214))
			beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, cfg.Transparency), NumberSequenceKeypoint.new(1, 1) })
			beam.Parent = folder
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs(Win.Side) do
			local x = side * (halfWidthAt(z) - 0.75)
			local inward = Vector3.new(-side, 0, 0)
			local cf = CFrame.lookAt(Vector3.new(x, FLOOR + (Win.Bottom + Win.Top) / 2 - 0.5, z), Vector3.new(x, FLOOR + (Win.Bottom + Win.Top) / 2 - 0.5, z) + inward)
			trim(cf, inward, inward:Dot(Vector3.new(-sun.X, 0, -sun.Z)) > 0.2)
		end
	end
	for _, x in ipairs(Win.Entrance) do
		local cf = CFrame.lookAt(Vector3.new(x, FLOOR + (Win.Bottom + Win.Top) / 2 - 0.5, S - 0.75), Vector3.new(x, FLOOR + (Win.Bottom + Win.Top) / 2 - 0.5, S - 2))
		trim(cf, Vector3.new(0, 0, -1), Vector3.new(0, 0, -1):Dot(Vector3.new(-sun.X, 0, -sun.Z)) > 0.2)
	end
end

---------------------------------------------------------------- pósters de peleas
local posters = {
	{ "NOCHE DE KO", "EL RAYO", "EL TORO", "SÁBADO 9 PM", C.AccentRed, Color3.fromRGB(255, 140, 40) },
	{ "TÍTULO MUNDIAL", "KID FUEGO", "LA ROCA", "12 ROUNDS", Color3.fromRGB(40, 60, 170), Color3.fromRGB(110, 200, 255) },
	{ "GUANTES DE ORO", "LA PANTERA", "EL HALCÓN", "TORNEO AMATEUR", Color3.fromRGB(180, 120, 20), Color3.fromRGB(255, 220, 90) },
	{ "REVANCHA", "TORNADO", "MARTILLO", "DOMINGO 8 PM", Color3.fromRGB(120, 30, 160), Color3.fromRGB(255, 90, 170) },
	{ "GRAN PELEA", "EL TIGRE", "EL COBRA", "CLUB DE BOXEO", Color3.fromRGB(20, 120, 90), Color3.fromRGB(120, 255, 190) },
	{ "CAMPEONATO", "BALA", "TITÁN", "PESO PESADO", Color3.fromRGB(160, 30, 40), Color3.fromRGB(255, 200, 60) },
}
local function poster(parent, cframe, data, width)
	width = width or 4.2
	local board = part(parent, "Poster", Vector3.new(width, width * 1.4, 0.08), cframe, Color3.new(1, 1, 1))
	surface(board, Enum.NormalId.Front, 60, function(gui)
		local bg = frame(gui, Color3.new(1, 1, 1))
		gradient(bg, data[5], Color3.fromRGB(16, 14, 24), 90)
		-- Rayos diagonales estilo anime.
		for i = 0, 4 do
			frame(bg, data[6], { Size = UDim2.fromScale(0.08, 1.6), Position = UDim2.fromScale(-0.2 + i * 0.32, -0.3), Rotation = 25, BackgroundTransparency = 0.82 })
		end
		local title = text(bg, data[1], { Size = UDim2.fromScale(0.92, 0.16), Position = UDim2.fromScale(0.04, 0.04), TextColor3 = data[6] })
		stroke(title, Color3.new(0, 0, 0), 4)
		local a = text(bg, data[2], { Size = UDim2.fromScale(0.9, 0.14), Position = UDim2.fromScale(0.05, 0.3) })
		stroke(a, data[5], 3)
		local vs = text(bg, "VS", { Size = UDim2.fromScale(0.4, 0.14), Position = UDim2.fromScale(0.3, 0.45), TextColor3 = C.Gold })
		stroke(vs, Color3.new(0, 0, 0), 4)
		local b = text(bg, data[3], { Size = UDim2.fromScale(0.9, 0.14), Position = UDim2.fromScale(0.05, 0.6) })
		stroke(b, data[5], 3)
		local strip = frame(bg, Color3.fromRGB(12, 12, 18), { Size = UDim2.fromScale(1, 0.14), Position = UDim2.fromScale(0, 0.82) })
		text(strip, data[4], { Size = UDim2.fromScale(0.9, 0.8), Position = UDim2.fromScale(0.05, 0.1), TextColor3 = C.Cream })
	end)
	return board
end
local function placePosters(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Posters", root
	local list = {}
	-- Pared del fondo (norte), mirando al sur, arriba de las gradas; el centro es del letrero grande.
	for i, x in ipairs({ -52, -28, 28, 52 }) do table.insert(list, { CFrame.lookAt(Vector3.new(x, 13, N + 0.6), Vector3.new(x, 13, N + 2)), i }) end
	-- Paredes laterales, debajo de las ventanas: en el gym y detrás de las gradas de los rings.
	for i, z in ipairs({ 17, -1, -49, -87, -125 }) do local w = halfWidthAt(z) table.insert(list, { CFrame.lookAt(Vector3.new(w - 0.6, 9, z), Vector3.new(w - 2, 9, z)), i + 2 }) end
	for i, z in ipairs({ 17, -1, -68, -106, -144 }) do local w = halfWidthAt(z) table.insert(list, { CFrame.lookAt(Vector3.new(-w + 0.6, 9, z), Vector3.new(-w + 2, 9, z)), i + 3 }) end
	-- (La pared de la zona de box ya no lleva pósters: arriba es de vidrio para ver los rings.)
	for _, item in ipairs(list) do
		poster(folder, item[1], posters[(item[2] - 1) % #posters + 1])
	end
end

---------------------------------------------------------------- banderines y estandartes
local function banners(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Banderines", root
	local colors = { C.AccentRed, Color3.new(1, 1, 1), C.AccentBlue, C.Gold }
	-- Tiras de banderitas triangulares cruzando la zona de box.
	-- Una de lado a lado sobre el gym y varias cruzando el pasillo en el tramo de rings.
	local lines = { { Vector3.new(-W + 1, 18, 0), Vector3.new(W - 1, 18, 0) } }
	local zs = {}
	for _, ring in ipairs(Building.Rings) do zs[ring.Z] = true end
	local gaps = 0
	for z in pairs(zs) do
		-- En el hueco entre un par de rings y el siguiente (2026-12-14: uno sí y uno no, la mitad de banderines).
		if zs[z - Building.RingPitch] then gaps += 1 end
		if zs[z - Building.RingPitch] and gaps % 2 == 1 then
			local mid = z - Building.RingPitch / 2
			table.insert(lines, { Vector3.new(-30, 18.5, mid), Vector3.new(30, 18.5, mid) })
		end
	end
	for _, line in ipairs(lines) do
		local a, b = line[1], line[2]
		local length = (b - a).Magnitude
		local count = math.floor(length / 3.2) -- (antes cada 2.2: escena menos pesada)
		local cord = part(folder, "Cordel", Vector3.new(length, 0.1, 0.1), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), C.Cream)
		cord.CastShadow = false
		for i = 1, count do
			local t = (i - 0.5) / count
			local p = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * 1.2, 0)
			local flag = Instance.new("WedgePart")
			flag.Name, flag.Anchored, flag.CanCollide, flag.CanQuery, flag.CanTouch = "Banderita", true, false, false, false
			flag.Size, flag.Color, flag.CastShadow = Vector3.new(0.05, 1.2, 1.1), colors[i % #colors + 1], false
			flag.Material = Enum.Material.Fabric
			flag.CFrame = CFrame.new(O + p - Vector3.new(0, 0.6, 0)) * CFrame.Angles(math.pi, 0, 0)
			flag.Parent = folder
		end
	end
	-- Estandartes colgando de las vigas sobre la zona de box.
	local hanging = {
		-- (2026-12-14: de 4 a 2, escena menos pesada.)
		{ -W + 5, 30, "DISCIPLINA", C.AccentBlue }, { W - 5, 2, "CORAZÓN", C.AccentBlue },
	}
	for _, h in ipairs(hanging) do
		local x, z = h[1], h[2]
		local cf = CFrame.lookAt(Vector3.new(x, 15, z), Vector3.new(x - math.sign(x), 15, z))
		part(folder, "Barra", Vector3.new(4.4, 0.25, 0.25), cf * CFrame.new(0, 3.6, 0), C.Gold, Enum.Material.Metal)
		local cloth = part(folder, "Estandarte", Vector3.new(4, 7, 0.08), cf, h[4], Enum.Material.Fabric)
		surface(cloth, Enum.NormalId.Front, 40, function(gui)
			local bg = frame(gui, h[4])
			gradient(bg, Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170), 90)
			frame(bg, C.Gold, { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromScale(0, 0.06) })
			frame(bg, C.Gold, { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromScale(0, 0.92) })
			SignKit.Sprite(bg, "StatFuerza", UDim2.fromScale(0.6, 0.22), UDim2.fromScale(0.5, 0.25))
			local word = text(bg, h[3], { Size = UDim2.fromScale(0.86, 0.5), Position = UDim2.fromScale(0.07, 0.4), TextWrapped = true })
			stroke(word, Color3.new(0, 0, 0), 3)
		end)
	end
end

---------------------------------------------------------------- gradas con público junto al ring
-- Solo marca el lugar; DetallePass sienta ahí a una persona con el cuerpo del juego.
local function spectator(parent, cframe, seed)
	local seat = part(parent, "LugarPublico", Vector3.new(0.2, 0.2, 0.2), cframe, Color3.new())
	seat.Transparency = 1
	seat:SetAttribute("Semilla", seed)
end

---------------------------------------------------------------- equipo de box de adorno
local function equipment(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Equipo", root
	-- Repisa de guantes colgados en la pared de la zona de box (cara norte), a los lados del arco.
	for _, x in ipairs({ -50, 50 }) do
		local z = BOX.MaxZ - 0.7
		part(folder, "Tablero", Vector3.new(8, 3.2, 0.3), at(x, 6.5, z), C.Wood, Enum.Material.WoodPlanks)
		for i = 0, 3 do
			local color = ({ C.AccentRed, C.AccentBlue, Color3.fromRGB(30, 30, 36), C.Gold })[i + 1]
			local gx = x - 3 + i * 2
			part(folder, "Gancho", Vector3.new(0.12, 0.12, 0.6), at(gx, 7.6, z - 0.3), C.Steel, Enum.Material.Metal)
			for _, dx in ipairs({ -0.35, 0.35 }) do
				local glove = shaped(part(folder, "GuanteColgado", Vector3.new(0.75, 0.95, 0.8), at(gx + dx, 6.9, z - 0.5), color), Enum.MeshType.Sphere)
				glove.CastShadow = false
				part(folder, "Puno", Vector3.new(0.55, 0.3, 0.55), at(gx + dx, 6.35, z - 0.5), Color3.new(1, 1, 1))
			end
		end
		-- Balones medicinales y pesas rusas en el piso, junto a la pared.
		for i = 0, 2 do
			ball(folder, "BalonMedicinal", 1.3, at(x - 2.5 + i * 2.5, FLOOR + 0.65, z - 1.6), ({ C.AccentRed, Color3.fromRGB(40, 40, 46), C.AccentBlue })[i + 1], Enum.Material.Fabric)
		end
	end
	-- Banca de esquina y toallas, bancos de descanso dentro de la zona de box (pegados a la pared oeste, al sur).
	for _, z in ipairs({ 20, 28 }) do
		part(folder, "Banca", Vector3.new(2, 0.4, 6), at(-W + 2.2, FLOOR + 1.6, z), C.Wood, Enum.Material.WoodPlanks, true)
		part(folder, "PataBanca", Vector3.new(1.6, 1.4, 0.3), at(-W + 2.2, FLOOR + 0.7, z - 2.5), C.Steel, Enum.Material.Metal)
		part(folder, "PataBanca", Vector3.new(1.6, 1.4, 0.3), at(-W + 2.2, FLOOR + 0.7, z + 2.5), C.Steel, Enum.Material.Metal)
		part(folder, "Toalla", Vector3.new(1.4, 0.15, 1.2), at(-W + 2.2, FLOOR + 1.88, z - 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
	end
	-- Marcador del round en la pared del fondo, arriba de las gradas y abajo del letrero grande.
	local board = part(folder, "Marcador", Vector3.new(12, 2.6, 0.4), at(0, 12, N + 0.8), Color3.fromRGB(16, 16, 22))
	surface(board, Enum.NormalId.Back, 40, function(gui)
		local bg = frame(gui, Color3.fromRGB(14, 14, 20))
		text(bg, "ROUND 1 · 3:00", { Size = UDim2.fromScale(0.9, 0.7), Position = UDim2.fromScale(0.05, 0.15), TextColor3 = Color3.fromRGB(255, 70, 60), Font = Enum.Font.Arcade })
	end, true)
	-- Reloj en la pared este de la recepción.
	local clock = part(folder, "Reloj", Vector3.new(0.2, 2.6, 2.6), at(W - 0.65, 17, 40), Color3.new(1, 1, 1))
	clock.Shape = Enum.PartType.Cylinder
	surface(clock, Enum.NormalId.Left, 40, function(gui)
		-- Las 9:00: marcas y dos manecillas.
		local function hand(angle, from, length, width)
			local a = math.rad(angle)
			local mid = from + length / 2
			frame(gui, Color3.fromRGB(24, 26, 34), { AnchorPoint = Vector2.new(0.5, 0.5), Rotation = angle, Size = UDim2.fromScale(width, length), Position = UDim2.fromScale(0.5 + math.sin(a) * mid, 0.5 - math.cos(a) * mid) })
		end
		for i = 0, 11 do hand(i * 30, 0.4, i % 3 == 0 and 0.08 or 0.04, 0.02) end
		hand(0, 0, 0.34, 0.025)
		hand(270, 0, 0.22, 0.04)
	end)
end

---------------------------------------------------------------- entrada y zona de descanso
local function lobby(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Recepcion", root
	local door = Building.DoorWidth / 2
	-- Puerta de vidrio esmerilado, cerrada (el club es todo el mapa).
	part(folder, "Marco", Vector3.new(Building.DoorWidth, 0.8, 1.2), at(0, 12 - 0.4, S), C.Wainscot, Enum.Material.Metal, true)
	for _, x in ipairs({ -door + 0.4, 0, door - 0.4 }) do
		part(folder, "MarcoPuerta", Vector3.new(0.8, 12, 1.2), at(x, 6, S), C.Wainscot, Enum.Material.Metal, true)
	end
	for _, side in ipairs({ -1, 1 }) do
		local x = side * door / 2
		local panel = part(folder, "Puerta", Vector3.new(door - 1.2, 11, 0.3), at(x, 5.8, S), Color3.fromRGB(205, 225, 240), Enum.Material.Glass, true)
		panel.Transparency = 0.15
		panel.Reflectance = 0.15
		part(folder, "Jaladera", Vector3.new(0.25, 3, 0.25), at(-side * 0.9, 5.5, S - 0.45), C.Gold, Enum.Material.Metal)
		surface(panel, Enum.NormalId.Back, 40, function(gui)
			local label = text(gui, side < 0 and "CLUB" or "BOXEO", { Size = UDim2.fromScale(0.8, 0.12), Position = UDim2.fromScale(0.1, 0.32), TextColor3 = C.Navy })
		end)
	end
	-- Tapete de bienvenida y alfombra con el logo.
	part(folder, "TapeteEntrada", Vector3.new(14, 0.08, 3), at(0, FLOOR + 0.04, S - 2.5), C.Rubber, Enum.Material.Fabric)
	local rug = part(folder, "Alfombra", Vector3.new(10, 0.06, 12), at(0, FLOOR + 0.08, 56) * CFrame.Angles(0, -math.pi / 2, 0), C.AccentRed, Enum.Material.Fabric)
	surface(rug, Enum.NormalId.Top, 20, function(gui)
		local bg = frame(gui, C.AccentRed)
		local inner = frame(bg, C.Navy, { Size = UDim2.fromScale(0.92, 0.88), Position = UDim2.fromScale(0.04, 0.06) })
		local logo = text(inner, "CLUB DE BOXEO", { Size = UDim2.fromScale(0.86, 0.4), Position = UDim2.fromScale(0.07, 0.3), TextColor3 = C.Gold })
		stroke(logo, Color3.new(0, 0, 0), 2)
	end)
	-- Mostrador de recepción (este).
	part(folder, "Mostrador", Vector3.new(10, 3.6, 2.4), at(38, FLOOR + 1.8, 40), C.Wood, Enum.Material.WoodPlanks, true)
	part(folder, "MostradorLado", Vector3.new(2.4, 3.6, 6), at(44.2, FLOOR + 1.8, 43), C.Wood, Enum.Material.WoodPlanks, true)
	part(folder, "Cubierta", Vector3.new(10.4, 0.3, 2.8), at(38, FLOOR + 3.75, 40), C.Wainscot, Enum.Material.Marble, true)
	local front = part(folder, "FrenteMostrador", Vector3.new(9.6, 1.4, 0.1), at(38, FLOOR + 2.2, 38.75), C.AccentRed)
	surface(front, Enum.NormalId.Front, 40, function(gui)
		text(gui, "RECEPCIÓN", { TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.1, 0.1) })
	end)
	part(folder, "Pantalla", Vector3.new(1.8, 1.2, 0.15), at(37, FLOOR + 4.6, 40.3), Color3.fromRGB(20, 22, 30))
	part(folder, "Campana", Vector3.new(0.6, 0.3, 0.6), at(40, FLOOR + 4.05, 40), C.Gold, Enum.Material.Metal)
	-- Lockers en la pared oeste.
	for i = 0, 7 do
		local z = 38.5 + i * 1.9
		part(folder, "Locker", Vector3.new(1.8, 7, 1.8), at(-W + 1.5, FLOOR + 3.5, z), i % 2 == 0 and C.AccentBlue or Color3.fromRGB(32, 70, 170), Enum.Material.Metal, true)
		part(folder, "Rejilla", Vector3.new(0.05, 0.9, 1.2), at(-W + 2.42, FLOOR + 6, z), C.Wainscot)
		part(folder, "Manija", Vector3.new(0.1, 0.6, 0.15), at(-W + 2.45, FLOOR + 3.6, z + 0.6), C.Gold, Enum.Material.Metal)
	end
	part(folder, "BancaLockers", Vector3.new(2, 0.4, 12), at(-W + 4.6, FLOOR + 1.4, 45), C.Wood, Enum.Material.WoodPlanks, true)
	-- Máquina expendedora y garrafón de agua.
	part(folder, "Expendedora", Vector3.new(3.2, 6.5, 2.4), at(W - 2, FLOOR + 3.25, 49), C.AccentRed, Enum.Material.SmoothPlastic, true)
	local glass = part(folder, "Vitrina", Vector3.new(0.1, 4, 2), at(W - 3.65, FLOOR + 3.8, 49), Color3.fromRGB(140, 220, 255), Enum.Material.Glass)
	glass.Transparency = 0.2
	surface(glass, Enum.NormalId.Left, 30, function(gui)
		local bg = frame(gui, Color3.fromRGB(20, 40, 60))
		local grid = Instance.new("UIGridLayout")
		grid.CellSize, grid.CellPadding, grid.Parent = UDim2.fromScale(0.28, 0.2), UDim2.fromScale(0.05, 0.05), bg
		for i = 1, 12 do frame(bg, ({ C.Gold, Color3.fromRGB(60, 200, 120), C.AccentBlue, Color3.fromRGB(255, 120, 40) })[i % 4 + 1]) end
	end, true)
	part(folder, "Garrafon", Vector3.new(1.4, 3.6, 1.4), at(W - 2, FLOOR + 1.8, 53.2), Color3.fromRGB(235, 240, 245), Enum.Material.SmoothPlastic, true)
	local water = cylinderY(folder, "Agua", 1.3, 1.6, at(W - 2, FLOOR + 4.4, 53.2), Color3.fromRGB(120, 200, 255), Enum.Material.Glass)
	water.Transparency = 0.3
	-- Vitrina de trofeos en la pared de la zona de box (cara sur, mirando a la recepción).
	local shelfZ = BOX.MaxZ + 1.2
	for _, x in ipairs({ -20, 20 }) do
		part(folder, "Vitrina", Vector3.new(8, 0.3, 1.6), at(x, 3.6, shelfZ), C.Wood, Enum.Material.WoodPlanks)
		part(folder, "Vitrina", Vector3.new(8, 0.3, 1.6), at(x, 5.8, shelfZ), C.Wood, Enum.Material.WoodPlanks)
		for i = 0, 2 do
			for _, y in ipairs({ 3.75, 5.95 }) do
				local tx = x - 2.6 + i * 2.6
				part(folder, "BaseTrofeo", Vector3.new(0.8, 0.35, 0.8), at(tx, y + 0.18, shelfZ), Color3.fromRGB(30, 30, 36))
				cylinderY(folder, "Copa", 0.18, 0.5, at(tx, y + 0.6, shelfZ), C.Gold, Enum.Material.Metal)
				local cup = cylinderY(folder, "CopaArriba", 0.75, 0.6, at(tx, y + 1.15, shelfZ), C.Gold, Enum.Material.Metal)
				cup.Reflectance = 0.25
				for _, side in ipairs({ -1, 1 }) do
					local handle = part(folder, "Asa", Vector3.new(0.12, 0.45, 0.45), at(tx + side * 0.42, y + 1.18, shelfZ), C.Gold, Enum.Material.Metal)
					handle.Shape = Enum.PartType.Cylinder
				end
			end
		end
	end
	-- Sala de espera: sillón, mesa de centro con revistas y letrero de inscripciones.
	local sofaX, sofaZ = -34, 38.6
	part(folder, "Sillon", Vector3.new(9, 1.4, 2.6), at(sofaX, FLOOR + 0.7, sofaZ), C.AccentBlue, Enum.Material.Fabric, true)
	part(folder, "Respaldo", Vector3.new(9, 2.2, 0.8), at(sofaX, FLOOR + 1.9, sofaZ - 1.1), C.AccentBlue, Enum.Material.Fabric, true)
	for _, side in ipairs({ -1, 1 }) do
		part(folder, "Brazo", Vector3.new(0.8, 2, 2.6), at(sofaX + side * 4.1, FLOOR + 1, sofaZ), Color3.fromRGB(32, 70, 170), Enum.Material.Fabric, true)
	end
	for i = -1, 1 do
		part(folder, "Cojin", Vector3.new(2.4, 0.4, 2), at(sofaX + i * 2.6, FLOOR + 1.6, sofaZ + 0.2), Color3.fromRGB(56, 116, 230), Enum.Material.Fabric)
	end
	part(folder, "MesaCentro", Vector3.new(4.5, 0.3, 2.2), at(sofaX, FLOOR + 1.2, sofaZ + 3.4), C.Wood, Enum.Material.WoodPlanks, true)
	for _, dx in ipairs({ -2, 2 }) do part(folder, "PataMesa", Vector3.new(0.3, 1, 1.8), at(sofaX + dx, FLOOR + 0.5, sofaZ + 3.4), C.Steel, Enum.Material.Metal) end
	part(folder, "Revista", Vector3.new(1, 0.06, 1.3), at(sofaX - 0.8, FLOOR + 1.38, sofaZ + 3.3) * CFrame.Angles(0, 0.3, 0), C.AccentRed)
	part(folder, "Revista", Vector3.new(1, 0.06, 1.3), at(sofaX + 0.9, FLOOR + 1.38, sofaZ + 3.5) * CFrame.Angles(0, -0.2, 0), C.Gold)
	local stand = part(folder, "Inscripciones", Vector3.new(3, 4.2, 0.2), at(30, FLOOR + 3.4, 45) * CFrame.Angles(0, math.rad(-20), 0), C.Navy, Enum.Material.SmoothPlastic, true)
	part(folder, "PieLetrero", Vector3.new(1.6, 1.2, 1), at(30, FLOOR + 0.6, 45), C.Steel, Enum.Material.Metal, true)
	surface(stand, Enum.NormalId.Back, 50, function(gui)
		local bg = frame(gui, C.Navy)
		frame(bg, C.Gold, { Size = UDim2.new(1, 0, 0.06, 0) })
		SignKit.Sprite(bg, "StatFuerza", UDim2.fromScale(0.5, 0.25), UDim2.fromScale(0.5, 0.23))
		stroke(text(bg, "¡ENTRENA HOY!", { Size = UDim2.fromScale(0.9, 0.18), Position = UDim2.fromScale(0.05, 0.4), TextColor3 = C.Gold }), Color3.new(0, 0, 0), 2)
		text(bg, "Costal · Pera · Cuerda · Esquives · Ring", { Size = UDim2.fromScale(0.86, 0.26), Position = UDim2.fromScale(0.07, 0.62), TextColor3 = C.Cream, TextWrapped = true })
	end)
	-- Plantas en macetas.
	for _, p in ipairs({ { -W + 2.5, 60 }, { -16, 78 }, { 16, 78 }, { W - 6, 37 }, { -W + 2.5, 36.8 }, { -W + 3, 80 }, { W - 3, 80 }, { -16, 40 }, { 16, 40 } }) do
		cylinderY(folder, "Maceta", 1.6, 1.4, at(p[1], FLOOR + 0.7, p[2]), Color3.fromRGB(196, 110, 70), Enum.Material.Concrete)
		local leaves = ball(folder, "Planta", 2.4, at(p[1], FLOOR + 2.4, p[2]), C.Plant, Enum.Material.Grass)
		leaves.Size = Vector3.new(2.4, 2.8, 2.4)
		leaves.Shape = Enum.PartType.Ball
	end
end

---------------------------------------------------------------- arena del norte (rings 2 y 3)
-- Techo, lámparas, marco de la puerta con letrero y gradas vacías para que los jugadores vean las peleas.
-- Cada grada es de escalones de adorno con una rampa invisible encima (en la zona de box no se salta).
local function stand(folder, center, length, rows, facing, seed, crowd)
	-- facing: hacia dónde mira el público (vector unitario en x o z). La fila 1 es la de enfrente (más baja).
	local depth, rise = 3, 1.2
	local side = Vector3.new(facing.Z, 0, -facing.X) -- a lo largo de la grada
	for row = 1, rows do
		local offset = -facing * (row - 0.5) * depth
		local height = row * rise
		local pos = center + offset
		local size = facing.Z ~= 0 and Vector3.new(length, height, depth) or Vector3.new(depth, height, length)
		part(folder, "EscalonArena", size, at(pos.X, FLOOR + height / 2, pos.Z), C.Wainscot, Enum.Material.Concrete, true)
		local seat = facing.Z ~= 0 and Vector3.new(length, 0.35, depth - 0.6) or Vector3.new(depth - 0.6, 0.35, length)
		local seatPos = pos - facing * 0.3
		part(folder, "AsientoArena", seat, at(seatPos.X, FLOOR + height + 0.18, seatPos.Z), row % 2 == 0 and C.AccentRed or C.AccentBlue)
		if crowd then
			for t = -length / 2 + 1.5, length / 2 - 1.5, 2.3 do
				seed += 1
				if Random.new(seed):NextNumber() < crowd then
					local spot = seatPos + side * t
					spectator(folder, CFrame.lookAt(Vector3.new(spot.X, FLOOR + height + 0.35, spot.Z), Vector3.new(spot.X, FLOOR + height + 0.35, spot.Z) + facing), seed)
				end
			end
		end
	end
	-- Rampa invisible que toca la orilla de cada escalón: empieza en el piso una fila antes de la grada
	-- y llega a la orilla de la última fila, así se sube caminando.
	local run = rows * depth
	local ramp = Instance.new("WedgePart")
	ramp.Name, ramp.Anchored, ramp.Transparency = "RampaGrada", true, 1
	ramp.Size = Vector3.new(length, rows * rise, run)
	local middle = center - facing * (run / 2 - depth)
	-- La cara alta del WedgePart está en +Z local: lookAt deja +Z atrás (lejos del ring).
	ramp.CFrame = CFrame.new(O + Vector3.new(middle.X, FLOOR + ramp.Size.Y / 2, middle.Z)) * CFrame.lookAt(Vector3.zero, facing)
	ramp.Parent = folder
	return seed
end

-- Gradas detrás de cada ring (del lado de la pared), mirando al pasillo, y gradas chicas de dos filas en el
-- espacio entre ring y ring, mirando al ring del norte. Poca gente de adorno (rendimiento: con 16 rings
-- cada persona de adorno son ~6 piezas; las gradas chicas van vacías).
local function ringStands(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Gradas", root
	local seed = 101
	local lastZ = math.huge
	for _, info in ipairs(Building.Rings) do lastZ = math.min(lastZ, info.Z) end
	for _, info in ipairs(Building.Rings) do
		local toCorridor = info.X < 0 and 1 or -1
		local back = info.X - toCorridor * (info.Size / 2 + 2)
		seed = stand(folder, Vector3.new(back, 0, info.Z), Building.StandWidth or info.Size, Building.StandRows or 4, Vector3.new(toCorridor, 0, 0), seed, 0.15)
		if info.Z > lastZ then
			-- Hueco hasta el ring siguiente (al norte): la grada chica mira hacia él.
			local nextEdge = info.Z - Building.RingPitch + info.Size / 2
			seed = stand(folder, Vector3.new(info.X, 0, nextEdge + 3), 20, 2, Vector3.new(0, 0, -1), seed, nil)
		end
	end
end

-- Bancas entre el pasillo y cada ring: dos filas escalonadas mirando al ring, en la mitad del lado del
-- pasillo que no tiene escalones (los escalones y la salida quedan libres).
local function viewing(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "AreaEspectadores", root
	for _, info in ipairs(Building.Rings) do
		local side = info.X < 0 and -1 or 1 -- lado del edificio
		local stairsSide = -math.sin(math.rad(info.Turn or 0)) -- z de los escalones respecto al centro (±1)
		local z = info.Z - stairsSide * 7
		local inner = math.abs(info.X) - info.Size / 2
		for row, d in ipairs({ 5.5, 10 }) do
			local x = side * (inner - d)
			local height = FLOOR + 1.5 + (row - 1) * 0.5
			part(folder, "BancaEspectador", Vector3.new(1.8, 0.45, 11), at(x, height, z), C.Wood, Enum.Material.WoodPlanks, true)
			part(folder, "RespaldoBanca", Vector3.new(0.3, 1.2, 11), at(x - side * 0.85, height + 0.8, z), C.Wood, Enum.Material.WoodPlanks, true)
			for _, dz in ipairs({ -4.5, 4.5 }) do
				part(folder, "PataBanca", Vector3.new(1.4, height - FLOOR, 0.3), at(x, FLOOR + (height - FLOOR) / 2, z + dz), C.Steel, Enum.Material.Metal)
			end
		end
	end
end

---------------------------------------------------------------- pasillo central
-- Alfombra roja con orillas doradas del arco del lobby al fondo, y en el piso el número de los dos rings
-- de cada par para ubicarse al caminar.
local function corridor(root)
	local info = Building.Corridor
	if not info then return end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Pasillo", root
	local length = info.MaxZ - info.MinZ
	local mid = (info.MaxZ + info.MinZ) / 2
	local width = info.HalfWidth * 2
	local rug = part(folder, "AlfombraPasillo", Vector3.new(width - 2, 0.06, length - 1), at(0, FLOOR + 0.06, mid), Color3.fromRGB(150, 38, 44), Enum.Material.Fabric)
	rug.CastShadow = false
	for _, x in ipairs({ -info.HalfWidth + 1, info.HalfWidth - 1 }) do
		local edge = part(folder, "OrillaPasillo", Vector3.new(0.6, 0.08, length - 1), at(x, FLOOR + 0.07, mid), C.Gold, Enum.Material.Metal)
		edge.CastShadow = false
	end
	local pairs_ = {}
	for i, ring in ipairs(Building.Rings) do
		local key = tostring(ring.Z)
		pairs_[key] = pairs_[key] or { Z = ring.Z }
		pairs_[key][ring.X < 0 and "L" or "R"] = i
	end
	for _, pair in pairs(pairs_) do
		-- Girada como la alfombra del lobby para que se lea de frente caminando hacia el fondo.
		local mark = part(folder, "MarcaRings", Vector3.new(7, 0.02, width - 6), at(0, FLOOR + 0.1, pair.Z) * CFrame.Angles(0, -math.pi / 2, 0), C.Gold)
		mark.Transparency = 1
		surface(mark, Enum.NormalId.Top, 20, function(gui)
			-- Una etiqueta por lado (con una sola, TextScaled la partía en dos renglones).
			for i, value in ipairs({ "◀ RING " .. (pair.L or 0), "RING " .. (pair.R or 0) .. " ▶" }) do
				local label = text(gui, value, { TextColor3 = C.Gold, Size = UDim2.fromScale(0.44, 0.42), Position = UDim2.fromScale(i == 1 and 0.03 or 0.53, 0.29),
					TextXAlignment = i == 1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right })
				stroke(label, Color3.fromRGB(60, 10, 14), 3)
			end
		end)
	end
end

---------------------------------------------------------------- murales por zona y barandal
-- Estilo del gym objetivo (docs/referencias/estilo-gym-objetivo.png): cada zona tiene un mural en el barandal
-- del fondo, mirando al gym: fondo crema con franjas del color de la zona, la silueta del ejercicio hecha con
-- piezas planas, el nombre en letras doradas con relieve y un subtítulo. Sin imágenes subidas y sin luces
-- reales (las lámparas del mural son neón).
local Poses = {
	-- Puntos en studs del mural (u a la derecha, v hacia arriba), antes de escalar.
	Costal = { hip = { -0.6, 4 }, neck = { 0.2, 7 }, head = { 0.5, 7.9 }, lElbow = { -0.3, 6 }, lHand = { 0.6, 6.8 },
		rElbow = { 1.6, 7.1 }, rHand = { 3, 7.2 }, lKnee = { -1.6, 2.2 }, lFoot = { -2.4, 0.3 }, rKnee = { 0.4, 2.1 }, rFoot = { 0.9, 0.3 } },
	Pera = { hip = { 0, 4 }, neck = { 0, 7 }, head = { 0, 7.9 }, lElbow = { -1.3, 7.3 }, lHand = { -0.5, 8.5 },
		rElbow = { 1.3, 7.3 }, rHand = { 0.6, 8.7 }, lKnee = { -0.8, 2 }, lFoot = { -1.1, 0.3 }, rKnee = { 0.8, 2 }, rFoot = { 1.1, 0.3 } },
	Cuerda = { hip = { 0, 4.6 }, neck = { 0, 7.6 }, head = { 0, 8.5 }, lElbow = { -1.4, 6.2 }, lHand = { -2, 5.2 },
		rElbow = { 1.4, 6.2 }, rHand = { 2, 5.2 }, lKnee = { -0.9, 3 }, lFoot = { -0.5, 1.4 }, rKnee = { 0.8, 2.6 }, rFoot = { 1.2, 1.2 } },
	Esquive = { hip = { -0.4, 3.4 }, neck = { 0.5, 6 }, head = { 0.9, 6.8 }, lElbow = { 0.2, 5 }, lHand = { 1.1, 6.2 },
		rElbow = { 1.3, 4.9 }, rHand = { 1.7, 5.9 }, lKnee = { -1.6, 2 }, lFoot = { -1.9, 0.3 }, rKnee = { 0.8, 1.8 }, rFoot = { 1.4, 0.3 } },
}

local function mural(folder, zone, railZ)
	local color = Theme.UI.StatColors[zone.Stat]
	local ink = color:Lerp(Color3.fromRGB(10, 12, 16), 0.86)
	local cream = Color3.fromRGB(240, 228, 202)
	local width, height = 22, 12
	local z = railZ - 0.5
	local cx = zone.X
	-- Fondo: pieza con la cara sur (Back) pintada.
	local back = part(folder, "MuralFondo", Vector3.new(width, height, 0.4), at(cx, FLOOR + height / 2, z), cream, Enum.Material.SmoothPlastic, true)
	surface(back, Enum.NormalId.Back, 12, function(gui)
		local bg = frame(gui, cream)
		bg.ClipsDescendants = true
		for i = 0, 2 do
			frame(bg, color, { Size = UDim2.fromScale(0.09, 1.8), Position = UDim2.fromScale(-0.08 + i * 0.13, -0.4), Rotation = 32, BackgroundTransparency = 0.05 + i * 0.25 })
		end
		local arch = frame(bg, color, { Size = UDim2.fromScale(0.36, 0.86), Position = UDim2.fromScale(0.05, 0.1), BackgroundTransparency = 0.82 })
		local round = Instance.new("UICorner")
		round.CornerRadius, round.Parent = UDim.new(0.5, 0), arch
		frame(bg, ink, { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 1, -10) })
	end)
	-- Silueta del ejercicio con piezas planas (delante del fondo).
	local scale = 1.05
	local u0, v0 = cx - 6, FLOOR + 0.9
	local zf = z + 0.32
	local function point(p) return Vector3.new(u0 + p[1] * scale, v0 + p[2] * scale, zf) end
	local function segment(a, b, thickness)
		local pa, pb = point(a), point(b)
		local d = pb - pa
		local length = d.Magnitude + thickness * 0.5
		local cf = CFrame.new((pa + pb) / 2) * CFrame.Angles(0, 0, math.atan2(-d.X, d.Y))
		part(folder, "Silueta", Vector3.new(thickness, length, 0.15), cf, ink)
	end
	local function disc(c, diameter)
		local p = part(folder, "Silueta", Vector3.new(0.15, diameter, diameter), CFrame.new(point(c)) * CFrame.Angles(0, math.pi / 2, 0), ink)
		p.Shape = Enum.PartType.Cylinder
	end
	local pose = Poses[zone.Pose] or Poses.Costal
	segment(pose.hip, pose.neck, 1.6 * scale)
	disc(pose.head, 1.6 * scale)
	for _, side in ipairs({ "l", "r" }) do
		segment(pose.neck, pose[side .. "Elbow"], 0.6 * scale)
		segment(pose[side .. "Elbow"], pose[side .. "Hand"], 0.55 * scale)
		disc(pose[side .. "Hand"], 0.95 * scale)
		segment(pose.hip, pose[side .. "Knee"], 0.75 * scale)
		segment(pose[side .. "Knee"], pose[side .. "Foot"], 0.65 * scale)
	end
	if zone.Pose == "Costal" then
		segment({ 4.3, 10.2 }, { 4.3, 9.2 }, 0.15)
		segment({ 4.3, 9.1 }, { 4.3, 5.3 }, 1.7) -- el costal
	elseif zone.Pose == "Pera" then
		segment({ -1.6, 10.4 }, { 1.6, 10.4 }, 0.35) -- plataforma
		disc({ 0, 9.6 }, 0.95) -- la pera
	elseif zone.Pose == "Cuerda" then
		-- La cuerda: elipse alrededor del cuerpo que pasa por las manos.
		local steps = 14
		local last
		for i = 0, steps do
			local t = i / steps * math.pi * 2
			local q = { math.sin(t) * 2.3, 5.6 + math.cos(t) * 5 }
			if last then segment(last, q, 0.14) end
			last = q
		end
	elseif zone.Pose == "Esquive" then
		for i = 0, 2 do segment({ -2.4 - i * 0.2, 6.2 - i * 0.7 }, { -1.2 - i * 0.2, 6.6 - i * 0.7 }, 0.18) end -- líneas de movimiento
	end
	-- Letras doradas con relieve (capas de texto desplazadas) y el subtítulo en una placa.
	local letters = part(folder, "LetrasZona", Vector3.new(12, 3.4, 0.6), at(cx + 4.4, FLOOR + 8.3, z + 0.5), C.Gold)
	letters.Transparency = 1
	surface(letters, Enum.NormalId.Back, 40, function(gui)
		local name = string.upper(zone.Stat)
		for i = 4, 1, -1 do
			text(gui, name, { TextColor3 = Color3.fromRGB(150 - i * 15, 96 - i * 10, 26), Position = UDim2.fromOffset(i * 3, i * 3), Size = UDim2.new(1, -12, 1, -12) })
		end
		local top = text(gui, name, { TextColor3 = Color3.fromRGB(255, 216, 128), Size = UDim2.new(1, -12, 1, -12) })
		stroke(top, Color3.fromRGB(90, 56, 12), 2)
		gradient(top, Color3.new(1, 1, 1), Color3.fromRGB(230, 200, 150), 90)
	end, true)
	local plaque = part(folder, "Subtitulo", Vector3.new(10, 1.4, 0.3), at(cx + 4.4, FLOOR + 5.6, z + 0.36), cream:Lerp(C.Wood, 0.25), Enum.Material.Wood)
	surface(plaque, Enum.NormalId.Back, 40, function(gui)
		text(gui, zone.Subtitle or "", { TextColor3 = Color3.fromRGB(40, 30, 24), Size = UDim2.fromScale(0.94, 0.7), Position = UDim2.fromScale(0.03, 0.15) })
	end)
	-- Dos lámparas de pared de neón arriba del mural (sin luz real).
	for _, du in ipairs({ -6, 6 }) do
		local x = cx + du
		part(folder, "BrazoLampara", Vector3.new(0.2, 0.2, 1.4), at(x, FLOOR + height + 0.4, z + 0.6), C.Steel, Enum.Material.Metal)
		local shade = part(folder, "PantallaPared", Vector3.new(1.6, 0.8, 1.6), at(x, FLOOR + height + 0.1, z + 1.3), Color3.fromRGB(28, 28, 32), Enum.Material.Metal)
		shaped(shade, Enum.MeshType.Sphere)
		local bulb = part(folder, "FocoPared", Vector3.new(1.1, 0.12, 1.1), at(x, FLOOR + height - 0.25, z + 1.3), Color3.fromRGB(255, 220, 150), Enum.Material.Neon)
		shaped(bulb, Enum.MeshType.Sphere)
	end
	-- Plantas a los lados del mural.
	for _, du in ipairs({ -width / 2 - 1.6, width / 2 + 1.6 }) do
		cylinderY(folder, "Maceta", 1.8, 1.6, at(cx + du, FLOOR + 0.8, z + 1.4), Color3.fromRGB(232, 228, 220), Enum.Material.Concrete)
		local leaves = ball(folder, "Planta", 2.6, at(cx + du, FLOOR + 2.7, z + 1.4), C.Plant, Enum.Material.Grass)
		leaves.Size = Vector3.new(2.6, 3.2, 2.6)
	end
end

local function zoneMurals(root)
	local railZ = Building.RailZ
	if not railZ then return end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Murales", root
	local blocked = {}
	for _, zone in ipairs(Building.StatZones or {}) do
		mural(folder, zone, railZ)
		table.insert(blocked, { zone.X - 11, zone.X + 11 })
	end
	-- Barandal: tramos entre el pasillo y la pared, sin pasar por los murales. Malla oscura sólida con
	-- pasamanos dorado y postes cada ~6 studs.
	local inner = Building.Corridor and Building.Corridor.HalfWidth or 10
	local outer = HW
	for _, side in ipairs({ -1, 1 }) do
		local cuts = {}
		for _, b in ipairs(blocked) do
			local a1, a2 = math.min(b[1] * side, b[2] * side), math.max(b[1] * side, b[2] * side)
			if a2 > inner and a1 < outer then table.insert(cuts, { math.max(a1, inner), math.min(a2, outer) }) end
		end
		table.sort(cuts, function(a, b) return a[1] < b[1] end)
		local spans, from = {}, inner
		for _, c in ipairs(cuts) do
			if c[1] > from + 0.5 then table.insert(spans, { from, c[1] }) end
			from = math.max(from, c[2])
		end
		if outer > from + 0.5 then table.insert(spans, { from, outer }) end
		for _, span in ipairs(spans) do
			local length = span[2] - span[1]
			local mid = side * (span[1] + span[2]) / 2
			local mesh = part(folder, "MallaBarandal", Vector3.new(length, 2.6, 0.12), at(mid, FLOOR + 1.6, railZ), Color3.fromRGB(26, 26, 30), Enum.Material.DiamondPlate, true)
			mesh.Transparency = 0.25
			part(folder, "Pasamanos", Vector3.new(length, 0.3, 0.4), at(mid, FLOOR + 3.1, railZ), C.Gold, Enum.Material.Metal, true)
			part(folder, "Zoclo", Vector3.new(length, 0.3, 0.3), at(mid, FLOOR + 0.2, railZ), Color3.fromRGB(26, 26, 30), Enum.Material.Metal)
			local posts = math.max(1, math.floor(length / 6))
			for i = 0, posts do
				local x = side * (span[1] + length * i / posts)
				part(folder, "PosteBarandal", Vector3.new(0.35, 3.3, 0.35), at(x, FLOOR + 1.65, railZ), Color3.fromRGB(26, 26, 30), Enum.Material.Metal)
			end
		end
	end
end

---------------------------------------------------------------- tienda de cajas (lobby)
-- Mostrador con letrero, tres cajas de exhibición de los colores de las cajas y un ProximityPrompt
-- «TiendaCajas» que abre la tienda (Crates.client.lua). Solo cosméticos.
local function crateShop(root)
	local shop = Building.Shop
	if not shop then return end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "TiendaCajas", root
	local x, z = shop.X, shop.Z
	part(folder, "Mostrador", Vector3.new(14, 3.6, 3), at(x, FLOOR + 1.8, z), C.Navy, Enum.Material.DiamondPlate, true)
	part(folder, "Cubierta", Vector3.new(14.4, 0.3, 3.4), at(x, FLOOR + 3.75, z), C.Gold, Enum.Material.Metal, true)
	local front = part(folder, "FrenteTienda", Vector3.new(13.4, 1.6, 0.1), at(x, FLOOR + 2.1, z + 1.55), C.Navy)
	front.Transparency = 1
	surface(front, Enum.NormalId.Back, 40, function(gui)
		local bg = frame(gui, C.Navy, { Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4) })
		SignKit.Skin(bg, "MarcoOro", 16)
		stroke(text(bg, "CAJAS DE GUANTES Y REMATES", { Size = UDim2.fromScale(0.9, 0.5), Position = UDim2.fromScale(0.05, 0.23), ZIndex = 3 }), Color3.new(0, 0, 0), 2)
	end)
	-- Cajas de exhibición sobre el mostrador (colores de Config/Cosmetics → Crates).
	local crates = require(ReplicatedStorage.Config.Cosmetics).Crates
	for i, crate in ipairs(crates) do
		local cx = x + (i - 2) * 4.2
		local box = part(folder, "CajaExhibicion", Vector3.new(2.4, 2.4, 2.4), at(cx, FLOOR + 5.1, z) * CFrame.Angles(0, math.rad(20 * (i - 2)), 0), crate.Color, Enum.Material.Metal)
		part(folder, "ListonCaja", Vector3.new(2.5, 2.5, 0.4), box.CFrame - O, C.Gold, Enum.Material.Metal)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Parent = crate.Color, 8, 1.2, box
	end
	-- Letrero grande colgado arriba.
	local board = part(folder, "LetreroTienda", Vector3.new(14, 3.3, 0.3), at(x, FLOOR + 9.8, z - 0.5), C.Gold)
	board.Transparency = 1
	SignKit.Board(board, { Color = Color3.fromRGB(255, 150, 40), Icon = "CajaBasica", Title = "TIENDA DE CAJAS" }, "Both", 40)
	for _, dx in ipairs({ -6, 6 }) do
		part(folder, "CableLetrero", Vector3.new(0.18, H - 11.6, 0.18), at(x + dx, 11.6 + (H - 11.6) / 2 + FLOOR, z - 0.5), C.Steel, Enum.Material.Metal)
	end
	local host = part(folder, "PuntoTienda", Vector3.new(2, 2, 2), at(x, FLOOR + 3, z + 2.5), C.Gold)
	host.Transparency, host.CanCollide = 1, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "TiendaCajas", "Ver cajas", "Tienda"
	prompt.KeyboardKeyCode, prompt.HoldDuration, prompt.MaxActivationDistance = Enum.KeyCode.E, 0.2, 10
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = host
end

-- Tres rutas desde el mismo cruce. Las franjas de suelo no tienen colisión.
local function lobbyRoutes(root)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "Rutas", root
    local V = Vector3.new
    local cup = Building.Lobby.Cup
    local x, z = cup.X, cup.Z
    local base = part(folder, "Podio", V(9, 2, 3), at(x, FLOOR+1, z), C.Navy, Enum.Material.Marble, true)
    part(folder, "Borde", V(9.2,.16,3.1), at(x,FLOOR+2,z), C.Gold, Enum.Material.Metal)
    for i = 0, 2 do
        local h = i == 1 and 2.8 or 1.4
        part(folder, "Pedestal", V(2,h,2), at(x+(i-1)*2.4,FLOOR+2.1+h/2,z), C.Steel, Enum.Material.Metal)
    end
    local medal = part(folder,"Copa",V(2.8,2,2.8),at(x,FLOOR+5.9,z),C.Gold,Enum.Material.Metal)
    medal.Shape = Enum.PartType.Ball
    for _,side in {-1,1} do
        for i=0,5 do
            local angle = math.rad(-75+30*i)
            part(folder,"Asa",V(.14,.51,.16),at(x+side*(1.15+.85*math.cos(angle)),FLOOR+5.85+.73*math.sin(angle),z)*CFrame.Angles(0,0,side*angle),C.Gold,Enum.Material.Metal)
        end
    end
    part(folder,"Labio",V(3,.28,3),at(x,FLOOR+6.45,z),C.Gold,Enum.Material.Metal)
    local sign = part(folder,"Torneos",V(13,2.8,.2),at(x,FLOOR+9,z),C.Navy,Enum.Material.Metal)
    SignKit.Board(sign,{Title="TORNEOS", Icon="Trofeo", Color=C.Gold},"Both",40)
    surface(base,Enum.NormalId.Back,36,function(gui)
        text(gui,"PRÓXIMAMENTE",{Size=UDim2.fromScale(1,1),TextColor3=C.Gold})
    end)
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name, prompt.ObjectText, prompt.ActionText = "VerTorneos", "Torneos", "Próximamente"
    prompt.RequiresLineOfSight, prompt.MaxActivationDistance, prompt.Parent = false, 9, base

    part(folder,"RutaRing",V(10,.05,34),at(0,FLOOR+.026,52),C.AccentRed,Enum.Material.Fabric)
    for _,side in {-1,1} do
        local target = side < 0 and Building.Lobby.Portal or cup
        local color = side < 0 and C.AccentBlue or C.Gold
        for _,dz in {-2,2} do
            part(folder,"Guía",V(math.abs(target.X)-6,.04,.2),at((target.X+side*6)/2,FLOOR+.042,63+dz),color,Enum.Material.Metal)
        end
        for _,offset in {0,13,16} do
            for _,d in {-1,1} do
                part(folder,"Flecha",V(1.7,.04,.38),at(side*(10+offset),FLOOR+.06,63+d*.55)*CFrame.Angles(0,side*d*.72,0),color,Enum.Material.Metal)
            end
        end
        local plate=part(folder,"Destino",V(3,.03,8),at(side*16.5,FLOOR+.06,63)*CFrame.Angles(0,-math.pi/2,0),color,Enum.Material.Metal)
        plate.Transparency=1
        surface(plate,Enum.NormalId.Top,32,function(gui)
            text(gui,side<0 and "GYM" or "TORNEOS",{Size=UDim2.fromScale(1,1),TextColor3=color})
        end)
    end
end

function Decor.Build(root)
	ceiling(root)
	walls(root)
	placePosters(root)
	banners(root)
	ringStands(root)
	viewing(root)
	corridor(root)
	zoneMurals(root)
	equipment(root)
	lobby(root)
	crateShop(root)
    lobbyRoutes(root)
end

function Decor.AnnexMural(parent,zone,cf)
 local model=Instance.new("Model") model.Name="Mural"..zone.Stat
 local definition=table.clone(zone) definition.X=0
 mural(model,definition,0)
 model:PivotTo(cf*CFrame.new(O):ToObjectSpace(model:GetPivot()))
 for _,v in model:GetDescendants() do if v:IsA("BasePart") and v.Material==Enum.Material.SmoothPlastic then v.Material=Enum.Material.Brick end end
 model.Parent=parent
 return model
end
return Decor
