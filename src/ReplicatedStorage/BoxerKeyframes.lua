-- Authored R15 keyframes. Animator performs interpolation; no per-frame joint writes.
local Settings=require(script.Parent.Config.Boxer)
local Sequences={}
local BoxingMotion=require(script.Parent.BoxingMotion)
local BodyClearance=require(script.Parent.BodyClearance)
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
-- Segunda tanda de estaciones (2026-11-28).
-- Sentadilla: barra delante de los hombros, bajar hasta los muslos horizontales.
local squat = with(standing, { LeftShoulder = {70,0,-55}, RightShoulder = {70,0,55}, LeftElbow = {115}, RightElbow = {115},
 LeftHip = {0,0,-8}, RightHip = {0,0,8}, LeftKnee = {-4}, RightKnee = {-4} })
local squatDown = { LeftHip = {82,0,-10}, RightHip = {82,0,10}, LeftKnee = {-98}, RightKnee = {-98},
 LeftAnkle = {18}, RightAnkle = {18}, Waist = {-24} }
local squatStuck = { LeftHip = {62,0,-10}, RightHip = {62,0,10}, LeftKnee = {-72}, RightKnee = {-72},
 LeftAnkle = {14}, RightAnkle = {14}, Waist = {-28}, Neck = {-8} }
-- Peso muerto: de pie con la barra en los muslos; baja con la espalda recta hasta el piso.
local deadlift = with(standing, { LeftShoulder = {0,0,-10}, RightShoulder = {0,0,10}, LeftElbow = {0}, RightElbow = {0} })
local deadDown = { Waist = {-52}, Neck = {32}, LeftHip = {46,0,-8}, RightHip = {46,0,8}, LeftKnee = {-52}, RightKnee = {-52},
 LeftAnkle = {12}, RightAnkle = {12}, LeftShoulder = {62,0,-10}, RightShoulder = {62,0,10} }
local deadStuck = with(deadDown, { Waist = {-44}, Neck = {38}, LeftShoulder = {54,0,-10}, RightShoulder = {54,0,10} })
-- Dominadas: colgado con los brazos estirados; sube hasta la barbilla en la barra.
local hang = with(standing, { Root = {0,0,0}, LeftShoulder = {175,0,-12}, RightShoulder = {175,0,12}, LeftElbow = {0}, RightElbow = {0},
 LeftHip = {10,0,-3}, RightHip = {10,0,3}, LeftKnee = {-25}, RightKnee = {-25}, LeftAnkle = {10}, RightAnkle = {10} })
local pullUp = { LeftShoulder = {95,0,-35}, RightShoulder = {95,0,35}, LeftElbow = {140}, RightElbow = {140}, Neck = {-8},
 LeftHip = {25,0,-3}, RightHip = {25,0,3}, LeftKnee = {-40}, RightKnee = {-40} }
local pullHalf = { LeftShoulder = {135,0,-25}, RightShoulder = {135,0,25}, LeftElbow = {75}, RightElbow = {75}, Neck = {-6},
 LeftKnee = {-35}, RightKnee = {-35} }
-- Abdominales: acostado en la colchoneta, rodillas dobladas y brazos cruzados en el pecho.
local abs = with(lying, { LeftHip = {50,0,-4}, RightHip = {50,0,4}, LeftKnee = {-100}, RightKnee = {-100},
 LeftAnkle = {20}, RightAnkle = {20}, LeftShoulder = {35,0,35}, RightShoulder = {35,0,-35}, LeftElbow = {120}, RightElbow = {120} })
-- Llanta con mazo: el mazo con las dos manos; arriba de la cabeza y abajo contra la llanta.
local tire = with(standing, { LeftShoulder = {35,0,25}, RightShoulder = {35,0,-25}, LeftElbow = {35}, RightElbow = {35},
 Waist = {-6}, LeftHip = {-4,0,-10}, RightHip = {4,0,10}, LeftKnee = {-14}, RightKnee = {-14} })
