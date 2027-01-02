-- Monetización (2026-12-18): compras hormiga (Developer Products), pases (Game Passes), pase de temporada con
-- misiones diarias, porras para espectadores, título y color del nombre, y la sala VIP.
-- REGLA: todo es cosmético o de comodidad. Nada cambia daño, defensa, velocidad, energía ni el tope de stats del rango.
-- Precios e IDs en Config/Monetizacion (IDs en 0 = «Próximamente», no se vende nada).
-- Cada recibo se entrega UNA sola vez: se anota en Recibos y solo se confirma a Roblox cuando quedó guardado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local M = require(ReplicatedStorage.Config.Monetizacion)
local Cosmetics = require(ReplicatedStorage.Config.Cosmetics)
local Comunidad = require(ReplicatedStorage.Config.Comunidad)
local Stats = require(ReplicatedStorage.Config.Stats)
local Sign = require(ReplicatedStorage.SignKit)

local Service = {}
local playerData, economy, fight
local ShopFunction, PorraEvent, NoticeEvent, OpenShopEvent, CoinsEvent
local lastTitle, lastPorra = {}, {}
-- Zona de espectadores (2026-12-28): a qué ring y a qué peleador va la porra que se está comprando.
local pendingPorra = {} -- [player] = { Ring = n, Lado = "Rojo"|"Azul"|nil, At = os.clock() }
local PENDING_SECONDS = 300
local Granted, NotYet = Enum.ProductPurchaseDecision.PurchaseGranted, Enum.ProductPurchaseDecision.NotProcessedYet

local function remote(name, class)
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	local r = folder:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name, r.Parent = name, folder
	end
	return r
end
local function ready(player)
	return player.Parent == Players and player:GetAttribute("EstadoDatos") == "Listo"
end
local function notice(player, text) NoticeEvent:FireClient(player, text) end
local function today() return math.floor(os.time() / 86400) end

---------------------------------------------------------------- vista (atributos que lee la interfaz)
local function joinList(list)
	local out = {}
	for i, v in ipairs(list or {}) do out[i] = tostring(v) end
	return table.concat(out, ",")
end
local function publish(player)
	local boosts = playerData.GetField(player, "Boosts") or {}
	player:SetAttribute("BoostMonedasHasta", boosts.Monedas)
	player:SetAttribute("BoostEntrenoHasta", boosts.Entreno)
	local perfil = playerData.GetField(player, "Perfil") or {}
	player:SetAttribute("TituloDesbloqueado", perfil.Desbloqueado == true)
	-- El título «Miembro del Club» (Config/Comunidad) solo se ve mientras sigue en el grupo.
	local groupTitle = Comunidad.Group and Comunidad.Group.Title
	player:SetAttribute("Titulo", (perfil.Titulo ~= groupTitle or player:GetAttribute("MiembroGrupo") == true) and perfil.Titulo or nil)
	player:SetAttribute("ColorNombre", perfil.Color)
	local t = playerData.GetField(player, "Temporada")
	if t and t.Id == M.Season.Id then
		player:SetAttribute("TemporadaXP", t.XP or 0)
		player:SetAttribute("TemporadaPremium", t.Premium == true)
		player:SetAttribute("TemporadaLibre", joinList(t.Libre))
		player:SetAttribute("TemporadaPago", joinList(t.Pago))
		player:SetAttribute("MisionesDia", t.Dia)
		player:SetAttribute("MisionesIds", joinList(t.Ids))
		player:SetAttribute("MisionesProgreso", joinList(t.Mis))
		player:SetAttribute("MisionesHechas", joinList(t.Hechas))
	else
		player:SetAttribute("TemporadaXP", 0)
		player:SetAttribute("TemporadaPremium", false)
		player:SetAttribute("TemporadaLibre", "")
		player:SetAttribute("TemporadaPago", "")
	end
end

---------------------------------------------------------------- temporada
-- Misiones del día: las mismas para todos (2026-12-21: ya no hay misión de entrenar).
local function missionsFor(player, day)
	return M.MissionsOf(day)
end
-- Registro de la temporada actual (se reinicia si es de otra temporada; las misiones, si cambió el día).
local function seasonOf(player)
	local t = playerData.GetField(player, "Temporada")
	if type(t) ~= "table" or t.Id ~= M.Season.Id then
		t = { Id = M.Season.Id, XP = 0, Premium = false, Libre = {}, Pago = {} }
	end
	t.Libre, t.Pago = t.Libre or {}, t.Pago or {}
	local day = today()
	if t.Dia ~= day or not t.Ids then
		t.Dia, t.Ids, t.Mis, t.Hechas = day, missionsFor(player, day), { 0, 0, 0 }, { 0, 0, 0 }
	end
	return t
end

local function giveCoins(player, amount, reason)
	if playerData.AddCoins(player, amount) then CoinsEvent:FireClient(player, amount, reason) end
end
-- Un objeto: si ya lo tenías, recibes las monedas de un repetido (como en las cajas).
local function giveItem(player, kind, id, reason)
	local item = Cosmetics.Item(kind, id)
	if not item then return false end
	local isNew = playerData.GrantItem(player, kind, id)
	if isNew == nil then return false end
	if isNew then
		notice(player, "¡" .. item.Name .. "! Ya está en tu EQUIPO")
	else
		giveCoins(player, Cosmetics.DuplicateRefund[item.Rarity] or 0, "Repetido: " .. item.Name)
	end
	return true
end
local function giveReward(player, reward, reason, premium)
	if reward.Monedas then
		giveCoins(player, reward.Monedas, reason)
	elseif reward.Titulo then
		local perfil = playerData.GetField(player, "Perfil") or {}
		if perfil.Desbloqueado then
			giveCoins(player, M.Season.TitleRefund, reason)
		else
			perfil.Desbloqueado = true
			playerData.SetField(player, "Perfil", perfil)
			notice(player, "Título y color desbloqueados en Tienda → Ofertas")
		end
	elseif reward.Caja then
		-- Caja del camino gratis: donde las cajas pagadas están prohibidas se da en monedas.
		if not economy.BasicAllowed(player) or (premium and player:GetAttribute("CajasPagadasPermitidas") ~= true)
			or not economy.OpenFree(player, reward.Caja) then
			giveCoins(player, M.Season.CrateCoins, reason)
		end
	elseif reward.Item then
		giveItem(player, reward.Item[1], reward.Item[2], reason)
	end
end
-- Premios de comunidad (ComunidadService, 2027-01-02): el mismo reparto que el pase de temporada.
Service.GiveReward = giveReward
Service.Publish = function(player) if ready(player) then publish(player) end end
-- Entrega lo que ya alcanzaste y aún no recibiste (gratis siempre; premium si tienes el pase).
local function claim(player, t)
	local level = M.LevelOf(t.XP)
	for lvl = 1, level do
		local free = M.Season.Free[lvl]
		if free and not table.find(t.Libre, lvl) then
			table.insert(t.Libre, lvl)
			giveReward(player, free, "Pase · nivel " .. lvl)
		end
		local paid = M.Season.Premium[lvl]
		if t.Premium and paid and not table.find(t.Pago, lvl) then
			table.insert(t.Pago, lvl)
			giveReward(player, paid, "Pase premium · nivel " .. lvl, true)
		end
	end
end
local function store(player, t)
	if playerData.SetField(player, "Temporada", t) then publish(player) end
