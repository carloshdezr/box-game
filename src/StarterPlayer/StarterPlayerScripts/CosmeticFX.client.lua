-- Auras, entrada, brillo y estelas: cliente, distancia y cupo por dispositivo.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local Input=game:GetService("UserInputService")
local C=require(RS.Config.Cosmetics)
local Feel=require(RS.Config.Feel)
local Audio=require(RS.PresentationAudio)
local cache={}
local entered=setmetatable({},{__mode="k"})
local impactFx
-- Partículas de guante por rareza (Config/Cosmetics.GloveFx): chispas, rayos, brillos y fuego.
local function gloveEmitter(parent,color,kind,rate)
 local e=Instance.new("ParticleEmitter") e.Name="GuanteFX"
 e.Color=ColorSequence.new(color) e.LightEmission=1 e.LockedToPart=false e.Rate=rate
 e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(.7,.4),NumberSequenceKeypoint.new(1,1)})
 if kind=="Fire" then
  e.Texture="rbxasset://textures/particles/fire_main.dds"
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.32),NumberSequenceKeypoint.new(1,.05)})
  e.Lifetime=NumberRange.new(.25,.5) e.Speed=NumberRange.new(.6,1.4) e.Acceleration=Vector3.new(0,3,0) e.SpreadAngle=Vector2.new(25,25)
  e.EmissionDirection=Enum.NormalId.Top e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-60,60)
  e.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,200,80)),ColorSequenceKeypoint.new(.45,color),ColorSequenceKeypoint.new(1,Color3.fromRGB(90,10,10))})
 elseif kind=="Lightning" then
  -- chispazos cortos y alargados (rayitos) que saltan del guante
  e.Texture="rbxasset://textures/particles/sparkles_main.dds"
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(1,0)})
  e.Squash=NumberSequence.new(-1.6) e.Lifetime=NumberRange.new(.08,.18) e.Speed=NumberRange.new(3,6)
  e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.Orientation=Enum.ParticleOrientation.VelocityParallel
 elseif kind=="Stars" then
  -- brillos dorados que flotan y titilan
  e.Texture="rbxasset://textures/particles/sparkles_main.dds"
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.3,.2),NumberSequenceKeypoint.new(1,0)})
  e.Lifetime=NumberRange.new(.5,.9) e.Speed=NumberRange.new(.2,.6) e.Acceleration=Vector3.new(0,.8,0)
  e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-120,120)
 else
  -- chispas (Sparks) y hielo (Ice)
  e.Texture="rbxasset://textures/particles/sparkles_main.dds"
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.16),NumberSequenceKeypoint.new(1,0)})
  e.Lifetime=NumberRange.new(.25,.5) e.Speed=NumberRange.new(1,2.2) e.Acceleration=Vector3.new(0,-3,0)
  e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(kind=="Ice" and 10 or -90,kind=="Ice" and 35 or 90)
 end
 e.Parent=parent return e
end
local function emitter(parent,color,kind,rate)
 local e=Instance.new("ParticleEmitter") e.Name="CosmeticoFX"
 e.Texture=kind=="Fire" and "rbxasset://textures/particles/fire_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
 e.Color=ColorSequence.new(color) e.Rate=rate e.Lifetime=NumberRange.new(.3,.7) e.Speed=NumberRange.new(.2,1.1)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,kind=="Fire" and .4 or .18),NumberSequenceKeypoint.new(1,0)})
 e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(kind=="Ice" and 10 or -90,kind=="Ice" and 35 or 90)
 e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.7,.35),NumberSequenceKeypoint.new(1,1)})
 e.LightEmission=.7 e.SpreadAngle=Vector2.new(180,180) e.Parent=parent return e
end
local function clear(c) local data=cache[c] if data then
 for _,p in data.pulses or {} do if p.sa then p.sa.EmissiveStrength=p.base end end
 for _,o in data.items do o:Destroy() end cache[c]=nil end end
