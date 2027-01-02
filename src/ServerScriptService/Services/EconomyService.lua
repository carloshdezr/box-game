-- Economía (2026-12-09): monedas por jugar, cajas de guantes y remates, inventario y equipar.
-- Todo es cosmético: nada aquí toca daño, velocidad ni stats. Valores en Config/Cosmetics.lua.
-- El servidor decide el premio ANTES de que el cliente gire la ruleta; el cliente solo lo muestra.
-- Cajas con Robux: Developer Products (IDs en Config/Cosmetics) y solo si PolicyService lo permite.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local Cosmetics = require(ReplicatedStorage.Config.Cosmetics)
local Stats = require(ReplicatedStorage.Config.Stats)
local Rig = require(ReplicatedStorage.BoxerRig)
local Comunidad = require(ReplicatedStorage.Config.Comunidad)
local Monetizacion = require(ReplicatedStorage.Config.Monetizacion)

local Economy = {}
local playerData
local earned = {} -- [player] = { {t, amount}, ... } de la última hora (anti-farmeo)
local rng = Random.new()

local function remote(name, class)
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	local r = folder:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name, r.Parent = name, folder
	end
	return r
end

local CoinsEvent, CrateFunction, EquipEvent, CrateShown

---------------------------------------------------------------- monedas
-- x2 con el boost de 15 min o el pase x2 permanente (no se suman entre sí). Config/Monetizacion.
-- 2027-01-02: +10 % si es miembro del grupo (Config/Comunidad, atributo MiembroGrupo); nunca pasa del tope x2.
function Economy.CoinMultiplier(player)
	local base = 1
	if player:GetAttribute("PaseMonedasX2") == true or playerData.BoostActive(player, "Monedas") then
		base = Monetizacion.CoinMultiplier
	end
	if player:GetAttribute("MiembroGrupo") == true then
		base = math.min(base * (1 + (Comunidad.Group.CoinBonus or 0)), Monetizacion.CoinMultiplier)
	end
	return base
end

-- ¿Se pueden conseguir monedas con Robux? (boost x2, pase x2 o el pase de temporada, que da monedas). En cuanto
-- uno de ellos tenga ID, la caja básica cuenta como «objeto aleatorio pagado» y se oculta donde PolicyService
-- lo prohíbe.
function Economy.CoinsBuyable()
	local p = Monetizacion.Products
	return (p.MonedasX2.ProductId or 0) ~= 0 or (p.PaseTemporada.ProductId or 0) ~= 0
		or (Monetizacion.Passes.MonedasX2.GamePassId or 0) ~= 0
end

-- Suma monedas respetando el tope por hora (contado sobre las monedas normales; con x2 llega el doble).
-- Devuelve lo que de verdad sumó.
function Economy.Award(player, amount, reason)
	if type(amount) ~= "number" or amount <= 0 then return 0 end
	local now = os.clock()
	local list = earned[player] or {}
	earned[player] = list
	local total = 0
	for i = #list, 1, -1 do
		if now - list[i][1] > 3600 then table.remove(list, i) else total += list[i][2] end
	end
	local room = Cosmetics.Coins.HourlyCap - total
	amount = math.floor(math.min(amount, room))
	if amount <= 0 then return 0 end
	local multiplier = Economy.CoinMultiplier(player)
	local given = math.floor(amount * multiplier + 0.5)
	if not playerData.AddCoins(player, given) then return 0 end
	table.insert(list, { now, amount })
	local tag = multiplier >= 2 and " · x2" or multiplier > 1 and " · +10 % grupo" or ""
	CoinsEvent:FireClient(player, given, tag ~= "" and ((reason or "") .. tag) or reason)
	return given
end

-- Pelea terminada (la llama FightService). stats = { seconds, won, hits, dodges, abandoned }.
function Economy.FightEnded(player, stats)
	local coins = Cosmetics.Coins
	if stats.abandoned or (stats.seconds or 0) < coins.MinFightSeconds then return 0 end
	local amount = coins.FightFinished + (stats.won and coins.FightWon or 0)
		+ math.min(stats.hits or 0, coins.HitsCap) * coins.PerHit
		+ math.min(stats.dodges or 0, coins.DodgesCap) * coins.PerDodge
	return Economy.Award(player, amount, stats.won and "¡Victoria!" or "Pelea terminada")
end

---------------------------------------------------------------- cajas
local function rollRarity(crate)
	local roll = rng:NextNumber() * 100
	local acc = 0
	for _, rarity in ipairs(Cosmetics.RarityOrder) do
		acc += crate.Odds[rarity] or 0
		if roll < acc and (crate.Odds[rarity] or 0) > 0 then return rarity end
	end
	for i = #Cosmetics.RarityOrder, 1, -1 do
		local rarity = Cosmetics.RarityOrder[i]
		if (crate.Odds[rarity] or 0) > 0 then return rarity end
	end
end

