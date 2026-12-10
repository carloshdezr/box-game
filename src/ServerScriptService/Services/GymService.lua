-- Club de boxeo generado desde el repo; dimensiones y estaciones en Config.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Training)
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local SignKit = require(ReplicatedStorage.SignKit)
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
	-- Letreros estilo juegos populares (SignKit): placa redonda de color con medallón e ícono grande, sobre una
	-- pieza invisible. side: "Back" se lee desde el sur (+Z), "Front" desde el norte, "Both" por los dos lados.
	local function sign(parent, name, pos, text, color, width, height, side, icon)
		local board = part(parent, name, Vector3.new(width or 10, height or 3, 0.3), pos, color or palette.Gold)
		local plates = SignKit.Board(board, { Color = color or Theme.UI.Red, Icon = icon, Title = text }, side or "Back", 40)
		return plates[1].Title
	end
	-- Letrero de estación: placa chica del color del stat con su ícono, sobre dos patas al fondo del tapete.
	-- Los servicios siguen escribiendo «Nombre\nDetalle» en la etiqueta oculta que devuelve; aquí se reparte en
	-- título (solo el aparato: el stat ya lo dicen el ícono y el color) y detalle (LIBRE, ritmo...).
	-- side: corrimiento en X para no quedar detrás del poste central del aparato (0 = al centro).
	local function stationSign(parent, center, text, color, height, side, icon)
		local width = side == 0 and 5.6 or 4.9
		local board = part(parent, "Letrero", Vector3.new(width, 1.55, 0.2), center + Vector3.new(side, height, -7.6), color)
		local plate = SignKit.Board(board, { Color = color, Icon = icon, Title = "", Detail = "" }, "Back", 60)[1]
		for _, x in ipairs({ side - width / 2 + 0.9, side + width / 2 - 0.6 }) do
			local legHeight = height - 0.8 - 0.5
			local leg = part(parent, "PataLetrero", Vector3.new(0.2, legHeight, 0.2), center + Vector3.new(x, 0.5 + legHeight / 2, -7.6), palette.Steel, Enum.Material.Metal)
			leg.CanQuery = false
		end
		local source = Instance.new("TextLabel")
		source.Name, source.Visible, source.Parent = "Label", false, board
		local function split()
			local first, second = string.match(source.Text, "^([^\n]*)\n?(.*)$")
			first = string.match(first or "", "^(.-)%s*·") or first or ""
			plate.Title.Text, plate.Detail.Text = string.upper(first), second or ""
		end
		source:GetPropertyChangedSignal("Text"):Connect(split)
		source.Text = text
		split()
		return source
	end


 local shell=Instance.new("Folder")
 shell.Name,shell.Parent="Edificio",root
 local W,N,S,H=Building.HalfWidth,Building.North,Building.South,Building.WallHeight
 -- Planta en T: lobby y gym de ancho completo (W) y, desde HallZ, el tramo de rings más angosto (HW).
 local HW=Building.HallHalfWidth or W
 local HallZ=Building.RingHallZ or N
 local box=Building.Zones.Box
 part(shell,"Piso",Vector3.new(W*2,1,S-HallZ),Vector3.new(0,0,(HallZ+S)/2),palette.Concrete,Enum.Material.Concrete)
 part(shell,"PisoBox",Vector3.new(W*2,1,box.MaxZ-HallZ),Vector3.new(0,.03,(HallZ+box.MaxZ)/2),palette.FloorBox,Enum.Material.WoodPlanks)
 part(shell,"PisoRings",Vector3.new(HW*2,1,HallZ-N),Vector3.new(0,.03,(N+HallZ)/2),palette.FloorBox,Enum.Material.WoodPlanks)
 -- Pared del fondo (detrás del último par de rings).
 part(shell,"ParedFondo",Vector3.new(HW*2,H,1),Vector3.new(0,H/2,N),palette.Brick,Enum.Material.Brick)
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedLateral",Vector3.new(1,H,S-HallZ),Vector3.new(side*W,H/2,(HallZ+S)/2),palette.Brick,Enum.Material.Brick)
  part(shell,"ParedLateralRings",Vector3.new(1,H,HallZ-N),Vector3.new(side*HW,H/2,(N+HallZ)/2),palette.Brick,Enum.Material.Brick)
  if W>HW then
   part(shell,"ParedEsquina",Vector3.new(W-HW+1,H,1),Vector3.new(side*(HW+W)/2,H/2,HallZ),palette.Brick,Enum.Material.Brick)
  end
 end
 local door=Building.DoorWidth/2
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedEntrada",Vector3.new(W-door,H,1),Vector3.new(side*(door+(W-door)/2),H/2,S),palette.Brick,Enum.Material.Brick)
 end
 part(shell,"Dintel",Vector3.new(Building.DoorWidth,H-12,1),Vector3.new(0,12+(H-12)/2,S),palette.Brick,Enum.Material.Brick)
 sign(shell,"Entrada",Vector3.new(0,15,S+.6),"CLUB DE BOXEO",Theme.UI.Red,24,4.4,"Both","🥊")
 local arch=Building.BoxArches[1]
 local half=arch.Width/2
 -- Ladrillo abajo y vidrio arriba: desde la entrada se ve la fila de rings del fondo.
 local brick=Building.BoxWallBrick or Building.BoxWallHeight
 for _,side in ipairs({-1,1}) do
  local x=side*(half+(W-half)/2)
  part(shell,"ParedBox",Vector3.new(W-half,brick,1),Vector3.new(x,.5+brick/2,box.MaxZ),palette.Brick,Enum.Material.Brick)
  local glassHeight=Building.BoxWallHeight-brick
  if glassHeight>0 then
   local glass=part(shell,"VidrioBox",Vector3.new(W-half,glassHeight,0.4),Vector3.new(x,.5+brick+glassHeight/2,box.MaxZ),Color3.fromRGB(190,225,255),Enum.Material.Glass)
   glass.Transparency,glass.CastShadow=0.75,false
   part(shell,"MarcoVidrio",Vector3.new(W-half,0.5,1.2),Vector3.new(x,.5+Building.BoxWallHeight-0.25,box.MaxZ),palette.Gold,Enum.Material.Metal)
   for i=0,math.floor((W-half)/10) do
    part(shell,"MarcoVidrio",Vector3.new(0.5,glassHeight,1.1),Vector3.new(side*(half+i*10),.5+brick+glassHeight/2,box.MaxZ),palette.Steel,Enum.Material.Metal)
   end
  end
 end
 part(shell,"DintelBox",Vector3.new(arch.Width,Building.BoxWallHeight-Building.ArchHeight,1),Vector3.new(0,.5+(Building.BoxWallHeight+Building.ArchHeight)/2,box.MaxZ),palette.AccentRed)
 sign(shell,"ZonaBox",Vector3.new(0,10.8,box.MaxZ+.6),Building.Signs.Box,Theme.UI.Red,13,2.6,"Both","🥊")
 -- Colgado del techo sobre el pasillo, donde empieza el tramo de rings.
 local hangZ=Building.RingHallZ-2
 sign(shell,"ZonaFondo",Vector3.new(0,18.4,hangZ),"RINGS 1–8 · SIGUE EL PASILLO",Theme.UI.Purple,26,3.2,"Both","🥊")
 -- Letrero «GYM» colgado sobre la franja de estaciones, de cara a quien entra por el arco.
 sign(shell,"ZonaGym",Vector3.new(0,18.4,30),"GYM · ENTRENA TUS STATS",Theme.UI.Green,24,3.2,"Both","💪")
 for _,x in ipairs({-9,9}) do
  local cable=part(shell,"CableLetrero",Vector3.new(0.12,H-20,0.12),Vector3.new(x,20+(H-20)/2,30),palette.Steel,Enum.Material.Metal)
  cable.CanCollide,cable.CanQuery=false,false
 end
 for _,x in ipairs({-9,9}) do
  local cable=part(shell,"CableLetrero",Vector3.new(0.12,H-20,0.12),Vector3.new(x,20+(H-20)/2,hangZ),palette.Steel,Enum.Material.Metal)
  cable.CanCollide,cable.CanQuery=false,false
 end
 local decor=Instance.new("Folder")
 decor.Name,decor.Parent="Descanso",root
 for _,x in ipairs({-23,23}) do
  part(decor,"BancoDescanso",Vector3.new(10,.5,2),Vector3.new(x,1.9,48),palette.Wood,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-4,4}) do part(decor,"PataBanco",Vector3.new(.4,1.3,1.5),Vector3.new(x+dx,1.05,48),palette.Metal) end
 end
 sign(decor,"Descanso",Vector3.new(-24,9,53.9),"ZONA DE DESCANSO",Theme.UI.Green,14,2.4,"Front","💤")
	---------------------------------------------------------------- zonas de color por stat
	-- Piso teñido con orilla y letrero colgado (FUERZA rojo, VELOCIDAD amarillo, STAMINA verde, DEFENSA azul).
	local zoneFolder = Instance.new("Folder")
	zoneFolder.Name, zoneFolder.Parent = "ZonasStat", root
	for _, zone in ipairs(Building.StatZones or {}) do
		local color = Theme.UI.StatColors[zone.Stat]
		local z, depth = Building.StationRow or 20, 22
		local floor = part(zoneFolder, "PisoZona" .. zone.Stat, Vector3.new(zone.Width, 0.1, depth), Vector3.new(zone.X, 0.56, z), palette.FloorBox:Lerp(color, 0.35), Enum.Material.SmoothPlastic)
		floor.CanQuery = false
		for _, edge in ipairs({ { zone.Width, 0.6, 0, depth / 2 }, { zone.Width, 0.6, 0, -depth / 2 }, { 0.6, depth, zone.Width / 2, 0 }, { 0.6, depth, -zone.Width / 2, 0 } }) do
			local strip = part(zoneFolder, "OrillaZona", Vector3.new(edge[1], 0.12, edge[2]), Vector3.new(zone.X + edge[3], 0.57, z + edge[4]), color, Enum.Material.SmoothPlastic)
			strip.CanQuery = false
		end
		local title = string.upper(zone.Stat)
		sign(zoneFolder, "LetreroZona" .. zone.Stat, Vector3.new(zone.X, 14.5, z - 4), title, color, math.min(zone.Width * 0.45, 20), 3, "Both", Theme.UI.StatIcons[zone.Stat])
		for _, dx in ipairs({ -6, 6 }) do
			local cable = part(zoneFolder, "CableLetrero", Vector3.new(0.12, H - 16, 0.12), Vector3.new(zone.X + dx, 16 + (H - 16) / 2, z - 4), palette.Steel, Enum.Material.Metal)
			cable.CanCollide, cable.CanQuery = false, false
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
			local label = stationSign(model, center, display .. "\nLIBRE", statColor, 7.2,
				(kind == "SacoDoble" and 0) or (kind == "CuerdaSaltar" and -3.2) or 3.2, stat and Theme.UI.StatIcons[stat])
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
