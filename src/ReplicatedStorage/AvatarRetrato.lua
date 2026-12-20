-- Avatar real de Roblox para las pantallas (2026-12-19, pedido de Carlos): VS, resultado y retratos de las barras
-- de vida muestran el avatar de cada jugador (ropa, cabeza, accesorios) armado con su HumanoidDescription.
-- En el ring se sigue peleando con el boxeador del juego; Beto (NPC) usa su propio aspecto.
-- Si el avatar no carga, queda el retrato de reserva (la miniatura oficial del avatar, o el boxeador).
-- Solo cliente y solo visual.
local Players = game:GetService("Players")

local Avatar = {}
local cache = {} -- userId → Model | false (falló) | "cargando"

-- Modelo del avatar (plantilla: no se debe modificar; clónalo o pásalo a CosmeticFigure, que hace su copia).
-- Bloquea mientras carga. Devuelve nil si el id no es de un jugador real o si falla.
function Avatar.Get(userId)
	if type(userId) ~= "number" or userId <= 0 then return nil end
	while cache[userId] == "cargando" do task.wait(0.1) end
	local known = cache[userId]
	if known ~= nil then return known or nil end
	cache[userId] = "cargando"
	local ok, model = pcall(function()
		local description = Players:GetHumanoidDescriptionFromUserIdAsync(userId)
		return Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	end)
	if ok and model then
		model.Name = "Avatar" .. userId
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("Animation") or d:IsA("BindableFunction") then d:Destroy() end
		end
		model.Archivable = true
		cache[userId] = model
	else
		cache[userId] = false
	end
	return cache[userId] or nil
end

-- Empieza a cargar sin esperar (al entrar al ring, para que el VS ya lo tenga).
function Avatar.Preload(userId)
	if type(userId) == "number" and userId > 0 and cache[userId] == nil then task.spawn(Avatar.Get, userId) end
end

-- ¿Ya está listo? (sin esperar)
function Avatar.Ready(userId)
	local known = cache[userId]
	return known and known ~= "cargando" and known or nil
end

-- Miniatura oficial del avatar (retrato de reserva). kind: "AvatarBust" | "AvatarHeadShot" | "Avatar".
function Avatar.Thumb(userId, kind)
	if type(userId) ~= "number" or userId <= 0 then return "" end
	return string.format("rbxthumb://type=%s&id=%d&w=420&h=420", kind or "AvatarBust", userId)
end

-- Retrato de busto en un ViewportFrame dentro de parent (barras de vida). Mientras carga muestra la miniatura;
-- si es Beto (userId nil) usa fallback (su modelo en el ring). red = mira hacia la izquierda.
function Avatar.Bust(parent, userId, fallback, red)
	local image = Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency, image.Size = "RetratoReserva", 1, UDim2.fromScale(1, 1)
	image.Image, image.ZIndex, image.Parent = Avatar.Thumb(userId, "AvatarHeadShot"), parent.ZIndex + 1, parent
	local view
	local function build(model)
		if not model or not parent.Parent then return end
		local Figure = require(game:GetService("ReplicatedStorage").CosmeticFigure)
		local ok, made = pcall(Figure.Corner, parent, model, red, { Avatar = userId ~= nil, Bust = true })
		if ok and made then
			view = made
			view.ZIndex = parent.ZIndex + 1
			image.Visible = false
		end
	end
	if userId then
		task.spawn(function() build(Avatar.Get(userId)) end)
	else
		image.Visible = false
		build(fallback)
	end
	return function()
		image:Destroy()
		if view then view:Destroy() end
	end
end

return Avatar
