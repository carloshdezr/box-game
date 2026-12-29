-- Zona de espectadores de los rings (2026-12-28). Config en ReplicatedStorage/Config/Espectadores.lua.
-- Sobre las bancas que ya arma GymDecor (AreaEspectadores) pone:
--   · asientos de verdad (Seat invisibles) y un aviso «Sentarse» por banca (E en PC, tocar en celular);
--   · el letrero «ESPECTADORES» detrás de la fila de atrás;
--   · un puesto pequeño («PUESTO DEL RING») al final de las bancas, con aviso «Ver ofertas» (lo abre el cliente).
-- Cada CheckSeconds publica en el jugador el atributo Espectador = número del ring que está mirando (sentado en sus
-- asientos o de pie en su zona), o nil. Quien pelea nunca es espectador. Con Espectador puesto, ZoneService no le
-- pone modo pelea (camina, salta y la cámara es la normal) y MonetizationService manda la porra a ese ring.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Building = require(ReplicatedStorage.Config.Gym)
local Config = require(ReplicatedStorage.Config.Espectadores)
local SignKit = require(ReplicatedStorage.SignKit)

local Service = {}
local O = Building.Origin
local FLOOR = 0.5 -- igual que GymDecor
local zones = {} -- [ring] = { MinX, MaxX, MinZ, MaxZ }
local Wood = Color3.fromRGB(112, 78, 52)
local Gold = Color3.fromRGB(196, 150, 62)
local Steel = Color3.fromRGB(58, 62, 70)

local function part(parent, name, size, cframe, color, material, props)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cframe, true
	p.Color, p.Material, p.TopSurface, p.BottomSurface = color, material or Enum.Material.WoodPlanks, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end

-- Medidas de las bancas de un ring (las mismas fórmulas que GymDecor.viewing).
local function layout(info)
	local side = info.X < 0 and -1 or 1 -- lado del edificio; el ring queda hacia +side
	local stairsSide = -math.sin(math.rad(info.Turn or 0))
	local z = info.Z - stairsSide * Config.BenchZ
	local inner = math.abs(info.X) - info.Size / 2 -- orilla del ring del lado del pasillo
	local away = z > info.Z and 1 or -1 -- a lo largo de las bancas, alejándose del centro del ring
	return side, z, inner, away
end

