-- Tienda de cajas, contenido con probabilidades, ruleta de apertura y equipo (inventario). Solo cosméticos.
-- Diseño: maquetas aprobadas de docs/maquetas-ui (tienda e inventario, PC y celular), con las piezas de UIKit.
-- El servidor decide el premio ANTES de girar; esta ruleta solo lo muestra. Las casillas de relleno también las sortea
-- el servidor con las probabilidades reales. Las probabilidades se muestran antes de comprar.
-- Las cajas con Robux solo aparecen si PolicyService las permite (atributo CajasPagadasPermitidas).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Cosmetics = require(Config:WaitForChild("Cosmetics"))
local Combat = require(Config:WaitForChild("Combat"))
local GloveIcons = require(Config:WaitForChild("GloveIcons"))
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Figure = require(ReplicatedStorage:WaitForChild("CosmeticFigure"))
local Preview = require(ReplicatedStorage:WaitForChild("CosmeticPreview"))
local TiendaArte = require(Config:WaitForChild("TiendaArte")) -- renders de Blender de las cajas (vacío = ícono de siempre)
local TiendaUI = require(ReplicatedStorage:WaitForChild("TiendaUI")) -- pestañas OFERTAS, PASES y TEMPORADA (2026-12-18)
local Precarga = require(ReplicatedStorage:WaitForChild("PrecargaUI")) -- imágenes de tienda, pase y ruleta al entrar (2026-12-19)
task.spawn(Precarga.Iniciar)
local UI, Tone = Kit.Colors, Kit.Tone
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CrateFunction = Remotes:WaitForChild("Cajas")
local EquipEvent = Remotes:WaitForChild("Equipar")
local CrateShown = Remotes:WaitForChild("CajaAbierta")
local Center = Vector2.new(0.5, 0.5)
local White = Color3.new(1, 1, 1)

---------------------------------------------------------------- utilidades
local function screen(name, order)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset, gui.Parent = name, false, order, true, playerGui
	return gui
end
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function box(parent, x, y, w, h, props)
	local f = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, parent)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
-- Texto en una línea que se achica si no cabe.
local function text(parent, value, size, color, x, y, w, h, props)
	local l = Kit.Text(parent, value, size, color, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), TextScaled = true, ZIndex = 5 })
	new("UITextSizeConstraint", { MaxTextSize = math.max(1, math.floor(size)) }, l)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function clear(parent)
	for _, c in ipairs(parent:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
end
local function play(id, volume, pitch)
	local s = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = pitch or 1 }, SoundService)
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	task.delay(5, function() if s.Parent then s:Destroy() end end)
end
local TICK = "rbxasset://sounds/clickfast.wav"
local function pct(n)
	if n == math.floor(n) then return string.format("%d%%", n) end
	if n * 10 == math.floor(n * 10) then return string.format("%.1f%%", n) end
	return string.format("%.2f%%", n)
end
-- Inventario = «guantes|remates|festejos…» (ids separados por comas).
local function owned()
	local raw = (player:GetAttribute("Inventario") or "") .. "|"
	local set, i = {}, 0
	for part in raw:gmatch("([^|]*)|") do
		i += 1
		local info = Cosmetics.Kinds[i]
		if not info then break end
		set[info.Kind] = {}
		for id in part:gmatch("[^,]+") do set[info.Kind][id] = true end
	end
	for _, info in ipairs(Cosmetics.Kinds) do
		set[info.Kind] = set[info.Kind] or {}
		set[info.Kind][info.Default] = true
		for _, item in Cosmetics[info.Items] do if item.Free then set[info.Kind][item.Id] = true end end
	end
	return set
end
local function equippedId(kind)
	local info = Cosmetics.KindInfo[kind]
	return player:GetAttribute(info.Attr) or info.Default
end
local function rarityName(rarity) return Kit.Upper(Cosmetics.Rarities[rarity].Name) end

---------------------------------------------------------------- tarjeta de un objeto (marco y energía de su rareza)
local function energy(parent, rarity, size, position)
	if rarity == "Comun" then return end
	return Kit.Sprite(parent, "Energia" .. rarity, size, { Name = "Energia", AnchorPoint = Center, Position = position, ZIndex = 2 })
end
-- Los renders de guantes (512 px, tools/guantes/iconos_guantes.py) traen margen: el par ocupa ~70 % y va abajo del
-- centro. Se recorta a un cuadro de 390 px alrededor del par para que el guante llene su lugar sin salirse.
-- jade_t1 (rayos hasta el borde) ya viene a sangre.
local function cropGlove(label, id)
	if id ~= "jade_t1" then label.ImageRectOffset, label.ImageRectSize = Vector2.new(61, 110), Vector2.new(390, 390) end
	return label
end
local function itemIcon(parent, kind, item, x, y, w, h, options)
	local holder = box(parent, x, y, w, h)
	local dark = options.Silhouette
	-- 2026-12-20: todos los guantes con su render de Blender (el par en diagonal) y el aura de su rareza detrás, igual
	-- que en la tienda: equipo, contenido de cajas, recompensas del pase y ruleta. El aura mide lo mismo que el
	-- cuadro del ícono para no salirse de la tarjeta.
	local image = kind == "Guante" and GloveIcons[item.Id]
	if image then
		if not dark then energy(holder, item.Rarity, UDim2.fromScale(1.02, 1.02), UDim2.fromScale(0.5, 0.5)) end
		local sprite = new("ImageLabel", { Name = "Icono", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			Image = image, ScaleType = Enum.ScaleType.Fit, ZIndex = 3, ImageColor3 = dark and Color3.fromRGB(14, 16, 24) or White }, holder)
		cropGlove(sprite, item.Id)
		if not sprite.IsLoaded then
			local fallback = Preview.Create(holder, item, kind, math.min(w, h))
			fallback.AnchorPoint, fallback.Position, fallback.ZIndex = Vector2.new(.5, 0), UDim2.fromScale(.5, 0), 3
			local function loaded()
				if sprite.IsLoaded then fallback:Destroy() end
			end
			sprite:GetPropertyChangedSignal("IsLoaded"):Once(loaded)
			loaded()
		end
	elseif kind ~= "Guante" then
		local view = Figure.Create(holder, kind, item, UDim2.fromScale(1, 1), { Silhouette = dark })
		view.ZIndex = 3
	else
		local view = Preview.Create(holder, item, kind, math.min(w, h))
		view.AnchorPoint, view.Position, view.ZIndex = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), 3
		if dark then
			view.ImageColor3, view.Ambient, view.LightColor = Color3.fromRGB(131, 143, 168), Color3.fromRGB(114, 126, 164), Color3.fromRGB(120, 125, 142)
		end
	end
	return holder
