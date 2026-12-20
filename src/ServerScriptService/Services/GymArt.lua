-- Pase de arte (skill arte-roblox) sobre el gym ya armado: materiales nativos de Roblox en vez de plástico
-- liso, colores menos saturados, desgaste y equipo con mejor forma. Solo cambia la apariencia: nombres,
-- tamaños de colisión, prompts y piezas que mueven los scripts (la «Pera» la balancea Apparatus.client, la
-- luz de estado del ring la cambia FightService) se quedan como estaban.
-- Apply(root) corre al final de GymService.Build (zonas y lobby); ApplyRings() después de Fight.Start.
-- Config/Art.Zones dice qué zonas de stats reciben el pase; Art.Lobby y Art.Rings, el resto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Art = require(ReplicatedStorage.Config.Art)
local Building = require(ReplicatedStorage.Config.Gym)
local Mueble = require(script.Parent.MueblesKit) -- costal de Blender (sin modelo subido, el de siempre)
local GymArt = {}

local A = Art.Colors
local M = Enum.Material
local O = Building.Origin
local done = setmetatable({}, { __mode = "k" }) -- piezas ya tratadas (no se apaga el color dos veces)

local function mute(c, amount)
	local l = c.R * 0.3 + c.G * 0.59 + c.B * 0.11
	return c:Lerp(Color3.new(l, l, l), amount or Art.Desaturate)
end

local function deco(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = material or M.Fabric
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function ellipsoid(p, scale)
	if p:IsA("Part") then p.Shape = Enum.PartType.Block end
	local mesh = p:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, scale or Vector3.one, p
end

-- Barra vertical cuadrada → cilindro del mismo alto (Roblox orienta los cilindros a lo largo de X).
local function roundPost(p, diameter)
	if not p:IsA("Part") or p.Shape == Enum.PartType.Cylinder then return end
	local cf, h = p.CFrame, p.Size.Y
	p.Shape, p.Size = Enum.PartType.Cylinder, Vector3.new(h, diameter or math.min(p.Size.X, p.Size.Z), diameter or math.min(p.Size.X, p.Size.Z))
	p.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
end

-- Placa base atornillada al piso bajo un poste (de pie).
local function basePlate(parent, foot, size)
	local base = deco(parent, "BasePoste", Vector3.new(size, 0.18, size), CFrame.new(foot + Vector3.new(0, 0.09, 0)), A.Metal, M.DiamondPlate)
	base.CastShadow = true
	local d = size / 2 - 0.3
	for _, o in ipairs({ Vector3.new(d, 0, d), Vector3.new(-d, 0, d), Vector3.new(d, 0, -d), Vector3.new(-d, 0, -d) }) do
		deco(parent, "Tornillo", Vector3.new(0.16, 0.08, 0.16), CFrame.new(foot + o + Vector3.new(0, 0.2, 0)), A.MetalClaro, M.Metal)
	end
end

local function tape(parent, foot, heights, diameter)
	for i, y in ipairs(heights) do
		local t = deco(parent, "CintaPoste", Vector3.new(0.22, diameter, diameter), CFrame.new(foot + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2), i % 2 == 1 and A.CintaClara or A.Cinta)
		t.Shape = Enum.PartType.Cylinder
	end
end

local function footOf(p)
	local h = p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and p.Size.X or p.Size.Y
	return p.Position - Vector3.new(0, h / 2, 0)
end

-- Juntas de losetas de hule pintadas con una SurfaceGui (sin piezas extra).
local function tileSeams(p, tile)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.LightInfluence = "Losetas", Enum.NormalId.Top, 1
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 6
	gui.Parent = p
	for x = tile, p.Size.X - 0.1, tile do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency = 0, A.Mancha, 0.2
		f.Size, f.Position, f.Parent = UDim2.new(0, 1, 1, 0), UDim2.fromOffset(x * 6, 0), gui
	end
	for z = tile, p.Size.Z - 0.1, tile do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency = 0, A.Mancha, 0.2
		f.Size, f.Position, f.Parent = UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, z * 6), gui
	end
