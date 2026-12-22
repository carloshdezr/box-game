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
	-- Cámara fija en pelea (2026-12-21, PC y celular; opcional en Ajustes, apagada por defecto): detrás del jugador mirando al rival.
	LockDistance = 8.5, -- studs detrás del jugador
	LockHeight = 3.2, -- cuánto más arriba que el foco
	LockShoulder = 2, -- un poco a la derecha para que el jugador no tape al rival
	LockFocusHeight = 1.6, -- altura del foco sobre el centro del jugador
	LockLookBias = 0.6, -- 0 = mira al jugador, 1 = mira al rival
	LockLookHeight = 1.4,
	LockFollow = 10, -- qué tan rápido sigue (más = más pegada)
	LockRingMargin = 1.5, -- la cámara no sale del ring más que esto (así las cuerdas no tapan)
	LockRiseNearRopes = 0.7, -- cuánto sube por cada stud que se recorta junto a las cuerdas
	DegreesPerPixel = 0.3, -- se multiplica por la sensibilidad del menú de Roblox
}
