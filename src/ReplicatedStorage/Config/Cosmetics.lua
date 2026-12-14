-- Cosméticos (guantes, remates y festejos), cajas y monedas. SOLO cosméticos: nada aquí cambia daño, velocidad ni stats.
-- Propuesta y razones en docs/ECONOMIA.md. Precios, probabilidades y montos se ajustan aquí.
local C = Color3.fromRGB

local Cosmetics = {}

-- Rarezas de menor a mayor: color del borde/fondo y brillo en la ruleta y el inventario.
Cosmetics.RarityOrder = { "Comun", "Raro", "Epico", "Legendario", "Mitico" }
Cosmetics.Rarities = {
	Comun = { Name = "Común", Color = C(176, 184, 196), Glow = 0 },
	Raro = { Name = "Raro", Color = C(70, 150, 255), Glow = 0.2 },
	Epico = { Name = "Épico", Color = C(170, 80, 255), Glow = 0.45 },
	Legendario = { Name = "Legendario", Color = C(255, 176, 30), Glow = 0.75 },
	Mitico = { Name = "Mítico", Color = C(255, 60, 90), Glow = 1 },
}

-- Guantes. Color = color del guante; Material y Neon opcionales; Particles = chispas (solo Mítico).
-- Exclusive = solo sale en cajas premium. Default = lo tienen todos desde el inicio (no sale en cajas).
Cosmetics.Gloves = {
	-- 2026-12-13: todos van sobre el guante de malla nuevo (tools/guantes). Design = apariencia en
	-- ReplicatedStorage.AparienciaGuantes ("base" se tiñe con Color; "base_metal" metálico; "base_neon" brilla
	-- con Glow). Glow = color del brillo (EmissiveTint). Effect = partículas del guante (si falta, va por rareza:
	-- Cosmetics.GloveFx). Los cinco de la referencia (docs/referencias/guantes-objetivo.png): basicos, vortice,
	-- plasma, celestiales y dragon.
	{ Id = "clasico", Name = "Clásico", Rarity = "Comun", Default = true }, -- color del jugador
	{ Id = "basicos", Name = "Guantes Básicos", Rarity = "Comun", Color = C(34, 34, 38) },
	{ Id = "azul", Name = "Azul eléctrico", Rarity = "Comun", Color = C(40, 90, 230) },
	{ Id = "negro", Name = "Negro mate", Rarity = "Comun", Color = C(32, 32, 38) },
	{ Id = "blanco", Name = "Blanco", Rarity = "Comun", Color = C(240, 240, 244) },
	{ Id = "verde", Name = "Verde", Rarity = "Comun", Color = C(40, 170, 80) },
	{ Id = "vortice", Name = "Guantes Vórtice", Rarity = "Raro", Color = C(34, 98, 226), Glow = C(90, 170, 255) },
	{ Id = "morado", Name = "Morado", Rarity = "Raro", Color = C(120, 50, 200) },
	{ Id = "naranja", Name = "Naranja fuego", Rarity = "Raro", Color = C(255, 120, 20) },
	{ Id = "rosa", Name = "Rosa", Rarity = "Raro", Color = C(255, 110, 180) },
	{ Id = "turquesa", Name = "Turquesa", Rarity = "Raro", Color = C(30, 200, 190) },
	{ Id = "plasma", Name = "Guantes de Plasma", Rarity = "Epico", Design = "plasma", Color = C(110, 50, 170), Glow = C(200, 110, 255), GlowStrength = 3 },
	{ Id = "cromo", Name = "Cromo", Rarity = "Epico", Design = "base_metal", Color = C(200, 205, 215) },
	{ Id = "neon_cian", Name = "Neón cian", Rarity = "Epico", Design = "base_neon", Color = C(40, 240, 255), Glow = C(40, 240, 255), GlowStrength = 1.2 },
	{ Id = "neon_rosa", Name = "Neón rosa", Rarity = "Epico", Design = "base_neon", Color = C(255, 60, 200), Glow = C(255, 60, 200), GlowStrength = 1.2 },
	{ Id = "lava", Name = "Lava", Rarity = "Epico", Design = "base_neon", Color = C(255, 80, 20), Glow = C(255, 100, 30), GlowStrength = 1.2, Effect = "Fire" },
	{ Id = "celestiales", Name = "Guantes Celestiales", Rarity = "Legendario", Design = "celestiales", Color = C(240, 220, 170), Glow = C(255, 210, 120), GlowStrength = 2 },
	{ Id = "oro", Name = "Oro 24k", Rarity = "Legendario", Design = "oro", Color = C(222, 176, 70) },
	{ Id = "diamante", Name = "Diamante", Rarity = "Legendario", Design = "cristal", Color = C(140, 200, 230), Glow = C(200, 240, 255), GlowStrength = 1.5 },
	{ Id = "corona", Name = "Corona del campeón", Rarity = "Legendario", Design = "corona", Color = C(34, 48, 82), Glow = C(255, 210, 120), GlowStrength = 1.5, Exclusive = true },
	{ Id = "dragon", Name = "Guantes del Dragón", Rarity = "Mitico", Design = "dragon", Color = C(180, 30, 30), Glow = C(255, 110, 40), GlowStrength = 3 },
	{ Id = "galaxia", Name = "Galaxia", Rarity = "Mitico", Design = "galaxia", Color = C(110, 80, 190), Glow = C(220, 200, 255), GlowStrength = 2.5, Exclusive = true },
}
-- Vitrina de la tienda de cajas (como docs/referencias/guantes-objetivo.png): un guante por rareza.
Cosmetics.Showcase = { "basicos", "vortice", "plasma", "celestiales", "dragon" }
-- 2026-12-13 (Carlos): Común y Raro, el mismo diseño sencillo (malla con color del guante, puño blanco y estrella);
-- Raro solo agrega un brillo suave (base_neon con GlowStrength bajo) y ningún efecto grande. De Épico hacia arriba
-- cada nivel suma efectos (CosmeticFX): ver Cosmetics.GloveTier.
Cosmetics.RareGlow = 0.35 -- fuerza del brillo suave de los Raros
-- Efectos de guante estilo anime (2026-12-13, CosmeticFX): figuras con borde definido, color sólido del guante
-- (FxColor, si no Glow, si no Color), núcleo claro y contorno oscuro. Sin humo, sin nubes y sin luces (PointLight
-- dejaba un círculo en el piso). Cada rareza se reconoce por la FORMA:
--   Épico: chispas sueltas en diamante ◆ que saltan del guante (Lightning: rayitos ϟ; Fire: llamitas).
--   Legendario: corona de estrellas ★ que gira alrededor del guante, más chispas ◆.
--   Mítico: llamas anime que suben del guante y de todo el brazo, más estrellas que giran.
-- Campos: Pulse = cuánto late el brillo del guante (0–1). Sparks = chispas por segundo; SparkSize = tamaño (studs).
--   Orbit = estrellas que giran; OrbitSize. Flames = llamas por segundo en el guante; FlameSize = alto (studs);
--   ArmFlames = llamas por segundo en el brazo. Trail/TrailWidth = estela al golpear.
--   Burst = chispas al conectar; Spikes = picos del destello de impacto; Ring = aro que se abre al conectar (studs).
--   UI = brillo de los íconos (IconGlow). En celular las cantidades se multiplican por Visual.MobileScale.
-- Efecto y color por rareza (se asignan abajo a cada guante como Effect y FxColor): Épico rayitos morados,
-- Legendario estrellas doradas, Mítico fuego rojo. Común y Raro no llevan.
Cosmetics.GloveFx = {
	Epico = { Effect = "Lightning", Color = C(190, 100, 255) },
	Legendario = { Effect = "Stars", Color = C(255, 210, 110) },
	Mitico = { Effect = "Fire", Color = C(255, 70, 30) },
}
Cosmetics.GloveTier = {
	Epico = { Pulse = 0.3, Sparks = 7, SparkSize = 0.62, Trail = 0.16, TrailWidth = 0.9, Burst = 8, Spikes = 6,
		UI = { Rays = 6, Sparks = 3, Shine = true } },
	Legendario = { Pulse = 0.4, Sparks = 4, SparkSize = 0.4, Orbit = 3, OrbitSize = 0.6, Trail = 0.22, TrailWidth = 1.1,
		Burst = 10, Spikes = 8, Ring = 3, UI = { Rays = 10, Sparks = 6, Shine = true } },
	Mitico = { Pulse = 0.5, Sparks = 3, SparkSize = 0.42, Orbit = 4, OrbitSize = 0.6, Flames = 9, FlameSize = 0.9, ArmFlames = 4, -- (2026-12-14: llamas con cuerpo blanco; menos para no tapar el brazo)
		Trail = 0.3, TrailWidth = 1.3, Burst = 12, Spikes = 12, Ring = 3.8, UI = { Rays = 14, Sparks = 9, Shine = true } },
}