end

---------------------------------------------------------------- reglas por nombre de pieza
-- material (nil = deja el que tiene), color (función o Color3; nil = solo se apaga la saturación).
local Rules = {
	-- Piso y tapetes
	PisoZona = { M.Rubber, function(c) return A.Hule:Lerp(c, 0.15) end },
	PisoBox = { M.Rubber, function() return A.Hule end },
	Piso = { M.CeramicTiles, Color3.fromRGB(128, 118, 106) }, -- lobby: losetas (antes concreto beige liso)
	PisoRings = { M.WoodPlanks, function(c) return mute(c, 0.3):Lerp(Color3.fromRGB(70, 50, 36), 0.2) end },
	Tapete = { M.Rubber, A.Tapete },
	OrillaTapete = { M.Concrete, function(c) return mute(c, 0.35):Lerp(Color3.fromRGB(90, 80, 60), 0.15) end },
	OrillaZona = { M.Concrete, function(c) return mute(c:Lerp(Color3.fromRGB(70, 66, 60), 0.25), 0.3) end },
	LineaPiso = { M.Concrete, A.Linea },
	OrillaPasillo = { M.Concrete, A.Linea },
	MarcaRings = { M.Concrete },
	Marca = { M.Concrete, A.Linea },
	-- Murales: pintados sobre el ladrillo (como en la referencia), no un panel aparte.
	MuralFondo = { M.Brick, function(c) return mute(c, 0.15) end },
	Silueta = { M.Plaster },
	-- Rack de cada estación
	RackEquipo = { M.Leather },
	RackTablero = { M.WoodPlanks, function() return A.Madera:Lerp(Color3.fromRGB(60, 50, 42), 0.35) end },
	RackBanca = { M.Fabric, Color3.fromRGB(46, 44, 44) },
	RackPata = { M.Metal, A.Metal },
	-- Equipo
	Saco = { M.Leather, function() return A.Pera end },
	SacoDoble = { M.Leather, function(c) return mute(c, 0.45) end },
	Soporte = { M.Metal, A.Metal },
	BaseSoporte = { M.DiamondPlate, A.Metal },
	Brazo = { M.Metal, A.Metal },
	Travesano = { M.Metal, A.Metal },
	Poste = { M.Metal, A.Metal },
	Gancho = { M.Metal, A.Metal },
	Cadena = { M.Metal, A.MetalClaro },
	Giro = { M.Metal, A.MetalClaro },
	AnclaArriba = { M.Metal, A.MetalClaro },
	AnclaPiso = { M.DiamondPlate, A.Metal },
	Colchoneta = { M.Rubber, Color3.fromRGB(58, 70, 62) }, -- colchoneta de hule (antes duela)
	CuerdaColgada = { M.Fabric, Color3.fromRGB(70, 130, 86) }, -- cuerdas verdes de la zona
	CuerdaCabeza = { M.Fabric, function(c) return mute(c, 0.45) end },
	CuerdaArriba = { M.Rubber, A.Cinta },
	CuerdaAbajo = { M.Rubber, A.Cinta },
	PataLetrero = { M.Metal, A.Metal },
	Toallas = { M.Fabric, Color3.fromRGB(222, 218, 206) },
	-- Lobby, recepción y tienda
	Ventana = { M.Glass },
	FranjaRoja = { M.Plaster, function(c) return mute(c, 0.35):Lerp(Color3.fromRGB(70, 40, 36), 0.2) end },
	DintelBox = { M.Plaster, function(c) return mute(c, 0.35):Lerp(Color3.fromRGB(70, 40, 36), 0.2) end },
	Poster = { M.Cardboard },
	Mostrador = { M.WoodPlanks, function() return A.Madera end },
	MostradorLado = { M.WoodPlanks, function() return A.Madera end },
	FrenteMostrador = { M.WoodPlanks, function() return A.Madera:Lerp(Color3.fromRGB(40, 30, 24), 0.3) end },
	FrenteTienda = { M.WoodPlanks, function() return A.Madera:Lerp(Color3.fromRGB(40, 30, 24), 0.3) end },
	Cubierta = { M.Wood },
	CajaExhibicion = { M.WoodPlanks, function(c) return mute(c, 0.4) end },
	ListonCaja = { M.Fabric },
	Inscripciones = { M.Wood, function() return A.Madera end },
	Expendedora = { M.Metal, function(c) return mute(c, 0.4) end },
	Garrafon = { M.Glass, Color3.fromRGB(200, 214, 224) },
	Rejilla = { M.Metal, A.Metal },
	BaseTrofeo = { M.Wood, function() return A.Madera:Lerp(Color3.fromRGB(40, 30, 24), 0.3) end },
	Marcador = { M.Metal, A.Metal },
	Reloj = { M.Metal },
	GuanteColgado = { M.Leather, function(c) return mute(c, 0.35) end },
	Cordel = { M.Fabric },
	Cable = { M.Rubber, A.Cinta },
	CableLampara = { M.Rubber, A.Cinta },
	PataBanco = { M.Metal, A.Metal },
	PataBanca = { M.Metal, A.Metal },
	Locker = { M.Metal, function(c) return mute(c, 0.5) end },
	Sillon = { M.Leather, function(c) return mute(c, 0.5) end },
	Cojin = { M.Fabric },
	Respaldo = { M.Leather },
	MesaCentro = { M.Wood },
	Revista = { M.Cardboard },
	TapeteEntrada = { M.Carpet },
	AlfombraPasillo = { M.Carpet, Color3.fromRGB(112, 40, 36) }, -- alfombra roja gastada
	Alfombra = { M.Carpet, function(c) return mute(c, 0.45) end },
	AsientoArena = { M.Fabric, function(c) return mute(c, 0.45) end },
	FranjaDorada = { M.Metal, function(c) return mute(c, 0.5) end },
	BancaEspectador = { M.WoodPlanks, function(c) return mute(c, 0.3) end },
	RespaldoBanca = { M.WoodPlanks, function(c) return mute(c, 0.3) end },
	Estandarte = { M.Fabric, function(c) return mute(c, 0.35) end },
	Banderita = { M.Fabric, function(c) return mute(c, 0.35) end },
	Pasamanos = { M.Metal },
	PosteBarandal = { M.Metal, Color3.fromRGB(150, 128, 82) },
	-- Ring
	Plataforma = { M.Fabric, function(c) return mute(c, 0.3) end }, -- faldón de lona del ring
	Lona = { M.Fabric, Color3.fromRGB(214, 208, 194) }, -- lona cruda, no blanco puro
	TapeteRing = { M.Rubber, Color3.fromRGB(40, 46, 64) },
	Cuerda = { M.Fabric, function(c) return mute(c, 0.3) end },
	Almohadilla = { M.Leather, function(c) return mute(c, 0.35):Lerp(Color3.fromRGB(150, 140, 124), 0.25) end },
	TapaPoste = { M.Metal, Color3.fromRGB(150, 128, 82) },
	Barandal = { M.Metal, Color3.fromRGB(150, 128, 82) }, -- latón opaco
	Banquito = { M.Wood, function() return A.Madera end },
	PataBanquito = { M.Metal, A.Metal },
}
-- Público de las gradas y personajes: no se tocan.
local Skip = { Torso = true, Piernas = true, Cabeza = true, Pelo = true, Handle = true }
local function skipped(p)
	return Skip[p.Name] or (p.Name == "Brazo" and p:FindFirstAncestor("Gradas") ~= nil)
