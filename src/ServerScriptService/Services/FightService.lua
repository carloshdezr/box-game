-- Fase 4: rings y pelea contra NPC. Desde 2026-12-08 hay varios rings (Config/Gym.lua → Rings), cada uno con
-- su propia pelea, su letrero LIBRE/OCUPADO y su fila: si está ocupado te formas y, al quedar libre, el
-- primero de la fila tiene el ring apartado unos segundos (Config/Fight.lua → QueueHoldSeconds).
-- Cada ring (Config/Gym.lua → Rings): plataforma, lona, cuerdas, 4 esquinas con banquito,
-- escalones y luces. Se sube por la esquina del jugador (sureste) y ahí sale «Pelear contra NPC».
-- La pelea: 3 rounds (Config/Fight.lua), campana, descanso en las esquinas, KO con conteo o decisión
-- por daño hecho. El NPC usa el mismo CombatService que el jugador (NpcBrain solo aprieta los botones).
-- La vida del ring es el atributo Vida (no la del Humanoid); perder no quita stats.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Fight)
local CombatConfig = require(ReplicatedStorage.Config.Combat)
local Shared = require(ReplicatedStorage.BoxerCombat)
local Building = require(ReplicatedStorage.Config.Gym)
local SignKit = require(ReplicatedStorage:WaitForChild("SignKit"))
local Theme = require(ReplicatedStorage.Config.Theme)
local Rig = require(ReplicatedStorage.BoxerRig)
local Brain = require(script.Parent.NpcBrain)
local Economy = require(script.Parent.EconomyService) -- festejos de victoria (Config/Cosmetics → Emotes)
local Cosmetics = require(ReplicatedStorage.Config.Cosmetics)
local Fight = {}
local combat
local rings = {} -- un registro por ring: piezas, posiciones, pelea en curso (r.fight) y fila (r.queue)

