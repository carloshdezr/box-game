-- Club de boxeo generado desde el repo; dimensiones y estaciones en Config.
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
		local board = part(parent, name, Vector3.new(width or 10, height or 3, 0.4), pos, palette.Navy)
		local first
		for _, face in ipairs(side == "Both" and { "Back", "Front" } or { side or "Back" }) do
			local surface = Instance.new("SurfaceGui")
			surface.Face = Enum.NormalId[face]
			surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			surface.PixelsPerStud = 40
			surface.Parent = board
			-- Letrero con barra dorada arriba y letra de caricatura (revisión visual).
			local bar = Instance.new("Frame")
			bar.BorderSizePixel, bar.BackgroundColor3 = 0, palette.Gold
			bar.Size = UDim2.new(1, 0, 0.1, 0)
			bar.Parent = surface
			local label = Instance.new("TextLabel")
			label.Name = "Label"
			label.Size, label.Position = UDim2.fromScale(0.94, 0.8), UDim2.fromScale(0.03, 0.15)
			label.BackgroundTransparency = 1
			label.Text, label.Font, label.TextColor3 = text, Enum.Font.FredokaOne, Theme.Text
			label.TextScaled, label.TextWrapped = true, true
			label.Parent = surface
			local outline = Instance.new("UIStroke")
			outline.Color, outline.Thickness, outline.Parent = Color3.fromRGB(8, 10, 20), 2, label
			first = first or label
		end
		return first
	end
	-- Letrero de estación (pulido final): uno solo por aparato, chico y bajo, sobre dos patas al fondo del
	-- tapete y con la franja del color de la estación. Los servicios siguen escribiendo «Nombre\nDetalle» en
	-- la etiqueta que devuelve (oculta); aquí se reparte en título y detalle.
	-- side: corrimiento en X para no quedar detrás del poste central del aparato (0 = al centro).
	local function stationSign(parent, center, text, color, height, side)
		local width = side == 0 and 6.4 or 5.4
		local board = part(parent, "Letrero", Vector3.new(width, 1.8, 0.3), center + Vector3.new(side, height, -7.6), palette.Navy)
		board.CanCollide, board.CanQuery, board.CastShadow = false, false, false
		for _, x in ipairs({ side - width / 2 + 0.5, side + width / 2 - 0.5 }) do
			local legHeight = height - 0.9 - 0.5
			local leg = part(parent, "PataLetrero", Vector3.new(0.25, legHeight, 0.25), center + Vector3.new(x, 0.5 + legHeight / 2, -7.6), palette.Steel, Enum.Material.Metal)
			leg.CanQuery = false
		end
		local surface = Instance.new("SurfaceGui")
		surface.Face, surface.SizingMode, surface.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50
		surface.LightInfluence, surface.Brightness = 0.4, 1.2
		surface.Parent = board
		local stripe = Instance.new("Frame")
		stripe.BorderSizePixel, stripe.BackgroundColor3, stripe.Size = 0, color or palette.Gold, UDim2.new(1, 0, 0.12, 0)
		stripe.Parent = surface
		local function line(name, size, position, textColor)
			local l = Instance.new("TextLabel")
			l.Name, l.Size, l.Position, l.BackgroundTransparency = name, size, position, 1
			l.Font, l.TextScaled, l.TextColor3 = Enum.Font.FredokaOne, true, textColor
			l.Parent = surface
			local outline = Instance.new("UIStroke")
			outline.Color, outline.Thickness, outline.Parent = Color3.fromRGB(8, 10, 20), 2, l
			return l
		end
		local title = line("Titulo", UDim2.fromScale(0.92, 0.46), UDim2.fromScale(0.04, 0.16), Theme.Text)
		local detail = line("Detalle", UDim2.fromScale(0.86, 0.3), UDim2.fromScale(0.07, 0.64), palette.Gold)
		local source = Instance.new("TextLabel")
		source.Name, source.Visible, source.Parent = "Label", false, surface
		local function split()
			local first, second = string.match(source.Text, "^([^\n]*)\n?(.*)$")
			title.Text, detail.Text = string.upper(first or ""), second or ""
		end
		source:GetPropertyChangedSignal("Text"):Connect(split)
		source.Text = text
		split()
		return source
	end


 local shell=Instance.new("Folder")
 shell.Name,shell.Parent="Edificio",root
 local W,N,S,H=Building.HalfWidth,Building.North,Building.South,Building.WallHeight
 part(shell,"Piso",Vector3.new(W*2,1,S-N),Vector3.new(0,0,(N+S)/2),palette.Concrete,Enum.Material.Concrete)
 local box=Building.Zones.Box
 part(shell,"PisoBox",Vector3.new(box.MaxX-box.MinX,1,box.MaxZ-box.MinZ),Vector3.new(0,.03,(box.MinZ+box.MaxZ)/2),palette.FloorBox,Enum.Material.WoodPlanks)
 -- Pared del fondo con la puerta a la arena (Config/Gym.lua → Arena) y las paredes de la arena.
 local arena=Building.Arena
 local left,right=arena.DoorX-arena.DoorWidth/2,arena.DoorX+arena.DoorWidth/2
 part(shell,"ParedFondo",Vector3.new(left+W,H,1),Vector3.new((left-W)/2,H/2,N),palette.Brick,Enum.Material.Brick)
 part(shell,"ParedFondo",Vector3.new(W-right,H,1),Vector3.new((right+W)/2,H/2,N),palette.Brick,Enum.Material.Brick)
 part(shell,"DintelArena",Vector3.new(arena.DoorWidth,H-arena.DoorHeight,1),Vector3.new(arena.DoorX,arena.DoorHeight+(H-arena.DoorHeight)/2,N),palette.Brick,Enum.Material.Brick)
 local AN=arena.North
 part(shell,"ParedArena",Vector3.new(W*2,H,1),Vector3.new(0,H/2,AN),palette.Brick,Enum.Material.Brick)
 for _,x in ipairs({-W,W}) do
  part(shell,"ParedArena",Vector3.new(1,H,N-AN),Vector3.new(x,H/2,(N+AN)/2),palette.Brick,Enum.Material.Brick)
 end
 for _,x in ipairs({-W,W}) do
  part(shell,"ParedLateral",Vector3.new(1,H,S-N),Vector3.new(x,H/2,(N+S)/2),palette.Brick,Enum.Material.Brick)
 end
 local door=Building.DoorWidth/2
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedEntrada",Vector3.new(W-door,H,1),Vector3.new(side*(door+(W-door)/2),H/2,S),palette.Brick,Enum.Material.Brick)
 end
 part(shell,"Dintel",Vector3.new(Building.DoorWidth,H-12,1),Vector3.new(0,12+(H-12)/2,S),palette.Brick,Enum.Material.Brick)
 sign(shell,"Entrada",Vector3.new(0,15,S+.6),"CLUB DE BOXEO",palette.Dark,28,4,"Both")
 local arch=Building.BoxArches[1]
 local half=arch.Width/2
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedBox",Vector3.new(W-half,Building.BoxWallHeight,1),Vector3.new(side*(half+(W-half)/2),.5+Building.BoxWallHeight/2,box.MaxZ),palette.Brick,Enum.Material.Brick)
 end
 part(shell,"DintelBox",Vector3.new(arch.Width,Building.BoxWallHeight-Building.ArchHeight,1),Vector3.new(0,.5+(Building.BoxWallHeight+Building.ArchHeight)/2,box.MaxZ),palette.AccentRed)
 sign(shell,"ZonaBox",Vector3.new(0,10.8,box.MaxZ+.6),Building.Signs.Box,palette.Dark,14,2,"Both")
 sign(shell,"ZonaFondo",Vector3.new(0,17,N+.6),"BOXEO · ENTRENA Y PELEA",palette.Dark,38,4)
 local decor=Instance.new("Folder")
 decor.Name,decor.Parent="Descanso",root
 for _,x in ipairs({-23,23}) do
  part(decor,"BancoDescanso",Vector3.new(10,.5,2),Vector3.new(x,1.9,48),palette.Wood,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-4,4}) do part(decor,"PataBanco",Vector3.new(.4,1.3,1.5),Vector3.new(x+dx,1.05,48),palette.Metal) end
 end
 sign(decor,"Descanso",Vector3.new(-24,9,53.9),"ZONA DE DESCANSO",palette.Dark,16,2.4,"Front")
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
			-- Tapete teñido con el color del stat que entrena, orilla gruesa de ese color y, al frente, el
			-- emblema del stat pintado en el piso (pulido final: antes eran tapetes negros lisos).
			local stat = palette.StationStat[kind]
			local statColor = stat and Theme.UI.StatColors[stat] or color
			local mat = part(model, "Tapete", Vector3.new(12, 0.2, 15), center + Vector3.new(0, 0.65, 0), palette.Rubber:Lerp(statColor, 0.3), Enum.Material.Rubber)
			for _, edge in ipairs({ { Vector3.new(12, 0.22, 0.6), Vector3.new(0, 0.66, 7.2) }, { Vector3.new(12, 0.22, 0.6), Vector3.new(0, 0.66, -7.2) },
				{ Vector3.new(0.6, 0.22, 15), Vector3.new(5.7, 0.66, 0) }, { Vector3.new(0.6, 0.22, 15), Vector3.new(-5.7, 0.66, 0) } }) do
				local trim = part(model, "OrillaTapete", edge[1], center + edge[2], statColor)
				trim.CanCollide, trim.CanQuery = false, false
			end
			if stat then
				-- Pieza invisible girada para que el dibujo se lea de frente desde el sur.
				local canvas = part(model, "EmblemaPiso", Vector3.new(15, 0.02, 12), center + Vector3.new(0, 0.77, 0), statColor)
				canvas.CFrame = CFrame.new(canvas.Position) * CFrame.Angles(0, -math.pi / 2, 0)
				canvas.Transparency, canvas.CanCollide, canvas.CanQuery, canvas.CanTouch = 1, false, false, false
				local floorArt = Instance.new("SurfaceGui")
				floorArt.Face = Enum.NormalId.Top
				floorArt.SizingMode, floorArt.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 24
				floorArt.Parent = canvas
				local inner = Instance.new("Frame")
				inner.BackgroundTransparency, inner.Size, inner.Position = 1, UDim2.new(1, -36, 1, -36), UDim2.fromOffset(18, 18)
				inner.Parent = floorArt
				local innerLine = Instance.new("UIStroke")
				innerLine.Color, innerLine.Thickness, innerLine.Transparency, innerLine.Parent = statColor, 3, 0.45, inner
				local badge = Instance.new("Frame")
				badge.Size, badge.Position = UDim2.fromOffset(62, 62), UDim2.new(0, 30, 1, -92)
				badge.BackgroundColor3, badge.Parent = statColor, floorArt
				local round = Instance.new("UICorner")
				round.CornerRadius, round.Parent = UDim.new(1, 0), badge
				local letter = Instance.new("TextLabel")
				letter.BackgroundTransparency, letter.Size, letter.Text = 1, UDim2.fromScale(1, 1), Theme.UI.StatLetters[stat]
				letter.Font, letter.TextScaled, letter.TextColor3, letter.Parent = Enum.Font.FredokaOne, true, Color3.new(1, 1, 1), badge
				local word = Instance.new("TextLabel")
				word.BackgroundTransparency, word.Size, word.Position = 1, UDim2.fromOffset(170, 40), UDim2.new(0, 102, 1, -81)
				word.Text, word.Font, word.TextScaled = string.upper(stat), Enum.Font.FredokaOne, true
				word.TextXAlignment, word.TextColor3, word.TextTransparency = Enum.TextXAlignment.Left, statColor, 0.1
				-- En la cuerda de esquive las marcas del piso cruzarían la palabra: ahí va solo el emblema.
				word.Parent = kind ~= "CuerdaEsquive" and floorArt or nil
			end
			local host = part(model, "Uso", Vector3.new(1, 1, 1), center + Vector3.new(0, 3, 5), color)
			host.Transparency, host.CanCollide = 1, false
			local label = stationSign(model, center, display .. "\nLIBRE", statColor, 7.4,
				(kind == "SacoDoble" and 0) or (kind == "CuerdaSaltar" and -3.2) or 3.2)
			if kind == "Saco" then
				part(model, "Soporte", Vector3.new(1, 8, 1), center + Vector3.new(0, 4, -3), palette.Steel, Enum.Material.Metal)
				part(model, "BaseSoporte", Vector3.new(3, 0.4, 3), center + Vector3.new(0, 0.95, -3), palette.Steel, Enum.Material.Metal)
				part(model, "Brazo", Vector3.new(1, 1, 5), center + Vector3.new(0, 8, -1), palette.Steel, Enum.Material.Metal)
				part(model, "Cadena", Vector3.new(0.3, 1, 0.3), center + Vector3.new(0, 7.2, 1), palette.Metal, Enum.Material.Metal)
				-- Costal de cuero: cilindro redondeado (la colisión sigue siendo la caja de la pieza).
				local bag = part(model, "Saco", Vector3.new(3, 4.5, 3), center + Vector3.new(0, 4.5, 1), palette.AccentRed, Enum.Material.Leather)
				local bagMesh = Instance.new("SpecialMesh")
				bagMesh.MeshType, bagMesh.Scale, bagMesh.Parent = Enum.MeshType.Head, Vector3.new(1.25, 1, 1.25), bag
			elseif kind == "CuerdaSaltar" then
				-- Colchoneta para saltar y un gancho con cuerdas colgadas.
				part(model, "Colchoneta", Vector3.new(6, 0.3, 6), center + Vector3.new(0, 0.85, 0), palette.Wood, Enum.Material.WoodPlanks)
				part(model, "Gancho", Vector3.new(0.6, 6, 0.6), center + Vector3.new(4.5, 3.6, -4), palette.Steel, Enum.Material.Metal)
				for i = 0, 1 do
					part(model, "CuerdaColgada", Vector3.new(0.15, 3, 0.15), center + Vector3.new(4.2 + i * 0.6, 5, -3.6), color)
				end
			elseif kind == "Pera" then
				-- Plataforma en un poste y la pera colgada a la altura de la cara.
				part(model, "Poste", Vector3.new(0.8, 8, 0.8), center + Vector3.new(0, 4.7, -3.6), palette.Steel, Enum.Material.Metal)
				part(model, "Brazo", Vector3.new(0.6, 0.6, 2.4), center + Vector3.new(0, 7.3, -2.6), palette.Steel, Enum.Material.Metal)
				part(model, "Plataforma", Vector3.new(4, 0.4, 3.4), center + Vector3.new(0, 6.8, -1.6), palette.Wood, Enum.Material.WoodPlanks)
				part(model, "Giro", Vector3.new(0.3, 0.4, 0.3), center + Vector3.new(0, 6.4, -1.2), palette.Metal)
				local ball = part(model, "Pera", Vector3.new(1.4, 1.9, 1.4), center + Vector3.new(0, 5.25, -1.2), palette.AccentRed, Enum.Material.Leather)
				ball.Shape = Enum.PartType.Ball
				ball.CanCollide = false
			elseif kind == "SacoDoble" then
				-- Saco doble: pelota a la altura de la cara con cuerdas elásticas al techo del marco y al piso.
				for _, x in ipairs({ -3, 3 }) do
					part(model, "Soporte", Vector3.new(0.5, 10, 0.5), center + Vector3.new(x, 5.7, -1.4), palette.Steel, Enum.Material.Metal)
				end
				part(model, "Travesano", Vector3.new(6.5, 0.5, 0.5), center + Vector3.new(0, 10.6, -1.4), palette.Steel, Enum.Material.Metal)
				part(model, "AnclaArriba", Vector3.new(0.5, 0.3, 0.5), center + Vector3.new(0, 10.25, -1.4), palette.Metal)
				part(model, "AnclaPiso", Vector3.new(0.8, 0.3, 0.8), center + Vector3.new(0, 0.9, -1.4), palette.Metal)
				local ball = part(model, "SacoDoble", Vector3.new(1.5, 1.5, 1.5), center + Vector3.new(0, 5.3, -1.4), palette.AccentBlue, Enum.Material.Leather)
				ball.Shape = Enum.PartType.Ball
				ball.CanCollide = false
				for _, name in ipairs({ "CuerdaArriba", "CuerdaAbajo" }) do
					local cord = part(model, name, Vector3.new(0.12, 0.12, 1), ball.Position - origin, palette.Dark)
					cord.CanCollide = false
				end
			elseif kind == "CuerdaEsquive" then
				-- Cuerda de norte a sur a la altura de la cabeza, entre dos postes.
				for _, z in ipairs({ -7, 7 }) do
					part(model, "Poste", Vector3.new(0.6, 6.4, 0.6), center + Vector3.new(0, 3.9, z), palette.Steel, Enum.Material.Metal)
				end
				local rope = part(model, "CuerdaCabeza", Vector3.new(0.18, 0.18, 14), center + Vector3.new(0, 5.6, 0), color)
				rope.CanCollide = false
				-- Marcas en el piso a los dos lados de la cuerda (el camino para esquivar).
				for _, x in ipairs({ -1.6, 1.6 }) do
					part(model, "Marca", Vector3.new(0.25, 0.05, 13), center + Vector3.new(x, 0.78, 0), palette.Trim)
				end
			end
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.ObjectText = "Entrenar", "Entrenar", display
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.HoldDuration, prompt.MaxActivationDistance = Config.PromptHoldSeconds, Config.PromptDistance
			prompt.RequiresLineOfSight = false
			prompt.Style = Enum.ProximityPromptStyle.Custom -- lo dibuja Prompts.client.lua con el estilo del club
			prompt.Parent = host
			stations[model.Name] = { Model = model, Host = host, Prompt = prompt, Label = label, Kind = kind }
		end
	end
	require(script.Parent.GymDecor).Build(root)
	root.Parent = workspace
	return stations, CFrame.new(origin + Building.SpawnOffset)
end

return Gym
