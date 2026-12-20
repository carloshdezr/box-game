-- Presentación VS observando el estado autoritativo del ring; solo visual.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Tags=game:GetService("CollectionService")
local Tween=game:GetService("TweenService")
local Kit=require(RS.UIKit)
local Audio=require(RS.PresentationAudio)
local Settings=require(RS.Config.Presentation).VS
local Intro=require(RS.Config.Fight).Intro
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui") gui.Name="FightIntro" gui.ResetOnSpawn=false gui.DisplayOrder=39 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
local Figure=require(RS.CosmeticFigure)
-- 2026-12-19: las tarjetas muestran el avatar real de Roblox de cada jugador (Beto, el suyo).
local Avatar=require(RS.AvatarRetrato)
Avatar.Preload(player.UserId)
local U=UDim2.fromScale
local C=Color3.fromRGB
local gold,white,ink=C(255,213,34),C(254,253,255),C(13,16,29)
-- 2026-12-19: el VS va en la zona segura del dispositivo (en celular el encabezado, «SPARRING» y SALTAR INTRO
-- quedaban bajo la muesca); el fondo oscuro se estira más allá para cubrir toda la pantalla.
gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
local blur=Instance.new("BlurEffect")
blur.Name,blur.Size,blur.Enabled,blur.Parent="FondoVS",17,false,script
local function box(parent,x,y,w,h,color,alpha)
 local o=Instance.new("Frame")
 o.Position,o.Size,o.BackgroundColor3,o.BackgroundTransparency=U(x,y),U(w,h),color,alpha or 0
 o.BorderSizePixel,o.Parent=0,parent
 return o
end
local function edge(f)
 Kit.Corner(f,UDim.new(.085,0))
 Kit.Stroke(f,C(180,195,220),1.4,.12)
end
local function text(parent,value,pos,size,color)
 local l=Instance.new("TextLabel")
 l.BackgroundTransparency=1
 l.Text,l.Position,l.Size,l.TextScaled=value,pos,size,true
 l.FontFace=Font.new(Font.fromEnum(Enum.Font.GothamBlack).Family,Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
 l.TextColor3,l.ZIndex,l.Parent=color or white,5,parent
 Kit.TextStroke(l,ink,1.7)
 return l
end
local function stripes(parent,x,y,w,h)
 for i=0,1 do box(parent,x+w*(.12+i*.5),y,w*.29,h,gold).Rotation=26 end
end
local shade=box(gui,0,0,1,1,ink,1)
local cover=box(shade,0,0,1,1,ink,.47)
cover.Name,cover.ZIndex,cover.Position,cover.Size="Fondo",0,UDim2.new(0,-300,0,-300),UDim2.new(1,600,1,600)
local cards={}
for i=1,2 do
 local left=i==1
 local tone=left and C(32,96,255) or C(251,41,68)
 local tint=box(shade,left and 0 or .5,0,.5,1,tone)
 local fade=Instance.new("UIGradient",tint)
 fade.Rotation=left and 0 or 180
 fade.Transparency=NumberSequence.new(.34,1)
end
local split=box(shade,.45,-.3,.1,1.6,ink,.07)
split.Rotation=20
local ringTitle=box(shade,.344,.012,.312,.075,ink,.16)
edge(ringTitle)
stripes(ringTitle,.065,.235,.079,.53)
local heading=text(ringTitle,"",U(.18,.12),U(.78,.76))
for i=1,2 do
 local left=i==1
 local tone=left and C(32,96,255) or C(251,41,68)
 box(shade,left and .16 or .68,.048,.16,.0025,white,.38)
 local frame=box(shade,0,0,.47,1,ink,1)
 frame.AnchorPoint=Vector2.new(.5,.5)
 -- 2026-12-19: el retrato llega justo arriba de la tarjeta para que se vea de pies a cabeza.
 local image=box(frame,0,.015,1,.77,ink,1)
 local card=box(frame,.088,.777,.824,.205,ink,.02)
 edge(card)
 local bar=box(card,.012,0,.976,.08,tone)
 Kit.Gradient(bar,tone:Lerp(white,.5),tone,90)
 stripes(card,.065,.207,.071,.195)
 box(card,.04,.59,.92,.012,white,.35)
 box(card,.64,.19,.003,.29,white,.45)
 local name=text(card,"",U(.165,.128),U(.453,.37))
 name.TextXAlignment=Enum.TextXAlignment.Left
 local rank=text(card,"",U(.66,.205),U(.315,.245))
 local stats=text(card,"",U(.03,.665),U(.94,.25))
 stats.Font=Enum.Font.GothamBold
 -- Retrato de reserva mientras carga el avatar (o si no carga): la miniatura oficial.
 local thumb=Instance.new("ImageLabel")
 thumb.Name,thumb.BackgroundTransparency,thumb.Size,thumb.ScaleType,thumb.Visible="Reserva",1,U(1,1),Enum.ScaleType.Fit,false
 thumb.Parent=image
 cards[i]={frame=frame,image=image,name=name,rank=rank,stats=stats,thumb=thumb}
end
local vs=box(shade,.5,.455,.16,.28,ink,1)
vs.AnchorPoint=Vector2.new(.5,.5)
local word=text(vs,"VS",U(.5,.5),UDim2.fromOffset(136,110))
word.AnchorPoint=Vector2.new(.5,.5)
word.TextScaled,word.TextSize=false,100
word.FontFace=Font.new(Font.fromEnum(Enum.Font.Oswald).Family,Enum.FontWeight.Bold,Enum.FontStyle.Italic)
local zoom=Instance.new("UIScale",word)
local function sizeVS()
 zoom.Scale=math.min(gui.AbsoluteSize.X/665,gui.AbsoluteSize.Y/345)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeVS)
