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
		Width = 0.8, -- separación de los dos puntos de la estela (studs)
		-- v3 (2026-12-14, anime de pelea): estela blanca con franjas duras (textura dibujada por código), sin brillo.
		Texture = "rbxassetid://108541263391540",
		Colors = {
			Ligero = Color3.fromRGB(245, 246, 250),
			Pesado = Color3.fromRGB(255, 255, 255),
			Contra = Color3.fromRGB(255, 255, 255),
		},
		StartTransparency = 0,
		LightEmission = 0,
	},
	-- Smear del brazo (2026-12-14): copias fantasma blancas del brazo que golpea en el último tramo antes del impacto
	-- (bordes duros: son las mismas piezas del brazo, sin textura). Ghosts = cuántas copias; Window = segundos antes
	-- del impacto en que salen; Life = lo que dura cada copia; Stretch = cuánto se estira el guante fantasma hacia atrás.
	Smear = {
		Ligero = { Ghosts = 2 }, Pesado = { Ghosts = 4 }, Contra = { Ghosts = 4 },
		Window = 0.1, Life = 0.1, Transparency = 0.3, Color = Color3.fromRGB(255, 255, 255), MaxDistance = 45,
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
		-- «Impact frame»: 2 cuadros en blanco y negro de alto contraste (uno quemado en blanco, otro oscuro) al conectar
		-- pesados, contragolpes y el KO. Roblox no puede invertir colores; se aproxima con ColorCorrection.
		-- Líneas de velocidad en pantalla v3 (2026-12-14): agujas filosas (blancas con contorno negro; en el KO también
		-- negras) que salen del punto de impacto hacia las orillas y llenan el fondo; se redibujan cada Jitter segundos.
		-- Inner = hueco libre alrededor del impacto (fracción de la diagonal); Black = parte de agujas negras;
		-- Width = grosor de la base en px a 1080p.
		ScreenLines = {
			Texture = "rbxassetid://86285294702153",
			Pesado = { Count = 34, Seconds = 0.18, Inner = 0.2, Black = 0, Width = 22 },
			Contra = { Count = 46, Seconds = 0.22, Inner = 0.18, Black = 0.15, Width = 26 },
			KO = { Count = 72, Seconds = 0.3, Inner = 0.14, Black = 0.35, Width = 32 },
			Jitter = 0.034,
		},
		ImpactFrame = { Seconds = 0.034, Contrast = 1.8, BrightLift = 0.20, DarkDrop = -0.18 },
		-- Acercamiento de cámara en el KO (grados de FOV). El de golpes fuertes es Screen.GolpeFuerte.Fov.
		Zoom = { KO = 10 },
		-- Sin onomatopeyas (¡BAM!, ¡POW!...): las quitó el dueño (2026-12-10).
		-- Efectos de anime de pelea dibujados por código (tools/vfx/flipbooks.py v2, 2026-12-14; FlipFX.lua): bordes duros,
		-- formas delgadas y puntiagudas en gris y blanco, pocos cuadros. { tamaño (studs), vida (s), retraso (s) }.
		-- Los impactos no se tiñen (gris/blanco); el color del guante solo va en los efectos de guante y aura.
		Flipbook = {
			Textures = {
				lineas = "rbxassetid://99790443315166", impacto = "rbxassetid://107598210270180",
				onda = "rbxassetid://72424034883455", chispas = "rbxassetid://105746726308137",
				polvo = "rbxassetid://132145374220102", grietas = "rbxassetid://81341037173479",
				aura_borde = "rbxassetid://120910356775339", aura_cuerpo = "rbxassetid://89806124029322",
				rayo_borde = "rbxassetid://102864808952333", rayo_cuerpo = "rbxassetid://102888504025532",
				destello_borde = "rbxassetid://85739577962584", destello_cuerpo = "rbxassetid://124150459752286",
				-- v3 (2026-12-14): destello de impacto y aura de tres tonos.
				estallido = "rbxassetid://119641577485827",
				aura3_borde = "rbxassetid://82494825556288", aura3_cuerpo = "rbxassetid://124627470083520",
			},
			MinScale = 0.8, -- en celular el tamaño no baja de esto
			ZOffset = 1.2, -- hacia la cámara: que el cuerpo no tape el efecto
			Brightness = 0.9, -- (2026-12-14 v4: look menos brillante) sin LightInfluence, el color sale tal cual por este factor
			Hit = {
				-- estallido: núcleo cegador muy breve y rayos larguísimos y delgados (v3).
				Ligero = { estallido = { 2.2, 0.12 }, chispas = { 1.6, 0.14 } },
				Pesado = { estallido = { 3.4, 0.15 }, onda = { 3.2, 0.18 }, chispas = { 2.8, 0.2 }, polvo = { 2.4, 0.42 },
					grietas = { 2.6, 0.9 }, distorsion = { 2.6, 0.12 } },
				Contra = { estallido = { 3.8, 0.16 }, onda = { 3.4, 0.18 }, onda2 = { 4.6, 0.22, 0.04 }, chispas = { 3.2, 0.2 },
					polvo = { 2.8, 0.45 }, grietas = { 3, 0.9 }, distorsion = { 3, 0.12 } },
				Bloqueado = { onda = { 1.5, 0.14 }, chispas = { 1.4, 0.14 } },
			},
			-- KO: anillo grande, polvo, líneas de velocidad alrededor y (si es tu pelea) 2 cuadros en blanco y negro.
			KO = { estallido = { 4.6, 0.18 }, onda = { 6, 0.28 }, onda2 = { 4, 0.22, 0.05 }, chispas = { 4, 0.26 }, polvo = { 3.6, 0.55 },
				grietas = { 4, 0.9 }, distorsion = { 4, 0.14 }, lineas = { 3.2, 0.16, Count = 8 } },
			-- Líneas de aire al lanzar cada golpe (salen con el silbido): más y más largas en pesados y contragolpes.
			Lines = { Ligero = { 2, 0.1, Count = 1 }, Pesado = { 3, 0.13, Count = 2 }, Contra = { 3.4, 0.14, Count = 3 } },
			Colors = { Golpe = Color3.fromRGB(245, 245, 248), Bloqueado = Color3.fromRGB(205, 225, 255) },
			DustRise = 1.6, -- studs/s que sube el polvo
		},
	},
}
