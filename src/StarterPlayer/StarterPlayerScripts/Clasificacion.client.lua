-- Clasificación y Torneos (2026-12-17). Solo muestra datos; el servidor (LeaderboardService) los decide.
--  · CLASIFICACIÓN: pestañas Victorias / Rango / Racha de victorias con el top 50 global y tu posición.
--  · TORNEOS: «PRÓXIMAMENTE» con una breve descripción; todavía sin funcionalidad.
-- Los botones viven en CajasHUD.Botones (Crates.client.lua los acomoda junto a EQUIPO y CAJAS).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Stats = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Stats"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Clasificacion")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Tone, UI = Kit.Tone, Kit.Colors
local White = Color3.new(1, 1, 1)
local Center = Vector2.new(0.5, 0.5)

local function screen(name, order)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset, gui.Parent = name, false, order, true, playerGui
	return gui
end
local function box(parent, x, y, w, h, skin, cut)
	local f = Instance.new("Frame")
	f.BackgroundTransparency, f.BorderSizePixel = 1, 0
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.Parent = parent
	if skin then Kit.Skin(f, skin, { Cut = cut }) end
	return f
end
local function text(parent, value, size, color, x, y, w, h, align)
	local l = Kit.Text(parent, value, size, color, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), TextScaled = true, ZIndex = 5,
		TextXAlignment = align or Enum.TextXAlignment.Center })
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize, limit.Parent = math.max(1, math.floor(size)), l
	return l
end

---------------------------------------------------------------- clasificación
local TABS = {
	{ Id = "Victorias", Label = "VICTORIAS", Icon = "Trofeo" },
	{ Id = "Rango", Label = "RANGO", Icon = "Estrella" },
	{ Id = "Racha", Label = "RACHA DE VICTORIAS", Icon = "Doble" },
}
-- Valor propio en vivo (igual que el del servidor) y su texto.
local function myValue(id)
	if id == "Victorias" then return player:GetAttribute("Victorias") end
	if id == "Racha" then return player:GetAttribute("MejorRacha") end
	-- «Solo pelea» (2026-12-21): rango y, para desempatar, los puntos de rango (ya no la suma de stats).
	local rank = table.find(Stats.RankOrder, player:GetAttribute("Rango"))
	if not rank then return nil end
	return rank * 100000 + math.floor(player:GetAttribute("PuntosRango") or 0)
end
local function show(id, value, best)
	if value == nil then return "—" end
	if id == "Rango" then
		return Kit.Upper(Stats.RankOrder[math.floor(value / 100000)] or "—") .. " · " .. (value % 100000) .. " pts"
	elseif id == "Racha" then
		return value .. (value == 1 and " seguida" or " seguidas")
	end
	-- Victorias con su mejor racha al lado (si está en la tabla de rachas).
	return Kit.Number(value) .. (value == 1 and " victoria" or " victorias") .. (best and best > 0 and (" · racha " .. best) or "")
end

local data, asked = nil, 0
local function fetch()
	if os.clock() - asked < 20 and data then return data end
	local ok, result = pcall(function() return Remote:InvokeServer() end)
	if ok and result then data, asked = result, os.clock() end
	return data
end

