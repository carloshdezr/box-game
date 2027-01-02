-- Premios de comunidad (2027-01-02). Config/Comunidad.lua; el servidor (ComunidadService) valida y entrega todo.
--   · Botón GRUPO (junto al engrane de Ajustes, arriba): ventanita con el premio por unirse al grupo y «YA ME UNÍ».
--     Si no hay grupo configurado (GroupId = 0) el botón no aparece.
--   · CÓDIGOS (en Ajustes): cuadro para escribir un código y canjearlo. Ajustes la abre con AbrirCodigos:Fire().
--   · Recordatorio de like, SIN premio (reglas de Roblox): después de ganar, una vez por sesión y solo desde la 3.ª pelea.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local C = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Comunidad"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer
local Tone = Kit.Tone
local White = Color3.new(1, 1, 1)
local Soft = Color3.fromRGB(214, 220, 234)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "ComunidadHUD", false, 31, true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
local function remote() return Remotes:FindFirstChild("Comunidad") end
local function call(action, value)
	local r = remote()
	if not r then return { Error = "Cargando…" } end
	local ok, result = pcall(function() return r:InvokeServer(action, value) end)
	return ok and type(result) == "table" and result or { Error = "No se pudo, intenta otra vez" }
end
local function text(parent, value, size, color, x, y, w, h, props)
	local l = Kit.Text(parent, value, size, color or White, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 13 })
	l.TextScaled = false
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, name, tone, x, y, w, h, word, size)
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Position, b.Size, b.ZIndex = name, "", UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 13
	b.Parent = parent
	Kit.Button(b, tone, { Cut = math.floor(h * 0.24), Glow = 0.35 })
	if word then text(b, word, size or 18, White, 0, 0, w, h, { Name = "Texto", ZIndex = 15 }) end
	return b
end
local function closeButton(parent, x, y, onClose)
	local b = button(parent, "Cerrar", "Rojo", x, y, 40, 40)
	Kit.Sprite(b, "Equis", UDim2.fromScale(0.58, 0.58), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 15 })
	b.Activated:Connect(onClose)
	return b
end
-- Ventanita centrada con fondo oscuro (cuenta como ventana: suelta el cursor de la cámara de pelea).
local function window(name, w, h)
	local back = Instance.new("Frame")
	back.Name, back.Size, back.Visible, back.Active, back.BorderSizePixel = name, UDim2.fromScale(1, 1), false, true, 0
	back.BackgroundColor3, back.BackgroundTransparency, back.ZIndex, back.Parent = Color3.fromRGB(3, 5, 10), 0.4, 10, gui
	Kit.WatchWindow(back)
	local frame = Instance.new("Frame")
	frame.Name, frame.AnchorPoint, frame.Position, frame.Size, frame.ZIndex = "Ventana", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(w, h), 11
	frame.Parent = back
	Kit.Skin(frame, "VidrioOro", { Cut = 18, Glow = 0.6 })
	Kit.FitScale(frame, w, h, 1.35, 40, 60)
	closeButton(frame, w - 54, 12, function() back.Visible = false end)
	return back, frame
end
local function open(back)
	back.Visible = true
	Kit.Pop(back.Ventana, 0.9)
end

---------------------------------------------------------------- grupo
local G = C.Group
local GW, GH = 470, 330
local groupBack, groupFrame = window("Grupo", GW, GH)
text(groupFrame, G.Texts.Title, 26, Tone.Oro, 20, 16, GW - 90, 34, { Name = "Titulo", TextXAlignment = Enum.TextXAlignment.Left })
text(groupFrame, G.Texts.Offer, 17, Soft, 24, 62, GW - 48, 24, { Name = "Oferta", TextXAlignment = Enum.TextXAlignment.Left })
local perkIcons = { "CajaCampeon", "Corona", "Moneda" }
for i, perk in ipairs(G.Texts.Perks) do
	local y = 96 + (i - 1) * 46
	local row = Instance.new("Frame")
	row.Name, row.Position, row.Size, row.ZIndex, row.Parent = "Premio" .. i, UDim2.fromOffset(24, y), UDim2.fromOffset(GW - 48, 40), 12, groupFrame
	Kit.Skin(row, "VidrioAcero", { Cut = 10 })
	Kit.Sprite(row, perkIcons[i], UDim2.fromOffset(i == 1 and 34 or 40, i == 1 and 34 or 40), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(26, 20), ZIndex = 14 })
	text(row, perk, 19, White, 52, 0, GW - 110, 40, { Name = "Texto", TextXAlignment = Enum.TextXAlignment.Left })
