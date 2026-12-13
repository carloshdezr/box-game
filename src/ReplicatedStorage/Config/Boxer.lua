-- Las duraciones de los esquives salen de Config/Combat.lua (Dodge), así animación y movimiento duran igual.
local Motion = require(script.Parent.BoxingMotion)
local Dodge = require(script.Parent.Combat).Dodge
return {
	RespawnSeconds = 3,
	WalkSpeed = 16,
	-- La animación de caminar/correr va a velocidad normal a esta rapidez (studs/s) y se ajusta a la real
	-- (más lenta en la zona de box), para que los pies no patinen.
	RunCycleSpeed = 16,
	RunAnimationRange = { 0.5, 1.3 },
	-- Jogging de Mixamo (2026-12-12): trote fuera del ring, con apoyo corregido por físico;
	-- solo durante pelea en el ring, pasitos de boxeador: hacia adelante o atrás el paso adelante (en reversa al
	-- retroceder) y de lado el pasito lateral. WalkCycleSpeed = studs/s a los que el clip va a velocidad 1 (sale de
	-- tools/mixamo/convertir_lote.py y se comprobó en Play midiendo el pie apoyado); la animación se acelera o frena
	-- con la rapidez real dentro de WalkAnimationRange.
	WalkClips = { Fuera = "Caminar", Pelea = "PasoBox", PeleaAdelante = "PasoBoxAdelante" },
	WalkCycleSpeed = { Caminar = 3.85, PasoBox = 3, PasoBoxAdelante = 3 },
	WalkAnimationRange = { 0.4, 6.5 },
	Jogging = { Clip="Caminar", ContactHeight=.15, FloorMargin=.02, CycleSpeed=3.85 },
	FrontStepDot = 0.4, -- en el ring: si el movimiento va así de alineado con el frente (o la espalda), paso adelante (diagonales incluidas)
	EmoteBlendSeconds = 0.25, -- mezcla al entrar y salir de un festejo
	-- Duración base de cada golpe con Velocidad 1; Config/Combat la acorta según Velocidad.
	-- ContraIzq / ContraDer: contragolpe de lado tras esquive lateral, más rápido que un gancho normal (0.52).
	PunchSeconds = { Jab = 0.4, Recto = 0.48, Gancho = 0.52, Uppercut = 0.62, Pesado = 0.85, ContraIzq = 0.34, ContraDer = 0.34 },
	-- Momento del impacto dentro del golpe (coincide con el cuadro "Impacto").
	ImpactFraction = { Jab = 0.37, Recto = 0.58, Gancho = 0.47, Uppercut = 0.54, Pesado = 0.63, ContraIzq = 0.45, ContraDer = 0.45 },
	AnimationSeconds = { CaminarPelea = Motion.WalkSeconds, CaminarBloqueo = Motion.WalkSeconds, Guardia = Motion.GuardSeconds, Parado = 2.4, SubirGuardia = 0.45, BajarGuardia = 0.4, Correr = 0.65, Cansado = 2, Bloqueo = Motion.GuardSeconds, Tambaleo = 0.75, Tropiezo = 1.3,
		BancaPose = 1.6, Banca = 1, BancaFallo = 1.1, MancuernasPose = 1.6, Mancuernas = 1, MancuernasFallo = 1,
		CuerdaPose = 1.6, Salto = 0.32, TropiezoCuerda = 1,
		SentadillaPose = 1.6, Sentadilla = 1, SentadillaFallo = 1.3, PesoMuertoPose = 1.6, PesoMuerto = 1, PesoMuertoFallo = 1.3,
		DominadasPose = 1.6, Dominada = 1, DominadaFallo = 1.2, AbdominalesPose = 1.6, Abdominal = 1, AbdominalFallo = 1,
		LlantaPose = 1.6, Mazazo = 1, MazazoFallo = 1.2, PeraPose = 1.2, PeraIzq = 0.26, PeraDer = 0.26,
		BiciPose = 1.6, Pedalear = 0.8, KO = 1.87, Celebrar = 0.8, Mareo = 4.27,
		EsquiveIzq = Dodge.Side.Seconds, EsquiveDer = Dodge.Side.Seconds, EsquiveAtras = Dodge.Back.Seconds, EsquiveAbajo = Dodge.Duck.Seconds,
		GolpeLigero = 0.45, GolpeFuerte = 0.9 }, -- reacciones más secas (UBG 2026-12-09; antes 0.6 y 1.2)
	-- Animaciones que se reproducen una vez (las demás son poses en bucle).
	OneShot = { ContraIzq = true, ContraDer = true, SubirGuardia = true, BajarGuardia = true, Jab = true, Recto = true, Pesado = true, Gancho = true, Uppercut = true, Tropiezo = true,
		Banca = true, BancaFallo = true, Mancuernas = true, MancuernasFallo = true, Salto = true, TropiezoCuerda = true,
		Sentadilla = true, SentadillaFallo = true, PesoMuerto = true, PesoMuertoFallo = true, Dominada = true, DominadaFallo = true,
		Abdominal = true, AbdominalFallo = true, Mazazo = true, MazazoFallo = true, PeraIzq = true, PeraDer = true,
		EsquiveIzq = true, EsquiveDer = true, EsquiveAtras = true, EsquiveAbajo = true, GolpeLigero = true, GolpeFuerte = true },
	-- Animaciones capturadas de Mixamo y convertidas a R15 (src/ReplicatedStorage/CapturedAnimations,
	-- herramienta tools/mixamo). Si una animación no está aquí, se usa la hecha a mano (BoxerKeyframes).
	-- Guardia, combo, esquives, golpes recibidos y KO de Mixamo (todas arrancan y terminan en la guardia).
	-- Combo con manos alternadas: jab (izq.), recto (der.), gancho (izq.), uppercut (der.).
	-- Para cambiar la mano de un golpe, cambia el archivo: Gancho = "Gancho" (izquierda) o "GanchoDer" (derecha).
	CapturedClips = { Guardia = "Guardia", Jab = "Jab", Recto = "Recto", Gancho = "Gancho", Uppercut = "UppercutDer",
		EsquiveAtras = "EsquiveAtras", EsquiveAbajo = "EsquiveAbajo", EsquiveIzq = "EsquiveIzq", EsquiveDer = "EsquiveDer",
		GolpeLigero = "GolpeLigero", GolpeFuerte = "GolpeFuerte", KO = "KO",
		ContraIzq = "Gancho", ContraDer = "GanchoDer", -- contragolpe de lado: gancho de esa mano (con su capa propia en Config/Feel)
		Pesado = "Pesado", -- golpe pesado (clic derecho): gancho de derecha con preparación larga
		Mareo = "Mareo", -- «¡SIN AIRE!» (Dizzy Idle de Mixamo, en bucle)
		-- Jogging sin In Place, 30 fps (2026-12-12); los pasitos de boxeo se conservan.
		Caminar = "Caminar", PasoBox = "PasoBox", PasoBoxAdelante = "PasoBoxAdelante",
		-- Festejos (Config/Cosmetics → Emotes): Victory, Fist Pump, Flexing, Cheering, Taunt, Hip Hop Dancing.
		FestejoVictoria = "FestejoVictoria", FestejoPuno = "FestejoPuno", FestejoMusculo = "FestejoMusculo",
		FestejoOvacion = "FestejoOvacion", FestejoProvocacion = "FestejoProvocacion", FestejoBaile = "FestejoBaile",
		-- Festejos épicos: mortal atrás, aterrizaje de superhéroe, breakdance, giro de cabeza, patada giratoria, shuffle.
		FestejoMortal = "FestejoMortal", FestejoSuperheroe = "FestejoSuperheroe", FestejoBreakdance = "FestejoBreakdance",
		FestejoGiroCabeza = "FestejoGiroCabeza", FestejoPatada = "FestejoPatada", FestejoShuffle = "FestejoShuffle",
		-- Solo para comparar en pruebas (no están en el combo):
		GanchoIzq = "Gancho", GanchoDer = "GanchoDer", UppercutIzq = "Uppercut", UppercutDer = "UppercutDer" },
	-- Capturas sin versión hecha a mano: solo se cargan si su archivo existe en CapturedAnimations.
	-- Festejos que se revisan contra el piso al armarse (BoxerKeyframes: si un pie o una rodilla queda bajo el piso,
	-- se sube el cuerpo lo justo). FloorMargin: studs sobre el piso.
	FloorClips = { FestejoVictoria = true, FestejoPuno = true, FestejoMusculo = true, FestejoOvacion = true, FestejoProvocacion = true,
		FestejoBaile = true, FestejoMortal = true, FestejoSuperheroe = true, FestejoBreakdance = true, FestejoGiroCabeza = true,
		FestejoPatada = true, FestejoShuffle = true },
	FloorMargin = 0.02,
	OptionalCaptured = { "Caminar", "PasoBox", "PasoBoxAdelante", "FestejoVictoria", "FestejoPuno", "FestejoMusculo", "FestejoOvacion",
		"FestejoProvocacion", "FestejoBaile", "FestejoMortal", "FestejoSuperheroe", "FestejoBreakdance", "FestejoGiroCabeza",
		"FestejoPatada", "FestejoShuffle" },
	-- Poses que se quedan en su último cuadro en vez de repetirse (la caída del KO).
	HoldLast = { KO = true, FestejoMortal = true, FestejoSuperheroe = true, FestejoPatada = true }, -- no se repiten: se quedan en su pose final
	AppearanceRetrySeconds = 2,
	AnimationFadeSeconds = 0.08,
	DizzyBlendSeconds = 0.3, -- mezcla al entrar y salir del mareo (de vuelta a la guardia)
	PunchFadeSeconds = 0.05, -- (UBG 2026-12-09: antes 0.07) mezcla de la guardia al golpe (la postura de Mixamo es más de perfil)
	PunchFadeFromRestSeconds = 0.09, -- desde la pose relajada (brazos abajo) los guantes suben al golpe
	PunchReturnSeconds = 0.1, -- (UBG: regreso rápido, antes 0.14) al final del golpe se mezcla de vuelta a la pose base
	GuardBlendSeconds = 0.4, -- mezcla entre Parado y Guardia al entrar/salir de la zona de box
	AnimationIds = { CaminarPelea = 0, CaminarBloqueo = 0, Guardia = 0, Parado = 0, SubirGuardia = 0, BajarGuardia = 0, Jab = 0, Recto = 0, Pesado = 0, Gancho = 0, Uppercut = 0, Correr = 0, Cansado = 0, Bloqueo = 0, Tambaleo = 0, Tropiezo = 0,
		BancaPose = 0, Banca = 0, BancaFallo = 0, MancuernasPose = 0, Mancuernas = 0, MancuernasFallo = 0,
		CuerdaPose = 0, Salto = 0, TropiezoCuerda = 0,
		SentadillaPose = 0, Sentadilla = 0, SentadillaFallo = 0, PesoMuertoPose = 0, PesoMuerto = 0, PesoMuertoFallo = 0,
		DominadasPose = 0, Dominada = 0, DominadaFallo = 0, AbdominalesPose = 0, Abdominal = 0, AbdominalFallo = 0,
		LlantaPose = 0, Mazazo = 0, MazazoFallo = 0, PeraPose = 0, PeraIzq = 0, PeraDer = 0, BiciPose = 0, Pedalear = 0, KO = 0, Celebrar = 0, Mareo = 0, GolpeLigero = 0, GolpeFuerte = 0,
		EsquiveIzq = 0, EsquiveDer = 0, EsquiveAtras = 0, EsquiveAbajo = 0, ContraIzq = 0, ContraDer = 0 },
}
