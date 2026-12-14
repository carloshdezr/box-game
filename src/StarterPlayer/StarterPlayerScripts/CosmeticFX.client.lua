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
-- Efectos de guante y auras estilo anime de pelea (v2 y v3 2026-12-14; v4 el mismo día, Carlos: «serio, que rodee
-- al cuerpo y vaya pegado al guante»). Hojas flipbook de dos capas: orilla de color tenue y cuerpo blanco grisáceo.
-- v4: todo sale de ranuras pegadas a su pieza (FlipFX.Locked, LockedToPart): el aura en un anillo alrededor del
-- cuerpo (atrás, a los lados y adelante) y los efectos del guante en el guante. Al caminar, correr, golpear o
-- esquivar las llamas se mueven con su pieza y ya no se quedan atrás. Colores y transparencias en Cosmetics.Look.
--   aura3: llama alta y puntiaguda (auras, Mítico y fuego).  rayo: chispa eléctrica.  destello: estrella de 4 puntas.
local FlipFX=require(RS.FlipFX)
local Look=C.Look
local rng=Random.new()
local function unit() return rng:NextUnitVector() end
local function between(r) return rng:NextNumber(r[1],r[2]) end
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
-- Llama del aura en una ranura libre del anillo (coordenadas del HumanoidRootPart).
local function auraFlame(a)
 local L=Look.Aura
 local cam=workspace.CurrentCamera.CFrame
 local flat=cam.LookVector*Vector3.new(1,0,1)
 local root=a.root
 a.set:Emit({life=between(L.Life),size=between(L.Size),speed=between(L.Speed),color=a.edge,bodyColor=Look.White,
  place=function(at)
   local th=rng:NextNumber(0,math.pi*2)
   local out=Vector3.new(math.cos(th),0,math.sin(th))
   -- Lado respecto a la cámara: atrás (>0), adelante (<0). Desde arriba todo cuenta como lado.
   local function side(o) return flat.Magnitude>.25 and root.CFrame:VectorToWorldSpace(o):Dot(flat.Unit) or 0 end
   local k=side(out)
   if k<-.35 and rng:NextNumber()>L.Front.Chance then out=-out k=-k end -- pocas adelante: no tapan la cara
   local class=k>.35 and L.Back or (k<-.35 and L.Front or L.Side)
   local pos=Vector3.new(out.X*L.RadiusX,rng:NextNumber(L.Low,L.High),out.Z*L.RadiusZ)
   if class==L.Front then pos=Vector3.new(pos.X,math.min(pos.Y,L.Low+.9),pos.Z) end -- adelante solo a la altura de las piernas
   local up=(out*L.Lean+Vector3.yAxis).Unit
   at.CFrame=CFrame.fromMatrix(pos,Vector3.yAxis:Cross(out),up)
   -- De frente a la cámara, girada para que la punta siga la dirección de la llama en pantalla: de lado sube,
   -- desde arriba se abre en corona hacia afuera (la partícula vive 0.3 s: la cámara casi no cambia en ese tiempo).
   local w=root.CFrame:VectorToWorldSpace(up)
   local rot=math.deg(math.atan2(w:Dot(cam.RightVector),w:Dot(cam.UpVector)))
   return {z=class.z,alpha=class.alpha,bodyAlpha=class.body,size=between(L.Size)*class.scale,rot=rot}
  end})
end
-- Rayito eléctrico pequeño alrededor de la silueta (pegado al cuerpo).
local function auraArc(a)
 a.arcs:Emit({life=rng:NextNumber(.08,.14),size=rng:NextNumber(.5,.8),color=a.edge,bodyColor=Look.White,rot=rng:NextNumber(0,360),z=-.4,alpha=.1,bodyAlpha=.25,
  place=function(at) local s=rng:NextInteger(0,1)*2-1 at.CFrame=CFrame.new(s*rng:NextNumber(1,1.45),rng:NextNumber(-2,1.3),rng:NextNumber(-.5,.5)) end})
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
   -- Aura equipada: figuras de su forma que suben alrededor del cuerpo (mismo estilo que los guantes).
   if aura and aura.Effect then
    local L=Look.Aura
    d.aura={edge=mute(aura.Color),effect=aura.Effect,rate=mobile and C.Visual.MobileRate or C.Visual.AuraRate,acc=0,root=r,
     set=FlipFX.Locked(r,"aura3","camera",mobile and L.MobileSlots or L.Slots,true),arcs=FlipFX.Locked(r,"rayo","camera",L.Arcs,true)}
    table.insert(d.items,d.aura.set) table.insert(d.items,d.aura.arcs)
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
 -- Auras equipadas (cosmético Aura): llamas en anillo pegadas al cuerpo y rayitos alrededor.
 for _,d in cache do
  local a=d.aura
  if a and a.root.Parent then
   a.acc+=dt*a.rate
   while a.acc>=1 do
    a.acc-=1
    auraFlame(a)
    if rng:NextNumber()<.4 then auraArc(a) end
   end
  end
 end
end)
