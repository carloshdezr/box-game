-- Viajar entre el lobby, el gym y sus islas: botón bajo el panel de stats. En el gym abre los destinos a su lado.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Tween = game:GetService("TweenService")
local Tags = game:GetService("CollectionService")
local C = require(RS.Config.Travel)
local Kit = require(RS.UIKit)
local HUDArt = require(RS.Config.TiendaArte).HUD or {} -- pesa y pin de Blender (vacío = sprite)
local player = Players.LocalPlayer
local remote = RS.Remotes:WaitForChild("Viajar")

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Viajes", false, 7
gui.Parent = player:WaitForChild("PlayerGui")
-- El fundido va en su propia capa: tapa todo, aunque el HUD esté escondido por una ventana.
local cover = Instance.new("ScreenGui")
cover.Name, cover.ResetOnSpawn, cover.DisplayOrder, cover.IgnoreGuiInset = "ViajeFundido", false, 60, true
cover.Parent = player.PlayerGui
local fade = Instance.new("Frame")
fade.Size, fade.BackgroundColor3, fade.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.fromRGB(5, 8, 13), 1
fade.BorderSizePixel, fade.Visible, fade.Active, fade.Parent = 0, false, true, cover
local notice = Kit.Text(fade, "", 30, nil, { ZIndex = 3 })

local busy = false
local function travel(destination)
	if busy then return end
	busy = true
	fade.Visible, notice.Text = true, ""
	Tween:Create(fade, TweenInfo.new(C.FadeSeconds), { BackgroundTransparency = 0 }):Play()
	task.wait(C.FadeSeconds)
	local ok, result, message = pcall(function() return remote:InvokeServer(destination) end)
	if not ok or not result then
		notice.Text = message or "No se pudo viajar"
		task.wait(0.8)
	end
	Tween:Create(fade, TweenInfo.new(C.FadeSeconds), { BackgroundTransparency = 1 }):Play()
	task.wait(C.FadeSeconds)
	fade.Visible, busy = false, false
end

-- Botón con ícono a la izquierda; mide lo de la maqueta (PC o celular).
local function iconButton(parent, name, skin, icon, word)
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Size, b.Parent = name, "", UDim2.fromOffset(220, 68), parent
	Kit.Button(b, skin, { Cut = 15, Glow = skin == "Acero" and 0 or 0.5 })
	local image = Kit.Sprite(b, icon, 48, { Name = "Icono", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), ZIndex = 3 })
	local label = Kit.Text(b, word, 21, nil, { Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -74, 1, 0), ZIndex = 3 })
	return b, image, label
end
local group = Instance.new("Frame")
group.Name, group.BackgroundTransparency, group.Size, group.Parent = "Viajar", 1, UDim2.fromOffset(220, 68), gui
Kit.Adapt(group, function(phone, unit)
	-- 2026-12-19: en PC pegado al panel de stats (340) para que no flote sobre el tablero de clasificación del lobby.
	group.Position = phone and UDim2.fromOffset(22 * unit, 166 * unit) or UDim2.fromOffset(40 * unit, 340 * unit)
end, 0.56)
local toggle, toggleIcon, toggleText = iconButton(group, "MenuViaje", "Azul", "StatFuerza", "GYM")
local list = Instance.new("Frame")
list.Name, list.Position, list.Size, list.Visible, list.Parent = "Destinos", UDim2.fromOffset(236, 0), UDim2.fromOffset(474, 252), false, group
Kit.Skin(list, "VidrioAzul", { Cut = 20 })
for index, spec in ipairs({ { "Lobby", "Pin" }, { "Rings", "Corona" }, { "Fuerza" }, { "Velocidad" }, { "Stamina" }, { "Defensa" } }) do
	local name = spec[1]
	local b = iconButton(list, name, "Acero", spec[2] or "Stat" .. name, string.upper(name))
	b.Position = UDim2.fromOffset(12 + ((index - 1) % 2) * 230, 12 + math.floor((index - 1) / 2) * 80)
	b.Activated:Connect(function()
		list.Visible = false
		travel(name)
	end)
end

-- ¿Hay alguna ventana abierta (tienda, equipo, ruleta, creador)? Las ventanas llevan la etiqueta «Ventana».
local function shown(o)
	while o and not o:IsA("PlayerGui") do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("LayerCollector") and not o.Enabled then return false end
		o = o.Parent
	end
	return o ~= nil
end
local function windowOpen()
	for _, w in Tags:GetTagged("Ventana") do
		if w:IsDescendantOf(player.PlayerGui) and shown(w) then return true end
	end
	return false
end
local function update()
	local gym = player:GetAttribute("Area") == "Gym"
	group.Visible = not player:GetAttribute("EnPelea") and not player:GetAttribute("TrainingStation") and not windowOpen()
	toggleText.Text = gym and "DESTINOS" or "GYM"
	Kit.SetSprite(toggleIcon, gym and "Pin" or "StatFuerza")
	local render = gym and HUDArt.Pin or HUDArt.Pesa
	local over = toggleIcon:FindFirstChild("Render")
	if render and render ~= "" then
		over = over or Instance.new("ImageLabel")
		-- 2026-12-19: del tamaño del ícono (antes 1.15) y sin el dibujo local debajo: la pesa se salía del botón.
		over.Name, over.BackgroundTransparency, over.Size, over.ScaleType, over.ZIndex = "Render", 1, UDim2.fromScale(1, 1), Enum.ScaleType.Fit, 4
		over.AnchorPoint, over.Position, over.Image, over.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), render, toggleIcon
		toggleIcon.ImageTransparency = 1
	elseif over then
		over:Destroy()
		toggleIcon.ImageTransparency = 0
	end
	local drawn = toggleIcon:FindFirstChild("IconoLocal")
	if drawn then drawn.Visible = not (render and render ~= "") end
	list.Visible = list.Visible and gym and group.Visible
end
for _, name in { "Area", "EnPelea", "TrainingStation" } do player:GetAttributeChangedSignal(name):Connect(update) end
toggle.Activated:Connect(function()
	if player:GetAttribute("Area") == "Gym" then list.Visible = not list.Visible else travel("Gym") end
end)
update()
local lastOpen = false
task.spawn(function()
	while true do
		task.wait(0.15)
		local open = windowOpen()
		if open ~= lastOpen then lastOpen = open update() end
	end
end)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ViajePortal" then travel(prompt:GetAttribute("Destino")) end
end)
