-- Revisión de guantes (Edit del lugar de pruebas, por MCP). Arma boxeadores temporales en y=300,
-- les pone una pose de las KeyframeSequence y mide cuánto espacio queda entre guante y cara.
-- No guarda nada ni toca datos de jugadores. Al terminar: _G.GloveCheck.clean().
assert(game.PlaceId == 111090309292395)
local RS = game.ReplicatedStorage
-- Studio guarda en caché los módulos ya requeridos; se usan copias frescas para probar el código recién sincronizado.
local copies = game.ServerStorage:FindFirstChild("RevisionModulos")
if copies then copies:Destroy() end
copies = Instance.new("Folder")
copies.Name = "RevisionModulos"
for _, name in ipairs({ "BoxerRig", "BoxerKeyframes", "BoxingMotion", "Config", "CapturedAnimations" }) do
	local original = RS:FindFirstChild(name)
	if original then original:Clone().Parent = copies end
end
copies.Parent = game.ServerStorage
local Rig = require(copies.BoxerRig)
local Sequences = require(copies.BoxerKeyframes)
local Settings = require(copies.Config.Boxer)
local Physique = require(copies.Config.Physique)
local Motion = require(copies.BoxingMotion)

local stage = workspace:FindFirstChild("RevisionGuantes") or Instance.new("Folder")
stage.Name, stage.Parent = "RevisionGuantes", workspace
local check = {}
_G.GloveCheck = check

local function sample(sequence, t)
	local keys = sequence:GetKeyframes()
	table.sort(keys, function(a, b) return a.Time < b.Time end)
	local a, b = keys[1], keys[#keys]
	for i = 1, #keys - 1 do
		if keys[i].Time <= t and keys[i + 1].Time >= t then a, b = keys[i], keys[i + 1] break end
	end
	local f = b.Time > a.Time and math.clamp((t - a.Time) / (b.Time - a.Time), 0, 1) or 0
	local poses = {}
	for _, p in ipairs(a:GetDescendants()) do
		if p:IsA("Pose") then
			local other = b:FindFirstChild(p.Name, true)
			poses[p.Name] = p.CFrame:Lerp(other and other.CFrame or p.CFrame, f)
		end
	end
	return poses
end

-- level: índice de Config/Physique (1 Flaco … 5 Bestia).
function check.make(name, level, x)
	local old = stage:FindFirstChild(name)
	if old then old:Destroy() end
	local stat = Physique.Levels[level].Average or ({ 1, 25, 75, 150, 300 })[level]
	local m = Rig.Create({ Fuerza = stat, Velocidad = stat, Stamina = stat, Defensa = stat, Appearance = { Skin = 1, Hair = 1, Face = 1, Shorts = 1 } })
	m.Name = name
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") then j:SetAttribute("BaseC0", j.C0) end
		if j:IsA("BasePart") then j.Anchored = true j.CanCollide = false end
	end
	m:SetAttribute("X", x)
	m.Parent = stage
	return m
end

-- Pone la pose del clip a la fracción t de su duración y devuelve el espacio mínimo guante-cara (studs).
function check.pose(m, clip, fraction, side)
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") and j:GetAttribute("BaseC0") then j.C0 = j:GetAttribute("BaseC0") end
	end
	local seq = Sequences.Build(clip, m)
	local duration = Settings.PunchSeconds[clip] or Settings.AnimationSeconds[clip] or seq:GetKeyframes()[#seq:GetKeyframes()].Time
	local poses = sample(seq, duration * fraction)
	seq:Destroy()
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") then j.C0 = j:GetAttribute("BaseC0") * (poses[j.Part1.Name] or CFrame.identity) end
	end
	Rig.AssemblePreview(m)
	local rotation = side and CFrame.Angles(0, math.pi / 2, 0) or CFrame.identity
	m:PivotTo(CFrame.new(m:GetAttribute("X"), 300, 0) * rotation)
	-- Mismo cálculo que el juego (BoxingMotion.FaceGap).
	local head = m.Head
	local gap = math.huge
	for _, g in ipairs(m.BoxingGloves:GetChildren()) do
		if g.Name:match("Glove$") then
			local radius = math.max(g.Size.X, g.Size.Y, g.Size.Z) / 2
			gap = math.min(gap, Motion.FaceGap(head, head.CFrame:PointToObjectSpace(g.Position), radius))
		end
	end
	return gap
end

function check.clean()
	stage:Destroy()
	-- La plantilla armada en Edit no debe quedarse en el lugar.
	local template = RS:FindFirstChild("BoxeadorPlantilla")
	if template then template:Destroy() end
	copies:Destroy()
	_G.GloveCheck = nil
end
return "ok"