end
local Keep = { LuzEstado = true } -- FightService le cambia el color

local function treat(p, fallback)
	if done[p] or p.Transparency >= 1 or Keep[p.Name] then return end
	done[p] = true
	local key = p.Name:match("^PisoZona") and "PisoZona" or p.Name
	local rule = Rules[key]
	if p.Material == M.Neon and not rule then return end -- acentos (focos, letras): se quedan
	if rule then
		if rule[1] then p.Material = rule[1] end
		local c = rule[2]
		if typeof(c) == "function" then p.Color = c(p.Color)
		elseif typeof(c) == "Color3" then p.Color = c
		else p.Color = mute(p.Color) end
	else
		if fallback and (p.Material == M.SmoothPlastic or p.Material == M.Plastic) and p.Size.Magnitude > 4 then
			p.Material = fallback
		end
		p.Color = mute(p.Color)
	end
end

---------------------------------------------------------------- equipo por estación
local function speedBag(model)
	local ball = model:FindFirstChild("Pera")
	if ball then
		ellipsoid(ball)
		ball.Material, ball.Color = M.Leather, A.Pera
	end
	local platform = model:FindFirstChild("Plataforma")
	if platform and platform.Shape ~= Enum.PartType.Cylinder then
		local cf = platform.CFrame
		platform.Shape, platform.Size = Enum.PartType.Cylinder, Vector3.new(0.35, 4, 4)
		platform.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
		platform.Material, platform.Color = M.Wood, A.Madera
		local ring = deco(model, "AroPlataforma", Vector3.new(0.12, 4.15, 4.15), platform.CFrame * CFrame.new(-0.2, 0, 0), A.Metal, M.Metal)
		ring.Shape = Enum.PartType.Cylinder
	end
	local post = model:FindFirstChild("Poste")
	if post then
		roundPost(post, 0.55)
		local foot = footOf(post)
		basePlate(model, foot, 2.2)
		tape(model, foot, { 2.6, 2.95 }, 0.6)
	end
