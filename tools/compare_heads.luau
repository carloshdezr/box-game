-- Comparación de tamaño de cabeza (100 %, 85 %, 75 %). Ejecutar por MCP en Edit del único lugar
-- autorizado. Crea modelos temporales en workspace.ComparacionCabezas; no guardar el lugar.
-- _G.HeadReview.show(fisico, animacion, deLado, fraccion) posa los tres y devuelve la separación guante-cara.
-- _G.HeadReview.sweep(fisico) recorre todas las animaciones de boxeo y devuelve la separación mínima por tamaño.
-- _G.HeadReview.clean() borra todo y regresa la cámara.
assert(game.PlaceId == 111090309292395)
local RS = game.ReplicatedStorage
local Rig = require(RS.BoxerRig)
local Character = require(RS.Config.Character)
local Sequences = require(RS.BoxerKeyframes)
local Settings = require(RS.Config.Boxer)
if workspace:FindFirstChild("ComparacionCabezas") then workspace.ComparacionCabezas:Destroy() end
local stage = Instance.new("Folder")
stage.Name, stage.Parent = "ComparacionCabezas", workspace
local camera = workspace.CurrentCamera
local saved = { CFrame = camera.CFrame, FOV = camera.FieldOfView }
local ratios = { 1, 0.85, 0.75 }
-- Lejos de los modelos de referencia que ya están en el lugar.
local O = Vector3.new(400, 0, 0)
local applied = Character.HeadScale

local floor = Instance.new("Part")
floor.Anchored, floor.Size, floor.Position, floor.Color = true, Vector3.new(26, 0.2, 12), O + Vector3.new(0, 99.9, 0), Color3.fromRGB(44, 49, 60)
floor.Parent = stage
local wall = Instance.new("Part")
wall.Anchored, wall.Size, wall.Position, wall.Color = true, Vector3.new(26, 14, 0.2), O + Vector3.new(0, 106, 4), Color3.fromRGB(65, 72, 86)
wall.Parent = stage

local function sample(sequence, t)
	local keys = sequence:GetKeyframes()
	table.sort(keys, function(a, b) return a.Time < b.Time end)
	local a, b = keys[1], keys[#keys]
	for i = 1, #keys - 1 do
		if keys[i].Time <= t and keys[i + 1].Time >= t then a, b = keys[i], keys[i + 1] break end
	end
	local fraction = b.Time > a.Time and math.clamp((t - a.Time) / (b.Time - a.Time), 0, 1) or 0
	local poses = {}
	for _, p in ipairs(a:GetDescendants()) do
		if p:IsA("Pose") then
			local other = b:FindFirstChild(p.Name, true)
			poses[p.Name] = p.CFrame:Lerp(other and other.CFrame or p.CFrame, fraction)
		end
	end
	return poses
end

local function build(physique)
	for _, old in ipairs(stage:GetChildren()) do if old:IsA("Model") then old:Destroy() end end
	local stat = physique == "Bestia" and 300 or 1
	local models = {}
	for i, ratio in ipairs(ratios) do
		Character.HeadScale = ratio
		local m = Rig.Create({ Fuerza = stat, Velocidad = stat, Stamina = stat, Defensa = stat })
		m.Name = tostring(math.floor(ratio * 100 + 0.5))
		m:SetAttribute("ColorJugador", Color3.fromRGB(215, 35, 45))
		Rig.Gloves(m)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("Motor6D") then d:SetAttribute("BaseC0", d.C0) end
			if d:IsA("BasePart") then d.Anchored, d.CanCollide = true, false end
		end
		m.Parent = stage
		models[i] = m
	end
	Character.HeadScale = applied
	return models
end

local function pose(m, name, t)
	local sequence = Sequences.Build(name, m)
	local transforms = sample(sequence, t)
	sequence:Destroy()
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") then j.C0 = j:GetAttribute("BaseC0") * (transforms[j.Part1.Name] or CFrame.identity) end
	end
	Rig.AssemblePreview(m)
end

-- Separación entre el frente de la cara y el guante más cercano (studs; negativo = el guante entra).
local function faceGap(m)
	local head = m.Head
	local best = math.huge
	for _, g in ipairs(m.BoxingGloves:GetChildren()) do
		if g.Name:match("Glove$") then
			-- Cabeza como elipsoide (85 % de su caja: la malla redondeada no llena las esquinas) y guante
			-- como esfera del radio menor. Separación aproximada en studs; negativa = se tocan.
			local p = head.CFrame:PointToObjectSpace(g.Position)
			local r = math.min(g.Size.X, g.Size.Y, g.Size.Z) * 0.5
			local reach = head.Size * 0.5 * 0.85 + Vector3.one * r
			local q = (p / reach).Magnitude
			best = math.min(best, (q - 1) * (reach.X + reach.Y + reach.Z) / 3)
		end
	end
	return best
end

local function label(m, text)
	local board = Instance.new("BillboardGui")
	board.Size, board.StudsOffset, board.Adornee = UDim2.fromOffset(220, 40), Vector3.new(0, 2.2, 0), m.Head
	board.Parent = m
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.Font, l.TextSize = UDim2.fromScale(1, 1), 1, Enum.Font.FredokaOne, 24
	l.TextColor3, l.TextStrokeTransparency, l.Text, l.Parent = Color3.new(1, 1, 1), 0.3, text, board
end

_G.HeadReview = {}
function _G.HeadReview.show(physique, name, side, fraction)
	local models = build(physique)
	local results = {}
	for i, m in ipairs(models) do
		local duration = Settings.PunchSeconds[name] or Settings.AnimationSeconds[name] or 1
		pose(m, name, duration * (fraction or 0.5))
		local box, size = m:GetBoundingBox()
		local turn = side and CFrame.Angles(0, math.pi / 2, 0) or CFrame.identity
		m:PivotTo(CFrame.new(O + Vector3.new((2 - i) * 6.5, 100 - (box.Position.Y - size.Y / 2) + m:GetPivot().Y, 0)) * turn)
		results[m.Name] = math.floor(faceGap(m) * 1000) / 1000
		label(m, m.Name .. " % cabeza")
	end
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(O + Vector3.new(0, 103.5, -30), O + Vector3.new(0, 103, 0))
	return results
end

function _G.HeadReview.sweep(physique)
	local models = build(physique)
	local worst = {}
	for _, name in ipairs({ "Guardia", "Bloqueo", "CaminarPelea", "CaminarBloqueo", "Jab", "Recto", "Gancho", "Uppercut", "Pesado", "SubirGuardia", "BajarGuardia", "Tambaleo", "Cansado", "Celebrar" }) do
		local duration = Settings.PunchSeconds[name] or Settings.AnimationSeconds[name] or 1
		for step = 0, 10 do
			for _, m in ipairs(models) do
				pose(m, name, duration * step / 10)
				local gap = faceGap(m)
				if not worst[m.Name] or gap < worst[m.Name].gap then worst[m.Name] = { gap = gap, anim = name, t = step / 10 } end
			end
		end
		task.wait()
	end
	local out = {}
	for key, value in pairs(worst) do out[key] = string.format("%.3f en %s @%.1f", value.gap, value.anim, value.t) end
	return out
end

function _G.HeadReview.clean()
	stage:Destroy()
	camera.CFrame, camera.FieldOfView = saved.CFrame, saved.FOV
	_G.HeadReview = nil
end
return "listo"