local function rollItem(crate)
	local rarity = rollRarity(crate)
	local pool = Cosmetics.Pool(crate, rarity)
	local pick = pool[rng:NextInteger(1, #pool)]
	return { Kind = pick.Kind, Id = pick.Id, Rarity = rarity }
end

-- Abre una caja ya pagada: decide el premio, lo entrega y arma la tira de la ruleta.
-- Las casillas de relleno se sortean con las mismas probabilidades reales de la caja.
local function open(player, crate)
	local prize = rollItem(crate)
	local isNew = playerData.GrantItem(player, prize.Kind, prize.Id)
	if isNew == nil then return nil end
	local refund = 0
	if isNew == false then
		refund = Cosmetics.DuplicateRefund[prize.Rarity] or 0
		playerData.AddCoins(player, refund)
	end
	local strip = {}
	for i = 1, Cosmetics.Roulette.Cells do
		strip[i] = i == Cosmetics.Roulette.WinnerIndex and prize or rollItem(crate)
	end
	return { Crate = crate.Id, Prize = prize, Strip = strip, Duplicate = not isNew, Refund = refund }
end

local function allowedPaid(player)
	return player:GetAttribute("CajasPagadasPermitidas") == true
end
-- La caja básica se oculta donde las cajas pagadas están prohibidas si las monedas se pueden comprar con Robux.
function Economy.BasicAllowed(player)
	return not Economy.CoinsBuyable() or allowedPaid(player)
end

local lastOpen = {}
local function onCrateRequest(player, action, crateId)
	local crate = Cosmetics.CrateById[crateId]
	if action == "Comprar" then
		-- Caja con Robux: solo si PolicyService lo permite y el producto ya existe (ID en Config).
		if not crate or not crate.Premium then return { Error = "Caja no válida" } end
		if not allowedPaid(player) then return { Error = "Esta caja no está disponible en tu región" } end
		if not crate.ProductId or crate.ProductId == 0 then return { Error = "Próximamente" } end
		MarketplaceService:PromptProductPurchase(player, crate.ProductId)
		return { Prompted = true }
	end
	if action ~= "Abrir" then return nil end
	if lastOpen[player] and os.clock() - lastOpen[player] < 1 then return { Error = "Espera un momento" } end
	lastOpen[player] = os.clock()
	if not crate or crate.Currency ~= "Monedas" then return { Error = "Esa caja no se compra con monedas" } end
	if not Economy.BasicAllowed(player) then return { Error = "Esta caja no está disponible en tu región" } end
	if not playerData.SpendCoins(player, crate.Price) then return { Error = "No te alcanzan las monedas" } end
	local result = open(player, crate)
	if not result then
		playerData.AddCoins(player, crate.Price) -- algo falló: se devuelve el precio
		return { Error = "No se pudo abrir la caja, intenta otra vez" }
	end
	return result
end

-- Solo pruebas en Studio (StudioDebug): abre una caja como si la comprara y gira la ruleta en su pantalla.
function Economy.DebugOpen(player, crateId)
	local crate = Cosmetics.CrateById[crateId]
	local result = crate and open(player, crate)
	if result then CrateShown:FireClient(player, result) end
	return result and (result.Prize.Kind .. ":" .. result.Prize.Id .. ":" .. result.Prize.Rarity) or "error"
end

-- Abre una caja sin cobrarla (recompensa del pase de temporada) y gira la ruleta en la pantalla del jugador.
function Economy.OpenFree(player, crateId)
	local crate = Cosmetics.CrateById[crateId]
	local result = crate and open(player, crate)
	if result then CrateShown:FireClient(player, result) end
	return result ~= nil
end

-- ¿Este Developer Product es una caja? (MonetizationService reparte los recibos de todos los productos).
function Economy.CrateOfProduct(productId)
	for _, c in ipairs(Cosmetics.Crates) do
		if c.ProductId and c.ProductId ~= 0 and c.ProductId == productId then return c end
	end
end

-- Recibo de una caja: se entrega solo una vez por recibo y solo cuando quedó guardado.
-- (El chequeo de recibo repetido lo hace MonetizationService antes de llamar aquí.)
function Economy.GrantCrateReceipt(player, crate, receipt)
	if not allowedPaid(player) then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local result = open(player, crate)
	if not result then return Enum.ProductPurchaseDecision.NotProcessedYet end
	playerData.AddReceipt(player, receipt)
	if not playerData.SaveNow(player) then return Enum.ProductPurchaseDecision.NotProcessedYet end
	CrateShown:FireClient(player, result)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

---------------------------------------------------------------- equipar y aspecto
-- Prueba del espejo VIP (2026-12-21): { Guante = id, Aura = id } solo en el personaje; lo guardado no cambia.
local preview = {}
-- Lo exclusivo del VIP solo se ve con el pase (si se pierde el pase, vuelve el de siempre).
local function allowed(player, kind, id)
	local item = id and Cosmetics.Item(kind, id)
	if item and item.VIP and player:GetAttribute("PaseVIP") ~= true then return nil end
	return id
end
local function applyGloves(player)
	local character = player.Character
	if not character then return end
	local p = preview[player] or {}
	character:SetAttribute("GuanteEstilo", p.Guante or allowed(player, "Guante", player:GetAttribute("GuanteEquipado")))
	character:SetAttribute("RemateEstilo", player:GetAttribute("RemateEquipado"))
	character:SetAttribute("AuraEstilo", p.Aura or allowed(player, "Aura", player:GetAttribute("AuraEquipada")))
	character:SetAttribute("EntradaEstilo", player:GetAttribute("EntradaEquipada"))
	Rig.StyleGloves(character)
end

-- Espejo VIP: kind = "Guante" o "Aura" con un id para probarlo; kind = nil quita todas las pruebas.
function Economy.Preview(player, kind, id)
	if kind == nil then
		preview[player] = nil
	elseif kind == "Guante" or kind == "Aura" then
		if id ~= nil and not Cosmetics.Item(kind, id) then return end
		preview[player] = preview[player] or {}
		preview[player][kind] = id
	end
	applyGloves(player)
end
function Economy.Previewing(player) return preview[player] ~= nil and next(preview[player]) ~= nil end

local function onEquip(player, kind, id)
	local info = Cosmetics.KindInfo[kind]
	if not info or type(id) ~= "string" then return end
	local default = info.Default
	if not Cosmetics.Item(kind, id) then return end
	if playerData.Equip(player, kind, id, default) then applyGloves(player) end
end

---------------------------------------------------------------- festejos (emotes)
-- Marca el festejo en el personaje; los clientes lo animan (Boxer.client) y, si es de victoria, enfocan la cámara
-- (Festejo.client). Lo usa FightService al terminar una pelea y la tecla del lobby.
function Economy.PlayEmote(character, emoteId, victory)
	local emote = Cosmetics.EmoteOf(emoteId)
	local now = workspace:GetServerTimeNow()
	character:SetAttribute("Festejo", emote.Id)
	character:SetAttribute("FestejoInicio", now)
	character:SetAttribute("FestejoHasta", now + emote.Seconds)
	character:SetAttribute("FestejoVictoria", victory or nil)
	return emote
end

local lastEmote = {}
local function onEmote(player, action)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	if action == "Parar" then
		-- Te moviste: el festejo del lobby se corta (el de victoria no).
		if not character:GetAttribute("FestejoVictoria") and not character:GetAttribute("PoseEntrada") then character:SetAttribute("FestejoHasta", nil) end
		return
	end
	-- Solo en el lobby/gym: fuera de la zona de box, sin pelea, sin aparato y no cansado.
	if player:GetAttribute("Zona") == "Box" or player:GetAttribute("EnPelea") or character:GetAttribute("EnPelea")
		or player:GetAttribute("TrainingStation") or character:GetAttribute("Agotado") then return end
	local now = os.clock()
	if now - (lastEmote[player] or -math.huge) < Cosmetics.EmoteCooldownSeconds then return end
	if (character:GetAttribute("FestejoHasta") or 0) > workspace:GetServerTimeNow() then return end
	lastEmote[player] = now
	Economy.PlayEmote(character, player:GetAttribute("FestejoEquipado"), false)
end

local function track(player)
	-- Cajas con Robux solo si las reglas de su país lo permiten (si no se puede saber, se ocultan).
	task.spawn(function()
		local ok, info = pcall(function() return PolicyService:GetPolicyInfoForPlayerAsync(player) end)
		player:SetAttribute("CajasPagadasPermitidas", ok and info and info.ArePaidRandomItemsRestricted == false or false)
		player:SetAttribute("CajaBasicaPermitida", Economy.BasicAllowed(player))
	end)
	player.CharacterAdded:Connect(function() task.defer(applyGloves, player) end)
	player:GetAttributeChangedSignal("GuanteEquipado"):Connect(function() applyGloves(player) end)
	player:GetAttributeChangedSignal("RemateEquipado"):Connect(function() applyGloves(player) end)
	player:GetAttributeChangedSignal("AuraEquipada"):Connect(function() applyGloves(player) end)
	player:GetAttributeChangedSignal("EntradaEquipada"):Connect(function() applyGloves(player) end)
	player:GetAttributeChangedSignal("PaseVIP"):Connect(function() applyGloves(player) end)
	-- (2026-12-21, «solo pelea»: ya no hay monedas por entrenar; los stats no cambian.)
end

function Economy.Start(dataService)
	playerData = dataService
	CoinsEvent = remote("Monedas", "RemoteEvent")
	CrateFunction = remote("Cajas", "RemoteFunction")
	EquipEvent = remote("Equipar", "RemoteEvent")
	CrateShown = remote("CajaAbierta", "RemoteEvent")
	remote("Festejo", "RemoteEvent").OnServerEvent:Connect(onEmote)
	CrateFunction.OnServerInvoke = onCrateRequest
	EquipEvent.OnServerEvent:Connect(onEquip)
	-- MarketplaceService.ProcessReceipt lo pone MonetizationService (un solo receptor para todos los productos).
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(track, player) end
	Players.PlayerRemoving:Connect(function(player) earned[player], lastOpen[player], lastEmote[player], preview[player] = nil, nil, nil, nil end)
end

return Economy
