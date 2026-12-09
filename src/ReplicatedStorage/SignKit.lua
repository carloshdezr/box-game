-- Letreros 3D estilo juegos populares (2026-12-09): placa redonda del color del stat con degradado y borde
-- blanco, medallón circular con un ícono grande a la izquierda y letra gruesa con contorno. La pieza que los
-- lleva es invisible, así que lo que se ve es la forma de la placa (no una caja negra).
-- Solo visual. Lo usan GymService (estaciones y letreros), FightService (rings) y LeaderboardService (Top 10).
local Sign = {}

local Ink = Color3.fromRGB(16, 18, 32)
local White = Color3.new(1, 1, 1)

local function corner(object, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = radius or UDim.new(1, 0), object
end
local function stroke(object, color, thickness, transparency, contextual)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency = color, thickness, transparency or 0
	s.ApplyStrokeMode = contextual and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
	s.Parent = object
	return s
end
local function shade(object, color)
	object.BackgroundColor3 = White
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(color:Lerp(White, 0.22), color:Lerp(Color3.new(0, 0, 0), 0.18))
	g.Rotation, g.Parent = 90, object
end
local function text(parent, name, value, color, outline)
	local l = Instance.new("TextLabel")
	l.Name, l.BackgroundTransparency, l.Text = name, 1, value or ""
	l.Font, l.TextScaled, l.TextColor3 = Enum.Font.FredokaOne, true, color or White
	l.Parent = parent
	stroke(l, Ink, outline, 0, true)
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

-- Placa con medallón. options: Color, Icon, Title, Detail, Height (alto del lienzo en píxeles, para los grosores).
-- Devuelve { Title, Detail, Plate, Medal }.
function Sign.Plate(surface, options)
	local color = options.Color or Color3.fromRGB(255, 203, 87)
	local h = options.Height or 100
	local medalSize = options.Icon and h or 0
	local plate = Instance.new("Frame")
	plate.Name, plate.BorderSizePixel = "Placa", 0
	plate.AnchorPoint, plate.Position = Vector2.new(1, 0.5), UDim2.new(1, -math.floor(h * 0.04), 0.5, 0)
	plate.Size = UDim2.new(1, -math.floor(medalSize * 0.5 + h * 0.08), 0.8, 0)
	plate.Parent = surface
	shade(plate, color)
	corner(plate)
	stroke(plate, White, math.max(2, math.floor(h * 0.06)), 0.05)
	-- Brillo de caricatura en la mitad de arriba.
	local shine = Instance.new("Frame")
	shine.Name, shine.BorderSizePixel, shine.BackgroundColor3 = "Brillo", 0, White
	shine.BackgroundTransparency, shine.Position, shine.Size = 0.82, UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.92, 0.36)
	shine.Parent = plate
	corner(shine)
	local left = math.floor(medalSize * 0.55)
	local outline = math.max(2, math.floor(h * 0.05))
	local title = text(plate, "Titulo", options.Title, White, outline)
	local detail
	if options.Detail ~= nil then
		title.Position, title.Size = UDim2.new(0, left, 0.08, 0), UDim2.new(1, -left - h * 0.22, 0.5, 0)
		detail = text(plate, "Detalle", options.Detail, options.DetailColor or Color3.fromRGB(255, 240, 190), math.max(1, math.floor(outline * 0.8)))
		detail.Position, detail.Size = UDim2.new(0, left, 0.58, 0), UDim2.new(1, -left - h * 0.22, 0.32, 0)
	else
		title.Position, title.Size = UDim2.new(0, left, 0.14, 0), UDim2.new(1, -left - h * 0.22, 0.72, 0)
	end
	local medal
	if options.Icon then
		medal = Instance.new("TextLabel")
		medal.Name, medal.BorderSizePixel = "Medallon", 0
		medal.AnchorPoint, medal.Position, medal.Size = Vector2.new(0, 0.5), UDim2.new(0, 0, 0.5, 0), UDim2.fromOffset(medalSize, medalSize)
		medal.Text, medal.Font, medal.TextScaled, medal.TextColor3 = options.Icon, Enum.Font.FredokaOne, true, White
		medal.ZIndex = 3
		medal.Parent = surface
		shade(medal, color:Lerp(Color3.new(0, 0, 0), 0.12))
		corner(medal)
		stroke(medal, White, math.max(3, math.floor(h * 0.08)), 0)
		local pad = Instance.new("UIPadding")
		local p = UDim.new(0, math.floor(h * 0.17))
		pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = p, p, p, p
		pad.Parent = medal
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
