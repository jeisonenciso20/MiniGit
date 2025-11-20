#!/bin/bash
# minigit-commit.sh "<mensaje de commit>"
set -e

if [ ! -d ".minigit" ]; then
  echo "No hay .minigit. Ejecuta ./minigit-init.sh primero."
  exit 1
fi

if [ -z "$1" ]; then
  echo "Uso: ./minigit-commit.sh \"Mensaje del commit\""
  exit 1
fi

msg="$1"
if [ ! -s .minigit/staging.index ]; then
  echo "Área de preparación vacía. Nada que commitear."
  exit 1
fi

# generar id de commit (sha1 de timestamp + aleatorio)
commit_id=$(date +%s%N | sha1sum | awk '{print $1}')
commit_file=".minigit/commits/${commit_id}.json"
commit_manifest=".minigit/commits/${commit_id}.manifest"

commit_date=$(date --iso-8601=seconds)

# Construir JSON manualmente (sencillo)
echo "{" > "$commit_file"
echo "  \"id\": \"${commit_id}\"," >> "$commit_file"
echo "  \"date\": \"${commit_date}\"," >> "$commit_file"
echo "  \"message\": \"${msg}\"," >> "$commit_file"
echo "  \"files\": [" >> "$commit_file"

first=true
# leer staging.index y añadir al json y al manifest
while IFS='|' read -r path obj; do
  # escape de barras en path no necesario aquí
  if [ "$first" = true ]; then
    first=false
  else
    echo "    ," >> "$commit_file"
  fi
  echo "    {\"path\":\"$path\",\"object\":\"$obj\"}" >> "$commit_file"
  echo "$path|$obj" >> "$commit_manifest"
done < .minigit/staging.index

echo "  ]" >> "$commit_file"
echo "}" >> "$commit_file"

# registrar en commits_manifest.index (opcional)
echo "${commit_id}|${commit_date}|${msg}" >> .minigit/commits_manifest.index

# limpiar staging
: > .minigit/staging.index

echo "Commit creado: $commit_id"
echo "Archivo de commit: $commit_file"