---------------------------------------------------------------- construcción del ring
local function part(parent, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cframe, true
	p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function buildRing(info, index)
	local old = workspace:FindFirstChild(info.Name)
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = info.Name
	local ring = { index = index, queue = {} }
	local center = Building.Origin + Vector3.new(info.X, info.Y or 0.5, info.Z) -- 0.5 = encima del piso
	local half = info.Size / 2 - 3 -- media lona (11)
	local height = 3 -- altura de la lona sobre el piso
	local palette = Theme.Gym
	local top = center.Y + height
	ring.center, ring.name = Vector3.new(center.X, top, center.Z), "Ring " .. index -- (porras: Fight.CheerRing)
	local platform = part(model, "Plataforma", Vector3.new(half * 2 + 2, height, half * 2 + 2), CFrame.new(center + Vector3.new(0, height / 2, 0)), palette.Navy)
	local lona = part(model, "Lona", Vector3.new(half * 2, 0.2, half * 2), CFrame.new(center.X, top + 0.1, center.Z), palette.Canvas, Enum.Material.Fabric)
	-- Logo del club en la lona y en el faldón de los cuatro lados (revisión visual).
	local function gui(target, face, pixels, light)
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, pixels
		g.LightInfluence = light and 0 or 1
		g.Parent = target
		return g
	end
	local function label(parent, text, size, position, color, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Text, l.TextScaled = 1, text, true
		l.Size, l.Position, l.TextColor3 = size, position, color
		l.Font = font or Enum.Font.MontserratBlack
		l.Parent = parent
		local outline = Instance.new("UIStroke")
		outline.Color, outline.Thickness, outline.Parent = Color3.fromRGB(10, 12, 24), 3, l
		return l
	end
	local canvas = gui(lona, Enum.NormalId.Top, 24)
	local circle = Instance.new("Frame")
	circle.AnchorPoint, circle.Position, circle.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.42, 0.42)
	circle.BackgroundColor3, circle.BorderSizePixel = palette.AccentRed, 0
	circle.Parent = canvas
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(1, 0), circle
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Color, ringStroke.Thickness, ringStroke.Parent = palette.Gold, 10, circle
	SignKit.Sprite(circle, "StatFuerza", UDim2.fromScale(0.5, 0.42), UDim2.fromScale(0.5, 0.29))
	label(circle, "JAB LEGENDS", UDim2.fromScale(0.84, 0.24), UDim2.fromScale(0.08, 0.5), Color3.new(1, 1, 1))
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
		local apron = gui(platform, face, 20)
		local bar = Instance.new("Frame")
		bar.BorderSizePixel, bar.BackgroundColor3, bar.Size = 0, palette.AccentRed, UDim2.new(1, 0, 0.14, 0)
		bar.Parent = apron
		label(apron, "JAB LEGENDS", UDim2.fromScale(0.7, 0.6), UDim2.fromScale(0.15, 0.25), palette.Gold)
	end
	-- Tapete azul alrededor del ring (en el piso).
	part(model, "TapeteRing", Vector3.new(half * 2 + 6, 0.08, half * 2 + 6), CFrame.new(center.X, center.Y + 0.04, center.Z), palette.AccentBlue, Enum.Material.Rubber).CanCollide = false
	-- Esquinas: jugador (rojo, sureste), NPC (azul, noroeste) y neutrales (blancas).
	local corners = {
		{ name = "Jugador", x = 1, z = 1, color = palette.Saco },
		{ name = "Rival", x = -1, z = -1, color = Color3.fromRGB(60, 110, 230) },
		{ name = "Neutral", x = 1, z = -1, color = Color3.fromRGB(240, 240, 240) },
		{ name = "Neutral", x = -1, z = 1, color = Color3.fromRGB(240, 240, 240) },
	}
	ring.corners = {}
	for _, c in ipairs(corners) do
		local at = Vector3.new(center.X + c.x * half, top, center.Z + c.z * half)
		local post = part(model, "Poste", Vector3.new(5, 0.6, 0.6), CFrame.new(at + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), palette.Metal, Enum.Material.Metal)
		post.Shape = Enum.PartType.Cylinder
		part(model, "Almohadilla", Vector3.new(0.9, 3.6, 0.9), CFrame.new(at + Vector3.new(0, 2.6, 0)), c.color, Enum.Material.Leather)
		part(model, "TapaPoste", Vector3.new(1, 0.3, 1), CFrame.new(at + Vector3.new(0, 5.05, 0)), palette.Gold, Enum.Material.Metal)
		-- Banquito dentro de la esquina.
		local stoolAt = at - Vector3.new(c.x, 0, c.z) * 1.6
		local seat = part(model, "Banquito", Vector3.new(0.3, 1.5, 1.5), CFrame.new(stoolAt + Vector3.new(0, 1.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), palette.Dark)
		seat.Shape, seat.CanCollide = Enum.PartType.Cylinder, false
		local leg = part(model, "PataBanquito", Vector3.new(0.3, 1.1, 0.3), CFrame.new(stoolAt + Vector3.new(0, 0.6, 0)), palette.Metal)
		leg.CanCollide = false
		if c.name ~= "Neutral" then
			-- Dónde se para el peleador en su esquina (mirando al centro).
			local spot = at - Vector3.new(c.x, 0, c.z) * 3.4
			ring.corners[c.name] = CFrame.lookAt(spot, Vector3.new(center.X, spot.Y, center.Z))
		end
	end
	-- Cuerdas: tres alturas, de poste a poste (se puede pasar entre ellas; las paredes invisibles cierran en la pelea).
	for _, h in ipairs({ 1.4, 2.6, 3.8 }) do
		for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
			local at = Vector3.new(center.X + side[1] * half, top + h, center.Z + side[2] * half)
			-- Cuerdas redondas: rojo, blanco y azul de arriba abajo.
			local turn = side[1] == 0 and CFrame.identity or CFrame.Angles(0, math.pi / 2, 0)
			local color = h == 3.8 and palette.AccentRed or h == 2.6 and Color3.fromRGB(245, 245, 245) or palette.AccentBlue
			local rope = part(model, "Cuerda", Vector3.new(half * 2, 0.26, 0.26), CFrame.new(at) * turn, color)
			rope.Shape, rope.CanCollide = Enum.PartType.Cylinder, false
		end
	end
	-- Paredes invisibles a la altura de las cuerdas, siempre sólidas: nadie se mete al ring caminando.
	-- Los peleadores entran y salen solo por el sistema del ring (place / exitRing).
	ring.walls = {}
	for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
		-- 2026-12-13: 16 de alto y 1.2 de grueso (antes 8 × 0.4): el vuelo del remate no las salta ni las cruza.
		local at = Vector3.new(center.X + side[1] * (half + 0.7), top + 8, center.Z + side[2] * (half + 0.7))
		local size = side[1] == 0 and Vector3.new(half * 2 + 2.6, 16, 1.2) or Vector3.new(1.2, 16, half * 2 + 2.6)
		local wall = part(model, "MuroRing", size, CFrame.new(at), Color3.new(1, 1, 1))
		wall.Transparency, wall.CanCollide, wall.CanQuery = 1, true, false
		table.insert(ring.walls, wall)
	end
	-- Escalones en la esquina del jugador (bajan hacia el sur) con rampa invisible para caminar.
	local stepsX = center.X + half - 1.5
	local edge = center.Z + half + 1 -- borde sur de la plataforma
	local count = 6
	for i = 1, count do
		local h = height * (count - i + 1) / count
		local step = part(model, "Escalon", Vector3.new(3, h, 0.8), CFrame.new(stepsX, center.Y + h / 2, edge + (i - 0.5) * 0.8), palette.Steel, Enum.Material.DiamondPlate)
		step.CanCollide = false
	end
	-- Barandales de los escalones.
	for _, dx in ipairs({ -1.6, 1.6 }) do
		local rail = part(model, "Barandal", Vector3.new(0.18, 0.18, count * 0.8 + 0.6), CFrame.new(stepsX + dx, center.Y + height / 2 + 2.2, edge + count * 0.4)
			* CFrame.Angles(math.atan2(height, count * 0.8), 0, 0), palette.Gold, Enum.Material.Metal)
		rail.CanCollide = false
		for _, z in ipairs({ edge + 0.2, edge + count * 0.8 - 0.2 }) do
			local y = center.Y + height * (1 - (z - edge) / (count * 0.8))
			part(model, "PosteBarandal", Vector3.new(0.18, 2.2, 0.18), CFrame.new(stepsX + dx, y + 1.1, z), palette.Gold, Enum.Material.Metal).CanCollide = false
		end
	end
	local run = count * 0.8
	local ramp = Instance.new("WedgePart")
	ramp.Name, ramp.Anchored, ramp.Transparency = "RampaEscalones", true, 1
	ramp.Size = Vector3.new(3, height, run)
	ramp.CFrame = CFrame.new(stepsX, center.Y + height / 2, edge + run / 2) * CFrame.Angles(0, math.rad(180), 0)
	ramp.Parent = model
	ring.outside = CFrame.lookAt(Vector3.new(stepsX, center.Y + 3, edge + run + 2), Vector3.new(stepsX, center.Y + 3, edge + run + 10))
	-- Entrada: en la esquina del jugador, arriba de los escalones.
	local entry = part(model, "EntradaRing", Vector3.new(2, 2, 2), CFrame.new(stepsX, top + 1.5, center.Z + half - 0.8), palette.Trim)
	entry.Transparency, entry.CanCollide = 1, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Pelear", "Pelear contra NPC", "Ring"
	prompt.KeyboardKeyCode, prompt.HoldDuration, prompt.MaxActivationDistance = Config.PromptKey, 0.3, 8
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- lo dibuja Prompts.client.lua con el estilo del club
	prompt.Parent = entry
	ring.prompt = prompt
	-- Estructura de focos sobre el ring: marco cuadrado colgado del techo con cuatro focos fuertes
	-- apuntando al centro y uno cenital (valores en Config/Lighting.lua → RingSpots).
	local Spots = require(ReplicatedStorage.Config.Lighting).RingSpots
	local trussY = top + Spots.Height
	local trussHalf = half - 1
	for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
		local size = side[1] == 0 and Vector3.new(trussHalf * 2 + 0.8, 0.8, 0.8) or Vector3.new(0.8, 0.8, trussHalf * 2 + 0.8)
		part(model, "Estructura", size, CFrame.new(center.X + side[1] * trussHalf, trussY, center.Z + side[2] * trussHalf), palette.Steel, Enum.Material.DiamondPlate).CanCollide = false
	end
	for _, c in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }) do
		local cornerTop = Vector3.new(center.X + c[1] * trussHalf, trussY, center.Z + c[2] * trussHalf)
		-- Cable hasta el techo (Config/Gym → WallHeight).
		local cable = math.max(Building.Origin.Y + Building.WallHeight - cornerTop.Y, 1)
		part(model, "CableLampara", Vector3.new(0.22, cable, 0.22), CFrame.new(cornerTop + Vector3.new(0, cable / 2, 0)), palette.Dark).CanCollide = false
		local aim = CFrame.lookAt(cornerTop - Vector3.new(0, 0.9, 0), Vector3.new(center.X, top, center.Z))
		local lamp = part(model, "Lampara", Vector3.new(1.4, 1.4, 1.8), aim, palette.Dark, Enum.Material.Metal)
		lamp.CanCollide = false
		local glow = part(model, "Foco", Vector3.new(1.1, 1.1, 0.1), aim * CFrame.new(0, 0, -0.92), Color3.fromRGB(255, 246, 222), Enum.Material.Neon)
		glow.CanCollide = false
		-- Ring VIP: solo el foco cenital da luz (el mapa está en el tope de 120 luces); las lámparas quedan de adorno.
		if not info.VIP then
			local light = Instance.new("SpotLight")
			light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Front, Spots.Angle, Spots.Range, Spots.Brightness
			light.Color, light.Shadows = Spots.Color, Spots.Shadows
			light.Parent = lamp
		end
	end
	local overhead = part(model, "FocoCenital", Vector3.new(2.4, 0.3, 2.4), CFrame.new(center.X, trussY + 1, center.Z), Color3.fromRGB(255, 246, 222), Enum.Material.Neon)
	overhead.CanCollide = false
	for _, side in ipairs({ { 1, 0 }, { -1, 0 } }) do
		part(model, "BrazoCenital", Vector3.new(trussHalf, 0.4, 0.4), CFrame.new(center.X + side[1] * trussHalf / 2, trussY + 1, center.Z), palette.Steel, Enum.Material.Metal).CanCollide = false
	end
	local down = Instance.new("SpotLight")
	down.Face, down.Angle, down.Range, down.Brightness = Enum.NormalId.Bottom, Spots.OverheadAngle, Spots.Range, Spots.OverheadBrightness
	down.Color, down.Shadows = Spots.Color, true
	down.Parent = overhead
	-- Letrero estilo juegos populares (SignKit): placa dorada «RING n» con medallón de guante y, debajo, una
	-- píldora con el estado (LIBRE / OCUPADO / APARTADO · fila) que cambia de color.
	local board = part(model, "LetreroRing", Vector3.new(8.4, 3.4, 0.3), CFrame.new(center.X, top + 10.5, center.Z + half + 1.5), palette.Gold)
	board.Transparency, board.CastShadow, board.CanCollide, board.CanQuery = 1, false, false, false
	local PPS = 40
	local gui = SignKit.Surface(board, Enum.NormalId.Back, PPS)
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.Size = "Nombre", 1, UDim2.fromScale(1, 0.62)
	holder.Parent = gui
	SignKit.Plate(holder, { Color = Color3.fromRGB(255, 190, 60), Icon = "StatFuerza", Title = info.VIP and "RING VIP · PRIVADO" or index == Config.PracticeRing and ("RING " .. index .. " · PRÁCTICA") or ("RING " .. index .. " · JUGADORES"), Height = 3.4 * 0.62 * PPS })
	local pill = Instance.new("TextLabel")
	pill.Name, pill.AnchorPoint, pill.Position = "Estado", Vector2.new(0.5, 0), UDim2.fromScale(0.55, 0.66)
	pill.Size, pill.BorderSizePixel = UDim2.fromScale(0.62, 0.3), 0
	pill.Font, pill.TextScaled, pill.TextColor3 = Enum.Font.MontserratBlack, true, Color3.new(1, 1, 1)
	pill.Parent = gui
	SignKit.Skin(pill, "BotonVerde", 14)
	pill.ZIndex = 3
	local pillText = Instance.new("UIStroke")
	pillText.ApplyStrokeMode, pillText.Color, pillText.Thickness, pillText.Parent = Enum.ApplyStrokeMode.Contextual, Color3.fromRGB(16, 18, 32), 3, pill
	local pillLimit = Instance.new("UITextSizeConstraint")
	pillLimit.MaxTextSize, pillLimit.Parent = 22, pill
	-- Foco de color en lo alto del poste de la esquina del jugador: verde libre, rojo ocupado.
	local lamp = part(model, "LuzEstado", Vector3.new(1.2, 1.2, 1.2), CFrame.new(center.X + half, top + 6, center.Z + half), Color3.fromRGB(80, 220, 120), Enum.Material.Neon)
	lamp.Shape, lamp.CanCollide, lamp.CanQuery = Enum.PartType.Ball, false, false
	ring.statusPill, ring.statusLamp = pill, lamp
	local fighters = Instance.new("Folder")
	fighters.Name, fighters.Parent = "Peleadores", model
	ring.model, ring.center, ring.half, ring.top, ring.fighters = model, Vector3.new(center.X, top, center.Z), half, top, fighters
	model:SetAttribute("Estado", "Libre")
	model:SetAttribute("EsRing", true)
	model:SetAttribute("Numero", index)
	model:SetAttribute("Fila", 0)
	CollectionService:AddTag(model, "Ring")
	-- El ring se arma con los escalones al sur y luego se gira sobre su centro (Turn en grados; Flip = 180)
	-- para que escalones, letrero y salida den al pasillo. Las posiciones guardadas se giran igual.
	local degrees = info.Turn or (info.Flip and 180) or 0
	if degrees ~= 0 then
		local pivot = CFrame.new(center.X, center.Y, center.Z)
		local turn = pivot * CFrame.Angles(0, math.rad(degrees), 0) * pivot:Inverse()
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then p.CFrame = turn * p.CFrame end
		end
		for name, cf in pairs(ring.corners) do ring.corners[name] = turn * cf end
		ring.outside = turn * ring.outside
		ring.turn = turn
	end
	ring.turn = ring.turn or CFrame.identity
	-- Ring de práctica (contra el NPC) o de jugadores (tapetes de emparejamiento enfrente).
	-- Ring VIP (2026-12-21, sala VIP): contra Beto con el aviso «Pelear» y con amigos en sus tapetes, sin fila.
	ring.vip = info.VIP == true
	model:SetAttribute("VIP", ring.vip or nil)
	ring.practice = index == Config.PracticeRing or ring.vip
	if not ring.practice or ring.vip then
		if not ring.vip then prompt.Enabled = false end
		local mm = table.clone(Config.Matchmaking)
		mm.Forward = info.Forward or mm.Forward
		ring.pads = {}
		for i, sideName in ipairs({ "Rojo", "Azul" }) do
			local color = i == 1 and mm.Red or mm.Blue
			-- Del lado de los escalones (las bancas están del otro lado), igual en las dos columnas.
			local at = ring.turn * CFrame.new(center.X + mm.Sides[i], center.Y + mm.PadSize.Y / 2, center.Z + mm.Forward)
			local pad = part(model, "Tapete" .. sideName, mm.PadSize, at, color, Enum.Material.Fabric)
			pad.CanCollide = false
			-- Orilla clara y letrero en el piso: «ROJO» / «AZUL» y el número del ring.
			local rim = part(model, "OrillaTapete", mm.PadSize + Vector3.new(0.6, -0.1, 0.6), at - Vector3.new(0, 0.03, 0), Color3.fromRGB(235, 225, 200), Enum.Material.Fabric)
			rim.CanCollide = false
			local g = Instance.new("SurfaceGui")
			g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 1
			g.Parent = pad
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency, holder.Size = 1, UDim2.fromScale(1, 1)
			holder.Rotation = 90 -- se lee de frente desde el pasillo
			holder.Parent = g
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency, l.Size, l.Position = 1, UDim2.fromScale(0.9, 0.5), UDim2.fromScale(0.05, 0.12)
			l.Text, l.TextScaled, l.Font, l.TextColor3 = i == 1 and "ROJO" or "AZUL", true, Enum.Font.MontserratBlack, Color3.fromRGB(255, 245, 225)
			l.Parent = holder
			local sub = l:Clone()
			sub.Text, sub.Size, sub.Position = ring.vip and "RING VIP" or "RING " .. index, UDim2.fromScale(0.8, 0.26), UDim2.fromScale(0.1, 0.64)
			sub.Parent = holder
			for _, t in ipairs({ l, sub }) do
				local stroke = Instance.new("UIStroke")
				stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromRGB(20, 16, 24), 3, t
			end
			pad:SetAttribute("Lado", sideName)
			ring.pads[sideName] = pad
		end
		-- Cuenta regresiva sobre los tapetes (la ven todos los que estén cerca).
		local mid = (ring.pads.Rojo.Position + ring.pads.Azul.Position) / 2
		local anchor = part(model, "CuentaTapetes", Vector3.new(1, 1, 1), CFrame.new(mid + Vector3.new(0, 5, 0)), Color3.new(1, 1, 1))
		anchor.Transparency, anchor.CanCollide, anchor.CanQuery = 1, false, false
		local bb = Instance.new("BillboardGui")
		-- Tamaño en studs y sin AlwaysOnTop: así se ve en todos los dispositivos y no tapa el resto de la interfaz.
		bb.Name, bb.Size, bb.AlwaysOnTop, bb.MaxDistance = "Cuenta", UDim2.fromScale(6, 3), false, 80
		bb.Parent = anchor
		local text = Instance.new("TextLabel")
		text.BackgroundTransparency, text.Size, text.TextScaled, text.Font = 1, UDim2.fromScale(1, 1), true, Enum.Font.MontserratBlack
		text.TextColor3, text.Text = Color3.fromRGB(255, 214, 90), ""
		text.Parent = bb
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromRGB(20, 16, 24), 4, text
		ring.countdownLabel = text
		ring.mm = {}
	end
	model.Parent = workspace
	return ring
