-- Ofertas (2026-12-18): temporizador visible de los boosts x2, avisos de compra y efecto de las porras sobre el ring.
-- Solo muestra: compras y entregas las decide el servidor (MonetizationService).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local Audio = require(ReplicatedStorage:WaitForChild("PresentationAudio"))
local M = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Monetizacion"))
local Tone = Kit.Tone
local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local White = Color3.new(1, 1, 1)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "OfertasHUD", false, 8
gui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------------------- temporizador de boosts (junto a las monedas)
local row = Instance.new("Frame")
row.Name, row.AnchorPoint, row.BackgroundTransparency = "Boosts", Vector2.new(1, 0), 1
row.Size, row.Parent = UDim2.fromOffset(300, 46), gui
local layout = Instance.new("UIListLayout")
layout.FillDirection, layout.HorizontalAlignment, layout.Padding = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, UDim.new(0, 8)
layout.Parent = row
Kit.Adapt(row, function(phone, unit)
	-- A la izquierda de la pastilla de monedas (268 antes de escalar).
	row.Position = UDim2.new(1, -((phone and 6 or 10) + 268 * (phone and 0.46 or 0.77) + 12) * unit, 0, (phone and 5 or 13) * unit)
end, 0.66)
local pills = {}
local function pill(name, icon, attr)
	local p = Instance.new("Frame")
	p.Name, p.Size, p.Visible = name, UDim2.fromOffset(140, 46), false
	Kit.Skin(p, "VidrioOro", { Cut = 10, Glow = 0.4 })
	p.Parent = row
	Kit.Sprite(p, icon, 30, { Position = UDim2.fromOffset(5, 8), ZIndex = 3 })
	Kit.Text(p, "x2", 16, Tone.Verde, { Position = UDim2.fromOffset(40, 2), Size = UDim2.fromOffset(30, 22), ZIndex = 4 })
	local t = Kit.Text(p, "", 20, White, { Position = UDim2.fromOffset(38, 19), Size = UDim2.fromOffset(96, 24), ZIndex = 4 })
	pills[attr] = { frame = p, label = t }
end
pill("Monedas", "Moneda", "BoostMonedasHasta")
pill("Entreno", "CoronaRoja", "BoostEntrenoHasta") -- x2 XP del pase (2026-12-21)
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.25 then return end
	acc = 0
	local now = workspace:GetServerTimeNow()
	local fighting = player:GetAttribute("EnPelea") == true
	for attr, p in pairs(pills) do
		local left = (player:GetAttribute(attr) or 0) - now
		local show = left > 0 and not fighting
		if show and not p.frame.Visible then Kit.Pop(p.frame, 0.6) end
		p.frame.Visible = show
		if show then
			p.label.Text = string.format("%d:%02d", math.floor(left / 60), math.floor(left % 60))
			p.label.TextColor3 = left < 60 and Tone.Rojo or White
		end
	end
end)

---------------------------------------------------------------- avisos (compras y misiones)
local queue, showing = {}, false
local function toast(text, color)
	table.insert(queue, { text, color })
	if showing then return end
	showing = true
	task.spawn(function()
		while #queue > 0 do
			local item = table.remove(queue, 1)
			local frame = Instance.new("Frame")
			frame.Name, frame.AnchorPoint = "Aviso", Vector2.new(0.5, 0)
			-- En pelea va más abajo para no tapar las barras de vida.
			frame.Position = player:GetAttribute("EnPelea") and UDim2.new(0.5, 0, 0.27, 0) or UDim2.new(0.5, 0, 0, 96)
			frame.Size = UDim2.fromOffset(560, 54)
			Kit.Skin(frame, "VidrioOro", { Cut = 12, Glow = 0.7 })
			frame.Parent = gui
			Kit.AutoScale(frame)
			Kit.Text(frame, item[1], 22, item[2] or Tone.Oro, { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), TextScaled = true, ZIndex = 3 })
			Kit.Pop(frame, 0.7)
			Audio.Play("UI", nil, 2)
			task.wait(2.6)
			Kit.Hide(frame, 0.25)
			task.wait(0.3)
			frame:Destroy()
		end
		showing = false
	end)
