-- Transición visual por zona; música, público y equipo de entrenamiento.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gym = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Gym"))
local Config = Gym.Ambience
local Musica = require(ReplicatedStorage.Config:WaitForChild("Musica"))
local player = Players.LocalPlayer

-- Luz cálida (ColorCorrection propio de este cliente).
local tint = Lighting:FindFirstChild("AmbienteBox") or Instance.new("ColorCorrectionEffect")
tint.Name, tint.TintColor, tint.Brightness, tint.Contrast = "AmbienteBox", Color3.new(1, 1, 1), 0, 0
tint.Parent = Lighting

-- Transición suave al entrar/salir de la zona de box.
local fade = TweenInfo.new(Config.FadeSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local inside = nil
local function update()
	local now = player:GetAttribute("Zona") == Gym.CombatZone
	if now == inside then return end
	inside = now
	TweenService:Create(tint, fade, {
		TintColor = now and Config.WarmTint or Color3.new(1, 1, 1),
		Brightness = now and Config.WarmBrightness or 0,
		Contrast = now and Config.WarmContrast or 0,
	}):Play()
end
player:GetAttributeChangedSignal("Zona"):Connect(update)
update()

-- El personaje automático de Roblox también trae pasos, saltos y aterrizajes.
local muted={Running=true,Jumping=true,Landing=true,Climbing=true,FreeFalling=true,Swimming=true,Splash=true,Died=true}
local function watchCharacter(character)
 local function mute(sound)
  if (sound:IsA("Sound") or sound:IsA("AudioPlayer")) and muted[sound.Name] then
   sound.Volume=0
   sound:GetPropertyChangedSignal("Volume"):Connect(function() if sound.Volume~=0 then sound.Volume=0 end end)
  end
 end
 for _,child in character:GetDescendants() do mute(child) end
 character.DescendantAdded:Connect(mute)
end
local function watchPlayer(p)
 p.CharacterAdded:Connect(watchCharacter)
 if p.Character then watchCharacter(p.Character) end
end
for _,p in Players:GetPlayers() do watchPlayer(p) end
Players.PlayerAdded:Connect(watchPlayer)

-- Canales locales. La mezcla del jugador no altera los sonidos de los demás.
local soundService = game:GetService("SoundService")
local pg = player:WaitForChild("PlayerGui")
local function channel(name, volume)
	local group = Instance.new("SoundGroup")
	group.Name, group.Volume, group.Parent = name, volume, soundService
	return group
end
local music, effects = channel("Musica",(Musica.MusicaPorDefecto/100)^Musica.Curva), channel("Efectos",(Musica.EfectosPorDefecto/100)^Musica.Curva)
-- Todo sonido sin canal va a Efectos (golpes, campana, cajas, aparatos, público): así ninguno se salta el ajuste.
local function route(obj)
	if obj:IsA("Sound") and not obj.SoundGroup then obj.SoundGroup = effects end
end
for _, root in {workspace, pg, soundService, game:GetService("ReplicatedStorage")} do
	root.DescendantAdded:Connect(route)
	for _, obj in root:GetDescendants() do route(obj) end
end
local function track(name,id,group,looped)
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.SoundGroup = name,"rbxassetid://"..id,group
	s.Volume, s.Looped, s.Parent = 0, looped == true, soundService
	return s
end
local lobbyPick = Musica.LobbyElegida
local lobby = track("Lobby",Musica.Lobby[lobbyPick].Id,music,true)
local fight = track("Pelea",Musica.Pelea.Id,music,true)
local crowd = track("Gradas",9114012248,effects,true)
local bag = track("Costales",9117969420,effects)
local metal = track("Pesas",9116541944,effects)
local oh = track("Reaccion",9114013034,effects)
local cheer = track("Ovacion",9112766176,effects)
local targets = {}
local function mix(s, volume, duration)
	if targets[s] == volume then return end
	targets[s] = volume
	if volume > 0 and not s.IsPlaying then s:Play() end
	local tween = TweenService:Create(s,TweenInfo.new(duration or 1.25),{Volume=volume})
	tween.Completed:Once(function()
		if targets[s] == 0 and s.Volume < .001 then s:Stop() end
	end)
	tween:Play()
end
local function burst(s,volume,duration)
	if s.IsPlaying then return end
	targets[s],s.Volume,s.TimePosition = volume,volume,0
	s:Play()
	task.delay(duration,function() mix(s,0,.32) end)
end
local react = Instance.new("BindableEvent")
react.Name, react.Parent = "ReaccionPublico",soundService
react.Event:Connect(function(point)
	local root = player.Character and player.Character.PrimaryPart
	if root and point and (point-root.Position).Magnitude < 33 and targets[crowd] and targets[crowd]>0 then
		burst(oh,.32,.85)
	end
end)

local Kit = require(ReplicatedStorage.UIKit)
local remote = ReplicatedStorage.Remotes:WaitForChild("AjustarAudio")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Parent = "Ajustes",false,9,pg
local function button(parent,name,x,y,label)
	local b = Instance.new("TextButton")
	b.Name, b.Size, b.Position = name,UDim2.fromOffset(44,44),UDim2.fromOffset(x,y)
	b.Text, b.TextSize, b.Parent = label,25,parent
	Kit.Button(b,label=="×" and "Rojo" or "Azul",{Cut=9,Round=true})
	if Kit.HasBadges and label ~= "" then
		b.Text = ""
		Kit.Sprite(b,label=="×" and "Equis" or label=="+" and "Mas" or "Menos",27,{Position=UDim2.fromOffset(8,8),ZIndex=4})
	end
	return b
end
local gear = button(gui,"Audio",0,0,"")
gear.Position, gear.AnchorPoint = UDim2.new(.33,0,0,10),Vector2.new(.5,0)
local icon = Kit.Sprite(gear,"Engrane",30,{Position=UDim2.fromOffset(7,7),ZIndex=4})
local modal = Instance.new("ScreenGui")
modal.Name, modal.ResetOnSpawn, modal.DisplayOrder, modal.Parent = "Mezclador",false,30,pg
local panel = Instance.new("Frame")
panel.Name, panel.AnchorPoint, panel.Position = "Volumen",Vector2.new(.5,.5),UDim2.fromScale(.5,.5)
panel.Size, panel.Visible, panel.Parent = UDim2.fromOffset(336,392),false,modal
Kit.WatchWindow(panel)
Kit.Skin(panel,"VidrioOro",{Cut=16})
Kit.Caption(Kit.Text(panel,"AJUSTES",23,Kit.Tone.Oro,{Position=UDim2.fromOffset(20,12),Size=UDim2.fromOffset(290,38)}),UDim2.fromScale(.59,1))
gear.Activated:Connect(function() panel.Visible = not panel.Visible end)
button(panel,"Cerrar",276,10,"×").Activated:Connect(function() panel.Visible=false end)
local scale = Instance.new("UIScale",panel)
local function fit()
	local size = modal.AbsoluteSize
	scale.Scale = math.min(1,size.X/356,size.Y/408)
end
modal:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local revision = 0
-- El porcentaje que ve el jugador (la ganancia real del canal va en curva).
local function percentOf(group) return math.round(100*group.Volume^(1/Musica.Curva)) end
for i, group in {music,effects} do
	local y = 63+(i-1)*65
	local attr = "Vol"..group.Name
	Kit.Text(panel,i==1 and "MÚSICA" or "EFECTOS",19,nil,{Position=UDim2.fromOffset(10,y),Size=UDim2.fromOffset(109,44)})
	local number = Kit.Text(panel,"",20,nil,{Position=UDim2.fromOffset(181,y),Size=UDim2.fromOffset(84,44)})
	local function set(value)
		group.Volume = (value/100)^Musica.Curva -- curva: 10 % se oye bajito de verdad, 0 % es silencio
		number.Text = value.."%"
		if group == effects then player:SetAttribute("MezclaFX",value) end -- en %; PresentationAudio aplica la misma curva
	end
	local function percent() return percentOf(group) end
	local function read() set(player:GetAttribute(attr) or (group == music and Musica.MusicaPorDefecto or Musica.EfectosPorDefecto)) end
	read()
	player:GetAttributeChangedSignal(attr):Connect(read)
	for _, sign in {-1,1} do
		local b = button(panel,group.Name..sign,sign<0 and 132 or 270,y,sign<0 and "−" or "+")
		b.Activated:Connect(function()
			set(math.clamp(percent()+sign*10,0,100))
			revision += 1
			local rev = revision
			task.delay(.18,function()
				if revision==rev then remote:FireServer(percentOf(music),percentOf(effects),player:GetAttribute("CamaraFija") == true) end
			end)
		end)
	end
end
-- 2026-12-21 · Cámara fija en pelea: Sí/No (se guarda con el audio; No por defecto).
local function sendSettings()
	remote:FireServer(percentOf(music),percentOf(effects),player:GetAttribute("CamaraFija") == true)
end
do
	local y = 193
	Kit.Text(panel,"CÁMARA FIJA\nEN PELEA",15,nil,{Position=UDim2.fromOffset(10,y-4),Size=UDim2.fromOffset(160,52),TextXAlignment=Enum.TextXAlignment.Left})
	local toggle = Instance.new("TextButton")
	toggle.Name, toggle.Size, toggle.Position, toggle.Text, toggle.Parent = "CamaraFija",UDim2.fromOffset(120,44),UDim2.fromOffset(194,y),"",panel
	toggle.TextSize = 20
	Kit.Button(toggle,"Verde",{Cut=9})
	local function paint()
		local on = player:GetAttribute("CamaraFija") == true
		toggle.Text = on and "SÍ" or "NO"
		Kit.Skin(toggle,on and "BotonVerde" or "BotonRojo",{Cut=9})
	end
	paint()
	player:GetAttributeChangedSignal("CamaraFija"):Connect(paint)
	toggle.Activated:Connect(function()
		player:SetAttribute("CamaraFija", player:GetAttribute("CamaraFija") ~= true)
		paint()
		sendSettings()
	end)
end
-- 2026-12-21 · Música del lobby a prueba: cambia de pista al momento (solo en esta sesión) para elegir una.
do
	local y = 253
	Kit.Text(panel,"MÚSICA\nLOBBY",15,nil,{Position=UDim2.fromOffset(10,y-4),Size=UDim2.fromOffset(100,52),TextXAlignment=Enum.TextXAlignment.Left})
	local pick = Instance.new("TextButton")
	pick.Name, pick.Size, pick.Position, pick.Text, pick.Parent = "MusicaLobby",UDim2.fromOffset(206,44),UDim2.fromOffset(108,y),"",panel
	pick.TextSize, pick.TextScaled = 14, true
	Kit.Button(pick,"Azul",{Cut=9})
	local function paint() pick.Text = Musica.Lobby[lobbyPick].Nombre.."  ▶" end
	paint()
	pick.Activated:Connect(function()
		lobbyPick = lobbyPick % #Musica.Lobby + 1
		lobby.SoundId, lobby.TimePosition = "rbxassetid://"..Musica.Lobby[lobbyPick].Id, 0
		targets[lobby] = nil -- que el mezclador tome el volumen propio de la nueva pista
		if targets[lobby] and targets[lobby] > 0 then lobby:Play() end
		paint()
	end)
end
-- 2027-01-02 · CÓDIGOS: abre el cuadro para canjear códigos (Comunidad.client).
do
	local y = 313
	Kit.Text(panel,"CÓDIGOS",19,nil,{Position=UDim2.fromOffset(10,y),Size=UDim2.fromOffset(120,44),TextXAlignment=Enum.TextXAlignment.Left})
	local codes = Instance.new("TextButton")
	codes.Name, codes.Size, codes.Position, codes.Text, codes.Parent = "Codigos",UDim2.fromOffset(176,44),UDim2.fromOffset(138,y),"CANJEAR",panel
	codes.TextSize = 18
	Kit.Button(codes,"Morado",{Cut=9})
	codes.Activated:Connect(function()
		local hud = pg:FindFirstChild("ComunidadHUD")
		local open = hud and hud:FindFirstChild("AbrirCodigos")
		if open then panel.Visible = false open:Fire() end
	end)
end
local nextGym, wasKO = 0,false
while gui.Parent do
	local char = player.Character
	local fighting = char and char:GetAttribute("EnPelea")
	local gym = player:GetAttribute("Area")=="Gym"
	local rings = not gym and (fighting or player:GetAttribute("Zona")==Gym.CombatZone)
	gear.Visible = not panel.Visible and char ~= nil and not fighting and not player:GetAttribute("Aparato")
	if fighting or player:GetAttribute("Aparato") then panel.Visible=false end
	gear.Text = icon.IsLoaded and "" or "♫"
	mix(lobby,fighting and 0 or Musica.Lobby[lobbyPick].Volumen)
	mix(fight,fighting and Musica.Pelea.Volumen or 0)
	mix(crowd,rings and .19 or 0)
	if gym and os.clock() >= nextGym then
		burst(math.random()<.7 and bag or metal,.19,1.55)
		nextGym = os.clock()+math.random(3,6)
	elseif not gym then mix(bag,0,.3) mix(metal,0,.3) end
	local ko = false
	if rings and char and char.PrimaryPart then
		for _,ring in game:GetService("CollectionService"):GetTagged("Ring") do
			if ring:GetAttribute("Estado")=="KO" and (ring:GetAttribute("Jugador")==player.UserId
				or ring:GetAttribute("Jugador2")==player.UserId or (ring:IsA("Model") and (ring:GetPivot().Position-char.PrimaryPart.Position).Magnitude<34)) then ko=true break end
		end
	end
	if ko and not wasKO then burst(cheer,.5,4) end
	wasKO = ko
	task.wait(.15)
end
