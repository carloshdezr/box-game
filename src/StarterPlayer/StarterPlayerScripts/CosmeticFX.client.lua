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
 for _,p in data.orbits or {} do p.age=p.life+1 p.orbit=false end
 for _,o in data.items do o:Destroy() end cache[c]=nil end end
-- Efectos de guante estilo anime (2026-12-13): figuras de borde definido en vez de humo y destellos borrosos.
--   Glifos (◆ ★ ϟ) en BillboardGui: color sólido, contorno oscuro (UIStroke) y núcleo claro.
--   Llamas y picos de impacto: Beams sin textura (color sólido, punta afilada, curva de llama).
-- Todo vive en el cliente, en workspace.Terrain, y se mueve en RenderStepped. Sin luces.
local FX={} -- partículas vivas
local free={glyph={},flame={},spike={},ring={}}
local function tone(c,k) return c:Lerp(Color3.new(1,1,1),k) end
local function dark(c) return c:Lerp(Color3.new(0,0,0),.72) end
local function attach() local a=Instance.new("Attachment") a.Parent=workspace.Terrain return a end
local function newGlyph()
 local a=attach()
 local bb=Instance.new("BillboardGui") bb.LightInfluence=0 bb.ClipsDescendants=false bb.ResetOnSpawn=false bb.Parent=a
 local outer=Instance.new("TextLabel") outer.BackgroundTransparency=1 outer.AnchorPoint=Vector2.new(.5,.5) outer.Position=UDim2.fromScale(.5,.5)
 outer.Size=UDim2.fromScale(1,1) outer.TextScaled=true outer.Font=Enum.Font.GothamBlack
 local core=outer:Clone() core.Size=UDim2.fromScale(.4,.4) core.ZIndex=2
 local stroke=Instance.new("UIStroke") stroke.LineJoinMode=Enum.LineJoinMode.Round stroke.Parent=outer
 outer.Parent=bb core.Parent=bb
 return {a=a,bb=bb,outer=outer,core=core,stroke=stroke}
end
local function newBeam(a0,a1,z)
 local b=Instance.new("Beam") b.Attachment0=a0 b.Attachment1=a1 b.FaceCamera=true b.LightEmission=0 b.LightInfluence=0
 b.Texture="" b.Segments=8 b.ZOffset=z or 0 b.Transparency=NumberSequence.new(0) b.Parent=a0 return b
end
local function newFlame()
 -- Lengua de fuego: rombo curvo (base→medio se abre, medio→punta se cierra) y núcleo claro más corto encima.
 local base,mid,tip,coreTip=attach(),attach(),attach(),attach()
 return {base=base,mid=mid,tip=tip,coreTip=coreTip,
  beams={newBeam(base,mid,0),newBeam(mid,tip,0),newBeam(base,mid,.05),newBeam(mid,coreTip,.05),newBeam(base,mid,-.05),newBeam(mid,tip,-.05)}}
end
local function newSpike() local a0,a1=attach(),attach() return {a0=a0,a1=a1,beam=newBeam(a0,a1,.1),core=newBeam(a0,a1,.15)} end
local function newRing()
 local a=attach()
 local bb=Instance.new("BillboardGui") bb.LightInfluence=0 bb.ResetOnSpawn=false bb.Parent=a
 local f=Instance.new("Frame") f.BackgroundTransparency=1 f.Size=UDim2.fromScale(1,1) f.Parent=bb
 Instance.new("UICorner",f).CornerRadius=UDim.new(.5,0)
 local s=Instance.new("UIStroke") s.Parent=f
 return {a=a,bb=bb,frame=f,stroke=s}
end
local makers={glyph=newGlyph,flame=newFlame,spike=newSpike,ring=newRing}
local function hide(p)
 if p.kind=="glyph" or p.kind=="ring" then p.obj.bb.Enabled=false
 elseif p.kind=="flame" then for _,b in p.obj.beams do b.Enabled=false end
 else p.obj.beam.Enabled=false p.obj.core.Enabled=false end
