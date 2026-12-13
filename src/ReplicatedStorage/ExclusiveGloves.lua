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
 local accent=style.Shape=="Crystal" and Color3.fromRGB(171,222,235) or style.Shape=="Dragon" and Color3.fromRGB(226,112,65) or style.Shape=="Orbit" and Color3.fromRGB(168,145,220) or gold
 -- Costuras, escudo y remaches sobre cuero: relieve visible sin agrandar el volumen de golpe.
 for _,x in {-1,1} do
  piece("Costura","Ball",Vector3.new(.045,.73,.05),CFrame.new(x*.37*unit,0,.32*unit),Enum.Material.Fabric,gold)
  piece("Remache","Ball",Vector3.one*.09,CFrame.new(x*.28*unit,-.35*unit,.35*unit),Enum.Material.Metal,gold)
 end
 piece("Escudo","Ball",Vector3.new(.55,.55,.11),CFrame.new(0,.07*unit,.43*unit),Enum.Material.Metal,gold)
 piece("Gema","Ball",Vector3.new(.28,.34,.12),CFrame.new(0,.09*unit,.49*unit),Enum.Material.Glass,accent)
 piece("LuzGema","Ball",Vector3.new(.08,.13,.03),CFrame.new(-.04*unit,.15*unit,.55*unit),Enum.Material.Neon,accent)
 -- Cuatro nudillos articulados y base de armadura redondeada (no solo recolor).
 for i=1,4 do
  local x=(i-2.5)*.22
  piece("Nudillo","Ball",Vector3.new(.29,.36,.37),CFrame.new(x*unit,.32*unit,-.28*unit),Enum.Material.Metal,color)
 end
 if style.Shape=="Crystal" then
  for i=-1,1 do piece("Cristal","Wedge",Vector3.new(.24,.38,.27),CFrame.new(i*.3*unit,.43*unit,.18*unit)*CFrame.Angles(0,0,math.rad(-i*18)),Enum.Material.Glass,accent) end
 elseif style.Shape=="Crown" then
  for i=-1,1 do piece("Corona","Wedge",Vector3.new(.22,.30,.18),CFrame.new(i*.31*unit,.44*unit,.30*unit),Enum.Material.Metal,gold) end
 elseif style.Shape=="Dragon" then
  for i=-1,1,2 do piece("Cuerno","Wedge",Vector3.new(.19,.35,.24),CFrame.new(i*.36*unit,.35*unit,.26*unit)*CFrame.Angles(0,0,math.rad(-i*30)),Enum.Material.Metal,gold) end
 else
  for i=1,6 do local a=i*math.pi/3 piece("Estrella","Ball",Vector3.new(.14,.14,.14),CFrame.new(math.cos(a)*.58*unit,math.sin(a)*.58*unit,0),Enum.Material.Neon,Color3.fromRGB(208,193,241)) end
 end
 return model
end
return G
