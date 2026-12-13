-- Transición visual por zona; sin ambiente sonoro ni pasos automáticos.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gym = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Gym"))
local Config = Gym.Ambience
local player = Players.LocalPlayer

-- Luz cálida (ColorCorrection propio de este cliente).
local tint = Lighting:FindFirstChild("AmbienteBox") or Instance.new("ColorCorrectionEffect")
tint.Name, tint.TintColor, tint.Brightness, tint.Contrast = "AmbienteBox", Color3.new(1, 1, 1), 0, 0
tint.Parent = Lighting

-- Transición suave al entrar/salir de la zona de box.
local fade = TweenInfo.new(Config.FadeSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local inside = nil
local function update()
	local now = player:GetAttribute("Zona") == Gym.CombatZone
	if now == inside then return end
	inside = now
	TweenService:Create(tint, fade, {
		TintColor = now and Config.WarmTint or Color3.new(1, 1, 1),
		Brightness = now and Config.WarmBrightness or 0,
		Contrast = now and Config.WarmContrast or 0,
	}):Play()
end
player:GetAttributeChangedSignal("Zona"):Connect(update)
update()

-- El personaje automático de Roblox también trae pasos, saltos y aterrizajes.
local muted={Running=true,Jumping=true,Landing=true,Climbing=true,FreeFalling=true,Swimming=true,Splash=true,Died=true}
local function watchCharacter(character)
 local function mute(sound)
  if (sound:IsA("Sound") or sound:IsA("AudioPlayer")) and muted[sound.Name] then
   sound.Volume=0
   sound:GetPropertyChangedSignal("Volume"):Connect(function() if sound.Volume~=0 then sound.Volume=0 end end)
  end
 end
 for _,child in character:GetDescendants() do mute(child) end
 character.DescendantAdded:Connect(mute)
end
local function watchPlayer(p)
 p.CharacterAdded:Connect(watchCharacter)
 if p.Character then watchCharacter(p.Character) end
end
for _,p in Players:GetPlayers() do watchPlayer(p) end
Players.PlayerAdded:Connect(watchPlayer)
