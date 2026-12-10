-- Sensación de pelea estilo UBG (2026-12-09), medida cuadro a cuadro en videos (docs/ANALISIS_UBG.md).
-- Solo visual y solo en el cliente: no cambia daño, energía, alcance ni cuándo pega cada golpe
-- (el impacto sigue siendo el que manda el servidor). Ángulos en grados, distancias en studs, tiempos en segundos.
return {
	-- Ritmo de la animación del golpe: la preparación se queda más tiempo atrás (anticipación) y suelta
	-- el golpe de golpe justo antes del impacto; el regreso sale rápido y frena al final.
	PunchTiming = {
		WindupExponent = 1.7, -- >1: lento al principio, latigazo al final (UBG: ~8 cuadros atrás y 2-3 de golpe)
		RecoverExponent = 2.2, -- >1: el brazo regresa rápido y frena al llegar a la guardia
	},
	-- Exageración encima de las animaciones (giro de cadera y torso, estirar el hombro, cabeza).
	-- Curva: el cuerpo se carga hacia atrás (Coil) durante la preparación, gira de golpe al impacto,
	-- se queda HoldSeconds y regresa en ReturnSeconds.
	Punch = {
		AnticipationFraction = 0.55, -- parte de la preparación en la que el cuerpo se carga hacia atrás
		Coil = 0.35, -- cuánto se carga hacia atrás (fracción del giro)
		HoldSeconds = 0.05, -- se queda estirado tras el impacto (UBG: 2 cuadros)
		ReturnSeconds = 0.16, -- regreso a la guardia (UBG: ~5 cuadros)
		HeadCounter = 0.45, -- la cabeza gira al revés esa fracción para seguir mirando al rival
		-- Hand: lado del golpe. TorsoYaw/HipYaw: giro de torso y cadera. Reach: el hombro se estira hacia adelante.
		-- Pitch: inclinación del torso (negativo = hacia adelante). Lift: el hombro sube (uppercut).
		Moves = {
			Jab = { Hand = "Left", TorsoYaw = 14, HipYaw = 6, Reach = 0.3, Pitch = -4, Lift = 0 },
			Recto = { Hand = "Right", TorsoYaw = 26, HipYaw = 14, Reach = 0.42, Pitch = -6, Lift = 0 },
			Gancho = { Hand = "Left", TorsoYaw = 34, HipYaw = 16, Reach = 0.12, Pitch = -4, Lift = 0.05 },
			Uppercut = { Hand = "Right", TorsoYaw = 18, HipYaw = 10, Reach = 0.15, Pitch = 12, Lift = 0.3 },
			Pesado = { Hand = "Right", TorsoYaw = 40, HipYaw = 22, Reach = 0.5, Pitch = -8, Lift = 0 },
			-- Contragolpe de lado: desde la inclinación del esquive, agachado y ladeado (gancho al cuerpo).
			-- Roll: ladeo del torso; Drop: el cuerpo baja (studs).
			ContraIzq = { Hand = "Left", TorsoYaw = 36, HipYaw = 18, Reach = 0.2, Pitch = -16, Lift = 0, Roll = 14, Drop = 0.35 },
			ContraDer = { Hand = "Right", TorsoYaw = 36, HipYaw = 18, Reach = 0.2, Pitch = -16, Lift = 0, Roll = -14, Drop = 0.35 },
		},
	},
	-- Reacción del que recibe (encima de la animación de golpe recibido): la cabeza y el torso se van hacia atrás
	-- en SnapSeconds y regresan en ReturnSeconds.
	React = {
		SnapSeconds = 0.035,
		Ligero = { TorsoPitch = 10, NeckPitch = 18, Yaw = 8, HoldSeconds = 0.04, ReturnSeconds = 0.24 },
		Pesado = { TorsoPitch = 20, NeckPitch = 30, Yaw = 14, HoldSeconds = 0.08, ReturnSeconds = 0.42 },
		Contra = { TorsoPitch = 24, NeckPitch = 34, Yaw = 18, HoldSeconds = 0.1, ReturnSeconds = 0.5 },
		Bloqueado = { TorsoPitch = 6, NeckPitch = 4, Yaw = 3, HoldSeconds = 0.02, ReturnSeconds = 0.14 },
	},
	-- Esquives: inclinación extra del cuerpo (pico al 40 % del esquive). La duración es la de Config/Combat → Dodge.
	Dodge = {
		PeakFraction = 0.4,
		EsquiveIzq = { Roll = 16, Pitch = -6 },
		EsquiveDer = { Roll = -16, Pitch = -6 },
		EsquiveAtras = { Roll = 0, Pitch = 18 },
		EsquiveAbajo = { Roll = 0, Pitch = -24 },
	},
	-- Estelas de color en el guante que pega (Trail). Se encienden poco antes del impacto y se apagan poco después.
	Trail = {
		LeadSeconds = 0.12, -- antes del impacto (como máximo el 60 % de la preparación)
		TailSeconds = 0.08, -- después del impacto
		Lifetime = 0.14,
		Width = 0.55, -- separación de los dos puntos de la estela (studs)
		Colors = {
			Ligero = Color3.fromRGB(255, 244, 214), -- jab, recto, gancho: estela blanca cálida
			Pesado = Color3.fromRGB(255, 160, 70), -- uppercut y pesado: naranja
			Contra = Color3.fromRGB(255, 210, 80), -- ventana de contragolpe abierta: dorada
		},
		StartTransparency = 0.15,
		LightEmission = 0.8,
	},
	-- Cámara lenta al evitar un golpe (solo visual y solo en tu pantalla: las animaciones de los peleadores van
	-- más lentas; el servidor y el otro jugador siguen a velocidad normal). Tu ventana de contragolpe ya está abierta.
	Evade = { SlowSeconds = 0.4, SlowSpeed = 0.25 },
	-- Efectos de pantalla (solo el jugador local). Saturation/Contrast/Brightness se suman al ColorCorrection normal.
	-- In: entrada, Hold: se queda, Out: regreso suave. Vignette: oscurece las orillas (0 a 1).
	-- Tint: color que compensa el tinte cálido normal (para que el gris sea gris y no sepia).
	-- Flash: destello de color (0 a 1). Fov: grados que la cámara se cierra (positivo = acerca).
	Screen = {
		-- Esquive que evita un golpe real (2026-12-10): gris de golpe con viñeta mientras dura la cámara lenta y vuelve
		-- suave. Esquivar al aire no tiene efecto. Solo en la pantalla de quien esquiva (en PvP no frena al otro).
		Evade = { Saturation = -0.92, Contrast = 0.22, Brightness = 0.04, Vignette = 0.5, Tint = Color3.fromRGB(236, 244, 255), In = 0.02, Hold = 0.26, Out = 0.16, Fov = 2.5 },
		-- Golpe fuerte que das (uppercut, pesado, contragolpe): destello y la cámara se acerca un instante.
		GolpeFuerte = { Saturation = 0.08, Contrast = 0.14, Brightness = 0.03, Vignette = 0.12, Flash = 0.22, FlashColor = Color3.fromRGB(255, 236, 190), In = 0.01, Hold = 0.04, Out = 0.18, Fov = 3.5 },
		-- Golpe fuerte que recibes: orillas rojizas y un poco de gris.
		RecibidoFuerte = { Saturation = -0.3, Contrast = 0.12, Brightness = -0.02, Vignette = 0.45, VignetteColor = Color3.fromRGB(110, 10, 10), Flash = 0.15, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.01, Hold = 0.06, Out = 0.3, Fov = -2 },
		-- Sin aire (ruptura de stamina): gris y orillas oscuras mientras dura el mareo (además del desenfoque).
		SinAire = { Saturation = -0.55, Contrast = 0.05, Brightness = -0.04, Vignette = 0.6, In = 0.1, Hold = 0.6, Out = 1.6, Fov = 0 },
		-- KO (con el remate): destello, gris fuerte y contraste mientras va la cámara lenta.
		KO = { Saturation = -0.85, Contrast = 0.3, Brightness = 0.02, Vignette = 0.5, Tint = Color3.fromRGB(236, 244, 255), Flash = 0.5, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.01, Hold = 0.5, Out = 0.6, Fov = 0 },
		MobileScale = 0.8, -- en celular los efectos son un poco más suaves (menos mareo)
	},
}
