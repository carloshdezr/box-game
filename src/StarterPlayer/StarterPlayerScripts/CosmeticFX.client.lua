-- Auras, entrada, efectos de guante y estelas: cliente, distancia y cupo por dispositivo.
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
local function clear(c) local data=cache[c] if data then
 for _,p in data.pulses or {} do if p.sa then p.sa.EmissiveStrength=p.base end end
 for _,o in data.items do o:Destroy() end cache[c]=nil end end
local FlipFX=require(RS.FlipFX)
local Look=C.Look
local rng=Random.new()
local function unit() return rng:NextUnitVector() end

local accentFor={Lightning="rayo",Stars="destello",Ice="destello",Sparks="destello"}
-- Color tenue: menos saturado y brillante, y más cerca del blanco grisáceo.
local function mute(color)
 local h,sat,v=color:ToHSV()
 return Color3.fromHSV(h,sat*Look.Sat,v*Look.Val):Lerp(Look.White,Look.Mix)
end
-- CFrame con su +Y hacia dir (la partícula sale por arriba).
local function aim(pos,dir)
 if dir.Magnitude<1e-3 or dir.Unit.Y>.999 then return CFrame.new(pos) end
 dir=dir.Unit if dir.Y<-.999 then return CFrame.new(pos)*CFrame.Angles(math.pi,0,0) end
 return CFrame.lookAt(pos,pos+dir)*CFrame.Angles(-math.pi/2,0,0)