end
Remotes:WaitForChild("AvisoCompra").OnClientEvent:Connect(function(text) if type(text) == "string" then toast(text) end end)
-- Avisos del propio cliente (2026-12-21: botón TORNEOS y portal del torneo): OfertasHUD.AvisoLocal:Fire(texto).
local localNotice = Instance.new("BindableEvent")
localNotice.Name, localNotice.Parent = "AvisoLocal", gui
localNotice.Event:Connect(function(text) if type(text) == "string" then toast(text) end end)

---------------------------------------------------------------- porras: confeti, fuegos y aplausos sobre el ring
local CONFETTI = "rbxasset://textures/particles/sparkles_main.dds"
local function emitter(parent, color, rate, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate = CONFETTI, ColorSequence.new(color), 0
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(2.4, 3.4), NumberRange.new(4, 9), Vector2.new(70, 70)
	e.Acceleration, e.Drag = Vector3.new(0, -9, 0), 1.2
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0.6) })
	e.Squash = NumberSequence.new(0.6) -- tiras de papel, no puntos
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-260, 260)
	e.LightEmission, e.Transparency = 0.25, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) })
	for k, v in pairs(props or {}) do e[k] = v end
	e.Parent = parent
	return e
end
local function porra(kind, position, from, ringName, text)
	local spec = M.Porra[kind]
	if typeof(position) ~= "Vector3" or not spec then return end
	local anchor = Instance.new("Part")
	anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = "Porra", true, false, false, false
	anchor.Transparency, anchor.Size, anchor.Position = 1, Vector3.new(20, 1, 20), position + Vector3.new(0, 16, 0)
	anchor.Parent = workspace
	Debris:AddItem(anchor, spec.Seconds + 4)
	Audio.Play(spec.Sound, position)
	local mobile = Kit.IsPhone()
	local amount = math.floor((spec.Confetti or 0) * (mobile and 0.5 or 1))
	if amount > 0 then
		local per = math.max(1, math.floor(amount / #spec.Colors))
		for _, color in ipairs(spec.Colors) do
			local e = emitter(anchor, color, 0, { EmissionDirection = Enum.NormalId.Bottom })
			-- Sale en ráfagas durante unos segundos.
			task.spawn(function()
				for _ = 1, 4 do
					e:Emit(math.ceil(per / 4))
					task.wait(spec.Seconds / 5)
				end
			end)
		end
	end
	for i = 1, spec.Fireworks or 0 do
		task.delay(0.4 + i * 0.7, function()
			if not anchor.Parent then return end
			local burst = Instance.new("Attachment")
			burst.Position = Vector3.new(math.random(-8, 8), math.random(-2, 6), math.random(-8, 8))
			burst.Parent = anchor
			local e = emitter(burst, spec.Colors[(i - 1) % #spec.Colors + 1], 0, { SpreadAngle = Vector2.new(180, 180), Speed = NumberRange.new(10, 16),
				Lifetime = NumberRange.new(0.8, 1.3), Drag = 3, Acceleration = Vector3.new(0, -4, 0), LightEmission = 0.8 })
			e:Emit(mobile and 18 or 36)
		end)
	end
	local who = type(from) == "string" and from or "Alguien"
	local name = M.Products["Porra" .. kind] and M.Products["Porra" .. kind].Name or kind
	-- 2026-12-28: el servidor arma el aviso («¡X mandó CONFETI al Ring 3 para Y!»); si no viene, el de antes.
	toast(type(text) == "string" and text or ("¡" .. who .. " mandó " .. name .. (type(ringName) == "string" and (" al " .. ringName) or "") .. "!"), Tone.Oro)
end
Remotes:WaitForChild("Porra").OnClientEvent:Connect(porra)
