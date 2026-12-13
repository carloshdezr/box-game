-- Siluetas propias compuestas por piezas pequeñas de metal/cristal, sin colisión.
-- Reutilizadas por personaje y ViewportFrame; no afectan la hitbox.
local G={}
function G.Build(anchor,style,parent)
 if not style or not style.Shape then return end
 local model=Instance.new("Model") model.Name="GuanteExclusivo" model.Parent=parent
 local unit=anchor.Size.X
 local function piece(name,shape,size,offset,material,color)
  local p=Instance.new(shape=="Wedge" and "WedgePart" or "Part") p.Name=name
  if p:IsA("Part") then p.Shape=shape=="Ball" and Enum.PartType.Ball or Enum.PartType.Block end
  p.Size=size*unit p.CFrame=anchor.CFrame*offset p.Material=material p.Color=color
  p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Parent=model
  local w=Instance.new("WeldConstraint") w.Part0=anchor w.Part1=p w.Parent=p
  return p
 end
 local gold=Color3.fromRGB(199,164,87) local color=style.Color
 -- Cuatro nudillos articulados y base de armadura redondeada (no solo recolor).
 for i=1,4 do
  local x=(i-2.5)*.22
  piece("Nudillo","Ball",Vector3.new(.29,.36,.37),CFrame.new(x*unit,.32*unit,-.28*unit),Enum.Material.Metal,color)
 end
 if style.Shape=="Crystal" then
  for i=-1,1 do piece("Cristal","Wedge",Vector3.new(.24,.66,.35),CFrame.new(i*.3*unit,.49*unit,-.08*unit)*CFrame.Angles(0,0,math.rad(-i*18)),Enum.Material.Glass,color) end
 elseif style.Shape=="Crown" then
  for i=-1,1 do piece("Corona","Wedge",Vector3.new(.22,.45,.23),CFrame.new(i*.31*unit,.49*unit,0),Enum.Material.Metal,gold) end
 elseif style.Shape=="Dragon" then
  for i=-1,1,2 do piece("Cuerno","Wedge",Vector3.new(.25,.6,.3),CFrame.new(i*.43*unit,.35*unit,.1*unit)*CFrame.Angles(0,0,math.rad(-i*30)),Enum.Material.Metal,gold) end
 else
  for i=1,6 do local a=i*math.pi/3 piece("Estrella","Ball",Vector3.new(.14,.14,.14),CFrame.new(math.cos(a)*.58*unit,math.sin(a)*.58*unit,0),Enum.Material.Neon,Color3.fromRGB(208,193,241)) end
 end
 return model
end
return G
