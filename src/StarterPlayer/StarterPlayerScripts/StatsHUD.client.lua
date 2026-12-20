-- Panel de stats del lobby (maqueta docs/maquetas-ui/lobby): rango, victorias y cada stat con ícono, valor, tope del
-- rango y barra. Solo muestra; nunca decide resultados. Tocar el panel lo encoge o lo abre.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Stats = require(Config:WaitForChild("Stats"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local player = Players.LocalPlayer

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
 Instance.new("UICorner",panel)
 Instance.new("UIStroke",panel).Color=Kit.Colors.Gold
 Kit.Sprite(panel,"StatFuerza",53,{Position=UDim2.fromOffset(12,9)})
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
panel.Name, panel.Size, panel.Active, panel.Parent = "Stats", UDim2.fromOffset(400, 300), true, gui
Kit.Skin(panel, "VidrioOro", { Cut = 24, Glow = 0.4 })
Kit.Adapt(panel, function(phone, unit)
	panel.Position = phone and UDim2.fromOffset(22 * unit, 16 * unit) or UDim2.fromOffset(40 * unit, 28 * unit)
end, 0.45)

-- Placa del rango (cambia de metal con el rango) y victorias. 2026-12-19: todo dentro del panel (antes la placa y su
-- guante subían 20 px sobre el borde y tocaban la barra de Roblox; la corona quedaba sobre el brillo del vidrio).
local RankSkin = { Novato = "BotonVerde", Amateur = "BotonAzul", ["Semi-pro"] = "BotonNaranja" }
local badge = Instance.new("Frame")
badge.Name, badge.Position, badge.Size, badge.Parent = "Rango", UDim2.fromOffset(14, 10), UDim2.fromOffset(246, 44), panel
Kit.Skin(badge, "BotonNaranja", { Cut = 14, Glow = 0.35 })
Kit.Sprite(badge, "StatFuerza", 30, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), ZIndex = 3 })
local rank = Kit.Text(badge, "—", 24, nil, { Name = "Nombre", Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -58, 1, 0), ZIndex = 3 })
Kit.Sprite(panel, "Corona", UDim2.fromOffset(30, 21), { Position = UDim2.fromOffset(282, 22), ZIndex = 3 })
local wins = Kit.Text(panel, "0", 22, Kit.Tone.Oro, { Name = "Victorias", Position = UDim2.fromOffset(318, 14), Size = UDim2.fromOffset(66, 36), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })

local BarTone = { Fuerza = Kit.Tone.Rojo, Velocidad = Kit.Tone.Naranja, Stamina = Kit.Tone.Verde, Defensa = Kit.Tone.Azul }
local rows = {}
for index, name in ipairs(Stats.Names) do
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = name, 1
	row.Position, row.Size, row.Parent = UDim2.fromOffset(18, index * 58), UDim2.fromOffset(364, 50), panel
	Kit.Sprite(row, "Stat" .. name, 46)
	local left, right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	Kit.Text(row, string.upper(name), 18, nil, { Name = "Titulo", Position = UDim2.fromOffset(58, 2), Size = UDim2.fromOffset(180, 20), TextXAlignment = left })
	local value = Kit.Text(row, "—", 19, nil, { Name = "Valor", Position = UDim2.fromOffset(184, 1), Size = UDim2.fromOffset(180, 22), TextXAlignment = right, RichText = true })
	local back, fill = Instance.new("Frame"), Instance.new("Frame")
	back.Name, back.Position, back.Size, back.Parent = "Barra", UDim2.fromOffset(60, 29), UDim2.fromOffset(302, 13), row
	rows[name] = { frame = row, value = value, bar = Kit.Bar(back, fill, BarTone[name], { Segments = 10 }) }
end
local notice = Kit.Text(panel, "", 16, Theme.Warning, { Name = "EstadoDatos", Position = UDim2.new(0, 0, 1, 8), Size = UDim2.new(1, 0, 0, 22) })

-- Cada acción de entrenamiento: la fila del stat rebota.
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingState").OnClientEvent:Connect(function(kind, gains)
	if kind ~= "Gain" or type(gains) ~= "table" then return end
	for stat in pairs(gains) do
		if rows[stat] then Kit.Pop(rows[stat].frame, 1.06) end
	end
end)
local open = true
panel.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	open = not open
	for _, row in pairs(rows) do row.frame.Visible = open end
	panel.Size = UDim2.fromOffset(400, open and 300 or 64)
end)

local function refresh()
	local rankName = player:GetAttribute("Rango") or Stats.InitialRank
	rank.Text = string.upper(rankName)
	Kit.SetSkin(badge, RankSkin[rankName] or "BotonNaranja", 0.5)
	wins.Text = Kit.Number(player:GetAttribute("Victorias") or 0)
	local cap = Stats.RankCaps[rankName] or 100
	for name, row in pairs(rows) do
		local value = player:GetAttribute(name)
		row.value.Text = (value and tostring(value) or "—") .. string.format(' <font size="12" color="#AAB6CC">/ %d</font>', cap)
		Kit.SetBar(row.bar, (value or 0) / cap)
		if type(value) == "number" and type(row.last) == "number" and value > row.last then Kit.Pop(row.value, 1.35) end
		row.last = value
	end
	local state = player:GetAttribute("EstadoDatos")
	notice.Visible = state ~= "Listo"
	notice.Text = state == "Error" and "Tu progreso no se está guardando" or "Cargando progreso…"
end
for _, name in ipairs(Stats.Names) do player:GetAttributeChangedSignal(name):Connect(refresh) end
for _, name in ipairs({ "Victorias", "EstadoDatos" }) do player:GetAttributeChangedSignal(name):Connect(refresh) end
player:GetAttributeChangedSignal("Rango"):Connect(function()
	refresh()
	Kit.Pop(badge, 0.7)
end)
refresh()
