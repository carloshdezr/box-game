#!/bin/sh
# Mide cruces brazo/cuerpo en todas las animaciones y físicos (Studio en Edit, lugar de pruebas). Uso:
#   sh tools/cuerpo/medir.sh [true|false] [todo|mixamo]   (true = con la corrección del juego; false = sin ella, el «antes»;
#   mixamo = solo caminado y festejos de Mixamo, 2026-12-10). NIVELES="3" mide solo ese físico (2026-12-22).
# Requiere haber cargado tools/review_body.luau (python tools/studio_mcp.py luau Edit tools/review_body.luau).
FIX=${1:-true}
QUE=${2:-todo}
T=$(mktemp -d)
for L in ${NIVELES:-1 2 3 4 5}; do
  echo "== nivel $L"
  if [ "$QUE" = "comparar" ]; then
    for BASE in 3 "$L"; do
      echo "base $BASE"
      echo "return _G.BodyCheck.run($L,{\"Guardia\",\"Bloqueo\",\"Jab\",\"Pesado\",\"EsquiveIzq\"},true,nil,nil,$BASE)" > "$T/r.lua"
      PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Edit "$T/r.lua"
    done
    continue
  fi
  if [ "$QUE" != "mixamo" ]; then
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
  fi
  # Caminado de Mixamo (completo) y festejos (largos: en dos tramos).
  echo "return _G.BodyCheck.run($L,{\"Caminar\",\"PasoBox\",\"PasoBoxAdelante\"},$FIX)" > "$T/r.lua"
  PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Edit "$T/r.lua"
  for C in FestejoVictoria FestejoPuno FestejoMusculo FestejoOvacion FestejoProvocacion FestejoBaile FestejoMortal FestejoSuperheroe FestejoBreakdance FestejoGiroCabeza FestejoPatada FestejoShuffle; do
    for R in "0,0.5" "0.5,1"; do
      echo "return _G.BodyCheck.run($L,{\"$C\"},$FIX,$R)" > "$T/r.lua"
      PYTHONIOENCODING=utf-8 python tools/studio_mcp.py luau Edit "$T/r.lua"
    done
  done
done
rm -rf "$T"
