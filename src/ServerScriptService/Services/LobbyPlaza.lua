-- Lobby con el plano M2 (2026-12-19; Config/Plaza.lua, docs/GUIA_ESTILO_MAPA.md): plaza compacta con 5 entradas en
-- abanico frente al spawn. Corre al final del arranque (Main), cuando ya existen la tienda, el tablero de victorias
-- y los portales: quita lo viejo del lobby que queda tapado, arma muros, arcos, cuartos y caminos, y mueve el
-- tablero y las puertas del gym y la sala VIP a su arco. Solo escena: no cambia reglas, compras ni datos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local P = require(ReplicatedStorage.Config.Plaza)
local Sign = require(ReplicatedStorage.SignKit)

local Plaza = {}
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local C = P.Colors
local FLOOR = P.Floor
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
local function flat(v) return V3(v.X, 0, v.Y) end
local function ground(v, y) return V3(v.X, FLOOR + (y or 0), v.Y) end

---------------------------------------------------------------- 1. quitar lo viejo que queda tapado
local function inPlazaBox(p) return p.Z > 33.5 and p.Z < 86 and math.abs(p.X) < 80 and p.Y < 47 end
local function clearOld(gym)
	local keepDoor = { Puerta = true, Marco = true, MarcoPuerta = true, Jaladera = true, TapeteEntrada = true }
	local removed = 0
	local function drop(x) removed += 1 x:Destroy() end
	for _, name in ipairs({ "Descanso", "TiendaCajas" }) do
		local f = gym:FindFirstChild(name)
		if f then drop(f) end
	end
	local reception = gym:FindFirstChild("Recepcion")
	if reception then
		for _, child in ipairs(reception:GetChildren()) do
			if not keepDoor[child.Name] then drop(child) end
		end
	end
	-- Adornos del lobby anterior (portada de rings, banderines, lámparas de las alas, marcos de ventanas tapadas).
	for _, name in ipairs({ "Ambiente", "Techo", "Paredes" }) do
		local f = gym:FindFirstChild(name)
		if f then
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("BasePart") and d.Parent and inPlazaBox(d.Position) then
					local lamp = d.Name == "Foco" or d.Name == "Pantalla" or d.Name == "Cable"
					local inside = not lamp and math.abs(d.Position.X) < 29 and d.Position.Z > 38
					local ceiling = d.Name == "Techo" or d.Name == "Tragaluz" or d.Name == "BiselTragaluz" or d.Name == "CostillaTragaluz" or d.Name == "Travesano" and name == "Techo"
					if name == "Ambiente" or not inside and not ceiling then drop(d) end
				end
			end
		end
	end
	local edificio = gym:FindFirstChild("Edificio")
	if edificio then
		local sign = edificio:FindFirstChild("ZonaBox", true)
		if sign then drop(sign) end
		-- El muro bajo + vidrio de la zona de box entre x 10 y 31 cruza los cuartos de Tienda y Clasificación:
		-- las piezas largas se recortan y las cortas se quitan.
		local shell = edificio:GetDescendants()
		local walls = gym:FindFirstChild("Paredes")
		if walls then for _, d in ipairs(walls:GetDescendants()) do table.insert(shell, d) end end
		for _, d in ipairs(shell) do
			if d:IsA("BasePart") and d.Parent and d.Position.Z > 33.4 and d.Position.Z < 36.6 and d.Position.Y > FLOOR - 0.2 and d.Position.Y < 40
				and d.Size.Z < 3 and d.Size.Y > 0.5 then
				local x0, x1 = d.Position.X - d.Size.X / 2, d.Position.X + d.Size.X / 2
				if x1 > 10.2 and x0 < 31 and x0 >= 10 - 0.1 then
					if x1 > 32 then
						d.Size = V3(x1 - 31, d.Size.Y, d.Size.Z)
						d.Position = V3((x1 + 31) / 2, d.Position.Y, d.Position.Z)
					else drop(d) end
				elseif x0 < -10.2 and x1 > -31 and x1 <= -10 + 0.1 then
					if x0 < -32 then
						d.Size = V3(-31 - x0, d.Size.Y, d.Size.Z)
						d.Position = V3((x0 - 31) / 2, d.Position.Y, d.Position.Z)
					else drop(d) end
				end
			end
		end
	end
	local routes = Workspace:FindFirstChild("RutasLobby")
	if routes then drop(routes) end
	return removed
