-- Kit de la interfaz (2026-12-15): todo se arma con las piezas de las maquetas aprobadas (docs/maquetas-ui): marcos
-- y botones biselados de metal, barras inclinadas con segmentos, círculos e íconos. Solo visual: no decide nada del juego.
--   Kit.Sprite(padre, "Moneda", tamaño, props)   ícono o pieza suelta
--   Kit.Skin(objeto, "MarcoMitico", {Cut, Glow}) marco biselado detrás del objeto (se estira sin deformarse)
--   Kit.Panel / Kit.Button / Kit.Bar             marco, botón y barra con su comportamiento
--   Kit.Adapt(objeto, fn)                        fn(celular, unidad): medidas de la maqueta de PC (1600×900) o celular (874×402)
--   Kit.Window(gui, nombre, título)              ventana a pantalla completa con las medidas de la maqueta
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local Config = script.Parent:WaitForChild("Config")
local Theme = require(Config:WaitForChild("Theme"))
local Assets = require(Config:WaitForChild("UIAssets"))
local Sprites = require(Config:WaitForChild("UISprites"))
local Audio = require(script.Parent.PresentationAudio)
local UI = Theme.UI
local White = Color3.new(1, 1, 1)
local rgb = Color3.fromRGB

local Kit = { Colors = UI, TitleFont = UI.TitleFont, BodyFont = UI.BodyFont }
-- Color vivo de cada pieza (para brillos y letras).
Kit.Tone = {
	Comun = rgb(227, 233, 243), Raro = rgb(95, 182, 255), Epico = rgb(213, 139, 255), Legendario = rgb(255, 203, 69), Mitico = rgb(255, 106, 102),
	Oro = rgb(255, 214, 107), Acero = rgb(170, 182, 204), Verde = rgb(47, 192, 74), Azul = rgb(45, 123, 255), Rojo = rgb(242, 54, 69),
	Naranja = rgb(255, 138, 31), Morado = rgb(122, 77, 255),
}
local GlowTone = { Comun = rgb(154, 166, 184), Raro = rgb(31, 134, 255), Epico = rgb(160, 43, 255), Legendario = rgb(255, 179, 31),
	Mitico = rgb(255, 43, 60), Oro = rgb(217, 160, 50), Acero = rgb(85, 97, 122) }
local function toneOf(skin)
	local name = skin:gsub("^Marco", ""):gsub("^Boton", ""):gsub("^Vidrio", ""):gsub("^Circulo", "")
	return GlowTone[name] or Kit.Tone[name] or White
end

function Kit.Asset(name)
	local id = Assets[name]
	return id and id ~= 0 and "rbxassetid://" .. tostring(id) or nil
end
task.spawn(function()
	local list = {}
	for _, id in pairs(Assets) do
		local image = Instance.new("ImageLabel")
		image.Image = "rbxassetid://" .. id
		table.insert(list, image)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, list)
end)

---------------------------------------------------------------- piezas
local function toSize(size) return typeof(size) == "UDim2" and size or UDim2.fromOffset(size or 32, size or 32) end
local art = require(script.Parent.Config.TiendaArte)
local renders = {
	CajaClub = art.Cajas.campeon,
	Corona = art.Temporada.Corona, Moneda = art.Temporada.Monedas[1], StatDefensa = art.Temporada.Escudo,
	StatFuerza = art.Guantes.basicos, Esquiva = art.Temporada.Misiones.esquiva, CoronaRoja = art.Temporada.Corona, RingTorneo = art.Temporada.Misiones.pelea,
	Medalla1 = art.HUD.Trofeo, Medalla2 = art.HUD.Trofeo, Medalla3 = art.HUD.Trofeo,
	Engrane = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png",
}
local slots = {}
for i, key in ipairs({"Medalla1","Medalla2","Medalla3","Engrane","Palomita","Equis","Candado","Flecha",
	"Mas","Menos","Doble","StatVelocidad","Estrella","StatStamina","Toca","Pesado"}) do slots[key] = i-1 end
Kit.HasBadges = art.Insignias ~= ""
local function useSprite(image, name)
	if name=="MonedaClub" then
		image.Image=art.Club
		image.ImageRectOffset,image.ImageRectSize=Vector2.new(240,656),Vector2.new(181,187)
		return
	end
	if name=="ParClub" or name=="CinturonClub" then
		image.Image=art.MedallasClub
		image.ImageRectOffset=Vector2.new(name=="ParClub" and 0 or 384,0)
		image.ImageRectSize=Vector2.new(384,384)
		return
	end
	local slot = slots[name]
	if slot and Kit.HasBadges then
		image.Image = art.Insignias
		image.ImageRectOffset, image.ImageRectSize = Vector2.new(slot%4*256, math.floor(slot/4)*256), Vector2.new(256,256)
		return
	end
	local render = renders[name] or art.HUD[name]
	if render and render ~= "" then
		image.Image, image.ImageRectOffset, image.ImageRectSize = render, Vector2.zero, Vector2.zero
		return
	end
	local s = Sprites[name]
	if s then
		image.Image, image.ImageRectOffset, image.ImageRectSize = Kit.Asset(s[1]), Vector2.new(s[2], s[3]), Vector2.new(s[4], s[5])
	else
		image.Image, image.ImageRectOffset, image.ImageRectSize = Kit.Asset(name) or "", Vector2.zero, Vector2.zero
	end
