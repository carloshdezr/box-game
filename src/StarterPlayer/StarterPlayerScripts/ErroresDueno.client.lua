-- Errores en pantalla SOLO para el dueño del juego (2026-12-21). En el juego publicado no hay consola a la vista:
-- este panel muestra los errores de arranque del servidor (ReplicatedStorage.ErroresServidor) y los de los scripts
-- del cliente, para saber qué falla sin abrir F9. Los demás jugadores nunca lo ven.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")
local player = Players.LocalPlayer
local OWNER = 5033842342
if player.UserId ~= OWNER and not (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId) then return end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "ErroresDueno", false, 200, false
local box = Instance.new("TextButton") -- tocar para cerrar
box.Name, box.AnchorPoint, box.Position, box.Size = "Panel", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -90), UDim2.fromScale(0.6, 0.24)
box.BackgroundColor3, box.BackgroundTransparency, box.AutoButtonColor = Color3.fromRGB(60, 10, 14), 0.1, false
box.TextColor3, box.Font, box.TextSize, box.TextWrapped = Color3.fromRGB(255, 225, 225), Enum.Font.Code, 13, true
box.TextXAlignment, box.TextYAlignment, box.Parent = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, gui
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
local pad = Instance.new("UIPadding", box)
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8)
gui.Parent = player:WaitForChild("PlayerGui")

local clientErrors = {}
local stuck
local function paint()
	local server = ReplicatedStorage:GetAttribute("ErroresServidor")
	local lines = {}
	if server and server ~= "" then table.insert(lines, "SERVIDOR:\n" .. server) end
	if #clientErrors > 0 then table.insert(lines, "CLIENTE:\n" .. table.concat(clientErrors, "\n")) end
	if stuck then table.insert(lines, stuck) end
	if #lines == 0 then return end
	box.Text = "ERRORES (solo los ves tú · toca para cerrar)\n" .. table.concat(lines, "\n")
	gui.Enabled = true
end
box.Activated:Connect(function() gui.Enabled = false end)
ReplicatedStorage:GetAttributeChangedSignal("ErroresServidor"):Connect(paint)
ScriptContext.Error:Connect(function(message, trace, source)
	table.insert(clientErrors, (source and source.Name or "?") .. ": " .. tostring(message):sub(1, 160))
	while #clientErrors > 5 do table.remove(clientErrors, 1) end
	paint()
end)
paint()
-- A los 25 s, si algo sigue sin estar listo, decir qué (datos, personaje o juego en pausa por carga del mapa).
task.delay(25, function()
	local state = player:GetAttribute("EstadoDatos")
	if state == "Listo" and player.Character and not player.GameplayPaused then return end
	stuck = string.format("DIAGNÓSTICO: datos=%s · personaje=%s · pausa por carga del mapa=%s",
		tostring(state), player.Character and "sí" or "NO", player.GameplayPaused and "SÍ" or "no")
	paint()
end)