-- Remates (KO final). Color = destello y onda; Lines = líneas de velocidad; Pitch = tono del sonido épico.
-- Preview = solo para la figura del inventario y la tienda (CosmeticFigure): golpe, momento del clip y forma del
-- destello, para que cada remate se distinga por su silueta y no solo por el color.
Cosmetics.Finishers = {
	{ Id = "golpe_final", Name = "Golpe final", Rarity = "Comun", Default = true, Color = C(255, 255, 255), Lines = C(255, 255, 255), Pitch = 1, Preview = { Clip = "Pesado", At = 0.55, Shape = "Estrella" } },
	{ Id = "rayo", Name = "Rayo", Rarity = "Raro", Color = C(255, 230, 60), Lines = C(255, 240, 120), Pitch = 1.1, Preview = { Clip = "Uppercut", At = 0.5, Shape = "Rayo" } },
	{ Id = "sakura", Name = "Sakura", Rarity = "Epico", Color = C(255, 150, 200), Lines = C(255, 200, 230), Pitch = 1.15, Preview = { Clip = "GanchoDer", At = 0.5, Shape = "Flor" } },
	{ Id = "tormenta", Name = "Tormenta", Rarity = "Epico", Color = C(60, 160, 255), Lines = C(160, 210, 255), Pitch = 0.95, Preview = { Clip = "Gancho", At = 0.5, Shape = "Espiral" } },
	{ Id = "sol_rojo", Name = "Sol rojo", Rarity = "Legendario", Color = C(255, 70, 40), Lines = C(255, 180, 60), Pitch = 0.85, Preview = { Clip = "GolpeFuerte", At = 0.55, Shape = "Sol" } },
	{ Id = "supernova", Name = "Supernova", Rarity = "Mitico", Color = C(190, 120, 255), Lines = C(255, 255, 255), Pitch = 0.75, Exclusive = true, Preview = { Clip = "UppercutDer", At = 0.55, Shape = "Nova" } },
}

