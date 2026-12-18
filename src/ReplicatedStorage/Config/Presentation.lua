-- Presentación: solo sonido/imagen; nunca modifica resultados ni datos.
return {
 Audio = {
  Range = 110, MaxVoices = 18, Lifetime = 8,
  -- Impacto propio de los guantes Míticos (Pro Sound Effects, biblioteca gratis de Roblox): { id, volumen, tono, inicio, fin en segundos }.
  DragonHit = {9126100173,.55,1.25,.24,1.6}, -- rugido de león con trueno
  OrbitHit = {9125646721,1.9,1,1.68,2.6}, -- barrido metálico brillante
  CrystalHit = {9125610574,.6,.9,.48,1.5}, -- hielo que se rompe
  Bass = {78514784290894, .65, .85}, Snap = {90934857711965, .35, 1.3},
  ImpactLayers = {Ligero={Bass=.25,Snap=.7},Pesado={Bass=1.15,Snap=.4},Contra={Bass=.85,Snap=1.3}},
  Intro = {123796710194563, .8, .65}, UI = {123796710194563, .12, 1.8},
  -- Porras (2026-12-18): «Crowd Cheering» de HalfBaKon (Creator Store, ya registrado en RECURSOS_USADOS).
  Aplausos = {126615573673174, .55, 1.08}, Ovacion = {126615573673174, .85, .95},
 },
 VS = { Seconds = 2.6, SlideSeconds = .35 },
}
