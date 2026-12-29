-- revisar_ui (2026-12-28): sienta al primer jugador en una banca del Ring 2 (zona de espectadores). Server.
local p = game.Players:GetPlayers()[1]
local c = p.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
if not h then return "sin personaje" end
c:PivotTo(CFrame.new(12, 24, 4))
task.wait(0.6)
local m = workspace.Espectadores:FindFirstChild("Espectadores2")
for _, s in m:GetDescendants() do if s:IsA("Seat") and not s.Occupant then s:Sit(h) break end end
task.wait(1)
return tostring(p:GetAttribute("Espectador"))