local windUp = { LeftShoulder = {165,0,10}, RightShoulder = {165,0,-10}, LeftElbow = {40}, RightElbow = {40}, Waist = {14}, Neck = {-6} }
local strike = { LeftShoulder = {62,0,20}, RightShoulder = {62,0,-20}, LeftElbow = {5}, RightElbow = {5}, Waist = {-30}, Neck = {18},
 LeftKnee = {-24}, RightKnee = {-24}, LeftHip = {24,0,-10}, RightHip = {24,0,10} }
-- Pera de velocidad: guantes arriba frente a la cara; cada golpe es un círculo corto hacia la pera.
local speedBag = with(guard, { Root = {0,0,0}, Waist = {-4,0,0}, Neck = {0,0,0}, LeftShoulder = {55,-6,-18}, RightShoulder = {55,6,18},
 LeftElbow = {125}, RightElbow = {125} })
-- Bicicleta: sentado, inclinado al manubrio.
local bike = { Root = {0,0,0}, Waist = {-28,0,0}, Neck = {22,0,0}, LeftShoulder = {62,0,-10}, RightShoulder = {62,0,10},
 LeftElbow = {25}, RightElbow = {25}, LeftHip = {85,0,-4}, RightHip = {85,0,4}, LeftKnee = {-85}, RightKnee = {-85},
 LeftAnkle = {10}, RightAnkle = {10} }
-- Brazos de la guardia y relajados (para subir/bajar los guantes).
local upperBody={Waist=true,Neck=true,LeftShoulder=true,RightShoulder=true,LeftElbow=true,RightElbow=true}
local guardArms={Waist=guard.Waist,Neck=guard.Neck,LeftShoulder=guard.LeftShoulder,RightShoulder=guard.RightShoulder,
 LeftElbow=guard.LeftElbow,RightElbow=guard.RightElbow}
