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
local CoverL,CoverR={28,-10,-14},{24,10,14} -- hombros de la guardia que cubre la cara
-- Cuando el torso gira, el guante que cubre se adelanta para seguir frente a la cara.
local JabCoverR,TurnCoverL={40,35,0},{44,-35,0}
local function with(base,over)
 local out=table.clone(base)
 for k,v in pairs(over) do out[k]=v end
 return out
end
-- Esquive: baja/inclina rápido, sostiene y vuelve a guardia. Guantes cerrados frente a la cara.
local function dodge(peak,shift)
 local hold={}
 for k,v in pairs(peak) do
  local scaled={}
  for i,n in ipairs(v) do scaled[i]=n*0.85 end
  hold[k]=scaled
 end
 for _,t in ipairs({peak,hold}) do
  t.LeftShoulder,t.RightShoulder,t.LeftElbow,t.RightElbow={52,-10,-10},{48,10,10},{130},{130}
 end
 return {frames={{0,{},0},{0.3,peak,shift,"Esquive"},{0.7,hold,shift*0.85},{1,{},0,"Guardia"}}}
end
-- Bases de los aparatos (Fase 3C). Acostado: el cuerpo recto; el "frente" del cuerpo mira al techo.
local lying = { Root = {0,0,0}, Waist = {0,0,0}, Neck = {0,0,0}, LeftHip = {0,0,-3}, RightHip = {0,0,3},
 LeftKnee = {0}, RightKnee = {0}, LeftAnkle = {0}, RightAnkle = {0},
 LeftShoulder = {0,0,-80}, RightShoulder = {0,0,80}, LeftElbow = {90}, RightElbow = {90} }
local standing = with(guard, { Root = {0,0,0}, Waist = {-3,0,0}, Neck = {0,0,0},
 LeftShoulder = {5,0,-12}, RightShoulder = {5,0,12}, LeftElbow = {15}, RightElbow = {15} })
local rope = with(standing, { LeftKnee = {-6}, RightKnee = {-6}, LeftHip = {3,0,-3}, RightHip = {3,0,3},
 LeftShoulder = {10,0,-28}, RightShoulder = {10,0,28}, LeftElbow = {50}, RightElbow = {50} })
local benchUp = { LeftShoulder = {90,0,-10}, RightShoulder = {90,0,10}, LeftElbow = {0}, RightElbow = {0} }
local curlUp = { LeftShoulder = {12,0,-12}, RightShoulder = {12,0,12}, LeftElbow = {140}, RightElbow = {140} }
-- Brazos de la guardia y relajados (para subir/bajar los guantes).
local upperBody={Waist=true,Neck=true,LeftShoulder=true,RightShoulder=true,LeftElbow=true,RightElbow=true}
local guardArms={Waist=guard.Waist,Neck=guard.Neck,LeftShoulder=guard.LeftShoulder,RightShoulder=guard.RightShoulder,
 LeftElbow=guard.LeftElbow,RightElbow=guard.RightElbow}
