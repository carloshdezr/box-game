-- Monetización (2026-12-18). TODO es cosmético o de comodidad: nada da ventaja en las peleas
-- (no cambia daño, defensa, velocidad, energía ni los topes de stats de cada rango).
-- Detalle, precios y recompensas en docs/ECONOMIA.md; cómo activarlo en docs/PUBLICAR.md.
--
-- IDs de Box V1 en docs/IDS_ROBUX.md. Un ID en 0 desactiva la venta correspondiente.
-- Con 0, la tienda muestra «PRÓXIMAMENTE» y el servidor no vende nada.
-- Robux = precio que se MUESTRA; debe ser el mismo que se ponga al crear el producto en el Creator Hub.
local C = Color3.fromRGB
local M = {}

---------------------------------------------------------------- compras hormiga (Developer Products, se pueden repetir)
-- Kind: Boost (dura Minutes; si compras otro se suma el tiempo), Porra (efecto sobre un ring), Festejo (uno concreto,
-- sin azar), Titulo (desbloquea elegir título y color del nombre), Pase (pase premium de la temporada actual).
M.Products = {
	MonedasX2 = { Kind = "Boost", Boost = "Monedas", Minutes = 15, Robux = 25, ProductId = 3749079879,
		Name = "x2 MONEDAS", Desc = "15 min de monedas dobles", Icon = "Moneda", Color = "Oro" },
	-- 2026-12-21 («solo pelea»): antes «x2 Entrenamiento». Mismo producto (ID y precio); el boost interno sigue
	-- llamándose "Entreno" para respetar el tiempo que ya compró cada jugador. Ahora duplica la XP del pase.
	EntrenoX2 = { Kind = "Boost", Boost = "Entreno", Minutes = 15, Robux = 29, ProductId = 3749080078,
		Name = "x2 XP DEL PASE", Desc = "15 min de XP doble en el pase de temporada", Icon = "CoronaRoja", Color = "Naranja" },
	PorraAplausos = { Kind = "Porra", Porra = "Aplausos", Robux = 5, ProductId = 3749080196,
		Name = "APLAUSOS", Desc = "El público aplaude sobre el ring", Icon = "Toca", Color = "Azul" },
	PorraConfeti = { Kind = "Porra", Porra = "Confeti", Robux = 10, ProductId = 3749080493,
		Name = "CONFETI", Desc = "Lluvia de confeti y aplausos", Icon = "Trofeo", Color = "Morado" },
	PorraOro = { Kind = "Porra", Porra = "Oro", Robux = 15, ProductId = 3749080587,
		Name = "LLUVIA DE ORO", Desc = "Confeti dorado, fuegos y ovación", Icon = "Corona", Color = "Oro" },
	FestejoPatada = { Kind = "Festejo", Item = "patada", Robux = 25, ProductId = 3749080657 },
	FestejoMortal = { Kind = "Festejo", Item = "mortal", Robux = 39, ProductId = 3749080734 },
	FestejoBreakdance = { Kind = "Festejo", Item = "breakdance", Robux = 39, ProductId = 3749080810 },
	FestejoGiro = { Kind = "Festejo", Item = "giro_cabeza", Robux = 49, ProductId = 3749080928 },
	TituloColor = { Kind = "Titulo", Robux = 29, ProductId = 3749081038,
		Name = "TÍTULO Y COLOR", Desc = "Elige un título y el color de tu nombre", Icon = "Corona", Color = "Rojo" },
	PaseTemporada = { Kind = "Pase", Robux = 399, ProductId = 3749081194, Name = "PASE PREMIUM" },
}
-- Orden en la pestaña OFERTAS.
M.Boosts = { "MonedasX2", "EntrenoX2" }
M.Porras = { "PorraAplausos", "PorraConfeti", "PorraOro" }
M.Festejos = { "FestejoPatada", "FestejoMortal", "FestejoBreakdance", "FestejoGiro" }

---------------------------------------------------------------- pases (Game Passes, para siempre)
M.Passes = {
	VIP = { GamePassId = 2132747018, Robux = 199, Name = "VIP", Color = "Oro",
		-- 2026-12-21: la sala VIP vale la pena (nada da ventaja en las peleas). Máximo 5 renglones en la tarjeta.
		Perks = { "Cofre diario: 150 monedas", "Ring privado: Beto o amigos", "Espejo de prueba de cosméticos", "Guantes y aura VIP dorados", "Título y nombre dorados" } },
	MonedasX2 = { GamePassId = 2132057441, Robux = 249, Name = "x2 MONEDAS PARA SIEMPRE", Color = "Verde",
		Perks = { "Monedas dobles en cada pelea", "Para siempre" } },
}
M.PassOrder = { "VIP", "MonedasX2" }