local current = "Victorias"
local fill
local board = Kit.Window(screen("Clasificacion", 36), "Clasificacion", "CLASIFICACIÓN", function(canvas, phone, window)
	local tabW, tabH, tabY = phone and 184 or 300, phone and 34 or 56, phone and 56 or 122
	local gap = phone and 10 or 18
	local left = (phone and 874 or 1600) / 2 - (tabW * 3 + gap * 2) / 2
	local tabs = {}
	for i, info in ipairs(TABS) do
		local b = Instance.new("TextButton")
		b.Name, b.Text, b.TextSize = info.Id, "", phone and 13 or 21
		b.Position, b.Size = UDim2.fromOffset(left + (i - 1) * (tabW + gap), tabY), UDim2.fromOffset(tabW, tabH)
		b.Parent = canvas
		Kit.Button(b, "Naranja", { Cut = phone and 8 or 12, Glow = 0.5, NoHover = true })
		Kit.Medal(b, info.Icon, tabH * 0.78, { Position = UDim2.fromOffset(tabH * 0.18, tabH * 0.11), ZIndex = 4 })
		tabs[info.Id] = { Button = b, Label = text(b, info.Label, tabH * 0.38, White, tabH, tabH * 0.2, tabW - tabH * 1.15, tabH * 0.6) }
		b.Activated:Connect(function() current = info.Id fill() end)
	end
	local lx, ly, lw, lh = phone and 70 or 230, phone and 100 or 200, phone and 734 or 1140, phone and 222 or 540
	local frame = box(canvas, lx, ly, lw, lh, "MarcoAcero", phone and 12 or 22)
	local list = Instance.new("ScrollingFrame")
	list.Name, list.BackgroundTransparency, list.BorderSizePixel = "Lista", 1, 0
	list.Position, list.Size = UDim2.fromOffset(phone and 8 or 14, phone and 8 or 14), UDim2.new(1, phone and -16 or -28, 1, phone and -16 or -28)
	list.ScrollBarThickness, list.ScrollBarImageColor3 = phone and 4 or 8, Tone.Oro
	list.CanvasSize, list.AutomaticCanvasSize, list.ScrollingDirection = UDim2.new(), Enum.AutomaticSize.Y, Enum.ScrollingDirection.Y
	list.ZIndex, list.Parent = 3, frame
	local layout = Instance.new("UIListLayout")
	layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, phone and 4 or 6), Enum.SortOrder.LayoutOrder, list
	local rowH = phone and 32 or 56
	local rowW = lw - (phone and 30 or 50)
	local mine = box(canvas, lx, ly + lh + (phone and 8 or 18), lw, phone and 44 or 76, "VidrioAzul", phone and 10 or 16)
	local foot = text(canvas, "", phone and 11 or 17, UI.Muted, 0, phone and 386 or 866, phone and 874 or 1600, phone and 14 or 24)

	local medals = { "Medalla1", "Medalla2", "Medalla3" }
	local function row(parent, place, name, value, highlight, w, h)
		local r = box(parent, 0, 0, w, h, highlight and "BotonAzul" or place and place <= 3 and "VidrioOro" or "VidrioAcero", phone and 7 or 11)
		local m = h * 0.85
		if place and medals[place] then Kit.Sprite(r, medals[place], m, { Position = UDim2.fromOffset(h * 0.1, (h - m) / 2), ZIndex = 4 }) end
		if not (place and medals[place] and Kit.HasBadges) then
			text(r, place and tostring(place) or "—", h * 0.45, White, place and medals[place] and h*.86 or h*.1, h*.18, h*.46, h*.64)
		end
		text(r, name, h * 0.46, White, h * 1.35, h * 0.2, w * 0.5, h * 0.6, Enum.TextXAlignment.Left)
		text(r, value, h * 0.42, Tone.Oro, w * 0.52, h * 0.2, w * 0.46, h * 0.6, Enum.TextXAlignment.Right)
		return r
	end
	fill = function()
		if not window.Back.Visible then return end
		for id, tab in pairs(tabs) do
			Kit.SetSkin(tab.Button, id == current and "BotonNaranja" or "VidrioAcero", id == current and 0.5 or 0)
			tab.Label.TextColor3 = id == current and White or UI.Muted
		end
		for _, child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
		for _, child in ipairs(mine:GetChildren()) do if child.Name ~= "Piel" then child:Destroy() end end
		local result = fetch()
		local rows = result and result.Rows and result.Rows[current] or {}
		local bestOf = {}
		for _, entry in ipairs(result and result.Rows and result.Rows.Racha or {}) do bestOf[entry.UserId] = entry.Value end
		bestOf[player.UserId] = player:GetAttribute("MejorRacha")
		local place
		for i, entry in ipairs(rows) do
			local me = entry.UserId == player.UserId
			if me then place = i end
			row(list, i, entry.Name or "—", show(current, entry.Value, bestOf[entry.UserId]), me, rowW, rowH).LayoutOrder = i
		end
		if #rows == 0 then
			text(list, result and "Todavía no hay nadie aquí. ¡Gana peleas para ser el primero!" or "Sin conexión a la clasificación",
				phone and 14 or 22, UI.Muted, 0, 0, rowW, rowH * 2).Name = "Vacio"
		end
		-- Tu posición: la del top si estás; si no, tu valor y cuánto falta para entrar.
		local value = myValue(current)
		local h = phone and 44 or 76
		text(mine, "TU POSICIÓN", h * 0.3, Tone.Oro, h * 0.3, h * 0.08, h * 3.6, h * 0.36, Enum.TextXAlignment.Left)
		local last = rows[result and result.Size or 50]
		local where = place and ("#" .. place) or (last and value and value <= last.Value and "Fuera del top " .. (result.Size or 50)) or (value and value > 0 and "Entrando al top…" or "Sin puesto todavía")
		text(mine, where, h * 0.42, White, h * 0.3, h * 0.44, h * 4.6, h * 0.46, Enum.TextXAlignment.Left)
		text(mine, player.DisplayName, h * 0.42, White, lw * 0.32, h * 0.27, lw * 0.3, h * 0.46)
		text(mine, show(current, value, bestOf[player.UserId]), h * 0.4, Tone.Oro, lw * 0.6, h * 0.27, lw * 0.37, h * 0.46, Enum.TextXAlignment.Right)
		local minutes = result and math.floor((result.Refresh or 180) / 60) or 3
		foot.Text = "Top " .. (result and result.Size or 50) .. " global · se actualiza cada " .. minutes .. " min"
	end
	fill()
