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
	board.Size, board.StudsOffset, board.LightInfluence = UDim2.fromOffset(270, 66), Vector3.new(0, 6.4, 0), 0 -- arriba del nombre del jugador
	board.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Estilo del gym objetivo: tarjeta oscura con borde dorado, la tecla en un cuadro crema, una raya y la
	-- acción en grande («SALTAR CUERDA») con lo que suma debajo en el color del stat («+ Stamina»).
	-- Toda la tarjeta se puede tocar.
	local card = Instance.new("TextButton")
	card.Name, card.Text, card.AnchorPoint = "Tarjeta", "", Vector2.new(0.5, 0.5)
	card.Position, card.Size = UDim2.fromScale(0.5, 0.5), UDim2.new(1, -8, 1, -8)
	card.AutoButtonColor = false
	card.Parent = board
	Kit.Panel(card, { Radius = UDim.new(0, 12) })
	local touch = inputType == Enum.ProximityPromptInputType.Touch and UserInputService.TouchEnabled
	local keySize = 40
	local key = Instance.new("TextLabel")
	key.Name, key.AnchorPoint = "Tecla", Vector2.new(0, 0.5)
	key.Position, key.Size = UDim2.new(0, 10, 0.5, 0), UDim2.fromOffset(keySize, keySize)
	key.BackgroundColor3, key.BorderSizePixel, key.Text = UI.KeyCream or UI.Gold, 0, touch and "👆" or keyText(prompt, inputType)
	key.TextColor3, key.TextScaled, key.ZIndex = UI.Ink, true, 3
	key.Font = Kit.TitleFont
	key.Parent = card
	Kit.Corner(key, UDim.new(0, 8))
	Kit.Stroke(key, Color3.fromRGB(120, 96, 50), 2, 0)
	local keyPad = Instance.new("UIPadding")
	keyPad.PaddingTop, keyPad.PaddingBottom = UDim.new(0, 7), UDim.new(0, 7)
	keyPad.PaddingLeft, keyPad.PaddingRight = UDim.new(0, 7), UDim.new(0, 7)
	keyPad.Parent = key
	-- Progreso de «mantener»: un cuadro dorado que crece dentro de la tecla.
	local fill = Instance.new("Frame")
	fill.Name, fill.AnchorPoint = "Progreso", Vector2.new(0.5, 0.5)
	fill.Size, fill.BackgroundColor3, fill.BackgroundTransparency = UDim2.fromScale(0, 0), UI.Gold, 0.35
	fill.BorderSizePixel, fill.ZIndex = 0, 4
	fill.Position = UDim2.new(0, 10 + keySize / 2, 0.5, 0)
	fill.Parent = card
	Kit.Corner(fill, UDim.new(0, 8))
	local divider = Instance.new("Frame")
	divider.Name, divider.BorderSizePixel = "Raya", 0
	divider.BackgroundColor3, divider.BackgroundTransparency = Color3.new(1, 1, 1), 0.35
	divider.Position, divider.Size = UDim2.new(0, keySize + 20, 0.5, -16), UDim2.fromOffset(2, 32)
	divider.Parent = card
	local left = keySize + 32
	local action = Instance.new("TextLabel")
	action.Name, action.BackgroundTransparency = "Accion", 1
	action.Position, action.Size = UDim2.new(0, left, 0.5, -23), UDim2.new(1, -left - 12, 0, 24)
	action.Text, action.TextScaled, action.TextXAlignment = string.upper(prompt.ActionText), true, Enum.TextXAlignment.Left
	action.Parent = card
	Kit.Title(action, nil, Color3.new(1, 1, 1))
	Kit.TextStroke(action, UI.Ink, 2)
	local object = Instance.new("TextLabel")
	object.Name, object.BackgroundTransparency = "Objeto", 1
	object.Position, object.Size = UDim2.new(0, left, 0.5, 3), UDim2.new(1, -left - 12, 0, 20)
	object.Text, object.TextScaled, object.TextXAlignment = prompt.ObjectText, true, Enum.TextXAlignment.Left
	object.TextColor3, object.Font = prompt:GetAttribute("Color") or UI.Gold, Kit.TitleFont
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
		key.BackgroundColor3 = UI.Gold
		TweenService:Create(key, TweenInfo.new(0.3), { BackgroundColor3 = UI.KeyCream or UI.Gold }):Play()
	end))
	for _, name in ipairs({ "ActionText", "ObjectText" }) do
		table.insert(connections, prompt:GetPropertyChangedSignal(name):Connect(function()
			action.Text, object.Text = string.upper(prompt.ActionText), prompt.ObjectText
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
