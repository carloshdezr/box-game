-- Lobby final (2026-12-18; Config/Plaza.lua, docs/propuestas-codex/plano-final.png). Plaza compacta como en los
-- simuladores populares: el spawn mira de frente al arco de los rings; a la izquierda los tres tableros de
-- clasificación (LeaderboardService), a la derecha el puesto abierto de la tienda con su tendero, y el gym y la sala VIP
-- como puertas a los lados. Corre al final del arranque (Main): quita lo viejo del lobby que queda fuera de la plaza o
-- que estorba, arma muros, arco, puesto y adornos, y mueve los portales del gym y de la sala VIP. Solo escena.
-- Colores del lobby de 8a5d19f; el color fuerte va solo en letreros y luces.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local P = require(ReplicatedStorage.Config.Plaza)
local Sign = require(ReplicatedStorage.SignKit)

local Plaza = {}
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local C = P.Colors
local FLOOR = P.Floor
local HALF = P.HalfWidth
local root

local function part(parent, name, size, cframe, color, material, collide, variant)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material or Enum.Material.Metal
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, collide == true, false, collide == true
	p.CastShadow = false -- solo los muros grandes dan sombra (se activa abajo)
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if variant then p.MaterialVariant = variant end
	p.Parent = parent
	return p
end
local function cylinder(parent, name, radius, height, cframe, color, material)
	-- Cilindro de pie: el eje del cilindro de Roblox es X, se gira 90° en Z.
	local p = part(parent, name, V3(height, radius * 2, radius * 2), cframe * CFrame.Angles(0, 0, math.rad(90)), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function ball(parent, name, size, cframe, color, material)
	local p = part(parent, name, size, cframe, color, material)
	p.Shape = Enum.PartType.Ball
	return p
end
local function light(parent, kind, color, range, brightness)
	local l = Instance.new(kind)
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, brightness, false
	l.Parent = parent
	return l
end
local function folder(name)
	local f = Instance.new("Model")
	f.Name, f.Parent = name, root
	return f
end

local function plant(model, cframe, scale)
	scale = scale or 1
	cylinder(model, "Maceta", 1.1 * scale, 1.8 * scale, cframe * CF(0, 0.9 * scale, 0), rgb(150, 120, 96), Enum.Material.Concrete)
	cylinder(model, "Tierra", 0.95 * scale, 0.1, cframe * CF(0, 1.82 * scale, 0), rgb(48, 36, 28), Enum.Material.Ground)
	local greens = { rgb(62, 112, 48), rgb(84, 136, 56), rgb(46, 92, 44) }
	for i = 1, 7 do
		local angle = i * (math.pi * 2 / 7)
		local leaf = part(model, "Hoja", V3(0.5 * scale, 0.12, 3 * scale), cframe * CF(0, 2.6 * scale, 0) * CFrame.Angles(0, angle, 0) * CFrame.Angles(math.rad(48 + i % 3 * 8), 0, 0) * CF(0, 0, -1.3 * scale), greens[i % 3 + 1], Enum.Material.Grass)
		leaf.Shape = Enum.PartType.Block
	end
end

local function glovePair(model, cframe, color)
	for _, s in ipairs({ -0.55, 0.55 }) do
		ball(model, "GuanteMuestra", V3(0.95, 1.05, 1.1), cframe * CF(s, 0.55, 0), color, Enum.Material.Leather)
		cylinder(model, "PunoMuestra", 0.38, 0.5, cframe * CF(s, 0.05, 0.1), rgb(214, 208, 196), Enum.Material.Fabric)
	end
end

local function bench(model, cframe)
	part(model, "Banca", V3(6, 0.5, 1.8), cframe * CF(0, 1.6, 0), C.Wood, Enum.Material.WoodPlanks, true)
	for _, x in ipairs({ -2.4, 2.4 }) do part(model, "PataBanca", V3(0.4, 1.4, 1.5), cframe * CF(x, 0.7, 0), C.Iron, Enum.Material.Metal) end
	part(model, "Toalla", V3(1.4, 0.12, 1.2), cframe * CF(-1.2, 1.9, 0.1), rgb(220, 214, 200), Enum.Material.Fabric)
end

local function lockers(model, cframe, count)
	for i = 0, count - 1 do
		local at = cframe * CF((i - (count - 1) / 2) * 1.7, 0, 0)
		part(model, "Locker", V3(1.6, 7, 1.6), at * CF(0, 3.5, 0), rgb(70, 84, 78), Enum.Material.Metal, true)
		for _, y in ipairs({ 5.8, 5.4, 5.0 }) do part(model, "Rendija", V3(1, 0.1, 0.05), at * CF(0, y, -0.82), rgb(30, 32, 30), Enum.Material.Metal) end
		part(model, "Manija", V3(0.12, 0.6, 0.12), at * CF(0.55, 3.6, -0.85), C.Brass, Enum.Material.Metal)
	end
	part(model, "BancaLockers", V3(count * 1.7, 0.4, 1.2), cframe * CF(0, 1.3, -2), C.Wood, Enum.Material.WoodPlanks, true)
end

local function vending(model, cframe, tint)
	part(model, "Expendedora", V3(3, 7.2, 2.4), cframe * CF(0, 3.6, 0), rgb(150, 40, 36):Lerp(tint, 0.4), Enum.Material.Metal, true)
	local glass = part(model, "VidrioExpendedora", V3(1.9, 4.6, 0.1), cframe * CF(-0.35, 4.2, -1.22), rgb(255, 236, 200), Enum.Material.Neon)
	glass.Transparency = 0.35
	for row = 0, 3 do
		for col = 0, 2 do
			cylinder(model, "Lata", 0.2, 0.7, cframe * CF(-0.95 + col * 0.6, 2.6 + row * 1.1, -1.05), ({ rgb(200, 60, 50), rgb(60, 140, 200), rgb(230, 190, 70) })[(row + col) % 3 + 1], Enum.Material.Metal)
		end
	end
	part(model, "RanuraExpendedora", V3(0.6, 1, 0.12), cframe * CF(1.05, 4, -1.22), C.Iron, Enum.Material.Metal)
end

local function trophyCase(model, cframe)
	part(model, "Vitrina", V3(8, 1, 2), cframe * CF(0, 0.5, 0), C.Wood, Enum.Material.Wood, true)
	local glass = part(model, "VidrioVitrina", V3(8, 5, 2), cframe * CF(0, 3.5, 0), rgb(200, 220, 230), Enum.Material.Glass, true)
	glass.Transparency = 0.75
	part(model, "TapaVitrina", V3(8.2, 0.3, 2.2), cframe * CF(0, 6.1, 0), C.Wood, Enum.Material.Wood)
	for i, x in ipairs({ -2.8, -0.9, 0.9, 2.8 }) do
		local hgt = 1.2 + (i % 2) * 0.5
		cylinder(model, "Trofeo", 0.25, hgt, cframe * CF(x, 1 + hgt / 2, 0), C.Brass, Enum.Material.Metal)
		ball(model, "CopaTrofeo", V3(0.9, 0.8, 0.9), cframe * CF(x, 1 + hgt + 0.35, 0), C.Brass, Enum.Material.Metal)
	end
	part(model, "Cinturon", V3(3, 0.7, 0.2), cframe * CF(0, 4.6, 0.6), rgb(40, 30, 24), Enum.Material.Leather)
	part(model, "PlacaCinturon", V3(1, 0.9, 0.25), cframe * CF(0, 4.6, 0.55), C.Brass, Enum.Material.Metal)
end

local function poster(model, cframe, info, scale)
	scale = scale or 1
	local board = part(model, "Cartel", V3(6, 8.5, 0.15) * V3(scale, scale, 1), cframe, info.Color, Enum.Material.Fabric)
	part(model, "MarcoCartel", V3(6.4, 8.9, 0.1) * V3(scale, scale, 1), cframe * CF(0, 0, 0.1), C.Iron, Enum.Material.Metal)
	local face = Sign.Surface(board, Enum.NormalId.Front, 40)
	local function text(value, y, height, color)
		local l = Sign.Text(face, "Texto", value, color or Color3.new(1, 1, 1), 3)
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, y), UDim2.fromScale(0.88, height)
		return l
	end
	text(info.Title, 0.05, 0.11, rgb(255, 214, 140))
	if info.Plain then
		text(info.A, 0.3, 0.17)
		text(info.B, 0.5, 0.17)
	else
		text(info.A, 0.24, 0.14)
		text("VS", 0.42, 0.13, rgb(255, 214, 140))
		text(info.B, 0.58, 0.14)
	end
	text(info.Foot, 0.84, 0.08, rgb(236, 226, 206))
