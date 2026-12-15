-- Letreros 3D con las mismas piezas que la interfaz (2026-12-15): placa de metal biselada del color más cercano,
-- círculo con ícono a la izquierda y letra gruesa con contorno. La pieza que los lleva es invisible.
-- Solo visual. Lo usan GymService (estaciones y letreros), FightService (rings), LeaderboardService y TravelService.
local Config = script.Parent:WaitForChild("Config")
local UI = require(Config:WaitForChild("Theme")).UI
local Assets = require(Config:WaitForChild("UIAssets"))
local Sprites = require(Config:WaitForChild("UISprites"))
local Sign = {}

local Ink = Color3.fromRGB(16, 18, 32)
local White = Color3.new(1, 1, 1)
local Tones = { Rojo = Color3.fromRGB(242, 54, 69), Naranja = Color3.fromRGB(255, 138, 31), Oro = Color3.fromRGB(217, 160, 50), Verde = Color3.fromRGB(47, 192, 74),
	Azul = Color3.fromRGB(45, 123, 255), Morado = Color3.fromRGB(122, 77, 255) }
-- Pieza cuyo tono se parece más al color pedido.
local function toneName(color)
	local hue, saturation = color:ToHSV()
	if saturation < 0.15 then return "Acero" end
	local best, distance = "Acero", math.huge
	for name, tone in pairs(Tones) do
		local d = math.abs(tone:ToHSV() - hue)
		d = math.min(d, 1 - d)
		if d < distance then best, distance = name, d end
	end
	return best
end

-- Ícono o pieza de la interfaz (nombres de Config/UISprites y los íconos de stat de Config/UIAssets).
function Sign.Use(image, name)
	local s = Sprites[name]
	image.Image = "rbxassetid://" .. tostring(Assets[s and s[1] or name] or 0)
	if s then image.ImageRectOffset, image.ImageRectSize = Vector2.new(s[2], s[3]), Vector2.new(s[4], s[5]) end
end
function Sign.Sprite(parent, name, size, position, z)
	local image = Instance.new("ImageLabel")
	image.Name, image.BackgroundTransparency, image.ScaleType = name, 1, Enum.ScaleType.Fit
	image.AnchorPoint, image.Position, image.Size, image.ZIndex = Vector2.new(0.5, 0.5), position or UDim2.fromScale(0.5, 0.5), size, z or 3
	Sign.Use(image, name)
	image.Parent = parent
	return image
end
-- Marco biselado detrás de un objeto. cut = bisel en píxeles; name = pieza exacta o un color.
function Sign.Skin(object, name, cut)
	name = typeof(name) == "Color3" and "Boton" .. toneName(name) or name
	object.BackgroundTransparency = 1
	local image = object:FindFirstChild("Marco")
	if not image then
		image = Instance.new("ImageLabel")
		image.Name, image.BackgroundTransparency, image.ScaleType, image.ZIndex = "Marco", 1, Enum.ScaleType.Slice, 1
		local k = cut / 48
		image.SliceCenter, image.SliceScale = Rect.new(79, 79, 85, 161), k
		image.Position, image.Size = UDim2.fromOffset(-20 * k, -20 * k), UDim2.new(1, 40 * k, 1, 40 * k)
		image.Parent = object
	end
	Sign.Use(image, name)
	return image
end

function Sign.Text(parent, name, value, color, outline)
	local l = Instance.new("TextLabel")
	l.Name, l.BackgroundTransparency, l.Text, l.ZIndex = name, 1, value or "", 3
	l.Font, l.TextScaled, l.TextColor3 = UI.TitleFont, true, color or White
	l.Parent = parent
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.ApplyStrokeMode, s.Parent = Ink, outline, Enum.ApplyStrokeMode.Contextual, l
	return l
end

-- SurfaceGui listo en una cara de la pieza (por defecto Back = se lee desde el sur, +Z).
function Sign.Surface(part, face, pixelsPerStud)
	local surface = Instance.new("SurfaceGui")
	surface.Face = face or Enum.NormalId.Back
	surface.SizingMode, surface.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, pixelsPerStud or 50
	surface.LightInfluence, surface.Brightness = 0.3, 1.3
	surface.Parent = part
	return surface
end

-- Placa con medallón. options: Color, Icon (nombre de la pieza), Title, Detail, Height (alto del lienzo en píxeles).
-- Devuelve { Title, Detail, Plate, Medal }.
function Sign.Plate(surface, options)
	local color = options.Color or Color3.fromRGB(255, 203, 87)
	local h = options.Height or 100
	local medalSize = options.Icon and h or 0
	local plate = Instance.new("Frame")
	plate.Name, plate.BorderSizePixel = "Placa", 0
	plate.AnchorPoint, plate.Position = Vector2.new(1, 0.5), UDim2.new(1, -math.floor(h * 0.06), 0.5, 0)
	plate.Size = UDim2.new(1, -math.floor(medalSize * 0.42 + h * 0.12), 0.76, 0)
	plate.Parent = surface
	Sign.Skin(plate, color, h * 0.2)
	local left = math.floor(medalSize * 0.5 + h * 0.12)
	local outline = math.max(2, math.floor(h * 0.04))
	local title = Sign.Text(plate, "Titulo", options.Title, White, outline)
	local detail
	if options.Detail ~= nil then
		title.Position, title.Size = UDim2.new(0, left, 0.12, 0), UDim2.new(1, -left - h * 0.16, 0.42, 0)
		detail = Sign.Text(plate, "Detalle", options.Detail, options.DetailColor or Color3.fromRGB(236, 241, 252), math.max(1, math.floor(outline * 0.8)))
		detail.Position, detail.Size = UDim2.new(0, left, 0.56, 0), UDim2.new(1, -left - h * 0.16, 0.28, 0)
	else
		title.Position, title.Size = UDim2.new(0, left, 0.17, 0), UDim2.new(1, -left - h * 0.16, 0.6, 0)
	end
	local medal
	if options.Icon then
		local m = medalSize
		medal = Sign.Sprite(surface, "Circulo" .. toneName(color), UDim2.fromOffset(m * 1.22, m * 1.22), UDim2.new(0, m * 0.52, 0.5, 0), 2)
		Sign.Sprite(medal, options.Icon, UDim2.fromScale(0.52, 0.52), nil, 3)
	end
	return { Title = title, Detail = detail, Plate = plate, Medal = medal }
end

-- Pieza invisible con placa en una o dos caras. sides: "Back" (se lee desde el sur), "Front" o "Both".
function Sign.Board(part, options, sides, pixelsPerStud)
	pixelsPerStud = pixelsPerStud or 50
	part.Transparency, part.CastShadow = 1, false
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	local results = {}
	for _, face in ipairs(sides == "Both" and { "Back", "Front" } or { sides or "Back" }) do
		local surface = Sign.Surface(part, Enum.NormalId[face], pixelsPerStud)
		local copy = table.clone(options)
		copy.Height = part.Size.Y * pixelsPerStud
		table.insert(results, Sign.Plate(surface, copy))
	end
	return results
end

return Sign
