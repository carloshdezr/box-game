-- Modo torneo (2026-12-21): por ahora solo el portal apagado al fondo de la zona de box y el aviso «Los torneos llegan
-- pronto». Cuando existan torneos: poner Activo = true y conectar Torneo.Entrar en TorneoPortal (servidor).
return {
	Activo = false,
	Aviso = "Los torneos llegan pronto",
	Portal = {
		Position = Vector3.new(0, 20.5, -121), -- centro del piso del portal (fondo del pasillo de la zona de box)
		Width = 14, -- entre pilares
		PillarHeight = 11,
		PromptDistance = 14,
	},
}
