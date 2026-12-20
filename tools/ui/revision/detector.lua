-- Detector de interfaz (2026-12-19). Corre en el cliente de Play (Studio) y revisa lo que se ve en pantalla:
--   SALE      un texto, botón o ícono se sale de su contenedor (panel con piel, botón o fondo visible)
--   ENCIMA    dos textos, botones o íconos de piezas distintas se enciman
--   BARRA     algo cae sobre los botones de Roblox de arriba a la izquierda (o a menos de 6 px de ellos)
--   SEGURA    algo cae fuera de la zona segura del dispositivo (muesca o esquinas del celular)
--   CORTADO   un texto no cabe en su caja
--   TRASLUCE  un botón de abajo se alcanza a ver a través del fondo semitransparente de una pantalla completa
-- Las piezas de la piel (carpeta «Piel»: marco, halo, sombra) y los brillos decorativos no cuentan. Para marcar una
-- pieza como desborde a propósito, ponle el atributo Desborde = true.
-- Uso: lo pega tools/revisar_ui.sh delante de pantallas.lua; define revisar(etiqueta) → lista de hallazgos.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Guis de Roblox o de diagnóstico que no son del juego.
local IGNORAR_GUI = { TouchGui = true, ProximityPrompts = true, BubbleChat = true, Freecam = true, SalaSonidos = true, RevisionUI = true }
local DECOR = { "Brillo", "Energia", "Glow", "Halo", "Sombra", "Resplandor", "Radial", "Rayo", "Luz", "Destello", "Particula", "Fondo", "Neblina" }

-- Decorativo: la pieza o alguno de sus padres (hasta la gui) se llama como brillo, efecto o sombra, o lleva Desborde.
local function decorative(o)
	local p = o
	while p and p ~= pg and not p:IsA("LayerCollector") do
		if p:GetAttribute("Desborde") then return true end
		for _, word in ipairs(DECOR) do
			if p.Name:find(word) then return true end
		end
		p = p.Parent
	end
	return false
end

-- Capa de clic invisible (botón sin texto, sin fondo y sin piel): cubre su tarjeta a propósito.
local function hitArea(o)
	return o:IsA("GuiButton") and o.BackgroundTransparency >= 0.95 and not o:FindFirstChild("Piel")
		and (not (o:IsA("TextButton")) or o.Text == "") and (not o:IsA("ImageButton") or o.Image == "" or o.ImageTransparency >= 0.95)
end

local function inSkin(o)
	local p = o.Parent
	while p and p ~= pg do
		if p:IsA("Folder") and p.Name == "Piel" then return true end
		p = p.Parent
	end
	return false
end

local function shown(o)
	local p = o
	while p and p ~= pg do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("LayerCollector") and not p.Enabled then return false end
		p = p.Parent
	end
	return p == pg
end

local function screenGui(o) return o:FindFirstAncestorWhichIsA("ScreenGui") end

local function path(o)
	local t, p = {}, o
	while p and p ~= pg do table.insert(t, 1, p.Name) p = p.Parent end
	return table.concat(t, ".")
end

-- Lee el canal alfa una vez por región. La caché conserva números, nunca texturas.
local bounds = {}
local function ink(o)
	local pos,size = o.ImageRectOffset,o.ImageRectSize
	local key = o.Image.."@"..tostring(pos)..":"..tostring(size)
	if bounds[key] == nil then
		local img
		local ok,result = pcall(function()
			img = game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(o.Image))
			local dim = size.X == 0 and img.Size or size
			local w,h = dim.X,dim.Y
			local pixels = img:ReadPixelsBuffer(pos,dim)
			local x0,y0,x1,y1 = w,h,-1,-1
			for y=0,h-1 do
				for x=0,w-1 do
					if buffer.readu8(pixels,(y*w+x)*4+3)>18 then
						x0,y0,x1,y1 = math.min(x0,x), math.min(y0,y), math.max(x1,x), math.max(y1,y)
					end
				end
			end
			if x1>=0 then return {dim,Vector2.new(x0,y0),Vector2.new(x1+1,y1+1)} end
		end)
		if img then img:Destroy() end
		bounds[key] = ok and result or false
	end
	return bounds[key]
end

