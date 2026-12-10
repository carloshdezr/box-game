-- Guantes del boxeador (del color del jugador). El cuerpo está en Config/Character.lua.
-- Medidas a escala 1; BoxerRig las multiplica por el tamaño de la mano y por Character.GloveScale.
return {
 GloveSize={0.78,0.85,0.88}, -- guante principal: ancho, alto y largo (de la muñeca a los nudillos)
 GloveOffset={0,-0.08,-0.08}, -- centro del guante respecto al GripAttachment de la mano
 GloveColor={215,35,45}, -- respaldo si el modelo no trae color de jugador
 GloveMaximumScale=1.15,
 -- La mano se oculta dentro del guante: así no se asoma en ninguna animación ni físico.
 HideHands=true,
 -- Pulgar pegado al guante (fracción del guante principal) y muñequera blanca que tapa la unión con el antebrazo.
 Thumb={Size=0.42,Out=0.36,Back=0.12},
 Cuff={Color={245,245,240},Length=0.34,Width=0.74,Back=0.5},
 -- Ribete del guante (personaje C, 2026-12-10): azul eléctrico como su pelo, fijo; Width respecto a la muñequera.
 Trim={Color={36,96,255},Length=0.09,Width=1.04,Along=0.05}, -- Along: desde el centro de la muñequera hacia el codo
}
