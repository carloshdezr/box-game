-- Edificio separado, generado desde repo; reutiliza los puestos y sus identificadores.
local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Config.Travel)
local Theme=require(RS.Config.Theme)
local Sign=require(RS.SignKit)
local Annex={}
function Annex.Build(root,stations)
 for _,name in {"ZonasStat","Murales","Equipo"} do local old=root:FindFirstChild(name) if old then old:Destroy() end end
 local model=Instance.new("Model") model.Name="EdificioGym" model.Parent=root
 local O=C.Origin local rgb=Color3.fromRGB
 local function part(name,size,pos,color,material)
  local p=Instance.new("Part") p.Name=name p.Size=size p.Position=O+pos p.Anchored=true p.Material=material p.Color=color p.Parent=model return p
 end
 part("PisoGym",Vector3.new(C.Width,1,C.Depth),Vector3.zero,rgb(42,45,48),Enum.Material.Rubber)
 for x=-68,68,5 do part("Junta",Vector3.new(.04,.02,C.Depth),Vector3.new(x,.51,0),rgb(24,27,30),Enum.Material.Metal).CanCollide=false end
 for z=-60,60,5 do part("Junta",Vector3.new(C.Width,.02,.04),Vector3.new(0,.51,z),rgb(24,27,30),Enum.Material.Metal).CanCollide=false end
 part("Pasillo",Vector3.new(20,.04,C.Depth-2),Vector3.new(0,.54,0),rgb(104,50,51),Enum.Material.Fabric)
 part("Cruce",Vector3.new(C.Width-2,.04,16),Vector3.new(0,.55,0),rgb(104,50,51),Enum.Material.Fabric)
 for _,x in {-10,10} do part("Ribete",Vector3.new(.15,.02,C.Depth-2),Vector3.new(x,.57,0),rgb(184,153,98),Enum.Material.Metal) end
 for _,z in {-C.Depth/2,C.Depth/2} do part("Pared",Vector3.new(C.Width,25,1),Vector3.new(0,12.5,z),rgb(103,73,62),Enum.Material.Brick) end
 for _,x in {-C.Width/2,C.Width/2} do
  part("Zocalo",Vector3.new(1,8,C.Depth),Vector3.new(x,4,0),rgb(103,73,62),Enum.Material.Brick)
  part("Dintel",Vector3.new(1,5,C.Depth),Vector3.new(x,22.5,0),rgb(103,73,62),Enum.Material.Brick)
  for z=-60,40,20 do
   part("Columna",Vector3.new(1.6,12,1.8),Vector3.new(x,14,z),rgb(44,48,52),Enum.Material.Metal)
   local glass=part("Ventana",Vector3.new(.15,11,18),Vector3.new(x,14,z+10),rgb(192,211,218),Enum.Material.Glass) glass.Transparency=.85 glass.CastShadow=false
   -- 2026-12-21: marco, dos parteluces y un crucero (ventana de tres hojas) y vidrio con algo de reflejo.
   glass.Transparency,glass.Reflectance,glass.Color=.78,.12,rgb(186,208,222)
   local frame=rgb(44,48,52)
   local function trim(name,size,pos) local t=part(name,size,pos,frame,Enum.Material.Metal) t.CastShadow=false t.CanCollide=false return t end
   trim("AlfeizarVentana",Vector3.new(2,.5,18),Vector3.new(x,8.25,z+10))
   trim("CabezalVentana",Vector3.new(1.5,.45,18),Vector3.new(x,19.75,z+10))
   for _,dz in {-3,3} do trim("ParteluzVentana",Vector3.new(.9,11,.3),Vector3.new(x,14,z+10+dz)) end
   trim("CruceroVentana",Vector3.new(.9,.3,18),Vector3.new(x,16.2,z+10))
  end
 end
 for _,x in {-1,1} do part("Techo",Vector3.new((C.Width-24)/2,1,C.Depth),Vector3.new(x*(C.Width+24)/4,25,0),rgb(54,57,61),Enum.Material.Metal) end
 local skylight=part("Tragaluz",Vector3.new(24,.2,C.Depth),Vector3.new(0,25,0),rgb(208,225,231),Enum.Material.Glass) skylight.Transparency=.8 skylight.CastShadow=false
 for z=-55,55,22 do part("Viga",Vector3.new(C.Width,1,.7),Vector3.new(0,23,z),rgb(33,38,42),Enum.Material.Metal) end
 for _,zone in C.Islands do
  local color=Theme.UI.StatColors[zone.Stat]
  local floor=part("Isla"..zone.Stat,Vector3.new(zone.Width,.06,zone.Depth),Vector3.new(zone.X,.54,zone.Z),rgb(40,43,46):Lerp(color,.1),Enum.Material.Rubber) floor.CanQuery=false
  local z=zone.Z<0 and -62 or 62 local turn=zone.Z<0 and 0 or math.pi
  require(script.Parent.GymDecor).AnnexMural(model,zone,CFrame.new(O+Vector3.new(zone.X,0,z))*CFrame.Angles(0,turn,0))
  local lamp=part("Lampara",Vector3.new(3,.25,1),Vector3.new(zone.X,22,zone.Z),rgb(234,237,230),Enum.Material.Neon)
  local light=Instance.new("SurfaceLight") light.Face=Enum.NormalId.Bottom light.Angle=120 light.Range=60 light.Brightness=2 light.Color=rgb(240,244,245) light.Shadows=false light.Parent=lamp
  for _,dx in {-7,7} do
   local bench=part("Banco",Vector3.new(8,.4,2),Vector3.new(zone.X+dx,1.8,zone.Z<0 and -7 or 7),rgb(122,91,65),Enum.Material.WoodPlanks)
   for _,offset in {-3,3} do part("PataBanco",Vector3.new(.3,1.3,1.7),bench.Position-O+Vector3.new(offset,-.85,0),rgb(42,46,49),Enum.Material.Metal) end
  end
 end
 for name,station in stations do
  local p=C.Stations[name] assert(p,"Falta posición "..name)
  local oldBase=station.Host.Position-Vector3.new(0,3,5)
  station.Model:PivotTo(CFrame.new(O+Vector3.new(p[1],0,p[2]))*CFrame.new(oldBase):ToObjectSpace(station.Model:GetPivot()))
  station.Model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 end
 -- (2026-12-15) Ya no se quitan 4 luces de la entrada del lobby: con AmbientePass el mapa suma 118 (tope: 120).
end
return Annex
