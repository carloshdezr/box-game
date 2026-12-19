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
-- Personaje low-poly (Config/CharacterLowPoly.lua): en revisión. Solo se usa en Studio si workspace tiene el
-- atributo PersonajePrueba con su nombre (StudioDebug «LowPoly»); el juego publicado sigue con Config/Character.
-- Igual con otros personajes en prueba que se agreguen a esta lista.
for _,moduleName in ipairs({"CharacterLowPoly"}) do
 local module=Config:FindFirstChild(moduleName)
 if module then
  local ok,spec=pcall(require,module)
  if ok then Rig.Specs[spec.Name]=spec else warn("BoxerRig: "..moduleName,spec) end
 end
end
local function activeSpec()
 local name=RunService:IsStudio() and workspace:GetAttribute("PersonajePrueba")
 return (name and Rig.Specs[name]) or Character
end
local TEMPLATE="BoxeadorPlantilla"
local function templateName(spec) return spec==Character and TEMPLATE or TEMPLATE.."_"..spec.Name:gsub("%W","") end
local building=false

local function vec(t) return Vector3.new(t[1],t[2],t[3]) end
local function rotation(t) return #t==12 and CFrame.new(table.unpack(t)).Rotation or CFrame.identity end
local function key(choice) return tostring(choice.Shorts) end
local function playerColor(choice)
 local entry=Appearance.Shorts[(choice or Appearance.Default).Shorts] or Appearance.Shorts[Appearance.Default.Shorts]
 return Color3.fromRGB(table.unpack(entry.Color))
end
local function asset(id) return Content.fromUri("rbxassetid://"..id) end

