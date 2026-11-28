-- Authored R15 keyframes. Animator performs interpolation; no per-frame joint writes.
local Settings=require(script.Parent.Config.Boxer)
local Sequences={}
local hierarchy={
 {"HumanoidRootPart",nil}, {"LowerTorso","HumanoidRootPart","Root"},
 {"UpperTorso","LowerTorso","Waist"}, {"Head","UpperTorso","Neck"},
 {"LeftUpperArm","UpperTorso","LeftShoulder"}, {"LeftLowerArm","LeftUpperArm","LeftElbow"},
 {"LeftHand","LeftLowerArm","LeftWrist"}, {"RightUpperArm","UpperTorso","RightShoulder"},
 {"RightLowerArm","RightUpperArm","RightElbow"}, {"RightHand","RightLowerArm","RightWrist"},
 {"LeftUpperLeg","LowerTorso","LeftHip"}, {"LeftLowerLeg","LeftUpperLeg","LeftKnee"},
 {"LeftFoot","LeftLowerLeg","LeftAnkle"}, {"RightUpperLeg","LowerTorso","RightHip"},
 {"RightLowerLeg","RightUpperLeg","RightKnee"}, {"RightFoot","RightLowerLeg","RightAnkle"},
}
local guard={
 Root={0,-12,0}, Waist={-5,8,0}, Neck={0,4,0},
 LeftShoulder={25,-8,-12}, RightShoulder={20,8,12}, LeftElbow={105,0,0},RightElbow={110,0,0},
 LeftHip={-8,0,-4},RightHip={8,0,4},LeftKnee={-12,0,0},RightKnee={-10,0,0},
 LeftAnkle={7,0,0},RightAnkle={5,0,0},
}
local function with(base,over)
 local out=table.clone(base)
 for k,v in pairs(over) do out[k]=v end
 return out
end
-- {normalized time, overrides, vertical root shift, marker, easing}
local clips={
 Guardia={loop=true,frames={
  {0,{},0},{0.25,{LeftKnee={-17},RightKnee={-15},Waist={-6,10}},-0.07},
  {0.5,{},0},{0.75,{LeftKnee={-15},RightKnee={-17},Waist={-4,6}},-0.06},{1,{},0},
 }},
 -- Golpes: anticipación clara, tramo rápido y lineal hasta el impacto, sobrepaso y vuelta a guardia.
 -- El 5.º campo "Linear" hace que el tramo hacia el siguiente cuadro sea seco, sin suavizado.
 Jab={frames={
  {0,{},0},
  {0.2,{Root={0,-16},Waist={-4,-8},Neck={4,4},LeftShoulder={18,-16,-18},LeftElbow={128},RightElbow={118},
    LeftKnee={-16},RightKnee={-14}},-0.08,"Anticipacion","Linear"},
  {0.34,{Root={0,8},Waist={-11,26},Neck={2,-10},LeftShoulder={90,-4,-2},LeftElbow={2},RightShoulder={24,10,16},RightElbow={120},
    LeftHip={-18},RightKnee={-18},RightAnkle={10}},-0.03,"Impacto"},
  {0.46,{Root={0,9},Waist={-11,28},Neck={2,-10},LeftShoulder={94,-4,-2},LeftElbow={0},RightElbow={120},LeftHip={-18}},-0.02},
  {0.74,{Root={0,-4},Waist={-6,10},LeftShoulder={46,-8,-10},LeftElbow={82}},-0.02},
  {1,{},0,"Guardia"},
 }},
 Gancho={frames={
  {0,{},0},
  {0.24,{Root={0,16},Waist={-8,32},Neck={2,-8},RightShoulder={28,32,52},RightElbow={102},LeftShoulder={30,-10,-16},
    RightKnee={-20},RightHip={14}},-0.12,"Anticipacion","Linear"},
  {0.44,{Root={0,-30},Waist={-7,-42},Neck={0,16},RightShoulder={88,-52,72},RightElbow={86},LeftShoulder={28,-6,-18},
    RightHip={20,-18},RightKnee={-20},RightAnkle={14},LeftKnee={-14}},-0.05,"Impacto"},
  {0.56,{Root={0,-34},Waist={-6,-46},Neck={0,18},RightShoulder={90,-64,58},RightElbow={92},RightHip={20,-18}},-0.04},
  {0.8,{Root={0,-14},Waist={-6,-6},RightShoulder={40,-10,22},RightElbow={110}},-0.03},
  {1,{},0,"Guardia"},
 }},
 Uppercut={frames={
  {0,{},0},
  {0.3,{Root={0,16},Waist={-24,24},Neck={10,-6},RightShoulder={-18,12,12},RightElbow={62},LeftShoulder={34,-10,-16},
    LeftKnee={-44},RightKnee={-40},LeftHip={22},RightHip={28},LeftAnkle={18},RightAnkle={16}},-0.3,"Anticipacion","Linear"},
  {0.48,{Root={0,-28},Waist={14,-30},Neck={-8,10},RightShoulder={118,-6,14},RightElbow={78},
    LeftKnee={-3},RightKnee={-2},RightHip={-8},RightAnkle={-16},LeftAnkle={-6}},0.14,"Impacto"},
  {0.6,{Root={0,-32},Waist={12,-34},Neck={-8,10},RightShoulder={138,-10,10},RightElbow={72},RightAnkle={-16}},0.16},
  {0.86,{Root={0,-16},Waist={-3,-6},RightShoulder={62,0,14},RightElbow={104}},-0.04},
  {1,{},0,"Guardia"},
 }},
 Esquive={frames={
  {0,{},0},
  {0.3,{Root={0,10},Waist={-26,16},Neck={12,0},LeftKnee={-48},RightKnee={-46},LeftHip={30},RightHip={32},
    LeftAnkle={18},RightAnkle={16},LeftShoulder={40,-14,-24},RightShoulder={38,14,24},LeftElbow={128},RightElbow={128}},-0.5,"Esquive"},
  {0.65,{Root={0,6},Waist={-20,10},Neck={10,0},LeftKnee={-36},RightKnee={-34},LeftHip={22},RightHip={24},
    LeftAnkle={12},RightAnkle={12}},-0.34},
  {1,{},0,"Guardia"},
 }},
 Bloqueo={loop=true,base=with(guard,{
  Waist={-12,0,0},Neck={14,0,0},
  LeftShoulder={68,-14,-26},RightShoulder={68,14,26},LeftElbow={138},RightElbow={138},
  LeftKnee={-20},RightKnee={-18},LeftHip={-4,0,-4},RightHip={12,0,4},
 }),frames={{0,{},-0.1},{0.5,{Waist={-14},LeftKnee={-23},RightKnee={-21}},-0.13},{1,{},-0.1}}},
 Correr={loop=true,base={
  Root={8,0,0},Waist={-5,0,0},Neck={-3,0,0},LeftElbow={75},RightElbow={75},
  LeftShoulder={-35,0,-5},RightShoulder={40,0,5},
  LeftHip={40},RightHip={-35},LeftKnee={-15},RightKnee={-65},LeftAnkle={5},RightAnkle={20},
 },frames={
  {0,{},0},{0.25,{Root={8,5},Waist={-5,-8},LeftHip={0},RightHip={5},LeftKnee={-65},RightKnee={-20},
   LeftShoulder={0,0,-5},RightShoulder={0,0,5}},0.1},
  {0.5,{Root={8,0},LeftHip={-35},RightHip={40},LeftKnee={-65},RightKnee={-15},
   LeftShoulder={40,0,-5},RightShoulder={-35,0,5},LeftAnkle={20},RightAnkle={5}},0},
  {0.75,{Root={8,-5},Waist={-5,8},LeftHip={5},RightHip={0},LeftKnee={-20},RightKnee={-65},
   LeftShoulder={0,0,-5},RightShoulder={0,0,5}},0.1},{1,{},0},
 }},
 Cansado={loop=true,base={
  Root={0,0,0},Waist={-32,0,0},Neck={15,0,0},
  LeftShoulder={22,0,-8},RightShoulder={22,0,8},LeftElbow={20},RightElbow={20},
  LeftHip={18,0,-5},RightHip={18,0,5},LeftKnee={-28},RightKnee={-28},LeftAnkle={10},RightAnkle={10},
 },frames={{0,{},-0.14},{0.45,{Waist={-35},Neck={18},LeftElbow={24},RightElbow={24}},-0.19},{1,{},-0.14}}},
}
Sequences.Names={"Guardia","Jab","Gancho","Uppercut","Correr","Cansado","Bloqueo","Esquive"}
function Sequences.Priority(name)
 if name=="Esquive" then return Enum.AnimationPriority.Action2 end
 return Settings.OneShot[name] and Enum.AnimationPriority.Action or Enum.AnimationPriority.Movement
