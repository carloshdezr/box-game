-- Punto de entrada del servidor. Aquí solo se arrancan los servicios.
-- 2026-12-21: cada paso va protegido. Si uno falla en el servidor real, se anota (ReplicatedStorage.ErroresServidor,
-- que el dueño ve en pantalla) y el resto del juego sigue arrancando: nadie se queda trabado cargando.
local Services = script.Parent.Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local errors = {}
local function report(step, err)
	local line = step .. ": " .. tostring(err)
	warn("[Arranque] " .. line)
	table.insert(errors, line)
	while #errors > 6 do table.remove(errors, 1) end
	ReplicatedStorage:SetAttribute("ErroresServidor", table.concat(errors, "\n"))
end
local function step(name, fn, ...)
	local results = table.pack(xpcall(fn, function(err) return tostring(err) .. "\n" .. debug.traceback("", 2) end, ...))
	if not results[1] then report(name, results[2]) return nil end
	return table.unpack(results, 2, results.n)
end
local function service(name) return step("require " .. name, require, Services:WaitForChild(name)) end
game:GetService("Players").CharacterAutoLoads = false
-- 2026-12-21: Workspace.StreamingIntegrityMode debe quedar en Disabled (se cambia en Studio, los scripts no pueden
-- leerlo). Con «PauseOutsideLoadedArea» el juego publicado congelaba al jugador mientras bajaba el mapa.
local PlayerData = service("PlayerDataService")
if PlayerData then step("PlayerDataService.Start", PlayerData.Start) end
local Boxer = service("BoxerService")
if Boxer then step("BoxerService.Preload", Boxer.Preload) end -- solicitar mallas en paralelo al armado del escenario
step("LightingService", function() require(Services.LightingService).Start() end)
step("MaterialPass", function() require(Services.MaterialPass).Apply() end) -- texturas PBR (Config/Art.Variants)
local stations, spawnCFrame = step("GymService.Build", function() return require(Services.GymService).Build() end)
stations = stations or {}
spawnCFrame = spawnCFrame or CFrame.new(0, 25, 61) -- si el gimnasio no se armó, igual aparecen en el lobby
step("TrainingService", function() require(Services.TrainingService).Start(PlayerData, stations, spawnCFrame) end)
if Boxer then step("BoxerService.Start", Boxer.Start, PlayerData, spawnCFrame) end
local Combat = service("CombatService")
if Combat then step("CombatService.Start", Combat.Start) end
step("ZoneService", function() require(Services.ZoneService).Start(Combat) end)
step("TravelService", function() require(Services.TravelService).Start() end)
step("BagService", function() require(Services.BagService).Start(PlayerData, Combat, stations) end)
local Apparatus = service("ApparatusService")
if Apparatus then step("ApparatusService.Start", Apparatus.Start, PlayerData, Combat, stations) end
step("BoxDrillsService", function() require(Services.BoxDrillsService).Start(PlayerData, Combat, stations) end)
local Fight = service("FightService")
if Fight then step("FightService.Start", Fight.Start, Combat) end
step("GymArt", function() require(Services.GymArt).ApplyRings() end) -- pase de arte de los rings (Config/Art)
-- Paleta, luz cálida y público: solo visual.
step("ScenePass", function() require(Services.ScenePass).Apply() end)
step("AmbientePass", function() require(Services.AmbientePass).Apply() end)
step("DetallePass", function() require(Services.DetallePass).Apply() end)
-- Solo escenario fijo. Las cuerdas y postes del ring se consultan desde RingView.
local building = workspace:FindFirstChild("GymFromRepo")
if building then
	for _, p in building:GetDescendants() do
		if not p:IsA("BasePart") or not p.Anchored then continue end
		local size = p.Size
		if p.Transparency == 1 or math.min(size.X, size.Y, size.Z) <= 0.25 or size.Magnitude < 2 then
			p.CastShadow = false
		end
		if p.Name == "PataLetrero" or p.Name == "Marca" or p.Name == "Letrero" then
			p.CanCollide = false
		end
		if not p.CanCollide and not p:FindFirstChildWhichIsA("ProximityPrompt", true)
			and not p:FindFirstChildWhichIsA("ClickDetector", true) then
			p.CanTouch = false
			if size.Magnitude < 3 or p.Name == "Letrero" then p.CanQuery = false end
		end
	end
end
-- Zona de espectadores (2026-12-28, Config/Espectadores.lua): asientos, letrero y puesto junto a cada ring.
step("EspectadorService", function() require(Services.EspectadorService).Start() end)
step("LeaderboardService", function() require(Services.LeaderboardService).Start(PlayerData, Fight) end)
local Economy = service("EconomyService")
if Economy then step("EconomyService.Start", Economy.Start, PlayerData) end
-- Monetización (2026-12-18): compras, pases, pase de temporada y sala VIP. Solo cosmético o comodidad.
local Monetization = service("MonetizationService")
if Monetization then step("MonetizationService.Start", Monetization.Start, PlayerData, Economy, Fight) end
-- Premios de comunidad (2027-01-02, Config/Comunidad y Config/Codigos): grupo, códigos. Sin premios por like.
if Monetization then step("ComunidadService", function() require(Services.ComunidadService).Start(PlayerData, Monetization) end) end
-- Lobby con el plano M2 (Config/Plaza.lua): va al final porque mueve la tienda, el tablero y las puertas.
step("LobbyPlaza", function() require(Services.LobbyPlaza).Apply() end)
-- Estilo claro (Config/Art.Claro): paredes blancas, pisos oscuros y rings de neón. Va después de todo lo demás.
step("EstiloClaroPass", function() require(Services.EstiloClaroPass).Apply() end)
-- Paisaje de afuera (Config/Paisaje.lua): calle, árboles, edificios y silueta de ciudad. Solo escena.
step("Paisaje", function() require(Services.Paisaje).Apply() end)
-- Portal del modo torneo (apagado, Config/Torneo.lua): al fondo de la zona de box.
step("TorneoPortal", function() require(Services.TorneoPortal).Start() end)
-- Fin de pelea: monedas, XP del pase y stats por pelear (FightRewards). Devuelve lo que ve la pantalla de resultado.
local FightRewards = service("FightRewards")
if Fight and FightRewards then Fight.OnEnd = function(player, stats)
	if stats.pvp and not stats.won then PlayerData.EndStreak(player) end -- perder en PvP corta la racha (contra Beto no)
	local xp = Monetization and Monetization.FightEnded(player, stats) or 0 -- XP y misiones del pase de temporada
	local coins = Economy and Economy.FightEnded(player, stats) or 0
	-- «Solo pelea» (2026-12-21): las peleas ya no dan stats; solo monedas y XP del pase.
	local note = FightRewards.Note(player, stats)
	local rankUp = player:GetAttribute("RangoNuevo")
	player:SetAttribute("RangoNuevo", nil)
	return { Monedas = coins, XP = xp, Stats = {}, Nota = note, SubioRango = rankUp }
end
game:GetService("Players").PlayerRemoving:Connect(FightRewards.Forget) end
step("StudioDebug", function() require(Services.StudioDebug).Start(PlayerData, Combat, Apparatus, Fight) end)
