-- Personaje del juego: «Boxeador Anime C», generado con la herramienta de avatar de Studio
-- (2026-12-10, elegido por Carlos; reemplaza al B). Sus recursos están en docs/AVATARES_SUBIDOS.md.
-- El servidor arma una plantilla con estas piezas al arrancar (AssetService), así no depende de que
-- el lugar esté guardado. Todos llevan la misma ropa; el color de cada jugador va en guantes y cinturón.
-- Size/Position/Attachments son las medidas originales de la malla (escala 1); BoxerRig las multiplica por
-- BaseScale, por el físico y por PartScale.
return {
	Name = "Boxeador C",
	-- Tamaño general: con el físico «Marcado» (alto 0.87) mide ~5 studs, como el personaje anterior.
	BaseScale = 0.96,
	-- Escala de los guantes respecto al tamaño de la mano.
	GloveScale = 0.88,
	-- Cinturón del color del jugador, sobre la cintura blanca de los shorts (medidas a escala 1).
	-- Height = grosor, Y = altura sobre el centro de la cadera, Width/Depth = cuánto sobresale de la cintura.
	Belt = { Height = 0.2, Y = 0.42, Width = 1.06, Depth = 1.1 },
	RootSize = {2,2,1},
	RootAttachment = {-0.0045,-0.7773,0.0177},
	-- Altura de cadera de la malla original; BoxerRig la recalcula con la cadena de la pierna ya escalada.
	HipHeight = 2.5311,
	-- La cabeza no crece con el físico: solo con BaseScale y HeadScale.
	FixedScale = { Head = true },
	-- Tamaño de la cabeza respecto a la malla original. Solo visual.
	HeadScale = 0.85,
	-- Proporciones (2026-12-10, variante V3 elegida entre 4 comparadas): multiplicador {ancho, alto, profundidad}
	-- por pieza, sobre tamaño y puntos de unión. Piernas +12 %, cadera 88 %, hombros 110 %, antebrazos y tobillos
	-- más delgados. Capturas en docs/referencias/personaje-c/.
	PartScale = {
		UpperTorso = {1.1, 1, 1},
		LowerTorso = {0.88, 1, 0.94},
		LeftLowerArm = {0.84, 1, 0.84}, RightLowerArm = {0.84, 1, 0.84},
		LeftUpperLeg = {0.94, 1.12, 0.94}, RightUpperLeg = {0.94, 1.12, 0.94},
		LeftLowerLeg = {0.85, 1.12, 0.88}, RightLowerLeg = {0.85, 1.12, 0.88},
	},
	-- Cuánto del ancho y la profundidad del físico (Flaco → Bestia) recibe cada pieza (1 = todo; la altura
	-- la reciben todas menos la cabeza). Así el físico crece en hombros y brazos, no en cadera ni pies.
	PhysiqueWeight = {
		UpperTorso = 1, LeftUpperArm = 1, RightUpperArm = 1, LeftLowerArm = 0.9, RightLowerArm = 0.9,
		LeftHand = 0.6, RightHand = 0.6, LowerTorso = 0.45,
		LeftUpperLeg = 0.6, RightUpperLeg = 0.6, LeftLowerLeg = 0.5, RightLowerLeg = 0.5, LeftFoot = 0.25, RightFoot = 0.25,
	},
	-- Tinte por pieza para que la piel de la cara coincida con la del cuerpo. Con C la cara salía apenas
	-- más amarilla (razón verde/rojo 0.61 contra 0.57 del cuerpo).
	SkinMatch = { Head = Color3.new(1, 0.95, 0.95) },
	Parts = {
		LowerTorso = { Mesh = 128797135025571, Color = 128655033279936, Roughness = 88949365654475, Metalness = 101866623060725,
			Size = {1.373,0.7322,0.9532}, Position = {-0.0052,-0.8681,0.0095},
			Attachments = { LeftHipRigAttachment={-0.3585,-0.1318,0.0175}, RightHipRigAttachment={0.3606,-0.1319,0.0153}, RootRigAttachment={0.0007,0.0908,0.0083}, WaistBackAttachment={0.0036,-0.0333,0.4239}, WaistCenterAttachment={-0.0028,0.1902,-0.009}, WaistFrontAttachment={-0.0092,0.1559,-0.442}, WaistRigAttachment={0.0087,0.5716,-0.0322} } },
		UpperTorso = { Mesh = 135179712721369, Color = 82465074801859, Roughness = 115169669430757, Metalness = 136630728640781,
			Size = {1.7021,2.7761,1.0836}, Position = {-0.0224,0.8326,0.0536},
			Attachments = { BodyBackAttachment={-0.0058,-0.3603,0.4907}, BodyFrontAttachment={0.0285,0.1263,-0.5274}, LeftCollarAttachment={-0.5679,0.1791,0.0499}, LeftShoulderRigAttachment={-0.7209,-0.193,0.0589}, NeckAttachment={0.0159,0.3236,-0.0493}, NeckRigAttachment={0.0162,0.2357,0.0347}, RightCollarAttachment={0.5994,0.1796,0.0538}, RightShoulderRigAttachment={0.769,-0.1974,0.0563}, WaistRigAttachment={0.0259,-1.1291,-0.0763} } },
		Head = { Mesh = 99195156213122, Color = 74623955216807, Roughness = 120589878422649, Metalness = 86342215884222,
			Size = {1.0311,1.4576,1.2196}, Position = {-0.0053,1.7405,0.01},
			Attachments = { FaceCenterAttachment={-0.0476,0.0686,0.0256}, FaceFrontAttachment={-0.1107,0.0663,-0.5816}, HairAttachment={0.0116,0.5539,-0.0555}, HatAttachment={0.0116,0.5539,-0.0555}, NeckRigAttachment={-0.0009,-0.6722,0.0782} } },
		LeftUpperArm = { Mesh = 133508812450173, Color = 139786185571117, Roughness = 135766677258977, Metalness = 86959344821418,
			Size = {0.726,1.1218,0.7435}, Position = {-1.0529,0.398,0.094},
			Attachments = { LeftElbowRigAttachment={-0.1832,-0.4084,0.041}, LeftShoulderAttachment={0.0345,0.4635,-0.0338}, LeftShoulderRigAttachment={0.3096,0.2416,0.0184} } },
		LeftLowerArm = { Mesh = 131532946994284, Color = 115579663643446, Roughness = 124618822640189, Metalness = 86959344821418,
			Size = {0.7165,0.7982,0.5231}, Position = {-1.4249,-0.256,0.0826},
			Attachments = { LeftElbowRigAttachment={0.1888,0.2456,0.0524}, LeftWristRigAttachment={-0.2222,-0.2762,-0.0483} } },
		LeftHand = { Mesh = 124708572880186, Color = 95921976009301, Roughness = 132537562090399, Metalness = 120332059495500,
			Size = {0.4993,0.7806,0.7812}, Position = {-1.7892,-0.8362,-0.0927},
			Attachments = { LeftGripAttachment={0.0012,-0.0806,0.0072,0.7856,0,0.6188,-0.6188,0,0.7856,0,-1,0}, LeftWristRigAttachment={0.1421,0.304,0.127} } },
		RightUpperArm = { Mesh = 77107775218918, Color = 93124300162395, Roughness = 132952249016339, Metalness = 91535912968973,
			Size = {0.7327,1.1171,0.7484}, Position = {1.0566,0.41,0.0962},
			Attachments = { RightElbowRigAttachment={0.176,-0.4158,0.0381}, RightShoulderAttachment={-0.0594,0.4702,-0.0341}, RightShoulderRigAttachment={-0.3099,0.2253,0.0137} } },
		RightLowerArm = { Mesh = 80051767005758, Color = 101770464871045, Roughness = 131657536071122, Metalness = 86959344821418,
			Size = {0.7365,0.7822,0.5189}, Position = {1.4159,-0.2505,0.0842},
			Attachments = { RightElbowRigAttachment={-0.1834,0.2447,0.0501}, RightWristRigAttachment={0.2276,-0.2765,-0.0469} } },
		RightHand = { Mesh = 105945306568829, Color = 71369555896245, Roughness = 71982151218517, Metalness = 134996285642986,
			Size = {0.5015,0.7685,0.7804}, Position = {1.7881,-0.8427,-0.0949},
			Attachments = { RightGripAttachment={-0.011,-0.062,0.0065,0.7853,0,-0.6191,0.6191,0,0.7853,0,-1,0}, RightWristRigAttachment={-0.1446,0.3156,0.1322} } },
		LeftUpperLeg = { Mesh = 98631620855807, Color = 120351503528083, Roughness = 108371601290236, Metalness = 86342215884222,
			Size = {0.7395,1.1365,0.7954}, Position = {-0.3805,-1.4841,0.0291},
			Attachments = { LeftHipRigAttachment={0.0168,0.4842,-0.0021}, LeftKneeRigAttachment={0.0168,-0.522,0.0439} } },
		LeftLowerLeg = { Mesh = 120608588404758, Color = 117826535808287, Roughness = 82424495957516, Metalness = 86959344821418,
			Size = {0.5019,1.169,0.6123}, Position = {-0.391,-2.5555,0.1234},
			Attachments = { LeftAnkleRigAttachment={0.0272,-0.5449,0.0361}, LeftKneeRigAttachment={0.0272,0.5495,-0.0504} } },
		LeftFoot = { Mesh = 80559411948335, Color = 128763358134213, Roughness = 133800204979218, Metalness = 86959344821418,
			Size = {0.4955,0.4731,1.1084}, Position = {-0.3879,-3.2945,-0.0653},
			Attachments = { LeftAnkleRigAttachment={0.0242,0.1941,0.2248}, LeftFootAttachment={0.0203,-0.2188,0.0818,0.9984,0,0.0571,0,1,0,-0.0571,0,0.9984} } },
		RightUpperLeg = { Mesh = 85975098702831, Color = 104607288815593, Roughness = 80884432201347, Metalness = 86342215884222,
			Size = {1.3928,2.3943,0.7892}, Position = {0.0407,-2.0979,0.026},
			Attachments = { RightHipRigAttachment={0.3147,1.0979,-0.0012}, RightKneeRigAttachment={0.3147,0.0985,0.0504} } },
		RightLowerLeg = { Mesh = 120930708673730, Color = 104691019740362, Roughness = 130796844132220, Metalness = 86959344821418,
			Size = {0.497,1.1736,0.6105}, Position = {0.3765,-2.545,0.1238},
			Attachments = { RightAnkleRigAttachment={-0.0211,-0.548,0.0363}, RightKneeRigAttachment={-0.0211,0.5456,-0.0474} } },
		RightFoot = { Mesh = 106999444119818, Color = 72829029266823, Roughness = 93865201118202, Metalness = 86959344821418,
			Size = {0.4944,0.4621,1.1106}, Position = {0.3695,-3.3002,-0.0644},
			Attachments = { RightAnkleRigAttachment={-0.0141,0.2072,0.2244}, RightFootAttachment={-0.0172,-0.2121,0.0982,0.9993,0,-0.0365,0,1,0,0.0365,0,0.9993} } },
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
