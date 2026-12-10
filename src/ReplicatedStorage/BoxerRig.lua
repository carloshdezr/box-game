-- Arma el boxeador del juego (Config/Character.lua). El servidor crea una plantilla con las mallas y
-- texturas al arrancar y la deja en ReplicatedStorage; jugadores, NPC y la vista previa del creador la clonan.
-- Todos usan la misma ropa: el color elegido por cada jugador va en los guantes y en el cinturón.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local AssetService=game:GetService("AssetService")
local Config=script.Parent.Config
local Appearance=require(Config.Appearance)
local Physique=require(Config.Physique)
local Catalog=require(Config.BoxerCatalog)
local Character=require(Config.Character)
local Settings=require(Config.Boxer)
local Cosmetics=require(Config.Cosmetics)
local Rig={}
-- Especificaciones extra de personaje por nombre (atributo «Personaje» del modelo). Solo las usa la vista
-- previa de candidatos en Studio (StudioDebug «Candidato»); el juego usa Config/Character.
Rig.Specs={}
local function specFor(model)
 return (model and Rig.Specs[model:GetAttribute("Personaje")]) or Character
end
local TEMPLATE="BoxeadorPlantilla"
local building=false

local function vec(t) return Vector3.new(t[1],t[2],t[3]) end
local function rotation(t) return #t==12 and CFrame.new(table.unpack(t)).Rotation or CFrame.identity end
local function key(choice) return tostring(choice.Shorts) end
local function playerColor(choice)
 local entry=Appearance.Shorts[(choice or Appearance.Default).Shorts] or Appearance.Shorts[Appearance.Default.Shorts]
 return Color3.fromRGB(table.unpack(entry.Color))
end
local function asset(id) return Content.fromUri("rbxassetid://"..id) end

