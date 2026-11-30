# Alternativa a Rojo cuando el plugin no está conectado: genera código Luau que copia a Studio las
# fuentes EXACTAS del repo (mismo mapa que default.project.json). No inventa ni edita código en Studio:
# solo crea/actualiza los scripts y remotos a partir de los archivos de src/.
# Uso: python tools/mcp_sync.py <carpeta_salida> [archivo1 archivo2 ...]
#   Sin lista de archivos, incluye todos. Escribe uno o varios sync_N.lua (trozos de ~60 KB) para
#   ejecutarlos con execute_luau en el modelo de datos Edit.
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = [("src/ServerScriptService", ["ServerScriptService"]),
       ("src/ReplicatedStorage", ["ReplicatedStorage"]),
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
                    cls = json.load(open(full, encoding="utf-8"))["ClassName"]
                    yield chain, name[:-11], cls, None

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
local n = 0
'''

if __name__ == "__main__":
    out = sys.argv[1]
    only = set(a.replace("\\", "/") for a in sys.argv[2:])
    chunks, current, size = [], [], 0
    for chain, name, cls, source in entries(only):
        line = "n += put(%s, %s, %s, %s)\n" % ("{" + ",".join('"%s"' % c for c in chain) + "}", '"%s"' % name, '"%s"' % cls,
                                              lua_string(source) if source is not None else "nil")
        if size + len(line) > 60000 and current:
            chunks.append(current); current, size = [], 0
        current.append(line); size += len(line)
    if current:
        chunks.append(current)
    for i, chunk in enumerate(chunks):
        open(os.path.join(out, "sync_%d.lua" % i), "w", encoding="utf-8", newline="\n").write(HEADER + "".join(chunk) + 'return "sincronizados " .. n\n')
    print(len(chunks), "trozos")
