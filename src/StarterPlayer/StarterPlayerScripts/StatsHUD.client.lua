-- Panel de stats del lobby (maqueta docs/maquetas-ui/lobby): rango, victorias y cada stat con ícono, valor, tope del
-- rango y barra. Solo muestra; nunca decide resultados. Tocar el panel lo encoge o lo abre.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Stats = require(Config:WaitForChild("Stats"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local player = Players.LocalPlayer
local startedAt = os.clock()

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "StatsHUD", false
gui.Parent = player:WaitForChild("PlayerGui")

-- El club se replica antes que el personaje. Encuadrarlo mientras llega la plantilla R15
-- evita mirar al vacío con streaming, sin retener al jugador por descargas de texturas.
task.spawn(function()
 local camera = workspace.CurrentCamera
 if not camera or player.Character then return end
 local gym = require(Config.Gym)
 local point = gym.Origin + gym.SpawnOffset
 local look = CFrame.lookAt(point + Vector3.new(0, 5, 5),point + Vector3.new(0, 2, -26))
 local old = camera.CameraType
 camera.CameraType = Enum.CameraType.Scriptable
 camera.CFrame, camera.Focus = look, CFrame.new(point)
 local loading = Instance.new("ScreenGui")
 loading.Name, loading.DisplayOrder, loading.ResetOnSpawn = "EntradaClub", 45, false
 loading.ScreenInsets = Enum.ScreenInsets.None
 loading.Parent = player.PlayerGui
 local shade = Instance.new("Frame")
 shade.Size, shade.BorderSizePixel = UDim2.fromScale(1,1), 0
 shade.BackgroundColor3, shade.Parent = Color3.fromRGB(15,19,29), loading
 local panel=Instance.new("Frame")
 panel.Size,panel.AnchorPoint,panel.Position=UDim2.fromOffset(316,76),Vector2.new(.5,.5),UDim2.fromScale(.5,.75)
 panel.BackgroundColor3,panel.Parent=Color3.fromRGB(23,31,45),shade
 Kit.Leather(panel,.16).ZIndex=panel.ZIndex
 Kit.Medal(panel,"ParClub",53,{Position=UDim2.fromOffset(12,9)})
 Kit.Text(panel,"ABRIENDO EL CLUB",19,Kit.Colors.Gold,{Position=UDim2.fromOffset(70,10),Size=UDim2.fromOffset(231,48)})
 local line=Instance.new("Frame")
 line.BorderSizePixel,line.BackgroundColor3,line.Position,line.Parent=0,Kit.Colors.Gold,UDim2.fromOffset(75,56),panel
 local start=os.clock()
 repeat
  game:GetService("RunService").Heartbeat:Wait()
  local elapsed=os.clock()-start
  line.Size=UDim2.fromOffset(128+84*math.sin(elapsed*5),3)
  if workspace:FindFirstChild("Ring") and game.Lighting:FindFirstChild("ColorClub") then
   shade.BackgroundTransparency=math.min(.8,elapsed*3)
  end
 until player.Character or player:GetAttribute("EstadoDatos")=="Error" or os.clock()-start>6
 loading:Destroy()
 if camera.CameraType==Enum.CameraType.Scriptable and not player:GetAttribute("IntroCamera") and (camera.CFrame.Position-look.Position).Magnitude<.01 then
  camera.CameraType=old
 end
end)

task.spawn(function()
 local variants = {}
 local materials = game:GetService("MaterialService")
 -- En el spawn solo se precalientan las dos superficies de la entrada.
 for _, name in {"DuelaMadera", "LadrilloViejo"} do
  local variant = materials:FindFirstChild(name)
  if variant then table.insert(variants,variant) end
 end
 local provider=game:GetService("ContentProvider")
 pcall(provider.PreloadAsync,provider,variants)
end)

local panel = Instance.new("Frame")
panel.Name, panel.Size, panel.Active, panel.Parent = "Stats", UDim2.fromOffset(354,510), true,gui
Kit.ClubSkin(panel,"Cuero")
local badge = Instance.new("Frame")
badge.Name,badge.Position,badge.Size,badge.Parent="Rango",UDim2.fromOffset(52,24),UDim2.fromOffset(250,59),panel
Kit.ClubSkin(badge,"Placa")
local rank=Kit.ClubText(badge,"—",36,UDim2.fromScale(.09,.11),UDim2.fromScale(.82,.78))
rank.Name="Nombre"
Kit.Sprite(panel,"Corona",UDim2.fromOffset(70,51),{Position=UDim2.fromOffset(92,80),ZIndex=3})
local wins=Kit.ClubText(panel,"0",46,UDim2.fromOffset(173,78),UDim2.fromOffset(119,54),Kit.Tone.Oro,Enum.TextXAlignment.Left)
wins.Name="Victorias"
local BarTone={Fuerza=Color3.fromRGB(244,47,53),Velocidad=Color3.fromRGB(255,200,17),
	Stamina=Color3.fromRGB(94,220,42),Defensa=Color3.fromRGB(38,157,255)}
local rows={}
for index,name in ipairs(Stats.Names) do
	local row=Instance.new("Frame")
	row.Name,row.BackgroundTransparency=name,1
	row.Position,row.Size,row.Parent=UDim2.fromOffset(32,134+(index-1)*80),UDim2.fromOffset(290,84),panel
	local seam=Instance.new("Frame")
	seam.Name,seam.Size,seam.BorderSizePixel="Linea",UDim2.new(1,0,0,1),0
	seam.BackgroundColor3,seam.BackgroundTransparency,seam.Parent=Kit.Tone.Oro,index==1 and .23 or .72,row
	Kit.Sprite(row,name=="Fuerza" and "Toca" or "Stat"..name,63,{Position=UDim2.fromOffset(0,8),ZIndex=4})
	local title=Kit.ClubText(row,string.upper(name),19,UDim2.fromOffset(65,8),UDim2.fromOffset(116,34),nil,Enum.TextXAlignment.Left)
	title.TextScaled=false
	local value=Kit.ClubText(row,"—",21,UDim2.fromOffset(191,8),UDim2.fromOffset(98,34),nil,Enum.TextXAlignment.Right)
	value.Name="Valor"
	local back=Instance.new("Frame")
	back.Name,back.Position,back.Size,back.Parent="Barra",UDim2.fromOffset(66,47),UDim2.fromOffset(222,20),row
	back.BackgroundColor3,back.BorderSizePixel=Color3.fromRGB(12,13,21),0
	Kit.Corner(back,UDim.new(.5,0))
	Kit.Stroke(back,Color3.fromRGB(221,218,196),1.3,.15)
	local fill=Instance.new("Frame")
	fill.BackgroundColor3,fill.BorderSizePixel,fill.Parent=BarTone[name],0,back
	Kit.Corner(fill,UDim.new(.5,0))
	Kit.Gradient(fill,BarTone[name]:Lerp(Color3.new(1,1,1),.23),BarTone[name]:Lerp(Color3.new(),.19),90)
	rows[name]={frame=row,value=value,fill=fill}
end
local notice=Kit.Text(panel,"",18,Theme.Warning,{Name="EstadoDatos",Position=UDim2.new(0,0,1,1),Size=UDim2.new(1,0,0,22)})

Kit.Caption(notice,UDim2.fromScale(1.12,1.28))

-- Cada acción de entrenamiento: la fila del stat rebota.
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingState").OnClientEvent:Connect(function(kind, gains)
	if kind ~= "Gain" or type(gains) ~= "table" then return end
	for stat in pairs(gains) do
		if rows[stat] then Kit.Pop(rows[stat].frame, 1.06) end
	end
end)
local open = true
local function resize(phone)
	panel.Size = UDim2.fromOffset(354,open and (phone and 455 or 510) or 139)
	for i,name in ipairs(Stats.Names) do
		rows[name].frame.Position=UDim2.fromOffset(32,134+(i-1)*(phone and 68 or 80))
	end
end
Kit.Adapt(panel,function(phone,unit)
	panel.Position=UDim2.fromOffset((phone and 14 or 20)*unit,(phone and 6 or 56)*unit)
	resize(phone)
end,.4,.75)
panel.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	open = not open
	for _, row in pairs(rows) do row.frame.Visible = open end
	resize(Kit.IsPhone())
end)

