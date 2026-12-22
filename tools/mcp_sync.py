# Alternativa a Rojo cuando el plugin no está conectado: genera código Luau que copia a Studio las
# fuentes EXACTAS del repo (mismo mapa que default.project.json). No inventa ni edita código en Studio:
# solo crea/actualiza los scripts y remotos a partir de los archivos de src/. Los .model.json se copian con sus
# propiedades e hijos (mismo formato que Rojo), p. ej. las SurfaceAppearance del personaje, que solo un plugin
# puede escribir.
# Uso: python tools/mcp_sync.py <carpeta_salida> [archivo1 archivo2 ...]
#   Sin lista de archivos, incluye todos. Escribe uno o varios sync_N.lua (trozos de ~60 KB) para
#   ejecutarlos con execute_luau en el modelo de datos Edit.
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = [("src/ServerScriptService", ["ServerScriptService"]),
       ("src/ReplicatedStorage", ["ReplicatedStorage"]),
       ("src/ReplicatedFirst", ["ReplicatedFirst"]),
       ("src/StarterPlayer/StarterPlayerScripts", ["StarterPlayer", "StarterPlayerScripts"])]

def entries(only):
    for base, path in MAP:
        for folder, _, files in os.walk(os.path.join(ROOT, base)):
            for name in sorted(files):
                full = os.path.join(folder, name)
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                if only and rel not in only:
                    continue
                parts = os.path.relpath(folder, os.path.join(ROOT, base)).replace("\\", "/")
                chain = path + ([p for p in parts.split("/") if p and p != "."])
                if name.endswith(".server.lua"):
                    yield chain, name[:-11], "Script", open(full, encoding="utf-8").read()
                elif name.endswith(".client.lua"):
                    yield chain, name[:-11], "LocalScript", open(full, encoding="utf-8").read()
                elif name.endswith(".lua"):
                    yield chain, name[:-4], "ModuleScript", open(full, encoding="utf-8").read()
                elif name.endswith(".model.json"):
                    spec = json.load(open(full, encoding="utf-8"))
                    yield chain, name[:-11], spec["ClassName"], spec

def lua_value(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return repr(value)
    if isinstance(value, str):
        return json.dumps(value)
    if isinstance(value, dict) and list(value) == ["Content"]:
        return "Content.fromUri(%s)" % json.dumps(value["Content"])
    if isinstance(value, list):
        return "{" + ", ".join(lua_value(v) for v in value) + "}"
    return "{" + ", ".join("[%s] = %s" % (json.dumps(k), lua_value(v)) for k, v in value.items()) + "}"

def lua_string(text):
    level = 0
    while ("]" + "=" * level + "]") in text:
        level += 1
    eq = "=" * level
    return "[" + eq + "[\n" + text + "]" + eq + "]"

HEADER = '''local function folder(chain)
	local node = game:GetService(chain[1])
	for i = 2, #chain do
		local child = node:FindFirstChild(chain[i])
		if not child then child = Instance.new("Folder") child.Name = chain[i] child.Parent = node end
		node = child
	end
	return node
end
local function put(chain, name, class, source)
	local parent = folder(chain)
	local item = parent:FindFirstChild(name)
	if item and item.ClassName ~= class then item:Destroy() item = nil end
	if not item then item = Instance.new(class) item.Name = name item.Parent = parent end
	if source then
		local ok = pcall(function() game:GetService("ScriptEditorService"):UpdateSourceAsync(item, function() return source end) end)
		if not ok then item.Source = source end
	end
	return 1
end
-- Propiedades e hijos de un .model.json (formato Rojo).
local function model(item, spec)
	for key, value in pairs(spec.Properties or {}) do
		local ok = pcall(function() item[key] = value end)
		-- Propiedades de tipo Content (EmissiveMaskContent…): en el .model.json van como texto (lo que acepta Rojo).
		if not ok and type(value) == "string" then ok = pcall(function() item[key] = Content.fromUri(value) end) end
		if not ok then error(item:GetFullName() .. ": no se pudo escribir " .. key) end
	end
	for _, childSpec in ipairs(spec.Children or {}) do
		local child = item:FindFirstChild(childSpec.Name)
		if child and child.ClassName ~= childSpec.ClassName then child:Destroy() child = nil end
		if not child then child = Instance.new(childSpec.ClassName) child.Name = childSpec.Name child.Parent = item end
		model(child, childSpec)
	end
end
local n = 0
'''

if __name__ == "__main__":
    out = sys.argv[1]
    only = set(a.replace("\\", "/") for a in sys.argv[2:])
    chunks, current, size = [], [], 0
    for chain, name, cls, source in entries(only):
        lua_chain = "{" + ",".join('"%s"' % c for c in chain) + "}"
        if isinstance(source, dict):
            line = "n += put(%s, %s, %s, nil)\n" % (lua_chain, '"%s"' % name, '"%s"' % cls)
            if source.get("Properties") or source.get("Children"):
                line += "model(folder(%s):FindFirstChild(%s), %s)\n" % (lua_chain, '"%s"' % name, lua_value(source))
        else:
            line = "n += put(%s, %s, %s, %s)\n" % (lua_chain, '"%s"' % name, '"%s"' % cls, lua_string(source))
        if size + len(line) > 60000 and current:
            chunks.append(current); current, size = [], 0
        current.append(line); size += len(line)
    if current:
        chunks.append(current)
    for i, chunk in enumerate(chunks):
        open(os.path.join(out, "sync_%d.lua" % i), "w", encoding="utf-8", newline="\n").write(HEADER + "".join(chunk) + 'return "sincronizados " .. n\n')
    print(len(chunks), "trozos")