end

---------------------------------------------------------------- 2. muros con arcos
-- Marco de una cara: lookAt hacia la plaza; -Z local = plaza, +Z local = detrás (cuarto).
local function faceFrame(a, b)
	local mid = (a + b) / 2
	local t = (b - a).Unit
	local n = Vector2.new(-t.Y, t.X)
	if (P.Medallion - mid):Dot(n) < 0 then n = -n end
	local base = ground(mid)
	return CFrame.lookAt(base, base + flat(n)), (b - a).Magnitude, n, mid
end

local function wall(model, frame, len, door)
	local H, T = P.Height, 1.2
	local pieces = {}
	local function block(width, height, x, y)
		local w = part(model, "MuroPlaza", V3(width, height, T), frame * CF(x, y, 0), C.Brick, Enum.Material.Brick, true, "LadrilloViejo")
		w.CastShadow = true
		table.insert(pieces, { width = width, x = x, y0 = y - height / 2 })
	end
	if door then
		local side = (len - door.Width) / 2
		block(side, H, -(door.Width / 2 + side / 2), H / 2)
		block(side, H, door.Width / 2 + side / 2, H / 2)
		block(door.Width, H - door.Height, 0, door.Height + (H - door.Height) / 2)
	else
		block(len, H, 0, H / 2)
	end
	-- Zoclo de madera, moldura de latón y cornisa de hierro del lado de la plaza.
	for _, piece in ipairs(pieces) do
		if piece.y0 < 1 then
			part(model, "Zoclo", V3(piece.width, 3, 0.25), frame * CF(piece.x, 1.5, -T / 2 - 0.12), C.Wood, Enum.Material.Wood)
			part(model, "Moldura", V3(piece.width, 0.25, 0.32), frame * CF(piece.x, 3.1, -T / 2 - 0.16), C.Brass, Enum.Material.Metal)
		end
	end
	part(model, "Cornisa", V3(len, 1, 1), frame * CF(0, H - 0.5, -T / 2 - 0.5), C.Iron, Enum.Material.Metal)
end

local function arch(model, frame, door, len)
	local w, h, pw, D = door.Width, door.Height, 2.2, 2.6
	local z = -(0.6 + D / 2 - 0.6)
	local paint = door.Frame
	for _, s in ipairs({ -1, 1 }) do
		local x = s * (w / 2 + pw / 2)
		part(model, "PilarArco", V3(pw, h, D), frame * CF(x, h / 2, z), paint, Enum.Material.Metal, true)
		part(model, "BaseArco", V3(pw + 0.6, 1.3, D + 0.6), frame * CF(x, 0.65, z), C.Iron, Enum.Material.DiamondPlate, true)
		part(model, "Remache", V3(pw + 0.2, 0.3, D + 0.2), frame * CF(x, h * 0.62, z), C.Iron, Enum.Material.Metal)
		-- Panel hundido de hierro al frente del pilar: relieve en vez de una pieza lisa.
		part(model, "PanelPilar", V3(pw - 0.8, h * 0.5, 0.12), frame * CF(x, h * 0.32, z - D / 2 - 0.02), paint:Lerp(C.Iron, 0.55), Enum.Material.DiamondPlate)
		part(model, "PanelPilar", V3(pw - 0.8, h * 0.22, 0.12), frame * CF(x, h * 0.8, z - D / 2 - 0.02), paint:Lerp(C.Iron, 0.55), Enum.Material.DiamondPlate)
		local glow = part(model, "NeonArco", V3(0.22, h - 0.4, 0.22), frame * CF(s * (w / 2 + 0.25), h / 2, z - D / 2 - 0.05), door.Glow, Enum.Material.Neon)
		glow.Transparency = 0.35
	end
	part(model, "VigaArco", V3(w + pw * 2, pw, D), frame * CF(0, h + pw / 2, z), paint, Enum.Material.Metal, true)
	part(model, "PanelViga", V3(w + pw * 2 - 1, pw - 0.9, 0.12), frame * CF(0, h + pw / 2, z - D / 2 - 0.02), paint:Lerp(C.Iron, 0.55), Enum.Material.DiamondPlate)
	part(model, "NeonArco", V3(w, 0.22, 0.22), frame * CF(0, h - 0.15, z - D / 2 - 0.05), door.Glow, Enum.Material.Neon)
	-- Letrero grande con ícono, sobre una placa de hierro con orilla del color de la zona.
	local signW = math.min(w + pw * 2 + 2, len - 1)
	local sy = h + pw + 3
	part(model, "PlacaLetrero", V3(signW + 0.8, 5.4, 0.5), frame * CF(0, sy, z - 0.4), paint, Enum.Material.Metal)
	part(model, "FondoLetrero", V3(signW, 4.6, 0.3), frame * CF(0, sy, z - 0.7), C.Iron, Enum.Material.Metal)
	local board = part(model, "Letrero", V3(signW - 0.6, 4.2, 0.2), frame * CF(0, sy, z - 0.95), paint, Enum.Material.Metal)
	Sign.Board(board, { Title = door.Name, Icon = door.Icon, Color = door.Glow }, "Front", 40)
	local beam = part(model, "LuzArco", V3(1, 1, 1), frame * CF(0, h + pw + 0.2, z - 2), door.Glow, Enum.Material.Metal)
	beam.Transparency = 1
	light(beam, "PointLight", door.Glow, 15, 1.1)
	-- Macetas a los lados del arco.
	return signW
