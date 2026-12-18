-- Detalle 3D propio de cada guante (2026-12-17): que ninguno sea solo otro color del mismo guante.
-- Piezas chicas pegadas al guante de malla (gemas, alas, cuernos, picos de hielo, costuras…), sin choque ni peso.
-- Las usa Rig.GloveLook en el personaje, la tienda, el inventario y las figuras. Solo aspecto: no cambia la hitbox.
-- Marco del guante (Config/BoxerCatalog.GloveMesh): +Z nudillos, −Z muñequera, +Y lado del pulgar; el dorso (con la
-- estrella) es −X en el derecho y +X en el izquierdo. Los diseños se escriben en un marco girado donde +Y es el
-- dorso (lo que se ve en la tienda y de frente) y o·X es hacia abajo.
local D = {}

local V, C3 = Vector3.new, Color3.fromRGB
local FIST, RADIUS = V(0, 0, 0.2), V(0.46, 0.37, 0.46) -- centro y radios del puño (elipsoide)
local M = Enum.Material

-- Punto de la superficie del puño en la dirección d, con la pieza mirando hacia afuera (+Y = normal, +Z hacia
-- los nudillos o hacia el dorso). lift la despega de la superficie; spin la gira sobre su normal.
local function surface(d, lift, spin)
	d = d.Unit
	local pos = FIST + V(d.X * RADIUS.X, d.Y * RADIUS.Y, d.Z * RADIUS.Z)
	local n = V(d.X / RADIUS.X, d.Y / RADIUS.Y, d.Z / RADIUS.Z).Unit
	pos += n * (lift or 0)
	local up = math.abs(n.Z) > 0.9 and Vector3.yAxis or Vector3.zAxis
	return CFrame.lookAt(pos, pos + n, up) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, spin or 0, 0)
end

-- Cada diseño recibe add(nombre, forma, tamaño, cframe, material, color, extra) y o (lado de afuera: ±1).
local Designs = {}

-- Cordones blancos cruzados sobre el dorso (Básicos: el guante de entrenamiento).
Designs.basicos = function(add)
	for i = 0, 3 do
		local z = -0.05 + i * 0.13
		for _, s in ipairs({ -1, 1 }) do
			add("Cordon", "Block", V(0.25, 0.035, 0.04), surface(V(0, 1, z), 0.005) * CFrame.Angles(0, s * 0.55, 0), M.Fabric, C3(236, 236, 230))
		end
	end
end
-- Negro mate: costura roja gruesa de la muñeca a los nudillos y franja roja en la muñequera.
Designs.negro = function(add)
	for i = 0, 7 do
		local t = -0.6 + i * 0.2
		add("Costura", "Block", V(0.05, 0.03, 0.09), surface(V(0, math.cos(t * 0.9), math.sin(t * 0.9) + 0.15), 0.004), M.Fabric, C3(196, 40, 44))
	end
	add("FranjaMuneca", "Cylinder", V(0.07, 0.66, 0.74), CFrame.new(0, 0, -0.33) * CFrame.Angles(0, math.pi / 2, 0), M.Fabric, C3(176, 34, 38))
end
-- Azul eléctrico: dos franjas blancas de carreras a lo largo del dorso.
Designs.azul = function(add)
	for _, x in ipairs({ -0.09, 0.09 }) do
		for i = 0, 5 do
			local t = -0.55 + i * 0.25
			add("Franja", "Block", V(0.06, 0.025, 0.13), surface(V(x, math.cos(t), math.sin(t) + 0.1), 0.003), M.SmoothPlastic, C3(240, 242, 248))
		end
	end
end
-- Blanco: cordones negros y ribete azul y rojo en la muñequera.
Designs.blanco = function(add)
	for i = 0, 3 do
		local z = -0.05 + i * 0.13
		for _, s in ipairs({ -1, 1 }) do
			add("Cordon", "Block", V(0.25, 0.035, 0.04), surface(V(0, 1, z), 0.005) * CFrame.Angles(0, s * 0.55, 0), M.Fabric, C3(30, 30, 36))
		end
	end
	add("Ribete", "Cylinder", V(0.04, 0.68, 0.76), CFrame.new(0, 0, -0.2) * CFrame.Angles(0, math.pi / 2, 0), M.Fabric, C3(40, 80, 200))
	add("Ribete", "Cylinder", V(0.04, 0.68, 0.76), CFrame.new(0, 0, -0.26) * CFrame.Angles(0, math.pi / 2, 0), M.Fabric, C3(200, 40, 50))
