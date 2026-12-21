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
local Stats = require(ReplicatedStorage.Config.Stats)
local Sign = require(ReplicatedStorage.SignKit)

local Service = {}
local playerData, economy, fight
local ShopFunction, PorraEvent, NoticeEvent, OpenShopEvent, CoinsEvent
local lastTitle, lastPorra = {}, {}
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
	player:SetAttribute("Titulo", perfil.Titulo)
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
local function allCapped(player)
	local snapshot = playerData.GetSnapshot(player)
	if not snapshot then return false end
	local cap = Stats.RankCaps[snapshot.Rango]
	for _, name in ipairs(Stats.Names) do
		if (snapshot[name] or 0) < cap then return false end
	end
	return true
end
-- Misiones del día: las mismas para todos; quien ya tiene todos sus stats al tope cambia «entrenar» por otra.
local function missionsFor(player, day)
	local ids = M.MissionsOf(day)
	if allCapped(player) then
		for i, id in ipairs(ids) do
			if M.Missions[id].Key == "Entreno" then
				for other = 1, #M.Missions do
					if M.Missions[other].Key ~= "Entreno" and not table.find(ids, other) then ids[i] = other break end
				end
			end
		end
	end
	return ids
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
-- Progreso de temporada: XP y misiones (Key = Pelea, Victoria, Golpe, Esquive, Entreno).
function Service.Progress(player, xp, counts)
	if not ready(player) or not M.SeasonActive() then return end
	local t = seasonOf(player)
	local before = M.LevelOf(t.XP)
	addXP(t, xp or 0)
	for i, id in ipairs(t.Ids) do
		local mission = M.Missions[id]
		local n = mission and counts and counts[mission.Key]
		if n and n > 0 and (t.Hechas[i] or 0) == 0 then
			t.Mis[i] = math.min(mission.Goal, (t.Mis[i] or 0) + math.floor(n))
			if t.Mis[i] >= mission.Goal then
				t.Hechas[i] = 1
				addXP(t, mission.XP)
				notice(player, "¡Misión cumplida! +" .. mission.XP .. " XP")
			end
		end
	end
	if M.LevelOf(t.XP) > before then notice(player, "¡Completaste el nivel " .. M.LevelOf(t.XP) .. " del pase!") end
	claim(player, t)
	store(player, t)
end

function Service.FightEnded(player, stats)
	if stats.abandoned or (stats.seconds or 0) < Cosmetics.Coins.MinFightSeconds then return 0 end
	local xp = M.Season.XP.Pelea + (stats.won and M.Season.XP.Victoria or 0)
	Service.Progress(player, xp, { Pelea = 1, Victoria = stats.won and 1 or 0, Golpe = stats.hits or 0, Esquive = stats.dodges or 0 })
	return M.SeasonActive() and xp or 0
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
	local ring = fight.CheerRing(root and root.Position)
	local position = ring and ring.Position or (root and root.Position + Vector3.new(0, 6, 0))
	if position then PorraEvent:FireAllClients(product.Porra, position, player.DisplayName, ring and ring.Name) end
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
		if not fight.CheerRing(nil) then return false, "No hay peleas ahora: vuelve cuando alguien esté peleando" end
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
-- Cofre diario VIP: caja de madera oscura con herrajes dorados y su letrero flotante.
local function vipChest(parent, at)
	local wood, gold = Color3.fromRGB(58, 34, 24), Color3.fromRGB(214, 170, 74)
	local base = CFrame.new(at) * CFrame.Angles(0, 0, 0)
	part(parent, "CofreCuerpo", Vector3.new(4.4, 2.4, 2.8), base * CFrame.new(0, 1.2, 0), wood, Enum.Material.WoodPlanks)
	local lid = part(parent, "CofreTapa", Vector3.new(4.5, 0.9, 2.9), base * CFrame.new(0, 2.85, 0), wood:Lerp(Color3.new(0, 0, 0), 0.15), Enum.Material.WoodPlanks)
	for _, x in ipairs({ -1.7, 0, 1.7 }) do
		part(parent, "CofreHerraje", Vector3.new(0.35, 3.4, 3), base * CFrame.new(x, 1.7, 0), gold, Enum.Material.Metal)
	end
	part(parent, "CofreBroche", Vector3.new(0.8, 0.9, 0.2), base * CFrame.new(0, 2.3, 1.5), gold, Enum.Material.Metal)
	part(parent, "CofreBase", Vector3.new(5.2, 0.3, 3.6), base * CFrame.new(0, 0.15, 0), Color3.fromRGB(30, 26, 24), Enum.Material.Marble)
	local board = Instance.new("BillboardGui")
	board.Name, board.Size, board.StudsOffset, board.MaxDistance, board.LightInfluence = "LetreroCofre", UDim2.fromScale(7, 1.7), Vector3.new(0, 2.6, 0), 45, 0
	board.Parent = lid
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Size, label.TextScaled, label.Font = 1, UDim2.fromScale(1, 1), true, Enum.Font.MontserratBlack
	label.Text, label.TextColor3 = "COFRE DIARIO VIP · " .. M.VIPChest.Coins, M.VIPColor
	label.Parent = board
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromRGB(20, 16, 24), 3, label
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "AbrirCofreVIP", "Abrir cofre", "Cofre diario VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = Enum.KeyCode.E, 9, false, 0.4
	prompt.Parent = lid
	return prompt