end

local function pendant(model, at, cable)
	cable = cable or 9
	part(model, "CableLampara", V3(0.12, cable, 0.12), CF(at + V3(0, cable / 2, 0)), C.Iron, Enum.Material.Metal)
	cylinder(model, "CampanaLampara", 1.4, 1, CF(at + V3(0, 0.5, 0)), C.Iron, Enum.Material.Metal)
	local bulb = ball(model, "FocoLampara", V3(0.9, 0.9, 0.9), CF(at), rgb(255, 210, 150), Enum.Material.Neon)
	local spot = light(bulb, "SpotLight", C.Lamp, 30, 1.4)
	spot.Face, spot.Angle = Enum.NormalId.Bottom, 120
end

local function relocate(model, originalBase, target)
	if not model or not model:IsA("Model") then return end
	if not originalBase then
		local box = model:GetBoundingBox()
		originalBase = V3(box.Position.X, FLOOR, box.Position.Z)
	end
	local turn = (target - target.Position) * CFrame.Angles(0, math.pi, 0)
	model:PivotTo(CF(target.Position) * turn * CF(originalBase):Inverse() * model:GetPivot())
end

-- Marco que mira hacia `facing` (−Z local = hacia la plaza) con la base en el piso.
local function facingFrame(position, facing)
	local base = V3(position.X, FLOOR, position.Z)
	return CFrame.lookAt(base, base + V3(facing.X, 0, facing.Z))