end
Kit.SetSprite = useSprite
function Kit.Sprite(parent, name, size, props)
	local image = Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency, image.ScaleType = name, 1, Enum.ScaleType.Fit
	image.Size = toSize(size)
	useSprite(image, name)
	for key, value in pairs(props or {}) do image[key] = value end
	image.Parent = parent
	return image
end
Kit.Image = Kit.Sprite
Kit.Icon = function(parent, name, _, size, props) return Kit.Sprite(parent, name, size, props) end

-- Las piezas van en una carpeta: los UIListLayout y UIPadding del objeto no las mueven.
local function skinFolder(object)
	local folder = object:FindFirstChild("Piel")
	if folder then folder:ClearAllChildren() return folder end
	folder = Instance.new("Folder")
	folder.Name = "Piel"
	-- El texto propio de un botón o letrero queda encima de su piel (ZIndexBehavior Global).
	if (object:IsA("TextLabel") or object:IsA("TextButton")) and not object:GetAttribute("PielZ") then
		object:SetAttribute("PielZ", object.ZIndex)
		object.ZIndex += 1
	end
	folder.Parent = object
	return folder
end
local function slice(folder, name, z, cut, margin, center)
	local s = cut / 48 -- el bisel mide 48 px en la hoja
	local image = Kit.Sprite(folder, name, UDim2.new(1, margin * 2 * s, 1, margin * 2 * s), { Position = UDim2.fromOffset(-margin * s, -margin * s),
		ScaleType = Enum.ScaleType.Slice, SliceCenter = center, SliceScale = s, ZIndex = z })
	return image
end
-- options: Cut (bisel en px), Glow (0–1), GlowColor, Transparency
-- Roblox puede resolver un atlas durante el montaje de una ventana.
-- La comprobación diferida cubre ese caso además de la señal de carga.
function Kit.UntilLoaded(image, fallback)
 local function check()
  if image.IsLoaded and fallback.Parent then fallback:Destroy() end
 end
 image:GetPropertyChangedSignal("IsLoaded"):Connect(check)
 task.defer(check)
 task.delay(.4,check)
end
local function baseSkin(folder,image,name,cut,z,alpha)
 local round=name:find("^Circulo")
 local bright=round or name:find("^Boton")
 local edge=round and UDim.new(.5,0) or UDim.new(0,cut)
 local tone=toneOf(name)
 local shadow=Instance.new("Frame")
 shadow.Name,shadow.Size,shadow.Position="SombraExterior",UDim2.new(1,2,1,2),UDim2.fromOffset(-1,3)
 shadow.ZIndex,shadow.BorderSizePixel,shadow.BackgroundColor3,shadow.BackgroundTransparency=z,0,rgb(3,6,14),.42
 shadow.Parent=folder
 shadow.ZIndex=math.max(0,z-1)
 Kit.Corner(shadow,edge)
 if image.IsLoaded then return end
 local base=Instance.new("Frame")
 base.Name,base.Size,base.ZIndex="Respaldo",UDim2.fromScale(1,1),z
 base.BackgroundTransparency=alpha or .035
 base.BorderSizePixel,base.Parent=0,folder
 Kit.Corner(base,edge)
 Kit.Stroke(base,bright and tone:Lerp(White,.38) or tone,1.4,.13)
 -- 2026-12-21: las tarjetas de rareza (MarcoRaro, MarcoEpico…) esperan con su color y no casi negras.
 local rarity=name:find("^Marco") and name~="MarcoAcero" and name~="MarcoComun"
 local color=(bright or rarity) and tone or rgb(26,34,52)
 local lit=bright or rarity
 Kit.Gradient(base,color:Lerp(White,lit and .22 or .015),color:Lerp(rgb(6,8,18),lit and .48 or .7),90)
 Kit.UntilLoaded(image,base)
end
-- Se declara antes de Skin para que los cambios de pestaña usen la misma imagen.
local clubPiece
function Kit.Skin(object, name, options)
	options = options or {}
	local folder = skinFolder(object)
	local z = object:GetAttribute("PielZ") or object.ZIndex
	object.BackgroundTransparency, object.BorderSizePixel = 1, 0
	object:SetAttribute("PielNombre", name)
	if clubPiece(folder,object,name,z,options) then return folder end
	if name:find("^Circulo") then
		local image = Kit.Sprite(folder, name, UDim2.fromScale(1.287, 1.287), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = z })
		image.Name = "Marco"
		baseSkin(folder,image,name,0,z)
		return folder
	end
	local height = object.Size.Y.Offset
	local cut = options.Cut or math.clamp(height > 0 and height * 0.22 or 16, 7, 24)
	if options.Glow and options.Glow > 0 then
		local halo = slice(folder, "Halo", z, cut, 52, Rect.new(110, 110, 170, 170))
		halo.Name, halo.ImageColor3, halo.ImageTransparency = "Halo", options.GlowColor or toneOf(name), 1 - 0.8 * options.Glow
	end
	local image = slice(folder, name, z, cut, 20, Rect.new(79, 79, 85, 161))
	image.Name, image.ImageTransparency = "Marco", options.Transparency or 0
	baseSkin(folder,image,name,cut,z,options.Transparency)
	if name:find("^Marco") then -- las tarjetas se apagan hacia abajo, para que el nombre se lea
		local shade = Instance.new("Frame")
		shade.Name, shade.BackgroundColor3, shade.BorderSizePixel, shade.ZIndex = "Sombra", Color3.fromRGB(5, 7, 11), 0, z
		local edge = cut > 12 and 4 or 2
		shade.Position, shade.Size, shade.Parent = UDim2.fromOffset(edge, edge), UDim2.new(1, -edge * 2, 1, -edge * 2), folder
		Kit.Corner(shade, UDim.new(0, cut * 1.6))
		Kit.Fog(shade)
	end
	return folder
