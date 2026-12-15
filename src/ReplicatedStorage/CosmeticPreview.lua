-- Vista 3D de guantes y emblemas de efectos; nunca equipa ni concede objetos.
local G=require(script.Parent.ExclusiveGloves)
local Catalog=require(script.Parent.Config.BoxerCatalog)
local P={}
-- Un mismo dibujo en coordenadas locales para Play y las vistas 3D.
-- Los ViewportFrame usan geometría en lugar de Beams y partículas.
local V,pi,sin,cos=Vector3.new,math.pi,math.sin,math.cos
local white=Color3.fromRGB(255,248,237)
local function radial(a,r,z) return V(cos(a)*r,sin(a)*r,z) end
local function orbit(a,r,y) return V(cos(a)*r,y,sin(a)*r) end

local function brush(parent,preview)
 local container=Instance.new(preview and "Folder" or "Attachment")
 container.Name="Tema"
 container.Archivable=preview
 container.Parent=parent
 local pool,n,colors,alphas={},0,{},{}
 local function stroke(a,b,w,color,tip,opacity)
  n+=1
  local p=pool[n]
  if not p then
   if preview then
    p=Instance.new(tip and (tip==0 or tip>w*2) and "WedgePart" or "Part")
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=false,false,false,false
    p.Material=Enum.Material.Neon
   else
    p=Instance.new("Beam")
    p.Attachment0=Instance.new("Attachment",container)
    p.Attachment1=Instance.new("Attachment",container)
    p.Segments=1
    p.FaceCamera=true
    p.LightInfluence=0
    p.LightEmission=.36
    p.Brightness=1.65
   end
   p.Parent=container
   pool[n]=p
  end
  if colors[n]~=color then
   colors[n]=color
   p.Color=if preview then color else ColorSequence.new(color)
  end
  if preview then
   p.Transparency=opacity or 0
   local width=math.max(.002,w,tip or w)
   local len=(b-a).Magnitude
   p.Size=V(width*.56,width,math.max(.001,len))
   local target=tip and tip>w and a or b
   p.CFrame=if len>.0001 then CFrame.lookAt((a+b)*.5,target) else CFrame.new(a)
  else
   if not p.Enabled then p.Enabled=true end
   if alphas[n]~=(opacity or 0) then alphas[n]=opacity or 0 p.Transparency=NumberSequence.new(alphas[n]) end
   p.Width0,p.Width1=w,tip or w
   p.Attachment0.Position,p.Attachment1.Position=a,b
  end
 end
 local function finish()
  for j=n+1,#pool do
   if preview then pool[j].Transparency=1 else pool[j].Enabled=false end
  end
  n=0
 end
 return container,stroke,finish
end

local function star(draw,p,r,color,snow)
 if r<.001 then return end
 local count=snow and 3 or 2
 for j=1,count do
  local v=radial(j*pi/count,r*(j==1 and 1 or .68),0)
  draw(p-v,p+v,r*.31,color)
 end
end

local function motes(parent,color,smoke,down,mobile)
 local e=Instance.new("ParticleEmitter")
 e.Texture="rbxasset://textures/particles/"..(smoke and "smoke_main" or "sparkles_main")..".dds"
 e.Color=ColorSequence.new(color)
 e.LightInfluence=0
 e.LightEmission=smoke and .02 or .65
 e.Transparency=NumberSequence.new(smoke and .72 or .04,1)
 e.Size=NumberSequence.new(smoke and .24 or .14,smoke and .76 or .02)
 e.SpreadAngle=Vector2.new(45,45)
 e.Lifetime=NumberRange.new(.24,.58)
 e.Speed=NumberRange.new(.6,1.5)
 e.Acceleration=Vector3.yAxis*(down and -8 or 6)
 e.Rate=mobile and 5 or 12
 e.LockedToPart=true
 e.Parent=parent
end

