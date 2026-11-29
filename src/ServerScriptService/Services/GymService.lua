-- Construye el gym desde el repo: edificio con recepción, zona de box, cardio y fuerza
-- (medidas en Config/Gym.lua) y las estaciones de Config/Training.lua. Todas miran al norte (-Z).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Training)
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local Gym = {}

function Gym.Build()
	local previous = workspace:FindFirstChild("GymFromRepo")
	if previous then previous:Destroy() end
	local root = Instance.new("Model")
	root.Name = "GymFromRepo"
	local palette = Theme.Gym
	local origin = Building.Origin
	local function part(parent, name, size, pos, color, material)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position = name, size, origin + pos
		p.Anchored = true
		p.Material = material or Enum.Material.SmoothPlastic
		p.Color = color
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = parent
		return p
	end
	-- Letrero: el texto se lee desde el sur (+Z); con side = "Front", desde el norte; "Both", por los dos lados.
	local function sign(parent, name, pos, text, color, width, height, side)
		local board = part(parent, name, Vector3.new(width or 10, height or 3, 0.4), pos, color)
		local first
		for _, face in ipairs(side == "Both" and { "Back", "Front" } or { side or "Back" }) do
			local surface = Instance.new("SurfaceGui")
			surface.Face = Enum.NormalId[face]
			surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			surface.PixelsPerStud = 40
			surface.Parent = board
			local label = Instance.new("TextLabel")
			label.Name = "Label"
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Text, label.Font, label.TextColor3 = text, Theme.TitleFont, Theme.Text
			label.TextScaled, label.TextWrapped = true, true
			label.Parent = surface
			first = first or label
		end
		return first
	end

	---------------------------------------------------------------- edificio
	local shell = Instance.new("Folder")
	shell.Name = "Edificio"
	shell.Parent = root
	local W, N, S, H = Building.HalfWidth, Building.North, Building.South, Building.WallHeight
	local depth = S - N
	part(shell, "Piso", Vector3.new(W * 2, 1, depth), Vector3.new(0, 0, (N + S) / 2), palette.FloorHall)
	-- Piso propio de cada zona (un poco más alto para que no parpadee con el piso base).
	local floors = {
		Box = { palette.FloorBox, Enum.Material.WoodPlanks },
		Cardio = { palette.FloorCardio, Enum.Material.SmoothPlastic },
		Fuerza = { palette.FloorFuerza, Enum.Material.Rubber },
	}
	for zone, look in pairs(floors) do
		local r = Building.Zones[zone]
		part(shell, "Piso" .. zone, Vector3.new(r.MaxX - r.MinX, 1, r.MaxZ - r.MinZ),
			Vector3.new((r.MinX + r.MaxX) / 2, 0.03, (r.MinZ + r.MaxZ) / 2), look[1], look[2])
	end
	-- Paredes exteriores con franja y puerta al sur.
	part(shell, "ParedFondo", Vector3.new(W * 2, H, 1), Vector3.new(0, H / 2, N), palette.Wall)
	for _, x in ipairs({ -W, W }) do
		part(shell, "ParedLateral", Vector3.new(1, H, depth), Vector3.new(x, H / 2, (N + S) / 2), palette.Wall)
		part(shell, "Franja", Vector3.new(1.1, 1, depth), Vector3.new(x, 5, (N + S) / 2), palette.Trim)
	end
	part(shell, "Franja", Vector3.new(W * 2, 1, 1.1), Vector3.new(0, 5, N), palette.Trim)
	local door = Building.DoorWidth / 2
	local side = W - door
	for _, sx in ipairs({ -1, 1 }) do
		part(shell, "ParedEntrada", Vector3.new(side, H, 1), Vector3.new(sx * (door + side / 2), H / 2, S), palette.Wall)
	end
	part(shell, "Dintel", Vector3.new(Building.DoorWidth, H - 12, 1), Vector3.new(0, 12 + (H - 12) / 2, S), palette.Wall)
	sign(shell, "Entrada", Vector3.new(0, 14, S + 0.6), "GYM", palette.Dark, 20, 4)
	sign(shell, "Titulo", Vector3.new(0, 16, S - 0.6), "BOX • ENTRENA Y CRECE", palette.Dark, 44, 4, "Front")

	-- Muros bajos entre zonas y pasillos, con aberturas.
	local function lowWall(x1, z1, x2, z2, gaps, height, name, color)
		height = height or 3
		-- Pared en línea recta (x1 == x2 o z1 == z2); gaps = { {desde, hasta}, ... } sobre el eje largo.
		local alongX = z1 == z2
		local a, b = alongX and math.min(x1, x2) or math.min(z1, z2), alongX and math.max(x1, x2) or math.max(z1, z2)
		local cuts = { a }
		for _, g in ipairs(gaps or {}) do table.insert(cuts, g[1]) table.insert(cuts, g[2]) end
		table.insert(cuts, b)
		for i = 1, #cuts - 1, 2 do
			local from, to = cuts[i], cuts[i + 1]
			if to - from > 0.5 then
				local mid, length = (from + to) / 2, to - from
				if alongX then
					part(shell, name or "MuroBajo", Vector3.new(length, height, 1), Vector3.new(mid, 0.5 + height / 2, z1), color or palette.LowWall)
				else
					part(shell, name or "MuroBajo", Vector3.new(1, height, length), Vector3.new(x1, 0.5 + height / 2, mid), color or palette.LowWall)
				end
			end
		end
	end
	local zones = Building.Zones
	local door1 = { { -4, 6 } } -- abertura lateral entre filas
	-- La zona de box es un cuarto: paredes altas y solo se entra por los arcos con letrero.
	local box, boxHeight, archHeight = zones.Box, Building.BoxWallHeight, Building.ArchHeight
	local southGaps, eastGaps = {}, {}
	for _, arch in ipairs(Building.BoxArches) do
		table.insert(arch.Wall == "Sur" and southGaps or eastGaps, { arch.At - arch.Width / 2, arch.At + arch.Width / 2 })
	end
	lowWall(box.MinX, box.MaxZ, box.MaxX, box.MaxZ, southGaps, boxHeight, "ParedBox", palette.Wall)
	lowWall(box.MaxX, box.MinZ, box.MaxX, box.MaxZ, eastGaps, boxHeight, "ParedBox", palette.Wall)
	for _, arch in ipairs(Building.BoxArches) do
		local south = arch.Wall == "Sur"
		local center = south and Vector3.new(arch.At, 0, box.MaxZ) or Vector3.new(box.MaxX, 0, arch.At)
		local along = south and Vector3.xAxis or Vector3.zAxis
		local across = south and Vector3.zAxis or Vector3.xAxis
		local half = arch.Width / 2
		for _, side in ipairs({ -1, 1 }) do
			part(shell, "PilarArco", Vector3.new(1.6, boxHeight, 1.6), center + along * side * half + Vector3.new(0, 0.5 + boxHeight / 2, 0), palette.Trim)
		end
		local lintelSize = south and Vector3.new(arch.Width, boxHeight - archHeight, 1.4) or Vector3.new(1.4, boxHeight - archHeight, arch.Width)
		part(shell, "DintelArco", lintelSize, center + Vector3.new(0, 0.5 + (archHeight + boxHeight) / 2, 0), palette.Dark)
		-- Letrero "ZONA DE BOX" por los dos lados del arco.
		for _, side in ipairs({ -1, 1 }) do
			local label = sign(shell, "LetreroArco", center + across * side * 0.95 + Vector3.new(0, 0.5 + (archHeight + boxHeight) / 2, 0),
				Building.Signs.Box, palette.Saco, arch.Width + 1, boxHeight - archHeight, side > 0 and "Back" or "Front")
			local board = label.Parent.Parent
			if not south then board.CFrame = CFrame.new(board.Position) * CFrame.Angles(0, math.rad(90), 0) end
		end
	end
	lowWall(zones.Cardio.MinX, zones.Cardio.MaxZ, zones.Cardio.MaxX, zones.Cardio.MaxZ, { { -8, 8 } })
	lowWall(zones.Cardio.MinX, zones.Cardio.MinZ, zones.Cardio.MinX, zones.Cardio.MaxZ, door1)
	lowWall(zones.Cardio.MaxX, zones.Cardio.MinZ, zones.Cardio.MaxX, zones.Cardio.MaxZ, door1)
	lowWall(zones.Fuerza.MinX, zones.Fuerza.MaxZ, zones.Fuerza.MaxX, zones.Fuerza.MaxZ, { { 77, 93 } })
	lowWall(zones.Fuerza.MinX, zones.Fuerza.MinZ, zones.Fuerza.MinX, zones.Fuerza.MaxZ, door1)
	-- Letreros grandes de cada zona: sobre la entrada de la zona y en la pared del fondo.
	local entrances = { Cardio = 0, Fuerza = 85 }
	for zone, x in pairs(entrances) do
		sign(shell, "Zona" .. zone, Vector3.new(x, 13, zones[zone].MaxZ), Building.Signs[zone], palette.Dark, 22, 4, "Both")
	end
	for _, zone in ipairs({ "Box", "Cardio", "Fuerza" }) do
		local r = zones[zone]
		sign(shell, "ZonaFondo" .. zone, Vector3.new((r.MinX + r.MaxX) / 2, 16, N + 0.8), Building.Signs[zone], palette.Dark, 30, 5)
	end

	---------------------------------------------------------------- detalles de gym (sin exagerar)
	local decor = Instance.new("Folder")
	decor.Name = "Detalles"
	decor.Parent = root
	local function bench(x, z, length)
		part(decor, "Banca", Vector3.new(length or 8, 0.5, 1.6), Vector3.new(x, 1.9, z), palette.Dark)
		for _, dx in ipairs({ -1, 1 }) do
			part(decor, "PataBanca", Vector3.new(0.4, 1.3, 1.2), Vector3.new(x + dx * ((length or 8) / 2 - 0.6), 1.05, z), palette.Metal, Enum.Material.Metal)
		end
	end
	local function fountain(x, z)
		part(decor, "Bebedero", Vector3.new(1.6, 3, 1.6), Vector3.new(x, 2, z), palette.Metal, Enum.Material.Metal)
		part(decor, "Agua", Vector3.new(1.2, 0.2, 1.2), Vector3.new(x, 3.6, z), palette.Water, Enum.Material.Glass)
		sign(decor, "LetreroAgua", Vector3.new(x, 5.4, z - 0.9), "AGUA", palette.Dark, 2.4, 0.8)
	end
	local function fan(x, z, yaw)
		part(decor, "BaseVentilador", Vector3.new(2, 0.3, 2), Vector3.new(x, 0.7, z), palette.Dark)
		part(decor, "PosteVentilador", Vector3.new(0.3, 5, 0.3), Vector3.new(x, 3.2, z), palette.Metal, Enum.Material.Metal)
		local head = part(decor, "Ventilador", Vector3.new(0.6, 2.6, 2.6), Vector3.new(x, 5.8, z), palette.Metal, Enum.Material.Metal)
		head.Shape = Enum.PartType.Cylinder
		head.CFrame = CFrame.new(head.Position) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	end
	local function plant(x, z)
		local pot = part(decor, "Maceta", Vector3.new(1.6, 1.8, 1.6), Vector3.new(x, 1.4, z), palette.Dark)
		pot.Shape = Enum.PartType.Cylinder
		pot.CFrame = CFrame.new(pot.Position) * CFrame.Angles(0, 0, math.rad(90))
		local leaves = part(decor, "Planta", Vector3.new(2.6, 2.6, 2.6), Vector3.new(x, 3.4, z), palette.Plant, Enum.Material.Grass)
		leaves.Shape = Enum.PartType.Ball
	end
	-- Recepción: mostrador, bancas, plantas y agua.
	part(decor, "Mostrador", Vector3.new(16, 3.4, 3), Vector3.new(-30, 2.2, 78), palette.Dark)
	part(decor, "MostradorTapa", Vector3.new(16.4, 0.3, 3.4), Vector3.new(-30, 4.05, 78), palette.Trim)
	sign(decor, "Recepcion", Vector3.new(-30, 9, 76), Building.Signs.Recepcion, palette.Dark, 16, 3)
	bench(30, 80, 10)
	bench(48, 80, 10)
	for _, x in ipairs({ -124, -16, 16, 124 }) do plant(x, 95) end
	fountain(60, 70)
	-- Zona de box: espejo para sombra, bancas, agua y ventiladores.
	part(decor, "Espejo", Vector3.new(0.3, 8, 40), Vector3.new(-129.3, 6, 0), palette.Mirror, Enum.Material.Glass)
	bench(-105, 38)
	bench(-85, 38)
	fountain(-125, 46)
	fan(-125, -24, 0)
	fan(-45, -24, 0)
	-- Cardio: tapetes para estirar, ventiladores hacia las caminadoras y agua.
	for i, x in ipairs({ -18, -6, 6, 18 }) do
		part(decor, "TapeteEstirar", Vector3.new(4, 0.15, 8), Vector3.new(x, 0.62, 30), i % 2 == 0 and palette.CuerdaSaltar or palette.Caminadora)
	end
	fan(-26, -78, 0)
	fan(26, -78, 0)
	fountain(25, 46)
	-- Fuerza: espejo grande, árbol de discos y agua.
	part(decor, "Espejo", Vector3.new(0.3, 8, 60), Vector3.new(129.3, 6, -40), palette.Mirror, Enum.Material.Glass)
	for i = 0, 2 do
		local plate = part(decor, "DiscoSuelto", Vector3.new(0.5, 3 - i * 0.6, 3 - i * 0.6), Vector3.new(125, 2.2 - i * 0.3, 20 + i * 4), palette.Banca)
		plate.Shape = Enum.PartType.Cylinder
	end
	bench(100, 38)
	fountain(125, 46)

	---------------------------------------------------------------- ring (Fase 4)
	local ring = Building.Ring
	local half = ring.Size / 2
	for _, dz in ipairs({ -half, half }) do
		part(decor, "MarcaRing", Vector3.new(ring.Size, 0.08, 0.3), Vector3.new(ring.X, 0.56, ring.Z + dz), palette.Trim)
	end
	for _, dx in ipairs({ -half, half }) do
		part(decor, "MarcaRing", Vector3.new(0.3, 0.08, ring.Size), Vector3.new(ring.X + dx, 0.56, ring.Z), palette.Trim)
		for _, dz in ipairs({ -half, half }) do
			part(decor, "EsquinaRing", Vector3.new(0.8, 1.6, 0.8), Vector3.new(ring.X + dx, 1.3, ring.Z + dz), palette.Saco)
		end
	end
	sign(decor, "RingFuturo", Vector3.new(ring.X, 4, ring.Z + half + 1), "ESPACIO PARA EL RING\nPróximamente", palette.Dark, 18)

	---------------------------------------------------------------- estaciones bloqueadas (todavía no existen)
	local locked = Instance.new("Folder")
	locked.Name = "Bloqueadas"
	locked.Parent = root
	for _, info in ipairs(Building.Locked) do
		for copy, x in ipairs(info.Cols) do
			local model = Instance.new("Model")
			model.Name = info.Name .. "_" .. copy
			model:SetAttribute("Zone", info.Zone)
			model:SetAttribute("RangoRequerido", info.Rank)
			model.Parent = locked
			local center = Vector3.new(x, 0, info.Row)
			local mat = part(model, "Tapete", Vector3.new(12, 0.2, 15), center + Vector3.new(0, 0.65, 0), palette.Locked)
			mat.Transparency = 0.35
			sign(model, "Candado", center + Vector3.new(0, 5, -3), "🔒 " .. info.Name .. "\n" .. info.Rank, palette.Locked, 9, 3)
		end
	end

	---------------------------------------------------------------- estaciones que funcionan
	local stations = {}
	for _, kind in ipairs(Config.StationOrder) do
		local layout = Config.Layout[kind]
		local display = Config.DisplayNames[kind] or kind
		for copy, col in ipairs(layout.Cols) do
			local center = Vector3.new(col, 0, layout.Row)
			local model = Instance.new("Model")
			model.Name = kind .. "_" .. copy
			model:SetAttribute("StationType", kind)
			model:SetAttribute("Zone", layout.Zone)
			model:SetAttribute("Occupied", false)
			model.Parent = root
			local color = palette[kind]
			part(model, "Tapete", Vector3.new(12, 0.2, 15), center + Vector3.new(0, 0.65, 0), color)
			local host = part(model, "Uso", Vector3.new(1, 1, 1), center + Vector3.new(0, 3, 5), color)
			host.Transparency, host.CanCollide = 1, false
			local label = sign(model, "Letrero", center + Vector3.new(0, 11, -4), display .. "\nLIBRE", palette.Dark)
			if kind == "Saco" then
				part(model, "Soporte", Vector3.new(1, 8, 1), center + Vector3.new(0, 4, -3), palette.Dark)
				part(model, "Brazo", Vector3.new(1, 1, 5), center + Vector3.new(0, 8, -1), palette.Dark)
				part(model, "Cadena", Vector3.new(0.3, 1, 0.3), center + Vector3.new(0, 7.2, 1), palette.Trim)
				part(model, "Saco", Vector3.new(3, 4.5, 3), center + Vector3.new(0, 4.5, 1), color)
			elseif kind == "Caminadora" then
				part(model, "Cinta", Vector3.new(5, 0.6, 8), center + Vector3.new(0, 1.1, 0), palette.Dark)
				for _, x in ipairs({-3, 3}) do
					part(model, "Barandal", Vector3.new(0.4, 3, 0.4), center + Vector3.new(x, 2, -3), color)
				end
				part(model, "Consola", Vector3.new(6, 1, 1), center + Vector3.new(0, 3.8, -3), palette.Trim)
				-- Rayas que el cliente desplaza para que se vea correr la cinta.
				for i = 0, 4 do part(model, "Raya", Vector3.new(4.7, 0.05, 0.25), center + Vector3.new(0, 1.43, -3.2 + i * 1.6), color) end
			elseif kind == "Banca" then
				part(model, "Banco", Vector3.new(3, 1, 6), center + Vector3.new(0, 2, 1), color)
				for _, x in ipairs({-4, 4}) do
					part(model, "Soporte", Vector3.new(0.5, 4, 0.5), center + Vector3.new(x, 2.5, -2), palette.Dark)
					part(model, "Disco", Vector3.new(1.2, 3, 3), center + Vector3.new(x, 5, -2), color)
				end
				part(model, "Barra", Vector3.new(10, 0.4, 0.4), center + Vector3.new(0, 5, -2), palette.Trim)
			elseif kind == "Mancuernas" then
				-- Rack con mancuernas de varios tamaños y un espejo; el jugador se para frente al rack.
				part(model, "Rack", Vector3.new(7, 1.2, 1.6), center + Vector3.new(0, 2.2, -4), palette.Dark)
				for i = -3, 3 do
					local size = 0.6 + (i + 3) * 0.08
					local bell = part(model, "Mancuerna", Vector3.new(1.2, size, size), center + Vector3.new(i, 3.1, -4), color)
					bell.Shape = Enum.PartType.Cylinder
				end
				part(model, "Espejo", Vector3.new(8, 6, 0.3), center + Vector3.new(0, 5, -6.5), palette.Mirror)
			elseif kind == "CuerdaSaltar" then
				-- Colchoneta para saltar y un gancho con cuerdas colgadas.
				part(model, "Colchoneta", Vector3.new(6, 0.3, 6), center + Vector3.new(0, 0.85, 0), palette.Dark)
				part(model, "Gancho", Vector3.new(0.6, 6, 0.6), center + Vector3.new(4.5, 3.6, -4), palette.Trim)
				for i = 0, 1 do
					part(model, "CuerdaColgada", Vector3.new(0.15, 3, 0.15), center + Vector3.new(4.2 + i * 0.6, 5, -3.6), color)
				end
			else
				part(model, "Poste", Vector3.new(0.7, 6, 0.7), center + Vector3.new(0, 3.6, 0), palette.Dark)
				local ball = part(model, "Pera", Vector3.new(2.3, 3, 2.3), center + Vector3.new(0, 6, 0), color)
				ball.Shape = Enum.PartType.Ball
				part(model, "Base", Vector3.new(4, 0.5, 4), center + Vector3.new(0, 1, 0), palette.Trim)
			end
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.ObjectText = "Entrenar", "Entrenar", display
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.HoldDuration, prompt.MaxActivationDistance = Config.PromptHoldSeconds, Config.PromptDistance
			prompt.RequiresLineOfSight = false
			prompt.Parent = host
			stations[model.Name] = { Model = model, Host = host, Prompt = prompt, Label = label, Kind = kind }
		end
	end
	root.Parent = workspace
	return stations, CFrame.new(origin + Building.SpawnOffset)
end

return Gym
