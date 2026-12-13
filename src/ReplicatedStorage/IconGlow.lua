-- Aura de los guantes en la interfaz (2026-12-13): detrás del ícono de un guante Épico, Legendario o Mítico, rayos de
-- luz de su color que giran despacio y laten, destellos que parpadean alrededor y un brillo que recorre el ícono.
-- Todo con marcos nativos (sin imágenes). Cantidades por nivel en Config/Cosmetics → GloveTier[r].UI.
-- Un solo ciclo anima todos los íconos visibles; los que se destruyen salen solos.
local RunService = game:GetService("RunService")
local Cosmetics = require(script.Parent.Config.Cosmetics)

local IconGlow = {}
local active = {}

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(1, 0)
	c.Parent = parent
end

-- holder = marco del ícono; icon = ImageLabel del guante (para el brillo que lo recorre).
function IconGlow.Attach(holder, icon, item)
	local tier = item and Cosmetics.GloveTier[item.Rarity]
	local ui = tier and tier.UI
	if not ui then return end
	local color = item.FxColor or item.Glow or item.Color or Color3.new(1, 1, 1)
	local z = (icon and icon.ZIndex or 3) - 1
	local rays = Instance.new("Frame")
	rays.Name = "Rayos"
	rays.AnchorPoint, rays.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	rays.Size, rays.BackgroundTransparency, rays.ZIndex = UDim2.fromScale(1.25, 1.25), 1, z
	rays.Parent = holder
	-- Resplandor de fondo: círculo de su color con borde difuso (dos capas).
	for k, spec in ipairs({ { 0.95, 0.72 }, { 0.62, 0.55 } }) do
		local glow = Instance.new("Frame")
		glow.Name = "Resplandor" .. k
		glow.AnchorPoint, glow.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		glow.Size, glow.BorderSizePixel = UDim2.fromScale(spec[1], spec[1]), 0
		glow.BackgroundColor3, glow.BackgroundTransparency, glow.ZIndex = color, spec[2], z
		corner(glow)
		glow.Parent = holder
	end
	for k = 1, ui.Rays do
		local ray = Instance.new("Frame")
		ray.Name = "Rayo"
		ray.AnchorPoint, ray.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		ray.Size = UDim2.new(0, k % 2 == 0 and 5 or 9, 1, 0)
		ray.Rotation = (k - 1) * 180 / ui.Rays
		ray.BorderSizePixel, ray.BackgroundColor3, ray.ZIndex = 0, Color3.new(1, 1, 1):Lerp(color, 0.4), z
		corner(ray)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.55),
			NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(0.65, 0.55), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = ray
		ray.Parent = rays
	end
	local sparks = {}
	for k = 1, ui.Sparks do
		local s = Instance.new("Frame")
		s.Name = "Destello"
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		local a = k / ui.Sparks * math.pi * 2 + k
		local r = 0.36 + 0.1 * (k % 3)
		s.Position = UDim2.fromScale(0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r)
		s.Size, s.Rotation, s.BorderSizePixel = UDim2.fromOffset(7, 7), 45, 0
		s.BackgroundColor3, s.ZIndex = Color3.new(1, 1, 1):Lerp(color, 0.2), (icon and icon.ZIndex or 3) + 1
		s.Parent = holder
		table.insert(sparks, { frame = s, phase = k * 1.7 })
	end
	local shine
	if ui.Shine and icon and icon:IsA("ImageLabel") then
		shine = Instance.new("UIGradient")
		shine.Name = "BrilloRecorre"
		shine.Rotation = 25
		-- El degradado multiplica el color: el ícono queda un poco más oscuro salvo la banda blanca que lo cruza.
		local base = Color3.fromRGB(212, 212, 212)
		shine.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, base), ColorSequenceKeypoint.new(0.42, base),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.58, base), ColorSequenceKeypoint.new(1, base) })
		shine.Parent = icon
	end
	table.insert(active, { holder = holder, rays = rays, sparks = sparks, shine = shine, icon = icon, speed = 6 + ui.Rays, start = math.random() * 10 })
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for i = #active, 1, -1 do
		local a = active[i]
		if not a.holder.Parent then
			table.remove(active, i)
		elseif a.holder.AbsoluteSize.X > 0 and a.holder.Visible then
			local tt = t + a.start
			a.rays.Rotation = (tt * a.speed) % 360
			local pulse = (math.sin(tt * 2.4) + 1) / 2
			a.rays.Size = UDim2.fromScale(1.15 + 0.15 * pulse, 1.15 + 0.15 * pulse)
			for _, s in ipairs(a.sparks) do
				local k = math.max(0, math.sin(tt * 3 + s.phase))
				s.frame.BackgroundTransparency = 1 - k
				s.frame.Size = UDim2.fromOffset(3 + 7 * k, 3 + 7 * k)
			end
			if a.shine then a.shine.Offset = Vector2.new(((tt * 0.6) % 2.4) - 1.2, 0) end
		end
	end
end)

return IconGlow
