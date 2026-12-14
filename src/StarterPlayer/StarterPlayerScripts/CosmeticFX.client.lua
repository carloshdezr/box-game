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
-- Efectos de guante y auras estilo anime de pelea (v2 2026-12-14, Carlos; v3 el mismo día: auras de llamas altas aura3): hojas flipbook de dos capas (FlipFX.Emit2):
-- la orilla y el contorno con el color del guante, el cuerpo en blanco/gris encima. Bordes duros, formas delgadas y
-- puntiagudas, pocos cuadros. Sin luces, sin humo y nada redondo ni inflado (antes: glifos ◆★ϟ y llamas de Beams).
--   aura: lengua de energía con picos que sube (llamas del Mítico y del fuego, auras y entradas).
--   rayo: chispa eléctrica quebrada (guantes y auras eléctricas).
--   destello: estrella de 4 puntas afilada (chispas, corona del Legendario, estrellas y hielo).
local FlipFX=require(RS.FlipFX)
local rng=Random.new()
local function unit() return rng:NextUnitVector() end
local accentFor={Lightning="rayo",Stars="destello",Ice="destello",Sparks="destello"}
-- Chispa: rayo o destello que salta un poco del guante y desaparece en pocos cuadros.
local function spark(at,color,kind,size,speed,life)
 local sheet=kind=="rayo" and "rayo" or "destello"
 FlipFX.Emit2(sheet,at,{size=size*(sheet=="rayo" and 1.8 or 1.4),life=life or rng:NextNumber(.16,.24),color=color,
  rot=rng:NextNumber(0,360),vel=unit()*speed+Vector3.new(0,speed*.3,0)})
end
-- Llamas v3 (2026-12-14, aura de anime de pelea; hoja aura3): altas y puntiagudas, núcleo blanco opaco, banda media
-- semitransparente y orilla del color con contorno oscuro. Suben rápido y derechas (FacingCameraWorldUp).
-- z: negativo = se dibuja detrás del cuerpo (el aura envuelve la silueta sin tapar al boxeador).
local function flame(at,color,height,life,z,rise)
 rise=rise or rng:NextNumber(3.5,5)
 FlipFX.Emit2("aura3",at,{size=height*1.25,life=life or rng:NextNumber(.24,.32),color=color,orient="up",z=z,
  vel=Vector3.new(rng:NextNumber(-.1,.1)*rise,rise,rng:NextNumber(-.1,.1)*rise)})
end
-- Rayito eléctrico pequeño alrededor del aura (parpadea pocos cuadros).
local function arc(at,color,size)
 FlipFX.Emit2("rayo",at,{size=size,life=rng:NextNumber(.08,.14),color=color,rot=rng:NextNumber(0,360),z=-.2})
end
-- Al conectar (Épico en adelante): destello de su color, chispas y, en el Mítico, llamas.
impactFx=function(burst,tier,mobile)
 local scale=mobile and C.Visual.MobileScale or 1
 local at=burst.at.WorldPosition local color=burst.color
 FlipFX.Emit2("destello",at,{size=(tier.Ring or 2.2)*.8,life=.2,color=color,rot=rng:NextNumber(0,90)})
 for _=1,math.max(2,math.floor(tier.Burst*.4*scale)) do spark(at,color,burst.kind,tier.SparkSize*1.2,rng:NextNumber(5,9),rng:NextNumber(.14,.22)) end
 if tier.Flames then for _=1,math.floor(5*scale) do flame(at+unit()*.4,color,tier.FlameSize,rng:NextNumber(.25,.35)) end end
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
     t.Color=ColorSequence.new(Color3.new(1,1,1),fxColor) -- blanco al frente y el color del guante al final t.LightEmission=0 t.LightInfluence=0
     t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.15),NumberSequenceKeypoint.new(1,1)})
     t.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)}) t.Parent=g
     for _,o in {a,b,t} do table.insert(d.items,o) end table.insert(d.trails,{trail=t,side=side})
     d.gloveParts[side]=g d.acc[side]={spark=rng:NextNumber(),flame=0,arm=0}
     d.bursts[side]={at=a,color=fxColor,kind=d.kind}
     -- Legendario y Mítico: corona de destellos afilados que parpadean girando alrededor del guante.
     -- (v3) Legendario y Mítico: aura de llamas en los guantes (antes: corona de destellos que giraba).
     if tier.Orbit then d.gloveAura=(tier.Flames and 8 or 6) end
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
    local acc=d.acc[side]
    if g.Parent and acc then
     local sparks=tier.Sparks*d.scale
     local flames=(d.gloveAura or (d.fire and 8 or 0))*d.scale
     acc.spark+=dt*(d.fire and not tier.Flames and 0 or sparks) acc.flame+=dt*flames acc.arm+=0 -- (v3: sin llamas en el brazo; tapaban al boxeador)
     while acc.spark>=1 do acc.spark-=1 spark(g.Position+unit()*g.Size.X*.45,d.color,d.kind,tier.SparkSize,rng:NextNumber(1.6,3)) end
     -- Aura del guante: llamas altas detrás del guante (z negativo) y rayitos alrededor.
     while acc.flame>=1 do
      acc.flame-=1
      -- Chicas y lentas: se quedan pegadas al guante (no suben a la cara ni tapan al rival).
      flame(g.Position+unit()*g.Size.X*.2+Vector3.new(0,g.Size.Y*.25,0),d.color,.5*rng:NextNumber(.85,1.15),rng:NextNumber(.18,.24),-.3,rng:NextNumber(.6,1.2))
      if rng:NextNumber()<.3 then arc(g.Position+unit()*g.Size.Magnitude*.5,d.color,.55) end
     end
     while acc.arm>=1 do
      acc.arm-=1
      local arms=d.arms[side] local part=#arms>0 and arms[rng:NextInteger(1,#arms)]
      if part and part.Parent then flame((part.CFrame*CFrame.new(rng:NextNumber(-.3,.3)*part.Size.X,rng:NextNumber(-.5,.5)*part.Size.Y,0)).Position,d.color,tier.FlameSize*.7,nil,-.6) end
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
    -- Aura de anime de pelea (v3): llamas altas y puntiagudas que suben alrededor de todo el cuerpo. Se dibujan
    -- detrás del boxeador (ZOffset negativo): asoman por la silueta y no lo tapan. Rayitos eléctricos alrededor.
    local cam=workspace.CurrentCamera.CFrame
    local right=(cam.RightVector*Vector3.new(1,0,1)).Unit local back=(cam.LookVector*Vector3.new(1,0,1)).Unit
    local at=a.root.Position+right*rng:NextNumber(-1.1,1.1)+back*rng:NextNumber(.3,.8)+Vector3.new(0,rng:NextNumber(-1.4,.4),0)
    flame(at,a.color,rng:NextNumber(2.4,3.4),rng:NextNumber(.24,.34),-2.6)
    if rng:NextNumber()<.45 then
     local side=rng:NextInteger(0,1)*2-1
     arc(a.root.Position+right*side*rng:NextNumber(1,1.5)+Vector3.new(0,rng:NextNumber(-2,1.4),0),a.color,rng:NextNumber(.5,.8))
    end
    local accent=accentFor[a.effect]
    if accent and accent~="rayo" and rng:NextNumber()<.2 then spark(at+right*rng:NextNumber(-.5,.5)+Vector3.new(0,1,0),a.color,accent,.45,rng:NextNumber(1,2)) end
   end
  end
 end
end)
