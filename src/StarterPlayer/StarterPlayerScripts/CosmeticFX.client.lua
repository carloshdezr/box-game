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
local cheered=setmetatable({},{__mode="k"})
local Energia=require(RS.Energia)
local EnergiaCfg=require(RS.Config.Energia)
local function clear(c) local data=cache[c] if data then
 for _,p in data.pulses or {} do if p.sa then p.sa.EmissiveStrength=p.base end end
 for _,o in data.items do o:Destroy() end cache[c]=nil end end
local Look=C.Look
-- Entrada y festejo: una vez, en los pies del boxeador (recetas en Config/Energia.lua).
local function feet(c,r)
 return Energia.FloorBelow(r.Position,{c}) or r.Position-Vector3.new(0,3,0)
end
local function entrance(c,r)
 local floor=feet(c,r)
 local entry=C.Item("Entrada",c:GetAttribute("EntradaEstilo"))
 local recipe=entry and EnergiaCfg.Entrances[entry.Id]
 if recipe then Energia.Play(recipe,{Pos=floor,Ground=floor,Root=r}) end
 -- Guante Mítico: además su propia entrada, después de la equipada.
 local glove=EnergiaCfg.Gloves[c:GetAttribute("GuanteEstilo") or ""]
 if glove and glove.Rise then
  task.delay(recipe and C.Visual.RiseDelay or 0,function()
   if r.Parent then Energia.Play(glove.Rise,{Pos=floor,Ground=floor,Root=r}) end
  end)
 end
end
local function celebrate(c,r)
 local emote=C.EmoteById[c:GetAttribute("Festejo") or ""]
 if not emote or c:GetAttribute("PoseEntrada") then return end
 local tier=EnergiaCfg.EmoteTier[emote.Rarity]
 local recipe=EnergiaCfg.Emotes[emote.Id] or tier and tier(emote.Color)
 if not recipe then return end
 local floor=feet(c,r)
 local started=c:GetAttribute("FestejoInicio")
 Energia.Play(recipe,{Pos=floor,Ground=floor,Root=r,Life=emote.Seconds,
  Alive=function() return c:GetAttribute("FestejoInicio")==started and (c:GetAttribute("FestejoHasta") or 0)>workspace:GetServerTimeNow() end})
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
   -- Guante Mítico: aura completa de su tema. Con otra aura puesta solo queda la figura (dragón, aros, cristales).
   local own=EnergiaCfg.Gloves[c:GetAttribute("GuanteEstilo") or ""]
   if own and own.Body and gloves then
    local holder,step=Energia.Aura(r,{Effect=own.Body},mobile,{Spec=EnergiaCfg.Auras[own.Body],Only=d.stepAura~=nil})
    d.stepBody=step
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
     if root then
      table.insert(d.items,root)
      d.hands[side]={step=step}
     end
     if not tier then continue end
     local sa=g:FindFirstChildOfClass("SurfaceAppearance")
     if sa and sa.EmissiveStrength>0 then table.insert(d.pulses,{sa=sa,base=sa.EmissiveStrength}) end
    end end
   end
  end
  local fighting=c:GetAttribute("EntradaInicio")
  if fighting and fighting~=entered[c] and workspace:GetServerTimeNow()-fighting<C.Visual.EntranceSeconds then
   entrance(c,r)
  end
  entered[c]=fighting
  local cheer=c:GetAttribute("FestejoInicio")
  if cheer and cheer~=cheered[c] and workspace:GetServerTimeNow()-cheer<.6 then celebrate(c,r) end
  cheered[c]=cheer
 end
 for c in cache do if not keep[c] then clear(c) end end
end)


Run.RenderStepped:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 for c,d in cache do
  if not c.Parent then continue end
  if d.stepAura and c:FindFirstChild("HumanoidRootPart") then d.stepAura(dt) end
  if d.stepBody and c:FindFirstChild("HumanoidRootPart") then d.stepBody(dt) end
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
