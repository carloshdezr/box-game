-- Muebles de Blender (Config/Muebles, tools/ui/muebles_blender.py; 2026-12-19). Pone un mueble hecho de MeshParts
-- reusando el mismo modelo subido en cada copia (se carga una vez y se clona). Si el mueble todavía no tiene modelo
-- subido o no carga, Place regresa nil y quien lo llama arma los bloques de siempre. Solo escena.
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Muebles = require(ReplicatedStorage.Config.Muebles)

local Kit = {}
local rgb = Color3.fromRGB
-- Material y color de Roblox de cada pieza (el color se puede cambiar al ponerlo: colors[pieza]).
local LOOK = {
	Cuerpo = { Enum.Material.Metal, rgb(70, 84, 78) },
	Hierro = { Enum.Material.Metal, rgb(43, 38, 36) },
	Laton = { Enum.Material.Metal, rgb(196, 150, 82) },
	Madera = { Enum.Material.WoodPlanks, rgb(92, 62, 44) },
	Vidrio = { Enum.Material.Glass, rgb(210, 228, 238), 0.7 },
	Neon = { Enum.Material.Neon, rgb(255, 238, 210) },
	Cuero = { Enum.Material.Leather, rgb(150, 40, 34) },
	Marmol = { Enum.Material.Marble, rgb(36, 30, 28) },
	Botellas = { Enum.Material.Glass, rgb(160, 60, 50) },
	Asiento = { Enum.Material.Metal, rgb(150, 44, 40) },
	Cinta = { Enum.Material.Fabric, rgb(30, 30, 32) },
	Toalla = { Enum.Material.Fabric, rgb(220, 214, 200) },
}

local templates = {}
local function template(name)
	if templates[name] ~= nil then return templates[name] end
	local info = Muebles[name]
	local id = info and tonumber((tostring(info.Modelo or "")):match("%d+"))
	templates[name] = false
	if not id then return false end
	local ok, asset = pcall(InsertService.LoadAsset, InsertService, id)
	if not ok or not asset then
		warn("[MueblesKit] no cargó " .. name .. ": " .. tostring(asset))
		return false
	end
	-- Cada pieza por su nombre (<mueble>_<pieza>); el importador a veces agrega sufijos.
	local pieces = {}
	for _, d in ipairs(asset:GetDescendants()) do
		if d:IsA("MeshPart") then
			for group in pairs(info.Piezas) do
				if d.Name == name .. "_" .. group or d.Name:find("^" .. name .. "_" .. group) then pieces[group] = d end
			end
		end
	end
	if next(pieces) == nil then
		warn("[MueblesKit] " .. name .. " sin piezas reconocibles")
		return false
	end
	templates[name] = pieces
	return pieces
end

-- Pone el mueble con el piso en cframe (el frente hacia −Z de cframe). colors[pieza] cambia el color;
-- stretch (Vector3) estira el mueble (los asientos de grada a lo largo). Regresa el Model o nil.
function Kit.Place(parent, name, cframe, colors, stretch, collide)
	local pieces = template(name)
	if not pieces then return nil end
	stretch = stretch or Vector3.one
	local model = Instance.new("Model")
	model.Name = name
	for group, part in pairs(pieces) do
		local spec = Muebles[name].Piezas[group]
		local p = part:Clone()
		local look = LOOK[group] or { Enum.Material.Metal, rgb(120, 120, 120) }
		p.Name = name .. group
		p.Size = spec.Tam * stretch
		p.CFrame = cframe * CFrame.new(spec.Centro * stretch)
		p.Material, p.Color = look[1], colors and colors[group] or look[2]
		p.Transparency = look[3] or 0
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, collide == true and group ~= "Vidrio", false, collide == true, false
		p.Parent = model
	end
	model.Parent = parent
	return model
end

-- Solo Studio: usar piezas armadas en memoria (EditableMesh) para ver los muebles antes de subirlos.
function Kit.Preview(name, pieces)
	if game:GetService("RunService"):IsStudio() then templates[name] = pieces end
end

function Kit.Ready(name) return template(name) and true or false end

return Kit
