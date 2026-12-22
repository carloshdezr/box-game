-- Pantalla de carga de JAB LEGENDS (2026-12-21). Corre en ReplicatedFirst, antes que el resto del juego: no usa
-- módulos de ReplicatedStorage (aún pueden no haber llegado). Muestra el ícono del juego, una barra y se desvanece
-- cuando el juego cargó, tu personaje existe y la cola de recursos bajó (con tope de tiempo para no atorarse).
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

-- Ícono del juego (docs/referencias/icono_jab_legends.png). Mientras no esté subido a Roblox (0), se ve el logo en texto.
local ICONO = 70498266951458 -- subido 2026-12-21 con OK de Carlos (docs/propuestas-claude/jab-legends/icono_carga_512.png)
local MIN_SEGUNDOS, MAX_SEGUNDOS = 2.5, 14
local NAVY, GOLD = Color3.fromRGB(10, 20, 58), Color3.fromRGB(232, 182, 60)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "PantallaCarga", true, false, 100

local back = Instance.new("Frame")
back.Name, back.Size, back.BackgroundColor3, back.BorderSizePixel, back.Parent = "Fondo", UDim2.fromScale(1, 1), NAVY, 0, gui
local shade = Instance.new("UIGradient")
shade.Color = ColorSequence.new(Color3.fromRGB(34, 62, 150), Color3.fromRGB(6, 10, 30))
shade.Rotation, shade.Parent = 90, back

-- Bloque central: se escala con la pantalla (celular o PC).
local center = Instance.new("Frame")
center.Name, center.AnchorPoint, center.Position = "Centro", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.47)
center.Size, center.BackgroundTransparency, center.Parent = UDim2.fromScale(0.42, 0.72), 1, back
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio, ratio.Parent = 0.82, center

local logo
if ICONO ~= 0 then
	logo = Instance.new("ImageLabel")
	logo.Image, logo.ScaleType = "rbxassetid://" .. ICONO, Enum.ScaleType.Fit
else
	logo = Instance.new("TextLabel")
	logo.Text, logo.Font, logo.TextScaled, logo.TextColor3 = "JAB\nLEGENDS", Enum.Font.GothamBlack, true, Color3.new(1, 1, 1)
	local tint = Instance.new("UIGradient")
	tint.Color = ColorSequence.new(Color3.fromRGB(255, 226, 90), GOLD)
	tint.Rotation, tint.Parent = 90, logo
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Color, edge.Parent = 3, Color3.fromRGB(150, 24, 30), logo
end
logo.Name, logo.Size, logo.BackgroundColor3, logo.BackgroundTransparency = "Logo", UDim2.fromScale(1, 0.82), NAVY, ICONO ~= 0 and 0 or 1
logo.Parent = center
local round = Instance.new("UICorner")
round.CornerRadius, round.Parent = UDim.new(0.08, 0), logo
if ICONO ~= 0 then
	local frame = Instance.new("UIStroke")
	frame.Thickness, frame.Color, frame.Parent = 4, GOLD, logo
end

local track = Instance.new("Frame")
track.Name, track.AnchorPoint, track.Position = "Barra", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.88)
track.Size, track.BackgroundColor3, track.BorderSizePixel, track.Parent = UDim2.fromScale(0.9, 0.035), Color3.fromRGB(4, 8, 24), 0, center
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
local trackEdge = Instance.new("UIStroke")
trackEdge.Thickness, trackEdge.Color, trackEdge.Parent = 2, GOLD, track
local fill = Instance.new("Frame")
fill.Name, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent = "Relleno", UDim2.fromScale(0.04, 1), GOLD, 0, track
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local status = Instance.new("TextLabel")
status.Name, status.AnchorPoint, status.Position = "Estado", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.94)
status.Size, status.BackgroundTransparency, status.Font = UDim2.fromScale(1, 0.06), 1, Enum.Font.GothamBold
status.Text, status.TextScaled, status.TextColor3, status.Parent = "CARGANDO EL CLUB DE CAMPEONES…", true, Color3.fromRGB(220, 226, 240), center

gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

local start = os.clock()
local function progress(value)
	TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.fromScale(math.clamp(value, 0.04, 1), 1) }):Play()
end
-- Avanza mientras carga: mitad por tiempo, mitad por la cola de recursos.
local peak = 1
while os.clock() - start < MAX_SEGUNDOS do
	local queue = ContentProvider.RequestQueueSize
	peak = math.max(peak, queue)
	local ready = game:IsLoaded() and player.Character ~= nil and queue < 5
	local byTime = math.min(1, (os.clock() - start) / MIN_SEGUNDOS)
	progress(0.5 * byTime + 0.5 * (ready and 1 or (1 - queue / peak)))
	if ready and os.clock() - start >= MIN_SEGUNDOS then break end
	task.wait(0.1)
end
progress(1)
task.wait(0.35)
local fade = TweenInfo.new(0.6)
for _, item in ipairs(gui:GetDescendants()) do
	if item:IsA("Frame") then TweenService:Create(item, fade, { BackgroundTransparency = 1 }):Play()
	elseif item:IsA("TextLabel") then TweenService:Create(item, fade, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
	elseif item:IsA("ImageLabel") then TweenService:Create(item, fade, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play()
	elseif item:IsA("UIStroke") then TweenService:Create(item, fade, { Transparency = 1 }):Play() end
end
task.wait(0.65)
gui:Destroy()