end

---------------------------------------------------------------- 3. cuartos detrás de los arcos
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

local function room(model, frame, door, depth)
	local w, h = door.Width + 3, door.Height + 1.5
	local back = 0.6 + depth
	local zc = 0.6 + depth / 2
	for _, s in ipairs({ -1, 1 }) do
		part(model, "MuroCuarto", V3(1, h, depth), frame * CF(s * (w / 2 + 0.5), h / 2, zc), C.Brick, Enum.Material.Brick, true, "LadrilloViejo")
	end
	part(model, "MuroCuarto", V3(w + 2, h, 1), frame * CF(0, h / 2, back + 0.5), C.Brick, Enum.Material.Brick, true, "LadrilloViejo")
	part(model, "TechoCuarto", V3(w + 2, 1, depth + 1), frame * CF(0, h + 0.5, zc), C.Iron, Enum.Material.Metal)
	for x = -w / 2 + 2, w / 2 - 1, 3 do
		part(model, "VigaCuarto", V3(0.4, 0.5, depth), frame * CF(x, h - 0.25, zc), C.Wood, Enum.Material.Wood)
	end
	local lamp = part(model, "LamparaCuarto", V3(2, 0.3, 2), frame * CF(0, h - 0.2, zc), C.Lamp, Enum.Material.Neon)
	light(lamp, "PointLight", C.Lamp:Lerp(door.Glow, 0.25), 18, 1.3)
	return w, h, back
end

-- Guantes de exhibición (dos esferas con puño), para estantes de la tienda y el gym.
local function glovePair(model, cframe, color)
	for _, s in ipairs({ -0.55, 0.55 }) do
		ball(model, "GuanteMuestra", V3(0.95, 1.05, 1.1), cframe * CF(s, 0.55, 0), color, Enum.Material.Leather)
		cylinder(model, "PunoMuestra", 0.38, 0.5, cframe * CF(s, 0.05, 0.1), rgb(214, 208, 196), Enum.Material.Fabric)
	end
end

local function bag(model, cframe, chain)
	chain = chain or 2.4
	part(model, "Cadena", V3(0.15, chain, 0.15), cframe * CF(0, chain / 2, 0), C.Iron, Enum.Material.Metal)
	cylinder(model, "Costal", 1.1, 4.2, cframe * CF(0, -2.1, 0), rgb(120, 40, 34), Enum.Material.Leather)
	cylinder(model, "CintaCostal", 1.14, 0.35, cframe * CF(0, -0.9, 0), C.Iron, Enum.Material.Fabric)
