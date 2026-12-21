-- Portal del modo torneo (2026-12-21): arco dorado con el cinturón de campeón arriba, energía en pausa adentro, cadenas
-- con candado y el letrero «MODO TORNEO · PRÓXIMAMENTE». Al usarlo avisa «Los torneos llegan pronto». No lleva a
-- ningún lado todavía: cuando haya torneos, Config/Torneo.Activo = true y aquí se conecta la entrada (portal.Triggered).
-- Solo escena + aviso; sin luces reales (tope del mapa: 120).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Torneo)
local Sign = require(ReplicatedStorage.SignKit)

local Portal = {}

local GOLD, DARK, STONE = Color3.fromRGB(186, 144, 64), Color3.fromRGB(26, 24, 30), Color3.fromRGB(44, 40, 48)
local function part(parent, name, size, cframe, color, material, props)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = name, size, cframe, color, material or Enum.Material.Metal, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end

function Portal.Build()
	local P = Config.Portal
	local base = CFrame.new(P.Position) -- mira hacia +Z (hacia el pasillo)
	local half, height = P.Width / 2, P.PillarHeight
	local model = Instance.new("Model")
	model.Name = "PortalTorneo"
	model:SetAttribute("Activo", Config.Activo)
	-- Tarima de tres escalones de mármol oscuro con filo dorado.
	for i, size in ipairs({ Vector3.new(22, 0.5, 9), Vector3.new(19, 0.5, 7), Vector3.new(16, 0.5, 5) }) do
		local y = (i - 0.5) * 0.5
		part(model, "Tarima", size, base * CFrame.new(0, y, 0), Color3.fromRGB(30, 28, 32), Enum.Material.Marble, { CanCollide = true, CanQuery = true })
		part(model, "FiloTarima", Vector3.new(size.X + 0.1, 0.08, 0.12), base * CFrame.new(0, y + 0.22, size.Z / 2), GOLD, Enum.Material.Metal, { CastShadow = false })
	end
	local floor = 1.5
	-- Pilares de piedra oscura con capiteles, bandas y una ranura de energía apagada.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (half + 1.3)
		part(model, "Pilar", Vector3.new(2.6, height, 2.6), base * CFrame.new(x, floor + height / 2, 0), STONE, Enum.Material.Slate, { CanCollide = true })
		part(model, "BasePilar", Vector3.new(3.4, 1, 3.4), base * CFrame.new(x, floor + 0.5, 0), GOLD, Enum.Material.Metal)
		part(model, "Capitel", Vector3.new(3.4, 0.9, 3.4), base * CFrame.new(x, floor + height - 0.45, 0), GOLD, Enum.Material.Metal)
		for _, y in ipairs({ 3.5, 7 }) do
			part(model, "BandaPilar", Vector3.new(2.8, 0.3, 2.8), base * CFrame.new(x, floor + y, 0), GOLD, Enum.Material.Metal, { CastShadow = false })
		end
		part(model, "RanuraApagada", Vector3.new(0.3, height - 2.4, 0.12), base * CFrame.new(x, floor + height / 2, 1.33), Color3.fromRGB(120, 92, 40), Enum.Material.Neon, { CastShadow = false, Transparency = 0.45 })
	end
	-- Arco de medio punto en dovelas doradas.
	local radius, centerY = half + 1.3, floor + height
	local pieces = 14
	for k = 0, pieces - 1 do
		local a0, a1 = math.pi * k / pieces, math.pi * (k + 1) / pieces
		local mid = (a0 + a1) / 2
		local length = 2 * radius * math.sin((a1 - a0) / 2) + 0.15
		local cf = base * CFrame.new(math.cos(mid) * radius, centerY + math.sin(mid) * radius, 0) * CFrame.Angles(0, 0, mid + math.pi / 2)
		part(model, "Dovela", Vector3.new(length, 2.4, 2.8), cf, k % 2 == 0 and GOLD or GOLD:Lerp(DARK, 0.12), Enum.Material.Metal)
		part(model, "FiloArco", Vector3.new(length, 0.15, 0.1), cf * CFrame.new(0, -1.2, 1.4), Color3.fromRGB(120, 92, 40), Enum.Material.Neon, { CastShadow = false, Transparency = 0.45 })
	end
	part(model, "Clave", Vector3.new(2.2, 3, 3.1), base * CFrame.new(0, centerY + radius, 0.1), GOLD, Enum.Material.Metal)
	-- Energía en pausa: velo oscuro con brillo dorado apagado y chispas casi detenidas.
	local inner = half + 0.05
	local veil = part(model, "EnergiaPausa", Vector3.new(inner * 2, height, 0.2), base * CFrame.new(0, floor + height / 2, -0.2), Color3.fromRGB(46, 34, 70), Enum.Material.Glass, { Transparency = 0.25, CastShadow = false, CanCollide = true })
	part(model, "EnergiaPausaArco", Vector3.new(0.2, inner * 2, inner * 2), base * CFrame.new(0, centerY, -0.2) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(46, 34, 70), Enum.Material.Glass, { Shape = Enum.PartType.Cylinder, Transparency = 0.25, CastShadow = false })
	local glow = part(model, "BrilloPausa", Vector3.new(0.12, inner * 1.6, inner * 1.6), base * CFrame.new(0, centerY - 1.5, -0.05) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(150, 110, 40), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, Transparency = 0.82, CastShadow = false })
	local dust = Instance.new("ParticleEmitter")
	dust.Name, dust.Texture, dust.Rate, dust.Lifetime = "ChispasPausa", "rbxasset://textures/particles/sparkles_main.dds", 5, NumberRange.new(4, 6)
	dust.Speed, dust.TimeScale, dust.LightEmission, dust.SpreadAngle = NumberRange.new(0.2, 0.5), 0.25, 0.6, Vector2.new(180, 180)
	dust.Size, dust.Color, dust.Transparency = NumberSequence.new(0.3), ColorSequence.new(Color3.fromRGB(255, 200, 110)), NumberSequence.new(0.35)
	dust.Parent = glow
	-- Cadenas cruzadas y candado al centro.
	local lockY = floor + height * 0.62
	for _, angle in ipairs({ 38, -38 }) do
		for n = -6, 6 do
			local link = base * CFrame.new(0, lockY, 0.5) * CFrame.Angles(0, 0, math.rad(angle)) * CFrame.new(n * 1.05, 0, 0)
			part(model, "Eslabon", Vector3.new(1.1, 0.5, 0.18), link * CFrame.Angles(n % 2 == 0 and 0 or math.rad(90), 0, 0), Color3.fromRGB(70, 66, 72), Enum.Material.Metal, { CastShadow = false })
		end
	end
	local lock = base * CFrame.new(0, lockY - 0.4, 0.95)
	part(model, "Candado", Vector3.new(2.8, 2.4, 0.9), lock, GOLD, Enum.Material.Metal)
	part(model, "Cerradura", Vector3.new(0.45, 0.8, 0.1), lock * CFrame.new(0, -0.2, 0.46), DARK, Enum.Material.Metal)
	for _, x in ipairs({ -0.9, 0.9 }) do
		part(model, "ArgollaCandado", Vector3.new(0.4, 1.5, 0.4), lock * CFrame.new(x, 1.9, 0), Color3.fromRGB(170, 170, 176), Enum.Material.Metal)
	end
	part(model, "ArgollaCandado", Vector3.new(2.2, 0.4, 0.4), lock * CFrame.new(0, 2.65, 0), Color3.fromRGB(170, 170, 176), Enum.Material.Metal)
	-- Cinturón de campeón sobre la clave del arco.
	local belt = base * CFrame.new(0, centerY + radius + 2.6, 0.4)
	part(model, "Cinturon", Vector3.new(11, 1.7, 0.5), belt, Color3.fromRGB(24, 20, 20), Enum.Material.Leather)
	part(model, "FiloCinturon", Vector3.new(11.1, 0.18, 0.55), belt * CFrame.new(0, 0.8, 0), GOLD, Enum.Material.Metal)
	part(model, "FiloCinturon", Vector3.new(11.1, 0.18, 0.55), belt * CFrame.new(0, -0.8, 0), GOLD, Enum.Material.Metal)
	part(model, "PlacaCinturon", Vector3.new(0.6, 3.6, 3.6), belt * CFrame.new(0, 0, 0.25) * CFrame.Angles(0, math.rad(90), 0), GOLD, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	part(model, "CoronaPlaca", Vector3.new(0.3, 2.4, 2.4), belt * CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 214, 120), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	part(model, "JoyaCinturon", Vector3.new(0.8, 0.8, 0.3), belt * CFrame.new(0, 0, 0.8), Color3.fromRGB(200, 30, 40), Enum.Material.Glass)
	for _, x in ipairs({ -3.4, 3.4 }) do
		part(model, "PlacaLateral", Vector3.new(1.8, 1.8, 0.4), belt * CFrame.new(x, 0, 0.2), GOLD, Enum.Material.Metal)
	end
	-- Letrero «MODO TORNEO · PRÓXIMAMENTE» frente a la parte baja del portal.
	local signPart = part(model, "LetreroTorneo", Vector3.new(13, 2.8, 0.3), base * CFrame.new(0, floor + 2.6, 1.6), GOLD)
	Sign.Board(signPart, { Title = "MODO TORNEO", Detail = "PRÓXIMAMENTE", Icon = "Candado", Color = Color3.fromRGB(217, 160, 50) }, "Back", 50)
	-- Aviso al acercarse o al usarlo.
	local spot = part(model, "PuntoTorneo", Vector3.new(2, 2, 2), base * CFrame.new(0, floor + 3, 3), GOLD)
	spot.Transparency = 1
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "PortalTorneo", "Próximamente", "Modo torneo"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, P.PromptDistance, false
	prompt.Parent = spot
	model.Parent = workspace
	return model, prompt
end

function Portal.Start()
	local _, prompt = Portal.Build()
	-- El aviso «Los torneos llegan pronto» lo pone el cliente (Clasificacion.client) al acercarse o al usarlo.
	prompt.Triggered:Connect(function(player)
		if not Config.Activo then return end
		-- Aquí se conectará la entrada a los torneos.
	end)
end

return Portal