end
local function itemCard(parent, kind, item, w, h, options)
	options = options or {}
	local card = new("Frame", { Name = item.Id, Size = UDim2.fromOffset(w, h) }, parent)
	Kit.Skin(card, "Marco" .. item.Rarity, { Cut = math.clamp(w * 0.08, 10, 22), Glow = options.Glow })
	if options.Roll then
		-- Borde del color de la rareza (2026-12-19): se lee de lejos mientras gira.
		local edge = new("Frame", { Name = "Borde", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, card)
		Kit.Corner(edge, math.clamp(w * 0.08, 10, 22))
		new("UIStroke", { Color = Tone[item.Rarity] or White, Thickness = 3, Transparency = item.Rarity == "Comun" and 0.35 or 0 }, edge)
	end
	-- Fuera de la ruleta el ícono baja un poco para dejar arriba el lugar de la etiqueta EQUIPADO (dentro de la tarjeta).
	local square = math.min(w * 0.86, h * (options.Roll and 0.61 or options.Equipment and 0.54 or 0.64))
	local function draw()
		return itemIcon(card, kind, item, (w - square) / 2, h * (options.Roll and 0.06 or options.Equipment and 0.205 or 0.13), square, square, options)
	end
	if options.Roll then
		options.Draw = draw
	else
		draw()
	end
	text(card, item.Name, math.max(h * 0.094, 12), White, w * 0.06, h * (options.Roll and 0.71 or 0.79), w * 0.88, h * (options.Roll and 0.21 or 0.13), { Name = "Nombre", TextScaled = true, TextWrapped = true })
	return card
end

---------------------------------------------------------------- botones del HUD (debajo de las monedas)
local hud = new("ScreenGui", { Name = "CajasHUD", ResetOnSpawn = false, DisplayOrder = 6 }, playerGui)
local buttons = new("Frame", { Name = "Botones", AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1 }, hud)
local shopButton = new("TextButton", { Name = "Tienda", Text = "" }, buttons)
local invButton = new("TextButton", { Name = "Inventario", Text = "" }, buttons)
-- Clasificación y Torneos (2026-12-17): los abre Clasificacion.client.lua.
local rankButton = new("TextButton", { Name = "Clasificacion", Text = "" }, buttons)
local seasonButton = new("TextButton", { Name = "PaseTemporada", Text = "" }, buttons)
local cupButton = new("TextButton", { Name = "Torneos", Text = "" }, buttons)
Kit.Adapt(buttons, function(phone, unit)
	local w, h, gap = phone and 119 or 220, phone and 52 or 68, phone and 6 or 14
	buttons.Size = phone and UDim2.fromOffset(2*w+gap,3*h+2*gap) or UDim2.fromOffset(w,h*5+gap*4)
	buttons.Position = UDim2.new(1, -(phone and 22 or 40) * unit, 0, (phone and 51 or 78) * unit)
	for i, spec in ipairs({ { invButton, "Morado", "EQUIPO" }, { shopButton, "Naranja", "TIENDA" }, { seasonButton, "Verde", "PASE " .. require(ReplicatedStorage.Config.Monetizacion).Season.Id, "Corona" }, { rankButton, "Azul", phone and "RANKING" or "CLASIFICACIÓN", "Trofeo" }, { cupButton, "Rojo", "TORNEOS", "Corona" } }) do
		local b = spec[1]
		clear(b)
		b.Size, b.Position = UDim2.fromOffset(w, h), UDim2.fromOffset(0, (i - 1) * (h + gap))
		if phone then
			local col = i == 5 and 1 or (i-1)%2
			b.Position = UDim2.fromOffset(col*(w+gap), math.floor((i-1)/2)*(h+gap))
		end
		if not b:GetAttribute("AudioKit") then Kit.Button(b, spec[2]) end
		Kit.Skin(b, "Boton" .. spec[2], { Cut = h * 0.22, Glow = 0.5 })
		local iconHeight = phone and 38 or h
		-- 2026-12-19: íconos de Blender cuando ya están subidos (caja de la tienda, corona del pase, trofeo y cinturón).
		local render = ({ nil, TiendaArte.Cajas.basica, TiendaArte.Temporada and TiendaArte.Temporada.Corona, TiendaArte.HUD and TiendaArte.HUD.Trofeo, TiendaArte.HUD and TiendaArte.HUD.Cinturon })[i]
		if render and render ~= "" then
			new("ImageLabel", { Name = "Icono", BackgroundTransparency = 1, Image = render, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(iconHeight * 0.95, iconHeight * 0.95), Position = UDim2.fromOffset(iconHeight * 0.12, iconHeight * 0.02), ZIndex = 3 }, b)
		elseif spec[4] then
			Kit.Sprite(b, spec[4], iconHeight * 0.8, { Position = UDim2.fromOffset(iconHeight * 0.2, iconHeight * 0.1), ZIndex = 3 })
		elseif i == 1 then
			new("ImageLabel", { BackgroundTransparency = 1, Image = GloveIcons.plasma or "", ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(iconHeight * 1.05, iconHeight * 1.05), Position = UDim2.fromOffset(iconHeight * 0.08, -iconHeight * 0.03), ZIndex = 3 }, b)
		else
			Kit.Sprite(b, "CajaBasica", iconHeight * 0.9, { Position = UDim2.fromOffset(iconHeight * 0.16, iconHeight * 0.02), ZIndex = 3 })
		end
		local caption = text(b, spec[3], phone and 16 or iconHeight * 0.36, White, iconHeight * 1.08, iconHeight * 0.2, w - iconHeight * 1.25, iconHeight * 0.6, { ZIndex = 4 })
		if phone then
			caption.Position = UDim2.fromOffset(39,16)
			for _, icon in b:GetChildren() do
				if icon:IsA("ImageLabel") and icon.ZIndex == 3 then
					icon.Position += UDim2.fromOffset(-2,8)
				end
			end
		end -- se achica si no cabe
	end
end)

---------------------------------------------------------------- tienda
local spin, showDetail, showItem -- se definen abajo
local busy = false
local noticeLabel
local function say(message)
	noticeLabel.Text = message
	task.delay(3, function() if noticeLabel.Text == message then noticeLabel.Text = "" end end)
end
local CrateSkin = { basica = { "Acero", "Comun", "CajaBasica" }, campeon = { "Oro", "Legendario", "CajaCampeon" }, leyenda = { "Mitico", "Mitico", "CajaLeyenda" } }
local function open(crate)
	if busy then return end
	if crate.Premium and (crate.ProductId or 0) == 0 then say("Esta caja sale a la venta muy pronto") return end
	busy = true
	local ok, result = pcall(function() return CrateFunction:InvokeServer(crate.Premium and "Comprar" or "Abrir", crate.Id) end)
	busy = false
	if not ok or not result then say("No se pudo, intenta otra vez") return end
	if result.Error then say(result.Error) return end
	if result.Prompted then return end
	return result
end
local shop
-- Pestañas de la tienda (2026-12-18). CAJAS es la de siempre; las otras las dibuja ReplicatedStorage.TiendaUI.
local SHOP_TABS = { { "Cajas", "CAJAS", "Naranja" }, { "Ofertas", "OFERTAS", "Rojo" }, { "Pases", "PASES", "Oro" }, { "Temporada", "TEMPORADA", "Verde" } }
local shopTab = "Cajas"
local shopContext = { new = new, box = box, text = text, clear = clear, itemIcon = itemIcon, owned = owned, say = function(m) say(m) end,
	close = function() shop.Close() end }
local selectShopTab, drawShopPage
local function drawShopTabs(canvas, phone)
	for _, old in ipairs(canvas:GetChildren()) do
		if old.Name:find("^Pestana") then old:Destroy() end
	end
	-- 2026-12-19: en la fila del título, entre TIENDA y las monedas (como la referencia objetivo-tienda-v2).
	local bw, bh, gap = phone and 100 or 205, phone and 28 or 48, phone and 6 or 14
	local left = phone and 190 or 320
	for i, info in ipairs(SHOP_TABS) do
		local on = info[1] == shopTab
		local b = new("TextButton", { Name = "Pestana" .. info[1], Text = info[2], TextSize = phone and 15 or 22, Position = UDim2.fromOffset(left + (i - 1) * (bw + gap), phone and 11 or 30),
			Size = UDim2.fromOffset(bw, bh) }, canvas)
		Kit.Button(b, info[3], { Cut = bh * 0.24, Glow = on and 0.6 or 0, NoHover = true })
		if not on then
			Kit.SetSkin(b, "VidrioAcero", 0)
			b.TextColor3 = UI.Muted
		end
		b.Activated:Connect(function()
			if shopTab ~= info[1] then selectShopTab(info[1]) end
		end)
	end
end
local selectedCrate="basica"
local Season=require(Config.Monetizacion).Season
local function shortDate(timestamp)
 local d=os.date("!*t",timestamp)
 return d.day.." "..({"ene","feb","mar","abr","may","jun","jul","ago","sep","oct","nov","dic"})[d.month]
end
-- En conexiones lentas la hoja de cajas tarda en llegar. El cofre de metal local
-- ocupa su mismo sitio hasta que el cliente puede dibujar el icono aprobado.
-- Los renders de Blender se piden con ContentProvider (una imagen oculta o transparente no se descarga sola) y
-- se muestran al llegar; mientras, queda el ícono de siempre.
local ContentProvider=game:GetService("ContentProvider")
local function whenLoaded(image,done)
 if image.IsLoaded then done() return end
 task.spawn(function()
  local ok=false
  pcall(function()
   ContentProvider:PreloadAsync({image},function(_,status) ok=ok or status==Enum.AssetFetchStatus.Success end)
  end)
  if ok and image.Parent then done() end
 end)
end
local function crateArt(parent,crate,x,y,w,h)
 local skin=CrateSkin[crate.Id]
 local render=TiendaArte.Cajas[crate.Id]
 local image
 if render and render~="" then
  image=new("ImageLabel",{BackgroundTransparency=1,Image=render,ScaleType=Enum.ScaleType.Fit,Position=UDim2.fromOffset(x-w*.08,y-h*.1),Size=UDim2.fromOffset(w*1.16,h*1.2),ZIndex=4},parent)
  if image.IsLoaded then return end
 end
 local icon=Kit.Sprite(parent,skin[3],UDim2.fromOffset(w,h),{Position=UDim2.fromOffset(x,y),ZIndex=4})
 -- Mientras carga el render de Blender se ve el ícono de siempre; al cargar, solo queda el render.
 if image then
  image.ImageTransparency=1
  whenLoaded(image,function() image.ImageTransparency=0 icon:Destroy() end)
 end
 if icon.IsLoaded then return end
 local view=new("ViewportFrame",{BackgroundTransparency=1,Position=icon.Position,Size=icon.Size,ZIndex=3,
  Ambient=Color3.fromRGB(155,158,177),LightDirection=Vector3.new(-.4,-1,-.5)},parent)
 local camera3D=new("Camera",{FieldOfView=30,CFrame=CFrame.lookAt(Vector3.new(2.6,1.65,7.6),Vector3.new(0,.15,0))},view)
 view.CurrentCamera=camera3D
 local trim=Tone[skin[2]]
 local dark=({basica=Color3.fromRGB(27,34,46),campeon=Color3.fromRGB(83,24,43),leyenda=Color3.fromRGB(41,16,52)})[crate.Id]
 local function piece(x,y,z,w,h,d,c,tilt)
  new("Part",{Anchored=true,Material=Enum.Material.Metal,Color=c,Size=Vector3.new(w,h,d),
   CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(tilt or 0))},view)
 end
 piece(0,0,0,3.25,2.28,2.15,dark)
 for _,i in {-1,1} do
  for _,j in {-1,1} do piece(i*1.59,0,j*1.06,.135,2.34,.135,trim) end
  piece(i*.62,1.39,0,.16,.58,.27,trim)
 end
 piece(0,1.65,0,1.39,.16,.27,trim)
 for _,row in {-1.1,.51,1.12} do piece(0,row,0,3.34,.11,2.26,trim) end
 piece(0,.5,1.16,.57,.55,.18,trim)
 piece(0,.5,1.27,.14,.2,.04,dark)
 piece(0,-.35,1.1,.57,.57,.1,trim,45)
 Kit.UntilLoaded(icon,view)