end
-- Verde: cuatro nudillos acolchados de un verde más oscuro.
Designs.verde = function(add)
	for i = 1, 4 do
		local x = (i - 2.5) * 0.17
		add("Nudillo", "Ball", V(0.2, 0.17, 0.24), surface(V(x * 1.2, 0.7, 0.75), -0.03), M.Leather, C3(24, 104, 52))
	end
end
-- Vórtice: tres aletas curvas que giran alrededor de la muñeca.
Designs.vortice = function(add)
	for i = 0, 13 do
		local a = i * 0.55
		local r = 0.04 + i * 0.022
		add("Espiral", "Block", V(0.05, 0.025, 0.09), surface(V(math.cos(a) * r * 2.2, 1, math.sin(a) * r * 2.2 + 0.1), 0.004) * CFrame.Angles(0, -a, 0), M.Neon, C3(130, 200, 255))
	end
end
-- Morado: estilo punk, picos de metal en hileras sobre el dorso y remaches en los nudillos.
Designs.morado = function(add)
	for row = 0, 2 do
		for i = -1, 1 do
			local d = V(i * 0.32 + (row % 2) * 0.16 - 0.08, 1, -0.15 + row * 0.27)
			add("Pico", "Ball", V(0.075, 0.17, 0.075), surface(d, 0.06), M.Metal, C3(214, 218, 228), { Reflectance = 0.2 })
		end
	end
	for i = 1, 5 do
		local x = (i - 3) * 0.14
		add("Remache", "Ball", V(0.09, 0.09, 0.09), surface(V(x, 0.5, 0.86), 0.02), M.Metal, C3(200, 204, 214))
	end
end
-- Naranja fuego: lenguas de fuego pintadas a los lados, de la muñeca hacia los nudillos.
Designs.naranja = function(add)
	for i = -2, 2 do
		local length = 0.42 - math.abs(i) * 0.08
		add("Llama", "Wedge", V(0.09, 0.02, length), surface(V(i * 0.12, 1, -0.25 + length * 0.6), 0.005) * CFrame.Angles(0, math.pi, 0), M.SmoothPlastic, i % 2 == 0 and C3(170, 26, 16) or C3(255, 200, 150))
	end
end
-- Rosa: moño de satín blanco en el dorso y anillo de perlas en la muñeca.
Designs.rosa = function(add)
	for i = 0, 11 do
		local a = i * math.pi * 2 / 12
		add("Perla", "Ball", V(0.11, 0.11, 0.11), CFrame.new(math.cos(a) * 0.43, math.sin(a) * 0.36, -0.19), M.SmoothPlastic, C3(250, 240, 244), { Reflectance = 0.25 })
	end
	local knot = surface(V(0, 1, 0.12), 0.03)
	for _, side in ipairs({ -1, 1 }) do
		add("Lazo", "Ball", V(0.26, 0.08, 0.17), knot * CFrame.Angles(0, side * 0.35, 0) * CFrame.new(side * 0.15, 0, 0), M.Fabric, C3(255, 246, 250))
		add("Cinta", "Wedge", V(0.06, 0.02, 0.2), knot * CFrame.Angles(0, side * 0.5 + math.pi, 0) * CFrame.new(side * 0.03, -0.01, -0.12), M.Fabric, C3(255, 236, 244))
	end
	add("Nudo", "Ball", V(0.1, 0.1, 0.1), knot * CFrame.new(0, 0.02, 0), M.Fabric, C3(255, 228, 240))
end
-- Turquesa: aleta de tiburón en el dorso.
Designs.turquesa = function(add)
	add("Aleta", "Wedge", V(0.07, 0.46, 0.56), surface(V(0, 1, 0.02), 0.19) * CFrame.Angles(0, math.pi, 0), M.SmoothPlastic, C3(214, 236, 236))
	for i = 0, 2 do -- branquias a los lados del puño
		add("Branquia", "Block", V(0.02, 0.025, 0.16), surface(V(0.75, 0.65, 0.05 + i * 0.12), 0.004), M.SmoothPlastic, C3(10, 70, 72))
	end
