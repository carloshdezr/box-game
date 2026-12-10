-- IK de dos huesos al crear KeyframeSequences; Animator reproduce los cuadros.
-- Objetivos relativos a la cara, no al ancho de hombros: sirve en Flaco y Bestia.
local Config=require(script.Parent.Config.BoxingMotion)
local Character=require(script.Parent.Config.Character)
local Catalog=require(script.Parent.Config.BoxerCatalog)
local Physique=require(script.Parent.Config.Physique)
local Clearance=require(script.Parent.BodyClearance)
local Motion={Names={Guardia=true,Bloqueo=true,CaminarPelea=true,CaminarBloqueo=true}}
local function angles(x,y,z) return CFrame.Angles(math.rad(x or 0),math.rad(y or 0),math.rad(z or 0)) end
local function joint(character,name)
 local spec=Character.Joints[name]
 if character then
  local motor=character[spec[2]][name]
  return {C0=motor.C0,C1=motor.C1}
 end
 -- Exportación sin modelo: medidas del modelo B en Flaco.
 local function attachment(part)
  local a=Character.Parts[part].Attachments[spec[3]]
  local scale=Character.FixedScale[part] and Vector3.one or Vector3.new(Physique.Levels[1].Width,Physique.Levels[1].Height,Physique.Levels[1].Depth)*Character.BaseScale
  return CFrame.new(Vector3.new(a[1],a[2],a[3])*scale)
 end
 return {C0=attachment(spec[1]),C1=attachment(spec[2])}
end
local function rotate(from,to)
 local a,b=from.Unit,to.Unit
 local axis=a:Cross(b)
 if axis.Magnitude<0.00001 then return a:Dot(b)>0 and CFrame.identity or CFrame.Angles(math.pi,0,0) end
 return CFrame.fromAxisAngle(axis.Unit,math.acos(math.clamp(a:Dot(b),-1,1)))
end
-- swing: radianes que el codo se abre hacia afuera alrededor de la línea hombro→guante (0 = codo abajo).
local function arm(character,side,target,swing)
 local shoulder,elbow,wrist=joint(character,side.."Shoulder"),joint(character,side.."Elbow"),joint(character,side.."Wrist")
 local start=shoulder.C0.Position
 local upper=elbow.C0.Position-shoulder.C1.Position
 local lower=wrist.C0.Position-elbow.C1.Position
 local handRotation=CFrame.Angles(0,0,math.pi)
 local hand=character and character[side.."Hand"]
 local spec=Character.Parts[side.."Hand"]
 local grip=hand and hand[side.."GripAttachment"].CFrame or CFrame.new(unpack(spec.Attachments[side.."GripAttachment"]))
 if not hand then
  local factor=Vector3.new(Physique.Levels[1].Width,Physique.Levels[1].Height,Physique.Levels[1].Depth)*Character.BaseScale
  grip=CFrame.new(grip.Position*factor)*grip.Rotation
 end
 -- El objetivo es el CENTRO del guante, no la muñeca.
 local gloveOffset=(grip*CFrame.new(unpack(Catalog.GloveOffset))).Position
 target=target-handRotation*(gloveOffset-wrist.C1.Position)
 local reach=target-start
 local length=math.clamp(reach.Magnitude,math.abs(upper.Magnitude-lower.Magnitude)+.001,upper.Magnitude+lower.Magnitude-.001)
 local forward=reach.Unit
 local along=(upper.Magnitude^2-lower.Magnitude^2+length^2)/(2*length)
 local inward=side=="Left" and 1 or -1
 local pole=Vector3.new(inward*(Config.ElbowIn or 0),-1,-(Config.ElbowForward or .2))
 pole=(pole-forward*pole:Dot(forward)).Unit
 if swing and swing~=0 then
  local outward=Vector3.new(side=="Left" and -1 or 1,0,0)
  outward=outward-forward*outward:Dot(forward)
  if outward.Magnitude>1e-4 then
   outward=(outward-pole*outward:Dot(pole)).Unit
   pole=(pole*math.cos(swing)+outward*math.sin(swing)).Unit
  end
 end
 local bend=start+forward*along+pole*math.sqrt(math.max(0,upper.Magnitude^2-along^2))
 target=start+forward*length
 local r1,r2=rotate(upper,bend-start),rotate(lower,target-bend)
 local upperCF=CFrame.new(start-r1*shoulder.C1.Position)*r1
 local lowerCF=CFrame.new(bend-r2*elbow.C1.Position)*r2
 local handCF=CFrame.new(target-handRotation*wrist.C1.Position)*handRotation
 return shoulder.C0:Inverse()*upperCF*shoulder.C1,(upperCF*elbow.C0):Inverse()*lowerCF*elbow.C1,(lowerCF*wrist.C0):Inverse()*handCF*wrist.C1
