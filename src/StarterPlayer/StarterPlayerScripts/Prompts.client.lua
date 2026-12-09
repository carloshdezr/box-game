-- Botones «E para usar» (ProximityPrompt) con el estilo del club (UIKit). Solo visual: el servidor pone
-- Style = Custom en sus prompts y aquí se dibuja la tarjeta. Al tocarla o hacer clic se activa igual que con
-- la tecla, para que funcione en celular. Duración, distancia y tecla siguen siendo las del servidor.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage:WaitForChild("UIKit"))
local UI = Kit.Colors
local player = Players.LocalPlayer

local GamepadNames = { ButtonX = "X", ButtonY = "Y", ButtonA = "A", ButtonB = "B", ButtonL1 = "LB", ButtonR1 = "RB" }

local function keyText(prompt, inputType)
	if inputType == Enum.ProximityPromptInputType.Touch and UserInputService.TouchEnabled then return "TOCA" end
	if inputType == Enum.ProximityPromptInputType.Gamepad then
		return GamepadNames[prompt.GamepadKeyCode.Name] or prompt.GamepadKeyCode.Name
	end
	local text = UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
	return (text ~= "" and text or prompt.KeyboardKeyCode.Name):upper()
end

local open = {}

local function build(prompt, inputType)
	-- En pantallas chicas (celular) la tarjeta se reduce para no tapar el aparato.
	local rest = Kit.IsCompact() and math.clamp(Kit.CurrentScale() * 1.15, 0.6, 1) or 1
	local board = Instance.new("BillboardGui")
	board.Name, board.Adornee, board.AlwaysOnTop, board.Active = "BotonUsar", prompt.Parent, true, true
	board.Size, board.StudsOffset, board.LightInfluence = UDim2.fromOffset(240, 66), Vector3.new(0, 2.6, 0), 0
	board.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Estilo «limpio» de los simuladores populares: tecla en círculo dorado grande y, al lado, el texto con
	-- contorno sobre una píldora muy transparente (sin tarjeta oscura). Toda la zona se puede tocar.
	local card = Instance.new("TextButton")
	card.Name, card.Text, card.AnchorPoint = "Tarjeta", "", Vector2.new(0.5, 0.5)
	card.Position, card.Size = UDim2.fromScale(0.5, 0.5), UDim2.new(1, -12, 1, -12)
	card.AutoButtonColor, card.BackgroundTransparency = false, 1
	card.Parent = board
	local touch = inputType == Enum.ProximityPromptInputType.Touch and UserInputService.TouchEnabled
	local keySize = 54
	local pill = Instance.new("Frame")
	pill.Name, pill.AnchorPoint = "Pildora", Vector2.new(0, 0.5)
	pill.Position, pill.Size = UDim2.new(0, keySize * 0.5, 0.5, 0), UDim2.new(1, -keySize * 0.5, 0, 44)
	pill.BackgroundColor3, pill.BackgroundTransparency, pill.BorderSizePixel = UI.PanelBottom, 0.55, 0
	pill.Parent = card
	Kit.Corner(pill, UDim.new(1, 0))
	Kit.Stroke(pill, Color3.new(1, 1, 1), 2, 0.6)
	local key = Instance.new("TextLabel")
	key.Name, key.AnchorPoint = "Tecla", Vector2.new(0, 0.5)
	key.Position, key.Size = UDim2.new(0, 0, 0.5, 0), UDim2.fromOffset(keySize, keySize)
	key.BackgroundColor3, key.BorderSizePixel, key.Text = UI.Gold, 0, touch and "👆" or keyText(prompt, inputType)
	key.TextColor3, key.TextScaled, key.ZIndex = Color3.new(1, 1, 1), true, 3
	key.Font = Kit.TitleFont
	key.Parent = card
	Kit.Corner(key, UDim.new(1, 0))
	Kit.Stroke(key, Color3.new(1, 1, 1), 3, 0)
	Kit.TextStroke(key, UI.Ink, 3)
	local keyPad = Instance.new("UIPadding")
	keyPad.PaddingTop, keyPad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	keyPad.PaddingLeft, keyPad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	keyPad.Parent = key
	-- Progreso de «mantener»: un círculo blanco que crece dentro de la tecla.
	local fill = Instance.new("Frame")
	fill.Name, fill.AnchorPoint, fill.Position = "Progreso", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	fill.Size, fill.BackgroundColor3, fill.BackgroundTransparency = UDim2.fromScale(0, 0), Color3.new(1, 1, 1), 0.45
	fill.BorderSizePixel, fill.ZIndex = 0, 2
	fill.Parent = card
	fill.Position = UDim2.new(0, keySize / 2, 0.5, 0)
	Kit.Corner(fill, UDim.new(1, 0))
	local left = keySize + 10
	local action = Instance.new("TextLabel")
	action.Name, action.BackgroundTransparency = "Accion", 1
	action.Position, action.Size = UDim2.new(0, left, 0.5, -19), UDim2.new(1, -left - 14, 0, 22)
	action.Text, action.TextScaled, action.TextXAlignment = prompt.ActionText, true, Enum.TextXAlignment.Left
	action.Parent = card
	Kit.Title(action, nil, Color3.new(1, 1, 1))
	Kit.TextStroke(action, UI.Ink, 3)
	local object = Instance.new("TextLabel")
	object.Name, object.BackgroundTransparency = "Objeto", 1
	object.Position, object.Size = UDim2.new(0, left, 0.5, 4), UDim2.new(1, -left - 14, 0, 15)
	object.Text, object.TextScaled, object.TextXAlignment = prompt.ObjectText, true, Enum.TextXAlignment.Left
	object.TextColor3, object.Font = UI.Gold, Kit.TitleFont
	object.Parent = card
	Kit.TextStroke(object, UI.Ink, 2)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.6 * rest
	scale.Parent = card
	board.Parent = player:WaitForChild("PlayerGui")
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = rest }):Play()

	local connections = {}
	local function holdTween(goal, seconds)
		TweenService:Create(fill, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(keySize * goal, keySize * goal) }):Play()
	end
	table.insert(connections, prompt.PromptButtonHoldBegan:Connect(function()
		holdTween(1, math.max(prompt.HoldDuration, 0.05))
		TweenService:Create(scale, TweenInfo.new(0.1), { Scale = 0.94 * rest }):Play()
	end))
	table.insert(connections, prompt.PromptButtonHoldEnded:Connect(function()
		holdTween(0, 0.12)
		TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = rest }):Play()
	end))
	table.insert(connections, prompt.Triggered:Connect(function()
		key.BackgroundColor3 = Color3.new(1, 1, 1)
		TweenService:Create(key, TweenInfo.new(0.3), { BackgroundColor3 = UI.Gold }):Play()
	end))
	for _, name in ipairs({ "ActionText", "ObjectText" }) do
		table.insert(connections, prompt:GetPropertyChangedSignal(name):Connect(function()
			action.Text, object.Text = prompt.ActionText, prompt.ObjectText
		end))
	end
	-- Tocar o hacer clic en la tarjeta = mantener la tecla.
	local holding = false
	table.insert(connections, card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = true
			prompt:InputHoldBegin()
		end
	end))
	table.insert(connections, card.InputEnded:Connect(function(input)
		if holding and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			holding = false
			prompt:InputHoldEnd()
		end
	end))
	return function()
		for _, connection in ipairs(connections) do connection:Disconnect() end
		if holding then prompt:InputHoldEnd() end
		TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.5 * rest }):Play()
		task.delay(0.15, function() board:Destroy() end)
	end
end

ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end
	if open[prompt] then open[prompt]() end
	open[prompt] = build(prompt, inputType)
	local hidden
	hidden = prompt.PromptHidden:Connect(function()
		hidden:Disconnect()
		if open[prompt] then
			open[prompt]()
			open[prompt] = nil
		end
	end)
end)