end

---------------------------------------------------------------- letrero LIBRE / OCUPADO y fila
local FreeColor, BusyColor, HeldColor = Color3.fromRGB(70, 200, 110), Color3.fromRGB(225, 70, 70), Color3.fromRGB(240, 170, 40)
local function updateSign(r)
	-- Quita de la fila a quien ya se fue o está peleando en otro ring.
	for i = #r.queue, 1, -1 do
		local queued = r.queue[i]
		if queued.Parent ~= Players or queued:GetAttribute("EnPelea") then table.remove(r.queue, i) end
	end
	local busy = r.fight ~= nil
	local held = not busy and r.hold and r.hold.untilTime > os.clock()
	local text = busy and "OCUPADO" or held and "APARTADO" or "LIBRE"
	if #r.queue > 0 then text ..= " · FILA " .. #r.queue end
	if r.pads and not busy then
		local waiting = (r.mm.Rojo and 1 or 0) + (r.mm.Azul and 1 or 0)
		text = waiting == 0 and "LIBRE · PÁRATE EN UN TAPETE" or waiting == 1 and "FALTA 1 RIVAL" or "¡A PELEAR!"
	end
	r.statusPill.Text = text
	SignKit.Skin(r.statusPill, busy and "BotonRojo" or held and "BotonNaranja" or "BotonVerde", 14)
	r.statusLamp.Color = busy and BusyColor or held and HeldColor or FreeColor
	r.model:SetAttribute("Fila", #r.queue)
	r.prompt.ActionText = r.vip and "Pelear contra Beto" or busy and "Formarse en la fila" or "Pelear contra NPC"
	r.prompt.ObjectText = r.vip and "Ring VIP" or r.practice and ("Ring " .. r.index .. " · Práctica") or ("Ring " .. r.index)
end

function Fight.BuildRing()
	for index, info in ipairs(Building.Rings) do
		rings[index] = buildRing(info, index)
		updateSign(rings[index])
	end
	-- Ring privado de la sala VIP (Config/Monetizacion → VIPRoom.Ring). Se llama Ring<n> como los demás (Finisher).
	local room = require(ReplicatedStorage.Config.Monetizacion).VIPRoom
	if room and room.Ring then
		local index = #rings + 1
		local at = room.Origin + Vector3.new(room.Ring.X, 0, room.Ring.Z) - Building.Origin
		rings[index] = buildRing({ Name = "Ring" .. index, X = at.X, Y = at.Y, Z = at.Z, Size = 28, VIP = true, Forward = room.Ring.Forward }, index)
		updateSign(rings[index])
	end
	return rings
end

---------------------------------------------------------------- pelea
-- Cada pelea vive en su ring: f = r.fight = { ring = r, player, character, npc, brain, round, damage, ... }.
local function setState(r, state, ends)
	r.model:SetAttribute("Estado", state)
	r.model:SetAttribute("Fin", ends)
end

local function bell(r)
	r.model:SetAttribute("Campana", workspace:GetServerTimeNow())
end

local function walls(r, on)
	-- Siempre cerradas: se ignora «on» (antes se abrían al terminar la pelea y cualquiera podía entrar).
	for _, wall in ipairs(r.walls) do wall.CanCollide = true end
end

-- Salida del ring al terminar: fundido en la pantalla del jugador y aparece junto a los escalones.
-- Si ese lugar está ocupado prueba a los lados; si no hay espacio, al spawn.
local function exitSpot(r, character)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local base = r.outside
	for _, dx in ipairs({ 0, 3, -3, 6, -6 }) do
		local spot = base * CFrame.new(dx, 0, 0)
		local hits = workspace:GetPartBoundsInBox(spot * CFrame.new(0, 1.5, 0), Vector3.new(2.5, 4, 2.5), params)
		local blocked = false
		for _, hit in ipairs(hits) do
			if hit.CanCollide and hit.Transparency < 1 or hit.Parent:FindFirstChildOfClass("Humanoid") then blocked = true break end
		end
		if not blocked then return spot end
	end
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	return spawn and spawn.CFrame * CFrame.new(0, 3, 0) or base
end

local function exitRing(r, player, character, extraDelay)
	player:SetAttribute("TransicionRing", workspace:GetServerTimeNow())
	-- extraDelay: en PvP el segundo sale un poco después para que exitSpot vea ocupado el primer lugar.
	task.delay((Config.ExitFadeSeconds or 0.35) + (extraDelay or 0), function()
		if player.Parent ~= Players or player.Character ~= character or not character.Parent then return end
		if character:GetAttribute("EnPelea") then return end -- ya empezó otra pelea
		local spot = exitSpot(r, character)
		character:PivotTo(spot + Vector3.new(0, 1.5, 0))
	end)
end

local function insideRing(r, position)
	local offset = position - r.center
	return math.abs(offset.X) <= r.half + 1 and math.abs(offset.Z) <= r.half + 1 and offset.Y > -2
end

local function place(r, character, cframe)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return end
	local y = r.top + 0.2 + humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(CFrame.new(cframe.Position.X, y, cframe.Position.Z) * cframe.Rotation)
end

local function pause(f, on)
	for _, fighter in ipairs({ f.player, f.npc }) do
		local character = combat.CharacterOf(fighter)
		if character then character:SetAttribute("PeleaPausa", on or nil) end
		if on then combat.Block(fighter, false) end
	end
	if f.brain then f.brain:SetActive(not on) end
end

-- Daño de un golpe limpio según los stats: más Fuerza del que pega, menos con la Defensa del que recibe.
local function cleanDamage(attacker, defender, punch)
	local strength = attacker:GetAttribute("Fuerza") or 1
	local defense = defender:GetAttribute("Defensa") or 1
	return CombatConfig.PunchDamage[punch] * Config.DamageScale * (1 + strength / Config.FuerzaDivisor) / (1 + defense / Config.DefensaDivisor)
end

local function vida(fighter)
	return combat.CharacterOf(fighter):GetAttribute("Vida") or 0
end

-- Pelea en la que está este peleador (jugador o NPC), en cualquier ring.
local function fightOf(fighter)
	for _, r in ipairs(rings) do
		local f = r.fight
		if f and (f.player == fighter or f.npc == fighter) then return f end
	end
	return nil
end

---------------------------------------------------------------- resultado y revancha (2026-12-18)
-- La pantalla de resultado (ResultadoPelea.client) recibe todo por este aviso. La revancha se pide con el botón:
-- contra Beto empieza otra pelea en el mismo ring; en PvP, cuando los dos la piden.
local resultEvent, rematchEvent
local lastFight = {} -- [player] = { ring, rival (jugador o nil), untilTime, wants = {} }
function Fight.Report(player, payload)
	local r = rings[payload.Ring]
	local rival = nil
	if payload.Modo == "PvP" then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.DisplayName == payload.Rival then rival = other end
		end
	end
	local entry = { ring = r, rival = rival, untilTime = os.clock() + Config.ResultSeconds + Config.RematchSeconds, wants = {} }
	-- En PvP los dos comparten el mismo registro para juntar las dos peticiones.
	local shared = rival and lastFight[rival]
	if shared and shared.rival == player and shared.ring == r then entry = shared end
	lastFight[player] = entry
	if resultEvent then resultEvent:FireClient(player, payload) end
end

local function say(player, text)
	ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", text)
end
local function onRematch(player)
	local entry = lastFight[player]
	if not entry or os.clock() > entry.untilTime or not entry.ring then return end
	entry.wants[player] = true
	if entry.rival then
		if entry.rival.Parent ~= Players then
			say(player, "Tu rival ya se fue")
			return
		end
		if not entry.wants[entry.rival] then
			resultEvent:FireClient(entry.rival, { RevanchaPedida = player.DisplayName })
			say(player, "Esperando a que " .. entry.rival.DisplayName .. " acepte la revancha")
			return
		end
	end
	lastFight[player] = nil
	if entry.rival then lastFight[entry.rival] = nil end
	-- Espera a que termine de salir del ring (la pelea anterior se limpia ResultSeconds después del final).
	task.spawn(function()
		local deadline = os.clock() + Config.ResultSeconds + 3
		while os.clock() < deadline and (entry.ring.fight or player:GetAttribute("EnPelea") or (entry.rival and entry.rival:GetAttribute("EnPelea"))) do
			task.wait(0.2)
		end
		task.wait(Config.ExitFadeSeconds + 0.2)
		if entry.rival then Fight.Begin(player, entry.ring, entry.rival) else Fight.Begin(player, entry.ring) end
	end)
end

local function finish(f, winner, method)
	if f.over then return end
	f.over = true
	if f.brain then f.brain:SetActive(false) end
	local r = f.ring
	local player, npc = f.player, f.npc
	local result = winner == player and "Jugador" or winner == npc and "Rival" or "Empate"
	local model = r.model
	model:SetAttribute("Ganador", result)
	model:SetAttribute("Metodo", method)
	model:SetAttribute("DanoJugador", math.floor(f.damage[player] + 0.5))
	model:SetAttribute("DanoRival", math.floor(f.damage[npc] + 0.5))
	setState(r, "Resultado", workspace:GetServerTimeNow() + Config.ResultSeconds)
	bell(r)
	-- Victoria para el tablero y el rango (2026-12-21): solo en PvP. Contra Beto no cuenta.
	if f.pvp and winner and winner:IsA("Player") and Fight.OnWin then task.spawn(Fight.OnWin, winner) end
	-- Monedas, XP del pase y stats por pelear (Main → Fight.OnEnd) y la pantalla de resultado de cada jugador.
	local ring = r
	local fought = f.fought + (f.roundStart and os.clock() - f.roundStart or 0)
	f.roundStart = nil
	for _, p in ipairs({ player, npc }) do
		if p:IsA("Player") and p.Parent == Players then
			local other = p == player and npc or player
			local outcome = winner == p and "Victoria" or winner == nil and "Empate" or "Derrota"
			local summary = { seconds = os.clock() - f.startTime, fought = fought, won = winner == p, hits = f.hits[p] or 0,
				dodges = f.dodges[p] or 0, blocks = f.blocks[p] or 0, rounds = f.round, outcome = outcome, pvp = f.pvp }
			task.spawn(function()
				local reward = Fight.OnEnd and Fight.OnEnd(p, summary) or {}
				local otherCharacter = combat.CharacterOf(other)
				Fight.Report(p, {
					Resultado = outcome, Metodo = method, Modo = f.pvp and "PvP" or "Sparring", Ring = ring.index, VIP = ring.vip or nil,
					Rival = other:IsA("Player") and other.DisplayName or ring.model:GetAttribute("Rival") or "Rival",
					Ganador = winner and (winner:IsA("Player") and winner.DisplayName or ring.model:GetAttribute("Rival")) or nil,
					GanadorModelo = winner and combat.CharacterOf(winner) or nil,
					DanoHecho = math.floor(f.damage[p] + 0.5), DanoRecibido = math.floor(f.damage[other] + 0.5),
					Golpes = summary.hits, Esquives = summary.dodges, Bloqueos = summary.blocks, Rounds = f.round,
					Stats = reward.Stats or {}, Monedas = reward.Monedas or 0, XP = reward.XP or 0, Nota = reward.Nota,
					Hoy = reward.Hoy, SubioRango = reward.SubioRango, GanadorId = winner and winner:IsA("Player") and winner.UserId or nil,
					Revancha = otherCharacter ~= nil,
				})
			end)
		end
	end
	for _, fighter in ipairs({ player, npc }) do
		local character = combat.CharacterOf(fighter)
		if character then
			character:SetAttribute("PeleaPausa", true)
			-- El ganador hace su festejo equipado (el NPC, el de siempre) y los clientes lo enfocan con la cámara.
			if fighter == winner then
				local emote = Economy.PlayEmote(character, fighter:IsA("Player") and fighter:GetAttribute("FestejoEquipado") or nil, true)
				-- El panel de resultado espera a que termine el festejo (FightHUD).
				model:SetAttribute("FestejoHasta", workspace:GetServerTimeNow() + emote.Seconds)
			end
		end
	end
end

-- Al quedar libre, el primero de la fila tiene el ring apartado unos segundos.
local function callNext(r)
	updateSign(r)
	local nextPlayer = r.queue[1]
	if not nextPlayer then r.hold = nil return end
	table.remove(r.queue, 1)
	r.hold = { player = nextPlayer, untilTime = os.clock() + Config.QueueHoldSeconds }
	ReplicatedStorage.Remotes.TrainingState:FireClient(nextPlayer, "Notice", string.format(Config.Messages.YourTurn, r.index, Config.QueueHoldSeconds))
	updateSign(r)
	local hold = r.hold
	task.delay(Config.QueueHoldSeconds + 0.1, function()
		if r.hold == hold then
			r.hold = nil
			if not r.fight then callNext(r) end
		end
	end)
end

-- Limpia todo: el NPC se va y sales del ring (junto a los escalones) con la vida llena.
local function cleanup(f)
	local r = f.ring
	if r.fight ~= f then return end
	r.fight = nil
	if f.brain then f.brain:Destroy() end
	if not f.pvp then
		combat.RemoveFighter(f.npc)
		f.npc:Destroy()
	end
	walls(r, false)
	-- Cada jugador de la pelea (uno contra el NPC, dos en PvP) sale del ring con la vida llena.
	for index, entry in ipairs({ { f.player, f.character }, f.pvp and { f.npc, f.rivalCharacter } or nil }) do
		local player, fightCharacter = entry[1], entry[2]
		local character = player.Character
		if character and character == fightCharacter and character.Parent then
			for _, name in ipairs({ "CombatMode", "EnPelea", "PeleaPausa", "Vida", "VidaMax", "KO", "Celebra", "Contraataque", "VentanaContra",
				"Festejo", "FestejoInicio", "FestejoHasta", "FestejoVictoria", "PoseEntrada", "EntradaInicio", "RingCentro", "RingLimite" }) do
				character:SetAttribute(name, nil)
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then humanoid.Health = humanoid.MaxHealth end
			if player.Parent == Players then
				combat.ResetFighter(player)
				exitRing(r, player, character, (index - 1) * 0.15)
			end
		end
		if player.Parent == Players then player:SetAttribute("EnPelea", nil) end
	end
	r.model:SetAttribute("IntroInicio", nil)
	r.model:SetAttribute("Jugador", nil)
	r.model:SetAttribute("Jugador2", nil)
	r.model:SetAttribute("NombreJugador", nil)
	r.model:SetAttribute("RivalRango", nil)
	r.model:SetAttribute("Rival", nil)
	r.model:SetAttribute("RemateInicio", nil)
	r.model:SetAttribute("FestejoHasta", nil)
	setState(r, "Libre", nil)
	r.prompt.Enabled = r.practice
	callNext(r)
end

local function knockout(f, loser, attackerCharacter)
	if f.ko or f.over then return end
	f.ko = true
	local r = f.ring
	local winner = loser == f.player and f.npc or f.player
	pause(f, true)
	local character = combat.CharacterOf(loser)
	character:SetAttribute("KO", true)
	-- Remate anime (Config/Fight → Finisher): el golpe del KO activa la escena corta en todos los clientes
	-- con el estilo equipado del ganador (el NPC usa el de siempre). El rival sale volando hacia atrás.
	local winnerCharacter = combat.CharacterOf(winner)
	if winnerCharacter and attackerCharacter ~= false then
		local style = winner:IsA("Player") and winner:GetAttribute("RemateEquipado") or nil
		local a, b = winnerCharacter:FindFirstChild("HumanoidRootPart"), character:FindFirstChild("HumanoidRootPart")
		local dir = (a and b) and ((b.Position - a.Position) * Vector3.new(1, 0, 1)) or Vector3.zero
		dir = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, 0, 1)
		r.model:SetAttribute("RemateEstilo", style or "golpe_final")
		r.model:SetAttribute("RemateGanador", winnerCharacter.Name)
		r.model:SetAttribute("RemateDir", dir)
		r.model:SetAttribute("RemateInicio", workspace:GetServerTimeNow())
		-- Vuelo hacia atrás: al NPC lo mueve el servidor; un jugador se mueve en su propio cliente.
		-- Primero la cámara lenta (el rival queda suspendido) y luego sale volando.
		if not loser:IsA("Player") and b then
			local finisher = Config.Finisher
			task.delay(finisher.SlowSeconds, function()
				if not b.Parent then return end
				Rig.Launch(character, dir * finisher.LaunchSpeed + Vector3.new(0, finisher.LaunchUp, 0), finisher.LaunchSeconds, finisher.KOClearance)
				-- Al caer: si quedó pegado a las cuerdas, se acomoda hacia el centro para que el cuerpo tendido quede
				-- dentro del ring (cae de espaldas, en la dirección del golpe) y mirando al ganador.
				task.delay(finisher.LaunchSeconds + 0.1, function()
					if not b.Parent or r.fight ~= f then return end
					local room = Shared.RingRoom(character, b.Position, dir)
					local shift = math.max(0, (finisher.KOClearance or 5) - room)
					-- A la altura de la lona (si no, se queda a la altura del vuelo).
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					local y = r.top + 0.2 + (humanoid and humanoid.HipHeight or 2) + b.Size.Y / 2
					local at = Vector3.new(b.Position.X, y, b.Position.Z) - dir * shift
					character:PivotTo(CFrame.lookAt(at, at - dir))
					b.AssemblyLinearVelocity = Vector3.zero
				end)
			end)
		end
	end
	setState(r, "KO", nil)
	task.spawn(function()
		for count = 1, 10 do
			if r.fight ~= f or f.over then return end
			r.model:SetAttribute("Conteo", count)
			task.wait(Config.CountSeconds)
		end
		if r.fight == f and not f.over then finish(f, winner, "KO") end
	end)
