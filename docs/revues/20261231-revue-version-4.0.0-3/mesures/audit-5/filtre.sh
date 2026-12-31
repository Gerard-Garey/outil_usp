set -euo pipefail
if [ "pull_request" != "pull_request" ]; then
  echo "Événement pull_request : tous les jobs s'exécutent."
  echo "moteur=true" >> "$GITHUB_OUTPUT"
  echo "latex=true" >> "$GITHUB_OUTPUT"
  exit 0
fi
# Sûreté : si la liste ne peut pas être établie, tout s'exécute
# (jamais un job requis sauté à tort).
# Noms accentués non échappés ; un renommage compte aussi pour son
# chemin d'origine.
if ! git -c core.quotepath=off diff --no-renames --name-only HEAD^1 HEAD > fichiers.txt; then
  echo "::warning title=Filtre des chemins::liste des fichiers indisponible, tous les jobs s'exécutent."
  echo "moteur=true" >> "$GITHUB_OUTPUT"
  echo "latex=true" >> "$GITHUB_OUTPUT"
  exit 0
fi
echo "Fichiers modifiés par la PR :"; cat fichiers.txt
# Tests du moteur : moteur, application, tests, dépendances, CI, et
# les dossiers de docs/ dont les tests lisent des fichiers (#707) :
# latex (.tex et CONVENTIONS.md), tableaux, specifications, revues.
# Dossiers entiers ; aucun test ne confronte ce motif aux chemins
# lus : un test qui lit un autre chemin du dépôt l'ajoute ici.
if grep -qE '^(R/|app\.R$|tests/|DESCRIPTION$|\.github/|docs/(latex|tableaux|specifications|revues)/)' fichiers.txt; then
  echo "moteur=true" >> "$GITHUB_OUTPUT"
else
  echo "moteur=false" >> "$GITHUB_OUTPUT"
fi
# Documentation LaTeX (et concordance, qui lit le .tex) : docs/latex/, CI,
# et les contrôles ND de la documentation (issue #451), qui lisent le
# .tex, le .aux, le .log et le PDF de la compilation.
if grep -qE '^(docs/latex/|tests/(controle_doc_nd\.R|marques_remplissage\.tex|doc_remplissage\.tex)$|\.github/)' fichiers.txt; then
  echo "latex=true" >> "$GITHUB_OUTPUT"
else
  echo "latex=false" >> "$GITHUB_OUTPUT"
fi
cat "$GITHUB_OUTPUT"
