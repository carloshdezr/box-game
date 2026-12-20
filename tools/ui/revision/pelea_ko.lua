-- Pelea de prueba (servidor, Studio): espera el round, golpea al rival hasta el KO y deja ver el resultado.
local D for _,d in ipairs(game.ServerScriptService:GetDescendants()) do if d:IsA("BindableFunction") and d.Name=="StudioDebug" then D=d end end
local function act(...) return select(2,pcall(D.Invoke,D,...)) end
for i=1,40 do if tostring(act("Fight",nil,"Estado")):find("estado=Round") then break end task.wait(0.5) end
local p=game.Players:GetPlayers()[1]
local npc=act("Fight",nil,"Rival")
local c=p.Character
local center=c:GetAttribute("RingCentro") local lim=c:GetAttribute("RingLimite")
act("Fight",nil,"IA",false)
local y=npc.HumanoidRootPart.Position.Y
local npos=Vector3.new(center.X+lim-0.3,y,center.Z)
npc:PivotTo(CFrame.lookAt(npos,npos-Vector3.new(1,0,0)))
for i=1,44 do
 local b=npc.HumanoidRootPart.Position
 c:PivotTo(CFrame.lookAt(b-Vector3.new(3.2,0,0),b))
 act("Punch") task.wait(0.62)
end
act("Fight",nil,"VidaRival",1)
for i=1,10 do
 local b=npc.HumanoidRootPart.Position
 c:PivotTo(CFrame.lookAt(b-Vector3.new(3.2,0,0),b))
 act("Punch") task.wait(0.5)
 if tostring(act("Fight",nil,"Estado")):find("KO") then break end
end
task.wait(3)
local r=npc.HumanoidRootPart.Position
return tostring(act("Fight",nil,"Estado")).." npc="..tostring(r).." centro="..tostring(center).." lim="..lim.." dx="..(r.X-center.X)
