-- Creador de personaje: vista previa girando, opciones con muestras de color o flechas, y botón de entrar.
-- Solo pide la elección al servidor (ChooseAppearance); el servidor valida y guarda.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Config").Appearance)
local Theme = require(ReplicatedStorage.Config.Theme)
local Settings = require(ReplicatedStorage.Config.Boxer)
local Rig = require(ReplicatedStorage:WaitForChild("BoxerRig"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Kit.Colors
local Choose = ReplicatedStorage.Remotes.ChooseAppearance
local choice = table.clone(Config.Default)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "AppearanceCreator", false, 20
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")
-- Fondo oscuro que tapa el gimnasio detrás del menú.
local shade = Instance.new("Frame")
shade.Name, shade.Size, shade.BorderSizePixel = "Fondo", UDim2.fromScale(1, 1), 0
shade.BackgroundColor3, shade.BackgroundTransparency, shade.Parent = UI.Ink, 0.55, gui
game:GetService("CollectionService"):AddTag(shade, "Ventana")

local WIDTH, HEIGHT = Theme.CreatorWidth, Theme.CreatorHeight
local panel = Instance.new("Frame")
panel.Name, panel.Size = "Panel", UDim2.fromOffset(WIDTH, HEIGHT)
panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
panel.Parent = gui
Kit.Panel(panel, { Transparency = 0.22, Thickness = 3 })
local scale = Instance.new("UIScale")
scale.Parent = panel
local fit = 1
local responsiveLayout
local function resize()
	local size = workspace.CurrentCamera.ViewportSize
	fit = 1
	scale.Scale = fit
	panel.Size=UDim2.fromOffset(math.min(WIDTH,size.X-32),math.min(HEIGHT,size.Y-60))
	if responsiveLayout then responsiveLayout() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
resize()

local function text(parent, value, size, color, font, position, dimensions)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Text, item.TextSize, item.TextColor3 = value, size, color or Theme.Text
	item.Font = font or Kit.BodyFont
	item.Position, item.Size = position, dimensions
	item.Parent = parent
	return item
end

-- Encabezado: cinta roja redonda que sobresale del panel (como los títulos de Pet Simulator 99).
local header = Instance.new("Frame")
header.Name, header.BorderSizePixel = "Encabezado", 0
header.AnchorPoint, header.Position, header.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, -14), UDim2.new(0.7, 0, 0, 58)
header.Parent = panel
Kit.Gradient(header, UI.Red:Lerp(Color3.new(1, 1, 1), 0.2), UI.Red:Lerp(Color3.new(0, 0, 0), 0.15))
Kit.Corner(header, UDim.new(1, 0))
Kit.Stroke(header, Color3.new(1, 1, 1), 3, 0.2)
local title = text(header, "TU BOXEADOR", 30, Color3.new(1, 1, 1), Kit.TitleFont, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1))
title.Name = "Title"
Kit.TextStroke(title, UI.Ink, 3)

-- Vista previa: escenario con degradado y el boxeador girando despacio.
local stage = Instance.new("Frame")
stage.Name, stage.Position, stage.Size = "Escenario", UDim2.fromOffset(16, 70), UDim2.fromOffset(250, HEIGHT - 86)
stage.BorderSizePixel = 0
stage.Parent = panel
Kit.Gradient(stage, Color3.fromRGB(58, 82, 150), Color3.fromRGB(20, 26, 52))
Kit.Corner(stage, 10)
Kit.Stroke(stage, UI.Gold, 2, 0.4)
local viewport = Instance.new("ViewportFrame")
viewport.Name, viewport.Size, viewport.BackgroundTransparency = "Preview", UDim2.fromScale(1, 1), 1
viewport.Ambient, viewport.LightColor, viewport.LightDirection = Color3.fromRGB(190, 190, 200), Color3.new(1, 1, 1), Vector3.new(-1, -1, -1)
viewport.Parent = stage
local world = Instance.new("WorldModel")
world.Parent = viewport
local camera = Instance.new("Camera")
camera.FieldOfView=35
camera.CFrame, camera.Parent = CFrame.lookAt(Vector3.new(3, 1.6, -7), Vector3.new(0, 0.2, 0)), viewport
viewport.CurrentCamera = camera
local floorTag = text(stage, "VISTA PREVIA", 12, UI.Muted, Kit.TitleFont, UDim2.new(0, 0, 1, -24), UDim2.new(1, 0, 0, 20))
floorTag.TextTransparency = 0.2

