# Uso: python dumpmesh.py <meshId> <salida.obj>   (EditableMesh -> OBJ con UV, en unidades de la malla)
import subprocess, sys, base64
from compression import zstd
mid, out = sys.argv[1], sys.argv[2]
REPO = "C:/Users/Carlos/Documents/Box/box-game"
Q = "C:/Users/Carlos/AppData/Local/Temp/claude/s/469310093874/scratchpad/A/_qm.lua"
def luau(code):
    open(Q, "w", encoding="utf-8").write(code)
    r = subprocess.run(["python", REPO + "/tools/studio_mcp.py", "luau", "Edit", Q], capture_output=True, text=True, timeout=600)
    return r.stdout.strip()
info = luau(f'''local AS=game:GetService("AssetService") local E=game:GetService("EncodingService")
local m=AS:CreateEditableMeshAsync(Content.fromAssetId({mid}))
local t={{}} local vid={{}} local n=0
for _,v in ipairs(m:GetVertices()) do n+=1 vid[v]=n local p=m:GetPosition(v) t[#t+1]=string.format("v %.5f %.5f %.5f",p.X,p.Y,p.Z) end
local uid={{}} local k=0
for _,f in ipairs(m:GetFaces()) do
 local vs=m:GetFaceVertices(f) local us=m:GetFaceUVs(f) local s={{"f"}}
 for i=1,#vs do local u=us[i] local j=uid[u] if not j then k+=1 uid[u]=k j=k local uv=m:GetUV(u) t[#t+1]=string.format("vt %.6f %.6f",uv.X,1-uv.Y) end
  s[#s+1]=vid[vs[i]].."/"..j end
 t[#t+1]=table.concat(s," ")
end
local str=table.concat(t,string.char(10))
_G.MeshB64=buffer.tostring(E:Base64Encode(E:CompressBuffer(buffer.fromstring(str),Enum.CompressionAlgorithm.Zstd,9)))
m:Destroy()
return #_G.MeshB64''')
try: n = int(info)
except Exception: raise SystemExit("ERROR " + info[:400])
s = "".join(luau(f'return string.sub(_G.MeshB64,{i+1},{min(n,i+99000)})') for i in range(0, n, 99000))
assert len(s) == n
open(out, "w").write(zstd.decompress(base64.b64decode(s)).decode())
luau('_G.MeshB64=nil return "ok"')
print("ok", out)
