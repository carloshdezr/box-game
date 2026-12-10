-- Pase de arte (skill arte-roblox) sobre las zonas de Config/Art.Zones. Corre al final de GymService.Build,
-- antes de meter el gym al workspace. Solo cambia la apariencia: nombres, tamaños de colisión, prompts y
-- piezas que mueven los scripts (la «Pera» la balancea Apparatus.client) se quedan como estaban.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MaterialService = game:GetService("MaterialService")
local Art = require(ReplicatedStorage.Config.Art)
local Building = require(ReplicatedStorage.Config.Gym)
local GymArt = {}

local A = Art.Colors
local O = Building.Origin

local function variants()
	for name, v in pairs(Art.Variants) do
		if v.Color ~= 0 and not MaterialService:FindFirstChild(name) then
			local mv = Instance.new("MaterialVariant")
			mv.Name, mv.BaseMaterial, mv.StudsPerTile = name, v.Base, v.StudsPerTile
			mv.ColorMap = "rbxassetid://" .. v.Color
			if v.Normal ~= 0 then mv.NormalMap = "rbxassetid://" .. v.Normal end
			if v.Roughness ~= 0 then mv.RoughnessMap = "rbxassetid://" .. v.Roughness end
			mv.Parent = MaterialService
		end
	end
end

-- Material real; si la MaterialVariant tiene texturas subidas, también la usa.
local function skin(p, variant, color)
	local v = Art.Variants[variant]
	p.Material = v.Base
	if v.Color ~= 0 then p.MaterialVariant = variant end
	if color then p.Color = color end
end

local function mute(c, amount)
	local l = c.R * 0.3 + c.G * 0.59 + c.B * 0.11
	return c:Lerp(Color3.new(l, l, l), amount or Art.Desaturate)
end

