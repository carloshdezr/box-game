-- IK de dos huesos al crear KeyframeSequences; Animator reproduce los cuadros.
-- Objetivos relativos a la cara, no al ancho de hombros: sirve en Flaco y Bestia.
local Config=require(script.Parent.Config.BoxingMotion)
local Character=require(script.Parent.Config.Character)
local Catalog=require(script.Parent.Config.BoxerCatalog)
local Physique=require(script.Parent.Config.Physique)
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
local function arm(character,side,target)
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
 local pole=Vector3.new(0,-1,-.2)
 pole=(pole-forward*pole:Dot(forward)).Unit
 local bend=start+forward*along+pole*math.sqrt(math.max(0,upper.Magnitude^2-along^2))
 target=start+forward*length
 local r1,r2=rotate(upper,bend-start),rotate(lower,target-bend)
 local upperCF=CFrame.new(start-r1*shoulder.C1.Position)*r1
 local lowerCF=CFrame.new(bend-r2*elbow.C1.Position)*r2
 local handCF=CFrame.new(target-handRotation*wrist.C1.Position)*handRotation
 return shoulder.C0:Inverse()*upperCF*shoulder.C1,(upperCF*elbow.C0):Inverse()*lowerCF*elbow.C1,(lowerCF*wrist.C0):Inverse()*handCF*wrist.C1
end
function Motion.Key(character)
 local torso=character.UpperTorso.Size
 return string.format("%.4f/%.4f/%.4f",torso.X,torso.Y,torso.Z)
end
function Motion.Build(name,character,hierarchy,priority)
 local sequence=Instance.new("KeyframeSequence")
 sequence.Name,sequence.Loop,sequence.Priority=name,true,priority
 local walking=name=="CaminarPelea" or name=="CaminarBloqueo"
 local blocking=name=="Bloqueo" or name=="CaminarBloqueo"
 local duration=walking and Config.WalkSeconds or Config.GuardSeconds
 local neck=joint(character,"Neck")
 local headCF=neck.C0*neck.C1:Inverse()
 local face=character and character.Head.FaceFrontAttachment.Position
  or Vector3.new(unpack(Character.Parts.Head.Attachments.FaceFrontAttachment))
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
  for _,side in ipairs({"Left","Right"}) do
   local sign=side=="Left" and -1 or 1
   local height=blocking and Config.GloveHeight or Config.ReadyGloveHeight
   local separation=blocking and Config.GloveHalfSeparation or Config.ReadyGloveHalfSeparation
   local forward=blocking and Config.GloveForward or Config.ReadyGloveForward
   local target=headCF*(face+Vector3.new(sign*separation,height+Config.GloveBob*sway*sign,-forward))
   pose[side.."Shoulder"],pose[side.."Elbow"],pose[side.."Wrist"]=arm(character,side,target)
  end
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