-- Contenedor de una pieza: el primer ancestro que se ve como caja (tiene piel, fondo visible o es botón).
local function container(o)
	local p = o.Parent
	while p and p ~= pg and not p:IsA("LayerCollector") do
		if p:IsA("GuiObject") and p.AbsoluteSize.X > 8 and p.AbsoluteSize.Y > 8 then
			if p:FindFirstChild("Piel") or (p:IsA("GuiButton") and not hitArea(p)) or (p.BackgroundTransparency < 0.9 and not p:IsA("TextLabel")) then return p end
		end
		p = p.Parent
	end
end

-- Pieza (widget) a la que pertenece: botón o panel con piel más cercano. Dos cosas del mismo widget pueden encimarse.
local function widget(o)
	local p = o
	while p and p ~= pg and not p:IsA("LayerCollector") do
		if (p:IsA("GuiButton") and not hitArea(p)) or (p:IsA("GuiObject") and p:FindFirstChild("Piel")) then return p end
		p = p.Parent
	end
	return screenGui(o)
end

-- Caja real: para textos, lo que ocupa el texto (TextBounds) según su alineación.
local function rect(o)
	local a, s = o.AbsolutePosition, o.AbsoluteSize
	if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" then
		local bb = ink(o)
		if not bb then return a,a+s,true end
		local scale = s / bb[1]
		if o.ScaleType == Enum.ScaleType.Fit or o.ScaleType == Enum.ScaleType.Crop then
			local k = (o.ScaleType == Enum.ScaleType.Fit and math.min or math.max)(scale.X,scale.Y)
			scale = Vector2.new(k,k)
		end
		local mid = a+s*.5
		local delta = (bb[2]+bb[3]-bb[1])*.5*scale
		local half = (bb[3]-bb[2])*.5*scale
		local ang = math.rad(o.AbsoluteRotation)
		local c,t = math.cos(ang),math.sin(ang)
		local ctr = mid+Vector2.new(c*delta.X-t*delta.Y,t*delta.X+c*delta.Y)
		local span = Vector2.new(math.abs(c)*half.X+math.abs(t)*half.Y,math.abs(t)*half.X+math.abs(c)*half.Y)
		return ctr-span,ctr+span
	end
	if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" then
		local tb = o.TextBounds
		local w, h = math.min(tb.X, s.X), math.min(tb.Y, s.Y)
		local x = a.X + (o.TextXAlignment == Enum.TextXAlignment.Left and 0 or o.TextXAlignment == Enum.TextXAlignment.Right and s.X - w or (s.X - w) / 2)
		local y = a.Y + (o.TextYAlignment == Enum.TextYAlignment.Top and 0 or o.TextYAlignment == Enum.TextYAlignment.Bottom and s.Y - h or (s.Y - h) / 2)
		return Vector2.new(x, y), Vector2.new(x + w, y + h)
	end
	return a, a + s
end

local function isItem(o)
	if not o:IsA("GuiObject") or inSkin(o) or decorative(o) or hitArea(o) then return false end
	if o.AbsoluteSize.X < 6 or o.AbsoluteSize.Y < 6 then return false end
	if o:IsA("TextLabel") or o:IsA("TextButton") then
		if o.Text ~= "" and o.TextTransparency < 0.9 then return true end
	end
	if o:IsA("GuiButton") then return true end
	if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency < 0.9 and o.Image ~= "" then return true end
	return false
end

-- Zona segura y botones de Roblox, en las mismas coordenadas que AbsolutePosition (y = 0 es justo debajo de la barra).
local function zones()
	local probe = Instance.new("ScreenGui")
	probe.Name, probe.IgnoreGuiInset, probe.ScreenInsets = "RevisionUI", true, Enum.ScreenInsets.DeviceSafeInsets
	local f = Instance.new("Frame")
	f.Size, f.BackgroundTransparency, f.Parent = UDim2.fromScale(1, 1), 1, probe
	probe.Parent = pg
	task.wait()
	local safeA, safeB = f.AbsolutePosition, f.AbsolutePosition + f.AbsoluteSize
	probe:Destroy()
	local inset = GuiService:GetGuiInset()
	local top = GuiService.TopbarInset
	-- Botones de Roblox: de la orilla izquierda al inicio del espacio libre de la barra, más 6 px de aire abajo.
	local barA, barB = Vector2.new(safeA.X, -inset.Y), Vector2.new(top.Min.X + 8, 6)
	return safeA, safeB, barA, barB
