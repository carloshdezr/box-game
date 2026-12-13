-- Estilo común de la interfaz (HUD, avisos, botones táctiles, menús). Solo visual: no decide nada del juego.
-- Paleta del club: azul marino, borde dorado, rojo de acento; títulos en FredokaOne (estilo anime).
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent:WaitForChild("Config"):WaitForChild("Theme"))

local Kit = {}
local Audio = require(script.Parent.PresentationAudio)
local UI = Theme.UI
-- Imágenes de ForgeGUI (Config/UIAssets). Kit.Asset devuelve nil si aún no hay ID, y cada pantalla cae al estilo anterior.
local okAssets, Assets = pcall(function() return require(script.Parent.Config:WaitForChild("UIAssets", 5)) end)
Assets = okAssets and type(Assets) == "table" and Assets or {}
function Kit.Asset(name)
	local id = Assets[name]
	if id and id ~= 0 and id ~= "" then return "rbxassetid://" .. tostring(id) end
	return nil
end
-- ImageLabel con la imagen `name` (fondo transparente, se ajusta sin deformarse). nil si no hay imagen.
function Kit.Image(parent, name, size, props)
	local asset = Kit.Asset(name)
	if not asset then return nil end
	local image = Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency, image.Image = name, 1, asset
	image.ScaleType = Enum.ScaleType.Fit
	image.Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size or 32, size or 32)
	for key, value in pairs(props or {}) do image[key] = value end
	image.Parent = parent
	return image
end
-- Ícono: imagen si existe, si no el emoji de siempre (TextLabel).
function Kit.Icon(parent, name, emoji, size, props)
	local image = Kit.Image(parent, name, size, props)
	if image then return image end
	local label = Instance.new("TextLabel")
	label.Name, label.BackgroundTransparency, label.Text = name, 1, emoji or ""
	label.TextScaled, label.Font = true, UI.TitleFont
	label.Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size or 32, size or 32)
	for key, value in pairs(props or {}) do label[key] = value end
	label.Parent = parent
	return label
end
-- Botón con piel de imagen (ForgeGUI): la imagen va detrás y el texto de Roblox encima, nítido.
-- Devuelve true si se aplicó la imagen; si no, el que llama usa Kit.Button como antes.
function Kit.SkinButton(button, name, options)
	local asset = Kit.Asset(name)
	if not asset then return false end
	options = options or {}
	button.BackgroundTransparency, button.BorderSizePixel, button.AutoButtonColor = 1, 0, false
	for _, child in ipairs(button:GetChildren()) do
		if child:IsA("UIStroke") and child.Name ~= "ContornoTexto" or child:IsA("UIGradient") then child:Destroy() end
	end
	local skin = button:FindFirstChild("Piel") or Instance.new("ImageLabel")
	skin.Name, skin.BackgroundTransparency, skin.Image = "Piel", 1, asset
	skin.ScaleType = options.ScaleType or Enum.ScaleType.Stretch
	skin.Size, skin.Position = UDim2.fromScale(1, 1), UDim2.new()
	skin.ZIndex = button.ZIndex
	skin.Parent = button
	button.ZIndex = button.ZIndex + 1
	button.TextColor3 = options.TextColor or Color3.new(1, 1, 1)
	button.Font = UI.TitleFont
	local pad = button:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(options.IconSide or 0.22, 0)
	pad.PaddingRight = UDim.new(0.06, 0)
	pad.Parent = button
	Kit.TextStroke(button, UI.Ink, 2)
	-- Rebote al pasar el mouse y al presionar.
	local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = button
	button.MouseEnter:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.05 }):Play() end)
	button.MouseLeave:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
	button.MouseButton1Down:Connect(function() TweenService:Create(scale, TweenInfo.new(0.06), { Scale = 0.94 }):Play() end)
	button.MouseButton1Up:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
	return true
end
Kit.Colors = UI
Kit.TitleFont = UI.TitleFont
Kit.BodyFont = UI.BodyFont

