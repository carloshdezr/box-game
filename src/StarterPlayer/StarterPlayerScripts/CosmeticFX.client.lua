-- Auras, entrada, efectos de guante y estelas: cliente, distancia y cupo por dispositivo.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local Input=game:GetService("UserInputService")
local C=require(RS.Config.Cosmetics)
local Feel=require(RS.Config.Feel)
local cache={}
local entered=setmetatable({},{__mode="k"})
local Energia=require(RS.Energia)
local EnergiaCfg=require(RS.Config.Energia)
local function clear(c) local data=cache[c] if data then
 for _,p in data.pulses or {} do if p.sa then p.sa.EmissiveStrength=p.base end end
 for _,o in data.items do o:Destroy() end cache[c]=nil end end
local FlipFX=require(RS.FlipFX)
local Look=C.Look
local rng=Random.new()
local function unit() return rng:NextUnitVector() end

local accentFor={Lightning="rayo",Stars="destello",Ice="destello",Sparks="destello"}
-- Color tenue: menos saturado y brillante, y más cerca del blanco grisáceo.
local function mute(color)
 local h,sat,v=color:ToHSV()
 return Color3.fromHSV(h,sat*Look.Sat,v*Look.Val):Lerp(Look.White,Look.Mix)
end
-- Entrada al ring (una vez): figuras sueltas en el mundo, no van pegadas a nada.
local function spark(at,color,kind,size,speed,life)
 local sheet=kind=="rayo" and "rayo" or "destello"
 FlipFX.Emit2(sheet,at,{size=size*(sheet=="rayo" and 1.8 or 1.4),life=life or rng:NextNumber(.16,.24),color=mute(color),bodyColor=Look.White,
  rot=rng:NextNumber(0,360),vel=unit()*speed+Vector3.new(0,speed*.3,0)})
end
local function flame(at,color,height,life)
 FlipFX.Emit2("aura3",at,{size=height*1.25,life=life,color=mute(color),bodyColor=Look.White,orient="up",vel=Vector3.new(0,rng:NextNumber(3,4.5),0)})
end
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
  if not d or d.key~=key or d.gloves~=gloves or (gloves and (d.left~=gloves:FindFirstChild("LeftGlove") or d.right~=gloves:FindFirstChild("RightGlove"))) then
   clear(c) d={key=key,gloves=gloves,items={}} cache[c]=d
   if gloves then d.left=gloves:FindFirstChild("LeftGlove") d.right=gloves:FindFirstChild("RightGlove") end
   local aura=C.Item("Aura",c:GetAttribute("AuraEstilo"))
   if aura and aura.Effect then
    local holder,step=Energia.Aura(r,aura,mobile)
    d.stepAura=step
    table.insert(d.items,holder)
   end
   local style=C.Item("Guante",c:GetAttribute("GuanteEstilo") or C.DefaultGlove)
   d.style=style
   local tier=style and C.GloveTier[style.Rarity]
   d.hit=c:GetAttribute("ImpactoInicio")
   d.hands={}
   d.pulses={}
   if style and gloves then
    d.color=(EnergiaCfg.Gloves[style.Id] or EnergiaCfg.Gloves.basicos).Color
    for _,g in gloves:GetChildren() do if g:IsA("BasePart") and (g.Name=="LeftGlove" or g.Name=="RightGlove") then
     local side=g.Name:sub(1,4)=="Left" and "Left" or "Right"
     local root,step=Energia.Hand(g,style,mobile,c:FindFirstChild(side.."LowerArm"))
     table.insert(d.items,root)
     d.hands[side]={step=step}
     if not tier then continue end
     local sa=g:FindFirstChildOfClass("SurfaceAppearance")
     if sa and sa.EmissiveStrength>0 then table.insert(d.pulses,{sa=sa,base=sa.EmissiveStrength}) end
    end end
   end
  end
  local fighting=c:GetAttribute("EntradaInicio")
  if fighting and fighting~=entered[c] and workspace:GetServerTimeNow()-fighting<C.Visual.EntranceSeconds then
   local entry=C.Item("Entrada",c:GetAttribute("EntradaEstilo"))
   if entry and entry.Effect then
    for _=1,(mobile and 10 or 22) do
     local at=r.Position+Vector3.new(rng:NextNumber(-1.5,1.5),rng:NextNumber(-2.5,1),rng:NextNumber(-1.5,1.5))
     if entry.Effect=="Fire" then flame(at,entry.Color,1.6,rng:NextNumber(.3,.45))
     else spark(at,entry.Color,accentFor[entry.Effect] or "destello",.55,rng:NextNumber(3,6),rng:NextNumber(.2,.3)) end
    end
   end
  end
  entered[c]=fighting
 end
 for c in cache do if not keep[c] then clear(c) end end
end)


Run.RenderStepped:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 for c,d in cache do
  if not c.Parent then continue end
  if d.stepAura and c:FindFirstChild("HumanoidRootPart") then d.stepAura(dt) end
  local hit=c:GetAttribute("ImpactoInicio")
  if hit and hit~=d.hit then
   d.hit=hit
   local move=Feel.Punch.Moves[c:GetAttribute("Golpe")]
   if move and d.hands[move.Hand] then
    d.hands[move.Hand].hit=hit
    d.elapsed=1
   end
  end
  d.elapsed=(d.elapsed or 1)+dt
  if d.elapsed<1/Look.HandHz[Input.PreferredInput==Enum.PreferredInput.Touch and 2 or 1] then continue end
  d.elapsed=0
  for _,p in d.pulses do p.sa.EmissiveStrength=p.base*(.88+.37*math.sin(now*5)) end
  for _,hand in d.hands do hand.step(now,hand.hit and now-hand.hit) end
 end
end)
