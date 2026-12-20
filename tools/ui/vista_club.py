"""Previsualiza la textura local del Club en el cliente de Play. No publica nada."""
import base64
from pathlib import Path
import subprocess
import sys
import tempfile

from PIL import Image

tools = Path(__file__).resolve().parents[1]
sheet = tools.parent / "docs/propuestas-codex/hud-nuevo/Club.png"
with Image.open(sheet) as atlas:
    pixels = atlas.convert("RGBA").resize((1024, 1024), Image.Resampling.LANCZOS).tobytes()
blocks = []
for row in range(0, 1024, 64):
    data = base64.b64encode(pixels[row*4096:(row+64)*4096]).decode("ascii")
    blocks.append(f'block({row},"{data}")')

client = """assert(game.PlaceId==111090309292395 and game:GetService("RunService"):IsStudio())
local pg=game.Players.LocalPlayer.PlayerGui
local im=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(1024,1024)})
local encoding=game:GetService("EncodingService")
local function block(row,b64)
 im:WritePixelsBuffer(Vector2.new(0,row),Vector2.new(1024,64),encoding:Base64Decode(buffer.fromstring(b64)))
end
DATA
local function paint(o)
 if o.Parent and o:IsA("ImageLabel") and o.Parent.Name=="Piel" and o.Image=="" and o.ImageRectSize.X>0 then
    local folder=o.Parent
    o.ImageContent=Content.fromObject(im)
    if folder:FindFirstChild("Marco") then folder.Marco.Visible=false end
    for _,k in {"SombraExterior","Respaldo","MedallaBase"} do if folder:FindFirstChild(k) then folder[k].Visible=false end end
    if o.Name=="Moneda" then for _,child in folder.Parent:GetChildren() do if child.Name=="Moneda" then child.Visible=false end end end
 end
end
for _,o in pg:GetDescendants() do paint(o) end
pg.DescendantAdded:Connect(function(o) task.defer(paint,o) end)
return im.Size
"""
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / "club.lua"
    path.write_text(client.replace("DATA", "\n".join(blocks)), encoding="utf8")
    subprocess.run([sys.executable, tools / "studio_mcp.py", "luau", "Client", path], check=True)