end
local function addXP(t, amount)
	t.XP = math.min((t.XP or 0) + math.floor(amount), M.Season.Levels * M.Season.XPPerLevel)
end
-- x2 XP del pase (producto EntrenoX2, boost interno "Entreno"): multiplica toda la XP mientras dura.
local function xpMultiplier(player)
	return playerData.BoostActive(player, "Entreno") and (M.Season.BoostMultiplier or 2) or 1
end
Service.XPMultiplier = xpMultiplier
-- Progreso de temporada: XP y misiones (Key = Pelea, Victoria, Golpe, Esquive, Racha).
-- Misiones con Max = true (la racha) guardan el mejor valor del día en vez de sumar.
function Service.Progress(player, xp, counts)
	if not ready(player) or not M.SeasonActive() then return end
	local t = seasonOf(player)
	local before = M.LevelOf(t.XP)
	local boost = xpMultiplier(player)
	addXP(t, (xp or 0) * boost)
	for i, id in ipairs(t.Ids) do
		local mission = M.Missions[id]
		local n = mission and counts and counts[mission.Key]
		if n and n > 0 and (t.Hechas[i] or 0) == 0 then
			if mission.Max then
				t.Mis[i] = math.min(mission.Goal, math.max(t.Mis[i] or 0, math.floor(n)))
			else
				t.Mis[i] = math.min(mission.Goal, (t.Mis[i] or 0) + math.floor(n))
			end
			if t.Mis[i] >= mission.Goal then
				t.Hechas[i] = 1
				addXP(t, mission.XP * boost)
				notice(player, "¡Misión cumplida! +" .. mission.XP * boost .. " XP")
			end
		end
	end
	if M.LevelOf(t.XP) > before then notice(player, "¡Completaste el nivel " .. M.LevelOf(t.XP) .. " del pase!") end
	claim(player, t)
	store(player, t)
end

-- Racha para la misión diaria (2026-12-21): victorias seguidas contra quien sea (Beto o jugadores), en esta sesión.
local fightStreak = {}
function Service.FightEnded(player, stats)
	if stats.abandoned or (stats.seconds or 0) < Cosmetics.Coins.MinFightSeconds then return 0 end
	fightStreak[player] = stats.won and (fightStreak[player] or 0) + 1 or 0
	local xp = M.Season.XP.Pelea + (stats.won and M.Season.XP.Victoria or 0)
	Service.Progress(player, xp, { Pelea = 1, Victoria = stats.won and 1 or 0, Golpe = stats.hits or 0, Esquive = stats.dodges or 0,
		Racha = fightStreak[player] })
	return M.SeasonActive() and xp * xpMultiplier(player) or 0
end

---------------------------------------------------------------- compras
local function productOf(productId)
	for key, product in pairs(M.Products) do
		if (product.ProductId or 0) ~= 0 and product.ProductId == productId then return key, product end
	end
end
local function hasVIP(player) return player:GetAttribute("PaseVIP") == true end
local function titleUnlocked(player)
	local perfil = playerData.GetField(player, "Perfil") or {}
	return perfil.Desbloqueado == true or hasVIP(player)
end

local function playPorra(player, product)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	-- Desde la zona de espectadores la porra va al ring que estás viendo (y al peleador que apoyas);
	-- si no (tienda normal) o esa pelea ya terminó, al ring con pelea más cercano, como antes.
	local pending = pendingPorra[player]
	pendingPorra[player] = nil
	local watched = pending and os.clock() - pending.At < PENDING_SECONDS and fight.RingStatus and fight.RingStatus(pending.Ring)
	local ring = watched or fight.CheerRing(root and root.Position)
	local position = ring and ring.Position or (root and root.Position + Vector3.new(0, 6, 0))
	if not position then return end
	local name = string.upper(product.Name or product.Porra) -- nombres sin acentos: Aplausos, Confeti, Lluvia de oro
	local where = ring and (ring.Display or ring.Name)
	local text = "¡" .. player.DisplayName .. " mandó " .. name .. (where and (" al " .. where) or "")
	local fighter = watched and pending.Lado and watched[pending.Lado]
	if fighter then text = text .. " para " .. fighter end
	PorraEvent:FireAllClients(product.Porra, position, player.DisplayName, where, text .. "!")
end

-- Entrega un Developer Product (sin el recibo; eso lo hace processReceipt). Devuelve true si quedó entregado.
local function grantProduct(player, key, product)
	if product.Kind == "Boost" then
		local boosts = playerData.GetField(player, "Boosts") or {}
		boosts[product.Boost] = math.max(os.time(), boosts[product.Boost] or 0) + product.Minutes * 60
		if not playerData.SetField(player, "Boosts", boosts) then return false end
		notice(player, "¡" .. product.Name .. " activo por " .. product.Minutes .. " minutos!")
	elseif product.Kind == "Festejo" then
		if not giveItem(player, "Festejo", product.Item) then return false end
	elseif product.Kind == "Titulo" then
		local perfil = playerData.GetField(player, "Perfil") or {}
		perfil.Desbloqueado = true
		if not playerData.SetField(player, "Perfil", perfil) then return false end
		notice(player, "¡Ya puedes elegir título y color en TIENDA → OFERTAS!")
	elseif product.Kind == "Pase" then
		local t = seasonOf(player)
		t.Premium = true
		claim(player, t)
		if not playerData.SetField(player, "Temporada", t) then return false end
		notice(player, "¡Pase premium activo! Recibes todo lo que ya alcanzaste")
	elseif product.Kind == "Porra" then
		playPorra(player, product)
	else
		return false
	end
	publish(player)
	return true
end

local function processReceipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player or not ready(player) then return NotYet end
	local receipt = tostring(info.PurchaseId)
	if playerData.HasReceipt(player, receipt) then
		return playerData.SaveNow(player) and Granted or NotYet
	end
	local crate = economy.CrateOfProduct(info.ProductId)
	if crate then return economy.GrantCrateReceipt(player, crate, receipt) end
	local key, product = productOf(info.ProductId)
	if not product or not grantProduct(player, key, product) then return NotYet end
	playerData.AddReceipt(player, receipt)
	if not playerData.SaveNow(player) then return NotYet end
	return Granted
end

-- ¿Se puede comprar ahora? Mismas reglas que muestra la tienda; el servidor las vuelve a revisar.
local function canBuy(player, key, product)
	if (product.ProductId or 0) == 0 then return false, "Próximamente" end
	if product.Kind == "Boost" and product.Boost == "Monedas" and player:GetAttribute("PaseMonedasX2") then
		return false, "Ya tienes x2 monedas para siempre"
	elseif product.Kind == "Festejo" and playerData.Owns(player, "Festejo", product.Item) then
		return false, "Ya tienes ese festejo"
	elseif product.Kind == "Titulo" and titleUnlocked(player) then
		return false, "Ya puedes elegir título y color"
	elseif product.Kind == "Pase" then
		if not M.SeasonActive() then return false, "La temporada no está activa" end
		if seasonOf(player).Premium then return false, "Ya tienes el pase premium" end
	elseif product.Kind == "Porra" then
		local pending = pendingPorra[player]
		if pending and os.clock() - pending.At < 1 then
			if not fight.RingStatus(pending.Ring) then return false, "Esperando la próxima pelea en el Ring " .. pending.Ring end
		elseif not fight.CheerRing(nil) then return false, "No hay peleas ahora: vuelve cuando alguien esté peleando" end
		if os.clock() - (lastPorra[player] or -math.huge) < M.PorraCooldownSeconds then return false, "Espera un momento" end
		lastPorra[player] = os.clock()
	end
	return true