local function build()
 local model=Instance.new("Model")
 model.Name=TEMPLATE
 local root=Instance.new("Part")
 root.Name,root.Size,root.Transparency=("HumanoidRootPart"),vec(Character.RootSize),1
 root.CanCollide,root.CanTouch,root.CanQuery=true,false,true
 root.TopSurface,root.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
 local rootAttachment=Instance.new("Attachment")
 rootAttachment.Name,rootAttachment.Position,rootAttachment.Parent="RootRigAttachment",vec(Character.RootAttachment),root
 -- RootRigAttachment joins the skeleton; combat requires a separate actuator attachment.
 local movementAttachment=Instance.new("Attachment")
 movementAttachment.Name,movementAttachment.Parent="RootAttachment",root
 root.Parent=model
 model.PrimaryPart=root
 local looks=ReplicatedStorage:FindFirstChild("AparienciaBoxeador")
 if not looks then warn("BoxerRig: falta ReplicatedStorage.AparienciaBoxeador; se usa la textura simple") end
 for name,spec in pairs(Character.Parts) do
  local part=AssetService:CreateMeshPartAsync(asset(spec.Mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  part.Name,part.Size=name,vec(spec.Size)
  part.CFrame=root.CFrame*CFrame.new(vec(spec.Position))
  -- Solo la raíz choca (la cabeza es grande y se atoraría con las cuerdas); el Humanoid sostiene el cuerpo.
  part.CanCollide,part.CanTouch,part.CanQuery=false,false,true
  -- Los scripts del juego no pueden escribir una SurfaceAppearance (solo plugins), pero sí clonarla: vienen
  -- hechas en AparienciaBoxeador.model.json. Respaldo: la textura de color en la malla (se ve con manchas).
  local surface=looks and looks:FindFirstChild(name)
  if surface then
   local copy=surface:Clone()
   -- La textura de la cara viene más clara y anaranjada que la del cuerpo: se tiñe para igualar el tono
   -- (Config/Character.lua → SkinMatch, medido promediando la piel de cada textura).
   if Character.SkinMatch and Character.SkinMatch[name] then copy.Color=Character.SkinMatch[name] end
   copy.Parent=part
  else part.TextureID="rbxassetid://"..spec.Color end
  for attachmentName,t in pairs(spec.Attachments) do
   local attachment=Instance.new("Attachment")
   attachment.Name,attachment.CFrame=attachmentName,CFrame.new(vec(t))*rotation(t)
   attachment.Parent=part
  end
  part.Parent=model
 end
 for jointName,joint in pairs(Character.Joints) do
  local parent,child=model[joint[1]],model[joint[2]]
  local motor=Instance.new("Motor6D")
  motor.Name,motor.Part0,motor.Part1=jointName,parent,child
  motor.C0,motor.C1=parent[joint[3]].CFrame,child[joint[3]].CFrame
  motor.Parent=child
 end
 local humanoid=Instance.new("Humanoid")
 humanoid.RigType,humanoid.HipHeight=Enum.HumanoidRigType.R15,Character.HipHeight
 humanoid.AutomaticScalingEnabled=false
 humanoid.Parent=model
 return model
end

-- Plantilla compartida. Solo el servidor la construye; el cliente espera a que aparezca.
function Rig.Template()
 local existing=ReplicatedStorage:FindFirstChild(TEMPLATE)
 if existing then return existing end
 -- En Edit de Studio (herramientas de revisión) no hay servidor: se arma ahí mismo.
 local editing=RunService:IsStudio() and not RunService:IsRunning()
 if not RunService:IsServer() and not editing then
  local template=ReplicatedStorage:WaitForChild(TEMPLATE,30)
  if not template then error("La plantilla del boxeador no llegó") end
  return template
 end
 if building then
  repeat task.wait() until not building
  return Rig.Template()
 end
 building=true
 local ok,model=pcall(build)
 building=false
 if not ok then error("No se pudo armar el boxeador: "..tostring(model)) end
 model.Parent=ReplicatedStorage
 return model
end

function Rig.Gloves(model)
 local old=model:FindFirstChild("BoxingGloves")
 if old then old:Destroy() end
 local folder=Instance.new("Folder")
 folder.Name,folder.Parent="BoxingGloves",model
 local color=model:GetAttribute("ColorJugador") or Color3.fromRGB(table.unpack(Catalog.GloveColor))
 for _,side in ipairs({"Left","Right"}) do
  local hand=model:FindFirstChild(side.."Hand")
  if hand then
   local grip=hand:FindFirstChild(side.."GripAttachment")
   if not grip then
    grip=Instance.new("Attachment")
    grip.Name,grip.Parent=side.."GripAttachment",hand
   end
   local scale=math.clamp(hand.Size.X/0.6,0.85,Catalog.GloveMaximumScale)*specFor(model).GloveScale
   local size=Vector3.new(table.unpack(Catalog.GloveSize))*scale
   -- Marco del guante en el espacio de la mano: -Z hacia los nudillos, +Z hacia la muñeca, +Y del lado del pulgar.
   local center=(grip.CFrame*CFrame.new(table.unpack(Catalog.GloveOffset))).Position
   local wrist=hand:FindFirstChild(side.."WristRigAttachment")
   local back=wrist and (wrist.Position-center) or Vector3.new(0,1,0)
   if back.Magnitude<0.01 then back=Vector3.new(0,1,0) end
   local up=Vector3.new(0,0,-1)
   if math.abs(up:Dot(back.Unit))>0.95 then up=Vector3.new(1,0,0) end
   local frame=CFrame.lookAt(center,center-back.Unit,up)
   local function piece(name,shape,pieceSize,offset,pieceColor)
    local p=Instance.new("Part")
    p.Name,p.Size,p.Color,p.Material=name,pieceSize,pieceColor,Enum.Material.SmoothPlastic
    p.CanCollide,p.CanTouch,p.CanQuery,p.Massless=false,false,false,true
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType,mesh.Parent=shape,p
    local weld=Instance.new("Weld")
    weld.Name,weld.Part0,weld.Part1="HandAttachment",hand,p
    weld.C0=frame*offset
    p.CFrame=hand.CFrame*weld.C0
    weld.Parent,p.Parent=p,folder
    return p
   end
   piece(side.."Glove",Enum.MeshType.Sphere,size,CFrame.identity,color)
   local thumb=Catalog.Thumb
   piece(side.."GlovePulgar",Enum.MeshType.Sphere,Vector3.new(size.X*thumb.Size,size.Y*thumb.Size,size.Z*thumb.Size*1.6),
    CFrame.new(0,size.Y*thumb.Out,size.Z*thumb.Back)*CFrame.Angles(math.rad(-12),0,0),color)
   local cuff=Catalog.Cuff
   -- El cilindro va a lo largo de X; se gira para que siga el eje del antebrazo.
   piece(side.."GloveMunequera",Enum.MeshType.Cylinder,Vector3.new(size.Z*cuff.Length,size.X*cuff.Width,size.X*cuff.Width),
    CFrame.new(0,0,size.Z*cuff.Back)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(table.unpack(cuff.Color)))
   -- Ribete azul eléctrico (como el pelo del personaje) sobre la muñequera blanca; no cambia con el color.
   local trim=Catalog.Trim
   if trim then
    local ribbon=piece(side.."GloveRibete",Enum.MeshType.Cylinder,Vector3.new(size.Z*trim.Length,size.X*cuff.Width*trim.Width,size.X*cuff.Width*trim.Width),
     CFrame.new(0,0,size.Z*(cuff.Back+cuff.Length*trim.Along))*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(table.unpack(trim.Color)))
    ribbon:SetAttribute("ColorFijo",true)
   end
   if Catalog.HideHands then hand.Transparency=1 end
  end
 end
 Rig.StyleGloves(model)
end

-- Guante cosmético equipado (atributo GuanteEstilo, lo pone el servidor; Config/Cosmetics.lua).
-- Solo cambia el aspecto: color, material, brillo y chispas. La muñequera blanca no cambia.
function Rig.StyleGloves(model)
 local folder=model:FindFirstChild("BoxingGloves")
 if not folder then return end
 local style=Cosmetics.GloveById[model:GetAttribute("GuanteEstilo") or ""]
 local base=model:GetAttribute("ColorJugador") or Color3.fromRGB(table.unpack(Catalog.GloveColor))
 for _,p in ipairs(folder:GetChildren()) do
  if p:IsA("BasePart") and not p.Name:find("Munequera") and not p:GetAttribute("ColorFijo") then
   local color=style and style.Color or base
   local material=(style and style.Neon and Enum.Material.Neon) or (style and style.Material and Enum.Material[style.Material]) or Enum.Material.SmoothPlastic
   p.Color,p.Material=color,material
   p.Transparency=(style and style.Material=="Glass") and 0.25 or 0
   p:SetAttribute("ColorOriginal",nil) p:SetAttribute("MaterialOriginal",nil)
   local sparks=p:FindFirstChild("ChispasGuante")
   if style and style.Particles and not p.Name:find("Pulgar") then
    if not sparks then
     sparks=Instance.new("ParticleEmitter")
     sparks.Name="ChispasGuante"
     sparks.Rate,sparks.Lifetime,sparks.Speed=8,NumberRange.new(0.4,0.8),NumberRange.new(0.5,1.5)
     sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.18),NumberSequenceKeypoint.new(1,0)})
     sparks.LightEmission,sparks.SpreadAngle=1,Vector2.new(180,180)
     sparks.Parent=p
    end
    sparks.Color=ColorSequence.new(style.Particles)
   elseif sparks then sparks:Destroy() end
  end
 end
