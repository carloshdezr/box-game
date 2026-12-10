# Uso: python dump.py <assetId> <salida.png>  (lee la textura en Studio con EditableImage y la baja en trozos)
import subprocess, sys, base64
from compression import zstd
from PIL import Image
aid, out = sys.argv[1], sys.argv[2]
REPO = "C:/Users/Carlos/Documents/Box/box-game"
Q = "C:/Users/Carlos/AppData/Local/Temp/claude/s/469310093874/scratchpad/A/_q.lua"
def luau(code):
    open(Q, "w", encoding="utf-8").write(code)
    r = subprocess.run(["python", REPO + "/tools/studio_mcp.py", "luau", "Edit", Q], capture_output=True, text=True, timeout=600)
    return r.stdout.strip()
info = luau(f'''local AS=game:GetService("AssetService") local E=game:GetService("EncodingService")
local img=AS:CreateEditableImageAsync(Content.fromAssetId({aid}))
local b=img:ReadPixelsBuffer(Vector2.zero,img.Size)
_G.TexB64=buffer.tostring(E:Base64Encode(E:CompressBuffer(b,Enum.CompressionAlgorithm.Zstd,9)))
local sz=img.Size img:Destroy()
return sz.X..","..sz.Y..","..#_G.TexB64''')
try: w, h, n = [int(float(x)) for x in info.split(",")]
except Exception: raise SystemExit("ERROR " + info[:400])
parts = []
STEP = 99000
for i in range(0, n, STEP):
    parts.append(luau(f'return string.sub(_G.TexB64,{i+1},{min(n,i+STEP)})'))
s = "".join(parts)
assert len(s) == n, (len(s), n)
raw = zstd.decompress(base64.b64decode(s))
Image.frombytes("RGBA", (w, h), raw).save(out)
luau('_G.TexB64=nil return "ok"')
print("ok", w, h, n, out)
