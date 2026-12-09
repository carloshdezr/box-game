-- Interfaz propia de Roblox que el juego no usa.
-- La mochila (barra 1-0 con el cuadro «Buscar») se apaga: el juego no tiene herramientas.
local StarterGui = game:GetService("StarterGui")

local function disableBackpack()
	return pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
end

-- Al arrancar, el CoreGui puede no estar listo todavía: se reintenta unos segundos.
for _ = 1, 20 do
	if disableBackpack() then break end
	task.wait(0.5)
end
