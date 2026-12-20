-- Ambiente del club (2026-12-15) según docs/referencias/estilo-gym-objetivo.png: ladrillo, piso de hule con
-- juntas, lámparas colgantes, orillas de neón por zona y plantas de hojas. Va después de
-- ScenePass (la paleta) y solo cambia lo que dice Config/Art.lua → Ambiente. Solo visual: no mueve piezas que
-- choquen ni toca personajes, interfaz o reglas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local A = require(ReplicatedStorage.Config.Art).Ambiente
local Travel = require(ReplicatedStorage.Config.Travel)
local Theme = require(ReplicatedStorage.Config.Theme)
local Building = require(ReplicatedStorage.Config.Gym)
local Mueble = require(script.Parent.MueblesKit) -- lámpara de Blender (sin modelo subido, cilindros)

local Ambiente = {}

local function deco(parent, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
local function mesh(p, kind, scale)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Scale, m.Parent = kind, scale or Vector3.one, p
	return p
end

local function spot(parent, face, angle, range, brightness)
	local light = Instance.new("SpotLight")
	light.Name, light.Face, light.Angle, light.Range = "Luz", face, angle, range
	light.Brightness, light.Color, light.Shadows, light.Parent = brightness, A.LampColor, false, parent
	return light
end

-- Lámpara colgante industrial: cable, campana de metal oscuro en dos pisos y foco.
local function pendant(folder, position, ceilingY)
	local L = A.Pendant
	local cable = ceilingY - position.Y
	deco(folder, "Cable", Vector3.new(0.14, cable, 0.14), CFrame.new(position + Vector3.new(0, cable / 2, 0)), L.Shade, Enum.Material.Metal)
	local lamp = Mueble.Place(folder, "lampara", CFrame.new(position - Vector3.new(0, 0.35, 0)), { Hierro = L.Shade, Neon = A.BulbColor })
	local lampBulb = lamp and lamp:FindFirstChild("lamparaNeon")
	if lampBulb then
		spot(lampBulb, Enum.NormalId.Bottom, L.Angle, L.Range, L.Brightness).Color = A.LampColor
		return
	end
	local up = CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2)
	for _, step in ipairs(L.Steps) do -- { alto, diámetro, altura }
		local ring = deco(folder, "Campana", Vector3.new(step[1], step[2], step[2]), up * CFrame.new(step[3], 0, 0), L.Shade, Enum.Material.Metal)
		ring.Shape = Enum.PartType.Cylinder
	end
	local bulb = deco(folder, "FocoColgante", Vector3.new(L.Bulb, 0.5, L.Bulb), CFrame.new(position + Vector3.new(0, -0.1, 0)), A.BulbColor, Enum.Material.Neon)
	mesh(bulb, Enum.MeshType.Sphere)
	local light=spot(bulb, Enum.NormalId.Bottom, L.Angle, L.Range, L.Brightness)
	light.Color = A.LampColor
end

