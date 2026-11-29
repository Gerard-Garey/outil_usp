#!/usr/bin/env bash
# Garde du workflow etiquettes.yml (issue #630, ADR 0021, annotation du
# 29/11/2026).
#
# Cause : GitHub refuse le push d'une etiquette par GITHUB_TOKEN quand les
# fichiers de .github/workflows/ de la cible different de ceux de main
# (« refusing to allow a GitHub App to create or update workflow ... without
# workflows permission », v3.1.1, execution 45975575165). Le workflow detecte
# ce cas avant la pose et echoue avec un message explicite ; l'etiquette se
# pose alors par la voie de repli de l'ADR 0021, § 2.
#
# Usage, dans le depot git du repertoire courant (aucun acces reseau) :
#   garde_etiquette.sh entete <fichier>
#       Controle l'en-tete d'un fichier .github/etiquettes/<nom>.txt : ligne 1
#       « cible <SHA de 40 caracteres minuscules> », ligne 2 vide. Conforme :
#       le SHA est ecrit sur stdout, code 0.
#   garde_etiquette.sh workflows <cible> <reference>
#       Compare .github/workflows/ de <cible> (SHA de 40 caracteres) et de
#       <reference> (en pratique HEAD, tete de main). Identiques : code 0.
#       Differents : liste des fichiers, message, code 3. Une comparaison vide
#       (aucun fichier de workflow d'un cote ou de l'autre) est refusee : elle
#       passerait pour « identique » (code 2).
# Codes de sortie : 0 succes ; 2 comparaison impossible ou entree invalide ;
# 3 workflows differents (etiquette non posee). Jamais un succes silencieux.
# Erreurs sur stderr, au format des annotations de GitHub Actions.

set -euo pipefail

CHEMIN_WORKFLOWS=".github/workflows/"

erreur() {
  echo "::error::$*" >&2
}

# Memes expressions que celles qu'etiquettes.yml portait en ligne : minuscules
# seulement, pas d'elargissement.
MOTIF_LIGNE1='^cible[[:space:]]+[0-9a-f]{40}[[:space:]]*$'
MOTIF_SHA='^[0-9a-f]{40}$'

garde_entete() {
  local f="${1-}" ligne1 ligne2
  if [ -z "$f" ] || [ ! -f "$f" ] || [ ! -s "$f" ]; then
    echo "::error file=${f}::fichier d'etiquette absent ou vide" >&2
    return 2
  fi
  ligne1=$(sed -n '1p' "$f")
  ligne2=$(sed -n '2p' "$f")
  if ! [[ "$ligne1" =~ $MOTIF_LIGNE1 ]] || [ -n "$ligne2" ]; then
    echo "::error file=${f}::ligne 1 « cible <SHA de 40 caractères> » et ligne 2 vide attendues" >&2
    return 2
  fi
  [[ "$ligne1" =~ ([0-9a-f]{40}) ]]
  printf '%s\n' "${BASH_REMATCH[1]}"
}

garde_workflows() {
  local cible="${1-}" ref="${2-}" x n rc
  if [ -z "$cible" ] || [ -z "$ref" ]; then
    erreur "garde des workflows : <cible> et <reference> non vides attendues"
    return 2
  fi
  if ! [[ "$cible" =~ $MOTIF_SHA ]]; then
    erreur "garde des workflows : <cible> n'est pas un SHA de 40 caractères minuscules : ${cible}"
    return 2
  fi
  for x in "$cible" "$ref"; do
    if ! git rev-parse --verify --quiet "${x}^{commit}" > /dev/null; then
      erreur "garde des workflows : commit introuvable : ${x}"
      return 2
    fi
  done
  for x in "$cible" "$ref"; do
    n=$(git ls-tree -r --name-only "$x" -- "$CHEMIN_WORKFLOWS" | wc -l)
    if [ "$n" -eq 0 ]; then
      erreur "garde des workflows : comparaison vide, aucun fichier de ${CHEMIN_WORKFLOWS} à ${x}"
      return 2
    fi
  done
  rc=0
  git diff --quiet "$cible" "$ref" -- "$CHEMIN_WORKFLOWS" || rc=$?
  case "$rc" in
    0)
      echo "workflows identiques entre ${cible} et ${ref}."
      ;;
    1)
      echo "Workflows différents entre ${cible} et ${ref} :"
      git diff --name-status "$cible" "$ref" -- "$CHEMIN_WORKFLOWS"
      erreur "les fichiers de ${CHEMIN_WORKFLOWS} de la cible diffèrent de ceux de main : GitHub refuserait le push de l'étiquette (ADR 0021, § 2 ; #630) ; étiquette non posée, la poser par la voie de repli."
      return 3
      ;;
    *)
      erreur "garde des workflows : git diff a échoué (code ${rc})"
      return 2
      ;;
  esac
}

principal() {
  local sous="${1-}"
  if ! git rev-parse --git-dir > /dev/null 2>&1; then
    erreur "garde_etiquette.sh : hors d'un dépôt git"
    return 2
  fi
  case "$sous" in
    entete)
      if [ "$#" -ne 2 ]; then erreur "usage : garde_etiquette.sh entete <fichier>"; return 2; fi
      garde_entete "$2"
      ;;
    workflows)
      if [ "$#" -ne 3 ]; then erreur "usage : garde_etiquette.sh workflows <cible> <reference>"; return 2; fi
      garde_workflows "$2" "$3"
      ;;
    *)
      erreur "usage : garde_etiquette.sh entete <fichier> | workflows <cible> <reference>"
      return 2
      ;;
  esac
}

principal "$@"
