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
		-- Golpes fuertes (anime): el torso se dobla hacia adelante (TorsoPitch negativo) y la cabeza se va atrás.
		Pesado = { TorsoPitch = -26, NeckPitch = 26, Yaw = 18, HoldSeconds = 0.12, ReturnSeconds = 0.5 },
		Contra = { TorsoPitch = -32, NeckPitch = 32, Yaw = 22, HoldSeconds = 0.14, ReturnSeconds = 0.55 },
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
		GolpeFuerte = { Saturation = 0.08, Contrast = 0.14, Brightness = 0.03, Vignette = 0.12, Flash = 0.22, FlashColor = Color3.fromRGB(255, 236, 190), In = 0.03, Hold = 0.06, Out = 0.22, Fov = 6 }, -- acercamiento rápido estilo anime
		-- Golpe fuerte que recibes: orillas rojizas y un poco de gris.
		RecibidoFuerte = { Saturation = -0.3, Contrast = 0.12, Brightness = -0.02, Vignette = 0.45, VignetteColor = Color3.fromRGB(110, 10, 10), Flash = 0.15, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.01, Hold = 0.06, Out = 0.3, Fov = -2 },
		-- Sin aire (ruptura de stamina): gris y orillas oscuras mientras dura el mareo (además del desenfoque).
		SinAire = { Saturation = -0.55, Contrast = 0.05, Brightness = -0.04, Vignette = 0.6, In = 0.1, Hold = 0.6, Out = 1.6, Fov = 0 },
		-- KO (con el remate): destello, gris fuerte y contraste mientras va la cámara lenta.
		KO = { Saturation = -0.85, Contrast = 0.3, Brightness = 0.02, Vignette = 0.5, Tint = Color3.fromRGB(236, 244, 255), Flash = 0.5, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.01, Hold = 0.5, Out = 0.6, Fov = 0 },
		MobileScale = 0.8, -- en celular los efectos son un poco más suaves (menos mareo)
	},
	-- Personaje estilo anime (2026-12-10): contorno negro tipo cel-shading con un Highlight solo de contorno
	-- (CelShade.client.lua). Roblox dibuja como máximo 31 Highlights a la vez por pantalla, así que solo llevan
	-- contorno los MaxOutlines boxeadores más cercanos a la cámara dentro de MaxDistance (celular: MobileMax).
	-- Fill: relleno muy tenue del color FillColor que aplana un poco los tonos (1 = sin relleno).
	Toon = {
		Enabled = true,
		OutlineColor = Color3.fromRGB(16, 12, 12),
		OutlineTransparency = 0,
		FillColor = Color3.fromRGB(255, 236, 214), FillTransparency = 0.9,
		MaxOutlines = 10, MobileMax = 5, MaxDistance = 70,
		RefreshSeconds = 0.25,
	},
	-- Peleas estilo anime (2026-12-10). Intensity multiplica tamaños, cantidades y duración (0 = apagado).
	-- En celular se multiplica además por MobileScale. Solo visual.
	Anime = {
		Intensity = 1,
		MobileScale = 0.6,
		-- Qué golpes conectados llevan efecto grande (clases de Config/Combat → Impact).
		Strong = { Pesado = true, Contra = true },
		-- Líneas de velocidad radiales en tu pantalla (golpe fuerte y contragolpe que das o recibes).
		SpeedLines = { Count = 30, Seconds = 0.28, Color = Color3.fromRGB(255, 255, 255), Thickness = 9, Inner = 0.2 }, -- Thickness en px a 1080p (escala con la pantalla),
		-- «Impact frame»: 2 cuadros en blanco y negro de alto contraste (uno quemado en blanco, otro oscuro) al conectar
		-- pesados, contragolpes y el KO. Roblox no puede invertir colores; se aproxima con ColorCorrection.
		ImpactFrame = { Seconds = 0.07, Contrast = 2.5, BrightLift = 0.35, DarkDrop = -0.3 },
		-- Acercamiento de cámara en el KO (grados de FOV). El de golpes fuertes es Screen.GolpeFuerte.Fov.
		Zoom = { KO = 10 },
		-- Onda de choque y chispas de caricatura (formas planas con contorno, en el punto de impacto). Studs.
		Shockwave = { Size = { Ligero = 1.6, Pesado = 4.2, Contra = 5, Bloqueado = 1.4 }, Seconds = 0.3, Stroke = 8 },
		Sparks = { Count = { Ligero = 4, Pesado = 8, Contra = 10, Bloqueado = 3 }, Length = 1.4, Seconds = 0.22,
			Colors = { Ligero = Color3.fromRGB(255, 244, 200), Pesado = Color3.fromRGB(255, 196, 60), Contra = Color3.fromRGB(255, 232, 90), Bloqueado = Color3.fromRGB(170, 215, 255) } },
		-- Onomatopeyas con rebote. Chance = probabilidad por golpe; Size en studs.
		Words = {
			Ligero = { Chance = 0.3, Size = 2.2, List = { "¡PAF!", "¡TAP!", "¡PUM!" }, Color = Color3.fromRGB(255, 255, 255) },
			Pesado = { Chance = 1, Size = 4, List = { "¡BAM!", "¡POW!" }, Color = Color3.fromRGB(255, 205, 50) },
			Contra = { Chance = 1, Size = 4.6, List = { "¡CRACK!", "¡POW!" }, Color = Color3.fromRGB(255, 120, 40) },
			Bloqueado = { Chance = 0.25, Size = 2, List = { "¡TUNK!" }, Color = Color3.fromRGB(170, 215, 255) },
			KO = { Chance = 1, Size = 6, List = { "¡K.O.!" }, Color = Color3.fromRGB(255, 70, 50) },
			Seconds = 0.75,
		},
	},
}