end

-- Fallar solo deja descubierto si era el pesado (2026-12-10): fallar jab, recto, gancho o uppercut no.
local function missed(attacker, punch)
	if punch == CombatConfig.Heavy.Name then
		combat.Open(attacker, "Golpe fallado", CombatConfig.Readability.MissOpenSeconds)
	end
end

local function onImpact(attacker, character, punch)
	local f = fightOf(attacker)
	if not f or f.over or f.ko then return end
	local defender = attacker == f.player and f.npc or f.player
	local defenderCharacter = combat.CharacterOf(defender)
	local a = character:FindFirstChild("HumanoidRootPart")
	local b = defenderCharacter and defenderCharacter:FindFirstChild("HumanoidRootPart")
	if not a or not b then return end
	-- ¿Llega el golpe? Distancia y que esté mirando al rival.
	local offset = (b.Position - a.Position) * Vector3.new(1, 0, 1)
	local look = a.CFrame.LookVector * Vector3.new(1, 0, 1)
	if combat.ResolvePerfect(defender, attacker) then return end
	if offset.Magnitude > Shared.ReachFor(punch) then
		missed(attacker, punch)
		return
	end
	if offset.Magnitude > 0.1 and look.Magnitude > 0.01 and offset.Unit:Dot(look.Unit) < Shared.FacingFor(punch, Config.FacingDot) then
		missed(attacker, punch)
		return
	end
	local damage = cleanDamage(attacker, defender, punch)
	-- Pesado cargado: hasta +30 % de daño (Config/Combat → Heavy.Charge).
	if punch == CombatConfig.Heavy.Name then
		local charge = character:GetAttribute("GolpeCarga") or 0
		damage *= 1 + CombatConfig.Heavy.Charge.DamageBonus * charge
	end
	-- El contragolpe (esquive a tiempo → golpe más fuerte) lo decide CombatService (Config/Combat → Counter).
	local result, dealt = combat.ReceiveHit(defender, punch, damage, attacker)
	if result == "Esquivado" then
		if defender:IsA("Player") then f.dodges[defender] = (f.dodges[defender] or 0) + 1 end
		missed(attacker, punch)
		return
	end
	if not result then return end
	if attacker:IsA("Player") and result == "Limpio" then f.hits[attacker] = (f.hits[attacker] or 0) + 1 end
	if defender:IsA("Player") and result == "Bloqueado" then f.blocks[defender] = (f.blocks[defender] or 0) + 1 end
	if dealt and dealt > 0 then
		f.damage[attacker] += dealt
		local left = math.max(0, vida(defender) - dealt)
		defenderCharacter:SetAttribute("Vida", math.floor(left * 10 + 0.5) / 10)
		if left <= 0 then knockout(f, defender, character) end
	end
