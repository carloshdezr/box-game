#!/usr/bin/env bash
# Revisión automática de la interfaz (2026-12-19). Úsala antes de cada commit que toque UI.
# Requiere Studio con el lugar de pruebas en Play. Recorre lobby, gym, tienda (4 pestañas, la de Temporada es el pase),
# contenido de las cajas, equipo, clasificación, torneos y ruleta en PC, tablet y celular, y avisa lo que se sale de
# su contenedor, se encima, cae en la barra de Roblox o fuera de la zona segura (tools/ui/revision/detector.lua).
# Con «pelea», además revisa que el HUD del lobby vuelva al cerrar el resultado.
#   bash tools/revisar_ui.sh            → pantallas en los 3 tamaños
#   bash tools/revisar_ui.sh pelea      → además VS, HUD de pelea y resultado (solo si Studio está en modo copia:
#                                         ServerStorage.DatosPrueba; con datos reales se salta, nunca pelea en real)
# Sale con código 1 si hay hallazgos.
cd "$(dirname "$0")/.."
R=tools/ui/revision
TMP=$(mktemp -d)
L(){ PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau "$@"; }
cat $R/detector.lua $R/pantallas.lua > "$TMP/pantallas.lua"
device(){ echo "game:GetService('StudioDeviceSimulatorService'):SetDeviceAsync('$1') return 1" > "$TMP/d.lua"; L Edit "$(cygpath -m "$TMP/d.lua" 2>/dev/null || echo "$TMP/d.lua")" >/dev/null; sleep 3; }
scanonly(){ { cat $R/detector.lua; echo "return revisar('$1')"; } > "$TMP/s.lua"; L Client "$TMP/s.lua"; }
REPORT="$TMP/reporte.txt"
# UI_DEVICE permite una revisión independiente por dispositivo en Studio.
for dev in ${UI_DEVICE:-default ipad_air_5th_generation iphone_17_pro}; do
	name=$([ $dev = default ] && echo PC || ([ $dev = iphone_17_pro ] && echo Celular || echo Tablet))
	echo "######## $name ($dev)" | tee -a "$REPORT"
	device $dev
	: > "$TMP/actual.txt"
	L Client "$TMP/pantallas.lua" | tee -a "$TMP/actual.txt" "$REPORT"
	if ! grep -q "^== Ruleta premio " "$TMP/actual.txt"; then
		echo "FALTA  recorrido incompleto en $name" | tee -a "$REPORT"
	fi
	# Zona de espectadores (2026-12-28): panel de apoyo con pelea y ventana del puesto.
	L Server $R/espectador_entrar.lua >/dev/null
	sed 's/PUESTO/false/' $R/espectador_ui.lua > "$TMP/e1.lua"; L Client "$TMP/e1.lua" >/dev/null
	scanonly "Espectadores ($name)" | tee -a "$REPORT"
	# En celular: ventanita de APOYAR abierta (botón compacto).
	echo "game.Players.LocalPlayer.PlayerGui.EspectadoresHUD.AbrirApoyoPrueba:Fire(20) task.wait(0.8) return 1" > "$TMP/ea.lua"; L Client "$TMP/ea.lua" >/dev/null
	scanonly "Apoyar abierto ($name)" | tee -a "$REPORT"
	# Cámara de transmisión (2027-01-01): sentado, con la lista de tomas de CÁMARA abierta.
	echo "local t=game.Players.LocalPlayer.PlayerGui:FindFirstChild('TransmisionTV') if t then t.TransmisionPrueba:Invoke('Menu',20) end task.wait(0.6) return 1" > "$TMP/tv.lua"; L Client "$TMP/tv.lua" >/dev/null
	scanonly "Transmision camara ($name)" | tee -a "$REPORT"
	# Barra chica de porras de la tele con el paso «¿A quién apoyas?» (2027-01-02; en celular sigue APOYAR).
	echo "game.Players.LocalPlayer.PlayerGui.EspectadoresHUD.AbrirApoyoPrueba:Fire(20,'PorraConfeti') task.wait(0.8) return 1" > "$TMP/ep.lua"; L Client "$TMP/ep.lua" >/dev/null
	scanonly "Porras en la tele ($name)" | tee -a "$REPORT"
	sed 's/PUESTO/true/' $R/espectador_ui.lua > "$TMP/e2.lua"; L Client "$TMP/e2.lua" >/dev/null
	scanonly "Puesto del ring ($name)" | tee -a "$REPORT"
	sed 's/PUESTO/false/' $R/espectador_ui.lua > "$TMP/e3.lua"; L Client "$TMP/e3.lua" >/dev/null
	L Server $R/espectador_salir.lua >/dev/null
	# Premios de comunidad (2027-01-02): botón GRUPO (encendido solo para la prueba), ventanas y aviso de like.
	echo "local h=game.Players.LocalPlayer.PlayerGui:WaitForChild('ComunidadHUD') task.wait(1.5) h.ComunidadPrueba:Fire('BotonGrupo') h.ComunidadPrueba:Fire('Like') task.wait(0.8) return 1" > "$TMP/c1.lua"; L Client "$TMP/c1.lua" >/dev/null
	scanonly "Lobby con GRUPO y aviso de like ($name)" | tee -a "$REPORT"
	echo "local h=game.Players.LocalPlayer.PlayerGui.ComunidadHUD h.RecordatorioLike.Visible=false h.ComunidadPrueba:Fire('Grupo') task.wait(0.6) return 1" > "$TMP/c2.lua"; L Client "$TMP/c2.lua" >/dev/null
	scanonly "Ventana del grupo ($name)" | tee -a "$REPORT"
	echo "local h=game.Players.LocalPlayer.PlayerGui.ComunidadHUD h.Grupo.Visible=false h.ComunidadPrueba:Fire('Codigos') task.wait(0.6) return 1" > "$TMP/c3.lua"; L Client "$TMP/c3.lua" >/dev/null
	scanonly "Ventana de codigos ($name)" | tee -a "$REPORT"
	echo "local h=game.Players.LocalPlayer.PlayerGui.ComunidadHUD h.Codigos.Visible=false local m=game.Players.LocalPlayer.PlayerGui.Mezclador:FindFirstChild('Volumen',true) m.Visible=true task.wait(0.4) return 1" > "$TMP/c4.lua"; L Client "$TMP/c4.lua" >/dev/null
	scanonly "Ajustes con CODIGOS ($name)" | tee -a "$REPORT"
	echo "game.Players.LocalPlayer.PlayerGui.Mezclador:FindFirstChild('Volumen',true).Visible=false return 1" > "$TMP/c5.lua"; L Client "$TMP/c5.lua" >/dev/null
	if [ "$1" = pelea ]; then
		echo "return tostring(game.ServerStorage:GetAttribute('DatosPrueba'))" > "$TMP/m.lua"
		mode=$(L Edit "$TMP/m.lua" | head -1)
		if [ "$mode" = nil ]; then
			echo "== Pelea: se salta (datos reales; pon modo copia con Play detenido)" | tee -a "$REPORT"
		else
			L Server $R/pelea_inicio.lua >/dev/null; sleep 0.8
			scanonly "VS ($name)" | tee -a "$REPORT"
			L Server $R/pelea_ko.lua >/dev/null &
			sleep 6; scanonly "Pelea HUD ($name)" | tee -a "$REPORT"
			wait; sleep 9; scanonly "Resultado ($name)" | tee -a "$REPORT"
			echo "local g=game.Players.LocalPlayer.PlayerGui.ResultadoPelea local e=g:FindFirstChild('CerrarPrueba') if e then e:Fire() end task.wait(1.5) return tostring(g.Enabled)..' intro='..tostring(game.Players.LocalPlayer.PlayerGui.FightIntro.Enabled)" > "$TMP/c.lua"
			echo "   (resultado cerrado: $(L Client "$TMP/c.lua"))"
			# Después de la pelea el HUD del lobby tiene que volver (panel de stats, monedas, botones).
			echo "local pg=game.Players.LocalPlayer.PlayerGui task.wait(1) local t={} for _,n in ipairs({'StatsHUD','MonedasHUD','CajasHUD','Viajes'}) do local g=pg:FindFirstChild(n) if g and not g.Enabled then table.insert(t,'FALTA  '..n..' sigue apagado después de la pelea') end end return table.concat(t,'\\n')" > "$TMP/h.lua"
			L Client "$TMP/h.lua" | tee -a "$REPORT"
		fi
	fi
done
device default
total=$(grep -c "^\(SALE\|ENCIMA\|BARRA\|SEGURA\|CORTADO\|TRASLUCE\|RECORTE\|SIN ALFA\|FALTA\) " "$REPORT")
echo "TOTAL: $total hallazgos  (reporte: $REPORT)"
[ "$total" = 0 ]
