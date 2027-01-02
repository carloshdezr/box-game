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
	-- Imágenes de producto (las de docs/referencias/arte/productos/, ya subidas como ícono de cada producto en el
	-- Creator Hub; los IDs salen de MarketplaceService:GetProductInfo → IconImageAssetId). 2026-12-28.
	Icons = {
		PorraAplausos = 82905590710686, PorraConfeti = 95333458351191, PorraOro = 88090476280455,
		FestejoPatada = 132539486674000, FestejoMortal = 119909138751260, FestejoBreakdance = 80965416712019,
		FestejoGiro = 121164245667390, MonedasX2 = 98484739774174, VIP = 131590776138227,
	},
	-- Celular: en vez del panel grande, un botón chico «APOYAR» que abre las porras y se cierra solo.
	PhoneAutoCloseSeconds = 5,
	-- Cámara al sentarse: se voltea una sola vez hacia el ring (sin moverla después: no marea).
	-- Con la transmisión (TV) encendida no se usa: la cámara pasa a ser la de la tele.
	CameraOnSit = true,
	-- Cámara de transmisión (2027-01-01): sentado en las bancas, tu personaje se queda ahí y TU cámara pasa a ser
	-- la de la tele del ring (Transmision.client.lua). Quien pelea nunca la ve. Segundos y studs.
	TV = {
		Enabled = true,
		ShotSeconds = { 5, 7.5 }, -- cada toma del modo Auto dura entre estos segundos
		BlendSeconds = 0.8, -- paso suave de una toma a otra (los cortes rápidos son al instante)
		Follow = 3.2, -- qué tan rápido sigue la cámara a los peleadores dentro de una toma (más = más pegada)
		Fov = 60,
		-- Tomas del modo Auto, en este orden (con pesos): abierta, lateral, detrás de cada peleador y la que gira.
		AutoShots = { "Abierta", "Lateral", "HombroAzul", "Orbita", "Lateral", "HombroRojo" },
		OpenHeight = 8.5, OpenBack = 4, -- toma abierta: altura sobre la lona y studs fuera de la orilla del ring
		SideHeight = 2.9, SideDistance = 9.5, -- lateral: a la altura de los peleadores
		ShoulderBack = 7, ShoulderUp = 3.1, ShoulderSide = 3.2, -- por encima del hombro (2027-01-02: más atrás y de lado; la cabeza tapaba medio cuadro)
		OrbitHeight = 7.5, OrbitDegreesPerSecond = 9, EmptyOrbitDegreesPerSecond = 5,
		RingInset = 1.3, -- las tomas bajas no salen del ring (así no cruzan cuerdas ni postes)
		HighAbove = 6.5, -- arriba de esta altura sobre la lona ya se puede salir del ring (por encima de las cuerdas)
		-- Golpe fuerte (pesado, uppercut o contragolpe): corte a un acercamiento corto.
		HitZoomSeconds = 1, HitCooldownSeconds = 3.5, HitDistance = 5, HitFov = 50,
		-- KO: cámara lenta con acercamiento al que cae, luego el ganador festejando.
		KOSeconds = 2.2, KOSlowSpeed = 0.25, KOFrom = 10, KOTo = 5.5, KOFov = 46,
		WinnerDistance = 8.5, WinnerHeight = 2.6, WinnerDegreesPerSecond = 14,
		-- Porra de alguien: corte corto para que se vea el efecto.
		PorraSeconds = 2,
		Modes = { "Auto", "Abierta", "Lateral", "Rojo", "Azul" },
		ModeNames = { Auto = "AUTO", Abierta = "ABIERTA", Lateral = "LATERAL", Rojo = "PELEADOR ROJO", Azul = "PELEADOR AZUL" },
		Texts = { Live = "EN VIVO", Waiting = "Esperando la próxima pelea", Rest = "DESCANSO", Intro = "PRESENTACIÓN",
			Camera = "CÁMARA", Stand = "LEVANTARSE" },
	},
	Texts = {
		Waiting = "Esperando la próxima pelea",
		Support = "¿A quién apoyas?",
		Anyone = "AL RING",
	},
}
