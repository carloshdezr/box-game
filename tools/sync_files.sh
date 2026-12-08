#!/usr/bin/env bash
# Copia a Studio (Edit) los archivos indicados de src/ con mcp_sync.py + studio_mcp.py (respaldo de Rojo).
# Antes revisa la sintaxis con selene (si está instalado con rokit) y no copia nada si hay errores.
# Uso: bash tools/sync_files.sh src/ruta/a.lua src/ruta/b.lua ...
set -e
cd "$(dirname "$0")/.."
repo=$(pwd)
selene=$(ls ~/.rokit/tool-storage/kampfkarren/selene/*/selene.exe 2>/dev/null | tail -1)
if [ -n "$selene" ]; then
	check=$(mktemp -d)
	lua=()
	for f in "$@"; do case "$f" in *.lua) lua+=("$repo/$f");; esac; done
	if [ ${#lua[@]} -gt 0 ]; then
		result=$(cd "$check" && printf 'std = "roblox"\n' > selene.toml && "$selene" generate-roblox-std >/dev/null 2>&1; "$selene" --display-style quiet "${lua[@]}" 2>&1 || true)
		if ! echo "$result" | grep -q "^0 parse errors"; then echo "$result" | grep -i "parse" ; echo "Errores de sintaxis: no se copió nada"; exit 1; fi
	fi
	rm -rf "$check"
fi
out=$(mktemp -d)
python tools/mcp_sync.py "$out" "$@" >/dev/null
for f in "$out"/sync_*.lua; do python tools/studio_mcp.py luau Edit "$f"; done
rm -rf "$out"