end

---------------------------------------------------------------- 1. quitar lo viejo
local DecorFolders = { Ambiente = true, Recepcion = true, Descanso = true, TiendaCajas = true }
local Lamps = { Foco = true, Pantalla = true, Cable = true }
local function inLobby(p) return math.abs(p.X) < 75.4 and p.Z > 35.7 and p.Z < 83.4 and p.Y > FLOOR + 0.05 and p.Y < 44.5 end
local function inPlaza(p) return math.abs(p.X) < HALF + 0.7 and p.Z < P.South + 0.7 end
local function clearOld(gym)
	local removed = 0
	local keep = { PlazaLobby = true, TablerosClasificacion = true }
	for _, top in ipairs(gym:GetChildren()) do
		if not keep[top.Name] then
			local list = top:IsA("BasePart") and { top } or top:GetDescendants()
			for _, d in ipairs(list) do
				if d:IsA("BasePart") and d.Parent and inLobby(d.Position) and math.max(d.Size.X, d.Size.Z) < 60 then
					-- Fuera de la plaza no se ve nada: se quita todo. Dentro, solo los adornos y lámparas del lobby viejo.
					if not inPlaza(d.Position) or DecorFolders[top.Name] or Lamps[d.Name] then
						removed += 1
						d:Destroy()
					end
				end
			end
		end
	end
	for _, name in ipairs({ "Descanso", "TiendaCajas" }) do
		local f = gym:FindFirstChild(name)
		if f then f:Destroy() end
	end
	local edificio = gym:FindFirstChild("Edificio")
	local sign = edificio and edificio:FindFirstChild("ZonaBox", true)
	if sign then sign:Destroy() end
	local routes = Workspace:FindFirstChild("RutasLobby") -- caminos de colores del lobby anterior
	if routes then routes:Destroy() end
	return removed
end

