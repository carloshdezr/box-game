-- Premios de comunidad (2027-01-02). Config/Comunidad.lua y Config/Codigos.lua. El servidor valida todo.
--   · Grupo: «YA ME UNÍ» revisa con IsInGroup. La Caja Campeón se entrega UNA sola vez (Comunidad.Grupo en sus datos);
--     donde las cajas pagadas están prohibidas (PolicyService) se dan 600 monedas, igual que en el pase. El título
--     «Miembro del Club» y el +10 % de monedas (EconomyService.CoinMultiplier) valen mientras siga en el grupo:
--     atributo MiembroGrupo, revisado al entrar al juego y al tocar el botón.
--   · Códigos: cada jugador canjea cada código una vez (Comunidad.Codigos), con tope de intentos por minuto y por sesión.
-- No hay premios por dar like ni favorito (reglas de Roblox): el recordatorio de like es solo del cliente y sin premio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Config.Comunidad)
local Codes = require(ReplicatedStorage.Config.Codigos)
local Cosmetics = require(ReplicatedStorage.Config.Cosmetics)

local Service = {}
local playerData, monetization
local lastCheck, tries, fails = {}, {}, {}

local function ready(player)
	return player.Parent == Players and player:GetAttribute("EstadoDatos") == "Listo"
end
local function groupId() return tonumber(Config.GroupId) or 0 end
local function inGroup(player)
	local id = groupId()
	if id <= 0 then return nil end
	local ok, result = pcall(function() return player:IsInGroup(id) end)
	if not ok then return nil end
	return result == true
end
local function data(player)
	local value = playerData.GetField(player, "Comunidad")
	return type(value) == "table" and value or {}
end

-- Entrega el premio de un código o del grupo (el mismo reparto del pase: monedas, caja con su regla de país u objeto).
local function give(player, reward, reason)
	if reward.Caja then
		local crate = Cosmetics.CrateById[reward.Caja]
		monetization.GiveReward(player, { Caja = reward.Caja }, reason, crate and crate.Premium)
	elseif reward.Monedas then
		monetization.GiveReward(player, { Monedas = math.floor(reward.Monedas) }, reason)
	elseif reward.Item then
		monetization.GiveReward(player, { Item = reward.Item }, reason)
	end
end

-- Revisa el grupo: pone MiembroGrupo y, la primera vez, entrega la caja y activa el título.
local function checkGroup(player, fromButton)
	local member = inGroup(player)
	if member == nil then return fromButton and { Error = Config.Group.Texts.Fail } or nil end
	player:SetAttribute("MiembroGrupo", member or nil)
	if not member then
		monetization.Publish(player)
		return { Ok = false, Text = Config.Group.Texts.NotYet }
	end
	if not ready(player) then return { Error = "Cargando tus datos…" } end
	local d = data(player)
	local first = d.Grupo ~= true
	if first then
		d.Grupo = true
		if not playerData.SetField(player, "Comunidad", d) then return { Error = Config.Group.Texts.Fail } end
		-- Se guarda antes de entregar: así la caja nunca sale dos veces.
		playerData.SaveNow(player)
		give(player, { Caja = Config.Group.Crate }, "Premio del grupo")
	end
	-- Título: al unirse (o al volver a tocar el botón) queda puesto «Miembro del Club».
	if first or fromButton then
		local perfil = playerData.GetField(player, "Perfil") or {}
		if perfil.Titulo ~= Config.Group.Title then
			perfil.Titulo = Config.Group.Title
			playerData.SetField(player, "Perfil", perfil)
		end
	end
	monetization.Publish(player)
	return { Ok = true, Text = first and Config.Group.Texts.Done or Config.Group.Texts.Already }
end

-- "2027-01-16" → fin de ese día (UTC) en os.time.
local function expiry(text)
	if type(text) ~= "string" then return nil end
	local y, m, d = text:match("^(%d%d%d%d)-(%d%d)-(%d%d)$")
	if not y then return nil end
	return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 23, min = 59, sec = 59, isdst = false })
end
local function normalize(text)
	return string.upper((text:gsub("%s", "")))
end

local function redeem(player, raw)
	local T = Config.Codes.Texts
	if type(raw) ~= "string" or #raw == 0 or #raw > 60 then return { Error = T.Bad } end
	if (fails[player] or 0) >= Config.Codes.FailsPerSession then return { Error = T.Blocked } end
	-- Tope de intentos por minuto (buenos o malos).
	local now, list = os.clock(), tries[player] or {}
	tries[player] = list
	for i = #list, 1, -1 do if now - list[i] > 60 then table.remove(list, i) end end
	if #list >= Config.Codes.TriesPerMinute then return { Error = T.Wait } end
	table.insert(list, now)
	if not ready(player) then return { Error = "Cargando tus datos…" } end
	local code = normalize(raw)
	if #code > Config.Codes.MaxLength then fails[player] = (fails[player] or 0) + 1 return { Error = T.Bad } end
	local entry
	for _, c in ipairs(Codes) do if normalize(c.Codigo) == code then entry = c break end end
	if not entry then fails[player] = (fails[player] or 0) + 1 return { Error = T.Bad } end
	local ends = entry.Vence and expiry(entry.Vence)
	if ends and os.time() > ends then return { Error = T.Expired } end
	local d = data(player)
	d.Codigos = d.Codigos or {}
	if table.find(d.Codigos, code) then return { Error = T.Used } end
	table.insert(d.Codigos, code)
	if not playerData.SetField(player, "Comunidad", d) then return { Error = "No se pudo, intenta otra vez" } end
	playerData.SaveNow(player)
	give(player, entry.Premio or {}, "Código " .. code)
	return { Ok = true, Text = T.Ok }
end

function Service.Start(dataService, monetizationService)
	playerData, monetization = dataService, monetizationService
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	local remote = folder:FindFirstChild("Comunidad") or Instance.new("RemoteFunction")
	remote.Name, remote.Parent = "Comunidad", folder
	-- El cliente sabe si hay grupo configurado (si no, el botón GRUPO no aparece).
	ReplicatedStorage:SetAttribute("GrupoActivo", groupId() > 0)
	remote.OnServerInvoke = function(player, action, value)
		if action == "Grupo" then
			if groupId() <= 0 then return { Error = "No disponible" } end
			if os.clock() - (lastCheck[player] or -math.huge) < Config.Group.CheckCooldownSeconds then
				return { Error = "Espera un momento" }
			end
			lastCheck[player] = os.clock()
			return checkGroup(player, true)
		elseif action == "Codigo" then
			return redeem(player, value)
		end
		return { Error = "No válido" }
	end
	-- Al entrar al juego (cuando cargan sus datos) se revisa si sigue en el grupo.
	local function track(player)
		local function loaded()
			if ready(player) and groupId() > 0 then task.spawn(checkGroup, player, false) end
		end
		player:GetAttributeChangedSignal("EstadoDatos"):Connect(loaded)
		loaded()
	end
	Players.PlayerAdded:Connect(track)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(track, player) end
	Players.PlayerRemoving:Connect(function(player) lastCheck[player], tries[player], fails[player] = nil, nil, nil end)
end

-- Solo pruebas en Studio (StudioDebug): canjear un código o revisar el grupo sin el tope de espera.
function Service.Debug(player, action, value)
	if action == "Codigo" then return redeem(player, value) end
	if action == "Grupo" then return checkGroup(player, true) end
	if action == "Olvidar" then -- borra lo canjeado de este jugador (solo modo copia o nuevo)
		return playerData.SetField(player, "Comunidad", nil)
	end
end

return Service
