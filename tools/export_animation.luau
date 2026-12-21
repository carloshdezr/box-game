-- El cliente de exportación antepone el nombre del clip. Solo se generan archivos locales.
assert(game.PlaceId == 111090309292395 and game.CreatorId == 5033842342)
assert(not game:GetService("RunService"):IsRunning())
local serializer = game:GetService("SerializationService")
local encoder = game:GetService("EncodingService")
local sequences = require(game.ServerStorage.RevisionModulos.BoxerKeyframes)
local function signature(seq)
    local keys = seq:GetKeyframes()
    table.sort(keys, function(a,b) return a.Time < b.Time end)
    assert(#keys >= 2 and keys[#keys].Time > 0)
    local parts = {seq.Priority.Name, tostring(seq.Loop)}
    for _, key in ipairs(keys) do
        table.insert(parts, key.Name .. string.pack("<f",key.Time))
        local poses = {}
        for _, p in ipairs(key:GetDescendants()) do
            if p:IsA("Pose") then
                table.insert(poses, p:GetFullName() .. p.EasingStyle.Name .. p.EasingDirection.Name
                    .. string.pack("<fffffffffffff",p.Weight,p.CFrame:GetComponents()))
            elseif p:IsA("KeyframeMarker") then
                table.insert(poses, p.Name .. "=" .. p.Value)
            end
        end
        assert(#poses > 0)
        table.sort(poses)
        table.insert(parts,table.concat(poses,"\0"))
    end
    return table.concat(parts,"\0"), #keys, keys[#keys].Time
end
local rows, seen = {}, {}
for level, label in {"Flaco","Atletico","Marcado","Musculoso","Bestia"} do
    local seq = sequences.Build(name, _G.BodyCheck.model(level))
    seq.Name = name
    local key, count, duration = signature(seq)
    local data = serializer:SerializeInstancesAsync({seq})
    local check = serializer:DeserializeInstancesAsync(data)
    assert(#check == 1 and check[1]:IsA("KeyframeSequence"))
    assert(signature(check[1]) == key, "Cambió la secuencia al leer el archivo")
    local file = "Box_" .. name .. "_" .. label .. ".rbxm"
    seen[key] = seen[key] or file
    table.insert(rows, {file=file, upload=seen[key], level=level, clip=name,
        frames=count, duration=duration, loop=seq.Loop, priority=seq.Priority.Name,
        bytes=buffer.len(data), binary=buffer.tostring(encoder:Base64Encode(data))})
    seq:Destroy()
    check[1]:Destroy()
    task.wait()
end
_G.BodyCheck.exportData = game.HttpService:JSONEncode(rows)
return tostring(#_G.BodyCheck.exportData)
