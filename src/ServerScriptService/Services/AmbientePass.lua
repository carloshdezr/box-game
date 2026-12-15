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
	local up = CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2)
	for _, step in ipairs(L.Steps) do -- { alto, diámetro, altura }
		local ring = deco(folder, "Campana", Vector3.new(step[1], step[2], step[2]), up * CFrame.new(step[3], 0, 0), L.Shade, Enum.Material.Metal)
		ring.Shape = Enum.PartType.Cylinder
	end
	local bulb = deco(folder, "FocoColgante", Vector3.new(L.Bulb, 0.5, L.Bulb), CFrame.new(position + Vector3.new(0, -0.1, 0)), A.BulbColor, Enum.Material.Neon)
	mesh(bulb, Enum.MeshType.Sphere)
	spot(bulb, Enum.NormalId.Bottom, L.Angle, L.Range, L.Brightness)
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
			elseif d.Material == Enum.Material.Brick and isWall(d.Name) then
				d.Color = A.Brick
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
	local lobby, floor = Building.Zones.Recepcion, gym:FindFirstChild("Piso", true)
	if floor then
		local z0, z1, half = lobby.MinZ + 1, lobby.MaxZ - 1, Building.HalfWidth - 1
		local top = floor.Position.Y + floor.Size.Y / 2 + 0.005
		tiles(folder, Vector3.new(Building.Origin.X, top, Building.Origin.Z + (z0 + z1) / 2), half * 2, z1 - z0)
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