local preview
local previewRevision = 0
local updatePreview
function updatePreview()
	previewRevision = previewRevision + 1
	local revision, selected = previewRevision, table.clone(choice)
	if player:GetAttribute("AparienciaElegida") then return end
	task.spawn(function()
		local ok, model = pcall(Rig.Create, { Appearance = selected })
		if not ok then
			-- La plantilla puede tardar en llegar del servidor: se reintenta mientras el menú siga abierto.
			task.delay(2, function()
				if revision == previewRevision and gui.Enabled and not player:GetAttribute("AparienciaElegida") then updatePreview() end
			end)
			return
		end
		if revision ~= previewRevision or player:GetAttribute("AparienciaElegida") then model:Destroy() return end
		if preview then preview:Destroy() end
		preview = model
		Rig.AssemblePreview(preview)
		preview.HumanoidRootPart.Anchored = true
		preview.Parent = world
	end)
end
updatePreview()
local spin = 0
RunService.RenderStepped:Connect(function(dt)
	if not gui.Enabled or not preview or not preview.Parent then return end
	spin += dt * 0.6
	local root = preview:FindFirstChild("HumanoidRootPart")
	if root then preview:PivotTo(CFrame.new(root.Position) * CFrame.Angles(0, math.sin(spin) * 0.6, 0)) end
end)

-- Opciones (columna derecha).
local options = Instance.new("Frame")
options.Name, options.BackgroundTransparency = "Opciones", 1
options.Position, options.Size = UDim2.fromOffset(284, 70), UDim2.fromOffset(WIDTH - 300, HEIGHT - 150)
options.Parent = panel
local list = Instance.new("UIListLayout")
list.SortOrder, list.Padding, list.Parent = Enum.SortOrder.LayoutOrder, UDim.new(0, 12), options

-- string.upper no convierte vocales con acento (UTF-8).
local function upper(value)
	local accents = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ" }
	local result = string.upper(value)
	for lower, capital in pairs(accents) do result = result:gsub(lower, capital) end
	return result
end
local function hasColors(field)
	for _, entry in ipairs(Config[field]) do
		if not entry.Color then return false end
	end
	return true
