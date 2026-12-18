-- Punto de entrada del servidor. Aquí solo se arrancan los servicios.
local Services = script.Parent.Services
game:GetService("Players").CharacterAutoLoads = false
local PlayerData = require(Services.PlayerDataService)
PlayerData.Start()
require(Services.LightingService).Start()
require(Services.MaterialPass).Apply() -- texturas PBR (Config/Art.Variants)
local stations, spawnCFrame = require(Services.GymService).Build()
local Training = require(Services.TrainingService)
Training.Start(PlayerData, stations, spawnCFrame)
local Boxer = require(Services.BoxerService)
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
require(Services.LeaderboardService).Start(PlayerData, Fight)
local Economy = require(Services.EconomyService)
Economy.Start(PlayerData)
-- Monetización (2026-12-18): compras, pases, pase de temporada y sala VIP. Solo cosmético o comodidad.
local Monetization = require(Services.MonetizationService)
Monetization.Start(PlayerData, Economy, Fight)
Fight.OnEnd = function(player, stats)
	if not stats.won then PlayerData.EndStreak(player) end -- perder corta la racha (clasificación)
	task.spawn(Monetization.FightEnded, player, stats) -- XP y misiones del pase de temporada
	return Economy.FightEnded(player, stats)
end
require(Services.StudioDebug).Start(PlayerData, Combat, Apparatus, Fight)