local function refresh()
	local rankName = player:GetAttribute("Rango") or Stats.InitialRank
	rank.Text = string.upper(rankName)
	wins.Text = Kit.Number(player:GetAttribute("Victorias") or 0)
	local cap = Stats.RankCaps[rankName] or 100
	for name, row in pairs(rows) do
		local value = player:GetAttribute(name)
		row.value.Text = (value and tostring(value) or "—") .. " / " .. tostring(cap)
		row.fill.Size = UDim2.fromScale(math.clamp((value or 0)/cap,0,1),1)
		if type(value) == "number" and type(row.last) == "number" and value > row.last then Kit.Pop(row.value, 1.04) end
		row.last = value
	end
	local state = player:GetAttribute("EstadoDatos")
	notice.Visible = state ~= "Listo"
	if state == "Error" then
		notice.Text = "No se pudo cargar tu progreso · juegas sin guardar"
	elseif os.clock() - startedAt > 60 then
		notice.Text = "El servidor no responde · sal y vuelve a entrar" -- nunca «cargando» para siempre
	else
		notice.Text = "Cargando progreso…"
	end
end
task.delay(61, function() refresh() end)
for _, name in ipairs(Stats.Names) do player:GetAttributeChangedSignal(name):Connect(refresh) end
for _, name in ipairs({ "Victorias", "EstadoDatos" }) do player:GetAttributeChangedSignal(name):Connect(refresh) end
player:GetAttributeChangedSignal("Rango"):Connect(function()
	refresh()
	Kit.Pop(badge, 0.7)
end)
refresh()