end

local function makeNpc(level)
	local definition = Config.NPCs[level] or Config.NPCs[1]
	-- «Solo pelea» (2026-12-21): Beto pelea con los mismos stats que todos; lo difícil es su IA, no sus números.
	local StatsConfig = require(game:GetService("ReplicatedStorage").Config.Stats)
	local data = {}
	for _, stat in ipairs(StatsConfig.Names) do data[stat] = StatsConfig.FixedOf(stat) end
	data.Appearance = definition.Appearance
	local npc = Rig.Create(data)
	npc.Name = "Rival"
	for stat, value in pairs(data) do if stat ~= "Appearance" then npc:SetAttribute(stat, value) end end
	npc:SetAttribute("Nombre", definition.Name)
	npc:SetAttribute("NPC", true)
	npc:SetAttribute("ModoPelea", true)
	npc.Humanoid.AutoRotate = false
	npc.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	CollectionService:AddTag(npc, "BoxerNPC")
	return npc, definition
end

local function notice(player, text)
	ReplicatedStorage.Remotes.TrainingState:FireClient(player, "Notice", text)
end

-- Ring libre para este jugador: libre y sin apartar (o apartado para él).
local function available(r, player)
	if r.fight then return false end
	return not r.hold or r.hold.player == player or r.hold.untilTime <= os.clock()