end
local function samples(crate)
 local chosen,others={},{}
 for i,r in ipairs(Cosmetics.RarityOrder) do
  if (crate.Odds[r] or 0)>0 then
   local first
   for _,ref in ipairs(Cosmetics.Pool(crate,r)) do
    if ref.Kind=="Guante" then
     local g=Cosmetics.GloveById[ref.Id]
     if not first or ref.Id==Cosmetics.Showcase[i] then
      if first then table.insert(others,first) end
      first=g
     else table.insert(others,g) end
    end
   end
   if first then table.insert(chosen,first) end
  end
 end
 for _,item in ipairs(others) do
  if #chosen>=5 then break end
  table.insert(chosen,item)
 end
 return chosen
end
-- Tienda de cajas v3 (2026-12-19, objetivo docs/referencias/objetivo-tienda-v2.png): 3 tarjetas grandes arriba con
-- fondo de ring y luces del color de cada caja (la elegida con borde que brilla y palomita), abajo el contenido con
-- porcentaje, guante, nombre y rareza; a la derecha el progreso de monedas y ABRIR; franja de Exclusivos abajo.
local function drawCrates(canvas,phone,list)
 local W,H=phone and 874 or 1600,phone and 402 or 900
 local C=Color3.fromRGB
 local left,right,middle=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
 local muted=C(197,207,221)
 local px=phone and 1 or 2
 local function label(p,v,x,y,w,h,c,align,slant)
  local l=text(p,v,h*H*.86,c or White,x*W,y*H,w*W,h*H,{TextXAlignment=align or left})
  if slant then l.FontFace=Font.new(Font.fromEnum(Enum.Font.GothamBlack).Family,Enum.FontWeight.Heavy,Enum.FontStyle.Italic) end
  Kit.TextStroke(l,UI.Ink,phone and 1 or 1.7)
  return l
 end
 local function rect(p,x,y,w,h,c,t)
  return box(p,x*W,y*H,w*W,h*H,{BorderSizePixel=0,BackgroundColor3=c,BackgroundTransparency=t or 0})
 end
 -- Pieza dentro de una tarjeta, en fracciones de la tarjeta.
 local function piece(p,x,y,w,h,c,t,z)
  return new("Frame",{BorderSizePixel=0,BackgroundColor3=c,BackgroundTransparency=t or 0,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),ZIndex=z or 2},p)
 end
 local function panel(x,y,w,h,top,bottom,stroke)
  local f=rect(canvas,x,y,w,h,C(255,255,255))
  Kit.Corner(f,UDim.new(0,H*.018))
  Kit.Gradient(f,top or C(17,24,37),bottom or C(9,13,21),90)
  Kit.Stroke(f,stroke or C(58,70,92),px,.15)
  return f
 end
 local function button(p,name,x,y,w,h)
  local b=new("TextButton",{Name=name,Text="",AutoButtonColor=false,Position=UDim2.fromOffset(x*W,y*H),Size=UDim2.fromOffset(w*W,h*H),BackgroundColor3=C(255,255,255),BorderSizePixel=0},p)
  Kit.Corner(b,UDim.new(0,H*.018))
  local press=new("UIScale",{Scale=1},b)
  local function bounce(active)
   TweenService:Create(press,TweenInfo.new(active and .055 or .16,Enum.EasingStyle.Quad),{Scale=active and .97 or 1}):Play()
  end
  b.MouseButton1Down:Connect(function() bounce(true) end)
  b.MouseButton1Up:Connect(function() bounce(false) end)
  b.MouseLeave:Connect(function() bounce(false) end)
  return b
 end
 local current=list[1]
 for _,v in list do if v.Id==selectedCrate then current=v end end
 if not current then
  label(canvas,"Cajas no disponibles en tu región. Consulta Ofertas.",.12,.43,.76,.07,White,middle)
  return
 end
 selectedCrate=current.Id
 local tone=TiendaArte.Tonos[current.Id] or Tone.Oro

 ---------------------------------------------------------------- tarjetas de las cajas
 local gap=.012
 local cw=(1-2*gap-(#list-1)*gap)/#list
 for i,v in list do
  local on=v==current
  local col=TiendaArte.Tonos[v.Id] or Tone.Oro
  local b=button(canvas,v.Id,gap+(i-1)*(cw+gap),.112,cw,.4)
  b.ClipsDescendants=true
  Kit.Gradient(b,C(18,22,34),C(7,9,15),90)
  -- Fondo de ring: luz del color de la caja, cuerdas azul/roja con postes, lona y focos en las esquinas.
  Kit.Sprite(b,"Radial",UDim2.fromScale(1.15,1.25),{AnchorPoint=Center,Position=UDim2.fromScale(.5,.38),ImageColor3=col,ImageTransparency=on and .25 or .5,ZIndex=1})
  for r,y in {.33,.42,.51} do
   piece(b,0,y,.5,.014,C(54,98,190),.25)
   piece(b,.5,y,.5,.014,C(200,52,60),.25)
  end
  for _,x in {.035,.93} do
   piece(b,x,.28,.035,.34,C(52,58,70))
   piece(b,x-.004,.28,.043,.05,x<.5 and C(54,98,190) or C(200,52,60))
  end
  local floor=piece(b,0,.6,1,.4,C(255,255,255),0,2)
  Kit.Gradient(floor,C(22,26,38),C(6,8,13),90)
  Kit.Sprite(b,"Radial",UDim2.fromScale(.75,.16),{AnchorPoint=Center,Position=UDim2.fromScale(.5,.6),ImageColor3=col,ImageTransparency=on and .2 or .45,ZIndex=3})
  for _,sx in {.13,.87} do
   Kit.Sprite(b,"Radial",UDim2.fromScale(.34,.36),{AnchorPoint=Center,Position=UDim2.fromScale(sx,.1),ImageColor3=col:Lerp(White,.6),ImageTransparency=.55,ZIndex=2})
   for k=0,4 do
    local d=piece(b,sx-.035+(k%3)*.026+(k>=3 and .013 or 0),.06+math.floor(k/3)*.045,.018,.018*cw*W/(.4*H),C(255,255,255),0,3)
    d.SizeConstraint=Enum.SizeConstraint.RelativeXX
    d.Size=UDim2.fromScale(.018,.018)
    Kit.Corner(d,UDim.new(1,0))
   end
  end
  crateArt(b,v,(cw*W-.4*H*.62*1.18)/2,.4*H*.03,.4*H*.62*1.18,.4*H*.62)
  -- Nombre y precio.
  local name=Kit.Upper((v.Name:gsub("^Caja ","")))
  local nameW=math.min(cw*.7,(#name+1)*.019)
  -- 2026-12-20: sin barritas //; el nombre queda centrado en la tarjeta.
  local n=label(b,name,(cw-nameW)/2,.4*.645,nameW,.4*.15,White,middle,true)
  n.ZIndex=6
  if v.Premium then
   local pill=new("Frame",{BackgroundColor3=C(10,13,20),BackgroundTransparency=.1,AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,.81),Size=UDim2.fromScale(.74,.12),ZIndex=5},b)
   Kit.Corner(pill,UDim.new(1,0))
   Kit.Stroke(pill,C(120,130,148),px,.35)
   local soon=(v.ProductId or 0)==0
   local t=Kit.Text(pill,v.RobuxPrice.." R$",H*.034,White,{Position=UDim2.fromScale(0,0),Size=UDim2.fromScale(soon and .4 or 1,1),ZIndex=6,TextScaled=true})
   new("UITextSizeConstraint",{MaxTextSize=math.floor(H*.04)},t)
   new("UIPadding",{PaddingTop=UDim.new(.18,0),PaddingBottom=UDim.new(.18,0)},t)
   if soon then
    piece(pill,.42,.2,.004,.6,C(120,130,148),0,6)
    Kit.Sprite(pill,"Candado",UDim2.fromScale(.09,.62),{AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.47,.5),ZIndex=6})
    local s2=Kit.Text(pill,"Próximamente",H*.026,muted,{Position=UDim2.fromScale(.58,0),Size=UDim2.fromScale(.4,1),ZIndex=6,TextScaled=true,TextXAlignment=left})
    new("UITextSizeConstraint",{MaxTextSize=math.floor(H*.03)},s2)
    new("UIPadding",{PaddingTop=UDim.new(.24,0),PaddingBottom=UDim.new(.24,0)},s2)
   end
  else
   -- Moneda y precio centrados juntos.
   local row=new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,.8),Size=UDim2.fromOffset(0,.4*H*.13),AutomaticSize=Enum.AutomaticSize.X,ZIndex=6},b)
   new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,H*.008),SortOrder=Enum.SortOrder.LayoutOrder},row)
   Kit.Sprite(row,"Moneda",.4*H*.12,{LayoutOrder=1,ZIndex=6})
   local p=Kit.Text(row,Kit.Number(v.Price).." monedas",math.floor(.4*H*.1),Tone.Oro,{LayoutOrder=2,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,.4*H*.13),ZIndex=6})
   Kit.TextStroke(p,UI.Ink,phone and 1 or 1.7)
  end
  if on then
   local stroke=Kit.Stroke(b,col,phone and 2.5 or 4)
   TweenService:Create(stroke,TweenInfo.new(.9,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=.5}):Play()
   Kit.Sprite(b,"Palomita",H*.058,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-H*.012,0,H*.012),ZIndex=8})
  else
   Kit.Stroke(b,C(70,80,100),px,.2)
  end
  b.Activated:Connect(function()
   if not on then selectedCrate=v.Id drawShopPage("Cajas") end
  end)
 end

 ---------------------------------------------------------------- contenido de la caja
 local cx,cy,cwid,ch=gap,.535,.672,.355
 panel(cx,cy,cwid,ch)
 label(canvas,"CONTENIDO DE LA "..Kit.Upper(current.Name),cx+.016,cy+.02,.5,.05,White,left,true)
 local see=button(canvas,"Ver",cx+cwid-.12,cy+.018,.108,.054)
 see.BackgroundTransparency=1
 label(see,"Ver todo  ›",0,.004,.104,.045,White,right)
 see.Activated:Connect(function() showDetail(current) end)
 local shown={}
 local tiles={}
 for _,g in ipairs(samples(current)) do
  if #tiles>=5 then break end
  table.insert(tiles,g)
 end
 local tw=(cwid-.028-(#tiles-1)*.01)/math.max(#tiles,1)
 for i,g in ipairs(tiles) do
  local rc=Tone[g.Rarity]
  local b=button(canvas,g.Id,cx+.014+(i-1)*(tw+.01),cy+.088,tw,.25)
  Kit.Gradient(b,C(30,34,46),C(10,13,20),90)
  Kit.Stroke(b,rc,phone and 1.5 or 2.5,.05)
  local first=not shown[g.Rarity]
  shown[g.Rarity]=true
  if first then
   local p=label(b,pct(current.Odds[g.Rarity] or 0),0,.006,tw,.052,White,middle,true)
   p.ZIndex=7
  end
  local square=math.min(tw*W*.92,.25*H*.56)
  local holder=box(b,(tw*W-square)/2,.25*H*.17,square,square)
  energy(holder,g.Rarity,UDim2.fromScale(1.3,1.3),UDim2.fromScale(.5,.5))
  local big,icon=TiendaArte.Guantes[g.Id],GloveIcons[g.Id]
  if big or icon then
   -- El render grande sustituye al ícono de siempre en cuanto termina de cargar (nunca se ven los dos).
   local base=new("ImageLabel",{BackgroundTransparency=1,Image=icon or "",ScaleType=Enum.ScaleType.Fit,Size=UDim2.fromScale(1,1),ZIndex=4},holder)
   if big and big~=icon then
    local hi=new("ImageLabel",{BackgroundTransparency=1,Image=big,ScaleType=Enum.ScaleType.Fit,Size=UDim2.fromScale(1,1),ZIndex=4,ImageTransparency=1},holder)
    whenLoaded(hi,function() hi.ImageTransparency,base.Visible=0,false end)
   end
  else
   local view=Preview.Create(holder,g,"Guante",square)
   view.ZIndex=4
  end
  -- 2026-12-20: nombre un poco más arriba y etiqueta de rareza más abajo para que no se toquen.
  local nm=label(b,(g.Name:gsub("^Guantes de[l]? ",""):gsub("^Guantes ","")),.004,.25*.655,tw-.008,.04,White,middle)
  nm.ZIndex=6
  local tag=new("Frame",{BackgroundColor3=rc,AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,.855),Size=UDim2.fromScale(.88,.125),ZIndex=5},b)
  Kit.Corner(tag,UDim.new(.3,0))
  Kit.Gradient(tag,rc:Lerp(White,.18),rc:Lerp(C(0,0,0),.25),90)
  local gem=new("Frame",{BackgroundColor3=White,AnchorPoint=Center,Position=UDim2.fromScale(.2,.5),Size=UDim2.fromScale(.09,.09),SizeConstraint=Enum.SizeConstraint.RelativeXX,Rotation=45,ZIndex=6},tag)
  gem.Size=UDim2.fromOffset(H*.016,H*.016)
  local tt=Kit.Text(tag,Cosmetics.Rarities[g.Rarity].Name,H*.03,White,{Position=UDim2.fromScale(.26,0),Size=UDim2.fromScale(.7,1),ZIndex=6,TextScaled=true,TextXAlignment=left})
  new("UITextSizeConstraint",{MaxTextSize=math.floor(H*.03)},tt)
  new("UIPadding",{PaddingTop=UDim.new(.1,0),PaddingBottom=UDim.new(.1,0)},tt)
  Kit.TextStroke(tt,UI.Ink,1)
  b.Activated:Connect(function() showItem("Guante",g,"tienda") end)
 end

 ---------------------------------------------------------------- progreso y ABRIR
 local rx,rw=cx+cwid+.01,1-gap-(cx+cwid+.01)
 panel(rx,cy,rw,ch)
 label(canvas,Kit.Upper(current.Name),rx+.016,cy+.018,rw-.032,.054,White,left,true)
 rect(canvas,rx+.016,cy+.09,rw-.032,.002,muted,.6)
 local premium=current.Premium
 local soon=premium and (current.ProductId or 0)==0
 local coins=player:GetAttribute("Monedas") or 0
 local ratio=premium and 0 or math.clamp(coins/current.Price,0,1)
 if not premium then
  label(canvas,Kit.Number(coins).." / "..Kit.Number(current.Price).." monedas",rx+.016,cy+.115,rw-.032,.045)
  local meter=rect(canvas,rx+.016,cy+.18,rw-.032,.032,C(30,36,48))
  Kit.Corner(meter,UDim.new(.4,0))
  Kit.Stroke(meter,muted,px,.3)
  if ratio>0 then
   local fill=rect(meter,0,0,(rw-.032)*ratio,.032,Tone.Oro)
   Kit.Corner(fill,UDim.new(.4,0))
   Kit.Gradient(fill,C(255,228,110),C(232,160,30),90)
  end
  local missing=current.Price-coins
  label(canvas,missing>0 and ("Te faltan "..Kit.Number(missing).." monedas") or "¡Ya puedes abrirla!",rx+.016,cy+.222,rw-.032,.04,missing>0 and White or C(110,240,150))
 else
  label(canvas,current.RobuxPrice.." Robux",rx+.016,cy+.12,rw-.032,.06,Tone.Oro)
  label(canvas,soon and "Sale a la venta muy pronto" or "Se paga con Robux",rx+.016,cy+.2,rw-.032,.04,muted)
 end
 local off=soon or (not premium and ratio<1)
 local buy=button(canvas,"Comprar",rx+.016,cy+.278,rw-.032,.064)
 Kit.Gradient(buy,off and C(92,100,118) or C(56,214,120),off and C(52,58,72) or C(16,120,72),90)
 Kit.Stroke(buy,off and C(140,150,168) or C(150,255,190),px,.2)
 if off then Kit.Sprite(buy,"Candado",.064*H*.62,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.05,.5),ZIndex=6}) end
 local caption=soon and "PRÓXIMAMENTE" or premium and "COMPRAR" or "ABRIR  ·  "..Kit.Number(current.Price)
 local bl=label(buy,caption,(rw-.032)*.1,.009,(rw-.032)*(premium and .8 or .72),.046,off and C(210,216,228) or White,middle,true)
 bl.ZIndex=6
 if not premium then Kit.Sprite(buy,"Moneda",.05*H,{AnchorPoint=Center,Position=UDim2.fromScale(.9,.5),ZIndex=6}) end
 if not off then
  buy.Activated:Connect(function()
   local result=open(current)
   if result then shop.Back.Visible=false spin(result) end
  end)
 end

 ---------------------------------------------------------------- franja de exclusivos
 local leyenda=Cosmetics.CrateById.leyenda
 if table.find(list,leyenda) then
  local strip=button(canvas,"Exclusivos",gap,.905,1-2*gap,.068)
  Kit.Gradient(strip,C(74,16,22),C(28,8,12),0)
  Kit.Stroke(strip,C(170,46,54),px,.15)
  Kit.Sprite(strip,"Corona",.068*H*.8,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.022,.5),ZIndex=6})
  local t=label(strip,"EXCLUSIVOS LEYENDA",.075,.012,.3,.046,White,left,true)
  t.ZIndex=6
  piece(strip,.355,.2,.0015,.6,C(200,120,120),.3,6)
  local d=label(strip,shortDate(Season.Starts).." – "..shortDate(Season.Ends).."  ·  "..Season.Id,.365,.014,.3,.04,muted)
  d.ZIndex=6
  local arrow=label(strip,"›",1-2*gap-.04,.0,.03,.06,White,middle)
  arrow.ZIndex=6
  strip.Activated:Connect(function()
   if selectedCrate~="leyenda" then selectedCrate="leyenda" drawShopPage("Cajas") end
  end)
 end
