-- Muebles hechos en Blender (tools/ui/muebles_blender.py, 2026-12-19). Cada mueble es un modelo con una MeshPart por
-- material de Roblox (nombre <mueble>_<pieza>). Modelo = id del modelo subido (los 8 se subieron el 2026-12-20 con OK de Carlos; "" = se arma con
-- bloques como antes). Centro y Tam en studs con el frente mirando a −Z y el piso en y = 0. Se reusa en cada copia.
return {
	expendedora = { Modelo = "rbxassetid://120188955058758", Piezas = {
		Cuerpo = { Centro = Vector3.new(0.0, 3.7, 0.0), Tam = Vector3.new(3.4, 7.4, 2.4) }, -- 220 triángulos
		Hierro = { Centro = Vector3.new(0.0, 3.8, 0.0), Tam = Vector3.new(3.6, 7.6, 2.6) }, -- 396 triángulos
		Laton = { Centro = Vector3.new(-0.01, 2.24, -1.255), Tam = Vector3.new(2.68, 1.82, 0.15) }, -- 88 triángulos
		Neon = { Centro = Vector3.new(-0.045, 3.75, -0.86), Tam = Vector3.new(2.85, 4.3, 0.92) }, -- 232 triángulos
		Botellas = { Centro = Vector3.new(-0.42, 4.0, -0.8), Tam = Vector3.new(1.862, 3.8, 0.302) }, -- 1344 triángulos
		Vidrio = { Centro = Vector3.new(-0.42, 3.75, -1.24), Tam = Vector3.new(2.2, 4.4, 0.06) }, -- 12 triángulos
	} },
	locker = { Modelo = "rbxassetid://106628837981431", Piezas = {
		Cuerpo = { Centro = Vector3.new(0.0, 3.5, -0.02), Tam = Vector3.new(1.6, 7.0, 1.64) }, -- 88 triángulos
		Hierro = { Centro = Vector3.new(0.0, 2.92, -0.032), Tam = Vector3.new(1.62, 5.85, 1.685) }, -- 220 triángulos
		Laton = { Centro = Vector3.new(0.55, 3.6, -0.88), Tam = Vector3.new(0.12, 0.6, 0.14) }, -- 44 triángulos
	} },
	banca = { Modelo = "rbxassetid://76632321253723", Piezas = {
		Madera = { Centro = Vector3.new(0.0, 1.75, 0.0), Tam = Vector3.new(6.0, 0.22, 1.75) }, -- 88 triángulos
		Hierro = { Centro = Vector3.new(0.0, 0.845, 0.0), Tam = Vector3.new(5.05, 1.59, 1.6) }, -- 352 triángulos
		Toalla = { Centro = Vector3.new(-1.2, 1.92, 0.1), Tam = Vector3.new(1.4, 0.12, 1.2) }, -- 44 triángulos
	} },
	vitrina = { Modelo = "rbxassetid://133689910426300", Piezas = {
		Madera = { Centro = Vector3.new(0.0, 3.15, 0.0), Tam = Vector3.new(8.2, 6.3, 2.2) }, -- 264 triángulos
		Vidrio = { Centro = Vector3.new(0.0, 3.5, 0.0), Tam = Vector3.new(7.8, 5.0, 1.8) }, -- 12 triángulos
		Laton = { Centro = Vector3.new(0.0, 3.025, 0.12), Tam = Vector3.new(6.94, 4.05, 1.109) }, -- 2108 triángulos
		Cuero = { Centro = Vector3.new(0.0, 4.6, 0.6), Tam = Vector3.new(3.0, 0.7, 0.2) }, -- 44 triángulos
	} },
	mostrador = { Modelo = "rbxassetid://79323669529047", Piezas = {
		Madera = { Centro = Vector3.new(0.0, 1.7, -0.03), Tam = Vector3.new(12.4, 3.4, 2.06) }, -- 220 triángulos
		Marmol = { Centro = Vector3.new(0.0, 3.55, 0.0), Tam = Vector3.new(12.8, 0.3, 2.4) }, -- 44 triángulos
		Laton = { Centro = Vector3.new(0.0, 2.7, -1.02), Tam = Vector3.new(12.0, 0.2, 0.1) }, -- 44 triángulos
		Hierro = { Centro = Vector3.new(0.0, 0.15, 0.0), Tam = Vector3.new(12.5, 0.3, 2.05) }, -- 44 triángulos
	} },
	asiento = { Modelo = "rbxassetid://111047702579052", Piezas = {
		Asiento = { Centro = Vector3.new(0.0, 0.255, -0.01), Tam = Vector3.new(4.0, 0.73, 2.26) }, -- 132 triángulos
	} },
	costal = { Modelo = "rbxassetid://81048231662854", Piezas = {
		Cuero = { Centro = Vector3.new(0.0, 2.26, 0.0), Tam = Vector3.new(2.64, 4.66, 2.64) }, -- 796 triángulos
		Cinta = { Centro = Vector3.new(0.0, 2.63, 0.0), Tam = Vector3.new(2.72, 2.94, 2.72) }, -- 228 triángulos
		Hierro = { Centro = Vector3.new(0.0, 5.0, 0.0), Tam = Vector3.new(0.723, 1.2, 0.736) }, -- 196 triángulos
	} },
	lampara = { Modelo = "rbxassetid://134899023796962", Piezas = {
		Hierro = { Centro = Vector3.new(0.0, 0.995, 0.0), Tam = Vector3.new(3.74, 1.711, 3.74) }, -- 748 triángulos
		Neon = { Centro = Vector3.new(0.0, 0.25, 0.0), Tam = Vector3.new(1.141, 1.02, 1.17) }, -- 168 triángulos
	} },
}
