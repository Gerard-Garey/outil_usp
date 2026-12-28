#!/usr/bin/env bash
# Pose d'une etiquette de version par la voie de repli (ADR 0021, § 2 ; #690),
# quand le workflow etiquettes.yml ne peut pas la poser. Lance a la main, par le
# mainteneur ou par une session locale sur son ordre expres, depuis le depot ;
# jamais par une session cloud (#621). Ecrit pour Git Bash (non verifie sous
# Windows : essais sous Linux seulement).
#
# Usage :
#   bash .github/scripts/poser_etiquette_repli.sh <nom> <cible> [<fichier>]
#     <nom>      vX.Y.Z ;
#     <cible>    SHA complet (40 caracteres minuscules) du commit a etiqueter ;
#     <fichier>  seulement si .github/etiquettes/<nom>.txt n'est pas encore sur
#                main (ADR 0021, § 2, second cas) : copie a l'identique du
#                fichier qui sera verse. Sans lui, le fichier est lu dans
#                origin/main.
# Controles, dans l'ordre, chacun avec son arret explicite : arguments ; depot
# git ; fetch de main depuis origin ; cible ancetre d'origin/main ; DESCRIPTION a
# la cible, ligne « Version: » egale au nom sans « v » ; fichier d'etiquette ;
# en-tete (garde_etiquette.sh entete) et ligne 1 egale a « cible <cible> » ;
# message non vide ; etiquette creee avec le message tel quel (lignes en « # »
# comprises), relue dans l'objet (type, cible, message octet a octet) ; push de
# refs/tags/<nom> seul. Une etiquette creee et non poussee est retiree du depot
# local ; une etiquette locale anterieure n'est pas touchee. La comparaison des
# workflows n'est pas faite ici : leur ecart est un motif de repli.
# L'auteur de l'etiquette est l'identite git de celui qui lance le script.
# Codes de sortie : 0 posee ; 2 entree invalide ou controle refuse ; 4 objet
# etiquette relu different de l'attendu ; 5 origin inaccessible ou push refuse.

# Par « source », un arret fermerait le shell de l'appelant ou le laisserait
# poursuivre, selon le contexte : refus, avant tout autre effet.
if [ "${BASH_SOURCE[0]-}" != "$0" ]; then
  echo "ARRÊT, rien de poussé : poser_etiquette_repli.sh se lance par « bash », jamais par « source »." >&2
  return 2 2> /dev/null || exit 2
fi

# Filet seulement : chaque controle porte son propre arret.
set -euo pipefail

# Les references de remplacement (git replace) sont ignorees : elles peuvent
# faire lire, pour la cible, le DESCRIPTION ou la parente d'un autre commit.
export GIT_NO_REPLACE_OBJECTS=1

MOTIF_NOM='^v[0-9]+\.[0-9]+\.[0-9]+$'
MOTIF_SHA='^[0-9a-f]{40}$'
# main d'origin, par son nom complet : une etiquette ou une branche locale
# nommee « origin/main » l'emporterait sur le nom court.
REF_MAIN="refs/remotes/origin/main"

TMP=""
A_RETIRER=""   # etiquette locale creee par ce script et non encore poussee

menage() {
  local rc=$?
  if [ -n "$A_RETIRER" ]; then
    git tag -d "$A_RETIRER" > /dev/null || echo "AVERTISSEMENT : étiquette locale $A_RETIRER non retirée" >&2
  fi
  if [ -n "$TMP" ]; then rm -rf "$TMP"; fi
  exit "$rc"
}
trap menage EXIT

# arret <code> <message>
arret() {
  local code="$1"
  shift
  echo "ARRÊT, rien de poussé : $*" >&2
  exit "$code"
}

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  arret 2 "usage : bash .github/scripts/poser_etiquette_repli.sh <nom> <cible> [<fichier>]"
fi
nom="$1"
cible="$2"
[[ "$nom" =~ $MOTIF_NOM ]] || arret 2 "nom d'étiquette invalide (vX.Y.Z attendu) : $nom"
[[ "$cible" =~ $MOTIF_SHA ]] || arret 2 "cible : SHA complet de 40 caractères minuscules attendu : $cible"
git rev-parse --git-dir > /dev/null 2>&1 || arret 2 "hors d'un dépôt git"
garde="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/garde_etiquette.sh" || arret 2 "dossier du script introuvable"
TMP=$(mktemp -d) || arret 2 "dossier temporaire impossible à créer"

