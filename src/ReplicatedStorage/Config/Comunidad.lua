-- Premios de comunidad (2027-01-02, pedido de Carlos). Cumple las reglas de Roblox: nada de premios por dar like o
-- favorito (solo un recordatorio amable, sin premio).
-- Lo usan ComunidadService (servidor: valida y entrega) y Comunidad.client (botón GRUPO, códigos y recordatorio).
return {
	GroupId = 0, -- ID del grupo de Roblox de Jab Legends. Con 0 el botón GRUPO no aparece y nada se rompe.

	-- Premio por unirse al grupo: la caja se entrega UNA sola vez (queda guardado en sus datos); el título y el +10 %
	-- de monedas duran mientras siga en el grupo (se revisa al entrar al juego y al tocar «YA ME UNÍ»).
	Group = {
		Crate = "campeon", -- Caja Campeón (Config/Cosmetics → Crates). Donde las cajas pagadas están prohibidas
		-- (PolicyService), en su lugar se dan las monedas de Config/Monetizacion → Season.CrateCoins (600), como en el pase.
		Title = "Miembro del Club",
		CoinBonus = 0.10, -- +10 % de monedas; con x2 no se suma por encima del tope (Monetizacion.CoinMultiplier)
		CheckCooldownSeconds = 8, -- entre toques de «YA ME UNÍ»
		Texts = {
			Button = "GRUPO",
			Title = "GRUPO DE JAB LEGENDS",
			Offer = "Únete al grupo de Jab Legends y recibe:",
			Perks = { "1 Caja Campeón", "Título «Miembro del Club»", "+10 % de monedas" },
			Check = "YA ME UNÍ",
			NotYet = "Todavía no estás en el grupo. Búscalo en la página del juego y vuelve a tocar «YA ME UNÍ».",
			Done = "¡Gracias por unirte! Ya tienes tu premio",
			Already = "Ya eres miembro: tu título y el +10 % están activos",
			Fail = "No se pudo revisar, intenta en un momento",
		},
	},

	-- Códigos: la lista está en Config/Codigos.lua.
	Codes = {
		MaxLength = 24,
		TriesPerMinute = 5, -- intentos por minuto (buenos o malos)
		FailsPerSession = 15, -- después de tantos códigos malos en una sesión ya no se revisan más
		Texts = {
			Button = "CÓDIGOS",
			Title = "CÓDIGOS",
			Hint = "Escribe un código",
			Redeem = "CANJEAR",
			Ok = "¡Código canjeado!",
			Bad = "Ese código no existe",
			Used = "Ya usaste ese código",
			Expired = "Ese código ya venció",
			Wait = "Espera un momento antes de probar otro",
			Blocked = "Demasiados intentos. Prueba en tu próxima visita",
		},
	},

	-- Recordatorio de like, SIN premio: después de ganar, una vez por sesión y solo desde la 3.ª pelea de la sesión.
	LikeReminder = {
		FromFight = 3,
		Seconds = 6,
		Text = "¿Te está gustando Jab Legends? ¡Dale 👍 en la página del juego!",
	},
}