end

local function heavyBag(model)
	local bag = model:FindFirstChild("Saco")
	-- Costal de Blender (Config/Muebles.costal) pegado al saco de física: el saco se vuelve invisible y sigue
	-- recibiendo los golpes igual. Sin modelo subido, el saco de siempre con su cinta.
	local look = bag and Mueble.Place(model, "costal", bag.CFrame * CFrame.new(0, -bag.Size.Y / 2, 0), { Cuero = bag.Color }, Vector3.new(bag.Size.X / 2.64, bag.Size.Y / 4.3, bag.Size.Z / 2.64))
	if look then
		for _, p in ipairs(look:GetChildren()) do
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = bag, p, p
			p.Anchored, p.Massless, p.CanCollide = false, true, false
		end
		bag.Transparency = 1
		local mesh = bag:FindFirstChildOfClass("SpecialMesh")
		if mesh then mesh.Scale = Vector3.new(0.92, 1.05, 0.92) end
		bag = nil
	end
	if bag then
		-- Costal más esbelto (antes se veía como tambor) con una franja de cinta oscura arriba.
		local mesh = bag:FindFirstChildOfClass("SpecialMesh")
		if mesh then mesh.Scale = Vector3.new(0.92, 1.05, 0.92) end
		local top = bag.Position + Vector3.new(0, bag.Size.Y / 2, 0)
		local band = deco(model, "CintaSaco", Vector3.new(0.3, 2.85, 2.85), CFrame.new(top - Vector3.new(0, 0.75, 0)) * CFrame.Angles(0, 0, math.pi / 2), A.Cinta, M.Fabric)
		band.Shape = Enum.PartType.Cylinder
	end
	local stand = model:FindFirstChild("Soporte")
	if stand then
		roundPost(stand, 0.8)
		local base = model:FindFirstChild("BaseSoporte")
		if base then base.Transparency = 1 end
		basePlate(model, footOf(stand), 3)
		tape(model, footOf(stand), { 3.2 }, 0.86)
	end
	local chain = model:FindFirstChild("Cadena")
	if chain then chain.Size = Vector3.new(0.18, chain.Size.Y, 0.18) end
end

