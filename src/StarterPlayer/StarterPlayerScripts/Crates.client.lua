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
local TiendaUI = require(ReplicatedStorage:WaitForChild("TiendaUI")) -- pestañas OFERTAS, PASES y TEMPORADA (2026-12-18)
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
local function itemIcon(parent, kind, item, x, y, w, h, options)
	local holder = box(parent, x, y, w, h)
	local dark = options.Silhouette
	local image = options.Roll and kind == "Guante" and GloveIcons[item.Id]
	if image then
		if not dark then energy(holder, item.Rarity, UDim2.fromScale(1.34, 1.34), UDim2.fromScale(0.5, 0.5)) end
		local sprite = new("ImageLabel", { Name = "Icono", AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			Image = image, ScaleType = Enum.ScaleType.Fit, ZIndex = 3, ImageColor3 = dark and Color3.fromRGB(14, 16, 24) or White }, holder)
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
	local square = math.min(w * 0.86, h * (options.Roll and 0.61 or 0.7))
	local function draw()
		return itemIcon(card, kind, item, (w - square) / 2, h * 0.06, square, square, options)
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
		if spec[4] then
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
local requested = false
local shopContext = { new = new, box = box, text = text, clear = clear, itemIcon = itemIcon, owned = owned, say = function(m) say(m) end,
	close = function() shop.Close() end }
