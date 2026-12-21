-- Revisión de cruces brazo/cuerpo (Edit del lugar de pruebas, por MCP; 2026-12-10). Arma boxeadores temporales
-- (Flaco … Bestia), recorre los cuadros de cada animación (cuadros clave y puntos medios) y mide el espacio entre las
-- esferas de cada brazo (guante, antebrazo, mitad del brazo junto al codo) y el cuerpo, de dos formas:
--   molde = contra Config/BodyShape (lo mismo que corrige el juego, BodyClearance.Fix);
--   malla = contra los vértices reales de las mallas del cuerpo (EditableMesh), la medida de verdad.
-- Negativo = se cruza. No guarda nada ni toca datos de jugadores. Al terminar: _G.BodyCheck.clean().
-- Uso: _G.BodyCheck.run(nivel, {clips}, corregir) → tabla de resultados por clip.
assert(game.PlaceId == 111090309292395)
local RS = game.ReplicatedStorage
local AS = game:GetService("AssetService")
local copies = game.ServerStorage:FindFirstChild("RevisionModulos")
if copies then copies:Destroy() end
copies = Instance.new("Folder")
copies.Name = "RevisionModulos"
for _, name in ipairs({ "BoxerRig", "BoxerKeyframes", "BoxingMotion", "BodyClearance", "Config", "CapturedAnimations" }) do
	local original = RS:FindFirstChild(name)
	if original then original:Clone().Parent = copies end
end
copies.Parent = game.ServerStorage
local Rig = require(copies.BoxerRig)
local Sequences = require(copies.BoxerKeyframes)
local Clearance = require(copies.BodyClearance)
local Settings = require(copies.Config.Boxer)
local MotionConfig = require(copies.Config.BoxingMotion)
local Character = require(copies.Config.Character)
local Physique = require(copies.Config.Physique)
local check = { Rig = Rig, Character = Character, MotionConfig = MotionConfig }
_G.BodyCheck = check
check.Clips = { "Parado", "SubirGuardia", "BajarGuardia", "Guardia", "Bloqueo", "CaminarPelea", "CaminarBloqueo", "Correr",
	"Jab", "Recto", "Gancho", "Uppercut", "Pesado", "ContraIzq", "ContraDer", "EsquiveIzq", "EsquiveDer", "EsquiveAtras",
	"EsquiveAbajo", "GolpeLigero", "GolpeFuerte", "Mareo", "KO", "Cansado", "Celebrar" }