end
-- Hélices de Bézier. Los puntos se reutilizan mientras se lleva el aura.
local function spiralAura(root,item,mobile)
 local cfg=Look.Aura
 local tier=cfg[item.Effect] or cfg[item.Rarity]
 local radius,count=tier[1],tier[mobile and 3 or 2]
 local white=Color3.fromRGB(248,249,255)
 local edge=Color3.fromRGB(200,210,235)
 if item.Effect~="White" then edge=edge:Lerp(C.Rarities[item.Rarity].Color,cfg.EdgeMix) end
 local base=Instance.new("Attachment")
 base.Name="EspiralAura"
 base.Parent=root
 local function point()
  local a=Instance.new("Attachment")
  a.Parent=base
  return a
 end
 local function line(a,b,w,v,bend,color,alpha)
  local beam=Instance.new("Beam")
  beam.Attachment0,beam.Attachment1=a,b
  beam.FaceCamera=true
  beam.Width0,beam.Width1=w,v
  beam.CurveSize0,beam.CurveSize1=bend,bend
  beam.Segments=bend==0 and 1 or (mobile and 7 or 11)
  beam.Color=ColorSequence.new(color)
  beam.Transparency=NumberSequence.new(alpha)
  beam.LightEmission=1
  beam.LightInfluence=0
  beam.Brightness=2
  beam.Parent=base
  return beam
 end
 local function polar(a,r,h)
  return Vector3.new(math.cos(a)*r,h,math.sin(a)*r)
 end
 local function knot(p,a,r,h,slope)
  p.Position=polar(a,r,h)
  p.Axis=polar(a+math.pi/2,1,slope).Unit
 end
 local ring={}
 for i=1,4 do
  local p=point()
  knot(p,i*math.pi/2,radius,.16,0)
  ring[i]=p
  local dust=Instance.new("ParticleEmitter")
  dust.Texture="rbxasset://textures/particles/smoke_main.dds"
  dust.Color=ColorSequence.new(edge)
  dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.3,.78),NumberSequenceKeypoint.new(1,1)})
  dust.Size=NumberSequence.new(.45,1.65)
  dust.Speed=NumberRange.new(.45,1)
  dust.SpreadAngle=Vector2.new(60,60)
  dust.LightEmission=1
  dust.Brightness=2
  dust.LightInfluence=0
  dust.LockedToPart=true
  dust.Lifetime=NumberRange.new(.4,.8)
  dust.RotSpeed=NumberRange.new(-90,90)
  dust.Rate=mobile and 3 or 6
  dust.Parent=p
  local spark=dust:Clone()
  spark.Texture="rbxasset://textures/particles/sparkles_main.dds"
  spark.Size=NumberSequence.new(.28,.04)
  spark.Transparency=NumberSequence.new(.04,.88)
  spark.Speed=NumberRange.new(2,6)
  spark.SpreadAngle=Vector2.new(15,15)
  spark.Brightness=3
  spark.Rate=mobile and 5 or 10
  spark.Parent=p
 end
 for i,p in ring do
  local q=ring[i%4+1]
  line(p,q,.42,.42,radius*.5523,edge,.80)
  line(p,q,.15,.15,radius*.5523,edge,.52)
  line(p,q,.06,.06,radius*.5523,white,.04)
 end
 local strands,bolts={},{}
 local needles={}
 for i=1,count*2 do
  local a,b=point(),point()
  local streak=line(a,b,.045,0,.34,white,.06)
  local glow=line(a,b,.18,0,.34,edge,.79)
  needles[i]={a,b,streak,glow}
 end
 for i=1,count do
  local path={point(),point(),point()}
  local width=i%2==0 and .085 or .125
  local lines={}
  for j=1,2 do
   local w,v=j==1 and .002 or width,j==2 and .002 or width
   local bend=radius*.59
   local core=line(path[j],path[j+1],w,v,bend,white,.08)
   local rim=line(path[j],path[j+1],w*2.8,v*2.8,bend,edge,.65)
   table.insert(lines,{core,w,v})
   table.insert(lines,{rim,w*2.8,v*2.8})
  end
  strands[i]={path=path,lines=lines}
 end
 for i=1,(mobile and tier[4]-1 or tier[4]) do
  local bolt={points={point()},lines={},next=0}
  for j=1,5 do
   local p=point()
   table.insert(bolt.lines,line(bolt.points[j],p,.042-j*.004,j==5 and 0 or .028,0,white,.08))
   table.insert(bolt.points,p)
  end
  bolts[i]=bolt
 end
 local t,acc=0,1
 local hum=root.Parent:FindFirstChildOfClass("Humanoid")
 return base,function(dt)
  t+=dt
  acc+=dt
  if mobile and acc<1/cfg.MobileHz then return end
  acc=0
  local floor=(hum and hum.HipHeight or 2)+root.Size.Y*.5
  base.CFrame=CFrame.new(0,-floor,0)
  local head=root.Parent:FindFirstChild("Head")
  local camera=workspace.CurrentCamera
  if not head or not camera then return end
  local eye=root.CFrame:PointToObjectSpace(camera.CFrame.Position)
  local face=root.CFrame:PointToObjectSpace(head.Position)
  -- Atenuar el frente a la altura de la cara, aun con cámara inclinada.
  local function safe(a,r,h)
   local pos=polar(a,r,h-floor)
   local view=(eye-face).Unit
   local offset=pos-face
   if offset:Dot(view)>0 and offset:Cross(view).Magnitude<1.48 then
    return math.min(h,floor+face.Y-1.25)
   end
   return h
  end
  for i,n in needles do
   local k=(t*1.55+i*.381)%1
   local a=i*2.4+t*.48
   local r=radius*(.87+.13*math.sin(i))
   local y=.07+k*1.6
   local outer=r*(1.12+.41*math.sin(i)^2)
   local top=safe(a+.28,outer,y+1.6+4.1*math.sin(i)^2)
   n[1].Position=polar(a,r,y)
   n[2].Position=polar(a+.28,outer,top)
   n[1].Axis=Vector3.yAxis
   n[2].Axis=Vector3.yAxis
   n[3].Width0=.095*math.sin(k*math.pi)
   n[4].Width0=n[3].Width0*3.6
  end
  for i,strand in strands do
   local path=strand.path
   local phase=(t/cfg.Rise+i/count)%1
   local a=t*cfg.Speed+i*2.4
   local h=phase*5.3-.6
   local fade=math.min(1,phase*6,(1-phase)*6)
   for j,p in path do
    local angle=a+(j-2)*math.pi/2
    local r=radius*(1+.14*math.sin(t*3+i+j))
    local y=math.clamp(h+(j-1)*1.24,.1,5.85)
    knot(p,angle,r,safe(angle,r,y),.42*fade)
   end
   for _,spec in strand.lines do
    local beam=spec[1]
    local mid=(beam.Attachment0.Position+beam.Attachment1.Position)*.5
    local delta=mid-Vector3.yAxis*floor-face
    local dir=(eye-face).Unit
    local attenuation=delta:Dot(dir)>0 and math.clamp((delta:Cross(dir).Magnitude-.88)*1.6,0,1) or 1
    beam.Width0=spec[2]*fade*attenuation
    beam.Width1=spec[3]*fade*attenuation
   end
  end
  for i,b in bolts do
   if t>=b.next then
    b.next=t+cfg.Flash*rng:NextNumber(1.25,2.45)
    b.off=t+cfg.Flash
    local a=rng:NextNumber(0,math.pi*2)
    local low=rng:NextNumber(.1,.9)
    local length=rng:NextNumber(3.1,5.4)
    for j,p in b.points do
     local ang=a+.07*j+rng:NextNumber(-.09,.09)
     local r=radius*rng:NextNumber(.66,1.06)
     p.Position=polar(ang,r,safe(ang,r,low+length*(j-1)/5))
    end
    for _,l in b.lines do l.Enabled=true end
   elseif b.off and t>b.off then
    for _,l in b.lines do l.Enabled=false end
    b.off=nil
   end
  end
 end
