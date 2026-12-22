local O=Vector3.new(1600,20,0)
return {
 Origin=O, Width=140, Depth=127.5, Height=25, FadeSeconds=.22, CooldownSeconds=1.2, StreamTimeout=3, RecentActionSeconds=1.5,
 -- «Solo pelea» (2026-12-21): Stat es el nombre interno (color e ícono); Title es lo que se lee.
 Islands={
  {Stat="Fuerza",Title="COSTALES",X=-41,Z=-30,Width=56,Depth=48,Pose="Costal",Subtitle="GOLPEA · COMBINA · REMATA"},
  {Stat="Velocidad",Title="PERAS",X=41,Z=-30,Width=56,Depth=48,Pose="Pera",Subtitle="RÁPIDO · PRECISO · CONTROLA"},
  {Stat="Stamina",Title="CALENTAMIENTO",Short="CALENTAR",X=-41,Z=30,Width=56,Depth=48,Pose="Cuerda",Subtitle="CALIENTA · ESTIRA · RESPIRA"},
  {Stat="Defensa",Title="ESQUIVES",X=41,Z=30,Width=56,Depth=48,Pose="Esquive",Subtitle="LEE · ESQUIVA · RESPONDE"},
 },
 Stations={
  Saco_1={-52.5,-48.75},Saco_2={-28.75,-48.75},Saco_3={-41.25,-22.5},
  Pera_1={28.75,-48.75},Pera_2={52.5,-48.75},Pera_3={41.25,-22.5},
  CuerdaSaltar_1={-52.5,22.5},CuerdaSaltar_2={-28.75,22.5},CuerdaSaltar_3={-41.25,48.75},
  SacoDoble_1={28.75,22.5},SacoDoble_2={52.5,22.5},CuerdaEsquive_1={28.75,48.75},CuerdaEsquive_2={52.5,48.75},
 },
 Destinations={Gym=O+Vector3.new(0,4,54),Lobby=Vector3.new(-12.5,24,65.2),Rings=Vector3.new(0,24,26),
  Fuerza=O+Vector3.new(-17,4,-25),Velocidad=O+Vector3.new(17,4,-25),Stamina=O+Vector3.new(-17,4,25),Defensa=O+Vector3.new(17,4,25)},
}
