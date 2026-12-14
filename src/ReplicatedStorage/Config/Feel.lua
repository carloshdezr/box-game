-- Sensación de pelea estilo UBG (2026-12-09), medida cuadro a cuadro en videos (docs/ANALISIS_UBG.md).
-- Solo visual y solo en el cliente: no cambia daño, energía, alcance ni cuándo pega cada golpe
-- (el impacto sigue siendo el que manda el servidor). Ángulos en grados, distancias en studs, tiempos en segundos.
return {
	-- Ritmo de la animación del golpe: la preparación se queda más tiempo atrás (anticipación) y suelta
	-- el golpe de golpe justo antes del impacto; el regreso sale rápido y frena al final.
	PunchTiming = {
		WindupExponent = 2.05, -- >1: lento al principio, latigazo al final (UBG: ~8 cuadros atrás y 2-3 de golpe)
		RecoverExponent = 2.35, -- >1: el brazo regresa rápido y frena al llegar a la guardia
	},
	-- Exageración encima de las animaciones (giro de cadera y torso, estirar el hombro, cabeza).
	-- Curva: el cuerpo se carga hacia atrás (Coil) durante la preparación, gira de golpe al impacto,
	-- se queda HoldSeconds y regresa en ReturnSeconds.
	Punch = {
		AnticipationFraction = 0.60, -- parte de la preparación en la que el cuerpo se carga hacia atrás
		Coil = 0.56, -- cuánto se carga hacia atrás (fracción del giro)
		HoldSeconds = 0.05, -- se queda estirado tras el impacto (UBG: 2 cuadros)
		ReturnSeconds = 0.19, -- regreso a la guardia (UBG: ~5 cuadros)
		HipLeadSeconds = 0.018,
        Overshoot = 0.10, OvershootSeconds = 0.035,
        HeadCounter = 0.45, -- la cabeza gira al revés esa fracción para seguir mirando al rival
		-- Hand: lado del golpe. TorsoYaw/HipYaw: giro de torso y cadera. Reach: el hombro se estira hacia adelante.
		-- Pitch: inclinación del torso (negativo = hacia adelante). Lift: el hombro sube (uppercut).
		Moves = {
			Jab = { Hand = "Left", TorsoYaw = 21, HipYaw = 10, Reach = 0.3, Pitch = -4, Lift = 0 },
			Recto = { Hand = "Right", TorsoYaw = 26, HipYaw = 14, Reach = 0.42, Pitch = -6, Lift = 0 },
			Gancho = { Hand = "Left", TorsoYaw = 38, HipYaw = 20, Reach = 0.12, Pitch = -4, Lift = 0.05 },
			Uppercut = { Hand = "Right", TorsoYaw = 18, HipYaw = 10, Reach = 0.15, Pitch = 12, Lift = 0.3 },
			Pesado = { Hand = "Right", TorsoYaw = 50, HipYaw = 28, Reach = 0.5, Pitch = -8, Lift = 0 },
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
		Ligero = { TorsoPitch = 13, NeckPitch = 22, Yaw = 8, HoldSeconds = 0.04, ReturnSeconds = 0.24 },
		-- Golpes fuertes (anime): el torso se dobla hacia adelante (TorsoPitch negativo) y la cabeza se va atrás.
		Pesado = { TorsoPitch = -30, NeckPitch = 29, Yaw = 18, HoldSeconds = 0.12, ReturnSeconds = 0.5 },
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
		Lifetime = 0.11,
		Width = 0.65, -- separación de los dos puntos de la estela (studs)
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
		GolpeFuerte = { Saturation = 0.08, Contrast = 0.14, Brightness = 0.03, Vignette = 0.12, Flash = 0.22, FlashColor = Color3.fromRGB(255, 236, 190), In = 0.025, Hold = 0.055, Out = 0.22, Fov = 6, CameraRoll = 2.2, CameraPitch = -1.1 }, -- acercamiento rápido estilo anime
		-- Golpe fuerte que recibes: orillas rojizas y un poco de gris.
		RecibidoFuerte = { Saturation = -0.3, Contrast = 0.12, Brightness = -0.02, Vignette = 0.45, VignetteColor = Color3.fromRGB(110, 10, 10), Flash = 0.15, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.01, Hold = 0.06, Out = 0.3, Fov = -2 },
		-- Sin aire (ruptura de stamina): gris y orillas oscuras mientras dura el mareo (además del desenfoque).
		SinAire = { Saturation = -0.55, Contrast = 0.05, Brightness = -0.04, Vignette = 0.6, In = 0.1, Hold = 0.6, Out = 1.6, Fov = 0 },
		-- KO (con el remate): destello, gris fuerte y contraste mientras va la cámara lenta.
		KO = { Saturation = -0.85, Contrast = 0.3, Brightness = 0.02, Vignette = 0.5, Tint = Color3.fromRGB(236, 244, 255), Flash = 0.5, FlashColor = Color3.fromRGB(255, 255, 255), In = 0.02, Hold = 0.35, Out = 0.5, Fov = 0, CameraRoll = 4, CameraPitch = -2.5 },
		MobileScale = 0.8, -- en celular los efectos son un poco más suaves (menos mareo)
	},
	-- Personaje estilo anime (2026-12-10): contorno negro tipo cel-shading con un Highlight solo de contorno
	-- (CelShade.client.lua). Roblox dibuja como máximo 31 Highlights a la vez por pantalla, así que solo llevan
	-- contorno los MaxOutlines boxeadores más cercanos a la cámara dentro de MaxDistance (celular: MobileMax).
	-- Fill: relleno muy tenue del color FillColor que aplana un poco los tonos (1 = sin relleno).
	Toon = {
		Enabled = true,
		-- Negro puro (2026-12-10, personaje C): el grosor del Highlight no se puede cambiar en Roblox.
		OutlineColor = Color3.fromRGB(0, 0, 0),
		OutlineTransparency = 0,
		FillColor = Color3.fromRGB(255, 255, 255), FillTransparency = 1,
		MaxOutlines = 12, MobileMax = 5, MaxDistance = 90,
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
		ImpactFrame = { Seconds = 0.034, Contrast = 1.8, BrightLift = 0.20, DarkDrop = -0.18 },
		-- Acercamiento de cámara en el KO (grados de FOV). El de golpes fuertes es Screen.GolpeFuerte.Fov.
		Zoom = { KO = 10 },
		-- Onda de choque y chispas de caricatura (formas planas con contorno, en el punto de impacto). Studs.
		Shockwave = { Size = { Ligero = 1.6, Pesado = 4.2, Contra = 5, Bloqueado = 1.4 }, Seconds = 0.3, Stroke = 8 },
		Sparks = { Count = { Ligero = 4, Pesado = 8, Contra = 10, Bloqueado = 3 }, Length = 1.4, Seconds = 0.22,
			Colors = { Ligero = Color3.fromRGB(255, 244, 200), Pesado = Color3.fromRGB(255, 196, 60), Contra = Color3.fromRGB(255, 232, 90), Bloqueado = Color3.fromRGB(170, 215, 255) } },
		-- Sin onomatopeyas (¡BAM!, ¡POW!...): las quitó el dueño (2026-12-10).
		-- Efectos dibujados a mano por código (tools/vfx/flipbooks.py, 2026-12-14): hojas 4x4 en blanco con contorno
		-- oscuro que se tiñen con Color. Size en studs (lado del cuadro), Life en segundos (dura toda la hoja).
		-- Sin LightEmission: color sólido, no lechoso. Centros huecos para no tapar a los boxeadores.
		Flipbook = {
			Textures = {
				Impacto = "rbxassetid://87030245759735", Onda = "rbxassetid://114360791391636",
				Smear = "rbxassetid://120161521505651", Chispas = "rbxassetid://121149737355523", KO = "rbxassetid://93255438612037",
			},
			MinScale = 0.8, -- en celular el tamaño no baja de esto (MobileScale baja las demás cosas)
			ZOffset = 1.5, -- hacia la cámara: que el cuerpo no tape el efecto
			-- Por clase: lista de { hoja, tamaño, vida, color ("Clase" = color del golpe, "Guante" = color del guante del que pega), retraso }
			Hit = {
				Ligero = { { "Impacto", 2.2, 0.18, "Clase" }, { "Chispas", 2.2, 0.22, "Clase" } },
				Pesado = { { "Impacto", 3.8, 0.28, "Clase" }, { "Onda", 4.2, 0.34, "Guante" }, { "Chispas", 3.8, 0.32, "Clase" } },
				Contra = { { "Impacto", 4.4, 0.3, "Clase" }, { "Onda", 4.6, 0.34, "Guante" }, { "Onda", 6.2, 0.4, "Clase", 0.06 }, { "Chispas", 4.6, 0.34, "Clase" } },
				Bloqueado = { { "Onda", 2.4, 0.22, "Clase" }, { "Chispas", 2, 0.2, "Clase" } },
			},
			KO = { { "KO", 5.5, 0.5, "Clase" }, { "Impacto", 4.6, 0.34, "Guante" }, { "Onda", 7, 0.46, "Guante", 0.05 }, { "Chispas", 5.5, 0.44, "Clase" } },
			-- Corte de aire al lanzar el golpe (sale con el silbido): solo pesados y contragolpes, para que destaquen.
			Smear = { Pesado = { 3, 0.18 }, Contra = { 3.5, 0.2 } }, -- { tamaño, vida }
			ClassColors = { Ligero = Color3.fromRGB(255, 246, 214), Pesado = Color3.fromRGB(255, 176, 64), Contra = Color3.fromRGB(255, 228, 80), Bloqueado = Color3.fromRGB(170, 215, 255) },
		},
	},
}