-- Monedas dobles: el boost y el pase NO se suman (x2 como máximo). El tope por hora (Config/Cosmetics → Coins.HourlyCap)
-- se cuenta sobre las monedas normales; con x2 recibes el doble de ese tope.
M.CoinMultiplier = 2
M.TrainingMultiplier = 2

---------------------------------------------------------------- porras
-- Van al ring con pelea más cercano a quien la compra (solo se venden si hay alguna pelea en curso).
M.Porra = {
	Aplausos = { Seconds = 4, Confetti = 0, Colors = {}, Sound = "Aplausos" },
	Confeti = { Seconds = 5, Confetti = 70, Colors = { C(255, 80, 90), C(80, 170, 255), C(255, 210, 60), C(120, 230, 120), C(220, 110, 255) }, Sound = "Aplausos" },
	Oro = { Seconds = 6, Confetti = 110, Colors = { C(255, 214, 90), C(255, 186, 40), C(255, 240, 170) }, Fireworks = 3, Sound = "Ovacion" },
}
M.PorraCooldownSeconds = 2

---------------------------------------------------------------- títulos y color del nombre
-- Texto fijo del juego (no lo escribe el jugador): no necesita filtro de texto.
M.Titles = { "El Rayo", "Puño de Hierro", "Rey del Ring", "Imparable", "Noqueador", "La Leyenda", "Corazón de León", "Sin Miedo" }
M.NameColors = {
	{ Id = "blanco", Name = "Blanco", Color = C(255, 255, 255) },
	{ Id = "rojo", Name = "Rojo", Color = C(255, 90, 90) },
	{ Id = "azul", Name = "Azul", Color = C(90, 170, 255) },
	{ Id = "verde", Name = "Verde", Color = C(100, 230, 130) },
	{ Id = "morado", Name = "Morado", Color = C(190, 120, 255) },
	{ Id = "naranja", Name = "Naranja", Color = C(255, 160, 60) },
	{ Id = "rosa", Name = "Rosa", Color = C(255, 130, 200) },
	{ Id = "cian", Name = "Cian", Color = C(80, 230, 240) },
}
M.VIPColor = C(255, 205, 70)
M.TitleCooldownSeconds = 3

---------------------------------------------------------------- sala VIP
-- Cuarto aparte (como el gym, lejos del mapa principal). Solo entra quien tiene el pase VIP (lo revisa el servidor).
-- Sala VIP (2026-12-21: más grande). Lounge = x del centro de sillones y barra; Ring = ring privado (relativo a Origin,
-- Forward = de su centro a los tapetes de amigos). Entran los del pase VIP y sus amigos de Roblox si un VIP está adentro.
M.VIPRoom = { Origin = Vector3.new(-1600, 20, 0), Width = 104, Depth = 60, Height = 22, Lounge = -24,
	Ring = { X = 26, Z = -6, Forward = 21 },
	Chest = Vector3.new(-7, 0, -20), -- cofre diario sobre su pedestal, junto al muro del fondo
	Mirror = Vector3.new(-51.4, 0, -6), -- espejo de prueba, en el muro oeste
	Door = Vector3.new(4, 0, 30), -- puerta (muro sur): de aquí sale la alfombra roja hacia el ring
	Vitrina = 4, -- vitrina de campeones y letrero SALA VIP en el muro del fondo (x)
	Portal = Vector3.new(-35, 20.5, 78) } -- portal en el lobby (espejo del portal al gym)
-- Cofre diario VIP (docs/ECONOMIA.md): una vez por día UTC. El x2 NO lo duplica y no cuenta en el tope por hora.
M.VIPChest = { Coins = 150 }
-- Espejo VIP: pruebas guantes, auras y festejos de la tienda en tu personaje; se quita solo al salir o a los Seconds.
M.VIPMirror = { Seconds = 60, Kinds = { "Guante", "Aura", "Festejo" } }

