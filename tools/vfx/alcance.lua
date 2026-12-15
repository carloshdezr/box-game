-- Comprueba que los efectos de GUANTE vivan entre el puño y el codo (regla de Config/Energia.lua → E.Reach).
-- Se corre en el cliente durante Play (tools/studio_mcp.py luau Client). MODO = "quieto" | "caminando" | "golpeando".
-- Para cada guante mide, cuadro a cuadro, lo más lejos que llega cada dibujo del eje codo-puño, y que no haya aura.
-- Solo cambia atributos en este cliente: no toca datos guardados.
local MODO = "quieto"
local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local C, E = require(RS.Config.Cosmetics), require(RS.Config.Energia)
local c = game.Players.LocalPlayer.Character
local hum, hrp = c:FindFirstChildOfClass("Humanoid"), c.HumanoidRootPart
-- Parte de la hoja que de verdad tiene luz (la orilla del cuadro es transparente).
local FILL = { halo = 0.62, nebula = 0.8, rayo = 0.8, llama = 0.85, zarza = 0.85, estrella = 0.8, esquirla = 0.5, cristal = 0.7, pluma = 0.8 }
local function far(p, a, b)
	local ab = b - a
	local u = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - (a + ab * u)).Magnitude
end
local old = { c:GetAttribute("GuanteEstilo"), c:GetAttribute("AuraEstilo") }
c:SetAttribute("AuraEstilo", "sin_aura")
local out, bad = {}, 0
for _, item in C.Gloves do
	c:SetAttribute("GuanteEstilo", item.Id)
	task.wait(0.25)
	local worst, who, stray = 0, "-", 0
	local started = os.clock()
	while os.clock() - started < 1 do
		if MODO == "caminando" then hum:Move(hrp.CFrame.LookVector * 0.6 + hrp.CFrame.RightVector * 0.8) end
		for _, side in { "Left", "Right" } do
			local g, arm = c.BoxingGloves[side .. "Glove"], c[side .. "LowerArm"]
			local elbow = arm.Position + (arm.Position - g.Position).Unit * arm.Size.Y * 0.5
			local fist = g.Position + (g.Position - elbow).Unit * 0.5
			local root = g:FindFirstChild("Energia")
			for _, d in root and root:GetDescendants() or {} do
				local r
				if d:IsA("Beam") and d.Transparency.Keypoints[1].Value < 0.97 and d.Attachment0 then
					r = math.max(far(d.Attachment0.WorldPosition, elbow, fist), far(d.Attachment1.WorldPosition, elbow, fist)) + (d.FaceCamera and 0.08 or 0)
				elseif d:IsA("ParticleEmitter") then
					local size, life, travel = 0, d.Lifetime.Max, 0
					for _, k in d.Size.Keypoints do size = math.max(size, k.Value) end
					if d.Rate > 0 then travel = d.Speed.Max * life * 0.7 + 0.5 * d.Acceleration.Magnitude * life ^ 2 * 0.5 end
					r = far(d.Parent.WorldPosition, elbow, fist) + size * (FILL[d.Name] or 1) + travel * (d.Rate > 0 and 0.7 or 0)
					if d.Rate == 0 then r = size * (FILL[d.Name] or 1) + d.Speed.Max * life * 0.7 end
				end
				if r and r > worst then worst, who = r, d.Name end
			end
		end
		for _, d in hrp:GetChildren() do if d.Name == "EnergiaAura" then stray += 1 end end
		Run.RenderStepped:Wait()
	end
	local ok = worst <= E.Reach and stray == 0
	if not ok then bad += 1 end
	table.insert(out, string.format("%s%s %.2f %s%s", ok and "" or "** ", item.Id, worst, who, stray > 0 and " AURA" or ""))
end
hum:Move(Vector3.zero)
c:SetAttribute("GuanteEstilo", old[1]) c:SetAttribute("AuraEstilo", old[2])
return MODO .. ": " .. #C.Gloves .. " guantes, fuera de límite " .. bad .. " | " .. table.concat(out, " · ")
