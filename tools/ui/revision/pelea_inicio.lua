-- Pelea de prueba (servidor, Studio): StudioDebug FightStart. Solo en modo copia (DatosPrueba), nunca con datos reales.
local D for _,d in ipairs(game.ServerScriptService:GetDescendants()) do if d:IsA("BindableFunction") and d.Name=="StudioDebug" then D=d end end
game.Players:GetPlayers()[1]:SetAttribute("IntroVista",true)
task.spawn(function() pcall(D.Invoke,D,"FightStart") end) return "ok"
