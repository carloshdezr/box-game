-- Club de boxeo generado desde el repo; dimensiones y estaciones en Config.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Training)
local Building = require(ReplicatedStorage.Config.Gym)
local Theme = require(ReplicatedStorage.Config.Theme)
local SignKit = require(ReplicatedStorage.SignKit)
local Gym = {}
local GymFloor -- color del piso del gym (hule oscuro)
local LineColor = Color3.fromRGB(214, 196, 160) -- líneas crema del piso

function Gym.Build()
	local previous = workspace:FindFirstChild("GymFromRepo")
	if previous then previous:Destroy() end
	local root = Instance.new("Model")
	root.Name = "GymFromRepo"
	local palette = Theme.Gym
	local origin = Building.Origin
	GymFloor = Color3.fromRGB(40, 42, 48)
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
 -- Gym: piso oscuro tipo hule (estilo del gym objetivo); el tramo de rings sigue de duela.
 part(shell,"PisoBox",Vector3.new(W*2,1,math.max(.02,box.MaxZ-HallZ)),Vector3.new(0,.03,(HallZ+box.MaxZ)/2),GymFloor,Enum.Material.Rubber)
 part(shell,"PisoRings",Vector3.new(HW*2,1,HallZ-N),Vector3.new(0,.03,(N+HallZ)/2),palette.FloorBox,Enum.Material.WoodPlanks)
 -- Pared del fondo (detrás del último par de rings).
 part(shell,"ParedFondo",Vector3.new(HW*2,H,1),Vector3.new(0,H/2,N),palette.Brick,Enum.Material.Brick)
 -- Muro con ventanas grandes (Config/Gym → Windows): zoclo abajo, dintel arriba, machones entre ventanas y
 -- vidrio en el hueco. axis "z": pared lateral en x = fixed, de a a b; axis "x": pared en z = fixed.
 local Win=Building.Windows
 local function windowWall(name,axis,fixed,a,b,centers)
  local function piece(pname,from,to,y0,y1,material)
   if to-from<0.05 or y1-y0<0.05 then return end
   local mid,len,y=(from+to)/2,to-from,(y0+y1)/2
   local size=axis=="z" and Vector3.new(1,y1-y0,len) or Vector3.new(len,y1-y0,1)
   local pos=axis=="z" and Vector3.new(fixed,y,mid) or Vector3.new(mid,y,fixed)
   return part(shell,pname,size,pos,palette.Brick,material or Enum.Material.Brick)
  end
  piece(name,a,b,0,Win.Bottom)
  piece(name.."Dintel",a,b,Win.Top,H)
  local cursor=a
  table.sort(centers)
  for _,c in ipairs(centers) do
   local w0,w1=c-Win.Width/2,c+Win.Width/2
   if w0>a and w1<b then
    piece(name.."Machon",cursor,w0,Win.Bottom,Win.Top)
    local glass=piece("VidrioVentana",w0,w1,Win.Bottom,Win.Top,Enum.Material.Glass)
    glass.Color,glass.Transparency,glass.CastShadow=Color3.fromRGB(200,222,235),0.86,false
    glass.Size=axis=="z" and Vector3.new(0.2,glass.Size.Y,glass.Size.Z) or Vector3.new(glass.Size.X,glass.Size.Y,0.2)
    cursor=w1
   end
  end
  piece(name.."Machon",cursor,b,Win.Bottom,Win.Top)
 end
 for _,side in ipairs({-1,1}) do
  local lobby,rings={},{}
  for _,z in ipairs(Win.Side) do table.insert(z>HallZ and lobby or rings,z) end
  windowWall("ParedLateral","z",side*W,HallZ,S,lobby)
  windowWall("ParedLateralRings","z",side*HW,N,HallZ,rings)
  if W>HW then
   part(shell,"ParedEsquina",Vector3.new(W-HW+1,H,1),Vector3.new(side*(HW+W)/2,H/2,HallZ),palette.Brick,Enum.Material.Brick)
  end
 end
 local door=Building.DoorWidth/2
 for _,side in ipairs({-1,1}) do
  local xs={} for _,x in ipairs(Win.Entrance) do if x*side>0 then table.insert(xs,x) end end
  if side<0 then windowWall("ParedEntrada","x",S,-W,-door,xs) else windowWall("ParedEntrada","x",S,door,W,xs) end
 end
 part(shell,"Dintel",Vector3.new(Building.DoorWidth,H-12,1),Vector3.new(0,12+(H-12)/2,S),palette.Brick,Enum.Material.Brick)
 sign(shell,"Entrada",Vector3.new(0,15,S+.6),"JAB LEGENDS",Theme.UI.Red,24,4.4,"Both","StatFuerza")
 local arch=Building.BoxArches[1]
 local half=arch.Width/2
 -- Ladrillo abajo y vidrio arriba: desde la entrada se ve la fila de rings del fondo.
 local brick=Building.BoxWallBrick or Building.BoxWallHeight
 for _,side in ipairs({-1,1}) do
  local x=side*(half+(W-half)/2)
  part(shell,"ParedBox",Vector3.new(W-half,brick,1),Vector3.new(x,.5+brick/2,box.MaxZ),palette.Brick,Enum.Material.Brick)
  local glassHeight=Building.BoxWallHeight-brick
  if glassHeight>0 then
   -- 2026-12-21: junto al arco el vidrio sigue claro (se ven los rings desde la plaza); más allá de los muros de la
   -- plaza (BoxGlassClearTo) es esmerilado: detrás solo hay bodega. Opaco a la cámara (Transparency < 0.25).
   local clearTo=math.clamp(Building.BoxGlassClearTo or W,half,W)
   for _,seg in ipairs({{half,clearTo,true},{clearTo,W,false}}) do
    local a0,a1,clear=seg[1],seg[2],seg[3]
    if a1-a0>0.05 then
     local glass=part(shell,clear and "VidrioBox" or "VidrioBoxEsmerilado",Vector3.new(a1-a0,glassHeight,0.4),Vector3.new(side*(a0+a1)/2,.5+brick+glassHeight/2,box.MaxZ),clear and Color3.fromRGB(190,225,255) or Color3.fromRGB(214,222,226),Enum.Material.Glass)
     glass.Transparency,glass.CastShadow=clear and 0.75 or 0.12,false
    end
   end
   part(shell,"MarcoVidrio",Vector3.new(W-half,0.5,1.2),Vector3.new(x,.5+Building.BoxWallHeight-0.25,box.MaxZ),palette.Gold,Enum.Material.Metal)
   for i=0,math.floor((W-half)/10) do
    part(shell,"MarcoVidrio",Vector3.new(0.5,glassHeight,1.1),Vector3.new(side*(half+i*10),.5+brick+glassHeight/2,box.MaxZ),palette.Steel,Enum.Material.Metal)
   end
  end
 end
 -- 2026-12-21: el muro entre plaza y rings sube hasta el techo. Antes medía 12 y por encima la cámara veía la
 -- espalda de los muros de la plaza, sus columnas sueltas y las bodegas vacías de los lados.
 local wallTop=.5+Building.BoxWallHeight
 if H>wallTop then
  part(shell,"ParedBoxAlta",Vector3.new(W*2,H-wallTop,1),Vector3.new(0,(wallTop+H)/2,box.MaxZ),palette.Brick,Enum.Material.Brick)
  for _,face in ipairs({-1,1}) do -- moldura en la junta con el vidrio, por los dos lados
   part(shell,"MolduraBoxAlta",Vector3.new(W*2,0.6,0.5),Vector3.new(0,wallTop+0.3,box.MaxZ+face*0.7),palette.Steel,Enum.Material.Metal)
  end
  -- 2026-12-21: del lado de los rings ya no es un muro blanco liso: ventanal alto esmerilado con parteluces de acero,
  -- viga de remate y el letrero del club al centro (Carlos: «se ve quemado y vacío»).
  local inner=box.MaxZ-0.65
  local glassBottom,glassTop=wallTop+1.4,H-1.6
  local glassMid=(glassBottom+glassTop)/2
  local glass=part(shell,"VentanalBoxAlto",Vector3.new(W*2-8,glassTop-glassBottom,0.2),Vector3.new(0,glassMid,inner),Color3.fromRGB(78,96,112),Enum.Material.Glass)
  glass.Reflectance,glass.CastShadow=0.1,false
  local frame=Color3.fromRGB(38,42,50)
  for x=-(W-4),W-4,7 do
   part(shell,"ParteluzBoxAlto",Vector3.new(0.5,glassTop-glassBottom+0.4,0.45),Vector3.new(x,glassMid,inner-0.2),frame,Enum.Material.Metal).CastShadow=false
  end
  for _,y in ipairs({glassBottom,glassMid,glassTop}) do
   part(shell,"TravesanoBoxAlto",Vector3.new(W*2-8,0.4,0.45),Vector3.new(0,y,inner-0.2),frame,Enum.Material.Metal).CastShadow=false
  end
  part(shell,"VigaBoxAlta",Vector3.new(W*2,1.2,1.1),Vector3.new(0,H-0.7,inner-0.4),palette.Steel,Enum.Material.Metal)
  for _,x in ipairs({-W+2,-W/2,0,W/2,W-2}) do -- cartelas de la viga
   part(shell,"CartelaBoxAlta",Vector3.new(1,2.2,1),Vector3.new(x,H-2.2,inner-0.45),palette.Steel,Enum.Material.Metal).CastShadow=false
  end
  sign(shell,"LetreroClub",Vector3.new(0,glassMid,inner-0.75),"CLUB DE CAMPEONES",Theme.UI.Gold or palette.Gold,30,4.6,"Front","Trofeo")
 end
 part(shell,"DintelBox",Vector3.new(arch.Width,Building.BoxWallHeight-Building.ArchHeight,1),Vector3.new(0,.5+(Building.BoxWallHeight+Building.ArchHeight)/2,box.MaxZ),palette.AccentRed)
 sign(shell,"ZonaBox",Vector3.new(0,11.55,box.MaxZ+.65),"RINGS  1 – 8",Theme.UI.Red,16,2.4,"Back","StatFuerza")
 local decor=Instance.new("Folder")
 decor.Name,decor.Parent="Descanso",root
 for _,x in ipairs({-23,23}) do
  part(decor,"BancoDescanso",Vector3.new(10,.5,2),Vector3.new(x,1.9,48),palette.Wood,Enum.Material.WoodPlanks)
  for _,dx in ipairs({-4,4}) do part(decor,"PataBanco",Vector3.new(.4,1.3,1.5),Vector3.new(x+dx,1.05,48),palette.Metal) end
 end

	---------------------------------------------------------------- zonas de color por stat
	-- Piso teñido con orilla y letrero colgado (FUERZA rojo, VELOCIDAD amarillo, STAMINA verde, DEFENSA azul).
	local zoneFolder = Instance.new("Folder")
	zoneFolder.Name, zoneFolder.Parent = "ZonasStat", root
	for _, zone in ipairs(Building.StatZones or {}) do
		local color = Theme.UI.StatColors[zone.Stat]
		local z, depth = Building.StationRow or 20, 22
		local floor = part(zoneFolder, "PisoZona" .. zone.Stat, Vector3.new(zone.Width, 0.1, depth), Vector3.new(zone.X, 0.56, z), GymFloor:Lerp(color, 0.1), Enum.Material.Rubber)
		floor.CanQuery = false
		for _, edge in ipairs({ { zone.Width, 0.6, 0, depth / 2 }, { zone.Width, 0.6, 0, -depth / 2 }, { 0.6, depth, zone.Width / 2, 0 }, { 0.6, depth, -zone.Width / 2, 0 } }) do
			local strip = part(zoneFolder, "OrillaZona", Vector3.new(edge[1], 0.12, edge[2]), Vector3.new(zone.X + edge[3], 0.57, z + edge[4]), color, Enum.Material.SmoothPlastic)
			strip.CanQuery = false
		end
		-- Líneas crema entre tapete y tapete (y en las orillas de la fila), como en la imagen de referencia.
		local cols = {}
		for _, kind in ipairs(Config.StationOrder) do
			for _, col in ipairs(Config.Layout[kind].Cols) do
				if math.abs(col - zone.X) < zone.Width / 2 then table.insert(cols, col) end
			end
		end
		table.sort(cols)
		local lines = {}
		for i, col in ipairs(cols) do
			table.insert(lines, i == 1 and col - 7.25 or (cols[i - 1] + col) / 2)
			if i == #cols then table.insert(lines, col + 7.25) end
		end
		for _, x in ipairs(lines) do
			local line = part(zoneFolder, "LineaPiso", Vector3.new(0.35, 0.12, depth - 1.2), Vector3.new(x, 0.58, z), LineColor, Enum.Material.SmoothPlastic)
			line.CanQuery, line.CanCollide = false, false
		end
	end
	---------------------------------------------------------------- estaciones que funcionan
	local stations = {}
	local numbers = {} -- número de tapete por zona (01, 02...)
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
			-- Tapete oscuro con borde de neón del color de la zona (brilla sin luz real).
			local mat = part(model, "Tapete", Vector3.new(12, 0.2, 15), center + Vector3.new(0, 0.65, 0), Color3.fromRGB(30, 32, 38):Lerp(statColor, 0.08), Enum.Material.Rubber)
			for _, edge in ipairs({ { Vector3.new(12, 0.22, 0.4), Vector3.new(0, 0.67, 7.3) }, { Vector3.new(12, 0.22, 0.4), Vector3.new(0, 0.67, -7.3) },
				{ Vector3.new(0.4, 0.22, 15), Vector3.new(5.8, 0.67, 0) }, { Vector3.new(0.4, 0.22, 15), Vector3.new(-5.8, 0.67, 0) } }) do
				local trim = part(model, "OrillaTapete", edge[1], center + edge[2], statColor, Enum.Material.Neon)
				trim.CanCollide, trim.CanQuery, trim.CastShadow = false, false, false
			end
			-- Número del tapete pintado en el piso, delante (se lee de frente desde el pasillo del gym).
			if stat then
				numbers[stat] = (numbers[stat] or 0) + 1
				local plate = part(model, "NumeroTapete", Vector3.new(2.8, 0.02, 5), center + Vector3.new(0, 0.62, 9.2), LineColor)
				plate.CFrame = CFrame.new(plate.Position) * CFrame.Angles(0, -math.pi / 2, 0)
				plate.Transparency, plate.CanCollide, plate.CanQuery, plate.CanTouch = 1, false, false, false
				local numberGui = Instance.new("SurfaceGui")
				numberGui.Face, numberGui.SizingMode, numberGui.PixelsPerStud = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30
				numberGui.Parent = plate
				local digits = Instance.new("TextLabel")
				digits.BackgroundTransparency, digits.Size, digits.Text = 1, UDim2.fromScale(1, 1), string.format("%02d", numbers[stat])
				digits.Font, digits.TextScaled, digits.TextColor3 = Enum.Font.MontserratBlack, true, LineColor
				digits.Parent = numberGui
				local digitsStroke = Instance.new("UIStroke")
				digitsStroke.Color, digitsStroke.Thickness, digitsStroke.Parent = Color3.fromRGB(20, 20, 24), 3, digits
				-- Ícono del ejercicio flotando sobre el tapete libre (ZoneBanner.client lo hace flotar y lo
				-- esconde si alguien está parado ahí).
				local float = part(model, "IconoFlotante", Vector3.new(0.4, 0.4, 0.4), center + Vector3.new(0, 3.4, 3), statColor)
				float.Transparency, float.CanCollide, float.CanQuery, float.CanTouch = 1, false, false, false
				local billboard = Instance.new("BillboardGui")
				billboard.Name, billboard.Size, billboard.LightInfluence = "Icono", UDim2.fromScale(2.6, 2.6), 0
				billboard.MaxDistance, billboard.Parent = 70, float
				local glow = Instance.new("Frame")
				glow.AnchorPoint, glow.Position, glow.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.95, 0.95)
				glow.BackgroundColor3, glow.BackgroundTransparency, glow.Parent = statColor, 0.55, billboard
				local glowRound = Instance.new("UICorner")
				glowRound.CornerRadius, glowRound.Parent = UDim.new(1, 0), glow
				local glowLine = Instance.new("UIStroke")
				glowLine.Color, glowLine.Thickness, glowLine.Transparency, glowLine.Parent = statColor, 3, 0, glow
				SignKit.Sprite(glow, Config.StationIcons and Config.StationIcons[kind] or "StatFuerza", UDim2.fromScale(0.7, 0.7))
				-- Rack junto al tapete (atrás a la izquierda): banca, tablero con el equipo colgado, toallas
				-- dobladas y una botella del color de la zona.
				local rackPos = center + Vector3.new(-7.25, 0, -4.5)
				local rackColor = Color3.fromRGB(34, 34, 40)
				local function deco(name, size, offset, color, material)
					local d = part(model, name, size, rackPos + offset, color, material)
					d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
					if size.Magnitude < 3 then d.CastShadow = false end
					return d
				end
				local bench = deco("RackBanca", Vector3.new(1.8, 0.3, 2.6), Vector3.new(0, 1.9, 0), rackColor, Enum.Material.Metal)
				bench.CanCollide = true
				deco("RackPata", Vector3.new(1.6, 1.3, 0.25), Vector3.new(0, 1.15, 1.1), rackColor, Enum.Material.Metal)
				deco("RackPata", Vector3.new(1.6, 1.3, 0.25), Vector3.new(0, 1.15, -1.1), rackColor, Enum.Material.Metal)
				deco("RackTablero", Vector3.new(1.8, 4, 0.3), Vector3.new(0, 4.05, -1.2), rackColor, Enum.Material.Metal)
				-- Equipo del ejercicio en el color de la zona (guantes, pera, cuerda o vendas).
				deco("RackEquipo", Vector3.new(0.7, 1.6, 0.35), Vector3.new(-0.42, 4.6, -0.95), statColor, Enum.Material.SmoothPlastic)
				deco("RackEquipo", Vector3.new(0.7, 1.6, 0.35), Vector3.new(0.42, 4.6, -0.95), statColor, Enum.Material.SmoothPlastic)
				deco("Toallas", Vector3.new(1.4, 0.5, 1.1), Vector3.new(0, 2.3, 0.4), Color3.fromRGB(242, 240, 232), Enum.Material.Fabric)
				local bottle = deco("Botella", Vector3.new(1.1, 0.55, 0.55), Vector3.new(0.45, 2.6, -0.6), statColor, Enum.Material.Glass)
				bottle.Shape = Enum.PartType.Cylinder
				bottle.CFrame = CFrame.new(bottle.Position) * CFrame.Angles(0, 0, math.pi / 2)
				deco("TapaBotella", Vector3.new(0.35, 0.18, 0.35), Vector3.new(0.45, 3.24, -0.6), Color3.fromRGB(240, 240, 240), Enum.Material.Neon)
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
				letter.Font, letter.TextScaled, letter.TextColor3, letter.Parent = Enum.Font.MontserratBlack, true, Color3.new(1, 1, 1), badge
				local word = Instance.new("TextLabel")
				word.BackgroundTransparency, word.Size, word.Position = 1, UDim2.fromOffset(170, 40), UDim2.new(0, 102, 1, -81)
				word.Text, word.Font, word.TextScaled = string.upper(stat), Enum.Font.MontserratBlack, true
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
			-- «SALTAR CUERDA» en grande y «+ Stamina» debajo, en el color del stat (Prompts.client).
			prompt.Name, prompt.ActionText = "Entrenar", Config.ActionNames and Config.ActionNames[kind] or "Entrenar"
			prompt.ObjectText = "Práctica" -- «solo pelea» (2026-12-21): ya no da stats
			if stat then prompt:SetAttribute("Color", statColor) end
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.HoldDuration, prompt.MaxActivationDistance = Config.PromptHoldSeconds, Config.PromptDistance
			prompt.RequiresLineOfSight = false
			prompt.Style = Enum.ProximityPromptStyle.Custom -- lo dibuja Prompts.client.lua con el estilo del club
			prompt.Parent = host
			stations[model.Name] = { Model = model, Host = host, Prompt = prompt, Label = label, Kind = kind }
		end
	end
	require(script.Parent.GymDecor).Build(root)
	require(script.Parent.GymArt).Apply(root) -- pase de arte (Config/Art), zona por zona
	require(script.Parent.GymAnnex).Build(root,stations)
	require(script.Parent.BuildingPolish).Apply(root) -- acabado fino de los dos edificios (sombras de contacto, biseles)
	root.Parent = workspace
	-- SpawnYaw (grados, + = a la izquierda): el spawn mira al arco de los rings, girado apenas hacia los tableros.
	return stations, CFrame.new(origin + Building.SpawnOffset) * CFrame.Angles(0, math.rad(Building.SpawnYaw or 0), 0)
end

return Gym