end)

---------------------------------------------------------------- torneos (próximamente)
local cup = Kit.Window(screen("Torneos", 36), "Torneos", "TORNEOS", function(canvas, phone)
	local W = phone and 874 or 1600
	local cw, ch = phone and 640 or 1060, phone and 300 or 660
	local card = box(canvas, (W - cw) / 2, phone and 62 or 150, cw, ch, "MarcoOro", phone and 14 or 24)
	local k = phone and 0.45 or 1
	Kit.Sprite(card, "CinturonClub", UDim2.fromOffset(580*k, 240*k), {
		AnchorPoint = Center, Position = UDim2.fromOffset(cw/2, 139*k), ZIndex = 4 })
	text(card, "PRÓXIMAMENTE", 84 * k + 4, Tone.Oro, 0, 262 * k, cw, 92 * k + 8)
	local about = text(card, "Torneos de eliminación directa: gana cada pelea para pasar de ronda. Los mejores se llevan premios y el campeón, el cinturón.",
		27 * k + 4, White, cw * 0.08, 364 * k + 6, cw * 0.84, 86 * k + 12)
	about.TextWrapped = true
	local pills = { { "RingTorneo", "ELIMINACIÓN DIRECTA" }, { "Moneda", "PREMIOS" }, { "Cinturon", "CINTURÓN DE CAMPEÓN" } }
	local pw, ph = cw * 0.29, 64 * k + 8
	for i, info in ipairs(pills) do
		local p = box(card, cw * 0.045 + (i - 1) * (pw + cw * 0.03), ch - ph - 34 * k - 6, pw, ph, "VidrioAcero", 12 * k + 4)
		Kit.Medal(p, info[1], ph * 0.8, { Position = UDim2.fromOffset(ph * 0.14, ph * 0.1), ZIndex = 4 })
		text(p, info[2], ph * 0.34, White, ph, ph * 0.22, pw - ph * 1.1, ph * 0.56)
	end
end)

---------------------------------------------------------------- botones del HUD
local buttons = playerGui:WaitForChild("CajasHUD"):WaitForChild("Botones")
buttons:WaitForChild("Clasificacion").Activated:Connect(function() board.Open() end)
-- Se llena cada vez que se muestra (desde el botón o desde otra ventana).
board.Back:GetPropertyChangedSignal("Visible"):Connect(function()
	if board.Back.Visible and fill then task.spawn(fill) end
end)
-- 2026-12-21: TORNEOS da el mismo aviso que el portal del torneo (al fondo de la zona de box). La ventana «PRÓXIMAMENTE»
-- se queda lista para cuando Config/Torneo.Activo sea true.
local Torneo = require(game:GetService("ReplicatedStorage").Config:WaitForChild("Torneo"))
local function torneoNotice()
	local hud = playerGui:FindFirstChild("OfertasHUD")
	local event = hud and hud:FindFirstChild("AvisoLocal")
	if event then event:Fire(Torneo.Aviso) end
end
buttons:WaitForChild("Torneos").Activated:Connect(function()
	if Torneo.Activo then cup.Open() else torneoNotice() end
end)
-- Al acercarse al portal (su ProximityPrompt aparece) sale el aviso, una vez cada 10 s.
local lastPortalNotice = 0
local prompts = game:GetService("ProximityPromptService")
prompts.PromptShown:Connect(function(prompt)
	if prompt.Name ~= "PortalTorneo" or Torneo.Activo or os.clock() - lastPortalNotice < 10 then return end
	lastPortalNotice = os.clock()
	torneoNotice()
end)
prompts.PromptTriggered:Connect(function(prompt)
	if prompt.Name ~= "PortalTorneo" or Torneo.Activo or os.clock() - lastPortalNotice < 3 then return end
	lastPortalNotice = os.clock()
	torneoNotice()
end)
