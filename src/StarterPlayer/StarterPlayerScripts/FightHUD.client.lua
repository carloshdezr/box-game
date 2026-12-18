-- Fase 4: pantalla de la pelea en el ring (solo visual; todo lo decide FightService).
-- Arriba: vida y energía de los dos, nombre del rival, round y tiempo. En medio: «ROUND 1», «¡PELEA!»,
-- descanso, KO con conteo, contraataque y el resultado. La campana suena al empezar y terminar cada round.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Fight"))
local Theme = require(ReplicatedStorage.Config:WaitForChild("Theme"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Kit.Colors
local player = Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
-- Hay varios rings (etiqueta "Ring"); el HUD sigue al ring donde peleas.
if not workspace:WaitForChild("Ring", 60) then return end
local ring = workspace.Ring
local function myRing()
	for _, candidate in ipairs(CollectionService:GetTagged("Ring")) do
		if candidate:GetAttribute("Jugador") == player.UserId or candidate:GetAttribute("Jugador2") == player.UserId then return candidate end
	end
	return nil
end
-- En PvP (2026-12-13) el segundo jugador ve la pelea desde su lado: «tú» es él y el rival es el jugador A.
local function rivalView(target)
	local second = target:GetAttribute("Jugador2")
	if second == player.UserId then
		local other = Players:GetPlayerByUserId(target:GetAttribute("Jugador") or 0)
		return other and other.Character, target:GetAttribute("NombreJugador") or "Rival", true
	elseif second then
		local other = Players:GetPlayerByUserId(second)
		return other and other.Character, target:GetAttribute("Rival") or "Rival", false
	end
	local fighters = target:FindFirstChild("Peleadores")
	return fighters and fighters:FindFirstChild("Rival"), target:GetAttribute("Rival") or "Rival", false
end

---------------------------------------------------------------- campana (una por ring, se oye cerca de él)
local function setupBell(target)
	local bell = Instance.new("Sound")
	bell.Name, bell.SoundId, bell.Volume = "Campana", Config.Sounds.Bell, 0.8
	bell.RollOffMinDistance, bell.RollOffMaxDistance = 30, 160
	bell.Parent = target:WaitForChild("Lona", 10) or target
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ bell }) end)
		if not bell.IsLoaded then bell.SoundId = Config.Sounds.BellFallback end
	end)
	local lastBell = target:GetAttribute("Campana")
	target:GetAttributeChangedSignal("Campana"):Connect(function()
		local at = target:GetAttribute("Campana")
		if at and at ~= lastBell and workspace:GetServerTimeNow() - at < 1 then bell:Play() end
		lastBell = at
	end)
end
for _, target in ipairs(CollectionService:GetTagged("Ring")) do task.spawn(setupBell, target) end
CollectionService:GetInstanceAddedSignal("Ring"):Connect(setupBell)

---------------------------------------------------------------- interfaz
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FightHUD", false, 8, false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")
local function label(parent, size, position, anchor, text, textSize, color, font)
	local l = Instance.new("TextLabel")
	l.Size, l.Position, l.AnchorPoint = size, position, anchor or Vector2.zero
	l.BackgroundTransparency, l.Text, l.TextSize = 1, text or "", textSize or 16
	l.TextColor3, l.Font = color or Theme.Text, font or Kit.TitleFont
	l.Parent = parent
	Kit.TextStroke(l, UI.Ink, math.clamp(math.floor((textSize or 16) / 12), 1, 4))
	return l
end
local Style=Config.Display
local Figure=require(ReplicatedStorage.CosmeticFigure)
local Ink,Paper,Mint,Red=Style.Ink,Style.Paper,Style.Mint,Style.Red
local U,O=UDim2.fromScale,UDim2.fromOffset
local function rect(parent,name,pos,size,color)
 local f=Instance.new("Frame")
 f.Name,f.Position,f.Size=name,pos,size
 f.BackgroundColor3,f.BorderSizePixel,f.Parent=color,0,parent
 return f
