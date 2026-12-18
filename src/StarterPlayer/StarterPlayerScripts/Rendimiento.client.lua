-- Nivel de detalle de luces según la distancia (2026-12-17, optimización). Solo cliente; no cambia el mapa del servidor.
-- (Las sombras de los rings las maneja SombrasRing.client.lua: solo el ring donde estás.)
--  · Celular: las luces de decoración (techo, focos colgantes, murales) a más de PhoneLightDistance se apagan;
--    los rings, la tienda y las lámparas del edificio no se tocan.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Settings = {
	PhoneLightDistance = 140,
	Every = 0.5,
	Decor = { Foco = true, FocoColgante = true, BanoMural = true }, -- nombres de las luces de decoración
}

local tracked = {} -- luz de decoración → { enabled = como venía del servidor }
local function track(light)
	if tracked[light] or not light:IsA("Light") then return end
	local decor = light.Parent and Settings.Decor[light.Parent.Name] or false
	if not decor then return end
	tracked[light] = { enabled = light.Enabled }
	light.Destroying:Connect(function() tracked[light] = nil end)
end
for _, d in ipairs(workspace:GetDescendants()) do track(d) end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Light") then task.defer(track, d) end -- espera a que tenga su nombre y padre finales
end)

local function position(light)
	local p = light.Parent
	if p and p:IsA("BasePart") then return p.Position end
	if p and p:IsA("Attachment") then return p.WorldPosition end
	return nil
end

local _ = Players.LocalPlayer
while true do
	local camera = workspace.CurrentCamera
	if camera then
		local eye = camera.CFrame.Position
		local phone = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		for light, info in pairs(tracked) do
			local at = position(light)
			if at then
				if info.enabled then
					local want = not phone or (at - eye).Magnitude < Settings.PhoneLightDistance
					if light.Enabled ~= want then light.Enabled = want end
				end
			end
		end
	end
	task.wait(Settings.Every)
end