local function ensure(parent, class)
	local found = parent:FindFirstChildOfClass(class)
	if not found then
		found = Instance.new(class)
		found.Parent = parent
	end
	return found
end

function Kit.Corner(object, radius)
	local corner = ensure(object, "UICorner")
	corner.CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius or UI.Radius)
	return corner
end

function Kit.Stroke(object, color, thickness, transparency)
	local stroke = ensure(object, "UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color, stroke.Thickness, stroke.Transparency = color or UI.Gold, thickness or 2, transparency or 0
	return stroke
end

-- Contorno del texto (no del marco): da el look de letrero anime.
function Kit.TextStroke(label, color, thickness)
	local holder = label:FindFirstChild("ContornoTexto")
	if not holder then
		holder = Instance.new("UIStroke")
		holder.Name = "ContornoTexto"
		holder.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		holder.Parent = label
	end
	holder.Color, holder.Thickness = color or UI.Ink, thickness or 2
	label.TextStrokeTransparency = 1
	-- El contorno sigue al texto cuando se desvanece (si no, queda un letrero fantasma).
	if not label:GetAttribute("ContornoLigado") then
		label:SetAttribute("ContornoLigado", true)
		local function follow() holder.Transparency = label.TextTransparency end
		label:GetPropertyChangedSignal("TextTransparency"):Connect(follow)
		follow()
	end
	return holder
end

function Kit.Gradient(object, top, bottom, rotation)
	local gradient = ensure(object, "UIGradient")
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Rotation = rotation or 90
	object.BackgroundColor3 = Color3.new(1, 1, 1)
	return gradient
end

-- Panel suave: pizarra translúcida, esquinas muy redondas y una sombra difusa en vez de borde.
function Kit.Panel(frame, options)
	options = options or {}
	frame.BorderSizePixel = 0
	frame.BackgroundTransparency = options.Transparency or UI.PanelTransparency
	if frame:IsA("TextLabel") or frame:IsA("TextButton") then
		-- UIGradient también tiñe el texto: en objetos con texto se usa color liso.
		frame.BackgroundColor3 = (options.Top or UI.PanelTop):Lerp(options.Bottom or UI.PanelBottom, 0.55)
	else
		Kit.Gradient(frame, options.Top or UI.PanelTop, options.Bottom or UI.PanelBottom)
	end
	Kit.Corner(frame, options.Radius)
	if options.Stroke ~= false then
		Kit.Stroke(frame, options.StrokeColor or UI.PanelStroke, options.Thickness or 1.25, options.StrokeTransparency or UI.PanelStrokeTransparency)
	end
	if options.Relief ~= false and not frame:IsA("ScrollingFrame") then
		Kit.Relief(frame, { Shine = 0.88, ShineHeight = 0.4, Shadow = 0.6, ShadowHeight = 14, Inner = options.StrokeColor or UI.PanelStroke, InnerTransparency = 0.6 })
	end
	return frame
end

-- Relieve (2026-12-13, Carlos: «la UI se ve plana»): brillo arriba, sombra interior abajo, borde doble (oscuro por
-- fuera y claro por dentro) y, si existe la imagen TexturaPanel en Config/UIAssets, una textura sutil.
-- Las piezas van en una carpeta «Relieve» (los UIListLayout/UIGridLayout no las acomodan) y no reciben clics.
-- options: Shine (transparencia del brillo, 0–1), ShineHeight (fracción), Shadow (transparencia), ShadowHeight (px),
-- Inner (color del borde interior), InnerTransparency, Outer (color del borde exterior; false = sin él), Inset (px).
function Kit.Relief(frame, options)
	options = options or {}
	local old = frame:FindFirstChild("Relieve")
	if old then old:Destroy() end
	local folder = Instance.new("Folder")
	folder.Name = "Relieve"
	local corner = frame:FindFirstChildOfClass("UICorner")
	local radius = corner and corner.CornerRadius or UDim.new(0, 0)
	local function round(o, minus)
		local c = Instance.new("UICorner")
		c.CornerRadius = radius.Scale > 0 and radius or UDim.new(0, math.max(0, radius.Offset - (minus or 0)))
		c.Parent = o
	end
	local z = frame.ZIndex
	local function piece(name)
		local f = Instance.new("Frame")
		f.Name, f.BorderSizePixel, f.ZIndex, f.Active = name, 0, z, false
		pcall(function() f.Interactable = false end)
		f.Parent = folder
		return f
	end
	local inset = options.Inset or 3
	-- Textura sutil (opcional, imagen de Config/UIAssets → TexturaPanel).
	local texture = Kit.Asset("TexturaPanel")
	if texture and options.Texture ~= false then
		local t = Instance.new("ImageLabel")
		t.Name, t.BackgroundTransparency, t.Image, t.ZIndex = "Textura", 1, texture, z
		t.ScaleType, t.TileSize, t.ImageTransparency = Enum.ScaleType.Tile, UDim2.fromOffset(128, 128), options.TextureTransparency or 0.9
		t.Size = UDim2.fromScale(1, 1)
		round(t)
		t.Parent = folder
	end
	-- Brillo arriba: blanco que se desvanece hacia abajo.
	local shine = piece("Brillo")
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.Size = UDim2.new(1, -inset * 2, options.ShineHeight or 0.5, -inset)
	shine.Position = UDim2.fromOffset(inset, inset)
	round(shine, inset)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, options.Shine or 0.8), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = shine
	-- Sombra interior abajo.
	local shadow = piece("SombraInterior")
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.AnchorPoint = Vector2.new(0, 1)
	shadow.Size = UDim2.new(1, 0, 0, options.ShadowHeight or 12)
	shadow.Position = UDim2.fromScale(0, 1)
	round(shadow)
	local sg = Instance.new("UIGradient")
	sg.Rotation = 90
	sg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, options.Shadow or 0.5) })
	sg.Parent = shadow
	-- Borde interior claro (el exterior es el UIStroke del objeto).
	local inner = piece("BordeInterior")
	inner.BackgroundTransparency = 1
	inner.Size = UDim2.new(1, -inset * 2, 1, -inset * 2)
	inner.Position = UDim2.fromOffset(inset, inset)
	round(inner, inset)
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Transparency = options.Inner or Color3.new(1, 1, 1), 1, options.InnerTransparency or 0.72
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inner
	-- Borde exterior oscuro (contorno de la pieza).
	if options.Outer ~= false then
		local outer = piece("BordeExterior")
		outer.BackgroundTransparency = 1
		local o = options.OuterThickness or 2
		local own = frame:FindFirstChildOfClass("UIStroke")
		local gap = (own and own.Thickness or 0) + o / 2
		outer.Size = UDim2.new(1, gap * 2, 1, gap * 2)
		outer.Position = UDim2.fromOffset(-gap, -gap)
		local oc = Instance.new("UICorner")
		oc.CornerRadius = radius.Scale > 0 and radius or UDim.new(0, radius.Offset + gap)
		oc.Parent = outer
		local os_ = Instance.new("UIStroke")
		os_.Color, os_.Thickness, os_.Transparency = options.Outer or UI.Ink, o, options.OuterTransparency or 0.15
		os_.Parent = outer
	end
	folder.Parent = frame
	return { folder = folder, shine = shine, shadow = shadow, inner = inner }