-- Festejos (emotes de victoria, 2026-12-10). Al ganar una pelea el ganador hace el suyo mientras la cámara lo
-- enfoca; en el lobby se hacen con una tecla (Config/Cosmetics → EmoteKey). Clip = animación capturada de Mixamo
-- (src/ReplicatedStorage/CapturedAnimations). Seconds = cuánto dura el festejo (de 2 a 4 s; el clip se repite o se
-- corta). Icon y Color = ícono de la tarjeta.
Cosmetics.Emotes = {
	{ Id = "victoria", Name = "Victoria", Rarity = "Comun", Default = true, Clip = "FestejoVictoria", Seconds = 3, Icon = "🏆", Color = C(255, 200, 60) },
	{ Id = "puno_arriba", Name = "Puño arriba", Rarity = "Comun", Clip = "FestejoPuno", Seconds = 2.5, Icon = "✊", Color = C(230, 90, 60) },
	{ Id = "musculo", Name = "Músculo", Rarity = "Raro", Clip = "FestejoMusculo", Seconds = 3, Icon = "💪", Color = C(240, 150, 60) },
	{ Id = "ovacion", Name = "Ovación", Rarity = "Raro", Clip = "FestejoOvacion", Seconds = 3, Icon = "🙌", Color = C(80, 190, 255) },
	{ Id = "provocacion", Name = "Provocación", Rarity = "Epico", Clip = "FestejoProvocacion", Seconds = 3, Icon = "😤", Color = C(190, 80, 255) },
	{ Id = "baile", Name = "Baile hip hop", Rarity = "Legendario", Clip = "FestejoBaile", Seconds = 4, Icon = "🕺", Color = C(255, 70, 160) },
	-- Épicos (de Mixamo): los que se mueven de lugar terminan donde empezaron (el clip regresa la cadera).
	-- CameraDistance: la cámara de victoria se aleja más para que quepa el salto o la patada.
	{ Id = "shuffle", Name = "Shuffle", Rarity = "Epico", Clip = "FestejoShuffle", Seconds = 4, Icon = "👟", Color = C(60, 220, 200) },
	{ Id = "patada", Name = "Patada giratoria", Rarity = "Epico", Clip = "FestejoPatada", CameraDistance = 9, Seconds = 2.5, Icon = "🦵", Color = C(255, 140, 40) },
	{ Id = "mortal", Name = "Mortal atrás", Rarity = "Legendario", Clip = "FestejoMortal", CameraDistance = 9, Seconds = 2.8, Icon = "🤸", Color = C(255, 210, 60) },
	{ Id = "breakdance", Name = "Breakdance", Rarity = "Legendario", Clip = "FestejoBreakdance", CameraDistance = 9, Seconds = 4, Icon = "🌀", Color = C(120, 200, 255) },
	{ Id = "superheroe", Name = "Aterrizaje de superhéroe", Rarity = "Mitico", Clip = "FestejoSuperheroe", CameraDistance = 9, Seconds = 2.8, Icon = "🦸", Color = C(255, 60, 90) },
	{ Id = "giro_cabeza", Name = "Giro de cabeza", Rarity = "Mitico", Clip = "FestejoGiroCabeza", CameraDistance = 9, Seconds = 2.6, Icon = "🌪️", Color = C(190, 90, 255) },
}
-- Poses de entrada: categoría independiente, reutiliza clips de festejos.
Cosmetics.Poses = {
 {Id="saludo",Name="Saludo del boxeador",Default=true,Rarity="Comun",Emote="puno_arriba",Color=C(210,185,110)},
 {Id="retador",Name="El retador",Rarity="Raro",Emote="musculo",Color=C(90,160,220)},
 {Id="estrella",Name="La estrella",Rarity="Epico",Emote="ovacion",Color=C(175,110,215)},
 {Id="campeon",Name="El campeón",Rarity="Legendario",Emote="provocacion",Color=C(225,185,70)},
}
Cosmetics.EmoteKey = Enum.KeyCode.G -- festejo en el lobby (fuera de la zona de box y del ring)
Cosmetics.EmoteCooldownSeconds = 1 -- entre festejos en el lobby
Cosmetics.EmoteCamera = { Distance = 7, Height = 1.2, Orbit = 25, BlendSeconds = 0.45 } -- cámara al festejar la victoria

