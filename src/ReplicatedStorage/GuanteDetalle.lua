-- Incrustaciones del dorso. Los puntos están en el marco de la malla de
-- tools/guantes/modelo_guante.py. Ninguna pieza llega al pulgar ni al borde.
local D = {}
local V = Vector3.new
local patterns = {
 plasma = {{-.8,.65,-.1,.22,-.4,-.12,.72,-.72},{-.1,.22,.56,.43}},
 cromo = {{-.72,.42,0,.05,.72,.42},{-.72,-.08,0,-.45,.72,-.08}},
 neon_cian = {{-.58,-.6,-.58,.42,0,.8,.58,.42,.58,-.6}},
 neon_rosa = {{-.63,.63,.67,.63,-.67,-.63,.63,-.63}},
 lava = {{-.7,-.6,.15,-.12,-.16,.22,.66,.7},{.15,-.12,.75,.02}},
 celestiales = {{-.95,.54,0,-.2,.95,.54},{-.78,.02,0,-.57,.78,.02},{0,.35,0,.9}},
 oro = {{-.75,0,0,.82,.75,0,0,-.82,-.75,0},{-.37,0,.37,0}},
 diamante = {{-.85,.25,-.43,.72,.43,.72,.85,.25,0,-.77,-.85,.25,.85,.25},{-.43,.72,0,-.77,.43,.72}},
 corona = {{-.8,.6,-.59,-.35,.59,-.35,.8,.6,.35,.08,0,.78,-.35,.08,-.8,.6},{-.5,-.65,.5,-.65}},
 dragon = {{-.9,.18,-.21,-.15,0,-.72,.21,-.15,.9,.18},{-.67,.86,-.37,.27,0,.5,.37,.27,.67,.86}},
 galaxia = {{-.9,-.46,-.75,-.05,.42,.67,.91,.56,.77,.05,-.45,-.64,-.9,-.46},{0,-.2,0,.29}},
 jade_t1 = {{-.8,-.5,0,.6,.8,-.5},{-.45,.05,.45,.05},{0,.6,0,-.9}},
 escarcha_2026 = {{0,-.95,0,.95},{-.84,.48,.84,-.48},{-.84,-.48,.84,.48},{-.3,.65,0,.42,.3,.65},{-.3,-.65,0,-.42,.3,-.65}},
}
local function surface(x,z,side)
 local r=math.sqrt(1-(x/.45)^2-(z/.5)^2)
 return V(side*(.401*r-.0245-.042*z),x-.0153,z+.16)
end

function D.Apply(g,item)
 local id=item and item.Id or ""
 local old=g:FindFirstChild("Detalle")
 if old and old:GetAttribute("Estilo")==id then return end
 if old then old:Destroy() end
 g:SetAttribute("Detalle",id)
 local paths=patterns[id]
 if not paths or item.Rarity=="Comun" or item.Rarity=="Raro" then return end
 local folder=Instance.new("Model")
 folder.Name="Detalle"
 folder:SetAttribute("Estilo",id)
 local side=g.Name=="LeftGlove" and 1 or -1
 local scale=g.Size.Y/.9079
 local epic=item.Rarity=="Epico"
 local radius=epic and .125 or .195
 local width=epic and .018 or .026
 local ink=item.Glow or Color3.fromRGB(255,228,149)
 if id=="cromo" then ink=Color3.fromRGB(42,63,89) end
 if id=="diamante" then ink=Color3.fromRGB(36,87,154) end
 for _,path in paths do
  for i=3,#path,2 do
   local x,z=radius*path[i-2],radius*path[i-1]
   local dx,dz=radius*path[i]-x,radius*path[i+1]-z
   local n=math.ceil(math.sqrt(dx*dx+dz*dz)/.108)
   local a=surface(x,z,side)
   for j=1,n do
    local b=surface(x+dx*j/n,z+dz*j/n,side)
    local p=Instance.new("Part")
    p.Name="Trazo"
    p.Size=V(width,.023,(b-a).Magnitude+.009)*scale
    p.CFrame=g.CFrame*CFrame.lookAt((a+b)*(.5*scale),b*scale,Vector3.xAxis)
    p.Material=(id=="cromo" or id=="diamante" or id=="oro") and Enum.Material.Metal or Enum.Material.Neon
    p.Color=ink
    p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow,p.Massless=false,false,false,false,true
    p.Anchored=g.Anchored
    if not p.Anchored then
     local w=Instance.new("WeldConstraint")
     w.Part0,w.Part1,w.Parent=g,p,p
    end
    p.Parent=folder
    a=b
   end
  end
 end
 folder.Parent=g
end
return D