end

function Kit.Title(label, size, color)
	label.Font = UI.TitleFont
	if size then label.TextSize = size end
	label.TextColor3 = color or label.TextColor3
	-- Contorno grueso estilo caricatura (como en los simuladores populares).
	Kit.TextStroke(label, UI.Ink, size and math.clamp(math.floor(size / 8), 2, 5) or 3)
	return label
end

-- Ícono grande en círculo de color (emoji encima con contorno). Para chips de stats, rango y botones.
function Kit.IconBubble(parent, icon, color, size)
	local bubble = Instance.new("TextLabel")
	bubble.Name, bubble.Size, bubble.BorderSizePixel = "Icono", UDim2.fromOffset(size, size), 0
	bubble.BackgroundColor3, bubble.BackgroundTransparency = color, 0.05
	bubble.Text, bubble.TextScaled, bubble.Font = icon, true, UI.TitleFont
	local images = { ["🥊"]="StatFuerza", ["💪"]="StatFuerza", ["⚡"]="StatVelocidad", ["🏃"]="StatStamina", ["🛡️"]="StatDefensa", ["📦"]="CajaBasica" }
	if images[icon] and Kit.Image(bubble,images[icon],UDim2.fromScale(1,1)) then bubble.Text="" end
	bubble.TextColor3 = Color3.new(1, 1, 1)
	Kit.Corner(bubble, UDim.new(1, 0))
	Kit.Stroke(bubble, Color3.new(1, 1, 1), math.max(2, math.floor(size / 14)), 0.2)
	local pad = Instance.new("UIPadding")
	local p = UDim.new(0, math.floor(size * 0.16))
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = p, p, p, p
	pad.Parent = bubble
	bubble.Parent = parent
	return bubble