-- Al conectar (Épico en adelante): chispas de su color; Legendario suma una onda; Mítico, explosión con destello.
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
impactFx=function(burst,tier,mobile)
 local scale=mobile and C.Visual.MobileScale or 1
 burst.emitter:Emit(math.max(4,math.floor(tier.Burst*scale)))
 local at=burst.at.WorldPosition
 if tier.Ring then
  local disc=Instance.new("Part") disc.Shape=Enum.PartType.Ball disc.Material=Enum.Material.ForceField disc.Color=burst.color
  disc.Anchored,disc.CanCollide,disc.CanQuery,disc.CanTouch,disc.CastShadow=true,false,false,false,false
  disc.Size=Vector3.one*.4 disc.Transparency=0 disc.CFrame=CFrame.new(at) disc.Parent=workspace.Terrain
  Tween:Create(disc,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.one*tier.Ring,Transparency=1}):Play()
  Debris:AddItem(disc,.3)
 end
 if tier.Blast then
  local holder=Instance.new("Attachment") holder.WorldPosition=at holder.Parent=workspace.Terrain
  local light=Instance.new("PointLight") light.Color=burst.color light.Range=9 light.Brightness=3 light.Shadows=false light.Parent=holder
  Tween:Create(light,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Brightness=0}):Play()
  local fire=Instance.new("ParticleEmitter") fire.Texture="rbxasset://textures/particles/fire_main.dds" fire.LightEmission=1 fire.Rate=0
  fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,240,200)),ColorSequenceKeypoint.new(.4,burst.color),ColorSequenceKeypoint.new(1,burst.color:Lerp(Color3.new(),.6))})
  fire.Lifetime=NumberRange.new(.25,.45) fire.Speed=NumberRange.new(6,12) fire.Drag=5 fire.SpreadAngle=Vector2.new(180,180)
  fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.7),NumberSequenceKeypoint.new(1,.1)}) fire.Rotation=NumberRange.new(0,360)
  fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)}) fire.Parent=holder
  fire:Emit(math.floor(18*scale))
  Debris:AddItem(holder,.6)
 end