end
local function spawnFx(kind,p)
 local list=free[kind] local obj=table.remove(list) or makers[kind]()
 p.kind=kind p.obj=obj p.age=0
 if kind=="glyph" then
  obj.outer.Text=p.char obj.core.Text=p.char obj.outer.TextColor3=p.color obj.core.TextColor3=tone(p.color,.5) obj.stroke.Color=dark(p.color)
  obj.bb.Enabled=true
 elseif kind=="flame" then
  local c=p.color local core=tone(c,.6)
  for i,b in obj.beams do b.Color=ColorSequence.new(i<=2 and c or i<=4 and core or dark(c)) b.Enabled=true end
 elseif kind=="spike" then
  obj.beam.Color=ColorSequence.new(p.color) obj.core.Color=ColorSequence.new(tone(p.color,.7)) obj.beam.Enabled=true obj.core.Enabled=true
 elseif kind=="ring" then
  obj.stroke.Color=p.color obj.bb.Enabled=true
 end
 table.insert(FX,p) return p
end
local rng=Random.new()
local glyphFor={Lightning="ϟ",Stars="★",Ice="◆",Sparks="◆"}
local function unit() return rng:NextUnitVector() end
-- Chispa: glifo que sale disparado, gira, cae y se encoge.
local function spark(at,color,char,size,speed,life)
 return spawnFx("glyph",{char=char,color=color,pos=at,vel=unit()*speed+Vector3.new(0,speed*.4,0),acc=Vector3.new(0,-7,0),
  life=life or rng:NextNumber(.35,.55),size0=size,size1=0,rot=rng:NextNumber(0,360),spin=rng:NextNumber(-360,360)})
end
local function flame(at,color,height,life)
 return spawnFx("flame",{color=color,pos=at,vel=Vector3.new(rng:NextNumber(-.4,.4),rng:NextNumber(1.6,2.6),rng:NextNumber(-.4,.4)),
  life=life or rng:NextNumber(.38,.55),h=height*rng:NextNumber(.75,1.1),phase=rng:NextNumber(0,6.28),lean=(rng:NextInteger(0,1)*2-1)*rng:NextNumber(.55,1)})
end
-- Al conectar (Épico en adelante): chispas y picos de destello de su color; Legendario suma aro; Mítico, llamas.
impactFx=function(burst,tier,mobile)
 local scale=mobile and C.Visual.MobileScale or 1
 local at=burst.at.WorldPosition local color=burst.color
 for _=1,math.max(3,math.floor(tier.Burst*scale)) do spark(at,color,burst.char,tier.SparkSize*1.1,rng:NextNumber(6,11),rng:NextNumber(.25,.4)) end
 local n=math.max(4,math.floor(tier.Spikes*(mobile and .75 or 1)))
 for i=1,n do
  spawnFx("spike",{color=color,pos=at,angle=(i/n)*math.pi*2+rng:NextNumber(-.2,.2),len=rng:NextNumber(1.4,2.2)*(tier.Ring and 1.25 or 1),
   width=tier.Ring and .5 or .38,life=.22})
 end
 if tier.Ring then spawnFx("ring",{color=color,pos=at,size=tier.Ring,life=.28}) end
 if tier.Flames then
  spawnFx("ring",{color=tone(color,.5),pos=at,size=tier.Ring*.6,life=.2})
  for _=1,math.floor(8*scale) do flame(at+unit()*.5,color,tier.FlameSize*1.2,rng:NextNumber(.3,.45)) end
 end