---------------------------------------------------------------- 2. muros
-- Muro recto de a → b (x/z) con zoclo de madera, moldura de latón y cornisa de hierro del lado de la plaza.
local function wall(model, a, b, inward)
	local H, T = P.Height, 1.2
	local mid = (a + b) / 2
	local len = (b - a).Magnitude
	local frame = CFrame.lookAt(V3(mid.X, FLOOR, mid.Y), V3(mid.X + inward.X, FLOOR, mid.Y + inward.Y))
	local w = part(model, "MuroPlaza", V3(len, H, T), frame * CF(0, H / 2, T / 2), C.Brick, Enum.Material.Brick, true, "LadrilloViejo")
	w.CastShadow = true
	part(model, "Zoclo", V3(len, 3, 0.25), frame * CF(0, 1.5, -0.12), C.Wood, Enum.Material.Wood)
	part(model, "Moldura", V3(len, 0.25, 0.32), frame * CF(0, 3.1, -0.16), C.Brass, Enum.Material.Metal)
	part(model, "Cornisa", V3(len, 1, 1), frame * CF(0, H - 0.5, -0.5), C.Iron, Enum.Material.Metal)
end

-- Marco de puerta: dos pilares, dintel y una luz del color de la zona. `paint` = color del marco (hierro u oro).
local function doorFrame(model, frame, width, height, paint, glow, material)
	for _, s in ipairs({ -1, 1 }) do
		local x = s * (width / 2 + 0.8)
		part(model, "PilarPuerta", V3(1.6, height, 1.4), frame * CF(x, height / 2, -0.4), paint, material, true)
		part(model, "BasePuerta", V3(2, 1, 1.8), frame * CF(x, 0.5, -0.4), C.Iron, Enum.Material.DiamondPlate, true)
		part(model, "CapitelPuerta", V3(2, 0.5, 1.8), frame * CF(x, height - 0.25, -0.4), C.Iron, Enum.Material.Metal)
	end
	part(model, "DintelPuerta", V3(width + 3.2, 1.4, 1.4), frame * CF(0, height + 0.7, -0.4), paint, material, true)
	local lamp = part(model, "LuzPuerta", V3(1, 1, 1), frame * CF(0, height + 2, -3), glow, Enum.Material.Metal)
	lamp.Transparency = 1
	light(lamp, "PointLight", glow, 14, 1)
end

---------------------------------------------------------------- 3. arco de los rings
local function ringsArch(model)
	local R = P.Rings
	local z = P.North + 0.6 + 0.8 -- frente del muro de la zona de box
	local frame = CFrame.lookAt(V3(0, FLOOR, z), V3(0, FLOOR, z + 1))
	local w, h = R.Width, R.Height
	for _, s in ipairs({ -1, 1 }) do
		local x = s * (w / 2 + 1.6)
		part(model, "PilarRings", V3(3.2, h + 2.6, 1.6), frame * CF(x, (h + 2.6) / 2, 0), C.Wood, Enum.Material.Wood, true)
		part(model, "BasePilarRings", V3(3.8, 1.4, 2.2), frame * CF(x, 0.7, 0), C.Iron, Enum.Material.DiamondPlate, true)
		part(model, "FajaPilarRings", V3(3.5, 0.35, 1.9), frame * CF(x, h * 0.6, 0), C.Iron, Enum.Material.Metal)
		part(model, "OrillaRings", V3(0.25, h, 0.3), frame * CF(s * (w / 2 + 0.12), h / 2, -0.75), C.Brass, Enum.Material.Metal)
	end
	part(model, "DintelRings", V3(w + 6.4, 2.6, 1.8), frame * CF(0, h + 1.3, 0), C.Iron, Enum.Material.Metal, true)
	part(model, "OrillaRings", V3(w, 0.3, 0.3), frame * CF(0, h + 0.1, -0.85), C.Brass, Enum.Material.Metal)
	-- Letrero grande encima: el único color fuerte del arco.
	local sy = h + 2.6 + 3
	part(model, "PlacaRings", V3(18.6, 5.2, 0.4), frame * CF(0, sy, 0.3), C.Iron, Enum.Material.Metal)
	local board = part(model, "LetreroRings", V3(18, 4.6, 0.2), frame * CF(0, sy, 0), R.Glow, Enum.Material.Metal)
	Sign.Board(board, { Title = "RINGS", Icon = "Pesado", Color = R.Glow }, "Front", 40)
	local lamp = part(model, "LuzRings", V3(1, 1, 1), frame * CF(0, sy - 3.4, -2.5), R.Glow, Enum.Material.Metal)
	lamp.Transparency = 1
	light(lamp, "PointLight", R.Glow, 16, 1.1)
end