local function jumpRope(model)
	local hook = model:FindFirstChild("Gancho")
	if hook then
		roundPost(hook, 0.45)
		basePlate(model, footOf(hook), 1.6)
	end
	for _, rope in ipairs(model:GetChildren()) do
		if rope.Name == "CuerdaColgada" then rope.Size = Vector3.new(0.12, rope.Size.Y, 0.12) end
	end
	local mat = model:FindFirstChild("Colchoneta")
	if mat then
		-- Colchoneta con orilla cosida más oscura.
		local edge = deco(model, "OrillaColchoneta", mat.Size + Vector3.new(0.3, -0.06, 0.3), mat.CFrame * CFrame.new(0, -0.04, 0), A.Tapete, M.Rubber)
		edge.CastShadow = true
	end
end

local function doubleEnd(model)
	local ball = model:FindFirstChild("SacoDoble")
	if ball then ball.Material = M.Leather end
	for _, p in ipairs(model:GetChildren()) do
		if p.Name == "Soporte" then
			roundPost(p, 0.45)
			basePlate(model, footOf(p), 1.6)
		end
	end
	local floorAnchor = model:FindFirstChild("AnclaPiso")
	if floorAnchor then
		floorAnchor.Shape = Enum.PartType.Cylinder
		local cf = floorAnchor.CFrame
		floorAnchor.Size = Vector3.new(0.3, 0.9, 0.9)
		floorAnchor.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
	end
end

local function dodgeRope(model)
	for _, p in ipairs(model:GetChildren()) do
		if p.Name == "Poste" then
			roundPost(p, 0.5)
			basePlate(model, footOf(p), 1.6)
			tape(model, footOf(p), { 3, 3.3 }, 0.55)
		end
	end
end

local Equipment = { Pera = speedBag, Saco = heavyBag, CuerdaSaltar = jumpRope, SacoDoble = doubleEnd, CuerdaEsquive = dodgeRope }

-- Rack: tablero de madera con marco, banca acolchada y el equipo colgado redondeado.
local function rack(model)
	for _, p in ipairs(model:GetChildren()) do
		if p.Name == "RackEquipo" and not p:FindFirstChildOfClass("SpecialMesh") then
			ellipsoid(p, Vector3.new(0.85, 0.75, 1.2))
			p.Color = mute(p.Color, 0.45):Lerp(Color3.fromRGB(60, 40, 30), 0.7) -- cuero oscuro con un toque del color del stat
		elseif p.Name == "RackTablero" and not model:FindFirstChild("MarcoTablero") then
			local frame = deco(model, "MarcoTablero", p.Size + Vector3.new(0.2, 0.2, -0.1), p.CFrame * CFrame.new(0, 0, -0.06), A.Metal, M.Metal)
			frame.CastShadow = true
		end
	end
end

