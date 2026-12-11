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
	{ Id = "clasico", Name = "Clásico", Rarity = "Comun", Default = true }, -- el color de siempre (no cambia nada)
	{ Id = "azul", Name = "Azul eléctrico", Rarity = "Comun", Color = C(40, 90, 230) },
	{ Id = "negro", Name = "Negro mate", Rarity = "Comun", Color = C(32, 32, 38) },
	{ Id = "blanco", Name = "Blanco", Rarity = "Comun", Color = C(240, 240, 244) },
	{ Id = "verde", Name = "Verde", Rarity = "Comun", Color = C(40, 170, 80) },
	{ Id = "morado", Name = "Morado", Rarity = "Raro", Color = C(120, 50, 200) },
	{ Id = "naranja", Name = "Naranja fuego", Rarity = "Raro", Color = C(255, 120, 20) },
	{ Id = "rosa", Name = "Rosa", Rarity = "Raro", Color = C(255, 110, 180) },
	{ Id = "turquesa", Name = "Turquesa", Rarity = "Raro", Color = C(30, 200, 190) },
	{ Id = "cromo", Name = "Cromo", Rarity = "Epico", Color = C(200, 205, 215), Material = "Foil" },
	{ Id = "neon_cian", Name = "Neón cian", Rarity = "Epico", Color = C(40, 240, 255), Neon = true },
	{ Id = "neon_rosa", Name = "Neón rosa", Rarity = "Epico", Color = C(255, 60, 200), Neon = true },
	{ Id = "lava", Name = "Lava", Rarity = "Epico", Color = C(255, 80, 20), Neon = true },
	{ Id = "oro", Name = "Oro 24k", Rarity = "Legendario", Color = C(255, 196, 40), Material = "Foil" },
	{ Id = "diamante", Name = "Diamante", Rarity = "Legendario", Color = C(170, 230, 255), Material = "Glass" },
	{ Id = "corona", Name = "Corona del campeón", Rarity = "Legendario", Color = C(255, 215, 80), Neon = true, Exclusive = true },
	{ Id = "dragon", Name = "Dragón", Rarity = "Mitico", Color = C(220, 30, 30), Neon = true, Particles = C(255, 140, 30) },
	{ Id = "galaxia", Name = "Galaxia", Rarity = "Mitico", Color = C(110, 40, 255), Neon = true, Particles = C(210, 190, 255), Exclusive = true },
}

-- Remates (KO final). Color = destello y onda; Lines = líneas de velocidad; Pitch = tono del sonido épico.
Cosmetics.Finishers = {
	{ Id = "golpe_final", Name = "Golpe final", Rarity = "Comun", Default = true, Color = C(255, 255, 255), Lines = C(255, 255, 255), Pitch = 1 },
	{ Id = "rayo", Name = "Rayo", Rarity = "Raro", Color = C(255, 230, 60), Lines = C(255, 240, 120), Pitch = 1.1 },
	{ Id = "sakura", Name = "Sakura", Rarity = "Epico", Color = C(255, 150, 200), Lines = C(255, 200, 230), Pitch = 1.15 },
	{ Id = "tormenta", Name = "Tormenta", Rarity = "Epico", Color = C(60, 160, 255), Lines = C(160, 210, 255), Pitch = 0.95 },
	{ Id = "sol_rojo", Name = "Sol rojo", Rarity = "Legendario", Color = C(255, 70, 40), Lines = C(255, 180, 60), Pitch = 0.85 },
	{ Id = "supernova", Name = "Supernova", Rarity = "Mitico", Color = C(190, 120, 255), Lines = C(255, 255, 255), Pitch = 0.75, Exclusive = true },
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
Cosmetics.EmoteKey = Enum.KeyCode.G -- festejo en el lobby (fuera de la zona de box y del ring)
Cosmetics.EmoteCooldownSeconds = 1 -- entre festejos en el lobby
Cosmetics.EmoteCamera = { Distance = 7, Height = 1.2, Orbit = 25, BlendSeconds = 0.45 } -- cámara al festejar la victoria

-- Tipos de cosmético: nombre de la lista en Config, lista guardada, campo equipado, atributo y por defecto.
Cosmetics.Kinds = {
	{ Kind = "Guante", Items = "Gloves", List = "Guantes", Attr = "GuanteEquipado", Default = "clasico", Label = "Guante", Tab = "🥊 Guantes" },
	{ Kind = "Remate", Items = "Finishers", List = "Remates", Attr = "RemateEquipado", Default = "golpe_final", Label = "Remate", Tab = "💥 Remates" },
	{ Kind = "Festejo", Items = "Emotes", List = "Festejos", Attr = "FestejoEquipado", Default = "victoria", Label = "Festejo", Tab = "🏆 Festejos" },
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
			if item.Rarity == rarity and not item.Default and (crate.Premium or not item.Exclusive) then
				table.insert(list, { Kind = kind, Id = item.Id })
			end
		end
	end
	table.sort(list, function(a, b) return a.Kind .. a.Id < b.Kind .. b.Id end)
	return list
end

function Cosmetics.Item(kind, id)
	local byId = kind == "Guante" and Cosmetics.GloveById or kind == "Remate" and Cosmetics.FinisherById
		or kind == "Festejo" and Cosmetics.EmoteById
	return byId and byId[id] or nil
end

-- Festejo que usa alguien (el equipado o el de siempre).
function Cosmetics.EmoteOf(id)
	return Cosmetics.EmoteById[id or ""] or Cosmetics.EmoteById[Cosmetics.DefaultEmote]
end

return Cosmetics
