-- Detalle fino (2026-12-15): público con el cuerpo del juego en lugar de bloques y esquinas del ring acolchadas.
-- Va al final, después de AmbientePass. Solo visual: nada choca ni se mueve. Valores en Config/Art.lua → Detalle.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local D = require(ReplicatedStorage.Config.Art).Detalle

local Detalle = {}

---------------------------------------------------------------- público
-- Copia quieta del boxeador, sentada: cada pieza se coloca siguiendo sus articulaciones.
local TORSO = { UpperTorso = true, LowerTorso = true, LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true, RightLowerArm = true }
local LEGS = { LeftUpperLeg = true, RightUpperLeg = true, LeftLowerLeg = true, RightLowerLeg = true }

local function pose(rng)
	local cheer = rng:NextNumber() < D.Publico.Cheer
	local lean, turn = math.rad(rng:NextNumber(-10, 4)), math.rad(rng:NextNumber(-22, 22))
	local up, open = math.rad(rng:NextNumber(150, 172)), math.rad(rng:NextNumber(8, 22))
	return {
		Waist = CFrame.Angles(lean, 0, 0),
		Neck = CFrame.Angles(0, turn, 0),
		LeftHip = CFrame.Angles(math.rad(88), 0, math.rad(-6)), RightHip = CFrame.Angles(math.rad(88), 0, math.rad(6)),
		LeftKnee = CFrame.Angles(math.rad(-82), 0, 0), RightKnee = CFrame.Angles(math.rad(-82), 0, 0),
		LeftShoulder = cheer and CFrame.Angles(up, 0, -open) or CFrame.Angles(math.rad(34), 0, math.rad(4)),
		RightShoulder = cheer and CFrame.Angles(up, 0, open) or CFrame.Angles(math.rad(34), 0, math.rad(-4)),
		LeftElbow = CFrame.Angles(math.rad(cheer and 18 or 48), 0, 0), RightElbow = CFrame.Angles(math.rad(cheer and 18 or 48), 0, 0),
	}
end

