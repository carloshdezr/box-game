-- Brazos y guantes fuera del cuerpo (2026-12-10). Cada pieza del cuerpo (torso, cadera, cabeza, piernas, pies)
-- se aproxima con su molde (campo de distancias de su malla real, Config/BodyShape.lua); cada
-- brazo, con esferas: guante, antebrazo y codo (punta del brazo; el resto del brazo apoya en el pecho y el
-- hombro como en un cuerpo real y no cuenta).
-- Al armar una animación para un personaje, si en algún cuadro una esfera se mete en el cuerpo, el brazo se gira lo
-- justo para dejar aire (Config/BoxingMotion: BodyClearance…). No cambia tiempos ni el resto del cuerpo.
-- La misma medida la usa tools/review_body.luau para revisar todas las animaciones y físicos.
local Shape=require(script.Parent.Config.BodyShape)
local Config=require(script.Parent.Config.BoxingMotion)
local Clearance={}
Clearance.Hierarchy={
 {"HumanoidRootPart",nil}, {"LowerTorso","HumanoidRootPart","Root"},
 {"UpperTorso","LowerTorso","Waist"}, {"Head","UpperTorso","Neck"},
 {"LeftUpperArm","UpperTorso","LeftShoulder"}, {"LeftLowerArm","LeftUpperArm","LeftElbow"},
 {"LeftHand","LeftLowerArm","LeftWrist"}, {"RightUpperArm","UpperTorso","RightShoulder"},
 {"RightLowerArm","RightUpperArm","RightElbow"}, {"RightHand","RightLowerArm","RightWrist"},
 {"LeftUpperLeg","LowerTorso","LeftHip"}, {"LeftLowerLeg","LeftUpperLeg","LeftKnee"},
 {"LeftFoot","LeftLowerLeg","LeftAnkle"}, {"RightUpperLeg","LowerTorso","RightHip"},
 {"RightLowerLeg","RightUpperLeg","RightKnee"}, {"RightFoot","RightLowerLeg","RightAnkle"},
}
Clearance.Body={"UpperTorso","LowerTorso","Head","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"}