end

-- ¿Puede pelear este jugador ahora? Devuelve el personaje o nil y el aviso.
local function ready(player)
	if player.Parent ~= Players or player:GetAttribute("EnPelea") then return nil end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:GetAttribute("Boxeador") then return nil end
	if player:GetAttribute("EstadoDatos") ~= "Listo" or not player:GetAttribute("AparienciaElegida") then return nil, Config.Messages.NotReady end
	if player:GetAttribute("TrainingStation") then return nil, Config.Messages.Training end
	return character
end

-- r es el ring donde se pulsó «Pelear»; sin r (pruebas) se usa el ring de práctica. rivalPlayer = pelea entre
-- dos jugadores (tapetes de emparejamiento): sin NPC, sin fila; el jugador es la esquina roja y el rival la azul.
function Fight.Begin(player, r, rivalPlayer)
	if not rivalPlayer and (not r or not r.practice) then
		r = rings[Config.PracticeRing] or r
	end
	if not r then notice(player, Config.Messages.Busy) return false end
	local character, why = ready(player)
	if not character then if why then notice(player, why) end return false end
	local rivalCharacter
	if rivalPlayer then
		if rivalPlayer == player or r.fight then return false end
		rivalCharacter, why = ready(rivalPlayer)
		if not rivalCharacter then if why then notice(rivalPlayer, why) end return false end
	elseif not available(r, player) and r.vip then
		notice(player, "El ring VIP está ocupado: espera a que termine la pelea") -- sin fila
		return false
	elseif not available(r, player) then
		-- Ocupado o apartado: a la fila de este ring (una sola fila por jugador).
		for _, other in ipairs(rings) do
			local at = table.find(other.queue, player)
			if at and other ~= r then table.remove(other.queue, at) updateSign(other) end
		end
		if not table.find(r.queue, player) then table.insert(r.queue, player) end
		updateSign(r)
		notice(player, string.format(Config.Messages.Queued, r.index, table.find(r.queue, player)))
		return false
	end
	for _, p in ipairs({ player, rivalPlayer }) do
		for _, other in ipairs(rings) do
			local at = table.find(other.queue, p)
			if at then table.remove(other.queue, at) updateSign(other) end
		end
	end
	r.hold = nil
	r.prompt.Enabled = false
	local npc, definition, rival
	if rivalPlayer then
		rival = rivalPlayer
	else
		npc, definition = makeNpc(Config.Level)
		rival = npc
	end
	local f = { ring = r, player = player, character = character, npc = rival, rivalCharacter = rivalCharacter, pvp = rivalPlayer ~= nil,
		round = 0, damage = { [player] = 0, [rival] = 0 }, hits = {}, dodges = {}, blocks = {}, fought = 0, startTime = os.clock() } -- golpes y esquives por jugador (monedas)
	r.fight = f
	if npc then
		npc.Parent = r.fighters
		npc.HumanoidRootPart:SetNetworkOwner(nil)
		f.brain = Brain.new(npc, player, combat, definition.AI, r)
		combat.AddFighter(npc)
	else
		combat.ResetFighter(rivalPlayer)
	end
	combat.ResetFighter(player)
	combat.SetOpponent(player, rival)
	combat.SetOpponent(rival, player)
	for _, fighter in ipairs({ player, rival }) do
		local c = combat.CharacterOf(fighter)
		c:SetAttribute("CombatMode", f.pvp and "PvP" or "NPC")
		c:SetAttribute("EnPelea", true)
		c:SetAttribute("Vida", Config.MaxHealth)
		c:SetAttribute("VidaMax", Config.MaxHealth)
		-- Límites del ring para empujones, esquives, remate y la vigilancia (BoxerCombat.KeepInRing).
		c:SetAttribute("RingCentro", Vector3.new(r.center.X, r.top, r.center.Z))
		c:SetAttribute("RingLimite", r.half - Config.RingMargin)
		if fighter:IsA("Player") then fighter:SetAttribute("EnPelea", true) end
	end
	-- Nadie más puede quedarse dentro de este ring durante la pelea.
	for _, other in ipairs(Players:GetPlayers()) do
		local root = other ~= player and other ~= rivalPlayer and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		if root and insideRing(r, root.Position) then other.Character:PivotTo(r.outside) end
	end
	walls(r, true)
	r.model:SetAttribute("Jugador", player.UserId)
	r.model:SetAttribute("Jugador2", rivalPlayer and rivalPlayer.UserId or nil)
	r.model:SetAttribute("NombreJugador", player.DisplayName)
	r.model:SetAttribute("Rival", rivalPlayer and rivalPlayer.DisplayName or definition.Name)
	r.model:SetAttribute("RivalRango", rivalPlayer and rivalPlayer:GetAttribute("Rango") or nil)
	r.model:SetAttribute("Rounds", Config.Rounds)
	r.model:SetAttribute("Conteo", nil)
	r.model:SetAttribute("Ganador", nil)
	updateSign(r)
	local rivalModel = combat.CharacterOf(rival)
	task.spawn(function()
		local function alive()
			return r.fight == f and not f.over
		end
		-- Espera hasta el fin de la fase (atributo Fin del ring; FinRound en pruebas lo adelanta).
		local function waitPhase()
			while alive() and not f.ko and workspace:GetServerTimeNow() < (r.model:GetAttribute("Fin") or 0) do task.wait(0.1) end
		end
		for round = 1, Config.Rounds do
			if not alive() or f.ko then break end
			f.round = round
			r.model:SetAttribute("Round", round)
			-- Cada uno a su esquina; presentación o descanso.
			pause(f, true)
			place(r, f.character, r.corners.Jugador)
			place(r, rivalModel, r.corners.Rival)
			local now = workspace:GetServerTimeNow()
			local intro = Config.Intro
			local waitTime = round == 1 and (intro.VSSeconds + 2 * intro.PoseSeconds + intro.FightSeconds) or Config.RestSeconds
			if round == 1 then r.model:SetAttribute("IntroInicio", now) end
			setState(r, round == 1 and "Presentacion" or "Descanso", now + waitTime)
			if round == 1 then
				for index, entry in ipairs({ { f.character, player }, { rivalModel, rival } }) do
					local c, who = entry[1], entry[2]
					task.delay(intro.VSSeconds + (index - 1) * intro.PoseSeconds, function()
						if not alive() or f.skipIntro or r.model:GetAttribute("Estado") ~= "Presentacion" then return end
						local id = who:IsA("Player") and who:GetAttribute("PoseEquipada") or nil
						local pose = Cosmetics.Item("Pose", id) or Cosmetics.Item("Pose", "saludo")
						c:SetAttribute("PoseEntrada", true)
						c:SetAttribute("EntradaInicio", workspace:GetServerTimeNow())
						Economy.PlayEmote(c, pose.Emote, false)
						c:SetAttribute("FestejoHasta", workspace:GetServerTimeNow() + intro.PoseSeconds)
					end)
				end
			end
			waitPhase()
			if round == 1 and alive() then
				for _, p in ipairs({ player, rivalPlayer }) do p:SetAttribute("IntroVista", true) end
				for _, c in ipairs({ f.character, rivalModel }) do c:SetAttribute("PoseEntrada", nil) c:SetAttribute("FestejoHasta", nil) end
			end
			if not alive() or f.ko then break end
			bell(r)
			pause(f, false)
			now = workspace:GetServerTimeNow()
			setState(r, "Round", now + Config.RoundSeconds)
			f.roundStart = os.clock()
			waitPhase()
			f.fought += os.clock() - f.roundStart
			f.roundStart = nil
			if not alive() or f.ko then break end
			bell(r)
		end
		-- Decisión: quien hizo más daño.
		while alive() and f.ko do task.wait(0.1) end -- el conteo de KO termina la pelea
		if alive() then
			local a, b = f.damage[player], f.damage[rival]
			finish(f, a > b and player or b > a and rival or nil, "Decisión")
		end
		if r.fight == f then
			task.wait(Config.ResultSeconds)
			cleanup(f)
		end
	end)
	return true
