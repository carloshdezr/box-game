return {
	RespawnSeconds = 3,
	WalkSpeed = 16,
	-- Duración base de cada golpe con Velocidad 1; Config/Combat la acorta según Velocidad.
	PunchSeconds = { Jab = 0.4, Gancho = 0.52, Uppercut = 0.62 },
	-- Momento del impacto dentro del golpe (coincide con el cuadro "Impacto").
	ImpactFraction = { Jab = 0.32, Gancho = 0.4, Uppercut = 0.45 },
	AnimationSeconds = { Guardia = 1.2, Parado = 2.4, SubirGuardia = 0.45, BajarGuardia = 0.4, Correr = 0.65, Cansado = 2, Bloqueo = 1.4, Tambaleo = 0.75, Tropiezo = 1.3,
		BancaPose = 1.6, Banca = 1, BancaFallo = 1.1, MancuernasPose = 1.6, Mancuernas = 1, MancuernasFallo = 1,
		CuerdaPose = 1.6, Salto = 0.32, TropiezoCuerda = 1,
		EsquiveIzq = 0.3, EsquiveDer = 0.3, EsquiveAtras = 0.3, EsquiveAbajo = 0.3 },
	-- Animaciones que se reproducen una vez (las demás son poses en bucle).
	OneShot = { SubirGuardia = true, BajarGuardia = true, Jab = true, Gancho = true, Uppercut = true, Tropiezo = true,
		Banca = true, BancaFallo = true, Mancuernas = true, MancuernasFallo = true, Salto = true, TropiezoCuerda = true,
		EsquiveIzq = true, EsquiveDer = true, EsquiveAtras = true, EsquiveAbajo = true },
	AppearanceRetrySeconds = 2,
	AnimationFadeSeconds = 0.08,
	GuardBlendSeconds = 0.4, -- mezcla entre Parado y Guardia al entrar/salir de la zona de box
	AnimationIds = { Guardia = 0, Parado = 0, SubirGuardia = 0, BajarGuardia = 0, Jab = 0, Gancho = 0, Uppercut = 0, Correr = 0, Cansado = 0, Bloqueo = 0, Tambaleo = 0, Tropiezo = 0,
		BancaPose = 0, Banca = 0, BancaFallo = 0, MancuernasPose = 0, Mancuernas = 0, MancuernasFallo = 0,
		CuerdaPose = 0, Salto = 0, TropiezoCuerda = 0,
		EsquiveIzq = 0, EsquiveDer = 0, EsquiveAtras = 0, EsquiveAbajo = 0 },
}
