-- Paisaje de afuera (2026-12-21, Config/Paisaje.lua). Por las ventanas del edificio de box y del gym ya no se ve el
-- cielo y el piso por defecto de Studio: alrededor de cada edificio hay banqueta, calle con doble línea amarilla,
-- banqueta de enfrente con árboles y postes, una fila de edificios bajos con ventanas y, al fondo, una silueta de
-- ciudad que se pierde en la bruma. Solo escena: piezas simples ancladas, sin luces, sin scripts.
local Workspace = game:GetService("Workspace")
local P = require(game:GetService("ReplicatedStorage").Config.Paisaje)

local Paisaje = {}
local V3, CF = Vector3.new, CFrame.new
local C = P.Colors

local function part(parent, name, size, cframe, color, material, solid)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored, p.CanTouch = true, false
	p.CanCollide, p.CanQuery = solid == true, solid == true
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Rectángulo hueco alrededor de la huella, de d0 a d1 studs de la pared: 4 piezas.
local function ring(parent, name, s, d0, d1, top, thick, color, material, solid)
	local x0, x1, z0, z1 = s.Min.X, s.Max.X, s.Min.Y, s.Max.Y
	local y, w = top - thick / 2, d1 - d0
	local long = (x1 - x0) + 2 * d1
	part(parent, name, V3(long, thick, w), CF((x0 + x1) / 2, y, z0 - (d0 + d1) / 2), color, material, solid)
	part(parent, name, V3(long, thick, w), CF((x0 + x1) / 2, y, z1 + (d0 + d1) / 2), color, material, solid)
	local side = (z1 - z0) + 2 * d0
	part(parent, name, V3(w, thick, side), CF(x0 - (d0 + d1) / 2, y, (z0 + z1) / 2), color, material, solid)
	part(parent, name, V3(w, thick, side), CF(x1 + (d0 + d1) / 2, y, (z0 + z1) / 2), color, material, solid)
end

-- Recorre los 4 lados a la distancia d de la huella. Llama fn(cframe que mira hacia el edificio, lado).
local function sides(s, d)
	local x0, x1, z0, z1 = s.Min.X, s.Max.X, s.Min.Y, s.Max.Y
	return {
		{ Side = "N", From = V3(x0 - d, 0, z0 - d), To = V3(x1 + d, 0, z0 - d), Facing = V3(0, 0, 1) },
		{ Side = "S", From = V3(x1 + d, 0, z1 + d), To = V3(x0 - d, 0, z1 + d), Facing = V3(0, 0, -1) },
		{ Side = "W", From = V3(x0 - d, 0, z1 + d), To = V3(x0 - d, 0, z0 - d), Facing = V3(1, 0, 0) },
		{ Side = "E", From = V3(x1 + d, 0, z0 - d), To = V3(x1 + d, 0, z1 + d), Facing = V3(-1, 0, 0) },
	}
end