end
-- 2026-12-19: la tienda se arma UNA vez al entrar (las 4 pestañas, cada una en su página) y luego solo se muestra u
-- oculta. Una página se vuelve a dibujar sola cuando cambian sus datos (si está oculta, al mostrarla). Si se abre antes
-- de que termine la precarga de imágenes (PrecargaUI), se ve un indicador corto en vez de los íconos de respaldo.
local shopPages, shopDirty, shopPhone, shopCanvas, loadingCover = {}, {}, false, nil, nil
local function crateList()
	local list = {}
	for _, crate in ipairs(Cosmetics.Crates) do
		-- Las de Robux, solo si PolicyService las permite. La básica se oculta igual donde están prohibidas si las
		-- monedas se pueden comprar con Robux (atributo CajaBasicaPermitida, lo calcula el servidor).
		local allowed = crate.Premium and player:GetAttribute("CajasPagadasPermitidas") == true
			or not crate.Premium and player:GetAttribute("CajaBasicaPermitida") ~= false
		if allowed then table.insert(list, crate) end
	end
	return list
end
function drawShopPage(tabName)
	local page = shopPages[tabName]
	if not page then return end
	shopDirty[tabName] = nil
	clear(page)
	if tabName == "Cajas" then drawCrates(page, shopPhone, crateList())
	else TiendaUI[tabName](shopContext, page, shopPhone) end