end
-- Efectos del guante: ranuras en el guante; la posición se calcula en mundo y se pasa a la ranura.
local G=Look.Glove
local function gloveFlame(fx,g,color,size,life,rise)
 fx.flames:Emit({life=life,size=size,speed=rise,color=color,bodyColor=Look.White,z=G.z,alpha=G.alpha,bodyAlpha=G.body,
  place=function(at) at.WorldCFrame=CFrame.new(g.Position+unit()*g.Size.X*.2+Vector3.new(0,g.Size.Y*.25,0)) end})
end
local function gloveSpark(fx,g,color,size,speed,life)
 fx.sparks:Emit({life=life or rng:NextNumber(.16,.24),size=size*(fx.kind=="rayo" and 1.8 or 1.4),speed=speed,color=color,bodyColor=Look.White,
  rot=rng:NextNumber(0,360),z=G.z,alpha=G.alpha,bodyAlpha=G.body,
  place=function(at) local dir=unit() at.WorldCFrame=aim(g.Position+dir*g.Size.X*.45,dir+Vector3.new(0,.3,0)) end})
end
-- Entrada al ring (una vez): figuras sueltas en el mundo, no van pegadas a nada.
local function spark(at,color,kind,size,speed,life)
 local sheet=kind=="rayo" and "rayo" or "destello"
 FlipFX.Emit2(sheet,at,{size=size*(sheet=="rayo" and 1.8 or 1.4),life=life or rng:NextNumber(.16,.24),color=mute(color),bodyColor=Look.White,
  rot=rng:NextNumber(0,360),vel=unit()*speed+Vector3.new(0,speed*.3,0)})
end
local function flame(at,color,height,life)
 FlipFX.Emit2("aura3",at,{size=height*1.25,life=life,color=mute(color),bodyColor=Look.White,orient="up",vel=Vector3.new(0,rng:NextNumber(3,4.5),0)})