-- Brazos relajados abajo, a los lados, guantes a la altura de la cadera (el rig descansa en pose A:
-- +z en el hombro izquierdo y -z en el derecho bajan los brazos).
local relaxedArms={Waist={0,0,0},Neck={0,0,0},LeftShoulder={4,0,30},RightShoulder={4,0,-30},LeftElbow={16},RightElbow={16}}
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
 -- Recto de derecha (respaldo hecho a mano; el juego usa la captura de Mixamo, ver Config/Boxer.lua).
 Recto={frames={
  {0,{},0},
  {0.2,{Root={0,-6},Waist={-6,-10},RightShoulder={24,8,12},RightElbow={118},LeftShoulder=CoverL,LeftElbow={118}},-0.06,"Anticipacion","Linear"},
  {0.4,{Root={0,12},Waist={-10,24},Neck={0,-20},RightShoulder={110,0,6},RightElbow={0},LeftShoulder=TurnCoverL,LeftElbow={100},
    RightHip={16},RightKnee={-20},RightAnkle={14}},-0.03,"Impacto"},
  {0.5,{Root={0,12},Waist={-10,25},Neck={0,-21},RightShoulder={111,0,6},RightElbow={0},LeftShoulder=TurnCoverL,LeftElbow={100}},-0.03},
  {0.75,{LeftShoulder=CoverL,LeftElbow={118}},0,"Guardia"},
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
  Root={4,0,0},Waist={-3,0,0},Neck={-2,0,0},LeftElbow={22},RightElbow={22},
  LeftShoulder={-26,0,28},RightShoulder={28,0,-28},
  LeftHip={40},RightHip={-35},LeftKnee={-15},RightKnee={-65},LeftAnkle={5},RightAnkle={20},
 },frames={
  {0,{},0},{0.25,{Root={4,4},Waist={-3,-6},LeftHip={0},RightHip={5},LeftKnee={-65},RightKnee={-20},
   LeftShoulder={0,0,29},RightShoulder={0,0,-29},LeftElbow={18},RightElbow={18}},0.1},
  {0.5,{Root={4,0},LeftHip={-35},RightHip={40},LeftKnee={-65},RightKnee={-15},
   LeftShoulder={28,0,28},RightShoulder={-26,0,-28},LeftAnkle={20},RightAnkle={5}},0},
  {0.75,{Root={4,-4},Waist={-3,6},LeftHip={5},RightHip={0},LeftKnee={-20},RightKnee={-65},
   LeftShoulder={0,0,29},RightShoulder={0,0,-29},LeftElbow={18},RightElbow={18}},0.1},{1,{},0},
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
  LeftShoulder={4,0,30},RightShoulder={4,0,-30},LeftElbow={16},RightElbow={16},
  LeftHip={0,0,-2},RightHip={0,0,2},LeftKnee={-3},RightKnee={-3},LeftAnkle={2},RightAnkle={2},
 },frames={{0,{},0},{0.5,{Waist={-2},Neck={2},LeftShoulder={6,0,28},RightShoulder={6,0,-28},LeftElbow={20},RightElbow={20}},-0.02},{1,{},0}}},
 Cansado={loop=true,base={
  Root={0,0,0},Waist={-32,0,0},Neck={15,0,0},
  LeftShoulder={22,0,-8},RightShoulder={22,0,8},LeftElbow={20},RightElbow={20},
  LeftHip={18,0,-5},RightHip={18,0,5},LeftKnee={-28},RightKnee={-28},LeftAnkle={10},RightAnkle={10},
 },frames={{0,{},-0.14},{0.45,{Waist={-35},Neck={18},LeftElbow={24},RightElbow={24}},-0.19},{1,{},-0.14}}},
 -- Segunda tanda de estaciones: pose en bucle, repetición y esfuerzo fallido de cada una.
 SentadillaPose={loop=true,base=squat,frames={{0,{},0},{0.5,{LeftKnee={-8},RightKnee={-8}},-0.04},{1,{},0}}},
 Sentadilla={base=squat,frames={{0,{},0},{0.45,squatDown,-1.25,"Abajo"},{0.58,squatDown,-1.25},{1,{},0}}},
 SentadillaFallo={base=squat,frames={{0,{},0},{0.3,squatDown,-1.25},{0.45,squatStuck,-0.9},{0.58,squatDown,-1.15},
  {0.72,squatStuck,-0.9},{1,{},0}}},
 PesoMuertoPose={loop=true,base=deadlift,frames={{0,{},0},{0.5,{Waist={-5}},-0.02},{1,{},0}}},
 PesoMuerto={base=deadlift,frames={{0,{},0},{0.42,deadDown,-0.7,"Abajo"},{0.55,deadDown,-0.7},{1,{},0}}},
 PesoMuertoFallo={base=deadlift,frames={{0,{},0},{0.3,deadDown,-0.7},{0.45,deadStuck,-0.62},{0.6,deadDown,-0.7},
  {0.75,deadStuck,-0.62},{1,{},0}}},
 DominadasPose={loop=true,base=hang,frames={{0,{},0},{0.5,{LeftKnee={-30},RightKnee={-30}},0.02},{1,{},0}}},
 Dominada={base=hang,frames={{0,{},0},{0.45,pullUp,1.5,"Arriba"},{0.58,pullUp,1.5},{1,{},0}}},
 DominadaFallo={base=hang,frames={{0,{},0},{0.35,pullHalf,0.7},{0.5,with(pullHalf,{LeftElbow={62},RightElbow={68}}),0.58},
  {0.65,pullHalf,0.7},{1,{},0}}},
 AbdominalesPose={loop=true,base=abs,frames={{0,{},0},{0.5,{Waist={-3}},0},{1,{},0}}},
 Abdominal={base=abs,frames={{0,{},0},{0.45,{Waist={-48},Neck={-15}},0,"Arriba"},{0.58,{Waist={-48},Neck={-15}},0},{1,{},0}}},
 AbdominalFallo={base=abs,frames={{0,{},0},{0.3,{Waist={-26},Neck={-10}},0},{0.45,{Waist={-20},Neck={-8}},0},
  {0.6,{Waist={-27},Neck={-10}},0},{0.8,{Waist={-4}},0},{1,{},0}}},
 LlantaPose={loop=true,base=tire,frames={{0,{},0},{0.5,{Waist={-8}},-0.02},{1,{},0}}},
 Mazazo={base=tire,frames={{0,{},0},{0.38,windUp,0.05,"Arriba"},{0.56,strike,-0.35,"Impacto","Linear"},{0.7,strike,-0.3},{1,{},0}}},
 MazazoFallo={base=tire,frames={{0,{},0},{0.4,windUp,0.05},{0.6,{LeftShoulder={125,0,10},RightShoulder={125,0,-10},LeftElbow={50},RightElbow={50},
  Waist={20},Neck={-12},LeftKnee={-24},RightKnee={-8}},-0.1},{0.8,{Waist={6},LeftKnee={-20}},-0.05},{1,{},0}}},
 PeraPose={loop=true,base=speedBag,frames={{0,{},0},{0.5,{LeftKnee={-16},RightKnee={-16}},-0.05},{1,{},0}}},
 PeraIzq={base=speedBag,frames={{0,{},0},{0.45,{LeftShoulder={102,-4,-10},LeftElbow={55},Waist={-4,-8}},0,"Impacto","Linear"},{1,{},0}}},
 PeraDer={base=speedBag,frames={{0,{},0},{0.45,{RightShoulder={102,4,10},RightElbow={55},Waist={-4,8}},0,"Impacto","Linear"},{1,{},0}}},
 -- Fase 4: KO (cae de espaldas y queda tendido en la lona) y celebración del ganador.
 KO={loop=true,base={Root={88,0,0},Waist={4,0,0},Neck={-12,0,8},LeftShoulder={25,0,-75},RightShoulder={15,0,60},
  LeftElbow={25},RightElbow={40},LeftHip={8,0,-6},RightHip={30,0,6},LeftKnee={-10},RightKnee={-45},LeftAnkle={0},RightAnkle={10}},
  frames={{0,{},-2.2},{0.5,{Waist={6,0,0},Neck={-14,0,8}},-2.2},{1,{},-2.2}}},
 -- Golpes recibidos (respaldo hecho a mano; el juego usa las capturas de Mixamo).
 GolpeLigero={frames={{0,{},0},{0.25,{Waist={14,8,0},Neck={-18,10,0}},-0.05},{1,{},0}}},
 GolpeFuerte={frames={{0,{},0},{0.2,{Root={-8,0,0},Waist={24,14,0},Neck={-30,16,0},LeftShoulder={40,0,-40},RightShoulder={40,0,40}},-0.1},
  {0.55,{Waist={10,6,0},Neck={-10,6,0}},-0.05},{1,{},0}}},
 Celebrar={loop=true,base=with(standing,{LeftShoulder={168,0,-25},RightShoulder={168,0,25},LeftElbow={15},RightElbow={15},Neck={-10,0,0}}),
  frames={{0,{},0},{0.5,{LeftShoulder={160,0,-35},RightShoulder={160,0,35},LeftKnee={-14},RightKnee={-14}},-0.12},{1,{},0}}},
 BiciPose={loop=true,base=bike,frames={{0,{},0},{0.5,{Waist={-30}},0},{1,{},0}}},
 Pedalear={loop=true,base=bike,frames={
  {0,{LeftHip={105,0,-4},LeftKnee={-118},RightHip={60,0,4},RightKnee={-45}},0},
  {0.25,{LeftHip={88,0,-4},LeftKnee={-72},RightHip={82,0,4},RightKnee={-100}},0.02},
  {0.5,{LeftHip={60,0,-4},LeftKnee={-45},RightHip={105,0,4},RightKnee={-118}},0},
  {0.75,{LeftHip={82,0,-4},LeftKnee={-100},RightHip={88,0,4},RightKnee={-72}},0.02},
  {1,{LeftHip={105,0,-4},LeftKnee={-118},RightHip={60,0,4},RightKnee={-45}},0},
 }},
}
-- Respaldo del golpe pesado si se quita la captura: el gancho hecho a mano (de derecha).
clips.Pesado=clips.Pesado or clips.Gancho
-- Respaldo del mareo si se quita la captura: el tambaleo hecho a mano.
clips.Mareo=clips.Mareo or clips.Tambaleo
-- Animaciones capturadas (Mixamo convertido a R15, carpeta CapturedAnimations). Config/Boxer.lua →
-- CapturedClips dice qué animación del juego usa cuál captura; si no hay, se usa el clip hecho a mano.
local capturedFolder=script.Parent:FindFirstChild("CapturedAnimations")
local function captured(name)
 local source=Settings.CapturedClips and Settings.CapturedClips[name]
 local module=source and capturedFolder and capturedFolder:FindFirstChild(source)
 return module and require(module)
