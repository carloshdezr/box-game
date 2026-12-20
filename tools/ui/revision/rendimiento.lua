-- Rendimiento (cliente, Studio): FPS de 10 s en el lobby, piezas, sombras, luces y MeshParts de muebles.
local RS=game:GetService("RunService")
local c0=game.Players.LocalPlayer.Character
if c0 then c0:PivotTo(CFrame.new(0,24,61)) end
task.wait(3)
local times={} local last=os.clock()
local c=RS.RenderStepped:Connect(function() local n=os.clock() table.insert(times,n-last) last=n end)
task.wait(10) c:Disconnect()
table.sort(times) local s=0 for _,d in ipairs(times) do s+=d end
local parts,shadows,lights,muebles=0,0,0,0
for _,d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") then parts+=1 if d.CastShadow then shadows+=1 end
		if d:IsA("MeshPart") and d.Name:match("^%l+%u") and d.Parent and d.Parent:IsA("Model") and require(game.ReplicatedStorage.Config.Muebles)[d.Parent.Name] then muebles+=1 end
	elseif d:IsA("Light") then lights+=1 end
end
local v=workspace.CurrentCamera.ViewportSize
return string.format("%dx%d | fps medio %.1f | 5%% peores %.1f | piezas %d | sombras %d | luces %d | piezas de muebles %d",v.X,v.Y,#times/s,1/times[math.max(1,math.floor(#times*0.95))],parts,shadows,lights,muebles)
