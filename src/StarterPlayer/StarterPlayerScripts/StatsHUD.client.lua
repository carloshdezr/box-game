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
-- «Solo pelea» (2026-12-21): ya no hay stats. Debajo del rango y las victorias: avance al siguiente rango,
-- racha actual (hacia el próximo bono) y mejor racha.
local ROWS={
	{Key="Proximo",Title="SIGUIENTE RANGO",Icon="Flecha",Tone=Color3.fromRGB(255,200,17)},
	{Key="Racha",Title="RACHA",Icon="Estrella",Tone=Color3.fromRGB(244,47,53)},
	{Key="Mejor",Title="MEJOR RACHA",Icon="Medalla1",Tone=Color3.fromRGB(38,157,255)},
}
local rows={}
for index,info in ipairs(ROWS) do
	local row=Instance.new("Frame")
	row.Name,row.BackgroundTransparency=info.Key,1
	row.Position,row.Size,row.Parent=UDim2.fromOffset(32,134+(index-1)*80),UDim2.fromOffset(290,84),panel
	local seam=Instance.new("Frame")
	seam.Name,seam.Size,seam.BorderSizePixel="Linea",UDim2.new(1,0,0,1),0
	seam.BackgroundColor3,seam.BackgroundTransparency,seam.Parent=Kit.Tone.Oro,index==1 and .23 or .72,row
	Kit.Sprite(row,info.Icon,52,{Position=UDim2.fromOffset(4,14),ZIndex=4})
	local title=Kit.ClubText(row,info.Title,19,UDim2.fromOffset(65,8),UDim2.fromOffset(150,34),nil,Enum.TextXAlignment.Left)
	title.TextScaled=false
	title.Name="Titulo"
	local value=Kit.ClubText(row,"—",21,UDim2.fromOffset(191,8),UDim2.fromOffset(98,34),nil,Enum.TextXAlignment.Right)
	value.Name="Valor"
	local back=Instance.new("Frame")
	back.Name,back.Position,back.Size,back.Parent="Barra",UDim2.fromOffset(66,47),UDim2.fromOffset(222,20),row
	back.BackgroundColor3,back.BorderSizePixel=Color3.fromRGB(12,13,21),0
	Kit.Corner(back,UDim.new(.5,0))
	Kit.Stroke(back,Color3.fromRGB(221,218,196),1.3,.15)
	local fill=Instance.new("Frame")
	fill.BackgroundColor3,fill.BorderSizePixel,fill.Parent=info.Tone,0,back
	Kit.Corner(fill,UDim.new(.5,0))
	Kit.Gradient(fill,info.Tone:Lerp(Color3.new(1,1,1),.23),info.Tone:Lerp(Color3.new(),.19),90)
	rows[info.Key]={frame=row,value=value,fill=fill,title=title}
end
local notice=Kit.Text(panel,"",18,Theme.Warning,{Name="EstadoDatos",Position=UDim2.new(0,0,1,1),Size=UDim2.new(1,0,0,22)})

Kit.Caption(notice,UDim2.fromScale(1.12,1.28))

local open = true
local function resize(phone)
	panel.Size = UDim2.fromOffset(354,open and (phone and 387 or 430) or 139)
	for i,info in ipairs(ROWS) do
		rows[info.Key].frame.Position=UDim2.fromOffset(32,134+(i-1)*(phone and 68 or 80))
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
	local points = player:GetAttribute("PuntosRango") or 0
	local streak = player:GetAttribute("RachaVictorias") or 0
	local best = player:GetAttribute("MejorRacha") or 0
	local nextRank, need = Stats.NextRank(rankName)
	local base = Stats.RankPoints[rankName] or 0
	local nextBonus
	for _, at in ipairs({ 3, 5, 10 }) do if streak < at then nextBonus = at break end end
	local function set(key, text, fraction, title)
		local row = rows[key]
		if row.value.Text ~= text and row.value.Text ~= "—" then Kit.Pop(row.value, 1.04) end
		row.value.Text = text
		row.fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
		if title then row.title.Text = title end
	end
	set("Proximo", nextRank and string.format("%d / %d", points, need) or tostring(points),
		nextRank and (points - base) / math.max(need - base, 1) or 1, nextRank and string.upper(nextRank) or "RANGO MÁXIMO")
	set("Racha", nextBonus and string.format("%d / %d", streak, nextBonus) or tostring(streak), nextBonus and streak / nextBonus or 1)
	set("Mejor", tostring(best), best / 10)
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
for _, name in ipairs({ "Victorias", "EstadoDatos", "PuntosRango", "RachaVictorias", "MejorRacha" }) do player:GetAttributeChangedSignal(name):Connect(refresh) end
player:GetAttributeChangedSignal("Rango"):Connect(function()
	refresh()
	Kit.Pop(badge, 0.7)
end)
refresh()