end
-- Al conectar (Épico en adelante): destello, chispas y, en el Mítico, llamas; todo pegado al guante que golpea.
impactFx=function(burst,tier,mobile)
 local scale=mobile and C.Visual.MobileScale or 1
 local fx,g,color=burst.fx,burst.glove,burst.color
 if not g.Parent then return end
 fx.flash:Emit({life=.2,size=(tier.Ring or 2.2)*.8,color=color,bodyColor=Look.White,rot=rng:NextNumber(0,90),z=.3,alpha=.1,bodyAlpha=.3,
  place=function(at) at.CFrame=burst.at.CFrame end})
 for _=1,math.max(2,math.floor(tier.Burst*.4*scale)) do gloveSpark(fx,g,color,tier.SparkSize*1.2,rng:NextNumber(5,9),rng:NextNumber(.14,.22)) end
 if tier.Flames then for _=1,math.floor(4*scale) do gloveFlame(fx,g,color,tier.FlameSize,rng:NextNumber(.25,.35),rng:NextNumber(1,2)) end end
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
   if aura and aura.Effect then
    local holder,step=spiralAura(r,aura,mobile)
    d.stepAura=step
    table.insert(d.items,holder)
   end
   local style=C.Item("Guante",c:GetAttribute("GuanteEstilo"))
   d.style=style
   local tier=style and C.GloveTier[style.Rarity]
   d.tier=tier d.hit=c:GetAttribute("ImpactoInicio") d.bursts={} d.pulses={} d.gloveParts={} d.gfx={}
   if style and gloves and tier then
    local fxColor=style.FxColor or style.Glow or style.Color
    -- Color muy claro (casi blanco): se mezcla con el color del guante para que la figura no se vea lavada.
    local h,sat,v=fxColor:ToHSV() if sat<.35 and style.Color then fxColor=fxColor:Lerp(style.Color,.55) end
    d.color=mute(fxColor) d.scale=mobile and C.Visual.MobileScale or 1 d.mobile=mobile
    -- Forma de la chispa: rayo si el guante es eléctrico; destello afilado en los demás.
    d.kind=style.Effect=="Lightning" and "rayo" or "destello"
    d.fire=style.Effect=="Fire" d.acc={}
    for _,g in gloves:GetChildren() do if g:IsA("BasePart") and (g.Name=="LeftGlove" or g.Name=="RightGlove") then
     local side=g.Name:sub(1,4)=="Left" and "Left" or "Right"
     -- Estela al golpear: cruza el puño (los nudillos están hacia -Z del guante; la malla va girada 180°).
     -- Color sólido (sin LightEmission: no se lava a blanco).
     local knuckles=g:GetAttribute("Malla") and g.Size.Z*.22 or 0
     local width=.4*tier.TrailWidth
     local a=Instance.new("Attachment") a.Position=Vector3.new(-g.Size.X*width,0,knuckles) a.Parent=g
     local b=Instance.new("Attachment") b.Position=Vector3.new(g.Size.X*width,0,knuckles) b.Parent=g
     local t=Instance.new("Trail") t.Attachment0=a t.Attachment1=b t.Lifetime=tier.Trail t.Enabled=false
     t.Color=ColorSequence.new(Look.White,d.color) -- blanco al frente y el color del guante al final t.LightEmission=0 t.LightInfluence=0
     t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.15),NumberSequenceKeypoint.new(1,1)})
     t.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)}) t.Parent=g
     for _,o in {a,b,t} do table.insert(d.items,o) end table.insert(d.trails,{trail=t,side=side})
     d.gloveParts[side]=g d.acc[side]={spark=rng:NextNumber(),flame=0,arm=0}
     -- Ranuras pegadas a este guante: llamas, chispas y destello de impacto.
     local fx={kind=d.kind,sparks=FlipFX.Locked(g,d.kind,"camera",G.SparkSlots,true),flash=FlipFX.Locked(g,"destello","camera",1,true)}
     if tier.Orbit or d.fire then fx.flames=FlipFX.Locked(g,"aura3","up",G.FlameSlots,true) end
     for _,set in {fx.sparks,fx.flash,fx.flames} do table.insert(d.items,set) end
     d.gfx[side]=fx
     d.bursts[side]={at=a,color=d.color,fx=fx,glove=g}
     -- Legendario y Mítico: aura de llamas en los guantes (v3), pegada al guante (v4).
     if tier.Orbit then d.gloveAura=(tier.Flames and 8 or 6) end
     -- Brillo que late: la fuerza del brillo del guante sube y baja (sin resplandor alrededor).
     local sa=g:FindFirstChildOfClass("SurfaceAppearance")
     if sa and sa.EmissiveStrength>0 then table.insert(d.pulses,{sa=sa,base=math.min(sa.EmissiveStrength,1.5)}) end
    end end
   end
  end
  local at=c:GetAttribute("GolpeInicio") or 0 local active=workspace:GetServerTimeNow()-at<(c:GetAttribute("GolpeDuracion") or 0)
  local now=workspace:GetServerTimeNow() local hitTime=c:GetAttribute("GolpeImpactoEn") or 0
  local move=Feel.Punch.Moves[c:GetAttribute("Golpe")]
  for _,data in d.trails do data.trail.Enabled=active and move~=nil and data.side==move.Hand and now>=hitTime-Feel.Trail.LeadSeconds and now<=hitTime+Feel.Trail.TailSeconds end
   local hit=c:GetAttribute("ImpactoInicio")
  if hit and hit~=d.hit then
   d.hit=hit -- Un solo impacto seco; no sumar sonidos de cosméticos.
   local burst=d.tier and move and d.bursts[move.Hand]
   if burst and now-hit<.4 then impactFx(burst,d.tier,mobile) end
  end
  local fighting=c:GetAttribute("EntradaInicio")
  if fighting and fighting~=entered[c] and workspace:GetServerTimeNow()-fighting<C.Visual.EntranceSeconds then
   local entry=C.Item("Entrada",c:GetAttribute("EntradaEstilo"))
   if entry and entry.Effect then
    for _=1,(mobile and 10 or 22) do
     local at=r.Position+Vector3.new(rng:NextNumber(-1.5,1.5),rng:NextNumber(-2.5,1),rng:NextNumber(-1.5,1.5))
     if entry.Effect=="Fire" then flame(at,entry.Color,1.6,rng:NextNumber(.3,.45))
     else spark(at,entry.Color,accentFor[entry.Effect] or "destello",.55,rng:NextNumber(3,6),rng:NextNumber(.2,.3)) end
    end
   end
  end
  entered[c]=fighting
 end
 for c in cache do if not keep[c] then clear(c) end end
