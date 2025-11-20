#!/bin/bash
# minigit-init.sh : crea .minigit con subcarpetas y archivos base

if [ -d ".minigit" ]; then
  echo ".minigit ya existe."
  exit 0
fi

mkdir -p .minigit/commits
mkdir -p .minigit/objects
# staging index: cada línea -> ruta|nombre_objeto
: > .minigit/staging.index
# commits manifest helper (no obligatorio, solo meta)
: > .minigit/commits_manifest.index

echo "Repositorio MiniGit inicializado (.minigit creado)."