end

local function furnish(model, frame, door, w, h, back, gym)
	local kind = door.Kind
	if kind == "Gym" then
		part(model, "TapeteGym", V3(w, 0.08, back - 0.6), frame * CF(0, 0.04, (back + 0.6) / 2), C.Rubber, Enum.Material.Rubber, false, "HuleGym")
		part(model, "OrillaTapete", V3(w, 0.1, 0.25), frame * CF(0, 0.06, 1), door.Glow, Enum.Material.Neon)
		for _, x in ipairs({ -4.6, 4.6 }) do bag(model, frame * CF(x, 7.2, 3.2), h - 7.4) end -- a la altura del pecho, abajo del letrero
		local portal = Workspace:FindFirstChild("PortalGYM")
		return portal, V3(35, 20.5, 78), frame * CF(0, 0, back - 0.7)
	elseif kind == "VIP" then
		part(model, "AlfombraVIP", V3(5, 0.08, back + 2.5), frame * CF(0, 0.05, (back - 2.5) / 2), rgb(118, 26, 34), Enum.Material.Fabric)
		for _, x in ipairs({ -2.6, 2.6 }) do
			part(model, "OrillaAlfombra", V3(0.25, 0.1, back + 2.5), frame * CF(x, 0.06, (back - 2.5) / 2), C.Brass, Enum.Material.Metal)
		end
		-- Cordón de terciopelo a los lados de la alfombra.
		for _, x in ipairs({ -3.4, 3.4 }) do
			for _, z in ipairs({ -2.2, 2.4 }) do
				cylinder(model, "PosteCordon", 0.18, 3, frame * CF(x, 1.5, z), C.Brass, Enum.Material.Metal)
				ball(model, "RemateCordon", V3(0.5, 0.5, 0.5), frame * CF(x, 3.1, z), C.Brass, Enum.Material.Metal)
			end
			part(model, "Cordon", V3(0.22, 0.22, 4.4), frame * CF(x, 2.4, 0.1), rgb(120, 24, 34), Enum.Material.Fabric)
		end
		local portal = Workspace:FindFirstChild("PortalVIP")
		local M = require(ReplicatedStorage.Config.Monetizacion)
		return portal, M.VIPRoom.Portal, frame * CF(0, 0, back - 0.7)
	elseif kind == "Tienda" then
		part(model, "PisoTienda", V3(w, 0.06, back - 0.6), frame * CF(0, 0.03, (back + 0.6) / 2), rgb(118, 84, 62), Enum.Material.WoodPlanks, false, "DuelaMadera")
		-- Estantes con guantes en el fondo y mostrador con cofres al frente (el mostrador impide pasar a la zona de box).
		for i, y in ipairs({ 5.4, 7.8 }) do
			part(model, "Estante", V3(w - 1, 0.3, 1.6), frame * CF(0, y, back - 1), C.Wood, Enum.Material.Wood)
			local colors = { rgb(164, 52, 44), rgb(52, 84, 150), rgb(36, 34, 36), rgb(196, 150, 82) }
			for j, x in ipairs({ -3.6, -1.2, 1.2, 3.6 }) do glovePair(model, frame * CF(x, y + 0.15, back - 1), colors[(i + j) % 4 + 1]) end
		end
		local counter = part(model, "Mostrador", V3(w - 1, 3.4, 2), frame * CF(0, 1.7, 3.6), C.Wood, Enum.Material.Wood, true)
		part(model, "CubiertaMostrador", V3(w - 0.6, 0.3, 2.4), frame * CF(0, 3.55, 3.6), rgb(30, 28, 30), Enum.Material.Marble)
		part(model, "FrenteMostrador", V3(w - 1.2, 0.5, 0.1), frame * CF(0, 2.6, 2.55), door.Glow, Enum.Material.Neon)
		for _, x in ipairs({ -3.2, 0, 3.2 }) do
			local chest = part(model, "Cofre", V3(2.2, 1.6, 1.5), frame * CF(x, 4.5, 3.6), rgb(64, 44, 34), Enum.Material.Wood)
			part(model, "HerrajeCofre", V3(2.3, 0.25, 1.6), frame * CF(x, 4.6, 3.6), C.Brass, Enum.Material.Metal)
			chest.CastShadow = false
		end
		local host = part(model, "PuntoTienda", V3(2, 2, 2), frame * CF(0, 4, 2), C.Brass)
		host.Transparency = 1
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = "TiendaCajas", "Ver cajas", "Tienda"
		prompt.KeyboardKeyCode, prompt.HoldDuration, prompt.MaxActivationDistance = Enum.KeyCode.E, 0.2, 10
		prompt.RequiresLineOfSight, prompt.Style = false, Enum.ProximityPromptStyle.Custom
		prompt.Parent = host
		return counter
	elseif kind == "Clasificacion" then
		part(model, "AlfombraTablero", V3(w, 0.06, back - 0.6), frame * CF(0, 0.03, (back + 0.6) / 2), rgb(34, 46, 70), Enum.Material.Fabric)
		-- Podio 1-2-3 al frente (también impide pasar a la zona de box).
		for _, info in ipairs({ { 0, 2.4, "1" }, { -3.3, 1.6, "2" }, { 3.3, 1.1, "3" } }) do
			local step = part(model, "Podio", V3(3.2, info[2], 2.6), frame * CF(info[1], info[2] / 2, 3.4), rgb(58, 54, 60), Enum.Material.Marble, true)
			local face = Sign.Surface(step, Enum.NormalId.Front, 40)
			local label = Sign.Text(face, "Lugar", info[3], C.Brass, 3)
			label.Size = UDim2.fromScale(1, 0.9)
			cylinder(model, "CopaPodio", 0.35, 1.2, frame * CF(info[1], info[2] + 0.6, 3.4), C.Brass, Enum.Material.Metal)
			ball(model, "CopaPodio", V3(1.1, 0.9, 1.1), frame * CF(info[1], info[2] + 1.5, 3.4), C.Brass, Enum.Material.Metal)
		end
		local board = Workspace:FindFirstChild("TableroVictorias") or (gym and gym:FindFirstChild("TableroVictorias"))
		return board, nil, frame * CF(0, 0, back - 1.6)
	end
