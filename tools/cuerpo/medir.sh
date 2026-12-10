#!/bin/sh
# Mide cruces brazo/cuerpo en todas las animaciones y físicos (Studio en Edit, lugar de pruebas). Uso:
#   sh tools/cuerpo/medir.sh [true|false]   (true = con la corrección del juego; false = sin ella, el «antes»)
# Requiere haber cargado tools/review_body.luau (python tools/studio_mcp.py luau Edit tools/review_body.luau).
FIX=${1:-true}
T=$(mktemp -d)
for L in 1 2 3 4 5; do
  echo "== nivel $L"
  for G in '"Parado","SubirGuardia","BajarGuardia","Guardia","Bloqueo"' '"CaminarPelea","CaminarBloqueo","Correr","Jab","Recto"' \
           '"Gancho","Uppercut","Pesado","ContraIzq","ContraDer"' '"EsquiveIzq","EsquiveDer","EsquiveAtras","EsquiveAbajo"' \
           '"GolpeLigero","GolpeFuerte","KO","Cansado","Celebrar"'; do
    echo "return _G.BodyCheck.run($L,{$G},$FIX)" > "$T/r.lua"
    PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Edit "$T/r.lua"
  done
  # Mareo es largo (4.3 s): se mide en cuatro tramos.
  for R in "0,0.25" "0.25,0.5" "0.5,0.75" "0.75,1"; do
    echo "return _G.BodyCheck.run($L,{\"Mareo\"},$FIX,$R)" > "$T/r.lua"
    PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Edit "$T/r.lua"
  done
done
rm -rf "$T"
