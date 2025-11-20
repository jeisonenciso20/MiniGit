#!/bin/bash
# minigit-restore.sh <commit_id>
set -e

if [ ! -d ".minigit" ]; then
  echo "No hay .minigit. Ejecuta ./minigit-init.sh primero."
  exit 1
fi

if [ -z "$1" ]; then
  echo "Uso: ./minigit-restore.sh <commit_id>"
  exit 1
fi

commit_id="$1"
manifest=".minigit/commits/${commit_id}.manifest"
if [ ! -f "$manifest" ]; then
  echo "Commit no encontrado: $commit_id"
  exit 1
fi

# restaurar cada entrada path|object
while IFS='|' read -r path obj; do
  # crear directorio si es necesario
  dir=$(dirname "$path")
  if [ "$dir" != "." ]; then
    mkdir -p "$dir"
  fi
  cp ".minigit/objects/$obj" "$path"
  echo "Restaurado: $path  (desde $obj)"
done < "$manifest"

echo "Restauración completa del commit $commit_id"
