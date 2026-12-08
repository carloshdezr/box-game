-- Solo guardia, bloqueo y pasos de pelea. No modifica las capturas de golpes/esquives.
return {
 GuardSeconds=1.25, WalkSeconds=0.8, WalkCycleSpeed=10,
 Samples=16, GloveHalfSeparation=0.36, GloveHeight=-0.30, GloveForward=0.55,
 -- Postura preparada sin bloquear: guantes al pecho, cara descubierta.
 ReadyGloveHeight=-0.95, ReadyGloveHalfSeparation=0.48, ReadyGloveForward=0.55,
 GloveBob=0.025, WeightShift=0.035, Bounce=0.025, Crouch=0.12,
 -- Guantes fuera de la cara en todas las animaciones (BoxingMotion.ClearFace): espacio mínimo y elipsoide de la cara
 -- (fracciones del tamaño de la cabeza). Si un cuadro se mete, el brazo gira desde el hombro de 2 en 2 grados.
 FaceClearance=0.05, FaceDrop=0.065, FaceHalfWidth=0.47, FaceHalfHeight=0.40, FaceStepDegrees=2, FaceMaxSteps=40,
 HipBend=13, KneeBend=24, StepAngle=12, StepKnee=10, WaistLean=4,
}