end

-- Cinturón del color del jugador sobre la cintura blanca de los shorts.
function Rig.Belt(model)
 local torso=model:FindFirstChild("LowerTorso")
 if not torso then return end
 local belt=model:FindFirstChild("Cinturon")
 if not belt then
  belt=Instance.new("Part")
  belt.Name,belt.Material=("Cinturon"),Enum.Material.SmoothPlastic
  belt.CanCollide,belt.CanTouch,belt.CanQuery,belt.Massless=false,false,false,true
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType,mesh.Parent=Enum.MeshType.Cylinder,belt
  local weld=Instance.new("Weld")
  weld.Name,weld.Part0,weld.Part1,weld.Parent="CinturonWeld",torso,belt,belt
  belt.Parent=model
 end
 local spec,scale=specFor(model).Belt,torso.Size/vec(specFor(model).Parts.LowerTorso.Size)
 -- El cilindro va acostado en X; se gira para que quede de pie alrededor de la cintura.
 belt.Size=Vector3.new(spec.Height*scale.Y,torso.Size.X*spec.Width,torso.Size.Z*spec.Depth)
 local weld=belt:FindFirstChild("CinturonWeld")
 weld.C0=CFrame.new(0,spec.Y*scale.Y,0)*CFrame.Angles(0,0,math.pi/2)
 belt.CFrame=torso.CFrame*weld.C0
 belt.Color=model:GetAttribute("ColorJugador") or Color3.fromRGB(table.unpack(Catalog.GloveColor))