function P.Hand(g,item,mobile,preview,arm)
 local id=item.Id
 local color=item.Glow or item.Color or g.Color
 local plasma,lava,ice,dragon=id=="plasma",id=="lava",id=="escarcha_2026",id=="dragon"
 if plasma then color=Color3.fromRGB(165,45,255)
 elseif dragon then color=Color3.fromRGB(255,47,23)
 elseif lava then color=Color3.fromRGB(255,86,8) end
 local light=color:Lerp(white,.62)
 local root,line,finish=brush(g,preview)
 local scale=g.Size.Z/1.3194
 local function draw(a,b,w,c,v,alpha)
  line(a*scale,b*scale,w*scale,c,v and v*scale,alpha)
 end
 local sign=g.Name=="LeftGlove" and 1 or -1
 local function shell(a,z)
  local r=math.sqrt(math.max(.02,1-((z-.16)/.51)^2))
  return V(sign*(.428*r*cos(a)-.024),.51*r*sin(a)+.006,z)
 end
 local function arc(z,r,start,length,w,c,slant)
  local steps=math.ceil(length*(mobile and 1.27 or 1.75))
  local function at(i)
   local a=start+i*length/steps
   return V(cos(a)*r,sin(a)*r*1.1,z+slant*cos(a-start))
  end
  for i=1,steps do draw(at(i-1),at(i),w,c) end
 end
 if not preview then
  if ice or dragon or id=="negro" then motes(root,ice and light or Color3.fromRGB(51,43,69),true,ice,mobile) end
  if plasma or lava or dragon or id=="galaxia" or id=="vortice" or ice then motes(root,color,false,lava or ice,mobile) end
  if lava or id=="naranja" then
   local fire=Instance.new("Fire")
   fire.Color,fire.SecondaryColor=color,Color3.fromRGB(255,181,45)
   fire.Heat,fire.Size=2,.75
   fire.Parent=root
  end
 end
 if ice or id=="diamante" then
  for i=1,(mobile and 3 or 5) do
   local a=i*2.4
   local shard=Instance.new("WedgePart")
   shard.Material=Enum.Material.Glass
   shard.Color=color
   shard.Transparency=.18
   shard.Size=V(.115,.18,ice and .44 or .26)*scale
   shard.CFrame=g.CFrame*CFrame.new(radial(a,.42,.13)*scale)*CFrame.Angles(0,0,a-pi/2)*CFrame.Angles(.68,0,0)
   shard.CanCollide,shard.CanTouch,shard.CanQuery,shard.CastShadow=false,false,false,false
   shard.Anchored=preview
   shard.Massless=true
   if not preview then
    local weld=Instance.new("WeldConstraint")
    weld.Part0,weld.Part1=g,shard
    weld.Parent=shard
   end
   shard.Parent=root
  end
 end
 if not preview and (plasma or lava) then
  local rim=Instance.new("Highlight")
  rim.Adornee=g
  rim.OutlineColor=color
  rim.FillTransparency=1
  rim.OutlineTransparency=.12
  rim.DepthMode=Enum.HighlightDepthMode.Occluded
  rim.Parent=root
 end
 local function animate(t,hit)
  local pulse=.5+.5*sin(t*5)
  local elbow=arm and arm.Parent and g.CFrame:PointToObjectSpace(arm.Position)/scale or V(0,0,-1.24)
  local up=preview and -Vector3.zAxis or g.CFrame:VectorToObjectSpace(Vector3.yAxis)
  local count=mobile and 3 or 5
  if plasma or lava then
   -- Red ramificada sobre el dorso curvo de la malla.
   for branch=0,2 do
    local last=shell(1.14,.33)
    for j=1,5 do
     local a=1.14+(branch-1)*j*.296+.13*sin(j*7.8+branch)
     local z=.33+j*(branch==1 and -.081 or .053)+.032*cos(j*4+branch)
     local p=shell(a,z)
     draw(last,p,.069,color,.052,.33)
     draw(last,p,.021+.015*pulse,light,.018)
     if j==3 then draw(p,shell(a+.38,z-.065),.023,color,0) end
     last=p
    end
   end
   star(draw,shell(1.14,.33),.075+.04*pulse,white)
   arc(-.58,.36,0,2*pi,.026,color,0)
   if plasma then arc(-.17,.355,0,2*pi,.024,light,0) end
  end
  if plasma or dragon or id=="galaxia" then
   local turns=dragon and 1 or (mobile and 2 or 3)
   local steps=mobile and 8 or 12
   for j=1,turns do
    local last
    for i=0,steps do
     local u=i/steps
     local a=if dragon then 1.35+.89*sin(t*3)+(u-1)*7.8 else t*3+u*4.1+j*2*pi/turns
     local p=radial(a,.49+.13*sin(u*5+t+j),.36*(1-u))+elbow*(u*1.42)
     if last then
      local w=if dragon then .04+.16*u else .008+.082*sin(pi*u)^2
      if id=="galaxia" then
       star(draw,p,.028+.043*sin(i+t*3)^2,i%2==0 and light or color)
      else
       draw(last,p,w,color,w*.89)
       if plasma and not mobile then draw(last,p,w*2.7,color,w*2,.76) end
       draw(last,p,w*.34,light,w*.23)
       if dragon or i%3==1 then draw(p,p+radial(a,.19,-.26),w,color,0) end
      end
     end
     last=p
    end
    if dragon then
     local f=radial(1.35+.89*sin(t*3)+pi/2,1,0)
     local jaw=last+f*.46
     draw(last,jaw,.38,color,.14)
     draw(jaw,jaw+f*.27,.14,Color3.fromRGB(255,147,21),0)
     for _,s in {-1,1} do
      local horn=V(0,0,s*.105)
      draw(last+horn,last+horn*2.5-f*.32,.075,light,0)
      draw(last+horn+f*.09,last+horn+f*.22,.087,white,0)
      draw(jaw+horn,jaw+horn*2+f*.07,.045,white,0)
     end
     draw(last,jaw+V(0,0,.17),.075,color,.025)
    end
   end
   if id=="galaxia" then
    for i=1,count*2 do star(draw,shell(sin(i+t)*1.12,.28+.26*cos(t+i*4)),.035+.036*sin(t*3+i)^2,white) end
   end
  elseif lava or id=="naranja" then
   for i=1,count+1 do
    local u=(t*1.42+i*.37)%1
    local p=radial(i*2.4,.4,.12)
    local m=p+up*(.26+u*.24)+radial(t*7+i,.09,0)
    draw(p,m,.16*(1-u),color,.09)
    draw(m,m+up*(.22+.22*u)+radial(i,.11,0),.10,Color3.fromRGB(255,180,54),0)
    if lava then draw(p-up*u*u,p-up*(u*u+.12),.068*(1-u),light,0) end
   end
  elseif ice or id=="diamante" then
   for i=1,count+1 do
    local a=i*2.4
    local p=radial(a,.34,.08)
    local q=p+radial(a,.17,.11)
    local tip=p+radial(a,ice and .32 or .21,ice and .34 or .19)
    draw(p,q,.07,color,.21)
    draw(q,tip,.21,light,0)
    draw(p,tip,.023,white,0)
    if ice then
     star(draw,radial(a+t,.55,.16)-up*((t+i*.3)%1),.073,light,true)
    else star(draw,tip,.09*sin(t*4+i)^2+.01,white) end
   end
  elseif id=="vortice" or id=="azul" then
   local tick=math.floor(t*13)
   for i=1,(id=="azul" and 1 or count-1) do
    local a=i*2.4+tick
    local p=radial(a,.32,.52)
    for j=1,7 do
     local u=j/7
     local q=radial(a+u+.28*sin(j*5+tick),.48+.1*cos(j*4+tick),.52*(1-u))+elbow*u
     draw(p,q,.069,color,.046,.35)
     draw(p,q,.024,white,.012)
     p=q
    end
    star(draw,p,.12,light)
   end
  elseif id=="celestiales" or id=="oro" or id=="corona" then
   local z=-.32+.08*sin(t*3)
   arc(z,.52,t,2*pi,.033,color,id=="oro" and .18 or 0)
   for i=1,count+1 do
    local a=t+i*2*pi/(count+1)
    local p=radial(a,.52,z)
    if id=="corona" then
     draw(p,radial(a+.34,.62,z+.32),.084,color,0)
     draw(radial(a+.68,.52,z),radial(a+.34,.62,z+.32),.084,light,0)
    elseif id=="oro" then
     draw(p,p+radial(a,.09,.03),.074,color)
    else
     star(draw,p,.115+.065*cos(i+t*5),white)
     draw(p,p+radial(a,.08,-.36),.065,color,0)
    end
   end
  elseif id=="cromo" or id=="neon_cian" or id=="neon_rosa" then
   for i=1,3 do
    local z=if id=="cromo" then .2+.26*sin(t*3+i*.18) else -.55+i*.21
    arc(z,.472,t*3+i*2,id=="neon_rosa" and 3.5 or 1.95,.038,i==2 and light or color,id=="neon_cian" and .29 or 0)
   end
  else
   -- Motivos pequeños en el puño para los básicos.
   local petals=id=="rosa" or id=="verde"
   local n=if id=="basicos" then 2 elseif id=="clasico" then 1 elseif petals then 5 else 3
   for i=1,n do
    local a=i*2*pi/n+t
    local p=radial(a,.48,.08)
    if petals then
     local m=p+radial(a,.11,.12)
     draw(p,m,.015,color,.12)
     draw(m,m+radial(a,.04,id=="verde" and .28 or .09),.12,light,0)
    elseif id=="blanco" then star(draw,p,.05+.08*pulse,white)
    elseif id=="morado" then draw(p,p+radial(a,.18,sin(t*3+i)*.38),.093,color,0)
    elseif id=="turquesa" then arc(.12,.49,a,1.34,.036,color,.14*sin(t*4))
    elseif id=="negro" then draw(p,p-up*.32,.052,Color3.fromRGB(65,60,78),0)
    else arc(-.48+i*.1,.36,t*(i==1 and 1 or -1),2*pi-.42,.017,light,.027*pulse) end
   end
  end
  if hit and hit>=0 and hit<.26 then
   local k=hit/.26
   for i=1,count*2 do
    local a=i*2.4
    local p=radial(a,.32+k*.75,.54)
    local q=p+radial(a,.36,.12)
    local w=(1-k)*.12
    if ice or id=="diamante" then draw(p,q,w*1.6,light,0) star(draw,q,w,white,true)
    elseif id=="vortice" or id=="azul" then
     local m=p+radial(a+.6,.25,0)
     draw(p,m,w,color) draw(m,q,w,white,0)
    elseif lava or dragon or id=="naranja" then draw(p,q-up*k*k,w*1.6,color,0) draw(p,q,w*.5,light,0)
    elseif plasma then draw(p,q+radial(a+1,.48,0),w,color,0) star(draw,p,w,white)
    elseif id=="galaxia" then star(draw,q+radial(a+1,.48,0),w*2,color) draw(p,q+radial(a+1,.48,0),w*.54,light,0)
    elseif id=="celestiales" or id=="oro" or id=="corona" then draw(p,q,w,color,0) star(draw,q,w*2,white)
    elseif id=="rosa" or id=="verde" then
     draw(p,q,w,color,w*1.6)
     draw(q,q+radial(a+.42,.22,.11),w*1.6,light,0)
    elseif id=="neon_rosa" or id=="neon_cian" or id=="turquesa" then
     draw(p,radial(a+.62,.32+k*.75,.54),w*.55,color)
    elseif id=="cromo" or id=="blanco" then star(draw,q,w*1.45,white)
    elseif id=="negro" or id=="morado" then draw(p,q,w*1.2,color,0)
    else draw(p,q,w,light,0) end
   end
  end
  finish()
 end
 return root,animate
