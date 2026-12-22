-- Música y volumen (2026-12-21). Pistas de la biblioteca de audio con licencia de Roblox (gratis: APM y DistroKid).
-- Lobby: la 1 es la que sonaba antes; 2–4 son opciones con más energía para que Carlos elija en Ajustes
-- («MÚSICA LOBBY», cambia al momento y solo en tu sesión). Cuando elija, se pone su número en LobbyElegida.
return {
	-- Las barras de Ajustes van en curva: ganancia = (porcentaje/100)^Curva. Con 2: 10 % suena a 1 %, 0 % es silencio.
	Curva = 2,
	-- Volumen por defecto (jugadores nuevos), en %.
	MusicaPorDefecto = 30,
	EfectosPorDefecto = 60,
	-- Volumen igualado: cada pista lleva su propio volumen para que todas lleguen a la misma intensidad
	-- (PlaybackLoudness medio medido en Studio, ver BITACORA 2026-12-21). Lobby ≈ 110, pelea ≈ 130 (un poco más fuerte).
	Pelea = { Id = 9043899316, Volumen = 0.31 }, -- medido 418
	LobbyElegida = 1,
	Lobby = {
		{ Nombre = "LO-FI (ACTUAL)", Id = 9043887091, Volumen = 0.43 }, -- Lo-fi Chill A (APM), medido 254
		{ Nombre = "1 · FIGHT PULSE", Id = 101288173080645, Volumen = 0.74 }, -- Hip Hop Fight Pulse (DistroKid), medido 148
		{ Nombre = "2 · OLD SCHOOL", Id = 98878391511218, Volumen = 0.63 }, -- Earned Respect (DistroKid), medido 174
		{ Nombre = "3 · RISE UP", Id = 1846690933, Volumen = 0.50 }, -- Rise To The Challenge (A), APM, medido 221
	},
}