end

function Kit.Body(label, size)
	label.Font = UI.BodyFont
	if size then label.TextSize = size end
	return label
end

-- Barra con fondo oscuro, relleno con brillo y una estela blanca que baja despacio (vida perdida).
function Kit.Bar(back, fill, color, options)
	options = options or {}
	back.BorderSizePixel, back.BackgroundColor3, back.BackgroundTransparency = 0, UI.BarBack, 0.35
	Kit.Corner(back, UDim.new(1, 0))
	Kit.Stroke(back, UI.Shadow, options.Thickness or 2, 0.35)
	-- Canal hundido: sombra arriba dentro del fondo de la barra.
	if not back:FindFirstChild("CanalBarra") then
		local groove = Instance.new("Frame")
		groove.Name, groove.BorderSizePixel, groove.BackgroundColor3, groove.ZIndex = "CanalBarra", 0, Color3.new(0, 0, 0), back.ZIndex
		groove.Size = UDim2.new(1, 0, 0.6, 0)
		Kit.Corner(groove, UDim.new(1, 0))
		local cg = Instance.new("UIGradient")
		cg.Rotation, cg.Transparency = 90, NumberSequence.new(0.45, 1)
		cg.Parent = groove
		groove.Parent = back
	end
	back.ClipsDescendants = false
	fill.BorderSizePixel, fill.BackgroundTransparency = 0, 0
	Kit.Corner(fill, UDim.new(1, 0))
	-- El degradado solo sombrea (blanco → gris): el color real es BackgroundColor3 y se puede cambiar en vivo.
	local shade = ensure(fill, "UIGradient")
	shade.Color, shade.Rotation = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)), 90
	fill.BackgroundColor3 = color
	fill.ZIndex = back.ZIndex + 2
	-- Brillo de vidrio en la mitad de arriba del relleno.
	if not fill:FindFirstChild("BrilloBarra") then
		local gloss = Instance.new("Frame")
		gloss.Name, gloss.BorderSizePixel, gloss.BackgroundColor3, gloss.ZIndex = "BrilloBarra", 0, Color3.new(1, 1, 1), fill.ZIndex + 1
		gloss.Size, gloss.Position = UDim2.new(1, -4, 0.45, 0), UDim2.fromOffset(2, 1)
		Kit.Corner(gloss, UDim.new(1, 0))
		local gg = Instance.new("UIGradient")
		gg.Rotation, gg.Transparency = 90, NumberSequence.new(0.35, 1)
		gg.Parent = gloss
		gloss.Parent = fill
	end
	local trail
	if options.Trail then
		trail = Instance.new("Frame")
		trail.Name = "Estela"
		trail.BorderSizePixel, trail.BackgroundColor3, trail.BackgroundTransparency = 0, UI.Trail, 0.15
		trail.Size, trail.AnchorPoint, trail.Position = fill.Size, fill.AnchorPoint, fill.Position
		trail.ZIndex = back.ZIndex + 1
		Kit.Corner(trail, UDim.new(1, 0))
		trail.Parent = back
	end
	return { back = back, fill = fill, trail = trail, value = -1 }