end

-- Mueve un modelo armado en otro lado (alineado a los ejes) al fondo de su cuarto. originalBase = punto del piso con el
-- que se armó. Su lado sur (+Z, el que se veía desde el spawn) queda mirando a la plaza.
local function relocate(model, originalBase, target)
	if not model or not model:IsA("Model") then return end
	if not originalBase then
		local box = model:GetBoundingBox()
		originalBase = V3(box.Position.X, FLOOR, box.Position.Z)
	end
	local turn = (target - target.Position) * CFrame.Angles(0, math.pi, 0)
	model:PivotTo(CF(target.Position) * turn * CF(originalBase):Inverse() * model:GetPivot())
end

---------------------------------------------------------------- 4. plaza: medallón, caminos y adornos
local function stripe(model, a, b, width, color)
	local A, B = ground(a, 0.05), ground(b, 0.05)
	local len = (B - A).Magnitude
	local axis = CFrame.lookAt(A, B)
	part(model, "OrillaCamino", V3(width + 0.8, 0.06, len), axis * CF(0, 0, -len / 2), C.Path, Enum.Material.Rubber)
	part(model, "Camino", V3(width, 0.08, len), axis * CF(0, 0.01, -len / 2), color, Enum.Material.Rubber)
	for d = 3, len - 2, 5 do
		for _, s in ipairs({ -1, 1 }) do
			part(model, "Flecha", V3(0.4, 0.1, width * 0.5), axis * CF(s * width * 0.17, 0.03, -d) * CFrame.Angles(0, s * 0.8, 0), C.Cream, Enum.Material.SmoothPlastic)
		end
	end
end

