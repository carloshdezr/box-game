-- Las duraciones de los esquives salen de Config/Combat.lua (Dodge), así animación y movimiento duran igual.
local Motion = require(script.Parent.BoxingMotion)
local Dodge = require(script.Parent.Combat).Dodge
local levels = require(script.Parent.Physique).Levels
local indexByName = {}
for i, level in ipairs(levels) do indexByName[level.Name] = i end
local Boxer = {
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
	AnimationIds = {
		-- Flaco, Atlético, Marcado, Musculoso, Bestia. Ver docs/LOTE_ANIMACIONES.csv.
		BajarGuardia = { 135332150462041, 129804187257456, 72564793890753, 87714521178473, 87714521178473 },
		Bloqueo = { 139869160572990, 138056029162638, 85145530119795, 130116043630708, 98407152341662 },
		Caminar = { 119154277565313, 104178652300165, 127821271719521, 136380303484158, 131525683491697 },
		CaminarBloqueo = { 129883125147058, 86770537758550, 113169588768607, 79634953579937, 94313853423697 },
		CaminarPelea = { 89847488760542, 77287273084356, 95791733778306, 115163911544720, 106885735556807 },
		Cansado = { 85849738915524, 85849738915524, 85849738915524, 85849738915524, 85849738915524 },
		Celebrar = { 123665329723958, 123665329723958, 123665329723958, 123665329723958, 123665329723958 },
		ContraDer = { 79891963858012, 73811737132901, 92507212348004, 101207456167909, 139381920499200 },
		ContraIzq = { 97516764745682, 112112144522833, 117635191869562, 102969521842619, 94160971859972 },
		Correr = { 121525150981399, 85032311201877, 96343585008371, 89117073522617, 111915546839296 },
		CuerdaPose = { 80381194567285, 80381194567285, 80381194567285, 80381194567285, 80381194567285 },
		EsquiveAbajo = { 129576644980770, 77298201289184, 75176937192099, 119658084465261, 132141617842072 },
		EsquiveAtras = { 92623498162680, 108026835866568, 135549009492084, 97134186356040, 113884852663279 },
		EsquiveDer = { 71253804219547, 108536576228880, 93099119535361, 84036786827292, 94932903353700 },
		EsquiveIzq = { 128280720193154, 78007390246523, 97658109575134, 136598798061680, 131920282638700 },
		FestejoBaile = { 114213108833764, 79242007546459, 122412889244597, 106030299428871, 98048689884352 },
		FestejoBreakdance = { 95712925203240, 113936681969132, 80924212973360, 125980486904491, 138205787704512 },
		FestejoGiroCabeza = { 71573711065680, 93905331057351, 85237660145659, 94538755835645, 139400240721958 },
		FestejoMortal = { 134054485579244, 133217422285301, 86249201910139, 92962836387666, 121558106125086 },
		FestejoMusculo = { 97970161783299, 139469489395076, 103010706910560, 120478967962601, 111379498831700 },
		FestejoOvacion = { 118500642517820, 89351639911542, 99175767016581, 82613376310629, 128380929211633 },
		FestejoPatada = { 139274988123242, 96581080422417, 133349562712584, 123369182316855, 113239774497072 },
		FestejoProvocacion = { 116827462043148, 89883096936293, 122356028812467, 85756812357955, 127281495597594 },
		FestejoPuno = { 130916990610149, 95089446385837, 117813810204314, 118239764030716, 87327769372918 },
		FestejoShuffle = { 92467488373443, 137794457273125, 99112897666166, 92975645867911, 138612808693487 },
		FestejoSuperheroe = { 137445631270288, 126972580917281, 84220214843893, 112135530685248, 112629062728699 },
		FestejoVictoria = { 126219497008140, 113582284090219, 80519942794447, 108078624470086, 137259710429276 },
		Gancho = { 75490936917985, 96205974023845, 140105465213294, 90632188779978, 90195689089461 },
		GolpeFuerte = { 76479393391687, 80308588345643, 89616116722669, 127075133097437, 88596383604894 },
		GolpeLigero = { 75103354931519, 129786024803735, 97133484514406, 110820524092967, 126081244388936 },
		Guardia = { 74037101146536, 93148521618102, 129627930780335, 76274689867260, 134567320834903 },
		Jab = { 125856188654705, 71271902624899, 118103090184262, 110676954368804, 71190189787789 },
		KO = { 70390397824979, 83804984710779, 71391454297569, 120957073627189, 107339575255140 },
		Mareo = { 78152442370696, 78152442370696, 78152442370696, 101222352575680, 125494352664000 },
		Parado = { 118801616430268, 91467410268819, 123128007684219, 126429765508320, 136953923870901 },
		PasoBox = { 116434632540298, 114474860194625, 138025695355652, 78661788612631, 102330138751979 },
		PasoBoxAdelante = { 86437094094360, 119444243232918, 108191351266496, 108271439859321, 97911004036212 },
		PeraDer = { 98016523164011, 98016523164011, 98016523164011, 98016523164011, 98016523164011 },
		PeraIzq = { 121222673244773, 121222673244773, 121222673244773, 121222673244773, 121222673244773 },
		PeraPose = { 104648199436196, 104648199436196, 104648199436196, 104648199436196, 104648199436196 },
		Pesado = { 92411889364304, 137628889098539, 84377634153282, 140260151300561, 111198888635062 },
		Recto = { 72083796014062, 86590004993209, 76550331906602, 135864561518938, 86250146810230 },
		Salto = { 71147603625249, 71147603625249, 71147603625249, 71147603625249, 71147603625249 },
		SubirGuardia = { 91225752009115, 87687182123081, 127915106953865, 114725117695306, 114725117695306 },
		Tambaleo = { 86801996194631, 86801996194631, 86801996194631, 86801996194631, 86801996194631 },
		Tropiezo = { 95890176615994, 95890176615994, 95890176615994, 95890176615994, 95890176615994 },
		TropiezoCuerda = { 123808398534800, 123808398534800, 123808398534800, 123808398534800, 123808398534800 },
		Uppercut = { 114293866024950, 122780291870650, 70809180616511, 75716670249662, 134265603819382 },
	},
}

-- El mismo orden que Physique.Levels y docs/LOTE_ANIMACIONES.csv.
function Boxer.AnimationLevel(character)
	return indexByName[character and character:GetAttribute("Fisico")] or 1
end

function Boxer.AnimationId(name, level)
	local ids = Boxer.AnimationIds[name]
	if type(ids) == "table" then return ids[level] or 0 end
	return ids or 0
end

return Boxer