end)

-- Cada cuadro: brillo del guante que late, chispas y llamas nuevas, y movimiento de todas las figuras.
Run.RenderStepped:Connect(function(dt)
 local t=os.clock()
 for c,d in cache do
  local tier=d.tier
  if tier then
   local wave=(math.sin(t*(2.2+tier.Pulse*2))+1)/2
   for _,p in d.pulses do p.sa.EmissiveStrength=p.base*(1-tier.Pulse*.5+tier.Pulse*wave) end
   for side,g in d.gloveParts do
    local acc,fx=d.acc[side],d.gfx[side]
    if g.Parent and acc and fx then
     local sparks=tier.Sparks*d.scale
     local flames=fx.flames and (d.gloveAura or (d.fire and 8 or 0))*d.scale or 0
     acc.spark+=dt*(d.fire and not tier.Flames and 0 or sparks) acc.flame+=dt*flames
     while acc.spark>=1 do acc.spark-=1 gloveSpark(fx,g,d.color,tier.SparkSize,rng:NextNumber(1.6,3)) end
     -- Aura del guante: llamas chicas y lentas pegadas al guante (detrás de él: no lo traspasan).
     while acc.flame>=1 do
      acc.flame-=1
      gloveFlame(fx,g,d.color,.62*rng:NextNumber(.85,1.15),rng:NextNumber(.18,.24),rng:NextNumber(.6,1.2))
      if rng:NextNumber()<.3 then gloveSpark(fx,g,d.color,.32,rng:NextNumber(.5,1),rng:NextNumber(.08,.14)) end
     end
    end
   end
  end
 end
 for c,d in cache do if d.stepAura and c.Parent and c:FindFirstChild("HumanoidRootPart") then d.stepAura(dt) end end
end)