end
-- Vuelve a dibujar una página si se está viendo; si no, la marca para dibujarla al mostrarla.
local function refreshShopPage(tabName)
	if shop.Back.Visible and shopTab == tabName then drawShopPage(tabName) else shopDirty[tabName] = true end
end
function selectShopTab(tabName)
	shopTab = tabName
	if shopDirty[tabName] then drawShopPage(tabName) end
	for name, page in pairs(shopPages) do page.Visible = name == tabName end
	if shopCanvas then drawShopTabs(shopCanvas, shopPhone) end
end
shop = Kit.Window(screen("Cajas", 30), "TiendaCajas", "TIENDA", function(canvas, phone)
	local W, H = phone and 874 or 1600, phone and 402 or 900
	shopCanvas, shopPhone = canvas, phone
	drawShopTabs(canvas, phone)
 canvas.Titulo.Text="TIENDA"
 noticeLabel = text(canvas, "", phone and 14 or 20, Tone.Oro, 0, phone and 205 or 459, W, phone and 16 or 24, { ZIndex = 30 })
	shopPages = {}
	for _, info in ipairs(SHOP_TABS) do
		shopPages[info[1]] = new("Frame", { Name = "Pagina" .. info[1], BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Visible = info[1] == shopTab }, canvas)
	end
	for _, info in ipairs(SHOP_TABS) do drawShopPage(info[1]) end
	-- Indicador de carga: tapa el contenido (no el título ni cerrar) hasta que llegan las imágenes.
	local top = phone and 52 or 110
	loadingCover = new("Frame", { Name = "CargandoTienda", BackgroundColor3 = Color3.fromRGB(10, 15, 24), BackgroundTransparency = 0.02,
		Position = UDim2.fromOffset(phone and 8 or 16, top), Size = UDim2.fromOffset(W - (phone and 16 or 32), H - top - (phone and 8 or 16)),
		ZIndex = 40, Active = true, Visible = not Precarga.Listo }, canvas)
	Kit.Corner(loadingCover, UDim.new(0, phone and 10 or 18))
	local ring = Kit.Sprite(loadingCover, "Moneda", phone and 46 or 92, { Name = "Giro", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.44), ZIndex = 41 })
	text(loadingCover, "CARGANDO TIENDA…", phone and 16 or 30, Tone.Oro, 0, (H - top) * 0.56, W - (phone and 16 or 32), phone and 22 or 40, { ZIndex = 41 })
	task.spawn(function()
		local cover = loadingCover
		while cover.Parent and not Precarga.Listo do
			ring.Rotation = (ring.Rotation + 6) % 360
			RunService.RenderStepped:Wait()
		end
		cover.Visible = false
	end)
end)
player:GetAttributeChangedSignal("Monedas"):Connect(function() refreshShopPage("Cajas") end)
player:GetAttributeChangedSignal("CajasPagadasPermitidas"):Connect(function() refreshShopPage("Cajas") end)
player:GetAttributeChangedSignal("CajaBasicaPermitida"):Connect(function() refreshShopPage("Cajas") end)
-- Abre la tienda en una pestaña (también lo pide el servidor: p. ej. la puerta de la sala VIP sin pase).
local function openShop(tabName)
	selectShopTab(tabName or "Cajas")
	shop.Open()
end
shopButton.Activated:Connect(function() openShop() end)
seasonButton.Activated:Connect(function() openShop("Temporada") end)
Remotes:WaitForChild("AbrirTienda").OnClientEvent:Connect(function(tabName) openShop(tabName) end)
local redrawPending = {}
-- Lo que cambia en las pestañas nuevas se vuelve a dibujar (la que se ve, enseguida; las otras, al mostrarlas).
for _, attr in ipairs({ "TemporadaXP", "TemporadaPremium", "TemporadaLibre", "TemporadaPago", "MisionesProgreso", "MisionesHechas", "MisionesIds",
	"TituloDesbloqueado", "Titulo", "ColorNombre", "PaseVIP", "PaseMonedasX2", "Inventario" }) do
	player:GetAttributeChangedSignal(attr):Connect(function()
		-- TEMPORADA se actualiza en su lugar (sin rehacer celdas ni misiones); solo el premium cambia el botón.
		local inPlace = attr ~= "TemporadaPremium" and (attr:find("^Temporada") or attr:find("^Misiones"))
		for _, tabName in ipairs({ "Ofertas", "Pases", "Temporada" }) do
			if tabName == "Temporada" and TiendaUI.Refresh and inPlace then
				TiendaUI.Refresh()
			elseif not redrawPending[tabName] then
				redrawPending[tabName] = true
				task.defer(function()
					redrawPending[tabName] = nil
					refreshShopPage(tabName)
				end)
			end
		end
	end)
end

---------------------------------------------------------------- contenido de una caja con la probabilidad de cada objeto
local detailCrate, fillDetail, releaseDetail
local function scroller(canvas, phone, x, y, w, h, cw, ch, gap)
	local list = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = phone and 4 or 8, ScrollBarImageColor3 = Tone.Oro, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, canvas)
	new("UIPadding", { PaddingTop = UDim.new(0, phone and 10 or 16), PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12) }, list)
	new("UIGridLayout", { CellSize = UDim2.fromOffset(cw, ch), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	return list
end
local detail = Kit.Window(screen("CajaContenido", 32), "ContenidoCaja", "PROBABILIDADES", function(canvas, phone)
	local w, h = phone and 124 or 232, phone and 139 or 216
	local list = phone and scroller(canvas, true, 34, 76, 814, 304, w, h, 9) or scroller(canvas, false, 50, 148, 1510, 704, w, h, 15)
	local name = text(canvas, "", phone and 15 or 24, Tone.Oro, 0, phone and 52 or 104, phone and 874 or 1600, phone and 20 or 32)
	releaseDetail = function() clear(list) end
	fillDetail = function()
		local crate = detailCrate
		if not crate then return end
		clear(list)
		name.Text = Kit.Upper(crate.Name)
		local order = 0
		for i = #Cosmetics.RarityOrder, 1, -1 do
			local rarity = Cosmetics.RarityOrder[i]
			local total = crate.Odds[rarity] or 0
			local pool = Cosmetics.Pool(crate, rarity)
			for _, entry in ipairs(total > 0 and pool or {}) do
				local item = Cosmetics.Item(entry.Kind, entry.Id)
				local card = itemCard(list, entry.Kind, item, w, h, {Equipment=true})
				order += 1
				card.LayoutOrder = order
				text(card, pct(math.floor(total / #pool * 1000 + 0.5) / 1000), phone and 12 or 17, Tone[rarity], w * 0.08, h * 0.06, w * 0.5, h * 0.12, { TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 })
				local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 7 }, card)
				hit.Activated:Connect(function() showItem(entry.Kind, item, "contenido") end)
			end
		end
	end
	if canvas.Parent.Visible then fillDetail() end
end)
detail.Back:GetPropertyChangedSignal("Visible"):Connect(function()
	if not detail.Back.Visible then releaseDetail() end
end)
function showDetail(crate)
	detailCrate = crate
	fillDetail()
	shop.Back.Visible = false
	detail.Open()
end
detail.OnClose = function() openShop("Cajas") end

---------------------------------------------------------------- ruleta
local rollGui = screen("Ruleta", 36)
local rollBack = new("Frame", { Name = "Ruleta", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(4, 6, 12), BackgroundTransparency = 0.04, BorderSizePixel = 0, Visible = false, Active = true }, rollGui)
Kit.WatchWindow(rollBack)
-- 2026-12-19: fondo oscuro parejo (con el desenfoque de las ventanas) y luz del color de la caja detrás de la tira.
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(14, 18, 28), Color3.fromRGB(3, 4, 8)) }, rollBack)
local rollLight = Kit.Sprite(rollBack, "Radial", UDim2.fromScale(1.3, 1.5), { Name = "LuzCaja", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.45), ImageTransparency = 0.55, ZIndex = 1 })
local rollTitle = Kit.Text(rollBack, "", 40, White, { Size = UDim2.new(1, 0, 0, 50), ZIndex = 4 })
local window = new("Frame", { Name = "Ventana", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(0.92, 0, 0, 196) }, rollBack)
Kit.Skin(window, "VidrioOro", { Cut = 18, Glow = 0.5 })
local clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 1, -12) }, window)
local strip = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, clip)
for _, side in ipairs({ 0, 1 }) do -- las casillas entran y salen en sombra
	local shade = new("Frame", { AnchorPoint = Vector2.new(side, 0), Position = UDim2.fromScale(side, 0), Size = UDim2.new(0.18, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(5, 7, 11), BorderSizePixel = 0, ZIndex = 8 }, clip)
	new("UIGradient", { Rotation = side == 0 and 0 or 180, Transparency = NumberSequence.new(0, 1) }, shade)
end
local marker = new("Frame", { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(4, 210), BackgroundColor3 = Tone.Oro, BorderSizePixel = 0, ZIndex = 9 }, rollBack)
for _, y in ipairs({ 0, 1 }) do
	Kit.Sprite(marker, "Flecha", Kit.IsPhone() and 26 or 40, { AnchorPoint = Center, Position = UDim2.new(0.5, 0, y, y == 0 and -8 or 8), Rotation = y == 0 and 90 or -90, ImageColor3 = Tone.Oro, ZIndex = 9 })
end
local skip = new("TextButton", { Name = "Saltar", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(190, 52), Text = "SALTAR", TextSize = 20 }, rollBack)
Kit.Button(skip, "Azul")
Kit.AutoScale(skip, 1.2)
local flashFrame = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20 }, rollBack)
local result = new("Frame", { Name = "Premio3D", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.9, 0.86), BackgroundTransparency = 1, Visible = false }, rollBack)
local prizeHolder = new("Frame", { Name = "Premio", AnchorPoint = Center, BackgroundTransparency = 1 }, result)
local resultTitle = Kit.Text(result, "", 40, White, { TextScaled = true, ZIndex = 10 })
new("UITextSizeConstraint", { MaxTextSize = 54 }, resultTitle)
local resultSub = Kit.Text(result, "", 20, UI.Muted, { TextScaled = true, ZIndex = 10 })
new("UITextSizeConstraint", { MaxTextSize = 24 }, resultSub)
local equipNow = new("TextButton", { Name = "Equipar", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(230, 60), Text = "EQUIPAR", TextSize = 22, ZIndex = 10 }, result)
Kit.Button(equipNow, "Verde", { Glow = 0.5 })
local closeRoll = new("TextButton", { Name = "Cerrar", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(230, 60), Text = "CERRAR", TextSize = 22, ZIndex = 10 }, result)
Kit.Button(closeRoll, "Acero")
for _, b in { equipNow, closeRoll } do Kit.AutoScale(b, 1.2) end
rollBack:GetPropertyChangedSignal("Visible"):Connect(function() if not rollBack.Visible then clear(prizeHolder) end end)
closeRoll.Activated:Connect(function() rollBack.Visible = false end)
local skipping = false
skip.Activated:Connect(function() skipping = true end)