---------------------------------------------------------------- 4. puesto de la tienda
local function crate(model, cframe, color)
	local body = color:Lerp(rgb(40, 30, 24), 0.3)
	part(model, "CajaCuerpo", V3(2.6, 1.4, 1.8), cframe * CF(0, 0.7, 0), body, Enum.Material.Wood)
	local lid = part(model, "CajaTapa", V3(2.6, 1.8, 1.8), cframe * CF(0, 1.4, 0), body:Lerp(Color3.new(1, 1, 1), 0.08), Enum.Material.Wood)
	lid.Shape = Enum.PartType.Cylinder
	for _, x in ipairs({ -0.85, 0.85 }) do
		part(model, "CajaFleje", V3(0.25, 1.45, 1.86), cframe * CF(x, 0.72, 0), C.Brass, Enum.Material.Metal)
	end
	part(model, "CajaChapa", V3(0.5, 0.6, 0.15), cframe * CF(0, 1.1, -0.95), C.Brass, Enum.Material.Metal)
end

local function shop(model)
	local S = P.Shop
	local x0, z0, z1 = S.CounterX, S.From, S.To
	local len, zc = z1 - z0, (z0 + z1) / 2
	local face = CFrame.lookAt(V3(x0, FLOOR, zc), V3(x0 - 1, FLOOR, zc)) -- −Z = hacia la plaza (oeste)
	-- Mostrador con cubierta oscura y faja de latón.
	part(model, "Mostrador", V3(len, 3.4, 2), face * CF(0, 1.7, 0), C.Wood, Enum.Material.WoodPlanks, true)
	part(model, "CubiertaMostrador", V3(len + 0.4, 0.3, 2.4), face * CF(0, 3.55, 0), rgb(36, 30, 28), Enum.Material.Marble)
	part(model, "FajaMostrador", V3(len - 0.4, 0.3, 0.1), face * CF(0, 2.7, -1.02), C.Brass, Enum.Material.Metal)
	for i = 0, 3 do
		part(model, "PanelMostrador", V3(len / 4 - 0.6, 1.6, 0.08), face * CF(-len / 2 + len / 8 + i * len / 4, 1.5, -1.02), C.Wood:Lerp(C.Iron, 0.3), Enum.Material.Wood)
	end
	-- Las tres cajas a la vista sobre el mostrador, cada una con su letrero (ícono de la interfaz).
	local Cosmetics = require(ReplicatedStorage.Config.Cosmetics)
	local colors = {}
	for _, info in ipairs(Cosmetics.Crates) do colors[info.Id] = info.Color end
	for _, info in ipairs(S.Crates) do
		local at = CFrame.lookAt(V3(x0, FLOOR + 3.7, info.Z), V3(x0 - 1, FLOOR + 3.7, info.Z))
		crate(model, at, colors[info.Id] or C.Wood)
		local plate = part(model, "LetreroCaja", V3(3.4, 1.2, 0.15), at * CF(0, 3.1, 0), colors[info.Id] or C.Wood, Enum.Material.Metal)
		Sign.Board(plate, { Title = info.Title, Icon = info.Icon, Color = colors[info.Id] or S.Glow }, "Front", 40)
	end
	-- Repisas con guantes en la pared del fondo.
	local back = CFrame.lookAt(V3(HALF - 0.9, FLOOR, zc), V3(HALF - 1.9, FLOOR, zc))
	local tones = { rgb(164, 52, 44), rgb(52, 84, 150), rgb(36, 34, 36), rgb(196, 150, 82) }
	for i, y in ipairs({ 5.6, 8 }) do
		part(model, "Repisa", V3(len - 1, 0.3, 1.6), back * CF(0, y, 0), C.Wood, Enum.Material.Wood)
		for j = 0, 4 do glovePair(model, back * CF(-len / 2 + 2 + j * (len - 4) / 4, y + 0.15, 0), tones[(i + j) % 4 + 1]) end
	end
	-- Toldo de lona a rayas sobre postes de hierro.
	local depth = HALF - x0 + 1.5
	local tilt = CFrame.Angles(0, 0, math.rad(-12))
	local awning = CF(HALF - depth / 2 + 0.5, FLOOR + 11.6, zc) * tilt
	local stripes = 7
	for i = 0, stripes - 1 do
		local tone = i % 2 == 0 and C.Canvas or C.Canvas:Lerp(C.Wood, 0.45)
		part(model, "Toldo", V3(depth, 0.25, len / stripes), awning * CF(0, 0, -len / 2 + (i + 0.5) * len / stripes), tone, Enum.Material.Fabric)
	end
	part(model, "OrillaToldo", V3(0.3, 0.8, len), awning * CF(-depth / 2, -0.4, 0), C.Iron, Enum.Material.Metal)
	for _, z in ipairs({ z0 - 0.4, z1 + 0.2 }) do
		part(model, "PosteToldo", V3(0.5, 11.2, 0.5), CF(x0 - 1, FLOOR + 5.6, z), C.Iron, Enum.Material.Metal, true)
	end
	-- Letrero grande sobre el frente del toldo, girado un poco hacia el spawn.
	local signPos = V3(x0 - 0.6, FLOOR + 14.5, zc)
	local signFrame = CFrame.lookAt(signPos, V3(P.Spawn.X - 6, signPos.Y, P.Spawn.Y))
	part(model, "PlacaTienda", V3(11.4, 3.8, 0.4), signFrame * CF(0, 0, 0.3), C.Iron, Enum.Material.Metal)
	local board = part(model, "LetreroTienda", V3(11, 3.4, 0.2), signFrame, S.Glow, Enum.Material.Metal)
	Sign.Board(board, { Title = "TIENDA", Icon = "CajaBasica", Color = S.Glow }, "Front", 40)
	part(model, "SoporteTienda", V3(10, 0.5, 0.8), signFrame * CF(0, -1.95, 0.3), C.Iron, Enum.Material.Metal)
	-- Luz cálida bajo el toldo y luz naranja del letrero.
	local under = part(model, "LuzToldo", V3(1, 1, 1), CF(x0 + 2.5, FLOOR + 9.5, zc), C.Lamp, Enum.Material.Metal)
	under.Transparency = 1
	light(under, "PointLight", C.Lamp, 16, 1.2)
	local glow = part(model, "LuzTienda", V3(1, 1, 1), signFrame * CF(0, -2.6, -2), S.Glow, Enum.Material.Metal)
	glow.Transparency = 1
	light(glow, "PointLight", S.Glow, 12, 0.9)
	-- Tendero: el mismo cuerpo de los boxeadores del juego, quieto detrás del mostrador.
	local ok, keeper = pcall(function() return require(ReplicatedStorage.BoxerRig).Create({}) end)
	if ok and keeper then
		keeper.Name = "Tendero"
		local humanoid = keeper:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.DisplayName = "Tendero"
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		for _, d in ipairs(keeper:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CastShadow = d.Name == "HumanoidRootPart", false, false end
		end
		local spot = V3(S.Keeper.X, FLOOR, S.Keeper.Y)
		keeper:PivotTo(CFrame.lookAt(spot, spot + V3(-1, 0, 0)))
		local box, size = keeper:GetBoundingBox()
		keeper:PivotTo(keeper:GetPivot() + V3(0, FLOOR - (box.Position.Y - size.Y / 2), 0))
		keeper.Parent = model
	else
		warn("[LobbyPlaza] tendero: " .. tostring(keeper))
	end
	-- Zona que abre la tienda al acercarte (Crates.client) y aviso E para volver a abrirla.
	local zone = part(model, "ZonaTienda", V3(1, 1, 1), CF(S.Trigger.X, FLOOR + 2.5, S.Trigger.Y), S.Glow, Enum.Material.Metal)
	zone.Transparency = 1
	zone:SetAttribute("RadioTienda", S.Radius)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "TiendaCajas", "Abrir tienda", "Tienda"
	prompt.KeyboardKeyCode, prompt.HoldDuration, prompt.MaxActivationDistance = Enum.KeyCode.E, 0.2, 8
	prompt.RequiresLineOfSight, prompt.Parent = false, zone
end

---------------------------------------------------------------- arranque
function Plaza.Apply()
	if not P.Enabled then return end
	local gym = Workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	local removed = clearOld(gym)
	root = Instance.new("Folder")
	root.Name = "PlazaLobby"
	root.Parent = gym
	local walls, decor = folder("Muros"), folder("Adornos")
	local N, S = P.North, P.South
	local V2 = Vector2.new

	-- Muros oeste, este y sur (el norte es el de la zona de box) y columnas de hierro en las esquinas.
	wall(walls, V2(-HALF, N), V2(-HALF, S), V2(1, 0))
	wall(walls, V2(HALF, N), V2(HALF, S), V2(-1, 0))
	wall(walls, V2(-HALF, S), V2(HALF, S), V2(0, -1))
	for _, x in ipairs({ -HALF, HALF }) do
		for _, z in ipairs({ N, S }) do
			part(walls, "Columna", V3(1.8, P.Height, 1.8), CF(x, FLOOR + P.Height / 2, z), C.Iron, Enum.Material.Metal, true)
		end
	end

	ringsArch(folder("EntradaRings"))
	shop(folder("Tienda"))

	-- Alfombra sencilla del spawn al arco de los rings, sin flechas.
	local K = P.Carpet
	local carpet = folder("Alfombra")
	local klen = K.To - K.From
	part(carpet, "OrillaAlfombra", V3(K.Width + 0.6, 0.06, klen), CF(0, FLOOR + 0.03, K.From + klen / 2), C.Brass, Enum.Material.Metal)
	part(carpet, "Alfombra", V3(K.Width, 0.08, klen - 0.6), CF(0, FLOOR + 0.05, K.From + klen / 2), K.Color, Enum.Material.Fabric)

	-- Puertas del gym (marco de hierro) y de la sala VIP (marco dorado): se mueven los portales que ya existen.
	local gymDoor = folder("PuertaGym")
	local gymFrame = facingFrame(P.Gym.Position, P.Gym.Facing)
	doorFrame(gymDoor, gymFrame, P.Gym.Width, 12.6, C.Iron, P.Gym.Glow, Enum.Material.Metal)
	relocate(Workspace:FindFirstChild("PortalGYM"), V3(35, 20.5, 78), gymFrame)
	local vipDoor = folder("PuertaVIP")
	local vipFrame = facingFrame(P.VIP.Position, P.VIP.Facing)
	doorFrame(vipDoor, vipFrame, P.VIP.Width, 12.6, C.Gold, P.VIP.Glow, Enum.Material.Metal)
	local M = require(ReplicatedStorage.Config.Monetizacion)
	relocate(Workspace:FindFirstChild("PortalVIP"), M.VIPRoom.Portal, vipFrame)
	M.VIPRoom.Return = (vipFrame * CF(0, 3.5, -5)).Position -- al salir de la sala VIP apareces frente a su puerta

	-- Pared sur: lockers, máquinas de bebidas, vitrina de trofeos, banca y carteles (todo pegado al muro).
	local south = function(x, depth) return CFrame.lookAt(V3(x, FLOOR, S - depth), V3(x, FLOOR, S - depth - 1)) end
	lockers(decor, south(-13, 0.85), 4)
	vending(decor, south(-6.5, 1.25), rgb(150, 40, 36))
	trophyCase(decor, south(0, 1.05))
	vending(decor, south(6.5, 1.25), rgb(40, 90, 150))
	bench(decor, south(12, 1.4))
	poster(decor, south(-9.8, 0.1) * CF(0, 12.8, 0), P.Posters[1])
	poster(decor, south(9.8, 0.1) * CF(0, 12.8, 0), P.Posters[2])
	-- Muro norte, a los lados del arco de los rings.
	for i, s in ipairs({ -1, 1 }) do
		local x = s * (HALF - 2.4)
		local north = CFrame.lookAt(V3(x, FLOOR, N + 1.35), V3(x, FLOOR, N + 2.35))
		poster(decor, north * CF(0, 15.6, 0), P.Posters[2 + i], 0.66)
		plant(decor, CF(V3(s * 14.6, FLOOR, N + 2.6)), 1.05) -- junto al arco, sin tapar los tableros
	end
	-- Lámparas colgantes altas, fuera de la línea entre el spawn y los letreros.
	for _, s in ipairs({ -1, 1 }) do
		pendant(decor, V3(s * 6.5, FLOOR + 17, 50), 7.5)
	end
	return removed
end

return Plaza