end
local function title(parent,name,pos,size,color,align)
 local l=Instance.new("TextLabel")
 l.Name,l.Text,l.Position,l.Size=name,"",pos,size
 l.Font,l.TextColor3,l.BackgroundTransparency=Enum.Font.GothamBlack,color,1
 l.TextScaled,l.TextXAlignment,l.Parent=true,align or Enum.TextXAlignment.Center,parent
 return l
end
-- Máscara diagonal para las alas y los retratos.
local function slant(frame,angle,cut)
 local mask=Instance.new("UIGradient")
 mask.Rotation=angle
 mask.Transparency=NumberSequence.new({
  NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(cut,1),
  NumberSequenceKeypoint.new(cut+.002,0),NumberSequenceKeypoint.new(1-cut-.002,0),
  NumberSequenceKeypoint.new(1-cut,1),NumberSequenceKeypoint.new(1,1)})
 mask.Parent=frame
end
local top=rect(gui,"Marcador",U(.5,.016),O(1200,104),Ink)
top.BackgroundTransparency=1
top.AnchorPoint=Vector2.new(.5,0)
local scale=Instance.new("UIScale",top)
local function resize()
 local s=gui.AbsoluteSize
 scale.Scale=math.min(s.X/1270,s.Y/632,1.55)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function bar(parent,name,x,y,w,h,tone,left)
 local bg=rect(parent,name,O(x,y),O(w,h),Color3.fromRGB(54,59,78))
 local function layer(key,color)
  local f=rect(bg,key,U(left and 0 or 1,0),U(1,1),color)
  f.AnchorPoint=Vector2.new(left and 0 or 1,0)
  return f
 end
 local trail=name=="Vida" and layer("Estela",Paper)
 local front=layer("Valor",tone)
 if trail then
  rect(front,"Reflejo",U(0,0),U(1,.17),Paper).BackgroundTransparency=.64
  rect(front,"Sombra",U(0,.83),U(1,.17),Ink).BackgroundTransparency=.8
 end
 return {front=front,trail=trail,tone=tone}
end
local function panel(left)
 local tone=left and Mint or Red
 local f=rect(top,left and "Tu" or "Rival",O(left and 0 or 645,4),O(555,90),Ink)
 slant(f,left and 24 or -24,.055)
 local portrait=rect(f,"Esquina",O(left and 7 or 467,0),O(81,90),tone)
 slant(portrait,left and 12 or -12,.14)
 local L,R=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
 local name=title(f,"Nombre",O(left and 96 or 115,5),O(344,22),Paper,left and L or R)
 local percent=title(f,"Porcentaje",O(left and 435 or 23,1),O(94,28),tone,left and R or L)
 local life=bar(f,"Vida",left and 94 or 32,33,429,25,tone,left)
 local x=left and 96 or 247
 local z=left and 314 or 29
 local energy=bar(f,"Energia",x+20,67,185,9,Style.Energy,left)
 local guard=bar(f,"Guardia",z+20,67,185,9,Style.Guard,left)
 Kit.Sprite(f,"StatVelocidad",17,{Position=O(x,63)})
 Kit.Sprite(f,"StatDefensa",17,{Position=O(z,63)})
 local warning=title(f,"Alerta",O(left and 250 or 115,6),O(183,20),Red)
 warning.ZIndex=3
 return {name=name,percent=percent,frame=f,life=life,energy=energy,guard=guard,
  portrait=portrait,left=left,tone=tone,warning=warning}
end
local mine,rival=panel(true),panel(false)
local roundBox=rect(top,"Reloj",O(540,0),O(120,96),Paper)
local roundText=title(roundBox,"Round",O(6,4),O(108,19),Ink)
local clock=title(roundBox,"Tiempo",O(5,21),O(110,41),Ink)
local dots={}
for i=1,4 do
 local d=rect(roundBox,"Punto"..i,O(23+(i-1)*17+(i>2 and 12 or 0),72),O(11,11),Ink)
 Instance.new("UICorner",d).CornerRadius=UDim.new(1,0)
 dots[i]=d
