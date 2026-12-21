#!/usr/bin/env bash
# Capturas del mapa con cámara fija y sin interfaz, mismo encuadre antes/después.
# Uso: bash tools/ui/revision/capturas_vistas.sh carpeta prefijo lista.txt   (cada línea: nombre cx cy cz lx ly lz)
cd "$(dirname "$0")/../../.."
OUT=${1:?carpeta}; P=${2:?prefijo}; LIST=${3:?lista}; mkdir -p "$OUT"; TMP=$(mktemp -d)
L(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau "$@"; }
while read -r name cx cy cz lx ly lz; do
	[ -z "$name" ] || [ "${name:0:1}" = "#" ] && continue
	cat > "$TMP/m.lua" <<L
local pl=game.Players.LocalPlayer local c=pl.Character local a,b=Vector3.new($cx,$cy,$cz),Vector3.new($lx,$ly,$lz)
local d=(a-b)*Vector3.new(1,0,1) if d.Magnitude<0.1 then d=Vector3.new(0,0,1) end
if c then c.HumanoidRootPart.Anchored=true c:PivotTo(CFrame.new(a+d.Unit*8)) end
pcall(function() pl:RequestStreamAroundAsync(b) end)
for _,g in ipairs(pl.PlayerGui:GetChildren()) do if g:IsA('ScreenGui') and g.Enabled then g.Enabled=false g:SetAttribute('OcultaCaptura',true) end end
local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=70 cam.CFrame=CFrame.lookAt(a,b) task.wait(2.5) return 1
L
	L Client "$TMP/m.lua" >/dev/null
	PYTHONIOENCODING=utf-8 python tools/studio_mcp.py shot "$OUT/${P}_$name.jpg" $cx $cy $cz $lx $ly $lz >/dev/null
done < "$LIST"
cat > "$TMP/r.lua" <<'L'
local pl=game.Players.LocalPlayer workspace.CurrentCamera.CameraType=Enum.CameraType.Custom
local c=pl.Character if c then c.HumanoidRootPart.Anchored=false c:PivotTo(CFrame.new(0,24,61)) end
for _,g in ipairs(pl.PlayerGui:GetChildren()) do if g:GetAttribute('OcultaCaptura') then g.Enabled=true g:SetAttribute('OcultaCaptura',nil) end end return 1
L
L Client "$TMP/r.lua" >/dev/null
ls "$OUT" | grep "^$P" | wc -l