end

---------------------------------------------------------------- pases (Game Passes)
local function checkPasses(player)
	for key, pass in pairs(M.Passes) do
		local owns = false
		if (pass.GamePassId or 0) ~= 0 then
			local ok, result = pcall(function() return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.GamePassId) end)
			owns = ok and result == true
		end
		if key == "VIP" and playerData.IsOwnerTest(player) then owns = true end
		if player.Parent then player:SetAttribute("Pase" .. key, owns) end
	end
end

---------------------------------------------------------------- sala VIP
local vipSpawn
local function part(parent, name, size, cframe, color, material, props)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = name, size, cframe, color, material or Enum.Material.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
local function sofa(parent, cf)
	local leather, dark = Color3.fromRGB(96, 42, 36), Color3.fromRGB(46, 30, 24) -- cuero vino, base de nogal
	part(parent, "Asiento", Vector3.new(9, 1.6, 3.4), cf * CFrame.new(0, 1.3, 0), leather, Enum.Material.Leather)
	part(parent, "Base", Vector3.new(9.2, 0.6, 3.6), cf * CFrame.new(0, 0.3, 0), dark, Enum.Material.Wood)
	part(parent, "Respaldo", Vector3.new(9, 3, 1), cf * CFrame.new(0, 3, 1.4) * CFrame.Angles(math.rad(-8), 0, 0), leather, Enum.Material.Leather)
	for _, x in ipairs({ -4.6, 4.6 }) do
		part(parent, "Brazo", Vector3.new(0.9, 2.2, 3.4), cf * CFrame.new(x, 1.9, 0), leather, Enum.Material.Leather)
	end
end
local chestPrompt, mirrorPrompt
-- Cofre diario VIP (2026-12-21, v2 de lujo): cofre grande de nogal con herrajes dorados sobre un pedestal de mármol con
-- aro dorado que brilla, chispas suaves y el letrero «COFRE DIARIO».
local function vipChest(parent, at)
	local wood, gold, glow = Color3.fromRGB(70, 40, 26), Color3.fromRGB(190, 148, 66), Color3.fromRGB(255, 196, 100)
	local base = CFrame.new(at) * CFrame.Angles(0, 0, 0)
	part(parent, "PedestalCofre", Vector3.new(1.2, 10, 10), base * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(34, 30, 34), Enum.Material.Marble, { Shape = Enum.PartType.Cylinder })
	part(parent, "AroPedestal", Vector3.new(0.3, 10.5, 10.5), base * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, math.rad(90)), glow, Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, CastShadow = false })
	local top = base * CFrame.new(0, 1.2, 0)
	part(parent, "CofreCuerpo", Vector3.new(6.4, 3.4, 4), top * CFrame.new(0, 1.7, 0), wood, Enum.Material.WoodPlanks)
	local lid = part(parent, "CofreTapa", Vector3.new(6.6, 2, 4.2), top * CFrame.new(0, 4.4, 0), wood:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.WoodPlanks)
	part(parent, "CofreTapaCurva", Vector3.new(6.6, 4.2, 4.2), top * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, math.rad(90), 0), wood:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.WoodPlanks, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6.6, 2.6, 4.2), CFrame = top * CFrame.new(0, 5.1, 0) })
	for _, x in ipairs({ -2.6, 0, 2.6 }) do
		part(parent, "CofreHerraje", Vector3.new(0.3, 5.6, 4.3), top * CFrame.new(x, 3.2, 0), gold, Enum.Material.Metal)
	end
	part(parent, "CofreCanto", Vector3.new(6.8, 0.35, 4.4), top * CFrame.new(0, 3.45, 0), gold, Enum.Material.Metal)
	part(parent, "CofreBroche", Vector3.new(1.3, 1.4, 0.3), top * CFrame.new(0, 3.3, 2.15), gold, Enum.Material.Metal)
	part(parent, "CofreBrillo", Vector3.new(6.2, 0.12, 3.8), top * CFrame.new(0, 3.62, 0), glow, Enum.Material.Neon, { CastShadow = false, Transparency = 0.2 })
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Name, sparkle.Texture, sparkle.Rate, sparkle.Lifetime = "Chispas", "rbxasset://textures/particles/sparkles_main.dds", 6, NumberRange.new(1.2, 2)
	sparkle.Speed, sparkle.SpreadAngle, sparkle.LightEmission = NumberRange.new(1, 2.5), Vector2.new(40, 40), 0.8
	sparkle.Size, sparkle.Color = NumberSequence.new(0.35, 0), ColorSequence.new(glow)
	sparkle.Parent = lid
	-- Letrero «COFRE DIARIO» sobre dos postes dorados, detrás del cofre.
	for _, x in ipairs({ -4.2, 4.2 }) do
		part(parent, "PosteLetreroCofre", Vector3.new(0.35, 9, 0.35), base * CFrame.new(x, 5.7, -3.4), gold, Enum.Material.Metal)
	end
	local signPart = part(parent, "LetreroCofre", Vector3.new(9.6, 2.4, 0.3), base * CFrame.new(0, 9.4, -3.4), gold, Enum.Material.Metal)
	Sign.Board(signPart, { Title = "COFRE DIARIO", Detail = M.VIPChest.Coins .. " monedas cada día", Icon = "Moneda", Color = M.VIPColor }, "Back", 50)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "AbrirCofreVIP", "Abrir cofre", "Cofre diario VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = Enum.KeyCode.E, 10, false, 0.4
	prompt.Parent = lid
	return prompt
