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


 local shell=Instance.new("Folder")
 shell.Name,shell.Parent="Edificio",root
 local W,N,S,H=Building.HalfWidth,Building.North,Building.South,Building.WallHeight
 part(shell,"Piso",Vector3.new(W*2,1,S-N),Vector3.new(0,0,(N+S)/2),palette.FloorHall)
 local box=Building.Zones.Box
 part(shell,"PisoBox",Vector3.new(box.MaxX-box.MinX,1,box.MaxZ-box.MinZ),Vector3.new(0,.03,(box.MinZ+box.MaxZ)/2),palette.FloorBox,Enum.Material.WoodPlanks)
 part(shell,"ParedFondo",Vector3.new(W*2,H,1),Vector3.new(0,H/2,N),palette.Wall)
 for _,x in ipairs({-W,W}) do
  part(shell,"ParedLateral",Vector3.new(1,H,S-N),Vector3.new(x,H/2,(N+S)/2),palette.Wall)
  part(shell,"Franja",Vector3.new(1.1,1,S-N),Vector3.new(x,5,(N+S)/2),palette.Trim)
 end
 local door=Building.DoorWidth/2
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedEntrada",Vector3.new(W-door,H,1),Vector3.new(side*(door+(W-door)/2),H/2,S),palette.Wall)
 end
 part(shell,"Dintel",Vector3.new(Building.DoorWidth,H-12,1),Vector3.new(0,12+(H-12)/2,S),palette.Wall)
 sign(shell,"Entrada",Vector3.new(0,15,S+.6),"CLUB DE BOXEO",palette.Dark,28,4,"Both")
 local arch=Building.BoxArches[1]
 local half=arch.Width/2
 for _,side in ipairs({-1,1}) do
  part(shell,"ParedBox",Vector3.new(W-half,Building.BoxWallHeight,1),Vector3.new(side*(half+(W-half)/2),.5+Building.BoxWallHeight/2,box.MaxZ),palette.Wall)
 end
 part(shell,"DintelBox",Vector3.new(arch.Width,Building.BoxWallHeight-Building.ArchHeight,1),Vector3.new(0,.5+(Building.BoxWallHeight+Building.ArchHeight)/2,box.MaxZ),palette.Trim)
 sign(shell,"ZonaBox",Vector3.new(0,10.8,box.MaxZ+.6),Building.Signs.Box,palette.Dark,14,2,"Both")
 sign(shell,"ZonaFondo",Vector3.new(0,17,N+.6),"BOXEO · ENTRENA Y PELEA",palette.Dark,38,4)
 local decor=Instance.new("Folder")
 decor.Name,decor.Parent="Descanso",root
 for _,x in ipairs({-23,23}) do
  part(decor,"BancoDescanso",Vector3.new(10,.5,2),Vector3.new(x,1.9,48),palette.Dark)
  for _,dx in ipairs({-4,4}) do part(decor,"PataBanco",Vector3.new(.4,1.3,1.5),Vector3.new(x+dx,1.05,48),palette.Metal) end
 end
 part(decor,"Bebedero",Vector3.new(2,3,2),Vector3.new(43,2,46),palette.Metal)
 sign(decor,"Descanso",Vector3.new(-24,7,53),"ENTRADA / DESCANSO",palette.Dark,22,3,"Front")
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
			elseif kind == "CuerdaSaltar" then
				-- Colchoneta para saltar y un gancho con cuerdas colgadas.
				part(model, "Colchoneta", Vector3.new(6, 0.3, 6), center + Vector3.new(0, 0.85, 0), palette.Dark)
				part(model, "Gancho", Vector3.new(0.6, 6, 0.6), center + Vector3.new(4.5, 3.6, -4), palette.Trim)
				for i = 0, 1 do
					part(model, "CuerdaColgada", Vector3.new(0.15, 3, 0.15), center + Vector3.new(4.2 + i * 0.6, 5, -3.6), color)
				end
			elseif kind == "Pera" then
				-- Plataforma en un poste y la pera colgada a la altura de la cara.
				part(model, "Poste", Vector3.new(0.8, 8, 0.8), center + Vector3.new(0, 4.7, -3.6), palette.Dark)
				part(model, "Brazo", Vector3.new(0.6, 0.6, 2.4), center + Vector3.new(0, 7.3, -2.6), palette.Dark)
				part(model, "Plataforma", Vector3.new(4, 0.4, 3.4), center + Vector3.new(0, 6.8, -1.6), palette.Trim)
				part(model, "Giro", Vector3.new(0.3, 0.4, 0.3), center + Vector3.new(0, 6.4, -1.2), palette.Metal)
				local ball = part(model, "Pera", Vector3.new(1.4, 1.9, 1.4), center + Vector3.new(0, 5.25, -1.2), color)
				ball.Shape = Enum.PartType.Ball
				ball.CanCollide = false
			elseif kind == "SacoDoble" then
				-- Saco doble: pelota a la altura de la cara con cuerdas elásticas al techo del marco y al piso.
				for _, x in ipairs({ -3, 3 }) do
					part(model, "Soporte", Vector3.new(0.5, 10, 0.5), center + Vector3.new(x, 5.7, -1.4), palette.Dark)
				end
				part(model, "Travesano", Vector3.new(6.5, 0.5, 0.5), center + Vector3.new(0, 10.6, -1.4), palette.Dark)
				part(model, "AnclaArriba", Vector3.new(0.5, 0.3, 0.5), center + Vector3.new(0, 10.25, -1.4), palette.Metal)
				part(model, "AnclaPiso", Vector3.new(0.8, 0.3, 0.8), center + Vector3.new(0, 0.9, -1.4), palette.Metal)
				local ball = part(model, "SacoDoble", Vector3.new(1.5, 1.5, 1.5), center + Vector3.new(0, 5.3, -1.4), color)
				ball.Shape = Enum.PartType.Ball
				ball.CanCollide = false
				for _, name in ipairs({ "CuerdaArriba", "CuerdaAbajo" }) do
					local cord = part(model, name, Vector3.new(0.12, 0.12, 1), ball.Position - origin, palette.Dark)
					cord.CanCollide = false
				end
			elseif kind == "CuerdaEsquive" then
				-- Cuerda de norte a sur a la altura de la cabeza, entre dos postes.
				for _, z in ipairs({ -7, 7 }) do
					part(model, "Poste", Vector3.new(0.6, 6.4, 0.6), center + Vector3.new(0, 3.9, z), palette.Dark)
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
			prompt.Parent = host
			stations[model.Name] = { Model = model, Host = host, Prompt = prompt, Label = label, Kind = kind }
		end
	end
	root.Parent = workspace
	return stations, CFrame.new(origin + Building.SpawnOffset)
end

return Gym
