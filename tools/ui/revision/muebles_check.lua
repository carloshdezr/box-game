-- Servidor (Studio): cada mueble de Blender puesto, sin girar de más y sin flotar.
-- Flotar = hueco entre la base del mueble y lo que hay debajo (> 0.15 studs). La lámpara cuelga y el costal
-- cuelga de su cadena: a esos solo se les revisa que estén derechos.
local M = require(game.ReplicatedStorage.Config.Muebles)
local cuelga = { lampara = true, costal = true }
local count, issues = {}, {}
for _, m in ipairs(workspace:GetDescendants()) do
	if m:IsA("Model") and M[m.Name] and m:FindFirstChildWhichIsA("MeshPart") then
		count[m.Name] = (count[m.Name] or 0) + 1
		local cf, size = m:GetBoundingBox()
		local up = cf.UpVector
		local tilt = math.deg(math.acos(math.clamp(math.max(math.abs(up.Y), math.abs(cf.RightVector.Y), math.abs(cf.LookVector.Y)), -1, 1)))
		if tilt > 2 then table.insert(issues, string.format("GIRADO %s %.1f° en %s", m.Name, tilt, tostring(cf.Position))) end
		if cuelga[m.Name] then
			-- Lo que cuelga debe quedar arriba del piso (nada debajo = está enterrado o fuera del edificio).
			local hit = workspace:Raycast(cf.Position, Vector3.new(0, -60, 0))
			if not hit then table.insert(issues, string.format("SIN PISO %s en %s", m.Name, tostring(cf.Position)))
			elseif cf.Position.Y - size.Y / 2 - hit.Position.Y < 0.5 then table.insert(issues, string.format("ENTERRADO %s en %s", m.Name, tostring(cf.Position))) end
		else
			local lo = math.huge
			for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then lo = math.min(lo, p.Position.Y - p.Size.Y / 2) end end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ex = { m }
			for _, pl in ipairs(game.Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
			params.FilterDescendantsInstances = ex
			local gap = math.huge
			for _, off in ipairs({ Vector3.zero, Vector3.new(size.X * 0.3, 0, 0), Vector3.new(-size.X * 0.3, 0, 0) }) do
				local from = (cf * CFrame.new(off)).Position
				local hit = workspace:Raycast(Vector3.new(from.X, lo + 0.5, from.Z), Vector3.new(0, -20, 0), params)
				if hit then gap = math.min(gap, lo - hit.Position.Y) end
			end
			if gap > 0.15 then table.insert(issues, string.format("FLOTA %s %.2f studs en %s", m.Name, gap, tostring(cf.Position))) end
		end
	end
end
local t = {}
for k in pairs(M) do table.insert(t, k .. "=" .. (count[k] or 0)) end
table.sort(t)
return table.concat(t, " ") .. "\n" .. (#issues == 0 and "sin problemas" or table.concat(issues, "\n"))