end

-- Físico (Flaco → Bestia): ancho, alto y profundidad de cada pieza y de sus puntos de unión.
function Rig.Scale(model,data)
 local Character=specFor(model)
 local level,strength=Physique.Resolve(data)
 local hum=model:FindFirstChildOfClass("Humanoid")
 local root=model:FindFirstChild("HumanoidRootPart")
 if not hum or not root then return end
 local base=Character.BaseScale
 local body=Vector3.new(level.Width+strength,level.Height,level.Depth)*base
 local fixed=Vector3.one*base
 local headScale=Character.HeadScale or 1
 local weights=Character.PhysiqueWeight or {}
 local partScale=Character.PartScale or {}
 -- Factor de cada pieza: el alto del físico lo reciben todas; el ancho y la profundidad, según PhysiqueWeight.
 local function factorFor(name)
  if name=="Head" then return fixed*headScale end
  if Character.FixedScale[name] then return fixed end
  local w=weights[name] or 1
  local f=Vector3.new(1+(level.Width+strength-1)*w,level.Height,1+(level.Depth-1)*w)*base
  local extra=partScale[name]
  return extra and f*vec(extra) or f
 end
 root.Size=vec(Character.RootSize)*body
 local rootAttachment=root:FindFirstChild("RootRigAttachment")
 if rootAttachment then rootAttachment.Position=vec(Character.RootAttachment)*body end
 for name,spec in pairs(Character.Parts) do
  local part=model:FindFirstChild(name)
  if part then
   local factor=factorFor(name)
   part.Size=vec(spec.Size)*factor
   for attachmentName,t in pairs(spec.Attachments) do
    local attachment=part:FindFirstChild(attachmentName)
    if attachment then attachment.CFrame=CFrame.new(vec(t)*factor)*rotation(t) end
   end
  end
 end
 for jointName,joint in pairs(Character.Joints) do
  local parent,child=model:FindFirstChild(joint[1]),model:FindFirstChild(joint[2])
  local motor=child and child:FindFirstChild(jointName)
  if motor and parent then
   motor.C0,motor.C1=parent[joint[3]].CFrame,child[joint[3]].CFrame
  end
 end
 -- Altura de cadera: de la raíz a la suela siguiendo la pierna izquierda ya escalada (en reposo).
 local function y(part,attachment) return model[part][attachment].Position.Y end
 local ok,hip=pcall(function()
  local torso=rootAttachment.Position.Y-y("LowerTorso","RootRigAttachment")
  local knee=torso+y("LowerTorso","LeftHipRigAttachment")-y("LeftUpperLeg","LeftHipRigAttachment")+y("LeftUpperLeg","LeftKneeRigAttachment")
  local ankle=knee-y("LeftLowerLeg","LeftKneeRigAttachment")+y("LeftLowerLeg","LeftAnkleRigAttachment")
  local foot=ankle-y("LeftFoot","LeftAnkleRigAttachment")
  return -(foot-model.LeftFoot.Size.Y/2)-root.Size.Y/2
 end)
 hum.HipHeight=ok and hip or Character.HipHeight*body.Y
 model:SetAttribute("Fisico",level.Name)
 Rig.Gloves(model)
 Rig.Belt(model)
end

-- Cambiar la apariencia solo cambia el color de guantes y cinturón (la ropa es la misma para todos).
function Rig.Dress(model,choice,data)
 if model:GetAttribute("AppearanceKey")==key(choice) then return end
 model:SetAttribute("AppearanceKey",key(choice))
 model:SetAttribute("ColorJugador",playerColor(choice))
 Rig.Gloves(model)
 Rig.Belt(model)
