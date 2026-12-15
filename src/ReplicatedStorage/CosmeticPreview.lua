-- Vista 3D de guantes y emblemas de efectos; nunca equipa ni concede objetos.
local G=require(script.Parent.ExclusiveGloves)
local Catalog=require(script.Parent.Config.BoxerCatalog)
local P={}
local Energia=require(script.Parent.Energia)
local V=Vector3.new

-- Par de guantes de malla (Config/BoxerCatalog.GloveMesh) de frente, nudillos arriba y dorso a la cámara,
-- con el diseño del cosmético (BoxerRig.GloveLook).
function P.Pair(model,item,spread)
 local Rig=require(script.Parent.BoxerRig)
 local molds=Rig.GloveMolds()
 local gm=Catalog.GloveMesh
 spread=spread or .5
 for _,side in {"Left","Right"} do
  local s=side=="Left" and -1 or 1
  -- Marco del guante: -Z nudillos (arriba), dorso hacia la cámara (+Z), pulgar hacia el centro.
  local x=side=="Left" and Vector3.new(0,0,-1) or Vector3.new(0,0,1)
  local z=Vector3.new(0,-1,0)
  local y=z:Cross(x)
  local frame=CFrame.fromMatrix(Vector3.new(s*spread,0,0),x,y,z)*CFrame.Angles(0,0,0)
  frame=CFrame.new(frame.Position)*CFrame.Angles(math.rad(-12),math.rad(-s*16),math.rad(s*8))*frame.Rotation
  local p=molds[side]:Clone() p.Name=side.."Glove" p.Anchored=true p.Size=Vector3.new(table.unpack(gm.Size))
  p.CFrame=frame*CFrame.new(Vector3.new(table.unpack(gm[side].Center)))*CFrame.Angles(0,math.rad(gm.Turn),0)
  p.Parent=model
  Rig.GloveLook(p,item,item.Color or Color3.fromRGB(215,35,45))
 end
end
function P.Create(parent,item,kind,size,animated)
 if kind=="Aura" then
  local view=require(script.Parent.CosmeticFigure).Create(parent,kind,item,size,{Animated=animated,Distance=1.16})
  return view
 end
 local view=Instance.new("ViewportFrame") view.Name="Vista3D" view.BackgroundTransparency=1 view.Size=UDim2.fromOffset(size,size) view.Parent=parent
 view.Ambient=Color3.fromRGB(155,165,185) view.LightColor=Color3.new(1,1,1) view.LightDirection=Vector3.new(-1,-1,-2)
 local model=Instance.new("Model") model.Parent=view
 if kind=="Guante" and Catalog.GloveMesh then
  P.Pair(model,item,.58)
  local cam=Instance.new("Camera") cam.FieldOfView=30 cam.CFrame=CFrame.lookAt(Vector3.new(0,.15,5.6),Vector3.new(0,-.18,0)) cam.Parent=view view.CurrentCamera=cam
  if animated then
   local step=Energia.Flat(view,item,kind)
   local elapsed=1
   local connection
   connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
    if not view.Parent then connection:Disconnect() return end
    elapsed+=dt
    if elapsed<1/30 then return end
    elapsed=0
    local t=os.clock()
    cam.CFrame=CFrame.Angles(0,.52*math.sin(t),0)*CFrame.lookAt(V(0,.15,5.6),V(0,-.18,0))
    step(t)
   end)
   view.Destroying:Once(function() connection:Disconnect() end)
   return view,function() connection:Disconnect() end
  end
  return view
 end
 local base=Instance.new("Part") base.Name="Guante" base.Shape=Enum.PartType.Ball base.Size=Vector3.new(1,1.15,.9) base.Color=item.Color or Color3.fromRGB(40,85,170) base.Material=Enum.Material.Leather base.Anchored=true base.Parent=model
 if kind=="Guante" then
  local thumb=base:Clone() thumb.Name="Pulgar" thumb.Size=Vector3.new(.4,.65,.42) thumb.Position=Vector3.new(.48,-.25,.12) thumb.Parent=model
  G.Build(base,item,model)
  local cuff=base:Clone() cuff.Name="Muneca" cuff.Shape=Enum.PartType.Cylinder cuff.Size=Vector3.new(.45,.72,.72) cuff.CFrame=CFrame.new(0,-.68,0)*CFrame.Angles(0,0,math.pi/2) cuff.Material=Enum.Material.Fabric cuff.Color=Color3.fromRGB(220,214,196) cuff.Parent=model
 else
  base.Material=Enum.Material.Neon base.Size=Vector3.one*.3
  for i=1,7 do local a=i*math.pi*2/7 local orb=base:Clone() orb.Size=Vector3.one*.14 orb.Position=Vector3.new(math.cos(a)*.7,math.sin(a)*.7,0) orb.Parent=model end
 end
 local cam=Instance.new("Camera") cam.FieldOfView=35 cam.CFrame=CFrame.lookAt(Vector3.new(2,1.1,4),Vector3.new(0,0,0)) cam.Parent=view view.CurrentCamera=cam
 return view
end
return P
