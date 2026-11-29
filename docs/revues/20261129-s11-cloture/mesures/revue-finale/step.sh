set -euo pipefail
shopt -s nullglob
git config user.name "Claude"
git config user.email "noreply@anthropic.com"
for f in .github/etiquettes/*.txt; do
  nom=$(basename "$f" .txt)
  if ! [[ "$nom" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error file=$f::nom d'étiquette invalide : $nom"; exit 1
  fi
  if ! cible=$(bash .github/scripts/garde_etiquette.sh entete "$f"); then
    exit 1
  fi
  if git ls-remote --exit-code --tags origin "refs/tags/$nom" > /dev/null; then
    echo "$nom existe déjà : laissée telle quelle."
    continue
  fi
  if ! git merge-base --is-ancestor "$cible" HEAD; then
    echo "::error file=$f::$cible n'est pas un ancêtre de main"; exit 1
  fi
  bash .github/scripts/garde_etiquette.sh workflows "$cible" HEAD || exit 1
  tail -n +3 "$f" > "$RUNNER_TEMP/message.txt"
  git tag -a "$nom" "$cible" -F "$RUNNER_TEMP/message.txt"
  git push origin "refs/tags/$nom"
  echo "::notice title=Étiquette::$nom posée sur $cible"
  git cat-file -p "$nom" | head -n 4
done