end
-- Espacio (studs) entre un guante y la cara. La cabeza se aproxima con un elipsoide centrado un poco abajo
-- del centro de la malla (el pelo hace la malla más alta que la cara). point = centro del guante en el
-- espacio de la cabeza. Negativo = el guante se mete en la cara.
function Motion.FaceGap(head,point,radius)
 local face=head:FindFirstChild("FaceFrontAttachment")
 local center=Vector3.new(0,-head.Size.Y*Config.FaceDrop,0)
 local half=Vector3.new(head.Size.X*Config.FaceHalfWidth,head.Size.Y*Config.FaceHalfHeight,face and math.abs(face.Position.Z) or head.Size.Z/2)
 local relative=point-center
 local q=relative/half
 if q.Magnitude<1e-4 then return -radius-half.Z end
 local surface=relative/q.Magnitude
 return (relative-surface).Magnitude*(q.Magnitude>=1 and 1 or -1)-radius
end
-- Corrige una KeyframeSequence para este personaje: si en algún cuadro un guante se mete en la cara
-- (cabeza grande del modelo B), gira el brazo entero desde el hombro hacia afuera lo justo para dejar
-- Config.FaceClearance de espacio. No cambia tiempos ni el resto del cuerpo.
function Motion.ClearFace(sequence,character)
 local gloves=character and character:FindFirstChild("BoxingGloves")
 local head=character and character:FindFirstChild("Head")
 if not gloves or not head then return sequence end
 local function motor(name)
  local spec=Character.Joints[name]
  local child=character:FindFirstChild(spec[2])
  return child and child:FindFirstChild(name),spec[2]
 end
 local neck=motor("Neck")
 if not neck then return sequence end
 for _,keyframe in ipairs(sequence:GetKeyframes()) do
  local function transform(part)
   local pose=keyframe:FindFirstChild(part,true)
   return pose and pose:IsA("Pose") and pose.Weight>0 and pose.CFrame or CFrame.identity,pose
  end
  -- Todo se calcula en el espacio del torso de arriba (hombros y cuello cuelgan de él).
  local upperToHead=neck.C0*transform("Head")*neck.C1:Inverse()
  local center=upperToHead*Vector3.new(0,-head.Size.Y*Config.FaceDrop,0)
  for _,side in ipairs({"Left","Right"}) do
   local glove=gloves:FindFirstChild(side.."Glove")
   local shoulder,upperName=motor(side.."Shoulder")
   local elbow,lowerName=motor(side.."Elbow")
   local wrist,handName=motor(side.."Wrist")
   local weld=glove and glove:FindFirstChild("HandAttachment")
   local shoulderT,shoulderPose=transform(upperName)
   if weld and shoulder and elbow and wrist and shoulderPose and shoulderPose.Weight>0 then
    local radius=math.max(glove.Size.X,glove.Size.Y,glove.Size.Z)/2
    local function gloveAt(armCF)
     local hand=armCF*elbow.C0*transform(lowerName)*elbow.C1:Inverse()*wrist.C0*transform(handName)*wrist.C1:Inverse()
     return hand*weld.C0.Position
    end
    local armCF=shoulder.C0*shoulderT*shoulder.C1:Inverse()
    local point=gloveAt(armCF)
    local gap=Motion.FaceGap(head,upperToHead:PointToObjectSpace(point),radius)
    if gap<Config.FaceClearance then
     local pivot=shoulder.C0.Position
     local axis=(center-pivot):Cross(point-pivot)
     if axis.Magnitude<1e-4 then axis=Vector3.new(0,1,0) end
     axis=axis.Unit
     local fixed=armCF
     for step=1,Config.FaceMaxSteps do
      local turn=CFrame.new(pivot)*CFrame.fromAxisAngle(axis,math.rad(step*Config.FaceStepDegrees))*CFrame.new(-pivot)
      fixed=turn*armCF
      if Motion.FaceGap(head,upperToHead:PointToObjectSpace(gloveAt(fixed)),radius)>=Config.FaceClearance then break end
     end
     shoulderPose.CFrame=shoulder.C0:Inverse()*fixed*shoulder.C1
    end
   end
  end
 end
 return sequence
