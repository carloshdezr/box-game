local Physique = {
 Stats={"Fuerza","Velocidad","Stamina","Defensa"},
 -- «Solo pelea» (2026-12-21): el físico ya no sale de los stats. Fijo lo deja igual para todos (jugadores y Beto).
 -- 2026-12-22 (Carlos): «Bestia» y luego «Marcado» se veían muy anchos; ahora «Flaco», el de un jugador nuevo
 -- (sin ningún ensanche extra).
 -- Para otro físico, pon su nombre aquí (Flaco, Atlético, Marcado, Musculoso o Bestia); nil vuelve a calcularlo
 -- con los stats.
 Fijo="Flaco",
 StrengthMaximum=500, StrengthWidthBonus=0.05, -- 2026-12-13: antes 0.08 (Bestia se veía como caja)
 Levels={
  {Name="Flaco",Minimum=1,Width=0.82,Depth=0.85,Height=0.85},
  {Name="Atlético",Minimum=25,Width=0.94,Depth=0.94,Height=0.86},
  {Name="Marcado",Minimum=75,Width=1,Depth=1,Height=0.87},
  {Name="Musculoso",Minimum=150,Width=1.07,Depth=1.06,Height=0.9},
  {Name="Bestia",Minimum=300,Width=1.15,Depth=1.1,Height=0.94}, -- 2026-12-13: antes 1.2/1.15/0.92: crece también en alto, no solo a lo ancho
 },
}
function Physique.Resolve(data)
 if Physique.Fijo then
  for _,candidate in ipairs(Physique.Levels) do
   if candidate.Name==Physique.Fijo then
    return candidate,0
   end
  end
 end
 local total=0
 for _,name in ipairs(Physique.Stats) do total=total+(data[name] or 1) end
 local level=Physique.Levels[1]
 for _,candidate in ipairs(Physique.Levels) do
  if total/#Physique.Stats>=candidate.Minimum then level=candidate end
 end
 return level,math.clamp(((data.Fuerza or 1)-1)/(Physique.StrengthMaximum-1),0,1)*Physique.StrengthWidthBonus
end
return Physique