local function drawShopTabs(canvas, phone)
	local W = phone and 874 or 1600
	local bw, bh, gap = phone and 150 or 250, phone and 30 or 50, phone and 8 or 16
	local left = (W - #SHOP_TABS * bw - (#SHOP_TABS - 1) * gap) / 2
	for i, info in ipairs(SHOP_TABS) do
		local on = info[1] == shopTab
		local b = new("TextButton", { Name = "Pestana" .. info[1], Text = info[2], TextSize = phone and 15 or 22, Position = UDim2.fromOffset(left + (i - 1) * (bw + gap), phone and 44 or 94),
			Size = UDim2.fromOffset(bw, bh) }, canvas)
		Kit.Button(b, info[3], { Cut = bh * 0.24, Glow = on and 0.6 or 0, NoHover = true })
		if not on then
			Kit.SetSkin(b, "VidrioAcero", 0)
			b.TextColor3 = UI.Muted
		end
		b.Activated:Connect(function()
			if shopTab ~= info[1] then
				shopTab = info[1]
				shop.Redraw()
			end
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
local function crateArt(parent,crate,x,y,w,h)
 local skin=CrateSkin[crate.Id]
 local icon=Kit.Sprite(parent,skin[3],UDim2.fromOffset(w,h),{Position=UDim2.fromOffset(x,y),ZIndex=4})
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
local function drawCrates(canvas,phone,list)
 local W,H=phone and 874 or 1600,phone and 402 or 900
 local C=Color3.fromRGB
 local left,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
 local blue,muted=C(55,136,255),C(197,207,221)
 local function label(p,v,x,y,w,h,c,align,slant)
  local l=text(p,v,h*H*.86,c or White,x*W,y*H,w*W,h*H,{TextXAlignment=align or left})
  if slant then l.FontFace=Font.new(Font.fromEnum(Enum.Font.GothamBlack).Family,Enum.FontWeight.Heavy,Enum.FontStyle.Italic) end
  Kit.TextStroke(l,UI.Ink,phone and 1 or 1.7)
  return l
 end
 local function rect(p,x,y,w,h,c,t)
  return box(p,x*W,y*H,w*W,h*H,{BorderSizePixel=0,BackgroundColor3=c,BackgroundTransparency=t or 0})
 end
 local function slashes(x,y,c)
  for j=0,1 do rect(canvas,x+j*.014,y,.008,.041,c).Rotation=25 end
 end
 local function button(name,x,y,w,h)
  local b=new("TextButton",{Name=name,Text="",Position=UDim2.fromOffset(x*W,y*H),Size=UDim2.fromOffset(w*W,h*H),BackgroundColor3=C(25,32,44),BorderSizePixel=0},canvas)
  Kit.Corner(b,UDim.new(0,H*.016))
  Kit.Stroke(b,C(118,129,145),phone and 1 or 2,.4)
  local press=new("UIScale",{Scale=1},b)
  local function bounce(active)
   TweenService:Create(press,TweenInfo.new(active and .055 or .16,Enum.EasingStyle.Quad),{Scale=active and .96 or 1}):Play()
  end
  b.MouseButton1Down:Connect(function() bounce(true) end)
  b.MouseButton1Up:Connect(function() bounce(false) end)
  b.MouseLeave:Connect(function() bounce(false) end)
  return b
 end
 local current=list[1]
 for _,v in list do if v.Id==selectedCrate then current=v end end
 if not current then
  label(canvas,"Cajas no disponibles en tu región. Consulta Ofertas.",.12,.43,.76,.07,White,Enum.TextXAlignment.Center)
  return
 end
 selectedCrate=current.Id
 rect(canvas,.312,.20,.001,.75,muted,.55)
 for i,v in list do
  local b=button(v.Id,.031,.209+.188*(i-1),.264,.161)
  local on=v==current
  Kit.Gradient(b,on and C(28,58,103) or C(35,42,54),on and C(12,36,71) or C(16,21,31),100)
  if on then Kit.Stroke(b,blue,phone and 2 or 4) end
  crateArt(b,v,.005*W,.015*H,.087*W,.128*H)
  rect(b,.091,.027,.001,.108,muted,.42)
  label(b,Kit.Upper((v.Name:gsub("^Caja ",""))),.102,.021,.155,.054,White,left,true)
  local price=v.Premium and (v.RobuxPrice.." R$") or (v.Price.." monedas")
  label(b,price,.102,.081,.151,.041,v.Premium and White or Tone.Oro)
  if v.Premium and (v.ProductId or 0)==0 then label(b,"Próximamente",.102,.12,.16,.035,muted) end
  b.Activated:Connect(function()
   if not on then selectedCrate=v.Id shop.Redraw() end
  end)
 end
 if table.find(list,Cosmetics.CrateById.leyenda) then
  rect(canvas,.033,.809,.256,.002,muted,.55)
  slashes(.043,.844,Tone.Oro)
  label(canvas,"EXCLUSIVOS LEYENDA",.077,.84,.217,.046,White,left,true)
  label(canvas,shortDate(Season.Starts).." – "..shortDate(Season.Ends).."  ·  "..Season.Id,.039,.897,.252,.039,muted)
 end
 slashes(.346,.212,blue)
 label(canvas,Kit.Upper(current.Name),.384,.192,.34,.074,White,left,true)
 local see=button("Ver",.756,.202,.201,.061)
 label(see,"VER CONTENIDO  ›",0,.005,.2,.05,muted,Enum.TextXAlignment.Center)
 see.Activated:Connect(function() showDetail(current) end)
 Kit.Sprite(canvas,"Radial",UDim2.fromOffset(W*.35,H*.38),{Position=UDim2.fromOffset(W*.313,H*.255),ImageColor3=blue,ImageTransparency=.28})
 crateArt(canvas,current,.335*W,.268*H,.303*W,.327*H)
 slashes(.657,.285,Tone.Oro)
 label(canvas,"PROBABILIDADES",.695,.275,.26,.055,White,left,true)
 for i,r in Cosmetics.RarityOrder do
  local y=.34+(i-1)*.052
  rect(canvas,.651,y,.305,.002,muted,.55)
  Kit.Corner(rect(canvas,.655,y+.012,.017,.03,Tone[r]),UDim.new(.2,0))
  label(canvas,Cosmetics.Rarities[r].Name,.686,y+.003,.17,.046)
  label(canvas,pct(current.Odds[r] or 0),.85,y+.003,.103,.046,White,right)
 end
 rect(canvas,.338,.611,.621,.002,muted,.55)
 for i,g in ipairs(samples(current)) do
  local b=button(g.Id,.337+(i-1)*.127,.635,.115,.184)
  Kit.Gradient(b,C(41,48,61),C(14,22,34),90)
  -- Mismos moldes, mapas y detalles que el guante equipado. Iluminación de estudio sin quemar el oro.
  local view=Preview.Create(b,g,"Guante",H*.115)
  view.AnchorPoint,view.Position,view.ZIndex=Center,UDim2.fromScale(.5,.35),3
  view.Ambient,view.LightColor=C(143,146,156),C(225,218,213)
  view.CurrentCamera.FieldOfView=20
  for _,material in view:GetDescendants() do
   if material:IsA("SurfaceAppearance") then material.EmissiveStrength=0 end
  end
  label(b,g.Name:gsub("^Guantes de[l]? ",""):gsub("^Guantes ",""),.004,.125,.107,.045,White,Enum.TextXAlignment.Center)
  rect(b,.002,.174,.111,.01,Tone[g.Rarity])
  b.Activated:Connect(function() showItem("Guante",g,"tienda") end)
 end
 local premium=current.Premium
 local soon=premium and (current.ProductId or 0)==0
 local coins=player:GetAttribute("Monedas") or 0
 local ratio=premium and 0 or math.clamp(coins/current.Price,0,1)
 if not premium then
  label(canvas,Kit.Number(coins).." / "..Kit.Number(current.Price).." monedas",.337,.852,.36,.045)
  local meter=rect(canvas,.337,.909,.362,.033,C(36,44,58))
  Kit.Corner(meter,UDim.new(.22,0))
  Kit.Stroke(meter,muted,phone and 1 or 2)
  if ratio>0 then
   local fill=rect(meter,0,0,.362*ratio,.033,Tone.Oro)
   Kit.Corner(fill,UDim.new(.22,0))
   Kit.Gradient(fill,C(255,230,125),C(204,132,26),90)
  end
 else
  label(canvas,current.RobuxPrice.." Robux",.338,.865,.365,.064,Tone.Oro)
 end
 local buy=button("Comprar",.722,.86,.236,.087)
 local off=soon or (not premium and ratio<1)
 Kit.Gradient(buy,off and C(104,111,127) or C(48,205,115),off and C(58,65,80) or C(14,105,65),90)
 label(buy,soon and "PRÓXIMAMENTE" or premium and "COMPRAR" or "ABRIR  ·  "..current.Price,.007,.012,premium and .222 or .19,.063,off and muted or White,Enum.TextXAlignment.Center,true)
 if not premium then Kit.Sprite(buy,"Moneda",.055*H,{AnchorPoint=Center,Position=UDim2.fromScale(.91,.5),ZIndex=6}) end
 if not off then
  buy.Activated:Connect(function()
   local result=open(current)
   if result then shop.Back.Visible=false spin(result) end
  end)
 end
end
shop = Kit.Window(screen("Cajas", 30), "TiendaCajas", "TIENDA", function(canvas, phone)
	if not requested then return end
	local W = phone and 874 or 1600
	drawShopTabs(canvas, phone)
 canvas.Titulo.Text=shopTab=="Cajas" and "TIENDA DE CAJAS" or "TIENDA  /  "..Kit.Upper(shopTab)
 noticeLabel = text(canvas, "", phone and 14 or 20, Tone.Oro, 0, phone and 386 or 872, W, phone and 16 or 24, { ZIndex = 30 })
	if shopTab ~= "Cajas" then
		TiendaUI[shopTab](shopContext, canvas, phone)
		return
	end
	local list = {}
	for _, crate in ipairs(Cosmetics.Crates) do
		-- Las de Robux, solo si PolicyService las permite. La básica se oculta igual donde están prohibidas si las
		-- monedas se pueden comprar con Robux (atributo CajaBasicaPermitida, lo calcula el servidor).
		local allowed = crate.Premium and player:GetAttribute("CajasPagadasPermitidas") == true
			or not crate.Premium and player:GetAttribute("CajaBasicaPermitida") ~= false
		if allowed then table.insert(list, crate) end
	end
	drawCrates(canvas,phone,list)
end)
player:GetAttributeChangedSignal("Monedas"):Connect(function()
 if shop.Back.Visible and shopTab=="Cajas" then shop.Redraw() end
end)
player:GetAttributeChangedSignal("CajasPagadasPermitidas"):Connect(shop.Redraw)
player:GetAttributeChangedSignal("CajaBasicaPermitida"):Connect(shop.Redraw)
-- Abre la tienda en una pestaña (también lo pide el servidor: p. ej. la puerta de la sala VIP sin pase).
local function openShop(tabName)
	requested = true
	if not tabName then tabName="Cajas" end
	if tabName ~= shopTab or tabName=="Cajas" or not shop.Back.Visible then
		shopTab = tabName
		shop.Redraw()
	end
	shop.Open()
end
shop.Back:GetPropertyChangedSignal("Visible"):Connect(function()
	if not shop.Back.Visible and shopTab == "Cajas" and requested then
		requested = false
		shop.Redraw()
	end
end)
shopButton.Activated:Connect(function() openShop() end)
seasonButton.Activated:Connect(function() openShop("Temporada") end)
Remotes:WaitForChild("AbrirTienda").OnClientEvent:Connect(function(tabName) openShop(tabName) end)
local redrawPending = false
-- Lo que cambia en las pestañas nuevas se vuelve a dibujar si están abiertas.
for _, attr in ipairs({ "TemporadaXP", "TemporadaPremium", "TemporadaLibre", "TemporadaPago", "MisionesProgreso", "MisionesHechas", "MisionesIds",
	"TituloDesbloqueado", "Titulo", "ColorNombre", "PaseVIP", "PaseMonedasX2", "Inventario" }) do
	player:GetAttributeChangedSignal(attr):Connect(function()
		if not shop.Back.Visible or shopTab == "Cajas" or redrawPending then return end
		redrawPending = true
		task.defer(function()
			redrawPending = false
			if shop.Back.Visible and shopTab ~= "Cajas" then shop.Redraw() end
		end)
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
	local w, h = phone and 124 or 232, phone and 120 or 206
	local list = phone and scroller(canvas, true, 34, 76, 814, 318, w, h, 9) or scroller(canvas, false, 50, 148, 1510, 730, w, h, 15)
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
				local card = itemCard(list, entry.Kind, item, w, h)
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
local rollBack = new("Frame", { Name = "Ruleta", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(4, 6, 12), BackgroundTransparency = 0.14, BorderSizePixel = 0, Visible = false, Active = true }, rollGui)
Kit.WatchWindow(rollBack)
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
-- La caja dibujada tiembla cada vez más, crece y revienta en un destello de su color.
local function opening(crate)
	window.Visible, marker.Visible, skip.Visible = false, false, false
	local skin = CrateSkin[crate.Id] or CrateSkin.basica
	local size = math.min(camera.ViewportSize.Y * 0.62, 520)
	local glow = Kit.Sprite(rollBack, "Radial", size * 1.9, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ImageColor3 = Tone[skin[2]], ImageTransparency = 0.5 })
	local art = Kit.Sprite(rollBack, skin[3], size, { AnchorPoint = Center, Position = UDim2.fromScale(0.5, 0.48), ZIndex = 3 })
	local C = Cosmetics.Opening
	local started = os.clock()
	while os.clock() - started < C.ShakeSeconds do
		local k = (os.clock() - started) / C.ShakeSeconds
		art.Rotation = math.sin(os.clock() * 55) * math.deg(C.ShakeRadians) * 2 * k
		glow.ImageTransparency = 0.55 - 0.35 * k
		RunService.RenderStepped:Wait()
	end
	art.Rotation = 0
	TweenService:Create(art, TweenInfo.new(C.OpenSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.fromOffset(size * 1.35, size * 1.35) }):Play()
	task.wait(C.OpenSeconds)
	flashFrame.BackgroundColor3, flashFrame.BackgroundTransparency = Tone[skin[2]], 0.1
	TweenService:Create(flashFrame, TweenInfo.new(C.FlashSeconds), { BackgroundTransparency = 1 }):Play()
	play(TICK, 0.65, 0.7)
	art:Destroy()
	glow:Destroy()
	window.Visible, marker.Visible, skip.Visible = true, true, true
end
spin = function(data)
	clear(strip)
	clear(prizeHolder)
	local crate = Cosmetics.CrateById[data.Crate] or Cosmetics.Crates[1]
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
	local view = prize.Kind ~= "Guante" and Figure.Create(prizeHolder, prize.Kind, item, UDim2.fromScale(1, 1), { Animated = true })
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
	local gw, gh = phone and 140 or 247, phone and 132 or 202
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
	local grid = phone and scroller(canvas, true, 236, 98, 618, 296, gw, gh, 10) or scroller(canvas, false, 512, 206, 1058, 676, gw, gh, 14)

	releaseInventory = function()
		if stop then stop() stop = nil end
		clear(grid)
		clear(side)
	end
	-- Panel de la izquierda: tu boxeador con el objeto elegido puesto.
	fillSide = function()
		if not inventory or not inventory.Back.Visible then return end
		if stop then stop() stop = nil end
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
		view, stop = Figure.Create(stage, tab, item, UDim2.fromScale(1, 1), { Animated = true, Distance = 1.1, Glove = tab == "Guante" and item or nil })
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
			local card = itemCard(grid, tab, item, gw, gh, { Silhouette = not has, Glow = on and 1 or 0.2 })
			card.LayoutOrder = (on and 0 or has and 1000 or 10000) + RANK[item.Rarity] * 100 + i
			if on then
				local tag = box(card, gw * 0.18, -gh * 0.06, gw * 0.64, gh * 0.14, { ZIndex = 5 })
				Kit.Skin(tag, "BotonVerde", { Cut = phone and 5 or 7 })
				text(tag, "EQUIPADO", gh * 0.065, White, 0, 0, gw * 0.64, gh * 0.14, { ZIndex = 6 })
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