local function buildRing(folder, index, info)
	local side, z, inner, away = layout(info)
	local model = Instance.new("Model")
	model.Name = "Espectadores" .. index
	model:SetAttribute("Ring", index)
	model.Parent = folder
	local ringCenter = O + Vector3.new(info.X, FLOOR + 4, info.Z)
	-- Asientos: invisibles sobre cada banca, mirando al ring. Sentarse al tocarlos es lo normal de Roblox.
	for row, spec in ipairs(Config.Rows) do
		local x = side * (inner - spec.Inset)
		local top = O.Y + FLOOR + spec.Height + 0.225
		local bench = Instance.new("Model")
		bench.Name, bench.Parent = "Banca" .. row, model
		for s = 1, Config.SeatsPerBench do
			local dz = (s - (Config.SeatsPerBench + 1) / 2) * Config.SeatSpacing
			local at = Vector3.new(O.X + x, top + 0.1, O.Z + z + dz)
			local seat = Instance.new("Seat")
			seat.Name, seat.Size, seat.Anchored = "Asiento", Vector3.new(1.6, 0.2, 1.6), true
			seat.CFrame = CFrame.lookAt(at, at + Vector3.new(side, 0, 0))
			seat.Transparency, seat.CanCollide, seat.CastShadow = 1, false, false
			seat:SetAttribute("RingEspectador", index)
			seat:SetAttribute("RingCentro", ringCenter)
			seat.Parent = bench
		end
		-- Aviso para sentarse (PC: E; celular: tocar). Va en el centro de la banca.
		local anchor = part(bench, "AvisoSentarse", Vector3.new(0.4, 0.4, 0.4), CFrame.new(O.X + x, top + 1.2, O.Z + z), Wood, nil,
			{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = "Sentarse", "Sentarse", "Espectadores · Ring " .. index
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = Config.PromptDistance, false, 0
		prompt:SetAttribute("EspectadorRing", index)
		prompt.Parent = anchor
		prompt.Triggered:Connect(function(player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 or humanoid.SeatPart or character:GetAttribute("EnPelea") then return end
			for _, seat in ipairs(bench:GetChildren()) do
				if seat:IsA("Seat") and not seat.Occupant then seat:Sit(humanoid) return end
			end
		end)
	end
	-- Letrero «ESPECTADORES»: dos postes delgados y la placa arriba, detrás de la fila de atrás (se lee de los dos lados).
	local sign = Config.Sign
	local sx = O.X + side * (inner - sign.Inset)
	local base = O.Y + FLOOR
	for _, dz in ipairs({ -sign.Width / 2 + 0.3, sign.Width / 2 - 0.3 }) do
		part(model, "PosteLetrero", Vector3.new(0.25, sign.Height, 0.25), CFrame.new(sx, base + sign.Height / 2, O.Z + z + dz), Steel, Enum.Material.Metal)
	end
	local board = part(model, "LetreroEspectadores", Vector3.new(sign.Width, sign.Tall, 0.2), CFrame.lookAt(Vector3.new(sx, base + sign.Height, O.Z + z),
		Vector3.new(sx - side, base + sign.Height, O.Z + z)), Gold, Enum.Material.Metal)
	SignKit.Board(board, { Color = Color3.fromRGB(255, 190, 60), Icon = sign.Icon, Title = sign.Title }, "Both", 60)
	-- Puesto: mostrador de madera con cubierta y una pantalla inclinada, al final de las bancas junto al pasillo.
	local stand = Config.Stand
	local px, pz = O.X + side * (inner - stand.Inset), O.Z + z + away * (Config.BenchLength / 2 + stand.BeyondBench)
	local face = Vector3.new(-side, 0, 0) -- mira al pasillo
	local look = CFrame.lookAt(Vector3.new(px, base, pz), Vector3.new(px, base, pz) + face)
	local kiosk = Instance.new("Model")
	kiosk.Name, kiosk.Parent = "Puesto", model
	part(kiosk, "Mostrador", Vector3.new(3.4, 2.6, 1.6), look * CFrame.new(0, 1.3, 0), Wood, Enum.Material.WoodPlanks)
	part(kiosk, "Cubierta", Vector3.new(3.7, 0.18, 1.9), look * CFrame.new(0, 2.69, 0), Color3.fromRGB(42, 40, 44), Enum.Material.Marble)
	part(kiosk, "Zoclo", Vector3.new(3.5, 0.25, 1.7), look * CFrame.new(0, 0.125, 0), Steel, Enum.Material.Metal)
	part(kiosk, "Filete", Vector3.new(3.42, 0.12, 0.06), look * CFrame.new(0, 2.2, -0.82), Gold, Enum.Material.Metal)
	part(kiosk, "PostePantalla", Vector3.new(0.2, 0.6, 0.2), look * CFrame.new(0, 3.05, 0.35), Steel, Enum.Material.Metal)
	local screen = part(kiosk, "Pantalla", Vector3.new(2.8, 1.5, 0.14), look * CFrame.new(0, 3.95, 0.35) * CFrame.Angles(math.rad(-12), 0, 0),
		Color3.fromRGB(18, 20, 26), Enum.Material.Glass, { CastShadow = false })
	local gui = SignKit.Surface(screen, Enum.NormalId.Front, 80)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency, holder.Size, holder.Parent = 1, UDim2.fromScale(1, 0.62), gui
	SignKit.Plate(holder, { Color = Color3.fromRGB(255, 190, 60), Icon = "Corona", Title = stand.Title, Height = 1.5 * 0.62 * 80 })
	local caption = SignKit.Text(gui, "Detalle", "Festejos · x2 Monedas · VIP", Color3.fromRGB(236, 241, 252), 2)
	caption.Position, caption.Size = UDim2.fromScale(0.06, 0.66), UDim2.fromScale(0.88, 0.26)
	local promptPart = part(kiosk, "AvisoPuesto", Vector3.new(0.4, 0.4, 0.4), look * CFrame.new(0, 3, -0.9), Wood, nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Puesto", "Ver ofertas", stand.Title
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = Config.PromptDistance, false, 0
	prompt:SetAttribute("PuestoRing", index) -- lo abre Espectadores.client (ProximityPromptService en el cliente)
	prompt.Parent = promptPart
	-- Zona de espectador (en x/z, relativa a Origin): del pasillo a la orilla del ring, a lo largo de las bancas.
	local corridor = Building.Corridor and Building.Corridor.HalfWidth or 10
	local a, b = side * (corridor + Config.ZoneFromCorridor), side * (inner - Config.ZoneToRing)
	local half = Config.BenchLength / 2 + Config.ZoneMarginZ
	zones[index] = { MinX = math.min(a, b), MaxX = math.max(a, b), MinZ = z - half, MaxZ = z + half }
end

-- ¿Qué ring está mirando? Sentado en un asiento de espectador o de pie en su zona. nil si pelea o no está en ninguna.
local function watching(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then return nil end
	if character:GetAttribute("EnPelea") or player:GetAttribute("EnPelea") then return nil end
	local seat = humanoid.SeatPart
	if seat and seat:GetAttribute("RingEspectador") then return seat:GetAttribute("RingEspectador"), true end
	local p = root.Position - O
	if p.Y > 10 then return nil end
	for index, zone in pairs(zones) do
		if p.X >= zone.MinX and p.X <= zone.MaxX and p.Z >= zone.MinZ and p.Z <= zone.MaxZ then return index, false end
	end
	return nil
end

function Service.Zone(index) return zones[index] end

function Service.Start()
	local folder = Instance.new("Folder")
	folder.Name = "Espectadores"
	for index, info in ipairs(Building.Rings) do buildRing(folder, index, info) end
	folder.Parent = workspace
	task.spawn(function()
		while true do
			for _, player in ipairs(Players:GetPlayers()) do
				local ring, seated = watching(player)
				if player:GetAttribute("Espectador") ~= ring then player:SetAttribute("Espectador", ring) end
				if player:GetAttribute("EspectadorSentado") ~= (seated or nil) then player:SetAttribute("EspectadorSentado", seated or nil) end
			end
			task.wait(Config.CheckSeconds)
		end
	end)
end

return Service