end

local function overlap(a1, b1, a2, b2)
	return math.min(b1.X, b2.X) - math.max(a1.X, a2.X), math.min(b1.Y, b2.Y) - math.max(a1.Y, a2.Y)
end

-- Capa de arriba: la gui más alta que tapa la pantalla (ventana con etiqueta «Ventana» o fondo casi opaco que cubre
-- casi todo). Lo que queda debajo está tapado y no se revisa como encimado, pero los botones que se alcanzan a ver a
-- través de un fondo semitransparente se avisan como TRASLUCE.
local function topGuis(vp)
	local order, alpha = nil, 0
	local function consider(g, a)
		if g and not IGNORAR_GUI[g.Name] and (not order or g.DisplayOrder > order) then order, alpha = g.DisplayOrder, a or 0 end
	end
	for _, w in ipairs(CollectionService:GetTagged("Ventana")) do
		if w:IsDescendantOf(pg) and shown(w) then consider(screenGui(w)) end
	end
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled then
			for _, f in ipairs(g:GetDescendants()) do
				if f:IsA("GuiObject") and shown(f) and f.BackgroundTransparency <= 0.6
					and f.AbsoluteSize.X >= vp.X * 0.9 and f.AbsoluteSize.Y >= vp.Y * 0.8 then consider(g, f.BackgroundTransparency) end
			end
		end
	end
	return order, alpha
end

