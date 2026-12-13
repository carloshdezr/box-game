-- Auras, entrada, brillo y estelas: cliente, distancia y cupo por dispositivo.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local Input=game:GetService("UserInputService")
local C=require(RS.Config.Cosmetics)
local Feel=require(RS.Config.Feel)
local Audio=require(RS.PresentationAudio)
local cache={}
local entered=setmetatable({},{__mode="k"})
local function emitter(parent,color,kind,rate)
 local e=Instance.new("ParticleEmitter") e.Name="CosmeticoFX"
 e.Texture=kind=="Fire" and "rbxasset://textures/particles/fire_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
 e.Color=ColorSequence.new(color) e.Rate=rate e.Lifetime=NumberRange.new(.3,.7) e.Speed=NumberRange.new(.2,1.1)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,kind=="Fire" and .4 or .18),NumberSequenceKeypoint.new(1,0)})
 e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(kind=="Ice" and 10 or -90,kind=="Ice" and 35 or 90)
 e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.7,.35),NumberSequenceKeypoint.new(1,1)})
 e.LightEmission=.7 e.SpreadAngle=Vector2.new(180,180) e.Parent=parent return e
end
local function clear(c) local data=cache[c] if data then for _,o in data.items do o:Destroy() end cache[c]=nil end end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt if elapsed<.1 then return end elapsed=0
 local camera=workspace.CurrentCamera if not camera then return end
 local mobile=Input.PreferredInput==Enum.PreferredInput.Touch
 local list=Tags:GetTagged("BoxerNPC") for _,p in Players:GetPlayers() do if p.Character then table.insert(list,p.Character) end end
 table.sort(list,function(a,b) return (a:GetPivot().Position-camera.CFrame.Position).Magnitude<(b:GetPivot().Position-camera.CFrame.Position).Magnitude end)
 local keep={}
 for i,c in list do
  local r=c:FindFirstChild("HumanoidRootPart") local gloves=c:FindFirstChild("BoxingGloves")
  if not r or i>(mobile and C.Visual.MobileCharacters or C.Visual.MaxCharacters) or (r.Position-camera.CFrame.Position).Magnitude>(mobile and C.Visual.MobileDistance or C.Visual.MaxDistance) then continue end
  keep[c]=true
  local key=tostring(c:GetAttribute("GuanteEstilo"))..":"..tostring(c:GetAttribute("AuraEstilo"))..":"..tostring(c:GetAttribute("EntradaEstilo"))..":"..tostring(mobile)
  local d=cache[c]
  if not d or d.key~=key or d.gloves~=gloves then
   clear(c) d={key=key,gloves=gloves,items={},trails={},emitters={}} cache[c]=d
   local aura=C.Item("Aura",c:GetAttribute("AuraEstilo"))
   if aura and aura.Effect then local e=emitter(r,aura.Color,aura.Effect,mobile and C.Visual.MobileRate or C.Visual.AuraRate) e.Speed=NumberRange.new(2,4) e.Lifetime=NumberRange.new(.6,1.2) e.Acceleration=Vector3.new(0,1.5,0) table.insert(d.items,e) end
   local style=C.Item("Guante",c:GetAttribute("GuanteEstilo"))
   d.style=style
   if style and style.Shape and gloves then
    for _,g in gloves:GetChildren() do if g:IsA("BasePart") and (g.Name=="LeftGlove" or g.Name=="RightGlove") then
     local a=Instance.new("Attachment") a.Position=Vector3.new(-g.Size.X*.4,0,0) a.Parent=g
     local b=Instance.new("Attachment") b.Position=Vector3.new(g.Size.X*.4,0,0) b.Parent=g
     local t=Instance.new("Trail") t.Attachment0=a t.Attachment1=b t.Lifetime=C.Visual.TrailLife t.Color=ColorSequence.new(style.Color) t.LightEmission=1 t.Enabled=false t.Parent=g
     local e=emitter(g,style.Color,style.Effect,mobile and C.Visual.MobileRate or C.Visual.GloveRate)
     for _,o in {a,b,t,e} do table.insert(d.items,o) end table.insert(d.trails,{trail=t,side=g.Name:sub(1,4)=="Left" and "Left" or "Right"}) table.insert(d.emitters,e)
    end end
   end
  end
  local at=c:GetAttribute("GolpeInicio") or 0 local active=workspace:GetServerTimeNow()-at<(c:GetAttribute("GolpeDuracion") or 0)
  local now=workspace:GetServerTimeNow() local hitTime=c:GetAttribute("GolpeImpactoEn") or 0
  local move=Feel.Punch.Moves[c:GetAttribute("Golpe")]
  for _,data in d.trails do data.trail.Enabled=active and move~=nil and data.side==move.Hand and now>=hitTime-Feel.Trail.LeadSeconds and now<=hitTime+Feel.Trail.TailSeconds end
  for _,e in d.emitters do e.LightEmission=.65+.25*math.sin(os.clock()*3) end
  local hit=c:GetAttribute("ImpactoInicio")
  if hit and hit~=d.hit then d.hit=hit end -- Un solo impacto seco; no sumar sonidos de cosméticos.
  local fighting=c:GetAttribute("EntradaInicio")
  if fighting and fighting~=entered[c] and workspace:GetServerTimeNow()-fighting<C.Visual.EntranceSeconds then
   local entry=C.Item("Entrada",c:GetAttribute("EntradaEstilo"))
   if entry and entry.Effect then local e=emitter(r,entry.Color,entry.Effect,0) e:Emit(mobile and 10 or 22) game:GetService("Debris"):AddItem(e,C.Visual.EntranceSeconds)  end
  end
  entered[c]=fighting
 end
 for c in cache do if not keep[c] then clear(c) end end
end)
