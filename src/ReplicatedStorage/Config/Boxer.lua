return {
	RespawnSeconds = 3,
	WalkSpeed = 16,
	-- Duración base de cada golpe con Velocidad 1; Config/Combat la acorta según Velocidad.
	PunchSeconds = { Jab = 0.4, Gancho = 0.52, Uppercut = 0.62 },
	-- Momento del impacto dentro del golpe (coincide con el cuadro "Impacto").
	ImpactFraction = { Jab = 0.34, Gancho = 0.44, Uppercut = 0.48 },
	AnimationSeconds = { Guardia = 1.2, Correr = 0.65, Cansado = 2, Bloqueo = 1.4, Esquive = 0.24 },
	-- Animaciones que se reproducen una vez (las demás son poses en bucle).
	OneShot = { Jab = true, Gancho = true, Uppercut = true, Esquive = true },
	AppearanceRetrySeconds = 2,
	AnimationFadeSeconds = 0.08,
	AnimationIds = { Guardia = 0, Jab = 0, Gancho = 0, Uppercut = 0, Correr = 0, Cansado = 0, Bloqueo = 0, Esquive = 0 },
}
