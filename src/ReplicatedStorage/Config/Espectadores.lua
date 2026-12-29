-- Zona de espectadores de los rings (2026-12-28, pedido de Carlos).
-- Las bancas de dos filas que ya había entre el pasillo y cada ring (GymDecor → AreaEspectadores) son la zona de
-- observador: asientos de verdad, letrero «ESPECTADORES», botón para sentarse y un puesto pequeño con cosas de Robux.
-- Mientras estás en la zona (sentado o de pie junto a las bancas) y no peleas, sale el panel de apoyo para el ring
-- que estás viendo. Todo es cosmético o comodidad: nada da ventaja en la pelea.
-- Medidas en studs, relativas a Config/Gym (Origin y Rings); las bancas las arma GymDecor con estas mismas medidas.
return {
	-- Bancas (igual que GymDecor.viewing): a BenchZ studs del centro del ring, del lado contrario a los escalones.
	BenchZ = 7,
	BenchLength = 11,
	Rows = { { Inset = 5.5, Height = 1.5 }, { Inset = 10, Height = 2 } }, -- studs desde la orilla del ring hacia el pasillo
	SeatsPerBench = 3,
	SeatSpacing = 3.6,
	-- Zona de espectador: de la orilla del pasillo a la del ring, y a lo largo de las bancas con este margen.
	ZoneFromCorridor = 0.5, -- studs después de la orilla del pasillo
	ZoneToRing = 1, -- studs antes de la orilla del ring
	ZoneMarginZ = 1, -- del lado del centro del ring quedan los tapetes de emparejamiento: no se enciman
	CheckSeconds = 0.25,
	PromptDistance = 7,
	-- Letrero «ESPECTADORES» detrás de la fila de atrás (del lado del pasillo), arriba de la cámara del que está sentado.
	Sign = { Inset = 12.6, Height = 10.5, Width = 7.4, Tall = 1.5, Title = "ESPECTADORES", Icon = "Trofeo" },
	-- Puesto del ring: mostrador bajo al final de las bancas, junto al pasillo (no queda entre las bancas y el ring).
	Stand = { Inset = 13.2, BeyondBench = 5.5, Title = "PUESTO DEL RING" },
	-- Lo que vende el puesto (los mismos productos y pases de Config/Monetizacion, sin crear nuevos).
	StandProducts = { "FestejoPatada", "FestejoMortal", "FestejoBreakdance", "FestejoGiro", "MonedasX2" },
	StandPasses = { "VIP" },
	-- Cámara al sentarse: se voltea una sola vez hacia el ring (sin moverla después: no marea).
	CameraOnSit = true,
	Texts = {
		Waiting = "Esperando la próxima pelea",
		Support = "¿A quién apoyas?",
		Anyone = "AL RING",
	},
}