end
-- Grieta encendida: tramos finos de neón que siguen la superficie del puño por los puntos dados (direcciones).
local function crack(add, points, color, width)
	for i = 1, #points - 1 do
		local a, b = surface(points[i], 0.004), surface(points[i + 1], 0.004)
		local from, to = a.Position, b.Position
		local length = (to - from).Magnitude
		if length > 0.001 then
			local normal = (a.UpVector + b.UpVector).Unit
			add("Grieta", "Block", V(width, 0.012, length + width * 0.6), CFrame.lookAt((from + to) / 2, to, normal), M.Neon, color)
		end
	end
end
-- Plasma: grietas de energía que recorren el puño desde los nudillos (como la referencia guante-plasma-objetivo).
Designs.plasma = function(add)
	local color = C3(226, 160, 255)
	crack(add, { V(-0.1, 0.35, 1), V(-0.05, 0.7, 0.7), V(0.1, 0.95, 0.35), V(0.05, 1, 0), V(0.2, 0.9, -0.3) }, color, 0.03)
	crack(add, { V(-0.05, 0.7, 0.7), V(-0.35, 0.8, 0.45), V(-0.6, 0.7, 0.2) }, color, 0.022)
	crack(add, { V(0.1, 0.95, 0.35), V(0.4, 0.8, 0.45), V(0.75, 0.5, 0.5) }, color, 0.022)
	crack(add, { V(0.4, 0.3, 0.9), V(0.3, 0.55, 0.75), V(0.4, 0.8, 0.45) }, color, 0.018)
	crack(add, { V(-0.45, 0.2, 0.9), V(-0.3, 0.45, 0.85), V(-0.05, 0.7, 0.7) }, color, 0.018)
	crack(add, { V(0.05, 1, 0), V(-0.25, 0.95, -0.15), V(-0.45, 0.85, -0.35) }, color, 0.016)
	-- 2026-12-17: más grietas en los nudillos y el costado, como el puño agrietado de la referencia.
	crack(add, { V(0.4, 0.3, 0.9), V(0.15, 0.05, 1), V(-0.2, -0.2, 0.95), V(-0.45, 0.2, 0.9) }, color, 0.02)
	crack(add, { V(0.75, 0.5, 0.5), V(0.85, 0.1, 0.4), V(0.7, -0.35, 0.5) }, color, 0.018)
	crack(add, { V(-0.6, 0.7, 0.2), V(-0.85, 0.3, 0.2), V(-0.8, -0.2, 0.4) }, color, 0.018)
	-- Muñequera: dos ribetes de energía y una estrella de cuatro puntas encendida en el dorso.
	for _, z in ipairs({ -0.17, -0.47 }) do
		add("Ribete", "Cylinder", V(0.035, 0.76, 0.8), CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi / 2, 0), M.Neon, C3(140, 60, 220))
	end
	local star = CFrame.new(0, 0.385, -0.32)
	add("Estrella", "Block", V(0.035, 0.02, 0.2), star, M.Neon, C3(240, 214, 255))
	add("Estrella", "Block", V(0.2, 0.02, 0.035), star, M.Neon, C3(240, 214, 255))
	add("Estrella", "Block", V(0.09, 0.02, 0.09), star * CFrame.Angles(0, math.pi / 4, 0), M.Neon, C3(240, 214, 255))
end
-- Cromo: placas de armadura sobre el dorso con tornillos.
Designs.cromo = function(add)
	for i = 0, 2 do
		local t = -0.35 + i * 0.32
		add("Placa", "Block", V(0.5, 0.06, 0.17), surface(V(0, math.cos(t), math.sin(t) + 0.15), 0.015), M.DiamondPlate, C3(84, 88, 100), { Reflectance = 0.15 })
		for _, x in ipairs({ -0.2, 0.2 }) do
			add("Tornillo", "Cylinder", V(0.03, 0.06, 0.06), surface(V(x, math.cos(t), math.sin(t) + 0.15), 0.05) * CFrame.Angles(0, 0, math.pi / 2), M.Metal, C3(236, 238, 244), { Reflectance = 0.4 })
		end
	end