# Destination nommee : sans elle, la reference reste perimee quand la refspec du
# clone ne couvre pas main.
git fetch origin "+refs/heads/main:$REF_MAIN" || arret 5 "git fetch de main depuis origin a échoué"
git merge-base --is-ancestor "$cible" "$REF_MAIN" || arret 2 "$cible n'est pas un ancêtre d'origin/main"
git show "$cible:DESCRIPTION" > "$TMP/description" || arret 2 "DESCRIPTION absent à la cible $cible"
grep -Fqx "Version: ${nom#v}" "$TMP/description" ||
  arret 2 "DESCRIPTION à la cible ne porte pas la ligne « Version: ${nom#v} »"

chemin=".github/etiquettes/$nom.txt"
if [ "$#" -eq 3 ]; then
  present=$(git ls-tree --full-tree --name-only "$REF_MAIN" -- "$chemin") ||
    arret 2 "lecture d'origin/main impossible"
  if [ -n "$present" ]; then
    arret 2 "$chemin existe déjà sur origin/main, et c'est lui qui fait foi : lancer sans troisième argument"
  fi
  cp -- "$3" "$TMP/fichier" || arret 2 "fichier de message illisible : $3"
else
  # Precaution pour Git Bash, non verifiee : couper la conversion de chemins de
  # MSYS, qui pourrait reecrire « <reference>:.github/... ». Sans effet ailleurs.
  MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' git show "$REF_MAIN:$chemin" > "$TMP/fichier" ||
    arret 2 "$chemin absent d'origin/main"
fi

# Format de l'en-tete (dont la ligne 2 vide), puis egalite stricte de la ligne 1
# avec la cible demandee.
bash "$garde" entete "$TMP/fichier" > /dev/null || arret 2 "en-tête du fichier d'étiquette non conforme"
ligne1=$(head -n 1 "$TMP/fichier") || arret 2 "fichier d'étiquette illisible"
[ "$ligne1" = "cible $cible" ] || arret 2 "la ligne 1 du fichier n'est pas « cible $cible » : $ligne1"
tail -n +3 "$TMP/fichier" > "$TMP/message" || arret 2 "message illisible"
grep -q '[^[:space:]]' "$TMP/message" || arret 2 "message d'étiquette vide"

# --cleanup=verbatim : sans lui, git retire les lignes en « # » du message.
git tag -a "$nom" "$cible" --cleanup=verbatim -F "$TMP/message" ||
  arret 2 "git tag -a a échoué (étiquette locale $nom déjà présente ?) ; une étiquette antérieure n'est pas touchée"
A_RETIRER="$nom"

# Relecture de l'objet avant le push. Le message suit la premiere ligne vide ; la
# comparaison de fichiers garde les fins de ligne finales.
type_objet=$(git cat-file -t "refs/tags/$nom") || arret 4 "étiquette créée illisible"
[ "$type_objet" = tag ] || arret 4 "$nom n'est pas un objet tag (étiquette annotée) : $type_objet"
cible_relue=$(git rev-parse "refs/tags/$nom^{commit}") || arret 4 "cible de l'étiquette créée illisible"
[ "$cible_relue" = "$cible" ] || arret 4 "l'étiquette créée ne désigne pas la cible $cible : $cible_relue"
git cat-file tag "refs/tags/$nom" > "$TMP/objet" || arret 4 "objet étiquette illisible"
sed '1,/^$/d' "$TMP/objet" > "$TMP/relu" || arret 4 "message de l'objet étiquette illisible"
[ -s "$TMP/relu" ] || arret 4 "message relu vide dans l'objet étiquette"
cmp "$TMP/message" "$TMP/relu" || arret 4 "le message relu dans l'objet étiquette diffère du fichier"

# --no-follow-tags : sous push.followTags, git pousserait d'autres etiquettes.
if ! git push --no-follow-tags origin "refs/tags/$nom"; then
  echo "ARRÊT : push refusé ou impossible, $nom non confirmée sur origin ; vérifier : git ls-remote --tags origin" >&2
  exit 5
fi
A_RETIRER=""
echo "$nom posée sur $cible"
