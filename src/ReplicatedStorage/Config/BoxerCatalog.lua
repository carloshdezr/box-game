-- Guantes del boxeador (del color del jugador). El cuerpo está en Config/Character.lua.
-- Medidas a escala 1; BoxerRig las multiplica por el tamaño de la mano y por Character.GloveScale.
return {
 GloveSize={0.78,0.85,0.88}, -- guante principal: ancho, alto y largo (de la muñeca a los nudillos)
 GloveOffset={0,-0.08,-0.08}, -- centro del guante respecto al GripAttachment de la mano
 GloveColor={215,35,45}, -- respaldo si el modelo no trae color de jugador
 GloveMaximumScale=1.15,
 -- La mano se oculta dentro del guante: así no se asoma en ninguna animación ni físico.
 HideHands=true,
 -- Guante de malla (2026-12-13, tools/guantes): puño acolchado, pulgar y muñequera en una sola malla de 2400
 -- triángulos, pintada con SurfaceAppearance (ReplicatedStorage.AparienciaGuantes, un diseño por guante).
 -- Medidas en unidades del guante (1 = escala de GloveSize); Center: centro de la malla en el marco del guante.
 -- El importador de Roblox la gira 180° en Y (Turn). Sin GloveMesh se arma el guante viejo de esferas.
 GloveMesh={Size={0.7244,0.9079,1.3194},Scale=1,Turn=180,
  Left={Mesh=101969877898830,Center={-0.0245,0.0153,0.06}},
  Right={Mesh=113341816856661,Center={0.0245,0.0153,0.06}}},
 -- Pulgar pegado al guante (fracción del guante principal) y muñequera blanca que tapa la unión con el antebrazo.
 Thumb={Size=0.42,Out=0.36,Back=0.12},
 Cuff={Color={245,245,240},Length=0.34,Width=0.74,Back=0.5},
 -- Ribete del guante (personaje C, 2026-12-10): azul eléctrico como su pelo, fijo; Width respecto a la muñequera.
 Trim={Color={36,96,255},Length=0.09,Width=1.04,Along=0.05}, -- Along: desde el centro de la muñequera hacia el codo
}
