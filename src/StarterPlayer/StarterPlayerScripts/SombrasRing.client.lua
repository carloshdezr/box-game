-- Sombras solo en el ring donde estás (2026-12-14, docs/OPCIONES_SALTO_VISUAL.md propuesta D).
-- Cada ring tiene 5 focos con sombra (4 de esquina y el cenital); con 8 rings eran 40 luces con sombra a la vez.
-- Aquí, en tu pantalla, solo el ring más cercano (si estás en él o junto a él) conserva las sombras: máximo 5.
-- Solo visual y solo en el cliente: el servidor y los demás jugadores no cambian.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local NEAR = 22 -- studs del centro del ring (14 de medio ring + orilla y escalones)
local CHECK = 0.4 -- segundos entre revisiones

local rings = {} -- [ring] = { lona = Part, lights = { Light } }

local active
local function register(ring)
	if rings[ring] then return end
	local entry = { lights = {} }
	rings[ring] = entry
	-- 2026-12-17: con streaming las lámparas llegan después que el ring; antes se quedaban con sombra (40 a la vez).
	local function add(d)
		if d:IsA("Light") and d.Shadows and not table.find(entry.lights, d) then
			table.insert(entry.lights, d)
			d.Shadows = ring == active
		end
	end
	for _, d in ipairs(ring:GetDescendants()) do add(d) end
	ring.DescendantAdded:Connect(add)
	entry.lona = ring:WaitForChild("Lona", 10)
end

for _, ring in ipairs(CollectionService:GetTagged("Ring")) do task.spawn(register, ring) end
CollectionService:GetInstanceAddedSignal("Ring"):Connect(function(ring) task.spawn(register, ring) end)
CollectionService:GetInstanceRemovedSignal("Ring"):Connect(function(ring) rings[ring] = nil end)

while true do
	task.wait(CHECK)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local best, bestDistance = nil, NEAR
	if root then
		for ring, entry in pairs(rings) do
			-- El centro se lee cada vez: el ring puede acomodarse después de llegar (antes no se detectaba ninguno).
			local center = entry.lona and entry.lona.Parent and entry.lona.Position or ring:GetPivot().Position
			local offset = (root.Position - center) * Vector3.new(1, 0, 1)
			if offset.Magnitude < bestDistance then best, bestDistance = ring, offset.Magnitude end
		end
	end
	if best ~= active then
		if active and rings[active] then
			for _, light in ipairs(rings[active].lights) do light.Shadows = false end
		end
		active = best
		if active then
			for _, light in ipairs(rings[active].lights) do light.Shadows = true end
		end
	end
end
