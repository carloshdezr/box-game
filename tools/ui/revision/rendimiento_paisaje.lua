-- Rendimiento (cliente, Studio) en 3 lugares con la cámara fija mirando hacia afuera: FPS de 6 s, peor 5 %,
-- memoria total del cliente y piezas cargadas. Mismo recorrido antes y después del paisaje.
local RS=game:GetService("RunService") local Stats=game:GetService("Stats")
local pl=game.Players.LocalPlayer local c=pl.Character local cam=workspace.CurrentCamera
local spots={
 {"lobby",Vector3.new(0,24,61),Vector3.new(0,26,66),Vector3.new(0,28,40)},
 {"rings_ventana",Vector3.new(-50,24,-40),Vector3.new(-50,28,-40),Vector3.new(-90,36,-40)},
 {"gym",Vector3.new(1600,24,0),Vector3.new(1600,27,0),Vector3.new(1680,32,0)},
}
local out={}
for _,s in ipairs(spots) do
 if c then c.HumanoidRootPart.Anchored=true c:PivotTo(CFrame.new(s[2])) end
 pcall(function() pl:RequestStreamAroundAsync(s[2]) end)
 cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(s[3],s[4])
 task.wait(4)
 local times={} local last=os.clock()
 local con=RS.RenderStepped:Connect(function() local n=os.clock() table.insert(times,n-last) last=n end)
 task.wait(6) con:Disconnect()
 table.sort(times) local sum=0 for _,d in ipairs(times) do sum+=d end
 local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
 table.insert(out,string.format("%s: fps %.1f | 5%% peores %.1f | memoria %.0f MB | piezas cargadas %d",s[1],#times/sum,1/times[math.max(1,math.floor(#times*0.95))],Stats:GetTotalMemoryUsageMb(),parts))
end
cam.CameraType=Enum.CameraType.Custom
if c then c.HumanoidRootPart.Anchored=false c:PivotTo(CFrame.new(0,24,61)) end
return table.concat(out,"\n")
