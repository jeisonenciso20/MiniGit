#!/bin/bash
# minigit-add.sh <archivo1> <archivo2> ...
# Agrega archivos al área de preparación (staging): copia a .minigit/objects
set -e

if [ ! -d ".minigit" ]; then
  echo "No hay .minigit. Ejecuta ./minigit-init.sh primero."
  exit 1
fi

if [ $# -eq 0 ]; then
  echo "Uso: ./minigit-add.sh <archivo>"
  exit 1
fi

for f in "$@"; do
  if [ ! -f "$f" ]; then
    echo "Archivo no encontrado: $f"
    continue
  fi
  # generar hash como id corto: sha1 del contenido + nombre
  hash=$(sha1sum "$f" | awk '{print $1}')
  # normalizar nombre de objeto (reemplazar / por _)
  objname=$(echo "$f" | sed 's/[\/]/_/g')"_$hash"
  cp "$f" ".minigit/objects/$objname"
  echo "$f|$objname" >> .minigit/staging.index
  echo "Añadido: $f -> .minigit/objects/$objname"
done
