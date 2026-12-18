-- Presentación VS observando el estado autoritativo del ring; solo visual.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Tags = game:GetService("CollectionService")
local Tween = game:GetService("TweenService")
local Kit = require(RS.UIKit)
local Audio = require(RS.PresentationAudio)
local Settings = require(RS.Config.Presentation).VS
local Intro = require(RS.Config.Fight).Intro
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "FightIntro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 39
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local Style = require(RS.Config.Fight).Display
local Figure = require(RS.CosmeticFigure)
local function rivalOf(ring)
	local second = ring:GetAttribute("Jugador2")
	if second then
		local otherId = second == player.UserId and ring:GetAttribute("Jugador") or second
		local other = game:GetService("Players"):GetPlayerByUserId(otherId or 0)
		local name = second == player.UserId and ring:GetAttribute("NombreJugador") or ring:GetAttribute("Rival")
		return other and other.Character, name or "Rival", other and (other:GetAttribute("Rango") or "Novato")
	end
	local fighters = ring:FindFirstChild("Peleadores")
	local best = fighters and fighters:FindFirstChild("Rival")
	return best, ring:GetAttribute("Rival") or "Rival", best and best:GetAttribute("Rango") or "SPARRING"
end
local Ink, Paper, Mint, Red = Style.Ink, Style.Paper, Style.Mint, Style.Red
local U = UDim2.fromScale
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
local function block(parent, pos, size, color, z)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Position, f.Size, f.BackgroundColor3, f.ZIndex, f.Parent = pos, size, color, z, parent
	return f
end
local function text(parent, value, pos, size, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text, l.Position, l.Size, l.TextScaled = value, pos, size, true
	l.Font, l.TextColor3, l.ZIndex, l.Parent = Enum.Font.GothamBlack, color or Paper, 6, parent
	return l
end
local shade = block(gui, U(0, 0), U(1, 1), Ink, 1)
local cards = {}
for i = 1, 2 do
	local left = i == 1
	local tone = left and Mint or Red
	local card = block(shade, U(0, 0), U(0.5, 0.885), tone, 2)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Name = left and "Jugador" or "Rival"
	local stripes = Instance.new("UIGradient")
	stripes.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(194, 193, 209))
	stripes.Rotation = left and 75 or 115
	stripes.Parent = card
	for j = 0, 18 do
		local stripe = block(card, U(j / 19, 0.48), U(0.018, 1.65), Ink, 2)
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.Rotation = 32
		stripe.BackgroundTransparency = 0.945
	end
	local plate = block(card, U(left and 0.08 or 0.31, 0.71), U(0.61, 0.22), Ink, 5)
	plate.Rotation = -3
	local name = text(plate, "", U(0.06, 0.31), U(0.88, 0.58))
	local rank = text(plate, "", U(0.06, 0.08), U(0.88, 0.21), tone)
	cards[i] = { frame = card, name = name, rank = rank }
end
-- Separación oblicua con el mismo ángulo en las dos esquinas.
for i = 1, 2 do
	local split = block(shade, U(0.5, 0.442), U(0.22, 1.45), i == 1 and Mint or Red, 3)
	split.AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0.5)
	split.Rotation = 14
	-- Girar sobre el centro de la pantalla.
	split.Size = U(0.18, 1.5)
	split.AnchorPoint = Vector2.new(0.5, 0.5)
	local mask = Instance.new("UIGradient")
	mask.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, i - 1),
		NumberSequenceKeypoint.new(0.499, i - 1),
		NumberSequenceKeypoint.new(0.501, 2 - i),
		NumberSequenceKeypoint.new(1, 2 - i),
	})
	mask.Parent = split
end
local divider = block(shade, U(0.5, 0.442), U(0.012, 1.6), Ink, 4)
divider.AnchorPoint = Vector2.new(0.5, 0.5)
divider.Rotation = 14
local vs = text(shade, "VS", U(0.5, 0.44), UDim2.fromOffset(176, 105))
vs.TextScaled, vs.TextSize = false, 100
vs.AnchorPoint = Vector2.new(0.5, 0.5)
local emphasis = Instance.new("UIScale", vs)
local function fitVS()
	emphasis.Scale = math.min(gui.AbsoluteSize.X / 840, gui.AbsoluteSize.Y / 420)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitVS)
fitVS()
vs.Rotation = -10
vs.ZIndex = 8
Kit.TextStroke(vs, Ink, 6)
local foot = block(shade, U(0, 0.885), U(1, 0.115), Ink, 7)
local ringText = text(foot, "", U(0.04, 0.28), U(0.52, 0.44))
ringText.TextXAlignment = Enum.TextXAlignment.Left
ringText.ZIndex = 8
local function portraits(ring)
	local other, _, rank = rivalOf(ring)
	for i, card in ipairs(cards) do
		local fighter = if i == 1 then player.Character else other
		if fighter and card.source ~= fighter then
			if card.view then
				card.view:Destroy()
			end
			card.view = Figure.Portrait(card.frame, fighter, i == 2, false)
			if card.view then
				card.view.ZIndex = 4
				card.view.Position = U(i == 1 and -0.05 or 0.05, 0.05)
				card.view.Size = U(1, 0.95)
				card.source = fighter
			end
		end
	end
	cards[2].rank.Text = "RIVAL   /   " .. Kit.Upper(rank or "SPARRING")
