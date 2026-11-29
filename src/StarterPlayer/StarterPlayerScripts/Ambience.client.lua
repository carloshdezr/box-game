-- Ambiente por zona (solo visual y sonido, en este cliente): en la zona de box la luz se pone
-- un poco más cálida y sube el sonido de box (golpes al saco y cuerdas); el murmullo del gym
-- baja. Todo cambia con transición suave. Valores en Config/Gym.lua → Ambience.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gym = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Gym"))
local Combat = require(ReplicatedStorage.Config:WaitForChild("Combat"))
local Config = Gym.Ambience
local player = Players.LocalPlayer

-- Luz cálida (ColorCorrection propio de este cliente).
local tint = Lighting:FindFirstChild("AmbienteBox") or Instance.new("ColorCorrectionEffect")
tint.Name, tint.TintColor, tint.Brightness, tint.Contrast = "AmbienteBox", Color3.new(1, 1, 1), 0, 0
tint.Parent = Lighting

-- Murmullo del gym en bucle.
local group = Instance.new("SoundGroup")
group.Name, group.Parent = "Ambiente", SoundService
local bed = Instance.new("Sound")
bed.Name, bed.SoundId, bed.Looped, bed.Volume, bed.SoundGroup = "MurmulloGym", Config.GymLoop, true, Config.GymVolume, group
bed.Parent = SoundService
-- Golpes al saco y cuerda: sonidos sueltos cuyo volumen sigue el nivel de box (0 a 1).
local hits = {}
for i, id in ipairs(Config.BagHits) do
	local sound = Instance.new("Sound")
	sound.Name, sound.SoundId, sound.SoundGroup = "SacoLejano" .. i, id, group
	sound.Parent = SoundService
	table.insert(hits, sound)
end
local rope = Instance.new("Sound")
rope.Name, rope.SoundId, rope.SoundGroup = "CuerdaLejana", Combat.Sounds.Whoosh, group
rope.Parent = SoundService
task.spawn(function()
	local list = { bed, rope }
	for _, sound in ipairs(hits) do table.insert(list, sound) end
	pcall(function() ContentProvider:PreloadAsync(list) end)
	bed:Play()
end)

local level = Instance.new("NumberValue") -- 0 = fuera del box, 1 = dentro
level.Value = Config.BoxLevelOutside
local function play(sound, volume, pitch)
	if not sound.IsLoaded then return end
	local copy = sound:Clone()
	copy.Volume = volume * level.Value
	copy.PlaybackSpeed = pitch
	copy.Parent = SoundService
	copy:Play()
	copy.Ended:Once(function() copy:Destroy() end)
	task.delay(4, function() if copy.Parent then copy:Destroy() end end)
end
-- Series de golpes al saco (1 a 4 golpes seguidos) cada cierto tiempo.
task.spawn(function()
	while true do
		task.wait(Config.ComboPause[1] + math.random() * (Config.ComboPause[2] - Config.ComboPause[1]))
		for _ = 1, math.random(1, 4) do
			play(hits[math.random(#hits)], Config.BagVolume * (0.6 + math.random() * 0.4), 0.9 + math.random() * 0.2)
			task.wait(0.16 + math.random() * 0.18)
		end
	end
end)
-- Series de cuerda para saltar (siseo al ritmo).
task.spawn(function()
	while true do
		task.wait(Config.RopeEvery[1] + math.random() * (Config.RopeEvery[2] - Config.RopeEvery[1]))
		local period = 0.42 + math.random() * 0.12
		for _ = 1, math.random(6, 12) do
			play(rope, Config.RopeVolume, 1.7 + math.random() * 0.1)
			task.wait(period)
		end
	end
end)

-- Transición suave al entrar/salir de la zona de box.
local fade = TweenInfo.new(Config.FadeSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local inside = nil
local function update()
	local now = player:GetAttribute("Zona") == Gym.CombatZone
	if now == inside then return end
	inside = now
	TweenService:Create(level, fade, { Value = now and 1 or Config.BoxLevelOutside }):Play()
	TweenService:Create(bed, fade, { Volume = now and Config.GymVolumeInBox or Config.GymVolume }):Play()
	TweenService:Create(tint, fade, {
		TintColor = now and Config.WarmTint or Color3.new(1, 1, 1),
		Brightness = now and Config.WarmBrightness or 0,
		Contrast = now and Config.WarmContrast or 0,
	}):Play()
end
player:GetAttributeChangedSignal("Zona"):Connect(update)
update()