end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt if elapsed<.1 then return end elapsed=0
 local camera=workspace.CurrentCamera if not camera then return end
 local mobile=Input.PreferredInput==Enum.PreferredInput.Touch
 local list=Tags:GetTagged("BoxerNPC") for _,p in Players:GetPlayers() do if p.Character then table.insert(list,p.Character) end end
 table.sort(list,function(a,b) return (a:GetPivot().Position-camera.CFrame.Position).Magnitude<(b:GetPivot().Position-camera.CFrame.Position).Magnitude end)
 local keep={}
 for i,c in list do
  local r=c:FindFirstChild("HumanoidRootPart") local gloves=c:FindFirstChild("BoxingGloves")
  if not r or i>(mobile and C.Visual.MobileCharacters or C.Visual.MaxCharacters) or (r.Position-camera.CFrame.Position).Magnitude>(mobile and C.Visual.MobileDistance or C.Visual.MaxDistance) then continue end
  keep[c]=true
  local key=tostring(c:GetAttribute("GuanteEstilo"))..":"..tostring(c:GetAttribute("AuraEstilo"))..":"..tostring(c:GetAttribute("EntradaEstilo"))..":"..tostring(mobile)
  local d=cache[c]
  if not d or d.key~=key or d.gloves~=gloves then
   clear(c) d={key=key,gloves=gloves,items={},trails={},emitters={}} cache[c]=d
   local aura=C.Item("Aura",c:GetAttribute("AuraEstilo"))
   if aura and aura.Effect then local e=emitter(r,aura.Color,aura.Effect,mobile and C.Visual.MobileRate or C.Visual.AuraRate) e.Speed=NumberRange.new(2,4) e.Lifetime=NumberRange.new(.6,1.2) e.Acceleration=Vector3.new(0,1.5,0) table.insert(d.items,e) end
   local style=C.Item("Guante",c:GetAttribute("GuanteEstilo"))
   d.style=style
   local tier=style and C.GloveTier[style.Rarity]
   d.tier=tier d.hit=c:GetAttribute("ImpactoInicio") d.bursts={} d.pulses={} d.gloveParts={}
   if style and gloves and (style.Effect or tier) then
    local scale=mobile and C.Visual.MobileScale or 1
    for _,g in gloves:GetChildren() do if g:IsA("BasePart") and (g.Name=="LeftGlove" or g.Name=="RightGlove") then
     local side=g.Name:sub(1,4)=="Left" and "Left" or "Right"
     -- Estela al golpear: cruza el puño (los nudillos están hacia -Z del guante; la malla va girada 180°).
     local fxColor=style.FxColor or style.Glow or style.Color
     local knuckles=g:GetAttribute("Malla") and g.Size.Z*.22 or 0
     local width=.4*(tier and tier.TrailWidth or 1)
     local a=Instance.new("Attachment") a.Position=Vector3.new(-g.Size.X*width,0,knuckles) a.Parent=g
     local b=Instance.new("Attachment") b.Position=Vector3.new(g.Size.X*width,0,knuckles) b.Parent=g
     local t=Instance.new("Trail") t.Attachment0=a t.Attachment1=b t.Lifetime=tier and tier.Trail or C.Visual.TrailLife t.Color=ColorSequence.new(fxColor) t.LightEmission=1 t.Enabled=false
     t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.2),NumberSequenceKeypoint.new(1,1)}) t.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,.2)}) t.Parent=g
     local rate=tier and tier.Rate*scale or (mobile and C.Visual.MobileRate or C.Visual.GloveRate)
     local e=gloveEmitter(g,fxColor,style.Effect or "Sparks",rate)
     for _,o in {a,b,t,e} do table.insert(d.items,o) end table.insert(d.trails,{trail=t,side=side}) table.insert(d.emitters,e)
     d.gloveParts[side]=g
     if tier then
      -- Resplandor suave pegado al guante (late con el brillo).
      local halo=Instance.new("ParticleEmitter") halo.Name="GuanteHalo"
      halo.Texture="rbxasset://textures/particles/smoke_main.dds" halo.Color=ColorSequence.new(fxColor) halo.LightEmission=1
      halo.LockedToPart=true halo.Rate=12 halo.Lifetime=NumberRange.new(.45,.7) halo.Speed=NumberRange.new(0,0)
      local hs=tier.HaloSize or 1.35
      halo.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,g.Size.Z*hs*.85),NumberSequenceKeypoint.new(1,g.Size.Z*hs)})
      halo.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.35,tier.Halo),NumberSequenceKeypoint.new(1,1)})
      halo.Rotation=NumberRange.new(0,360) halo.ZOffset=-.4 halo.Parent=g
      table.insert(d.items,halo) table.insert(d.pulses,{halo=halo})
      -- Aura (2026-12-13): chispas de su color que flotan alrededor del guante todo el tiempo y luz que late.
      if tier.Sparkle then
       local sp=Instance.new("ParticleEmitter") sp.Name="GuanteAura"
       sp.Texture="rbxasset://textures/particles/sparkles_main.dds" sp.LightEmission=1
       sp.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(fxColor,.25),fxColor)
       sp.Shape=Enum.ParticleEmitterShape.Sphere sp.ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface
       sp.ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward sp.Rate=tier.Sparkle*scale
       sp.Lifetime=NumberRange.new(.5,.95) sp.Speed=NumberRange.new(.4,1.1) sp.Drag=2 sp.Acceleration=Vector3.new(0,.8,0)
       sp.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.25,tier.SparkleSize),NumberSequenceKeypoint.new(1,0)})
       sp.Rotation=NumberRange.new(0,360) sp.RotSpeed=NumberRange.new(-120,120) sp.Parent=g
       table.insert(d.items,sp)
      end
      if tier.Light and (not mobile or tier.Aura) then
       local l=Instance.new("PointLight") l.Name="GuanteLuz" l.Color=fxColor l.Brightness=tier.Light[1] l.Range=tier.Light[2] l.Shadows=false l.Parent=g
       table.insert(d.items,l) table.insert(d.pulses,{light=l,base=tier.Light[1]})
      end
      -- Chispas de su color al conectar (se disparan con Emit).
      local burst=Instance.new("ParticleEmitter") burst.Name="GuanteChispazo"
      burst.Texture="rbxasset://textures/particles/sparkles_main.dds" burst.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(fxColor,.35),fxColor)
      burst.LightEmission=1 burst.Rate=0 burst.Lifetime=NumberRange.new(.18,.4) burst.Speed=NumberRange.new(9,18) burst.Drag=6
      burst.SpreadAngle=Vector2.new(180,180) burst.Orientation=Enum.ParticleOrientation.VelocityParallel burst.Squash=NumberSequence.new(-1.4)
      burst.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,0)}) burst.Parent=a
      table.insert(d.items,burst) d.bursts[side]={emitter=burst,at=a,color=fxColor}
      -- Aura en el antebrazo (Mítico): llamitas de su color que suben del brazo todo el tiempo.
      local arm=tier.Aura and (c:FindFirstChild(side.."LowerArm") or c:FindFirstChild(side.." Arm"))
      if arm then
       local aura=Instance.new("ParticleEmitter") aura.Name="AuraBrazo"
       aura.Texture="rbxasset://textures/particles/fire_main.dds" aura.LightEmission=1 aura.Rate=tier.Aura*scale
       aura.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1):Lerp(fxColor,.5)),ColorSequenceKeypoint.new(1,fxColor)})
       aura.Shape=Enum.ParticleEmitterShape.Box aura.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume
       aura.Lifetime=NumberRange.new(.35,.6) aura.Speed=NumberRange.new(.3,.8) aura.Acceleration=Vector3.new(0,2.5,0)
       aura.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,0)})
       aura.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)})
       aura.Rotation=NumberRange.new(0,360) aura.RotSpeed=NumberRange.new(-60,60) aura.Parent=arm
       table.insert(d.items,aura)
       -- Mítico: el aura cubre todo el brazo (también el de arriba) con un resplandor que late.
       local upper=c:FindFirstChild(side.."UpperArm")
       if upper then local a2=aura:Clone() a2.Rate=tier.Aura*.6*scale a2.Parent=upper table.insert(d.items,a2) end
       if tier.ArmGlow then
        for _,part in {arm,upper} do
         local glow=halo:Clone() glow.Name="AuraBrazoBrillo" glow.Rate=5
         glow.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,part.Size.Y*1.1),NumberSequenceKeypoint.new(1,part.Size.Y*1.4)})
         glow.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.35,tier.ArmGlow),NumberSequenceKeypoint.new(1,1)})
         glow.Parent=part table.insert(d.items,glow) table.insert(d.pulses,{halo=glow})
        end
       end
      end
      -- Brillo que late: la fuerza del brillo del guante sube y baja.
      local sa=g:FindFirstChildOfClass("SurfaceAppearance")
      if sa and sa.EmissiveStrength>0 then table.insert(d.pulses,{sa=sa,base=sa.EmissiveStrength}) end
     end
    end end
   end
  end
  local at=c:GetAttribute("GolpeInicio") or 0 local active=workspace:GetServerTimeNow()-at<(c:GetAttribute("GolpeDuracion") or 0)
  local now=workspace:GetServerTimeNow() local hitTime=c:GetAttribute("GolpeImpactoEn") or 0
  local move=Feel.Punch.Moves[c:GetAttribute("Golpe")]
  for _,data in d.trails do data.trail.Enabled=active and move~=nil and data.side==move.Hand and now>=hitTime-Feel.Trail.LeadSeconds and now<=hitTime+Feel.Trail.TailSeconds end
  for _,e in d.emitters do e.LightEmission=.75+.25*math.sin(os.clock()*3) end
  local hit=c:GetAttribute("ImpactoInicio")
  if hit and hit~=d.hit then
   d.hit=hit -- Un solo impacto seco; no sumar sonidos de cosméticos.
   local burst=d.tier and move and d.bursts[move.Hand]
   if burst and now-hit<.4 then impactFx(burst,d.tier,mobile) end
  end
  local fighting=c:GetAttribute("EntradaInicio")
  if fighting and fighting~=entered[c] and workspace:GetServerTimeNow()-fighting<C.Visual.EntranceSeconds then
   local entry=C.Item("Entrada",c:GetAttribute("EntradaEstilo"))
   if entry and entry.Effect then local e=emitter(r,entry.Color,entry.Effect,0) e:Emit(mobile and 10 or 22) game:GetService("Debris"):AddItem(e,C.Visual.EntranceSeconds)  end
  end
  entered[c]=fighting
 end
 for c in cache do if not keep[c] then clear(c) end end
end)

-- Brillo animado (Épico en adelante): la fuerza del brillo y el resplandor laten cada cuadro.
Run.RenderStepped:Connect(function()
 local t=os.clock()
 for _,d in cache do
  if d.tier and #d.pulses>0 then
   local wave=(math.sin(t*(2.2+d.tier.Pulse*2))+1)/2
   local k=1-d.tier.Pulse+d.tier.Pulse*2*wave
   for _,p in d.pulses do
    if p.sa then p.sa.EmissiveStrength=p.base*k
    elseif p.halo then p.halo.LightEmission=.4+.6*wave
    elseif p.light then p.light.Brightness=p.base*(.55+.45*wave) end
   end
  end
 end
end)