end
function Kit.Fog(frame)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(0.65, 0.4), NumberSequenceKeypoint.new(1, 0.14) })
	gradient.Parent = frame
end
-- Cambia la pieza de un objeto que ya tiene piel (pestañas, botones que cambian de estado).
function Kit.SetSkin(object, name, glow)
	if object:GetAttribute("PielNombre") ~= name then
		object:SetAttribute("PielNombre", name)
		if not clubPiece(object.Piel,object,name,object:GetAttribute("PielZ") or object.ZIndex,{}) then
			useSprite(object.Piel.Marco, name)
		end
		local base=object.Piel:FindFirstChild("Respaldo")
		if base then
			local color=name:find("^Boton") and toneOf(name) or rgb(27,38,55)
			Kit.Stroke(base,toneOf(name),1.4,.12)
			Kit.Gradient(base,color:Lerp(White,.13),color:Lerp(rgb(6,8,18),.48),90)
		end
	end
	local halo = object.Piel:FindFirstChild("Halo")
	if halo then halo.ImageColor3, halo.ImageTransparency = toneOf(name), 1 - 0.8 * (glow or 0) end
end

---------------------------------------------------------------- ayudas sueltas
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
	local stroke = object:FindFirstChild("Borde") or Instance.new("UIStroke")
	stroke.Name, stroke.Parent = "Borde", object
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color, stroke.Thickness, stroke.Transparency = color or UI.Gold, thickness or 2, transparency or 0
	return stroke
end
function Kit.Gradient(object, top, bottom, rotation)
	local gradient = ensure(object, "UIGradient")
	gradient.Color, gradient.Rotation = ColorSequence.new(top, bottom), rotation or 90
	object.BackgroundColor3 = White
	return gradient
end
-- Contorno del texto (no del marco). Sigue al texto cuando se desvanece.
function Kit.TextStroke(label, color, thickness)
	local holder = label:FindFirstChild("ContornoTexto")
	if not holder then
		holder = Instance.new("UIStroke")
		holder.Name, holder.ApplyStrokeMode, holder.Parent = "ContornoTexto", Enum.ApplyStrokeMode.Contextual, label
	end
	holder.Color, holder.Thickness = color or UI.Ink, thickness or 2
	label.TextStrokeTransparency = 1
	if not label:GetAttribute("ContornoLigado") then
		label:SetAttribute("ContornoLigado", true)
		local function follow() holder.Transparency = label.TextTransparency end
		label:GetPropertyChangedSignal("TextTransparency"):Connect(follow)
		follow()
	end
	return holder
end
function Kit.Title(label, size, color)
	label.Font = UI.TitleFont
	if size then label.TextSize = size end
	label.TextColor3 = color or label.TextColor3
	Kit.TextStroke(label, UI.Ink, size and math.clamp(size / 11, 1.2, 4) or 2)
	return label
end
function Kit.Body(label, size)
	label.Font = UI.BodyFont
	if size then label.TextSize = size end
	return label
end
-- Letrero con contorno en una línea: Kit.Text(padre, texto, tamaño, color, props).
function Kit.Text(parent, text, size, color, props)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Text, label.Name = 1, text or "", "Texto"
	label.Size = UDim2.fromScale(1, 1)
	Kit.Title(label, size, color or White)
	for key, value in pairs(props or {}) do label[key] = value end
	label.Parent = parent
	return label
end
-- Tamaño de un aviso según su texto (con el ancho máximo dado).
function Kit.FitText(label, maxWidth, padX, padY)
	local bounds = TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(maxWidth, 1000))
	label.TextWrapped = true
	label.Size = UDim2.fromOffset(bounds.X + (padX or 24) * 2 + 4, bounds.Y + (padY or 12) * 2)
