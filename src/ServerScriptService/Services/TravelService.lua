local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Config.Travel)
local Building=require(RS.Config.Gym)
local Sign=require(RS.SignKit)
local Service={}
local pending={}
local function eligible(p)
 local c=p.Character local h=c and c:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 or p:GetAttribute("EstadoDatos")~="Listo" then return false end
 if p:GetAttribute("EnPelea") or c:GetAttribute("EnPelea") or p:GetAttribute("TrainingStation") or p:GetAttribute("Aparato") then return false end
 local now=workspace:GetServerTimeNow()
 if now-(c:GetAttribute("GolpeInicio") or 0)<C.RecentActionSeconds or now-(c:GetAttribute("EsquiveInicio") or 0)<C.RecentActionSeconds then return false end
 return true
end
function Service.Start()
 local remote=Instance.new("RemoteFunction") remote.Name="Viajar" remote.Parent=RS.Remotes
 remote.OnServerInvoke=function(p,destination)
  local target=type(destination)=="string" and C.Destinations[destination]
  if not target or pending[p] or not eligible(p) then return false,"Termina la pelea o el ejercicio antes de viajar" end
  if destination~="Gym" and destination~="Lobby" and destination~="Rings" and p:GetAttribute("Area")~="Gym" then return false,"Entra al gym primero" end
  pending[p]=true
  local c=p.Character
  local ok=pcall(function() p:RequestStreamAroundAsync(target,C.StreamTimeout) end)
  if not ok or p.Character~=c or not eligible(p) then pending[p]=nil return false,"No se pudo viajar; intenta otra vez" end
  c:PivotTo(CFrame.lookAt(target,target+Vector3.new(0,0,-1)))
  local r=c:FindFirstChild("HumanoidRootPart") if r then r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=Vector3.zero end
  task.delay(C.CooldownSeconds,function() pending[p]=nil end)
  return true
 end
 local function portal(name,position,destination)
  local m=Instance.new("Model") m.Name="Portal"..name m.Parent=workspace
  local function part(n,size,at,color,mat)
   local p=Instance.new("Part") p.Name=n p.Size=size p.Position=at p.Anchored=true p.Color=color p.Material=mat p.Parent=m return p
  end
  for _,x in {-4,4} do part("Marco",Vector3.new(.6,10,.8),position+Vector3.new(x,5,0),Color3.fromRGB(62,70,84),Enum.Material.Metal) end
  local door=part("Puerta",Vector3.new(7.4,9,.4),position+Vector3.new(0,4.5,0),Color3.fromRGB(36,56,67),Enum.Material.DiamondPlate)
  local sign=part("Rotulo",Vector3.new(9,2,.2),position+Vector3.new(0,10.5,.2),Color3.fromRGB(180,149,88),Enum.Material.Metal)
  Sign.Board(sign,{Title=name,Color=Color3.fromRGB(45,123,255)},"Both",35)
  local prompt=Instance.new("ProximityPrompt") prompt.Name="ViajePortal" prompt.ActionText="Ir a "..name prompt.ObjectText=name prompt:SetAttribute("Destino",destination)
  prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.MaxActivationDistance=12 prompt.RequiresLineOfSight=false prompt.Parent=door
 end
 portal("GYM",Building.Origin + Building.Lobby.Portal,"Gym")
 portal("LOBBY",C.Origin+Vector3.new(-8,.5,61),"Lobby")
 portal("RINGS",C.Origin+Vector3.new(8,.5,61),"Rings")
 Players.PlayerRemoving:Connect(function(p) pending[p]=nil end)
end
return Service