function revisar(etiqueta)
	local vp = workspace.CurrentCamera.ViewportSize
	local safeA, safeB, barA, barB = zones()
	local minOrder, coverAlpha = topGuis(vp)
	-- Preparar en paralelo las regiones distintas para no sumar una espera de red por icono.
	local queue,queued = {},{}
	for _,o in ipairs(pg:GetDescendants()) do
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and isItem(o) and shown(o) then
			local gui=screenGui(o)
			if gui and not IGNORAR_GUI[gui.Name] and (not minOrder or gui.DisplayOrder>=minOrder) then
				local key=o.Image.."@"..tostring(o.ImageRectOffset)..":"..tostring(o.ImageRectSize)
				if bounds[key]==nil and not queued[key] then
					queued[key]=true
					table.insert(queue,o)
				end
			end
		end
	end
	local pending=math.min(3,#queue)
	for _=1,pending do
		task.spawn(function()
			while #queue>0 do ink(table.remove(queue)) end
			pending-=1
		end)
	end
	while pending>0 do task.wait() end
	local out, items, seen = {}, {}, {}
	local function add(kind, text)
		local line = kind .. "  " .. text
		if not seen[line] then seen[line] = true table.insert(out, line) end
	end
	for _, o in ipairs(pg:GetDescendants()) do
		local g = o:IsA("GuiObject") and screenGui(o)
		if g and not IGNORAR_GUI[g.Name] and minOrder and g.DisplayOrder < minOrder and coverAlpha > 0.3 and o:IsA("GuiButton")
			and not hitArea(o) and isItem(o) and shown(o) then
			add("TRASLUCE", path(o) .. "  se ve a través del fondo de " .. tostring(minOrder))
		end
		if g and not IGNORAR_GUI[g.Name] and (not minOrder or g.DisplayOrder >= minOrder) and isItem(o) and shown(o) then
			local a,b,unknown = rect(o)
			if unknown then add("SIN ALFA",o.Image) end
			local clip = o.Parent
			while clip and clip ~= pg do
				if clip:IsA("GuiObject") and clip.ClipsDescendants then
					local ca,cb = clip.AbsolutePosition,clip.AbsolutePosition+clip.AbsoluteSize
					local w,h = overlap(a,b,ca,cb)
					local scroll = clip:IsA("ScrollingFrame") and clip.ScrollingDirection
					if w>0 and h>0 then
						local dx,dy = b.X-a.X-w,b.Y-a.Y-h
						if (dx>1 and not clip:GetAttribute("CarruselHorizontal") and (not scroll or scroll==Enum.ScrollingDirection.Y or clip.CanvasPosition.X==0 and a.X<ca.X))
							or (dy>1 and (not scroll or scroll==Enum.ScrollingDirection.X or clip.CanvasPosition.Y==0 and a.Y<ca.Y)) then
							add("RECORTE",string.format("%s por %s (%.1f × %.1f px)",path(o),clip.Name,dx,dy))
						end
					end
					a,b = a:Max(ca), b:Min(cb)
				end
				clip = clip.Parent
			end
			-- Lo que está por completo fuera de la pantalla (paneles guardados con una animación) no se ve.
			local offscreen = b.X < safeA.X - 60 or a.X > vp.X + 60 or b.Y < -GuiService:GetGuiInset().Y - 60 or a.Y > vp.Y + 60
			if b.X - a.X > 3 and b.Y - a.Y > 3 and not offscreen then
				local name = path(o) .. ((o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and (" «" .. o.Text:sub(1, 24) .. "»") or "")
				if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and not o.TextFits and not o.TextScaled then add("CORTADO", name) end
				if a.X < safeA.X - 2 or a.Y < safeA.Y - 2 or b.X > safeB.X + 2 or b.Y > safeB.Y + 2 then
					add("SEGURA", string.format("%s  (%d,%d → %d,%d)", name, a.X, a.Y, b.X, b.Y))
				end
				local w, h = overlap(a, b, barA, barB)
				if w > 0 and h > 0 then add("BARRA", string.format("%s  (arriba en y=%d)", name, a.Y)) end
				local box = container(o)
				if box and not box:GetAttribute("Desborde") then
					local ca, cb = box.AbsolutePosition, box.AbsolutePosition + box.AbsoluteSize
					local tol = 3
					if a.X < ca.X - tol or a.Y < ca.Y - tol or b.X > cb.X + tol or b.Y > cb.Y + tol then
						add("SALE", string.format("%s  de  %s  (%d,%d,%d,%d px)", name, path(box), ca.X - a.X, ca.Y - a.Y, b.X - cb.X, b.Y - cb.Y))
					end
				end
				table.insert(items, { o = o, a = a, b = b, w = widget(o), name = name })
			end
		end
	end
	-- Barras de la piel (brillos de vidrio, líneas) que pasan por detrás de un texto o ícono: se ven como una raya gris.
	for _, o in ipairs(pg:GetDescendants()) do
		if o:IsA("Frame") and inSkin(o) and o.BackgroundTransparency < 0.95 and o.AbsoluteSize.Y > 0 and o.AbsoluteSize.Y < 12
			and o.AbsoluteSize.X > 20 and shown(o) then
			local g = screenGui(o)
			if g and not IGNORAR_GUI[g.Name] and (not minOrder or g.DisplayOrder >= minOrder) then
				local a, b = o.AbsolutePosition, o.AbsolutePosition + o.AbsoluteSize
				local owner = o:FindFirstAncestor("Piel") and o:FindFirstAncestor("Piel").Parent
				for _, it in ipairs(items) do
					local w, h = overlap(a, b, it.a, it.b)
					if not (owner and it.o:IsDescendantOf(owner)) then w = 0 end
					if w > 4 and h > 2 then add("ENCIMA", string.format("raya de la piel %s  detrás de  %s", path(o), it.name)) end
				end
			end
		end
	end
	for i = 1, #items do
		for j = i + 1, #items do
			local p, q = items[i], items[j]
			local sameCard = (p.o.Name=="Icono" and q.o:IsA("TextLabel")) or (q.o.Name=="Icono" and p.o:IsA("TextLabel"))
			if (p.w ~= q.w or sameCard) and not p.o:IsDescendantOf(q.o) and not q.o:IsDescendantOf(p.o)
				and (sameCard or (not p.w:IsDescendantOf(q.o) and not q.w:IsDescendantOf(p.o))) then
				local w, h = overlap(p.a, p.b, q.a, q.b)
				if w > 4 and h > 4 then add("ENCIMA", string.format("%s  ×  %s  (%dx%d)", p.name, q.name, w, h)) end
			end
		end
	end
	table.sort(out)
	return string.format("== %s  %dx%d  · %d hallazgos", etiqueta, vp.X, vp.Y, #out) .. (#out > 0 and ("\n" .. table.concat(out, "\n")) or "")
end