-- En pantallas bajas (celular) la ruleta se escala para que se vean más casillas y el título no se tape.
local rollScale = new("UIScale", {}, window)
local function layoutRoll()
	local s = math.clamp(camera.ViewportSize.Y / 720, 0.55, 1.2)
	rollScale.Scale = s
	window.Size = UDim2.new(0.92 / s, 0, 0, 196)
	rollTitle.AnchorPoint, rollTitle.Position = Vector2.new(0, 1), UDim2.new(0, 0, 0.45, -128 * s)
	rollTitle.TextSize = math.floor(40 * math.max(s, 0.7))
	marker.BackgroundTransparency = 1
	marker.Size = UDim2.fromOffset(4, 200 * s)
	skip.AnchorPoint = Center
	skip.Position = UDim2.new(0.5, 0, 0, math.min(camera.ViewportSize.Y * .45 + 176 * s, camera.ViewportSize.Y - 38))
	return s
end

local CELL, GAP = Cosmetics.Roulette.CellWidth, 8
local current, equipConnection
-- Apertura (2026-12-19): la MISMA caja de Blender de la tienda aparece, tiembla cada vez más, se abre con luz de su
-- color (render con la tapa abierta) y revienta en un destello; luego sale la ruleta. Sin render, la caja dibujada.
local function opening(crate)
	window.Visible, marker.Visible, skip.Visible = false, false, false
	local skin = CrateSkin[crate.Id] or CrateSkin.basica
	local color = TiendaArte.Tonos and TiendaArte.Tonos[crate.Id] or Tone[skin[2]]
	local size = math.min(camera.ViewportSize.Y * 0.62, 520)
	local glow = Kit.Sprite(rollBack, "Radial", size * 1.9, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ImageColor3 = color, ImageTransparency = 0.6 })
	local render, openRender = TiendaArte.Cajas[crate.Id], TiendaArte.CajasAbiertas and TiendaArte.CajasAbiertas[crate.Id]
	local art
	if render and render ~= "" then
		art = new("ImageLabel", { BackgroundTransparency = 1, Image = render, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(size, size), ZIndex = 3 }, rollBack)
		if not art.IsLoaded then -- mientras llega, la dibujada
			local fallback = Kit.Sprite(art, skin[3], UDim2.fromScale(0.8, 0.8), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
			Kit.UntilLoaded(art, fallback)
		end
	else
		art = Kit.Sprite(rollBack, skin[3], size, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ZIndex = 3 })
	end
	local C = Cosmetics.Opening
	-- Aparece.
	local scale = new("UIScale", { Scale = 0.4 }, art)
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.wait(0.35)
	-- Tiembla.
	local started = os.clock()
	while os.clock() - started < C.ShakeSeconds do
		local k = (os.clock() - started) / C.ShakeSeconds
		art.Rotation = math.sin(os.clock() * 55) * math.deg(C.ShakeRadians) * 2 * k
		art.Position = UDim2.new(0.5, math.sin(os.clock() * 71) * 6 * k, 0.48, 0)
		glow.ImageTransparency = 0.6 - 0.3 * k
		RunService.RenderStepped:Wait()
	end
	art.Rotation, art.Position = 0, UDim2.fromScale(0.5, 0.48)
	-- Se abre: tapa arriba y luz de su color.
	if openRender and openRender ~= "" and art:IsA("ImageLabel") and render and render ~= "" then art.Image = openRender end
	play(TICK, 0.65, 0.7)
	TweenService:Create(glow, TweenInfo.new(C.OpenSeconds), { ImageTransparency = 0.05, Size = UDim2.fromOffset(size * 2.6, size * 2.6) }):Play()
	TweenService:Create(scale, TweenInfo.new(C.OpenSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.12 }):Play()
	task.wait(C.OpenSeconds + 0.25)
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = color, 0.1
	TweenService:Create(flashFrame, TweenInfo.new(C.FlashSeconds), { BackgroundTransparency = 1 }):Play()
	art:Destroy()
	glow:Destroy()
	window.Visible, marker.Visible, skip.Visible = true, true, true