sizeVS()
stripes(vs,.39,.995,.224,.21)
text(shade,"EMPIEZA EN",U(.426,.797),U(.148,.046))
local count=text(shade,"3",U(.455,.85),U(.09,.13))
stripes(shade,.442,.89,.022,.03)
stripes(shade,.536,.89,.022,.03)
local viewport,playerViewport
local function stats(p)
 if not p then return "Rival de práctica" end
 local wins=p:GetAttribute("Victorias") or 0
 return string.format("%d %s   •   Racha %d",wins,wins==1 and "victoria" or "victorias",p:GetAttribute("RachaVictorias") or 0)
end
-- PvP (2026-12-13): el rival es el otro jugador; el segundo jugador ve al primero como rival.
local function rivalOf(ring)
 local second=ring:GetAttribute("Jugador2")
 if second then
  local otherId=second==player.UserId and ring:GetAttribute("Jugador") or second
  local other=game:GetService("Players"):GetPlayerByUserId(otherId or 0)
  local name=second==player.UserId and ring:GetAttribute("NombreJugador") or ring:GetAttribute("Rival")
  return other and other.Character,name or "Rival",other and (other:GetAttribute("Rango") or "Novato"),other and other.UserId
 end
 local fighters=ring:FindFirstChild("Peleadores")
 local best=fighters and fighters:FindFirstChild("Rival")
 return best,ring:GetAttribute("Rival") or "Rival",best and best:GetAttribute("Rango") or "SPARRING"
end
-- Avatar real si es un jugador; si aún carga, su miniatura; Beto usa su modelo del ring.
local function portrait(card,character,userId,red)
 if userId then
  local model=Avatar.Ready(userId)
  if not model then
   Avatar.Preload(userId)
   card.thumb.Image=Avatar.Thumb(userId,"Avatar") card.thumb.Visible=true
   return nil
  end
  local view=Figure.Corner(card.image,model,red,{Avatar=true})
  card.thumb.Visible=view==nil
  return view
 end
 card.thumb.Visible=false
 return Figure.Corner(card.image,character,red)
end
local function rivalPortrait(ring)
 playerViewport=playerViewport or portrait(cards[1],player.Character,player.UserId,false)
 local best,_,rank,rivalId=rivalOf(ring)
 viewport=viewport or portrait(cards[2],best,rivalId,true)
 cards[2].rank.Text=Kit.Upper(rank or "SPARRING")
 cards[2].stats.Text=stats(best and Players:GetPlayerFromCharacter(best))
