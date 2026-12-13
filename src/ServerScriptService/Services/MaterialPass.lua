-- Texturas PBR propias (Config/Art.Variants). Las MaterialVariants son contenido fijo del lugar
-- (src/MaterialService/*.model.json vía default.project.json): un script en juego no puede crearlas
-- (BaseMaterial pide permiso de plugin). Aquí solo se ponen como reemplazo del material base en todo el juego.
-- Si alguna no existe en el lugar, ese material se queda como el de Roblox; nunca detiene el arranque.
local MaterialService = game:GetService("MaterialService")
local Art = require(game:GetService("ReplicatedStorage").Config.Art)

local MaterialPass = {}

function MaterialPass.Apply()
	local config = Art.Variants
	if not config or not config.Enabled then return end
	local missing = {}
	for _, v in ipairs(config.List) do
		local mv = MaterialService:FindFirstChild(v.Name)
		if mv and mv:IsA("MaterialVariant") then
			local ok, err = pcall(MaterialService.SetBaseMaterialOverride, MaterialService, v.Base, v.Name)
			if not ok then warn("[MaterialPass] " .. v.Name .. ": " .. tostring(err)) end
		else
			table.insert(missing, v.Name)
		end
	end
	if #missing > 0 then warn("[MaterialPass] faltan en MaterialService: " .. table.concat(missing, ", ")) end
end

return MaterialPass
