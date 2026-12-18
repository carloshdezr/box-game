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
local shade=Instance.new("Frame") shade.Size=UDim2.fromScale(1,1) shade.BackgroundColor3=Color3.fromRGB(7,10,19) shade.BackgroundTransparency=.08 shade.BorderSizePixel=0 shade.Parent=gui
local function text(parent,value,pos,size,color)
 local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Text=value l.Position=pos l.Size=size l.TextScaled=true l.TextColor3=color or Color3.new(1,1,1) l.ZIndex=5 l.Parent=parent Kit.Title(l) return l
end
text(shade,"FIGHT NIGHT",UDim2.fromScale(.3,.06),UDim2.fromScale(.4,.08),Kit.Colors.Gold)
local cards={}
for i=1,2 do
 local card=Instance.new("Frame") card.Name=i==1 and "Jugador" or "Rival" card.AnchorPoint=Vector2.new(.5,.5) card.Size=UDim2.fromScale(.38,.66) card.Position=UDim2.fromScale(i==1 and .26 or .74,.5) card.ZIndex=2 card.Parent=shade
 Kit.Skin(card,i==1 and "MarcoRaro" or "MarcoMitico",{Cut=22,Glow=.9})
 local image=Instance.new("ImageLabel") image.Name="Retrato" image.BackgroundTransparency=1 image.Position=UDim2.fromScale(.08,.03) image.Size=UDim2.fromScale(.84,.68) image.ScaleType=Enum.ScaleType.Fit image.ZIndex=3 image.Parent=card
 local name=text(card,"",UDim2.fromScale(.04,.73),UDim2.fromScale(.92,.12))
 local rank=text(card,"",UDim2.fromScale(.04,.87),UDim2.fromScale(.92,.08),Kit.Colors.Gold)
 cards[i]={frame=card,image=image,name=name,rank=rank}
end
local vs=text(shade,"VS",UDim2.fromScale(.43,.39),UDim2.fromScale(.14,.23),Kit.Colors.Gold) vs.Rotation=-8
text(shade,"EL COMBATE ESTÁ POR EMPEZAR",UDim2.fromScale(.2,.88),UDim2.fromScale(.6,.08))
-- El retrato es el boxeador del juego (no la foto del avatar de Roblox, que tapaba al personaje).
local viewport
local playerViewport
local function portrait(best, card)
 if not best or not best:FindFirstChild("Head") or not best:FindFirstChild("HumanoidRootPart") then return end
 local old=best.Archivable best.Archivable=true local copy=best:Clone() best.Archivable=old
 if not copy then return end
 for _,o in copy:GetDescendants() do
  if o:IsA("LuaSourceContainer") or o:IsA("BillboardGui") or o:IsA("Highlight") then o:Destroy()
  elseif o:IsA("BasePart") then o.Anchored=true end
 end
 local viewport=Instance.new("ViewportFrame") viewport.Name="RetratoNPC" viewport.BackgroundTransparency=1 viewport.Size=card.image.Size viewport.Position=card.image.Position viewport.ZIndex=2 viewport.Parent=card.frame
 viewport.Ambient=Color3.fromRGB(170,175,185) viewport.LightColor=Color3.new(1,1,1)
 local world=Instance.new("WorldModel") world.Parent=viewport copy.Parent=world
 local head=copy:FindFirstChild("Head") local root=copy:FindFirstChild("HumanoidRootPart")
 if head and root then local cam=Instance.new("Camera") cam.FieldOfView=32 cam.CFrame=CFrame.lookAt(head.Position+root.CFrame.LookVector*7+Vector3.new(0,-.35,0),head.Position-Vector3.new(0,.55,0)) cam.Parent=viewport viewport.CurrentCamera=cam end
 return viewport
end
-- PvP (2026-12-13): el rival es el otro jugador; el segundo jugador ve al primero como rival.
local function rivalOf(ring)
 local second=ring:GetAttribute("Jugador2")
 if second then
  local otherId=second==player.UserId and ring:GetAttribute("Jugador") or second
  local other=game:GetService("Players"):GetPlayerByUserId(otherId or 0)
  local name=second==player.UserId and ring:GetAttribute("NombreJugador") or ring:GetAttribute("Rival")
  return other and other.Character,name or "Rival",other and (other:GetAttribute("Rango") or "Novato")
 end
 local fighters=ring:FindFirstChild("Peleadores")
 local best=fighters and fighters:FindFirstChild("Rival")
 return best,ring:GetAttribute("Rival") or "Rival",best and best:GetAttribute("Rango") or "SPARRING"
end
local function rivalPortrait(ring)
 playerViewport=playerViewport or portrait(player.Character,cards[1])
 local best,_,rank=rivalOf(ring)
 viewport=viewport or portrait(best,cards[2])
 cards[2].rank.Text=rank or "SPARRING"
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
 if ring~=current then
  current=ring gui.Enabled=ring~=nil
  shownAt=workspace:GetServerTimeNow()
  if ring then player:SetAttribute("IntroCamera",true) oldType=workspace.CurrentCamera.CameraType else player:SetAttribute("IntroCamera",nil) if oldType then workspace.CurrentCamera.CameraType=oldType oldType=nil end end
  if ring then
   cards[1].name.Text=player.DisplayName cards[1].rank.Text=player:GetAttribute("Rango") or "Novato"
   cards[2].name.Text=select(2,rivalOf(ring)) rivalPortrait(ring)
   for i,c in cards do c.frame.Position=UDim2.fromScale(i==1 and -.25 or 1.25,.5) Tween:Create(c.frame,TweenInfo.new(Settings.SlideSeconds,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromScale(i==1 and .26 or .74,.5)}):Play() end
   Kit.Pop(vs,.4) Audio.Play("Intro")
  else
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
   if other and other:FindFirstChild("Head") and player.Character then rivalPortrait(ring) end
  end
  skip.Visible=player:GetAttribute("IntroVista")==true
  banner.Text=""
  local index=math.floor((elapsed-Intro.VSSeconds)/Intro.PoseSeconds)+1
  -- El servidor hace posar primero al jugador A y luego al B: el segundo jugador ve primero a su rival.
  local mineFirst=ring:GetAttribute("Jugador2")~=player.UserId
  local showMe=(index==1)==mineFirst
  local c=(index==1 or index==2) and (showMe and player.Character or rivalOf(ring)) or nil
  if shade.Visible then return end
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