-- Medidas del personaje (articulaciones, tamaños, guantes) leídas una vez; se rehacen si cambia el físico.
local rigs=setmetatable({},{__mode="k"})
local function rigFor(character)
 local key=tostring(character.UpperTorso.Size)..tostring(character.LeftUpperArm.Size)..tostring(character.LeftUpperLeg.Size)
 local rig=rigs[character]
 if rig and rig.key==key then return rig end
 rig={key=key,motor={},size={},body={},side={}}
 for _,bone in ipairs(Clearance.Hierarchy) do
  local child=character:FindFirstChild(bone[1])
  if child then
   rig.size[bone[1]]=child.Size
   local motor=bone[3] and child:FindFirstChild(bone[3])
   if motor then rig.motor[bone[1]]={motor.C0,motor.C1:Inverse(),motor.C1} end
  end
 end
 for _,name in ipairs(Clearance.Body) do
  if rig.size[name] and Shape[name] then
   rig.body[#rig.body+1]={name=name,size=rig.size[name],reach=rig.size[name].Magnitude/2+0.05}
  end
 end
 local gloves=character:FindFirstChild("BoxingGloves")
 for _,side in ipairs({"Left","Right"}) do
  local upper,lower,hand=character[side.."UpperArm"],character[side.."LowerArm"],character[side.."Hand"]
  local glove=gloves and gloves:FindFirstChild(side.."Glove")
  local weld=glove and glove:FindFirstChild("HandAttachment")
  rig.side[side]={
   upper=upper.Name,lower=lower.Name,hand=hand.Name,
   shoulder=upper[side.."Shoulder"],elbow=lower[side.."Elbow"],wrist=hand[side.."Wrist"],
   ru=Config.ArmRadius*math.min(upper.Size.X,upper.Size.Z),rf=Config.ArmRadius*math.min(lower.Size.X,lower.Size.Z),
   glove=weld and weld.C0.Position,gloveRadius=glove and (glove.Size.X+glove.Size.Y+glove.Size.Z)/6+Config.GloveMargin,
  }
 end
 rigs[character]=rig
 return rig
end

-- Campos de distancias del molde, decodificados una vez (Config/BodyShape.lua, tools/cuerpo/molde.py).
local N,Pad=Shape.N,Shape.Pad
local fields={}
for _,name in ipairs(Clearance.Body) do
 local entry=Shape[name]
 if entry then
  local values=table.create(#entry.Data)
  for i=1,#entry.Data do
   local code=string.byte(entry.Data,i)
   if code>92 then code-=1 end
   values[i]=(code-35)*Shape.Step-Shape.Clamp
  end
  fields[name]={values=values,mesh=Vector3.new(entry.Size[1],entry.Size[2],entry.Size[3])}
 end
end
local span=(N-1)/(1+2*Pad)

-- Distancia con signo (studs) de un punto, en el espacio de la pieza, a la superficie real de su malla (escalada
-- al tamaño actual de la pieza). Negativo = adentro. Interpolación trilineal del campo; la distancia se pasa a
-- studs según la escala de la pieza en la dirección de la normal (las piezas se estiran distinto en X, Y y Z).
function Clearance.PartGap(name,size,p)
 local field=fields[name]
 if not field then return math.huge end
 local u=(p/size+Vector3.new(0.5+Pad,0.5+Pad,0.5+Pad))*span
 local cu=Vector3.new(math.clamp(u.X,0,N-1.001),math.clamp(u.Y,0,N-1.001),math.clamp(u.Z,0,N-1.001))
 local outside=((u-cu)/span*size).Magnitude
 local ix,iy,iz=math.floor(cu.X),math.floor(cu.Y),math.floor(cu.Z)
 local fx,fy,fz=cu.X-ix,cu.Y-iy,cu.Z-iz
 local v=field.values
 local base=ix+iy*N+iz*N*N+1
 local c000,c100,c010,c110=v[base],v[base+1],v[base+N],v[base+N+1]
 local c001,c101,c011,c111=v[base+N*N],v[base+N*N+1],v[base+N*N+N],v[base+N*N+N+1]
 local x00,x10=c000+(c100-c000)*fx,c010+(c110-c010)*fx
 local x01,x11=c001+(c101-c001)*fx,c011+(c111-c011)*fx
 local y0,y1=x00+(x10-x00)*fy,x01+(x11-x01)*fy
 local d=y0+(y1-y0)*fz
 -- Gradiente (normal) en el espacio de la malla.
 local gx=((c100-c000)*(1-fy)+(c110-c010)*fy)*(1-fz)+((c101-c001)*(1-fy)+(c111-c011)*fy)*fz
 local gy=(x10-x00)*(1-fz)+(x11-x01)*fz
 local gz=y1-y0
 local mesh=field.mesh
 local n=Vector3.new(gx/mesh.X,gy/mesh.Y,gz/mesh.Z)
 local k=size/mesh
 if n.Magnitude<1e-6 then return d*math.min(k.X,k.Y,k.Z)+outside end
 n=n.Unit
 return d/(n/k).Magnitude+outside
end

-- Esferas de un brazo a partir de las CFrame de las piezas. Devuelve {posición, radio, tipo}.
local function spheres(s,cf)
 local a=cf[s.upper]*s.shoulder.C1.Position
 local e=cf[s.upper]*s.elbow.C0.Position
 local w=cf[s.lower]*s.wrist.C0.Position
 local out={{a:Lerp(e,0.93),s.ru,"Codo"},{e,s.ru,"Codo"},
  {e:Lerp(w,0.3),s.rf,"Antebrazo"},{e:Lerp(w,0.6),s.rf,"Antebrazo"},{e:Lerp(w,0.9),s.rf,"Antebrazo"}}
 if s.glove then out[6]={cf[s.hand]*s.glove,s.gloveRadius,"Guante"} end
 return out
end
function Clearance.ArmSpheres(character,side,cf) return spheres(rigFor(character).side[side],cf) end

local function sphereGap(rig,cf,center,radius)
 local best,bestName=math.huge,nil
 for _,b in ipairs(rig.body) do
  local pcf=cf[b.name]
  if pcf then
   local rel=pcf:PointToObjectSpace(center)
   -- Descarte rápido: lejos de la caja de la pieza.
   if rel.Magnitude<b.reach+radius then
    local gap=Clearance.PartGap(b.name,b.size,rel)-radius
    if gap<best then best,bestName=gap,b.name end
   end
  end
 end
 return best,bestName
end
-- Menor espacio entre una esfera y el cuerpo. Devuelve espacio y pieza tocada.
function Clearance.SphereGap(character,cf,center,radius) return sphereGap(rigFor(character),cf,center,radius) end

local function solve(rig,transform)
 local cf={HumanoidRootPart=CFrame.identity}
 for _,bone in ipairs(Clearance.Hierarchy) do
  local m=rig.motor[bone[1]]
  local parent=bone[2] and cf[bone[2]]
  if m and parent then cf[bone[1]]=parent*m[1]*transform(bone[1])*m[2] end
 end
 return cf
end
-- CFrame de todas las piezas (espacio de la raíz) para un cuadro. transform(parte) = CFrame de su Pose.
function Clearance.Solve(character,transform) return solve(rigFor(character),transform) end

-- Margen de un brazo en un cuadro: espacio menos el mínimo pedido para la pieza que toca (negativo = corregir).
-- Contra el guante el molde del torso queda un poco corto (medido): se pide Config.GloveClearance de más.
local function required(name,kind)
 return (Config.BodyClearanceByPart[name] or Config.BodyClearance)+(kind=="Guante" and Config.GloveClearance or 0)
end
local function armGap(rig,cf,side)
 local worst,where,point=math.huge,nil,nil
 for _,sphere in ipairs(spheres(rig.side[side],cf)) do
  local gap,name=sphereGap(rig,cf,sphere[1],sphere[2])
  local slack=name and gap-required(name,sphere[3]) or gap
  if slack<worst then worst,where,point=slack,{sphere[3],name},sphere[1] end
 end
 return worst,where,point
end
function Clearance.ArmGap(character,cf,side) return armGap(rigFor(character),cf,side) end
-- ¿La animación se mezcla con Parado en el juego? (las de pelea y moverse; las del gym tienen su propia pose).
function Clearance.BlendsWithIdle(name) return name~="Parado" and table.find(Config.BodyBlendClips,name)~=nil end

-- Cadena del brazo (brazo, antebrazo, mano) con otra pose de hombro y de muñeca; lo demás queda igual.
local function withArm(rig,cf,s,upperT,lowerT,handT)
 local out=setmetatable({},{__index=cf})
 local m=rig.motor
 out[s.upper]=cf.UpperTorso*m[s.upper][1]*upperT*m[s.upper][2]
 out[s.lower]=out[s.upper]*m[s.lower][1]*lowerT*m[s.lower][2]
 out[s.hand]=out[s.lower]*m[s.hand][1]*handT*m[s.hand][2]
 return out
end

-- Pose de cada pieza en un cuadro. partner: pose de Parado (en el juego suena debajo de todo: lo que el cuadro no
-- mueve lo pone Parado).
local function poseOf(keyframe,partner)
 local cache={}
 return function(part)
  local value=cache[part]
  if value==nil then
   local pose=keyframe:FindFirstChild(part,true)
   value=pose and pose:IsA("Pose") and pose.Weight>0 and pose.CFrame or (partner and partner[part]) or CFrame.identity
   cache[part]=value
  end
  return value
 end
end

-- Un cuadro y sus mezclas con Parado (al pasar de una animación a otra el juego mezcla las dos poses unos
-- instantes: el brazo queda entre las dos y puede cruzar aunque ninguna de las dos cruce).
local I=CFrame.identity
local function context(rig,keyframe,partner)
 local t=poseOf(keyframe,partner)
 local ctx={cf=solve(rig,t),blends={},t=t}
 if partner then
  for _,w in ipairs(Config.BodyBlendWeights) do
   ctx.blends[#ctx.blends+1]={w=w,cf=solve(rig,function(part) return (partner[part] or I):Lerp(t(part),w) end)}
  end
 end
 ctx.partner=partner
 return ctx
end
-- Peor margen de un brazo en el cuadro y sus mezclas; con upperT/lowerT/handT, con ese brazo en lugar del del cuadro.
local function worstOf(rig,ctx,s,side,upperT,lowerT,handT)
 local cf=upperT and withArm(rig,ctx.cf,s,upperT,lowerT,handT) or ctx.cf
 local gap,where,point=armGap(rig,cf,side)
 local used=ctx.cf
 for _,b in ipairs(ctx.blends) do
  local bcf=b.cf
  if upperT then
   local p=ctx.partner
   bcf=withArm(rig,b.cf,s,(p[s.upper] or I):Lerp(upperT,b.w),(p[s.lower] or I):Lerp(lowerT,b.w),(p[s.hand] or I):Lerp(handT,b.w))
  end
  local g2,w2,p2=armGap(rig,bcf,side)
  if g2<gap then gap,where,point,used=g2,w2,p2,b.cf end
 end
 return gap,where,point,used
end

-- Peor margen de los dos brazos en un cuadro clave (y sus mezclas).
local function keyframeGap(rig,keyframe,partner)
 local ctx=context(rig,keyframe,partner)
 return math.min((worstOf(rig,ctx,rig.side.Left,"Left")),(worstOf(rig,ctx,rig.side.Right,"Right")))
end

-- Cuadro intermedio entre a y b (interpolado lineal, sin marcadores para no repetir eventos como «Impacto»).
local function between(a,b)
 local mid=a:Clone()
 mid.Name,mid.Time="Pose",(a.Time+b.Time)/2
 for _,child in ipairs(mid:GetDescendants()) do
  if child:IsA("KeyframeMarker") then child:Destroy()
  elseif child:IsA("Pose") then
   local other=b:FindFirstChild(child.Name,true)
   if other and other:IsA("Pose") then
    local ca=child.Weight>0 and child.CFrame or CFrame.identity
    local cb=other.Weight>0 and other.CFrame or ca
    child.CFrame=ca:Lerp(cb,0.5)
   end
  end
 end
 return mid
end

local function fixKeyframe(rig,keyframe,hints,partner)
 for _,side in ipairs({"Left","Right"}) do
  local s=rig.side[side]
  local pose=keyframe:FindFirstChild(s.upper,true)
  local lowerPose=keyframe:FindFirstChild(s.lower,true)
  local handPose=keyframe:FindFirstChild(s.hand,true)
  if pose and pose:IsA("Pose") and pose.Weight>0 then
   -- Hasta 3 vueltas: tras girar lejos de una pieza, el brazo puede tocar otra (p. ej. del muslo al torso).
   for _=1,Config.BodyRounds or 3 do
    local ctx=context(rig,keyframe,partner)
    local cf=ctx.cf
    local gap,where,point,used=worstOf(rig,ctx,s,side)
    if gap>=0 then break end
    -- Todo en el espacio del torso de arriba (el hombro cuelga de él); el punto tocado, en la pose donde se tocó.
    local torso=cf.UpperTorso
    local pivot=torso:PointToObjectSpace(cf[s.upper]*s.shoulder.C1.Position)
    local p=used.UpperTorso:PointToObjectSpace(point)
    local center=used.UpperTorso:PointToObjectSpace(used[where[2]].Position)
    -- Torso: se aleja del eje del cuerpo a la altura del punto (no del centro de la pieza).
    if where[2]=="UpperTorso" or where[2]=="LowerTorso" then center=Vector3.new(0,p.Y,0) end
    local away=(center-pivot):Cross(p-pivot)
    local out=side=="Left" and -1 or 1 -- +Z gira el brazo colgado hacia +X (derecha del cuerpo)
    -- Giros posibles: «codo» = el brazo gira alrededor de la línea hombro→muñeca (el guante se queda en su
    -- sitio y solo se abre el codo, como un boxeador real; la mano se compensa para no torcer el guante);
    -- los demás mueven el brazo entero desde el hombro: alejarse de la pieza tocada, abrir hacia afuera,
    -- adelante o atrás. Gana el que despeja con menos cambio (el del codo cuenta menos: casi no se nota), y
    -- se prefiere el que usó el cuadro anterior (dos cuadros seguidos no se corrigen en direcciones distintas).
    local swivel=torso:PointToObjectSpace(cf[s.lower]*s.wrist.C0.Position)-pivot
    local canSwivel=handPose and handPose:IsA("Pose") and handPose.Weight>0 and swivel.Magnitude>1e-3
    local options={}
    if canSwivel then
     options[#options+1]={swivel.Unit,true,"codo+"}
     options[#options+1]={-swivel.Unit,true,"codo-"}
    end
    if away.Magnitude>1e-4 then options[#options+1]={away.Unit,false,"lejos"} end
    for i,axis in ipairs({Vector3.new(0,0,out),Vector3.new(1,0,0),Vector3.new(-1,0,0)}) do
     options[#options+1]={axis,false,({"afuera","adelante","atras"})[i]}
    end
    local base=pose.CFrame
    local lowerT=ctx.t(s.lower)
    local handBase=ctx.t(s.hand)
    local handWorld=cf[s.hand]
    local m=rig.motor
    local function try(option,step)
     local axis=s.shoulder.C0:VectorToObjectSpace(option[1])
     local candidate=CFrame.fromAxisAngle(axis,math.rad(step*Config.BodyStepDegrees))*base
     local hand=handBase
     if option[2] then
      -- La mano conserva su giro en el mundo: se recalcula la muñeca con el antebrazo ya movido.
      local upperCF=cf.UpperTorso*m[s.upper][1]*candidate*m[s.upper][2]
      local lowerCF=upperCF*m[s.lower][1]*lowerT*m[s.lower][2]
      hand=(lowerCF*m[s.hand][1]):Inverse()*handWorld*m[s.hand][3]
     end
     return (worstOf(rig,ctx,s,side,candidate,lowerT,hand)),candidate,hand
    end
    local best,bestHand,bestGap,bestCost,bestLabel=base,handBase,gap,math.huge,nil
    local coarse=Config.BodyCoarseSteps
    for _,option in ipairs(options) do
     local weight=(option[2] and Config.BodySwivelCost or 1)*(hints[side]==option[3] and 0.5 or 1)
     -- De grueso a fino: pasos de Config.BodyCoarseSteps y, al despejar, se busca el ángulo justo hacia atrás.
     for step=coarse,Config.BodyMaxSteps,coarse do
      if (step-coarse+1)*weight>=bestCost then break end
      local test,candidate,hand=try(option,step)
      if test>=0 then
       local found,foundGap,foundHand=step,test,hand
       for back=step-1,step-coarse+1,-1 do
        local t2,c2,h2=try(option,back)
        if t2<0 then break end
        found,foundGap,foundHand,candidate=back,t2,h2,c2
       end
       if found*weight<bestCost then best,bestHand,bestGap,bestCost,bestLabel=candidate,foundHand,foundGap,found*weight,option[3] end
       break
      end
      if bestCost==math.huge and test>bestGap then best,bestHand,bestGap=candidate,hand,test end
     end
    end
    pose.CFrame=best
    if canSwivel then handPose.CFrame=bestHand end
    if bestLabel then hints[side]=bestLabel end
    if best==base then break end
   end
  end
 end
end

-- partner (opcional): pose de Parado del mismo personaje; el cuadro se revisa también mezclado con ella.
function Clearance.Fix(sequence,character,partner,checkpoint)
 if not character or not character:FindFirstChild("UpperTorso") then return sequence end
 local rig=rigFor(character)
 -- En orden de tiempo, y cada cuadro prefiere el giro que usó el anterior.
 local hints={}
 local chosen={} -- giro elegido en cada cuadro (los intermedios parten del de su cuadro anterior)
 local ordered=sequence:GetKeyframes()
 table.sort(ordered,function(a,b) return a.Time<b.Time end)
 for _,keyframe in ipairs(ordered) do
  if checkpoint then checkpoint() end
  fixKeyframe(rig,keyframe,hints,partner)
  chosen[keyframe]=table.clone(hints)
 end
 -- Entre dos cuadros corregidos el brazo puede pasar por dentro (p. ej. al correr, el guante cruza el muslo):
 -- ahí se agrega un cuadro intermedio corregido (hasta Config.BodyPasses pasadas).
 for _=1,Config.BodyPasses do
  local keys=sequence:GetKeyframes()
  table.sort(keys,function(a,b) return a.Time<b.Time end)
  local added=false
  for i=1,#keys-1 do
   if checkpoint then checkpoint() end
   local mid=between(keys[i],keys[i+1])
   if keyframeGap(rig,mid,partner)<0 then
    local hint=table.clone(chosen[keys[i]] or {})
    fixKeyframe(rig,mid,hint,partner)
    chosen[mid]=hint
    sequence:AddKeyframe(mid)
    added=true
   else mid:Destroy() end
  end
  if not added then break end
 end
 return sequence
end
return Clearance