end
spin = function(data)
	clear(strip)
	clear(prizeHolder)
	local crate = Cosmetics.CrateById[data.Crate] or Cosmetics.Crates[1]
	rollLight.ImageColor3 = TiendaArte.Tonos and TiendaArte.Tonos[crate.Id] or Tone.Oro
	layoutRoll()
	rollTitle.Text = Kit.Upper(crate.Name)
	result.Visible, rollBack.Visible, rollTitle.Visible = false, true, true
	skipping, current = false, data
	if equipConnection then equipConnection:Disconnect() equipConnection = nil end
	task.spawn(function()
		local ids, seen = {}, {}
		for _, entry in data.Strip do
			local id = entry.Kind == "Guante" and GloveIcons[entry.Id]
			if id and not seen[id] then
				seen[id] = true
				table.insert(ids, id)
			end
		end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(ids) end)
	end)
	opening(crate)
	local visibleCards = {}
	for i, entry in ipairs(data.Strip) do
		local item = Cosmetics.Item(entry.Kind, entry.Id)
		if item then
			local opt = { Roll = true }
			visibleCards[i] = opt
			local card = itemCard(strip, entry.Kind, item, CELL, 170, opt)
			card.Position, card.Name = UDim2.fromOffset((i - 1) * (CELL + GAP), 7), "Casilla" .. i
		end
	end
	strip.Size = UDim2.new(0, #data.Strip * (CELL + GAP), 1, 0)
	local width = clip.AbsoluteSize.X / layoutRoll()
	-- Dónde queda el centro de la casilla ganadora: un poco desviado (suspenso) y luego rebota al centro.
	local winnerCenter = (Cosmetics.Roulette.WinnerIndex - 1) * (CELL + GAP) + CELL / 2
	local overshoot = (math.random() * 0.7 - 0.35) * CELL
	local finalX = width / 2 - winnerCenter
	local startX = width / 2 - 6.5 * (CELL + GAP)
	local landX = finalX - overshoot
	local t0, lastCell = os.clock(), -1
	while true do
		local t = skipping and 1 or math.min(1, (os.clock() - t0) / Cosmetics.Roulette.SpinSeconds)
		local e = 1 - (1 - t) ^ 5 -- rápido al principio y frenando poco a poco
		local x = startX + (landX - startX) * e
		strip.Position = UDim2.fromOffset(x, 0)
		local cell = math.floor((width / 2 - x) / (CELL + GAP))
		if cell ~= lastCell then
			for i, opt in visibleCards do
				if math.abs(i - cell - 1) <= math.ceil(width / (2 * (CELL + GAP))) + 1 then
					if not opt.icon then opt.icon = opt.Draw() end
				elseif opt.icon then
					opt.icon:Destroy()
					opt.icon = nil
				end
			end
		end
		if cell ~= lastCell and not skipping then
			lastCell = cell
			play(TICK, 0.35, 1.1 + 0.3 * (1 - e))
		end
		if t >= 1 then break end
		RunService.RenderStepped:Wait()
	end
	local settle = skipping and 0.05 or 0.45
	TweenService:Create(strip, TweenInfo.new(settle, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(finalX, 0) }):Play()
	task.wait(settle)
	if current ~= data then return end
	local prize = data.Prize
	local item = Cosmetics.Item(prize.Kind, prize.Id)
	-- La ganadora se agranda con brillo de su rareza antes de la pantalla del premio (copia encima de la tira: no se recorta).
	local winner = strip:FindFirstChild("Casilla" .. Cosmetics.Roulette.WinnerIndex)
	if winner and item and not skipping then
		local s0 = rollScale.Scale
		local at, sz = winner.AbsolutePosition, winner.AbsoluteSize
		local rootAt = rollBack.AbsolutePosition
		local holder = new("Frame", { Name = "Ganadora", BackgroundTransparency = 1, AnchorPoint = Center, ZIndex = 12,
			Position = UDim2.fromOffset(at.X - rootAt.X + sz.X / 2, at.Y - rootAt.Y + sz.Y / 2), Size = UDim2.fromOffset(sz.X, sz.Y) }, rollBack)
		local halo = Kit.Sprite(holder, "Radial", UDim2.fromScale(2.4, 2.0), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Tone[prize.Rarity] or White, ImageTransparency = 1, ZIndex = 11 })
		local opt = { Roll = true, Glow = 0.8 }
		local copy = itemCard(holder, prize.Kind, item, CELL, 170, opt)
		new("UIScale", { Scale = s0 }, copy)
		copy.AnchorPoint, copy.Position = Center, UDim2.fromScale(0.5, 0.5)
		opt.Draw()
		for _, o in ipairs(copy:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex += 12 end end
		local grow = new("UIScale", { Scale = 1 }, holder)
		TweenService:Create(grow, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.28 }):Play()
		TweenService:Create(halo, TweenInfo.new(0.35), { ImageTransparency = 0.25 }):Play()
		play(TICK, 0.6, 1.4)
		task.wait(0.9)
		holder:Destroy()
		if current ~= data then return end
	end
	-- Destello y sonido según la rareza (más fuerte para Legendario y Mítico).
	local big = prize.Rarity == "Legendario" or prize.Rarity == "Mitico"
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = Tone[prize.Rarity], big and 0.1 or 0.5
	TweenService:Create(flashFrame, TweenInfo.new(big and 0.9 or 0.45), { BackgroundTransparency = 1 }):Play()
	local sounds = Combat.Sounds
	play(sounds.ImpactoContra[1], 0.7, big and 0.6 or 1)
	if big then
		play(sounds.Heavy, 0.9, 0.5)
		task.delay(0.15, function() play(sounds.Whoosh, 0.6, 0.7) end)
	elseif prize.Rarity == "Epico" then
		play(sounds.Heavy, 0.6, 0.8)
	end
	-- Pantalla del premio.
	window.Visible, marker.Visible, skip.Visible, rollTitle.Visible = false, false, false, false
	resultTitle.Text, resultTitle.TextColor3 = Kit.Upper(item.Name), Tone[prize.Rarity]
	resultSub.Text = Cosmetics.KindInfo[prize.Kind].Label .. " · " .. rarityName(prize.Rarity) .. (data.Duplicate and ("  ·  Repetido: +" .. data.Refund .. " monedas") or "  ·  ¡Nuevo!")
	equipNow.Visible, equipNow.Text = true, "EQUIPAR"
	local v = camera.ViewportSize
	local short = v.Y < 560
	local side = short and 0.42 or 0
	resultTitle.Position, resultTitle.Size = UDim2.fromScale(side, short and 0.16 or 0.02), UDim2.fromScale(1 - side, 0.14)
	resultSub.Position, resultSub.Size = UDim2.fromScale(side, short and 0.34 or 0.15), UDim2.fromScale(1 - side, short and 0.09 or 0.05)
	local size = math.min(v.Y * (short and 0.78 or 0.5), v.X * 0.45)
	prizeHolder.Size = UDim2.fromOffset(size, size)
	prizeHolder.Position = short and UDim2.fromScale(0.2, 0.5) or UDim2.fromScale(0.5, 0.5)
	Kit.Sprite(prizeHolder, "Radial", UDim2.fromScale(1.35, 1.35), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Tone[prize.Rarity], ImageTransparency = 0.6 })
	energy(prizeHolder, prize.Rarity, UDim2.fromScale(1.25, 1.25), UDim2.fromScale(0.5, 0.5))
	-- 2026-12-20: el guante ganado se ve con su render de Blender, como en la tienda.
	local render = prize.Kind == "Guante" and GloveIcons[item.Id]
	local view = prize.Kind ~= "Guante" and Figure.Create(prizeHolder, prize.Kind, item, UDim2.fromScale(1, 1), { Animated = true })
		or render and cropGlove(new("ImageLabel", { Name = "Icono", BackgroundTransparency = 1, Image = render, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) }, prizeHolder), item.Id)
		or Preview.Create(prizeHolder, item, prize.Kind, size, true)
	view.ZIndex = 4
	for i, b in { equipNow, closeRoll } do
		b.Position = UDim2.fromScale(short and (0.56 + (i - 1) * 0.3) or (0.39 + (i - 1) * 0.22), short and 0.8 or 0.97)
	end
	result.Visible = true
	Kit.Pop(result, 0.7)
	equipConnection = equipNow.Activated:Connect(function()
		if data.Preview then return end
		EquipEvent:FireServer(prize.Kind, prize.Id)
		equipNow.Text = "¡EQUIPADO!"
	end)
end
-- Un pase retroactivo puede entregar varias cajas en el mismo cuadro.
local pendingRolls = {}
local function nextRoll()
	if rollBack.Visible or #pendingRolls == 0 then return end
	spin(table.remove(pendingRolls, 1))