end
local function step(dt)
 local cam=workspace.CurrentCamera if not cam then return end
 local cf=cam.CFrame local camPos=cf.Position
 local pxPerStud=cam.ViewportSize.Y/(2*math.tan(math.rad(cam.FieldOfView)/2))
 local i=1
 while i<=#FX do
  local p=FX[i] p.age+=dt
  local t=p.age/p.life
  if t>=1 or (p.follow and not p.follow.Parent) then
   hide(p) table.insert(free[p.kind],p.obj) FX[i]=FX[#FX] FX[#FX]=nil
  else
   if p.kind=="glyph" then
    if p.orbit then
     local g=p.follow p.angle+=dt*p.speed
     p.pos=g.Position+Vector3.new(math.cos(p.angle)*p.radius,.25*math.sin(p.angle*2)+.15,math.sin(p.angle)*p.radius)
     p.age=0 -- las estrellas que giran duran lo que dure el guante
    else
     p.vel+=p.acc*dt p.pos+=p.vel*dt
    end
    local o=p.obj o.a.WorldPosition=p.pos
    local size=p.orbit and p.size0*(1+.12*math.sin(os.clock()*6+p.angle)) or p.size0+(p.size1-p.size0)*t*t
    o.bb.Size=UDim2.fromScale(size,size)
    local rot=p.orbit and math.sin(os.clock()*2+p.angle)*15 or p.rot+p.spin*p.age
    o.outer.Rotation=rot o.core.Rotation=rot
    local d=(p.pos-camPos).Magnitude
    o.stroke.Thickness=math.clamp(size*pxPerStud/math.max(d,1)*.07,1,4)
   elseif p.kind=="flame" then
    p.pos+=p.vel*dt
    local o=p.obj
    local h=p.h*math.sin(math.min(t*1.4,1)*math.pi*.5)*(1-t*.55)
    local w=h*.56
    local sway=math.sin(os.clock()*14+p.phase)*.12*h
    local right=cf.RightVector
    -- Las curvas del Beam van sobre el eje X del Attachment: se orienta con la cámara para que la punta se
    -- doble de lado en pantalla (no hacia adentro).
    local function put(att,at) att.WorldCFrame=CFrame.fromMatrix(at,right,cf.UpVector) end
    put(o.base,p.pos)
    put(o.mid,p.pos+Vector3.new(0,h*.26,0))
    put(o.tip,p.pos+Vector3.new(0,h,0)+right*(sway+p.lean*.3*h))
    put(o.coreTip,p.pos+Vector3.new(0,h*.66,0)+right*(sway*.6+p.lean*.18*h))
    local b=o.beams
    -- base redonda y ancha (de .6 a 1) y punta que se curva hacia un lado, como llama dibujada
    b[1].Width0,b[1].Width1=w*.6,w b[2].Width0,b[2].Width1=w,0
    b[3].Width0,b[3].Width1=w*.3,w*.5 b[4].Width0,b[4].Width1=w*.5,0
    -- contorno: las mismas lenguas un poco más anchas, en tono oscuro, detrás
    local edge=math.clamp(.06*h,.03,.09)
    b[5].Width0,b[5].Width1=w*.6+edge*2,w+edge*2 b[6].Width0,b[6].Width1=w+edge*2,edge
    b[6].CurveSize0,b[6].CurveSize1=b[2].CurveSize0,b[2].CurveSize1
    b[2].CurveSize0,b[2].CurveSize1=-p.lean*.35*h,p.lean*.25*h
    b[4].CurveSize0,b[4].CurveSize1=-p.lean*.22*h,p.lean*.15*h
   elseif p.kind=="spike" then
    local o=p.obj local dir=cf.RightVector*math.cos(p.angle)+cf.UpVector*math.sin(p.angle)
    local grow=math.min(t*3,1) local len=p.len*grow
    o.a0.WorldPosition=p.pos+dir*(.3+t*.6) o.a1.WorldPosition=p.pos+dir*(.3+len)
    local w=p.width*(1-t)
    o.beam.Width0,o.beam.Width1=w,0 o.core.Width0,o.core.Width1=w*.45,0
   elseif p.kind=="ring" then
    local o=p.obj o.a.WorldPosition=p.pos
    local size=p.size*(.3+.7*math.sqrt(t)) o.bb.Size=UDim2.fromScale(size,size)
    local d=(p.pos-camPos).Magnitude
    o.stroke.Thickness=math.max(1,size*pxPerStud/math.max(d,1)*.06*(1-t))
   end
   i+=1
  end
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
   -- Aura equipada: figuras de su forma que suben alrededor del cuerpo (mismo estilo que los guantes).
   if aura and aura.Effect then d.aura={color=aura.Color,effect=aura.Effect,rate=mobile and C.Visual.MobileRate or C.Visual.AuraRate,acc=0,root=r} end
   local style=C.Item("Guante",c:GetAttribute("GuanteEstilo"))
   d.style=style
   local tier=style and C.GloveTier[style.Rarity]
   d.tier=tier d.hit=c:GetAttribute("ImpactoInicio") d.bursts={} d.pulses={} d.gloveParts={} d.orbits={} d.arms={}
   if style and gloves and tier then
    local fxColor=style.FxColor or style.Glow or style.Color
    -- Color muy claro (casi blanco): se mezcla con el color del guante para que la figura no se vea lavada.
    local h,sat,v=fxColor:ToHSV() if sat<.35 and style.Color then fxColor=fxColor:Lerp(style.Color,.55) end
    d.color=fxColor d.scale=mobile and C.Visual.MobileScale or 1 d.mobile=mobile
    -- Forma de la chispa: rayito si el guante es eléctrico; diamante en los demás.
    d.char=style.Effect=="Lightning" and "ϟ" or "◆"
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
     t.Color=ColorSequence.new(tone(fxColor,.45),fxColor) t.LightEmission=0 t.LightInfluence=0
     t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.15),NumberSequenceKeypoint.new(1,1)})
     t.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)}) t.Parent=g
     for _,o in {a,b,t} do table.insert(d.items,o) end table.insert(d.trails,{trail=t,side=side})
     d.gloveParts[side]=g d.acc[side]={spark=rng:NextNumber(),flame=0,arm=0}
     d.bursts[side]={at=a,color=fxColor,char=tier.Orbit and "★" or d.char}
     -- Legendario y Mítico: estrellas que giran alrededor del guante (duran lo que dure el guante).
     for k=1,(tier.Orbit or 0) do
      local p=spawnFx("glyph",{char="★",color=fxColor,orbit=true,follow=g,angle=k/tier.Orbit*math.pi*2+(side=="Left" and 1 or 0),
       radius=g.Size.Magnitude*.55,speed=2.4,size0=tier.OrbitSize,size1=tier.OrbitSize,life=1,pos=g.Position})
      table.insert(d.orbits,p)
     end
     local arms={} for _,n in {"LowerArm","UpperArm"} do local part=c:FindFirstChild(side..n) if part then table.insert(arms,part) end end d.arms[side]=arms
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
     if entry.Effect=="Fire" then flame(at,entry.Color,1.2,rng:NextNumber(.5,.8))
     else spark(at,entry.Color,glyphFor[entry.Effect] or "◆",.55,rng:NextNumber(3,6),rng:NextNumber(.6,1)) end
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
    local acc=d.acc[side]
    if g.Parent and acc then
     local sparks=tier.Sparks*d.scale
     local flames=(tier.Flames or (d.fire and 8 or 0))*d.scale
     acc.spark+=dt*(d.fire and not tier.Flames and 0 or sparks) acc.flame+=dt*flames acc.arm+=dt*(tier.ArmFlames or 0)*d.scale
     while acc.spark>=1 do acc.spark-=1 spark(g.Position+unit()*g.Size.X*.45,d.color,d.char,tier.SparkSize,rng:NextNumber(1.6,3)) end
     while acc.flame>=1 do acc.flame-=1 flame(g.Position+unit()*g.Size.X*.35,d.color,(tier.FlameSize or .7)) end
     while acc.arm>=1 do
      acc.arm-=1
      local arms=d.arms[side] local part=#arms>0 and arms[rng:NextInteger(1,#arms)]
      if part and part.Parent then flame((part.CFrame*CFrame.new(rng:NextNumber(-.3,.3)*part.Size.X,rng:NextNumber(-.5,.5)*part.Size.Y,0)).Position,d.color,tier.FlameSize*.75) end
     end
    end
   end
  end
 end
 -- Auras equipadas (cosmético Aura).
 for _,d in cache do
  local a=d.aura
  if a and a.root.Parent then
   a.acc+=dt*a.rate
   while a.acc>=1 do
    a.acc-=1
    local at=a.root.Position+Vector3.new(rng:NextNumber(-1.3,1.3),rng:NextNumber(-2.6,.5),rng:NextNumber(-1.3,1.3))
    if a.effect=="Fire" then flame(at,a.color,.9)
    else spawnFx("glyph",{char=glyphFor[a.effect] or "◆",color=a.color,pos=at,vel=Vector3.new(0,rng:NextNumber(1.5,2.6),0),acc=Vector3.zero,
     life=rng:NextNumber(.7,1.1),size0=.45,size1=0,rot=rng:NextNumber(0,360),spin=rng:NextNumber(-90,90)}) end
   end
  end
 end
 step(dt)
end)
