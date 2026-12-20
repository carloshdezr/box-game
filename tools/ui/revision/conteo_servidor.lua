-- Servidor (Studio): piezas, sombras, luces y triángulos aprox. de todo el mapa (sin depender del streaming).
local parts, shadows, lights, meshes = 0, 0, 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
		if d.CastShadow then shadows += 1 end
		if d:IsA("MeshPart") then meshes += 1 end
	elseif d:IsA("Light") then lights += 1 end
end
return string.format("piezas %d | sombras %d | luces %d | MeshParts %d", parts, shadows, lights, meshes)