end
CrateShown.OnClientEvent:Connect(function(data)
	table.insert(pendingRolls, data)
	nextRoll()
end)
rollBack:GetPropertyChangedSignal("Visible"):Connect(function()
	if rollBack.Visible then return end
	clear(strip)
	if equipConnection then equipConnection:Disconnect() equipConnection = nil end
	task.defer(nextRoll)
end)
-- Solo Studio: muestra un resultado ficticio, sin compra ni concesión ni persistencia.
if RunService:IsStudio() then
	local preview = new("BindableEvent", { Name = "PreviewCaja" }, rollGui)
	preview.Event:Connect(function(id, rarity)
		local crate = Cosmetics.CrateById[id] or Cosmetics.Crates[1]
		local cells, pool = {}, Cosmetics.Pool(crate, rarity or "Legendario")
		for i = 1, Cosmetics.Roulette.Cells do cells[i] = pool[(i - 1) % #pool + 1] end
		local prize = table.clone(cells[Cosmetics.Roulette.WinnerIndex])
		prize.Rarity = rarity or "Legendario"
		task.spawn(spin, { Crate = crate.Id, Strip = cells, Prize = prize, Preview = true })
	end)
end

---------------------------------------------------------------- equipo (inventario)
local TABS = { { "Guante", "GUANTES" }, { "Aura", "AURAS" }, { "Remate", "REMATES" }, { "Pose", "POSES" }, { "Festejo", "FESTEJOS" }, { "Entrada", "ENTRADAS" } }
local RANK = { Mitico = 1, Legendario = 2, Epico = 3, Raro = 4, Comun = 5 }
local tab, selected, returnTo = "Guante", {}, nil
local fillGrid, fillSide, releaseInventory
local inventory
inventory = Kit.Window(screen("Equipo", 34), "Equipo", "EQUIPO", function(canvas, phone)
	local sw, sh = phone and 196 or 440, phone and 324 or 720
	local k = phone and 17 or 34
	local stop
	local side = box(canvas, phone and 34 or 50, phone and 60 or 140, sw, sh, { Name = "Elegido" })
	local tabButtons = {}
	local gw, gh = phone and 134 or 236, phone and 126 or 204
	for i, info in ipairs(TABS) do
		local b = new("TextButton", { Name = info[1], Text = info[2], TextSize = phone and 12 or 19, Size = phone and UDim2.fromOffset(95, 34) or UDim2.fromOffset(164, 54),
			Position = phone and UDim2.fromOffset(244 + (i - 1) * 100, 60) or UDim2.fromOffset(520 + (i - 1) * 174, 140) }, canvas)
		Kit.Button(b, "Naranja", { Cut = phone and 8 or 12, Glow = 0.5, NoHover = true })
		tabButtons[info[1]] = b
		b.Activated:Connect(function()
			tab = info[1]
			fillGrid()
			fillSide()
		end)
	end
	local grid = phone and scroller(canvas, true, 236, 98, 618, 282, gw, gh, 10) or scroller(canvas, false, 512, 206, 1058, 670, gw, gh, 14)

	local pad = grid:FindFirstChildOfClass("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0,phone and 20 or 29), UDim.new(0,phone and 16 or 24)
	pad.PaddingTop = UDim.new(0,phone and 16 or 24)
	local preview = {}
	releaseInventory = function()
		table.clear(preview)
		if stop then stop() stop = nil end
		clear(grid)
		clear(side)
	end
	-- Panel de la izquierda: tu boxeador con el objeto elegido puesto.
	fillSide = function()
		if not inventory or not inventory.Back.Visible then return end
		if stop then stop() stop = nil end
		if preview.model then preview.model.Parent = nil end
		clear(side)
		local item = selected[tab] or Cosmetics.Item(tab, equippedId(tab))
		local rarity = item.Rarity
		Kit.Skin(side, "Marco" .. rarity, { Cut = sw * 0.06, Glow = rarity == "Comun" and 0.4 or 0.9 })
		text(side, Kit.Upper(item.Name), k * 0.8, White, sw * 0.06, sh * 0.035, sw * 0.88, k)
		text(side, rarityName(rarity), k * 0.6, Tone[rarity], 0, sh * 0.035 + k * 1.05, sw, k * 0.7)
		local stage = box(side, sw * 0.04, sh * 0.14, sw * 0.92, sh * 0.69)
		Kit.Sprite(stage, "Radial", UDim2.fromScale(1.25, 1.05), { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), ScaleType = Enum.ScaleType.Stretch, ImageColor3 = Tone[rarity], ImageTransparency = 0.72 })
		if tab == "Guante" then energy(stage, rarity, UDim2.fromScale(1.06, 1.06), UDim2.fromScale(0.5, 0.5)) end
		local view
		view, stop = Figure.Create(stage, tab, item, UDim2.fromScale(1, 1), { Animated = true, Distance = 1.14, Reuse = preview, Glove = tab == "Guante" and item or Cosmetics.Item("Guante", equippedId("Guante")) })
		view.ZIndex = 4
		local has, on = owned()[tab][item.Id], item.Id == equippedId(tab)
		if not has then
			local crate = item.OnlyCrate and Cosmetics.CrateById[item.OnlyCrate]
			text(side, item.Pase and "Del pase de temporada (premium)" or crate and "Solo en la " .. crate.Name or "Sale en las cajas", k * 0.46, UI.Muted, 0, sh * 0.795, sw, k * 0.6)
		end
		local b = new("TextButton", { Name = "Accion", Text = on and "EQUIPADO" or has and "EQUIPAR" or item.Pase and "VER PASE" or "VER CAJAS", TextSize = k * 0.8, Position = UDim2.fromOffset(sw * 0.12, sh * 0.85),
			Size = UDim2.fromOffset(sw * 0.76, sh * 0.11) }, side)
		Kit.Button(b, on and "Verde" or has and "Naranja" or "Azul", { Cut = k * 0.45, Glow = 0.6 })
		b.Activated:Connect(function()
			if not has then
				returnTo = "tienda"
				local wanted = item.Pase and "Temporada" or "Cajas"
				shopTab = wanted
				inventory.Close()
			elseif not on then
				EquipEvent:FireServer(tab, item.Id)
			end
		end)
	end
	fillGrid = function()
		if not inventory or not inventory.Back.Visible then return end
		clear(grid)
		local mine, wearing = owned(), equippedId(tab)
		for i, item in ipairs(Cosmetics[Cosmetics.KindInfo[tab].Items]) do
			local has, on = mine[tab][item.Id], item.Id == wearing
			local card = itemCard(grid, tab, item, gw, gh, { Equipment = true, Silhouette = not has, Glow = on and 0.5 or 0.12 })
			card.LayoutOrder = (on and 0 or has and 1000 or 10000) + RANK[item.Rarity] * 100 + i
			if on then
				-- 2026-12-20: la etiqueta va dentro de la tarjeta (antes salía por arriba).
				-- Píldora verde lisa (sin piel: en celular la sombra de la piel cruzaba el texto).
				local th = gh * (phone and 0.12 or 0.1)
				local tag = box(card, gw * 0.18, gh * 0.055, gw * 0.64, th, { Name = "Equipado", ZIndex = 5, BackgroundTransparency = 0, BackgroundColor3 = Tone.Verde })
				Kit.Corner(tag, UDim.new(0.5, 0))
				Kit.Gradient(tag, Tone.Verde:Lerp(White, 0.2), Tone.Verde:Lerp(Color3.new(), 0.2), 90)
				text(tag, "EQUIPADO", th * 0.62, White, 0, 0, gw * 0.64, th, { ZIndex = 6 })
			elseif not has then
				Kit.Sprite(card, "Candado", gh * 0.2, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -gw * 0.06, 0, gh * 0.06), ZIndex = 6 })
			end
			local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, card)
			hit.Activated:Connect(function()
				selected[tab] = item
				fillSide()
			end)
		end
		for kind, b in pairs(tabButtons) do
			Kit.SetSkin(b, kind == tab and "BotonNaranja" or "VidrioAcero", kind == tab and 0.5 or 0)
			b.TextColor3 = kind == tab and White or UI.Muted
		end
	end
	if inventory then
		fillGrid()
		fillSide()
	end
end)
inventory.Back:GetPropertyChangedSignal("Visible"):Connect(function()
	if not inventory.Back.Visible then releaseInventory() end
end)
local function openInventory()
	inventory.Open()
	fillGrid()
	fillSide()
end
-- Abre el equipo en un objeto (desde la tienda o el contenido de una caja); al cerrar se regresa a donde estaba.
function showItem(kind, item, from)
	tab, selected[kind], returnTo = kind, item, from
	shop.Back.Visible, detail.Back.Visible = false, false
	openInventory()
end
inventory.OnClose = function()
	table.clear(selected)
	local to = returnTo
	returnTo = nil
	if to == "contenido" then showDetail(detailCrate) elseif to then openShop(shopTab) end
end
for _, info in ipairs(Cosmetics.Kinds) do
	player:GetAttributeChangedSignal(info.Attr):Connect(function()
		fillGrid()
		fillSide()
	end)
end
player:GetAttributeChangedSignal("Inventario"):Connect(function()
	fillGrid()
	fillSide()
end)
invButton.Activated:Connect(openInventory)
-- Solo Studio: abre una ventana para revisarla (en el simulador de celular no llegan los clics automáticos).
if RunService:IsStudio() then
	new("BindableEvent", { Name = "PreviewVentana" }, rollGui).Event:Connect(function(name, kind)
		if name == "VerObjeto" and inventory.Back.Visible then
			local item = Cosmetics.Item(tab, kind)
			if item then selected[tab] = item fillSide() end
			return
		end
		shop.Back.Visible, detail.Back.Visible, inventory.Back.Visible, rollBack.Visible = false, false, false, false
		if name == "Tienda" then openShop(kind or "Cajas")
		elseif name == "Contenido" then showDetail(Cosmetics.CrateById[kind] or Cosmetics.Crates[1])
		elseif name == "Equipo" then
			tab = kind or "Guante"
			openInventory()
		end
	end)
end

-- El mostrador de la tienda en el lobby abre esta misma ventana (ProximityPrompt «TiendaCajas»).
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	if prompt.Name == "TiendaCajas" then openShop("Cajas") end
end)

-- El puesto del lobby (LobbyPlaza → «ZonaTienda») abre la tienda al acercarte: una vez por visita; se vuelve a
-- armar al alejarte unos pasos. Con E en el mostrador se puede volver a abrir sin salir.
task.spawn(function()
	local zone, inside, nextLook = nil, false, 0
	while true do
		task.wait(0.25)
		if not (zone and zone.Parent) and os.clock() >= nextLook then
			nextLook = os.clock() + 3
			local gym = workspace:FindFirstChild("GymFromRepo")
			local plaza = gym and gym:FindFirstChild("PlazaLobby")
			zone = plaza and plaza:FindFirstChild("ZonaTienda", true)
		end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if zone and zone.Parent and root then
			local offset = root.Position - zone.Position
			local distance = Vector3.new(offset.X, 0, offset.Z).Magnitude
			local radius = zone:GetAttribute("RadioTienda") or 6
			if not inside and distance < radius and math.abs(offset.Y) < 8 then
				inside = true
				openShop("Cajas")
			elseif inside and distance > radius + 3 then
				inside = false
			end
		end
	end
end)

-- EQUIPO y CAJAS se esconden al pelear y, en celular, al usar un aparato (ahí van sus botones).
local function showButtons()
	local character = player.Character
	local fighting = character and character:GetAttribute("EnPelea") == true
	buttons.Visible = not fighting and not (player:GetAttribute("Aparato") and game:GetService("UserInputService").TouchEnabled)
end
player:GetAttributeChangedSignal("Aparato"):Connect(showButtons)

-- Al empezar una pelea se cierran la tienda y el equipo (la ruleta en curso sigue).
local function watchFight(character)
	character:GetAttributeChangedSignal("EnPelea"):Connect(function()
		if character:GetAttribute("EnPelea") == true then
			returnTo = nil
			shop.Back.Visible, detail.Back.Visible, inventory.Back.Visible = false, false, false
		end
		showButtons()
	end)
	showButtons()
end
if player.Character then watchFight(player.Character) end
player.CharacterAdded:Connect(watchFight)