end

-- Mueve la barra con suavidad. La estela espera un poco y luego alcanza al relleno.
function Kit.SetBar(bar, fraction)
	fraction = math.clamp(fraction or 0, 0, 1)
	if math.abs(fraction - bar.value) < 0.001 then return end
	local first = bar.value < 0
	local dropping = fraction < bar.value
	bar.value = fraction
	local size = UDim2.fromScale(fraction, 1)
	if first then
		bar.fill.Size = size
		if bar.trail then bar.trail.Size = size end
		return
	end
	TweenService:Create(bar.fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = size }):Play()
	if bar.trail then
		if dropping then
			TweenService:Create(bar.trail, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.35), { Size = size }):Play()
		else
			bar.trail.Size = size
		end
	end
end

-- Objetos con escala automática (AutoScale) y su multiplicador en celular.
local scaled = {}
local function scaleOf(object)
	local scale = object:FindFirstChild("EscalaKit")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "EscalaKit"
		scale.Parent = object
	end
	return scale
end

-- Escala «en reposo»: la de AutoScale si el objeto la tiene; si no, 1. Pop y los botones regresan a ella.
local restingScale

-- Botón grande con degradado, borde y rebote al tocarlo (celular y PC).
function Kit.Button(button, color, options)
	options = options or {}
	button.AutoButtonColor = false
	if not button:GetAttribute("AudioKit") then button:SetAttribute("AudioKit",true) button.Activated:Connect(function() Audio.Play("UI") end) end
	button.BorderSizePixel, button.BackgroundTransparency = 0, options.Transparency or 0.05
	-- Sombreado suave (blanco → gris claro) que no tiñe el texto blanco de color.
	local shade = ensure(button, "UIGradient")
	shade.Color, shade.Rotation = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205)), 90
	button.BackgroundColor3 = color
	Kit.Corner(button, options.Radius or (options.Round and UDim.new(1, 0)) or UI.Radius)
	-- Borde blanco grueso y semitransparente: el botón «redondo con color» de los simuladores.
	Kit.Stroke(button, options.StrokeColor or UI.Gold, options.Thickness or 1.5, options.StrokeTransparency or 0.1)
	button.Font = UI.TitleFont
	button.TextColor3 = options.TextColor or Color3.new(1, 1, 1)
	Kit.TextStroke(button, UI.Ink, options.TextStroke or 3)
	-- Relieve: brillo arriba y labio oscuro abajo; al tocarlo se hunde (sin brillo ni labio, sombreado invertido).
	local relief = options.Relief ~= false and Kit.Relief(button, { Shine = 0.62, ShineHeight = 0.5, Shadow = 0.35, ShadowHeight = 7, Inset = 2,
		InnerTransparency = 0.55, OuterTransparency = 0.25 })
	local scale = scaleOf(button)
	local function to(value, seconds)
		TweenService:Create(scale, TweenInfo.new(seconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	local raised = shade.Color
	local function press(down)
		if relief then relief.shine.Visible, relief.shadow.Visible = not down, not down end
		shade.Color = down and ColorSequence.new(Color3.fromRGB(150, 150, 150), Color3.fromRGB(215, 215, 215)) or raised
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then press(true) to(restingScale(button) * 0.92, 0.08) end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then press(false) to(restingScale(button), 0.18) end
	end)
	button.MouseEnter:Connect(function() if not options.NoHover then to(restingScale(button) * 1.04, 0.12) end end)
	button.MouseLeave:Connect(function() to(restingScale(button), 0.12) end)
	return button
end

-- Aparece con un rebote (escala 0.6 → 1) y, si se pide, se desvanece al final.
function Kit.Pop(object, from)
	local scale = scaleOf(object)
	local rest = restingScale(object)
	scale.Scale = (from or 0.6) * rest
	TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = rest }):Play()
