-- Solo en Studio: deja que las pruebas (MCP o barra de comandos) usen los servicios
-- que ya arrancó Main. Un require desde la barra de comandos o el MCP carga una copia
-- nueva del módulo, sin las sesiones de los jugadores, y por eso SetStat devolvía false.
-- Fuera de Studio no se crea nada.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local StudioDebug = {}
-- Cuenta del dueño y universo de pruebas (placeId 111090309292395): únicos donde vale «DesbloquearTodo».
local OWNER_TEST = { UserId = 5033842342, UniverseId = 10779249165 }

-- Vista previa de candidatos de personaje (2026-12-10): lee un avatar generado que esté en Workspace
-- (por nombre) y arma una especificación como Config/Character para vestir con ella a tu personaje.
-- No cambia el personaje del juego ni los datos guardados.
local function round(n) return math.floor(n * 10000 + 0.5) / 10000 end
local function attachmentSpec(a)
	local c = a.CFrame
	if c.Rotation:FuzzyEq(CFrame.identity, 1e-4) then return { round(c.X), round(c.Y), round(c.Z) } end
	local t = { c:GetComponents() }
	for i, v in ipairs(t) do t[i] = round(v) end
	return t
end
local function height(parts, positionOf)
	local top, bottom = -math.huge, math.huge
	for _, info in pairs(parts) do
		local y, h = positionOf(info)
		top, bottom = math.max(top, y + h / 2), math.min(bottom, y - h / 2)
	end
	return top - bottom
end
function StudioDebug.CandidateSpec(source)
	local Character = require(game.ReplicatedStorage.Config.Character)
	local root = source:FindFirstChild("HumanoidRootPart", true)
	local humanoid = source:FindFirstChildOfClass("Humanoid") or source:FindFirstChildWhichIsA("Humanoid", true)
	if not root or not humanoid then return nil, "SinRaizOHumanoid" end
	local spec = { Name = source.Name, Parts = {}, Joints = Character.Joints, FixedScale = Character.FixedScale,
		HeadScale = 1, GloveScale = Character.GloveScale, Belt = Character.Belt }
	local rootAttachment = root:FindFirstChild("RootRigAttachment")
	spec.RootSize = { root.Size.X, root.Size.Y, root.Size.Z }
	spec.RootAttachment = rootAttachment and { rootAttachment.Position.X, rootAttachment.Position.Y, rootAttachment.Position.Z } or Character.RootAttachment
	spec.HipHeight = humanoid.HipHeight
	local looks = Instance.new("Folder")
	looks.Name = "Apariencia" .. source.Name
	for name in pairs(Character.Parts) do
		local part = source:FindFirstChild(name, true)
		if not part or not part:IsA("MeshPart") then return nil, "FaltaPieza " .. name end
		local relative = root.CFrame:ToObjectSpace(part.CFrame)
		local attachments = {}
		for _, a in ipairs(part:GetChildren()) do
			if a:IsA("Attachment") then attachments[a.Name] = attachmentSpec(a) end
		end
		spec.Parts[name] = { Mesh = tonumber(tostring(part.MeshId):match("%d+")), Size = { part.Size.X, part.Size.Y, part.Size.Z },
			Position = { relative.X, relative.Y, relative.Z }, Attachments = attachments }
		local surface = part:FindFirstChildOfClass("SurfaceAppearance")
		if surface then
			local copy = surface:Clone()
			copy.Name = name
			copy.Parent = looks
		end
	end
	-- Mismo alto en pantalla que el personaje B (incluida su cabeza al 85 %).
	local function partHeight(info) return info.Position[2], info.Size[2] end
	local heightB = height(Character.Parts, partHeight)
	local heightC = height(spec.Parts, partHeight)
	spec.BaseScale = Character.BaseScale * heightB / heightC
	return spec, looks
end