local function medallion(model)
	local c = ground(P.Medallion)
	cylinder(model, "AroMedallon", 7.5, 0.12, CF(c + V3(0, 0.06, 0)), rgb(36, 32, 32), Enum.Material.Slate)
	cylinder(model, "BordeMedallon", 5.8, 0.18, CF(c + V3(0, 0.09, 0)), C.Brass, Enum.Material.Metal)
	cylinder(model, "Medallon", 5.1, 0.22, CF(c + V3(0, 0.11, 0)), rgb(176, 132, 64), Enum.Material.Metal)
	for i = 0, 11 do
		local a = i * math.pi / 6
		part(model, "Laurel", V3(0.5, 0.1, 1.2), CF(c + V3(math.cos(a) * 4.2, 0.24, math.sin(a) * 4.2)) * CFrame.Angles(0, -a, 0), C.Brass, Enum.Material.Metal)
	end
	-- Dos guantes en relieve.
	for _, s in ipairs({ -1, 1 }) do
		ball(model, "GuanteMedallon", V3(2.8, 1.1, 3.3), CF(c + V3(s * 1.35, 0.4, -0.5)) * CFrame.Angles(0, s * 0.35, 0), rgb(222, 178, 96), Enum.Material.Metal)
		part(model, "PunoMedallon", V3(1.7, 0.6, 1.2), CF(c + V3(s * 1.75, 0.35, 1.5)) * CFrame.Angles(0, s * 0.35, 0), rgb(150, 112, 60), Enum.Material.Metal)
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

local function bleacher(model, cframe, width)
	for i = 0, 2 do
		part(model, "Grada", V3(width, 0.8 + i * 0.8, 1.4), cframe * CF(0, (0.8 + i * 0.8) / 2, i * 1.4), C.Wood, Enum.Material.WoodPlanks, true)
		part(model, "OrillaGrada", V3(width, 0.12, 0.15), cframe * CF(0, 0.8 + i * 0.8, i * 1.4 - 0.7), C.Brass, Enum.Material.Metal)
	end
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

local function rack(model, cframe)
	part(model, "Rack", V3(5, 0.3, 1.4), cframe * CF(0, 1.6, 0), C.Iron, Enum.Material.Metal, true)
	for _, x in ipairs({ -2.2, 2.2 }) do part(model, "PataRack", V3(0.3, 1.6, 1.2), cframe * CF(x, 0.8, 0), C.Iron, Enum.Material.Metal) end
	for i = 0, 4 do
		local x = -2 + i
		for _, z in ipairs({ -0.35, 0.35 }) do
			cylinder(model, "Pesa", 0.28 + i * 0.03, 0.4, cframe * CF(x, 2.05, z) * CFrame.Angles(math.rad(90), 0, 0), rgb(30, 30, 32), Enum.Material.Rubber)
		end
	end
end

local function poster(model, cframe, info)
	local board = part(model, "Cartel", V3(6, 8.5, 0.15), cframe, info.Color, Enum.Material.Fabric)
	part(model, "MarcoCartel", V3(6.4, 8.9, 0.1), cframe * CF(0, 0, 0.1), C.Iron, Enum.Material.Metal)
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

local function pendant(model, at)
	part(model, "CableLampara", V3(0.12, 9, 0.12), CF(at + V3(0, 4.5, 0)), C.Iron, Enum.Material.Metal)
	cylinder(model, "CampanaLampara", 1.4, 1, CF(at + V3(0, 0.5, 0)), C.Iron, Enum.Material.Metal)
	local bulb = ball(model, "FocoLampara", V3(0.9, 0.9, 0.9), CF(at), rgb(255, 210, 150), Enum.Material.Neon)
	local spot = light(bulb, "SpotLight", C.Lamp, 30, 1.4)
	spot.Face, spot.Angle = Enum.NormalId.Bottom, 120
end