local function deco(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = material or Enum.Material.Fabric
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Pera: elipsoide de cuero (no esfera perfecta), plataforma redonda de madera con aro de metal, base del
-- poste atornillada al piso y cinta en el poste.
local function speedBag(model)
	local ball = model:FindFirstChild("Pera")
	if ball then
		ball.Shape = Enum.PartType.Block
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, Vector3.new(1, 1, 1), ball
		skin(ball, "CueroPera", A.Pera)
	end
	local platform = model:FindFirstChild("Plataforma")
	if platform then
		local cf = platform.CFrame
		platform.Shape = Enum.PartType.Cylinder
		platform.Size = Vector3.new(0.35, 4, 4)
		platform.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
		platform.Material, platform.Color = Enum.Material.Wood, A.Madera
		local ring = deco(model, "AroPlataforma", Vector3.new(0.12, 4.15, 4.15), platform.CFrame * CFrame.new(-0.2, 0, 0), A.Metal, Enum.Material.Metal)
		ring.Shape = Enum.PartType.Cylinder
	end
	local post0 = model:FindFirstChild("Poste")
	if post0 then
		-- Poste redondo (antes barra cuadrada).
		local cf = post0.CFrame
		post0.Shape, post0.Size = Enum.PartType.Cylinder, Vector3.new(post0.Size.Y, 0.55, 0.55)
		post0.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
	end
	for _, name in ipairs({ "Poste", "Brazo", "Giro" }) do
		local p = model:FindFirstChild(name)
		if p then p.Material, p.Color = Enum.Material.Metal, name == "Giro" and A.MetalClaro or A.Metal end
	end
	local post = model:FindFirstChild("Poste")
	if post then
		local foot = post.Position - Vector3.new(0, post.Size.X / 2, 0)
		local base = deco(model, "BasePoste", Vector3.new(2.2, 0.18, 2.2), CFrame.new(foot + Vector3.new(0, 0.09, 0)), A.Metal, Enum.Material.DiamondPlate)
		base.CastShadow = true
		for _, d in ipairs({ Vector3.new(0.8, 0, 0.8), Vector3.new(-0.8, 0, 0.8), Vector3.new(0.8, 0, -0.8), Vector3.new(-0.8, 0, -0.8) }) do
			deco(model, "Tornillo", Vector3.new(0.16, 0.08, 0.16), CFrame.new(foot + d + Vector3.new(0, 0.2, 0)), A.MetalClaro, Enum.Material.Metal)
		end
		-- Cinta de tela gastada a la altura de las manos.
		for i, y in ipairs({ 2.6, 2.95 }) do
			local tape = deco(model, "CintaPoste", Vector3.new(0.22, 0.6, 0.6), CFrame.new(foot + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2), i == 1 and A.CintaClara or A.Cinta)
			tape.Shape = Enum.PartType.Cylinder
		end
	end
end

local function inZone(rel, zone)
	return math.abs(rel.X - zone.X) <= zone.Width / 2 + 0.5 and rel.Z >= (Building.RailZ or -3) - 1.5 and rel.Z <= 27
end

local function applyZone(root, zone)
	local floorParts = {}
	for _, p in ipairs(root:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 and inZone(p.Position - O, zone) then
			local n = p.Name
			if n:match("^PisoZona") then
				-- Hule más claro que antes: en negro casi puro la textura del material no se nota.
				skin(p, "HuleGym", mute(A.Hule:Lerp(p.Color, 0.3), 0.4))
			elseif n == "Tapete" then
				skin(p, "HuleGym", A.Tapete)
				table.insert(floorParts, p)
			elseif n == "OrillaTapete" then
				-- Antes neón amarillo puro en cada tapete; ahora pintura amarilla gastada con un poco de brillo.
				p.Material, p.Color = Enum.Material.Concrete, mute(p.Color, 0.35):Lerp(Color3.fromRGB(90, 80, 60), 0.15)
			elseif n == "OrillaZona" then
				p.Material, p.Color = Enum.Material.Concrete, mute(p.Color:Lerp(Color3.fromRGB(70, 66, 60), 0.25), 0.3)
			elseif n == "LineaPiso" then
				p.Material, p.Color = Enum.Material.Concrete, A.Linea
			elseif n == "MuralFondo" then
				-- La pintura se ve sobre yeso: el fondo crema del letrero pasa a ser la pared misma.
				skin(p, "ParedYeso", mute(p.Color, 0.15))
				for _, gui in ipairs(p:GetChildren()) do
					local bg = gui:IsA("SurfaceGui") and gui:FindFirstChildWhichIsA("Frame")
					if bg then bg.BackgroundTransparency = 1 end
				end
			elseif n == "Silueta" then
				p.Material = Enum.Material.Concrete
			elseif n == "RackEquipo" then
				-- Peras de repuesto colgadas (antes cajas de color).
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, Vector3.new(0.85, 0.75, 1.2), p
				p.Material, p.Color = Enum.Material.Leather, A.Pera:Lerp(Color3.fromRGB(70, 46, 34), 0.2)
			elseif n == "RackTablero" then
				-- Tablero de madera con marco de metal (antes caja negra).
				p.Material, p.Color = Enum.Material.WoodPlanks, A.Madera:Lerp(Color3.fromRGB(60, 50, 42), 0.35)
				local frame = deco(p.Parent, "MarcoTablero", p.Size + Vector3.new(0.2, 0.2, -0.1), p.CFrame * CFrame.new(0, 0, -0.06), A.Metal, Enum.Material.Metal)
				frame.CastShadow = true
			elseif n == "RackBanca" then
				p.Material, p.Color = Enum.Material.Fabric, Color3.fromRGB(46, 44, 44) -- acolchado
			elseif n:match("^Rack") then
				p.Material, p.Color = Enum.Material.Metal, A.Metal
			elseif p.Material == Enum.Material.SmoothPlastic or p.Material == Enum.Material.Plastic then
				-- Lo que quede de plástico (letreros con imagen, pantallas) solo pierde brillo y saturación.
				p.Color = mute(p.Color)
			elseif p.Material ~= Enum.Material.Neon then
				p.Color = mute(p.Color)
			end
		end
	end
	for _, model in ipairs(root:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("StationType") == "Pera" then
			local cf = model:GetBoundingBox()
			if inZone(cf.Position - O, zone) then speedBag(model) end
		end
	end
	-- Desgaste: marcas de suela oscuras y cinta en las esquinas de cada tapete.
	local rng = Random.new(zone.X * 1000)
	for _, p in ipairs(floorParts) do
		if p.Name == "Tapete" then
			local top = p.CFrame * CFrame.new(0, p.Size.Y / 2 + 0.01, 0)
			for _ = 1, 5 do
				local mark = deco(p.Parent, "MarcaSuela", Vector3.new(rng:NextNumber(0.8, 2.2), 0.02, rng:NextNumber(0.25, 0.6)),
					top * CFrame.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-5, 5)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), A.Mancha, Enum.Material.Rubber)
				mark.Transparency = rng:NextNumber(0.55, 0.75)
			end
			for _, s in ipairs({ { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
				deco(p.Parent, "CintaTapete", Vector3.new(1.4, 0.03, 0.35),
					top * CFrame.new(s[1] * (p.Size.X / 2 - 0.9), 0, s[2] * (p.Size.Z / 2 - 0.5)) * CFrame.Angles(0, math.rad(s[1] * s[2] * 35), 0), A.CintaClara)
			end
		end
	end
end

function GymArt.Apply(root)
	variants()
	local wanted = {}
	for _, name in ipairs(Art.Zones) do wanted[name] = true end
	for _, zone in ipairs(Building.StatZones or {}) do
		if wanted[zone.Stat] then applyZone(root, zone) end
	end
end

return GymArt