end
function Kit.Upper(text)
	text = string.upper(text)
	for low, high in pairs({ ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ" }) do text = text:gsub(low, high) end
	return text
end
function Kit.Number(n)
	return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
function Kit.IconBubble(parent, icon, _, size)
	return Kit.Sprite(parent, Sprites[icon] and icon or Assets[icon] and icon or "StatFuerza", size, { Name = "Icono" })
end

---------------------------------------------------------------- panel y botón
-- options: Skin, StrokeColor (elige el vidrio más parecido), Cut, Glow
function Kit.Panel(frame, options)
	options = options or {}
	local skin = options.Skin
	if not skin then
		local c = options.StrokeColor
		local h, s = 0.12, 1
		if c then h, s = c:ToHSV() end
		skin = s < 0.25 and "VidrioAcero" or (h > 0.5 and h < 0.72) and "VidrioAzul" or (h < 0.04 or h > 0.92) and "VidrioRojo" or "VidrioOro"
	end
	Kit.Skin(frame, skin, options)
	return frame
end

local function buttonSkin(color)
	local h, s, v = color:ToHSV()
	if s < 0.3 or v < 0.35 then return "Acero" end
	if h < 0.03 or h > 0.93 then return "Rojo" end
	if h < 0.105 then return "Naranja" end
	if h < 0.18 then return "Oro" end
	if h < 0.47 then return "Verde" end
	if h < 0.68 then return "Azul" end
	return "Morado"
end
local restingScale
local scaled = {}
local function scaleOf(object)
	local scale = object:FindFirstChild("EscalaKit")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name, scale.Parent = "EscalaKit", object
	end
	return scale
end
-- Botón de metal. color = Color3 (se elige la pieza más parecida) o nombre ("Rojo"). options: Round (círculo), Cut, Glow, NoHover, TextStroke
function Kit.Button(button, color, options)
	options = options or {}
	local tone = type(color) == "string" and color or buttonSkin(color)
	button.AutoButtonColor, button.Selectable = false, true
	if not button:GetAttribute("AudioKit") then
		button:SetAttribute("AudioKit", true)
		button.Activated:Connect(function() Audio.Play("UI") end)
	end
	local size = button.Size
	local round = options.Round and size.X.Scale == 0 and math.abs(size.X.Offset - size.Y.Offset) < 2
	Kit.Skin(button, (round and "Circulo" or "Boton") .. tone, options)
	button.Font, button.TextColor3 = UI.TitleFont, options.TextColor or White
	Kit.TextStroke(button, UI.Ink, options.TextStroke or math.clamp(button.TextSize / 10, 1.2, 3))
	local scale = scaleOf(button)
	local function to(value, seconds)
		local ease=value<restingScale(button) and Enum.EasingStyle.Quad or Enum.EasingStyle.Back
		TweenService:Create(scale, TweenInfo.new(seconds, ease, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	local function press(down)
		if down and button:GetAttribute("Apagado") then return end
		local skin = button.Piel:FindFirstChild("Marco")
		if skin then skin.ImageColor3 = down and rgb(185, 185, 185) or button:GetAttribute("Apagado") and rgb(120, 124, 135) or White end
		to(restingScale(button) * (down and 0.925 or 1), down and 0.055 or 0.19)
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then press(true) end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then press(false) end
	end)
	button.MouseEnter:Connect(function() if not options.NoHover then to(restingScale(button) * 1.04, 0.12) end end)
	button.MouseLeave:Connect(function() press(false) end)
	return button
end
-- Botón apagado (no disponible): metal oscuro y letra gris.
function Kit.Disable(button, off)
	button:SetAttribute("Apagado", off or nil)
	button.Piel.Marco.ImageColor3 = off and rgb(120, 124, 135) or White
	button.TextColor3 = off and rgb(190, 196, 208) or White
end

---------------------------------------------------------------- barras inclinadas
local SLANT = 0.55 -- inclinación: ancho de la punta respecto al alto
local BarCenter = Rect.new(46, 35, 198, 37)
-- Barra inclinada. options: Flip (se vacía hacia la derecha), Segments, Trail. El alto debe ir en píxeles.
function Kit.Bar(back, fill, color, options)
	options = options or {}
	local h = back.Size.Y.Offset
	local side = options.Flip and "I" or ""
	local s, cap = h / 48, SLANT * h
	back.BorderSizePixel, back.BackgroundTransparency, back.ClipsDescendants = 0, 1, false
	local z = back.ZIndex
	local function piece(parent, name, layer)
		return Kit.Sprite(parent, name .. side, UDim2.new(1, 12 * 2 * s, 1, 12 * 2 * s), { Position = UDim2.fromOffset(-12 * s, -12 * s),
			ScaleType = Enum.ScaleType.Slice, SliceCenter = BarCenter, SliceScale = s, ZIndex = z + layer })
	end
	local track=piece(back, "BarraFondo", 0)
	local function fallback(parent,image,color)
		if image.IsLoaded then return end
		local f=Instance.new("Frame")
		f.Size,f.BackgroundColor3,f.BorderSizePixel,f.ZIndex,f.Parent=UDim2.fromScale(1,1),color,0,parent.ZIndex,parent
		Kit.Corner(f,UDim.new(.22,0))
		Kit.UntilLoaded(image,f)
		return f
	end
	local rail=fallback(back,track,rgb(6,10,20))
	if rail then Kit.Stroke(rail,rgb(183,193,215),1,.27) end
	local function lane(frame, layer)
		frame.BorderSizePixel, frame.BackgroundTransparency, frame.ZIndex = 0, 1, z + layer
		frame.AnchorPoint = Vector2.new(options.Flip and 1 or 0, 0)
		frame.Position = UDim2.fromScale(options.Flip and 1 or 0, 0)
		frame.Parent = back
	end
	local bar = { back = back, fill = fill, cap = cap, value = -1 }
	if options.Trail then
		bar.trail = Instance.new("Frame")
		bar.trail.Name = "Estela"
		lane(bar.trail, 1)
		local trace=piece(bar.trail, "BarraRelleno", 1)
		trace.ImageColor3 = UI.Trail
		fallback(bar.trail,trace,UI.Trail)
	end
	lane(fill, 2)
	bar.paint = piece(fill, "BarraRelleno", 2)
	bar.base=fallback(fill,bar.paint,color)
	piece(fill, "BarraBrillo", 2)
	local n = options.Segments or 10
	for i = 1, n - 1 do
		local stripe=Kit.Sprite(back, "BarraRaya" .. side, UDim2.fromOffset(cap + h / 6, h), { Name = "Raya", AnchorPoint = Vector2.new(0.5, 0), ScaleType = Enum.ScaleType.Stretch,
			Position = UDim2.new(i / n, cap * (0.5 - i / n), 0, 0), ZIndex = z + 3 })
		if rail then
			local slash=Instance.new("Frame")
			slash.Size,slash.Position,slash.Rotation=UDim2.new(0,1,1,0),stripe.Position,options.Flip and 18 or -18
			slash.Parent,slash.BackgroundColor3,slash.BorderSizePixel,slash.ZIndex=back,UI.Ink,0,z+3
			Kit.UntilLoaded(stripe,slash)
		end
	end
	piece(back, "BarraMarco", 3)
	Kit.SetBarColor(bar, color)
	return bar
end
function Kit.SetBarColor(bar, color)
	if bar.color == color then return end
	bar.color = color
	if bar.base and bar.base.Parent then Kit.Gradient(bar.base,color:Lerp(White,.38),color:Lerp(UI.Ink,.32),90) end
	-- La pieza es gris: arriba queda el color aclarado y abajo se oscurece sola.
	bar.paint.ImageColor3 = color:Lerp(White, 0.06)
end
-- Mueve la barra con suavidad. La estela espera un poco y luego alcanza al relleno.
function Kit.SetBar(bar, fraction)
	fraction = math.clamp(fraction or 0, 0, 1)
	if math.abs(fraction - bar.value) < 0.001 then return end
	local first, dropping = bar.value < 0, fraction < bar.value
	bar.value = fraction
	local size = UDim2.new(fraction, bar.cap * (1 - fraction), 1, 0)
	bar.fill.Visible = fraction > 0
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

---------------------------------------------------------------- aparecer, rebotar, desvanecer
function Kit.Pop(object, from)
	local scale, rest = scaleOf(object), restingScale(object)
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
-- Recuerda la transparencia original de cada pieza para volver a ella.
local FADES = { { "GuiObject", "BackgroundTransparency" }, { "TextLabel", "TextTransparency" }, { "TextButton", "TextTransparency" },
	{ "ImageLabel", "ImageTransparency" }, { "ImageButton", "ImageTransparency" }, { "UIStroke", "Transparency" } }
local function fadeAll(object, hide, seconds)
	local info = TweenInfo.new(seconds or 0.22, Enum.EasingStyle.Quad, hide and Enum.EasingDirection.In or Enum.EasingDirection.Out)
	local items = object:GetDescendants()
	table.insert(items, object)
	for _, item in ipairs(items) do
		if item.Name ~= "ContornoTexto" then
			for _, pair in ipairs(FADES) do
				local property = pair[2]
				if item:IsA(pair[1]) then
					local base = item:GetAttribute("Kit" .. property)
					if not base then
						base = item[property]
						item:SetAttribute("Kit" .. property, base)
					end
					TweenService:Create(item, info, { [property] = hide and 1 or base }):Play()
				end
			end
		end
	end
end
function Kit.Show(object, seconds)
	object.Visible = true
	fadeAll(object, false, seconds)
end
function Kit.Hide(object, seconds) fadeAll(object, true, seconds) end

---------------------------------------------------------------- pantallas: PC (1600×900) y celular (874×402)
local function viewport()
	local camera = workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(1280, 720)
	return size.X > 10 and size or Vector2.new(1280, 720)
end
function Kit.IsPhone() return viewport().Y < 560 end
Kit.IsCompact = Kit.IsPhone
-- Cuántos píxeles mide 1 px de la maqueta que toca.
function Kit.Unit()
	local v = viewport()
	if Kit.IsPhone() then return math.clamp(math.min(v.X / 874, v.Y / 402), 0.7, 1.4) end
	return math.clamp(math.min(v.X / 1600, v.Y / 900), 0.68, 1.5)
end
-- Escala de los avisos sueltos (se diseñan a 760 px de alto).
function Kit.CurrentScale()
	local v = viewport()
	return math.clamp(math.min(v.Y / UI.ReferenceHeight, v.X / UI.ReferenceWidth), UI.MinScale, 1)
end
restingScale = function(object) return scaled[object] and scaled[object]() or 1 end
local adapts = {}
local function refresh()
	for object, value in pairs(scaled) do scaleOf(object).Scale = value() end
	for object, fn in pairs(adapts) do fn(Kit.IsPhone(), Kit.Unit()) end
end
local function register(object, value)
	scaled[object] = value
	scaleOf(object).Scale = value()
	object.Destroying:Connect(function() scaled[object], adapts[object] = nil, nil end)
end
-- boost: cuánto más grande se ve en celular (para textos chicos que deben leerse).
function Kit.AutoScale(object, boost)
	register(object, function()
		local base = Kit.CurrentScale()
		return base < 0.8 and base * (boost or 1) or base
	end)
end
-- Igual que AutoScale, pero sin pasarse de la pantalla: el objeto (w × h de maqueta) cabe con margen libre
-- alrededor (celular en vertical). 2026-12-28, zona de espectadores.
function Kit.FitScale(object, w, h, boost, marginX, marginY)
	register(object, function()
		local base = Kit.CurrentScale()
		base = base < 0.8 and base * (boost or 1) or base
		local v = viewport()
		return math.min(base, (v.X - (marginX or 24)) / w, (v.Y - (marginY or 24)) / h)
	end)
end
-- El objeto mide lo de la maqueta; fn(celular, unidad) pone su posición y tamaño al empezar y cuando cambia la pantalla.
-- phoneFactor: en celular, cuánto mide respecto a la maqueta de PC. Las posiciones sueltas van multiplicadas por la unidad; los tamaños no (los escala el kit).
function Kit.Adapt(object, fn, phoneFactor, desktopFactor)
	adapts[object] = fn
	fn(Kit.IsPhone(), Kit.Unit())
	register(object, function() return Kit.Unit() * (Kit.IsPhone() and phoneFactor or desktopFactor or 1) end)
end
local function watchCamera()
	local camera = workspace.CurrentCamera
	if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh) end
	refresh()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()

---------------------------------------------------------------- monedas y ventanas
-- Club de campeones. Regiones en píxeles de la hoja original de 1254.
local regions = {
	Interior={116,151,300,468}, Cuero={8,10,501,749}, Medalla={5,766,285,296}, Moneda={294,803,222,229},
	Placa={2,1071,1250,160}, Morado={519,10,724,206}, Naranja={519,219,724,206},
	Verde={519,429,724,205}, Azul={519,637,724,204}, Rojo={519,845,724,205},
}
local clubFont = Font.new(Font.fromEnum(Enum.Font.MontserratBlack).Family,Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
function Kit.ClubText(parent, label, size, position, dimensions, color, align)
	local t = Kit.Text(parent,label,size,color or White,{Position=position, Size=dimensions,
		FontFace=clubFont,TextScaled=true,TextXAlignment=align or Enum.TextXAlignment.Center,ZIndex=5})
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize,limit.MaxTextSize,limit.Parent = 5,math.floor(size),t
	return t
end

local function region(parent, key, pos, size, z, existing)
	local rect = regions[key]
	local image = existing or Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency = key,1
	image.Position,image.Size,image.ZIndex = pos,size,z
	local function uv(x) return math.round(x*1024/1254) end -- medidas de la plantilla, exportada a 1024
	image.ImageRectOffset=Vector2.new(uv(rect[1]),uv(rect[2]))
	image.ImageRectSize=Vector2.new(uv(rect[3]),uv(rect[4]))
	image.Image=art.Club
	image.Parent=parent
	return image
end

-- Solo imágenes aprobadas. El corte en nueve conserva los tornillos al ensanchar una ventana.
local buttonArt = {Oro="Naranja",Naranja="Naranja",Acero="Azul",Rojo="Rojo",Verde="Verde",
	Azul="Azul",Morado="Morado",Raro="Azul",Epico="Morado",Mitico="Rojo",Legendario="Naranja"}
local function leather(image, scale)
	image.ScaleType = Enum.ScaleType.Slice
	image.SliceCenter = Rect.new(92,96,315,514)
	image.SliceScale = scale
end

function Kit.Leather(object,scale)
	object.BorderSizePixel,object.BackgroundTransparency=0,1
	local image=region(skinFolder(object),"Cuero",UDim2.new(),UDim2.fromScale(1,1),math.max(0,object.ZIndex-1))
	image.Name="Marco"
	leather(image,scale)
	return image
end

clubPiece = function(folder,object,name,z,options)
	if art.Club=="" then return false end
	local button=name:match("^Boton(.+)")
	local circle=name:match("^Circulo(.+)")
	local glass=name:match("^Vidrio")
	if not (button or circle or glass or name=="MarcoOro" or name=="MarcoAcero" or name=="PlacaClub") then return false end
	local key = button and (buttonArt[button] or "Azul") or "Cuero"
	if circle then key="Medalla"
	elseif name=="PlacaClub" then key="Placa" end
	local image=region(folder,key,UDim2.new(),UDim2.fromScale(1,1),z,folder:FindFirstChild("Marco"))
	image.Name,image.ScaleType="Marco",Enum.ScaleType.Stretch
	image.ImageTransparency=options.Transparency or 0
	if key=="Cuero" then
		local h=object.Size.Y.Offset
		leather(image,math.clamp((h>0 and h or 70)/470,.095,.34))
	elseif button and object.Size.Y.Offset>0 then
		-- No estirar las puntas sobre las etiquetas de las filas y botones anchos.
		image.ScaleType=Enum.ScaleType.Slice
		image.SliceCenter=Rect.new(90,38,490,125)
		image.SliceScale=math.clamp(object.Size.Y.Offset/170,.08,.66)
	elseif circle then
		local inner=buttonArt[circle] or "Azul"
		if inner=="Naranja" then inner="Oro" end
		Kit.Sprite(folder,"Circulo"..inner,UDim2.fromScale(.975,.975),{Name="Centro",AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(.5,.5),ZIndex=z})
	end
	return true
end

function Kit.ClubSkin(object, key, pos, size)
	-- La hoja tiene esquinas y bordes transparentes. No apilar el marco genérico debajo.
	object.BackgroundTransparency, object.BorderSizePixel = 1, 0
	local folder = skinFolder(object)
	if art.Club == "" then
		local panel = key=="Cuero" or key=="Placa"
		Kit.Skin(object,panel and "VidrioOro" or "Boton"..key,{Cut=12})
	end
	return region(folder,key,pos or UDim2.new(),size or UDim2.fromScale(1,1),object:GetAttribute("PielZ") or object.ZIndex)
end

-- Medalla e icono comparten centro. El icono conserva su rectángulo de interacción.
function Kit.Medal(parent, symbol, size, props)
	local layer = props.ZIndex or 3
	local ring=region(parent,"Medalla",props.Position,toSize(size),layer-1)
	ring.AnchorPoint=props.AnchorPoint or Vector2.zero
	local icon=Kit.Sprite(ring,symbol,UDim2.fromScale(.76,.76),{Name=props.Name or symbol,
		AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=layer})
	return icon
end

-- La placa sigue al texto al ocultarse o desvanecerse. No se crea de nuevo al actualizarlo.
function Kit.Caption(label,dimensions)
	Kit.Skin(label,"PlacaClub")
	local image=label.Piel.Marco
	image.AnchorPoint,image.Position=Vector2.new(.5,.5),UDim2.fromScale(.5,.5)
	image.Size=dimensions or UDim2.fromScale(1,1)
	local function sync()
		image.Visible=label.Text~=""
		image.ImageTransparency=label.TextTransparency
	end
	label:GetPropertyChangedSignal("Text"):Connect(sync)
	label:GetPropertyChangedSignal("TextTransparency"):Connect(sync)
	sync()
end

function Kit.ClubButton(button, tone, word, symbol, left)
	if not button:GetAttribute("AudioKit") then Kit.Button(button,tone,{NoHover=true}) end
	local w,h = button.Size.X.Offset,button.Size.Y.Offset
	local diameter = math.min(h,w*.35)
	Kit.ClubSkin(button,tone,UDim2.fromOffset(left and diameter*.39 or 0,h*.066),
		UDim2.fromOffset(w-diameter*.39,h*.868))
	local x = left and 0 or w-diameter
	if art.Club=="" then
		Kit.Sprite(button.Piel,"CirculoOro",diameter*1.28,{Name="MedallaBase",AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromOffset(x+diameter*.5,h*.5),ZIndex=3})
	end
	region(button.Piel,"Medalla",UDim2.fromOffset(x,(h-diameter)/2),UDim2.fromOffset(diameter,diameter),3)
	local scale = (symbol=="ParClub" or symbol=="CinturonClub") and .87 or .8
	local icon = Kit.Sprite(button,symbol,diameter*scale,{Name="Icono",AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromOffset(x+diameter*.5,h*.5),ZIndex=4})
	local caption = Kit.ClubText(button,word,h*.46,UDim2.fromOffset(left and diameter or w*.067,h*.14),
		UDim2.fromOffset(w-diameter-w*.075,h*.72))
	return icon,caption
end

function Kit.Money(parent, k)
	local player = Players.LocalPlayer
	local pill = Instance.new("Frame")
	pill.Name, pill.Size, pill.Parent = "Monedas", UDim2.fromOffset(190*k,52*k),parent
	Kit.ClubSkin(pill,"Placa",UDim2.fromScale(.055,.1),UDim2.fromScale(.945,.8))
	region(pill.Piel,"Moneda",UDim2.fromScale(0,.02),UDim2.fromScale(.26,.96),3)
	if art.Club=="" then Kit.Sprite(pill,"Moneda",44*k,{Position=UDim2.fromOffset(3*k,4*k),ZIndex=4}) end
	local amount=Kit.ClubText(pill,Kit.Number(player:GetAttribute("Monedas") or 0),24*k,
		UDim2.fromScale(.26,.16),UDim2.fromScale(.645,.68),Kit.Tone.Oro)
	amount.Name="Cantidad"
	return pill,amount
end

-- Con una ventana abierta se esconden los botones y paneles del lobby, y el juego se ve borroso detrás.
local HUD = { "Ajustes", "StatsHUD", "MonedasHUD", "OfertasHUD", "CajasHUD", "Viajes", "Emparejamiento", "NombreZona", "Festejo", "TrainingHUD", "BoxerControls" }
local openWindows, hidden, blur = 0, {}, nil
local function windowShown(open)
	openWindows = math.max(0, openWindows + (open and 1 or -1))
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	if openWindows == 1 and open then
		hidden = {}
		for _, name in ipairs(HUD) do
			local gui = playerGui:FindFirstChild(name)
			if gui and gui.Enabled then gui.Enabled = false table.insert(hidden, gui) end
		end
		if not blur then
			blur = Instance.new("BlurEffect")
			blur.Name, blur.Parent = "DesenfoqueVentana", game:GetService("Lighting")
		end
		blur.Size, blur.Enabled = 18, true
		-- 2026-12-19: el botón de saltar y el joystick de Roblox quedaban encima de las ventanas en celular.
		pcall(function() game:GetService("GuiService").TouchControlsEnabled = false end)
	elseif openWindows == 0 then
		pcall(function() game:GetService("GuiService").TouchControlsEnabled = true end)
		for _, gui in ipairs(hidden) do gui.Enabled = true end
		hidden = {}
		if blur then blur.Enabled = false end
	end
end
-- Marca un marco a pantalla completa como ventana (oculta el HUD mientras se ve).
function Kit.WatchWindow(back)
	CollectionService:AddTag(back, "Ventana")
	local was = false
	local function check()
		if back.Visible ~= was then was = back.Visible windowShown(was) end
	end
	back:GetPropertyChangedSignal("Visible"):Connect(check)
	check()
end
-- Ventana a pantalla completa: fondo oscuro, título con líneas doradas, monedas y cerrar. build(lienzo, celular) dibuja
-- el contenido con las medidas de la maqueta; se vuelve a llamar si la pantalla cambia entre PC y celular.
function Kit.Window(gui, name, title, build)
	local back = Instance.new("Frame")
	back.Name, back.Size, back.Visible, back.Active, back.BorderSizePixel = name, UDim2.fromScale(1, 1), false, true, 0
	back.BackgroundColor3, back.BackgroundTransparency, back.Parent = rgb(3, 5, 10), 0.22, gui
	Kit.WatchWindow(back)
	local window = { Back = back }
	local function close() back.Visible = false if window.OnClose then window.OnClose() end end
	window.Close = close
	local function header(canvas, phone)
		local w, s, y = phone and 874 or 1600, phone and 24 or 50, phone and 12 or 26
		local text = Kit.Text(canvas, title, s, White, { Name = "Titulo", Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(w, s * 1.3), ZIndex = 3 })
		local store = name=="TiendaCajas"
		local badge = Instance.new("Frame")
		badge.Name, badge.AnchorPoint = "Cabecera", Vector2.new(.5,0)
		local center = store and (phone and 98 or 165) or w/2
		local width = store and (phone and 152 or 260) or s*10.5
		badge.Size,badge.Position = UDim2.fromOffset(width,s*1.6), UDim2.fromOffset(center,y-s*.13)
		badge.Parent = canvas
		Kit.ClubSkin(badge,"Placa")
		text.Position,text.Size = UDim2.fromOffset(center-width/2,y),UDim2.fromOffset(width,s*1.3)
		text.FontFace,text.ZIndex,text.TextSize = clubFont,4,math.floor(s*(store and .76 or .84))
		window.Title = text
		local money, amount = Kit.Money(canvas, phone and 0.66 or 1)
		money.Position = phone and UDim2.fromOffset(668, 10) or UDim2.fromOffset(1290, 32)
		window.Amount = amount
		local x = Instance.new("TextButton")
		x.Name, x.Text, x.Size = "Cerrar", "", phone and UDim2.fromOffset(38, 38) or UDim2.fromOffset(56, 56)
		x.Position = phone and UDim2.fromOffset(812, 9) or UDim2.fromOffset(1510, 30)
		x.Parent = canvas
		Kit.Button(x, "Rojo", { Round = true, Cut = phone and 9 or 13 })
		local closeIcon = Kit.Sprite(x, "Equis", UDim2.fromScale(0.6, 0.6), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
		local function refreshClose()
			x.Text = closeIcon.IsLoaded and "" or "×"
		end
		x.TextSize=phone and 29 or 42
		closeIcon:GetPropertyChangedSignal("IsLoaded"):Connect(refreshClose)
		refreshClose()
		x.Activated:Connect(close)
	end
	local canvas, built
	local function fit()
		local phone, v = Kit.IsPhone(), viewport()
		if built ~= phone then
			built = phone
			if canvas then scaled[canvas] = nil canvas:Destroy() end
			canvas = Instance.new("Frame")
			canvas.Name, canvas.BackgroundTransparency, canvas.AnchorPoint = "Lienzo", 1, Vector2.new(0.5, 0.5)
			canvas.Position, canvas.Size = UDim2.fromScale(0.5, 0.5), phone and UDim2.fromOffset(874, 402) or UDim2.fromOffset(1600, 900)
			Kit.Leather(canvas,phone and .28 or .47)
			canvas.Parent = back
			scaleOf(canvas)
			window.Canvas, window.Phone = canvas, phone
			header(canvas, phone)
			build(canvas, phone, window)
		end
		local value = phone and math.min(v.X / 874, v.Y / 402) or math.min(v.X / 1600, v.Y / 900)
		-- El fondo sigue a pantalla completa. El lienzo respeta la barra superior de Roblox.
		local inset = game:GetService("GuiService"):GetGuiInset()
		local top = math.max(inset.Y, game:GetService("GuiService").TopbarInset.Max.Y, 0)
		local height = phone and 402 or 900
		value = math.min(value, math.max(1, v.Y - top - 4) / height)
		canvas.Position = UDim2.new(0.5, 0, 0.5, top / 2)
		if name=="TiendaCajas" then value*=phone and .985 or .97 end
		scaled[canvas] = function() return value end
		scaleOf(canvas).Scale = value
	end
	adapts[back] = fit
	back.Destroying:Connect(function()
		adapts[back] = nil
		if canvas then scaled[canvas] = nil end
	end)
	fit()
	function window.Redraw() built = nil fit() end
	Players.LocalPlayer:GetAttributeChangedSignal("Monedas"):Connect(function()
		window.Amount.Text = Kit.Number(Players.LocalPlayer:GetAttribute("Monedas") or 0)
	end)
	function window.Open()
		fit()
		-- La ventana pudo armarse antes de que cargaran los datos: las monedas se leen al abrir.
		if window.Amount then window.Amount.Text = Kit.Number(Players.LocalPlayer:GetAttribute("Monedas") or 0) end
		back.Visible = true
		Kit.Pop(canvas, 0.96)
	end
	return window
end

return Kit