end
-- Espejo de prueba: marco dorado en el muro con vidrio que refleja; mira hacia +x (dentro de la sala).
local function vipMirror(parent, at)
	local gold = Color3.fromRGB(214, 170, 74)
	local face = CFrame.lookAt(at, at + Vector3.new(1, 0, 0))
	part(parent, "MarcoEspejo", Vector3.new(7.4, 11.4, 0.4), face * CFrame.new(0, 6.4, -0.2), gold, Enum.Material.Metal)
	local glass = part(parent, "Espejo", Vector3.new(6.6, 10.6, 0.2), face * CFrame.new(0, 6.4, -0.45), Color3.fromRGB(58, 72, 84), Enum.Material.SmoothPlastic)
	glass.Reflectance, glass.Transparency = 0.35, 0 -- pieza chica: liso y oscuro con reflejo (el vidrio claro se veía blanco)
	local plate = part(parent, "PlacaEspejo", Vector3.new(7, 1.6, 0.25), face * CFrame.new(0, 12.9, -0.3), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	Sign.Board(plate, { Title = "ESPEJO DE PRUEBA", Icon = "Corona", Color = M.VIPColor }, "Back", 40)
	local spot = part(parent, "PuntoEspejo", Vector3.new(2, 2, 2), face * CFrame.new(0, 2, -3), gold, Enum.Material.Metal)
	spot.Transparency, spot.CanCollide, spot.CanQuery = 1, false, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "ProbarCosmeticos", "Probar cosméticos", "Espejo VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, 9, false
	prompt.Parent = spot
	return prompt
end
local function buildVIPRoom()
	local R = M.VIPRoom
	local o, w, d, h = R.Origin, R.Width, R.Depth, R.Height
	local L = o + Vector3.new(R.Lounge or 0, 0, 0) -- centro del lounge (sillones, barra y vitrina)
	local model = Instance.new("Model")
	model.Name = "SalaVIP"
	local wood, brick, gold = Color3.fromRGB(78, 52, 36), Color3.fromRGB(66, 44, 40), Color3.fromRGB(196, 156, 74)
	part(model, "Piso", Vector3.new(w, 1, d), CFrame.new(o + Vector3.new(0, -0.5, 0)), wood, Enum.Material.WoodPlanks)
	part(model, "Techo", Vector3.new(w + 2, 1, d + 2), CFrame.new(o + Vector3.new(0, h + 0.5, 0)), Color3.fromRGB(34, 32, 38), Enum.Material.Concrete)
	for _, side in ipairs({ { Vector3.new(0, h / 2, -d / 2 - 0.5), Vector3.new(w + 2, h, 1) }, { Vector3.new(0, h / 2, d / 2 + 0.5), Vector3.new(w + 2, h, 1) },
		{ Vector3.new(-w / 2 - 0.5, h / 2, 0), Vector3.new(1, h, d) }, { Vector3.new(w / 2 + 0.5, h / 2, 0), Vector3.new(1, h, d) } }) do
		part(model, "Muro", side[2], CFrame.new(o + side[1]), brick, Enum.Material.Brick)
		-- zoclo y cornisa dorados
		local trim = Vector3.new(side[2].X > 1 and side[2].X or 0.4, 0.5, side[2].Z > 1 and side[2].Z or 0.4)
		local inward = -Vector3.new(side[1].X, 0, side[1].Z).Unit * 0.55
		part(model, "Zoclo", trim + Vector3.new(0, 0.5, 0), CFrame.new(o + Vector3.new(side[1].X, 0.5, side[1].Z) + inward), Color3.fromRGB(40, 28, 22), Enum.Material.Wood)
		part(model, "Cornisa", trim, CFrame.new(o + Vector3.new(side[1].X, h - 0.6, side[1].Z) + inward), gold, Enum.Material.Metal)
	end
	-- Alfombra roja con borde dorado
	part(model, "AlfombraBorde", Vector3.new(30, 0.12, 22), CFrame.new(L + Vector3.new(0, 0.06, 2)), gold, Enum.Material.Fabric)
	part(model, "Alfombra", Vector3.new(29, 0.16, 21), CFrame.new(L + Vector3.new(0, 0.08, 2)), Color3.fromRGB(104, 22, 30), Enum.Material.Fabric)
	-- Sillones frente a frente
	sofa(model, CFrame.new(L + Vector3.new(0, 0, 12)) * CFrame.Angles(0, 0, 0))
	sofa(model, CFrame.new(L + Vector3.new(-11, 0, 2)) * CFrame.Angles(0, math.rad(-90), 0))
	sofa(model, CFrame.new(L + Vector3.new(11, 0, 2)) * CFrame.Angles(0, math.rad(90), 0))
	part(model, "Mesa", Vector3.new(7, 0.5, 4), CFrame.new(L + Vector3.new(0, 1.9, 2)), Color3.fromRGB(26, 26, 30), Enum.Material.Marble)
	part(model, "PataMesa", Vector3.new(1.2, 1.7, 1.2), CFrame.new(L + Vector3.new(0, 0.85, 2)), gold, Enum.Material.Metal)
	-- Barra al fondo
	local bar = L + Vector3.new(0, 0, -d / 2 + 4)
	part(model, "Barra", Vector3.new(24, 3.6, 3), CFrame.new(bar + Vector3.new(0, 1.8, 0)), Color3.fromRGB(58, 38, 26), Enum.Material.WoodPlanks)
	part(model, "Cubierta", Vector3.new(24.6, 0.4, 3.6), CFrame.new(bar + Vector3.new(0, 3.8, 0)), Color3.fromRGB(30, 30, 34), Enum.Material.Marble)
	part(model, "Tubo", Vector3.new(24, 0.3, 0.3), CFrame.new(bar + Vector3.new(0, 0.6, 1.7)), gold, Enum.Material.Metal)
	-- Vitrina con cinturón de campeón (en el muro del fondo)
	local belt = L + Vector3.new(0, 8.5, -d / 2 + 0.6)
	part(model, "Vitrina", Vector3.new(10, 5, 0.6), CFrame.new(belt), Color3.fromRGB(20, 20, 26), Enum.Material.Wood)
	part(model, "Cinturon", Vector3.new(7, 1.4, 0.3), CFrame.new(belt + Vector3.new(0, 0, 0.4)), Color3.fromRGB(40, 30, 24), Enum.Material.Leather)
	part(model, "Placa", Vector3.new(2.6, 2.4, 0.4), CFrame.new(belt + Vector3.new(0, 0, 0.55)), gold, Enum.Material.Metal)
	-- Trofeos sobre la barra
	for i, x in ipairs({ -8, -4, 4, 8 }) do
		local base = bar + Vector3.new(x, 4, 0)
		part(model, "TrofeoBase", Vector3.new(1, 0.5, 1), CFrame.new(base + Vector3.new(0, 0.25, 0)), Color3.fromRGB(30, 30, 34), Enum.Material.Marble)
		part(model, "Trofeo", Vector3.new(1.4 + i % 2 * 0.4, 0.7, 0.7), CFrame.new(base + Vector3.new(0, 1.2, 0)), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(base + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)) })
	end
	-- Letrero
	local signPart = part(model, "Letrero", Vector3.new(14, 3, 0.3), CFrame.new(L + Vector3.new(0, h - 3.5, -d / 2 + 0.3)), Color3.fromRGB(30, 22, 18), Enum.Material.Wood)
	Sign.Board(signPart, { Title = "SALA VIP", Icon = "Corona", Color = M.VIPColor }, "Back", 60)
	-- Lámparas colgantes: 2 luces (con el foco del ring VIP el mapa queda en el tope de 120).
	for _, spot in ipairs({ Vector3.new(0, 0, 4), Vector3.new(0, 0, -d / 2 + 6) }) do
		local at = L + spot + Vector3.new(0, h - 6, 0)
		part(model, "Cable", Vector3.new(0.12, 5.6, 0.12), CFrame.new(at + Vector3.new(0, 3.2, 0)), Color3.fromRGB(20, 20, 22), Enum.Material.Metal)
		part(model, "Pantalla", Vector3.new(1, 2.6, 2.6), CFrame.new(at + Vector3.new(0, 0.5, 0)), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(at + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)) })
		local lamp = part(model, "Lampara", Vector3.new(1.6, 0.3, 1.6), CFrame.new(at), Color3.fromRGB(255, 226, 170), Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows = 34, 2.4, Color3.fromRGB(255, 210, 150), false
		light.Parent = lamp
	end
	-- Cofre diario y espejo de prueba (2026-12-21).
	chestPrompt = vipChest(model, o + (R.Chest or Vector3.new(-6, 0, -d / 2 + 5)))
	mirrorPrompt = vipMirror(model, o + (R.Mirror or Vector3.new(-w / 2 + 0.6, 0, 0)))
	-- Puerta de salida
	local door = part(model, "Salida", Vector3.new(7, 9, 0.4), CFrame.new(L + Vector3.new(0, 4.5, d / 2 - 0.1)), Color3.fromRGB(36, 56, 67), Enum.Material.DiamondPlate)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "SalirVIP", "Volver al lobby", "Sala VIP"
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = Enum.KeyCode.E, 12, false
	prompt.Parent = door
	vipSpawn = L + Vector3.new(0, 4, d / 2 - 7)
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
	remote("AjustarAudio", "RemoteEvent").OnServerEvent:Connect(function(player, music, effects)
		local now = os.clock()
		if now - (lastChange[player] or -1) < .08 then return end
		lastChange[player] = now
		if type(music) == "number" and type(effects) == "number" then
			playerData.SetField(player,"Audio",{Musica=music,Efectos=effects})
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
		-- XP por entrenar: cada punto entero de stat que sube.
		for _, stat in ipairs(Stats.Names) do
			local last = player:GetAttribute(stat)
			player:GetAttributeChangedSignal(stat):Connect(function()
				local value = player:GetAttribute(stat)
				if type(value) == "number" and type(last) == "number" and value > last then
					local points = value - last
					Service.Progress(player, points * M.Season.XP.PuntoEntreno, { Entreno = points })
				end
				last = value
			end)
		end
	end
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(track, player) end
	Players.PlayerRemoving:Connect(function(player) lastTitle[player], lastPorra[player], mirrorUntil[player], lastTry[player] = nil, nil, nil, nil end)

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
