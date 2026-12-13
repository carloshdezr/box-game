-- Maquetas reversibles: no toca Config ni el mapa publicado. Ejecutar en Edit; borrar PreviewDistribucion al terminar.
local option=...
local old=workspace:FindFirstChild("PreviewDistribucion") if old then old:Destroy() end
local root=Instance.new("Model") root.Name="PreviewDistribucion"
local origin=Vector3.new(1000,20,0)
local C=Color3.fromRGB
local function part(name,size,pos,color,mat)
 local p=Instance.new("Part") p.Name=name p.Size=size p.CFrame=CFrame.new(origin+pos) p.Color=color p.Material=mat p.Anchored=true p.Parent=root return p
end
part("Piso",Vector3.new(112,1,102),Vector3.new(0,0,0),C(42,45,47),Enum.Material.Rubber)
for x=-55,55,5 do part("Junta",Vector3.new(.05,.015,100),Vector3.new(x,.51,0),C(22,24,27),Enum.Material.Metal) end
for z=-50,50,5 do part("Junta",Vector3.new(110,.015,.05),Vector3.new(0,.51,z),C(22,24,27),Enum.Material.Metal) end
for _,x in {-56,56} do part("Ladrillo",Vector3.new(1,15,102),Vector3.new(x,7.5,0),C(104,72,59),Enum.Material.Brick) end
for _,x in {-34,34} do part("ParedRings",Vector3.new(44,15,1),Vector3.new(x,7.5,-51),C(104,72,59),Enum.Material.Brick) end
local sign=part("PasoRings",Vector3.new(24,3,.4),Vector3.new(0,12,-50),C(55,59,65),Enum.Material.Metal)
local kit=require(game.ReplicatedStorage.SignKit)
kit.Board(sign,{Color=C(181,146,76),Title="HACIA LOS RINGS"},"Back",30)
part("Pasillo",Vector3.new(16,.03,100),Vector3.new(0,.53,0),C(112,51,50),Enum.Material.Fabric)
for _,x in {-8,8} do part("Ribete",Vector3.new(.14,.04,100),Vector3.new(x,.55,0),C(186,154,88),Enum.Material.Metal) end
for _,x in {-52,52} do for _,z in {-36,0,36} do
 part("Pilar",Vector3.new(.8,16,.8),Vector3.new(x,8,z),C(40,45,49),Enum.Material.Metal)
 local lamp=part("Aplique",Vector3.new(1,.3,1.5),Vector3.new(x,13,z),C(230,226,211),Enum.Material.Neon)
 local l=Instance.new("PointLight") l.Color=C(245,240,226) l.Brightness=1.1 l.Range=28 l.Shadows=false l.Parent=lamp
end end
local points={}
local function add(kind,i,x,z,turn) table.insert(points,{kind.."_"..i,x,z,turn or 0}) end
if option==1 then
 for i=1,3 do add("Saco",i,-42,-29+(i-1)*24,90) add("Pera",i,42,-29+(i-1)*24,-90) add("CuerdaSaltar",i,i==1 and -24 or 24,i==3 and -15 or -38,0) end
 add("SacoDoble",1,-36,39,180) add("SacoDoble",2,-18,39,180)
 add("CuerdaEsquive",1,18,39,180) add("CuerdaEsquive",2,36,39,180)
elseif option==2 then
 for i=1,3 do local x=(i==1 and -42 or i==2 and -23 or -33) local z=i==3 and -13 or -35 add("Saco",i,x,z) add("Pera",i,-x,z) add("CuerdaSaltar",i,x,z+59,180) end
 add("SacoDoble",1,23,18,180) add("SacoDoble",2,42,18,180) add("CuerdaEsquive",1,23,40) add("CuerdaEsquive",2,42,40)
else
 for i=1,3 do add("Saco",i,-42,-30+(i-1)*27) add("Pera",i,-23,-30+(i-1)*27) add("CuerdaSaltar",i,23,-30+(i-1)*27) end
 add("SacoDoble",1,43,-33) add("SacoDoble",2,43,-12) add("CuerdaEsquive",1,43,12) add("CuerdaEsquive",2,43,36)
end
for _,entry in points do
 local original=assert(_G.layoutStations[entry[1]],entry[1])
 local copy=original.Model:Clone()
 local base=original.Host.Position-Vector3.new(0,3,5)
 local oldFrame=CFrame.new(base)
 local dest=CFrame.new(origin+Vector3.new(entry[2],0,entry[3]))*CFrame.Angles(0,math.rad(entry[4]),0)
 copy:PivotTo(dest*oldFrame:ToObjectSpace(original.Model:GetPivot()))
 for _,v in copy:GetDescendants() do if v:IsA("ProximityPrompt") then v.Enabled=false elseif v:IsA("BillboardGui") then v.Enabled=false end end
 copy.Parent=root
end
root.Parent=workspace
return {option=option,stations=#points}
