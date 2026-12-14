-- Sala de prueba de sonidos (2026-12-13): SOLO en Studio. F7 abre o cierra el panel; con el panel abierto,
-- las teclas 1 a 0 tocan 10 candidatos de golpe conectado y R toca el sonido actual del juego, para que Carlos
-- elija escuchando. Volumen igualado por el pico medido (AudioAnalyzer), así se comparan graves y no volumen.
-- Medición en docs/OPCIONES_SALTO_VISUAL.md. Fuera de Studio este script no hace nada.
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
local CURRENT = { "82235785832022", "ACTUAL: Heavy punch impact #3", 1.00 }
local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
	Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero }

local sounds = {}
local function sound(entry)
	local s = sounds[entry[1]]
	if not s then
		s = Instance.new("Sound")
		s.Name = "Prueba_" .. entry[1]
		s.SoundId = "rbxassetid://" .. entry[1]
		s.Volume = math.min(2, 0.9 / math.max(entry[3], 0.05)) -- mismo pico para todos
		s.Parent = SoundService
		sounds[entry[1]] = s
	end
	return s
end

local gui = Instance.new("ScreenGui")
gui.Name = "SalaSonidos"
gui.ResetOnSpawn = false
gui.DisplayOrder = 90
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0, 0.5)
panel.Position = UDim2.new(0, 16, 0.5, 0)
panel.Size = UDim2.fromOffset(360, 420)
panel.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
panel.BackgroundTransparency = 0.1
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local list = Instance.new("UIListLayout", panel)
list.Padding = UDim.new(0, 4)
Instance.new("UIPadding", panel).PaddingLeft = UDim.new(0, 12)

local function label(text, size, color)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, -12, 0, size + 8)
	t.Font = Enum.Font.GothamBold
	t.TextSize = size
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.Text = text
	t.Parent = panel
	return t
end
label("SALA DE SONIDOS (F7 cierra)", 18, Color3.fromRGB(255, 210, 90))
local rows = {}
for i, entry in ipairs(CANDIDATES) do
	rows[i] = label(string.format("%s  %s", i == 10 and "0" or tostring(i), entry[2]), 15)
end
rows.R = label("R  " .. CURRENT[2], 15, Color3.fromRGB(150, 200, 255))
local now = label("Toca una tecla", 20, Color3.fromRGB(120, 255, 140))

local function play(entry, row)
	sound(entry):Play()
	now.Text = "▶ " .. entry[2]
	for _, r in pairs(rows) do r.TextColor3 = r == rows.R and Color3.fromRGB(150, 200, 255) or Color3.new(1, 1, 1) end
	row.TextColor3 = Color3.fromRGB(120, 255, 140)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F7 then
		gui.Enabled = not gui.Enabled
		if gui.Enabled then for _, e in ipairs(CANDIDATES) do sound(e) end sound(CURRENT) end -- precarga
		return
	end
	if not gui.Enabled then return end
	for i, key in ipairs(KEYS) do
		if input.KeyCode == key then play(CANDIDATES[i], rows[i]) return end
	end
	if input.KeyCode == Enum.KeyCode.R then play(CURRENT, rows.R) end
end)
