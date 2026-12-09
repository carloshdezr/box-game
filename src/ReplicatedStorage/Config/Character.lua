-- Personaje del juego: «Boxeador Candidato B», generado con la herramienta de avatar de Studio
-- (2026-12-07, elegido por Carlos). Sus recursos están en docs/AVATARES_SUBIDOS.md.
-- El servidor arma una plantilla con estas piezas al arrancar (AssetService), así no depende de que
-- el lugar esté guardado. Todos llevan la misma ropa; el color de cada jugador va en guantes y cinturón.
return {
	Name = "Boxeador B",
	-- Tamaño general: con el físico «Marcado» (alto 0.87) mide lo mismo que el personaje anterior (~5 studs).
	BaseScale = 0.96,
	-- Escala de los guantes respecto al tamaño de la mano (el personaje tiene manos chicas y cabeza grande).
	GloveScale = 1.0, -- 80% del tamaño anterior (1.25); comparación 65% = 0.8125
	-- Cinturón del color del jugador, sobre la cintura blanca de los shorts (medidas a escala 1).
	-- Height = grosor, Y = altura sobre el centro de la cadera, Width/Depth = cuánto sobresale de la cintura.
	Belt = { Height = 0.22, Y = 0.27, Width = 1.2, Depth = 1.22 },
	RootSize = { 2, 2, 1 },
	RootAttachment = { 0.0028, -0.7476, -0.1469 },
	HipHeight = 1.8804,
	-- La cabeza no crece con el físico (como antes): solo con BaseScale.
	FixedScale = { Head = true },
	-- Tamaño de la cabeza respecto a la malla original (1 = cabeza grande chibi). Solo visual.
	HeadScale = 0.85,
	-- Tinte por pieza para que la piel de la cara coincida con la del cuerpo (2026-12-08). Promedio de piel:
	-- cabeza (117, 69, 48) contra torso y brazos (≈105, 58, 38); el tinte se ajustó en captura hasta igualar
	-- la razón verde/rojo y azul/rojo de la mejilla con la del brazo (el tinte actúa más fuerte que la razón lineal).
	-- Si algún día se tiñe la piel por jugador, se multiplica este valor por el tono elegido.
	SkinMatch = { Head = Color3.new(0.9, 0.74, 0.76) },
	Parts = {
		LowerTorso = { Mesh = 140227526932344, Color = 93683894678101, Roughness = 106089865755579, Metalness = 110106968703017,
			Size = {1.3097,0.6831,0.8866}, Position = {0.0041,-0.8328,-0.1473},
			Attachments = { LeftHipRigAttachment={-0.3282,-0.159,-0.0107}, RightHipRigAttachment={0.3171,-0.1672,-0.0004}, RootRigAttachment={-0.0013,0.0852,0.0005}, WaistBackAttachment={-0.002,0.1598,0.4094}, WaistCenterAttachment={-0.0038,0.1627,-0.0093}, WaistFrontAttachment={-0.0055,0.1655,-0.428}, WaistRigAttachment={-0.004,0.4739,0.0157} } },
		UpperTorso = { Mesh = 115728206776999, Color = 134914404553162, Roughness = 138310579612396, Metalness = 130143375064687,
			Size = {2.5747,2.4542,1.3149}, Position = {-0.5093,0.4218,-0.188},
			Attachments = { BodyBackAttachment={0.5207,-0.1456,0.646}, BodyFrontAttachment={0.5172,-0.1748,-0.4723}, LeftCollarAttachment={-0.0065,0.3727,0.2142}, LeftShoulderRigAttachment={-0.1711,0.0489,0.2336}, NeckAttachment={0.5113,0.5124,0.2057}, NeckRigAttachment={0.5073,0.415,0.1947}, RightCollarAttachment={1.0521,0.3655,0.1928}, RightShoulderRigAttachment={1.193,0.0336,0.2242}, WaistRigAttachment={0.5094,-0.7807,0.0563} } },
		Head = { Mesh = 96307301028123, Color = 115697594486745, Roughness = 125701927286174, Metalness = 103006114286084,
			Size = {1.7724,2.3511,1.8413}, Position = {0.0004,1.9464,0},
			Attachments = { FaceCenterAttachment={-0.053,-0.3004,-0.1669}, FaceFrontAttachment={-0.0602,-0.31,-0.8712}, HairAttachment={-0.0433,1.1127,-0.1669}, HatAttachment={-0.0433,1.1127,-0.1669}, NeckRigAttachment={-0.0025,-1.1096,0.0067} } },
		LeftUpperArm = { Mesh = 103841775447035, Color = 99809772250537, Roughness = 123390696023071, Metalness = 112104437489806,
			Size = {0.6666,0.9996,0.6473}, Position = {-0.9756,0.2656,0.0379},
			Attachments = { LeftElbowRigAttachment={-0.2015,-0.3656,0.0118}, LeftShoulderAttachment={0.0818,0.4292,0.0175}, LeftShoulderRigAttachment={0.2952,0.2051,0.0077} } },
		LeftLowerArm = { Mesh = 100848737680598, Color = 120873077646729, Roughness = 102145574997013, Metalness = 122805814370894,
			Size = {0.6601,0.7075,0.4996}, Position = {-1.3605,-0.3002,0.0109},
			Attachments = { LeftElbowRigAttachment={0.1834,0.2002,0.0388}, LeftWristRigAttachment={-0.1687,-0.2099,-0.0222} } },
		LeftHand = { Mesh = 138309992824533, Color = 101041600923435, Roughness = 94967469335866, Metalness = 93305108762652,
			Size = {0.5084,0.6571,0.7348}, Position = {-1.6901,-0.7602,-0.0749},
			Attachments = { LeftGripAttachment={0.0224,-0.0537,-0.0423,0.7587,0,0.6514,-0.6514,0,0.7587,0,-1,0}, LeftWristRigAttachment={0.1609,0.2501,0.0636} } },
		RightUpperArm = { Mesh = 91218371085844, Color = 88737275648491, Roughness = 93280038595276, Metalness = 121339255574387,
			Size = {0.6691,1.0005,0.6475}, Position = {0.9721,0.2601,0.038},
			Attachments = { RightElbowRigAttachment={0.2058,-0.3669,0.0082}, RightShoulderAttachment={-0.069,0.4283,0.0114}, RightShoulderRigAttachment={-0.2884,0.1954,-0.0018} } },
		RightLowerArm = { Mesh = 120567384570891, Color = 124228795381572, Roughness = 123587071378922, Metalness = 123445503373472,
			Size = {0.6499,0.6759,0.4982}, Position = {1.3633,-0.2926,0.0124},
			Attachments = { RightElbowRigAttachment={-0.1854,0.1857,0.0338}, RightWristRigAttachment={0.1715,-0.2101,-0.0293} } },
		RightHand = { Mesh = 87985422273886, Color = 85092052366460, Roughness = 134632487621819, Metalness = 81593682710311,
			Size = {0.5407,0.6419,0.7315}, Position = {1.674,-0.7679,-0.0751},
			Attachments = { RightGripAttachment={-0.007,-0.0486,-0.0303,0.7426,0,-0.6697,0.6697,0,0.7426,0,-1,0}, RightWristRigAttachment={-0.1392,0.2653,0.0583} } },
		LeftUpperLeg = { Mesh = 116964916175498, Color = 115719659477269, Roughness = 134542972859406, Metalness = 76107910164869,
			Size = {0.7137,0.8218,0.8808}, Position = {-0.3627,-1.2838,-0.1346},
			Attachments = { LeftHipRigAttachment={0.0386,0.292,-0.0235}, LeftKneeRigAttachment={0.0386,-0.3667,0.0086} } },
		LeftLowerLeg = { Mesh = 100905904383503, Color = 140523788360389, Roughness = 122612889056041, Metalness = 122102309282202,
			Size = {0.5423,0.9831,0.7331}, Position = {-0.3402,-2.0804,-0.0924},
			Attachments = { LeftAnkleRigAttachment={0.0161,-0.3785,0.0231}, LeftKneeRigAttachment={0.0161,0.4299,-0.0336} } },
		LeftFoot = { Mesh = 109070931749570, Color = 126810662465566, Roughness = 84661046836723, Metalness = 109182084078256,
			Size = {0.5089,0.4313,1.0822}, Position = {-0.3397,-2.6648,-0.3395},
			Attachments = { LeftAnkleRigAttachment={0.0156,0.2058,0.2702}, LeftFootAttachment={0.0063,-0.2073,0.0824} } },
		RightUpperLeg = { Mesh = 96277750698201, Color = 120365844267212, Roughness = 80999704226339, Metalness = 94826908833066,
			Size = {1.2398,1.7244,0.8863}, Position = {0.0938,-1.7638,-0.1372},
			Attachments = { RightHipRigAttachment={0.2273,0.7638,-0.0106}, RightKneeRigAttachment={0.2273,0.0965,0.0188} } },
		RightLowerLeg = { Mesh = 132824842408470, Color = 92843000141567, Roughness = 70925232606283, Metalness = 97248986530060,
			Size = {0.5388,0.9633,0.7304}, Position = {0.3354,-2.0625,-0.0909},
			Attachments = { RightAnkleRigAttachment={-0.0143,-0.3856,0.0263}, RightKneeRigAttachment={-0.0143,0.3952,-0.0275} } },
		RightFoot = { Mesh = 92267100756230, Color = 95366922879730, Roughness = 126199084953819, Metalness = 129081020598968,
			Size = {0.5084,0.4223,1.0852}, Position = {0.34,-2.6698,-0.3376},
			Attachments = { RightAnkleRigAttachment={-0.0188,0.2217,0.273}, RightFootAttachment={-0.0107,-0.2024,0.0825} } },
	},
	-- Articulación = { pieza padre, pieza hija, attachment (mismo nombre en las dos) }.
	Joints = {
		Root = { "HumanoidRootPart", "LowerTorso", "RootRigAttachment" },
		Waist = { "LowerTorso", "UpperTorso", "WaistRigAttachment" },
		Neck = { "UpperTorso", "Head", "NeckRigAttachment" },
		LeftShoulder = { "UpperTorso", "LeftUpperArm", "LeftShoulderRigAttachment" },
		LeftElbow = { "LeftUpperArm", "LeftLowerArm", "LeftElbowRigAttachment" },
		LeftWrist = { "LeftLowerArm", "LeftHand", "LeftWristRigAttachment" },
		RightShoulder = { "UpperTorso", "RightUpperArm", "RightShoulderRigAttachment" },
		RightElbow = { "RightUpperArm", "RightLowerArm", "RightElbowRigAttachment" },
		RightWrist = { "RightLowerArm", "RightHand", "RightWristRigAttachment" },
		LeftHip = { "LowerTorso", "LeftUpperLeg", "LeftHipRigAttachment" },
		LeftKnee = { "LeftUpperLeg", "LeftLowerLeg", "LeftKneeRigAttachment" },
		LeftAnkle = { "LeftLowerLeg", "LeftFoot", "LeftAnkleRigAttachment" },
		RightHip = { "LowerTorso", "RightUpperLeg", "RightHipRigAttachment" },
		RightKnee = { "RightUpperLeg", "RightLowerLeg", "RightKneeRigAttachment" },
		RightAnkle = { "RightLowerLeg", "RightFoot", "RightAnkleRigAttachment" },
	},
}