end

-- Lanza al rival hacia atrás un instante (el Humanoid frena la velocidad suelta, por eso va con LinearVelocity).
function Rig.Launch(model,velocity,seconds)
 local root=model:FindFirstChild("HumanoidRootPart")
 local hum=model:FindFirstChildOfClass("Humanoid")
 if not root or not hum then return end
 local att=Instance.new("Attachment")
 att.Name,att.Parent="LanzamientoRemate",root
 local lv=Instance.new("LinearVelocity")
 lv.Attachment0,lv.VectorVelocity,lv.MaxForce=att,velocity,math.huge
 lv.RelativeTo=Enum.ActuatorRelativeTo.World
 lv.Parent=att
 hum.PlatformStand=true
 task.delay(seconds,function()
  att:Destroy()
  if hum.Parent then hum.PlatformStand=false end
 end)
end

function Rig.Create(data)
 local model=Rig.Template():Clone()
 model.Name,model.PrimaryPart="Boxeador",model.HumanoidRootPart
 model.Humanoid.WalkSpeed=Settings.WalkSpeed
 -- No hay salto en el juego: Espacio es esquivar.
 model.Humanoid.UseJumpPower=false
 model.Humanoid.JumpHeight=0
 model.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 -- Sin el control de animación por defecto de Roblox: se mezclaría con las de boxeo.
 local animate=Instance.new("LocalScript")
 animate.Name,animate.Disabled,animate.Parent="Animate",true,model
 local choice=data.Appearance or Appearance.Default
 model:SetAttribute("AppearanceKey",key(choice))
 model:SetAttribute("ColorJugador",playerColor(choice))
 model:SetAttribute("Personaje",Character.Name)
 model:SetAttribute("Boxeador",true)
 Rig.Scale(model,data)
 return model
end

-- Viste un modelo ya armado con otro personaje (mallas y texturas) sin tocar articulaciones, Humanoid ni
-- animaciones. Solo para la vista previa de candidatos en Studio; después hay que llamar a Rig.Scale.
-- looks: carpeta con una SurfaceAppearance por pieza (como AparienciaBoxeador).
function Rig.Restyle(model,spec,looks)
 Rig.Specs[spec.Name]=spec
 for name,partSpec in pairs(spec.Parts) do
  local part=model:FindFirstChild(name)
  if part and part:IsA("MeshPart") then
   local source=AssetService:CreateMeshPartAsync(asset(partSpec.Mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
   part:ApplyMesh(source)
   source:Destroy()
   for _,old in ipairs(part:GetChildren()) do if old:IsA("SurfaceAppearance") then old:Destroy() end end
   local surface=looks and looks:FindFirstChild(name)
   if surface then
    local copy=surface:Clone()
    if spec.SkinMatch and spec.SkinMatch[name] then copy.Color=spec.SkinMatch[name] end
    copy.Parent=part
   end
   for attachmentName,t in pairs(partSpec.Attachments) do
    if not part:FindFirstChild(attachmentName) then
     local attachment=Instance.new("Attachment")
     attachment.Name,attachment.CFrame,attachment.Parent=attachmentName,CFrame.new(vec(t))*rotation(t),part
    end
   end
  end
 end
 model:SetAttribute("Personaje",spec.Name)
end

function Rig.AssemblePreview(model)
 local placed={[model.HumanoidRootPart]=true}
 model.HumanoidRootPart.CFrame=CFrame.identity
 for _=1,18 do
  for _,j in ipairs(model:GetDescendants()) do
   if j:IsA("JointInstance") or j:IsA("AnimationConstraint") then
    local a,b=j.Part0,j.Part1
    if a and b then
     if placed[a] and not placed[b] then b.CFrame=a.CFrame*j.C0*j.C1:Inverse() placed[b]=true
     elseif placed[b] and not placed[a] then a.CFrame=b.CFrame*j.C1*j.C0:Inverse() placed[a]=true end
    end
   end
  end
 end
end
return Rig