-- Desgaste: marcas de suela y cinta en las esquinas de cada tapete; tapete limpio (sin la palabra del
-- stat encima, como en la referencia: solo el número delante y el ícono flotando).
local function wear(model, rng)
	local mat = model:FindFirstChild("Tapete")
	if not mat then return end
	local top = mat.CFrame * CFrame.new(0, mat.Size.Y / 2 + 0.01, 0)
	for _ = 1, 5 do
		local mark = deco(model, "MarcaSuela", Vector3.new(rng:NextNumber(0.8, 2.2), 0.02, rng:NextNumber(0.25, 0.6)),
			top * CFrame.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-5, 5)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), A.Mancha, M.Rubber)
		mark.Transparency = rng:NextNumber(0.6, 0.8)
	end
	for _, s in ipairs({ { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
		deco(model, "CintaTapete", Vector3.new(1.4, 0.03, 0.35),
			top * CFrame.new(s[1] * (mat.Size.X / 2 - 0.9), 0, s[2] * (mat.Size.Z / 2 - 0.5)) * CFrame.Angles(0, math.rad(s[1] * s[2] * 35), 0), A.CintaClara)
	end
	local emblem = model:FindFirstChild("EmblemaPiso")
	local art = emblem and emblem:FindFirstChildOfClass("SurfaceGui")
	if art then
		for _, child in ipairs(art:GetChildren()) do
			if child:IsA("TextLabel") then child.Visible = false end -- la palabra
			if child:IsA("Frame") and child.Size.X.Offset == 62 then -- la insignia con la letra, más chica
				child.Size, child.Position = UDim2.fromOffset(44, 44), UDim2.new(0, 30, 1, -74)
				child.BackgroundColor3 = mute(child.BackgroundColor3, 0.3)
			end
		end
	end
end

---------------------------------------------------------------- zonas
local function inZone(rel, zone)
	return math.abs(rel.X - zone.X) <= zone.Width / 2 + 0.5 and rel.Z >= (Building.RailZ or -3) - 1.5 and rel.Z <= 27
end

local function applyZone(root, zone)
	for _, p in ipairs(root:GetDescendants()) do
		if p:IsA("BasePart") and inZone(p.Position - O, zone) and not skipped(p) then
			if p.Name == "MuralFondo" then
				-- La pintura queda directo sobre el ladrillo: el fondo crema del letrero desaparece.
				for _, gui in ipairs(p:GetChildren()) do
					local bg = gui:IsA("SurfaceGui") and gui:FindFirstChildWhichIsA("Frame")
					if bg then bg.BackgroundTransparency = 1 end
				end
			end
			if p.Name:match("^PisoZona") and not p:FindFirstChild("Losetas") then tileSeams(p, 4) end
			treat(p, M.Concrete)
		end
	end
	local rng = Random.new(math.floor(zone.X * 1000))
	for _, model in ipairs(root:GetChildren()) do
		local kind = model:IsA("Model") and model:GetAttribute("StationType")
		if kind and inZone(model:GetBoundingBox().Position - O, zone) then
			if Equipment[kind] then Equipment[kind](model) end
			rack(model)
			wear(model, rng)
		end
	end
end

-- Lobby, recepción, tienda, paredes, techo y gradas: todo lo que no es zona de stat ni ring.
local function applyLobby(root)
	for _, p in ipairs(root:GetDescendants()) do
		if p:IsA("BasePart") and not skipped(p) and not p:FindFirstAncestorWhichIsA("Model"):GetAttribute("StationType") then
			if p.Name == "PisoBox" and not p:FindFirstChild("Losetas") then tileSeams(p, 4) end
			treat(p, M.Concrete)
		end
	end
end

function GymArt.Apply(root)
	local wanted = {}
	for _, name in ipairs(Art.Zones) do wanted[name] = true end
	for _, zone in ipairs(Building.StatZones or {}) do
		if wanted[zone.Stat] then applyZone(root, zone) end
	end
	if Art.Lobby then applyLobby(root) end
end

-- Rings (los arma FightService después del gym).
function GymArt.ApplyRings()
	if not Art.Rings then return end
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		for _, p in ipairs(ring:GetDescendants()) do
			if p:IsA("BasePart") then
				if p.Name == "Banquito" and p:IsA("Part") then p.Shape = Enum.PartType.Cylinder end
				treat(p, M.Fabric)
			end
		end
		-- Manchas de uso en la lona.
		local lona = ring:FindFirstChild("Lona")
		if lona and not ring:FindFirstChild("ManchaLona") then
			local rng = Random.new(math.floor(lona.Position.X * 31 + lona.Position.Z))
			local top = lona.CFrame * CFrame.new(0, lona.Size.Y / 2 + 0.01, 0)
			for _ = 1, 6 do
				local s = rng:NextNumber(1.5, 4)
				local stain = deco(ring, "ManchaLona", Vector3.new(0.02, s, s * rng:NextNumber(0.6, 1)),
					top * CFrame.new(rng:NextNumber(-8, 8), 0, rng:NextNumber(-8, 8)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), math.pi / 2), Color3.fromRGB(150, 140, 120), M.Fabric)
				stain.Shape, stain.Transparency = Enum.PartType.Cylinder, rng:NextNumber(0.7, 0.85)
			end
		end
	end
end

return GymArt
