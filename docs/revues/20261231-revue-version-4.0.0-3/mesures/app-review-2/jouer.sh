#!/usr/bin/env bash
# Joue un scenario au navigateur contre une copie du depot, puis arrete le serveur lance.
#   jouer.sh <etiquette> <copie du depot> <scenario.js> [port] [arguments du scenario...]
# Prerequis : Rscript avec shiny et plotly ; node et playwright (NODE_PATH) avec un Chromium.
# Variables : SORTIES (dossier des sorties et captures, defaut ./sorties) ;
#   PLOTLYJS (facultatif : plotly.min.js substitue a celui du paquet R).
set -eu
ici=$(cd "$(dirname "$0")" && pwd); etiq=$1; copie=$2; scen=$3; port=${4:-17501}; shift; shift; shift; shift || true
export LC_ALL=C.UTF-8 SORTIES=${SORTIES:-$PWD/sorties}; mkdir -p "$SORTIES"
nom=$(basename "$scen" .js)-$etiq
export JOURNAL="$SORTIES/$nom.journal" URL="http://127.0.0.1:$port" ETIQ=$etiq
Rscript "$ici/lancer.R" "$copie" "$port" > /dev/null 2> "$JOURNAL" & srv=$!
trap 'kill $srv 2>/dev/null || true; wait $srv 2>/dev/null || true' EXIT
for _ in $(seq 240); do curl -s --noproxy '*' -o /dev/null "$URL" && break; sleep 0.5; done
node "$ici/$(basename "$scen")" "$@" 2>&1 | tee "$SORTIES/$nom.txt"
