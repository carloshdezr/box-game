-- Cámara de pelea en PC (Fase 3). En celular se usa la cámara estándar.
return {
	Distance = 11, -- studs detrás del personaje
	MinDistance = 6,
	MaxDistance = 16,
	ZoomStep = 1.5, -- rueda del mouse
	Height = 2.4, -- altura del punto que mira la cámara sobre el centro del personaje
	Shoulder = 0, -- desplazamiento lateral (0 = centrada)
	StartPitch = 12, -- grados mirando hacia abajo al empezar
	MinPitch = -30,
	MaxPitch = 55,
	ExploreMaxZoom = 28, -- cámara normal fuera de pelea: lo más lejos que se aleja (el edificio mide 25 de alto)
	DegreesPerPixel = 0.3, -- se multiplica por la sensibilidad del menú de Roblox
}
