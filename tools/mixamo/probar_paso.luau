-- Validación breve en Play Client. No remotes, premios ni cambios de datos. Limpia el control al terminar.
local Run=game:GetService("RunService")
local p=game.Players.LocalPlayer
local c=p.Character local h=c.Humanoid local root=c.HumanoidRootPart
local seq=require(game.ReplicatedStorage.BoxerKeyframes).Build("Caminar",c)
local keys=seq:GetKeyframes() table.sort(keys,function(a,b)return a.Time<b.Time end)
local function support(t)
 for i=1,#keys-1 do
  if t>=keys[i].Time and t<keys[i+1].Time then
   local side=keys[i]:GetAttribute("JoggingSupport")
   if side~="" and side==keys[i+1]:GetAttribute("JoggingSupport") then return side end
   return nil
  end
 end
end
local function median(a) table.sort(a) return a[math.ceil(#a/2)] end
local results={}
local ok,err=pcall(function()
 for _,speed in {16,17,19} do
  c:PivotTo(_G.start) root.AssemblyLinearVelocity=Vector3.zero _G.walk=speed
  task.wait(.5)
  local samples,velocities={},{} local last local started=os.clock()
  while os.clock()-started<2 do
   Run.PostSimulation:Wait()
   local now=os.clock() local track
   for _,t in h.Animator:GetPlayingAnimationTracks() do if t.Name=="Caminar" then track=t break end end
   if track and track.WeightCurrent>.99 then
    local side=support(track.TimePosition)
    local v=(root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude
    table.insert(velocities,v)
    if side and v>speed-.5 then
     local foot=c[side.."Foot"].Position
     if last and last.side==side and track.TimePosition>last.phase then
      local slip=((foot-last.p)*Vector3.new(1,0,1)).Magnitude/(now-last.t)
      table.insert(samples,slip)
     end
     last={side=side,p=foot,t=now,phase=track.TimePosition}
    else last=nil end
   end
  end
  table.insert(results,{speed=speed,actual=median(velocities),slipMedian=median(samples),slipMax=samples[#samples],samples=#samples})
 end
end)
Run:UnbindFromRenderStep("JoggingReview") h:Move(Vector3.zero,false)
c:PivotTo(_G.start) seq:Destroy()
if not ok then error(err) end
return results