end
Sequences.Names={"CaminarBloqueo","CaminarPelea","Guardia","Parado","SubirGuardia","BajarGuardia","Jab","Recto","Pesado","Gancho","Uppercut","ContraIzq","ContraDer","Correr","Cansado","Bloqueo","Tambaleo","Tropiezo","CuerdaPose","Salto","TropiezoCuerda","PeraPose","PeraIzq","PeraDer","KO","Celebrar","Mareo","GolpeLigero","GolpeFuerte","EsquiveIzq","EsquiveDer","EsquiveAtras","EsquiveAbajo"}
-- Caminado y festejos de Mixamo: solo si su captura existe (no tienen versión hecha a mano).
for _,name in ipairs(Settings.OptionalCaptured or {}) do
 if captured(name) then table.insert(Sequences.Names,name) end
end
Sequences.Dodges={EsquiveIzq=true,EsquiveDer=true,EsquiveAtras=true,EsquiveAbajo=true}
function Sequences.Priority(name)
 if Sequences.Dodges[name] then return Enum.AnimationPriority.Action2 end
 return Settings.OneShot[name] and Enum.AnimationPriority.Action or Enum.AnimationPriority.Movement
end
local function buildCaptured(name,data)
 local sequence=Instance.new("KeyframeSequence")
 sequence.Name,sequence.Loop=name,not Settings.OneShot[name] and not (Settings.HoldLast and Settings.HoldLast[name])
 sequence.Priority=Sequences.Priority(name)
 -- Se estira o encoge a la duración del juego (los golpes se aceleran luego con la Velocidad).
 local duration=Settings.PunchSeconds[name] or Settings.AnimationSeconds[name] or data.Length
 local impact=Settings.ImpactFraction[name]
 local marked=false
 for _,frame in ipairs(data.Frames) do
  local keyframe=Instance.new("Keyframe")
  local fraction=frame[1]/data.Length
  keyframe.Time=fraction*duration
  keyframe.Name="Pose"
  local poses={}
  for _,bone in ipairs(hierarchy) do
   local pose=Instance.new("Pose")
   pose.Name=bone[1]
   local q=bone[3] and frame[2][bone[3]]
   if q then
    pose.CFrame=CFrame.new(0,0,0,q[2],q[3],q[4],q[1])
    if bone[3]=="Root" and frame[2].Offset then
     local o=frame[2].Offset
     pose.CFrame=CFrame.new(o[1],o[2],o[3])*pose.CFrame
    end
   end
   pose.EasingStyle=Enum.PoseEasingStyle.Linear
   pose.Weight=bone[2] and 1 or 0
   pose.Parent=bone[2] and poses[bone[2]] or keyframe
   poses[bone[1]]=pose
  end
  if impact and not marked and fraction>=impact then
   marked=true
   local marker=Instance.new("KeyframeMarker")
   marker.Name="Impacto"
   marker.Parent=keyframe
  end
  sequence:AddKeyframe(keyframe)
 end
 return sequence