end
local function meter(m,value,max,now)
 if not value or not max or max<=0 then return end
 local ratio=math.clamp(value/max,0,1)
 if ratio~=m.value then
  if m.trail then
   if m.value and ratio<m.value then
    m.trail.BackgroundColor3=Paper
    m.start=now
    m.from=math.max(m.value,m.trail.Size.X.Scale)
   else
    m.start=nil
    m.trail.Size=U(ratio,1)
   end
  end
  m.front.Size=U(ratio,1)
  m.value=ratio
 end
 if m.start then
  local u=math.clamp((now-m.start-Style.TrailHold)/Style.TrailFall,0,1)
  m.trail.Size=U(ratio+(m.from-ratio)*(1-u)^2,1)
  m.trail.BackgroundColor3=Paper:Lerp(Red,u)
  if u>=1 then m.start=nil end
 end
 return ratio
end
local function updatePanel(entry,c,owner,now)
 if not c then return end
 if c~=entry.source then
  if entry.view then entry.view:Destroy() end
  entry.view=Figure.Portrait(entry.portrait,c,not entry.left,true)
  if entry.view then entry.source=c end
  entry.life.value=nil
 end
 local ratio=meter(entry.life,c:GetAttribute("Vida"),c:GetAttribute("VidaMax"),now)
 if ratio then
  local low=ratio>0 and ratio<=Style.LowLife
  local color=low and Red:Lerp(Color3.fromRGB(163,12,40),.5+.5*math.cos(now*2*math.pi/Style.PulseSeconds)) or entry.tone
  entry.life.front.BackgroundColor3=color
  entry.percent.TextColor3=low and Paper or entry.tone
  entry.percent.Text=math.ceil(ratio*100-1e-6).."%"
 end
 meter(entry.energy,owner:GetAttribute("Energia"),owner:GetAttribute("EnergiaMax"),now)
 meter(entry.guard,owner:GetAttribute("Guardia"),owner:GetAttribute("GuardiaMax"),now)
 local lock=owner:GetAttribute("GuardiaBloqueadaHasta") or 0
 entry.warning.Text=c:GetAttribute("Agotado") and "SIN AIRE" or lock>now and string.format("ROTA %.1f",lock-now) or ""
 entry.name.Size=O(entry.warning.Text=="" and 330 or 143,22)
 if not entry.left then entry.name.Position=O(entry.warning.Text=="" and 129 or 316,5) end
end

local tips=rect(gui,"Atajos",U(.025,.91),O(300,31),Ink)
title(tips,"Teclas",U(.04,.2),U(.92,.6),Paper).Text="F   Guardia      ESPACIO + WASD   Esquiva"

-- Letrero grande al centro y aviso corto.
local banner = label(gui, UDim2.fromOffset(900, 100), UDim2.fromScale(0.5, 0.32), Vector2.new(0.5, 0.5), "", 76, Theme.Accent)
Kit.TextStroke(banner, UI.Ink, 5)
Kit.AutoScale(banner)
local sub = label(gui, UDim2.fromOffset(700, 36), UDim2.fromScale(0.5, 0.41), Vector2.new(0.5, 0.5), "", 28, Theme.Text)
Kit.AutoScale(sub)
local flash = label(gui, UDim2.fromOffset(560, 50), UDim2.fromScale(0.5, 0.58), Vector2.new(0.5, 0.5), "", 40, UI.Orange)
flash.TextTransparency = 1
Kit.TextStroke(flash, UI.Ink, 3)
Kit.AutoScale(flash)

-- Resultado.
local result = Instance.new("Frame")
result.Name, result.Size, result.AnchorPoint, result.Position = "Resultado", UDim2.fromOffset(500, 250), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
result.Visible, result.Parent = false, gui
Kit.Skin(result, "MarcoOro", { Cut = 24, Glow = 0.8 })
Kit.AutoScale(result, 1.15)
local resultTitle = label(result, UDim2.new(1, 0, 0, 60), UDim2.fromOffset(0, 22), nil, "", 50, Theme.Accent)
local resultMethod = label(result, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 88), nil, "", 22, Theme.Text)
local resultDamage = label(result, UDim2.new(1, -24, 0, 48), UDim2.fromOffset(12, 126), nil, "", 17, Theme.Text, Kit.BodyFont)
resultDamage.TextWrapped = true
local resultBack = label(result, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 200), nil, "Regresas a tu esquina con la vida llena", 15, UI.Muted, Kit.BodyFont)