end
local banner=text(gui,"",UDim2.fromScale(.1,.84),UDim2.fromScale(.8,.1),Kit.Colors.Gold)
local skip=Instance.new("TextButton") skip.Name="SaltarIntro" skip.Text="SALTAR INTRO" skip.AnchorPoint=Vector2.new(1,1) skip.Position=UDim2.new(1,-18,1,-16) skip.Size=UDim2.fromOffset(158,44) skip.TextSize=16 skip.Parent=gui Kit.Button(skip,"Azul") Kit.AutoScale(skip,1.1)
skip.Activated:Connect(function() RS.Remotes.SaltarIntro:FireServer() end)
-- Calentar las imágenes y el sonido del VS fuera del primer cuadro de pelea.
task.spawn(function()
 local provider=game:GetService("ContentProvider")
 local introSound=Instance.new("Sound")
 introSound.SoundId="rbxassetid://"..require(RS.Config.Presentation).Audio.Intro[1]
 local list={gui,introSound}
 for _,id in require(RS.Config.Boxer).AnimationIds do
  if type(id)=="number" and id>0 then
   local clip=Instance.new("Animation")
   clip.AnimationId="rbxassetid://"..id
   table.insert(list,clip)
  end
 end
 pcall(provider.PreloadAsync,provider,list)
 for i=2,#list do list[i]:Destroy() end
end)
local current
local shownAt
local oldType
Run:BindToRenderStep("IntroPelea",Enum.RenderPriority.Camera.Value+30,function()
 local ring
 for _,r in Tags:GetTagged("Ring") do if (r:GetAttribute("Jugador")==player.UserId or r:GetAttribute("Jugador2")==player.UserId) and r:GetAttribute("Estado")=="Presentacion" then ring=r break end end
 -- 2026-12-19: sin presentación la pantalla siempre se apaga. La pantalla de resultado esconde las demás y al cerrar
 -- las vuelve a prender; si la pelea siguiente (revancha) ya había empezado, el «ROUND 1» quedaba en el lobby.
 if not ring and gui.Enabled and ring==current then gui.Enabled=false end
 if ring~=current then
  current=ring gui.Enabled=ring~=nil
  shownAt=workspace:GetServerTimeNow()
  if ring then player:SetAttribute("IntroCamera",true) oldType=workspace.CurrentCamera.CameraType else player:SetAttribute("IntroCamera",nil) if oldType then
    local cam=workspace.CurrentCamera
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root and game:GetService("UserInputService").TouchEnabled then
     -- En móvil no se ejecuta FightCamera. Al salir del VS devolver la vista detrás del jugador.
     cam.CameraSubject=player.Character:FindFirstChildOfClass("Humanoid")
     cam.CFrame=CFrame.lookAt(root.Position-root.CFrame.LookVector*8+Vector3.yAxis*3,root.Position+root.CFrame.LookVector*4)
     cam.Focus=CFrame.new(root.Position)
    end
    cam.CameraType=oldType
    oldType=nil
   end end
  if ring then
   cards[1].name.Text=player.DisplayName cards[1].rank.Text=Kit.Upper(player:GetAttribute("Rango") or "Novato")
   heading.Text=string.format("RING %d   /   %d ROUNDS",ring:GetAttribute("Numero") or 1,ring:GetAttribute("Rounds") or require(RS.Config.Fight).Rounds)
   cards[1].stats.Text=stats(player)
   cards[2].name.Text=(select(2,rivalOf(ring))):gsub(" «.*»","") rivalPortrait(ring)
   for i,c in cards do c.frame.Position=UDim2.fromScale(i==1 and -.25 or 1.25,.5) Tween:Create(c.frame,TweenInfo.new(Settings.SlideSeconds,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromScale(i==1 and .212 or .788,.5)}):Play() end
   Kit.Pop(vs,2.2) Audio.Play("Intro")
  else
   blur.Enabled=false
   if viewport then viewport:Destroy() viewport=nil end
   if playerViewport then playerViewport:Destroy() playerViewport=nil end
  end
 end
 if ring then
  local elapsed=workspace:GetServerTimeNow()-(ring:GetAttribute("IntroInicio") or workspace:GetServerTimeNow())
  -- Si la réplica llegó tarde, recortar solo la primera pose y nunca extender el round.
  shade.Visible=elapsed<Intro.VSSeconds or workspace:GetServerTimeNow()-shownAt<1.25
  if shade.Visible and (not viewport or not playerViewport) then
   local other=rivalOf(ring)
   if other and other:FindFirstChild("Head") and player.Character then rivalPortrait(ring)
   elseif select(4,rivalOf(ring)) then rivalPortrait(ring) end
  end
  skip.Visible=player:GetAttribute("IntroVista")==true
  banner.Text=""
  local index=math.floor((elapsed-Intro.VSSeconds)/Intro.PoseSeconds)+1
  -- El servidor hace posar primero al jugador A y luego al B: el segundo jugador ve primero a su rival.
  local mineFirst=ring:GetAttribute("Jugador2")~=player.UserId
  local showMe=(index==1)==mineFirst
  local c=(index==1 or index==2) and (showMe and player.Character or rivalOf(ring)) or nil
  blur.Enabled=shade.Visible
  if shade.Visible then
   skip.Position=UDim2.new(1,-16,0,58)
   count.Text=tostring(math.clamp(math.ceil(3*(1-elapsed/Intro.VSSeconds)),1,3))
   local center=player.Character and player.Character:GetAttribute("RingCentro")
   if center then
    local cam=workspace.CurrentCamera
    blur.Parent=cam
    cam.CameraType=Enum.CameraType.Scriptable
    cam.CFrame=CFrame.lookAt(center+Vector3.new(0,2,-7),center+Vector3.new(0,2,-14))
    cam.Focus=CFrame.new(center)
   end
   return
  end
  skip.Position=UDim2.new(1,-18,1,-16)
  if index==1 or index==2 then
   local root=c and c:FindFirstChild("HumanoidRootPart")
   if root then
    player:SetAttribute("IntroCamera",true)
    local camera=workspace.CurrentCamera
    camera.CameraType=Enum.CameraType.Scriptable
    local focus=root.Position+Vector3.new(0,Intro.CameraHeight,0)
    local t=(elapsed-Intro.VSSeconds-(index-1)*Intro.PoseSeconds)/Intro.PoseSeconds
    camera.CFrame=CFrame.lookAt(focus+root.CFrame.LookVector*Intro.CameraDistance+root.CFrame.RightVector*(Intro.CameraSide*(1-t*2)),focus)
    camera.Focus=CFrame.new(focus)
    banner.Text=showMe and player.DisplayName or select(2,rivalOf(ring))
   end
  elseif elapsed>=Intro.VSSeconds+2*Intro.PoseSeconds then banner.Text="ROUND 1 · ¡PELEA!"
  end
 end
end)
