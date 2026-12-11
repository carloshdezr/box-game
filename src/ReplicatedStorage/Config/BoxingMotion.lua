-- Solo guardia, bloqueo y pasos de pelea. No modifica las capturas de golpes/esquives.
return {
 GuardSeconds=1.25, WalkSeconds=0.8, WalkCycleSpeed=10,
 -- Cubrirse (F): guantes juntos tapando la cara.
 Samples=16, GloveHalfSeparation=0.27, GloveHeight=-0.12, GloveForward=0.5,
 -- Guardia sin cubrirse (2026-12-10, pedido de Carlos): guantes lado a lado frente a la cara (mentón y
 -- pómulos), un poco más abajo y separados que al cubrirse. Antes estaban al pecho (-0.95).
 ReadyGloveHeight=-0.42, ReadyGloveHalfSeparation=0.33, ReadyGloveForward=0.48,
 -- Codos pegados al cuerpo: el codo apunta abajo y un poco hacia el centro (0 = solo abajo).
 ElbowIn=0.3, ElbowForward=0.2,
 -- Guardia y cubrirse sin cruces (2026-12-10): el codo se abre hasta GuardMaxSwing grados y, si no alcanza, los
 -- guantes se separan hasta GuardMaxWiden studs por lado y suben GuardLift por cada stud (pecho ancho como Bestia).
 GuardSwingStep=10, GuardMaxSwing=90, GuardWidenStep=0.03, GuardMaxWiden=0.36, GuardLift=0.5,
 GloveBob=0.025, WeightShift=0.035, Bounce=0.025, Crouch=0.12,
 -- Guantes fuera de la cara en todas las animaciones (BoxingMotion.ClearFace): espacio mínimo y elipsoide de la cara
 -- (fracciones del tamaño de la cabeza). Si un cuadro se mete, el brazo gira desde el hombro de 2 en 2 grados.
 FaceClearance=0.05, FaceDrop=0.065, FaceHalfWidth=0.47, FaceHalfHeight=0.40, FaceStepDegrees=2, FaceMaxSteps=40,
 -- Brazos fuera del cuerpo (BodyClearance.Fix, 2026-12-10): espacio mínimo (studs) entre brazo, antebrazo, guante y
 -- torso, cabeza y piernas, medido contra el molde de la malla real (Config/BodyShape, que difiere de la malla hasta
 -- ~0.03 por el tamaño de la rejilla: por eso 0.04); por pieza si hace falta, y GloveClearance de más para el guante.
 -- ArmRadius: radio de las esferas del brazo (fracción del grosor de la pieza).
 BodyClearance=0.04, BodyClearanceByPart={LeftUpperLeg=0.16,RightUpperLeg=0.16}, ArmRadius=0.42, BodyStepDegrees=2, BodyMaxSteps=70, BodyRounds=6,
 -- Abrir el codo (girar el brazo sobre la línea hombro→muñeca) cuesta menos que mover el guante: se prefiere.
 BodySwivelCost=0.5,
 -- Búsqueda del ángulo: de 3 en 3 pasos (6°) y luego fino hacia atrás (rapidez al armar las animaciones).
 BodyCoarseSteps=3,
 -- El guante es un poco más que una esfera (pulgar, puño): se mide con este extra (studs).
 GloveMargin=0.02, GloveClearance=0,
 -- Pasadas de cuadros intermedios (cada una parte en dos los tramos que aún se cruzan).
 BodyPasses=8,
 -- Mezclas con Parado (al cambiar de animación el juego mezcla las dos poses): se revisan a estos pesos y solo en
 -- estas animaciones (las del gym no se mezclan con Parado).
 BodyBlendWeights={0.35,0.65},
 BodyBlendClips={"SubirGuardia","BajarGuardia","Guardia","Bloqueo","CaminarPelea","CaminarBloqueo","Correr","Jab",
  "Recto","Gancho","Uppercut","Pesado","ContraIzq","ContraDer","EsquiveIzq","EsquiveDer","EsquiveAtras",
  "EsquiveAbajo","GolpeLigero","GolpeFuerte","Mareo","KO","Cansado","Celebrar","Tambaleo","Tropiezo",
  "Caminar","PasoBox","PasoBoxAdelante","FestejoVictoria","FestejoPuno","FestejoMusculo","FestejoOvacion","FestejoProvocacion","FestejoBaile",
  "FestejoMortal","FestejoSuperheroe","FestejoBreakdance","FestejoGiroCabeza","FestejoPatada","FestejoShuffle"},
 HipBend=13, KneeBend=24, StepAngle=12, StepKnee=10, WaistLean=4,
}