-- Vértices reales del cuerpo en fracciones del tamaño de la pieza (como el molde). Sin las puntas del pelo
-- (ver tools/cuerpo/molde.py).
local verts = {}
for _, name in ipairs(Clearance.Body) do
	local mesh = AS:CreateEditableMeshAsync(Content.fromAssetId(Character.Parts[name].Mesh))
	local list = {}
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, v in ipairs(mesh:GetVertices()) do
		local p = mesh:GetPosition(v)
		list[#list + 1] = p
		lo, hi = lo:Min(p), hi:Max(p)
	end
	mesh:Destroy()
	local size, mid = hi - lo, (hi + lo) / 2
	local out, every = {}, math.max(1, math.floor(#list / 6000))
	for i = 1, #list, every do
		local f = (list[i] - mid) / size
		-- La malla del torso trae unos vértices sueltos muy arriba (dentro de la cabeza, invisibles): no cuentan.
		local stray = name == "UpperTorso" and f.Y > 0.08
		if not stray and (name ~= "Head" or f.Y < -0.5 + 0.78) then out[#out + 1] = f end
	end
	verts[name] = out
end

local stage = workspace:FindFirstChild("RevisionCuerpoPoses") or Instance.new("Folder")
stage.Name, stage.Parent = "RevisionCuerpoPoses", workspace
local models = {}
function check.model(level)
	if models[level] and models[level].Parent then return models[level] end
	local stat = Physique.Levels[level].Minimum
	local m = Rig.Create({ Fuerza = stat, Velocidad = stat, Stamina = stat, Defensa = stat })
	m.Name = "Nivel" .. level
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false end
	end
	m.Parent = stage
	models[level] = m
	return m
end

local function poseAt(sequence, t)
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
			local ca = p.Weight > 0 and p.CFrame or CFrame.identity
			local cb = other and other.Weight > 0 and other.CFrame or ca
			poses[p.Name] = ca:Lerp(cb, f)
		end
	end
	return poses
end

-- Espacio real: vértice del cuerpo más metido en cada esfera del brazo.
local function meshGap(m, cf, center, radius)
	local best, name = math.huge, nil
	for _, part in ipairs(Clearance.Body) do
		local size = m[part].Size
		local rel = cf[part]:PointToObjectSpace(center)
		if rel.Magnitude < size.Magnitude / 2 + radius + 0.05 then
			for _, f in ipairs(verts[part]) do
				local d = (f * size - rel).Magnitude - radius
				if d < best then best, name = d, part end
			end
		end
	end
	return best, name
end

-- Mide una animación en un modelo. fix=false: sin la corrección de cuerpo (la de cara sí). Devuelve el peor cuadro.
function check.measure(m, clip, fix, from, to, source)
	source = source or m
	local saved = MotionConfig.BodyClearance
	if fix == false then MotionConfig.BodyClearance = -math.huge end
	local ok, seq = pcall(Sequences.Build, clip, source)
	MotionConfig.BodyClearance = saved
	if not ok then return { clip = clip, error = tostring(seq) } end
	-- Pose de Parado: en el juego suena debajo y se mezcla al cambiar de animación (como en BodyClearance.Fix).
	local partner = Clearance.BlendsWithIdle(clip) and Sequences.IdlePose(source) or nil
	local keys = seq:GetKeyframes()
	table.sort(keys, function(a, b) return a.Time < b.Time end)
	-- Cuadros clave, puntos medios y una muestra cada 1/60 s (lo que se ve en pantalla).
	local times = {}
	for i, k in ipairs(keys) do
		times[#times + 1] = k.Time
		if keys[i + 1] then times[#times + 1] = (k.Time + keys[i + 1].Time) / 2 end
	end
	local duration = keys[#keys].Time
	for t = 0, duration, 1 / 60 do times[#times + 1] = t end
	-- from/to: tramo del clip (fracciones) para partir los clips largos (Mareo) en varias llamadas.
	local kept = {}
	for _, t in ipairs(times) do
		if t >= (from or 0) * duration and t <= (to or 1) * duration then kept[#kept + 1] = t end
	end
	times = kept
	local result = { clip = clip, mold = math.huge, mesh = math.huge, frames = #times, crossings = 0 }
	for i, t in ipairs(times) do
		if i % 40 == 0 then task.wait() end
		local poses = poseAt(seq, t)
		local function at(part) return poses[part] or (partner and partner[part]) or CFrame.identity end
		-- El cuadro tal cual y, si la animación se mezcla con Parado en el juego, también mezclado con ella.
		local poseList = { { Clearance.Solve(m, at), "" } }
		if partner then
			for _, w in ipairs(MotionConfig.BodyBlendWeights) do
				poseList[#poseList + 1] = { Clearance.Solve(m, function(part)
					return (partner[part] or CFrame.identity):Lerp(at(part), w)
				end), string.format(" mezcla %.0f%%", w * 100) }
			end
		end
		local frameWorst = math.huge
		for _, entry in ipairs(poseList) do
			local cf, label = entry[1], entry[2]
			for _, side in ipairs({ "Left", "Right" }) do
				for _, s in ipairs(Clearance.ArmSpheres(m, side, cf)) do
					local g1, n1 = Clearance.SphereGap(m, cf, s[1], s[2])
					local g2, n2 = meshGap(m, cf, s[1], s[2])
					frameWorst = math.min(frameWorst, g2)
					if g1 < result.mold then result.mold, result.moldAt = g1, string.format("%s %s→%s t=%.2f%s", side, s[3], tostring(n1), t / duration, label) end
					if g2 < result.mesh then result.mesh, result.meshAt = g2, string.format("%s %s→%s t=%.2f%s", side, s[3], tostring(n2), t / duration, label) end
				end
			end
		end
		if frameWorst < 0 then result.crossings += 1 end
	end
	seq:Destroy()
	return result
end

function check.run(level, clips, fix, from, to, sourceLevel)
	local m = check.model(level)
	local out = {}
	for _, clip in ipairs(clips or check.Clips) do
		local r = check.measure(m, clip, fix, from, to, sourceLevel and check.model(sourceLevel))
		out[#out + 1] = r.error and (clip .. " ERROR " .. r.error)
			or string.format("%-14s malla %+.3f (%s)  molde %+.3f  cuadros con cruce %d/%d", clip, r.mesh, r.meshAt or "-", r.mold, r.crossings, r.frames)
		task.wait()
	end
	return table.concat(out, "\n")
end

-- Pone un modelo en la pose de un clip (para capturas). pos: CFrame donde dejarlo.
function check.pose(m, clip, fraction, pos, fix)
	local saved = MotionConfig.BodyClearance
	if fix == false then MotionConfig.BodyClearance = -math.huge end
	local seq = Sequences.Build(clip, m)
	MotionConfig.BodyClearance = saved
	local keys = seq:GetKeyframes()
	local last = 0
	for _, k in ipairs(keys) do last = math.max(last, k.Time) end
	local poses = poseAt(seq, last * fraction)
	seq:Destroy()
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("Motor6D") then
			if not j:GetAttribute("BaseC0") then j:SetAttribute("BaseC0", j.C0) end
			j.C0 = j:GetAttribute("BaseC0") * (poses[j.Part1.Name] or CFrame.identity)
		end
	end
	Rig.AssemblePreview(m)
	m:PivotTo(pos)
end

function check.clean()
	stage:Destroy()
	local cuerpo = workspace:FindFirstChild("RevisionCuerpo")
	if cuerpo then cuerpo:Destroy() end
	for _, child in ipairs(RS:GetChildren()) do
		if child.Name:match("^BoxeadorPlantilla") then child:Destroy() end
	end
	copies:Destroy()
	_G.BodyCheck = nil
	_G.BodyRev = nil
end
return "ok"