end
-- Espejo de prueba (v2): espejo grande con marco dorado y filo de luz cálida en el muro oeste; mira hacia +x.
local function vipMirror(parent, at)
	local gold, glow = Color3.fromRGB(190, 148, 66), Color3.fromRGB(255, 200, 120)
	local face = CFrame.lookAt(at, at + Vector3.new(1, 0, 0))
	part(parent, "MarcoEspejo", Vector3.new(10, 14.4, 0.5), face * CFrame.new(0, 8, -0.2), gold, Enum.Material.Metal)
	part(parent, "FiloEspejo", Vector3.new(9.2, 13.6, 0.1), face * CFrame.new(0, 8, -0.5), glow, Enum.Material.Neon, { CastShadow = false })
	local glass = part(parent, "Espejo", Vector3.new(8.6, 13, 0.2), face * CFrame.new(0, 8, -0.6), Color3.fromRGB(34, 40, 46), Enum.Material.SmoothPlastic)
	glass.Reflectance, glass.Transparency = 0.06, 0 -- pieza chica: lisa y oscura con reflejo (el vidrio claro se veía blanco)
	part(parent, "TarimaEspejo", Vector3.new(10, 0.3, 7), face * CFrame.new(0, 0.15, -3.8), Color3.fromRGB(110, 24, 32), Enum.Material.Fabric)
	part(parent, "OrillaTarimaEspejo", Vector3.new(10.6, 0.25, 7.6), face * CFrame.new(0, 0.12, -3.8), gold, Enum.Material.Metal)
	local plate = part(parent, "PlacaEspejo", Vector3.new(13, 2.6, 0.3), face * CFrame.new(0, 16.6, -0.4), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	Sign.Board(plate, { Title = "PRUÉBATE COSMÉTICOS", Icon = "Corona", Color = M.VIPColor }, "Front", 50)
	local spot = part(parent, "PuntoEspejo", Vector3.new(2, 2, 2), face * CFrame.new(0, 2, -3.5), gold, Enum.Material.Metal)
	spot.Transparency, spot.CanCollide, spot.CanQuery = 1, false, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "ProbarCosmeticos", "Probar cosméticos", "Espejo VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, 10, false
	prompt.Parent = spot
	return prompt
end
-- Vitrina de campeones: mueble de nogal con vidrio, tres repisas con cinturones y trofeos dorados y luz cálida adentro.
local function trophyCase(parent, at, width)
	local walnut, gold, glow = Color3.fromRGB(56, 34, 22), Color3.fromRGB(200, 156, 70), Color3.fromRGB(255, 200, 130)
	local base = CFrame.new(at)
	local h, depth = 11, 2.6
	part(parent, "VitrinaFondo", Vector3.new(width, h, 0.4), base * CFrame.new(0, h / 2, -depth / 2), Color3.fromRGB(70, 18, 26), Enum.Material.Fabric)
	for _, x in ipairs({ -width / 2, width / 2 }) do
		part(parent, "VitrinaCostado", Vector3.new(0.5, h, depth), base * CFrame.new(x, h / 2, 0), walnut, Enum.Material.Wood)
	end
	part(parent, "VitrinaZoclo", Vector3.new(width + 0.6, 1.4, depth + 0.4), base * CFrame.new(0, 0.7, 0), walnut, Enum.Material.Wood)
	part(parent, "VitrinaCorona", Vector3.new(width + 1, 0.8, depth + 0.6), base * CFrame.new(0, h + 0.4, 0), walnut, Enum.Material.Wood)
	part(parent, "VitrinaFiloOro", Vector3.new(width + 1.1, 0.2, depth + 0.7), base * CFrame.new(0, h, 0), gold, Enum.Material.Metal)
	local glass = part(parent, "VitrinaVidrio", Vector3.new(width - 0.4, h - 1.6, 0.1), base * CFrame.new(0, h / 2 + 0.6, depth / 2), Color3.fromRGB(200, 214, 222), Enum.Material.Glass)
	glass.Transparency, glass.Reflectance, glass.CastShadow, glass.CanQuery = 0.82, 0.15, false, false
	for i, y in ipairs({ 1.4, 4.6, 7.8 }) do
		part(parent, "Repisa", Vector3.new(width - 0.6, 0.25, depth - 0.4), base * CFrame.new(0, y, 0), Color3.fromRGB(40, 26, 18), Enum.Material.Wood)
		part(parent, "LuzRepisa", Vector3.new(width - 1, 0.08, 0.2), base * CFrame.new(0, y + 3, -depth / 2 + 0.5), glow, Enum.Material.Neon, { CastShadow = false })
		if i == 3 then
			-- Cinturones de campeón: correa de cuero, placa dorada al centro y dos laterales.
			for _, x in ipairs({ -width / 4, width / 4 }) do
				local c = base * CFrame.new(x, y + 1.6, -0.4)
				part(parent, "Cinturon", Vector3.new(width / 2 - 1.6, 1.1, 0.25), c, Color3.fromRGB(28, 22, 20), Enum.Material.Leather)
				part(parent, "PlacaCinturon", Vector3.new(1.9, 1.9, 0.35), c * CFrame.new(0, 0, 0.12), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = c * CFrame.new(0, 0, 0.12) * CFrame.Angles(0, math.rad(90), 0) })
				part(parent, "JoyaCinturon", Vector3.new(0.5, 0.5, 0.2), c * CFrame.new(0, 0, 0.32), Color3.fromRGB(200, 30, 40), Enum.Material.Glass)
				for _, side in ipairs({ -1.6, 1.6 }) do
					part(parent, "PlacaLateral", Vector3.new(0.9, 0.9, 0.3), c * CFrame.new(side, 0, 0.1), gold, Enum.Material.Metal)
				end
			end
		else
			-- Trofeos: base de mármol, copa dorada y asas.
			for k = 1, 4 do
				local x = -width / 2 + width * (k - 0.5) / 4
				local t = base * CFrame.new(x, y + 0.12, 0)
				local tall = (k + i) % 2 == 0 and 1.25 or 1
				part(parent, "TrofeoBase", Vector3.new(1, 0.5, 1), t * CFrame.new(0, 0.25, 0), Color3.fromRGB(26, 24, 28), Enum.Material.Marble)
				part(parent, "TrofeoTallo", Vector3.new(0.3, 0.9 * tall, 0.3), t * CFrame.new(0, 0.5 + 0.45 * tall, 0), gold, Enum.Material.Metal)
				part(parent, "TrofeoCopa", Vector3.new(1.2 * tall, 1.3, 1.3), t * CFrame.new(0, 1.4 * tall + 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
			end
		end
	end
end
local function buildVIPRoom()
	local R = M.VIPRoom
	local o, w, d, h = R.Origin, R.Width, R.Depth, R.Height
	local L = o + Vector3.new(R.Lounge or 0, 0, 0) -- centro del lounge (sillones, barra)
	local model = Instance.new("Model")
	model.Name = "SalaVIP"
	-- 2026-12-21 · Sala de lujo estilo Club de campeones: nogal oscuro con pilastras y molduras doradas, piso de mármol
	-- negro con filos dorados, techo de casetones, luz cálida, alfombra roja de la puerta al ring y vitrina de campeones.
	-- EstiloClaroPass no la repinta (tiene sus propios colores).
	local walnut, panel, gold = Color3.fromRGB(54, 34, 24), Color3.fromRGB(38, 24, 18), Color3.fromRGB(172, 134, 64)
	local warm = Color3.fromRGB(255, 206, 140)
	part(model, "Piso", Vector3.new(w, 1, d), CFrame.new(o + Vector3.new(0, -0.5, 0)), Color3.fromRGB(64, 40, 28), Enum.Material.WoodPlanks)
	for _, x in ipairs({ -w / 2 + 3, w / 2 - 3 }) do
		part(model, "FiloPiso", Vector3.new(0.3, 0.06, d - 6), CFrame.new(o + Vector3.new(x, 0.03, 0)), gold, Enum.Material.Metal)
	end
	for _, z in ipairs({ -d / 2 + 3, d / 2 - 3 }) do
		part(model, "FiloPiso", Vector3.new(w - 6, 0.06, 0.3), CFrame.new(o + Vector3.new(0, 0.03, z)), gold, Enum.Material.Metal)
	end
	-- Techo de casetones: plafón oscuro con vigas doradas.
	part(model, "Techo", Vector3.new(w + 2, 1, d + 2), CFrame.new(o + Vector3.new(0, h + 0.5, 0)), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	for x = -w / 2 + 13, w / 2 - 13, 13 do
		part(model, "VigaTecho", Vector3.new(0.8, 0.8, d), CFrame.new(o + Vector3.new(x, h - 0.4, 0)), walnut, Enum.Material.Wood)
	end
	for z = -d / 2 + 15, d / 2 - 15, 15 do
		part(model, "VigaTecho", Vector3.new(w, 0.8, 0.8), CFrame.new(o + Vector3.new(0, h - 0.4, z)), walnut, Enum.Material.Wood)
	end
	-- Muros: panel de nogal, lambrín más oscuro abajo, moldura y cornisa doradas, pilastras doradas cada 13 studs.
	local walls = { { Vector3.new(0, 0, -d / 2 - 0.5), Vector3.new(w + 2, 0, 1), Vector3.new(1, 0, 0) }, { Vector3.new(0, 0, d / 2 + 0.5), Vector3.new(w + 2, 0, 1), Vector3.new(1, 0, 0) },
		{ Vector3.new(-w / 2 - 0.5, 0, 0), Vector3.new(1, 0, d), Vector3.new(0, 0, 1) }, { Vector3.new(w / 2 + 0.5, 0, 0), Vector3.new(1, 0, d), Vector3.new(0, 0, 1) } }
	-- Tramos de muro que deben quedar libres: {muro, centro a lo largo del muro, medio ancho}.
	local doorSpot = R.Door or Vector3.new(4, 0, d / 2)
	local mirrorSpot = R.Mirror or Vector3.new(-w / 2 + 0.6, 0, 0)
	local clearZones = {
		{ walls[2][1], doorSpot.X, 7.5 }, -- puerta al lobby (sur)
		{ walls[1][1], R.Vitrina or 4, 12 }, -- vitrina y letrero SALA VIP (norte)
		{ walls[3][1], mirrorSpot.Z, 8.5 }, -- espejo (oeste)
	}
	for _, side in ipairs(walls) do
		local at, size, along = side[1], side[2], side[3]
		local inward = -Vector3.new(at.X, 0, at.Z).Unit
		local length = along.X > 0 and size.X or size.Z
		part(model, "Muro", size + Vector3.new(0, h, 0), CFrame.new(o + at + Vector3.new(0, h / 2, 0)), walnut, Enum.Material.Wood)
		local thin = along * length + Vector3.new(0, 0, 0) + (Vector3.one - along - Vector3.yAxis) * 0.3
		part(model, "Lambrin", thin + Vector3.new(0, 5, 0), CFrame.new(o + at + inward * 0.6 + Vector3.new(0, 2.5, 0)), panel, Enum.Material.WoodPlanks)
		part(model, "Moldura", thin + Vector3.new(0, 0.3, 0) + (Vector3.one - along - Vector3.yAxis) * 0.1, CFrame.new(o + at + inward * 0.7 + Vector3.new(0, 5.1, 0)), gold, Enum.Material.Metal)
		part(model, "Zocalo", thin + Vector3.new(0, 0.6, 0) + (Vector3.one - along - Vector3.yAxis) * 0.1, CFrame.new(o + at + inward * 0.7 + Vector3.new(0, 0.3, 0)), Color3.fromRGB(24, 16, 12), Enum.Material.Wood)
		part(model, "Cornisa", thin + Vector3.new(0, 0.7, 0) + (Vector3.one - along - Vector3.yAxis) * 0.4, CFrame.new(o + at + inward * 0.8 + Vector3.new(0, h - 1.4, 0)), gold, Enum.Material.Metal)
		for s = -length / 2 + 6.5, length / 2 - 6.5, 13 do
			-- 2026-12-21: sin pilastras delante de la puerta, la vitrina ni el espejo (tapaban la salida al lobby).
			local blocked = false
			for _, zone in ipairs(clearZones) do
				if (zone[1] - at).Magnitude < 1 and math.abs(s - zone[2]) < zone[3] then blocked = true end
			end
			if blocked then continue end
			local p = o + at + along * s + inward * 0.75
			part(model, "Pilastra", Vector3.new(1.2, h - 2, 0.9), CFrame.new(p + Vector3.new(0, h / 2 - 0.6, 0)), panel, Enum.Material.Wood)
			part(model, "CapitelPilastra", Vector3.new(1.6, 0.5, 1.1), CFrame.new(p + Vector3.new(0, h - 2.4, 0)), gold, Enum.Material.Metal)
			-- Aplique de pared: placa dorada con pantalla ámbar (sin luz real: el tope del mapa es 120 luces).
			part(model, "PlacaAplique", Vector3.new(0.9, 1.6, 0.2), CFrame.new(p + inward * 0.55 + Vector3.new(0, 9, 0)), gold, Enum.Material.Metal, { CastShadow = false })
			part(model, "Aplique", Vector3.new(0.5, 0.8, 0.5), CFrame.new(p + inward * 0.85 + Vector3.new(0, 9.3, 0)), Color3.fromRGB(255, 160, 80), Enum.Material.Neon, { CastShadow = false, Transparency = 0.2 })
		end
	end
	-- Alfombra roja con filo dorado: de la puerta (sur) al ring, en L.
	local door = R.Door or Vector3.new(4, 0, d / 2)
	local ringX, ringZ = R.Ring.X, R.Ring.Z
	local legA = Vector3.new(door.X, 0.05, (door.Z + ringZ) / 2 - 1.5)
	local lenA = door.Z - ringZ + 3
	part(model, "AlfombraOrilla", Vector3.new(7.2, 0.08, lenA), CFrame.new(o + legA), gold, Enum.Material.Fabric)
	part(model, "AlfombraRoja", Vector3.new(6, 0.12, lenA - 0.6), CFrame.new(o + legA + Vector3.new(0, 0.02, 0)), Color3.fromRGB(128, 22, 30), Enum.Material.Fabric)
	local edge = ringX - 14
	local lenB = edge - door.X + 3
	local legB = Vector3.new((door.X + edge) / 2 + 1.5, 0.05, ringZ)
	part(model, "AlfombraOrilla", Vector3.new(lenB, 0.08, 7.2), CFrame.new(o + legB), gold, Enum.Material.Fabric)
	part(model, "AlfombraRoja", Vector3.new(lenB - 0.6, 0.12, 6), CFrame.new(o + legB + Vector3.new(0, 0.02, 0)), Color3.fromRGB(128, 22, 30), Enum.Material.Fabric)
	-- Postes con cordón de terciopelo a los lados de la alfombra.
	for z = door.Z - 6, ringZ + 6, -8 do
		for _, x in ipairs({ door.X - 4.2, door.X + 4.2 }) do
			part(model, "PosteCordon", Vector3.new(0.35, 3.2, 0.35), CFrame.new(o + Vector3.new(x, 1.6, z)), gold, Enum.Material.Metal)
			part(model, "BolaCordon", Vector3.new(0.6, 0.6, 0.6), CFrame.new(o + Vector3.new(x, 3.3, z)), gold, Enum.Material.Metal, { Shape = Enum.PartType.Ball })
			if z - 8 >= ringZ + 6 then
				part(model, "Cordon", Vector3.new(0.18, 0.18, 8), CFrame.new(o + Vector3.new(x, 2.7, z - 4)), Color3.fromRGB(140, 20, 34), Enum.Material.Fabric, { CanCollide = false })
			end
		end
	end
	-- Lounge: alfombra vino con filo dorado, sillones, mesa y barra al fondo.
	part(model, "AlfombraBorde", Vector3.new(30, 0.12, 22), CFrame.new(L + Vector3.new(0, 0.06, 2)), gold, Enum.Material.Fabric)
	part(model, "Alfombra", Vector3.new(29, 0.16, 21), CFrame.new(L + Vector3.new(0, 0.08, 2)), Color3.fromRGB(96, 20, 30), Enum.Material.Fabric)
	sofa(model, CFrame.new(L + Vector3.new(0, 0, 12)) * CFrame.Angles(0, 0, 0))
	sofa(model, CFrame.new(L + Vector3.new(-11, 0, 2)) * CFrame.Angles(0, math.rad(-90), 0))
	sofa(model, CFrame.new(L + Vector3.new(11, 0, 2)) * CFrame.Angles(0, math.rad(90), 0))
	part(model, "Mesa", Vector3.new(7, 0.5, 4), CFrame.new(L + Vector3.new(0, 1.9, 2)), Color3.fromRGB(20, 20, 24), Enum.Material.Marble)
	part(model, "PataMesa", Vector3.new(1.2, 1.7, 1.2), CFrame.new(L + Vector3.new(0, 0.85, 2)), gold, Enum.Material.Metal)
	local bar = L + Vector3.new(0, 0, -d / 2 + 4)
	part(model, "Barra", Vector3.new(24, 3.6, 3), CFrame.new(bar + Vector3.new(0, 1.8, 0)), Color3.fromRGB(52, 32, 22), Enum.Material.Wood)
	part(model, "Cubierta", Vector3.new(24.6, 0.4, 3.6), CFrame.new(bar + Vector3.new(0, 3.8, 0)), Color3.fromRGB(20, 20, 24), Enum.Material.Marble)
	part(model, "Tubo", Vector3.new(24, 0.3, 0.3), CFrame.new(bar + Vector3.new(0, 0.6, 1.7)), gold, Enum.Material.Metal)
	part(model, "LuzBarra", Vector3.new(23, 0.1, 0.2), CFrame.new(bar + Vector3.new(0, 3.5, 1.55)), warm, Enum.Material.Neon, { CastShadow = false })
	for _, x in ipairs({ -8, -4, 4, 8 }) do
		part(model, "Banco", Vector3.new(1.6, 0.4, 1.6), CFrame.new(bar + Vector3.new(x, 2.6, 3)), Color3.fromRGB(110, 24, 34), Enum.Material.Leather, { Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(bar + Vector3.new(x, 2.6, 3)) * CFrame.Angles(0, 0, math.rad(90)), Size = Vector3.new(0.4, 1.6, 1.6) })
		part(model, "PataBanco", Vector3.new(0.3, 2.4, 0.3), CFrame.new(bar + Vector3.new(x, 1.2, 3)), gold, Enum.Material.Metal)
	end
	-- Repisa de botellas detrás de la barra.
	part(model, "RepisaBar", Vector3.new(20, 0.3, 1.2), CFrame.new(bar + Vector3.new(0, 7, -2.2)), Color3.fromRGB(40, 26, 18), Enum.Material.Wood)
	for x = -9, 9, 1.5 do
		local tint = ({ Color3.fromRGB(60, 110, 60), Color3.fromRGB(120, 60, 30), Color3.fromRGB(180, 140, 60) })[(math.floor(x * 2) % 3) + 1]
		part(model, "Botella", Vector3.new(1.4, 0.45, 0.45), CFrame.new(bar + Vector3.new(x, 7.85, -2.2)) * CFrame.Angles(0, 0, math.rad(90)), tint, Enum.Material.Glass, { Shape = Enum.PartType.Cylinder, CastShadow = false })
	end
	-- Vitrina de campeones en el muro del fondo, entre la barra y el ring, y el letrero grande SALA VIP arriba.
	local caseAt = o + Vector3.new(R.Vitrina or 4, 0, -d / 2 + 1.8)
	trophyCase(model, caseAt, 14)
	local signPart = part(model, "Letrero", Vector3.new(22, 4.4, 0.3), CFrame.new(caseAt + Vector3.new(0, 15.2, -0.6)), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	Sign.Board(signPart, { Title = "SALA VIP", Icon = "Corona", Color = M.VIPColor }, "Back", 50)
	-- Candiles: 2 luces cálidas (con el foco del ring VIP el mapa queda en el tope de 120).
	for _, spot in ipairs({ L + Vector3.new(0, 0, 2), o + Vector3.new(door.X, 0, 6) }) do
		local at = spot + Vector3.new(0, h - 5, 0)
		part(model, "Cable", Vector3.new(0.12, 4.4, 0.12), CFrame.new(at + Vector3.new(0, 2.6, 0)), Color3.fromRGB(20, 20, 22), Enum.Material.Metal)
		part(model, "AroCandil", Vector3.new(0.35, 5, 5), CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90)), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
		for k = 0, 5 do
			local a = k * math.pi / 3
			part(model, "Vela", Vector3.new(0.35, 0.8, 0.35), CFrame.new(at + Vector3.new(math.cos(a) * 2.2, 0.55, math.sin(a) * 2.2)), warm, Enum.Material.Neon, { CastShadow = false })
		end
		local lamp = part(model, "Lampara", Vector3.new(1.2, 1.2, 1.2), CFrame.new(at + Vector3.new(0, -0.4, 0)), warm, Enum.Material.Neon, { Shape = Enum.PartType.Ball, CastShadow = false })
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows = 46, 2.2, Color3.fromRGB(255, 196, 130), false
		light.Parent = lamp
	end
	chestPrompt = vipChest(model, o + (R.Chest or Vector3.new(-6, 0, -d / 2 + 5)))
	mirrorPrompt = vipMirror(model, o + (R.Mirror or Vector3.new(-w / 2 + 0.6, 0, 0)))
	-- Puerta de salida (sur): portal con marco dorado, doble hoja de nogal con tableros y jaladeras doradas, y el
	-- letrero LOBBY centrado arriba (2026-12-21: antes era una placa gris lisa).
	local doorAt = o + Vector3.new(door.X, 0, d / 2 - 0.7) -- delante de lambrín y molduras
	local face = CFrame.lookAt(doorAt, doorAt - Vector3.new(0, 0, 1)) -- mira hacia dentro de la sala
	local leaf = Color3.fromRGB(44, 27, 19)
	for _, x in ipairs({ -4.6, 4.6 }) do
		part(model, "MarcoPuerta", Vector3.new(1, 11.2, 0.9), face * CFrame.new(x, 5.6, -0.25), gold, Enum.Material.Metal)
		part(model, "BaseMarcoPuerta", Vector3.new(1.4, 0.8, 1.2), face * CFrame.new(x, 0.4, -0.3), panel, Enum.Material.Wood)
	end
	part(model, "DintelPuerta", Vector3.new(10.6, 1, 0.9), face * CFrame.new(0, 11.2, -0.25), gold, Enum.Material.Metal)
	local exit = part(model, "Salida", Vector3.new(8.2, 10.7, 0.4), face * CFrame.new(0, 5.35, 0), leaf, Enum.Material.Wood)
	part(model, "JuntaPuerta", Vector3.new(0.12, 10.5, 0.1), face * CFrame.new(0, 5.35, -0.25), Color3.fromRGB(20, 12, 8), Enum.Material.Wood, { CastShadow = false })
	for _, x in ipairs({ -2.05, 2.05 }) do
		for _, y in ipairs({ 2.6, 7.6 }) do
			part(model, "TableroPuerta", Vector3.new(3, y < 5 and 3.4 or 4.6, 0.12), face * CFrame.new(x, y + (y < 5 and 0 or 0.4), -0.26), Color3.fromRGB(58, 36, 25), Enum.Material.WoodPlanks, { CastShadow = false })
		end
		part(model, "Jaladera", Vector3.new(0.18, 2.2, 0.18), face * CFrame.new(x > 0 and 0.5 or -0.5, 5.4, -0.42), gold, Enum.Material.Metal, { CastShadow = false })
	end
	local exitSign = part(model, "LetreroSalida", Vector3.new(9, 1.9, 0.3), face * CFrame.new(0, 12.9, -0.3), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	Sign.Board(exitSign, { Title = "LOBBY", Icon = "Flecha", Color = M.VIPColor }, "Front", 40)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "SalirVIP", "Volver al lobby", "Sala VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, 12, false
	prompt.Parent = exit
	vipSpawn = o + Vector3.new(door.X, 4, d / 2 - 7)
	model.Parent = workspace
	return prompt
end
local function buildVIPPortal()
	local position = M.VIPRoom.Portal
	local model = Instance.new("Model")
	model.Name = "PortalVIP"
	local gold = Color3.fromRGB(196, 156, 74)
	for _, x in ipairs({ -4, 4 }) do part(model, "Marco", Vector3.new(0.6, 10, 0.8), CFrame.new(position + Vector3.new(x, 5, 0)), gold, Enum.Material.Metal) end
	local door = part(model, "Puerta", Vector3.new(7.4, 9, 0.4), CFrame.new(position + Vector3.new(0, 4.5, 0)), Color3.fromRGB(46, 24, 30), Enum.Material.DiamondPlate)
	local signPart = part(model, "Rotulo", Vector3.new(9, 2, 0.2), CFrame.new(position + Vector3.new(0, 10.5, 0.2)), gold, Enum.Material.Metal)
	Sign.Board(signPart, { Title = "SALA VIP", Icon = "Corona", Color = M.VIPColor }, "Both", 35)
	part(model, "Dintel", Vector3.new(9.4,2.3,.55), CFrame.new(position + Vector3.new(0,10.5,0)), gold, Enum.Material.Metal)
	signPart.Position, signPart.Size = position + Vector3.new(0,10.5,0), Vector3.new(9,2,.6)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = gold, 10, 1.2, false, signPart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "EntrarVIP", "Entrar", "Sala VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, 12, false
	prompt.Parent = door
	model.Parent = workspace
	return prompt
end
local function inRoom(position)
	local R = M.VIPRoom
	local rel = position - R.Origin
	return math.abs(rel.X) < R.Width / 2 + 2 and math.abs(rel.Z) < R.Depth / 2 + 2 and rel.Y > -5 and rel.Y < R.Height + 5
end
local function teleport(player, target)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or player:GetAttribute("EnPelea") or player:GetAttribute("TrainingStation") or player:GetAttribute("Aparato") then
		return false
	end
	pcall(function() player:RequestStreamAroundAsync(target, 3) end)
	if player.Character ~= character then return false end
	character:PivotTo(CFrame.lookAt(target, target + Vector3.new(0, 0, -1)))
	root.AssemblyLinearVelocity = Vector3.zero
	return true
end
-- Amigos (2026-12-21): un amigo de Roblox de alguien con VIP puede entrar mientras ese VIP esté en la sala (para pelear
-- en el ring privado). IsFriendsWith consulta la web: se guarda el resultado.
local friends = {}
local function areFriends(a, b)
	local key = math.min(a.UserId, b.UserId) .. ":" .. math.max(a.UserId, b.UserId)
	if friends[key] == nil then
		local ok, result = pcall(function() return a:IsFriendsWith(b.UserId) end)
		if not ok then return false end
		friends[key] = result == true
	end
	return friends[key]
end
local function inside(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and inRoom(root.Position)
end
local function allowedInRoom(player)
	if hasVIP(player) then return true end
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and hasVIP(other) and inside(other) and areFriends(other, player) then return true end
	end
	return false
end
local function enterVIP(player)
	if not allowedInRoom(player) then
		OpenShopEvent:FireClient(player, "Pases")
		return false, "La sala VIP es del pase VIP (o entra con un amigo VIP que esté adentro)"
	end
	return teleport(player, vipSpawn)
end

---------------------------------------------------------------- cofre diario y espejo VIP (2026-12-21)
local function openChest(player)
	if not ready(player) then return end
	if not hasVIP(player) then notice(player, "El cofre diario es del pase VIP") return end
	local perfil = playerData.GetField(player, "Perfil") or {}
	local day = today()
	if perfil.CofreVIP == day then
		local left = (day + 1) * 86400 - os.time()
		notice(player, string.format("Ya abriste el cofre de hoy. Vuelve en %dh %02dm", left // 3600, left % 3600 // 60))
		return
	end
	perfil.CofreVIP = day
	if not playerData.SetField(player, "Perfil", perfil) then notice(player, "No se pudo, intenta otra vez") return end
	playerData.AddCoins(player, M.VIPChest.Coins) -- sin x2 y fuera del tope por hora (docs/ECONOMIA.md)
	player:SetAttribute("CofreVIPDia", day)
	CoinsEvent:FireClient(player, M.VIPChest.Coins, "Cofre VIP") -- el aviso de monedas de siempre
end

local MirrorEvent
local mirrorUntil, lastTry = {}, {}
local function stopMirror(player, tell)
	if not mirrorUntil[player] then return end
	mirrorUntil[player] = nil
	economy.Preview(player, nil)
	if tell and player.Parent then MirrorEvent:FireClient(player, "Cerrar") end
end
local function onMirror(player, action, kind, id)
	if action == "Quitar" or action == "Cerrar" then stopMirror(player, action == "Quitar") return end
	if action ~= "Probar" or not mirrorUntil[player] or not inside(player) or not allowedInRoom(player) then return end
	if type(kind) ~= "string" or type(id) ~= "string" or not table.find(M.VIPMirror.Kinds, kind) then return end
	local item = Cosmetics.Item(kind, id)
	if not item then return end
	if os.clock() - (lastTry[player] or -math.huge) < 0.4 then return end
	lastTry[player] = os.clock()
	mirrorUntil[player] = os.clock() + M.VIPMirror.Seconds
	if kind == "Festejo" then
		local character = player.Character
		if character and not character:GetAttribute("EnPelea") then economy.PlayEmote(character, id, false) end
	else
		economy.Preview(player, kind, id)
	end
end
-- Punto de regreso al lobby: frente a la puerta VIP. LobbyPlaza lo pone en M.VIPRoom.Return al mover la puerta.
local function lobbyPoint() return M.VIPRoom.Return or (M.VIPRoom.Portal + Vector3.new(0, 3.5, -8)) end

---------------------------------------------------------------- pedidos del cliente
local function onShop(player, action, key, extra)
	if not ready(player) then return { Error = "Cargando tus datos…" } end
	if action == "Producto" then
		local product = type(key) == "string" and M.Products[key]
		if not product then return { Error = "No válido" } end
		-- Porra desde la zona de espectadores: extra = { Ring = n, Lado = "Rojo"/"Azul" }. Solo vale el ring que
		-- el servidor ve que estás mirando (atributo Espectador de EspectadorService) y nunca si estás peleando.
		if product.Kind == "Porra" then
			local ring = type(extra) == "table" and tonumber(extra.Ring)
			if ring and ring == player:GetAttribute("Espectador") and not player:GetAttribute("EnPelea") then
				local side = (extra.Lado == "Rojo" or extra.Lado == "Azul") and extra.Lado or nil
				pendingPorra[player] = { Ring = ring, Lado = side, At = os.clock() }
			else
				pendingPorra[player] = nil
			end
		end
		local ok, why = canBuy(player, key, product)
		if not ok then return { Error = why } end
		MarketplaceService:PromptProductPurchase(player, product.ProductId)
		return { Prompted = true }
	elseif action == "Pase" then
		local pass = type(key) == "string" and M.Passes[key]
		if not pass then return { Error = "No válido" } end
		if (pass.GamePassId or 0) == 0 then return { Error = "Próximamente" } end
		if player:GetAttribute("Pase" .. key) then return { Error = "Ya tienes este pase" } end
		MarketplaceService:PromptGamePassPurchase(player, pass.GamePassId)
		return { Prompted = true }
	elseif action == "Titulo" then
		-- key = número de título (0 = sin título); extra = id de color. Texto fijo del juego: no necesita filtro.
		if not titleUnlocked(player) then return { Error = "Primero desbloquea título y color" } end
		if os.clock() - (lastTitle[player] or -math.huge) < M.TitleCooldownSeconds then return { Error = "Espera un momento" } end
		local title = type(key) == "number" and M.Titles[key] or nil
		if type(key) == "number" and key ~= 0 and not title then return { Error = "No válido" } end
		local color
		for _, c in ipairs(M.NameColors) do if c.Id == extra then color = c.Id end end
		lastTitle[player] = os.clock()
		local perfil = playerData.GetField(player, "Perfil") or {}
		perfil.Titulo, perfil.Color = title, color
		if not playerData.SetField(player, "Perfil", perfil) then return { Error = "No se pudo, intenta otra vez" } end
		publish(player)
		return { Ok = true }
	elseif action == "SalaVIP" then
		local ok, why = enterVIP(player)
		return ok and { Ok = true } or { Error = why or "Termina lo que estás haciendo" }
	end
	return { Error = "No válido" }
end

function Service.Start(dataService, economyService, fightService)
	playerData, economy, fight = dataService, economyService, fightService
	ShopFunction = remote("Tienda", "RemoteFunction")
	PorraEvent = remote("Porra", "RemoteEvent")
	NoticeEvent = remote("AvisoCompra", "RemoteEvent")
	OpenShopEvent = remote("AbrirTienda", "RemoteEvent")
	CoinsEvent = remote("Monedas", "RemoteEvent")
	local lastChange = setmetatable({}, {__mode="k"})
	remote("AjustarAudio", "RemoteEvent").OnServerEvent:Connect(function(player, music, effects, fixedCamera)
		local now = os.clock()
		if now - (lastChange[player] or -1) < .08 then return end
		lastChange[player] = now
		if type(music) == "number" and type(effects) == "number" then
			-- 2026-12-21: también guarda la opción «Cámara fija en pelea» (No por defecto).
			playerData.SetField(player,"Audio",{Musica=music,Efectos=effects,CamaraFija=fixedCamera == true})
		end
	end)
	ShopFunction.OnServerInvoke = onShop
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then return end
		for key, pass in pairs(M.Passes) do
			if pass.GamePassId == passId and passId ~= 0 then
				player:SetAttribute("Pase" .. key, true)
				notice(player, "¡Pase " .. pass.Name .. " activo!")
			end
		end
	end)
	local exitPrompt = buildVIPRoom()
	buildVIPPortal().Triggered:Connect(function(player) enterVIP(player) end)
	exitPrompt.Triggered:Connect(function(player) stopMirror(player, true) teleport(player, lobbyPoint()) end)
	MirrorEvent = remote("EspejoVIP", "RemoteEvent")
	MirrorEvent.OnServerEvent:Connect(onMirror)
	chestPrompt.Triggered:Connect(openChest)
	mirrorPrompt.Triggered:Connect(function(player)
		if not allowedInRoom(player) then return end
		mirrorUntil[player] = os.clock() + M.VIPMirror.Seconds
		MirrorEvent:FireClient(player, "Abrir")
	end)

	local function track(player)
		task.spawn(checkPasses, player)
		-- Cuando cargan los datos: la temporada (misiones del día) y la vista.
		local function loaded()
			if not ready(player) then return end
			if M.SeasonActive() then store(player, (function() local t = seasonOf(player) claim(player, t) return t end)()) end
			publish(player)
		end
		player:GetAttributeChangedSignal("EstadoDatos"):Connect(loaded)
		loaded()
	end
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(track, player) end
	Players.PlayerRemoving:Connect(function(player) pendingPorra[player] = nil
		lastTitle[player], lastPorra[player], mirrorUntil[player], lastTry[player], fightStreak[player] = nil, nil, nil, nil, nil end)

	-- Guardia de la sala VIP, cambio de día de las misiones y fin de los boosts (cada 2 s).
	task.spawn(function()
		local day = today()
		while true do
			task.wait(2)
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if root and inRoom(root.Position) and not allowedInRoom(player) then stopMirror(player, true) teleport(player, lobbyPoint()) end
				-- El espejo se quita solo al salir de la sala o al pasar el tiempo.
				if mirrorUntil[player] and (not root or not inRoom(root.Position) or os.clock() > mirrorUntil[player]) then stopMirror(player, true) end
			end
			if today() ~= day then
				day = today()
				for _, player in ipairs(Players:GetPlayers()) do
					if ready(player) and M.SeasonActive() then store(player, seasonOf(player)) end
				end
			end
		end
	end)
end

-- Solo pruebas en Studio (StudioDebug → «Monetizacion»): entrega un producto como si se hubiera comprado,
-- por el mismo camino que un recibo real (con un recibo de prueba), sin cobrar nada.
function Service.DebugGrant(player, key)
	local product = M.Products[key]
	if not product then return "producto?" end
	local receipt = "prueba-" .. key .. "-" .. os.clock()
	if not grantProduct(player, key, product) then return "no se entregó" end
	playerData.AddReceipt(player, receipt)
	return playerData.SaveNow(player) and "entregado" or "entregado sin guardar"
end
-- Zona de espectadores: lanza la porra como si la hubieras comprado mirando ese ring (sin cobrar ni guardar nada).
-- Devuelve el ring al que fue y el aviso. Solo para pruebas en Studio (StudioDebug → Monetizacion).
function Service.DebugPorra(player, key, ring, side)
	local product = M.Products[key]
	if not product or product.Kind ~= "Porra" then return "porra?" end
	pendingPorra[player] = { Ring = ring, Lado = side, At = os.clock() }
	local watched = fight.RingStatus(ring)
	playPorra(player, product)
	return watched and watched.Display or "cercano"
end
function Service.DebugReceipt(player, key, purchaseId)
	-- Simula el mismo recibo dos veces para comprobar que solo se entrega una vez.
	local product = M.Products[key] or Cosmetics.CrateById[key]
	if not product or (product.ProductId or 0) == 0 then return "producto?" end
	local info = { PlayerId = player.UserId, ProductId = product.ProductId, PurchaseId = purchaseId or ("prueba-repetido-" .. key) }
	local a = processReceipt(info)
	local b = processReceipt(info)
	return tostring(a) .. " / " .. tostring(b)
end
function Service.DebugXP(player, amount, key, n)
	Service.Progress(player, amount, key and { [key] = n or 1 } or nil)
	return player:GetAttribute("TemporadaXP")
end
function Service.DebugPass(player, key, owns)
	player:SetAttribute("Pase" .. key, owns)
	return true
end

return Service
