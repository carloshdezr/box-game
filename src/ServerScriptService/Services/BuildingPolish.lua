-- Acabado fino del edificio principal y del gym (2026-12-13, skill arte-roblox): que todo se vea más suave.
-- - Sombra de contacto: franjas con degradado donde el muro toca el piso y el techo (oclusión ambiental
--   pintada; Roblox no la calcula). Quita el corte duro entre planos.
-- - Zoclo biselado: cuña a lo largo de la base de cada muro (sin esquina de 90° contra el piso).
-- Solo adorno: no choca, no se detecta con rayos y no proyecta sombra.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Travel = require(ReplicatedStorage.Config.Travel)
local Theme = require(ReplicatedStorage.Config.Theme)

local Polish = {}
local C = Theme.Gym

local function deco(parent, class, name, size, cframe, color, material)
	local p = Instance.new(class)
	p.Name, p.Size, p.CFrame = name, size, cframe
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Color, p.Material = color or Color3.new(0, 0, 0), material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

-- Franja de sombra: una pieza invisible con una SurfaceGui de degradado (oscuro en la orilla `dark`).
local function shadowStrip(parent, size, cframe, face, rotation, strength)
	local p = deco(parent, "Part", "SombraContacto", size, cframe)
	p.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 3
	gui.LightInfluence, gui.Parent = 1, p
	local f = Instance.new("Frame")
	f.Size, f.BackgroundColor3, f.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(10, 8, 12), 0
	f.Parent = gui
	local g = Instance.new("UIGradient")
	g.Rotation = rotation
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - strength), NumberSequenceKeypoint.new(0.45, 1 - strength * 0.35), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = f
	return p
end

-- Un muro: de a a b (a la altura que sea), normal hacia dentro del cuarto, piso y techo en y.
local function wallRun(parent, a, b, normal, floorY, ceilingY, color)
	local length = (b - a).Magnitude
	local mid = Vector3.new((a.X + b.X) / 2, 0, (a.Z + b.Z) / 2)
	local function facing(y) -- X a lo largo del muro, LookVector hacia el cuarto
		local pos = mid + Vector3.new(0, y, 0)
		return CFrame.lookAt(pos, pos + normal)
	end
	-- Piso: 3.5 studs de sombra suave junto al muro (oscuro del lado del muro).
	shadowStrip(parent, Vector3.new(length, 0.05, 3.5), facing(floorY + 0.06) * CFrame.new(0, 0, -1.75), Enum.NormalId.Top, -90, 0.5)
	-- Techo: el muro se oscurece 3 studs bajo el techo.
	shadowStrip(parent, Vector3.new(length, 2.2, 0.05), facing(ceilingY - 1.1) * CFrame.new(0, 0, -0.08), Enum.NormalId.Front, 90, 0.45)
	-- Zoclo biselado: la cara inclinada de la cuña mira al cuarto.
	deco(parent, "WedgePart", "ZocloBisel", Vector3.new(length, 0.5, 0.5), facing(floorY + 0.25) * CFrame.new(0, 0, -0.25), color, Enum.Material.Concrete)
end

function Polish.Apply(root)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Acabado", root
	-- Edificio principal (Config/Gym): paredes laterales, fondo y entrada.
	local O, W, N, S, H = Building.Origin, Building.HalfWidth, Building.North, Building.South, Building.WallHeight
	local f, top = O.Y + 0.5, O.Y + H
	local function v(x, z) return Vector3.new(O.X + x, 0, O.Z + z) end
	wallRun(folder, v(-W + 0.5, N + 0.5), v(-W + 0.5, S - 0.5), Vector3.new(1, 0, 0), f, top, C.Wainscot)
	wallRun(folder, v(W - 0.5, N + 0.5), v(W - 0.5, S - 0.5), Vector3.new(-1, 0, 0), f, top, C.Wainscot)
	wallRun(folder, v(-W + 0.5, N + 0.5), v(W - 0.5, N + 0.5), Vector3.new(0, 0, 1), f, top, C.Wainscot)
	local door = Building.DoorWidth / 2
	wallRun(folder, v(-W + 0.5, S - 0.5), v(-door - 0.5, S - 0.5), Vector3.new(0, 0, -1), f, top, C.Wainscot)
	wallRun(folder, v(door + 0.5, S - 0.5), v(W - 0.5, S - 0.5), Vector3.new(0, 0, -1), f, top, C.Wainscot)
	-- Gym (Config/Travel): muros de ladrillo de los cuatro lados.
	local G, GW, GD = Travel.Origin, Travel.Width / 2, Travel.Depth / 2
	local gf, gtop = G.Y + 0.5, G.Y + (Travel.Height or 25)
	local function g(x, z) return Vector3.new(G.X + x, 0, G.Z + z) end
	wallRun(folder, g(-GW + 0.5, -GD + 0.5), g(GW - 0.5, -GD + 0.5), Vector3.new(0, 0, 1), gf, gtop, C.Wainscot)
	wallRun(folder, g(-GW + 0.5, GD - 0.5), g(GW - 0.5, GD - 0.5), Vector3.new(0, 0, -1), gf, gtop, C.Wainscot)
	wallRun(folder, g(-GW + 0.5, -GD + 0.5), g(-GW + 0.5, GD - 0.5), Vector3.new(1, 0, 0), gf, gtop, C.Wainscot)
	wallRun(folder, g(GW - 0.5, -GD + 0.5), g(GW - 0.5, GD - 0.5), Vector3.new(-1, 0, 0), gf, gtop, C.Wainscot)
end

return Polish
