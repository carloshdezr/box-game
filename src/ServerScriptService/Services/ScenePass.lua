-- Escena menos pesada (2026-12-14, docs/OPCIONES_SALTO_VISUAL.md propuestas A, B y C). Valores en Config/Art.lua → Scene.
--  A. Paleta de 3 colores: todo color fuerte del gym y los rings se lleva al más cercano de Rojo (acento), Pizarra
--     (fríos) o Arena (cálidos), con saturación tope; los grises y cremas se quedan casi igual.
--  B. Fondo más oscuro: gradas, público, techo, paredes, banderines y pósters bajan de brillo (y de color), para
--     que los personajes y los rings resalten. (La mitad de banderines la quita GymDecor.)
--  C. Menos letreros: se quitan pintas de piso repetidas, cenefas del ring, pósters de más y textos de adorno.
-- Solo toca GymFromRepo y los rings (tag "Ring"); no toca personajes, interfaz ni lo que se arma después.
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local Art = require(game:GetService("ReplicatedStorage").Config.Art)

local ScenePass = {}
local S = Art.Scene

local palette = {}
local toneGui = {} -- piezas cuyo SurfaceGui también pasa a la paleta
local function prepare()
	if #palette > 0 then return end
	for _, name in ipairs(S.GuiTone or {}) do toneGui[name] = true end
	for name, c in pairs(S.Palette) do
		local h, s, v = c:ToHSV()
		table.insert(palette, { name = name, h = h, s = s, v = v })
	end
end

local function hueDistance(a, b)
	local d = math.abs(a - b) % 1
	return math.min(d, 1 - d)
end

-- Color nuevo para una pieza. darken: 1 = igual; <1 = más oscuro y menos color (fondo).
local function remap(color, darken)
	local h, s, v = color:ToHSV()
	if s < S.NeutralSaturation then
		s = s * S.NeutralKeep -- grises, cremas y negros: casi igual, un poco más neutros
	else
		local target, best = nil, math.huge
		for _, p in ipairs(palette) do
			local d = hueDistance(h, p.h)
			if d < best then best, target = d, p end
		end
		h, s = target.h, math.min(s, target.s)
		v = math.min(v, S.MaxValue)
	end
	if darken < 1 then
		v = v * darken
		s = s * (0.5 + 0.5 * darken)
	end
	return Color3.fromHSV(h, s, v)
end

local function skip(part)
	if part:GetAttribute("PaletaFija") then return true end
	for _, name in ipairs(S.KeepNames) do
		if part.Name == name then return true end
	end
	return false
end

local function tone(gui)
	for _, g in ipairs(gui:GetDescendants()) do
		if g:IsA("GuiObject") then g.BackgroundColor3 = remap(g.BackgroundColor3, 1) end
		if g:IsA("TextLabel") then g.TextColor3 = remap(g.TextColor3, 1) end
		if g:IsA("UIStroke") then g.Color = remap(g.Color, 1) end
	end
end

local function paint(root, darken)
	for _, p in ipairs(root:GetDescendants()) do
		if p:IsA("BasePart") and not skip(p) then
			p.Color = remap(p.Color, darken)
		elseif p:IsA("SurfaceGui") and p.Parent and toneGui[p.Parent.Name] then
			tone(p)
		end
	end
end

-- Letreros: se quitan los que no hacen falta (Config/Art.Scene.Signs). Devuelve cuántos se quitaron.
local function trimSigns(root)
	local rules, removed = S.Signs, 0
	local parts, guis = {}, {}
	for _, name in ipairs(rules.Parts) do parts[name] = true end
	for _, name in ipairs(rules.Guis) do guis[name] = true end
	for _, d in ipairs(root:GetDescendants()) do
		if d.Parent then
			if d:IsA("BasePart") and parts[d.Name] then
				d:Destroy()
				removed += 1
			elseif d:IsA("SurfaceGui") and d.Parent:IsA("BasePart") and guis[d.Parent.Name] then
				d:Destroy()
				removed += 1
			end
		end
	end
	local posters = root:FindFirstChild("Posters")
	if posters then
		for i, poster in ipairs(posters:GetChildren()) do
			if i > rules.KeepPosters then
				poster:Destroy()
				removed += 1
			end
		end
	end
	return removed
end

function ScenePass.Apply()
	if not S or not S.Enabled then return end
	prepare()
	local gym = Workspace:FindFirstChild("GymFromRepo")
	if gym then
		for _, child in ipairs(gym:GetChildren()) do
			paint(child, S.Background[child.Name] or 1)
		end
		gym:SetAttribute("LetrerosQuitados", trimSigns(gym))
	end
	for _, ring in ipairs(CollectionService:GetTagged("Ring")) do
		paint(ring, 1)
		trimSigns(ring)
	end
end

return ScenePass
