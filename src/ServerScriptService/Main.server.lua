-- Punto de entrada del servidor. Aquí solo se arrancan los servicios.
local Services = script.Parent.Services
game:GetService("Players").CharacterAutoLoads = false
local PlayerData = require(Services.PlayerDataService)
PlayerData.Start()
local stations, spawnCFrame = require(Services.GymService).Build()
local Training = require(Services.TrainingService)
Training.Start(PlayerData, stations, spawnCFrame)
local Boxer = require(Services.BoxerService)
Boxer.Start(PlayerData, spawnCFrame)
local Combat = require(Services.CombatService)
Combat.Start()
require(Services.ZoneService).Start(Combat)
require(Services.BagService).Start(PlayerData, Combat, stations)
local Treadmill = require(Services.TreadmillService)
Treadmill.Start(PlayerData, Combat, stations)
local Apparatus = require(Services.ApparatusService)
Apparatus.Start(PlayerData, Combat, stations)
require(Services.StudioDebug).Start(PlayerData, Training, Combat, Treadmill, Apparatus)
