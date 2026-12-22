-- Aplica la iluminación de Config/Lighting.lua al arrancar (solo visual).
local Lighting = game:GetService("Lighting")
local Config = require(game:GetService("ReplicatedStorage").Config.Lighting)
local Service = {}

local function effect(class, name, props)
	local item = Lighting:FindFirstChild(name)
	if not item or not item:IsA(class) then
		item = Instance.new(class)
		item.Name = name
	end
	for key, value in pairs(props) do item[key] = value end
	item.Parent = Lighting
	return item
end

function Service.Start()
	for key, value in pairs(Config.Properties) do
		pcall(function() Lighting[key] = value end)
	end
	-- El desenfoque de profundidad del lugar por defecto emborrona el fondo del club: se apaga.
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("DepthOfFieldEffect") then child.Enabled = false end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	for key, value in pairs(Config.Sky) do sky[key] = value end
	sky.Parent = Lighting
	effect("BloomEffect", "Bloom", Config.Bloom)
	effect("ColorCorrectionEffect", "ColorClub", Config.Color)
	effect("SunRaysEffect", "SunRays", Config.SunRays)
	effect("Atmosphere", "Atmosphere", Config.Atmosphere)
	if Config.Clouds then
		local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		for key, value in pairs(Config.Clouds) do clouds[key] = value end
		clouds.Parent = workspace.Terrain
	end
end

return Service
