return {
	RespawnSeconds = 3,
	WalkSpeed = 16,
	-- Duración base de cada golpe con Velocidad 1; Config/Combat la acorta según Velocidad.
	PunchSeconds = { Jab = 0.4, Gancho = 0.52, Uppercut = 0.62 },
	-- Momento del impacto dentro del golpe (coincide con el cuadro "Impacto").
	ImpactFraction = { Jab = 0.32, Gancho = 0.4, Uppercut = 0.45 },
	AnimationSeconds = { Guardia = 1.2, Correr = 0.65, Cansado = 2, Bloqueo = 1.4, Tambaleo = 0.75, Tropiezo = 1.3,
		EsquiveIzq = 0.3, EsquiveDer = 0.3, EsquiveAtras = 0.3, EsquiveAbajo = 0.3 },
	-- Animaciones que se reproducen una vez (las demás son poses en bucle).
	OneShot = { Jab = true, Gancho = true, Uppercut = true, Tropiezo = true,
		EsquiveIzq = true, EsquiveDer = true, EsquiveAtras = true, EsquiveAbajo = true },
	AppearanceRetrySeconds = 2,
	AnimationFadeSeconds = 0.08,
	AnimationIds = { Guardia = 0, Jab = 0, Gancho = 0, Uppercut = 0, Correr = 0, Cansado = 0, Bloqueo = 0, Tambaleo = 0, Tropiezo = 0,
		EsquiveIzq = 0, EsquiveDer = 0, EsquiveAtras = 0, EsquiveAbajo = 0 },
}