end

-- Porras (2026-12-18, MonetizationService): el ring con pelea más cercano a una posición.
-- Devuelve { Position, Name } o nil si no hay ninguna pelea en curso.
function Fight.CheerRing(position)
	local best, bestDistance
	for _, r in pairs(rings) do
		if r.fight and not r.fight.fake and r.center then
			local d = position and (r.center - position).Magnitude or 0
			if not best or d < bestDistance then best, bestDistance = r, d end
		end
	end
	return best and { Position = best.center, Name = best.name } or nil
end

-- Zona de espectadores (2026-12-28): el ring que mira el espectador, si tiene pelea. Contra Beto el jugador es
-- Azul (así sale en su HUD) y Beto Rojo; entre jugadores, el del tapete rojo (f.player) es Rojo y el otro Azul.
-- nil si ese ring no tiene pelea.
function Fight.RingStatus(index)
	local r = rings[index]
	if not r or not r.fight or r.fight.fake or not r.center then return nil end
	local f = r.fight
	local blue = f.player and f.player.DisplayName or r.model:GetAttribute("NombreJugador")
	local red = r.model:GetAttribute("Rival") or (f.npc and f.npc:IsA("Player") and f.npc.DisplayName) or "Rival"
	if f.pvp then blue, red = red, blue end
	return { Position = r.center, Name = r.name, Display = "Ring " .. index, Index = index, Azul = blue, Rojo = red }
end

function Fight.Stop()
	for _, r in ipairs(rings) do
		if r.fight and r.fight.fake then
			r.fight = nil
			updateSign(r)
		elseif r.fight then
			cleanup(r.fight)
		end
	end
end

-- Solo pruebas (StudioDebug): estado y atajos sobre la primera pelea en curso.
function Fight.Debug(action, value)
	local fight
	for _, r in ipairs(rings) do
		if r.fight and not r.fight.fake then fight = r.fight break end
	end
	if action == "Estado" then
		if not fight then return "sin pelea" end
		return string.format("ring=%d estado=%s round=%s vidaJ=%.1f vidaR=%.1f danoJ=%.1f danoR=%.1f", fight.ring.index,
			tostring(fight.ring.model:GetAttribute("Estado")), tostring(fight.round), vida(fight.player), vida(fight.npc),
			fight.damage[fight.player], fight.damage[fight.npc])
	elseif action == "VidaRival" and fight then
		combat.CharacterOf(fight.npc):SetAttribute("Vida", value)
		return true
	elseif action == "VidaJugador" and fight then
		combat.CharacterOf(fight.player):SetAttribute("Vida", value)
		return true
	elseif action == "FinRound" and fight then
		fight.ring.model:SetAttribute("Fin", workspace:GetServerTimeNow())
		return true
	elseif action == "IA" and fight then
		if fight.brain then fight.brain.disabled = value == false end
		return true
	elseif action == "EnergiaRival" and fight and type(value) == "number" then
		return combat.SetEnergy(fight.npc, value) -- para probar cómo se cubre el NPC con poca energía
	elseif action == "RivalBloquea" and fight then
		return combat.Block(fight.npc, value == true)
	elseif action == "RivalEsquiva" and fight then
		fight.brain:dodge(value or 1)
		return true
	elseif action == "RivalSinAire" and fight then
		return combat.SetEnergy(fight.npc, 0)
	elseif action == "RivalFinta" and fight then
		return combat.Feint(fight.npc)
	elseif action == "RivalPesado" and fight then
		return combat.Punch(fight.npc, "Heavy")
	elseif action == "RivalGolpe" and fight then
		return combat.Punch(fight.npc)
	elseif action == "Rival" then
		return fight and fight.npc
	elseif action == "PvP" then
		-- Dos jugadores (Team Test) pelean en el ring «value» sin pasar por los tapetes.
		local list = Players:GetPlayers()
		return Fight.Begin(list[1], rings[value], list[2])
	elseif action == "Tapetes" then
		local out = {}
		for i, r in ipairs(rings) do
			if r.pads then
				table.insert(out, string.format("ring%d R=%s A=%s cuenta=%s", i, r.mm.Rojo and r.mm.Rojo.Name or "-", r.mm.Azul and r.mm.Azul.Name or "-",
					tostring(r.model:GetAttribute("CuentaFin"))))
			end
		end
		return table.concat(out, " / ")
	elseif action == "Rings" then
		return rings
	elseif action == "PelearEn" or action == "OcuparFalso" then
		-- PelearEn: el primer jugador pulsa «Pelear» en el ring «value». OcuparFalso: marca el ring como
		-- ocupado sin pelea real (solo para probar la fila con un jugador); con value negativo lo desocupa.
		if action == "PelearEn" then return Fight.Begin(Players:GetPlayers()[1], rings[value]) end
		local r = rings[math.abs(value)]
		if not r then return false end
		r.fight = value > 0 and { ring = r, fake = true } or nil
		updateSign(r)
		return true
	elseif action == "Cartel" then
		local list = {}
		for i, r in ipairs(rings) do
			table.insert(list, string.format("ring%d %s | %s | %s", i, tostring(r.model:GetAttribute("Estado")), r.statusPill.Text, r.prompt.ActionText))
		end
		return table.concat(list, " / ")
	elseif action == "LiberarFila" then
		-- Simula que el ring «value» acaba de quedar libre (llama al primero de la fila).
		local r = rings[value]
		if r and not r.fight then callNext(r) return true end
	end
	return false
end