end
-- Neón cian: circuitos encendidos sobre guante oscuro.
Designs.neon_cian = function(add)
	local lines = { { -0.1, -0.4, 0.35 }, { 0.1, -0.2, 0.55 }, { 0, 0.2, 0.25 } } -- x, desde, hasta (ángulo)
	for _, l in ipairs(lines) do
		for t = l[2], l[3], 0.15 do
			add("Circuito", "Block", V(0.025, 0.02, 0.1), surface(V(l[1], math.cos(t), math.sin(t) + 0.15), 0.004), M.Neon, C3(60, 240, 255))
		end
		add("Nodo", "Cylinder", V(0.02, 0.06, 0.06), surface(V(l[1], math.cos(l[3]), math.sin(l[3]) + 0.15), 0.006) * CFrame.Angles(0, 0, math.pi / 2), M.Neon, C3(200, 255, 255))
	end
	add("Banda", "Cylinder", V(0.03, 0.68, 0.76), CFrame.new(0, 0, -0.21) * CFrame.Angles(0, math.pi / 2, 0), M.Neon, C3(60, 240, 255))
end
-- Neón rosa: rayas de tigre encendidas sobre guante oscuro.
Designs.neon_rosa = function(add)
	for i = 0, 4 do
		local t = -0.4 + i * 0.22
		add("Raya", "Wedge", V(0.34 - (i % 2) * 0.1, 0.02, 0.05), surface(V(0, math.cos(t), math.sin(t) + 0.15), 0.004) * CFrame.Angles(0, 0.25 * (i % 2 * 2 - 1), 0), M.Neon, C3(255, 70, 200))
	end
	add("Banda", "Cylinder", V(0.03, 0.68, 0.76), CFrame.new(0, 0, -0.21) * CFrame.Angles(0, math.pi / 2, 0), M.Neon, C3(255, 70, 200))
end
-- Lava: rocas de lava agrietada en los nudillos.
Designs.lava = function(add)
	for i, d in ipairs({ V(-0.25, 0.5, 0.8), V(0.05, 0.6, 0.8), V(0.3, 0.35, 0.85), V(0, 0.95, 0.2) }) do
		add("Roca", "Block", V(0.13, 0.1, 0.14) * (i == 4 and 1.2 or 1), surface(d, 0.0, i), M.CrackedLava, C3(60, 34, 28))
	end
end
-- Celestiales: alas de plumas a los lados de la muñeca.
Designs.celestiales = function(add, o)
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			local length = 0.58 - i * 0.09
			add("Pluma", "Ball", V(0.04, length, 0.15), CFrame.new(side * 0.36, 0.08 + i * 0.03, -0.3 - i * 0.03)
				* CFrame.Angles(math.rad(-28 - i * 16), 0, side * math.rad(-28)) * CFrame.new(0, length / 2, 0), M.SmoothPlastic, i % 2 == 0 and C3(252, 250, 244) or C3(232, 224, 200))
		end
	end
	add("Halo", "Cylinder", V(0.02, 0.3, 0.3), surface(V(0, 1, 0.3), 0.06) * CFrame.Angles(0, 0, math.pi / 2), M.Neon, C3(255, 236, 190))
end
-- Oro 24k: bandas grabadas y laurel en la muñeca.
Designs.oro = function(add)
	for _, t in ipairs({ -0.25, 0.35 }) do
		add("Banda", "Block", V(0.5, 0.035, 0.05), surface(V(0, math.cos(t), math.sin(t) + 0.15), 0.008), M.Metal, C3(255, 214, 120), { Reflectance = 0.3 })
	end
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			add("Laurel", "Ball", V(0.05, 0.11, 0.025), CFrame.new(side * 0.12 + side * i * 0.06, 0.4 - i * 0.04, -0.33)
				* CFrame.Angles(0, 0, side * math.rad(-50 - i * 10)), M.Metal, C3(255, 208, 110))
		end
	end
	add("Rubi", "Ball", V(0.09, 0.06, 0.09), surface(V(0, 1, 0.05), 0.02), M.Glass, C3(210, 20, 50), { Reflectance = 0.3 })
