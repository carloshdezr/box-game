#!/usr/bin/env bash
# Capturas de los muebles (mismo encuadre antes/despuÃ©s). Uso: bash tools/ui/revision/capturas_muebles.sh carpeta prefijo
cd "$(dirname "$0")/../../.."
OUT=${1:?carpeta}; P=${2:?prefijo}; mkdir -p "$OUT"
TMP=$(mktemp -d)
# Mueve al personaje detrás de la cámara (y carga esa zona del mapa), luego captura.
S(){ set -- "$1" $2
	echo "local c=game.Players.LocalPlayer.Character local a,b=Vector3.new($2,$3,$4),Vector3.new($5,$6,$7) local d=(a-b)*Vector3.new(1,0,1) if c then c.HumanoidRootPart.Anchored=true c:PivotTo(CFrame.new(a+d.Unit*8)) end local pg=game.Players.LocalPlayer.PlayerGui pcall(function() pg.Ruleta.PreviewVentana:Fire('Nada') end) for _,g in ipairs(pg:GetChildren()) do if g:IsA('ScreenGui') and g.Enabled then g.Enabled=false g:SetAttribute('OcultaCaptura',true) end end game.Players.LocalPlayer:RequestStreamAroundAsync(Vector3.new($5,$6,$7)) local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=70 cam.CFrame=CFrame.lookAt(a,b) task.wait(2.5) return 1" > "$TMP/m.lua"
	PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Client "$TMP/m.lua" >/dev/null
	PYTHONIOENCODING=utf-8 python tools/studio_mcp.py shot "$OUT/${P}_$1.jpg" $2 $3 $4 $5 $6 $7 >/dev/null; sleep 1; }
S pared "0 29 52 0 24 74"
S lockers "-8 27 62 -12 24 74"
S expendedora "-6.5 26 64 -6.5 25 73"
S vitrina_banca "6 26 63 6 23 73"
S mostrador "0 26 51 11 23 51"
S costal "1547.5 26 -35 1547.5 24 -47.75"
S gradas "-40 27 11 -58 22 11"
echo "workspace.CurrentCamera.CameraType=Enum.CameraType.Custom local c=game.Players.LocalPlayer.Character if c then c.HumanoidRootPart.Anchored=false c:PivotTo(CFrame.new(0,24,61)) end for _,g in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do if g:GetAttribute('OcultaCaptura') then g.Enabled=true g:SetAttribute('OcultaCaptura',nil) end end return 1" > "$TMP/r.lua"
PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Client "$TMP/r.lua" >/dev/null
ls "$OUT"