end
function Sequences.Build(name)
 local clip=assert(clips[name],"Animación desconocida")
 local sequence=Instance.new("KeyframeSequence")
 sequence.Name,sequence.Loop=name,clip.loop or false
 sequence.Priority=Sequences.Priority(name)
 local duration=Settings.PunchSeconds[name] or Settings.AnimationSeconds[name]
 for _,frame in ipairs(clip.frames) do
  local keyframe=Instance.new("Keyframe")
  keyframe.Name,keyframe.Time=frame[4] or "Pose",frame[1]*duration
  local poses={}
  for _,bone in ipairs(hierarchy) do
   local pose=Instance.new("Pose")
   pose.Name=bone[1]
   local a=frame[2][bone[3]] or (clip.base or guard)[bone[3]] or {}
   pose.CFrame=CFrame.Angles(math.rad(a[1] or 0),math.rad(a[2] or 0),math.rad(a[3] or 0))
   if bone[3]=="Root" then pose.CFrame=CFrame.new(0,frame[3] or 0,0)*pose.CFrame end
   pose.EasingStyle=frame[5]=="Linear" and Enum.PoseEasingStyle.Linear or Enum.PoseEasingStyle.Cubic
   pose.EasingDirection=Enum.PoseEasingDirection.InOut
   pose.Weight=bone[2] and 1 or 0
   pose.Parent=bone[2] and poses[bone[2]] or keyframe
   poses[bone[1]]=pose
  end
  if frame[4] then
   local marker=Instance.new("KeyframeMarker")
   marker.Name=frame[4]
   marker.Parent=keyframe
  end
  sequence:AddKeyframe(keyframe)
 end
 return sequence
end
function Sequences.Export(parent)
 local old=parent:FindFirstChild("BoxerAnimationSequences")
 if old then old:Destroy() end
 local folder=Instance.new("Folder")
 folder.Name="BoxerAnimationSequences"
 for _,name in ipairs(Sequences.Names) do Sequences.Build(name).Parent=folder end
 folder.Parent=parent
 return folder
end
return Sequences