---------------------------------------------------------------- arranque
function Plaza.Apply()
	if not P.Enabled then return end
	local gym = Workspace:FindFirstChild("GymFromRepo")
	if not gym then return end
	local removed = clearOld(gym)
	root = Instance.new("Folder")
	root.Name = "PlazaLobby"
	local walls, decor, paths = folder("Muros"), folder("Adornos"), folder("Caminos")
	root.Parent = gym

	local doors = {}
	for _, door in ipairs(P.Doors) do doors[door.Face] = door end
	local V = P.Vertices
	local fronts = {}
	for i = 1, #V - 1 do
		local frame, len, n, mid = faceFrame(V[i], V[i + 1])
		local door = doors[i]
		local entry = folder(door and ("Entrada" .. door.Kind) or ("Muro" .. i))
		wall(entry, frame, len, door)
		if door then
			arch(entry, frame, door, len)
			if door.Kind ~= "Rings" then
				local w, h, back = room(entry, frame, door, (door.Kind == "Tienda" or door.Kind == "Clasificacion") and 6 or P.AlcoveDepth)
				local moved, base, target = furnish(entry, frame, door, w, h, back, gym)
				if moved and target then relocate(moved, base, target) end
				if door.Kind == "VIP" then
					local M = require(ReplicatedStorage.Config.Monetizacion)
					M.VIPRoom.Return = ground(mid + n * 7, 3.5)
				end
			end
			fronts[door.Kind] = mid + n * 2.8
		end
		-- Columna de hierro en cada esquina y una maceta al pie (una por esquina: no se enciman entre arcos).
		part(walls, "Columna", V3(1.8, P.Height, 1.8), CF(ground(V[i + 1], P.Height / 2)), C.Iron, Enum.Material.Metal, true)
		if i < #V - 1 then
			local corner = V[i + 1] + (P.Medallion - V[i + 1]).Unit * 2.6
			plant(walls, CF(ground(corner)), 0.95)
		end
	end

	-- Medallón, caminos rectos del medallón a cada puerta y camino del spawn.
	medallion(paths)
	local colors = {}
	for _, door in ipairs(P.Doors) do colors[door.Kind] = door.Frame end
	for kind, front in pairs(fronts) do
		local dir = (front - P.Medallion).Unit
		stripe(paths, P.Medallion + dir * 8, front, kind == "Rings" and 6 or 4.4, colors[kind])
	end
	stripe(paths, P.Spawn, P.Medallion + Vector2.new(0, 8), 4, rgb(70, 64, 62))

	-- Adornos pegados a los muros (no estorban los caminos).
	local half = P.HalfWidth
	for _, s in ipairs({ -1, 1 }) do
		local side = s * (half - 0.6)
		lockers(decor, CF(ground(Vector2.new(s * (half - 1.5), 67))) * CFrame.Angles(0, s * math.rad(90), 0), 5)
		vending(decor, CF(ground(Vector2.new(side + -s * 0.9, 76.5))) * CFrame.Angles(0, s * math.rad(90), 0), s < 0 and rgb(150, 40, 36) or rgb(40, 90, 150))
		bleacher(decor, CF(ground(Vector2.new(s * 18, 79.2))), 9)
		poster(decor, CF(ground(Vector2.new(s * 18, 83.35), 7.6)), P.Posters[s < 0 and 1 or 2])
		poster(decor, CF(ground(Vector2.new(side + s * 0.4 - s * 0.5, 72.5), 13)) * CFrame.Angles(0, s * math.rad(90), 0), P.Posters[s < 0 and 3 or 4])
		bench(decor, CFrame.lookAt(ground(Vector2.new(s * 13, 67)), ground(P.Medallion)))
		plant(decor, CF(ground(Vector2.new(s * (half - 2.5), 82))), 1.1)
		plant(decor, CF(ground(Vector2.new(s * 9, 82))), 1)
		-- Lámparas atrás y a los lados: fuera de la línea entre el spawn y los letreros.
		pendant(decor, ground(Vector2.new(s * 11, 75), 15.5))
		pendant(decor, ground(Vector2.new(s * 23, 68), 15.5))
	end
	trophyCase(decor, CF(ground(Vector2.new(-(half - 9), 66))) * CFrame.Angles(0, math.rad(90), 0))
	rack(decor, CF(ground(Vector2.new(half - 9, 66))) * CFrame.Angles(0, math.rad(90), 0))
	return removed
end

return Plaza