-- Temporada Invierno 2026: solo Leyenda, ventana UTC visible antes de abrir.
Cosmetics.Season = { Name="Invierno 2026", Starts=1797033600, Ends=1801440000 }
Cosmetics.Auras = {
 {Id="sin_aura",Name="Sin aura",Default=true,Rarity="Comun",Color=C(255,255,255)},
 {Id="chispa",Name="Espíritu eléctrico",Rarity="Raro",Color=C(110,190,245),Effect="Lightning"},
 {Id="ascua",Name="Corazón de fuego",Rarity="Epico",Color=C(233,123,57),Effect="Fire"},
 {Id="constelacion",Name="Constelación",Rarity="Legendario",Color=C(176,145,235),Effect="Stars"},
 {Id="aurora_invierno",Name="Aurora de invierno",Rarity="Mitico",Color=C(132,230,235),Effect="Ice",OnlyCrate="leyenda",Season=true},
}
Cosmetics.Entrances = {
 {Id="sin_entrada",Name="Entrada clásica",Default=true,Rarity="Comun",Color=C(255,255,255)},
 {Id="chispazo",Name="Chispazo",Rarity="Raro",Color=C(235,204,110),Effect="Lightning"},
 {Id="llamarada",Name="Llamarada",Rarity="Epico",Color=C(231,120,64),Effect="Fire"},
 {Id="superestrella",Name="Superestrella",Rarity="Legendario",Color=C(214,184,113),Effect="Stars"},
 {Id="cometa_invierno",Name="Cometa invernal",Rarity="Legendario",Color=C(155,212,240),Effect="Ice",OnlyCrate="leyenda",Season=true},
}
table.insert(Cosmetics.Gloves,{Id="escarcha_2026",Name="Puños de escarcha",Rarity="Mitico",Design="cristal",Color=C(142,207,235),Glow=C(190,235,255),GlowStrength=2,Effect="Ice",OnlyCrate="leyenda",Season=true})
-- Efecto por guante: el suyo, o el de su rareza (Cosmetics.GloveFx). Shape queda solo para el sonido especial.
local special={oro={"Crown","Stars"},diamante={"Crystal","Ice"},corona={"Crown","Lightning"},dragon={"Dragon","Fire"},galaxia={"Orbit","Stars"},escarcha_2026={"Crystal","Ice"}}
for _,g in Cosmetics.Gloves do
 if g.Rarity=="Raro" and not g.Design then g.Design="base_neon" g.Glow=g.Glow or g.Color g.GlowStrength=g.GlowStrength or Cosmetics.RareGlow end
 local spec=special[g.Id] if spec then g.Shape=spec[1] g.Effect=g.Effect or spec[2] end
 local fx=Cosmetics.GloveFx[g.Rarity]
 if fx and not g.Default then g.Effect=g.Effect or fx.Effect g.FxColor=g.FxColor or (g.Effect==fx.Effect and fx.Color) or g.Glow or g.Color end
 if g.Shape then g.HitSound=({Crown="GoldHit",Crystal="CrystalHit",Dragon="DragonHit",Orbit="OrbitHit"})[g.Shape] end
