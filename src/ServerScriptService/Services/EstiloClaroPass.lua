-- Estilo claro (2026-12-19, Config/Art.Claro; docs/GUIA_ESTILO_MAPA.md). Va al final, después de LobbyPlaza:
-- · lo que era ladrillo pasa a pared blanca/gris claro (lobby, rings y gym);
-- · pisos de madera grandes a duela oscura, zoclos y molduras de madera a gris oscuro, techo claro;
-- · rings: cuerdas de neón rojo/azul por esquina, lona de color, postes metálicos y franja de neón en la base;
-- · muro de los tableros gris oscuro (el neón de cada tablero lo pone LeaderboardService).
-- Solo visual: no cambia colisiones ni el combate.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Art = require(ReplicatedStorage.Config.Art)

local Pass = {}

local function isCharacter(d)
	local model = d:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(model) then return true end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return false
end

local function starts(name, list)
	for _, prefix in ipairs(list) do
		if string.sub(name, 1, #prefix) == prefix then return true end
	end
	return false
end

-- Cuerdas, lona, postes y base de un ring (FightService.buildRing).
local function paintRing(model, K)
	local lona = model:FindFirstChild("Lona")
	local platform = model:FindFirstChild("Plataforma")
	if not lona or not platform then return end
	local center = lona.Position
	lona.Color = K.Canvas
	-- El círculo del logo era rojo: sobre la lona coral no se leía.
	for _, d in ipairs(lona:GetDescendants()) do
		if d:IsA("Frame") and d.BackgroundTransparency < 1 and d.Parent:IsA("SurfaceGui") then d.BackgroundColor3 = K.Logo end
	end
	platform.Color, platform.Material = K.Platform, Enum.Material.Metal
	platform.Reflectance = 0.08
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("BasePart") then
			if d.Name == "Cuerda" then
				-- Lados junto a la esquina roja (jugador, +X/+Z) en rojo; los de la esquina azul en azul.
				local offset = d.Position - center
				local red = (math.abs(offset.X) > math.abs(offset.Z) and offset.X > 0) or (math.abs(offset.Z) >= math.abs(offset.X) and offset.Z > 0)
				d.Material, d.Color = Enum.Material.Neon, red and K.RopeRed or K.RopeBlue
				d.Size = Vector3.new(d.Size.X, K.RopeThickness, K.RopeThickness)
				d.CastShadow = false
			elseif d.Name == "Poste" or d.Name == "TapaPoste" then
				d.Color, d.Material, d.Reflectance = K.Post, Enum.Material.Metal, K.PostReflectance
			end
		end
	end
	-- Franja de neón alrededor de la base (sin luz: el brillo lo da el Bloom).
	if not model:FindFirstChild("BaseNeon") then
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "BaseNeon", model
		local size, bottom = platform.Size, platform.Position.Y - platform.Size.Y / 2
		local y = bottom + 0.35
		for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = "FranjaBase", true, false, false, false, false
			p.Material, p.Color = Enum.Material.Neon, K.Glow
			local along = side[1] == 0
			p.Size = along and Vector3.new(size.X + 0.12, K.GlowHeight, 0.12) or Vector3.new(0.12, K.GlowHeight, size.Z + 0.12)
			p.CFrame = CFrame.new(platform.Position.X + side[1] * (size.X / 2 + 0.03), y, platform.Position.Z + side[2] * (size.Z / 2 + 0.03))
			p.Parent = folder
			local top = p:Clone()
			top.Position = Vector3.new(p.Position.X, bottom + size.Y - 0.25, p.Position.Z)
			top.Parent = folder
		end
	end
end

function Pass.Apply()
	local K = Art.Claro
	if not K or not K.Enabled then return end
	for _, d in ipairs(workspace:GetDescendants()) do
		if not d:IsA("BasePart") or isCharacter(d) then continue end
		local name, size = d.Name, d.Size
		if d.Material == Enum.Material.Brick then
			d.Material, d.Color, d.MaterialVariant = K.WallMaterial, K.Wall, ""
		elseif starts(name, { "Zoclo", "Zocalo", "ZocloBisel" }) and (d.Material == Enum.Material.Wood or d.Material == Enum.Material.WoodPlanks) then
			d.Color, d.Material = K.Trim, Enum.Material.Metal
		elseif starts(name, { "Techo" }) and name ~= "TechoExpendedora" then
			d.Color = K.Ceiling
		elseif starts(name, { "Viga", "Travesano" }) then
			d.Color = K.Beam
		elseif d.Material == Enum.Material.WoodPlanks and size.Y < 2 and size.X * size.Z >= K.FloorMinArea then
			d.Color, d.MaterialVariant = K.Floor, K.FloorVariant or ""
		elseif name == "PanelTableros" or name == "CostadoTableros" then
			d.Color, d.Material = K.BoardWall, Enum.Material.Metal
		end
	end
	for _, model in ipairs(workspace:GetChildren()) do
		if model:IsA("Model") and model:FindFirstChild("Lona") and model:FindFirstChild("Plataforma") then
			paintRing(model, K.Ring)
		end
	end
end

return Pass