local relaxedArms={Waist={0,0,0},Neck={0,0,0},LeftShoulder={2,0,-7},RightShoulder={2,0,7},LeftElbow={14},RightElbow={14}}
-- {normalized time, overrides, vertical root shift, marker, easing}
local clips={
 Guardia={loop=true,frames={
  {0,{},0},{0.25,{LeftKnee={-17},RightKnee={-15},Waist={-6,10}},-0.07},
  {0.5,{},0},{0.75,{LeftKnee={-15},RightKnee={-17},Waist={-4,6}},-0.06},{1,{},0},
 }},
 -- Golpes: anticipación corta, tramo seco ("Linear") hasta una pose de impacto clara
 -- (brazo extendido, hombro adelante, cadera girada), sostén breve y regreso rápido a guardia.
 -- Signos: Waist/Root Y positivo gira el torso a la izquierda (adelanta el hombro derecho);
 -- negativo lo gira a la derecha (adelanta el hombro izquierdo). El brazo que no golpea
 -- conserva siempre la guardia cubriendo la cara (CoverL / CoverR).
 Jab={frames={
  {0,{},0},
  {0.16,{Root={0,4},Waist={-6,8},LeftShoulder={20,-8,-12},LeftElbow={118},
    RightShoulder=CoverR,RightElbow={120},LeftKnee={-16},RightKnee={-14}},-0.06,"Anticipacion","Linear"},
  {0.32,{Root={0,-10},Waist={-10,-20},Neck={0,18},LeftShoulder={112,0,-4},LeftElbow={0},
    RightShoulder=JabCoverR,RightElbow={100},LeftHip={-16},RightKnee={-18},RightAnkle={12}},-0.03,"Impacto"},
  {0.42,{Root={0,-11},Waist={-10,-22},Neck={0,20},LeftShoulder={113,0,-4},LeftElbow={0},
    RightShoulder=JabCoverR,RightElbow={100},LeftHip={-16},RightKnee={-18},RightAnkle={12}},-0.03},
  {0.7,{RightShoulder=CoverR,RightElbow={120}},0,"Guardia"},
  {1,{},0},
 }},
 Gancho={frames={
  {0,{},0},
  {0.18,{Root={0,-6},Waist={-6,-16},Neck={0,10},RightShoulder={22,14,34},RightElbow={108},
    LeftShoulder=CoverL,LeftElbow={118},RightKnee={-18}},-0.08,"Anticipacion","Linear"},
  {0.4,{Root={0,10},Waist={-8,26},Neck={0,-24},RightShoulder={0,55,90},RightElbow={90},
    LeftShoulder=TurnCoverL,LeftElbow={100},RightHip={16},RightKnee={-20},RightAnkle={14},LeftKnee={-14}},-0.05,"Impacto"},
  {0.5,{Root={0,11},Waist={-8,29},Neck={0,-26},RightShoulder={0,60,90},RightElbow={92},
    LeftShoulder=TurnCoverL,LeftElbow={100},RightHip={16},RightKnee={-20},RightAnkle={14}},-0.05},
  {0.76,{LeftShoulder=CoverL,LeftElbow={118}},0,"Guardia"},
  {1,{},0},
 }},
 Uppercut={frames={
  {0,{},0},
  -- Carga: baja el peso y el guante derecho a la altura del pecho, por delante (nunca detrás).
  {0.24,{Root={0,-8},Waist={-16,-12},Neck={6,8},RightShoulder={8,4,4},RightElbow={102},
    LeftShoulder=CoverL,LeftElbow={118},LeftKnee={-40},RightKnee={-38},LeftHip={20},RightHip={24},
    LeftAnkle={16},RightAnkle={14}},-0.24,"Anticipacion","Linear"},
  {0.45,{Root={0,10},Waist={4,18},Neck={-6,-14},RightShoulder={66,0,8},RightElbow={86},
    LeftShoulder=TurnCoverL,LeftElbow={100},LeftKnee={-6},RightKnee={-4},RightAnkle={-14}},0.08,"Impacto"},
  {0.55,{Root={0,11},Waist={5,20},Neck={-6,-14},RightShoulder={70,0,8},RightElbow={84},
    LeftShoulder=TurnCoverL,LeftElbow={100},RightAnkle={-14}},0.09},
  {0.8,{LeftShoulder=CoverL,LeftElbow={118}},0,"Guardia"},
  {1,{},0},
 }},
 -- Esquives (Espacio): la inclinación sigue la dirección del paso. Guantes siempre en guardia.
 -- Root/Waist Z positivo inclina a la izquierda; negativo, a la derecha.
 EsquiveIzq=dodge({Root={0,0,8},Waist={-24,0,14},Neck={14,0,6},LeftKnee={-46},RightKnee={-40},LeftHip={30},RightHip={26},
  LeftAnkle={16},RightAnkle={14}},-0.5),
 EsquiveDer=dodge({Root={0,0,-8},Waist={-24,0,-14},Neck={14,0,-6},LeftKnee={-40},RightKnee={-46},LeftHip={26},RightHip={30},
  LeftAnkle={14},RightAnkle={16}},-0.5),
 -- Pull back: se echa atrás, cabeza atrás, sin agacharse mucho.
 EsquiveAtras=dodge({Root={-10,0,0},Waist={22,0,0},Neck={-18,0,0},LeftKnee={-18},RightKnee={-30},LeftHip={-4},RightHip={22},
  LeftAnkle={6},RightAnkle={10}},-0.15),
 -- Duck: agachada profunda hacia adelante, bajando la cabeza.
 EsquiveAbajo=dodge({Root={8,0,0},Waist={-38,0,0},Neck={22,0,0},LeftKnee={-62},RightKnee={-60},LeftHip={42},RightHip={40},
  LeftAnkle={22},RightAnkle={20}},-0.8),
 -- Guardia rota: tambaleo con los brazos abiertos, balanceándose de lado a lado.
 Tambaleo={loop=true,base=with(guard,{
  Root={-6,0,0},Waist={14,0,0},Neck={-16,0,0},
  LeftShoulder={18,0,-70},RightShoulder={18,0,70},LeftElbow={25},RightElbow={25},
  LeftKnee={-22},RightKnee={-16},LeftHip={10,0,-8},RightHip={4,0,8},
 }),frames={
  {0,{Waist={14,0,10},Neck={-16,0,-8},LeftShoulder={14,0,-80},RightShoulder={24,0,58}},-0.12},
  {0.5,{Waist={14,0,-10},Neck={-16,0,8},LeftShoulder={24,0,-58},RightShoulder={14,0,80}},-0.18},
  {1,{Waist={14,0,10},Neck={-16,0,-8},LeftShoulder={14,0,-80},RightShoulder={24,0,58}},-0.12},
 }},
 -- Tropiezo al caerse de la caminadora: brazos al aire, cae hacia atrás y queda sentado.
 Tropiezo={frames={
  {0,{},0},
  {0.18,{Root={20,0,0},Waist={18,0,0},Neck={-20,0,0},LeftShoulder={160,0,-40},RightShoulder={150,0,40},
    LeftElbow={20},RightElbow={30},LeftHip={-45},RightHip={10},LeftKnee={-30},RightKnee={-10}},0.1},
  {0.45,{Root={45,0,8},Waist={20,0,-6},Neck={-25,0,0},LeftShoulder={120,0,-70},RightShoulder={170,0,60},
    LeftElbow={10},RightElbow={15},LeftHip={60},RightHip={45},LeftKnee={-20},RightKnee={-35}},-0.6},
  {0.75,{Root={20,0,0},Waist={10,0,0},Neck={-10,0,0},LeftShoulder={-30,0,-20},RightShoulder={-30,0,20},
    LeftElbow={10},RightElbow={10},LeftHip={85},RightHip={85},LeftKnee={-10},RightKnee={-15}},-1.6},
  {1,{Root={20,0,0},Waist={6,0,0},Neck={-6,0,0},LeftShoulder={-30,0,-20},RightShoulder={-30,0,20},
    LeftElbow={10},RightElbow={10},LeftHip={85},RightHip={85},LeftKnee={-10},RightKnee={-15}},-1.6},
 }},
 -- Press de banca (acostado): barra al pecho -> brazos estirados -> pecho.
 BancaPose={loop=true,base=lying,frames={{0,{},0},{0.5,{LeftElbow={95},RightElbow={95}},0},{1,{},0}}},
 Banca={base=lying,frames={{0,{},0},{0.45,benchUp,0,"Arriba","Linear"},{0.58,benchUp,0},{1,{},0}}},
 BancaFallo={base=lying,frames={
  {0,{},0},
  {0.28,{LeftShoulder={45,0,-45},RightShoulder={45,0,45},LeftElbow={45},RightElbow={45}},0},
  {0.4,{LeftShoulder={41,0,-49},RightShoulder={43,0,47},LeftElbow={52},RightElbow={48},Neck={-8}},0},
  {0.52,{LeftShoulder={46,0,-44},RightShoulder={42,0,48},LeftElbow={44},RightElbow={50},Neck={-10}},0},
  {0.64,{LeftShoulder={40,0,-50},RightShoulder={45,0,45},LeftElbow={54},RightElbow={46},Neck={-8}},0},
  {0.82,{LeftShoulder={0,0,-86},RightShoulder={0,0,86},LeftElbow={100},RightElbow={100},Neck={6}},0},
  {1,{},0},
 }},
 -- Mancuernas (de pie): curl con las dos manos.
 MancuernasPose={loop=true,base=standing,frames={{0,{},0},{0.5,{LeftElbow={18},RightElbow={18}},-0.02},{1,{},0}}},
 Mancuernas={base=standing,frames={{0,{},0},{0.45,curlUp,0,"Arriba","Linear"},{0.58,curlUp,0},{1,{},0}}},
 MancuernasFallo={base=standing,frames={
  {0,{},0},
  {0.3,{LeftElbow={75},RightElbow={75},Waist={8,0,0},Neck={-6}},0},
  {0.42,{LeftElbow={68},RightElbow={72},Waist={10,0,0},Neck={-8}},0},
  {0.54,{LeftElbow={78},RightElbow={70},Waist={9,0,0},Neck={-8}},0},
  {0.75,{LeftElbow={10},RightElbow={10},Waist={-10,0,0},Neck={8}},-0.05},
  {1,{},0},
 }},
 -- Cuerda para saltar: de pie con las manijas, salto corto y tropiezo.
 CuerdaPose={loop=true,base=rope,frames={{0,{},0},{0.5,{LeftKnee={-9},RightKnee={-9}},-0.03},{1,{},0}}},
 Salto={base=rope,frames={
  {0,{LeftKnee={-16},RightKnee={-16},LeftHip={10},RightHip={10}},-0.08},
  {0.4,{LeftKnee={-4},RightKnee={-4},LeftAnkle={-22},RightAnkle={-22}},0.9,"Arriba"},
  {0.75,{LeftKnee={-8},RightKnee={-8},LeftAnkle={-10},RightAnkle={-10}},0.4},
  {1,{},0},
 }},
 TropiezoCuerda={base=rope,frames={
  {0,{},0},
  {0.2,{Waist={-22,0,0},LeftHip={35},LeftKnee={-50},LeftShoulder={50,0,-40},RightShoulder={50,0,40},LeftElbow={20},RightElbow={20}},-0.1},
  {0.5,{Waist={-30,0,6},Neck={15},LeftHip={-10},RightKnee={-35},LeftShoulder={70,0,-55},RightShoulder={35,0,55},LeftElbow={15},RightElbow={30}},-0.4},
  {0.8,{Waist={-12,0,0},Neck={6}},-0.1},
  {1,{},0},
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
 -- Subir/bajar los guantes al entrar/salir de la zona de box. Solo torso y brazos: las piernas
 -- siguen caminando o paradas debajo.
 SubirGuardia={only=upperBody,frames={
  {0,relaxedArms,0},
  {0.5,{Waist={-3,4,0},Neck={0,2,0},LeftShoulder={34,-4,-16},RightShoulder={30,4,16},LeftElbow={95},RightElbow={100}},0},
  {0.78,{Waist={-6,9,0},Neck={0,4,0},LeftShoulder={27,-8,-12},RightShoulder={22,8,12},LeftElbow={112},RightElbow={117}},0},
  {1,guardArms,0},
 }},
 BajarGuardia={only=upperBody,frames={
  {0,guardArms,0},
  {0.45,{Waist={-2,3,0},Neck={0,1,0},LeftShoulder={14,-2,-10},RightShoulder={12,2,10},LeftElbow={60},RightElbow={62}},0},
  {1,relaxedArms,0},
 }},
 -- Parado (fuera de la zona de box): de pie, relajado, brazos abajo.
 Parado={loop=true,base={
  Root={0,0,0},Waist={0,0,0},Neck={0,0,0},
  LeftShoulder={2,0,-7},RightShoulder={2,0,7},LeftElbow={14},RightElbow={14},
  LeftHip={0,0,-2},RightHip={0,0,2},LeftKnee={-3},RightKnee={-3},LeftAnkle={2},RightAnkle={2},
 },frames={{0,{},0},{0.5,{Waist={-2},Neck={2},LeftElbow={17},RightElbow={17}},-0.02},{1,{},0}}},
 Cansado={loop=true,base={
  Root={0,0,0},Waist={-32,0,0},Neck={15,0,0},
  LeftShoulder={22,0,-8},RightShoulder={22,0,8},LeftElbow={20},RightElbow={20},
  LeftHip={18,0,-5},RightHip={18,0,5},LeftKnee={-28},RightKnee={-28},LeftAnkle={10},RightAnkle={10},
 },frames={{0,{},-0.14},{0.45,{Waist={-35},Neck={18},LeftElbow={24},RightElbow={24}},-0.19},{1,{},-0.14}}},
}
Sequences.Names={"Guardia","Parado","SubirGuardia","BajarGuardia","Jab","Gancho","Uppercut","Correr","Cansado","Bloqueo","Tambaleo","Tropiezo","BancaPose","Banca","BancaFallo","MancuernasPose","Mancuernas","MancuernasFallo","CuerdaPose","Salto","TropiezoCuerda","EsquiveIzq","EsquiveDer","EsquiveAtras","EsquiveAbajo"}
Sequences.Dodges={EsquiveIzq=true,EsquiveDer=true,EsquiveAtras=true,EsquiveAbajo=true}
function Sequences.Priority(name)
 if Sequences.Dodges[name] then return Enum.AnimationPriority.Action2 end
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
   -- only = solo esas articulaciones (las demás quedan con peso 0 y siguen la pose de abajo).
   pose.Weight=(bone[2] and (not clip.only or clip.only[bone[3]])) and 1 or 0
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