end
-- Aspecto de auras y efectos de guante (v4 2026-12-14, Carlos: «serio, de anime de pelea, no caricatura brillante»).
-- Todo va pegado a su pieza (FlipFX.Locked): el aura al cuerpo y los efectos al guante.
--   White: cuerpo de las llamas y figuras (blanco grisáceo, ya no blanco puro).
--   Mix/Sat/Val: la orilla de color se acerca a White, pierde saturación y brillo (color tenue).
--   Aura: anillo de ranuras alrededor de la silueta (elipse RadiusX x RadiusZ en studs, alturas Low..High desde la
--   cadera). Lean inclina la llama hacia afuera: así se abre en corona y se ve también desde arriba.
--   Back/Side/Front: según queden atrás, a los lados o delante del cuerpo respecto a la cámara: z (ZOffset; negativo =
--   detrás del cuerpo), transparencia de la orilla y del cuerpo, escala y probabilidad (Front.Chance: el resto pasa atrás).
Cosmetics.Look = {
	White = C(222, 224, 229), Mix = 0.3, Sat = 0.7, Val = 0.9,
	Aura = { Slots = 16, MobileSlots = 9, RadiusX = 0.95, RadiusZ = 0.72, Lean = 0.24, Low = -2.1, High = 0.7,
		Size = { 2.3, 3.2 }, Life = { 0.26, 0.36 }, Speed = { 2.6, 3.8 },
		Back = { z = -1.6, alpha = 0.12, body = 0.3, scale = 1.1 },
		Side = { z = -0.7, alpha = 0.18, body = 0.4, scale = 0.95 },
		Front = { z = 0, alpha = 0.5, body = 0.72, scale = 0.6, Chance = 0.45 },
		Arcs = 4 },
	Glove = { FlameSlots = 6, SparkSlots = 4, alpha = 0.15, body = 0.38, z = -0.35 },
}

Cosmetics.Visual = { MaxDistance=65, MobileDistance=40, AuraRate=22, GloveRate=5, MobileRate=10, MobileScale=.5, TrailLife=.16, EntranceSeconds=2.4, MaxCharacters=8, MobileCharacters=4 }

-- Tipos de cosmético: nombre de la lista en Config, lista guardada, campo equipado, atributo y por defecto.
Cosmetics.Kinds = {
	{ Kind = "Guante", Items = "Gloves", List = "Guantes", Attr = "GuanteEquipado", Default = "clasico", Label = "Guante", Tab = "GUANTES" },
	{ Kind = "Remate", Items = "Finishers", List = "Remates", Attr = "RemateEquipado", Default = "golpe_final", Label = "Remate", Tab = "REMATES" },
	{ Kind = "Festejo", Items = "Emotes", List = "Festejos", Attr = "FestejoEquipado", Default = "victoria", Label = "Festejo", Tab = "FESTEJOS" },
	{ Kind="Aura",Items="Auras",List="Auras",Attr="AuraEquipada",Default="sin_aura",Label="Aura",Tab="AURAS" },
	{ Kind="Entrada",Items="Entrances",List="Entradas",Attr="EntradaEquipada",Default="sin_entrada",Label="Entrada",Tab="ENTRADAS" },
 {Kind="Pose",Items="Poses",List="Poses",Attr="PoseEquipada",Default="saludo",Label="Pose",Tab="POSES"},
}
Cosmetics.KindInfo = {}
for _, info in ipairs(Cosmetics.Kinds) do Cosmetics.KindInfo[info.Kind] = info end