end
-- Diamante: gemas talladas de cristal transparente en los nudillos y una grande en el dorso.
Designs.diamante = function(add)
	local spots = { V(-0.45, 0.8, 0.5), V(0, 0.85, 0.55), V(0.45, 0.8, 0.5), V(-0.3, 0.6, 0.85), V(0.3, 0.6, 0.85), V(0, 0.45, 1),
		V(-0.5, 0.9, -0.1), V(0.5, 0.9, -0.1) }
	for i, d in ipairs(spots) do
		add("Faceta", "Block", V(0.17, 0.17, 0.17), surface(d, -0.02) * CFrame.Angles(math.rad(45), math.rad(i * 23), math.rad(45)), M.Glass, i % 3 == 0 and C3(255, 220, 240) or C3(220, 240, 255), { Transparency = 0.3, Reflectance = 0.55 })
	end
	local top = surface(V(0, 1, 0.15), 0.07)
	add("Gema", "Block", V(0.22, 0.22, 0.22), top * CFrame.Angles(math.rad(45), 0, math.rad(45)), M.Glass, C3(240, 248, 255), { Transparency = 0.2, Reflectance = 0.65 })
	add("Engaste", "Cylinder", V(0.04, 0.34, 0.34), surface(V(0, 1, 0.15), 0) * CFrame.Angles(0, 0, math.pi / 2), M.Metal, C3(230, 232, 240), { Reflectance = 0.4 })
	add("Destello", "Ball", V(0.06, 0.06, 0.06), top * CFrame.new(0.05, 0.12, 0.03), M.Neon, C3(255, 255, 255))
end
-- Corona del campeón: corona de oro en relieve con gemas.
Designs.corona = function(add)
	local base = surface(V(0, 1, 0.1), 0.03)
	add("Aro", "Cylinder", V(0.07, 0.3, 0.3), base * CFrame.Angles(0, 0, math.pi / 2), M.Metal, C3(232, 190, 90), { Reflectance = 0.25 })
	for i = 0, 4 do
		local a = i * math.pi * 2 / 5
		add("Punta", "Wedge", V(0.04, 0.11, 0.07), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.08, 0.13), M.Metal, C3(232, 190, 90))
		add("Gema", "Ball", V(0.04, 0.04, 0.04), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.15, 0.13), M.Glass, i % 2 == 0 and C3(210, 30, 50) or C3(40, 90, 230))
	end
end
-- Dragón: cuernos curvos en el dorso y garras en los nudillos.
Designs.dragon = function(add)
	for _, x in ipairs({ -0.14, 0.14 }) do
		local root = surface(V(x, 1, -0.15), 0)
		add("Cuerno", "Ball", V(0.1, 0.32, 0.1), root * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 0.14, 0), M.Slate, C3(230, 214, 180))
		add("Cuerno", "Ball", V(0.06, 0.24, 0.06), root * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 0.28, 0) * CFrame.Angles(math.rad(-35), 0, 0) * CFrame.new(0, 0.1, 0), M.Slate, C3(240, 228, 200))
	end
	for i = 1, 3 do
		local x = (i - 2) * 0.17
		add("Garra", "Ball", V(0.05, 0.17, 0.05), surface(V(x, 0.45, 0.9), 0.04) * CFrame.Angles(math.rad(35), 0, 0), M.Slate, C3(36, 20, 20))
	end
	for i = 0, 3 do -- cresta de escamas
		add("Escama", "Wedge", V(0.03, 0.08, 0.1), surface(V(0, 1, 0.1 + i * 0.22), 0.03) * CFrame.Angles(0, math.pi, 0), M.Slate, C3(120, 16, 16))
	end
