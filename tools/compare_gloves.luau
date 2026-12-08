-- Ejecutar por MCP en Edit del único lugar autorizado. Previews temporales; no guardar el lugar.
assert(game.PlaceId==111090309292395)
local RS=game.ReplicatedStorage
local Rig=require(RS.BoxerRig)
local Character=require(RS.Config.Character)
local Sequences=require(RS.BoxerKeyframes)
local Settings=require(RS.Config.Boxer)
local original=workspace:FindFirstChild("Boxeador Candidato B")
assert(original,"Falta la referencia B del lugar")
if workspace:FindFirstChild("ComparacionGuantes") then workspace.ComparacionGuantes:Destroy() end
local stage=Instance.new("Folder"); stage.Name="ComparacionGuantes"; stage.Parent=workspace
local savedCamera={CFrame=workspace.CurrentCamera.CFrame,FOV=workspace.CurrentCamera.FieldOfView}
local models={}
for i,ratio in ipairs({1,.8,.65}) do
 local m=Instance.new("Model"); m.Name=tostring(math.floor(ratio*100)); m.Parent=stage
 local root=original.HumanoidRootPart:Clone(); root:ClearAllChildren(); root.PivotOffset=CFrame.identity; root.Parent=m
 local a=Instance.new("Attachment"); a.Name="RootRigAttachment"; a.Parent=root
 local hum=Instance.new("Humanoid"); hum.AutomaticScalingEnabled=false; hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.Parent=m
 m.PrimaryPart=root
 for name,spec in pairs(Character.Parts) do
  assert(tostring(original[name].MeshId):match("%d+$")==tostring(spec.Mesh),"Malla distinta "..name)
  local part=original[name]:Clone()
  for _,x in ipairs(part:GetChildren()) do if not x:IsA("SurfaceAppearance") then x:Destroy() end end
  part.Parent=m
  for attachmentName,values in pairs(spec.Attachments) do
   local at=Instance.new("Attachment"); at.Name=attachmentName
   at.CFrame=#values==12 and CFrame.new(unpack(values)) or CFrame.new(unpack(values)); at.Parent=part
  end
 end
 for name,j in pairs(Character.Joints) do
  local motor=Instance.new("Motor6D"); motor.Name=name; motor.Part0=m[j[1]]; motor.Part1=m[j[2]]
  motor.Parent=m[j[2]]
 end
 m:SetAttribute("ColorJugador",Color3.fromRGB(215,35,45))
 models[i]={model=m,ratio=ratio}
end
local floor=Instance.new("Part");floor.Name="Fondo";floor.Anchored=true;floor.Size=Vector3.new(24,.2,12);floor.Position=Vector3.new(0,99.9,0);floor.Color=Color3.fromRGB(44,49,60);floor.Parent=stage
local wall=Instance.new("Part");wall.Name="Pared";wall.Anchored=true;wall.Size=Vector3.new(24,14,.2);wall.Position=Vector3.new(0,106,4);wall.Color=Color3.fromRGB(65,72,86);wall.Parent=stage
local function sample(sequence,t)
 local keys=sequence:GetKeyframes();table.sort(keys,function(a,b)return a.Time<b.Time end)
 local a,b=keys[1],keys[#keys]
 for i=1,#keys-1 do if keys[i].Time<=t and keys[i+1].Time>=t then a,b=keys[i],keys[i+1];break end end
 local fraction=b.Time>a.Time and math.clamp((t-a.Time)/(b.Time-a.Time),0,1) or 0
 local poses={}
 for _,p in ipairs(a:GetDescendants()) do if p:IsA("Pose") then
  local other=b:FindFirstChild(p.Name,true)
  poses[p.Name]=p.CFrame:Lerp(other and other.CFrame or p.CFrame,fraction)
 end end
 return poses
end
local function pose(m,name,t)
 local seq=Sequences.Build(name,m);local transforms=sample(seq,t);seq:Destroy()
 for _,j in ipairs(m:GetDescendants()) do if j:IsA("Motor6D") then
  j.C0=j:GetAttribute("BaseC0")*(transforms[j.Part1.Name] or CFrame.identity)
 end end
 Rig.AssemblePreview(m)
end
_G.GloveReview={}
function _G.GloveReview.show(physique,name,side,time)
 local stat=physique=="Bestia" and 300 or 1
 local results={}
 for i,item in ipairs(models) do
  local m=item.model
  Rig.Scale(m,{Fuerza=stat,Velocidad=stat,Stamina=stat,Defensa=stat})
  for _,j in ipairs(m:GetDescendants()) do
   if j:IsA("Motor6D") then j:SetAttribute("BaseC0",j.C0) end
   if j:IsA("BasePart") then j.Anchored=true;j.CanCollide=false end
  end
  for _,g in ipairs(m.BoxingGloves:GetChildren()) do g.Size*=1.25/Character.GloveScale*item.ratio end
  local duration=Settings.PunchSeconds[name] or Settings.AnimationSeconds[name]
  pose(m,name,time or duration*.5)
  local box,size=m:GetBoundingBox()
  local rotation=side and CFrame.Angles(0,math.pi/2,0) or CFrame.identity
  m:PivotTo(CFrame.new((2-i)*6,100-(box.Position.Y-size.Y/2),0)*rotation)
  local head=m.Head
  local gaps={}
  for _,g in ipairs(m.BoxingGloves:GetChildren()) do
   local relative=head.CFrame:ToObjectSpace(g.CFrame)
   local v=relative.Position
   local half=g.Size*.5
   local zSupport=math.sqrt((relative.RightVector.Z*half.X)^2+(relative.UpVector.Z*half.Y)^2+(relative.LookVector.Z*half.Z)^2)
   gaps[g.Name]={faceGap=head.FaceFrontAttachment.Position.Z-(v.Z+zSupport),center=tostring(v),size=tostring(g.Size)}
  end
  results[m.Name]=gaps
  local board=m:FindFirstChild("Etiqueta")
  if not board then
   board=Instance.new("BillboardGui");board.Name="Etiqueta";board.Size=UDim2.fromOffset(240,45);board.AlwaysOnTop=true;board.Parent=m
   local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBold;label.TextSize=23;label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=.3;label.Parent=board
  end
  board.Adornee=head;board.StudsOffset=Vector3.new(0,2,0)
  board.TextLabel.Text=m.Name.."% · "..physique
 end
 workspace.CurrentCamera.FieldOfView=30
 workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,103.7,-27),Vector3.new(0,103.2,0))
 task.wait(.5)
 return results
end
function _G.GloveReview.clean()
 stage:Destroy()
 workspace.CurrentCamera.CFrame=savedCamera.CFrame;workspace.CurrentCamera.FieldOfView=savedCamera.FOV
 _G.GloveReview=nil
end
return _G.GloveReview.show("Flaco","Bloqueo",false)
