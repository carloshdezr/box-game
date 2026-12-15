-- Letreros más nítidos (2026-12-13): los SurfaceGui del mapa se armaron con pocos píxeles por stud (20–40) y de
-- cerca se ven borrosos y de lejos pixeleados. En cada pantalla se sube su resolución (×2 en PC, ×1.5 en celular,
-- sin pasar de 64) y se escalan igual todas las medidas en píxeles (tamaños, posiciones, bordes, textos, esquinas,
-- rellenos y rejillas), así el dibujo queda idéntico pero con más detalle. Solo visual y local.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local TARGET = 48 -- píxeles por stud buscados
local MAX = 64
local mobile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
local LIMIT = mobile and 1.5 or 2

local done = setmetatable({}, { __mode = "k" })

local function udim(u, k) return UDim.new(u.Scale, u.Offset * k) end
local function udim2(u, k) return UDim2.new(u.X.Scale, u.X.Offset * k, u.Y.Scale, u.Y.Offset * k) end

local function rescale(object, k)
	if object:IsA("GuiObject") then
		object.Size, object.Position = udim2(object.Size, k), udim2(object.Position, k)
		if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
			if not object.TextScaled then object.TextSize = math.min(100, object.TextSize * k) end
		end
		if object:IsA("ImageLabel") and object.ScaleType == Enum.ScaleType.Slice then object.SliceScale *= k end
		if object:IsA("ScrollingFrame") then object.CanvasSize = udim2(object.CanvasSize, k) end
	elseif object:IsA("UIStroke") then
		object.Thickness *= k
	elseif object:IsA("UICorner") then
		object.CornerRadius = udim(object.CornerRadius, k)
	elseif object:IsA("UIPadding") then
		object.PaddingTop, object.PaddingBottom = udim(object.PaddingTop, k), udim(object.PaddingBottom, k)
		object.PaddingLeft, object.PaddingRight = udim(object.PaddingLeft, k), udim(object.PaddingRight, k)
	elseif object:IsA("UIListLayout") then
		object.Padding = udim(object.Padding, k)
	elseif object:IsA("UIGridLayout") then
		object.CellSize, object.CellPadding = udim2(object.CellSize, k), udim2(object.CellPadding, k)
	elseif object:IsA("UITextSizeConstraint") then
		object.MaxTextSize, object.MinTextSize = math.min(100, object.MaxTextSize * k), object.MinTextSize * k
	elseif object:IsA("UISizeConstraint") then
		object.MaxSize, object.MinSize = object.MaxSize * k, object.MinSize * k
	end
end

local function sharpen(gui)
	if done[gui] or not gui:IsA("SurfaceGui") or gui.SizingMode ~= Enum.SurfaceGuiSizingMode.PixelsPerStud then return end
	done[gui] = true
	local pps = gui.PixelsPerStud
	-- Las franjas de sombra y juntas (3–6 px/stud) son degradados lisos: no ganan nada.
	if pps < 10 or pps >= TARGET then return end
	local k = math.min(LIMIT, TARGET / pps, MAX / pps)
	if k <= 1.05 then return end
	gui.PixelsPerStud = pps * k
	for _, d in ipairs(gui:GetDescendants()) do rescale(d, k) end
	-- Lo que se agregue después (marcadores, números que cambian) también se escala.
	gui.DescendantAdded:Connect(function(d) task.defer(rescale, d, k) end)
end

-- Espera a que el mapa termine de armarse antes de la primera pasada.
task.wait(3)
for _, d in ipairs(workspace:GetDescendants()) do sharpen(d) end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("SurfaceGui") then task.delay(0.5, sharpen, d) end
end)