end
local refreshers = {}
for index, field in ipairs(Config.Visible or Config.Fields) do
	local group = Instance.new("Frame")
	group.Name, group.LayoutOrder, group.BackgroundTransparency = field, index, 1
	group.Size = UDim2.new(1, 0, 0, 96)
	group.Parent = options
	local caption = text(group, upper(Config.Labels and Config.Labels[field] or field), 16, UI.Gold, Kit.TitleFont,
		UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
	caption.TextXAlignment = Enum.TextXAlignment.Left
	Kit.TextStroke(caption, UI.Ink, 2)
	local current = text(group, "", 15, Theme.Text, Kit.BodyFont, UDim2.fromOffset(0, 74), UDim2.new(1, 0, 0, 20))
	current.TextXAlignment = Enum.TextXAlignment.Left
	local function pick(value)
		choice[field] = value
		for _, refresh in ipairs(refreshers) do refresh() end
		updatePreview()
	end
	if hasColors(field) then
		-- Muestras de color redondas; la elegida crece y se marca en dorado.
		local swatches = {}
		for option, entry in ipairs(Config[field]) do
			local swatch = Instance.new("TextButton")
			swatch.Name, swatch.Text = entry.Name, ""
			swatch.Size, swatch.Position = UDim2.fromOffset(44, 44), UDim2.fromOffset(4 + (option - 1) * 58, 26)
			swatch.Parent = group
			Kit.Button(swatch, Color3.fromRGB(entry.Color[1], entry.Color[2], entry.Color[3]), { Round = true, Thickness = 3 })
			swatch.Activated:Connect(function() pick(option) end)
			swatches[option] = swatch
		end
		table.insert(refreshers, function()
			for option, swatch in ipairs(swatches) do
				local selected = choice[field] == option
				local stroke = swatch:FindFirstChildOfClass("UIStroke")
				stroke.Color, stroke.Thickness = selected and UI.Gold or UI.Ink, selected and 4 or 3
				swatch.Size = selected and UDim2.fromOffset(50, 50) or UDim2.fromOffset(44, 44)
			end
			current.Text = "Elegido: " .. Config[field][choice[field]].Name
		end)
	else
		-- Flechas ‹ › para recorrer las opciones.
		local function arrow(name, glyph, x, delta)
			local button = Instance.new("TextButton")
			button.Name, button.Text, button.TextSize = name, glyph, 28
			button.Size, button.Position = UDim2.fromOffset(44, 44), UDim2.fromOffset(x, 26)
			button.Parent = group
			Kit.Button(button, Color3.fromRGB(40, 54, 96), { Round = true })
			button.Activated:Connect(function()
				local count = #Config[field]
				pick((choice[field] - 1 + delta) % count + 1)
			end)
		end
		arrow("Anterior", "‹", 0, -1)
		arrow("Siguiente", "›", 240, 1)
		local value = text(group, "", 18, Theme.Text, Kit.TitleFont, UDim2.fromOffset(52, 26), UDim2.fromOffset(180, 44))
		table.insert(refreshers, function()
			value.Text = Config[field][choice[field]].Name
			current.Text = ""
		end)
	end
end
for _, refresh in ipairs(refreshers) do refresh() end

-- Consejo para jugadores nuevos.
local tip = Instance.new("Frame")
tip.Name = "Consejo"
tip.Position, tip.Size = UDim2.fromOffset(284, HEIGHT - 226), UDim2.fromOffset(WIDTH - 300, 92)
tip.BackgroundColor3, tip.BackgroundTransparency, tip.BorderSizePixel = UI.PanelTop, 0.6, 0
tip.Parent = panel
Kit.Corner(tip, 16)
Kit.Stroke(tip, Color3.new(1, 1, 1), 2, 0.6)
local tipTitle = text(tip, "CÓMO SUBIR DE RANGO", 14, UI.Gold, Kit.TitleFont, UDim2.fromOffset(12, 6), UDim2.new(1, -24, 0, 18))
tipTitle.TextXAlignment = Enum.TextXAlignment.Left
Kit.TextStroke(tipTitle, UI.Ink, 2)
-- Íconos grandes en vez de un párrafo: aparato → stat.
local tipRow = Instance.new("Frame")
tipRow.Name, tipRow.BackgroundTransparency = "Iconos", 1
tipRow.Position, tipRow.Size = UDim2.fromOffset(8, 26), UDim2.new(1, -16, 0, 62)
tipRow.Parent = tip
local tipLayout = Instance.new("UIListLayout")
tipLayout.FillDirection, tipLayout.HorizontalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center
tipLayout.Padding, tipLayout.Parent = UDim.new(0, 6), tipRow
for _, item in ipairs({ { "Fuerza", "Costal" }, { "Velocidad", "Pera" }, { "Stamina", "Cuerda" }, { "Defensa", "Saco doble" } }) do
	local cell = Instance.new("Frame")
	cell.BackgroundTransparency, cell.Size, cell.Parent = 1, UDim2.new(0.25, -6, 1, 0), tipRow
	local bubble = Kit.IconBubble(cell, UI.StatIcons[item[1]], UI.StatColors[item[1]], 36)
	bubble.AnchorPoint, bubble.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)
	local word = text(cell, item[2], 13, Color3.new(1, 1, 1), Kit.TitleFont, UDim2.fromOffset(0, 40), UDim2.new(1, 0, 0, 18))
	Kit.TextStroke(word, UI.Ink, 2)
