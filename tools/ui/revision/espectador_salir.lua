-- revisar_ui: levanta al jugador y lo regresa al lobby (Server).
local p = game.Players:GetPlayers()[1]
local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if h then h.Sit = false h.Jump = true end
task.wait(0.5)
if p.Character then p.Character:PivotTo(CFrame.new(0, 24, 60)) end
return "ok"
