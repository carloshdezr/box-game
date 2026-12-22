-- Sala de prueba de sonidos: SOLO en Studio. Un botón en pantalla («SONIDOS», o F7) abre el panel; cada renglón es un
-- botón que toca un candidato de golpe conectado, para que Carlos elija escuchando. El sonido del juego no cambia.
-- Volumen igualado por el pico medido, así se comparan graves y no volumen. Fuera de Studio no hace nada.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

-- { id, nombre, pico medido (0–1) }
local CANDIDATES = {
	{ "101185156757136", "Audioheavyfist", 1.00 },
	{ "125838388011764", "body_slam03", 1.00 },
	{ "18363871750", "Punch 10", 1.00 },
	{ "113828106042161", "punch1", 1.00 },
	{ "86704338052173", "H360's body hit", 0.98 },
	{ "96268858305059", "hit_body01", 0.96 },
	{ "123087173903285", "THUD3", 0.99 },
	{ "220025741", "Hit 4", 1.00 },
	{ "9113525643", "Body Impact 4 (Pro Sound Effects)", 0.65 },
	{ "104105059797562", "UpperCutSuccess", 0.36 },
}
-- SFXMint (CC0, hechos con IA). Falta descargarlos y subirlos: con el id vacío el botón sale apagado.
-- { id, nombre, pico medido (0–1) }. Páginas y licencia en docs/SONIDOS_CANDIDATOS.md.
local NEW = {
	{ "", "Solid Punch 54 (muy grave)", 0.89 },
	{ "", "Meaty Punch 42 (grave)", 0.89 },
	{ "", "Heavy Body Punch 77 (grave, cuerpo)", 0.79 },
	{ "", "Sharp Punch 38 (grave con filo)", 0.89 },
	{ "", "Meaty Punch 50 (carnoso)", 0.89 },
	{ "", "Hard Punch Flesh 03 (seco, cuerpo)", 0.89 },
	{ "", "Solid Punch 70 (redondo)", 0.76 },
	{ "", "Uppercut 78 (corto y grave)", 0.88 },
	{ "", "Solid Punch 53 (seco)", 0.84 },
	{ "", "Cracking Punch 67 (tronido)", 0.84 },
}
local CURRENT = { "82235785832022", "ACTUAL: Heavy punch impact #3", 1.00 }
local sounds = {}
local function sound(entry)
	local s = sounds[entry[1]]
	if not s then
		s = Instance.new("Sound")
		s.Name = "Prueba_" .. entry[1]
		s.SoundId = "rbxassetid://" .. entry[1]
		s.Volume = math.min(1, 0.9 / math.max(entry[3], 0.05)) -- mismo pico para todos
		s.Parent = SoundService
		sounds[entry[1]] = s
	end
	return s
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "SalaSonidos", false, 90
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local BASE, ACTIVE, OFF = Color3.fromRGB(38, 42, 54), Color3.fromRGB(38, 110, 62), Color3.fromRGB(24, 26, 32)
local function button(parent, text, size)
	local b = Instance.new("TextButton")
	b.Size, b.Text, b.BackgroundColor3 = size, text, BASE
	b.Font, b.TextSize, b.TextColor3 = Enum.Font.GothamBold, 14, Color3.new(1, 1, 1)
	b.TextTruncate = Enum.TextTruncate.AtEnd
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.Parent = parent
	return b
end

local open = button(gui, "SONIDOS", UDim2.fromOffset(92, 30))
open.AnchorPoint, open.Position = Vector2.new(0, 1), UDim2.new(0, 10, 1, -10)
-- 2026-12-19: se esconde mientras hay una ventana abierta (tienda, equipo…) para no tapar nada.
do
	local CollectionService = game:GetService("CollectionService")
	local function refresh()
		local any = false
		for _, w in ipairs(CollectionService:GetTagged("Ventana")) do
			if w.Visible then any = true break end
		end
		open.Visible = not any
	end
	local function watch(w) w:GetPropertyChangedSignal("Visible"):Connect(refresh) refresh() end
	for _, w in ipairs(CollectionService:GetTagged("Ventana")) do watch(w) end
	CollectionService:GetInstanceAddedSignal("Ventana"):Connect(watch)
end
local panel = Instance.new("ScrollingFrame")
panel.AnchorPoint, panel.Position, panel.Size = Vector2.new(0, 1), UDim2.new(0, 10, 1, -46), UDim2.new(0, 320, 0.8, -46)
panel.BackgroundColor3, panel.BackgroundTransparency, panel.BorderSizePixel = Color3.fromRGB(16, 18, 24), 0.08, 0
panel.CanvasSize, panel.AutomaticCanvasSize, panel.ScrollBarThickness = UDim2.new(), Enum.AutomaticSize.Y, 6
panel.Visible, panel.Parent = false, gui
local list = Instance.new("UIListLayout", panel)
list.Padding, list.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
local order = 0
panel.ChildAdded:Connect(function(child)
	if child:IsA("GuiObject") then
		order += 1
		child.LayoutOrder = order
	end
end)
local pad = Instance.new("UIPadding", panel)
pad.PaddingLeft, pad.PaddingTop, pad.PaddingBottom, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 12)

local function title(text)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency, t.Size, t.Text = 1, UDim2.new(1, 0, 0, 24), text
	t.Font, t.TextSize, t.TextColor3 = Enum.Font.GothamBold, 15, Color3.fromRGB(255, 210, 90)
	t.TextXAlignment, t.Parent = Enum.TextXAlignment.Left, panel
end
local rows = {}
local function row(entry, label)
	local ready = entry[1] ~= ""
	local b = button(panel, "▶  " .. label, UDim2.new(1, 0, 0, 30))
	b.TextXAlignment = Enum.TextXAlignment.Left
	Instance.new("UIPadding", b).PaddingLeft = UDim.new(0, 10)
	if not ready then
		b.Text, b.BackgroundColor3, b.TextColor3 = label .. " · falta subir", OFF, Color3.fromRGB(130, 134, 145)
		b.AutoButtonColor = false
		return
	end
	table.insert(rows, b)
	b.Activated:Connect(function()
		for _, other in rows do other.BackgroundColor3 = BASE end
		b.BackgroundColor3 = ACTIVE
		for _, s in sounds do s:Stop() end
		sound(entry):Play()
	end)
end
title("El que suena hoy en el juego")
row(CURRENT, CURRENT[2])
title("Nuevos (SFXMint)")
for i, entry in ipairs(NEW) do row(entry, i .. ". " .. entry[2]) end
title("Candidatos anteriores (Roblox)")
for i, entry in ipairs(CANDIDATES) do row(entry, string.char(64 + i) .. ". " .. entry[2]) end

local function toggle()
	panel.Visible = not panel.Visible
	if panel.Visible then -- precarga
		sound(CURRENT)
		for _, list in { NEW, CANDIDATES } do
			for _, entry in list do if entry[1] ~= "" then sound(entry) end end
		end
	end
end
open.Activated:Connect(toggle)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F7 then toggle() end
end)