---------------------------------------------------------------- pase de temporada
-- 30 niveles; XP por pelear, ganar, entrenar y misiones diarias. Camino gratis para todos y premium con el pase.
-- Starts/Ends en segundos UTC. Temporada 1: 18 dic 2026 00:00 UTC → 22 ene 2027 00:00 UTC (5 semanas).
M.Season = {
	Id = "T1", Name = "TEMPORADA 1", Theme = "FURIA ESMERALDA",
	Starts = 1797552000, Ends = 1800576000,
	Levels = 30, XPPerLevel = 200,
	XP = { Pelea = 20, Victoria = 15 }, -- peleas de al menos Coins.MinFightSeconds (2026-12-21: ya no hay XP por entrenar)
	BoostMultiplier = 2, -- x2 XP del pase (producto EntrenoX2): toda la XP mientras dura, misiones incluidas
	-- Recompensas por nivel. Monedas = n; Caja = "basica"; Item = { Kind, Id }.
	Free = {
		[2] = { Monedas = 100 }, [4] = { Monedas = 150 }, [6] = { Monedas = 200 }, [8] = { Caja = "basica" },
		[10] = { Monedas = 250 }, [12] = { Monedas = 150 }, [14] = { Monedas = 200 }, [16] = { Caja = "basica" },
		[18] = { Monedas = 250 }, [20] = { Monedas = 300 }, [22] = { Monedas = 200 }, [24] = { Caja = "basica" },
		[25] = { Item = { "Festejo", "shuffle" } }, [26] = { Monedas = 250 }, [28] = { Monedas = 300 }, [30] = { Monedas = 500 },
	},
	Premium = {},
	FreeBonus = { [5] = { Item = { "Festejo", "puno_arriba" } }, [15] = { Item = { "Remate", "rayo" } } },
	FreeCoins = 75,
	TitleRefund = 300,
	PremiumItems = {
		[2] = { Caja = "basica" }, [4] = { Item = { "Festejo", "musculo" } },
		[6] = { Item = { "Aura", "chispa" } }, [8] = { Titulo = true },
		[12] = { Caja = "basica" }, [14] = { Item = { "Remate", "sakura" } },
		[16] = { Item = { "Festejo", "patada" } }, [18] = { Caja = "basica" },
		[22] = { Item = { "Remate", "tormenta" } }, [24] = { Item = { "Festejo", "baile" } },
		[26] = { Caja = "basica" }, [28] = { Item = { "Remate", "sol_rojo" } },
		[10] = { Item = { "Entrada", "trueno_jade" } },
		[20] = { Item = { "Aura", "furia_jade" } },
		[30] = { Item = { "Guante", "jade_t1" } },
	},
	PremiumCoins = 120,
	-- Si las cajas pagadas están prohibidas en tu país (PolicyService), la caja del camino gratis se da en monedas.
	CrateCoins = 600,
}
for level = 1, M.Season.Levels do
	M.Season.Free[level] = M.Season.Free[level] or M.Season.FreeBonus[level] or { Monedas = M.Season.FreeCoins }
	M.Season.Premium[level] = M.Season.PremiumItems[level] or { Monedas = M.Season.PremiumCoins }
end

-- Misiones diarias: 3 al día (las mismas para todos ese día UTC; se renuevan a las 00:00 UTC).
M.Missions = {
	{ Id = "pelea", Text = "Termina %d peleas", Goal = 3, XP = 60, Key = "Pelea" },
	{ Id = "gana", Text = "Gana %d peleas", Goal = 2, XP = 80, Key = "Victoria" },
	{ Id = "golpes", Text = "Conecta %d golpes en el ring", Goal = 50, XP = 60, Key = "Golpe" },
	-- 2026-12-21: «Sube 3 puntos de stats» se cambió por una racha (victorias seguidas, contra quien sea; Max = cuenta
	-- la mejor racha del día, no se suma).
	{ Id = "racha", Text = "Haz una racha de %d victorias", Goal = 3, XP = 80, Key = "Racha", Max = true },
	{ Id = "esquiva", Text = "Esquiva %d golpes en el ring", Goal = 10, XP = 60, Key = "Esquive" },
}
M.MissionsPerDay = 3

-- Misiones de un día (número de día UTC): siempre la misma selección para ese día.
function M.MissionsOf(day)
	local rng = Random.new(day * 7919 + 17)
	local pool = {}
	for i = 1, #M.Missions do pool[i] = i end
	local out = {}
	for _ = 1, M.MissionsPerDay do
		table.insert(out, table.remove(pool, rng:NextInteger(1, #pool)))
	end
	return out
end

function M.SeasonActive(now)
	now = now or os.time()
	return now >= M.Season.Starts and now < M.Season.Ends
end

function M.LevelOf(xp)
	return math.clamp(math.floor((xp or 0) / M.Season.XPPerLevel), 0, M.Season.Levels)
end

return M