-- Rebote cada vez que cambia el letrero grande.
local lastBanner = ""
local function bannerPop()
	if banner.Text ~= lastBanner then
		lastBanner = banner.Text
		if banner.Text ~= "" then Kit.Pop(banner, 1.6) end
	end
end
local lastLife = {}
local function shakePanel(entry, key, value)
	if lastLife[key] and value < lastLife[key] - 0.001 then
		local frame = entry.frame
		entry.base = entry.base or frame.Position
		local base = entry.base
		task.spawn(function()
			for i = 1, 4 do
				frame.Position = base + UDim2.fromOffset((i % 2 == 0 and -1 or 1) * (5 - i), 0)
				task.wait(0.03)
			end
			frame.Position = base
		end)
	end
	lastLife[key] = value
end

local function showFlash(text)
	flash.Text, flash.TextTransparency = text, 0
	Kit.Pop(flash, 0.5)
	TweenService:Create(flash, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
end

---------------------------------------------------------------- pelea limpia
-- Durante la pelea se esconden (solo en esta pantalla) los letreros grandes y banderines que se ven desde
-- el ring, para que solo queden el ring, el rival y el HUD. Al terminar vuelven como estaban.
local SignNames = { LetreroRing = true, ZonaBox = true, ZonaFondo = true, Entrada = true, Descanso = true,
	Letrero = true, PataLetrero = true, Marcador = true, Estandarte = true, LuzEstado = true }
local hiddenParts, hiddenGuis = {}, {}
local function setSignsHidden(hide)
	if hide then
		local roots = CollectionService:GetTagged("Ring")
		table.insert(roots, workspace:FindFirstChild("GymFromRepo"))
		for _, root in ipairs(roots) do
			for _, item in ipairs(root and root:GetDescendants() or {}) do
				if item:IsA("BasePart") and SignNames[item.Name] and not hiddenParts[item] then
					hiddenParts[item] = item.Transparency
					item.Transparency = 1
					for _, child in ipairs(item:GetChildren()) do
						if child:IsA("SurfaceGui") and child.Enabled then
							child.Enabled = false
							table.insert(hiddenGuis, child)
						end
					end
				end
			end
		end
	else
		for item, transparency in pairs(hiddenParts) do
			if item.Parent then item.Transparency = transparency end
		end
		for _, child in ipairs(hiddenGuis) do
			if child.Parent then child.Enabled = true end
		end
		hiddenParts, hiddenGuis = {}, {}
	end
end

---------------------------------------------------------------- ciclo
local lastState, fightStart, lastCounter = nil, nil, nil
RunService.RenderStepped:Connect(function()
	ring = myRing() or ring
	local state = ring:GetAttribute("Estado")
	local fighting = (ring:GetAttribute("Jugador") == player.UserId or ring:GetAttribute("Jugador2") == player.UserId) and state ~= "Libre"
	if gui.Enabled ~= fighting then
		-- Durante la pelea se esconde el panel de stats para que no tape las barras.
		local stats = player.PlayerGui:FindFirstChild("StatsHUD")
		if stats then stats.Enabled = not fighting end
		setSignsHidden(fighting)
		if not fighting then
   for _,entry in {mine,rival} do
    if entry.view then entry.view:Destroy() end
    entry.source,entry.view=nil,nil
   end
   result.Visible=false
  end
	end
	gui.Enabled = fighting
	top.Visible = not player:GetAttribute("IntroCamera")
	if not fighting then lastState, lastLife = nil, {} return end
	local now = workspace:GetServerTimeNow()
	local character = player.Character
	local npc, rivalName, flipped = rivalView(ring)
 tips.Visible=state=="Round" and not game:GetService("UserInputService").TouchEnabled
 mine.name.Text=Kit.Upper(player.DisplayName)
 rival.name.Text=Kit.Upper(rivalName)
 updatePanel(mine,character,player,now)
 if character then shakePanel(mine,"mine",character:GetAttribute("Vida") or 0) end
 if npc then
  updatePanel(rival,npc,Players:GetPlayerFromCharacter(npc) or npc,now)
  shakePanel(rival,"rival",npc:GetAttribute("Vida") or 0)
 end
 local round,rounds=ring:GetAttribute("Round") or 1,ring:GetAttribute("Rounds") or Config.Rounds
 roundText.Text=string.format("R%d / %d",round,rounds)
 for i,d in dots do
  local left=i<=2
  local points=ring:GetAttribute(left~= (flipped==true) and "PuntosJugador" or "PuntosRival") or 0
  d.BackgroundColor3=(i-1)%2<points and (left and Mint or Red) or Ink
 end
	local ends = ring:GetAttribute("Fin")
	local left = ends and math.max(0, math.ceil(ends - now)) or 0
	clock.Text = state == "Round" and string.format("%d:%02d", math.floor(left / 60), left % 60) or "—"
	-- Letrero central según el momento de la pelea
	if state ~= lastState then
		if state == "Round" then fightStart = now end
		lastState = state
	end
	-- Mientras el ganador festeja (cámara encima de él), solo el letrero de arriba; luego el panel.
	local celebrating = state == "Resultado" and now < (ring:GetAttribute("FestejoHasta") or 0)
	local showResult = state == "Resultado" and not celebrating
	if showResult and not result.Visible then Kit.Pop(result, 0.5) end
	result.Visible = showResult
	-- En el festejo el letrero va abajo, para no tapar al que gana.
	banner.Position = UDim2.fromScale(0.5, celebrating and 0.86 or 0.32)
	if state == "Presentacion" then
		banner.Text, sub.Text = "", ""
	elseif state == "Descanso" then
		banner.Text, sub.Text = "DESCANSO", string.format("Round %d en %d s · a tu esquina", round, left)
	elseif state == "Round" then
		local elapsed = fightStart and now - fightStart or 99
		banner.Text = elapsed < 1.2 and ("ROUND " .. round .. " · ¡PELEA!") or ""
		sub.Text = elapsed < 1.2 and ("Round " .. round) or ""
	elseif state == "KO" then
		local count = ring:GetAttribute("Conteo")
		banner.Text = count and tostring(count) or "KO"
		local mineKO = character and character:GetAttribute("KO")
		sub.Text = mineKO and "¡Estás en la lona!" or "¡KO! El rival está en la lona"
	elseif state == "Resultado" then
		local w = ring:GetAttribute("Ganador")
		if flipped then w = w == "Jugador" and "Rival" or w == "Rival" and "Jugador" or w end
		banner.Text = celebrating and (w == "Jugador" and "¡GANASTE!" or w == "Rival" and "PERDISTE" or "") or ""
		sub.Text = ""
		local winner = w
		resultTitle.Text = winner == "Jugador" and "¡GANASTE!" or winner == "Rival" and "PERDISTE" or "EMPATE"
		Kit.SetSkin(result, winner == "Rival" and "MarcoMitico" or "MarcoOro", 0.8)
		resultTitle.TextColor3 = winner == "Jugador" and Kit.Tone.Oro or winner == "Rival" and UI.Red or Theme.Text
		resultMethod.Text = "por " .. (ring:GetAttribute("Metodo") == "KO" and "KO" or "decisión")
		resultDamage.Text = string.format("Daño que hiciste: %d · daño que recibiste: %d%s",
			ring:GetAttribute(flipped and "DanoRival" or "DanoJugador") or 0, ring:GetAttribute(flipped and "DanoJugador" or "DanoRival") or 0,
			winner == "Rival" and "\nPerder no quita stats: ¡entrena y vuelve!" or "")
	end
	bannerPop()
	-- Contraataque (esquive a tiempo + golpe que conecta).
	local counter = character and character:GetAttribute("Contraataque")
	if counter and counter ~= lastCounter then
		lastCounter = counter
		if now - counter < 1 then showFlash("¡CONTRAATAQUE!") end
	end
end)
