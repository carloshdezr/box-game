-- Punto de entrada del servidor. Aquí solo se arrancan los servicios.
local Services = script.Parent.Services
game:GetService("Players").CharacterAutoLoads = false
local PlayerData = require(Services.PlayerDataService)
PlayerData.Start()
local Boxer = require(Services.BoxerService)
Boxer.Preload() -- solicitar mallas en paralelo al armado del escenario
require(Services.LightingService).Start()
require(Services.MaterialPass).Apply() -- texturas PBR (Config/Art.Variants)
local stations, spawnCFrame = require(Services.GymService).Build()
local Training = require(Services.TrainingService)
Training.Start(PlayerData, stations, spawnCFrame)
Boxer.Start(PlayerData, spawnCFrame)
local Combat = require(Services.CombatService)
Combat.Start()
require(Services.ZoneService).Start(Combat)
require(Services.TravelService).Start()
require(Services.BagService).Start(PlayerData, Combat, stations)
local Apparatus = require(Services.ApparatusService)
Apparatus.Start(PlayerData, Combat, stations)
require(Services.BoxDrillsService).Start(PlayerData, Combat, stations)
local Fight = require(Services.FightService)
Fight.Start(Combat)
require(Services.GymArt).ApplyRings() -- pase de arte de los rings (Config/Art)
-- Paleta de 3 colores, fondo oscuro y menos letreros (Config/Art.Scene). Solo visual: si falla, el juego sigue.
local sceneOk, sceneError = pcall(require(Services.ScenePass).Apply)
if not sceneOk then warn("[ScenePass] " .. tostring(sceneError)) end
local warmOk, warmError = pcall(require(Services.AmbientePass).Apply) -- luz cálida, hule, neón y plantas (Config/Art.Ambiente)
if not warmOk then warn("[AmbientePass] " .. tostring(warmError)) end
local detailOk, detailError = pcall(require(Services.DetallePass).Apply) -- público y esquinas del ring (Config/Art.Detalle)
if not detailOk then warn("[DetallePass] " .. tostring(detailError)) end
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
require(Services.LeaderboardService).Start(PlayerData, Fight)
local Economy = require(Services.EconomyService)
Economy.Start(PlayerData)
-- Monetización (2026-12-18): compras, pases, pase de temporada y sala VIP. Solo cosmético o comodidad.
local Monetization = require(Services.MonetizationService)
Monetization.Start(PlayerData, Economy, Fight)
-- Lobby con el plano M2 (Config/Plaza.lua): va al final porque mueve la tienda, el tablero y las puertas.
local plazaOk, plazaError = pcall(require(Services.LobbyPlaza).Apply)
if not plazaOk then warn("[LobbyPlaza] " .. tostring(plazaError)) end
-- Estilo claro (Config/Art.Claro): paredes blancas, pisos oscuros y rings de neón. Va después de todo lo demás.
local claroOk, claroError = pcall(require(Services.EstiloClaroPass).Apply)
if not claroOk then warn("[EstiloClaroPass] " .. tostring(claroError)) end
-- Paisaje de afuera (Config/Paisaje.lua): calle, árboles, edificios y silueta de ciudad. Solo escena.
local paisajeOk, paisajeError = pcall(require(Services.Paisaje).Apply)
if not paisajeOk then warn("[Paisaje] " .. tostring(paisajeError)) end
-- Portal del modo torneo (apagado, Config/Torneo.lua): al fondo de la zona de box.
local torneoOk, torneoError = pcall(require(Services.TorneoPortal).Start)
if not torneoOk then warn("[TorneoPortal] " .. tostring(torneoError)) end
-- Fin de pelea: monedas, XP del pase y stats por pelear (FightRewards). Devuelve lo que ve la pantalla de resultado.
local FightRewards = require(Services.FightRewards)
Fight.OnEnd = function(player, stats)
	if not stats.won then PlayerData.EndStreak(player) end -- perder corta la racha (clasificación)
	local xp = Monetization.FightEnded(player, stats) or 0 -- XP y misiones del pase de temporada
	local coins = Economy.FightEnded(player, stats) or 0
	local list, points, note, today = FightRewards.Grant(PlayerData, player, stats, stats.outcome, stats.pvp)
	-- Cada punto de stat también da monedas y XP de entrenamiento (EconomyService y MonetizationService lo cuentan solos).
	local Cosmetics = require(game:GetService("ReplicatedStorage").Config.Cosmetics)
	local Season = require(game:GetService("ReplicatedStorage").Config.Monetizacion).Season
	coins += points * Cosmetics.Coins.TrainingPerPoint * Economy.CoinMultiplier(player)
	if xp > 0 then xp += points * Season.XP.PuntoEntreno end -- solo con temporada activa
	return { Monedas = coins, XP = xp, Stats = list, Nota = note, Hoy = today }
end
game:GetService("Players").PlayerRemoving:Connect(FightRewards.Forget)
require(Services.StudioDebug).Start(PlayerData, Combat, Apparatus, Fight)