end
local banner = text(gui, "", U(0.12, 0.79), U(0.76, 0.09), Paper)
Kit.TextStroke(banner, Ink, 3)
local skip = Instance.new("TextButton")
skip.Name, skip.Text = "SaltarIntro", "SALTAR   ›"
skip.AnchorPoint, skip.Position = Vector2.new(1, 1), U(0.955, 0.99)
skip.Size = U(0.18, 0.096)
skip.Font, skip.TextColor3, skip.BackgroundColor3 = Enum.Font.GothamBlack, Ink, Paper
skip.BorderSizePixel, skip.TextScaled, skip.ZIndex, skip.Parent = 0, true, 10, gui
local limit = Instance.new("UITextSizeConstraint", skip)
limit.MaxTextSize = 22
skip.Activated:Connect(function()
	RS.Remotes.SaltarIntro:FireServer()
end)
local current
local oldType
Run:BindToRenderStep("IntroPelea", Enum.RenderPriority.Camera.Value + 30, function()
	local ring
	for _, r in Tags:GetTagged("Ring") do
		if
			(r:GetAttribute("Jugador") == player.UserId or r:GetAttribute("Jugador2") == player.UserId)
			and r:GetAttribute("Estado") == "Presentacion"
		then
			ring = r
			break
		end
	end
	if ring ~= current then
		current = ring
		gui.Enabled = ring ~= nil
		if ring then
			player:SetAttribute("IntroCamera", true)
			oldType = workspace.CurrentCamera.CameraType
		else
			player:SetAttribute("IntroCamera", nil)
			if oldType then
				workspace.CurrentCamera.CameraType = oldType
				oldType = nil
			end
		end
		if ring then
			cards[1].name.Text = player.DisplayName
			cards[1].rank.Text = "TÚ   /   " .. Kit.Upper(player:GetAttribute("Rango") or "Novato")
			cards[2].name.Text = select(2, rivalOf(ring))
			portraits(ring)
			ringText.Text = "RING "
				.. (ring.Name:match("%d+") or "1")
				.. "   /   "
				.. (ring:GetAttribute("Jugador2") and "VERSUS" or "PRÁCTICA")
			for i, c in cards do
				c.frame.Position = UDim2.fromScale(i == 1 and -0.25 or 1.25, 0.5)
				Tween:Create(
					c.frame,
					TweenInfo.new(Settings.SlideSeconds, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ Position = UDim2.fromScale(i == 1 and 0.25 or 0.75, 0.4425) }
				):Play()
			end
			vs.Rotation = -24
			Tween:Create(vs, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Rotation = -10 }):Play()
			Audio.Play("Intro")
		else
			for _, card in ipairs(cards) do
				if card.view then
					card.view:Destroy()
				end
				card.view, card.source = nil, nil
			end
		end
	end
	if ring then
		local elapsed = workspace:GetServerTimeNow()
			- (ring:GetAttribute("IntroInicio") or workspace:GetServerTimeNow())
		shade.Visible = elapsed < Intro.VSSeconds
		if shade.Visible and not cards[2].view then
			portraits(ring)
		end
		skip.Visible = player:GetAttribute("IntroVista") == true
		banner.Text = ""
		local index = math.floor((elapsed - Intro.VSSeconds) / Intro.PoseSeconds) + 1
		-- El servidor hace posar primero al jugador A y luego al B: el segundo jugador ve primero a su rival.
		local mineFirst = ring:GetAttribute("Jugador2") ~= player.UserId
		local showMe = (index == 1) == mineFirst
		local c = (index == 1 or index == 2) and (showMe and player.Character or rivalOf(ring)) or nil
		if index == 1 or index == 2 then
			local root = c and c:FindFirstChild("HumanoidRootPart")
			if root then
				player:SetAttribute("IntroCamera", true)
				local camera = workspace.CurrentCamera
				camera.CameraType = Enum.CameraType.Scriptable
				local focus = root.Position + Vector3.new(0, Intro.CameraHeight, 0)
				local t = (elapsed - Intro.VSSeconds - (index - 1) * Intro.PoseSeconds) / Intro.PoseSeconds
				camera.CFrame = CFrame.lookAt(
					focus
						+ root.CFrame.LookVector * Intro.CameraDistance
						+ root.CFrame.RightVector * (Intro.CameraSide * (1 - t * 2)),
					focus
				)
				camera.Focus = CFrame.new(focus)
				banner.Text = showMe and player.DisplayName or select(2, rivalOf(ring))
			end
		elseif elapsed >= Intro.VSSeconds + 2 * Intro.PoseSeconds then
			banner.Text = "ROUND 1 · ¡PELEA!"
		end
	end
end)
