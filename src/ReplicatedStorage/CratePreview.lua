-- Cajas de exposición. Geometría local sin colisiones; no concede ni sortea premios.
local P={}
local C=Color3.fromRGB
function P.Create(parent,crate)
 local view=Instance.new("ViewportFrame") view.Name="Caja3D" view.BackgroundTransparency=1 view.Size=UDim2.fromScale(1,1) view.Parent=parent
 view.Ambient=C(155,160,175) view.LightColor=C(255,247,230) view.LightDirection=Vector3.new(-1,-1,-2)
 local body=Instance.new("Model") body.Name=crate.Id body.Parent=view
 local lid=Instance.new("Model") lid.Name="Tapa" lid.Parent=body
 local premium=crate.Id~="basica" local legend=crate.Id=="leyenda"
 local trim=legend and C(211,170,88) or premium and C(221,181,75) or C(139,154,173)
 local dark=legend and C(56,33,65) or premium and C(32,53,80) or C(101,78,58)
 local function part(name,size,pos,color,material,target,shape)
  local p=Instance.new("Part") p.Name=name p.Size=size p.CFrame=CFrame.new(pos) p.Color=color p.Material=material p.Anchored=true p.CanCollide=false
  if shape then p.Shape=shape end p.Parent=target or body return p
 end
 part("Fondo",Vector3.new(3.5,.22,2.5),Vector3.new(0,-.85,0),dark,Enum.Material.Metal)
 for _,z in {-1.15,1.15} do part("Panel",Vector3.new(3.5,1.6,.2),Vector3.new(0,0,z),dark,premium and Enum.Material.DiamondPlate or Enum.Material.WoodPlanks) end
 for _,x in {-1.65,1.65} do part("Panel",Vector3.new(.2,1.6,2.3),Vector3.new(x,0,0),dark,premium and Enum.Material.Metal or Enum.Material.WoodPlanks) end
 part("Tapa",Vector3.new(3.65,.35,2.65),Vector3.new(0,.98,0),dark,premium and Enum.Material.Leather or Enum.Material.WoodPlanks,lid)
 for _,x in {-1.55,1.55} do
  part("Fleje",Vector3.new(.2,1.7,2.6),Vector3.new(x,0,0),trim,Enum.Material.Metal)
  part("FlejeTapa",Vector3.new(.23,.4,2.7),Vector3.new(x,1,0),trim,Enum.Material.Metal,lid)
  for _,z in {-1.3,1.3} do for _,y in {-.6,.55} do part("Remache",Vector3.one*.13,Vector3.new(x,y,z),trim,Enum.Material.Metal,nil,Enum.PartType.Ball) end end
 end
 part("Cierre",Vector3.new(.5,.65,.2),Vector3.new(0,.32,1.32),trim,Enum.Material.Metal)
 if premium then
  for i=-1,1 do local p=part("Corona",Vector3.new(.28,.6+math.abs(i)*.15,.3),Vector3.new(i*.5,1.45,0),trim,Enum.Material.Metal,lid) p.CFrame*=CFrame.Angles(0,0,math.rad(-i*15)) end
  part("Emblema",Vector3.new(.9,.55,.12),Vector3.new(0,-.35,1.29),trim,Enum.Material.Metal)
 end
 if legend then
  for _,x in {-1,1} do
   local shard=Instance.new("WedgePart") shard.Size=Vector3.new(.6,1.4,.7) shard.CFrame=CFrame.new(x*1.6,1.55,0)*CFrame.Angles(0,0,math.rad(-x*25)) shard.Color=C(174,114,218) shard.Material=Enum.Material.Glass shard.Anchored=true shard.CanCollide=false shard.Parent=lid
  end
  for _,z in {-1.28,1.28} do part("LuzSello",Vector3.new(2.7,.08,.08),Vector3.new(0,.8,z),C(203,143,241),Enum.Material.Neon,lid) end
 end
 local hinge=CFrame.new(0,.8,-1.3)
 lid.WorldPivot=hinge
 local cam=Instance.new("Camera") cam.FieldOfView=36 cam.Parent=view view.CurrentCamera=cam
 local base=CFrame.lookAt(Vector3.new(6,4.2,8),Vector3.new(0,.5,0))
 cam.CFrame=base
 return {View=view,Model=body,Set=function(open,shake)
  lid:PivotTo(hinge*CFrame.Angles(-math.rad(105)*open,0,0))
  cam.CFrame=base*CFrame.Angles(0,0,shake or 0)
 end}
end
return P