end

-- El origen es el suelo. Reservamos el centro de la silueta a la altura de los ojos.
function P.Aura(parent,item,preview,mobile)
 local cfg=require(script.Parent.Config.Cosmetics).Look.Aura
 local theme=item.Effect
 local tier=cfg[theme] or cfg[item.Rarity]
 local radius=tier[1]
 local root,line,finish=brush(parent,preview)
 local color=item.Color
 local light=color:Lerp(white,.62)
 local shadow=theme=="Shadow"
 if not preview and (shadow or theme=="Ice") then
  for s=-1,1,2 do
   local a=Instance.new("Attachment",root)
   a.Position=V(s*radius,shadow and .5 or 2,0)
   motes(a,color,true,not shadow,mobile)
  end
 end
 local function step(t)
  local n=mobile and 5 or 9
  if preview then
   for i=1,24 do line(orbit(i*pi/12,radius,.08),orbit((i+1)*pi/12,radius,.08),.07,light) end
   for i=1,24 do line(orbit(i*.4+t,radius,i*.15),orbit((i+1)*.4+t,radius,(i+1)*.15),.042,light) end
  end
  for i=1,n do
   local a=i*2*pi/n
   local k=(t+i*.381)%1
   if theme=="Fire" then
    local p=orbit(a,radius*.9,.08)
    local h=(1.9+1.25*sin(i*3.52+t*4)^2)*(.78+.2*sin(t*8+i))
    local m=orbit(a+.16,radius,h*.44)
    local q=orbit(a+.22*sin(i+t*6),radius*.94,h)
    line(p,m,.08,color,.43)
    line(m,q,.43,color,0)
    line(p,m,.04,light,.18)
    line(m,q,.18,light,0)
    line(q,q+V(.18*k,.4*k,0),.08*(1-k),light,0)
   elseif theme=="Ice" then
    local p=orbit(a+t*.43,radius,1.45+.76*sin(2*t+i*4))
    local v=orbit(a+t,.13,.62)
    line(p-v,p,.025,color,.39)
    line(p,p+v,.39,light,0)
    line(p-v,p+v,.05,white)
    star(line,orbit(a-t*.6,radius*1.1,3.5*(1-k)),.095,light,true)
   elseif theme=="Stars" then
    local p=orbit(a+t*1.35,radius,1.85+1.38*sin(a+t*.9))
    star(line,p,.17+.08*cos(t*5+i),light)
    for j=1,3 do
     local q=orbit(a+t*1.35-j*.115,radius,1.85+1.38*sin(a+t*.9-j*.115))
     line(p,q,.05/j,color,.025/j)
     p=q
    end
   elseif theme=="Divine" then
    local p=orbit(a,radius,3.68*(1-k))
    line(p,p+Vector3.yAxis*(.4+k),.07,color,0)
    star(line,p,.115,light)
    for j=1,3 do
     local z=a+(j-1)*2*pi/(3*n)
     line(orbit(z,.81,5.84),orbit(z+2*pi/(3*n),.81,5.84),.046,color)
    end
   elseif shadow then
    local p=orbit(a-t,radius,.05)
    for j=1,6 do
     local u=j/6
     local q=orbit(a-t-u*u,radius*(1+.17*sin(t*3+i+u*5)),u*(2.6+sin(t*2+i)))
     line(p,q,.37*(1-u)+.06,color,.36*(1-u))
     if j>3 then line(p,q,.036,Color3.fromRGB(175,83,245),.015) end
     p=q
    end
   elseif theme=="Lightning" then
    local tick=math.floor(t*11)
    if (tick+i)%3~=0 then
     local p=orbit(a,radius,.1)
     for j=1,6 do
      local q=orbit(a+.26*sin(j*4+tick+i),radius*(1+.14*cos(tick+j)),j*.58)
      line(p,q,.095,color,.04)
      line(p,q,.03,white,.014)
      p=q
     end
    end
   elseif theme=="Silver" then
    local b=a-t*2.2
    for j=1,4 do
     local function leaf(u) return orbit(b+u*.66,radius+u*.35,.46+.3*sin(a+t*3)+u*.44) end
     line(leaf((j-1)/4),leaf(j/4),.12*sin(j*pi/5),light,.1*sin((j+1)*pi/5))
    end
   elseif preview then
    line(orbit(a,radius,.14),orbit(a+.34,radius*1.2,2+2*k),.084,white,0)
   end
  end
  finish()
 end
 return root,step
end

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
   local steps={}
   for _,g in model:GetChildren() do
    local _,step=P.Hand(g,item,false,true)
    table.insert(steps,step)
   end
   local elapsed=1
   local connection
   connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
    if not view.Parent then connection:Disconnect() return end
    elapsed+=dt
    if elapsed<1/30 then return end
    elapsed=0
    local t=os.clock()
    cam.CFrame=CFrame.Angles(0,.52*math.sin(t),0)*CFrame.lookAt(V(0,.15,5.6),V(0,-.18,0))
    for _,step in steps do step(t) end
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