end
local joinButton = button(groupFrame, "YaMeUni", "Verde", GW / 2 - 110, 238, 220, 50, G.Texts.Check, 20)
local groupNote = text(groupFrame, "", 15, Tone.Oro, 20, 292, GW - 40, 32, { Name = "Aviso", TextWrapped = true })
local busy = false
joinButton.Activated:Connect(function()
	if busy then return end
	busy = true
	groupNote.Text, groupNote.TextColor3 = "…", Soft
	local result = call("Grupo")
	busy = false
	groupNote.Text = result.Error or result.Text or ""
	groupNote.TextColor3 = result.Ok and Tone.Verde or Tone.Oro
	if result.Ok then Kit.Pop(groupNote, 0.8) end
end)

-- Botón GRUPO arriba, junto al engrane de Ajustes. Solo si hay grupo configurado.
local groupButton = Instance.new("TextButton")
groupButton.Name, groupButton.Text, groupButton.Visible = "BotonGrupo", "", false
-- Va en su propia capa, con el mismo margen de arriba que el engrane (que no ignora la barra de Roblox).
local buttonGui = Instance.new("ScreenGui")
buttonGui.Name, buttonGui.ResetOnSpawn, buttonGui.DisplayOrder = "ComunidadBoton", false, 5
buttonGui.Parent = gui.Parent
groupButton.Parent = buttonGui
Kit.Adapt(groupButton, function(phone, unit)
	for _, child in ipairs(groupButton:GetChildren()) do child:Destroy() end
	groupButton:SetAttribute("AudioKit", nil)
	local w, h = phone and 116 or 160, phone and 34 or 46
	groupButton.Size = UDim2.fromOffset(w, h)
	groupButton.Position = UDim2.new(0.33, (phone and 26 or 34) * unit, 0, (phone and 10 or 10) * unit)
	Kit.ClubButton(groupButton, "Morado", G.Texts.Button, "Corona")
end)
groupButton.Activated:Connect(function()
	groupNote.Text = player:GetAttribute("MiembroGrupo") and G.Texts.Already or ""
	groupNote.TextColor3 = Tone.Verde
	open(groupBack)
end)

---------------------------------------------------------------- códigos
local K = C.Codes
local KW, KH = 430, 236
local codeBack, codeFrame = window("Codigos", KW, KH)
text(codeFrame, K.Texts.Title, 26, Tone.Oro, 20, 16, KW - 90, 34, { Name = "Titulo", TextXAlignment = Enum.TextXAlignment.Left })
local boxHolder = Instance.new("Frame")
boxHolder.Name, boxHolder.Position, boxHolder.Size, boxHolder.ZIndex, boxHolder.Parent = "Cuadro", UDim2.fromOffset(24, 70), UDim2.fromOffset(KW - 48, 52), 12, codeFrame
boxHolder.BackgroundColor3, boxHolder.BorderSizePixel = Color3.fromRGB(10, 13, 22), 0
Kit.Corner(boxHolder, UDim.new(0, 10))
Kit.Stroke(boxHolder, Color3.fromRGB(214, 170, 90), 2, 0.2)
local box = Instance.new("TextBox")
box.Name, box.BackgroundTransparency, box.Position, box.Size, box.ZIndex = "Codigo", 1, UDim2.fromOffset(14, 0), UDim2.new(1, -28, 1, 0), 14
box.Font, box.TextSize, box.TextColor3, box.PlaceholderText, box.PlaceholderColor3 = Enum.Font.GothamBlack, 22, White, K.Texts.Hint, Color3.fromRGB(130, 138, 156)
box.Text, box.ClearTextOnFocus, box.TextXAlignment = "", false, Enum.TextXAlignment.Center
box.Parent = boxHolder
box:GetPropertyChangedSignal("Text"):Connect(function()
	if #box.Text > K.MaxLength then box.Text = box.Text:sub(1, K.MaxLength) end
end)
local redeemButton = button(codeFrame, "Canjear", "Verde", KW / 2 - 100, 136, 200, 48, K.Texts.Redeem, 20)
local codeNote = text(codeFrame, "", 16, Tone.Oro, 20, 192, KW - 40, 30, { Name = "Aviso", TextWrapped = true })
local redeeming = false
local function redeem()
	if redeeming or box.Text:gsub("%s", "") == "" then return end
	redeeming = true
	codeNote.Text, codeNote.TextColor3 = "…", Soft
	local result = call("Codigo", box.Text)
	redeeming = false
	codeNote.Text = result.Error or result.Text or ""
	codeNote.TextColor3 = result.Ok and Tone.Verde or Tone.Oro
	if result.Ok then box.Text = "" Kit.Pop(codeNote, 0.8) end