-- Planta: hojas largas en abanico en lugar de una bola.
local function plant(ball, rng)
	local base = ball.Position - Vector3.new(0, ball.Size.Y * 0.42, 0)
	for i = 1, A.Plant.Leaves do
		local inner = i % 3 == 0
		local tilt = math.rad(inner and rng:NextNumber(6, 20) or rng:NextNumber(32, 58))
		local length = A.Plant.Length * rng:NextNumber(0.75, 1.1)
		local cf = CFrame.new(base) * CFrame.Angles(0, i / A.Plant.Leaves * math.pi * 2 + rng:NextNumber(-0.2, 0.2), 0)
			* CFrame.Angles(tilt, 0, 0) * CFrame.new(0, length / 2, 0)
		local leaf = deco(ball.Parent, "Hoja", Vector3.new(0.62, length, 0.12), cf, A.Plant.Colors[i % #A.Plant.Colors + 1], Enum.Material.Grass)
		mesh(leaf, Enum.MeshType.Sphere)
	end
	ball:Destroy()
end

-- Orilla de neón de una zona del piso (rectángulo), como las líneas de la referencia.
local function outline(folder, center, width, depth, color)
	local t = A.Zone.Thickness
	for _, side in ipairs({ -1, 1 }) do
		deco(folder, "LineaZona", Vector3.new(width, 0.05, t), CFrame.new(center + Vector3.new(0, 0, side * depth / 2)), color, Enum.Material.Neon)
		deco(folder, "LineaZona", Vector3.new(t, 0.05, depth), CFrame.new(center + Vector3.new(side * width / 2, 0, 0)), color, Enum.Material.Neon)
	end
end

-- Juntas de loseta sobre un rectángulo de piso (center = cara de arriba).
local function dressLobby(folder, floor)
	local V, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
	local wood, brass, iron = rgb(128,76,46), rgb(219,158,74), rgb(43,35,33)
	floor.Material, floor.MaterialVariant, floor.Color = Enum.Material.WoodPlanks, "DuelaMadera", rgb(139,102,83)
	local function place(name, size, x,y,z, color, material)
		return deco(folder,name,size,cf(x,y,z),color,material)
	end
	-- Portada del ring, con postes de acero y zócalo de ladrillo.
	for _, side in {-1,1} do
		local x = 10.55 * side
		place("Pilar",V(1,13,1.35),x,27,35.5,iron,Enum.Material.DiamondPlate)
		place("Perfil",V(.12,10,.12),x,25.6,36.23,brass,Enum.Material.Neon)
		place("Zócalo",V(65,.55,.55),43.5*side,21,35.65,wood,Enum.Material.Wood)
		place("Pasamanos",V(65,.28,.6),43.5*side,25.1,35.65,brass,Enum.Material.Metal)
		local wall = place("Mural",V(8,11,.65),side*16,27.6,35.9,rgb(125,60,41),Enum.Material.Brick)
		wall.MaterialVariant="LadrilloViejo"
		local poster = place("Pendón",V(5.5,8,.16),side*16,28.35,36.33,side==-1 and rgb(96,36,32) or rgb(28,55,70),Enum.Material.Fabric)
		local sign = require(ReplicatedStorage.SignKit)
		local face = sign.Surface(poster,Enum.NormalId.Back,38)
		sign.Sprite(face,side==-1 and "StatFuerza" or "Trofeo",UDim2.fromScale(.76,.51),UDim2.fromScale(.5,.4),2)
		local label=sign.Text(face,"Lema",side==-1 and "DISCIPLINA" or "CORAZÓN",rgb(255,215,144),2)
		label.Size,label.Position=UDim2.fromScale(.9,.15),UDim2.fromScale(.05,.74)
		place("Soporte",V(6,.3,.4),side*16,32.4,36.35,brass,Enum.Material.Metal)
		local bulb=place("Aplique",V(4,.22,.75),side*16,33.25,36.8,rgb(255,198,109),Enum.Material.Neon)
		spot(bulb,Enum.NormalId.Bottom,115,17,2).Color=rgb(255,185,116)
		local hook=V(side*12,34.95,47)
		pendant(folder,hook,44.8)
	end
	place("Viga",V(22,3,.8),0,31.96,35.36,iron,Enum.Material.Metal)
	place("LuzPortal",V(20,.16,.32),0,30.42,35.9,rgb(255,138,65),Enum.Material.Neon)
	place("Cordel",V(46,.1,.1),0,35.6,40,iron,Enum.Material.Fabric)
	for i=-7,7 do
		local hue = ({rgb(143,47,36),rgb(238,199,125),rgb(36,115,111)})[i%3+1]
		place("Banderín",V(2,2.35,.08),i*3,34.42,40,hue,Enum.Material.Fabric)
	end
end

local function tiles(folder, center, width, depth)
	local T = A.Tile
	for x = -width / 2 + T.Size, width / 2 - 1, T.Size do
		deco(folder, "JuntaLoseta", Vector3.new(T.Width, 0.02, depth), CFrame.new(center + Vector3.new(x, 0, 0)), T.Color, Enum.Material.Rubber)
	end
	for z = -depth / 2 + T.Size, depth / 2 - 1, T.Size do
		deco(folder, "JuntaLoseta", Vector3.new(width, 0.02, T.Width), CFrame.new(center + Vector3.new(0, 0, z)), T.Color, Enum.Material.Rubber)
	end
end

local function isWall(name)
	for _, prefix in ipairs(A.BrickNames) do
		if string.sub(name, 1, #prefix) == prefix then return true end
	end
	return false
end

-- Café, naranja y dorado → gris azulado (Config/Art → Ambiente.Cool).
local function cool(d)
	local C = A.Cool
	if not C.Enabled then return end
	if d.Material == Enum.Material.Neon or d:FindFirstAncestorWhichIsA("Accessory") then return end
	for _, word in ipairs(C.Except) do
		if string.find(d.Name, word, 1, true) then return end
	end
	local h, s, v = d.Color:ToHSV()
	if h > C.Hue[1] and h < C.Hue[2] and s > C.MinSaturation then d.Color = Color3.fromHSV(C.Tone, s * C.Keep, v * 0.95) end
end

function Ambiente.Apply()
	if not A or not A.Enabled then return end
	local gym = Workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	local rng = Random.new(7)
	local annex = gym:FindFirstChild("EdificioGym")

	local plants = {}
	for _, d in ipairs(gym:GetDescendants()) do
		if d:IsA("BasePart") then
			local paint = A.Parts[d.Name]
			if paint then
				d.Color = paint.Color
				if paint.Material then d.Material = paint.Material end
				if paint.Variant then d.MaterialVariant = paint.Variant end
			elseif d.Material == Enum.Material.Brick and (isWall(d.Name) or d.Name == "ParedBox") then
				-- Una sola paleta en todo el edificio (docs/GUIA_ESTILO_MAPA.md).
				d.Color, d.MaterialVariant = A.Brick, A.BrickVariant or ""
			else
				cool(d)
			end
			if d.Name == "Planta" then table.insert(plants, d) end
		elseif d:IsA("Light") then
			d.Color = A.LampColor
			d.Brightness *= A.LightBoost
			if d:IsA("SpotLight") then d.Range, d.Angle = math.max(d.Range, A.LightRange), math.max(d.Angle, A.LightAngle) end
		end
	end
	for _, ball in ipairs(plants) do plant(ball, rng) end

	-- Tapetes de las estaciones: orilla encendida del color de su stat.
	local stats, glow = Theme.Gym.StationStat, A.Zone.Colors
	for _, model in ipairs(gym:GetChildren()) do
		local stat = stats[string.match(model.Name, "^(%a+)_%d+$") or ""]
		if stat then
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") and p.Name == "OrillaTapete" then p.Color, p.Material = glow[stat], Enum.Material.Neon end
			end
		end
	end

	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Ambiente", gym
	local floor = gym:FindFirstChild("Piso", true)
	if floor then
		dressLobby(folder, floor)
	end
	if annex then
		local O = Travel.Origin
		for _, z in ipairs({ -44, 0, 44 }) do pendant(folder, O + Vector3.new(0, A.Pendant.Height, z), O.Y + 23) end
		for _, zone in ipairs(Travel.Islands) do
			local center = O + Vector3.new(zone.X, 0, zone.Z)
			tiles(folder, center + Vector3.new(0, 0.575, 0), zone.Width, zone.Depth)
			outline(folder, center + Vector3.new(0, 0.6, 0), zone.Width, zone.Depth, glow[zone.Stat])
			for _, dx in ipairs({ -1, 1 }) do
				for _, dz in ipairs({ -1, 1 }) do
					pendant(folder, center + Vector3.new(dx * 14, A.Pendant.Height, dz * 12), O.Y + 24.5)
				end
			end
			-- Baño de luz sobre el mural de la zona, desde arriba.
			local north = zone.Z < 0
			local wash = deco(folder, "BanoMural", Vector3.new(0.4, 0.4, 0.4), CFrame.lookAt(O + Vector3.new(zone.X, 19, north and -50 or 50), O + Vector3.new(zone.X, 8, north and -63 or 63)), A.BulbColor, Enum.Material.Metal)
			wash.Transparency = 1
			spot(wash, Enum.NormalId.Front, 110, 34, A.WashBrightness)
		end
	end
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		for _, d in ipairs(ring:GetDescendants()) do
			if d:IsA("Light") then d.Color, d.Brightness = A.RingLight, d.Brightness * A.RingBoost
			elseif d:IsA("BasePart") then cool(d) end
		end
	end
end

return Ambiente