local function tree(model, pos, rng)
	local ground = P.SidewalkTop
	local trunkH = rng:NextNumber(7, 9)
	local trunk = part(model, "Tronco", V3(trunkH, 1.1, 1.1), CF(pos.X, ground + trunkH / 2, pos.Z) * CFrame.Angles(0, 0, math.rad(90)), C.Trunk, Enum.Material.Wood)
	trunk.Shape = Enum.PartType.Cylinder
	local leaves = C.Leaves[rng:NextInteger(1, #C.Leaves)]
	local big = rng:NextNumber(8, 10.5)
	local a = part(model, "Copa", V3(big, big * 0.9, big), CF(pos.X, ground + trunkH + big * 0.3, pos.Z), leaves, Enum.Material.Grass)
	a.Shape, a.CastShadow = Enum.PartType.Ball, true
	local small = big * 0.68
	local b = part(model, "Copa", V3(small, small, small), CF(pos.X + rng:NextNumber(-1.8, 1.8), ground + trunkH + big * 0.62, pos.Z + rng:NextNumber(-1.8, 1.8)), leaves:Lerp(Color3.new(1, 1, 1), 0.06), Enum.Material.Grass)
	b.Shape = Enum.PartType.Ball
	-- Cuadro de tierra al pie.
	part(model, "Alcorque", V3(3.2, 0.06, 3.2), CF(pos.X, ground + 0.02, pos.Z), Color3.fromRGB(70, 58, 46), Enum.Material.Ground)
end

local function lamp(model, pos, facing)
	local ground, h = P.SidewalkTop, 13
	local pole = part(model, "Poste", V3(h, 0.5, 0.5), CF(pos.X, ground + h / 2, pos.Z) * CFrame.Angles(0, 0, math.rad(90)), C.Pole, Enum.Material.Metal)
	pole.Shape = Enum.PartType.Cylinder
	-- El brazo sale hacia la calle (de espaldas al edificio).
	local out = -facing
	local arm = CFrame.lookAt(V3(pos.X, ground + h - 0.2, pos.Z) + out * 1.8, V3(pos.X, ground + h - 0.2, pos.Z) + out * 3)
	part(model, "BrazoPoste", V3(0.3, 0.3, 3.6), arm, C.Pole, Enum.Material.Metal)
	part(model, "Farol", V3(1.0, 0.45, 1.7), arm * CF(0, -0.25, -1.9), Color3.fromRGB(70, 74, 78), Enum.Material.Metal)
end

local function building(model, base, along, facing, width, depth, height, rng)
	-- base = punto medio del frente (lado que mira al edificio del juego), a nivel de piso.
	local ground = P.GroundTop
	local look = CFrame.lookAt(base, base + facing) -- -Z local = hacia el edificio
	local body = look * CF(0, height / 2, depth / 2)
	local color = C.Facades[rng:NextInteger(1, #C.Facades)]
	local materials = { Enum.Material.Concrete, Enum.Material.Brick, Enum.Material.Plaster }
	local material = materials[rng:NextInteger(1, #materials)]
	local b = part(model, "Edificio", V3(width, height, depth), body, color, material, true)
	b.CastShadow = true
	-- Pretil del techo, un poco más oscuro.
	part(model, "Pretil", V3(width + 0.6, 1, depth + 0.6), look * CF(0, height + 0.5, depth / 2), color:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Concrete)
	-- Franjas de ventanas por piso en la cara que mira al juego (vidrio oscuro con algo de reflejo).
	local floors = math.floor((height - 9) / P.Buildings.FloorHeight)
	for i = 1, floors do
		local y = 9 + (i - 1) * P.Buildings.FloorHeight + P.Buildings.FloorHeight * 0.5
		local band = part(model, "VentanasEdificio", V3(width - 3, P.Buildings.FloorHeight * 0.45, 0.3), look * CF(0, y, -0.1), C.Window, Enum.Material.Glass)
		band.Reflectance = 0.18
	end
	-- Planta baja: aparador y, en la mitad de los edificios, un toldo de color.
	local shop = part(model, "Aparador", V3(width - 4, 4.6, 0.3), look * CF(0, 3.4, -0.1), C.Window:Lerp(Color3.fromRGB(120, 110, 90), 0.25), Enum.Material.Glass)
	shop.Reflectance = 0.12
	if rng:NextNumber() < 0.55 then
		part(model, "Toldo", V3(width - 3, 0.3, 3), look * CF(0, 6.4, -1.5) * CFrame.Angles(math.rad(-12), 0, 0), C.Awnings[rng:NextInteger(1, #C.Awnings)], Enum.Material.Fabric)
	end
	return ground
end

local function buildSite(root, s)
	local rng = Random.new(s.Seed or 1)
	local model = Instance.new("Model")
	model.Name = "Calle" .. s.Name
	model.Parent = root
	local cx, cz = (s.Min.X + s.Max.X) / 2, (s.Min.Y + s.Max.Y) / 2

	-- Terreno grande (tapa el baseplate y el vacío alrededor del gym).
	local g = P.GroundSize
	part(model, "Terreno", V3(g, 2, g), CF(cx, P.GroundTop - 1, cz), C.Ground, Enum.Material.Ground, true)

	local d1 = P.Sidewalk
	local d2 = d1 + P.Street
	local d3 = d2 + P.FarSidewalk
	ring(model, "Banqueta", s, 0, d1, P.SidewalkTop, 1, C.Sidewalk, Enum.Material.Concrete, true)
	ring(model, "Guarnicion", s, d1 - 0.5, d1, P.SidewalkTop + 0.04, 1, C.Curb, Enum.Material.Concrete, true)
	ring(model, "Calle", s, d1, d2, P.StreetTop, 0.6, C.Street, Enum.Material.Asphalt, true)
	ring(model, "Guarnicion", s, d2, d2 + 0.5, P.SidewalkTop + 0.04, 1, C.Curb, Enum.Material.Concrete, true)
	ring(model, "BanquetaEnfrente", s, d2 + 0.5, d3, P.SidewalkTop, 1, C.Sidewalk, Enum.Material.Concrete, true)
	local mid = d1 + P.Street / 2
	ring(model, "LineaAmarilla", s, mid - 0.7, mid - 0.35, P.StreetTop + 0.02, 0.06, C.Line, Enum.Material.Concrete)
	ring(model, "LineaAmarilla", s, mid + 0.35, mid + 0.7, P.StreetTop + 0.02, 0.06, C.Line, Enum.Material.Concrete)

	-- Paso de cebra frente a la entrada.
	local cw = s.Crosswalk
	if cw and cw.Side == "S" then
		for i = -3, 2 do
			local x = cw.At + i * 3.4 + 1.7
			part(model, "Cebra", V3(1.8, 0.06, P.Street - 2), CF(x, P.StreetTop + 0.04, s.Max.Y + d1 + P.Street / 2), C.Zebra, Enum.Material.Concrete)
		end
	end

	-- Árboles y postes en la banqueta de enfrente.
	local walk = (d2 + d3) / 2
	for _, side in ipairs(sides(s, walk)) do
		local length = (side.To - side.From).Magnitude
		local dir = (side.To - side.From).Unit
		local i = 0
		for t = P.TreeEvery / 2, length - P.TreeEvery / 2, P.TreeEvery do
			local pos = side.From + dir * t
			local skip = cw and side.Side == "S" and math.abs(pos.X - cw.At) < 8
			if not skip then
				if i % 3 == 2 then lamp(model, pos, side.Facing) else tree(model, pos, rng) end
			end
			i += 1
		end
	end

	-- Fila de edificios bajos frente a cada lado. N y S llegan a las esquinas; E y O quedan entre ellas.
	local B = P.Buildings
	local lot = d3 + P.LotGap
	local x0, x1, z0, z1 = s.Min.X, s.Max.X, s.Min.Y, s.Max.Y
	local rows = {
		{ a = V3(x0 - lot - 26, 0, z0 - lot), b = V3(x1 + lot + 26, 0, z0 - lot), facing = V3(0, 0, 1) },
		{ a = V3(x1 + lot + 26, 0, z1 + lot), b = V3(x0 - lot - 26, 0, z1 + lot), facing = V3(0, 0, -1) },
		{ a = V3(x0 - lot, 0, z1 + lot - 2), b = V3(x0 - lot, 0, z0 - lot + 2), facing = V3(1, 0, 0) },
		{ a = V3(x1 + lot, 0, z0 - lot + 2), b = V3(x1 + lot, 0, z1 + lot - 2), facing = V3(-1, 0, 0) },
	}
	for _, row in ipairs(rows) do
		local length = (row.b - row.a).Magnitude
		local dir = (row.b - row.a).Unit
		local t = 0
		while t + B.MinWidth <= length do
			local w = math.min(rng:NextNumber(B.MinWidth, B.MaxWidth), length - t)
			local h = rng:NextNumber(B.MinHeight, B.MaxHeight)
			local depth = rng:NextNumber(B.MinDepth, B.MaxDepth)
			local center = row.a + dir * (t + w / 2)
			-- El frente queda en la línea del lote; el cuerpo se extiende hacia afuera (lejos del juego).
			building(model, V3(center.X, P.GroundTop, center.Z), dir, row.facing, w, depth, h, rng)
			t += w + rng:NextNumber(B.Gap * 0.5, B.Gap * 1.5)
		end
	end

	-- Silueta de ciudad al fondo: bloques altos color bruma (se ven planos, como recorte).
	local sky = Instance.new("Model")
	sky.Name = "Silueta" .. s.Name
	sky.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- siempre cargada aunque esté lejos
	sky.Parent = root
	local K = P.Skyline
	for i = 1, K.Count do
		local angle = (i + rng:NextNumber(-0.35, 0.35)) / K.Count * math.pi * 2
		local r = rng:NextNumber(K.RadiusMin, K.RadiusMax)
		local w = rng:NextNumber(K.MinWidth, K.MaxWidth)
		local h = rng:NextNumber(K.MinHeight, K.MaxHeight)
		local pos = V3(cx + math.cos(angle) * r, P.GroundTop + h / 2, cz + math.sin(angle) * r)
		local tone = C.Skyline:Lerp(Color3.fromRGB(132, 144, 162), rng:NextNumber(0, 0.7))
		local depth = w * rng:NextNumber(0.6, 1)
		local turn = CF(pos) * CFrame.Angles(0, -angle, 0)
		part(sky, "Silueta", V3(w, h, depth), turn, tone, Enum.Material.Concrete)
		-- La mitad lleva un cuerpo más angosto arriba (escalonado), para que no se vean como cajas iguales.
		if rng:NextNumber() < 0.5 then
			local top = h * rng:NextNumber(0.18, 0.35)
			part(sky, "Silueta", V3(w * 0.55, top, depth * 0.6), turn * CF(rng:NextNumber(-w, w) * 0.15, h / 2 + top / 2, 0), tone:Lerp(Color3.new(1, 1, 1), 0.06), Enum.Material.Concrete)
		end
	end
end

function Paisaje.Apply()
	if not P.Enabled then return end
	local old = Workspace:FindFirstChild("Paisaje")
	if old then old:Destroy() end
	local root = Instance.new("Folder")
	root.Name = "Paisaje"
	for _, s in ipairs(P.Sites) do buildSite(root, s) end
	root.Parent = Workspace -- el baseplate de Studio (y 0) queda escondido debajo del terreno
end

return Paisaje