end
-- Clave de forma: si cambia el torso, los brazos o la cabeza, se rehacen guardia y pasos (y la corrección de cara).
function Motion.Key(character)
 local parts={"UpperTorso","LeftUpperArm","LeftLowerArm","Head","LeftUpperLeg"}
 local key={}
 for _,name in ipairs(parts) do
  local part=character:FindFirstChild(name)
  local size=part and part.Size or Vector3.zero
  key[#key+1]=string.format("%.3f/%.3f/%.3f",size.X,size.Y,size.Z)
 end
 return table.concat(key,"|")
end
function Motion.Build(name,character,hierarchy,priority)
 local jointOf={}
 for _,bone in ipairs(hierarchy) do if bone[3] then jointOf[bone[1]]=bone[3] end end
 local sequence=Instance.new("KeyframeSequence")
 sequence.Name,sequence.Loop,sequence.Priority=name,true,priority
 local walking=name=="CaminarPelea" or name=="CaminarBloqueo"
 local blocking=name=="Bloqueo" or name=="CaminarBloqueo"
 local duration=walking and Config.WalkSeconds or Config.GuardSeconds
 local neck=joint(character,"Neck")
 local headCF=neck.C0*neck.C1:Inverse()
 local face=character and character.Head.FaceFrontAttachment.Position
  or Vector3.new(unpack(Character.Parts.Head.Attachments.FaceFrontAttachment))
 -- Pose de cada muestra (cuerpo y objetivo de cada guante).
 local samples={}
 for i=0,Config.Samples do
  local phase=(i%Config.Samples)/Config.Samples*math.pi*2
  local sway,bob=math.sin(phase),math.cos(phase*2)
  local step=walking and math.sin(phase)*Config.StepAngle or 0
  local pose={
   Root=CFrame.new(Config.WeightShift*sway,-Config.Crouch+Config.Bounce*bob,0)*angles(0,-8,0),
   Waist=angles(-Config.WaistLean,2*sway,1.2*sway),Neck=angles(Config.WaistLean,0,-sway),
   LeftHip=angles(Config.HipBend+step,0,-3),RightHip=angles(Config.HipBend-step,0,3),
   LeftKnee=angles(-Config.KneeBend-(walking and math.max(0,sway)*Config.StepKnee or 2*bob)),
   RightKnee=angles(-Config.KneeBend-(walking and math.max(0,-sway)*Config.StepKnee or 2*bob)),
   LeftAnkle=angles(Config.KneeBend-Config.HipBend-step),RightAnkle=angles(Config.KneeBend-Config.HipBend+step),
  }
  local targets={}
  for _,side in ipairs({"Left","Right"}) do
   local sign=side=="Left" and -1 or 1
   local height=blocking and Config.GloveHeight or Config.ReadyGloveHeight
   local separation=blocking and Config.GloveHalfSeparation or Config.ReadyGloveHalfSeparation
   local forward=blocking and Config.GloveForward or Config.ReadyGloveForward
   targets[side]=headCF*(face+Vector3.new(sign*separation,height+Config.GloveBob*sway*sign,-forward))
  end
  samples[i]={pose=pose,targets=targets}
 end
 -- Brazos fuera del cuerpo (BodyClearance): si el codo o el antebrazo se meten en el pecho, primero se abre el
 -- codo de a poco y, si no alcanza, los guantes se separan un poco (y suben la mitad de eso), como un boxeador de
 -- pecho ancho. Adelantarlos no sirve: el brazo ya va casi estirado. Se usa el mismo ajuste en toda la animación
 -- (el que pide la muestra más exigente) para que la guardia no tiemble.
 local function place(sample,side,widen,swing)
  local sign=side=="Left" and -1 or 1
  local moved=sample.targets[side]+headCF.Rotation*Vector3.new(sign*widen,widen*Config.GuardLift,0)
  local pose=sample.pose
  pose[side.."Shoulder"],pose[side.."Elbow"],pose[side.."Wrist"]=arm(character,side,moved,math.rad(swing))
 end
 local function margin(sample,side)
  local function transform(part) return sample.pose[jointOf[part]] or CFrame.identity end
  return (Clearance.ArmGap(character,Clearance.Solve(character,transform),side))
 end
 local pushes,swings={},{}
 for widen=0,Config.GuardMaxWiden+1e-6,Config.GuardWidenStep do
  for swing=0,Config.GuardMaxSwing,Config.GuardSwingStep do pushes[#pushes+1]=widen swings[#swings+1]=swing end
 end
 for _,side in ipairs({"Left","Right"}) do
  local need=1
  if character then
   for i=0,Config.Samples do
    local sample=samples[i]
    -- La primera combinación (menos cambio) que despeja; si ninguna, la que deja más margen.
    local bestK,bestMargin=need,-math.huge
    for k=need,#pushes do
     place(sample,side,pushes[k],swings[k])
     local value=margin(sample,side)
     if value>=0 then bestK=k break end
     if value>bestMargin then bestK,bestMargin=k,value end
    end
    need=bestK
   end
  end
  for i=0,Config.Samples do place(samples[i],side,pushes[need],swings[need]) end
 end
 for i=0,Config.Samples do
  local pose=samples[i].pose
  local frame=Instance.new("Keyframe")
  frame.Time=i/Config.Samples*duration
  local tree={}
  for _,bone in ipairs(hierarchy) do
   local p=Instance.new("Pose")
   p.Name,p.CFrame,p.Weight=bone[1],pose[bone[3]] or CFrame.identity,bone[2] and 1 or 0
   p.EasingStyle=Enum.PoseEasingStyle.Linear
   p.Parent=bone[2] and tree[bone[2]] or frame
   tree[bone[1]]=p
  end
  sequence:AddKeyframe(frame)
 end
 return sequence
end
return Motion