end
local buildRaw
-- Con personaje, cada animación se corrige para que los guantes no atraviesen la cara (BoxingMotion.ClearFace)
-- ni brazos, antebrazos y guantes se metan en el torso, la cabeza o las piernas (BodyClearance.Fix).
-- Pose de Parado ya corregida (primer cuadro) por personaje y forma: las animaciones de pelea se revisan también
-- mezcladas con ella (BodyClearance).
local partners=setmetatable({},{__mode="k"})
function Sequences.IdlePose(character)
 local key=BoxingMotion.Key(character)
 local saved=partners[character]
 if saved and saved.key==key then return saved.pose end
 local sequence=BodyClearance.Fix(BoxingMotion.ClearFace(buildRaw("Parado",character),character),character)
 local keys=sequence:GetKeyframes()
 table.sort(keys,function(a,b) return a.Time<b.Time end)
 local pose={}
 for _,p in ipairs(keys[1]:GetDescendants()) do if p:IsA("Pose") and p.Weight>0 then pose[p.Name]=p.CFrame end end
 sequence:Destroy()
 partners[character]={key=key,pose=pose}
 return pose
end
-- Piso (2026-12-10): en los festejos de Mixamo (saltos, mortales, de rodillas, de cabeza) las proporciones del
-- personaje difieren del esqueleto de Mixamo y un pie o una rodilla puede quedar bajo el piso. Por cuadro se busca
-- el punto más bajo del cuerpo (cada pieza como elipsoide de su tamaño, por físico) y, si queda bajo el piso, se
-- sube todo el cuerpo lo justo (Config/Boxer → FloorClips, FloorMargin). Nunca baja el cuerpo.
local FLOOR_PARTS={"LeftFoot","RightFoot","LeftLowerLeg","RightLowerLeg","LeftHand","RightHand","Head","UpperTorso","LowerTorso"}
local function liftAboveFloor(sequence,character)
 local humanoid=character:FindFirstChildOfClass("Humanoid")
 local root=character:FindFirstChild("HumanoidRootPart")
 if not humanoid or not root then return sequence end
 local floor=-(humanoid.HipHeight+root.Size.Y/2)+(Settings.FloorMargin or 0.02)
 for _,keyframe in ipairs(sequence:GetKeyframes()) do
  local cf=BodyClearance.Solve(character,function(part)
   local pose=keyframe:FindFirstChild(part,true)
   return pose and pose:IsA("Pose") and pose.Weight>0 and pose.CFrame or CFrame.identity
  end)
  local low=math.huge
  for _,part in ipairs(FLOOR_PARTS) do
   local c,piece=cf[part],character:FindFirstChild(part)
   if c and piece then
    local s=piece.Size/2
    local r,u,b=c.RightVector,c.UpVector,c.LookVector
    low=math.min(low,c.Position.Y-math.sqrt((r.Y*s.X)^2+(u.Y*s.Y)^2+(b.Y*s.Z)^2))
   end
  end
  local pose=keyframe:FindFirstChild("LowerTorso",true)
  if low<floor and pose then pose.CFrame=CFrame.new(0,floor-low,0)*pose.CFrame end
 end
 return sequence