local function rgb(t) return Color3.fromRGB(table.unpack(t)) end
local function flatPart(meshId,size,role)
 local part=AssetService:CreateMeshPartAsync(asset(meshId),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
 part.Size,part.Material=size,Enum.Material.SmoothPlastic
 part.CanCollide,part.CanTouch,part.CanQuery,part.Massless=false,false,false,true
 part:SetAttribute("Rol",role)
 return part
end

-- Caja de esquinas redondas: ancho, alto, fondo y radio.
local function roundedBelt(x,y,z,r)
 local parts={}
 local function add(shape,size,cf)
  local p=Instance.new("Part")
  p.Shape,p.Size,p.CFrame,p.Anchored,p.Transparency=shape,size,cf+Vector3.yAxis*900,true,1
  p.Parent=workspace -- la unión exige que las piezas estén en el mundo
  table.insert(parts,p)
 end
 add(Enum.PartType.Block,Vector3.new(x-2*r,y,z),CFrame.identity)
 add(Enum.PartType.Block,Vector3.new(x,y,z-2*r),CFrame.identity)
 for _,sx in {-1,1} do for _,sz in {-1,1} do
  add(Enum.PartType.Cylinder,Vector3.new(y,2*r,2*r),CFrame.new(sx*(x/2-r),0,sz*(z/2-r))*CFrame.Angles(0,0,math.pi/2))
 end end
 local first=table.remove(parts,1)
 local ok,union=pcall(function() return first:UnionAsync(parts,Enum.CollisionFidelity.Box,Enum.RenderFidelity.Precise) end)
 first:Destroy()
 for _,p in parts do p:Destroy() end
 if not ok then warn("BoxerRig: cinturón",union) return nil end
 union.Parent=nil
 union.UsePartColor,union.Anchored,union.Transparency=true,false,0
 union.CanCollide,union.CanTouch,union.CanQuery,union.Massless=false,false,false,true
 return union
end

local function build(Character)
 local model=Instance.new("Model")
 model.Name=templateName(Character)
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
 -- Carpeta con una SurfaceAppearance por pieza (cada personaje puede traer la suya: Character.Looks).
 local looksName=Character.Looks or "AparienciaBoxeador"
 local looks=ReplicatedStorage:FindFirstChild(looksName)
 if not looks and not Character.Flat then warn("BoxerRig: falta ReplicatedStorage."..looksName.."; se usa la textura simple") end
 -- Se solapan las peticiones de las piezas R15. Se ensamblan juntas solo si llegaron todas.
 local meshes,pending,failure={},0,nil
 for name,spec in pairs(Character.Parts) do
  pending+=1
  task.spawn(function()
   local ok,part=pcall(function()
    return AssetService:CreateMeshPartAsync(asset(spec.Mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
   end)
   if ok then meshes[name]=part else failure=part end
   pending-=1
  end)
 end
 for _, info in ipairs(Character.Pieces or {}) do
  pending += 1
  task.spawn(function()
   local ok, piece = pcall(flatPart, info.Mesh, vec(info.Size), info.Role)
   if ok then meshes[info] = piece else failure = piece end
   pending -= 1
  end)
 end
 while pending>0 do task.wait() end
 if failure then
  for _,mesh in meshes do mesh:Destroy() end
  model:Destroy()
  error(failure)
 end
 for name,spec in pairs(Character.Parts) do
  local part=meshes[name]
  part.Name,part.Size=name,vec(spec.Size)
  part.CFrame=root.CFrame*CFrame.new(vec(spec.Position))
  -- Solo la raíz choca (la cabeza es grande y se atoraría con las cuerdas); el Humanoid sostiene el cuerpo.
  part.CanCollide,part.CanTouch,part.CanQuery=false,false,true
  -- Los scripts del juego no pueden escribir una SurfaceAppearance (solo plugins), pero sí clonarla: vienen
  -- hechas en AparienciaBoxeador.model.json. Respaldo: la textura de color en la malla (se ve con manchas).
  local surface=not Character.Flat and looks and looks:FindFirstChild(name)
  if Character.Flat then
   -- Colores planos sin textura: el color lo pone Rig.Paint según el rol de la pieza.
   part.Material=Enum.Material.SmoothPlastic
   part:SetAttribute("Rol",spec.Role)
  elseif surface then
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
 -- Piezas de color soldadas a las piezas R15 (personaje low-poly): Rig.Scale las escala con su pieza.
 if Character.Pieces then
  local folder=Instance.new("Folder")
  folder.Name,folder.Parent="Piezas",model
  for _,info in ipairs(Character.Pieces) do
   local parent=model[info.Part]
   local piece=meshes[info]
   piece.Name=info.Name
   -- Color fijo (personajes con textura: p. ej. la banda de la frente); en el low-poly lo pone Rig.Paint.
   if info.Color then piece.Color=rgb(info.Color) end
   if info.Material then piece.Material=Enum.Material[info.Material] end
   piece:SetAttribute("BaseSize",vec(info.Size))
   piece:SetAttribute("BaseOffset",vec(info.Offset))
   if info.Group then piece:SetAttribute("Grupo",info.Group) piece:SetAttribute("Indice",info.Index) end
   local weld=Instance.new("Weld")
   weld.Name,weld.Part0,weld.Part1,weld.C0="PiezaWeld",parent,piece,CFrame.new(vec(info.Offset))
   piece.CFrame=parent.CFrame*weld.C0
   weld.Parent,piece.Parent=piece,folder
  end
 end
 -- Cinturón de esquinas redondas (unión nativa, sin subir mallas): tapa el dobladillo irregular de la camiseta.
 -- Rig.Belt lo mide; si la unión falla, queda el cilindro de antes.
 local belt=Character.Belt and Character.Belt.Rounded and roundedBelt(table.unpack(Character.Belt.Rounded))
 if belt then
  belt.Name,belt.Material="Cinturon",Enum.Material.Leather
  local weld=Instance.new("Weld")
  weld.Name,weld.Part0,weld.Part1,weld.Parent="CinturonWeld",model.LowerTorso,belt,belt
  local plate=Instance.new("Part")
  plate.Name,plate.Material="Placa",Enum.Material.Leather
  plate.CanCollide,plate.CanTouch,plate.CanQuery,plate.Massless=false,false,false,true
  local hold=Instance.new("Weld")
  hold.Name,hold.Part0,hold.Part1,hold.Parent="PlacaWeld",belt,plate,plate
  plate.Parent,belt.Parent=belt,model
 end
 -- Relleno de piel del hombro (Rig.Scale lo mide): cubre el hueco de la unión con el brazo abajo.
 if Character.Shoulder then
  for _,key in ipairs({"LeftLuz","LeftSombra","RightLuz","RightSombra"}) do
   local side=key:match("^Left") or "Right"
   local ball=Instance.new("Part")
   ball.Name,ball.Color,ball.Material="Hombro"..key,rgb(key:find("Luz") and Character.Shoulder.Color or Character.Shoulder.Shade),Enum.Material.Plastic
   ball.TopSurface,ball.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
   ball.CanCollide,ball.CanTouch,ball.CanQuery,ball.Massless,ball.CastShadow=false,false,false,true,false
   local mesh=Instance.new("SpecialMesh")
   mesh.MeshType,mesh.Parent=Enum.MeshType.Sphere,ball
   local weld=Instance.new("Weld")
   weld.Name,weld.Part0,weld.Part1,weld.Parent="HombroWeld",model[side.."UpperArm"],ball,ball
   ball.Parent=model
  end
 end
 -- Low-poly: Roblox no respeta el Color de las 15 piezas R15 dentro de un Humanoid (las pinta con tono de piel;
 -- probado en Studio 2026-12-10). Las piezas R15 quedan invisibles (solo articulaciones y animación) y su malla se
 -- ve como una pieza soldada encima, igual que las demás piezas de color. Las manos no se ven (van en el guante).
 if Character.Flat then
  local folder=model:FindFirstChild("Piezas")
  for name,spec in pairs(Character.Parts) do
   local parent=model[name]
   parent.Transparency=1
   if not name:find("Hand") then
    local piece=flatPart(spec.Mesh,vec(spec.Size),spec.Role)
    piece.Name="Cuerpo_"..name
    piece:SetAttribute("BaseSize",vec(spec.Size))
    piece:SetAttribute("BaseOffset",Vector3.zero)
    local weld=Instance.new("Weld")
    weld.Name,weld.Part0,weld.Part1="PiezaWeld",parent,piece
    piece.CFrame=parent.CFrame
    weld.Parent,piece.Parent=piece,folder
   end
  end
 end
 -- Moldes de los guantes de malla (se clonan en Rig.Gloves); quedan en ReplicatedStorage, fuera del modelo.
 if Character.Gloves then
  local molds=ReplicatedStorage:FindFirstChild(model.Name.."Guantes") or Instance.new("Folder")
  molds:ClearAllChildren()
  molds.Name=model.Name.."Guantes"
  for _,side in ipairs({"Left","Right"}) do
   local gloves=Character.Gloves[side]
   for _,info in ipairs({{"Guante",gloves.Glove,"Guantes"},{"Munequera",gloves.Cuff,"Munequera"}}) do
    local mold=flatPart(info[2].Mesh,vec(info[2].Size),info[3])
    mold.Name,mold.Parent=info[1]..side,molds
   end
  end
  molds.Parent=ReplicatedStorage
 end
 local humanoid=Instance.new("Humanoid")
 humanoid.RigType,humanoid.HipHeight=Enum.HumanoidRigType.R15,Character.HipHeight
 humanoid.AutomaticScalingEnabled=false
 humanoid.Parent=model
 return model
end

-- Plantilla compartida. Solo el servidor la construye; el cliente espera a que aparezca.
function Rig.Template(spec)
 spec=spec or Character
 local name=templateName(spec)
 local existing=ReplicatedStorage:FindFirstChild(name)
 if existing then return existing end
 -- En Edit de Studio (herramientas de revisión) no hay servidor: se arma ahí mismo.
 local editing=RunService:IsStudio() and not RunService:IsRunning()
 if not RunService:IsServer() and not editing then
  local template=ReplicatedStorage:WaitForChild(name,30)
  if not template then error("La plantilla del boxeador no llegó") end
  return template
 end
 if building then
  repeat task.wait() until not building
  return Rig.Template(spec)
 end
 building=true
 local ok,model=pcall(build,spec)
 building=false
 if not ok then error("No se pudo armar el boxeador: "..tostring(model)) end
 model.Parent=ReplicatedStorage
 return model
end

-- Moldes del guante de malla (Config/BoxerCatalog.GloveMesh): el servidor (o Studio en Edit) los crea una vez en
-- ReplicatedStorage.GuantesMalla; el cliente los espera.
local loadingMolds = false
function Rig.GloveMolds()
 while loadingMolds do task.wait() end
 local folder=ReplicatedStorage:FindFirstChild("GuantesMalla")
 local editing=RunService:IsStudio() and not RunService:IsRunning()
 if not folder and not RunService:IsServer() and not editing then folder=ReplicatedStorage:WaitForChild("GuantesMalla",30) end
 if not folder then
  loadingMolds = true
  folder=Instance.new("Folder") folder.Name="GuantesMalla"
  local pending, failure = 2, nil
  for _,side in ipairs({"Left","Right"}) do
   task.spawn(function()
    local ok, err = pcall(function()
     local p=flatPart(Catalog.GloveMesh[side].Mesh,vec(Catalog.GloveMesh.Size),"Guantes")
     p.Name=side p.Material=Enum.Material.Leather p.Parent=folder
    end)
    if not ok then failure = err end
    pending -= 1
   end)
  end
  while pending > 0 do task.wait() end
  loadingMolds = false
  if failure then folder:Destroy() error(failure) end
  folder.Parent=ReplicatedStorage
 end
 return {Left=folder:WaitForChild("Left"),Right=folder:WaitForChild("Right")}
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
   local meshGloves=specFor(model).Gloves and specFor(model).Gloves[side]
   local molds=meshGloves and ReplicatedStorage:FindFirstChild(templateName(specFor(model)).."Guantes")
   if molds then
    -- Guante de malla (personaje low-poly), uno por lado: crece con el ancho de la mano.
    local k=hand.Size.X/meshGloves.HandWidth
    for _,info in ipairs({{"Guante",side.."Glove",meshGloves.Glove,color},{"Munequera",side.."GloveMunequera",meshGloves.Cuff,nil}}) do
     local p=molds[info[1]..side]:Clone()
     p.Name,p.Size=info[2],vec(info[3].Size)*k
     p.Color=info[4] or model:GetAttribute("Color_Munequera") or rgb(specFor(model).Palette.Munequera)
     local weld=Instance.new("Weld")
     weld.Name,weld.Part0,weld.Part1="HandAttachment",hand,p
     weld.C0=frame*CFrame.new(vec(info[3].Offset)*k)
     p.CFrame=hand.CFrame*weld.C0
     weld.Parent,p.Parent=p,folder
    end
    if Catalog.HideHands then hand.Transparency=1 end
    continue
   end
   local gm=Catalog.GloveMesh
   if gm then
    -- Guante de malla (una pieza: puño, pulgar y muñequera). El diseño lo pone Rig.StyleGloves.
    local mold=Rig.GloveMolds()[side]
    local u=scale*gm.Scale
    local p=mold:Clone()
    p.Name,p.Size=side.."Glove",vec(gm.Size)*u
    p.Color=color
    p:SetAttribute("Malla",true)
    local weld=Instance.new("Weld")
    weld.Name,weld.Part0,weld.Part1="HandAttachment",hand,p
    weld.C0=frame*CFrame.new(vec(gm[side].Center)*u)*CFrame.Angles(0,math.rad(gm.Turn),0)
    p.CFrame=hand.CFrame*weld.C0
    weld.Parent,p.Parent=p,folder
    if Catalog.HideHands then hand.Transparency=1 end
    continue
   end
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
 for _,v in folder:GetChildren() do if v.Name=="GuanteExclusivo" then v:Destroy() end end
 for _,p in ipairs(folder:GetChildren()) do
  if p:IsA("BasePart") and p:GetAttribute("Malla") then
   Rig.GloveLook(p,style,base)
   continue
  end
  if p:IsA("BasePart") and (p.Name=="LeftGlove" or p.Name=="RightGlove") then require(ReplicatedStorage.ExclusiveGloves).Build(p,style,folder) end
  if p:IsA("BasePart") and p.Name:find("Munequera") then p.Material=Enum.Material.Fabric end -- vendas: tela
  if p:IsA("BasePart") and not p.Name:find("Munequera") and not p:GetAttribute("ColorFijo") then
   local color=style and style.Color or base
   -- Sin estilo especial: cuero (2026-12-10, no plástico). Neón, cromo y vidrio siguen siendo de su cosmético.
   local material=(style and style.Neon and Enum.Material.Neon) or (style and style.Material and Enum.Material[style.Material]) or Enum.Material.Leather
   p.Color,p.Material=color,material
   p.Transparency=(style and style.Material=="Glass") and 0.25 or 0
   p:SetAttribute("ColorOriginal",nil) p:SetAttribute("MaterialOriginal",nil)
   local sparks=p:FindFirstChild("ChispasGuante")
   if style and style.Particles and not style.Effect and not p.Name:find("Pulgar") then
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

-- Diseño de un guante de malla: SurfaceAppearance del diseño (Config/Cosmetics, campo Design) desde
-- ReplicatedStorage.AparienciaGuantes; los diseños "base*" se tiñen con el color del guante (alfa = máscara).
-- Brillo: EmissiveTint/EmissiveStrength del cosmético (Glow, GlowStrength).
function Rig.GloveLook(p,style,base)
 local looks=ReplicatedStorage:FindFirstChild("AparienciaGuantes")
 local design=(style and style.Design) or "base"
 local color=style and style.Color or base
 p.Color,p.Material=color,Enum.Material.Leather
 local sa=p:FindFirstChildOfClass("SurfaceAppearance")
 if sa and sa.Name~=design then sa:Destroy() sa=nil end
 if not sa then
  local template=looks and looks:FindFirstChild(design)
  if not template then return end
  sa=template:Clone() sa.Parent=p
 end
 if design:sub(1,4)=="base" then sa.Color=color end
 sa.EmissiveTint=style and style.Glow or Color3.new(1,1,1)
 sa.EmissiveStrength=style and style.Glow and (style.GlowStrength or 2) or 0
 require(ReplicatedStorage.GuanteDetalle).Apply(p,style)
end

-- Cinturón del color del jugador sobre la cintura blanca de los shorts.
function Rig.Belt(model)
 local torso=model:FindFirstChild("LowerTorso")
 if not torso then return end
 if not specFor(model).Belt then
  local old=model:FindFirstChild("Cinturon")
  if old then old:Destroy() end
  return
 end
 local belt=model:FindFirstChild("Cinturon")
 if not belt then
  belt=Instance.new("Part")
  belt.Name,belt.Material=("Cinturon"),Enum.Material.Fabric
  belt.CanCollide,belt.CanTouch,belt.CanQuery,belt.Massless=false,false,false,true
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType,mesh.Parent=Enum.MeshType.Cylinder,belt
  local weld=Instance.new("Weld")
  weld.Name,weld.Part0,weld.Part1,weld.Parent="CinturonWeld",torso,belt,belt
  belt.Parent=model
 end
 local spec,scale=specFor(model).Belt,torso.Size/vec(specFor(model).Parts.LowerTorso.Size)
 local weld=belt:FindFirstChild("CinturonWeld")
 belt.Color=model:GetAttribute("ColorJugador") or Color3.fromRGB(table.unpack(Catalog.GloveColor))
 local chest=model:FindFirstChild("UpperTorso")
 if spec.Rounded and chest and belt:IsA("PartOperation") then
  -- Ancho y fondo según la camiseta, para abrazar su dobladillo en todos los físicos.
  belt.Size=Vector3.new(chest.Size.X*spec.Width,spec.Height*scale.Y,chest.Size.Z*spec.Depth)
  weld.C0=CFrame.new(0,spec.Y*scale.Y,spec.Z)
  local plate=belt:FindFirstChild("Placa")
  if plate then
   plate.Size=Vector3.new(belt.Size.X*spec.Plate[1],belt.Size.Y*spec.Plate[2],spec.Plate[3])
   plate.Color=belt.Color
   plate.PlacaWeld.C0=CFrame.new(0,0,-belt.Size.Z*.5)
   plate.CFrame=torso.CFrame*weld.C0*plate.PlacaWeld.C0
  end
  belt.CFrame=torso.CFrame*weld.C0
  return
 end
 -- El cilindro va acostado en X; se gira para que quede de pie alrededor de la cintura.
 belt.Size=Vector3.new(spec.Height*scale.Y,torso.Size.X*spec.Width,torso.Size.Z*spec.Depth)
 weld.C0=CFrame.new(0,spec.Y*scale.Y,0)*CFrame.Angles(0,0,math.pi/2)
 belt.CFrame=torso.CFrame*weld.C0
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
 local widen=Character.WidthScale or 1
 -- Factor de cada pieza: el alto del físico lo reciben todas; el ancho y la profundidad, según PhysiqueWeight.
 local function factorFor(name)
  if name=="Head" then return fixed*headScale end
  if Character.FixedScale[name] then return fixed end
  local w=weights[name] or 1
  local f=Vector3.new((1+(level.Width+strength-1)*w)*widen,level.Height,(1+(level.Depth-1)*w)*widen)*base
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
 for _,key in ipairs(Character.Shoulder and {"LeftLuz","LeftSombra","RightLuz","RightSombra"} or {}) do
  local side=key:match("^Left") or "Right"
  local ball,arm=model:FindFirstChild("Hombro"..key),model:FindFirstChild(side.."UpperArm")
  if ball and arm then
   local o=Character.Shoulder.Offset
   ball.Size=vec(Character.Shoulder.Size)*arm.Size
   ball.HombroWeld.C0=CFrame.new(arm[side.."ShoulderRigAttachment"].Position+Vector3.new(side=="Left" and -o[1] or o[1],o[2],key:find("Luz") and -o[3] or o[3])*arm.Size)
  end
 end
 local pieces=model:FindFirstChild("Piezas")
 if pieces then
  for _,piece in ipairs(pieces:GetChildren()) do
   local weld=piece:FindFirstChild("PiezaWeld")
   local size,offset=piece:GetAttribute("BaseSize"),piece:GetAttribute("BaseOffset")
   if weld and weld.Part0 and size and offset then
    local factor=factorFor(weld.Part0.Name)
    piece.Size,weld.C0=size*factor,CFrame.new(offset*factor)
   end
  end
 end
 -- Altura de cadera: de la raíz a la suela siguiendo la pierna izquierda ya escalada (en reposo).
 local function y(part,attachment) return model[part][attachment].Position.Y end
 local ok,hip=pcall(function()
  local torso=rootAttachment.Position.Y-y("LowerTorso","RootRigAttachment")
  local knee=torso+y("LowerTorso","LeftHipRigAttachment")-y("LeftUpperLeg","LeftHipRigAttachment")+y("LeftUpperLeg","LeftKneeRigAttachment")
  local ankle=knee-y("LeftLowerLeg","LeftKneeRigAttachment")+y("LeftLowerLeg","LeftAnkleRigAttachment")
  local foot=ankle-y("LeftFoot","LeftAnkleRigAttachment")
  return -(foot-model.LeftFoot.Size.Y/2)-root.Size.Y/2+(Character.SoleDepth or 0)*body.Y
 end)
 hum.HipHeight=ok and hip or Character.HipHeight*body.Y
 model:SetAttribute("Fisico",level.Name)
 Rig.Gloves(model)
 Rig.Belt(model)
 Rig.Paint(model)
end

-- Colores planos y variantes (peinado y cara) del personaje low-poly. Cada pieza tiene un rol (atributo Rol):
-- el color sale del atributo Color_<Rol> del modelo, de TonoPiel (índice en SkinTones) o de la paleta.
function Rig.Paint(model)
 local spec=specFor(model)
 if not spec.Flat then return end
 local function colorFor(role)
  local custom=model:GetAttribute("Color_"..role)
  if custom then return custom end
  if role=="Guantes" then return model:GetAttribute("ColorJugador") or rgb(spec.Palette.Guantes) end
  if role=="Piel" then
   local tone=spec.SkinTones[model:GetAttribute("TonoPiel") or 0]
   if tone then return rgb(tone) end
  end
  return rgb(spec.Palette[role] or {255,0,255})
 end
 local chosen={Cabello=model:GetAttribute("Cabello") or 1,Cara=model:GetAttribute("Cara") or 1}
 local gloves=model:FindFirstChild("BoxingGloves") -- los guantes los pinta Rig.StyleGloves (cosméticos)
 for _,p in ipairs(model:GetDescendants()) do
  local role=p:IsA("BasePart") and p:GetAttribute("Rol")
  if role and not (gloves and p:IsDescendantOf(gloves)) then
   p.Color=colorFor(role)
   local group=p:GetAttribute("Grupo")
   if group then p.Transparency=p:GetAttribute("Indice")==chosen[group] and 0 or 1 end
  end
 end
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
-- 2026-12-13: en el ring el vuelo se acorta para terminar antes de las cuerdas (BoxerCombat.RingRoom) y la fuerza ya
-- no es infinita: así no atraviesa ni salta las paredes del ring.
-- clearance: espacio que debe quedar entre el cuerpo y las cuerdas (el KO cae de espaldas en esa dirección).
function Rig.Launch(model,velocity,seconds,clearance)
 local root=model:FindFirstChild("HumanoidRootPart")
 local hum=model:FindFirstChildOfClass("Humanoid")
 if not root or not hum then return end
 local flat=velocity*Vector3.new(1,0,1)
 if flat.Magnitude>0.01 then
  local room=require(script.Parent.BoxerCombat).RingRoom(model,root.Position,flat.Unit)-(clearance or 1)
  local travel=flat.Magnitude*seconds
  if travel>room then velocity=flat*math.max(room,0)/travel+Vector3.new(0,velocity.Y,0) end
 end
 local att=Instance.new("Attachment")
 att.Name,att.Parent="LanzamientoRemate",root
 local lv=Instance.new("LinearVelocity")
 lv.Attachment0,lv.VectorVelocity,lv.MaxForce=att,velocity,root.AssemblyMass*400
 lv.RelativeTo=Enum.ActuatorRelativeTo.World
 lv.Parent=att
 hum.PlatformStand=true
 task.delay(seconds,function()
  att:Destroy()
  if hum.Parent then hum.PlatformStand=false end
 end)
end

function Rig.Create(data)
 local spec=activeSpec()
 local model=Rig.Template(spec):Clone()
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
 model:SetAttribute("Personaje",spec.Name)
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
   local source=AssetService:CreateMeshPartAsync(asset(partSpec.Mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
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