end
-- Galaxia: capa de energía con estrellas que flotan dentro.
Designs.galaxia = function(add, o, emit)
	local shell = add("Cielo", "Ball", RADIUS * 2.08, CFrame.new(FIST), M.ForceField, C3(170, 140, 255))
	emit(shell, {
		Rate = 7, Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(0.05, 0.15), LockedToPart = true,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.07), NumberSequenceKeypoint.new(1, 0) }),
		Color = ColorSequence.new(C3(255, 255, 255), C3(200, 180, 255)), LightEmission = 1, Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapePartial = 1,
	})
	for i, d in ipairs({ V(-0.2, 0.9, 0.3), V(0.25, 0.7, 0.6), V(0, 0.5, 1), V(-0.3, 0.2, 0.9) }) do
		add("Estrella", "Ball", V(0.035, 0.035, 0.035) * (i % 2 + 1), surface(d, 0.005), M.Neon, C3(255, 255, 255))
	end
end
-- Puños de escarcha: picos de hielo, carámbanos colgando y vaho frío.
Designs.escarcha_2026 = function(add, o, emit) -- o·X = abajo
	for i, d in ipairs({ V(-0.25, 0.6, 0.7), V(0.05, 0.75, 0.6), V(0.3, 0.55, 0.7), V(-0.05, 1, 0.1), V(0.2, 0.9, -0.1), V(-0.3, 0.8, -0.2) }) do
		local length = i <= 3 and 0.26 or 0.2
		add("PicoHielo", "Ball", V(0.06, length, 0.06), surface(d, length * 0.35) * CFrame.Angles(math.rad(i * 7 - 20), 0, math.rad(12 - i * 5)), M.Ice, C3(200, 235, 255), { Transparency = 0.15 })
	end
	for i = 0, 3 do
		local x = (i - 1.5) * 0.15
		add("Carambano", "Ball", V(0.16 - (i % 2) * 0.05, 0.045, 0.045), CFrame.new(o * 0.42, x * 0.8, -0.05 - (i % 2) * 0.1), M.Ice, C3(210, 240, 255), { Transparency = 0.1 })
	end
	local core = add("Vaho", "Block", V(0.2, 0.4, 0.4), CFrame.new(o * 0.3, 0, 0.2), M.SmoothPlastic, C3(255, 255, 255), { Transparency = 1 })
	emit(core, {
		Rate = 4, Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(0.15, 0.3), EmissionDirection = o > 0 and Enum.NormalId.Right or Enum.NormalId.Left,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08), NumberSequenceKeypoint.new(1, 0.32) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.75), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(C3(230, 246, 255)), LightEmission = 0.2, Drag = 2, SpreadAngle = Vector2.new(25, 25),
	})
end

-- Arma (o quita) el detalle del guante p según el cosmético. Si p está anclado (vistas 3D) las piezas también;
-- si no, se sueldan.
function D.Apply(p, style)
	local id = style and style.Id or ""
	if p:GetAttribute("Detalle") == id and (id == "" or p:FindFirstChild("Detalle")) then return end
	local old = p:FindFirstChild("Detalle")
	if old then old:Destroy() end
	p:SetAttribute("Detalle", id)
	local design = Designs[id]
	if not design then return end
	local folder = Instance.new("Model")
	folder.Name = "Detalle"
	local outside = string.find(p.Name, "Left") and 1 or -1
	local scale = p.Size.Y / 0.9079
	local turn = CFrame.Angles(0, 0, -outside * math.pi / 2) -- marco del diseño → marco del guante
	local function add(name, shape, size, cframe, material, color, extra)
		local piece = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
		if piece:IsA("Part") then piece.Shape = Enum.PartType[shape] end
		piece.Name, piece.Size = name, size * scale
		piece.CFrame = p.CFrame * turn * CFrame.new(cframe.Position * scale) * cframe.Rotation
		piece.Material, piece.Color = material, color
		piece.CanCollide, piece.CanTouch, piece.CanQuery, piece.Massless, piece.CastShadow = false, false, false, true, false
		piece.TopSurface, piece.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		for key, value in pairs(extra or {}) do piece[key] = value end
		if p.Anchored then
			piece.Anchored = true
		else
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = p, piece, piece
		end
		piece.Parent = folder
		return piece
	end
	local function emit(part, props)
		local e = Instance.new("ParticleEmitter")
		e.Name = "Detalle"
		for key, value in pairs(props) do e[key] = value end
		e.Parent = part
	end
	design(add, outside, emit)
	folder.Parent = p
end

D.Designs = Designs
return D
