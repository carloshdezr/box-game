-- Códigos que se canjean en Ajustes → CÓDIGOS (2027-01-02). Los valida ComunidadService en el servidor.
-- Cada jugador puede canjear cada código una vez (queda guardado en sus datos).
--   Codigo: el texto (se compara en MAYÚSCULAS y sin espacios).
--   Premio: { Monedas = n } o { Caja = "basica" | "campeon" | "leyenda" } o { Item = { "Festejo", "patada" } }.
--   Vence: opcional, "AAAA-MM-DD" (vale hasta el final de ese día, hora UTC).
return {
	-- Lanzamiento: 2 semanas. Fecha puesta el 2027-01-02; si el lanzamiento es otro día, mueve «Vence».
	{ Codigo = "LANZAMIENTO", Premio = { Monedas = 500 }, Vence = "2027-01-16" },
}
