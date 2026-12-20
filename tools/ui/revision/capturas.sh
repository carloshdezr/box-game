#!/usr/bin/env bash
# Capturas finales en PC y celular: tienda (Cajas y Temporada), VS y resultado. La pelea solo en modo copia.
# Uso: bash tools/ui/revision/capturas.sh carpeta_salida
cd "$(dirname "$0")/../../.."
OUT=${1:?carpeta}; mkdir -p "$OUT"; R=tools/ui/revision; TMP=$(mktemp -d)
L(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau "$@"; }
S(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py shot "$1" >/dev/null; }
device(){ echo "game:GetService('StudioDeviceSimulatorService'):SetDeviceAsync('$1') return 1" > "$TMP/d.lua"; L Edit "$TMP/d.lua" >/dev/null; sleep 3; }
tab(){ echo "local w=game.Players.LocalPlayer.PlayerGui.Ruleta.PreviewVentana w:Fire('Nada') task.wait(.3) w:Fire('Tienda','$1') task.wait(2) return 1" > "$TMP/t.lua"; L Client "$TMP/t.lua" >/dev/null; }
for dev in default iphone_17_pro; do
	n=$([ $dev = default ] && echo pc || echo cel)
	device $dev
	tab Cajas; S "$OUT/${n}_tienda_cajas.jpg"
	tab Temporada; S "$OUT/${n}_pase.jpg"
	echo "game.Players.LocalPlayer.PlayerGui.Ruleta.PreviewVentana:Fire('Nada') return 1" > "$TMP/n.lua"; L Client "$TMP/n.lua" >/dev/null
	echo "return tostring(game.ServerStorage:GetAttribute('DatosPrueba'))" > "$TMP/m.lua"
	if [ "$(L Edit "$TMP/m.lua" | head -1)" != nil ]; then
		L Server $R/pelea_inicio.lua >/dev/null; sleep 1.2; S "$OUT/${n}_vs.jpg"
		L Server $R/pelea_ko.lua >/dev/null; sleep 9; S "$OUT/${n}_resultado.jpg"
		echo "local e=game.Players.LocalPlayer.PlayerGui.ResultadoPelea:FindFirstChild('CerrarPrueba') if e then e:Fire() end return 1" > "$TMP/c.lua"; L Client "$TMP/c.lua" >/dev/null; sleep 2
	fi
done
device default
ls "$OUT"