end
-- Jogging: retargetear un FBX conserva giros pero cambia la trayectoria de las botas.
-- Durante apoyo, trasladar solo la pose raíz fija la bota respecto al suelo a CycleSpeed.
-- En vuelo se interpola la corrección; no mueve HumanoidRootPart ni cambia la velocidad del servidor.
local function plantJogging(sequence,character)
 local cfg=Settings.Jogging
 if not cfg or sequence.Name~=cfg.Clip then return sequence end
 local keys=sequence:GetKeyframes()
 table.sort(keys,function(a,b) return a.Time<b.Time end)
 local rows={} local low=math.huge
 for _,k in keys do
  local cf=BodyClearance.Solve(character,function(part) local p=k:FindFirstChild(part,true) return p and p.CFrame or CFrame.identity end)
  local row={t=k.Time,key=k,feet={}}
  for _,side in {"Left","Right"} do
   local c=cf[side.."Foot"] local size=character[side.."Foot"].Size/2
   local y=c.Position.Y-math.sqrt((c.RightVector.Y*size.X)^2+(c.UpVector.Y*size.Y)^2+(c.LookVector.Y*size.Z)^2)
   row.feet[side]={p=c.Position,y=y} low=math.min(low,y)
  end
  table.insert(rows,row)
 end
 local duration=keys[#keys].Time
 local floor=-(character.Humanoid.HipHeight+character.HumanoidRootPart.Size.Y/2)+cfg.FloorMargin
 for i,row in rows do
  local side=row.feet.Left.y<row.feet.Right.y and "Left" or "Right"
  local previous=rows[math.max(1,i-1)] local nextRow=rows[math.min(#rows,i+1)]
  if row.feet[side].y<=low+cfg.ContactHeight and nextRow.feet[side].p.Z>previous.feet[side].p.Z then row.side=side end
 end
 local anchor
 for i,row in rows do
  if row.side then
   if not anchor or anchor.side~=row.side then anchor={side=row.side,p=row.feet[row.side].p,t=row.t} end
   row.anchor=anchor
  else anchor=nil end
 end
 -- El apoyo que cruza el cierre del bucle usa el mismo ancla en ambos extremos.
 if rows[1].side and rows[1].side==rows[#rows].side then
  local lastAnchor=rows[#rows].anchor
  for _,row in rows do if row.anchor==lastAnchor then row.anchor={side=rows[1].side,p=rows[1].feet[rows[1].side].p,t=duration} end end
 end
 for _,row in rows do if row.side then
  local foot=row.feet[row.side] local a=row.anchor
  row.delta=Vector3.new(a.p.X-foot.p.X,floor-foot.y,a.p.Z+cfg.CycleSpeed*(row.t-a.t)-foot.p.Z)
 end end
 for i,row in rows do
  if not row.delta then
   local before,after
   for j=i-1,1,-1 do if rows[j].delta then before=rows[j] break end end
   for j=i+1,#rows do if rows[j].delta then after=rows[j] break end end
   if before and after then row.fill=before.delta:Lerp(after.delta,(row.t-before.t)/(after.t-before.t))
   else row.fill=(before or after) and (before or after).delta or Vector3.zero end
  end
 end
 for _,row in rows do
  local rootPose=row.key:FindFirstChild("LowerTorso",true)
  rootPose.CFrame=CFrame.new(row.delta or row.fill)*rootPose.CFrame
  row.key:SetAttribute("JoggingSupport",row.side or "")
 end
 return sequence
end
function Sequences.Build(name,character,checkpoint)
 local sequence=buildRaw(name,character)
 if not character then return sequence end
 sequence=plantJogging(sequence,character)
 local partner=BodyClearance.BlendsWithIdle(name) and Sequences.IdlePose(character) or nil
 sequence=BodyClearance.Fix(BoxingMotion.ClearFace(sequence,character),character,partner,checkpoint)
 if Settings.FloorClips and Settings.FloorClips[name] then sequence=liftAboveFloor(sequence,character) end
 return sequence
end
function buildRaw(name,character)
 if BoxingMotion.Names[name] then return BoxingMotion.Build(name,character,hierarchy,Sequences.Priority(name)) end
 local data=captured(name)
 if data then return buildCaptured(name,data) end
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