-- Cajas. Odds en porcentaje por rareza (suman 100). Price = monedas; ProductId = Developer Product (Robux).
-- Los ProductId van en 0: el dueño los crea al publicar y los pone aquí. Con 0 la caja se ve pero no se vende.
Cosmetics.Crates = {
	{
		Id = "basica", Name = "Caja básica", Currency = "Monedas", Price = 600, Premium = false,
		Color = C(90, 140, 230),
		Odds = { Comun = 70, Raro = 22, Epico = 6.5, Legendario = 1.3, Mitico = 0.2 },
	},
	{
		Id = "campeon", Name = "Caja Campeón", Currency = "Robux", ProductId = 0, RobuxPrice = 99, Premium = true,
		Color = C(255, 150, 30),
		Odds = { Comun = 0, Raro = 55, Epico = 32, Legendario = 10.5, Mitico = 2.5 },
	},
	{
		Id = "leyenda", Name = "Caja Leyenda", Currency = "Robux", ProductId = 0, RobuxPrice = 249, Premium = true,
		Color = C(220, 50, 90),
		Odds = { Comun = 0, Raro = 0, Epico = 60, Legendario = 32, Mitico = 8 },
	},
}

-- Repetido: si te sale algo que ya tienes, recibes estas monedas en su lugar.
Cosmetics.DuplicateRefund = { Comun = 60, Raro = 150, Epico = 350, Legendario = 900, Mitico = 2000 }

-- Monedas por jugar (no solo por ganar). Anti-farmeo: tope por hora y nada por peleas cortas.
Cosmetics.Coins = {
	FightFinished = 40, -- por terminar una pelea (aunque pierdas)
	FightWon = 35, -- extra por ganar
	PerHit = 1, -- por golpe limpio conectado en el ring (máx. HitsCap por pelea)
	HitsCap = 30,
	PerDodge = 2, -- por esquive que evita un golpe en el ring (máx. DodgesCap por pelea)
	DodgesCap = 15,
	TrainingPerPoint = 6, -- por cada punto entero de stat ganado entrenando
	MinFightSeconds = 25, -- peleas más cortas (abandono al instante) no dan nada
	HourlyCap = 900, -- tope de monedas por hora (ventana móvil de 60 min)
	StartingCoins = 0,
}

-- Ruleta (cliente): duración del giro, casillas y casilla ganadora.
Cosmetics.Opening = {ShakeSeconds=1.1,OpenSeconds=.55,FlashSeconds=.45,ShakeRadians=.035}
Cosmetics.Roulette = {
	Cells = 46, -- casillas en la tira
	WinnerIndex = 40, -- en qué casilla cae el premio
	SpinSeconds = 5.2,
	CellWidth = 132,
}

-- Lookups
Cosmetics.GloveById, Cosmetics.FinisherById, Cosmetics.EmoteById = {}, {}, {}
for _, item in ipairs(Cosmetics.Gloves) do Cosmetics.GloveById[item.Id] = item end
for _, item in ipairs(Cosmetics.Finishers) do Cosmetics.FinisherById[item.Id] = item end
for _, item in ipairs(Cosmetics.Emotes) do Cosmetics.EmoteById[item.Id] = item end
Cosmetics.CrateById = {}
for _, crate in ipairs(Cosmetics.Crates) do Cosmetics.CrateById[crate.Id] = crate end
Cosmetics.DefaultGlove, Cosmetics.DefaultFinisher, Cosmetics.DefaultEmote = "clasico", "golpe_final", "victoria"

-- Objetos que pueden salir en una caja, por rareza (los premium incluyen los exclusivos).
function Cosmetics.Pool(crate, rarity)
	local list = {}
	for _, info in ipairs(Cosmetics.Kinds) do
		local kind = info.Kind
		for _, item in ipairs(Cosmetics[info.Items]) do
			if item.Rarity == rarity and not item.Default and (crate.Premium or not item.Exclusive)
				and (not item.OnlyCrate or item.OnlyCrate==crate.Id)
				and (not item.Season or (os.time()>=Cosmetics.Season.Starts and os.time()<Cosmetics.Season.Ends)) then
				table.insert(list, { Kind = kind, Id = item.Id })
			end
		end
	end
	table.sort(list, function(a, b) return a.Kind .. a.Id < b.Kind .. b.Id end)
	return list
end

function Cosmetics.Item(kind,id)
 local info=Cosmetics.KindInfo[kind]
 if not info then return nil end
 for _,item in ipairs(Cosmetics[info.Items]) do if item.Id==id then return item end end
 return nil
end

-- Festejo que usa alguien (el equipado o el de siempre).
function Cosmetics.EmoteOf(id)
	return Cosmetics.EmoteById[id or ""] or Cosmetics.EmoteById[Cosmetics.DefaultEmote]
end

return Cosmetics
