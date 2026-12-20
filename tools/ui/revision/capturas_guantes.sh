#!/usr/bin/env bash
# Capturas de los guantes en PC y celular: equipo, tienda (cajas), pase y ruleta (tira y premio).
# Uso: bash tools/ui/revision/capturas_guantes.sh carpeta
cd "$(dirname "$0")/../../.."
OUT=${1:?carpeta}; mkdir -p "$OUT"; TMP=$(mktemp -d)
L(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau "$@"; }
S(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py shot "$1" >/dev/null; }
device(){ echo "game:GetService('StudioDeviceSimulatorService'):SetDeviceAsync('$1') return 1" > "$TMP/d.lua"; L Edit "$TMP/d.lua" >/dev/null; sleep 3; }
win(){ echo "local w=game.Players.LocalPlayer.PlayerGui.Ruleta.PreviewVentana w:Fire('Nada') task.wait(.3) w:Fire('$1','$2') task.wait(2.5) return 1" > "$TMP/w.lua"; L Client "$TMP/w.lua" >/dev/null; }
for dev in default iphone_17_pro; do
	n=$([ $dev = default ] && echo pc || echo cel)
	device $dev
	win Equipo Guante; S "$OUT/${n}_equipo.jpg"
	win Tienda Cajas; S "$OUT/${n}_tienda.jpg"
	win Tienda Temporada; S "$OUT/${n}_pase.jpg"
	echo "local pg=game.Players.LocalPlayer.PlayerGui pg.Ruleta.PreviewVentana:Fire('Nada') pg.Ruleta.PreviewCaja:Fire('leyenda','Mitico') task.wait(2.6) return 1" > "$TMP/r.lua"; L Client "$TMP/r.lua" >/dev/null; S "$OUT/${n}_ruleta.jpg"
	sleep 3; S "$OUT/${n}_premio.jpg"
	echo "local pg=game.Players.LocalPlayer.PlayerGui pg.Ruleta.PreviewVentana:Fire('Nada') for _,d in ipairs(pg:GetDescendants()) do if (d.Name=='Ruleta' and d:IsA('Frame')) or d.Name=='TiendaCajas' or d.Name=='Back' then pcall(function() d.Visible=false end) end end return 1" > "$TMP/c.lua"; L Client "$TMP/c.lua" >/dev/null
done
device default
ls "$OUT"
