-- Cargar después de tools/review_body.luau en Edit. Mide el pie bajo que retrocede respecto a la raíz.
local RS=game.ServerStorage.RevisionModulos
local Seq=require(RS.BoxerKeyframes)
local Clearance=require(RS.BodyClearance)
_G.MeasureGait=function(level)
 local m=_G.BodyCheck.model(level)
 local seq=Seq.Build("Caminar",m)
 local keys=seq:GetKeyframes()
 table.sort(keys,function(a,b) return a.Time<b.Time end)
 local rows={} local low=math.huge
 for _,k in keys do
  local cf=Clearance.Solve(m,function(part) local p=k:FindFirstChild(part,true) return p and p.CFrame or CFrame.identity end)
  local row={t=k.Time}
  for _,side in {"Left","Right"} do
   local f=cf[side.."Foot"] local s=m[side.."Foot"].Size/2
   local bottom=f.Position.Y-math.sqrt((f.RightVector.Y*s.X)^2+(f.UpVector.Y*s.Y)^2+(f.LookVector.Y*s.Z)^2)
   row[side]={p=f.Position,y=bottom} low=math.min(low,bottom)
  end
  table.insert(rows,row)
 end
 local speeds={}
 for i=2,#rows do for _,side in {"Left","Right"} do
  local a,b=rows[i-1][side],rows[i][side]
  local v=(b.p-a.p)/(rows[i].t-rows[i-1].t)
  if b.y<low+.15 and a.y<low+.15 and v.Z>0 then table.insert(speeds,v.Z) end
 end end
 table.sort(speeds)
 local median=speeds[math.ceil(#speeds/2)]
 seq:Destroy()
 return {level=level,low=low,median=median,min=speeds[1],max=speeds[#speeds],samples=#speeds,length=keys[#keys].Time}
end
-- Muestreo a 60 Hz: posición mundial de la bota con raíz avanzando a la velocidad indicada.
-- Excluye vuelo, aterrizaje y cambio de apoyo; estos no son deslizamiento de un pie plantado.
_G.CheckGait=function(level,speed)
 local m=_G.BodyCheck.model(level) local seq=Seq.Build("Caminar",m)
 local keys=seq:GetKeyframes() table.sort(keys,function(a,b) return a.Time<b.Time end)
 local rate=speed/require(RS.Config.Boxer).Jogging.CycleSpeed
 local duration=keys[#keys].Time local last local values={}
 for elapsed=0,duration/rate,1/60 do
  local t=elapsed*rate local a,b
  for i=1,#keys-1 do if keys[i].Time<=t and keys[i+1].Time>=t then a,b=keys[i],keys[i+1] break end end
  if a then
   local side=a:GetAttribute("JoggingSupport")
   if side~="" and side==b:GetAttribute("JoggingSupport") then
    local f=(t-a.Time)/(b.Time-a.Time)
    local cf=Clearance.Solve(m,function(part)
     local x,y=a:FindFirstChild(part,true),b:FindFirstChild(part,true)
     return x and y and x.CFrame:Lerp(y.CFrame,f) or CFrame.identity
    end)
    local p=cf[side.."Foot"].Position-Vector3.new(0,0,speed*elapsed)
    if last and last.side==side and elapsed-last.t<.02 then
     local d=(p-last.p)*Vector3.new(1,0,1)
     table.insert(values,d.Magnitude/(elapsed-last.t))
    end
    last={side=side,t=elapsed,p=p}
   else last=nil end
  end
 end
 table.sort(values) seq:Destroy()
 return {level=level,speed=speed,rate=rate,samples=#values,median=values[math.ceil(#values/2)],max=values[#values]}
end
return "medidor listo"
