#!/usr/bin/env bash
# Pose des etiquettes annotees de version (ADR 0021 ; issues #621, #630, #655).
# Seul appel du workflow etiquettes.yml, apres le checkout (historique complet).
#
# Usage, depuis un clone dont le remote « origin » recoit les etiquettes, HEAD
# etant la tete de main :
#   poser_etiquettes.sh
# Pour chaque fichier .github/etiquettes/<nom>.txt, dans l'ordre :
#   1. nom vX.Y.Z ;
#   2. en-tete (garde_etiquette.sh entete) ;
#   3. etiquette deja sur origin : laissee telle quelle, jamais deplacee ni
#      reecrite (les controles suivants ne la concernent pas) ;
#   4. message (lignes 3 et suivantes) non vide ;
#   5. cible ancetre de HEAD ;
#   6. workflows de la cible et de HEAD identiques (garde_etiquette.sh) ;
#   7. Version de DESCRIPTION a la cible egale au nom sans « v » ;
#   8. etiquette creee avec le message tel quel (lignes en « # » comprises),
#      puis relue dans l'objet : cible et message compares au fichier, octet a
#      octet ;
#   9. push de refs/tags/<nom> seul.
# Le premier echec arrete tout. Une etiquette creee et non poussee est retiree
# du depot local. Aucun fichier d'etiquette est un echec, jamais un succes
# silencieux.
# Codes de sortie : 0 succes ; 2 entree invalide ou controle refuse ; 3
# workflows differents ; 4 objet etiquette relu different du fichier ; 5 origin
# inaccessible ou push refuse. Une commande git qui echoue hors de ces cas
# arrete le script avec son propre code. Erreurs sur stderr, au format des
# annotations de GitHub Actions.

set -euo pipefail

# Auteur declare de l'etiquette (ADR 0021, § 4), pose par l'environnement : la
# configuration git du depot n'est pas modifiee.
AUTEUR_NOM="Claude"
AUTEUR_EMAIL="noreply@anthropic.com"

DOSSIER_ETIQUETTES=".github/etiquettes"
MOTIF_NOM='^v[0-9]+\.[0-9]+\.[0-9]+$'
MOTIF_VERSION='^[0-9]+\.[0-9]+\.[0-9]+$'
GARDE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/garde_etiquette.sh"

TMP=""
A_RETIRER=""   # etiquette locale creee par ce script et non encore poussee

menage() {
  local rc=$?
  if [ -n "$A_RETIRER" ]; then
    git tag -d "$A_RETIRER" > /dev/null || echo "::warning::étiquette locale $A_RETIRER non retirée" >&2
  fi
  if [ -n "$TMP" ]; then rm -rf "$TMP"; fi
  exit "$rc"
}
trap menage EXIT

# refuser <code> <fichier> <message>
refuser() {
  echo "::error file=$2::$3" >&2
  exit "$1"
}

poser() {
  local f="$1" nom cible rc debut version
  nom=$(basename "$f" .txt)
  if ! [[ "$nom" =~ $MOTIF_NOM ]]; then
    refuser 2 "$f" "nom d'étiquette invalide : $nom"
  fi
  if ! cible=$(bash "$GARDE" entete "$f"); then
    exit 2
  fi

  # ls-remote --exit-code : 0 presente, 2 absente ; tout autre code est une
  # erreur d'acces a origin et ne vaut pas absence.
  rc=0
  git ls-remote --exit-code --tags origin "refs/tags/$nom" > /dev/null || rc=$?
  case "$rc" in
    0) echo "$nom existe déjà : laissée telle quelle."; return 0 ;;
    2) ;;
    *) refuser 5 "$f" "lecture des étiquettes d'origin impossible (code $rc) : $nom non posée" ;;
  esac

  tail -n +3 "$f" > "$TMP/message"
  if ! grep -q '[^[:space:]]' "$TMP/message"; then
    refuser 2 "$f" "message d'étiquette vide"
  fi

  if ! git merge-base --is-ancestor "$cible" HEAD; then
    refuser 2 "$f" "$cible n'est pas un ancêtre de main"
  fi

  bash "$GARDE" workflows "$cible" HEAD || exit $?

  if ! git show "$cible:DESCRIPTION" > "$TMP/DESCRIPTION"; then
    refuser 2 "$f" "DESCRIPTION absent à la cible $cible"
  fi
  version=""
  if [ "$(grep -c '^Version:' "$TMP/DESCRIPTION" || true)" = "1" ]; then
    version=$(sed -n 's/^Version:[[:space:]]*//p' "$TMP/DESCRIPTION" | sed 's/[[:space:]]*$//')
  fi
  if ! [[ "$version" =~ $MOTIF_VERSION ]]; then
    refuser 2 "$f" "Version illisible dans DESCRIPTION à la cible $cible"
  fi
  if [ "$version" != "${nom#v}" ]; then
    refuser 2 "$f" "Version de DESCRIPTION à la cible : $version ; étiquette demandée : $nom"
  fi

  # --cleanup=verbatim : sans lui, git retire les lignes en « # » du message.
  GIT_COMMITTER_NAME="$AUTEUR_NOM" GIT_COMMITTER_EMAIL="$AUTEUR_EMAIL" \
    git tag -a "$nom" "$cible" --cleanup=verbatim -F "$TMP/message"
  A_RETIRER="$nom"

  # Relecture de l'objet avant le push. Le message suit la premiere ligne vide ;
  # les deux comparaisons de fichiers gardent les fins de ligne finales, qu'une
  # substitution $(...) perdrait.
  git cat-file tag "refs/tags/$nom" > "$TMP/objet"
  printf 'object %s\ntype commit\ntag %s\n' "$cible" "$nom" > "$TMP/entete_attendu"
  head -n 3 "$TMP/objet" > "$TMP/entete_relu"
  if ! diff "$TMP/entete_attendu" "$TMP/entete_relu" >&2; then
    refuser 4 "$f" "l'objet étiquette relu ne désigne pas la cible $cible sous le nom $nom : non poussée"
  fi
  debut=$(grep -n -m 1 '^$' "$TMP/objet" | cut -d: -f1)
  tail -n +"$((debut + 1))" "$TMP/objet" > "$TMP/relu"
  if ! cmp -s "$TMP/message" "$TMP/relu"; then
    refuser 4 "$f" "le message relu dans l'objet étiquette diffère du fichier : $nom non poussée"
  fi

  if ! git push origin "refs/tags/$nom"; then
    refuser 5 "$f" "push refusé ou impossible : $nom non posée (voie de repli : ADR 0021, § 2)"
  fi
  A_RETIRER=""
  echo "::notice title=Étiquette::$nom posée sur $cible"
  sed -n '1,4p' "$TMP/objet"
}

if ! racine=$(git rev-parse --show-toplevel); then
  echo "::error::poser_etiquettes.sh : hors d'un dépôt git" >&2
  exit 2
fi
cd "$racine"

shopt -s nullglob
fichiers=("$DOSSIER_ETIQUETTES"/*.txt)
if [ "${#fichiers[@]}" -eq 0 ]; then
  echo "::error::aucun fichier d'étiquette sous $DOSSIER_ETIQUETTES/ : rien à comparer, ce n'est pas un succès" >&2
  exit 2
fi

TMP=$(mktemp -d)
for f in "${fichiers[@]}"; do
  poser "$f"
done