end

function Kit.Fade(object, transparency, seconds)
	local goal = {}
	if object:IsA("TextLabel") or object:IsA("TextButton") then goal.TextTransparency = transparency end
	if object:IsA("GuiObject") and object.BackgroundTransparency < 1 then goal.BackgroundTransparency = transparency end
	local tween = TweenService:Create(object, TweenInfo.new(seconds or 0.25, Enum.EasingStyle.Quad), goal)
	tween:Play()
	return tween
end

-- Aparecer y desaparecer suave (fondo, texto y sombras con tween). Recuerda la transparencia original.
local function remember(item)
	if item:GetAttribute("KitBase") then return end
	item:SetAttribute("KitBase", true)
	if item:IsA("GuiObject") then item:SetAttribute("KitBg", item.BackgroundTransparency) end
	if item:IsA("TextLabel") or item:IsA("TextButton") then item:SetAttribute("KitText", item.TextTransparency) end
	if item:IsA("UIStroke") and item.Name ~= "ContornoTexto" then item:SetAttribute("KitStroke", item.Transparency) end
	if item:IsA("ImageLabel") or item:IsA("ImageButton") then item:SetAttribute("KitImage", item.ImageTransparency) end
end
local function fadeAll(object, hide, seconds)
	local info = TweenInfo.new(seconds or 0.22, Enum.EasingStyle.Quad, hide and Enum.EasingDirection.In or Enum.EasingDirection.Out)
	local items = object:GetDescendants()
	table.insert(items, object)
	for _, item in ipairs(items) do
		remember(item)
		if item:IsA("GuiObject") then
			TweenService:Create(item, info, { BackgroundTransparency = hide and 1 or item:GetAttribute("KitBg") }):Play()
		end
		if item:IsA("TextLabel") or item:IsA("TextButton") then
			TweenService:Create(item, info, { TextTransparency = hide and 1 or item:GetAttribute("KitText") }):Play()
		end
		if item:IsA("UIStroke") and item.Name ~= "ContornoTexto" then
			TweenService:Create(item, info, { Transparency = hide and 1 or item:GetAttribute("KitStroke") }):Play()
		end
		if item:IsA("ImageLabel") or item:IsA("ImageButton") then
			TweenService:Create(item, info, { ImageTransparency = hide and 1 or (item:GetAttribute("KitImage") or 0) }):Play()
		end
	end
end
function Kit.Show(object, seconds)
	object.Visible = true
	fadeAll(object, false, seconds)
end
function Kit.Hide(object, seconds)
	fadeAll(object, true, seconds)
end

-- Escala según la pantalla: en celular (pantallas bajas) los paneles se reducen para no tapar el juego.
function Kit.CurrentScale()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	return math.clamp(math.min(viewport.Y / UI.ReferenceHeight, viewport.X / UI.ReferenceWidth), UI.MinScale, 1)
end
-- compactBoost: cuánto más grande se ve en celular (para textos chicos que deben leerse).
local function valueFor(base, boost)
	return base < 0.8 and base * boost or base
end
restingScale = function(object)
	return scaled[object] and valueFor(Kit.CurrentScale(), scaled[object]) or 1
end
function Kit.AutoScale(object, compactBoost)
	scaled[object] = compactBoost or 1
	local scale = scaleOf(object)
	scale.Scale = valueFor(Kit.CurrentScale(), scaled[object])
	object.Destroying:Connect(function() scaled[object] = nil end)
	return scale
end
local function rescale()
	local value = Kit.CurrentScale()
	for object, multiplier in pairs(scaled) do
		local scale = object:FindFirstChild("EscalaKit")
		if scale then scale.Scale = valueFor(value, multiplier) end
	end
end
local function watchCamera()
	local camera = workspace.CurrentCamera
	if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale) end
	rescale()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()

function Kit.IsCompact()
	return Kit.CurrentScale() < 0.8
end

return Kit