function Fight.Start(combatService)
	combat = combatService
	Fight.BuildRing()
 resultEvent = ReplicatedStorage.Remotes:FindFirstChild("ResultadoPelea") or Instance.new("RemoteEvent")
 resultEvent.Name, resultEvent.Parent = "ResultadoPelea", ReplicatedStorage.Remotes
 rematchEvent = ReplicatedStorage.Remotes:FindFirstChild("Revancha") or Instance.new("RemoteEvent")
 rematchEvent.Name, rematchEvent.Parent = "Revancha", ReplicatedStorage.Remotes
 rematchEvent.OnServerEvent:Connect(onRematch)
 Players.PlayerRemoving:Connect(function(player) lastFight[player] = nil end)
 local skip=ReplicatedStorage.Remotes:FindFirstChild("SaltarIntro")
 if not skip then skip=Instance.new("RemoteEvent") skip.Name="SaltarIntro" skip.Parent=ReplicatedStorage.Remotes end
 skip.OnServerEvent:Connect(function(player)
  local f=fightOf(player)
  if not f or f.over or not player:GetAttribute("IntroVista") or f.ring.model:GetAttribute("Estado")~="Presentacion" then return end
  f.skipIntro=true
  f.ring.model:SetAttribute("Fin",workspace:GetServerTimeNow())
 end)
 for _, r in ipairs(rings) do
		r.prompt.Triggered:Connect(function(player) Fight.Begin(player, r) end)
	end
	combat.OnImpact(onImpact)
	-- Emparejamiento por tapetes (Config/Fight → Matchmaking).
	local remotes = ReplicatedStorage.Remotes
	local goPad = remotes:FindFirstChild("IrATapete")
	if not goPad then goPad = Instance.new("RemoteEvent") goPad.Name = "IrATapete" goPad.Parent = remotes end
	-- «¡PELEAR!» del aviso: te lleva al tapete libre del ring donde alguien espera.
	goPad.OnServerEvent:Connect(function(player, index)
		local r = type(index) == "number" and rings[index]
		if not r or not r.pads or r.fight or r.vip then return end -- el ring VIP no invita a todos
		if not ready(player) then return end
		local free = (r.mm.Rojo == nil and r.mm.Azul ~= nil and "Rojo") or (r.mm.Azul == nil and r.mm.Rojo ~= nil and "Azul")
		if not free or r.mm.Rojo == player or r.mm.Azul == player then return end
		local pad = r.pads[free]
		local other = r.pads[free == "Rojo" and "Azul" or "Rojo"]
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		humanoid.Sit = false
		local y = pad.Position.Y + pad.Size.Y / 2 + humanoid.HipHeight + character.HumanoidRootPart.Size.Y / 2
		local at = Vector3.new(pad.Position.X, y, pad.Position.Z)
		character:PivotTo(CFrame.lookAt(at, Vector3.new(other.Position.X, y, other.Position.Z)))
	end)
	local mm = Config.Matchmaking
	local function onPad(pad, character)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then return false end
		local offset = pad.CFrame:PointToObjectSpace(root.Position)
		return math.abs(offset.X) <= pad.Size.X / 2 + 0.4 and math.abs(offset.Z) <= pad.Size.Z / 2 + 0.4 and offset.Y > -1 and offset.Y < 6
	end
	local function setWaiting(r, player)
		local model = r.model
		if player then
			if model:GetAttribute("EsperaJugador") == player.UserId then return end
			model:SetAttribute("EsperaJugador", player.UserId)
			model:SetAttribute("EsperaNombre", player.DisplayName)
			model:SetAttribute("EsperaRango", player:GetAttribute("Rango") or "Novato")
		elseif model:GetAttribute("EsperaJugador") then
			model:SetAttribute("EsperaJugador", nil)
			model:SetAttribute("EsperaNombre", nil)
			model:SetAttribute("EsperaRango", nil)
		end
	end
	local nextPadCheck = 0
	RunService.Heartbeat:Connect(function()
		local clock = os.clock()
		if clock < nextPadCheck then return end
		nextPadCheck = clock + 0.15
		local now = workspace:GetServerTimeNow()
		local taken = {}
		for _, r in ipairs(rings) do
			if r.pads then
				local before = (r.mm.Rojo and 1 or 0) + (r.mm.Azul and 1 or 0)
				for _, side in ipairs({ "Rojo", "Azul" }) do
					local current = r.mm[side]
					-- El que ya estaba sigue si no se ha bajado; si no, el primero que esté encima.
					if r.fight or not (current and not taken[current] and ready(current) and onPad(r.pads[side], current.Character)) then
						current = nil
						if not r.fight then
							for _, player in ipairs(Players:GetPlayers()) do
								if not taken[player] and ready(player) and onPad(r.pads[side], player.Character) then current = player break end
							end
						end
					end
					if current then taken[current] = true end
					if current ~= r.mm[side] then r.mm[side] = current r.mm[side .. "Desde"] = clock end
				end
				local red, blue = r.mm.Rojo, r.mm.Azul
				-- Cuenta regresiva con los dos tapetes ocupados; se cancela si alguien se baja.
				if red and blue and not r.fight then
					local ends = r.model:GetAttribute("CuentaFin")
					if not ends then
						ends = now + mm.CountdownSeconds
						r.model:SetAttribute("CuentaFin", ends)
						r.model:SetAttribute("CuentaRojo", red.UserId)
						r.model:SetAttribute("CuentaAzul", blue.UserId)
					end
					r.countdownLabel.Text = tostring(math.max(1, math.ceil(ends - now)))
					if now >= ends then
						r.model:SetAttribute("CuentaFin", nil)
						r.countdownLabel.Text = ""
						r.mm.Rojo, r.mm.Azul = nil, nil
						setWaiting(r, nil)
						Fight.Begin(red, r, blue)
					end
				else
					if r.model:GetAttribute("CuentaFin") then
						r.model:SetAttribute("CuentaFin", nil)
						r.model:SetAttribute("CuentaRojo", nil)
						r.model:SetAttribute("CuentaAzul", nil)
					end
					local alone = not r.fight and (red or blue)
					r.countdownLabel.Text = alone and "1/2" or ""
				end
				-- Aviso para los demás: uno solo en un tapete desde hace un rato.
				local alone = not r.fight and ((red and not blue and red) or (blue and not red and blue)) or nil
				local side = alone == red and "Rojo" or "Azul"
				setWaiting(r, not r.vip and alone and clock - (r.mm[side .. "Desde"] or clock) >= mm.WaitBeforeInvite and alone or nil)
				local after = (r.mm.Rojo and 1 or 0) + (r.mm.Azul and 1 or 0)
				if after ~= before then updateSign(r) end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		for _, r in ipairs(rings) do
			local at = table.find(r.queue, player)
			if at then table.remove(r.queue, at) updateSign(r) end
		end
	end)
	-- Vigilancia: si el jugador se va, muere o cambia de personaje, la pelea se cancela.
	RunService.Heartbeat:Connect(function()
		for _, r in ipairs(rings) do
			local f = r.fight
			if f and not f.fake then
				local gone = false
				for _, entry in ipairs({ { f.player, f.character }, f.pvp and { f.npc, f.rivalCharacter } or nil }) do
					local player, character = entry[1], entry[2]
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if player.Parent ~= Players or player.Character ~= character or not humanoid or humanoid.Health <= 0 then gone = true end
				end
				if gone then
					-- En PvP, si uno se va a media pelea, la pelea se cancela para los dos (sin ganador ni monedas,
					-- para que salirse no regale victorias). Al que se queda se le muestra «ganaste por abandono» con
					-- los stats de lo que hizo (multiplicador de abandono), sin victoria, monedas ni XP.
					if f.pvp and not f.over then
						f.over = true
						for _, entry in ipairs({ { f.player, f.character, f.npc }, { f.npc, f.rivalCharacter, f.player } }) do
							local stayer, character, leaver = entry[1], entry[2], entry[3]
							local humanoid = character and character:FindFirstChildOfClass("Humanoid")
							if stayer.Parent == Players and stayer.Character == character and humanoid and humanoid.Health > 0 then
								local fought = f.fought + (f.roundStart and os.clock() - f.roundStart or 0)
								local summary = { seconds = os.clock() - f.startTime, fought = fought, won = true, abandoned = true,
									hits = f.hits[stayer] or 0, dodges = f.dodges[stayer] or 0, blocks = f.blocks[stayer] or 0,
									rounds = f.round, outcome = "Abandono", pvp = true }
								task.spawn(function()
									local reward = Fight.OnEnd and Fight.OnEnd(stayer, summary) or {}
									Fight.Report(stayer, { Resultado = "Victoria", Metodo = "Abandono", Modo = "PvP", Ring = r.index, VIP = r.vip or nil,
										Rival = leaver.DisplayName, Ganador = stayer.DisplayName, GanadorModelo = character,
										DanoHecho = math.floor(f.damage[stayer] + 0.5), DanoRecibido = math.floor(f.damage[leaver] + 0.5),
										Golpes = summary.hits, Esquives = summary.dodges, Bloqueos = summary.blocks, Rounds = f.round,
										Stats = reward.Stats or {}, Monedas = 0, XP = 0, Nota = reward.Nota, Revancha = false,
										Hoy = reward.Hoy, GanadorId = stayer.UserId })
								end)
							end
						end
					end
					cleanup(f)
				else
					-- Vigilancia: nadie sale del ring durante la pelea; si algo falla, se regresa adentro.
					Shared.KeepInRing(f.character)
					Shared.KeepInRing(f.pvp and f.rivalCharacter or f.npc)
					if f.brain then f.brain:Step() end
				end
			end
		end
	end)
end

return Fight