end

local save = Instance.new("TextButton")
save.Name, save.Text, save.TextSize = "Confirmar", "¡LISTO, A ENTRENAR!", 24
save.Position, save.Size = UDim2.fromOffset(284, HEIGHT - 120), UDim2.fromOffset(WIDTH - 300, 56)
save.Parent = panel
Kit.Button(save, UI.Green, { Round = true, Thickness = 3 })
local message = text(panel, "Elige tu color: se ve en los guantes y el cinturón. Se guardará tu elección.", 14, UI.Muted, Kit.BodyFont,
	UDim2.fromOffset(284, HEIGHT - 56), UDim2.fromOffset(WIDTH - 300, 40))
message.Name, message.TextWrapped = "Message", true

responsiveLayout=function()
 local w,h=panel.Size.X.Offset,panel.Size.Y.Offset
 local narrow=w<500
 header.Position=UDim2.fromScale(.5,0) header.Size=UDim2.new(1,-24,0,48)
 local left=narrow and 12 or math.floor(w*.44)
 stage.Position=UDim2.fromOffset(12,58) stage.Size=narrow and UDim2.new(1,-24,0,math.max(120,h-270)) or UDim2.new(.4,0,1,-70)
 local top=narrow and (stage.Size.Y.Offset+70) or 64
 options.Position=UDim2.fromOffset(left,top) options.Size=UDim2.new(1,-left-12,0,100)
 tip.Visible=not narrow and h>=370
 tip.Position=UDim2.fromOffset(left,h-190) tip.Size=UDim2.new(1,-left-12,0,92)
 save.Position=UDim2.new(0,left,1,-76) save.Size=UDim2.new(1,-left-12,0,52) save.TextSize=19
 message.Visible=h>=350 and not narrow
 message.Position=UDim2.new(0,left,1,-24) message.Size=UDim2.new(1,-left-12,0,22) message.TextSize=11
end
resize()
local pending = false
save.Activated:Connect(function()
	if pending or player:GetAttribute("EstadoDatos") ~= "Listo" then return end
	pending = true
	save.Text = "Guardando…"
	Choose:FireServer(choice)
	task.delay(Settings.AppearanceRetrySeconds, function()
		pending = false
		save.Text = "¡LISTO, A ENTRENAR!"
	end)
end)
Choose.OnClientEvent:Connect(function(ok)
	pending = false
	if not ok then message.Text = "No se pudo elegir. Revisa el estado de tus datos." end
end)

-- Entrada y salida suaves: el panel rebota al abrir y se encoge con fundido al cerrar.
local open = false
local function refresh()
	local wanted = player:GetAttribute("EstadoDatos") == "Listo" and not player:GetAttribute("AparienciaElegida")
	if wanted == open then return end
	open = wanted
	if wanted then
		gui.Enabled = true
		if not preview or not preview.Parent then updatePreview() end
		shade.BackgroundTransparency = 1
		TweenService:Create(shade, TweenInfo.new(0.3), { BackgroundTransparency = 0.35 }):Play()
		scale.Scale = fit * 0.7
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
	else
		TweenService:Create(shade, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		local close = TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		close:Play()
		close.Completed:Once(function()
			if not open then
				gui.Enabled = false
				scale.Scale = fit
			end
		end)
	end
end
gui.Enabled = false
player:GetAttributeChangedSignal("EstadoDatos"):Connect(refresh)
player:GetAttributeChangedSignal("AparienciaElegida"):Connect(refresh)
refresh()