function StudioDebug.Start(playerData, combat, apparatus, fight)
	if not RunService:IsStudio() then
		return
	end
	local bridge = Instance.new("BindableFunction")
	bridge.Name = "StudioDebug"
	bridge.OnInvoke = function(action, userId, name, value)
		local player = Players:GetPlayerByUserId(userId or 0) or Players:GetPlayers()[1]
		if not player then
			return false, "SinJugador"
		end
		if action == "SetStat" then
			return playerData.SetStat(player, name, value)
		elseif action == "SetWins" then
			local ok = playerData.SetWins(player, name)
			-- También corrige el Top 10 global (si no, seguiría mostrando las victorias de prueba).
			if ok then require(script.Parent.LeaderboardService).WriteScore(player) end
			return ok
		elseif action == "Economy" then
			-- Llama una función de EconomyService (la misma copia que arrancó Main).
			local economy = require(script.Parent.EconomyService)
			return economy[name](player, table.unpack(value or {}))
		elseif action == "Monetizacion" then
			-- Llama una función de MonetizationService (DebugGrant, DebugReceipt, DebugXP, DebugPass). Sin cobrar nada.
			local service = require(script.Parent.MonetizationService)
			return service[name](player, table.unpack(value or {}))
		elseif action == "Comunidad" then
			-- Premios de comunidad (2027-01-02): name = "Codigo" | "Grupo" | "Olvidar".
			return require(script.Parent.ComunidadService).Debug(player, name, value)
		elseif action == "SetCoins" and type(value) == "number" then
			-- Deja las monedas en un valor exacto (para deshacer lo que sumaron las pruebas).
			local current = playerData.GetCoins(player) or 0
			if value > current then return playerData.AddCoins(player, value - current) end
			if value < current then return playerData.SpendCoins(player, current - value) end
			return true
		elseif action == "DesbloquearTodo" then
			-- 2026-12-13: todos los cosméticos SOLO para la cuenta del dueño (zToT1x) y SOLO en el universo de pruebas
			-- (su DataStore de pruebas). Este módulo no existe fuera de Studio, así que en el juego publicado no hay forma.
			if game.GameId ~= OWNER_TEST.UniverseId or player.UserId ~= OWNER_TEST.UserId then
				return false, "SoloDuenoEnPruebas"
			end
			local Cosmetics = require(game.ReplicatedStorage.Config.Cosmetics)
			local added = 0
			for _, info in ipairs(Cosmetics.Kinds) do
				for _, item in ipairs(Cosmetics[info.Items]) do
					if not item.Default and playerData.GrantItem(player, info.Kind, item.Id) then added += 1 end
				end
			end
			return playerData.SaveNow(player), added
		elseif action == "ResetEconomy" then
			-- Quita monedas, cosméticos y recibos de prueba (deja el registro como antes de la economía).
			return playerData.ResetEconomy(player)
		elseif action == "FightStart" and fight then
			-- Empieza la pelea contra el NPC (como pulsar «Pelear contra NPC» en el ring).
			return fight.Begin(player)
		elseif action == "FightStop" and fight then
			fight.Stop()
			return true
		elseif action == "Fight" and fight then
			-- name: "Estado", "VidaRival", "VidaJugador", "FinRound", "IA" (value false = NPC quieto), "Rival".
			return fight.Debug(name, value)
		elseif action == "GanarPvP" then
			-- 2026-12-21: simula una victoria PvP (puntos de rango, racha y bono) sin pelear.
			return playerData.AddWin(player)
		elseif action == "PerderPvP" then
			return playerData.EndStreak(player)
		elseif action == "SetRank" then
			-- Cambia tu rango para probar los candados: cualquiera de Config/Stats.lua → RankOrder (se guarda).
			return playerData.SetRank(player, name)
		elseif action == "Snapshot" then
			return playerData.GetSnapshot(player)
		elseif action == "ChooseAppearance" then
			return playerData.SetAppearance(player, value)
		elseif action == "Punch" and combat then
			return combat.Punch(player, name) -- name = "Heavy" para el golpe pesado
		elseif action == "Feint" and combat then
			return combat.Feint(player)
		elseif action == "Dodge" and combat then
			return combat.Dodge(player, name)
		elseif action == "Block" and combat then
			return combat.Block(player, name == true)
		elseif action == "Hit" and combat then
			-- Simula un golpe recibido (jab, gancho o uppercut) para probar guardia y ruptura.
			return combat.ReceiveHit(player, name or "Jab")
		elseif action == "ApparatusStart" and apparatus then
			return apparatus.Begin(player, name)
		elseif action == "ApparatusAction" and apparatus then
			-- value = hora del clic (servidor); name = mano en la pera ("Izq" o "Der").
			return apparatus.Action(player, value, name)
		elseif action == "ApparatusLevel" and apparatus then
			return apparatus.SetLevel(player, value)
		elseif action == "ApparatusLeave" and apparatus then
			apparatus.Leave(player)
			return true
		elseif action == "Heal" and player.Character then
			player.Character.Humanoid.Health = player.Character.Humanoid.MaxHealth
			return true
		elseif action == "Energy" and combat and type(value) == "number" then
			return combat.SetEnergy(player, value)
		elseif action == "Pose" and player.Character then
			if name ~= nil and name ~= "Cansado" and name ~= "Correr" and name ~= "Parado" and name ~= "Guardia" and name ~= "CaminarPelea" and name ~= "Bloqueo" then return false end
			player.Character:SetAttribute("PoseDebug", name)
			return true
		elseif action == "LowPoly" then
			-- Vista previa del personaje low-poly SOLO en Studio: name = true lo activa, false regresa al del juego.
			-- Rehace al jugador (y el NPC de la siguiente pelea sale igual). No guarda nada.
			-- name puede ser el nombre de otro personaje en prueba (p. ej. "Boxeador A").
			workspace:SetAttribute("PersonajePrueba", type(name) == "string" and name or (name and "Boxeador LowPoly" or nil))
			if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
				player.Character:FindFirstChildOfClass("Humanoid").Health = 0
			end
			return true
		elseif action == "LPVariante" and player.Character then
			-- name = tabla de atributos visuales: Cabello, Cara, TonoPiel (índices) y Color_<Rol> (Color3). Solo visual.
			local model = player.Character
			if type(name) == "table" then for k, v in pairs(name) do model:SetAttribute(k, v) end end
			require(game.ReplicatedStorage.BoxerRig).Paint(model)
			return true
		elseif action == "Proporcion" and player.Character then
			-- Prueba de proporciones sin reiniciar: name = tabla con HeadScale, PartScale, PhysiqueWeight, GloveScale
			-- (se mezcla en Config/Character del servidor hasta detener Play); value = físico opcional (solo visual).
			local Rig = require(game.ReplicatedStorage.BoxerRig)
			local Character = require(game.ReplicatedStorage.Config.Character)
			local config = require(game.ReplicatedStorage.Config.Physique)
			if type(name) == "table" then for k, v in pairs(name) do Character[k] = v end end
			local data = table.clone(playerData.GetSnapshot(player) or {})
			if value then
				for _, level in ipairs(config.Levels) do
					if level.Name == value then for _, stat in ipairs(config.Stats) do data[stat] = level.Minimum end end
				end
			end
			Rig.Scale(player.Character, data)
			local _, size = player.Character:GetBoundingBox()
			return true, string.format("alto=%.2f cadera=%.2f", size.Y, player.Character.Humanoid.HipHeight)
		elseif action == "Candidato" and player.Character then
			-- name = nombre del avatar generado en Workspace; nil regresa al personaje del juego.
			-- value = físico opcional («Flaco» … «Bestia»), solo visual como «Physique».
			local Rig = require(game.ReplicatedStorage.BoxerRig)
			local Character = require(game.ReplicatedStorage.Config.Character)
			local config = require(game.ReplicatedStorage.Config.Physique)
			local spec, looks
			if name then
				local source = workspace:FindFirstChild(name, true)
				if not source then return false, "NoEsta" end
				spec, looks = StudioDebug.CandidateSpec(source)
				if not spec then return false, looks end
			else
				spec, looks = Character, game.ReplicatedStorage:FindFirstChild("AparienciaBoxeador")
			end
			Rig.Restyle(player.Character, spec, looks)
			local data = table.clone(playerData.GetSnapshot(player) or {})
			if value then
				for _, level in ipairs(config.Levels) do
					if level.Name == value then for _, stat in ipairs(config.Stats) do data[stat] = level.Minimum end end
				end
			end
			Rig.Scale(player.Character, data)
			return true, string.format("BaseScale=%.3f", spec.BaseScale)
		elseif action == "Physique" and player.Character then
			-- Visual-only override. Never raises the player's rank or saved stats.
			local config = require(game.ReplicatedStorage.Config.Physique)
			local data = playerData.GetSnapshot(player)
			if not data then return false end
			if name ~= nil then
				local chosen
				for _, level in ipairs(config.Levels) do if level.Name == name then chosen = level end end
				if not chosen then return false end
				for _, stat in ipairs(config.Stats) do data[stat] = chosen.Minimum end
			end
			require(game.ReplicatedStorage.BoxerRig).Scale(player.Character, data)
			return true
		elseif action == "Goto" and player.Character then
			-- Lleva al jugador frente a una estación (p. ej. "Saco_2") o al centro de una zona ("Box").
			local gym = workspace:FindFirstChild("GymFromRepo")
			local model = gym and gym:FindFirstChild(name or "")
			local building = require(game.ReplicatedStorage.Config.Gym)
			local zone = building.Zones[name or ""]
			local target
			if model and model:FindFirstChild("Uso") then
				target = model.Uso.Position + Vector3.new(0, 1, 3)
			elseif zone then
				target = building.Origin + Vector3.new((zone.MinX + zone.MaxX) / 2, 4, zone.MaxZ - 8)
			elseif typeof(value) == "Vector3" then
				target = building.Origin + value
			end
			if not target then return false end
			player.Character:PivotTo(CFrame.new(target))
			return true
		end
		return false, "AccionDesconocida"
	end
	bridge.Parent = game:GetService("ServerScriptService")
end

return StudioDebug
