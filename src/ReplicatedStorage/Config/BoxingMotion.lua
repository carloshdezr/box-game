-- Solo guardia, bloqueo y pasos de pelea. No modifica las capturas de golpes/esquives.
return {
 GuardSeconds=1.25, WalkSeconds=0.8, WalkCycleSpeed=10,
 -- Cubrirse (F): guantes juntos tapando la cara.
 Samples=16, GloveHalfSeparation=0.27, GloveHeight=-0.12, GloveForward=0.5,
 -- Guardia sin cubrirse (2026-12-10, pedido de Carlos): guantes lado a lado frente a la cara (mentón y
 -- pómulos), un poco más abajo y separados que al cubrirse. Antes estaban al pecho (-0.95).
 ReadyGloveHeight=-0.42, ReadyGloveHalfSeparation=0.33, ReadyGloveForward=0.48,
 -- Codos pegados al cuerpo: el codo apunta abajo y un poco hacia el centro (0 = solo abajo).
 ElbowIn=0.3,
 GloveBob=0.025, WeightShift=0.035, Bounce=0.025, Crouch=0.12,
 -- Guantes fuera de la cara en todas las animaciones (BoxingMotion.ClearFace): espacio mínimo y elipsoide de la cara
 -- (fracciones del tamaño de la cabeza). Si un cuadro se mete, el brazo gira desde el hombro de 2 en 2 grados.
 FaceClearance=0.05, FaceDrop=0.065, FaceHalfWidth=0.47, FaceHalfHeight=0.40, FaceStepDegrees=2, FaceMaxSteps=40,
 HipBend=13, KneeBend=24, StepAngle=12, StepKnee=10, WaistLean=4,
}
