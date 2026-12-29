-- revisar_ui: en ESTE cliente el Ring 2 aparenta tener pelea (solo para ver el panel con botones) y, con
-- PUESTO = true, abre la ventana del puesto. No toca el servidor.
for _, m in game:GetService("CollectionService"):GetTagged("Ring") do
	if m:GetAttribute("Numero") == 2 and not m:GetAttribute("VIP") then
		m:SetAttribute("NombreJugador", "Jugador de prueba") m:SetAttribute("Rival", "Beto «El Sparring»") m:SetAttribute("Estado", "Round")
	end
end
local g = game.Players.LocalPlayer.PlayerGui:WaitForChild("EspectadoresHUD")
g.Puesto.Visible = PUESTO
task.wait(0.6)
return tostring(g.PanelApoyo.Visible)