local function spectator(template, joints, folder, seat, seed)
	local rng = Random.new(seed)
	local shirt = D.Publico.Shirts[rng:NextInteger(1, #D.Publico.Shirts)]
	local pants = D.Publico.Pants[rng:NextInteger(1, #D.Publico.Pants)]
	local angles = pose(rng)
	local placed = { LowerTorso = seat * CFrame.new(0, D.Publico.SeatHeight, D.Publico.SeatBack) }
	local pending = table.clone(joints)
	while #pending > 0 do
		local moved = false
		for i = #pending, 1, -1 do
			local joint = pending[i]
			local from = placed[joint.From]
			if from then
				placed[joint.To] = from * joint.C0 * (angles[joint.Name] or CFrame.identity) * joint.C1:Inverse()
				table.remove(pending, i)
				moved = true
			end
		end
		if not moved then break end
	end
	local model = Instance.new("Model")
	model.Name = "Espectador"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, "GradaEstatica")
	for name, cframe in pairs(placed) do
		local p = template[name]:Clone()
		for _, child in ipairs(p:GetChildren()) do
			-- La ropa va lisa en tela; cara, pelo, manos y zapatos conservan su textura.
			if not child:IsA("SurfaceAppearance") or TORSO[name] or LEGS[name] then child:Destroy() end
		end
		if TORSO[name] or LEGS[name] then
			p.TextureID, p.Color, p.Material = "", TORSO[name] and shirt or pants, Enum.Material.Fabric
		end
		p.CFrame, p.Anchored = cframe, true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, name == "UpperTorso"
		p.Parent = model
	end
	model.Parent = folder
end

local function crowd(gym)
	local template = ReplicatedStorage:WaitForChild("BoxeadorPlantilla", 60) -- la arma BoxerRig con el primer personaje
	if not template then return end
	local joints = {}
	for _, joint in ipairs(template:GetDescendants()) do
		if joint:IsA("Motor6D") and joint.Part0 and joint.Part1 and joint.Name ~= "Root" then
			table.insert(joints, { Name = joint.Name, From = joint.Part0.Name, To = joint.Part1.Name, C0 = joint.C0, C1 = joint.C1 })
		end
	end
	for _, d in ipairs(gym:GetDescendants()) do
		if d.Name == "LugarPublico" then
			spectator(template, joints, d.Parent, d.CFrame, d:GetAttribute("Semilla") or 1)
			d:Destroy()
		end
	end
end

---------------------------------------------------------------- ring
local function add(model, name, size, cframe, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	-- Las piezas redondas están en los postes: RingView las busca para volverlas translúcidas si estorban.
	if shape then p.Shape, p.CanQuery = shape, true end
	p.Parent = model
	return p
end

-- Pieza vertical → cilindro vertical del mismo alto.
local STAND = CFrame.Angles(0, 0, math.pi / 2)

local function corner(model, pad)
	local R = D.Ring
	local h, _, v = pad.Color:ToHSV()
	local tone = v > 0.8 and pad.Color.R > 0.8 and pad.Color.B > 0.8 and R.White or Color3.fromHSV(h, R.PadSaturation, R.PadValue)
	local height, at = pad.Size.Y, pad.CFrame
	-- Tres cojines redondos de cuero con una correa entre cada uno, en vez de una caja lisa.
	local third = height / 3
	local group = Instance.new("Folder")
	group.Name, group.Parent = "Esquinero", model
	for i = -1, 1 do
		local cushion = add(group, "Cojin", Vector3.new(third - 0.1, R.PadWidth, R.PadWidth), at * CFrame.new(0, i * third, 0) * STAND, tone, Enum.Material.Leather, Enum.PartType.Cylinder)
		cushion.CastShadow = i == 0
		for _, edge in ipairs({ -1, 1 }) do -- orilla más angosta: el cojín se ve abultado
			add(group, "CojinOrilla", Vector3.new(0.1, R.PadWidth * 0.9, R.PadWidth * 0.9), at * CFrame.new(0, i * third + edge * (third / 2 - 0.02), 0) * STAND, tone:Lerp(Color3.new(), 0.35), Enum.Material.Leather, Enum.PartType.Cylinder)
		end
	end
	pad:Destroy()
end

local function ring(model)
	local R = D.Ring
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if d.Name == "Almohadilla" then corner(model, d)
			elseif d.Name == "TapaPoste" then
				add(model, "TapaRedonda", Vector3.new(0.22, 0.8, 0.8), CFrame.new(d.Position) * STAND, R.Metal, Enum.Material.Metal, Enum.PartType.Cylinder)
				d:Destroy()
			elseif d.Name == "Plataforma" then
				d.Color, d.Material = R.Skirt, Enum.Material.Fabric
				local s = d.Size
				-- Filo de metal arriba y zócalo: el faldón deja de ser una caja negra.
				add(model, "FiloRing", Vector3.new(s.X + 0.16, 0.14, s.Z + 0.16), d.CFrame * CFrame.new(0, s.Y / 2 - 0.12, 0), R.Metal, Enum.Material.Metal)
				add(model, "ZocaloRing", Vector3.new(s.X + 0.12, 0.3, s.Z + 0.12), d.CFrame * CFrame.new(0, -s.Y / 2 + 0.15, 0), R.Base, Enum.Material.Metal)
			elseif d.Name == "Barandal" or d.Name == "PosteBarandal" then d.Color = R.Rail
			elseif d.Name == "LuzEstado" then
				local base = d.CFrame * CFrame.new(0, -d.Size.Y / 2 + 0.1, 0)
				d.Size, d.CanQuery = Vector3.one * R.Lamp, true -- RingView lo aclara si queda junto a la cámara
				d.CFrame = base * CFrame.new(0, 0.1, 0)
				add(model, "BaseLuz", Vector3.new(0.5, R.Lamp * 0.8, R.Lamp * 0.8), base * CFrame.new(0, -0.2, 0) * STAND, R.Base, Enum.Material.Metal, Enum.PartType.Cylinder)
			end
		end
	end
end

---------------------------------------------------------------- recepción
-- Caja de exhibición: baúl con esquineros y cantos de metal, tapa, broche y asa (como el dibujo de la tienda).
local function chest(box)
	local L, folder, cf, s = D.Lobby, box.Parent, box.CFrame, box.Size.X
	local color = box.Color
	box.Color, box.Material = L.ChestBody:Lerp(color, 0.35), Enum.Material.Metal
	local tall, half = box.Size.Y, s / 2
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			add(folder, "CantoCaja", Vector3.new(0.24, tall + 0.1, 0.24), cf * CFrame.new(x * (half - 0.05), 0, z * (half - 0.05)), L.ChestTrim, Enum.Material.Metal)
		end
		for _, y in ipairs({ -1, 1 }) do
			local at = cf * CFrame.new(0, y * (tall / 2 - 0.05), 0)
			add(folder, "CantoCaja", Vector3.new(s + 0.08, 0.24, 0.24), at * CFrame.new(0, 0, x * (half - 0.05)), L.ChestTrim, Enum.Material.Metal)
			add(folder, "CantoCaja", Vector3.new(0.24, 0.24, s + 0.08), at * CFrame.new(x * (half - 0.05), 0, 0), L.ChestTrim, Enum.Material.Metal)
		end
		-- Franja encendida donde abre la tapa y broche, por delante y por detrás.
		add(folder, "LuzCaja", Vector3.new(s - 0.4, 0.08, 0.06), cf * CFrame.new(0, tall * 0.18, x * (half + 0.01)), color, Enum.Material.Neon)
		add(folder, "BrocheCaja", Vector3.new(0.5, 0.62, 0.16), cf * CFrame.new(0, tall * 0.14, x * (half + 0.06)), L.ChestTrim, Enum.Material.Metal)
		add(folder, "AsaCaja", Vector3.new(0.16, 0.4, 0.16), cf * CFrame.new(x * 0.5, tall / 2 + 0.2, 0), L.ChestTrim, Enum.Material.Metal)
	end
	add(folder, "AsaCaja", Vector3.new(1.16, 0.18, 0.2), cf * CFrame.new(0, tall / 2 + 0.42, 0), L.ChestTrim, Enum.Material.Metal)
end

-- Copa: tazón redondo con boca, en lugar de un cilindro.
local function cup(top)
	local folder, at, color = top.Parent, CFrame.new(top.Position), D.Lobby.Trophy
	local bowl = add(folder, "CopaTazon", Vector3.new(0.78, 0.95, 0.78), at * CFrame.new(0, 0.02, 0), color, Enum.Material.Metal)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, bowl
	add(folder, "CopaBoca", Vector3.new(0.14, 0.84, 0.84), at * CFrame.new(0, 0.3, 0) * STAND, color, Enum.Material.Metal, Enum.PartType.Cylinder)
	add(folder, "CopaHueco", Vector3.new(0.02, 0.68, 0.68), at * CFrame.new(0, 0.38, 0) * STAND, color:Lerp(Color3.new(), 0.6), Enum.Material.Metal, Enum.PartType.Cylinder)
	add(folder, "CopaNudo", Vector3.new(0.1, 0.36, 0.36), at * CFrame.new(0, -0.6, 0) * STAND, color, Enum.Material.Metal, Enum.PartType.Cylinder)
	for _, x in ipairs({ -1, 1 }) do -- asas delgadas en C
		for _, piece in ipairs({ { 0.5, 0.2, 0.3, 0.07 }, { 0.62, 0.02, 0.07, 0.4 }, { 0.46, -0.18, 0.36, 0.07 } }) do
			add(folder, "CopaAsa", Vector3.new(piece[3], piece[4], 0.08), at * CFrame.new(x * piece[1], piece[2], 0), color, Enum.Material.Metal)
		end
	end
	top:Destroy()
end

-- Locker: puerta con marco, rendijas en lugar de un cuadro negro.
local function locker(box)
	local folder, cf, s = box.Parent, box.CFrame, box.Size
	local dark = box.Color:Lerp(Color3.new(), 0.6)
	local face = s.X / 2 + 0.01
	for _, z in ipairs({ -1, 1 }) do
		add(folder, "MarcoLocker", Vector3.new(0.06, s.Y - 0.1, 0.06), cf * CFrame.new(face, 0, z * (s.Z / 2 - 0.06)), dark, Enum.Material.Metal)
	end
	for _, y in ipairs({ 2.2, 2.4, 2.6, 2.8, -2.8, -2.6 }) do
		add(folder, "RendijaLocker", Vector3.new(0.06, 0.07, 1), cf * CFrame.new(face, y, 0), dark, Enum.Material.Metal)
	end
end

local function lobby(gym)
	for _, d in ipairs(gym:GetDescendants()) do
		if d:IsA("BasePart") then
			if d.Name == "CajaExhibicion" then chest(d)
			elseif d.Name == "CopaArriba" then cup(d)
			elseif d.Name == "Copa" then d.Color = D.Lobby.Trophy
			elseif d.Name == "Locker" then locker(d)
			elseif d.Name == "ListonCaja" or d.Name == "Asa" or (d.Name == "Rejilla" and d.Parent.Name == "Recepcion") then d:Destroy() end
		end
	end
end

function Detalle.Apply()
	if not D or not D.Enabled then return end
	local gym = Workspace:FindFirstChild("GymFromRepo")
	if gym then
		task.spawn(crowd, gym)
		lobby(gym)
		for _, d in ipairs(gym:GetDescendants()) do
			local paint = d:IsA("BasePart") and D.Parts[d.Name]
			if paint then
				d.Color = paint.Color
				if paint.Material then d.Material = paint.Material end
			end
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("Ring")) do ring(model) end
end

return Detalle