end
redeemButton.Activated:Connect(redeem)
box.FocusLost:Connect(function(enter) if enter then redeem() end end)
local openCodes = Instance.new("BindableEvent")
openCodes.Name, openCodes.Parent = "AbrirCodigos", gui
openCodes.Event:Connect(function()
	codeNote.Text = ""
	open(codeBack)
end)

---------------------------------------------------------------- recordatorio de like (sin premio)
local L = C.LikeReminder
local toast = Instance.new("Frame")
toast.Name, toast.AnchorPoint, toast.Size, toast.Visible = "RecordatorioLike", Vector2.new(0.5, 1), UDim2.fromOffset(720, 64), false
toast.Parent = gui
Kit.Skin(toast, "VidrioOro", { Cut = 14, Glow = 0.5 })
Kit.FitScale(toast, 720, 64, 1.3, 40, 100)
-- Abajo al centro, encima de la barra de energía: no tapa los botones de arriba ni los de la derecha.
Kit.Adapt(toast, function(phone, unit) toast.Position = UDim2.new(0.5, 0, 1, -(phone and 70 or 92) * unit) end)
text(toast, L.Text, 20, White, 18, 0, 684, 64, { Name = "Texto", TextWrapped = true, ZIndex = 13 })
local fights, reminded = 0, false
local function showReminder()
	-- Espera a que se cierre la pantalla de resultado (máx. 20 s) para no encimarse.
	local started = os.clock()
	while os.clock() - started < 20 do
		local result = player.PlayerGui:FindFirstChild("ResultadoPelea")
		if not (result and result.Enabled) and not player:GetAttribute("EnPelea") then break end
		task.wait(0.5)
	end
	task.wait(1)
	toast.Visible = true
	Kit.Pop(toast, 0.8)
	task.delay(L.Seconds, function() toast.Visible = false end)
end
Remotes:WaitForChild("ResultadoPelea").OnClientEvent:Connect(function(data)
	if type(data) ~= "table" or not data.Resultado then return end
	fights += 1
	if reminded or data.Resultado ~= "Victoria" or fights < L.FromFight then return end
	reminded = true
	task.spawn(showReminder)
end)
-- Pruebas en Studio: mostrar el recordatorio o abrir las ventanas sin tocar botones.
if RunService:IsStudio() then
	local probe = Instance.new("BindableEvent")
	probe.Name, probe.Parent = "ComunidadPrueba", gui
	probe.Event:Connect(function(what)
		if what == "Like" then toast.Visible = true task.delay(L.Seconds, function() toast.Visible = false end)
		elseif what == "Grupo" then open(groupBack)
		elseif what == "Codigos" then open(codeBack)
		elseif what == "BotonGrupo" then groupButton:SetAttribute("Prueba", true) end
	end)
end

---------------------------------------------------------------- ciclo
RunService.Heartbeat:Connect(function()
	local character = player.Character
	local busyNow = not character or character:GetAttribute("EnPelea") or player:GetAttribute("EnPelea") or player:GetAttribute("Aparato")
		or player:GetAttribute("IntroCamera") or player:GetAttribute("TransmisionTV")
	local enabled = ReplicatedStorage:GetAttribute("GrupoActivo") == true or groupButton:GetAttribute("Prueba") == true
	groupButton.Visible = enabled and not busyNow and not groupBack.Visible and not codeBack.Visible
	if busyNow and character and character:GetAttribute("EnPelea") then groupBack.Visible, codeBack.Visible = false, false end
end)
